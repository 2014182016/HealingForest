# Converts every model of models.csv (GLB -> OBJ + MTL + JPG) into Assets/.../Models/Camp3D/<id>/ and writes a wrapper
# prefab HF3D_<id>.prefab: a WorldObject root with the imported model as a nested instance, scaled to the footprint
# (w x d) or height (tall) of the table, centred on X/Z, its base at -sink.
# Usage: make_model_prefabs.ps1 [-Only id1,id2] [-Force]     (-Force converts again even when the OBJ exists)
# An existing .meta is never rewritten, so GUIDs (and Scene references) stay the same.
# -MaxTexture: the longest side a model's picture may keep (2026-11-23: 4096, the originals' own size, so the game looks
# as sharp as the prototype; it was 1024)
param([string[]]$Only, [switch]$Force, [int]$MaxTexture = 4096)
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = (Resolve-Path "$here\..\..\..").Path
# AI-generated models (every row of models.csv) live under AIGenerated\ (2026-12-13); tree_cherry stays in Models\Camp3D,
# because the game's cherry tree is the one bake_scene.ps1 -Only sakura makes there, not the Tripo one.
$dstRoot = Join-Path $repo 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\Models\Camp3D'
$ownRoot = Join-Path $repo 'Assets\Vulcanus\MyAssets\HealingForest\Models\Camp3D'
$conv = Join-Path $here 'glb_to_obj.ps1'
$inv = [Globalization.CultureInfo]::InvariantCulture
$utf8 = New-Object Text.UTF8Encoding($false)
if ($Only -and $Only.Count -eq 1) { $Only = $Only[0].Split(',') }
function Num([double]$v) { $v.ToString('0.######', $inv) }
function Meta-Guid([string]$file, [string]$extra) {
    $meta = "$file.meta"
    if (Test-Path $meta) { $m = Select-String -Path $meta -Pattern '^guid: ([0-9a-f]{32})'; if ($m) { return $m.Matches[0].Groups[1].Value } }
    $g = [guid]::NewGuid().ToString('N')
    [IO.File]::WriteAllText($meta, "fileFormatVersion: 2`nguid: $g`n$extra", $utf8)
    return $g
}
$sizes = @('id,k,sizeX,sizeY,sizeZ,tris'); $missing = @()
foreach ($row in Import-Csv (Join-Path $here 'models.csv')) {
    $id = $row.id
    if ($Only -and ($Only -notcontains $id)) { continue }
    $glb = Join-Path $repo $row.source
    if (-not (Test-Path $glb)) { $missing += $id; continue }
    $name = "HF3D_$id"; $dir = Join-Path $(if ($id -eq 'tree_cherry') { $ownRoot } else { $dstRoot }) $id
    $probe = Join-Path $env:TEMP "hf3d_probe"
    $line = & powershell -NoProfile -File $conv -Glb $glb -OutDir $probe -Name $name | Select-Object -Last 1
    if ($LASTEXITCODE -ne 0 -or $line -notmatch 'tris=(\d+) size=([^,]+),([^,]+),(\S+) min=([^,]+),([^,]+),(\S+)') { "FAILED $id : $line"; $missing += $id; continue }
    $tris = $Matches[1]
    $sx = [double]::Parse($Matches[2], $inv); $sy = [double]::Parse($Matches[3], $inv); $sz = [double]::Parse($Matches[4], $inv)
    $mnx = [double]::Parse($Matches[5], $inv); $mny = [double]::Parse($Matches[6], $inv); $mnz = [double]::Parse($Matches[7], $inv)
    if ($row.tall) { $k = [double]::Parse($row.tall, $inv) / $sy }
    else { $k = [Math]::Min([double]::Parse($row.w, $inv) / $sx, [double]::Parse($row.d, $inv) / $sz) }
    $sink = if ($row.sink) { [double]::Parse($row.sink, $inv) } else { 0 }
    # The scale and the move are baked into the vertices (overrides on the nested model were not applied by the Editor,
    # 2026-11-22): the model comes out centred on X/Z with its base at -sink, at its game size.
    $bake = & powershell -NoProfile -File $conv -Glb $glb -OutDir $dir -Name $name -MaxTexture $MaxTexture -K $k -Tx ($mnx + $sx / 2) -Ty ($mny + $sink / $k) -Tz ($mnz + $sz / 2) | Select-Object -Last 1
    if ($LASTEXITCODE -ne 0) { "FAILED $id : $bake"; $missing += $id; continue }
    $px = 0; $py = 0; $pz = 0; $kk = $k; $k = 1
    $g = Meta-Guid (Join-Path $dir "$name.obj") ''
    [void](Meta-Guid (Join-Path $dir "$name.prefab") "PrefabImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n")
    $mods = ''
    foreach ($p in @(@('m_RootOrder', '0'), @('m_LocalPosition.x', (Num $px)), @('m_LocalPosition.y', (Num $py)), @('m_LocalPosition.z', (Num $pz)),
            @('m_LocalScale.x', (Num $k)), @('m_LocalScale.y', (Num $k)), @('m_LocalScale.z', (Num $k)))) {
        $mods += "    - target: {fileID: -8679921383154817045, guid: $g, type: 3}`n      propertyPath: $($p[0])`n      value: $($p[1])`n      objectReference: {fileID: 0}`n"
    }
    $prefab = @"
%YAML 1.1
%TAG !u! tag:unity3d.com,2011:
--- !u!1 &7100000000000000001
GameObject:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  serializedVersion: 6
  m_Component:
  - component: {fileID: 7100000000000000002}
  - component: {fileID: 7100000000000000003}
  m_Layer: 0
  m_Name: $name
  m_TagString: Untagged
  m_Icon: {fileID: 0}
  m_NavMeshLayer: 0
  m_StaticEditorFlags: 0
  m_IsActive: 1
--- !u!4 &7100000000000000002
Transform:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 7100000000000000001}
  serializedVersion: 2
  m_LocalRotation: {x: 0, y: 0, z: 0, w: 1}
  m_LocalPosition: {x: 0, y: 0, z: 0}
  m_LocalScale: {x: 1, y: 1, z: 1}
  m_ConstrainProportionsScale: 0
  m_Children:
  - {fileID: 7100000000000000005}
  m_Father: {fileID: 0}
  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}
--- !u!114 &7100000000000000003
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: 7100000000000000001}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: {fileID: -418092222, guid: 8ac59772327e27a41b98b1bc5f1c9381, type: 3}
  m_Name:
  m_EditorClassIdentifier:
  _uiType: 1
  _parent: {fileID: 0}
  _children: []
  _tags: []
--- !u!1001 &7100000000000000004
PrefabInstance:
  m_ObjectHideFlags: 0
  serializedVersion: 2
  m_Modification:
    serializedVersion: 3
    m_TransformParent: {fileID: 7100000000000000002}
    m_Modifications:
$mods    - target: {fileID: 919132149155446097, guid: $g, type: 3}
      propertyPath: m_Name
      value: Model
      objectReference: {fileID: 0}
    m_RemovedComponents: []
    m_RemovedGameObjects: []
    m_AddedGameObjects: []
    m_AddedComponents: []
  m_SourcePrefab: {fileID: 100100000, guid: $g, type: 3}
--- !u!4 &7100000000000000005 stripped
Transform:
  m_CorrespondingSourceObject: {fileID: -8679921383154817045, guid: $g, type: 3}
  m_PrefabInstance: {fileID: 7100000000000000004}
  m_PrefabAsset: {fileID: 0}
"@
    [IO.File]::WriteAllText((Join-Path $dir "$name.prefab"), ($prefab -replace "`r`n", "`n") + "`n", $utf8)
    $sizes += "$id,$(Num $kk),$(Num ($sx * $kk)),$(Num ($sy * $kk)),$(Num ($sz * $kk)),$tris"
    "$id k=$(Num $kk) size=$(Num ($sx * $kk)) x $(Num ($sy * $kk)) x $(Num ($sz * $kk)) tris=$tris"
}
if (-not $Only) { [IO.File]::WriteAllLines((Join-Path $here 'model_sizes.csv'), $sizes) }
if ($missing.Count) { "MISSING: $($missing -join ', ')" }
