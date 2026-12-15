local env, db = CPAPI.GetEnv(...)
---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------

env:RegisterCallback('Settings/showCooldownText', function(_, show)
	db:SetCVar('countdownForCooldowns', show)
end)

local GAMEPAD = db.Actionbar.Gamepad;
local GAMEPAD_WIDTH  = GAMEPAD and GAMEPAD.Width or 0;
local GAMEPAD_FORMS  = GAMEPAD and GAMEPAD.Stance.Count or 0;
local GAMEPAD_STANCE = GAMEPAD and db.Actionbar:GetSlotID(GAMEPAD.BarOffset + GAMEPAD.Stance.Bar, 1) or 0;

local function GetGamepadPagedFirst()
	return GAMEPAD and db.Actionbar:GetSlotID(db.Actionbar:GetGamepadPagedBar(), 1) or 0;
end

---------------------------------------------------------------
local SlotButton = Mixin({
---------------------------------------------------------------
	Env = {
		UpdateState = [[
			if self::IsFlyoutActive() then return end;

			local state = ...; self:SetAttribute('state', state)
			if not state then return end;
			local typeof, numBarButtons = type, ]]..NUM_ACTIONBAR_BUTTONS..[[;
			local gpPagedFirst, gpWidth, gpStanceFirst, gpForms, numPages =
				self:GetAttribute('gamepadpagedfirst') or 0, ]]..GAMEPAD_WIDTH..[[, ]]..GAMEPAD_STANCE..[[, ]]..GAMEPAD_FORMS..[[, ]]..NUM_ACTIONBAR_PAGES..[[;

			local type   = self:GetAttribute(format('labtype-%s', state)) or 'empty';
			local action = self:GetAttribute(format('labaction-%s', state))
			local isActionSlot = (type == 'action' and typeof(action) == 'number');
			local mainBarActionID = (isActionSlot and action <= numBarButtons and action) or 0;
			local gamepadBarActionID = (isActionSlot and gpPagedFirst > 0 and action >= gpPagedFirst and action < gpPagedFirst + gpWidth and action - gpPagedFirst + 1) or 0;
			self:SetID(mainBarActionID)
			self:SetAttribute('gamepadpaged', gamepadBarActionID > 0 or nil)

			self:SetAttribute('type', type)
			if ( type ~= 'empty' and type ~= 'custom' ) then
				local actionField = (type == 'pet') and 'action' or type;
				local actionPage  = self:GetAttribute('actionpage') or 1;

				if ( mainBarActionID > 0 ) then
					action = action + ((actionPage - 1) * numBarButtons)
					self:CallMethod('ButtonContentsChanged', state, type, action)
				elseif ( gamepadBarActionID > 0 ) then
					local bonus = actionPage - numPages;
					if ( bonus >= 1 and bonus <= gpForms ) then
						action = gpStanceFirst + ((bonus - 1) * gpWidth) + (gamepadBarActionID - 1)
					elseif ( bonus > gpForms ) then
						action = ((actionPage - 1) * numBarButtons) + gamepadBarActionID
					end
					self:CallMethod('ButtonContentsChanged', state, type, action)
				end

				self:SetAttribute(actionField, action)
				self:SetAttribute('action_field', actionField)
			end
			if IsPressHoldReleaseSpell then
				local pressAndHold = false
				if type == 'action' then
					self:SetAttribute('typerelease', 'actionrelease')
					local actionType, id, subType = GetActionInfo(action)
					if actionType == 'spell' then
						pressAndHold = IsPressHoldReleaseSpell(id)
					elseif actionType == 'macro' then
						if subType == 'spell' then
							pressAndHold = IsPressHoldReleaseSpell(id)
						end
					end
				elseif type == 'spell' then
					self:SetAttribute('typerelease', nil)
					pressAndHold = IsPressHoldReleaseSpell(action)
				else
					self:SetAttribute('typerelease', nil)
				end
				self:SetAttribute('pressAndHoldAction', pressAndHold)
			end
			self:CallMethod('OnTypeChanged', type == 'action')
		]];
		IsFlyoutActive = [[
			if not self:GetAttribute('LABUseCustomFlyout')
			or self:GetAttribute('type') ~= 'action' then return end;

			local type = GetActionInfo(self:GetAttribute('action'))
			if type ~= 'flyout' then return end;

			local flyoutHandler = self:GetParent():GetFrameRef('flyoutHandler');
			return flyoutHandler:IsVisible() and flyoutHandler:GetParent() == self;
		]];
		[env.Attributes.Update('actionpage')] = [[
			self:SetAttribute('actionpage', message)
			if self:GetID() > 0 or self:GetAttribute('gamepadpaged') then
				self::UpdateState(self:GetAttribute('state'))
			end
		]];
	};
---------------------------------------------------------------
}, CPAPI.SecureEnvironmentMixin); env.SlotButton = SlotButton;
---------------------------------------------------------------

function SlotButton:OnLoad()
	env:RegisterHUDCooldown(self.cooldown)
	env:RegisterHUDCooldown(self.chargeCooldown)
	self:CreateEnvironment()
	self:SetAttribute(env.Attributes.GUID, true)
	if GAMEPAD then
		self:SetAttribute('gamepadpagedfirst', GetGamepadPagedFirst())
	end
	env.Manager:RegisterReroute(self)
	env.LIB.Skin.SlotButton(self)
	env.LIB.SkinUtility.SkinRotationHelper(self)
end

if GAMEPAD then
	db:RegisterSafeCallback('Settings/gamepadPagedBar', function()
		local pagedFirst = GetGamepadPagedFirst()
		for button in pairs(env.LAB:GetAllButtons()) do
			if button:GetAttribute('UpdateState') then
				button:SetAttribute('gamepadpagedfirst', pagedFirst)
				button:Run([[ self::UpdateState(self:GetAttribute('state')) ]])
			end
		end
	end, SlotButton)
end

function SlotButton:OnTypeChanged(isAction)
	env:TriggerEvent(isAction and 'ActionButton.OnActionChanged' or 'ActionButton.OnTypeChanged', self)
end

function SlotButton:SetActionBinding(state, actionID)
	if self:ShouldOverrideActionBarBinding(state, actionID) then
		env.Manager:RegisterOverride(self:GetParent(), self:GetName(), self:GetOverrideBinding(state, actionID))
	end
	return 'action', actionID;
end

function SlotButton:ShouldOverrideActionBarBinding(state, actionID)
	return false; -- override
end

function SlotButton:GetOverrideBinding(state, actionID)
	return nil; -- override
end

---------------------------------------------------------------
-- LAB custom type dynamic icon textures
---------------------------------------------------------------

local UNBOUND_GLYPH_ALPHA = 0.5;

local function ResetGlyphTexture(obj)
	obj:SetDesaturated(false)
	obj:SetAlpha(1)
end

local function ProxyButtonTextureProvider(buttonID, isUnbound)
	local texture = db('Icons/64/'..buttonID)
	if texture then
		return function(obj)
			CPAPI.SetTextureOrAtlas(obj, {texture, db.Gamepad.UseAtlasIcons})
			if isUnbound then
				obj:SetDesaturated(true)
				obj:SetAlpha(UNBOUND_GLYPH_ALPHA)
				return ResetGlyphTexture;
			end
		end
	end
	return env.GetAsset([[Textures\Icons\Unbound]]);
end

---------------------------------------------------------------
local ProxyHotkey = {}; env.ProxyHotkey = ProxyHotkey;
---------------------------------------------------------------

function ProxyHotkey:OnLoad(buttonID, iconSize, atlasSize, point, controlID)
	self.controlID = controlID or buttonID;
	self.iconSize  = { iconSize, iconSize };
	self.atlasSize = { atlasSize, atlasSize };
	self:SetPoint(unpack(point))
	self:SetAlpha(not controlID and 1 or 0.75)
	self:OnIconsChanged()
	db:RegisterCallback('OnIconsChanged', self.OnIconsChanged, self)
end

function ProxyHotkey:SetTexture(...)
	self.icon:SetTexture(...)
end

function ProxyHotkey:SetAtlas(...)
	self.icon:SetAtlas(...)
end

function ProxyHotkey:SetAtlasSize(size)
	self.atlasSize = { size, size };
	self:OnIconsChanged()
end

function ProxyHotkey:SetIconSize(size)
	self.iconSize = { size, size };
	self:OnIconsChanged()
end

function ProxyHotkey:OnIconsChanged()
	self.iconID = db.UIHandle:GetUIControlBinding(self.controlID)
	db.Gamepad.SetIconToTexture(self, self.iconID, 32, self.iconSize, self.atlasSize)
end

---------------------------------------------------------------
local ProxyCooldown = {}; env.ProxyCooldown = ProxyCooldown;
local countdownFont = CreateFont('ConsolePortHUDCooldownFont')
countdownFont:SetFont(STANDARD_TEXT_FONT, 16, 'THICKOUTLINE')
countdownFont:SetTextColor(1, 1, 1)
countdownFont:SetShadowColor(0, 0, 0, 1)
countdownFont:SetShadowOffset(1, -1)
---------------------------------------------------------------

local menuCooldowns = setmetatable({}, {__mode='k'})
local function setMenuCooldownAlpha(cooldown, hidden)
	local previous = menuCooldowns[cooldown]
	if hidden and previous == false then
		menuCooldowns[cooldown] = cooldown:GetAlpha()
		cooldown:SetAlpha(0)
	elseif not hidden and type(previous) == 'number' then
		cooldown:SetAlpha(previous)
		menuCooldowns[cooldown] = false
	end
end
function env:RegisterHUDCooldown(cooldown)
	if cooldown and menuCooldowns[cooldown] == nil then
		menuCooldowns[cooldown] = false
		setMenuCooldownAlpha(cooldown, GameMenuFrame:IsShown())
	end
end
local function updateMenuCooldowns(menu)
	for cooldown in pairs(menuCooldowns) do setMenuCooldownAlpha(cooldown, menu:IsShown()) end
end
GameMenuFrame:HookScript('OnShow', updateMenuCooldowns)
GameMenuFrame:HookScript('OnHide', updateMenuCooldowns)

function ProxyCooldown:OnLoad()
	env:RegisterHUDCooldown(self)
	if self.SetCountdownFont then self:SetCountdownFont('ConsolePortHUDCooldownFont') end
	if self.SetCountdownMillisecondsThreshold then self:SetCountdownMillisecondsThreshold(0) end
	local parent = self:GetParent()
	local onCooldownDone = GenerateClosure(parent.OnCooldownClear, parent)
	self:HookScript('OnCooldownDone', onCooldownDone)
end

function ProxyCooldown:SetCooldown(...)
	self:GetParent():OnCooldownSet(self, ...)
	CPAPI.Index(self).SetCooldown(self, ...)
end

function ProxyCooldown:Clear(...)
	self:GetParent():OnCooldownClear(self, ...)
	CPAPI.Index(self).Clear(self, ...)
end

function ProxyCooldown:Hide()
	self:GetParent():OnCooldownClear(self)
	CPAPI.Index(self).Hide(self)
end

---------------------------------------------------------------
local ProxyButton = CreateFromMixins(SlotButton, {
---------------------------------------------------------------
	Env = CreateFromMixins(SlotButton.Env, {
		OnReceiveDrag =[[
			if self:GetAttribute('LABdisableDragNDrop') then return false end;
			local kind, value, subtype, extra = ...;
			if not kind or not value then return false end;

			local state = self:GetAttribute('state')
			if not state then return false end;
			local buttonType, buttonAction = self:GetAttribute('type'), nil;
			if buttonType == 'custom' then
				self:CallMethod('OnReceiveDragCustom', state, ...)
				return false;
			end

			-- action buttons can do their magic themself
			-- for all other buttons, we'll need to update the content now
			if buttonType ~= 'action' and buttonType ~= 'pet' then
				-- with 'spell' types, the 4th value contains the actual spell id
				if kind == 'spell' then
					if extra then
						value = extra;
					else
						print('no spell id?', ...)
					end
				elseif kind == 'item' and value then
					value = format('item:%d', value)
				end

				-- Get the action that was on the button before
				if buttonType ~= 'empty' then
					buttonAction = self:GetAttribute(self:GetAttribute('action_field'))
				end

				self:SetAttribute(format('labtype-%s', state), kind)
				self:SetAttribute(format('labaction-%s', state), value)
				-- update internal state
				self::UpdateState(state)
				-- send a notification to the insecure code
				self:CallMethod('ButtonContentsChanged', state, kind, value)
			else
				-- get the action for (pet-)action buttons
				buttonAction = self:GetAttribute('action')
			end
			return self::PickupButton(buttonType, buttonAction)
		]];
	});
---------------------------------------------------------------
}); env.ProxyButton = ProxyButton;
---------------------------------------------------------------

function ProxyButton:OnLoad()
	SlotButton.OnLoad(self)
	env:RegisterCallback('OnConfigChanged', self.OnConfigChanged, self)
	self.icon.SetTexture = env.LIB.SkinUtility.SetTexture;
end

function ProxyButton:OnConfigChanged(config)
	self:UpdateConfig(config)
	self:SetAttribute('checkmouseovercast', config.mouseoverCast)
end

function ProxyButton:RefreshBinding(state, binding)
	local actionID = binding and db('Actionbar/Binding/'..binding)
	local stateType, stateAction;
	if actionID then
		stateType, stateAction = self:SetActionBinding(state, actionID)
	elseif binding and binding:len() > 0 then
		stateType, stateAction = self:SetXMLBinding(binding)
	else
		stateType, stateAction = self:SetEligbleForRebind(state)
	end
	self:SetState(state, stateType, stateAction)
end

-- The client can include an explicit range failure in soft-target tooltip data.
-- Use the localized client message and share the sample across binding layers.
local lastGUID, nextSample, cachedRange
local function interactRange()
	if InCombatLockdown() then return end
	local unit = 'softinteract'
	local guid = CPAPI.Scrub(UnitGUID(unit))
	if not guid then
		unit = 'target'
		guid = CPAPI.Scrub(UnitGUID(unit))
	end
	if not guid then lastGUID = nil; return end
	local now = GetTime()
	if guid == lastGUID and now < nextSample then return cachedRange end
	lastGUID, nextSample, cachedRange = guid, now + 0.35, nil
	cachedRange = CPAPI.GetInteractionRange(unit)
	if cachedRange == nil and C_TooltipInfo and C_TooltipInfo.GetUnit then
		local data = C_TooltipInfo.GetUnit(unit)
		for _, line in ipairs(data and data.lines or {}) do
			local text = CPAPI.Scrub(line.leftText)
			if text and (text == SPELL_FAILED_OUT_OF_RANGE or text == ERR_OUT_OF_RANGE) then
				cachedRange = false
				break
			end
		end
	end
	return cachedRange
end

function ProxyButton:SetXMLBinding(binding)
	local info = env.GetXMLBindingInfo(binding)
	return 'custom', {
		rangeCheck = (CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion) and binding == 'INTERACTTARGET' and interactRange or nil;
		tooltip = info.tooltip or env.GetBindingName(binding);
		texture = info.texture or env.GetBindingIcon(binding) or ProxyButtonTextureProvider(self.id);
		func    = self.OnRebindRequest;
	};
end

function ProxyButton:SetEligbleForRebind(state)
	local info = env.GetRebindInfo(self.id)
	return 'custom', {
		tooltip = info.tooltip;
		texture = ProxyButtonTextureProvider(self.id, true);
		func    = self.OnRebindRequest;
	};
end

function ProxyButton:OnReceiveDragCustom(state, ...)
	local modifier, button = self:GetEffectiveCombination(state)
	self:SetChecked(false)
	self:SetButtonState('NORMAL')
	db:TriggerEvent('OnSlotRequest', modifier, button, ...)
end

function ProxyButton:OnRebindRequest()
	db:TriggerEvent('OnRebindRequest', self:GetEffectiveCombination())
end

function ProxyButton:GetEffectiveCombination(state)
	return state or self:GetAttribute('state'), self.id;
end

---------------------------------------------------------------
local Button = {}; env.Button = Button;
---------------------------------------------------------------

Button.OnConfigChanged = CPAPI.Debounce(function(self)
	env:TriggerEvent('OnConfigChanged', self:CreateConfig())
end, Button)

function Button:OnDataChanged()
	self:OnConfigChanged()
end

function Button:GetConfig()
	if not self.config then
		return self:CreateConfig()
	end
	return self.config;
end

function Button:CreateConfig()
	self.config = {
		clickOnDown           = env('LABclickOnDown');
		mouseoverCast         = env('LABmouseoverCast');
		tooltip               = env('LABtooltip'):lower();
		showGrid              = true;
		colors                = {
			range             = { env:GetColorRGBA('LABcolorsRange') };
			mana              = { env:GetColorRGBA('LABcolorsMana') };
		};
		hideElements          = {
			macro             = env('LABhideElementsMacro');
			equipped          = false;
			hotkey            = true;
			border            = false;
			borderIfEmpty     = false;
		};
		text                  = {
			hotkey            = {
				color         = { env:GetColorRGBA('LABhotkeyColor') };
				justifyH      = env('LABhotkeyJustifyH');
				font          = {
					size      = math.max(env('LABhotkeyFontSize'), 1);
					flags     = env('LABhotkeyFontFlags');
				};
				position      = {
					anchor    = env('LABhotkeyPositionAnchor');
					relAnchor = env('LABhotkeyPositionRelAnchor');
					offsetX   = env('LABhotkeyPositionOffsetX');
					offsetY   = env('LABhotkeyPositionOffsetY');
				};
			};
			count             = {
				color         = { env:GetColorRGBA('LABcountColor') };
				justifyH      = env('LABcountJustifyH');
				font          = {
					size      = math.max(env('LABcountFontSize'), 1);
					flags     = env('LABcountFontFlags');
				};
				position      = {
					anchor    = env('LABcountPositionAnchor');
					relAnchor = env('LABcountPositionRelAnchor');
					offsetX   = env('LABcountPositionOffsetX');
					offsetY   = env('LABcountPositionOffsetY');
				};
			};
			macro             = {
				color         = { env:GetColorRGBA('LABmacroColor') };
				justifyH      = env('LABmacroJustifyH');
				font          = {
					size      = math.max(env('LABmacroFontSize'), 1);
					flags     = env('LABmacroFontFlags');
				};
				position      = {
					anchor    = env('LABmacroPositionAnchor');
					relAnchor = env('LABmacroPositionRelAnchor');
					offsetX   = env('LABmacroPositionOffsetX');
					offsetY   = env('LABmacroPositionOffsetY');
				};
			};
		};
	};
	return self.config;
end

env:RegisterCallbacks(Button.OnDataChanged, Button,
	'Settings/LABclickOnDown',
	'Settings/LABmouseoverCast',
	'Settings/LABtooltip',
	'Settings/LABcolorsRange',
	'Settings/LABcolorsMana',
	'Settings/LABhideElementsMacro',
	'Settings/LABhotkeyColor',
	'Settings/LABhotkeyJustifyH',
	'Settings/LABhotkeyFontSize',
	'Settings/LABhotkeyFontFlags',
	'Settings/LABhotkeyPositionAnchor',
	'Settings/LABhotkeyPositionRelAnchor',
	'Settings/LABhotkeyPositionOffsetX',
	'Settings/LABhotkeyPositionOffsetY',
	'Settings/LABcountColor',
	'Settings/LABcountJustifyH',
	'Settings/LABcountFontSize',
	'Settings/LABcountFontFlags',
	'Settings/LABcountPositionAnchor',
	'Settings/LABcountPositionRelAnchor',
	'Settings/LABcountPositionOffsetX',
	'Settings/LABcountPositionOffsetY',
	'Settings/LABmacroColor',
	'Settings/LABmacroJustifyH',
	'Settings/LABmacroFontSize',
	'Settings/LABmacroFontFlags',
	'Settings/LABmacroPositionAnchor',
	'Settings/LABmacroPositionRelAnchor',
	'Settings/LABmacroPositionOffsetX',
	'Settings/LABmacroPositionOffsetY'
);
