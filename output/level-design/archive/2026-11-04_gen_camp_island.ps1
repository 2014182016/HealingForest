$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture
$root = 'C:\Users\user\Documents\GitHub\HealingForest'
$template = "$root\Packages\com.v.gameframework.resources\Editor\Scene\NewScene.unity"
$outScene = "$root\Assets\Vulcanus\MyAssets\HealingForest\Scenes\CampIsland.unity"
$csvOut = 'C:\Users\user\AppData\Local\Temp\claude\C--Users-user-Documents-GitHub-HealingForest\f36851c4-af50-42eb-b8d8-0623661647bd\scratchpad\camp_island_layout.csv'

# Provider / project prefabs used in CampingRestaurant.unity. go/tr = root GameObject / Transform fileIDs read from each .prefab (m_Father fileID 0).
$MODEL_GO = 919132149155446097; $MODEL_TR = (-8679921383154817045)
$PFB = @{
  GrassRect   = @{ guid='12f1184e6b1745cba99062b9812f577a'; go=3197790163808091308; tr=3588162032762285094 }  # 95.77 x 20 x 65.97, bottom pivot
  SandRect    = @{ guid='1e5c4cc5996945f6899d20128bbd915b'; go=3787011230991667070; tr=7128310695214732681 }  # 95.21 x 20.46 x 65.45
  GrassSlope  = @{ guid='361e76eae4f740ef8c77e7eca91ad771'; go=8844037479416988816; tr=6506051655198311792 }  # 23.83 x 21.42 x 30.77, high end +z
  SandCyl     = @{ guid='1585f6958c3a4af1a1e32fd31b61fc50'; go=9048102418685914737; tr=5499910485373466467 }  # 32.06 x 20.51 x 31.40
  Water       = @{ guid='42b80479efd4464ca8872782acdb3354'; go=7747565624669620375; tr=5123692011580666807 }  # 1 m cube, centre pivot
  Bridge      = @{ guid='4997242fb6604677a51b642a6636bc79'; go=2526889591590818887; tr=1266958109415818743 }  # 7.41 x 5.39 x 25.24 (length z)
  FenceArch   = @{ guid='47ed765a44b4436e8b1bab1d43043bdf'; go=7622278022742391217; tr=5391409216751906966 }  # 2.91 x 1.37 x 0.34 (along x)
  FlagPole    = @{ guid='f08d72ce218b4c5fb83cbc200ec141bb'; go=7117387398319283383; tr=7917368727104873949 }  # 2.49 tall
  TreeOak     = @{ guid='086c04825dc64fb08f8655cf9fd3ced6'; go=8460036150741402162; tr=8578908673294679504 }  # 5.7 wide, 4.9 tall
  TreeBirch   = @{ guid='d88b508d8c614756ad387d598d76879b'; go=4247799758127183355; tr=2272581317878374930 }  # 4.8 wide, 6.0 tall
  BushL       = @{ guid='b534a82e212a46898b90100b0affe98f'; go=1893711935195045552; tr=6810802661340196979 }  # 3.0 wide, 5.3 tall
  BushS       = @{ guid='3d9ad9974189414f918e4451bb8ec656'; go=2073645189457007609; tr=1901259755839887457 }  # 2.05 x 1.38
  FlowerY     = @{ guid='e7006868fc074647a258c1618ca5af94'; go=9215317688435586280; tr=2332805860265135126 }  # 1.4 x 1.5
  GrassLeaf   = @{ guid='3d1863bae44f484ba6f529e21f3d0e07'; go=377459650960081556;  tr=2774961935341019910 }  # 0.75
  RockRound   = @{ guid='5f2644a31f92486ba2f84ac9dacedacd'; go=3077977307296931040; tr=5647912739186091315 }  # 0.79 x 0.51
  RockLong    = @{ guid='9c1e21a65af7481b8926858de06303a1'; go=5591096631189751151; tr=2266435661255598226 }  # 1.14 x 1.96 tall
  RockFlat    = @{ guid='c3a8a57d3b7e4b558d21716cfa2814f9'; go=8122251104890990323; tr=2574659294998595276 }  # 2.9 x 1.5
  Stump       = @{ guid='4b392ecd5f0d46e6ba45b4c04144035c'; go=5636290657551917559; tr=3260506238211169331 }  # 1.5 x 0.8
  StumpMoss   = @{ guid='e616cd2e22ec4aba9e1a6e8d3b4b3d2b'; go=5651406172325234281; tr=2921669514959927887 }  # 2.2 x 1.3
  Crate       = @{ guid='71c3ad6ab94f4a31b5c13455b92fdc8a'; go=8222583937182444432; tr=8806154668696021224 }  # 1 x 0.9 x 1
  Barrel      = @{ guid='972fba8a5eca4b6b9406754c23b0f524'; go=8640837776287792018; tr=2202653475653540021 }  # 1.4 x 1.3
  Stove       = @{ guid='2258fb7961dd4d9eaf5d37f5c9d69c94'; go=342671000473167650;  tr=748106670179601319 }   # used at 0.7 in CampingRestaurant
  BoardNotice = @{ guid='23bd058cea744f51b95ceab0d25f42c5'; go=7622278022742391217; tr=5391409216751906966 }  # 3.1 x 3.3
  CampTent    = @{ guid='91de772c63b32614e94a462a2f2b97f3'; go=$MODEL_GO; tr=$MODEL_TR }                      # Models/Work/CampTent.obj 4.0 x 2.7 x 3.5
}

$items = New-Object System.Collections.ArrayList
function A($group, $key, $x, $y, $z, $rot, $sx, $sy, $sz, $name) {
    if (-not $PFB.ContainsKey($key)) { throw "unknown prefab key $key" }
    [void]$items.Add([pscustomobject]@{ group=$group; key=$key; x=[double]$x; y=[double]$y; z=[double]$z; rot=[double]$rot; sx=[double]$sx; sy=[double]$sy; sz=[double]$sz; name=$name })
}
# Ground block helper: axis-aligned box from x0..x1, z0..z1, bottom y0 with thickness t (top = y0 + t)
function Block($group, $key, $x0, $x1, $z0, $z1, $y0, $t, $name) {
    $dims = @{ GrassRect=@(95.773,20.0,65.968); SandRect=@(95.211,20.462,65.453) }[$key]
    A $group $key (($x0+$x1)/2) $y0 (($z0+$z1)/2) 0 (($x1-$x0)/$dims[0]) ($t/$dims[1]) (($z1-$z0)/$dims[2]) $name
}
# Water box helper: x0..x1, z0..z1, surface height S, depth d (centre pivot)
function WaterBox($group, $x0, $x1, $z0, $z1, $surf, $d, $name) {
    A $group 'Water' (($x0+$x1)/2) ($surf - $d/2) (($z0+$z1)/2) 0 ($x1-$x0) $d ($z1-$z0) $name
}
# Flat sand slab on top of ground: x0..x1, z0..z1, top at Y (5 cm thick)
function Slab($group, $x0, $x1, $z0, $z1, $Y, $name) { Block $group 'SandRect' $x0 $x1 $z0 $z1 ($Y - 0.05) 0.05 $name }
# Stone ring of Rock_Round around (cx, cz) on surface Y
function Ring($group, $cx, $cz, $Y, $r, $n, $s, $name) {
    for ($i = 0; $i -lt $n; $i++) { $a = 2*[math]::PI*$i/$n; A $group 'RockRound' ($cx + $r*[math]::Cos($a)) $Y ($cz + $r*[math]::Sin($a)) (($i*37) % 360) $s (0.3) $s ("{0}_{1}" -f $name, ($i+1)) }
}

# ---------------- Terrain (same world grid as KenneyIsland: 1 tile = 2 m) ----------------
Block 'Terrain' 'SandRect'  (-15) 18 (-14) 12 (-0.3) 0.3 'Beach_Block'          # top 0.0
Block 'Terrain' 'GrassRect' (-13) 13 (-10) 10  0.0 1.0 'Grass_Block'          # top 1.0
Block 'Cliffs'  'GrassRect'  (-9)  5   5  9  1.0 2.0 'Cliff_T1_Main'        # top 3.0
Block 'Cliffs'  'GrassRect'   5  9   7  9  1.0 2.0 'Cliff_T1_EastBack'
Block 'Cliffs'  'GrassRect'   7  9   5  7  1.0 2.0 'Cliff_T1_EastFront'
A     'Cliffs'  'GrassSlope' 6 1.0 6 0 (2/23.828) (2/21.421) (2/30.772) 'Cliff_Ramp_T1'   # rises north from z 5 to 7
Block 'Cliffs'  'GrassRect'  (-9)  5   7  9  3.0 2.0 'Cliff_T2_Back'        # top 5.0
Block 'Cliffs'  'GrassRect'  (-9) (-1)   5  7  3.0 2.0 'Cliff_T2_WestFront'
A     'Cliffs'  'RockLong'  (-6.2) 1.0 4.7 15 1.2 1.1 1.2 'CaveRock_1'      # stands in for the Kenney cave mouth
A     'Cliffs'  'RockLong'  (-5.2) 1.0 4.6 (-20) 0.9 0.8 0.9 'CaveRock_2'
A     'Cliffs'  'RockFlat'  (-7.4) 1.0 4.5 40 0.8 0.8 0.8 'CaveRock_3'

# ---------------- Water (surface 0.1 above the ground it sits on, like CampingRestaurant) ----------------
WaterBox 'Water'  1  3  7  9 5.1 0.4 'Water_Source_T2'
A        'Water' 'Water' 2 4.0 6.85 0 1.6 2.2 0.3 'Waterfall_Upper'
WaterBox 'Water'  1  3  5  7 3.1 0.4 'Water_Ledge_T1'
A        'Water' 'Water' 2 2.0 4.85 0 1.6 2.2 0.3 'Waterfall_Lower'
WaterBox 'Water'  1  3  1  5 1.1 0.6 'River_NS_1'
WaterBox 'Water' (-5)  3 (-1)  1 1.1 0.6 'River_EW'
WaterBox 'Water' (-5) (-3) (-5) (-1) 1.1 0.6 'River_NS_2'
WaterBox 'Water' (-7) (-3) (-9) (-5) 1.1 0.6 'Lake'
A 'Water' 'RockFlat' (-7.2) 1.0 (-5.2) 0 0.7 0.5 0.7 'Lake_Rock'
A 'Water' 'GrassLeaf' (-3.2) 1.0 (-8.6) 0 1.4 1.4 1.4 'Lake_Reed_1'
A 'Water' 'GrassLeaf' (-6.8) 1.0 (-9.1) 60 1.4 1.4 1.4 'Lake_Reed_2'

# ---------------- Bridges (Bridge_Board length along z) ----------------
A 'Paths' 'Bridge'  0 1.0  0  0 0.27 0.25 (4/25.242) 'Bridge_Main'
A 'Paths' 'Bridge' (-4) 1.0 (-4) 90 0.27 0.25 (4/25.242) 'Bridge_Lake'

# ---------------- Paths (flat sand slabs, top 1.05) ----------------
Slab 'Paths' (-9) (-7) (-5)  1 1.05 'Path_West'
Slab 'Paths' (-7) (-5) (-5) (-3) 1.05 'Path_LakeWest'
Slab 'Paths' (-3)  7 (-5) (-3) 1.05 'Path_Plaza'
Slab 'Paths' (-1)  1 (-3) (-1) 1.05 'Path_BridgeSouth'
Slab 'Paths' (-1)  1  1  3 1.05 'Path_FallsLookout'
Slab 'Paths'  5  7 (-3)  5 1.05 'Path_East'
A 'Paths' 'FenceArch' (-8) 1.0 (-5.2) 0 1.0 1.3 1.0 'Arch_Entrance'

# ---------------- Camp ----------------
A 'Camp' 'CampTent' (-8) 1.0 2.4 0 1 1 1 'Tent'
A 'Camp' 'Stove' (-5) 1.0 2.4 0 0.7 0.7 0.7 'Campfire_Stove'
Ring 'Camp' (-5) 2.4 1.0 1.0 8 0.4 'Campfire_Stone'
A 'Camp' 'Crate' (-9.6) 1.0 (-0.6) 15 0.8 0.8 0.8 'Crate_1'
A 'Camp' 'Crate' (-9.5) 1.0 0.5 (-10) 0.65 0.65 0.65 'Crate_2'
A 'Camp' 'StumpMoss' (-3.6) 1.0 3.4 0 1 1 1 'Seat_1'
A 'Camp' 'StumpMoss' (-6.4) 1.0 0.6 30 1 1 1 'Seat_2'
A 'Camp' 'Barrel' (-3.4) 1.0 1.4 0 1 1 1 'Barrel'
A 'Camp' 'BoardNotice' (-10) 1.0 (-2.8) 20 1 1 1 'Sign'

# ---------------- Farm (east of the path) ----------------
A 'Farm' 'FenceArch' 6.6 1.0 0 90 1.0 1.3 1.0 'Farm_Gate'
foreach ($k in 2,0,-2) { A 'Farm' 'SandCyl' 8 1.0 $k 0 (2/32.061) 0.0004 (1/31.399) ("DirtBed_{0}" -f (2-$k/2)) }
A 'Farm' 'FlowerY' 7.4 1.0 2 0 0.7 0.7 0.7 'Crop_1'
A 'Farm' 'FlowerY' 8.6 1.0 2 120 0.7 0.7 0.7 'Crop_2'
A 'Farm' 'BushS' 7.4 1.0 0 0 0.5 0.5 0.5 'Crop_3'
A 'Farm' 'BushS' 8.6 1.0 0 90 0.5 0.5 0.5 'Crop_4'
A 'Farm' 'GrassLeaf' 7.4 1.0 (-2) 0 1.6 1.6 1.6 'Crop_5'
A 'Farm' 'GrassLeaf' 8.6 1.0 (-2) 45 1.6 1.6 1.6 'Crop_6'
Ring 'Farm' 8 0 1.0 2.3 10 0.3 'Farm_Stone'

# ---------------- Pen (stone ring + stump) ----------------
Ring 'Pen' 3 (-7) 1.0 1.9 10 0.38 'Pen_Stone'
A 'Pen' 'Stump' 3 1.0 (-7) 0 0.9 0.9 0.9 'Pen_Stump'
A 'Pen' 'BushS' 2.3 1.0 (-7.7) 0 0.5 0.5 0.5 'Pen_Bush'
A 'Pen' 'GrassLeaf' 3.7 1.0 (-6.3) 0 1.4 1.4 1.4 'Pen_Grass'

# ---------------- Trees & plants (grass level) ----------------
A 'Trees' 'TreeBirch' (-9.2) 1.0 (-6.8) 0 0.9 0.9 0.9 'Birch_W'
A 'Trees' 'BushL' (-9.6) 1.0 5.2 0 0.6 0.6 0.6 'BushL_NW'
A 'Trees' 'TreeOak' 9 1.0 (-7) 0 1.3 1.3 1.3 'Oak_SE'
A 'Trees' 'TreeBirch' 4.4 1.0 4.6 40 0.8 0.8 0.8 'Birch_NE'
A 'Trees' 'TreeBirch' 9.2 1.0 4.8 80 0.85 0.9 0.85 'Birch_E'
A 'Trees' 'BushS' (-1.6) 1.0 4.6 0 0.9 0.9 0.9 'Bush_1'
A 'Trees' 'BushS' 7.2 1.0 (-7.2) 0 0.75 0.75 0.75 'Bush_2'
A 'Trees' 'BushS' (-10.4) 1.0 (-5.4) 0 0.9 0.9 0.9 'Bush_3'
A 'Trees' 'FlowerY' (-3) 1.0 (-7) 0 0.8 0.8 0.8 'Flower_1'
A 'Trees' 'FlowerY' 4.6 1.0 (-2.6) 90 0.8 0.8 0.8 'Flower_2'
A 'Trees' 'FlowerY' (-5.8) 1.0 (-2.6) 200 0.8 0.8 0.8 'Flower_3'
A 'Trees' 'GrassLeaf' (-2.2) 1.0 4.4 0 1.4 1.4 1.4 'Grass_1'
A 'Trees' 'RockRound' 4.8 1.0 (-1.6) 0 1.6 1.4 1.6 'Boulder_1'
A 'Trees' 'RockRound' (-2.6) 1.0 3.2 50 1.0 0.9 1.0 'Boulder_2'
A 'Trees' 'RockLong' (-10.6) 1.0 2.4 0 1 1 1 'TallRock_1'
A 'Trees' 'GrassLeaf' (-1) 1.0 (-6.4) 0 1.4 1.4 1.4 'Grass_2'
A 'Trees' 'GrassLeaf' 6.2 1.0 (-7.8) 30 1.4 1.4 1.4 'Grass_3'
A 'Trees' 'GrassLeaf' (-0.6) 1.0 2.6 70 1.4 1.4 1.4 'Grass_4'

# ---------------- Cliff tops ----------------
A 'CliffTops' 'TreeBirch' (-0.2) 3.0 6.2 0 0.9 1.0 0.9 'Birch_T1_1'
A 'CliffTops' 'TreeBirch' 4.2 3.0 6.3 60 0.9 1.0 0.9 'Birch_T1_2'
A 'CliffTops' 'BushL' 8 3.0 6.2 0 0.55 0.55 0.55 'BushL_T1'
A 'CliffTops' 'TreeBirch' 6 3.0 8.2 120 0.95 1.05 0.95 'Birch_T1_3'
A 'CliffTops' 'RockRound' 8.2 3.0 8.3 0 1.0 0.9 1.0 'Rock_T1'
A 'CliffTops' 'GrassLeaf' 8.4 3.0 8.7 0 1.4 1.4 1.4 'Grass_T1'
A 'CliffTops' 'TreeBirch' (-8) 5.0 8.2 0 1.0 1.1 1.0 'Birch_T2_1'
A 'CliffTops' 'TreeBirch' (-4.2) 5.0 8.3 90 1.0 1.1 1.0 'Birch_T2_2'
A 'CliffTops' 'TreeOak' 0 5.0 8.3 0 1.2 1.2 1.2 'Oak_T2'
A 'CliffTops' 'TreeBirch' 4 5.0 8.2 180 0.8 0.9 0.8 'Birch_T2_3'
A 'CliffTops' 'BushL' (-8.2) 5.0 6.1 0 0.5 0.5 0.5 'BushL_T2'
A 'CliffTops' 'RockFlat' (-4) 5.0 6 0 0.8 0.8 0.8 'Rock_T2'
A 'CliffTops' 'FlowerY' (-2.4) 5.0 6.4 0 0.8 0.8 0.8 'Flower_T2'
A 'CliffTops' 'GrassLeaf' (-2) 5.0 6.2 0 1.4 1.4 1.4 'Grass_T2'

# ---------------- Beach ----------------
A 'Beach' 'FlagPole' 10.5 0.0 (-11.6) 0 1.5 1.5 1.5 'Landmark_Flag'
A 'Beach' 'TreeOak' 14.6 0.0 (-2) 0 1.0 1.0 1.0 'Oak_Beach_1'
A 'Beach' 'TreeOak' 14.2 0.0 4.5 90 0.9 0.9 0.9 'Oak_Beach_2'
A 'Beach' 'BushL' 13.8 0.0 (-6) 0 0.5 0.5 0.5 'BushL_Beach'
A 'Beach' 'TreeBirch' 4 0.0 (-12) 0 0.8 0.8 0.8 'Birch_Beach'
A 'Beach' 'TreeBirch' (-14) 0.0 0.5 0 0.9 0.9 0.9 'Birch_Beach_W'
A 'Beach' 'RockRound' (-3) 0.0 (-12) 0 1.6 1.4 1.6 'Boulder_Beach_1'
A 'Beach' 'RockRound' 1.5 0.0 (-11.6) 0 1.0 0.9 1.0 'Boulder_Beach_2'
A 'Beach' 'RockFlat' (-8.5) 0.0 (-11.8) 0 0.8 0.8 0.8 'Rock_Beach_1'
A 'Beach' 'GrassLeaf' 13.6 0.0 0.5 0 1.4 1.4 1.4 'Grass_Beach'
A 'Beach' 'Crate' (-6) 0.0 (-12.2) 20 0.8 0.8 0.8 'Crate_Beach'
A 'Beach' 'Stump' 8 0.0 (-11.4) 0 0.7 0.7 0.7 'Stump_Beach'

# ---------------- emit ----------------
function N($v) { return ([math]::Round([double]$v, 4)).ToString($inv) }
$groups = @('Terrain','Cliffs','Water','Paths','Camp','Farm','Pen','Trees','CliffTops','Beach')
$id = [long]7100000000
function NextId { $script:id++; return $script:id }
$sb = New-Object System.Text.StringBuilder
$rootGo = NextId; $rootTr = NextId
$groupIds = @{}
foreach ($g in $groups) { $groupIds[$g] = @{ go = (NextId); tr = (NextId); children = (New-Object System.Collections.ArrayList) } }

function GoBlock($goId, $trId, $name, $father, $children) {
    $s = "--- !u!1 &$goId`nGameObject:`n  m_ObjectHideFlags: 0`n  m_CorrespondingSourceObject: {fileID: 0}`n  m_PrefabInstance: {fileID: 0}`n  m_PrefabAsset: {fileID: 0}`n  serializedVersion: 6`n  m_Component:`n  - component: {fileID: $trId}`n  m_Layer: 0`n  m_Name: $name`n  m_TagString: Untagged`n  m_Icon: {fileID: 0}`n  m_NavMeshLayer: 0`n  m_StaticEditorFlags: 0`n  m_IsActive: 1`n"
    $s += "--- !u!4 &$trId`nTransform:`n  m_ObjectHideFlags: 0`n  m_CorrespondingSourceObject: {fileID: 0}`n  m_PrefabInstance: {fileID: 0}`n  m_PrefabAsset: {fileID: 0}`n  m_GameObject: {fileID: $goId}`n  serializedVersion: 2`n  m_LocalRotation: {x: 0, y: 0, z: 0, w: 1}`n  m_LocalPosition: {x: 0, y: 0, z: 0}`n  m_LocalScale: {x: 1, y: 1, z: 1}`n  m_ConstrainProportionsScale: 0`n  m_Children:"
    if ($children.Count -eq 0) { $s += " []`n" } else { $s += "`n"; foreach ($c in $children) { $s += "  - {fileID: $c}`n" } }
    $s += "  m_Father: {fileID: $father}`n  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}`n"
    return $s
}
function Mod($target, $guid, $path, $value) { return "    - target: {fileID: $target, guid: $guid, type: 3}`n      propertyPath: $path`n      value: $value`n      objectReference: {fileID: 0}`n" }

$instances = New-Object System.Text.StringBuilder
$usedKeys = New-Object System.Collections.ArrayList
$csv = @('name,group,prefab,x,y,z,rotY,sx,sy,sz')
foreach ($it in $items) {
    $pf = $PFB[$it.key]; $g = $pf.guid
    if (-not $usedKeys.Contains($it.key)) { [void]$usedKeys.Add($it.key) }
    $p = NextId; $t = NextId
    [void]$groupIds[$it.group].children.Add($t)
    $half = [math]::PI * $it.rot / 360.0
    $qy = [math]::Sin($half); $qw = [math]::Cos($half)
    $m = ""
    $m += Mod $pf.tr $g 'm_LocalPosition.x' (N $it.x)
    $m += Mod $pf.tr $g 'm_LocalPosition.y' (N $it.y)
    $m += Mod $pf.tr $g 'm_LocalPosition.z' (N $it.z)
    $m += Mod $pf.tr $g 'm_LocalRotation.w' (N $qw)
    $m += Mod $pf.tr $g 'm_LocalRotation.x' '0'
    $m += Mod $pf.tr $g 'm_LocalRotation.y' (N $qy)
    $m += Mod $pf.tr $g 'm_LocalRotation.z' '0'
    $m += Mod $pf.tr $g 'm_LocalEulerAnglesHint.x' '0'
    $m += Mod $pf.tr $g 'm_LocalEulerAnglesHint.y' (N $it.rot)
    $m += Mod $pf.tr $g 'm_LocalEulerAnglesHint.z' '0'
    $m += Mod $pf.tr $g 'm_LocalScale.x' (N $it.sx)
    $m += Mod $pf.tr $g 'm_LocalScale.y' (N $it.sy)
    $m += Mod $pf.tr $g 'm_LocalScale.z' (N $it.sz)
    $m += Mod $pf.go $g 'm_Name' $it.name
    $blk = "--- !u!1001 &$p`nPrefabInstance:`n  m_ObjectHideFlags: 0`n  serializedVersion: 2`n  m_Modification:`n    serializedVersion: 3`n    m_TransformParent: {fileID: $($groupIds[$it.group].tr)}`n    m_Modifications:`n$m    m_RemovedComponents: []`n    m_RemovedGameObjects: []`n    m_AddedGameObjects: []`n    m_AddedComponents: []`n  m_SourcePrefab: {fileID: 100100000, guid: $g, type: 3}`n"
    $blk += "--- !u!4 &$t stripped`nTransform:`n  m_CorrespondingSourceObject: {fileID: $($pf.tr), guid: $g, type: 3}`n  m_PrefabInstance: {fileID: $p}`n  m_PrefabAsset: {fileID: 0}`n"
    [void]$instances.Append($blk)
    $csv += ('{0},{1},{2},{3},{4},{5},{6},{7},{8},{9}' -f $it.name,$it.group,$it.key,(N $it.x),(N $it.y),(N $it.z),(N $it.rot),(N $it.sx),(N $it.sy),(N $it.sz))
}

$groupChildren = New-Object System.Collections.ArrayList
foreach ($g in $groups) { [void]$groupChildren.Add($groupIds[$g].tr) }
[void]$sb.Append((GoBlock $rootGo $rootTr 'CampIsland' 0 $groupChildren))
foreach ($g in $groups) { [void]$sb.Append((GoBlock $groupIds[$g].go $groupIds[$g].tr $g $rootTr $groupIds[$g].children)) }
[void]$sb.Append($instances.ToString())

$text = [IO.File]::ReadAllText($template).Replace("`r`n", "`n")
if (-not $text.EndsWith("`n")) { $text += "`n" }
$marker = "  - {fileID: 818156680846524698}`n  rootVoxelTerrains: []`n  prefabList:`n"
if ($text.IndexOf($marker) -lt 0) { throw 'SceneTable marker not found' }
$prefabEntries = ''
foreach ($k in $usedKeys) { $prefabEntries += "  - {fileID: $($PFB[$k].go), guid: $($PFB[$k].guid), type: 3}`n" }
$replacement = "  - {fileID: 818156680846524698}`n  - {fileID: $rootGo}`n  rootVoxelTerrains: []`n  prefabList:`n$prefabEntries"
$idx = $text.IndexOf($marker)
$text = $text.Substring(0, $idx) + $replacement + $text.Substring($idx + $marker.Length)
$text += $sb.ToString()
$utf8 = New-Object System.Text.UTF8Encoding($false)
[IO.File]::WriteAllText($outScene, $text, $utf8)
$guid = -join ((1..32) | ForEach-Object { '0123456789abcdef'[(Get-Random -Maximum 16)] })
[IO.File]::WriteAllText("$outScene.meta", "fileFormatVersion: 2`nguid: $guid`nDefaultImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n", $utf8)
[IO.File]::WriteAllText($csvOut, (($csv -join "`n") + "`n"), $utf8)
Write-Output ("items={0} groups={1} usedPrefabs={2} rootGo={3} sceneGuid={4}" -f $items.Count, $groups.Count, $usedKeys.Count, $rootGo, $guid)
