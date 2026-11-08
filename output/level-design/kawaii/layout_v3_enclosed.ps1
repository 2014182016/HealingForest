# KawaiiIsland_v3 구조 v2 "둘러싸인 영업장" — gen_kawaii_island.ps1 -Layout KawaiiIsland_v3 -Structure enclosed 에서 dot-source
# 사용자 요청(2026-11-05): 입구 광장 길목이 있고, 캠핑장 뒤는 언덕으로 막히고, 영업장 경계가 막혀 있어야 한다.
#   테이블 배치 범위는 이 경계 안. 폭포 애셋은 나중에. 언덕 위에는 주인 집과 손님 집터.
# 칸 좌표(1칸 = 2 m). 월드 = (2·칸x − 56, 2·칸z − 22): 섬을 v1보다 1 m 서쪽에 두어 칸 경계가 CR 격자(짝수 m)와 맞는다.
#   CR 캠프(x −16~6, z −6~12) = 칸 x 20~30, z 8~16.  손님 입장점 (−5, −11) = 칸 (25.5, 5.5) = 길목 문.
# 축: 입구(25, −12) → 입구 숲길 → 광장(z −6~1) → 길목(z 2~5, 폭 3칸) → 영업장(x 19~31, z 6~18) → 계단(z 20~22) → 언덕 산책길(z 23)

$EncClear = @(@(18, 32, 2, 19), @(19, 31, -12, 1))   # Demo 소품을 치우는 구역(영업장·남쪽 벽·광장·입구 숲길)

$EncTerrain = {
    $script:chan = @(0..6 | Where-Object { (gH $_ 12) -eq 0 })   # Demo 남북 물길 열
    if ($chan.Count -eq 0) { throw 'channel not found' }
    RectSet 18 31 6 18 1             # 영업장 바닥(안쪽 x 19~31, z 6~18) + 서쪽 생울타리 띠(x 18)
    RectRaise (-10) 15 18 27 1       # 서쪽 둑(연못가)
    foreach ($cx in $chan) { RectSet $cx $cx 9 27 0 }   # 남북 물길 연장
    RectSet (-8) (-5) 20 23 0        # 연못
    RectSet $X0 15 28 29 0           # 강(동서)은 서쪽 구간만: 캠프 뒤는 언덕이 막는다
    RectSet (-12) 31 30 47 2         # 집 언덕 + 숲 언덕 (2단)
    RectSet 16 31 19 29 2            # 캠프 뒤 언덕: 절벽 면 z 19가 영업장 북쪽 벽
    RectSet 24 26 19 21 1            # 계단 홈 (영업장 → 언덕)
    RectSet 20 30 38 45 3            # 언덕 꼭대기 (큰 나무)
    RectSet (-12) (-7) 39 47 3       # 숲 언덕 꼭대기
    RectSet 17 23 2 5 2; RectSet 27 32 2 5 2   # 남쪽 벽: 숲 둔덕 2개
    RectSet 24 26 2 5 1              # 길목 (폭 3칸)
    RectSet 19 31 (-6) 1 1           # 입구 광장
    RectSet 21 29 (-12) (-7) 1       # 입구 숲길
    RectSet 43 47 2 6 1; RectSet 44 46 3 5 2   # 등대 섬
}

$EncProps = {
    # ---- 길: 입구 → 광장 → 길목 → 영업장 문 / 언덕 산책길
    $axis = @(); for ($z = -12; $z -le 5; $z++) { $axis += ,@(25, $z) }
    AutoRoads $axis @(,@(25, 6))
    Road 18 13 'Tile_road' 0; Road 19 13 'Tile_road_end' 0                       # 텃밭 길 → 서문
    $hill = @(,@(25, 22)); for ($x = 17; $x -le 30; $x++) { $hill += ,@($x, 23) }
    for ($z = 24; $z -le 33; $z++) { $hill += ,@(18, $z) }
    for ($x = 0; $x -le 31; $x++) { $hill += ,@($x, 34) }
    $hill += ,@(26, 35); $hill += ,@(25, 24); $hill += ,@(25, 25)
    AutoRoads $hill @(@(25, 21), @(26, 36), @(25, 26))

    # ---- 다리·비탈 (높은 쪽 +z)
    A 'Paths' 'Bridge' ($chan[0] + 1.0) 0 22.5 0 1 1 1 'Bridge_Channel_North'
    A 'Paths' 'Bridge' 38.0 (-0.15) 4.5 0 1 1 1 'Pier_1'; A 'Paths' 'Bridge' 40.3 (-0.15) 4.5 0 1 1 1 'Pier_2'; A 'Paths' 'Bridge' 42.6 (-0.15) 4.5 0 1 1 1 'Pier_3'
    Slope 24 27 20 22 0 1 'Stairs_Camp'          # 영업장(1단) → 언덕(2단)
    Slope 24 28 36 38 1 1 'Stairs_Top'           # 2단 → 꼭대기 3단
    Slope (-11) (-8) 37 39 1 1 'Stairs_ForestTop'

    # ---- 물: 숲 언덕 계단 폭포만. 캠프 뒤 쌍폭포(절벽 면 z 19, x 21~23 · 27~29)는 애셋을 받은 뒤 추가한다
    [void]$fallRects.Add(@(-11, -9, 30))
    Wat (-11) (-9) 30.2 33 1.03 0.06 'Cascade_Source'; A 'Water' 'Water' (-10) 0.37 29.8 0 2 1.34 0.25 'Cascade_Fall'
    Wat (-12) (-10) 39.2 41 2.03 0.06 'Cascade_Top'; A 'Water' 'Water' (-11) 1.5 38.8 0 2 1.0 0.25 'Cascade_Step'

    # ---- 해변
    Sand 26 38 (-10) 28 'Beach_South'
    Sand 32 38 30 48 'Beach_North'

    # ---- 입구 숲길·광장
    A 'Plaza' 'FenceArch' 25.5 0 (-11.6) 0 1.6 1.8 1.6 'Arch_Entrance'
    PF 'Plaza' 'BoardNotice' 27.3 (-11.3) 0 0.8 'Sign_Campsite'
    $n = 0
    foreach ($t in @(@(22.0,-11.0),@(23.3,-9.2),@(21.8,-8.0),@(23.2,-7.3),@(27.2,-10.2),@(28.4,-8.9),@(27.0,-7.6),@(28.7,-7.4))) { $n++; P 'Plaza' $(if ($n % 2) { 'Tree_01' } else { 'Tree_02' }) $t[0] $t[1] ($n*47) (0.95 + 0.05*($n % 3)) ("Entrance_Tree_{0}" -f $n) }
    PF 'Plaza' 'Awning' 21.5 (-3.5) 0 1.3 'Stall_Buy'
    PF 'Plaza' 'Crate' 21.5 (-3.5 - (Mtr 0.8)) 0 0.8 'Stall_Crate'; PF 'Plaza' 'Barrel' (21.5 + (Mtr 0.8)) (-3.5 + (Mtr 0.4)) 0 0.9 'Stall_Barrel'
    PF 'Plaza' 'BoardNotice' 29.5 (-3.5) 0 1 'Notice_Board'
    PF 'Plaza' 'FlagPole' 29.0 (-0.5) 0 1.2 'Plaza_Flag'
    for ($i = 0; $i -lt 6; $i++) { $a = 2*[math]::PI*$i/6; PF 'Plaza' 'Rock_04' (29.0 + (Mtr 1.0)*[math]::Cos($a)) (-0.5 + (Mtr 1.0)*[math]::Sin($a)) ($i*50) 0.4 ("Flag_Stone_{0}" -f ($i+1)) }
    PF 'Plaza' 'TreeStump' 22.5 (-0.6) 0 1.4 'Plaza_Bench_W'; PF 'Plaza' 'TreeStump' 28.0 (-5.2) 40 1.4 'Plaza_Bench_E'
    foreach ($f in @(@(19.6,-5.5,'Flower_02'),@(30.6,-5.4,'Flower_05'),@(19.6,1.4,'Flower_04'),@(30.5,1.4,'Flower_03'),@(23.6,1.5,'Flower_01'),@(27.4,1.5,'Flower_02'))) { P 'Plaza' $f[2] $f[0] $f[1] 0 1 ("Plaza_{0}" -f $f[2]) }

    # ---- 남쪽 벽 숲 둔덕(2단) — 길목 양옆
    $n = 0
    foreach ($t in @(@(18.4,3.4),@(20.4,4.3),@(22.4,3.0),@(19.6,2.6),@(22.6,4.6),@(27.6,3.0),@(29.5,4.3),@(31.4,3.2),@(28.6,4.7),@(30.6,2.6))) { $n++; P 'Enclosure' $(if ($n % 2) { 'Tree_02' } else { 'Tree_01' }) $t[0] $t[1] ($n*61) (0.95 + 0.06*($n % 3)) ("Wall_Tree_{0}" -f $n) }
    foreach ($b in @(@(23.3,2.5),@(23.4,5.3),@(27.5,5.3),@(27.4,2.4))) { P 'Enclosure' 'Bush_02' $b[0] $b[1] 0 1 'Pass_Bush' }

    # ---- 영업장 경계: 남 = 둔덕 + 문, 북 = 언덕 절벽, 서·동 = 울타리(Kawaii WoodFence, Collider 있음)
    A 'Enclosure' 'FenceArch' 25.5 0 5.95 0 1.6 1.8 1.6 'Arch_Camp'
    A 'Enclosure' 'WoodFence' 24.5 0 5.98 0 1 1 1 'Gate_Fence_W'; A 'Enclosure' 'WoodFence' 26.5 0 5.98 0 1 1 1 'Gate_Fence_E'
    for ($z = 6; $z -le 18; $z++) {
        if ($z -ne 13) { A 'Enclosure' 'WoodFence' 19.02 0 ($z + 0.5) 90 1 1 1 ("Fence_W_{0}" -f $z) }                 # 서문 z 13 (텃밭 길)
        if ($z -ne 13 -and $z -ne 14) { A 'Enclosure' 'WoodFence' 31.98 0 ($z + 0.5) 90 1 1 1 ("Fence_E_{0}" -f $z) }   # 동문 z 13~14 (해변) — 테이블 배치 범위(z 6~12) 밖
    }
    foreach ($z in 6.5, 8.5, 10.5, 15.5, 17.5) { P 'Enclosure' $(if ([int]$z % 4 -eq 0) { 'Bush_01' } else { 'Bush_02' }) 18.5 $z 0 1 'Hedge_W' }
    P 'Enclosure' 'Tree_01' 18.4 11.8 30 0.9 'Hedge_Tree_1'; P 'Enclosure' 'Tree_02' 18.4 14.4 80 0.9 'Hedge_Tree_2'

    # ---- 서쪽 둑: 연못
    PF 'Bank' 'FishShadow' (-6.5) 21.5 30 1.5 'Fish_Pond'
    foreach ($g in @(@(-8.6,22.6),@(-4.4,20.4),@(-4.5,23.4))) { P 'Bank' 'Grass_04' $g[0] $g[1] 0 1.4 'Pond_Reed' }
    P 'Bank' 'Rock_02' (-4.3) 21.6 0 0.6 'Pond_Rock'; P 'Bank' 'Flower_01' (-9.4) 21.0 0 1 'Pond_Flower'
    foreach ($t in @(@(-2.5,24.5,'Tree_01'),@(8.5,25.5,'Tree_02'),@(13.5,24.0,'Tree_01'),@(-9.5,25.5,'Tree_02'))) { P 'Bank' $t[2] $t[0] $t[1] 0 1 'Bank_Tree' }
    PF 'Bank' 'HerbLeaf' (-3.5) 22.5 0 1.6 'Herb_Pond'

    # ---- 언덕 위: 계단 위 정면에 주인 집, 양옆과 서쪽에 손님 집터 3곳
    PF 'Hill' 'CampTent' 25.5 28.0 0 3.2 'House'
    PF 'Hill' 'BoardDisplay' (25.5 + (Mtr 3.0)) (28.0 - (Mtr 3.6)) 180 0.3 'House_Sign'
    PF 'Hill' 'Barrel' (25.5 - (Mtr 3.2)) (28.0 - (Mtr 2.6)) 0 1 'House_Barrel'
    P 'Hill' 'FlowerBush_pink' 23.5 25.2 0 1 'House_Flower_W'; P 'Hill' 'FlowerBush_yellow' 27.5 25.2 0 1 'House_Flower_E'
    P 'Hill' 'Rock_01' 22.0 19.6 0 0.8 'Fall_Spot_W'; P 'Hill' 'Rock_01' 28.9 19.6 40 0.8 'Fall_Spot_E'   # 쌍폭포 자리 표시
    P 'Hill' 'Tree_02' 28.8 44.3 0 2.2 'Landmark_Tree'
    $fruit = 'Apple_tree','Peach_tree','Pear_tree','Mango_tree','Avocado_tree','Orange_juice_tree','Pomegranate_tree'
    $spots = @(@(17.5,21.4),@(19.5,21.4),@(21.5,21.4),@(28.6,21.4),@(30.4,21.4),@(16.9,27.5),@(16.9,31.5))
    for ($i = 0; $i -lt 7; $i++) { P 'Hill' $fruit[$i] $spots[$i][0] $spots[$i][1] 0 1 ("Orchard_{0}" -f $fruit[$i]) }
    foreach ($g in @(@(19,25,'Guest1'),@(28,25,'Guest2'),@(12,36,'Guest3'))) {
        $gx = $g[0]; $gz = $g[1]
        for ($j = 0; $j -lt 3; $j++) { A 'Hill' 'WoodFence' ($gx + 0.5 + $j) 1 ($gz + 0.05) 0 1 1 1 ("{0}_Fence_S" -f $g[2]); A 'Hill' 'WoodFence' ($gx + 0.5 + $j) 1 ($gz + 2.95) 0 1 1 1 ("{0}_Fence_N" -f $g[2]) }
        for ($j = 0; $j -lt 3; $j++) { A 'Hill' 'WoodFence' ($gx + 0.05) 1 ($gz + 0.5 + $j) 90 1 1 1 ("{0}_Fence_W" -f $g[2]); A 'Hill' 'WoodFence' ($gx + 2.95) 1 ($gz + 0.5 + $j) 90 1 1 1 ("{0}_Fence_E" -f $g[2]) }
        PF 'Hill' 'FlagPole' ($gx + 1.5) ($gz + 1.5) 0 1.2 ("{0}_Flag" -f $g[2])
    }
    PF 'Hill' 'FlagPole' 30.5 22.4 0 1.3 'Lookout_Flag'; PF 'Hill' 'StumpMoss' (30.5 - (Mtr 1.0)) 22.4 0 0.9 'Lookout_Seat'
    $ht = 0
    foreach ($t in @(@(1.5,31.5),@(7.5,31.0),@(13.5,31.5),@(2.5,44.5),@(7.5,46.5),@(12.5,44.0),@(17.5,46.0),@(19.0,41.5),@(31.0,46.5),@(31.0,37.0),@(-2.5,40.5),@(-1.5,45.5),@(21.8,29.3),@(30.6,29.0),@(22.0,32.5),@(29.5,32.0))) {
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

    # ---- 해변·부두·등대 섬
    foreach ($c in @(@(34.5,0.5),@(35.5,12.5),@(36.5,22.5),@(34.0,40.0))) { A 'Beach' 'BeachClam' $c[0] (-0.15) $c[1] 0 1.3 1.3 1.3 'Clam' }
    A 'Beach' 'CampTent' 35.0 (-0.15) 17.0 0 1.0 1.0 1.0 'Beach_Camp_Tent'
    A 'Beach' 'Box' (35.0 + (Mtr 2.0)) (-0.15) (17.0 - (Mtr 0.8)) 0 1.3 1.3 1.3 'Beach_Camp_Box' $true
    A 'Beach' 'StumpMoss' (35.0 - (Mtr 1.8)) (-0.15) (17.0 - (Mtr 1.2)) 0 0.9 0.9 0.9 'Beach_Camp_Seat'
    foreach ($r in @(@(37.4,-6.0,'Rock_01',1.0),@(33.5,26.4,'Rock_02',0.8),@(37.2,33.0,'Rock_04',0.9),@(36.6,45.5,'Rock_03',1.0))) { A 'Beach' $r[2] $r[0] (-0.3) $r[1] 0 $r[3] $r[3] $r[3] 'Beach_Rock' }
    foreach ($b in @(@(33.0,8.0),@(33.2,36.0),@(33.0,44.0))) { A 'Beach' 'Bush_01' $b[0] (-0.15) $b[1] 0 0.9 0.9 0.9 'Beach_Bush' }
    A 'Beach' 'FishShadow' 41.0 (-0.3) 12.0 20 1.5 1.5 1.5 'Fish_Sea_1'; A 'Beach' 'FishShadow' 48.5 (-0.3) 7.5 70 1.5 1.5 1.5 'Fish_Sea_2'
    PF 'Islet' 'FlagPole' 45.5 4.5 0 4 'Lighthouse'; PF 'Islet' 'RockLong' (45.5 - (Mtr 0.6)) (4.5 - (Mtr 0.6)) 0 2.5 'Lighthouse_Rock'
    PF 'Islet' 'StumpMoss' 43.7 2.6 0 0.9 'Fishing_Seat'; P 'Islet' 'Bush_02' 47.3 6.3 0 0.8 'Islet_Bush'
}

$EncLabels = @(@(24,-13,'입구'),@(22,-9,'입구 숲길'),@(20,-2,'입구 광장'),@(27,4,'길목'),@(17,4,'숲 둔덕(벽)'),@(20,9,'식당 홀(테이블 배치 범위)'),@(20,15,'모닥불·조리대'),@(19,18,'영업장'),@(20,20,'폭포 자리'),@(27,20,'폭포 자리'),@(22,28,'주인 집'),@(18,26,'손님1'),@(28,26,'손님2'),@(11,38,'손님3'),@(22,42,'언덕 꼭대기·큰 나무'),@(3,35,'산책길'),@(-12,44,'숲 언덕·그네'),@(8,15,'텃밭(Demo)'),@(-9,4,'서쪽 숲(Demo)'),@(8,-3,'남쪽 숲(Demo)'),@(-8,24,'연못'),@(2,29,'강'),@(33,20,'해변'),@(32,14,'동문'),@(15,13,'서문'),@(43,8,'등대 섬'),@(37,6,'부두'),@(42,30,'바다'))
# 지도에 겹쳐 그리는 영업장 테두리(안쪽 칸 범위)와 테이블 배치 범위
$EncYard = @(19, 31, 6, 18)
$EncHall = @(19, 31, 6, 15)   # 2026-11-06: 조리대·모닥불·재료 상자도 옮길 수 있게 조리 구역(z 13~15)까지 넓힘
# 생성기가 Scene 마커에 그대로 써 넣는 값: 통로 열(길목에서 계단까지 비워 둘 칸 열), 손님 입장점(영업장 문 바로 앞 칸 중심)
$EncAisle = 25
$EncEntry = @(25.5, 5.5)
# 테이블 배치 탑뷰 카메라(CR_PlaceCamera: 직교, 수직 아래). 홀 깊이가 화면 높이의 fill만큼 차도록 직교 size를 정하고,
# 아래 버튼 줄을 피하도록 화면 높이의 lift만큼 홀을 위쪽에 잡는다. height는 나무·언덕보다 높으면 된다
$EncPlaceCam = @{ height = 40.0; fill = 0.50; lift = 0.05 }   # 2026-11-06: 홀이 20 m로 깊어짐. 위 안내 글자 3줄(화면의 약 20%)과 아래 버튼 줄(약 30%)을 피한다(직교 size 20, z −2). Play 캡처로 맞춤
# 새 지형에 묻히는 기존 CR_Camp 꾸밈(월드 x, z 문자열 → 새 y): 남쪽 벽 둔덕 위로 올린다
$EncLift = @(@('Tree_Birch', '-12', '-18', 2), @('Tree_Birch', '1', '-18', 2))
