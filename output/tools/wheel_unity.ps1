# Turns the real mouse wheel over the Unity Game view (to check wheel zoom hands-free): waits until the Editor plays,
# then after -After seconds puts the cursor on the middle of the Game view and sends -Notches wheel steps (+ = forward).
param([int]$After = 10, [int]$Notches = 3, [string]$Click = "", [switch]$NoWait, [string]$RDrag = "", [string]$Crop = '314,240,1042,588')
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $here 'zcall.ps1')
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class Wh { [StructLayout(LayoutKind.Sequential)] public struct R { public int l, t, r, b; }
  [DllImport("user32")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32")] public static extern void mouse_event(uint f, uint x, uint y, int d, UIntPtr e);
  [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr h); }
'@
if (-not $NoWait) { for ($i = 0; $i -lt 150; $i++) { $s = Z 'editor.get_play_state'; if ($s.isPlaying) { break }; Start-Sleep 2 } }
Start-Sleep $After
$p = Get-Process Unity -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
if (-not $p) { 'no Unity window'; exit 1 }
$r = New-Object Wh+R; [void][Wh]::GetWindowRect($p.MainWindowHandle, [ref]$r); $b = @($Crop.Split(',') | ForEach-Object { [int]$_ })
[void][Wh]::SetForegroundWindow($p.MainWindowHandle); Start-Sleep -Milliseconds 300
[void][Wh]::SetCursorPos($r.l + $b[0] + [int]($b[2] / 2), $r.t + $b[1] + [int]($b[3] / 2)); Start-Sleep -Milliseconds 300
if ($RDrag) { $c = @(($RDrag -split "[^0-9]+") | ForEach-Object { [int]$_ }); $ox = $r.l + $b[0]; $oy = $r.t + $b[1]; [void][Wh]::SetCursorPos($ox + $c[0], $oy + $c[1]); Start-Sleep -Milliseconds 300; [Wh]::mouse_event(8, 0, 0, 0, [UIntPtr]::Zero); for ($i = 1; $i -le 20; $i++) { [void][Wh]::SetCursorPos($ox + $c[0] + [int](($c[2] - $c[0]) * $i / 20), $oy + $c[1] + [int](($c[3] - $c[1]) * $i / 20)); [Wh]::mouse_event(1, 1, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 40 }; [Wh]::mouse_event(16, 0, 0, 0, [UIntPtr]::Zero); "right drag $RDrag"; exit 0 }
if ($Click) { $c = @(($Click -split "[^0-9]+") | ForEach-Object { [int]$_ }); [void][Wh]::SetCursorPos($r.l + $b[0] + $c[0], $r.t + $b[1] + $c[1]); Start-Sleep -Milliseconds 300; [Wh]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 120; [Wh]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero); "clicked $Click"; exit 0 }
$step = if ($Notches -ge 0) { 120 } else { -120 }
for ($i = 0; $i -lt [Math]::Abs($Notches); $i++) { [Wh]::mouse_event(0x0800, 0, 0, $step, [UIntPtr]::Zero); Start-Sleep -Milliseconds 150 }
"wheel sent $Notches at $($r.l + $b[0] + [int]($b[2] / 2)),$($r.t + $b[1] + [int]($b[3] / 2))"
