local env, db = CPAPI.GetEnv(...)
local FadeIn, FadeOut = db.Alpha.FadeIn, db.Alpha.FadeOut;
---------------------------------------------------------------
CPPetRingButton = Mixin({
---------------------------------------------------------------
	ActiveIconVertex   = CreateColor(1.0, 1.0, 1.0);
	InactiveIconVertex = CreateColor(0.4, 0.4, 0.4);
	CornerVertexOffset = {
		[UPPER_LEFT_VERTEX]  = { -10, -4 };
		[UPPER_RIGHT_VERTEX] = {  10, -4 };
		[LOWER_LEFT_VERTEX]  = {   0, -4 };
		[LOWER_RIGHT_VERTEX] = {   0, -4 };
	};
}, CPActionButtonMixin);
---------------------------------------------------------------

local function OnCooldownDone(self)
	local button = self:GetParent()
	button.onCooldown = nil;
	button:SetChecked(false)
	if not button:GetParent():IsOpaque() then
		FadeOut(button, 0.1, button:GetAlpha(), 0)
	end
end

function CPPetRingButton:Init(i)
	self.textureRotation = 0
	self:SetAttribute('action', i)

	local name = self:GetName()
	self.cooldown       = self.cooldown or _G[name..'Cooldown'];
	self.AutoCastable   = self.AutoCastable or _G[name..'AutoCastable']
	self.Shine          = self.Shine or _G[name..'Shine']
	self.NormalTexture  = self.NormalTexture or _G[name..'NormalTexture']
	self.NormalTexture2 = _G[name..'NormalTexture2'] or self.NormalTexture

	if self.SlotBackground then
		self.SlotBackground:SetTexture(nil)
		self.SlotBackground:ClearAllPoints()
		self.SlotBackground:Hide()
	end

	self.Flash:SetMask('Interface\\Minimap\\UI-Minimap-Background')
	self.Flash:SetAlpha(0.25)

	self.HotKey:SetAlpha(0)

	if self.IconMask then
		self.icon:RemoveMaskTexture(self.IconMask)
	end
	-- Each icon now occupies its own rectangular cell.
	self.icon:SetRotation(self.textureRotation)
	self.icon:SetAllPoints()

	if self.AutoCastable then
		self.AutoCastable:SetRotation(self.textureRotation)
		self.AutoCastable:Hide()
	elseif self.AutoCastOverlay then
		if self.AutoCastOverlay.Shine then
			self.AutoCastOverlay.Shine:SetRotation(self.textureRotation)
		end
		self.AutoCastOverlay.Corners:SetRotation(self.textureRotation)
		for vertexIndex, offset in pairs(self.CornerVertexOffset) do
			self.AutoCastOverlay.Corners:SetVertexOffset(vertexIndex, unpack(offset))
		end
	end

	self.NormalTexture:SetTexture(nil)
	self.NormalTexture:ClearAllPoints()
	self.NormalTexture:SetPoint('CENTER', 0, 0)

	self.NormalTexture2:SetTexture(nil)
	self.NormalTexture2:ClearAllPoints()
	self.NormalTexture2:SetPoint('CENTER', 0, 0)

	self.PushedTexture    = self:GetPushedTexture()
	self.HighlightTexture = self:GetHighlightTexture()
	self.CheckedTexture   = self:GetCheckedTexture()

	self.PushedTexture:SetColorTexture(1,1,1,.25)
	self.HighlightTexture:SetColorTexture(1,1,1,.2)
	self.CheckedTexture:SetColorTexture(1,.85,.2,.3)
	for _,overlay in ipairs({self.PushedTexture,self.HighlightTexture,self.CheckedTexture}) do
		overlay:ClearAllPoints()
		overlay:SetAllPoints(self)
	end

	self.cooldown:SetDrawSwipe(false)
	self.cooldown:SetDrawBling(false)
	self.cooldown:SetHideCountdownNumbers(false)
	self.cooldown:SetScript('OnCooldownDone', OnCooldownDone)
end

function CPPetRingButton:OnEnter()
	self:GetParent():UpdateFade()
	if not self.tooltipName then return end;
	local uber = GetCVarBool('UberTooltips')
	if not uber then
		GameTooltip:SetOwner(self, 'ANCHOR_RIGHT')
		local bindingText = GetBindingText(GetBindingKey('BONUSACTIONBUTTON'..self:GetID()))
		if ( bindingText and bindingText ~= '' ) then
			GameTooltip:SetText(self.tooltipName..NORMAL_FONT_COLOR_CODE..' ('..bindingText..')'..FONT_COLOR_CODE_CLOSE, 1.0, 1.0, 1.0)
		else
			GameTooltip:SetText(self.tooltipName, 1.0, 1.0, 1.0)
		end
		GameTooltip:Show()
		self.UpdateTooltip = nil;
	else
		GameTooltip_SetDefaultAnchor(GameTooltip, self)
		if ( GameTooltip:SetPetAction(self:GetID()) ) then
			self.UpdateTooltip = self.OnEnter;
		else
			self.UpdateTooltip = nil;
		end
	end
end

function CPPetRingButton:OnLeave()
	self:GetParent():UpdateFade()
end

function CPPetRingButton:StartFlash()
	self.flashing  = true;
	self.flashtime = 0;
end

function CPPetRingButton:StopFlash()
	self.flashing = false;
	self.Flash:Hide()
end

function CPPetRingButton:OnSizeChanged(width, height)
	local normalX, normalY = width * (46/32), height * (46/32);
	-- The pushed overlay follows the rectangular button anchors.
	self.NormalTexture:SetSize(normalX, normalY)
	self.NormalTexture2:SetSize(normalX, normalY)
end

function CPPetRingButton:Update()
	local i = self:GetID()
	local name, texture, isToken, isActive, autoCastAllowed, autoCastEnabled = GetPetActionInfo(i)
	if ( not isToken ) then
		self:SetIcon(texture)
		self.tooltipName = name;
	else
		self:SetIcon(_G[texture])
		self.tooltipName = _G[name];
	end
	if ( isActive ) then
		if ( IsPetAttackAction(i) ) then
			self:StartFlash()
			-- the checked texture looks a little confusing at full alpha (looks like you have an extra ability selected)
			self:GetCheckedTexture():SetAlpha(0.5)
		else
			self:StopFlash()
			self:GetCheckedTexture():SetAlpha(1.0)
		end
		self:SetChecked(true)
	else
		self:StopFlash()
		self:SetChecked(false)
	end
	if ( autoCastEnabled ) then
		CPAPI.AutoCastStart(self, autoCastAllowed, CPAPI.GetClassColor())
	else
		CPAPI.AutoCastStop(self, autoCastAllowed)
	end
	if ( texture ) then
		local color = GetPetActionSlotUsable(i) and self.ActiveIconVertex or self.InactiveIconVertex;
		self.icon:SetVertexColor(color:GetRGB())
	end
	self:UpdateCooldown()
end

function CPPetRingButton:UpdateCooldown(time) time = time or GetTime();
	local start, duration, enable = GetPetActionCooldown(self:GetID())
	CooldownFrame_Set(self.cooldown, start, duration, enable)
	if (time < start + duration) then
		self.onCooldown = true;
		self:SetChecked(true)
		FadeIn(self, 0.1, self:GetAlpha(), 1)
	end
	if GameTooltip:IsOwned(self) then
		self:OnEnter()
	end
end

---------------------------------------------------------------
CPPetRingPower = {};
---------------------------------------------------------------
local SQRT2 = 2 ^ 0.5;
local PI    = math.pi;
local HALF  = PI / 2;

function CPPetRingPower:SetFillTexture(texture)
	self.Fill:SetTexture(texture)
	local width, height = self:GetSize()
	local maskSize = math.max(width, height) * SQRT2;
	self.HalfMask:SetSize(maskSize, maskSize)
	self.FillMask:SetSize(maskSize, maskSize)
end

function CPPetRingPower:SetHalfRotation(rotation)
	self.HalfMask:SetRotation(rotation)
end

function CPPetRingPower:SetFillColor(r, g, b, a)
	self.Fill:SetVertexColor(r, g, b, a or 1)
end

function CPPetRingPower:SetValue(rotation)
	self.FillMask:SetRotation(rotation)
end

---------------------------------------------------------------
CPPetRing = Mixin({
---------------------------------------------------------------
	Events  = {
		'PET_BAR_UPDATE_COOLDOWN';
		'PET_BAR_UPDATE';
		'PET_SPECIALIZATION_CHANGED';
		'PLAYER_CONTROL_GAINED';
		'PLAYER_CONTROL_LOST';
		'PLAYER_FARSIGHT_FOCUS_CHANGED';
	};
	PetEvents = {
		'UNIT_AURA';
		'UNIT_FLAGS';
		'UNIT_PORTRAIT_UPDATE';
	};
	PlayerEvents = {
		'UNIT_PET';
	};
}, env.ConfigurableWidgetMixin);

function CPPetRing:OnLoad()
	for _, event in ipairs(self.Events) do
		pcall(self.RegisterEvent, self, event)
	end
	for _, event in ipairs(self.PetEvents) do
		pcall(self.RegisterUnitEvent, self, event, 'pet')
	end
	for _, event in ipairs(self.PlayerEvents) do
		pcall(self.RegisterUnitEvent, self, event, 'player')
	end

	for i, button in ipairs(self.Buttons) do
		button:Init(i)
	end

	self.Power:SetFillTexture(env.Const.Cluster.BorderStyle.Large.HighlightTexture)
	self.Health:SetFillTexture(env.Const.Cluster.BorderStyle.Large.HighlightTexture)

	self.Health:SetHalfRotation(HALF)
	self.Power:SetHalfRotation(-HALF)

	self:UpdatePowerType()
	self.Health:SetFillColor(0, 1, 0, 1)

	env:RegisterCallback('OnLoadoutConfigShown', self.OnLoadoutConfigShown, self)
	env:RegisterCallbacks(self.OnVariableChanged, self,
		'Settings/clusterBorderStyle',
		'Settings/borderColor'
	);
end

function CPPetRing:SetProps(props)
	self:SetDynamicProps(props)

	self.Ring:Hide() -- circular backdrop only; portrait, health and power remain on the unit button
	env:DockContext(self,80)
	for i,button in ipairs(self.Buttons) do env:DockContext(button,80+i) end
	local showStatus = props.status;
	local hri = showStatus and -4 or 0;
	self:SetHitRectInsets(hri, hri, hri, hri)
	self.Power:SetShown(showStatus)
	self.Health:SetShown(showStatus)
	self.Background:SetShown(showStatus)
	self.Center.Separator:SetShown(showStatus)
	self.Center.OuterBorder:SetShown(showStatus)
	self:SetScript('OnUpdate', showStatus and self.OnUpdate or nil)

	db.Layers:RegisterStateDriver(self, 'visibility', env.ConvertDriver(
		(not props.vehicle and '[vehicleui] hide; ' or '') .. props.visibility));

	self:Update()
	self:UpdateCooldowns()
	self:OnVariableChanged()
	self:FadeIn()
	self:FadeOut()
end

function CPPetRing:OnPropsUpdated()
	self:FadeIn()
	self:SetProps(self.props)
end

function CPPetRing:OnVariableChanged()
	local style = env.Const.Cluster.BorderStyle[env('clusterBorderStyle')];
	self.Center.InnerBorder:SetTexture(style.NormalTexture)
	self.Center.OuterBorder:SetTexture(env.Const.Cluster.BorderStyle.Large.NormalTexture)

	local color = env:GetColor('borderColor')
	self.Center.InnerBorder:SetVertexColor(color:GetRGBA())
	self.Center.OuterBorder:SetVertexColor(color:GetRGBA())
end

function CPPetRing:OnShow()
	self:UNIT_PORTRAIT_UPDATE()
	FadeIn(self, 0.2, 0, 1)
end

function CPPetRing:OnEnter()
	UnitFrame_UpdateTooltip(self)
	self:UpdateFade()
end

function CPPetRing:OnLeave()
	self.UpdateTooltip = nil;
	GameTooltip:Hide()
	self:FadeOut()
end

function CPPetRing:OnEvent(event, ...)
	if self[event] then
		return self[event](self, ...)
	end
	self:Update()
end

do local UnitExists = UnitExists;
	function CPPetRing:OnUpdate(elapsed)
		self.elapsed = (self.elapsed or 0) + elapsed;
		if self.elapsed > 0.1 then
			self.elapsed = 0;
			return;
		end
		local unit, powerType = self.unit, self.powerType;
		if not UnitExists(unit) then return end;
		self:UpdateHealth(unit)
		if not powerType then return end;
		self:UpdatePower(unit, powerType)
	end
end

if CPAPI.IsModernVersion then
	local UnitHealthPercent, UnitPowerPercent = UnitHealthPercent, UnitPowerPercent;

	local healthCurve = C_CurveUtil.CreateCurve();
	healthCurve:SetType(Enum.LuaCurveType.Linear);
	healthCurve:AddPoint(0.0, PI + HALF);
	healthCurve:AddPoint(1.0, HALF);

	local powerCurve = C_CurveUtil.CreateCurve();
	powerCurve:SetType(Enum.LuaCurveType.Linear);
	powerCurve:AddPoint(0.0, -PI - HALF);
	powerCurve:AddPoint(1.0, -HALF);

	function CPPetRing:UpdateHealth(unit)
		local usePredicted = false;
		local health = UnitHealthPercent(unit, usePredicted, healthCurve)
		self.Health:SetValue(health)
	end

	function CPPetRing:UpdatePower(unit, powerType)
		local unmodified = false;
		local power = UnitPowerPercent(unit, powerType, unmodified, powerCurve)
		self.Power:SetValue(power)
	end
else
	local UnitHealth, UnitHealthMax = UnitHealth, UnitHealthMax;
	local UnitPower,  UnitPowerMax  = UnitPower, UnitPowerMax;

	function CPPetRing:UpdateHealth(unit)
		local health = UnitHealth(unit) / UnitHealthMax(unit);
		if ( self.health ~= health ) then
			self.health = health;
			self.Health:SetValue(HALF + PI * (1 - health))
		end
	end

	function CPPetRing:UpdatePower(unit, powerType)
		local maxPower = UnitPowerMax(unit, powerType)
		local curPower = UnitPower(unit, powerType);
		local power = maxPower > 0 and curPower / maxPower or 1;
		if ( self.power ~= power ) then
			self.power = power;
			self.Power:SetValue(-HALF - PI * (1 - power))
		end
	end
end

function CPPetRing:OnRelease()
	UnregisterStateDriver(self, 'visibility')
end

---------------------------------------------------------------
-- Events
---------------------------------------------------------------
function CPPetRing:Update()
	for _, button in ipairs(self.Buttons) do
		button:Update()
	end
end

function CPPetRing:UpdateCooldowns()
	local time = GetTime()
	for _, button in ipairs(self.Buttons) do
		button:UpdateCooldown(time)
	end
end

function CPPetRing:UpdatePowerType()
	local powerType = UnitPowerType(self.unit)
	if not powerType then return end;

	local powerColor = PowerBarColor[powerType];
	self.powerType = powerType;
	self.Power:SetFillColor(powerColor.r, powerColor.g, powerColor.b, 1)
end

function CPPetRing:UNIT_PORTRAIT_UPDATE()
	SetPortraitTexture(self.Center.Portrait, 'pet')
end

function CPPetRing:PET_BAR_UPDATE_COOLDOWN()
	self:UpdateCooldowns()
end

function CPPetRing:UNIT_PET()
	self:UNIT_PORTRAIT_UPDATE()
	self:Update()
	self:UpdatePowerType()
end

---------------------------------------------------------------
-- Display
---------------------------------------------------------------
function CPPetRing:FadeIn()
	for _, button in ipairs(self.Buttons) do
		FadeIn(button, 0.2, button:GetAlpha(), 1)
	end
	FadeIn(self.Ring, 0.2, self.Ring:GetAlpha(), 1)
	self.isOpaque = true;
end

function CPPetRing:FadeOut()
	if not self.props.fade then return end;
	for _, button in ipairs(self.Buttons) do
		if not button.onCooldown then
			FadeOut(button, 0.2, button:GetAlpha(), 0)
		end
	end
	FadeOut(self.Ring, 0.2, self.Ring:GetAlpha(), 0)
	self.isOpaque = false;
end

function CPPetRing:IsOpaque()
	return self.isOpaque;
end

function CPPetRing:UpdateFade()
	local isMouseOver = self:IsMouseMotionFocus()
	if isMouseOver then return self:FadeIn() end;
	for _, button in ipairs(self.Buttons) do
		if button:IsMouseMotionFocus() then
			return self:FadeIn()
		end
	end
	self:FadeOut()
end

function CPPetRing:OnLoadoutConfigShown(show)
	if show then
		self:FadeIn()
	else
		self:FadeOut()
	end
end

---------------------------------------------------------------
-- Factory
---------------------------------------------------------------
env:AddFactory('Petring', function(id)
	local name = ConsolePortBarPetRing and env.MakeID('ConsolePortBarPetRing%s', id) or 'ConsolePortBarPetRing';
	return CreateFrame('Button', name, env.Manager, 'CPPetRing')
end, env.Interface.Petring)