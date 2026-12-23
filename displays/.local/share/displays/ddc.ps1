# Sets the monitor's input source over DDC/CI. Dot-sourced by display-mac.ps1 and display-pc.ps1.
# Windows only reaches a monitor this way while it is active, so call it before disabling one and
# after enabling one.
if (-not ('DdcInput' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class DdcInput {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct PHYSICAL_MONITOR { public IntPtr h; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string desc; }
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct MONITORINFOEX { public int cb; public int l, t, r, b, wl, wt, wr, wb; public uint flags;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dev; }
    delegate bool EnumProc(IntPtr hMon, IntPtr hdc, IntPtr rc, IntPtr data);
    [DllImport("user32.dll")] static extern bool EnumDisplayMonitors(IntPtr hdc, IntPtr clip, EnumProc cb, IntPtr data);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool GetMonitorInfo(IntPtr hMon, ref MONITORINFOEX mi);
    [DllImport("dxva2.dll")] static extern bool GetNumberOfPhysicalMonitorsFromHMONITOR(IntPtr hMon, out uint n);
    [DllImport("dxva2.dll")] static extern bool GetPhysicalMonitorsFromHMONITOR(IntPtr hMon, uint n, [Out] PHYSICAL_MONITOR[] arr);
    [DllImport("dxva2.dll")] static extern bool SetVCPFeature(IntPtr h, byte code, uint value);
    [DllImport("dxva2.dll")] static extern bool DestroyPhysicalMonitor(IntPtr h);

    // Sets VCP `code` on the monitor Windows calls `gdiName` (\\.\DISPLAYn). False if no such
    // monitor answered or the write failed.
    public static bool Set(string gdiName, byte code, uint value) {
        bool done = false;
        EnumDisplayMonitors(IntPtr.Zero, IntPtr.Zero, (hMon, hdc, rc, d) => {
            var mi = new MONITORINFOEX(); mi.cb = Marshal.SizeOf(mi);
            if (!GetMonitorInfo(hMon, ref mi) || mi.dev != gdiName) return true;
            uint n;
            if (!GetNumberOfPhysicalMonitorsFromHMONITOR(hMon, out n) || n == 0) return false;
            var arr = new PHYSICAL_MONITOR[n];
            if (!GetPhysicalMonitorsFromHMONITOR(hMon, n, arr)) return false;
            done = SetVCPFeature(arr[0].h, code, value);
            foreach (var p in arr) DestroyPhysicalMonitor(p.h);
            return false;
        }, IntPtr.Zero);
        return done;
    }
}
'@
}

# MCCS input source codes (VCP 0x60) on the PG27UCDM, which lists 0F 11 12 1A.
$PcInput = 0x0F   # DisplayPort, the PC
$MacInput = 0x1A  # USB-C, the Mac

function Set-MonitorInput([string]$GdiName, [uint32]$Value) {
    [DdcInput]::Set($GdiName, 0x60, $Value)
}
