---------------------------------------------------------------
-- Bar wiring
---------------------------------------------------------------
-- A bar carries bindings. A rule swaps the slots it shows for
-- the slots of another bar while a macro condition holds.
-- Rules of a bar are ordered, first match wins, and the bar's
-- own slots are the fallback. The target of a rule is a page:
-- any number of bars may page to it, and it has no rules of
-- its own.

local _, db = ...;
local ActionBarAPI = db.Actionbar;
local Wiring = { Rules = {}; Owner = {}; };
db:Register('Wiring', Wiring)

local SETTING     = 'barWiring';
local RANGES      = 'barWiringRanges';
local SETS        = 'barWiringSets';
local RULE_FORMAT = '[%s] %s';
local LINE_FORMAT = '%d=%s';
local FALL_FORMAT = '%s:%s';
local OR_CLAUSE   = '][';
local PAGE_TERM   = '^bar:(%d+)$';
local PAGE_FIND   = 'bar:%d';
local TERM_TEST   = '[%s] 1';
local KEYBOARD_MAIN, STANCES = 1, 5;

Wiring.Reason = {
	Self    = 1; -- a bar cannot page to itself
	Family  = 2; -- bars of different widths
	IsPage  = 4; -- owner is itself a page
	IsOwner = 5; -- target has rules of its own
};

---------------------------------------------------------------
-- Special pages
---------------------------------------------------------------
-- Pages the game fills while a state is active. Nobody places
-- actions on them, and a bar of any width may use them. A rule
-- names the page by type, and the client gives its index at the
-- moment the page is read.
Wiring.Special = {
	{ type = 'possess';    condition = 'possessbar';  id    = 0 };
	{ type = 'vehicle';    condition = 'vehicleui';   index = 'GetVehicleBarIndex';        has = 'HasVehicleActionBar' };
	{ type = 'override';   condition = 'overridebar'; index = 'GetOverrideBarIndex';       has = 'HasOverrideActionBar' };
	{ type = 'shapeshift'; condition = 'shapeshift';  index = 'GetTempShapeshiftBarIndex'; has = 'HasTempShapeshiftActionBar' };
};

-- @return barID : identity of the special type on this client
function Wiring:GetSpecialBar(special)
	for _, state in ipairs(self.Special) do
		if ( state.type == special ) then
			if state.id then return state.id end;
			local page = C_ActionBar[state.index]();
			return page and page > 0 and page or nil;
		end
	end
end

local function GetLivePage(state)
	local has = C_ActionBar[state.has];
	if has and not has() then return end;
	local page = C_ActionBar[state.index]();
	return page and page > 0 and page or nil;
end

-- @return barID : page the client fills for the type right now.
-- A type without a page of its own takes the first one filled.
function Wiring:GetLiveSpecialBar(special)
	for _, state in ipairs(self.Special) do
		if ( state.type == special ) then
			if state.index then
				return GetLivePage(state)
			end
			for _, other in ipairs(self.Special) do
				local page = other.index and C_ActionBar[other.has] and GetLivePage(other)
				if page then return page end;
			end
			return;
		end
	end
end

-- @return special : type of the page, nil for an ordinary bar
function Wiring:GetSpecialType(barID)
	for _, state in ipairs(self.Special) do
		if ( barID and self:GetSpecialBar(state.type) == barID ) then
			return state.type;
		end
	end
end

function Wiring:GetSpecialPages()
	local pages = {};
	for _, state in ipairs(self.Special) do
		local page = self:GetSpecialBar(state.type)
		if page then
			pages[#pages + 1] = { condition = state.condition; bar = page; type = state.type };
		end
	end
	return pages;
end

function Wiring:IsSpecialPage(barID)
	return self:GetSpecialType(barID) ~= nil;
end

---------------------------------------------------------------
-- Defaults
---------------------------------------------------------------
-- @param sets : every gamepad bar and the quick bar page with the set
function Wiring:GetDefaults(sets)
	local gp, rules = ActionBarAPI.Gamepad, {};
	local function Stances(first)
		local list = self:GetSpecialPages()
		for n = 1, STANCES do
			list[#list + 1] = { condition = ('bonusbar:%d'):format(n); bar = first + n - 1 };
		end
		return list;
	end
	rules[KEYBOARD_MAIN] = Stances(NUM_ACTIONBAR_PAGES + 1)
	tinsert(rules[KEYBOARD_MAIN], { condition = 'bar:2'; bar = 2 })
	if gp then
		rules[gp.BarOffset + 1] = Stances(gp.BarOffset + gp.Stance.Bar)
	end
	if gp and sets then
		local quick  = gp.BarOffset + gp.Quick.Bar;
		local perSet = ( gp.Stance.Bar - 1 ) / gp.Sets.Count;
		for index = 1, perSet do
			local owner = gp.BarOffset + index;
			rules[owner] = rules[owner] or {};
			for set = 2, gp.Sets.Count do
				tinsert(rules[owner], {
					condition = ('bar:%d'):format(set);
					bar       = owner + ( set - 1 ) * perSet;
				})
			end
		end
		rules[quick] = {
			{ condition = 'bar:2'; bar = quick + 1 };
			{ condition = 'bar:3'; bar = quick + 2 };
		};
	end
	return rules;
end

function Wiring:IsDefault(sets)
	return self:Serialize(self:GetLoaded().Rules) == self:Serialize(self:GetDefaults(sets))
end

function Wiring:ApplyDefaults(sets)
	db('Settings/'..SETS, sets and true or nil)
	db('Settings/'..SETTING, self:Serialize(self:GetDefaults(sets)))
end

---------------------------------------------------------------
-- Serialization
---------------------------------------------------------------
-- One line per owner: '101=[vehicleui] vehicle; [bonusbar:1] 110'
function Wiring:Serialize(rules)
	local owners, lines = {}, {};
	for owner in pairs(rules) do owners[#owners + 1] = owner end;
	table.sort(owners)
	for _, owner in ipairs(owners) do
		local parts = {};
		for _, rule in ipairs(rules[owner]) do
			parts[#parts + 1] = RULE_FORMAT:format(rule.condition, self:GetSpecialType(rule.bar) or rule.bar);
		end
		if ( #parts > 0 ) then
			lines[#lines + 1] = LINE_FORMAT:format(owner, table.concat(parts, '; '));
		end
	end
	return table.concat(lines, '\n');
end

function Wiring:Deserialize(text)
	local rules = {};
	for line in (text or ''):gmatch('[^\n]+') do
		local owner, driver = line:match('^(%d+)=(.*)$')
		owner = tonumber(owner)
		if owner then
			local list = {};
			for _, segment in ipairs(CPAPI.ParseDriver(driver)) do
				local bar = tonumber(segment.response) or self:GetSpecialBar(segment.response)
				if bar and #segment.clauses > 0 then
					list[#list + 1] = {
						condition = table.concat(segment.clauses, OR_CLAUSE);
						bar       = bar;
					};
				end
			end
			rules[owner] = list;
		end
	end
	return rules;
end

---------------------------------------------------------------
-- Resolver
---------------------------------------------------------------
function Wiring:SetRules(rules)
	local owners, owner, hasRules = {}, {}, {};
	for barID in pairs(rules) do owners[#owners + 1] = barID end;
	table.sort(owners)

	for _, barID in ipairs(owners) do
		local valid = {};
		for _, rule in ipairs(owner[barID] and {} or rules[barID]) do
			if ( rule.bar ~= barID and not hasRules[rule.bar] ) then
				valid[#valid + 1] = rule;
				owner[rule.bar] = owner[rule.bar] or {};
				tinsert(owner[rule.bar], { bar = barID; condition = rule.condition })
			end
		end
		hasRules[barID] = #valid > 0;
		rules[barID] = valid;
	end
	self.Rules, self.Owner, self.loaded = rules, owner, true;
end

function Wiring:Load()
	local saved = db(SETTING)
	self:SetRules(saved and self:Deserialize(saved) or self:GetDefaults())
end

function Wiring:Save()
	db('Settings/'..SETTING, self:Serialize(self.Rules))
end

function Wiring:Reset()
	self.Ranges = nil;
	db('Settings/'..RANGES, nil)
	db('Settings/'..SETTING, db(SETS) and self:Serialize(self:GetDefaults(true)) or nil)
end

function Wiring:OnWiringChanged()
	self.Ranges = nil;
	self:Load()
	db:TriggerEvent('OnBarWiringChanged')
end

function Wiring:GetLoaded()
	if not self.loaded then self:Load() end;
	return self;
end

---------------------------------------------------------------
-- Queries
---------------------------------------------------------------
local NO_RULES = {};

function Wiring:GetKeyboardMain()
	return KEYBOARD_MAIN;
end

function Wiring:GetRules(barID)
	return self:GetLoaded().Rules[barID] or NO_RULES;
end

function Wiring:HasRules(barID)
	return #self:GetRules(barID) > 0;
end

-- @return owners : { bar, condition } of every rule that pages to the bar
function Wiring:GetPageOwners(barID)
	return self:GetLoaded().Owner[barID] or NO_RULES;
end

-- @return owner, condition : the bar showing the page right now, else the first
function Wiring:GetOwner(barID)
	local owners = self:GetPageOwners(barID)
	for _, owner in ipairs(owners) do
		if ( self:GetActiveBar(owner.bar) == barID ) then
			return owner.bar, owner.condition;
		end
	end
	local owner = owners[1];
	if owner then
		return owner.bar, owner.condition;
	end
end

function Wiring:IsPage(barID)
	return #self:GetPageOwners(barID) > 0;
end

function Wiring:GetFamily(barID)
	return ActionBarAPI:GetBarWidth(barID);
end

function Wiring:GetOwners()
	local owners = {};
	for barID, list in pairs(self:GetLoaded().Rules) do
		if ( #list > 0 ) then owners[#owners + 1] = barID end;
	end
	table.sort(owners)
	return owners;
end

function Wiring:CanConnect(owner, target)
	if ( owner == target ) then
		return false, self.Reason.Self;
	end
	if self:IsPage(owner) or self:IsSpecialPage(owner) then
		return false, self.Reason.IsPage;
	end
	if self:IsSpecialPage(target) then
		return true;
	end
	if ( self:GetFamily(owner) ~= self:GetFamily(target) ) then
		return false, self.Reason.Family;
	end
	if self:HasRules(target) then
		return false, self.Reason.IsOwner;
	end
	return true;
end

---------------------------------------------------------------
-- Custom ranges
---------------------------------------------------------------
-- A custom range is a page that starts at any slot and has the
-- width of its family. It is a target only.
function Wiring:GetRanges()
	if not self.Ranges then
		local seen, ranges = {}, {};
		local function Add(barID)
			if ( barID and not seen[barID] and ActionBarAPI:GetCustomBar(barID) ) then
				seen[barID] = true;
				ranges[#ranges + 1] = barID;
			end
		end
		for barID in (db(RANGES) or ''):gmatch('%d+') do
			Add(tonumber(barID))
		end
		for _, list in pairs(self:GetLoaded().Rules) do
			for _, rule in ipairs(list) do Add(rule.bar) end;
		end
		table.sort(ranges)
		self.Ranges = ranges;
	end
	return self.Ranges;
end

function Wiring:SaveRanges(ranges)
	self.Ranges = nil;
	db('Settings/'..RANGES, #ranges > 0 and table.concat(ranges, ',') or nil)
end

function Wiring:AddRange(width, start)
	local barID = ActionBarAPI:GetCustomBarID(width, start)
	if not barID then return end;
	local ranges = { unpack(self:GetRanges()) };
	if not tContains(ranges, barID) then
		ranges[#ranges + 1] = barID;
		self:SaveRanges(ranges)
	end
	return barID;
end

function Wiring:RemoveRange(barID)
	local ranges = { unpack(self:GetRanges()) };
	tDeleteItem(ranges, barID)
	for _, list in pairs(self:GetLoaded().Rules) do
		for index = #list, 1, -1 do
			if ( list[index].bar == barID ) then
				tremove(list, index)
			end
		end
	end
	self:Save()
	self:SaveRanges(ranges)
end

---------------------------------------------------------------
-- Edits
---------------------------------------------------------------
function Wiring:Connect(owner, condition, target, position)
	local ok, reason = self:CanConnect(owner, target)
	if not ok then return false, reason end;
	local rules = self:GetLoaded().Rules;
	local list = rules[owner] or {};
	rules[owner] = list;
	tinsert(list, position or #list + 1, { condition = condition; bar = target })
	self:Save()
	return true;
end

function Wiring:Disconnect(owner, index)
	local list = self:GetLoaded().Rules[owner];
	if not list or not list[index] then return false end;
	tremove(list, index)
	self:Save()
	return true;
end

function Wiring:Retarget(owner, index, target)
	local list = self:GetLoaded().Rules[owner];
	local rule = list and list[index];
	if not rule then return false end;
	if ( rule.bar == target ) then return true end;
	local ok, reason = self:CanConnect(owner, target)
	if not ok then return false, reason end;
	rule.bar = target;
	self:Save()
	return true;
end

function Wiring:Move(owner, from, to)
	local list = self:GetLoaded().Rules[owner];
	if not list or not list[from] or not list[to] then return false end;
	tinsert(list, to, tremove(list, from))
	self:Save()
	return true;
end

function Wiring:ClearRules(owner)
	if not self:HasRules(owner) then return false end;
	self.Rules[owner] = nil;
	self:Save()
	return true;
end

---------------------------------------------------------------
-- Drivers
---------------------------------------------------------------
-- @return conditions : every distinct condition in use
function Wiring:GetConditions()
	local seen, conditions = {}, {};
	for _, barID in ipairs(self:GetOwners()) do
		for _, rule in ipairs(self:GetRules(barID)) do
			if not seen[rule.condition] then
				seen[rule.condition] = true;
				conditions[#conditions + 1] = rule.condition;
			end
		end
	end
	table.sort(conditions)
	return conditions;
end

local function SplitClauses(condition)
	local clauses = {};
	for clause in ( condition .. '][' ):gmatch('(.-)%]%[') do
		clauses[#clauses + 1] = clause;
	end
	return clauses;
end

local function CombineConditions(outer, inner)
	local clauses = {};
	for _, first in ipairs(SplitClauses(outer)) do
		for _, second in ipairs(SplitClauses(inner)) do
			clauses[#clauses + 1] = ( second == '' and first )
				or ( first == '' and second )
				or ( first .. ',' .. second );
		end
	end
	return table.concat(clauses, '][');
end

-- @return pageless : true for a special type with no page of its own
function Wiring:IsPagelessType(special)
	for _, state in ipairs(self.Special) do
		if ( state.type == special ) then
			return state.id ~= nil;
		end
	end
end

-- A pageless type names what the rules below it give, so the
-- bar falls through to them while the client fills no page.
-- @param literal : true to give special pages as their index
function Wiring:GetBarDriver(barID, literal)
	local rules, parts = self:GetRules(barID), {};
	local function Add(condition, target)
		parts[#parts + 1] = RULE_FORMAT:format(condition, target);
	end
	for index, rule in ipairs(rules) do
		local special = not literal and self:GetSpecialType(rule.bar)
		if self:IsPagelessType(special) then
			for below = index + 1, #rules do
				local other = rules[below];
				Add(CombineConditions(rule.condition, other.condition),
					FALL_FORMAT:format(special, self:GetSpecialType(other.bar) or other.bar))
			end
			Add(rule.condition, FALL_FORMAT:format(special, barID))
		else
			Add(rule.condition, special or rule.bar)
		end
	end
	parts[#parts + 1] = tostring(barID);
	return CPAPI.ConvertDriver(table.concat(parts, '; '));
end

-- @return barID : the bar whose slots the given bar shows right now
function Wiring:GetActiveBar(barID)
	local target = db.Pager:GetWiringTarget(barID)
	if not target then return barID end;
	local special, below = strsplit(':', tostring(target))
	return tonumber(special) or self:GetLiveSpecialBar(special)
		or tonumber(below) or ( below and self:GetLiveSpecialBar(below) )
		or barID;
end

-- @return page : action bar page the condition asks for, nil for any other
function Wiring:GetConditionPage(condition)
	return tonumber(condition:match(PAGE_TERM));
end

-- @return matches : true when the term holds on that page and layer
local function MatchPageTerm(term, page, layer)
	local termPage = Wiring:GetConditionPage(term)
	if termPage then
		return termPage == page;
	elseif ( term:find('^mod:') or term:find('^nomod') ) then
		return db.Layers:MatchTerm(term, layer)
	end
	return SecureCmdOptionParse(TERM_TEST:format(term)) ~= nil;
end

-- @param page   : action bar page to read the owner on
-- @param layer  : layer prefix held on that page
-- @return barID : bar the owner shows there, nil when a special page is in effect
function Wiring:GetBarForPage(barID, page, layer)
	for _, rule in ipairs(self:GetRules(barID)) do
		local condition = CPAPI.ConvertDriver(rule.condition)
		for _, clause in ipairs(SplitClauses(condition)) do
			local matches = true;
			for term in clause:gmatch('[^,]+') do
				matches = matches and MatchPageTerm(term, page, layer or '')
			end
			if matches then
				local live = self:IsSpecialPage(rule.bar) and not condition:find(PAGE_FIND)
				return not live and rule.bar or nil;
			end
		end
	end
	if ( page > 1 and barID == self:GetKeyboardMain() ) then
		return page;
	end
	return barID;
end

-- @return shown : true if the bar's slots are on a button right now
function Wiring:IsActiveBar(barID)
	local owners = self:GetPageOwners(barID)
	for _, owner in ipairs(owners) do
		if ( self:GetActiveBar(owner.bar) == barID ) then
			return true;
		end
	end
	return #owners == 0 and self:GetActiveBar(barID) == barID;
end

db:RegisterSafeCallback('Settings/'..SETTING, Wiring.OnWiringChanged, Wiring)
db:RegisterSafeCallback('Settings/'..RANGES, Wiring.OnWiringChanged, Wiring)
