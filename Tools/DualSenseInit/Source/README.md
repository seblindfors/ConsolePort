# DualSenseInit

DualSenseInit is a one-shot Windows utility that initializes Sony DualSense and DualSense Edge controllers over Bluetooth using native HID. It uses a startup sequence observed in a WoW Forever Bluetooth session. It runs once per invocation and exits. No virtual controller, background service, or game modifications are required.

## Quick start

1. Pair your controller in Windows and connect it over Bluetooth.
2. Extract the Windows release ZIP and run `DualSenseInit.exe`.
3. If you need initialization again after a Bluetooth reconnect, run the utility again.

The default run targets all eligible connected controllers, applies the gray startup lightbar color, and sends zero motor commands. Controllers are processed one at a time. If one fails, the utility reports the error and continues with the remaining controllers.

## Options

Run these commands from PowerShell in the extracted folder.

| Command | Behavior |
| --- | --- |
| `.\DualSenseInit.exe --list` | List detected controllers and their indexes without sending HID reports. |
| `.\DualSenseInit.exe --device 0` | Initialize only the controller listed at index 0. |
| `.\DualSenseInit.exe --rgb FF8000` | Set a custom final lightbar color. |
| `.\DualSenseInit.exe --verbose` | Log feature responses, output reports, and write results. |
| `.\DualSenseInit.exe --self-test` | Run offline checks without a controller. |

Optional motor diagnostics are available through `--pulse` and `--stop`. They apply to all eligible controllers unless an index is supplied. These commands use upstream-compatible motor reports and are separate from the captured startup sequence. If vibration continues after a failed stop, turn off the controller.

## Build from source

On Windows with .NET Framework 4.x, open PowerShell in the source folder and run:

```powershell
.\build.ps1
.\DualSenseInit.exe --self-test
```

The build uses the Windows .NET Framework C# compiler and requires no package restore. See [protocol and verification notes](PROTOCOL.md) for implementation details and hardware coverage.

This is an independent utility associated with neither Sony nor Blizzard.
