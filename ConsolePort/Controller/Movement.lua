---------------------------------------------------------------
-- Movement
---------------------------------------------------------------
-- Handles movement settings and conditionals.

local _, db = ...;
local Movement = db:Register('Movement', CPAPI.CreateEventHandler({'Frame', '$parentMovementHandler', ConsolePort, 'SecureHandlerAttributeTemplate'}, {
	'UNIT_ENTERING_VEHICLE';
	'UNIT_EXITING_VEHICLE';
	'UNIT_SPELLCAST_CHANNEL_START';
	'UNIT_SPELLCAST_CHANNEL_STOP';
	'UNIT_SPELLCAST_EMPOWER_START';
	'UNIT_SPELLCAST_EMPOWER_STOP';
	'UNIT_SPELLCAST_START';
	'UNIT_SPELLCAST_STOP';
}, {
	Proxy = {
		AnalogMovement    = db.Data.Cvar('GamePadAnalogMovement');
		StrafeAngleTravel = db.Data.Cvar('GamePadFaceMovementMaxAngle');
		StrafeAngleCombat = db.Data.Cvar('GamePadFaceMovementMaxAngleCombat');
		RunWalkThreshold  = db.Data.Cvar('GamePadRunThreshold');
		TurnWithCamera    = db.Data.Cvar('GamePadTurnWithCamera');
	};
	Attributes = {
		Travel = 'strafetravel';
		Combat = 'strafecombat';
	};
}));

---------------------------------------------------------------
-- Data loading
---------------------------------------------------------------
function Movement:OnDataLoaded()
	self:UpdateAnalogMovement()
	self:UpdateStrafeAngleTravel()
	self:UpdateStrafeAngleCombat()
	self:UpdateStrafeAngleJump()
	self:UpdateRunWalkThreshold()
	self:UpdateTurnWithCamera()
	self:UpdateConditionals()
	self:UnregisterAllEvents()
	CPAPI.RegisterFrameForUnitEvents(self, self.Events, 'player')
	self:RegisterEvent('PLAYER_REGEN_DISABLED')
	self:RegisterEvent('PLAYER_REGEN_ENABLED')
	if CPAPI.IsModernVersion and UnitInVehicle and UnitInVehicleControlSeat and UnitCastingInfo and UnitChannelInfo then
		self:RegisterEvent('PLAYER_ENTERING_WORLD')
	end
	return CPAPI.BurnAfterReading;
end

---------------------------------------------------------------
-- Proxy updates
---------------------------------------------------------------
function Movement:UpdateAnalogMovement()
	self.Proxy.AnalogMovement:Set(db('mvmtAnalog'))
end

function Movement:UpdateStrafeAngleTravel(value)
	self.Proxy.StrafeAngleTravel:Set(value or db('mvmtStrafeAngleTravel'))
end

function Movement:UpdateStrafeAngleCombat(value)
	self.Proxy.StrafeAngleCombat:Set(value or db('mvmtStrafeAngleCombat'))
end

function Movement:UpdateRunWalkThreshold(value)
	self.Proxy.RunWalkThreshold:Set(value or db('mvmtRunThreshold'))
end

-- Out of combat is not a cvar value; it resolves to always or never
-- depending on combat state, and is re-evaluated on combat changes.
local TURN_NEVER, TURN_ALWAYS, TURN_OUT_OF_COMBAT = 0, 2, 3;

function Movement:GetTurnWithCameraValue(value)
	value = value or db('mvmtTurnWithCamera')
	if ( value == TURN_OUT_OF_COMBAT ) then
		return InCombatLockdown() and TURN_NEVER or TURN_ALWAYS;
	end
	return value;
end

function Movement:UpdateTurnWithCamera(value)
	local turning = self.fmVehicleOverride or self.fmSpellOverride
	self.Proxy.TurnWithCamera:Set(turning and TURN_ALWAYS or self:GetTurnWithCameraValue(value))
end

function Movement:PLAYER_REGEN_DISABLED()
	if ( self.fmSpellOverride ~= nil or self.fmVehicleOverride ~= nil ) then return end;
	if ( db('mvmtTurnWithCamera') == TURN_OUT_OF_COMBAT ) then
		self:UpdateTurnWithCamera()
	end
end

Movement.PLAYER_REGEN_ENABLED = Movement.PLAYER_REGEN_DISABLED;

db:RegisterCallback('Settings/mvmtAnalog',            Movement.UpdateAnalogMovement,    Movement)
db:RegisterCallback('Settings/mvmtStrafeAngleTravel', Movement.UpdateStrafeAngleTravel, Movement)
db:RegisterCallback('Settings/mvmtStrafeAngleCombat', Movement.UpdateStrafeAngleCombat, Movement)
db:RegisterCallback('Settings/mvmtRunThreshold',      Movement.UpdateRunWalkThreshold,  Movement)
db:RegisterCallback('Settings/mvmtTurnWithCamera',    Movement.UpdateTurnWithCamera,    Movement)

---------------------------------------------------------------
-- Conditionals
---------------------------------------------------------------
function Movement:UpdateConditionals()
	local strafeAngleTravelMacro = db('mvmtStrafeAngleTravelMacro')
	local strafeAngleCombatMacro = db('mvmtStrafeAngleCombatMacro')
	if strafeAngleTravelMacro then
		RegisterAttributeDriver(self, self.Attributes.Travel, strafeAngleTravelMacro)
	else
		UnregisterAttributeDriver(self, self.Attributes.Travel)
	end
	if strafeAngleCombatMacro then
		RegisterAttributeDriver(self, self.Attributes.Combat, strafeAngleCombatMacro)
	else
		UnregisterAttributeDriver(self, self.Attributes.Combat)
	end
end

db:RegisterSafeCallback('Settings/mvmtStrafeAngleTravelMacro', Movement.UpdateConditionals, Movement)
db:RegisterSafeCallback('Settings/mvmtStrafeAngleCombatMacro', Movement.UpdateConditionals, Movement)

function Movement:OnAttributeChanged(attribute, value)
	value = tonumber(value)
	if ( attribute == self.Attributes.Travel ) then
		return self:UpdateStrafeAngleTravel(value)
	elseif ( attribute == self.Attributes.Combat ) then
		return self:UpdateStrafeAngleCombat(value)
	end
end

Movement:HookScript('OnAttributeChanged', Movement.OnAttributeChanged)

---------------------------------------------------------------
-- Overrides
---------------------------------------------------------------

function Movement:UpdateStrafeAngleJump()
	self.enableStrafeAngleJump = db('mvmtStrafeAngleJumpEnable')
	if self.strafeAngleJumpTicker then
		self.strafeAngleJumpTicker:Cancel()
		self.strafeAngleJumpTicker = nil;
		if not self.enableStrafeAngleJump then
			self:UpdateStrafeAngleTravel(tonumber(self:GetAttribute(self.Attributes.Travel)))
			self:UpdateStrafeAngleCombat(tonumber(self:GetAttribute(self.Attributes.Combat)))
		end
	end
	-- Setup the jump hook
	if not self.enableStrafeAngleJump or self.strafeAngleJumpStart then return end;
	function self.strafeAngleJumpStop(ticker)
		if self.strafeAngleJumpTicker ~= ticker or IsFalling('player') then return end;
		self.strafeAngleJumpTicker:Cancel()
		self.strafeAngleJumpTicker = nil;
		self:UpdateStrafeAngleTravel(tonumber(self:GetAttribute(self.Attributes.Travel)))
		self:UpdateStrafeAngleCombat(tonumber(self:GetAttribute(self.Attributes.Combat)))
	end
	function self.strafeAngleJumpStart()
		self.strafeAngleJumpPending = nil;
		if not self.enableStrafeAngleJump or self.strafeAngleJumpTicker or not IsFalling('player') then return end;
		local jumpAngle = db('mvmtStrafeAngleJump')
		self:UpdateStrafeAngleTravel(jumpAngle)
		self:UpdateStrafeAngleCombat(jumpAngle)
		local ticker;
		ticker = C_Timer.NewTicker(0.1, function() self.strafeAngleJumpStop(ticker) end)
		self.strafeAngleJumpTicker = ticker;
	end
	hooksecurefunc('JumpOrAscendStart', function()
		if not self.enableStrafeAngleJump or self.strafeAngleJumpTicker or self.strafeAngleJumpPending then return end;
		self.strafeAngleJumpPending = true;
		RunNextFrame(self.strafeAngleJumpStart)
	end)
end

db:RegisterCallback('Settings/mvmtStrafeAngleJumpEnable', Movement.UpdateStrafeAngleJump, Movement)

---------------------------------------------------------------
-- Cast events
---------------------------------------------------------------
-- Always turn with camera when casting.

function Movement:UNIT_SPELLCAST_START()
	if self.fmSpellOverride then return end
	self.fmSpellOverride = true
	self:UpdateTurnWithCamera()
end

function Movement:UNIT_SPELLCAST_STOP()
	if not self.fmSpellOverride then return end
	self.fmSpellOverride = nil
	self:UpdateTurnWithCamera()
end

function Movement:UNIT_ENTERING_VEHICLE(unit, _, controlSeat)
	if unit and unit ~= 'player' then return end
	local steering = controlSeat ~= false or nil
	if self.fmVehicleOverride == steering then return end
	self.fmVehicleOverride = steering
	self:UpdateTurnWithCamera()
end

function Movement:UNIT_EXITING_VEHICLE()
	if not self.fmVehicleOverride then return end
	self.fmVehicleOverride = nil
	self:UpdateTurnWithCamera()
end

function Movement:PLAYER_ENTERING_WORLD()
	-- A loading screen can interrupt both the cast-stop and vehicle-exit events.
	self.fmVehicleOverride = CPAPI.Scrub(UnitInVehicle('player')) and CPAPI.Scrub(UnitInVehicleControlSeat('player')) or nil
	self.fmSpellOverride = (CPAPI.Scrub(UnitCastingInfo('player')) or CPAPI.Scrub(UnitChannelInfo('player'))) and true or nil
	self:UpdateTurnWithCamera()
end

Movement.UNIT_SPELLCAST_CHANNEL_START = Movement.UNIT_SPELLCAST_START;
Movement.UNIT_SPELLCAST_CHANNEL_STOP  = Movement.UNIT_SPELLCAST_STOP;
Movement.UNIT_SPELLCAST_EMPOWER_START = Movement.UNIT_SPELLCAST_START;
Movement.UNIT_SPELLCAST_EMPOWER_STOP  = Movement.UNIT_SPELLCAST_STOP;
