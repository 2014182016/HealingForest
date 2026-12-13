# Draws the round HUD buttons' icons (2026-12-02, after the user's picture of a chat button): chat (blue, a speech bubble)
# at (996, 268), settings (green, a gear) at (1260, 268), cheat (purple, a lightning bolt) at (1540, 268), recipes (orange, a book) at (996, 536), 256 x 256 each, in
# AIGenerated/UI/FixedMap/fm_s1.png. FMClient.lua's R table holds their rectangles by hand (chat, hudset, hudcheat, hudbook). Run again after
# fm_atlas.ps1 has rebuilt fm_s1.png, if those places are still free (-Force redraws).
param([switch]$Force)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$dst = Join-Path $PSScriptRoot '..\..\..\Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\FixedMap\fm_s1.png'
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
        $pen.Dispose() }),
    # the neighbour book (2026-12-09): rose, a closed ring notebook with a label and lines; FMClient.lua R.hudnb
    @(1260, 536, {
        Plate '#8c2f3f' '#ff9aa6' '#e8607a'
        Poly '#ffffff' @(37, 29, 68, 29, 68, 71, 37, 71) 4          # the cover
        Poly '#e8607a' @(43.2, 27, 44.8, 27, 44.8, 73, 43.2, 73) .6  # the fold beside the rings
        foreach ($ry in 35, 45, 55, 65) { Disc '#ffffff' 35.5 $ry 4 3; Disc '#e8607a' 37.5 $ry 1.8 1.5 }   # four rings
        Poly '#e8607a' @(50, 36, 63, 36, 63, 44, 50, 44) 1.5       # the label
        $pen = New-Object System.Drawing.Pen (Html '#e8607a'), ([single](2.6 * $K)); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
        foreach ($ly in 53, 60) { $g.DrawLine($pen, (Pts @(50, $ly))[0], (Pts @(63, $ly))[0]) }
        $pen.Dispose() }),
    # building (2026-12-09): teal, a hammer leaning to the right; FMClient.lua R.hudbuild
    @(1540, 536, {
        Plate '#1f6f6a' '#7fe3d6' '#35b3a6'
        $st = $g.Save(); $g.TranslateTransform([single](50 * $K), [single](52 * $K)); $g.RotateTransform([single]40)
        Poly '#ffffff' @(-3, -10, 3, -10, 3, 24, -3, 24) 3        # the handle
        Poly '#ffffff' @(-15, -24, 15, -24, 15, -12, -15, -12) 3.5 # the head
        $g.Restore($st) }),
    # the recipe book of the counter's spot by day (2026-12-09): no plate, an open book in the colours of the spots'
    # icons, to sit in the white circle like the gathering spots and the workshop; FMClient.lua R.recipebook
    @(1716, 860, {
        Poly '#8a5a2b' @(8, 27, 50, 33, 92, 27, 92, 77, 50, 83, 8, 77) 5      # the cover
        Poly '#fff6e0' @(13, 24, 47, 30, 47, 77, 13, 71) 2                    # the pages
        Poly '#fff6e0' @(87, 24, 53, 30, 53, 77, 87, 71) 2
        $pen = New-Object System.Drawing.Pen (Html '#d2a868'), ([single](3 * $K)); $pen.StartCap = 'Round'; $pen.EndCap = 'Round'
        foreach ($ly in 39, 49, 59) {
            $g.DrawLine($pen, (Pts @(19, $ly))[0], (Pts @(41, ($ly + 4)))[0]); $g.DrawLine($pen, (Pts @(81, $ly))[0], (Pts @(59, ($ly + 4)))[0]) }
        $pen.Dispose()
        Poly '#e0452a' @(67, 27.5, 75, 26, 75, 45, 71, 41, 67, 46) 1 })        # a bookmark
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
