-- Register only observed interactive HUD families. Permanent HUD widgets must
-- never enter the modal cursor stack, which would take over ordinary gameplay.
local ids = {}
for id in ([[Questie Spoken Plumber DBM-Core BigWigs HandyNotes DungeonJournal
 Auctionator Leatrix_Maps Leatrix_Plus Altoholic RXPGuides ZygorGuidesViewer
 TradeSkillMaster MythicDungeonTools MRT LayerSwap WeakAuras]]):gmatch('%S+') do ids[id] = id end
ids.ForeverDungeonJournal = 'DungeonJournal'
ids['DBM-GUI']='DBM-Core'
ids.BigWigs_Options='BigWigs'
ids.WeakAurasOptions='WeakAuras'
ids.MythicDungeonTools_UI='MythicDungeonTools'
local roots = {
 Questie = {'Questie_BaseFrame'};
 RXPGuides = {'RXPFrame'};
 Plumber = {'PlumberLootWindow'};
 Spoken = {'SpokenPlayerFrame','SpokenMinimalPlayerFrame','SpokenDialogueUIPlayerFrame',
           'SpokenMinimalPlayerMenu','SpokenMinimapMenu'};
}
local pointerRoots = {}
CPAPI.CompatibilityPointerRoots = pointerRoots
local seen, loadedTargets = {}, {}
local prefixes={}
local aliases={["DBM-Core"]="DBM",Leatrix_Maps="LeaMaps",Leatrix_Plus="LeaPlus",MythicDungeonTools="MDT"}
local hookedGUI
local function watchManagedWindows()
 local gui=LibStub and LibStub('AceGUI-3.0',true)
 if not gui or gui==hookedGUI or type(gui.RegisterAsContainer)~='function' then return end
 hookedGUI=gui
 hooksecurefunc(gui,'RegisterAsContainer',function(_,widget)
  if widget.type~='Frame' and widget.type~='Window' then return end
  local frame=widget.frame
  if not frame or frame:IsForbidden() then return end
  local function acquire()
   local stack=ConsolePortUIStackHandler
   if stack and stack.ObserveAddonWindow then stack:ObserveAddonWindow(frame) end
  end
  frame:HookScript('OnShow',acquire)
  CPAPI.Next(acquire)
 end)
end
local questieActivated
local function activateQuestie()
 if questieActivated then return end
 questieActivated=true
 CPAPI.JournalInterfaceState("Questie","initialization","ready")
 local function activate(id,start,eligible)
  local function report(stage,value) CPAPI.JournalInterfaceState(id,stage,value) end
  if C_AddOns.IsAddOnLoaded(id) or ((C_AddOns.DoesAddOnExist and C_AddOns.DoesAddOnExist(id) or select(1,C_AddOns.GetAddOnInfo(id))==id) and
    (C_AddOns.GetAddOnEnableState(id,UnitGUID('player')) or 0)>0) then
   report('activation','standalone owns feature');return
  end
  if not eligible then report('activation','unsupported Questie interfaces');return end
  local ok,err=pcall(start,report)
  if not ok then report('activation','initialization failed');geterrorhandler()(err) end
 end
 local api=Questie and Questie.API
 local modules=QuestieLoader and QuestieLoader._modules
 local q=modules and modules.QuestieQuest
 activate('QuestieAutoHide',CPAPI.StartQuestieAutoHide,q and type(q.HideQuest)=='function' and type(q.UnhideQuest)=='function'
  and Questie.db and Questie.db.char and type(Questie.db.char.hidden)=='table' and api and type(api.RegisterForQuestUpdates)=='function'
  and api.Enums and api.Enums.QuestUpdateTriggerReason and api.Enums.QuestUpdateTriggerReason.QUEST_ABANDONED)
 activate('QuestieDungeonIcons',CPAPI.StartQuestieDungeonIcons,modules and modules.QuestieDB and modules.QuestieMap and modules.QuestieFrame)
end
local function startQuestie()
 local api=Questie and Questie.API
 if api and api.isReady then activateQuestie()
 elseif api and type(api.RegisterOnReady)=='function' then
  CPAPI.JournalInterfaceState('Questie','initialization','waiting for readiness')
  api.RegisterOnReady(activateQuestie)
 else CPAPI.JournalInterfaceState('Questie','initialization','readiness unavailable') end
end
local function loaded(id)
 local key = ids[id]
 if not key or seen[id] then return end
 seen[id],loadedTargets[key] = true,true
 if id=="Questie" then startQuestie() end
 watchManagedWindows()
 prefixes[aliases[id] or id]=key
 for _, name in ipairs(roots[key] or {}) do pointerRoots[name] = key end
 CPAPI.JournalInterfaceState(key,'availability','loaded')
 if id~=key and id~='ForeverDungeonJournal' then return end
 CPAPI.JournalInterfaceState(key,'package',id)
 CPAPI.JournalInterfaceState(key,'packageVersion',C_AddOns.GetAddOnMetadata(id,'Version') or 'unknown')
end
local observer = CreateFrame('Frame')
observer:RegisterEvent('PLAYER_LOGIN')
observer:RegisterEvent('ADDON_LOADED')
observer:SetScript('OnEvent',function(_,event,id)
 if event=='ADDON_LOADED' then
  if ids[id] and IsLoggedIn() then loaded(id) end
  return
 end
 local count=C_AddOns.GetNumAddOns or GetNumAddOns
 local info=C_AddOns.GetAddOnInfo or GetAddOnInfo
 if not count or not info then CPAPI.JournalInterfaceState("catalog","availability","enumeration unavailable");return end
 local present = {}
 for i=1,count() do
  local name = info(i)
  if ids[name] then
   present[ids[name]]=true
   if C_AddOns.IsAddOnLoaded(name) then loaded(name)
   elseif not loadedTargets[ids[name]] then CPAPI.JournalInterfaceState(ids[name],'availability','installed, unloaded') end
  end
 end
 for id,key in pairs(ids) do
  if id==key and not present[key] then CPAPI.JournalInterfaceState(key,'availability','absent') end
 end
 observer:UnregisterEvent('PLAYER_LOGIN')
end)

-- Observe public widget state only. A received click alone cannot confirm
-- playback, a transaction, tracking, or another addon's private operation.
local watched = setmetatable({}, {__mode='k'})
function CPAPI.ObserveCompatibilityControl(id,node)
 if not id or not node or watched[node] or node:IsForbidden() or node:IsProtected() then return end
 if not node:IsObjectType('Button') or not node:GetScript('OnClick') then return end
 watched[node]=true
 local prior, hadPress
 node:HookScript('OnMouseDown',function(self)
  hadPress=true
  prior=self.GetChecked and CPAPI.Scrub(self:GetChecked())
  CPAPI.JournalInterfaceState(id,'activation','press observed')
 end)
 node:HookScript('OnClick',function(self)
  local now=self.GetChecked and CPAPI.Scrub(self:GetChecked())
  local changed=hadPress and type(prior)=='boolean' and type(now)=='boolean' and now~=prior
  prior,hadPress=nil,nil
  CPAPI.JournalInterfaceState(id,'activation',changed and 'checked state changed' or 'click received, outcome unverified')
 end)
end

function CPAPI.CompatibilityFocus(node)
 if not next(seen) then return end
 local frame=node
 while frame and frame~=UIParent and not frame:IsForbidden() do
  local name=CPAPI.Scrub(frame:GetName())
  if name then
   for prefix,id in pairs(prefixes) do
    if name:sub(1,#prefix)==prefix then
     CPAPI.JournalInterfaceState(id,'navigation','cursor focus acquired')
     if node:IsProtected() then
      CPAPI.JournalInterfaceState(id,'control','protected, outcome unverified')
     elseif node:IsObjectType('Button') and not node:GetScript('OnClick') then
      CPAPI.JournalInterfaceState(id,'control','no click handler observed')
     end
     CPAPI.ObserveCompatibilityControl(id,node)
     return id
    end
   end
  end
  frame=frame:GetParent()
 end
end
