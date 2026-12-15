local env, db, _, L = CPAPI.GetEnv(...);
local Settings = env:GetContextPanel();
local Renderer = {}; env.SettingsRenderer = Renderer;

-----------------------------------------------------------
-- Helpers
-----------------------------------------------------------
local SEP = GRAY_FONT_COLOR:WrapTextInColorCode(' | ');

local SEARCH_CHUNK_BUDGET_MS = 4;

function Renderer.MakeDivider()
	return env.Elements.Divider:New(8)
end

function Renderer.MakeHeader(text, collapsed)
	return env.Elements.Header:New(L(text), collapsed)
end

function Renderer.MakeTitle(text)
	return env.Elements.Title:New(L(text))
end

---------------------------------------------------------------
-- Interface
---------------------------------------------------------------
function Renderer:Init()
	self.providers = {}; -- Data providers for the settings index.
	self.mutators  = {}; -- Mutators for the settings index.
	self.callbacks = {}; -- Callbacks to respond to visibility changes.
	self.reportedFailures = {};
	assert(self.OnIndexChanged, 'Renderer must implement OnIndexChanged')
	assert(self.GetSearchTitle, 'Renderer must implement GetSearchTitle')
end

function Renderer:AddProvider(provider)
	-- Invoked with function(AddSetting, GetSortIndex, interface, index)
	-- Providers can return callback IDs to be registered.
	tinsert(self.providers, provider)
end

function Renderer:AddMutator(mutator)
	-- Mutators are called after the providers, so they can modify the
	-- data set after it has been created.
	tinsert(self.mutators, mutator)
end

function Renderer:GetIndex()
	if not self.index then
		return self:Reindex()
	end
	return self.index;
end

function Renderer:ReleaseCallbacks()
	for provider, callbacks in pairs(self.callbacks) do
		for event in pairs(callbacks) do
			db:UnregisterCallback(event, provider);
		end
	end
	wipe(self.callbacks);
end

function Renderer:ReleaseIndex()
	if self.index then
		self:ReleaseCallbacks()
		self.index = nil;
	end
end

---------------------------------------------------------------
-- Rendering
---------------------------------------------------------------
function Renderer:Render(provider, title, data, preferCollapsed, useDeviceEdit, flattened, headless)
	if not flattened then
		provider:Insert(self.MakeTitle(title))
	end

	-- Sort settings into types of elements, which determines
	-- the default category they are placed in.
	local base, advd, cvar, path, after, before, xtra = {}, {}, {}, {}, {}, {}, {};
	for _, dp in ipairs(data) do
		local target = base;
		if dp.field.advd then
			target = advd;
		elseif dp.field.cvar then
			target = cvar;
		elseif dp.field.path then
			target = path;
		elseif dp.field.after then
			target = after;
		elseif dp.field.before then
			target = before;
		elseif dp.field.xtra then
			target = xtra;
		end
		tinsert(target, dp)
	end

	local activeHeaders = {};
	-- Returns a pointer to a shared header, creating it if it does not exist.
	local function GetHeader(name, collapsed)
		if not activeHeaders[name] then
			 activeHeaders[name] = provider:Insert(self.MakeHeader(name, collapsed))
			 activeHeaders[name]:SetCollapsed(collapsed)
		end
		return activeHeaders[name];
	end

	-- Returns a pointer to the list for the current setting.
	local __ = flattened and function(_, setting)
		local list = setting.field.list;
		if list then
			return GetHeader(title..SEP..list, false)
		end
		return GetHeader(title, false)
	end or function(default, setting, collapsed)
		if setting.field.advd then collapsed = preferCollapsed end;
		if setting.field.expd then collapsed = false end;
		return GetHeader(setting.field.list or default, collapsed)
	end

	local hasDeviceSettings = not not next(path);
	local renderDeviceEdit  = useDeviceEdit and hasDeviceSettings;

	if renderDeviceEdit then
		provider:Insert(env.Elements.DeviceEdit:New())
		provider:Insert(self.MakeDivider())
	end

	-- Settings with unmet dependencies are not rendered. Every setting
	-- is assigned an ordinal within its header and tracked in a ledger,
	-- so that visibility changes can be reconciled without a re-render.
	local IsDatapointShown = env.Setting.IsDatapointShown;
	local ledger, ordinals = not flattened and {} or nil, {};

	local function InsertSetting(header, dp)
		if ledger then
			local ordinal = (ordinals[header] or 0) + 1;
			ordinals[header] = ordinal;
			ledger[dp] = { header = header, ordinal = ordinal };
			if IsDatapointShown(dp) then
				local node = header:Insert(dp.type:New(dp))
				node:GetData().ordinal = ordinal;
			end
		elseif IsDatapointShown(dp) then
			header:Insert(dp.type:New(dp))
		end
	end

	local allowHeadless = not flattened or headless;
	if allowHeadless and next(before) then
		for i, dp in ipairs(before) do
			if IsDatapointShown(dp) then
				provider:Insert(dp.type:New(dp))
			end
		end
		provider:Insert(self.MakeDivider())
	end
	if next(base) then
		for i, dp in ipairs(base) do
			InsertSetting(__(GENERAL, dp, false), dp)
		end
	end
	if hasDeviceSettings then
		for i, dp in ipairs(path) do
			InsertSetting(__(SYSTEM, dp, false), dp)
		end
	end
	if next(cvar) then
		for i, dp in ipairs(cvar) do
			InsertSetting(__(SYSTEM, dp, false), dp)
		end
	end
	if next(advd) then
		for i, dp in ipairs(advd) do
			InsertSetting(__(ADVANCED_LABEL, dp, preferCollapsed), dp)
		end
	end
	if allowHeadless and next(after) then
		for i, dp in ipairs(after) do
			if IsDatapointShown(dp) then
				provider:Insert(dp.type:New(dp))
			end
		end
	end
	if next(xtra) then
		for i, dp in ipairs(xtra) do
			InsertSetting(__(ADVANCED_LABEL, dp, preferCollapsed), dp)
		end
	end
	if ledger then
		self.dependencyLedger = ledger;
	end
	for _, header in pairs(activeHeaders) do
		header:Insert(self.MakeDivider())
	end

	-- Return true if a device select is necessary, but has not been added.
	return hasDeviceSettings and not useDeviceEdit;
end

function Renderer:OnSearch(text, onCompleted) text = text:lower();
	local interface = self:GetIndex()
	local MinEditDistance = CPAPI.MinEditDistance;

	local results = {};
	local function AddResult(main, head, data)
		local key = main..SEP..head;
		if not results[key] then
			results[key] = {};
		end
		tinsert(results[key], data);
	end

	local function TestString(str)
		return str and str:lower():find(text, 1, true);
	end

	local function FilterDatapoint(dp, sectionMatches)
		local field = dp.field;
		local name  = field.name;
		local excl  = field.excludeSearch;

		-- Cheap tests first; MinEditDistance is the expensive fallback.
		return not excl and (sectionMatches or TestString(name)
			or TestString(field.desc)
			or TestString(field.note)
			or TestString(field.list)
			or (name and MinEditDistance(name:lower(), text) < 3));
	end

	for main, group in env.table.spairs(interface) do
		for head, data in env.table.spairs(group) do
			local sectionMatches = TestString(main) or TestString(head)
			for _, dp in ipairs(data) do
				if FilterDatapoint(dp, sectionMatches) then
					AddResult(main, head, dp);
				end
			end
		end
	end

	self:CancelPendingSearch()

	local queue, needsDeviceEdit = {}, false;
	for main, group in env.table.spairs(results) do
		tinsert(queue, {main = main, group = group})
		for _, dp in ipairs(group) do
			if dp.field.path then
				needsDeviceEdit = true;
			end
		end
	end

	if not next(queue) then
		return onCompleted(self, nil);
	end

	local staging = CreateTreeDataProvider()
	staging:Insert(self.MakeTitle(self:GetSearchTitle()))
	if needsDeviceEdit then
		staging:Insert(env.Elements.DeviceEdit:New())
		staging:Insert(self.MakeDivider())
	end

	local preferCollapsed, useDeviceEdit, flattened = false, false, true;

	local index = 1;
	local function RenderChunk()
		local deadline = debugprofilestop() + SEARCH_CHUNK_BUDGET_MS;
		repeat -- at least one group per pass, to guarantee progress
			local entry = queue[index];
			if not entry then break end;
			self:Render(staging, entry.main, entry.group, preferCollapsed, useDeviceEdit, flattened)
			index = index + 1;
		until index > #queue or debugprofilestop() >= deadline;
		return index > #queue;
	end

	if RenderChunk() then
		return onCompleted(self, staging);
	end

	self._searchTicker = C_Timer.NewTicker(0, function(ticker)
		if RenderChunk() then
			self._searchTicker = ticker:Cancel();
			onCompleted(self, staging)
		end
	end)
end

function Renderer:CancelPendingSearch()
	if self._searchTicker then
		self._searchTicker = self._searchTicker:Cancel();
	end
end

do  local function SpliceNode(source, target)
		for _, node in ipairs(source:GetNodes()) do
			local copy = target:Insert(node:GetData())
			if node:IsCollapsed() then
				copy:SetCollapsed(true)
			end
			SpliceNode(node, copy)
		end
	end

	function Renderer.Splice(staging, target)
		SpliceNode(staging:GetRootNode(), target:GetRootNode())
	end
end

function Renderer:Reindex()
	local interface, sortIndex = {}, {};
	self.index = interface;

	self:ReleaseCallbacks()

	local function GetSortIndex(main, head, index)
		return max(sortIndex[main] and sortIndex[main][head] or 0, tonumber(index) or 0);
	end

	local function AddSetting(main, head, data)
		if type(main) ~= 'string' or type(head) ~= 'string' or type(data) ~= 'table'
			or type(data.field) ~= 'table' or not data.type then
			if not self.reportedFailures.invalidSetting and CPAPI.JournalFinding then
				self.reportedFailures.invalidSetting = true
				CPAPI.JournalFinding('configuration', 'INVALID_SETTING_ROW', 'Complete settings metadata',
					'Row skipped', 'confirmed failure', 'Settings.Reindex', 'warning')
			end
			return
		end
		if not interface[main] then
			interface[main], sortIndex[main] = {}, {};
		end
		if not interface[main][head] then
			interface[main][head] = {};
			sortIndex[main][head] = 0;
		end
		local store = interface[main][head];
		tinsert(store, data);
		sortIndex[main][head] = GetSortIndex(main, head, data.sort);
		return store;
	end

	local function runProvider(provider, i)
		local function invoke() return securecallfunction(provider, AddSetting, GetSortIndex, interface, i) end
		local ok, events = pcall(function() return {invoke()} end)
		if ok then return events end
		if not self.reportedFailures[provider] then
			self.reportedFailures[provider] = true
			if CPAPI.JournalFinding then
				CPAPI.JournalFinding('configuration', 'SETTINGS_INDEX_FAILED', 'Settings provider completed',
					i, 'confirmed failure', 'Settings.Reindex', 'error')
			end
			print('ConsolePort VR settings: ' .. tostring(events))
		end
	end

	for i, provider in ipairs(self.providers) do
		local callbacks = runProvider(provider, i)
		if callbacks and next(callbacks) then
			local callback = GenerateClosure(self.OnIndexChanged, self)
			for _, event in ipairs(callbacks) do
				if type(event) == 'string' then
					db:RegisterCallback(event, callback, provider)
					self.callbacks[provider] = self.callbacks[provider] or {}
					self.callbacks[provider][event] = true
				end
			end
		end
	end

	for _, group in pairs(interface) do
		for _, data in pairs(group) do
			table.sort(data, function(a, b)
				local aa, bb = tonumber(a.sort) or 0, tonumber(b.sort) or 0
				if aa ~= bb then return aa < bb end
				return tostring(a.varID) < tostring(b.varID)
			end)
		end
	end

	for i, mutator in ipairs(self.mutators) do
		runProvider(mutator, i)
	end

	return interface;
end

---------------------------------------------------------------
Mixin(Settings, Renderer):Init()
---------------------------------------------------------------