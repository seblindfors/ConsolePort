---------------------------------------------------------------
-- Shortcuts
---------------------------------------------------------------
local _, db = ...;
local TEMPLATE  = 'SecureActionButtonTemplate, SecureHandlerBaseTemplate';
local Shortcuts = Mixin(CreateFrame('Button', '$parentShortcuts', ConsolePort, TEMPLATE), CPAPI.SecureEnvironmentMixin)
local Zoom      = CreateFrame('Frame', '$parentZoom', Shortcuts)
db:Register('Shortcuts', Shortcuts)

local SETTING = 'shortcuts';

---------------------------------------------------------------
-- Hold
---------------------------------------------------------------
Shortcuts:RegisterForClicks('AnyUp', 'AnyDown')
Shortcuts:SetFrameRef('Layers', db.Layers)
Shortcuts:Run([[
	layers, OWNER = self:GetFrameRef('Layers'), self:GetName();
	CLAIMS, SIDES, CHORDED = newtable(), newtable(), newtable();
	HELD = false;
]])

Shortcuts:CreateEnvironment({
	-----------------------------------------------------------
	-- @param held : claim the buttons of the set, or release them
	SetHeld = [[
		local held = ( ... ) and true or false;
		if ( held == HELD ) then return end;
		HELD = held;
		if held then
			for key, action in pairs(CLAIMS) do
				layers::Claim(OWNER, 'MODAL', key, 'binding', action)
			end
		else
			layers::ReleaseAll(OWNER)
		end
		self:CallMethod('OnHeldChanged', held)
	]];
	-----------------------------------------------------------
	-- @param down : the hold went down or up
	Press = [[
		local down = ...;
		if not self:GetAttribute('toggle') then
			self::SetHeld(down)
		elseif down then
			self::SetHeld(not HELD)
		end
	]];
	-----------------------------------------------------------
	-- @param side : index of a target hold
	-- @param down : that hold went down or up
	-- @return chord : the press was part of the chord
	SetSide = [[
		local side, down = ...;
		SIDES[side] = down or nil;
		if down then
			if ( self:GetAttribute('chord') and SIDES[1] and SIDES[2] ) then
				CHORDED[1], CHORDED[2], CHORD = true, true, true;
				self::Press(true)
			end
			return CHORDED[side];
		end
		local chorded = CHORDED[side];
		CHORDED[side] = nil;
		if CHORD then
			CHORD = nil;
			self::Press(false)
		end
		return chorded;
	]];
})

Shortcuts:Wrap('PreClick', [[ self::Press(down) ]])

---------------------------------------------------------------
-- Zoom
---------------------------------------------------------------
Zoom.sticks = {};
Zoom.tilt   = 0;
Zoom.Sticks = { Movement = true; Camera = true };

function Zoom:IsDominantStick()
	return true;
end

function Zoom:OnInput(_, y)
	self.tilt = y;
end

function Zoom:OnUpdate(elapsed)
	local tilt = db.Radial:IsFocusFrame(self) and self.tilt or 0;
	if ( tilt > 0 ) then
		CameraZoomIn(self.speed * tilt * elapsed)
	elseif ( tilt < 0 ) then
		CameraZoomOut(self.speed * -tilt * elapsed)
	end
end

function Zoom:SetHeld(held)
	local enabled = held and next(self.sticks) ~= nil;
	if ( enabled == self.enabled ) then return end;
	self.enabled, self.tilt = enabled, 0;
	self:SetScript('OnUpdate', enabled and self.OnUpdate or nil)
	db.Radial:ToggleFocusFrame(self, enabled)
end

-- @return stick : Movement or Camera, nil when zoom is off
function Shortcuts:GetZoomStick()
	local stick = db('shortcutsZoomStick')
	return Zoom.Sticks[stick] and stick or nil;
end

function Zoom:OnDataLoaded()
	local stick = Shortcuts:GetZoomStick()
	local held  = Shortcuts.held;
	self:SetHeld(false)
	wipe(self.sticks)
	for _, name in ipairs(stick and db.Radial:GetStickStruct(stick) or {}) do
		self.sticks[name] = true;
	end
	self.speed = db('shortcutsZoomSpeed')
	self:SetHeld(held)
end

---------------------------------------------------------------
-- Set
---------------------------------------------------------------
do local custom = db.Bindings.Custom;
	Shortcuts.Defaults = {
		PADDLEFT  = custom.PagePrevious;
		PADDRIGHT = custom.PageNext;
		PADDDOWN  = 'OPENCHAT';
		PAD1      = 'TARGETFOCUS';
		PAD2      = 'OPENALLBAGS';
		PAD3      = 'TOGGLESHEATH';
		PADLSTICK = CPAPI.IsModernVersion and 'CENTERCAMERA';
		PADRSTICK = 'FLIPCAMERAYAW';
	};
end

local function Serialize(set)
	local lines = {};
	for button, binding in db.table.spairs(set) do
		lines[#lines + 1] = ('%s=%s'):format(button, binding)
	end
	return table.concat(lines, '\n')
end

local function Deserialize(text)
	local set = {};
	for line in text:gmatch('[^\n]+') do
		local button, binding = line:match('^(%S+)=(.+)$')
		if button then
			set[button] = binding;
		end
	end
	return set;
end

local function GetSavedSet(self)
	local saved = db(SETTING)
	if ( self.set == nil or self.saved ~= saved ) then
		self.saved = saved;
		self.set   = saved and Deserialize(saved) or self.Defaults;
	end
	return self.set;
end

-- @return set : button to binding, a copy the caller may change
function Shortcuts:GetSet()
	return CopyTable(GetSavedSet(self))
end

function Shortcuts:GetBinding(button)
	return GetSavedSet(self)[button];
end

function Shortcuts:SetBinding(button, binding)
	local set = self:GetSet()
	set[button] = binding;
	db('Settings/'..SETTING, Serialize(set))
end

function Shortcuts:IsDefault()
	return Serialize(self:GetSet()) == Serialize(self.Defaults)
end

function Shortcuts:Reset()
	db('Settings/'..SETTING, nil)
end

function Shortcuts:IsHeld()
	return not not self.held;
end

-- @return slug : glyphs of what holds the shortcuts, nil when nothing does
function Shortcuts:GetTriggerSlug(large, separator)
	local custom, hotkeys = db.Bindings.Custom, db.Hotkeys;
	local slug = hotkeys:GetButtonSlugForBinding(custom.Shortcuts, false, large, separator)
	if ( slug or not ( custom.TargetFriendly and db('shortcutsChord') ) ) then
		return slug;
	end
	local friendly = hotkeys:GetButtonSlugForBinding(custom.TargetFriendly, false, large, separator)
	local hostile  = hotkeys:GetButtonSlugForBinding(custom.TargetHostile, false, large, separator)
	return ( friendly and hostile ) and ( friendly .. ( separator or '' ) .. hostile ) or nil;
end

local function AddButtons(buttons, keys)
	for _, key in ipairs(keys) do
		buttons[key:match('[^%-]+$')] = true;
	end
end

local function GetSignature(buttons)
	local names = {};
	for button in db.table.spairs(buttons) do
		names[#names + 1] = button;
	end
	return table.concat(names, ' ')
end

-- @return buttons : every button that holds the shortcuts open
function Shortcuts:GetTriggerButtons()
	local custom, gamepad, buttons = db.Bindings.Custom, db.Gamepad, {};
	AddButtons(buttons, gamepad:GetBindingKey(custom.Shortcuts, true))
	if ( custom.TargetFriendly and db('shortcutsChord') ) then
		local friendly = gamepad:GetBindingKey(custom.TargetFriendly, true)
		local hostile  = gamepad:GetBindingKey(custom.TargetHostile, true)
		if ( #friendly > 0 and #hostile > 0 ) then
			AddButtons(buttons, friendly)
			AddButtons(buttons, hostile)
		end
	end
	return buttons;
end

-- @param  triggers : result of GetTriggerButtons, read when left out
-- @return canLend  : true for a button that can carry a shortcut
function Shortcuts:CanLend(button, triggers)
	triggers = triggers or self:GetTriggerButtons()
	return IsBindingForGamePad(button)
		and not triggers[button]
		and not db.Gamepad:GetActiveModifier(button)
end

-- @return trigger : true for a binding that can hold the shortcuts
function Shortcuts:IsTriggerBinding(binding)
	local custom = db.Bindings.Custom;
	return binding ~= nil and ( binding == custom.Shortcuts
		or binding == custom.TargetFriendly or binding == custom.TargetHostile );
end

-- @return button : the button that lends the binding while held
function Shortcuts:GetLentButton(binding)
	for button, lent in pairs(self:GetActiveSet()) do
		if ( lent == binding ) then
			return button;
		end
	end
end

-- @return set : the buttons lent while held
function Shortcuts:GetActiveSet()
	local set, triggers = self:GetSet(), self:GetTriggerButtons()
	for button in pairs(set) do
		if not self:CanLend(button, triggers) then
			set[button] = nil;
		end
	end
	return set;
end

---------------------------------------------------------------
-- Callbacks
---------------------------------------------------------------
function Shortcuts:OnHeldChanged(held)
	self.held = held;
	db:TriggerEvent('OnShortcutsHeld', held)
	Zoom:SetHeld(held)
end

function Shortcuts:OnSetChanged()
	local body = { 'self::SetHeld(false) wipe(CLAIMS)' };
	self.triggers = GetSignature(self:GetTriggerButtons())
	for button, binding in pairs(self:GetActiveSet()) do
		for _, prefix in db.table.mipairs() do
			body[#body + 1] = ('CLAIMS[%q] = %q;'):format(prefix .. button, binding)
		end
	end
	self:Execute(CPAPI.ConvertSecureBody(table.concat(body, '\n')))
	db:TriggerEvent('OnShortcutsChanged')
end

function Shortcuts:OnNewBindings()
	if ( self.triggers and self.triggers ~= GetSignature(self:GetTriggerButtons()) ) then
		self:OnSetChanged()
	end
end

function Shortcuts:OnTriggerChanged()
	self:SetAttribute('toggle', db('shortcutsToggle'))
	self:SetAttribute('chord',  db('shortcutsChord'))
	self:OnSetChanged()
end

function Shortcuts:OnDataLoaded()
	self:OnTriggerChanged()
	Zoom:OnDataLoaded()
end

db:RegisterSafeCallback('OnDataLoaded', Shortcuts.OnDataLoaded, Shortcuts)
db:RegisterSafeCallback('Settings/'..SETTING, Shortcuts.OnSetChanged, Shortcuts)
db:RegisterSafeCallback('OnNewBindings', Shortcuts.OnNewBindings, Shortcuts)
db:RegisterSafeCallbacks(Shortcuts.OnTriggerChanged, Shortcuts,
	'OnModifierChanged',
	'Settings/shortcutsToggle',
	'Settings/shortcutsChord'
);
db:RegisterCallbacks(Zoom.OnDataLoaded, Zoom,
	'Settings/shortcutsZoomStick',
	'Settings/shortcutsZoomSpeed'
);
