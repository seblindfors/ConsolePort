---------------------------------------------------------------
-- Secure unit popup menu handling
---------------------------------------------------------------
-- Provides combat-safe controls for the unit menu.
-- See View\Popup\UnitMenu.lua for the actual menu.

local env, db = CPAPI.GetEnv(...);
local UnitMenuSecure = db:Register('UnitMenuSecure', Mixin(CPAPI.EventHandler(ConsolePortUnit), CPAPI.SecureEnvironmentMixin, {
	Buttons = { -- Cautiously hardcoded until someone complains
		ACCEPT = 'PAD1';
		CANCEL = 'PAD2';
		CLOSE  = 'PAD3';
		UP     = 'PADDUP';
		DOWN   = 'PADDDOWN';
	};
	Hints = {
		ACCEPT = ACCEPT;
		CANCEL = BACK;
		CLOSE  = CLOSE;
	};
	Bindings = {
		Next = {
			macrotext = '/targetfriend 0';
			binding   = 'TARGETNEARESTFRIEND';
		};
		Prev = {
			macrotext = '/targetfriend 1';
			binding   = 'TARGETPREVIOUSFRIEND';
		};
		NextPlayer = {
			macrotext = '/targetfriendplayer 0';
			binding   = 'TARGETNEARESTFRIENDPLAYER';
		};
		PrevPlayer = {
			macrotext = '/targetfriendplayer 1';
			binding   = 'TARGETPREVIOUSFRIENDPLAYER';
		};
	};
}))

---------------------------------------------------------------
-- Inscure
---------------------------------------------------------------
function UnitMenuSecure:SetUnit(unit)
	self:Run([[
		self::SetUnit(%q)
	]], unit or 'none')
end

function UnitMenuSecure:GetPreferredUnit()
	local raid = db.Raid and db.Raid:GetAttribute(CPAPI.RaidCursorUnit)
	return ( raid and UnitExists(raid) and raid )
		or ( UnitExists('target') and 'target' )
		or 'player';
end

local function ClearHiddenUnit(controller)
	controller.hiddenCleanupQueued = nil
	if controller:GetAttribute('unit') and not db.UnitMenu:IsShown() then
		controller:SetUnit(nil)
	end
end

function UnitMenuSecure:ReleaseIfHidden()
	if self.hiddenCleanupQueued or not self:GetAttribute('unit') then return end
	self.hiddenCleanupQueued = true
	RunNextFrame(function() db:RunSafe(ClearHiddenUnit, self) end)
end

function UnitMenuSecure:ToggleMenu(unit)
	local insecureMenu = db.UnitMenu;
	local opened = insecureMenu:SetUnit(unit, true)
	local handle = self:ToggleHintFocus(opened)
	if opened then
		for cmd, hint in pairs(self.Hints) do
			handle:AddHint(self.Buttons[cmd], hint)
		end
	elseif unit then
		self:ReleaseIfHidden()
	end
end

function UnitMenuSecure:ToggleHintFocus(enabled)
	return db.UIHandle:ToggleHintFocus(db.UnitMenu, enabled)
end

function UnitMenuSecure:ForwardCommand(command)
	db.UnitMenu:Execute(command)
end

function UnitMenuSecure:OnDataLoaded()
	self:SetAttribute('clickbutton', db.UnitMenu.SecureProxy)
	return CPAPI.BurnAfterReading;
end

EventUtil.ContinueOnAddOnLoaded(CPAPI.TargetAddOn, function()
	db:RunSafe(function()
		UnitMenuSecure:SetFrameRef('Cursor', db.Raid)
		UnitMenuSecure:Execute([[cursor = self:GetFrameRef('Cursor')]])
	end)
end)

---------------------------------------------------------------
-- Secure
---------------------------------------------------------------
UnitMenuSecure:RegisterForClicks('AnyDown')
UnitMenuSecure:SetAttribute(CPAPI.ActionUseOnKeyDown, true)
UnitMenuSecure:SetFrameRef('Layers', db.Layers)
UnitMenuSecure:Execute([[
	UNIT_DRIVER = '[@%s,exists] %s; nil';
	BUTTONS = newtable();
	ESCAPES = newtable();
	layers, OWNER = self:GetFrameRef('Layers'), self:GetName();
]]) for cmd, button in pairs(UnitMenuSecure.Buttons) do
	UnitMenuSecure:Run([[
		BUTTONS[%q] = %q;
	]], cmd, button)
end

UnitMenuSecure:CreateEnvironment({
	['_onstate-unit'] = [[
		self::UpdateUnit(newstate)
	]];
	UpdateUnit = [[
		local unit = ...;
		self::ToggleMenu(unit)
		if not unit then
			layers::ReleaseAll(OWNER)
			UnregisterStateDriver(self, 'unit')
		else
			for escape in pairs(ESCAPES) do
				layers::Claim(OWNER, 'MODAL', escape, 'click', OWNER, BUTTONS.CLOSE)
			end
			for cmd, button in pairs(BUTTONS) do
				layers::Claim(OWNER, 'MODAL', button, 'click', OWNER, button)
			end
		end
	]];
	SetUnit = [[
		local unit = ...;
		local driver  = UNIT_DRIVER:format(unit, unit)
		local isValid = SecureCmdOptionParse(driver) == unit;

		if isValid then
			RegisterStateDriver(self, 'unit', driver)
		end

		self::UpdateUnit(isValid and unit or nil)
	]];
	ToggleMenu = [[
		local unit = ...;
		self:SetAttribute('unit', unit)
		self:CallMethod('ToggleMenu', unit)
	]];
	GetPreferredUnit = ([[
		return cursor and cursor:GetAttribute(%q)
			or UnitExists('target') and 'target'
			or 'player';
	]]):format(CPAPI.RaidCursorUnit);
}, true)

UnitMenuSecure:Wrap('PreClick', ([[
	local genericClick = button == 'LeftButton';
	local unitOrButton = button;

	if genericClick then
		unitOrButton = self::GetPreferredUnit()
	end

	local type = %q;
	self:SetAttribute(type, nil)
	if ( unitOrButton == BUTTONS.CLOSE ) then
		return self::UpdateUnit(nil)
	elseif ( unitOrButton == BUTTONS.ACCEPT ) then
		return self:SetAttribute(type, 'click')
	end
	for cmd, btn in pairs(BUTTONS) do
		if ( unitOrButton == btn ) then
			return self:CallMethod('ForwardCommand', cmd)
		end
	end
	self::SetUnit(unitOrButton)
]]):format(CPAPI.ActionTypePress))

---------------------------------------------------------------
local UnitMenuTrigger = {
---------------------------------------------------------------
	PreClickHandler = ([[
		local type = %q;
		self:SetAttribute(type, down and 'macro' or nil)
	]]):format(CPAPI.ActionTypePress);
};

function UnitMenuTrigger:OnLoad()
	CPTimedButtonContextMixin.OnLoad(self)
	db:RegisterCallback('OnControllerDisconnected', function(button)
		if button.contextTimer then button:OnTimedContext(button.contextButton, false) end
	end, self)
	self:SetAttribute(CPAPI.ActionPressAndHold, true)
	self:SetAttribute('macrotext', self.macrotext)
	self:SetAttribute('binding', self.binding)
	self:RegisterForClicks('AnyDown', 'AnyUp')
	self.secure = UnitMenuSecure;
	self.secure:WrapScript(self, 'PreClick', self.PreClickHandler)
end

function UnitMenuTrigger:SetOverride(key)
	db.Layers:Claim(self, 'OVERRIDE', key, 'click', self, key:match('[^-]+$'))
end

function UnitMenuTrigger:ClearOverrides()
	db.Layers:ReleaseAll(self)
end

function UnitMenuTrigger:OnTimedContext(button, enable)
	self.targetGUID = enable and CPAPI.Scrub(UnitGUID('target')) or nil
	CPTimedButtonContextMixin.OnTimedContext(self, button, enable)
end

function UnitMenuTrigger:IsTimedContextValid()
	return not InCombatLockdown() and self.targetGUID and self.targetGUID == CPAPI.Scrub(UnitGUID('target'))
		and not not db('trgtEnablePlayerInteract');
end

function UnitMenuTrigger:OnTimedHintsDisplay(enabled, remaining, button)
	local handle = self.secure:ToggleHintFocus(enabled)
	if not enabled then return end;
	local hint = handle:AddHint(button, OPTIONS_MENU)
	hint:SetTimer(remaining)
end

function UnitMenuTrigger:OnTimedContextTrigger()
	self.secure:Run([[ self::SetUnit('target') ]])
end

---------------------------------------------------------------
-- Secure bindings
---------------------------------------------------------------
db:RegisterSafeCallback('OnNewBindings', function(self)
	local function GetEscape(key, ...)
		if not key then return end;
		return ('ESCAPES[%q] = true;'):format(key), GetEscape(...)
	end

	local escapeBindings = {};
	self:Execute([[ wipe(ESCAPES) ]])
	tAppendAll(escapeBindings, { GetEscape(GetBindingKey(db.Bindings.Proxied.ToggleGameMenu)) })
	tAppendAll(escapeBindings, { GetEscape(GetBindingKey(db.Bindings.Custom.MenuRing)) })
	self:Execute(table.concat(escapeBindings, '\n'))

	local function AcquireTargetButton(cmd, info)
		local button = info.button;
		if not button then
			button = CreateFrame('Button', '$parent'..cmd, UnitMenuSecure, 'SecureActionButtonTemplate')
			CPAPI.Specialize(button, CPTimedButtonContextMixin, UnitMenuTrigger, info)
			info.button = button;
		end
		return button;
	end

	for cmd, info in pairs(self.Bindings) do
		if info.button then info.button:ClearOverrides() end;
		for key in db.Gamepad:EnumerateBindingKeys(info.binding) do
			AcquireTargetButton(cmd, info):SetOverride(key)
		end
	end
end, UnitMenuSecure)

---------------------------------------------------------------
-- Interact hook
---------------------------------------------------------------
if C_PlayerInteractionManager and C_PlayerInteractionManager.InteractUnit then
	hooksecurefunc(C_PlayerInteractionManager, 'InteractUnit', function(unit)
		if not InCombatLockdown() and IsGamePadFreelookEnabled()
		and CPAPI.Scrub(UnitExists(unit)) and CPAPI.Scrub(UnitIsPlayer(unit))
		and db('trgtEnablePlayerInteract')
		and ( not db('trgtPlayerInteractFriendlyOnly') or CPAPI.Scrub(UnitIsFriend('player', unit)) ) then
			UnitMenuSecure:Run([[ self::SetUnit(%q) ]], unit)
		end
	end)
end