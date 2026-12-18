using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

public static class X98WindowsIndicators
{
    private const ushort VendorPage = 0xffff;
    private const ushort NoticeUsage = 1;
    private const uint HidInput = 2;
    private const uint Remove = 1;
    private const uint InputSink = 0x100;
    private const uint DeviceNotify = 0x2000;
    private const uint RawInputData = 0x10000003;
    private const uint RawInputHeader = 0x10000005;
    private const uint RawDeviceInfo = 0x2000000b;
    private const int VirtualCapsLock = 0x14;
    private const int VirtualNumLock = 0x90;

    [StructLayout(LayoutKind.Sequential)]
    private struct Registration
    {
        public ushort Page, Usage;
        public uint Flags;
        public IntPtr Window;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Device
    {
        public IntPtr Handle;
        public uint Type;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Header
    {
        public uint Type, Size;
        public IntPtr Device, Parameter;
    }

    // Only the two formats observed on the X98 HE V502 are interpreted.
    public sealed class State
    {
        public bool? W { get; private set; }
        public bool? OS { get; private set; }

        public void Reset() { W = null; OS = null; }

        public bool Accept(byte reportId, byte type, byte flags, byte marker, uint size)
        {
            if (reportId != 5 || type != 3 || size != 32) return false;
            if (marker == 1 && flags <= 1 && OS != true)
            {
                bool locked = flags == 1;
                if (W == locked) return false;
                W = locked;
                return true;
            }
            if (marker == 2 && (flags == 0 || flags == 2))
            {
                bool mac = flags == 2;
                if (OS == mac) return false;
                OS = mac;
                W = null;
                return true;
            }
            return false;
        }
    }

    public static bool IsTravelReport(byte id, byte type, int position, int counts)
    {
        return id == 5 && type == 27 && position >= 0 && position < 112 && counts >= 0 && counts <= 1200;
    }

    private static bool IsTarget(Device device)
    {
        if (device.Type != HidInput) return false;
        var info = new byte[32];
        info[0] = (byte)info.Length;
        uint length = (uint)info.Length;
        return GetRawInputDeviceInfoW(device.Handle, RawDeviceInfo, info, ref length) != UInt32.MaxValue && length >= 24 &&
            BitConverter.ToUInt32(info, 8) == 0x3151 && BitConverter.ToUInt32(info, 12) == 0x5029 &&
            BitConverter.ToUInt32(info, 16) == 0x0502 && BitConverter.ToUInt16(info, 20) == VendorPage &&
            BitConverter.ToUInt16(info, 22) == NoticeUsage;
    }

    private static IntPtr FindSingleTarget()
    {
        uint count = 0;
        uint width = (uint)Marshal.SizeOf(typeof(Device));
        if (GetRawInputDeviceList(null, ref count, width) != 0 || count == 0 || count > 1024) return IntPtr.Zero;
        var devices = new Device[count];
        uint actual = GetRawInputDeviceList(devices, ref count, width);
        if (actual > devices.Length) return IntPtr.Zero;

        IntPtr result = IntPtr.Zero;
        for (int i = 0; i < actual; i++)
        {
            if (!IsTarget(devices[i])) continue;
            if (result != IntPtr.Zero) return IntPtr.Zero;
            result = devices[i].Handle;
        }
        return result;
    }

    private sealed class Observer : NativeWindow, IDisposable
    {
        private readonly State state = new State();
        private readonly Stopwatch time = Stopwatch.StartNew();
        private readonly bool travel;
        private readonly byte[] header = new byte[Marshal.SizeOf(typeof(Header))];
        private System.Windows.Forms.Timer lockTimer;
        private string lastPublished;
        private Registration[] registrations;
        private IntPtr device;

        internal Observer(bool travel) { this.travel = travel; }

        internal void Start()
        {
            CreateHandle(new CreateParams());
            registrations = new[] {
                new Registration { Page = VendorPage, Usage = NoticeUsage, Flags = InputSink | DeviceNotify, Window = Handle },
                // Match the Raw Input registration used in the physical validation. Keyboard payloads are never read.
                new Registration { Page = 1, Usage = 6, Flags = InputSink, Window = Handle }
            };
            if (!RegisterRawInputDevices(registrations, (uint)registrations.Length, (uint)Marshal.SizeOf(typeof(Registration))))
                throw new InvalidOperationException("Could not register the Windows LED observer.");
            device = FindSingleTarget();
            if (travel)
            {
                if (device == IntPtr.Zero) throw new InvalidOperationException("Coleção de curso indisponível ou ambígua.");
                Send("{\"kind\":\"ready\"}");
            }
            else
            {
                lockTimer = new System.Windows.Forms.Timer { Interval = 60 };
                lockTimer.Tick += (sender, args) => Publish();
                lockTimer.Start();
                Publish();
            }
        }

        protected override void WndProc(ref Message message)
        {
            if (message.Msg == 0x00fe)
            {
                bool removed = message.WParam.ToInt64() == 2 && message.LParam == device;
                IntPtr current = removed ? IntPtr.Zero : FindSingleTarget();
                if (device != current)
                {
                    device = current;
                    state.Reset();
                    if (travel) Send("{\"kind\":\"invalidated\",\"reason\":\"device\"}");
                    else Publish();
                }
            }
            if (message.Msg == 0x00ff && device != IntPtr.Zero) ReadInput(message.LParam);
            base.WndProc(ref message);
        }

        private void ReadInput(IntPtr message)
        {
            uint headerSize = (uint)header.Length;
            uint length = headerSize;
            if (GetRawInputData(message, RawInputHeader, header, ref length, headerSize) != headerSize ||
                BitConverter.ToUInt32(header, 0) != HidInput) return;
            IntPtr source = IntPtr.Size == 8 ? new IntPtr(BitConverter.ToInt64(header, 8)) : new IntPtr(BitConverter.ToInt32(header, 8));
            if (source != device) return;
            length = BitConverter.ToUInt32(header, 4);
            if (length < headerSize + 40 || length > headerSize + 8 + 32 * 32) return;
            var packet = new byte[length];
            if (GetRawInputData(message, RawInputData, packet, ref length, headerSize) != packet.Length) return;
            Accept(packet, (int)headerSize);
        }

        private void Accept(byte[] bytes, int at)
        {
            uint size = BitConverter.ToUInt32(bytes, at);
            uint count = BitConverter.ToUInt32(bytes, at + 4);
            if (size != 32 || count < 1 || count > 32 || bytes.Length != at + 8 + count * 32) return;
            for (int i = 0; i < count; i++)
            {
                int start = at + 8 + i * 32;
                if (travel)
                {
                    var id = bytes[start];
                    var type = bytes[start+1];
                    int counts = BitConverter.ToUInt16(bytes, start+2);
                    int position = bytes[start+4];
                    if (IsTravelReport(id, type, position, counts))
                        Send("{\"kind\":\"sample\",\"Milliseconds\":" + time.ElapsedMilliseconds +
                            ",\"Position\":" + position + ",\"Counts\":" + counts + "}");
                    else if (id == 5 && type == 1) Send("{\"kind\":\"invalidated\",\"reason\":\"slot\"}");
                }
                else if (state.Accept(bytes[start], bytes[start + 1], bytes[start + 2], bytes[start + 3], size)) Publish();
            }
        }

        private static string JsonValue(bool? value) { return value == true ? "true" : value == false ? "false" : "null"; }

        private void Publish()
        {
            bool connected = device != IntPtr.Zero;
            string line = "{\"W\":" + JsonValue(state.W) + ",\"OS\":" + JsonValue(state.OS) +
                ",\"NumLock\":" + JsonValue(connected ? (bool?)((GetKeyState(VirtualNumLock) & 1) != 0) : null) +
                ",\"CapsLock\":" + JsonValue(connected ? (bool?)((GetKeyState(VirtualCapsLock) & 1) != 0) : null) + "}";
            if (line == lastPublished) return;
            lastPublished = line;
            Send(line);
        }

        private static void Send(string line)
        {
            Console.WriteLine(line);
            Console.Out.Flush();
        }

        public void Dispose()
        {
            if (lockTimer != null) lockTimer.Dispose();
            if (Handle == IntPtr.Zero || registrations == null) return;
            for (int i = 0; i < registrations.Length; i++)
            {
                registrations[i].Flags = Remove;
                registrations[i].Window = IntPtr.Zero;
            }
            RegisterRawInputDevices(registrations, (uint)registrations.Length, (uint)Marshal.SizeOf(typeof(Registration)));
            DestroyHandle();
        }
    }

    public static void Run() { RunObserver(false); }
    public static void RunTravel() { RunObserver(true); }

    private static void RunObserver(bool travel)
    {
        // A closed pipe also terminates the observer if its UI process exits unexpectedly.
        var lifetime = new Thread(() => { try { Console.In.Read(); } finally { Environment.Exit(0); } });
        lifetime.IsBackground = true;
        lifetime.Start();
        using (var observer = new Observer(travel))
        {
            observer.Start();
            Application.Run();
        }
    }

    [DllImport("user32.dll", SetLastError = true)]
    private static extern bool RegisterRawInputDevices(Registration[] devices, uint count, uint size);
    [DllImport("user32.dll", SetLastError = true)]
    private static extern uint GetRawInputDeviceList([Out] Device[] devices, ref uint count, uint size);
    [DllImport("user32.dll", SetLastError = true)]
    private static extern uint GetRawInputData(IntPtr handle, uint command, [Out] byte[] data, ref uint size, uint headerSize);
    [DllImport("user32.dll")]
    private static extern short GetKeyState(int virtualKey);
    [DllImport("user32.dll", SetLastError = true, ExactSpelling = true)]
    private static extern uint GetRawInputDeviceInfoW(IntPtr device, uint command, [In, Out] byte[] data, ref uint size);
}
