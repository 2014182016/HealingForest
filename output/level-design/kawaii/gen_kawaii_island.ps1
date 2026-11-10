# KawaiiLand 타일 섬 생성기 (2026-11-05)
#   -Layout KawaiiIsland_v3 : Demo 지형 + 섬 구조도 v1 구역 (본편 맵)
#   -Layout CampIsland      : 케니 참고 섬(튜토리얼 맵)을 Kawaii 애셋으로 재구성 — 배치는 layout_campisland.ps1
# 실행: powershell -ExecutionPolicy Bypass -File output/level-design/kawaii/gen_kawaii_island.ps1 [-Layout CampIsland] [-SelfTestOnly]
# -MAPK: 맵 배율. 타일 1칸 = MAPK m. 지형·Kawaii 원본·길·다리·물·모래·비탈은 MAPK배, 캐릭터 기준 소품(제공 가구·조리대·텐트 등)은 원래 크기
# -Structure: KawaiiIsland_v3의 구조. enclosed = 구조 v2 "둘러싸인 영업장"(layout_v3_enclosed.ps1), v1 = 섬 구조도 v1(이전 배치)
# -PreviewOnly: Scene·좌표표를 쓰지 않고 높이맵 텍스트와 지도 PNG만 *_preview_* 이름으로 만든다
param([switch]$SelfTestOnly, [double]$MAPK = 2.0, [ValidateSet('KawaiiIsland_v3', 'CampIsland')][string]$Layout = 'KawaiiIsland_v3', [switch]$NoGameplay,
    [ValidateSet('enclosed', 'v1')][string]$Structure = 'enclosed', [switch]$PreviewOnly)
$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture
$root = 'C:\Users\user\Documents\GitHub\HealingForest'
$KL = "$root\Assets\Vulcanus\MyAssets\ImportAssets\KawaiiLand"
$demoPath = "$KL\Demo.unity"
$template = "$root\Packages\com.v.gameframework.resources\Editor\Scene\NewScene.unity"
$outScene = "$root\Assets\Vulcanus\MyAssets\HealingForest\Scenes\$Layout.unity"
$outDir = "$root\output\level-design\kawaii"
$tag = $Layout.ToLower()
$csvOut = "$outDir\${tag}_layout.csv"
$asciiOut = "$outDir\${tag}_heightmap.txt"
$pngOut = "$outDir\${tag}_map.png"
# 칸 → 월드: world = 칸 × MAPK + OFF (CampIsland는 원본의 홀수 m 경계에 맞추려고 −1)
$OFFX = 0.0; $OFFZ = 0.0; $WATERC = @(20, 20)
if ($Layout -eq 'CampIsland') { $OFFX = -1.0; $OFFZ = -1.0; $WATERC = @(0, 0) }
# v3 + 게임 기능: CampingRestaurant.unity를 바탕으로 쓰고(CR_Level만 제거), 섬을 옮겨 v3 캠프 구역(칸 x 18~31, z 5~19)이
# CR 캠프 좌표(x −16~6, z −6~12, 중심 −5, 3)에 겹치게 한다 → CR Lua의 좌표 상수·저장된 테이블 배치를 그대로 쓸 수 있다
$Gameplay = ($Layout -eq 'KawaiiIsland_v3') -and -not $NoGameplay
$crScene = "$root\Assets\Vulcanus\MyAssets\HealingForest\Scenes\CampingRestaurant.unity"
if ($Gameplay) { $OFFX = -55.0; $OFFZ = -22.0 }
$Enclosed = ($Layout -eq 'KawaiiIsland_v3') -and ($Structure -eq 'enclosed')
if ($Gameplay -and $Enclosed) { $OFFX = -56.0 }   # 칸 경계를 CR 격자(짝수 m)에 맞춘다: 울타리 선 = 테이블 배치 칸 선
if ($PreviewOnly) { $asciiOut = "$outDir\${tag}_preview_heightmap.txt"; $pngOut = "$outDir\${tag}_preview_map.png" }
$sandRects = New-Object System.Collections.ArrayList; $slopeRects = New-Object System.Collections.ArrayList; $fallRects = New-Object System.Collections.ArrayList
function F($s) { return [double]::Parse($s, $inv) }

# ------------------------------------------------------------------ prefab catalogs
$MODEL_GO = 919132149155446097; $MODEL_TR = (-8679921383154817045)
$KP = @{}; $byGuid = @{}
Get-ChildItem "$KL\Prefabs" -Recurse -Filter *.prefab | ForEach-Object {
    $t = [IO.File]::ReadAllText($_.FullName)
    $g = [regex]::Match([IO.File]::ReadAllText($_.FullName + '.meta'), 'guid: (\w+)').Groups[1].Value
    $m = [regex]::Match($t, '(?ms)^--- !u!4 &(-?\d+)\r?\nTransform:(?:(?!^--- ).)*?m_GameObject: \{fileID: (-?\d+)\}(?:(?!^--- ).)*?m_Father: \{fileID: 0\}')
    if (-not $m.Success) { throw "root transform not found: $($_.Name)" }
    $e = @{ guid = $g; go = [long]$m.Groups[2].Value; tr = [long]$m.Groups[1].Value; name = $_.BaseName; src = 'Kawaii' }
    $KP[$_.BaseName] = $e; $byGuid[$g] = $e
}
Get-ChildItem "$KL\Models" -Recurse -Filter *.fbx | ForEach-Object {
    $g = [regex]::Match([IO.File]::ReadAllText($_.FullName + '.meta'), 'guid: (\w+)').Groups[1].Value
    $byGuid[$g] = @{ guid = $g; go = $MODEL_GO; tr = $MODEL_TR; name = $_.BaseName; src = 'KawaiiFbx' }
}
# 재미스미스 제공(+v2와 같은 자체/외부) 원본 — 2026-11-04 v2 생성기에서 검증된 값
$PV = @{
  SandRect    = @{ guid='1e5c4cc5996945f6899d20128bbd915b'; go=3787011230991667070; tr=7128310695214732681 }
  GrassSlope  = @{ guid='361e76eae4f740ef8c77e7eca91ad771'; go=8844037479416988816; tr=6506051655198311792 }
  Water       = @{ guid='42b80479efd4464ca8872782acdb3354'; go=7747565624669620375; tr=5123692011580666807 }
  FenceArch   = @{ guid='47ed765a44b4436e8b1bab1d43043bdf'; go=7622278022742391217; tr=5391409216751906966 }
  FlagPole    = @{ guid='f08d72ce218b4c5fb83cbc200ec141bb'; go=7117387398319283383; tr=7917368727104873949 }
  RockLong    = @{ guid='9c1e21a65af7481b8926858de06303a1'; go=5591096631189751151; tr=2266435661255598226 }
  StumpMoss   = @{ guid='e616cd2e22ec4aba9e1a6e8d3b4b3d2b'; go=5651406172325234281; tr=2921669514959927887 }
  Crate       = @{ guid='71c3ad6ab94f4a31b5c13455b92fdc8a'; go=8222583937182444432; tr=8806154668696021224 }
  Barrel      = @{ guid='972fba8a5eca4b6b9406754c23b0f524'; go=8640837776287792018; tr=2202653475653540021 }
  Stove       = @{ guid='2258fb7961dd4d9eaf5d37f5c9d69c94'; go=342671000473167650;  tr=748106670179601319 }
  BoardNotice = @{ guid='23bd058cea744f51b95ceab0d25f42c5'; go=7622278022742391217; tr=5391409216751906966 }
  BoardDisplay= @{ guid='5c3c21a2322343b5a35db55846d017a8'; go=4842074031471802245; tr=8984599179912103187 }
  Awning      = @{ guid='761534e23bc14488aed7b7f18d793a05'; go=7320825768936776436; tr=4152686013689489961 }
  TableDining = @{ guid='04131d8e407d480c86cca9c82d648aa7'; go=6911001533700042556; tr=5502974781817808759 }
  CampTent    = @{ guid='91de772c63b32614e94a462a2f2b97f3'; go=$MODEL_GO; tr=$MODEL_TR }
  BeachClam   = @{ guid='c07af49f4c010234da0bbb7519c013a2'; go=$MODEL_GO; tr=$MODEL_TR }
  FishShadow  = @{ guid='ab30b6ddcd3ed644caa360a3681f6559'; go=$MODEL_GO; tr=$MODEL_TR }
  HerbLeaf    = @{ guid='a7117c5f59f2b9044ac3a63c45c09cb7'; go=$MODEL_GO; tr=$MODEL_TR }
}
function Src($key) {
    if ($PV.ContainsKey($key)) { $e = $PV[$key]; return @{ guid=$e.guid; go=$e.go; tr=$e.tr; name=$key; src='Provider' } }
    if ($KP.ContainsKey($key)) { return $KP[$key] }
    throw "unknown prefab key $key"
}

# ------------------------------------------------------------------ grid / heightmap
$X0 = -14; $X1 = 53; $Z0 = -14; $Z1 = 53
if ($Layout -eq 'CampIsland') { $X0 = -10; $X1 = 12; $Z0 = -11; $Z1 = 9 }
$GW = $X1 - $X0 + 1; $GD = $Z1 - $Z0 + 1
$HMAP = New-Object 'int[,]' $GW, $GD
function gH($x, $z) { if ($x -lt $X0 -or $x -gt $X1 -or $z -lt $Z0 -or $z -gt $Z1) { return 0 }; return $HMAP[($x - $X0), ($z - $Z0)] }
function sH($x, $z, $v) { if ($x -lt $X0 -or $x -gt $X1 -or $z -lt $Z0 -or $z -gt $Z1) { return }; $HMAP[($x - $X0), ($z - $Z0)] = $v }
function RectSet($xa, $xb, $za, $zb, $v) { for ($x = $xa; $x -le $xb; $x++) { for ($z = $za; $z -le $zb; $z++) { sH $x $z $v } } }
function RectRaise($xa, $xb, $za, $zb, $v) { for ($x = $xa; $x -le $xb; $x++) { for ($z = $za; $z -le $zb; $z++) { if ((gH $x $z) -lt $v) { sH $x $z $v } } } }
function RectFlatten($xa, $xb, $za, $zb, $v) { for ($x = $xa; $x -le $xb; $x++) { for ($z = $za; $z -le $zb; $z++) { if ((gH $x $z) -gt $v) { sH $x $z $v } } } }
function Surf($x, $z) { $h = gH ([math]::Floor($x)) ([math]::Floor($z)); if ($h -le 0) { return -0.3 }; return $h - 1 }   # 1단 윗면 0, 2단 1, 3단 2

# ------------------------------------------------------------------ parse Demo.unity
$dtxt = [IO.File]::ReadAllText($demoPath).Replace("`r`n", "`n")
$blocks = [regex]::Split($dtxt, '(?m)^--- !u!')
$TR = @{}
foreach ($b in $blocks) {
    $m = [regex]::Match($b, '^4 &(\d+)\nTransform:')
    if (-not $m.Success) { continue }
    $p = [regex]::Match($b, 'm_LocalPosition: \{x: ([^,]+), y: ([^,]+), z: ([^}]+)\}')
    $q = [regex]::Match($b, 'm_LocalRotation: \{x: ([^,]+), y: ([^,]+), z: ([^,]+), w: ([^}]+)\}')
    $s = [regex]::Match($b, 'm_LocalScale: \{x: ([^,]+), y: ([^,]+), z: ([^}]+)\}')
    $TR[$m.Groups[1].Value] = @{ x=(F $p.Groups[1].Value); y=(F $p.Groups[2].Value); z=(F $p.Groups[3].Value); qw=(F $q.Groups[4].Value); qy=(F $q.Groups[2].Value); sx=(F $s.Groups[1].Value); father=[regex]::Match($b, 'm_Father: \{fileID: (\d+)').Groups[1].Value }
}
function WorldOf($id) {
    $o = @(0.0, 0.0, 0.0)
    while ($id -and $id -ne '0') {
        $t = $TR[$id]; if (-not $t) { throw "transform $id missing" }
        if ([math]::Abs([math]::Abs($t.qw) - 1) -gt 1e-4 -or [math]::Abs($t.sx - 1) -gt 1e-4) { throw "non-identity parent $id" }
        $o[0] += $t.x; $o[1] += $t.y; $o[2] += $t.z; $id = $t.father
    }
    return $o
}
$demoTerrain = New-Object System.Collections.ArrayList
$demoObjs = New-Object System.Collections.ArrayList
foreach ($b in $blocks) {
    if ($b -notmatch '^1001 &') { continue }
    $g = [regex]::Match($b, 'm_SourcePrefab: \{fileID: \d+, guid: (\w+)').Groups[1].Value
    $src = $byGuid[$g]; if (-not $src) { throw "unknown demo prefab guid $g" }
    $v = @{}
    foreach ($m in [regex]::Matches($b, 'propertyPath: ([\w\.]+)\n\s+value: ([^\n]*)')) { $v[$m.Groups[1].Value] = $m.Groups[2].Value }
    $par = [regex]::Match($b, 'm_TransformParent: \{fileID: (\d+)').Groups[1].Value
    if ($par -ne '0' -and -not $TR.ContainsKey($par)) { $script:nestedSkipped++; continue }   # 다른 프리팹 인스턴스 안에 붙은 열매 등
    $o = WorldOf $par
    function GetV($k, $d) { if ($v.ContainsKey($k)) { return (F $v[$k]) } else { return $d } }
    $obj = [pscustomobject]@{ src=$src; x=$o[0]+(GetV 'm_LocalPosition.x' 0); y=$o[1]+(GetV 'm_LocalPosition.y' 0); z=$o[2]+(GetV 'm_LocalPosition.z' 0)
        qx=(GetV 'm_LocalRotation.x' 0); qy=(GetV 'm_LocalRotation.y' 0); qz=(GetV 'm_LocalRotation.z' 0); qw=(GetV 'm_LocalRotation.w' 1)
        sx=(GetV 'm_LocalScale.x' 1); sy=(GetV 'm_LocalScale.y' 1); sz=(GetV 'm_LocalScale.z' 1); name=$(if ($v.ContainsKey('m_Name')) { $v['m_Name'] } else { $src.name }) }
    if ($src.name -eq 'Tile_Grass_plane' -or $src.name -like 'Cliff_*') { [void]$demoTerrain.Add($obj) } else { [void]$demoObjs.Add($obj) }
}
foreach ($t in $demoTerrain) {
    $L = [int][math]::Round($t.y) + 2   # T1 y=-1 → 1단, T2 y=0 → 2단
    $cx = [int][math]::Floor($t.x); $cz = [int][math]::Floor($t.z)
    if ((gH $cx $cz) -lt $L) { sH $cx $cz $L }
}
$DH = $HMAP.Clone()
$demoPiece = @{}
foreach ($t in $demoTerrain) { $L = [int][math]::Round($t.y) + 2; $demoPiece["$([int][math]::Floor($t.x)),$([int][math]::Floor($t.z)),$L"] = $t }
function Unchanged($x, $z) {   # 자기 칸과 이웃 8칸의 높이가 Demo와 같으면 Demo 원본 조각을 그대로 쓴다
    for ($dx = -1; $dx -le 1; $dx++) { for ($dz = -1; $dz -le 1; $dz++) {
        $ax = $x + $dx; $az = $z + $dz
        $d = $(if ($ax -lt $X0 -or $ax -gt $X1 -or $az -lt $Z0 -or $az -gt $Z1) { 0 } else { $DH[($ax - $X0), ($az - $Z0)] })
        if ($d -ne (gH $ax $az)) { return $false } } }
    return $true
}

# ------------------------------------------------------------------ tile rules (Demo에서 측정한 규칙)
$EDGE = @{ 'N'=0; 'E'=90; 'S'=180; 'W'=270 }
$OUTC = @{ 'EN'=0; 'ES'=90; 'WS'=180; 'NW'=270 }
$INC  = @{ 'NW'=0; 'NE'=90; 'SE'=180; 'SW'=270 }
function Occ($x, $z, $L) { return ((gH $x $z) -ge $L) }
function Piece($x, $z, $L) {
    $m = ''
    if (-not (Occ ($x+1) $z $L)) { $m += 'E' }; if (-not (Occ $x ($z+1) $L)) { $m += 'N' }
    if (-not (Occ ($x-1) $z $L)) { $m += 'W' }; if (-not (Occ $x ($z-1) $L)) { $m += 'S' }
    if ($m.Length -eq 1) { return @('Cliff_Edge_1', $EDGE[$m]) }
    if ($m.Length -eq 2) {
        $k = $m; if ($k -eq 'NS' -or $k -eq 'EW') { return @('BAD', 0) }
        if ($k -eq 'NW' -or $k -eq 'WN') { $k = 'NW' } elseif ($k -eq 'ES' -or $k -eq 'SE') { $k = 'ES' } elseif ($k -eq 'EN' -or $k -eq 'NE') { $k = 'EN' } elseif ($k -eq 'WS' -or $k -eq 'SW') { $k = 'WS' }
        return @('Cliff_Corner_outside', $OUTC[$k])
    }
    if ($m.Length -ge 3) { return @('BAD', 0) }
    $d = @()
    if (-not (Occ ($x+1) ($z+1) $L)) { $d += 'NE' }; if (-not (Occ ($x-1) ($z+1) $L)) { $d += 'NW' }
    if (-not (Occ ($x+1) ($z-1) $L)) { $d += 'SE' }; if (-not (Occ ($x-1) ($z-1) $L)) { $d += 'SW' }
    if ($d.Count -eq 1) { return @('Cliff_corner_inside', $INC[$d[0]]) }
    if ($d.Count -ge 2) { return @('BAD', 0) }
    return @('Tile_Grass_plane', 0)
}

# self-test: Demo 높이맵만으로 Demo 지형 조각을 그대로 재현하는가
$miss = 0; $ok = 0
foreach ($t in $demoTerrain) {
    $L = [int][math]::Round($t.y) + 2; $cx = [int][math]::Floor($t.x); $cz = [int][math]::Floor($t.z)
    $pc = Piece $cx $cz $L
    $a = [int][math]::Round(2 * [math]::Atan2($t.qy, $t.qw) * 180 / [math]::PI); $a = (($a % 360) + 360) % 360
    if ($pc[0] -eq $t.src.name -and ($pc[0] -eq 'Tile_Grass_plane' -or $pc[1] -eq $a)) { $ok++ } else { $miss++; if ($miss -le 8) { Write-Output ("  mismatch {0},{1} L{2}: demo {3}@{4} rule {5}@{6}" -f $cx,$cz,$L,$t.src.name,$a,$pc[0],$pc[1]) } }
}
Write-Output ("self-test: demo terrain pieces {0}, reproduced {1}, mismatched {2}" -f $demoTerrain.Count, $ok, $miss)
if ($SelfTestOnly) { return }
if ($Layout -ne 'KawaiiIsland_v3') {   # 다른 배치는 Demo 지형·소품을 쓰지 않고 빈 바다에서 시작
    $HMAP = New-Object 'int[,]' $GW, $GD; $DH = $HMAP.Clone(); $demoPiece = @{}; $demoObjs.Clear()
}

# ------------------------------------------------------------------ 배치 변경 (Demo 좌표계 그대로, 1칸 = 1 m)
if ($Layout -eq 'CampIsland') { . "$PSScriptRoot\layout_campisland.ps1"; . $CampTerrain } elseif ($Enclosed) { . "$PSScriptRoot\layout_v3_enclosed.ps1"; . $EncTerrain } else {
$chan = @(0..6 | Where-Object { (gH $_ 12) -eq 0 })            # Demo 남북 물길 열
if ($chan.Count -eq 0) { throw 'channel not found' }
RectSet 18 31 5 19 1            # 캠프 구획: 동쪽 들판을 1단으로 고르고 x 31까지 넓힘
RectFlatten 2 12 (-11) (-5) 1    # 입구 광장: 2단 둔덕을 1단으로
RectRaise (-10) 31 18 27 1       # 북쪽 둑(테라스·연못가) 메우기
foreach ($cx in $chan) { RectSet $cx $cx 9 27 0 }   # 남북 물길을 강(동서)까지 연장
RectSet (-8) (-5) 20 23 0        # 연못
RectSet $X0 $X1 28 29 0          # 강(동서) — 동쪽 해변 하구로
RectSet (-12) 31 30 47 2         # 집 언덕 + 숲 언덕 (2단)
RectSet 24 27 30 33 1            # 돌다리 착지·계단 홈 (1단)
RectSet 20 30 38 45 3            # 주인 집 단 (3단)
RectSet (-12) (-7) 39 47 3       # 숲 언덕 꼭대기 (3단)
RectSet 43 47 2 6 1; RectSet 44 46 3 5 2   # 등대 섬
}

# 지형 정리: 타일 규칙으로 만들 수 없는 칸(폭 1칸·대각선 2곳 빔)을 반복 정리
$fixLog = New-Object System.Collections.ArrayList
for ($pass = 0; $pass -lt 40; $pass++) {
    $changed = 0
    foreach ($L in 1, 2, 3) {
        for ($x = $X0; $x -le $X1; $x++) { for ($z = $Z0; $z -le $Z1; $z++) {
            if ((gH $x $z) -lt $L) { continue }
            if ($demoPiece.ContainsKey("$x,$z,$L") -and (Unchanged $x $z)) { continue }
            $pc = Piece $x $z $L
            if ($pc[0] -ne 'BAD') { continue }
            $orth = 0; foreach ($d in @(@(1,0),@(-1,0),@(0,1),@(0,-1))) { if (-not (Occ ($x+$d[0]) ($z+$d[1]) $L)) { $orth++ } }
            if ($orth -eq 0) {   # 대각선 여러 곳이 빔 → 한 단 낮은 대각선을 채움
                foreach ($d in @(@(1,1),@(-1,1),@(1,-1),@(-1,-1))) { if ((gH ($x+$d[0]) ($z+$d[1])) -eq ($L-1)) { sH ($x+$d[0]) ($z+$d[1]) $L; [void]$fixLog.Add("fill $($x+$d[0]),$($z+$d[1]) L$L") } }
                if ((Piece $x $z $L)[0] -eq 'BAD') { sH $x $z ($L-1); [void]$fixLog.Add("cut $x,$z L$L") }
            } else { sH $x $z ($L-1); [void]$fixLog.Add("cut $x,$z L$L") }
            $changed++
        } }
    }
    if ($changed -eq 0) { break }
}
Write-Output ("terrain fix passes={0} edits={1}" -f $pass, $fixLog.Count)

# ------------------------------------------------------------------ items
$items = New-Object System.Collections.ArrayList
function AQ($group, $src, $x, $y, $z, $qx, $qy, $qz, $qw, $sx, $sy, $sz, $name, $fixed = $false) {
    [void]$items.Add([pscustomobject]@{ group=$group; src=$src; x=[double]$x; y=[double]$y; z=[double]$z; qx=[double]$qx; qy=[double]$qy; qz=[double]$qz; qw=[double]$qw; sx=[double]$sx; sy=[double]$sy; sz=[double]$sz; name=$name; fixed=[bool]$fixed })
}
# 좌표는 칸 단위(1칸 = K m로 출력). fixed = 출력 시 크기를 K배 하지 않음
$SCALED_PROVIDER = @('SandRect', 'GrassSlope', 'Water')
function A($group, $key, $x, $y, $z, $rot, $sx, $sy, $sz, $name, $fixed = $null) {
    $h = [math]::PI * $rot / 360.0; $s = Src $key
    if ($null -eq $fixed) { $fixed = ($s.src -eq 'Provider') -and ($SCALED_PROVIDER -notcontains $key) }
    AQ $group $s $x $y $z 0 ([math]::Sin($h)) 0 ([math]::Cos($h)) $sx $sy $sz $name $fixed
}
function Mtr($m) { return $m / $MAPK }   # 실제 미터 간격 → 칸 단위
# 칸 중심 소품: 높이 자동(지형 윗면)
function P($group, $key, $x, $z, $rot, $s, $name, $yOff = 0.0) { A $group $key $x ((Surf $x $z) + $yOff) $z $rot $s $s $s $name }
function PF($group, $key, $x, $z, $rot, $s, $name) { A $group $key $x (Surf $x $z) $z $rot $s $s $s $name $true }   # 캐릭터 기준 크기 고정
function PScale($group, $key, $x, $z, $rot, $sx, $sy, $sz, $name) { A $group $key $x (Surf $x $z) $z $rot $sx $sy $sz $name }

# 지형 타일
$tileCount = @{}
foreach ($L in 1, 2, 3) {
    for ($x = $X0; $x -le $X1; $x++) { for ($z = $Z0; $z -le $Z1; $z++) {
        $h = gH $x $z; if ($h -lt $L) { continue }
        $dk = "$x,$z,$L"
        if ($demoPiece.ContainsKey($dk) -and (Unchanged $x $z)) {
            $t = $demoPiece[$dk]
            AQ ("Terrain_L{0}" -f $L) $t.src $t.x $t.y $t.z $t.qx $t.qy $t.qz $t.qw $t.sx $t.sy $t.sz $t.name
            $tileCount['demo_' + $t.src.name] = 1 + [int]$tileCount['demo_' + $t.src.name]; continue
        }
        $pc = Piece $x $z $L
        if ($pc[0] -eq 'BAD') { throw "unresolved terrain $x,$z L$L" }
        # 위 단에 가려지는 바닥은 생략. 단, 위 단 조각이 온전한 정사각 바닥일 때만 가려진다.
        # 위가 절벽 변·모서리 조각이면 깎인 쪽으로 아래 바닥이 드러나므로 깔아야 한다(2026-11-06: 구멍으로 바다가 비치던 문제).
        if ($pc[0] -eq 'Tile_Grass_plane' -and $h -gt $L) { $up = Piece $x $z ($L + 1); if ($up[0] -eq 'Tile_Grass_plane') { continue }; $tileCount['underfill'] = 1 + [int]$tileCount['underfill'] }
        A ("Terrain_L{0}" -f $L) $pc[0] ($x + 0.5) ($L - 2) ($z + 0.5) $pc[1] 1 1 1 ("{0}_{1}_{2}" -f $pc[0], $x, $z)
        $tileCount[$pc[0]] = 1 + [int]$tileCount[$pc[0]]
    } }
}

# Demo 소품 복사: 지형 높이가 바뀐 칸과 새로 꾸미는 구역은 제외
$clear = @(@(18,31,5,19), @(2,12,-11,-5))
if ($Enclosed) { $clear = $EncClear }
$kept = 0; $dropped = 0
foreach ($o in $demoObjs) {
    $cx = [int][math]::Floor($o.x); $cz = [int][math]::Floor($o.z)
    $inClear = $false; foreach ($r in $clear) { if ($cx -ge $r[0] -and $cx -le $r[1] -and $cz -ge $r[2] -and $cz -le $r[3]) { $inClear = $true } }
    $old = $DH[($cx - $X0), ($cz - $Z0)]
    if ($inClear -or $old -ne (gH $cx $cz)) { $dropped++; continue }
    # 2026-11-08: 줍지 못하는 장식 나뭇가지와 작은 돌(원본 크기 1 이하 Rock_01~04)은 자재처럼 보여 혼동되므로 빼고, CR_Materials의 자재만 남긴다.
    if ($o.src.name -like 'Branch_*' -or ($o.src.name -like 'Rock_0[1-4]' -and [math]::Max($o.sx, $o.sz) -le 1.0001)) { $dropped++; continue }
    $grp = switch -Wildcard ($o.src.name) { 'Tile_*' { 'Demo_Farm' } 'Farmland*' { 'Demo_Farm' } '*_Plant_*' { 'Demo_Farm' } 'WoodFence' { 'Demo_Farm' } default { 'Demo_Nature' } }
    AQ $grp $o.src $o.x $o.y $o.z $o.qx $o.qy $o.qz $o.qw $o.sx $o.sy $o.sz $o.name
    $kept++
}
Write-Output ("demo objects kept={0} dropped={1}" -f $kept, $dropped)

# ---- 공용 배치 함수 (칸 단위)
function Road($x, $z, $kind, $rot) { A 'Paths' $kind ($x + 0.5) ((Surf ($x+0.5) ($z+0.5)) + 0.001) ($z + 0.5) $rot 1 1 1 ("{0}_{1}_{2}" -f $kind, $x, $z) }
# 길 칸 목록으로 타일 종류·회전 자동 결정. $links = 길은 아니지만 이어지는 칸(다리·문)
function AutoRoads($cells, $links) {
    $set = @{}; foreach ($c in $cells) { $set["$($c[0]),$($c[1])"] = 1 }
    $lk = @{}; foreach ($c in $links) { $lk["$($c[0]),$($c[1])"] = 1 }
    foreach ($c in $cells) {
        $x = $c[0]; $z = $c[1]; $n = ''
        foreach ($d in @(@(1,0,'E'),@(0,1,'N'),@(-1,0,'W'),@(0,-1,'S'))) { $k = "$($x+$d[0]),$($z+$d[1])"; if ($set[$k] -or $lk[$k]) { $n += $d[2] } }
        $kind = 'Tile_road'; $rot = 0
        switch ($n) {
            'E' { $kind='Tile_road_end'; $rot=180 } 'N' { $kind='Tile_road_end'; $rot=90 } 'W' { $kind='Tile_road_end'; $rot=0 } 'S' { $kind='Tile_road_end'; $rot=270 }
            'EW' { $rot=0 } 'NS' { $rot=90 }
            'WS' { $kind='Tile_road_curse'; $rot=0 } 'NW' { $kind='Tile_road_curse'; $rot=90 } 'EN' { $kind='Tile_road_curse'; $rot=180 } 'ES' { $kind='Tile_road_curse'; $rot=270 }
            'EWS' { $kind='Tile_crossroads_3'; $rot=0 } 'NWS' { $kind='Tile_crossroads_3'; $rot=90 } 'ENW' { $kind='Tile_crossroads_3'; $rot=180 } 'ENS' { $kind='Tile_crossroads_3'; $rot=270 }
            'ENWS' { $kind='Tile_crossroads_4' } '' { $kind='Tile_crossroads_4' }
        }
        Road $x $z $kind $rot
    }
}
function Slope($xa, $xb, $za, $zb, $y0, $rise, $name) { [void]$slopeRects.Add(@($xa,$xb,$za,$zb)); A 'Paths' 'GrassSlope' (($xa+$xb)/2) $y0 (($za+$zb)/2) 0 (($xb-$xa)/23.828) ($rise/21.421) (($zb-$za)/30.772) $name }   # 높은 쪽 +z
function Wat($xa, $xb, $za, $zb, $yTop, $d, $name) { A 'Water' 'Water' (($xa+$xb)/2) ($yTop - $d/2) (($za+$zb)/2) 0 ($xb-$xa) $d ($zb-$za) $name }
function Fall($xa, $xb, $zFace, $yTop, $yBot, $name) { [void]$fallRects.Add(@($xa,$xb,$zFace)); A 'Water' 'Water' (($xa+$xb)/2) (($yTop+$yBot)/2) $zFace 0 ($xb-$xa) ($yTop-$yBot) 0.125 $name }   # 남쪽 절벽 면의 세로 폭포
function Sand($xa, $xb, $za, $zb, $name) { [void]$sandRects.Add(@($xa,$xb,$za,$zb)); A 'Beach' 'SandRect' (($xa+$xb)/2) (-0.45) (($za+$zb)/2) 0 (($xb-$xa)/95.211) (0.3/20.462) (($zb-$za)/65.453) $name }

if ($Layout -eq 'CampIsland') { . $CampProps } elseif ($Enclosed) { . $EncProps } else {
# ---- 길 (Kawaii Tile_road: 0° 동서, 90° 남북 / 끝 0°=서쪽으로 열림 / 굽이 0°=서·남)
Road 8 (-12) 'Tile_road' 90; Road 8 (-11) 'Tile_road' 90                  # 입구 길
for ($x = 1; $x -le 2; $x++) { Road $x (-5) 'Tile_road' 0 }; Road 0 (-5) 'Tile_road_curse' 180   # 광장 → 서쪽 길
for ($z = -4; $z -le 8; $z++) { Road 0 $z 'Tile_road' 90 }                  # 남북 오솔길
Road 0 9 'Tile_road_curse' 270; Road 1 9 'Tile_road' 0                      # Demo 돌다리 앞
for ($x = 18; $x -le 20; $x++) { Road $x 13 'Tile_road' 0 }; Road 21 13 'Tile_road_end' 0   # 텃밭 길 → 캠프 서문
for ($z = 19; $z -le 27; $z++) { Road 26 $z 'Tile_road' 90 }                # 캠프 북문 → 돌다리
Road 26 30 'Tile_road' 90; Road 26 31 'Tile_road' 90                        # 다리 착지
Road 26 34 'Tile_crossroads_4' 0; Road 26 35 'Tile_road' 90                 # 산책길 교차
for ($x = 1; $x -le 30; $x++) { if ($x -ne 26) { Road $x 34 'Tile_road' 0 } }
Road 0 34 'Tile_road_end' 180; Road 31 34 'Tile_road_end' 0

# ---- 다리·비탈 (Kawaii Bridge 2.3 m, 0°=동서로 건넘)
A 'Paths' 'Bridge' 26.5 0 29.0 90 1 1 1 'Bridge_Main_RiverEW'
A 'Paths' 'Bridge' ($chan[0] + 1.0) 0 22.5 0 1 1 1 'Bridge_Channel_North'
A 'Paths' 'Bridge' 38.0 (-0.15) 4.5 0 1 1 1 'Pier_1'; A 'Paths' 'Bridge' 40.3 (-0.15) 4.5 0 1 1 1 'Pier_2'; A 'Paths' 'Bridge' 42.6 (-0.15) 4.5 0 1 1 1 'Pier_3'
Slope 24 28 32 34 0 1 'Stairs_Hill'          # 1단 → 2단
Slope 24 28 36 38 1 1 'Stairs_House'         # 2단 → 3단
Slope (-11) (-8) 37 39 1 1 'Stairs_ForestTop'

# ---- 물 (해수면 −0.3은 Demo ToonWater 평면, 폭포·수원은 제공 WaterVolume)
[void]$fallRects.Add(@(21,23,30)); [void]$fallRects.Add(@(28,30,30)); [void]$fallRects.Add(@(-11,-9,30)); Wat 21 23 30.2 32 1.03 0.06 'Fall_W_Source'; A 'Water' 'Water' 22 0.37 29.8 0 2 1.34 0.25 'Waterfall_W'
Wat 28 30 30.2 32 1.03 0.06 'Fall_E_Source'; A 'Water' 'Water' 29 0.37 29.8 0 2 1.34 0.25 'Waterfall_E'
Wat (-11) (-9) 30.2 33 1.03 0.06 'Cascade_Source'; A 'Water' 'Water' (-10) 0.37 29.8 0 2 1.34 0.25 'Cascade_Fall'
Wat (-12) (-10) 39.2 41 2.03 0.06 'Cascade_Top'; A 'Water' 'Water' (-11) 1.5 38.8 0 2 1.0 0.25 'Cascade_Step'

# ---- 해변 (제공 Ground_Sand_Rect, 윗면 −0.15)
Sand 26 38 (-10) 28 'Beach_South'
Sand 32 38 30 48 'Beach_North'

# ---- 입구·광장  (좌표 = 칸, Mtr(m) = 실제 미터 간격, PF = 캐릭터 기준 크기 고정)
A 'Plaza' 'FenceArch' 8.5 0 (-11.6) 0 1.6 1.8 1.6 'Arch_Entrance'
PF 'Plaza' 'BoardNotice' 10.3 (-11.3) 0 0.8 'Sign_Campsite'
PF 'Plaza' 'Awning' 5.5 (-8.5) 0 1.3 'Stall_Buy'
PF 'Plaza' 'Crate' 5.5 (-8.5 - (Mtr 0.8)) 0 0.8 'Stall_Crate'; PF 'Plaza' 'Barrel' (5.5 + (Mtr 0.8)) (-8.5 + (Mtr 0.4)) 0 0.9 'Stall_Barrel'
PF 'Plaza' 'BoardNotice' 10.5 (-8.5) 0 1 'Notice_Board'
PF 'Plaza' 'FlagPole' 8.5 (-6.5) 0 1.2 'Plaza_Flag'
for ($i = 0; $i -lt 6; $i++) { $a = 2*[math]::PI*$i/6; PF 'Plaza' 'Rock_04' (8.5 + (Mtr 1.0)*[math]::Cos($a)) (-6.5 + (Mtr 1.0)*[math]::Sin($a)) ($i*50) 0.4 ("Flag_Stone_{0}" -f ($i+1)) }
PF 'Plaza' 'TreeStump' 4.5 (-6.3) 0 1.4 'Plaza_Bench_W'; PF 'Plaza' 'TreeStump' 11.5 (-6.3) 40 1.4 'Plaza_Bench_E'
foreach ($f in @(@(3.5,-10.5,'Flower_02'),@(12.5,-10.3,'Flower_05'),@(3.6,-5.4,'Flower_04'),@(12.4,-5.6,'Flower_03'))) { P 'Plaza' $f[2] $f[0] $f[1] 0 1 ("Plaza_{0}" -f $f[2]) }

if (-not $Gameplay) {   # 게임 기능 병합 시에는 CR_Camp의 실제 기능 소품이 이 자리를 쓴다
# ---- 캠프 구획 (칸 x 18~31, z 5~19)
foreach ($t in @(@(20.5,7.5,'T1'),@(23.5,7.5,'T2'),@(26.5,7.5,'T3'),@(20.5,10.5,'T4'))) {
    PScale 'Camp' 'TableDining' $t[0] $t[1] 0 0.01 0.01 0.01 ("Table_{0}" -f $t[2])
    PF 'Camp' 'StumpMoss' ($t[0] - (Mtr 0.9)) $t[1] 0 0.9 ("Chair_{0}_a" -f $t[2]); PF 'Camp' 'StumpMoss' ($t[0] + (Mtr 0.9)) $t[1] 90 0.9 ("Chair_{0}_b" -f $t[2])
}
PF 'Camp' 'Stove' 23.5 13.5 0 0.7 'Campfire'
for ($i = 0; $i -lt 8; $i++) { $a = 2*[math]::PI*$i/8; PF 'Camp' 'Rock_04' (23.5 + (Mtr 1.0)*[math]::Cos($a)) (13.5 + (Mtr 1.0)*[math]::Sin($a)) ($i*37) 0.4 ("Campfire_Stone_{0}" -f ($i+1)) }
foreach ($s in @(@(-1,-1),@(1,-1),@(-1,1),@(1,1))) { PF 'Camp' 'StumpMoss' (23.5 + (Mtr 1.6)*$s[0]) (13.5 + (Mtr 1.6)*$s[1]) 0 0.8 'Fire_Seat' }
PF 'Camp' 'CampTent' 23.5 17.0 0 1.2 'Tent'
PF 'Camp' 'Branch_01' (23.5 - (Mtr 2.2)) 17.0 30 1.4 'Tent_Branch'; PF 'Camp' 'Box' (23.5 + (Mtr 2.2)) 17.0 0 1.3 'Tent_Box'
PF 'Camp' 'BoardDisplay' 26.5 11.5 180 0.25 'Menu_Board'
PF 'Camp' 'Box' 26.5 13.5 0 1.5 'Pass_Counter'
foreach ($c in @(@(18.5,5.4),@(31.4,5.4),@(18.5,19.5),@(31.4,19.5))) { P 'Camp' 'Bush_02' $c[0] $c[1] 0 1 'Camp_Corner_Bush' }
for ($x = 19; $x -le 30; $x++) { if ($x -ne 26) { A 'Camp' 'WoodFence' ($x + 0.5) 0 19.85 0 1 1 1 ("Camp_Fence_N_{0}" -f $x) } }
# 조리대 블록 (칸 x 27~30, z 13~16): 작업 칸 사이 2 m
PF 'Kitchen' 'Stove' 27.5 13.5 0 0.7 'Station_Grill'
PF 'Kitchen' 'Stove' 28.5 13.5 0 0.7 'Station_Pot'; PF 'Kitchen' 'Barrel' 28.5 (13.5 + (Mtr 0.4)) 0 0.5 'Pot_Kettle'
PF 'Kitchen' 'Crate' 29.5 13.5 0 0.9 'Station_Prep'
PF 'Kitchen' 'Crate' 27.5 14.6 0 0.8 'Storage_1'; PF 'Kitchen' 'Barrel' 28.5 14.6 0 1 'Supply_Cooler'; PF 'Kitchen' 'Crate' 29.5 14.6 15 0.8 'Storage_2'
PF 'Kitchen' 'Barrel' 27.5 15.6 0 0.7 'Tea_Kettle'
PF 'Kitchen' 'Branch_01' 29.5 15.6 90 1.3 'Log_Pile_1'; PF 'Kitchen' 'Branch_02' (29.5 + (Mtr 0.15)) (15.6 + (Mtr 0.3)) 80 1.3 'Log_Pile_2'
PF 'Kitchen' 'Awning' 28.5 14.8 0 2.0 'Kitchen_Awning'
}

# ---- 북쪽 둑: 테라스(쌍폭포 전망)·연못
PF 'Bank' 'TreeStump' 19.5 26.0 0 1.4 'Terrace_Seat_1'; PF 'Bank' 'TreeStump' 22.5 26.0 30 1.4 'Terrace_Seat_2'
for ($x = 18; $x -le 23; $x++) { A 'Bank' 'WoodFence' ($x + 0.5) 0 27.85 0 1 1 1 ("Terrace_Rail_{0}" -f $x) }
PF 'Bank' 'FishShadow' (-6.5) 21.5 30 1.5 'Fish_Pond'
foreach ($g in @(@(-8.6,22.6),@(-4.4,20.4),@(-4.5,23.4))) { P 'Bank' 'Grass_04' $g[0] $g[1] 0 1.4 'Pond_Reed' }
P 'Bank' 'Rock_02' (-4.3) 21.6 0 0.6 'Pond_Rock'; P 'Bank' 'Flower_01' (-9.4) 21.0 0 1 'Pond_Flower'
foreach ($t in @(@(-2.5,24.5,'Tree_01'),@(8.5,25.5,'Tree_02'),@(13.5,24.0,'Tree_01'),@(-9.5,25.5,'Tree_02'),@(30.0,24.5,'Tree_01'))) { P 'Bank' $t[2] $t[0] $t[1] 0 1 'Bank_Tree' }
PF 'Bank' 'HerbLeaf' (-3.5) 22.5 0 1.6 'Herb_Pond'

# ---- 집 언덕 (2단) + 주인 집 단 (3단)
PF 'Hill' 'CampTent' 25.5 41.5 0 3.2 'House'
PF 'Hill' 'BoardDisplay' (25.5 + (Mtr 3.0)) (41.5 - (Mtr 3.6)) 180 0.3 'House_Sign'
PF 'Hill' 'Barrel' (25.5 - (Mtr 3.2)) (41.5 - (Mtr 2.6)) 0 1 'House_Barrel'
P 'Hill' 'FlowerBush_pink' 22.5 39.0 0 1 'House_Flower_W'; P 'Hill' 'FlowerBush_yellow' 28.5 39.0 0 1 'House_Flower_E'
P 'Hill' 'Tree_02' 28.8 44.3 0 2.2 'Landmark_Tree'
P 'Hill' 'Rock_01' 20.8 30.6 0 0.8 'Fall_Rock_W'; P 'Hill' 'Rock_01' 30.4 30.6 40 0.8 'Fall_Rock_E'
$fruit = 'Apple_tree','Peach_tree','Pear_tree','Mango_tree','Avocado_tree','Orange_juice_tree','Pomegranate_tree'
for ($i = 0; $i -lt 7; $i++) { P 'Hill' $fruit[$i] (2.5 + 3.0*$i) 35.6 0 1 ("Orchard_{0}" -f $fruit[$i]) }
foreach ($g in @(@(4,38,'Guest1'),@(10,40,'Guest2'),@(15,37,'Guest3'))) {
    $gx = $g[0]; $gz = $g[1]
    for ($j = 0; $j -lt 3; $j++) { A 'Hill' 'WoodFence' ($gx + 0.5 + $j) 1 ($gz + 0.05) 0 1 1 1 ("{0}_Fence_S" -f $g[2]); A 'Hill' 'WoodFence' ($gx + 0.5 + $j) 1 ($gz + 2.95) 0 1 1 1 ("{0}_Fence_N" -f $g[2]) }
    for ($j = 0; $j -lt 3; $j++) { A 'Hill' 'WoodFence' ($gx + 0.05) 1 ($gz + 0.5 + $j) 90 1 1 1 ("{0}_Fence_W" -f $g[2]); A 'Hill' 'WoodFence' ($gx + 2.95) 1 ($gz + 0.5 + $j) 90 1 1 1 ("{0}_Fence_E" -f $g[2]) }
    PF 'Hill' 'FlagPole' ($gx + 1.5) ($gz + 1.5) 0 1.2 ("{0}_Flag" -f $g[2])
}
PF 'Hill' 'FlagPole' 30.5 32.5 0 1.3 'Lookout_Flag'; PF 'Hill' 'StumpMoss' (30.5 - (Mtr 1.0)) 32.5 0 0.9 'Lookout_Seat'
$ht = 0
foreach ($t in @(@(1.5,31.5),@(7.5,31.0),@(13.5,31.5),@(18.0,32.5),@(2.5,44.5),@(7.5,46.5),@(12.5,44.0),@(17.5,46.0),@(19.0,41.5),@(31.0,46.5),@(31.0,37.0),@(-2.5,40.5),@(-1.5,45.5))) {
    $ht++; P 'Hill' $(if ($ht % 2) { 'Tree_01' } else { 'Tree_02' }) $t[0] $t[1] ($ht*41) (0.9 + 0.05*($ht % 4)) ("Hill_Tree_{0}" -f $ht)
}
foreach ($b in @(@(5.5,42.5),@(14.5,42.0),@(21.0,36.5),@(30.0,40.5))) { P 'Hill' 'Bush_01' $b[0] $b[1] 0 1 'Hill_Bush' }
P 'Hill' 'Mushroom_02' 8.5 45.2 0 1.2 'Hill_Mushroom_1'; P 'Hill' 'Mushroom_03' 16.5 45.5 0 1.2 'Hill_Mushroom_2'

# ---- 숲 언덕 (서쪽 2·3단)
PF 'ForestHill' 'StumpMoss' (-9.5) 45.5 0 1 'Swing_Seat'
PF 'ForestHill' 'TreeStump' (-9.5 - (Mtr 0.9)) 45.5 0 1.0 'Swing_Post_W'; $items[$items.Count-1].sy = 5
PF 'ForestHill' 'TreeStump' (-9.5 + (Mtr 0.9)) 45.5 0 1.0 'Swing_Post_E'; $items[$items.Count-1].sy = 5
PF 'ForestHill' 'HerbLeaf' (-11.5) 43.0 0 1.6 'Rare_Herb'; P 'ForestHill' 'Rock_03' (-11.0) 43.6 0 0.7 'Rare_Spot_Rock'
P 'ForestHill' 'Mushroom_01' (-8.0) 41.5 0 1.3 'Mushroom_Spot_1'; P 'ForestHill' 'Mushroom_02' (-7.6) 42.0 50 1.3 'Mushroom_Spot_2'; P 'ForestHill' 'Mushroom_03' (-11.2) 46.6 0 1.3 'Mushroom_Spot_3'
P 'ForestHill' 'TreeHollow_01' (-9.0) 43.0 40 1.5 'Forest_Log'
$ft = 0
foreach ($t in @(@(-11.5,31.5),@(-7.5,32.5),@(-5.5,35.5),@(-11.0,35.0),@(-8.5,36.5),@(-6.0,38.5),@(-11.5,40.0),@(-7.5,44.0),@(-11.5,47.0),@(-8.0,47.2),@(-5.5,46.5),@(-5.5,42.0))) {
    $ft++; P 'ForestHill' $(if ($ft % 3) { 'Tree_02' } else { 'Tree_01' }) $t[0] $t[1] ($ft*53) (0.9 + 0.07*($ft % 3)) ("Forest_Tree_{0}" -f $ft)
}

# ---- 해변·부두·등대 섬 (모래 윗면 −0.15칸 = −0.15K m)
foreach ($c in @(@(34.5,0.5),@(35.5,12.5),@(36.5,22.5),@(34.0,40.0))) { A 'Beach' 'BeachClam' $c[0] (-0.15) $c[1] 0 1.3 1.3 1.3 'Clam' }
A 'Beach' 'CampTent' 35.0 (-0.15) 17.0 0 1.0 1.0 1.0 'Beach_Camp_Tent'
A 'Beach' 'Box' (35.0 + (Mtr 2.0)) (-0.15) (17.0 - (Mtr 0.8)) 0 1.3 1.3 1.3 'Beach_Camp_Box' $true
A 'Beach' 'StumpMoss' (35.0 - (Mtr 1.8)) (-0.15) (17.0 - (Mtr 1.2)) 0 0.9 0.9 0.9 'Beach_Camp_Seat'
foreach ($r in @(@(37.4,-6.0,'Rock_01',1.0),@(33.5,26.4,'Rock_02',0.8),@(37.2,33.0,'Rock_04',0.9),@(36.6,45.5,'Rock_03',1.0))) { A 'Beach' $r[2] $r[0] (-0.3) $r[1] 0 $r[3] $r[3] $r[3] 'Beach_Rock' }
foreach ($b in @(@(33.0,8.0),@(33.2,36.0),@(33.0,44.0))) { A 'Beach' 'Bush_01' $b[0] (-0.15) $b[1] 0 0.9 0.9 0.9 'Beach_Bush' }
A 'Beach' 'FishShadow' 41.0 (-0.3) 12.0 20 1.5 1.5 1.5 'Fish_Sea_1'; A 'Beach' 'FishShadow' 48.5 (-0.3) 7.5 70 1.5 1.5 1.5 'Fish_Sea_2'; A 'Beach' 'FishShadow' 31.0 (-0.3) 28.9 0 1.5 1.5 1.5 'Fish_Estuary'
PF 'Islet' 'FlagPole' 45.5 4.5 0 4 'Lighthouse'; PF 'Islet' 'RockLong' (45.5 - (Mtr 0.6)) (4.5 - (Mtr 0.6)) 0 2.5 'Lighthouse_Rock'
PF 'Islet' 'StumpMoss' 43.7 2.6 0 0.9 'Fishing_Seat'; P 'Islet' 'Bush_02' 47.3 6.3 0 0.8 'Islet_Bush'
}

# ------------------------------------------------------------------ emit scene
function N($v) { return ([math]::Round([double]$v, 5)).ToString($inv) }
$groups = @('Terrain_L1','Terrain_L2','Terrain_L3','Water','Paths','Demo_Farm','Demo_Nature','Plaza','Enclosure','Camp','Kitchen','Bank','Hill','ForestHill','Beach','Islet','Farm','Pen','Nature')
$script:nid = [long]7300000000
function NextId { $script:nid++; return $script:nid }
$rootGo = NextId; $rootTr = NextId
$GRP = @{}; foreach ($g in $groups) { $GRP[$g] = @{ go = (NextId); tr = (NextId); children = (New-Object System.Collections.ArrayList) } }
function GoBlock($goId, $trId, $name, $father, $children, $px, $py, $pz) {
    $s = "--- !u!1 &$goId`nGameObject:`n  m_ObjectHideFlags: 0`n  m_CorrespondingSourceObject: {fileID: 0}`n  m_PrefabInstance: {fileID: 0}`n  m_PrefabAsset: {fileID: 0}`n  serializedVersion: 6`n  m_Component:`n  - component: {fileID: $trId}`n  m_Layer: 0`n  m_Name: $name`n  m_TagString: Untagged`n  m_Icon: {fileID: 0}`n  m_NavMeshLayer: 0`n  m_StaticEditorFlags: 0`n  m_IsActive: 1`n"
    $s += "--- !u!4 &$trId`nTransform:`n  m_ObjectHideFlags: 0`n  m_CorrespondingSourceObject: {fileID: 0}`n  m_PrefabInstance: {fileID: 0}`n  m_PrefabAsset: {fileID: 0}`n  m_GameObject: {fileID: $goId}`n  serializedVersion: 2`n  m_LocalRotation: {x: 0, y: 0, z: 0, w: 1}`n  m_LocalPosition: {x: $px, y: $py, z: $pz}`n  m_LocalScale: {x: 1, y: 1, z: 1}`n  m_ConstrainProportionsScale: 0`n  m_Children:"
    if ($children.Count -eq 0) { $s += " []`n" } else { $s += "`n"; foreach ($c in $children) { $s += "  - {fileID: $c}`n" } }
    $s += "  m_Father: {fileID: $father}`n  m_LocalEulerAnglesHint: {x: 0, y: 0, z: 0}`n"
    return $s
}
function Mod($target, $guid, $path, $value) { return "    - target: {fileID: $target, guid: $guid, type: 3}`n      propertyPath: $path`n      value: $value`n      objectReference: {fileID: 0}`n" }
$inst = New-Object System.Text.StringBuilder
$used = @{}
$csv = New-Object System.Collections.ArrayList; [void]$csv.Add('name,group,prefab,source,x,y,z,rotY,sx,sy,sz')
foreach ($it in $items) {
    $s = $it.src; $g = $s.guid; $used[$g] = $s
    $iid = NextId; $tid = NextId; [void]$GRP[$it.group].children.Add($tid)
    $m = ''
    $ex = $it.x * $MAPK + $OFFX; $ey = $it.y * $MAPK; $ez = $it.z * $MAPK + $OFFZ; $f = $(if ($it.fixed) { 1.0 } else { $MAPK })
    $esx = $it.sx * $f; $esy = $it.sy * $f; $esz = $it.sz * $f
    $m += Mod $s.tr $g 'm_LocalPosition.x' (N $ex); $m += Mod $s.tr $g 'm_LocalPosition.y' (N $ey); $m += Mod $s.tr $g 'm_LocalPosition.z' (N $ez)
    $m += Mod $s.tr $g 'm_LocalRotation.w' (N $it.qw); $m += Mod $s.tr $g 'm_LocalRotation.x' (N $it.qx); $m += Mod $s.tr $g 'm_LocalRotation.y' (N $it.qy); $m += Mod $s.tr $g 'm_LocalRotation.z' (N $it.qz)
    $ry = 2 * [math]::Atan2($it.qy, $it.qw) * 180 / [math]::PI
    $m += Mod $s.tr $g 'm_LocalEulerAnglesHint.x' '0'; $m += Mod $s.tr $g 'm_LocalEulerAnglesHint.y' (N $ry); $m += Mod $s.tr $g 'm_LocalEulerAnglesHint.z' '0'
    $m += Mod $s.tr $g 'm_LocalScale.x' (N $esx); $m += Mod $s.tr $g 'm_LocalScale.y' (N $esy); $m += Mod $s.tr $g 'm_LocalScale.z' (N $esz)
    $m += Mod $s.go $g 'm_Name' $it.name
    [void]$inst.Append("--- !u!1001 &$iid`nPrefabInstance:`n  m_ObjectHideFlags: 0`n  serializedVersion: 2`n  m_Modification:`n    serializedVersion: 3`n    m_TransformParent: {fileID: $($GRP[$it.group].tr)}`n    m_Modifications:`n$m    m_RemovedComponents: []`n    m_RemovedGameObjects: []`n    m_AddedGameObjects: []`n    m_AddedComponents: []`n  m_SourcePrefab: {fileID: 100100000, guid: $g, type: 3}`n")
    [void]$inst.Append("--- !u!4 &$tid stripped`nTransform:`n  m_CorrespondingSourceObject: {fileID: $($s.tr), guid: $g, type: 3}`n  m_PrefabInstance: {fileID: $iid}`n  m_PrefabAsset: {fileID: 0}`n")
    [void]$csv.Add(('{0},{1},{2},{3},{4},{5},{6},{7},{8},{9},{10}' -f $it.name, $it.group, $s.name, $s.src, (N $ex), (N $ey), (N $ez), (N $ry), (N $esx), (N $esy), (N $esz)))
}

# Demo의 ToonWater 해수면·바닥 평면(비프리팹 GameObject 3개)을 새 ID로 복사
$waterGos = @('1857323296', '2053622256', '320726691')
$keep = New-Object System.Collections.ArrayList
$idsToCopy = @{}
foreach ($b in $blocks) {
    $m = [regex]::Match($b, '^1 &(\d+)\nGameObject:')
    if ($m.Success -and $waterGos -contains $m.Groups[1].Value) {
        $idsToCopy[$m.Groups[1].Value] = 1
        foreach ($c in [regex]::Matches($b, '- component: \{fileID: (\d+)\}')) { $idsToCopy[$c.Groups[1].Value] = 1 }
    }
}
$idMap = @{}; foreach ($k in $idsToCopy.Keys) { $idMap[$k] = NextId }
$waterParentTr = $null
foreach ($b in $blocks) {
    $m = [regex]::Match($b, '^\d+ &(\d+)\n'); if (-not $m.Success -or -not $idsToCopy.ContainsKey($m.Groups[1].Value)) { continue }
    $nb = [regex]::Replace($b, '(&|fileID: )(\d+)', { param($mm) if ($idMap.ContainsKey($mm.Groups[2].Value)) { $mm.Groups[1].Value + $idMap[$mm.Groups[2].Value] } else { $mm.Value } })
    if ($b -match 'm_GameObject: \{fileID: 1857323296\}' -and $b -match '^4 &') {
        $waterParentTr = $idMap[$m.Groups[1].Value]
        # 자식 평면 로컬 y −0.4(수면)·−0.8(바닥) → 부모 y 0.1K·배율 y K로 수면 −0.3K, 바닥 −0.7K
        $nb = [regex]::Replace($nb, 'm_LocalPosition: \{[^}]*\}', ('m_LocalPosition: {{x: {0}, y: {1}, z: {2}}}' -f (N ($WATERC[0] * $MAPK + $OFFX)), (N (0.1 * $MAPK)), (N ($WATERC[1] * $MAPK + $OFFZ))))
        $nb = [regex]::Replace($nb, 'm_LocalScale: \{[^}]*\}', ('m_LocalScale: {{x: {0}, y: {1}, z: {0}}}' -f (N (0.13 * $MAPK)), (N $MAPK)))
        $nb = [regex]::Replace($nb, 'm_Father: \{fileID: \d+\}', "m_Father: {fileID: $($GRP['Water'].tr)}")
    }
    [void]$keep.Add("--- !u!" + $nb.TrimEnd("`n") + "`n")
}
if (-not $waterParentTr) { throw 'water parent transform not copied' }
[void]$GRP['Water'].children.Add($waterParentTr)

$sb = New-Object System.Text.StringBuilder
$groups = @($groups | Where-Object { $GRP[$_].children.Count -gt 0 }); $gc = New-Object System.Collections.ArrayList; foreach ($g in $groups) { [void]$gc.Add($GRP[$g].tr) }
[void]$sb.Append((GoBlock $rootGo $rootTr $Layout 0 $gc 0 0 0))
foreach ($g in $groups) { [void]$sb.Append((GoBlock $GRP[$g].go $GRP[$g].tr $g $rootTr $GRP[$g].children 0 0 0)) }
foreach ($w in $keep) { [void]$sb.Append($w) }
[void]$sb.Append($inst.ToString())

# 바탕 Scene: 이미 만든 $Layout Scene이 있으면 그 파일에서 이전 생성 루트만 갈아 끼운다(에디터에서 직접 고친 마커·연결 보존).
# 없으면 CampingRestaurant.unity에서 CR_Level만 지우고 시작한다.
$inPlace = $false; $baseText = $null
# CampIsland도 같은 방식이다(2026-11-06: 에디터에서 넣은 시작 화면 CR_MainMenu·CR_MainMenuClient를 재생성 때 지키려고).
if ($Gameplay -or (Test-Path $outScene)) {
    if (Test-Path $outScene) { $cur = [IO.File]::ReadAllText($outScene).Replace("`r`n", "`n"); if ($cur -match "(?m)^  m_Name: $Layout`n") { $inPlace = $true; $baseText = $cur } }
    if (-not $inPlace -and $Gameplay) { $baseText = [IO.File]::ReadAllText($crScene).Replace("`r`n", "`n") }
    Write-Output ("base scene: {0}" -f $(if ($inPlace) { "$Layout.unity (in place)" } elseif ($baseText) { 'CampingRestaurant.unity' } else { 'NewScene template' }))
    # 점검: CR_Camp 직속 소품 가운데 1단 땅(높이 1)이 아닌 칸에 서는 것 — 새 벽·절벽·물과 겹치는 기존 꾸밈을 찾는다
    $campGo = $(if ($baseText) { [regex]::Match($baseText, '(?ms)^--- !u!1 &(-?\d+)\nGameObject:(?:(?!^--- ).)*?m_Name: CR_Camp\n').Groups[1].Value } else { $null })
    if ($campGo) {
        $campTr = [regex]::Match($baseText, "(?ms)^--- !u!4 &(-?\d+)\nTransform:(?:(?!^--- ).)*?m_GameObject: \{fileID: $campGo\}").Groups[1].Value
        $goName = @{}; foreach ($m in [regex]::Matches($baseText, '(?ms)^--- !u!1 &(-?\d+)\nGameObject:(?:(?!^--- ).)*?m_Name: ([^\n]*)\n')) { $goName[$m.Groups[1].Value] = $m.Groups[2].Value }
        $odd = New-Object System.Collections.ArrayList; $seen = 0
        foreach ($b in [regex]::Split($baseText, '(?m)^(?=--- !u!)')) {
            $nm = $null
            if ($b.StartsWith('--- !u!1001 ') -and $b.Contains("m_TransformParent: {fileID: $campTr}")) {
                $nm = [regex]::Match($b, 'propertyPath: m_Name\n\s+value: ([^\n]*)').Groups[1].Value
                $wx = [regex]::Match($b, 'propertyPath: m_LocalPosition\.x\n\s+value: ([^\n]*)').Groups[1].Value; $wz = [regex]::Match($b, 'propertyPath: m_LocalPosition\.z\n\s+value: ([^\n]*)').Groups[1].Value
            } elseif ($b.StartsWith('--- !u!4 ') -and -not $b.StartsWith('--- !u!4 &' + $campTr) -and $b.Contains("m_Father: {fileID: $campTr}")) {
                $nm = $goName[[regex]::Match($b, 'm_GameObject: \{fileID: (-?\d+)').Groups[1].Value]
                $pm = [regex]::Match($b, 'm_LocalPosition: \{x: ([^,]+), y: ([^,]+), z: ([^}]+)\}'); $wx = $pm.Groups[1].Value; $wz = $pm.Groups[3].Value
            }
            if (-not $nm -or -not $wx -or -not $wz) { continue }
            $fx = F $wx; $fz = F $wz; if ([math]::Abs($fx) -gt 300 -or [math]::Abs($fz) -gt 300) { continue }   # 클로즈업 촬영 무대 제외
            $seen++; $ccx = [int][math]::Floor(($fx - $OFFX) / $MAPK); $ccz = [int][math]::Floor(($fz - $OFFZ) / $MAPK); $lv = gH $ccx $ccz
            if ($lv -ne 1) { [void]$odd.Add(("{0} ({1}, {2}) 칸 {3},{4} 높이 {5}" -f $nm, $wx, $wz, $ccx, $ccz, $lv)) }
        }
        Write-Output ("CR_Camp props checked={0}, not on level-1 ground={1}" -f $seen, $odd.Count)
        foreach ($o in ($odd | Select-Object -First 60)) { Write-Output "  $o" }
    }
}
if (-not $PreviewOnly) {
if ($baseText) { $text = $baseText } else { $text = [IO.File]::ReadAllText($template).Replace("`r`n", "`n") }
if (-not $text.EndsWith("`n")) { $text += "`n" }
if ($baseText) {
    # CR_Level(지형 블록아웃) 하위 트리 제거 — 프리팹 인스턴스와 stripped 객체까지 따라간다
    $cb = [regex]::Split($text, '(?m)^(?=--- !u!)')
    $head = $cb[0]; $cb = $cb[1..($cb.Count - 1)]
    $info = @{}; $byFather = @{}; $byParentPI = @{}; $byPI = @{}
    foreach ($b in $cb) {
        $m = [regex]::Match($b, '^--- !u!(\d+) &(-?\d+)( stripped)?'); $id = $m.Groups[2].Value; $ty = $m.Groups[1].Value
        $info[$id] = @{ type = $ty; stripped = $m.Groups[3].Success; text = $b }
        if (($ty -eq '4' -or $ty -eq '224') -and -not $m.Groups[3].Success) { $fa = [regex]::Match($b, 'm_Father: \{fileID: (-?\d+)').Groups[1].Value; if (-not $byFather[$fa]) { $byFather[$fa] = New-Object System.Collections.ArrayList }; [void]$byFather[$fa].Add($id) }
        if ($ty -eq '1001') { $tp = [regex]::Match($b, 'm_TransformParent: \{fileID: (-?\d+)').Groups[1].Value; if (-not $byParentPI[$tp]) { $byParentPI[$tp] = New-Object System.Collections.ArrayList }; [void]$byParentPI[$tp].Add($id) }
        if ($m.Groups[3].Success) { $pi = [regex]::Match($b, 'm_PrefabInstance: \{fileID: (-?\d+)').Groups[1].Value; if (-not $byPI[$pi]) { $byPI[$pi] = New-Object System.Collections.ArrayList }; [void]$byPI[$pi].Add($id) }
    }
    $lvName = $(if ($inPlace) { $Layout } else { 'CR_Level' })   # 제자리 재생성이면 이전 생성 루트, 아니면 CR 지형 블록아웃
    $lvGo = [regex]::Match($text, ('(?ms)^--- !u!1 &(-?\d+)\nGameObject:(?:(?!^--- ).)*?m_Name: ' + [regex]::Escape($lvName) + '\n')).Groups[1].Value
    if (-not $lvGo) { throw "$lvName not found" }
    $lvTr = [regex]::Match($info[$lvGo].text, '- component: \{fileID: (-?\d+)\}').Groups[1].Value
    $rm = @{}; $q = New-Object System.Collections.Queue
    function AddGo($go) { if (-not $go -or $go -eq '0' -or $rm.ContainsKey($go) -or -not $info.ContainsKey($go)) { return }; $rm[$go] = 1; foreach ($c in [regex]::Matches($info[$go].text, '- component: \{fileID: (-?\d+)\}')) { $rm[$c.Groups[1].Value] = 1 } }
    AddGo $lvGo; $q.Enqueue($lvTr)
    # 에디터에서 도구로 채워 둔 바닥 묶음(<Layout>_Underfill, 2026-11-06)도 함께 지운다: 생성 루트가 같은 타일을 다시 만든다
    $ufGo = ''; $ufTr = ''
    if ($inPlace) { $ufGo = [regex]::Match($text, ('(?ms)^--- !u!1 &(-?\d+)\nGameObject:(?:(?!^--- ).)*?m_Name: ' + [regex]::Escape("${Layout}_Underfill") + '\n')).Groups[1].Value }
    if ($ufGo) { $ufTr = [regex]::Match($info[$ufGo].text, '- component: \{fileID: (-?\d+)\}').Groups[1].Value; AddGo $ufGo; $q.Enqueue($ufTr) }
    while ($q.Count -gt 0) {
        $tr = $q.Dequeue(); $rm[$tr] = 1
        if ($byFather[$tr]) { foreach ($c in $byFather[$tr]) { $q.Enqueue($c); AddGo ([regex]::Match($info[$c].text, 'm_GameObject: \{fileID: (-?\d+)').Groups[1].Value) } }
        if ($byParentPI[$tr]) { foreach ($pi in $byParentPI[$tr]) { $rm[$pi] = 1; if ($byPI[$pi]) { foreach ($s in $byPI[$pi]) { $rm[$s] = 1; if ($info[$s].type -eq '4' -or $info[$s].type -eq '224') { $q.Enqueue($s) } } } } }
    }
    $kept = New-Object System.Text.StringBuilder; [void]$kept.Append($head); $nrm = 0
    foreach ($b in $cb) { $id = [regex]::Match($b, '^--- !u!\d+ &(-?\d+)').Groups[1].Value; if ($rm.ContainsKey($id)) { $nrm++ } else { [void]$kept.Append($b) } }
    $text = $kept.ToString()
    $text = $text.Replace("  - {fileID: $lvGo}`n", '').Replace("  - {fileID: $lvTr}`n", '')
    if ($ufGo) { $text = $text.Replace("  - {fileID: $ufGo}`n", '').Replace("  - {fileID: $ufTr}`n", '') }
    Write-Output ("base: removed {0} subtree blocks={1} (underfill group removed={2})" -f $lvName, $nrm, [bool]$ufGo)
    # 채집 지점 위치 보정: 섬을 옮긴 뒤 CR 해변 좌표(x 9~17)가 v3 해변(모래 윗면 −0.3, x 9~21)에 걸린다
    #  · 물고기 Fish1·Fish2 (x 17 → 23): 모래 위가 아니라 바다(수면 −0.6) 안으로
    #  · 조개 Clam1~3 (y −1.5 → −0.3): 모래 속에 묻히지 않게 모래 윗면으로
    #  · 작살 소품 CR_Camp/Spear_Wood ((16.3, −1.5) → (20.3, −0.3)): 모래 속에 묻혀 안 보이던 것을 생선 지점 앞 물가 모래 위로
    #    (같은 프리팹의 CR_WorkSpear 하위 근접 소품은 x 0이라 바뀌지 않는다)
    $fixes = 0
    $piFix = { param($guid, $edits) foreach ($b in [regex]::Split($script:text, '(?m)^(?=--- !u!)')) { if ($b -match '^--- !u!1001 ' -and $b -match "m_SourcePrefab: \{fileID: 100100000, guid: $guid") { $nb = $b; foreach ($e in $edits) { $nb = [regex]::Replace($nb, "(propertyPath: $([regex]::Escape($e[0]))\n\s+value: )$([regex]::Escape($e[1]))\n", "`${1}$($e[2])`n") }; if ($nb -ne $b) { $script:text = $script:text.Replace($b, $nb); $script:fixes++ } } } }
    & $piFix '52de217ec11e44719a796dffa1185cf0' @(,@('m_LocalPosition.x', '17', '23'))
    & $piFix 'c3a8a57d3b7e4b558d21716cfa2814f9' @(,@('m_LocalPosition.y', '-1.5', '-0.3'))
    & $piFix '5f7333a6a07a4f3c97604d98ba973f04' @(@('m_LocalPosition.x', '16.3', '20.3'), @('m_LocalPosition.y', '-1.5', '-0.3'))
    foreach ($p in @(@('{x: 17, y: -1.2, z: -7}', '{x: 23, y: -1.2, z: -7}'), @('{x: 9, y: -1.5, z: 5}', '{x: 9, y: -0.3, z: 5}'), @('{x: 13, y: -1.5, z: -15}', '{x: 13, y: -0.3, z: -15}'))) {
        $k = "m_LocalPosition: $($p[0])"; if (([regex]::Matches($text, [regex]::Escape($k))).Count -eq 1) { $text = $text.Replace($k, "m_LocalPosition: $($p[1])"); $fixes++ } }
    Write-Output ("CR base: gather-node position fixes={0} (expected 6 from CampingRestaurant, 0 in place)" -f $fixes)
    if ($Enclosed) {
        # 영업장 마커를 구조에 맞춘다(CR_Layout: CRGameplayServer가 읽는 좌표의 출처). 배치 범위 = $EncHall, 통로 = $EncAisle 열, 입장점 = $EncEntry
        function SetMarker($name, $pos, $scale) {
            $go = [regex]::Match($script:text, ('(?ms)^--- !u!1 &(-?\d+)\nGameObject:(?:(?!^--- ).)*?m_Name: ' + [regex]::Escape($name) + '\n')).Groups[1].Value
            if (-not $go) { Write-Output "  marker $name not found (skipped)"; return }
            $rxp = [regex]("(?ms)(^--- !u!4 &-?\d+\nTransform:(?:(?!^--- ).)*?m_GameObject: \{fileID: $go\}(?:(?!^--- ).)*?m_LocalPosition: )\{[^}]*\}")
            if (-not $rxp.IsMatch($script:text)) { Write-Output "  marker $name transform not found (skipped)"; return }
            $script:text = $rxp.Replace($script:text, ('${1}' + ('{{x: {0}, y: {1}, z: {2}}}' -f (N $pos[0]), (N $pos[1]), (N $pos[2]))), 1)
            if ($scale) {
                $rxs = [regex]("(?ms)(^--- !u!4 &-?\d+\nTransform:(?:(?!^--- ).)*?m_GameObject: \{fileID: $go\}(?:(?!^--- ).)*?m_LocalScale: )\{[^}]*\}")
                $script:text = $rxs.Replace($script:text, ('${1}' + ('{{x: {0}, y: {1}, z: {2}}}' -f (N $scale[0]), (N $scale[1]), (N $scale[2]))), 1)
            }
            Write-Output ("  marker {0} -> pos ({1}) scale ({2})" -f $name, ($pos -join ', '), $(if ($scale) { $scale -join ', ' } else { 'kept' }))
        }
        $hx0 = $EncHall[0] * $MAPK + $OFFX; $hx1 = ($EncHall[1] + 1) * $MAPK + $OFFX; $hz0 = $EncHall[2] * $MAPK + $OFFZ; $hz1 = ($EncHall[3] + 1) * $MAPK + $OFFZ
        SetMarker 'CR_TableHall' @((($hx0 + $hx1) / 2), 0, (($hz0 + $hz1) / 2)) @(($hx1 - $hx0), 1, ($hz1 - $hz0))
        SetMarker 'CR_TableBlock' @((($EncAisle + 0.5) * $MAPK + $OFFX), 0, (($hz0 + $hz1) / 2)) @($MAPK, 1, ($hz1 - $hz0))
        SetMarker 'CR_GuestEntry' @(($EncEntry[0] * $MAPK + $OFFX), 0, ($EncEntry[1] * $MAPK + $OFFZ)) $null
        # 테이블 배치 탑뷰 카메라: 홀 위 수직, 직교 size = 홀 깊이 / fill / 2
        $pcSize = ($hz1 - $hz0) / $EncPlaceCam.fill / 2
        SetMarker 'CR_PlaceCamera' @((($hx0 + $hx1) / 2), $EncPlaceCam.height, ((($hz0 + $hz1) / 2) - 2 * $pcSize * $EncPlaceCam.lift)) $null
        $pcGo = [regex]::Match($text, '(?ms)^--- !u!1 &(-?\d+)\nGameObject:(?:(?!^--- ).)*?m_Name: CR_PlaceCamera\n').Groups[1].Value
        if ($pcGo) {
            $rxz = [regex]("(?ms)(^--- !u!114 &-?\d+\nMonoBehaviour:(?:(?!^--- ).)*?m_GameObject: \{fileID: $pcGo\}(?:(?!^--- ).)*?\n  _size: )[^\n]*")
            if ($rxz.IsMatch($text)) { $text = $rxz.Replace($text, ('${1}' + (N $pcSize)), 1); Write-Output ("  CR_PlaceCamera ortho size -> {0}" -f (N $pcSize)) } else { Write-Output '  CR_PlaceCamera _size field not found (skipped)' }
        }
        $lifted = 0
        foreach ($b in [regex]::Split($text, '(?m)^(?=--- !u!)')) {
            if (-not $b.StartsWith('--- !u!1001 ')) { continue }
            foreach ($e in $EncLift) {
                if ($b.Contains("value: $($e[0])`n") -and $b -match "propertyPath: m_LocalPosition\.x\n\s+value: $([regex]::Escape($e[1]))\n" -and $b -match "propertyPath: m_LocalPosition\.z\n\s+value: $([regex]::Escape($e[2]))\n") {
                    $nb = [regex]::Replace($b, '(propertyPath: m_LocalPosition\.y\n\s+value: )[^\n]*\n', ('${1}' + $e[3] + "`n"))
                    if ($nb -ne $b) { $text = $text.Replace($b, $nb); $lifted++ }
                }
            }
        }
        Write-Output ("  lifted props onto the wall mounds={0} (expected {1}, 0 once done)" -f $lifted, $EncLift.Count)
    }
    # ID 충돌 검사 (지운 블록의 ID는 다시 써도 된다)
    foreach ($b in [regex]::Matches($sb.ToString(), '(?m)^--- !u!\d+ &(-?\d+)')) { $bid = $b.Groups[1].Value; if ($info.ContainsKey($bid) -and -not $rm.ContainsKey($bid)) { throw "fileID collision $bid" } }
}
$rx = [regex]'(m_GameObject: \{fileID: 818156680846524698\}\n  serializedVersion: 2\n  m_LocalRotation: \{[^}]*\}\n  m_LocalPosition: \{x: [^,]+, y: )[^,]+'
if (-not $rx.IsMatch($text)) { throw 'Plane transform not found' }
$text = $rx.Replace($text, '${1}-3', 1)
# SceneTable: 루트 등록 + prefabList 합치기 (중복 guid 제외)
$iv = $text.IndexOf("  rootVoxelTerrains: []`n  prefabList:`n"); if ($iv -lt 0) { throw 'SceneTable marker not found' }
$existing = @{}; foreach ($m in [regex]::Matches($text, 'prefabList:\n((?:  - \{fileID: -?\d+, guid: \w+, type: 3\}\n)*)')) { foreach ($g in [regex]::Matches($m.Groups[1].Value, 'guid: (\w+)')) { $existing[$g.Groups[1].Value] = 1 } }
$pe = ''; foreach ($s in $used.Values) { if (-not $existing.ContainsKey($s.guid)) { $pe += "  - {fileID: $($s.go), guid: $($s.guid), type: 3}`n" } }
$mk = "  rootVoxelTerrains: []`n  prefabList:`n"
$text = $text.Substring(0, $iv) + "  - {fileID: $rootGo}`n" + $mk + $pe + $text.Substring($iv + $mk.Length)
# SceneRoots(있으면)에도 루트 Transform 등록
$sr = [regex]::Match($text, '(?ms)^--- !u!1660057539 &\d+\nSceneRoots:\n  m_ObjectHideFlags: 0\n  m_Roots:\n((?:  - \{fileID: -?\d+\}\n)*)')
if ($sr.Success) { $at = $sr.Groups[1].Index + $sr.Groups[1].Length; $text = $text.Substring(0, $at) + "  - {fileID: $rootTr}`n" + $text.Substring($at) }
$text = $text.TrimEnd("`n") + "`n" + $sb.ToString()
$utf8 = New-Object System.Text.UTF8Encoding($false)
[IO.File]::WriteAllText($outScene, $text, $utf8)
if (-not (Test-Path "$outScene.meta")) {
    $sg = -join ((1..32) | ForEach-Object { '0123456789abcdef'[(Get-Random -Maximum 16)] })
    [IO.File]::WriteAllText("$outScene.meta", "fileFormatVersion: 2`nguid: $sg`nDefaultImporter:`n  externalObjects: {}`n  userData: `n  assetBundleName: `n  assetBundleVariant: `n", $utf8)
}
[IO.File]::WriteAllText($csvOut, (($csv -join "`n") + "`n"), $utf8)
}   # -PreviewOnly가 아니면 여기까지 Scene·좌표표 쓰기
$utf8 = New-Object System.Text.UTF8Encoding($false)

# ------------------------------------------------------------------ 높이맵 텍스트·지도 PNG
$roadCells = @{}; foreach ($it in $items) { if ($it.src.name -like 'Tile_road*' -or $it.src.name -like 'Tile_crossroads*') { $roadCells["$([math]::Floor($it.x)),$([math]::Floor($it.z))"] = 1 } }
$farmCells = @{}; foreach ($it in $items) { if ($it.src.name -like 'Farmland*') { $farmCells["$([math]::Floor($it.x)),$([math]::Floor($it.z))"] = 1 } }
$lines = New-Object System.Collections.ArrayList
[void]$lines.Add("$Layout heightmap (x $X0..$X1 →, z $Z1..$Z0 ↓) . 물  1/2/3 단  = 길  # 밭")
for ($z = $Z1; $z -ge $Z0; $z--) {
    $ln = ('{0,4} ' -f $z)
    for ($x = $X0; $x -le $X1; $x++) { $k = "$x,$z"; $h = gH $x $z; $ln += $(if ($roadCells[$k]) { '=' } elseif ($farmCells[$k]) { '#' } elseif ($h -eq 0) { '.' } else { "$h" }) }
    [void]$lines.Add($ln)
}
[IO.File]::WriteAllText($asciiOut, (($lines -join "`n") + "`n"), $utf8)

Add-Type -AssemblyName System.Drawing
$cs = 12; $pad = 40
$bmp = New-Object System.Drawing.Bitmap (($GW * $cs) + 2*$pad), (($GD * $cs) + 2*$pad)
$gr = [System.Drawing.Graphics]::FromImage($bmp); $gr.SmoothingMode = 'AntiAlias'; $gr.Clear([System.Drawing.Color]::FromArgb(255, 250, 248, 240))
function Col($r, $g, $b) { return New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, $r, $g, $b)) }
$cWater = Col 120 190 225; $cSand = Col 238 220 170; $c1 = Col 160 210 120; $c2 = Col 110 175 85; $c3 = Col 70 135 60; $cRoad = Col 225 200 150; $cFarm = Col 160 115 75
function CellXY($x, $z) { return @(($pad + ($x - $X0) * $cs), ($pad + ($Z1 - $z) * $cs)) }
for ($x = $X0; $x -le $X1; $x++) { for ($z = $Z0; $z -le $Z1; $z++) {
    $h = gH $x $z; $p = CellXY $x $z; $k = "$x,$z"
    $isSand = $false; if ($h -eq 0) { foreach ($sr in $sandRects) { if ($x -ge $sr[0] -and $x -lt $sr[1] -and $z -ge $sr[2] -and $z -lt $sr[3]) { $isSand = $true } } }
    $br = $(if ($roadCells[$k]) { $cRoad } elseif ($farmCells[$k]) { $cFarm } elseif ($h -eq 3) { $c3 } elseif ($h -eq 2) { $c2 } elseif ($h -eq 1) { $c1 } elseif ($isSand) { $cSand } else { $cWater })
    $gr.FillRectangle($br, $p[0], $p[1], $cs, $cs)
} }
$pen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(110, 40, 60, 40)), 1
for ($x = $X0; $x -le $X1; $x++) { for ($z = $Z0; $z -le $Z1; $z++) { $h = gH $x $z; $p = CellXY $x $z
    if ((gH ($x+1) $z) -ne $h) { $gr.DrawLine($pen, $p[0]+$cs, $p[1], $p[0]+$cs, $p[1]+$cs) }
    if ((gH $x ($z-1)) -ne $h) { $gr.DrawLine($pen, $p[0], $p[1]+$cs, $p[0]+$cs, $p[1]+$cs) } } }
$dot = Col 60 60 60; $dotW = Col 40 110 200; $dotK = Col 200 80 40
foreach ($it in $items) {
    if ($it.group -like 'Terrain_*' -or ($it.group -eq 'Paths' -and $it.src.name -like 'Tile_*') -or ($it.group -like 'Demo_*' -and $it.src.name -notlike 'WoodFence' -and $it.src.name -notlike 'Tree*' -and $it.src.name -notlike '*_tree')) { continue }
    $px = $pad + ($it.x - $X0) * $cs; $py = $pad + ($Z1 + 1 - $it.z) * $cs
    $br = $(if ($it.group -eq 'Water') { $dotW } elseif ($it.group -eq 'Kitchen' -or $it.group -eq 'Camp') { $dotK } else { $dot })
    if ($it.src.name -in 'Water','SandRect','GrassSlope') { continue }
    $gr.FillEllipse($br, $px - 3, $py - 3, 6, 6)
}
$slopeBr = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(160, 230, 230, 120))
foreach ($s in $slopeRects) { $p = CellXY $s[0] ($s[3]-1); $gr.FillRectangle($slopeBr, $p[0], $p[1], ($s[1]-$s[0])*$cs, ($s[3]-$s[2])*$cs) }
$fallBr = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 30, 90, 200))
foreach ($f in $fallRects) { $p = CellXY $f[0] ([math]::Round($f[2])); $gr.FillRectangle($fallBr, $p[0], $p[1] + $cs - 4, ($f[1]-$f[0])*$cs, 6) }
$font = New-Object System.Drawing.Font 'Malgun Gothic', 11, ([System.Drawing.FontStyle]::Bold)
$small = New-Object System.Drawing.Font 'Malgun Gothic', 9
$ink = Col 30 30 30
if ($Enclosed) {   # 영업장 테두리(굵은 주황)와 테이블 배치 범위(주황 빗금 대신 반투명 칠)
    $yardPen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 215, 95, 30)), 3
    $hallBr = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(70, 235, 120, 40))
    $p = CellXY $EncHall[0] $EncHall[3]; $gr.FillRectangle($hallBr, $p[0], $p[1], ($EncHall[1]-$EncHall[0]+1)*$cs, ($EncHall[3]-$EncHall[2]+1)*$cs)
    $p = CellXY $EncYard[0] $EncYard[3]; $gr.DrawRectangle($yardPen, $p[0], $p[1], ($EncYard[1]-$EncYard[0]+1)*$cs, ($EncYard[3]-$EncYard[2]+1)*$cs)
}
if ($Layout -eq 'CampIsland') { $labels = $CampLabels } elseif ($Enclosed) { $labels = $EncLabels } else { $labels = @(@(8,-13,'입구'),@(5,-7,'입구 광장'),@(-1,0,'오솔길'),@(-9,4,'서쪽 숲(Demo)'),@(8,15,'텃밭(Demo)'),@(13,-3,'남쪽 숲 둔덕(Demo)'),@(20,9,'캠프 홀'),@(21,15,'모닥불·텐트'),@(27,12,'조리대'),@(-8,24,'연못'),@(18,26,'테라스'),@(2,29,'강(동서)'),@(2,18,'물길'),@(20,30,'쌍폭포'),@(6,36,'과일나무 산책길'),@(4,41,'손님 집터'),@(22,42,'주인 집'),@(-12,44,'숲 언덕·그네'),@(33,20,'해변'),@(43,8,'등대 섬'),@(37,6,'부두'),@(28,32,'전망대'),@(42,30,'바다')) }
foreach ($l in $labels) { $p = CellXY $l[0] $l[1]; $gr.DrawString($l[2], $font, $ink, $p[0], $p[1]) }
for ($x = $X0; $x -le $X1; $x += 10) { $p = CellXY $x $Z0; $gr.DrawString("x$x", $small, $ink, $p[0], $p[1] + $cs + 4) }
for ($z = $Z0; $z -le $Z1; $z += 10) { $p = CellXY $X0 $z; $gr.DrawString("z$z", $small, $ink, 2, $p[1]) }
$gr.DrawString(("$Layout 배치도 — 1칸 {0} m, 연두 1단(윗면 0) · 초록 2단(+{0}) · 진초록 3단(+{1})" -f $MAPK, (2*$MAPK)) + ' · 노랑 비탈 · 파랑 띠 폭포 · 점 소품(주황 캠프·조리대) · 좌표 x/z는 칸', $small, $ink, $pad, 8)
$bmp.Save($pngOut, [System.Drawing.Imaging.ImageFormat]::Png); $gr.Dispose(); $bmp.Dispose()

$byGroup = $items | Group-Object group | ForEach-Object { "{0}={1}" -f $_.Name, $_.Count }
Write-Output ("items={0} usedPrefabs={1} root={2}" -f $items.Count, $used.Count, $rootGo)
Write-Output ($byGroup -join ' ')
Write-Output (($tileCount.GetEnumerator() | ForEach-Object { "{0}={1}" -f $_.Key, $_.Value }) -join ' ')
Write-Output ("fixes: " + (($fixLog | Select-Object -First 30) -join '; '))
