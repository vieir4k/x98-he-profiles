using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text.RegularExpressions;
using Microsoft.Win32.SafeHandles;

namespace X98ReadOnly
{
    public static class Capture
    {
        private const int Budget = 319;
        private const int SnapBudget = 13;
        private static readonly int[] Columns = { 7, 0, 1, 2, 3, 6, 9, 251, 252 };
        private static readonly Regex TargetPath = new Regex(@"(?i)#vid_3151&pid_5029(?:[&#])");

        [StructLayout(LayoutKind.Sequential)]
        private struct Attributes
        {
            internal uint Size;
            internal ushort Vendor, Product, Revision;
        }

        [StructLayout(LayoutKind.Sequential)]
        private struct Caps
        {
            internal ushort Usage, UsagePage, Input, Output, Feature;
            [MarshalAs(UnmanagedType.ByValArray, SizeConst = 17)] internal ushort[] Reserved;
            internal ushort LinkNodes, InputButton, InputValue, InputIndex, OutputButton, OutputValue,
                OutputIndex, FeatureButton, FeatureValue, FeatureIndex;
        }

        private sealed class Query
        {
            internal readonly string Key;
            internal readonly byte Command, First, Marker, Page, Layer;

            internal Query(string key, byte command, byte first = 0, byte marker = 0, byte page = 0, byte layer = 0)
            {
                Key = key;
                Command = command;
                First = first;
                Marker = marker;
                Page = page;
                Layer = layer;
            }

            internal byte[] MakeReport()
            {
                var report = new byte[65];
                report[1] = Command;
                report[2] = First;
                report[3] = Marker;
                report[4] = Page;
                report[5] = Layer;
                report[8] = unchecked((byte)(255 - Command - First - Marker - Page - Layer));
                return report;
            }
        }

        private static List<Query> Plan()
        {
            var identity = new Query("identity", 143);
            var active = new Query("active", 132, 255);
            var lighting = new Query("lighting", 135);
            var pages = new List<Query>();
            for (byte slot = 0; slot < 4; slot++)
                for (byte layer = 0; layer < 4; layer++)
                    for (byte page = 0; page < 8; page++)
                        pages.Add(new Query("map:" + slot + ":" + layer + ":" + page, 138, slot, 255, page, layer));
            foreach (byte column in Columns)
            {
                int count = PageCount(column);
                for (byte page = 0; page < count; page++)
                    pages.Add(new Query("he:" + column + ":" + page, 229, column, 1, page));
            }
            var plan = new List<Query> { identity, identity, active };
            plan.AddRange(pages);
            plan.Add(lighting);
            plan.Add(active);
            pages.Reverse();
            plan.AddRange(pages);
            plan.Add(lighting);
            plan.Add(active);
            return plan;
        }

        private static List<Query> SnapPlan()
        {
            var identity = new Query("identity", 143);
            var active = new Query("active", 132, 255);
            var pages = new List<Query>();
            foreach (byte column in new byte[] { 7, 9 })
                for (byte page = 0; page < 2; page++)
                    pages.Add(new Query("he:" + column + ":" + page, 229, column, 1, page));
            var plan = new List<Query> { identity, identity, active };
            plan.AddRange(pages);
            plan.Add(active);
            pages.Reverse();
            plan.AddRange(pages);
            plan.Add(active);
            return plan;
        }

        private static object Read(Func<byte[], byte[]> exchange, string source, bool snapSupplement = false)
        {
            int limit = snapSupplement ? SnapBudget : Budget;
            int expectedPages = snapSupplement ? 6 : 159;
            var pages = new Dictionary<string, byte[]>();
            int count = 0;
            foreach (Query query in snapSupplement ? SnapPlan() : Plan())
            {
                if (++count > limit) throw new InvalidOperationException("Limite de consultas atingido.");
                byte[] request = query.MakeReport();
                byte[] reply = exchange(request);
                if (reply == null || reply.Length != 65 || reply[0] != 0 || reply.SequenceEqual(request))
                    throw new InvalidOperationException("Resposta ausente, inválida ou eco em " + query.Key + ".");
                if (query.Command == 143 && (reply[1] != 143 || BitConverter.ToUInt32(reply, 2) != 2964 ||
                    BitConverter.ToUInt16(reply, 8) != 0x0502))
                    throw new InvalidOperationException("Modelo ou firmware USB diferente.");
                if (query.Command == 132 && (reply[1] != 132 || reply[2] > 3))
                    throw new InvalidOperationException("Slot ativo não confirmado.");
                if (query.Command == 135 && (reply[1] != 135 || reply[2] > 25))
                    throw new InvalidOperationException("Efeito RGB desconhecido.");

                // Only documented payload bytes are stable for identity, active slot and RGB.
                int length = query.Command == 143 ? 9 : query.Command == 132 ? 2 : query.Command == 135 ? 8 : 64;
                var payload = new byte[64];
                Buffer.BlockCopy(reply, 1, payload, 0, length);
                byte[] previous;
                if (pages.TryGetValue(query.Key, out previous) && !previous.SequenceEqual(payload))
                    throw new InvalidOperationException("Resposta divergiu entre as leituras em " + query.Key + ".");
                pages[query.Key] = payload;
            }
            if (count != limit || pages.Count != expectedPages) throw new InvalidOperationException("Captura incompleta.");
            return new {
                schema = 1,
                source = source,
                requests = count,
                pages = pages.ToDictionary(pair => pair.Key, pair => BitConverter.ToString(pair.Value).Replace("-", ""))
            };
        }

        private static byte[] Fixture(byte[] request)
        {
            var reply = new byte[65];
            switch (request[1])
            {
                case 143:
                    reply[1] = 143; reply[2] = 148; reply[3] = 11; reply[8] = 2; reply[9] = 5;
                    break;
                case 132:
                    reply[1] = 132;
                    break;
                case 135:
                    reply[1] = 135; reply[2] = 4; reply[3] = 1; reply[4] = 4;
                    break;
                case 229:
                    if (request[2] == 7 && request[4] == 0) reply[1] = 135;
                    if (request[2] == 0 || request[2] == 1 || request[2] == 2 || request[2] == 3)
                        for (int offset = 1; offset < 65; offset += 2) reply[offset] = 20;
                    break;
            }
            return reply;
        }

        public static object Test()
        {
            var sizes = new Dictionary<int, int> { { 143, 2 }, { 132, 3 }, { 135, 2 }, { 138, 256 }, { 229, 56 } };
            var plan = Plan();
            if (plan.Count != Budget || plan.Any(query => !sizes.ContainsKey(query.Command)) ||
                sizes.Any(pair => plan.Count(query => query.Command == pair.Key) != pair.Value))
                throw new InvalidOperationException("Plano HID não esperado.");
            foreach (Query query in plan)
            {
                var packet = query.MakeReport();
                if (packet[0] != 0 || (packet.Skip(1).Take(8).Sum(value => (int)value) & 255) != 255 ||
                    packet.Skip(9).Any(value => value != 0))
                    throw new InvalidOperationException("Campo inesperado no relatório HID.");
                if (query.Command == 132 && query.First != 255)
                    throw new InvalidOperationException("Marcador de leitura do slot ausente.");
                if (query.Command == 138 && (query.First > 3 || query.Marker != 255 || query.Page > 7 || query.Layer > 3))
                    throw new InvalidOperationException("Endereço de leitura do mapeamento incorreto.");
                if (query.Command == 229 && (!Columns.Contains(query.First) || query.Marker != 1 ||
                    query.Page >= PageCount(query.First)))
                    throw new InvalidOperationException("Endereço de leitura magnética incorreto.");
            }
            var good = Read(Fixture, "synthetic");
            var snap = SnapPlan();
            if (snap.Count != SnapBudget || snap.Count(query => query.Command == 143) != 2 ||
                snap.Count(query => query.Command == 132) != 3 ||
                snap.Count(query => query.Command == 229 && (query.First == 7 || query.First == 9) &&
                    query.Marker == 1 && query.Page < 2) != 8)
                throw new InvalidOperationException("Plano suplementar de Snap Tap inesperado.");
            Read(Fixture, "synthetic", true);
            foreach (int fault in new[] { 1, 3, 4, Budget - 1 })
            {
                int count = 0;
                try
                {
                    Read(request => {
                        var reply = Fixture(request);
                        if (++count != fault) return reply;
                        if (fault == 4) return request;
                        reply[1] = 0;
                        return reply;
                    }, "synthetic");
                }
                catch (InvalidOperationException) { continue; }
                throw new InvalidOperationException("Uma falha simulada passou pelo coletor.");
            }
            return good;
        }

        public static object ReadPhysical(bool snapSupplement, Func<int, bool> desktopIsContained = null)
        {
            EnsureOemContained(desktopIsContained);
            Guid guid;
            HidD_GetHidGuid(out guid);
            uint length;
            if (CM_Get_Device_Interface_List_SizeW(out length, ref guid, null, 0) != 0 || length < 2 || length > 1048576)
                throw new InvalidOperationException("Falha ao enumerar interfaces HID.");
            var list = new char[length];
            if (CM_Get_Device_Interface_ListW(ref guid, null, list, length, 0) != 0)
                throw new InvalidOperationException("O conjunto de interfaces HID mudou.");
            string target = null;
            foreach (string path in new string(list).Split(new[] { '\0' }, StringSplitOptions.RemoveEmptyEntries))
            {
                if (!TargetPath.IsMatch(path)) continue;
                using (var handle = CreateFileW(path, 0, 3, IntPtr.Zero, 3, 0, IntPtr.Zero))
                {
                    if (!IsTarget(handle)) continue;
                    if (target != null) throw new InvalidOperationException("Mais de uma coleção de diagnóstico idêntica.");
                    target = path;
                }
            }
            if (target == null) throw new InvalidOperationException("Coleção de diagnóstico do X98 HE indisponível.");
            using (var handle = CreateFileW(target, 0xC0000000, 0, IntPtr.Zero, 3, 0, IntPtr.Zero))
            {
                if (!IsTarget(handle)) throw new InvalidOperationException("A coleção exclusiva mudou.");
                return Read(packet =>
                {
                    EnsureOemContained(desktopIsContained);
                    System.Threading.Thread.Sleep(10);
                    if (!HidD_SetFeature(handle, packet, 65)) throw new InvalidOperationException("Falha ao enviar consulta.");
                    System.Threading.Thread.Sleep(30);
                    var reply = new byte[65];
                    if (!HidD_GetFeature(handle, reply, 65)) throw new InvalidOperationException("Resposta HID indisponível.");
                    return reply;
                }, "physical", snapSupplement);
            }
        }

        private static void EnsureOemContained(Func<int, bool> desktopIsContained)
        {
            bool desktopSeen = false;
            foreach (var process in Process.GetProcesses())
            {
                using (process)
                {
                    string name = process.ProcessName;
                    if (name.StartsWith("iot_driver", StringComparison.OrdinalIgnoreCase))
                        throw new InvalidOperationException("O auxiliar OEM está aberto. Captura cancelada.");
                    if (!name.Equals("Attack Shark Driver v4", StringComparison.OrdinalIgnoreCase)) continue;
                    if (desktopIsContained == null || !desktopIsContained(process.Id))
                        throw new InvalidOperationException("O desktop OEM está fora da sessão protegida.");
                    desktopSeen = true;
                }
            }
            if (desktopIsContained != null && !desktopSeen)
                throw new InvalidOperationException("O desktop protegido foi fechado.");
        }

        private static int PageCount(int column)
        {
            return column == 7 || column == 9 || column >= 251 ? 2 : 4;
        }

        private static bool IsTarget(SafeFileHandle handle)
        {
            var attrs = new Attributes { Size = (uint)Marshal.SizeOf(typeof(Attributes)) };
            IntPtr data;
            if (handle.IsInvalid || !HidD_GetAttributes(handle, ref attrs) || attrs.Vendor != 0x3151 ||
                attrs.Product != 0x5029 || attrs.Revision != 0x0502 || !HidD_GetPreparsedData(handle, out data)) return false;
            try
            {
                Caps caps;
                return HidP_GetCaps(data, out caps) == 0x00110000 && caps.UsagePage == 0xffff &&
                    caps.Usage == 2 && caps.Feature == 65;
            }
            finally { HidD_FreePreparsedData(data); }
        }

        [DllImport("hid.dll")] private static extern void HidD_GetHidGuid(out Guid guid);
        [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode)]
        private static extern uint CM_Get_Device_Interface_List_SizeW(out uint length, ref Guid guid, string instance, uint flags);
        [DllImport("cfgmgr32.dll", CharSet = CharSet.Unicode)]
        private static extern uint CM_Get_Device_Interface_ListW(ref Guid guid, string instance, [Out] char[] buffer, uint length, uint flags);
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
        private static extern SafeFileHandle CreateFileW(string path, uint access, uint share, IntPtr security, uint disposition, uint flags, IntPtr template);
        [DllImport("hid.dll")]
        [return: MarshalAs(UnmanagedType.U1)]
        private static extern bool HidD_GetAttributes(SafeFileHandle handle, ref Attributes attributes);
        [DllImport("hid.dll")]
        [return: MarshalAs(UnmanagedType.U1)]
        private static extern bool HidD_GetPreparsedData(SafeFileHandle handle, out IntPtr data);
        [DllImport("hid.dll")] private static extern int HidP_GetCaps(IntPtr data, out Caps caps);
        [DllImport("hid.dll")]
        [return: MarshalAs(UnmanagedType.U1)]
        private static extern bool HidD_FreePreparsedData(IntPtr data);
        [DllImport("hid.dll")]
        [return: MarshalAs(UnmanagedType.U1)]
        private static extern bool HidD_SetFeature(SafeFileHandle handle, byte[] report, int length);
        [DllImport("hid.dll")]
        [return: MarshalAs(UnmanagedType.U1)]
        private static extern bool HidD_GetFeature(SafeFileHandle handle, [In, Out] byte[] report, int length);
    }
}
