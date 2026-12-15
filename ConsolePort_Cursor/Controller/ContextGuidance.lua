local env, db = CPAPI.GetEnv(...)
local cursor, input = env.Cursor, ConsolePortInputHandler
local journal = CPAPI.JournalInterfaceState
local label = cursor:CreateFontString(nil,'OVERLAY','GameFontNormalSmall')
label:SetPoint('BOTTOM',UIParent,'BOTTOM',0,48)
label:Hide()

-- Modal windows created on first open can miss the existing frame manager scan.
-- Rescan only at a known window creation/open event. Saved stack opt-outs apply.
local function watchOpen(owner,method,frameName,addon)
 if owner and type(owner[method])=='function' then
  hooksecurefunc(owner,method,function()
   ConsolePortUIStackHandler:UpdateFrames()
   local panel=_G[frameName]
   if panel and not panel:IsForbidden() and panel:IsVisible() then
    CPAPI.Next(function()
     if panel:IsForbidden() or not panel:IsVisible() then return end
     local selected=cursor:GetCurrentNode()
     local owner=selected and ConsolePortUIStackHandler:GetVisibleOwner(selected)
     journal(addon,'panelFocus',owner==panel and 'observed' or 'unverified')
    end)
   end
  end)
 end
end
env.OnAddonLoaded('Questie',function()
 local modules=QuestieLoader and QuestieLoader._modules
 if modules then
  watchOpen(modules.QuestieJourney,'ToggleJourneyWindow','QuestieJourneyFrame','Questie')
  watchOpen(modules.QuestieOptionsWindow,'Create','QuestieStandaloneSettings','Questie')
 end
end)
env.OnAddonLoaded('Spoken',function()
 watchOpen(SpokenEnv and SpokenEnv.Welcome,'Show','SpokenWelcomeFrame','Spoken')
end)

local standalone={
 ['DBM-GUI']={'DBM_GUI_OptionsFrame'};
 Altoholic={'AltoholicFrame'};
 HandyNotes={'HNEditFrame'};
 MRT={'MRTOptionsFrame'};
 ForeverDungeonJournal={'ForeverDungeonJournalFrame','ForeverDungeonJournalSettings'};
 LayerSwap={'LayerSwapPanel','LayerSwapOptions','LayerSwapSettingsMenu','LayerSwapMenu'};
 WeakAurasOptions={'WeakAurasOptions'};
}
local slashKeys={LayerSwap='LAYERSWAP',MRT='mrtSlash'}
for id,names in pairs(standalone) do
 local addon,panels=id,names
 env.OnAddonLoaded(addon,function()
  local function discover()
   local stack=ConsolePortUIStackHandler
   for _,name in ipairs(panels) do stack:ObserveAddonWindow(_G[name]) end
  end
  discover()
  local key=slashKeys[addon]
  if key and SlashCmdList and type(SlashCmdList[key])=='function' then hooksecurefunc(SlashCmdList,key,discover) end
  if addon=='WeakAurasOptions' and WeakAuras and type(WeakAuras.ToggleOptions)=='function' then
   hooksecurefunc(WeakAuras,'ToggleOptions',discover)
  end
 end)
end
-- MDT's always-visible layout root and Escape catcher are not its window.
env.OnAddonLoaded('MythicDungeonTools_UI',function()
 local catcher=_G.MDTEscapeCatcher
 local function shown()
  if _G.MDTUIRoot and _G.MDTFrame then
   ConsolePortUIStackHandler:ObserveAddonWindow(_G.MDTFrame,_G.MDTUIRoot)
  end
 end
 if catcher and not catcher:IsForbidden() then catcher:HookScript('OnShow',shown) end
 shown()
end)
env.OnAddonLoaded('Auctionator',function()
 local dialogs=Auctionator and Auctionator.Dialogs
 for _,method in ipairs({'ShowEditBox','ShowConfirm','ShowConfirmAlt','ShowMoney'}) do
  if dialogs and type(dialogs[method])=='function' then
   hooksecurefunc(dialogs,method,function() ConsolePortUIStackHandler:UpdateFrames() end)
  end
 end
end)

local current, signature
local contexts={GenericTraitFrame=true,ExpansionLandingPage=true,EquipmentFlyoutFrame=true,ItemUpgradeFrame=true,}
for name in ([[CharacterFrame ContainerFrameCombinedBags BankFrame QuestFrame GossipFrame
 ConsolePortAdventurePanel CollectionsJournal ProfessionsFrame AuctionHouseFrame EncounterJournal
 PVEFrame WorldMapFrame]]) :gmatch('%S+') do contexts[name]=true end
local function context(node)
 while node and node~=UIParent and not node:IsForbidden() do
  local name=CPAPI.Scrub(node:GetName())
  if name and contexts[name] then return name end
  node=node:GetParent()
 end
 return 'interface'
end
local function clear()
 if current then
  label:Hide()
  current,signature=nil,nil
  journal('guidance','display','hidden')
 end
end
local function owned(key,target)
 local widget=key and input:GetActiveWidget(key,cursor)
 local data=widget and widget.activeOverride
 return data and data.button=='LeftButton' and
  CPAPI.GetBindingAction(key,true)=='CLICK '..(data.target or widget:GetName())..':LeftButton' and
  (data.attributes.clickbutton==target or data.target and data.target==target:GetName())
end
local function enabled(node)
 return node and not node:IsForbidden() and CPAPI.Scrub(node:IsVisible()) and
  node.IsEnabled and CPAPI.Scrub(node:IsEnabled())
end
local function selectKey(node)
 local base=db('Settings/UICursorLeftClick')
 if base then
  local chord=CPAPI.CreateKeyChord(base)
  if owned(chord,node) then return chord end
 end
 local mouse=db.Gamepad.Mouse
 local chords=mouse and (mouse.PointerKeys or mouse.Chords)
 local choice
 for chord,side in pairs(chords or {}) do
  local button=chord:match('(PAD[%u%d]+)$')
  if side=='LeftClick' and button and chord==CPAPI.CreateKeyChord(button) and owned(chord,node)
    and (not choice or chord<choice) then choice=chord end
 end
 return choice
end
-- Use native labels only for known commands; arbitrary third-party UI text stays private.
local labels={}
for _,token in ipairs({'ACCEPT','OKAY','CANCEL','CLOSE','SEARCH','TRACK','INSPECT','BUY','SELL','EQUIP'}) do
 local value=_G[token]
 if type(value)=='string' and value~='' then labels[value]=value end
end
local function glyph(key,action)
 local icon=key and db.Hotkeys:GetButtonSlugForChord(key)
 if icon and icon~='' then return icon..' '..action end
end
local watched=setmetatable({}, {__mode='k'})
local function availabilityChanged(node)
 if cursor.boundNode==node or cursor.cancelTarget==node then cursor:UpdateContextGuidance(cursor.boundNode) end
end
local function watchAvailability(node)
 if not node or node:IsForbidden() or node:IsProtected() or watched[node] or not node:HasScript('OnDisable') then return end
 watched[node]=true
 node:HookScript('OnDisable',availabilityChanged)
 node:HookScript('OnEnable',availabilityChanged)
end
function cursor:UpdateContextGuidance(node)
 if not node or node~=self.boundNode or self:InCombat() or not self:IsShown()
  or self.mousePointerPriority or db.Mouse.desktopInput
  or db.Hooks.collectionHints or (ConsolePortUtilityToggle and ConsolePortUtilityToggle.smartHintSet and db.UIHandle:IsHintFocus(ConsolePortUtilityToggle)) or db.UIHandle.HintBar.presentationRequested then return clear() end
 watchAvailability(node)
 watchAvailability(self.cancelTarget)
 if not enabled(node) then return clear() end
 local key=node:IsObjectType('Button') and node:GetScript('OnClick') and selectKey(node)
 local action=node:IsObjectType('CheckButton') and (TOGGLE or 'Toggle') or (SELECT or 'Select')
 local native=key and node.GetText and CPAPI.Scrub(node:GetText())
 local adventure=node.cpAdventureAction and context(node)=='ConsolePortAdventurePanel' and node.cpAdventureAction
 local selectHint=glyph(key,adventure or labels[native] or action)
 local close=self.cancelTarget
 local closeKey=enabled(close) and self.cancelKey and CPAPI.CreateKeyChord(self.cancelKey)
 local closeHint=closeKey and closeKey~=key and owned(closeKey,close) and glyph(closeKey,CLOSE)
 local text=selectHint and closeHint and selectHint..'    '..closeHint or selectHint or closeHint
 if not text then return clear() end
 if current==node and signature==text then return end
 current,signature=node,text
 journal('guidance','context',context(node))
 label:SetText(text)
 label:Show()
 journal('guidance','display',label:IsVisible() and 'visible' or 'suppressed')
 journal('guidance','selectionChord',key or 'unbound or unavailable')
end
local function refresh() if cursor.boundNode then cursor:UpdateContextGuidance(cursor.boundNode) end end
local bindingRefreshPending
local function rebound()
 if bindingRefreshPending or not cursor.boundNode then return end
 bindingRefreshPending=true
 CPAPI.Next(function()
  bindingRefreshPending=nil
  if cursor.boundNode and cursor:IsShown() and not cursor:InCombat() then cursor:Refresh() end
 end)
end
local events=CreateFrame('Frame',nil,cursor)
events:SetScript('OnShow',function(self) self:RegisterEvent('MODIFIER_STATE_CHANGED');refresh() end)
events:SetScript('OnHide',function(self) self:UnregisterEvent('MODIFIER_STATE_CHANGED');clear() end)
events:SetScript('OnEvent',refresh)
if events:IsVisible() then events:RegisterEvent('MODIFIER_STATE_CHANGED') end
db:RegisterCallbacks(rebound,events,'Settings/UICursorLeftClick','Settings/UICursorCancel')
db:RegisterCallbacks(refresh,events,'OnMouseClickChordsChanged','OnHintsFocus','OnHintsClear','OnDesktopInputChanged')
