---------------------------------------------------------------
-- Stack functionality for UI cursor
---------------------------------------------------------------
-- Keeps a stack of frames to control with the D-pad when they
-- are visible on screen. See Cursor.lua.

local env, db, DEFAULT = CPAPI.GetEnv(...)
---------------------------------------------------------------
local pairs, next, unravel = pairs, next, db.table.unravel;
local isLocked, isObstructed;
---------------------------------------------------------------
local Stack = db:Register('Stack', CPAPI.CreateEventHandler({'Frame', '$parentUIStackHandler', ConsolePort}, {
	'PLAYER_REGEN_DISABLED',
}, {
	Registry = {};
}), true);
local GetPoint, IsAnchoringRestricted, IsVisible = Stack.GetPoint, Stack.IsAnchoringRestricted, Stack.IsVisible;

---------------------------------------------------------------
local function GetFrameWidget(frame)
	if C_Widget.IsFrameWidget(frame) then
		return frame;
	elseif type(frame) == 'string' and C_Widget.IsFrameWidget(_G[frame]) then
		return _G[frame];
	end
end

local function GetFrameName(frame)
	if type(frame) == 'string' then
		return frame;
	elseif C_Widget.IsFrameWidget(frame) and not frame:IsForbidden() then
		local fname = frame:GetDebugName();
		if not fname then return end
		-- Reject anonymous frames whose debug name contains the object pointer,
		-- since they cannot be reliably tracked across sessions.
		local ptr = tostring(frame):match('%x+$');
		if not ptr or not fname:lower():find(ptr:lower():gsub('^0+', ''), 1, true) then
			return fname;
		end
	end
end

---------------------------------------------------------------
-- Core state management
---------------------------------------------------------------
do local tracked, visible, buffer, hooks, watchers, obstructors = {}, {}, {}, {}, {}, {};
	local hookedWidgets = setmetatable({}, {__mode = 'k'})
	local discoveryDisabled = {}
	local visibilityPending, notificationPending

	---------------------------------------------------------------
	-- Visibility tracking
	---------------------------------------------------------------
	local function nativeFocus()
		if not CPAPI.IsNativeNavigationActive() then return end
		local manager = GamepadMode and GamepadMode.FrameControlsManager
		local remembered = manager and manager.GetActiveFrame and manager:GetActiveFrame()
		local smart = SmartNavigation and SmartNavigation:GetActiveFrame()
		return manager and manager.isUIFocused and remembered or smart, remembered
	end

	local function isNativelyNavigated(widget)
		local root = nativeFocus();
		if not root then return false end;
		while widget and not widget:IsForbidden() do
			if widget == root then return true end;
			widget = widget:GetParent()
		end
		return false;
	end

	Stack.IsNativeNode = isNativelyNavigated;

	local function checkVisible(widget)
		visible[widget] = (
			not widget:IsForbidden()
			and not IsAnchoringRestricted(widget)
			and CPAPI.Scrub(IsVisible(widget))
			and CPAPI.Scrub((GetPoint(widget)))
			and not isNativelyNavigated(widget)
		) or nil;
	end

	local function flushVisibility()
		visibilityPending = nil
		for widget in pairs(buffer) do
			buffer[widget] = nil
			if tracked[widget] then checkVisible(widget) end
		end
		Stack:UpdateFrames()
	end

	local function scheduleVisibilityUpdate(widget)
		buffer[widget] = true
		if visibilityPending then return end
		visibilityPending = true
		RunNextFrame(flushVisibility)
	end

	-- OnShow:
	-- Use C_Timer.After to circumvent omitting frames that set their points on show.
	-- Check for point because frames can be visible but not drawn.
	local function showHook(self)
		if tracked[self] then
			scheduleVisibilityUpdate(self)
		end
	end

	-- OnHide:
	-- Use C_Timer.After to circumvent node jumping when closing multiple frames,
	-- which leads to the cursor ending up in an unexpected place on re-show.
	-- E.g. close 5 bags, cursor was in 1st bag, ends up in 5th bag on re-show.
	local function hideHook(self, force)
		if tracked[self] and (force or visible[self]) then
			scheduleVisibilityUpdate(self)
		end
	end

	---------------------------------------------------------------
	-- Hook management
	---------------------------------------------------------------
	local function addHook(widget, script, hook)
		local mt = getmetatable(widget)
		local ix = mt and mt.__index;
		local fn = type(ix) == 'table' and ix[script];
		if type(fn) == 'function' and fn ~= CPAPI.Index(UIParent)[script]
			and not (hooks[ix] and hooks[ix][script]) then
			hooksecurefunc(ix, script, hook)
			hooks[ix] = hooks[ix] or {}
			hooks[ix][script] = true
		end
		if widget.HookScript then
			widget:HookScript(('On%s'):format(script), hook)
		end
	end

	local function writePassThrough(widget, state)
		if not widget:IsForbidden() then widget:SetAttribute(env.Attributes.PassThrough, state) end
	end

	local function setPassThrough(widget, state)
		db:RunSafe(writePassThrough, widget, state)
	end

	---------------------------------------------------------------
	-- Track / untrack a resolved widget
	---------------------------------------------------------------
	local function trackWidget(widget)
		if not hookedWidgets[widget] then
			addHook(widget, 'Show', showHook)
			addHook(widget, 'Hide', hideHook)
			hookedWidgets[widget] = true
		end
		if not tracked[widget] then setPassThrough(widget, true) end
		tracked[widget] = true;
		checkVisible(widget)
	end

	local function untrackWidget(widget)
		if tracked[widget] then
			visible[widget] = nil;
			tracked[widget] = nil;
			buffer[widget] = nil
			if not widget:IsForbidden() then setPassThrough(widget, nil) end
		end
	end

	---------------------------------------------------------------
	-- SetFrame: unified frame state management
	---------------------------------------------------------------
	-- @param frame : frame reference (string or widget)
	-- @param state : true (enabled), false (disabled), or nil (reset)
	-- @param owner : registry set key (defaults to addon name)
	function Stack:SetFrame(frame, state, owner)
		local fname = GetFrameName(frame);
		if not fname then return end;

		-- Update registry
		local key = owner or DEFAULT;
		self.Registry[key] = self.Registry[key] or {};
		self.Registry[key][fname] = state;
		discoveryDisabled[fname] = state == false or nil

		-- Update runtime tracking
		local widget = GetFrameWidget(frame)
		watchers[fname] = nil
		if widget then
			local wasVisible = visible[widget]
			if state and not widget:IsForbidden() then
				trackWidget(widget)
			else
				untrackWidget(widget)
			end
			if wasVisible ~= visible[widget] then self:UpdateFrames() end
			return true;
		elseif state then
			watchers[fname] = true;
		end
	end

	---------------------------------------------------------------
	-- Flush: re-check visibility of a single tracked frame
	---------------------------------------------------------------
	function Stack:Flush(frame)
		if not tracked[frame] then return end;
		local wasVisible = visible[frame];
		checkVisible(frame)
		if wasVisible ~= visible[frame] then
			self:UpdateFrames()
		end
	end

	---------------------------------------------------------------
	-- LoadAddonFrames: load tracked frames for a given addon
	---------------------------------------------------------------
	function Stack:LoadAddonFrames(addonName)
		local frames = db('Stack/Registry/'..addonName)
		if ( type(frames) == 'table' ) then
			for frame, state in pairs(frames) do
				self:SetFrame(frame, state, addonName)
			end
		end
	end

	---------------------------------------------------------------
	-- Obstructor management
	---------------------------------------------------------------
	function Stack:SetCursorObstructor(idx, state)
		if idx then
			obstructors[idx] = state or nil;
			local blocked = not not next(obstructors)
			if blocked == not not isObstructed then return end
			isObstructed = blocked
			if not isObstructed then
				self:UpdateFrames()
			else
				db.Cursor:OnStackChanged(false)
			end
		end
	end

	if CPAPI.IsRetailVersion or CPAPI.IsCamelotVersion then
		db:RegisterCallback('OnRadialShown', function(self, shown, ring)
			self:SetCursorObstructor(ring, shown)
		end, Stack)
	end

	function Stack:IsCursorObstructed()
		return isObstructed
	end

	---------------------------------------------------------------
	-- Core toggle
	---------------------------------------------------------------

	---------------------------------------------------------------
	-- ToggleGroup: enable/disable a group of frames
	---------------------------------------------------------------
	function Stack:ToggleGroup(group, enabled, skipUpdate)
		for _, frame in ipairs(group) do
			self:SetFrame(frame, not not enabled)
		end
		if not skipUpdate then
			self:UpdateFrames()
		end
	end

	---------------------------------------------------------------
	-- UpdateFrames: notify cursor of visible frame changes
	---------------------------------------------------------------
	-- Combat can end after a panel's show hook but before the cursor unlocks.
	function Stack:RefreshAfterCombat()
		if InCombatLockdown() then return end
		isLocked = false
		for widget in pairs(tracked) do checkVisible(widget) end
		self:UpdateFrames()
		return next(visible) ~= nil
	end

	if CPAPI.IsCamelotVersion then
		function Stack:GetForeverPanel()
			if not CPAPI.IsNativeNavigationActive() then return end
			local active, remembered = nativeFocus()
			if active then return nil, nil, true end
			-- Native may remember a panel while input has been returned to gameplay.
			if remembered and not remembered:IsForbidden() and remembered:IsVisible() then return nil, nil, true end
			local menu = Menu and Menu.GetManager and Menu.GetManager():GetOpenMenu()
			if menu and visible[menu] then return menu, true end
			for _, name in ipairs(env.StaticPopupStack or {}) do
				local popup = _G[name]
				if popup and visible[popup] then return popup, true end
			end
			for _, name in ipairs(env.ForeverPanelRoots or {}) do
				local panel = _G[name]
				if panel and visible[panel] then return panel end
			end
			for i = 1, NUM_CONTAINER_FRAMES or 13 do
				local bag = _G['ContainerFrame'..i]
				if bag and visible[bag] then return bag end
			end
		end

		local function refreshOwnership()
			for widget in pairs(tracked) do checkVisible(widget) end
			Stack:UpdateFrames()
		end
		local schedule = CPAPI.Debounce(function() db:RunSafe(refreshOwnership) end, Stack)
		local function refresh() schedule() end
		db:RegisterCallback('OnNativeNavigationChanged', refresh, Stack)
		if EventRegistry then EventRegistry:RegisterCallback('Gamepad.RefreshFrameFocus', refresh, Stack) end
		EventUtil.ContinueOnAddOnLoaded('Blizzard_GamepadSmartNavigation', function()
			if SmartNavigation then
				hooksecurefunc(SmartNavigation, 'SetActiveFrame', refresh)
				SmartNavigation:HookScript('OnHide', refresh)
			end
		end)
	end

	local function notifyCursor()
		if isLocked or isObstructed or InCombatLockdown() or visibilityPending then
			notificationPending = nil
			return
		end
		Stack:UpdateFrameTracker()
		notificationPending = nil
		db.Cursor:OnStackChanged(not not next(visible))
	end

	function Stack:UpdateFrames()
		if isLocked or isObstructed or notificationPending then return end
		notificationPending = true
		RunNextFrame(notifyCursor)
	end

	---------------------------------------------------------------
	-- Visible frame queries
	---------------------------------------------------------------
	function Stack:GetVisibleCursorFrames()
		return unravel(visible)
	end

	function Stack:GetVisibleOwner(node)
		local wasTracked
		while node and not node:IsForbidden() do
			if visible[node] then return node end
			if hookedWidgets[node] then wasTracked = true end
			node = node:GetParent()
		end
		return nil, wasTracked
	end

	---------------------------------------------------------------
	-- Frame discovery
	---------------------------------------------------------------
	-- Scans frame managers (UIPanelWindows, UISpecialFrames, etc.)
	-- and adds newly discovered frames to the stack.

	local function TryDiscoverFrame(self, frame)
		local widget = GetFrameWidget(frame)
		if widget and (widget:IsForbidden() or tracked[widget]) then return end;
		local fname = GetFrameName(frame)
		if not fname or discoveryDisabled[fname] then return end
		local set = self.Registry[DEFAULT];
		if set then
			if set[fname] == false then return end;
		end
		self:SetFrame(frame, true)
		return true;
	end

	local function CheckSpecialFrames(self)
		for manager, isAssociative in pairs(env.FrameManagers) do
			if isAssociative then
				for frame in pairs(manager) do
					TryDiscoverFrame(self, frame)
				end
			else
				for _, frame in ipairs(manager) do
					TryDiscoverFrame(self, frame)
				end
			end
		end
	end

	local function CatchNewFrame(frame)
		if TryDiscoverFrame(Stack, frame) then
			Stack:UpdateFrames()
		end
	end

	local function CatchPoolFrame(frame)
		if ( frame and not frame:IsForbidden() and not tracked[frame] ) then
			if discoveryDisabled[GetFrameName(frame)] then return end
			trackWidget(frame)
			Stack:UpdateFrames()
			return true;
		end
	end


	-- Observe transient addon windows without writing to the user's frame registry.
	function Stack:ObserveAddonWindow(frame,parent)
		if frame and C_Widget.IsFrameWidget(frame) and not frame:IsForbidden() and frame:GetParent()==(parent or UIParent) then
			return CatchPoolFrame(frame)
		end
	end

	for key, method in pairs(env.FramePipelines) do
		if method then
			local object = _G[key];
			if object and type(object[method]) == 'function' then
				hooksecurefunc(object, method, CatchPoolFrame)
			end
		elseif type(_G[key]) == 'function' then
			hooksecurefunc(key, CatchNewFrame)
		end
	end

	if (_G.Menu and _G.Menu.GetManager) then
		local menu = _G.Menu;
		local mgr  = menu.GetManager();
		local tags = {}
		local pendingMenu
		local function focusOpenMenu()
			local target = pendingMenu
			pendingMenu = nil
			if tracked[target] and not isLocked and not isObstructed and not InCombatLockdown()
				and mgr:GetOpenMenu() == target and not target:IsForbidden() and target:IsVisible() then
				db.Cursor:SetCurrentNodeIfActive(target, true)
			end
		end
		local function onDescription(_, description)
			description:AddMenuAcquiredCallback(CatchPoolFrame)
		end
		if CPAPI.IsCamelotVersion and menu.ModifyMenu then
			-- Acquisition is shared by the root and its filter flyout. GetOpenMenu only returns the root.
			local levels={}
			local function active()
				local trainer=ClassTrainerFrame
				if trainer and trainer:IsShown() and mgr:GetOpenMenu()==levels[1] then
					for i=#levels,1,-1 do
						local level=levels[i]
						if not level:IsForbidden() and CPAPI.Scrub(level:IsVisible()) then return level end
					end
				end
			end
			env.ActiveTrainerMenu=active
			local function selectLevel()
				if isLocked or isObstructed or InCombatLockdown() or not ClassTrainerFrame or not ClassTrainerFrame:IsShown() then return end
				local target=active()
				if not target and not mgr:GetOpenMenu() then target=ClassTrainerFrame.FilterDropdown end
				if target and not Stack.IsNativeNode(target) then
					local moved=db.Cursor:SetCurrentNodeIfActive(target,true)
					if CPAPI.JournalState then CPAPI.JournalState('navigation','trainerMenuDepth',#levels) end
				end
			end
			tags.MENU_TRAINER_FILTER=true
			menu.ModifyMenu('MENU_TRAINER_FILTER',function(_,description)
				description:AddMenuAcquiredCallback(function(level)
					CatchPoolFrame(level)
					levels[#levels+1]=level
					RunNextFrame(selectLevel)
				end)
				description:AddMenuReleasedCallback(function(level)
					for i=#levels,1,-1 do
						if levels[i]==level then table.remove(levels,i);break end
					end
					RunNextFrame(selectLevel)
				end)
			end)
		end
		local function CatchOpenMenu()
			local openMenu = mgr:GetOpenMenu()
			if openMenu and not openMenu:IsForbidden() then
				if not CatchPoolFrame(openMenu) then Stack:Flush(openMenu) end
				for _, tag in ipairs(menu.GetOpenMenuTags()) do
					if not tags[tag] then
						tags[tag] = true
						menu.ModifyMenu(tag, onDescription)
					end
				end
				-- Deferred so the menu has been laid out and drawn.
				if not pendingMenu then RunNextFrame(focusOpenMenu) end
				pendingMenu = openMenu
			end
		end
		hooksecurefunc(mgr, 'OpenMenu', CatchOpenMenu)
		hooksecurefunc(mgr, 'OpenContextMenu', CatchOpenMenu)
	end

	function Stack:UpdateFrameTracker()
		if self.OnDataLoaded then return end;
		CheckSpecialFrames(self)
		for frame in pairs(watchers) do
			local widget = GetFrameWidget(frame)
			if widget then
				if not widget:IsForbidden() then trackWidget(widget) end
				watchers[frame] = nil;
			end
		end
	end
end

---------------------------------------------------------------
-- Events
---------------------------------------------------------------
function Stack:PLAYER_REGEN_DISABLED()
	isLocked = true;
end

---------------------------------------------------------------
-- Initialization
---------------------------------------------------------------
function Stack:OnDataLoaded()
	if type(ConsolePortUIStack) == 'table' then
		db:Load('Stack/Registry', 'ConsolePortUIStack')
	else
		db:Save('Stack/Registry', 'ConsolePortUIStack')
	end

	-- Register standalone frames
	local saved = self.Registry[DEFAULT] or {}
	for _, name in ipairs(env.StandaloneFrameStack) do
		if saved[name] == nil then self:SetFrame(name, true) end
	end
	self:ToggleGroup(env.StaticPopupStack, db('UIenablePopups'), true)
	self:ToggleGroup(env.GroupLootStack, db('UIenableGroupLoot'), true)

	-- Activate all existing frames in the registry
	for addon in pairs(self.Registry) do
		if C_AddOns.IsAddOnLoaded(addon) then
			self:LoadAddonFrames(addon)
		end
	end

	self:RegisterEvent('ADDON_LOADED')
	self.ADDON_LOADED = function(stack, addonName)
		CPAPI.Next(function()
			stack:LoadAddonFrames(addonName)
			stack:UpdateFrames()
		end)
	end;

	db:RegisterSafeCallback('Settings/UIenablePopups', self.ToggleGroup, self, env.StaticPopupStack)
	db:RegisterSafeCallback('Settings/UIenableGroupLoot', self.ToggleGroup, self, env.GroupLootStack)

	return CPAPI.BurnAfterReading;
end
