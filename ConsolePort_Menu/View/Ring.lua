local env, db = CPAPI.GetEnv(...)
local GameMenuButtonMixin = CreateFromMixins(CPActionButton);
local Selector = Mixin(CPAPI.EventHandler(ConsolePortMenuRing), CPAPI.SecureEnvironmentMixin);

---------------------------------------------------------------
-- Consts
---------------------------------------------------------------
local GAMEMENUBINDING  = 'TOGGLEGAMEMENU';
local BTN_NAME_PREFIX  = 'CPM%s';

---------------------------------------------------------------
-- Â¯\_(ãƒ„)_/Â¯
---------------------------------------------------------------
local EVIL_BUTTON_NAME = GenerateClosure(function(s, i) return s:format(string.char(96+i)) end, BTN_NAME_PREFIX)
local EVIL_MACRO_TEXT  = (function()
	local macroString = {};
	for i=1, #env.Buttons do
		macroString[i] = ('/click %s'):format(EVIL_BUTTON_NAME(i));
	end
	return table.concat(macroString, '\n')
end)()

---------------------------------------------------------------
-- Input configurations
---------------------------------------------------------------
Selector.Configuration = {
	Left = {
		Secondary = 'Right';
		Buttons = {
			Accept = 'PAD1';
			Plural = 'PAD3';
			Return = 'PADLSHOULDER';
			Switch = 'PADRSHOULDER';
		};
	};
	Right = {
		Secondary = 'Left';
		Buttons = {
			Accept = 'PADDDOWN';
			Plural = 'PADDRIGHT';
			Return = 'PADLSHOULDER';
			Switch = 'PADRSHOULDER';
		};
	};
};

---------------------------------------------------------------
-- Secure environment
---------------------------------------------------------------
Selector:SetAttribute('numbuttons', 0)
Selector:SetAttribute(CPAPI.ActionTypePress, 'macro')
Selector:SetAttribute(CPAPI.ActionPressAndHold, true)
Selector:SetAttribute('macrotext', EVIL_MACRO_TEXT)
Selector:SetFrameRef('trigger', Selector.Trigger)
Selector:Run([[
	selector = self;
	trigger  = self:GetFrameRef('trigger');
	isMenuOpen = trigger:IsVisible();
	BUTTONS  = {};
	TRIGGERS = {};
	COMMANDS = {};
]])

Selector.PrivateEnv = {
	InjectStickyIndex = CPAPI.RadialStickySelection;
	GetStickyIndex = [[ return menuSticky ]];
	SaveStickyIndex = [[
		local index = ...
		menuSticky = index
		self:CallMethod('RememberMenuIndex', index)
	]];
	-- Trigger
	OnGameMenuShow = [[
		isMenuOpen = true;
		if not selector:GetAttribute('enabled') then return end;
		selector::ClearAndHide(true)
		selector::ClaimControls()
	]];
	OnGameMenuHide = [[
		isMenuOpen = nil;
		if not selector:GetAttribute('enabled') then return end;
		if not selector::IsButtonHeld(SWITCH) then
			selector::ClearAndHide(true)
		else
			selector::OnTrigger()
		end
	]];
	OnTrigger = [[
		if not selector:GetAttribute('enabled') then return end;
		if selector:IsVisible() or isMenuOpen then
			return selector::ClearAndHide(true)
		end
		selector::EnableRing()
		selector::ClaimControls()
	]];
	ClaimControls = [[
		if not selector:GetAttribute('enabled') or not (isMenuOpen or selector:IsVisible()) then return end
		local name = selector:GetName();
		for binding, action in pairs(TRIGGERS) do
			layers::Claim(name, 'MODAL', binding, 'binding', action)
		end

		if isMenuOpen then return end
		local mods = { selector::GetActiveModifiers() };

		for binding, command in pairs(COMMANDS) do
			layers::Claim(name, 'MODAL', binding, 'click', name, command)
			for _, mod in ipairs(mods) do
				layers::Claim(name, 'MODAL', mod..binding, 'click', name, command)
			end
		end
	]];
	-- Selector
	EnableRing = ([[
		self:Show()
		self:CallMethod('UpdatePieSlices', true, self:GetAttribute('numbuttons'))
		self:CallMethod('UpdateButtons')
		self:CallMethod('ShowOpeningSelection', menuSticky, %q)
	]]):format(CLOSE);
	ClearAndHide = [[
		local clearInstantly = ...;
		if clearInstantly then
			self:CallMethod('ClearInstantly')
		end

		self:Hide()
		local name = self:GetName();
		layers::ReleaseAll(name)
		self:CallMethod('RemoveHint', ACCEPT)
	]];
	PreClick = ([[
		local type = %q;

		-- Since we're clicking all buttons, clear the type to prevent actions
		for _, item in ipairs(BUTTONS) do
			item:SetAttribute(type, nil)
		end

		if not self:IsVisible() or not self:GetAttribute('enabled') then return end
		self::UpdateSize()
		local index = self::GetIndex(PRIMARY_STICK) or self::GetIndex(SECONDARY_STICK);
		local aimed = index
		if button == 'LeftButton' then index = self::InjectStickyIndex(index)
		elseif index then self::SaveStickyIndex(index) end
		local item = index and BUTTONS[index];
		if item then
			self:CallMethod('ObserveMenuDispatch',index,not aimed)
			item:SetAttribute(type, item:GetAttribute('command'))
			if ( button == PLURAL ) then
				return;
			end
			self::ClearAndHide(false)
		else
			self::ClearAndHide(true)
		end
	]]):format(CPAPI.ActionTypeRelease);
	-- Buttons
	ButtonPostClick = ([[
		self:CallMethod('OnClear')
		self:SetAttribute(%q, self:GetAttribute('command'))
	]]):format(CPAPI.ActionTypeRelease);
};

function Selector:CancelForDisconnect()
	self:Run([[
		self::ClearAndHide(true)
	]])
end

Selector:CreateEnvironment(Selector.PrivateEnv)
Selector:Hook(Selector.Trigger, 'OnShow',  Selector.PrivateEnv.OnGameMenuShow)
Selector:Hook(Selector.Trigger, 'OnHide',  Selector.PrivateEnv.OnGameMenuHide)
Selector:Hook(Selector.Trigger, 'OnClick', Selector.PrivateEnv.OnTrigger)
Selector:Wrap('PreClick', Selector.PrivateEnv.PreClick)

---------------------------------------------------------------
-- Handler
---------------------------------------------------------------
function Selector:OnDataLoaded(...)
	local counter = CreateCounter();
	self:CreateObjectPool(function()
		return CreateFrame(
			'CheckButton',
			EVIL_BUTTON_NAME(counter()),
			self, 'ActionButtonTemplate, SecureActionButtonTemplate')
		end,
		function(_, self)
			self:Hide()
			self:ClearAllPoints()
			if self.OnClear then
				self:OnClear()
			end
		end, GameMenuButtonMixin)

	local sticks    = db.Radial:GetStickStruct(db('radialPrimaryStick'))
	local primary   = sticks[1];
	local secondary = (self.Configuration[primary] or self.Configuration.Left).Secondary;

	db.Radial:Register(self, 'GameMenu', {
		sticks = { primary, secondary };
		sizer  = ([[
			local size = %d;
		]]):format(#env.Buttons);
	});

	self:SetFixedSize(450)

	self:UpdateColorSettings()
	self:OnAxisInversionChanged()
	self:OnControlsChanged()
	self:OnSizingChanged()
	self:OnEnabledChanged()
	self.ActiveSlice:SetAlpha(0)

	local numButtons = #env.Buttons;
	for i, data in ipairs(env.Buttons) do
		self:AddButton(i, data, numButtons)
	end
	for i,data in ipairs(env.Buttons) do
		if data.menuKey and type(ConsolePortMenuSelection)=='string' and data.menuKey==ConsolePortMenuSelection:match('^[^/]+') then
			self.menuIndex=i
			self:Run('menuSticky = %d',i)
			break
		end
	end
	return CPAPI.BurnAfterReading;
end

function Selector:OnAxisInversionChanged()
	self.axisInversion = db('radialCosineDelta')
end

function Selector:OnEnabledChanged()
	local enabled = env:IsGameMenuEnabled();
	self:SetAttribute('enabled', enabled)
	if enabled then
		self:Run([[ self::ClaimControls() ]])
	else
		self:Run([[ self::ClearAndHide(true) ]])
	end
end

function Selector:OnSizingChanged()
	self:SetScale(db('gameMenuScale'))
	self:SetSliceTextSize(db('gameMenuFontSize'))
end

function Selector:OnControlsChanged()
	self:Run([[
		wipe(TRIGGERS)
		wipe(COMMANDS)
		local name = self:GetName();
		layers::ReleaseAll(name)
	]])

	local sticks    = db.Radial:GetStickStruct(db('radialPrimaryStick'))
	local primary   = sticks[1];
	local config    = self.Configuration[primary] or self.Configuration.Left;
	local secondary = config.Secondary;

	local buttons = db('gameMenuCustomSet') and {
		Accept = db('gameMenuAccept');
		Plural = db('gameMenuPlural');
		Return = db('gameMenuReturn');
		Switch = db('gameMenuSwitch');
	} or Mixin(CopyTable(config.Buttons), {
		Return = db.UIHandle:GetUIControlBinding('M1') or 'PADRSHOULDER';
		Switch = db.UIHandle:GetUIControlBinding('T1') or 'PADLSHOULDER';
	});

	local refreshHints = self.showHints and db.UIHandle:IsHintFocus(self)
	if refreshHints and self.buttons then
		for _, key in pairs(self.buttons) do self:RemoveHint(key) end
	end
	self.buttons = buttons;
	self.crossAlias=not db('gameMenuCustomSet') and buttons.Accept~='PAD1' and buttons.Plural~='PAD1' and buttons.Switch~='PAD1' and buttons.Return~='PAD1'

	self:SetSticks({ primary, secondary })

	self:Run([[
		SWITCH, ACCEPT, PLURAL, PRIMARY_STICK, SECONDARY_STICK = %q, %q, %q, %q, %q;
		COMMANDS[ACCEPT] = 'LeftButton';
		COMMANDS[PLURAL] = PLURAL;
	]], buttons.Switch, buttons.Accept, buttons.Plural, primary, secondary)

	if self.crossAlias then self:Run([[ COMMANDS.PAD1 = 'LeftButton' ]]) end
	for modifier in db:For('Gamepad/Index/Modifier/Active') do
		self:Run([[
			local binding, modifier = %q, %q;
			TRIGGERS[modifier..'%s'] = binding;
			TRIGGERS[modifier..'%s'] = binding;
		]], GAMEMENUBINDING, modifier, buttons.Return, buttons.Switch)
	end
	self:Run([[ self::ClaimControls() ]])
	local selected = self:GetFocusWidget()
	self:UpdateInventoryBinding(selected, true)
	if refreshHints then
		self:ShowHints(true, GameMenuFrame:IsVisible())
		if self:IsVisible() then
			self:AddHint(buttons.Accept, selected and selected:GetHint() or CLOSE)
			if selected then self:AddHint(buttons.Plural, USE) end
		end
	end
end

---------------------------------------------------------------
-- Frontend
---------------------------------------------------------------
Selector:SetFrameStrata(GameMenuFrame:GetFrameStrata())
Selector:SetFrameLevel(GameMenuFrame:GetFrameLevel())

Selector:HookScript('OnShow', GenerateClosure(ConsolePort.SetCursorObstructor, ConsolePort, Selector, true))
Selector:HookScript('OnHide', GenerateClosure(ConsolePort.SetCursorObstructor, ConsolePort, Selector, false))

local inventoryBinding
if CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion then
	inventoryBinding = CreateFrame('Frame', nil, Selector, 'SecureHandlerStateTemplate')
	SecureHandlerWrapScript(inventoryBinding, 'OnHide', inventoryBinding, 'self:ClearBindings()')
	inventoryBinding:HookScript('OnHide', function(frame) frame.bound, frame.proxyClick = nil, nil end)
	inventoryBinding:HookScript('OnShow', function()
		Selector:UpdateInventoryBinding(Selector:GetFocusWidget())
	end)
	RegisterStateDriver(inventoryBinding, 'visibility', '[combat] hide; show')
	ConsolePortMenuInventoryButton:HookScript('PreClick', function() inventoryBinding.proxyClick = true; CPAPI.MenuInventoryProxyActive = true end)
	ConsolePortMenuInventoryButton:HookScript('PostClick', function() inventoryBinding.proxyClick = false; CPAPI.MenuInventoryProxyActive = nil end)
	hooksecurefunc('ToggleAllBags', function()
		CPAPI.LastMenuBagToggle = { at = GetTime(), proxy = not not inventoryBinding.proxyClick }

		-- Observed call path only. A toggle may close the bags.
		CPAPI.JournalAdventure('bagToggle',inventoryBinding.proxyClick and 'menuProxy' or
			inventoryBinding.bound and Selector:IsShown() and 'menuBindingActive' or 'otherToggle')
		if inventoryBinding.bound and Selector:IsShown() and not InCombatLockdown()
			and not inventoryBinding.proxyClick then
			local chosen=Selector:GetFocusWidget()
			if chosen and chosen.nativeInventory then
				Selector:Run('self::SaveStickyIndex(%d)',chosen:GetID())
				CPAPI.JournalAdventure('menuRing','nativeBagToggleObserved',chosen.menuKey)
				if CPAPI.JournalCheckpoint and IsBagOpen then
					CPAPI.JournalCheckpoint('menuBags','observed','bag state after toggle',IsBagOpen(0) and 'open' or 'closed')
				end
			end
			Selector:Run([[ self::ClearAndHide(false) ]])
		end
	end)
end

function Selector:UpdateInventoryBinding(selected, force)
	if not inventoryBinding or InCombatLockdown() or not inventoryBinding:IsVisible() then return end
	local bind = selected and selected.nativeInventory and Selector.buttons.Accept or nil
	if inventoryBinding.bound == bind and (not force or not bind) then return end
	ClearOverrideBindings(inventoryBinding)
	inventoryBinding.bound = bind
	if bind then
		SetOverrideBinding(inventoryBinding, true, bind, 'OPENALLBAGS')
		if self.crossAlias then SetOverrideBinding(inventoryBinding,true,'PAD1','OPENALLBAGS') end
		for modifier in db:For('Gamepad/Index/Modifier/Active') do
			if modifier ~= '' then
				SetOverrideBinding(inventoryBinding,true,modifier..bind,'OPENALLBAGS')
				if self.crossAlias then SetOverrideBinding(inventoryBinding,true,modifier..'PAD1','OPENALLBAGS') end
			end
		end
	end
end

function Selector:RememberMenuIndex(index)
	local data=env.Buttons[index]
	if not data or not data.menuKey then return end
	self.menuIndex=index
	local button=self:GetObjectByIndex(index)
	local variant=button and button.states and (button.displayedState and button.displayedState.menuKey or 'unknown')
	ConsolePortMenuSelection=data.menuKey..(variant and '/'..variant or '')
end

function Selector:ShowOpeningSelection(index,close)
	local selected=self:SetFocusByIndex(index,index)
	self:UpdateInventoryBinding(selected)
	self:AddHint(self.buttons.Accept,selected and selected:GetHint() or close)
	if selected then CPAPI.JournalAdventure('menuRing',self:GetFocusWidget()==selected and 'focusRestored' or 'focusUnverified',selected.menuKey) end
end

local panels={character='CharacterFrame',spectalents='PlayerSpellsFrame',spellbook='PlayerSpellsFrame',collections='CollectionsJournal',achievements='AchievementFrame',finder='PVEFrame',calendar='CalendarFrame',worldmap='WorldMapFrame'}
function Selector:ObserveMenuDispatch(index,remembered)
	local key=env.Buttons[index].menuKey
	local widget=self:GetObjectByIndex(index)
	if widget and widget.states then
		widget.recalledScenario=remembered and (ConsolePortMenuSelection or ''):match('/(.+)$') or nil
	end
	CPAPI.JournalAdventure('menuRing',remembered and 'rememberedDispatch' or 'aimedDispatch',key)
	local panel=panels[key]
	if key=='finder' and CPAPI.IsCamelotVersion and LFDMicroButton and LFDMicroButton.IsVanillaStyleGroupFinder
		and LFDMicroButton:IsVanillaStyleGroupFinder() then panel='LFGParentFrame' end
	if not panel then return end
	local before=_G[panel] and _G[panel]:IsShown() or false
	local tabs=panel=='PlayerSpellsFrame' and PlayerSpellsUtil and PlayerSpellsUtil.FrameTabs
	local tab=tabs and (key=='spellbook' and tabs.SpellBook or tabs.ClassTalents)
	local function selected()
		return tab and PlayerSpellsFrame and PlayerSpellsFrame.IsFrameTabActive and PlayerSpellsFrame:IsFrameTabActive(tab)
	end
	local wasActive=before and selected()
	RunNextFrame(function()
		local after=_G[panel] and _G[panel]:IsShown() or false
		if tab then
			local observed=after and selected() and 'selected' or after and 'different tab' or 'closed'
			local expected=wasActive and 'closed' or 'selected'
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('menuTab',expected==observed and 'observed' or 'mismatch',expected,observed,key) end
			return CPAPI.JournalAdventure('menuRing',expected==observed and 'tabObserved' or 'tabUnconfirmed',key)
		end
		CPAPI.JournalAdventure('menuRing',after~=before and 'panelVisibilityChanged' or 'outcomeUnverified',key)
	end)
end

function Selector:OnInput(x, y, len)
	local aimed=self:GetIndexForPos(x, y, len, self:GetNumActive())
	local index=aimed or self.menuIndex
	local selected=self:SetFocusByIndex(index,index)
	self:UpdateInventoryBinding(selected)
	self:ReflectStickPosition(self.axisInversion * x, self.axisInversion * y, len, len > self:GetValidThreshold())
	if not self.showHints then return end;
	if ( len < self:GetValidThreshold() ) then
		self:AddHint(self.buttons.Accept, selected and selected:GetHint() or CLOSE)
		self:RemoveHint(self.buttons.Plural)
	else
		self:AddHint(self.buttons.Plural, USE)
	end
end

function Selector:AddButton(i, data, size)
	local button, newObj = self:Acquire(i)
	local p, x, y = self:GetPointForIndex(i, size)
	if newObj then
		button:SetSize(60, 60)
		button:RegisterForClicks('AnyUp')
		button:SetAttribute(CPAPI.ActionPressAndHold, true)
		button.Name:Hide()
	end
	button:SetPoint(p, x, self.axisInversion * y)
	button:SetRotation(self:GetRotation(x, y))
	button:SetID(i)
	button:Show()
	button:SetData(data)
	if ( IsLoggedIn() and button.OnEvent ) then
		button:OnEvent('PLAYER_ENTERING_WORLD')
	end
	self:SetAttribute('numbuttons', math.max(i, self:GetAttribute('numbuttons')))
	self:SetFrameRef(tostring(i), button)
	self:Run([[
		local index  = %d;
		local button = self:GetFrameRef(tostring(index))
		BUTTONS[index] = button;
	]], i)
	self:Hook(button, 'PostClick', self.PrivateEnv.ButtonPostClick)
end

function Selector:UpdateButtons()
	for button in self:EnumerateActive() do
		button:Update()
	end
end

function Selector:ShowHints(enabled, isMenuOpen)
	self.showHints = enabled;
	local handle = db.UIHandle;
	if enabled then
		handle:SetHintFocus(self, false)
		handle:AddHint(self.buttons.Switch, isMenuOpen and INTERFACE_LABEL or MAINMENU_BUTTON)
		handle:AddHint(self.buttons.Return, BACK)
	else
		if handle:IsHintFocus(self) then
			handle:HideHintBar()
		end
		handle:ClearHintsForFrame(self)
	end
end

function Selector:AddHint(key, text)
	db.UIHandle:AddHint(key, text)
end

function Selector:RemoveHint(key)
	if db.UIHandle:IsHintFocus(self) then db.UIHandle:RemoveHint(key) end
end

function Selector:SetSliceText(...)
	CPPieMenuMixin.SetSliceText(self, ...)
	self:UpdateExtents()
end

Selector.UpdateExtents = CPAPI.Debounce(function(self)
	-- HACK: Calculate extents of the text lines so that the
	-- background can be resized to fit the text, forward to the
	-- art frame container.
	self:MeasureMenuRingExtents(ConsolePortMenu.Owners[self])
end, Selector)

---------------------------------------------------------------
-- Buttons
---------------------------------------------------------------
local ActionButton = LibStub('ConsolePortActionButton')

function GameMenuButtonMixin:Update()
	if self.updatePending or not self:IsVisible() then return end
	self.updatePending = true
	RunNextFrame(function()
		self.updatePending = nil
		if not self:IsVisible() then return end
		ActionButton.Skin.RingButton(self)
		self.Name:SetText(self.text)
		if self.atlas then
			self.icon:SetAtlas(self.atlas)
		elseif self.img then
			self.icon:SetTexCoord(0, 1, 0, 1)
			self.icon:SetTexture(self.img)
		end
		self:GetParent():SetSliceText(self:GetID(), self:GetSliceText())
		self.displayedState = self.currentState
	end)
end

function GameMenuButtonMixin:SetData(data)
	self.OnClick = nil; -- make sure to retain secure OnClick when specializing
	CPAPI.Specialize(self, data)
	if self.nativeInventory then self.ref = ConsolePortMenuInventoryButton end
	if self.ref then
		self:SetAttribute(CPAPI.ActionTypeRelease, 'click')
		self:SetAttribute('command', 'click')
		self:SetAttribute('clickbutton', self.ref)
	end
	if self.click then
		self:SetAttribute(CPAPI.ActionTypeRelease, 'custom')
		self:SetAttribute('command', 'custom')
		self:SetAttribute('_custom', function(self)
			if self:GetAttribute(CPAPI.ActionTypeRelease) then
				self.click()
			end
		end)
	end
	self:Update()
end

function GameMenuButtonMixin:OnFocus()
	if not self.isFocused then
		local sound = SOUNDKIT.SCROLLBAR_STEP;
		if sound then
			PlaySound(sound, 'SFX', true)
		end
		self.isFocused = true;
	end
	local parent = self:GetParent()
	self:LockHighlight()
	db.UIHandle:AddHint(parent.buttons.Accept, self:GetHint())
	parent:SetActiveSliceText(self:GetSliceText())
end

function GameMenuButtonMixin:GetHint()
	return self.hint or self.text or ACCEPT;
end

function GameMenuButtonMixin:GetSliceText()
	return ('%s\n%s'):format(self.text or '', self.subtitle or '')
end

function GameMenuButtonMixin:OnClear()
	self.isFocused = nil;
	self:UnlockHighlight()
	if GameTooltip:IsOwned(self) then
		GameTooltip:Hide()
	end
	self:SetChecked(false)
	self:GetParent():SetActiveSliceText(nil)
end

db:RegisterSafeCallback('Settings/radialCosineDelta', Selector.OnAxisInversionChanged, Selector)
db:RegisterSafeCallbacks(Selector.OnEnabledChanged, Selector,
	'Settings/gameMenuEnable',
	'OnNativeNavigationChanged'
);
db:RegisterSafeCallbacks(Selector.OnControlsChanged, Selector,
	'OnModifierChanged',
	'Settings/radialPrimaryStick',
	'Settings/gameMenuCustomSet',
	'Settings/gameMenuAccept',
	'Settings/gameMenuPlural',
	'Settings/gameMenuReturn',
	'Settings/gameMenuSwitch'
);
db:RegisterSafeCallbacks(Selector.OnSizingChanged, Selector,
	'Settings/gameMenuScale',
	'Settings/gameMenuFontSize'
);