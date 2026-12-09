# Builds a lighter copy of the 3D prototype for phones and for publishing as an Artifact (64 MB limit):
#   output/prototype/mobile/index.html            = camp3d_game.html
#   output/prototype/mobile/ai3d_test/...          = only the files the page loads; every picture inside a GLB is
#                                                    re-encoded as JPEG no larger than -Max px (Meshy 4096 px -> 1024)
# Geometry is copied as it is. Usage: powershell -ExecutionPolicy Bypass -File output/tools/make_mobile_build.ps1 [-Max 1024] [-Quality 82]
param([int]$Max = 1024, [int]$Quality = 82)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$src = (Resolve-Path (Join-Path $PSScriptRoot '..\prototype')).Path
$dst = Join-Path $src 'mobile'
if (Test-Path $dst) { Remove-Item -Recurse -Force $dst }
New-Item -ItemType Directory -Force (Join-Path $dst 'ai3d_test\models'), (Join-Path $dst 'ai3d_test\tripo'), (Join-Path $dst 'ai3d_test\v2') | Out-Null
Copy-Item (Join-Path $src 'camp3d_game.html') (Join-Path $dst 'index.html')
foreach ($f in 'v2bot_measure.js', 'watch_bot.js') { Copy-Item (Join-Path $src $f) (Join-Path $dst $f) } # the Watch Bot button loads these next to the page
Copy-Item (Join-Path $src 'ai3d_test\ground.jpg') (Join-Path $dst 'ai3d_test\ground.jpg')
Copy-Item -Recurse -Force (Join-Path $src 'ai3d_test\intro') (Join-Path $dst 'ai3d_test') # the opening cutscene's seven pictures (output/art/intro)
Copy-Item -Recurse (Join-Path $src 'ai3d_test\v2\a') (Join-Path $dst 'ai3d_test\v2\a')
Copy-Item -Recurse (Join-Path $src 'ai3d_test\v2\sfx') (Join-Path $dst 'ai3d_test\v2\sfx')
Get-ChildItem -Recurse $dst -Filter desktop.ini | Remove-Item -Force

$codec = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
function Shrink([byte[]]$bytes, [int]$max) {
    $ms = New-Object IO.MemoryStream(, $bytes); $img = [Drawing.Image]::FromStream($ms)
    $k = [Math]::Min(1.0, $max / [Math]::Max($img.Width, $img.Height))
    $w = [Math]::Max(1, [int]($img.Width * $k)); $h = [Math]::Max(1, [int]($img.Height * $k))
    $bmp = New-Object Drawing.Bitmap($w, $h); $g = [Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = 'HighQualityBicubic'; $g.DrawImage($img, 0, 0, $w, $h); $g.Dispose()
    $ep = New-Object Drawing.Imaging.EncoderParameters(1)
    $ep.Param[0] = New-Object Drawing.Imaging.EncoderParameter([Drawing.Imaging.Encoder]::Quality, [long]$Quality)
    $out = New-Object IO.MemoryStream; $bmp.Save($out, $codec, $ep); $bmp.Dispose(); $img.Dispose()
    , $out.ToArray()
}
function Pad4([IO.MemoryStream]$s, [byte]$fill) { while ($s.Length % 4) { $s.WriteByte($fill) } }

function Slim-Glb($in, $out) {
    $b = [IO.File]::ReadAllBytes($in)
    $jl = [BitConverter]::ToUInt32($b, 12)
    $g = [Text.Encoding]::UTF8.GetString($b, 20, $jl) | ConvertFrom-Json
    $binAt = 20 + $jl + 8
    $imgView = @{}; foreach ($im in $g.images) { if ($null -ne $im.bufferView) { $imgView[[int]$im.bufferView] = $im } }
    $bin = New-Object IO.MemoryStream
    for ($i = 0; $i -lt $g.bufferViews.Count; $i++) {
        $v = $g.bufferViews[$i]; $off = 0; if ($v.byteOffset) { $off = [int]$v.byteOffset }
        $part = New-Object byte[] $v.byteLength; [Array]::Copy($b, $binAt + $off, $part, 0, $v.byteLength)
        if ($imgView.ContainsKey($i)) { $part = Shrink $part $Max; $imgView[$i].mimeType = 'image/jpeg' }
        Pad4 $bin 0
        $v | Add-Member -Force byteOffset ([int]$bin.Position); $v.byteLength = $part.Length
        $bin.Write($part, 0, $part.Length)
    }
    Pad4 $bin 0
    $g.buffers[0].byteLength = [int]$bin.Length
    $json = [Text.Encoding]::UTF8.GetBytes(($g | ConvertTo-Json -Depth 100 -Compress))
    $js = New-Object IO.MemoryStream; $js.Write($json, 0, $json.Length); Pad4 $js 32
    $total = 12 + 8 + $js.Length + 8 + $bin.Length
    $o = New-Object IO.BinaryWriter([IO.File]::Create($out))
    $o.Write([uint32]0x46546C67); $o.Write([uint32]2); $o.Write([uint32]$total)
    $o.Write([uint32]$js.Length); $o.Write([uint32]0x4E4F534A); $o.Write($js.ToArray())
    $o.Write([uint32]$bin.Length); $o.Write([uint32]0x004E4942); $o.Write($bin.ToArray())
    $o.Close()
}

# the models the page loads: MOD in the page, 'm' = Meshy (models/), 't' = Tripo (tripo/), a third entry = another file
$html = Get-Content -Raw -Encoding UTF8 (Join-Path $src 'camp3d_game.html')
$mod = [regex]::Match($html, 'const MOD = \{(.*?)\};', 'Singleline').Groups[1].Value
foreach ($m in [regex]::Matches($mod, "(\w+): \['([mt])', \{[^}]*\}(?:, '(\w+)')?\]")) {
    $id = $m.Groups[1].Value; $dir = if ($m.Groups[2].Value -eq 't') { 'tripo' } else { 'models' }
    $file = if ($m.Groups[3].Success) { $m.Groups[3].Value } else { $id }
    $from = Join-Path $src "ai3d_test\$dir\$file.glb"; $to = Join-Path $dst "ai3d_test\$dir\$file.glb"
    if (Test-Path $to) { continue }
    Slim-Glb $from $to
    "{0,-16} {1,8:N0} -> {2,8:N0}" -f "$dir/$file", (Get-Item $from).Length, (Get-Item $to).Length
}
# Artifact form: the publish wraps the page in its own doctype/head/body, and .glb is not served there, so the models go
# as .wasm (same bytes; GLTFLoader reads the magic, not the name). The copy also runs from a local server.
Get-ChildItem -Recurse -File $dst -Filter *.glb | ForEach-Object { Rename-Item $_.FullName ($_.BaseName + '.wasm') }
$page = (Get-Content -Raw -Encoding UTF8 (Join-Path $dst 'index.html')).Replace("(MOD[id][2] || id) + '.glb';", "(MOD[id][2] || id) + '.wasm';   // (mobile / artifact copy: the models are published as .wasm files, same bytes)")
# index.html: the whole document (served to phones by serve_lan.ps1); artifact.html: the body only, for an Artifact publish
[IO.File]::WriteAllText((Join-Path $dst 'index.html'), $page, (New-Object Text.UTF8Encoding($false)))
$page = $page -replace '(?s)^<!doctype html>\s*<html[^>]*>\s*<head>\s*<meta charset="utf-8">\s*', ''
$page = $page -replace '</head>\s*<body>\s*', '' -replace '\s*</body>\s*</html>\s*$', "`n"
[IO.File]::WriteAllText((Join-Path $dst 'artifact.html'), $page, (New-Object Text.UTF8Encoding($false)))
$sum = (Get-ChildItem -Recurse -File $dst | Measure-Object Length -Sum).Sum
"total {0:N1} MB, files {1}" -f ($sum / 1MB), (Get-ChildItem -Recurse -File $dst).Count
