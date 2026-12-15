---------------------------------------------------------------
-- Nudge controller
---------------------------------------------------------------
-- Nudges the cursor position using a combination of a modifier
-- and the directional pad.

local env, db = CPAPI.GetEnv(...);
local Nudge, Node, Lerp, sqrt, band =
	CPAPI.CreateEventHandler({'Frame', '$parentNudgeHandler', env.Cursor}, {
		'PLAYER_REGEN_DISABLED';
		'PLAYER_REGEN_ENABLED';
	}),
	LibStub('ConsolePortNode'),
	FrameDeltaLerp, sqrt, bit.band;

---------------------------------------------------------------
-- Controls
---------------------------------------------------------------
Nudge.Predicates = {
	SHIFT = IsShiftKeyDown;
	CTRL  = IsControlKeyDown;
	ALT   = IsAltKeyDown;
};

Nudge.Direction = {
	PADDUP    = 0x01;
	PADDRIGHT = 0x02;
	PADDDOWN  = 0x04;
	PADDLEFT  = 0x08;
};

Nudge.Flags = CPAPI.CreateFlagClosures(Nudge.Direction);

---------------------------------------------------------------
-- Initialization
---------------------------------------------------------------
function Nudge:OnDataLoaded()
	Mixin(self, Vector2DMixin)
	CPAPI.Start(self, true)
	self:OnVariablesChanged()
	self:OnHide()
	self:Hide()
	self:SetShown(not InCombatLockdown())
	return CPAPI.BurnAfterReading;
end

function Nudge:OnVariablesChanged()
	local modifier = db('UImodifierNudge');
	local criteria, isActive = {}, false;
	for modID, func in pairs(self.Predicates) do
		if ( modID == modifier ) then
			isActive = true;
			tinsert(criteria, 1, func);
		else
			tinsert(criteria, func);
		end
	end

	self.IsEnabled = CPAPI.Static(db('UImodifierCommands') ~= modifier);
	self.IsActive  = isActive and GenerateClosure(function(mod1, mod2, mod3)
		return mod1() and not mod2() and not mod3();
	end, unpack(criteria)) or CPAPI.Static(false);
end

db:RegisterCallbacks(Nudge.OnVariablesChanged, Nudge,
	'Settings/UImodifierCommands',
	'Settings/UImodifierNudge'
);

---------------------------------------------------------------
-- Handlers
---------------------------------------------------------------
function Nudge:OnShow()
	if self:IsEnabled() then
		self:RegisterEvent('MODIFIER_STATE_CHANGED')
	end
end

function Nudge:OnHide()
	self:ClearNudgeAnchor()
	self:UnregisterEvent('MODIFIER_STATE_CHANGED')
	self:EnableGamePadButton(false)
	self:Reset()
end

function Nudge:ClearNudgeAnchor()
	local cursor = env.Cursor
	local _, forced = cursor:GetCustomAnchor()
	if forced then
		cursor:SetCustomAnchor(nil)
		if not InCombatLockdown() and cursor:IsVisible() then cursor:RefreshAnchor() end
	end
end

function Nudge:IsAnyButtonDown()
	return self.input ~= 0;
end

function Nudge:OnGamePadButtonDown(button)
	if (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and db.Gamepad.IsPointerClickChord and db.Gamepad:IsPointerClickChord(button) then
		return CPPropagationMixin.SetPropagation(self, true)
	end
	local closure = self.Flags[button];
	if not closure then return CPPropagationMixin.SetPropagation(self, true) end;
	self:UpdateInput(closure, true);
	self:SetScript('OnUpdate', self.UpdatePosition)
	CPPropagationMixin.SetPropagation(self, false)
end

function Nudge:OnGamePadButtonUp(button)
	local closure = self.Flags[button];
	if not closure then return end;
	self:UpdateInput(closure, false)
	if not self:IsAnyButtonDown() then
		self:Reset()
	end
end

function Nudge:Reset()
	self.input = 0;
	self:SetXY(0, 0)
	self:SetScript('OnUpdate', nil)
end

function Nudge:OnBindingCatcherShown(isCatcherShown)
	self.catcherShown = isCatcherShown
	self:SetShown(not isCatcherShown and not InCombatLockdown())
end

db:RegisterCallback('OnBindingCatcherShown', Nudge.OnBindingCatcherShown, Nudge)

---------------------------------------------------------------
-- Movement
---------------------------------------------------------------
function Nudge:UpdateInput(direction, isDown)
	self.input = direction(self.input, isDown);
end

function Nudge:UpdatePosition(elapsed)
	local cursor = env.Cursor;
	if self:IsAnyButtonDown() and cursor:IsVisible() then
		local nX, nY = self:GetDirectionVector(self.input)
		nX = Lerp(self.x, nX, .075);
		nY = Lerp(self.y, nY, .075);
		self:SetXY(nX, nY)

		local delta = self:GetDelta() * 60 * math.min(elapsed, .05)
		local cX, cY = Node.GetCenter(cursor)
		if not cX or not cY then return end
		local tX, tY = cX + (nX * delta), cY + (nY * delta);

		local customAnchor, forceAnchor = cursor:GetCustomAnchor()
		if not customAnchor or not forceAnchor then
			customAnchor = {'CENTER', UIParent, 'BOTTOMLEFT', tX, tY};
		else
			customAnchor[4], customAnchor[5] = tX, tY;
		end
		cursor:SetCustomAnchor(customAnchor, true)
	end
end

function Nudge:GetDelta()
	local x, y = UIParent:GetSize()
	return sqrt(x * y) * 0.0025;
end

function Nudge:GetDirectionVector(i)
	local d = self.Direction;
	local x = (band(i, d.PADDRIGHT) > 0 and 1 or 0) - (band(i, d.PADDLEFT) > 0 and 1 or 0)
	local y = (band(i, d.PADDUP)    > 0 and 1 or 0) - (band(i, d.PADDDOWN) > 0 and 1 or 0)
	return x, y;
end

function Nudge:MODIFIER_STATE_CHANGED()
	local isActive = self.IsActive()
	self:EnableGamePadButton(isActive)

	if isActive then return end;

	local cursor = env.Cursor;
	self:Reset()
	local _, forced = cursor:GetCustomAnchor()
	if not forced then return end;
	if InCombatLockdown() then
		cursor:SetCustomAnchor(nil)
		return
	end

	local cX, cY = Node.GetCenter(cursor)
	cursor:ScanUI()
	cursor:SetCustomAnchor(nil)

	local target = Node.NavigateToArbitraryCandidate(nil, nil, cX, cY, true)
	if target then
		cursor:SetCurrent(target)
		cursor:SelectAndPosition(cursor:GetSelectParams(target, true, true))
	end
end

db:RegisterCallback('OnControllerDisconnected', function()
	if Nudge.input ~= nil then
		Nudge:ClearNudgeAnchor()
		Nudge:Reset()
	end
end)

Nudge.PLAYER_REGEN_DISABLED = Nudge.Hide;
function Nudge:PLAYER_REGEN_ENABLED()
	self:SetShown(not self.catcherShown)
end