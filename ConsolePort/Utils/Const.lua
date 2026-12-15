---------------------------------------------------------------
-- Button
---------------------------------------------------------------
-- The D-pad Down chord belongs exclusively to Leave Vehicle.
CPAPI.VehicleAbilityKeys = {'PAD1','PAD3','PAD4','PAD2','PADLSHOULDER','PADRSHOULDER',
	'PADDUP','PADDLEFT','PADDRIGHT','SHIFT-PAD1','SHIFT-PAD3','SHIFT-PAD4'}

CPAPI.ActionTypeRelease   = 'typerelease';
CPAPI.ActionTypePress     = 'type';
CPAPI.ActionPressAndHold  = 'pressAndHoldAction';
CPAPI.ActionUseOnKeyDown  = 'useOnKeyDown';

CPAPI.DefaultRingSetID    = 1;

CPAPI.SkipHotkeyRender    = 'ignoregamepadhotkey';
CPAPI.UseCustomFlyout     = 'usegamepadflyout';

CPAPI.RaidCursorUnit      = 'cursorunit';
CPAPI.ActionButtonGUID    = tostring(random((select(4, GetBuildInfo()))));


---------------------------------------------------------------
-- Game constants
---------------------------------------------------------------
CPAPI.BindingPrefix        = 'BINDING_NAME_%s';
CPAPI.ExtraActionButtonID  = (ExtraActionButton1 or {}).action or CPAPI.IsRetailVersion and 217 or 169;
CPAPI.MAX_ACCOUNT_MACROS   = MAX_ACCOUNT_MACROS or Constants.MacroConsts.MAX_ACCOUNT_MACROS;
CPAPI.MAX_CHARACTER_MACROS = MAX_CHARACTER_MACROS or Constants.MacroConsts.MAX_CHARACTER_MACROS;

---------------------------------------------------------------
-- Addon
---------------------------------------------------------------
CPAPI.ConfigAddOn         = 'ConsolePort_Config';
CPAPI.CursorAddOn         = 'ConsolePort_Cursor';
CPAPI.TargetAddOn         = 'ConsolePort_Target';

---------------------------------------------------------------
-- For use with OnDataLoaded.
---------------------------------------------------------------
CPAPI.BurnAfterReading    = random(0001, 1337); -- Mark as garbage.
CPAPI.KeepMeForLater      = random(1338, 1992); -- Will be used again.

---------------------------------------------------------------
-- Tutorial
---------------------------------------------------------------
CPAPI.Tutorial = CPAPI.CreateFlags(
	'GamepadGraphics',
	'ControlScheme',
	'ModuleSelection',
	'ExternalSupport'
);
CPAPI.PingTextureKits = { attack='Attack', warning='Warning', onmyway='OnMyWay', assist='Assist' }
