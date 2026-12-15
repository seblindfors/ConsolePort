using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Globalization;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using Microsoft.Win32.SafeHandles;

internal static class DualSenseInit
{
    const int ReportLength = 78;
    const int Flags0 = 3, MotorRight = 5, MotorLeft = 6, Flags2 = 41;
    const int ForeverLightFlags = 3, ForeverRed = 46;
    static readonly ManualResetEvent Cancelled = new ManualResetEvent(false);

    sealed class Device
    {
        public string Path;
        public ushort Product;
        public Caps Caps;
        public bool Bluetooth;
    }

    enum Effect { Neutral, Release, LightSetup, Black, Color, Motors }

    static byte[] Report(int sequence, Effect effect, bool v2 = false, int rgb = 0, byte power = 0)
    {
        var data = new byte[ReportLength];
        data[0] = 0x31;
        // Forever uses 31 02 00 throughout the captured Bluetooth session.
        // Standalone motor diagnostics use the upstream-compatible framing.
        data[1] = effect == Effect.Motors ? (byte)((sequence & 15) << 4) : (byte)0x02;
        data[2] = effect == Effect.Motors ? (byte)0x10 : (byte)0;
        switch (effect)
        {
            case Effect.Release: data[ForeverLightFlags] = 8; break;
            case Effect.LightSetup:
                data[ForeverLightFlags] = 0x14;
                data[45] = 0x24;
                data[48] = 0x40;
                break;
            case Effect.Black: data[ForeverLightFlags] = 4; break;
            case Effect.Color:
                data[ForeverLightFlags] = 4;
                data[ForeverRed] = (byte)(rgb >> 16);
                data[ForeverRed + 1] = (byte)(rgb >> 8);
                data[ForeverRed + 2] = (byte)rgb;
                break;
            case Effect.Motors:
                data[Flags0] = (byte)(v2 ? 2 : 3);
                data[Flags2] = (byte)(v2 ? 4 : 0);
                data[MotorRight] = data[MotorLeft] = power;
                break;
        }
        int end = data.Length - 4;
        uint crc = Crc(0xA2, data, end);
        for (int i = 0; i < 4; i++) data[end + i] = (byte)(crc >> (8 * i));
        return data;
    }

    static uint Crc(byte header, byte[] data, int length)
    {
        uint crc = 0xFFFFFFFFu;
        for (int i = -1; i < length; i++)
        {
            crc ^= i == -1 ? header : data[i];
            for (int bit = 0; bit < 8; bit++)
                crc = (crc & 1) == 0 ? crc >> 1 : (crc >> 1) ^ 0xEDB88320u;
        }
        return ~crc;
    }

    static uint Read32(byte[] data, int offset)
    {
        return (uint)data[offset] | (uint)data[offset + 1] << 8 |
               (uint)data[offset + 2] << 16 | (uint)data[offset + 3] << 24;
    }

    static bool ValidCrc(byte header, byte[] data, int length)
    {
        return length >= 5 && data.Length >= length &&
               Read32(data, length - 4) == Crc(header, data, length - 4);
    }

    static bool VibrationV2(ushort product, int featureVersion)
    {
        return product == 0x0DF2 || featureVersion >= 0x0215;
    }

    static int Feature(SafeFileHandle handle, int capacity, byte id, int length)
    {
        if (capacity < length)
        {
            Console.WriteLine("GET 0x{0:X2}: collection buffer too short ({1} < {2})", id, capacity, length);
            return -1;
        }
        var data = new byte[capacity];
        data[0] = id;
        if (!HidD_GetFeature(handle, data, data.Length))
        {
            Console.WriteLine("GET 0x{0:X2}: {1}", id, LastError());
            return -1;
        }
        if (data[0] != id || !ValidCrc(0xA3, data, length))
        {
            Console.WriteLine("GET 0x{0:X2}: Windows returned data, but the expected ID/CRC did not validate", id);
            return -1;
        }
        Console.WriteLine("GET 0x{0:X2}: {1}-byte protocol report, CRC valid", id, length);
        if (id != 0x20) return 0;
        int version = data[44] | data[45] << 8;
        Console.WriteLine("Hardware 0x{0:X8}, firmware 0x{1:X8}, feature version 0x{2:X4}",
                          Read32(data, 24), Read32(data, 28), version);
        return version;
    }

    static void Initialize(Device device, int rgb, bool pulse, bool stopOnly, bool verbose)
    {
        using (var handle = Open(device.Path, 0xC0000000))
        {
            if (handle.IsInvalid) throw LastError();
            int version = -1;
            using (var features = Open(device.Path, 0x80000000, false))
            {
                if (features.IsInvalid)
                    Console.WriteLine("Feature handle unavailable: " + LastError().Message);
                else
                {
                    if (!stopOnly) Feature(features, device.Caps.FeatureLength, 0x09, 20);
                    version = Feature(features, device.Caps.FeatureLength, 0x20, 64);
                    if (!stopOnly) Feature(features, device.Caps.FeatureLength, 0x05, 41);
                }
            }
            bool v2 = VibrationV2(device.Product, version);
            Console.WriteLine("Compatible vibration: {0}{1}", v2 ? "v2" : "legacy",
                version < 0 && !v2 ? " (firmware unverified)" : "");
            int sequence = 0;
            Action<Effect, byte> send = (effect, power) =>
            {
                byte[] packet = Report(sequence++, effect, v2, rgb, power);
                if (verbose) Console.WriteLine(BitConverter.ToString(packet));
                int count = Transfer(handle, WindowsOutputBuffer(packet, device.Caps.OutputLength), 1000);
                if (count < packet.Length)
                    throw new InvalidOperationException(effect + ": incomplete or timed-out HID write (" + count + ")");
                Console.WriteLine("WRITE {0}: {1} bytes, header 31 {2:X2} {3:X2}, motor level {4}",
                                  effect, count, packet[1], packet[2], power);
            };
            if (stopOnly)
            {
                send(Effect.Motors, 0);
                // Try both zero-motor encodings when firmware detection is unavailable.
                if (!v2 && version < 0)
                {
                    v2 = true;
                    send(Effect.Motors, 0);
                }
                return;
            }
            Pause(0);
            send(Effect.Neutral, 0);
            Pause(3064);
            send(Effect.Release, 0);
            Pause(11);
            send(Effect.LightSetup, 0);
            Pause(11);
            send(Effect.Black, 0);
            Pause(27);
            send(Effect.Color, 0);
            if (pulse && !Cancelled.WaitOne(0))
            {
                try
                {
                    send(Effect.Motors, 32);
                    Cancelled.WaitOne(150);
                }
                finally
                {
                    try { send(Effect.Motors, 0); }
                    catch (Exception first)
                    {
                        Console.Error.WriteLine("Retrying motor stop: " + first.Message);
                        try { send(Effect.Motors, 0); }
                        catch
                        {
                            Console.Error.WriteLine("Motor stop could not be sent. Turn off the controller.");
                            throw;
                        }
                    }
                }
            }
        }
    }

    static void Pause(int milliseconds)
    {
        if (Cancelled.WaitOne(milliseconds)) throw new OperationCanceledException();
    }

    static byte[] WindowsOutputBuffer(byte[] report, int length)
    {
        var buffer = new byte[length];
        Buffer.BlockCopy(report, 0, buffer, 0, report.Length);
        return buffer;
    }

    static unsafe int Transfer(SafeFileHandle handle, byte[] data, int timeout)
    {
        using (var completed = new EventWaitHandle(false, EventResetMode.ManualReset))
        {
            var request = new NativeOverlapped();
            request.EventHandle = completed.SafeWaitHandle.DangerousGetHandle();
            fixed (byte* buffer = data)
            {
                int count;
                bool success = WriteFile(handle, buffer, data.Length, IntPtr.Zero, &request);
                if (!success && Marshal.GetLastWin32Error() != 997) throw LastError();
                if (!success && !completed.WaitOne(timeout))
                {
                    CancelIoEx(handle, &request);
                    // Drain the request before releasing the buffer and OVERLAPPED.
                    GetOverlappedResult(handle, &request, out count, true);
                    return -1;
                }
                if (!GetOverlappedResult(handle, &request, out count, false)) throw LastError();
                return count;
            }
        }
    }

    static List<Device> FindDevices()
    {
        Guid guid;
        HidD_GetHidGuid(out guid);
        IntPtr set = SetupDiGetClassDevs(ref guid, IntPtr.Zero, IntPtr.Zero, 0x12);
        if (set == new IntPtr(-1)) throw LastError();
        var result = new List<Device>();
        try
        {
            for (uint index = 0; ; index++)
            {
                var iface = new InterfaceData { Size = Marshal.SizeOf(typeof(InterfaceData)) };
                if (!SetupDiEnumDeviceInterfaces(set, IntPtr.Zero, ref guid, index, ref iface))
                {
                    if (Marshal.GetLastWin32Error() == 259) break;
                    throw LastError();
                }
                int size;
                var node = new DeviceData { Size = Marshal.SizeOf(typeof(DeviceData)) };
                SetupDiGetDeviceInterfaceDetail(set, ref iface, IntPtr.Zero, 0, out size, IntPtr.Zero);
                if (size <= 4) throw LastError();
                IntPtr detail = Marshal.AllocHGlobal(size);
                try
                {
                    Marshal.WriteInt32(detail, IntPtr.Size == 8 ? 8 : 6);
                    if (!SetupDiGetDeviceInterfaceDetail(set, ref iface, detail, size, out size, ref node))
                        throw LastError();
                    string path = Marshal.PtrToStringUni(IntPtr.Add(detail, 4));
                    bool sonyPath = path.IndexOf("vid&0002054c", StringComparison.OrdinalIgnoreCase) >= 0 &&
                        (path.IndexOf("pid&0ce6", StringComparison.OrdinalIgnoreCase) >= 0 ||
                         path.IndexOf("pid&0df2", StringComparison.OrdinalIgnoreCase) >= 0);
                    using (var handle = Open(path, 0))
                    {
                        if (handle.IsInvalid)
                        {
                            if (sonyPath) Console.Error.WriteLine("Sony Bluetooth HID open failed: " + LastError().Message);
                            continue;
                        }
                        var ids = new Attributes { Size = Marshal.SizeOf(typeof(Attributes)) };
                        if (!HidD_GetAttributes(handle, ref ids) || ids.Vendor != 0x054C ||
                            (ids.Product != 0x0CE6 && ids.Product != 0x0DF2))
                        {
                            if (sonyPath) Console.Error.WriteLine("Sony HID attributes unavailable or unexpected");
                            continue;
                        }
                        IntPtr preparsed;
                        if (!HidD_GetPreparsedData(handle, out preparsed))
                        {
                            if (sonyPath) Console.Error.WriteLine("Sony HID report descriptor unavailable");
                            continue;
                        }
                        try
                        {
                            Caps caps;
                            int status = HidP_GetCaps(preparsed, out caps);
                            if (status != 0x00110000 || caps.UsagePage != 1 || caps.Usage != 5)
                            {
                                if (sonyPath) Console.Error.WriteLine("Sony HID caps status {0:X8}, usage {1:X4}:{2:X4}", status, caps.UsagePage, caps.Usage);
                                continue;
                            }
                            result.Add(new Device { Path = path, Product = ids.Product, Caps = caps,
                                                    Bluetooth = IsBluetooth(node.DevInst) });
                        }
                        finally { HidD_FreePreparsedData(preparsed); }
                    }
                }
                finally { Marshal.FreeHGlobal(detail); }
            }
        }
        finally { SetupDiDestroyDeviceInfoList(set); }
        return result;
    }

    static bool IsBluetooth(uint node)
    {
        var instance = new StringBuilder(512);
        do
        {
            instance.Length = 0;
            if (CM_Get_Device_ID(node, instance, instance.Capacity, 0) != 0) return false;
            string id = instance.ToString();
            if (id.StartsWith("BTHENUM\\", StringComparison.OrdinalIgnoreCase) ||
                id.StartsWith("BTHLEDEVICE\\", StringComparison.OrdinalIgnoreCase)) return true;
        } while (CM_Get_Parent(out node, node, 0) == 0);
        return false;
    }

    static SafeFileHandle Open(string path, uint access, bool overlapped = true)
    {
        return CreateFile(path, access, 3, IntPtr.Zero, 3, overlapped ? 0x40000000u : 0, IntPtr.Zero);
    }

    static Win32Exception LastError() { return new Win32Exception(Marshal.GetLastWin32Error()); }

    static int Main(string[] args)
    {
        try
        {
            bool list = false, verbose = false, pulse = false, stop = false, test = false, help = false;
            int rgb = 0x404040, selected = -1;
            for (int i = 0; i < args.Length; i++)
            {
                switch (args[i])
                {
                    case "--list": list = true; break;
                    case "--verbose": verbose = true; break;
                    case "--pulse": pulse = true; break;
                    case "--stop": stop = true; break;
                    case "--self-test": test = true; break;
                    case "--help": case "-h": help = true; break;
                    case "--device":
                        if (++i >= args.Length || !int.TryParse(args[i], out selected) || selected < 0)
                            throw new ArgumentException("--device requires a nonnegative index");
                        break;
                    case "--rgb":
                        if (++i >= args.Length || args[i].Length != 6 ||
                            !int.TryParse(args[i], NumberStyles.AllowHexSpecifier, CultureInfo.InvariantCulture, out rgb))
                            throw new ArgumentException("--rgb requires six hexadecimal digits");
                        break;
                    default: throw new ArgumentException("Unknown option " + args[i]);
                }
            }
            if (help)
            {
                Console.WriteLine("DualSenseInit.exe [--device N] [--rgb RRGGBB] [--pulse] [--verbose]");
                Console.WriteLine("DualSenseInit.exe [--device N] --stop [--verbose]");
                Console.WriteLine("DualSenseInit.exe --list | --self-test");
                Console.WriteLine("Targets all eligible Bluetooth controllers unless --device N is supplied.");
                return 0;
            }
            if (test) { SelfTest(); return 0; }
            if (pulse && (stop || list))
                throw new ArgumentException("--pulse requires initialization mode");
            Console.CancelKeyPress += (sender, e) => { e.Cancel = true; Cancelled.Set(); };
            List<Device> devices = FindDevices();
            var eligible = new List<int>();
            for (int i = 0; i < devices.Count; i++)
            {
                Device d = devices[i];
                bool supported = d.Bluetooth && d.Caps.OutputLength >= ReportLength;
                if (supported) eligible.Add(i);
                Console.WriteLine("[{0}] Sony 054C:{1:X4}, {2}, HID lengths in/out/feature {3}/{4}/{5}{6}",
                    i, d.Product, d.Bluetooth ? "Bluetooth" : "Bluetooth ancestry absent",
                    d.Caps.InputLength, d.Caps.OutputLength, d.Caps.FeatureLength,
                    supported ? "" : " (skipped)");
            }
            if (devices.Count == 0) Console.WriteLine("No Sony DualSense gamepad HID collections found.");
            if (list) return 0;
            return RunDevices(eligible, selected, index => Initialize(devices[index], rgb, pulse, stop, verbose));
        }
        catch (ArgumentException e) { Console.Error.WriteLine(e.Message + " (see --help)"); return 2; }
        catch (OperationCanceledException) { return 130; }
        catch (Exception e) { Console.Error.WriteLine("Error: " + e.Message); return 1; }
    }

    static int RunDevices(List<int> eligible, int selected, Action<int> run)
    {
        if (eligible.Count == 0 || (selected >= 0 && !eligible.Contains(selected)))
        {
            Console.Error.WriteLine(selected < 0 ? "No eligible Bluetooth DualSense." :
                                    "No eligible Bluetooth DualSense at the selected index.");
            return 3;
        }
        int failures = 0;
        foreach (int index in eligible)
        {
            if (selected >= 0 && selected != index) continue;
            Pause(0);
            Console.WriteLine("[{0}] Opening controller", index);
            try
            {
                run(index);
                Console.WriteLine("[{0}] Windows HID writes completed.", index);
            }
            catch (OperationCanceledException) { throw; }
            catch (Exception e)
            {
                failures++;
                Console.Error.WriteLine("[{0}] Error: {1}", index, e.Message);
            }
        }
        if (Cancelled.WaitOne(0)) return 130;
        return failures == 0 ? 0 : 1;
    }

    static void Check(bool condition, string test)
    {
        if (!condition) throw new InvalidOperationException("Offline test failed: " + test);
        Console.WriteLine("PASS " + test);
    }

    static void SelfTest()
    {
        var neutral = Report(0, Effect.Neutral);
        Check(neutral.Length == 78 && neutral[0] == 0x31 && neutral[1] == 2 &&
              neutral[2] == 0 && ValidCrc(0xA2, neutral, 78), "Forever framing and CRC");
        Check(Read32(neutral, 74) == 0xF7E7A126u, "capture frame 13858 neutral");
        byte[] padded = WindowsOutputBuffer(neutral, 547);
        Check(padded.Length == 547 && ValidCrc(0xA2, padded, 78) &&
              padded.Skip(78).All(value => value == 0),
              "Windows 547-byte output buffer preserves the 78-byte report");
        var pairing = new byte[64]; // Windows may pad a 20-byte feature report to the collection size.
        pairing[0] = 0x09;
        pairing[16] = 0xF5; pairing[17] = 0x5D; pairing[18] = 0x21; pairing[19] = 0xD3;
        Check(ValidCrc(0xA3, pairing, 20) && !ValidCrc(0xA3, pairing, 64), "feature CRC with Windows padding");
        var release = Report(2, Effect.Release);
        Check(release[3] == 8 && Read32(release, 74) == 0x909C4923u, "capture frame 15651 LED release");
        var setup = Report(3, Effect.LightSetup);
        Check(setup[3] == 0x14 && setup[45] == 0x24 && setup[48] == 0x40 &&
              Read32(setup, 74) == 0xA2411FB7u, "capture frame 15654 light setup");
        Check(Read32(Report(4, Effect.Black), 74) == 0x29E2D604u, "capture frame 15657 black");
        Check(Read32(Report(5, Effect.Color, rgb: 0x404040), 74) == 0x22E45D72u, "capture frame 15668 gray");
        var color = Report(17, Effect.Color, rgb: 0x123456);
        Check(color[1] == 2 && color[3] == 4 && color[46] == 0x12 &&
              color[47] == 0x34 && color[48] == 0x56, "custom RGB");
        var legacy = Report(0, Effect.Motors, power: 32);
        var stop = Report(0, Effect.Motors, v2: true);
        Check(legacy[3] == 3 && legacy[5] == 32 && legacy[6] == 32 && legacy[41] == 0 &&
              stop[3] == 2 && stop[41] == 4 && stop[5] == 0 && stop[6] == 0 &&
              Report(0, Effect.Motors)[5] == 0 && Report(0, Effect.Motors)[6] == 0,
              "legacy and v2 vibration and zero-motor stop");
        Check(!VibrationV2(0x0CE6, 0x0214) && VibrationV2(0x0CE6, 0x0215) &&
              VibrationV2(0x0DF2, -1) && !VibrationV2(0x0CE6, -1), "firmware selection");
        neutral[10] ^= 1;
        Check(!ValidCrc(0xA2, neutral, 78) && !ValidCrc(0xA3, stop, 78), "corruption and wrong CRC seed rejected");

        var eligible = new List<int> { 0, 2 };
        var visited = new List<int>();
        int result = RunDevices(eligible, -1, visited.Add);
        Check(result == 0 && visited.SequenceEqual(eligible), "default visits every eligible controller");
        visited.Clear();
        result = RunDevices(eligible, 2, visited.Add);
        Check(result == 0 && visited.SequenceEqual(new[] { 2 }), "explicit index targets one controller");
        visited.Clear();
        result = RunDevices(eligible, -1, index =>
        {
            visited.Add(index);
            if (index == 0) throw new InvalidOperationException("simulated disconnect");
        });
        Check(result == 1 && visited.SequenceEqual(eligible), "disconnect does not prevent the next controller from running");
    }

    [StructLayout(LayoutKind.Sequential)]
    struct InterfaceData { public int Size; public Guid Class; public int Flags; public UIntPtr Reserved; }
    [StructLayout(LayoutKind.Sequential)]
    struct DeviceData { public int Size; public Guid Class; public uint DevInst; public UIntPtr Reserved; }
    [StructLayout(LayoutKind.Sequential)]
    struct Attributes { public int Size; public ushort Vendor, Product, Version; }
    [StructLayout(LayoutKind.Sequential, Size = 64)]
    struct Caps { public ushort Usage, UsagePage, InputLength, OutputLength, FeatureLength; }

    [DllImport("hid.dll")] static extern void HidD_GetHidGuid(out Guid guid);
    [DllImport("hid.dll")] [return: MarshalAs(UnmanagedType.U1)]
    static extern bool HidD_GetAttributes(SafeFileHandle handle, ref Attributes attributes);
    [DllImport("hid.dll")] [return: MarshalAs(UnmanagedType.U1)]
    static extern bool HidD_GetPreparsedData(SafeFileHandle handle, out IntPtr data);
    [DllImport("hid.dll")] [return: MarshalAs(UnmanagedType.U1)]
    static extern bool HidD_FreePreparsedData(IntPtr data);
    [DllImport("hid.dll")] static extern int HidP_GetCaps(IntPtr preparsed, out Caps caps);
    [DllImport("hid.dll", SetLastError = true)] [return: MarshalAs(UnmanagedType.U1)]
    static extern bool HidD_GetFeature(SafeFileHandle handle, [In, Out] byte[] report, int size);
    [DllImport("setupapi.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    static extern IntPtr SetupDiGetClassDevs(ref Guid guid, IntPtr enumerator, IntPtr window, uint flags);
    [DllImport("setupapi.dll", SetLastError = true)]
    static extern bool SetupDiEnumDeviceInterfaces(IntPtr set, IntPtr device, ref Guid guid, uint index, ref InterfaceData info);
    [DllImport("setupapi.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    static extern bool SetupDiGetDeviceInterfaceDetail(IntPtr set, ref InterfaceData info, IntPtr detail, int capacity, out int size, IntPtr node);
    [DllImport("setupapi.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    static extern bool SetupDiGetDeviceInterfaceDetail(IntPtr set, ref InterfaceData info, IntPtr detail, int capacity, out int size, ref DeviceData node);
    [DllImport("setupapi.dll")] static extern bool SetupDiDestroyDeviceInfoList(IntPtr set);
    [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode)]
    static extern int CM_Get_Device_ID(uint devInst, StringBuilder id, int capacity, uint flags);
    [DllImport("cfgmgr32.dll")] static extern int CM_Get_Parent(out uint parent, uint child, uint flags);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    static extern SafeFileHandle CreateFile(string path, uint access, uint share, IntPtr security, uint mode, uint flags, IntPtr template);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern unsafe bool WriteFile(SafeFileHandle handle, byte* data, int size, IntPtr count, NativeOverlapped* request);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern unsafe bool CancelIoEx(SafeFileHandle handle, NativeOverlapped* request);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern unsafe bool GetOverlappedResult(SafeFileHandle handle, NativeOverlapped* request, out int count, bool wait);
}
