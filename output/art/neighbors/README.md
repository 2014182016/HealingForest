# 이웃 캐릭터 모델

외부 도구(Tripo)로 만든 것이며 재미스미스 제공 리소스가 아니다.

| 파일 | 내용 |
|---|---|
| concept_otter_AB.png | 수달 그림 A·B (Tripo 그림 생성, Nano Banana, 2장 20 크레딧) — A를 3D로 만듦 |
| otter_3d_preview.png, otter_fbx/ | 수달 A 3D (H3.1, 30) + 자동 리깅 (20), Mixamo 형식 FBX 내보내기 |
| concept_rabbit_AB.png | 토끼 그림 A·B — B를 3D로 만듦 |
| rabbit_3d_preview.png | 토끼 B 3D (Tripo H3.1, 30 크레딧), 면 약 2만·점 약 1.2만 |
| rabbit_rig.glb | 토끼 자동 리깅 (Tripo Humanoid, Mixamo 뼈대 65개, 스킨 있음, 동작 없음, 20 크레딧) |
| rabbit_rig_wave.png, rabbit_rig_dig_side.png | 브라우저 리깅 시험 화면 (`output/prototype/rig_test.html`) |

## 리깅 시험 (2026-12-07)

- `output/prototype/rig_test.html`(포트 8769 `camp3d-bot` 서버, `rig/rabbit_rig.glb` 복사본)에서 three.js로 뼈를 코드로 돌려 봄: 서 있기·인사·캐기·물 주기·따서 담기·걷기·작살 찌르기.
- 팔·머리·허리 변형은 깨짐 없이 따라옴. 팔이 짧아 인사할 때 손이 머리 위로 올라가지 않음. 다리가 짧아 쪼그려 앉기는 거의 티가 나지 않음.
- 미확인: Unity에서 Humanoid로 설정되는지, Pspsps 동작 리타깃 결과(머리 크기 차이), 손 소품 붙이기.

## 재미스미스(Unity) 동작 확인 (2026-12-07)

- FBX: Tripo에서 Mixamo 형식 FBX로 다시 내보냄(크레딧 없음) → `Assets/Vulcanus/MyAssets/HealingForest/Models/Characters/Neighbors/rabbit/HF3D_nb_rabbit.fbx`. `.meta`는 직접 씀: Humanoid(`animationType: 3`), 아바타는 이 모델에서 만들기, 뼈 연결은 자동(`autoGenerateAvatarMappingIfUnspecified`). 가져오면 아바타 `HF3D_nb_rabbitAvatar`가 생김.
- 프리팹 `HF3D_nb_rabbit.prefab`: FBX를 바탕으로 한 변형 프리팹이고, 뿌리에 WorldObject를 붙임. Scene `HF3D_World/HF3D_Sources/HF3D_nb_rabbit`에 놓고, Editor MCP로 Animator의 Controller를 `HF3D_Cat.controller`(Pspsps 동작)로 연결하고 Apply Root Motion을 끔. 이 두 값은 Scene 인스턴스에만 있고 프리팹에는 없음.
- 시험 표시 `FM_Demo_nb`(CR_Client 아래): 캐릭터 화면 고양이 옆에 토끼(`nb_rabbit`, 크기 3.4)를 세우고 3초마다 IdleA → DigA → MakeA → Hi → Walk → DigB → Shoot → Victory → Sit → Swiming 순서로 `Animator:Play`를 부름(`FMClient.lua`).
- 결과(`editor.play_test`, `hf3d_look.ps1 -Marker FM_Demo_nb`): 오류 0. 로그에 상태 10개가 차례로 찍히고, 캡처에서 머리 기울기·몸 숙이기·팔 위치가 상태마다 바뀜(`rabbit_zammy_anim_strip.png`). 고양이 동작이 토끼 뼈대에 옮겨져 재생됨.
- 털 얼룩(고침): 노멀 맵 그림이 일반 그림(textureType 0)으로 들어와 명암이 깨졌던 것. 색 그림만 쓰는 무광 재질 `HF3D_nb_rabbit.mat`(캠프 모델 재질 HF3D_table을 복사해 그림만 바꿈, Smoothness 0, 반사·하이라이트 끔)을 만들고 FBX .meta의 externalObjects로 FBX 재질 `tripo_mat_361ed774`를 이 재질로 바꿔 끼움. 고친 뒤 캡처 `rabbit_zammy_anim_strip_fixed.png`.
- 남은 문제: 머리가 커서 팔 동작이 머리에 가려 잘 안 보임. 소품을 손에 붙이지 않음. 이웃 시스템에는 아직 연결하지 않음.

## 수달 (2026-12-07)

- 그림 A → 3D(H3.1, 30 크레딧) → 자동 리깅(20 크레딧) → Mixamo 형식 FBX. 남은 크레딧 110.
- `output/tools/models/make_neighbor_model.sh otter <풀어 둔 폴더>`로 `Neighbors/otter/`에 FBX·색 그림·무광 재질·프리팹을 만듦. Scene `HF3D_Sources/HF3D_nb_otter`에 놓고 Controller `HF3D_Cat`, Root Motion 끔(Scene 인스턴스에만).
- 걸린 점: 색 그림 .meta를 guid만 적어 두었더니 정사각형 그림이 Cube 텍스처로 들어와 수달이 하얗게 보임 → 토끼 색 그림의 2D .meta 전체를 복사하도록 스크립트를 고침. 재질의 `_MainTex`도 같은 그림으로 맞춤.
- `FM_Demo_nb`에서 고양이 왼쪽에 수달(`nb_otter`, x .42, y .52, 크기 2.6)을 함께 세움. 결과: 오류 0, 상태 10개 순환, 캡처에서 자세가 바뀜(`otter_zammy_anim_strip.png`).

## 남은 이웃 6명 원화 — Meshy (2026-12-10)

- 외부 도구(Meshy)로 만든 것이며 재미스미스 제공 리소스가 아니다. 파일: `meshy/concept_<id>_1.png`·`_2.png`(A·B, 896×1200 원본), 한눈에 보기 `meshy/concept_sheet.jpg`.
- Meshy 작업 공간 → 이미지, Nano Banana Pro, 1:1, 이미지 2장, 포즈 A-포즈, 그림 1장 9 크레딧(6명 × 2장 = 108 크레딧, 남은 1,167).
- 화풍 기준으로 수달 A·토끼 B 원화를 이미지 참조로 올림. 프롬프트 공통부: "Cute chibi <동물> character in exactly the same 3D style, proportions, soft fuzzy matte fur and lighting as the reference otter and rabbit … Standing straight, front view, arms slightly away from the body, feet apart, whole body in frame. Plain flat light grey background, soft studio shadow. One character only, nothing in the hands, no text." 손에 소품을 들리지 않음(리깅·동작 재사용을 위해).
- 직업 표시 옷: 곰(대장장이) 가죽 앞치마, 너구리(상인) 겨자색 조끼·가방, 부엉이(등대지기) 남색 스웨터·선원 모자, 고양이(요리사) 회색 줄무늬·요리사 모자·흰 앞치마·빨간 스카프(플레이어 고양이와 구분), 여우(악사) 초록 베레모·빨간 나비넥타이, 다람쥐(안내원) 카키 조끼·빨간 반다나.
- 원본 받기: 목록 그림의 주소에서 `q`·`f` 값을 빼고 받으면 원본 PNG(약 1.3 MB). 그대로 받으면 썸네일 webp(약 25 KB).

## 남은 이웃 6명 3D·리깅 — Meshy (2026-12-10)

- 고른 원화: 곰 A, 너구리 B, 부엉이 B, 고양이 A, 여우 B, 다람쥐 A.
- 여러 각도 그림: 이미지 도구에서 고른 원화를 참조로 넣고 "멀티 뷰"를 켜서 옆·앞·뒤 그림을 따로 받음(1명 9 크레딧, 54 크레딧). 파일 `meshy/views/mv_<id>_{sheet,front,side,back}.png`, 한눈에 보기 `views/views_sheet.jpg`. 고양이는 앞 그림 대신 `concept_cat_1.png`를 씀.
- 3D: 모델 → 이미지→3D, 높은 디테일(Meshy 7.5), 여러 장 넣기(앞·뒤·오른쪽 칸), 울트라 2K, 텍스처 켬, A-포즈, 비공개 라이선스. 1명 35 크레딧(210 크레딧, 약 2분). 남은 크레딧 953.
- 리메시(무료, 약 1분): 삼각형 10K. 리깅(무료): 애니메이트 → 리깅 → 이족 동물.
- 받기: 다운로드 설정에서 형식 fbx, 스켈레톤 템플릿 Mixamo, "조작된 캐릭터" 켬(동작 없는 리깅 모델), 애니메이션 끔. 텍스처가 FBX 안에 들어 있음(각 10~12 MB). 파일 `meshy/fbx/<id>_rig.fbx`. 목록에서 여러 개를 골라 받으면 zip(동작 포함 FBX + 그림 4장)으로 받아짐.
- 뼈(모두 `mixamorig:` 이름, Hips·다리·팔·손·Neck·Head 있음):
  - 너구리·다람쥐·부엉이: Spine~Spine2, 발가락까지 갖춤. 다람쥐는 손가락 다섯 개, 부엉이는 손가락 없음.
  - 고양이: Spine·Spine2, 발가락 없음. 여우: Spine~Spine2, 발가락 없음. 발가락은 Unity Humanoid에서 선택 항목.
  - 곰: 척추(Spine) 뼈가 없음(Hips 바로 위가 Neck). 키를 1 m로 바꿔 다시 리깅해도 같음. Meshy 미리 보기 걷기 동작도 곰("body-forward direction")·여우("toe.l") 둘만 실패함.
- 미확인: Unity 가져오기. 곰은 Humanoid 필수 뼈인 Spine이 없어 자동 연결이 실패할 수 있음 → 아바타에서 Spine 칸에 `mixamorig:Neck`을 넣는 방법을 시도할 것. 기존 `output/tools/models/make_neighbor_model.sh`는 Tripo 압축 폴더(FBX + 색 그림)를 받으므로, Meshy FBX(그림 내장)에 맞게 색 그림을 꺼내거나 스크립트를 고쳐야 함.

## 재미스미스(Unity)로 가져오기 (2026-12-11)

- `bash output/tools/models/make_neighbor_model.sh <id> output/art/neighbors/meshy/fbx/<id>_rig.fbx` — Meshy FBX를 넘기면 FBX 안의 첫 그림(색)을 `fbx_embedded_png.ps1`로 꺼내 `HF3D_nb_<id>_base.png`로 두고, FBX 재질(`Material_0`, 너구리는 `BakedMaterial`)을 무광 재질로 바꿔 끼움. 결과 `Assets/.../Models/Characters/Neighbors/<id>/`.
- Scene `HF3D_Sources/HF3D_nb_<id>` 6개, Controller `HF3D_Cat`, Root Motion 끔(Scene 인스턴스에만). Humanoid 아바타는 자동 연결로 6개 모두 생김(곰도).
- `FM_Demo_nb`에서 토끼·수달 앞에 여섯 명을 한 줄로(`FMClient.lua` `A.NB_MESHY`, 배율 `A.NB_S`: 곰 1.1 — 1 m로 리깅했기 때문, 나머지 .6). 캡처 `output/screens/nb6_final_*.png`.
- 결과: 곰·너구리·고양이·여우·다람쥐는 색이 입혀진 채 동작이 바뀜. 부엉이는 쉬는 자세는 정상인데 동작이 재생되면 머리가 가는 기둥처럼 찌그러짐. 해 본 것(효과 없음): 뼈 연결을 .meta에 직접 적기, 머리 끝 뼈 이름 바꾸기, Meshy에서 1 m로 다시 리깅(뼈대 같음). 뼈 배율은 모두 1. 원인 미확인.
- 부엉이 고침(2026-12-11): Tripo에서 원화 B(`meshy/concept_owl_2.png`)로 다시 만듦 — 3D H3.1 30, 면이 51만 개라 자동 리깅 한도를 넘어 리토폴로지(삼각형 1만, 35), 자동 리깅 Humanoid·Mixamo 20 크레딧, FBX(Mixamo) 내보내기. 남은 Tripo 크레딧 25. 내보낸 파일 `tripo_owl/`. `make_neighbor_model.sh owl output/art/neighbors/tripo_owl`로 같은 GUID 그대로 바꿔 끼움, 배율 `A.NB_S.owl = 1.3`. 결과(`output/screens/nbowl3_row*.png`): 머리가 멀쩡하고 동작이 바뀜. Meshy 부엉이가 깨진 원인은 여전히 모름(Meshy FBX는 `meshy/fbx/owl_rig.fbx`에 남겨 둠).
- 게임 연결(2026-12-11): 구역마다 이웃 동물을 정함(`FMRules` nb: 너구리·다람쥐·곰·수달·부엉이·토끼·여우, `nbm`). 정착한 구역의 집 앞에 모델이 서서 `IdleA` 재생. 테스트 표식 `FM_Demo_nbhome`.
