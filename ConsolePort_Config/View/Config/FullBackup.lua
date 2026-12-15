local _, env = ...
local db = env.db
local backup = {}
env.FullBackup = backup
local groups = {
	ConsolePort = 'ConsolePortSettings ConsolePortDevices ConsolePortShared ConsolePortBindingIcons ConsolePortCharacterSettings ConsolePortUtility ConsolePortUtilityDeprecated ConsolePortVRQuestHides ConsolePortVRQuestIcons',
	ConsolePort_Bar = 'ConsolePort_BarPresets ConsolePort_BarSharedLayout ConsolePort_BarSharedDB ConsolePort_BarShareAll ConsolePort_BarLayout ConsolePort_BarDB ConsolePort_BarScope',
	ConsolePort_Cursor = 'ConsolePortUIStack',
	ConsolePort_Keyboard = 'ConsolePort_KeyboardLayout ConsolePort_KeyboardMarkers',
	ConsolePort_Rings = 'ConsolePortRingsShared ConsolePortRings ConsolePortManagedRings',
	ConsolePort_Target = 'ConsolePortAssist',
	ConsolePort_World = 'ConsolePortCleanupKeep ConsolePortInventoryRules',
}
local mods = {'', 'ALT-', 'CTRL-', 'SHIFT-', 'ALT-CTRL-', 'ALT-SHIFT-', 'CTRL-SHIFT-', 'ALT-CTRL-SHIFT-'}
local function copy(value, visiting)
	local kind = type(value)
	if kind == 'number' or kind == 'string' or kind == 'boolean' then return value end
	if kind ~= 'table' then return end
	assert(not visiting[value], 'Circular settings table')
	visiting[value] = true
	local result = {}
	for key, child in next, value do
		if type(key) == 'number' or type(key) == 'string' or type(key) == 'boolean' then
			result[key] = copy(child, visiting)
		end
	end
	visiting[value] = nil
	return result
end
local function writeModule(entry, enabled, character)
	if db.Modules:IsEnabled(entry) == enabled then return end
	assert(character, 'Character is unavailable for a module change')
	if enabled then C_AddOns.EnableAddOn(entry.addon, character) else C_AddOns.DisableAddOn(entry.addon, character) end
	assert(db.Modules:IsEnabled(entry) == enabled, 'Module state was not retained: '..entry.addon)
end
local function prepare()
	assert(not InCombatLockdown(), 'Leave combat before transferring all settings.')
	local states = {}
	for _, entry in db.Modules:Enumerate() do
		assert(db.Modules:IsInstalled(entry), 'Full backup requires the bundled module '..entry.addon)
		local name = entry.addon
		states[name] = db.Modules:IsEnabled(entry)
		if groups[name] and not C_AddOns.IsAddOnLoaded(name) then
			local character = db.Modules:GetCharacter()
			local temporary = not states[name]
			local ok, loaded, reason = pcall(function()
				if temporary then writeModule(entry, true, character) end
				return C_AddOns.LoadAddOn(name)
			end)
			if temporary then
				local restored, err = pcall(writeModule, entry, false, character)
				if not restored then
					error('Cannot restore disabled module '..name..': '..tostring(err)
						..(ok and loaded and '' or ('; load failed: '..tostring(reason or loaded))))
				end
			end
			assert(ok and loaded, 'Could not read '..name..': '..tostring(reason or loaded))
		end
	end
	return states
end
local function contexts()
	local gamepad = Enum.BindingContext and Enum.BindingContext.GamepadModeInGameCore
	return gamepad and {0, gamepad} or {0}
end
function backup.Capture()
	local result = {format = 'ConsolePortFull', version = 1, projectID = WOW_PROJECT_ID, defaultsRevision = 30, modules = prepare(),
		settings = {}, cvars = {}, bindings = {}, devices = {}}
	for _, names in pairs(groups) do
		for key in names:gmatch('%S+') do result.settings[key] = {value = copy(_G[key], {})} end
	end
	for _, rows in pairs(db.Console) do
		for _, row in ipairs(rows) do
			result.cvars[row.cvar] = GetCVar(row.cvar)
		end
	end
	for _, context in ipairs(contexts()) do
		local keys = {}
		for btn in pairs(db.Gamepad.Index.Button.Binding) do
			for _, mod in ipairs(mods) do
				local key = mod..btn
				keys[key] = GetBindingAction(key, false, context ~= 0 and context or nil) or ''
			end
		end
		result.bindings[context] = keys
	end
	for _, id in ipairs(C_GamePad.GetAllConfigIDs()) do
		local config = assert(C_GamePad.GetConfig(id), 'Cannot read controller mapping')
		result.devices[#result.devices + 1] = copy(config, {})
	end
	return result
end
-- Store each physical button once. Chord order is fixed by format version 2.
-- Empty slots in the wire format still clear destination bindings on restore.
function backup.ForExport()
	local data = backup.Capture()
	local buttons = {}
	for button in pairs(db.Gamepad.Index.Button.Binding) do buttons[#buttons+1] = button end
	table.sort(buttons)
	for ctx, bindings in pairs(data.bindings) do
		local sparse = {}
		for i, button in ipairs(buttons) do
			for m, modifier in ipairs(mods) do
				local action = bindings[modifier..button]
				if action ~= '' then sparse[(i-1)*#mods+m] = action end
			end
		end
		data.bindings[ctx] = sparse
	end
	data.buttons, data.version = buttons, 2
	data.gamepadContext = CPAPI.GamepadBindingContext
	if db.ConfigTransfer then data.portableDefaults=db.ConfigTransfer.Defaults() end
	return data
end

local function unpackBackup(data)
	if data.version == 2 then
		local buttons = data.buttons
		assert(type(buttons) == 'table' and type(data.bindings) == 'table', 'Missing binding schema')
		local seen = {}
		for i, button in pairs(buttons) do
			assert(type(i)=='number' and i>=1 and i<=#buttons and i==math.floor(i)
				and type(button)=='string' and not seen[button] and (db.Gamepad.Index.Button.Binding[button] or data.projectID ~= WOW_PROJECT_ID and button:match('^PAD[A-Z0-9]+$')), 'Invalid backup button')
			seen[button] = true
		end
		for ctx, sparse in pairs(data.bindings) do
			local expanded = {}
			for i, button in ipairs(buttons) do
				for m, modifier in ipairs(mods) do
					expanded[modifier..button] = sparse[(i-1)*#mods+m] or ''
				end
			end
			for i, action in pairs(sparse) do
				assert(type(i)=='number' and i>=1 and i<=#buttons*#mods and i==math.floor(i)
					and type(action)=='string', 'Invalid binding entry')
			end
			data.bindings[ctx] = expanded
		end
		data.version, data.buttons = 1, nil
	end
	-- Older exports contained this account-local cache. Never replace it.
	if data.version == 1 and type(data.settings) == 'table' then
		data.settings.ConsolePortMarketCache = nil
		data.settings.ConsolePortVRCommunication = nil
		data.settings.ConsolePort_KeyboardDictionary = nil
	end
end

local function sameKeys(a, b)
	assert(type(a) == 'table', 'Missing settings section')
	for k in pairs(a) do assert(b[k] ~= nil, 'Unsupported key: '..tostring(k)) end
	for k in pairs(b) do assert(a[k] ~= nil, 'Missing key: '..tostring(k)) end
end
local function deviceKey(id)
	local vendor, product = id.vendorID, id.productID
	assert(vendor == nil or type(vendor) == 'number', 'Invalid controller vendor ID')
	assert(product == nil or type(product) == 'number', 'Invalid controller product ID')
	return tostring(vendor)..':'..tostring(product)
end
local function deviceIndex(devices)
	local index = {}
	for _, device in ipairs(devices) do
		local key = deviceKey(device.configID)
		assert(not index[key], 'Duplicate controller profile '..key)
		index[key] = device
	end
	return index
end
local function sameValue(a, b)
	if a == b then return true end
	if type(a) ~= 'table' or type(b) ~= 'table' then return false end
	for key, value in pairs(a) do
		if not sameValue(value, b[key]) then return false end
	end
	for key in pairs(b) do
		if a[key] == nil then return false end
	end
	return true
end
local function readProfiles()
	local profiles, identifiers = {}, {}
	for _, id in ipairs(C_GamePad.GetAllConfigIDs()) do
		local device = assert(C_GamePad.GetConfig(id), 'Cannot read controller mapping')
		local key = deviceKey(device.configID)
		profiles[key], identifiers[key] = device, id
	end
	return profiles, identifiers
end
local function restoreProfiles(devices, transaction)
	local desired = deviceIndex(devices)
	local current, ids = readProfiles()
	local wrote = false
	for key, device in pairs(desired) do
		if not sameValue(current[key], device) then
			transaction.touched, wrote = true, true
			C_GamePad.SetConfig(device)
		end
	end
	if wrote then
		current, ids = readProfiles()
		for key, device in pairs(desired) do
			assert(sameValue(current[key], device), 'Controller profile write was not retained: '..key)
		end
	end
	for key, id in pairs(ids) do
		if not desired[key] then
			transaction.touched = true
			C_GamePad.DeleteConfig(id)
		end
	end
	if transaction.touched then
		assert(sameValue(readProfiles(), desired), 'Controller profile set differs after update')
		C_GamePad.ApplyConfigs()
	end
end
local function validate(data, before)
	assert(data.format == 'ConsolePortFull' and data.version == 1, 'Unsupported backup version')
	for _, part in ipairs({'modules','settings','bindings','cvars'}) do sameKeys(data[part], before[part]) end
	for _, value in pairs(data.modules) do assert(type(value) == 'boolean', 'Invalid module state') end
	for k, row in pairs(data.settings) do
		assert(type(row) == 'table' and (not next(row) or (next(row) == 'value' and not next(row, 'value'))), 'Invalid section '..k)
		if k == 'ConsolePort_BarShareAll' or k == 'ConsolePortUtilityDeprecated' then
			assert(row.value == nil or type(row.value) == 'boolean', 'Invalid flag '..k)
		elseif row.value ~= nil then
			assert(type(row.value) == 'table', 'Invalid saved settings for '..k)
		end
	end
	for _, v in pairs(data.cvars) do assert(type(v) == 'string', 'Invalid console setting') end
	for ctx, keys in pairs(data.bindings) do
		sameKeys(keys, before.bindings[ctx])
		for _, action in pairs(keys) do assert(type(action) == 'string', 'Invalid controller binding') end
	end
	assert(type(data.devices) == 'table', 'Missing device mappings')
	local count = 0
	for index, device in pairs(data.devices) do
		count = count + 1
		assert(type(index) == 'number' and index >= 1 and index == math.floor(index)
			and index <= #data.devices and type(device) == 'table' and type(device.configID) == 'table', 'Invalid device mapping')
	end
	assert(count == #data.devices, 'Invalid mapping list')
	deviceIndex(data.devices)
end
local function writeCVar(key, value)
	if GetCVar(key) == value then return end
	assert(SetCVar(key, value) ~= false, 'Failed to set '..key)
	local actual = GetCVar(key)
	assert(actual == value or (tonumber(value) and tonumber(actual) == tonumber(value)),
		'Console setting was not retained: '..key)
end
local function writeBinding(key, action, context)
	if (GetBindingAction(key, false, context) or '') == action then return true end
	local called,accepted=pcall(SetBinding,key, action ~= '' and action or nil, context)
	local actual=GetBindingAction(key, false, context) or ''
	if called and actual==action then return true end
	return false, ('%s (%s, context %s, client %s, observed %s)'):format(key,action,tostring(context),tostring(accepted),actual)
end
local function saveBindings()
	assert(CPAPI.SaveBindings(), 'Cannot save the active binding set')
end
local function apply(data, before, undo, skipped)
	-- Register compensation before each write: the client may change state and then fail.
	for key, value in pairs(data.cvars) do
		if before.cvars[key] ~= value then
			undo[#undo + 1] = {writeCVar, key, before.cvars[key]}
			writeCVar(key, value)
		end
	end
	local changedBindings = false
	for ctx, keys in pairs(data.bindings) do
		local context = ctx ~= 0 and ctx or nil
		for key, action in pairs(keys) do
			local old = before.bindings[ctx][key]
			if old ~= action then
				if not changedBindings then
					-- Reverse order restores all chords before saving them.
					undo[#undo + 1] = {saveBindings}
					changedBindings = true
				end
				undo[#undo + 1] = {function() assert(writeBinding(key,old,context)) end}
				local accepted,reason=writeBinding(key,action,context)
				if not accepted then
					if not skipped then error('Failed to bind '..reason) end
					assert(writeBinding(key,old,context))
					skipped[#skipped+1]=reason
				end
			end
		end
	end
	if skipped and CPAPI.GamepadBindingContext then
		local core=CPAPI.GamepadBindingContext
		for key,action in pairs(data.baseImports or {}) do
			if action~='' and action~='NONE'
				and GetBindingAction(key,false)==action and data.bindings[core][key]==before.bindings[core][key] then
				local shadow=GetBindingAction(key,false,core)
				if shadow and shadow~='' and shadow~=action then
					if not changedBindings then undo[#undo+1]={saveBindings};changedBindings=true end
					undo[#undo+1]={function() assert(writeBinding(key,shadow,core)) end}
					local ok,reason=writeBinding(key,'',core)
					if not ok then
						assert(writeBinding(key,shadow,core))
						skipped[#skipped+1]=reason
					end
				end
			end
		end
	end
	if changedBindings then saveBindings() end
	local transaction = {}
	undo[#undo + 1] = {function()
		if transaction.touched then restoreProfiles(before.devices, transaction) end
	end}
	restoreProfiles(data.devices, transaction)
	local character = db.Modules:GetCharacter()
	for _, entry in db.Modules:Enumerate() do
		local enabled = data.modules[entry.addon]
		local old = before.modules[entry.addon]
		if old ~= enabled then
			undo[#undo + 1] = {writeModule, entry, old, character}
			writeModule(entry, enabled, character)
		end
	end
end
function backup.Restore(source)
	assert(type(source) == 'table', 'Invalid configuration backup')
	local foreign = source.projectID ~= nil and source.projectID ~= WOW_PROJECT_ID
	assert(source.format=='ConsolePortFull' and (source.version==1 or source.version==2),'Unsupported backup format')
	assert(not foreign or (source.projectID==1 or source.projectID==18) and (WOW_PROJECT_ID==1 or WOW_PROJECT_ID==18),'Unsupported backup client')
	-- Expansion of compact bindings and removal of legacy cache entries are local.
	local data = {}
	for k, value in pairs(source) do data[k] = value end
	for _, section in ipairs({'settings','bindings'}) do
		if type(source[section]) == 'table' then
			data[section] = {}
			for k, value in pairs(source[section]) do data[section][k] = value end
		end
	end
	unpackBackup(data)
	if not foreign and not data.defaultsRevision and CPAPI.PreservePreviousDefaults then
		local row=data.settings and data.settings.ConsolePortSettings
		if row and type(row.value)=='table' then
			local settings=copy(row.value,{})
			CPAPI.PreservePreviousDefaults(settings)
			data.settings.ConsolePortSettings={value=settings}
		end
	end
	local before = backup.Capture()
	-- Imports made before the integration have no per-character Questie sections.
	if type(data.settings)=='table' then
		for _,name in ipairs({'ConsolePortVRQuestHides','ConsolePortVRQuestIcons'}) do
			if data.settings[name]==nil then data.settings[name]=before.settings[name] end
		end
	end
	local summary
	if foreign then
		for _, part in ipairs({'bindings','modules','settings','cvars','devices'}) do
			assert(type(data[part])=='table','Missing migration section '..part)
		end
		for _,row in pairs(data.settings) do assert(type(row)=='table','Invalid saved setting') end
		local destination=copy(before,{})
		summary=db.ConfigTransfer.Migrate(data,destination)
		assert(summary,'Migration failed')
		data=destination
	end
	if CPAPI.JournalStage then CPAPI.JournalStage('restoreDomains','requested',foreign and 'migration' or 'same client') end
	validate(data, before)
	if CPAPI.JournalStage then CPAPI.JournalStage('restoreDomains','attempt','validated') end
	if foreign then
		ConsolePortVRTransferState=ConsolePortVRTransferState or {}
		ConsolePortVRTransferState.backup=before
	end
	local undo = {}
	local skipped=foreign and {}
	local ok, err = pcall(apply, data, before, undo, skipped)
	if not ok then
		local failures = {}
		for i = #undo, 1, -1 do
			local operation = undo[i]
			local restored, reason = pcall(operation[1], unpack(operation, 2))
			if not restored then failures[#failures + 1] = tostring(reason) end
		end
		if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('restoreDomains','rejected',0,#failures,'undo errors') end
		if CPAPI.JournalFinding then CPAPI.JournalFinding("configuration",#failures>0 and "RESTORE_ROLLBACK_INCOMPLETE" or "RESTORE_ABORTED","Settings restored",tostring(err),"confirmed failure","FullBackup.Restore","error") end
		error(tostring(err)..(#failures > 0 and ('; rollback failed: '..table.concat(failures, '; ')) or ''))
	end
	-- Existing logout handlers keep references to the old live tables.
	if db.ConfigTransfer then db.ConfigTransfer.restoring=true end
	if skipped and #skipped>0 then
		summary=summary..(' Native binding writes skipped: %d.'):format(#skipped)
		if CPAPI.JournalFinding then CPAPI.JournalFinding('configuration','MIGRATION_PARTIAL','Destination bindings retained',skipped[1],'confirmed failure','FullBackup.Restore','warning') end
	end
	if summary then ConsolePortVRTransferState.summary=summary end
	local checks={}
	for ctx,keys in pairs(before.bindings) do
		for key,previous in pairs(keys) do
			local observed=GetBindingAction(key,false,ctx~=0 and ctx or nil) or ''
			if observed~=previous then checks[#checks+1]={key,ctx,observed} end
		end
	end
	ConsolePortVRTransferState=ConsolePortVRTransferState or {}
	ConsolePortVRTransferState.restoreCheck={bindings=checks,partial=skipped and #skipped>0 or false}
	for name, record in pairs(data.settings) do _G[name] = record.value end
	if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('restoreDomains','pending',#checks,skipped and #skipped or 0,'changed bindings / skipped') end
	if CPAPI.JournalState then CPAPI.JournalState('configuration','restoreNativeStage',skipped and #skipped>0 and 'partial; destination bindings preserved' or 'applied before reload') end
	ReloadUI()
end