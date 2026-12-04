-- Consts
local MOTION_SICKNESS_CHARACTER_CENTERED = MOTION_SICKNESS_CHARACTER_CENTERED or 'Keep Character Centered';
local MOTION_SICKNESS_REDUCE_CAMERA_MOTION = MOTION_SICKNESS_REDUCE_CAMERA_MOTION or 'Reduce Camera Motion';
local SOFT_TARGET_DEVICE_OPTS = {[0] = OFF, [1] = 'Gamepad', [2] = 'KBM', [3] = ALWAYS};
local SOFT_TARGET_ARC_ALLOWANCE = {[0] = 'Front', [1] = 'Cone', [2] = 'Around'};
local GAMEPAD_BACKEND_OPTS = {[0] = DEFAULT, [1] = 'SDL', [2] = 'Paddle'};
local HAS_CAMERA_INVERT = GetCVar('gamepadInvertPitch') ~= nil;

-- Helpers
local BLUE = GenerateClosure(ColorMixin.WrapTextInColorCode, BLUE_FONT_COLOR)
local Console, name, db = {}, ...; db('Data')();
------------------------------------------------------------------------------------------------------------
-- Blizzard console variables
------------------------------------------------------------------------------------------------------------
db:Register('Console', CPAPI.Proxy({
	--------------------------------------------------------------------------------------------------------
	Bindings = {
	--------------------------------------------------------------------------------------------------------
		{	cvar = 'GamePadEmulateShift';
			type = Button;
			name = 'Modifier 1: Shift';
			desc = 'Button that emulates the '..BLUE'Shift'..' key. Hold this button to swap your binding set.';
			note = 'Recommended as first choice modifier.';
			list = 'Modifiers';
			sort = 0.1;
			advd = true;
		};
		{	cvar = 'GamePadEmulateCtrl';
			type = Button;
			name = 'Modifier 2: Ctrl';
			desc = 'Button that emulates the '..BLUE'Ctrl'..' key. Hold this button to swap your binding set.';
			note = 'Recommended as second choice modifier.';
			list = 'Modifiers';
			sort = 0.2;
			advd = true;
		};
		{ 	cvar = 'GamePadEmulateAlt';
			type = Button;
			name = 'Modifier 3: Alt';
			desc = 'Button that emulates the '..BLUE'Alt'..' key. Hold this button to swap all your binding sets.';
			note = 'Only recommended for super users.';
			list = 'Modifiers';
			sort = 0.3;
			advd = true;
		};
		{	cvar = 'GamePadCursorLeftClick';
			type = Button;
			name = KEY_BUTTON1;
			desc = 'Button that emulates '..BLUE'Left Click'..' while controlling the mouse cursor.';
			note = 'Frees your mouse cursor when used, if the cursor is currently center-fixed or hidden.';
			list = SETTINGS;
			advd = true;
		};
		{	cvar = 'GamePadCursorRightClick';
			type = Button;
			name = KEY_BUTTON2;
			desc = 'Button that emulates '..BLUE'Right Click'..' while controlling the mouse cursor.';
			note = 'Used for interacting with the world, at a center-fixed position.';
			list = SETTINGS;
			advd = true;
		};
		{	cvar = 'GamePadEmulateTapWindowMs';
			type = Number(350, 25);
			name = 'Modifier Tap Window';
			desc = 'Buttons emulating modifiers will instead trigger bindings when pressed and released within the time span.';
			note = 'Expressed in milliseconds. Pressing any combination of modifier and button will cancel the effect.';
			list = 'Modifiers';
			sort = 6.5;
			advd = true;
		};
		{	cvar = 'GamePadOverlapMouseMs';
			type = Number(2000, 100);
			name = 'Combined Input Overlap Time';
			desc = 'Duration after using gamepad and mouse at the same time before switching to just one or the other, in milliseconds.';
			advd = true;
		};
	};
	--------------------------------------------------------------------------------------------------------
	Mouse = {
	--------------------------------------------------------------------------------------------------------
		{	cvar = 'interactOnLeftClick';
			type = Bool(false);
			name = INTERACT_ON_LEFT_CLICK_TEXT;
			list = 'Behavior';
			desc = OPTION_TOOLTIP_INTERACT_ON_LEFT_CLICK;
			note = 'Affects both mouse and gamepad.';
		};
		{	cvar = 'GamePadCursorAutoDisableJump';
			type = Bool(true);
			name = 'Hide Cursor on Jump';
			list = 'Visibility';
			desc = 'Disable free-roaming mouse cursor when you jump.';
		};
		{	cvar = 'GamePadCursorAutoDisableSticks';
			type = Map(2, {[0] = NONE, [1] = TUTORIAL_TITLE2, [2] = STATUS_TEXT_BOTH});
			name = 'Hide Cursor on Stick Input';
			list = 'Visibility';
			desc = 'Disable free-roaming mouse cursor when you use your sticks.';
			note = 'When set to both sticks, cursor only disables when both sticks are used together.';
		};
		{	cvar = 'CursorCenteredYPos';
			type = Range(0.6, 0.025, 0, 1);
			name = 'Reticle Position';
			list = 'Appearance';
			desc = 'Vertical position of the reticle, centered cursor and targeting, as fraction of screen height.';
		};
		{	cvar = 'GamePadCursorSpeedStart';
			type = Number(0.1, 0.05);
			list = MOUSE_SENSITIVITY;
			name = 'Cursor Start Speed';
			desc = 'Speed of cursor when it starts moving.';
		};
		{	cvar = 'GamePadCursorSpeedAccel';
			type = Number(2, 0.1);
			name = 'Cursor Acceleration';
			list = MOUSE_SENSITIVITY;
			desc = 'Acceleration of cursor per second as it continues to move.';
		};
		{	cvar = 'GamePadCursorSpeedMax';
			type = Number(1, 0.1);
			name = 'Cursor Max Speed';
			list = MOUSE_SENSITIVITY;
			desc = 'Top speed of cursor movement.';
		};
	};
	--------------------------------------------------------------------------------------------------------
	Camera = {
	--------------------------------------------------------------------------------------------------------
		{	cvar = 'CameraKeepCharacterCentered';
			type = Bool(true);
			name = MOTION_SICKNESS_CHARACTER_CENTERED;
			list = CAMERA_FOLLOWING_STYLE;
			desc = 'Keeps your character centered to reduce motion sickness.';
		};
		{	cvar = 'CameraReduceUnexpectedMovement';
			type = Bool(true);
			name = MOTION_SICKNESS_REDUCE_CAMERA_MOTION;
			list = CAMERA_FOLLOWING_STYLE;
			desc = 'Reduces unexpected camera movement to reduce motion sickness.';
		};
		{	cvar = 'test_cameraDynamicPitch';
			type = Bool(false);
			name = 'Dynamic Pitch';
			list = CAMERA_FOLLOWING_STYLE;
			desc = 'Pitches the camera upwards as you zoom out.';
			note = ('Incompatible with %s.'):format(MOTION_SICKNESS_CHARACTER_CENTERED);
			save = true;
		};
		{	cvar = 'test_cameraOverShoulder';
			type = Range(0, 0.5, -1.0, 1.0);
			name = 'Over Shoulder';
			list = CAMERA_FOLLOWING_STYLE;
			desc = 'Offsets the camera horizontally from your character, for a more cinematic view.';
			note = ('Incompatible with %s.'):format(MOTION_SICKNESS_CHARACTER_CENTERED);
			save = true;
		};
		{	cvar = 'CameraFollowOnStick';
			type = Bool(false);
			list = 'Follow On A Stick (FOAS)';
			name = 'Enable';
			desc = 'Auto-adjusts your camera, allowing you to control movement with a single stick.';
			note = ('|T%s:128:128:0|t'):format([[Interface\AddOns\ConsolePort_Config\Assets\jose.blp]]);
		};
		{	cvar = 'CameraFollowGamepadAdjustDelay';
			type = Number(1, 0.25);
			list = 'Follow On A Stick (FOAS)';
			name = 'FOAS Adjust Delay';
			desc = 'Delay before starting to adjust angle when camera control is idle, in seconds.';
		};
		{	cvar = 'CameraFollowGamepadAdjustEaseIn';
			type = Number(1, 0.25);
			list = 'Follow On A Stick (FOAS)';
			name = 'FOAS Adjust Ease In';
			desc = 'The time it takes to transition from idle camera control to auto-adjustment (FOAS).';
		};
		{
			cvar = 'GamePadCameraLookMaxYaw';
			type = Range(0, 15, -180, 180);
			list = 'Camera Look';
			name = 'Max Yaw';
			desc = 'Maximum Yaw adjust for the camera "look" feature.';
			note = 'Camera Look is a temporary turn of the camera based on the current analog input.';
		};
		{
			cvar = 'GamePadCameraLookMaxPitch';
			type = Range(0, 5, 0, 90);
			list = 'Camera Look';
			name = 'Max Pitch';
			desc = 'Maximum Pitch adjust for the camera "look" feature.';
			note = 'Camera Look is a temporary turn of the camera based on the current analog input.';
		};
		{	cvar = 'GamePadCameraYawSpeed';
			type = Range(1, 0.25, HAS_CAMERA_INVERT and 0.5 or -4.0, 4.0);
			name = 'Camera Yaw Speed';
			desc = 'Camera speed for yaw - turning left/right.';
			note = not HAS_CAMERA_INVERT and 'Choose a negative value to invert the axis.';
		};
		{	cvar = 'GamePadCameraPitchSpeed';
			type = Range(1, 0.25, HAS_CAMERA_INVERT and 0.5 or -4.0, 4.0);
			name = 'Camera Pitch Speed';
			desc = 'Camera speed for pitch - moving up/down.';
			note = not HAS_CAMERA_INVERT and 'Choose a negative value to invert the axis.';
		};
		{	cvar = 'gamepadInvertYaw';
			type = Bool(false);
			name = 'Invert Yaw';
			desc = 'Invert the camera yaw axis - turning left/right.';
		};
		{	cvar = 'gamepadInvertPitch';
			type = Bool(false);
			name = 'Invert Pitch';
			desc = 'Invert the camera pitch axis - moving up/down.';
		};
	};
	--------------------------------------------------------------------------------------------------------
	System = {
	--------------------------------------------------------------------------------------------------------
		{	cvar = 'synchronizeBindings';
			type = Bool(true);
			name = 'Synchronize Bindings';
			desc = 'Whether client keybindings should be saved to the server.';
		};
		{	cvar = 'synchronizeConfig';
			type = Bool(true);
			name = 'Synchronize Config';
			desc = 'Whether to save character- and account-scoped variables to the server.';
		};
		{	cvar = 'HardwareCursor';
			type = Bool(true);
			name = 'Use Hardware Mouse Cursor';
			desc = 'Use the hardware cursor provided by the operating system.';
			note = 'Disable if your mouse cursor is invisible.';
		};
		{	cvar = 'GamePadBackend';
			type = Map(0, GAMEPAD_BACKEND_OPTS);
			name = 'Gamepad Backend';
			desc = 'Which input backend the game reads your gamepad through.';
			note = 'Try another backend if buttons on your device are missing or merged, such as the halves of a touchpad. Reconnect the device or restart the game if the change does not take effect.';
			advd = true;
		};
	};
	--------------------------------------------------------------------------------------------------------
	Interact = {
	--------------------------------------------------------------------------------------------------------
		{	cvar = 'SoftTargetInteract';
			type = Map(0, SOFT_TARGET_DEVICE_OPTS);
			name = 'Enable Interact Key';
			desc = 'Enable interact key to interact with objects and creatures in the game world.';
			note = ('To interact with a target, use the binding %s.'):format(BLUE_FONT_COLOR:WrapTextInColorCode(BINDING_NAME_INTERACTTARGET));
		};
		{	cvar = 'SoftTargetInteractArc';
			type = Map(0, SOFT_TARGET_ARC_ALLOWANCE);
			name = 'Arc Allowance';
			desc = 'Area where the interact key can find a suitable target.';
		};
		{	cvar = 'SoftTargetInteractRange';
			type = Range(10, 1, 1, 45);
			name = 'Target Range';
			desc = 'Controls the cutoff range where an interactable target or object can be found.';
			note = 'Does not affect actual ability to interact with the target, which may have a different range.';
		};
		{	cvar = 'SoftTargetInteractRangeIsHard';
			type = Bool(false);
			name = 'Target Range Hard Cutoff';
			desc = 'Sets if range should be a hard cutoff, even for something you can interact with.';
		};
		{	cvar = 'SoftTargetIconInteract';
			type = Bool(true);
			name = 'Show Target Icon';
			desc = 'Show icon above the current interactable target.';
		};
		{	cvar = 'SoftTargetIconGameObject';
			type = Bool(true);
			name = 'Show Object Icon';
			desc = 'Show icon above the current interactable object.';
		};
		{	cvar = 'GamepadTabHostileTargetAction';
			type = Bool(true);
			name = 'Tab Target Hostile on Release';
			desc = 'Releasing Target Hostile (Hold) without picking a target selects the nearest enemy.';
		};
		{	cvar = 'GamepadTabFriendlyTargetAction';
			type = Bool(true);
			name = 'Tab Target Friendly on Release';
			desc = 'Releasing Target Friendly (Hold) without picking a target selects the nearest friend.';
		};
		{	cvar = 'GamepadTargetingAnalogDeadzone';
			type = Range(0.6, 0.05, 0, 1);
			name = 'Targeting Button Deadzone';
			desc = 'How far the camera stick must be pushed while a targeting button is held before it picks targets instead of moving the camera.';
			note = 'Releasing the button with the stick below this keeps the camera moving.';
		};
		{	cvar = 'GamepadTargetingAnalogPullbackThreshold';
			type = Range(0.15, 0.05, 0, 1);
			name = 'Targeting Button Pullback';
			desc = 'How far the camera stick must ease back from its furthest push before the pick is released, letting the next push select again.';
			advd = true;
		};
	};
	--------------------------------------------------------------------------------------------------------
	Tooltips = {
	--------------------------------------------------------------------------------------------------------
		{	cvar = 'SoftTargetTooltipDurationMs';
			type = Number(2000, 250, true);
			name = 'Tooltip Duration';
			desc = 'Milliseconds a tooltip stays up before it fades.';
		};
		{	cvar = 'SoftTargetTooltipLocked';
			type = Bool(false);
			name = 'Keep Tooltip Shown';
			desc = 'Keep a tooltip up for as long as its unit exists, with no fade.';
		};
	};
	--------------------------------------------------------------------------------------------------------
	Touchpad = {
	--------------------------------------------------------------------------------------------------------
		{	cvar = 'GamePadTouchCursorEnable';
			type = Bool(false);
			name = 'Enable Touchpad Cursor';
			desc = 'Allows the use of the touchpad to control cursor movement.';
			save = true;
		};
		{	cvar = 'GamePadTouchCursorMoveThreshold';
			type = Number(0.042, 0.002, true);
			name = 'Cursor Move Threshold';
			desc = 'Change before touchpad moves the cursor.';
			note = 'Larger value for easier taps.';
			save = true;
		};
		{	cvar = 'GamePadTouchCursorAccel';
			type = Number(1.0, 0.25, true);
			name = 'Cursor Acceleration';
			desc = 'Cursor acceleration for touchpad control.';
			save = true;
		};
		{	cvar = 'GamePadTouchCursorSpeed';
			type = Number(1.0, 0.25, true);
			name = 'Cursor Speed';
			desc = 'Cursor speed for touchpad control.';
			save = true;
		};
		{	cvar = 'GamePadTouchTapButtons';
			type = Bool(false);
			name = 'Touch Tap Buttons';
			desc = 'Enable touch tap to press touchpad buttons.';
			note = 'When enabled, a tap will act as a button press.';
			save = true;
		};
		{	cvar = 'GamePadTouchTapMaxMs';
			type = Number(200, 50, true);
			name = 'Touch Tap Max Time';
			desc = 'Max time for a touch to register a tap/click, in milliseconds.';
			save = true;
		};
		{	cvar = 'GamePadTouchTapOnlyClick';
			type = Bool(false);
			name = 'Touch Tap Exclusive Click';
			desc = 'Only use taps for cursor clicks, do not use tap presses.';
			note = 'When disabled, a button press will also act as a cursor click.';
			save = true;
		};
		{	cvar = 'GamePadTouchTapRightClick';
			type = Bool(false);
			name = 'Touch Tap Right Click';
			desc = 'Taps for cursor clicks are right clicks instead of left.';
			save = true;
		};
	};
}, Console))

function Console:GetMetadata(key)
	for set, cvars in pairs(self) do
		for _, data in ipairs(cvars) do
			if (data.cvar == key) then
				return data, set;
			end
		end
	end
end

function Console:GetEmulationForButton(button)
	if (button == 'none') then return end
	for i, data in ipairs(self.Bindings) do
		if (GetCVar(data.cvar) == button) then
			return data;
		end
	end
end

function Console:GetEmulationForCursor(buttonID)
	if (buttonID == 'none') then return end
	for i, data in ipairs(self.Bindings) do
		if (data.cvar:match('Cursor') and GetCVar(data.cvar) == buttonID) then
			return data;
		end
	end
end

function Console:GetEmulationForModifier(modifier)
	for i, data in ipairs(self.Bindings) do
		if (data.cvar == modifier) then
			return data;
		end
	end
end

do local persisted;
	-- Persist resetting certain CVars on change through the config, by saving them to the
	-- settings database and reapplying them on load. Hopefully nobody complains about this.
	for _, cvars in pairs(db.Console) do
		for _, data in pairs(cvars) do
			if (data.save) then
				persisted = persisted or {};
				persisted[data.cvar] = true;
			end
		end
	end
	if (persisted) then
		for cvar in pairs(persisted) do
			db:RegisterCallback(cvar, function(_, value)
				db('Settings/'..cvar, value);
			end, Console);
		end
		EventUtil.ContinueOnAddOnLoaded(name, function()
			CPAPI.Next(function()
				for cvar in pairs(persisted) do
					local value = db('Settings/'..cvar);
					if (value ~= nil) then
						SetCVar(cvar, value);
					end
				end
			end)
		end)
	end
end

--[[ unhandled:

	GamePadCursorCentering = "When using GamePad, center the cursor",
	GamePadCursorOnLogin = "Enable GamePad cursor control on login and character screens",
	GamePadCursorAutoEnable = "",

	GamePadCursorCenteredEmulation = "When cursor is centered for GamePad movement, also emulate mouse clicks",
	GamePadTankTurnSpeed = "If non-zero, character turns like a tank from GamePad movement",
	GamePadSingleActiveID = "ID of single GamePad device to use. 0 = Use all devices' combined input",
	GamePadListDevices = "List all connected GamePad devices in the console",
]]--