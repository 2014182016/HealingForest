# Builds UI/Icons/cr_pin_atlas.png: world-pin icons for stations without an ingredient/dish icon, same 4x2 x 256 px
# cell layout and look as make_icon_atlas.ps1 (flat fill, dark line, thick white outline) so CRGameplayClient can use
# the same uvRect math. Cells: 1 ingredient storage (Depot), 2 menu board (Board), 3 guest table (Table*),
# 4 ingredient box (Box*, while empty); the bottom row is empty.
# User request 2026-11-08: "텍스트는 제거하고 모두 그림으로 대체해줘".
# Run: powershell -ExecutionPolicy Bypass -File make_pin_atlas.ps1 <output.png>
param([string]$Out)
Add-Type -AssemblyName System.Drawing
$cell = 256
$bmp = New-Object System.Drawing.Bitmap ($cell * 4), ($cell * 2), ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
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

# 1 Ingredient storage: wooden crate with planks, a lid and a fish tail + leaf peeking out.
Icon 0 0 @(
    (S (Rot (Curve @(150, 52, 172, 74, 150, 100, 128, 74)) 25 150 76) (C '#79bf5c') $line),
    (S (Poly @(84, 96, 104, 60, 124, 70, 120, 104)) (C '#86aed0') $line),
    (S (RRect 36 96 184 120 16) (C '#c99059') $line),
    (S (RRect 28 84 200 34 12) (C '#a8703f') $line),
    (S (Line @(44, 156, 212, 156)) $null $thin),
    (S (Line @(78, 120, 78, 210)) $null $thin),
    (S (Line @(178, 120, 178, 210)) $null $thin)
)
# 2 Menu board: A-frame chalkboard with a wooden frame, legs and menu lines.
Icon 1 0 @(
    (S (Line @(70, 200, 52, 236)) $null (Pen $ink 12)),
    (S (Line @(186, 200, 204, 236)) $null (Pen $ink 12)),
    (S (RRect 38 28 180 182 18) (C '#b9824d') $line),
    (S (RRect 56 46 144 146 10) (C '#3f6b55') $null),
    (S (Line @(76, 82, 150, 82)) $null (Pen ([System.Drawing.Color]::White) 8)),
    (S (Line @(76, 118, 176, 118)) $null (Pen ([System.Drawing.Color]::White) 8)),
    (S (Line @(76, 154, 138, 154)) $null (Pen ([System.Drawing.Color]::White) 8)),
    (S (Ellipse 158 70 26 26) (C '#ffd36a') $thin)
)
# 3 Guest table: round wooden top on a post with two stools.
Icon 2 0 @(
    (S (RRect 30 150 48 26 10) (C '#a8703f') $line),
    (S (RRect 178 150 48 26 10) (C '#a8703f') $line),
    (S (RRect 112 120 32 96 10) (C '#8a5a33') $line),
    (S (RRect 76 200 104 22 10) (C '#8a5a33') $line),
    (S (Ellipse 34 70 188 70) (C '#d9a066') $line),
    (S (Ellipse 112 84 34 22) (C '#f4efe4') $thin)
)
# 4 Ingredient box: woven basket with a handle (the box's own badge shows what is inside once filled).
Icon 3 0 @(
    (S (Line @(66, 110, 128, 40, 190, 110)) $null (Pen $ink 14)),
    (S (Poly @(34, 104, 222, 104, 198, 216, 58, 216)) (C '#d8a660') $line),
    (S (RRect 26 92 204 30 12) (C '#b9824d') $line),
    (S (Line @(52, 152, 204, 152)) $null $thin),
    (S (Line @(60, 184, 196, 184)) $null $thin),
    (S (Line @(96, 126, 104, 212)) $null $thin),
    (S (Line @(160, 126, 152, 212)) $null $thin)
)

$g.Dispose()
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output "saved $Out"
