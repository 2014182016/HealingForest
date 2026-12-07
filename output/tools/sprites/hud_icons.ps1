# Draws the round HUD buttons' icons (2026-12-02, after the user's picture of a chat button): chat (blue, a speech bubble)
# at (996, 268), settings (green, a gear) at (1260, 268), cheat (purple, a lightning bolt) at (1540, 268), recipes (orange, a book) at (996, 536), 256 x 256 each, in
# UI/FixedMap/fm_s1.png. FMClient.lua's R table holds their rectangles by hand (chat, hudset, hudcheat, hudbook). Run again after
# fm_atlas.ps1 has rebuilt fm_s1.png, if those places are still free (-Force redraws).
param([switch]$Force)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$dst = Join-Path $PSScriptRoot '..\..\..\Assets\Vulcanus\MyAssets\HealingForest\UI\FixedMap\fm_s1.png'
$dst = (Resolve-Path $dst).Path; $N = 256; $K = $N / 100
function Html([string]$s) { [System.Drawing.ColorTranslator]::FromHtml($s) }
function Pts([double[]]$v) { $o = @(); for ($i = 0; $i -lt $v.Count; $i += 2) { $o += New-Object System.Drawing.PointF ([single]($v[$i] * $K)), ([single]($v[$i + 1] * $K)) }; , ([System.Drawing.PointF[]]$o) }
function Disc([string]$c, [double]$x, [double]$y, [double]$rx, [double]$ry) {
    $b = New-Object System.Drawing.SolidBrush (Html $c); $g.FillEllipse($b, [single](($x - $rx) * $K), [single](($y - $ry) * $K), [single](2 * $rx * $K), [single](2 * $ry * $K)); $b.Dispose() }
function Poly([string]$c, [double[]]$v, [double]$round) { # a filled shape with rounded corners
    $b = New-Object System.Drawing.SolidBrush (Html $c); $pen = New-Object System.Drawing.Pen $b, ([single]($round * $K)); $pen.LineJoin = 'Round'
    $g.FillPolygon($b, (Pts $v)); $g.DrawPolygon($pen, (Pts $v)); $pen.Dispose(); $b.Dispose() }
function Plate([string]$rim, [string]$ring, [string]$face) { Disc $rim 50 50 48 48; Disc $ring 50 50 42 42; Disc $face 50 50 34 34 }
$ms = New-Object System.IO.MemoryStream (, [System.IO.File]::ReadAllBytes($dst))
$src = New-Object System.Drawing.Bitmap $ms; $fmt = [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
$icons = @(
    @(996, 268, {
        Plate '#216794' '#40bbfd' '#359efa'
        Disc '#ffffff' 49.5 48 27 21   # the bubble, its tail to the lower right, three dots
        $t = New-Object System.Drawing.Drawing2D.GraphicsPath
        $t.AddBezier((Pts @(71, 60))[0], (Pts @(69, 64))[0], (Pts @(70, 67))[0], (Pts @(74, 71))[0])
        $t.AddBezier((Pts @(74, 71))[0], (Pts @(65, 71))[0], (Pts @(55, 69.5))[0], (Pts @(46, 68.8))[0])
        $t.CloseFigure(); $b = New-Object System.Drawing.SolidBrush (Html '#ffffff'); $g.FillPath($b, $t); $b.Dispose(); $t.Dispose()
        foreach ($cx in 37.5, 49.5, 61.5) { Disc '#359efa' $cx 48 4.2 4.2 } }),
    @(1260, 268, {
        Plate '#2b6b3c' '#79d66b' '#4fb352'
        for ($a = 0; $a -lt 8; $a++) { # a gear: eight teeth, a round body, a hole
            $st = $g.Save(); $g.TranslateTransform([single](50 * $K), [single](50 * $K)); $g.RotateTransform([single](45 * $a + 22.5))
            Poly '#ffffff' @(-4, -18, -2.8, -24, 2.8, -24, 4, -18) 3.5; $g.Restore($st) }
        Disc '#ffffff' 50 50 20 20; Disc '#4fb352' 50 50 8.5 8.5 }),
    @(1540, 268, {
        Plate '#54308c' '#bd8bff' '#9160e6'
        Poly '#ffffff' @(54, 26, 35, 53, 47, 53, 43.5, 74, 65, 45, 52, 45) 4 }),
    @(996, 536, {
        Plate '#9a4a14' '#ffc06a' '#f08a32'
        Poly '#ffffff' @(29, 36, 39, 33.5, 47.5, 37, 47.5, 67, 39, 63.5, 29, 66) 3   # an open book with lines on its pages
        Poly '#ffffff' @(71, 36, 61, 33.5, 52.5, 37, 52.5, 67, 61, 63.5, 71, 66) 3
        $pen = New-Object System.Drawing.Pen (Html '#f08a32'), ([single](2.8 * $K)); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
        foreach ($ly in 42, 49, 56) {
            $g.DrawLine($pen, (Pts @(33, ($ly + .3)))[0], (Pts @(42.5, ($ly + .8)))[0]); $g.DrawLine($pen, (Pts @(67, ($ly + .3)))[0], (Pts @(57.5, ($ly + .8)))[0]) }
        $pen.Dispose() })
)
foreach ($ic in $icons) {
    $X = $ic[0]; $Y = $ic[1]
    for ($j = 0; $j -lt $N; $j += 2) { for ($i = 0; $i -lt $N; $i += 2) { if (-not $Force -and $src.GetPixel($X + $i, $Y + $j).A -ne 0) { throw "place not free at $($X + $i),$($Y + $j)" } } }
    $bmp = New-Object System.Drawing.Bitmap $N, $N, $fmt
    $g = [System.Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
    & $ic[2]
    $g.Dispose()
    # copy the icon's pixels in as they are; every other pixel keeps its value
    $d = $src.LockBits((New-Object System.Drawing.Rectangle 0, 0, $src.Width, $src.Height), 'ReadWrite', $fmt)
    $e = $bmp.LockBits((New-Object System.Drawing.Rectangle 0, 0, $N, $N), 'ReadOnly', $fmt); $row = New-Object byte[] ($N * 4)
    for ($j = 0; $j -lt $N; $j++) {
        [Runtime.InteropServices.Marshal]::Copy([IntPtr]($e.Scan0.ToInt64() + $j * $e.Stride), $row, 0, $row.Length)
        [Runtime.InteropServices.Marshal]::Copy($row, 0, [IntPtr]($d.Scan0.ToInt64() + ($Y + $j) * $d.Stride + $X * 4), $row.Length) }
    $src.UnlockBits($d); $bmp.UnlockBits($e); $bmp.Dispose()
    'drawn at {0},{1}' -f $X, $Y
}
$src.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png); $src.Dispose(); $ms.Dispose()
