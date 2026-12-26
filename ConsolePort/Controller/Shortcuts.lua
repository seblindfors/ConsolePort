---------------------------------------------------------------
-- Shortcuts
---------------------------------------------------------------
-- A held binding that lends a set of buttons to other bindings
-- for as long as it is down, and a stick to the camera zoom.
-- The set is a map of button to binding, saved as text.
--
--   hold down --> SetHeld(true)  --> claim every button of the
--                                    set, in every chord, MODAL
--   hold up   --> SetHeld(false) --> release them
--
-- Two target holds pressed together count as the hold when the
-- chord is enabled; they report through SetSide.
-- The hold and the buttons it lends click separate frames, so a
-- press of a lent button leaves the held key alone.

local _, db = ...;
local TEMPLATE  = 'SecureActionButtonTemplate, SecureHandlerBaseTemplate';
local Shortcuts = Mixin(CreateFrame('Button', '$parentShortcuts', ConsolePort, TEMPLATE), CPAPI.SecureEnvironmentMixin)
local PageTurn  = Mixin(CreateFrame('Button', '$parentPageTurn', ConsolePort, TEMPLATE), CPAPI.SecureEnvironmentMixin)
local Zoom      = CreateFrame('Frame', '$parentZoom', Shortcuts)
db:Register('Shortcuts', Shortcuts)

local SETTING = 'shortcuts';
local NEXT, PREVIOUS = 'Next', 'Previous';
local PREFIXES = {
	'', 'SHIFT-', 'CTRL-', 'ALT-', 'CTRL-SHIFT-', 'ALT-SHIFT-', 'ALT-CTRL-', 'ALT-CTRL-SHIFT-';
};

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
		layers::ReleaseAll(OWNER)
		if held then
			for key, action in pairs(CLAIMS) do
				layers::Claim(OWNER, 'MODAL', key, 'binding', action)
			end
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
-- Page turn
---------------------------------------------------------------
PageTurn:RegisterForClicks('AnyUp', 'AnyDown')
PageTurn:SetAttribute(CPAPI.ActionUseOnKeyDown, true)
PageTurn:Run([[
	DELTA = newtable();
	DELTA[%q], DELTA[%q] = 1, -1;
]], NEXT, PREVIOUS)

PageTurn:CreateEnvironment({
	-----------------------------------------------------------
	-- @param delta : pages to step
	-- @return page : action page to show, nil at an end without wrap
	GetPage = [[
		local delta = ...;
		local count = self:GetAttribute('count') or 1;
		local page  = math.min(GetActionBarPage(), count) + delta;
		if ( page >= 1 and page <= count ) then
			return page;
		end
		if self:GetAttribute('wrap') then
			return ( page < 1 ) and count or 1;
		end
	]];
})

PageTurn:Wrap('PreClick', (([[
	local delta = DELTA[button];
	local page  = down and delta and self::GetPage(delta)
	self:SetAttribute('press', page and 'actionbar' or nil)
	self:SetAttribute('action', page or nil)
]]):gsub('press', CPAPI.ActionTypePress)))

---------------------------------------------------------------
-- Zoom
---------------------------------------------------------------
Zoom.sticks = {};
Zoom.tilt   = 0;

function Zoom:IsDominantStick()
	return true;
end

function Zoom:OnInput(_, y)
	self.tilt = y;
end

function Zoom:OnUpdate(elapsed)
	local tilt = self.tilt;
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

function Zoom:OnDataLoaded()
	local stick = db('shortcutsZoomStick')
	local held  = Shortcuts.held;
	self:SetHeld(false)
	wipe(self.sticks)
	if ( stick ~= OFF ) then
		for _, name in ipairs(db.Radial:GetStickStruct(stick)) do
			self.sticks[name] = true;
		end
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
		PADLSTICK = 'CENTERCAMERA';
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

function Shortcuts:GetSet()
	local saved = db(SETTING)
	return saved and Deserialize(saved) or CopyTable(self.Defaults)
end

function Shortcuts:GetBinding(button)
	return self:GetSet()[button];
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
	if ( slug or not db('shortcutsChord') ) then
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

-- @return set : the buttons lent while held, without the ones holding it open
function Shortcuts:GetActiveSet()
	local set = self:GetSet()
	for button in pairs(self:GetTriggerButtons()) do
		set[button] = nil;
	end
	return set;
end

---------------------------------------------------------------
-- Callbacks
---------------------------------------------------------------
function Shortcuts:OnHeldChanged(held)
	self.held = held;
	Zoom:SetHeld(held)
	db:TriggerEvent('OnShortcutsHeld', held)
end

function Shortcuts:OnSetChanged()
	local body = { 'self::SetHeld(false) wipe(CLAIMS)' };
	local triggers = self:GetTriggerButtons()
	self.triggers = GetSignature(triggers)
	for button, binding in pairs(self:GetSet()) do
		if ( IsBindingForGamePad(button) and not triggers[button] ) then
			for _, prefix in ipairs(PREFIXES) do
				body[#body + 1] = ('CLAIMS[%q] = %q;'):format(prefix .. button, binding)
			end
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

function Shortcuts:OnDataLoaded()
	self:OnSetChanged()
	self:SetAttribute('toggle', db('shortcutsToggle'))
	self:SetAttribute('chord',  db('shortcutsChord'))
	PageTurn:SetAttribute('count', db('pageSwapCount'))
	PageTurn:SetAttribute('wrap',  db('pageSwapWrap'))
	Zoom:OnDataLoaded()
end

db:RegisterSafeCallback('Settings/'..SETTING, Shortcuts.OnSetChanged, Shortcuts)
db:RegisterSafeCallback('OnNewBindings', Shortcuts.OnNewBindings, Shortcuts)
db:RegisterSafeCallbacks(Shortcuts.OnDataLoaded, Shortcuts,
	'OnDataLoaded',
	'Settings/shortcutsToggle',
	'Settings/shortcutsChord',
	'Settings/shortcutsZoomStick',
	'Settings/shortcutsZoomSpeed',
	'Settings/pageSwapCount',
	'Settings/pageSwapWrap'
);
