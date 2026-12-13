# Packs the fixed-map prototype pictures (output/prototype/site/a) into the game's textures:
#   AIGenerated/UI/FixedMap/fm_map.jpg            the camp map
#   AIGenerated/UI/FixedMap/fm_bg1..3.jpg         panel backdrops, 2 x 3 cells of 1024 x 576
#   AIGenerated/UI/FixedMap/fm_s1..2.png          object sprites and drawn shapes (circle, ring, pill, ...), shelf-packed
# and writes the rectangle table output/tools/sprites/fm_atlas_rects.txt (pasted into FMClient.lua).
# Usage (repository root): powershell -File output/tools/sprites/fm_atlas.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$src = Join-Path $root 'output\prototype\site\a'
$out = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\FixedMap'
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
# ---- backdrops: 6 per texture (fm_bg1, fm_bg2) ----
# 2026-11-27 (user: 허브 따기·생선 손질 화질): the herb and cutting-board backdrops are Higgsfield (Topaz x2) upscales of
# their 1280 x 720 pictures (output/art/upscale) and go to fm_bg3 alone, 2048 x 1152 each in a 4096 x 1152 texture
# (its import max size is 4096). The other twelve keep their 1024 x 576 cells.
$bgs = 'bg_fish', 'bg_clam', 'bg_garden', 'bg_tree', 'bg_rock', 'bg_mush', 'bg_bench', 'bg_camp', 'bg_grate', 'bg_pot', 'bg_pan', 'bg_rice'
$hi = [ordered]@{ bg_herb = 'output\art\upscale\bg_herb_x2.png'; bg_board = 'output\art\upscale\bg_board_x2.png' }
# Under them a second row: the ending cutscene's three pictures (output/art/ending, Higgsfield Nano Banana Pro,
# 1376 x 768), 1365 x 768 each (2026-11-27, user: "엔딩 컷신도 만들어서 넣어줘"). The texture is 4096 x 1920.
# 2026-11-27 (fireworks ending): two more, the fireworks being made ready and the sky full of fireworks; three a row, so
# the texture is 4096 x 2688 (row 2: gathering, prep, sky; row 3: journal, marshmallow)
$ends = [ordered]@{ ending_1 = 'output\art\ending\ending_1_campfire.png'; ending_prep = 'output\art\ending\ending_4_prep.png'; ending_sky = 'output\art\ending\ending_5_sky.png'
    ending_3 = 'output\art\ending\ending_3_journal.png'; ending_2 = 'output\art\ending\ending_2_marshmallow.png'
    # 2026-11-27 (main screen): the picture behind the title, in the sixth cell (output/art/mainmenu, Higgsfield Nano Banana Pro)
    title_bg = 'output\art\mainmenu\mainmenu_bg.png' }
$HW = 2048; $HH = 1152; $HX = $HW * $hi.Count; $EW = 1365; $EH = 768; $HT = $HH + $EH * [math]::Ceiling($ends.Count / 3)
$bmp = New-Object System.Drawing.Bitmap $HX, $HT, ([System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$gfx = NewGfx $bmp; $gfx.Clear([System.Drawing.Color]::Black); $i = 0
foreach ($name in $hi.Keys) {
    $img = [System.Drawing.Image]::FromFile((Join-Path $root $hi[$name])); $cx = $i * $HW
    $gfx.DrawImage($img, $cx, 0, $HW, $HH); $img.Dispose()
    $lines.Add(('{0}={{{1},{2},{3},{4},{5},{6}}},' -f $name, 4, (Num(($cx + 1) / $HX)), (Num(1 - ($HH - 1) / $HT)), (Num(($HW - 2) / $HX)), (Num(($HH - 2) / $HT)), (Num($HW / $HH))))
    $i++
}
$i = 0
foreach ($name in $ends.Keys) {
    $img = [System.Drawing.Image]::FromFile((Join-Path $root $ends[$name])); $cx = ($i % 3) * $EW; $cy = $HH + [math]::Floor($i / 3) * $EH
    $gfx.DrawImage($img, $cx, $cy, $EW, $EH); $img.Dispose()
    $lines.Add(('{0}={{{1},{2},{3},{4},{5},{6}}},' -f $name, 4, (Num(($cx + 1) / $HX)), (Num(1 - ($cy + $EH - 1) / $HT)), (Num(($EW - 2) / $HX)), (Num(($EH - 2) / $HT)), (Num($EW / $EH))))
    $i++
}
$gfx.Dispose(); SaveJpg $bmp (Join-Path $out 'fm_bg3.jpg') 90; $bmp.Dispose()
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
    # cookfish: the Higgsfield (Topaz x4) upscale of the 512 px picture, packed at 1024 px (2026-11-27, 손질 화면 화질)
    $img = [System.Drawing.Image]::FromFile($(if ($name -eq 'cookfish') { Join-Path $root 'output\art\upscale\cookfish_x4.png' } else { $f.FullName }))
    $k = $SCALE; if ($name -eq 'spear') { $k = 0.5 } elseif ($name -eq 'cookfish') { $k = 0.5 }   # the fish prep panel draws it ~750 px wide: kept at its full 512 (2026-11-24 user: 손질 화면 화질) elseif ($name -eq 'icons') { $k = 0.5 }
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
# 2026-12-02 (user's picture): the rating star in full colour, not a white mask: chubby, round tips, brown outline,
# orange rim, yellow face, two white glints. 'gstar' = earned, 'gstar0' = not yet (beige, no glints). Drawn untinted.
function StarPath([single]$cx, [single]$cy, [single]$rad) {
    $pts = @(); for ($i = 0; $i -lt 10; $i++) { $q = if ($i % 2) { $rad * 0.6 } else { $rad }; $ang = -[math]::PI / 2 + $i * [math]::PI / 5
        $pts += , @(($cx + $q * [math]::Cos($ang)), ($cy + $q * [math]::Sin($ang))) }
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    for ($i = 0; $i -lt 10; $i++) {
        $v = $pts[$i]; $a = $pts[($i + 9) % 10]; $b = $pts[($i + 1) % 10]; $t = if ($i % 2) { $rad * 0.07 } else { $rad * 0.29 }   # how far from the corner the curve starts
        $la = [math]::Sqrt(($a[0] - $v[0]) * ($a[0] - $v[0]) + ($a[1] - $v[1]) * ($a[1] - $v[1])); $lb = [math]::Sqrt(($b[0] - $v[0]) * ($b[0] - $v[0]) + ($b[1] - $v[1]) * ($b[1] - $v[1]))
        $x1 = $v[0] + ($a[0] - $v[0]) / $la * $t; $y1 = $v[1] + ($a[1] - $v[1]) / $la * $t; $x2 = $v[0] + ($b[0] - $v[0]) / $lb * $t; $y2 = $v[1] + ($b[1] - $v[1]) / $lb * $t
        $path.AddBezier([single]$x1, [single]$y1, [single]($x1 + ($v[0] - $x1) * 0.6), [single]($y1 + ($v[1] - $y1) * 0.6), [single]($x2 + ($v[0] - $x2) * 0.6), [single]($y2 + ($v[1] - $y2) * 0.6), [single]$x2, [single]$y2)
    }
    $path.CloseFigure(); return $path
}
function GlossStar([string]$name, [bool]$on) {
    Shape $name 256 256 { param($gfx, $b, $w, $h)
        $col = { param($s) [System.Drawing.ColorTranslator]::FromHtml($s) }; $cx = 128; $cy = 137; $R = 102
        $grad = { param($top, $bot, $y0, $y1) New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.PointF 0, $y0), (New-Object System.Drawing.PointF 0, $y1), (& $col $top), (& $col $bot) }
        $p = StarPath $cx $cy $R
        $pen = New-Object System.Drawing.Pen (& $col $(if ($on) { '#8a5312' } else { '#a89a7c' })), ($R * 0.3); $pen.LineJoin = 'Round'; $gfx.DrawPath($pen, $p); $pen.Dispose()
        $br = if ($on) { & $grad '#ffc02e' '#ee861a' ($cy - $R - 2) ($cy + $R + 2) } else { & $grad '#e3d8bc' '#cfc3a4' ($cy - $R - 2) ($cy + $R + 2) }; $gfx.FillPath($br, $p); $br.Dispose(); $p.Dispose()
        $r2 = $R * 0.74; $c2 = $cy - $R * 0.03; $p = StarPath $cx $c2 $r2
        $br = if ($on) { & $grad '#fff27a' '#fbb42a' ($c2 - $r2 - 2) ($c2 + $r2 + 2) } else { & $grad '#f1e9d4' '#dfd4b8' ($c2 - $r2 - 2) ($c2 + $r2 + 2) }; $gfx.FillPath($br, $p); $br.Dispose(); $p.Dispose()
        if ($on) {
            $wb = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(217, 255, 255, 255))
            foreach ($g in @(@(-0.2, -0.3, 0.09, 0.2, 25.8), @(0.36, -0.13, 0.15, 0.045, 14.3))) {
                $st = $gfx.Save(); $gfx.TranslateTransform([single]($cx + $R * $g[0]), [single]($cy + $R * $g[1])); $gfx.RotateTransform([single]$g[4])
                $gfx.FillEllipse($wb, [single](-$R * $g[2]), [single](-$R * $g[3]), [single](2 * $R * $g[2]), [single](2 * $R * $g[3])); $gfx.Restore($st) }
            $wb.Dispose() }
    }.GetNewClosure()
}
# NOT packed yet: with these two (256 px each) the shelf packing spills into a third texture (fm_s3), and FMClient has
# slots for two (TexS1, TexS2; 7 = TexChar). On 2026-12-02 the two pictures were pasted by hand into the free top right of
# the existing fm_s1.png at (996, 4) and (1260, 4) and their rectangles written straight into FMClient.lua's R table
# (gstar, gstar0), so fm_atlas_rects.txt does not list them. A full re-pack loses them: make room first, then uncomment.
# GlossStar 'gstar' $true; GlossStar 'gstar0' $false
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
