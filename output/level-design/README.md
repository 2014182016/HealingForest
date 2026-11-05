# 레벨 디자인 자료 정리 (2026-11-05 기준)

## 현재 쓰는 맵

| 맵 | 용도 | Scene | 생성 방법 |
|---|---|---|---|
| **KawaiiIsland_v3** | 본편 섬. CampingRestaurant 기능을 병합함(USE-048) | `Assets/Vulcanus/MyAssets/HealingForest/Scenes/KawaiiIsland_v3.unity` | `kawaii/gen_kawaii_island.ps1` (기본 배치. `CampingRestaurant.unity`를 바탕으로 쓰고 섬을 (−55, −22) m 옮김. 지형만 원하면 `-NoGameplay`) |
| **CampIsland** | 튜토리얼 맵 | `Assets/Vulcanus/MyAssets/HealingForest/Scenes/CampIsland.unity` | `kawaii/gen_kawaii_island.ps1 -Layout CampIsland` (배치는 `kawaii/layout_campisland.ps1`) |

두 맵 모두 KawaiiLand 타일 1칸 = **2 m**(`-MAPK 2`)이고 단 높이는 2 m다. 1단 윗면 0, 2단 +2, 3단 +4, 바다 수면 −0.6. 테이블·조리대·텐트 같은 캐릭터 기준 소품은 원래 크기를 쓴다.

> ⚠ 생성기를 다시 돌리면 Scene 파일 전체를 다시 쓴다. 에디터에서 직접 붙인 엔티티(게임 기능 오브젝트 등)는 사라지므로, 다시 돌리기 전에 Scene에 손으로 추가한 것이 없는지 확인한다. 재생성 후에는 에디터에서 열어 `scene_save`를 1회 한다.

## 폴더

| 폴더 | 내용 |
|---|---|
| `kawaii/` | **현행.** 생성기 `gen_kawaii_island.ps1`, CampIsland 배치 `layout_campisland.ps1`, 맵별 지도 PNG·높이맵·좌표표 CSV, v3 배치도 `kawaiiisland_v3-layout.md` |
| `design/` | 기획 문서: 카메라(11-01), 원화 브리프·동선 시뮬레이션·진행(11-02, `sim/`), 경제 초기 점검(11-03), 애셋 후보·**섬 구조도 v1**(11-04). v3 구역의 기준은 구조도 v1 |
| `archive/` | 이전 블록아웃 생성기: 재미스미스 제공 지형 블록으로 만든 CampIsland(11-04)판. 지금 맵은 Kawaii판으로 대체되었다 |

## 진행 기록

1. 11-01~11-03: 레벨·카메라 기획과 원화 브리프 v0.4, 동선 시뮬레이션. 재미스미스 제공 블록으로 격자 블록아웃(USE-043)
2. 11-03: Kenney 참고 섬 `KenneyIsland.unity`(외부 Kenney Nature Kit). 11-05에 삭제
3. 11-04: 제공 블록으로 케니 섬 구조를 다시 만든 `CampIsland.unity`(USE-044). 섬 구조도 v1과 그 3D 블록아웃 `CampIsland_v2.unity`(USE-045)
4. 11-05: KawaiiLand 쉐이더를 URP로 교체. Demo 지형에 구조도 v1 구역을 넣은 `KawaiiIsland_v3.unity`(USE-046). 캐릭터 비율에 맞춰 2배로 키움. CampIsland를 Kawaii 애셋으로 다시 만들어 튜토리얼 맵으로 지정
5. 11-05 정리: **CampIsland_v2 삭제**(Scene·생성기·좌표표). 문서를 `design/`, `archive/`, `kawaii/`로 나누고 다른 문서의 링크를 고침

## 11-05 커밋 전 정리

- 삭제: Kenney Nature Kit 원본 전체·`KenneyIsland.unity`·`kenney_nature-kit.zip`·Kenney 생성기(현재 맵은 참조 0건), 빈 `Assets/KawaiiLand` 폴더
- KawaiiLand에서 삭제: 이미 적용한 `Render pipeline` 패키지 2개, 참조 0건인 Built-in 쉐이더 4개(ToonWater는 물 머티리얼이 써서 유지), 미사용 `Cliff-v2.psd`, Readme
- 유지: KawaiiLand `Demo.unity`(v3 생성기가 지형·소품을 읽는다), `DemoNight.unity`·`AllPrefabs.unity`(사용자 요청으로 Asset Store 원본 패키지에서 같은 guid로 되살림). 세 Scene 모두 재미스미스 형식이 아니라서 열면 RenderSettingVo 오류가 난다, `Scripts/TileEdge.cs`(타일 프리팹 1개가 참조)