# Ground-decoration tiles as the prototype (camp3d_game.html) draws them: each kind a picture laid flat, 4 variants of
# 돌길 / 풀숲 / 꽃밭 / 모래길 (GTILE, rendered from the prototype's own drawing code to PNG) and 흙길 as the painting's
# brown patch (the same picture as tile_plot). Size in ground units = picture pixels x (32/1280 across, 23.5/720 deep),
# the prototype's PXX / PXZ. Variant 1 keeps the existing model (tile_<kind>, its GUIDs); variants 2-4 are new
# (tile_<kind>_<v>). Each gets a transparent material copied from tile_plot's, so tiles never fight the ground.
# The pictures may be drawn larger than the prototype's pixels (2026-11-23: 4x, for a sharp image); the tile's size on
# the ground stays the prototype's.
# Usage: make_ground_tiles.ps1 -Pics <folder with HF3D_tile_<kind>[_v].png>
param([Parameter(Mandatory)][string]$Pics)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = (Resolve-Path "$here\..\..\..").Path
$root = Join-Path $repo 'Assets\Vulcanus\MyAssets\HealingForest\Models\Camp3D'
$utf8 = New-Object Text.UTF8Encoding($false)
$inv = [Globalization.CultureInfo]::InvariantCulture
function Num([double]$v) { $v.ToString('0.#####', $inv) }
function Guid-Of([string]$file, [string]$body) {
    $meta = "$file.meta"
    if (Test-Path $meta) { $m = Select-String -Path $meta -Pattern '^guid: ([0-9a-f]{32})'; if ($m) { return $m.Matches[0].Groups[1].Value } }
    $g = [guid]::NewGuid().ToString('N')
    [IO.File]::WriteAllText($meta, "fileFormatVersion: 2`nguid: $g`n$body", $utf8)
    return $g
}
$plotDir = Join-Path $root 'tile_plot'
$matTpl = (Get-Content (Join-Path $plotDir 'Materials\HF3D_tile_plot.mat') -Raw) -replace "`r`n", "`n"
$plotTex = (Select-String -Path (Join-Path $plotDir 'HF3D_tile_plot.png.meta') -Pattern '^guid: ([0-9a-f]{32})').Matches[0].Groups[1].Value
$pngMetaTpl = ((Get-Content (Join-Path $plotDir 'HF3D_tile_plot.png.meta') -Raw) -replace "`r`n", "`n") -replace '^fileFormatVersion: 2\nguid: [0-9a-f]{32}\n', ''
$prefabTpl = (Get-Content (Join-Path $root 'tile_path\HF3D_tile_path.prefab') -Raw) -replace "`r`n", "`n"
$tplObj = (Select-String -Path (Join-Path $root 'tile_path\HF3D_tile_path.obj.meta') -Pattern '^guid: ([0-9a-f]{32})').Matches[0].Groups[1].Value
$PXX = 32 / 1280; $PXZ = 23.5 / 720
# kind -> picture size in prototype pixels, variants
$kinds = [ordered]@{ path = @(96, (96 * 273 / 461), 1); stonepath = @(100, 64, 4); grass = @(90, 60, 4); flowers = @(90, 60, 4); sand = @(100, 64, 4) }
foreach ($k in $kinds.Keys) {
    $w = $kinds[$k][0] * $PXX / 2; $d = $kinds[$k][1] * $PXZ / 2
    for ($v = 1; $v -le $kinds[$k][2]; $v++) {
        $name = if ($v -eq 1) { "HF3D_tile_$k" } else { "HF3D_tile_${k}_$v" }
        $dir = Join-Path $root ($name -replace '^HF3D_', '')
        New-Item -ItemType Directory -Force (Join-Path $dir 'Materials') | Out-Null
        foreach ($f in @($dir, (Join-Path $dir 'Materials'))) { if (-not (Test-Path "$f.meta")) { [void](Guid-Of $f "folderAsset: yes`nDefaultImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n") } }
        # the picture (흙길: the patch of tile_plot)
        $png = Join-Path $dir "$name.png"
        $src = if ($k -eq 'path') { Join-Path $plotDir 'HF3D_tile_plot.png' } else { Join-Path $Pics "$name.png" }
        Copy-Item $src $png -Force
        $tex = Guid-Of $png $pngMetaTpl
        # one flat quad laid out as tile_plot's (same corners and UVs), at the picture's size
        $obj = "mtllib $name.mtl`no $name`nusemtl $name`nv $(Num $w) 0 $(Num $d)`nv $(Num (-$w)) 0 $(Num $d)`nv $(Num (-$w)) 0 $(Num (-$d))`nv $(Num $w) 0 $(Num (-$d))`nvt 0 1`nvt 1 1`nvt 1 0`nvt 0 0`nvn 0 1 0`nf 1/1/1 2/2/1 3/3/1`nf 1/1/1 3/3/1 4/4/1`nf 3/3/1 2/2/1 1/1/1`nf 4/4/1 3/3/1 1/1/1`n"
        [IO.File]::WriteAllText((Join-Path $dir "$name.obj"), $obj, $utf8)
        [IO.File]::WriteAllText((Join-Path $dir "$name.mtl"), "newmtl $name`nKd 1 1 1`nKa 0 0 0`nKs 0 0 0`nmap_Kd $name.png`n", $utf8)
        $og = Guid-Of (Join-Path $dir "$name.obj") ''
        [void](Guid-Of (Join-Path $dir "$name.mtl") "DefaultImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
        # the material the importer finds by the picture's name: tile_plot's (transparent) with this picture
        $mat = Join-Path $dir "Materials\$name.mat"
        [IO.File]::WriteAllText($mat, (($matTpl -replace 'm_Name: HF3D_tile_plot', "m_Name: $name") -replace $plotTex, $tex), $utf8)
        [void](Guid-Of $mat "NativeFormatImporter:`n  externalObjects: {}`n  mainObjectFileID: 2100000`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
        # the prefab: a new one for a new variant (variant 1 keeps its own)
        $pf = Join-Path $dir "$name.prefab"
        if (-not (Test-Path $pf)) {
            [IO.File]::WriteAllText($pf, ($prefabTpl -replace $tplObj, $og -replace 'HF3D_tile_path', $name), $utf8)
            [void](Guid-Of $pf "PrefabImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
        }
        "$name $(Num ($w * 2)) x $(Num ($d * 2))"
    }
}
