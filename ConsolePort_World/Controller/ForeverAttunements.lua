-- Forever-only. Read the current character every time the dashboard opens.
-- The catalogue defines the route. Neither instance visits nor keys held by
-- another player are evidence that this character has finished a quest.
if not CPAPI.IsCamelotVersion then return end
local env=CPAPI.GetEnv(...)
local A=env.Adventure
local function note(...)
 if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint(...) end
end
local book=env.ForeverAccess
if not book then note('accessBook','incomplete','catalogue',nil,'missing module');return end
local routes,steps=book.routes,book.steps
local T={events={'PLAYER_ENTERING_WORLD','PLAYER_LEAVING_WORLD','PLAYER_LEVEL_UP','QUEST_ACCEPTED',
 'QUEST_TURNED_IN','QUEST_REMOVED','QUEST_DATA_LOAD_RESULT','UPDATE_FACTION','BAG_UPDATE_DELAYED','ADDON_LOADED'}}
local watched,lookup={},{}
local count=0
for _,r in ipairs(routes) do
 local valid=type(r.name)=='string' and not lookup[r.id] and r.key and r.hint
 for _,f in ipairs({'Both','Alliance','Horde'}) do
  for _,id in ipairs(r[f] or {}) do
   local s=steps[id]
   if not s or not s[5] or not s[3] or not s[2] then valid=false
   else
    watched[id]=r.id
    if s.alt then watched[s.alt]=r.id end
   end
  end
 end
 if valid then lookup[r.id]=r;count=count+1
 else note('accessBook','mismatch',r.id,nil,'invalid definition') end
end
note('accessBook',count==12 and 'observed' or 'incomplete',12,count,'routes including access notes')
A.Access=T
local function public(v)
 if issecretvalue and issecretvalue(v) then return nil end
 return v
end
local function query(fn,...)
 if type(fn)~='function' then return nil end
 local ok,v=pcall(fn,...)
 if not ok then note('accessRead','failed',nil,nil,'native lookup');return nil end
 return public(v)
end
local function boolean(v)
 if type(v)=='boolean' then return v end
end
local function item(id)
 local n=query(C_Item and C_Item.GetItemCount or GetItemCount,id,false)
 if type(n)=='number' and n>=0 then return n end
end
local function label(s)
 return type(s)=='string' and s~='' and s or nil
end
local function color(code,text)
 return '|cff'..code..text..'|r'
end
local function mark(state)
 return state=='done' and '|TInterface\\RaidFrame\\ReadyCheck-Ready:15:15|t'
  or state=='active' and color('ffd252','Active') or state=='later' and color('a6a6a6','Remaining') or color('c2d2e0','?')
end
local owner,faction,history,loading,flags,provenance
local previous,pending,conflicts={},{},{}
local live,refresh,expanded,playerLevel
local function change(kind,state,tag)
 if previous[kind]~=state then
  previous[kind]=state
  local channel=kind=='source' and 'accessSource' or kind=='Questie' and 'accessProvider'
   or kind=='history' and 'accessHistory' or kind=='alternative' and 'accessAlternative'
   or kind=='summary' and 'accessSummary' or 'accessState'
  note(channel,'observed',kind,state,tag)
 end
end
local function reset()
 owner,faction,history,expanded,playerLevel=nil,nil,nil,nil,nil
 wipe(previous);wipe(pending);wipe(conflicts)
end
-- Optional, read-only enrichment. Never import an unknown Questie module:
-- the loader creates an empty one on a miss. Only read the audited adapter.
local registered,listener,adapter,active,lib,clientQuestie
local function questieFailure()
 if pending.failure then return end
 pending.failure=true
 adapter=nil;active=nil;lib=nil
 note('accessQuestie','failed',nil,nil,'incompatible provider')
end
local function optional(fn,...)
 if pending.failure or type(fn)~='function' then return nil end
 local ok,v=pcall(fn,...)
 if ok then return public(v) end
 questieFailure()
end
local function changed(id)
 if live and refresh and (not id or watched[id]) then refresh() end
end
local function connect()
 local q=type(Questie)=='table' and Questie
 local api=q and type(q.API)=='table' and q.API
 local addons=C_AddOns
 if pending.failure then
  adapter,active,lib=nil,nil,nil
  change('Questie','unsupported','native only');return
 end
 if not api or addons and addons.IsAddOnLoaded and not query(addons.IsAddOnLoaded,'Questie') then
  clientQuestie,adapter,active,lib=nil,nil,nil,nil
  change('Questie','unavailable','native only')
  return
 end
 if api.isReady~=true then
  if registered~=api and type(api.RegisterOnReady)=='function' then
   registered=api
   optional(api.RegisterOnReady,function()changed()end)
  end
  clientQuestie,adapter,active,lib=nil,nil,nil,nil
  change('Questie','pending','native only')
  return
 end
 if listener~=api and type(api.RegisterForQuestUpdates)=='function' then
  listener=api
  optional(api.RegisterForQuestUpdates,changed)
 end
 if clientQuestie~=q then
  clientQuestie,active,lib=q,nil,nil
  local version=optional(addons and addons.GetAddOnMetadata or GetAddOnMetadata,'Questie','Version')
  adapter=version=='12.20.0'
  if adapter and type(QuestieLoader)=='table' then
   active=optional(QuestieLoader.ImportModule,QuestieLoader,'ActiveQuests')
  end
 end
 if not lib and not pending.failure and type(GetLibQuestieDB)=='function' and (not addons or not addons.IsAddOnLoaded or query(addons.IsAddOnLoaded,'QuestieDB')) then
  local data=optional(GetLibQuestieDB,6,'ConsolePort_World')
  if type(data)=='table' and type(data.Quest)=='table' and type(data.Quest.Get)=='function' then lib=data end
 end
 change('Questie',adapter and 'ready' or lib and 'metadata only' or 'unsupported','optional contract')
end
local function historyView()
 if pending.failure or not adapter or not clientQuestie or not owner then return end
 local db=rawget(clientQuestie,'db')
 if type(db)~='table' then return end
 local keys,char=rawget(db,'keys'),rawget(db,'char')
 local name,realm=query(UnitName,'player'),query(GetRealmName)
 if type(name)~='string' or type(realm)~='string' or type(keys)~='table' or type(char)~='table' then return end
 if keys.char~=name..' - '..realm then
  change('character','Questie scope rejected','different character')
  return
 end
 local completed=rawget(char,'complete')
 if type(completed)=='table' then return completed end
end
local function field(id,key)
 if not lib then return end
 return optional(lib.Quest.Get,id,key)
end
local function extra(id,step)
 if not lib then return end
 local giver=field(id,'startedBy')
 local npc=type(giver)=='table' and type(giver[1])=='table' and not giver[1][2] and giver[1][1]
 local fn=lib and type(lib.Npc)=='table' and lib.Npc.Get
 if not fn or not npc or step[4]:find('%d+%.') or step[4]:find('patrol') then return end
 local name=optional(fn,npc,'name')
 local points=optional(fn,npc,'spawns')
 if not label(name) or name~=step[3] or type(points)~='table' then return end
 local zone,group=next(points)
 if not zone or next(points,zone) or type(group)~='table' or #group~=1 then return end
 -- These four areas changed map bounds. Without coordinate provenance
 -- a second projection is as misleading as reporting an Era position.
 if zone==215 or zone==139 or zone==44 or zone==1519 then return end
 local pos=group[1]
 local x,y=type(pos)=='table' and pos[1],type(pos)=='table' and pos[2]
 if type(x)=='number' and type(y)=='number' and x>0 and y>0 and x<=100 and y<=100 then
  return ('  (Questie %.1f, %.1f)'):format(x,y)
 end
end
local function activeRecord(id)
 if not adapter or type(active)~='table' or type(active.Get)~='function' or not flags then return end
 local a=optional(active.Get,id)
 if type(a)=='table' and a.questId==id then return a end
end
local function conflict(id,reason)
 if conflicts[id]~=reason then
  conflicts[id]=reason
  note('accessConflict','mismatch',id,'native retained',reason)
 end
end
local function quest(id)
 local q=C_QuestLog or {}
 if not owner then return 'unknown' end
 local now=boolean(query(q.IsOnQuest,id))
 local done=boolean(query(q.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted,id))
 if pending.completed and pending.completed[id] and done==nil then done=true end
 local other=flags and rawget(flags,id)==true
 if other and (now or done==false) then conflict(id,'Questie completion') end
 if now then
  if done then conflict(id,'active and flagged') end
  return 'active'
 end
 if done then
  if activeRecord(id) then conflict(id,'Questie still active') end
  return 'done'
 end
 if done==false and history and now==false then
  if activeRecord(id) then conflict(id,'Questie still active') end
  return 'later'
 end
 if now==nil and activeRecord(id) then provenance='Questie log';return 'active' end
 if other and done==nil then provenance='Questie history';return 'done' end
 return 'unknown'
end
local function stage(id)
 local s=steps[id]
 local state=quest(id)
 if s.alt then
  local alt=quest(s.alt)
  if alt=='done' or alt=='active' and state~='done' then return alt,s.alt end
  if state=='later' and alt=='unknown' then state='unknown' end
 end
 return state,id
end
local function inspect(r)
 local path=r.Both or r[faction]
 local owned=owner and r.item~=0 and item(r.item) or nil
 local result={path=path,owned=owned,states={},actual={},done=0,total=path and #path}
 if not path then return result end
 local started,missing=false,false
 for i,id in ipairs(path) do
  local state,actual=stage(id)
  if steps[id].alt then change('alternative',actual,state) end
  result.states[i],result.actual[i]=state,actual
  if state=='done' then result.done=result.done+1 end
  if state=='active' or state=='done' then started=true end
  if state=='unknown' then missing=true end
 end
 local completed=result.states[#path]=='done'
 if r.id==3052 then
  -- The last ID is an award record, not a third verified quest in the chain.
  result.total=nil
  result.gem=owner and item(277154)
  result.shards={}
  for i,id in ipairs({277172,277175,277174,277178,277179}) do
   local has=owner and item(id)
   result.shards[i]=has
   if has and has>0 then started=true elseif not has then missing=true end
  end
  if not result.gem then missing=true end
  if result.gem and result.gem>0 then started=true end
 end
 if owned and owned>0 then started=true end
 if not owned then missing=true end
 result.status=completed and 'Completed' or started and 'In Progress' or missing and 'Unknown' or 'Not Started'
 if completed and result.total then
  -- A verified terminal hand-in proves the route despite missing older records.
  -- Do not paint individual unseen historical steps as confirmed.
  if result.done~=result.total then result.total=nil end
 elseif missing then result.total=nil end
 if result.total and result.done>result.total then note('accessProgress','mismatch',r.id,result.done,'route count') end
 return result
end
local function detail(r,tag,text,state)
 return {access=r.id,tag=tag,text=text,detail=true,state=state}
end
local function objectives(id,add)
 local q=C_QuestLog or {}
 if query(q.ReadyForTurnIn or q.IsComplete,id) then
  add('turn'..id,'Ready to turn in. Completion follows the hand-in.','active')
  return
 end
 local native=query(q.GetQuestObjectives,id)
 local num=0
 if type(native)=='table' then
  for i,t in ipairs(native) do
   local text=label(public(t.text))
   local n,max=public(t.numFulfilled),public(t.numRequired)
   if type(n)=='number' and type(max)=='number' and max>0 and not (text or ''):match('%d+%s*/%s*%d+') then
    text=(text or 'Objective '..i)..'    '..n..'/'..max
   end
   if text then
    num=num+1
    add('obj'..id..'/'..i,text,public(t.finished) and 'done' or 'active')
   end
  end
 end
 if num>0 then return end
 local record=activeRecord(id)
 local goals=record and type(record.quest)=='table' and record.quest.Objectives
 if type(goals)=='table' then
  for i,g in ipairs(goals) do
   if type(g)=='table' and label(g.Description) then
    num=num+1
    add('obj'..id..'/'..i,g.Description..'  (Questie)',g.Completed==true and 'done' or 'active')
   end
  end
 end
 if num==0 then
  local info=field(id,'objectivesText')
  if type(info)=='table' and label(info[1]) and #info[1]<=154 then add('task'..id,info[1]..'  (Questie)','active');num=1 end
 end
 if num>0 then provenance='Questie objectives' end
end
local function material(add,id,name,need)
 local n=item(id)
 add('item'..id,name..'    '..(n or '?')..'/'..need,n and (n>=need and 'done' or 'active') or 'unknown')
end
local function prison(r,p,add)
 if p.status=='Completed' then return end
 if p.states[1]~='done' and p.states[2]~='active' and p.states[2]~='done' and not (p.gem and p.gem>0) then
  for i,boss in ipairs({'Chillhowl','Elder Tangleclaw','Khalith the Dreadspinner','Well of Sorrow','Amethrax'}) do
   local n=p.shards[i]
   add('shard'..i,boss..'  ·  Corrupted shard '..(n or '?')..'/1',n and (n>0 and 'done' or 'active') or 'unknown')
  end
 else
  if p.states[2]~='done' then
   local data=query(C_Reputation and C_Reputation.GetFactionDataByID,2819)
   local rank=type(data)=='table' and public(data.reaction)
   if type(rank)~='number' and GetFactionInfoByID then
    local ok,_,_,standing=pcall(GetFactionInfoByID,2819)
    rank=ok and public(standing)
   end
   local known=type(rank)=='number' and rank>=1 and rank<=8
   add('watchers','The Watchers  ·  '..(known and (_G['FACTION_STANDING_LABEL'..rank] or rank) or '?')..
    '  /  Honored for Nelanna Keeneye’s filigree',known and (rank>=6 and 'done' or 'active') or 'unknown')
   material(add,277153,'Intricate Filigree',1)
   material(add,12360,'Arcanite Bar',2)
   material(add,16203,'Greater Eternal Essence',1)
  end
 end
end
local function details(r,p,rows)
 local function add(tag,text,state) rows[#rows+1]=detail(r,tag,text,state) end
 add('condition',r.hint,'info')
 if r.item~=0 then
  add('key',r.key..'  ·  '..(not p.owned and 'Inventory unavailable' or p.owned>0 and 'Carried' or 'Not currently carried'),p.owned and p.owned>0 and 'done' or 'info')
 end
 if not p.path then
  if r.Alliance then add('faction','Waiting for character faction.','unknown') end
  return
 end
 local nextGroup,waiting,open
 for i,id in ipairs(p.path) do
  local s,state,actual=steps[id],p.states[i],p.actual[i]
  local eligible=not open or (s.parallel and s.parallel==nextGroup)
  if state~='done' and not open then open=true;nextGroup=s.parallel end
  if state=='unknown' then waiting=true end
  local nextStep=eligible and not waiting and state=='later' and p.status~='Completed'
  if r.id==3052 and id==97252 then
   if state~='done' then add(id,s[5],'unknown') end
  else
   local tint=nextStep and 'active' or state
   local lead=nextStep and 'Next' or mark(state)
   local name=label(query(C_QuestLog and C_QuestLog.GetTitleForQuestID,actual)) or s[1] or label(field(actual,'name'))
   local place=s[4]
   local coords=(state=='active' or nextStep) and extra(actual,s)
   if coords then place=place..coords;provenance='Questie location' end
   local level=s[2]
   local line=lead..'  '..name..'  ·  '..(playerLevel and playerLevel<level and color('ff9876','Lv '..level) or 'Lv '..level)
   add(id,line..'\n'..s[3]..'  ·  '..place,tint)
   if state~='done' and p.status~='Completed' then
    add('guide'..id,s[5],tint)
    if state=='active' then objectives(actual,add) end
   end
   if id==96265 then prison(r,p,add) end
  end
 end
end
local function line(r,p)
 local status=p.status
 local progress=''
 local action=expanded==r.id and 'Collapse' or 'Expand'
 if p.total then progress=('    %d/%d   %d%%'):format(p.done,p.total,math.floor(p.done*100/p.total)) end
 local state=status or (r.Alliance and 'Unknown' or r.item==0 and 'Open entry' or not p.owned and 'Unknown' or p.owned>0 and 'Carried' or 'Not carried')
 return {access=r.id,tag='route',title=r.name,kind=r.kind,action=action,state=state,
  text=r.name..'  ·  '..r.kind,amount=state..progress,icon=r.raid and 'Raid' or 'Dungeon',
  current=p.total and p.done,target=p.total,done=status=='Completed'}
end
local dirty,cache={},{}
local function dirtyAll() wipe(cache);wipe(dirty) end
local function prepare()
 local guid=not loading and query(UnitGUID,'player') or nil
 local side=guid and query(UnitFactionGroup,'player') or nil
 if guid~=owner or side~=faction then
  reset();dirtyAll()
  owner,faction=guid,side
  note('accessOwner',guid and 'observed' or 'unverified',nil,side,'scope reset')
 end
 playerLevel=playerLevel or query(UnitLevel,'player')
 connect()
 flags=historyView()
 if not history and owner and not pending.checked then
  local completed=query(C_QuestLog and C_QuestLog.GetAllCompletedQuestIDs)
  history=type(completed)=='table' and next(completed)~=nil
  if history and not (C_QuestLog.IsQuestFlaggedCompleted or IsQuestFlaggedCompleted) then
   pending.completed={}
   for _,id in ipairs(completed) do if watched[id] then pending.completed[id]=true end end
  end
  pending.checked=true
 end
 provenance=nil
end
local function draw(section,rows,first,last,title)
 local completed,total=0,0
 for i=first,last do
  local r=routes[i]
  if lookup[r.id] then
   local result=cache[r.id]
   if not result or dirty[r.id] then
    local source=provenance
    provenance=nil
    result=inspect(r);result.source=provenance;provenance=provenance or source;cache[r.id]=result;dirty[r.id]=nil
    local state=result.status or (r.item~=0 and (result.owned or '?') or 'entry')
    change(r.id,tostring(state)..'/'..result.done, 'character progress')
   end
   provenance=provenance or result.source
   if r.Both or r.Alliance then total=total+1 end
   if result.status=='Completed' then completed=completed+1 end
  end
 end
 local heading=title..(total>0 and ('    %d/%d Completed'):format(completed,total) or '')
 section(heading)
 for i=first,last do
  local r=routes[i]
  local result=cache[r.id]
  if result then
   local start=#rows+1
   rows[start]=line(r,result)
   if expanded==r.id then details(r,result,rows) end
   for j=start,#rows do rows[j].section=heading end
  end
 end
 return completed
end
function T.Build(section,rows)
 prepare()
 local initial=#rows
 local complete=draw(section,rows,1,5,'Attunements')
 draw(section,rows,6,12,'Other keys, shortcuts and raid access')
 if owner and query(UnitGUID,'player')~=owner then
  for n=#rows,initial+1,-1 do rows[n]=nil end
  reset();dirtyAll();flags=nil
  note('accessOwner','mismatch',nil,nil,'character changed during read')
  return
 end
 change('history',history and 'available' or 'unknown','native flags')
 if provenance then change('source',provenance,'supplement')
 else change('source','native and catalogue','provider') end
 change('summary',complete,'five tracked routes')
 flags=nil
end
function T.Toggle(id)
 if live and lookup[id] then
  expanded=expanded~=id and id or nil
  note('accessExpand','requested',id,expanded~=nil,'dashboard')
  return expanded
 end
end
function T.Open(fn)
 live=true;refresh=fn;dirtyAll();wipe(pending)
end
function T.Close()
 if not live then return end
 live=false;refresh=nil;flags=nil;loading=nil;reset();dirtyAll()
 note('accessCleanup','observed',0,next(cache)==nil and not expanded and not owner,'view closed')
end
function T.Event(event,id)
 if event=='PLAYER_LEAVING_WORLD' then loading=true;reset()
 elseif event=='PLAYER_ENTERING_WORLD' then loading=false;reset()
 elseif event=='PLAYER_LEVEL_UP' then playerLevel=id
 elseif event=='ADDON_LOADED' and id~='Questie' and id~='QuestieDB' then return false
 elseif event=='QUEST_DATA_LOAD_RESULT' and not watched[id] then return false
 elseif event=='UPDATE_FACTION' then dirty[3052]=true;return expanded==3052
 elseif event=='QUEST_ACCEPTED' or event=='QUEST_REMOVED' or event=='QUEST_TURNED_IN' then
  if watched[id] then
   dirty[watched[id]]=true
   if pending.completed or not history then pending.checked=nil;history=nil;pending.completed=nil;dirtyAll() end
  end
  return watched[id]~=nil
 elseif event=='QUEST_LOG_UPDATE' and (not history or pending.completed) then
  pending.checked=nil;pending.completed=nil;history=nil
 end
 dirtyAll()
 return true
end
function T.Invalidate(id)
 if not id then dirtyAll() elseif watched[id] then dirty[watched[id]]=true end
end
