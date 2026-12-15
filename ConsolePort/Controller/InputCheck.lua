local canMapDualSense = CPAPI.IsRetailVersion or (CPAPI.ForeverFeatures and CPAPI.ForeverFeatures.vrCenterMap)
if not canMapDualSense then return end
local _, db = ...;

-- Sampling exists only during an explicitly requested test. Never claim input.
-- Device-local addition. WoW retains the normal device mapping and applies
-- model-specific raw input overrides. Never change the generic config.
local function configureCenter(command)
	if InCombatLockdown() then return print('ConsolePort VR: change controller mappings outside combat.') end
	local pad = C_GamePad
	if not pad or not pad.GetAllDeviceIDs or not pad.GetConfig or not pad.SetConfig then
		return print('ConsolePort VR: controller mapping API unavailable.')
	end
	local device
	for _, id in ipairs(pad.GetAllDeviceIDs()) do
		local state = pad.GetDeviceRawState(id)
		if state and state.vendorID == 0x054C and state.productID == 0x0CE6 then device = state; break end
	end
	if not device then return print('ConsolePort VR: standard DualSense (054C:0CE6) not detected.') end
	local key = {vendorID = device.vendorID, productID = device.productID}
	local marker = 'ConsolePort center raw 20'
	local current = pad.GetConfig(key)
	local exact = current and current.configID and current.configID.vendorID == key.vendorID and current.configID.productID == key.productID
	local config = exact and CopyTable(current) or {
		configID = key, name = marker, rawButtonMappings = {}, rawAxisMappings = {}, axisConfigs = {}, stickConfigs = {},
	}
	local mappings = config.rawButtonMappings
	local index = pad.ButtonBindingToIndex('PAD5')
	local name = index and index >= 0 and pad.ButtonIndexToConfigName(index)
	if not name then return print('ConsolePort VR: PAD5 unavailable on this client.') end
	for i, mapping in ipairs(mappings) do
		if mapping.rawIndex == 20 then
			if mapping.comment ~= marker or mapping.button ~= name then
				return print('ConsolePort VR: raw 20 already has a device mapping. Existing mapping preserved.')
			end
			if command == 'map' then return print('ConsolePort VR: raw 20 is already configured as PAD5.') end
			table.remove(mappings, i)
			if config.name == marker and not next(mappings) and not next(config.rawAxisMappings) and not next(config.axisConfigs) and not next(config.stickConfigs) and not config.labelStyle and not config.comment then
				pad.DeleteConfig(key)
			else
				pad.SetConfig(config)
			end
			pad.ApplyConfigs()
			return print('ConsolePort VR: removed the raw 20 override.')
		end
	end
	if command == 'unmap' then return print('ConsolePort VR: no ConsolePort VR raw 20 override found.') end
	for _, id in ipairs(pad.GetAllConfigIDs()) do
		if (not id.vendorID or id.vendorID == 0 or id.vendorID == key.vendorID) and
			(not id.productID or id.productID == 0 or id.productID == key.productID) then
			local inherited = pad.GetConfig(id)
			for _, row in ipairs(inherited and inherited.rawButtonMappings or {}) do
				if row.rawIndex == 20 or row.button == name then
					return print('ConsolePort VR: raw 20 or PAD5 already has a mapping. Existing mapping preserved.')
				end
			end
		end
	end
	if not device.rawButtons or device.rawButtons[21] == nil then return print('ConsolePort VR: raw index 20 unavailable on this connection.') end
	table.insert(mappings, {rawIndex = 20, button = name, comment = marker})
	pad.SetConfig(config)
	pad.ApplyConfigs()
	print('ConsolePort VR: submitted raw 20 to PAD5. Run /cpcenter and press the center button to verify.')
end

SLASH_CPINPUTCHECK1 = '/cpcenter'
SlashCmdList.CPINPUTCHECK = function(command)
	if command == 'map' or command == 'unmap' then return configureCenter(command) end
	print('ConsolePort VR: /cpcenter map or /cpcenter unmap')
end

-- Standard DualSense only. The hardware mute button is raw 15 and the
-- hardware touchpad click is raw 20. Keep PAD5 assigned to the touchpad.
if canMapDualSense then
	local pad = C_GamePad
	local id = {vendorID=0x054C, productID=0x0CE6}
	local marker = 'ConsolePort DualSense mic raw 15'
	local prefixes = {'','SHIFT-','CTRL-','ALT-','CTRL-SHIFT-','ALT-SHIFT-','ALT-CTRL-','ALT-CTRL-SHIFT-'}
	local function configName(key)
		local index = pad.ButtonBindingToIndex(key)
		return index and index >= 0 and pad.ButtonIndexToConfigName(index)
	end
	local function exact()
		local c = pad.GetConfig(id)
		if c and c.configID and c.configID.vendorID == id.vendorID and c.configID.productID == id.productID then return c end
	end
	local function available(key, name, mappings)
		if not name then return end
		for _, row in ipairs(mappings) do if row.button == name then return end end
		for _, prefix in ipairs(prefixes) do
			local action = GetBindingAction(prefix..key)
			if action and action ~= '' and action~='NONE' then return end
			if CPAPI.GamepadBindingContext then
				action=GetBindingAction(prefix..key,false,CPAPI.GamepadBindingContext)
				if action and action~='' and action~='NONE' then return end
			end
		end
		return true
	end
	function CPAPI.GetDualSenseMicBinding(preview)
		local c = exact()
		for _, row in ipairs(c and c.rawButtonMappings or {}) do
			if row.rawIndex == 15 then
				for i=1,4 do
					local key = 'PADPADDLE'..i
					if configName(key) == row.button then return key end
				end
			end
		end
		if preview then
			local connected
			for _, deviceID in ipairs(pad.GetAllDeviceIDs()) do
				local state = pad.GetDeviceRawState(deviceID)
				if state and state.vendorID == id.vendorID and state.productID == id.productID
					and state.rawButtons and state.rawButtons[21] ~= nil then
					connected = true
					break
				end
			end
			if not connected then return nil, 'Connect the standard DualSense before mapping the mic.' end
			local centerName=configName('PAD5')
			for _,row in ipairs(c and c.rawButtonMappings or {}) do
				if row.rawIndex == 15 then return end
				if row.rawIndex==20 and row.button~=centerName or row.rawIndex~=20 and row.button==centerName then return end
			end
			if configName('PAD5') then
				for i=1,4 do
					local key = 'PADPADDLE'..i
					if available(key,configName(key),c and c.rawButtonMappings or {}) then return key end
				end
			end
		end
	end
	SLASH_CPDUALSENSEMIC1 = '/cpmic'
	SlashCmdList.CPDUALSENSEMIC = function(command)
		local existing = CPAPI.GetDualSenseMicBinding()
		if command ~= 'map' and command ~= 'unmap' then
			return print(existing and ('Microphone mute: '..existing) or 'Use /cpmic map to enable the separate mic binding, or /cpmic unmap to restore the previous mapping.')
		end
		if InCombatLockdown() then return print('Change controller mappings outside combat.') end
		local original = exact()
		local c = original and CopyTable(original) or {configID=CopyTable(id),name='ConsolePort DualSense',rawAxisMappings={},axisConfigs={},stickConfigs={}}
		c.rawButtonMappings=c.rawButtonMappings or {}
		if command == 'unmap' then
			for i,row in ipairs(c.rawButtonMappings or {}) do
				if row.rawIndex == 15 and row.comment == marker then
					table.remove(c.rawButtonMappings,i);pad.SetConfig(c);pad.ApplyConfigs()
					return print('Microphone binding removed. Reopen the binding screen.')
				end
			end
			return print('No ConsolePort microphone mapping is installed.')
		end
		if existing then return print('Microphone mute is already mapped to '..existing) end
		local key, reason = CPAPI.GetDualSenseMicBinding(true)
		if not key then return print(reason or 'No unused mic mapping is available. Existing assignments were preserved.') end
		local centerName=configName('PAD5')
		if not centerName then return end
		local hasCenter
		for _,row in ipairs(c.rawButtonMappings) do
			if row.rawIndex==20 and row.button~=centerName then return print('Existing touchpad assignment preserved.') end
			if row.rawIndex==20 then hasCenter=true end
			if row.rawIndex~=20 and row.button==centerName then return print('Existing center assignment preserved.') end
		end
		if not hasCenter then table.insert(c.rawButtonMappings,{rawIndex=20,button=centerName,comment='ConsolePort center raw 20'}) end
		table.insert(c.rawButtonMappings,{rawIndex=15,button=configName(key),comment=marker})
		pad.SetConfig(c);pad.ApplyConfigs()
		if CPAPI.GetDualSenseMicBinding() ~= key then
			return print('WoW did not confirm the microphone mapping.')
		end
		print('Microphone mute mapped to '..key..'. Use its microphone icon in Settings > Guide.')

	end
	function CPAPI.EnableDualSenseMicBinding(key)
		if CPAPI.GetDualSenseMicBinding() == key then
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('micMapping','observed',key,key,'already assigned') end
			return true
		end
		if CPAPI.GetDualSenseMicBinding(true) ~= key then
			if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('micMapping','unverified',key,nil,'unavailable') end
			return false
		end
		if CPAPI.JournalStage then CPAPI.JournalStage('micMapping','requested',key) end
		SlashCmdList.CPDUALSENSEMIC('map')
		local actual=CPAPI.GetDualSenseMicBinding()
		if CPAPI.JournalCheckpoint then CPAPI.JournalCheckpoint('micMapping',actual==key and 'observed' or 'unverified',key,actual,'configuration readback') end
		return actual == key
	end
end
