---------------------------------------------------------------
-- Page swap
---------------------------------------------------------------
-- A held binding that turns two buttons into previous page and
-- next page. Both actions are bindings of their own as well.
-- The hold and the page turns are clicks on separate frames, so
-- a turn leaves the held key of the other frame alone.

local _, db = ...;
local TEMPLATE = 'SecureActionButtonTemplate, SecureHandlerBaseTemplate';
local PageSwap = Mixin(CreateFrame('Button', '$parentPageSwap', ConsolePort, TEMPLATE), CPAPI.SecureEnvironmentMixin)
local PageTurn = Mixin(CreateFrame('Button', '$parentPageTurn', ConsolePort, TEMPLATE), CPAPI.SecureEnvironmentMixin)
db:Register('PageSwap', PageSwap)

local NEXT, PREVIOUS = 'Next', 'Previous';
local KEYS_ATTRIBUTE = 'keys%s';
local PREFIXES = {
	'', 'SHIFT-', 'CTRL-', 'ALT-', 'CTRL-SHIFT-', 'ALT-SHIFT-', 'ALT-CTRL-', 'ALT-CTRL-SHIFT-';
};

---------------------------------------------------------------
-- Hold
---------------------------------------------------------------
PageSwap:RegisterForClicks('AnyUp', 'AnyDown')
PageSwap:SetFrameRef('Layers', db.Layers)
PageSwap:Run([[
	layers, OWNER, TURN = self:GetFrameRef('Layers'), self:GetName(), %q;
	BUTTONS = newtable(%q, %q);
]], PageTurn:GetName(), NEXT, PREVIOUS)

PageSwap:CreateEnvironment({
	-----------------------------------------------------------
	-- @param held : claim the paging keys, or release them
	SetHeld = [[
		local held = ...;
		HELD = held;
		layers::ReleaseAll(OWNER)
		if not held then return end;
		for _, button in ipairs(BUTTONS) do
			local keys = self:GetAttribute('keys' .. button)
			for _, key in ipairs(newtable(strsplit(' ', keys or ''))) do
				if ( key ~= '' ) then
					layers::Claim(OWNER, 'MODAL', key, 'click', TURN, button)
				end
			end
		end
	]];
})

PageSwap:Wrap('PreClick', [[
	if not self:GetAttribute('toggle') then
		self::SetHeld(down)
	elseif down then
		self::SetHeld(not HELD)
	end
]])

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
-- Settings
---------------------------------------------------------------
local function getKeys(button)
	local keys = {};
	if button and IsBindingForGamePad(button) then
		for i, prefix in ipairs(PREFIXES) do
			keys[i] = prefix .. button;
		end
	end
	return table.concat(keys, ' ')
end

function PageSwap:OnDataLoaded()
	self:Run([[ self::SetHeld(false) ]])
	self:SetAttribute(KEYS_ATTRIBUTE:format(NEXT),     getKeys(db('pageSwapNext')))
	self:SetAttribute(KEYS_ATTRIBUTE:format(PREVIOUS), getKeys(db('pageSwapPrevious')))
	self:SetAttribute('toggle', db('pageSwapToggle'))
	PageTurn:SetAttribute('count', db('pageSwapCount'))
	PageTurn:SetAttribute('wrap',  db('pageSwapWrap'))
end

for _, event in ipairs({
	'OnDataLoaded';
	'Settings/pageSwapNext';
	'Settings/pageSwapPrevious';
	'Settings/pageSwapCount';
	'Settings/pageSwapWrap';
	'Settings/pageSwapToggle';
}) do
	db:RegisterSafeCallback(event, PageSwap.OnDataLoaded, PageSwap)
end
