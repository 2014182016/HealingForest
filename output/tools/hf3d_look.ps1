# One hands-free look at the 3D camp: puts a test marker under CR_Client (FM_Demo_single ...), saves, starts a play
# test built from the saved Scene, captures the Game view at the given seconds, prints the matching log lines, stops,
# takes the marker away again and saves.
# Usage: hf3d_look.ps1 -Marker FM_Demo_single -Name look_single -At 25,45 [-Log FM_]
param([string]$Marker = 'FM_Demo_single', [string]$Name = 'look', [string]$At = '25', [string]$Log = '[FM', [string]$Crop = '314,240,1042,588', [int]$Clients = 0, [int]$Lines = 60, [string]$Burst = '')
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $here 'zcall.ps1')
$repo = (Resolve-Path "$here\..\..").Path
Add-Type -AssemblyName System.Drawing
if ($Marker -eq 'none') { $Marker = '' }   # -Marker none: no marker (the main screen); leaves the built bundle clean
$times = @($At.Split(',') | ForEach-Object { [int]$_ }); $box = @($Crop.Split(',') | ForEach-Object { [int]$_ })
$st = Z 'editor.get_play_state'; if ($st.isPlaying) { [void](Z 'editor.stop'); Start-Sleep 5 }
$old = if ($Marker) { Find-Entity $Marker }; if ($old) { [void](Z 'gameframework.delete_entity' @{ instanceId = $old }) }
$mk = $null
if ($Marker) { $cr = Find-Entity 'CR_Client'; $mk = Z 'gameframework.create_entity' @{ name = $Marker; kind = 'world'; parentInstanceId = $cr } }
[void](Z 'scene.save'); [void](Z 'console.clear_logs')
[void](Z 'editor.play_test' @{ launcherCount = $Clients } 300)
for ($i = 0; $i -lt 120; $i++) { $s = Z 'editor.get_play_state'; if ($s.isPlaying) { break }; Start-Sleep 2 }
$start = Get-Date; $n = 0
# -Burst '41-50,77-84': between these seconds a small picture every .1 s (to see a movement), before the pictures of -At
if ($Burst) { $k = 0
    foreach ($span in $Burst.Split(',')) { $k++; $ab = $span.Split('-'); $wait = [double]$ab[0] - 2 - ((Get-Date) - $start).TotalSeconds; if ($wait -gt 0) { Start-Sleep -Milliseconds ([int]($wait * 1000)) }
        $tmp = "output\screens\${Name}_front.png"; & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $here 'capture_unity.ps1') -Out $tmp -Wait 1 2>$null | Out-Null; Remove-Item (Join-Path $repo $tmp) -ErrorAction SilentlyContinue
        $q = Get-Process Unity | Where-Object { $_.MainWindowTitle } | Select-Object -First 1; if (-not ('BurstRect' -as [type])) { Add-Type 'using System; using System.Runtime.InteropServices; public static class BurstRect { public struct R { public int L, T, Rt, B; } [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r); [DllImport("user32.dll")] public static extern bool SetProcessDPIAware(); }'; [void][BurstRect]::SetProcessDPIAware() }
        $wr = New-Object BurstRect+R; [void][BurstRect]::GetWindowRect($q.MainWindowHandle, [ref]$wr); $big = New-Object Drawing.Bitmap $box[2], $box[3]; $bg = [Drawing.Graphics]::FromImage($big); $i = 0; $next = ((Get-Date) - $start).TotalSeconds
        while (((Get-Date) - $start).TotalSeconds -lt [double]$ab[1]) { $i++; $bg.CopyFromScreen($wr.L + $box[0], $wr.T + $box[1], 0, 0, $big.Size); $big.Save((Join-Path $repo ("output\screens\${Name}_b{0}_{1:00}.jpg" -f $k, $i)), [Drawing.Imaging.ImageFormat]::Jpeg)
            $next += .1; $w = $next - ((Get-Date) - $start).TotalSeconds; if ($w -gt 0) { Start-Sleep -Milliseconds ([int]($w * 1000)) } else { $next = ((Get-Date) - $start).TotalSeconds } }
        $bg.Dispose(); $big.Dispose(); "burst ${k}: $i pictures" } }
foreach ($sec in $times) {
    $n++
    $wait = $sec - ((Get-Date) - $start).TotalSeconds; if ($wait -gt 0) { Start-Sleep -Milliseconds ([int]($wait * 1000)) }
    $out = "output\screens\${Name}_$n.png"; $full = Join-Path $repo $out
    Remove-Item $full -ErrorAction SilentlyContinue
    foreach ($try in 1..3) { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $here 'capture_unity.ps1') -Out $out -Wait 1 2>$null | Out-Null; if (Test-Path $full) { break }; Start-Sleep 1 }
    if (Test-Path $full) {
        $b = [Drawing.Bitmap]::FromFile($full); $r = New-Object Drawing.Rectangle $box[0], $box[1], ([Math]::Min($box[2], $b.Width - $box[0])), ([Math]::Min($box[3], $b.Height - $box[1]))
        $c = $b.Clone($r, $b.PixelFormat); $b.Dispose(); $c.Save($full); $c.Dispose(); "saved $out"
    } else { "capture failed $out" }
}
$logs = Z 'console.get_logs' @{ limit = $Lines; minLevel = 'Log'; includeStackTrace = $false; contains = $Log }
if ($logs) { $l = @($logs.logs); for ($i = $l.Count - 1; $i -ge 0; $i--) { ($l[$i].message -replace '<[^>]*>', '' -replace 'VLog.Creator : \[Lua Script\]', '') } }
$err = Z 'console.get_logs' @{ limit = 8; minLevel = 'Error'; includeStackTrace = $false }
if ($err -and $err.count -gt 0) { 'ERRORS: ' + (($err.logs | ForEach-Object { $_.message.Substring(0, [Math]::Min(300, $_.message.Length)) }) -join ' | ') } else { 'errors: 0' }
[void](Z 'editor.stop'); Start-Sleep 5
if ($Marker) { $id = Find-Entity $Marker; if ($id) { [void](Z 'gameframework.delete_entity' @{ instanceId = $id }) }; [void](Z 'scene.save') }
'done'
