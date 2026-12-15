local env, db, _, L = CPAPI.GetEnv(...);
---------------------------------------------------------------
local Panel = {};
---------------------------------------------------------------

function Panel:InitPanel(id, container, navButton)
	self.id = id;
	self.isEnabled = true;
	self.container = container;
	self.navButton = navButton;
	self:SetParent(container)
	env:RegisterCallback('OnPanelLoad', self.OnPanelLoad, self)
	if self.OnInit then
		self:OnInit(id, container, navButton)
	end
end

function Panel:GetLists()
	return self.container:GetLists();
end

function Panel:GetCanvas(reset)
	return self.container:GetCanvas():Flush():GetContainer(self, reset)
end

function Panel:OnPanelLoad(id)
	if id ~= self.id then return end;
	self:OnLoad()
	env:UnregisterCallback('OnPanelLoad', self)
	env:RegisterCallback('OnPanelShow', self.OnPanelShow, self)
	self:OnPanelShow(id)
end

function Panel:OnPanelShow(id)
	if id ~= self.id then
		return self:Hide()
	end
	self:Show()
end

function Panel:IsEnabled()
	return self.isEnabled;
end

function Panel:SetEnabled(enabled)
	self.isEnabled = not not enabled;
	self.navButton:SetEnabled(enabled)
end

function Panel:OnSearch(text, onCompleted)
	-- query string, callback expecting (panel, staging dataprovider or nil)
	onCompleted(self, nil)
end

function Panel:OnDefaults()
	-- reset to defaults
end

---------------------------------------------------------------
local Canvas = CreateFromMixins(CPIndexPoolMixin)
---------------------------------------------------------------

function Canvas:OnLoad()
	CPIndexPoolMixin.OnLoad(self)
	self:CreateFramePool('Frame')
end

function Canvas:Flush()
	for canvasPanel in self:EnumerateActive() do
		canvasPanel:Hide()
	end
	return self;
end

function Canvas:GetContainer(panel, reset)
	local canvasPanel, newObj = self:TryAcquireRegistered(panel.id)
	if newObj or reset then
		canvasPanel:ClearAllPoints()
		canvasPanel:SetPoint('CENTER', 0, 0)
		canvasPanel:SetSize(self:GetSize())
	end
	return canvasPanel, newObj;
end

---------------------------------------------------------------
local Container = {};
---------------------------------------------------------------

function Container:OnLoad()
	CPAPI.Specialize(self, env.Mixin.Background)

	self:SetBackgroundInsets(4, -4, 4, 4)
	self:AddBackgroundMaskTexture(self.BorderArt.BgMask)
	self:SetBackgroundAlpha(0.25)
end

function Container:ToggleLayout(canvasEnabled)
	if self.Left   then self.Left:SetShown(not canvasEnabled) end;
	if self.Right  then self.Right:SetShown(not canvasEnabled) end;
	if self.Canvas then self.Canvas:SetShown(canvasEnabled) end;
end

function Container:GetLists()
	self:ToggleLayout(false)
	return self:GetLeftScrollBox(), self:GetRightScrollBox();
end

function Container:GetCanvas()
	self:ToggleLayout(true)
	if not self.Canvas then
		self.Canvas = CreateFrame('Frame', nil, self)
		self.Canvas:SetPoint('TOPLEFT')
		self.Canvas:SetPoint('BOTTOMRIGHT', 10, 0)
		self.Canvas:SetClipsChildren(true)
		CPAPI.SpecializeOnce(self.Canvas, Canvas)
	end
	return self.Canvas;
end

function Container:GetLeftScrollBox()
	if not self.Left then
		self.Left = CreateFrame('Frame', nil, self, 'CPConfigScrollBox')
		self.Left:SetPoint('TOPLEFT', 0, -2)
		self.Left:SetPoint('BOTTOMRIGHT', self, 'BOTTOMLEFT', 320, 0)

		self.Left:InitDefault()
		self.Left.ScrollBar:SetAttribute('nodeignore', true)
	end
	return self.Left;
end

function Container:GetRightScrollBox()
	if not self.Right then
		self.Right = CreateFrame('Frame', nil, self, 'CPConfigScrollBox')
		self.Right:SetPoint('TOPLEFT', 340, -2)
		self.Right:SetPoint('BOTTOMRIGHT', -12, 0)

		CPScrollBoxSettingsTree.InitDefault(self.Right)
		self.Right.ScrollBar:SetAttribute('nodeignore', true)
	end
	return self.Right;
end

---------------------------------------------------------------
local Search = {};
---------------------------------------------------------------

function Search:OnLoad()
	env.Search.OnLoad(self)
	env:RegisterCallback('Settings.OnSubcatClicked', self.ClearQuery, self)
end

function Search:ClearQuery()
	self:SetText('')
end

---------------------------------------------------------------
local Config = CreateFromMixins(CPButtonCatcherMixin, CPCombatHideMixin)
---------------------------------------------------------------
env.Config = Config;

function Config:OnLoad()
	CPButtonCatcherMixin.OnLoad(self)
	CPAPI.SpecializeOnce(self.Container, Container)
	CPAPI.Specialize(self.Search, env.Search, Search)

	self:SetScript('OnGamePadButtonDown', self.OnGamePadButtonDown)
	self:SetScript('OnKeyDown', self.OnKeyDown)

	db:RegisterCallback('Gamepad/Active', self.OnActiveDeviceChanged, self)

	env:RegisterCallback('OnPanelShow', self.OnPanelShow, self)
	env:RegisterCallback('OnSearch', self.OnSearch, self)
	env:RegisterCallback('OnBindingClicked', self.OnBindingClicked, self)
	env:RegisterCallback('OnBindingConflict', self.OnBindingConflict, self)
	env:RegisterCallback('OnBindingEdited', self.OnMouseBindingChanged, self)
	for key, cvar in pairs(db.Gamepad.Mouse.Cvars) do
		db:RegisterCallback(cvar, self.OnMouseEmulationChanged, self, key)
	end
	env:RegisterCallback('OnActionSlotEdit', self.OnActionSlotEdit, self)
	env:RegisterCallback('OnBindingIconClicked', self.OnBindingIconClicked, self)

	env:TriggerEvent('OnConfigLoad', self)

	-- Nav bar buttons
	self.CloseButton:SetTooltipInfo(SETTINGS_CLOSE, L(
		'The configuration is accessible by the chat command %s or from the game menu.',
		GREEN_FONT_COLOR:WrapTextInColorCode('/consoleport')
	))
	self.Defaults:SetTooltipInfo(SETTINGS_DEFAULTS, L(
		'Apply default settings to the current category or all settings.'
	))
	self.Import:SetTooltipInfo(L'Import', L(
		'Import serialized settings from an external source.'
	))
	self.Export:SetTooltipInfo(L'Export', L(
		'Export serialized settings for sharing or backup.'
	))

	self.CloseButton:SetOnClickHandler(GenerateClosure(self.Hide, self))
	self.Defaults:SetOnClickHandler(GenerateClosure(CPAPI.Popup, 'ConsolePort_Defaults_Config', {
		text            = CONFIRM_RESET_INTERFACE_SETTINGS;
		button1         = ALL_SETTINGS;
		button3         = CURRENT_SETTINGS;
		button2         = CANCEL;
		hideOnEscape    = 1;
		showAlert       = 1;
		fullScreenCover = true;
		OnCancel        = nop;
		OnAccept = function()
			ConsolePort 'resetall';
		end;
		OnAlt = function()
			self:GetCurrentPanel():OnDefaults()
		end;
	}))
	self.Import:SetOnClickHandler(env:Signal('OnImportButtonClicked'))
	self.Export:SetOnClickHandler(env:Signal('OnExportButtonClicked'))
	

	self.tabClosures,self.tabHints={},{}
	for _,method in ipairs({'CatchButton','FreeButton','PauseCatcher','ResumeCatcher','CatchAll','ReleaseClosures','SetCurrentPanelByID','OnActiveDeviceChanged'}) do
		hooksecurefunc(self,method,self.UpdateTabHints)
	end
	self.PanelSelectDelta = {
		PADLSHOULDER = -1;
		PADRSHOULDER =  1;
	};
end

---------------------------------------------------------------
-- Components
---------------------------------------------------------------

function Config:GetCatcher()
	if not self.Catcher then
		self.Catcher = CreateFrame('Button', nil, self, env.Mixin.BindingCatcher.Template)
		self.Catcher.promptText = L.SLOT_SET_BINDING;
		CPAPI.Specialize(self.Catcher, env.Mixin.BindingCatcher)
		-- Specializing reflects the standard script handlers onto the
		-- frame, but deliberately not OnUpdate, so the template's own
		-- remains bound and the override has to be installed by hand.
		self.Catcher:SetScript('OnUpdate', self.Catcher.OnUpdate)
	end
	return self.Catcher;
end

function Config:GetIconSelector()
	if not self.IconSelector then
		self.IconSelector = CreateFrame('Frame', nil, self, env.IconSelector.Template)
		CPAPI.Specialize(self.IconSelector, env.IconSelector)
	end
	return self.IconSelector;
end

function Config:GetLoadoutSelector()
	if not self.LoadoutSelector then
		self.LoadoutSelector = CreateAndInitFromMixin(env.LoadoutSelector, self.Container)
	end
	return self.LoadoutSelector;
end

---------------------------------------------------------------
-- Callbacks
---------------------------------------------------------------

function Config:OnShow()
	CPCombatHideMixin.OnShow(self)
	self:SetDefaultClosures()
	self:OnActiveDeviceChanged()
	CPAPI.Next(self.OnShowDelayed, self)
end

function Config:OnShowDelayed()
	if not self:IsVisible() then return end
	FrameUtil.UpdateScaleForFit(self, 40, 80)
	if not self.currentPanelID then
		self:SetCurrentPanel(SETTINGS)
	end
	if db.Stack then
		db.Stack:UpdateFrameTracker()
		if db.Cursor and db.Stack:GetVisibleOwner(self) == self and
			db.Stack:GetVisibleOwner(db.Cursor:GetCurrentNode()) ~= self then
			if CPAPI.IsNativeNavigationActive() and IsGamePadFreelookEnabled() and not db.Cursor:IsShown() then
				db.Cursor:RefreshToFrame(self)
				self.acquiredCursor = db.Cursor:IsShown()
			end
			db.Cursor:SetCurrentNodeIfActive(self.Nav, true)
		end
	end
end

function Config:OnHide()
	if self.acquiredCursor then
		self.acquiredCursor = nil
		local node = db.Cursor:GetCurrentNode()
		while node and not node:IsForbidden() do
			if node == self then db.Cursor:Disable(); break end
			node = node:GetParent()
		end
	end
	CPCombatHideMixin.OnHide(self)
	self:CancelPendingSearches()
end

function Config:UpdateTabHints()
	for key,delta in pairs(self.PanelSelectDelta or {}) do
		local hint=self.tabHints[key]
		local id=self.currentPanelID
		local visible=self:IsShown() and db.Gamepad.Active and not self.catcherPaused and not self.catchAllCallback
			and self.tabClosures[key] and self.ClosureRegistry[key]==self.tabClosures[key]
			and id and id+delta>=1 and id+delta<=env:GetNumPanels()
		if visible then
			if not hint then
				hint=self:CreateFontString(nil,'OVERLAY','GameFontNormalSmall')
				self.tabHints[key]=hint
				local side=delta<0 and 'LEFT' or 'RIGHT'
				hint:SetPoint('BOTTOM'..side,self.Nav,'BOTTOM'..side,0,-4)
			end
			hint:SetText(db.Hotkeys:GetButtonSlugForChord(key) or key)
			hint:Show()
		elseif hint then hint:Hide() end
	end
end

function Config:SetDefaultClosures()
	self:ReleaseClosures()
	for button, delta in pairs(self.PanelSelectDelta) do
		self.tabClosures[button]=self:CatchButton(button, self.SetPanelByDelta, self, delta)
	end
	self:UpdateTabHints()
end

function Config:FreeButton(button, closure)
	if not CPButtonCatcherMixin.FreeButton(self, button, closure) then
		return false;
	end
	local panelSelectDelta = self.PanelSelectDelta[button];
	if panelSelectDelta then
		self.tabClosures[button]=self:CatchButton(button, self.SetPanelByDelta, self, panelSelectDelta)
		self:UpdateTabHints()
	end
	return true;
end

function Config:OnActiveDeviceChanged()
	self.hasActiveDevice = not not db.Gamepad.Active;
	if self.hasActiveDevice and not self.isClosableByEsc then
		tinsert(UISpecialFrames, self:GetName())
		self.isClosableByEsc = true;
	end
end

function Config:OnBindingClicked(bindingID, isClearEvent, readonly, element)
	if readonly then
		return;
	end

	if isClearEvent then
		return env:ClearBindingsForID(bindingID, true)
	end

	local catcher = self:GetCatcher()
	catcher:TryCatchBinding({
		text = catcher:GetPromptText();
		OnShow = function()
			self:PauseCatcher()
			ConsolePort:SetCursorNodeIfActive(element)
			CPAPI.Next(function(tooltip)
				-- Workaround for the tooltip overlapping the binding catcher,
				-- and presenting button prompts that are disabled while
				-- the binding catcher is active.
				tooltip:Hide()
				GameTooltip_HideShoppingTooltips(tooltip)
			end, GameTooltip)
		end;
		OnHide = function()
			self:ResumeCatcher()
			ConsolePort:SetCursorNodeIfActive(element)
		end;
	}, BLUE_FONT_COLOR:WrapTextInColorCode(env:GetBindingName(bindingID)), nil, {
		bindingID = bindingID;
	})
end

function Config:OnBindingConflict(keyChord, bindingID, curAction, keyboardCommit)
	CPAPI.Popup('ConsolePort_Binding_Conflict', {
		text = L(
			'%s is already bound to\n%s\n\nDo you want to change it to\n%s?',
			keyboardCommit and keyChord or db.Hotkeys:GetButtonSlugForChord(keyChord, false, true),
			GREEN_FONT_COLOR:WrapTextInColorCode(env:GetBindingName(curAction)),
			BLUE_FONT_COLOR:WrapTextInColorCode(env:GetBindingName(bindingID))
		);
		button1  = YES;
		button2  = NO;
		OnAccept = function()
			if keyboardCommit then return keyboardCommit() end
			env:RunSafeKey(keyChord, env.EditBinding, env, keyChord, bindingID)
		end;
	})
end

local MOUSE_CLICK_NAMES = {
	LeftClick  = L'left click';
	RightClick = L'right click';
};
local MOUSE_SETTING_NAMES = {
	LeftClick  = KEY_BUTTON1;
	RightClick = KEY_BUTTON2;
};

local function GetMouseKeyForBinding(bindingID)
	for key, binding in pairs(db.Gamepad.Mouse.Binding) do
		if ( binding == bindingID ) then
			return key;
		end
	end
end

local function ShowMousePrompt(text)
	CPAPI.Log('%s', text)
end

function Config:OnMouseBindingChanged(keyChord, bindingID)
	local key = bindingID and GetMouseKeyForBinding(bindingID)
	if not key then return end;
	local slug  = db.Hotkeys:GetButtonSlugForChord(keyChord, false, true)
	local name  = BLUE_FONT_COLOR:WrapTextInColorCode(env:GetBindingName(bindingID))
	local click = MOUSE_CLICK_NAMES[key];
	if not tContains(db.Gamepad:GetBindingKey(bindingID, true), keyChord) then return end
	local active = db:GetCVar(db.Gamepad.Mouse.Cvars[key])
	if ( keyChord:match('^PAD') and not keyChord:find('-', 1, true) ) then
		if active ~= keyChord then return end
		return ShowMousePrompt(L(L.PROMPT_MOUSE_BINDING_PLAIN, slug, name, click))
	end
	if active and active:lower() ~= 'none' then return end
	ShowMousePrompt(L(L.PROMPT_MOUSE_BINDING_CHORD, slug, name, click,
		KEY_BINDINGS_MAC, SETTINGS, MOUSE_SETTING_NAMES[key]))
end

function Config:OnMouseEmulationChanged(key, value)
	if db.Gamepad:IsMirroringMouse() or not value or value == 'none' then return end;
	if db:GetCVar(db.Gamepad.Mouse.Cvars[key]) ~= value
		or not tContains(db.Gamepad:GetBindingKey(db.Gamepad.Mouse.Binding[key], true), value) then return end
	local slug = db.Hotkeys:GetButtonSlugForChord(value, false, true)
	local name = BLUE_FONT_COLOR:WrapTextInColorCode(env:GetBindingName(db.Gamepad.Mouse.Binding[key]))
	ShowMousePrompt(L(L.PROMPT_MOUSE_EMULATION, slug, MOUSE_CLICK_NAMES[key], name))
end

function Config:OnBindingIconClicked(bindingID, isClearEvent, element, callback)
	if isClearEvent then
		db.Bindings:SetIcon(bindingID, nil)
		return callback(element, db.Bindings:GetIcon(bindingID))
	end

	self:ShowIconSelector({
		name  = env:GetBindingName(bindingID);
		icon  = db.Bindings:GetIcon(bindingID);
		call  = callback;
		owner = element;
	});
end

function Config:ShowIconSelector(info)
	return self:GetIconSelector():SetDataAndShow(info)
end

function Config:OnActionSlotEdit(actionID, bindingID, element)
	if not actionID then return end;
	local left = self.Container:GetLeftScrollBox()
	return self:GetLoadoutSelector()
		:SetExternalLip(nil)
		:SetAlternateTitle(nil)
		:SetDataProvider(left:GetDataProvider())
		:SetScrollView(left:GetScrollView())
		:SetCloseCallback(env:Signal('OnFlushLeft'))
		:SetToggleByID(true)
		:EditAction(actionID, bindingID, element)
end

---------------------------------------------------------------
-- Search
---------------------------------------------------------------

function Config:SetSearchOwner(searchOwner)
	self.searchOwner = searchOwner;
end

function Config:ClearSearchOwner(searchOwner)
	if self.searchOwner == searchOwner then
		self.searchOwner = nil;
	end
end

function Config:OnSearch(text)
	if self.searchOwner then
		if self.searchOwner.OnSearch then
			return self.searchOwner:OnSearch(text)
		end
		return; -- search owner handled the search
	end
	if text then
		local _, right = self.Container:GetLists()
		local results = right:GetDataProvider()
		self:CancelPendingSearches()
		results:Flush()
		self._searchTimer = C_Timer.NewTimer(0, function()
			self._searchTimer = nil;
			self:DispatchSearch(text, results)
		end)
		return;
	end
	self:CancelPendingSearches()
	local currentPanel = self:GetCurrentPanel()
	if currentPanel then
		ExecuteFrameScript(currentPanel, 'OnShow')
	end
end

function Config:DispatchSearch(text, results)
	local pending, stagings = {}, {};
	self._pendingSearch = pending;
	for _, panel in env:EnumeratePanels() do
		pending[panel] = true;
	end
	local function onCompleted(panel, staging)
		if self._pendingSearch ~= pending then return end;
		pending[panel] = nil;
		stagings[panel] = staging;
		if not next(pending) then
			self._pendingSearch = nil;
			self:FinalizeSearch(results, stagings)
		end
	end
	for _, panel in env:EnumeratePanels() do
		panel:OnSearch(text, onCompleted)
	end
end

function Config:FinalizeSearch(results, stagings)
	for _, panel in env:EnumeratePanels() do
		local staging = stagings[panel];
		if staging then
			env.SettingsRenderer.Splice(staging, results)
		end
	end
	if results:IsEmpty() then
		results:Insert(env.Elements.Title:New(SEARCH))
		results:Insert(env.Elements.Results:New(SETTINGS_SEARCH_NOTHING_FOUND:gsub('%. ', '.\n')))
	end
	local _, right = self.Container:GetLists()
	right:GetScrollView():ReinitializeFrames()
end

function Config:CancelPendingSearches()
	self._pendingSearch = nil;
	if self._searchTimer then
		self._searchTimer = self._searchTimer:Cancel();
	end
	for _, panel in env:EnumeratePanels() do
		if panel.CancelPendingSearch then
			panel:CancelPendingSearch()
		end
	end
end

---------------------------------------------------------------
-- Panels
---------------------------------------------------------------

function Config:OnPanelShow(id)
	if not self:GetAttribute(id) then
		self:SetAttribute(id, true)
		env:TriggerEvent('OnPanelLoad', id)
	end
	self.currentPanelID = id;
end

function Config:GetCurrentPanel()
	return env:GetPanelByID(self.currentPanelID)
end

function Config:SetCurrentPanelByID(id)
	local panel = env:GetPanelByID(id)
	assert(panel, 'Panel does not exist: ' .. tostring(id))
	if not panel:IsEnabled() then
		if CPAPI.JournalStage then CPAPI.JournalStage('settingsPanel','restricted','panel disabled') end
		return
	end
	if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('settingsPanel','requested',id,self.currentPanelID,'enabled panel') end
	env:TriggerEvent('OnPanelShow', id)
	if CPAPI.JournalReadback then CPAPI.JournalReadback('settingsPanel',panel,id,self.currentPanelID) end
end

function Config:SetCurrentPanel(name)
	for id, panel in env:EnumeratePanels() do
		if panel.name == name then
			return self:SetCurrentPanelByID(id)
		end
	end
end

function Config:SetPanelByDelta(delta)
	if not self.currentPanelID then return end;
	local newPanelID = Clamp(self.currentPanelID + delta, 1, env:GetNumPanels())
	if newPanelID ~= self.currentPanelID then
		self:SetCurrentPanelByID(newPanelID)
		ConsolePort:SetCursorNodeIfActive(self:GetCurrentPanel().navButton)
	end
end

do  local panelIDGen, panels = CreateCounter(), {};
	local function NavButtonOnClick(self, navBar, id)
		env:TriggerEvent('OnPanelShow', id)
	end

	local function NavButtonOnPanelShow(self, id)
		self:SetLockHighlight(id == self:GetID())
	end

	local function PanelInitializer(panel, panelID, info, config)
		local navButton;
		if info.nav ~= false then
			navButton = config.Nav:AddButton(info.name, NavButtonOnClick, panelID)
			navButton:SetID(panelID)
			navButton.layoutIndex = panelID;
			config.Nav:SetButtonVisuals()
			env:RegisterCallback('OnPanelShow', NavButtonOnPanelShow, navButton)
		end
		env:UnregisterCallback('OnConfigLoad', panel)
		panel:InitPanel(panelID, config.Container, navButton)
	end

	function env:CreatePanel(info)
		local panelID = panelIDGen()
		local panel = Mixin(CreateFrame('Frame'), Panel, info)
		panel:Hide()
		panels[panelID] = panel;
		if self.Frame then
			PanelInitializer(panel, panelID, info, self.Frame)
		else
			env:RegisterCallback('OnConfigLoad', PanelInitializer, panel, panelID, info)
		end
		return panel, Panel;
	end

	function env:EnumeratePanels()
		return ipairs(panels)
	end

	function env:GetPanelByID(id)
		return panels[id];
	end

	function env:GetContextPanel()
		return panels[#panels];
	end

	function env:GetNumPanels()
		return #panels;
	end
end
