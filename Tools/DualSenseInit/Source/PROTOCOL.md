# Protocol and verification

The Windows utility reads Bluetooth feature reports 0x09, 0x20, and 0x05, then writes five 0x31 output reports. It computes the little-endian CRC-32 over a leading 0xA2 and the first 74 report bytes. The 78-byte report is zero-padded to the Windows HID collection's output buffer size. A standard DualSense used for testing reported a 547-byte buffer.

The startup inputs were derived from an observed WoW Forever Bluetooth session. Enhanced input appeared before the first captured output write. The capture did not establish which host action caused the input format to change. Its first five output reports used the following byte values beyond the shared 31 02 header. All offsets are zero-based and all values are hexadecimal.

| Report | Nonzero bytes after the header | CRC bytes |
| --- | --- | --- |
| Neutral | None | 26 A1 E7 F7 |
| Release | 3 = 08 | 23 49 9C 90 |
| Light setup | 3 = 14, 45 = 24, 48 = 40 | B7 1F 41 A2 |
| Black | 3 = 04 | 04 D6 E2 29 |
| Gray | 3 = 04, 46–48 = 40 40 40 | 72 5D E4 22 |

The rounded delays between output writes are 3,064, 11, 11, and 27 ms. The capture contained no vibration command. Optional motor diagnostics use separate reports. See the [SDL DualSense driver](https://github.com/libsdl-org/SDL/blob/main/src/joystick/hidapi/SDL_hidapi_ps5.c) and [Linux PlayStation HID driver](https://github.com/torvalds/linux/blob/master/drivers/hid/hid-playstation.c) for protocol references.

All 15 offline checks passed, including captured CRCs, padding, controller selection, and continuation after a simulated disconnect. A single standard DualSense accepted the startup sequence in live testing and the user confirmed the utility worked. Simultaneous physical controller operation and DualSense Edge behavior have yet to be verified on hardware.
