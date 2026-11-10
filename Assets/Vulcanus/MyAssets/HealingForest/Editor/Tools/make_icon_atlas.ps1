# Builds UI/Icons/cr_icon_atlas.png: 4x4 cells of 256 px (rows 3-4: growth slice 2026-11-08), simple flat icons with a dark line and a thick
# white outer outline (user request 2026-11-08, reference: ingredient picker style).
# Cell order matches the old cr_cooking_atlas indices: 1 fish, 2 herb, 3 clam, 4 grilled fish plate,
# 5 prepared fillet, 6 herb tea, 7 soup pot, 8 soup bowl.
# Run: powershell -ExecutionPolicy Bypass -File make_icon_atlas.ps1 <output.png>
param([string]$Out)
Add-Type -AssemblyName System.Drawing
$cell = 256
$bmp = New-Object System.Drawing.Bitmap ($cell * 4), ($cell * 4), ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::Transparent)

function C($hex) { return [System.Drawing.ColorTranslator]::FromHtml($hex) }
$ink = C '#2b1d17'
function Shade($c, $k) { return [System.Drawing.Color]::FromArgb(255, [Math]::Min(255, [int]($c.R * $k)), [Math]::Min(255, [int]($c.G * $k)), [Math]::Min(255, [int]($c.B * $k))) }
function Pen($color, $w) { $p = New-Object System.Drawing.Pen $color, $w; $p.LineJoin = 'Round'; $p.StartCap = 'Round'; $p.EndCap = 'Round'; return $p }
$white = Pen ([System.Drawing.Color]::White) 30
$line = Pen $ink 8
$thin = Pen $ink 5

# Each shape: @{ path = GraphicsPath; fill = color or $null; line = pen or $null }
function Ellipse($x, $y, $w, $h) { $p = New-Object System.Drawing.Drawing2D.GraphicsPath; $p.AddEllipse([single]$x, [single]$y, [single]$w, [single]$h); return $p }
function Poly($pts) { $p = New-Object System.Drawing.Drawing2D.GraphicsPath; $arr = @(); for ($i = 0; $i -lt $pts.Count; $i += 2) { $arr += New-Object System.Drawing.PointF ([single]$pts[$i]), ([single]$pts[$i + 1]) }; $p.AddPolygon([System.Drawing.PointF[]]$arr); return $p }
function Curve($pts) { $p = New-Object System.Drawing.Drawing2D.GraphicsPath; $arr = @(); for ($i = 0; $i -lt $pts.Count; $i += 2) { $arr += New-Object System.Drawing.PointF ([single]$pts[$i]), ([single]$pts[$i + 1]) }; $p.AddClosedCurve([System.Drawing.PointF[]]$arr, 0.5); return $p }
function Line($pts) { $p = New-Object System.Drawing.Drawing2D.GraphicsPath; $arr = @(); for ($i = 0; $i -lt $pts.Count; $i += 2) { $arr += New-Object System.Drawing.PointF ([single]$pts[$i]), ([single]$pts[$i + 1]) }; $p.AddCurve([System.Drawing.PointF[]]$arr, 0.5); return $p }
function RRect($x, $y, $w, $h, $r) { $p = New-Object System.Drawing.Drawing2D.GraphicsPath; $d = $r * 2; $p.AddArc([single]$x, [single]$y, [single]$d, [single]$d, 180, 90); $p.AddArc([single]($x + $w - $d), [single]$y, [single]$d, [single]$d, 270, 90); $p.AddArc([single]($x + $w - $d), [single]($y + $h - $d), [single]$d, [single]$d, 0, 90); $p.AddArc([single]$x, [single]($y + $h - $d), [single]$d, [single]$d, 90, 90); $p.CloseFigure(); return $p }
function Pie($x, $y, $w, $h, $a, $s) { $p = New-Object System.Drawing.Drawing2D.GraphicsPath; $p.AddPie([single]$x, [single]$y, [single]$w, [single]$h, [single]$a, [single]$s); return $p }
function Rot($path, $deg, $cx, $cy) { $m = New-Object System.Drawing.Drawing2D.Matrix; $m.RotateAt([single]$deg, (New-Object System.Drawing.PointF ([single]$cx), ([single]$cy))); $path.Transform($m); return $path }
function S($path, $fill, $pen) { return @{ path = $path; fill = $fill; line = $pen } }

# Draws one icon in cell (col,row). Shapes use a 0..256 local box. White outline under everything,
# then fills in order, then the dark lines; a soft drop shadow first.
function Icon($col, $row, $shapes) {
    $state = $g.Save()
    $g.TranslateTransform([single]($col * $cell), [single]($row * $cell))
    $g.TranslateTransform(6, 8)
    $shadow = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(55, 60, 40, 30)), 24
    $shadow.LineJoin = 'Round'
    foreach ($s in $shapes) { if ($s.fill -ne $null) { $g.DrawPath($shadow, $s.path) } }
    $g.TranslateTransform(-6, -8)
    foreach ($s in $shapes) { if ($s.fill -ne $null -or $s.line -ne $null) { $g.DrawPath($white, $s.path) } }
    foreach ($s in $shapes) {
        if ($s.fill -ne $null) {
            # Soft volume like the reference: lighter top-left, darker bottom-right, plus a gloss spot.
            $r = $s.path.GetBounds()
            if ($r.Width -gt 30 -and $r.Height -gt 20) {
                $box = New-Object System.Drawing.RectangleF ($r.X - 2), ($r.Y - 2), ($r.Width + 4), ($r.Height + 4)
                $b = New-Object System.Drawing.Drawing2D.LinearGradientBrush $box, (Shade $s.fill 1.18), (Shade $s.fill 0.8), ([single]60)
                $g.FillPath($b, $s.path)
                $clip = $g.Clip; $g.SetClip($s.path, 'Intersect')
                $gloss = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(95, 255, 255, 255))
                $g.FillEllipse($gloss, [single]($r.X + $r.Width * .14), [single]($r.Y + $r.Height * .1), [single]($r.Width * .3), [single]($r.Height * .22))
                $g.Clip = $clip
            } else { $b = New-Object System.Drawing.SolidBrush $s.fill; $g.FillPath($b, $s.path) }
        }
    }
    foreach ($s in $shapes) { if ($s.line -ne $null) { $g.DrawPath($s.line, $s.path) } }
    $g.Restore($state)
}

# 1 Fish: grey-blue body, pale belly, tail, fin, eye.
Icon 0 0 @(
    (S (Poly @(178, 128, 236, 84, 226, 128, 236, 172)) (C '#6f93b5') $line),
    (S (Ellipse 30 78 168 100) (C '#86aed0') $line),
    (S (Line @(52, 150, 110, 166, 168, 150)) $null $thin),
    (S (Poly @(100, 82, 126, 56, 146, 86)) (C '#6f93b5') $line),
    (S (Ellipse 58 106 22 22) (C '#ffffff') $thin),
    (S (Ellipse 64 112 10 10) $ink $null)
)
# 2 Herb: three leaves on stems, tied.
function Leaf() { return Curve @(128, 34, 170, 92, 128, 158, 86, 92) }
$leafA = Leaf
$leafB = Rot (Leaf) -38 128 158
$leafC = Rot (Leaf) 38 128 158
Icon 1 0 @(
    (S (RRect 118 150 20 70 10) (C '#4f8a3e') $line),
    (S $leafB (C '#5fa04e') $line),
    (S $leafC (C '#5fa04e') $line),
    (S $leafA (C '#7cc35e') $line),
    (S (Line @(128, 62, 128, 140)) $null $thin),
    (S (RRect 100 164 56 22 9) (C '#e0a95a') $line)
)
# 3 Clam: rounded scallop shell with ridges and a hinge.
Icon 2 0 @(
    (S (RRect 100 176 56 32 12) (C '#c08f5e') $line),
    (S (Curve @(128, 190, 60, 160, 44, 108, 74, 62, 128, 44, 182, 62, 212, 108, 196, 160)) (C '#eac69c') $line),
    (S (Line @(128, 182, 86, 76)) $null $thin),
    (S (Line @(128, 182, 128, 58)) $null $thin),
    (S (Line @(128, 182, 170, 76)) $null $thin),
    (S (Line @(128, 182, 64, 118)) $null $thin),
    (S (Line @(128, 182, 192, 118)) $null $thin)
)
# 4 Grilled fish on a plate.
Icon 3 0 @(
    (S (Ellipse 22 112 212 104) (C '#f4efe4') $line),
    (S (Poly @(178, 150, 222, 122, 214, 156, 222, 190)) (C '#c27a3a') $line),
    (S (Ellipse 42 116 150 74) (C '#d98c45') $line),
    (S (Line @(86, 124, 74, 182)) $null $thin),
    (S (Line @(118, 120, 106, 186)) $null $thin),
    (S (Line @(150, 124, 140, 184)) $null $thin),
    (S (Rot (Curve @(64, 90, 82, 108, 64, 128, 48, 108)) -30 64 120) (C '#79bf5c') $line)
)
# 5 Prepared fillet on a board.
Icon 0 1 @(
    (S (RRect 26 120 204 96 18) (C '#c79a6a') $line),
    (S (RRect 48 92 160 88 28) (C '#f2906a') $line),
    (S (Line @(84, 100, 70, 170)) $null (Pen ([System.Drawing.Color]::White) 7)),
    (S (Line @(124, 98, 110, 172)) $null (Pen ([System.Drawing.Color]::White) 7)),
    (S (Line @(164, 100, 150, 170)) $null (Pen ([System.Drawing.Color]::White) 7))
)
# 6 Herb tea: cup with handle and a leaf.
$teaLeaf = Rot (Curve @(186, 40, 206, 66, 186, 92, 166, 66)) 30 186 66
Icon 1 1 @(
    (S (Ellipse 168 112 56 60) $null (Pen $ink 10)),
    (S (Ellipse 30 196 196 34) (C '#f4efe4') $line),
    (S (Poly @(48, 100, 196, 100, 176, 206, 68, 206)) (C '#f6f1e6') $line),
    (S (Ellipse 50 88 144 30) (C '#b9cf6a') $line),
    (S $teaLeaf (C '#79bf5c') $line)
)
# 7 Soup pot with handles and steam.
Icon 2 1 @(
    (S (RRect 22 112 34 22 8) (C '#5c5a63') $line),
    (S (RRect 200 112 34 22 8) (C '#5c5a63') $line),
    (S (RRect 44 96 168 120 30) (C '#6f6d78') $line),
    (S (Ellipse 50 88 156 34) (C '#efe1b8') $line),
    (S (Line @(100, 72, 90, 52, 102, 30)) $null $thin),
    (S (Line @(150, 72, 140, 52, 152, 30)) $null $thin)
)
# 8 Soup bowl with a clam.
Icon 3 1 @(
    (S (Pie 34 46 188 176 0 180) (C '#e9dcc4') $line),
    (S (Ellipse 34 116 188 40) (C '#f5e7c0') $line),
    (S (Pie 102 96 56 56 200 140) (C '#e8c49a') $thin),
    (S (Ellipse 70 124 18 12) (C '#79bf5c') $null),
    (S (Ellipse 168 128 16 10) (C '#79bf5c') $null)
)

# --- Growth slice (2026-11-08): rows 3-4. 9 carrot, 10 mushroom, 11 rice sack, 12 carrot dish, 13 skewer,
# 14 rice pot, 15 gift box, 16 campfire. Same style as above.
Icon 0 2 @(
    (S (Rot (Curve @(128, 20, 150, 60, 128, 100, 106, 60)) -30 128 100) (C '#5fa04e') $line),
    (S (Rot (Curve @(128, 20, 150, 60, 128, 100, 106, 60)) 30 128 100) (C '#5fa04e') $line),
    (S (Curve @(128, 14, 150, 60, 128, 104, 106, 60)) (C '#7cc35e') $line),
    (S (Poly @(84, 96, 172, 96, 134, 236, 122, 236)) (C '#ef8a2f') $line),
    (S (Line @(96, 130, 150, 136)) $null $thin),
    (S (Line @(104, 166, 144, 170)) $null $thin)
)
Icon 1 2 @(
    (S (RRect 104 120 48 100 18) (C '#f1e3c4') $line),
    (S (Curve @(128, 40, 200, 70, 222, 120, 192, 134, 128, 140, 64, 134, 34, 120, 56, 70)) (C '#d8664a') $line),
    (S (Ellipse 84 72 26 20) (C '#ffffff') $null),
    (S (Ellipse 150 60 20 16) (C '#ffffff') $null),
    (S (Ellipse 120 100 18 14) (C '#ffffff') $null)
)
Icon 2 2 @(
    (S (Curve @(60, 220, 48, 120, 90, 70, 128, 50, 166, 70, 208, 120, 196, 220)) (C '#e9d8b4') $line),
    (S (RRect 100 40 56 30 10) (C '#c79a6a') $line),
    (S (Ellipse 86 128 84 60) (C '#f8f3e6') $thin),
    (S (Ellipse 104 142 14 10) (C '#ffffff') $null),
    (S (Ellipse 128 150 14 10) (C '#ffffff') $null),
    (S (Ellipse 148 138 14 10) (C '#ffffff') $null)
)
Icon 3 2 @(
    (S (Ellipse 22 112 212 104) (C '#f4efe4') $line),
    (S (Rot (RRect 48 136 160 44 20) -8 128 158) (C '#ef8a2f') $line),
    (S (Line @(80, 146, 70, 176)) $null $thin),
    (S (Line @(120, 142, 110, 176)) $null $thin),
    (S (Line @(160, 142, 150, 176)) $null $thin),
    (S (Rot (Curve @(176, 96, 194, 114, 176, 134, 160, 114)) -30 176 126) (C '#79bf5c') $line)
)
Icon 0 3 @(
    (S (Rot (RRect 118 30 20 200 8) 30 128 130) (C '#c79a6a') $line),
    (S (Rot (Ellipse 96 60 64 44) 30 128 130) (C '#d8664a') $line),
    (S (Rot (Ellipse 96 112 64 44) 30 128 130) (C '#79bf5c') $line),
    (S (Rot (Ellipse 96 164 64 44) 30 128 130) (C '#d8664a') $line)
)
Icon 1 3 @(
    (S (RRect 22 112 34 22 8) (C '#5c5a63') $line),
    (S (RRect 200 112 34 22 8) (C '#5c5a63') $line),
    (S (RRect 44 96 168 120 30) (C '#6f6d78') $line),
    (S (Ellipse 50 88 156 34) (C '#f8f3e6') $line),
    (S (Ellipse 96 90 26 18) (C '#d8664a') $null),
    (S (Ellipse 140 94 22 14) (C '#79bf5c') $null),
    (S (Line @(100, 72, 90, 52, 102, 30)) $null $thin),
    (S (Line @(150, 72, 140, 52, 152, 30)) $null $thin)
)
Icon 2 3 @(
    (S (RRect 40 110 176 110 16) (C '#e26a7a') $line),
    (S (RRect 30 84 196 40 12) (C '#f08596') $line),
    (S (RRect 116 84 24 136 6) (C '#f6d35b') $line),
    (S (Rot (Ellipse 70 40 60 36) -20 100 58) (C '#f6d35b') $line),
    (S (Rot (Ellipse 126 40 60 36) 20 156 58) (C '#f6d35b') $line)
)
Icon 3 3 @(
    (S (Rot (RRect 40 180 176 30 12) -14 128 195) (C '#9a6334') $line),
    (S (Rot (RRect 40 180 176 30 12) 14 128 195) (C '#9a6334') $line),
    (S (Curve @(128, 30, 170, 90, 186, 150, 150, 186, 106, 186, 70, 150, 86, 90)) (C '#f08a2b') $line),
    (S (Curve @(128, 86, 154, 128, 150, 166, 128, 176, 106, 166, 102, 128)) (C '#ffd23f') $null)
)
$g.Dispose()
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output "saved $Out"
