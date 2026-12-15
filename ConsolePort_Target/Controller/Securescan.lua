local env, db = CPAPI.GetEnv(...);
---------------------------------------------------------------
local Widgets, Cache, Owners = EnumUtil.MakeEnum('Any', 'UnitFrames', 'ActionBars'), {}, {};
local Staging = {};
local Scan = env:Register('Scan', CPAPI.CreateEventHandler({'Frame', '$parentScanHandler', ConsolePort}, {
---------------------------------------------------------------
	'GROUP_ROSTER_UPDATE';
	'CINEMATIC_STOP';
	'PLAYER_ENTERING_WORLD';
	'PLAYER_REGEN_DISABLED';
	'PLAYER_REGEN_ENABLED';
}, Widgets));

for _, typeIndex in pairs(Widgets) do
	Cache[typeIndex]  = {};
	Owners[typeIndex] = {};
	Staging[typeIndex] = {};
end

---------------------------------------------------------------
-- UI Caching
---------------------------------------------------------------
local GetUnitForFrame, GetActionForFrame;
do	local HasScript, GetScript = Scan.HasScript, Scan.GetScript;
	local Scrub, GetRaw, SecureUnitButton_OnClick, SecureActionButton_OnClick =
		CPAPI.Scrub, Scan.GetAttribute, SecureUnitButton_OnClick, SecureActionButton_OnClick;
	local GetAttribute, GetModifiedUnit, GetModifiedAttribute =
		SecureButton_GetAttribute, SecureButton_GetModifiedUnit, SecureButton_GetModifiedAttribute;

	local function IsUnitButton(frame)
		return Scrub(HasScript(frame, 'OnClick')) and Scrub(GetScript(frame, 'OnClick')) == SecureUnitButton_OnClick;
	end

	local function IsActionButton(frame)
		return Scrub(HasScript(frame, 'OnClick')) and Scrub(GetScript(frame, 'OnClick')) == SecureActionButton_OnClick;
	end

	local function IsClickType(frame, clickType)
		return Scrub(GetModifiedAttribute(frame, 'type', 'LeftButton')) == clickType;
	end

	function GetUnitForFrame(frame)
		if IsUnitButton(frame) or IsClickType(frame, 'target') then
			local unit = Scrub(GetRaw(frame, 'unit'))
			return unit and Scrub(GetModifiedUnit(frame)), true;
		end
	end

	function GetActionForFrame(frame)
		local attribute = Scrub(GetAttribute(frame, 'action'))
		local action = tonumber(attribute)
		if ( action and ( IsActionButton(frame) or IsClickType(frame, 'action') )) then
			return action;
		end
	end
end

---------------------------------------------------------------
-- Unit frame attribution
---------------------------------------------------------------
-- Keeps the unit frame cache correct when secure headers
-- reassign unit attributes without firing a scanned event.
local HookUnitFrame;
do	local hooked = setmetatable({}, {__mode = 'k'});
	local function OnUnitChanged(frame, attribute)
		if CPAPI.Scrub(attribute) ~= 'unit' or CPAPI.IsObjectRestricted(frame) then return end;
		local staged = Staging[Widgets.Any][frame] ~= nil and not Staging[Widgets.ActionBars][frame];
		local published = Cache[Widgets.Any][frame] ~= nil and not Cache[Widgets.ActionBars][frame];
		if not (staged or published) then return end;
		local unit = GetUnitForFrame(frame)
		if staged then Staging[Widgets.UnitFrames][frame] = unit end
		if published and Cache[Widgets.UnitFrames][frame] ~= unit then
			Cache[Widgets.UnitFrames][frame] = unit;
			Scan:QueueAttributionUpdate()
		end
	end
	local nativeContainers = setmetatable({}, {__mode = 'k'});
	local observedSetters = {};
	local function OnNativeUnitChanged(frame)
		if nativeContainers[frame] then OnUnitChanged(frame, 'unit') end
	end
	HookUnitFrame = function(frame)
		if hooked[frame] then return end
		hooked[frame] = true;
		-- The raid member button itself owns Blizzard's private-aura container.
		-- Blizzard requires its attribute handler to be empty before installing its own.
		local container = ContainerPrivateAuraBehaviorMixin;
		if container and container.SetPrivateAuraAnchorSettings
		and frame.SetPrivateAuraAnchorSettings == container.SetPrivateAuraAnchorSettings then
			nativeContainers[frame] = true;
			for _, name in ipairs({'CompactUnitFrame_SetUnit', 'CompactUnitFrame_UpdateInVehicle'}) do
				if not observedSetters[name] and type(_G[name]) == 'function' then
					hooksecurefunc(name, OnNativeUnitChanged);
					observedSetters[name] = true;
				end
			end
			return
		end
		frame:HookScript('OnAttributeChanged', OnUnitChanged)
	end
end

---------------------------------------------------------------
-- Global scanning
---------------------------------------------------------------
local ScanGlobal, ScanFrames, RequestGlobalScan;
do	local Scrub, IsProtected, IsRestricted, GetChildren =
		CPAPI.Scrub, Scan.IsProtected, CPAPI.IsObjectRestricted, Scan.GetChildren;
	local debugprofilestop = debugprofilestop;
	local SCAN_BUDGET_MS = 1.5; -- max processing time per frame

	-- Classification
	local function ClassifyNode(collect, node, includeEmptyUnitButtons)
		local action = GetActionForFrame(node)
		if action then
			collect(node, Widgets.ActionBars, action)
		else
			local unit, isUnitButton = GetUnitForFrame(node)
			if unit or (includeEmptyUnitButtons and isUnitButton) then
				collect(node, Widgets.UnitFrames, unit)
			end
		end
	end

	ScanFrames = function(collect, node, iterator, includeAll)
		while node do
			if not IsRestricted(node) and Scrub(IsProtected(node)) then
				if includeAll then
					collect(node)
				else
					ClassifyNode(collect, node)
				end
			end
			node = iterator(node)
		end
	end;

	-- Staging
	local function StageNode(node, widgetType, value)
		Staging[Widgets.Any][node] = false;
		if widgetType then
			Staging[widgetType][node] = value;
			if widgetType == Widgets.UnitFrames then HookUnitFrame(node) end
		end
	end

	-- Commit
	local function CommitGlobalScan(self)
		for typeIndex, staged in pairs(Staging) do
			local cache = wipe(Cache[typeIndex]);
			for node, value in pairs(staged) do
				cache[node] = value;
			end
			wipe(staged)
		end
		self:FireCallbacks(Widgets.Any)
	end

	-- Depth-first walk of the configured container trees,
	-- resumable across frames when the time budget runs out.
	local ScanStack, scanDepth = {}, 0;

	local function PushChildren(...)
		for i = 1, select('#', ...) do
			local child = select(i, ...);
			if child then
				scanDepth = scanDepth + 1;
				ScanStack[scanDepth] = child;
			end
		end
	end

	local function SliceGlobalScan(self)
		if InCombatLockdown() then
			self.scanQueued = true;
			return self:StopGlobalScan()
		end
		local expires = debugprofilestop() + SCAN_BUDGET_MS;
		while ( scanDepth > 0 ) do
			local node = ScanStack[scanDepth];
			ScanStack[scanDepth] = nil;
			scanDepth = scanDepth - 1;
			if not IsRestricted(node) then
				if Scrub(IsProtected(node)) then
					ClassifyNode(StageNode, node, true)
				end
				PushChildren(Scrub(GetChildren(node)))
			end
			if ( debugprofilestop() > expires ) then
				return -- over budget; nodes are never processed partially
			end
		end
		self:SetScript('OnUpdate', nil)
		CommitGlobalScan(self)
		if self.scanQueued then ScanGlobal() end
	end

	-- Start / stop
	function Scan:StartGlobalScan()
		if InCombatLockdown() or self:IsScanActive() then
			self.scanQueued = true;
			return
		end
		self.scanQueued = nil;
		for name in db('scanContainers'):gmatch('[^,%s]+') do
			local container = _G[name];
			if C_Widget.IsFrameWidget(container) then
				scanDepth = scanDepth + 1;
				ScanStack[scanDepth] = container;
			end
		end
		if ( scanDepth == 0 ) then
			scanDepth = 1;
			ScanStack[1] = UIParent;
		end
		self:SetScript('OnUpdate', SliceGlobalScan)
	end

	function Scan:StopGlobalScan()
		self:SetScript('OnUpdate', nil)
		wipe(ScanStack)
		scanDepth = 0;
		for _, staged in pairs(Staging) do wipe(staged) end
	end

	function Scan:IsScanActive()
		return self:GetScript('OnUpdate') ~= nil;
	end

	-- Global scan request
	ScanGlobal = CPAPI.Debounce(Scan.StartGlobalScan, Scan);

	RequestGlobalScan = function()
		if not Scan:HasInterest() then return end
		Scan.scanQueued = true;
		if not InCombatLockdown() and not Scan:IsScanActive() then ScanGlobal() end
	end
	db:RegisterSafeCallback('Settings/scanContainers', RequestGlobalScan)
end

---------------------------------------------------------------
-- Interest
---------------------------------------------------------------
local Interest = {};

function Scan:SetInterest(owner, enabled)
	Interest[owner] = enabled or nil;
	if enabled then
		RequestGlobalScan()
	elseif not next(Interest) then
		ScanGlobal.Cancel()
		self.QueueAttributionUpdate.Cancel()
		self.scanQueued = nil;
		self:StopGlobalScan()
		for _, nodes in pairs(Cache) do wipe(nodes) end
	end
end

function Scan:HasInterest()
	return next(Interest) ~= nil;
end

---------------------------------------------------------------
-- Events
---------------------------------------------------------------
function Scan:GROUP_ROSTER_UPDATE()
	RequestGlobalScan()
end

function Scan:PLAYER_REGEN_DISABLED()
	if self:IsScanActive() then
		self.scanQueued = true;
		self:StopGlobalScan()
	end
end

function Scan:PLAYER_REGEN_ENABLED()
	if self.scanQueued then
		ScanGlobal()
	end
end

function Scan:OnDataLoaded()
	self:RegisterEvent('ADDON_LOADED')
	self.ADDON_LOADED = self.GROUP_ROSTER_UPDATE;
	RequestGlobalScan()
end

Scan.PLAYER_ENTERING_WORLD = Scan.GROUP_ROSTER_UPDATE;
Scan.CINEMATIC_STOP        = Scan.GROUP_ROSTER_UPDATE;

---------------------------------------------------------------
-- API
---------------------------------------------------------------
Scan.Refresh = ScanGlobal;
Scan.Execute = ScanFrames;

Scan.QueueAttributionUpdate = CPAPI.Debounce(function(self)
	env:TriggerEvent('OnScanUpdate', Widgets.UnitFrames, Cache[Widgets.UnitFrames])
end, Scan)

function Scan:RegisterCallback(widgetType, callback, owner)
	widgetType = widgetType or Widgets.Any;
	callback   = owner and GenerateClosure(callback, owner) or callback;
	Owners[widgetType][callback] = true;
end

function Scan:FireCallbacks(widgetType)
	local owners = Owners[widgetType];
	local nodes  = Cache[widgetType];
	for callback in pairs(owners) do
		for node in pairs(nodes) do
			callback(node, widgetType)
		end
	end
	env:TriggerEvent('OnScanUpdate', widgetType, nodes);
end

function Scan:GetCache(widgetType)
	return Cache[widgetType or Widgets.Any];
end
