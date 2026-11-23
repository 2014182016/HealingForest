# Saves the Scene, starts Editor Test Play, captures the Game view at the given seconds, prints matching log lines and
# stops. Uses the Editor MCP through zmcp.ps1 (see memory "editor-mcp-direct-client").
# Usage: play_capture.ps1 -Name hf3d_camp -At 12,20 [-Log "[FM"] [-Crop 314,240,1042,588]
param([string]$Name = 'play', [string]$At = '12', [string]$Log = '[FM', [string]$Crop = '314,240,1042,588', [switch]$KeepPlaying)
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$z = Join-Path $here 'zmcp.ps1'; $cap = Join-Path $here 'capture_unity.ps1'
$repo = (Resolve-Path "$here\..\..").Path
Add-Type -AssemblyName System.Drawing
# with -File a list arrives as one string ("25,50,80")
$times = @($At.Split(',') | ForEach-Object { [int]$_ }); $box = @($Crop.Split(',') | ForEach-Object { [int]$_ })
$st = & $z -Tool editor.get_play_state
if ($st -match '"isPlaying":true') { & $z -Tool editor.stop | Out-Null; Start-Sleep 4 }
& $z -Tool scene.save | Out-Null
if ((& $z -Tool scene.get_dirty_state) -notmatch '"isDirty":false') { 'scene still dirty - not playing'; exit 1 }
& $z -Tool console.clear_logs | Out-Null
& $z -Tool editor.play | Out-Null
$start = Get-Date; $n = 0
foreach ($sec in $times) {
    $n++
    $wait = $sec - ((Get-Date) - $start).TotalSeconds; if ($wait -gt 0) { Start-Sleep -Milliseconds ([int]($wait * 1000)) }
    $out = "output\screens\${Name}_$n.png"; $full = Join-Path $repo $out
    Remove-Item $full -ErrorAction SilentlyContinue
    foreach ($try in 1..3) { & powershell -NoProfile -File $cap -Out $out -Wait 1 2>$null | Out-Null; if (Test-Path $full) { break }; Start-Sleep 1 }
    if (Test-Path $full) {
        $b = [Drawing.Bitmap]::FromFile($full); $r = New-Object Drawing.Rectangle $box[0], $box[1], ([Math]::Min($box[2], $b.Width - $box[0])), ([Math]::Min($box[3], $b.Height - $box[1]))
        $c = $b.Clone($r, $b.PixelFormat); $b.Dispose(); $c.Save($full); $c.Dispose(); "saved $out"
    } else { "capture failed $out" }
}
$logs = & $z -Tool console.get_logs -ArgsJson ('{"limit":60,"minLevel":"Log","includeStackTrace":false,"contains":' + ($Log | ConvertTo-Json) + '}')
$m = [regex]::Matches($logs, '"message":"((?:[^"\\]|\\.)*)"'); for ($i = $m.Count - 1; $i -ge 0; $i--) { ($m[$i].Groups[1].Value -replace '\\u003c[^\\]*\\u003e', '' -replace 'VLog.Creator : \[Lua Script\]', '') }
$err = & $z -Tool console.get_logs -ArgsJson '{"limit":8,"minLevel":"Error","includeStackTrace":false}'
if ($err -notmatch '"count":0') { 'ERRORS: ' + $err.Substring(0, [Math]::Min(1500, $err.Length)) } else { 'errors: 0' }
if (-not $KeepPlaying) { & $z -Tool editor.stop | Out-Null }
