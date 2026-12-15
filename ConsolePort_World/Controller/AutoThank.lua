-- Only a newly delivered, directly attributable player buff can initiate a thank.
-- No chat reads, target changes, scans or saved player history.
local env,db=CPAPI.GetEnv(...)
if not (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) then return end
local emote=C_ChatInfo and C_ChatInfo.PerformEmote
local aura=C_UnitAuras and C_UnitAuras.GetAuraDataByAuraInstanceID
if not (emote and aura and UnitGUID and UnitIsPlayer and UnitIsFriend and UnitCanAssist
 and UnitName and IsPlayerInWorld and IsInGroup and IsInRaid and C_Timer and C_Timer.NewTimer) then
 if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('thankWatch','unverified',nil,false,'missing native capability') end
 return
end

-- Positive list of direct, externally cast class blessings. Never infer eligibility
-- from duration, icon, friendly disposition or an arbitrary helpful aura.
local eligible={}
local function allow(...)
 for i=1,select('#',...) do eligible[select(i,...)]=true end
end
if CPAPI.IsRetailVersion then
 allow(21562,1459,1126,6673) -- Fortitude, Intellect, Mark, Battle Shout
else
 allow(1243,1244,1245,2791,10937,10938,21562,21564) -- Fortitude
 allow(1459,1460,1461,10156,10157,23028) -- Intellect
 allow(1126,5232,6756,5234,8907,9884,9885,21849,21850) -- Mark / Gift
 allow(14752,14818,14819,27841,27681,976,10957,10958,27683) -- Spirit / shadow protection
 allow(467,782,1075,8914,9756,9910,604,8450,8451,10173,10174) -- Thorns / Amplify
 allow(1008,8455,10169,10170,10171,546,131) -- Dampen Magic, Water Walking, Water Breathing
 allow(19740,19834,19835,19836,19837,19838,25291,25782,25916) -- Might
 allow(19742,19850,19852,19853,19854,25290,25894,25918) -- Wisdom
 allow(20217,25898,1038,25895,19977,19978,19979,25890,20911,20912,20913,20914,25899)
end
local function note(...)
 if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint(...) end
end
local function read(value)
 if issecretvalue and issecretvalue(value) then return nil end
 return value
end
local function visible(t)
 return type(read(t))=='table' and not (issecrettable and issecrettable(t))
end
local function grouped()
 return read(IsInGroup())~=false or read(IsInRaid())~=false
  or LE_PARTY_CATEGORY_HOME and read(IsInGroup(LE_PARTY_CATEGORY_HOME))~=false
end

local frame=CreateFrame('Frame')
local enabled,ready,timer,used=false,false,nil,0
local recent,denials,pending={},{},{}
local function expire()
 timer=nil
 local now,delay=GetTime(),300
 for id,untilTime in pairs(recent) do
  if untilTime<=now then recent[id]=nil;used=used-1
  else delay=math.min(delay,untilTime-now) end
 end
 for guid,d in pairs(denials) do
  if d.expires<=now then denials[guid]=nil
  else delay=math.min(delay,d.expires-now) end
 end
 if used>0 or next(denials) then timer=C_Timer.NewTimer(delay,expire) end
 note('thankCleanup','observed',used,timer~=nil,'expiry')
end
local function skip(reason,spell)
 note('thankEligibility','suppressed',spell,nil,reason)
end
local function busy(fn)
 if not fn then return false end
 local cast=fn('player')
 return issecretvalue and issecretvalue(cast) or cast~=nil
end

-- Only a newly added instance can open a brief source-resolution window.
-- A full update or an arbitrary refresh of an old buff can never open one.
local function unresolved(id,spell,reason,fromUpdate)
 if not fromUpdate then
  local n,now=0,GetTime()
  for k,v in pairs(pending) do
   if now>=v.untilTime then pending[k]=nil else n=n+1 end
  end
  if n<8 then pending[id]={spell=spell,untilTime=now+2} end
 end
 note('thankIdentity','unverified',spell,nil,reason)
end
local filterAt,filtered=0,0
local function apply(a,fromUpdate)
 if not visible(a) then return end
 local id,spell=read(a.auraInstanceID),read(a.spellId)
 if type(id)~='number' or read(a.isPassive) or read(a.isHarmful) then return end
 if spell and not eligible[spell] then
  if read(a.isHelpful) and read(a.sourceUnit) and read(a.sourceUnit)~='player' then
   filtered=math.min(filtered+1,65535)
   if GetTime()>=filterAt then
    note('thankFilter','suppressed',spell,filtered,'outside direct class buffs')
    filterAt=GetTime()+10
   end
  end
  return
 end
 if issecretvalue and issecretvalue(a.spellId) then
  if GetTime()>=filterAt then note('thankFilter','restricted',nil,nil,'private spell');filterAt=GetTime()+10 end
  return
 end
 local current=aura('player',id)
 if not visible(current) or read(current.auraInstanceID)~=id then
  if eligible[spell] then unresolved(id,spell,'new aura not yet readable',fromUpdate) end
  return
 end
 local actual=read(current.spellId)
 if spell and actual~=spell then return skip('aura changed',spell) end
 if not eligible[actual] then return end
 spell=actual
 if read(current.isHelpful)~=true or read(current.isPassive) or read(current.isHarmful)
  or read(a.isHelpful)==false then return skip('not beneficial',spell) end
 note('thankEligibility','observed',spell,true,fromUpdate and 'new instance resolved' or 'new direct class buff')
 local u,first=read(current.sourceUnit),read(a.sourceUnit)
 if type(u)~='string' or u=='' then return unresolved(id,spell,'no native caster token',fromUpdate) end
 if u=='player' then return skip('self',spell) end
 local guid,me=read(UnitGUID(u)),read(UnitGUID('player'))
 if type(guid)~='string' or not me then return unresolved(id,spell,'caster identity unavailable',fromUpdate) end
 if first and first~='' and first~=u and read(UnitGUID(first))~=guid then return skip('source changed',spell) end
 if not guid:match('^Player%-') or guid==me or read(UnitIsPlayer(u))~=true
  or read(UnitIsFriend('player',u))~=true or read(UnitCanAssist('player',u))~=true then return skip('not another friendly player',spell) end
 note('thankIdentity','observed',spell,true,'friendly player verified')
 if grouped() then return skip('group',spell) end
 local now=GetTime()
 local denied=denials[guid]
 if denied and ((denied.id==id and now<denied.expires) or now<denied.throttle) then
  return skip('duplicate denied request',spell)
 end
 if recent[guid] and recent[guid]>now then return skip('per-player cooldown',spell) end
 if (used>=64 and not recent[guid]) or InCombatLockdown() or busy(UnitCastingInfo) or busy(UnitChannelInfo)
  or UnitIsDeadOrGhost and read(UnitIsDeadOrGhost('player'))~=false then
  return skip('busy or full',spell)
 end
 local name,realm=UnitName(u)
 if type(read(name))~='string' or name=='' or name==UNKNOWNOBJECT or name==UNKNOWN
  or issecretvalue and issecretvalue(realm) then return unresolved(id,spell,'caster name unavailable',fromUpdate) end
 if realm and realm~='' then name=name..'-'..realm end
 if not enabled or not ready or read(UnitGUID(u))~=guid or grouped() then return skip('changed before request',spell) end
 -- Re-entrant dispatch protection. A normal return has no receipt. Explicit
 -- denial blocks duplicates of that instance, not a new buff for five minutes.
 if not recent[guid] then used=used+1 end
 recent[guid],denials[guid]=now+300,nil
 if not timer then timer=C_Timer.NewTimer(300,expire) end
 note('thankEmote','attempt',spell,used,'directed THANK')
 local ok,restricted=pcall(emote,'THANK',name,true)
 -- Both native ChatFrameEditBox branches treat true as restricted.
 if not ok or read(restricted)==true then
  recent[guid]=nil;used=used-1
  local count,oldest=0
  for key,d in pairs(denials) do
   count=count+1
   if not oldest or d.expires<denials[oldest].expires then oldest=key end
  end
  if count>=8 then denials[oldest]=nil end
  denials[guid]={id=id,throttle=now+2,expires=now+300}
  note('thankEmote',ok and 'restricted' or 'failed',spell,ok,ok and 'client restriction' or 'native call error')
 else
  note('thankEmote','unverified',spell,nil,'no recipient receipt')
 end
end
local lastEvidence,seen=0,0
local function update(data)
 if not visible(data) or issecretvalue and issecretvalue(data.isFullUpdate) or data.isFullUpdate then
  wipe(pending)
  note('thankInput','unverified',nil,nil,'restricted or full snapshot ignored')
  return
 end
 if next(pending) then
  if visible(data.removedAuraInstanceIDs) then
   for _,id in ipairs(data.removedAuraInstanceIDs) do if read(id) then pending[id]=nil end end
  end
  if visible(data.updatedAuraInstanceIDs) then
   for _,id in ipairs(data.updatedAuraInstanceIDs) do
    local entry=pending[read(id)]
    if entry then
     pending[id]=nil
     if GetTime()<entry.untilTime then apply({auraInstanceID=id,spellId=entry.spell},true) end
    end
   end
  end
 end
 if not visible(data.addedAuras) then return end
 seen=math.min(65535,seen+1)
 local now=GetTime()
 if seen==1 or now-lastEvidence>=10 then
  note('thankInput','observed',seen,#data.addedAuras,'player aura additions')
  lastEvidence=now
 end
 for _,added in ipairs(data.addedAuras) do
  if visible(added) then
   local id=read(added.auraInstanceID)
   if id then pending[id]=nil end
   local ok=pcall(apply,added)
   if not ok then note('thankSource','failed',nil,nil,'new aura read failed') end
  end
 end
end
local function arm()
 local wanted=enabled and IsPlayerInWorld() and not grouped()
 if wanted==ready then return end
 wipe(pending)
 ready=wanted
 if ready then frame:RegisterUnitEvent('UNIT_AURA','player') else frame:UnregisterEvent('UNIT_AURA') end
 local registered=ready
 if frame.IsEventRegistered then registered=frame:IsEventRegistered('UNIT_AURA') end
 note('thankWatch',not not registered==not not ready and 'observed' or 'mismatch',ready,registered,
  ready and 'solo' or not enabled and 'disabled' or grouped() and 'group' or 'outside world')
end
frame:SetScript('OnEvent',function(_,event,unit,data)
 if event=='UNIT_AURA' then
  if ready and unit=='player' then
   local ok=pcall(update,data)
   if not ok then note('thankSource','failed',nil,nil,'aura restriction or lookup failure') end
  end
 elseif event=='PLAYER_LEAVING_WORLD' then
  ready=false;wipe(pending);frame:UnregisterEvent('UNIT_AURA')
 elseif event=='PLAYER_LOGOUT' then
  if timer then timer:Cancel();timer=nil end
  wipe(recent);wipe(pending);wipe(denials);used=0;ready=false
  note('thankCleanup','observed',0,next(recent)==nil,'logout')
 else arm() end
end)
local function configure()
 local wanted=db('autoThank')==true
 note('thankConfig','observed',true,wanted,wanted and 'enabled' or 'opt-in disabled')
 if enabled==wanted then arm();return end
 enabled=wanted
 for _,event in ipairs({'GROUP_ROSTER_UPDATE','PLAYER_ENTERING_WORLD','PLAYER_LEAVING_WORLD','PLAYER_LOGOUT'}) do
  if enabled then frame:RegisterEvent(event) else frame:UnregisterEvent(event) end
 end
 arm()
end
db:RegisterCallback('OnDataLoaded',configure)
db:RegisterCallback('Settings/autoThank',configure)
configure()
