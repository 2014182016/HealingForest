# Packs the opening cutscene (the grandmother's diary, output/art/intro) into two textures for FMClient:
#   AIGenerated/UI/FixedMap/fm_intro.jpg      4096 x 2304 (texture 8 = TexIntro)
#     rows 0-2, 3 columns of 1365 x 768: the seven scenes intro_0..6 (cells 0..6);
#     right of scene 6 (x 1365.., y 1536..): the page-turn frames flip_1a, 2a..5b at 546 x 307 (5 x 2 slots; a missing file is skipped)
#   AIGenerated/UI/FixedMap/fm_intro_stk.png  1024 x 128 (texture 9 = TexIntroStk): the nine neighbour stickers at their own size (alpha)
# and prints the rectangle table pasted into FMClient.lua (R entries {tex, u, v, uw, vh, aspect}, v counted from the bottom
# like the other atlases).
# Usage (repository root): powershell -File output/tools/sprites/intro_atlas.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$src = Join-Path $root 'output\art\intro'
$dir = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\UI\FixedMap'
$inv = [System.Globalization.CultureInfo]::InvariantCulture
function Num([double]$v) { return $v.ToString('0.#####', $inv) }
$lines = New-Object System.Collections.Generic.List[string]
function NewSheet([int]$w, [int]$h) {
    $b = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($b)
    $g.InterpolationMode = 'HighQualityBicubic'; $g.SmoothingMode = 'AntiAlias'; $g.PixelOffsetMode = 'HighQuality'
    $g.Clear([System.Drawing.Color]::FromArgb(0, 0, 0, 0)); return @($b, $g)
}
function Put($g, [int]$tex, [int]$TW, [int]$TH, $name, $file, [int]$x, [int]$y, [int]$w, [int]$h, [int]$inset) {
    $img = [System.Drawing.Image]::FromFile($file)
    $g.DrawImage($img, (New-Object System.Drawing.Rectangle $x, $y, $w, $h)); $img.Dispose()
    $ix = $x + $inset; $iy = $y + $inset; $iw = $w - 2 * $inset; $ih = $h - 2 * $inset
    $lines.Add(('    {0} = {{ {1}, {2}, {3}, {4}, {5}, {6} }},' -f $name, $tex, (Num ($ix / $TW)), (Num (($TH - $iy - $ih) / $TH)), (Num ($iw / $TW)), (Num ($ih / $TH)), (Num ($iw / $ih))))
}
# ---- scenes and page turns ----
$s = NewSheet 4096 2304; $bmp = $s[0]; $gfx = $s[1]
$gfx.Clear([System.Drawing.Color]::Black)
$scenes = 'intro_0_table', 'intro_1_arrival', 'intro_2_kitchen', 'intro_3_village', 'intro_4_faded', 'intro_5_empty', 'intro_6_island'
for ($k = 0; $k -lt 7; $k++) { Put $gfx 8 4096 2304 "intro_$k" (Join-Path $src ($scenes[$k] + '.png')) (($k % 3) * 1365) ([math]::Floor($k / 3) * 768) 1365 768 1 }
$flips = 'flip_1a', 'flip_2a', 'flip_2b', 'flip_3a', 'flip_3b', 'flip_4a', 'flip_4b', 'flip_5a', 'flip_5b'
$j = 0
foreach ($fl in $flips) {
    $f = Join-Path $src ($fl + '.png'); if (-not (Test-Path $f)) { Write-Warning "missing $fl"; continue }
    Put $gfx 8 4096 2304 ("intro_" + $fl) $f (1365 + ($j % 5) * 546) (1536 + [math]::Floor($j / 5) * 384) 546 307 1; $j++
}
$gfx.Dispose()
$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters 1
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), ([long]88)
$bmp.Save((Join-Path $dir 'fm_intro.jpg'), $codec, $ep); $bmp.Dispose()
# ---- stickers ----
$s = NewSheet 1024 128; $bmp = $s[0]; $gfx = $s[1]; $x = 4
foreach ($n in 'cat', 'penguin', 'otter', 'rabbit', 'bear', 'raccoon', 'owl', 'fox', 'squirrel') {
    $f = Join-Path $src "stickers\$n.png"; $img = [System.Drawing.Image]::FromFile($f); $w = $img.Width; $h = $img.Height; $img.Dispose()
    Put $gfx 9 1024 128 "intro_stk_$n" $f $x 8 $w $h 0; $x += $w + 8
}
$gfx.Dispose(); $bmp.Save((Join-Path $dir 'fm_intro_stk.png'), [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
$lines | ForEach-Object { $_ }
