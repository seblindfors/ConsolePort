---------------------------------------------------------------
-- Interface cursor
---------------------------------------------------------------
-- Creates a cursor used to manage the interface with D-pad.
-- Operates recursively on frames and calculates appropriate
-- actions based on node priority and position on screen.
-- Leverages ConsolePortNode for interface scans.

local env, db, name = CPAPI.GetEnv(...);
local function IsNativeBagSlot(node)
	return ContainerFrameItemButtonMixin and node.GetSlotAndBagID
		and node.GetSlotAndBagID == ContainerFrameItemButtonMixin.GetSlotAndBagID
end
local function IsBlizzardBagSlot(node)
	return CPAPI.IsRetailVersion and IsNativeBagSlot(node)
end
local Cursor, Node, Input, Stack, Scroll, Fade, Hooks =
	CPAPI.EventHandler(ConsolePortCursor, {
		'PLAYER_REGEN_ENABLED';
		'PLAYER_REGEN_DISABLED';
		'PLAYER_LEAVING_WORLD';
		'ADDON_ACTION_FORBIDDEN';
		'ADDON_ACTION_BLOCKED';
	}),
	env.Node,
	ConsolePortInputHandler,
	ConsolePortUIStackHandler,
	ConsolePortUIScrollHandler,
	db.Alpha.Fader, db.Hooks;

db:Register('Cursor', Cursor, true); env.Cursor = Cursor;
Cursor.InCombat = InCombatLockdown;

---------------------------------------------------------------
-- Events
---------------------------------------------------------------
function Cursor:PLAYER_LEAVING_WORLD()
	self.interruptedNode,self.interruptedOwner,self.focusRetry=nil,nil,nil
	self.onEnableCallback=nil
	if self.recoveryTimer then self.recoveryTimer:Cancel();self.recoveryTimer=nil end
	-- A cancelled recovery must not leave navigation permanently paused.
	self.isCombatPaused=InCombatLockdown() or nil
end

function Cursor:PLAYER_REGEN_DISABLED()
	CPAPI.InvalidateGameplay()
	if self.recoveryTimer then
		self.recoveryTimer:Cancel()
		self.recoveryTimer = nil
	end
	self.onEnableCallback = nil
	self.isCombatPaused = true;
	self.interruptedNode, self.interruptedOwner = nil, nil
	if self:IsShown() then
		local node = self:GetCurrentNode()
		if node and not node:IsForbidden() and not node.GetElementData then
			self.interruptedNode, self.interruptedOwner = node, Stack:GetVisibleOwner(node)
		end
	end
	if self:IsShown() then
		Fade.Out(self, 0.2, self:GetAlpha(), 0)
		self:ShowAfterCombat(true)
		self:SetFlashNextNode()
		self:Release()
	end
end

function Cursor:PLAYER_REGEN_ENABLED()
	CPAPI.InvalidateGameplay()
	-- in case the cursor is showing and waiting to hide OOC
	if self:IsShown() and (not self.showAfterCombat or select(2, self:IsObstructed())) then
		self:Hide()
	end
	if self.recoveryTimer then return end
	-- The stack and cursor unlock together, including the longer spirit-release delay.
	local delay = db('UIleaveCombatDelay') * (UnitIsDead('player') and 2 or 1)
	self.recoveryTimer = C_Timer.NewTimer(delay, function()
		self.recoveryTimer = nil
		if InCombatLockdown() then return end
		self.isCombatPaused = nil
		local restore, callback = self.showAfterCombat, self.onEnableCallback
		self.showAfterCombat, self.onEnableCallback = nil, nil
		local node, owner = self.interruptedNode, self.interruptedOwner
		self.interruptedNode, self.interruptedOwner = nil, nil
		local hasFrames = Stack:RefreshAfterCombat()
		if restore and not (db.Mouse and db.Mouse.desktopInput) and IsGamePadFreelookEnabled() and not Stack:IsCursorObstructed() and not select(2, self:IsObstructed())
			and (hasFrames or self:IsOnDemand() or db('UIaccessUnlimited')) then
			if not self:IsShown() then self:Show() end
			Fade.In(self, 0.2, self:GetAlpha(), 1)
			if callback then callback() else
				self:SetBasicControls()
				if not (node and owner and not node:IsForbidden() and node:IsVisible()
					and Stack:GetVisibleOwner(node)==owner and self:SetCurrentNode(node,true)) then self:Refresh() end
			end
		elseif self:IsShown() then
			self:Hide()
		end
	end)
end

-- The native battle bar owns cooldowns, icons and turn legality. Bind only
-- while focus is inside it. Confirmation dialogs keep ordinary navigation.
local battleKeys = {'PAD3','PAD4','PADLSHOULDER','PADRSHOULDER'}
local battleLabels, battleHotKeys, battleOverrides = {}, {}, {}
local function belongsTo(node,parent)
	while node do
		if node == parent then return true end
		node = node:GetParent()
	end
end

-- Only the native Forever listing form. Its generated radio callbacks
-- feed the protected automatic search on the next active-entry update.
local function listingDropdown(node)
	local form = CPAPI.IsCamelotVersion and LFGListingFrame
	if not form or not node then return end
	local view = form.ActivityView
	if view and node == view.PlayStyleDropdown then return 'playstyle' end
	if view and node == view.VoiceChatDropdown then return 'voice' end
	if form.GroupRoleButtons and node == form.GroupRoleButtons.RoleDropdown then return 'role' end
end

local function clearBattleKey(owner,key)
	local claim = battleOverrides[key]
	battleOverrides[key] = nil
	if claim and not InCombatLockdown() and claim.widget:GetOverride(true)==claim.current then
		if claim.previous then claim.widget:SetOverride(claim.previous)
		else claim.widget:ClearOverride(owner) end
		if claim.widget:GetOverride(true)~=claim.previous then
			CPAPI.JournalFinding('bindings','PET_RESTORE_FAILED','Previous shoulder or face binding restored',key,'confirmed failure','Cursor.clearBattleKey','error')
		end
	end
	local label = battleLabels[key]
	if label then label:Hide() end
	local hotKey = battleHotKeys[key]
	if hotKey then
		hotKey.region:SetAlpha(hotKey.alpha)
		battleHotKeys[key] = nil
	end
end

function Cursor:ClearPetShortcuts()
	if not self.petShortcuts then return end
	self.petShortcuts = nil
	CPAPI.JournalState('petbattle','shortcuts',false)
	for _, key in ipairs(battleKeys) do clearBattleKey(self,key) end
end

function Cursor:SetPetShortcuts(node)
	local bar = PetBattleFrame and PetBattleFrame.BottomFrame
	if not bar or not bar:IsVisible() or not belongsTo(node,bar) then return end
	local picker = bar.PetSelectionFrame
	if not picker or not bar.abilityButtons then return end
	local choosing = picker:IsShown()
	local confirm, cancel = db('UICursorLeftClick'), db('UICursorCancel')
	self.petShortcuts = node
	for i,key in ipairs(battleKeys) do
		local button
		if choosing then button = picker['Pet'..i]
		else button = i==4 and bar.SwitchPetButton or bar.abilityButtons[i] end
		local claim = battleOverrides[key]
		local usable = button and button:IsVisible() and key~=confirm and key~=cancel
		if claim and (not usable or claim.target~=button or claim.widget:GetOverride(true)~=claim.current) then
			clearBattleKey(self,key)
			claim = nil
		end
		if usable and not claim then
			local widget = Input:GetWidget(key,self)
			local previous = widget:GetOverride(true)
			widget:Button(button,true,'LeftButton',true)
			battleOverrides[key] = {widget=widget,previous=previous,current=widget:GetOverride(true),target=button}
			CPAPI.JournalState('petbattle','shortcuts',true)
			if not battleOverrides[key].current then CPAPI.JournalFinding('petbattle','OVERRIDE_MISSING','An override after claiming the pet shortcut',key,'confirmed failure','Cursor.SetPetShortcuts','error') end
			local label = battleLabels[key]
			if not label then
				label = button:CreateFontString(nil,'OVERLAY','GameFontNormalSmall')
				battleLabels[key] = label
			end
			if button.HotKey then
				battleHotKeys[key] = {region=button.HotKey,alpha=button.HotKey:GetAlpha()}
				button.HotKey:SetAlpha(0)
			end
			label:SetParent(button)
			label:ClearAllPoints()
			label:SetPoint('BOTTOMRIGHT',button,'BOTTOMRIGHT',-1,2)
			label:SetText(db.Hotkeys:GetButtonSlugForChord(key) or key)
			label:Show()
		end
	end
end

if CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion then
	env.OnAddonLoaded('Blizzard_PetBattleUI',function()
		local panel = PetBattleFrame
		if not panel or not panel.BottomFrame or not panel.BottomFrame.PetSelectionFrame then return end
		local picker = panel.BottomFrame.PetSelectionFrame
		local opening = 0
		local function changed()
			if InCombatLockdown() or not Cursor:IsShown() or (CPAPI.IsCamelotVersion and CPAPI.IsNativeNavigationActive()) then return end
			Cursor:ClearPetShortcuts()
			if not panel:IsVisible() then return end
			for _, name in ipairs(env.StaticPopupStack) do
				local popup = _G[name]
				if popup and popup:IsVisible() then return end
			end
			if picker:IsVisible() then
				for i=1,3 do
					local pet = picker['Pet'..i]
					if pet and pet:IsVisible() and pet:IsEnabled() then Cursor:SetCurrentNodeIfActive(pet); return end
				end
			end
			local first = panel.BottomFrame.abilityButtons and panel.BottomFrame.abilityButtons[1]
			if first and first:IsVisible() then Cursor:SetCurrentNodeIfActive(first) else Cursor:Refresh() end
		end
		panel:HookScript('OnShow',function()
			opening = opening + 1
			local serial = opening
			RunNextFrame(function()
				if opening==serial and panel:IsVisible() then changed() end
			end)
		end)
		picker:HookScript('OnShow',changed)
		picker:HookScript('OnHide',changed)
		panel:HookScript('OnHide',function() opening=opening+1; Cursor:ClearPetShortcuts() end)
	end)
end

-- A physical mouse click can fail without ever starting the gamepad pointer session.
-- Let Blizzard and the pointer owner finish dispatch before restoring panel input.
function Cursor:RecoverOutfitNavigation(action)
	if action ~= 'AddNewOutfit()' and action ~= 'C_TransmogOutfitInfo.AddNewOutfit()' then return end
	local panel = TransmogFrame
	if not panel or not panel:IsVisible() or self.outfitRecoveryPending then return end
	local popup = panel.OutfitPopup
	if not popup or not popup:IsVisible() then return end
	self.outfitRecoveryPending = true
	RunNextFrame(function()
		self.outfitRecoveryPending = nil
		CPAPI.ObserveOutfitRecovery(self)
		if InCombatLockdown() or panel ~= TransmogFrame or not panel:IsVisible()
			or popup ~= panel.OutfitPopup or not db('Gamepad/Active') then return end
		if db.Mouse.cancelOutfitPointer then db.Mouse.cancelOutfitPointer() end
		local edit = popup.BorderBox.IconSelectorEditBox
		if edit and GetCurrentKeyBoardFocus() == edit then edit:ClearFocus() end
		if Stack:IsCursorObstructed() or GetCurrentKeyBoardFocus() or db.Mouse.nativeQueuePointer then return end
		local target
		for _, key in ipairs(env.StaticPopupStack) do
			local dialog = _G[key]
			if dialog and dialog:IsVisible() then
				if dialog.which ~= 'ADDON_ACTION_FORBIDDEN' then return end
				target = dialog.GetButton2 and dialog:GetButton2() or dialog.button2
				break
			end
		end
		db.Mouse:SetCameraControl()
		self:Enable()
		target = target or (popup:IsVisible() and popup.BorderBox.CancelButton)
		if target and target:IsVisible() and target:IsEnabled() and self:SetCurrentNodeIfActive(target) then return end
		if self:IsShown() then
			self:SetBasicControls()
			self:Refresh()
		end
	end)
end

function Cursor:ADDON_ACTION_BLOCKED(_, action)
	self:RecoverOutfitNavigation(action)
end

function Cursor:ADDON_ACTION_FORBIDDEN(addOnName, action)
	if action == 'AddNewOutfit()' or action == 'C_TransmogOutfitInfo.AddNewOutfit()' then
		self:RecoverOutfitNavigation(action)
	end
	if ( addOnName == name ) then
		env.HandleTaintError(action)
	end
end

---------------------------------------------------------------
-- Cursor state
---------------------------------------------------------------
function Cursor:OnClick()
	self:SetEnabled(not self:IsShown())
end

function Cursor:IsOnDemand()
	return db('UIshowOnDemand') or CPAPI.IsNativeNavigationActive();
end

db:RegisterCallback('OnDesktopInputChanged',function(self,desktop)
	if desktop then
		local node=self:GetCurrentNode()
		self.inputResume=self:IsShown() or nil
		self.inputNode=self.inputResume and node or nil
		local parent=self.inputNode
		while parent do
			if parent:IsForbidden() or parent.GetElementData then self.inputNode=nil;break end
			parent=parent:GetParent()
		end
		self.inputOwner=self.inputNode and Stack:GetVisibleOwner(node) or nil
		if self.inputResume then self:Disable() end
	else
		local resume,node,owner=self.inputResume,self.inputNode,self.inputOwner
		self.inputResume,self.inputNode,self.inputOwner=nil,nil,nil
		local frames=Stack:GetVisibleCursorFrames()
		if not frames or db.Mouse.nativeQueuePointer or Stack:IsCursorObstructed() then return end
		if self:InCombat() or self.isCombatPaused then
			if resume then self:ShowAfterCombat(true) end
			return
		end
		if CPAPI.IsCamelotVersion then
			local _,_,native=Stack:GetForeverPanel()
			if native then return end
		end
		if resume then
			self:Enable()
			if self:IsShown() and node and owner and not node:IsForbidden() and node:IsVisible() and Stack:GetVisibleOwner(node)==owner then
				self:SetCurrentNode(node,true,true)
			end
		else self:OnStackChanged(frames) end
	end
end,Cursor)

function Cursor:OnStackChanged(hasFrames)
	if hasFrames and CPAPI.JournalPointerWindow then CPAPI.JournalPointerWindow('interface') end
	if db.Mouse and db.Mouse.desktopInput then
		-- A changed panel stack can put a dialog above the previously focused row.
		self.inputNode,self.inputOwner=nil,nil
		if not hasFrames then self.inputResume=nil end
		return
	end
	if CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion then
		if Stack:IsCursorObstructed() then
			if self.ResetPointerInput then self:ResetPointerInput() end
			if self:IsShown() then
				self.resumeAfterObstructor = true
				self:Disable()
			end
			return
		elseif self.resumeAfterObstructor then
			self.resumeAfterObstructor = nil
			if hasFrames then
				-- The native navigator can take focus while a ring is open.
				if CPAPI.IsCamelotVersion then
					local _,_,native=Stack:GetForeverPanel()
					if native then return end
				end
				return self:Enable()
			end
		end
	end
	if CPAPI.IsCamelotVersion then
		local panel, modal, native = Stack:GetForeverPanel()
		local previous, previousModal = self.foreverPanel, self.foreverModal
		self.foreverPanel = panel
		self.foreverModal = modal and panel or nil
		if self.foreverModal and not previousModal and self:IsShown() then
			local node = self:GetCurrentNode()
			local owner = Stack:GetVisibleOwner(node)
			local ancestor = node
			while owner and ancestor and ancestor ~= owner do
				if ancestor:IsForbidden() or ancestor.GetElementData then owner = nil; break end
				ancestor = ancestor:GetParent()
			end
			self.foreverReturnNode = owner and not owner.GetElementData and node or nil
			self.foreverReturnOwner = self.foreverReturnNode and owner or nil
		end
		local restore = previousModal and not modal and self.foreverReturnNode
		local restoreOwner = self.foreverReturnOwner
		if not modal then self.foreverReturnNode, self.foreverReturnOwner = nil, nil end
		if native then
			if self:IsShown() then self:Disable() end
			return
		elseif panel and IsGamePadFreelookEnabled() and not self:InCombat() and not self.isCombatPaused then
			if panel ~= previous then
				if self:IsShown() then
					if restore and restoreOwner == panel and not restore:IsForbidden() and restore:IsVisible()
						and Stack:GetVisibleOwner(restore) == panel and self:SetCurrentNode(restore, true) then return end
					self:RefreshToFrame(panel, true)
				elseif not db('UIshowOnDemand') then
					self.foreverAutoCursor = true
					self:RefreshToFrame(panel)
				end
			end
			return
		elseif previous and not panel then
			if self.foreverAutoCursor then
				self.foreverAutoCursor = nil
				if not Stack:GetVisibleOwner(self:GetCurrentNode()) then self:Disable() end
			elseif previousModal and self:IsShown() and not self:InCombat() then
				self:Refresh()
			end
		end
	end
	if self:IsOnDemand() or not IsGamePadFreelookEnabled() then
		return
	end
	if hasFrames and self:IsShown() and not self.isCombatPaused and not self:InCombat() and not db('UIaccessUnlimited') then
		local owner, wasTracked = Stack:GetVisibleOwner(self:GetCurrentNode())
		if wasTracked and not owner then return self:Refresh() end
	end
	return self:SetEnabled(hasFrames)
end

function Cursor:SetEnabled(enable)
	if enable then
		return self:Enable()
	end
	return self:Disable()
end

function Cursor:Enable()
	if db.Mouse and db.Mouse.desktopInput then return end
	if db.Mouse and db.Mouse.nativeQueuePointer then return end
	if CPAPI.IsNativeNavigationActive() and SmartNavigation and SmartNavigation:GetActiveFrame()
		and not Stack:GetVisibleCursorFrames() then return end
	local inCombat, disabled = self:IsObstructed()
	if disabled then
		return
	elseif inCombat or self.isCombatPaused then
		return self:ShowAfterCombat(true)
	end
	if not self:IsShown() then
		self:Show()
		self:SetBasicControls()
		return self:Refresh()
	end
end

function Cursor:Disable()
	self.focusRetry=nil
	local inCombat, disabled = self:IsObstructed()
	if inCombat or disabled or self.isCombatPaused then
		self:ShowAfterCombat(false)
	end
	if self:IsShown() and not inCombat then
		self:Hide()
	end
end

function Cursor:OnShow()
	self:SetScale(UIParent:GetEffectiveScale())
	if self.SyncMousePointerPriority then self:SyncMousePointerPriority() end
	if CPAPI.IsRetailVersion then db.Layers:SyncPointerClickKeys() end
	db:TriggerEvent('OnCursorShow', self)
end

function Cursor:OnHide()
	self.foreverAutoCursor, self.foreverReturnNode, self.foreverReturnOwner = nil, nil, nil
	self.timer = 0
	self:SetAlpha(1)
	self:SetFlashNextNode()
	self:Release()
	if self.SyncMousePointerPriority then self:SyncMousePointerPriority() end
	self.Blocker:Hide()
	if CPAPI.IsRetailVersion then db.Layers:SyncPointerClickKeys() end
	db:TriggerEvent('OnCursorHide', self)
end

function Cursor:Release()
	if self.releasing then return end
	self.releasing = true
	if self.LeaveAltarChoicesUnless then self:LeaveAltarChoicesUnless(nil) end
	if self.LeaveFolioChoicesUnless then self:LeaveFolioChoicesUnless(nil) end
	if self.UpdateContextGuidance then self:UpdateContextGuidance(nil) end
	self:SyncCharacterControls(nil)
	if self.ClearInterfaceTabs then self:ClearInterfaceTabs() end
	if self.pointerOwner then self:ReleaseNativePointer() end
	if self.petShortcuts then self:ClearPetShortcuts() end
	self.selectionSerial = (self.selectionSerial or 0) + 1
	self.cancelTarget, self.boundNode = nil, nil
	self.pendingCancelNode, self.pendingCloseButton = nil, nil
	Scroll:Release()
	if CPAPI.EnchantActions then CPAPI.EnchantActions:Release() end
	Node.ClearCache()
	if self.hoveredNode then self:OnLeaveNode(self.hoveredNode) else Hooks:OnNodeLeave() end
	self:SetHighlight()
	Input:Release(self)
	self.releasing = nil
end

function Cursor:IsObstructed()
	return self:InCombat(), (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and Stack:IsCursorObstructed() or false, self.isCombatPaused;
end

function Cursor:IsAnimating()
	return self.ScaleInOut:IsPlaying()
end

function Cursor:ShowAfterCombat(enabled)
	self.showAfterCombat = enabled
end

local function bankFocusRoot()
	local panel = BankFrame and BankFrame.BankPanel
	local settings = panel and panel.TabSettingsMenu
	if not settings or not settings:IsVisible() then return end
	if ConsolePortKeyboard and ConsolePortKeyboard:IsVisible() then return ConsolePortKeyboard end
	for _, name in ipairs(env.StaticPopupStack) do
		local popup = _G[name]
		if popup and popup:IsVisible() then return popup end
	end
	local dropdown = Menu and Menu.GetManager and Menu.GetManager():GetOpenMenu()
	if dropdown and not dropdown:IsForbidden() and dropdown:IsVisible() then return dropdown end
	return settings
end

function Cursor:ScanUI()
	local root = self.foreverModal or BankFrame and bankFocusRoot()
	if not root and self.listingSession then root = self.listingSession.menu end
	if env.ActiveTrainerMenu then root = env.ActiveTrainerMenu() or root end
	if not root and env.InteriorFocus and belongsTo(self:GetCurrentNode(), WorldMapFrame) and not env.InteriorFocus.FloorPicker:IsMenuOpen() then root=env.InteriorFocus end
	if CPAPI and CPAPI.GetTalentPlannerPanel then root = CPAPI.GetTalentPlannerPanel() or root end
	if root then return Node(root) end
	if db('UIaccessUnlimited') and not CPAPI.IsNativeNavigationActive() then
		Node(unpack(env.UnlimitedFrameStack))
	else
		Node(Stack:GetVisibleCursorFrames())
	end
end

function Cursor:Refresh()
	if self.releasing then return end
	local serial = self.selectionSerial
	local current = self.Cur
	if not self.enteringNode and not (current and current.trackOwner and self:ResolveTrackFocus(current) == current.node) then
		self:OnLeaveNode(self.hoveredNode)
	end
	if serial ~= self.selectionSerial then return self.boundNode end
	self:ScanUI()
	return self:AttemptSelectNode()
end

function Cursor:RefreshToFrame(frame, refocus)
	if db.Mouse and db.Mouse.desktopInput then return end
	local combat, disabled = self:IsObstructed()
	if combat or disabled then return end
	if refocus or not self:IsShown() then
		if not self:IsShown() then self:Show() end
		self:SetBasicControls()
		self:OnLeaveNode(self:GetCurrentNode())
		self:SetFlashNextNode()
		Node(self.foreverModal or BankFrame and bankFocusRoot() or frame)
		return self:AttemptSelectNode()
	end
end

function Cursor:SetCurrentNode(node, assertNotMouse, forceEnable)
	if db.Mouse and db.Mouse.desktopInput then return end
	local combat, disabled, paused = self:IsObstructed()
	if self.releasing or disabled or not Node.IsRelevant(node) then return end
	if CPAPI.IsCamelotVersion and Stack.IsNativeNode(node) then return end
	local isGamepadActive = IsGamePadFreelookEnabled()

	-- Prerequisites
	if self:IsOnDemand() and not self:IsShown() then return end;
	if not isGamepadActive and not forceEnable then return end;

	if combat or paused then
		local owner = Stack:GetVisibleOwner(node)
		self:SetOnEnableCallback(function()
			if (not owner or Stack:GetVisibleOwner(node) == owner)
				and self:SetCurrentNode(node, assertNotMouse, forceEnable) then return end
			self:SetBasicControls()
			self:Refresh()
		end)
		return true
	end
	local root = self.foreverModal or BankFrame and bankFocusRoot()
	if env.ActiveTrainerMenu then root = env.ActiveTrainerMenu() or root end
	if not root and env.InteriorFocus and belongsTo(node, WorldMapFrame.ScrollContainer) and not env.InteriorFocus.FloorPicker:IsMenuOpen() then root=env.InteriorFocus end
	if CPAPI and CPAPI.GetTalentPlannerPanel then root = CPAPI.GetTalentPlannerPanel() or root end
	if root and not belongsTo(node, root) then return end
	local object = Node.ScanLocal(node)[1]
	if object and (not assertNotMouse or isGamepadActive or forceEnable) then
		self:SetBasicControls()
		self:SetFlashNextNode()
		self:SetCurrent(object)
		CPAPI.JournalFocus(object.node,self.Cur and self.Cur.node)
		self:SelectAndPosition(self:GetSelectParams(object, true, true))
		self:Chime()
		return true;
	end
end

function Cursor:SetCurrentNodeIfActive(...)
	if self:IsShown() then
		return self:SetCurrentNode(...)
	end
end

function Cursor:SetOnEnableCallback(callback, ...)
	local inCombat, disabled, isCombatPaused = self:IsObstructed()
	if disabled then
		return
	end
	if not inCombat and not isCombatPaused then
		return callback(self, ...)
	end
	self.onEnableCallback = GenerateClosure(callback, self, ...)
end

-- A newly opened panel can briefly have zero rows while its provider
-- replaces them. Retry once on the next frame, then rely on stack events.
local function recoverFocus(self)
	if not self.focusRetry then return end
	self.focusRetry=nil
	local disabled,obstructed=self:IsObstructed()
	if disabled or obstructed or self.isCombatPaused or self:IsShown() or self:IsOnDemand()
		or db.Mouse and (db.Mouse.desktopInput or db.Mouse.nativeQueuePointer)
		or not IsGamePadFreelookEnabled() or Stack:IsCursorObstructed()
		or not Stack:GetVisibleCursorFrames() then return end
	self:OnStackChanged(true)
	if self:IsShown() and not self:IsCurrentNodeDrawn() then self:Hide() end
end

function Cursor:OnUpdate(elapsed)
	if self.isCombatPaused or self:InCombat() then return end
	if self.SyncMousePointerPriority then self:SyncMousePointerPriority() end
	if self.pointerWatch and self:GetModifiedPointerRoute(self.pointerWatch) ~= self.pointerRoute then
		db.Gamepad:UpdateMouseClickLayer()
	end
	if not self:IsCurrentNodeDrawn() then
		self:SetFlashNextNode()
		if not self:Refresh() then
			self:Hide()
			if not self.focusRetry and Stack:GetVisibleCursorFrames() and not self:IsOnDemand() then
				self.focusRetry=true
				CPAPI.Next(recoverFocus,self)
			end
		end
	else
		self:RefreshAnchor()
	end
end

---------------------------------------------------------------
-- Navigation and input
---------------------------------------------------------------
do  -- Create input proxy for basic controls
	local InputProxy = function(key, self, isDown)
		Cursor:Input(key, self, isDown)
	end

	local DpadRepeater = function(self, elapsed)
		if not self.state then return end
		self.repeatHeld=(self.repeatHeld or 0)+elapsed
		self.timer = self.timer + elapsed
		if self.timer >= env.NavigationRepeatInterval(self:GetAttribute('ticker'),self.repeatHeld) then
			local func = self:GetAttribute(CPAPI.ActionTypeRelease)
			if ( func == 'UIControl' ) then
				self[func](self, self.state, self:GetAttribute('id'))
			end
			self.timer = 0
		end
	end

	local DpadInit = function(self, dpadRepeater)
		if not db('UIholdRepeatDisable') then
			self:SetAttribute('timer', -db('UIholdRepeatDelayFirst'))
			self:SetAttribute('ticker', db('UIholdRepeatDelay'))
			self:SetScript('OnUpdate', dpadRepeater)
			self:Show()
		end
	end

	local DpadClear = function(self)
		self:SetScript('OnUpdate', nil)
		self:Hide()
	end

	function Cursor:GetBasicControls()
		--  @init : (optional) function to set up properties
		--  @clear: (optional) function to run when clearing
		--  @args : (optional) properties for initialization
		if not self.DpadControls then
			self.DpadControls = {
				PADDUP    = {GenerateClosure(InputProxy, 'PADDUP'),    DpadInit, DpadClear, DpadRepeater};
				PADDDOWN  = {GenerateClosure(InputProxy, 'PADDDOWN'),  DpadInit, DpadClear, DpadRepeater};
				PADDLEFT  = {GenerateClosure(InputProxy, 'PADDLEFT'),  DpadInit, DpadClear, DpadRepeater};
				PADDRIGHT = {GenerateClosure(InputProxy, 'PADDRIGHT'), DpadInit, DpadClear, DpadRepeater};
			};
		end
		if not self.BasicControls then
			self.BasicControls = CopyTable(self.DpadControls)
		end
		for key in pairs(self.BasicControls) do
			if not self.DpadControls[key] then
				self.BasicControls[key] = nil;
			end
		end
		self.DynamicControls = {
			db('Settings/UICursorSpecial');
			db('Settings/UICursorCancel');
		};
		for _, key in ipairs(self.DynamicControls) do
			if not self.BasicControls[key] then
				self.BasicControls[key] = {GenerateClosure(InputProxy, key)}
			end
		end
		return self.BasicControls;
	end

	local SetDirectUIControl = function(self, button, settings)
		Input:SetCommand(button, self, true, 'LeftButton', 'UIControl', unpack(settings));
	end

	function Cursor:IsDynamicControl(key)
		return self.DynamicControls and tContains(self.DynamicControls, key)
	end

	function Cursor:SetBasicControls()
		Input:Release(self)
		local controls = self:GetBasicControls()
		for button, settings in pairs(controls) do
			SetDirectUIControl(self, button, settings);
		end
	end

	function Cursor:SetBasicControl(button)
		local settings = self:GetBasicControls()[button];
		if settings then
			SetDirectUIControl(self, button, settings);
		end
	end

	-- Callbacks to reset controls when inputters change
	do local function ResetControls(self) self.BasicControls, self.DynamicControls = nil; end
		db:RegisterCallbacks(ResetControls, Cursor,
			'Settings/UICursorSpecial',
			'Settings/UICursorCancel',
			'Settings/UICursorLeftClick',
			'Settings/UICursorRightClick'
		);
	end

	-- Emulated clicks for handlers that do not use OnClick (this may be unsafe)
	local disconnectCount = 0
	db:RegisterCallback('OnControllerDisconnected', function()
		disconnectCount = disconnectCount + 1
		Cursor.interruptedNode,Cursor.interruptedOwner,Cursor.focusRetry=nil,nil,nil
		if Cursor.pointerOwner then Cursor:ReleaseNativePointer() end
	end)

	local function GetPressedTarget(self, down)
		local node = self.node
		local serial, device, data = self.pressSerial, self.pressDevice, self.pressData
		self.pressSerial, self.pressDevice, self.pressData = nil, nil, nil
		if Cursor:InCombat() or not Cursor:IsShown() or node ~= Cursor.boundNode or node ~= Cursor:GetCurrentNode()
			or not Node.IsRelevant(node) then return end
		if Cursor.Cur.trackOwner and Cursor:ResolveTrackFocus(Cursor.Cur) ~= node then return end
		local element
		if type(node.GetElementData) == 'function' then
			element = node:GetElementData()
			if issecretvalue and issecretvalue(element) then return end
		end
		if down == true then
			self.pressSerial, self.pressDevice, self.pressData = Cursor.selectionSerial, disconnectCount, element
			return node
		elseif down == false and serial and serial == Cursor.selectionSerial
			and device == disconnectCount and data == element then
			return node
		end
	end

	-- A controller targets the focused pin, which can be far from the mouse pointer.
	-- Snapshot the active gesture so a modifier change cannot turn a journal click into a waypoint.
	local function GetBossWaypointProvider(node, button)
		if not CPAPI.IsRetailVersion or button ~= 'LeftButton' or node.pinTemplate ~= 'EncounterJournalPinTemplate'
			or not WorldMapFrame or node:GetMap() ~= WorldMapFrame or not WaypointLocationDataProviderMixin then return end
		for provider in pairs(WorldMapFrame.dataProviders) do
			if provider.OnPinMouseActionHandler == WaypointLocationDataProviderMixin.OnPinMouseActionHandler
				and provider.CanPlacePin and provider:CanPlacePin() then return provider end
		end
	end

	-- These controls depend on a native mouse event. A secure click proxy
	-- still calls Button:Click(), and executing a pin script enters map Lua
	-- on the addon's call stack. Use the Retail gamepad input API instead.
	local function IsNativePointerTarget(node, button)
		if not CPAPI.IsRetailVersion or not WorldMapFrame then return end
		if node == WorldMapFrame.ScrollContainer then return true end
		local template = node.pinTemplate
		if template == 'MapLinkPinTemplate' or template == 'DungeonEntrancePinTemplate'
			or (button == 'LeftButton' and template == 'EncounterJournalPinTemplate') then
			return node:GetMap() == WorldMapFrame
		end
	end

	local function ReleasePointer(widget)
		if widget.pointerPress then
			widget.pointerPress = nil
			if Cursor.pointerOwner == widget then
				Cursor.pointerOwner = nil
				Cursor:SetMouseClickEnabled(widget.cursorClicks)
				Cursor:SetMouseMotionEnabled(widget.cursorMotion)
				widget.cursorClicks, widget.cursorMotion = nil, nil
				Cursor.Blocker.BlockingFrame:EnableMouse(true)
			end
		end
	end

	function Cursor:ReleaseNativePointer()
		ReleasePointer(self.pointerOwner)
	end

	local function BeginPointer(widget, node)
		if Cursor.pointerOwner then ReleasePointer(Cursor.pointerOwner) end
		if not IsUsingGamepad() or (node.IsEnabled and not node:IsEnabled()) then return end
		local x, y = Node.GetCenter(node)
		if not x or not y then return end
		local scale = UIParent:GetEffectiveScale()
		SetCursorPosition(x * scale, y * scale)
		widget.pointerPress = { encounter = node.encounterID, provider = GetBossWaypointProvider(node, widget.emubtn),
			mapID = WorldMapFrame:GetMapID(), link = node.linkedUiMapID, instance = node.journalInstanceID }
		Cursor.pointerOwner = widget
		widget.cursorClicks, widget.cursorMotion = Cursor:IsMouseClickEnabled(), Cursor:IsMouseMotionEnabled()
		Cursor:SetMouseClickEnabled(false)
		Cursor:SetMouseMotionEnabled(false)
		Cursor.Blocker.BlockingFrame:EnableMouse(false)
	end

	local function FinishPointer(widget, node)
		local press = widget.pointerPress
		local allowed = node and IsUsingGamepad() and IsNativePointerTarget(node, widget.emubtn)
			and (not node.IsEnabled or node:IsEnabled())
			and node.encounterID == press.encounter and node.linkedUiMapID == press.link
			and node.journalInstanceID == press.instance
			and (not press.mapID or WorldMapFrame:GetMapID() == press.mapID)
			and GetBossWaypointProvider(node, widget.emubtn) == press.provider
		if allowed then
			local hit = GetMouseFoci()[1]
			allowed = hit == node or (press.provider and hit and hit == press.provider.pin and node:IsMouseOver())
		end
		-- The native map-link right click only opens the linked map. Request
		-- WORLD_MAP_OPEN so Blizzard performs SetMapID and pin acquisition.
		if allowed and node.pinTemplate == 'MapLinkPinTemplate' and widget.emubtn == 'RightButton' then
			local destination = press.link
			ReleasePointer(widget)
			if destination then
				C_Map.OpenWorldMap(destination)
				PlaySound(SOUNDKIT.IG_QUEST_LOG_OPEN)
			end
			return
		end
		if not allowed then return ReleasePointer(widget) end
		local ok, err = pcall(SimulateMouseClick, widget.emubtn)
		ReleasePointer(widget)
		if not ok then error(err, 0) end
	end

	local EmuClick = function(self, down)
		local node = GetPressedTarget(self, down)
		if self.pointerPress then
			if down then ReleasePointer(self) else return FinishPointer(self, node) end
		end
		if not node then return end
		local popup = TransmogFrame and TransmogFrame.OutfitPopup
		if CPAPI.BeginOutfitConfirmation and self.emubtn == 'LeftButton' and popup and popup.BorderBox and node == popup.BorderBox.OkayButton then
			if not down then CPAPI.BeginOutfitConfirmation(node) end
			return
		end
		if IsNativePointerTarget(node, self.emubtn) then
			if down then BeginPointer(self, node) end
			return
		end
		env.ExecuteScript(node, down and 'OnMouseDown' or 'OnMouseUp', self.emubtn, true)
	end

	local EmuClickInit = function(self, node, emubtn)
		self.node   = node;
		self.emubtn = emubtn;
	end

	local EmuClickClear = function(self)
		ReleasePointer(self)
		self.pressSerial, self.pressDevice, self.pressData = nil, nil, nil
		self.node   = nil;
		self.emubtn = nil;
	end

	function Cursor:GetEmuClick(node, button)
		return button, 'UIOnMouse', EmuClick, EmuClickInit, EmuClickClear, node, button;
	end

	-- The listing form already populated its menus in SetupMenu/OnShow.
	-- Open that description directly. Calling DropdownButton:OpenMenu here
	-- would regenerate the radio callbacks and write menuDescription in Lua.
	local function finderMenu(stage, kind, value)
		if CPAPI.JournalFinderMenu then CPAPI.JournalFinderMenu(stage,kind,value) end
	end

	local function toggleListingMenu(node, kind)
		if not node:IsEnabled() or not node:IsVisible() then return end
		local manager = Menu and Menu.GetManager and Menu.GetManager()
		local current = manager and manager:GetOpenMenu()
		if current and current.GetOwnerRegion and current:GetOwnerRegion() == node then
			return current:Close()
		end
		local description = node.GetMenuDescription and node:GetMenuDescription()
		local menu
		if manager and manager.OpenMenu and node.menuAnchor and description and description:HasElements() then
			menu = manager:OpenMenu(node, description, node.menuAnchor)
		end
		if not menu then
			-- Older or uninitialized controls retain the 126 release toggle.
			node:SetMenuOpen(not node:IsMenuOpen())
			finderMenu('owner toggle',kind,node:IsMenuOpen())
			return
		end

		local session = {menu=menu, kind=kind}
		Cursor.listingSession = session
		menu:SetClosedCallback(function(closed, reason)
			if Cursor.listingSession ~= session then return end
			Cursor.listingSession = nil
			local focus = Cursor:GetCurrentNode()
			local owned = focus == node or (focus and not focus:IsForbidden() and belongsTo(focus,closed))
			finderMenu('closed',kind)
			node:OnMenuClosed(closed, reason)
			-- The menu recycles its children during close. Rebind the owner
			-- after teardown, never over a different menu or a new selection.
			if owned then RunNextFrame(function()
				local now = Cursor:GetCurrentNode()
				if Cursor.listingSession or manager:GetOpenMenu() or Cursor:InCombat() or not Cursor:IsShown()
					or not IsUsingGamepad() or node:IsForbidden() or not node:IsVisible()
					or listingDropdown(node) ~= kind or not node:IsEnabled()
					or (now and now ~= focus and now ~= node and Node.IsRelevant(now)) then
					return finderMenu('restore skipped',kind)
				end
				Cursor:SetCurrentNodeIfActive(node,true)
				finderMenu('restore',kind,Cursor:GetCurrentNode()==node and Cursor.boundNode==node)
			end) end
		end)
		node:OnMenuOpened(menu)
		finderMenu('opened',kind,manager:GetOpenMenu()==menu and menu:IsVisible())
		-- Stack normally focuses the first item after layout. A menu frame
		-- can itself be mouse-enabled, so verify focus reached an actual row.
		RunNextFrame(function()
			if Cursor.listingSession ~= session or Cursor:InCombat() or not Cursor:IsShown()
				or manager:GetOpenMenu() ~= menu or menu:IsForbidden() or not menu:IsVisible()
				or not IsUsingGamepad() then return end
			if not session.choice then
				for _, item in ipairs(Node.ScanLocal(menu)) do
					local row = item.node
					if row.GetElementDescription and row.IsEnabled and row:IsEnabled() and row:GetElementDescription() then
						Cursor:SetCurrentNodeIfActive(row,true)
						break
					end
				end
			end
			if not session.choice then finderMenu('no row focus',kind,false) end
		end)
	end

	-- Match the existing controller press/release contract even with
	-- freelook active, no mouse focus, or a pointer over a different frame.
	local MenuClick = function(self, down)
		local node = GetPressedTarget(self, down)
		if node and down == false then
			local kind = listingDropdown(node)
			if kind then return toggleListingMenu(node,kind) end
			local open=not node:IsMenuOpen()
			if CPAPI.JournalStage then CPAPI.JournalStage('dropdown','requested',open) end
			node:SetMenuOpen(open)
			if CPAPI.JournalReadback then CPAPI.JournalReadback('dropdown',node,open,'navigation') end
		end
	end

	function Cursor:GetMenuClick(node, button)
		return button, 'UIOnMenu', MenuClick, EmuClickInit, EmuClickClear, node, button;
	end

	function Cursor:IsDropdownNode(node)
		return node.SetMenuOpen and node.IsMenuOpen;
	end
end

function Cursor:ReverseScanUI(node, key, target, changed)
	if node then
		local parent = node:GetParent()
		Node.ScanLocal(parent)
		target, changed = Node.NavigateToBestCandidateV3(self.Cur, key)
		if changed then
			return target, changed;
		end
		return self:ReverseScanUI(parent, key)
	end
	return self.Cur, false;
end

function Cursor:ReverseScanStack(node, key, target, changed)
	if node then
		local parent = node:GetParent()
		Node.ScanLocal(parent)
		target, changed = Node.NavigateToBestCandidateV2(self.Cur, key)
		if changed then
			return target, changed;
		end
		return self:FlatScanStack(key)
	end
	return self.Cur, false;
end

function Cursor:FlatScanStack(key)
	self:ScanUI()
	return Node.NavigateToBestCandidateV3(self.Cur, key)
end

-- Bridge the equipment and model subtrees only when moving toward the
-- control strip. Let ordinary spatial navigation handle all other directions.
function Cursor:SyncCharacterControls(node)
    local scene=CharacterModelScene
    local strip=scene and scene.ControlFrame
    local grid=node and scene and scene:IsVisible() and belongsTo(node,CharacterFrame)
        and not self.mousePointerPriority and not InCombatLockdown() and not db.Mouse.desktopInput
    if grid and strip and not strip:IsForbidden() and not strip:IsProtected() then
        if not strip:IsShown() then
            self.characterControls=strip
            strip:Show()
        end
    elseif self.characterControls then
        local owned=self.characterControls
        self.characterControls=nil
        if not owned:IsMouseOver() and not (scene and scene:IsMouseOver()) then owned:Hide() end
    end
end

local modelButtons={'zoomInButton','zoomOutButton','rotateLeftButton','rotateRightButton','resetButton'}
local equipmentSlots={'Head','Neck','Shoulder','Back','Chest','Shirt','Tabard','Wrist','Hands','Waist','Legs','Feet','Finger0','Finger1','Trinket0','Trinket1','MainHand','SecondaryHand'}
local function characterNeighbor(node,key)
    local scene=CharacterModelScene
    local strip=scene and scene.ControlFrame
    if not node or not strip or not strip:IsVisible() or not belongsTo(node,CharacterFrame) then return end
    local inside=node:GetParent()==strip
    local slot=node.GetName and (node:GetName() or ''):match('^Character%a+Slot$')
    if not inside and not slot then return end
    local dir=Node.GetNavigationKey(key)
    local x,y=Node.GetCenter(node)
    if not x or not y then return end
    local best,dist
    local function consider(candidate)
        if candidate and candidate~=node and Node.IsRelevant(candidate) and Node.IsDrawn(candidate) and candidate:IsMouseEnabled() and (not candidate.IsEnabled or candidate:IsEnabled()) then
            local cx,cy=Node.GetCenter(candidate)
            if not cx or not cy then return end
            local dx,dy=cx-x,cy-y
            local horizontal=dir=='LEFT' or dir=='RIGHT'
            local forward=dir=='LEFT' and -dx or dir=='RIGHT' and dx or dir=='UP' and dy or -dy
            local cross=horizontal and math.abs(dy) or math.abs(dx)
            if forward>1 and (inside or cross<=forward) then
                local score=forward+cross*2
                if not dist or score<dist then best,dist=candidate,score end
            end
        end
    end
    if not inside or dir=='LEFT' or dir=='RIGHT' then
        for _,name in ipairs(modelButtons) do consider(strip[name]) end
    end
    if not inside or not best then
        for _,suffix in ipairs(equipmentSlots) do consider(_G['Character'..suffix..'Slot']) end
    end
    if not inside and best and best:GetParent()~=strip then return end
    return best
end

-- Only bridge the gap at the ends of the trainer list. Never synthesize Train.
local function trainerEdge(cursor,key)
	local trainer=CPAPI.IsCamelotVersion and ClassTrainerFrame
	if not trainer or not trainer:IsVisible() or InCombatLockdown() or cursor.mousePointerPriority then return end
	local box,train=trainer.ScrollBox,trainer.TrainButton
	local node=cursor:GetCurrentNode()
	if not box or not box.ForEachFrame or not train or not node or node:IsForbidden() then return end
	local dir=Node.GetNavigationKey(key)
	local fromButton=node==train and dir=='UP'
	if not fromButton and (dir~='DOWN' or not belongsTo(node,box)) then return end
	if not CPAPI.Scrub(train:IsVisible()) or not CPAPI.Scrub(train:IsEnabled()) then return end
	local bottom,top=CPAPI.Scrub(box:GetBottom(),box:GetTop())
	if not bottom or not top then return end
	local last,y
	box:ForEachFrame(function(row)
		if not row:IsForbidden() and CPAPI.Scrub(row:IsVisible()) then
			local _,center=CPAPI.Scrub(row:GetCenter())
			if center and center>=bottom and center<=top and (not y or center<y) then last,y=row,center end
		end
	end)
	if not last or not (fromButton or belongsTo(node,last)) then return end
	local destination=fromButton and last or train
	local target=Node.ScanLocal(destination)[1]
	if not target or target.node~=destination then return end
	local result=cursor:SetCurrent(target)
	CPAPI.JournalFocus(destination,cursor:GetCurrentNode())
	return result
end

function Cursor:Navigate(key)
	if self.NavigateEquipmentFlyout and self:NavigateEquipmentFlyout(Node.GetNavigationKey(key)) then return end
	local panel=ConsolePortAdventurePanel
	if panel and panel.NavigateBank and panel.NavigateBank(self:GetCurrentNode(),Node.GetNavigationKey(key)) then return end
	local root = self.foreverModal or BankFrame and bankFocusRoot()
	if not root and self.listingSession then root = self.listingSession.menu end
	if env.ActiveTrainerMenu then root = env.ActiveTrainerMenu() or root end
	if not root and env.InteriorFocus and belongsTo(self:GetCurrentNode(), WorldMapFrame) and not env.InteriorFocus.FloorPicker:IsMenuOpen() then root=env.InteriorFocus end
	if CPAPI and CPAPI.GetTalentPlannerPanel then root = CPAPI.GetTalentPlannerPanel() or root end
	if not root and ConsolePortSpellMenu and ConsolePortSpellMenu:IsVisible() and belongsTo(self:GetCurrentNode(),ConsolePortSpellMenu) then root=ConsolePortSpellMenu end
	if root then
		if root==env.InteriorFocus and root.NavigateInterior(self:GetCurrentNode(),Node.GetNavigationKey(key)) then return end
		Node(root)
		local current = Node.NavigateToArbitraryCandidate(self.Cur, self.Old, self:GetCenter())
		if not current or not self.Cur or current.node ~= self.Cur.node then return self:SetCurrent(current) end
		local target, changed = Node.NavigateToBestCandidateV3(current, key)
		if not changed then target = Node.NavigateToClosestCandidate(current, key) end
		return self:SetCurrent(target or current)
	end
	if CPAPI.IsCamelotVersion then local edge=trainerEdge(self,key);if edge then return edge end end
	self:SyncCharacterControls(self:GetCurrentNode())
    local modelTarget=characterNeighbor(self:GetCurrentNode(),key)
    if modelTarget then
        local record=Node.ScanLocal(modelTarget)[1]
        if record and record.node==modelTarget then return self:SetCurrent(record) end
    end
    -- Move across the tier row by horizontal order. The main purchase
	-- button can be closer diagonally than the adjacent tier tooltip.
	local record = self.Cur
	if record and record.trackIndex then
		local direction = Node.GetNavigationKey(key)
		if direction == 'LEFT' or direction == 'RIGHT' then
			local x = Node.GetCenter(record.node)
			local nearest, distance
			for _, pip in ipairs(record.trackOwner.trackPipArray) do
				if pip ~= record.node and Node.IsRelevant(pip) and Node.IsDrawn(pip, record.super) then
					local px = Node.GetCenter(pip)
					local delta = x and px and (px - x) * (direction == 'RIGHT' and 1 or -1)
					if delta and delta > 0 and (not distance or delta < distance) then nearest, distance = pip, delta end
				end
			end
			if nearest then
				local target = Node.ScanLocal(nearest)[1]
				if target and target.node == nearest then return self:SetCurrent(target) end
			end
		end
	end
	local choices = env.ActiveTalentChoices and env.ActiveTalentChoices(self:GetCurrentNode())
	if choices then
		Node(unpack(choices))
		return self:SetCurrent(Node.NavigateToBestCandidateV3(self.Cur, key))
	end
	-- Navigation algorithm (so I remember what this does):
	-- 1. With unlimited access, scan the entire UI stack, but prioritize the current frame.
	-- 2. With optimized algorithm, scan the current frame and its children, then the entire UI stack.
	-- 3. With neither, scan the entire visible panel UI stack.
	-- 4. If no target is found, navigate to the closest candidate.
	local target, changed;
	if db('UIaccessUnlimited') and not CPAPI.IsNativeNavigationActive() then
		target, changed = self:SetCurrent(self:ReverseScanUI(self:GetCurrentNode(), key))
	elseif db('UIalgoOptimize') then
		target, changed = self:SetCurrent(self:ReverseScanStack(self:GetCurrentNode(), key))
	else
		target, changed = self:SetCurrent(self:FlatScanStack(key))
	end
	if not changed then
		target, changed = self:SetCurrent(Node.NavigateToClosestCandidate(target, key))
	end
	return target, changed;
end

function Cursor:AttemptSelectNode()
	local current = self.Cur
	if current and current.trackOwner then
		local target = self:ResolveTrackFocus(current)
		if target ~= current.node then current = target and {node=target} end
	end
	local newObj = Node.NavigateToArbitraryCandidate(current, self.Old, self:GetCenter())
	local target, changed = self:SetCurrent(newObj)
	if target then
		if changed then
			self:SetFlashNextNode()
		end
		return self:SelectAndPosition(self:GetSelectParams(target, true))
	end
	self:Release()
	if self:IsShown() and not self:InCombat() then self:SetBasicControls() end
end

-- Use the same spatial candidate search as the talent UI. Fall through at the
-- tree edge so native confirmations and the overlay close control stay reachable.
local function folioDirection(cursor,tree,key)
	Node(tree)
	local candidate,changed=Node.NavigateToBestCandidateV3(cursor.Cur,key)
	if not changed or not candidate or not candidate.node or candidate.node==cursor:GetCurrentNode() then return end
	local target,moved=cursor:SetCurrent(candidate)
	if not moved or not target or target.node~=candidate.node then return end
	local b=target.node
	local view=tree.ButtonsParent
	if view and tree.AdjustPanOffset and b:GetLeft() and view:GetLeft() then
		local factor=view:GetEffectiveScale()/b:GetEffectiveScale()
		local x=math.min(0,b:GetLeft()-view:GetLeft()*factor)+math.max(0,b:GetRight()-view:GetRight()*factor)
		local y=math.max(0,view:GetBottom()*factor-b:GetBottom())+math.min(0,view:GetTop()*factor-b:GetTop())
		if x~=0 or y~=0 then tree:AdjustPanOffset(x/factor,y/factor) end
	end
	return target,true
end

function Cursor:Input(key, caller, isDown)
	if self.listingSession and key and key == db('Settings/UICursorCancel')
		and Menu.GetManager():GetOpenMenu() == self.listingSession.menu
		and belongsTo(self:GetCurrentNode(),self.listingSession.menu) then
		if isDown == false then self.listingSession.menu:Close() end
		return
	end
	local target, changed
	if isDown and key then
		if self.Cur and self.Cur.trackOwner and self:ResolveTrackFocus(self.Cur) ~= self.Cur.node then
			if not self:Refresh() then return end
		end
		if not self:AttemptDragStart() then
			local origin=self.folioTree and self.folioTree:IsVisible() and self:GetCurrentNode()
			local inTree=origin and belongsTo(origin,self.folioTree)
			if inTree then target,changed=folioDirection(self,self.folioTree,key) end
			if not target then target,changed=self:Navigate(key) end
			if inTree then
				CPAPI.JournalAdventure('folio','direction',Node.GetNavigationKey(key))
				CPAPI.JournalAdventure('folio',self:GetCurrentNode()~=origin and 'focusMoved' or 'focusStationary')
			end
			if target and target.trackOwner and not changed and self.boundNode == target.node then return end
		end
	elseif self:IsDynamicControl(key) then
		return Hooks:ProcessInterfaceCursorEvent(key, isDown, self:GetCurrentNode())
	end
	if ( target ) then
		return self:SelectAndPosition(self:GetSelectParams(target, isDown))
	end
end

---------------------------------------------------------------
-- Queries for the current node
---------------------------------------------------------------
function Cursor:SetCurrent(newObj)
	local oldObj = self:GetCurrent()
	local node = newObj and newObj.node
	if CPAPI.IsCamelotVersion and node and Stack.IsNativeNode(node) then
		return oldObj and not Stack.IsNativeNode(oldObj.node) and oldObj or nil, false
	end
	if node and not node:IsForbidden() and node.GetEntryID then
		local owner = node.trackPipArray and node or node:GetParent()
		if owner and not owner:IsForbidden() and owner.trackPipArray and owner.GetNodeID then
			if owner == node then
				newObj.trackOwner, newObj.trackNodeID = owner, owner:GetNodeID()
			else
				for index, pip in ipairs(owner.trackPipArray) do
					if pip == node then
						newObj.trackOwner, newObj.trackNodeID = owner, owner:GetNodeID()
						newObj.trackEntry, newObj.trackIndex = pip:GetEntryID(), index
						break
					end
				end
			end
		end
	end
	if oldObj and newObj and newObj.node == oldObj.node then
		self.Cur = newObj
		return newObj, false;
	end
	self.Old = oldObj;
	self.Cur = newObj;
	return newObj, true;
end

function Cursor:GetCurrent()
	return self.Cur;
end

-- Blizzard releases and reacquires all track pips during a full update.
-- A still-visible button can represent a different entry on the next frame.
function Cursor:ResolveTrackFocus(record)
	local owner = record.trackOwner
	if owner:IsForbidden() or owner:GetNodeID() ~= record.trackNodeID then return end
	if not record.trackIndex then return owner end
	local pips = owner.trackPipArray
	local pip = pips[record.trackIndex]
	if pip and not pip:IsForbidden() and pip:GetEntryID() == record.trackEntry then return pip end
	for _, candidate in ipairs(pips) do
		if not candidate:IsForbidden() and candidate:GetEntryID() == record.trackEntry then return candidate end
	end
	return owner
end

function Cursor:GetCurrentNode()
	local obj = self:GetCurrent()
	return obj and obj.node;
end

function Cursor:IsCurrentNode(node, uniqueTriggered)
	return self:IsShown() and (node and node == self:GetCurrentNode())
		and (not uniqueTriggered or not node:IsMouseOver())
end

function Cursor:GetCurrentObjectType()
	local obj = self:GetCurrent()
	return obj and obj.object;
end


function Cursor:IsCurrentNodeDrawn()
	local node = self:GetCurrentNode()
	if self.Cur and self.Cur.trackOwner and self:ResolveTrackFocus(self.Cur) ~= node then return false end
	return Node.IsRelevant(node) and Node.IsDrawn(node, self.Cur.super)
end

function Cursor:IsValidForAutoScroll(super, force)
	if not super then return end;
	if CPAPI.IsRetailVersion and super.MarkCanvasDirty and super.GetCanvasScale then return end

	local old = self:GetOld()
	local oldSuper = old and old.super;
	local validSuper = force or super == oldSuper;
	return validSuper and
		not super:GetAttribute(env.Attributes.IgnoreScroll) and
		not IsShiftKeyDown() and
		not IsControlKeyDown()
end

function Cursor:GetSelectParams(obj, triggerOnEnter, automatic)
	return obj.node, obj.object, obj.super, triggerOnEnter, automatic;
end

function Cursor:GetOld()
	return self.Old;
end

function Cursor:GetOldNode()
	local obj = self:GetOld()
	return obj and obj.node;
end

function Cursor:StoreCurrent()
	local current = self:GetCurrent()
	self.Old = current;
	self:SetCurrent(nil)
end

---------------------------------------------------------------
-- Script handling
---------------------------------------------------------------
function Cursor:ReplaceScript(scriptType, original, replacement)
	return env.ReplaceScript(scriptType, original, replacement)
end

do	local function IsDisabledButton(node)
		return node:IsObjectType('Button') and not (CPAPI.Scrub(node:IsEnabled()) or CPAPI.Scrub(node:GetMotionScriptsWhileDisabled()))
	end

	function Cursor:OnLeaveNode(node)
		if not node or node ~= self.hoveredNode then return end
		self.hoveredNode, self.hoveredData = nil, nil
		Hooks:OnNodeLeave()
		if node and not node:IsForbidden() then
			if not IsDisabledButton(node) and not IsBlizzardBagSlot(node) then env.ExecuteScript(node, 'OnLeave') end
			if self.hoveredNode ~= node and not node:IsForbidden() and CPAPI.Scrub(GameTooltip:IsOwned(node)) then GameTooltip:Hide() end
		end
	end

	function Cursor:OnEnterNode(node)
		if node and Node.IsRelevant(node) and not IsDisabledButton(node) then
			local serial = self.selectionSerial
			local data
			if type(node.GetElementData) == 'function' then data = CPAPI.Scrub(node:GetElementData()) end
			if self.hoveredNode == node then
				if data == self.hoveredData and (self.enteringNode == node or not IsBlizzardBagSlot(node)) then return end
				if data ~= self.hoveredData then
					self:OnLeaveNode(node)
					if serial ~= self.selectionSerial or not Node.IsRelevant(node) then return end
					self:ClearHighlight()
					self:SetHighlight(node)
				end
			end
			self.hoveredNode, self.hoveredData = node, data
			local entering = self.enteringNode
			self.enteringNode = node
			if IsBlizzardBagSlot(node) then
				-- Native bag hover also changes Blizzard's item/cursor state.
				-- Controller focus only needs the tooltip and its comparison.
				local slot, bag = node:GetSlotAndBagID()
				GameTooltip:SetOwner(node, 'ANCHOR_NONE')
				ContainerFrameItemButton_CalculateItemTooltipAnchors(node, GameTooltip)
				GameTooltip:SetBagItem(bag, slot)
				if TooltipUtil.ShouldDoItemComparison(GameTooltip) then GameTooltip_ShowCompareItem(GameTooltip) end
			else
				if BankFrame and Hooks:GetBankSettingsTab(node) then Hooks:WatchBankTabTooltip(node) end
				if not (self.EnterAltarChoice and self:EnterAltarChoice(node) or self.EnterFolioChoice and self:EnterFolioChoice(node)) then env.ExecuteScript(node, 'OnEnter') end
			end
			self.enteringNode = entering
			if (CPAPI.IsRetailVersion or (CPAPI.IsCamelotVersion and not CPAPI.IsNativeNavigationActive())) and serial == self.selectionSerial and self.hoveredNode == node and Node.IsRelevant(node) then
				Hooks:RefreshFocusedBagTooltip(node)
				if Hooks.RefreshSetHint then Hooks:RefreshSetHint(node) end
				if (Hooks:GetCollectionRow(node) or BankFrame and Hooks:GetBankSettingsTab(node)) and not Hooks.collectionHints then
					Hooks.collectionOwner=node
					Hooks.collectionHints=ConsolePort:ToggleHintFocus(node,true)
					if Hooks.collectionHints then Hooks.collectionHints:AddHint(db('Settings/UICursorSpecial'),OPTIONS) end
				elseif not Hooks.collectionHints and (
					(ArchaeologyFrame and ArchaeologyFrame:IsVisible() and belongsTo(node,ArchaeologyFrame)) or
					(ItemSocketingFrame and ItemSocketingFrame:IsVisible() and belongsTo(node,ItemSocketingFrame)) or
					(PetBattleFrame and PetBattleFrame:IsVisible() and belongsTo(node,PetBattleFrame))) and node:IsObjectType('Button') then
					Hooks.collectionOwner = node
					Hooks.collectionHints = ConsolePort:ToggleHintFocus(node,true)
					if Hooks.collectionHints then
						local text = node:GetText()
						Hooks.collectionHints:AddHint(db('Settings/UICursorLeftClick'),type(text)=='string' and text~='' and text or SELECT)
					end
				end
			end
		end
	end
end

---------------------------------------------------------------
-- Node management resources
---------------------------------------------------------------
function Cursor:IsClickableNode(node, object)
	local isClickableObject = (env.IsClickableType[object] and object ~= 'EditBox');
	if not isClickableObject then
		return false;
	end
	if node:GetScript('OnClick') then
		return true;
	end
	return not node:GetScript('OnMouseDown') and not node:GetScript('OnMouseUp')
end

function Cursor:GetMacroReplacement(node)
	return env.DropdownReplacementMacro[node.value];
end

---------------------------------------------------------------
-- Node selection
---------------------------------------------------------------
function Cursor:SelectAndPosition(node, object, super, newMove, automatic)
	if self.releasing or self:InCombat() or not Node.IsRelevant(node) then return end
	local serial = (self.selectionSerial or 0) + 1
	local reposition = newMove and (self.hoveredNode ~= node or self.boundNode ~= node or automatic or not self:IsShown())
	self.selectionSerial = serial
	if self.hoveredNode ~= node then self:OnLeaveNode(self.hoveredNode) end
	if self.selectionSerial ~= serial or self:GetCurrentNode() ~= node then return self.boundNode end
	if self.LeaveAltarChoicesUnless then self:LeaveAltarChoicesUnless(node) end
	if self.LeaveFolioChoicesUnless then self:LeaveFolioChoicesUnless(node) end
	if reposition and Node.IsRelevant(node) then self:SetPosition(node) end
	if self.selectionSerial ~= serial then return self.boundNode end
	return self:Select(node, object, super, newMove, automatic, serial)
end

function Cursor:Select(node, object, super, triggerOnEnter, automatic, serial)
	self:OnEnterNode(triggerOnEnter and node)
	if self.selectionSerial ~= serial or self:GetCurrentNode() ~= node then return self.boundNode end
	if not Node.IsRelevant(node) or self:InCombat() or not self:IsShown() then
		self:Release()
		if self:IsShown() and not self:InCombat() then self:SetBasicControls() end
		return
	end

	-- Scroll to node center
	if Scroll.node and Scroll.node ~= node then Scroll:StopAnimation() end
	if self:IsValidForAutoScroll(super, automatic) then
		Scroll:To(node, super, self:GetOldNode(), automatic)
	end

	if (object == 'Slider') then
		-- TODO: Override:HorizontalScroll(Cursor, node)
	end

	if self.selectionSerial ~= serial then return self.boundNode end
	if self.petShortcuts and self.petShortcuts ~= node then self:ClearPetShortcuts() end
	self:SetScrollButtonsForNode(node, super)
	if self.selectionSerial ~= serial then return self.boundNode end
	self:SetCancelButtonForNode(node)
	if self.selectionSerial ~= serial then return self.boundNode end
	self:SetClickButtonsForNode(node,
		self:GetMacroReplacement(node),
		self:IsClickableNode(node, object)
	);
	if self.selectionSerial ~= serial then return self.boundNode end
	if PetBattleFrame and (CPAPI.IsRetailVersion or (CPAPI.IsCamelotVersion and not CPAPI.IsNativeNavigationActive())) then self:SetPetShortcuts(node) end
	if self.boundNode~=node and CPAPI.CompatibilityFocus then CPAPI.CompatibilityFocus(node) end
	self.boundNode = node
	local listing = self.listingSession
	if listing and node.GetElementDescription and belongsTo(node,listing.menu) then
		local choice = node:GetElementDescription()
		if choice and choice ~= listing.choice then
			if CPAPI.JournalFinderMenu then
				CPAPI.JournalFinderMenu(listing.choice and 'navigate' or 'focus',listing.kind,choice)
			end
			listing.choice = choice
		end
	end
    self:SyncCharacterControls(node)
	if self.UpdateInterfaceTabs then self:UpdateInterfaceTabs(node) end
	if self.UpdateContextGuidance then self:UpdateContextGuidance(node) end
	return node
end

function Cursor:SetScrollButtonsForNode(node, super)
	local scrollUp, scrollDown = Scroll:GetScrollButtonsForController(node, super)
	if not scrollUp or not scrollDown then
		scrollUp, scrollDown = Node.GetScrollButtons(node)
	end
	self:ToggleScrollIndicator(scrollUp and scrollDown)
	if scrollUp and scrollDown then
		local modifier = db('UImodifierCommands')
		self.scrollers = {
			Input:SetGlobal(format('%s-%s', modifier, 'PADDUP'), self, scrollUp:GetName(), true),
			Input:SetGlobal(format('%s-%s', modifier, 'PADDDOWN'), self, scrollDown:GetName(), true)
		};
		return scrollUp, scrollDown
	end
	if self.scrollers then
		for _, widget in ipairs(self.scrollers) do
			widget:ClearOverride(self)
		end
		self.scrollers = nil;
	end
end

-- Dispatch the sale through Blizzard's bag button on hardware release. Its
-- GUID and slot must still match the press, even when bag rows are recycled.
local vendorClick, sale
local bagLimit = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS
local function UsableBagItem(node)
	if not bagLimit or not (C_Container and C_Container.GetContainerItemID and C_Item and C_Item.GetItemInfoInstant and C_Item.GetItemSpell) then return end
	if CPAPI.IsMerchantAvailable or BankFrame and BankFrame:IsShown() or TradeFrame and TradeFrame:IsShown()
		or MailFrame and MailFrame:IsShown() or AuctionHouseFrame and AuctionHouseFrame:IsShown()
		or ItemSocketingFrame and ItemSocketingFrame:IsShown() then return end
	local slot,bag=node:GetSlotAndBagID()
	if not bag or bag<0 or bag>bagLimit then return end
	local id=CPAPI.Scrub(C_Container.GetContainerItemID(bag,slot))
	local class=id and select(6,C_Item.GetItemInfoInstant(id))
	local housing=CPAPI.IsRetailVersion and Enum and Enum.ItemClass and Enum.ItemClass.Housing
	if class==0 or (class==8 or class==12 or class==15 or housing and housing==class) and CPAPI.Scrub(C_Item.GetItemSpell(id)) then return id end
end
local foreverVendor = CPAPI.IsCamelotVersion and bagLimit and C_Container and C_Container.GetContainerItemInfo
	and C_Item and C_Item.GetItemGUID and ItemLocation and ItemLocation.CreateFromBagAndSlot;
if CPAPI.IsRetailVersion or foreverVendor then
	vendorClick = CreateFrame('Button', 'ConsolePortVendorBagClick', UIParent, 'SecureActionButtonTemplate')
	vendorClick:RegisterForClicks('AnyDown','AnyUp')
	vendorClick:SetAttribute(CPAPI.ActionPressAndHold, true)
	vendorClick:SetAttribute(CPAPI.ActionUseOnKeyDown, true)
	RegisterStateDriver(vendorClick, 'visibility', '[combat] hide; show')
	local function identity(node, pressed)
		if not node or node:IsForbidden() or not IsNativeBagSlot(node) or not node:IsVisible() or not node:IsEnabled() then return end
		local slot, bag = node:GetSlotAndBagID()
		if not bag or bag < 0 or bag > bagLimit then return end
		if pressed and (pressed.bag ~= bag or pressed.slot ~= slot) then return end
		local info = C_Container.GetContainerItemInfo(bag, slot)
		if not info or info.isLocked or info.hasNoValue then return end
		local loc = pressed and pressed.location or ItemLocation:CreateFromBagAndSlot(bag,slot)
		return C_Item.GetItemGUID(loc), bag, slot, loc
	end
	vendorClick:SetScript('PreClick', function(self, _, down)
		if InCombatLockdown() then sale = nil; return end
		if self:GetAttribute('clickbutton') then
			self:SetAttribute(CPAPI.ActionTypeRelease, nil)
			self:SetAttribute('clickbutton', nil)
		end
		local node = Cursor:GetCurrentNode()
		if not Cursor:IsShown() or not MerchantFrame or not MerchantFrame:IsShown()
			or MerchantFrame.selectedTab == 2 or (foreverVendor and InRepairMode and InRepairMode()) or GetCursorInfo() then sale = nil; return end
		if down then
			local guid, bag, slot, loc = identity(node)
			sale = guid and {serial=CPAPI.ControllerDisconnectSerial, guid=guid, bag=bag, slot=slot, node=node, location=loc}
		elseif sale and sale.serial == CPAPI.ControllerDisconnectSerial and not sale.cancelled and sale.node == node
			and sale.guid == identity(node, sale) then
			self:SetAttribute('clickbutton', node)
			self:SetAttribute(CPAPI.ActionTypeRelease, 'click')
		end
	end)
	vendorClick:SetScript('PostClick', function(self, _, down)
		if down then return end
		local restore = sale and sale.cancelled
		sale = nil
		if not InCombatLockdown() then
			self:SetAttribute(CPAPI.ActionTypeRelease, nil)
			self:SetAttribute('clickbutton', nil)
			if restore then RunNextFrame(function()
				if Cursor:IsShown() and not InCombatLockdown() then Cursor:Refresh() end
			end) end
		end
	end)
	vendorClick:RegisterEvent('MERCHANT_SHOW')
	vendorClick:RegisterEvent('MERCHANT_CLOSED')
	vendorClick:SetScript('OnEvent', function()
		sale = nil
		RunNextFrame(function()
			if Cursor:IsShown() and not InCombatLockdown() then Cursor:Refresh() end
		end)
	end)
	vendorClick:HookScript('OnHide',function() sale=nil end)
	Cursor:HookScript('OnHide',function() sale=nil end)
end

-- Retail's dropdown ignores Shift+mouse-down and its bag buttons interpret
-- modified clicks as item shortcuts. Preserve the real pointer destination.
if CPAPI.IsRetailVersion then
	local relay = CreateFrame('Button', 'ConsolePortModifiedPointerClick', UIParent, 'SecureActionButtonTemplate')
	relay:SetAttribute(CPAPI.ActionUseOnKeyDown, true)
	RegisterStateDriver(relay, 'visibility', '[combat] hide; show')
	relay:RegisterForClicks('AnyDown', 'AnyUp')
	relay:EnableMouse(false)
	local pending, handled, physical, holding = {}, {}, {}, {};

	local watchedQueue = setmetatable({}, {__mode='k'})
	local leavingQueue
	local function QueueRoute(node)
		local name = node:GetName()
		if not name or _G[name] ~= node or node == leavingQueue then return end
		local route = 'queue:'..name
		if not watchedQueue[node] then
			local function Release()
				if Cursor.pointerRoute ~= route then return end
				leavingQueue = node
				db.Gamepad:UpdateMouseClickLayer()
				leavingQueue = nil
			end
			node:HookScript('OnLeave', Release)
			node:HookScript('OnHide', Release)
			watchedQueue[node] = true
		end
		return route, node
	end

	local function HasPointerScript(node, event)
		return (not node.HasScript or node:HasScript(event)) and node:GetScript(event)
	end

    local function IsTrackerRecipient(node)
        if not ObjectiveTrackerFrame then return false end
        if belongsTo(node,ObjectiveTrackerFrame) then return true end
        local menu=Menu and Menu.GetManager and Menu.GetManager():GetOpenMenu()
        if menu and menu.GetParent and belongsTo(node,menu) then
            return menu.ToDebugString and menu:ToDebugString()=='MENU_QUEST_OBJECTIVE_TRACKER'
        end
        return false
    end

	-- Walk only the frontmost click recipient's parents. The toolbar reparents
	-- Blizzard micro buttons and recycles its bag flyout buttons at runtime.
	local hudRoots = {}
	for name in ([[
		ConsolePortBarManager ConsolePortToolbar ConsolePortWatchbar ConsolePortContextLane
		MinimapCluster Minimap MicroMenu MicroMenuContainer MainMenuMicroButtonContainer
		BuffFrame DebuffFrame TemporaryEnchantFrame PlayerFrame TargetFrame FocusFrame PetFrame
		PartyFrame CompactPartyFrame CompactRaidFrameContainer CompactRaidFrameManager
		BossTargetFrameContainer ArenaEnemyFrames HUDInfoBar StatusTrackingBarManager
		MainStatusTrackingBarContainer SecondaryStatusTrackingBarContainer
		ExtraAbilityContainer ExtraActionBarFrame ZoneAbilityFrame OverrideActionBar PossessActionBar
		PetActionBar StanceBar TotemFrame VehicleSeatIndicator MainMenuBarVehicleLeaveButton
		ExtraActionButton1 PossessBarFrame PetActionBarFrame StanceBarFrame PlayerCastingBarFrame
		BuffFramePrivateAuraAnchorContainer TargetFrameToT FocusFrameToT RuneFrame
		TargetFrameSpellBar FocusFrameSpellBar PetBattleFrame DurabilityFrame
		MainActionBar MainMenuBar MultiBarBottomLeft MultiBarBottomRight MultiBarRight MultiBarLeft
		MultiBar5 MultiBar6 MultiBar7 ChatFrameMenuButton ChatFrameChannelButton ChatFrameToggleVoiceDeafenButton
		ChatFrameToggleVoiceMuteButton QuickJoinToastButton GeneralDockManager ChatAlertFrame
		AlertFrame GroupLootContainer QueueStatusButton
	]]):gmatch('%S+') do hudRoots[name] = true end

	local function IsHUDRecipient(node)
		while node and node ~= UIParent and node ~= WorldFrame do
			if node.IsForbidden and node:IsForbidden() then return false end
			if CPAPI.IsDockedContextControl and CPAPI.IsDockedContextControl(node) then return true end
			local name = node.GetName and node:GetName()
			if name and (hudRoots[name] or name:match('^ChatFrame%d+$') or name:match('^ChatFrame%d+Tab$')
				or name:match('^ChatFrame%d+ButtonFrame$') or name:match('^Boss%d+TargetFrame$')) then return true end
			node = node.GetParent and node:GetParent()
		end
	end

	local function pointerRecipient(node)
		local visible = CPAPI.Scrub(node:IsVisible())
		if visible == nil then return nil end
		if not visible then return false end
		return CPAPI.Scrub(node:IsMouseClickEnabled())
	end

    function Cursor:RefreshTrackerPointer()
        local keys=db.Gamepad.Mouse.PointerKeys
        local tracker=ObjectiveTrackerFrame
        local hovered, trackerRoute
        if keys and tracker and CPAPI.Scrub(tracker:IsVisible()) and (CPAPI.Scrub(tracker:IsMouseOver()) or (Menu and Menu.GetManager and Menu.GetManager():GetOpenMenu())) and
            not InCombatLockdown() and not self.pointerOwner and not db.Mouse.nativeQueuePointer and
            not Stack:IsCursorObstructed() and db.Gamepad:IsMousePointerActive() then
            for _,hit in ipairs(GetMouseFoci()) do
                if hit:IsForbidden() or hit==UIParent or hit==WorldFrame then break end
                local clickable=pointerRecipient(hit)
                if clickable==nil then break end
                if clickable then
                    if IsTrackerRecipient(hit) then
                        hovered=keys
                        trackerRoute=hit:IsProtected() and 'hardware' or 'tracker'
                    end
                    break
                end
            end
        end
        local hudKeys,ability
        if not hovered and db.Gamepad.Mouse.HUDKeys and not InCombatLockdown() and not self.pointerOwner
            and not db.Mouse.nativeQueuePointer and not Stack:IsCursorObstructed() and db.Gamepad:IsMousePointerActive() then
            for _,hit in ipairs(GetMouseFoci()) do
                if hit:IsForbidden() or hit==UIParent or hit==WorldFrame then break end
                local clickable=pointerRecipient(hit)
                if clickable==nil then break end
                if clickable then
                    local kind=db.Mouse:IsContextualMouseTarget(hit)
                    if kind then hudKeys=db.Gamepad.Mouse.HUDKeys end
                    if kind=='ability' then ability=hit end
                    break
                end
            end
        end
        local abilityChanged=(db.Mouse.abilityPointer~=nil)~=(ability~=nil)
        if db.Mouse.abilityPointer~=ability then db.Mouse.abilityPointer=ability;CPAPI.JournalAbilityFocus(ability) end
        local changed=abilityChanged or self.trackerNativeKeys~=hovered or self.trackerPointerRoute~=trackerRoute or self.hudMouseKeys~=hudKeys
        if changed then
            self.trackerNativeKeys=hovered
            self.trackerPointerRoute=trackerRoute
            self.hudMouseKeys=hudKeys
            db.Layers:SyncPointerClickKeys()
        end
        db.Layers:SetTrackerClickModifiers(hovered or hudKeys)
        return hovered or hudKeys,changed
    end

	local function Target(prefix)
		-- Mouse-motion-only regions (including tooltips) can precede the
		-- actual click recipient. A disabled button still occludes its siblings.
		for _, node in ipairs(GetMouseFoci()) do
			if node:IsForbidden() or node == UIParent or node == WorldFrame then return end
			local clickable=pointerRecipient(node)
			if clickable==nil then return end
			if clickable then
				local popup = TransmogFrame and TransmogFrame.OutfitPopup
				local collection = TransmogFrame and TransmogFrame.OutfitCollection
				local parent = node.GetParent and node:GetParent()
				local dialog = parent and parent.GetParent and parent:GetParent()
				if (CPAPI.IsRetailVersion and dialog and dialog.ButtonContainer and dialog.ButtonContainer==parent and dialog.IsForbidden and not dialog:IsForbidden() and CPAPI.Scrub(dialog.which)
					and dialog.ButtonContainer==parent and dialog.GetButton1 and node.GetID and node:GetName() and _G[node:GetName()]==node)
					or (dialog and dialog.which=='CONFIRM_UPGRADE_ITEM' and dialog.GetButton1 and node==dialog:GetButton1())
					or (HonorFrame and HonorFrame.type == 'specific' and node == HonorFrame.QueueButton)
					or (collection and node == collection.PurchaseOutfitButton)
					or (popup and popup.BorderBox and node == popup.BorderBox.OkayButton
						and IconSelectorPopupFrameModes and popup.mode == IconSelectorPopupFrameModes.New)
					or (dialog and dialog.which == 'CONFIRM_BUY_OUTFIT_SLOT' and dialog.GetButton1 and node == dialog:GetButton1()) then
					return 'hardware', node
				end
				if (HonorFrame and node == HonorFrame.QueueButton) or (ConquestFrame and node == ConquestFrame.JoinButton) then
					return QueueRoute(node)
				end
				if popup and popup.BorderBox and node == popup.BorderBox.OkayButton then return end
				if IsTrackerRecipient(node) then return node:IsProtected() and 'hardware' or 'tracker',node end
				local kind=db.Mouse:IsContextualMouseTarget(node)
				if kind then
					return (kind=='ability' or node:IsProtected()) and 'hardware' or 'hud-context',node
				end
				if prefix == '' and IsHUDRecipient(node) then
					if node:IsProtected() or node:IsObjectType('Slider') or HasPointerScript(node, 'OnDragStart') then
						return 'hardware', node
					end
					return 'hud', node
				end
				if IsNativeBagSlot(node) then
					if prefix == '' and UsableBagItem(node) then return 'hardware',node end
					return 'bag',node
				end
				if (prefix == '' or prefix:find('SHIFT-', 1, true)) and node.SetMenuOpen and node.IsMenuOpen then
					return 'dropdown', node
				end
				if node.GetElementDescription and Menu and Menu.GetManager and Menu.GetManager():GetOpenMenu()
					and node:GetElementDescription() then return 'menu', node end
				if node.IsObjectType and node.GetScript and not node:IsObjectType('Button') and HasPointerScript(node,'OnMouseUp')
                    and not HasPointerScript(node,'OnMouseDown') and not HasPointerScript(node,'OnDragStart') then
                    if node.IsProtected and node:IsProtected() then return 'hardware',node end
                    return 'release',node
                end
                if node.IsObjectType and node.GetScript and not node.GetItemID and not node.GetBankTabID
					and (node:IsObjectType('Slider') or HasPointerScript(node, 'OnMouseDown') or HasPointerScript(node, 'OnMouseUp')
						or HasPointerScript(node, 'OnDragStart') or HasPointerScript(node, 'OnDragStop') or HasPointerScript(node, 'OnDoubleClick')) then
					return IsGamePadCursorControlEnabled() and 'hardware' or 'continuous', node
				end
				return 'panel', node
			end
		end
	end

	function Cursor:GetModifiedPointerRoute(prefix)
		if not InCombatLockdown() and not Stack:IsCursorObstructed() and not db.Mouse.nativeQueuePointer and not self.pointerOwner
			and db.Gamepad:IsMousePointerActive() then return Target(prefix) end
	end

	local clickSides = {'LeftButton', 'RightButton'}
	local watching
	local function Watch(active)
		active = not not active
		if active == watching or InCombatLockdown() then return end
		relay:EnableGamePadButton(active)
		watching = active
	end

	function Cursor:UpdateModifiedPointerTarget(prefix)
		self.pointerWatch = prefix
		local route = self.pointerWatch and self:GetModifiedPointerRoute(prefix)
		local active = route and prefix or nil
		Watch(next(pending) or next(holding) or next(handled) or (active ~= nil and route ~= 'hardware'))
		if route == self.pointerRoute and active == self.pointerPrefix then return end
		self.pointerRoute, self.pointerPrefix = route, active
		db.Layers:SyncPointerClickKeys()
	end

	function Cursor:GetHeldPointerButton(click)
		return handled[click] and physical[click]
	end

	local function Cancel(click)
		if click then pending[click] = nil else wipe(pending) end
		Watch(next(pending) or next(holding) or next(handled) or Cursor.pointerPrefix ~= nil)
	end

	-- Bank tabs reuse item buttons and character slots address equipped items.
	-- Compare both the location and its occupant across the hardware edges.
	local function Identity(node)
		local location, bag, slot
		if IsNativeBagSlot(node) then
			slot, bag = node:GetSlotAndBagID()
		elseif node.GetBankTabID and node.GetContainerSlotID then
			bag, slot = node:GetBankTabID(), node:GetContainerSlotID()
		elseif node.GetName and (node:GetName() or ''):match('^Character[%a%d]+Slot$') then
			slot = node:GetID()
			if slot and slot > 0 then location = ItemLocation:CreateFromEquipmentSlot(slot) end
		end
		if bag and slot then location = ItemLocation:CreateFromBagAndSlot(bag, slot) end
		local guid = location and C_Item.DoesItemExist(location) and C_Item.GetItemGUID(location) or nil
		local data = node.GetElementData and node:GetElementData() or nil
		return bag, slot, guid, data
	end

	local function MayClick()
		return C_LimitedInput.LimitedInputAllowed(Enum.LimitedInputType.MouseDown)
			and C_LimitedInput.LimitedInputAllowed(Enum.LimitedInputType.MouseUp)
	end

	local function Finish(click)
		local p = pending[click]
		if not p then return end
		if not p.buttonUp or (not p.allowModifiers and IsModifierKeyDown()) then
			return
		end
		local route, node = Cursor:GetModifiedPointerRoute(p.prefix)
		if route ~= p.route or node ~= p.node or node.questID~=p.questID or (node.IsEnabled and not node:IsEnabled()) then return Cancel(click) end
		if route == 'tracker' then
			local parent = node:GetParent()
			if parent ~= p.parent or (parent and parent.questID ~= p.parentQuestID) then return Cancel(click) end
		else
		local bag, slot, guid, data = Identity(node)
		if bag ~= p.bag or slot ~= p.slot or guid ~= p.guid or data ~= p.data then CPAPI.JournalEvent('inventory','recycled target cancelled');return Cancel(click) end
		end
		local allowed = MayClick()
		if allowed then
			Cancel(click)
            SimulateMouseClick(p.click)
		else
			-- Another callback on this hardware edge may still own the input.
			-- A later unrelated gesture must never complete this click.
			if not p.expiring then
				p.expiring = true
				CPAPI.JournalEvent('mouse','deferred dispatch restricted',click,route)
				RunNextFrame(function() if pending[click] == p then Cancel(click) end end)
			end
		end
	end

	-- Binding callbacks do not identify the physical button. Infer it only
	-- when exactly one assignment matches. Reindex when bindings change.
	local keyIndex
	local bySide = {LeftButton={}, RightButton={}}
	local function BindingButton(click, prefix)
		local keys = Cursor.hudMouseKeys or db.Gamepad.Mouse.PointerKeys
		if keys ~= keyIndex then
			keyIndex = keys
			wipe(bySide.LeftButton)
			wipe(bySide.RightButton)
			for key, assigned in pairs(keys or {}) do
				local layer, button = key:match('^(.-)(PAD[A-Z0-9]+)$')
				local index = assigned == 'LeftClick' and bySide.LeftButton or bySide.RightButton
				if layer then
					if index[layer] == nil then index[layer] = button else index[layer] = false end
				end
			end
		end
		return bySide[click][prefix] or nil
	end

	local function Press(click, bindingEdge, button)
		CPAPI.JournalEvent('mouse','Press',click,bindingEdge)
		if handled[click] or holding[click] then return end
		local prefix = Cursor.pointerPrefix
		if not prefix then return end
		local route, node = Cursor:GetModifiedPointerRoute(prefix)
		if CPAPI.JournalRecording() then CPAPI.JournalEvent('mouse','resolved route',route,prefix) end
		if Cursor.pointerRoute == 'hud-context' and route ~= 'hud-context' then return end
		if not node or route == 'hardware' or route:match('^queue:') or (node.IsEnabled and not node:IsEnabled()) then return end
		if route == 'hud-context' or route == 'hud' or route == 'tracker' then
			if route == 'hud' and (Cursor.pointerRoute ~= route or IsModifierKeyDown()) then return end
			if route == 'hud-context' and Cursor.pointerRoute ~= route then return end
			if route == 'tracker' and prefix ~= '' and IsModifierKeyDown() then
				local parent = node:GetParent()
				button = button or BindingButton(click, prefix)
				handled[click], physical[click] = true, button
				pending[click] = {button=button, node=node, parent=parent, parentQuestID=parent and parent.questID,
					questID=node.questID, route=route, prefix=prefix, click=click}
				Watch(true)
				return
			end
			local allowed = MayClick()
			if EventToastManagerFrame and node==EventToastManagerFrame.HideButton and Cursor.ObserveToastPress then Cursor:ObserveToastPress(node,allowed,click) end
			CPAPI.JournalEvent('mouse',allowed and 'dispatch permitted' or 'restricted',click,route)
			if allowed then
				handled[click] = true
				physical[click] = button or BindingButton(click, prefix)
				SimulateMouseClick(click)
			end
			return
		end
		local bag, slot, guid, data = Identity(node)
		local dropdown = route == 'dropdown' and click == 'LeftButton'
		local defer = route=='release' or not dropdown and route ~= 'menu' and route ~= 'continuous' and IsModifierKeyDown() and
			(route ~= 'panel' or slot or data or node.GetItem or node.GetItemID)
		local native = route == 'panel' and not defer and not slot and not data and
			node.IsObjectType and node:IsObjectType('Button') and node.GetScript and
			node:GetScript('OnClick') and not node:GetScript('OnMouseDown') and not node:GetScript('OnMouseUp') and
			not node:HasAccessConstraints() and not node:HasAnyForbiddenAspects(Enum.ForbiddenAspect.ScriptedInput)
		if native and not bindingEdge then return end
		if not native and not dropdown and not defer and not MayClick() then return end
		-- Keep ownership for the whole physical press. A frame boundary is
		-- neither a release nor evidence of a second click.
		handled[click] = true
		button = button or BindingButton(click, prefix)
		physical[click] = button
		Cancel(click)
		if dropdown then
			local open=not node:IsMenuOpen()
			if CPAPI.JournalStage then CPAPI.JournalStage('dropdown','requested',open) end
			node:SetMenuOpen(open)
			if CPAPI.JournalReadback then CPAPI.JournalReadback('dropdown',node,open,'pointer') end
		elseif native then
			relay:SetAttribute('clickbutton', node)
			relay:SetAttribute(CPAPI.ActionTypePress, 'click')
		elseif route == 'continuous' then
			holding[click] = true
			SimulateMouseDown(click)
		elseif defer then
			pending[click] = {button=button,node=node, route=route, slot=slot, bag=bag, guid=guid, data=data, click=click, prefix=prefix,questID=node.questID,allowModifiers=node.popUpType=='COMPLETE' or node.popUpType=='OFFER'}
			Watch(true)
		else
			if route=='menu' and CPAPI.JournalReadback then CPAPI.JournalReadback('selection',node,nil,'before') end
			SimulateMouseClick(click)
			if route=='menu' and CPAPI.JournalReadback then CPAPI.JournalReadback('selection',node,nil,'after') end
		end
	end

	local function ClearDelegate()
		if not InCombatLockdown() and relay:GetAttribute('clickbutton') then
			relay:SetAttribute(CPAPI.ActionTypePress, nil)
			relay:SetAttribute('clickbutton', nil)
		end
	end
	function Cursor:PressContextMouse(side, button)
		if self.pointerRoute == 'hud-context' then
			Press(side == 'LeftClick' and 'LeftButton' or 'RightButton', false, button)
		end
	end
	local function Release(click)
		CPAPI.JournalEvent('mouse','Release',click)
		if holding[click] then
			if not C_LimitedInput.LimitedInputAllowed(Enum.LimitedInputType.MouseUp) then return end
			holding[click] = nil
			SimulateMouseUp(click)
		end
		if not (handled[click] or physical[click] or pending[click]) then return end
		handled[click], physical[click] = nil, nil
		if pending[click] then pending[click].buttonUp = true; Finish(click) end
		if Cursor.restoreHeldPointer then
			Cursor.restoreHeldPointer = nil
			db.Gamepad:UpdateMouseClickLayer()
		end
		Watch(next(pending) or next(holding) or next(handled) or Cursor.pointerPrefix ~= nil)
	end
	relay:SetScript('PostClick', ClearDelegate)
	relay:SetScript('PreClick', function(_, click, down)
		if InCombatLockdown() then return end
		ClearDelegate()
		if down == false then
			Release(click)
		else
			Press(click, true)
		end
	end)

	relay:SetPropagateKeyboardInput(true)
	relay:SetScript('OnGamePadButtonDown', function(_, button)
		if InCombatLockdown() then return end
		local prefix = Cursor.pointerPrefix
		local keys = Cursor.hudMouseKeys or db.Gamepad.Mouse.PointerKeys
		local side = prefix and keys and keys[prefix..button]
		if side then
			local click = side == 'LeftClick' and 'LeftButton' or 'RightButton'
			Press(click, false, button)
			if handled[click] then physical[click] = button end
			if pending[click] then pending[click].button = button end
		elseif next(pending) and not db.Gamepad:GetActiveModifier(button) then
			for _, click in ipairs(clickSides) do
				local p = pending[click]
				if p then
					-- One physical press may report an extra, unbound pad button.
					-- Only the assigned button owns this tracker's eventual click.
					local keep = p.route == 'tracker' and not p.buttonUp
					if keep then
						local action = CPAPI.GetBindingAction(CPAPI.CreateKeyChord(button), true)
						keep = not action or action == ''
					end
					if not keep then Cancel(click) end
				end
			end
		end
	end)
	relay:SetScript('OnGamePadButtonUp', function(_, button)
		if InCombatLockdown() then return end
		CPAPI.JournalInput(button,nil,true)
		for _, click in ipairs(clickSides) do
			local p = pending[click]
			if physical[click] == button or (p and db.Gamepad.Mouse.Chords[p.prefix..button] ==
				(click == 'LeftButton' and 'LeftClick' or 'RightClick')) then
				Release(click)
			elseif p and db.Gamepad:GetActiveModifier(button) then
				Finish(click)
			end
		end
	end)
	relay:RegisterEvent('MODIFIER_STATE_CHANGED')
	relay:RegisterEvent('PLAYER_REGEN_DISABLED')
	relay:RegisterEvent('PLAYER_REGEN_ENABLED')
	relay:SetScript('OnEvent', function(_, event, _, down)
		if event == 'MODIFIER_STATE_CHANGED' then
			if tonumber(down) == 0 then
				for _, click in ipairs(clickSides) do
					local p = pending[click]
					if p and not p.buttonUp and p.button then
						local index = C_GamePad.ButtonBindingToIndex(p.button)
						local state = index and index >= 0 and db.Gamepad:GetState()
						if state and state.buttons[index+1] == false then Release(click) end
					end
					if pending[click] then Finish(click) end
				end
			end
			return
		end
		Cursor:ResetPointerInput()
	end)
	function Cursor:ResetPointerInput()
		wipe(handled)
		for click in pairs(physical) do if not holding[click] then physical[click] = nil end end
		for click in pairs(holding) do
			if C_LimitedInput.LimitedInputAllowed(Enum.LimitedInputType.MouseUp) then
				holding[click], physical[click] = nil, nil
				SimulateMouseUp(click)
			end
		end
		Cancel()
		ClearDelegate()
		db.Gamepad:UpdateMouseClickLayer()
	end
	Cursor:HookScript('OnHide', function() Cursor:ResetPointerInput() end)
	db:RegisterCallback('OnControllerDisconnected', function() Cursor:ResetPointerInput() end)
	db:RegisterCallback('OnMouseClickChordsChanged', function() Cursor:ResetPointerInput() end)
end

if CPAPI.IsRetailVersion then
	function Cursor:SyncMousePointerPriority()
		if self.pointerOwner or self:InCombat() or self.isCombatPaused then return end
		local visible = self:IsShown() and db.Gamepad:IsMousePointerActive() or false
		if visible == (self.mousePointerPriority or false) then return end
		self.mousePointerPriority = visible
        self:SyncCharacterControls(self:GetCurrentNode())
		db.Layers:SyncPointerClickKeys()
		if visible then
			self.previousClickEnabled = self:IsMouseClickEnabled()
			self.previousMotionEnabled = self:IsMouseMotionEnabled()
			self:SetMouseClickEnabled(false)
			self:SetMouseMotionEnabled(false)
			self.Blocker.BlockingFrame:Hide()
		else
			self:SetMouseClickEnabled(self.previousClickEnabled)
			self:SetMouseMotionEnabled(self.previousMotionEnabled)
			self.previousClickEnabled, self.previousMotionEnabled = nil, nil
		end
		db.Gamepad:UpdateMouseClickLayer()
		local node = self:GetCurrentNode()
		if self:IsShown() and node and node == self.boundNode and Node.IsRelevant(node) then
			self:SetClickButtonsForNode(node, self:GetMacroReplacement(node),
				self:IsClickableNode(node, self:GetCurrentObjectType()))
		end
	end
	hooksecurefunc('SetGamePadCursorControl', function()
		if Cursor:IsShown() then Cursor:SyncMousePointerPriority()
        else db.Gamepad:UpdateMouseClickLayer() end
	end)

	db:RegisterSafeCallback('OnMouseClickChordsChanged', function(self)
		db.Layers:SyncPointerClickKeys()
		if self:IsShown() and not self.releasing then
			self:SetBasicControls()
			self:Refresh()
		end
	end, Cursor)
end

function Cursor:SetClickButtonsForNode(node, macroReplacement, isClickable)
	local e = CPAPI.EnchantActions
	if sale and sale.node ~= node then sale.cancelled = true end
	local bagButton = IsBlizzardBagSlot(node) or (foreverVendor and IsNativeBagSlot(node))
	-- The first Yes initializes OutfitPopup.mode and the icon selector. Send
	-- this binding straight to the named Blizzard dialog button as well.
	local outfitAccept
	if CPAPI.IsRetailVersion and TransmogFrame and TransmogFrame:IsShown()
		and node.GetID and node:GetID() == 1 and node.GetParent then
		local container = node:GetParent()
		local dialog = container and container:GetParent()
		if dialog and (dialog.which == 'CONFIRM_BUY_OUTFIT_SLOT' or dialog.which == 'TRANSMOG_OUTFIT_INVALID_NAME')
			and dialog.GetButton1 and dialog:GetButton1() == node then
			local name = node:GetName()
			if name and _G[name] == node then outfitAccept = name end
		end
	end
	local parent=node.GetParent and node:GetParent()
	local dialog=parent and not parent:IsForbidden() and parent.GetParent and parent:GetParent()
	local upgradePopup=dialog and not dialog:IsForbidden() and CPAPI.Scrub(dialog.which)=='CONFIRM_UPGRADE_ITEM' and dialog
		or parent and not parent:IsForbidden() and CPAPI.Scrub(parent.which)=='CONFIRM_UPGRADE_ITEM' and parent
	if upgradePopup and upgradePopup.GetButton1 and upgradePopup:GetButton1()==node then
		local name=node:GetName()
		if name and _G[name]==node then outfitAccept=name end
	end
	local nativePopupButton=(CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and dialog and not dialog:IsForbidden()
		and CPAPI.Scrub(dialog.which) and dialog.GetButton1 and dialog.ButtonContainer==parent and node.GetID and node:GetID() and node:GetName()
	if nativePopupButton and _G[nativePopupButton]~=node then nativePopupButton=nil end
	local corpsePopup=parent and not parent:IsForbidden() and CPAPI.Scrub(parent.which)=='RECOVER_CORPSE' and parent
		or dialog and not dialog:IsForbidden() and CPAPI.Scrub(dialog.which)=='RECOVER_CORPSE' and dialog
	local corpseAccept=corpsePopup and (corpsePopup.GetButton1 and corpsePopup:GetButton1() or corpsePopup.button1)==node
	if corpseAccept and self.corpseFocus~=node and CPAPI.JournalHealth then
		CPAPI.JournalHealth.ResurrectionStage('corpseAcceptSelected',node)
	end
	self.corpseFocus=corpseAccept and node or nil
	-- Forever reads the listing state again on LFG_LIST_ACTIVE_ENTRY_UPDATE,
	-- then performs a protected search. Leave the actual click with Blizzard.
	local listing = CPAPI.IsCamelotVersion and LFGListingFrame
	local listingControl, listingName
	if listing and isClickable and listing:IsShown() and parent and not parent:IsForbidden() then
		local activity = listing.ActivityView
		listingControl = node == listing.PostButton or node == listing.BackButton
			or parent == listing.CategoryView or parent == listing.SoloRoleButtons
			or parent == listing.NewPlayerFriendlyButton
			or (activity and activity.ScrollBox and (node == parent.CheckButton or node == parent.NameButton
				or node == parent.ExpandOrCollapseButton) and belongsTo(parent,activity.ScrollBox))
		if not listingControl and node.GetElementDescription and Menu and Menu.GetManager then
			local menu = Menu.GetManager():GetOpenMenu()
			-- A radio choice already has a native OnClick. Do not separately
			-- run the menu manager's mouse scripts from the input relay.
			listingControl = menu and menu.GetOwnerRegion and listingDropdown(menu:GetOwnerRegion()) and belongsTo(node,menu)
		end
		if listingControl then
			local name = node:GetName()
			if name and _G[name] == node then listingName = name end
		end
	end
	local nativeQueueButton = CPAPI.IsRetailVersion and ((HonorFrame and node == HonorFrame.QueueButton) or
		(ConquestFrame and node == ConquestFrame.JoinButton)) and node:GetName()
	local mouse = db.Gamepad and db.Gamepad.Mouse
	local function BindClick(button, modifier, click)
		local key = modifier .. button
		if self.mousePointerPriority and db.Gamepad:IsNativeMouseClickKey(button, modifier) then
			local widget = Input.Widgets[key]
			if widget and widget:HasOwner(self) then widget:ClearOverride(self) end
			return
		end
		if self.petShortcuts == node and modifier=='' and battleOverrides[button]
			and button~=db('UICursorLeftClick') and button~=db('UICursorCancel') then
			-- Rechecking focus while the button is held must not invalidate its release.
		elseif click == 'RightButton' and vendorClick and (sale or
			(bagButton and MerchantFrame and MerchantFrame:IsShown() and MerchantFrame.selectedTab ~= 2
			and not (foreverVendor and InRepairMode and InRepairMode()))) then
			Input:SetGlobal(modifier .. button, self, vendorClick:GetName(), true, click)
		elseif bagButton and click == 'RightButton' then
			local usableID = modifier == '' and UsableBagItem(node)
			if usableID then
				local slot,bag=node:GetSlotAndBagID()
				return Input:SetBagUse(key,self,bag,slot)
			end
			local name = node:GetName()
			if name and _G[name] == node then
				Input:SetGlobal(modifier .. button, self, name, true, click)
			else
				Input:SetButton(modifier .. button, self, node, true, click, true)
			end
		elseif (node.professionClickTarget or node.nativeActionTarget) and click == 'LeftButton' then
			Input:SetGlobal(modifier .. button, self, node:GetName(), true, click)
		elseif CPAPI.BeginOutfitConfirmation and click == 'LeftButton' and TransmogFrame and TransmogFrame.OutfitPopup
			and TransmogFrame.OutfitPopup.BorderBox and node == TransmogFrame.OutfitPopup.BorderBox.OkayButton then
			Input:SetCommand(modifier .. button, self, true, self:GetEmuClick(node, click))
		elseif nativePopupButton and not corpseAccept then
			if click=='LeftButton' then Input:SetGlobal(key,self,nativePopupButton,true,click) end
			return
		elseif corpseAccept and click=='LeftButton' then
			return Input:SetButton(key,self,node,true,click,true)
		elseif click == 'LeftButton' and outfitAccept then
			Input:SetGlobal(modifier .. button, self, outfitAccept, true, click)
		elseif listingControl and click == 'LeftButton' then
			if listingName then
				Input:SetGlobal(key, self, listingName, true, click)
			else
				-- Anonymous categories and recycled rows retain their secure
				-- delegate without calling the target's mouse scripts from Lua.
				Input:SetButton(key, self, node, true, click, true)
			end
		elseif nativeQueueButton then
			Input:SetGlobal(modifier .. button, self, nativeQueueButton, true, click)
		elseif click == 'LeftButton' and isClickable and CPAPI.IsRetailVersion and HonorFrame and
			((HonorFrameSpecificBattlegroundButton_OnClick and node:GetScript('OnClick') == HonorFrameSpecificBattlegroundButton_OnClick)
			or (HonorFrame.SpecificScrollBox and node.GetElementDataIndex and
				node:GetParent() == HonorFrame.SpecificScrollBox:GetScrollTarget())) then
			-- Pooled rows keep their native click path even if their script was hooked.
			local name = node:GetName()
			if name and _G[name] == node then
				Input:SetGlobal(modifier .. button, self, name, true, click)
			else
				Input:SetButton(modifier .. button, self, node, true, click, true)
			end
		elseif macroReplacement then
			local unit = UIDROPDOWNMENU_INIT_MENU.unit
			Input:SetMacro(modifier .. button, self, macroReplacement:format(unit or ''), true)
		elseif ( click == 'LeftButton' and self:IsDropdownNode(node) ) then
			Input:SetCommand(modifier .. button, self, true, self:GetMenuClick(node, click))
		elseif isClickable then
			Input:SetButton(modifier .. button, self, node, true, click)
		else
			Input:SetCommand(modifier .. button, self, true, self:GetEmuClick(node, click))
		end
	end
	local chords = mouse and (mouse.PointerKeys or mouse.Chords)
	for index = 1, 2 do
		local left = index == 1
		local click = left and 'LeftButton' or 'RightButton'
		local button = db(left and 'Settings/UICursorLeftClick' or 'Settings/UICursorRightClick')
		if button then
			for modifier in db:For('Gamepad/Index/Modifier/Active') do
				if not (chords and chords[modifier .. button]) then
					BindClick(button, modifier, click)
				end
			end
		end
	end
	if chords then
		for key, side in pairs(chords) do
			local modifier, button = key:match('^(.-)(PAD[A-Z0-9]+)$')
			BindClick(button, modifier, side == 'LeftClick' and 'LeftButton' or 'RightButton')
		end
	end
	if e then e:Bind(self,node) end
end

function Cursor:AttemptDragStart()
	local node = self:GetCurrentNode()
	local script = node and not node:GetAttribute(env.Attributes.IgnoreDrag)
		and node:GetScript('OnDragStart');
	if script then
		local widget = Input:GetActiveWidget(db('Settings/UICursorLeftClick'), self)
		local click = widget and widget:HasClickButton()
		if widget and widget.state and click then
			widget:ClearClickButton()
			widget:EmulateFrontend(click, 'NORMAL', 'OnMouseUp')
			script(node, 'LeftButton')
			return true;
		end
	end
end

do local function GetCloseButton(node)
		if node == GroupLootHistoryFrame and node.ClosePanelButton and node.ClosePanelButton:IsShown() then
			return node.ClosePanelButton;
		end
		if rawget(node, 'CloseButton') then
			return node.CloseButton;
		end
		local nodeName = node:GetName();
		if nodeName then
			return _G[nodeName..'CloseButton'];
		end
	end

	local function FindCloseButton(node)
		if not node or node:IsForbidden() then return end;
		return GetCloseButton(node) or FindCloseButton(node:GetParent())
	end

	local function ApplyPendingCancel()
		local self = Cursor
		local node, closeButton, key = self.pendingCancelNode, self.pendingCloseButton, self.pendingCancelKey
		self.cancelScheduled, self.pendingCancelNode, self.pendingCloseButton, self.pendingCancelKey = nil, nil, nil, nil
		if not node or self:GetCurrentNode() ~= node or self.boundNode ~= node or self:InCombat()
			or not self:IsShown() or not Node.IsRelevant(node) or closeButton:IsForbidden()
			or FindCloseButton(node) ~= closeButton then return end
		self.cancelKey, self.cancelTarget = key, closeButton
		Input:SetButton(key, self, closeButton, true, 'LeftButton')
		if self.UpdateContextGuidance then self:UpdateContextGuidance(node) end
	end

	function Cursor:SetCancelButtonForNode(node)
		self.pendingCancelNode, self.pendingCloseButton = nil, nil
		local cancelButton = db('Settings/UICursorCancel')
		if self.cancelTarget then
			self:SetBasicControl(self.cancelKey)
			self.cancelTarget = nil
		end
		if not cancelButton then return end;

		if (self.listingSession and belongsTo(node,self.listingSession.menu)) or Hooks:GetCancelClickHandler(node) then
			return self:SetBasicControl(cancelButton)
		end

		local closeButton = FindCloseButton(node)
		if C_Widget.IsFrameWidget(closeButton) then
			-- Let the press that closed the previous panel finish before arming its successor.
			self.pendingCancelNode, self.pendingCloseButton, self.pendingCancelKey = node, closeButton, cancelButton
			if not self.cancelScheduled then
				self.cancelScheduled = true
				RunNextFrame(ApplyPendingCancel)
			end
		end
	end
end

---------------------------------------------------------------
-- Initialize the cursor
---------------------------------------------------------------
-- Altar navigation uses the ordinary cursor scan. Only controller hover owns a popup.
if CPAPI.IsRetailVersion then
	local function attachChoices(panel,folio)
		local popup=panel and panel.SelectionChoiceFrame
		if not popup or not panel.AreSelectionsOpen then return end
		local owner,pending
		local hooked=setmetatable({},{__mode='k'})
		local function active() return panel:IsVisible() and (folio or panel.traitTreeID==1191) end
		local function note(stage,detail) CPAPI.JournalAdventure(folio and 'folio' or 'corrosion',stage,detail) end
		local function observe(final)
			if not pending then return end
			local cfg=panel:GetConfigID()
			local n=cfg==pending.cfg and C_Traits.GetNodeInfo(cfg,pending.id)
			if n and (n.activeRank~=pending.rank or (n.activeEntry and n.activeEntry.entryID)~=pending.entry) then
				note('traitChangeObserved',pending.id);pending=nil
			elseif final then note('traitChangeUnverified',pending.id);pending=nil end
		end
		local function watch(button)
			if hooked[button] or not button.HasScript or not button:HasScript('PreClick') then return end
			hooked[button]=true
			button:HookScript('PreClick',function(b)
				if not active() then return end
				local parent=b:GetParent()
				local node=b.GetNodeID and b or parent and parent.GetBaseButton and parent:GetBaseButton()
				local id=node and node.GetNodeID and node:GetNodeID()
				if not id then return end
				observe(true)
				local cfg=panel:GetConfigID()
				local n=cfg and C_Traits.GetNodeInfo(cfg,id)
				if n then pending={cfg=cfg,id=id,rank=n.activeRank,entry=n.activeEntry and n.activeEntry.entryID} end
				note('clickAttempt',id)
			end)
		end
		Cursor[folio and 'LeaveFolioChoicesUnless' or 'LeaveAltarChoicesUnless']=function(self,node)
			local previous=owner
			if not previous then return end
			if panel:AreSelectionsOpen(previous) then
				if belongsTo(node,previous) or belongsTo(node,popup) then return end
				owner=nil
				if previous:IsMouseMotionFocus() or panel:IsMouseOverSelections() then
					if not previous:GetScript('OnUpdate') then
						previous.timeSinceMouseOver=0
						previous.mouseOverTime=0
						previous.isMouseOver=previous:IsMouseMotionFocus()
						previous:SetScript('OnUpdate',previous.OnUpdate)
					end
					note('mouseOwnsPopup');return
				end
				previous:ClearSelections()
				note(panel:AreSelectionsOpen(previous) and 'dismissalUnverified' or 'dismissedOnFocusExit')
			else
				owner=nil
				note('popupOwnershipReleased')
			end
		end
		Cursor[folio and 'EnterFolioChoice' or 'EnterAltarChoice']=function(self,node)
			if not active() or not belongsTo(node,panel) or db.Mouse.desktopInput then return end
			watch(node)
			if owner and belongsTo(node,popup) and panel:AreSelectionsOpen(owner) then note('choiceFocused');return end
			-- Expanded nodes render permanent children. Only the native hover-popup
			-- template needs an alternative to its physical mouse-position timer.
			if not TalentButtonSelectMixin or node.OnUpdate~=TalentButtonSelectMixin.OnUpdate or not node.ShowSelections
				or node.SelectionFrame or not node:ShouldBeVisible() or not node.talentSelections
				or node:IsMouseMotionFocus() or panel:IsMouseOverSelections() then return end
			env.ExecuteScript(node,'OnEnter')
			if node:GetScript('OnUpdate')==node.OnUpdate then node:SetScript('OnUpdate',nil) end
			if not panel:AreSelectionsOpen(node) then node:ShowSelections() end
			if panel:AreSelectionsOpen(node) then owner=node;note('parentFocusedPopupVisible',node:GetNodeID())
			else note('popupOpenUnverified',node:GetNodeID()) end
			return true
		end
		popup:HookScript('OnHide',function() if owner then owner=nil;note('popupHidden') end end)
		panel:HookScript('OnHide',function() owner=nil;observe(true) end)
		EventRegistry:RegisterCallback('TalentFrameBase.ButtonsUpdated',function(id) if pending and id==(folio and panel:GetTalentTreeID() or 1191) then observe(false) end end)
	end
	env.OnAddonLoaded('Blizzard_GenericTraitUI',function() attachChoices(GenericTraitFrame) end)
	function Cursor:RegisterFolioChoiceTree(tree)
		if self.folioTree==tree then return end
		self.folioTree=tree
		attachChoices(tree,true)
	end
end

-- Native equipment flyouts build and recycle their buttons after opening.
do
	local flyout=EquipmentFlyoutFrame
	-- Mainline's native multi-page updater also addresses controller prompts.
	-- The two-arrow layout lacks them. Each follows its corresponding arrow.
	local nav = flyout and flyout.NavigationFrame
	if CPAPI.IsRetailVersion and nav and nav.PrevButton and nav.NextButton
	and nav.PrevButton.SetEnabled and nav.NextButton.SetEnabled then
		nav.PageTurnIndicatorLeft = nav.PageTurnIndicatorLeft or nav.PrevButton
		nav.PrevPagePrompt = nav.PrevPagePrompt or nav.PrevButton
		nav.PageTurnIndicatorRight = nav.PageTurnIndicatorRight or nav.NextButton
		nav.NextPagePrompt = nav.NextPagePrompt or nav.NextButton
	end
	if flyout and EquipmentFlyout_UpdateItems and EquipmentFlyout_ChangePage then
		local owner,initial,expected,previousLink,queued
		local observed=setmetatable({},{__mode='k'})
		local function note(stage,detail) CPAPI.JournalAdventure('equipmentFlyout',stage,detail) end
		local function observeItem(final,fromEvent)
			if not expected then return end
			local link=C_ItemUpgrade.GetItemHyperlink()
			local matched=link==expected and (fromEvent or link~=previousLink)
			if matched or final then
				note(matched and 'selectedItemObserved' or 'itemAdditionUnverified')
				expected=nil
			end
		end
		local function beforeSelect(row)
			if not owner or not ItemUpgradeFrame or flyout.button~=ItemUpgradeFrame.UpgradeItemButton then return end
			local loc=row:GetItemLocation()
			previousLink=C_ItemUpgrade.GetItemHyperlink()
			expected=loc and C_Item.GetItemLink(loc)
			note('selectionAttempt',loc and C_Item.GetItemID(loc))
		end
		local function focus()
			queued=nil
			if not flyout:IsVisible() or not Cursor:IsShown() or InCombatLockdown() or db.Mouse.desktopInput then return end
			local current=Cursor:GetCurrentNode()
			local trigger=flyout.button
			if not trigger or not (owner==trigger or current==trigger or belongsTo(current,flyout) or current and belongsTo(current,trigger)) then return end
			if not owner then initial=current;owner=trigger end
			local first,inside
			for _,row in ipairs(flyout.buttons) do
				if row:IsVisible() and row:IsEnabled() then
					first=first or row
					if current==row then inside=true end
					if not observed[row] and row.GetItemLocation then
						row:HookScript('PreClick',beforeSelect)
						observed[row]=true
					end
				end
			end
			if first and not inside then Cursor:SetCurrentNodeIfActive(first,true) end
			note(not first and 'empty' or (inside or Cursor:GetCurrentNode()==first) and 'focusObserved' or 'focusUnverified')
		end
		local function queue()
			if not queued then queued=true;RunNextFrame(focus) end
		end
		hooksecurefunc('EquipmentFlyout_UpdateItems',queue)
		if EquipmentFlyout_Show then
			hooksecurefunc('EquipmentFlyout_Show',function(trigger)
				if ItemUpgradeFrame and trigger==ItemUpgradeFrame.UpgradeItemButton and not flyout:IsShown() then note('emptyOrUnavailable') end
			end)
		end
		flyout:HookScript('OnShow',function()
			note('popupVisible')
			local current=Cursor:GetCurrentNode()
			if Cursor:IsShown() and not db.Mouse.desktopInput and (current==flyout.button or ItemUpgradeFrame and flyout.button==ItemUpgradeFrame.UpgradeItemButton and db('Gamepad/Active')) then owner,initial=flyout.button,flyout.button end
			queue()
		end)
		flyout:HookScript('OnHide',function()
			local restore,trigger=initial,owner
			initial,owner=nil,nil
			if not trigger then return end
			RunNextFrame(function()
				if flyout:IsVisible() then return end
				if expected then
					observeItem(false)
					local selection=expected
					if selection then C_Timer.After(1,function() if expected==selection then observeItem(true) end end) end
				end
				if restore and restore:IsVisible() and not InCombatLockdown() and Cursor:IsShown() then
					Cursor:SetCurrentNodeIfActive(restore,true)
					note(Cursor:GetCurrentNode()==restore and 'focusRestored' or 'restoreUnverified')
				end
			end)
		end)
		function Cursor:NavigateEquipmentFlyout(dir)
			if not owner or not flyout:IsVisible() or InCombatLockdown() then return end
			local rows=flyout.buttons
			local pos,count
			for i,row in ipairs(rows) do
				if row:IsVisible() then count=i;if row==self:GetCurrentNode() then pos=i end end
			end
			if not pos then return end
			local stride=EQUIPMENTFLYOUT_ITEMS_PER_ROW or 4
			local delta=dir=='LEFT' and -1 or dir=='RIGHT' and 1 or dir=='UP' and -stride or dir=='DOWN' and stride
			if not delta then return end
			local dest=pos+delta
			if dest<1 or dest>count then
				local nav=flyout.NavigationFrame
				local step=dest<1 and -1 or 1
				local arrow=step<0 and nav.PrevButton or nav.NextButton
				if arrow:IsVisible() and arrow:IsEnabled() then
					EquipmentFlyout_ChangePage(step)
					count=0
					for i,row in ipairs(rows) do if row:IsVisible() then count=i end end
					dest=step>0 and 1 or count
				else dest=math.max(1,math.min(dest,count)) end
			end
			if rows[dest] and rows[dest]:IsVisible() then self:SetCurrentNodeIfActive(rows[dest],true) end
			return true
		end
		if C_ItemUpgrade and C_ItemUpgrade.GetItemHyperlink and EventUtil then
			EventUtil.ContinueOnAddOnLoaded('Blizzard_ItemUpgradeUI',function()
				if ItemUpgradeFrame then ItemUpgradeFrame:HookScript('OnEvent',function(_,event)
					if event=='ITEM_UPGRADE_MASTER_SET_ITEM' then observeItem(false,true) end
				end) end
			end)
		end
	end
end

do
	local manager=EventToastManagerFrame
	local button=manager and manager.HideButton
	if button then
		button:HookScript('OnShow',function() CPAPI.JournalAdventure('eventToast','closeAvailable') end)
		button:HookScript('OnEnter',function()
			if db.Gamepad:IsMousePointerActive() then CPAPI.JournalAdventure('eventToast','pointerFocus') end
		end)
		button:HookScript('OnClick',function() CPAPI.JournalAdventure('eventToast','nativeClickObserved') end)
	end
end

-- Observe the native toast instance through its exit animation, including pooled replacements.
function Cursor:ObserveToastPress(button,allowed,click)
	local manager=EventToastManagerFrame
	local toast=manager and manager.currentDisplayingToast
	local function note(stage,detail) CPAPI.JournalAdventure('eventToast',stage,detail) end
	if not toast or not button:IsVisible() then note('closeUnavailable');return end
	note(allowed and 'dispatchAttempt' or 'restricted',click)
	if not allowed or click~='LeftButton' then return end
	local info=toast.toastInfo
	local function observe()
		local dismissed=manager.currentDisplayingToast~=toast or toast.toastInfo~=info or not toast:IsVisible()
		note(dismissed and 'dismissalObserved' or 'stillVisible')
		note(self:GetCurrentNode()==button and not button:IsVisible() and 'hiddenFocusRetained' or 'focusChecked')
	end
	C_Timer.After(2,observe)
end

CPAPI.Start(Cursor)
