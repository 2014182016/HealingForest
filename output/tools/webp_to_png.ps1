# Convert WebP (or any image Windows can decode) to real PNG with the WPF codecs.
# Usage: webp_to_png.ps1 -In <file> -Out <file.png>
param([Parameter(Mandatory)][string]$In, [Parameter(Mandatory)][string]$Out)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore
$fs = [IO.File]::OpenRead((Resolve-Path $In))
try {
    $dec = [Windows.Media.Imaging.BitmapDecoder]::Create($fs, [Windows.Media.Imaging.BitmapCreateOptions]::PreservePixelFormat, [Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
    $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add($dec.Frames[0])
    $os = [IO.File]::Create($Out)
    try { $enc.Save($os) } finally { $os.Close() }
} finally { $fs.Close() }
