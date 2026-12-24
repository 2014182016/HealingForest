# One hands-free look at the 3D camp: puts a test marker under CR_Client (FM_Demo_single ...), saves, starts a play
# test built from the saved Scene, captures the Game view at the given seconds, prints the matching log lines, stops,
# takes the marker away again and saves.
# Usage: hf3d_look.ps1 -Marker FM_Demo_single -Name look_single -At 25,45 [-Log FM_]
param([string]$Marker = 'FM_Demo_single', [string]$Name = 'look', [string]$At = '25', [string]$Log = '[FM', [string]$Crop = '314,240,1042,588', [int]$Clients = 0, [int]$Lines = 60)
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
