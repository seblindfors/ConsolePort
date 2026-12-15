-- Forever only. Static sites in the existing clipped map body, never unit positions.
if not CPAPI.IsCamelotVersion then return end
local _,env=...
local sites,counts=env.ForeverEncounterSites,env.ForeverEncounterCounts
local function note(...)
 if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint(...) end
end
local function public(value)
 if not issecretvalue or not issecretvalue(value) then return value end
end
local function numeric(n)
 return type(n)=='number' and n>0
end
local function instance()
 local _,kind,difficulty,_,_,_,_,id=GetInstanceInfo()
 kind=public(kind)
 if kind=='party' or kind=='raid' then return public(id),public(difficulty) end
end
-- Current-visit evidence cannot follow the player into a different copy.
local visit,mode,kills
local function records(count,fn,index)
 local results={}
 for i=1,count do
  local ok,name,_,dead,blocked
  if index then ok,name,_,dead=pcall(fn,index,i)
  else ok,name,_,dead,blocked=pcall(fn,i) end
  if not ok then note('bossLock','incomplete','readable encounters',i);return end
  name,dead=public(name),public(dead)
  if type(name)=='string' and name~='' and type(dead)=='boolean' and (index or public(blocked)==false) then
   results[name]=dead
  end
 end
 return results
end
local function lock(id)
 local now,difficulty=instance()
 if now==id then
  -- This list is available only in some instance contexts.
  if GetInstanceLockTimeRemaining and GetInstanceLockTimeRemainingEncounter then
   local ok,timeLeft,_,total=pcall(GetInstanceLockTimeRemaining)
   if ok and numeric(public(timeLeft)) and numeric(public(total)) and total<=128 then
    return records(total,GetInstanceLockTimeRemainingEncounter),nil,difficulty
   end
  end
  -- A character's saved raid may be different from the active run.
  return nil,nil,difficulty
 end
 if not (GetNumSavedInstances and GetSavedInstanceInfo) then return end
 local ok,n=pcall(GetNumSavedInstances)
 if not ok or not numeric(public(n)) or n>256 then return end
 local which,total,diff
 for i=1,n do
  local read,_,_,reset,d,active,_,_,_,_,_,count,_,_,map=pcall(GetSavedInstanceInfo,i)
  if not read then note('bossLock','incomplete','saved instances',i);return end
  if public(map)==id and public(active)==true and numeric(public(reset)) then
   if which then return end
   which,total,diff=i,public(count),public(d)
  end
 end
 if which and numeric(total) and total<=128 and numeric(diff) then
  return GetSavedInstanceEncounterInfo and records(total,GetSavedInstanceEncounterInfo,which) or nil,diff
 end
end

local function status(id,site,slot,states,diff,current)
 local ids=site[slot+1]
 if #ids==0 then return end
 local byName=states and states[site[slot]]
 for _,eid in ipairs(ids) do
  if current and current==mode and kills and visit==id and kills[eid] then return true end
  if diff and C_RaidLocks and C_RaidLocks.IsEncounterComplete then
   local ok,dead=pcall(C_RaidLocks.IsEncounterComplete,id,eid,diff)
   if not ok then note('bossLock','incomplete',id,eid)
   elseif public(dead)==true then return true end
  end
 end
 -- Only an explicit encounter row can prove an undefeated state.
 if states then return byName end
end

local function dismiss(pin)
 if GameTooltip:IsOwned(pin) then GameTooltip:Hide() end
end
local function tooltip(pin)
 local r=pin.site
 if not r or not pin:IsVisible() then return end
 GameTooltip:SetOwner(pin,'ANCHOR_RIGHT')
 GameTooltip:SetText(r[5],1,.82,0)
 if pin.first~=nil then GameTooltip:AddLine(pin.first and 'Defeated' or 'Undefeated',1,1,1) end
 if r[7] then
  GameTooltip:AddLine(r[7],1,.82,0)
  if pin.second~=nil then GameTooltip:AddLine(pin.second and 'Defeated' or 'Undefeated',1,1,1) end
 end
 GameTooltip:Show()
 local seen=GameTooltip:IsOwned(pin) and GameTooltip:IsShown()
 note('bossTooltip',seen and 'owner observed' or 'incomplete',pin.instance,pin.page,pin.index)
end

local normalFile,defeatedFile,markAtlas=137025,311232,'Map-MarkedDefeated'
-- Retail's encounter template adds DefeatedCross. Keep the world-map
-- skull distinct from the ordinary portrait fallback even without the atlas.
local function appearance(pin)
 local dead=pin.first==true and (not pin.site[7] or pin.second==true)
 local portrait=pin.site[4]>0 and pin.face:GetTexture() and pin.face:IsObjectLoaded()
 local file=dead and defeatedFile or normalFile
 local old=pin.cleared
 if old~=dead then
  pin.skull:SetTexture(file)
  pin.cleared=dead
 end
 pin.face:SetShown(not dead)
 pin.skull:SetShown(dead or not portrait)
 if pin.mark then pin.mark:SetShown(dead) end
 local valid=pin.skull:GetTextureFileID()==file and pin.skull:IsShown()==(dead or not portrait)
    and pin.face:IsShown()==not dead and pin.skull:GetAlpha()==1 and pin.face:GetAlpha()==1
    and not pin.face:IsDesaturated() and not pin.rim:IsDesaturated() and not pin.skull:IsDesaturated()
    and (not pin.mark or pin.mark:IsShown()==dead and pin.mark:GetAtlas()==markAtlas)
 if not valid then
  note('bossState','mismatch',pin.instance,pin.page,pin.index)
 elseif old~=dead and (dead or old) then
  note(dead and 'bossDefeat' or 'bossRestore','layers observed',pin.instance,pin.page,pin.index)
 end
 if dead and valid and pin.skull:IsObjectLoaded() then
  note('bossSkull','texture loaded',pin.instance,pin.page,pin.index)
 end
 return dead
end

function env.CreateInteriorBosses()
 if not sites or not counts then note('bossRegistration','incomplete','ForeverEncounterSites');return end
 local pins,used={},0
 local owner,body,focus,active,page,zoom
 local api={}
 local function refresh()
  if not active or used==0 or InCombatLockdown() then return end
  local states,diff,current=lock(active)
  local known,dead=0,0
  for i=1,used do
   local pin=pins[i]
   local r=pin.site
   pin.first=status(active,r,5,states,diff,current)
   pin.second=nil
   if r[7] then pin.second=status(active,r,7,states,diff,current) end
   if pin.first~=nil then known=known+1 end
   if pin.second~=nil then known=known+1 end
   if appearance(pin) then dead=dead+1 end
   if GameTooltip:IsOwned(pin) then tooltip(pin) end
  end
  note('bossEvidence',known>0 and 'lock or visit' or 'unknown',active,known,dead)
 end
 function api:Event(event,eid,_,difficulty,_,success)
  if event=='PLAYER_LEAVING_WORLD' or event=='PLAYER_ENTERING_WORLD' then
   visit,mode,kills=nil,nil,nil
  elseif event=='ZONE_CHANGED_NEW_AREA' and visit then
   local id,diff=instance()
   if id~=visit or diff~=mode then visit,mode,kills=nil,nil,nil end
  elseif event=='UPDATE_INSTANCE_INFO' then refresh()
  elseif event=='BOSS_KILL' or event=='ENCOUNTER_END' then
   if event=='ENCOUNTER_END' and public(success)~=1 then return end
   local id,diff=instance()
   eid=public(eid)
   if not id or not env.InteriorPages[id] or not numeric(eid) or not numeric(diff) then
    note('bossKill','unverified','instance and encounter');return
   end
   if event=='ENCOUNTER_END' and public(difficulty)~=diff then return end
   if visit~=id or mode~=diff then visit,mode,kills=id,diff,{} end
   if kills[eid] then return end
   kills[eid]=true
   note('bossKill','event observed',id,eid,diff)
   refresh()
  end
 end
 function api:Clear()
  for i=1,used do
   local pin=pins[i]
   dismiss(pin)
   pin:Hide()
   pin.face:SetTexture(nil)
   pin.rim:SetTexture(nil)
   pin.skull:SetTexture(nil)
   pin.cleared=nil
   if pin.mark then pin.mark:Hide() end
   pin.site,pin.instance,pin.page,pin.first,pin.second=nil,nil,nil,nil,nil
   if pin:IsShown() or GameTooltip:IsOwned(pin) or pin.rim:GetTexture() or pin.face:GetTexture() or pin.skull:GetTexture() then
    note('bossCleanup','incomplete',active,page,i)
   end
  end
  active,page,zoom,used=nil,nil,nil,0
 end
 local function create(i)
  local pin=CreateFrame('Button',nil,body)
  pins[i]=pin
  pin.index=i
  pin.InteriorMapOwner=owner
  pin:SetFrameLevel(body:GetFrameLevel()+1)
  pin:RegisterForClicks('LeftButtonUp','RightButtonUp')
  pin:RegisterForDrag('LeftButton')
  pin:EnableMouseWheel(true)
  pin:SetScript('OnEnter',tooltip)
  pin:SetScript('OnLeave',dismiss)
  for _,key in ipairs({'OnMouseWheel','OnClick','OnDragStart','OnDragStop'}) do
   pin:SetScript(key,owner:GetScript(key))
  end
  pin.OnSpecialClick=owner.OnSpecialClick
  pin.OnCancelClick=owner.OnCancelClick
  -- The Retail encounter pin uses a 50 x 49 rim and a centered 36 x 36 portrait.
  pin.skull=pin:CreateTexture(nil,'BACKGROUND')
  pin.face=pin:CreateTexture(nil,'BORDER')
  pin.rim=pin:CreateTexture(nil,'OVERLAY')
  if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(markAtlas) then
   pin.mark=pin:CreateTexture(nil,'OVERLAY',nil,2)
   pin.mark:SetAtlas(markAtlas)
   pin.mark:SetPoint('BOTTOMRIGHT',pin,'BOTTOMRIGHT',1,-1)
   pin.mark:Hide()
  end
  pin.skull:SetPoint('CENTER',pin,'CENTER',0,0)
  pin.face:SetPoint('CENTER',pin,'CENTER',0,0)
  pin.rim:SetAllPoints(pin)
  pin.rim:SetHorizTile(false)
  pin.rim:SetVertTile(false)
  return pin
 end
 local function place(pin,z)
  local r=pin.site
  -- Inherit the exact canvas transform. Cap growth and shrink at crowded sites.
  local width=math.min(38/z,r[3]*.91)
  pin:SetSize(width,width*.98)
  pin.face:SetSize(width*.72,width*.72)
  pin.skull:SetSize(width*.64,width*.64)
  if pin.mark then pin.mark:SetSize(width*.44,width*.44) end
 end
 function api:Scale(z)
  if used==0 or z==zoom then return end
  zoom=z
  for i=1,used do place(pins[i],z) end
 end
 function api:Show(view,canvas,selectNode,s)
  if active or InCombatLockdown() then return end
  owner,body,focus=view,canvas,selectNode
  active,page=s.id,s.page
  local key=active*100+page
  local factory,expected=sites[key],counts[key]
  if not factory then
   note('bossRegistration',expected and 'incomplete' or 'no sites',active,page,expected)
   return
  end
  local label,group=factory()
  if not s.selected or label~=s.selected.name or s.selected~=env.InteriorPages[active][page] then
   note('bossAssociation','mismatch',active,page,label);return
  end
  if type(group)~='table' or #group~=expected then
   note('bossRegistration','incomplete',active,page,expected)
   return
  end
  local names,locations={},{}
  for j,r in ipairs(group) do
   local x,y=r[1],r[2]
   if not (numeric(x) and x<1 and numeric(y) and y<1 and numeric(r[3])) then
    note('bossPosition','rejected',active,page,j)
   elseif names[r[5]] or locations[x*10000000+y] then
    note('bossDuplicate','rejected',active,page,j)
   else
    names[r[5]],locations[x*10000000+y]=true,true
    local pin=pins[used+1] or create(used+1)
    used=used+1
    pin.site,pin.instance,pin.page=r,active,page
    pin:ClearAllPoints()
    pin:SetPoint('CENTER',body,'TOPLEFT',x*1002,-y*668)
    pin.rim:SetTexture(522972)
    pin.rim:SetTexCoord(435/512,497/512,439/1024,500/1024)
    pin.skull:SetAlpha(1)
    pin.face:SetAlpha(1)
    if r[4]>0 and SetPortraitTextureFromCreatureDisplayID then
     local ok=pcall(SetPortraitTextureFromCreatureDisplayID,pin.face,r[4])
     if not ok then note('bossPortrait','rejected',active,page,j) end
    end
    pin:Show()
   end
  end
  self:Scale(s.zoom)
  refresh()
  if used==0 then note('bossRegistration','incomplete',active,page,expected);return end
  local generation=pins[1].site
  local function check(final)
   if used==0 or pins[1].site~=generation then return end
   local waiting,portraits=0,0
   for j=1,used do
    local pin=pins[j]
    local point,parent,corner,x,y=pin:GetPoint(1)
    local r=pin.site
    if pin.instance~=active or pin.page~=page or not pin:IsShown() or parent~=body or point~='CENTER'
       or corner~='TOPLEFT' or not x or math.abs(x-1002*r[1])>.05 or math.abs(y+668*r[2])>.05 then
     note('bossPosition','mismatch',active,page,j)
    end
    local dead=appearance(pin)
    if pin.rim:GetTextureFileID()~=522972 or pin.skull:GetTextureFileID()~=(dead and defeatedFile or normalFile) then
     note('bossArt','mismatch',active,page,j)
    elseif not pin.rim:IsObjectLoaded() or not pin.skull:IsObjectLoaded() or dead and pin.mark and not pin.mark:IsObjectLoaded() then waiting=waiting+1 end
    if not dead and r[4]>0 and pin.skull:IsShown() then portraits=portraits+1 end
   end
   if not final and (waiting>0 or portraits>0) then
    C_Timer.After(1.5,function() check(true) end)
   else
    if waiting>0 then note('bossArt','incomplete',active,page,waiting) end
    if portraits>0 then note('bossPortraitLoad','unverified',active,page,portraits) end
   end
   note('bossRegistration',used==expected and 'anchors checked' or 'incomplete',active,page,used)
   note('bossPixels','unverified',active,page,waiting)
  end
  RunNextFrame(function() check(false) end)
 end
 function api:Navigate(node,key,s)
  if not owner or not node or node~=owner and node.InteriorMapOwner~=owner then return end
  if s.zoom==1 and used>0 and (key=='LEFT' or key=='RIGHT' or key=='DOWN') then
   local pos=node==owner and (key=='LEFT' and 1 or 0) or node.index
   local target=pins[(pos+(key=='LEFT' and -2 or 0))%used+1]
   focus(target,'encounter')
   if env.Cursor and env.Cursor:IsShown() then
    if env.Cursor:GetCurrentNode()~=target then note('bossFocus','mismatch',active,page,target.index)
    elseif not GameTooltip:IsOwned(target) then tooltip(target) end
   end
   return true
  end
  if node~=owner then
   focus(owner,'canvas')
   if key=='UP' and s.zoom==1 then return true end
  end
 end
 function api:Owns(node)
  return owner and node and node.InteriorMapOwner==owner
 end
 return api
end
