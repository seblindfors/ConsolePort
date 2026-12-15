---------------------------------------------------------------
-- Unit pool (secure unit state driver)
---------------------------------------------------------------
-- Watches a configurable pool of unit IDs through state drivers
-- and maintains a sorted list of units in the restricted
-- environment, shared by secure consumers. The pool itself is
-- a macro condition selecting a comma-separated list of units,
-- so the watched set follows group state in combat.

local env, db = CPAPI.GetEnv(...);
---------------------------------------------------------------
local POOL_STATE = 'pool';

local Pool = env:Register('UnitPool', Mixin(
	CreateFrame('Frame', '$parentUnitPool', ConsolePort, 'SecureHandlerAttributeTemplate'),
	CPAPI.SecureEnvironmentMixin
));
Pool.Consumers = {};

Pool:Run([[
	units, sorted, order, wanted, watched, CONSUMERS =
		newtable(), newtable(), newtable(), newtable(), newtable(), newtable();
]])

Pool:CreateEnvironment({
	SetPool = [[
		local list = ...;
		wanted = wipe(wanted)
		order  = wipe(order)
		if ( list and list ~= 'nil' ) then
			for token in list:gmatch('[^,]+') do
				self::ExpandToken(token:match('^%s*(.-)%s*$'))
			end
		end
		updating = true;
		for unit in pairs(watched) do
			if not wanted[unit] then
				self::UnwatchUnit(unit)
			end
		end
		for i, unit in ipairs(order) do
			if not watched[unit] then
				self::WatchUnit(unit)
			end
		end
		updating = nil;
		self::RefreshUnits()
	]];
	ExpandToken = [[
		local token, remaining = ...;
		if not token or token == '' or not token:match('^%a[%a%d%-]*$') then return end
		local prefix, first, last, suffix = token:match('^(.-)(%d+)%-(%d+)(.*)$')
		if not first then
			if not token:find('-', 1, true) and not wanted[token] then
				wanted[token] = true
				order[#order + 1] = token
			end
			return
		end
		first, last = tonumber(first), tonumber(last)
		local width = last - first + 1
		remaining = remaining or 1024
		if width < 1 or width > remaining or last > 2147483647 then return end
		for i = first, last do
			self::ExpandToken(prefix..i..suffix, remaining / width)
		end
	]];
	WatchUnit = [[
		local unit = ...;
		local driver = '[@'..unit..',exists] 1; '..(self:GetAttribute('fallback') or 'nil');
		watched[unit] = true;
		units[unit] = tonumber((SecureCmdOptionParse(driver)));
		RegisterStateDriver(self, unit, driver)
	]];
	UnwatchUnit = [[
		local unit = ...;
		watched[unit], units[unit] = nil, nil;
		UnregisterStateDriver(self, unit)
	]];
	RefreshUnits = [[
		self::SortUnits()
		self::BroadcastUnits(...)
	]];
	SortUnits = [[
		sorted = wipe(sorted)
		for i, unit in ipairs(order) do
			if units[unit] then
				sorted[#sorted + 1] = unit;
			end
		end
	]];
	GetSortedUnits = [[
		local list = '';
		for i, unit in ipairs(sorted) do
			list = list .. unit .. ';';
		end
		return list;
	]];
	BroadcastUnits = [[
		local changedUnit = ...
		local list = self::GetSortedUnits()
		for name, consumer in pairs(CONSUMERS) do
			consumer::OnUnitPoolChanged(list, changedUnit)
		end
	]];
})

Pool:SetAttribute('_onattributechanged', CPAPI.ConvertSecureBody([[
	local unit = name:match('^state%-(.+)$');
	if not unit then return end;
	if ( unit == ']]..POOL_STATE..[[' ) then
		return self::SetPool(value)
	end
	if watched[unit] and units[unit] ~= value then
		units[unit] = value;
		if not updating then
			self::RefreshUnits(unit)
		end
	end
]]))

---------------------------------------------------------------
-- Consumers
---------------------------------------------------------------
function Pool:RegisterConsumer(consumer, name)
	local alreadyWatching = next(self.Consumers) ~= nil
	self.Consumers[name] = true;
	self:SetFrameRef('consumer', consumer)
	self:Run([[
		CONSUMERS[%q] = self:GetFrameRef('consumer')
	]], name)
	if alreadyWatching then
		self:Run([[ local list = self::GetSortedUnits(); local consumer = CONSUMERS[%q]; consumer::OnUnitPoolChanged(list) ]], name)
	else
		self:OnUnitPoolChanged()
	end
end

function Pool:UnregisterConsumer(name)
	self.Consumers[name] = nil;
	self:Run([[ CONSUMERS[%q] = nil ]], name)
	if not next(self.Consumers) then
		self:OnUnitPoolChanged()
	end
end

---------------------------------------------------------------
-- Pool driver
---------------------------------------------------------------
function Pool:GetPoolDriver(tokens)
	if not tokens:find('[', 1, true) then
		-- legacy pools carry no conditions and become one comma list
		return (tokens:gsub(';', ','));
	end
	local clauses, pending = {}, '';
	for condition, list in tokens:gmatch('(%b[])([^%[]*)') do
		list = list:gsub(';', ','):match('^%s*(.-)%s*$');
		if ( list == '' ) then
			pending = pending .. condition;
		else
			clauses[#clauses + 1] = pending .. condition .. ' ' .. list;
			pending = '';
		end
	end
	return table.concat(clauses, '; ');
end

function Pool:OnUnitPoolChanged()
	UnregisterStateDriver(self, POOL_STATE)
	self:SetAttribute('state-'..POOL_STATE, nil)
	if not next(self.Consumers) then return end;
	self:SetAttribute('fallback', db('unitHotkeyStaticMode') and '0' or 'nil')
	RegisterStateDriver(self, POOL_STATE, self:GetPoolDriver(db('unitHotkeyTokens')))
end

---------------------------------------------------------------
-- Callbacks
---------------------------------------------------------------
db:RegisterSafeCallbacks(Pool.OnUnitPoolChanged, Pool,
	'Settings/unitHotkeyTokens',
	'Settings/unitHotkeyStaticMode'
);
