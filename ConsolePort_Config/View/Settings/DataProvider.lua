local DP, env, db, _, L = 1, CPAPI.GetEnv(...);
local Settings = env:GetContextPanel();

-----------------------------------------------------------
-- Sorting
-----------------------------------------------------------
do local GroupOrder = {
		['Controller & Input'] = 1, ['Camera & Movement'] = 2,
		['HUD & Action Bars'] = 3, ['Rings'] = 4, ['Quality of Life'] = 5,
		['Controller Immersion'] = 6, ['System & Maintenance'] = 7,
	};

	function Settings.GroupSort(_, a, b)
		local iA, iB = GroupOrder[a], GroupOrder[b];
		if iA and not iB then
			return true;
		elseif iB and not iA then
			return false;
		elseif iA and iB then
			return iA < iB;
		else
			return a < b;
		end
	end
end

-----------------------------------------------------------
-- Addon settings
-----------------------------------------------------------
local hiddenPreferences = {
	bindingCatchTime = true, interactCondition = true, gameMenuScale = true, gameMenuFontSize = true,
	UIholdRepeatDelay = true, UIholdRepeatDelayFirst = true, UIleaveCombatDelay = true, UIpointerSize = true,
	UIpointerOffset = true, UItravelTime = true, keyboardDictPattern = true, keyboardDictAlphabet = true,
	mouseAutoClearCenter = true, mouseFreeCursorEnableTime = true, doubleTapTimeout = true, raidCursorPointerSize = true,
	raidCursorPointerOffset = true, raidCursorTravelTime = true, unitHotkeyTokens = true, aimIndicatorTilt = true,
	unitHotkeyGhostAlpha = true, unitHotkeySize = true, UIscale = true, unitHotkeyOffsetX = true,
	unitHotkeyOffsetY = true, unitHotkeyOffsetFL = true, unitHotkeyColor1 = true, unitHotkeyColor2 = true,
	unitHotkeyColor3 = true, unitHotkeyColor4 = true, unitHotkeyColor5 = true, unitHotkeyColor6 = true,
	unitHotkeyColor7 = true, unitHotkeyColor8 = true,
}
local function category(var, main, head)
	if var == 'automaticInputSwitching' then return 'Controller & Input', 'Controller Setup' end
	if head == 'Character Synchronization' then return 'System & Maintenance', head end
	if var == 'vrBugSound' then return 'System & Maintenance', 'VR Journal' end
	if var == 'useCharacterSettings' or var == 'bindingAutomaticBackup' then return 'System & Maintenance', 'Profiles & Backup' end
	if head == 'Controller Immersion' or var == 'showControllerBattery' then
		return 'Controller Immersion', var == 'companionMode' and 'VR Companion' or 'Controller Feedback'
	end
	if head == 'Rings' or head == 'Radial Menus' then
		if var == 'ringGeneratepets' or var:match('^ringPet') then return 'Rings', 'Battle Pet Preferences' end
		if var:match('^ringMount') then return 'Rings', 'Mount Preferences' end
		if var:match('^ringGenerate') or var == 'smartCommunicationRing' or var == 'ringAutoExtra' then return 'Rings', 'Automatic Ring Generation' end
		if var == 'ringPosition' or var == 'radialScale' or var == 'radialPreferredSize' or var:match('Color$') then return 'Rings', 'Appearance & Position' end
		return 'Rings', 'Ring Controls'
	end
	if var:match('^dc7') or var:match('^mvmt') then return 'Camera & Movement', head end
	if var:match('^autoSell') or var == 'smartBagCleanup' or var == 'useCustomLootFrame' or var == 'useGlobalLootTooltip' then return 'Quality of Life', 'Inventory & Loot' end
	if head == 'Quality of Life' or var == 'smartFishingBinding' then return 'Quality of Life', 'Gameplay Assistance' end
	if head == 'World Map' then return 'Quality of Life', head end
	if var == 'UIscale' or var == 'showAbilityBriefing' then return 'HUD & Action Bars', 'HUD Appearance' end
	if head == 'Power Level' or head == 'Tooltips' or head == ACTIONBARS_LABEL then return 'HUD & Action Bars', head end
	if var:match('^crosshair') or var:match('^aimIndicator') or var == 'reticleSwingTimer' then return 'HUD & Action Bars', 'Aiming Indicators' end
	if head == 'Reticle' then return 'Controller & Input', 'Mouse & Interaction' end
	if head == GENERAL then return 'System & Maintenance', 'Profiles & Backup' end
	return 'Controller & Input', head
end
Settings:AddProvider(function(AddSetting)
	foreach(db.Variables, function(var, data)
		local head = data.head or MISCELLANEOUS;
		local main = data.main or SETTINGS;
		if data.hide or hiddenPreferences[var] then
			return;
		end
		main, head = category(var, main, head)
		AddSetting(main, head, {
			varID = var;
			field = data;
			sort  = data.sort;
			type  = env.Elements.Setting;
		});
	end)
end)

-----------------------------------------------------------
-- Modules
-----------------------------------------------------------
-- Recommended Blizzard settings. No work is scheduled on load or after a button returns.
local function blizzardPreset(restore)
	local mode = restore and 'restore' or 'apply'
	local function record(field, value)
		CPAPI.JournalInterfaceState('BlizzardSettingsPreset', field, value)
	end
	local function message(text) print('ConsolePort VR: '..text) end
	local client = CPAPI.IsCamelotVersion and 'Forever' or CPAPI.IsRetailVersion and 'Retail'
	if not client or InCombatLockdown() then
		record(mode, 'blocked'); message('Blizzard settings were left unchanged. Use this option outside combat on a supported client.'); return
	end
	local backup = ConsolePortVRBlizzardPresetBackup
	if backup ~= nil and (type(backup) ~= 'table' or backup.version ~= 1 or backup.client ~= client or type(backup.values) ~= 'table') then
		record(mode, 'unrecognized backup'); message('The existing Blizzard settings backup could not be read. No settings were changed.'); return
	end
	if restore and not backup then record(mode, 'no backup'); message('There is no previous Blizzard settings backup to restore.'); return end
	local groups = {
		{'Auto Loot', 'autoLootDefault','1'},
		{'Press and Hold Casting', 'ActionButtonUseKeyHeldSpell','1'},
		{'Soft Interact', 'SoftTargetInteract','3'},
		{'Interactable object icon', 'SoftTargetIconGameObject','1'},
		{'Always Show Nameplates', 'nameplateShowAll','1'},
		{'Status text', 'statusTextDisplay','NUMERIC', 'statusText','1'},
		{'Reduce camera motion', 'CameraKeepCharacterCentered','0', 'CameraReduceUnexpectedMovement','1'},
		{'Alternate full-screen effects', 'overrideScreenFlash','1'},
	}
	if client == 'Retail' then groups[#groups+1] = {'Quest text contrast', 'questTextContrast','4'} end
	local function plain(v) return not (issecretvalue and issecretvalue(v)) end
	local function current(k)
		if not (C_CVar and C_CVar.GetCVarInfo and C_CVar.SetCVar) then return nil,'API unavailable' end
		local ok,v,_,_,character,locked,_,readonly = pcall(C_CVar.GetCVarInfo,k)
		if not ok or not plain(v) or type(v) ~= 'string' then return nil,'unavailable' end
		if not plain(character) or not plain(locked) or not plain(readonly) or character ~= false or locked ~= false or readonly ~= false then return nil,'restricted or incompatible scope' end
		return v
	end
	local function same(a,b)
		return a ~= nil and b ~= nil and (a == b or (tonumber(a) ~= nil and tonumber(a) == tonumber(b)))
	end
	local values = backup and backup.values or {}
	local plan, issues = {}, {}
	local function issue(g,reason)
		issues[#issues+1] = g[1]..' ('..reason..')'
		record(mode..' '..g[1],reason)
	end
	-- Snapshot every participating setting before any native write, including coupled options.
	for _,g in ipairs(groups) do
		local saved, reason, hasBackup = {}, nil, false
		for i=2,#g,2 do if values[g[i]] ~= nil then hasBackup=true end end
		if not restore or hasBackup then
			for i=2,#g,2 do
				local k=g[i]
				if hasBackup and type(values[k]) ~= 'string' then reason='incomplete backup'; break end
				saved[k],reason=current(k)
				if reason then break end
			end
			if reason then issue(g,reason) else
				if not hasBackup then for k,v in pairs(saved) do values[k]=v end end
				plan[#plan+1]={group=g, before=saved}
			end
		end
	end
	if #plan>0 and not backup then ConsolePortVRBlizzardPresetBackup={version=1,client=client,values=values} end
	record(mode,'confirmed request')
	local function change(g,target)
		for i=2,#g,2 do
			local k=g[i]
			local now,why=current(k)
			if not now then return false,why end
			if not same(now,target[k]) then
				local ok,accepted=pcall(C_CVar.SetCVar,k,target[k])
				if not ok or accepted==false then return false,'write denied' end
			end
		end
		for i=2,#g,2 do if not same(current(g[i]),target[g[i]]) then return false,'readback mismatch' end end
		return true
	end
	local verified,needsReload=0,false
	local proxies={SoftTargetInteract='PROXY_ENABLE_INTERACT',SoftTargetIconGameObject='PROXY_INTERACT_ICONS',
		statusTextDisplay='PROXY_STATUS_TEXT',CameraKeepCharacterCentered='PROXY_SICKNESS',questTextContrast='PROXY_QUEST_TEXT_CONTRAST'}
	local function reloadFlag(k)
		local ui=_G.Settings
		if not (ui and ui.GetSetting and ui.CommitFlag and ui.CommitFlag.UIReload) then return false end
		local ok,setting=pcall(ui.GetSetting,k)
		if ok and setting and setting.HasCommitFlag then
			local read,flag=pcall(setting.HasCommitFlag,setting,ui.CommitFlag.UIReload)
			return read and flag
		end
	end
	for _,entry in ipairs(plan) do
		local g,target=entry.group,{}
		for i=2,#g,2 do target[g[i]]=restore and values[g[i]] or g[i+1] end
		local ok,reason=change(g,target)
		if ok then entry.target=target else
			local reverted=change(g,entry.before)
			issue(g,reason..(reverted and '; prior values verified' or '; rollback unverified'))
		end
	end
	for _,entry in ipairs(plan) do
		if entry.target then
			local g,matched=entry.group,true
			for i=2,#g,2 do
				local k=g[i]
				if not same(current(k),entry.target[k]) then matched=false end
				if not same(entry.before[k],entry.target[k]) and
					(reloadFlag(k) or (proxies[k] and reloadFlag(proxies[k]))) then needsReload=true end
			end
			if matched then verified=verified+1; record(mode..' '..g[1],'values verified')
			else issue(g,'final readback mismatch') end
		end
	end
	if needsReload then message('Blizzard marks a changed setting as requiring a UI reload. Reload when convenient.') end
	if restore and #issues==0 then ConsolePortVRBlizzardPresetBackup=nil end
	record(mode,#issues==0 and 'readback complete' or 'incomplete')
	message(('%s: %d Blizzard options verified by readback.'):format(restore and 'Restore' or 'Apply',verified))
	if #issues>0 then message('Could not complete: '..table.concat(issues,', ')..'.') end
	if not restore and client=='Forever' then message('Quest text contrast skipped on WoW Forever.') end
end

local function confirmBlizzardPreset(restore)
	CPAPI.Popup(restore and 'ConsolePort_RestoreBlizzardSettings' or 'ConsolePort_RecommendedBlizzardSettings', {
		text = restore and 'Restore the Blizzard settings saved before the preset was applied? This replaces later edits to those settings.'
			or 'Apply the recommended Blizzard settings? Your previous values will be saved for restoration. Your bindings and layouts will stay unchanged.',
		button1 = ACCEPT, button2 = CANCEL, hideOnEscape = true,
		OnAccept = function() blizzardPreset(restore) end,
	})
end

Settings:AddProvider(function(AddSetting)
	local function shortcut(main, head, name, callback)
		AddSetting(main, head, {
			type = env.Elements.Button, text = name, field = {name = name},
			atlas = 'RedButton-Expand', callback = callback, sort = 1000,
		})
	end
	shortcut('System & Maintenance', 'Blizzard Settings', 'Recommended Blizzard Settings', function() confirmBlizzardPreset(false) end)
	shortcut('System & Maintenance', 'Blizzard Settings', 'Restore Previous Blizzard Settings', function() confirmBlizzardPreset(true) end)
	if CPAPI.OpenAdventure then
		shortcut('Quality of Life','Gameplay Assistance','Adventure dashboard',function()
			CPAPI.OpenAdventure('Adventure')
		end)
	end
	shortcut('System & Maintenance', 'Profiles & Backup', 'Back up settings', function()
		env:TriggerEvent('OnExportButtonClicked')
	end)
	shortcut('System & Maintenance', 'Profiles & Backup', 'Restore a backup', function()
		env:TriggerEvent('OnImportButtonClicked')
	end)
	if SlashCmdList and SlashCmdList.CPBUGJOURNAL then
		shortcut('System & Maintenance', 'VR Journal', 'Open VR Journal', SlashCmdList.CPBUGJOURNAL)
	end
	if C_AddOns and C_AddOns.IsAddOnLoaded('ConsolePort_Bar') then
		shortcut('HUD & Action Bars', 'HUD Appearance', 'Edit action bars and HUD', function()
			ConsolePortConfig:SetCurrentPanel(BINDING_HEADER_ACTIONBAR)
		end)
	end
end)

Settings:AddProvider(function(AddSetting, GetSortIndex)
	local main, head = 'System & Maintenance', 'Modules';
	local sort, toggle = GetSortIndex(main, head), env.Elements.ModuleToggle;
	for i, entry in db.Modules:Enumerate() do
		if ( not entry.hide and db.Modules:IsInstalled(entry) ) then
			local data = toggle:Data({
				entry = entry;
				varID = ('Module/%s'):format(entry.id);
			})
			data.type = toggle;
			data.sort = sort + i;
			AddSetting(main, head, data)
		end
	end
end)

-----------------------------------------------------------
-- Console settings (game native)
-----------------------------------------------------------
Settings:AddProvider(function(AddSetting, GetSortIndex)
	local privateCVars = {
	GamePadEmulateTapWindowMs = true, GamePadOverlapMouseMs = true, CursorCenteredYPos = true, GamePadCursorSpeedStart = true,
	GamePadCursorSpeedAccel = true, GamePadCursorSpeedMax = true, GamePadTouchCursorMoveThreshold = true, GamePadTouchCursorAccel = true,
	GamePadTouchCursorSpeed = true, GamePadTouchTapMaxMs = true, GamePadCameraLookMaxYaw = true, GamePadCameraLookMaxPitch = true,
	CameraFollowGamepadAdjustDelay = true, CameraFollowGamepadAdjustEaseIn = true,
	HardwareCursor=true, synchronizeBindings=true, synchronizeConfig=true, interactOnLeftClick=true, test_cameraDynamicPitch=true, test_cameraOverShoulder=true, SoftTargetTooltipLocked=true}
	local ConsoleCategoryMap = {
		Bindings  = 'Controller & Input';
		Camera    = 'Camera & Movement';
		Interact  = 'Controller & Input';
		Mouse     = 'Controller & Input';
		System    = 'System & Maintenance';
		Tooltips  = 'HUD & Action Bars';
		Touchpad  = 'Controller & Input';
	};

	local ConsoleListMap = {
		Bindings = KEY_BINDINGS_MAC;
		Camera   = CAMERA_LABEL;
		Interact = UNIT_FRAME_DROPDOWN_SUBSECTION_TITLE_INTERACT;
		Mouse    = 'Mouse & Interaction';
		System   = 'Client Preferences';
	};

	for head, group in pairs(db.Console) do
		local main = ConsoleCategoryMap[head] or 'System & Maintenance';
		local list = ConsoleListMap[head] or head;
		local sort = GetSortIndex(main, list);
		for i, data in ipairs(group) do
			-- Sanity check: if the cvar is nil, it does not exist in
			-- the current game version. Skip it.
			local value = GetCVar(data.cvar);
			if value ~= nil and not privateCVars[data.cvar] then
				data[DP] = (data[DP] or data.type()):Set(value);
				AddSetting(main, list, {
					varID = data.cvar;
					field = data;
					sort  = data.sort or (sort + i);
					type  = env.Elements.Cvar;
				});
			end
		end
	end
end)

-----------------------------------------------------------
-- Mapper profile settings (game native)
-----------------------------------------------------------
Settings:AddProvider(function(AddSetting, GetSortIndex)
	local ProfileCategoryMap = {
		Movement = 'Camera & Movement';
		Camera   = 'Camera & Movement';
	};

	local ProfileListMap = {
		Camera = CAMERA_LABEL;
	};

	for head, group in pairs(db.Profile) do
		local main = ProfileCategoryMap[head] or 'Controller & Input';
		local list = ProfileListMap[head] or head;
		local sort = GetSortIndex(main, list);
		for i, data in ipairs(group) do
			if not data.hide then
				data[DP] = (data[DP] or data.data())
				AddSetting(main, list, {
					varID = data.path;
					field = data;
					sort  = sort + i;
					type  = env.Elements.Mapper;
				});
			end
		end
	end
end)

-----------------------------------------------------------
-- Binding presets and meta configuration
-----------------------------------------------------------
Settings:AddProvider(function(AddSetting, GetSortIndex)
	local main, head = 'Controller & Input', KEY_BINDINGS_MAC;
	local sort = GetSortIndex(main, head);

	-- Toggle character bindings on/off
	AddSetting(main, head, {
		sort  = 0;
		type  = env.Elements.CharacterBindings;
		field = { before = true };
	})


end)

-----------------------------------------------------------
-- Bindings
-----------------------------------------------------------
Settings:AddProvider(function(AddSetting, GetSortIndex)
	local main, head = 'Controller & Input', KEY_BINDINGS_MAC;
	local sort = GetSortIndex(main, head);
	local bindings = env.BindingInfo:GetEditorBindings()

	AddSetting(main, head, {
		sort  = sort + 1;
		type  = env.Elements.Title;
		text  = CATEGORIES;
		field = { after = true };
	})

	for category, set in env.table.spairs(bindings) do
		local list = category:trim();
		head = list == KEY_BINDINGS_MAC and ACTIONBARS_LABEL or KEY_BINDINGS_MAC;
		sort = GetSortIndex(main, head);
		for i, info in ipairs(set) do
			if info.name:match('^PREFACE') then
				AddSetting(main, head, {
					sort  = sort + i;
					type  = env.Elements.Subtitle;
					text  = _G[info.name] or info.name;
					field = {
						list = list;
						xtra = true;
					};
				})
			else
				AddSetting(main, head, {
					sort     = sort + i;
					type     = env.Elements.Binding;
					binding  = info.binding;
					readonly = info.readonly;
					field = {
						name = info.name;
						list = list;
						xtra = true;
					};
				})
			end
		end
	end
end)

-----------------------------------------------------------
-- Action bars
-----------------------------------------------------------
env.ActionBarsProvider = (function(main, head, excludeSearch, AddSetting, GetSortIndex)
	local sort = GetSortIndex(main, head);

	for groupID, container in db:For('Actionbar/Pages') do
		local shouldDrawBars = container();
		if shouldDrawBars then
			for barIndex, barID in ipairs(container) do
				local list, name, icon, prio;

				local stanceBarInfo = db.Actionbar.Lookup.Stances[barID];
				local sortGroup = groupID;
				if stanceBarInfo and stanceBarInfo.name then
					list = db.Actionbar:GetPrimaryName(barID);
					icon = stanceBarInfo.iconID;
					name = stanceBarInfo.name;
					prio = 0;
					sortGroup = db.Actionbar:GetPrimaryGroupID(barID);
				else
					list = db.Actionbar.Names[container];
					name = db.Actionbar.Names[barID];
					prio = 50;
				end

				AddSetting(main, head, {
					type = env.Elements.ActionbarMapper;
					sort = sort + sortGroup * 100 + prio + barIndex;
					bar  = barID;
					field = {
						name = name;
						list = list;
						icon = icon;
						advd = true;
						expd = list == PRIMARY;
						info = stanceBarInfo;
						excludeSearch = excludeSearch;
					};
				})
			end
		end
	end

	return 'OnShapeshiftFormInfoChanged', 'Settings/bindingShowExtraBars';
end);

-----------------------------------------------------------
-- Base customizations to data sets/provider
-----------------------------------------------------------
Settings:AddMutator(function(AddSetting, _, interface)
	-- Enforce the sort order of the main categories.
	
	interface['Controller & Input'][KEY_BINDINGS_MAC].sort = 1;

	-- Add custom device select setting.
	if CPAPI.SetSoleMainGamepad then
        AddSetting('Controller & Input', 'Controller Setup', {
            type = env.Elements.MainGamepad;
            sort = 1;
            field = { name='Press here to set main gamepad'; list=SYSTEM };
        })
    end
	local deviceSelect = env.Elements.DeviceSelect;
	local deviceSelectData = deviceSelect:Data()
	AddSetting('Controller & Input', 'Controller Setup', {
		varID = deviceSelectData.varID;
		field = deviceSelectData.field;
		type  = deviceSelect;
		sort  = 0;
	})
	interface['Controller & Input']['Controller Setup'].sort = 1;
end)

Settings:AddMutator(function(_, _, interface)
	-- Sort Gameplay/Bindings/Settings to appear before other categories.
	-- This is to force emulations to be shown first, but in an "advanced"
	-- category and therefore collapsed. Without the sort, it would first
	-- process the addon variables, which would put advanced first.
	--
	-- The reasoning behind this is to prevent accidental changes to the
	-- core settings by having them immediately visible when you open
	-- settings (touchscreens are especially prone to this).
	local core = SETTINGS;
	local data = interface['Controller & Input'][KEY_BINDINGS_MAC];
	table.sort(data, function(a, b)
		if a.field.list == core and b.field.list ~= core then
			return true;
		elseif a.field.list ~= core and b.field.list == core then
			return false;
		end
		return a.sort < b.sort;
	end)
end)