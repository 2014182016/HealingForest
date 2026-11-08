# 재미스미스 불편·개선 필요 항목

**Version:** 1.0 / 2026-11-06 (KST)

**목적:** 개발 중 "하려던 일을 재미스미스가 공식적으로 지원하지 않아서 돌아가야 했던 것"을 모은다. 플랫폼에 개선을 요청하거나 평가 설명에서 제약을 밝힐 때 근거로 쓴다. API 사용 규칙과 미확인 목록은 [07-LIMITATIONS.md](07-LIMITATIONS.md), 제공 기능 활용 실적은 [13-ZAMMYSMITH_RESOURCE_USAGE.md](13-ZAMMYSMITH_RESOURCE_USAGE.md)가 원본이다.

## 기록 규칙

- 항목마다 **하려던 일, 확인 근거, 영향, 우회 방법, 날짜**를 적는다. 같은 문제가 다시 나오면 새 항목을 만들지 않고 기존 항목에 날짜와 사례를 덧붙인다.
- 근거 표기를 구분한다. "지원하지 않는다"고 단정할 수 있는 것은 공식 문서가 그렇게 적은 경우뿐이다.
  - **[문서 명시]** 공식 문서가 없다고 적었다.
  - **[문서에서 못 찾음]** 공식 문서 검색에서 찾지 못했다. 기능이 있는데 못 찾았을 수 있다. 검색어를 함께 적는다.
  - **[실행 관측]** Play에서 직접 본 동작이다.
  - **[에디터 관측]** Editor MCP 응답이나 도구 목록에서 본 것이다.
  - **[원인 미확인]** 현상은 봤지만 원인을 가리지 못했다.
- 해결되면 지우지 않고 **해결됨**과 날짜, 확인한 버전·문서를 적는다.

## A. Lua API

| ID | 하려던 일 | 확인 근거 | 영향 | 우회 방법 | 날짜 |
|---|---|---|---|---|---|
| A-01 | **Lua에서 다른 Scene(Game)으로 이동.** 메인 메뉴의 튜토리얼은 `CampIsland`, 싱글·협동은 `KawaiiIsland_v3`를 열고 싶었다 | [문서에서 못 찾음] Scene·Game 전환, Room API, Zone 이동으로 3회 검색. `Room`의 메서드는 `Exit`뿐이다. 빌드는 "첫 Room의 첫 Game에 연결된 Scene" 하나를 실행한다(빌드 안내 문서). 프로젝트 정의의 Room에는 `_games` 목록 구조가 있지만 실행 중 전환 API는 문서에 없다 | 맵을 Scene 단위로 나눌 수 없다. 시작 화면도 별도 Scene이 아니라 본편 Scene 위의 오버레이다(`CRMainMenu.lua`) | 한 Scene에 섬을 여러 개 두고 서버 `Character:Teleport`로 옮기는 안(미구현, 사용자 결정 대기) | 2026-11-06 |
| A-02 | **고정 구도 카메라의 렌즈·위치를 Lua에서 설정.** 테이블 배치 탑뷰를 홀 크기에 맞춰 실행 중에 계산하고 싶었다 | [문서 명시] `FreeCameraController`는 "이 타입이 직접 추가하는 Lua 속성이 없다". 쓸 수 있는 것은 상속받은 `priority`·`IsLive`다. FOV·직교 size는 Inspector 값(`_fov`·`_size`·`_orthographic`)뿐이다 | 구도 값이 Scene에 고정된다. 홀 범위가 바뀌면 카메라도 따로 맞춰야 한다 | 생성기가 홀 범위에서 위치와 직교 size를 계산해 Scene에 써 넣는다(13번 USE-055) | 2026-11-06 |
| A-03 | **UI `Image` 컴포넌트를 Lua에서 찾아 색을 바꾸기.** 기존 버튼형 UI(Image + Button)를 칸 타일로 재사용하려 했다 | [문서에서 못 찾음] 색 속성 검색에서 `RawImage.color`만 나왔다. `GetComponentByType(typeof(sg.UI.Image))` 근거는 찾지 못했다. Inspector 노출 변수 `component.image()`로 받은 참조의 `color`는 기존 코드에서 쓰고 있다 | 이름으로 찾은 UI의 Image는 색을 바꿀 근거가 없다 | 타일 원본을 `Raw Image`로 새로 만들었다(13번 USE-053) | 2026-11-05 |
| A-04 | **UI를 원하는 부모 아래에 바로 복제.** | [문서 명시] `UIService:Instantiate(source)`는 인자가 원본 하나뿐이고 Main Canvas 아래에 만든다 | 복제 뒤 `SetParent`를 한 번 더 호출해야 한다. 그 사이 한 프레임 동안 다른 캔버스에 보일 수 있다(실행 미확인) | `Instantiate` 직후 `SetParent(원본의 parent, 0,0,0)` | 2026-11-05, 11-06(재료 상자 아이콘 배지 3개도 같은 방식) |
| A-05 | **이동을 막은 채로 이동 키(WASD) 값을 읽기.** 배치 편집 화면에서 캐릭터는 세워 두고 WASD로 커서를 옮기고 싶었다 | [문서 명시] `InputService:GetActionVector2`는 해당 Action이 차단되면 0 벡터를 반환한다. 패널이 열리면 `D-padMove`를 차단해 캐릭터를 세운다 | 같은 키를 "캐릭터 이동"과 "UI 커서 이동"에 번갈아 쓸 수 없다 | 방향키를 별도 Button Action에 묶어 `OnButtonAction`으로 받는다(13번 USE-058). WASD는 편집 중 쓰지 않는다 | 2026-11-06 |

## B. 런타임 동작

| ID | 현상 | 확인 근거 | 영향 | 우회 방법 | 날짜 |
|---|---|---|---|---|---|
| B-01 | **VObject가 없는 외부 프리팹의 Collider와 캐릭터가 닿으면 오류가 반복해서 찍힌다.** `Collider lookup GameObject '…' has no VObject`와 `ClientPhysicsEventRequestHandler.TrySend`의 NullReferenceException | [실행 관측] KawaiiLand 지형 타일 위를 걸을 때 Console에 계속 쌓인다. 구조 변경 전후 비교는 하지 않았다 | 실제 Lua 오류가 Console에서 묻힌다. 프레임마다 예외가 나는 비용도 있다 | 없음. 로그 필터로 CR Lua 로그만 따로 본다 | 2026-11-05 |

## B2. 제공 리소스

| ID | 하려던 일 | 확인 근거 | 영향 | 우회 방법 | 날짜 |
|---|---|---|---|---|---|
| R-01 | **조개(바지락) 3D 모델로 손에 든 조개 재료를 보여 주기** | [에디터 관측] AssetBox에서 clam·shell·sea 검색 결과 없음, Prop_Animals·Prop_Items 전체 목록에도 조개류 없음. 프로젝트 Palette·외부 에셋에도 없음 | 생선·허브는 제공 모델로 들지만 조개는 비슷한 외부 모델로 대신한다 | 외부 에셋 `Cooking Kitchen Restaurant`의 `Egg_Half_A`(반쪽 껍데기)를 `CR_HeldClam`으로 사용. 제공 실적으로 기록하지 않는다(13번 USE-064) | 2026-11-08 |

## C. Editor MCP·도구

| ID | 하려던 일 | 확인 근거 | 영향 | 우회 방법 | 날짜 |
|---|---|---|---|---|---|
| C-01 | **Scene을 새로 만들거나 여는 것** | [에디터 관측] MCP 도구 목록에 없다. `editor_execute_menu_item`은 정해진 목록만 받는다 | 에이전트가 다른 Scene에서 작업하려면 사용자가 에디터에서 직접 열어야 한다 | 공식 템플릿 Scene에서 파일을 생성하고 사용자가 연다 | 2026-11-03, 11-05 |
| C-02 | **밖에서 다시 쓴 Scene 파일을 에디터가 다시 불러오게 하기** | [에디터 관측] 생성기로 Scene 파일을 다시 쓴 뒤에도 에디터는 이전 Scene을 메모리에 들고 있었다(같은 instanceId). 다시 불러오는 도구가 없다 | 그 상태에서 누가 `scene.save`를 하면 새 파일을 이전 내용으로 덮어쓴다 | 사용자가 Reload 하거나 Scene을 다시 연다. 그 전에는 저장하지 않는다 | 2026-11-05, 11-06(지형 구멍 수정으로 `KawaiiIsland_v3`를 다시 생성. 도구로 Scene 편집·저장을 먼저 끝낸 뒤 생성기를 돌리는 순서로 피했다. 그래도 에디터 화면에는 새 지형이 보이지 않아, 결국 같은 타일 114장을 도구로 에디터 Scene에 직접 넣고 저장했다: 13번 USE-058·059 수정) |
| C-03 | **실행 Scene(Game에 연결된 Scene)을 읽거나 바꾸기** | [에디터 관측] 도구가 없다. 에디터에서 `CampIsland`를 연 뒤 `GameDefinition`·`GF_User_Scene`의 Scene이 `CampIsland`로 바뀌어 있었다 [원인 미확인: 여는 것만으로 바뀌는지, Build 탭 선택 때문인지] | 의도하지 않게 시작 Scene이 바뀐 채 실행·빌드될 수 있다 | 실행 전에 프로젝트 정의 파일의 `_sceneName`을 확인한다 | 2026-11-06 |
| C-04 | **Entity 이름 바꾸기** | [에디터 관측] 이름 변경 도구가 없다. `duplicate_entity`는 `…(Clone)` 이름으로 만든다 | 이름으로 찾는 Lua(`World:Find`·`UIService:Find`)에 복제본을 쓸 수 없다 | 새 Entity를 원하는 이름으로 만들고 설정을 다시 넣는다(13번 USE-039·041) | 2026-11-02, 11-03, 11-05, 11-06(편집 버튼은 기존 파스텔 버튼을 복제하지 못해 기본 `UI/Button`으로 새로 만들었다. 재료 상자는 이름 있는 빈 묶음을 만들고 그 안에 복제 상자를 넣었다), 11-08(새 아이콘 아틀라스용 RawImage를 `create_ui_control`로 만들 수 없어 `CR_OrderBadge1`을 복제했고 이름이 `CR_OrderBadge1(Clone)`으로 남아, Lua는 이름 대신 Expose `IconAtlas`로 받는다 — 13번 USE-068) |
| C-05 | **빈 UI Entity 만들기** | [에디터 관측] `create_entity`를 `kind: ui`로 호출하면 `There is no 'RectTransform' attached` 오류를 반환하는데, RectTransform이 없는 UIObject는 생성된 채 남는다 | 실패 응답인데 부분 생성물이 남아 상태를 다시 확인해야 한다 | 남은 Entity에 `UI/Raw Image`나 `UI/Image`를 추가하면 RectTransform이 함께 붙는다 | 2026-11-05, 11-06(시작 화면 Entity 8개 모두 같은 오류) |
| C-06 | **Material 값 편집** | [에디터 관측] 전용 도구가 없다 | 재질 색을 에이전트가 맞출 수 없다 | Palette에서 자산을 고른 뒤 Inspector에서 직접 수정(13번 재질 조정 기록, 18번 13.6) | 2026-11-02 외 |
| C-07 | **프리팹 저장, 시작 캐릭터 지정, AnimatorOverrideController 편집** | [에디터 관측] 전용 도구가 없다 | 캐릭터 교체와 애니메이션 목록 수정 일부를 에디터 UI나 YAML 직접 수정으로 했다 | 13번 USE-033·047. 2026-11-06: 시작 화면을 `CampIsland`로 옮길 때 UI 묶음을 프리팹으로 저장하거나 Scene 사이에 복사할 수 없어, Entity 9개와 연결을 도구로 다시 만들었다(13번 USE-056) | 2026-11-01, 11-04, 11-06 |
| C-08 | **큰 Lua 파일의 일부만 읽기** | [에디터 관측] `gameframework.read_lua_script`에 범위 인자가 없다. `CRGameplayClient.lua`(약 150 KB)는 매번 전체가 온다 | 작은 수정에도 전체 원문을 받아야 하고, 응답이 도구 출력 한도를 넘는다 | 저장된 응답에서 필요한 줄만 뽑아 본다 | 2026-11-05 |
| C-09 | **`lua.check_syntax`로 실제 문제만 보기** | [에디터 관측] 진단이 100개에서 잘리는 것으로 보인다(큰 파일 두 개가 정확히 100개와 `truncated: true`를 반환). 공식 선언 방식(`this.X = __EX_VARIABLE__…`, `__SERVER_CALL__`)이 `inject-field`·`undefined-global` 경고로 잡혀 목록을 채운다. main chunk 지역 변수 200개 한도 초과는 잡지 못한다 | 잘린 뒤쪽에 오류가 있어도 보이지 않는다 | `luac -p`로 전체 파싱과 지역 변수 한도를 따로 검사한다 | 2026-11-03, 11-05 |
| C-10 | **계층을 가볍게 훑어보기** | [에디터 관측] `get_entity_tree`가 Entity마다 scenePath·systemType 등을 반복하고 필드 선택이 없다. 자식 130개에 수만 자가 온다 | 구조만 알고 싶을 때도 응답이 지나치게 크다 | 이름으로 `find_entity`를 따로 호출한다 | 2026-11-05 |
| C-11 | **Play 중 Scene Entity 찾기** | [에디터 관측] Play 중 `find_entity`가 Scene에 있는 `CR_TableHall`·`Arch_Camp`를 찾지 못했다. 같은 때 `CR_Camp`·`CR_Layout`은 찾았다 [원인 미확인] | Play 중 상태 확인을 로그에 의존해야 한다 | 서버 Lua 로그로 확인한다 | 2026-11-05 |
| C-12 | **지형 높낮이 편집** | [에디터 관측] 전용 지형 도구가 없다 | 단차·절벽을 블록과 타일 배치로 만들어야 한다 | 제공 Ground 블록 배율, KawaiiLand 타일 생성기(13번 USE-043·050·054) | 2026-11-03~05 |
| C-13 | **Input Setting에 Action이나 Binding을 새로 추가하기.** 배치 편집용 방향키·Q·B 입력이 필요했다 | [에디터 관측] `gameframework.set_input_binding`은 이미 있는 Binding의 키만 바꾼다. Action·Binding 추가 도구가 없다 | 새 입력을 쓰려면 사용자가 VEditor → Input Setting에서 직접 만들어야 한다 | 쓰지 않던 Additional Action `StarExchange1~5·7`의 키를 방향키·Q·B로 바꿔 재사용했다. 액션 이름이 용도와 맞지 않는다(13번 USE-058) | 2026-11-06 |
| C-16 | **Lua에 Expose 변수를 추가한 뒤 Inspector 값을 바로 설정하기.** 손님 대기 시간을 Inspector에서 조절하도록 서버 스크립트에 `__EX_VARIABLE__.float(120)` 선언을 추가했다 | [에디터 관측] `patch_lua_script`로 선언을 넣고 몇 분 뒤 `get_exposed_variables`를 4회 읽어도 새 키가 목록에 없었다(기존 키는 그대로). 동기화를 일으키는 도구가 없다. 에디터에서 그 객체를 선택하거나 다시 불러오면 나타나는지는 [원인 미확인] | 에이전트가 새 Expose 값을 설정·검증할 수 없다. 값이 Inspector에 없을 때 실행 중 무엇이 들어오는지도 확인하지 못했다 | 코드에서 값이 숫자가 아니면 Lua 기본값을 쓰게 했다. 사용자가 에디터에서 Inspector에 항목이 보이는지 확인한다(13번 USE-062) | 2026-11-06, 11-08(클라이언트에 `IconAtlas` 선언 추가 뒤 `set_exposed_variable`이 두 번 "not found". `editor.play`로 Play에 들어갔다 나온 뒤에는 키가 나타나 설정에 성공했다 — Play 진입 시 Scene·스크립트를 다시 불러오며 동기화되는 것으로 보인다 [원인 미확인]. 이때 Scene Entity instanceId가 모두 바뀌었다) |
| C-15 | **변경된 Scene으로 Play 시작하기.** 임시 Entity를 넣어 Scene이 변경 상태(dirty)일 때 `editor.play`를 불렀다 | [에디터 관측] 에디터가 "씬이 수정됨 — 저장 / 저장 안 함 / 취소" 대화상자를 띄우고 멈춘다. `editor.play`는 응답 없이 30분 뒤 시간 초과됐고, 그동안 에디터 로그도 멈춰 있었다. 대화상자에 답하는 도구가 없다 | 에이전트가 원인을 알 수 없는 채로 오래 멈춘다. 다른 MCP 호출도 함께 막힌다 | Play 전에 `scene.get_dirty_state`로 확인하고 `scene.save`를 먼저 한다. 이번에는 OS 창 목록에서 대화상자를 찾아 "저장"을 눌러 풀었다 | 2026-11-06 |
| C-17 | **Scene Entity를 비활성(activeSelf=false)으로 바꾸기.** 재료 상자를 보관함 하나로 합치면서 쓰지 않게 된 `CR_Box1~3`를 숨기려 했다 | [에디터 관측] `create_entity`·`move_entity`·`set_local_transform`·`delete_entity`는 있지만 활성 상태를 바꾸는 도구가 없다. `set_component_properties`는 Component 속성만 쓴다 | 지우지 않고 숨겨 두는 정리를 에이전트가 할 수 없다 | 서버가 상자를 더 이상 읽지 않게 하고, 사용자 결정으로 `delete_entity`로 삭제했다(숨겨 두는 선택지는 없었다) | 2026-11-08 |
| C-14 | **여러 Entity를 한 번에 다른 부모로 옮기기, 실행 화면을 보고 확인하기** | [에디터 관측] `move_entity`는 하나씩이다(소품 36개를 묶음 9개로 옮기는 데 36회 호출). Game 화면을 캡처해 주는 도구가 없어 배치 결과를 눈으로 확인하지 못한다(프로젝트의 `GameViewCapture.cs`는 Play 중에만 저장) | Scene 정리 작업이 길어지고, 겹침·높이 같은 시각 문제를 에이전트가 검증하지 못한다 | 좌표 read-back으로만 확인하고 화면 확인은 사용자에게 넘긴다 | 2026-11-06 |
| C-18 | **Image 컴포넌트에 Sprite 연결하기.** 편집 버튼(`CR_Edit`, Image)에 새 Cozy 버튼 그림을 넣으려 했다 | [에디터 관측] `set_component_asset_reference`가 경로의 주 에셋(Texture2D)만 찾아 `m_Sprite`에 "expects Sprite but resolved Texture2D"로 거절한다. Sprite 하위 에셋을 고르는 인자가 없다 | Image(9-slice 가능)를 에이전트가 쓸 수 없어 RawImage + 크기별 복사본 텍스처로 우회해야 한다 | Image를 지우고 RawImage를 붙여 텍스처를 넣고 Button Target Graphic을 다시 연결했다(13번 USE-069) | 2026-11-08 |
