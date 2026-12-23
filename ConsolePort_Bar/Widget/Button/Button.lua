local env, db = CPAPI.GetEnv(...)
---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------

env:RegisterCallback('Settings/showCooldownText', function(_, show)
	db:SetCVar('countdownForCooldowns', show)
end)

---------------------------------------------------------------
local SlotButton = Mixin({
---------------------------------------------------------------
	Env = {
		UpdateState = [[
			local flyout = self:GetAttribute('LABUseCustomFlyout') and self:GetParent():GetFrameRef('flyoutHandler')
			if ( flyout and flyout:IsVisible() and flyout:GetParent() == self ) then return end;

			local state = ...;
			local prior = self:GetAttribute('state')
			self:SetAttribute('state', state)
			if not state then return true end;
			local stateType = self:GetAttribute('labtype-' .. state)
			if ( prior and prior ~= state and self:GetID() == 0 and not self:GetAttribute('wired')
				and stateType ~= 'custom' and stateType == self:GetAttribute('labtype-' .. prior)
				and self:GetAttribute('labaction-' .. state) == self:GetAttribute('labaction-' .. prior) ) then
				return;
			end
			local typeof, numBarButtons = type, ]]..NUM_ACTIONBAR_BUTTONS..[[;
			local pager = self:GetFrameRef('pager')

			local type   = self:GetAttribute('labtype-' .. state) or 'empty';
			local action = self:GetAttribute('labaction-' .. state)
			local isActionSlot = (type == 'action' and typeof(action) == 'number');
			local mainBarActionID = (isActionSlot and action <= numBarButtons and action) or 0;
			local wiring = isActionSlot and mainBarActionID == 0 and pager and pager:GetAttribute('wiring' .. action);
			local wasWired = self:GetAttribute('wired')
			local announced;
			local oldType, oldField = self:GetAttribute('type'), self:GetAttribute('action_field')
			local oldAction = oldField and self:GetAttribute(oldField)
			self:SetID(mainBarActionID)
			if ( ( wiring and true or nil ) ~= wasWired ) then
				self:SetAttribute('wired', wiring and true or nil)
			end
			if ( type ~= oldType ) then
				self:SetAttribute('type', type)
			end
			if ( type ~= 'empty' and type ~= 'custom' ) then
				local actionField = (type == 'pet') and 'action' or type;
				local actionPage  = self:GetAttribute('actionpage') or 1;

				if ( mainBarActionID > 0 ) then
					action = action + ((actionPage - 1) * numBarButtons)
					self:CallMethod('ButtonContentsChanged', state, type, action)
					announced = true;
				elseif wiring or wasWired then
					action = wiring and pager::GetActionID(action) or action
					self:CallMethod('ButtonContentsChanged', state, type, action)
					announced = true;
				end

				if ( actionField ~= oldField ) then
					self:SetAttribute('action_field', actionField)
					self:SetAttribute(actionField, action)
				elseif ( action ~= oldAction ) then
					self:SetAttribute(actionField, action)
				end
			end
			if IsPressHoldReleaseSpell then
				local pressAndHold = false
				local release = ( type == 'action' ) and 'actionrelease' or nil;
				if ( self:GetAttribute('typerelease') ~= release ) then
					self:SetAttribute('typerelease', release)
				end
				if type == 'action' then
					local actionType, id, subType = GetActionInfo(action)
					if actionType == 'spell' then
						pressAndHold = IsPressHoldReleaseSpell(id)
					elseif actionType == 'macro' then
						if subType == 'spell' then
							pressAndHold = IsPressHoldReleaseSpell(id)
						end
					end
				elseif type == 'spell' then
					pressAndHold = IsPressHoldReleaseSpell(action)
				end
				if ( self:GetAttribute('pressAndHoldAction') ~= pressAndHold ) then
					self:SetAttribute('pressAndHoldAction', pressAndHold)
				end
			end
			if ( type ~= oldType or action ~= oldAction ) then
				self:CallMethod('OnTypeChanged', type == 'action')
			end
			return not announced;
		]];
		[env.Attributes.Update('state')] = [[
			if self::UpdateState(message) then
				self:CallMethod('UpdateAction')
			end
		]];
		[env.Attributes.Update('actionpage')] = [[
			self:SetAttribute('actionpage', message)
			if self:GetID() > 0 or self:GetAttribute('wired') then
				self::UpdateState(self:GetAttribute('state'))
			end
		]];
	};
---------------------------------------------------------------
}, CPAPI.SecureEnvironmentMixin); env.SlotButton = SlotButton;
---------------------------------------------------------------

function SlotButton:OnLoad()
	self:CreateEnvironment()
	self:SetAttribute(env.Attributes.GUID, true)
	SecureHandlerSetFrameRef(self, 'pager', db.Pager)
	env.Manager:RegisterReroute(self)
	env.LIB.Skin.SlotButton(self)
	env.LIB.SkinUtility.SkinRotationHelper(self)
end

local REFRESH_STATE = CPAPI.ConvertSecureBody([[ self::UpdateState(self:GetAttribute('state')) ]]);

db:RegisterSafeCallback('OnBarWiringApplied', function()
	for button in pairs(env.LAB:GetAllButtons()) do
		if ( button.OnTypeChanged == SlotButton.OnTypeChanged ) then
			SecureHandlerExecute(button, REFRESH_STATE)
		end
	end
end, SlotButton)

function SlotButton:ButtonContentsChanged(state, kind, value)
	state = tostring(state)
	if ( self.state_types[state] == ( kind or 'empty' ) and self.state_actions[state] == value ) then
		return self:UpdateAction()
	end
	return getmetatable(self).__index.ButtonContentsChanged(self, state, kind, value)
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
---------------------------------------------------------------

local function GetCooldownScriptDriver(cooldown)
	if not cooldown.scriptDriver then
		cooldown.scriptDriver = CreateFrame('Frame', nil, cooldown);
	end
	return cooldown.scriptDriver;
end

function env.HookCooldownScript(cooldown, script, handler)
	GetCooldownScriptDriver(cooldown):HookScript(script, function(_, ...)
		handler(cooldown, ...)
	end)
end

local function onCooldownHide(cooldown)
	local shown = cooldown:IsShown();
	if ( CPAPI.IsSecret(shown) or not shown ) then
		cooldown:GetParent():OnCooldownClear(cooldown)
	end
end

function ProxyCooldown:OnLoad()
	env.HookCooldownScript(self, 'OnHide', onCooldownHide)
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
	local barID  = actionID and db.Actionbar:GetFormattedIDs(actionID)
	local isPage = barID and db.Actionbar:IsGamepadBar(barID) and db.Wiring:IsPage(barID)
	local stateType, stateAction;
	if isPage then
		stateType, stateAction = self:SetEligbleForRebind(state)
	elseif actionID then
		stateType, stateAction = self:SetActionBinding(state, actionID)
	elseif binding and binding:len() > 0 then
		stateType, stateAction = self:SetXMLBinding(binding)
	else
		stateType, stateAction = self:SetEligbleForRebind(state)
	end
	self:SetState(state, stateType, stateAction)
end

function ProxyButton:SetXMLBinding(binding)
	local info = env.GetXMLBindingInfo(binding)
	return 'custom', {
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