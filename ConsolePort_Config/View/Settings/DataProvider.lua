local DP, env, db, _, L = 1, CPAPI.GetEnv(...);
local Settings = env:GetContextPanel();

-----------------------------------------------------------
-- Sorting
-----------------------------------------------------------
do local GroupOrder = {
		[SETTING_GROUP_GAMEPLAY]   = 1;
		[SETTING_GROUP_SYSTEM]     = 2;
		[BINDING_HEADER_TARGETING] = 3;
		[INTERFACE_LABEL]          = 4;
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
Settings:AddProvider(function(AddSetting)
	foreach(db.Variables, function(var, data)
		local head = data.head or MISCELLANEOUS;
		local main = data.main or SETTINGS;
		if data.hide then
			return;
		end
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
Settings:AddProvider(function(AddSetting, GetSortIndex)
	local main, head = SETTING_GROUP_SYSTEM, 'Modules';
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
-- Device profiles
-----------------------------------------------------------
Settings:AddProvider(function(AddSetting, GetSortIndex)
	local numAddedDevices = 0;
	local deviceProfile = env.Elements.DeviceProfile;
	for name, device in db.Gamepad:EnumerateDevices() do
		if device.Layout then
			local sort = GetSortIndex(SETTING_GROUP_SYSTEM, GENERAL);
			local data = deviceProfile:Data({
				device = device;
				varID  = ('Gamepad/Template/Gamepads/%s'):format(name);
			});
			numAddedDevices = numAddedDevices + 1;
			data.type = deviceProfile;
			data.sort = sort + numAddedDevices;
			AddSetting(SETTING_GROUP_SYSTEM, GENERAL, data);
		end
	end
end)

-----------------------------------------------------------
-- Console settings (game native)
-----------------------------------------------------------
Settings:AddProvider(function(AddSetting, GetSortIndex)
	local ConsoleCategoryMap = {
		Bindings  = SETTING_GROUP_GAMEPLAY;
		Camera    = SETTING_GROUP_SYSTEM;
		Interact  = BINDING_HEADER_TARGETING;
		Mouse     = SETTING_GROUP_SYSTEM;
		System    = SETTING_GROUP_SYSTEM;
		Tooltips  = BINDING_HEADER_TARGETING;
		Touchpad  = SETTING_GROUP_SYSTEM;
	};

	local ConsoleListMap = {
		Bindings = KEY_BINDINGS_MAC;
		Camera   = CAMERA_LABEL;
		Interact = UNIT_FRAME_DROPDOWN_SUBSECTION_TITLE_INTERACT;
		Mouse    = 'Reticle';
		System   = GENERAL;
	};

	for head, group in pairs(db.Console) do
		local main = ConsoleCategoryMap[head] or SETTINGS;
		local list = ConsoleListMap[head] or head;
		local sort = GetSortIndex(main, list);
		for i, data in ipairs(group) do
			-- Sanity check: if the cvar is nil, it does not exist in
			-- the current game version. Skip it.
			local value = GetCVar(data.cvar);
			if ( value ~= nil ) then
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
		Movement = SETTING_GROUP_SYSTEM;
		Camera   = SETTING_GROUP_SYSTEM;
	};

	local ProfileListMap = {
		Camera = CAMERA_LABEL;
	};

	for head, group in pairs(db.Profile) do
		local main = ProfileCategoryMap[head] or SETTINGS;
		local list = ProfileListMap[head] or head;
		local sort = GetSortIndex(main, list);
		for i, data in ipairs(group) do
			data[DP] = (data[DP] or data.data())
			AddSetting(main, list, {
				varID = data.path;
				field = data;
				sort  = sort + i;
				type  = env.Elements.Mapper;
			});
		end
	end
end)

-----------------------------------------------------------
-- Binding presets and meta configuration
-----------------------------------------------------------
Settings:AddProvider(function(AddSetting, GetSortIndex)
	local main, head = SETTING_GROUP_GAMEPLAY, KEY_BINDINGS_MAC;
	local sort = GetSortIndex(main, head);
	local list = L'Presets';

	-- Toggle character bindings on/off
	AddSetting(main, head, {
		sort  = 0;
		type  = env.Elements.CharacterBindings;
		field = { before = true };
	})

	-- Presets
	local function AddPreset(meta, preset, readonly, key, layout)
		sort = GetSortIndex(main, head);
		local datapoint = {
			sort     = sort + 1;
			type     = env.Elements.BindingPreset;
			meta     = meta;
			preset   = preset;
			readonly = readonly;
			key      = key;
			layout   = layout;
			field    = {
				name = meta.Name;
				list = list;
				advd = true;
			};
		};
		return datapoint, AddSetting(main, head, datapoint)
	end

	-- The empty preset overwrites all bindings, so we're using it as a base
	-- for other presets, to wipe out residual bindings.
	local table, emptyPreset = db.table, db.Gamepad:GetBindingsTemplate();

	local function MakePreset(bindings)
		return table.merge(table.copy(emptyPreset), table.copy(bindings))
	end

	-- Add the "Add Preset" button
	AddSetting(main, head, {
		sort  = GetSortIndex(main, head) + 1;
		type  = env.Elements.BindingPresetAdd;
		add   = AddPreset;
		make  = MakePreset;
		field = {
			name = ADD;
			list = list;
			advd = true;
		};
	})

	-- Starting layouts of the active device
	local device = env:GetActiveDevice()
	local splash = device and db('Gamepad/Index/Splash/'..device.Name)
	for _, layout in ipairs(db.Gamepad:GetLayouts()) do
		AddPreset({
			Name = layout.name;
			Icon = ( splash and not layout.blank )
				and CPAPI.GetAsset([[Splash\Gamepad\]]..splash)
				or  CPAPI.GetAsset([[Icons\64\xbox_c_options]]);
		}, nil, true, layout.id, layout);
	end

	-- Presets from saved character data
	for key, settings in db:For('Shared/Data', true) do
		if settings.Bindings then
			local datapoint, store = AddPreset(settings.Meta, MakePreset(settings.Bindings), false, key);
			datapoint.store = store;
		end
	end
	return 'Gamepad/Active';
end)

-----------------------------------------------------------
-- Bindings
-----------------------------------------------------------
-- @param options : how the rows behave
--   head          : one head for every category, sorted by kind without one
--   event, pair   : passed to each binding row
--   current       : binding drawn as the one in use
--   pickReadOnly  : read-only bindings are offered like the rest
--   excludeSearch : rows stay out of search results
env.BindingsProvider = function(options, AddSetting, GetSortIndex)
	local main, info = SETTING_GROUP_GAMEPLAY, env.BindingInfo;
	local bindings = info:RefreshDictionary()
	for category, set in env.table.spairs(bindings) do
		local list = category:trim();
		local head = options.head
			or ( info:IsActionbarCategory(list) and ACTIONBARS_LABEL or KEY_BINDINGS_MAC );
		local sort = GetSortIndex(main, head);
		for i, binding in ipairs(set) do
			local isPreface = binding.name:match('^PREFACE');
			local name = not isPreface and binding.name or nil;
			if ( name and binding.binding == options.current ) then
				name = GREEN_FONT_COLOR:WrapTextInColorCode(name)
			end
			AddSetting(main, head, {
				sort     = sort + i;
				type     = isPreface and env.Elements.Subtitle or env.Elements.Binding;
				text     = isPreface and ( _G[binding.name] or binding.name ) or nil;
				binding  = binding.binding;
				readonly = not options.pickReadOnly and binding.readonly or nil;
				pair     = options.pair;
				event    = options.event;
				field = {
					name = name;
					list = list;
					xtra = true;
					excludeSearch = options.excludeSearch;
				};
			})
		end
	end
end

Settings:AddProvider(function(AddSetting, GetSortIndex)
	local main, head = SETTING_GROUP_GAMEPLAY, KEY_BINDINGS_MAC;
	local sort = GetSortIndex(main, head);

	AddSetting(main, head, {
		sort  = sort + 1;
		type  = env.Elements.Title;
		text  = CATEGORIES;
		field = { after = true };
	})

	env.BindingsProvider({}, AddSetting, GetSortIndex)
end)

-----------------------------------------------------------
-- Action bars
-----------------------------------------------------------
env.ActionBarsProvider = (function(main, head, excludeSearch, AddSetting, GetSortIndex)
	local sort = GetSortIndex(main, head);

	-- Toggle character bindings on/off
	AddSetting(main, head, {
		sort  = 0;
		type  = env.Elements.CharacterBindings;
		field = { before = true };
	})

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
					local owner = db.Wiring:GetPageOwners(barID)[1];
					local ownerIndex = owner and tIndexOf(db.Actionbar:GetPrimarySet(barID), owner.bar);
					if ownerIndex then
						prio, barIndex = 50, ownerIndex + ( barIndex / 100 );
					end
				else
					list = db.Actionbar.Names[container];
					name = db.Actionbar.Names[barID];
					prio = 50;
				end

				AddSetting(main, head, {
					type = env.Elements.ActionbarMapper;
					sort = sort + sortGroup * 100 + prio + barIndex;
					bar  = barID;
					page = db.Actionbar:GetBarNumber(barID);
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

	return 'OnShapeshiftFormInfoChanged', 'Settings/bindingShowExtraBars', 'OnBarWiringChanged';
end); Settings:AddProvider(GenerateClosure(env.ActionBarsProvider,
	SETTING_GROUP_GAMEPLAY, -- main
	ACTIONBARS_LABEL,       -- head
	false                   -- excludeSearch
));

-----------------------------------------------------------
-- Base customizations to data sets/provider
-----------------------------------------------------------
Settings:AddMutator(function(AddSetting, _, interface)
	-- Enforce the sort order of the main categories.
	interface[SETTING_GROUP_SYSTEM][GENERAL].sort = 1;
	interface[SETTING_GROUP_GAMEPLAY][KEY_BINDINGS_MAC].sort = 1;

	-- Add custom device select setting.
	local deviceSelect = env.Elements.DeviceSelect;
	local deviceSelectData = deviceSelect:Data()
	AddSetting(SETTING_GROUP_SYSTEM, GENERAL, {
		varID = deviceSelectData.varID;
		field = deviceSelectData.field;
		type  = deviceSelect;
		sort  = 0;
	})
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
	local data = interface[SETTING_GROUP_GAMEPLAY][KEY_BINDINGS_MAC];
	table.sort(data, function(a, b)
		if a.field.list == core and b.field.list ~= core then
			return true;
		elseif a.field.list ~= core and b.field.list == core then
			return false;
		end
		return a.sort < b.sort;
	end)
end)