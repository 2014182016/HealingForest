# Helpers round zmcp.ps1 for scripts: dot-source this file.
#   Z 'tool.name' @{ arg = value }   -> the tool's structured result as an object ($null and a printed line on an error)
#   Find-Entity 'Name'               -> instance id of the first Scene Entity of that name (or $null)
#   Unity-Front                      -> a real focus switch to the Editor (it imports files written from outside), waits for the import
$script:zmcp = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'zmcp.ps1'
function Z([string]$tool, $a = @{}, [int]$timeout = 120) {
    $f = [IO.Path]::GetTempFileName()
    [IO.File]::WriteAllText($f, ($a | ConvertTo-Json -Depth 12 -Compress), (New-Object Text.UTF8Encoding($false)))
    $out = (& powershell -NoProfile -ExecutionPolicy Bypass -File $script:zmcp -Tool $tool -ArgsFile $f -TimeoutSec $timeout) -join "`n"
    Remove-Item $f -ErrorAction SilentlyContinue
    $p = "[$tool] "
    if ($out.StartsWith($p) -and -not $out.StartsWith($p + 'isError=')) { try { return ($out.Substring($p.Length) | ConvertFrom-Json) } catch { } }
    Write-Host "!! $out"; return $null
}
function Find-Entity([string]$name) { $r = Z 'gameframework.find_entity' @{ name = $name }; if ($r -and $r.entities.Count) { return $r.entities[0].instanceId }; return $null }
function Unity-Front([int]$wait = 4) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path (Split-Path -Parent $script:zmcp) 'capture_unity.ps1') -Out 'output/screens/_focus.png' -Wait $wait | Out-Null
    for ($i = 0; $i -lt 90; $i++) { $s = Z 'editor.get_play_state'; if ($s -and -not $s.isUpdating -and -not $s.isCompiling) { return }; Start-Sleep -Seconds 2 }
}
