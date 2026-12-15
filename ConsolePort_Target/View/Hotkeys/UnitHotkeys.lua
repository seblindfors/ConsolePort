---------------------------------------------------------------
-- UnitHotkeys.lua: Combo shortcuts for targeting
---------------------------------------------------------------
-- Creates a set of combinations for different pools of units,
-- in order to alleviate targeting. A healer's delight.
-- Thanks to Yoki for original concept! :)

local env, db = CPAPI.GetEnv(...);
---------------------------------------------------------------
local NUM_COMBO_BUTTONS    = 8;
local UH_BINDING_NAME      = 'CLICK ConsolePortEasyMotionButton:LeftButton';
local INPUT_SEQ_DELIMITER  = '%d';
local INPUT_SEQ_FILTER     = '^%s';

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------
local function GetActivationKey()
	local context = C_KeyBindings.GetBindingContextForAction(UH_BINDING_NAME)
	for _, key in ipairs({GetBindingKey(UH_BINDING_NAME, false, context)}) do
		if IsBindingForGamePad(key) then return key end
	end
end

local SetEvaluator = {};
SetEvaluator.Left = function() return {
	'PADDDOWN';
	'PADDRIGHT';
	'PADDLEFT';
	'PADDUP';
} end
SetEvaluator.Right = function() return {
	'PAD1';
	'PAD2';
	'PAD3';
	'PAD4';
} end
SetEvaluator.Custom = function()
	local set, colors, seen = {}, {}, {};
	for i=1, NUM_COMBO_BUTTONS do
		local buttonID = db('unitHotkeyButton'..i)
		if type(buttonID) == 'string' and buttonID:match('^PAD') and not seen[buttonID] then
			seen[buttonID] = true
			local index = #set + 1;
			set[index] = buttonID;
			local color = db('unitHotkeyColor'..i)
			colors[tostring(index)] = CPAPI.CreateColorFromHexString(color);
		end
	end
	return set, colors;
end
SetEvaluator.Dynamic = function()
	local left   = SetEvaluator.Left()
	local right  = SetEvaluator.Right()
	local binding = GetActivationKey()
	if binding then
		local key = binding:match('[^%-]+$')
		-- Pick the opposite side of the controller to the binding
		-- since most people only have two thumbs.
		if tContains(left, key) then
			return right;
		elseif tContains(right, key) then
			return left;
		end
	end
	return SetEvaluator.Custom();
end

---------------------------------------------------------------
-- Secure environment
---------------------------------------------------------------
local UH    = Mixin(CPAPI.EventHandler(ConsolePortEasyMotionButton), CPAPI.SecureEnvironmentMixin)
local Scan  = env.Scan;
local Input = ConsolePortEasyMotionInput;
UH.Assignments, UH.UnitFrames = {}, {};

UH:SetFrameRef('Layers', db.Layers)
UH:Run([[bindRef = %q;
	layers, OWNER = self:GetFrameRef('Layers'), self:GetName();
	-- Unit and binding tables
	sorted, lookup, sequence = newtable(), newtable(), newtable()
]], ConsolePortEasyMotionInput:GetName())

UH:CreateEnvironment({
	[CPAPI.ActionTypeRelease] = 'macro';
	-- Parse the input
	Input = [[
		local key = tonumber(...)
		if not isActive or not key or key < 1 or key > self:GetAttribute('numkeys') or key % 1 ~= 0 then return end
		input = math.min(0xFFFF, (input or 0) * 10 + key)
		self:::Filter(tostring(input))
		if useInstant then
			return self::GetCommand()
		end
	]];

	GenerateSequences = [[
		-- Sequences used to assign units to bindings (cap at 3 keys)
		local keys = {};
		for i = self:GetAttribute('numkeys'), 1, -1 do
			tinsert(keys, i)
		end
		sequence = newtable();
		local current = 1;
		for _, k1 in ipairs(keys) do
			sequence[current] = tonumber(k1)
			current = current + 1
			for _, k2 in ipairs(keys) do
				sequence[current] = tonumber(k2 .. k1)
				current = current + 1
				for _, k3 in ipairs(keys) do
					sequence[current] = tonumber(k3 .. k2 .. k1)
					current = current + 1
				end
			end
		end
		table.sort(sequence)
	]];

	OnUnitPoolChanged = [[
		local list, changedUnit = ...
		if list == watchedList and not changedUnit then return end
		watchedList = list
		sorted = wipe(sorted)
		for unit in list:gmatch('[^;]+') do
			sorted[#sorted + 1] = unit;
		end
		self::RefreshUnits()
	]];

	RefreshUnits = [[
		self::CancelSession()
		self::AssignUnits()
	]];

	AssignUnits = [[
		lookup = wipe(lookup)
		local assignments = '';
		for i, unit in ipairs(sorted) do
			local binding = sequence[i];
			if binding then
				lookup[binding] = UnitExists(unit) and unit or false
				if lookup[binding] then
					assignments = assignments .. binding .. ' ' .. unit .. ';';
				end
			end
		end
		self:::SetAssignments(assignments)
	]];

	GetCommand = [[
		local unit, macrotext = lookup[input];
		if unit == false then return end
		if unit then
			if not UnitExists(unit) then return end
			local prefix = useFocus and '/focus' or '/target';
			macrotext = prefix..' '..unit;
		elseif defaultToScan then
			macrotext = '/stopmacro [harm,nodead]\n/targetenemy\n/cleartarget [dead,nohelp]';
		else
			macrotext = useFocus and '/clearfocus' or nil;
		end
		return macrotext, unit;
	]];

	SetTarget = [[
		local macrotext, unit = self::GetCommand()
		if not useInstant then
			self:SetAttribute('macrotext', macrotext)
		end
		self:::FinalizeBindings(unit)
		self::Clear()
	]];

	CancelSession = [[
		if not isActive then return end
		isActive = false
		self:SetAttribute('macrotext', nil)
		if defaultToScan then self:::EndTargetScan() end
		self:::FinalizeBindings(nil)
		self::Clear()
	]];

	Clear = [[
		self::ClearInput()
		layers::ReleaseAll(OWNER)
	]];

	ClearInput = [[
		input = nil;
	]];

	SetBindings = [[
		local modifier = self:GetAttribute('modifier')
		for i=1, self:GetAttribute('numkeys') do
			local binding = self:GetAttribute(tostring(i))
			if binding then
				layers::Claim(OWNER, 'MODAL', (modifier or '')..binding, 'click', bindRef, tostring(i))
			end
		end
	]];
})

UH:Wrap('PreClick', [[
	self:SetAttribute('macrotext', nil)
	if down and isActive or not down and not isActive then return end
	isActive = down
	if not down then
		if defaultToScan then
			self:::EndTargetScan()
		end
		return self::SetTarget()
	elseif defaultToScan then
		self:::StartTargetScan()
		self:SetAttribute('macrotext', '/stopmacro [harm,nodead]\n/targetenemy\n/cleartarget [dead,nohelp]')
	end

	self:SetAttribute('hotkeySession', (self:GetAttribute('hotkeySession') or 0) + 1)
	self::SetBindings()
	self:::DisplayBindings()
]])

UH:Hook(Input, 'PreClick', [[
	self:SetAttribute('macrotext', nil)
	if down then
		local command = control::Input(button)
		if command then
			self:SetAttribute('macrotext', command)
		end
	end
]])

---------------------------------------------------------------
-- Target scanning
---------------------------------------------------------------
function UH:StartTargetScan()
	TargetPriorityHighlightStart(false)
end

function UH:EndTargetScan()
	TargetPriorityHighlightEnd()
end

---------------------------------------------------------------
-- Data handling
---------------------------------------------------------------
function UH:OnDataLoaded()
	self:OnDisplaySettingsChanged()
	self:OnTargetSettingsChanged()
	self:OnModifiersChanged()
	self:OnHotkeySetChanged()
	self:UpdateActiveState()
	return CPAPI.BurnAfterReading;
end

function UH:OnDisplaySettingsChanged()
	self.display = {
		alpha   = db('unitHotkeyGhostAlpha') or 0.5;
		anchor  = db('unitHotkeyAnchor')     or 'CENTER';
		offsetX = db('unitHotkeyOffsetX')    or 0;
		offsetY = db('unitHotkeyOffsetY')    or 0;
		redraw  = db('unitHotkeyGhostMode')  or false;
		size    = db('unitHotkeySize')       or 32;
		level   = db('unitHotkeyOffsetFL')   or 10;
		plates  = db('unitHotkeyNamePlates') or false;
	};
	if self.isActiveComponent then self:QueueUnitFrameRefresh() end
end

function UH:OnModifiersChanged()
	self:Run([[ self::CancelSession() ]])
	db.Layers:RegisterAttributeDriver(self, 'modifier', db('Gamepad/Index/Modifier/Driver'))
end

function UH:OnTargetSettingsChanged()
	self:Run([[ self::CancelSession() ]])
	for key, varID in pairs({
		useFocus      = 'unitHotkeyFocusMode';
		useInstant    = 'unitHotkeyInstantMode';
		defaultToScan = 'unitHotkeyDefaultMode';
	}) do
		self:SetAttribute(key, db(varID))
		self:Run([[%s = self:GetAttribute(%q)]], key, key)
	end
end

function UH:OnHotkeySetChanged()
	-- Reparse the hotkey set and rebuild the hotkey buttons
	local evaluator = SetEvaluator[db('unitHotkeySet')]
	local keys, colors = (evaluator or SetEvaluator.Dynamic)()
	for i, key in ipairs(keys) do
		self:SetAttribute(tostring(i), key)
	end
	self.colors = colors or {};
	self:SetAttribute('numkeys', #keys)

	-- Refresh active units
	self:Run([[
		self::GenerateSequences()
		self::RefreshUnits()
	]])
end

---------------------------------------------------------------
-- Callbacks
---------------------------------------------------------------
db:RegisterSafeCallbacks(UH.OnTargetSettingsChanged, UH,
	'Settings/unitHotkeyFocusMode',
	'Settings/unitHotkeyDefaultMode',
	'Settings/unitHotkeyInstantMode'
);
db:RegisterSafeCallbacks(UH.OnModifiersChanged, UH,
	'Gamepad/Active',
	'OnModifierChanged'
);
db:RegisterSafeCallbacks(UH.OnHotkeySetChanged, UH,
	'OnNewBindings',
	'Settings/unitHotkeySet',
	(function(n)
		local res = {};
		for i=1, n do
			res[#res+1] = 'Settings/unitHotkeyButton'..i
			res[#res+1] = 'Settings/unitHotkeyColor'..i
		end
		return unpack(res)
	end)(NUM_COMBO_BUTTONS)
);

db:RegisterCallbacks(UH.OnDisplaySettingsChanged, UH,
	'Settings/unitHotkeySize',
	'Settings/unitHotkeyOffsetX',
	'Settings/unitHotkeyOffsetY',
	'Settings/unitHotkeyOffsetFL',
	'Settings/unitHotkeyAnchor',
	'Settings/unitHotkeyGhostMode',
	'Settings/unitHotkeyGhostAlpha',
	'Settings/unitHotkeyNamePlates'
);

---------------------------------------------------------------
-- Frontend frame tracking
---------------------------------------------------------------
function UH:SetAssignments(assignments)
	local active = wipe(self.Assignments);
	for binding, unitID in assignments:gmatch('(%d+) ([^;]+);') do
		active[unitID] = tonumber(binding);
	end
	self:QueueUnitFrameRefresh()
end

function UH:RefreshUnitFrames()
	local cache = Scan:GetCache(Scan.UnitFrames)
	for frame, unitID in pairs(cache) do
		if self.Assignments[unitID] then
			self:AddTrackedUnitFrame(unitID, frame)
		end
	end
end

function UH:ClearUnitFrames()
	self.Hotkeys:ReleaseAll()
	wipe(self.UnitFrames)
end

function UH:ReleaseHotkey(hotkey)
	local frames = self.UnitFrames[hotkey.unitID]
	if frames and frames[hotkey.frame] == hotkey then
		frames[hotkey.frame] = nil
		if not next(frames) then self.UnitFrames[hotkey.unitID] = nil end
	end
	self.Hotkeys:Release(hotkey)
end

function UH:AddTrackedUnitFrame(unitID, frame)
	local frames = self.UnitFrames;
	if frames[unitID] and frames[unitID][frame] then return end
	if CPAPI.IsObjectRestricted(frame) or not CPAPI.Scrub(frame:IsVisible()) then return end
	local hotkey = self.Hotkeys:Acquire()
	frames[unitID] = frames[unitID] or {};
	frames[unitID][frame] = hotkey;
	hotkey.frame  = frame;
	hotkey.unitID = unitID;
end

function UH:TryAddNamePlateForUnit(unitID)
	if not self.display.plates then return end;

	local plate = self:GetNamePlateForUnit(unitID)
	local frame = plate and not CPAPI.IsObjectRestricted(plate) and plate.UnitFrame;
	if frame and not CPAPI.IsObjectRestricted(frame) and CPAPI.Scrub(UnitIsUnit(frame:GetAttribute('unit'), unitID)) then
		self:AddTrackedUnitFrame(unitID, frame)
	end
end

function UH:GetUnitFramesForUnit(unitID)
	return pairs(self.UnitFrames[unitID] or {})
end

function UH:GetActiveUnitIDs()
	return pairs(self.Assignments)
end

function UH:GetNamePlateForUnit(unitID)
	if not C_NamePlate or not C_NamePlate.GetNamePlateForUnit then return end
	local retOK, plate = pcall(C_NamePlate.GetNamePlateForUnit, unitID)
	if retOK then
		return plate;
	end
end

---------------------------------------------------------------
-- Frontend display
---------------------------------------------------------------
function UH:RefreshAll()
	if not self.isActiveComponent then return end
	self:ClearUnitFrames()
	if self.displayActive then
		self:DisplayBindings()
		if self.displayInput then self:Filter(self.displayInput) end
	else
		self:RefreshUnitFrames()
		self:RedrawBindings()
	end
end

function UH:DisplayBindings()
	self.displayActive = true
	local drawn,expected=0,0
	self:RefreshUnitFrames()
	for unitID, binding in self:GetActiveUnitIDs() do
		self:TryAddNamePlateForUnit(unitID)
		expected=expected+1
		for frame, hotkey in self:GetUnitFramesForUnit(unitID) do
			hotkey:SetBinding(binding)
			hotkey:SetUnitFrame(frame)
			hotkey:SetAlpha(1)
			drawn=drawn+1
		end
	end
	CPAPI.JournalParty(self,expected,drawn)
end

function UH:FinalizeBindings(matchedUnitID)
	CPAPI.JournalEvent('targeting','FinalizeBindings',matchedUnitID and 'matched' or 'released')
	self.displayActive, self.displayInput = nil, nil
	local redrawOnFinish, redrawAlpha = self.display.redraw, self.display.alpha;
	for unitID, binding in self:GetActiveUnitIDs() do
		if ( unitID == matchedUnitID ) then
			for frame, hotkey in self:GetUnitFramesForUnit(unitID) do
				hotkey:AnimateFullMatch(redrawOnFinish)
			end
		else
			for frame, hotkey in self:GetUnitFramesForUnit(unitID) do
				hotkey:Clear()
				if redrawOnFinish then
					hotkey:SetBinding(binding)
					hotkey:SetUnitFrame(frame)
					hotkey:SetAlpha(redrawAlpha)
				end
			end
		end
	end
end

function UH:RedrawBindings()
	if not self.display.redraw then return end;
	for unitID, binding in self:GetActiveUnitIDs() do
		for frame, hotkey in self:GetUnitFramesForUnit(unitID) do
			hotkey:SetBinding(binding)
			hotkey:SetUnitFrame(frame)
			hotkey:SetAlpha(self.display.alpha)
		end
	end
end

function UH:Filter(input)
	self.displayInput = input
	local filter = INPUT_SEQ_FILTER:format(input)
	for hotkey in self.Hotkeys:EnumerateActive() do
		if hotkey:Match(filter) then
			hotkey:Filter(input)
		else
			hotkey:Clear()
		end
	end
end

---------------------------------------------------------------
-- Frontend async updates
---------------------------------------------------------------
UH.QueueUnitFrameRefresh = CPAPI.Debounce(UH.RefreshAll, UH)
env:RegisterCallback('OnScanUpdate', function(self)
	if self.isActiveComponent then
		self:QueueUnitFrameRefresh()
	end
end, UH)


---------------------------------------------------------------
-- Hotkey display
---------------------------------------------------------------
local HotkeyMixin = {};

function HotkeyMixin:Init()
	Mixin(self, HotkeyMixin)
	self.textures = {};
end

function HotkeyMixin:Clear()
	self:StopAnimations()
	self:ReleaseTextures()
	self:SetParent(UH)
	self:SetFrameLevel(1)
	self:SetScale(1)
	self:ClearAllPoints()
	self:Hide()
end

function HotkeyMixin:Adjust(depth)
	local offset = depth and #self.textures + depth or #self.textures;
	self:SetWidth( offset * UH.display.size * 0.75 )
end

function HotkeyMixin:Match(filter)
	return tostring(self.binding):match(filter)
end

function HotkeyMixin:Filter(input)
	for i=1, Clamp(#input, 0, #self.textures) do
		self.textures[i]:SetAlpha(0.5)
	end
	self:AnimatePartialMatch(#input)
end

function HotkeyMixin:ReleaseTextures()
	for _, texture in pairs(self.textures) do
		UH.Textures:Release(texture)
	end
	wipe(self.textures)
end

local SetIconToTexture = db.Gamepad.SetIconToTexture;
function HotkeyMixin:AcquireTexture(id, size)
	local texture = UH.Textures:Acquire()
	tinsert(self.textures, texture)
	texture.id = id;
	texture:Show()
	texture:SetAlpha(1)
	texture:SetParent(self)
	texture:SetSize(size, size)
	SetIconToTexture(texture, UH:GetAttribute(id), 32, {size, size}, {size * 0.75, size * 0.75})

	local color = UH.colors[id];
	if color then
		texture:SetVertexColor(color:GetRGB())
	else
		texture:SetVertexColor(1, 1, 1)
	end
	return texture;
end

function HotkeyMixin:SetBinding(binding)
	self.binding = binding;
	self:DrawIconsForBinding(binding)
end

function HotkeyMixin:DrawIconsForBinding(binding)
	binding = binding or self.binding;
	if not binding then return end;
	self:StopAnimations()
	self:ReleaseTextures()

	local shownIcons, size, texture = 0, UH.display.size;
	for id in tostring(binding):gmatch(INPUT_SEQ_DELIMITER) do
		texture, shownIcons = self:AcquireTexture(id, size), shownIcons + 1;
		texture:SetPoint('LEFT', (shownIcons - 1) * (size * 0.75), 0)
	end
	self:Adjust()
end

do	-- Need this strata translation to ensure hotkeys are always above the unit frame,
	-- which in the case of compact unit frames requires to be a strata above.
	local strataMap = CPAPI.Enum(
		'BACKGROUND', 'LOW', 'MEDIUM', 'HIGH', 'DIALOG',
		'FULLSCREEN', 'FULLSCREEN_DIALOG', 'TOOLTIP'
	);
	local strataIndex = CPAPI.Proxy({strataMap()}, CPAPI.Static('TOOLTIP'));

	local function GetHigherStrata(strata)
		return strataIndex[strataMap[strata] + 1];
	end

	function HotkeyMixin:SetUnitFrame(frame)
		if frame and not CPAPI.IsObjectRestricted(frame) and CPAPI.Scrub(frame:IsVisible()) then
			self:ClearAllPoints()
			self:SetParent(UIParent)
			self:SetPoint(UH.display.anchor, frame, UH.display.anchor, UH.display.offsetX, UH.display.offsetY)
			self:SetFrameStrata(GetHigherStrata(frame:GetFrameStrata()))
			self:SetFrameLevel(Clamp(frame:GetFrameLevel() + UH.display.level, 0, 10000))
			self:SetScale(1)
			self:Show()
		else
			self:Hide()
		end
	end
end

---------------------------------------------------------------
-- Hotkey pools
---------------------------------------------------------------
UH.Textures = CreateTexturePool(UH, 'OVERLAY')
UH.Hotkeys = CreateFramePool('Frame', UH, 'CPUnitHotkeyTemplate',
	function(pool, hotkey)
		hotkey:Clear()
		hotkey.frame, hotkey.unitID, hotkey.binding = nil, nil, nil
	end, false, HotkeyMixin.Init)

-- Periodically clear hotkeys for frames that are no longer visible
function UH:ReleaseHiddenFrames()
	local hotkeysToRelease
	for hotkey in self.Hotkeys:EnumerateActive() do
		if hotkey.frame and (CPAPI.IsObjectRestricted(hotkey.frame) or not CPAPI.Scrub(hotkey.frame:IsVisible())) then
			hotkeysToRelease = hotkeysToRelease or {}
			tinsert(hotkeysToRelease, hotkey)
		end
	end
	if not hotkeysToRelease then return end
	for i, hotkey in ipairs(hotkeysToRelease) do
		self:ReleaseHotkey(hotkey)
	end
end

---------------------------------------------------------------
-- Hotkey animations
---------------------------------------------------------------
local AnimationScriptMixin = {};

function HotkeyMixin:AnimatePartialMatch(showOnIndex)
	local target = self.textures[showOnIndex];
	if not target then return end;

	if not self.PartialMatch then
		self.PartialMatch = self:CreateAnimationGroup(nil, 'CPUnitHotkeyFilterAnimTemplate')
	end
	self.PartialMatch.Enlarge:SetTarget(target)
	self.PartialMatch.Alpha:SetTarget(target)
	self:StopAnimations()
	self.PartialMatch:Play()
end

function HotkeyMixin:AnimateFullMatch(redrawOnFinish)
	if not self.FullMatch then
		self.FullMatch = self:CreateAnimationGroup(nil, 'CPUnitHotkeyMatchAnimTemplate')
		Mixin(self.FullMatch, AnimationScriptMixin)
	end
	local script = redrawOnFinish and self.FullMatch.OnFinishRedraw or self.FullMatch.OnFinishClear;
	self.FullMatch:SetScript('OnFinished', script)
	self:StopAnimations()
	self.FullMatch:Play()
end

function HotkeyMixin:StopAnimations()
	if self.PartialMatch then
		self.PartialMatch:Stop()
	end
	if self.FullMatch then
		self.FullMatch:Stop()
	end
end

function HotkeyMixin:OnDisplayUpdated()
	self:Clear()
	if self.frame and self.binding then
		self:SetBinding(self.binding)
		self:SetUnitFrame(self.frame)
	end
end

function AnimationScriptMixin:OnFinishClear()
	self:GetParent():Clear()
end

function AnimationScriptMixin:OnFinishRedraw()
	local parent = self:GetParent();
	parent:OnDisplayUpdated()
	parent:SetAlpha(UH.display.alpha)
end

function UH:UpdateActiveState()
	local active = not db('lazyLoadingEnable') or not not GetActivationKey()
	if ( active == self.isActiveComponent ) then return end;
	self.isActiveComponent = active;
	Scan:SetInterest(self, active)
	if active then
		self.cleanupTicker = C_Timer.NewTicker(1, GenerateClosure(self.ReleaseHiddenFrames, self))
		env.UnitPool:RegisterConsumer(self, 'UnitHotkeys')
	else
		self:Run([[ self::CancelSession(); watchedList = nil; wipe(sorted); wipe(lookup) ]])
		wipe(self.Assignments)
		if self.cleanupTicker then self.cleanupTicker:Cancel(); self.cleanupTicker = nil end
		env.UnitPool:UnregisterConsumer('UnitHotkeys')
		self:ClearUnitFrames()
	end
end

local function CancelDisconnectedSession(self, session)
	if self:GetAttribute('hotkeySession') == session then
		self:Run([[ self::CancelSession() ]])
	end
end

db:RegisterCallback('OnControllerDisconnected', function(self)
	if self.displayActive then
		db:RunSafe(CancelDisconnectedSession, self, self:GetAttribute('hotkeySession'))
	end
end, UH)

db:RegisterSafeCallbacks(UH.UpdateActiveState, UH,
	'OnNewBindings',
	'Settings/lazyLoadingEnable'
);

local initializeHotkeys = UH.OnDataLoaded
UH:HookScript('OnEvent', function(self, event, addon)
	if event == 'ADDON_LOADED' and addon == 'ConsolePort_Target' and self.OnDataLoaded then
		self:UnregisterEvent('ADDON_LOADED')
		self.OnDataLoaded = nil
		db:RunSafe(initializeHotkeys, self)
	end
end)

UH:HookScript('PreClick', function(self)
	if not self.isActiveComponent then
		db('Settings/lazyLoadingEnable', false)
		CPAPI.Log('Lazy loading has been disabled to activate unit hotkeys.')
	end
end)