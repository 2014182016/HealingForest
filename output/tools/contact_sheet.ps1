# Labelled contact sheet of images. Usage: contact_sheet.ps1 -Out sheet.jpg -Cols 4 -Cell 300 a.png b.png ...
param([Parameter(Mandatory)][string]$Out, [int]$Cols = 4, [int]$Cell = 300, [Parameter(ValueFromRemainingArguments)][string[]]$Files)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$rows = [math]::Ceiling($Files.Count / $Cols); $lab = 22
$bmp = New-Object Drawing.Bitmap ($Cols * $Cell), ($rows * ($Cell + $lab))
$g = [Drawing.Graphics]::FromImage($bmp); $g.Clear([Drawing.Color]::FromArgb(60, 60, 60))
$g.InterpolationMode = 'HighQualityBicubic'
$font = New-Object Drawing.Font 'Arial', 11
for ($i = 0; $i -lt $Files.Count; $i++) {
    $x = ($i % $Cols) * $Cell; $y = [math]::Floor($i / $Cols) * ($Cell + $lab)
    $im = [Drawing.Image]::FromFile((Resolve-Path $Files[$i]))
    $g.DrawString([IO.Path]::GetFileNameWithoutExtension($Files[$i]), $font, [Drawing.Brushes]::White, $x + 4, $y + 3)
    $g.DrawImage($im, $x, $y + $lab, $Cell, $Cell); $im.Dispose()
}
$bmp.Save($Out, [Drawing.Imaging.ImageFormat]::Jpeg); $g.Dispose(); $bmp.Dispose()
