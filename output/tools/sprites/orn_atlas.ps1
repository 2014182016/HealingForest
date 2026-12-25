# The charms of the camp's garland (2026-12-24, user: "출석 이벤트 편지와 인게임 보상과 함께, ... 오너먼트로 꾸밀수있게", then "이건 너무
# 크리스마스같아 캠핑장이랑 어울려야돼": no tree and no Christmas things): cuts the 24 of the Tripo sheets output/art/tripo_ui/orn_c1.png,
# orn_a1.png, orn_a2.png, orn_b1.png, orn_b2.png and the log post, the round of wood, the pouch and the letter of post_2.png into
#   AIGenerated/UI/FixedMap/fm_orn.png (1024 x 1024, FMClient texture 11 = TexOrn): 8 x 3 cells of 128, the four big ones below
#   output/art/tripo_ui/cut/orn_01.png .. orn_24.png (each alone, 128 x 128: the pictures of the charms in the camp,
#   output/tools/models/make_props.ps1). 18 to 24 are the rare ones.
# The cutter is TripoCut of tripo_menu_icons.ps1. Prints the R lines. -Preview <file>: the sheet on green.
param([string]$Preview)
$ErrorActionPreference = 'Stop'; Add-Type -AssemblyName System.Drawing, PresentationCore, WindowsBase
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path; $art = "$root\output\art\tripo_ui"; $cut = "$art\cut"; [void](New-Item -ItemType Directory -Force $cut)
$out = "$root\Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\FixedMap\fm_orn.png"
$src = [regex]::Match([IO.File]::ReadAllText("$PSScriptRoot\tripo_menu_icons.ps1"), "(?s)TypeDefinition @'\r?\n(.*?)\r?\n'@").Groups[1].Value.Replace('dist(k) < 34', 'false').Replace('if (!o[k] && !white(k))', 'if (!o[k] && !white(k) && (dist(k) < 64 || line(k)))')   # (only what looks like the sheet is flooded: a thin loop lets it in)
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition $src
# the star has a glow round its line (flooded without the look at the colour), and sheet a2 lies on a greener blue
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition $src.Replace(' && (dist(k) < 64 || line(k))', '').Replace('TripoCut', 'StarCut')
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition $src.Replace('kb = 192, kg = 150, kr = 118', 'kb = 192, kg = 160, kr = 110').Replace('TripoCut', 'TealCut')
function Read-Sheet([string]$f) {
    $s = [IO.File]::OpenRead($f); $d = [Windows.Media.Imaging.BitmapDecoder]::Create($s, 'PreservePixelFormat', 'OnLoad'); $e = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $e.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($d.Frames[0])); $m = New-Object IO.MemoryStream; $e.Save($m); $s.Close(); return (New-Object Drawing.Bitmap $m) }
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition $src.Replace("false", "dist(k) < 30").Replace("TripoCut", "HoleCut")   # (with the holes that show the sheet)
$sh = @{ a = (Read-Sheet "$art\orn_a1.png"); b = (Read-Sheet "$art\orn_b1.png"); c = (Read-Sheet "$art\orn_b2.png"); d = (Read-Sheet "$art\orn_a2.png"); e = (Read-Sheet "$art\orn_c1.png") }
$a = New-Object Drawing.Bitmap 1024, 1024, ([Drawing.Imaging.PixelFormat]::Format32bppArgb); $g = [Drawing.Graphics]::FromImage($a); $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'
$inv = [Globalization.CultureInfo]::InvariantCulture; function N($v) { ([double]$v).ToString('0.#####', $inv) }
# number, sheet, then its cell (the sheets are 4 x 3 cells of 296 x 288): x, y, w, h
$L = @(
    @('e', 95, 20, 180, 300), @('e', 370, 5, 212, 282), @('e', 618, 0, 245, 300), @('e', 915, 25, 190, 270), @('e', 12, 315, 362, 200), @('e', 385, 285, 222, 262), @('e', 630, 300, 215, 228), @('e', 895, 312, 230, 200),
    @('a', 60, 565, 205, 275), @('d', 650, 560, 190, 275), @('a', 945, 595, 175, 250), @('c', 65, 20, 170, 280), @('b', 240, 0, 340, 275), @('c', 600, 40, 265, 245), @('b', 885, 5, 245, 260), @('b', 15, 260, 260, 285),
    @('e', 890, 530, 240, 315), @('c', 605, 285, 245, 292), @('b', 60, 545, 215, 315), @('c', 350, 560, 205, 300), @('e', 70, 520, 220, 322), @('e', 358, 530, 250, 300), @('e', 645, 518, 205, 316), @('s', 875, 545, 260, 290))
$i = 0
foreach ($r in $L) {
    $c = $(if ($r[0] -eq 's') { [StarCut] } elseif ($r[0] -eq "d") { [TealCut] } elseif ($r[0] -eq "e" -and $i -ne 6) { [HoleCut] } else { [TripoCut] })::Cut($sh[$(if ($r[0] -eq 's') { 'b' } else { $r[0] })], $r[1], $r[2], $r[3], $r[4]); $k = [Math]::Min(122 / $c.Width, 122 / $c.Height); $w = $c.Width * $k; $h = $c.Height * $k
    $x = ($i % 8) * 128; $y = [Math]::Floor($i / 8) * 128
    $g.DrawImage($c, [single]($x + 64 - $w / 2), [single]($y + 64 - $h / 2), [single]$w, [single]$h)
    $o = New-Object Drawing.Bitmap 128, 128, ([Drawing.Imaging.PixelFormat]::Format32bppArgb); $q = [Drawing.Graphics]::FromImage($o); $q.InterpolationMode = 'HighQualityBicubic'; $q.DrawImage($c, [single](64 - $w / 2), [single](64 - $h / 2), [single]$w, [single]$h); $q.Dispose()
    $i++; $o.Save(("$cut\orn_{0:00}.png" -f $i))
}
'    -- orn_01 .. orn_24: cells of 128, eight in a row, from the top left (filled in by A.ornR)'
$p = Read-Sheet "$art\post_2.png"
foreach ($r in @(@('orn_post', 70, 50, 400, 480, 4, 392, 300, 360), @('orn_tag', 555, 50, 400, 480, 312, 392, 240, 300), @('orn_bag', 90, 570, 350, 410, 560, 392, 240, 280), @('orn_mail', 535, 600, 450, 350, 312, 720, 340, 280))) {
    $c = [HoleCut]::Cut($p, $r[1], $r[2], $r[3], $r[4]); $k = [Math]::Min($r[7] / $c.Width, $r[8] / $c.Height); $w = [int]($c.Width * $k); $h = [int]($c.Height * $k); $g.DrawImage($c, $r[5], $r[6], $w, $h)
    '    {0} = {{ 11, {1}, {2}, {3}, {4}, {5} }},' -f $r[0], (N ($r[5] / 1024)), (N (1 - ($r[6] + $h) / 1024)), (N ($w / 1024)), (N ($h / 1024)), (N ($w / $h)) }
# the head pins of the wardrobe (output/art/tripo_ui/acc_1.png, 3 x 3; the mushroom is not one of them): ci_pin_*
$q = Read-Sheet "$art\acc_1.png"; $i = 0
foreach ($r in @(@('sprout', 0, 0), @('berry', 1, 0), @('cream', 2, 0), @('melon', 1, 1), @('crown', 2, 1), @('donut', 0, 2), @('ribbon', 1, 2), @('star', 2, 2))) {
    $c = [HoleCut]::Cut($q, [int]($r[1] * 341.3), [int]($r[2] * 341.3), 341, 341); $k = [Math]::Min(100 / $c.Width, 100 / $c.Height); $w = [int]($c.Width * $k); $h = [int]($c.Height * $k); $x = 812 + 106 * ($i % 2); $y = 392 + 106 * [Math]::Floor($i / 2); $i++
    $g.DrawImage($c, [int]($x + (104 - $w) / 2), [int]($y + (104 - $h) / 2), $w, $h)
    '    ci_pin_{0} = {{ 11, {1}, {2}, {3}, {3}, 1 }},' -f $r[0], (N ($x / 1024)), (N (1 - ($y + 104) / 1024)), (N (104 / 1024)) }
# the paw print of the way the cat walks (2026-12-25, user: "발자국은 다시 흰색으로 바꿔주고 대신 좀 두껍게로"): fat white pads with a brown edge and a
# little depth below, at (704, 840), 160 px: u_paw
$g.SmoothingMode = "AntiAlias"; $pads = @(@(80, 106, 84, 60, 0), @(52, 119, 50, 44, -20), @(108, 119, 50, 44, 20), @(80, 92, 54, 46, 0), @(25, 70, 42, 52, -26), @(59, 35, 42, 54, -8), @(101, 35, 42, 54, 8), @(135, 70, 42, 52, 26))
foreach ($pass in @(@(7, 4, 104, 70, 38, 235), @(6, 0, 150, 104, 62, 255), @(0, 0, 255, 253, 246, 255))) {
    $br = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb($pass[5], $pass[2], $pass[3], $pass[4]))
    foreach ($p in $pads) { $st = $g.Save(); $g.TranslateTransform(704 + $p[0], 840 + $p[1] + $pass[1]); $g.RotateTransform($p[4]); $w = $p[2] + $pass[0]; $h = $p[3] + $pass[0]; $g.FillEllipse($br, [single](-$w / 2), [single](-$h / 2), [single]$w, [single]$h); $g.Restore($st) } }
# the attendance calendar (2026-12-25, user: "편지에서 출석으로 바꿔줘"): a page with the cat's paw stamped on it, white sticker rim like the
# others, at (30, 786), 232 x 232: u_att
function RoundPath([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) { $p = New-Object Drawing.Drawing2D.GraphicsPath; $d = 2 * $r; $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90); $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90); $p.CloseFigure(); return , $p }
function Col([string]$h) { return [Drawing.ColorTranslator]::FromHtml($h) }
function Grad([single]$y0, [single]$y1, [string]$a, [string]$b) { return New-Object Drawing.Drawing2D.LinearGradientBrush ((New-Object Drawing.PointF 0, ($y0 - 1)), (New-Object Drawing.PointF 0, ($y1 + 1)), (Col $a), (Col $b)) }
$st = $g.Save(); $g.TranslateTransform(30, 786)
$white = New-Object Drawing.SolidBrush (Col '#ffffff')
foreach ($q in @(72, 160)) { $g.FillPath($white, (RoundPath ($q - 17) 0 34 60 17)) }
$g.FillPath($white, (RoundPath 4 18 224 210 38))
$g.FillPath((New-Object Drawing.SolidBrush (Col '#8a5a34')), (RoundPath 14 28 204 192 30))      # the wood behind the page
$g.FillPath((Grad 34 208 '#fffaf0' '#f3e2bd'), (RoundPath 20 34 192 174 24))
$g.SetClip((RoundPath 20 34 192 174 24)); $g.FillRectangle((Grad 34 86 '#f08a5a' '#d9583a'), 20, 34, 192, 52); $g.FillRectangle((New-Object Drawing.SolidBrush (Col '#b8432a')), 20, 84, 192, 5); $g.ResetClip()
foreach ($q in @(72, 160)) { $g.FillPath((New-Object Drawing.SolidBrush (Col '#6b4424')), (RoundPath ($q - 10) 7 20 48 10)); $g.FillPath((Grad 7 50 '#d9b27a' '#a8703a'), (RoundPath ($q - 7) 10 14 42 7)) }
foreach ($pass in @(@(8, 3, '#c0561c'), @(0, 0, '#f0913e'))) {
    $br = New-Object Drawing.SolidBrush (Col $pass[2])
    foreach ($p in $pads) { $s2 = $g.Save(); $g.TranslateTransform([single](116 + ($p[0] - 80) * .66), [single](149 + ($p[1] - 78) * .66 + $pass[1])); $g.RotateTransform($p[4]); $w = $p[2] * .66 + $pass[0]; $h = $p[3] * .66 + $pass[0]; $g.FillEllipse($br, [single](-$w / 2), [single](-$h / 2), [single]$w, [single]$h); $g.Restore($s2) } }
$g.Restore($st)
'    u_att = {{ 11, {0}, {1}, {2}, {2}, 1 }},' -f (N (30 / 1024)), (N (1 - (786 + 232) / 1024)), (N (232 / 1024))
$g.Dispose(); $a.Save($out, [Drawing.Imaging.ImageFormat]::Png)
if ($Preview) { $v = New-Object Drawing.Bitmap 1024, 1024; $h2 = [Drawing.Graphics]::FromImage($v); $h2.Clear([Drawing.Color]::FromArgb(60, 100, 60)); $h2.DrawImage($a, 0, 0, 1024, 1024); $h2.Dispose(); $v.Save($Preview) }
