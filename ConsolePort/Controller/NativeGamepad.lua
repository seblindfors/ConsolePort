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
local CONTEXT = Enum.BindingContext and Enum.BindingContext.GamepadModeInGameCore;
if not CONTEXT or not GamepadMode or not GamepadMode.RegisterTargetModifierStateChanged then return end;

local ANALOG_DEADZONE = 'GamepadTargetingAnalogDeadzone';
local TARGETING_NONE  = GamepadTargetingState.NONE;

local Targeting = CPAPI.DataHandler({})

local ActivateContext;
function ActivateContext()
	if InCombatLockdown() then
		return db:RunSafe(ActivateContext);
	end
	if not C_KeyBindings.IsBindingContextActive(CONTEXT) then
		C_KeyBindings.ActivateBindingContext(CONTEXT)
	end
end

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

function Targeting:OnNativeNavigationChanged()
	RunNextFrame(ActivateContext)
end

function Targeting:OnDataLoaded()
	ActivateContext()
	return CPAPI.BurnAfterReading;
end

GamepadMode.RegisterTargetModifierStateChanged(Targeting.OnHoldChanged, Targeting)
GamepadMode.RegisterTargetModifierStateCancelled(Targeting.OnHoldCancelled, Targeting)
db:RegisterCallback('OnNativeNavigationChanged', Targeting.OnNativeNavigationChanged, Targeting)

---------------------------------------------------------------
-- Target any unit (Forever)
---------------------------------------------------------------
local FILTER_ALL = C_GamepadTargeting and Enum.GamepadTargetingFilters and Enum.GamepadTargetingFilters.All;
if not FILTER_ALL then return end;

function Targeting:Begin(filter, owner)
	self.owner = owner;
	C_GamepadTargeting.SetFilter(filter or FILTER_ALL)
	C_GamepadTargeting.Enable()
	self:OnHoldChanged(GamepadTargetingState.BOTH)
end

function Targeting:End()
	self.owner = nil;
	local picked = C_GamepadTargeting.Disable();
	self:OnHoldChanged(TARGETING_NONE)
	return picked;
end

function Targeting:EndFor(owner)
	if ( self.owner == owner ) then
		return self:End()
	end
end

function Targeting:OnShortcutsHeld(held)
	if ( held and self.owner ) then
		self:End()
	end
end

db:RegisterCallback('OnShortcutsHeld', Targeting.OnShortcutsHeld, Targeting)

db:Register('AimTargeting', Targeting)

local TAB_MACROS = { '/targetenemy', '/targetfriend' };

local TargetAny = CreateFrame('Button', '$parentTargetAny', ConsolePort, 'SecureActionButtonTemplate')
TargetAny:RegisterForClicks('AnyDown', 'AnyUp')
TargetAny:SetAttribute('type', 'macro')
TargetAny:SetAttribute('useOnKeyDown', true)

function TargetAny:OnTabSettingChanged()
	self:SetAttribute('macrotext', TAB_MACROS[db('trgtAnyTabTarget')] or '')
end

TargetAny:SetScript('PreClick', function(_, _, down)
	if down then
		return Targeting:Begin(FILTER_ALL);
	end
	Targeting:End()
end)

db:RegisterSafeCallback('OnDataLoaded', TargetAny.OnTabSettingChanged, TargetAny)
db:RegisterSafeCallback('Settings/trgtAnyTabTarget', TargetAny.OnTabSettingChanged, TargetAny)

---------------------------------------------------------------
-- Target friendly, target hostile (Forever)
---------------------------------------------------------------
-- Each hold aims with one filter while down. A short press cycles
-- targets on release. Both report to the shortcuts, which count
-- the two held together as the shortcuts hold.
local TAP_PULSES = 2;
local TEMPLATE   = 'SecureActionButtonTemplate, SecureHandlerBaseTemplate, SecureHandlerStateTemplate';
local Holds      = {};

local function OnHoldClick(self, _, down)
	if not down then
		return Targeting:EndFor(self)
	end
	if not db.Shortcuts:IsHeld() then
		Targeting:Begin(self.filter, self)
	end
end

for side, info in ipairs({
	{ id = 'TargetFriendly'; filter = Enum.GamepadTargetingFilters.Friendly; macro = TAB_MACROS[2] };
	{ id = 'TargetHostile';  filter = Enum.GamepadTargetingFilters.Hostile;  macro = TAB_MACROS[1] };
}) do
	local hold = Mixin(CreateFrame('Button', '$parent'..info.id, ConsolePort, TEMPLATE), CPAPI.SecureEnvironmentMixin)
	hold.filter = info.filter;
	hold:RegisterForClicks('AnyDown', 'AnyUp')
	hold:SetAttribute(CPAPI.ActionUseOnKeyDown, false)
	hold:SetAttribute('macrotext', info.macro)
	hold:SetFrameRef('Shortcuts', db.Shortcuts)
	hold:Run([[
		shortcuts, SIDE, TAP_PULSES = self:GetFrameRef('Shortcuts'), %d, %d;
	]], side, TAP_PULSES)
	hold:SetAttribute('_onstate-tap', CPAPI.ConvertSecureBody([[
		if ( newstate ~= 1 or not PULSES ) then return end;
		PULSES = PULSES - 1;
		if ( PULSES > 0 ) then
			return self:SetAttribute('state-tap', 0);
		end
		PULSES = nil;
	]]))
	RegisterStateDriver(hold, 'tap', '1')
	hold:SetScript('PreClick', OnHoldClick)
	hold:Wrap('PreClick', (([[
		local chord = shortcuts::SetSide(SIDE, down)
		local tap   = not down and not chord and PULSES and self:GetAttribute('tap')
		PULSES = down and TAP_PULSES or nil;
		if down then
			self:SetAttribute('state-tap', 0)
		end
		self:SetAttribute('press', tap and 'macro' or nil)
	]]):gsub('press', CPAPI.ActionTypePress)))
	Holds[side] = hold;
end

local function OnTapSettingChanged()
	for _, hold in ipairs(Holds) do
		hold:SetAttribute('tap', db('trgtHoldTap'))
	end
end

db:RegisterSafeCallback('OnDataLoaded', OnTapSettingChanged, Holds)
db:RegisterSafeCallback('Settings/trgtHoldTap', OnTapSettingChanged, Holds)
