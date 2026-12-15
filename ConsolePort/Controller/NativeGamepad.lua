if not CPAPI.IsCamelotVersion then return end;
local _, db = ...;

---------------------------------------------------------------
-- Interface style transitions (Forever)
---------------------------------------------------------------
local Transition = CPAPI.CreateEventHandler({'Frame', '$parentInterfaceTransition', ConsolePort}, {
	'INPUT_DEVICE_INTERFACE_TRANSITION';
})

function Transition:INPUT_DEVICE_INTERFACE_TRANSITION()
	db:TriggerEvent('OnNativeNavigationChanged', CPAPI.IsNativeNavigationActive())
end

---------------------------------------------------------------
-- Native gamepad targeting (Forever)
---------------------------------------------------------------
local ANALOG_DEADZONE = 'GamepadTargetingAnalogDeadzone';
-- Both addon data and Blizzard's provider must be ready before creating secure buttons.
local function InitializeTargeting()
	if not CPAPI.GamepadBindingContext or not GamepadMode or not GamepadTargetingState
		or GamepadTargetingState.NONE == nil
		or type(GamepadMode.RegisterTargetModifierStateChanged) ~= 'function'
		or type(GamepadMode.RegisterTargetModifierStateCancelled) ~= 'function' then return end;
	local TARGETING_NONE = GamepadTargetingState.NONE;
	local Targeting = {};
	function Targeting:OnHoldChanged(state)
		local held = ( state ~= TARGETING_NONE );
		if ( self.held == held ) then return end;
		self.held = held;
		db:TriggerEvent('OnAimHold', held)
		if not held then
			db.Radial:ReleaseStick('Camera', tonumber(GetCVar(ANALOG_DEADZONE)) or 0)
		end
	end

	function Targeting:OnHoldCancelled()
		self:OnHoldChanged(TARGETING_NONE)
	end

	GamepadMode.RegisterTargetModifierStateChanged(Targeting.OnHoldChanged, Targeting)
	GamepadMode.RegisterTargetModifierStateCancelled(Targeting.OnHoldCancelled, Targeting)
	if not CPAPI.CanTargetAny() or GamepadTargetingState.BOTH == nil then return end;
	local FILTER_ALL = Enum.GamepadTargetingFilters.All;
	local TAB_MACROS = { '/targetenemy\n/cleartarget [dead,nohelp]', '/targetfriend' };

	local TargetAny = CreateFrame('Button', '$parentTargetAny', ConsolePort, 'SecureActionButtonTemplate')
	TargetAny:RegisterForClicks('AnyDown', 'AnyUp')
	TargetAny:SetAttribute('type', 'macro')
	TargetAny:SetAttribute('useOnKeyDown', true)

	function TargetAny:OnTabSettingChanged()
		self:SetAttribute('macrotext', TAB_MACROS[db('trgtAnyTabTarget')] or '')
	end

	TargetAny:SetScript('PreClick', function(_, _, down)
		if down then
			C_GamepadTargeting.SetFilter(FILTER_ALL)
			C_GamepadTargeting.Enable()
			return Targeting:OnHoldChanged(GamepadTargetingState.BOTH);
		end
		C_GamepadTargeting.Disable()
		Targeting:OnHoldChanged(TARGETING_NONE)
	end)

	TargetAny:OnTabSettingChanged()
	db:RegisterSafeCallback('Settings/trgtAnyTabTarget', TargetAny.OnTabSettingChanged, TargetAny)
end

local readiness = CPAPI.DataHandler({})
function readiness:OnDataLoaded()
	EventUtil.ContinueOnAddOnLoaded('Blizzard_Gamepad', function()
		db:RunSafe(InitializeTargeting)
	end)
	return CPAPI.BurnAfterReading;
end
