# Builds UI/Icons/cr_icon_cat_dash.png (256 px): the dash button icon in the style of the provided ZAMMYSMITH
# UI_Icon_DashAttack (one solid white shape, translucent white speed lines behind). The cat leaps left - front paws
# reaching forward under the chin, back legs stretched behind, long tail - with the player cat's chibi look: a big round
# head with small ears, a front-facing face (two eyes with a shine, small nose cut out) and a chubby body filled white.
# User requests 2026-11-08: "UI_Icon_DashAttack가 기반", leaping pose reference, "고양이 몸은 모두 흰색으로 채워주고
# 몸체와 얼굴을 이것처럼". Run: powershell -ExecutionPolicy Bypass -File make_cat_dash_icon.ps1 <output.png>
param([string]$Out)
Add-Type -AssemblyName System.Drawing
$S = 256
$bmp = New-Object System.Drawing.Bitmap $S, $S, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'; $g.Clear([System.Drawing.Color]::Transparent)
$white = [System.Drawing.Color]::FromArgb(255, 240, 240, 240)
$wb = New-Object System.Drawing.SolidBrush $white
function Pen($color, $w) { $p = New-Object System.Drawing.Pen $color, $w; $p.LineJoin = 'Round'; $p.StartCap = 'Round'; $p.EndCap = 'Round'; return $p }
function Pts($a) { $r = @(); for ($i = 0; $i -lt $a.Count; $i += 2) { $r += New-Object System.Drawing.PointF ([single]$a[$i]), ([single]$a[$i + 1]) }; return [System.Drawing.PointF[]]$r }
function Leg($x1, $y1, $x2, $y2, $w) { $g.DrawLine((Pen $white $w), $x1, $y1, $x2, $y2); $g.FillEllipse($wb, $x2 - 15, $y2 - 12, 30, 24) }
function Ear($a) { $g.FillPolygon($wb, (Pts $a)); $g.DrawPolygon((Pen $white 14), (Pts $a)) }

# Translucent speed lines behind the cat (right side), like the native icon.
$speed = Pen ([System.Drawing.Color]::FromArgb(150, 240, 240, 240)) 14
$g.DrawLine($speed, 178, 46, 230, 46); $g.DrawLine($speed, 200, 72, 244, 72); $g.DrawLine($speed, 214, 226, 248, 226)

# Long tail swept back, then back legs stretched behind, the chubby body, front paws reaching forward.
$g.DrawCurve((Pen $white 18), (Pts @(200, 130, 226, 120, 240, 100, 248, 86)), 0.5)
Leg 190 150 232 192 24
Leg 176 160 204 210 22
$st = $g.Save(); $g.TranslateTransform(156, 144); $g.RotateTransform(-12); $g.FillEllipse($wb, -60, -38, 120, 76); $g.Restore($st)
Leg 104 150 34 166 24
Leg 116 162 50 196 22
# Big round head in front with two small rounded ears.
$g.FillEllipse($wb, 26, 36, 124, 112)
Ear @(32, 76, 42, 28, 82, 48)
Ear @(96, 46, 134, 26, 146, 74)

# Face cut-outs only (the body stays solid white): two eyes looking ahead with a shine, a small nose.
$g.CompositingMode = 'SourceCopy'
$clear = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::Transparent)
$g.FillEllipse($clear, 52, 84, 22, 28); $g.FillEllipse($clear, 100, 84, 22, 28)
$g.FillEllipse($clear, 78, 118, 14, 10)
$g.CompositingMode = 'SourceOver'
$g.FillEllipse($wb, 57, 89, 9, 9); $g.FillEllipse($wb, 105, 89, 9, 9)

$g.Dispose(); $bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
Write-Output "saved $Out"
