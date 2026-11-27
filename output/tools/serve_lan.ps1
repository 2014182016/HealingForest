# Serves a folder to phones on the same Wi-Fi (no admin rights needed: a plain TCP listener, not HttpListener).
# Default: the phone build made by make_mobile_build.ps1. Prints the address(es) to open on the phone.
# Usage: powershell -ExecutionPolicy Bypass -File output/tools/serve_lan.ps1 [-Port 8768] [-Root output/prototype/mobile]
# The first run makes Windows ask whether to allow PowerShell on the network: allow "Private networks" only.
param([int]$Port = 8768, [string]$Root = (Join-Path $PSScriptRoot '..\prototype\mobile'))
$Root = (Resolve-Path $Root).Path
$types = @{ '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript'; '.css' = 'text/css'; '.png' = 'image/png'; '.jpg' = 'image/jpeg';
    '.json' = 'application/json'; '.wav' = 'audio/wav'; '.wasm' = 'application/octet-stream'; '.glb' = 'model/gltf-binary' }
$listener = New-Object Net.Sockets.TcpListener([Net.IPAddress]::Any, $Port)
$listener.Start()
$ips = [Net.Dns]::GetHostAddresses([Net.Dns]::GetHostName()) | Where-Object { $_.AddressFamily -eq 'InterNetwork' -and -not $_.ToString().StartsWith('127.') }
Write-Host "Serving $Root"
foreach ($ip in $ips) { Write-Host "  on the phone: http://$($ip):$Port/" }
try {
    while ($true) {
        $c = $listener.AcceptTcpClient()
        try {
            $s = $c.GetStream(); $s.ReadTimeout = 5000
            $r = New-Object IO.StreamReader($s, [Text.Encoding]::ASCII, $false, 4096, $true)
            $line = $r.ReadLine(); while (($h = $r.ReadLine()) -ne $null -and $h -ne '') { }
            $parts = "$line".Split(' ')
            $rel = [Uri]::UnescapeDataString(($parts[1] -split '\?')[0].TrimStart('/')); if ($rel -eq '') { $rel = 'index.html' }
            $path = [IO.Path]::GetFullPath((Join-Path $Root $rel))
            if ($path.StartsWith($Root) -and (Test-Path $path -PathType Leaf)) {
                $bytes = [IO.File]::ReadAllBytes($path); $type = $types[[IO.Path]::GetExtension($path).ToLower()]; if (-not $type) { $type = 'application/octet-stream' }
                $head = "HTTP/1.1 200 OK`r`nContent-Type: $type`r`nContent-Length: $($bytes.Length)`r`nCache-Control: no-store`r`nConnection: close`r`n`r`n"
                $hb = [Text.Encoding]::ASCII.GetBytes($head); $s.Write($hb, 0, $hb.Length)
                if ($parts[0] -ne 'HEAD') { $s.Write($bytes, 0, $bytes.Length) }
            } else { $hb = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 404 Not Found`r`nContent-Length: 0`r`nConnection: close`r`n`r`n"); $s.Write($hb, 0, $hb.Length) }
            $s.Flush()
        } catch { Write-Host "request failed: $($_.Exception.Message)" }
        $c.Close()
    }
} finally { $listener.Stop() }
