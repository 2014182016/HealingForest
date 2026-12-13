# Draws the close-up art for the material panels (tree chop, rock pry): trunk, axe, boulder, dirt mound, wood chip.
# Output: UI/Farming/gather_*.png (+ .meta copied from clam_v2.png.meta with a fresh guid when missing).
# Run from the repo root: powershell -ExecutionPolicy Bypass -File <this>
Add-Type -AssemblyName System.Drawing
$out = 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\Farming'
$metaTemplate = Join-Path $out 'clam_v2.png.meta'
function C($hex, $a = 255) { $c = [System.Drawing.ColorTranslator]::FromHtml($hex); return [System.Drawing.Color]::FromArgb($a, $c.R, $c.G, $c.B) }
function B($hex, $a = 255) { return New-Object System.Drawing.SolidBrush (C $hex $a) }
function P($hex, $w) { $p = New-Object System.Drawing.Pen (C $hex), $w; $p.LineJoin = 'Round'; $p.StartCap = 'Round'; $p.EndCap = 'Round'; return $p }
function RoundRect($x, $y, $w, $h, $r) {
    $gp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $gp.AddArc($x, $y, 2 * $r, 2 * $r, 180, 90); $gp.AddArc($x + $w - 2 * $r, $y, 2 * $r, 2 * $r, 270, 90)
    $gp.AddArc($x + $w - 2 * $r, $y + $h - 2 * $r, 2 * $r, 2 * $r, 0, 90); $gp.AddArc($x, $y + $h - 2 * $r, 2 * $r, 2 * $r, 90, 90)
    $gp.CloseFigure(); return $gp
}
function Canvas($w, $h) {
    $bmp = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp); $g.Clear([System.Drawing.Color]::Transparent)
    $g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'Half'
    return @($bmp, $g)
}
function Save($bmp, $g, $name) {
    $g.Dispose(); $path = Join-Path $out "$name.png"; $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
    $meta = "$path.meta"
    if (-not (Test-Path $meta)) {
        $guid = [guid]::NewGuid().ToString('N')
        $text = [System.IO.File]::ReadAllText((Resolve-Path $metaTemplate))
        $text = [regex]::Replace($text, 'guid: [0-9a-f]{32}', "guid: $guid", 1)
        [System.IO.File]::WriteAllText((Join-Path (Resolve-Path $out) "$name.png.meta"), $text)
    }
    "made $path"
}
$outline = '#4a2e1c'
# 1) Trunk: a thick standing log with bark stripes, a pale chop notch on the right and grass at the foot (512 x 640).
$bmp, $g = Canvas 512 640
$g.FillEllipse((B '#000000' 40), 70, 560, 380, 70)
$trunk = RoundRect 136 40 240 560 70
$g.FillPath((B '#9a6334'), $trunk)
$g.FillRectangle((B '#b97b43'), 176, 60, 70, 520)
foreach ($x in @(160, 214, 268, 322)) { $g.DrawLine((P '#6f4223' 9), $x, 90 + ($x % 40), $x + 6, 540 - ($x % 60)) }
$notch = New-Object System.Drawing.Drawing2D.GraphicsPath
$notch.AddPolygon(@((New-Object System.Drawing.PointF 380, 270), (New-Object System.Drawing.PointF 300, 330), (New-Object System.Drawing.PointF 380, 390)))
$g.FillPath((B '#f2d29b'), $notch); $g.DrawPath((P '#8a5a2e' 6), $notch)
$g.DrawPath((P $outline 12), $trunk)
$top = New-Object System.Drawing.RectangleF 146, 22, 220, 60
$g.FillEllipse((B '#e9c487'), $top); $g.DrawEllipse((P '#a8733c' 5), 186, 36, 140, 32); $g.DrawEllipse((P $outline 10), $top)
foreach ($i in 0..9) { $x = 60 + $i * 42; $g.FillPolygon((B '#6fae4a'), @((New-Object System.Drawing.PointF $x, 610), (New-Object System.Drawing.PointF ($x + 16), 548), (New-Object System.Drawing.PointF ($x + 34), 610))) }
Save $bmp $g 'gather_trunk'
# 2) Axe: handle along the image's vertical axis, head at the top (pivot = grip near the bottom), 320 x 640.
$bmp, $g = Canvas 320 640
$handle = RoundRect 136 120 48 500 22
$g.FillPath((B '#c98f4e'), $handle); $g.FillRectangle((B '#e0ad6b'), 146, 140, 12, 460); $g.DrawPath((P $outline 9), $handle)
$g.FillRectangle((B '#7a4b2a'), 132, 520, 56, 70); $g.DrawRectangle((P $outline 7), 132, 520, 56, 70)
$head = New-Object System.Drawing.Drawing2D.GraphicsPath
$head.AddPolygon(@((New-Object System.Drawing.PointF 120, 70), (New-Object System.Drawing.PointF 200, 70), (New-Object System.Drawing.PointF 210, 110), (New-Object System.Drawing.PointF 300, 40), (New-Object System.Drawing.PointF 310, 250), (New-Object System.Drawing.PointF 210, 190), (New-Object System.Drawing.PointF 200, 220), (New-Object System.Drawing.PointF 120, 220)))
$g.FillPath((B '#9aa7b0'), $head); $g.FillPolygon((B '#dfe7ec'), @((New-Object System.Drawing.PointF 290, 60), (New-Object System.Drawing.PointF 304, 64), (New-Object System.Drawing.PointF 306, 232), (New-Object System.Drawing.PointF 292, 222)))
$g.DrawPath((P '#33373b' 9), $head)
Save $bmp $g 'gather_axe'
# 3) Boulder: a round mossy rock (560 x 440).
$bmp, $g = Canvas 560 440
$rock = New-Object System.Drawing.Drawing2D.GraphicsPath
$rock.AddClosedCurve(@((New-Object System.Drawing.PointF 60, 330), (New-Object System.Drawing.PointF 90, 150), (New-Object System.Drawing.PointF 230, 50), (New-Object System.Drawing.PointF 400, 70), (New-Object System.Drawing.PointF 510, 210), (New-Object System.Drawing.PointF 500, 360), (New-Object System.Drawing.PointF 300, 410), (New-Object System.Drawing.PointF 130, 395)), 0.45)
$g.FillPath((B '#8d959b'), $rock)
$g.FillEllipse((B '#b7bfc4'), 170, 100, 200, 110); $g.FillEllipse((B '#d7dde0'), 210, 115, 90, 45)
$g.FillEllipse((B '#6f9c48'), 250, 46, 170, 54); $g.FillEllipse((B '#86b55a'), 280, 52, 90, 26)
$g.DrawArc((P '#6a7277' 8), 330, 230, 120, 80, 200, 110); $g.DrawArc((P '#6a7277' 8), 120, 250, 90, 70, 220, 90)
$g.DrawPath((P '#3b3f43' 12), $rock)
Save $bmp $g 'gather_rock'
# 4) Dirt mound in front of the rock, so it reads as stuck in the ground (640 x 220).
$bmp, $g = Canvas 640 220
$mound = New-Object System.Drawing.Drawing2D.GraphicsPath
$mound.AddClosedCurve(@((New-Object System.Drawing.PointF 20, 200), (New-Object System.Drawing.PointF 90, 90), (New-Object System.Drawing.PointF 220, 50), (New-Object System.Drawing.PointF 420, 55), (New-Object System.Drawing.PointF 560, 95), (New-Object System.Drawing.PointF 625, 200)), 0.5)
$g.FillPath((B '#8b5a33'), $mound); $g.FillEllipse((B '#a8713f'), 160, 70, 300, 50)
foreach ($s in @(@(110, 140, 34), @(250, 150, 22), @(400, 135, 30), @(520, 160, 24))) { $g.FillEllipse((B '#b3b0a6'), $s[0], $s[1], $s[2], $s[2] * .7); $g.DrawEllipse((P '#5d5a52' 4), $s[0], $s[1], $s[2], $s[2] * .7) }
foreach ($i in 0..7) { $x = 40 + $i * 76; $g.FillPolygon((B '#6fae4a'), @((New-Object System.Drawing.PointF $x, 215), (New-Object System.Drawing.PointF ($x + 14), 160), (New-Object System.Drawing.PointF ($x + 30), 215))) }
$g.DrawPath((P '#4a2e1c' 10), $mound)
Save $bmp $g 'gather_dirt'
# 5) Wood chip that flies off a good hit (160 x 100).
$bmp, $g = Canvas 160 100
$chip = New-Object System.Drawing.Drawing2D.GraphicsPath
$chip.AddPolygon(@((New-Object System.Drawing.PointF 10, 60), (New-Object System.Drawing.PointF 60, 14), (New-Object System.Drawing.PointF 150, 30), (New-Object System.Drawing.PointF 120, 84), (New-Object System.Drawing.PointF 40, 90)))
$g.FillPath((B '#f2d29b'), $chip); $g.DrawPath((P '#8a5a2e' 7), $chip)
Save $bmp $g 'gather_chip'
# --- Workshop part panels (step 3, 2026-11-08): saw a plank, chisel a stone.
# 6) Log lying on two trestles with a pencil line along its middle (800 x 300). The saw runs left-right on the line.
$bmp, $g = Canvas 800 300
$g.FillEllipse((B '#000000' 40), 40, 250, 720, 40)
foreach ($x in @(110, 640)) { $g.FillRectangle((B '#8a5a2e'), $x, 200, 50, 80); $g.DrawRectangle((P $outline 6), $x, 200, 50, 80) }
$log = RoundRect 30 70 740 150 60
$g.FillPath((B '#c08648'), $log); $g.FillRectangle((B '#d9a066'), 70, 90, 660, 34)
foreach ($x in @(150, 300, 470, 610)) { $g.DrawArc((P '#9a6334' 6), $x, 150, 70, 40, 200, 140) }
$g.DrawPath((P $outline 10), $log)
$g.FillEllipse((B '#f2d29b'), 712, 78, 60, 134); $g.DrawEllipse((P '#a8733c' 5), 728, 108, 28, 74); $g.DrawEllipse((P $outline 8), 712, 78, 60, 134)
$dash = P '#3a2a20' 6; $dash.DashStyle = 'Dash'; $g.DrawLine($dash, 40, 145, 710, 145)
Save $bmp $g 'craft_log'
# 7) Hand saw: blade pointing down-left, handle up-right (420 x 300).
$bmp, $g = Canvas 420 300
$blade = New-Object System.Drawing.Drawing2D.GraphicsPath
$blade.AddPolygon(@((New-Object System.Drawing.PointF 20, 250), (New-Object System.Drawing.PointF 290, 120), (New-Object System.Drawing.PointF 300, 170), (New-Object System.Drawing.PointF 40, 285)))
$g.FillPath((B '#c9d3da'), $blade)
for ($i = 0; $i -lt 13; $i++) { $t = $i / 13.0; $x = 40 + 255 * $t; $y = 285 - 115 * $t; $g.FillPolygon((B '#8d989f'), @((New-Object System.Drawing.PointF $x, $y), (New-Object System.Drawing.PointF ($x + 10), ($y + 10)), (New-Object System.Drawing.PointF ($x + 20), ($y - 9)))) }
$g.DrawPath((P '#33373b' 7), $blade)
$handle = RoundRect 270 60 130 120 40
$g.FillPath((B '#c98f4e'), $handle); $g.FillEllipse((B '#00000000'), 305, 95, 60, 45); $g.DrawPath((P $outline 9), $handle)
$g.FillEllipse((B '#7a4b2a'), 308, 98, 54, 40); $g.DrawEllipse((P $outline 6), 308, 98, 54, 40)
Save $bmp $g 'craft_saw'
# 8) Rough stone block on a stump (560 x 480).
$bmp, $g = Canvas 560 480
$g.FillEllipse((B '#000000' 40), 60, 420, 440, 50)
$stump = RoundRect 110 330 340 120 30; $g.FillPath((B '#9a6334'), $stump); $g.DrawPath((P $outline 9), $stump)
$block = New-Object System.Drawing.Drawing2D.GraphicsPath
$block.AddPolygon(@((New-Object System.Drawing.PointF 80, 120), (New-Object System.Drawing.PointF 190, 40), (New-Object System.Drawing.PointF 420, 55), (New-Object System.Drawing.PointF 500, 160), (New-Object System.Drawing.PointF 470, 340), (New-Object System.Drawing.PointF 120, 350)))
$g.FillPath((B '#a3aab0'), $block)
$g.FillPolygon((B '#c3c9cd'), @((New-Object System.Drawing.PointF 190, 40), (New-Object System.Drawing.PointF 420, 55), (New-Object System.Drawing.PointF 380, 130), (New-Object System.Drawing.PointF 170, 120)))
$g.DrawPath((P '#3b3f43' 11), $block)
Save $bmp $g 'craft_block'
# 9) Chisel: steel tip at the bottom, wooden grip at the top (140 x 380).
$bmp, $g = Canvas 140 380
$grip = RoundRect 40 10 60 170 22; $g.FillPath((B '#c98f4e'), $grip); $g.DrawPath((P $outline 7), $grip)
$g.FillRectangle((B '#7a4b2a'), 36, 172, 68, 22); $g.DrawRectangle((P $outline 5), 36, 172, 68, 22)
$steel = New-Object System.Drawing.Drawing2D.GraphicsPath
$steel.AddPolygon(@((New-Object System.Drawing.PointF 52, 194), (New-Object System.Drawing.PointF 88, 194), (New-Object System.Drawing.PointF 84, 330), (New-Object System.Drawing.PointF 70, 368), (New-Object System.Drawing.PointF 56, 330)))
$g.FillPath((B '#b8c2c9'), $steel); $g.DrawPath((P '#33373b' 6), $steel)
Save $bmp $g 'craft_chisel'
# 10) Crack: a dark zig-zag split in the stone (160 x 120).
$bmp, $g = Canvas 160 120
$g.DrawLines((P '#2f3337' 10), @((New-Object System.Drawing.PointF 12, 60), (New-Object System.Drawing.PointF 50, 42), (New-Object System.Drawing.PointF 78, 74), (New-Object System.Drawing.PointF 110, 46), (New-Object System.Drawing.PointF 148, 66)))
$g.DrawLines((P '#5b6167' 4), @((New-Object System.Drawing.PointF 78, 74), (New-Object System.Drawing.PointF 90, 104)))
Save $bmp $g 'craft_crack'
# 11) Glow ring that marks the next crack to hit (200 x 200).
$bmp, $g = Canvas 200 200
$g.FillEllipse((B '#ffe27a' 70), 10, 10, 180, 180); $g.DrawEllipse((P '#ffd23f' 12), 22, 22, 156, 156)
Save $bmp $g 'craft_mark'
# --- Growth slice (2026-11-08): the carrot and mushroom pull panels reuse the rock's wiggle-and-flick.
# 12) Carrot with leaves, pointing down (360 x 480).
$bmp, $g = Canvas 360 480
$g.FillEllipse((B '#000000' 40), 60, 440, 240, 36)
foreach ($a in @(-34, 0, 34)) {
    $leaf = New-Object System.Drawing.Drawing2D.GraphicsPath
    $leaf.AddClosedCurve(@((New-Object System.Drawing.PointF 180, 30), (New-Object System.Drawing.PointF 214, 90), (New-Object System.Drawing.PointF 180, 170), (New-Object System.Drawing.PointF 146, 90)), 0.5)
    $m = New-Object System.Drawing.Drawing2D.Matrix; $m.RotateAt($a, (New-Object System.Drawing.PointF 180, 170)); $leaf.Transform($m)
    $g.FillPath((B $(if ($a -eq 0) { '#7cc35e' } else { '#5fa04e' })), $leaf); $g.DrawPath((P $outline 8), $leaf)
}
$body = New-Object System.Drawing.Drawing2D.GraphicsPath
$body.AddPolygon(@((New-Object System.Drawing.PointF 104, 160), (New-Object System.Drawing.PointF 256, 160), (New-Object System.Drawing.PointF 196, 440), (New-Object System.Drawing.PointF 164, 440)))
$g.FillPath((B '#ef8a2f'), $body); $g.FillRectangle((B '#f7a955'), 150, 170, 22, 240)
foreach ($y in @(210, 260, 310, 360)) { $g.DrawLine((P '#c9661c' 6), 120 + ($y - 160) * .12, $y, 240 - ($y - 160) * .12, $y + 4) }
$g.DrawPath((P $outline 10), $body)
Save $bmp $g 'gather_carrot'
# 13) Mushroom with a thick stem (360 x 480).
$bmp, $g = Canvas 360 480
$g.FillEllipse((B '#000000' 40), 60, 440, 240, 36)
$stem = RoundRect 130 210 100 240 36
$g.FillPath((B '#f1e3c4'), $stem); $g.FillRectangle((B '#fbf3df'), 150, 230, 24, 200); $g.DrawPath((P $outline 10), $stem)
$cap = New-Object System.Drawing.Drawing2D.GraphicsPath
$cap.AddClosedCurve(@((New-Object System.Drawing.PointF 180, 40), (New-Object System.Drawing.PointF 300, 100), (New-Object System.Drawing.PointF 336, 190), (New-Object System.Drawing.PointF 290, 226), (New-Object System.Drawing.PointF 180, 236), (New-Object System.Drawing.PointF 70, 226), (New-Object System.Drawing.PointF 24, 190), (New-Object System.Drawing.PointF 60, 100)), 0.5)
$g.FillPath((B '#d8664a'), $cap)
foreach ($s in @(@(100, 100, 48, 36), @(210, 80, 38, 30), @(160, 150, 30, 22), @(260, 150, 34, 26))) { $g.FillEllipse((B '#ffffff'), $s[0], $s[1], $s[2], $s[3]) }
$g.DrawPath((P $outline 10), $cap)
Save $bmp $g 'gather_mushroom'
# --- Growth mini-games (2026-11-08): watering can, sprout, skewer, pan, lid, marshmallow.
# 14) Watering can tilted, spout to the lower left (400 x 320).
$bmp, $g = Canvas 400 320
$body = RoundRect 120 110 200 150 40
$g.FillPath((B '#5e9bd6'), $body); $g.FillRectangle((B '#86b9e6'), 150, 130, 40, 110); $g.DrawPath((P $outline 10), $body)
$g.DrawArc((P $outline 14), 170, 40, 120, 120, 200, 140)
$spout = New-Object System.Drawing.Drawing2D.GraphicsPath
$spout.AddPolygon(@((New-Object System.Drawing.PointF 130, 150), (New-Object System.Drawing.PointF 30, 230), (New-Object System.Drawing.PointF 44, 262), (New-Object System.Drawing.PointF 138, 196)))
$g.FillPath((B '#5e9bd6'), $spout); $g.DrawPath((P $outline 9), $spout)
$g.FillEllipse((B '#3f7fb8'), 10, 236, 50, 40); $g.DrawEllipse((P $outline 7), 10, 236, 50, 40)
foreach ($d in @(@(18, 290), @(34, 304), @(52, 292))) { $g.FillEllipse((B '#9fd3ff'), $d[0], $d[1], 10, 16) }
Save $bmp $g 'craft_can'
# 15) Sprout: two leaves on a short stem over a dark soil mound (200 x 240).
$bmp, $g = Canvas 200 240
$g.FillEllipse((B '#6b4a2e'), 20, 170, 160, 60); $g.DrawEllipse((P $outline 7), 20, 170, 160, 60)
$g.FillRectangle((B '#4f8a3e'), 92, 110, 16, 80); $g.DrawRectangle((P $outline 6), 92, 110, 16, 80)
foreach ($a in @(-40, 40)) {
    $leaf = New-Object System.Drawing.Drawing2D.GraphicsPath
    $leaf.AddClosedCurve(@((New-Object System.Drawing.PointF 100, 40), (New-Object System.Drawing.PointF 128, 80), (New-Object System.Drawing.PointF 100, 128), (New-Object System.Drawing.PointF 72, 80)), 0.5)
    $m = New-Object System.Drawing.Drawing2D.Matrix; $m.RotateAt($a, (New-Object System.Drawing.PointF 100, 128)); $leaf.Transform($m)
    $g.FillPath((B '#7cc35e'), $leaf); $g.DrawPath((P $outline 7), $leaf)
}
Save $bmp $g 'craft_sprout'
# 16) Skewer: a long bamboo stick with a point on the left (720 x 80).
$bmp, $g = Canvas 720 80
$stick = New-Object System.Drawing.Drawing2D.GraphicsPath
$stick.AddPolygon(@((New-Object System.Drawing.PointF 10, 40), (New-Object System.Drawing.PointF 60, 26), (New-Object System.Drawing.PointF 700, 26), (New-Object System.Drawing.PointF 700, 54), (New-Object System.Drawing.PointF 60, 54)))
$g.FillPath((B '#e0b776'), $stick); $g.FillRectangle((B '#f1d7a4'), 70, 30, 620, 8); $g.DrawPath((P $outline 7), $stick)
Save $bmp $g 'craft_skewer'
# 17) Frying pan from above, handle to the right (640 x 360).
$bmp, $g = Canvas 640 360
$handle = RoundRect 380 150 240 56 26
$g.FillPath((B '#4a2e1c'), $handle); $g.DrawPath((P '#2b1d17' 8), $handle)
$g.FillEllipse((B '#4f5258'), 40, 40, 360, 290); $g.DrawEllipse((P '#2b1d17' 12), 40, 40, 360, 290)
$g.FillEllipse((B '#2f3136'), 80, 76, 280, 218); $g.FillEllipse((B '#5d6067' 90), 120, 100, 120, 70)
Save $bmp $g 'craft_pan'
# 18) Pot lid with a knob (360 x 110).
$bmp, $g = Canvas 360 110
$g.FillPie((B '#c9c1b2'), 10, 30, 340, 150, 180, 180); $g.DrawArc((P $outline 10), 10, 30, 340, 150, 180, 180)
$g.FillRectangle((B '#c9c1b2'), 10, 100, 340, 6)
$g.FillEllipse((B '#8a5a2e'), 150, 10, 60, 40); $g.DrawEllipse((P $outline 7), 150, 10, 60, 40)
Save $bmp $g 'craft_lid'
# 19) Marshmallow on a stick, stick down (180 x 400).
$bmp, $g = Canvas 180 400
$stick = RoundRect 82 150 16 240 8; $g.FillPath((B '#c98f4e'), $stick); $g.DrawPath((P $outline 6), $stick)
$mallow = RoundRect 40 30 100 130 34
$g.FillPath((B '#fff6ea'), $mallow); $g.FillRectangle((B '#e9c9a0'), 48, 120, 84, 24); $g.DrawPath((P $outline 9), $mallow)
Save $bmp $g 'craft_mallow'
