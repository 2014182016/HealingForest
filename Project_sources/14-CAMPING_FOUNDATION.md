# 캠핑식당 Scene과 프레임워크 기반

**Version:** 1.4 / 2026-10-27 (KST)
**상태:** 1~7절은 최초 기반 이력이며, 이후 본인 식당 생성·복원은 [15번 저장 연결 기록](15-OWN_RESTAURANT_PERSISTENCE.md), 새 캠핑장·해변과 1인 파밍·조리·서빙 프로토타입은 아래 8절을 따른다. 온라인 방문·모바일 2대 검증은 사용자 요청으로 건너뛰었다. 실제 조리·파밍 전체 조작의 완료 검증과 경제 데이터 영속 저장은 아직 남아 있다.

**현재 수치 기준:** 이 문서의 파밍·조리 수치(수확량·가방·팁·가격 등)는 작성 당시 값이다. 현재 기준과 구현 반영 상태는 [16번 0.4·0.4.1](16-HEALING_FOREST_GDD_V4.md)을 따른다.

## 1. 이번 작업 범위

최초 기반 작업에서는 사용자의 최종 지시에 따라 GitHub 커밋은 되돌리지 않고 **로컬 미커밋 암살 기능만** 되돌렸다. 당시 HEAD는 `5e8d886`이었다. 이후 별도 pull 요청에 따라 로컬 작업을 백업·보존하고 `7b65f26`으로 fast-forward 통합했다. commit·push는 수행하지 않았다. [pull 전 백업](../output/pull-integration/20261026-before-pull/local-changes.zip)을 보관한다.

- 로컬 변경 45개 파일을 먼저 [복구 ZIP](../output/camping-foundation-backup/20261026-before-local-rollback/working-changes.zip)과 [SHA-256 목록](../output/camping-foundation-backup/20261026-before-local-rollback/manifest.json)에 보관했다. 사용자가 언급한 화면의 46개와 달리 백업 시 Git이 열거한 수정·미추적 파일은 45개였다.
- 아래 10개 기존 Lua와 `Assets/Vulcanus/MyAssets/Scenes/Base.unity`를 로컬 HEAD로 복원했다. Base의 미커밋 암살 HUD·바인딩을 제거했고, 커밋된 기존 맵·공통 요리는 유지했다.
- 미추적 `Stage01FoodMission.lua`와 meta를 Editor MCP로 삭제하고 남은 패키징 등록도 복원했다.
- 새 기획·규칙·이전 검증 기록·외부 에셋·사용자의 폰트 변경은 보존했다.
- 커밋에 이미 존재하는 이전 Stage_01 프레임워크는 이 로컬 복원 범위에 포함하지 않았다. 새 Scene에는 이전 임무·독·공연 ScriptObject를 연결하지 않았다.

복원한 Lua 경로는 `Assets/Vulcanus/MyAssets/Script/` 아래의 `AI/CustomerBehavior.lua`, `Core/ResultEvaluator.lua`, `Evidence/CleanupService.lua`, `LevelTest/KitchenRuntimeServer.lua`, `Mission/MissionDirector.lua`, `Player/ActionPolicy.lua`, `Presentation/KitchenPresentation.lua`, `Presentation/KitchenRuntimeClient.lua`, `Presentation/PresentationDirector.lua`, `Tests/KitchenRuntimeTests.lua`다.

## 2. 새 Scene

[CampingRestaurant.unity](../Assets/Vulcanus/MyAssets/Scenes/CampingRestaurant.unity)를 공식 새 Scene 기본 템플릿으로 생성했다. 현재 Editor에서 이 Scene만 열려 있으며 저장 완료·dirty false다. Base는 열려 있지 않다.

- 기본 템플릿의 카메라·바닥·조명·Joystick·Control Button UI를 유지했다.
- `CR_Foundation/CR_Server`: 서버 기반 ScriptObject 10개.
- `CR_Foundation/CR_Client`: 클라이언트 기반 ScriptObject 2개.
- `InventoryManager/InventoryManagerServer`, `InventoryManager/InventoryManagerClient`: 기존 제공 Prefab 인스턴스.
- `DatastoreManager/Datastore_S`: 이번에 도입한 제공 저장 장치 인스턴스.
- 새 Scene 생성 시 Editor가 `GameDefinition.asset`의 Scene 참조도 갱신했다. 수동 YAML 편집으로 Scene을 만들지 않았다.

최초 기반 시점에는 캠핑장·해변·식당 배치와 실제 조리·서빙이 없었다. 이후 추가한 구현과 검증 범위는 8절에 기록한다.

## 3. Lua 클래스와 실행 위치

자체 작성 파일은 [CampingRestaurant/Scripts](../Assets/Vulcanus/MyAssets/CampingRestaurant/Scripts)에 있다. 일반 C# 런타임 클래스를 추가하지 않고 공식 `__CREATOR__.new()`와 ScriptObject 형식을 사용했다.

| 클래스 | 실행 위치 | 현재 제공하는 기반 |
|---|---|---|
| CRDataRules | Server 순수 팩토리 | ID·유한 정수 검증 |
| CRRestaurantState | Server 순수 팩토리 | 식당 소유자, 설비·배치, 재고·매출, 단골·지급 이력의 독립 초안 |
| CRPlayerState | Server 비공개 데이터 | 개인 창고·지갑·숙련·참여·보상 이력 |
| CRVisitSessionState | Server 순수 팩토리 | 식당·세션·영업일, 참가자, 세션 가방·공동함, 메뉴·예약·작업·주문·정산 |
| CRWorkState | Server 순수 팩토리 | 지속 workId와 입력 attempt 분리, 진행·실수·가열·품질 보관 구조 |
| CRActionPolicy | Server 권한 검사 | 주인 관리 권한과 참가자의 공동 작업 권한, 미지원 행동 거부 |
| CRRecipeCatalog | Server 데이터 | 허브 생선구이 1접시·조개탕 3그릇, 재료·공정 가중치·초기 가격 |
| CRCommandGuard | Server 요청 전처리 | 식당·세션·영업일·epoch·인증 참가자 비교, 충돌을 피하는 명령 키 구성 |
| CRServicePorts | Server 연동 경계 | 인증·저장·방문·재료 이동·중복 제거·작업·정산의 미구현 상태 명시 |
| CRServerBootstrap | Server 진입점 | 순수 팩토리 조립 함수, 제공 장치·Client 참조 |
| CRClientState | Client 표시 데이터 | snapshot 대기, 입력 차단 초기값, 개인 패널·pending 요청 |
| CRClientBootstrap | Client 진입점 | 로컬 표시 상태 생성, Inventory Client·Server 참조 |
| CRFoundationTests | Scene 미연결 | 격리 VM 계약 테스트 16건 |

`Create(dependencies)`로 순수 팩토리를 구성하고 데이터 모델의 `New(...)`로 독립 초안을 만든다. 초안의 0 잔액은 저장된 실제 잔액이나 시작 자금 정책이 아니다. 자동 참가·가짜 사용자·주인 추정·개인 재료 복사를 수행하지 않는다.

`CRActionPolicy.HasPermission`은 **관리 권한 검사만** 한다. 단계·거리·점유·재고·버전·완료 재검사는 별도 구현해야 한다. `CRCommandGuard.ValidateEnvelope`의 통과도 행동 실행 승인이 아니다. 중복 요청의 결과 보관·같은 키의 다른 내용 거부·취소 경합은 아직 구현 전이다.

`BuildFactories`와 `BuildLocalState`는 명시적 호출 함수이며 자동 플레이 시작을 하지 않는다. `GetLua()`는 같은 실행 영역의 순수 팩토리에만 사용한다. 제공 장치의 OnStart를 직접 부르거나 Lua 테이블 존재만으로 저장 준비를 선언하지 않는다. 서비스 포트는 실행 시 미구현을 반환하고 방문자 보상 정책은 Undecided로 남겨 두었다.

## 4. Inspector 연결

`CRServerBootstrap`의 9개 Factory 참조는 각각 같은 Server 계층의 동명 ScriptObject를 가리킨다. 추가 참조는 다음과 같다.

| 노드·필드 | Scene 대상 |
|---|---|
| CRServerBootstrap.InventoryProvider | InventoryManager/InventoryManagerServer |
| CRServerBootstrap.StorageProvider | DatastoreManager/Datastore_S |
| CRServerBootstrap.Client | CR_Foundation/CR_Client/CRClientBootstrap |
| CRClientBootstrap.CRClientStateFactory | CR_Foundation/CR_Client/CRClientState |
| CRClientBootstrap.InventoryProvider | InventoryManager/InventoryManagerClient |
| CRClientBootstrap.Server | CR_Foundation/CR_Server/CRServerBootstrap |

모두 Editor MCP의 ScriptObject 종류·Lua 경로·Expose read-back으로 확인했다. 상대 참조 배선은 RPC 송수신 구현을 뜻하지 않는다. NetworkMode·모바일 경로·재접속 지원은 실제 네트워크 구현 시 확인해야 한다.

## 5. 제공 리소스 활용

[13번 활용 기록](13-ZAMMYSMITH_RESOURCE_USAGE.md)의 USE-001~004를 함께 갱신했다. InventoryManager 원본은 그대로 재사용했고, Data store Manager와 의존 Lua는 전용 Providers 폴더로 도입했다. 자체 작성 클래스와 제공 Lua를 구분한다.

Data store Manager 가져오기 응답은 timeout이었다. 실행 기록을 조회한 뒤 Palette·Lua 소스·Prefab 배치·ScriptObject 연결로 실제 도입을 확인했으며 중복 가져오기를 하지 않았다. 제공 Lua의 도입 직후와 최종 SHA-256은 동일하다.

## 6. 검증 결과와 재실행

- 신규 자체 Lua 13개: Editor `lua.check_syntax` 모두 성공, 오류·경고·힌트 0.
- 복원된 기존 Lua 10개: 문법 오류 없음. 기존 정적 분석 경고·힌트는 유지했다. 동시 진단에서 timeout이 난 6개는 순차 재검사로 성공을 확인했다.
- 제공 DataStoreManager_S.lua: 문법 검사 성공, 기존 진단 10개. 제공 원본은 수정하지 않았다.
- 격리 Lua 5.3 VM: **16 passed, 0 failed**. 개인/식당/세션 분리, 1인 권한, 방문자 관리 차단, 요청 문맥·epoch 차단, 레시피 산출량, 미구현 저장·보상의 실패 반환을 확인했다.
- 새 Scene 저장·참조 15개 확인. 최종 Console Error 0, Play mode 아님.
- Base 및 복원 대상 코드·패키징 설정의 Git 내용 diff 없음. 신규 변경의 `git diff --check` 통과.

[검증 JSON](../output/camping-foundation/editor-verification.json), [테스트 결과](../output/camping-foundation/test-results.txt), [MCP로 읽은 테스트 소스](../output/camping-foundation/source-export.json)를 보관했다. JSON의 instanceId는 이번 Editor 세션의 관찰값이며 재사용 가능한 영구 ID가 아니다.

기존 격리 테스트 실행기를 재사용한다. 소스를 고친 뒤에는 반드시 MCP read-back으로 source-export.json을 다시 만들고 실행한다.

```powershell
python Assets/Vulcanus/MyAssets/Script/Tests/run_foundation_tests.py --source-json output/camping-foundation/source-export.json --lua-library Packages/com.unity.china.luaframework/Plugins/x86_64/tolua.dll --suite CRFoundationTests
```

격리 VM은 __CREATOR__.new만 대체한다. 위 결과는 Unity Test Play·2인 접속·모바일 터치·영속 저장·Build·Publish 성공을 뜻하지 않는다.

## 7. 다음 구현 순서

1. 인증 사용자 매핑과 초기 생성·복원 코드는 연결했다. Project ID 등록 후 실제 저장 → 쓰기 없는 새 실행 복원을 먼저 완료한다. 동시 쓰기·정산·다중 대상 거래는 별도 구현이며 [15번](15-OWN_RESTAURANT_PERSISTENCE.md)의 제한을 따른다.
2. 자기 식당 1인 진입과 주인+방문자 2인 진입을 연결하고 모바일 2대·앱 중단·재입장을 조기 검증한다.
3. 캠핑장·해변 배치와 파밍·입고·명시적 개인 기부·메뉴 확정·조리·서빙을 구현한다.
4. 확정된 방문자 보상 정책을 별도 개인 정산에 연결하고 귀환을 구현한다.

주인 이탈, 잔여 재료 귀속, 방문자 보상 산식은 미결 상태를 유지한다. 세부 기준은 10·11·12번 문서를 따른다.

## 8. 캠핑장·해변과 1인 파밍·조리·서빙 프로토타입

2026-10-26 사용자 요청으로 친구 식당 방문·모바일 2대 접속 검증을 건너뛰고 새 Scene의 플레이를 구현했다. 기존 Base는 수정하지 않았다. 최초의 근접 버튼·자동 수확은 사용자 피드백 후 아래 개인 조작 방식으로 교체했다.

### 8.1 실제 구현과 경계

- `CampingRestaurant/CR_Camp`: 왼쪽 풀 지형·허브·나무, 오른쪽 모래·조개 표지·생선/작살·수면, 뒤쪽 차양·손질대·두 화구, 앞쪽 손님 식탁, 공동 재료통과 메뉴판을 배치했다. 제공 리소스와 외부 냄비·접시의 출처는 13번 USE-006~009에 기록했다.
- 새 자체 Lua: `CRCookingRules`, `CRCampingSession`, `CRGameplayServer`, `CRGameplayClient`, `CRCampingTests`. 경로는 `Assets/Vulcanus/MyAssets/CampingRestaurant/Scripts/`다. 기존 StateStore·CommandLedger·FoodItem·CookingStation·Order와 원자적 ServingService를 재사용한다. 기존 요리 원본을 새 규칙으로 덮어쓰지 않았다.
- 낮: 생선은 이동/정지 패턴을 보고 조준 후 작살을 찔러 적중할 때만 획득한다. 조개는 좌우로 모래를 쓸고 노출된 조개를 바구니로 드래그해 놓아야 획득한다. 허브는 접근 후 즉시 수집한다. 1인 하루 각 3개, 가방 12칸, 지점 점유, 획득 ID, 취소·거리 이탈 검사를 적용했다.
- 입고/개점: 가방 재료를 공동 재료통에 입고하고 메뉴판에서 준비→메뉴 확정·개점한다. 재고에 따라 최대 3개 주문을 만들고 원재료를 예약한다. 기존 개인 창고의 자동 공유·기부는 연결하지 않았다.
- 조리/서빙: 손질 3개 선의 전진 경로, 양면 가열 65/80/90/100 경계, 1초 적응+8초 젓기와 3그릇 동일 품질, 한 번의 재료 소비·중단 후 이어받기, 주문 대조·중복 판매 방지·매출/호감도 계산을 연결했다. 접시는 재료통 위에 잠시 놓았다 다시 집을 수 있다.
- 마감: 완성 음식 정리, 원재료·준비 재료 유지, 예약 해제, 다음 날 자원 재생성과 epoch 갱신. **매출·단골·가방·재고는 현재 실행 세션의 값**이며 영속 저장 성공을 의미하지 않는다. 기본 프로필 생성·복원만 15번의 기존 검증 범위다.
- 미구현: 방문자 연결/보상, 개인 재료 기부, 거래·이벤트, 실제 손님 이동/식사, 장식 실물 지급, 경제 데이터 영속 저장. 단골 20점 보상 플래그가 실제 영속 장식 지급 완료를 뜻하지 않는다.

### 8.2 조리 마우스 피드백 후 수정

공식 Touch Action의 Mouse Button 1·TouchScreen 바인딩은 이미 존재했다. 바인딩을 임의 교체하지 않고 Client의 개인 패널 입력을 보완했다.

1. 패널 진입 때 커서를 해제하고, `D-padMove`만 자체 태그로 잠근다. Touch나 전체 Gameplay를 잠그지 않는다. 종료 때 자기 잠금과 커서 상태를 정리한다. 실제 기본 UI 이름 `JoyStickUI`로 이동 UI를 숨긴다.
2. `RectTransform.ScreenToLocalPoint`로 화면 위치를 해당 패널의 로컬 좌표로 바꾼다. 표시되는 조작 영역과 서버에 보내는 정규 좌표를 일치시킨다.
3. 하나의 포인터만 처리하고 작업 ID가 바뀌면 포인터 상태를 초기화한다. 빠른 드래그에서 마지막 이동 샘플이 생략되지 않도록 Release 직전에 최종 Drag를 보낸다. 마지막 절단 완료 직후의 Release는 정상 종료로 수락한다.
4. 조개 쓸기의 이동 거리를 패킷당 과도하게 제한하던 부분을 제거해 낮은 입력 프레임률에도 유효한 좌우 쓸기가 누적되게 했다. 미노출 상태의 바구니 이동은 보상하지 않는다.
5. 손 조작 위치 표시, 모래 제거/조개/바구니 표시, 젓기 안내를 추가했다. 중단 버튼을 패널 밖 하단으로 이동했다.

이는 입력 처리 수정 내역이다. 원래 보고된 증상의 단일 원인을 확정했다는 의미는 아니다. 아래 실행 증거와 미검증 범위를 구분한다.

### 8.3 이전 입력·파밍 수정의 검증 결과

- 격리 Lua 5.3: **30 passed, 0 failed**. 실제 MCP read-back 소스로 검사했다. 파밍 자동 지급 금지, 작살 실패·준비 시간·중복, 조개 노출·회수·취소, 가방·수확량, 재료 예약·중단·품질·서빙, 빠른 드래그의 마지막 좌표와 다음 스트로크·다중 포인터 차단을 포함한다.
- 변경 Lua 4개와 기존 신규 규칙 Lua는 문법 유효. 동적 API·격리 테스트 전역 등에 대한 정적 경고/힌트는 남아 있으며 문법 검사 성공과 실행 성공을 동일하게 취급하지 않는다.
- 로컬 1인 Test Play: 새 지형·소품·물·HUD, 캐릭터 이동, 조개 패널 표시, 정규화된 마우스 Press 좌표와 FarmPointer 서버 수신을 확인했다. 해당 실행의 Console Error 0.
- **미검증:** 자동 UI 드래그로 조개 수집·작살 성공·조리/서빙 전체를 완주한 결과는 없다. 초기 플레이에서 허브/생선의 자동 채집을 확인했던 이력은 현재 미니게임 성공 증거로 재사용하지 않는다. 사용자는 직접 테스트를 선택했다. 모바일 실제 터치·친구 방문·2대 접속은 요청대로 건너뛰었다.
- 근거: `output/camping-gameplay/input-farming-test-results.txt`, `input-farming-verified-sources.json`, `input-client-source.json`, `input-farming-verification.json`. 이전 `verification.json`·21건 결과는 최초 프로토타입의 이력이다.

격리 재실행:

```powershell
python Assets/Vulcanus/MyAssets/Script/Tests/run_foundation_tests.py --source-json output/camping-gameplay/input-farming-verified-sources.json --runtime-source-json output/camping-gameplay/input-client-source.json --lua-library Packages/com.unity.china.luaframework/Plugins/x86_64/tolua.dll --suite CRCampingTests
```

### 8.4 이전 프로토타입 조작 이력 — 현재 조작은 9.3절

1. 새 `CampingRestaurant` Scene을 최신 UGC로 실행한다. WASD/기본 이동 스틱으로 허브에 접근해 E/행동 버튼을 누른다.
2. 해변 생선에서 E → 왼쪽 물속 영역 드래그로 + 조준 → 물고기가 멈출 때 F/작살 버튼. 조개 표지에서 E → 모래를 좌우로 4회 쓸기 → 드러난 조개를 오른쪽 바구니로 드래그해 놓기. 취소 후 미완료 상태 초기화와 획득한 재료 유지를 확인한다.
3. 재료통에서 입고, 메뉴판에서 E로 준비·개점(F로 메뉴 순환). 손질대에서 E로 패널을 열고 아래 선부터 3개를 왼쪽→오른쪽으로 그린다. 마우스를 뗀 뒤 다음 선을 다시 시작할 수 있는지 확인한다.
4. 손질 생선을 집어 생선 화구에 올린 뒤 앞면 65~80에서 F로 뒤집고 뒷면 65~80에서 E로 회수한다. 주문이 맞는 식탁에서 E로 서빙한다.
5. 조개탕은 냄비에서 E → 원을 따라 한 바퀴 2~6초 속도로 젓기 → 완성 후 그릇 집기·서빙. 입력 없이도 시간이 지나며 낮은 품질로 끝나는 규칙과 구분한다.

테스트 중 부족한 재료를 개인 창고에서 자동 보충하지 않는다. 새 실행 시 현재 세션 재고·매출이 초기화되는 것은 아직 영속 경제 저장이 연결되지 않았기 때문이다.

## 9. 참고 이미지 기반 메뉴 등록·조리 흐름과 캠핑장 보강

2026-10-26 사용자가 `고양이 캠핑 식당 여섯 단계.png`의 조리 흐름을 요청했다. 중간 화면 조작 중단 이후 **“작업을 진행해줘. 실행 검증은 내가 할게”**라는 후속 지시에 따라 구현·편집 검증·저장만 마무리했다. Unity Play, UGC 실행, 모바일 및 이번 변경의 격리 테스트 실행은 수행하지 않았다.

### 9.1 적용 내용

- 메뉴판: 생선 1+허브 1 / 조개 3 조합을 서버가 검사해 메뉴로 등록한다. 등록 시 재료를 소모하지 않는다. 등록된 음식 그림을 메뉴판에 표시하고 주인의 개점 명령에서 판매 재료를 예약한다. 등록하지 않은 메뉴·잘못된 조합·영업 중 변경을 거부한다.
- 재료 선택: 손질대/냄비 진입만으로 차감하지 않는다. 음식 미리보기, 재료 그림·필요 수량·공동 보유량을 보여주며 `StartCooking`에서 소비·작업 생성이 함께 확정된다.
- 직접 손질: 도마·생선 이미지에 현재 절단 선만 표시한다. 세 선을 완료하면 손질 완료 패널에서 집어 화구로 옮긴다.
- 굽기: 음식 그림 클릭 또는 뒤집기 버튼, 앞/뒷면 익힘 표시, 양면 완료 후 `FinishCooking`으로 불에서 내린다. 이때 가열을 멈추고 품질을 고정하며 상태는 `Plating`이다.
- 담기: 별도의 `Plate` 승인으로 완성 접시를 손에 든다. 조개탕도 완성 패널에서 한 그릇씩 나눈다. 거리·현재 음식 ID·단계·빈손·영업 상태를 재검사하고 기존 CommandLedger로 중복 차감·인분 지급을 막는다.
- 젓기: 냄비 그림의 가로·세로를 동일한 210 기준으로 정규화해 화면상의 원형 제스처와 서버 반경 판정을 맞춘다. 손질·파밍의 420×210 조작 영역은 유지한다.
- 이미지·입력: 자체 생성 4×2 음식 아틀라스를 기본 RawImage의 UV로 표시한다. 모든 음식 이미지는 raycast를 끄고 기존 Button과 Touch 입력을 사용한다. `D-padMove`만 잠그는 기존 수정도 유지한다.
- Scene: 큰 차양을 뒤쪽 두 공간으로 재구성하고 나무 상자 2개, 그루터기 2개, 별 조명 모델 2개, 돌 테두리 8개, 좌석 2개, 배경 나무 2개를 추가했다. 기존 파밍·조리·서빙 앵커는 이동하지 않았다. 제공 소품·자체 아트의 출처는 13번 USE-010~011에 기록했다.

### 9.2 편집·정적 확인과 미검증 범위

- 변경 Lua: `CRGameplayClient`, `CRCampingSession`, `CRCampingTests`. MCP 해시 보호 패치 후 소스 재조회와 문법 검사에서 3개 모두 유효, 오류 0. 동적 API·테이블 추론에 대한 정적 경고는 남아 있다.
- 새 버튼 5개와 텍스트 5개의 실제 Component 참조를 ClientScriptObject에 연결하고 재조회했다. 기존 노출 변수의 상대 순서는 유지했다. 노출 목록 동기화가 늦었던 중간 상태는 후속 재조회에서 해소됐다.
- 이미지 7개(조리·주문·재료 3·등록 메뉴 2)의 Texture2D 연결·UV·raycast 값을 확인했다. UI 및 소품의 Entity/Transform을 재조회하고 `CampingRestaurant.unity` 저장 후 dirty=false를 확인했다.
- `CRCampingTests`를 새 명령에 맞춰 갱신해 36개 사례로 확장했다. 메뉴 조합·미등록 개점 거부·확인 전 미소비·불에서 내리기/담기 분리·낡은 음식 ID·거리·중복 요청을 추가했다. **이번 36개는 실행하지 않았다.** 8.3절의 30 passed는 이전 소스 결과이며 현재 코드의 통과 결과로 사용하지 않는다.
- 남은 확인: 실제 마우스·터치·버튼 입력, 화면 비율별 가독성/겹침, 카메라 가림·동선·소품 크기, 전체 파밍→조리→서빙 완주. 기존 1인·세션 경제 범위와 영구 저장/친구 방문 미완료 경계는 그대로다.
- 최종 읽기 도중 사용자가 Play를 시작해 기존 편집 Entity ID가 교체됐다. 플레이를 중지하거나 조작하지 않고 새로 조회된 두 Scene 인스턴스의 이미지 7종과 Client 노출 참조를 읽기 전용으로 확인했다. 아틀라스 연결·이미지 raycast=false·미연결 노출 변수 0개를 확인했으며, 이 관찰은 게임 완주 검증이 아니다. 저장은 사용자의 Play 시작 전에 완료됐다.
- 근거: [편집 확인 JSON](../output/camping-gameplay/six-step-edit-verification.json), [규칙·테스트 소스](../output/camping-gameplay/six-step-flow-sources.json), [클라이언트 소스](../output/camping-gameplay/six-step-client-source.json).

### 9.3 사용자가 직접 확인할 순서

1. **새 Scene 실행:** `Assets/Vulcanus/MyAssets/Scenes/CampingRestaurant.unity`를 연다. 이전 UGC 재사용 대신 최신 변경을 포함한 Test Play로 확인한다.
2. **파밍·입고:** 생선 최소 1, 허브 최소 1을 모아 공동 재료통에 입고한다. 조개탕도 보려면 조개 3개를 추가한다. 파밍 조작은 8.4절 1~2번과 같다.
3. **메뉴 등록:** 메뉴판 E → 생선 1·허브 1로 선택 → 음식 그림 확인 → `메뉴판에 등록`. 조개탕은 생선·허브를 다시 0으로 하고 조개를 세 번 눌러 3으로 만든 뒤 등록한다. 재료 버튼은 각각 0↔1 또는 0→1→2→3→0으로 순환한다. `등록 메뉴로 개점`을 누른다.
4. **재료·손질:** 손질대 E → 음식·재료 확인 → `조리 시작` → 아래 선부터 현재 보이는 선을 왼쪽에서 오른쪽으로 세 번 긋기 → `손질 생선 집기`. 취소 후 다시 열었을 때 진행과 재료 소비가 유지되는지도 확인한다.
5. **굽기·담기:** 생선 화구 E로 올리기 → 앞면 65~80에서 음식 클릭/뒤집기 버튼 → 뒷면 65~80에서 `불에서 내리기` → 완성 이미지 확인 → `접시에 담기`. 패널 밖에서도 가열이 계속되며 100 이상이면 탄 생선 정리 후 다시 만들어야 한다.
6. **서빙·조개탕:** 같은 음식이 주문된 손님 식탁에서 E로 서빙한다. 조개탕은 냄비 E → 재료 확인·시작 → 원형으로 천천히 젓기 → 완성 패널의 `그릇에 담기`로 한 그릇씩 서빙한다. 틀린 주문의 접시는 공동 재료통에 잠시 놓을 수 있다.

반복 클릭으로 재료·접시·매출이 중복되지 않는지, 취소 후 커서와 이동이 복구되는지 함께 확인한다. 등록 메뉴·세션 매출의 재실행 간 저장은 아직 연결하지 않았다.

선택적으로 격리 규칙 테스트를 실행하려면 현재 소스 내보내기를 사용한다:

```powershell
python Assets/Vulcanus/MyAssets/Script/Tests/run_foundation_tests.py --source-json output/camping-gameplay/six-step-flow-sources.json --runtime-source-json output/camping-gameplay/six-step-client-source.json --lua-library Packages/com.unity.china.luaframework/Plugins/x86_64/tolua.dll --suite CRCampingTests
```

## 10. 연출 품질 보강 — 2026-10-27

- **수정:** `CRGameplayClient.lua`, `CampingRestaurant.unity`, 캠핑장 전용 `Ground_Grass_Rect.mat`. 자체 생성 `cr_cooking_fx_atlas.png`를 추가했다. 서버의 레시피·재료 소비·품질·정산 규칙은 이번 연출 작업에서 바꾸지 않았다.
- **조리 UI:** 종이 테두리와 어두운 모달 배경, 간결한 HUD, 칼의 포인터 추종과 절단 피드백, 숟가락 젓기, 생선만 뒤집히는 애니메이션, 김·불씨·완성 반짝임과 접시 확대. 두 익힘 게이지는 서버 값으로 표시한다. 카메라 기본 거리는 24에서 20으로 조정했다.
- **음원:** 기존 HF_Chop/Pickup/Complete/Boil을 4개 전용 AudioSource에 연결했다. 스냅샷 중복·초기 복원 시 재생을 억제하고, 끓는 소리는 조개탕 젓기 중에만 재생한다.
- **캠핑장:** 포화된 잔디색 완화, 따뜻한 주광과 2개 국소 광원, 외곽 나무 4개·덤불 2개, 가로 장작 4개, 조개탕 돌 테두리 6개와 생선 화구 돌 확대. 흰색 Stove 외형과 높은 굴뚝 충돌체를 야외 화구 배치에 맞게 정리했다. 추가 팬은 기존 외부 에셋이다.
- **확인 결과:** Lua syntax `isValid=true`, 오류 0·분석 경고 75. 동적 스냅샷·cjson·주입 API 및 수치 타입에 대한 경고가 남아 있으므로 경고가 없는 상태라고 보고하지 않는다. 28개 기존 Expose 참조, 연출 RawImage 13개, AudioSource 4개, Scene 변환·저장을 재조회했다. 마지막 Console Error 조회는 0건이며 Play=false였다. Base Scene diff 없음, 작업 범위 whitespace 검사 통과.
- **도구 복구:** 빈 UI Entity 생성이 RectTransform 누락으로 부분 완료되어 반환된 Entity를 다시 확인한 뒤, 제공 UI/Image 추가가 만든 RectTransform으로 구성했다. 중복 Entity는 만들지 않았다. 신규 텍스처의 초기 지연 임포트로 비어 있던 칼 이미지 참조는 Palette 등록을 확인한 뒤 연결하고 최종 재조회했다.
- **실행 범위:** 사용자의 “실행 검증은 내가 할게” 요청에 따라 Play와 격리 실행을 시작하지 않았다. 문법·참조·에디터 화면 확인은 실제 애니메이션/소리/터치 동작 검증과 다르다. 모바일 2대·방문·경제 데이터 영속 저장은 기존 미확인 상태를 유지한다.
- **근거:** [리소스 활용 USE-012/013](13-ZAMMYSMITH_RESOURCE_USAGE.md), [편집 확인 기록](../output/camping-gameplay/polish-edit-verification.json), [현재 연출 클라이언트 소스](../output/camping-gameplay/polish-client-source.json).

직접 실행할 때는 기존 9.3절 흐름에서 다음을 확인한다.

1. 재료 패널과 손질 패널에서 마우스/터치가 작동하고, 칼이 현재 손질 선을 따라 움직이는지 확인한다.
2. 굽기 패널에서 앞/뒷면 게이지·초록 적정 구간·뒤집개/생선 동작을 확인한다. 100 이상 탄 음식은 완료 처리되지 않아야 한다.
3. 조개탕 젓기에서 숟가락·김·끓는 소리를 확인하고, 완성·서빙 소리가 한 번만 재생되는지 확인한다.
4. 우측 상단 닫기로 이동/커서가 복구되고, 생선 파밍의 패널 내부 작살 버튼이 동작하는지 확인한다.
5. 새 장작·돌·팬 주변 통행과 휴대폰의 추가 광원 표시/프레임을 확인한다.

기존 격리 테스트 명령을 사용할 때 클라이언트 입력 파일은 `output/camping-gameplay/polish-client-source.json`으로 바꾸면 된다. 이 내보내기는 최신 소스를 보관한 것이며 테스트 실행 결과가 아니다.

