local env, db, _, L = CPAPI.GetEnv(...);
local MAX_ACCOUNT_MACROS = CPAPI.MAX_ACCOUNT_MACROS;

---------------------------------------------------------------
-- Consts
---------------------------------------------------------------
local KEYS_MARK  = BLUE_FONT_COLOR:WrapTextInColorCode(CTRL_KEY_TEXT ..'+A');
local KEYS_COPY  = BLUE_FONT_COLOR:WrapTextInColorCode(CTRL_KEY_TEXT ..'+C');
local KEYS_PASTE = BLUE_FONT_COLOR:WrapTextInColorCode(CTRL_KEY_TEXT ..'+V');

local KEYS_COPY_STRING = ('%s + %s'):format(KEYS_MARK, KEYS_COPY)
local EXPORT_DATA_TEXT = L('EXPORT_DATA_TEXT', KEYS_COPY_STRING)

local IMPORT_DATA_TEXT = L('IMPORT_DATA_TEXT', KEYS_COPY_STRING, KEYS_PASTE)
local IMPORT_FAILED_TEXT = L('IMPORT_FAILED_TEXT');

local PFX = '^ConsolePort'; -- alias path pattern prefix
local function P(pattern) return PFX..pattern..'$' end;

---------------------------------------------------------------
-- Map of aliases to replace display keys and values
---------------------------------------------------------------
local AliasMap = {
	key = {
		['^$'] = function()
			return ('|cFF757575%s|r'):format(NONE)
		end;
		['^(%u?[^PAD]*)(PAD[%d%u]+)$'] = function(mod, button)
			local buttonSlug = ConsolePort:GetFormattedButtonCombination(button, mod)
			if buttonSlug:match('ALL_MISSING') then
				return ('|cFF757575%s%s|r'):format(mod, button);
			end
			return buttonSlug;
		end;
	};
	path = {
		[P'Bindings']    = KEY_BINDINGS_MAC;
		[P'Settings']    = INTERFACE_OPTIONS;
		[P'Utility1']    = L'Rings (Character)';
		[P'Utility2']    = L'Rings (Account)';
		[P'Configs']     = L'Device Mappings';
		[P'Cvars']       = L'Device Settings';
		[P'Devices']     = L'Device Profiles';
		[P'_BarLayout']  = L'Action Bar Setup';
		[P'_BarPresets'] = L'Action Bar Presets';
		[P'_BarLoadout'] = L'Action Bar Loadout';
		[P'_BarSetup']   = L'Action Bar Loadout (Deprecated)';
		[P'_Talents']    = TALENTS;
		[P'Bindings/(%u+%d?)/(.*)'] = function(button, mod)
			return ConsolePort:GetFormattedButtonCombination(button, mod)
		end;
		[P'Configs/%d+/(%l%a+)'] = function(variable)
			return variable:gsub('(%u+)', ' %1'):gsub('^%l', string.upper)
		end;
		[P'Cvars/(%a+)/([%a_]+)'] = function(section, cvar)
			local section = db.Console[section];
			if section then
				for i, data in ipairs(section) do
					if (data.cvar == cvar) then
						return data.name;
					end
				end
			end
			return cvar;
		end;
		[P'Settings/(%w+)'] = function(variable)
			local var = db('Variables/'..variable);
			if type(var) == 'table' then
				return ('|cFF757575%s|r\n%s'):format(var.head or NOT_APPLICABLE, var.name)
			end
			return variable;
		end;
		[P'Utility%d/([^/]+)'] = function(setID)
			if ( tonumber(setID) == 1 ) then
				return BLUE_FONT_COLOR:WrapTextInColorCode(DEFAULT);
			end
			return db.Rings and db.Rings:GetBindingDisplayNameForSet(setID) or setID;
		end;
		[P'Utility%d/%w+/(%d+)'] = function(buttonID)
			return L('Button |cFF00FFFF%s|r', buttonID)
		end;
	};
	value = {
		['^""$'] = function()
			return ('|cFF757575%s|r'):format(NONE)
		end;
		['^"none"$'] = function()
			return ('|cFF757575%s|r'):format(NONE)
		end;
		['^"([%u%d]+)"$'] = function(binding)
			env.BindingInfo:RefreshDictionary()
			return env.BindingInfo:GetBindingName(binding) or ('%q'):format(binding)
		end;
		['^"(CLICK %w+:%w+)"$'] = function(binding)
			local _, _, name = db.Bindings:GetDescriptionForBinding(binding)
			return name or ('%q'):format(binding)
		end;
		['^"(%u?[^PAD]*)(PAD[%d%u]+)"$'] = function(mod, button)
			local buttonSlug = ConsolePort:GetFormattedButtonCombination(button, mod)
			if buttonSlug:match('ALL_MISSING') then
				return ('|cFF757575%s%s|r'):format(mod, button);
			end
			return buttonSlug;
		end;
	};
};

local AliasMapExport = db.table.merge({
	path = {
		[P'_BarLoadout/(%d+)/?(%d*)'] = function(pageID, buttonID)
			local actionID = tonumber(buttonID) and db.Actionbar:GetSlotID(tonumber(pageID), tonumber(buttonID));
			if actionID then
				return ('|cFF00FFFF%s|r: %s'):format(buttonID,
					env.BindingInfo:GetActionInfo(actionID) or ('|cFF757575%s|r'):format(NONE))
			end
			return L('Page |cFF00FFFF%s|r', pageID)
		end;
	}
}, AliasMap)

---------------------------------------------------------------
-- Pickup handlers
---@todo Move this to game model.
---------------------------------------------------------------
local ActionPickupHandlers = {
	spell = function(id) return C_Spell.PickupSpell(id) end;
	item = function(id) return C_Item.PickupItem(id) end;
	summonpet    = C_PetJournal and C_PetJournal.PickupPet;
	equipmentset = function(id)
		local setID = C_EquipmentSet.GetEquipmentSetID(id)
		if setID then
			return C_EquipmentSet.PickupEquipmentSet(setID)
		end
	end;
	summonmount  = function(id)
		local mountInfo = {C_MountJournal.GetMountInfoByID(id)}
		local spellID, isCollected = mountInfo[2], mountInfo[11];
		if not isCollected then return end
		-- HACK: Have to do all this because you can't pickup mount by mount ID.
		C_MountJournal.SetDefaultFilters()
		for i=1, C_MountJournal.GetNumDisplayedMounts() do
			if select(2, C_MountJournal.GetDisplayedMountInfo(i)) == spellID then
				return C_MountJournal.Pickup(i)
			end
		end
	end;
	flyout = function(id)
		local SKILLTYPE_FLYOUT = CPAPI.SKILLTYPE_FLYOUT;
		local BOOKTYPE_SPELL = CPAPI.BOOKTYPE_SPELL;
		for tab = 1, CPAPI.GetNumSpellTabs() do
			local spellTabInfo = CPAPI.GetSpellTabInfo(tab)
			local slots, offset = spellTabInfo.numSpellBookItems, spellTabInfo.itemIndexOffset;
			for i = (offset or 0) + 1, (offset or 0) + (slots or 0) do
				local spellInfo = CPAPI.GetSpellBookItemInfo(i, BOOKTYPE_SPELL)
				if spellInfo.itemType == SKILLTYPE_FLYOUT and spellInfo.actionID == id then
					return CPAPI.PickupSpellBookItem(i, BOOKTYPE_SPELL)
				end
			end
		end
	end;
	macro = function(id, name, icon, body)
		if not name or not body then return end
		local function IsEquivalentMacro(mName, mIcon, mBody)
			return ( mName == name and mIcon == icon and mBody == body )
		end
		-- Try to find equivalent macro
		if ( id and IsEquivalentMacro(GetMacroInfo(id)) ) then
			return PickupMacro(id)
		end
		local global, perChar = GetNumMacros()
		for i=1, global do
			if IsEquivalentMacro(GetMacroInfo(i)) then
				return PickupMacro(i)
			end
		end
		for i=1, perChar do
			if IsEquivalentMacro(GetMacroInfo(MAX_ACCOUNT_MACROS + i)) then
				return PickupMacro(MAX_ACCOUNT_MACROS + i)
			end
		end
		-- Create new macro
		local createOK, macroID = pcall(CreateMacro, name, icon, body, (id or 0) > MAX_ACCOUNT_MACROS)
		if createOK and macroID then
			return PickupMacro(macroID)
		end
	end;
};

---------------------------------------------------------------
-- Macro identity
---------------------------------------------------------------
-- Retail-based clients report a macro action as its resolved spell
-- or item, so the macro index has to be recovered from the action
-- name and narrowed by what the macro casts or uses.
local function IsMacroPayload(index, id, subType)
	if ( subType == 'spell' ) then
		return GetMacroSpell(index) == id;
	elseif ( subType == 'item' ) then
		local link = select(2, GetMacroItem(index))
		return link and tonumber(link:match('item:(%d+)')) == id;
	end
	return true;
end

local function FindMacroIndex(actionID, id, subType)
	local name = GetActionText(actionID)
	if ( not subType and GetMacroInfo(id) == name ) then
		return id;
	end
	local global, perChar = GetNumMacros()
	local sameName;
	for i = 1, global + perChar do
		local index = i > global and (MAX_ACCOUNT_MACROS + i - global) or i;
		if ( GetMacroInfo(index) == name ) then
			if IsMacroPayload(index, id, subType) then
				return index;
			end
			sameName = sameName or index;
		end
	end
	return sameName;
end

local function GetMacroActionInfo(actionID, id, subType)
	local index = FindMacroIndex(actionID, id, subType)
	if not index then
		CPAPI.Log('Could not identify the macro in action slot %d; it will be left out of the export.', actionID)
		return {'macro'};
	end
	return {'macro', index, GetMacroInfo(index)};
end

---------------------------------------------------------------
-- Generate content for the browser
---------------------------------------------------------------
local Aggregators = {
	ConsolePortUtility1 = function() return db.Rings and db.Rings.Data end;
	ConsolePortUtility2 = function() return db.Rings and db.Rings.Shared end;
	ConsolePortBindings = function() return db.Gamepad:GetBindings(true) end;
	ConsolePortDevices  = function() return ConsolePortDevices end;
	ConsolePortSettings = function()
		local settings = {};
		for varID in db:For('Variables') do
			settings[varID] = db(varID)
		end
		return settings;
	end;
	ConsolePortConfigs  = function()
		local configs;
		for i, config in ipairs(C_GamePad.GetAllConfigIDs()) do
			configs = configs or {};
			configs[i] = C_GamePad.GetConfig(config)
		end
		return configs;
	end;
	ConsolePortCvars = function()
		local vars, var = {};
		for header, set in pairs(db.Console) do
			vars[header] = vars[header] or {};
			for i, data in ipairs(set) do
				var = GetCVar(data.cvar)
				vars[header][data.cvar] = tonumber(var) or var;
			end
		end
		return vars;
	end;
	ConsolePort_BarLayout = function() return _G[db('BarLayoutKey') or 'ConsolePort_BarLayout'] end;
	ConsolePort_BarPresets = function() return ConsolePort_BarPresets end;
	ConsolePort_BarLoadout = function()
		local actions = {};
		for _, page in ipairs(db.Actionbar:GetExportableBars()) do
			actions[page] = {};
			for slot = 1, db.Actionbar:GetBarWidth(page) do
				local actionID = db.Actionbar:GetSlotID(page, slot);
				local actionInfo = {GetActionInfo(actionID)}
				if ( actionInfo[1] == 'macro' ) then
					actionInfo = GetMacroActionInfo(actionID, actionInfo[2], actionInfo[3])
				end
				actions[page][slot] = actionInfo;
			end
		end
		return actions;
	end;
	ConsolePort_BarSetup = nop;
}

local Evaluators = {
	{'ConsolePortSettings', function(settings)
		for varID, value in pairs(settings) do
			if ( db(varID) ~= value ) then
				db('Settings/'..varID, value)
			end
		end
	end};
	{'ConsolePortCvars', function(vars)
		for header, set in pairs(vars) do
			for cvar, value in pairs(set) do
				SetCVar(cvar, value)
			end
		end
	end};
	{'ConsolePortBindings', function(bindings)
		local bindingSetID = GetCurrentBindingSet()
		for btn, set in pairs(bindings) do
			for mod, binding in pairs(set) do
				env:SetBinding(mod..btn, binding)
			end
		end
		CPAPI.SaveBindings(bindingSetID)
	end};
	{'ConsolePortUtility1', function(data)
		for setID, set in pairs(data) do
			db('Rings/Data/'..setID, set)
		end
		return true;
	end};
	{'ConsolePortUtility2', function(data)
		for setID, set in pairs(data) do
			db('Rings/Shared/'..setID, set)
		end
		return true;
	end};
	{'ConsolePortDevices', function(devices)
		ConsolePortDevices = devices;
		return true;
	end};
	{'ConsolePortConfigs', function(configs)
		for i, config in pairs(configs) do
			C_GamePad.SetConfig(config)
		end
	end};
	{'ConsolePort_BarLayout', function(setup)
		-- The character's own layout, or the shared one if it uses that.
		_G[db('BarLayoutKey') or 'ConsolePort_BarLayout'] = setup;
		return true;
	end};
	{'ConsolePort_BarPresets', function(presets)
		ConsolePort_BarPresets = presets;
		return true;
	end};
	{'ConsolePort_BarLoadout', function(actions)
		if GetCursorInfo() then
			CPAPI.Log('Clear the cursor before importing an action bar loadout.')
			return
		end
		for page, set in pairs(actions) do
			for slot, actionInfo in pairs(set) do
				if not db.Actionbar:IsExportableBar(page) then break end;
				local actionID = db.Actionbar:GetSlotID(page, slot);

				local pickup = ActionPickupHandlers[actionInfo[1]];
				if pickup then
					pickup(unpack(actionInfo, 2))
					if GetCursorInfo() then
						PlaceAction(actionID)
					end
					ClearCursor()
				elseif next(actionInfo) == nil then
					PickupAction(actionID)
					ClearCursor()
				end
			end
		end
	end};
	{'ConsolePort_BarSetup', function(setup)
		ConsolePort_BarSetup  = setup;
		ConsolePort_BarLayout = nil;
		return true;
	end}; ---@deprecated
}

---------------------------------------------------------------
local function GenerateExportData()
	local data = {};
	for key, aggregator in pairs(Aggregators) do
		data[key] = aggregator();
	end
	return data;
end

local function SanitizeImportData(moduleKey, moduleData, allData)
	if Aggregators[moduleKey] then return moduleKey, moduleData end;
	if type(moduleData) ~= 'table' then return end;
	-- Handle import of action bar layout data in the wrong place.
	-- Users sometimes thinks the global import is where they should import the
	-- action bar layout they found online, so we support this silly behavior.
	if moduleData.children and moduleData.visibility then
		if CountTable(allData) == 1 then
			return 'ConsolePort_BarLayout', moduleData;
		else
			return 'ConsolePort_BarPresets', {[moduleKey] = moduleData};
		end
	end
end

local function ValidateImportData(data)
	if type(data) ~= 'table' then return end;
	local result, partialDataLoss = {}, false;
	for k, v in pairs(data) do
		local resultKey, resultData = SanitizeImportData(k, v, data)
		if not resultKey then
			partialDataLoss = true;
		else
			result[resultKey] = db.table.merge(resultData, result[resultKey]);
		end
	end
	return result, partialDataLoss;
end

local function EvaluateImportData(data)
	if not data then return end

	local reloadWhenDone = false;
	for i, evaluatorMeta in ipairs(Evaluators) do
		local key, evaluator = unpack(evaluatorMeta)
		local set = data[key];
		local result = set and evaluator(set)
		if (type(result) == 'string') then
			return CPAPI.Popup('ConsolePort_Import_Failed', {
				button1 = OKAY;
				showAlert = 1;
				text = IMPORT_FAILED_TEXT..'%s';
			}, result)
		elseif result then
			reloadWhenDone = true;
		end
	end
	if reloadWhenDone then
		ReloadUI();
	end
end

local function CreateAsyncCallback(callback)
	local mutex;
	return function()
		if not mutex then
			mutex = true;
			RunNextFrame(function()
				mutex = nil;
				callback()
			end)
		end
	end
end

local ActivePopup;
local function importSections(self)
	if ActivePopup then return end;

	local dataBin = env.CreateDataContainer()
	local alias = AliasMap;

	local onLoadData = function(popup, editBox, text)
		local data, dataLoss = ValidateImportData(env.Deserialize(text))
		if data and next(data) then
			dataBin.Browser:SetData({alias = alias}, data)
			editBox:ClearFocus()
			if dataLoss then
				CPAPI.Log('The import data contains some outdated content. It will not be imported.')
			end
		else
			CPAPI.Log('The import data is invalid.')
		end
		editBox:SetText('')
	end;

	ActivePopup = dataBin:Popup('ConsolePort_Import_Data', {
		text = IMPORT_DATA_TEXT;
		hasEditBox = 1;
		maxLetters = 0;
		button1 = APPLY;
		button2 = CANCEL;
		button3 = L'Load';
		noCloseOnAlt = true;
		EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end;
		EditBoxOnTextChanged = function(self)
			local parent  = self:GetParent();
			local button3 = parent.button3 or parent:GetButton3();
			button3:SetEnabled(self:GetText():len() > 0)
		end;
		EditBoxOnEnterPressed = function(self)
			onLoadData(self:GetParent(), self, self:GetText())
		end;
		OnHide = function(popup)
			local editBox = popup.editBox or popup:GetEditBox();
			ActivePopup = nil;
			editBox:SetAttribute('hidekeyboard', nil)
		end;
		OnAlt = function(popup)
			local editBox = popup.editBox or popup:GetEditBox();
			onLoadData(popup, editBox, editBox:GetText())
		end;
		OnShow = function(popup)
			local editBox = popup.editBox or popup:GetEditBox();
			local button3 = popup.button3 or popup:GetButton3();

			button3:SetEnabled(false)
			dataBin:AdjustSize(popup)
			editBox:SetAttribute('hidekeyboard', true)
		end;
		OnAccept = function(popup)
			db:RunSafeKey(EvaluateImportData, EvaluateImportData, dataBin.Browser:Compile())
		end;
	})
end

local function exportSections(self)
	if ActivePopup then return end;

	local dataBin = env.CreateDataContainer()

	local alias = AliasMapExport;
	local data  = GenerateExportData()
	local active;
	local callback = CreateAsyncCallback(function()
		if not active then return end
		local data = dataBin.Browser:Compile()
		local editBox = ActivePopup.editBox or ActivePopup:GetEditBox()
		if next(data) then
			self.output = env.Serialize(data)
			editBox:SetText(self.output)
		else
			self.output = nil;
			editBox:SetText('')
		end
	end)

	ActivePopup = dataBin:Popup('ConsolePort_Export_Data', {
		text = EXPORT_DATA_TEXT;
		hasEditBox = 1;
		maxLetters = 0;
		button1 = DONE;
		EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end;
		EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end;
		EditBoxOnTextChanged = function(editBox)
			local output = self.output or '';
			if ( editBox:GetText() ~= output ) then
				editBox:SetText(output)
			end
			editBox:SetCursorPosition(0)
			editBox:HighlightText()
		end;
		OnHide = function(popup)
			active = false;
			local editBox = popup.editBox or popup:GetEditBox();
			ActivePopup, self.output = nil, nil;
			editBox:SetAttribute('hidekeyboard', nil)
		end;
		OnShow = function(popup, data)
			active = true;
			local browser = dataBin.Browser;
			local editBox = popup.editBox or popup:GetEditBox();
			dataBin:AdjustSize(popup)
			browser:SetData({callback = callback, alias = alias}, data)
			editBox:SetAttribute('hidekeyboard', true)
		end;
	}, data)
end
local function report(err)
	CPAPI.Log('Settings transfer: %s', tostring(err))
end

local function fullExport()
	local ok, text = pcall(function() return env.Serialize(env.FullBackup.ForExport()) end)
	if not ok then return report(text) end
	CPAPI.Popup('ConsolePort_FullExport', {
		text = 'Settings and bindings for this account and character. Auction history and bug reports stay local. Copy the backup string.';
		hasEditBox = 1; maxLetters = 0; button1 = DONE;
		OnShow = function(popup)
			local box = popup.editBox or popup:GetEditBox()
			box:SetText(text)
			box:SetFocus()
			box:HighlightText()
		end;
		OnHide = function(popup)
			(popup.editBox or popup:GetEditBox()):SetText('')
			text = nil
		end;
	})
end

local function fullImport()
	if CPAPI.JournalStage then CPAPI.JournalStage('importPrompt','requested','full restore') end
	CPAPI.Popup('ConsolePort_FullImport', {
		text = 'Paste a full ConsolePort VR backup. Same-client restore replaces your settings. Migration from Retail or Forever merges compatible preferences and saves a recovery copy before reloading.';
		hasEditBox = 1; maxLetters = 0; button1 = 'Restore and reload'; button2 = CANCEL;
		button3 = ConsolePortVRTransferState and ConsolePortVRTransferState.backup and 'Undo migration' or nil;
		OnAlt = function()
			if CPAPI.JournalStage then CPAPI.JournalStage('importPrompt','attempt','undo') end
			local ok,err=pcall(env.FullBackup.Restore,ConsolePortVRTransferState.backup)
			if CPAPI.JournalStage then CPAPI.JournalStage('importPrompt',ok and 'pending' or 'rejected','undo') end
			if not ok then report(err) end
		end;
		OnShow = function(popup)
			local box = popup.editBox or popup:GetEditBox()
			box:SetText('')
			box:SetFocus()
			if CPAPI.JournalReadback then CPAPI.JournalReadback('importFocus',box) end
		end;
		OnCancel = function()
			if CPAPI.JournalStage then CPAPI.JournalStage('importPrompt','cancelled','no apply') end
		end;
		OnAccept = function(popup)
			if CPAPI.JournalStage then CPAPI.JournalStage('importPrompt','attempt','accepted') end
			local box = popup.editBox or popup:GetEditBox()
			local ok, err = pcall(function()
				local text = box:GetText():match('^%s*(.-)%s*$')
				assert(text:sub(1, 2) == '!1', 'A full backup string is required.')
				local data = env.Deserialize(text)
				assert(type(data) == 'table' and data.format == 'ConsolePortFull', 'Invalid full backup.')
				env.FullBackup.Restore(data)
			end)
			if CPAPI.JournalStage then CPAPI.JournalStage('importPrompt',ok and 'pending' or 'rejected','restore') end
			if not ok then report(err) end
		end;
	})
end

local function choose(event, full, sections)
	env:RegisterCallback(event, function(self)
		if ActivePopup then return end
		CPAPI.Popup('ConsolePort_TransferMode', {
			text = event == 'OnExportButtonClicked' and 'Export configuration' or 'Import configuration';
			button1 = 'All settings'; button2 = CANCEL; button3 = 'Choose sections';
			OnAccept = function() full() end;
			OnAlt = function() sections(self) end;
		})
	end, env)
end
choose('OnExportButtonClicked', fullExport, exportSections)
choose('OnImportButtonClicked', fullImport, importSections)
