---------------------------------------------------------------
-- Action pager and extended secure API
---------------------------------------------------------------
-- Unifies action page changing on all secure headers and
-- extends the secure API to get arbitrary action data.
-- Pages come from bar wiring: every bar with rules has one state
-- on the pager holding the bar it shows, and the main action
-- bar's state gives the action page.

local Pager, _, db = Mixin(CPAPI.EventHandler(ConsolePortPager, {'UPDATE_BONUS_ACTIONBAR'}), CPAPI.SecureEnvironmentMixin), ...;
db:Register('Pager', Pager)
Pager:Execute('headers = newtable()')

---------------------------------------------------------------
-- Action page swapper
---------------------------------------------------------------
Pager:RegisterForClicks('AnyUp', 'AnyDown')
Pager:WrapScript(Pager, 'PreClick', (([[
	if down then
		self:SetAttribute('action', tonumber(button) or 1)
		self:SetAttribute('release', nil)
		self:SetAttribute('press', 'actionbar')
	else
		self:SetAttribute('action', 1)
		self:SetAttribute('press', nil)
		self:SetAttribute('release', 'actionbar')
	end
]]):gsub('press', CPAPI.ActionTypePress):gsub('release', CPAPI.ActionTypeRelease)))

---------------------------------------------------------------
-- Page turn
---------------------------------------------------------------
local PageTurn = Mixin(CreateFrame('Button', '$parentPageTurn', ConsolePort,
	'SecureActionButtonTemplate, SecureHandlerBaseTemplate'), CPAPI.SecureEnvironmentMixin)

PageTurn:RegisterForClicks('AnyUp', 'AnyDown')
PageTurn:SetAttribute(CPAPI.ActionUseOnKeyDown, true)
PageTurn:Run([[
	DELTA = newtable();
	DELTA.Next, DELTA.Previous = 1, -1;
]])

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

function PageTurn:OnDataLoaded()
	self:SetAttribute('count', db('pageTurnCount'))
	self:SetAttribute('wrap',  db('pageTurnWrap'))
end

db:RegisterSafeCallbacks(PageTurn.OnDataLoaded, PageTurn,
	'OnDataLoaded',
	'Settings/pageTurnCount',
	'Settings/pageTurnWrap'
);

---------------------------------------------------------------
-- Action page driver
---------------------------------------------------------------
-- The main bar's rules resolve to a page. With no rule in
-- effect the page is the one picked with the paging bindings.
local MAIN_BAR        = db.Wiring:GetKeyboardMain();
local OWNER_STATE     = 'wiringbar%d';
local OWNER_ATTRIBUTE = 'state-'..OWNER_STATE;
local PAGE_WATCHER    = 'actionpage';
local PAGE_CONDITION  = '[bar:2] 2; [bar:3] 3; [bar:4] 4; [bar:5] 5; [bar:6] 6; 1';
local PAGE_RESPONSE   = CPAPI.ConvertSecureBody(([[
	local target = self:GetAttribute('%s')
	local slot, page = self::ResolveTarget(target, 1)
	if page and page ~= %d then
		newstate = page
	else
		newstate = GetActionBarPage()
	end
	self:SetAttribute('actionpage', newstate)
	for i = #headers, 1, -1 do
		local header = headers[i];
		header:SetAttribute('actionpage', newstate)
		local snippet = header:GetAttribute('ActionPageChanged')
		if snippet then
			header:Run(snippet, newstate)
		end
	end
	self:CallMethod('OnActionPageChanged', newstate)
]]):format(OWNER_ATTRIBUTE:format(MAIN_BAR), MAIN_BAR));

function Pager:GetPageCondition()
	return db.Wiring:GetBarDriver(MAIN_BAR, true);
end

-- @return target : bar or special type the bar shows, nil without rules
function Pager:GetWiringTarget(barID)
	return self:GetAttribute(OWNER_ATTRIBUTE:format(barID))
end

function Pager:GetCurrentPage()
	local page = db.Wiring:GetActiveBar(MAIN_BAR)
	return page ~= MAIN_BAR and page or GetActionBarPage();
end

function Pager:OnDataLoaded()
	db.Wiring:Load()
	self:SetAttribute('_onstate-'..PAGE_WATCHER, PAGE_RESPONSE)
	RegisterStateDriver(self, PAGE_WATCHER, PAGE_CONDITION)
	self:UpdateWiring()
	return CPAPI.BurnAfterReading;
end

---------------------------------------------------------------
-- Bar wiring
---------------------------------------------------------------
-- A bar with rules has its driver as a state, resolved by the
-- input layer controller. Its slots name the bar and button they
-- belong to, and every bar in use lists its slots, so a slot is
-- resolved from the state alone. A state change sends the page to
-- the headers.
local SLOT_ATTRIBUTE = 'wiring%d';
local SLOT_OWNER     = '%d:%d';
local BAR_ATTRIBUTE  = 'wiringslots%d';

function Pager:GetWiringAttributes()
	local ActionBarAPI, Wiring = db.Actionbar, db.Wiring;
	local attributes, owners = {}, {};
	local function AddBar(barID)
		local slots = {};
		for index = 1, ActionBarAPI:GetBarWidth(barID) do
			slots[index] = ActionBarAPI:GetSlotID(barID, index);
		end
		attributes[BAR_ATTRIBUTE:format(barID)] = table.concat(slots, ' ');
		return slots;
	end
	for _, barID in ipairs(Wiring:GetOwners()) do
		owners[barID] = Wiring:GetBarDriver(barID);
		for index, slot in ipairs(AddBar(barID)) do
			attributes[SLOT_ATTRIBUTE:format(slot)] = SLOT_OWNER:format(barID, index);
		end
		for _, rule in ipairs(Wiring:GetRules(barID)) do
			if not Wiring:IsSpecialPage(rule.bar) then
				AddBar(rule.bar)
			end
		end
	end
	return attributes, owners;
end

function Pager:UpdateWiring()
	local attributes, owners = self:GetWiringAttributes()
	for attribute in pairs(self.Wired or {}) do
		if not attributes[attribute] then
			self:SetAttribute(attribute, nil)
		end
	end
	for attribute, value in pairs(attributes) do
		self:SetAttribute(attribute, value)
	end
	for barID in pairs(self.Owners or {}) do
		if not owners[barID] then
			db.Layers:UnregisterStateDriver(self, OWNER_STATE:format(barID))
			self:SetAttribute(OWNER_ATTRIBUTE:format(barID), nil)
		end
	end
	for barID, driver in pairs(owners) do
		local name = OWNER_STATE:format(barID)
		self:SetAttribute('_onstate-'..name, PAGE_RESPONSE)
		db.Layers:RegisterStateDriver(self, name, driver)
	end
	self.Wired, self.Owners = attributes, owners;
	if not InCombatLockdown() then
		self:Execute('local newstate; ' .. PAGE_RESPONSE)
	end
	db:TriggerEvent('OnBarWiringApplied')
end

db:RegisterSafeCallback('OnBarWiringChanged', Pager.UpdateWiring, Pager)

---------------------------------------------------------------
-- Spell headers
---------------------------------------------------------------
-- Headers registered with the pager receive continuous action
-- page updates, and a pager upvalue in their restricted
-- environment to access the extended action API, e.g.
-- pager::IsHelpfulAction(action):
--  GetActionID        : correct ID for an action slot
--  GetActionInfo      : information about an action slot
--  GetSpellID         : spell ID for an action slot
--  GetActionSpellInfo : spell information about an action slot
--  IsHarmfulAction    : check if the action slot is harmful
--  IsHelpfulAction    : check if the action slot is helpful
--  ResolveTarget      : slot and page of a button on a wiring target
---------------------------------------------------------------
local SPECIAL_PAGE, SPECIAL_PAGES = [[(special == %q and ( %s ))]], {};
local LIVE_PAGE, LIVE_PAGES = [[(%s and %s() and %s())]], {};
local TYPE_PAGE = [[(%s and ( not %s or %s() ) and %s())]];
for _, state in ipairs(db.Wiring.Special) do
	if state.index then
		LIVE_PAGES[#LIVE_PAGES + 1] = LIVE_PAGE:format(state.has, state.has, state.index);
	end
end
for i, state in ipairs(db.Wiring.Special) do
	SPECIAL_PAGES[i] = SPECIAL_PAGE:format(state.type, state.index
		and TYPE_PAGE:format(state.index, state.has, state.has, state.index)
		or table.concat(LIVE_PAGES, ' or '));
end

Pager.Env = {
	-----------------------------------------------------------
	-- @param special : bar, or type of a special page
	-- @param index   : button on the bar
	-- @return slot, page
	ResolveTarget = ([[
		local special, index = ...
		local below;
		if special then
			special, below = strsplit(':', special)
		end
		local bar = tonumber(special)
		if bar then
			local slots = self:GetAttribute('wiringslots' .. bar)
			local slot = slots and select(index, strsplit(' ', slots))
			return tonumber(slot), bar
		end
		local page = %s;
		if page and page > 0 then
			return ( ( page - 1 ) * %d ) + index, page
		end
		if below then
			return self::ResolveTarget(below, index)
		end
	]]):format(table.concat(SPECIAL_PAGES, ' or '), NUM_ACTIONBAR_BUTTONS);
	GetActionID = ([[
		local id = ...
		if id then
			local page = self:GetAttribute('actionpage') or 1
			local btns = %d
			if id >= 1 and id <= btns then
				return ( ( page - 1 ) * btns ) + id
			end
			local wiring = self:GetAttribute('wiring' .. id)
			if wiring then
				local owner, index = strsplit(':', wiring)
				local target = self:GetAttribute('state-wiringbar' .. owner)
				index = tonumber(index)
				return self::ResolveTarget(target, index) or id
			end
			return id
		end
	]]):format(NUM_ACTIONBAR_BUTTONS);
	GetActionInfo = [[
		local id = self::GetActionID(...)
		if id then
			return GetActionInfo(id)
		end
	]];
	GetSpellID = [[
		local actionType, spellID, subType = self::GetActionInfo(...)
		if actionType == 'spell' and subType == 'spell' then
			return spellID
		end
	]];
	GetActionSpellInfo = [[
		local spellID = self::GetSpellID(...)
		if spellID then
			return FindSpellBookSlotBySpellID(spellID)
		end
	]];
	IsHarmfulAction = [[
		local type, id, subType = self::GetActionInfo(...)
		if ( type == 'spell' and subType == 'spell' and id and id ~= 0 ) then
			if FindSpellBookSlotBySpellID(id) then
				return ]]..(function()
					if CPAPI.IsModernVersion then
						return ('IsSpellHarmful(id, %d)'):format(Enum.SpellBookSpellBank.Player)
					end
					return 'IsSpellHarmful(id)'
				end)()..[[;
			end
		elseif ( type == 'item' and id ) then
			return IsHarmfulItem(id)
		end
	]];
	IsHelpfulAction = [[
		local type, id, subType = self::GetActionInfo(...)
		if ( type == 'spell' and subType == 'spell' and id and id ~= 0 ) then
			if FindSpellBookSlotBySpellID(id) then
				return ]]..(function()
					if CPAPI.IsModernVersion then
						return ('IsSpellHelpful(id, %d)'):format(Enum.SpellBookSpellBank.Player)
					end
					return 'IsSpellHelpful(id)'
				end)()..[[;
			end
		elseif ( type == 'item' and id ) then
			return IsHelpfulItem(id)
		end
	]];
}

Pager:CreateEnvironment(Pager.Env)

function Pager:RegisterHeader(header)
	assert(not InCombatLockdown(), 'Header cannot be registered in combat.')
	header:SetAttribute('actionpage', self:GetCurrentPage())
	header:SetFrameRef('pager', self)
	header:Execute('pager = self:GetFrameRef("pager")')
	self:SetFrameRef('header', header)
	self:Execute('headers[#headers + 1] = self:GetFrameRef("header")')
	return header
end

---------------------------------------------------------------
-- Cache information dispatch
---------------------------------------------------------------
function Pager:UPDATE_BONUS_ACTIONBAR()
	for i = 1, GetNumShapeshiftForms() do
		local _, isActive, _, spellID = GetShapeshiftFormInfo(i);
		if isActive then
			return db:TriggerEvent('OnUpdateShapeshiftForm', spellID, GetBonusBarIndex(), i)
		end
	end
	return db:TriggerEvent('OnUpdateShapeshiftForm', nil)
end

function Pager:OnActionPageChanged(newstate)
	db:TriggerEvent('OnActionPageChanged', newstate)
end