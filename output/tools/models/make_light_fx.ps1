# The light of the camp that Lua cannot make from nothing (2026-12-24, user: "게임은 그대로 두고 빛만 손봐 줘 ... 하나씩 켜고 끌 수 있게"):
#   Models/LightFX/HF3D_vol_*.asset   URP volume profiles, one job each: bloom, colour grading, vignette, by day and by night,
#                                     and vol_bloom_0 (no bloom at all: the engine's own global volume has some)
#   Models/LightFX/HF3D_LightFX.prefab  under HF3D_World: the Entities vol_* (a local Volume with a tiny trigger ball) and mk_*
#                                     (an empty MeshRenderer that holds a shared material, so FMView3D can give it a colour)
# How strong a local Volume is depends on how far its ball is from the camera: 1 - (d / blendDistance)^2 (URP VolumeManager).
# FMView3D holds each ball above the camera at the distance that gives the wanted strength: no switch, no jump at dusk.
# Unity-native feature (Volume, VolumeProfile): the Editor MCP cannot add it, so the files are written here.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$dir = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\Models\LightFX'; New-Item -ItemType Directory -Force $dir | Out-Null
$utf8 = New-Object Text.UTF8Encoding($false); $md5 = [Security.Cryptography.MD5]::Create()
function Id([string]$k) { $v = [BitConverter]::ToInt64($md5.ComputeHash([Text.Encoding]::UTF8.GetBytes("lightfx|$k")), 0) -band 0x3FFFFFFFFFFFFFFF; if ($v -lt 1000000) { $v += 1000000 }; return "$v" }
function Guid-Of([string]$file, [string]$imp) { $m = "$file.meta"; if (Test-Path $m) { return (Select-String -Path $m -Pattern '^guid: (\w+)').Matches[0].Groups[1].Value }
    $g = [guid]::NewGuid().ToString('N'); [IO.File]::WriteAllText($m, "fileFormatVersion: 2`nguid: $g`n$imp  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n", $utf8); return $g }
$SC = @{ Bloom = '0b2db86121404754db890f4c8dfe81b2'; Vignette = '899c54efeace73346a0a16faa3afe726'; ColorAdjustments = '66f335fb1ffd8684294ad653bf1c7564'; SplitToning = '70afe9e12c7a7ed47911bb608a23a8ff'; WhiteBalance = '221518ef91623a7438a71fef23660601' }
$P = [ordered]@{
    vol_bloom_0 = @{ Bloom = [ordered]@{ intensity = '0' } }
    vol_bloom_d = @{ Bloom = [ordered]@{ threshold = '0.82'; intensity = '1.5'; scatter = '0.72'; tint = '{r: 1, g: 0.95, b: 0.82, a: 1}' } }
    vol_bloom_n = @{ Bloom = [ordered]@{ threshold = '0.62'; intensity = '2.6'; scatter = '0.78'; tint = '{r: 1, g: 0.88, b: 0.68, a: 1}' } }
    vol_grade_d = @{ SplitToning = [ordered]@{ shadows = '{r: 0.42, g: 0.48, b: 0.6, a: 1}'; highlights = '{r: 0.6, g: 0.52, b: 0.43, a: 1}'; balance = '5' }; ColorAdjustments = [ordered]@{ contrast = '8'; saturation = '2' }; WhiteBalance = [ordered]@{ temperature = '3' } }
    vol_grade_n = @{ SplitToning = [ordered]@{ shadows = '{r: 0.36, g: 0.44, b: 0.68, a: 1}'; highlights = '{r: 0.74, g: 0.54, b: 0.34, a: 1}'; balance = '0' }; ColorAdjustments = [ordered]@{ postExposure = '0.35'; contrast = '2'; saturation = '8' }; WhiteBalance = [ordered]@{ temperature = '4' } }
    vol_vig_d = @{ Vignette = [ordered]@{ color = '{r: 0.05, g: 0.06, b: 0.03, a: 1}'; intensity = '0.32'; smoothness = '0.42' } }
    vol_vig_n = @{ Vignette = [ordered]@{ color = '{r: 0.01, g: 0.02, b: 0.07, a: 1}'; intensity = '0.38'; smoothness = '0.46' } } }
$head = "  m_ObjectHideFlags: 0`n  m_CorrespondingSourceObject: {fileID: 0}`n  m_PrefabInstance: {fileID: 0}`n  m_PrefabAsset: {fileID: 0}`n"
$yaml = "%YAML 1.1`n%TAG !u! tag:unity3d.com,2011:`n"; $prof = @{}
foreach ($n in $P.Keys) {
    $t = $yaml; $ids = @()
    foreach ($c in $P[$n].Keys) { $i = Id "$n|$c"; $ids += $i
        $t += "--- !u!114 &$i`nMonoBehaviour:`n" + ($head -replace 'HideFlags: 0', 'HideFlags: 3') + "  m_GameObject: {fileID: 0}`n  m_Enabled: 1`n  m_EditorHideFlags: 0`n  m_Script: {fileID: 11500000, guid: $($SC[$c]), type: 3}`n  m_Name: $c`n  m_EditorClassIdentifier: `n  active: 1`n"
        foreach ($f in $P[$n][$c].Keys) { $t += "  ${f}:`n    m_OverrideState: 1`n    m_Value: $($P[$n][$c][$f])`n" } }
    $t += "--- !u!114 &11400000`nMonoBehaviour:`n${head}  m_GameObject: {fileID: 0}`n  m_Enabled: 1`n  m_EditorHideFlags: 0`n  m_Script: {fileID: 11500000, guid: d7fd9488000d3734a9e00ee676215985, type: 3}`n  m_Name: HF3D_$n`n  m_EditorClassIdentifier: `n  components:`n" + (($ids | % { "  - {fileID: $_}`n" }) -join '')
    $file = Join-Path $dir "HF3D_$n.asset"; [IO.File]::WriteAllText($file, $t, $utf8); $prof[$n] = Guid-Of $file "NativeFormatImporter:`n  mainObjectFileID: 11400000`n" }
$WO = '{fileID: -418092222, guid: 8ac59772327e27a41b98b1bc5f1c9381, type: 3}'
$models = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\Models'
function MatGuid([string]$f) { return (Select-String -Path "$f.meta" -Pattern '^guid: (\w+)').Matches[0].Groups[1].Value }
$MK = [ordered]@{ mk_rim = MatGuid "$models\Characters\HF3D_rim.mat"; mk_ray = MatGuid "$models\Camp3D\ray\Materials\HF3D_ray.mat"; mk_spark = MatGuid "$models\Camp3D\spark\Materials\HF3D_spark.mat"; mk_long = MatGuid "$models\Camp3D\fx_long\Materials\HF3D_fx_long.mat" }
$t = $yaml; $rg = Id 'root|go'; $rt = Id 'root|tr'; $rm = Id 'root|mb'; $kt = @(); $km = @()
function Ent([string]$name, [string]$go, [string]$tr, [string]$mb, $extra, [string]$father, [string]$pmb, $kidT, $kidM) {
    $comps = (@($tr, $mb) + $extra | % { "  - component: {fileID: $_}`n" }) -join ''
    $ct = if ($kidT) { "  m_Children:`n" + (($kidT | % { "  - {fileID: $_}`n" }) -join '') } else { "  m_Children: []`n" }
    $cm = if ($kidM) { "  _children:`n" + (($kidM | % { "  - {fileID: $_}`n" }) -join '') } else { "  _children: []`n" }
    return "--- !u!1 &$go`nGameObject:`n${head}  serializedVersion: 6`n  m_Component:`n$comps  m_Layer: 0`n  m_Name: $name`n  m_TagString: Untagged`n  m_Icon: {fileID: 0}`n  m_NavMeshLayer: 0`n  m_StaticEditorFlags: 0`n  m_IsActive: 1`n" +
        "--- !u!4 &$tr`nTransform:`n${head}  m_GameObject: {fileID: $go}`n  serializedVersion: 2`n  m_LocalRotation: {x: 0, y: 0, z: 0, w: 1}`n  m_LocalPosition: {x: 0, y: $(if ($name -like 'vol_*') { 400 } else { 0 }), z: 0}`n  m_LocalScale: {x: 1, y: 1, z: 1}`n  m_ConstrainProportionsScale: 0`n$ct  m_Father: {fileID: $father}`n  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}`n" +
        "--- !u!114 &$mb`nMonoBehaviour:`n${head}  m_GameObject: {fileID: $go}`n  m_Enabled: 1`n  m_EditorHideFlags: 0`n  m_Script: $WO`n  m_Name: `n  m_EditorClassIdentifier: `n  _uiType: 1`n  _parent: {fileID: $pmb}`n$cm  _tags: []`n" }
$body = ''; $pr = 20
foreach ($n in $P.Keys) { $g = Id "$n|go"; $tr = Id "$n|tr"; $mb = Id "$n|mb"; $v = Id "$n|vol"; $b = Id "$n|ball"; $kt += $tr; $km += $mb; $pr++
    $body += (Ent $n $g $tr $mb @($v, $b) $rt $rm $null $null) + "--- !u!114 &$v`nMonoBehaviour:`n${head}  m_GameObject: {fileID: $g}`n  m_Enabled: 1`n  m_EditorHideFlags: 0`n  m_Script: {fileID: 11500000, guid: 172515602e62fb746b5d573b38a5fe58, type: 3}`n  m_Name: `n  m_EditorClassIdentifier: `n  m_IsGlobal: 0`n  priority: $pr`n  blendDistance: 60`n  weight: 1`n  sharedProfile: {fileID: 11400000, guid: $($prof[$n]), type: 2}`n" +
        "--- !u!135 &$b`nSphereCollider:`n${head}  m_GameObject: {fileID: $g}`n  m_Material: {fileID: 0}`n  m_IncludeLayers:`n    serializedVersion: 2`n    m_Bits: 0`n  m_ExcludeLayers:`n    serializedVersion: 2`n    m_Bits: 4294967295`n  m_LayerOverridePriority: 0`n  m_IsTrigger: 1`n  m_ProvidesContacts: 0`n  m_Enabled: 1`n  serializedVersion: 3`n  m_Radius: 0.05`n  m_Center: {x: 0, y: 0, z: 0}`n" }
$rTpl = [regex]::Match(([IO.File]::ReadAllText("$models\Characters\HF3D_guest_0.prefab") -replace "`r`n", "`n"), '(?s)--- !u!23 &').Success
foreach ($n in $MK.Keys) { $g = Id "$n|go"; $tr = Id "$n|tr"; $mb = Id "$n|mb"; $r = Id "$n|mr"; $kt += $tr; $km += $mb
    $body += (Ent $n $g $tr $mb @($r) $rt $rm $null $null) + "--- !u!23 &$r`nMeshRenderer:`n${head}  m_GameObject: {fileID: $g}`n  m_Enabled: 1`n  m_CastShadows: 0`n  m_ReceiveShadows: 0`n  m_DynamicOccludee: 1`n  m_StaticShadowCaster: 0`n  m_MotionVectors: 2`n  m_LightProbeUsage: 0`n  m_ReflectionProbeUsage: 0`n  m_RayTracingMode: 0`n  m_RayTraceProcedural: 0`n  m_RenderingLayerMask: 1`n  m_RendererPriority: 0`n  m_Materials:`n  - {fileID: 2100000, guid: $($MK[$n]), type: 2}`n  m_SortingLayerID: 0`n  m_SortingLayer: 0`n  m_SortingOrder: 0`n" }
$t += (Ent 'HF3D_LightFX' $rg $rt $rm @() '0' '0' $kt $km) + $body
$file = Join-Path $dir 'HF3D_LightFX.prefab'; [IO.File]::WriteAllText($file, $t, $utf8); [void](Guid-Of $file "PrefabImporter:`n"); [void](Guid-Of $dir "folderAsset: yes`nDefaultImporter:`n")
"profiles $($P.Count), entities $($km.Count) -> $file"
