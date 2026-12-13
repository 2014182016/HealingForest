# Local server for build_thumbs.html (2026-12-13): serves the repository read-only on 127.0.0.1 and takes
# POST /save/<name>.png, written to output/art/build_thumbs/<name>.png. Stop it when the page says done.
# Usage (repository root): powershell -ExecutionPolicy Bypass -File output/tools/sprites/thumb_server.ps1 [-Port 8771]
param([int]$Port = 8771)
$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$Out = Join-Path $Root 'output\art\build_thumbs'; New-Item -ItemType Directory -Force $Out | Out-Null
$types = @{ '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript'; '.png' = 'image/png'; '.jpg' = 'image/jpeg'; '.obj' = 'text/plain'; '.mtl' = 'text/plain' }
$l = New-Object Net.Sockets.TcpListener([Net.IPAddress]::Loopback, $Port); $l.Start(); Write-Host "http://127.0.0.1:$Port/output/tools/sprites/build_thumbs.html"
while ($true) {
    $c = $l.AcceptTcpClient()
    try {
        $s = $c.GetStream(); $s.ReadTimeout = 10000
        # read the head byte by byte (the body may follow at once)
        $head = New-Object Text.StringBuilder; $last = ''
        while (-not $head.ToString().EndsWith("`r`n`r`n")) { $b = $s.ReadByte(); if ($b -lt 0) { break }; [void]$head.Append([char]$b) }
        $lines = $head.ToString() -split "`r`n"; $parts = $lines[0].Split(' '); $len = 0
        foreach ($h in $lines) { if ($h -match '^Content-Length:\s*(\d+)') { $len = [int]$matches[1] } }
        $rel = [Uri]::UnescapeDataString(($parts[1] -split '\?')[0].TrimStart('/'))
        if ($parts[0] -eq 'POST' -and $rel -match '^save/([a-z0-9_]+)\.png$') {
            $name = $matches[1]; $buf = New-Object byte[] $len; $got = 0
            while ($got -lt $len) { $n = $s.Read($buf, $got, $len - $got); if ($n -le 0) { break }; $got += $n }
            [IO.File]::WriteAllBytes((Join-Path $Out "$name.png"), $buf)
            $hb = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 200 OK`r`nContent-Length: 2`r`nConnection: close`r`n`r`nok"); $s.Write($hb, 0, $hb.Length)
        } else {
            $path = [IO.Path]::GetFullPath((Join-Path $Root $rel))
            if ($path.StartsWith($Root) -and (Test-Path $path -PathType Leaf)) {
                $bytes = [IO.File]::ReadAllBytes($path); $t = $types[[IO.Path]::GetExtension($path).ToLower()]; if (-not $t) { $t = 'application/octet-stream' }
                $hb = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 200 OK`r`nContent-Type: $t`r`nContent-Length: $($bytes.Length)`r`nCache-Control: no-store`r`nConnection: close`r`n`r`n")
                $s.Write($hb, 0, $hb.Length); $s.Write($bytes, 0, $bytes.Length)
            } else { $hb = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 404 Not Found`r`nContent-Length: 0`r`nConnection: close`r`n`r`n"); $s.Write($hb, 0, $hb.Length) }
        }
        $s.Flush()
    } catch { } finally { $c.Close() }
}
