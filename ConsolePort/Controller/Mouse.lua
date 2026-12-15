---------------------------------------------------------------
-- Mouse state handler
---------------------------------------------------------------
-- Used to control mouse state depending on different scenarios
-- and allows customization to how the mouse and camera should
-- behave.

local _, db = ...;
local Mouse = db:Register('Mouse', CPAPI.CreateEventHandler({'Frame', '$parentMouseHandler', ConsolePort}, {
	'ACTIONBAR_HIDEGRID';
	'ACTIONBAR_SHOWGRID';
	'CURSOR_CHANGED';
	'GOSSIP_SHOW';
	'LOOT_OPENED';
	'PLAYER_STARTED_MOVING';
	'QUEST_GREETING';
	'UPDATE_BINDINGS';
}))

---------------------------------------------------------------
-- Upvalues since these will be called/checked frequently
---------------------------------------------------------------
local GameTooltip, UIParent, WorldFrame = GameTooltip, UIParent, WorldFrame;
local GetBindingAction, CreateKeyChord = CPAPI.GetBindingAction, CPAPI.CreateKeyChord;
local After, NewTimer, UnitExists = C_Timer.After, C_Timer.NewTimer, UnitExists;

---------------------------------------------------------------
-- Consts
---------------------------------------------------------------
local MOUSEOVER_THROTTLE = 0.1;
local LCLICK_BINDING     = db.Gamepad.Mouse.Binding.LeftClick;
local RCLICK_BINDING     = db.Gamepad.Mouse.Binding.RightClick;


---------------------------------------------------------------
-- Helpers: predicate evaluators
---------------------------------------------------------------
-- Args: button ID, followed by list of predicates.

local function is(_, pred, ...)
	if pred == nil then return true end
	return pred(_) and is(_, ...)
end

local function isnt(...)
	return not is(...)
end

local function either(_, pred,  ...)
	if pred == nil then return end
	return pred(_) or either(_, ...)
end

---------------------------------------------------------------
-- Timer
---------------------------------------------------------------
function Mouse:SetTimer(callback, time)
	self:ClearTimer(callback)
	if ( time > 0 ) then
		self[callback] = NewTimer(time, function()
			callback(self)
		end)
	end
end

function Mouse:ClearTimer(callback)
	if self[callback] then
		self[callback]:Cancel()
		self[callback] = nil;
	end
end

---------------------------------------------------------------
-- Console variables
---------------------------------------------------------------
local CVar_Sticks = db.Data.Cvar('GamePadCursorAutoDisableSticks')
local CVar_Target = db.Data.Cvar('GamePadCursorForTargeting')
local CVar_Center = db.Data.Cvar('GamePadCursorCentering')
local CVar_LClick = db.Data.Cvar('GamePadCursorLeftClick')
local CVar_RClick = db.Data.Cvar('GamePadCursorRightClick')
local Keys_Escape = db.Data.Select()

---------------------------------------------------------------
-- Predicates (should always return boolean)
---------------------------------------------------------------
local GamePadControl = IsGamePadFreelookEnabled;
local CursorControl  = IsGamePadCursorControlEnabled;
local MenuFrameOpen  = IsOptionFrameOpen;
local SpellTargeting = SpellIsTargeting;
---------------------------------------------------------------
local reverseMouseHandling = false;
local showMouseOverTooltip = true;

local GetClickCvar = function(isLeftClick)
	if reverseMouseHandling then
		isLeftClick = not isLeftClick;
	end
	return isLeftClick and CVar_LClick or CVar_RClick;
end
local GetClickBinding = function(isLeftClick)
	if reverseMouseHandling then
		isLeftClick = not isLeftClick;
	end
	return isLeftClick and LCLICK_BINDING or RCLICK_BINDING;
end
local IsClickAction = function(button, binding)
	local action = GetBindingAction(CreateKeyChord(button))
	return (action == '' or action == binding)
end
local IsAction = function(button, binding)
	return GetBindingAction(CreateKeyChord(button), true) == binding;
end
local LeftClick = function(button)
	local cvar, binding = GetClickCvar(true), GetClickBinding(true)
	if cvar:IsValue(button) then
		return IsClickAction(button, binding)
	end
	return IsAction(button, binding)
end;
local RightClick = function(button)
	local cvar, binding = GetClickCvar(false), GetClickBinding(false)
	if cvar:IsValue(button) then
		return IsClickAction(button, binding)
	end
	return IsAction(button, binding)
end
---------------------------------------------------------------
local MenuBinding    = function(button) return Keys_Escape:IsOption(CreateKeyChord(button)) end;
local CursorCentered = function() return CVar_Center:Get(true) end;
local HoverFreeLook  = C_GamePad.GetAllowHoverEventsWithFreeLook or nop;
local CanHoverCenter = function() return CursorCentered() or HoverFreeLook() end;
local TooltipShowing = function() return GameTooltip:IsOwned(UIParent) and GameTooltip:GetAlpha() == 1 end;
local IsMouseOver    = function() return UnitExists('mouseover') end;
local IsWorldFocus   = function() return WorldFrame:IsMouseMotionFocus() end;
local WorldInteract  = function() return TooltipShowing() and IsWorldFocus() end;
local WorldObjFocus  = function() return IsMouseOver() or WorldInteract() end;


---------------------------------------------------------------
-- Events
---------------------------------------------------------------
function Mouse:UPDATE_BINDINGS()
	Keys_Escape:SetOptions(db.Gamepad:GetBindingKey('TOGGLEGAMEMENU'))
end

function Mouse:CURRENT_SPELL_CAST_CHANGED()
	if self.nativeQueuePointer then return end
	if SpellTargeting() then
		if (self.reticleOverride == nil) and (db('mouseFreeCursorReticle') ~= 0) then
			self.reticleOverride = CVar_Sticks:Get()
			CVar_Sticks:Set(0)
			self:SetFreeCursor()
		end
	elseif (self.reticleOverride ~= nil) then
		CVar_Sticks:Set(self.reticleOverride)
		self.reticleOverride = nil;
		self:SetCameraControl()
	end
end

function Mouse:PLAYER_STARTED_MOVING()
	if db('mouseHideCursorOnMovement') and self:ShouldClearCursorOnMovement() then
		self:SetCameraControl()
	end
end

do local function OnModifierUpdate(self, elapsed)
		self:OnUpdate(elapsed)
		self.tapTimer = self.tapTimer + elapsed;
		if self.tapNum > 1 then
			self.tapNum = 0;
			if CursorControl() then
				self:SetCenteredCursor()
			else
				self:SetFreeCursor()
			end
		end
		if self.tapTimer > self.tapWindow then
			self.tapNum = Clamp(self.tapNum - 1, 0, self.tapNum)
			self.tapTimer = self.tapTimer - self.tapWindow;
		end
	end

	function Mouse:MODIFIER_STATE_CHANGED(modifier, down)
		if (down == 1) and modifier:match(self.tapModifier) then
			self.tapTimer = 0;
			self.tapNum = self.tapNum + 1;
			self:SetScript('OnUpdate', OnModifierUpdate)
		end
	end
end

do local FreeCursorOnPickup = {
		[Enum.UICursorType.Flyout]   = true;
		[Enum.UICursorType.Item]     = true;
		[Enum.UICursorType.Macro]    = true;
		[Enum.UICursorType.Merchant] = true;
		[Enum.UICursorType.Mount]    = true;
		[Enum.UICursorType.Pet]      = true;
		[Enum.UICursorType.Spell]    = true;
		[Enum.UICursorType.Toy]      = true;
	};

	local function ShouldTriggerCursorControl(cursorType)
		return FreeCursorOnPickup[cursorType] -- Only trigger on certain cursor types
		and GamePadControl()                  -- Only trigger if gamepad is controlling the camera
		and not ConsolePort:IsCursorActive()  -- Only trigger if interface cursor is not active
	end

	function Mouse:CURSOR_CHANGED(isDefault, cursorType, oldCursorType)
		if not db('mouseAutoControlPickup') then return end;

		if isDefault then
			if ( oldCursorType == self.cursorItemType ) and CursorControl() then
				self:SetCameraControl()
			end
			self.cursorItemType = nil;
		elseif ShouldTriggerCursorControl(cursorType) then
			self.cursorItemType = cursorType;
			self:SetFreeCursor()
		end

		db:TriggerEvent('OnCursorChanged', isDefault, cursorType, oldCursorType)
	end
end


-- Classify the actual recipient, including pooled controls and detached menus.
local contextualRoots = {}
for name in ([[
	GeneralDockManager ChatFrameMenuButton ChatFrameChannelButton ChatFrameToggleVoiceDeafenButton
	ChatFrameToggleVoiceMuteButton QuickJoinToastButton ChatFrameDockOverflowButton
	ChatFrameToggleVoiceChatButton ChatAlertFrame PartyFrame CompactPartyFrame
	CompactRaidFrameContainer CompactRaidFrameManager QueueStatusButton MiniMapLFGFrame
	LFDMicroButton LFDMicroButtonAlert LFGMicroButton MiniMapMailFrame MinimapBackdrop
]]):gmatch('%S+') do contextualRoots[name] = true end

local abilityRoots = {}
for name in ([[StanceBar StanceBarFrame ShapeshiftBarFrame OverrideActionBar VehicleMenuBar
	PossessActionBar PossessBarFrame ExtraAbilityContainer ExtraActionBarFrame ZoneAbilityFrame
	PetActionBar PetActionBarFrame]]):gmatch('%S+') do abilityRoots[name]=true end

local function contextualParent(node)
	local tracking = CPAPI.IsCamelotVersion and MinimapCluster and MinimapCluster.Tracking
	local button=node and node.IsObjectType and node:IsObjectType('Button')
	while node and node ~= UIParent and node ~= WorldFrame do
		if node:IsForbidden() then return false end
		local name = CPAPI.Scrub(node:GetName())
		if button and name and CPAPI.CompatibilityPointerRoots and CPAPI.CompatibilityPointerRoots[name] then
			return true, CPAPI.CompatibilityPointerRoots[name]
		end
		if tracking and node==tracking.Button then return 'tracking' end
		if button and ((CPAPI.IsDockedContextControl and CPAPI.IsDockedContextControl(node))
			or name and (abilityRoots[name] or name:match('^StanceButton%d+$') or name:match('^ShapeshiftButton%d+$')
				or name:match('^OverrideActionBarButton%d+$') or name:match('^ExtraActionButton%d+$')
				or name:match('^PossessButton%d+$') or name:match('^VehicleMenuBarActionButton%d+$'))) then
			return 'ability'
		end
		if name and (contextualRoots[name] or name:match('^ChatFrame%d+') or name:match('^CompactRaidFrame%d+$')
			or name:match('^PartyMemberFrame%d+$') or name:match('^LibDBIcon10_')) then return true end
		if node == Minimap or node == MinimapCluster then return true end
		if node.IsObjectType and node:IsObjectType('Button') and node.GetNumPoints and not node:IsProtected() then
			for i=1,node:GetNumPoints() do
				local _, anchor = node:GetPoint(i)
				if anchor and (anchor == Minimap or anchor == MinimapCluster or anchor == MinimapBackdrop) then return true end
			end
		end
		node = node:GetParent()
	end
	return false
end

function Mouse:IsContextualMouseTarget(node)
	if EventToastManagerFrame and node==EventToastManagerFrame.HideButton then return 'eventToast' end
	local kind, addon=contextualParent(node)
	if addon then CPAPI.ObserveCompatibilityControl(addon,node) end
	if kind then return kind end
	if node.GetElementDescription and node:GetElementDescription() and Menu and Menu.GetManager then
		local open = Menu.GetManager():GetOpenMenu()
		local owner = open and open.GetOwnerRegion and open:GetOwnerRegion()
		local parentKind=owner and contextualParent(owner)
		return parentKind=='tracking' and parentKind or parentKind and true
	end
end

-- Forever's ordinary menus retain Blizzard's gamepad navigation. While the
-- visible mouse actually hovers a transaction control, use its native left
-- click CVar for the assigned chord, without invoking a button script.
if CPAPI.IsCamelotVersion then
	local watched = setmetatable({}, {__mode='k'})
	local current, previous, applied, claimed, refresh, alertPointer
	local alertNames = {}
	-- ContainedAlertFrame uses a named, native OnClick, independent of the
	-- objective tracker. Share the direct binding path used for named UI buttons.
	local function bindAlert(prefix)
		local keys=db.Gamepad.Mouse.HUDKeys
		local left
		for chord,side in pairs(keys or {}) do
			if side=='LeftClick' and chord:match('^(.-)PAD')==prefix then
				left=left or {}
				left[chord]=side
			end
		end
		return left
	end
	local monitor = CreateFrame('Frame')
	local contextKeys, contextPrefix, contextRows
	local original, written = {}, {}
	local function clearContext()
		Mouse.trackingPointer=nil
		if Mouse.abilityPointer then Mouse.abilityPointer=nil;CPAPI.JournalAbilityFocus(nil) end
		if not contextKeys then return end
		local pad=db.Gamepad
		pad.mirroringMouse=true
		for cvar,value in pairs(written) do
			if GetCVar(cvar)==value then SetCVar(cvar,original[cvar]) end
		end
		pad.mirroringMouse=nil
		wipe(original);wipe(written)
		contextKeys,contextPrefix,contextRows=nil,nil,nil
		Mouse.contextHUDKeys=nil
		db.Layers:SetPointerClickKeys(nil)
		db.Layers:SetTrackerClickModifiers(nil)
	end
	function Mouse:RefreshContextMouse()
		if current and alertNames[current] and alertPointer~=IsGamePadCursorControlEnabled() then refresh() end
		if current or InCombatLockdown() then return clearContext() end
		local gamepadPointer=IsGamePadCursorControlEnabled()
		if not gamepadPointer and not (IsUsingMouse() and not IsMouselooking()) then return clearContext() end
		local pad=db.Gamepad
		local keys=pad.Mouse.HUDKeys
		if not keys then return clearContext() end
		local target
		for _,hit in ipairs(GetMouseFoci()) do
			if hit:IsForbidden() or hit==UIParent or hit==WorldFrame then break end
			local eligible=CPAPI.MouseFocusClickable(hit)
			if eligible==nil then
				if not self.restrictedContextFocus and CPAPI.JournalAdventure then CPAPI.JournalAdventure('pointerFocus','restricted') end
				self.restrictedContextFocus=true
				break
			end
			self.restrictedContextFocus=nil
			if eligible then
				target=self:IsContextualMouseTarget(hit)
				if not gamepadPointer and target~='tracking' then target=nil end
				self.trackingPointer=target=='tracking' and hit or nil
				local ability=target=='ability' and hit or nil
				if self.abilityPointer~=ability then self.abilityPointer=ability;CPAPI.JournalAbilityFocus(ability) end
				break
			end
		end
		if not target then return clearContext() end
		local prefix=CreateKeyChord('PAD1'):match('^(.-)PAD1$')
		local row=pad.Mouse.HUDRows[prefix]
		if contextKeys==keys and contextPrefix==prefix and contextRows==row then return end
		contextKeys,contextPrefix,contextRows=keys,prefix,row
		self.contextHUDKeys=keys
		db.Layers:SetPointerClickKeys(keys,prefix,'hardware')
		db.Layers:SetTrackerClickModifiers(keys)
		pad.mirroringMouse=true
		for side,cvar in pairs(pad.Mouse.Cvars) do
			local value=row and row[side] or 'none'
			local old=GetCVar(cvar)
			if original[cvar]==nil or old~=written[cvar] then original[cvar]=old end
			if value~=old then SetCVar(cvar,value) end
			written[cvar]=value
		end
		pad.mirroringMouse=nil
	end
	EventUtil.ContinueOnAddOnLoaded('Blizzard_Minimap',function()
		local tracking=MinimapCluster and MinimapCluster.Tracking and MinimapCluster.Tracking.Button
		if not tracking then return end
		tracking:HookScript('OnEnter',function() Mouse:RefreshContextMouse() end)
		tracking:HookScript('OnMouseUp',function(_,button)
			CPAPI.JournalEvent('navigation','TRACKING_MOUSE_UP',button)
		end)
		hooksecurefunc(tracking,'OnMenuOpened',function() CPAPI.JournalEvent('navigation','TRACKING_MENU_OPEN') end)
		hooksecurefunc(tracking,'OnMenuClosed',function() CPAPI.JournalEvent('navigation','TRACKING_MENU_CLOSED') end)
	end)
	function Mouse:ObserveTrackingPress(button,side)
		local tracking=MinimapCluster and MinimapCluster.Tracking and MinimapCluster.Tracking.Button
		if self.trackingPointer~=tracking or not tracking or side~='LeftClick' or not tracking.IsMenuOpen then return end
		self.pendingTrackingButton=button
		self.trackingWasOpen=tracking:IsMenuOpen()
	end
	Mouse:HookScript('OnGamePadButtonUp',function(self,button)
		if self.pendingTrackingButton~=button then return end
		local tracking=MinimapCluster.Tracking.Button
		local before=self.trackingWasOpen
		self.pendingTrackingButton=nil
		if self.trackingPointer~=tracking or InCombatLockdown() then return end
		RunNextFrame(function()
			if tracking:IsVisible() and tracking:IsMenuOpen()==before then
				CPAPI.JournalFinding('navigation','TRACKING_TOGGLE_UNOBSERVED','Native dropdown state change',
					before and 'remained open' or 'remained closed','suspected anomaly','Tracking pointer','warning')
			end
		end)
	end)
	local contextEvents=CreateFrame('Frame')
	contextEvents:RegisterEvent('MODIFIER_STATE_CHANGED')
	contextEvents:RegisterEvent('PLAYER_REGEN_DISABLED')
	contextEvents:RegisterEvent('PLAYER_REGEN_ENABLED')
	contextEvents:RegisterEvent('PLAYER_LOGOUT')
	contextEvents:SetScript('OnEvent',function(_,event)
		if event=='PLAYER_LOGOUT' then clearContext()
		else
			if event=='PLAYER_REGEN_ENABLED' and not contextKeys and not current then db.Layers:SetTrackerClickModifiers(nil) end
			Mouse:RefreshContextMouse()
		end
	end)
	local function setLeft(value)
		local pad = db.Gamepad
		pad.mirroringMouse = true
		SetCVar('GamePadCursorLeftClick', value)
		pad.mirroringMouse = nil
	end
	local function release()
		if claimed then db.Layers:SetPointerClickKeys(nil); claimed = nil end
		Mouse.alertKeys=nil
		if applied and previous~=applied and GetCVar('GamePadCursorLeftClick') == applied then setLeft(previous) end
		previous, applied = nil, nil
	end
	local function leave(frame)
		if frame and frame ~= current then return end
		current,alertPointer = nil,nil
		monitor:UnregisterAllEvents()
		release()
	end
	refresh=function()
		if current and alertNames[current] then alertPointer=IsGamePadCursorControlEnabled() end
		if not current or InCombatLockdown() or not current:IsVisible()
			or not (IsGamePadCursorControlEnabled() or (IsUsingMouse() and not IsMouselooking()))
			or not watched[current]() then return release() end
		for _, hit in ipairs(GetMouseFoci()) do
			if hit:IsForbidden() then return release() end
			if hit:IsMouseClickEnabled() then
				if hit ~= current then return release() end
				local prefix = CPAPI.CreateKeyChord('PAD1'):match('^(.-)PAD1$')
				local name=alertNames[current]
				if name then
					release()
					if not alertPointer or _G[name]~=current then return end
					local left=bindAlert(prefix)
					if not left then return end
					previous=GetCVar('GamePadCursorLeftClick')
					applied,claimed='none',name
					Mouse.alertKeys=left
					db.Layers:SetPointerClickKeys(left,prefix,'queue:'..name)
					if previous~=applied then setLeft(applied) end
					return
				end
				local context = C_KeyBindings.GetBindingContextForAction('CAMERAORSELECTORMOVE')
				for _, key in ipairs({GetBindingKey('CAMERAORSELECTORMOVE', false, context)}) do
					local mod, button = key:match('^(.-)(PAD[A-Z0-9]+)$')
					if button and mod == prefix then
						if claimed == key and GetCVar('GamePadCursorLeftClick') == applied then return end
						release()
						previous = GetCVar('GamePadCursorLeftClick')
						applied, claimed = button, key
						db.Layers:SetPointerClickKeys({[key]='LeftClick'}, prefix, 'hardware')
						setLeft(button)
						return
					end
				end
				break
			end
		end
		release()
	end
	monitor:SetScript('OnEvent', function(_, event)
		if event == 'MODIFIER_STATE_CHANGED' or event == 'UPDATE_BINDINGS' then refresh() else leave() end
	end)
	local function watch(button, eligible)
		if not button or watched[button] then return end
		watched[button] = eligible
		button:HookScript('OnEnter', function(widget)
			if InCombatLockdown() or not eligible() then return end
			clearContext()
			if current ~= widget then leave() end
			current = widget
			for _, event in ipairs({'MODIFIER_STATE_CHANGED','UPDATE_BINDINGS','PLAYER_REGEN_DISABLED','PLAYER_ENTERING_WORLD','PLAYER_LOGOUT'}) do
				monitor:RegisterEvent(event)
			end
			refresh()
		end)
		button:HookScript('OnLeave', leave)
		button:HookScript('OnHide', leave)
	end
	local function always() return true end
	EventUtil.ContinueOnAddOnLoaded('Blizzard_SocialToast',function()
		for _,name in ipairs({'ShardTransferImminentFrame','ShardTransferImminentMinimizeButton'}) do
			local button=_G[name]
			if button and not button:IsForbidden() and button.GetName and button:GetName()==name
				and button.HasScript and button:HasScript('OnClick') and button:GetScript('OnClick') then
				alertNames[button]=name
				watch(button,always)
				button:HookScript('OnClick',function(widget)
					if CPAPI.JournalCheckpoint then
						CPAPI.JournalCheckpoint('alertClick','native handler returned',alertNames[widget])
					end
				end)
			end
		end
	end)
	local function alertPrompt()
		return StaticPopup_FindVisible and (StaticPopup_FindVisible('SHARD_TRANSFER_IMMINENT_EVENT')
			or StaticPopup_FindVisible('SHARD_TRANSFER_IMMEDIATE'))
	end
	function Mouse:ObserveAlertPress(key)
		if not self.alertKeys or not self.alertKeys[key] then return end
		local main=ShardTransferImminentFrame
		if CPAPI.JournalCheckpoint and main then
			local popup=current==main
			local before=main:IsShown()
			self.alertPress={key=key:match('(PAD[%u%d]+)$'),main=main,popup=popup,before=before,alreadyOpen=popup and not not alertPrompt()}
			CPAPI.JournalCheckpoint('alertResult','input observed',claimed,key)
		end
		return true
	end
	Mouse:HookScript('OnGamePadButtonUp',function(self,button)
		local press=self.alertPress
		if not press or press.key~=button then return end
		self.alertPress=nil
		RunNextFrame(function()
			local observed
			if press.popup then
				observed=not press.alreadyOpen and alertPrompt()
			else
				observed=press.main:IsShown()~=press.before
			end
			CPAPI.JournalCheckpoint('alertResult',press.alreadyOpen and 'unverified' or observed and 'observed' or 'incomplete',
				press.popup and 'confirmation visible' or 'visibility toggled',not not observed)
		end)
	end)
    -- Forever keeps native navigation ownership. Track its pooled objective
    -- controls at layout time so the click chord is armed before the press.
    EventUtil.ContinueOnAddOnLoaded('Blizzard_ObjectiveTracker',function()
        local tracker=ObjectiveTrackerFrame
        if not tracker then return end
        local function visit(node)
            if node:IsForbidden() or not node:IsShown() then return end
            if node:IsMouseClickEnabled() then watch(node,always) end
            for _,child in ipairs({node:GetChildren()}) do visit(child) end
        end
        local function layout() if not InCombatLockdown() then visit(tracker) end end
        if tracker.Update then hooksecurefunc(tracker,'Update',layout) end
        tracker:HookScript('OnShow',layout)
        layout()
    end)
	EventUtil.ContinueOnAddOnLoaded('Blizzard_PVPUI', function()
		watch(HonorFrame and HonorFrame.QueueButton, function() return HonorFrame.type == 'specific' end)
	end)
	EventUtil.ContinueOnAddOnLoaded('Blizzard_Transmog', function()
		local panel = TransmogFrame
		if not panel then return end
		watch(panel.OutfitCollection and panel.OutfitCollection.PurchaseOutfitButton, always)
		local border = panel.OutfitPopup and panel.OutfitPopup.BorderBox
		watch(border and border.OkayButton, function() return panel.OutfitPopup.mode == IconSelectorPopupFrameModes.New end)
		hooksecurefunc('StaticPopup_Show', function(which)
			if which ~= 'CONFIRM_BUY_OUTFIT_SLOT' then return end
			local dialog = StaticPopup_FindVisible(which)
			if dialog then watch(dialog:GetButton1(), function() return dialog.which == which end) end
		end)
	end)
	db:RegisterCallback('OnControllerDisconnected', function() Mouse.alertPress=nil;leave() end)
end

-- Direct function calls from events
Mouse.ACTIONBAR_HIDEGRID = Mouse.SetCameraControl;
Mouse.ACTIONBAR_SHOWGRID = Mouse.SetFreeCursor;

Mouse.GOSSIP_SHOW        = Mouse.SetCameraControl;
Mouse.LOOT_OPENED        = Mouse.SetCameraControl;
Mouse.QUEST_GREETING     = Mouse.SetCameraControl;

---------------------------------------------------------------
-- Compounded queries
---------------------------------------------------------------
function Mouse:ShouldSetFreeCursor(_)
	return is(_, LeftClick) and isnt(_, SpellTargeting) and either(_, GamePadControl, CursorCentered)
end

function Mouse:ShouldSetCenteredCursor(_)
	return is(_, RightClick, GamePadControl) and isnt(_, CursorCentered)
end

function Mouse:ShouldSetCameraControl(_)
	return is(_, RightClick, GamePadControl, CursorCentered) and isnt(_, WorldObjFocus)
end

function Mouse:ShouldFreeCenteredCursor(_)
	return is(_, MenuBinding, GamePadControl, CursorCentered) and isnt(_, WorldObjFocus)
end

function Mouse:ShouldSetCursorWhenMenuIsOpen(_)
	return is(_, MenuBinding, MenuFrameOpen) and isnt(_, CursorControl)
end

function Mouse:ShouldClearCursorOnMovement()
	return is(nil, GamePadControl, CursorControl, IsWorldFocus)
end

---------------------------------------------------------------
-- Base control functions
---------------------------------------------------------------
function Mouse:BeginQueuePointer()
	if self.SetClickChordLayer then self:SetClickChordLayer(nil) end
	self:ClearTimer(self.AttemptSetCameraControl)
	self.cursorRequest=(self.cursorRequest or 0)+1
	local original=self.reticleOverride or self.cursorOverride or CVar_Sticks:Get()
	self.reticleOverride,self.cursorOverride=nil,nil
	self.nativeQueuePointer=true
	CVar_Sticks:Set(0)
	return original
end

function Mouse:EndQueuePointer(original)
	if tonumber(CVar_Sticks:Get())==0 then CVar_Sticks:Set(original) end
	self.nativeQueuePointer=nil
end

-- WoW consumes the next physical controller click on the outfit dialog.
-- Never submit a purchase from an addon script or retry a denied transaction.
if CPAPI.IsRetailVersion then
	local session, monitor, hookedPopup
	local function restore()
		local state = session
		if not state then return end
		session = nil
		monitor:UnregisterAllEvents()
		Mouse.cancelOutfitPointer = nil
		Mouse:EndQueuePointer(state.sticks)
		for key, value in pairs(state.previous) do
			if GetCVar(key) == state.applied[key] then SetCVar(key, value) end
		end
		db.Gamepad:UpdateMouseClickLayer()
		SetGamePadCursorControl(state.pointer)
		SetGamePadFreeLook(state.look)
		ConsolePort:SetCursorObstructor(monitor, false)
		if state.grid and not InCombatLockdown() and db.Cursor and not db.Stack:IsCursorObstructed() then
			db.Cursor:Enable()
		end
	end

	function CPAPI.BeginOutfitConfirmation(okay)
		local popup = TransmogFrame and TransmogFrame.OutfitPopup
		local border = popup and popup.BorderBox
		if not border or okay ~= border.OkayButton or not okay:IsVisible() or not okay:IsEnabled()
			or InCombatLockdown() or GetCurrentKeyBoardFocus() or not IsUsingGamepad() then return end
		local button = db('Settings/UICursorLeftClick')
		if not button or not IsBindingForGamePad(button) then return end
		local x, y = okay:GetCenter()
		if not x or not y then return end
		if session then return session.popup == popup end
		if Mouse.nativeQueuePointer then return end
		if not monitor then
			monitor = CreateFrame('Frame')
			monitor:SetScript('OnEvent', restore)
			db:RegisterCallback('OnControllerDisconnected', restore, monitor)
		end
		if hookedPopup ~= popup then
			hookedPopup = popup
			popup:HookScript('OnHide', function(frame) if session and session.popup == frame then restore() end end)
			border.IconSelectorEditBox:HookScript('OnEditFocusGained', function(edit)
				if session and session.edit == edit then restore() end
			end)
		end
		local state = { popup = popup, edit = border.IconSelectorEditBox, previous = {},
			applied = { GamePadCursorLeftClick = button, GamePadCursorCentering = '0', GamePadCursorAutoDisableJump = '0' },
			pointer = IsGamePadCursorControlEnabled(), look = IsGamePadFreelookEnabled(),
			grid = db.Cursor and db.Cursor:IsShown() }
		state.sticks = Mouse:BeginQueuePointer()
		session = state
		Mouse.cancelOutfitPointer = restore
		for _, event in ipairs({'PLAYER_LOGOUT', 'PLAYER_REGEN_DISABLED', 'PLAYER_ENTERING_WORLD',
			'ADDON_ACTION_BLOCKED', 'ADDON_ACTION_FORBIDDEN'}) do monitor:RegisterEvent(event) end
		ConsolePort:SetCursorObstructor(monitor, true)
		if state.grid then db.Cursor:Disable() end
		if session ~= state then return end
		for key, value in pairs(state.applied) do
			state.previous[key] = GetCVar(key)
			if state.previous[key] and state.previous[key] ~= value then SetCVar(key, value) end
		end
		SetGamePadFreeLook(false)
		SetGamePadCursorControl(true)
		local scale = okay:GetEffectiveScale()
		local ok, err = pcall(SetCursorPosition, x * scale, y * scale)
		if not ok then
			restore()
			error(err, 0)
		end
		return true
	end
end

function Mouse:SetCentered(enabled)
	CVar_Center:Set(db('mouseAlwaysCentered') or enabled)
	return self
end

function Mouse:SetCursorControl(enabled)
	self.cursorRequest = (self.cursorRequest or 0) + 1;
	local request = self.cursorRequest;
	-- We have to use a timer in order to not trigger a race condition between
	-- treating the left click as a button press and a mouse click.
	if enabled then
		if (self.cursorOverride == nil) then
			self.cursorOverride = self.reticleOverride or CVar_Sticks:Get()
		end
		CVar_Sticks:Set(0)
		After(db('mouseFreeCursorEnableTime'), function()
			if request ~= self.cursorRequest then return end
			SetGamePadCursorControl(true)
			if (self.cursorOverride) then
				CVar_Sticks:Set(self.cursorOverride)
				self.cursorOverride = nil;
			end
		end)
	else
		SetGamePadCursorControl(false)
		if (self.cursorOverride) then
			CVar_Sticks:Set(self.cursorOverride)
			self.cursorOverride = nil;
		end
	end
	return self
end

function Mouse:SetFreeLook(enabled)
	SetGamePadFreeLook(enabled)
	return self
end

if C_GamePad.SetAllowHoverEventsWithFreeLook then
	function Mouse:SetHoverEvents(enabled)
		self.restoreHoverOnCamera = not enabled;
		C_GamePad.SetAllowHoverEventsWithFreeLook(enabled)
		return self
	end
else
	function Mouse:SetHoverEvents()
		return self
	end
end

---------------------------------------------------------------
-- Compounded control functions
---------------------------------------------------------------
function Mouse:SetFreeCursor()
	if self.nativeQueuePointer then return self end
	return self
		:SetFreeLook(false)
		:SetCentered(false)
		:SetCursorControl(true)
		:SetHoverEvents(false)
end

function Mouse:SetCenteredCursor()
	if self.nativeQueuePointer then return self end
	self:SetTimer(self.AttemptSetCameraControl, db('mouseAutoClearCenter'))
	return self
		:SetFreeLook(true)
		:SetCentered(true)
		:SetCursorControl(false)
		:SetHoverEvents(true)
end

function Mouse:SetCameraControl()
	if self.nativeQueuePointer then return self end
	self:ClearTimer(self.AttemptSetCameraControl)
	return self
		:SetFreeLook(true)
		:SetCentered(false)
		:SetCursorControl(false)
		:SetHoverEvents(true)
end

function Mouse:AttemptSetCameraControl(_)
	if self.nativeQueuePointer then return self end
	-- TODO: timeout should happen after mouseover ends
	if is(_, WorldObjFocus) then
		return self:SetTimer(self.AttemptSetCameraControl, db('mouseAutoClearCenter'))
	end
	return self:SetCameraControl()
end

---------------------------------------------------------------
-- Handlers
---------------------------------------------------------------
if CPAPI.IsRetailVersion then
	function Mouse:SetClickChordLayer(row)
		self.clickChordRow = row
		-- Selecting a modifier layer only changes the button assignment. WoW owns
		-- the world binding while hidden and the cursor owns focused UI clicks.
	end
end

-- Cursor displacement has no device identity. Only an intentional key, button,
-- or deliberate gamepad stick input transfers interface ownership.
function Mouse:SetDesktopInput(desktop)
	if not self.enabled or self.nativeQueuePointer or (not not self.desktopInput)==desktop then return end
	self.desktopInput=desktop
	db:TriggerEvent('OnDesktopInputChanged',desktop)
end

local mouseKeys={LeftButton='BUTTON1',RightButton='BUTTON2',MiddleButton='BUTTON3',Button4='BUTTON4',Button5='BUTTON5'}
function Mouse:GLOBAL_MOUSE_DOWN(button)
	if CPAPI.JournalPointerMouseDown then CPAPI.JournalPointerMouseDown(button) end
	if button=='RightButton' then CPAPI.JournalWorldRightDown() end
	if (not self.enabled or self.desktopInput or self.nativeQueuePointer) and not CPAPI.HybridInput or not IsUsingMouse() or IsUsingGamepad() then return end
	if self.lastControllerDown and GetTime()-self.lastControllerDown<.18 then return end
	local key=mouseKeys[button]
	if not key or not CPAPI.Scrub(IsKeyDown(key,true)) then return end
	local state=db.Gamepad:GetState()
	if state and state.buttons then
		for _,pressed in ipairs(state.buttons) do if pressed then return end end
	end
	if CPAPI.HybridInput then CPAPI.HybridInput(true) end
	self:SetDesktopInput(true)
end

function Mouse:OnGamePadButtonDown(button)
	if CPAPI.HybridInput then CPAPI.HybridInput(false,button) end
	if not self.enabled and CPAPI.HybridInput then self.lastControllerDown=GetTime();return end
	if CPAPI.HUDControllerActivity then CPAPI.HUDControllerActivity() end
	CPAPI.JournalInput(button,nil,false)
	self.lastControllerDown=GetTime()
	if self.alertKeys and self:ObserveAlertPress(CreateKeyChord(button)) then return self end
    local gamepad=db.Gamepad
    local assigned=gamepad and gamepad.Mouse and gamepad.Mouse.PointerKeys
    local pointerClick=assigned and gamepad:IsMousePointerActive() and assigned[CreateKeyChord(button)]
    local pointerModifier
    local cursor=db.Cursor
    local tracker, changed
    if assigned and cursor and cursor.RefreshTrackerPointer then
        tracker,changed=cursor:RefreshTrackerPointer()
        if changed and cursor.hudMouseKeys then gamepad:UpdateMouseClickLayer() end
    end
    if cursor and cursor.hudMouseKeys then
        assigned=cursor.hudMouseKeys
        pointerClick=assigned[CreateKeyChord(button)]
        if pointerClick then cursor:PressContextMouse(pointerClick,button) end
    elseif self.RefreshContextMouse then
        self:RefreshContextMouse()
        if self.contextHUDKeys then
            assigned=self.contextHUDKeys
            pointerClick=assigned[CreateKeyChord(button)]
            tracker=true
        end
    end
    if self.trackingPointer and pointerClick then
		self:ObserveTrackingPress(button,pointerClick)
		CPAPI.JournalEvent('navigation','TRACKING_CLICK_INTENT',CreateKeyChord(button),pointerClick)
	end
    if self.abilityPointer and pointerClick then
        CPAPI.JournalAbilityPress(pointerClick=='LeftClick' and 'LeftButton' or 'RightButton',CreateKeyChord(button))
    end
    if (self.contextHUDKeys or (cursor and cursor.hudMouseKeys)) and not pointerClick then
        local chord=CreateKeyChord(button)
        local action=GetBindingAction(chord,true)
        if (not action or action=='') and not gamepad.Index.Modifier.Owner[button] then
            local row=gamepad.Mouse.HUDRows[chord:match('^(.-)PAD')]
            local state=row and gamepad:GetState()
            for _,clickButton in pairs(row or {}) do
                local index=C_GamePad.ButtonBindingToIndex(clickButton)
                if index and index>=0 and state and state.buttons[index+1] then return self end
            end
        end
    end
    if assigned and (self.desktopInput or tracker) and (self.contextHUDKeys or gamepad:IsMousePointerActive()) then
        local modifier=gamepad.Index.Modifier.Owner[button]
        if modifier then
            for chord in pairs(assigned) do
                if chord:find(modifier,1,true) then pointerModifier=true; break end
            end
        end
    end
    -- Desktop ownership restoration moves focus. A pointer press (including
    -- the first half of its chord) must reach the already-hovered control.
    if not pointerClick and not pointerModifier then self:SetDesktopInput(false) end
    if self.cancelOutfitPointer and button == db('Settings/UICursorCancel') then
		return self.cancelOutfitPointer()
	end
	if self.activateQueuePointer and not self.nativeQueuePointer then self.activateQueuePointer(true) end
	if self.nativeQueuePointer then
		if not CursorControl() and self.recoverQueuePointer then self.recoverQueuePointer() end
		return
	end
	if pointerClick or pointerModifier then return self end
	local row = self.clickChordRow
	if row and (row.LeftClick == button or row.RightClick == button) then
		return self
	end
	-- A hidden native pointer means the focused interface control owns the
	-- click. Switching camera modes on this same down edge can lose its up.
	if CPAPI.IsRetailVersion and db.Cursor and db.Cursor:IsShown()
		and db.Gamepad.Mouse.Chords and db.Gamepad.Mouse.Chords[CreateKeyChord(button)] then
		return self
	end
	if CPAPI.IsRetailVersion and db.Cursor and db.Cursor.mousePointerPriority
		and (CVar_LClick:IsValue(button) or CVar_RClick:IsValue(button)) then
		return self
	end
	if self:ShouldSetFreeCursor(button) then
		return self:SetFreeCursor()
	end
	if self:ShouldSetCameraControl(button) then
		return self:SetCameraControl()
	end
	if self:ShouldSetCenteredCursor(button) then
		return self:SetCenteredCursor()
	end
	return self
end

function Mouse:UpdateReticle()
	local guid;
	if ( self.enabled and showMouseOverTooltip and CanHoverCenter()
		and not ConsolePort:IsCursorActive()
		and CPAPI.Scrub(IsMouseOver()) ) then
		guid = CPAPI.Scrub(UnitGUID('mouseover'))
	end
	if ( self.mouseOverGUID ~= guid ) then
		self.mouseOverGUID = guid;
		db.Targeting:RequestTooltipUpdate()
	end
end

function Mouse:OnUpdate(elapsed)
	self.elapsed = (self.elapsed or 0) + elapsed;
	if ( self.elapsed < MOUSEOVER_THROTTLE ) then return end;
	self.elapsed = 0;
	if CPAPI.HybridMouseMotion then CPAPI.HybridMouseMotion() end
	if self.RefreshContextMouse then self:RefreshContextMouse() end
	local trackerCursor=db.Cursor
    if trackerCursor and trackerCursor.RefreshTrackerPointer then
        local _,changed=trackerCursor:RefreshTrackerPointer()
        if changed or db.Gamepad.trackerMouseReleasePending then db.Gamepad:UpdateMouseClickLayer() end
    end
    if (self.desktopInput or CPAPI.HybridAwaitPad) and IsUsingGamepad() then
		local state=db.Gamepad:GetState()
		for i,stick in ipairs(state and state.sticks or {}) do
			local name=db.Gamepad.Index.Stick.ID[i]
			if (name=='Left' or name=='Right') and stick.len and stick.len>.45 then
				if CPAPI.HybridInput then CPAPI.HybridInput(false) end
				self:SetDesktopInput(false)
				break
			end
		end
	end
	local cursor = db.Cursor
	if CPAPI.IsRetailVersion and cursor and cursor.pointerWatch and not cursor:IsShown() and
		cursor:GetModifiedPointerRoute(cursor.pointerWatch) ~= cursor.pointerRoute then
		db.Gamepad:UpdateMouseClickLayer()
	end
	if ( self.restoreHoverOnCamera and GamePadControl() and not CursorControl()
		and not ConsolePort:IsCursorActive() ) then
		self:SetHoverEvents(true)
	end
	self:UpdateReticle()
end

---------------------------------------------------------------
-- Handler on/off
---------------------------------------------------------------
function Mouse:RefreshHybridInputs()
	local observe=self.enabled or CPAPI.HybridInput~=nil
	if observe and CPAPI.IsEventValid('GLOBAL_MOUSE_DOWN') then self:RegisterEvent('GLOBAL_MOUSE_DOWN') else self:UnregisterEvent('GLOBAL_MOUSE_DOWN') end
	self:EnableKeyboard(observe)
	self:EnableGamePadButton(observe)
end
function Mouse:SetEnabled(enabled)
	enabled = enabled and not CPAPI.IsNativeNavigationActive();
	if not enabled and self.desktopInput then self:SetDesktopInput(false) end
	self.enabled = enabled;
	self:RefreshHybridInputs()

	if not enabled and self.SetClickChordLayer then self:SetClickChordLayer(nil) end
	if enabled then
		db:SetCVar('GamePadCursorAutoEnable', 0)
		db:SetCVar('CursorFreelookStartDelta', 0.001)
		db:SetCVar('GamePadCursorCenteredEmulation', 0)
		self:SetHoverEvents(not CursorControl())
	end
	(enabled and FrameUtil.RegisterFrameForEvents or FrameUtil.UnregisterFrameForEvents)(self, self.Events);
	self:SetScript('OnUpdate', enabled and self.OnUpdate or nil)
	self:OnVariableChanged()
end

function Mouse:OnDataLoaded()
	self:SetEnabled(db('mouseHandlingEnabled'))
	return CPAPI.BurnAfterReading;
end

function Mouse:OnNativeNavigationChanged()
	self:SetEnabled(db('mouseHandlingEnabled'))
end

function Mouse:OnVariableChanged()
	if not self.enabled then
		self:UpdateReticle()
		self:UnregisterEvent('MODIFIER_STATE_CHANGED')
		self:UnregisterEvent('CURRENT_SPELL_CAST_CHANGED')
		return;
	end
	local modTapModifier = db('doubleTapModifier')
	if not modTapModifier:match('none') then
		self:RegisterEvent('MODIFIER_STATE_CHANGED')
		self.tapWindow = db('doubleTapTimeout')
		self.tapModifier = modTapModifier;
		self.tapTimer = 0;
		self.tapNum = 0;
	else
		self:UnregisterEvent('MODIFIER_STATE_CHANGED')
	end

	local useCursorReticleTargeting = db('mouseFreeCursorReticle')
	if (useCursorReticleTargeting ~= 0) then
		self:RegisterEvent('CURRENT_SPELL_CAST_CHANGED')
	else
		self:UnregisterEvent('CURRENT_SPELL_CAST_CHANGED')
	end
	CVar_Target:Set(useCursorReticleTargeting)
	reverseMouseHandling = db('mouseHandlingReversed')
	showMouseOverTooltip = db('mouseShowCenterTooltip')
	self:UpdateReticle()
end

function Mouse:OnHintsFocus(focus, disableMouseHandling)
	if self.enabled and not self.desktopInput and not disableMouseHandling and not self.nativeQueuePointer then
		if CPAPI.IsRetailVersion and (focus or (db.Cursor and db.Cursor:IsShown()))
			and db.Gamepad:IsMousePointerActive() then return end
		self:SetCameraControl()
	end
end

db:RegisterCallback('Settings/mouseHandlingEnabled', Mouse.SetEnabled, Mouse)
db:RegisterSafeCallback('OnNativeNavigationChanged', Mouse.OnNativeNavigationChanged, Mouse)
db:RegisterCallback('OnHintsFocus', Mouse.OnHintsFocus, Mouse)
---------------------------------------------------------------
-- Variables
---------------------------------------------------------------
db:RegisterCallbacks(Mouse.OnVariableChanged, Mouse,
	'Settings/doubleTapModifier',
	'Settings/doubleTapTimeout',
	'Settings/mouseFreeCursorReticle',
	'Settings/mouseHandlingReversed',
	'Settings/mouseShowCenterTooltip'
);
---------------------------------------------------------------
Mouse:SetScript('OnKeyDown',function(self,key)
	if GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus() then return end
	if (not self.enabled and not CPAPI.HybridInput) or not key or key:match('^PAD') or not CPAPI.Scrub(IsKeyDown(key,true)) then return end
	if key:match('SHIFT$') or key:match('CTRL$') or key:match('ALT$') or key:match('META$') then return end
	if CPAPI.HybridInput then CPAPI.HybridInput(true) end
	if not self.enabled then return end
	CPAPI.JournalInteractKeyboard(key)
	self:SetDesktopInput(true)
end)
Mouse:EnableKeyboard(false)
Mouse:SetScript('OnGamePadButtonDown', Mouse.OnGamePadButtonDown)
Mouse:HookScript('OnGamePadButtonUp',function(_,button) CPAPI.JournalInput(button,nil,true) end)
Mouse:SetScript('OnUpdate', Mouse.OnUpdate)
Mouse:EnableGamePadButton(false)
Mouse:SetPropagateKeyboardInput(true)

---------------------------------------------------------------
do -- Cursor reset workaround (button script not triggered)
---------------------------------------------------------------
	local ButtonListeners = { -- { button = { [reverseHandling] = CVar } }
		LeftButton = {
			[true]  = CVar_RClick;
			[false] = CVar_LClick;
		};
		RightButton = {
			[true]  = CVar_LClick;
			[false] = CVar_RClick;
		};
	};

	WorldFrame:HookScript('OnMouseUp', function(_, button)
		if not CursorControl() or not Mouse.enabled then return end;
		local row = Mouse.clickChordRow
		if row and ((button == 'RightButton' and row.RightClick) or
			(button == 'LeftButton' and row.LeftClick)) then return end

		local key  = ButtonListeners[button];
		local cvar = key and key[reverseMouseHandling];
		local btn  = cvar and cvar:Get();

		if is(btn, RightClick) and isnt(btn, WorldObjFocus) then
			Mouse:SetCameraControl()
		end
	end)
end
