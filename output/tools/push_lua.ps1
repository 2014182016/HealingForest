param([string]$File, [string]$Asset)
$z = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'zmcp.ps1'
$r = & $z -Tool gameframework.read_lua_script -ArgsJson ('{"luaScriptPath":"' + $Asset + '"}')
$hash = [regex]::Match($r, '"contentHash":"([0-9a-f]{64})"').Groups[1].Value
if (-not $hash) { "read failed: $($r.Substring(0,[Math]::Min(200,$r.Length)))"; exit 1 }
$tmp = [IO.Path]::GetTempFileName()
[IO.File]::WriteAllText($tmp, (@{ luaScriptPath = $Asset; text = [IO.File]::ReadAllText($File); expectedContentHash = $hash } | ConvertTo-Json -Compress), (New-Object Text.UTF8Encoding($false)))
$w = & $z -Tool gameframework.write_lua_script -ArgsFile $tmp -TimeoutSec 120; Remove-Item $tmp
if ($w -notmatch '"contentHash"') { "write failed: $($w.Substring(0,[Math]::Min(300,$w.Length)))"; exit 1 }
foreach ($try in 1..3) { $c = & $z -Tool lua.check_syntax -ArgsJson ('{"path":"' + $Asset + '"}') -TimeoutSec 120; if ($c -match '"isValid":(true|false)') { break } }
$errs = [regex]::Matches($c, '\{"line":(\d+),"column":\d+,"message":"([^"]*)","severity":"error"')
"written lines=" + [regex]::Match($w, '"lineCount":(\d+)').Groups[1].Value + " valid=" + [regex]::Match($c, '"isValid":(true|false)').Groups[1].Value + " status=" + [regex]::Match($c, '"status":"(\w+)"').Groups[1].Value
$errs | ForEach-Object { "  line $($_.Groups[1].Value): $($_.Groups[2].Value)" } | Select-Object -First 10
