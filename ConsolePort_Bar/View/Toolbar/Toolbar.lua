local _, env, db, L = ...; db = env.db; L = db.Locale;
local NOTCH_FADE_TIME = 0.2;
local NOTCH_PULSE_TIME = 0.75;
local MENU_PADDING    = 32;
local MENU_PADDING_HOVER = 12;
local MENU_GAP        = 8;
local MENU_BLEED      = 60;
local MENU_ALPHA      = 0.75;
local HOVER_CLOSE_DELAY = 1;
local NOTCH_ATLAS     = 'gm-btn%s-%s';
local NOTCH_WIDTH, NOTCH_HEIGHT = 52, 24;
local Directions = {
	-- direction: menu anchor, toolbar anchor, notch size, menu offset
	UP    = { 'BOTTOM', 'TOP',    NOTCH_WIDTH,  NOTCH_HEIGHT,  0,  1 };
	DOWN  = { 'TOP',    'BOTTOM', NOTCH_WIDTH,  NOTCH_HEIGHT,  0, -1 };
	RIGHT = { 'LEFT',   'RIGHT',  NOTCH_HEIGHT, NOTCH_WIDTH,  -1,  0 };
	LEFT  = { 'RIGHT',  'LEFT',   NOTCH_HEIGHT, NOTCH_WIDTH,   1,  0 };
};
-- The art points left and rotates as a quad at its native size.
local NotchRotation = {
	UP    = math.pi * 1.5;
	DOWN  = math.pi * 0.5;
	RIGHT = math.pi;
	LEFT  = 0;
};

local TooltipAnchors = {
	UP    = 'ANCHOR_TOP';
	DOWN  = 'ANCHOR_BOTTOM';
	RIGHT = 'ANCHOR_RIGHT';
	LEFT  = 'ANCHOR_LEFT';
};

local function GetDirection(point)
	if ( point == 'LEFT' )  then return 'RIGHT' end;
	if ( point == 'RIGHT' ) then return 'LEFT'  end;
	if point:match('^TOP') then return 'DOWN' end;
	return 'UP';
end
local BAG_INDEX_START = 110;
local BAG_BUTTON_SIZE = 40;
local BAG_BUTTONS = {
	'MainMenuBarBackpackButton';
	'CharacterBag0Slot';
	'CharacterBag1Slot';
	'CharacterBag2Slot';
	'CharacterBag3Slot';
	'CharacterReagentBag0Slot';
	'KeyRingButton';
};
local KEYRING_ASPECT = 33 / 45;
local SWAPPABLE_BAG_SLOTS = {
	CharacterBag0Slot        = false;
	CharacterBag1Slot        = false;
	CharacterBag2Slot        = false;
	CharacterBag3Slot        = false;
	CharacterReagentBag0Slot = true;
}; -- k: slot, v: takes reagent bags only
---------------------------------------------------------------
local TooltipButton = {};
---------------------------------------------------------------

function TooltipButton:OnEnter()
	GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
	GameTooltip_SetTitle(GameTooltip, self.title)
	if self.instruction then GameTooltip_AddInstructionLine(GameTooltip, self.instruction) end
	if self.error then GameTooltip_AddErrorLine(GameTooltip, self.error) end
	GameTooltip:Show()
	db.Alpha.Flash(self.FlashBorder, 1, 1, -1, false, 0, 0, 'microbutton')
end

function TooltipButton:OnLeave()
	db.Alpha.Stop(self.FlashBorder)
end

---------------------------------------------------------------
local Eye = CreateFromMixins(TooltipButton, {
---------------------------------------------------------------
	instruction = L'Toggle visibility of all modifier flyouts.';
});

function Eye:OnLoad()
	env:RegisterCallback('Settings/clusterShowAll', self.OnShowAll, self)
	self:OnShowAll(env('clusterShowAll'))
	self:RegisterForClicks('AnyDown', 'AnyUp')
	CPAPI.Start(self)
end

function Eye:OnShowAll(showAll)
	local icon = showAll and env.GetAsset([[Textures\Show]]) or env.GetAsset([[Textures\Hide]]);
	self.NormalTexture:SetTexture(icon)
	self.PushedTexture:SetTexture(icon)
	self.title = showAll and L'Hide Flyout Buttons' or L'Show Flyout Buttons';
end

function Eye:OnClick()
	env('Settings/clusterShowAll', not env('clusterShowAll'))
	self:OnEnter()
end

---------------------------------------------------------------
local Config = CreateFromMixins(TooltipButton, {
---------------------------------------------------------------
	title       = L'Action Bar Configuration';
	instruction = L'Open the configuration menu for the action bar.';
});

function Config:OnLoad()
	self:RegisterForClicks('AnyDown', 'AnyUp')
	self:RegisterEvent('PLAYER_REGEN_ENABLED')
	self:RegisterEvent('PLAYER_REGEN_DISABLED')
	CPAPI.Start(self)
end

function Config:OnEvent()
	self:SetEnabled(not InCombatLockdown())
	self.error = InCombatLockdown() and L'Cannot open configuration menu in combat.' or nil;
end

function Config:OnClick()
	env:TriggerEvent('OnConfigToggle')
end

---------------------------------------------------------------
local ExitVehicle = CreateFromMixins(TooltipButton, {
---------------------------------------------------------------
	title       = L'Exit Vehicle';
	onVehicle   = L'Exit the vehicle you are currently controlling.';
	onTaxi      = L'Request early landing from the taxi you are currently riding.';
	Events      = {
		'UPDATE_BONUS_ACTIONBAR';
		'UPDATE_MULTI_CAST_ACTIONBAR';
		'UNIT_ENTERED_VEHICLE';
		'UNIT_EXITED_VEHICLE';
		'VEHICLE_UPDATE';
	};
});

function ExitVehicle:OnLoad()
	self:RegisterForClicks('LeftButtonUp')
	self.NormalTexture:SetSize(24, 32)
	self.HighlightTexture:SetSize(24, 32)
	CPAPI.RegisterFrameForEvents(self, self.Events)
	CPAPI.Start(self)
	self:OnEvent()
end

function ExitVehicle:SetNormal()
	CPMicroButton.SetNormal(self)
	self.HighlightTexture:SetSize(24, 32)
end

function ExitVehicle:OnClick()
	if UnitOnTaxi('player') then
		local request=CPAPI.RequestTaxiStop or TaxiRequestEarlyLanding
		if not request then return end
		request()
		self:Disable()
		self:LockHighlight()
	else
		VehicleExit()
	end
end

function ExitVehicle:OnEvent()
	self.instruction = UnitOnTaxi('player') and self.onTaxi or self.onVehicle;
	self:SetShown(self:CanExitVehicle())
	if self:CanExitVehicle() then
		self:Enable()
	else
		self:UnlockHighlight()
	end
end

function ExitVehicle:CanExitVehicle()
	-- The shared secure control owns the same contextual lane when present.
	if ConsolePortVehicleExitIndicator then return false end
	if UnitOnTaxi and UnitOnTaxi('player') then return TaxiRequestEarlyLanding~=nil end
	return VehicleExit and CanExitVehicle and CanExitVehicle() or false
end

---------------------------------------------------------------
CPMicroButton = {
---------------------------------------------------------------
	ValidateTextures = {
		Background       = false;
		PushedBackground = false;
		FlashBorder      = 'Flash';
	};
};

local LoadMicroButtonTextures, MovePortraitTextures, MovePerformanceBar = nop, nop, nop;
if not CPAPI.IsModernVersion then
	local TextureKit = {
		AchievementMicroButton = 'Achievements';
		CharacterMicroButton   = 'ButtonBG';
		CollectionsMicroButton = 'Collections';
		EJMicroButton          = 'AdventureGuide';
		GuildMicroButton       = 'GuildCommunities';
		HelpMicroButton        = 'Shop';
		LFGMicroButton         = 'Groupfinder';
		MainMenuMicroButton    = 'GameMenu';
		PVPMicroButton         = 'ButtonBG';
		QuestLogMicroButton    = 'Questlog';
		SocialsMicroButton     = 'GuildCommunities';
		SpellbookMicroButton   = 'SpellbookAbilities';
		StoreMicroButton       = 'Shop';
		TalentMicroButton      = 'SpecTalents';
		WorldMapMicroButton    = 'Groupfinder';
	};

	function LoadMicroButtonTextures(button)
		local kit = TextureKit[button:GetName()];
		local atlas = 'UI-HUD-MicroMenu-%s-%s';
		if kit then
			button.normalAtlas    = atlas:format(kit, 'Up');
			button.pushedAtlas    = atlas:format(kit, 'Down');
			button.disabledAtlas  = atlas:format(kit, 'Disabled');
			button.highlightAtlas = atlas:format(kit, 'Mouseover');
			button.SetNormalTexture    = nop; -- HACK: might taint?
			button.SetPushedTexture    = nop;
			button.SetDisabledTexture  = nop;
			button.SetHighlightTexture = nop;
		end
	end

	local PortraitTextures = {
		MicroButtonPortrait   = { 0.2000, 0.8000, 0.0666, 0.9000 };
		PVPMicroButtonTexture = { 0.1250, 0.5000, 0.0000, 0.6000 };
	};

	function MovePortraitTextures()
		for name, coords in pairs(PortraitTextures) do
			local portrait = _G[name];
			if portrait then
				portrait:ClearAllPoints()
				portrait:SetPoint('TOPLEFT', 7, -7)
				portrait:SetPoint('BOTTOMRIGHT', -7, 7)
				portrait:SetTexCoord(unpack(coords))
			end
		end
	end
end

if CPAPI.IsClassicEraVersion or CPAPI.IsAnniVersion then
	function MovePerformanceBar(self)
		local frame  = MainMenuBarPerformanceBarFrame;
		local status = MainMenuBarPerformanceBar;
		if not frame or not self.props.micromenu then return end;
		frame:Show()
		frame:SetParent(self)
		frame:SetAllPoints(self.Divider1)
		frame:SetFrameStrata(self.Divider1:GetFrameStrata())
		frame:SetFrameLevel(self.Divider1:GetFrameLevel() + 1)
		CPAPI.LockPoints(frame)
		frame.ignoreInLayout = true;
		if not status then return end;
		status:SetParent(frame)
		status:SetAllPoints(frame)
		CPAPI.LockPoints(status)
	end
end

function CPMicroButton:OnLoad()
	self:SetSize(32, 40)

	self.NormalTexture    = self.NormalTexture or self:GetNormalTexture()
	self.PushedTexture    = self.PushedTexture or self:GetPushedTexture()
	self.HighlightTexture = self.HighlightTexture or self:GetHighlightTexture()
	self.DisabledTexture  = self.DisabledTexture or self:GetDisabledTexture()

	for texture, parentKey in pairs(self.ValidateTextures) do
		if not self[texture] then
			local object = parentKey and self[parentKey] or self:CreateTexture(nil, 'BACKGROUND')
			object:ClearAllPoints()
			object:SetSize(32, 41)
			object:SetPoint('CENTER')
			self[texture] = object;
		end
	end

	CPAPI.SetAtlas(self.Background, 'UI-HUD-MicroMenu-ButtonBG-Up', true)
	CPAPI.SetAtlas(self.PushedBackground, 'UI-HUD-MicroMenu-ButtonBG-Down', true)
	CPAPI.SetAtlas(self.FlashBorder, 'UI-HUD-MicroMenu-Highlightalert', false)

	for atlas, texture in pairs({
		normalAtlas    = self.NormalTexture;
		pushedAtlas    = self.PushedTexture;
		disabledAtlas  = self.DisabledTexture;
		highlightAtlas = self.HighlightTexture;
	}) do
		if self[atlas] then
			if not CPAPI.SetAtlas(texture, self[atlas], true) then
				texture:Hide()
			end
		end
	end
end

function CPMicroButton:OnEnter()
	if self.normalAtlas then
		self.NormalTexture:SetAlpha(0)
	end
end

function CPMicroButton:OnLeave()
	if self.normalAtlas then
		self.NormalTexture:SetAlpha(1)
	end
end

function CPMicroButton:SetPushed()
	self.Background:Hide()
	self.PushedBackground:Show()

	self:SetButtonState('PUSHED', true)
	if self.highlightAtlas then
		self.HighlightTexture:SetBlendMode('ADD')
		self.HighlightTexture:SetAlpha(0.5)
	end
end

function CPMicroButton:SetNormal()
	self:SetButtonState('NORMAL')
	if self.highlightAtlas then
		CPAPI.SetAtlas(self.HighlightTexture, self.highlightAtlas, true)
		self.HighlightTexture:SetBlendMode('BLEND')
		self.HighlightTexture:SetAlpha(1)
	end
	self.Background:Show()
	self.PushedBackground:Hide()
end

function CPMicroButton:OnShow()
	self:GetParent():Layout()
end

function CPMicroButton:OnHide()
	self:OnLeave()
	if self:IsEnabled() then
		self:SetNormal()
	end
	self:GetParent():Layout()
end

function CPMicroButton:OnMouseDown()
	if self:IsEnabled() then
		self:SetPushed()
	end
end

function CPMicroButton:OnMouseUp()
	if self:IsEnabled() then
		self:SetNormal()
	end
end

---------------------------------------------------------------
local Grid = {};
---------------------------------------------------------------
function Grid:Layout()
	local children = self:GetLayoutChildren();
	for i = #children, 1, -1 do
		if children[i] == self.ExitVehicle then table.remove(children,i); break end
	end
	local layout = GridLayoutUtil.CreateStandardGridLayout(self.stride, self.childXPadding, self.childYPadding, 1, -1);
	GridLayoutUtil.ApplyGridLayout(children, AnchorUtil.CreateAnchor('TOPLEFT', self, 'TOPLEFT'), layout)
	local width, height, count = 0, 0, 0;
	for _, child in ipairs(children) do
		width, height, count = width + child:GetWidth(), max(height, child:GetHeight()), count + 1;
	end
	if ( count > 0 ) then
		self:SetSize(width + (count - 1) * self.childXPadding, height)
	end
end

function Grid:OnLoad()
	Mixin(self.Eye, Eye):OnLoad()
	Mixin(self.Config, Config):OnLoad()
	self.ExitVehicle.ignoreInLayout = true
	Mixin(self.ExitVehicle, ExitVehicle):OnLoad()
	env:DockContext(self.ExitVehicle, 2)
	self.MicroButtons, self.BagButtons, self.ownedBags, self.Popouts = {}, {}, {}, {};
	self.direction = 'UP';
	self.Flyout:SetFrameLevel(self:GetFrameLevel() + 10)
	env:RegisterCallback('OnCombatLockdown', self.OnCombatLockdown, self)

	if OverrideMicroMenuPosition then
		hooksecurefunc('OverrideMicroMenuPosition', GenerateClosure(self.OnOverrideMicroMenuPosition, self))
	end
	if UpdateMicroButtonsParent then
		hooksecurefunc('UpdateMicroButtonsParent', GenerateClosure(self.OnUpdateMicroButtonsParent, self))
	end
	if UpdateMicroButtons then
		hooksecurefunc('UpdateMicroButtons', function()
			if self.moving or self.microRefreshQueued or not self.props or not self.props.micromenu then return end
			if InCombatLockdown() then self.pendingMicroMove = 'toolbar'; return end
			self.microRefreshQueued = true
			RunNextFrame(function()
				if not self.microRefreshQueued then return end
				self.microRefreshQueued = nil
				self:OnUpdateMicroButtonsParent()
			end)
		end)
	end
	if BagsBar and BagsBar.Layout then
		hooksecurefunc(BagsBar, 'Layout', GenerateClosure(self.OnBagsBarLayout, self))
	end
	if MainMenuBarBagManager and MainMenuBarBagManager.OnExpandBarChanged then
		hooksecurefunc(MainMenuBarBagManager, 'OnExpandBarChanged', GenerateClosure(self.OnBagsBarLayout, self))
	end
end

function Grid:OnBagsBarLayout()
	if self.bags and self.bags.enabled and self:Owns(self.BagButtons) then
		for button in pairs(self.BagButtons) do
			self:FitBagButton(button)
		end
		CPAPI.Next(self.Layout, self)
	end
end

function Grid:FitBagButton(button)
	local width, height = BAG_BUTTON_SIZE, BAG_BUTTON_SIZE;
	if ( button == KeyRingButton ) then
		width = Round(BAG_BUTTON_SIZE * KEYRING_ASPECT);
	end
	button:SetSize(width, height)
	if not CPAPI.IsCamelotVersion or not button.UpdateTextures then return end;
	button.normalAndPushedTextureWidth  = width;
	button.normalAndPushedTextureHeight = height;
	for _, texture in ipairs({button:GetNormalTexture(), button:GetPushedTexture(), button:GetHighlightTexture()}) do
		texture:SetRotation(0)
	end
	button:UpdateTextures()
end

function Grid:RefreshMicroButtons()
	local microButtons = {};
	for button, index in pairs(self.MicroButtons) do
		if button:GetParent() == self then microButtons[button] = index end
	end
	if MicroMenu then
		for _, button in ipairs({MicroMenu:GetChildren()}) do
			if button.layoutIndex then
				microButtons[button] = button.layoutIndex;
			end
		end
	end
	if not next(microButtons) and MICRO_BUTTONS then
		for i, name in ipairs(MICRO_BUTTONS) do
			local button = _G[name];
			if button then
				microButtons[button] = button.layoutIndex or i;
			end
		end
	end
	self.MicroButtons = microButtons;
end

function Grid:RefreshBagButtons()
	local bagButtons = {};
	for i, name in ipairs(BAG_BUTTONS) do
		local button = _G[name];
		if button then
			bagButtons[button] = BAG_INDEX_START + i;
		end
	end
	self.BagButtons = bagButtons;
end

-- A micro button that hides mid-move makes Blizzard's container lay
-- out the buttons still under it, and one that was never placed has
-- no centre to read. Moving into a shown parent hides nothing.
function Grid:WhileShown(func, ...)
	if self.moving then return end;
	self.moving = true;
	local menu = self:GetParent();
	local wasShown = menu:IsShown();
	if not wasShown then menu:Show() end;
	func(self, ...)
	if not wasShown then menu:Hide() end;
	self.moving = nil;
end

function Grid:Owns(buttons)
	for button in pairs(buttons) do
		if ( button:GetParent() ~= self ) then
			return false;
		end
	end
	return true;
end

function Grid:MoveMicroButtons()
	if InCombatLockdown() then self.pendingMicroMove = 'toolbar'; return end
	self:RefreshMicroButtons()
	if self:Owns(self.MicroButtons) then
		return self:MoveMicroButtonsNow();
	end
	self:WhileShown(self.MoveMicroButtonsNow)
end

function Grid:MoveBagButtons()
	self:RefreshBagButtons()
	if self:Owns(self.BagButtons) then
		return self:MoveBagButtonsNow();
	end
	self:WhileShown(self.MoveBagButtonsNow)
end

function Grid:MoveMicroButtonsNow()
	self.Divider1:SetShown(self.props.micromenu)
	if not self.props.micromenu then return end;
	self:RefreshMicroButtons()
	for button, index in pairs(self.MicroButtons) do
		if ( button:GetParent() ~= self ) then
			button:SetParent(self)
			button:ClearAllPoints()
		end
		if not button.toolbarClickHook then
			button.toolbarClickHook = true;
			button:HookScript('OnClick', GenerateClosure(self.OnMicroButtonClicked, self))
		end
		if ( button.layoutIndex ~= index ) then
			button.layoutIndex = index;
		end
		if not CPAPI.IsModernVersion and not button.ValidateTextures then
			LoadMicroButtonTextures(button)
			button:SetHitRectInsets(0, 0, 0, 0)
			Mixin(button, CPMicroButton):OnLoad()
		end
	end
	MovePerformanceBar(self)
	MovePortraitTextures()
end

function Grid:OnMicroButtonClicked()
	self:GetParent():GetParent():OnMicroButtonClicked()
end

function Grid:MoveBagButtonsNow()
	self.Divider2:SetShown(self.bags.enabled)
	if not self.bags.enabled then return end;
	self:RefreshBagButtons()
	if BagBarExpandToggle and ( BagBarExpandToggle:GetParent() ~= self ) then
		BagBarExpandToggle:SetParent(self)
		BagBarExpandToggle:Hide()
	end
	for button, index in pairs(self.BagButtons) do
		if ( button:GetParent() ~= self ) then
			button:SetParent(self)
			button:ClearAllPoints()
		end
		self:FitBagButton(button)
		button.layoutIndex = index;
		if not self.ownedBags[button] then
			self.ownedBags[button] = true;
			if button.SetBarExpanded then
				hooksecurefunc(button, 'SetBarExpanded', GenerateClosure(self.OnBagExpansionChanged, self))
			end
		end
		if ( SWAPPABLE_BAG_SLOTS[button:GetName()] ~= nil ) then
			self:AcquirePopout(button)
		end
		button:Show()
	end
	env.UIHandler:HideBagsBar()
end

function Grid:OnBagExpansionChanged(button)
	if self.bags and self.bags.enabled and self.ownedBags[button] then
		button:Show()
	end
end

function Grid:AcquirePopout(button)
	local popout = self.Popouts[button];
	if not popout then
		popout = CreateFrame('Button', nil, self, 'CPBagFlyoutPopoutTemplate')
		popout:SetSlot(button, self.Flyout, SWAPPABLE_BAG_SLOTS[button:GetName()])
		popout:SetEnabled(not InCombatLockdown())
		self.Popouts[button] = popout;
	end
	popout:SetDirection(self.direction)
	return popout;
end

function Grid:OnCombatLockdown(isLocked)
	if not isLocked and self.pendingMicroMove then
		local destination = self.pendingMicroMove
		self.pendingMicroMove = nil
		if destination == 'native' then self:OnOverrideMicroMenuPosition()
		else self:OnUpdateMicroButtonsParent() end
	end
	for _, popout in pairs(self.Popouts) do
		popout:SetEnabled(not isLocked)
	end
end

function Grid:SetDirection(direction)
	self.direction = direction;
	self.Flyout:SetDirection(direction)
	for _, popout in pairs(self.Popouts) do
		popout:SetDirection(direction)
	end
end

function Grid:SetProps(menu, bags, scale)
	self.props = menu;
	self.bags  = bags;
	self:SetScale(scale)
	self.Eye:SetShown(menu.eye)
	self:MoveMicroButtons()
	self:MoveBagButtons()
	self:Layout()
end

function Grid:OnOverrideMicroMenuPosition(...)
	self.microRefreshQueued = nil
	if not self.props or not self.props.micromenu then return end;
	if not MicroMenu then return end;
	if InCombatLockdown() then self.pendingMicroMove = 'native'; return end
	for button in pairs(self.MicroButtons) do
		button:SetParent(MicroMenu)
	end
	MicroMenu:Layout()
end

function Grid:OnUpdateMicroButtonsParent(...)
	if not self.props or not self.props.micromenu or self.moving then return end;
	if InCombatLockdown() then self.pendingMicroMove = 'toolbar'; return end
	self:RefreshMicroButtons()
	if self:Owns(self.MicroButtons) then return end;
	self:MoveMicroButtons()
	CPAPI.Next(self.Layout, self)
end

---------------------------------------------------------------
CPToolbarNotch = {};
---------------------------------------------------------------
local Notch = CPToolbarNotch;

function Notch:OnLoad()
	self.direction = 'UP';
	self:UpdateArt()
end

function Notch:UpdateArt()
	local rotation = NotchRotation[self.direction];
	local art = self.isOpen and 'back' or 'forward';
	for state, texture in pairs({
		normal  = self.NormalTexture;
		pressed = self.PushedTexture;
		hover   = self.HighlightTexture;
	}) do
		CPAPI.SetAtlas(texture, NOTCH_ATLAS:format(art, state), false)
		texture:SetRotation(rotation)
	end
end

function Notch:OnClick()
	self:GetParent():Toggle()
end

function Notch:SetHoverMode(isHover)
	self.isHover = isHover;
	self:SetAlpha(( not isHover and ( self.alwaysShow or self.isOpen ) ) and 1 or 0)
	if not isHover then
		self:SetHitRectInsets(0, 0, 0, 0)
	end
end

function Notch:SetHoverZone(width, height)
	local dx = math.max(0, (width - self:GetWidth()) / 2);
	local dy = math.max(0, (height - self:GetHeight()) / 2);
	self:SetHitRectInsets(-dx, -dx, -dy, -dy)
end

function Notch:OnEnter()
	if self.isHover then
		return self:GetParent():OnHoverEnter()
	end
	db.Alpha.FadeIn(self, NOTCH_FADE_TIME, self:GetAlpha(), 1)
	GameTooltip:SetOwner(self, TooltipAnchors[self.direction] or 'ANCHOR_TOP')
	GameTooltip_SetTitle(GameTooltip, L.NAME_TOOLBAR)
	GameTooltip_AddNormalLine(GameTooltip, CPAPI.FormatLongText(L.DESC_TOOLBAR))
	GameTooltip_AddInstructionLine(GameTooltip, self.isOpen and L'Click to close.' or L'Click to open.')
	local slug = db.Hotkeys:GetButtonSlugForBinding(db.Bindings.Custom.Toolbar)
	if slug then
		GameTooltip:AddDoubleLine(KEY_BINDING, slug, 1, 1, 1)
	end
	GameTooltip:Show()
end

function Notch:OnLeave()
	if GameTooltip:IsOwned(self) then
		GameTooltip:Hide()
	end
	if self.isHover or self.alwaysShow or self.isOpen then return end;
	db.Alpha.FadeOut(self, NOTCH_FADE_TIME, self:GetAlpha(), 0)
end

function Notch:SetAlwaysShown(alwaysShow)
	self.alwaysShow = alwaysShow;
	self:SetAlpha(( not self.isHover and ( alwaysShow or self.isOpen ) ) and 1 or 0)
end

function Notch:SetOpen(isOpen)
	self.isOpen = isOpen;
	self:UpdateArt()
	if self.isHover then return end;
	if isOpen then
		db.Alpha.FadeIn(self, NOTCH_FADE_TIME, self:GetAlpha(), 1)
		self:LockHighlight()
		db.Alpha.Flash(self.HighlightTexture, NOTCH_PULSE_TIME, NOTCH_PULSE_TIME, -1, false, 0, 0)
	else
		db.Alpha.Stop(self.HighlightTexture, 1)
		self:UnlockHighlight()
		if not self.alwaysShow and not self:IsMouseOver() then
			db.Alpha.FadeOut(self, NOTCH_FADE_TIME, self:GetAlpha(), 0)
		end
	end
end

function Notch:SetDirection(direction)
	local _, _, width, height = unpack(Directions[direction]);
	self.direction = direction;
	self:UpdateArt()
	self:SetSize(width, height)
	self:GetParent():SetSize(width, height)
end

---------------------------------------------------------------
CPToolbar = CreateFromMixins(env.ConfigurableWidgetMixin);
---------------------------------------------------------------

function CPToolbar:OnLoad()
	self.snapToPixels = 8;
	CPAPI.ApplyNineSlice(self.Menu.Border, CPAPI.Backdrops.Dropdown)
	self.Menu.Border:SetAlpha(MENU_ALPHA)
	self.Menu.Grid.Flyout:SetBorderAlpha(MENU_ALPHA)
	Mixin(self.Menu.Grid, Grid):OnLoad()
	self.Menu:HookScript('OnShow', GenerateClosure(self.OnMenuShow, self))
	self.Menu:HookScript('OnHide', GenerateClosure(self.OnMenuHide, self))
	self.Menu.Grid:HookScript('OnSizeChanged', GenerateClosure(self.OnGridSizeChanged, self))
	self.Menu.CloseButton = self.Notch;
	ConsolePort:AddInterfaceCursorFrame(self.Menu)
	ConsolePort:AddInterfaceCursorFrame(self.Menu.Grid.Flyout)
end

function CPToolbar:Toggle()
	self.openedByHover = nil;
	self.Menu:SetShown(not self.Menu:IsShown())
end

function CPToolbar:OnHoverEnter()
	if self.Menu:IsShown() then return end;
	self.openedByHover = true;
	self.Menu:Show()
end

function CPToolbar:IsHoverOccupied()
	return self.Notch:IsMouseOver()
		or self.Menu:IsMouseOver()
		or ( self.Menu.Grid.Flyout:IsShown() and self.Menu.Grid.Flyout:IsMouseOver() );
end

function CPToolbar:OnUpdate(elapsed)
	if self:IsHoverOccupied() then
		self.hoverLeaveTimer = 0;
		return;
	end
	self.hoverLeaveTimer = (self.hoverLeaveTimer or 0) + elapsed;
	if ( self.hoverLeaveTimer > HOVER_CLOSE_DELAY ) then
		self.Menu:Hide()
	end
end

function CPToolbar:OnMenuShow()
	self.Notch:SetOpen(true)
	self.Menu.Grid:MoveMicroButtons()
	self.Menu.Grid:MoveBagButtons()
	self.Menu.Grid:Layout()
	if self.openedByHover then
		self.hoverLeaveTimer = 0;
		self:SetScript('OnUpdate', self.OnUpdate)
	end
end

function CPToolbar:OnMenuHide()
	self.Notch:SetOpen(false)
	self.openedByHover = nil;
	self:SetScript('OnUpdate', nil)
end

function CPToolbar:IsHoverMode()
	return self.props and self.props.open == 'Hover';
end

function CPToolbar:OnMicroButtonClicked()
	if ( not self:IsHoverMode() and self.Menu:IsShown() ) then
		self.Menu:Hide()
	end
end

function CPToolbar:OnGridSizeChanged()
	local grid, scale = self.Menu.Grid, self.Menu.Grid:GetScale();
	local padding = self:IsHoverMode() and MENU_PADDING_HOVER or MENU_PADDING;
	self.Menu:SetSize(grid:GetWidth() * scale + padding, grid:GetHeight() * scale + padding)
	FrameUtil.UpdateScaleForFit(self.Menu, MENU_BLEED, MENU_BLEED)
	if self:IsHoverMode() then
		self.Notch:SetHoverZone(self.Menu:GetWidth() * self.Menu:GetScale(), self.Notch:GetHeight())
	end
end

function CPToolbar:UpdateDirection(props)
	local direction = GetDirection(props.pos.point);
	local menuAnchor, toolbarAnchor, _, _, dx, dy = unpack(Directions[direction]);
	self.Menu:ClearAllPoints()
	if ( props.open == 'Hover' ) then
		self.Menu:SetPoint(menuAnchor, self, menuAnchor)
	else
		self.Menu:SetPoint(menuAnchor, self, toolbarAnchor, dx * -MENU_GAP, dy * -MENU_GAP)
	end
	self.Notch:SetDirection(direction)
	self.Menu.Grid:SetDirection(direction)
end

function CPToolbar:SetProps(props)
	self:SetDynamicProps(props)
	local isHover = props.open == 'Hover';
	self:UpdateDirection(props)
	self.Notch:SetHoverMode(isHover)
	self.Notch:SetAlwaysShown(props.notch.show)
	self.Menu.Border:SetScale(isHover and 0.5 or 1)
	self.Menu.Grid:SetProps(props.menu, props.bags, isHover and 1 or props.menu.scale or 1.5)
	self:OnGridSizeChanged()
	if ( not isHover and self.openedByHover ) then
		self.Menu:Hide()
	end
	self:Show()
end

function CPToolbar:OnPropsUpdated()
	self:SetProps(self.props)
end

---------------------------------------------------------------
-- Factory
---------------------------------------------------------------
env:AddFactory('Toolbar', function()
	if not ConsolePortToolbar then
		ConsolePortToolbar = CreateFrame('Frame', 'ConsolePortToolbar', env.Manager, 'CPToolbar')
	end
	return ConsolePortToolbar;
end, env.Interface.Toolbar)
