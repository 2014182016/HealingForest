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
