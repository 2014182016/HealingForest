# Packs the fixed-map prototype pictures (output/prototype/site/a) into the game's textures:
#   UI/FixedMap/fm_map.jpg            the camp map
#   UI/FixedMap/fm_bg1..3.jpg         panel backdrops, 2 x 3 cells of 1024 x 576
#   UI/FixedMap/fm_s1..2.png          object sprites and drawn shapes (circle, ring, pill, ...), shelf-packed
# and writes the rectangle table output/tools/sprites/fm_atlas_rects.txt (pasted into FMClient.lua).
# Usage (repository root): powershell -File output/tools/sprites/fm_atlas.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$src = Join-Path $root 'output\prototype\site\a'
$out = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\UI\FixedMap'
New-Item -ItemType Directory -Force $out | Out-Null
$SIZE = 2048; $PADDING = 4; $SCALE = 0.8
$lines = New-Object System.Collections.Generic.List[string]
$inv = [System.Globalization.CultureInfo]::InvariantCulture
function Num([double]$v) { return $v.ToString('0.#####', $inv) }
function SaveJpg($bmp, $path, [long]$q) {
    $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
    $ep = New-Object System.Drawing.Imaging.EncoderParameters 1
    $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), $q
    $bmp.Save($path, $codec, $ep)
}
function NewGfx($bmp) {
    $gfx = [System.Drawing.Graphics]::FromImage($bmp)
    $gfx.InterpolationMode = 'HighQualityBicubic'; $gfx.SmoothingMode = 'AntiAlias'; $gfx.PixelOffsetMode = 'HighQuality'
    return $gfx
}
# ---- map ----
Copy-Item (Join-Path $src 'map2.jpg') (Join-Path $out 'fm_map.jpg') -Force
# ---- backdrops: 6 per texture ----
$bgs = 'bg_fish', 'bg_clam', 'bg_herb', 'bg_garden', 'bg_tree', 'bg_rock', 'bg_mush', 'bg_bench', 'bg_camp', 'bg_board', 'bg_grate', 'bg_pot', 'bg_pan', 'bg_rice'
$CW = 1024; $CH = 576
for ($t = 0; $t * 6 -lt $bgs.Count; $t++) {
    $bmp = New-Object System.Drawing.Bitmap $SIZE, $SIZE, ([System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $gfx = NewGfx $bmp; $gfx.Clear([System.Drawing.Color]::Black)
    for ($i = 0; $i -lt 6 -and ($t * 6 + $i) -lt $bgs.Count; $i++) {
        $name = $bgs[$t * 6 + $i]; $img = [System.Drawing.Image]::FromFile((Join-Path $src ($name + '.jpg')))
        $cx = ($i % 2) * $CW; $cy = [math]::Floor($i / 2) * $CH
        $gfx.DrawImage($img, $cx, $cy, $CW, $CH); $img.Dispose()
        $lines.Add(('{0}={{{1},{2},{3},{4},{5},{6}}},' -f $name, ($t + 2), (Num(($cx + 1) / $SIZE)), (Num(1 - ($cy + $CH - 1) / $SIZE)), (Num(($CW - 2) / $SIZE)), (Num(($CH - 2) / $SIZE)), (Num($CW / $CH))))
    }
    $gfx.Dispose(); SaveJpg $bmp (Join-Path $out ('fm_bg' + ($t + 1) + '.jpg')) 88; $bmp.Dispose()
}
# ---- sprites and shapes ----
$items = New-Object System.Collections.Generic.List[object]
$skip = 'b_deck', 'b_gate'
foreach ($f in Get-ChildItem $src -Filter *.png) {
    $name = $f.BaseName; if ($skip -contains $name) { continue }
    $img = [System.Drawing.Image]::FromFile($f.FullName)
    $k = $SCALE; if ($name -eq 'spear') { $k = 0.5 } elseif ($name -eq 'cookfish') { $k = 1.0 }   # the fish prep panel draws it ~750 px wide: kept at its full 512 (2026-11-24 user: 손질 화면 화질) elseif ($name -eq 'icons') { $k = 0.5 }
    $w = [int][math]::Round($img.Width * $k); $h = [int][math]::Round($img.Height * $k)
    $bmp = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $gfx = NewGfx $bmp; $gfx.DrawImage($img, 0, 0, $w, $h); $gfx.Dispose(); $img.Dispose()
    $items.Add([pscustomobject]@{ name = $name; bmp = $bmp; w = $w; h = $h })
}
function Shape([string]$name, [int]$w, [int]$h, [scriptblock]$draw) {
    $bmp = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $gfx = NewGfx $bmp; $gfx.Clear([System.Drawing.Color]::Transparent)
    $white = [System.Drawing.Brushes]::White
    & $draw $gfx $white $w $h
    $gfx.Dispose(); $script:items.Add([pscustomobject]@{ name = $name; bmp = $bmp; w = $w; h = $h })
}
function RoundPath([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath; $d = 2 * $r
    $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90); $p.CloseFigure(); return $p
}
Shape 'px' 16 16 { param($gfx, $b, $w, $h) $gfx.FillRectangle($b, 0, 0, $w, $h) }
Shape 'circle' 128 128 { param($gfx, $b, $w, $h) $gfx.FillEllipse($b, 1, 1, $w - 2, $h - 2) }
Shape 'ring' 256 256 { param($gfx, $b, $w, $h) $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::White), 18; $gfx.DrawEllipse($pen, 10, 10, $w - 20, $h - 20); $pen.Dispose() }
Shape 'ringthin' 256 256 { param($gfx, $b, $w, $h) $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::White), 9; $gfx.DrawEllipse($pen, 6, 6, $w - 12, $h - 12); $pen.Dispose() }
Shape 'glow' 128 128 { param($gfx, $b, $w, $h)
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath; $p.AddEllipse(0, 0, $w, $h)
    $br = New-Object System.Drawing.Drawing2D.PathGradientBrush $p
    $br.CenterColor = [System.Drawing.Color]::FromArgb(255, 255, 255, 255); $br.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 255, 255, 255))
    $gfx.FillEllipse($br, 0, 0, $w, $h); $br.Dispose(); $p.Dispose() }
Shape 'pill2' 128 64 { param($gfx, $b, $w, $h) $p = RoundPath 0 0 $w $h 31.5; $gfx.FillPath($b, $p); $p.Dispose() }
Shape 'pill4' 256 64 { param($gfx, $b, $w, $h) $p = RoundPath 0 0 $w $h 31.5; $gfx.FillPath($b, $p); $p.Dispose() }
Shape 'pill8' 512 64 { param($gfx, $b, $w, $h) $p = RoundPath 0 0 $w $h 31.5; $gfx.FillPath($b, $p); $p.Dispose() }
Shape 'rr' 256 256 { param($gfx, $b, $w, $h) $p = RoundPath 0 0 $w $h 28; $gfx.FillPath($b, $p); $p.Dispose() }
Shape 'rr2' 512 256 { param($gfx, $b, $w, $h) $p = RoundPath 0 0 $w $h 28; $gfx.FillPath($b, $p); $p.Dispose() }
Shape 'rr4' 512 128 { param($gfx, $b, $w, $h) $p = RoundPath 0 0 $w $h 26; $gfx.FillPath($b, $p); $p.Dispose() }
Shape 'flame' 64 128 { param($gfx, $b, $w, $h)
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $p.AddBezier(4, 126, 4, 70, 26, 50, 32, 2); $p.AddBezier(32, 2, 38, 50, 60, 70, 60, 126); $p.CloseFigure(); $gfx.FillPath($b, $p); $p.Dispose() }
Shape 'tri' 128 128 { param($gfx, $b, $w, $h) $gfx.FillPolygon($b, @((New-Object System.Drawing.PointF 0, 0), (New-Object System.Drawing.PointF 128, 10), (New-Object System.Drawing.PointF 0, 128))) }
Shape 'arrow' 128 128 { param($gfx, $b, $w, $h)
    $gfx.FillPolygon($b, @((New-Object System.Drawing.PointF 10, 46), (New-Object System.Drawing.PointF 66, 46), (New-Object System.Drawing.PointF 66, 14),
            (New-Object System.Drawing.PointF 120, 64), (New-Object System.Drawing.PointF 66, 114), (New-Object System.Drawing.PointF 66, 82), (New-Object System.Drawing.PointF 10, 82))) }
Shape 'star' 128 128 { param($gfx, $b, $w, $h)
    $pts = @(); for ($i = 0; $i -lt 10; $i++) { $r = if ($i % 2) { 26 } else { 60 }; $a = -[math]::PI / 2 + $i * [math]::PI / 5
        $pts += New-Object System.Drawing.PointF ([single](64 + $r * [math]::Cos($a))), ([single](66 + $r * [math]::Sin($a))) }
    $gfx.FillPolygon($b, $pts) }
Shape 'check' 128 128 { param($gfx, $b, $w, $h) $pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::White), 20; $pen.StartCap = 'Round'; $pen.EndCap = 'Round'; $pen.LineJoin = 'Round'
    $gfx.DrawLines($pen, @((New-Object System.Drawing.PointF 20, 66), (New-Object System.Drawing.PointF 52, 98), (New-Object System.Drawing.PointF 108, 30))); $pen.Dispose() }
# shelf packing, tallest first, across as many textures as needed
$sorted = $items | Sort-Object -Property h -Descending
$atlases = New-Object System.Collections.Generic.List[object]
function NewAtlas { $bmp = New-Object System.Drawing.Bitmap $SIZE, $SIZE, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $gfx = [System.Drawing.Graphics]::FromImage($bmp); $gfx.Clear([System.Drawing.Color]::Transparent); $gfx.CompositingMode = 'SourceCopy'
    $a = [pscustomobject]@{ bmp = $bmp; gfx = $gfx; x = $PADDING; y = $PADDING; row = 0 }; $script:atlases.Add($a); return $a }
$cur = NewAtlas
foreach ($it in $sorted) {
    if ($cur.x + $it.w + $PADDING -gt $SIZE) { $cur.x = $PADDING; $cur.y += $cur.row + $PADDING; $cur.row = 0 }
    if ($cur.y + $it.h + $PADDING -gt $SIZE) { $cur = NewAtlas }
    $cur.gfx.DrawImageUnscaled($it.bmp, $cur.x, $cur.y)
    $tex = $atlases.Count + 4   # textures 1 = map, 2..4 = backdrops, 5.. = sprites
    $lines.Add(('{0}={{{1},{2},{3},{4},{5},{6}}},' -f $it.name, $tex, (Num($cur.x / $SIZE)), (Num(1 - ($cur.y + $it.h) / $SIZE)), (Num($it.w / $SIZE)), (Num($it.h / $SIZE)), (Num($it.w / $it.h))))
    $cur.x += $it.w + $PADDING; if ($it.h -gt $cur.row) { $cur.row = $it.h }
    $it.bmp.Dispose()
}
for ($i = 0; $i -lt $atlases.Count; $i++) { $atlases[$i].gfx.Dispose(); $atlases[$i].bmp.Save((Join-Path $out ('fm_s' + ($i + 1) + '.png')), [System.Drawing.Imaging.ImageFormat]::Png); $atlases[$i].bmp.Dispose() }
$lines.Sort(); [System.IO.File]::WriteAllLines((Join-Path $PSScriptRoot 'fm_atlas_rects.txt'), $lines)
'{0} sprite textures, {1} rectangles' -f $atlases.Count, $lines.Count
Get-ChildItem $out -File | Where-Object { $_.Extension -ne '.meta' } | ForEach-Object { '{0} {1:N0} KB' -f $_.Name, ($_.Length / 1KB) }
