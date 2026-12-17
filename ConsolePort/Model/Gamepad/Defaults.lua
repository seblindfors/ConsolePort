local _, db = ...;
local GamepadAPI, C_GamePad = db.Gamepad, C_GamePad;
---------------------------------------------------------------
-- Device defaults
---------------------------------------------------------------
-- Raw button rows the engine's built-in device configs lack, keyed
-- by vendor and product. A device without a config of its own gets
-- these rows once, and the engine merges them with its default.
---------------------------------------------------------------
local DEFAULTS = {
	['054C:0DF2'] = {
		name = 'DualSense Edge';
		rawButtonMappings = {
			{ rawIndex = 21; button = 'PADBACK'; comment = 'Touchpad left'  };
			{ rawIndex = 22; button = 'PAD6';    comment = 'Touchpad right' };
		};
	};
};

local Defaults = CPAPI.CreateEventHandler({'Frame', '$parentDeviceDefaults', ConsolePort}, {
	'GAME_PAD_CONNECTED';
})

function Defaults:Apply()
	if not C_GamePad.IsEnabled() then return end;
	local applied;
	for _, device in ipairs(GamepadAPI:GetConnectedDevices()) do
		local default = DEFAULTS[device.vendorID..':'..device.productID];
		if ( default and not device.config ) then
			local config = CopyTable(default);
			config.configID = {
				vendorID  = device.state.vendorID;
				productID = device.state.productID;
			};
			C_GamePad.SetConfig(config)
			applied = true;
		end
	end
	if applied then
		GamepadAPI:UnregisterEvent('GAME_PAD_CONFIGS_CHANGED')
		C_GamePad.ApplyConfigs()
		CPAPI.Next(GamepadAPI.RegisterEvent, GamepadAPI, 'GAME_PAD_CONFIGS_CHANGED')
	end
end

Defaults.GAME_PAD_CONNECTED = Defaults.Apply;
db:RegisterCallback('OnDataLoaded', Defaults.Apply, Defaults)
