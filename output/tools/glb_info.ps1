# Prints what is inside a GLB: chunk sizes, images (mime, bytes), meshes. Usage: glb_info.ps1 file.glb
param([Parameter(Mandatory)][string]$Path)
$b = [IO.File]::ReadAllBytes((Resolve-Path $Path))
$jl = [BitConverter]::ToUInt32($b, 12)
$json = [Text.Encoding]::UTF8.GetString($b, 20, $jl)
$g = $json | ConvertFrom-Json
"file {0:N0} bytes, json {1:N0}" -f $b.Length, $jl
$i = 0
foreach ($im in $g.images) { $bv = $g.bufferViews[$im.bufferView]; "image {0} {1} {2:N0} bytes" -f $i, $im.mimeType, $bv.byteLength; $i++ }
"meshes {0}, accessors {1}, textures {2}, materials {3}" -f $g.meshes.Count, $g.accessors.Count, $g.textures.Count, $g.materials.Count
"extensionsUsed: " + ($g.extensionsUsed -join ',')
