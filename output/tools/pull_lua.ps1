param([string]$Asset, [string]$Out)
$z = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'zmcp.ps1'
$r = & $z -Tool gameframework.read_lua_script -ArgsJson ('{"luaScriptPath":"' + $Asset + '"}') -TimeoutSec 90
$o = $r.Substring($r.IndexOf('{')) | ConvertFrom-Json
if (-not $o.contentHash) { "read failed"; exit 1 }
[IO.File]::WriteAllText($Out, $o.text, (New-Object Text.UTF8Encoding($false))); "pulled lines=$($o.lineCount)"
