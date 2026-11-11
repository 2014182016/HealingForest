# Tiny static file server for previewing output/prototype/site (no Node or Python on this PC).
# Usage: powershell -File output/tools/serve_static.ps1 [-Port 8765] [-Root output/prototype/site]
param([int]$Port = 8765, [string]$Root = (Join-Path $PSScriptRoot '..\prototype\site'))
$Root = (Resolve-Path $Root).Path
$types = @{ '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript'; '.css' = 'text/css'; '.png' = 'image/png'; '.jpg' = 'image/jpeg'; '.json' = 'application/json' }
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()
Write-Host "Serving $Root at http://localhost:$Port/"
try {
    while ($listener.IsListening) {
        $ctx = $listener.GetContext()
        # One bad request (a HEAD probe, a dropped connection) must not stop the server.
        try {
            $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
            if ($rel -eq '') { $rel = 'index.html' }
            $path = [IO.Path]::GetFullPath((Join-Path $Root $rel))
            if ($path.StartsWith($Root) -and (Test-Path $path -PathType Leaf)) {
                $bytes = [IO.File]::ReadAllBytes($path)
                $type = $types[[IO.Path]::GetExtension($path).ToLower()]
                if ($type) { $ctx.Response.ContentType = $type }
                $ctx.Response.Headers.Add('Cache-Control', 'no-store')
                $ctx.Response.ContentLength64 = $bytes.Length
                if ($ctx.Request.HttpMethod -ne 'HEAD') { $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length) }
            } else { $ctx.Response.StatusCode = 404 }
        } catch { Write-Host "request failed: $($_.Exception.Message)" }
        try { $ctx.Response.Close() } catch {}
    }
} finally { $listener.Stop() }
