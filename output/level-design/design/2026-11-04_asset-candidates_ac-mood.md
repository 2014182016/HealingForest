# 레퍼런스(동물의 숲 풍) 분위기 애셋 후보 — AssetBox 조사 (2026-11-04)

**상태:** 후보 목록(assetbox-catalog-candidate). 가져오기·Palette 확인·Scene 배치는 하지 않았다. "도입됨"은 프로젝트 `Environment/`·`ImportAssets/` 폴더에 같은 이름의 prefab이 이미 있다는 뜻이며, 이번 조회로 Palette read-back을 다시 하지는 않았다.
**조사 범위:** `assetbox.search_assets`로 Prop_Nature 64 / Prop_Architecture 185 / Prop_Items 44 / Prop_Animals 24개 전체와 Ambience·Gimmick·Materials 키워드 검색(전체 카탈로그 664개 중 소품·장치만). 모두 `General/Props/ModelProps/...` 비관리(managed=false) 사본으로 가져오는 항목이다.
**레퍼런스:** 사용자가 준 사진 21장(절벽 위 상점·쌍폭포, 랜턴 길, 과일 노점, 돌·흙 타일, 통·화분·노점, 소나무 숲 상점, 줄다리, 야자수 해변, 등대 섬, 연못, 계단 폭포·그네, 텃밭, 해변 야영, 단풍, 모닥불 둘레, 캠핑장 입구, 야외 조리대). 구역 이름은 [섬 구조도 v1](2026-11-04_level-structure-v1.md)을 따른다.

## 1. 추천 후보 (구역별)

표기: ★ = 분위기 핵심(먼저 가져올 것), ○ = 보조, 도입됨 = 이미 프로젝트에 있음.

### 지형·절벽·물 (절벽 위 상점, 계단 폭포, 연못)

| 이름 | GUID | 상태 | 용도 |
|---|---|---|---|
| ★ Wall Ground Grass S / M / L | e0a43a126f7509947bf71e6b7dfe50c3 / d3c2e4164831d664eb513206efdd1e37 / 8faf9538bde8d9f418e66506661b2ac7 | 후보 | 1단·2단 절벽 면. 동물의 숲의 "풀 덮인 절벽" 단면을 블록 옆면 대신 전용 벽으로 |
| ★ Wall Ground Rock S / M / L | e4d1fee3cd5d7ba44b8fd89282b07f7b / b44a6ad35798a014fa6516fc714eda45 / 3457f70be4956924ba2bc09dae560d15 | 후보 | 쌍폭포 양옆 바위 절벽, 숲 언덕 계단 폭포 |
| ○ Wall Ground Sand S / M / L | 107f71a2b7db9b24da16a01ef2525a54 / 79ea56631b7f6d242b4597298046dd11 / fa88d2b10cdb58443aed4c3bb5b1adf0 | 후보 | 해변 쪽 0단 턱 |
| Ground Grass Rect / Slope | — | 도입됨 | 단 블록·비탈(USE-043) |
| ○ Ground Grass Cube / Cylinder | c8f2721069a207a4da32eea3679898f4 / 707d35c76a2092b409695ebe712894d1 | 후보 | 둥근 언덕 모서리·작은 섬(등대 섬·연못 가운데 섬) |
| ○ Ground Rock Rect / Slope / Cube | 58c323c9cdc868b4b81ca88288e25df4 / 48520904022a3d7468a2ad0f9c9cd00a / e1a56652ebda2a7438686b4975849f7b | 후보 | 폭포 머리 바위 단, 여울 |
| Ground Sand Rect / Cylinder | — | 도입됨 | 해변·흙바닥 |
| ○ Ground Sand Slope / Cube | f1fb20dc4bd007c4b8542f139cb01c7f / 5b370bbbda2d984449fd4603f774258a | 후보 | 해변 비탈 R2를 모래로 |
| Water Volume | — | 도입됨 | 강·연못·바다·폭포 슬랩 |
| ★ Rock Round Moss / Rock Long Moss | 0a2fe72133749524ca5a7c375fe146c7 / dc29a1e44ef961b4a9566f72eaaa9c7f | 후보 | 연못가·폭포 아래 이끼 바위(사진의 초록 바위) |
| ○ Rock Flat | b70b49bd87ed4e042ba32817dee75b77 | 후보 | 징검다리·여울 바위 |
| Rock Round / Rock Long / Rock Flat Moss | — | 도입됨 | 돌 테두리·바위 |
| ○ LeafPile L / S | 8e9684cbde987b140bcb46632f1d678d / 7a5f2999c67a07946a75a48aa1023085 | 후보 | 단풍 사진의 낙엽 더미(14일 축제 전후 연출) |

### 나무·풀·꽃 (소나무 숲, 랜턴 과일나무 길, 노란 꽃 연못)

| 이름 | GUID | 상태 | 용도 |
|---|---|---|---|
| ★ Tree Pine L | 79cf051a71ea60b4987b4e2f96ca5204 | 후보 | 입구 숲·언덕 뒷줄 큰 소나무(사진 "숲속 상점") |
| Tree Pine S | — | 도입됨(ImportAssets) | 작은 소나무 |
| ★ Tree Elm | e9b4f0a3519437444869806668c0b061 | 후보 | 둥근 수관 활엽수 = 동물의 숲 기본 나무 느낌. 캠프 둘레·산책길 |
| ○ Tree Dry | 2c0c7d0cacf89254c843498ce93081bb | 후보 | 해변·바위 턱의 마른 나무, 가을 변주 |
| Tree Oak / Tree Birch | — | 도입됨 | 랜드마크 큰 나무·숲 |
| ★ Tree Light L | 0942c947898c80946afdf8df165156df | 후보 | 전구를 두른 나무 — 랜턴 길·축제 밤 연출(Prop_Architecture) |
| ○ Tree Pine Snow L / S | da37a9789a6f5494f88c277b86bc22ae / 429a86c44701d2941a68b86545881c55 | 후보 | 겨울 시즌 교체용 |
| ★ Flower White | 3f87a952e51107740a913e7d6d778284 | 후보 | 코스모스 밭(노점 사진 배경) |
| ★ Flower Orange / Flower Tulip | 64c90703c2303e84c8527f6cacc58c13 / a9055abba38056545a283e44d495c9c5 | 후보 | 랜턴 길 주황 꽃, 텃밭 튤립 |
| ○ Flower Yellow S | 538916f7b03b8274598d4c1b9073a6e2 | 후보 | 연못가 노란 꽃 (L은 도입됨) |
| ○ Grass BroadLeaf L / SpikyLeaf L·S / Bracken | 86e03027d11cf2e4e8c231063e964654 / 20b648159a8c45440971e68c46836458 / de1eee52b3884f04fbc33703c702a2a5 / 2a7feb9bc5514304584182e54d0ede2d | 후보 | 숲 바닥·연못가 풀 변주(S는 도입됨) |
| Bush Round L / S, Mushroom Glow, Stump, Stump Moss | — | 도입됨 | |

### 길·바닥·텃밭 (돌·흙 타일, 텃밭 사진)

| 이름 | GUID | 상태 | 용도 |
|---|---|---|---|
| ★ Garden Bed Long / Square | eb7df8f82cdefb940a569e0f802aa348 / e2ffad8ed3b021143924a166c02f0a9b | 후보 | 텃밭 이랑 3개(지금은 모래 원기둥 대체). 작물 모델은 없으므로 위에 꽃·풀을 심는다 |
| ○ Floor Stone RoundPattern / Drain | 892f7b2059e34a646b9936cc51aa623d / 4b2d164adbf1d6c43909ce8e838417e0 | 후보 | 광장·집 앞 돌판 변주 (Round·Pattern은 도입됨) |
| ★ Rug DiamondPattern | 398323b69325b8148a148bf303f5810d | 후보 | 모닥불 옆 피크닉 러그, 해변 야영 매트 |
| ○ Mat Double | 9a0614ced0592184380f10c86918bf6a | 후보 | 텐트 앞 매트 |
| ○ Wall Garden Center / CenterWide / End / Slope (S·L) | 82e1c7fa687c55e4885945209c73a8e2 / b242a04d2176a34488c4c535d9e8ed14 / 87f1a5d5f87ef564ab12f2ae0f0d5742 / 4eb4ca9c74302a842b275aafcfcec769 / 0f8826ad0094e234886448bb554ba256 / 753e810d9ecd0c04ab598a2921f917f5 / e3fd59ffbcc839b44a1a12197d380864 | 후보 | 낮은 정원 담 — 텃밭·집 앞마당 경계(사진의 생울타리 역할) |

### 울타리·다리·입구 (줄다리, 캠핑장 입구)

| 이름 | GUID | 상태 | 용도 |
|---|---|---|---|
| ★ Fence Rect | f9ab6ef06c76f364fa026020fb0c86e7 | 후보 | 나무 울타리(절벽 가장자리·텃밭·우리). 지금은 그루터기 말뚝으로 대체 중 |
| ★ Fence Light | 7b51aa5c6a3cd3c46993905a50fc0854 | 후보 | 전구 달린 울타리 — 밤 영업 캠프 테두리(불빛 둘레와 결합) |
| ★ Bridge Railing Start / Center / Inside | 65bc146cb3d392a42b4f43381906d90a / cae6a5d4aa33a164daffaabf5bc78cdf / 9f8499360eb0e2d4dbdfde903a2d0e0a | 후보 | 다리 난간(Bridge Board는 도입됨). 테라스 난간으로도 |
| Fence Arch, Barrier Rope, Flag Pole | — | 도입됨 | 입구 아치·깃대 |
| ○ Pole Colorful / Red / Yellow | 4adea6fbd260019418605e129906fe9d / 8f85549c84d5bce4189e4bd123711764 / 1c5c108f477c008468ce5842c73b93ac | 후보 | 깃발줄(bunting) 기둥, 해변 깃발줄 |
| ○ Flag Wall / FlagStand | 23ed5bf47b6ce9b4c877d3a75582e9b0 / 46748e214b4028e4d970d01773e5ed63 | 후보 | 손님 집터 깃발, 축제 장식 |
| ○ Lamp Street Round | — | 도입됨(ImportAssets) | 산책길 가로등(사진의 랜턴 기둥에 가장 가까움) |
| ○ Lamp Overpass / Lamp Star | d5b03bfd64f03db4babe74bf4f63b996 / (Star 도입됨) | 후보 | 다리 위 등, 축제 별등 |

### 광장·노점·캠프 소품 (과일 노점, 통·화분, 모닥불 둘레, 야외 조리대)

| 이름 | GUID | 상태 | 용도 |
|---|---|---|---|
| ★ Stall Market | 9f148ead246e2324aa806b2c4d3e45aa | 후보 | 너구리 매입 노점(차양 노점 사진). Awning 조합 대신 완성형 |
| ○ Stall Balloon / Stall Penguin | 48e1fb097012a704dbce43753f823f27 / 3681d8f16cfcdd44682b0993e56415cf | 후보 | 축제 노점·손님 요청 게시대 |
| ○ Awning Wall | c8feefbe48de0c1498c1b282a354d537 | 후보 | 집 진열창 위 차양(절벽 위 상점의 노란 차양) |
| ★ Table Wood / Table Round / Stool Round | 8bc0d843b152e8d438fec224d67291f9 / be0bf1eb48b2a1143bd409cdfbafef29 / 2d7798725b4ea1b4c95f2b7e573126b0 | 후보 | 홀 테이블·테라스 테이블(Table Dining은 0.01 배율 모델이라 다루기 번거로움) |
| ★ Bench Arch Frame | a36b85e004bc9754fa2a3cf8eb1f3323 | 후보 | 광장·전망대 벤치, 그네 전망의 대체 (Bench Fabric은 도입됨) |
| ★ Kettle / Jar L / Jar S / Mug Navy / Dish / Tray | aad91bbfc7a101b4c92bc206bf96949d / 6bd61c5e4379e6c4ca4f9d507812f407 / 36c61ecdf7b7e2a40b4c351806534a91 / 5fb38f13ef99b6148a3b98587849ef9e / 62438fba492da4341a670c778e6a76ab / f5955ebc233894c41a6494d10d8ad3f0 | 후보 | 야외 조리대 사진의 주전자·양념 단지·머그·접시·쟁반. 찻주전자 스테이션(허브차)에 Kettle |
| ★ Sack Tied / Bucket Metal | 0b537dea4c1c12048851618b9d19a776 / 86900e1be696b164daa1420944bd121d | 후보 | 재료 자루(저장고), 물 양동이(텃밭 펌프 옆) |
| ○ FlowerPot Red / PlantPot Snowy | 3c706a1de04f91c4eaceffbcad390a50 / 464a82c5aabca03418d9dc78ba5bea8a | 후보 | 화분(Ceramic은 도입됨), 노점 옆 화분 줄 |
| ○ MailBox / ParcelBox / GiftBox 3종 | 872ec80351fa2804da0e2c897fc6e0c4 / 73d1a71d9ed296c4faa41a1b03a264ad / ed1d6aacadda51b4db69b6f459718527 외 | 후보 | 집 앞 우편함(유리병 편지 수거), 축제 선물 |
| ○ BalloonStand / BalloonStand_Heart | 54029544fe06f794d8356030c51dcb8c / 5b86654087f91044a897b78597f7d10a | 후보 | 14일 축제 장식 |
| Crate Wood, Barrel Oak, Stove, CraftingTable, Stool Wood, Chair Dining, Board Notice/Display, Lamp Star | — | 도입됨 | |

### 집·건물 (절벽 위 상점, 언덕 위 집)

| 이름 | GUID | 상태 | 용도 |
|---|---|---|---|
| Store | — | 도입됨(ImportAssets) | 상점 외관 — 언덕 위 식당 집 후보(지금은 CampTent 확대) |
| Roof Gable Plain / Dormer, Wall Brick DoorArch / WindowSquare | — | 도입됨 | 집 조립 부품 |
| ○ Roof Cone / Roof Dome / Spire Conical | d6022c3b7f1dcd04b9f66221e8b84998 / f21d2bdae4a263f46894732ec9c9a161 / 28cac4e13b429c245be8460fc613414d | 후보 | 등대 꼭대기 조립(원기둥 벽 + 원뿔 지붕), 전망대 지붕 |
| ○ Wall Brick Cylinder / Wall Brick L·S / Window Arch / Window Square / Wall Brick DoorSquare·DoorHex·WindowArch | dc06129c18405ff419fd8dd94ef778c6 / 0fb6bcaa9be8cf345ab34ea5f2330d93 / 5a052fcdf9c8ff247ad44d9955e713f4 / 43b61b2a33d1a644fbcee5fdaaa9a50b / 546ff6972a4967d4ea8f21916bcec641 / 9d6bd9b2b14581347a218068ecb164e2 / 4fb69cd82427edf4f939059152e58bf9 / 238d3fb53a58a464b83efbe1434fd24e | 후보 | 등대 몸통(Cylinder), 손님 집 외관 변주 |
| ○ Pillar Round Base / Shaft / Capital, Pillar Marble | 66345c21f09eb6741b08a3c472c8f425 / 9ff8900fe975bba4daba59ac5ff0c45c / a1683cb8745176745bb90c80db3ddfa6 / 8a036c0303268874ab4d956a4a18cac8 | 후보 | 집 현관 기둥, 전망대 |

### 해변·낚시·채집 (야자수 해변, 등대 섬, 해변 야영)

| 이름 | GUID | 상태 | 용도 |
|---|---|---|---|
| ★ Fish Carp / Whitebass / YellowJack / Clownfish / Runner / Squid / Snakeshark | eae991bb04903d346a872209d4aca859 / 2727865cd00e63d48ad738443e1107d5 / 49d07fd144f0ead4ebff3c4354e2a47c / 6ab65f8e97501fc4286cac9d92178d80 / 35095bc86274575429c2328d254ec6c4 / ef8d45570cb83bd46adcd88e72f26cda / 72e7eb9d91d1de94d8d2f0520e0c52c9 | 후보 | 연못 잉어·하구·바다 어종 변주, 물고기 그림자 크기 규칙(Mackerel은 도입됨) |
| ★ FishingRod 01~04 / Fishing Lure | 86d41061565ca62498db60b2a0ccd33b / b347f134c4f6a27499dbffe01126fd9b / 2dcae41b8ecf5444da2e5ab3bc2bd59b / 869fe54367acb9446a40098a97fc3f84 / a4c111011a1b8cc48a7e2dc8c72368f1 | 후보 | 부두 낚시 소품·장비 단계 (장치 ItemFishingRod·ItemFish는 별도 검토) |
| ★ Shovel | 1011d502cce576d4ebf0173054bdcc71 | 후보 | 아침 순회 "파낼 자리" 도구 표식 |
| ○ Coke / Fishbun / CupCake | 3c44ed6e675511149b2282a50b15a9fa / 0f8bb30fe7348f7498613397243d7b83 / e634d03b7d39e9545abba0dfc77ac980 | 후보 | 해변 야영 음료병·간식 |
| Spear Wood, Fish Mackerel | — | 도입됨 | |

### 동물 손님·NPC (사진의 동물 주민)

| 이름 | GUID | 상태 | 용도 |
|---|---|---|---|
| ★ Pet Raccoon | 096ca945cd6efba44a78ea9b3ab54bd4 | 후보 | 너구리 매입 노점 주인 |
| ★ Pet Owl | a31db227f1e3aff4580364d75803c2f2 | 후보 | 부엉이 시간대(늦은 영업 연출)의 손님 |
| ○ Pet Puppy / Duck / Chick / Chicken / Sheep / Alpaca / Meerkat | 2b5d5140e70679b4581fb2a5200a7ebb / 25ca35661957588419862027ba1046d8 / 1ae2c90013d121c4e8770797daf80e13 / b75c67772028fe245940056db17105e0 / 0f182330d0791a847bd14630385ec0b3 / 3466d821b55980949af6375974330120 / 05c2f40a5e933f24d81cf24827010ce9 | 후보 | 손님 종류 변주, 텃밭·우리 동물(오리는 연못) |
| Pet Cat | — | 도입됨 | 기본 손님 |

### 분위기 장치

| 이름 | GUID | 상태 | 용도 |
|---|---|---|---|
| ○ AreaParticleEmitter-Rain / CameraParticleEmitter-Rain | 715272f15db9a9341a176e5ce4457f8e / bbc0cf80d1393734987447141c258a7c | 후보 | 비 오는 날 변주(브리프 팔레트) |
| ○ Audio | 4ed610b28fa5ab64fb8290f07103a2e4 | 후보 | 폭포·바다 환경음 |
| ○ Materials: Gravel / Paving_Block / DesertSand | fa9b73e879f829949860b0792d4ecf95 / 7116a9d0e7f2bc440aef1f76ad1ef713 / 52809718414416b41a3714af26a557c9 | 후보 | 흙길·돌판 바닥 재질 변주 |

## 2. AssetBox에 없는 것 (레퍼런스 대비 공백)

| 레퍼런스 요소 | AssetBox | 대안 |
|---|---|---|
| 야자수 | 없음 | Kenney `tree_palm*` 6종(외부, 이미 폴더에 있음) 또는 Tree Elm으로 대체 |
| 손 랜턴·가로등 랜턴 | 없음(Lamp Street Round·Lamp Star·Fence Light·Tree Light L만) | Lamp Street Round + Fence Light 조합 |
| 모닥불·텐트·장작 | 없음 | 자체 `CampTent.obj`, Stove + Rock Round 테두리(현재), Kenney `campfire_*`·`tent_*`·`log_*` |
| 작물(호박·토마토·밀·당근) | 없음(Garden Bed만) | Kenney `crops_*`·`crop_*` 21종 |
| 폭포·흐르는 물 | Water Volume만 | 세로 슬랩(현재) — 흐름 표현은 [미확인] |
| 등대 | 없음 | Wall Brick Cylinder + Roof Cone + Spire Conical 조립, 또는 Flag Pole(현재) |
| 그네·망원경·카누·연잎 | 없음 | Bench Arch Frame(그네 대체), Kenney `canoe`·`lily_*` |
| 돌계단 | 없음(Ground Slope만) | 비탈 유지 |

## 3. 가져오기 우선순위 제안 [제안]

1. **절벽 면** Wall Ground Grass S/M/L, Wall Ground Rock S/M/L — 사진의 "풀 덮인 절벽" 인상을 결정한다.
2. **노점·조리대 소품** Stall Market, Kettle, Jar L/S, Mug, Dish, Tray, Sack Tied, Bucket Metal, Table Wood, Stool Round.
3. **텃밭·길** Garden Bed Long/Square, Fence Rect, Fence Light, Bridge Railing 3종, Rug DiamondPattern.
4. **식생** Tree Pine L, Tree Elm, Tree Light L, Flower White/Orange/Tulip, Rock Round Moss, Rock Long Moss.
5. **해변·손님** Fish 7종, FishingRod, Shovel, Pet Raccoon, Pet Owl.

가져온 뒤에는 13번 문서에 USE 기록을 추가하고, `fbxbounds_v2.ps1`로 크기를 재서 구조도 v1 좌표에 배치한다.

## 4. 외부(무료) 팩 후보 — 2026-11-04 웹 조사 (사용자 "외부도 괜찮아")

라이선스는 각 페이지에서 받기 전에 다시 확인한다. CC0는 출처 표기 의무가 없지만 13번 문서에는 외부 에셋으로 기록하고 제공 실적에 합산하지 않는다. 검색 결과만 확인했고 내려받아 파일 목록을 열어 보지는 않았다[미확인].

| 팩 | 출처·라이선스 | 메우는 공백 | 비고 |
|---|---|---|---|
| ★ Kenney Nature Kit 2.1 | kenney.nl, CC0 — **이미 폴더에 있음**(`ImportAssets/KenneyNatureKit`, FBX 329) | 야자수 6종, 작물 21종, 캠프파이어 4, 텐트 4, 장작, 카누, 연잎, 버섯, 돌·바위 60, 절벽·폭포 타일 56, 강·길 타일 28, 울타리 12, 다리 16 | 색만 있는 재질. KenneyIsland.unity에 배치 검증됨(화면은 미확인) |
| ★ Kenney Survival Kit | https://www.kenney.nl/assets/survival-kit (CC0, 80개) | 캠핑 구조물·도구·자원(모닥불·텐트·랜턴 포함 여부는 파일 목록으로 확인 필요) | Nature Kit와 같은 스타일이라 섞어 쓰기 쉬움 |
| ★ Kenney Food Kit | https://opengameart.org/content/food-kit (CC0, 200+) | 과일·채소·접시·주방 도구 — 과일 노점 바구니, 조리대 양념병·컵 | 노점 사진의 과일 바구니에 바로 대응 |
| ○ Kenney Furniture Kit | https://kenney.nl/assets/furniture-kit (CC0, 140) | 테이블·의자·침대 — 손님 집 외관 앞 소품, 테라스 가구 | |
| ○ Kenney Holiday Kit 2.0 | https://kenney.nl/assets/holiday-kit (CC0, 100) | 통나무 집(cabin) 부품·나무·장식 — 언덕 위 집, 축제 장식 | 2024-12 리메이크 |
| ○ Kenney Fantasy Town Kit | https://opengameart.org/content/fantasy-town-kit (CC0, 160~167) | 마을 건물·벽·지붕·노점·우물 — 상점 외관, 광장 | 단일 텍스처 맵 |
| ○ Kenney Pirate Kit 2.1 | https://kenney.nl/assets/pirate-kit (CC0) | 배·섬·열대(tropical 태그) — 부두·보트, 해변 | 야자수·등대·부두 포함 여부 미확인 |
| ★ KayKit Forest Nature Pack | https://kaylousberg.itch.io/kaykit-forest (CC0, 무료판 200+ 모델) | 둥근 수관 나무·덤불·바위·지형 조각 — 동물의 숲 나무 인상에 가장 가까움 | 이미 `ImportAssets/KayKit`(Restaurant Bits)와 같은 작가라 스타일이 맞음 |
| ○ KayKit Medieval Builder Pack | https://kaylousberg.itch.io/kaykit-medieval-builder-pack (무료·상업 가능) | 집·담·우물·시장 소품 — 언덕 위 집·광장 | |
| ○ KayKit Resource Bits / RPG Tools Bits | https://kaylousberg.itch.io/resource-bits , https://kaylousberg.itch.io/rpg-tools-bits | 장작·돌·재료 아이콘형 소품, 삽·도끼 — 채집 지점 표식 | 라이선스 페이지 확인 |
| ★ Quaternius LowPoly Crops Pack | https://opengameart.org/content/lowpoly-crops-pack (CC0, 100+ 모델, 성장 5단계) | 호박·상추·사과 등 작물 성장 단계 — 텃밭 이랑 위 작물(토마토·밀 포함 여부 확인) | Kenney crops보다 종류·단계가 많음 |
| ○ Quaternius Stylized Nature MegaKit | https://quaternius.itch.io/stylized-nature-megakit (CC0, 116 모델) | 나무 40·식물 35·바위 27 | 절벽·폭포 없음 |
| ○ Quaternius LowPoly Animated Animals(Farm) | https://quaternius.itch.io/lowpoly-animated-animals (CC0, 애니메이션 6종) | 소·말·라마·돼지·강아지 — 텃밭 동물, 손님 변주 | FBX 가져오기 문제 보고 1건 |
| ○ Low Poly Camping Asset (Forsunka) | https://forsunka.itch.io/low-poly-camping-asset (CC0) | 텐트 2 + 캠핑 소품 | 56 MB, 모닥불·랜턴 여부 미확인 |
| ○ Lowpoly Tent (Narrenschlag) | https://narrenschlag.itch.io/lowpoly-tent (무료, 라이선스 미표기) | 텐트 + 화덕 + 침낭 | 라이선스 확인 필요 |
| ○ Free Tropical Palm Tree Pack / Palms and Coconut Trees Stylized | https://free-game-assets.itch.io/free-tropical-palm-tree-3d-low-poly-pack , https://fabinhosc.itch.io/palms-and-coconut-trees-stylized | 야자수 변주 | 라이선스 확인 필요 |
| ○ poly.pizza (CC0 모음) | https://poly.pizza (예: Homely House Set) | 집·울타리 등 단품 검색 | 랜턴·모닥불·노점은 직접 검색 필요 |

**없거나 유료만 확인된 것:** 동물의 숲 풍 마을 완성 팩(Cozy Crossing Pack $5+, Bunny Town $19.99), 등대(유료 CGTrader·Unity Asset Store Lowpoly Beach & Palm Pack $9.99), 절벽+폭포 전용 무료 팩. 등대는 AssetBox `Wall Brick Cylinder`+`Roof Cone` 조립 또는 Kenney Pirate Kit 확인이 먼저다.

**추천 조합 [제안]:** 지형·절벽은 AssetBox Wall Ground + Ground Rect(스타일 통일), 식생은 KayKit Forest(둥근 나무) + AssetBox 꽃, 캠핑·작물·야자수는 Kenney Nature/Survival/Food Kit(이미 쓰는 스타일), 손님·동물은 AssetBox Pet. 외부 팩은 색만 있는 재질이 많아 프로젝트 셰이더(ZammySmith/SimpleLit)에서 색이 제대로 나오는지 첫 모델을 화면으로 확인한 뒤 수량을 늘린다.

## 5. 동물의 숲 풍 마을 완성 팩 — 유료 포함 (2026-11-04 웹 조사)

가격·구성은 검색 결과 시점 기준이며 구매 전 페이지에서 다시 확인한다. 유료 팩은 라이선스상 재배포 금지가 보통이므로 저장소에 원본을 넣지 말고 가져온 prefab만 쓴다[확인 필요].

| 팩 | 가격 | 구성 | 우리 게임과의 거리 |
|---|---|---|---|
| ★ Cozy Crossing Pack (Puck, itch.io) | $5+ (세일 시 $2.5~3) | 동물의 숲을 직접 참고한 팩. 파스텔 모듈 집 부품, 동물·사람 모듈 캐릭터, 나무 5종, 땅·풀·물 타일, 도구 5종, 농장 동물, 가구(1.2) | 가장 가깝고 가장 싸다. 11 MB로 작아 수량은 적음. 절벽·폭포·캠핑 소품은 없음 |
| ★ Bunny Town Asset Pack (LowPolyBoy, itch.io / Fab) | $19.99+ | 집 14, 모듈 지면 블록 8, 식생 26, 바위·돌, 소품 57(그라데이션 아틀라스 텍스처). 집은 외관만 | 아기자기한 마을 외관에 가장 가까움. 재질은 직접 세팅 필요 |
| ○ Low Poly Nature Town (Gobormu, itch.io) | $9.99+ | prefab 179, cute·low-poly 태그 | 자연 위주 |
| ○ Low Poly Village (Unco Games, itch.io / Fab) | 가격 미표시 | 건물 28, 나무 41, 바위 80, 소품 99, URP·HDRP·Built-in | 중세 쪽에 가까움 |
| ○ Cartoon village and farm pack (Unity Asset Store #26728) | $19.99 | 농가·오두막·항구·배·탈것·식생·도로·농부 소품 | 농장+항구가 한 팩, 카툰풍 |
| ○ ToonScapes: Spring Isles (SICS Games, Unity Asset Store) | 가격 미확인 | 메시 371·prefab 541: 절벽·돌·식생·물·폭포 셰이더, 건물 키트(동양풍) | 절벽·폭포까지 한 번에. 건물 스타일이 다름 |
| ○ Stylized Nature – Modular Cliffs Pack (Arkerion, Unity Asset Store) | $19.99 | URP 모듈 절벽·플랫폼 | 절벽 전용 보강 |
| ○ Stylized Fantasy: Town Pack (Diminished Studios, Unity Asset Store) | €13.80 | 집 6, 교회 1, 소품 94, 지형 10, 울타리 6, URP | 중세 판타지 |
| ○ Village Life: Market & Garden Essentials (Unity Asset Store) | 가격 미확인 | 시장·정원 소품 76개, 농사·코지 게임용 | 노점·텃밭 소품 보강 |
| ○ Cartoon Town Islands / Exteriors, Cartoon Farm Islands (Superhive·CGTrader) | 가격 미확인 | 섬 10 + 모듈 145~175 | 섬 구조 참고, Unity 패키지 여부 확인 |
| ○ Synty POLYGON Farm / Nature / Town | $34.99~49.99 (또는 구독 $30/월) | 대형 로우폴리 세트 | 스타일이 더 각지고 "동물의 숲" 느낌과는 거리. 품질·수량은 최상 |

**무료 참고:** Plumberry Plains Town Props Vol. 1(itch.io, 무료, "mini Animal Crossing-esque village" 소품), Cozy Village Asset Pack v1.0(itch.io), Stylized Village Fatpack(Fab, 한때 무료).

**판단 [제안]:** 가격 대비 분위기는 Cozy Crossing Pack($5)이 먼저, 마을 외관 볼륨은 Bunny Town($19.99)이 다음이다. 둘 다 절벽·폭포·캠핑은 없으므로 지형은 AssetBox Wall Ground + Ground Rect, 캠핑·작물은 Kenney로 유지하고 집·마을 소품만 유료 팩에서 가져오는 조합이 맞다.
