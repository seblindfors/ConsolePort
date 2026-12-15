---------------------------------------------------------------
-- Input handler
---------------------------------------------------------------
-- Provides widgets and methods for performing secure actions,
-- mapped by various parts of the interface to override the
-- default actions of gamepad inputs.

local _, db = ...;
local InputMixin, InputAPI = {}, CPAPI.CreateEventHandler({'Frame', '$parentInputHandler', ConsolePort, 'SecureHandlerStateTemplate'}, {
	'PLAYER_REGEN_DISABLED'; -- enter combat
	'PLAYER_REGEN_ENABLED';  -- leave combat
}, {
	Widgets = {};
});
---------------------------------------------------------------
db:Register('Input', InputAPI)
RegisterStateDriver(InputAPI, 'combat', '[combat] true; nil')
InputAPI:SetAttribute('_onstate-combat', [[
	control:ChildUpdate('combat', newstate)
]])
---------------------------------------------------------------

function InputAPI:GetWidget(id, owner) id = tostring(id):upper();
	assert(not InCombatLockdown(), 'Attempted to get input widget in combat.')
	local widget = self.Widgets[id];
	if not widget then
		widget = CreateFrame(
			'Button', ('CP-Input-%s'):format(id),
			self, 'SecureActionButtonTemplate, SecureHandlerBaseTemplate'
		);
		widget:Hide()
		db.table.mixin(widget, InputMixin)
		widget:OnLoad(id)
		self.Widgets[id] = widget;
	end
	widget:SetAttribute('owner', owner)
	return widget;
end

function InputAPI:Release(owner)
	for id, widget in pairs(self.Widgets) do
		if ( widget:HasOwner(owner) ) then
			widget:ClearOverride(owner)
		end
	end
end

function InputAPI:ReleaseAll()
	for id, widget in pairs(self.Widgets) do
		widget:ClearOverride()
	end
end

function InputAPI:GetActiveWidget(id, owner)
	local widget = self.Widgets[id];
	if (widget and not widget.refreshAfterCombat and widget.activeOverride and widget.activeOverride.owner == owner) then
		return widget;
	end
end

function InputAPI:IsOverrideActive(id, isPriority)
	local widget = self.Widgets[id];
	if not widget then
		return false;
	elseif isPriority then
		return widget[1] and true or false;
	end
	return widget[1] or widget[2] and true or false;
end

---------------------------------------------------------------
-- Supported functions 
---------------------------------------------------------------
-- Common args:
-- @id    : id of the input widget
-- @owner : frame that owns the input widget

---------------------------------------------------------------
-- @value : button frame to click on
function InputAPI:SetButton(id, owner, ...)
	return self:GetWidget(id, owner):Button(...)
end

---------------------------------------------------------------
-- Use the focused bag slot through Blizzard's native secure item action.
function InputAPI:SetBagUse(id,owner,bag,slot)
	local widget=self:GetWidget(id,owner)
	return widget:SetOverride({owner=owner,isPriority=true,attributes={
		[CPAPI.ActionTypeRelease]='item',item=bag..' '..slot,
	}})
end

-- @value : macrotext
function InputAPI:SetMacro(id, owner, ...)
	return self:GetWidget(id, owner):Macro(...)
end

---------------------------------------------------------------
-- @value : global button name
function InputAPI:SetGlobal(id, owner, ...)
	return self:GetWidget(id, owner):Global(...)
end

---------------------------------------------------------------
-- @value : name of the function to call
-- @func  : custom function to call
-- @init  : (optional) function to set up properties on attach
-- @clear : (optional) function to run when clearing/detaching
-- @args  : (optional) vararg properties fed to initialization
function InputAPI:SetCommand(id, owner, ...)
	return self:GetWidget(id, owner):Command(...)
end

---------------------------------------------------------------
-- Common args:
--  @value      : value for the configured action
--  @isPriority : whether this binding should be prioritized
--  @click      : (optional) emulated mouse button

function InputMixin:Button(value, isPriority, click, nativeOnly)
	return self:SetOverride({
		owner = self:GetAttribute('owner');
		button = click;
		isPriority = isPriority;
		attributes = {
			[CPAPI.ActionTypeRelease] = 'click';
			clickbutton = value;
			nativeClickOnly = nativeOnly or false;
		}
	})
end

function InputMixin:Macro(value, isPriority, click)
	return self:SetOverride({
		owner = self:GetAttribute('owner');
		button = click;
		isPriority = isPriority;
		attributes = {
			[CPAPI.ActionTypeRelease] = 'macro';
			macrotext = value;
		}
	})
end

function InputMixin:Global(value, isPriority, click)
	return self:SetOverride({
		owner = self:GetAttribute('owner');
		button = click;
		isPriority = isPriority;
		target = value;
		attributes = {
			[CPAPI.ActionTypeRelease] = 'none';
		}
	})
end

function InputMixin:Command(isPriority, click, name, func, init, clear, ...)
	return self:SetOverride({
		command = name;
		func = func;
		init = init;
		args = init and {...};
		numArgs = select('#', ...);
		owner = self:GetAttribute('owner');
		clear = clear;
		button = click;
		isPriority = isPriority;
		attributes = {
			[CPAPI.ActionTypeRelease] = name;
		}
	})
end


---------------------------------------------------------------
-- InputMixin override handler, supports 2 layers of overrides
---------------------------------------------------------------
function InputMixin:SetOverride(data)
	self[data.isPriority and 1 or 2] = data
	self:RefreshOverride()
	return self
end

-- The secure layer registry identifies a widget by frame name. Publish only
-- its winning slot so a later low-priority request cannot replace NAV.
function InputMixin:RefreshOverride(reassert)
	if InCombatLockdown() then
		self.refreshAfterCombat = true
		return
	end
	local winner = self[1] or self[2]
	local previous = self.activeOverride
	local resuming = self.refreshAfterCombat
	self.refreshAfterCombat = nil
	if previous ~= winner then
		if self.state then self.discardRelease = true; self:Clear() end
		if previous and previous.clear then previous.clear(self) end
		if previous and previous.command then self[previous.command] = nil end
		self.activeOverride = winner
		if winner and winner.command then self[winner.command] = winner.func end
	elseif not resuming and not reassert then
		return
	end
	if not winner then
		self:SetAttribute(CPAPI.ActionTypeRelease, nil)
		self:ClearOverrideBinding()
		if previous and CPAPI.JournalReadback then CPAPI.JournalReadback('bindingRelease',self) end
		return
	end
	if resuming and previous == winner and winner.clear then winner.clear(self) end
	if (previous ~= winner or resuming) and winner.init then
		winner.init(self, unpack(winner.args, 1, winner.numArgs))
	end
	for attribute, value in pairs(winner.attributes) do self:SetAttribute(attribute, value) end
	self:SetOverrideBinding(winner.isPriority, self:GetAttribute('id'),
		winner.target or self:GetName(), winner.button or 'LeftButton')
end

function InputMixin:HasOwner(owner)
	for i=1, 2 do
		local data = self[i];
		if ( data and data.owner == owner ) then
			return i, data;
		end
	end
end

function InputMixin:GetOverride(isPriority)
	if isPriority then
		return self[1];
	end
	return self[2];
end

function InputMixin:ClearOverride(owner)
	for i = 1, 2 do
		if not owner or (self[i] and self[i].owner == owner) then self[i] = nil end
	end
	self:RefreshOverride()
end

---------------------------------------------------------------
-- InputMixin
---------------------------------------------------------------
InputMixin.timer = 0;

local function suppressDisconnectedRelease(button, _, down)
	if down then button.discardRelease = nil; return end
	if button.discardRelease and not InCombatLockdown() then
		button.suppressedAction = button:GetAttribute(CPAPI.ActionTypeRelease)
		button:SetAttribute(CPAPI.ActionTypeRelease, nil)
	elseif not button.discardRelease and CPAPI.JournalBagUse and button:GetAttribute(CPAPI.ActionTypeRelease)=='item' then
		CPAPI.JournalBagUse(button:GetAttribute('item'))
	end
end

local function restoreSuppressedAction(button)
	if button.suppressedAction then
		button:SetAttribute(CPAPI.ActionTypeRelease, button.suppressedAction)
		button.suppressedAction = nil
	end
end

function InputMixin:OnLoad(id)
	self:RegisterForClicks('AnyUp', 'AnyDown')
	self:SetAttribute(CPAPI.ActionPressAndHold, true)
	self:SetAttribute('id', id)
	self:SetFrameRef('layers', db.Layers)
	self:SetAttribute('releaseAttribute', CPAPI.ActionTypeRelease)
	self:HookScript('PreClick', suppressDisconnectedRelease)
	self:HookScript('PostClick', restoreSuppressedAction)
	self:SetAttribute('_childupdate-combat', [[
		if message then
			self:GetFrameRef('layers'):RunAttribute('Release', self:GetName(), self:GetAttribute('id'))
			self:SetAttribute(self:GetAttribute('releaseAttribute'), nil)
			self:SetAttribute('clickbutton', nil)
			self:Hide()
			self:CallMethod('SuspendForCombat')
		end
	]])
end

function InputMixin:SuspendForCombat()
	if self.state or CPAPI.IsCamelotVersion then self.discardRelease = true end
	self:Clear()
	self.refreshAfterCombat = true
end

function InputAPI:PLAYER_REGEN_ENABLED()
	for _, widget in pairs(self.Widgets) do
		if widget.refreshAfterCombat then widget:RefreshOverride() end
	end
end

db:RegisterCallback('OnControllerDisconnected', function()
	for _, widget in pairs(InputAPI.Widgets) do
		if widget.state then
			widget.discardRelease = true
			widget:Clear()
			CPAPI.JournalReleased(widget,widget:GetAttribute('id'))
		end
	end
end)

function InputMixin:OnMouseDown()
	self.discardRelease = nil
	local func  = self:GetAttribute(CPAPI.ActionTypeRelease)
	local click = self:GetAttribute('clickbutton')
	self.repeatHeld = 0
	self.state, self.timer = true, self:GetAttribute('timer') or 0;

	if self:IsSecureAction(func, click) then
		if self:GetAttribute('nativeClickOnly') and func == 'click' then return end
		return self:EmulateFrontend(click, 'PUSHED', 'OnMouseDown')
	end
	return self:CallFunc(func)
end

function InputMixin:OnMouseUp()
	if self.discardRelease then return end
	local func  = self:GetAttribute(CPAPI.ActionTypeRelease)
	local click = self:GetAttribute('clickbutton')
	self.state = false;

	if self:IsSecureAction(func, click) then
		if self:GetAttribute('nativeClickOnly') and func == 'click' then return end
		return self:EmulateFrontend(click, 'NORMAL', 'OnMouseUp', true)
	end
	return self:CallFunc(func)
end

function InputMixin:IsSecureAction(func, click)
	return (func == 'click' or func == 'action') and click;
end

function InputMixin:EmulateFrontend(click, state, script, ...)
	if click:IsEnabled() then
		if ConsolePort:ProcessInterfaceClickEvent(script, click, state) then
			self.postreset = self:GetAttribute(CPAPI.ActionTypeRelease)
			self:SetAttribute(CPAPI.ActionTypeRelease, nil)
		end
		ExecuteFrameScript(click, script, ...)
		return click:SetButtonState(state)
	end
end

function InputMixin:PostClick(...)
	if self.postreset then
		self:SetAttribute(CPAPI.ActionTypeRelease, self.postreset)
		self.postreset = nil;
	end
end

function InputMixin:CallFunc(func)
	if not self[func] then return end
	return self[func](self, self.state, self:GetAttribute('id'))
end

function InputMixin:ClearClickButton()
	assert(not InCombatLockdown(), 'Attempted to insecurely clear click action in combat.')
	self:SetAttribute('clickbutton', nil)
end

function InputMixin:HasClickButton()
	return self:GetAttribute('clickbutton')
end

function InputMixin:Clear(manual)
	self.timer, self.state = 0, false;
	if manual then
		self:ClearClickButton()
	end
end

---------------------------------------------------------------
-- Binding claims
---------------------------------------------------------------
function InputMixin:SetOverrideBinding(isPriority, key, target, button)
	db.Layers:Claim(self, isPriority and 'NAV' or 'OVERRIDE', key, 'click', target, button)
end

function InputMixin:ClearOverrideBinding()
	db.Layers:ReleaseAll(self)
end

---------------------------------------------------------------
-- Conflict handler
---------------------------------------------------------------
-- Handles a specific case when external overrides knock input
-- handling into a lower priority, because of the chronological
-- stack. Might need a var for this assertion if other addons
-- leverage custom gamepad controls outside combat.

do local function HandleConflict(owner, isPriority, key)
		if owner == db.Layers or InCombatLockdown() then return end;
		local formattedKey = tostring(key):upper()
		if IsBindingForGamePad(formattedKey) then
			local widget = InputAPI.Widgets[formattedKey];
			local override = widget and widget:GetOverride(isPriority)
			if override then
				widget:RefreshOverride(true)
			end
		end
	end

	hooksecurefunc('SetOverrideBinding',      HandleConflict)
	hooksecurefunc('SetOverrideBindingClick', HandleConflict)
	hooksecurefunc('SetOverrideBindingItem',  HandleConflict)
	hooksecurefunc('SetOverrideBindingMacro', HandleConflict)
	hooksecurefunc('SetOverrideBindingSpell', HandleConflict)

	function InputAPI:HandleConflict(...)
		if not InCombatLockdown() then
			HandleConflict(...)
		end
	end
end