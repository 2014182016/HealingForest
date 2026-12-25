# Character prefabs for HealingForest3D (2026-12-01, user: "캐릭터는 Pspsps Cat 애셋 리소스 사용 · 손님은 재미스미스 기본
# 제공 펭귄에 variation").
#
#   HF3D_chibi_00 .. 09  = a full copy of Pspsps Prefab/Characters/Chibi_Cat_0X.prefab (the Suriyun asset), with
#     - a WorldObject on the root GameObject (it becomes an Entity that FMView3D clones), renamed HF3D_chibi_0X
#     - the root Animator given the asset's own controller "Pspsps Animations Check" (states Walk, IdleA, Sit, MakeA ...),
#       root motion off (the game moves the cat)
#     - every accessory of ACC as a child Entity "acc_<id>" (WorldObject, switched off) on its bone socket
#       (Head_equipment, Hand_r_equipment, Body_equipment, Hand_l_equipment), the accessory prefab nested inside it at
#       the socket's origin as the asset's Chibi_Cat_Show_Equipment does. FMView3D switches them on by name.
#   HF3D_guest_<n>       = the provided Penguin Character (AssetBox "Penguin Character", imported 2026-12-01 to
#     Assets/Vulcanus/MyAssets/Penguin_Character.prefab) cut down to its model: the GameObject holding the Animator becomes
#     the root WorldObject; the character root, Rigidbody, CapsuleCollider and figure mount/slot behaviours are dropped
#     (the guests are drawn by the client only). Each variant has its own tinted copy of Party_Penguin.mat and may wear
#     an accessory on the head point.
#
# Run: powershell -ExecutionPolicy Bypass -File output/tools/models/make_character_prefabs.ps1
# then bring the Editor forward (it imports) and instantiate the prefabs under HF3D_World/HF3D_Sources.
param([switch]$CatsOnly, [switch]$GuestsOnly, [switch]$Probe)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$psp = Join-Path $root 'Assets\Vulcanus\MyAssets\ImportAssets\Suriyun\Pspsps\Prefab'
$out = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\Models\Characters'
New-Item -ItemType Directory -Force $out | Out-Null
$utf8 = New-Object Text.UTF8Encoding($false)
$WO = '{fileID: -418092222, guid: 8ac59772327e27a41b98b1bc5f1c9381, type: 3}'   # WorldObject (same as HF3D_cat)
$CTRL = '{fileID: 9100000, guid: f16fca2a0ec03a02380019264acb2d09, type: 2}'   # Pspsps Animations Check.controller

# ---- tiny Unity YAML reader: a list of documents { cls, id, head, body } ----
function Read-Docs([string]$path) {
    $t = [IO.File]::ReadAllText($path) -replace "`r`n", "`n"
    $parts = $t -split "(?m)^(?=--- !u!)"
    $docs = New-Object System.Collections.ArrayList
    $pre = $null
    foreach ($p in $parts) {
        if (-not $p.StartsWith('--- !u!')) { $pre = $p; continue }
        $nl = $p.IndexOf("`n"); $head = $p.Substring(0, $nl); $body = $p.Substring($nl + 1)
        if ($head -notmatch '^--- !u!(\d+) &(-?\d+)') { throw "bad head $head" }
        [void]$docs.Add([pscustomobject]@{ cls = [int]$Matches[1]; id = $Matches[2]; head = $head; body = $body })
    }
    return @{ pre = $pre; docs = $docs }
}
function Write-Docs($y, [string]$path) {
    $sb = New-Object Text.StringBuilder
    [void]$sb.Append($y.pre)
    foreach ($d in $y.docs) { [void]$sb.Append($d.head + "`n" + $d.body) }
    [IO.File]::WriteAllText($path, $sb.ToString(), $utf8)
}
function Doc($y, $id) { foreach ($d in $y.docs) { if ($d.id -eq "$id") { return $d } }; return $null }
function GoByName($y, [string]$name) {
    foreach ($d in $y.docs) { if ($d.cls -eq 1 -and $d.body -match "(?m)^  m_Name: $([regex]::Escape($name))$") { return $d } }
    return $null
}
function TrOf($y, $goId) {
    foreach ($d in $y.docs) { if ($d.cls -eq 4 -and $d.body -match "(?m)^  m_GameObject: \{fileID: $goId\}") { return $d } }
    return $null
}
function RootTr($y) { foreach ($d in $y.docs) { if ($d.cls -eq 4 -and $d.body -match '(?m)^  m_Father: \{fileID: 0\}') { return $d } }; throw 'no root' }
function GoIdOf($tr) { if ($tr.body -match '(?m)^  m_GameObject: \{fileID: (-?\d+)\}') { return $Matches[1] }; throw 'no go' }
function AddChild($tr, $childId) {
    if ($tr.body -match '(?m)^  m_Children: \[\]') { $tr.body = $tr.body -replace '(?m)^  m_Children: \[\]', "  m_Children:`n  - {fileID: $childId}" }
    else { $tr.body = $tr.body -replace '(?m)^  m_Children:\n', "  m_Children:`n  - {fileID: $childId}`n" }
}
function AddComponent($go, $compId) { $go.body = $go.body -replace '(?m)^  m_Component:\n', "  m_Component:`n  - component: {fileID: $compId}`n" }
function NewMeta([string]$path, [string]$importer) {
    $meta = "$path.meta"
    if (Test-Path $meta) { return ((Get-Content $meta | Select-String 'guid: (\w+)').Matches[0].Groups[1].Value) }
    $g = [guid]::NewGuid().ToString('N')
    $body = if ($importer -eq 'mat') { "fileFormatVersion: 2`nguid: $g`nNativeFormatImporter:`n  externalObjects: {}`n  mainObjectFileID: 2100000`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n" }
            else { "fileFormatVersion: 2`nguid: $g`nPrefabImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n" }
    [IO.File]::WriteAllText($meta, $body, $utf8); return $g
}
$script:nextId = [int64]7400000000000000000
# stable ids (2026-12-01: ids counted in order shifted when faces and items were added, and the Scene's instances of the
# cats then pointed at objects of another type - "Prefab mismatch"): an id is a hash of what it is for
$md5 = [Security.Cryptography.MD5]::Create()
function NewId([string]$key) {
    if (-not $key) { $script:nextId++; return "$($script:nextId)" }
    $h = $md5.ComputeHash([Text.Encoding]::UTF8.GetBytes($key))
    $v = [BitConverter]::ToInt64($h, 0) -band 0x3FFFFFFFFFFFFFFF; if ($v -lt 1000000) { $v += 1000000 }
    return "$v"
}

# ---- accessories: id, prefab, socket, local position/rotation(euler)/scale. Hats and the like sit at the socket's
# origin (the asset's own showcase does so); tools in the right hand. ----
$ACC = @(
    @{ id = 'hat_hiking'; prefab = 'Hiking_hat_A'; socket = 'Head_equipment' },
    @{ id = 'glasses_red'; prefab = 'GrassA_Red'; socket = 'Head_equipment' },   # (GrassA_Red is a pair of red glasses, not a flower)
    @{ id = 'tool_pan'; prefab = 'Pan'; socket = 'Hand_r_equipment' },
    @{ id = 'tool_spade'; prefab = 'SpadA'; socket = 'Hand_r_equipment' },
    @{ id = 'tool_baton'; prefab = 'Baton_wood'; socket = 'Hand_r_equipment' },
    @{ id = 'tool_whirligig'; prefab = 'Whirligig_A'; socket = 'Hand_r_equipment' },
    @{ id = 'tool_fish'; prefab = 'Dried_fish'; socket = 'Hand_r_equipment' },
    @{ id = 'tool_meat'; prefab = 'MeatA'; socket = 'Hand_r_equipment' },
    @{ id = 'body_bag'; prefab = 'Bag_bread'; socket = 'Body_equipment' }
)
# Tripo-made accessories (output/art/char_acc/, models listed in output/tools/models/char_acc.csv) join here once their
# prefabs exist: @{ id = 'glasses_round'; prefab = '<path>'; socket = 'Head_equipment'; pos = ...; rot = ...; scale = ... }
$extra = Join-Path $PSScriptRoot 'char_acc.csv'
if (Test-Path $extra) {
    foreach ($r in (Import-Csv $extra)) {
        if (-not (Test-Path (Join-Path $root $r.prefab))) { Write-Host "skip $($r.id): no $($r.prefab)"; continue }
        $ACC += @{ id = $r.id; path = $r.prefab; socket = $r.socket; mpos = $r.mpos; mrot = $r.mrot; scale = $r.scale }
    }
}
function AccInfo($a) {
    $p = if ($a.path) { Join-Path $root $a.path } else { Join-Path $psp "Accessory\$($a.prefab).prefab" }
    $y = Read-Docs $p
    $tr = RootTr $y
    $guid = (Get-Content "$p.meta" | Select-String 'guid: (\w+)').Matches[0].Groups[1].Value
    return @{ guid = $guid; tr = $tr.id; go = (GoIdOf $tr) }
}
function V3([string]$s, [string]$def) { if (-not $s) { $s = $def }; $v = $s -split '[ ;]+'; return @{ x = $v[0]; y = $v[1]; z = $v[2] } }

# one accessory as a switched-off child Entity of a socket; returns the new WorldObject's id
function Add-Mount($y, $sockTr, $a, $info, $rootMb, [int]$sc = 1, [int]$on = 0) {
    $k0 = "acc|$($a.id)"; $go = NewId "$k0|go"; $tr = NewId "$k0|tr"; $mb = NewId "$k0|mb"; $pi = NewId "$k0|pi"; $st = NewId "$k0|st"
    $p = V3 $a.pos '0 0 0'; $e = V3 $a.rot '0 0 0'; $s = V3 $a.scale "$sc $sc $sc"
    # euler -> quaternion (Unity ZXY order)
    $rx = [double]$e.x * [math]::PI / 360; $ry = [double]$e.y * [math]::PI / 360; $rz = [double]$e.z * [math]::PI / 360
    $cx = [math]::Cos($rx); $sx = [math]::Sin($rx); $cy = [math]::Cos($ry); $sy = [math]::Sin($ry); $cz = [math]::Cos($rz); $sz = [math]::Sin($rz)
    $qx = $sx * $cy * $cz + $cx * $sy * $sz; $qy = $cx * $sy * $cz - $sx * $cy * $sz; $qz = $cx * $cy * $sz - $sx * $sy * $cz; $qw = $cx * $cy * $cz + $sx * $sy * $sz
    $f = [Globalization.CultureInfo]::InvariantCulture
    $q = "{x: $($qx.ToString($f)), y: $($qy.ToString($f)), z: $($qz.ToString($f)), w: $($qw.ToString($f))}"
    # a placement given in the cat's own space (char_acc.csv mpos / mrot) becomes local to the socket
    if ($a.mpos) {
        $ts = ToSocket $y $sockTr (V3 $a.mpos) (V3 $a.mrot '0 0 0')
        $p = @{ x = $ts.p.x.ToString($f); y = $ts.p.y.ToString($f); z = $ts.p.z.ToString($f) }
        $q = "{x: $($ts.q.x.ToString($f)), y: $($ts.q.y.ToString($f)), z: $($ts.q.z.ToString($f)), w: $($ts.q.w.ToString($f))}"
    }
    [void]$y.docs.Add([pscustomobject]@{ cls = 1; id = $go; head = "--- !u!1 &$go"; body = @"
GameObject:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  serializedVersion: 6
  m_Component:
  - component: {fileID: $tr}
  - component: {fileID: $mb}
  m_Layer: 0
  m_Name: acc_$($a.id)
  m_TagString: Untagged
  m_Icon: {fileID: 0}
  m_NavMeshLayer: 0
  m_StaticEditorFlags: 0
  m_IsActive: $on

"@ })
    [void]$y.docs.Add([pscustomobject]@{ cls = 4; id = $tr; head = "--- !u!4 &$tr"; body = @"
Transform:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: $go}
  serializedVersion: 2
  m_LocalRotation: $q
  m_LocalPosition: {x: $($p.x), y: $($p.y), z: $($p.z)}
  m_LocalScale: {x: $($s.x), y: $($s.y), z: $($s.z)}
  m_ConstrainProportionsScale: 0
  m_Children:
  - {fileID: $st}
  m_Father: {fileID: $($sockTr.id)}
  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}

"@ })
    [void]$y.docs.Add([pscustomobject]@{ cls = 114; id = $mb; head = "--- !u!114 &$mb"; body = @"
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: $go}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: $WO
  m_Name:
  m_EditorClassIdentifier:
  _uiType: 1
  _parent: {fileID: $rootMb}
  _children: []
  _tags: []

"@ })
    $g = $info.guid; $t = $info.tr
    $mods = ""
    foreach ($kv in @(@('m_LocalPosition.x', 0), @('m_LocalPosition.y', 0), @('m_LocalPosition.z', 0), @('m_LocalRotation.w', 1), @('m_LocalRotation.x', 0), @('m_LocalRotation.y', 0), @('m_LocalRotation.z', 0))) {
        $mods += "    - target: {fileID: $t, guid: $g, type: 3}`n      propertyPath: $($kv[0])`n      value: $($kv[1])`n      objectReference: {fileID: 0}`n"
    }
    [void]$y.docs.Add([pscustomobject]@{ cls = 1001; id = $pi; head = "--- !u!1001 &$pi"; body = @"
PrefabInstance:
  m_ObjectHideFlags: 0
  serializedVersion: 2
  m_Modification:
    serializedVersion: 3
    m_TransformParent: {fileID: $tr}
    m_Modifications:
$($mods)    m_RemovedComponents: []
    m_RemovedGameObjects: []
    m_AddedGameObjects: []
    m_AddedComponents: []
  m_SourcePrefab: {fileID: 100100000, guid: $g, type: 3}

"@ })
    [void]$y.docs.Add([pscustomobject]@{ cls = 4; id = $st; head = "--- !u!4 &$st stripped"; body = @"
Transform:
  m_CorrespondingSourceObject: {fileID: $t, guid: $g, type: 3}
  m_PrefabInstance: {fileID: $pi}
  m_PrefabAsset: {fileID: 0}

"@ })
    AddChild $sockTr $tr
    return $mb
}
function WorldObjectBody($goId, $children) {
    $ch = if ($children.Count) { "`n" + (($children | ForEach-Object { "  - {fileID: $_}" }) -join "`n") } else { ' []' }
    return @"
MonoBehaviour:
  m_ObjectHideFlags: 0
  m_CorrespondingSourceObject: {fileID: 0}
  m_PrefabInstance: {fileID: 0}
  m_PrefabAsset: {fileID: 0}
  m_GameObject: {fileID: $goId}
  m_Enabled: 1
  m_EditorHideFlags: 0
  m_Script: $WO
  m_Name:
  m_EditorClassIdentifier:
  _uiType: 1
  _parent: {fileID: 0}
  _children:$ch
  _tags: []

"@
}

# ---- rest-pose math: where a Transform of the prefab sits in the model's own space (positions, quaternions; the
# prefab's scales are all 1 on the way to the sockets) ----
function QMul($a, $b) { @{ x = $a.w * $b.x + $a.x * $b.w + $a.y * $b.z - $a.z * $b.y; y = $a.w * $b.y - $a.x * $b.z + $a.y * $b.w + $a.z * $b.x; z = $a.w * $b.z + $a.x * $b.y - $a.y * $b.x + $a.z * $b.w; w = $a.w * $b.w - $a.x * $b.x - $a.y * $b.y - $a.z * $b.z } }
function QInv($q) { @{ x = -$q.x; y = -$q.y; z = -$q.z; w = $q.w } }
function QRot($q, $v) { $p = QMul (QMul $q @{ x = $v.x; y = $v.y; z = $v.z; w = 0 }) (QInv $q); @{ x = $p.x; y = $p.y; z = $p.z } }
function QEuler($e) {
    $rx = [double]$e.x * [math]::PI / 360; $ry = [double]$e.y * [math]::PI / 360; $rz = [double]$e.z * [math]::PI / 360
    $cx = [math]::Cos($rx); $sx = [math]::Sin($rx); $cy = [math]::Cos($ry); $sy = [math]::Sin($ry); $cz = [math]::Cos($rz); $sz = [math]::Sin($rz)
    @{ x = $sx * $cy * $cz + $cx * $sy * $sz; y = $cx * $sy * $cz - $sx * $cy * $sz; z = $cx * $cy * $sz - $sx * $sy * $cz; w = $cx * $cy * $cz + $sx * $sy * $sz }
}
function Vec($body, $key) { if ($body -match "(?m)^  ${key}: \{x: ([-\deE.+]+), y: ([-\deE.+]+), z: ([-\deE.+]+)(, w: ([-\deE.+]+))?\}") { $v = @{ x = [double]$Matches[1]; y = [double]$Matches[2]; z = [double]$Matches[3] }; if ($Matches[5]) { $v.w = [double]$Matches[5] }; return $v }; throw "no $key" }
function WorldOf($y, $tr) {
    $p = Vec $tr.body 'm_LocalPosition'; $q = Vec $tr.body 'm_LocalRotation'
    if ($tr.body -match '(?m)^  m_Father: \{fileID: (-?\d+)\}' -and $Matches[1] -ne '0') {
        $w = WorldOf $y (Doc $y $Matches[1])
        $rp = QRot $w.q $p
        return @{ p = @{ x = $w.p.x + $rp.x; y = $w.p.y + $rp.y; z = $w.p.z + $rp.z }; q = (QMul $w.q $q) }
    }
    return @{ p = @{ x = 0; y = 0; z = 0 }; q = @{ x = 0; y = 0; z = 0; w = 1 } }
}
# a placement given in the model's space (mpos, mrot) as a local one under a socket
function ToSocket($y, $sockTr, $mpos, $mrot) {
    $w = WorldOf $y $sockTr; $iq = QInv $w.q
    $d = @{ x = $mpos.x - $w.p.x; y = $mpos.y - $w.p.y; z = $mpos.z - $w.p.z }
    $lp = QRot $iq $d; $lq = QMul $iq (QEuler $mrot)
    return @{ p = $lp; q = $lq }
}
if ($Probe) {
    $y = Read-Docs (Join-Path $psp "Characters/Chibi_Cat_00.prefab")
    foreach ($s in "Head_equipment", "Body_equipment", "Hand_r_equipment", "head", "neck_01", "spine_03", "pelvis") {
        $w = WorldOf $y (TrOf $y (GoByName $y $s).id); $up = QRot $w.q @{ x = 0; y = 1; z = 0 }; $fw = QRot $w.q @{ x = 0; y = 0; z = 1 }
        "{0}: p=({1:N3},{2:N3},{3:N3}) up->({4:N2},{5:N2},{6:N2}) fwd->({7:N2},{8:N2},{9:N2})" -f $s, $w.p.x, $w.p.y, $w.p.z, $up.x, $up.y, $up.z, $fw.x, $fw.y, $fw.z
    }
    exit
}
$infos = @{}
foreach ($a in $ACC) { $infos[$a.id] = AccInfo $a }

# ---- the light along the edge (2026-12-24, user: "가장자리 빛(rim light) ... 캐릭터 테두리가 밝게 빛나서 배경이랑 떨어져 보이게") ----
# "rim": a child Entity, off, with a copy of the body's renderers that draws only light added along the edge (the framework's
# own shader ZammySmith/SimpleLit, its Rim Light over a black body, blended One One. Builtin/Shader/Rim_Object looks made for
# this but feeds the world position to its Fresnel as the normal, so nothing follows the outline: seen in the Editor 2026-12-24). FMView3D switches it like the accessories and gives the one
# shared material HF3D_rim its colour (Material:SetColor), so day, night and strength need no copies. The neighbours' FBX get
# it as a second material (black = nothing added).
$RIM = @{ '' = '0 0 0 2.8' }
$RIMMAT = @{}
$rimTpl = [IO.File]::ReadAllText((Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\Models\Camp3D\hat_beanie\Materials\HF3D_hat_beanie.mat')) -replace "`r`n", "`n"
foreach ($k in $RIM.Keys) {
    $c = $RIM[$k] -split ' '; $mp = Join-Path $out "HF3D_rim$k.mat"
    $m = $rimTpl.Substring(0, $rimTpl.IndexOf("`n--- !u!114") + 1) -replace '(?m)^  m_Name: .*$', "  m_Name: HF3D_rim$k" -replace '(?m)^  m_Shader: .*$', '  m_Shader: {fileID: 4800000, guid: a4b70ac9f1695434dbce6617ba4741f0, type: 3}'
    $m = [regex]::Replace($m, '(?m)^  m_ValidKeywords:.*\n(  - .*\n)*', "  m_ValidKeywords: []`n") -replace '(?m)^  m_CustomRenderQueue: .*$', '  m_CustomRenderQueue: 3010'
    $m = $m -replace "  stringTagMap:`n    RenderType: Opaque", "  stringTagMap: {}"
    $m = [regex]::Replace($m, '(?s)    m_TexEnvs:\n.*?    m_Ints:', "    m_TexEnvs: []`n    m_Ints:")
    $m = [regex]::Replace($m, '(?s)    m_Floats:\n.*?    m_Colors:\n.*?  m_BuildTextureStacks', "    m_Floats:`n    - _BdrfFersnelRatio: 0`n    - _Blend: 2`n    - _Cull: 2`n    - _DstBlend: 1`n    - _EmissionPower: 0`n    - _RimPower: $($c[3])`n    - _Smoothness: 0`n    - _SrcBlend: 1`n    - _Surface: 1`n    - _ZWrite: 0`n    m_Colors:`n    - _BaseColor: {r: 0, g: 0, b: 0, a: 1}`n    - _RimColor: {r: $($c[0]), g: $($c[1]), b: $($c[2]), a: 1}`n    - _SpecColor: {r: 0, g: 0, b: 0, a: 1}`n  m_BuildTextureStacks")
    [IO.File]::WriteAllText($mp, $m, $utf8); $RIMMAT[$k] = NewMeta $mp 'mat'
}
function Add-Rim($y, $rtr, [string]$rootMb) {
    $made = @(); $body = @($y.docs | Where-Object { $_.cls -eq 137 -and $_.head -notmatch 'stripped' -and (Doc $y ($(if ($_.body -match '(?m)^  m_GameObject: \{fileID: (-?\d+)\}') { $Matches[1] }))).body -notmatch '(?m)^  m_Name: face_' })
    foreach ($k in $RIM.Keys) {
        $g1 = NewId "rim|$k|go"; $t1 = NewId "rim|$k|tr"; $m1 = NewId "rim|$k|mb"; $kidT = @(); $i = 0
        foreach ($s in $body) {
            $i++; $g2 = NewId "rim|$k|$i|go"; $t2 = NewId "rim|$k|$i|tr"; $r2 = NewId "rim|$k|$i|smr"; $kidT += $t2
            [void]$y.docs.Add([pscustomobject]@{ cls = 1; id = $g2; head = "--- !u!1 &$g2"; body = (PlainGo "r$i" @($t2, $r2) 1) })
            [void]$y.docs.Add([pscustomobject]@{ cls = 4; id = $t2; head = "--- !u!4 &$t2"; body = (PlainTr $g2 @() $t1) })
            $rb = $s.body -replace '(?m)^  m_GameObject: \{fileID: -?\d+\}', "  m_GameObject: {fileID: $g2}" -replace '(?m)^  m_CastShadows: \d', '  m_CastShadows: 0' -replace '(?m)^  m_ReceiveShadows: \d', '  m_ReceiveShadows: 0'
            $rb = [regex]::Replace($rb, '(?m)^  m_Materials:\n(  - .*\n)+', "  m_Materials:`n  - {fileID: 2100000, guid: $($RIMMAT[$k]), type: 2}`n")
            [void]$y.docs.Add([pscustomobject]@{ cls = 137; id = $r2; head = "--- !u!137 &$r2"; body = $rb })
        }
        [void]$y.docs.Add([pscustomobject]@{ cls = 1; id = $g1; head = "--- !u!1 &$g1"; body = (PlainGo "rim$k" @($t1, $m1) 0) })
        [void]$y.docs.Add([pscustomobject]@{ cls = 4; id = $t1; head = "--- !u!4 &$t1"; body = (PlainTr $g1 $kidT $rtr.id) })
        [void]$y.docs.Add([pscustomobject]@{ cls = 114; id = $m1; head = "--- !u!114 &$m1"; body = ((WorldObjectBody $g1 @()) -replace '_parent: \{fileID: 0\}', "_parent: {fileID: $rootMb}") })
        AddChild $rtr $t1; $made += $m1
    }
    return $made
}
function PlainGo([string]$name, $comps, [int]$on) {
    $c = ($comps | % { "  - component: {fileID: $_}`n" }) -join ''
    return "GameObject:`n  m_ObjectHideFlags: 0`n  m_CorrespondingSourceObject: {fileID: 0}`n  m_PrefabInstance: {fileID: 0}`n  m_PrefabAsset: {fileID: 0}`n  serializedVersion: 6`n  m_Component:`n$c  m_Layer: 0`n  m_Name: $name`n  m_TagString: Untagged`n  m_Icon: {fileID: 0}`n  m_NavMeshLayer: 0`n  m_StaticEditorFlags: 0`n  m_IsActive: $on`n"
}
function PlainTr([string]$go, $kids, [string]$father) {
    $c = if ($kids.Count) { "  m_Children:`n" + (($kids | % { "  - {fileID: $_}`n" }) -join '') } else { "  m_Children: []`n" }
    return "Transform:`n  m_ObjectHideFlags: 0`n  m_CorrespondingSourceObject: {fileID: 0}`n  m_PrefabInstance: {fileID: 0}`n  m_PrefabAsset: {fileID: 0}`n  m_GameObject: {fileID: $go}`n  serializedVersion: 2`n  m_LocalRotation: {x: 0, y: 0, z: 0, w: 1}`n  m_LocalPosition: {x: 0, y: 0, z: 0}`n  m_LocalScale: {x: 1, y: 1, z: 1}`n  m_ConstrainProportionsScale: 0`n$c  m_Father: {fileID: $father}`n  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}`n"
}
# the neighbours: the same FBX with the light as a second material (file ids of an FBX's parts: xxHash64 of their path)
Add-Type -TypeDefinition @'
using System; using System.Text;
public static class XXH { const ulong P1 = 11400714785074694791UL, P2 = 14029467366897019727UL, P3 = 1609587929392839161UL, P4 = 9650029242287828579UL, P5 = 2870177450012600261UL;
  static ulong R(ulong x, int r) { return (x << r) | (x >> (64 - r)); } static ulong Rd(ulong a, ulong i) { return R(a + i * P2, 31) * P1; } static ulong M(ulong a, ulong v) { a ^= Rd(0, v); return a * P1 + P4; }
  public static long H(string s) { unchecked { var b = Encoding.UTF8.GetBytes(s); int p = 0, n = b.Length; ulong h;
    if (n >= 32) { ulong v1 = P1 + P2, v2 = P2, v3 = 0, v4 = 0 - P1; while (p <= n - 32) { v1 = Rd(v1, BitConverter.ToUInt64(b, p)); v2 = Rd(v2, BitConverter.ToUInt64(b, p + 8)); v3 = Rd(v3, BitConverter.ToUInt64(b, p + 16)); v4 = Rd(v4, BitConverter.ToUInt64(b, p + 24)); p += 32; } h = R(v1, 1) + R(v2, 7) + R(v3, 12) + R(v4, 18); h = M(h, v1); h = M(h, v2); h = M(h, v3); h = M(h, v4); } else h = P5;
    h += (ulong)n; while (p + 8 <= n) { h ^= Rd(0, BitConverter.ToUInt64(b, p)); h = R(h, 27) * P1 + P4; p += 8; } if (p + 4 <= n) { h ^= BitConverter.ToUInt32(b, p) * P1; h = R(h, 23) * P2 + P3; p += 4; } while (p < n) { h ^= b[p] * P5; h = R(h, 11) * P1; p++; }
    h ^= h >> 33; h *= P2; h ^= h >> 29; h *= P3; h ^= h >> 32; return (long)h; } } }
'@
if (-not $CatsOnly -and -not $GuestsOnly) {
    $nbDir = Join-Path $root 'Assets\Vulcanus\MyAssets\HealingForest\AIGenerated\Models\Neighbors'
    foreach ($nd in (Get-ChildItem $nbDir -Directory)) {
        $id = $nd.Name; $src = [IO.File]::ReadAllText("$($nd.FullName)\HF3D_nb_$id.prefab") -replace "`r`n", "`n"; $fg = (Get-Content "$($nd.FullName)\HF3D_nb_$id.fbx.meta" | Select-String '^guid: (\w+)').Matches[0].Groups[1].Value
        $raw = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes("$($nd.FullName)\HF3D_nb_$id.fbx")); $node = [regex]::Match($raw, '([\w.]+)\x00\x01Geometry').Groups[1].Value
        if ($src -notmatch 'm_Materials\.Array\.size') {
            $mods = ''; foreach ($pre in "//RootNode/root/$node", "//RootNode/root/Armature/$node", "//RootNode/root/SmartRigArmature/$node") { $fid = [XXH]::H("Type:SkinnedMeshRenderer->$($pre)0")
                $mods += "    - target: {fileID: $fid, guid: $fg, type: 3}`n      propertyPath: m_Materials.Array.size`n      value: 2`n      objectReference: {fileID: 0}`n    - target: {fileID: $fid, guid: $fg, type: 3}`n      propertyPath: m_Materials.Array.data[1]`n      value: `n      objectReference: {fileID: 2100000, guid: $($RIMMAT['']), type: 2}`n" }
            $t = $src.Replace("    m_RemovedComponents: []`n", $mods + "    m_RemovedComponents: []`n")
            [IO.File]::WriteAllText("$($nd.FullName)\HF3D_nb_$id.prefab", $t, $utf8); Write-Host "HF3D_nb_$id rim, node $node"
        }
    }
}

# ---- the ten cats ----
# faces offered in the wardrobe (Pspsps Textures/Emotions T_Chibi_Emo_XX); 03 is the asset's default face
$FACES = @('03', '04', '06', '08', '11', '13', '14', '15', '20', '22')
$emoDir = Join-Path $root 'Assets\Vulcanus\MyAssets\ImportAssets\Suriyun\Pspsps\Materials\Emotions'
$EMO = @{}; foreach ($fc in $FACES) { $EMO[$fc] = (Get-Content (Join-Path $emoDir "M_Chibi_Emo_$fc.mat.meta") | Select-String 'guid: (\w+)').Matches[0].Groups[1].Value }
$EMO_DEFAULT = (Get-Content (Join-Path $emoDir 'M_Chibi_Emo_03.mat.meta') | Select-String 'guid: (\w+)').Matches[0].Groups[1].Value
# the invisible face: the default face material with its colour's alpha at 0 (the shader is see-through)
$nfPath = Join-Path $out 'HF3D_face_none.mat'
$nf = ([IO.File]::ReadAllText((Join-Path $emoDir 'M_Chibi_Emo_03.mat')) -replace "`r`n", "`n") -replace '(?m)^  m_Name: .*$', '  m_Name: HF3D_face_none'
$nf = $nf -replace '(?m)^(    - _(Base)?Color: \{r: [\d.]+, g: [\d.]+, b: [\d.]+, a: )[\d.]+\}', '${1}0}'
# the shader reads only the picture's alpha (2026-12-01: with the face picture kept, its eyes were smeared over the whole
# body through the body's UVs), so the invisible face is a fully see-through 4 x 4 picture
$nfTex = (Get-Content (Join-Path $out 'HF3D_face_none.png.meta') | Select-String 'guid: (\w+)').Matches[0].Groups[1].Value
$nf = [regex]::Replace($nf, '(?m)(^    - _(MainTex|BaseMap):\n        m_Texture: )\{[^}]*\}', ('${1}{fileID: 2800000, guid: ' + $nfTex + ', type: 3}'))
[IO.File]::WriteAllText($nfPath, $nf, $utf8); $NOFACE = NewMeta $nfPath 'mat'
if (-not $GuestsOnly) {
    for ($i = 0; $i -le 9; $i++) {
        $n = '{0:D2}' -f $i
        $y = Read-Docs (Join-Path $psp "Characters\Chibi_Cat_$n.prefab")
        $script:nextId = [int64]7400000000000000000
        $rtr = RootTr $y; $rgo = Doc $y (GoIdOf $rtr)
        $rgo.body = $rgo.body -replace '(?m)^  m_Name: .*$', "  m_Name: HF3D_chibi_$n"
        $rootMb = NewId "root|mb"
        foreach ($d in $y.docs) {
            if ($d.cls -eq 95) {
                $d.body = $d.body -replace '(?m)^  m_Controller: .*$', "  m_Controller: $CTRL"
                $d.body = $d.body -replace '(?m)^  m_ApplyRootMotion: 1', '  m_ApplyRootMotion: 0'
                # always animated: a cat walking just outside the view would otherwise freeze mid-step
                $d.body = $d.body -replace '(?m)^  m_CullingMode: 1', '  m_CullingMode: 0'
            }
        }
        $kids = @()
        foreach ($a in $ACC) {
            $sock = GoByName $y $a.socket; if (-not $sock) { throw "no socket $($a.socket)" }
            $kids += Add-Mount $y (TrOf $y $sock.id) $a $infos[$a.id] $rootMb
        }
        # Runtime GameEntity:Find walks Entity children only (2026-12-01: "no acc_hat_hiking under chibi_00" with the
        # accessories under plain bones), so every bone from the root down to a socket is made an Entity as well.
        $chain = @{}
        foreach ($a in $ACC) {
            $t = TrOf $y (GoByName $y $a.socket).id
            while ($t -and $t.id -ne $rtr.id) {
                if ($t.body -notmatch '(?m)^  m_Father: {fileID: (-?\d+)}') { break }
                $chain[$t.id] = $t; $t = Doc $y $Matches[1]
            }
        }
        foreach ($t in $chain.Values) {
            $bgo = Doc $y (GoIdOf $t); $bmb = NewId "bone|$($t.id)|mb"
            AddComponent $bgo $bmb
            [void]$y.docs.Add([pscustomobject]@{ cls = 114; id = $bmb; head = "--- !u!114 &$bmb"; body = (WorldObjectBody $bgo.id @()) })
        }
        # Faces (2026-12-01, user: "애셋 제공한 거 중에 표정도 고를 수 있지 않아?"): the face is the mesh's second material
        # (M_Chibi_Emo_XX, a see-through overlay) and Lua cannot swap materials, so the body renderer draws an invisible
        # face and one copy of the renderer per face of FACES draws only that face (first slot invisible). The copies are
        # child Entities face_XX, switched like the accessories; face_03 (the asset's own default) is on.
        $smr = $null; foreach ($d in $y.docs) { if ($d.cls -eq 137) { $smr = $d } }
        $sgo = Doc $y (GoIdOf $smr); $str = TrOf $y $sgo.id
        $smr.body = $smr.body -replace "(?m)^  - \{fileID: 2100000, guid: $EMO_DEFAULT, type: 2\}", "  - {fileID: 2100000, guid: $NOFACE, type: 2}"
        foreach ($fc in $FACES) {
            $g2 = NewId "face|$fc|go"; $t2 = NewId "face|$fc|tr"; $r2 = NewId "face|$fc|smr"; $m2 = NewId "face|$fc|mb"
            $gb = $sgo.body -replace '(?m)^  m_Component:\n(  - component: .*\n)+', "  m_Component:`n  - component: {fileID: $t2}`n  - component: {fileID: $r2}`n  - component: {fileID: $m2}`n"
            $gb = $gb -replace '(?m)^  m_Name: .*$', "  m_Name: face_$fc" -replace '(?m)^  m_IsActive: \d', ("  m_IsActive: " + $(if ($fc -eq '03') { 1 } else { 0 }))
            [void]$y.docs.Add([pscustomobject]@{ cls = 1; id = $g2; head = "--- !u!1 &$g2"; body = $gb })
            $tb = $str.body -replace '(?m)^  m_GameObject: \{fileID: -?\d+\}', "  m_GameObject: {fileID: $g2}" -replace '(?m)^  m_Children:\n(  - .*\n)+', "  m_Children: []`n"
            [void]$y.docs.Add([pscustomobject]@{ cls = 4; id = $t2; head = "--- !u!4 &$t2"; body = $tb })
            $rb = $smr.body -replace '(?m)^  m_GameObject: \{fileID: -?\d+\}', "  m_GameObject: {fileID: $g2}"
            $rb = $rb -replace '(?m)^  m_Materials:\n  - .*\n  - .*\n', "  m_Materials:`n  - {fileID: 2100000, guid: $NOFACE, type: 2}`n  - {fileID: 2100000, guid: $($EMO[$fc]), type: 2}`n"
            [void]$y.docs.Add([pscustomobject]@{ cls = 137; id = $r2; head = "--- !u!137 &$r2"; body = $rb })
            [void]$y.docs.Add([pscustomobject]@{ cls = 114; id = $m2; head = "--- !u!114 &$m2"; body = ((WorldObjectBody $g2 @()) -replace '_parent: \{fileID: 0\}', "_parent: {fileID: $rootMb}") })
            AddChild $rtr $t2; $kids += $m2
        }
        $kids += Add-Rim $y $rtr $rootMb
        AddComponent $rgo $rootMb
        [void]$y.docs.Add([pscustomobject]@{ cls = 114; id = $rootMb; head = "--- !u!114 &$rootMb"; body = (WorldObjectBody $rgo.id $kids) })
        $path = Join-Path $out "HF3D_chibi_$n.prefab"
        Write-Docs $y $path; $g = NewMeta $path 'prefab'
        Write-Host "HF3D_chibi_$n  $g  ($($kids.Count) accessories)"
    }
}

# ---- the penguin guests ----
# colour: _BaseColor tint (the whole bird) and the dye colours; acc: a head accessory or none
# every bone of the bird: path (from its own Bip001) by Transform id, and the ids of the top skeleton (under $mtr) by path
function BonePaths($y, $mtr) {
    $kidsOf = @{}; $name = @{}; $gn = @{}
    foreach ($d in $y.docs) { if ($d.cls -eq 1 -and $d.body -match '(?m)^  m_Name: (.*)$') { $gn[$d.id] = $Matches[1] } }
    foreach ($d in $y.docs) {
        if ($d.cls -ne 4) { continue }
        $name[$d.id] = $gn[(GoIdOf $d)]
        if ($d.body -match '(?m)^  m_Father: \{fileID: (-?\d+)\}') { $p = $Matches[1]; if (-not $kidsOf[$p]) { $kidsOf[$p] = @() }; $kidsOf[$p] += $d.id }
    }
    $r = @{ path = @{}; top = @{} }
    $todo = New-Object System.Collections.Queue
    foreach ($id in @($name.Keys)) { if ($name[$id] -eq 'Bip001') { $todo.Enqueue(@($id, 'Bip001', ($kidsOf[$mtr.id] -contains $id))) } }
    while ($todo.Count) {
        $q = $todo.Dequeue(); $r.path[$q[0]] = $q[1]; if ($q[2]) { $r.top[$q[1]] = $q[0] }
        foreach ($k in @($kidsOf[$q[0]])) { if ($k) { $todo.Enqueue(@($k, "$($q[1])/$($name[$k])", $q[2])) } }
    }
    return $r
}
# where the guests' hat and glasses sit, from the head point: right, up, forward, size
$GUEST_HAT = 0.0, -0.5, 0.0, 1.05
$GUEST_GLASSES = 0.0, -0.94, 0.2, 1.15
$GUESTS = @(
    @{ n = 0; dye = '0.078 0.12 0.799'; acc = $null },
    @{ n = 1; dye = '0.85 0.25 0.45'; acc = 'glasses_red' },
    @{ n = 2; dye = '0.2 0.55 0.3'; acc = 'hat_hiking' },
    @{ n = 3; dye = '0.9 0.65 0.1'; acc = $null },
    @{ n = 4; dye = '0.15 0.15 0.18'; acc = 'hat_hiking' },
    @{ n = 5; dye = '0.5 0.3 0.75'; acc = 'glasses_red' },
    @{ n = 6; dye = '0.9 0.42 0.15'; acc = $null },
    @{ n = 7; dye = '0.45 0.6 0.75'; acc = 'hat_hiking' }
)
if (-not $CatsOnly) {
    $pen = Join-Path $root 'Assets\Vulcanus\MyAssets\Penguin_Character.prefab'
    $matSrc = [IO.File]::ReadAllText((Join-Path $root 'Assets\Vulcanus\MyAssets\Party_Penguin.mat')) -replace "`r`n", "`n"
    $matGuid = '888ef39551d8442e9b5b19dd0f3d7249'
    foreach ($Gv in $GUESTS) {
        $y = Read-Docs $pen
        $script:nextId = [int64]7400000000000000000
        # the model's GameObject: the one with the Animator
        $anim = $null; foreach ($d in $y.docs) { if ($d.cls -eq 95) { $anim = $d } }
        $mgoId = if ($anim.body -match '(?m)^  m_GameObject: \{fileID: (-?\d+)\}') { $Matches[1] }
        $mgo = Doc $y $mgoId; $mtr = TrOf $y $mgoId
        $oldRootTr = RootTr $y; $oldRootGo = GoIdOf $oldRootTr
        # drop: the character root (GameObject, Transform, character behaviour, Rigidbody), the model's collider and
        # its figure behaviour, every mount-point / slot behaviour
        $drop = @{}
        $drop[$oldRootGo] = 1; $drop[$oldRootTr.id] = 1
        foreach ($d in $y.docs) {
            if ($d.body -match "(?m)^  m_GameObject: \{fileID: $oldRootGo\}") { $drop[$d.id] = 1 }
            if ($d.cls -eq 136 -or $d.cls -eq 54) { $drop[$d.id] = 1 }
            if ($d.cls -eq 114) { $drop[$d.id] = 1 }
        }
        $y.docs = [System.Collections.ArrayList]@($y.docs | Where-Object { -not $drop.ContainsKey($_.id) })
        foreach ($d in $y.docs) {
            if ($d.cls -eq 1) { foreach ($k in $drop.Keys) { $d.body = $d.body -replace "(?m)^  - component: \{fileID: $k\}\n", '' } }
            if ($d.cls -eq 137) { $d.body = $d.body -replace "guid: $matGuid", "guid: GUESTMAT" }
        }
        $mtr.body = $mtr.body -replace '(?m)^  m_Father: \{fileID: -?\d+\}', '  m_Father: {fileID: 0}'
        $mgo.body = $mgo.body -replace '(?m)^  m_Name: .*$', "  m_Name: HF3D_guest_$($Gv.n)" -replace '(?m)^  m_TagString: .*$', '  m_TagString: Untagged'
        $anim.body = $anim.body -replace '(?m)^  m_CullingMode: \d', '  m_CullingMode: 0' -replace '(?m)^  m_UpdateMode: \d', '  m_UpdateMode: 0'
        # (2026-12-25 user: "펭귄 손님들 이동할때 애니메이션도 넣어줘") The provided bird keeps four copies of its skeleton: one at the top, which its
        # clips move (paths "Bip001/..."), and one inside each of its three parts, which the skins hang on; the provided character
        # behaviour (dropped above) ties them together at run time. Here the skins hang on the top one for good.
        $bones = BonePaths $y $mtr; $moved = 0
        foreach ($d in $y.docs) {
            if ($d.cls -ne 137 -or $d.head -match 'stripped') { continue }
            foreach ($m in @([regex]::Matches($d.body, '(?m)^  (?:- |m_RootBone: )\{fileID: (-?\d+)\}'))) {
                $from = $m.Groups[1].Value; $pth = $bones.path[$from]; if (-not $pth) { continue }
                $to = $bones.top[$pth]; if (-not $to) { throw "no bone $pth in the top skeleton" }
                if ($to -ne $from) { $d.body = $d.body.Replace("{fileID: $from}", "{fileID: $to}"); $moved++ }
            }
        }
        Write-Host "bones moved to the animated skeleton: $moved"
        $rootMb = NewId "root|mb"; $kids = @()
        if ($Gv.acc) {
            $a = $ACC | Where-Object { $_.id -eq $Gv.acc }
            $ptTr = Doc $y ($bones.top.Keys | Where-Object { $_ -like '*/Head_Acc_Point' } | ForEach-Object { $bones.top[$_] } | Select-Object -First 1)   # (the one that nods with the clips)
            $pt = Doc $y (GoIdOf $ptTr)
            # the penguin is about twice the cat's size (its head point is on the 1.8 m figure rig)
            # (2026-12-24 user: "모자가 붕떠있어 ... 손님 펭귄도": the point floats over the head; the hat comes down onto it and
            # the glasses down to the eyes and forward: model space, from the point)
            $hp = (WorldOf $y (TrOf $y $pt.id)).p; $ci = [Globalization.CultureInfo]::InvariantCulture
            $mv = if ($Gv.acc -like 'glasses*') { $GUEST_GLASSES } else { $GUEST_HAT }
            Write-Host "head point $($hp.x) $($hp.y) $($hp.z)"
            $ga = @{ id = $a.id; scale = "$($mv[3].ToString($ci)) $($mv[3].ToString($ci)) $($mv[3].ToString($ci))"; mpos = "$(($hp.x + $mv[0]).ToString($ci)) $(($hp.y + $mv[1]).ToString($ci)) $(($hp.z + $mv[2]).ToString($ci))" }
            $kids += Add-Mount $y (TrOf $y $pt.id) $ga $infos[$a.id] $rootMb 1 1
        }
        $kids += Add-Rim $y $mtr $rootMb
        AddComponent $mgo $rootMb
        [void]$y.docs.Add([pscustomobject]@{ cls = 114; id = $rootMb; head = "--- !u!114 &$rootMb"; body = (WorldObjectBody $mgoId $kids) })
        # the material
        $mpath = Join-Path $out "HF3D_guest_$($Gv.n).mat"
        # the bird's colour is the material's dye colour R (its blue in the original); G a lighter shade of it
        $t = $Gv.dye -split ' '; $f2 = [Globalization.CultureInfo]::InvariantCulture
        $l = $t | % { ([math]::Min(1, [double]$_ * .55 + .45)).ToString($f2) }
        $m = $matSrc -replace '(?m)^  m_Name: .*$', "  m_Name: HF3D_guest_$($Gv.n)"
        $m = $m -replace '(?m)^    - _Dyeing_Color_R: .*$', "    - _Dyeing_Color_R: {r: $($t[0]), g: $($t[1]), b: $($t[2]), a: 1}"
        $m = $m -replace '(?m)^    - _Dyeing_Color_G: .*$', "    - _Dyeing_Color_G: {r: $($l[0]), g: $($l[1]), b: $($l[2]), a: 1}"
        [IO.File]::WriteAllText($mpath, $m, $utf8); $mg = NewMeta $mpath 'mat'
        foreach ($d in $y.docs) { $d.body = $d.body -replace 'guid: GUESTMAT', "guid: $mg" }
        $path = Join-Path $out "HF3D_guest_$($Gv.n).prefab"
        Write-Docs $y $path; $g = NewMeta $path 'prefab'
        Write-Host "HF3D_guest_$($Gv.n)  $g  acc=$($Gv.acc)"
    }
}
