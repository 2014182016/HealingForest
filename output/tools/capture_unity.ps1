# Saves a picture of the Unity editor window only (the editor MCP has no screenshot tool).
# Usage: powershell -File output/tools/capture_unity.ps1 -Out output/screens/name.png [-Wait 10]
param([string]$Out = 'output/screens/unity.png', [int]$Wait = 3)
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class WinRect { [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h); [DllImport("user32.dll")] public static extern IntPtr FindWindow(string c, string t);
  [DllImport("user32.dll")] public static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  // a real focus change (tray, then the window): only this makes Unity import files written from outside
  public static void Front(IntPtr h) { IntPtr tray = FindWindow("Shell_TrayWnd", null); keybd_event(0x12, 0, 0, UIntPtr.Zero); SetForegroundWindow(tray); keybd_event(0x12, 0, 2, UIntPtr.Zero); System.Threading.Thread.Sleep(400);
    keybd_event(0x12, 0, 0, UIntPtr.Zero); SetForegroundWindow(h); keybd_event(0x12, 0, 2, UIntPtr.Zero); } }
'@
[void][WinRect]::SetProcessDPIAware()
$unity = Get-Process Unity -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle } | Select-Object -First 1
if (-not $unity) { 'no unity window'; exit 1 }
# A minimized window has no picture: restore it first (9 = SW_RESTORE).
if ([WinRect]::IsIconic($unity.MainWindowHandle)) { [void][WinRect]::ShowWindow($unity.MainWindowHandle, 9) }
[WinRect]::Front($unity.MainWindowHandle); Start-Sleep -Seconds $Wait
$rect = New-Object WinRect+RECT; [void][WinRect]::GetWindowRect($unity.MainWindowHandle, [ref]$rect)
$bmp = New-Object System.Drawing.Bitmap ($rect.R - $rect.L), ($rect.B - $rect.T)
$gfx = [System.Drawing.Graphics]::FromImage($bmp); $gfx.CopyFromScreen($rect.L, $rect.T, 0, 0, $bmp.Size); $gfx.Dispose()
$full = [IO.Path]::GetFullPath((Join-Path (Get-Location) $Out)); $bmp.Save($full, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
"saved $full"
