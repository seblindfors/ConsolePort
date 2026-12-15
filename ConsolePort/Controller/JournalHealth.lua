-- Observation only. Never invoke an action or change a binding from this module.
local _, db = ...
local H = {}
CPAPI.JournalHealth = H
local store, session, frame, stats, owner, finding, trace
local handlers, opportunities, pending, listeners = {}, {}, {}, {}
local settings = {
 CONFIRM_SUMMON={'retailGroupSummon'}, TALKINGHEAD_REQUESTED={'hideTalkingHead'},
 BANKFRAME_OPENED={'retailDepositReagents','retailDepositWarbound'},
 PLAYER_DEAD={'retailReleasePvP'}, READY_CHECK={'retailAcceptReady'},
 MAIL_SHOW={'retailCollectMail'}, QUEST_ACCEPT_CONFIRM={'retailShareAccept'},
 MERCHANT_SHOW={'retailPersonalRepair','retailGuildRepair'}, GOSSIP_SHOW={'retailSingleGossip','retailQuestTurnIn'},
 QUEST_GREETING={'retailQuestTurnIn'}, QUEST_PROGRESS={'retailQuestTurnIn'}, QUEST_COMPLETE={'retailQuestTurnIn'},
 RESURRECT_REQUEST={'retailResurrect'},
}
if RetrieveCorpse and CPAPI.IsEventValid('CORPSE_IN_RANGE') then settings.CORPSE_IN_RANGE={'retailResurrect'} end
local close = {MERCHANT_CLOSED={'repair','junk'},MAIL_CLOSED={'mail'},BANKFRAME_CLOSED={'deposit','depositWarbound'},
 LOOT_CLOSED={'loot'},READY_CHECK_FINISHED={'ready'},QUEST_FINISHED={'quest'}}
local stateEvents={PLAYER_CONTROL_LOST=true,UNIT_ENTERED_VEHICLE=true,PLAYER_TARGET_CHANGED=true,PLAYER_REGEN_DISABLED=true,GAME_PAD_CONNECTED=true,GAME_PAD_DISCONNECTED=true,PLAYER_ENTERING_WORLD=true}
local stateTimer
local outcomes = {LOOT_SLOT_CLEARED='loot',PLAYER_ALIVE='resurrect',PLAYER_UNGHOST='resurrect',READY_CHECK_CONFIRM='ready',
 QUEST_ACCEPTED='questShare',QUEST_TURNED_IN='quest',MERCHANT_UPDATE='repair',MAIL_INBOX_UPDATE='mail',BAG_UPDATE_DELAYED='junk'}
local function enabled(k)
 return (CPAPI.IsRetailVersion or CPAPI.ForeverFeatures and CPAPI.ForeverFeatures[k]) and db(k)
end
local observing=false
local function protect(fn,...)
 if not store then return end
 if observing then
  store.healthReentrant=(tonumber(store.healthReentrant) or 0)+1
  return
 end
 observing=true
 local ok,why = pcall(fn,...)
 if not ok then
  store.observerErrors=(tonumber(store.observerErrors) or 0)+1
  if CPAPI.JournalInternalFailure then CPAPI.JournalInternalFailure('health',why) end
  if store.healthObserverSession~=session then
   store.healthObserverSession=session
   pcall(finding,'journal','OBSERVER_PARTIAL','Readable contract inputs','observation interrupted','insufficient evidence','JournalHealth','warning')
  end
 end
 observing=false
end
local function count(id,key)
 local s=stats[id]
 if type(s)~='table' then s={};stats[id]=s end
 s[key]=(tonumber(s[key]) or 0)+1
 if CPAPI.JournalRecording() then trace('health',id,key) end
 return s
end
local function issue(id,code,expect,actual,confirmed)
 local s=count(id,confirmed and 'failures' or 'anomalies')
 s.streak=(tonumber(s.streak) or 0)+1;s.lastFailure=time();s.lastFailureSession=session
 local sample=finding('health',code,expect,actual,confirmed and 'confirmed failure' or 'suspected anomaly',id,'warning')
 if sample then
  sample.feature=id;sample.stage=code
  sample.health={attempts=s.attempts or 0,observed=s.outcomeObserved or 0,streak=s.streak}
  if settings[id] then
   sample.event=id;sample.enabled={}
   for _,k in ipairs(settings[id]) do sample.enabled[k]=not not enabled(k) end
  end
 end
end
local function stage(id,phase,detail)
 if CPAPI.JournalStage then CPAPI.JournalStage('service.'..id,phase,detail) end
end
local function releaseTimer(t)
 if t and not pcall(t.Cancel,t) and CPAPI.JournalInternalFailure then CPAPI.JournalInternalFailure('timer cleanup') end
end
local function cancel(id,why)
 local p=pending[id]
 if not p then return end
 pending[id]=nil
 if why~='completedWindows' then
  stage(id,why=='nativeRestriction' and 'restricted' or why=='closed' and 'interrupted' or why,why)
 end
 releaseTimer(p.timer)
 if (id=='junk' or id=='depositWarbound') and not pending.junk and not pending.depositWarbound and listeners.BAG_UPDATE_DELAYED then
  frame:UnregisterEvent('BAG_UPDATE_DELAYED')
 end
 count(id,why)
end
local function registered(event)
 if not owner then return false end
 return owner:IsEventRegistered(event) and owner:GetScript('OnEvent')~=nil
end
local function settle(event)
 local o=opportunities[event]
 if not o then return end
 opportunities[event]=nil
 local h=handlers[event] or 0
 handlers[event]=nil
 if o.eligible==0 then return end
 local stillEnabled=false
 for _,k in ipairs(settings[event]) do if enabled(k) then stillEnabled=true;break end end
 if not stillEnabled then count(event,'cancelled');return end
 if h<o.eligible then
  issue(event,registered(event) and 'HANDLER_UNSEEN' or 'SUBSCRIPTION_MISSING',
    'Enabled world service receives native notification',h,not registered(event))
 elseif h>o.total then
  issue(event,'EXTRA_HANDLER','At most one handler per native notification',h,false)
 else local s=count(event,'handledWindows');s.streak=0 end
end
function H.Handler(event)
 if store and settings[event] then handlers[event]=(handlers[event] or 0)+1 end
end
function H.SetOwner(f) owner=f end
local function supported(event)
 for _,key in ipairs(settings[event]) do if enabled(key) then return true end end
end
-- Evaluate only preconditions that can be read independently. A disappearing
-- offer or an already satisfied outcome cannot establish a missed action.
local recentAttempt={}
local checks = {}
function checks.RESURRECT_REQUEST()
 local button=CPAPI.GetResurrectionButton()
 return button and not button:IsForbidden() and CPAPI.Scrub(button:IsEnabled())
end
checks.CORPSE_IN_RANGE=checks.RESURRECT_REQUEST
function H.ResurrectionStage(stage,button)
 protect(function()
  count('resurrect',stage)
  local cursor=ConsolePortCursor
  if button and cursor and cursor.IsCurrentNode and cursor:IsCurrentNode(button) then
   count('resurrect','acceptFocused')
  end
 end)
end
function checks.MERCHANT_SHOW()
 if not MerchantFrame or not MerchantFrame:IsShown() or not CanMerchantRepair() then return end
 local cost,ok=GetRepairAllCost()
 if not ok or cost<=0 then return end
 if enabled('retailPersonalRepair') and GetMoney()>=cost then return true end
 if enabled('retailGuildRepair') and CanGuildBankRepair() then
  local limit=GetGuildBankWithdrawMoney()
  return limit and (limit==-1 or limit>=cost) and (GetGuildBankMoney() or 0)>=cost
 end
end
function checks.READY_CHECK()
 return ConfirmReadyCheck and not IsShiftKeyDown() and GetReadyCheckStatus and GetReadyCheckStatus('player')=='waiting'
end
function checks.CONFIRM_SUMMON()
 local a=C_SummonInfo
 if not a or a.IsSummonSkippingStartExperience() or a.GetSummonConfirmTimeLeft()<=0 or CPAPI.Gameplay.dead() then return end
 local who=a.GetSummonConfirmSummoner()
 return who and (UnitInParty(who) or UnitInRaid(who))
end
function checks.QUEST_COMPLETE()
 if not QuestFrameRewardPanel or not QuestFrameRewardPanel:IsVisible() or IsShiftKeyDown() then return end
 local choices=GetNumQuestChoices()
 return choices and choices<=1 and GetNumQuestItems()==0 and GetNumQuestCurrencies()==0 and GetQuestMoneyToGet()==0
end
local expected={CORPSE_IN_RANGE='resurrect',QUEST_COMPLETE='quest',RESURRECT_REQUEST='resurrect',MERCHANT_SHOW='repair',READY_CHECK='ready',CONFIRM_SUMMON='summon'}
local trials={}
local function stopTrial(name,why)
 local t=trials[name]
 if t then trials[name]=nil;releaseTimer(t.timer);count(expected[name],why) end
end
local function trial(name)
 local id=expected[name]
 if not id then return end
 stopTrial(name,'superseded')
 if not supported(name) or (id~='resurrect' and InCombatLockdown()) then return end
 local ok,eligible=pcall(checks[name])
 if not ok then count(id,'unreadable');return end
 local delay=1
 if id=='resurrect' then
  delay=math.min(60,math.max(1,(CPAPI.Scrub(GetCorpseRecoveryDelay()) or 0)+1))
 elseif not eligible then count(id,'ineligibleOrComplete');return end
 local s=stats[id];local before=s and s.attempts or 0
 local t={attempted=recentAttempt[id]==GetTime()}
 t.timer=C_Timer.NewTimer(delay,function()
  if trials[name]~=t then return end
  trials[name]=nil
  protect(function()
   if not supported(name) or (id~='resurrect' and InCombatLockdown()) then count(id,'restricted');return end
   if checks[name]() and ((stats[id] and stats[id].attempts or 0)==before) then
    -- A handler may precede the observer in the same dispatch. In that case
    -- its receipt and attempt were already recorded; never report it missing.
    if not t.attempted then issue(id,'ELIGIBLE_NO_ATTEMPT','Attempt while independently eligible',name,false) end
   else count(id,'settledOrIneligible') end
  end)
 end)
 if t.timer then trials[name]=t else count(id,'unverified') end
end

local function opportunity(event)
 -- A disabled or unloaded optional module has no delivery obligation.
 if not owner then
  if supported(event) and C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded('ConsolePort_World') then
   issue(event,'OWNER_UNAVAILABLE','Loaded world service registered its observer endpoint',false,false)
  end
  return
 end
 if not supported(event) then handlers[event]=nil;count(event,'disabled');return end
 trial(event)
 local o=opportunities[event]
 if not o then
  o={total=0,eligible=0}
  o.timer=C_Timer.NewTimer(0,function() protect(settle,event) end)
  if not o.timer then count(event,'unverified');return end
  opportunities[event]=o
 end
 o.total=o.total+1
 if InCombatLockdown() and event~='RESURRECT_REQUEST' and event~='CORPSE_IN_RANGE' and event~='MAIL_SHOW' and event~='PLAYER_DEAD'
 and event~='TALKINGHEAD_REQUESTED' and event~='QUEST_ACCEPT_CONFIRM' then count(event,'restricted');return end
 o.eligible=o.eligible+1;count(event,'deliveryOpportunities')
end
local function readable(v) return not issecretvalue or not issecretvalue(v) end
local function result(id,p,event,arg)
 if id=='loot' then return event=='LOOT_SLOT_CLEARED' and readable(arg) and arg==p.key
 elseif id=='resurrect' and UnitIsDeadOrGhost then
  local dead=UnitIsDeadOrGhost('player');return readable(dead) and dead==false
 elseif id=='repair' and MerchantFrame and MerchantFrame:IsShown() and CanMerchantRepair() then
  local cost=GetRepairAllCost();return readable(cost) and cost==0
 elseif id=='ready' and GetReadyCheckStatus then local status=GetReadyCheckStatus('player');return readable(status) and status=='ready'
 elseif id=='questShare' then return event=='QUEST_ACCEPTED' and readable(arg) and arg~=nil and arg==p.key
 elseif id=='release' and UnitIsGhost then
  local ghost=UnitIsGhost('player');return readable(ghost) and ghost==true
 elseif (id=='questProgress' or id=='questGossip') and GetQuestID and
 (event=='QUEST_COMPLETE' or id=='questGossip' and event=='QUEST_PROGRESS') then
  local current=GetQuestID();return readable(current) and current and current>0 and current==p.key
 elseif id=='depositWarbound' and p.item and C_Container then
  local info=C_Container.GetContainerItemInfo(p.key,p.slot)
  if not info then return true end
  local guid=C_Item.GetItemGUID(ItemLocation:CreateFromBagAndSlot(p.key,p.slot))
  return readable(guid) and guid and guid~=p.item
 elseif id=='quest' then return event=='QUEST_TURNED_IN' and readable(arg) and arg~=nil and arg==p.key
 elseif id=='junk' and MerchantFrame and MerchantFrame:IsShown() then
  local info=C_Container.GetContainerItemInfo(p.key,p.slot)
  return not info or (readable(info.itemID) and info.itemID~=p.item)
 elseif id=='mail' and GetInboxNumItems then local n=GetInboxNumItems();return readable(n) and n==0 end
end
local function observe(id,event,arg)
 local p=pending[id]
 if not p or not result(id,p,event,arg) then return end
 -- A cleared slot can also mean a lost roll or a bag rearrangement. Empty mail
 -- is not proof of delivery. The visit owners check balances independently.
 local partial=id=='loot' and 'slotCleared' or (id=='junk' or id=='depositWarbound') and 'slotChanged' or id=='mail' and 'inboxEmpty'
 local s=count(id,partial or 'outcomeObserved')
 s.lastDuration=GetTime()-p.start
 if not partial then s.streak=0;s.lastSuccess=time() end
 stage(id,partial and 'partial' or 'confirmed',partial or event)
 cancel(id,'completedWindows')
end
local windows={questProgress=8,questGossip=8,questShare=8,release=8,depositWarbound=5,loot=5,repair=5,resurrect=15,quest=8,ready=5,mail=30,junk=5}
local allowed={summon=true,deposit=true,gossip=true}
local function attempt(id,key,slot,item)
 if not windows[id] and not allowed[id] then return end
 count(id,'attempts');recentAttempt[id]=GetTime()
 if not windows[id] then count(id,'outcomeUnavailable');stage(id,'unverified','request only');return end
 if pending[id] then
  -- Junk sales can involve many stacks. Sample the first unresolved stack only.
  if id=='junk' or id=='loot' or id=='depositWarbound' then count(id,'unsampled');return end
  cancel(id,'superseded')
 end
 if not readable(key) or not readable(slot) or not readable(item) then
  count(id,'outcomeUnavailable');stage(id,'restricted','identity unavailable');return
 end
 if id=='questProgress' and GetQuestID then key=GetQuestID();if not readable(key) then key=nil end end
 local p={key=key,slot=slot,item=item,start=GetTime()}
 stage(id,'attempt',type(key)=='number' and key or nil)
 p.timer=C_Timer.NewTimer(windows[id],function()
  if pending[id]~=p then return end
  protect(observe,id,'deadline')
  if pending[id]==p then
   protect(function()
    if id=='resurrect' and enabled('retailResurrect') and checks.RESURRECT_REQUEST() then
     local _,dialog=CPAPI.GetResurrectionButton()
     if dialog==p.key and CPAPI.Scrub(UnitIsDeadOrGhost('player')) then
      issue(id,'RESULT_STILL_PENDING','Player alive after native acceptance request','Still dead with enabled resurrection offer',true)
     end
    elseif id=='repair' and not InCombatLockdown() and checks.MERCHANT_SHOW() then
     issue(id,'RESULT_STILL_PENDING','Repairable cost cleared while merchant remains open','positive cost after request',false)
    elseif id=='quest' and enabled('retailQuestTurnIn') and p.key and GetQuestID and GetQuestID()==p.key
     and QuestFrameRewardPanel and QuestFrameRewardPanel:IsVisible() and GetNumQuestChoices()<=1 then
     issue(id,'RESULT_STILL_PENDING','Matching QUEST_TURNED_IN after submitting reward','Same reward still open',true)
    elseif id=='ready' and enabled('retailAcceptReady') and not InCombatLockdown() and checks.READY_CHECK() then
     issue(id,'RESULT_STILL_PENDING','Ready status after controller automation','still waiting',false)
    end
   end)
   protect(cancel,id,'unverified')
  end
 end)
 if not p.timer then count(id,'unverified');stage(id,'unverified','timer unavailable');return end
 pending[id]=p
 if (id=='junk' or id=='depositWarbound') and listeners.BAG_UPDATE_DELAYED and not frame:IsEventRegistered('BAG_UPDATE_DELAYED') then
  if not pcall(frame.RegisterEvent,frame,'BAG_UPDATE_DELAYED') or not frame:IsEventRegistered('BAG_UPDATE_DELAYED') then
   store.health.registrationFailures=store.health.registrationFailures+1
  end
 end
end
function H.ResurrectionBlocked()
 protect(function()
  if pending.resurrect then cancel('resurrect','nativeRestriction') end
 end)
end
function H.QuestAttempt() protect(function() attempt('quest',GetQuestID and GetQuestID()) end) end
function H.Attempt(...) protect(attempt,...) end
local function state()
 stateTimer=nil
 if ConsolePortBarManager and ConsolePortBarManager.hudDimmed and enabled('dynamicBarHUD')
 and (InCombatLockdown() or UnitExists('target')) then
  issue('hudRestore','HUD_RESTORE_MISSED','Idle dim flag cleared after acquiring target or combat',true,true)
 end
 if CPAPI.GetCompanionControllerIDs then
  local a,b=CPAPI.GetCompanionControllerIDs()
  if a and a==b then issue('companionRoles','ROLE_COLLISION','Distinct primary and partner',a,true) end
 end
end
local ringNames={pets=true,mounts=true,travel=true,smart=true,professions=true,markers=true,pings=true,addons=true}
local function ring(key,set,signatures)
 if not ringNames[key] then return end
 if #set~=#signatures then
  issue('ring.'..key,'RING_COUNT_MISMATCH','Committed ring length equals generated length',#set,true);return
 end
 local seen={}
 for _,signature in ipairs(signatures) do
  if seen[signature] then issue('ring.'..key,'RING_DUPLICATE','Distinct generated action signatures',key,true);return end
  seen[signature]=true
 end
 count('ring.'..key,'commitsChecked')
end
function H.Ring(...) protect(ring,...) end
local function clear()
 if stateTimer then releaseTimer(stateTimer);stateTimer=nil end
 for id in pairs(pending) do cancel(id,'interrupted') end
 for event,o in pairs(opportunities) do opportunities[event]=nil;releaseTimer(o.timer) end
 for name in pairs(trials) do stopTrial(name,'interrupted') end
 wipe(recentAttempt);wipe(handlers)
end
function H.Reset() protect(clear);if stats then wipe(stats) end end
local function event(name,arg)
 if name=='PLAYER_LOGOUT' or name=='PLAYER_LEAVING_WORLD' or name=='LOADING_SCREEN_ENABLED' then clear();return end
 -- Independent opportunity check. A missing bar module cannot report its own absence.
 if (name=='PLAYER_ENTERING_WORLD' or name=='PLAYER_CONTROL_LOST' or name=='UNIT_ENTERED_VEHICLE' and arg=='player')
 and ConsolePortBarManager and CPAPI.JournalCheckpoint then
  local exit=ConsolePortVehicleExitIndicator
  local taxi=CPAPI.RequestTaxiStop and UnitOnTaxi('player')
  local vehicle=CanExitVehicle and CanExitVehicle()
  local expected=taxi and 'taxi' or vehicle and 'vehicle' or 'idle'
  local registered=exit and exit:IsEventRegistered('PLAYER_CONTROL_GAINED')
  CPAPI.JournalCheckpoint('transportRegistration',registered and 'registered' or expected=='idle' and 'unverified' or 'incomplete',
   expected,not not registered,CPAPI.IsCamelotVersion and 'Forever' or 'Retail')
 end
 if stateEvents[name] and not stateTimer and (ConsolePortBarManager and ConsolePortBarManager.hudDimmed or
 (name=='GAME_PAD_CONNECTED' or name=='GAME_PAD_DISCONNECTED' or name=='PLAYER_ENTERING_WORLD') and CPAPI.GetCompanionControllerIDs) then
  stateTimer=C_Timer.NewTimer(0,function() protect(state) end)
 end
 if name=='RESURRECT_REQUEST' then cancel('resurrect','superseded') end
 if name=='PLAYER_ALIVE' then observe('release',name)
 elseif name=='QUEST_COMPLETE' or name=='QUEST_PROGRESS' then
  observe('questGossip',name);observe('questProgress',name)
 elseif name=='BAG_UPDATE_DELAYED' then observe('depositWarbound',name) end
 if settings[name] then opportunity(name) end
 local id=outcomes[name]
 if id and pending[id] then observe(id,name,arg) end
 if name=='MERCHANT_CLOSED' then stopTrial('MERCHANT_SHOW','closed') elseif name=='READY_CHECK_FINISHED' then stopTrial('READY_CHECK','closed') end
 if close[name] then for _,key in ipairs(close[name]) do
  -- Quest frames often close before the server delivers QUEST_TURNED_IN.
  if key~='quest' then cancel(key,'closed') end
 end end
end
function H.Event(name,arg) protect(event,name,arg) end
local watchingDialogs=false
local offers={RESURRECT=true,RESURRECT_NO_TIMER=true,RESURRECT_NO_SICKNESS=true,RECOVER_CORPSE=true}
local function nativeOffer(which)
	if not offers[which] or not enabled('retailResurrect') then return end
	local button,dialog=CPAPI.GetResurrectionButton()
	if not button or dialog~=which then return end
	count('resurrect','nativeDialogObserved')
	local eventName=which=='RECOVER_CORPSE' and 'CORPSE_IN_RANGE' or 'RESURRECT_REQUEST'
	if not owner then count('resurrect','listenerOwnerUnobserved');return end
	if CPAPI.IsEventValid and not CPAPI.IsEventValid(eventName) then count('resurrect','listenerEventUnavailable');return end
	if not registered(eventName) then issue('resurrect','OFFER_WITHOUT_LISTENER','World service subscribed to '..eventName,which,true) end
end
function H.Init(s,serial,v,b,f,report,note)
 if store and stats then protect(clear) end
 wipe(listeners)
 store,session,frame,finding,trace=s,serial,f,report,note
 if type(s.health)~='table' or s.health.version~=v or s.health.build~=b or type(s.health.features)~='table' then
  if type(s.health)=='table' and type(s.health.features)=='table' then s.previousHealth=s.health end
  s.health={version=v,build=b,features={}}
 end
 stats=s.health.features
 if not watchingDialogs and hooksecurefunc and type(StaticPopup_Show)=='function' then
  watchingDialogs=pcall(hooksecurefunc,'StaticPopup_Show',function(which) if not (issecretvalue and issecretvalue(which)) and offers[which] then protect(nativeOffer,which) end end)
 end
 local valid,checked=0,0
 for _,row in ipairs(s.records) do
  checked=checked+1
  if type(row)=='table' and type(row.id)=='string' and type(row.code)=='string' then valid=valid+1 end
 end
 s.health.invalidRecords=checked-valid+(s.monitor and s.monitor.invalid or 0)
 s.health.registrationFailures=(hooksecurefunc and type(StaticPopup_Show)=='function' and not watchingDialogs) and 1 or 0
 for _,group in ipairs({settings,outcomes,close,stateEvents}) do
  for name in pairs(group) do
   if CPAPI.IsEventValid(name) then
    listeners[name]=true
    if name~='BAG_UPDATE_DELAYED' and not frame:IsEventRegistered(name) then
     local ok=pcall(frame.RegisterEvent,frame,name)
     if not ok or not frame:IsEventRegistered(name) then s.health.registrationFailures=(tonumber(s.health.registrationFailures) or 0)+1 end
    end
   end
  end
 end
 s.health.initializedSession=serial
end
function H.Watches(name) return listeners[name] end
