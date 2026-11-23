# Test for glb_to_obj.ps1. Run: powershell -NoProfile -File output/tools/models/test_glb_to_obj.ps1
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = (Resolve-Path "$here\..\..\..").Path
$conv = Join-Path $here 'glb_to_obj.ps1'
$tmp = Join-Path $env:TEMP ('hf3d_glb_test_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $tmp | Out-Null
$fails = 0
function Check($name, $cond) { if ($cond) { "ok   $name" } else { "FAIL $name"; $script:fails++ } }
try {
    if (-not (Test-Path $conv)) { 'FAIL converter missing'; exit 1 }
    $line = & powershell -NoProfile -File $conv -Glb "$repo\output\prototype\ai3d_test\tripo\bench.glb" -OutDir $tmp -Name HF3D_bench | Select-Object -Last 1
    Check 'counts in line' ($line -match 'verts=13077 tris=18568')
    $ok = $line -match 'size=([\d.eE+-]+),([\d.eE+-]+),([\d.eE+-]+)'
    Check 'size' ($ok -and [Math]::Abs([double]$Matches[1] - 1) -lt .001 -and [Math]::Abs([double]$Matches[2] - .8165) -lt .001 -and [Math]::Abs([double]$Matches[3] - .5266) -lt .001)
    $obj = Get-Content "$tmp\HF3D_bench.obj"
    Check 'v lines' (($obj | Where-Object { $_.StartsWith('v ') }).Count -eq 13077)
    Check 'vt lines' (($obj | Where-Object { $_.StartsWith('vt ') }).Count -eq 13077)
    Check 'f lines' (($obj | Where-Object { $_.StartsWith('f ') }).Count -eq 18568)
    Check 'mtl names the jpg' ((Get-Content "$tmp\HF3D_bench.mtl" -Raw) -match 'map_Kd HF3D_bench\.jpg')
    Add-Type -AssemblyName System.Drawing
    $img = [Drawing.Image]::FromFile("$tmp\HF3D_bench.jpg"); $long = [Math]::Max($img.Width, $img.Height); $img.Dispose()
    Check 'texture <= 1024' ($long -le 1024 -and $long -gt 0)
    # image 0 of this file (60335 bytes) is not the base colour; a base colour picture is far from uniform
    $bmp = New-Object Drawing.Bitmap "$tmp\HF3D_bench.jpg"; $seen = @{}
    foreach ($px in 0..15) { $c = $bmp.GetPixel([int]($bmp.Width * ($px + .5) / 16), [int]($bmp.Height / 2)); $seen["$([int]($c.R/24)),$([int]($c.G/24)),$([int]($c.B/24))"] = 1 }
    $bmp.Dispose(); Check 'base colour picture (not a flat map)' ($seen.Count -ge 3)
    $bad = Join-Path $tmp 'bad.glb'; [IO.File]::WriteAllBytes($bad, [byte[]](1..12))
    $out = & powershell -NoProfile -File $conv -Glb $bad -OutDir $tmp -Name HF3D_bad 2>&1 | Out-String
    Check 'bad file: exit 1' ($LASTEXITCODE -eq 1)
    Check 'bad file: message' ($out -match 'not a GLB')
} finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
if ($fails) { "$fails failed"; exit 1 } else { 'all passed' }
