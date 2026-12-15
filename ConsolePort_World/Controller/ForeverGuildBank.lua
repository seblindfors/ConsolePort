-- Forever only. Observe Blizzard's own tab requests. Never query, select
-- or transact on the player's behalf. One guild inside the character index.
local env=CPAPI.GetEnv(...)
if not CPAPI.IsCamelotVersion then return end
local A=env.Adventure
local guild={}
A.Guild=guild
local function note(...)
 if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint(...) end
end
local function read(fn,...)
 if not fn then return end
 local ok,a,b,c,d,e=pcall(fn,...)
 if not ok then return end
 return CPAPI.Scrub(a),CPAPI.Scrub(b),CPAPI.Scrub(c),CPAPI.Scrub(d),CPAPI.Scrub(e)
end
local function owner()
 local member=read(IsInGuild)
 if member==false then return nil,'No guild' end
 local name,_,rank,realm=read(GetGuildInfo,'player')
 local guid=read(UnitGUID,'player')
 if not member or not name or name=='' or not guid or not rank then return nil,'Guild unavailable' end
 if not realm or realm=='' then realm=read(GetRealmName) end
 if not realm or realm=='' then return nil,'Guild unavailable' end
 local club=read(C_Club and C_Club.GetGuildClubId)
 return guid..'/'..realm..'/'..name,rank,club and tostring(club)
end
local visiting,active,waiting,inspect,selected
local live,pending,grants={},{},{}
local frame=CreateFrame('Frame')
local function clear()
 wipe(live);wipe(pending);wipe(grants)
 active,waiting,selected=nil,nil,nil
 frame:UnregisterEvent('ITEM_DATA_LOAD_RESULT')
end
local function identify()
 local identity,rank,club=owner()
 local saved=ConsolePortPersonalBankIndex and ConsolePortPersonalBankIndex.Guild
 if saved and (type(saved)~='table' or saved.owner~=identity and identity or rank=='No guild'
    or identity and (saved.rank~=rank or club and saved.club and club~=saved.club or type(saved.tabs)~='table')) then
  ConsolePortPersonalBankIndex.Guild=nil
  clear();saved=nil
  note('guildOwner','restored',false,false,'previous membership discarded')
 end
 if not identity or saved and saved.club and not club then
  clear()
  return nil,identity and 'Guild identity pending' or rank
 end
 if not saved then
  saved={owner=identity,rank=rank,club=club,tabs={}}
 elseif club then saved.club=club end
 return saved
end
local function info(id)
 local name,icon,view=read(GetGuildBankTabInfo,id)
 if type(name)=='string' and name~='' then return name,icon,view==true or view==1 end
 if view==false then return nil,nil,false end
end
local function count()
 local n=read(GetNumGuildBankTabs)
 if type(n)=='number' and n>=1 and n<=8 and n==math.floor(n) then return n end
end
local function deny(saved,id)
 grants[id],live[id],pending[id],saved.tabs[id]=nil,nil,nil,nil
end
local function permitted(saved,id)
 local name,icon,view=info(id)
 if view==false then
  deny(saved,id)
 elseif view and name then
  local tab=saved.tabs[id]
  if tab and name~=tab.name then deny(saved,id) end
  return true,name,icon
 elseif not visiting and grants[id]==saved and not count() then
  -- Some clients drop all tab metadata on close. This grant expires at
  -- a membership/permission event or reload. Saved data cannot grant access.
  local tab=saved.tabs[id]
  if tab then return true,tab.name,tab.icon end
 end
 return view
end
local function refresh()
 if inspect then A.Changed('Bank') end
end
function guild.Inspect(on)
 inspect=on
 if not on then selected=nil end
end
function guild.Select(id) selected=id end
local function describe(saved)
 if not saved then return end
 local n=count() or saved.total
 if not n then return end
 local list,first={}
 for i=1,n do
  local allowed,name,icon=permitted(saved,i)
  list[i]={id=i,name=name or ('Tab '..i),icon=icon,view=allowed}
  if allowed then first=first or i end
 end
 if not (selected and list[selected] and list[selected].view) then selected=first end
 return list
end
function guild.View()
 if read(C_GuildBank and C_GuildBank.IsGuildBankEnabled)==false then return nil,nil,'Guild Bank unavailable' end
 local saved,reason=identify()
 local list=describe(saved)
 if not list then
  note('guildView','unverified',nil,nil,reason or 'No tab information')
  return nil,nil,reason or 'Visit the Guild Bank to load tabs'
 end
 if not selected then
  note('guildView','restricted',#list,0,'no readable tabs')
  return list,nil,'No verified tab access'
 end
 local tab=saved.tabs[selected]
 local state=waiting and waiting.tab==selected and 'Incomplete' or pending[selected] and 'Loading'
 local mode=state or (tab and (visiting and active==selected and live[selected]==tab and 'Live' or 'Cached')) or 'Not loaded'
 note('guildView','observed',selected,tab and #tab.rows,mode)
 return list,selected,mode,tab
end

local function waitForLink(tab,id)
 waiting={tab=tab,id=id}
 if id then frame:RegisterEvent('ITEM_DATA_LOAD_RESULT') end
end
local function capture(tab,retry)
 if not visiting or tab~=read(GetCurrentGuildBankTab) then return end
 local saved=identify()
 local n=count()
 if not saved or not n or tab>n then
  live[tab]=nil
  note('guildSnapshot','unverified',tab,n,'bank identity or tab list unavailable')
  return
 end
 local allowed,name,icon=permitted(saved,tab)
 if not allowed or not name then live[tab]=nil;note('guildSnapshot','restricted',tab,nil,'no view permission');return end
 local requested=pending[tab]
 if not (requested or live[tab] or retry) then return end
 live[tab]=nil
 waiting=nil;frame:UnregisterEvent('ITEM_DATA_LOAD_RESULT')
 local rows={}
 for slot=1,98 do
  local ok,texture,quantity,locked,_,quality=pcall(GetGuildBankItemInfo,tab,slot)
  local linkOK,link=pcall(GetGuildBankItemLink,tab,slot)
  if not ok or not linkOK or issecretvalue and (issecretvalue(link) or issecretvalue(texture)
    or issecretvalue(quantity) or issecretvalue(locked)) then
   waitForLink(tab)
   note('guildSnapshot',ok and linkOK and 'restricted' or 'failed',tab,slot,'native slot unavailable')
   return
  end
  if locked or
    ((texture or link or quantity and quantity>0) and
     (not texture or not link or not quantity or quantity<1 or not link:find('item:%d+'))) then
   local id=link and tonumber(link:match('item:(%d+)'))
   waitForLink(tab,not retry and id)
   note('guildSnapshot','incomplete',tab,slot,'partial item read, previous snapshot retained')
   return
  end
  if link then rows[#rows+1]={link=link,count=quantity,slot=slot,bag=tab,quality=CPAPI.Scrub(quality),icon=texture} end
 end
 -- The native slot-change event has no tab ID. A late response after a
 -- tab switch cannot certify that the newly selected tab is empty.
 if #rows==0 and (active~=tab or requested=='overlap') then
  waitForLink(tab);note('guildSnapshot','unverified',tab,nil,'ambiguous empty response');return
 end
 local key,rank,club=owner()
 local verified=key==saved.owner and rank==saved.rank and club==saved.club
  and read(GetCurrentGuildBankTab)==tab and permitted(saved,tab)
 if not verified then note('guildSnapshot','restricted',tab,nil,'owner or access changed');return end
 local entry={name=name,icon=icon,rows=rows,time=time()}
 saved.tabs[tab],saved.total=entry,n
 ConsolePortPersonalBankIndex=ConsolePortPersonalBankIndex or {}
 ConsolePortPersonalBankIndex.Guild=saved
 grants[tab],live[tab],pending[tab]=saved,entry,nil
 note('guildSnapshot',ConsolePortPersonalBankIndex.Guild.tabs[tab]==entry and 'confirmed' or 'mismatch',tab,#rows,'complete readable tab')
end
local function receive(tab,retry)
 local ok=pcall(capture,tab,retry)
 if not ok then
  live[tab]=nil;waitForLink(tab)
  note('guildSnapshot','failed',tab,nil,'slot read failed')
 end
 refresh()
end
local scoped={'GUILDBANKBAGSLOTS_CHANGED','GUILD_ROSTER_UPDATE'}
local function open()
 if visiting then return end
 visiting=true
 for _,e in ipairs(scoped) do frame:RegisterEvent(e) end
 note('guildVisit','observed',nil,count(),'native guild bank')
end
local function request(tab)
 if type(tab)~='number' or tab<1 or tab>8 then return end
 if not visiting then
  if not (GuildBankFrame and GuildBankFrame:IsShown()) then return end
  open()
 end
 local overlap=active and active~=tab and pending[active]
 if active~=tab then
  waiting=nil;frame:UnregisterEvent('ITEM_DATA_LOAD_RESULT')
  wipe(pending)
 end
 active=tab
 pending[tab]=overlap and 'overlap' or 'requested'
 live[tab]=nil
 note('guildSnapshot','attempt',tab,nil,'native tab request')
 refresh()
end
local function close()
 if not visiting then return end
 if next(pending) then note('guildSnapshot','unverified',active,nil,'closed without complete data') end
 visiting,active,waiting=nil,nil,nil;wipe(pending);wipe(live)
 for _,e in ipairs(scoped) do frame:UnregisterEvent(e) end
 frame:UnregisterEvent('ITEM_DATA_LOAD_RESULT')
 note('guildVisit','restored',false,not not visiting,'listeners released')
 refresh()
end
local banker=Enum.PlayerInteractionType and Enum.PlayerInteractionType.GuildBanker
frame:SetScript('OnEvent',function(_,event,id,ok)
 if event=='PLAYER_INTERACTION_MANAGER_FRAME_SHOW' or event=='PLAYER_INTERACTION_MANAGER_FRAME_HIDE' then
  if id~=banker then return end
  event=event=='PLAYER_INTERACTION_MANAGER_FRAME_SHOW' and 'GUILDBANKFRAME_OPENED' or 'GUILDBANKFRAME_CLOSED'
 end
 if event=='GUILDBANKFRAME_OPENED' then open();refresh()
 elseif event=='GUILDBANKFRAME_CLOSED' then close()
 elseif event=='GUILDBANKBAGSLOTS_CHANGED' then
  local tab=read(GetCurrentGuildBankTab)
  if tab and active==tab then receive(tab) end
 elseif event=='ITEM_DATA_LOAD_RESULT' then
  if waiting and waiting.id==id then
   frame:UnregisterEvent(event)
   if ok then receive(waiting.tab,true) end
  end
 elseif event=='PLAYER_GUILD_UPDATE' or event=='GUILDBANK_UPDATE_TABS' or event=='GUILD_ROSTER_UPDATE' then
  if event=='PLAYER_GUILD_UPDATE' and id and id~='player' then return end
  if event~='GUILD_ROSTER_UPDATE' then wipe(grants) end
  if event=='PLAYER_GUILD_UPDATE' then clear() end
  local saved,reason=identify()
  if saved and ConsolePortPersonalBankIndex and ConsolePortPersonalBankIndex.Guild==saved then
   local n=count()
   for tab in pairs(saved.tabs) do
    if n and tab>n then deny(saved,tab) else permitted(saved,tab) end
   end
   if n then saved.total=n end
  end
  note('guildOwner',saved and 'observed' or 'unverified',nil,saved~=nil,reason or 'permissions checked')
  refresh()
 end
end)
for _,e in ipairs({'GUILDBANKFRAME_OPENED','GUILDBANKFRAME_CLOSED','GUILDBANK_UPDATE_TABS','PLAYER_GUILD_UPDATE'}) do
 if CPAPI.IsEventValid(e) then frame:RegisterEvent(e) end
end
if banker then
 frame:RegisterEvent('PLAYER_INTERACTION_MANAGER_FRAME_SHOW')
 frame:RegisterEvent('PLAYER_INTERACTION_MANAGER_FRAME_HIDE')
end
if hooksecurefunc and QueryGuildBankTab then hooksecurefunc('QueryGuildBankTab',request)
else note('guildSnapshot','unverified',nil,nil,'native requests unavailable') end
