# Several pictures on one sheet, numbered. Usage: sheet.ps1 -Files a.png,b.png -Out sheet.png [-Cols 3] [-W 600]
param([string]$Files, [string]$Out, [int]$Cols = 3, [int]$W = 600)
Add-Type -AssemblyName System.Drawing; $f = @($Files.Split(',') | Where-Object { Test-Path $_ }); $a = [Drawing.Image]::FromFile((Resolve-Path $f[0])); $h = [int]($W * $a.Height / $a.Width); $a.Dispose()
$b = New-Object Drawing.Bitmap ($W * $Cols), ($h * [int][Math]::Ceiling($f.Count / $Cols)); $g = [Drawing.Graphics]::FromImage($b); $g.InterpolationMode = 'HighQualityBicubic'; $n = New-Object Drawing.Font 'Arial', 13, ([Drawing.FontStyle]::Bold)
for ($i = 0; $i -lt $f.Count; $i++) { $p = [Drawing.Image]::FromFile((Resolve-Path $f[$i])); $x = ($i % $Cols) * $W; $y = [int][Math]::Floor($i / $Cols) * $h; $g.DrawImage($p, $x, $y, $W, $h); $p.Dispose(); $g.DrawString([IO.Path]::GetFileNameWithoutExtension($f[$i]), $n, [Drawing.Brushes]::Red, $x + 4, $y + $h - 24) }
$b.Save((Join-Path (Get-Location) $Out)); $g.Dispose(); $b.Dispose()
