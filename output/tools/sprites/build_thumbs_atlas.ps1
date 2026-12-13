# Build-window thumbnails into the character atlas (2026-12-13): output/art/build_thumbs/<model>.png (made by
# build_thumbs.html + thumb_server.ps1) go into the free bottom half of UI/FixedMap/fm_char.png (texture 7) as 16 x 8
# cells of 128, and their rect lines (FMClient R, bt_<model>) into build_thumbs_rects.txt. char_atlas.ps1 redraws the
# whole atlas, so it runs this at its end.
# Usage (repository root): powershell -ExecutionPolicy Bypass -File output/tools/sprites/build_thumbs_atlas.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$atlasPath = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\UI\FixedMap\fm_char.png'
$src = [Drawing.Bitmap]::FromFile($atlasPath); $atlas = New-Object Drawing.Bitmap 2048, 2048, ([Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [Drawing.Graphics]::FromImage($atlas); $g.DrawImage($src, 0, 0, 2048, 2048); $src.Dispose()
$g.CompositingMode = [Drawing.Drawing2D.CompositingMode]::SourceCopy
$g.FillRectangle((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(0, 0, 0, 0))), 0, 1024, 2048, 1024)
$g.CompositingMode = [Drawing.Drawing2D.CompositingMode]::SourceOver
$g.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$lines = @(); $i = 0
foreach ($f in (Get-ChildItem (Join-Path $root 'output\art\build_thumbs\*.png') | Sort-Object Name)) {
    if ($i -ge 128) { throw 'more than 128 thumbnails' }
    $x = ($i % 16) * 128; $y = 1024 + [math]::Floor($i / 16) * 128
    $im = [Drawing.Image]::FromFile($f.FullName); $g.DrawImage($im, $x + 2, $y + 2, 124, 124); $im.Dispose()
    $u = '{0:0.00000}' -f (($x + 2) / 2048); $v = '{0:0.00000}' -f (1 - ($y + 126) / 2048); $s = '{0:0.00000}' -f (124 / 2048)
    $lines += "    bt_$($f.BaseName) = { 7, $u, $v, $s, $s, 1 },"; $i++
}
$g.Dispose(); $atlas.Save($atlasPath, [Drawing.Imaging.ImageFormat]::Png); $atlas.Dispose()
$lines | Set-Content -Encoding utf8 (Join-Path $PSScriptRoot 'build_thumbs_rects.txt')
Write-Host "packed $i thumbnails"
