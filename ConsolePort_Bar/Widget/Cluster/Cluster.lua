local env, db = CPAPI.GetEnv(...)
---------------------------------------------------------------
local NOMOD, _, _, _, ALT = env.Const.Cluster.ModNames();
local CLUSTER_BAR, CLUSTER_HANDLE, CLUSTER_BUTTON, CLUSTER_SHADOW = env.Const.Cluster.Types();
local ClusterLayout = env.Const.Cluster.Layout;
---------------------------------------------------------------
local Cluster = CreateFromMixins(env.DynamicWidgetMixin, env.MovableWidgetMixin);
---------------------------------------------------------------

function Cluster:OnLoad(buttonID, parent)
	self.buttonID = buttonID;
	self.header   = parent;
	self:OnVariableChanged()
	env:RegisterCallbacks(self.OnVariableChanged, self,
		'Settings/swipeColor',
		'Settings/borderColor',
		'Settings/disableDND'
	);
end

function Cluster:OnVariableChanged()
	self:SetSwipeColor(env:GetColor('swipeColor'))
	self:SetBorderColor(env:GetColor('borderColor'))
	for _, button in self:Enumerate() do
		button:DisableDragNDrop(env('disableDND'))
	end
end

function Cluster:Enumerate()
	return pairs(self.buttons)
end

function Cluster:Show()
	for _, button in self:Enumerate() do
		button:ToggleShown(true)
	end
end

function Cluster:Hide()
	if db.CompanionView and db.CompanionView.dockButton==self:GetMainButton() then db.CompanionView:Dock(nil) end
	if env.contextAnchor == self:GetMainButton() then env:SetContextAnchor(nil) end
	for _, button in self:Enumerate() do
		button:ToggleShown(false)
	end
end

function Cluster:SetPoint(...)
	local main = self:GetMainButton();
	local p, _, _, x, y = ...;
	main:ClearAllPoints()
	if p and x and y then
		return main:SetPoint(...)
	end
end

function Cluster:ClearAllPoints()
	local main = self:GetMainButton();
	main:ClearAllPoints()
end

function Cluster:SetSize(size)
	local main = self:GetMainButton();
	for _, button in self:Enumerate() do
		local layoutData = button.layoutData;
		local objSize = size * (layoutData.Size or 1);
		local relativePointData = layoutData[button.direction];
		if relativePointData then
			local p, rel, x, y = unpack(relativePointData);
			local offset = layoutData.Offset or 1;
			button:ClearAllPoints()
			button:SetPoint(p, main, rel, x * offset, y * offset)
		end
		button:SetSize(objSize, objSize)
		button:UpdateLocal(true)
	end
end

function Cluster:SetSwipeColor(color)
	local main = self:GetMainButton();
	main.cooldown:SetSwipeColor(color:GetRGBA())
	main.swipeColor = color;
end

function Cluster:SetBorderColor(color)
	for _, button in self:Enumerate() do
		button.NormalTexture:SetVertexColor(color:GetRGBA())
		button.borderColor = color;
	end
end

function Cluster:GetParent()
	return self.header;
end

function Cluster:GetMainButton()
	return self.buttons[NOMOD];
end

function Cluster:SetParent(parent)
	self.header = parent;
	for _, button in self:Enumerate() do
		button:NewHeader(parent) -- TODO: do we need to unwrap the LAB button scripts?
	end
end

function Cluster:SetDirection(direction)
	for modifier, button in self:Enumerate() do
		if modifier == NOMOD then
			button:SetAttribute('flyoutDirection', 'DOWN')
		else
			button:SetAttribute('flyoutDirection', direction)
			button.direction = direction;
			button:UpdateLocal(true)
		end
	end
end

function Cluster:SetProps(props)
	self:SetDynamicProps(props)
	self:OnPropsUpdated()
end

function Cluster:ToggleFlyouts(enabled)
	local main = self:GetMainButton()
	for _, button in self:Enumerate() do
		if ( button ~= main ) then
			button:OnEnabledChanged(enabled)
		end
	end
end

function Cluster:OnPropsUpdated()
	local props = self.props;
	local pos = props.pos;
	self:Show()
	self:SetPoint(pos.point, self:GetParent(), pos.relPoint, pos.x, pos.y)
	self:SetDirection(props.dir)
	if self.buttonID == 'PAD3' and db.CompanionView then db.CompanionView:Dock(self:GetMainButton()) end
	if self.buttonID == 'PADDRIGHT' then env:SetContextAnchor(self:GetMainButton()) end

	self:SetSize(props.size) -- TODO: flyout size is not consistent
	self:ToggleFlyouts(not not props.showFlyouts)

	local bindings = env.Manager:GetBindings(self.buttonID);
	if bindings then
		self:SetBindings(bindings)
	end
end

function Cluster:SetBindings(bindings)
	for modifier, button in self:Enumerate() do
		button:SetBindings(bindings[modifier], bindings)
	end
end

Cluster.GetMoveTarget = Cluster.GetMainButton;
Cluster.GetSnapSize   = CPAPI.Static(env.Const.Cluster.SnapPixels);

---------------------------------------------------------------
local Shadow = {};
---------------------------------------------------------------

function Shadow:OnLoad(owner, relativeSize, alpha, texture, point)
	local update = GenerateClosure(self.Update, self)
	self.owner = owner;
	self.point = point;
	self.relativeSize = relativeSize;
	self:SetAlpha(alpha)
	self:SetTexture(texture)
	owner:HookScript('OnShow', update)
	owner:HookScript('OnHide', update)
	owner:HookScript('OnSizeChanged', update)
end

function Shadow:Update()
	local size = self.owner:GetSize() * self.relativeSize;
	local pt, x, y = unpack(self.point)
	self:SetShown(self.owner:IsShown())
	self:SetParent(self.owner:GetParent())
	self:SetSize(size, size)
	self:SetPoint(pt, self.owner, pt, x, y)
end

---------------------------------------------------------------
local FlyoutCooldown = CreateFromMixins(env.ProxyCooldown);
---------------------------------------------------------------

function FlyoutCooldown:OnLoad()
	env.ProxyCooldown.OnLoad(self)
	if self.SetCountdownFont then self:SetCountdownFont('ConsolePortHUDCooldownFont') end
	local plate = self:CreateTexture(nil, 'ARTWORK', nil, 1)
	plate:SetColorTexture(0, 0, 0, 0.82)
	plate:SetSize(31, 20)
	plate:SetPoint('CENTER')
	plate:Hide()
	self.readabilityPlate = plate
	env:RegisterCallbacks(function(cooldown)
		cooldown:SetReadableCountdown(cooldown.readableCountdown)
	end, self, 'Settings/showCooldownText', 'Settings/dynamicBarHUD')
	if ( CPAPI.IsModernVersion and self.SetCooldownFromDurationObject ) then
		hooksecurefunc(self, 'SetCooldownFromDurationObject', function(cooldown, duration)
			cooldown:GetParent():OnDurationCooldownSet(cooldown, duration)
		end)
	end
end

function FlyoutCooldown:SetReadableCountdown(show)
	self.readableCountdown = show
	local visible = not not (show and env('showCooldownText'))
	local independent = visible and not env('dynamicBarHUD')
	if self.countdownVisible == visible and self.independentCountdown == independent then return end
	self.countdownVisible = visible
	self.independentCountdown = independent
	self:SetIgnoreParentAlpha(independent)
	if self.readabilityPlate then self.readabilityPlate:SetShown(visible) end
end

function FlyoutCooldown:SetDrawBling(enabled, force)
	if force then return CPAPI.Index(self).SetDrawBling(self, enabled) end
end


---------------------------------------------------------------
local FlyoutArrow = {};
---------------------------------------------------------------

do -- Flyout arrow owner check, report to parent
	local function CheckSpellFlyoutOwnership(self)
		local native, custom = SpellFlyout, env.LAB:GetSpellFlyoutFrame();
		return (native and native:IsShown() and native:GetParent() == self)
			or (custom and custom:IsShown() and custom:GetParent() == self)
	end

	function FlyoutArrow:Show()
		local parent = self:GetParent()
		parent:OnSpellFlyout(CheckSpellFlyoutOwnership(parent))
		return CPAPI.Index(self).Show(self)
	end

	function FlyoutArrow:Hide()
		self:GetParent():OnSpellFlyout(false)
		return CPAPI.Index(self).Hide(self)
	end
end

---------------------------------------------------------------
local FlyoutButton = { FadeIn = db.Alpha.FadeIn, FadeOut = db.Alpha.FadeOut, alpha = 0, shown = 0};
local FLYOUT_COOLDOWN_THRESHOLD = 2;
---------------------------------------------------------------
do  -- Alpha update closures
	FlyoutButton.AlphaState = CPAPI.CreateFlagClosures({
		AlwaysShow    = 0x01;
		OnCooldown    = 0x02;
		OverlayActive = 0x04;
		MouseOver     = 0x08;
		ShowGrid      = 0x10;
		Flyout        = 0x20;
		ConfigShown   = 0x40;
		LockHighlight = 0x80;
	});

	FlyoutButton.AlphaEvents = {
		ACTIONBAR_SHOWGRID = { FlyoutButton.AlphaState.ShowGrid, true  };
		ACTIONBAR_HIDEGRID = { FlyoutButton.AlphaState.ShowGrid, false };
	};

	FlyoutButton.VisibilityState = CPAPI.CreateFlagClosures({
		NoBinding     = 0x01;
		Disabled	  = 0x02;
	});
end

function FlyoutButton:OnShowAll(showAll)
	self:UpdateAlpha(self.AlphaState.AlwaysShow, showAll)
end

function FlyoutButton:OnOverlayGlow(state)
	self:UpdateAlpha(self.AlphaState.OverlayActive, state)
end

function FlyoutButton:OnMouseMotionFocus()
	self:UpdateAlpha(self.AlphaState.MouseOver, true)
	self:SetIgnoreParentAlpha(not env('dynamicBarHUD'))
end

function FlyoutButton:OnMouseMotionClear()
	self:UpdateAlpha(self.AlphaState.MouseOver, false)
	self:SetIgnoreParentAlpha(false)
end

function FlyoutButton:OnSpellFlyout(enabled)
	self:UpdateAlpha(self.AlphaState.Flyout, enabled)
end

function FlyoutButton:OnConfigShown(shown)
	self:UpdateAlpha(self.AlphaState.ConfigShown, shown)
end

function FlyoutButton:LockHighlight()
	self:UpdateAlpha(self.AlphaState.LockHighlight, true)
	CPAPI.Index(self).LockHighlight(self)
end

function FlyoutButton:UnlockHighlight()
	self:UpdateAlpha(self.AlphaState.LockHighlight, false)
	CPAPI.Index(self).UnlockHighlight(self)
end

function FlyoutButton:OnEnabledChanged(enabled)
	self:UpdateVisibility(self.VisibilityState.Disabled, not enabled)
end

function FlyoutButton:OnAlphaEvent(event)
	local eventClosure = self.AlphaEvents[event];
	if eventClosure then
		self:UpdateAlpha(unpack(eventClosure))
	end
end

function FlyoutButton:OnLoad()
	env:RegisterCallback('Settings/clusterShowAll', self.OnShowAll, self)
	env:RegisterCallback('Settings/clusterShowFlyoutIcons', self.OnShowFlyoutIcons, self)
	env:RegisterCallback('OnLoadoutConfigShown', self.OnConfigShown, self)

	self:OnShowAll(env('clusterShowAll'))
	self:OnShowFlyoutIcons(env('clusterShowFlyoutIcons'))

	Mixin(self.cooldown, FlyoutCooldown):OnLoad()
	local flyoutArrow = self.FlyoutArrowContainer or self.FlyoutArrow or self.Arrow;
	if flyoutArrow then
		Mixin(flyoutArrow, FlyoutArrow)
	end

	self:HookScript('OnEnter', self.OnMouseMotionFocus)
	self:HookScript('OnLeave', self.OnMouseMotionClear)
	self:HookScript('OnEvent', self.OnAlphaEvent)
	for event in pairs(self.AlphaEvents) do
		self:RegisterEvent(event)
	end
end

local function cancelCooldownReveal(button)
	button.restrictedCooldown = nil
	if button.cooldownRevealTimer then
		button.cooldownRevealTimer:Cancel()
		button.cooldownRevealTimer = nil;
	end
end

local function updateCooldownDisplay(button, countdown, reveal)
	button.cooldown:SetReadableCountdown(countdown)
	local icons = not countdown and not not button.showFlyoutIcons
	if button.cooldownIconsShown ~= icons then
		button.cooldownIconsShown = icons
		button:ToggleHotkeys(icons)
	end
	local flag = button.AlphaState.OnCooldown;
	if flag(button.alpha, reveal) ~= button.alpha then
		button:UpdateAlpha(flag, reveal)
	end
end

function FlyoutButton:OnCooldownSet(cooldown, _, duration)
	cancelCooldownReveal(self)
	duration = CPAPI.Scrub(duration) or 0
	updateCooldownDisplay(self, duration > 0, duration > FLYOUT_COOLDOWN_THRESHOLD)
end

function FlyoutButton:OnDurationCooldownSet(cooldown, duration)
	if not duration:HasSecretValues() then
		cancelCooldownReveal(self)
		local show = duration:GetTotalDuration() > FLYOUT_COOLDOWN_THRESHOLD
		return updateCooldownDisplay(self, show, show)
	end
	-- Wait out the global cooldown when the duration cannot be compared in Lua.
	if not self.restrictedCooldown or self.revealAction ~= self._state_action or self.revealType ~= self._state_type then
		cancelCooldownReveal(self)
		self.restrictedCooldown = true
		self.revealAction, self.revealType = self._state_action, self._state_type
		updateCooldownDisplay(self, false, false)
		local timer
		timer = C_Timer.NewTimer(FLYOUT_COOLDOWN_THRESHOLD, function()
			if self.cooldownRevealTimer ~= timer then return end
			self.cooldownRevealTimer = nil
			local shown = cooldown:IsShown()
			if issecretvalue and issecretvalue(shown) then
				-- The native cooldown controls its own visibility. Its text and
				-- child plate follow it without inferring the hidden state in Lua.
				cooldown:SetReadableCountdown(true)
			elseif shown then
				updateCooldownDisplay(self, true, true)
			end
		end);
		self.cooldownRevealTimer = timer
	end
end

function FlyoutButton:OnCooldownClear()
	cancelCooldownReveal(self)
	updateCooldownDisplay(self, false, false)
end

-- A recharge may be the only timer while another charge remains usable.
-- Use the same skinned swipe and countdown as a normal secondary cooldown.
function FlyoutButton:PreferRecharge(normal)
	return not normal or (not normal:HasSecretValues() and normal:GetTotalDuration() <= FLYOUT_COOLDOWN_THRESHOLD)
end

function FlyoutButton:OnShowFlyoutIcons(enabled)
	self.showFlyoutIcons = enabled;
	local show = enabled and not self.cooldown.readableCountdown
	self.cooldownIconsShown = not not show
	self:ToggleHotkeys(show)
end

function FlyoutButton:SetAlpha(alpha, force)
	if force then return CPAPI.Index(self).SetAlpha(self, alpha) end
end

function FlyoutButton:UpdateAlpha(closure, state)
	self.alpha = closure(self.alpha, state);
	local fadeOut = self.alpha == 0;
	if fadeOut then
		self:FadeOut(0.25, self:GetAlpha())
	else
		self:FadeIn(0.25, self:GetAlpha())
	end
end

function FlyoutButton:UpdateVisibility(closure, state)
	self.shown = closure(self.shown, state);
	self:ToggleShown(self.shown == 0)
end

function FlyoutButton:GetEffectiveCombination(state)
	state = state or self:GetAttribute('state') or NOMOD
	local owner = db.Gamepad.Index.Modifier.Owner[self.id]
	if owner then state = env.ModComplement(state, owner) end
	-- SHIFT, CTRL and their combination have physical flyouts. ALT selects
	-- their alternate bank. Swap the active chord with that bank's base.
	local bank = state:sub(1, #ALT) == ALT and ALT or NOMOD
	local chord = bank .. self.mod
	return state == chord and bank or chord, self.id
end

function FlyoutButton:SetBindings(_, allBindings)
	local emulation = db.Gamepad.Index.Modifier.Owner[self.id];
	if emulation and env.IsModSubset(emulation, self.mod) then
		return self:UpdateVisibility(self.VisibilityState.NoBinding, true)
	end
	self.frontCooldownStates = wipe(self.frontCooldownStates or {})
	local front = self:GetParent().frontBindings
	for modifier in pairs(allBindings) do
		local chord = self:GetEffectiveCombination(modifier)
		local active = emulation and env.ModComplement(modifier, emulation) or modifier
		local binding = allBindings[chord]
		if binding and binding ~= '' then
			self.frontCooldownStates[modifier] = binding == allBindings[active] or (front and front[modifier] and front[modifier][binding])
		end
		self:RefreshBinding(modifier, binding)
	end
	self:UpdateVisibility(self.VisibilityState.NoBinding, false)
end

---------------------------------------------------------------
local MainButton = { OnCooldownClear = nop };
---------------------------------------------------------------

function MainButton:OnLoad()
	env:RegisterCallback('Settings/showMainIcons', self.ToggleHotkeys, self)
	env:RegisterCallback('Settings/dynamicBarHUD', function(button, enabled)
		if enabled then button:SetIgnoreParentAlpha(false) end
	end, self)
	self:ToggleHotkeys(env('showMainIcons'))

	self:HookScript('OnEnter', self.OnMouseMotionFocus)
	self:HookScript('OnLeave', self.OnMouseMotionClear)

	Mixin(self.cooldown, env.ProxyCooldown):OnLoad()
end

function MainButton:OnMouseMotionFocus()
	if self.mouseMotionTimeout then
		self.mouseMotionTimeout = self.mouseMotionTimeout:Cancel()
	end
	self:SetIgnoreParentAlpha(not env('dynamicBarHUD'))
end

function MainButton:OnMouseMotionClear()
	if self.mouseMotionTimeout then
		self.mouseMotionTimeout = self.mouseMotionTimeout:Cancel()
	end
	self.mouseMotionTimeout = C_Timer.NewTimer(5, function()
		self:SetIgnoreParentAlpha(false)
	end)
end

function MainButton:OnCooldownSet()
	self:Skin(false)
end

function MainButton:SetBindings(_, allBindings)
	local emulation = db.Gamepad.Index.Modifier.Owner[self.id];
	for modifier, binding in pairs(allBindings) do
		if not emulation then
			self:RefreshBinding(modifier, binding)
		else
			self:RefreshBinding(modifier, allBindings[env.ModComplement(modifier, emulation)])
		end
	end
end

function MainButton:ShouldOverrideActionBarBinding()
	return true;
end

function MainButton:GetOverrideBinding(modifier)
	return modifier..self.id;
end

---------------------------------------------------------------
local Button = Mixin({ SetNormalTexture = nop }, env.ProxyButton);
---------------------------------------------------------------

-- Index the live spell on slot changes (including paging and loadout swaps).
-- Notify only flyouts for that spell when its first/last front copy changes.
local function trackSpell(bar, spell, button, adding)
	local index = bar.cooldownSpells
	if not index then index = {}; bar.cooldownSpells = index end
	local entry = index[spell]
	if not entry then entry = {front=0, flyouts={}}; index[spell] = entry end
	if button.mod == NOMOD then
		local wasVisible = entry.front > 0
		entry.front = entry.front + (adding and 1 or -1)
		if wasVisible ~= (entry.front > 0) then
			for flyout in pairs(entry.flyouts) do
				flyout.frontSpellDuplicate = entry.front > 0
				if flyout.RefreshCooldown then flyout:RefreshCooldown() else flyout:UpdateAction(true) end
			end
		end
	else
		entry.flyouts[button] = adding or nil
		button.frontSpellDuplicate = adding and entry.front > 0 or nil
	end
	if entry.front == 0 and not next(entry.flyouts) then index[spell] = nil end
end

function Button:UpdateTrackedCooldownSpell()
	local spell = self.trackCooldownShown and CPAPI.Scrub(self:GetSpellId()) or nil
	local bar = self:GetParent()
	if spell == self.trackedSpell and (not spell or bar == self.trackedSpellBar) then return end
	if self.trackedSpell then trackSpell(self.trackedSpellBar, self.trackedSpell, self, false) end
	self.trackedSpell, self.trackedSpellBar = spell, spell and bar
	if spell then trackSpell(bar, spell, self, true) end
	return true
end

function Button:OnLoad(modifier, layoutData)
	env.ProxyButton.OnLoad(self)
	self:SetAttribute(CPAPI.SkipHotkeyRender, true)
	self:SetAttribute('id', self.id)
	self:SetAttribute('mod', modifier)

	self.CheckedTexture = self.CheckedTexture or self:GetCheckedTexture()
	self.PushedTexture  = self.PushedTexture  or self:GetPushedTexture()
	self.NormalTexture  = self.NormalTexture  or self:GetNormalTexture()
	self.HighlightTexture = self.HighlightTexture or self:GetHighlightTexture()

	self.mod = modifier;
	self.layoutData = layoutData;
	self:UpdateSkin()
	if ( layoutData.Level ) then
		self:SetFrameLevel(layoutData.Level)
	end

	Mixin(self, modifier == NOMOD and MainButton or FlyoutButton):OnLoad()
end

function Button:ToggleHotkeys(enabled)
	local hotkey1, hotkey2 = self.Hotkey1, self.Hotkey2;
	if hotkey1 then hotkey1:SetShown(enabled) end;
	if hotkey2 then hotkey2:SetShown(enabled) end;
end

function Button:ToggleShown(enabled)
	if CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion then
		self.trackCooldownShown = enabled
		self:UpdateTrackedCooldownSpell()
	end
	self:SetShown(enabled)
	self:SetAttribute(env.Attributes.Hidden, not enabled)
end

function Button:UpdateLocal(force)
	if self.Skin then
		self:Skin(force)
	end
end

function Button:UpdateSkin()
	self.UpdateLocal = Button.UpdateLocal;
	self.Skin = env.LIB.Skin.ClusterBar[self.mod] or nop; -- Skins.lua
	self:Skin(true)
end

function Button:GetOverlayColor()
	return env:GetColorRGBA('procColor')
end

function Button:ShowOverlayGlow()
	env.LIB.RoundGlow.ShowOverlayGlow(self)
end

function Button:HideOverlayGlow()
	env.LIB.RoundGlow.HideOverlayGlow(self)
end

---------------------------------------------------------------
CPClusterBar = CreateFromMixins(CPActionBar, env.MovableWidgetMixin);
---------------------------------------------------------------

function CPClusterBar:OnLoad()
	CPActionBar.OnLoad(self)

	env:RegisterSafeCallback('OnNewBindings', self.OnNewBindings, self)
	env:RegisterSafeCallback('Settings/clusterFullStateModifier', self.OnDriverChanged, self)
	db:RegisterSafeCallback('OnModifierChanged', self.OnDriverChanged, self)

	self:OnDriverChanged()
	self:RegisterPageResponse([[
		local newstate = ...;
		self:ChildUpdate('actionpage', newstate)
	]])
end

function CPClusterBar:SetProps(props)
	self:SetDynamicProps(props)
	self:UpdateClusters(props.children or {})
	CPActionBar.OnDriverChanged(self)
	CPActionBar.OnHierarchyChanged(self)
end

function CPClusterBar:OnPropsUpdated()
	self:SetProps(self.props)
end

function CPClusterBar:OnNewBindings(bindings)
	if not env:IsActive(self) then return end;
	self:IndexFrontBindings(self.props and self.props.children, bindings)
	for buttonID, set in pairs(bindings) do
		env:Map(CLUSTER_HANDLE, buttonID, function(cluster)
			if ( cluster:GetParent() == self ) then
				cluster:SetBindings(set)
			end
		end)
	end
	self:RunAttribute(env.Attributes.OnPage, self:GetAttribute('actionpage'))
	self:RunDriver('modifier')
end

function CPClusterBar:OnDriverChanged()
	local driver = env('clusterFullStateModifier') and env.Const.Cluster.ModDriver
		or db('Gamepad/Index/Modifier/Driver');
	self:RegisterModifierDriver(db('Gamepad/Index/Modifier/LayeredDriver')..driver, [[
		self:SetAttribute('state', newstate)
		control:ChildUpdate('state', newstate)
		cursor::OwnerChanged(self:GetName())
	]], db.Layers:GetActiveLayer())
end

-- Rebuilt only when the layout or bindings change. Cooldown events use
-- the resolved state flag and never scan the other buttons.
function CPClusterBar:IndexFrontBindings(clusters, bindings)
	local front = {}
	for id in pairs(clusters or {}) do
		local set = bindings and bindings[id]
		local owner = db.Gamepad.Index.Modifier.Owner[id]
		for state in pairs(set or {}) do
			local binding = set[owner and env.ModComplement(state, owner) or state]
			if binding and binding ~= '' then
				front[state] = front[state] or {}
				front[state][binding] = true
			end
		end
	end
	self.frontBindings = front
end

function CPClusterBar:UpdateClusters(clusters)
	self:OnRelease()
	self:IndexFrontBindings(clusters, env.Manager:GetBindings())
	for buttonID, props in pairs(clusters) do
		local cluster = env:Acquire(CLUSTER_HANDLE, buttonID, self)
		if ( cluster:GetParent() ~= self ) then
			cluster:SetParent(self)
		end
		cluster:Show()
		cluster:SetProps(props)
	end
end

function CPClusterBar:OnRelease()
	self:UnregisterVisibilityDriver()
	env:Map(CLUSTER_HANDLE, nil, function(cluster)
		if ( cluster:GetParent() == self ) then
			env:Release(cluster)
		end
	end)
end

function CPClusterBar:GetSnapSize()
	return env.Const.Cluster.SnapPixels * 4;
end

---------------------------------------------------------------
-- Cluster bar factory
---------------------------------------------------------------

env:AddFactory(CLUSTER_BAR, function(id)
	local frame = CreateFrame('Frame', env.MakeID('ConsolePortBar%s', id), env.Manager, 'CPClusterBar')
	frame:OnLoad()
	return frame;
end, env.Interface.Cluster)

env:AddFactory(CLUSTER_HANDLE, function(id, parent)
	local buttons = {};
	local cluster = CPAPI.Proxy({buttons = buttons}, CPAPI.Proxy(buttons, Cluster))

	for modifier, layoutData in pairs(ClusterLayout) do
		local name = env.MakeID('CPB_%s_%s', id, modifier)
		local button = env:Acquire(CLUSTER_BUTTON, name, id, modifier, parent, layoutData)
		cluster.buttons[modifier] = button;
	end
	cluster:OnLoad(id, parent)
	return cluster;
end, env.Interface.ClusterHandle)

env:AddFactory(CLUSTER_BUTTON, function(id, buttonID, modifier, parent, layoutData)
	local button = Mixin(env.LAB:CreateButton(buttonID, id, parent, env.Button:GetConfig()), Button)
	env.LIB.SkinUtility.PreventSkinning(button)
	for i, hotkeyData in ipairs(layoutData.Hotkey) do
		local hotkeyID = env.MakeID('%s_%s_%d', id, modifier, i)
		local hotkey = Mixin(CreateFrame('Frame', hotkeyID, button), env.ProxyHotkey)
		hotkey.icon = hotkey:CreateTexture(nil, 'OVERLAY', nil, 7)
		hotkey.icon:SetAllPoints()
		hotkey:OnLoad(buttonID, unpack(hotkeyData))
		button['Hotkey'..i] = hotkey;
	end
	if ( layoutData.Shadow ) then
		button.Shadow = env:Acquire(CLUSTER_SHADOW, buttonID, parent, button, layoutData.Shadow)
	end
	button:OnLoad(modifier, layoutData)
	return button;
end)

env:AddFactory(CLUSTER_SHADOW, function(_, parent, owner, layoutData)
	local shadow = Mixin(parent:CreateTexture(nil, 'BACKGROUND', nil, 7), Shadow)
	shadow:OnLoad(owner, unpack(layoutData))
	return shadow;
end)

env:RegisterCallbacks(function(self)
	local style = self.Const.Cluster.BorderStyle[self('clusterBorderStyle')];
	for key, texture in pairs(style) do
		self.Const.Cluster.AdjustTextures[NOMOD][key] = texture;
	end
	self:Map(CLUSTER_HANDLE, nil, function(cluster)
		cluster:GetMainButton():Skin(true)
	end)
end, env, 'OnDataLoaded', 'Settings/clusterBorderStyle')
