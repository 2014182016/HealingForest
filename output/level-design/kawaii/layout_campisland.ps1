# CampIsland (튜토리얼 맵) 배치 — gen_kawaii_island.ps1 -Layout CampIsland 에서 dot-source
# 원본: 2026-11-04 제공 지형 블록판 CampIsland(케니 참고 섬, 2 m 격자). Kawaii 1칸 = 2 m로 같은 구도를 다시 깐다.
# 칸 좌표 c ↔ 원본 월드 w : c = (w + 1) / 2   (출력 world = c × 2 − 1)
# 높이: 원본 해변 0 / 잔디 1 / 절벽 1단 3 / 2단 5  →  Kawaii 해변 −0.3 / 1단 0 / 2단 2 / 3단 4
function CW($w) { return ($w + 1) / 2 }

$CampTerrain = {
    RectSet (-6) 6 (-6) 5 1          # 잔디 섬 (원본 x −13~13, z −10~10 → z는 남쪽 호수 둑 때문에 −13까지)
    RectSet (-4) 4 3 5 2             # 절벽 1단 (원본 x −9~9, z 5~9 → 뒤쪽 끝까지)
    sH 3 3 1                         # 1단 비탈 홈 (원본 Cliff_Ramp_T1 x 5~7, z 5~7)
    RectSet (-4) (-1) 3 5 3; RectSet 0 2 4 5 3   # 절벽 2단 (원본 Cliff_T2_Back + WestFront)
    RectSet 1 1 1 2 0                # 강 남북 1 (원본 x 1~3, z 1~5)
    RectSet (-2) 1 0 0 0             # 강 동서 (원본 x −5~3, z −1~1)
    RectSet (-2) (-2) (-2) (-1) 0    # 강 남북 2 (원본 x −5~−3, z −5~−1)
    RectSet (-3) (-2) (-4) (-3) 0    # 호수 (원본 x −7~−3, z −9~−5)
}

$CampProps = {
    # ---- 길·다리·문
    AutoRoads @(@(-4,-2),@(-4,-1),@(-4,0),@(-3,-2),@(-1,-2),@(0,-2),@(1,-2),@(2,-2),@(3,-2),@(0,-1),@(0,1),@(3,-1),@(3,0),@(3,1),@(3,2)) @(@(-2,-2),@(0,0),@(-4,-3),@(4,0))
    A 'Paths' 'Bridge' 0.5 0 0.5 90 1 1 1 'Bridge_Main'           # 강 동서 위, 남북으로 건넘
    A 'Paths' 'Bridge' (-1.5) 0 (-1.5) 0 1 1 1 'Bridge_Lake'      # 강 남북 2 위, 동서로 건넘
    Slope 3 4 3 4 0 1 'Cliff_Ramp_T1'                              # 1단 → 2단 (높은 쪽 북)
    PF 'Paths' 'FenceArch' (-3.5) (-2.0) 0 1.6 'Arch_Entrance'
    PF 'Farm' 'FenceArch' 4.0 0.5 90 1.4 'Farm_Gate'

    # ---- 물 (해수면은 Demo ToonWater 평면, 폭포·수원은 제공 WaterVolume)
    Wat 1 2 4.1 6 2.03 0.06 'Water_Source_T2'
    Fall 1 2 3.85 2.0 1.0 'Waterfall_Upper'
    Wat 1 2 3.0 3.8 1.03 0.06 'Water_Ledge_T1'
    Fall 1 2 2.85 1.0 (-0.3) 'Waterfall_Lower'
    P 'Water' 'Rock_04' (-3.3) (-3.6) 0 0.6 'Lake_Rock'
    P 'Water' 'Grass_03' (-1.6) (-3.8) 0 1.2 'Lake_Reed_1'; P 'Water' 'Grass_04' (-3.4) (-4.1) 60 1.2 'Lake_Reed_2'
    PF 'Water' 'FishShadow' (-2.5) (-3.5) 30 1.5 'Lake_Fish'

    # ---- 해변 (원본 x −15~18, z −14~12 → 남쪽은 섬 둑 확장만큼 넓힘)
    Sand (-7) 9.5 (-9) (-6) 'Beach_South'; Sand (-7) 9.5 6 6.5 'Beach_North'; Sand (-7) (-6) (-6) 6 'Beach_West'; Sand 7 9.5 (-6) 6 'Beach_East'   # 섬 밑으로 깔면 강·호수 칸이 모래로 막힌다

    # ---- 캠프 (원본 좌표 그대로 옮김, 캐릭터 기준 소품 크기 고정)
    PF 'Camp' 'CampTent' (CW -8) (CW 2.4) 0 1.2 'Tent'
    PF 'Camp' 'Stove' (CW -5) (CW 2.4) 0 0.7 'Campfire_Stove'
    for ($i = 0; $i -lt 8; $i++) { $a = 2*[math]::PI*$i/8; PF 'Camp' 'Rock_04' ((CW -5) + (Mtr 1.0)*[math]::Cos($a)) ((CW 2.4) + (Mtr 1.0)*[math]::Sin($a)) ($i*37) 0.4 ("Campfire_Stone_{0}" -f ($i+1)) }
    PF 'Camp' 'Crate' (CW -9.6) (CW -0.6) 15 0.8 'Crate_1'; PF 'Camp' 'Crate' (CW -9.5) (CW 0.5) (-10) 0.65 'Crate_2'
    PF 'Camp' 'StumpMoss' (CW -3.6) (CW 3.4) 0 1 'Seat_1'; PF 'Camp' 'StumpMoss' (CW -6.4) (CW 0.6) 30 1 'Seat_2'
    PF 'Camp' 'Barrel' (CW -3.4) (CW 1.4) 0 1 'Barrel'
    PF 'Camp' 'BoardNotice' (CW -10) (CW -2.8) 20 1 'Sign'
    P 'Camp' 'Rock_03' (CW -6.2) 2.8 15 1.0 'CaveRock_1'; P 'Camp' 'Rock_03' (CW -5.2) 2.75 (-20) 0.8 'CaveRock_2'; P 'Camp' 'Rock_01' (CW -7.4) 2.7 40 0.8 'CaveRock_3'

    # ---- 텃밭 (원본 흙 이랑 3 → Kawaii 밭 타일 2×3 + 작물, 돌 테두리 → 나무 울타리)
    $crops = 'Carrot_plant_03','Tomato_Plant_03','Pumpkin_plant_03','Corn_Plant_03','Radish_Plant_03','Watermelon_Plant_03'
    $ci = 0
    for ($x = 4; $x -le 5; $x++) { for ($z = -1; $z -le 1; $z++) {
        A 'Farm' 'Farmland_05' ($x + 0.5) 0.0005 ($z + 0.5) 0 1 1 1 ("Farmland_{0}_{1}" -f $x, $z)
        P 'Farm' $crops[$ci % $crops.Count] ($x + 0.5) ($z + 0.5) 0 1 ("Crop_{0}" -f ($ci + 1)); $ci++
    } }
    for ($x = 4; $x -le 5; $x++) { A 'Farm' 'WoodFence' ($x + 0.5) 0 (-0.95) 0 1 1 1 'Farm_Fence_S'; A 'Farm' 'WoodFence' ($x + 0.5) 0 1.95 0 1 1 1 'Farm_Fence_N' }
    foreach ($z in -1, 0, 1) { A 'Farm' 'WoodFence' 5.95 0 ($z + 0.5) 90 1 1 1 'Farm_Fence_E'; if ($z -ne 0) { A 'Farm' 'WoodFence' 4.05 0 ($z + 0.5) 90 1 1 1 'Farm_Fence_W' } }

    # ---- 우리 (원본 돌 테두리 + 그루터기 → 울타리 2×2칸)
    for ($x = 1; $x -le 2; $x++) { A 'Pen' 'WoodFence' ($x + 0.5) 0 (-3.95) 0 1 1 1 'Pen_Fence_S'; A 'Pen' 'WoodFence' ($x + 0.5) 0 (-2.05) 0 1 1 1 'Pen_Fence_N' }
    foreach ($z in -4, -3) { A 'Pen' 'WoodFence' 1.05 0 ($z + 0.5) 90 1 1 1 'Pen_Fence_W'; A 'Pen' 'WoodFence' 2.95 0 ($z + 0.5) 90 1 1 1 'Pen_Fence_E' }
    P 'Pen' 'TreeStump' 2.0 (-3.0) 0 1.2 'Pen_Stump'; P 'Pen' 'Bush_02' 1.5 (-3.6) 0 0.7 'Pen_Bush'; P 'Pen' 'Grass_02' 2.5 (-2.5) 0 1.2 'Pen_Grass'

    # ---- 나무·풀 (원본 Birch→Tree_01, Oak→Tree_02, Bush→Bush_01/02, Flower→Flower_*, Grass→Grass_*, Rock→Rock_*)
    $nat = @(
        @('Tree_01',-9.2,-6.8,1.0),@('Bush_01',-9.6,5.2,1),@('Tree_02',9,-7,1.2),@('Tree_01',4.4,4.6,0.9),@('Tree_01',9.2,4.8,0.95),
        @('Bush_02',-1.6,4.6,1),@('Bush_02',7.2,-7.2,0.9),@('Bush_02',-10.4,-5.4,1),@('Flower_02',-3,-7,1),@('Flower_05',4.6,-2.6,1),@('Flower_04',-5.8,-2.6,1),
        @('Grass_03',-2.2,4.4,1.2),@('Rock_01',4.8,-1.6,1.2),@('Rock_02',-2.6,3.2,0.9),@('Rock_03',-10.6,2.4,1),@('Grass_04',-1,-6.4,1.2),@('Grass_02',6.2,-7.8,1.2),@('Grass_01',-0.6,2.6,1.2),
        @('Tree_01',-0.2,6.2,0.9),@('Tree_01',4.2,6.3,0.9),@('Bush_01',8,6.2,0.9),@('Tree_02',6,8.2,1.0),@('Rock_01',8.2,8.3,0.9),@('Grass_03',8.4,8.7,1.2),
        @('Tree_01',-8,8.2,1.0),@('Tree_01',-4.2,8.3,1.0),@('Tree_02',0,8.3,1.2),@('Tree_01',4,8.2,0.85),@('Bush_01',-8.2,6.1,0.9),@('Rock_04',-4,6,0.9),@('Flower_03',-2.4,6.4,1),@('Grass_04',-2,6.2,1.2),
        @('Mushroom_01',-6.6,7.4,1.2),@('Mushroom_02',-1.0,9.4,1.2)
    )
    $ni = 0
    foreach ($n in $nat) { $ni++; P 'Nature' $n[0] (CW $n[1]) (CW $n[2]) (($ni * 47) % 360) $n[3] ("{0}_{1}" -f $n[0], $ni) }

    # ---- 해변 소품 (모래 윗면 −0.15칸)
    A 'Beach' 'FlagPole' (CW 10.5) (-0.15) (-7.5) 0 1.5 1.5 1.5 'Landmark_Flag'
    foreach ($b in @(@('Tree_02',7.8,-0.5,1.0),@('Tree_02',7.6,2.75,0.9),@('Bush_01',7.4,-2.5,0.9),@('Tree_01',2.5,-7.6,0.9),@('Tree_01',-6.6,0.75,0.9),@('Rock_01',-1.0,-7.6,1.3),@('Rock_02',1.25,-7.9,1.0),@('Rock_04',-3.75,-7.6,0.9),@('Grass_03',7.3,0.75,1.2))) {
        A 'Beach' $b[0] $b[1] (-0.15) $b[2] 0 $b[3] $b[3] $b[3] ("Beach_{0}" -f $b[0])
    }
    A 'Beach' 'Crate' (-2.5) (-0.15) (-7.7) 20 0.8 0.8 0.8 'Crate_Beach'
    A 'Beach' 'TreeStump' 4.5 (-0.15) (-7.4) 0 1.3 1.3 1.3 'Stump_Beach' $true
    A 'Beach' 'BeachClam' 6.0 (-0.15) (-8.2) 0 1.3 1.3 1.3 'Clam_1'; A 'Beach' 'BeachClam' 8.4 (-0.15) 4.2 40 1.3 1.3 1.3 'Clam_2'
}

$CampLabels = @(@(-4,-3,'입구'),@(-5,2,'캠프'),@(4,2,'텃밭'),@(1,-4,'우리'),@(-4,-4,'호수'),@(-2,1,'강'),@(2,3,'폭포'),@(3,4,'비탈'),@(-3,5,'절벽 2단'),@(4,5,'절벽 1단'),@(6,-1,'해변'))
