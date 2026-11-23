# Minimal stdio MCP client for zammy-editor-mcp.exe.
# Usage: zmcp.ps1 -List                      -> tool names (+ -Schema name to print one input schema)
#        zmcp.ps1 -Tool name -ArgsJson '{..}' -> call one tool, print result JSON
#        zmcp.ps1 -ArgsFile path              -> arguments JSON read from a UTF-8 file
param([switch]$List, [string]$Schema, [string]$Tool, [string]$ArgsJson = '{}', [string]$ArgsFile, [int]$TimeoutSec = 120)
$exe = 'C:\Users\user\Documents\GitHub\HealingForest\.doumi\tools\editor-mcp\win-x64\zammy-editor-mcp.exe'
if ($ArgsFile) { $ArgsJson = [IO.File]::ReadAllText($ArgsFile, [Text.Encoding]::UTF8) }
$psi = New-Object Diagnostics.ProcessStartInfo
$psi.FileName = $exe; $psi.WorkingDirectory = 'C:\Users\user\Documents\GitHub\HealingForest'
$psi.RedirectStandardInput = $true; $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true
$psi.UseShellExecute = $false; $psi.CreateNoWindow = $true
$psi.StandardOutputEncoding = [Text.Encoding]::UTF8
$proc = [Diagnostics.Process]::Start($psi)
$utf8 = New-Object Text.UTF8Encoding($false)
$stdin = New-Object IO.StreamWriter($proc.StandardInput.BaseStream, $utf8); $stdin.NewLine = "`n"; $stdin.AutoFlush = $true
function Send-Line([string]$s) { $stdin.WriteLine($s) }
function Read-Reply([int]$id) {
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $deadline) {
        $task = $proc.StandardOutput.ReadLineAsync()
        if (-not $task.Wait([int](($deadline - (Get-Date)).TotalMilliseconds + 1))) { break }
        $line = $task.Result
        if ($null -eq $line) { break }
        if ($line -match ('"id"\s*:\s*' + $id + '\b')) { return $line }
    }
    return $null
}
try {
    Send-Line '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2026-06-18","capabilities":{},"clientInfo":{"name":"zmcp","version":"1"}}}'
    $init = Read-Reply 1
    if (-not $init) { Write-Output 'NO INITIALIZE REPLY'; Write-Output $proc.StandardError.ReadToEnd(); return }
    Send-Line '{"jsonrpc":"2.0","method":"notifications/initialized"}'
    if ($List -or $Schema) {
        Send-Line '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}'
        $r = Read-Reply 2
        if (-not $r) { Write-Output 'NO LIST REPLY'; return }
        $o = $r | ConvertFrom-Json
        if ($o.error) { Write-Output ($o.error | ConvertTo-Json -Depth 6); return }
        if ($Schema) {
            foreach ($n in $Schema.Split(',')) {
                $t = $o.result.tools | Where-Object name -eq $n
                Write-Output "### $n"; Write-Output $t.description; Write-Output ($t.inputSchema | ConvertTo-Json -Depth 12 -Compress)
            }
        } else { $o.result.tools | ForEach-Object { '{0}  -  {1}' -f $_.name, ($_.description -replace '\s+', ' ').Substring(0, [Math]::Min(110, ($_.description -replace '\s+', ' ').Length)) } }
    } else {
        $req = '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"' + $Tool + '","arguments":' + ($ArgsJson -replace "[`r`n]+", ' ') + '}}'
        Send-Line $req
        $r = Read-Reply 3
        if (-not $r) { Write-Output 'NO CALL REPLY (timeout)'; return }
        $o = $r | ConvertFrom-Json
        if ($o.error) { Write-Output ('RPC ERROR ' + ($o.error | ConvertTo-Json -Depth 8 -Compress)) }
        elseif ($o.result.isError -or -not $o.result.structuredContent) { Write-Output ('[' + $Tool + '] isError=' + $o.result.isError + ' ' + (($o.result.content | ForEach-Object text) -join ' ')) }
        else { Write-Output ('[' + $Tool + '] ' + ($o.result.structuredContent | ConvertTo-Json -Depth 20 -Compress)) }
    }
} finally {
    try { $stdin.Close() } catch {}
    if (-not $proc.WaitForExit(2000)) { try { $proc.Kill() } catch {} }
}
