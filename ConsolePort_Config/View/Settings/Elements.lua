local DP, env, db, L = 1, CPAPI.GetEnv(...); L = env.L;
----------------------------------------------------------------
-- Helpers
----------------------------------------------------------------
local function Shared(datapoint)
	-- Needs to be used for any datapoint where it's possible
	-- for more than one widget at a time to be mounted to it.
	datapoint.node = datapoint.node or {};
	function datapoint:Register(node)
		self.node[node] = true;
	end
	function datapoint:Unregister(node)
		self.node[node] = nil;
	end
	function datapoint:Enumerate()
		return pairs(self.node);
	end
	return datapoint;
end

----------------------------------------------------------------
-- Device selection
----------------------------------------------------------------
-- Renders real devices in a list for individual mapping.
local function DeviceOptions(defaultName)
    local ids, names = {0}, {defaultName}
    local combined = C_GamePad.GetCombinedDeviceID and C_GamePad.GetCombinedDeviceID()
    for _, id in ipairs(C_GamePad.GetAllDeviceIDs() or {}) do
        if id ~= 0 and id ~= combined then
            local device = C_GamePad.GetDeviceRawState(id)
            if device then
                ids[#ids+1] = id
                names[#names+1] = device.name
            end
        end
    end
    return ids, names
end

local function ConvertToHex(number)
	local hex = string.format('%x', number)
	return ((#hex % 2 == 1) and '0'..hex or hex):upper();
end

local InitializeSetting = env.Elements.InitializeSetting;

---------------------------------------------------------------
local DeviceSelect = CreateFromMixins(env.Elements.Setting);
local DeviceSelectVariable = 'GamePadSingleActiveID';
local DeviceSelectDatapoint;
---------------------------------------------------------------
env.Elements.DeviceSelect = DeviceSelect;

local function GetSelectDatapoint()
	if not DeviceSelectDatapoint then
		DeviceSelectDatapoint = {
			name = L'Device Selection';
			desc = L'Select the device you want to use.';
			note = L'All combines all connected devices into one.';
			list = SYSTEM;
			[DP] = db.Data.Select(1, 1);
		};
	end
    local ids, names = DeviceOptions(ALL)
    local selected = GetCVarNumberOrDefault(DeviceSelectVariable)
    local index
    for i, id in ipairs(ids) do if id == selected then index = i; break end end
    if not index then
        index = #ids+1
        ids[index],names[index] = selected,L'Unknown device selected.'
    end
    DeviceSelectDatapoint.deviceIDs = ids
    DeviceSelectDatapoint[DP]:SetRawOptions(names):Set(index)
	return DeviceSelectDatapoint;
end

function DeviceSelect:Init(elementData)
	local data = elementData:GetData()
    self.deviceIDs = data.field.deviceIDs
	xpcall(self.Mount, geterrorhandler(), self, {
		name      = data.field.name;
		varID     = data.varID;
		field     = data.field;
		owner     = ConsolePortConfig;
		registry  = db;
		newObj    = true;
		callbackFn = function(value)
			if self:IsUserInput() and data.varID == DeviceSelectVariable then
                local id = self.deviceIDs[value]
                if id and (id == 0 or C_GamePad.GetDeviceRawState(id)) then
                    if CPAPI.ForgetMainGamepad then CPAPI.ForgetMainGamepad() end
                    SetCVar(DeviceSelectVariable, id)
                end
            end
            self:OnValueChanged(value)
            self:Update()
		end;
	})
	self:Update()
end

function DeviceSelect:OnAcquire(new)
	if new then
		InitializeSetting(self, env.Setting, DeviceSelect)
	end
end

function DeviceSelect:GetCurrentDevice()
    local id = self:GetCurrentDeviceID()
    if id == 0 then return {name=DEFAULT, productID=0, vendorID=0} end
    if id then return C_GamePad.GetDeviceRawState(id) end
end

function DeviceSelect:GetCurrentDeviceID()
	return self.deviceIDs[self:Get()]
end

function DeviceSelect:GetHexSlug(vendorID, productID)
	if ( vendorID == 0x0 and productID == 0x0 ) then
		return '';
	end
	return ('<|cFF00FF00%s|r:|cFF00FF00%s|r>'):format(
		ConvertToHex(vendorID),
		ConvertToHex(productID)
	);
end

function DeviceSelect:Get()
	return self.controller:Get()
end

function DeviceSelect:Data()
	return {
		varID = DeviceSelectVariable;
		field = GetSelectDatapoint();
		type  = 'DeviceSelect';
	};
end

function DeviceSelect:Update()
	local device = self:GetCurrentDevice()
	if device then
		self:SetText(('%s: %s %s'):format(L'Active Device', device.name, self:GetHexSlug(device.vendorID, device.productID)))
		self.tooltipText = ('Name: %s\nVendor ID: |cFF00FFFF%s|r / |cFF00FF00%s|r\nProduct ID: |cFF00FFFF%s|r / |cFF00FF00%s|r'):format(
			device.name,
			device.vendorID,  ConvertToHex(device.vendorID),
			device.productID, ConvertToHex(device.productID)
		);
		self.disableTooltipHints = true;
	else
		self:SetText(L'Unknown device selected.')
	end
end

---------------------------------------------------------------
local DeviceEdit = CreateFromMixins(DeviceSelect);
local DeviceEditDatapoint;
---------------------------------------------------------------
env.Elements.DeviceEdit = DeviceEdit;

local function GetEditDatapoint()
	if not DeviceEditDatapoint then
		DeviceEditDatapoint = {
			name = L'Device Information';
			desc = L'Select the device you want to configure.';
			note = L'Click here to reset your device profile.';
			[DP] = db.Data.Select(1, 1);
		};
	end
	local ids, names = DeviceOptions(DEFAULT)
    DeviceEditDatapoint.deviceIDs = ids
    DeviceEditDatapoint[DP]:SetRawOptions(names)
	return DeviceEditDatapoint;
end

function DeviceEdit:Init(elementData)
	DeviceSelect.Init(self, elementData)
	self:SetScript('OnClick', self.OnResetClick)
end

function DeviceEdit:OnAcquire(new)
	if new then
		InitializeSetting(self, env.Setting, DeviceEdit)
	end
end

function DeviceEdit:Data()
	return {
		varID = 'DeviceEditID';
		field = GetEditDatapoint();
		type  = 'DeviceEdit';
	};
end

function DeviceEdit:Update()
	local device = self:GetCurrentDevice()
	if device then
		self:SetText(('%s: %s %s'):format(EDIT, device.name, self:GetHexSlug(device.vendorID, device.productID)))
		self.tooltipText = ('Name: %s\nVendor ID: |cFF00FFFF%s|r / |cFF00FF00%s|r\nProduct ID: |cFF00FFFF%s|r / |cFF00FF00%s|r'):format(
			device.name,
			device.vendorID,  ConvertToHex(device.vendorID),
			device.productID, ConvertToHex(device.productID)
		);
		self.disableTooltipHints = true;
	else
		self:SetText(L'Select a device from the list to continue.')
	end
	db:TriggerEvent('OnMapperDeviceChanged', device, self:GetCurrentDeviceID())
end

function DeviceEdit:OnResetClick()
	local device = self:GetCurrentDevice()
	if device then
		local disclaimer = '\n\n'..L'This will not affect your bindings, interface settings or system-wide settings.';
		if IsModifierKeyDown() then
			CPAPI.Popup('ConsolePort_Reset_Devices', {
				text = L'Are you sure you want to reset all device profiles?'
					.. disclaimer;
				button1 = RESET;
				button2 = CANCEL;
				whileDead = 1;
				showAlert = 1;
				OnAccept = function()
					for _, config in ipairs(C_GamePad.GetAllConfigIDs()) do
						C_GamePad.DeleteConfig(config)
					end
					C_GamePad.ApplyConfigs()
					db:TriggerEvent('OnMapperDeviceChanged', self:GetCurrentDevice(), self:GetCurrentDeviceID())
	 			end;
			})
		else
			CPAPI.Popup('ConsolePort_Reset_Device', {
				text = YELLOW_FONT_COLOR:WrapTextInColorCode(self:GetText())
					..'\n'
					.. L'Are you sure you want to reset your device profile?'
					.. disclaimer;
				button1 = RESET;
				button2 = CANCEL;
				whileDead = 1;
				showAlert = 1;
				OnAccept = function()
					for i, identifier in ipairs(C_GamePad.GetAllConfigIDs()) do
						local config = C_GamePad.GetConfig(identifier)
						if ( config.name == device.name ) then
							C_GamePad.DeleteConfig(identifier)
							C_GamePad.ApplyConfigs()
							db:TriggerEvent('OnMapperDeviceChanged', self:GetCurrentDevice(), self:GetCurrentDeviceID())
							break
						end
					end
	 			end;
			})
		end
	end
end

---------------------------------------------------------------
local DeviceProfile = CreateFromMixins(env.Elements.Setting);
local DeviceProfileDatapoints;
---------------------------------------------------------------
env.Elements.DeviceProfile = DeviceProfile;

local function GetDeviceProfileDatapoint(device)
	if not DeviceProfileDatapoints then
		DeviceProfileDatapoints = {};
	end
	if not DeviceProfileDatapoints[device] then
		DeviceProfileDatapoints[device] = {
			name = device.Name;
			desc = GRAPHICS_LABEL;
			list = GRAPHICS_LABEL;
			[DP] = db.Data.Bool(false);
		};
	end
	DeviceProfileDatapoints[device][DP]:Set(not not device.Active)
	return DeviceProfileDatapoints[device];
end

function DeviceProfile:Data(datapoint)
	local device = datapoint.device;
	return {
		varID  = datapoint.varID;
		type   = 'DeviceProfile';
		field  = GetDeviceProfileDatapoint(device);
		device = device;
	};
end

function DeviceProfile:Get()
	if not self.GetElementData then
		return false; -- not mounted.
	end
	return not not self:GetElementData():GetData().device.Active;
end

function DeviceProfile:Init(elementData)
	local data = elementData:GetData()
	xpcall(self.Mount, geterrorhandler(), self, {
		name      = data.field.name;
		varID     = data.varID;
		field     = data.field;
		owner     = ConsolePortConfig;
		registry  = db;
		newObj    = true;
		callbackFn = function()
			self:OnActiveChanged()
			self:Update()
		end;
	})
	self.disableTooltipHints = true;
	self:SetScript('OnClick', self.OnActivate)
	self:Update()
end

function DeviceProfile:OnAcquire(new)
	if new then
		InitializeSetting(self, env.Setting, DeviceProfile)
	end
	db:RegisterCallback('Gamepad/Active', self.OnActiveChanged, self)
end

function DeviceProfile:GetDevice()
	if not self.GetElementData then return end;
	return self:GetElementData():GetData().device;
end

function DeviceProfile:OnRelease()
	db:UnregisterCallback('Gamepad/Active', self)
end

function DeviceProfile:OnActiveChanged()
	local device = self:GetDevice()
	if device then
		self:OnValueChanged(device.Active)
	end
end

function DeviceProfile:Update()
	local device = self:GetDevice()
	if not device then
		self.tooltipText = UNKNOWN;
		return;
	end
	self.tooltipText = GRAPHICS_LABEL;

	local splashTx = env:GetSplashTexture(device)
	local splash = splashTx and ('|T%s:200:200:0|t'):format(splashTx);

	if splash then
		self.tooltipText = self.tooltipText..'\n'..splash;
	end
end

function DeviceProfile:OnActivate()
	local device = self:GetDevice()
	if not device then return end;
	if not IsModifierKeyDown() then
		return device:Activate()
	end
	CPAPI.Popup('ConsolePort_Apply_Preset', {
		text = L('Do you want to load settings for %s?', device.Name);
		button1 = YES;
		button2 = NO;
		timeout = 0;
		whileDead = 1;
		showAlert = 1;
		fullScreenCover = 1;
		OnAccept = function()
			device:ApplyPresetVars()
		end;
		OnCancel = function()
			device:Activate()
		end;
		OnHide = function()
			CPAPI.Popup('ConsolePort_Reset_Keybindings', {
				text = ('%s\n\n%s'):format(CONFIRM_RESET_KEYBINDINGS, L'This only affects gamepad bindings.');
				button1 = YES;
				button2 = NO;
				timeout = 0;
				whileDead = 1;
				showAlert = 1;
				fullScreenCover = 1;
				OnAccept = function()
					local ok,reason=db.Gamepad:ApplyUniversalGuideDefaults(false)
					if not ok then CPAPI.Log('Universal Guide defaults: %s',tostring(reason)) end
				end;
				OnHide = function()
					if device:ConfigHasBluetoothHandling() then
						CPAPI.Popup('ConsolePort_Apply_Config', {
							text = L('Your %s device has separate handling for Bluetooth and wired connection.\nWhich one are you using?', device.Name);
							button1 = L'Wired';
							button2 = CANCEL;
							button3 = L'Bluetooth';
							timeout = 0;
							whileDead = 1;
							showAlert = 1;
							fullScreenCover = 1;
							OnAccept = function()
								device:ApplyConfig(false)
							end;
							OnAlt = function()
								device:ApplyConfig(true)
							end;
						})
					end
				end;
			})
		end;
	})
end

---------------------------------------------------------------
local CharacterBindings = CreateFromMixins(env.Elements.Setting);
local CharacterBindingsDatapoint;
---------------------------------------------------------------
env.Elements.CharacterBindings = CharacterBindings;

local function AreCharacterBindingsEnabled()
	return GetCurrentBindingSet() == Enum.BindingSet.Character;
end

local function SetCharacterBindings(enabled)
	if enabled then
		Settings.SelectCharacterBindings()
	else
		Settings.SelectAccountBindings()
	end
end

local function UpdateCharacterBindings(value)
	for node in CharacterBindingsDatapoint:Enumerate() do
		node:OnValueChanged(value)
	end
	env:TriggerEvent('Settings.OnCharacterBindingsChanged', value)
end

local function GetCharacterBindingsDatapoint()
	if not CharacterBindingsDatapoint then
		CharacterBindingsDatapoint = Shared({
			name = CHARACTER_SPECIFIC_KEYBINDINGS;
			desc = CHARACTER_SPECIFIC_KEYBINDING_TOOLTIP;
			[DP] = db.Data.Bool(false);
		});
	end
	CharacterBindingsDatapoint[DP]:SetCallback(nil)
	CharacterBindingsDatapoint[DP]:Set(AreCharacterBindingsEnabled())
	return CharacterBindingsDatapoint;
end

function CharacterBindings:Init(elementData)
	local data = elementData:GetData()
	xpcall(self.Mount, geterrorhandler(), self, {
		name       = data.field.name;
		varID      = data.varID;
		field      = data.field;
		owner      = ConsolePortConfig;
		registry   = db;
		newObj     = true;
		callbackFn = function(enabled)
			-- Changing from character to account bindings requires confirmation
			-- since it overwrites character with account bindings.
			if not enabled then
				return CPAPI.Popup('ConsolePort_Confirm_Account_Bindings', {
					text     = CONFIRM_DELETING_CHARACTER_SPECIFIC_BINDINGS,
					button1  = OKAY,
					button2  = CANCEL,
					OnCancel = nop;
					OnAccept = function()
						SetCharacterBindings(enabled)
					end;
					OnHide = function()
						UpdateCharacterBindings(AreCharacterBindingsEnabled())
					end;
					timeout   = 0;
					showAlert = 1;
				})
			end
			SetCharacterBindings(enabled)
			UpdateCharacterBindings(AreCharacterBindingsEnabled())
		end;
	})
end

function CharacterBindings:OnAcquire(new)
	if new then
		InitializeSetting(self, env.Setting, CharacterBindings)
		self.Get = AreCharacterBindingsEnabled;
		self.disableTooltipHints = true;
	end
	CharacterBindingsDatapoint:Register(self);
end

function CharacterBindings:OnRelease()
	CharacterBindingsDatapoint:Unregister(self);
end

function CharacterBindings:Data()
	return {
		varID = 'CharacterBindingsID';
		field = GetCharacterBindingsDatapoint();
		type  = 'CharacterBindings';
	};
end

---------------------------------------------------------------
local ModuleToggle = CreateFromMixins(env.Elements.Setting);
---------------------------------------------------------------
-- Mirrors the addon list, which owns whether a module is enabled.
env.Elements.ModuleToggle = ModuleToggle;

function ModuleToggle:Init(elementData)
	local data, modules = elementData:GetData(), db.Modules;
	local entry = data.entry;

	self.Get = function() return modules:IsEnabled(entry) end;
	xpcall(self.Mount, geterrorhandler(), self, {
		name       = data.field.name;
		varID      = data.varID;
		field      = data.field;
		owner      = ConsolePortConfig;
		registry   = db;
		newObj     = true;
		callbackFn = function(enabled)
			modules:SetEnabled(entry, enabled)
			self:OnValueChanged(modules:IsEnabled(entry))
		end;
	})
end

function ModuleToggle:OnAcquire(new)
	if new then
		InitializeSetting(self, env.Setting, ModuleToggle)
		self.disableTooltipHints = true;
	end
end

function ModuleToggle:Data(datapoint)
	local entry = datapoint.entry;
	local name, desc = db.Modules:GetInfo(entry)
	return {
		entry = entry;
		varID = datapoint.varID;
		type  = 'ModuleToggle';
		field = {
			name = name;
			desc = desc;
			[DP] = db.Data.Bool(db.Modules:IsEnabled(entry));
		};
	};
end

---------------------------------------------------------------
local BindingPreset = CPAPI.CreateElement('CPBindingPreset', 0, 40)
---------------------------------------------------------------
env.Elements.BindingPreset = BindingPreset;

function BindingPreset:OnAcquire(new)
	if new then
		InitializeSetting(self, BindingPreset)
		self:RegisterForClicks('LeftButtonUp')
		self:SetScript('OnClick', BindingPreset.Apply)
		self.Icon:EnableMouse(false)
		self.leftClickHint = APPLY
	end
end

function BindingPreset:Init(elementData)
	local data = elementData:GetData()
	self:SetText(data.meta.Name)
	self.Icon.NormalTexture:SetTexture(data.meta.Icon)
end

function BindingPreset:Apply()
	local data = self:GetElementData():GetData()
	CPAPI.Popup('ConsolePort_Apply_Binding_Preset', {
		text = YELLOW_FONT_COLOR:WrapTextInColorCode(APPLY..': '..CHARACTER_KEY_BINDINGS:lower())
			.. ('\n\n')
			.. CONFIRM_CONTINUE;
		button1 = YES;
		button2 = NO;
		timeout = 0;
		whileDead = 1;
		showAlert = 1;
		fullScreenCover = 1;
		OnAccept = function(_, data)
			for combination, binding in pairs(data.device:ApplyPresetBindings(GetCurrentBindingSet())) do
				env:TriggerEvent('OnBindingChanged', combination, binding)
			end
			CPAPI.Log('Preset %s has been applied.', data.meta.Name)
		end;
	}, data.meta.Name, nil, data)
end

function BindingPreset:Data(datapoint)
	return {
		meta     = datapoint.meta;
		key      = datapoint.key;
		preset   = datapoint.preset;
		readonly = datapoint.readonly;
		store    = datapoint.store;
		device   = datapoint.device;
	};
end

---------------------------------------------------------------
local MainGamepad = CPAPI.CreateElement('CPMainGamepadSetting', 0, 40)
env.Elements.MainGamepad = MainGamepad
function MainGamepad:OnAcquire(new)
    if new then
        InitializeSetting(self, MainGamepad)
        self:SetText('Press here to set main gamepad')
        self.Icon:EnableMouse(false)
        self.Icon.NormalTexture:SetTexture(CPAPI.GetAsset([[Icons\64\xbox_c_options]]))
        self:SetScript('OnClick', MainGamepad.OnClick)
    end
end
function MainGamepad:OnClick()
    self:SetChecked(false)
    local ok,message=CPAPI.SetSoleMainGamepad()
    CPAPI.Log('%s',message)
    if ok then env:TriggerEvent('Settings.OnDirty') end
end
