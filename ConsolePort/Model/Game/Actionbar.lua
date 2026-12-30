local ActionBarAPI, _, db = {
---------------------------------------------------------------
	Binding = {};
	Action = {
		['3']   = 'MULTIACTIONBAR3BUTTON%d';
		['4']   = 'MULTIACTIONBAR4BUTTON%d';
		['5']   = 'MULTIACTIONBAR2BUTTON%d';
		['6']   = 'MULTIACTIONBAR1BUTTON%d';
		['13']  = 'MULTIACTIONBAR5BUTTON%d';
		['14']  = 'MULTIACTIONBAR6BUTTON%d';
		['15']  = 'MULTIACTIONBAR7BUTTON%d';
		Default = 'ACTIONBUTTON%d';
		Abnormal = {
			[133] = 'ACTIONBUTTON1';
			[134] = 'ACTIONBUTTON2';
			[135] = 'ACTIONBUTTON3';
			[136] = 'ACTIONBUTTON4';
			[137] = 'ACTIONBUTTON5';
			[138] = 'ACTIONBUTTON6';
			[CPAPI.ExtraActionButtonID] = 'EXTRAACTIONBUTTON1';
		};
	};
	Widget = {
		['3']   = 'MultiBarRightButton%d';
		['4']   = 'MultiBarLeftButton%d';
		['5']   = 'MultiBarBottomRightButton%d';
		['6']   = 'MultiBarBottomLeftButton%d';
		['13']  = 'MultiBar5Button%d';
		['14']  = 'MultiBar6Button%d';
		['15']  = 'MultiBar7Button%d';
		Default = 'ActionButton%d';
		Abnormal = {
			[133] = 'OverrideActionBarButton1';
			[134] = 'OverrideActionBarButton2';
			[135] = 'OverrideActionBarButton3';
			[136] = 'OverrideActionBarButton4';
			[137] = 'OverrideActionBarButton5';
			[138] = 'OverrideActionBarButton6';
			[CPAPI.ExtraActionButtonID] = 'ExtraActionButton1';
		};
	};
	PageExt = { 13, 14, 15 };
	Gamepad = CPAPI.IsCamelotVersion and {
		First     = 181;
		Last      = 360;
		Width     = 8;
		Bars      = 21;
		BarOffset = 100;
		Quick     = { Bar = 31; Count = 3 };
		Order     = {};
		Sets      = { Count = 3; Size = 28; Lead = 4 };
		Stance    = { Bar = 10; Count = 5 };
		Format    = 'CLICK ConsolePortGamepadBar%dSlot%d:LeftButton';
		Widget    = 'ConsolePortGamepadBar%dSlot%d';
		Slots     = {};
		Index     = {};
		Set       = {};
	} or nil;
	Lookup = {
		Buttons = {};
		Ignore  = {};
		Stances = {};
		Types   = {
			Button = true;
			CheckButton = true;
		};
	};
}, ...;
db:Register('Actionbar', ActionBarAPI)

---------------------------------------------------------------
-- Gamepad slot layout
---------------------------------------------------------------
-- Gamepad storage is three sets of 4 + 8 + 8 + 8 slots, then
-- bars of 8. The three groups of 4 are the quick bars, every
-- other bar is 8 wide: d-pad slots first, face slots second.
if ActionBarAPI.Gamepad then
	local gp = ActionBarAPI.Gamepad;
	local sets, bar = gp.Sets, 0;

	local function Assign(bar, first, count)
		local barID = gp.BarOffset + bar;
		local slots = gp.Slots[barID] or {};
		gp.Slots[barID] = slots;
		for slot = first, first + count - 1 do
			slots[#slots + 1] = slot;
			gp.Index[slot] = { barID, #slots };
		end
	end

	for set = 0, sets.Count - 1 do
		local first = gp.First + ( set * sets.Size );
		Assign(gp.Quick.Bar + set, first, sets.Lead)
		gp.Set[gp.BarOffset + gp.Quick.Bar + set] = set + 1;
		for offset = sets.Lead, sets.Size - 1, gp.Width do
			bar = bar + 1;
			Assign(bar, first + offset, gp.Width)
			gp.Set[gp.BarOffset + bar] = set + 1;
		end
	end
	for first = gp.First + ( sets.Count * sets.Size ), gp.Last, gp.Width do
		bar = bar + 1;
		Assign(bar, first, gp.Width)
	end
	assert(bar == gp.Bars, 'Gamepad bar layout does not match the bar count.')
	for quick = gp.Quick.Bar, gp.Quick.Bar + gp.Quick.Count - 1 do
		gp.Order[#gp.Order + 1] = quick;
	end
	for index = 1, gp.Bars do
		gp.Order[#gp.Order + 1] = index;
	end
end

---------------------------------------------------------------
-- Custom bars
---------------------------------------------------------------
-- A custom bar is a run of slots from any starting slot. The
-- bar ID carries the width and the first slot.
local CUSTOM_SPAN = 1000;
local CUSTOM_BARS = {
	{ NUM_ACTIONBAR_BUTTONS, 1000 };
	{ 8, 2000 };
	{ 4, 3000 };
};

function ActionBarAPI:GetCustomBarID(width, start)
	for _, custom in ipairs(CUSTOM_BARS) do
		if ( custom[1] == width and start >= 1 and start + width <= CUSTOM_SPAN ) then
			return custom[2] + start;
		end
	end
end

-- @return width, start : nil if the bar is not a custom bar
function ActionBarAPI:GetCustomBar(barID)
	for _, custom in ipairs(CUSTOM_BARS) do
		if ( barID > custom[2] and barID < custom[2] + CUSTOM_SPAN ) then
			return custom[1], barID - custom[2];
		end
	end
end

---------------------------------------------------------------
-- Action buttons, IDs, and bindings
---------------------------------------------------------------
function ActionBarAPI:IsGamepadBar(barID)
	local gp = self.Gamepad;
	return gp and gp.Slots[barID] ~= nil;
end

function ActionBarAPI:IsGamepadSlot(id)
	local gp = self.Gamepad;
	return gp and gp.Index[id] ~= nil;
end

function ActionBarAPI:IsQuickBar(barID)
	local gp = self.Gamepad;
	local first = gp and gp.BarOffset + gp.Quick.Bar;
	return first and barID >= first and barID < first + gp.Quick.Count or false;
end

function ActionBarAPI:GetSlots(barID)
	local gp = self.Gamepad;
	local slots = gp and gp.Slots[barID];
	if slots then return slots end;
	slots = {};
	for index = 1, self:GetBarWidth(barID) do
		slots[index] = self:GetSlotID(barID, index);
	end
	return slots;
end

-- @return number : the bar's number within its own kind
function ActionBarAPI:GetBarNumber(barID)
	local gp = self.Gamepad;
	if self:IsQuickBar(barID) then
		return barID - gp.BarOffset - gp.Quick.Bar + 1;
	elseif self:IsGamepadBar(barID) then
		return barID - gp.BarOffset;
	end
	return barID;
end

function ActionBarAPI:IsGamepadStanceBar(barID)
	local gp = self.Gamepad;
	return gp and barID >= gp.BarOffset + gp.Stance.Bar
		and barID < gp.BarOffset + gp.Stance.Bar + gp.Stance.Count;
end

function ActionBarAPI:GetBarWidth(barID)
	local gp = self.Gamepad;
	local slots = gp and gp.Slots[barID];
	return slots and #slots or self:GetCustomBar(barID) or NUM_ACTIONBAR_BUTTONS;
end

function ActionBarAPI:GetSlotID(barID, index)
	local gp = self.Gamepad;
	local slots = gp and gp.Slots[barID];
	if slots then
		return slots[index];
	end
	local width, start = self:GetCustomBar(barID)
	if width then
		return ( index <= width ) and ( start + index - 1 ) or nil;
	end
	return ((barID - 1) * NUM_ACTIONBAR_BUTTONS) + index;
end

-- @return set : Blizzard's gamepad set the bar is stored in, if any
function ActionBarAPI:GetBarSet(barID)
	local gp = self.Gamepad;
	return gp and gp.Set[barID];
end

-- @param limit : number of slots to describe, the whole bar by default
-- @return text : 'Slots 185-192, set 1'
function ActionBarAPI:GetSlotText(barID, limit)
	local slots, ranges = self:GetSlots(barID), {};
	local count = math.min(#slots, limit or #slots);
	local first, last = slots[1], slots[1];
	for index = 2, count + 1 do
		local slot = ( index <= count ) and slots[index] or nil;
		if ( slot ~= last + 1 ) then
			ranges[#ranges + 1] = ( first == last ) and tostring(first) or ('%d-%d'):format(first, last);
			first = slot;
		end
		last = slot;
	end
	local text, set = table.concat(ranges, ', '), self:GetBarSet(barID);
	if set then
		return db.Locale('Slots %s, set %d', text, set);
	end
	return db.Locale('Slots %s', text);
end

function ActionBarAPI:GetSlotRange(barID)
	return self:GetSlotID(barID, 1), self:GetSlotID(barID, self:GetBarWidth(barID));
end

function ActionBarAPI:GetGamepadBarID(bar)
	local gp = self.Gamepad;
	return gp and gp.BarOffset + bar;
end

-- @param page  : action bar page to read the slot on, the live page without one
-- @param layer : layer prefix held on that page
-- @return slot : slot the button shows, nil under a special page
function ActionBarAPI:GetTransposedSlot(id, page, layer)
	if page then
		local barID, index = self:GetFormattedIDs(id)
		local target = db.Wiring:GetBarForPage(barID, page, layer)
		return target and self:GetSlotID(target, index);
	end
	if ( id <= NUM_ACTIONBAR_BUTTONS ) then
		return id + ((db.Pager:GetCurrentPage() - 1) * NUM_ACTIONBAR_BUTTONS);
	end
	local barID, index = self:GetFormattedIDs(id)
	if self:IsGamepadBar(barID) then
		return self:GetSlotID(db.Wiring:GetActiveBar(barID), index);
	end
	return id;
end

function ActionBarAPI:GetExportableBars()
	local bars = {};
	for barID = 1, 10 do bars[#bars + 1] = barID end;
	local gp = self.Gamepad;
	if gp then
		for _, k in ipairs(gp.Order) do bars[#bars + 1] = gp.BarOffset + k end;
	end
	return bars;
end

function ActionBarAPI:IsExportableBar(barID)
	return ( barID >= 1 and barID <= 10 ) or self:IsGamepadBar(barID);
end

function ActionBarAPI:GetGamepadBinding(binding)
	local gp = self.Gamepad;
	local slot = gp and self.Binding[binding];
	if not slot or self:IsGamepadSlot(slot) then return end;
	local barID, index = self:GetFormattedIDs(slot)
	local map = self.KeyboardToGamepad[barID];
	if not map then return end;
	if ( index <= gp.Width ) then
		return gp.Format:format(map[1], index);
	end
	return gp.Format:format(map[2], map[3] + index - gp.Width - 1);
end

function ActionBarAPI:GetFormattedIDs(id, transpose)
	local gp = self.Gamepad;
	local entry = gp and gp.Index[id];
	if entry then
		local barID, index = entry[1], entry[2];
		if transpose then
			barID = db.Wiring:GetActiveBar(barID);
		end
		return barID, index;
	end
	local barID = math.ceil(id / NUM_ACTIONBAR_BUTTONS)
	local modID = id % NUM_ACTIONBAR_BUTTONS
	if ( barID == 1 ) and transpose then
		barID = db.Pager:GetCurrentPage()
	end
	return barID, (modID == 0 and NUM_ACTIONBAR_BUTTONS) or modID
end

-- Keyboard bar to gamepad bars: buttons 1-8 land on the first bar,
-- buttons 9-12 on the second, starting at the given slot.
ActionBarAPI.KeyboardToGamepad = {
	[1]  = { 1,  31, 1 };
	[5]  = { 2,  15, 1 };
	[6]  = { 3,  15, 5 };
	[2]  = { 16, 18, 1 };
	[3]  = { 17, 18, 5 };
	[4]  = { 19, 21, 1 };
	[13] = { 20, 21, 5 };
};

function ActionBarAPI:GetMappedValue(id, map)
	local barID, btnID = self:GetFormattedIDs(id)
	local binding = rawget(map, tostring(barID))
	if binding then
		return binding:format(btnID)
	end
	return rawget(map, 'Abnormal')[id] or rawget(map, 'Default'):format(btnID)
end

CPAPI.Proxy(ActionBarAPI.Action, function(self, id)
	return ActionBarAPI:GetMappedValue(id, self)
end)

CPAPI.Proxy(ActionBarAPI.Widget, function(self, id)
	return _G[ActionBarAPI:GetMappedValue(id, self)]
end)

-- Give default UI action buttons their correct action IDs.
-- This is to make it easier to distinguish action buttons,
-- since action bar addons use this attribute to perform actions.
-- Blizzard's own system does not use the attribute by default,
-- instead resorting to table keys/:GetID() to determine correct action.
-- Assigning the attribute manually unifies default UI with addons.
for i=CPAPI.ExtraActionButtonID, 1, -1 do
	local button = ActionBarAPI.Widget[i]
	if button then
		ActionBarAPI.Binding[ActionBarAPI.Action[i]] = i
		button:SetAttributeNoHandler('action', i)
	end
end

---------------------------------------------------------------
-- Action button / action bar caching
---------------------------------------------------------------
-- Used to find action bars and action buttons from various
-- sources, to extend their hotkey functionality or cache them
-- on handlers for later manipulation.
do
	local VALID_BUTTON_TYPE = ActionBarAPI.Lookup.Types;
	local IGNORE_FRAMES     = ActionBarAPI.Lookup.Ignore;
	local IsFrameWidget     = C_Widget.IsFrameWidget;
	local IsRestricted      = CPAPI.IsObjectRestricted;
	local Frame             = GetFrameMetatable().__index;
	local Scrub             = CPAPI.Scrub;

	-- Helpers:
	local function GetContainer(this)
		local parent = Frame.GetParent(this)
		return (not parent or parent == UIParent) and this or GetContainer(parent)
	end

	local function ValidateActionID(this)
		if not Scrub(Frame.IsProtected(this)) then return end
		if not VALID_BUTTON_TYPE[Scrub(Frame.GetObjectType(this))] then return end
		return Scrub(Frame.GetAttribute(this, 'action'))
	end

	local function IsActionButton(this, action)
		return action and tonumber(action) and Frame.GetAttribute(this, 'type') == 'action'
	end

	-- Callbacks:
	local function CacheActionButton(cache, this, action)
		cache[this] = action
		return false -- continue when found
	end

	local function CacheActionBar(cache, this)
		local container  = GetContainer(this)
		cache[container] = Frame.GetDebugName(container)
		return true -- break when found
	end

	-- Scanner:
	local FindActionButtons;
	local function ScanChildren(callback, cache, ...)
		for i = 1, select('#', ...) do
			FindActionButtons(callback, cache, (select(i, ...)))
		end
		return cache
	end

	function FindActionButtons(callback, cache, this)
		if not IsFrameWidget(this) or IsRestricted(this) or IGNORE_FRAMES[this] then return cache end
		-------------------------------------
		local action = ValidateActionID(this)
		if IsActionButton(this, action) and callback(cache, this, action) then
			return cache
		end
		return ScanChildren(callback, cache, Frame.GetChildren(this))
	end

	---------------------------------------------------------------
	-- Get all buttons that look like action buttons
	---------------------------------------------------------------
	function ActionBarAPI:GetActionButtons(asTable, parent)
		local buttons = FindActionButtons(CacheActionButton, {}, parent or UIParent)
		if asTable then return buttons end
		return pairs(buttons)
	end

	---------------------------------------------------------------
	-- Get all container frames that look like action bars
	---------------------------------------------------------------
	function ActionBarAPI:GetActionBars(asTable, parent)
		local bars = FindActionButtons(CacheActionBar, {}, parent or UIParent)
		if asTable then return bars end
		return pairs(bars)
	end

	function ActionBarAPI:SetIgnoreFrameForActionLookup(frame, enabled)
		IGNORE_FRAMES[frame] = enabled or nil
	end

	---------------------------------------------------------------
	-- Database proxy
	---------------------------------------------------------------
	CPAPI.Proxy(ActionBarAPI.Lookup.Buttons, function(self, id)
		local matches = {}
		for button, action in ActionBarAPI:GetActionButtons() do
			if (action == id) then -- TODO: handle paging
				matches[#matches+1] = button
			end
		end
		return matches
	end)
end

---------------------------------------------------------------
-- Stance bar info caching
---------------------------------------------------------------
-- Since there is no API to reliably map bonus bar indices to
-- shapeshift forms, we cache the spell IDs of the forms when
-- they are active, and use that to look them up later.
do
	local function MakeStanceCacheKey(bonusBarIndex, specOrClassID)
		-- Shift bonusBarIndex 16 bits left, then OR with specOrClassID (assuming both are <= 0xFFFF)
		return bit.lshift(bonusBarIndex or 0, 16) + (specOrClassID or 0)
	end

	CPAPI.Proxy(ActionBarAPI.Lookup.Stances, function(_, bonusBarIndex)
		if ActionBarAPI:IsGamepadStanceBar(bonusBarIndex) then
			local gp = ActionBarAPI.Gamepad;
			bonusBarIndex = NUM_ACTIONBAR_PAGES + (bonusBarIndex - gp.BarOffset - gp.Stance.Bar + 1);
		end
		bonusBarIndex = bonusBarIndex == 0 and GetBonusBarIndex() or bonusBarIndex;
		local key = MakeStanceCacheKey(bonusBarIndex, CPAPI.GetSpecialization())
		local spellID = db.Shared:GetData(0, key)
		if spellID and spellID > 0 then
			return CPAPI.GetSpellInfo(spellID)
		end
	end)

	db:RegisterCallback('OnUpdateShapeshiftForm', function(_, spellID, bonusBarIndex)
		if not spellID or bonusBarIndex == 0 or bonusBarIndex > 10 then return end;
		local key = MakeStanceCacheKey(bonusBarIndex, CPAPI.GetSpecialization())
		if db.Shared:GetData(0, key) == spellID then return end;
		db.Shared:SaveData(0, key, spellID)
		db:TriggerEvent('OnShapeshiftFormInfoChanged', bonusBarIndex, spellID)
	end, ActionBarAPI)
end

---------------------------------------------------------------
-- Action bar page map (and evaluator whether pages are shown)
---------------------------------------------------------------
ActionBarAPI.Pages = {
	CPAPI.Callable({01, 06, 05, 03, 04}, CPAPI.Static(true));
	CPAPI.Callable(ActionBarAPI.PageExt, CPAPI.Static(true));
	CPAPI.Callable({07, 08, 09, 10    }, function() return GetNumShapeshiftForms() > 0 or db('bindingShowExtraBars') end);
	CPAPI.Callable({11                }, function() return not not next(C_MountJournal.GetCollectedDragonridingMounts()) end);
	CPAPI.Callable({02                }, function()
		return db('bindingShowExtraBars')
			or db.Gamepad:GetBindingKey('CLICK ConsolePortPager:2')
			or db.Gamepad:GetBindingKey('ACTIONPAGE2')
			or db.Gamepad:GetBindingKey('NEXTACTIONPAGE')
			or db.Gamepad:GetBindingKey('PREVIOUSACTIONPAGE')
	end);
};

ActionBarAPI.Names = {
	-- Sets
	[ActionBarAPI.Pages[1]] = PRIMARY;
	[ActionBarAPI.Pages[2]] = BINDING_HEADER_MULTIACTIONBAR;
	[ActionBarAPI.Pages[3]] = BINDING_HEADER_MULTIACTIONBAR;
	[ActionBarAPI.Pages[4]] = MOUNT_JOURNAL_FILTER_DRAGONRIDING or 'Dragonriding';
	[ActionBarAPI.Pages[5]] = BINDING_HEADER_MULTIACTIONBAR;
	-- Individual pages
	Pages = {
		[02] = 'Page 2';
		[07] = { 'Form %d', 1 };
		[08] = { 'Form %d', 2 };
		[09] = { 'Form %d', 3 };
		[10] = { 'Form %d', 4 };
		[11] = 'Dragon';
	};
}

ActionBarAPI.KeyboardPrimary = ActionBarAPI.Pages[1];
ActionBarAPI.GamepadPrimary  = ActionBarAPI.Pages[1];

function ActionBarAPI:GetPrimarySet(barID)
	return self:IsGamepadBar(barID) and self.GamepadPrimary or self.KeyboardPrimary;
end

function ActionBarAPI:GetPrimaryName(barID)
	return self.Names[self:GetPrimarySet(barID)];
end

function ActionBarAPI:GetPrimaryGroupID(barID)
	return tIndexOf(self.Pages, self:GetPrimarySet(barID)) or 1;
end

if ActionBarAPI.Gamepad then
	local gp, Pages, Names = ActionBarAPI.Gamepad, ActionBarAPI.Pages, ActionBarAPI.Names;
	local function Bars(from, to)
		local bars = {};
		for k = from, to do bars[#bars + 1] = gp.BarOffset + k end;
		return bars;
	end
	local keyboard = db.Locale('Keyboard');
	for _, set in ipairs(Pages) do
		Names[set] = ('%s: %s'):format(keyboard, Names[set]);
	end
	local quick = Bars(gp.Quick.Bar, gp.Quick.Bar + gp.Quick.Count - 1)
	for n, barID in ipairs(quick) do
		Names.Pages[barID] = { 'Quick Bar %d', n };
	end
	local stance = Bars(gp.Stance.Bar, gp.Stance.Bar + gp.Stance.Count - 1)
	local extra  = Bars(gp.Stance.Bar + gp.Stance.Count, gp.Bars)
	local groups, perSet = {}, ( gp.Stance.Bar - 1 ) / gp.Sets.Count;
	for set = 1, gp.Sets.Count do
		local first = ( set - 1 ) * perSet + 1;
		local bars = Bars(first, first + perSet - 1)
		tinsert(bars, 1, quick[set])
		groups[set] = CPAPI.Callable(bars, CPAPI.Static(true));
		Names[groups[set]] = db.Locale('Set %d', set);
	end
	ActionBarAPI.GamepadPrimary = groups[1];
	groups[#groups + 1] = CPAPI.Callable(stance, function()
		return GetNumShapeshiftForms() > 0 or db('bindingShowExtraBars')
	end);
	Names[groups[#groups]] = db.Locale('Stances and Forms');
	groups[#groups + 1] = CPAPI.Callable(extra, CPAPI.Static(true));
	Names[groups[#groups]] = db.Locale('Gamepad Extra Bars');
	for i, group in ipairs(groups) do
		tinsert(Pages, i, group)
	end
	for k = 1, gp.Bars do
		Names.Pages[gp.BarOffset + k] = { 'Gamepad Bar %d', k };
	end
	for n, barID in ipairs(stance) do
		Names.Pages[barID] = { 'Form %d', n };
	end
end

local PAGE_ACTION_ICON = 6033345;
local PAGE_ACTION_BODY = '/changeactionbar %d';

ActionBarAPI.NumPageActions = 5;

---------------------------------------------------------------
-- @brief Get the action that changes the action bar page
-- @param page: action bar page (number)
-- @return name: display name (string)
-- @return texture: icon file ID (number)
-- @return macrotext: slash command (string)
function ActionBarAPI:GetPageAction(page)
	return _G['BINDING_NAME_ACTIONPAGE'..page],
		PAGE_ACTION_ICON + page,
		PAGE_ACTION_BODY:format(page);
end

-- @return label : the bar's own name, whatever stance fills it
function ActionBarAPI:GetBarLabel(barID)
	local data = self.Names.Pages[barID];
	if ( type(data) == 'table' ) then return db.Locale(unpack(data)) end;
	return data and db.Locale(data);
end

CPAPI.Proxy(ActionBarAPI.Names, function(self, id)
	-- Check for stance name first
	local data = ActionBarAPI.Lookup.Stances[id];
	if data then return data.name end;
	-- Check for defined page name
	data = self.Pages[id];
	if ( type(data) == 'table' ) then return db.Locale(unpack(data)) end;
	if data then return db.Locale(data) end;
	-- Arbitrary page name, numbered within the bar's own slot set
	local displayID, isGamepad = 0, ActionBarAPI:IsGamepadBar(id);
	for _, pages in ipairs(ActionBarAPI.Pages) do
		if ( pages() and ActionBarAPI:IsGamepadBar(pages[1]) == isGamepad ) then
			for _, page in ipairs(pages) do
				displayID = displayID + 1;
				if (page == id) then
					return ('%s %d'):format(db.Locale('Bar'), displayID)
				end
			end
		end
	end
end)