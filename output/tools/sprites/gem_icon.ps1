# Draws the gem shop's gem (2026-12-02, same shape as #tshop in output/prototype/camp3d_game.html) into the free place
# (1540, 4), 256 x 256, of AIGenerated/UI/FixedMap/fm_s1.png. FMClient.lua's R table holds its rectangle by hand (gem).
# Run again after fm_atlas.ps1 has rebuilt fm_s1.png, if that place is still free (it stops when it is not; -Force redraws).
param([switch]$Force)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$dst = Join-Path $PSScriptRoot '..\..\..\Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\FixedMap\fm_s1.png'
$dst = (Resolve-Path $dst).Path; $X = 1540; $Y = 4; $N = 256; $K = $N / 100
function Html([string]$s) { [System.Drawing.ColorTranslator]::FromHtml($s) }
function Pts([double[]]$v) { $o = @(); for ($i = 0; $i -lt $v.Count; $i += 2) { $o += New-Object System.Drawing.PointF ([single]($v[$i] * $K)), ([single]($v[$i + 1] * $K)) }; , ([System.Drawing.PointF[]]$o) }
$ms = New-Object System.IO.MemoryStream (, [System.IO.File]::ReadAllBytes($dst))
$src = New-Object System.Drawing.Bitmap $ms
for ($j = 0; $j -lt $N; $j += 2) { for ($i = 0; $i -lt $N; $i += 2) { if (-not $Force -and $src.GetPixel($X + $i, $Y + $j).A -ne 0) { throw "place not free at $($X + $i),$($Y + $j)" } } }
$gem = New-Object System.Drawing.Bitmap $N, $N, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($gem); $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
foreach ($f in @(@('#b4ecf9', @(22, 7, 5, 32, 30, 32)), @('#5cc4ec', @(22, 7, 50, 7, 30, 32)), @('#e2f9ff', @(50, 7, 30, 32, 70, 32)),
        @('#5cc4ec', @(50, 7, 78, 7, 70, 32)), @('#b4ecf9', @(78, 7, 95, 32, 70, 32)), @('#3fb0e0', @(5, 32, 30, 32, 50, 93)),
        @('#8fdcf5', @(30, 32, 70, 32, 50, 93)), @('#3fb0e0', @(70, 32, 95, 32, 50, 93)))) {
    $b = New-Object System.Drawing.SolidBrush (Html $f[0]); $g.FillPolygon($b, (Pts $f[1])); $b.Dispose() }
$pen = New-Object System.Drawing.Pen (Html '#5a2a10'), ([single](3 * $K)); $pen.LineJoin = 'Round'
foreach ($l in @(@(5, 32, 95, 32), @(22, 7, 30, 32, 50, 93, 70, 32, 78, 7), @(30, 32, 50, 7, 70, 32))) { $g.DrawLines($pen, (Pts $l)) }
$pen.Width = [single](7 * $K); $g.DrawPolygon($pen, (Pts @(22, 7, 78, 7, 95, 32, 50, 93, 5, 32))); $pen.Dispose(); $g.Dispose()
# copy the gem's pixels in as they are; every other pixel keeps its value
$rect = New-Object System.Drawing.Rectangle 0, 0, $src.Width, $src.Height; $fmt = [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
$d = $src.LockBits($rect, 'ReadWrite', $fmt); $e = $gem.LockBits((New-Object System.Drawing.Rectangle 0, 0, $N, $N), 'ReadOnly', $fmt)
$row = New-Object byte[] ($N * 4)
for ($j = 0; $j -lt $N; $j++) {
    [Runtime.InteropServices.Marshal]::Copy([IntPtr]($e.Scan0.ToInt64() + $j * $e.Stride), $row, 0, $row.Length)
    [Runtime.InteropServices.Marshal]::Copy($row, 0, [IntPtr]($d.Scan0.ToInt64() + ($Y + $j) * $d.Stride + $X * 4), $row.Length) }
$src.UnlockBits($d); $gem.UnlockBits($e)
$src.Save($dst, [System.Drawing.Imaging.ImageFormat]::Png); $src.Dispose(); $gem.Dispose(); $ms.Dispose()
'gem drawn at {0},{1}' -f $X, $Y
