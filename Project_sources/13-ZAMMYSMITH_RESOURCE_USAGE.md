# 재미스미스 리소스·기능 활용 기록

**Version:** 2.7 / 2026-11-05 (KST) — origin/main 병합: 상대편 USE-044~047(파스텔 GUI·메인 화면·SMAA·자유 시점)과 번호가 겹쳐 이쪽 항목을 USE-048~052로 다시 매김. 이전 2.6 — USE-050~052 추가(KawaiiLand 섬 v3, CampIsland Kawaii판, CampingRestaurant 기능 이전). USE-049 `CampIsland_v2` 제거. Kenney 원본·KenneyIsland 삭제. KawaiiLand 미사용 파일(Render pipeline 패키지, Built-in 쉐이더 4, Cliff-v2.psd, Readme) 정리. DemoNight·AllPrefabs Scene은 한 번 지웠다가 사용자 요청으로 Asset Store 원본 패키지에서 같은 guid로 되살렸다. 이전 2.5 / 2026-11-04 (KST) — 3.2절 추가(레퍼런스 분위기 AssetBox 후보 전수 조회). 이전 2.4 / 2026-11-04 — USE-049 추가(`CampIsland_v2.unity`, 구조도 v1의 3D 블록아웃, 파일 생성만). 이전 2.3 / 2026-11-04 — USE-048 추가(`CampIsland.unity`, 제공 애셋으로 참고 섬 재구성, 파일 생성만). 이전 2.2 / 2026-11-03 — 4절 Kenney 항목에 `KenneyIsland.unity` 참고 이미지 배치(외부 에셋, 파일 생성만·에디터 미확인) 추가. 이전 2.1 / 2026-11-03 — USE-042 갱신(Editor MCP 복구 뒤 `lua.check_syntax` 8파일, Scene 찻주전자 앵커·`Kettle` 노출 변수·Scene 저장 확인). 이전 2.0 / 2026-11-03(USE-042 추가). 2026-11-03 pull로 들어온 위쪽 커밋의 USE-039(1단계 잔여 연출)·USE-040(시안 01 소품 교체)과 번호가 겹쳐 미커밋 기록을 USE-041(경제·좌석)·USE-042(허브차)로 바꿈

**기준:** [프로젝트 규칙 9절](00_PROJECT_RULES.md#9-제공-리소스기능-활용과-평가-기준-프로젝트-결정), [캠핑식당 기획](12-CAMPING_RESTAURANT_DESIGN.md), [행동 계약](10-GAMEPLAY_CONTRACT.md), [상태·명령 계약](11-STATE_COMMAND_CONTRACT.md).

**목적:** 재미스미스 제공 리소스·장치·아이템·Lua 스크립트 등 다양한 기능을 게임의 재미와 아이디어에 맞게 창의적으로 활용한 내역과 근거를 계속 관리한다. 이 문서는 후보 목록과 실제 활용 기록을 분리한다. 사용 개수나 임의 점수를 평가 기준으로 만들지 않는다.

## 1. 기록과 상태 구분

기능을 적용·변경·제거하는 작업에서 이 문서도 갱신한다. 동일 원본을 여러 곳에 배치한 경우 적용 위치를 모아 기록하며, 별개의 플레이 아이디어는 원본을 공유하는 별도 활용 기록으로 남길 수 있다.

| 구분 | 상태와 필요한 근거 |
|---|---|
| 후보 | 카탈로그 또는 공식 문서에서 발견. 적용 완료를 뜻하지 않는다. |
| 도입 미확인 | 가져오기를 요청했지만 결과를 Palette에서 확인하지 못한 상태. 성공·실패를 추정하지 않는다. |
| 프로젝트 원본 확인 | Palette에서 이름·경로·식별자를 확인. Scene 배치·실행과 별개다. |
| 적용 확인 | Scene 대상·Component·Script 참조 또는 실제 기능 연결을 확인. 적용 위치와 확인 방법을 기록한다. |
| 보류·제외·제거 | 이유·날짜·대체 방식을 기록한다. 이전 활용 이력은 보존한다. |

실행 검증은 위 도입 상태와 별도로 기록한다. 예: **문서만 확인 / 실행 미검증 / 로컬 Test Play 확인 / 2인 접속 확인 / 모바일 2대 확인 / 특정 조건 실패**. 검증 일자·환경·결과·로그나 캡처 경로를 함께 남긴다. Save, Test Play, Build, Publish는 서로 다른 결과다.

출처는 **재미스미스 제공 / 외부 에셋 / 자체 제작 / 미확인**으로 구분한다. 제공 여부는 공식 문서나 카탈로그의 출처 정보로 확인하고, 파일명·폴더명·managed 값만으로 단정하지 않는다. 제공 Lua를 재사용한 경우에는 원본과 확장본을, 자체 Lua에서 공식 API를 사용한 경우에는 사용한 API와 자체 코드 역할을 구분한다.

## 2. 실제 적용 내역

2026-10-26 새 `CampingRestaurant` Scene에 아래 기반 리소스를 적용했다. 초기 기반 이후 **계정 식별·본인 식당 조회 RPC·오류/성공 응답·재시도 UI와 실제 초기 저장·별도 실행의 복원을 로컬 Test Play에서 확인**했다. 등록 전 HTTP 403 이력은 보존한다. 사용자의 `healingforest` 등록 진행 후 Project ID 연결을 확인했고 식당·개인 기록 각각의 최초 생성과 신규 생성 없는 복원에 성공했다. 다른 실제 계정·모바일 재입장·친구 방문·경제 데이터 변경 저장은 미검증/미구현이다. [초기 기반](14-CAMPING_FOUNDATION.md), [저장 연결과 검증](15-OWN_RESTAURANT_PERSISTENCE.md)을 함께 본다.

### USE-001 — 개인 재료 기부의 기반이 되는 InventoryManager

- 상태 / 일자 / 후보: 적용 확인(장치 배치·참조 배선), 실행 미검증 / 2026-10-26 / C07.
- 출처·종류: 재미스미스 제공 InventoryManager 장치 Prefab과 Server/Client Lua. 공식 출처 [D02, D03]. 현재 AssetBox의 `Item Inventory Kit`와 문서·기존 도입본의 이름 차이는 유지해서 기록한다.
- 프로젝트 원본: `Assets/Vulcanus/MyAssets/Gameplay/System/InventoryManager.prefab`, GUID `6498f119a5aed584681d8926420fb129`. 연결된 제공 Lua는 `MyAssets/Module Script/InventoryManagerServer.lua`와 `InventoryManagerClient.lua`다. 기존 원본을 수정하지 않고 재사용했다.
- 카탈로그 비교: Item Inventory Kit GUID `a8a62aa15e9abcf4bb6c639c00acc212`, 원본 `General/Devices/UI/InventoryKit.prefab`. 이번에는 중복 도입하지 않았다. 기존 Prefab과 최신 Kit의 모든 동작이 같다고 판단하지 않는다.
- 적용 위치: `CampingRestaurant/InventoryManager` 아래 Server/Client. `CRServerBootstrap.InventoryProvider`, `CRClientBootstrap.InventoryProvider`가 각각 해당 ScriptObject에 연결된다. 제공 UI의 이름 조회를 고려해 root 이름을 유지했다.
- 제공 기능으로 해결한 부분: 인벤토리 장치의 기본 Server/Client 구조를 재사용했다. 기존 인벤토리 처리·UI 확장 기반이다.
- 직접 추가한 부분: 자체 Bootstrap의 typed Expose 참조, 개인 창고·세션 공동함을 별도 모델로 보관하는 기반. 현재 기부 UI·인벤토리 차감·공동 입고 호출은 구현 전이다.
- 플레이 아이디어 / 창의적 조합: 개인 슬롯에서 부족한 허브만 선택해 친구 식당 공동함에 기부하고 함께 요리한다. 제공 인벤토리와 별도 공동함·소유권 검증을 조합할 계획이다. 이번 배치 자체는 단순 재사용이다.
- 규칙: 주인도 개인 재료를 자동 공유하지 않는다. 기부는 본인의 종류·수량·대상 식당 선택과 양쪽 저장 확인이 필요하다. 기본 인벤토리가 이 거래를 자동 처리한다고 가정하지 않는다.
- 검증: Palette 원본·Prefab 인스턴스·2개 ScriptObject 종류/Lua 경로·Bootstrap 참조 read-back 확인. 실행·UI·재료 이동은 미검증.
- 평가 설명 / 이력: 기존 장치의 구조를 활용해 향후 재료를 보태는 협동의 기반을 마련했다. 2026-10-26 새 Scene 배치 및 참조 추가.

### USE-002 — 식당 성장과 개인 성장을 분리할 Data store Manager

- 상태 / 일자 / 후보: 제공 LoadData 호출·실패 분류와 실제 초기 생성·별도 실행 복원 확인 / 2026-10-26 / C08.
- 출처·종류: 재미스미스 AssetBox `Data store Manager`, Gameplay_System / Prefab + 제공 Lua. 공식 출처 [D04].
- 원본: AssetBox GUID `45832f74e3e147248a4e2ee65fb58894`, `General/Devices/Commons/DatastoreManager.prefab`; 의존 Lua `General/Scripts/CommonScripts/DataStoreManager_S.lua`.
- 프로젝트 원본: `Assets/Vulcanus/MyAssets/CampingRestaurant/Providers/DatastoreManager.prefab` (GUID `06e2e2fe0bd341559ff0f2c2cde38b91`)와 `DataStoreManager_S.lua` (GUID `9bdea07caf434323b32ff7250612a22f`). 문서의 이전 파일명 DataStore_S와 실제 도입 파일명 차이를 확인했다.
- 적용 위치: `CampingRestaurant/DatastoreManager/Datastore_S`의 ServerScriptObject. `CRServerBootstrap.StorageProvider`에 연결했다.
- 제공 기능으로 해결한 부분: 제공 LoadData의 JSON 디코딩과 콜백을 재사용한다. 실제 Test Play에서 HTTP 403 실패 분류와 등록 후 저장된 두 프로필의 정상 로드를 확인했다. SaveData·RemoveData·ListKeys는 이번 흐름에서 호출하지 않는다.
- 직접 추가한 부분: 식당·개인의 독립 저장 모델, 지급·이동 이력 필드, 저장 연동 경계. 제공 Lua는 수정하지 않았다. 도입 직후와 최종 소스 SHA-256 `3e75c1ba6c14cbf439d8317d88bd6b426ae9d04c7c8a919ae42a194aed99b673` 동일.
- 플레이 아이디어 / 창의적 조합: 친구와 영업해도 식당 매출·단골과 개인 지갑·숙련이 각자 남도록 동일 저장 장치를 두 저장소·계정별 키에 연결했다. 이번 단계는 자신의 초기 기록 생성·복원까지이며 실제 협동 정산은 구현 전이다.
- 규칙·미확인: 인증 키 매핑, 동시 쓰기 보호, 다중 저장 대상 복구, 영속 중복 방지, 보상 정책을 먼저 검증한다. 제공 LoadData의 생성 가능 신호를 기존 데이터 초기화 승인으로 사용하지 않는다.
- 검증·복구: 가져오기 응답 timeout 후 유일한 실행 `500100d36a72476f958c5935d46f699f`의 terminal TimedOut 상태를 확인했다. 재도입하지 않고 Palette·Lua read-back·Prefab 배치·참조로 실제 결과를 확인했다. Lua 문법 성공(제공 원본 진단 10개). 도입 시점에는 저장 실행 미검증이었으며 후속 검증 결과는 아래에 기록한다.
- 평가 설명 / 이력: 동일 저장 장치를 서로 다른 성장 주체에 연결할 구조를 마련했다. 2026-10-26 도입·배치·참조 추가. 창의적 플레이 효과는 이후 실제 영업·귀환 검증에서 보강한다.

2026-10-26 저장 연결 추가: 자체 `CRProfileRecords/Gateway/Repository`가 인증된 userId 문자열에서 키를 만든다. 제공 LoadData는 손상 JSON과 데이터 없음을 같은 생성 신호로 바꾸므로, `GetAsync`의 명시적 없음 코드(110703/110704)로 다시 확인한다. 제공 SaveData가 실제 반환값 대신 요청 JSON을 돌려주는 것을 소스로 확인해, 최초 생성만 공식 `SetAsync`로 호출하고 실제 응답 payload를 비교한다. 제공 원본은 수정하지 않았으며 위 SHA-256이 동일하다. 이 확장부는 **자체 Lua + 공식 API 활용**이다.

등록 전 검증 이력: 격리 테스트 32/32 통과. 실제 서버 조회 2회(자동 1회·버튼 1회)는 code 76001 / HTTP 403 / API 100001로 종료됐고 CREATE_REQUEST가 없었다. 당시 Data 창 Project ID는 `없음`이었다.

등록 후 검증 갱신: 사용자가 `healingforest` 등록을 진행한 뒤 Data 창에서 Project ID `um01m5w4w06wj12` 연결을 확인했다. 첫 실행에서 식당·개인 두 기록 CREATE_CONFIRMED와 Ready를 확인했다. Play 종료 후 AllowInitialCreate=false로 새 실행하여 동일 계정의 두 기록을 **CREATE_REQUEST 0회, 두 created=false**로 복원했다. 두 실행 모두 Console Error 0이며 생성/복원 UI를 확인했다. 설정은 true로 복구·저장했다. 다중 서버 조건부 갱신·다중 키 트랜잭션은 확인되지 않아 기존 기록의 변경·삭제·정산 API를 열지 않았다. [근거와 후속 검증](15-OWN_RESTAURANT_PERSISTENCE.md), [등록 후 실행 로그](../output/camping-persistence/post-registration-verification.json).

### USE-003 — 기본 Scene의 모바일 UI·카메라

- 상태 / 일자 / 후보: 기본 템플릿 Scene 적용 확인, 실행 미검증 / 2026-10-26 / C10.
- 출처·종류: 재미스미스 공식 새 Scene 기본 템플릿의 GameCamera·UIService·Joystick·Control Button 및 보조 Lua. [D06, D07, D09]. 개별 UI AssetBox GUID는 이번 적용에서 미확인이다.
- 적용 위치: `CampingRestaurant`의 `GameCamera`, `VServices/UIEditorOffset/UIService/AnchoredCanvas/JoyStickUI`, `VServices/UIEditorOffset/UIService/MainCanvas/ControlButtonUI`. 보조 ScriptObject도 Scene 목록에서 확인했다.
- 제공 기능으로 해결한 부분: 카메라와 모바일 입력 UI의 초기 구조. 직접 추가한 UI·입력 이벤트 연결은 아직 없다.
- 플레이 아이디어 / 창의적 조합: 기본 이동 UI에 개인 조리 패널·공동 작업 상태 표시를 조합할 계획이다. 현재는 기본 템플릿의 단순 재사용이며 정확도 판정·멀티터치 구현 완료로 평가하지 않는다.
- 소유권 연결: 버튼 표시와 서버 권한 검사를 별도로 연결해야 한다. UI 표시가 주인 권한을 만들지 않는다.
- 검증·미확인: Editor Entity 타입·계층·Scene 저장 확인. 캐릭터 생성·입력 매핑·모바일 터치·조리 패널은 미구현/미검증.
- 평가 설명 / 이력: 제공 이동 UI를 재사용할 출발점을 만들었다. 2026-10-26 새 Scene 템플릿 생성.

### USE-004 — ScriptObject와 Expose로 구성한 캠핑식당 기반

- 상태 / 일자 / 후보: 적용 확인, 자체 순수 Lua 격리 테스트 통과 / 2026-10-26 / 후보 목록 외 공식 Lua 기능.
- 출처·종류: 재미스미스 공식 `__CREATOR__.new()`, ServerScriptObject·ClientScriptObject, typed Expose, `ScriptObject:GetLua()`. 자체 CR*.lua는 **직접 제작**이며 제공 Lua 실적으로 세지 않는다. [D10]과 08-LUA_MASTER 근거.
- 적용 위치: 최초 `CR_Server` 10개·`CR_Client` 2개에서 저장 팩토리 3개를 추가해 현재 서버 13개·클라이언트 2개다. 자체 실행 Lua 15개, Scene 미연결 테스트 2개이며 자산 위치는 `MyAssets/CampingRestaurant/Scripts/`다.
- 제공 기능으로 해결한 부분: 실행 역할 분리, Inspector에서 타입이 있는 참조 배선, 같은 실행 영역의 순수 팩토리 참조.
- 직접 추가한 부분: 식당·개인·세션·작업 상태 모델, 권한 정책, 요청 문맥 검사, 초기 레시피, 서비스 연결 경계, 진입점. [14번 구조표](14-CAMPING_FOUNDATION.md#3-lua-클래스와-실행-위치) 참조.
- 플레이 아이디어 / 창의적 조합: 주인·방문자는 관리 권한만 구분하고 작업은 공유한다. workId와 입력 attempt를 분리해 동료의 조리 이어받기를 준비한다. 제공 장치를 소유 범위가 다른 모델과 조합하는 기반이며 아직 이어받기 실행 기능은 아니다.
- 검증: 신규 Lua 13개 정적 검사 진단 0; 12개 ScriptObject 바인딩과 15개 Expose 참조 확인; 격리 Lua VM 16/16 통과. 자동 저장·RPC·지급 없음. GetLua로 Client에서 Server 상태를 읽지 않는다.
- 미확인: 실제 초기화·provider 준비·네트워크 경로·snapshot·중복 결과 원장·작업 취소/완료 경쟁·2대 접속은 다음 단계다.
- 평가 설명 / 이력: 공식 실행·참조 기능을 이용해 협동 게임의 소유권 경계를 명시했다. 2026-10-26 기반 적용. 창의적 활용의 최종 평가는 실제 협동 플레이 결과로 갱신한다.

2026-10-26 갱신: 기존 검증 수치는 최초 기반 작성 시점의 기록이다. 현재 Bootstrap은 CallServer → callerPlayer 검증 → CallOwner 응답을 구현했고 로컬 Test Play에서 오류와 생성·복원 성공 결과 왕복을 확인했다. 저장 데이터 전체를 브로드캐스트하지 않는다. 순수 저장 팩토리 3개 정적 진단 0, Bootstrap의 동적 프레임워크 타입 경고는 별도 진단 JSON에 남긴다. 실제 저장 성공은 초기 프로필 두 기록에 한해 확인됐으며 협동 정산·변경 저장은 구현 전이다.

### USE-005 — 제공 UI와 계정별 결과 이벤트를 조합한 식당 진입 안내

- 상태 / 일자: Scene 적용·실패/생성/복원 안내·버튼 클릭·RPC 왕복 실행 확인 / 2026-10-26.
- 출처·종류: 재미스미스 표준 UI 생성 도구의 Button·Image·Text, Katuri_Merged 폰트, 공식 Button.onClick·CallServer·CallOwner. 외부 아트 에셋을 추가하지 않았다.
- 적용 위치: `CampingRestaurant`의 `UIService/AnchoredCanvas/CR_ProfilePanel`, `CR_ReloadProfile`; `CRClientBootstrap.StatusText/ReloadButton`에 실제 Component 참조를 연결했다.
- 제공 부분: 버튼 외형·글자·클릭 이벤트·UI 좌표계. 표시 패널은 제공 버튼 구성에서 Button 컴포넌트만 제거해 재사용했다.
- 자체 부분: 로딩·최초 생성·복원·오류·결과 미확인 문구, 중복 클릭 방지, 오래된 응답 무시, 서버 인증과 결과 라우팅.
- 재미와 규칙: 자신의 식당 매출과 개인 지갑을 나란히 표시해 두 성장의 귀속을 구분한다. 실제 수치는 서버 Ready 결과만 표시한다. 네트워크 오류를 빈 식당으로 오해하지 않도록 진입을 보류한다.
- 검증: 실패 문구와 다시 불러오기 클릭을 실제 실행 확인했다. 초기 화면에서 캐릭터 이름표와 겹쳐 패널을 상단으로 이동했고 RectTransform 저장값을 재확인했다. 등록 후 두 16:9 Editor 실행에서 생성·복원 성공 문구와 두 잔액 표시가 읽히고 이름표와 겹치지 않는 것을 확인했다. 모바일 가독성은 미검증이다.
- 도구 복구: 일반 UI Entity 생성이 RectTransform 누락으로 부분 실패했다. 반환된 단일 객체의 계층·Component를 확인해 해당 객체만 삭제 후 표준 UI 생성 도구를 사용했다. 다른 객체를 삭제하거나 raw Scene을 편집하지 않았다.
- 평가 설명: 제공 UI·이벤트·서버 통신을 식당 소유권과 두 성장 축을 설명하는 피드백으로 조합했다. 협동의 재미 자체는 다음 단계에서 검증한다.

### 새 활용 기록 양식

실제 적용이 확인되면 `USE-001`부터 부여한다. 아직 연결되지 않은 아이디어는 3절 후보에 유지한다.

```markdown
### USE-000 — 활용 이름

- 현재 상태 / 기록일 / 변경일:
- 대응 후보 ID:
- 출처 구분 / 제공명 / 종류 / 버전 또는 식별자:
- 공식 출처 / 원본 경로·AssetBox GUID / 프로젝트 경로:
- 원래 제공하는 기능:
- 적용 위치: Scene·Entity 경로, Component·Script 연결, UI 또는 시스템 이름
- 플레이 상황과 재미: 어떤 행동·선택·협동·피드백을 만드는지
- 창의적 활용: 재해석·변형·다른 제공 기능과의 조합; 단순 재사용이면 명시
- 제공 기능으로 해결한 부분:
- 직접 추가한 부분: 파일·연결·게임 규칙, 제공 Lua와 자체 Lua 구분
- 소유권·재료·보상 규칙과의 연결:
- 검증: 일자·환경·절차·예상 결과·실제 결과·로그/캡처/영상 경로
- 남은 미확인 사항:
- 평가 설명: 무엇을 어떻게 활용해 어떤 플레이 효과를 만들었는지 1~3문장
- 변경 이력: 날짜 / 적용·변경·교체·제거 / 이유 / 대체 항목
```

해당하지 않는 필드는 이유와 함께 해당 없음으로 적는다. 아직 모르는 식별자·경로·버전은 미확인으로 남기며 만들어 넣지 않는다. 증거 파일을 추가한 경우 이 문서에서 확인 가능한 상대 링크를 연결한다.

## 3. 초기 활용 후보 — 적용 완료 아님

아래는 **2026-10-26 최초 AssetBox UI 관찰과 공식 문서 열람**을 토대로 정리했다. 최초 검토에는 카탈로그를 UI로 확인했고, 이후 C07·C08·C10의 일부 기반을 Editor MCP로 적용해 2절에 별도 기록했다. 나머지 후보의 개별 GUID·의존성·도입 결과·실제 동작은 미확인이다. 각 행의 전체 플레이 아이디어가 구현됐다는 뜻은 아니다.

| 후보 | 제공명·종류와 확인 근거 | 캠핑식당 활용 아이디어 | 추가 구현·확인 |
|---|---|---|---|
| C01 | `Tree Birch`, `Tree Oak`, `Bush Round`, `Rock Flat Moss`, `Ground Sand` — Prop/Nature, AssetBox 목록 확인 | 나무·바위로 숲과 해변 채집 구역을 구분하고 캠핑장 탐색 동선 구성 | 배치·충돌·카메라 가림·모바일 성능 |
| C02 | `Awning`, `Stall Market`, `Table Dining`, `Table Round`, `Stool Wood`, `Stove` — Prop/Architecture, 목록 확인 | 차양 아래 공동 조리·야외 식사 공간 구성. 화덕과 조리 UI를 연결해 굽기 상황을 월드에서도 전달 | 소품은 영업·조리 기능 자체가 아님. 착석·작업 위치·음식 상태 연결 |
| C03 | `Barrel Oak`, `Bucket Metal`, `Board Display`, `Board Notice` — Prop/Architecture, 목록 확인 | 통은 공동 재료함, 게시판은 방문자 메뉴 제안과 주인 확정 결과를 보여 주는 장소로 활용 | 개인 재료 기부·공동 입고·메뉴 권한·수량 UI |
| C04 | `Pet Cat`, `Pet Puppy`, `Pet Raccoon`, `Pet Duck`, `Pet Sheep` — Prop/Animals, 목록·썸네일 확인 | 둥근 동물 손님에 취향과 식당별 단골 기록을 연결 | 소품 분류. 리깅·걷기·착석·식사 모션·손님 AI 미확인 |
| C05 | `Fish Mackerel`, `Fish Carp`, `Fish Whitebass` — Prop/Animals; `Spear Wood`, `Shovel` — Prop/Items, 목록 확인 | 물고기와 창 외형을 조합해 작살 채집 연출 구성 | 이동·터치 명중·점유·획득·공동 입고. 삽은 필요할 때 시각 연출로 검토하며 확정된 조개 터치 규칙 유지 |
| C06 | `Grass BroadLeaf S/L`, `Grass_Bracken` — Prop/Nature, 목록 확인 | 초기 허브 외형과 채집 지점 표시로 재해석. 친구가 부족한 허브를 가져오는 협동에 연결 | 허브 식별성·채집 가능 상태·획득·다음 날 재생성 |
| C07 | `Item Inventory Kit` — Gameplay 목록; 문서의 `InventoryManager`와 `InventorySystemUI` [D02, D03] | 개인 재료 목록·슬롯 UI를 기반으로 기부 수량 선택 화면 구성 | 현재 카탈로그명과 문서명 차이를 도입본에서 대조. 공동함·기부·교환·영구 저장은 별도 |
| C08 | `Data store Manager` — Gameplay 목록; `DataStore_S.lua`, `DataStoreSample_S.lua` — 문서 확인 [D04] | 개인 성장과 식당 성장의 저장을 분리해 친구 방문 뒤에도 각자의 성과 유지 | 저장 키·소유권·복원·실패 복구·중복 지급 방지. 샘플 Lua 도입·연결은 미확인 |
| C09 | `Timer` — Gameplay 목록; `Timer_S`·`Timer_C` — 문서 확인 [D05] | 공동 영업 시간과 개인 화면의 시간 표시 연결. 동료의 조리를 이어받는 상황에 표시 활용 검토 | 서버 완료와 화면 표시 연결, 중복 시작 방지. 조리 진행 보존·재입장 복구는 별도 |
| C10 | `Joystick`, `Control Button`, `InteractPromptUI`, `Btn Close`, `Progress Bar`, `Progress Ring` — UI 목록; 공식 UI·Joystick 문서 [D06, D07] | 이동·상호작용·조리 패널·정확도 피드백 구성. 기본 게이지를 굽기 적정 구간과 연결 | 입력 바인딩·표시값 연결·동시 터치·패널 종료 후 진행 유지. 기본 게이지가 정확도 판정을 제공하는 것은 아님 |
| C11 | `flame`, `Heart Get` — VFX 목록 확인 | 화덕 가열과 단골 호감도 상승을 직관적인 효과로 전달 | 실제 효과 모양·크기·발생 시점·모바일 비용. 호감도 판정·보상은 서버 결과 사용 |
| C12 | `ItemFish` — 공식 Item 문서 확인 [D08], 이 항목의 실제 도입본 미확인 | 물고기 재료의 소유·수량 표현 기반 검토 | 수집·판매·요리 기능은 별도. 기본 사용 시 수량 소모 설정과 조리 차감의 중복 방지 필요 |

제공 장치·Lua 조합의 우선 검토 사례는 **개인 인벤토리 → 기부 수량 선택 → 공동 재료함 표시 → 공동 조리 → 식당 매출·개인 보상 분리 저장**이다. 각 단계의 소유권·검증·저장 규칙은 10·11번 계약을 적용한다. 이 흐름은 구현 아이디어이며 기본 키트 하나로 완성되는 기능으로 설명하지 않는다.

### 3.1 캠핑장 배치 준비 — 당시 조회 이력

아래는 배치 전 이력이다. 이후 도입·배치한 항목과 현재 검증은 USE-006~009에 기록한다.

2026-10-26 사용자의 리소스 중심 배치 요청으로 C01·C02·C03·C06에 대응하는 AssetBox 후보 18종과 Palette 경로를 조회했다. 확인 도중 Play 테스트가 시작되었고 사용자가 **현재 테스트 유지**를 선택하여 가져오기·Scene 수정·저장은 수행하지 않았다. [배치 준비와 조회 근거](../output/camping-layout/placement-plan.json)에 카탈로그 GUID·원본 경로·검색 입력·Palette 결과를 보관했다. 이 항목은 USE 적용 실적이 아니다.

- 배치안: 뒤쪽 차양 아래 조리·인계, 앞쪽 중앙 통로 양옆 야외 식탁, 조리 구역 옆 재료통·메뉴 게시판, 왼쪽 허브 숲, 오른쪽 모래 해변. 방향은 구상 기준이며 실제 좌표는 편집 모드에서 바닥·카메라·원본 크기를 확인한 뒤 정한다.
- 같은 파일명의 프로젝트 원본 후보 7종: `Barrel_Oak`, `Stove`, `Table_Dining`은 `MyAssets/FrameworkTestLevel/`; `Grass_BroadLeaf_S`, `Rock_Flat_Moss`, `Tree_Birch`, `Bush_Round_S`는 `MyAssets/ImportAssets/` 아래 Prefab이다. 파일명 일치만으로 카탈로그 원본과 내용·출처가 같다고 확정하지 않는다.
- 나머지 11종: `Awning`, `Board Display`, `Board Notice`, `Bucket Metal`, `Stall Market`, `Stool Wood`, `Table Round`, `Grass BroadLeaf L`, `Grass_Bracken`, `Tree Oak`, `Ground Sand Rect`. 해당 이름 검색에서 같은 파일명의 프로젝트 Prefab은 확인되지 않았다. `Table Round` 검색의 KayKit 결과는 별도 외부 에셋이며 제공 원본과 합산하지 않는다.
- `Bush Round`와 `Ground Sand`는 카탈로그에서 크기·형태별로 나뉜다. 이번 배치 후보는 `Bush Round S`, `Ground Sand Rect`로 구체화했다.
- 남은 검증: 안정된 편집 모드와 새 Entity ID, 원본 출처·의존성, 실제 크기·pivot·충돌, 통로·카메라 가림, Scene read-back·저장. 채집·조리·기부·메뉴·손님 AI 기능 및 모바일 실행은 이번 준비의 완료 항목이 아니다.

### 3.2 레퍼런스(동물의 숲 풍) 분위기 후보 — 2026-11-04 AssetBox 전수 조회

- 상태: **후보**(assetbox-catalog-candidate). 가져오기·Palette 확인·Scene 배치 없음. 목록·GUID·용도·우선순위는 [output/level-design/design/2026-11-04_asset-candidates_ac-mood.md](../output/level-design/design/2026-11-04_asset-candidates_ac-mood.md).
- 조회 범위: Prop_Nature 64·Prop_Architecture 185·Prop_Items 44·Prop_Animals 24 전체 + Ambience·Gimmick·Materials 키워드. 모두 `General/Props/ModelProps/...` managed=false.
- 핵심 후보 [제안]: 절벽 면 `Wall Ground Grass/Rock S·M·L`, 노점 `Stall Market`, 조리대 소품 `Kettle`·`Jar L/S`·`Mug Navy`·`Dish`·`Tray`·`Sack Tied`·`Bucket Metal`, 텃밭 `Garden Bed Long/Square`, 울타리 `Fence Rect`·`Fence Light`, 다리 난간 `Bridge Railing Start/Center/Inside`, 러그 `Rug DiamondPattern`, 나무 `Tree Pine L`·`Tree Elm`·`Tree Light L`, 꽃 `Flower White/Orange/Tulip`, 이끼 바위 `Rock Round Moss`·`Rock Long Moss`, 어종 7종·`FishingRod 01~04`·`Shovel`, 손님 `Pet Raccoon`(너구리 노점)·`Pet Owl`(부엉이 시간대).
- AssetBox에 없는 것: 야자수·손 랜턴·모닥불·텐트·작물·폭포·등대·그네·카누. 야자수·작물·모닥불·텐트·카누·연잎은 Kenney Nature Kit(외부)로 메우고, 등대는 `Wall Brick Cylinder`+`Roof Cone` 조립이 후보다.
- 외부(무료) 후보(사용자 "외부도 괜찮아", 2026-11-04 웹 조사, 내려받기 전): Kenney Survival/Food/Furniture/Holiday/Fantasy Town/Pirate Kit(CC0), KayKit Forest Nature Pack(CC0)·Medieval Builder, Quaternius LowPoly Crops Pack(CC0)·Stylized Nature MegaKit(CC0)·Farm Animals(CC0), itch.io 캠핑·야자수 단품. 상세는 같은 문서 4절. 외부 에셋은 제공 실적에 합산하지 않는다.
- 유료 마을 완성 팩 후보(사용자 요청, 같은 날): Cozy Crossing Pack($5+, 동물의 숲 직접 참고)·Bunny Town($19.99)·Cartoon village and farm pack($19.99)·ToonScapes Spring Isles(절벽·폭포 포함)·Synty POLYGON($35~50). 같은 문서 5절. 구매·도입 결정 전.

### USE-006 — 제공 지형·차양·메뉴판으로 구분한 캠핑장과 해변

- 출처 / 상태: 재미스미스 AssetBox / 프로젝트 원본·Scene 적용 확인, 로컬 Test Play 외형 확인(2026-10-26).
- 도입 원본: 아래 카탈로그 GUID를 사용해 `Assets/Vulcanus/MyAssets/CampingRestaurant/Environment/`로 가져왔다. 원본 아트는 수정하지 않았다.

| 원본 | AssetBox GUID | 적용 아이디어·위치 |
|---|---|---|
| Ground Grass Rect | `3f536ea151d19fe48ada48039b526159` | 왼쪽 캠핑장·허브 수급 구역 |
| Ground Sand Rect | `044e01abfeca40349814a722342f1880` | 오른쪽 조개·작살 채집 구역 |
| Awning | `ec82bdb78bea00c47881e25bc2aaee32` | 뒤쪽 조리 구역을 표시하는 차양 |
| Board Display | `ec83970e9ec132549b9fb6088da3012c` | 낮/준비/영업/마감 전환과 메뉴 확정 위치 |
| Stool Wood | `034f18279d7fbb844ab207c44c166c87` | 손님 식탁의 야외 좌석 |

- 직접 구현: `CR_Camp`에 원본 크기에 맞춰 인스턴스 배치·축척·충돌을 조정하고, 메뉴판의 행동·권한·재료 예약을 자체 `CRCampingSession`에 연결했다. 제공 메뉴판 자체에 식당 운영 기능이 있다고 주장하지 않는다.
- 검증: AssetBox 가져오기 응답, Palette 조회, Entity·Component·Transform read-back, Scene 저장, 새 UGC의 시각 표시. Base Scene 변경 없음. 일부 도입에서 ManagedBundleList 쓰기 IOException이 있었으며 재도입하지 않고 실제 원본·새 UGC 표시를 확인했다.

### USE-007 — 생선·작살·동물 소품을 채집과 주문의 표지로 활용

- 재미스미스 제공: Fish Mackerel (`a8fd22e9a0ee93d408769674711a91dd`), Spear Wood (`4cdc7f6bace30e14e9dff51d47ce8cbe`), Pet Cat (`cb7f2017b518ebe439b0a9f93aab3ffe`). 프로젝트 원본은 위 Environment 폴더, 적용은 `CampingRestaurant/CR_Camp`.
- 활용: 생선·작살은 해변의 채집 진입점을, 고양이는 현재 주문이 있는 손님 식탁을 표시한다. 단순 장식을 플레이 위치와 상태 안내로 재사용했다.
- 자체 코드: 물고기 이동/정지·조준·준비·적중·실패 대기, 하루 수확량·가방·획득 ID, 주문 표시/서빙·품질·매출은 자체 Lua다. 제공 ItemFish 장치나 실제 작살 Item을 도입한 것으로 세지 않는다. 미니게임의 생선·조개·바구니 표시는 기본 UI로 만든 임시 그래픽이다.
- 검증: 모델 배치·실행 표시 확인. 작살 적중·실패·중복·취소는 격리 테스트 확인. 실제 마우스로 작살 성공/조개 회수까지 완료한 증거는 아직 없다. 손님 이동·식사 애니메이션은 미구현.
- KawaiiIsland_v3 위치 보정(2026-11-05): v3 생성 때 작살 소품 `CR_Camp/Spear_Wood`가 CR 지면 높이 (16.3, −1.5, 4.6)에 남아 v3 모래(윗면 y −0.3) 속에 묻혀 있었다. Editor MCP로 월드 위치를 (20.3, −0.3, 4.6)으로 옮겼다(생선 지점 Fish1 (23, −1.2, 3) 앞 물가 모래, 회전 (0, 0, 20) 유지). read-back 일치, Scene 저장 후 dirty 아님. 생성기 `gen_kawaii_island.ps1` 채집 지점 보정에도 같은 값을 넣었다(CR 원본에 대한 건식 실행으로 1블록 변경 확인). 화면에서 모래 위로 보이는지와 피벗이 밑동인지는 미확인.
- 기존 Prefab 재사용: Stove·Table_Dining·Barrel_Oak을 화구/손질대/서빙대/공동 재료함으로, Grass_BroadLeaf_S·Rock_Flat_Moss·Tree_Birch·Bush_Round_S를 허브·조개 지점과 경관에 적용했다. 같은 이름의 카탈로그 후보가 있으나 기존 도입 출처가 확정되지 않아 제공 원본 실적과 분리한다. Rock_Flat_Moss는 실제 조개 모델이 아닌 임시 지점 표지다.

### USE-008 — 기본 UI·입력·카메라 API로 개인 손 조작 패널 구성

- 출처 / 상태: 재미스미스 기본 UI 생성 기능과 공개 Lua API + 자체 Lua / Scene 적용 확인, 실행 검증은 아래 범위로 제한.
- 제공 기능: UIService/ScreenCanvas, Button/TMP, `InputService.OnButtonAction`, `OnActionPosition`, `RectTransform.ScreenToLocalPoint`, `Cursor.Set`, `InputLocks.BlockAction/ClearAllActionsByTag`, PlayerCameraController TopView. 제공 기본 JoyStickUI를 유지한다.
- 자체 확장: `CRGameplayClient`가 개인 패널·좌표 정규화·단일 포인터·최종 드래그 전달·커서 해제·이동 Action만 잠금/해제·HUD를 처리한다. `CRCampingSession/CRCookingRules`가 조개 노출과 회수, 작살 적중, 절단 경로, 양면 가열, 젓기 품질과 보상을 판정한다. 제공 Lua 자체를 수정한 것이 아니다.
- 위치: `CR_Foundation/CR_Client/CR_CRGameplayClient`, `AnchoredCanvas/CR_Panel`, 하위 `CR_CutLines`, `CR_FarmFish/Sand/Clam/Basket`, `CR_PointerMark`, `CR_StirRing`. 작업 중단 버튼은 패널에 가리지 않는 하단으로 이동했다.
- 창의적 활용: 공용 시간은 계속 흐르면서 개인만 손 조작 패널을 사용하고, 가열은 패널 밖에서도 진행한다. 임시 운반 가방→공동 재료통→메뉴 예약→서빙으로 같은 월드 소품과 입력 구조를 조합했다. 개인 창고 자동 공유는 없다.
- 수정 이력: 최초 자동 채집은 사용자 피드백 후 제거. 생선 조준·작살, 조개 모래 제거·바구니 회수, 허브 즉시 수집으로 교체했다. 이동 잠금이 Touch까지 차단하지 않도록 전역 잠금 대신 Action별 잠금을 사용한다.
- 검증: 공식 API 본문 확인, UI/참조 read-back·저장, 격리 규칙·클라이언트 입력 테스트. 로컬 Test Play에서 조개 패널 표시, 마우스 누름 좌표, FarmPointer 서버 수신을 확인했다. 자동 UI 드래그에서는 모래 제거 완료까지 확인하지 못했으므로 실제 전체 조작 성공으로 보고하지 않는다. 사용자는 직접 플레이 테스트를 선택했으며 모바일·2대 접속은 요청대로 건너뛴다.
- 근거 API: [OnActionPosition](https://developers-v2.gate8.com/en/01-editor/06-api-reference/Service/InputService/Event/OnActionPosition), [ScreenToLocalPoint](https://developers-v2.gate8.com/en/01-editor/06-api-reference/Component/RectTransform/Method/ScreenToLocalPoint), [Cursor.Set](https://developers-v2.gate8.com/en/01-editor/06-api-reference/Utility/Cursor/Method/Set), [ClearAllActionsByTag](https://developers-v2.gate8.com/en/01-editor/06-api-reference/Utility/InputLocks/Method/ClearAllActionsByTag).

### USE-009 — 제공 Water Volume·수면 Shader·Lua 재사용

- 출처 / 상태: 재미스미스 AssetBox Water Volume GUID `8be560543b1b8dd4a9c2673aee6c6719` / 도입·Scene 적용 및 수면 실행 표시 확인.
- 원본·적용: Environment/WaterVolume.prefab, WaterVolumeScript_C.lua, WaterScreen.prefab, SpecialFX_Water.mat 및 관련 텍스처. 해변 오른쪽 수면으로 배치했다.
- 제공 원본: 카메라의 수역 진입을 확인하고 화면 효과를 사용하는 제공 Lua를 수정 없이 재사용했다. 자체 파밍 획득 판정은 이 Lua와 분리한다.
- 아이디어·검증: 모래 지형과 움직이는 수면을 이어 작살 파밍 구역을 알아보기 쉽게 한다. 수면 표현은 Test Play에서 확인했으나 수중 카메라 효과·실기기 성능은 미검증이다.

## 4. 기존 외부 에셋과 미확인 범위

- `Cooking Kitchen Restaurant`: `ImportAssets/Cooking  Kitchen  Restaurant/Arts/Prefabs/Kitchen Cookware/CookingPot_1_A.prefab`과 `Food/Plate_1_A.prefab`을 조개탕 냄비와 들고/놓는 음식 표시로 사용했다. 외부 에셋이며 재미스미스 제공 실적으로 합산하지 않는다. 접시 인스턴스의 Collider/Rigidbody를 제거해 들고 있는 플레이어와 충돌하지 않게 했다.
- `KayKit`: 프로젝트 파일 목록에서 패키지 존재를 확인했다. 이번 검토만으로 Palette 등록·Scene 배치·게임 실행을 확정하지 않는다. 출처와 사용 내역은 외부 에셋으로 별도 확인한다.
- **[2026-11-05 삭제]** 사용자 결정으로 `KenneyNatureKit/` 폴더·`KenneyIsland.unity`·`kenney_nature-kit.zip`·Kenney 생성기를 모두 지웠다. 현재 맵(KawaiiIsland_v3·CampIsland)은 Kenney 원본을 참조하지 않는다(삭제 전 Scene별 guid 참조 검사 0건). 아래는 기록용이다.
- `Kenney Nature Kit 2.1` (2026-11-03, **외부 에셋, CC0**, kenney.nl): 사용자가 받은 zip(`Project_sources/concept_art/kenney_nature-kit.zip`)에서 FBX 329개와 `License.txt`만 `Assets/Vulcanus/MyAssets/ImportAssets/KenneyNatureKit/`에 풀었다. 레벨 원화 공백(19번·브리프 6절) T1~T3 단·절벽·비탈(`cliff_*` 56종), T4·T5 강·폭포(`ground_river*` 14종, `cliff_waterfall*`), T7 다리(`bridge_*` 16종), T8 텐트, 길·모닥불·나무 61종·꽃 9종·텃밭 이랑 후보다. 상태: **파일 배치만 완료**. Unity 가져오기(.meta 생성)·Palette 등록·Scene 배치·재질 표시·타일 크기와 2 m 격자 비율·모바일 성능은 미확인. 재미스미스 제공 실적에 합산하지 않는다.
  - **시험 배치 (2026-11-03, 배치 세션):**
    - **가져오기:** .meta 330개 생성(FBX 329 + License). `palette_search_assets`에서 `cliff_block_rock.fbx`가 GameObject 자산으로 검색됨 [editor-observed]. Console Warning·Error 중 "Kenney" 0건. FBX는 ASCII 7.3, `UnitScaleFactor` 10(1단위 = 10 cm). 가져오기 설정은 `useFileScale 1`·`globalScale 1`·`materialImportMode 2`(재질 설명 기반)·`materialLocation 1`(FBX 안 재질).
    - **재질:** 재질은 텍스처 없이 색만 가진다(예: tree_default `woodBark` (0.89, 0.51, 0.34)·`leafsGreen` (0.16, 0.79, 0.67)) [source-observed]. 렌더 파이프라인은 Quality별 custom pipeline이 지정돼 있다. 색이 제대로 들어갔는지, 분홍 셰이더가 없는지는 **화면으로 확인하지 못함 [미확인]**. Editor 도구로 FBX 인스턴스의 MeshRenderer를 읽을 수 없다.
    - **Scene 시험 배치:** 루트에 Container3D `KN_TestPlacement` (34, 0, 0)을 만들고 그 아래 6개를 z 0·4·8·12·16·20에 놓았다(맵 동쪽 끝 x≈27 밖, 기존 배치 무변경, **저장 안 함**). `instantiate_prefab` 결과 `entities: []`: FBX 인스턴스는 GameFramework Entity가 아니라서 Entity 트리·변환·컴포넌트 도구로 읽히지 않는다. 실제 게임에 쓰려면 기존 `Environment/Props/*.prefab`처럼 WorldObject 프리팹으로 감싸야 할 것으로 보인다(감싸는 방법 [미확인]).
    - **크기와 권장 스케일:** Unity 크기는 정점 범위 × 0.1로 계산했다 [source-observed, Editor bounds 미측정].

      | 모델 | Unity 크기 x × y × z (m) | 권장 스케일 (2 m 칸, 단 1.5 m) | 결과 |
      |---|---|---|---|
      | `cliff_block_rock` | 1 × 1 × 1 (바닥 y 0) | (2, 1.5, 2) | 1칸·1단 블록 |
      | `cliff_blockSlope_rock` | 1.2 × 1 × 1 (x로 0.1씩 튀어나옴) | (2, 1.5, 2) | 1칸 비탈. 경사 방향은 화면 확인 필요 |
      | `ground_riverStraight` | 1 × 0.05 × 1 (y −0.05~0) | (2, 2, 2) | 1칸 강, 깊이 0.1 m |
      | `bridge_wood` | 1.04 × 0.4 × 1.04 | (2, 2, 2) | 2.08 m 다리, 높이 0.8 m |
      | `tent_smallOpen` | 0.55 × 0.56 × 0.67 | ×4 장식(2.2 × 2.2 × 2.7) / ×6 집터 2×2칸(3.3 × 3.4 × 4.0) | |
      | `tree_default` | 0.75 × 1.71 × 0.65 | ×3(2.3 × 5.1 × 2.0) | |

      Kenney 타일은 1 m 기준이라 가로·세로 ×2이면 2 m 칸에 맞는다. 단 높이는 1 m라 y ×1.5로 1.5 m에 맞춘다.
    - **정리:** 사용자 요청으로 `KN_TestPlacement`를 삭제했다.
    - **Entity로 쓰는 경로 (같은 날 확인):**
      - 공식 문서는 뼈대 없는 정적 메시를 **MeshPiece**(Mesh Rendering의 Mesh·Materials 연결)로 표시하도록 안내한다 [docs-confirmed, guide `10-mesh-piece`, `04-object-not-visible`].
      - Editor MCP 시험 결과:
        - WorldObject에 MeshFilter·MeshRenderer 추가는 되었다.
        - `set_component_asset_reference`로 `m_Mesh`에 `tree_default.fbx`를 넣자 "Unity rejected the assignment"로 거부됐다 [editor-observed]. FBX 안의 메시는 하위 자산이라 경로 하나로 지정할 수 없다.
        - 시험 Entity `KN_MeshTest`는 삭제했다.
      - 결론: 모델 종류마다 첫 MeshPiece 하나는 사용자가 Inspector에서 Mesh·Material을 드래그해 만들어야 한다. 그 뒤 복제·배치·스케일은 MCP로 할 수 있다(`duplicate_entity`·`set_world_transform`) [제안]. 재질이 프로젝트 셰이더(ZammySmith/SimpleLit)에서 제대로 보이는지는 첫 MeshPiece를 화면으로 확인해야 한다 [미확인].
  - **참고 이미지 배치 Scene `KenneyIsland.unity` (2026-11-03, 외부 에셋 배치·재미스미스 실적 아님):** 사용자가 준 Kenney 샘플 섬 이미지(절벽·폭포·강·다리·텐트·텃밭·울타리·야자수·오벨리스크)를 새 Scene `Assets/Vulcanus/MyAssets/HealingForest/Scenes/KenneyIsland.unity`(guid `70ae8d02ec603a28ea9bb905f6fb51ac`)에 Kenney FBX 인스턴스 139개(모델 72종)로 옮겼다. 루트 `KenneyIsland` 아래 Terrain·Cliffs·Water·Paths·Camp·Farm·Pen·Trees·CliffTops·Beach 10개 그룹. 격자 1타일 = 2 m(배율 2), 해변 0 m / 잔디 1 m / 절벽 1단 윗면 3 m / 2단 윗면 5 m. 좌표표 `output/level-design/archive/2026-11-03_kenney_island_layout.csv`, 생성 스크립트 `output/level-design/archive/2026-11-03_gen_kenney_island.ps1`.
    - **생성 방법과 한계:** Editor MCP에는 Scene 생성·열기 도구가 없고 `editor.execute_menu_item`은 허용 목록 밖(`File/New Scene`·`Assets/Refresh` 모두 "not found")이라, 공식 새 Scene 템플릿 `Packages/com.v.gameframework.resources/Editor/Scene/NewScene.unity`(Command Bar New Scene이 쓰는 `New Scene.asset`의 `_sceneAsset`)를 복사해 PrefabInstance YAML을 덧붙였다(CampingRestaurant.unity의 FBX 인스턴스 형식과 동일: 루트 GameObject `919132149155446097`, Transform `-8679921383154817045`). `SceneTable.rootGameObjects`에 루트를, `prefabList`에 FBX 72개를 추가했고 `tableHash`는 템플릿 값 그대로다. `GameDefinition.asset`의 실행 Scene(CampingRestaurant)은 바꾸지 않았다.
    - **상태:** **파일 생성만 완료, 에디터 미확인.** 작성 시점에 Editor가 포커스를 받지 않아 Palette 검색에 아직 나오지 않았다. 사용자가 Editor를 포커스(또는 Ctrl+R)한 뒤 Palette > MyAssets > HealingForest > Scenes에서 열고, 한 번 저장해 `SceneTable`을 Editor가 다시 계산하게 해야 한다. 타일 방향(강 bend·path split·울타리 코너·다리 방향)은 FBX 정점 분석으로 정했고 화면 확인은 안 했다. platform 가장자리 위 소품 걸침, 폭포 파사드와 블록 면 겹침(z −0.03 m 띄움), 재질 색은 [미확인].
    - **게임 연결 없음:** 이 Scene은 레이아웃 참고용이며 CampingRestaurant의 Lua·구역·스테이션과 연결하지 않았다.
- 조개·완성 생선구이·조개탕 모델, 동물 손님의 식사 모션은 이번 확인 범위에서 확보하지 못했다. 전체 카탈로그에 없다는 결론은 아니다.
- 친구 초대·방문 세션, 개인 식당 소유, 공동 재료함, 정밀 조리 판정, 방문자 보상은 제공 리소스의 존재만으로 구현됐다고 판단하지 않는다.

## 5. 공식 문서 근거

2026-10-26 `zammy_docs`에서 본문을 확인한 문서다. 문서 열람은 현재 프로젝트의 실행 검증과 구분한다.

- [D01 — Palette와 AssetBox](https://developers-v2.gate8.com/en/01-editor/02-editor-overview/02-editor-basics/10-palette-assetbox)
- [D02 — InventoryManager / Item Inventory Kit](https://developers-v2.gate8.com/en/01-editor/03-creator-elements/07-device-reference/13-InventoryManager)
- [D03 — Inventory 만들기](https://developers-v2.gate8.com/en/01-editor/05-tutorials/13-create-inventory)
- [D04 — DataStoreManager](https://developers-v2.gate8.com/en/01-editor/03-creator-elements/07-device-reference/27-DataStore)
- [D05 — Timer](https://developers-v2.gate8.com/en/01-editor/03-creator-elements/07-device-reference/22-Timer)
- [D06 — Default UI Object와 Element Assets](https://developers-v2.gate8.com/en/01-editor/03-creator-elements/09-ui-and-layers/02-default-ui-and-elements)
- [D07 — Joystick](https://developers-v2.gate8.com/en/01-editor/03-creator-elements/03-entity-reference/21-joystick)
- [D08 — Fish](https://developers-v2.gate8.com/en/01-editor/03-creator-elements/12-item-reference/04-Fish)
- [D09 — Projects / 새 Scene](https://developers-v2.gate8.com/en/01-editor/02-editor-overview/02-editor-basics/03-projects)
- [D10 — ScriptObject.GetLua](https://developers-v2.gate8.com/en/01-editor/06-api-reference/Entity/ScriptObject/Method/GetLua)

## 6. 여섯 단계 조리 흐름과 캠핑장 보강 — 2026-10-26

### USE-010 — 기본 UI·RawImage를 재료 조합과 조리 공정에 연결

- **상태:** Scene 적용·참조 재조회·저장·Lua 문법 확인. 이번 변경의 플레이·모바일·격리 실행은 사용자에게 남겼으며 실행 검증 완료가 아니다. 이전 USE-008의 30건 테스트는 이전 소스에 대한 이력이다.
- **제공 기능:** 기본 Button/TMP/UIObject 생성, UIService 조회, 공개 `GetComponentByType`, `RawImage.uvRect`와 `sg.Rect.New`, 기존 Touch·ScreenToLocalPoint·Cursor·입력 Action 잠금. [RawImage 공식 본문](https://developers-v2.gate8.com/en/01-editor/06-api-reference/Component/RawImage/Property/uvRect)을 확인했다.
- **직접 구현:** `CRGameplayClient`의 재료 선택·메뉴 미리보기·단계별 이미지·버튼 이벤트·현재 손질 선 표시·원형 젓기 좌표, `CRCampingSession`의 RegisterMenu/StartCooking/FinishCooking/Plate 명령과 서버 재검사. 기본 UI나 RawImage 자체가 레시피 발견·품질을 판정하는 것은 아니다.
- **위치:** `CampingRestaurant`의 `CR_CRGameplayClient`; `AnchoredCanvas/CR_Panel/CR_FoodArt`, `CR_FlowPrimary`, `CR_FlowSecondary`, `CR_MixFish/Herb/Clam`, 재료 버튼 하위 `CR_IngredientFish/Herb/Clam`, 등록 메뉴 `CR_MenuFishArt/CR_MenuSoupArt`; 주문은 `AnchoredCanvas/CR_OrderArt`.
- **추가 아트 출처:** `Assets/Vulcanus/MyAssets/CampingRestaurant/UI/cr_cooking_atlas.png`는 built-in ImageGen으로 생성한 자체 아트다. 사용자 참고 이미지는 스타일·내용 참고이며 원본 파일은 수정하지 않았다. 생선·허브·조개·완성 생선구이·도마·석쇠·냄비·조개탕 그릇의 4×2 아틀라스를 UV 영역으로 표시한다. **재미스미스 제공 아트 실적에 포함하지 않는다.** [최종 생성 프롬프트](../output/camping-gameplay/cooking-art-prompt.txt)를 보관했다.
- **플레이 효과:** 같은 음식 그림이 재료 조합의 결과, 주문, 손질·가열 상태, 완성 접시로 이어져 만들고 있는 요리를 읽기 쉽게 한다. 그림은 입력을 가로채지 않도록 raycast를 끄고, 행동은 실제 Button과 기존 개인 패널 입력으로 처리한다.
- **근거:** [편집·문법 확인 기록](../output/camping-gameplay/six-step-edit-verification.json), [현재 소스](../output/camping-gameplay/six-step-flow-sources.json), [클라이언트 소스](../output/camping-gameplay/six-step-client-source.json). 화면 가독성·실제 클릭/드래그·가열·서빙은 사용자 실행 확인 대상이다.

### USE-011 — 제공 소품을 야외 조리·휴식 공간으로 조합

- **상태:** AssetBox 상세·가져오기, Palette 원본, Scene Entity/Transform/Component 재조회와 저장 확인. 이번 배치의 실제 화면·동선·모바일 성능은 미검증.
- **신규 제공 원본:** 모두 `Assets/Vulcanus/MyAssets/CampingRestaurant/Environment/`에 도입했다. 원본 Prefab·제공 Lua는 수정하지 않고 Scene 인스턴스의 위치·축척을 설정했다.

| 제공 원본 | AssetBox GUID | 현재 적용 |
|---|---|---|
| Crate Wood | `c4e0c49b17d2dd1428344f25123b3093` | 뒤쪽 조리 공간 보급 상자 2개, 그중 하나 위에 조명 배치 |
| Stump | `7ccbbbc14b283a549870be4b15e113da` | 식탁 주변 그루터기 2개, 하나는 조명 받침 |
| Lamp Star | `94eafb9f5d58e1a4fac964b9d4255e61` | 상자·그루터기 위 별 조명 모델 2개. 별도 Unity Light 추가나 실제 조도 변경은 하지 않음 |
| Rock Round | `f432fa379db02d6429bcb501337fe296` | 생선 화구 중심 (-5,0,5) 주변 반경 1.5의 돌 테두리 8개 |

- **기존 제공 원본 재사용:** USE-006의 Awning을 큰 단일 차양에서 뒤쪽 두 개의 작은 차양으로 구성하고 Stool Wood 좌석 2개를 식탁 양옆에 추가했다. 기존 `ImportAssets/Tree_Birch.prefab`도 뒤쪽 2개 추가했지만 이전 도입 출처 미확인 상태를 유지해 신규 제공 실적으로 세지 않는다.
- **조합 아이디어:** 돌로 조리 장소의 경계를 만들고, 차양·상자에는 준비 공간, 그루터기·좌석에는 야외 식사 공간이라는 의미를 부여했다. 채집 해변과 재료통·손질대·화구·서빙 지점의 기존 기능 좌표는 유지했다. 소품에 새 구매·보상 기능을 연결한 것으로 기록하지 않는다.
- **검토 후 미도입:** 현재 카탈로그 검색에서 Tent/Camp/Grill/BBQ/Lantern은 전용 원본을 찾지 못했다. `flame`은 비행 버프용 효과, `CannonFire`는 발사 효과여서 지속 모닥불로 검증 없이 사용하지 않았다. 이번 배치를 텐트·모닥불 VFX 구현 완료로 보고하지 않는다.
- **근거:** 위 편집 기록에 가져오기 결과·Scene 좌표·확인 범위를 보관했다. 기존 Base Scene은 변경하지 않았다.

## 7. 조리 연출·캠핑장 색감 보강 — 2026-10-27

### USE-012 — 공개 UI·AudioSource API로 손 조작에 반응하는 조리 연출

- **상태:** 소스·Scene 연결·문법·편집 저장 확인. Play를 시작하지 않았으며, 실제 클릭·소리·애니메이션·모바일 성능 검증은 사용자가 진행한다.
- **제공 기능:** `UIEntity.anchoredPosition/sizeDelta/localEulerAngles`, `RawImage.uvRect/color`, `AudioSource.PlayOneShot/Stop`, 기존 UIService·Button·Touch 입력을 조합했다. 공개 API 본문을 zammy_docs로 확인하고 기존 `KitchenPresentation`의 공개 오디오 사용 방식도 참고했다. 제공 Lua 원본 수정은 없다.
- **직접 구현:** `CRGameplayClient`의 프레임별 칼·숟가락 움직임, 0.45초 생선 뒤집기, 불씨 밝기 변화, 두 줄기 김, 완성 접시 확대·반짝임, 앞/뒷면 익힘 게이지, 운반 접시의 매 프레임 위치 갱신. 게이지는 서버 heat 값을 보간해 표시하며 65~80은 초록, 90 이상은 붉게 표시한다. 연출이 점수·재료·매출을 변경하지 않는다.
- **이벤트 연결:** 같은 세션의 증가한 revision에서 실제 손질 단계·면·완성 상태·매출·가방 변화만 비교한다. 최초 스냅샷과 반복 스냅샷에는 완료음을 재생하지 않고 같은 음원은 최소 0.12초 간격을 둔다. 끓는 소리는 젓기 중에만 1.7초 간격으로 재생하며 Destroy에서 이 작업용 AudioSource를 정지한다.
- **적용 위치:** `AnchoredCanvas/CR_ModalShade/CR_Panel` 및 하위 `CR_Fx*` 9개, `CR_HeatTrack1/2`와 하위 `CR_HeatFill1/2`. 전체 배경은 반투명 처리하고 기존 패널에는 종이 테두리 이미지를 재사용했다. 닫기는 패널 우측 상단, 작살 버튼은 파밍 패널 안으로 이동했다. USE-008의 하단 중단 버튼 위치와 USE-010의 패널 경로는 이 구성으로 변경됐다. 28개 기존 Expose 순서·참조는 유지했다.
- **아트·음원 출처:** `CampingRestaurant/UI/cr_cooking_fx_atlas.png`는 built-in ImageGen으로 생성한 투명 4×2 자체 아트다. 칼·숟가락·뒤집개·김·반짝임·불씨·빈 석쇠·생선 조각을 분리해 움직인다. `UI/HealingForest/hf_modal_panel.png`, `Progress/hf_bar_track.png`, `hf_bar_fill_honey.png` 및 `PresentationAssets/Audio/HF_Chop/Pickup/Complete/Boil.wav`는 기존 프로젝트 자산을 재사용했다. 이 이미지·음원을 재미스미스 제공 원본 실적으로 계산하지 않는다.
- **검토 후 미도입:** AssetBox의 Steam/Smoke/Cooking/Sound 검색은 전용 결과가 없었다. Spark의 Statue Buff Shine은 버프 표현이므로 요리용 효과로 미검증 도입하지 않았다. 후보가 전체 카탈로그의 부재를 뜻하지 않는다.
- **근거:** [생성 프롬프트](../output/camping-gameplay/cooking-polish-art-prompt.txt), [편집·연결 확인](../output/camping-gameplay/polish-edit-verification.json), [클라이언트 소스](../output/camping-gameplay/polish-client-source.json). 13개 RawImage의 텍스처 참조와 raycast=false, 4개 AudioSource의 클립·자동 재생 꺼짐을 재조회했다.

### USE-013 — 제공 바위·그루터기·염색 Shader를 야외 화구로 재구성

- **상태:** Scene 인스턴스 및 색상 설정 적용·에디터 화면 확인·저장. 조리/서빙 동선, 모바일 조명 품질과 성능은 실행 미검증이다.
- **제공 원본 재사용:** USE-011의 Stump를 가로로 눕힌 장작 4개로 추가하고 Rock Round는 기존 생선 화구 8개를 확대, 조개탕 화구에 6개를 추가했다. 원본 Prefab은 변경하지 않았다. 기존 Tree_Birch 4개와 Bush_Round_S 2개도 외곽에 추가했으나 도입 출처 미확인 상태를 유지한다.
- **색감:** 캠핑장 전용 `Environment/Ground_Grass_Rect.mat`의 제공 `ZammySmith/Lit` G Channel Color를 차분한 올리브색으로 조정했다. Material 전용 MCP 설정 도구가 없어 Palette로 정확한 자산을 선택한 뒤 Inspector에서 설정하고 저장했다. 사용자 원본 ImportAssets 재질은 수정하지 않았다.
- **야외 화구:** 두 Stove 인스턴스의 흰색 외형 렌더링을 끄고 기존 위치에 장작·돌·팬/냄비를 배치했다. 남아 있던 높은 굴뚝 충돌체는 제거하고 낮은 화구 범위의 충돌체를 유지했다. 기능의 서버 좌표는 바꾸지 않았다. 기존 외부 `Cooking Kitchen Restaurant`의 `Pan_2_A.prefab`을 추가하고 `CookingPot_1_A`의 높이·크기를 조정했다. 외부 모델은 제공 실적으로 세지 않는다.
- **조명 구분:** Scene의 Directional Light를 따뜻한 색과 낮은 입사각으로 조정하고 `CR_HearthLight`, `CR_TableLight` 두 Point Light를 추가했다. 모바일 부담을 줄이도록 추가 광원의 그림자는 껐다. 이는 Unity Light 설정이며 재미스미스 제공 조명 Device로 계산하지 않는다. 적용 전에 실행 환경별 호환·표시 차이 가능성을 사용자에게 알렸다. 기존 Lamp Star 모델 2개는 유지한다.
- **범위:** UI의 불씨 이미지는 적용했지만 월드 공간의 실제 모닥불 Particle/VFX·동물 식사 모션을 구현한 것은 아니다. Base Scene은 변경하지 않았다.

## 8. 문서 변경 이력

| 날짜 | 변경 |
|---|---|
| 2026-11-03 | USE-042 갱신: Editor MCP 복구 뒤 `lua.check_syntax` 8파일 유효, Scene 찻주전자 앵커(Stove 소품 재사용, (3, 0, 5))·서버 `Kettle` 노출 변수·Scene 저장 확인, `CRProfileRepository` 주석 블록 정리(해시 `6fb7fe75…`). 에디터 Play 미실행. |
| 2026-11-03 | USE-042 추가: 17번 2단계 허브차(Kettle 스테이션, 2일차 해금)·메뉴판 칸 3·4 구매(120/300)·정산 계산대(식당 금고 / 내 주머니, cr_player_v1 wallet 1회 지급) Lua 구현. Editor MCP 무응답으로 파일 직접 편집, luac·격리 테스트 82+43건 통과, Scene·Play 미실행. 카운터 주문받기 삭제(17번). |
| 2026-10-27 | USE-012 조리 애니메이션·오디오·개인 모달, USE-013 야외 화구·색감·조명 추가. 자체 생성 아트·기존 음원·외부 모델·Unity Light를 제공 원본과 구분. 사용자 요청대로 Play 미실행. |
| 2026-10-26 | 여섯 단계 조리의 UI/RawImage 활용 USE-010, 캠핑장 소품 조합 USE-011 추가. 제공 기능과 자체 생성 아트를 분리하고 사용자 직접 실행 검증으로 상태를 표시. |
| 2026-10-26 | 사용자 평가 기준에 따라 활용 기록 신설. 실제 적용 기록 양식과 검증 상태를 정의하고, 직전 검토의 후보 12건을 분리 등록. 리소스 도입·코드·Scene 변경 없음. |
| 2026-10-26 | 새 CampingRestaurant Scene의 InventoryManager·Data store Manager·기본 UI·공식 Lua 기반 활용 USE-001~004 등록. 실제 배치·참조 및 격리 테스트와 미구현 플레이를 구분. 로컬 암살 기능 복원은 14번 문서에 기록. |
| 2026-10-26 | 리소스 중심 배치 후보 18종과 Palette의 같은 파일명 후보 7종 확인, 구역별 배치안 기록. 사용자 요청으로 실행 중 테스트 유지. 가져오기·Scene 배치·저장 미수행. |
| 2026-11-01 | USE-015에 식당 돈 장부 통합 추가: cr_restaurant_v1 갱신에 공식 SetAsync 재사용, 미확인 시 1회 재전송, cr_solo_v2에서 coins 제거, 1회 마이그레이션. 격리 테스트 40·50건 통과, 에디터 재시작 후 잔액·날짜 유지 확인(15번 7절). |
| 2026-11-01 | USE-034 추가: 18번 레벨 설계 L-1·L-2 적용 — AssetBox에서 Barrier Rope·Board Notice·Floor Stone Round·Stump Moss 가져오기, 불빛 둘레 소품 15개·구역 마커 2개·FreeCamera 3개 배치, Default Blend 0.6초. Scene 저장, 실행 미검증. |
| 2026-11-01 | USE-035 추가: L-3 `applyShot`·L-4 타원 이중 경계 구역 판정을 CRGameplayClient에 패치(5건). Play에서 초기 전경→캠프 클로즈 전환 로그·카메라 위치 확인, Error 0. 경계 왕복은 미검증. |
| 2026-11-01 | USE-036 추가: Zone Manager 장치 가져오기·CampRing 배치(반경 10.25)와 L-6 시간대 연출 큐(낮 시작·개점 컷·정산 구도·환경광 2초 블렌드) Lua 패치. Play에서 CampRing 진입 알림과 로컬 판정 일치, Error 0. 랜턴 점등은 미구현. |
| 2026-11-01 | USE-034 수정: 돌바닥 MeshCollider 제거(스폰 떨림 의심), 남쪽 밧줄 (−12,0,−2)로 이동, 전경 카메라 높이 34→22(거리 40→26). Scene 저장. 스폰 떨림 해소는 미확인. |
| 2026-10-26 | USE-002·004·005에 DataStore 초기 생성·계정별 RPC·제공 UI 성공 안내 적용. 등록 전 403 이력과 격리 테스트 32건 보존. 사용자의 healingforest 등록 후 실제 두 기록 생성·새 실행 읽기 전용 복원·상단 UI 표시 확인, 제공 원본과 자체 확장 및 모바일/협동 미검증 범위 구분. |
| 2026-11-03 | USE-044 추가: 자체 제작 파스텔 GUI 세트 44장 + 크기 맞춤 텍스처 14장, 버튼·패널 14개를 Image→RawImage로 교체하고 글자색을 갈색으로 변경, `CRGameplayClient` 아트 등록 제외 목록 패치, Scene 저장. 슬라이더·진행 바·드롭다운 36장, 아이콘 43장, 패널·아바타·창 34장, 굽기 게이지 텍스처 2장 추가(게이지만 Scene 연결·저장, 나머지 미연결). 오른쪽 위 톱니 버튼으로 여는 탭 3개짜리 옵션창(효과음 크기·끄기, 내 이름표, 조작 도움말, 저장·처음부터) 추가, Play 미실행. 외부 에셋 실적 아님. 실행 미검증. |

## 9. 싱글플레이 하루 흐름 확장 — 2026-10-27

이번 사용자 요청은 기존 문서의 협동/암살 설정보다 우선한다. 기존 장치·제공 Lua 원본은 유지하고 자체 `CRCookingRules`, `CRCampingSession`, `CRGameplayServer`, `CRGameplayClient`, `CRCampingTests`를 확장했다.

### USE-014 — 기존 이동·주문·서빙 기반과 공식 카메라로 구성한 개인 작업

- 출처: 기존 FrameworkSupport/StateStore/CommandLedger/FoodItem/CookingStation/Order/ServingService와 표준 Joystick을 재사용. 새 조리·채집 판정은 자체 Lua이며 제공 원본 실적으로 세지 않는다.
- 수정: 한 번만 재료 차감, 작업 보존/명시적 폐기, workId/taskId/주문 연결, 수프 배치 3인분, 서빙 소비·보상 원자 처리, 단계 점수/만족도/판매가/팁 분리.
- 추가: 허브 성숙 잎 드래그, 조개 좌우 이동량/바구니 지급, 물고기 그림자와 작살 도착 판정, 손질 구간 중복 방지, 원형 젓기/3그릇 분배, 고객 상태와 여러 주문, 일별 실제 집계, 테이블 미리보기/회전/이동/구매, 고객별 친밀도.
- 공식 API: PlayerCameraController.EnterFirstPerson/ExitFirstPerson/EnterTopView/SetHideMyModelInFirstPerson, InputService.OnActionPosition/OnButtonAction 및 gate, UIEntity/RectTransform 좌표 변환, GameCamera.WorldToScreenPoint. 일반 Unity C# API를 Lua에서 호출하지 않는다.
- 실제 적용: CampingRestaurant의 기존 CR_Panel과 신규 CR_Leaf*, CR_Dirt*, CR_Bowl*, CR_Save/Discard, CR_OrderBadge*, CR_TargetBadge, CR_OrderList. 기존 28 Expose 순서를 유지하고 추가 참조를 뒤에 연결했다.
- 입력 주의: 작업 배경 CR_ModalShade의 Image.raycastTarget을 false로 바꿨다. 작업용 그래픽은 Touch를 가로채지 않고 실제 버튼은 클릭을 받는다. 조작 전환 잠금·단일 포인터·진입별 taskId를 함께 검사한다.
- 자산: 실제 존재하는 Penguin.fbx와 Stump.prefab을 손님/추가 테이블 풀에 재사용. CharacterSetting의 기본 캐릭터 사용을 켜서 플레이어 Penguin_Character를 실제 실행 확인했다. 고객용 장신구·식사 애니메이션은 별도 미구현이다. 전용 작은 텐트는 확인되지 않아 기존 차양을 임시 대체물로 유지했다. 잎/오염/국자/그릇 작업 도형은 교체 가능한 임시 UI이다. 기존 자체 생성 아틀라스를 재사용했고 참고 이미지 속 글자를 잘라 쓰지 않았다.
- 조명: 편집 씬의 기존 Directional Light 복제본을 푸른 밤 광원으로 설정하고 Expose로 주야를 전환. 기존 따뜻한 화구 Point Light를 유지. 공식 environmentService.renderSetting.ambientLight만 런타임 변경한다. 모바일 실기기 조명/성능은 미검증이다.
- 검증: 프로젝트의 Lua 5.3/tolua 및 내장 cjson으로 34개 규칙 테스트 통과. 정상 하루, 중단/재진입/오래된 입력, 중복 차감/지급, 잘못된 메뉴, 수프 3인분, JSON 손질 구간/허브 잎 보존, 5인분 혼합 영업→테이블 구매→다음 날→재시작 복원 포함. 월드 거리 어댑터는 격리 테스트 대역이므로 실제 이동·터치 검증과 구분한다.

### USE-015 — 공식 DataStore로 저장하는 개인 싱글플레이 상태

- 제공 API: DataStoreService.GetDataStore, DataStore.GetAsync/SetAsync, ScriptObject.CallServer/CallOwner. 사용자 연결 정보는 기존 CRServerBootstrap/GetOwnProfile에서 얻는다. 임의의 외부 API·키·인증 정보를 만들지 않았다.
- 자체 구현: cr_solo_v2 저장소의 owner_<인증 사용자 ID> 키에 JSON 문자열로 저장. 기존 cr_restaurant_v1/cr_player_v1 기록은 마이그레이션하거나 덮어쓰지 않는다(2026-11-01 장부 통합 전까지).
- 범위: 날짜·재화·가방/보관함·채집 진행·조리 단계/점수·음식/주문·배치·친밀도·집계·지급 표시. 조작 후 자동 저장과 수동 저장. 쓰는 동안 플레이는 계속되며 이후 변경은 다음 저장으로 연결한다.
- 보장/경계: 실제 SetAsync 성공 코드와 반환 payload 일치를 확인한 후 저장 완료로 표시. 명시적 데이터 없음 코드만 새 게임을 만들며 손상/권한/연결 오류는 초기화하지 않는다. 시간 초과나 결과 미확인 상태는 자동 중복 재시도하지 않는다. 단일 소유자/단일 플레이 서버 범위이며 다중 기기 동시 쓰기 CAS는 공식 연결 확인이 없어 구현하지 않았다.
- 실행 확인: 실제 로컬 server_with_client Test Play에서 v2 최초 저장 CONFIRMED, 별도 재실행 SESSION_READY restored=true와 HUD 복원 완료를 확인. Console Lua Error 0. Round_Bush_S/Oak_Barrel의 기존 convex mesh 한도 경고 2개는 남아 있다.
- 실행 위치: Assets/Vulcanus/MyAssets/Scenes/CampingRestaurant.unity. Room은 FreeEntry, maxPlayers=1. Lua 테스트는 run_foundation_tests.py에 MCP read-back source JSON과 프로젝트 tolua.dll을 지정한다. 에디터 실행 확인은 모바일 배포·실기기 검증과 같지 않다.
- 2026-11-01 장부 통합(16번 0.4): 식당 돈은 `cr_restaurant_v1`의 salesBalance 하나에만 쓴다. cr_solo_v2 스냅샷은 coins를 빼고 작업만 저장한다. 공식 `SetAsync`를 자체 `CRProfileGateway.Update`에서 식당 기록 갱신에도 쓰며 최초 생성과 같은 방식(code=1 + 실제 반환 payload 일치)으로 확인하고, 미확인 결과는 같은 레코드로 1회 재전송한다. 기존 cr_solo_v2 coins는 `ledgerMigrated`로 1회 이관. 제공 DataStoreManager 원본은 수정하지 않았다. 다중 서버 동시 쓰기 보호는 없음(미확인). 상세는 15번 7절.


### 2026-10-27 최종 통합 검증 갱신

- 실제 로컬 server_with_client 엔진에서 첫날 허브/생선 채집, 같은 잎 재진입 중복 차단, 보관함 수량 이동, 메뉴 등록, 야간 생선 손질/굽기/접시 배치, 서빙/품질 결과, 50G 보상, 정산, 테이블 이동, 2일차 저장을 통과했다.
- 별도 실행에서 2일차·50G를 복원한 뒤 조개 3개 채집, 세척/원형 젓기/3그릇 분배, 수프 세 손님 서빙과 각 25G 지급, 판매액 45G 집계, 테이블 60G 구매, 반복 확정의 추가 차감 차단, 3일차·65G·테이블 2개 저장을 통과했다. 각 실행 Console Error 0.
- 검증 방법: 이동 키와 실제 버튼 클릭은 Windows UI로 확인했다. 자동 마우스 도구는 한 프레임에 누름/놓음이 끝점으로 합쳐져 연속 드래그 검증에 부적합했다. 따라서 임시 클라이언트 검증 루틴에서 프레임별 OnPointer를 호출하고 실제 CallServer/CallOwner·거리 검사·조리 규칙·DataStore 경로를 사용했다. 시험 위치 설정에만 공식 서버 Character.Teleport를 사용했다. 테스트 후 임시 자동 실행/이동 RPC/진단 로그를 제거했다. 이 결과를 모바일 실기기의 물리적 터치 검증으로 표현하지 않는다.
- 실제 화면에서 확인한 후 야간 Directional Light를 intensity 0.8, color (0.55,0.65,0.85)로 보정했다. 폐기 버튼은 좌측 상단으로 옮겨 닫기 버튼과 분리했고, 젓기 가이드의 기본 Button 글자를 지웠다.
- 실제 고정 의자 (-9,-4),(-5,-4),(-7,-6)와 그루터기 (-11,-5),(-4,-7)를 배치 금지 데이터에 추가했다. 재료 소진 상태에서 명시적으로 요리를 폐기하면 연결된 미서빙 주문을 취소하고 손님이 퇴장하므로 하루 마감이 막히지 않는다. 사용 재료는 복구하지 않고 취소 주문 보상은 지급하지 않는다.
- 미완료: 작은 텐트의 전용 모델, 손님 장신구·정교한 식사 모션, 일부 채집/배분 도형의 최종 아트, 모바일 실기기 성능/멀티터치, 멀티플레이·다중 서버 동시 저장. 구현한 월드와 Lua는 기존 프로젝트에 직접 반영했다.

최종 소스 재실행 확인: 임시 QA 제거 후 SESSION_READY restored=true, HUD 3일차·65G·복원 완료와 추가 그루터기 테이블을 화면에서 확인했다. Console Error 0. 최종 변경 파일/검증 보고/화면 캡처는 C:/Users/user/Documents/Codex/2026-10-27/new-chat/outputs에 보관했다.

### USE-016 — 상호작용 UI 전용 표시와 드래그 입력 수정 (2026-10-27)

- 사용자 최신 결정: 채집·조리·보관함 등의 상호작용에서는 현재 카메라를 이동하지 않고 UI만 연다. USE-014의 FirstPerson 전환 및 직전 작업의 별도 3D 작업 카메라 선택은 이 결정으로 대체한다.
- 원인과 수정: PlayerCameraController의 FirstPerson 모드에서 마우스 좌표가 중앙에 고정되는 현상을 실제 로그로 확인했다. 작업 진입·완료·나가기에서 EnterFirstPerson/ExitFirstPerson/EnterTopView 및 카메라 priority 변경을 모두 제거했다. 게임 시작 시 일반 캠핑장 카메라 초기화는 유지한다.
- 공식 기능 재사용: InputService.OnActionPosition, UIService, RectTransform.ScreenToLocalPoint, 기존 Button/RawImage와 조이스틱을 사용한다. 열린 패널에서는 이동을 차단하고 커서를 해제하며, 닫으면 입력을 복원한다. 작업 taskId·단일 포인터·재료 소비·획득·조리·서빙의 서버 상태는 유지한다.
- UI: 기존 채집/조리 아틀라스와 작업 도형을 다시 사용한다. 확대한 입력 영역과 손질/젓기 그림·도구의 좌표를 맞추고, 드래그 중 잎·조개·담기 재료는 UI에서 즉시 포인터를 따라 표시한다. 3D 작업물을 화면 좌표에 투영하는 매 프레임 처리와 해당 작업 카메라 전환을 제거했다.
- 관련 수정: 조개 문지르기에서 dead zone 이하의 느린 이동도 기준점에 누적하여 유효 이동량에 도달하면 진행한다. 가만히 누르기는 진행되지 않는다.
- 자산 출처 구분: 직전 작업에서 추가한 WorkModels의 텐트·해안·조개·잎·바구니·작업 바닥은 직접 만든 교체용 OBJ이다. 별도 작업용 생선·칼·솥·그릇은 기존 외부 Cooking Kitchen Restaurant 자산 재사용이며 제공 원본 실적으로 세지 않는다. CR_Work* 작업 모델과 CR_WorkCamera는 이번 UI 전용 방식에서 비활성 상태로 유지하며 게임 플레이에 사용하지 않는다.
- 검증 구분: 공식 MCP의 최신 source/hash를 사용해 패치했고 기존 36개 Expose 순서 유지와 Lua syntax success를 확인했다. setPanelMode의 카메라 조작 호출 0개를 소스에서 확인했다. 실제 사용자 패널 드래그에서 이동/놓음 좌표가 기록된 사실과 전체 채집→조리→서빙 검증 완료는 구분하며, 후자는 아직 미완료다. 이번 UI 열기/닫기 카메라 유지의 실행 결과는 아래에 별도 기록한다.

- 추가 수정(허브/작살 패널 미표시): 실제 Console에서 Use/Herb와 Use/Fish가 NODE_EMPTY로 거절된 것을 확인했다. 대상 선택 즉시 HarvestGate UI를 열고 서버 승인 시 채집 작업으로 전환한다. 소진/가방 가득 참/야간 등 거절 사유는 주기적 Hello 응답에 지워지지 않게 패널 안내로 유지하며, 남은 수량·가방·보관함을 표시한다. 서버의 일별 채집 제한과 지급 검사는 변경하지 않았다.

- 실행 확인(2026-10-27, UI 전용 수정본): 실제 WASD 이동과 마우스 클릭으로 보관함, 소진된 허브밭, 소진된 작살 낚시의 패널 표시·닫기를 확인했다. Callbacks 직접 호출 없이 수행했다. 열기 전/보관함/허브/작살/닫기 후의 GameCamera 위치·회전이 모두 일치했다. 현재 Console Error 0. 검증을 위해 시작한 Play Test를 종료했다. 이번 확인은 UI 진입과 카메라 유지에 한정되며, 정상 채집→조리→서빙 전체 재검증은 미완료다. 근거: Codex outputs/UI상호작용_검증.json.


### USE-017 — UI 근접 작업 표시 실험 및 현재 검증 범위 (2026-10-27)

- 사용자 확인: 이번 변경 전에 마우스 드래그 정상화와 실제 하루 플레이 검증을 사용자가 완료했다고 확인했다. 이번 작업은 화면 표시 개선이며 서버 재료·주문·보상·저장 규칙은 변경하지 않았다.
- 제공 API 재사용: 공식 SecondaryCamera.CaptureAsync/GetCapturedImage/ReleaseCapturedImage/SetCullingMask, GameEntity.SetParent/GetChildren, 기존 UIEntity 및 RawImage를 사용했다. 캠핑장 GameCamera는 전환하지 않는다. 이 방식은 정지 모델 캡처를 UI 레이어로 합성하는 방식이며 실시간 3D RenderTexture를 구현했다고 표현하지 않는다.
- 자체 구현: CR_WorkCapture와 촬영용 Point Light, UI 도구 레이어, 16개 캡처의 순차 준비·캐시·종료 해제, 작업 종류별 근접 표시를 추가했다. 촬영마다 활성화 후 대기하고 매 프레임 새 텍스처를 생성하지 않는다. Point Light는 Unity 컴포넌트의 편집기 설정이며 제공 Device 사용 실적으로 세지 않는다.
- 실제 발견과 수정: 외부 프리팹 MeshFilter가 런타임에 Combined Mesh (root: scene)로 정적 배칭되어 이동 캡처에서 누락됐다. 작업 전용 Fish/Knife/Board/Pot/Spoon/Plate/Pan/Bowl1 인스턴스만 같은 기존 에셋의 FBX로 교체해 표시를 확인했다. 원본 외부 자산과 캠핑장 소품은 변경하지 않았다. 기존 채집/조리 도형의 Image 22개를 RawImage로 전환했다.
- 자산 구분: Cooking Kitchen Restaurant의 생선·칼·도마·팬·접시·그릇은 기존 외부 에셋 재사용이다. WorkModels/ClosePot.obj, CloseLadle.obj, closeup_props.mtl은 직접 만든 교체용 저폴리곤 열린 솥·국자이며 재미스미스 제공 원본 실적으로 세지 않는다. 기존 자체 모래/잎/조개/바구니/그림자 모델도 재사용했다. 작살은 기존 제공 모델이다.
- 확인: 엔진에서 16/16 캡처 완료, 외부 모델 누락 해결, 허브·작살·조개·손질·굽기·젓기 표시를 시각 확인했다. 종료 전 Console Error 0. 표시 검증용 임시 화면은 게임 상태와 저장을 변경하지 않았으며 이후 소스에서 제거했다. 제거본 Lua syntax success 및 read-back 일치를 확인했다. 이 결과는 변경본의 전체 물리 마우스 플레이 재검증이나 모바일 실기기 검증을 뜻하지 않는다.
- 미완료: 레퍼런스와 동일한 아트 품질·일관된 근접 구도, 일부 도구의 접촉점/방향, 팬과 생선 비율, 허브 식물의 배경 구성 등은 추가 보정이 필요하다. 마지막 임시 미리보기 제거본은 재실행 검증 전이다. 새 Inspector 참조 동기화에 의존하지 않고 공식 GetChildren으로 기존 안내문 UI를 재사용한다. 기존 36개 Expose 선언의 상대 순서를 유지했다.
- 상태: 사용자가 레퍼런스 구현 방식과 플러그인 필요 여부를 질문하여 방향 설명 단계다. 완료된 아트 작업으로 보고하지 않는다.


### USE-018 — 이미지 생성 기반 2.5D 허브 채집 화면 (2026-10-27)

- 사용자 요청: 이미지 생성 도구로 레퍼런스 15의 허브 근접 화면을 구현하고 캠핑장 카메라는 고정한다. 허브 화면의 USE-017 임시 모델 캡처 표현을 교체했다. 다른 채집/조리 화면은 이번 아트 교체 범위에서 제외한다.
- 자체 생성 아트: built-in image_gen으로 레퍼런스 15를 참고한 허브밭+바구니 배경과 투명 잎 PNG를 생성했다. Project의 UI/Herb/herb_garden_v1.png 및 herb_leaf_v1.png에 저장하고 Palette에서 Texture2D로 가져온 것을 확인했다. 재미스미스 제공 원본 리소스로 계산하지 않는다. 글자/버튼을 생성 이미지에서 잘라 사용하지 않았다.
- 제공 기능 재사용: 기존 UIEntity/RawImage, Katuri_Merged 한글 폰트, InputService.OnActionPosition, RectTransform.ScreenToLocalPoint, 기존 FarmPointer/Command/CallServer 경로를 사용한다. 일반 Unity C# API를 런타임 Lua에 추가하지 않았다.
- UI 구현: 큰 허브밭과 독립적인 성숙 잎 3개/어린잎, 잎 그림자, 드래그 최상단 레이어, 서버 획득 이후 바구니 속 잎 표시, 한글 제목·안내·소진 표시를 연결했다. 모든 신규 장식의 raycastTarget=false. 기존 36개 Expose의 키와 상대 순서를 보존했다. 신규 Inspector 필드를 요구하지 않는다.
- 입력 구현: 회전된 잎의 보이는 영역에서 잡은 지점을 유지하며 매 프레임 로컬 표시를 갱신한다. 서버에는 기존 잎 중심 좌표계로 변환한 Press/Drag/Release를 전송한다. 실제 바구니 입구 타원에 놓은 경우에만 기존 서버 바구니 구역으로 Release를 변환한다. 바깥에 놓으면 원위치 복귀, 서버의 남은 수량 감소 확인 후 바구니로 수납 연출한다. 중복 지급·작업 상태·저장 규칙은 서버의 기존 구현을 유지한다. CRCampingSession의 변경 전후 해시가 동일하다.
- 실행 확인: 에디터 Play Test의 임시 표시 검증 화면에서 생성 배경·잎·그림자·제목·바구니·안내 배치를 시각 확인했다. 첫 검사에서 제목이 배경 뒤에 가려져 UI 형제 순서를 수정한 후 다시 확인했다. 임시 표시 코드는 제거하고 최종 소스를 재실행했다. 실제 키 이동과 마우스 클릭으로 소진된 허브밭 진입/닫기, 소진 안내, 일반 화면 복귀를 확인했다. 게임플레이 콜백을 직접 호출하지 않았다.
- 카메라/오류: 같은 실행에서 진입 전·열림·닫힘 후 클라이언트 GameCamera 위치 (1,34,-24), 회전 (58,0,0)이 모두 일치했다. 서버 쪽 별도 GameCamera 관측값은 클라이언트 화면과 구분해 기록했다. Console Error 0. 4일차/108G/가방 생선3·조개9·허브9가 유지된 화면을 확인했다. 테스트 Play를 종료했다.
- 검증 한계: 실제 저장된 허브 remaining=0이므로 새 아트의 연속 마우스 드래그/바구니 지급은 이번 실행에서 재검증하지 못했다. 변경 전 드래그와 하루 플레이를 사용자가 확인한 사실과 이번 검증 범위를 구분한다. 모바일 실기기 입력/성능은 미검증이다. 마지막 남은 수량 정수 표기 및 잎 투명 여백의 Press 무시 보정은 공식 read-back 및 syntax success로 확인했고, 해당 두 보정 후 별도 재실행하지 않았다.
- 근거: Codex outputs/herb-2_5d의 herb-art-review.png(명시적인 아트 표시 검증), source-audit.json, camera-validation.json, generation-prompts.json, implementation-report.txt. 저장 리셋·검증용 상태 주입·자동 획득 코드는 최종 소스에 없다.

### USE-019 — ZIP 02~05·15 기준 채집 아트 교체 (2026-10-28)

- 사용자 지정 출처: 처음 첨부한 ZIP의 02~05·15번 이미지. 별도 Higgsfield 사이트의 미확인 이미지를 사용하지 않았다. 이미지 생성 도구로 구도·색감·작업 대상을 참고한 배경과 투명 개체 9종을 제작했다. 생성 이미지의 글자·버튼은 사용하지 않고 기존 한글 UI로 표시한다.
- 적용: `UI/ReferenceFarming/*_v2.png`, CampingRestaurant 씬의 `CR_Ref*` RawImage, CRGameplayClient. 허브는 큰 식물·상단 바구니·잡은 위치를 유지하는 독립 잎, 작살은 물속 그림자·조준 도구·포획 후 생선, 조개는 사용자 요구에 맞춘 해변 모래·드러나는 조개·바구니로 구성했다. 조개 안내 포인터가 모래 레이어에 가려지지 않도록 순서를 보정했다.
- 제공 기능: 기존 UIEntity/RawImage, InputService.OnActionPosition, RectTransform.ScreenToLocalPoint, 기존 서버 FarmPointer와 재고·저장 경로를 재사용한다. 배경·투명 개체는 자체 생성 외부 아트이며 재미스미스 제공 에셋 실적으로 계산하지 않는다. 카메라 전환은 추가하지 않았다.
- 실제 실행 확인: 정상 Test Play에서 키 이동과 마우스 조작으로 허브/작살/조개 화면 진입. 작살 조준 변경 및 찌르기 클릭으로 실제 생선 1개 지급과 서버 harvest=Fish 로그 확인. 클라이언트 GameCamera는 (1,34,-24), (58,0,0) 유지. Console Error 0.
- 검증 한계: 자동 마우스 도구는 해당 실행에서 누른 상태의 연속 이동 샘플이 0개였다. 연속 잎 이동·모래 문지르기·드래그 투입을 자동화로 검증했다고 표현하지 않는다. 허브는 당시 일일 수량 소진 상태였다. 사용자 실제 플레이 로그와 자동화 확인 범위를 구분한다. 모바일 실기기는 미검증이다.
- 근거: Codex outputs/reference-farming의 원본 이미지·생성 프롬프트·herb-runtime.png·fishing-runtime.png, work/reference-ui-author.json, reference-client-patch.json, reference-validation.json.

### USE-020 — 생선 손질의 표시·입력 좌표 일치 (2026-10-28)

- 발견: 실제 가이드의 부모 CR_CutLines가 Panel 기준 Y=-35였지만 입력은 Panel 기준으로 정규화했다. 표시선과 판정선의 차이 35/420=0.0833이 시작 허용치 0.07보다 커서, 보이는 선을 그어도 손질이 시작되지 않았다. 실제 사용자 드래그의 이동 샘플은 Console에 도착하고 있었다.
- 수정: CR_CutLines의 부모 오프셋을 (0,0)으로 정리했다. 생선 몸통에 맞춘 cutArea(width=760,height=200,bottom=-110)를 입력 변환·세 줄 가이드·시작/끝 표시·칼 표시가 함께 사용한다. 로컬 UIEntity/RawImage/한글 Text를 재사용하며 카메라는 고정한다. 신규 시작/끝 UI는 Button 없이 raycastTarget=false다. 기존 36개 Expose 선언과 순서를 유지했다.
- 판정/데이터: 서버 CRCookingRules/CRCampingSession/CRGameplayServer/CRDataRules는 변경하지 않았다. 왼쪽 시작 조건, 실제 절단 구간·거리 점수, 반복 문지르기 감점, 재료·작업·저장 처리도 유지했다.
- 검증: 공식 MCP hash-guarded patch, read-back 일치, lua.check_syntax isValid=true. 엔진 Lua의 격리된 규칙 검사에서 기존 좌표 오류 재현, 새 세 줄 좌표 일치, 클릭·중간 시작 거부, 세 줄 완료, 지난 줄 재입력 거부, 중단 후 재개 시 구간 중복 점수 방지, 난잡한 문지르기 저점수를 확인했다. 이는 실제 마우스 플레이 검증과 별개다.
- 실행 검증 범위: 정상 Test Play에서 기존 저장의 손질 작업 재진입과 안내선 표시를 확인했다. 자동 마우스 드래그는 중간 이동 샘플이 누락되어 완료 검증이 제한됐다. 콜백 직접 호출이나 저장 상태 주입으로 실제 플레이 검증을 대체하지 않았다. 최종 화면·오류 증거는 Codex outputs/cut-drag-fix에 기록한다.

### USE-020 추가 수정 — 표시 가장자리·끝점 판정 (2026-10-28)

- 이전 좌표 보정 이후 사용자가 실제 드래그에서도 1/3에 머문다고 확인했다. 위 기록의 좌표 수정만으로 정상 플레이가 해결됐다고 판단하지 않는다.
- 관측: 실제 사용자 이동 샘플 6~34개와 서버에 보존된 cut.frontier=0.84551134611431, good=0.37162753241403을 확인했다. 서버에 입력과 일부 절단 진행이 기록됐다. 자동 마우스는 별도 진단에서 Press 자체가 끝점 x=0.899646...로 전달되어 시작 조건을 만족하지 않는 것도 확인했다. 물리 사용자 입력 문제와 자동 도구의 제약은 구분한다.
- 추가 문제: 42px 높이의 시작 표시가 200px 입력 영역에서 반높이 0.105인데 시작 허용치는 0.07이었다. 끝 표시 왼쪽 가장자리는 약 x=0.854인데 완료 조건은 x>=0.88이었다. 보이는 표시 일부가 판정 밖이었다.
- 수정: CRCookingRules.Config에 cutStartMaxX=.18, cutStartToleranceY=.13, cutFinishX=.84를 추가했다. 정상 시작 후 끝 표시 영역에 도달해 놓으면 현재 줄을 한 번 완료한다. 시작 때 frontier를 초기화하여 이전 드래그의 끝점으로 완료되지 않는다. 가이드 중앙 끝 x=.9에 도달하면 기존처럼 즉시 진행하며, 점수는 실제 경로·구간으로만 계산한다. 단순 클릭, 잘못된 시작, 반복 Release는 다음 줄을 완료하지 않는다.
- 표시: CRGameplayClient에서 서버의 down/frontier를 기준으로 '손질 중·진행률' 안내를 표시하고 칼끝 오프셋을 보정했다. CRGameplayServer는 손질 Press/Release의 좌표·인정 여부·줄 번호만 제한적으로 기록한다. 임시 전체 cut 테이블 로그는 제거했다. 게임 콜백을 자동 호출하거나 상태를 주입하는 코드는 없다.
- 검사: CRCampingTests에 표시 가장자리, 실제 기록된 끝점, 중복 Release/재진입, 잘못된 시작 회귀 항목을 추가했다. 공식 MCP 최신 소스로 기존 하루 흐름·저장·서빙·수프·배치 검사를 포함하여 37 passed, 0 failed. 수정된 Lua 4개 모두 syntax isValid=true.
- 실제 마우스 확인: 시작 표시 가장자리 x=.1003535, y=.3412598의 Press를 서버가 down=true, ok=true로 인정했고 클릭 후에는 줄 1을 유지했다. Console Error 0. 저장 날짜/재화는 5일/108G로 유지됐고 손질 패널을 열어두었다. 최종 연속 물리 드래그로 3줄을 완료하는 검증은 사용자 응답 대기이며 완료로 보고하지 않는다.
- 근거: work/cut2-trace-actual.json, cut2-regression.json, cut2-final-runtime.json, cut2-test-sources.json 및 outputs/cut-drag-fix/report.txt.

- 최종 실제 입력 확인: 사용자의 물리 마우스 드래그 후 서버 기록에서 line 1→2→3 진행을 확인했고, 실제 게임 화면에서 '손질 완료', 손질 점수, '손질 생선 집기' 버튼으로 전환된 것을 확인했다. 콜백 직접 호출·강제 상태 변경 없이 수행했다. 완료 후 Console Error 0, 저장 CONFIRMED day=5 coins=108. 위의 최종 드래그 미확인 상태를 이번 확인으로 갱신한다. 근거: outputs/cut-drag-fix/physical-mouse-result.png 및 cut2-final-runtime.json. 굽기·서빙 전체 재검증과 모바일 실기기는 이번 추가 수정의 검증 범위에 포함하지 않는다.

### USE-021 — 손질 칼끝·완성 요리 집기·수프 시작 수정 (2026-10-29)

- 실제 상태: 저장 복원 시 손에 든 것은 Prepared 단계의 손질 생선이었다. 기존 HUD는 레시피 이름만 사용해 이를 완성된 허브 생선구이로 표시했다. 손이 차 있으면 완성 요리를 집거나 새 수프를 시작할 수 없지만 안내는 보이지 않았고, Depot의 기존 Use 동작으로 음식을 내려놓는 UI 경로도 없었다.
- 수정: CRGameplayClient가 손질 생선/완성 요리 이름·아이콘을 구분한다. Depot에서 음식 임시 보관/다시 집기 및 재료 보관함으로 이동할 수 있다. 손이 차 있거나 주문·재료·메뉴 조건이 부족하면 준비 화면에서 이유를 안내한다. 재료 계산은 예약분과 보관함 수량을 함께 쓴다. 새 버튼 조건의 false/nil 혼동은 실제 수프 버튼 테스트에서 발견해 `not blocked`로 바로 수정했다.
- 집기: Prepared/Counter/Ready 버튼은 서버의 commandId 일치 성공 응답을 받은 뒤에만 패널을 닫는다. 실패하면 화면을 유지하고 이유를 표시한다. CRCampingSession은 다른 요리를 든 채 기존 생선 Plating 작업에 진입하는 경로를 차단한다. 실제 담기 소품의 시작 위치·잡은 위치 오프셋·접시 표시 영역을 기존 권위 판정 좌표로 매핑한다. UI에서 재료/음식/보상을 생성하지 않는다.
- 칼끝: CR_FxKnife의 기존 cr_cooking_fx_atlas 이미지 사용. 스프라이트 칼끝 위치를 기준으로 패널 로컬 입력 좌표에 고정하며 흔들림·회전·입력 좌표 클램프의 표시 오차를 제거했다. 카메라 위치/회전 전환을 추가하지 않았다. UI는 화면 표시와 요청만 담당한다.
- 리소스: 기존 이미지/모델을 재사용. 공식 Editor UI 도구로 root canvas에 CR_CarryBadge(RawImage,76x76)와 CR_ActionNotice(Image/Text,1040x64)를 추가했다. 기존 36개 Expose 순서를 보존하고 ActionNoticeText만 마지막에 추가(37개). 공식 get_exposed_variables로 기존 연결과 신규 Text 연결을 확인한 뒤 Scene 저장했다. 새 UI의 raycastTarget=false.
- 실제 입력 검증: CUA 마우스로 Depot 음식 내려놓기, 수프 조리 시작, 닫기/재진입, 화구 완성 요리 집기, 식탁 서빙/결과 확인 버튼을 눌렀다. 이동은 실제 WASD 키 입력이다. StartCooking/Soup 성공, 조개 7→4, 재진입 후 4 유지. Plate/Grill 성공 후 운반 HUD·음식 배지·1번 식탁 안내 표시. Use/Table 성공, 40G 지급(108→148), 손은 비고 저장 CONFIRMED day=5 coins=148. 게임 콜백 직접 호출이나 저장 주입으로 대체하지 않았다.
- 검사: 공식 hash-guarded Lua patch와 read-back 일치, 수정된 Lua syntax isValid=true. 격리 서버 회귀 40 passed/0 failed(기존 37+보관→수프→서빙·저장 복원·손이 찬 담기 진입 3개). MCP로 읽은 실제 클라이언트에 테스트 더블을 연결한 별도 검사 10 passed/0 failed(시작 조건·예약분·집기 응답·실패 유지·표시·칼끝 좌표). 격리 검사는 실제 입력 검증과 구분한다. 최종 Console Error 0.
- 제한: 자동 드래그는 Press와 Release가 모두 x=.899646..., y=.250502로 전달되고 중간 이동 samples=0이었다. 그러므로 연속 물리 드래그의 칼 추종을 자동 검증 완료로 보고하지 않는다. 수정된 손질 화면을 열어 사용자 확인을 요청했다. 수프 세척/젓기/나눠담기 전체와 모바일 실기기 재검증은 이번 수정 범위에서 수행하지 않았다.
- 변경: CRGameplayClient.lua, CRCampingSession.lua, CRCampingTests.lua, CampingRestaurant.unity, 본 문서. 근거: Codex outputs/cooking-input-fix 및 work/cook3-client-refine-patch.json, cook3-bind-after.json, cook3-final-runtime.json, cook3-client-tests.txt, cut2-test-sources.json.

### USE-021 추가 수정 — 칼 표시와 절단 입력의 수명 분리 (2026-10-29)

- 사용자 확인에서 이전 칼끝 수정 후에도 어긋난다고 보고됐다. 앞선 좌표 계산 검사만으로 연속 드래그 해결을 확정하지 않는다.
- source-observed: 기존 OnPointer는 얇은 손질 판정 영역 밖의 Press를 반환하여 칼 이미지 손잡이/도마에서 누르면 표시가 갱신되지 않았다. Release 후에는 pointerId가 nil이 되어 칼이 마지막 입력 위치 대신 현재 줄 시작점으로 되돌아갔다.
- 수정: CRGameplayClient에 표시 전용 cutPreviewId/cutPreviewTask를 두고 판정 영역 검사 전에 Panel 범위의 실제 Touch 입력을 추적한다. 마지막 위치를 Release 후에도 유지한다. 다른 손가락은 무시하며 패널 닫기/작업 변경 때 상태를 해제한다. 판정 영역 밖 입력은 칼 표시만 갱신하고 서버 Pointer 명령은 보내지 않는다. 기존 절단 시작·점수·재료·완료 규칙은 그대로다.
- editor-observed: 실행 중 칼/표시점 모두 CR_Panel의 직접 자식, 중앙 앵커/피벗, scale=(1,1,1), layout driver 없음. 서버/클라이언트 양쪽 UI 후보를 읽어 런타임 크기 260x260인 칼 표시를 구분했다. 커서 템플릿은 공식 소스로 SetIcon(9,8)을 확인했으나 변경하지 않았다. 새로운 위치·커서 API를 임의 사용하지 않았다.
- runtime-observed: 실제 CUA 클릭 (1010,518), (1120,650), (794,583)과 CUA drag 최종점 (970,660)에서 칼끝/표시점이 요청 위치에 남는 것을 화면으로 확인했다. 두 번째/드래그 최종점은 기존 절단 영역 밖이며 줄은 1/3 유지. 시작점 실제 Press는 서버 down=true, Release는 down=false, 줄 1을 유지했다. 호출로 게임 콜백을 흉내내지 않았다.
- 검증: 공식 hash-guarded patch/read-back 일치, syntax isValid=true, 기존 Expose 37개 상대 순서 그대로. 실제 소스의 UI 테스트 더블 검사 13 passed/0 failed: 기존 10개와 영역 밖 표시·Release 위치 유지/다중 포인터·취소 정리 추가. Console Error 0. 저장 5일/148G 확인.
- 범위/제한: 이번 변경 파일은 CRGameplayClient.lua와 본 기록이다. Scene/서버 규칙/보상/레시피 변경 없음. 자동 도구의 중간 드래그 이벤트 누락은 여전하므로 위 화면 확인은 클릭·최종점 기준이다. 수정본의 연속 물리 드래그는 사용자 응답 대기다. 수정 손질 화면을 열어두었다.
- 근거: work/knife4-inspect.json, knife4-layouts.json, knife4-client-patch.json, knife4-client-tests.txt, knife4-final-runtime.json, outputs/cooking-input-fix/knife4-*.png 및 knife4-report.txt.


### USE-022 — 사용자 요청에 따른 저장 초기화 (2026-10-29)

- 요청: 저장 데이터까지 리셋하여 처음부터 재시험. 현재 인증 사용자 cr_solo_v2/owner_ 저장만 초기화했으며 계정/다른 프로젝트 데이터는 수정하지 않았다.
- 처리: 기존 GetAsync/SetAsync와 세션 Initialize/Export/Restore를 재사용했다. 원래 payload를 같은 저장소의 bak1029_01_ 사용자 키에 먼저 보관하고 성공 응답을 확인한 뒤 새 1일차 상태를 저장했다. 중복 실행 방지 토큰을 사용했다. 새로운 엔진 API 또는 Unity C# 코드를 추가하지 않았다.
- 실행 관측: BACKUP_CONFIRMED, INITIALIZED day=1 period=Day coins=0 bag=0,0,0 bin=0,0,0 tables=1 affinity=0 orders=0 remaining=5,9,5, CRCAMP_SAVE CONFIRMED day=1 coins=0을 확인했다. 초기화 확인 직후 사용자가 새 테스트를 시작하여 화면 가방에 생선5/조개9/허브3이 표시됐으며 이 새로운 진행은 다시 초기화하지 않았다.
- 정리: 임시 서버 코드만 공식 hash-guarded patch로 제거했다. CRGameplayServer.lua가 적용 전 해시 6b49088229f0bd03280b986ea7a2e3e48ea96e0183cd96fa14150c97cc475929와 정확히 일치하며 syntax isValid=true. 클라이언트/게임 규칙/에셋은 변경하지 않았다.
- 재실행: useLastUgc=false로 정상 원본 서버를 실행하고 SESSION_READY restored=true ok=true, Console Error 0을 확인했다. 새로 진행하는 손질3/3 및 굽기 화면을 관측했다. 재실행 후 저장 CONFIRMED day=1 coins=0도 화면 Console 상태 표시에서 확인했다. 게임은 실행 상태로 유지했다.
- 근거: Codex work/reset5-read.json, reset5-patch.json, reset5-cleanup.json, reset5-verify.json 및 outputs/save-reset/report.txt, restored-playing.png. 초기화 직후 로그는 이 작업의 공식 MCP 도구 응답으로 관측했으며 reset5-verify.json은 재실행 뒤 마지막 조회 결과다.


### USE-023 — 조개 수프 나눠 담기·국자 좌표 수정 (2026-10-29)

- source/runtime-observed 원인: 기존 국자 잡기는 정규화 (.18,.7)의 작은 영역이었지만 표시에는 (+.06,-.08), 캡처 이미지 여백, -25도 회전이 추가되어 실제 둥근 부분은 해당 영역에서 벗어났다. 실제 화면의 국자 중심은 약 (902,536), 판정 시작은 (819,472)였다. 그릇 캡처의 입구도 RawImage 중심보다 위에 있어 보이는 입구와 서버의 작은 놓기 범위가 어긋났다.
- 수정: 기존 Spoon/Bowl 캡처를 재사용하고 캡처 내부의 둥근 국자 머리/그릇 입구를 기준점으로 삼았다. 국자 머리를 Panel.ScreenToLocalPoint 원본 위치에 정렬하고 임의 보정·클램프·흔들림을 제거했다. 세척·젓기 화면의 국자도 같은 기준을 쓴다. 흰 십자가 실제 잡기/놓기 기준이며 기존 UIEntity/RawImage로 표시한다. 카메라 전환 또는 새 외부 이미지 생성은 없다.
- 입력: 국자 머리와 손잡이를 잡을 수 있고 이동 중 다른 포인터를 무시한다. 눈에 보이는 세 그릇 입구를 구분하여 기존 서버 Pointer의 시작/Release 좌표로 전달한다. 밖에 놓으면 수프를 소비하지 않고 국자는 솥으로 돌아간다. 서버가 한 번의 유효 Release에 0.25를 배분하며 UI는 수량/품질/음식을 생성하지 않는다. 한 배치 3인분과 분배 점수 계산은 기존 규칙을 유지한다.
- 중단: CRCampingSession.release에서 ladle/dragItem을 해제하여 취소·거리 이탈·저장 복원 후 오래된 잡기 상태가 남지 않게 했다. 이미 담은 양, 남은 수프, 재료 사용 내역은 그대로 보존한다. 클라이언트도 패널 종료/새 작업/단계 전환 때 국자 표시·반환 상태를 정리한다.
- 검증: 공식 MCP hash-guarded patch/read-back 일치. 수정된 Lua 3개 syntax isValid=true. CRGameplayClient 분석기 진단 목록은 경고/힌트 개수 제한으로 truncated=true지만 전체 오류 여부를 나타내는 isValid=true/status=success다. 기존 Expose 37개의 내용·순서 유지. 실제 MCP 소스의 격리 서버 검사 41 passed/0 failed, 입력/표시 테스트 더블 검사 23 passed/0 failed. 첫 실행은 이전 scratch runner가 cjson을 로드하지 않아 JSON 관련 5개가 환경 오류로 실패했고, 프로젝트의 cjson 로딩 지원 runner로 실행해 모두 통과했다.
- runtime-observed: 실제 WASD/마우스로 수프 작업 재진입, 남은 수프3.00/그릇0.00 상태 복원, 새 국자 머리와 십자 위치, 새 그릇 입구 배치를 확인했다. Console Error 0, 저장 1일차/46G 유지. 자동 CUA drag는 끝점만 전달되어 실제 연속 누른 이동/담기 성공을 아직 검증하지 못했다. 사용자에게 수정된 화면에서 실제 드래그 확인을 요청했으며 게임 실행을 유지한다. 테스트 콜백 직접 호출을 실제 입력 검증으로 보고하지 않는다.
- 변경 파일: CRGameplayClient.lua, CRCampingSession.lua, CRCampingTests.lua, 이 기록. Scene/기존 제공 소스/재료·보상 데이터는 변경하지 않았다.
- 근거: Codex work/soup6-read.json, soup6-inspect.json, soup6-client-patch.json, soup6-session-patch.json, soup6-tests-patch.json, soup6-runtime.json, cut2-test-sources.json 및 outputs/soup-portion-fix.


- 최종 실제 입력 확인 (2026-10-29): 사용자가 “커서가 맞고 0.25 담김”을 확인했다. 공식 실행 로그에서도 실제 연속 입력 samples=16~55 및 bowl=1/2/3을 확인했고, 서버 FinishStage/Soup true nil까지 성공했다. 실제 게임 화면은 완성 요리 집기 단계이며 Console Error 0, 저장 CONFIRMED day=1 coins=46이다. 앞서 남긴 실제 드래그 사용자 확인 대기 상태를 확인 완료로 갱신한다. 자동 콜백이나 상태 주입 없이 사용자가 직접 플레이한 결과다. 이번에 수프 집기·서빙은 추가 조작하지 않았다. 사용자가 열어 둔 데이터 창을 포함하여 현재 UI를 그대로 유지했다. 근거: outputs/soup-portion-fix/soup6-runtime.json, physical-mouse-confirmed.png.


### USE-024 — ZIP 10/11/12/16/17/18 기반 조리 UI 교체 (2026-10-29)

- 요청/범위: 사용자가 지정한 ZIP의 원본 6장을 직접 편집 참조로 사용했다. 이미지 생성 도구로 HUD/가이드/움직일 도구를 제거한 배경 6개와 투명 도구·음식 6개를 생성했다. 원본과 유사한 별도 장면을 새로 설계하지 않고 도마·팬·쟁반/접시·세척 물통·솥·세 그릇 구도를 유지했다. 생성 편집 결과이므로 원본 PNG의 무변형 직접 표시와 구분한다.
- 리소스 구분: UI/ReferenceCooking의 cut_bg, grill_bg, plate_bg, wash_bg, stir_bg, portion_bg, knife, grilled_fish, spatula, brush, ladle, soup_fill의 _v1.png 총12개는 사용자 레퍼런스에서 파생한 생성 아트다. 재미스미스 제공 원본 리소스로 계산하지 않는다. 공식 Palette Custom 폴더를 생성했다. 외부 생성 PNG 전용 가져오기 MCP가 없어 해당 폴더에 파일을 그대로 복사한 뒤 Palette에 12개가 등록된 것을 확인했다. AssetBox import는 카탈로그용이므로 임의 API로 대체하지 않았다.
- 제공 기능 재사용: 공식 UIEntity/RawImage/Text, 기존 한글 폰트, InputService.OnActionPosition, RectTransform.ScreenToLocalPoint 및 기존 CallServer Pointer 경로를 사용한다. 공식 UI/Component 도구로 CR_Panel에 참조용 RawImage 12개를 만들고 모두 raycastTarget=false로 지정했다. Lua는 시작 시 텍스처를 캐시하고 참조용 오브젝트를 숨긴 뒤 기존 표시 레이어에 그린다. 기존 Expose 37개 내용·순서를 유지한다. 매 프레임 캡처 생성 호출을 제거했다. 카메라 이동이나 일반 Unity C# API를 추가하지 않았다.
- 입력/표시: 10의 세로 칼집 가이드를 기존 절단 점수 좌표로 변환하고 칼끝을 원본 패널 입력 위치에 맞춘다. 16은 세 조개의 여섯 오염 영역과 솔을 실제 세척 진행에 연결한다. 17은 솥의 화면 타원을 원형 젓기 규칙으로 변환한다. 12의 생선·허브는 잡은 위치를 보존해 실제 접시 영역에 놓는다. 18의 국자 머리/손잡이와 세 그릇 입구를 새 이미지 기준으로 연결한다. 중복 Release, 다른 포인터, 빈 솥, 바깥 놓기, 취소 정리를 유지한다. 완료 수프는 실제 남은 인분만큼 표시한다. 준비/완료 화면도 같은 배경을 유지하며 닫기/기본 메뉴 겹침을 수정했다.
- 권위/저장: CRGameplayServer, CRCampingSession, CRCookingRules는 작업 전 소스와 동일함을 공식 read-back으로 확인했다. 재료·점수·서빙·보상·저장 규칙을 UI에 복제하지 않는다. 검증 중 실제 정상 시작으로 재료를 사용했으며 저장 초기화나 상태 주입은 수행하지 않았다.
- 검사: 공식 hash-guarded patch/read-back 일치, syntax isValid=true/error 없음(경고 목록 truncated=true). 실제 클라이언트 소스의 격리 입력/표시 검사24 passed/0 failed, 기존 CRCampingTests 서버 회귀41 passed/0 failed. 격리 검사는 실제 마우스 검증과 구분한다.
- 실제 실행: 키보드/마우스로 보관·밤 영업·손질 시작/취소·완성 수프 집기/임시 보관·새 수프 시작·세척 완료·나눠 담기 진입을 확인했다. 10/16/18의 화면 표시를 시각 확인했다. 최종 useLastUgc=false 재실행에서 restored=true ok=true, Console Error0. 수프 작업 재진입 시 2일차/183G, 남은2.25/각그릇0.25 상태 표시와 저장 CONFIRMED를 확인했다. 게임은 18 화면에 열어두었다.
- 제한: 이번 자동 드래그는 중간 이동 samples=0으로 전달됐다. 새 배치의 전체 연속 물리 마우스 플레이, 11/12/17의 실제 실행 시각 확인, 모바일 실기기 검증은 미완료다. 콜백 테스트를 실제 입력 성공으로 보고하지 않는다.
- 변경: CRGameplayClient.lua, CampingRestaurant.unity, UI/ReferenceCooking/ 및 에디터 메타, 본 문서. 근거: Codex outputs/cooking-reference-ui/report.txt, cut-live.png, wash-live.png, portion-final-live.png, asset-sources.json, generation-prompts.json, work/cookart7-ui.json, cookart7-final-ui-patch.json, cookart7-final-verify.json, cookart7-client-tests.txt.


### USE-025 — 생선 굽기 뒤집개 드래그 조작 (2026-10-29)

- 사용자 요청: 뒤집기 버튼 대신 뒤집개를 이용해 직접 뒤집는다. 기존 CR_CloseTool/CR_CookSpatula RawImage와 USE-024의 spatula_v1.png를 재사용하며 새로운 Scene 객체·아트·Expose를 추가하지 않았다.
- 제공 기능 조합: 기존 InputService.OnActionPosition의 Touch Press/Drag/Release, RectTransform.ScreenToLocalPoint, UIEntity 위치/크기와 RawImage 표시를 조합했다. 뒤집개의 머리/손잡이 영역에서 잡은 지점을 보존하며 실제 패널 좌표로 이동한다. 생선 아래 진입→위로 들어 올리기→Release를 구분하고 한 제스처에 한 번만 요청한다. 삽입 시 안내/생선 들어 올리기, 실패 시 뒤집개 복귀, 서버 면 변경 시 기존 뒤집기 애니메이션을 연결했다. API 추가나 Unity C# 호출 없음. 이미지 자체는 사용자 ZIP 기반 생성 아트로 제공 원본 실적이 아니다.
- source-observed 변경: CRGameplayClient의 Grill 보조 버튼 표시와 버튼 기반 Alternate 요청을 제거했다. 굽기는 p.workId/taskId를 점유하지 않는 기존 구조이므로 modal=Grill의 stationFood를 대상으로 별도 입력 분기를 뒀다. 배경 클릭·정지 터치·삽입 없는 위쪽 드래그·짧은 들어 올리기·바깥 Release·두 번째 포인터·취소/다른 생선/면 변경·응답 대기 중 반복 입력을 차단한다. '불에서 내리기' 버튼, 익힘/점수 계산, 카메라 고정은 유지한다.
- 서버 연결: Client send('Alternate','Grill',{workId,expectedFace}) → this.scriptObject:CallServer(this.Server,'Command',json.encode(c)) → CRGameplayServer의 __SERVER_CALL__(this,sg.Type.string)/Command(payload) → 인증된 callerPlayer와 session.Command(owner,c) → CRCampingSession의 기존 Alternate/Grill 처리. 기존 명령 ledger/거리/단계 검사를 재사용하고 전달된 workId/expectedFace가 현재 생선과 다르면 거절한다. 다른 작업 중/손이 찬 경우도 거절한다. UI는 면/열/점수/재료를 확정하지 않는다.
- 검사: 세 Lua 파일 공식 content-hash-guarded patch, 적용 patch 수/read-back 원문·해시 일치, syntax isValid=true. 기존 Expose 37개 내용·순서 유지. 클라이언트 격리 입력·표시34 passed/0 failed(기존24+신규10), CRCampingTests 서버 회귀44 passed/0 failed(기존41+신규3). 새 서버 검사는 유효 뒤집기·동일 명령 재전송·새 ID의 오래된 면 요청·잘못된 생선·거리·완료 단계·가열/저장 복원을 포함한다. 테스트 더블/순수 규칙 검사이며 실제 마우스와 구분한다.
- runtime-observed: 공식 useLastUgc=false Test Play로 최종본 로딩, SESSION_READY restored=true ok=true, 현재 Console Error0을 확인했다. 화면은 기존 2일차/291G와 남은 수프 주문을 복원했다. 저장 변경/초기화·재료 소모 없이 확인한 뒤 이 작업에서 시작한 Play만 종료했다.
- 미확인: 현재 저장에 굽는 생선이 없어 신규 드래그의 실제 뒤집기 성공은 관측하지 못했다. 이전 자동 CUA 도구의 연속 Drag 누락도 있으므로 물리 마우스·모바일 터치 검증 완료로 보고하지 않는다.
- 변경: CRGameplayClient.lua, CRCampingSession.lua, CRCampingTests.lua, 본 문서. Scene/이미지/CRCookingRules 변경 없음. 근거: Codex outputs/spatula-flip/report.txt, work/flip8-read.json, flip8-apply.json, flip8-client-tests.txt, flip8-verify.json, cut2-test-sources.json.

### USE-026 — 같은 지점 소품을 복제해 재료별 야생 채집 지점 2~3곳 구성 (2026-11-01)

- 결정: 16번 0.6·17번 5.7(야생 채집 지점을 재료당 2~3곳으로 분할).
- 재사용한 것: USE-007의 Fish Mackerel(재미스미스 제공), 기존 Prefab 인스턴스 Rock_Flat_Moss·Grass_BroadLeaf_S(출처 미확정, USE-007 구분 유지)를 `gameframework.duplicate_entity`로 복제했다. 새 에셋 가져오기는 없다. `CR_Camp` 아래 `Fish_Mackerel(Clone)` 1개, `Rock_Flat_Moss(Clone)` 2개, `Grass_BroadLeaf_S(Clone)` 2개.
- 활용: 기존처럼 모델 자체가 채집 지점의 위치 표지이자 남은 재고 표시다. 조개밭·덤불은 비면 숨겨져 "오늘은 다 캤다"를 알려 주고, 얕은 물(생선)은 보이지 않는 위치 표지로 둔다. 제공 ScriptObject Expose(`__EX_VARIABLE__.worldEntity`)에 서버 앵커 5개와 클라이언트 표시 5개를 연결해 위치·표시를 Inspector에서 바꿀 수 있게 했다.
- 자체 코드: 지점 키/재료 분리, 지점별 수량 배분, 자동 닫힘, 이전 저장 이관, 남은 수량 이름(`CRCookingRules`·`CRCampingSession`·`CRGameplayServer`·`CRGameplayClient`).
- 검증: editor-observed 복제·위치·Expose 연결 read-back, Scene 저장 `isDirty=false`. 격리 테스트 56 passed/0 failed. runtime-observed 에디터 Play에서 `SESSION_READY restored=true ok=true`, `Use/Herb1~3·Clam1~3·Fish1 true`, Console Error 0건, 사용자 수동 확인.
- 미확인: 복제 오브젝트 이름은 `(Clone)` 그대로다(이름 변경 MCP 도구 미사용). 모바일 실기기·2인 접속에서의 지점 동시 점유는 확인하지 않았다(지점 점유는 지점별 `operator`로 분리되어 있고 테스트는 1인 빌드 기준).

### USE-027 — 굽기 1-A: 튕겨 뒤집기·탄 음식 거부·패널 밖 경고 칩 (2026-11-01)

- 결정: 16번 0.6·6.3·6.4, 17번 3.2(굽기)·3.4(패널 밖 알림). USE-025의 두 단계 뒤집개 드래그를 대체한다.
- 재사용한 제공 기능: `InputService.OnActionPosition`의 Touch Press/Drag/Release와 `RectTransform.ScreenToLocalPoint`로 생선 위 위쪽 스와이프(0.6초 안 110px 이상, 세로 우세)를 판정한다. 화면 고정 UI 영역(AnchoredCanvas, 패널보다 위에 그려짐 [docs-confirmed])에 있는 기존 `CR_ActionNotice`(USE-021에서 공식 도구로 만든 Image+TMP)를 경고하는 동안 화면 위 가운데로 옮겨 쓰고, UIEntity `anchoredPosition`/`sizeDelta` 런타임 쓰기 [docs-confirmed]로 0.8Hz 크기 펄스를 준다. TMP 리치 텍스트 `<color>`로 익힘 단계를 색으로 표시한다. 기존 FlowSecondary 버튼을 탭 뒤집기 대체 입력으로 다시 쓴다. 새 Scene 객체·에셋·Expose 없음.
- 후보로만 검토: 제공 `UI_HudWarningTop`(AnchoredCanvas 경고 + VTween)은 시간제 표시·Hide 없음·연속 호출 시 이전 닫기 작업 간섭 문서 기록 때문에 "익힘 90 이상 동안 유지" 경고에 맞지 않아 도입하지 않았다. `VTween`, `TargetTracker`/`WorldCanvas` 석쇠 위 링은 1-E 후보.
- 자체 코드: 가열 12/초와 60/85/90/100 기준값(`CRCookingRules.Config`, `HeatScore`, `GrillVerdict`), 품질 소수 유지, 젓기 같은 서버 시각 입력 무시, `FinishCooking`의 BURNT_FOOD/UNDERCOOKED 거부(`CRCampingSession`), 굽기 패널 단어·색 표시·튕겨 뒤집기·폐기 유도·경고 칩(`CRGameplayClient`).
- 검증: 격리 테스트 59 passed/0 failed(tolua Lua 5.3, MCP contentHash 일치). 수정 Lua 4개 `lua.check_syntax` success. runtime-observed: server_with_client Play Test 진입, `[CRCAMP_UI] READY`, Console Error 0건.
- 사용자 수동 확인: 에디터 Play에서 굽기 흐름(튕겨 뒤집기·경고·폐기 포함)을 사용자가 직접 확인해 정상이라고 답했다(2026-11-01). 확인 후 Console Error 0건, 이 작업에서 시작한 Play를 종료했다.
- 미확인: 모바일 실기기 터치에서 Drag 전달.

### USE-028 — 생선 손질 1-B: 칼 놓기·배 스와이프·가시 탭 (2026-11-01)

- 결정: 16번 0.6·6.3 손질 행, 17번 3.2(손질)·3.4(탭 대체 입력). USE-020의 선 따라 긋기 입력 변환(cutArea·cutCoordinates)을 대체한다.
- 재사용한 제공 기능: `InputService.OnActionPosition`의 Touch Press/Drag/Release와 `RectTransform.ScreenToLocalPoint`로 패널 작업 영역(860×420) 정규화 좌표를 만들어 서버에 보낸다. UIEntity `anchoredPosition`/`sizeDelta`/`localEulerAngles` 런타임 쓰기로 기존 `CR_CutLine1`(머리 세로선·배 가로선)과 `CR_CutLine2·3`(가시 2개)을 옮겨 쓴다. 새 Scene 객체·에셋·Expose 없음.
- 재사용한 기존 프로젝트 자산(제공 원본 실적 아님): 칼 `CR_CookKnife`(ReferenceCooking/knife_v1), 반짝임 `CR_FxSpark`(cr_cooking_fx_atlas, 자체 아트), Chop 소리(`HF_Chop.wav`, 기존 프로젝트 음원). 핀셋 아트가 없어 채집용 작살 그림 `CR_RefSpear`(ReferenceFarming 자체 아트)를 72×215로 줄여 끝이 손가락을 따라오게 대체했다. 핀셋 전용 그림은 후속.
- 자체 코드: `CRCookingRules.Config.cut`·`NewCut`·`Cut`·`CutScore`(세 컷 판정, 허용 폭 [가설]), `CRCampingSession`(Pointer Cut 단계, 중단 시 진행 중 획만 버림, 이전 선 긋기 저장 복원 시 머리 컷부터 다시), `CRGameplayServer` `[CR_CUT]` 로그 항목, `CRGameplayClient` 손질 패널(컷별 안내·칼/핀셋 표시·판정마다 Chop·60점 이상 반짝임·짧은 느낌 문구).
- 검증: 격리 테스트 61 passed/0 failed(tolua Lua 5.3, MCP contentHash 일치). 수정 Lua 5개 `lua.check_syntax` success. runtime-observed: server_with_client Play Test 진입, 이전 저장 복원 `SESSION_READY restored=true ok=true`, `[CRCAMP_UI] READY`, Console Error·Warning 0건.
- 미확인: 손가락(마우스) 손질 흐름 사용자 확인, 컷 표시 위치가 도마 그림과 맞는지 화면 확인, 모바일 실기기 터치 Drag 전달, 컷마다 다른 도마 소리(현재 같은 Chop).

### USE-029 — 처음부터 버튼과 밤 채집 (2026-11-01)

- 요청: 사용자가 1일차부터 다시 할 수 있는 리셋 버튼과 밤 채집을 요청했다(16번 5.5).
- 재사용한 제공 기능: Editor MCP `create_ui_control`(button)로 AnchoredCanvas에 `CR_Reset`(120×54, (380,290), 저장 버튼 왼쪽)을 만들고 기존 `CR_Save`와 같은 Katuri_Merged 글꼴·크기로 "처음부터"를 넣었다. 확인 창은 기존 패널·FlowPrimary/FlowSecondary를 다시 쓴다. 클라이언트 Expose `ResetButton`(`__EX_VARIABLE__.component.button()`, 기존 41개 뒤에 추가)으로 연결한다. 세션 재생성은 기존 서버 `initialize`·`requestSave`·`SaveOwnRestaurant` 경로를 그대로 쓴다.
- 자체 코드: `CRGameplayServer` Reset 명령(sessionId·epoch 확인, 저장 중이면 SAVE_BUSY, 실패 시 이전 세션 복구), `CRGameplayClient` 버튼·확인 창, `CRCampingSession` 채집 허용 시간(Closed만 차단).
- 검증: 격리 테스트 62 passed/0 failed. 수정 Lua `lua.check_syntax` success. Scene 저장 `isDirty=false`.
- Expose: 패치 직후에는 키가 보이지 않았고, 사용자가 Unity 에디터 창을 클릭(포커스)한 뒤 `ResetButton`이 기존 41개 뒤에 나타나 `CR_Reset` Button을 연결했다(기존 순서 유지 확인). Scene 저장 `isDirty=false`.
- runtime-observed: Play에서 사용자가 리셋 → `[CRCAMP] RESET day=1 balance=0 previousDay=8 previousBalance=733`, `SESSION_READY restored=false ok=true balance=0 ledgerDay=1`, 장부 `UPDATE_CONFIRMED cr_restaurant_v1`, `CRCAMP_SAVE CONFIRMED day=1 balance=0`, 이어서 `Use/Herb1 true`. Console Error·Warning 0건.
- 미확인: 밤 영업 중 채집의 실제 Play 실행(격리 테스트로만 확인), 모바일 실기기.

### USE-030 — 조개탕 1-C: 씻기 한 획·끓어오름 3회·거품 경고 (2026-11-01)

- 결정: 16번 0.6·6.3 젓기 행, 17번 3.2(씻기·젓기)·3.4(패널 밖 알림 칩). USE-027의 경고 칩과 USE-028의 작업 영역 좌표를 이어 쓴다.
- 재사용한 제공 기능: `InputService.OnActionPosition`의 Touch Press/Drag/Release와 `RectTransform.ScreenToLocalPoint`(씻기는 손질과 같은 860×420 작업 영역 정규화, 젓기는 기존 솥 타원 좌표). UIEntity `anchoredPosition`/`sizeDelta`/`localEulerAngles` 런타임 쓰기로 기존 `CR_Dirt1~6`(남은 얼룩 0.8Hz 반짝임), `CR_StirRing`(거품 동안 붉은 기·크기 숨쉬기), `CR_FxSteam1·2`(거품 동안 솥 위로 오르는 김)를 움직인다. AnchoredCanvas의 기존 `CR_ActionNotice`(USE-021/027)를 수프 거품 경고에도 쓰고, 생선 경고와 겹치면 TMP 두 줄로 한 칩에 보여 준다. 새 Scene 객체·에셋·Expose 없음.
- 재사용한 기존 프로젝트 자산(제공 원본 실적 아님): 솔 `CR_CookBrush`, 얼룩 `CR_RefSand`(ReferenceFarming 자체 아트), 김 `CR_FxSteam`(cr_cooking_fx_atlas 자체 아트), 거품 신호 `HF_Boil.wav`(기존 프로젝트 음원 — 전에는 저을 때 1.7초마다, 이제 거품이 오를 때 한 번).
- 자체 코드: `CRCookingRules.Config.dirt`(세척 그림 표시 자리로 이동)·`Config.wash`·`Wash`·`WashScore`, `Config.soup`·`NewSoup`·`SoupTick`·`Stir`·`StirScore`(이전 `stirSeconds`·`stirMin`·`stirMax` 제거), `CRCampingSession`(Tick items 순회의 냄비 끓음, `soupDone`, FinishStage(Wash) 제거, 중단 시 씻기 획 버림·젓기 기준점만 지움, 이전 저장 Soup/Wash 복원), `CRGameplayClient`(씻기 좌표·반짝임·마치기 버튼 제거, 젓기 단계 문구·회차 결과·김, 거품 Boil 소리, 경고 칩 두 줄, 솥 상호작용 이름).
- 검증: 격리 테스트 69 passed/0 failed(tolua Lua 5.3, MCP contentHash 일치). 수정 Lua 4개 `lua.check_syntax` success. runtime-observed: Play 진입, 이전 저장 복원 `SESSION_READY restored=true ok=true`, `[CRCAMP_UI] READY`, Console Error·Warning 0건.
- 미확인: 손가락(마우스) 씻기·젓기 흐름과 김·경고 칩 화면 위치의 사용자 확인, 모바일 실기기 터치, 뽀득·거품 전용 소리(없음), 뚜껑 들썩임(그림 없음).

### USE-031 — 채집 1-D: 조개 기포 탭·길게 쓸기·조개 탭, 허브 잎 탭 (2026-11-01)

- 결정: 17번 3.2 조개·허브 추천안, 3.4(큰 터치 영역·탭 대체), 5.7 지점 구조 유지. 허브 탭 전환은 17번 6절 미결정이었으나 사용자가 1단계 범위로 지정했다. 작살은 바꾸지 않았다.
- 재사용한 제공 기능: `InputService.OnActionPosition`의 Touch Press/Drag/Release(조개는 패널 작업 영역 정규화 좌표를 그대로, 허브는 회전한 잎 그림 판정 뒤 잎 중심 좌표를 보냄). UIEntity `anchoredPosition`/`sizeDelta`/`localEulerAngles` 런타임 쓰기로 기존 `CR_RefClam`(퐁 튀어나옴·살짝 가라앉음·바구니로 날아감), `CR_RefSandCover`(쓸어 낸 만큼 줄어듦), `CR_PointerMark`(기포 펄스·손바닥), `CR_Leaf1~4`(어린잎 흔들림), `CR_HerbHeld`(누른 잎이 제자리에서 커졌다가 바구니로)를 움직인다. 새 Scene 객체·에셋·Expose 없음.
- 재사용한 기존 프로젝트 자산(제공 원본 실적 아님): ReferenceFarming 자체 아트(조개·모래·바구니), 허브 이미지 생성 아트(USE-018), 조개가 튀어나올 때 기존 `Chop` 소리를 작게(전용 "퐁" 소리 없음).
- 자체 코드: `CRCookingRules.Config.clam`·`NewClam`·`Clam`·`NormalizeClam`, `CRCampingSession`(허브 탭 판정, 조개 규칙 연결, `normalizeFarm`으로 중단·이전 저장의 4회 왕복·잎 드래그 상태 변환), `CRGameplayClient`(바구니 드래그 제거, 조개 단계별 표시·문구, 어린잎 흔들림·"아직" 문구).
- 검증: 격리 테스트 71 passed/0 failed(tolua Lua 5.3, MCP contentHash 일치). 수정 Lua 4개 `lua.check_syntax` success. runtime-observed: Play 진입, 이전 저장 복원 `SESSION_READY restored=true ok=true`, Console Error·Warning 0건.
- 미확인: 손가락(마우스)으로 조개·허브 채집 흐름과 실제 소요 시간(목표 조개 3~4초·허브 2~3초)의 사용자 확인, 모바일 실기기 터치.

### USE-032 — 패널 전환 UX 1-E: 즉시 열기·닫기, 버튼 재배치, 알림 칩 2개, 판매 결과 칩 (2026-11-01)

- 결정: 17번 3.4 패널 전환 UX 규칙, 조리 검토의 "판매마다 결과 창이 이동을 막음" 지적(사용자가 2.5초 칩으로 결정).
- 재사용한 제공 기능: UIService AnchoredCanvas의 기존 UI 엔티티 위치·크기를 Lua에서 갱신(`anchoredPosition`·`sizeDelta`, 17번 8.1 docs-confirmed) — 나가기 `CR_Cancel`·폐기 `CR_Discard`·`CR_FlowPrimary/Secondary`·`CR_Alternate`를 Scene 변경 없이 재배치. 1-A의 `CR_ActionNotice`(USE-027) 칩을 최대 2행 알림 칩(TMP 리치 텍스트 색·모양 글리프)으로 확장. `InputService.OnActionPosition` 처리 앞에 로컬 닫힘 검사만 추가.
- 후보로만 검토: `VTween`(전환 연출) — 3.4의 전환 연출 250ms 이하는 지금처럼 즉시 표시로 충족해 도입하지 않음(Scene 컴포넌트 추가 필요). `UI_HudWarningTop` — 상시 경고·2개 동시 표시와 맞지 않아 계속 후보(USE-027과 같은 이유). 두 번째 칩용 엔티티 복제와 남은 시간 링 이미지 — 승인·자원이 필요해 미도입, 숫자 초로 대신.
- 자체 코드: `CRGameplayClient` dirty 렌더·입력 잠금 0.15초·`Opening` 대기 패널·로컬 닫힘(`closedTask`)·"이어서 할 수 있어요" 1초·명령별 in-flight 중복 차단·칩 정렬(긴급도→남은 시간)과 굽기·끓어오름·손님 대기(자리)·동료 신호(자리)·판매 결과 원천.
- 검증: 수정 Lua 1개(contentHash c45cf669…) `lua.check_syntax` success(기존 타입 경고만). 격리 테스트 71 passed/0 failed(서버 규칙 파일 해시 동일). runtime-observed: Play 진입 `[CRCAMP_UI] READY`, Console Error·Warning 0건.
- 사용자 수동 확인: 에디터 Play에서 패널 열기·닫기와 알림 칩을 사용자가 직접 확인해 정상이라고 답했다(2026-11-01). 확인 후 Console Error 0건, TMP 글리프 누락 경고 없음(Unity 내부 할당 수명 Warning만).
- 미확인: 판매 칩이 실제 판매 때 뜨는 장면의 별도 확인, 실기기 dp 환산·노치 안전 영역, 2인 네트워크 지연에서 진입·이탈 시간.

### USE-033 — Suriyun 고양이 플레이어 캐릭터 교체 (2026-11-01)

- 번호: 원격에서 USE-026으로 기록된 항목이며, 같은 날 로컬의 USE-026~032와 번호가 겹쳐 병합 때 USE-033으로 바꿨다(2026-11-01).
- 사용자 요청: 새로 추가한 Suriyun 애셋으로 플레이어 캐릭터를 교체한다. 상태는 **적용 완료 / 에디터 Test Play에서 생성·외형·대기 동작 관측 / 연속 이동·점프·모바일 미검증**이다.
- 외부 원본: `Assets/Vulcanus/MyAssets/ImportAssets/Suriyun/Pspsps/FBX/Characters/Chibi_Cat.fbx`와 `ImportAssets/Suriyun/Animations/Pspsps Animations/Character Animations/Anim_Chibi@*.fbx`. 사용자가 가져온 외부 애셋이며 ZAMMYSMITH 제공 리소스 실적에 포함하지 않는다. 원본 모델·애니메이션 파일은 수정하지 않았다.
- 제공 기능 재사용: ZAMMYSMITH의 Character, GenericFigure, FullBody FigurePart, FBX로 Figure 생성, MainPiece 연결, CharacterInputController, 시작 캐릭터 설정과 기존 `Generic_Avatar_Body` 컨트롤러를 조합했다. 캠핑장에서 플레이어가 귀여운 고양이로 보이도록 외형을 교체하며 기존 식당 소유권·행동 권한·정산 규칙을 변경하지 않는다.
- 직접 구성한 부분: 기존 Character 프리팹을 별도 복제한 `Assets/Vulcanus/MyAssets/Character/HaonUnityChan/SuriyunCatCharacter.prefab`에서 이전 UnityChanFigure를 제거하고 새 GenericFigure를 MainPiece로 연결했다. Chibi_CatAvatar, FullBody와 원본 머티리얼을 연결했다. Capsule 충돌체는 중심 `(0, 0.85, 0)`, 반지름 `0.4`, 높이 `1.7`이며 입력 컨트롤러 사용을 유지한다. Lua/C# 소스 생성·수정 없음.
- 애니메이션: `Assets/Vulcanus/MyAssets/SuriyunCat.overrideController`를 별도로 만들었다. Wait→IdleA, WalkFront/Back→Walk, WalkLeft→Walk_L, WalkRight→Walk_R, RunFront/Back→Run, RunLeft→Run_L, RunRight→Run_R, Jump→Jump를 연결했다. 후방 전용 클립은 새로 만들지 않고 해당 이동 클립을 재사용했다. Jump_Falling/Jump_Landing 등 나머지 슬롯은 기본 컨트롤러 설정을 유지한다. 각 슬롯 연결 확인과 모든 전이의 실행 검증은 구분한다.
- 적용 위치: Home의 Character 설정에서 Use Default Character를 끄고 Start Character index 0을 SuriyunCatCharacter로 지정했다. 제작용 임시 Scene Entity는 프리팹 저장 후 삭제하여 시작 시 생성되는 플레이어만 사용한다. 기존 HaonUnityChan 원본 프리팹과 사용자 작업은 보존했다. Scene 저장 diff는 tableHash 갱신 한 줄이며 배치 변경은 없다.
- 공식 근거: `zammy-docs://guide/01-editor/05-tutorials/02-custom-character-nameplate.md`, `zammy-docs://guide/01-editor/03-creator-elements/03-entity-reference/25-generic-figure.md`, `zammy-docs://guide/01-editor/03-creator-elements/08-overview/04-character-animation-model.md`. 문서와 에디터 Inspector를 대조하여 구성했다. 에디터 MCP에 전용 프리팹 저장·시작 캐릭터 지정·OverrideController 편집 도구가 없어 해당 부분은 에디터 UI로 수행했다.
- runtime-observed: 고정 별칭 zammy_editor의 라이브 계약을 확인하고 `editor.play`, `get_play_state`, `find_entity`, `get_entity_tree`, `get_component_properties`, `get_world_transform`, `console.get_logs`로 점검했다. 두 번의 Test Play에서 플레이어의 `GenericFigure > FullBody` 구조, 크림색 줄무늬 고양이 외형과 팔을 내린 대기 자세를 확인했다. 첫 실행 Animator의 Avatar는 Chibi_CatAvatar이고 warningMessage는 빈 값이었다. 최종 Console Error 0 (`66c93ab705444917a85269ac1baadff7`).
- 검증 한계: 첫 실행에서 이동 입력 후 Z=-0.093657583을 관측했지만 최종 실행의 짧은 자동 S/A 키 입력 전후에는 좌표 변화가 없었다. 따라서 이동 입력 및 걷기·달리기의 연속 재생 검증 완료로 보고하지 않는다. 점프/낙하/착지 전이, 물리 키보드의 연속 입력, 모바일 터치·성능, 모바일 2대 접속은 미검증이다. 입력 설정의 WASD 바인딩은 확인했으며 검증을 위해 입력·게임 규칙을 임의로 바꾸지 않았다.
- 저장/종료: 새 프리팹·컨트롤러·캐릭터 설정을 저장하고 이 작업에서 시작한 Play를 종료했다. 최종 `get_play_state`의 모든 플래그 false, `scene.get_dirty_state`의 CampingRestaurant isDirty=false (`b7f57c60cff241e6bc94f08a710ff7f5`). 변경은 새 프리팹/OverrideController 및 각각의 meta, Project.CharacterSetting, 에디터가 갱신한 Scene 해시·애셋 등록 메타, 본 문서다. Build/Publish 및 실기기 배포는 수행하지 않았다.

### USE-034 — 불빛 둘레 소품·구역 마커·고정 구도 3개로 레벨 1차 구성 (2026-11-01)

- 상태 / 일자: Scene 적용 확인(Editor read-back)·저장 완료, **실행 미검증** / 2026-11-01 / 18번 L-1·L-2.
- 제공 원본(AssetBox, 이번에 가져옴): `Barrier Rope`(f76547d7…, Prop_Architecture), `Board Notice`(bbb65226…, Prop_Architecture, Penguin_Theme 재질), `Floor Stone Round`(fa6e8100…, Prop_Architecture), `Stump Moss`(ab84f0a2…, Prop_Nature). 모두 `userDestinationRoot=Assets/Vulcanus/MyAssets/HealingForest/Environment/Props`로 복사(managed=false, 텍스처는 `MyAssets/Raw Resource/Textures/Models`). Barrier Rope 가져오기는 응답 시간 초과(toolCallId `e573f62ee3184e47b881eeb50f681c5b`, TimedOut)였으나 Palette read-back에서 prefab·fbx·mat·텍스처 5개가 확인되어 재시도하지 않았다. `Fence Light`는 FBX가 마을 큰 울타리(SM_Town_Fence_Big)라 캠핑 분위기에 맞지 않아 미도입.
- 제공 원본(기존 프로젝트 재사용): `Lamp_Star`(랜턴 기둥 6), `Rock_Round`(먼 조개밭 길 바위), FreeCameraController(구도 3개), GameCamera Default Blend.
- 활용 아이디어: 벽 없는 야외 식당의 "안"을 **불빛 둘레(랜턴 기둥 6 + 밧줄 3 + 돌바닥 2 + 입구 칠판)**로 보여 주고, 같은 타원을 카메라 구도 전환 구역과 16번 13.5 "식당 구역 이탈 → 입장 정지" 규칙이 공유하게 한다. 그루터기 좌석 2는 21장 휴식 자리이며, 바위는 먼 조개밭 왕복 시간을 16→약 20초로 늘리는 동선 장치다(18번 3.2). 제공 밧줄 경계·게시판을 "식당 경계와 메뉴판"으로 새 용도로 해석했다.
- 적용 위치(Scene `CampingRestaurant.unity`, 부모 `CR_Camp`): 그룹 `CR_LightRing` 아래 Lamp_Star ×6 (3.2,0,6.5)·(−9.75,0,9.1)·(−13.2,0,6.5)·(−13.2,0,−0.5)·(−1.75,0,−3.6)·(3.2,0,−0.5); Board_Notice (5,0,2.5) Y 180°; Barrier_Rope ×3 (−5,0,−4)·(−13.5,0,3) Y 90°·(−11.6,0,8.3) Y 35°; Floor_Stone_Round ×2 (−5,0.02,5)·(3.5,0.02,2.5); Stump_Moss ×2 (−8,0,3)·(−8,0,6.5); Rock_Round (6,0,−6) 크기 1.6×1.4×1.6. 구역 마커 `CR_ZoneCampInner`(위치 (−5,0,3), 크기 9.5×1×7)·`CR_ZoneCampOuter`(11×1×8.5) — 타원 반지름을 scale로 보관하는 빈 WorldObject이며 Lua에서 읽을 기준값이다. FreeCamera `CR_CloseCamera` (−5,13.1,−7.2) X 55° / `CR_OpenCamera` (6,4,−10) (15,−10,0) / `CR_RestCamera` (−11,1.6,4.5) (8,85,0), priority는 생성 기본값 30(기존 `CR_CampCamera`는 Lua가 60으로 올림). GameCamera CinemachineBrain `m_DefaultBlend.m_Time` 2 → 0.6(Style Ease In Out 유지).
- 추가 구현: 없음(Lua 미변경). 구도 전환·구역 판정 Lua(18번 L-3·L-4)는 다음 작업.
- 검증: `get_entity_tree`로 CR_LightRing 자식 15개 확인, 카메라 3개 `set_world_transform` 반환값 일치, Blend 0.6 read-back, `scene.save` saved=true·isDirty=false. Play 실행·시각 확인·모바일은 미검증이다. 소품의 정면 방향·실제 크기(밧줄 길이, 게시판 앞면)는 Editor 화면에서 조정이 필요하다.
- 외부 자원 구분: 이번 작업에 외부 에셋은 쓰지 않았다.

### USE-035 — 구도 전환 함수와 캠프 구역 판정 (L-3·L-4, 2026-11-01)

- 상태 / 일자: 클라이언트 Lua 적용, 문법 검사 통과, **에디터 Play 진입·초기 전환 runtime-observed** / 2026-11-01 / 18번 10절 L-3·L-4.
- 제공 원본: `CameraService:FindCameraController`, `CameraController.priority`(docs-confirmed, 공식 API 가이드), `PlayerService.localPlayer.character.position`(기존 소스와 같은 경로), GameCamera Default Blend(USE-034에서 0.6초). 새 리소스 없음.
- 적용 위치: `Assets/Vulcanus/MyAssets/HealingForest/Scripts/Restaurant/CRGameplayClient.lua`(Custom, ClientScriptObject `CR_CRGameplayClient` instanceId 33494). `patch_lua_script` 5건(85·242·1353~1356·1426·1448행 기준), 읽기 확인 contentHash `0f5e45b9…`, 1510행, 노출 변수 43개 순서·개수 변경 없음.
- 구현: `shotConfig`(active 60 / idle 30, 구도 4개 이름, overview=`CR_CampCamera`, camp=`CR_CloseCamera`)와 `zoneConfig`(중심 (−5,3), 안쪽 9.5×7, 바깥 11×8.5, 나갈 때 체류 0.4초, 반복 창 5초)를 Lua 상수로 두었다(18번은 Inspector 노출을 제안했으나 노출 변수 동기화 범위를 줄이기 위해 상수로 시작, Scene 마커 `CR_ZoneCampInner/Outer`와 같은 값). `applyShot(name)`은 해당 FreeCamera priority만 60, 나머지 30으로 바꾸고 패널이 열려 있으면 보류했다가 `setPanelMode(false)`에서 적용한다. `updateZone()`은 매 프레임 내 캐릭터 XZ로 타원 안/밖을 판정: 안쪽 타원 진입 즉시 캠프 구도, 바깥 타원 밖에 0.4초 머물면 전경, 띠 안은 유지, 5초 창에 2회째 교차는 보류(`deferredShot`) 뒤 창이 비면 적용. 로그 태그 `[CR_SHOT]`, `[CR_ZONE]`. OnStart의 `campCamera.priority=60` 직접 대입은 `applyShot(overview)`로 바꿨고 컨트롤러를 못 찾으면 이전 동작으로 돌아간다.
- runtime-observed(에디터 Play 1회, 12초): `[CR_SHOT] CR_CampCamera` → `[CR_ZONE] enter at 0.0,0.0` → `[CR_SHOT] CR_CloseCamera`. 클라이언트 GameCamera 위치 (−5, 13.1, −7.2)·회전 X 55°로 `CR_CloseCamera` 구도가 실제 선택됨(서버 쪽 GameCamera는 `CR_WorkCamera` 자리 그대로, 클라이언트 화면과 무관). Console Warning·Error 0건. Play 종료.
- 미검증: 캐릭터를 움직여 경계를 넘는 전경↔클로즈 왕복, 0.4초 체류·5초 억제 동작, 패널 중 보류, 블렌드 0.6초 체감, 2인 접속, 모바일. 개점·휴식 구도(`CR_OpenCamera`·`CR_RestCamera`)는 아직 호출하는 곳이 없다(L-6·L-7).

### USE-036 — ZoneManager 장치로 서버 식당 구역 기록 + 시간대 연출 큐 (L-5·L-6, 2026-11-01)

- 상태 / 일자: Scene 적용·저장, 클라이언트 Lua 패치, 문법 검사 통과, **Play에서 CampRing 진입 알림 runtime-observed** / 2026-11-01 / 18번 10절 L-5·L-6.
- 제공 원본(AssetBox, 이번에 가져옴): `Zone Manager`(e1b7770d…, Gameplay_System, 원본 `General/Devices/Commons/ZoneManager.prefab`). `userDestinationRoot=Assets/Vulcanus/MyAssets/HealingForest/Gameplay`로 복사(prefab + ZoneTrigger.lua·ZoneManagerServer.lua·ZoneManagerClient.lua, guid 재발급 4건, managed=false). 제공 Lua 3개는 수정하지 않았다(기본 진입·이탈 print 로그 유지).
- 활용 아이디어: 장치의 Zone1을 캠프 중심 (−5,0,3)에 두고 ZoneID를 `CampRing`으로 바꿔 **카메라 구역과 같은 경계를 서버가 기록**하게 했다. 16번 13.5 "식당 구역 이탈 → 손님 입장 정지"의 서버 판정 근거가 된다(규칙 연결 자체는 아직). Zone2·3은 삭제하지 않고 (120,−60,120)·(120,−60,160)으로 옮기고 ZoneID를 `Unused2/3`으로 바꿔 격리했다.
- 적용 위치: `CR_Camp/ZoneManager`(prefab 인스턴스). Zone1 SphereCollider `m_Radius` 30 → **10.25**(안쪽 9.5·바깥 11의 중간. 구 Collider라 18번의 타원을 그대로 쓸 수 없음 [가설]). ZoneTrigger.ZoneManagerServer는 prefab 기본 연결 유지. Unity 네이티브 Collider 속성을 Inspector 값으로만 바꿨다.
- Lua(L-6, `CRGameplayClient.lua`, 패치 8건 + 1건, 최종 contentHash `af5b8023…`, 1560행, 노출 변수 43개 순서 변경 없음): `periodCue(old,new,day)`가 스냅숏의 period 변화에 반응 — Day 진입: 전경 2초(`cueConfig.dayStart`), Business 진입: 캠프 안에 있을 때만 `CR_OpenCamera` 개점 컷 2.5초(2일차부터 1.5초), Closed 진입: `CR_RestCamera` 유지. 큐 동안 조이스틱 숨김·이동 입력 차단(`CR_SceneCue` 태그)·구역 판정 보류, 끝나면 구역을 다시 판정. 시간제 큐는 0.5초 뒤 Interaction 탭으로 생략. 환경광은 period 변경 시 즉시 교체 대신 **2초 블렌드**(`updateAmbient`, 첫 스냅숏은 즉시 적용). 랜턴 순차 점등은 **미구현**: 가져온 `Lamp_Star`에 Light·발광 제어 컴포넌트가 없어(MeshRenderer·CapsuleCollider뿐) Lua로 켤 수 없다 → 후속(발광 재질 교체 또는 Light 추가).
- runtime-observed(Play 1회, 12초): `ZoneManager awakening` → `[ZoneManager] 존 진입 zoneID=CampRing playerID=1`(서버→클라이언트) 과 클라이언트 로컬 `[CR_ZONE] enter at 0.0,0.0`이 같은 시작 위치에서 일치. Warning·Error 0건. 같은 실행에서 DataStore `GetAsync failed … 403 – Api ErrorCode 100001` 로그(Log 레벨, cr_restaurant_v1 읽기 실패)가 보였다 — 이번 변경과 무관한 저장 서버 인증 문제로 보이며 별도 확인 필요.
- 미검증: period 변화 큐(낮 시작·개점 컷·정산 구도)는 하루를 진행해야 발생하므로 Play 12초 안에서 관측하지 못함, 큐 생략 탭, 환경광 블렌드 체감, 경계 왕복에서 서버·로컬 알림 지연 비교, 2인, 모바일.

### USE-034 수정 — 스폰 떨림·카메라 거리·밧줄 위치 (2026-11-01, 사용자 피드백)

- 사용자 보고: 시작 시 캐릭터가 떨리고 바닥 아래에 스폰된 것처럼 보임, 캠프를 나가면 카메라가 너무 멀어짐, 무엇을 배치했는지 알기 어려움.
- 조치: ① `Floor_Stone_Round` 2개(화구 아래 (−5,0.02,5)·동쪽 입구 (3.5,0.02,2.5))에서 **MeshCollider 제거** — 시작점 (0,0,0) 근처 돌판 충돌이 캐릭터를 밀어내는 것으로 의심, 장식 전용으로 변경. ② 남쪽 `Barrier_Rope`를 (−5,0,−4) → **(−12,0,−2) Y 60°**로 이동 — 테이블 (−7,0,−4)과 남쪽 손님 입장 동선과 겹쳐서. ③ 전경 카메라 `CR_CampCamera`를 (1,34,−24) → **(1,22,−16.8)**, X 58° 유지(바라보는 점 (1,0,−3), 거리 40 → 26). 캠프 클로즈(높이 13)와의 거리 차를 2.6배 → 약 1.6배로 줄였다.
- 검증: remove_component 결과와 컴포넌트 목록 재조회로 두 돌바닥에 MeshCollider 없음 확인, 변환 반환값 일치, Scene 저장 isDirty=false. Play에서 로그 `[CR_ZONE] enter at 0.0,0.0` → `leave at 8.0,5.0` → `[CR_SHOT] CR_CampCamera`, Warning·Error 0. **스폰 순간 떨림이 사라졌는지는 미확인**(관측 시점에 이미 캐릭터가 이동 중). Scene에 PlayerSpawnPoint Entity가 없어 캐릭터는 원점에서 시작한다 — 남으면 스폰 지점을 지면 위에 따로 두는 것이 다음 조치.
- 추가 조치(같은 날, "지금도 문제 지속" 보고 후): 돌바닥 콜라이더 제거로 해소되지 않아 재조사. 공식 문서(PlayerSpawnPoint 가이드)에 따르면 스폰 지점이 없으면 (0,0,0)에 스폰되는데, Scene에 스폰 지점이 없었고 원점의 지면 콜라이더(`Ground_Grass_Rect` BoxCollider, `Plane` BoxCollider) 윗면이 모두 정확히 y=0.0이라 캐릭터가 지면 높이 그대로 생성됐다. 또 L-3·L-4 이후 시작 직후 전경→캠프 클로즈 0.6초 블렌드가 스폰과 겹쳤다. 조치: ① 제공 Entity `PlayerSpawnPoint` `CR_Camp/CR_PlayerSpawn`을 (−2, 0.3, 1)에 생성(Is Start Point=true, Spawn Radius 0, 캠프 안쪽 타원 내부). ② `CRGameplayClient.lua` OnStart 첫 구도를 전경 대신 캠프 클로즈로(패치 1건, contentHash `0ada734a…`, 1562행, 문법 검사 통과). Play: `[CR_ZONE] enter at -2.0,1.0` → `[CR_SHOT] CR_CloseCamera` 1회만(시작 블렌드 없음), 캐릭터 y=−0.0002로 두 번 연속 같은 값, Warning·Error 0. 떨림이 눈으로 사라졌는지는 사용자 확인 대기.
- 최종 조치(같은 날, 사용자 "캐릭터가 바닥 밑에 묻힌 게 문제"): 캐릭터 몸체는 실제 지면(y=0)에 서 있었고, 두께가 있는 `Floor_Stone_Round` 메시가 지면보다 솟아 있어 콜라이더 제거 뒤에는 캐릭터가 돌판 속에 묻혀 보였다(콜라이더가 있을 때는 Convex 부분 충돌형으로 떨림). 장식 돌바닥 2개를 **삭제**했다(Scene 저장, `find_entity` 0건 확인). 가져온 프리팹 원본(`Environment/Props/Floor_Stone_Round.*`)은 남겨 두었다. Play: 스폰 `[CR_ZONE] enter at -2.0,1.0`, 캐릭터 y≈0, Warning은 Play 시작 시 Convex 다각형 제한 3건(Round_Bush_S·StoneFloor_Round·Oak_Barrel)만 — Scene에 돌바닥 인스턴스가 없어도 계속 나와 Scene 인스턴스가 원인이 아님. 묻힘 해소는 사용자 화면 확인 대기. 바닥 질감 표시는 지면과 높이가 같은 평평한 데칼 방식으로 다시 검토한다.

### USE-037 — 불빛 둘레 랜턴 점등·소등과 캠프 흙바닥 (L-6 잔여·4.4, 2026-11-01)

- 상태 / 일자: 클라이언트 Lua 적용·Scene 저장, 문법 검사 통과, **Play에서 랜턴 6개 탐색·시작 시 꺼짐 runtime-observed**, 시간대 점등은 미관측 / 2026-11-01.
- **제거 (2026-11-03, 사용자 요청 "조명 메시는 다 지워줘"):** Scene의 `Lamp_Star` 8개를 `gameframework.delete_entity`로 삭제했다(`CR_LightRing` 아래 6 + `CR_Camp` 바로 아래 단독 2, 모두 `deleted: true`, 이후 `find_entity "Lamp_Star"` 0건 editor-observed). Scene은 같은 날 사용자 요청으로 저장했다(`scene.save` saved: true, 최종 isDirty false). 저장에는 삭제 전부터 있던 다른 미저장 변경도 함께 들어갔다. `CRGameplayClient.lua`의 랜턴 탐색·점등 코드는 남아 있어 Play 시 `found 0`이 될 것으로 보이나 오류 여부는 미확인. 불빛 둘레를 다시 표현할 메시는 미정.
- 제공 원본: 기존 `Lamp_Star`(재질 슬롯 0 `Lamp_Star_Light`, 셰이더 ZammySmith/SimpleLit, `_UBERMAP` 키워드, `_EmissionPower` 10으로 이미 발광), 공식 API `Renderer.material`·`Material:SetFloat`(docs-confirmed, Resource/Material 문서). AssetBox `Ground Sand Cylinder`(30da8479…, Prop_Nature)를 `Environment/Terrain/Ground`로 가져옴.
- 활용 아이디어: 실시간 광원을 늘리지 않고(18번 7절 모바일 예산) 랜턴 등 재질의 발광 세기만 조절해 "불빛 둘레"를 켜고 끈다. 영업 시작에 캠프 중심 기준 각도 순으로 0.3초 간격 점등(0.4초에 걸쳐 0→10), 영업 종료 시 0.35초 간격 소등. 첫 스냅숏은 즉시 적용하고, 스냅숏이 오기 전(로드 실패 포함)에는 꺼진 낮 모습으로 시작한다. 흙바닥은 원통 지면 메시를 지름 19×14·두께 8mm로 눌러 캠프 안쪽 타원에 깔고 충돌을 제거해 캐릭터가 묻히지 않게 했다(돌바닥 문제의 재발 방지).
- 적용 위치: `CRGameplayClient.lua` 패치 6건(최종 contentHash `49d37e0b…`, 1602행, 노출 변수 43개 순서 변경 없음) — `lanterns`/`lanternConfig`, OnStart의 `CR_LightRing:FindAll("Lamp_Star")` 탐색, 기간 변경 블록의 `setLanterns`, `updateLanterns(dt)`. Scene `CR_Camp/CR_LightRing/Ground_Sand_Cylinder` (−5, 0, 3), scale (0.6, 0.0004, 0.45), MeshCollider 제거(크기 측정용 임시 BoxCollider도 제거).
- 검증: Play에서 `[CR_LANTERN] found 6`, 캐릭터가 스폰 지점 (−2, 0, 1)에 그대로 서 있음, Warning·Error 0. 이번 Play들에서 DataStore `GetAsync … 403`으로 `LOAD_FAILED`가 나 세션 스냅숏이 오지 않아, 시간대 전환에 따른 점등·소등·개점 컷·환경광 블렌드는 관측하지 못했다(저장 서버 인증 문제, 이번 변경과 무관). 흙바닥 외형·색 조화는 화면 확인 필요.

### USE-038 — 해변·숲 2차 구도와 구역 판정 확장 (2026-11-01, 사용자 피드백 "2차 구도가 너무 멀다")

- 상태 / 일자: Scene 적용·저장, 클라이언트 Lua 패치, 문법 검사 통과, **Play에서 스크립트 로드·Error 0 runtime-observed**, 해변·숲 전환은 미관측 / 2026-11-01.
- 원인 정리: 캠프 밖은 지도 전체용 전경(거리 26) 하나뿐이라 캠프 클로즈(거리 16)에서 나가면 1.6배 멀어졌다. 18번 4.1이 정한 "2차 구도 추가 조건"에 해당.
- 제공 원본: FreeCameraController 2개 추가(`CR_Camp/CR_BeachCamera` (13, 14.3, −12.5) X 55° = 지점 중심 (13, −2.5)을 거리 17.5에서, `CR_Camp/CR_ForestCamera` (−15, 13.9, −9.25) X 55° = (−15, 0.5)를 거리 17에서). 캠프 클로즈와 같은 각도·비슷한 거리라 구역이 바뀌어도 캐릭터 크기가 거의 같다. 설계안의 거리 21보다 가깝게 잡았다.
- Lua(`CRGameplayClient.lua`, 최종 contentHash `c8d85d2f…`, 1619행, 노출 변수 43개 순서 변경 없음): `shotConfig`에 beach·forest 추가. `updateZone`을 다시 작성 — 캠프 타원(이중 경계·0.4초 체류)은 유지하고, 캠프 밖에서는 x ≥ 6.5 해변, x ≤ −11 숲(현재 구역은 1m 여유로 유지), 그 사이 오솔길은 현재 구도 유지(캠프에서 바로 나왔을 때만 전경). 떨림 방지는 "방금 떠난 구도로 2.5초 안에 되돌아가는 전환만 보류"로 바꿨다(이전의 5초 2회 억제는 캠프→오솔길→해변처럼 정상 이동도 막아서 교체). 카메라를 못 찾으면 전경으로 대체.
- **중대 오류와 수정:** 첫 패치 뒤 Play에서 `too many local variables (limit is 200)`로 클라이언트 스크립트가 아예 로드되지 않았다(메인 청크 최상위 지역 변수 한도 초과, `lua.check_syntax`는 이를 잡지 못함). 환경광 변수 6개를 표 `amb` 하나로 묶고, 구역 도우미 2개를 `zoneConfig.inside`/`zoneConfig.region`으로 옮겨 최상위 지역 변수를 약 194개로 줄였다. 재실행에서 정상 로드(`SESSION_READY restored=true`, 랜턴 `on (instant)`), Warning·Error 0. **남은 여유가 6개 정도라 이 파일에 최상위 local을 더 추가하면 같은 오류가 난다** — 새 상태는 기존 표에 필드로 넣는다.
- 미검증: 해변·숲 구도 전환과 왕복 체감(에디터에서 캐릭터를 순간이동시켜도 클라이언트 캐릭터가 원위치로 돌아가 자동 검증 불가), 실기기.
- 사용자 확인(2026-11-01): 에디터 Play에서 직접 해변·숲으로 이동해 구도 전환과 거리감이 괜찮다고 확인했다. 실기기·2인은 여전히 미검증.
- **재배치(2026-11-02, 사용자 요청 "레벨·카메라를 시안에 맞춰라"):** 제공 소품(Barrel_Oak, Crate_Wood, Table_Dining, Stump_Moss, Lamp_Star, Tree_Birch 복제 2, CookingPot_1_A 확대, Ground_Grass_Rect 확대)을 시안 01 구성으로 다시 놓고 캠프 카메라를 (0.5,16,−11.5) 45° FOV 35로 바꿨다. 실제 Play 캡처와 시안 비교는 18번 13.6.
- **변경(2026-11-02, 사용자 요청 "시안 01 뷰"):** 같은 FreeCameraController 3개(캠프·해변·숲)를 45°·FOV 35로 바꾸고 더 가깝게 놓았다. 전경은 FOV 40. 수치와 검증 상태는 18번 13.5. 이전 55°·FOV 60 구도는 대체됐다.

### USE-039 — 1단계 잔여 연출: 공정별 효과음·굽기 준비 링과 연기·솥 들썩임·빈 지점 모양 (2026-11-02)

- 상태 / 일자: Scene 적용·저장, 클라이언트 Lua 패치, 문법 검사 통과, 노출 변수 6개 연결 editor-observed, **Play 진입·스크립트 로드(`[CRCAMP_UI] READY`)·Console Error·Warning 0건 runtime-observed**. 실제 소리·링·연기·들썩임·빈 지점 모양이 화면/스피커에 나오는 것은 미관측(입력 자동화 불가) / 2026-11-02.
- AssetBox 조회: `sfx`·`sound`·`smoke`·`bubble` 검색 0건, `audio`는 BGM 25개와 `Audio` 장치 1개뿐이라 효과음 후보가 없었다. 그래서 가져온 제공 리소스는 없다.
- 음원(기존 프로젝트 음원, 제공 원본 실적 아님): `CR_SfxChop`을 복제한 `CR_Camp/CR_SfxChop(Clone)` 6개에 AudioSource 클립·피치를 따로 넣었다 — 경고 `HF_Warning`(1.0, 그동안 안 쓰던 음원), 뽀득 `HF_Wash`(1.15, 그동안 안 쓰던 음원), 지글 `HF_Boil`(1.8), 퐁 `HF_Pickup`(1.5), 배 가르기 `HF_Chop`(1.4), 핀셋 `HF_Pickup`(2.0). 이름 바꾸기 도구가 없어 이름은 같고, 클라이언트 노출 변수 `SfxWarning·SfxWash·SfxSizzle·SfxPop·SfxSlice·SfxPick`(기존 43개 뒤에 추가, 순서 변경 없음)으로 연결했다. 첫 패치 직후에는 Editor가 Lua를 다시 가져오지 않아 변수가 보이지 않았고, 사용자가 Editor를 활성화한 뒤 연결됐다(이때 Scene 인스턴스 ID가 바뀌어 클립·피치로 다시 구분함).
- Lua(`CRGameplayClient.lua`, contentHash `8af3480e…`, 1704행): ① 굽기 — 불 위 면이 60을 넘는 순간 지글 소리 1회와 생선 둘레 링(60~85 초록, 85~90 호박색, 첫 0.4초 커짐, 0.8Hz 숨쉬기), 90을 넘는 순간 경고음 1회, 연기(김 스프라이트)가 90부터 회색·크게·빠르게, 100부터 거의 검게. 링은 수프 솥 링 `CR_StirRing`, 연기는 `CR_FxSteam` 재사용. ② 손질 — 판정된 컷 번호로 머리 Chop / 배 Slice / 가시마다 Pick. ③ 씻기 — 덮인 얼룩이 늘 때마다 뽀득. ④ 조개 튀어나옴 — Chop 대신 Pop. ⑤ 끓어오름 — 거품이 기다리는 동안 Boil을 1.3→0.8초 간격, 음량 0.35→0.9로 반복(서버 `soup.t` 기준)하고, 수프 화구 위 `CookingPot_1_A`를 살짝 튀기고 기울여 들썩이게 함(뚜껑이 분리된 모델이 없어 솥 전체가 움직임). ⑥ 빈 지점 — 숨기던 것을 바꿔, 빈 허브 덤불은 58° 꺾이고 납작해지며, 빈 조개밭은 높이 30%로 꺼진다. 다시 자라면 원래 모양으로 돌아온다. `localPosition·localEulerAngles·localScale`은 GameEntity 문서로 WorldObject 쓰기 가능 확인(docs-confirmed).
- 최상위 local은 표 2개(`potFx`,`nodeLook`)와 함수 1개(`updatePot`)만 늘렸다. USE-038의 200개 한도까지 여유가 약 3개로 줄었다 — 이후 상태는 기존 표에 필드로 넣는다.
- **실행 반영 주의(2026-11-02 추가):** 같은 날 Play에서 라이브 카메라가 저장 직전 값으로 떠, Play는 Unity가 Scene을 다시 가져온 뒤에만 Scene 변경을 반영함을 확인했다. 이 기록의 효과음 오브젝트 6개가 처음 Play(Error 0건)에 포함됐는지는 미확인이다.
- 미검증: 피치 바꾼 소리가 실제로 지글·퐁·핀셋처럼 들리는지(사용자 청취), 링·연기의 그리기 순서(생선 위에 보이는지), 솥 들썩임 크기, 꺾인 덤불·꺼진 조개밭이 "빈 지점"으로 읽히는지, 2인·실기기.

### USE-040 — 시안 01 소품 교체: 그루터기 삼각대 솥·상자 판자 벤치·그루터기 손님 테이블 (2026-11-02)

- 상태 / 일자: Scene 적용·저장, 클라이언트 Lua 1줄 패치·문법 검사 통과, 노출 변수 1개 변경, **Play 캡처로 화면 확인(runtime-observed)**, Console Error 0건 / 2026-11-02.
- AssetBox 조회: `camp`·`cook`·`tent` 0건, `fire`·`pot`·`log`에 캠핑 솥·모닥불·통나무 없음. `bench`는 Bench Arch Frame·Bench Fabric(도시형)뿐. 그래서 같은 모델이 없는 시안 소품은 제공 소품을 늘이고 조합해 만들었다.
- **삼각대 솥(제공 원본 조합):** 제공 `Stump`(Prop_Nature)를 0.12×2.9×0.12로 가늘게 늘린 다리 4개를 좌우 X자(±15°)로 세우고, 같은 원본을 90° 눕힌 가로대(길이 배율 3.5, 높이 2.05)를 올렸다. 위치는 수프 화구(−1, 5) 위.
- **솥(외부 에셋, 제공 원본 실적 아님):** KayKit Restaurant Bits `stew_pot`(프로젝트 `ImportAssets/KayKit/...`)을 1.6배로 화구 위 (−1, 0.75, 5)에 걸었다. 기존 `CookingPot_1_A`(외부 Cooking Kitchen 팩)는 y −20으로 내려 숨겼다. 끓어오름 들썩임 Lua(`potFx`)가 찾는 이름을 `stew_pot`으로 바꿨다(`CRGameplayClient.lua` 1줄).
- **벤치(제공 원본 조합):** 제공 `Crate_Wood` 2개(0.7)를 다리로, 같은 원본을 3.0×0.12×0.85로 납작하게 늘린 판자를 위에 올려 손질대 자리(−6.3, 4.3)에 놓았다. 서버가 위치 기준점으로 쓰는 원래 손질대 `Table_Dining`은 지우지 않고 배율 0.01로 줄였다.
- **손님 테이블 1번:** 2·3번과 같은 그루터기 테이블(`CR_Table2` 복제)로 바꾸고 클라이언트 노출 변수 `TableVisual`을 그 복제본으로 연결했다. 원래 `Table_Dining`(서버 `Table` 기준점)은 배율 0.01. 테이블 위치는 저장된 배치(`layout`)가 정한다.
- 비교 캡처: `output/screens/play_20261102_222231.png`. 상세 비교는 18번 13.7.
- 미검증: 삼각대·벤치에 충돌체가 원래 모델대로 남아 캐릭터 이동을 막는지, 밤 조명에서의 모습, 들썩임이 새 솥에서 자연스러운지, 2인.
- **해변 이동(2026-11-02):** 시안 01 화면에 바다를 넣으려고 제공 `Water Volume`(USE-009)을 (16.5, −0.35, 0) 배율 16×1×40으로 옮기고 윗면을 지면 위로 올렸다. 모래판·해변 채집 지점·작살 소품도 6m 안팎 캠프 쪽으로 당겼다. 수치와 미확인 항목은 18번 13.8.
- **추적 카메라 전환(2026-11-02):** 제공 `PlayerCamera`(PlayerCameraController) 탑뷰를 45°·거리 12·FOV 38·중앙 영역 0으로 설정해 항상 캐릭터를 화면 중앙에 두게 하고, 고정 FreeCameraController들은 하루 연출 컷에만 쓰도록 바꿨다(`CRGameplayClient.lua` `shotConfig.follow`). Play 캡처로 중앙 추적 확인. 상세는 18번 13.9.


### USE-041 — 16번 0.7 경제·좌석 결정 반영: 기본 테이블 2개, 테이블당 2석, 손님 시각 8개 (2026-11-03)

- 상태 / 일자: Scene 적용·저장(`CampingRestaurant.unity`, `scene.save` saved=true·isDirty=false), 서버·클라이언트·테스트 Lua 패치, `lua.check_syntax` 4파일 통과, `luac -p` 통과, 격리 테스트 77건 통과(이전 71건 + 6건), **에디터 Play 미실행(runtime 미검증)** / 2026-11-03.
- 제공 원본·활용 기능: Editor MCP의 Entity 생성·복제·이동(`gameframework.create_entity` / `duplicate_entity` / `move_entity`)으로 기존 손님 시각 `CR_Camp/CR_Guest3`를 5회, 테이블 시각 `CR_Camp/CR_Table3`(자식 Stump 포함)를 1회 복제했다. 복제본 이름은 `CR_Guest3(Clone)`·`CR_Table3(Clone)`이고 이름 변경 도구가 없어, 빈 WorldObject `CR_Camp/CR_Guest4`~`CR_Guest8`·`CR_Camp/CR_Table4`를 만들고 복제본을 그 자식으로 옮겼다(클라이언트는 래퍼 이름으로 `world:Find`, 자식이 따라 움직임). `World:Find`가 대소문자 포함 정확한 이름 비교라는 것은 공식 API 문서로 확인했다[docs-confirmed]. 주문 배지 UI `CR_OrderBadge4~8`은 만들지 않았다(RawImage 자식 래핑 시 uv 갱신이 안 되어 보류) → 손님 4~8은 머리 위 배지 없이 주문 목록에만 보인다.
- 직접 구현(자체 Lua, 공식 API 사용): `CRCookingRules`(contentHash `d236b5f0…`, 297행) — `basicTables=2`, `tableCosts={60,96}`, `maxTables=4`, `tableSeats=2`, `defaultTables`(T2 = (4, −7, 90°) [가설]), `seatOffsets`, `customersPerExtraTable=1`, `customersPerTerrace=2`, `menuSlots=2`, `respawnDailyPerPlayer=2`; 함수 `TableCost`·`GuestCount`·`RegrowCap`. `CRCampingSession`(`91b7e18a…`, 713행) — `ensureDefaultTables`(새 세션·구 저장에 T2 무료 배치), 좌석 단위 `issue`(손님마다 `seat`), 든 요리와 메뉴가 같은 손님을 고르는 `activeOrder`, `GuestCount`로 손님 수, `TableCost`로 60/96·4개 한도, `MENU_SLOTS_FULL`, 지점 `regrown` 하루 상한과 다음 날 초기화, Restore 보정. `CRGameplayClient`(`9507ce5b…`, 1636행, 노출 변수 43개 순서 변경 없음, 최상위 local +1 = `nextTableCost`) — 배치 창 가격을 다음 테이블 값으로, 테이블 한도 4·돈 부족 문구, 메뉴판 칸 문구, 하루 상한 도달 안내, 좌석 오프셋(테이블 회전 반영)으로 손님 8명·테이블 4개 렌더링, `CR_Guest4~8`·`CR_Table4` 조회. `CRCampingTests`(`708cdd41…`, 548행) — `serve` 도우미, 기존 5건 갱신, 신규 6건.
- 플레이 효과: 1일차부터 테이블 2개·손님 4명으로 시작해 2일차 메뉴판 칸·텃밭 구매 여유가 생기고(economy 보고서 2.4 A안), 한 테이블에 둘이 앉아 서빙할 때 "같은 메뉴 손님 먼저" 규칙으로 혼선을 줄인다. 리스폰 하루 상한으로 재료가 금화로 무한 변환되는 루프를 막는다(3.3 A안).
- 검증: 격리 테스트 77건([결과](../output/camping-economy/2026-11-03_economy-0.7-test-results.txt), 실행기 `output/tools/luarun/run_camping_tests.sh` — Python이 없어 Unity Mono(32비트) `csc` + `Packages/com.unity.china.luaframework/Plugins/x86/tolua.dll`로 `Tests/Legacy/run_foundation_tests.py`와 같은 계약을 C#으로 옮김). 소스 SHA-256이 MCP contentHash와 일치함을 실행기가 출력.
- 미검증·미확인: 에디터 Play(손님 좌석 위치·테이블 4 시각·Console Error), 2인·실기기, 구 저장(cr_solo_v2) 실제 복원에서 T2 무료 추가, 좌석 동시 착석이 1인 플레이 부담에 미치는 영향(동시 손님 4명).

### USE-042 — 17번 2단계: 허브차·메뉴판 칸 구매·정산 계산대 (2026-11-03)

- 상태 / 일자: 서버·클라이언트·영속성·테스트 Lua 패치, `luac -p` 8파일 통과, 격리 테스트 82건(이전 77 + 5)·영속성 43건(이전 40 + 3) 통과. 작업 중 **Editor MCP 무응답(읽기 호출까지 30분 타임아웃)으로 Lua를 파일에서 직접 편집**했고, MCP 복구 뒤 같은 날 `lua.check_syntax` 8파일 유효(기존과 같은 종류의 경고만), Scene 찻주전자 앵커 배치·`Kettle` 노출 변수 지정·Scene 저장을 에디터에서 확인했다. 에디터 Play는 미실행 / 2026-11-03.
- 제공 원본·활용 기능: 새 리소스 도입 없음. 공식 DataStore `SetAsync` 재사용 경로(USE-015의 장부 쓰기)를 개인 기록 `cr_player_v1`의 `wallet` 갱신에도 적용했다(`CRProfileRepository.SavePlayer` → `gateway.Update`). 찻주전자 앵커는 **적용 확인**: Palette(scope `all`, rootPath 미지정)에 "Kettle"·"Teapot" 프리팹이 0건이라 수프·그릴과 같은 프로젝트 소품 `Environment/Props/Stove/Stove.prefab`(GUID `2258fb79…`)을 `CR_Camp` 아래 월드 (3, 0, 5), 0.7배로 한 번 더 인스턴스화해 서버 `CRGameplayServer`의 `Kettle` 노출 변수에 연결했다(Scene 인스턴스 ID -28308, 세션 한정). 주전자 전용 소품 교체는 후속이다. `Kettle` 변수는 선택 항목이라 비어 있으면 Kettle 스테이션 없이 시작한다(허브차 조리 불가, 다른 흐름은 그대로).
- 직접 구현(자체 Lua, 공식 API 사용): `CRCookingRules`(SHA `90106fa6…`, 341행) — `recipes.HerbTea`(허브 1 → 2잔 12 G, `station="Kettle"`, `unlockDay=2`), `menuOrder`, `tea`(색 띠 5.5~6.5초 [가설]), `reward`(15 + 0.1×판매액, 상한 60, 유효 사건 3), `menuSlotCosts={120,300}`·`maxMenuSlots=4`; 함수 `MenuSlotCost`·`RecipeFor`·`SteepScore`·`SteepPhase`·`ParticipationReward`, `Quality`에 허브차(우리기 .6 + 따르기 .4). `CRCampingSession`(`11744e26…`, 778행) — Kettle 스테이션의 `Steep`→`TeaReady`→`Portion` 흐름(`teaDone`, 서버 Tick에서 우려짐, 거름망 탭 = Pointer Release, 첫 1초 무시), `canPay`/`pay`/개점 손님 큐/`RegisterMenu`를 레시피 표 기반으로 일반화(기존 2종 동작 동일), `BuyMenuSlot`(정산에서만), 참가자 `events`/`servedToday`, 정산 `summary.guests`/`summary.pocket`/`walletPending`, `SetWallet`/`ConfirmWallet`, Export에서 wallet 제외. `CRGameplayServer`(`cbf060f9…`) — `Kettle` 선택 앵커, 지갑 시드, 장부 저장 확정 뒤 `SaveOwnPlayer` 호출·`ConfirmWallet`. `CRServerBootstrap.SaveOwnPlayer`(`239ef737…`), `CRProfileRepository.SavePlayer`(`6fb7fe75…`, 공용 `write`, `appliedRewardIds`로 1회 지급, 계정당 단일 작성자 공유). `CRGameplayClient`(`d61ac7c7…`, 1692행) — 찻주전자 라벨·사유 문구(MENU_SLOT_LIMIT·CLOSED_REQUIRED·RECIPE_LOCKED), 메뉴 등록 화면의 `메뉴판 n / m칸`·허브차 조합, 우리기 패널(젓기 링·김·배경 재사용, 색 띠 안내)과 알림 칩, 잔 단위 따르기 문구, 정산 패널(식당 금고 / 내 주머니 / 저장 표시), '식당 개선' 패널(테이블 배치 → 배치 지도, 메뉴판 칸 구매), HUD `금고 · 주머니`.
- 플레이 효과: 2일차부터 재료 1개로 2잔을 빨리 내는 메뉴가 생겨 대기 손님을 구제하고(17번 5.2 "대기 구제"), 메뉴판 칸이 테이블 다음의 식당 돈 싱크가 된다. 정산에서 식당 돈과 내 돈이 다른 줄로 보여 소유 혼동(16번 20.1)을 줄이고, 혼자 영업해도 개인 지갑이 는다(16번 10.4).
- 검증: 격리 테스트([결과](../output/camping-economy/2026-11-03_stage2_tea-menu-slot-settlement_test-results.txt), `run_camping_tests.sh`·`run_persistence_tests.sh`) — 허브차 전체 흐름(4명 주문, 6초 탭 100점, 2잔 서빙 15 G씩), 조기·지각 탭 0점·첫 1초 무시·2일차 해금, 칸 가격 120/300·한도·정산 전용·잔액 부족, 세 메뉴 큐 순서(구이·수프·차·수프), 참여 보상 산식·정산 1회 지급·Export/Restore·다음 날 초기화, 지갑 쓰기 1회 적용·검증·단일 작성자. 실행기에 `--sources` 옵션을 추가해 영속성 RPC 하네스(`HF_RUNTIME_SOURCES`)도 돌아간다. 에디터(2026-11-03, MCP 복구 뒤): `lua.check_syntax` 8파일 `isValid: true`(동시 호출은 타임아웃, 한 파일씩 실행); `CRProfileRepository`는 `write` 삽입으로 떨어져 나간 `SaveRestaurant` 주석 블록을 제자리로 옮긴 뒤(해시 `6fb7fe75…`) 재검사와 영속성 43건 재통과; Scene `CR_Camp/Stove`(-28308) 월드 좌표 (3, 0, 5) read-back, `Kettle` 변수 read-back에서 나머지 25개 키 변화 없음, `scene.save` saved true · isDirty false.
- 미검증·미확인: 에디터 Play(우리기 패널, 정산 패널 4줄 글자량, '식당 개선' 버튼, 세 번째 Stove가 찻주전자로 읽히는지), 실제 DataStore에서 `cr_player_v1` wallet 갱신·`appliedRewardIds` 누적, 2인 참가자 보상, 메뉴판 자물쇠·분필 연출·종소리·주전자 전용 소품(미구현).

### USE-043 — 레벨 원화 v0.4 격자 블록아웃: 3단 지형·물길·비탈·다리·집 언덕·광장 (2026-11-03)

- 상태 / 일자: Scene 적용·저장(`scene.save` saved=true·isDirty=false), 서버·클라이언트·규칙·테스트 Lua 패치, `lua.check_syntax` 4파일 `isValid: true`(CRCookingRules는 첫 호출이 "검증할 수 없음"으로 실패해 재검사), 격리 테스트 캠핑 82건·영속성 43건 통과([요약](../output/camping-economy/2026-11-03_level-grid_test-summary.txt)), **에디터 Test Play 3회 캡처·Console Error 0건(runtime-observed)**, 경사로 걷기·낙하·2인은 미검증 / 2026-11-03 / 19번 0.00절·원화 브리프 M.4.
- 제공 원본(AssetBox, 이번에 가져옴, `userDestinationRoot=Assets/Vulcanus/MyAssets/HealingForest/Environment/Props`, 모두 managed=false 사본, 텍스처는 `MyAssets/Raw Resource/Textures/Models`): `Ground Grass Slope`(c808df67…, Prop_Nature — 가져오기 응답 시간 초과였으나 Palette read-back에서 prefab·fbx·mat·텍스처 확인, 재시도 안 함), `Bridge Board`(52df17e2…, Prop_Architecture), `Fence Arch`(39365b5c…), `Flag Pole`(75c3ce12…), `Tree Oak`(70549ab1…, Prop_Nature), `Flower Yellow L`(20d00ef8…), `Bush Round L`(013c271b…), `Rock Long`(ff3934b5…). 미도입 후보: `Wall Ground Grass/Rock/Sand S·M·L`(절벽 면 전용 벽, 2차 다듬기용), `Ground Rock/Sand Slope`, `Bridge Railing *`, `Mushroom Glow`(희귀 지점), `LeafPile`.
- 제공 원본(기존 프로젝트 재사용): `Ground_Grass_Rect`·`Ground_Sand_Rect`·`WaterVolume` 프리팹을 추가 인스턴스화, `Stump_Moss`·`Stump`·`Crate_Wood`·`Stove`·`Tree_Birch`·`CR_CampTent`를 Editor MCP `duplicate_entity`로 복제. 밧줄 `Barrier_Rope` 3개는 삭제(U7 결정).
- 활용 아이디어: 지형 높낮이 도구가 없어도 **제공 Ground Rect 블록의 두께·배율만으로 3단(해변 −1.5 / 캠프 0 / 언덕 +1.5)을 만들고 블록 옆면을 절벽으로** 쓴다(메시 95.77×20×65.97, 윗면 = y + 20×배율y). 비탈은 `Ground Grass Slope`(23.8×21.4×30.8 쐐기)를 4×1.5×4 m로 줄여 캠프↔집 언덕(R1)·캠프↔해변(R2)·숲 바닥↔숲 언덕(R3)에 놓았다. 물길은 `WaterVolume`을 연못·강·하구·폭포(세로 슬랩)로 4번 더 써서 손님 길이 **다리(`Bridge Board`) 3개**에서 매듭지어지게 했고, 입구 아치는 `Fence Arch`, 광장 깃대·손님 집터 3칸의 "빈 집터 깃발"(집터 A안)·전망대 깃발은 `Flag Pole`, 언덕 랜드마크 큰 나무는 `Tree Oak` 2배다. 주인 집터는 식당 텐트 복제본으로 "내 집" 외관을 임시 표현했다. 모닥불(H15)은 조리 화구와 분리해 돌 테두리 + Stove 복제본만 두고 둘레 8칸을 비워 휴식 그루터기 4개(4인)를 대각선에 놓았다.
- 적용 위치(Scene `CampingRestaurant.unity`): 새 최상위 `CR_Level` 아래 `CR_Terrain`(집 언덕 블록 x −20~12·z 14~32 윗면 +1.5, 숲 언덕 블록 2, 1단 바위 턱 Q20~Q28, 북쪽 해변 띠, 비탈 R1 (0,0,12)·R2 (8,−1.5,2) Y −90°·R3 (−18,0,−6) Y 180°, 배율 (0.168, 0.0701, 0.13)), `CR_Water`(연못 (−14,−0.2,−14) 4×0.6×4, 강 (−3,−0.2,−11) 18×0.6×2, 하구 (11,−1.6,−11) 10×0.6×2, 폭포 (−16.1,0.8,−14) 0.3×1.6×4), `CR_Bridges`(E7·H7·K7, 배율 0.27×0.25×0.16), `CR_Plaza`(아치 (−5,0,−19) 1.4×1.8×1.4, 깃대 (−7,0,−17), 요청 게시판 Board_Notice (−3,0,−17), 벤치 Stump_Moss (−9,0,−15)·(−1,0,−15)), `CR_HomeHill`(주인 집 텐트 복제 (−4,1.5,18), 집터 깃발 (−12/4/10, 1.5, 18), Tree_Oak (−4,1.5,24) 2배, 꽃밭 (2,1.5,23), 전망대 상자 (11,1.5,27) 2×3×2 + 깃발 (11,4.5,27)), `CR_Beach`(Rock_Long (15,−1.5,7), 부두 말뚝 Stump (16,−1.5,8)·(16,−1.5,10)), `CR_Forest`(Bush_Round_L (−15,0,11), 언덕 자작나무 (−18,1.5,−20)·(−18,1.5,−10)). 기존 `CR_Camp/Ground_Grass_Rect`를 1단 블록(x −20~6, z −24~14, 두께 1.5)으로, `Ground_Sand_Rect`를 해변 0단(x 6~18, z −24~14, 윗면 −1.5)으로, `WaterVolume`을 바다(x 16~30, z −26~34, 수면 −1.3)로 바꿨고, 전역 바닥 `Plane`을 y −1.6(콜라이더 윗면 −1.5)으로 내렸다. 캠프 소품은 M.4 칸으로 이동: 석쇠 J15 (−1,5)·솥 K15 (1,5)·손질대 L15 (3,5)·찻주전자 M16 (5,7)·재료함 K17 (1,9)·저장고 상자 L16·L17·메뉴판 M12 (5,−1)·텐트 H18~I19 (−4,12)·T1 기준점 F12~G12 (−8,−1)·휴식 그루터기 G14·G16·I14·I16·랜턴 L1~L6 꼭짓점 (−8,−6)·(−2,−6)·(6,−2)·(6,6)·(−16,−2)·(−12,12)·스폰 G13 (−7,0.3,1)·구역 마커 Inner 10×8·Outer 11.5×9.5. 채집 지점: Herb1 D11 (−13,0,−3)·Herb2 C9 (−15,0,−7)·Herb3 B19 (−17,0,13)·Clam1 O10 (9,−1.5,−5)·Clam2 O15 (9,−1.5,5)·Clam3 Q5 (13,−1.5,−15)·Fish1 S14 (17,−1.2,3)·Fish2 S9 (17,−1.2,−7)(노출 변수 연결은 그대로, Entity만 이동). 이전 세션의 곡선 해안 데칼 `CR_CurvedCoast`(y 0.025)가 해변 단차를 덮어 y −1.7로 내려 숨겼다(삭제 안 함).
- 직접 구현(자체 Lua, 공식 API 사용): `CRCookingRules`(contentHash `819d21df…`) — `defaultTables` T2 = (−2,−1,0°) I12~J12, `placementBlockers` 8곳(T1 의자·그루터기·휴식석·메뉴판·모닥불). `CRCampingSession`(`854480cc…`) — 테이블 배치 범위를 홀 10~13행(x −14~4, z −6~2)으로, 통로를 H열(x −5, 폭 2.4)로. `CRGameplayClient`(`2b9aad76…`) — `zoneConfig` 캠프 중심 (−5,3)·안쪽 10×8·바깥 11.5×9.5·해변 x≥6.5·숲 x≤−16.5, 배치 지도 매핑 x −14~4 / z −6~2, 기본 배치 칸 T3 (2,−1), 손님 입장 시작점을 가운데 다리 BR2 (−5,−11)로. `CRCampingTests`(`4d4a39a3…`) — 배치 좌표 6곳을 새 범위로.
- 플레이 효과: 캠프에서 언덕·바다가 위·아래로 보이고(랜드마크 큰 나무·전망대), 손님이 다리를 건너 광장→통로로 들어오며, 해변·언덕은 비탈로만 오르내리게 돼 동선이 매듭을 갖는다(U14 "밋밋함" 대응). 조리 줄 J~L15가 모닥불에서 떨어져 4인이 동시에 설 자리가 생긴다(U12).
- 검증: Play 캡처 `output/screens/play_20261103_210737.png`(캠프 중앙: 텐트·조리 줄·모닥불 둘레·휴식석 4·랜턴, 위쪽에 집 언덕 절벽과 바다), `play_20261103_211225.png`(곡선 해안이 해변을 덮은 상태 → 수정 전), `play_20261103_211523.png`(동쪽 끝: 캠프 절벽 아래 갈색 해변 0단, 비탈 R2가 동쪽으로 내려감, 바다). 세 번 모두 `[CRCAMP_UI] READY`·`SESSION_READY`·Console Error 0건(Warning은 기존 convex mesh 3건). 캡처용으로 스폰을 (−1,8)·(4.5,2)로 옮겼다가 G13 (−7,0.3,1)로 되돌렸다. 이 작업 초반에 Console 로그를 한 번 비웠다(스킬 지침 위반, 이후 미사용).
- 미검증·미확인: 비탈 3개 실제 걷기(경사 방향 R1·R3 끝 높낮이는 메시 방향 가정, 캡처는 R2만), 절벽에서 떨어진 뒤 복귀 경로, 다리 보드 걷는 높이·강 위 통과(강 수면 +0.1이 바닥 위라 다리 없이도 건너질 수 있음), WaterVolume 안 판정(수영·낙하), 해변 지점 y −1.5에서 상호작용 거리, 집 언덕·전망대·광장 화면, 손님 입장 경로가 다리·통로와 맞는지, 모래 재질 색(갈색), 2인·실기기. 테라스(9일)·텃밭 테두리·시장 좌판·부두 잔교는 자리만 비워 두고 소품을 두지 않았다. 외부 자원은 쓰지 않았다.
- **추가 수정(같은 날, 사용자 보고 "여기가 손질대로 나와 허브차 주전자는 못찾았어"):** 저장된 세션(`cr_solo_v2`)을 복원할 때 조리 스테이션 좌표를 저장본 그대로 쓰고(야생 지점만 Scene 기준) 저장본에 없는 선택 스테이션(Kettle)은 아예 빠져, 레벨을 옮긴 뒤 옛 자리(−6.3, 4.3)가 "손질대"로 잡히고 찻주전자가 없었다. `CRCampingSession.Restore`(contentHash `f0bc50bb…`)에 야생 지점이 아닌 스테이션(Depot·Prep·Grill·Soup·Kettle·Board)은 현재 Scene 앵커 좌표로 덮어쓰고 없는 것은 Scene에서 추가하는 처리를 넣었다(테이블은 저장된 배치 유지). 테스트 "restore takes cooking station spots from the scene and adds a missing kettle" 추가(캠핑 83건·영속성 43건 통과). Play 캡처 `output/screens/play_20261103_213616.png`: 4일차 복원 세션(214 G)에서 새 손질대 자리 L15 (3, 5) 앞에 서면 "선택 대상: 손질대"가 뜬다(runtime-observed). 찻주전자 스테이션 추가는 격리 테스트로만 확인했다(Play에서 허브차 조리는 미관측).
- **추가 수정(같은 날, 사용자 보고 "선택·음식 UI 아이콘이 카메라를 따라 움직인다"):** 화면에 투영되는 배지(`CR_TargetBadge` "선택", 손님 주문 배지, 운반 음식 배지)는 `render()`에서만 `WorldToScreenPoint`로 자리를 잡았는데, `render()`는 0.2초마다 또는 상태가 바뀔 때만 돈다. 고정 구도에서는 문제가 없었지만 따라다니는 카메라(USE-040)에서는 카메라가 매 프레임 움직여 배지가 다음 갱신까지 화면에 붙은 채 끌려갔다. `CRGameplayClient`(contentHash `3037a2eb…`, 1853행)의 `project`가 투영한 월드 좌표를 `shotConfig.badges`에 기억하고 `OnUpdate`가 매 프레임 다시 투영하도록 했다(최상위 지역 변수 199개라 새 local 대신 기존 표에 필드로 추가). `lua.check_syntax` 통과, Play 캡처 `output/screens/play_20261103_214344.png`·Console Error 0건. 움직이는 동안 배지가 월드에 붙어 있는지는 정지 캡처로 볼 수 없어 사용자 확인 대기.

### USE-044 — 파스텔 GUI 자체 제작 세트로 캠핑식당 버튼·HUD 스킨 교체 (2026-11-03)

- 상태 / 일자: 스프라이트·텍스처 생성, Scene 컴포넌트 교체·참조 재연결·글자색 변경 editor-observed, Lua 1곳 패치·문법 검사 통과(`isValid: true`, 새 줄 관련 진단 없음). 크기 맞춤 텍스처 14장을 RawImage `m_Texture`에 연결하고 대표 항목(텍스처·Target Graphic·raycast·글자색)을 다시 읽어 확인한 뒤 Scene 저장(`saved: true`, `isDirty: false`). Play·모바일·2인 실행 미검증 / 2026-11-03.
- 참고 출처(외부, 미구매·미사용): 사용자가 제시한 Unity Asset Store `Teddy Bear Pastels GUI Pack`(Wuggles Games) 스토어 스크린샷. 패키지 파일을 받거나 가져오지 않았고, 이미지·도형을 복제하지 않았다. 굵은 갈색 외곽선·흰 테두리·하단 음영·파스텔 8색·발바닥 아이콘이라는 **스타일만** 참고했다. 외부 에셋으로도, 재미스미스 제공 리소스로도 계산하지 않는다.
- 직접 제작: Windows `System.Drawing`으로 그린 오리지널 PNG. `UI/Pastel/`에 44장 — 사각·알약 버튼 각 8색(9-slice 테두리 설정), 사각·원형 발바닥 아이콘 버튼 각 8색, ON/OFF 스위치, 체크박스, 상하좌우 화살표, 닫기(사각·원형), 크림 패널, HUD 프레임. `UI/Pastel/Fit/`에 대상 RectTransform 크기의 2배로 그린 14장.
- RawImage를 택한 이유: Editor MCP의 asset reference 도구가 PNG의 기본 에셋(Texture2D)만 지정할 수 있어 `Image.m_Sprite`(하위 Sprite)에 넣지 못했다. 프로젝트 기존 UI가 RawImage 위주인 것과 같은 제약이다. 그래서 9-slice 대신 크기에 맞춘 텍스처를 쓰며, 버튼 크기를 바꾸면 `Fit_` 텍스처를 다시 생성해야 한다. 44장 세트의 9-slice 설정은 Inspector에서 직접 Image에 지정할 때를 위해 유지했다.
- Scene 변경(`CampingRestaurant`): `CR_FlowPrimary`(초록)·`CR_FlowSecondary`(크림)·`CR_Alternate`(라일락)·`CR_Cancel`(분홍)·`CR_Discard`(탄) 사각 버튼, `CR_Use`(노랑)·`CR_Save`(파랑)·`CR_Reset`(분홍)·`CR_ReloadProfile`(민트) 알약 버튼, `CR_OrderList` 버튼 — Image 제거 → RawImage 추가 → Button `m_TargetGraphic`을 새 RawImage로 재연결(Color Tint 전환 유지). `CR_Hud`·`CR_OrderList`(HUD 프레임), `CR_ProfilePanel`(크림 패널), `CR_Hint`(크림 알약)·`CR_ActionNotice`(노랑 알약)는 원래대로 `raycastTarget=false`. 하위 `Text (TMP)` 14개의 `m_fontColor`를 크림(0.98,0.95,0.83)에서 갈색 `#5E4340`으로 바꿨다.
- Lua(`CRGameplayClient.lua`, contentHash `e348abdc…`, 1772행): `OnStart`가 RawImage를 가진 UI를 조리 클로즈업 아트(`arts`)로 등록하고 클로즈업 때 자식을 숨기므로, 스킨을 입힌 12개 이름을 `skinnedUI` 표로 등록 대상에서 뺐다. 변경 전과 같이 이 UI들은 `arts`에 없다. 최상위 local 1개 증가(USE-039의 200개 한도 여유 약 3개 → 약 2개).
- 제외: `CR_Panel`·배지·재료 그림 등 Lua가 `texture`/`uvRect`를 바꿔 끼우는 RawImage는 건드리지 않았다. `CR_ActionNotice`는 경고 때 Lua가 640×100·580×64로 크기를 바꾸므로 그때 1040×64 텍스처가 늘어나 보일 수 있다.
- 추가 세트(같은 날, 두 번째 스크린샷 참고): 슬라이더 배경 1장·채움 9색(8색+흰색)·손잡이 8색, 진행 바 배경 1장·채움 9색, 드롭다운 8색(오른쪽 화살표를 늘리지 않도록 오른쪽 테두리 44px). 흰색 채움은 Lua가 색을 입히는 게이지용이다. 이 36장은 파일만 만들었고 Scene에는 아직 연결하지 않았다.
- 아이콘 세트(같은 날, 세 번째 스크린샷 참고): `UI/Pastel/Icons/`에 72px 아이콘 43장 — 집·종·말풍선·클립보드·톱니·상점·달력·하트·번개·편지·열린 편지·영상·음표·소리·모래시계·돋보기·지도·트로피·시상대·선물·휴대폰·진동·전구·체크·동전·동전 더미·보석·별·발바닥 2·반짝이 4색·빨리감기·일시정지·재생·더하기·닫기·되돌리기·커서·돈주머니·보물상자. 겹치는 도형은 흰 테두리를 먼저 모두 깐 뒤 외곽선·채움을 그려 흰 선이 안쪽으로 파고들지 않게 했다. Scene 미연결.
- 굽기 열 게이지: `Fit/Fit_CR_HeatTrack.png`(250×14 기준 2배, 외곽선 2px만 두른 얇은 트랙)와 `Fit/Fit_CR_HeatFill.png`(가로로 늘려도 변형 없는 흰 띠, 아래 음영). Lua가 채움 너비(2~240)와 색(주황·초록·빨강)을 정하므로 흰색 바탕에 곱해지는 색이 그대로 나온다. `CR_HeatTrack1/2`·`CR_HeatFill1/2`의 기존 `hf_bar_track`·꿀색 채움을 이 두 장으로 교체하고 다시 읽어 확인한 뒤 Scene 저장(`saved: true`). 4개 모두 Lua `arts`에 남아 있어 크기·색·클로즈업 복원 동작은 그대로다.
- 패널 세트(같은 날, 네 번째 스크린샷 참고): `UI/Pastel/Panels/`에 34장 — 카드 3종 각 6색(갈색 외곽선+머리띠, 같은 색조의 부드러운 카드, 색 외곽선만 있는 크림 카드; 머리띠가 늘어나지 않게 위 테두리 34px), 창 탭 6색, 분홍 띠 창 본체 1장, 빈 아바타 프레임 6색, 자체 도안 아바타 3장(토끼·곰·병아리). Scene 미연결.
- **옵션창(같은 날, 다섯 번째 스크린샷 참고):** 오른쪽 위 톱니 버튼 `CR_OptionsButton`(64×64)을 누르면 `CR_OptionsWindow`(760×460, 분홍 띠 창)가 열린다. 위쪽 탭 `CR_OptTabSound/Screen/Game`(분홍·노랑·초록)이 페이지 `CR_OptPageSound/Screen/Game`을 바꾸고 고른 탭은 8px 올라간다. 오른쪽 `CR_OptClose`로 닫는다. 소리 = 효과음 크기 슬라이더 `CR_OptSfxSlider`(0~1)·효과음 끄기 스위치 `CR_OptSfxMute`, 화면 = 내 이름표 보기 `CR_OptNameplate`·조작 도움말 보기 `CR_OptHint`, 게임 = 기존 `CR_Save`·`CR_Reset`을 이 페이지로 옮김(220×64 알약으로 다시 그림, Lua 노출 연결 유지). 기본 제공 Editor MCP `create_ui_control`(button·toggle·slider)로 만든 뒤 Image를 RawImage로 바꾸고 Button/Toggle/Slider의 Target Graphic·Toggle Graphic을 다시 연결했다. 스위치는 앞서 만든 `Pastel_Switch_Off`(배경)·`Pastel_Switch_On`(체크 그래픽)을 겹쳐 켜짐 상태를 보인다. 새 텍스처 `Fit/Fit_CR_OptionsButton·OptionsWindow·OptTab_Pink/Yellow/Green·OptClose·OptSliderBg/Fill/Handle·OptRow` 10장. 글꼴은 생성 시 들어간 `Katuri_Merged`(한글) 그대로.
- 톱니 버튼 위치 수정(같은 날): Test Play에서 톱니를 눌러도 옵션창이 열리지 않았다. 런타임 확인 결과(editor-observed) 엔진이 실행 중 `UIService/MainCanvas`에 만드는 시스템 메뉴 버튼 `FakeMainMenu(Clone)/FakeMainMenu`(오른쪽 위 기준 (-53,-53), 80×80)가 톱니(-20,-20, 64×64)를 완전히 덮어 클릭을 가져갔다. 커서 잠금은 원인이 아니었다(`LockState=None`). 시스템 메뉴는 씬 오브젝트가 아니고 끄는 설정·API를 문서에서 찾지 못해(미확인) 그대로 두고, `CR_OptionsButton`을 (-112,-21)로 옮겨 겹침을 없앴다. 진단용 임시 `[CR_OPT]` 로그 3개는 제거했다. 한때 사용자 요청으로 Lua에서 시스템 메뉴를 숨기고 톱니를 그 자리에 두었으나(문서에 없는 사용이라 미확인 위험), 사용자가 다시 되돌리기로 해 숨김 코드를 지우고 톱니를 (-112,-21)로 돌렸다(Scene 저장). 시스템 메뉴는 엔진 기본 그대로 남는다. 시스템 이름표가 옵션창 위에 그려지는 문제는, 창이 열려 있는 동안 `characterUIService.enabled`(docs-confirmed: 이 Client의 시스템 Character UI 전체 할당 제어)를 false로 두고 닫을 때·OnDestroy 정리 때 이전 값으로 되돌리는 방식으로 처리했다. 이름표 캔버스 순서는 엔진 시스템 UI라 바꾸지 않았다. 창이 열린 동안에는 다른 Player·NPC 이름표도 함께 숨는다. Lua contentHash `9ed16992…`, 1896행. 클릭으로 열리는지와 이름표 숨김·복구는 아직 실행 검증 전이다.
- 옵션 Lua(`CRGameplayClient.lua`, contentHash `d1dd1fcc…`, 1893행, 노출 변수 추가 없음, 최상위 local 추가 없음 — 값은 `this.Options` 필드): `sound()`가 `mute`·`sfx` 배율을 적용(AudioSource `PlayOneShot` 음량 인자, docs-confirmed), `setPanelMode`가 작업 패널을 열 때 옵션창을 닫고 톱니 버튼을 숨기며 `showLocalCharacterUI`(docs-confirmed)와 `CR_Hint` 표시에 설정을 반영, `OnStart`의 옵션 블록이 `uiService:Find` + `GetComponentByType(typeof(sg.UI.Button/Slider/Toggle))`(docs-confirmed)로 연결하고 `SetValueWithoutNotify`/`SetIsOnWithoutNotify`로 초기값을 넣으며 `OnDestroy`에서 같은 함수 참조로 해제한다. 설정은 저장하지 않는다(실행 중 유지). BGM은 게임에 없고 `SoundService.MasterVolume`은 별도 문서가 없어(미확인) 쓰지 않았다. `lua.check_syntax` 전체 파일 `isValid: true`(첫 두 호출은 "검증할 수 없음", 세 번째 통과). Scene 저장 `saved: true`.
- 미검증: 실제 화면 색·가독성, 눌림 색 변화, 클로즈업 중 버튼 글자 유지, 경고 알림 늘어남 정도, 모바일 해상도 선명도, 2인. 옵션창은 Play 미실행 — 탭 전환·닫기, 슬라이더 드래그, 스위치 켜짐 표시, 효과음 음량 변화, 이름표·도움말 숨김, 게임 탭 저장·처음부터 버튼 동작 모두 실행 미검증.

### USE-045 — 메인 화면(싱글·협동·설정·튜토리얼·나가기)과 숲속 캠핑 배경 (2026-11-04)

- 상태 / 일자: Scene UI 생성·컴포넌트·참조 editor-observed, Lua 새 파일 문법 검사 통과(`isValid: true`, 분석기 타입 경고만), Scene 저장(`saved: true`, `isDirty: false`). 에디터 Play(server_with_client) 1회: `[CR_MENU] READY`, Client 쪽 `CR_MainMenu` 활성·`CR_OptionsWindow` 비활성(runtime-observed), Console Warning·Error 0건. 버튼 클릭 동작은 MCP로 누를 수 없어 실행 미검증 / 2026-11-04.
- 구조 결정: 공식 Lua 문서에서 Scene·Game 전환 API를 찾지 못했다(docs-confirmed 범위: `Room`은 `Exit`만 제공). 그래서 별도 메인 Scene 대신 `CampingRestaurant` 위를 덮는 첫 화면 오버레이로 만들고, 싱글·협동은 메뉴를 닫아 지금 캠핑장으로 들어간다. 두 모드의 실제 구분(방문 접속)은 12번 초기 2단계 이후 과제다.
- 직접 제작(외부 에셋 아님): `output/tools/mainmenu/bg.html`·`title.html`을 Chrome 헤드리스로 렌더링한 PNG. `UI/MainMenu/MainMenu_Background.png`(1920×1080, 노을 숲 캠핑장: 침엽수 3겹·텐트·모닥불·꼬마전구·솥과 랜턴 테이블·그루터기·반딧불, 왼쪽은 메뉴 가독용 어둡게), `MainMenu_Title.png`(1000×360 투명, "힐링 포레스트 / 숲속 캠핑식당"). 색은 `concept_art/level/04_mood_palette_board.svg` 값(노을 #F4B778→#E8805A, 밤 #2A4E6E, 숲 그늘 #3F6F52·#2C5040·#263F36, 랜턴 #E8B36A·#FFD98A, 흙 #B38C62)을 썼다. 버튼은 USE-044의 `Pastel_Btn_Yellow/Mint/Cream/Lilac/Pink`를 재사용했다.
- 제공 기능 활용: Editor MCP `create_ui_control(button)`로 만든 뒤 Image를 RawImage로 바꾸고 Button `m_TargetGraphic`을 다시 연결(USE-044와 같은 방식). 배경에 Unity `AspectRatioFitter`(Envelope Parent, 16:9)를 붙여 화면 비율이 달라도 늘어나지 않고 채운다. `Katuri_Merged` 한글 글꼴.
- Scene 변경(`CampingRestaurant`, `AnchoredCanvas` 아래): `CR_MainMenu`(전체 화면, 어두운 Image가 뒤쪽 조이스틱·HUD 터치를 막음) → `CR_MenuBg`·`CR_MenuTitle`(raycast 끔)·`CR_MenuSingle`·`CR_MenuCoop`·`CR_MenuSettings`·`CR_MenuTutorial`·`CR_MenuExit`(280×66, 왼쪽 열 x 320). 설정 창이 메뉴 위에 그려지도록 `CR_OptionsWindow`를 메뉴 아래로 옮겼다가 캔버스로 되돌려 마지막 순서로 보냈다(배치값 760×460·(0,−24) 그대로임을 다시 읽어 확인). `CR_Foundation/CR_Client/CR_MainMenuClient` ClientScriptObject 추가.
- Lua(`Scripts/Restaurant/CRMainMenu.lua`, 새 파일, contentHash `dbb149f6…`, 125행): 시작 때 메뉴를 열고, 열려 있는 동안 로컬 Character의 `CharacterInputController:SetMoveEnabled(false)`(docs-confirmed, 늦게 생성된 Character도 OnUpdate에서 찾음)와 `characterUIService.enabled=false`(이름표가 캔버스 위에 그려지는 문제, USE-044와 같은 처리)를 적용한다. 싱글·협동 → 메뉴 닫기·이동 허용·이름표 복구. 설정 → `CRGameplayClient`의 `this.Options.open(true)`를 `ScriptObject:GetLua()`(docs-confirmed)로 호출해 기존 옵션창을 연다. 튜토리얼 → 리스너 없음(무반응). 나가기 → `serviceApi.room:Exit()`(docs-confirmed: 호스트에 퇴장 요청, 1회만). 기존 `CRGameplayClient.lua`는 최상위 local 한도 때문에 건드리지 않았다.
- **수정(같은 날, 사용자 요청 "버튼 바깥 흰 테두리 없애고 제목 폰트 바꿔줘"):** `Pastel_Btn_*`의 갈색 외곽선 바깥 3px 흰 테두리를 가장자리부터 채우기 방식으로 투명하게 지운 `UI/MainMenu/MainMenu_Btn_Yellow/Mint/Cream/Lilac/Pink.png`(160×64)를 만들어 메뉴 버튼 5개의 RawImage에 연결했다(USE-044 원본과 게임 HUD 버튼은 그대로). 제목은 재미스미스 제공 글꼴 **Katuri**(`Packages/com.unity.china.usgframework/Resources/VulcanusPro/Bubblyz/Fonts/katuri/katuri_merged.ttf`, 게임 UI의 `Katuri_Merged` TMP 원본)로 `title.html`을 다시 렌더링해 같은 경로 `MainMenu_Title.png`에 덮어썼다(GUID·Scene 참조 유지, 글자 150/112px, 나뭇잎 장식을 첫 줄 끝에 맞춤). 제공 글꼴은 이미지 렌더링에만 썼다. Scene 저장 `saved: true`, Play 1회 `[CR_MENU] READY`·Console Warning·Error 0건. 새 화면의 실제 모습은 정지 캡처로 아직 보지 않았다.
- **수정 2(같은 날, 사용자 요청 "제목의 부제 제거, 배경을 21장 시안 느낌으로"):** 제목 PNG에서 "숲속 캠핑식당" 줄을 지우고 "힐링 포레스트" 한 줄(Katuri 165px)만 남겼다. 배경은 `project_sources/camp_restaurant_21_screens (1).zip`의 01 "낮의 캠핑장" 시안 분위기(밝은 낮, 위에서 비스듬히 본 저폴리 장난감 느낌, 초록 A자 텐트·삼각대 솥과 모닥불·상자 위 판자 벤치·상자와 통·그루터기 테이블과 의자·각진 회색 바위·가장자리 둥근 저폴리 나무·오른쪽 곡선 모래 해변과 청록 바다)로 `bg.html`을 새로 그렸다. 시안 이미지를 복사하거나 붙이지 않았고 고양이 캐릭터도 넣지 않았다. 이전 노을 배경 원본은 `output/tools/mainmenu/bg_dusk_v1.html`로 남겼다. 두 PNG 모두 같은 경로에 덮어써 Scene 참조 그대로. Play 1회 `[CR_MENU] READY`·Console Warning·Error 0건. Unity가 새 그림으로 다시 가져왔는지는 화면으로 보지 않았다(사용자가 에디터를 클릭해 가져오기를 함).
- **수정 3(같은 날, 사용자가 01 시안 원본 이미지를 다시 보여 주며 "이런 느낌으로"):** 평면 도형이던 낮 배경을 부드러운 음영 방식으로 다시 그렸다(`bg.html` v3, 이전 v2는 `bg_day_v2.html`). 둥근 덩어리 명암(왼쪽 위 빛 방사형 그라디언트 + 옅은 면 분할), 흐린 그림자·접지 그림자(canvas `filter: blur`), 잔디 잔결 9천 획과 얼룩, 모래 입자, 얕은 물·거품 띠, 모닥불 빛 번짐(`lighter` 합성), 통나무·그루터기 원통 명암과 나이테, 판자 결, 전체 미세 입자와 soft-light 햇빛을 넣었다. 구도는 시안과 같이 왼쪽 나무 숲, 가운데 텐트와 삼각대 솥, 오른쪽 그루터기 테이블 3개와 곡선 해변이며, 메뉴 열을 위해 캠프를 조금 오른쪽으로 옮겼다. 시안 픽셀·고양이는 쓰지 않았다. 3D 렌더 수준의 질감은 손으로 그린 캔버스로는 재현하지 못한다(한계). 같은 경로에 덮어씀, Play 1회 `[CR_MENU] READY`·Console Warning·Error 0건.
- **수정 4(같은 날, 사용자 요청 "그냥 보여준 컨셉아트에서 UI만 빼줘"):** 배경을 직접 그리는 대신 프로젝트 시안 원본 `camp_restaurant_21_screens (1).zip`의 `originals/01.png`(2688×1520, 시안 README상 힉스필드 생성 원본 — 출처 구분: 프로젝트 자체 시안, 재미스미스 제공·외부 에셋 아님)를 쓰고, 그림에 박혀 있던 UI 4개(왼쪽 위 해 배지, 오른쪽 위 바구니 배지, 왼쪽 아래 조이스틱, 오른쪽 아래 잎 버튼과 그 그림자)를 지웠다. `output/tools/mainmenu/bg_from_concept.html`이 원본 복사본 `concept_01.png`를 읽어 각 영역을 둘레 화소로 다단계 확산 채우기한 뒤 잔결을 얹고, 1920×1080에 맞춰(위아래 약 3px 잘림) 저장한다. 바다 두 곳은 자국이 없고, 덤불(조이스틱 자리)·나무 잎(해 자리)은 메운 부분이 조금 매끈하다. 고양이 캐릭터는 원본 그대로 들어 있다. 같은 경로에 덮어씀, Play 1회 `[CR_MENU] READY`·Console Warning·Error 0건.
- 미검증·미확인: 각 버튼 클릭 결과(메뉴 닫힘·옵션창 열림·튜토리얼 무반응), `Room:Exit`가 실제로 앱을 끄는지(문서상 호스트 처리에 달림, 에디터에서는 변화가 없을 수 있음), 메뉴가 떠 있는 동안 키보드 단축키(E 등 상호작용) 차단 여부(이동만 막았다), 메뉴 화면 위 시스템 메뉴 버튼 `FakeMainMenu` 겹침, 모바일 해상도·선명도, 2인.

### USE-046 — 메인 카메라 후처리 안티에일리어싱 SMAA (2026-11-04)

- 상태 / 일자: Scene 컴포넌트 값 변경·Scene 저장 editor-observed, 에디터 Play(server_with_client) Client 쪽 `GameCamera`에서 값 유지 runtime-observed, Console Warning·Error 0건. 화면의 계단 감소 정도·모바일 성능은 미검증 / 2026-11-04.
- 출처 구분: **재미스미스 제공 기능이 아니라 Unity 기본 URP 컴포넌트 설정**이다(제공 실적으로 세지 않음). 재미스미스 문서에서 안티에일리어싱 설정 안내를 찾지 못했고, SecondaryCamera 문서에 "Output의 MSAA는 Render Pipeline Asset 설정을 따른다"는 언급만 있다. 사용자에게 Unity Native 사용에 따른 호환성 위험(메인 카메라 화면 전체)을 먼저 알리고 동의를 받았다.
- 원인(editor-observed): 현재 품질 단계 `High`(QualitySettings `m_CurrentQuality: 2`, Standalone·Android 기본값도 2)에 연결된 `Packages/com.unity.vulcanus.renderpipeline/RPAssets/URPAsset(High).asset`의 `m_MSAA: 1`(꺼짐, UltraHigh만 4), `GameCamera`의 `UniversalAdditionalCameraData.m_Antialiasing = No Anti-aliasing`.
- 변경: Scene `CampingRestaurant`의 `GameCamera` → `UniversalAdditionalCameraData.m_Antialiasing = Subpixel Morphological Anti-aliasing (SMAA)`, `m_AntialiasingQuality = High`(`m_RenderPostProcessing`은 원래 true). 엔진 패키지의 URP 자산과 QualitySettings는 바꾸지 않았다(패키지 갱신 때 덮어쓰일 수 있고 다른 Scene에도 영향).
- 미확인: 실제 화면의 계단 감소 정도(정지 캡처 비교 안 함), 모바일 GPU 비용, Build·Publish 실행본에서도 같은 값이 쓰이는지, 엔진이 실기기에서 카메라 설정을 바꾸는지. 더 필요하면 MSAA(파이프라인 자산)나 렌더 스케일은 엔진 패키지 쪽 변경이라 별도 판단이 필요하다.
- **추가 수정(2026-11-04, 사용자 요청 "환경설정 UI에서도 바깥 하얀 테두리 없애줘", USE-044 옵션창):** 옵션창이 쓰는 자체 제작 PNG 12장 — `Fit/Fit_CR_OptionsWindow`·`OptionsButton`(톱니)·`OptTab_Pink/Yellow/Green`·`OptClose`·`OptSliderBg`·`OptSliderHandle`·`Save`·`Reset`, `Pastel_Switch_On/Off` — 에서 갈색 외곽선 바깥의 흰 테두리를 가장자리부터 채우기 방식으로 투명하게 지우고 같은 파일에 덮어썼다(GUID·Scene 참조 그대로). 지운 화소가 불투명 화소의 35%를 넘으면 건너뛰는 안전장치를 두었고, `OptRow`·`OptSliderFill`은 흰 테두리가 없어 그대로다. 어두운 바탕 미리보기에서 속 채움이 남아 있음을 확인했다. `Pastel_Switch_*`는 Scene에서 옵션창 스위치 3개만 참조한다. 사용자 에디터 포커스로 다시 가져온 뒤 Play 1회 `[CR_MENU] READY`·Console Warning·Error 0건. 옵션창을 열어 본 화면 확인은 아직 안 했다.

### USE-047 — PlayerCameraController 자유 시점(3인칭 Orbit·드래그 회전·줌) (2026-11-04)

- 상태 / 일자: Lua 패치·문법 검사 통과(`isValid: true`), 에디터 Play 1회 `[CRCAMP_UI] READY`(카메라 설정 다음 로그)·Console Warning·Error 0건. 실제 드래그 회전·휠 줌 화면 동작은 MCP로 입력할 수 없어 사용자 확인 대기, 모바일 터치 드래그·핀치 미확인 / 2026-11-04.
- 출처: 재미스미스 제공 `PlayerCameraController`(Scene `PlayerCamera`)의 공식 Lua API(docs-confirmed): `SetThirdPersonControl(Orbit)`, `SetLookInputMode(Drag)` — 문서상 "UI 밖에서 시작한 우클릭 드래그로 회전", `SetCameraRotationSpeed`, `SetZoomSpeed`(휠·핀치), `SetDistanceRange`, `SetPitchRange`, `ExitTopView`, `SetDistanceImmediate`, `SetPitch`, `SetFov`.
- 변경(`CRGameplayClient.lua`, contentHash `6895127c…`, 1900행, 최상위 local 추가 없음): 기존 "탑뷰 45°·회전 속도 0·줌 속도 0" 잠금을 3인칭 Orbit으로 바꿨다. 회전 속도 (1,1), 줌 속도 0.6, 거리 범위 5~26(시작 12), Pitch 범위 15~75°(시작 45°), FOV 38. 최소 거리 5는 1인칭 진입 거리보다 커서 줌으로 1인칭이 되지 않는다. 캐릭터는 이동 방향을 바라보고 이동은 카메라 기준이 된다(Orbit).
- 유지: 시간대 연출 컷(아침 전경 `CR_CampCamera`, 영업 시작 `CR_OpenCamera`, 정산 `CR_RestCamera`)은 우선순위가 높아 그 순간에는 고정 화면이 잠깐 화면을 가져간다. 작업 패널 중 카메라를 건드리지 않는 규칙도 그대로다(패널 위에서 시작한 드래그는 회전하지 않음).
- 영향·미확인: 18번 레벨·카메라 설계의 "고정 구도" 전제가 평소 화면에서는 풀렸다. 카메라가 돌아가면 배지 투영(`shotConfig.badges`)은 매 프레임 다시 계산하므로 따라가지만, 시안 01 구도 기준으로 둔 캠프 배치가 다른 각도에서 어떻게 보이는지, 벽·나무 뒤로 카메라가 들어갈 때(Collision 설정)는 확인하지 않았다.
- **추가 수정(2026-11-04, USE-033 고양이 캐릭터, 사용자 보고 "점프하고 착지하면 캐릭터가 땅에 파고 든다"):** 원인 — 고양이 클립은 Humanoid(`animationType: 3`)인데 `SuriyunCat.overrideController`가 Jump만 바꾸고 기본 컨트롤러(`Generic_Avatar_Body`)의 `Jump_Falling`·`Jump_Landing`·`FallingDown`·`Rise`·`P_Bounce_Jump`는 `com.v.gameframework.resources` Penguin 폴더의 빈 자리표시 클립(위치·회전 곡선 0개) 그대로였다. Humanoid가 빈 클립을 재생하면 몸통 높이가 0이 되어 모델만 허리까지 내려앉는다. runtime-observed: 사용자가 파묻힌 상태로 멈췄을 때 Character 위치는 점프 전과 같은 (−7, 0, 1)로 물리 몸은 땅 위였다. 수정 — 교체 목록에 5개 항목 추가: Jump_Falling·FallingDown·P_Bounce_Jump → `Anim_Chibi@Jump`, Jump_Landing·Rise → `Anim_Chibi@IdleA`(기존 항목과 같은 클립 fileID 재사용). 이 에셋을 편집하는 MCP 도구가 없어 YAML 목록을 직접 수정했다(Unity 기본 AnimatorOverrideController 자산). 사용자 에디터 포커스로 다시 가져온 뒤 Console Warning·Error 0건, Play에서 사용자가 점프·착지 후 땅 위에 서는 것을 확인(2026-11-04). 남은 빈 슬롯(Attack·Hit·Death·DashAttack_*·Custom*Slot)은 이 게임에서 쓰지 않아 그대로 두었고, 쓰게 되면 같은 문제가 생긴다.
- **추가 수정(2026-11-04, USE-045 메인 화면, 사용자 요청 "버튼 배경 없이 글자만"):** 메뉴 버튼 5개의 판 그림을 없애고 글자만 보이게 했다. 처음에는 TMP 글자에 재미스미스 제공 Katuri 외곽선 프리셋 `Katuri_Merged_Outline_Brown.mat`(같은 글꼴 아틀라스)을 `m_sharedMaterial`로 지정했고 Scene 저장까지는 남았으나, 에디터 Play의 Client 쪽 실행본에서 다시 읽으니 `Katuri_Merged_SDF Material`(기본값)로 바뀌어 외곽선이 실행 중에 나오지 않았다(runtime-observed, 원인 미확인 — 실행 시 UI 생성 경로가 글꼴 기본 머티리얼로 되돌리는 것으로 추정). Lua 문서(TMP_Text)도 text·color만 공개한다. 그래서 제목 로고와 같은 방식으로 Katuri 글꼴 + 크림색 채움 + 갈색 외곽선 + 그림자를 그린 글자 그림 `UI/MainMenu/MainMenu_Label_Single/Coop/Settings/Tutorial/Exit.png`(560×132, 버튼의 2배, `output/tools/mainmenu/labels.html?t=…`)를 만들어 각 버튼 RawImage에 넣고, Button Target Graphic을 그 RawImage로 되돌려 눌림 색 변화를 유지했다. TMP 글자는 투명(알파 0)으로 숨겼다(문구·Lua 참조 유지). 클릭 영역은 버튼 사각형 전체(RawImage raycast)다. 이전 판 그림 `MainMenu_Btn_*.png`는 이제 쓰지 않는다. Scene 저장 `saved: true`, Play Client 실행본에서 글자 그림·색 유지 확인, Console Warning·Error 0건. 실제 화면 가독성은 사용자 확인 대기.

### USE-048 — Kenney 참고 섬 구조를 제공 지형 블록·물·다리·소품으로 재구성한 `CampIsland.unity` (2026-11-04)

> **2026-11-05 변경:** CampIsland는 튜토리얼 맵이 되었다. 이 항목의 제공 블록판 배치는 **USE-051(KawaiiLand판)로 교체**되었다. 아래는 이전 판의 기록이며, 생성기와 좌표표는 `output/level-design/archive/`로 옮겼다.

- 상태 / 일자: **Scene 파일 생성만 완료, 에디터 미확인** / 2026-11-04 / 사용자 요청 "이 레벨 구조로 원래 쓰던 씬에서 쓴 애셋으로 구성해줘".
- 출처·종류: `CampingRestaurant.unity`에 이미 배치돼 있던 원본만 재사용(새 도입 없음). 재미스미스 제공: `Ground_Grass_Rect`·`Ground_Sand_Rect`·`Ground_Grass_Slope`·`Ground_Sand_Cylinder`·`WaterVolume`·`Bridge_Board`·`Fence_Arch`·`Flag_Pole`·`Tree_Oak`·`Bush_Round_L`·`Flower_Yellow_L`·`Rock_Long`·`Rock_Round`·`Stump`·`Stump_Moss`·`Crate_Wood`·`Barrel_Oak`·`Stove`·`Board_Notice`(`HealingForest/Environment/...`). 외부 에셋: `ImportAssets/Tree_Birch`·`Bush_Round_S`·`Rock_Flat_Moss`·`Grass_BroadLeaf_S`. 자체 제작: `Models/Work/CampTent.obj`. 제공 실적 합산에서 외부·자체분은 제외한다.
- 적용 위치: 새 Scene `Assets/Vulcanus/MyAssets/HealingForest/Scenes/CampIsland.unity`(guid `57b6a5b6df9c85efb277b6bb843db654`), 루트 `CampIsland` 아래 Terrain·Cliffs·Water·Paths·Camp·Farm·Pen·Trees·CliffTops·Beach 10개 그룹, Prefab 인스턴스 124개(원본 24종). `KenneyIsland.unity`와 같은 월드 좌표(1타일 = 2 m)라 두 Scene을 겹쳐 비교할 수 있다. 좌표표 `output/level-design/archive/2026-11-04_camp_island_layout.csv`, 생성 스크립트 `output/level-design/archive/2026-11-04_gen_camp_island.ps1`, 메시 크기 측정 도구 `output/tools/fbxbounds_v2.ps1`(바이너리 FBX 정점 파서, 기존 `fbxbounds.ps1`은 그대로 둠, `Ground_Grass_Rect` 95.77×20×65.97로 검산).
- 활용 아이디어(Kenney → 제공 원본 대응): 해변·잔디 플랫폼 → `Ground_Sand_Rect`(x −15~18·z −14~12, 두께 0.3, 윗면 0)·`Ground_Grass_Rect`(x −13~13·z −10~10, 두께 1, 윗면 1); 절벽 1·2단 → `Ground_Grass_Rect` 블록 5개(1단 x −9~9·z 5~9 윗면 3, 2단 x −9~5·z 7~9 + x −9~−1·z 5~7 윗면 5)의 옆면을 절벽으로; Kenney 계단 → `Ground_Grass_Slope`(x 5~7·z 5~7, 2 m 상승, 높은 쪽 +z); 동굴 → `Rock_Long`·`Rock_Flat_Moss` 바위 무리로 대체; 폭포·강·호수 → `WaterVolume` 8개(2단 수원 x 1~3·z 7~9 수면 5.1, 세로 슬랩 2개, 1단 턱 수면 3.1, 강 3구간·호수 x −7~−3·z −9~−5 수면 1.1, 원본과 같이 바닥 +0.1); 다리 → `Bridge_Board` 2개(원본과 같은 0.27×0.25 배율, 길이 4 m); 흙길 → `Ground_Sand_Rect` 5 cm 슬랩 6장(윗면 1.05); 울타리 텃밭 → `Fence_Arch` 문 + `Ground_Sand_Cylinder` 납작 이랑 3개 + 꽃·덤불·풀 작물 + 돌 테두리; 앞쪽 우리 → `Rock_Round` 돌 테두리 + `Stump`; 텐트 → `CampTent.obj`; 모닥불 → `Stove` 0.7 + `Rock_Round` 8개 테두리(USE-043 방식); 장작 → `Crate_Wood`; 벤치 → `Stump_Moss`; 간판 → `Board_Notice`; 오벨리스크 → `Flag_Pole` 1.5배; 야자수 → `Tree_Oak`; 소나무 → `Tree_Birch` 0.8~1.1.
- 생성 방법: USE 4절 Kenney 항목과 같은 템플릿 복사 방식. 각 Prefab의 루트 GameObject·Transform fileID는 `.prefab` 파일에서 읽었고(`SceneTable.prefabList` 형식은 CampingRestaurant의 기존 항목과 일치 확인), `CampTent.obj`는 모델 공통 ID(`919132149155446097`/`-8679921383154817045`)를 쓴다.
- 미확인·주의: 에디터에서 아직 열지 않았다(작성 시점 Palette 검색 0건). 비탈 높은 쪽 방향(+z)은 USE-043 R2 캡처에서 유추한 값, `Stove` 크기는 FBX 6.1 형식이라 측정 못 함(원본 배율 0.7 그대로), `CampTent.obj` 입구 방향·`Bridge_Board` 난간 방향·물 슬랩이 블록 면과 겹쳐 보이는지는 화면 확인 필요. 게임 Lua·구역·스테이션·스폰과는 연결하지 않았다(레이아웃 전용).

### USE-049 — 섬 구조도 v1의 3D 블록아웃 `CampIsland_v2.unity` (2026-11-04) — **제거됨**

> **2026-11-05 제거:** 사용자 결정("CampIsland_v2는 사용 안 할 거야 제거해줘")으로 Scene·meta·생성 스크립트·좌표표를 삭제했다. 구조도 v1의 구역은 USE-050 `KawaiiIsland_v3`가 이어받는다. 아래 경로의 파일은 더 이상 없다.

- 상태 / 일자: **Scene 파일 생성만 완료, 에디터 미확인** / 2026-11-04 / 사용자 요청 "3d로"(구조도 v1 → 3D).
- 기준: [섬 구조도 v1](../output/level-design/design/2026-11-04_level-structure-v1.md)(A~AD × 1~32, 60×64 m, `x = 2i − 19`, `z = 2r − 25`, 해변 −1.5 / 캠프 0 / 언덕 +1.5). 구조도의 칸을 그대로 월드 좌표로 옮겼다.
- 출처·종류: USE-048와 같은 원본(재미스미스 제공 지형 블록·WaterVolume·Bridge_Board·Fence_Arch·Flag_Pole·Tree_Oak·Bush_Round_L·Flower_Yellow_L·Rock_*·Stump·Stump_Moss·Crate_Wood·Barrel_Oak·Stove·Board_Notice) + 제공 `Awning`(노점·조리대 차양)·`Board_Display`(메뉴판·집 간판)·`Table_Dining`(0.01 배율, 홀 테이블) 추가. 외부: `Tree_Birch`·`Bush_Round_S`·`Rock_Flat_Moss`·`Grass_BroadLeaf_S`. 자체: `CampTent.obj`(텐트·집·해변 야영), `BeachClam.obj`·`FishShadow.obj`·`HerbLeaf.obj`(채집 지점 표식). 인스턴스 256개(원본 30종), 루트 `CampIsland_v2` 아래 Terrain·Hills·Water·Paths·Plaza·Camp·Kitchen·Farm·Hill·Beach·Forest.
- 지형 구성: 1단 바닥을 **강·연못을 비워 둔 블록 8조각**(남쪽·캠프·동쪽 턱 2·서쪽 기초·북쪽 둑·연못 북·북쪽 기초)으로 깔고, 강바닥 블록(윗면 −1.0) 위에 WaterVolume(수면 −0.4)을 놓아 실제로 파인 물길을 만들었다. 2단 언덕은 집 언덕 3조각(계단 자리 비움)+숲 언덕, 비탈 3개(`Ground_Grass_Slope`: 계단 L24~M25 북쪽 오름, R3 A17~B18 북쪽 오름, R2 T13~U14 동쪽 내림 Y −90°). 해변은 0단 모래 블록 2조각 + 하구 바닥, 바다는 WaterVolume 44×1×100(수면 −1.8), 템플릿 바닥 `Plane`은 y −3으로 내렸다. 쌍폭포·계단 폭포·여울은 세로 WaterVolume 슬랩, 2단 수원 못 3개.
- 시설: 입구 아치·표지판·깃발 말뚝, 광장 노점(Awning+상자+통)·게시판·벤치·깃대, 캠프 흙바닥·텐트·모닥불(Stove+돌 8)·그루터기 4·러그·줄조명 말뚝, 홀 테이블 4(각 의자 2), 메뉴판·전달대, **조리대 블록**(석쇠 Stove·솥 Stove+통·손질대 상자·저장 상자 2·재료함 통·찻주전자 통·장작·차양), 텃밭(문 아치·이랑 3·작물·펌프·마차·통·말뚝 울타리), 집 언덕(집 = CampTent 2×1.6×1.7·간판·꽃밭·큰 나무 Tree_Oak 2배·손님 집터 3 = 말뚝 4+깃발·과수 4·전망대 상자+깃발·그네 벤치), 연못 물고기·꽃, 해변 조개 3·물고기 2·야자(Tree_Oak)·해변 야영·부두 데크·등대 섬(Flag_Pole 2.5배+Rock_Long).
- 파일: `Assets/Vulcanus/MyAssets/HealingForest/Scenes/CampIsland_v2.unity`(guid `ec35b7bf8ba74429d3475c3ec10caafe`), 좌표표 `output/level-design/2026-11-04_camp_island_v2_layout.csv`, 생성 스크립트 `output/level-design/2026-11-04_gen_camp_island_v2.ps1`. 생성 방식은 USE-048와 같다(템플릿 복사 + PrefabInstance YAML, SceneTable 등록).
- 미확인·주의: 에디터에서 아직 열지 않았다. 비탈 방향·물 슬랩 겹침·블록 이음새 틈·캐릭터 통행(다리·계단)·`Table_Dining` 0.01 배율 높이는 화면 확인 필요. 등대·야자수·펌프·마차는 대체 소품이다. 게임 Lua·구역·스테이션·스폰은 연결하지 않았다. `GameDefinition` 실행 Scene은 바꾸지 않았다(에디터가 Scene을 열 때 바꾸므로 테스트 전 CampingRestaurant를 다시 연다).

### USE-050 — KawaiiLand Demo 지형 위에 섬 구조도 v1 구역을 다시 배치한 `KawaiiIsland_v3.unity` (2026-11-05)

- 상태 / 일자: **Scene 파일 생성만 완료, 에디터 미확인** / 2026-11-05 / 사용자 요청 "현재 demo맵 기준으로 섬 구조도 v1의 내용을 넣고 싶어. 배치도를 다시 짜줘"(선택: Demo 지형 확장 + Scene 생성).
- 출처·종류 구분: **외부 에셋** KawaiiLand(`Assets/Vulcanus/MyAssets/ImportAssets/KawaiiLand`, 재미스미스 제공 아님 — 제공 실적에서 제외). 지형 타일 `Tile_Grass_plane`·`Cliff_Edge_1`·`Cliff_Corner_outside`·`Cliff_corner_inside`, 길 `Tile_road*`·`Tile_crossroads_4`, `Bridge`, `WoodFence`, `TreeStump`·`Box`·`Branch_*`·`TreeHollow_01`, 나무·과일나무 7종·덤불·꽃·풀·버섯·바위, Demo의 밭·작물·ToonWater 해수면. **재미스미스 제공**: `Ground_Sand_Rect`(해변 2조각), `Ground_Grass_Slope`(계단 비탈 3), `WaterVolume`(쌍폭포·계단 폭포 세로 슬랩·수원 8), `Fence_Arch`(입구), `Flag_Pole`(광장 깃대·손님 집터·전망대·등대 2.5배), `Rock_Long`(등대 바위), `Stump_Moss`(모닥불 자리·그네·낚시 자리), `Crate_Wood`·`Barrel_Oak`·`Stove`(노점·조리대 석쇠·솥·저장·재료함·찻주전자, 모닥불), `Awning`(노점·조리대 차양), `Board_Notice`·`Board_Display`(게시판·표지판·메뉴판·집 간판), `Table_Dining`(홀 테이블 4, 0.01 배율). **자체**: `CampTent.obj`(텐트·주인 집·해변 야영), `BeachClam.obj`·`FishShadow.obj`·`HerbLeaf.obj`(채집 지점 표식).
- 활용 아이디어: 제공 지형 블록으로는 Kawaii 1 m 계단 절벽을 낼 수 없어 지형은 Kawaii 타일을 쓰고, Kawaii에 없는 기능만 제공 원본으로 메웠다. 단 사이 통행은 제공 비탈, 폭포·수원은 제공 WaterVolume 세로 슬랩, 모래 해변은 제공 모래 블록, 식당 시설은 제공 조리·가구 소품을 쓴다. 조리대 블록·홀 테이블·모닥불 구성은 USE-049와 같고, 1 m 칸에 맞춰 촘촘히 줄였다.
- 적용 위치: Demo 좌표계(1칸 1 m, x −14~53·z −14~53). 1단 윗면 0 / 2단 +1 / 3단 +2, 해수면 −0.3. 구역별 칸은 [배치도](../output/level-design/kawaii/kawaiiisland_v3-layout.md)와 [지도](../output/level-design/kawaii/kawaiiisland_v3_map.png)에 있다. 인스턴스 3379개(원본 86종). 루트 `KawaiiIsland_v3` 아래 Terrain_L1~L3·Water·Paths·Demo_Farm·Demo_Nature·Plaza·Camp·Kitchen·Bank·Hill·ForestHill·Beach·Islet.
- 생성 방식: `output/level-design/kawaii/gen_kawaii_island.ps1`. Demo.unity를 파싱해 높이맵·소품 월드 좌표를 얻고, 구역 편집 후 지형을 다시 깐다. 이때 높이와 이웃 8칸이 Demo와 같은 칸은 Demo 조각을 그대로 쓰고, 나머지는 Demo에서 측정한 절벽 회전 규칙으로 깐다. 이후 USE-048와 같은 템플릿 복사 + PrefabInstance YAML + SceneTable 등록을 거친다. 좌표표 `output/level-design/kawaii/kawaiiisland_v3_layout.csv`.
- 검증 근거: 규칙 자체 검사에서 Demo 조각 1212개 중 1112개를 재현했다(나머지 100개는 Demo가 안쪽 모서리 대신 평지를 둔 칸이며, v3에서는 Demo 원본을 유지). 생성 시 미해결 지형 0칸. 에디터 Palette 검색은 0건이었다(파일을 다시 읽기 전).
- **배율 수정(같은 날, 사용자 플레이 피드백 "캐릭터와 맵의 크기 비율이 맞지 않아"):** 1칸 = 1 m 상태에서 캐릭터가 다리 절반 크기였다. 생성기 `-MAPK 2`로 다시 만들어 지형·Kawaii 원본·제공 모래·비탈·물을 2배로 키웠다(1칸 2 m, 단 높이 2 m, 바다 −0.6). 제공 가구·조리 소품·자체 텐트·채집 표식은 원래 크기로 두고, 소품 사이 간격만 실제 미터로 유지했다. 집은 3.2배, 등대 깃대는 4배로 키웠다. 재생성 전 에디터 저장본(`tableHash` 포함)은 덮어썼으므로, 다시 열고 `scene_save`를 해야 한다.
- 미확인·주의: 화면·통행 미확인. 높이 기준은 Demo 소품 배치에서 역산했다. Kawaii와 제공 원본의 화풍 차이, 비탈·물 슬랩과 절벽 면의 맞물림, 부두 높이를 확인해야 한다. 랜턴은 미배치. 게임 Lua·구역·스테이션·스폰은 연결하지 않았다. 열고 나서 `scene_save` 1회 필요.

### USE-051 — 튜토리얼 맵 `CampIsland.unity`를 KawaiiLand 애셋으로 재구성 (2026-11-05)

- 상태 / 일자: **Scene 파일 재생성 완료, 에디터 화면 미확인** / 2026-11-05 / 사용자 요청: "CampIsland는 튜토리얼 맵으로 사용할 예정. KawaiiIsland_v3에서 사용하고 있는 애셋으로 교체해줘".
- 출처·종류: USE-050과 같다. **외부** KawaiiLand: 지형 타일·절벽, 길 타일(자동 회전), `Bridge` 2, `WoodFence`(텃밭·우리), `Farmland_05` 6칸 + 작물 6종, 나무·덤불·꽃·풀·바위·버섯, ToonWater 해수면. **재미스미스 제공**: `Ground_Sand_Rect`(해변 4띠), `Ground_Grass_Slope`(1단 → 2단 비탈), `WaterVolume`(수원 2, 세로 폭포 2), `Fence_Arch`(입구·텃밭 문), `Flag_Pole`, `Stump_Moss`, `Crate_Wood`, `Barrel_Oak`, `Stove`(모닥불), `Board_Notice`. **자체**: `CampTent.obj`, `FishShadow.obj`, `BeachClam.obj`.
- 활용 아이디어: USE-048의 케니 참고 구도(뒤쪽 2단 절벽, 2단 폭포, 강 3구간, 호수, 다리 2, 캠프·텃밭·우리, 해변)를 그대로 유지했다. 블록 옆면을 쓰던 절벽은 Kawaii 1칸 2 m 계단 절벽으로 바꿨다. 높이는 원본 해변 0 / 잔디 1 / 절벽 3·5에서 해변 −0.3 / 1단 0 / 2단 2 / 3단 4로 옮겼다. 흙 이랑은 Kawaii 밭 타일과 작물로, 돌 테두리는 나무 울타리로 바꿨다. 칸 좌표 c = (원본 world + 1) / 2이므로 원본의 홀수 m 경계가 칸 경계와 맞는다.
- 적용 위치: `Assets/Vulcanus/MyAssets/HealingForest/Scenes/CampIsland.unity`(guid 유지 `57b6a5b6df9c85efb277b6bb843db654`). 인스턴스 297개(원본 49종). 루트 `CampIsland` 아래 Terrain_L1~L3·Water·Paths·Camp·Farm·Pen·Nature·Beach.
- 생성 방식: `output/level-design/kawaii/gen_kawaii_island.ps1 -Layout CampIsland`. 배치는 `kawaii/layout_campisland.ps1`, 결과는 `kawaii/campisland_map.png`·`campisland_layout.csv`. 재생성 전 Scene(제공 블록판, 에디터 저장본)은 작업용 임시 폴더에 백업했다.
- 검증 근거: 생성 로그에서 미해결 지형 0칸, 정리 1칸(비탈 홈 옆 2단 칸 (4, 3)이 폭 1칸이라 1단으로 내림). 첫 생성에서 섬 전체 아래에 깐 모래(−0.3)가 바다 수면(−0.6)보다 높아 강·호수 칸이 모래로 막히는 것을 지도에서 발견했다. 모래를 섬 바깥 4띠로 나눠 고쳤다.
- 미확인·주의: 에디터 화면·통행 미확인. 2단 → 3단 통로는 없다(원본처럼 배경 절벽). 튜토리얼 Lua·구역·스폰은 아직 연결하지 않았다. 열고 나서 `scene_save`를 1회 해야 한다.

### USE-052 — CampingRestaurant 게임 기능을 `KawaiiIsland_v3`로 이전 (2026-11-05)

- 상태 / 일자: **Scene 파일 생성 완료, 에디터·플레이 미확인** / 2026-11-05 / 사용자 요청: "CampingRestaurant에 있는 기능들을 KawaiiIsland_v3 맵에서 사용할 수 있게 이전해줘".
- 출처·종류: 새 원본 도입 없음. CampingRestaurant에 이미 있던 제공·자체 구성(USE-001~042의 ScriptObject·UI·소품·카메라 구도)을 그대로 옮겼다.
- 방식: `output/level-design/kawaii/gen_kawaii_island.ps1`(기본 `-Layout KawaiiIsland_v3`)이 `CampingRestaurant.unity` YAML을 바탕으로 쓴다.
  - 지우는 것은 `CR_Level` 하위 트리(GameObject·Component·PrefabInstance·stripped 객체 195블록)뿐이다. 나머지 루트(VServices와 CR UI, CR_Foundation, CR_Camp, InventoryManager, DatastoreManager, GameCamera·PlayerCamera, 낮·밤 조명)는 fileID를 그대로 유지하므로 노출 변수 연결도 그대로 남는다.
  - 생성 결과를 검사해, 정의되지 않은 지역 fileID 참조가 0건임을 확인했다(CR 원본도 0건).
- 위치 결정: v3 섬 전체를 월드 (−55, −22) m 옮겨 v3 캠프 구획을 CR 캠프 좌표(x −16~6, z −6~12)에 맞췄다. 그래서 CR Lua(`CRGameplayClient`·`CRCookingRules`·`CRCampingSession`)의 하드코딩 좌표와 저장된 테이블 `layout`을 바꾸지 않았다. 스폰 (−7, 0.3, 1), 구역 중심 (−5, 3), 손님 입장점 (−5, −11)은 모두 v3 캠프 1단 땅 위에 온다.
- 보정: 물고기 지점 2곳은 x 17 → 23(바다 안), 조개 지점 3곳은 y −1.5 → −0.3(v3 모래 윗면)으로 옮겼다. 생성기에서 처리하므로 재생성해도 유지된다. v3의 임시 캠프·조리대 소품은 생성하지 않는다.
- 시작 Scene: 작업 트리의 `GameDefinition.asset`과 `GF_User_Scene` Addressable은 이미 KawaiiIsland_v3를 가리킨다(미커밋). `GF_User_Config`에서 빠진 CR 의존 원본은 에디터가 이 Scene을 열고 저장할 때 다시 채우는지 확인이 필요하다.
- 미확인·주의:
  - 에디터에서 다시 불러와 `scene_save` 1회, 콘솔 오류 확인이 필요하다.
  - 플레이에서 채집·조리·서빙·저장·테이블 배치를 확인해야 한다.
  - 해변·숲 구도 카메라는 CR 좌표 그대로다. 구도 전환 경계 `beachX 6.5`·`forestX −16.5`와 v3 해변(x 9부터)이 약간 어긋난다.
  - 섬이 2 m 단이라, 서버 도달 판정 `|dy| < 3`은 1단 차이에서만 통과한다.
  - **생성기를 다시 돌리면 에디터에서 직접 고친 내용이 사라진다.** 이후 수정은 생성기에 반영하거나, 생성기를 더 돌리지 않기로 정한 뒤 에디터에서 한다.

### USE-053 — 캠프 좌표를 Scene 마커로 이전, 테이블 칸 배치 (2026-11-05)

- 상태 / 일자: **Lua·Scene 적용, 격리 테스트 통과, 에디터 Play 미검증** / 2026-11-05 / 사용자 요청: "Lua에 하드코딩된 조리대·테이블 배치 범위·손님 입장로·구역 중심 좌표를 하드코딩하지 않는 구조로 바꾸고, 테이블 배치는 마감 때 직접 바꿀 수 있게, 셀 형식으로".
- 출처·종류: 새 제공 원본 도입 없음. 제공 기능 활용은 빈 `WorldObject`(Scene 마커), `World:Find`·`GameEntity:GetChildren`·`lossyScale`(마커 읽기), `UIObject` + `Raw Image`(칸 타일), `UIService:Instantiate`·`SetParent`(타일 복제)다. 격자 규칙·배치 판정은 자체 Lua다.
- 활용 아이디어: 레벨을 옮기거나 넓힐 때 Lua를 고치지 않고 Scene에서 마커만 움직인다. 플레이어는 마감 정산의 "식당 개선 → 테이블 배치"에서 칸 보드를 눌러 테이블을 칸 단위로 옮긴다. 테이블 2칸과 손님 자리 2칸이 함께 보여서, 회전하면 손님이 서는 쪽이 바뀌는 것을 바로 알 수 있다.
- Scene 마커 (`KawaiiIsland_v3`, editor-observed, 저장 완료):

| 마커 | 위치 / scale | 뜻 |
|---|---|---|
| `CR_Camp/CR_Layout/CR_TableHall` | (−5, 0, −2) / (18, 1, 8) | 홀 격자. 위치 = 중심, scale x·z = 크기(m). 칸 2 m → 9열 × 4행 |
| `CR_Camp/CR_Layout/CR_TableBlock` | (−5, 0, −2) / (2, 1, 8) | 배치 금지 상자(가운데 통로 H열). 같은 이름으로 여러 개 둘 수 있다 |
| `CR_Camp/CR_Layout/CR_GuestEntry` | (−5, 0, −11) | 손님 입장 시작점 |
| `CR_Camp/CR_ZoneBeach` | (36.5, 0, 17) / (60, 1, 140) | 해변 구도 상자(x ≥ 6.5와 같은 범위) |
| `CR_Camp/CR_ZoneForest` | (−51.5, 0, 17) / (70, 1, 140) | 숲 구도 상자(x ≤ −16.5와 같은 범위) |
| `CR_Camp/CR_ZoneCampInner`·`Outer` | 기존 (−5, 0, 3) / (10, 1, 8)·(11.5, 1, 9.5) | 캠프 타원. 위치 = 중심, scale = 반경. 값은 그대로이고 이제 Lua가 실제로 읽는다 |
| `…/CR_Panel/CR_Cell` | UIObject 64 × 64 + Raw Image(Raycast 끔) | 칸 보드 타일 원본. 클라이언트가 칸 수만큼 복제한다 |

- Lua 변경:
  - `CRCookingRules`: `defaultTables`의 월드 좌표와 `placementBlockers` 원 8곳을 지웠다. `cellSize=2`, `tableSpan=2`, T2 = "T1에서 동쪽 3칸"(`dCol=3`)만 남는다. 격자 함수 `Grid`·`TableCells`·`BlockedCells`·`PlacementOk`·`FirstFree`를 추가했다.
  - `CRCampingSession`: `PlaceTable`이 `col`·`row`·`rotation`을 받는다. `metadata.layout[key]`는 `{col,row,rotation}`이 기준이고 `x`·`z`는 불러올 때마다 현재 Scene 격자에서 계산한다. 예전 저장본의 미터 좌표는 가장 가까운 칸으로, 겹치면 첫 빈자리로 옮긴다.
  - `CRGameplayServer`: `CR_Layout` 마커를 읽어 세션(`d.Layout`)과 스냅샷(`state.layout`)으로 보낸다. 조리대·재료함·메뉴판 앵커가 있는 칸은 자동으로 금지된다. 읽기 실패는 `pcall`로 막아 세션 시작을 멈추지 않는다.
  - `CRGameplayClient`: `zoneConfig`의 중심·반경·해변/숲 경계, 배치 지도 매핑, 기본 커서, 손님 입장점, 테이블·손님 높이 0을 지웠다. 구역은 마커에서, 나머지는 `state.layout`에서 읽는다. 배치 창은 칸 보드(갈색 = 테이블, 연갈색 = 손님 자리, 어두움 = 금지, 초록/빨강 = 고르는 자리)다.
- 배치 규칙: 테이블은 길이 방향 2칸을 차지하고, 좌석이 서는 칸(0°는 남쪽 2칸, 90° 서쪽, 180° 북쪽, 270° 동쪽)까지 비어 있어야 한다. 예전 "테이블 사이 3.2 m" 규칙을 대체한다.
- 마커가 없는 Scene: 서버가 `[CRCAMP] LAYOUT_MISSING`을 남긴다. 테이블은 저장된 미터 좌표를 그대로 쓰고 배치 명령은 `PLACEMENT_UNAVAILABLE`로 거절된다. 구역 마커가 없으면 그 구역 판정만 꺼진다.
- 검증 근거: 격리 Lua 테스트 캠핑 84건(배치 관련 3건 개정, 1건 추가)·영속성 43건 통과. `luac -p` 4개 파일 통과(클라이언트 200 지역 변수 한도 포함). `lua.check_syntax` 유효. Scene 마커 transform read-back 일치, `scene.save` 완료.
- 미확인·주의:
  - **에디터 Play에서 확인하지 않았다.** 서버 스크립트의 `World:Find`·`typeof`, `UIService:Instantiate` 뒤 `SetParent`로 패널 아래에 타일이 붙는지, 칸 보드의 실제 화면 배치·글자 겹침은 문서 확인까지다.
  - `CampingRestaurant.unity`·`CampIsland.unity`에는 마커가 없다. v3 생성기는 `CampingRestaurant.unity`를 바탕으로 쓰므로 **재생성하면 이번 마커가 사라진다**(USE-052 주의와 같다). 바탕 Scene에도 같은 마커를 넣어야 한다.
  - T1·T2 기본 자리 둘레의 고정 그루터기 의자는 테이블을 옮겨도 따라오지 않는다(이전부터 같음). 금지 칸으로 막지 않았다. 막으려면 그 자리에 `CR_TableBlock`을 추가한다.
  - 클로즈업 촬영 무대의 `1000 + …` 오프셋(화면 밖 스튜디오)은 레벨 좌표가 아니라서 그대로 두었다.
  - USE-052의 "CR Lua 하드코딩 좌표" 설명과 `kawaiiisland_v3-layout.md`의 섬 이동 근거는 이 기록 이후 더 이상 제약이 아니다.

### USE-054 — `KawaiiIsland_v3` 구조 v2: 둘러싸인 영업장·입구 길목·캠프 뒤 언덕 (2026-11-05)

- 상태 / 일자: **Scene 파일 재생성 완료, 에디터 다시 불러오기·플레이 미확인** / 2026-11-05 / 사용자 요청: "입구 광장 길목이 있고, 캠핑장 뒤에 언덕이 막혀있고 영업장 경계가 막혀있어야 한다. 테이블 배치 범위는 이 안. 폭포 애셋은 나중에. 언덕 위에는 주인 집과 손님 집."
- 출처·종류: 새 원본 도입 없음. USE-050과 같은 KawaiiLand(외부) 지형 타일·나무·울타리·길, 제공 `Ground_Grass_Slope`·`Ground_Sand_Rect`·`WaterVolume`·`Fence_Arch`·차양·게시판·깃대를 다시 배치했다.
- 활용 아이디어: 지형 자체를 벽으로 쓴다. 영업장 남쪽은 2단 숲 둔덕 두 개와 그 사이 길목, 북쪽은 언덕 절벽, 서·동쪽은 Collider가 있는 울타리다. 손님은 길목 끝의 문으로 들어와 홀 통로를 지나고, 계단은 같은 축에서 언덕 위 주인 집으로 이어진다. 테이블 배치 칸 보드의 범위가 이 울타리 선과 정확히 같다.
- 적용 위치: `output/level-design/kawaii/layout_v3_enclosed.ps1`(신규 배치 파일), `gen_kawaii_island.ps1`(`-Structure enclosed|v1`, `-PreviewOnly`, 제자리 재생성, 마커 써 넣기, CR_Camp 소품 지형 점검). 구역 표는 `kawaiiisland_v3-layout.md`의 "구조 v2".
- 생성기 변경:
  - 이미 있는 v3 Scene에서 생성 루트만 갈아 끼운다. USE-052의 "재생성하면 에디터에서 고친 내용이 사라진다"는 주의는 v3 Scene에 대해서는 해소됐다(USE-053 마커, 밤하늘 연결 유지 확인).
  - `CR_TableHall`·`CR_TableBlock`·`CR_GuestEntry`를 배치 파일의 칸 값에서 계산해 써 넣는다. 배치 범위 13 × 7칸(월드 x −18~8, z −10~4), 통로 x −6~−4.
  - 섬 오프셋 x −55 → −56(칸 경계 = 배치 칸 경계).
- Lua 보강(`CRCampingSession`): 저장본에 홀 격자 크기(`layoutGrid`)를 남긴다. 격자 크기가 같으면 저장된 칸을, 달라졌으면 저장된 미터 자리의 가장 가까운 칸을 쓴다. 이번처럼 배치 범위를 넓혀도 기존 테이블이 밀리지 않는다.
- 검증 근거: 지형 타일 규칙 정리 0건, Scene 파일 블록 9495개에서 중복 fileID 0건·정의 안 된 지역 참조 0건, USE-053 마커와 `CR_Cell` 유지. CR_Camp 직속 소품 143개 중 새 벽과 겹친 것은 자작나무 2그루(둔덕 위로 올림)와 고정 구도 카메라 2대뿐. 격리 Lua 테스트 캠핑 85건·영속성 43건 통과.
- 미확인·주의:
  - **에디터가 새 파일을 아직 다시 불러오지 않았다.** 다시 불러오기 전에 에디터에서 저장하면 이전 섬으로 덮어쓴다.
  - 플레이 통행(문 폭 1칸, 울타리가 실제로 막는지, 비탈), 화면 구도, 손님 입장 연출은 확인 전이다.
  - 쌍폭포는 자리만 표시했다(계단 양옆 절벽 면). 애셋을 받은 뒤 추가한다.
  - `CR_CloseCamera`·`CR_ForestCamera` 고정 구도는 이제 둔덕 위치에 있다. 따라다니는 카메라에서는 쓰이지 않지만 고정 구도로 돌아가면 다시 잡아야 한다.
- 실행 확인 (2026-11-05 추가, USE-053·054 공통): 사용자가 에디터에서 Scene을 다시 불러온 뒤의 Play에서 서버 로그 `[CRCAMP] LAYOUT grid=13x7 cell=2 blocked=10 blocks=1 entry=true`와 `SESSION_READY restored=true ok=true`를 확인했다(runtime-observed). 서버 스크립트의 `World:Find`·`typeof`·`GetChildren`·`lossyScale` 읽기, 새 배치 범위 13 × 7칸, 저장본 복원이 동작한다. 금지 칸 10 = 통로 7 + 허브 지점 2 + 메뉴판 1. CR Lua의 Warning·Error 로그는 0건, 구역 마커 누락 로그도 0건이다. Console에는 KawaiiLand 타일(VObject 없음)과의 충돌에서 나오는 `Collider lookup … has no VObject`·`ClientPhysicsEventRequestHandler` NullReference가 있다. 이 타일 종류는 구조 변경 전에도 맵에 있었고, 이번 변경 전후 비교는 하지 않았다. 칸 보드 화면(타일 복제)과 문·울타리·계단 통행은 아직 직접 보지 못했다.

### USE-055 — 테이블 배치 탑뷰: 홀을 위에서 내려다보며 바닥 칸에 배치, 영업 전·마감 뒤 가능 (2026-11-05)

- 상태 / 일자: **Lua·Scene 적용, 격리 테스트 통과, 에디터 Play 미검증** / 2026-11-05 / 사용자 요청: "정산 후 테이블 배치할 때 홀 탑뷰로 그리드를 표시해서 배치할 곳을 정하게. 배치는 식당 운영 중 제외하고 운영 전과 마감 뒤에 가능하게."
- 출처·종류: 제공 `FreeCameraController`의 직교(Orthographic) 렌즈, `CameraController.priority`, `Camera:WorldToScreenPoint`, USE-053의 `UIObject` + `Raw Image` 타일. 새 원본 도입 없음.
- 활용 아이디어: 추상 지도 대신 실제 홀을 수직으로 내려다보고, 바닥 칸 위에 반투명 타일을 겹친다. 다른 테이블·조리대·울타리가 그대로 보여서 "어디에 놓는지"를 눈으로 정한다. 직교 렌즈라 화면 좌표와 월드 칸이 정확히 비례한다.
- 적용 위치:
  - Scene `CR_Camp/CR_PlaceCamera`(FreeCameraController): 직교, size 15.2, 위치 (−5, 40, −4.3), 회전 (90, 0, 0). 홀 깊이 14 m가 화면 높이의 46%를 차지하고, 아래 버튼 줄을 피해 약간 위쪽에 잡힌다. editor-observed, 저장 완료.
  - 생성기: `layout_v3_enclosed.ps1`의 `$EncPlaceCam`(height·fill·lift)에서 위치와 직교 size를 계산해 써 넣는다(재생성 때 홀 범위와 함께 따라간다).
  - `CRGameplayClient`: 배치 창이 열리면 `CR_PlaceCamera` priority를 올리고(활성 구도 +20) 닫히면 내린다. 격자 두 모서리를 화면에 투영해 칸 타일을 바닥에 맞춘다. 터치한 화면 점을 같은 비례로 칸에 되돌린다. 패널 판은 숨기고 음영만 옅게 둔다. 카메라가 없으면 이전의 평면 보드로 동작한다.
  - 진입: 마감 정산 → 식당 개선 → 테이블 배치(기존)와, 영업 전 테이블 앞에서 "테이블 옮기기"(신규, 그 테이블이 선택된 채로 열림).
  - `CRCampingSession`: `PlaceTable`은 영업 중(`Business`)에만 `BUSINESS_OPEN`으로 거절한다. 12번 기획 표에 같은 결정을 적었다.
- 검증 근거: 격리 Lua 테스트 캠핑 86건(영업 전·중·마감 배치 1건 추가)·영속성 43건 통과, `luac -p` 통과, 카메라 transform·렌즈 read-back 일치, 생성기 정규식이 저장된 Scene의 카메라 위치·size 줄에 맞는 것 확인.
- 미확인·주의:
  - **Play에서 보지 못했다.** 직교 구도에서 `WorldToScreenPoint` 투영이 기대대로인지, 타일이 바닥 칸에 정확히 겹치는지, 패널 판을 숨긴 상태의 안내 글자 가독성, 구도 전환(원근 → 직교)이 끊겨 보이는 정도.
  - 마감 중에는 조이스틱이 숨어 있어 테이블 앞 진입은 영업 전에만 쓸 수 있다. 마감 뒤에는 정산 화면 경로를 쓴다.
  - 새 테이블 구매도 `PlaceTable`의 일부라 영업 전에 살 수 있게 됐다.

### USE-056 — 시작 Scene `CampIsland`에 시작 화면 오버레이 추가 (2026-11-06)

- 상태 / 일자: **Scene 적용·저장, 에디터 Play 미검증** / 2026-11-06 / 사용자 요청: "시작 씬을 CampIsland로 만들어줘. Scene 안에 들어 있는 오버레이를 동일하게 넣어줘."
- 출처·종류: 새 원본 도입 없음. 본편(`KawaiiIsland_v3`)의 시작 화면(USE-045)과 같은 자체 이미지(`UI/MainMenu/MainMenu_*.png`)와 같은 `CRMainMenu.lua`를 쓴다. 제공 기능은 `UIObject`, `Raw Image`, `Image`, `Button`, `Aspect Ratio Fitter`, `ClientScriptObject`다.
- 배경: Lua로 Scene을 전환하는 공식 기능을 찾지 못했다(20번 A-01). 그래서 시작 화면은 시작 Scene 안에 직접 있어야 한다. 프로젝트의 실행 Scene은 `CampIsland`다(`GameDefinition`·`GameFrameworkManifest`의 `_sceneName`, 커밋 전 변경).
- 적용 위치(editor-observed, 저장 완료): `VServices/UIEditorOffset/UIService/AnchoredCanvas/CR_MainMenu` 아래에 `CR_MenuBg`(배경, Envelope Parent 16:9), `CR_MenuTitle`(왼쪽 위 500 × 180), 버튼 `CR_MenuSingle`·`Coop`·`Settings`·`Tutorial`·`Exit`(280 × 66, x 320, y −270부터 82 간격). Scene 루트에 `CR_MainMenuClient`(ClientScriptObject, `CRMainMenu.lua`, 노출 변수 `Menu`·버튼 5개 연결, `Gameplay`는 비움).
- 본편과 다른 점: 버튼의 보이지 않는 글자 자식(`Text (TMP)`, 알파 0)은 만들지 않았다(글자는 버튼 이미지에 그려져 있다). 바탕 `Image`에 기본 스프라이트를 넣지 않았다(단색이라 보이는 차이 없음). 스크립트 객체가 `CR_Client` 아래가 아니라 Scene 루트에 있다.
- 동작: 싱글·협동은 메뉴를 닫고 `CampIsland`에서 시작한다. 튜토리얼 버튼은 동작이 없다(스크립트 그대로). 설정은 `CampIsland`에 게임플레이 스크립트가 없어 열리지 않는다(`OPTIONS_UNAVAILABLE` 로그). 나가기는 같다.
- 생성기: `CampIsland`도 이미 있는 Scene에서 생성 루트만 갈아 끼우도록 바꿨다(이 메뉴를 재생성 때 지키려고). **이 경로는 아직 실행해 보지 않았다.**
- 미확인: Play에서 메뉴 표시, 조이스틱·점프 버튼 등 기본 UI가 메뉴 위에 보이는지, 버튼 동작.

### USE-057 — 손님 대기줄: 입구에 줄 서고 빈 테이블을 하나씩 채움 (2026-11-06)

- 상태 / 일자: **Lua 적용, 격리 테스트 통과, 에디터 Play 미검증** / 2026-11-06 / 사용자 요청: "지금은 손님이 우루루 오고 있어. 비어진 테이블을 채우는 방식으로 변경. 대기는 광장 입구에서 손님들이 줄 서 있고, 손님이 빠질 때마다 바로 입장해서 앉는 방식."
- 출처·종류: 새 원본 도입 없음. 기존 손님 시각 `CR_Guest1~8`(제공 `Pet_*` 모델), Scene 마커 `CR_Layout/CR_GuestEntry`·`CR_TableHall`(USE-053)을 그대로 쓴다.
- 활용 아이디어: 입장점 마커 하나로 "어디에 줄을 서는지"까지 정한다. 줄 방향은 홀 중심에서 입장점으로 나가는 방향이라, 마커를 옮기면 줄도 따라간다(현재 Scene에서는 길목을 따라 광장 쪽으로 선다).
- 적용 위치:
  - `CRCookingRules.Config`: `guestsPerTable` 1, `entryGap` 1.2초, `entrySeconds` 2 → 0.4초 (모두 [가설]).
  - `CRCampingSession.issue`: 줄 맨 앞 손님 한 명만, 마지막 입장에서 `entryGap`이 지난 뒤, 손님이 가장 적은 테이블로 보낸다. 테이블은 손님이 `Leaving`이 되는 순간 빈 것으로 센다. 마지막 입장 시각은 `metadata.lastEntry`.
  - `CRGameplayClient.render`: 대기(`Queued`) 손님을 입장점 뒤로 1.3 m 간격으로 세운다. 하루 손님이 시각 수(8) 이하면 손님마다 같은 시각을 끝까지 쓴다.
- 기획 변경: 16번 0.7 E3(테이블당 2명 동시 착석)을 테이블당 1명으로 바꿨다. 하루 손님 수(L9)·좌석 칸·판매가는 그대로다. 16번 표와 12번에 적었다.
- 검증 근거: 격리 Lua 테스트 캠핑 89건(대기줄 1건을 기존 좌석 테스트와 교체)·영속성 43건 통과, `luac -p`·`lua.check_syntax` 통과.
- 미확인: **Play에서 보지 못했다.** 줄 위치가 길목 바닥 위에 맞는지, 떠나는 손님과 들어오는 손님이 겹쳐 보이는 정도, 테이블당 1명으로 줄어든 영업 속도(밤이 길어짐)가 적당한지.

### USE-058 — 편집 버튼과 키 입력 배치, 조리대·모닥불·재료 상자 이동, 재료 상자와 재료 아이콘 (2026-11-06)

- 상태 / 일자: **Lua·Scene·입력 설정 적용, 격리 테스트 통과, 에디터 Play 미검증** / 2026-11-06 / 사용자 요청: "테이블 배치는 테이블 상호작용이 아니라 '편집' 버튼이 활성화되어 키 입력으로 가능하도록", "모닥불도 테이블 자리로 옮기는 것으로", "조리 영역도 사용자가 배치를 옮길 수 있도록", "재료상자를 배치하면 원하는 재료를 옮겨서 사용. 재료가 담기면 재료 아이콘을 붙여줘."
- 출처·종류: 제공 `UI/Button` 컨트롤(새 Entity `CR_Edit`), 제공 Input Setting의 Additional Action(기존 `StarExchange1~5·7`의 키만 변경), `InputService.OnButtonAction`, `UIService:Instantiate`(주문 배지 복제), `World:Find`, 제공 `Crate_Wood`·`Stove`·`Barrel_Oak` 소품, USE-053·055의 칸 격자와 탑뷰 카메라. 새 원본 도입 없음.
- 활용 아이디어: 테이블 배치용 칸 격자를 "식당 꾸미기" 전체로 넓혔다. 조리대 줄, 모닥불, 재료 상자를 같은 탑뷰에서 한 칸씩 옮긴다. 제공 나무 상자는 장식에서 "한 종류만 담는 재료 상자"로 역할이 바뀌었고, 주문 배지(음식 아이콘 아틀라스)를 복제해 상자 위 재료 아이콘으로 다시 썼다.
- 적용 위치:
  - **Scene `KawaiiIsland_v3`(editor-observed, 저장 완료):** `CR_Camp` 아래에 묶음 9개를 만들고 기존 소품을 옮겨 넣었다(월드 위치 유지). `CR_StationGrill`(−3,5)·`CR_StationSoup`(−1,5)·`CR_StationPrep`(1,5)·`CR_StationKettle`(3,7)·`CR_StationDepot`(−1,9)·`CR_Fire`(−7,5: `Stove(Clone)` + `CR_HearthLight`)·`CR_Box1`(1,7)·`CR_Box2`(1,9)·`CR_Box3`(3,9, 상자 복제). `CR_Layout/CR_TableHall`을 (−5,0,0) 26 × 20 m로 넓혔다(13 × 10칸, 조리 구역 포함). 통로 `CR_TableBlock`도 같은 깊이로. 고정 소품 칸 4곳에 `CR_TableBlockDecor`(이끼 그루터기 2, 자작나무, 덤불). `CR_PlaceCamera`는 (−5, 40, −2.73), 직교 size 18.18. UI `AnchoredCanvas/CR_Edit`(오른쪽 위, 120 × 52, 글자 "편집").
  - **입력 설정 `Project.InputSetting.asset`:** `StarExchange1~4` = 방향키, `StarExchange5` = Q, `StarExchange7` = B (기존 1~5·7 숫자 키에서 변경, read-back 일치). Lua에서 이 액션 이름을 쓰는 곳은 이전에 없었다.
  - `CRGameplayServer`: 묶음을 이름으로 찾아 `layout.movable`을 만든다. 묶음이 있는 조리대는 칸을 막는 고정 지점에서 빠진다. 모닥불·상자는 묶음 자체가 앵커다. `CR_TableBlock`으로 시작하는 마커는 모두 막는 칸이다.
  - `CRCookingRules`: 테이블이 아닌 조각은 1칸·좌석 없음(`IsTable`). `PlacementOk`·`FirstFree`·`TableCells`가 조각 종류를 받는다.
  - `CRCampingSession`: `PlaceTable`이 이동 가능한 조각 키를 받는다(무료, 영업 중 거절). 저장된 칸은 `metadata.layout`에 테이블과 함께 남고, Scene에 묶음이 없으면 Scene 위치로 돌아간다. 재료 상자는 `Box1~3` 스테이션(`item`·`count`)이고 `Transfer`의 대상이 된다. 조리 시작 때 상자에서 재료가 빠진다. 상자가 있는 세션에서 `metadata.bin`은 상자의 합이다. 이전 저장의 보관함 재료는 복원할 때 상자로 옮긴다(종류별 한 상자).
  - `CRGameplayClient`: HUD "편집" 버튼과 B 키가 배치 탑뷰를 연다(영업 중·작업 중에는 비활성). 방향키로 커서 이동, Q 대상 바꾸기, F 회전, E 확정, B 닫기. 터치(바닥 칸·아래 버튼 3개)는 이전과 같다. 테이블 앞 상호작용은 더 이상 배치를 열지 않는다(`CR_Edit`이 없는 Scene에서는 이전 방식 유지). 상자 앞에서는 "재료 상자" 창(수량 선택 → 담기·꺼내기). 채워진 상자 위에 재료 아이콘 배지를 투영한다.
- 직접 구현한 부분: 조각 종류별 칸 판정, 상자 재고와 보관함 합계의 일치, 저장 복원·이전 저장 이전, 키 입력 처리, 배지 투영. 제공 기능은 버튼·입력 액션·UI 복제·카메라·소품이다.
- 검증 근거: 격리 Lua 테스트 캠핑 89건(이동 가능 조각 1건, 재료 상자 2건 추가)·영속성 43건 통과, `luac -p`(main chunk 지역 변수 한도 포함)·`lua.check_syntax` 통과, Scene 묶음·마커·카메라·버튼의 도구 응답 read-back, 입력 설정 read-back.
- 미확인·주의:
  - **Play에서 보지 못했다.** 묶음을 옮겼을 때 소품이 함께 움직이는지, 서버 앵커(묶음 안의 `Stove` 등) 참조가 유지되는지, 편집 버튼 모양과 위치(기본 버튼 스프라이트에 색만 넣음), 방향키·Q·B 액션이 `OnButtonAction`으로 오는지, 배지 복제가 맞는 캔버스에 뜨는지, 넓어진 홀의 탑뷰에서 칸 크기(720p 기준 약 40 px)가 터치하기에 충분한지.
  - 조리대 묶음은 폭이 칸(2 m)보다 넓다(솥 가로대 약 2.8 m, 손질대 판 3 m). 옆 칸과 바짝 붙이면 겹쳐 보인다. 지금 배치도 이미 옆 칸이다.
  - 모닥불 둘레 이끼 그루터기 4개와 돌 고리는 고정 장식으로 남겼다(모닥불만 옮겨진다).
  - `CampIsland`·`CampingRestaurant` Scene에는 묶음·상자·편집 버튼이 없다. 그 Scene에서는 이전 방식(보관함 입고, 테이블 앞 배치, B 키는 동작)으로 돈다.
  - 탑뷰 카메라 값은 생성기 `$EncHall`(z 6~15)·`$EncPlaceCam`(fill 0.55, lift 0.075)에도 같은 값으로 넣었다.

### USE-059 — 절벽 변·모서리 조각 아래 바닥 타일 채움: 지형 구멍 수정 (2026-11-06)

- 상태 / 일자: **생성기 수정, Scene 2개 재생성, 에디터 화면 미확인** / 2026-11-06 / 사용자 요청: "정사각형 좌표가 아닌 지형에 구멍이 뚫려 있는 문제 수정."
- 출처·종류: 외부 애셋 KawaiiLand 지형 타일(`Tile_Grass_plane`, `Cliff_*`). 재미스미스 제공 리소스 실적이 아니다. USE-050·051·054의 생성기 수정이다.
- 원인: 생성기가 "위 단에 가려지는 바닥"을 생략했는데, 위 단 조각이 절벽 변·모서리(정사각형을 다 덮지 않는 조각)일 때도 생략했다. 깎인 쪽으로 아래가 비어 바다가 보였다.
- 수정: `gen_kawaii_island.ps1`에서 위 단 조각이 온전한 바닥 타일일 때만 아래 바닥을 생략한다. `KawaiiIsland_v3`에 바닥 114장, `CampIsland`에 11장이 추가됐다. 두 Scene 모두 생성 루트만 갈아 끼웠다(에디터에서 만든 묶음·버튼·마커는 그대로, 좌표표 비교로 기존 항목 제거 0건 확인).
- 미확인: **에디터 화면과 Play에서 구멍이 사라졌는지 보지 못했다.** Demo 원본 조각을 그대로 쓰는 칸(높이가 바뀌지 않은 칸)에 같은 문제가 남아 있는지도 화면 확인이 필요하다. 재생성 뒤 에디터가 Scene을 다시 불러와야 한다(20번 C-02).

### USE-058·059 수정 — 에디터 Play 캡처로 확인하고 고친 것 (2026-11-06)

- 상태 / 일자: **일부 Play 확인** / 2026-11-06 / 사용자 요청: "에디터 갱신 및 플레이 실행하고 캡쳐해서 보여줘."
- 확인 방법: `editor.play` 3회, `GameViewCapture`의 자동 캡처(진입 10초·20초 뒤). 시작 화면이 화면을 덮고 입력 도구가 없어서, 캡처하는 동안만 시작 화면을 닫고 편집 화면을 자동으로 열었다 닫는 임시 코드를 넣었다가 **모두 되돌렸다**(`CRMainMenu.lua`는 변경 없음으로 복귀). 캡처: `output/screens/play_20261106_101614.png`(편집 탑뷰), `…_101624.png`(HUD), `…_101727.png`(입구 쪽 전경).
- Play에서 확인한 것(runtime-observed):
  - 서버 로그 `LAYOUT grid=13x10 cell=2 blocked=17 blocks=5 entry=true`, `SESSION_READY restored=true ok=true`. Lua 오류(traceback) 없음.
  - HUD의 "편집" 버튼 표시, 편집 화면 진입(13 × 10칸 타일이 홀 바닥에 겹침, 테이블·통로 칸 색 구분, 안내 글자와 버튼 3개).
  - 이전 저장의 보관함 재료(조개 4·허브 2)가 상자 2개로 옮겨지고 재료 아이콘이 뜸.
  - 영업 전 테이블 앞 버튼 문구 "영업 전 · 손님 식탁".
  - 입구 길목(둔덕 사이)의 바닥 구멍이 보이지 않음.
- 캡처에서 찾아 고친 것:
  - 시작 화면이 떠 있을 때 편집 버튼과 상자 아이콘이 그 위에 그려졌다(나중에 만든 UI가 위에 온다). 시작 화면(`CR_MainMenu`)이 켜져 있는 동안 둘을 숨기고 B 키도 막았다.
  - 편집 화면의 안내 글자 3줄이 격자 윗줄과 겹쳤다. 탑뷰 카메라를 (−5, 40, −2), 직교 size 20으로 바꿨다(생성기 `$EncPlaceCam` fill 0.50, lift 0.05). 칸은 720p 기준 약 36 px다.
  - 멀리 있는 상자의 아이콘이 HUD 판 위에 겹쳤다. HUD 높이(패널 좌표 y 200 이상)에 걸리는 아이콘은 숨긴다.
- 지형(USE-059) 반영 방식 변경: 생성기로 다시 쓴 Scene 파일을 에디터가 다시 불러오지 못해(20번 C-02), 같은 바닥 타일 114장을 에디터에서 도구로 `KawaiiIsland_v3_Underfill` 묶음 아래에 넣고 저장했다. 지금 Scene 파일은 "이전 생성 루트 + 이 묶음"이다. 생성기는 다음에 다시 돌릴 때 이 묶음을 지우고 생성 루트 안에 같은 타일을 만든다(**이 삭제 경로는 아직 실행해 보지 않았다**). `CampIsland`는 생성기로 다시 쓴 파일 그대로다.
- 아직 Play에서 못 본 것: 손님 대기줄과 입장, 조각을 실제로 옮긴 뒤 소품 이동, 방향키·Q·F·E·B 입력, 상자에 담기·꺼내기 창, 영업 중 조리가 상자 재료를 쓰는 것, 모바일 터치 크기. 임시 코드로 연 편집 화면은 `EditLayout()` 직접 호출이라 버튼 클릭과 B 키 경로는 확인되지 않았다.
- 참고: 스냅샷 RPC 크기가 7,272 → 8,924바이트로 늘었다(에디터의 "Large RPC payload" 경고는 이전부터 있었다).

### USE-060 — 배치 격자를 조리 구역과 홀로 분리 (2026-11-06)

- 상태 / 일자: **Lua·Scene 적용, 격리 테스트 통과, 에디터 Play 미검증** / 2026-11-06 / 사용자 요청: "조리대 영역과 홀 영역이 분리되어야 돼. 조리대 영역에는 조리 관련만, 홀 영역에는 테이블을 편집할 수 있도록."
- 배경: USE-058에서 홀 격자를 조리 구역까지 넓히면서 한 격자에 모든 조각을 놓을 수 있게 됐다. 테이블을 조리대 사이에, 조리대를 손님 자리 사이에 놓을 수 있었다.
- 출처·종류: 새 원본 도입 없음. USE-053의 Scene 마커 방식(빈 `WorldObject`의 위치·배율)을 하나 더 쓴다.
- 적용 위치:
  - Scene `CR_Camp/CR_Layout/CR_LayoutKitchen`: 위치 (2, 0, 7), 배율 (12, 1, 6) = 월드 x −4~8, z 4~10 (6 × 3칸, 통로 동쪽 위). editor-observed, 저장 완료. 지금 조리대 5개와 상자 3개가 모두 이 안에 있다.
  - `CRGameplayServer.readLayout`: 마커가 덮는 칸 목록을 `layout.kitchen`으로 보낸다. 마커가 없으면 구역 구분 없이 이전처럼 동작한다.
  - `CRCookingRules.PlacementOk`: 조리 조각(`IsCooking`: 테이블·모닥불이 아닌 조각)은 조리 구역 칸에만(`KITCHEN_ONLY`), 테이블(좌석 칸 포함)과 모닥불은 그 밖에만(`HALL_ONLY`). `FirstFree`도 같은 규칙을 따라 새 테이블의 기본 자리가 홀에 잡힌다.
  - `CRGameplayClient`: 편집 화면에서 조리 구역의 빈 칸을 주황으로 칠한다. 구역이 맞지 않는 자리는 빨갛게 보이고 안내 줄에 이유가 나온다.
- 모닥불은 홀에 속한다(조리 관련이 아니고, 사용자가 "테이블 자리로 옮긴다"고 했다). 지금 자리 (−7, 5)는 통로 서쪽이라 홀이다.
- 검증 근거: 격리 Lua 테스트 캠핑 90건(구역 1건 추가)·영속성 43건 통과, `luac -p`·`lua.check_syntax` 통과, 마커 transform read-back.
- 미확인: **Play에서 보지 못했다.** 주황 칸 표시, 구역 밖으로 옮기려 할 때의 안내, 기존 저장 불러오기. 조리 구역 범위(18칸, 덤불 1칸 제외)가 조각 8개에 충분한지는 써 보고 정한다. 생성기는 이 마커를 건드리지 않는다(홀 범위를 바꾸면 이 마커는 직접 맞춰야 한다).

- **USE-060 Play 확인 (2026-11-06, 같은 날 사용자 요청 "캡쳐해서 확인"):** `editor.play` 2회와 자동 캡처로 확인했다. 캡처 `output/screens/play_20261106_142934.png`(테이블 1 선택, 조리 구역의 빈 칸이 주황), `…_142944.png`(손질대를 홀 칸 3열 3행에 대면 그 칸이 빨갛고 "조리대·재료 상자는 조리 구역(주황 칸)에만 놓을 수 있어요" 안내, 배치 확정 비활성). Lua 오류 없음. 처음 색(알파 0.6)은 탑뷰에서 거의 보이지 않아 진한 주황(1, 0.55, 0.15, 알파 0.95)으로 바꿨다. 캡처용 임시 코드(시작 화면 닫기, 편집 화면 자동 열기)는 되돌렸다. 못 본 것: 테이블을 조리 구역에 대는 경우(`HALL_ONLY`)의 화면, 서버 거절 응답, 버튼·키 입력 경로. 안내 글자가 나무 위에 겹쳐 읽기 어려운 것은 그대로다.

### USE-061 — 테이블 대신 의자 배치: 의자 1칸 = 손님 1명, 기본 4개·최대 8개 (2026-11-06)

- 상태 / 일자: **Lua·Scene 적용, 격리 테스트 통과, 에디터 Play 미검증** / 2026-11-06 / 사용자 요청: "테이블을 배치하는 게 아니라 의자를 배치하는 걸로 해서 의자당 1개로 하고, 의자의 개수를 늘려줘."
- 출처·종류: 새 원본 도입 없음. 손님 자리 소품은 이전과 같은 제공 `Stump`(USE-040)이고 크기만 줄였다.
- 활용 아이디어: 같은 그루터기를 0.6배로 줄여 "식탁"에서 "앉는 의자"로 바꿨다. 손님이 의자 위에 올라앉으므로 옆 좌석 칸이 필요 없고, 홀에 더 많은 자리를 촘촘히 놓을 수 있다.
- 적용 위치:
  - `CRCookingRules.Config`: `tableSpan` 2 → 1, `seatOffsets` {(0,0)}, `seatHeight` 0.5, `tableSeats` 2 → 1, `basicTables` 2 → 4, `maxTables` 4 → 8, `tableCosts` {60, 96} → {40, 60, 80, 100}, 기본 의자 2~4의 자리(의자 1에서 2칸씩 떨어진 2 × 2). 수치는 [가설]. 키 이름(`Table`, `Table2`…)과 명령 이름(`PlaceTable`)은 저장 호환을 위해 그대로다.
  - `CRCampingSession`: 기본 의자를 목록 뒤에 순서대로 붙인다. 이전 저장(테이블 2~3개)은 불러올 때 부족한 기본 의자가 무료로 추가된다.
  - `CRGameplayClient`: 도착한 손님을 의자 위(`seatHeight`)에 올린다. 화면 문구를 "테이블" → "의자"로 바꿨다(편집 대상 이름, 식당 개선, 서빙 안내, 구역 안내). 의자 시각 `CR_Table5~8`을 찾는다.
  - Scene `KawaiiIsland_v3`(editor-observed, 저장 완료): 의자 묶음 `CR_Table5`~`CR_Table8` 추가(각각 `CR_Table2` 복제를 자식으로). 기존 묶음 4개와 미리보기 `CR_TablePreview`까지 9개 모두 배율 0.6.
- 하루 손님 수: L9 수식(3 × 인원 + 의자 − 1)은 그대로라 1인 1일차 손님이 4명 → 6명이 된다. 의자를 다 사면 10명이다. **경제 영향(일 매출·재료 소요)은 점검하지 않았다.**
- 검증 근거: 격리 Lua 테스트 캠핑 92건(의자 2건 추가)·영속성 43건 통과, `luac -p`·`lua.check_syntax` 통과, Scene 묶음·배율 read-back. 넓은 테이블과 옆 좌석 칸 규칙은 코드에 남아 있고, 그 규칙을 보는 기존 테스트 14건은 이전 테이블 설정으로 돌린다(테스트 파일 머리 주석).
- 미확인: **Play에서 보지 못했다.** 손님이 의자 위에 앉은 모습(높이 0.5가 맞는지), 주문 배지 높이, 의자 8개일 때 손님 시각 8개로 줄까지 표시되는지(하루 손님 10명이면 줄 끝 2명은 시각이 없다), `SetTransform`이 묶음 배율을 유지하는지.

### USE-062 — 손님 대기 시간(조절 가능)과 취향대로 주문 (2026-11-06)

- 상태 / 일자: **Lua 적용, 격리 테스트 통과, 에디터 Play 미검증** / 2026-11-06 / 사용자 요청: "손님 대기 시간: 기획은 120초 초과 시 대금 없이 퇴장인데 지금은 무한정 기다립니다. 시간은 조절 가능하게 구현", "손님 주문 로직 개선 구현".
- 출처·종류: 제공 Expose 변수(`__EX_VARIABLE__.float`, Inspector에서 값 조절), 기존 주문 배지 `Raw Image`의 `color`, 기존 알림 칩. 새 원본 도입 없음.
- 활용 아이디어: 밸런스 값 하나(대기 시간)를 Lua 상수가 아니라 Inspector 값으로 꺼내, 코드를 건드리지 않고 플레이테스트에서 바로 바꿔 본다. 손님이 메뉴를 고르므로 플레이어는 "무엇을 팔지"가 아니라 "재고를 어떻게 나눌지"를 정한다(17번 5.2의 지배 전략 방지).
- 적용 위치:
  - `CRGameplayServer`: `this.GuestWaitSeconds=__EX_VARIABLE__.float(120)`. 세션을 만들 때 규칙의 `guestWaitSeconds`를 이 값으로 바꾼다(0 = 무제한).
  - `CRCookingRules`: `guestWaitSeconds` 120(기본값), `guests`(손님 종류별 좋아하는 순서: 펭귄 3종), `likeWeights` {6, 3, 1}, `Roll(day, index)`(같은 날 같은 결과), `PickOrder`(재고 남은 등록 메뉴 중 취향 가중 선택), `GuestTastes`.
  - `CRCampingSession`: 개점 때 손님마다 `PickOrder`로 주문을 정한다(이전: 등록 메뉴를 순서대로 돌려 배정). `preferred`는 그 손님이 가장 좋아하는 메뉴일 때만 참이다. 영업 Tick에서 주문 중(`Waiting`)인 손님의 대기 시간을 세고 `patienceLeft`를 스냅숏에 싣는다. 시간이 다 되면 `TimedOut`·퇴장, 대금·호감도 없음, `metadata.lastLeft` 기록. 그 손님 몫으로 만들던 요리는 남고 같은 메뉴의 다른 손님에게 낼 수 있다. 떠난 손님 몫으로는 새 조리를 시작하지 않는다.
  - `CRGameplayClient`: 주문 목록에 의자 번호·"(취향)"·남은 초·"돌아감" 표시. 주문 배지가 30초 이하에서 주황, 10초 이하에서 빨강. 손님이 돌아가면 위쪽 칩 "손님이 기다리다 돌아갔어요". 메뉴판에 "손님 최대 N명(취향: 생선구이 4명 · 수프 2명)" 예보. 이미 있던 대기 알림 칩(30초 이하)이 서버 값으로 살아났다.
- 기획과 다른 점: "전 메뉴 품절이어도 입장 진행"(16번 0.5)은 넣지 않았다. 재고가 닿는 손님만 온다(이전과 같음). 손님 종류별 대기 시간·팁 성향(17번 5.3)과 1인 앱 중단 시 멈춤도 아직 없다.
- 검증 근거: 격리 Lua 테스트 캠핑 94건(대기 시간 1건, 취향 선택 1건 추가, 주문 배정을 보던 4건을 새 규칙으로 고침)·영속성 43건 통과, `luac -p` 통과.
- 미확인: **Play에서 보지 못했다.** Inspector에 `GuestWaitSeconds`가 나타났는지는 아래 "동기화" 줄을 본다. 120초가 조리 시간(구이 약 20~30초, 수프 약 20초)에 비해 여유로운지, 의자 4개에 손님 6명일 때 줄 선 손님은 대기 시간이 흐르지 않는 점(주문 전이라서)이 의도와 맞는지.
- 동기화: **Inspector 동기화 미확인.** 소스에 선언을 넣은 뒤 `gameframework.get_exposed_variables`(CR_CRGameplayServer)를 4회(즉시 1회, 이후 0·1·3초) 읽었지만 `GuestWaitSeconds` 키가 나타나지 않았다. 기존 26개 키와 순서는 그대로다. 값 설정은 하지 않았다. 키가 없거나 숫자가 아니면 규칙의 기본값 120초를 쓰도록 되어 있어 동작은 유지된다. 그때까지는 `CRCookingRules.Config.guestWaitSeconds`를 고쳐 조절한다(20번 C-16).

### USE-063 — 편집 화면: 조각을 눌러 집어 들고 빈 칸을 눌러 내려놓기, 선택 아웃라인 (2026-11-08)

- 상태 / 일자: **Lua 적용, 에디터 Play 캡처로 선택 UI 확인** / 2026-11-08 / 사용자 요청: "편집 모드에서 대상을 선택하는 방식이 이상해. 대상을 선택하는 아웃라인 UI가 생기고, 대상 정보 텍스트 노출. 선택하면 집어서 옮길 수 있게. 선택은 왼클릭으로." (참고 화면: 파오파오의 재료 상자 선택)
- 출처·종류: 새 원본 도입 없음. USE-053의 칸 타일(`Raw Image` 복제)로 아웃라인 막대 4개를 만들고, 기존 `CR_TargetBadge`("선택" 배지)를 편집 화면에서 다시 쓴다.
- 동작: 편집 화면은 아무것도 집지 않은 채 열린다. 바닥의 의자·조리대·상자를 누르면 그 조각을 집어 든다(흰 아웃라인 + 위에 "선택" 배지, 안내 줄에 이름·칸·각도, 조각이 커서 칸 위로 0.3 m 떠 있음). 그다음 빈 칸을 누르면 그 자리에 놓는다(서버 판정, 거절되면 이유와 함께 손에 남음). 자기 칸을 다시 누르면 제자리에 놓는다(F로 돌렸다면 돌린 채). 아래 버튼은 "새 의자 N G"(사서 손에 듦), "90° 회전", "내려놓기"(선택 해제)이고 "여기에 놓기"는 집은 조각이 있을 때만 켜진다. 키보드는 Q 다음 조각, 방향키 이동, E 놓기 그대로다.
- 적용 위치: `CRGameplayClient` — `place.tap`(누른 칸의 조각 찾기·놓기), `OnPointer`의 편집 분기, `place.index` nil = 손에 없음, 선택 막대 `place.frame`, 놓기 응답(`place.pending`)으로 손 비우기, 버튼·안내 문구. 서버 변경 없음.
- 검증 근거: Play 캡처 `output/screens/play_20261108_114055.png`(집은 조각 없음)·`…_114105.png`(손질대를 집은 상태: 아웃라인·배지·"손질대 옮기는 중"). 저장이 영업 중이어서 편집 화면은 캡처용 임시 코드로 직접 열었고, 내려놓기는 서버가 `BUSINESS_OPEN`으로 거절한 것까지 확인했다(저장 변경 없음). 임시 코드는 되돌렸다. `luac -p`·`lua.check_syntax` 통과, 격리 테스트 94/43건 통과(클라이언트 변경이라 테스트 범위 밖).
- 캡처 보고 고친 것: 새 의자 가격이 "40.0 G"로 보여 정수로 표시하게 했다. HUD 안내의 "선택 대상: Table2"를 "손님 의자 2"로 바꿨다.
- 미확인: 영업 전 실제 터치로 집기·놓기(놓기 성공 뒤 손이 비는지), 드래그 중 미리보기, 다른 조각 위를 눌렀을 때의 거절 안내, 집어 든 조각이 떠 보이는 높이.

### USE-064 — 손에 든 재료를 캐릭터 오른손에 붙이기: 보관함에서 하나씩 들고 조리대로 (2026-11-08)

- 상태 / 일자: **Lua·Scene 적용, 격리 테스트 통과, Play 미확인** / 2026-11-08 / 사용자 요청: "재료 상자에서 재료를 꺼내서 각 조리대에 가져가서 시작하는 것으로 바꿔줘", "필요한 재료를 장착해서 가져갈 수 있도록", "모델링은 찾아서 넣어줘", "조개는 모델링 비슷한걸로".
- 출처·종류: 공식 API `Character:GetMountPoint`·`Character:AttachToMountPoint`·`Character:DetachFromMountPoint`(docs-confirmed, Server에서 네트워크 객체끼리 부착), `GameEntity:SetActive`. 모델: 생선 `Fish_Mackerel`(AssetBox `Fish Mackerel` 원본, 프로젝트 `Gameplay/Farming/Fish/Fish_Mackerel.prefab`) — 재미스미스 제공. 허브 `Grass_BroadLeaf_S`(AssetBox `Grass BroadLeaf S`, 프로젝트 `ImportAssets/Grass_BroadLeaf_S.prefab`) — 재미스미스 제공. 조개 `Egg_Half_A`(외부 에셋 `Cooking  Kitchen  Restaurant`) — **외부 에셋, 제공 실적 아님**(20번 R-01).
- 적용 위치: Scene `KawaiiIsland_v3`의 `CR_Camp/CR_HeldFish`·`CR_HeldClam`·`CR_HeldHerb`(빈 WorldObject 아래 모델 프리팹, 땅 아래 y −20에 대기). `CRGameplayServer` — `heldRef`(처음 한 번 이름으로 찾아 숨김), `syncHeld`(명령 성공 뒤 소유자 `carry`가 바뀌면 `Righthand`에 부착·해제). `CRCampingSession` — `TakeIngredient`·`UnloadIngredient` 명령, 재료를 든 채 조리대 `Use` = 넣기, 보관함 `Use` = 되돌리기, 조리 시작은 조리대에 넣은 재료만 소비. `CRGameplayClient` — 보관함 창(재료별 "들기" 버튼), 조리 준비 창(조리대 재료 n/필요 수, `재료 회수`), 행동 버튼·HUD·머리 위 운반 아이콘.
- 플레이 상황과 재미: 재료가 상자에 있기만 하면 바로 조리되던 것을 실제로 나르는 주방 동선으로 바꿨다. 한 손에 하나라 생선구이는 생선·허브를 두 번 날라야 하고, 영업 전에 조리대를 미리 채워 둘 수 있다. 협동 시 "누가 무엇을 나르는지"가 생긴다.
- 창의적 활용: 장비 착용용 MountPoint를 무기 대신 식재료 소품에 썼다. 채집 지점에 쓰던 생선 모델을 손에 든 재료 표시로 재사용했다.
- 직접 추가한 부분: 재료 운반 규칙 전체(손 1칸 공유, 조리대 적재 `loaded`/`loadOrder`, 시간대 제한, 마감·이탈 시 보관함 복귀, 옛 저장의 상자 재고·끓이던 냄비 호환), 레시피 변경(수프 조개 1 → 1그릇, 차 허브 1 → 1잔).
- 검증: 격리 Lua 테스트(`output/tools/luarun`)로 운반·적재·시작·회수·마감·복원 규칙 확인. Editor `lua.check_syntax` 3개 파일 통과. Scene 저장 확인(`isDirty: false`).
- 남은 미확인 사항: 플레이어 Figure에 `Righthand`가 있는지, Scene WorldObject를 서버에서 부착할 때 네트워크 준비 조건을 만족하는지, 모델 위치·크기(`heldPose` 가설값), 머리 위 아이콘 아틀라스 번호(1 생선·2 허브·3 조개)가 운반 배지에서도 맞는지, 2인 접속 시 상대 손 모델(참가자별 세트 없음, 솔로 빌드 1세트). 기존 재료 상자 `CR_Box1~3`(나무 상자 모델 포함)는 사용자 요청으로 Scene에서 삭제했다(2026-11-08, 비활성화 도구가 없어 삭제, 20번 C-17).
- 평가 설명: 재미스미스의 캐릭터 MountPoint 부착 기능과 제공 생선·풀 모델을 조합해, 보관함에서 꺼낸 재료를 손에 들고 조리대로 나르는 주방 동선을 만들었다.

### USE-065 — 보관함 창: 보관함·가방 두 줄 슬롯, 끌어서 옮기고 눌러서 들기 (2026-11-08)

- 상태 / 일자: **Lua 적용, 에디터 Play 캡처로 화면 확인, 드래그·탭 입력은 미확인** / 2026-11-08 / 사용자 요청: "재료보관함이랑 가방의 인벤토리가 공유되어서 드래그로 옮길 수 있게 해줘 재료보관함의 재료를 선택하면 꺼낼 수 있게해줘"(참고 이미지는 다른 게임 화면, 구성 방식만 참고하고 그림은 쓰지 않음).
- 출처·종류: 새 원본 도입 없음. 기존 Scene UI를 `UIService:Instantiate`로 복제해 슬롯을 만든다 — `CR_Cell`(칸 판, USE-053), `CR_OrderBadge1`(재료 아이콘 아틀라스 1 생선·2 허브·3 조개), `CR_Hint`의 `Text (TMP)` 자식(숫자·줄 이름, `GetChild(0)` + `TextMeshProUGUI`). 서버 명령은 기존 `Transfer`(Deposit/Withdraw)·`TakeIngredient`·`DepositBag`.
- 동작: 빈손으로 보관함을 열면 위 줄 보관함, 아래 줄 가방 슬롯 3개씩(생선·허브·조개, 수량). 슬롯을 다른 줄로 끌면 그 재료 전부가 옮겨진다(가방으로는 남은 칸만큼). 보관함 슬롯을 끌지 않고 누르면 그 재료 1개를 손에 들고 창이 닫힌다. "가방 재료 모두 넣기"는 가방 전체를 넣는다.
- 적용 위치: `CRGameplayClient` — `place.inv`·`place.invBuild`(복제 1회)·`place.invDraw`(매 프레임 배치·수량)·`place.invPointer`(`OnPointer`의 Inventory 분기). 이전의 재료별 "들기" 버튼(CR_Mix*)은 이 창에서 숨긴다.
- 검증: Play 캡처 `output/screens/play_20261108_132022.png` — 보관함 생선 0·허브 2·조개 5, 가방 생선 2·허브 3·조개 0이 두 줄로 보임, 콘솔 `[CR_INV] slots ready text=true`, Lua 오류 없음. 첫 캡처(`…_131911.png`)에서 글자가 패널 아래로 밀리고(복제한 `CR_Hint`가 아래 기준점 유지) 보관함 칸이 패널 색과 같아 보이지 않던 것을 고쳤다. 캡처용 임시 코드(메뉴 생략·창 자동 열기)는 되돌렸다.
- 미확인: 실제 터치·마우스로 끌기와 누르기, 끄는 동안 따라다니는 아이콘, 가방이 찼을 때 안내, 모바일 화면 크기에서 글자 크기.
- 평가 설명: 이미 있던 칸 판·아이콘·안내 글 UI를 복제해 새 에셋 없이 보관함과 가방을 한 화면에서 끌어 옮기는 인벤토리를 만들었다.

### USE-066 — 채집 지점 무작위 출현: 후보 지점 사이를 옮겨 다니는 재료 모델 (2026-11-08)

- 상태 / 일자: **Lua·Scene 적용, 격리 테스트 통과, Play에서 지점 이동 확인(좌표 read-back), 화면 캡처 미확인** / 2026-11-08 / 사용자 요청: "채집 스폰 지점 추가 및 지점 노출 방식 변경. 지금은 작살이 떨어진 지점에 상호작용하는데 다른 방식으로 스폰시키고 싶어" → 선택안 "랜덤 후보지 스폰".
- 출처·종류: 재미스미스 제공 모델을 지점 표시로 재사용 — `Fish_Mackerel`(AssetBox `Fish Mackerel`), `Rock_Flat_Moss`(조개밭), `Grass_BroadLeaf_S`(허브 덤불). 공식 API `World:Find`·`GetChildren`·`CastByType`·`SetTransform`·`SetActive`. 새 원본 도입 없음.
- 적용 위치: Scene `KawaiiIsland_v3`의 `CR_Camp/CR_Spawns` 아래 빈 WorldObject 후보 19개(`CR_SpawnFish`×6 물가 x 22~23, `CR_SpawnClam`×6 모래 x 9~14, `CR_SpawnHerb`×7 숲 x −12~−20; 기존 지점 위치 포함). 생선 지점 표시용 작살 소품 `CR_Camp/Spear_Wood`는 삭제했다(손질 화면의 `CR_WorkSpear/Spear_Wood`는 유지). `CRGameplayServer.readSpawns` → `d.Spawns`. `CRCampingSession.relocate`(같은 재료의 다른 지점이 차지하지 않은 후보, 직전 자리는 피함)·`refill`(새 날 전부 다시 뽑기)·`Tick` 재생 시 이동·`Restore`(저장된 후보 번호 유지). `CRCookingRules.PickSpot`(날짜·순번으로 정해지는 뽑기). `CRGameplayClient` — 지점 모델을 서버 좌표로 옮기고 남은 수량 0이면 숨김(예전의 눕기·가라앉기 연출 대체), 생선은 `fx.nodeBob`으로 물 위에서 흔들리며 가끔 튀어 오름.
- 플레이 상황과 재미: 매일·재생마다 재료가 다른 자리에 나타나 섬을 둘러보며 찾는 재미가 생긴다. 생선이 실제로 물 위에 보여 "작살 꽂힌 자리"를 외울 필요가 없다.
- 직접 추가한 부분: 후보 선택·저장 규칙, 클라이언트 표시와 생선 움직임.
- 검증: 격리 테스트 108/0(새 테스트 "wild nodes take distinct candidate spots, regrow on a new one and keep it through a save"), 저장 테스트 43/0, `luac -p`, Editor `lua.check_syntax` 통과. Play 로그 `[CRCAMP] SPAWNS fish=6 clam=6 herb=7`, Play 중 클라이언트 측 `Fish_Mackerel` 월드 좌표 (22, −0.97, 12)·회전 변화(헤엄 연출), 조개 지점 (12, −0.3, 0)(새 후보)로 이동 확인.
- 미확인: 새 후보 좌표의 지면 높이와 소품 겹침(특히 숲 x −19~−20, 모래 z 10), 생선 높이(물 표면 −1.3 가정), 실제로 걸어가 채집하는 동선, 2인 접속 시 두 클라이언트의 표시 일치.
- 평가 설명: 제공 물고기·바위·풀 모델을 고정 장식이 아닌 "오늘 재료가 나온 자리" 표시로 쓰고, Scene 표식으로 레벨 디자이너가 후보 지점을 늘리거나 옮길 수 있게 했다.

### USE-067 — 손에 든 요리·재료를 3D 모델로, 머리 위 아이콘 제거 (2026-11-08)

- 상태 / 일자: **Lua·Scene 적용, Play에서 모델 탐색 확인(`foods=true`), 실제 들고 다니는 화면 미확인** / 2026-11-08 / 사용자 요청: "화면 뜨는 재료/완성된 음식이 ui로 표시되고 있는데 이걸 모델링으로 수정하고싶어"(대상: 손에 든 재료·음식. 손님 주문 말풍선은 바꾸지 않음).
- 출처·종류: **외부 에셋** `Cooking  Kitchen  Restaurant`의 `Plate_1_A`+`Steak_Ready`(생선구이), `CuttingBoard_1_A`+`Fish_1_Sliced_1`(손질 생선), `Bowl_1_A`(수프), `CoffyCup_plate_A`+`CoffeCup_A`(허브차) — 제공 실적 아님. 재료(생선·허브·조개)는 USE-064의 오른손 부착 모델을 그대로 쓴다.
- 적용 위치: `CR_Camp/CR_FoodGrill`·`CR_FoodPrepared`·`CR_FoodSoup`·`CR_FoodTea`(y −20 대기). `CRGameplayClient` — `fx.foods`(이름으로 찾아 숨김), `fx.showFood`(요리 종류별 모델 하나만 캐릭터 앞 0.7 m·높이 1.35 m에 표시, 모델이 없으면 기존 접시 `FoodVisual`), 머리 위 `CR_CarryBadge` 아이콘은 항상 숨김.
- 미확인: 모델 크기·높이가 캐릭터와 맞는지, 그릇·컵이 비어 보이는지(수프·차 내용물 모델 없음), 오른손 재료 모델(USE-064)이 실제로 붙는지.
- 평가 설명: 아이콘 대신 실제 접시·그릇·컵을 들고 다녀 무엇을 나르는지 화면에서 바로 보인다.

### USE-068 — 재료 아이콘 새 그림(흰 테두리)과 메뉴판 요리 카드 (2026-11-08)

- 상태 / 일자: **텍스처·Scene·Lua 적용, Play 캡처로 메뉴판 카드 확인** / 2026-11-08 / 사용자 요청: "메뉴판 등록 ui 개선: 메뉴에 필요한 재료가 같이 표시되도록", "재료 ui 이미지 아이콘도 레퍼런스처럼 간단한 아이콘+흰색아웃라인으로", "이런 느낌 아이콘 흰색 아웃라인으로 바꿔줘"(참고 이미지는 다른 게임·에셋 화면, 그림은 쓰지 않고 스타일만 참고).
- 출처·종류: 직접 제작 텍스처 `UI/Icons/cr_icon_atlas.png`(4×2칸, 1 생선·2 허브·3 조개·4 생선구이·5 손질 생선·6 허브차·7 냄비·8 수프 그릇; 둥근 그라데이션 면 + 짙은 선 + 흰 바깥 테두리). 생성 스크립트 `Editor/Tools/make_icon_atlas.ps1`(System.Drawing). 재미스미스 제공 원본 아님.
- 적용 위치: `AnchoredCanvas/CR_OrderBadge1(Clone)`(투명 RawImage, 텍스처만 빌려 줌, 실행 시 숨김) → 클라이언트 Expose `IconAtlas`. 새 아틀라스를 쓰는 곳: 보관함 창 슬롯·끌기 아이콘, 재료 상자 배지, 메뉴판 카드. 손님 주문 말풍선 `CR_OrderBadge1~8`과 조리 화면 큰 그림(`CR_FoodArt`)은 기존 그림 유지. `CRGameplayClient` — `place.cards`·`cardsBuild`·`cardsDraw`·`cardsPointer`(`CR_Cell`·`CR_OrderBadge1`·`CR_Hint` 복제), 메뉴판 창에서 재료 조합 버튼(`CR_Mix*`)과 "메뉴 등록" 버튼 숨김, 카드 탭 = `RegisterMenu`.
- 검증: Play 캡처 `output/screens/play_20261108_135741.png`(카드 배치, 이때는 Expose 미연결로 옛 아이콘)·`…_135852.png`(새 아이콘, 생선구이 "등록됨", 수프·허브차 "눌러서 등록 · 5인분", 재료 수 "2 / 1"·"5 / 1"). 첫 캡처에서 수량이 "2.0 / 1.0"으로 보여 정수로 고쳤고, 그 뒤 아이콘을 키웠다(최종 크기는 화면 미확인). Lua 오류 없음.
- 미확인: 카드 탭으로 등록하는 실제 입력, 해금 전 허브차 카드(1일차) 표시, 모바일 화면에서 글자 크기.
- 평가 설명: 메뉴를 고르는 순간 필요한 재료와 보관함 재고를 한눈에 보여 주고, 탭 한 번으로 등록하게 해 메뉴 준비 단계를 줄였다.

### USE-069 — 게임 UI 틀을 Cozy GUI Pack으로 교체, 기존 파스텔·hf UI 삭제 (2026-11-08)

- 상태 / 일자: **Scene 적용·저장, Play에서 Lua 오류 없음(`[CR_LOOK] iconAtlas=true`), 화면 미확인** / 2026-11-08 / 사용자 요청: "ui를 새로 임포트한 Cozy GUI Pack 리소스로 대체해줘. 기존에 쓰던 ui 리소스는 제거해도돼", 적용 방식 질문에 "만든 복사본 사용".
- 출처·종류: **외부 에셋** `ImportAssets/Cozy GUI Pack`(Duplo UI, Unity Asset Store) — 재미스미스 제공 실적 아님. 쓴 원본: `Buttons/Square/SquareButton2_yellow·green·cream·red`, `SquareButton1_white`, `Buttons/Inflated/InflatedButton2_turquoise`, `Containers/NoteContainers/NoteContainerSimple`, `Cards/CardRegular/CardRegular1_cream`, `Inventory/InventoryModal`, `Frames/Frame1`, `ProgressBars/ProgressBar/ProgressBar1·ProgressBarBackground`.
- 방식: 버튼·HUD·패널이 RawImage(9-slice 불가)라 원본을 그대로 늘리면 테두리가 찌그러진다. `Editor/Tools/make_cozy_fit.ps1`가 원본을 칸 크기 2배로 3-slice(버튼·막대: 높이에 맞춰 가운데만 늘림)·9-slice(패널·카드)해 `UI/Cozy/Fit_CR_*.png` 16장을 만든다(가져오기 설정은 이전 파스텔 Fit과 같게 Sprite·알파 투명). 칸 크기가 바뀌면 스크립트 표의 크기를 고쳐 다시 실행한다.
- 적용 위치(`KawaiiIsland_v3`): `CR_Use`(노랑), `CR_FlowPrimary`(초록), `CR_FlowSecondary`·`CR_Cancel`(크림), `CR_Discard`·`CR_Alternate`(빨강), `CR_ReloadProfile`(청록), `CR_Edit`(크림, Image → RawImage로 바꾸고 Button Target Graphic 다시 연결), `CR_Hud`·`CR_Hint`·`CR_ActionNotice`(노트 종이), `CR_OrderList`(카드), `CR_ProfilePanel`(인벤토리 창), `CR_Panel`(작업 패널 틀), `CR_HeatTrack1/2`·`CR_HeatFill1/2`(게이지), `CR_Cell`(배치 칸·보관함 슬롯·메뉴 카드 바탕, Lua가 색을 곱함 → 흰 사각 버튼 원본 그대로).
- 삭제: `UI/Pastel/` 전체(USE-044 자체 제작 버튼·패널·아이콘·Fit), `UI/HUD/` 전체, `UI/Common/hf_*.png` 16장, `UI/MainMenu/MainMenu_Btn_*.png` 5장. 남긴 것: 게임 그림(`UI/Cooking`·`UI/Farming`·`cr_cooking_atlas`), 재료 아이콘 `UI/Icons`(USE-068), 메인 메뉴 배경·제목·글자 그림, `UI/Common/Textures·Template·Controls`(조이스틱·단축키·인벤토리 프리팹·물 재질이 사용). `GF_User_Config`의 삭제 파일 항목 17개도 지웠다.
- 영향: 예전 Scene `CampingRestaurant.unity`·`Base.unity`는 삭제한 텍스처를 참조해 열면 빈 칸(Missing)으로 보인다. 게임 시작 Scene(`KawaiiIsland_v3`·`CampIsland`)은 영향 없음.
- 검증: Scene 저장 `saved: true`, 텍스처 연결 read-back 17곳, Play 1회 Lua 오류 없음. 화면 캡처는 자동 캡처가 꺼져 있어(팀 결정) 보지 못했고, 같은 실행에서 DataStore 403으로 식당 저장을 못 불러와 게임 화면 진행은 확인하지 못했다(아래 미확인).
- 미확인: 실제 화면에서 글자와 틀의 여백·대비(특히 노트 종이 HUD의 왼쪽 구멍과 글자 겹침), 작업 패널 틀이 클로즈업 배경 교체 뒤 원래대로 돌아오는지, 모바일 해상도.

### USE-070 — 식당 평판(별) 성장과 보상: 레시피·의자·탈 것·능력치 (2026-11-08)

- 상태 / 일자: **Lua·Scene 적용, 격리 테스트 111/0·저장 43/0, Play에서 세션 복원·평판 창 그리기 확인(Lua 오류 없음), 화면·탈 것 실제 모습 미확인** / 2026-11-08 / 사용자 요청: "레스토랑 영업 보상 시스템을 추가해줘. 특정 메뉴, 금액 조건을 채워서 보상으로 새로운 레시피, 영업 공간 확대(테이블 증가), 탈 것(이동 속도 증가), 특정 능력치 확대", 구성은 "17번 성장 컨텐츠를 보고 적절한 분량으로", 탈 것은 "속도 증가 + 모델".
- 출처·종류: 공식 API `Character.runSpeed`(docs-confirmed: 읽기 공용, 쓰기 서버 전용, `zammy-docs://api/01-editor/06-api-reference/Entity/Character/Property/runSpeed.md`). 재미스미스 제공 모델 **`Car_Open`**(AssetBox Prop_Architecture, `4a1f1d12d8dfb404985f59963803538a`, 프로젝트 `Environment/Car_Open.prefab`) — 탈 것. 기본 UI 컨트롤 `create_ui_control`(button)로 HUD `CR_Reputation` 생성(Image → RawImage, Cozy 버튼 그림 `Fit_CR_Edit` 재사용, 글꼴 Katuri_Merged).
- 적용 위치: `CRCookingRules` — `Config.stars`·`tableCap`, `RepPoints`·`NewReputation`·`StarGoal`·`StarProgress`·`ApplyStarRewards`·`TableCap`·`RecipeUnlocked`, `TableCost(owned,cap)`, `Reward(...,tipBonus)`, 새 레시피 `SeafoodSoup`. `CRCampingSession` — `metadata.rep`(별·평점·메뉴별 서빙·최고 영업 매출·보상 perks), 서빙 시 누적, `ClaimStar` 명령, 가방·손님 인내·팁·의자 한도·레시피 해금에 perks 반영, 수프 솥 해물 수프 판정, 저장 복원 검증·이전 저장 이전. `CRGameplayServer.syncRide` — 소유자 캐릭터 `runSpeed`. `CRGameplayClient` — HUD 버튼(`평판 ★n`), 평판 창(별 줄·조건 진행 막대·보상·`별 받기`), 별 달성 알림·효과음, 탈 것 모델(`CR_Camp/CR_Ride/Car_Open`, 충돌체 6개 제거, 0.45배)을 캐릭터 위치에 매 프레임 붙임, 메뉴 카드 4장(해물 수프 포함, 잠긴 메뉴는 "평판 ★n 보상").
- 플레이 상황과 재미: 매일 영업이 "다음 별"이라는 중기 목표로 이어진다. 별마다 다른 메뉴 서빙을 요구해 메뉴를 고루 쓰게 하고, 보상이 처리량(의자·인내·팁)·이동(탈 것)·선택지(레시피)로 나뉜다.
- 검증: 새 테스트 3건(별 조건·보상·이전 저장 이전, 서빙 시 평점 누적, 해물 수프 조리). Play 로그 `SESSION_READY restored=true`, 임시 확인 코드로 평판 창 글자·버튼(`조건을 채워 주세요`)·HUD 글자(`평판 ★1`)가 그려지는 것을 확인한 뒤 코드를 지웠다. 첫 확인에서 "+1.0"처럼 실수로 보이던 숫자를 정수 표시로 고쳤다.
- 미확인: 화면 모습(자동 캡처 꺼짐 — 팀 결정), 글꼴에 ★☆■●○ 기호가 있는지, 탈 것 모델 크기·방향·높이, `runSpeed` 변경이 실제 이동 속도에 반영되는지(★4 이후), 수치 밸런스.

### USE-071 — 건설 자재 줍기(나뭇가지·돌), 나무 도끼질·바위 굴려 빼기 패널, 목공소 수리 (2026-11-08)

- 상태 / 일자: **Lua·Scene 적용, 격리 테스트 114/0·저장 43/0, Play에서 자재 노드 20개·목공소 읽기와 이전 저장(4일차) 복원 확인(Lua 오류 없음), 줍기·패널·목공소 창의 실제 조작과 화면 모습 미확인** / 2026-11-08 / 사용자 요청: "필드에 떨어져 있는 걸 줍는 거는 일반 상호작용으로 … 나무나 바위에 직접 패널을 띄워서 내려치기/굴려빼기로 얻을 수도 있게 … 돌, 나뭇가지를 주워서 목공소 수리까지 구현해줘."
- 출처·종류: 재미스미스 제공(가져온 KawaiiLand 팩, 이미 Scene에서 쓰던 것) `Branch_01/02`(나뭇가지, 2배), `Rock_01~04`(돌·바위), `Tree_01/02`(도끼질 나무, 1.6배). 프로젝트 소품 `CraftingTable`·`Crate_Wood`·`Barrel_Oak`·`Board_Notice`·`Lamp_Star`(목공소 부서진/완성 모습), 홀에 남아 있던 `Rock_Round` 8개·`Stump` 2개(튜토리얼 자재로 재사용). 직접 그린 그림: `UI/Farming/gather_trunk/axe/rock/dirt/chip.png`(`Editor/Tools/make_gather_art.ps1`, System.Drawing) — 재미스미스 제공 실적 아님. 제공 효과음 `CR_SfxChop`·`CR_SfxPickup`·`CR_SfxComplete` 재사용.
- 적용 위치: Scene `CR_Camp/CR_Materials/CR_Mat_<Key>` 20개 — 매일 다시 놓이는 `Twig1~3`(서쪽 숲·남쪽 길)·`Pebble1~2`, 한 번만 주울 수 있는 `HallStone1~8`(옛 화덕 돌 둘레)·`HallWood1~2`(그루터기), 하루 1번 패널로 얻는 `Tree1~3`(서쪽 숲)·`Rock1~2`. `CR_Camp/CR_Workshop`(-60, 0, -4, 지점 ⓪) 아래 `CR_WorkshopBroken`·`CR_WorkshopBuilt`. 패널 그림 `CR_Panel/CR_RefTrunk·RefAxe·RefRock·RefDirt·RefChip`(RawImage). `CRCookingRules` — `Config.materials·gather·builds`, `MaterialKind`, `NewGather`, `Chop`(위에서 아래로 긋기 3번 = 나무 1), `Pry`(누른 채 좌우 흔들기 4번 → 위로 튕기기 = 돌 1). `CRCampingSession` — `metadata.materials`·`builds`, 줍기(Use), 나무·바위 패널(FarmPointer), `BuildDeposit` 명령(자재 넣기, 다 차면 다음 날 완성), 하루 전환 시 완성·자재 재배치, 저장 복원 검증·이전 저장 이전. `CRGameplayServer.readMaterials` — `CR_Mat_*`·`CR_Workshop`을 위치 그대로 세션 지점으로. `CRGameplayClient` — 상호작용 버튼 글자(나뭇가지 줍기·도끼로 나무 패기·바위 굴려 빼기·목공소 수리하기), 주운 자재 숨김, `+1` 알림, HUD `나무 n · 돌 n`, 도끼질/바위 패널 그림·흔들림·조각 튀기기, 목공소 창(진행 막대·가진 자재·`가진 자재 넣기`), 완성 모델 전환과 완료 알림.
- 플레이 상황과 재미: 첫 목표가 "홀 정리 → 숲에서 자재 모으기 → 목공소 고치기"로 이어진다. 홀 잔재로 돌 8·나무 2를 바로 얻고, 나머지 나무 4는 숲의 나뭇가지와 도끼질로 채워야 해서 두 방식을 모두 써 본다. 한 번에 다 넣지 않아도 되고(나눠 넣기), 다 넣으면 밤사이 고쳐져 다음 날 아침 모습이 바뀐다.
- 검증: 새 테스트 3건(줍기·다음 날 재배치·튜토리얼 자재 1회, 도끼질 3번·흔들기 4번+튕기기·중단 후 이어 하기, 목공소 나눠 넣기·다음 날 완성·저장 복원·이전 저장 이전). Play 로그 `MATERIALS nodes=20 workshop=true`, `SESSION_READY restored=true ok=true`, Lua 오류 없음(콘솔의 `Tile_Grass_plane` 충돌 오류는 기존 지형 문제로 이번 변경과 무관).
- 미확인: 실제 조작(버튼·스와이프 판정 거리가 손에 맞는지), 그림 크기·위치, 나무·바위·목공소 모델 크기와 지면 높이, 서쪽 숲까지의 이동 거리, 하루 자재량(나무 6·돌 4 [가설]).
- 후속 수정(2026-11-08, 사용자 요청 "그루터기 자재는 나뭇가지 모델링로 변경 · 상호작용 없이 놓인 장식용 나뭇가지·돌은 제거 · 도끼 찍는 판정이 잘 되지 않는 문제"):
  - ① `HallWood1~2`의 `Stump`를 지우고 제공 `Branch_01/02`(2배)를 넣었다. 이제 줍는 나무 자재는 모두 나뭇가지 모습이다.
  - ② `KawaiiIsland_v3/Demo_Nature`(KawaiiLand Demo에서 복사한 장식)에서 다음을 Scene 파일에서 지웠다:
    - `Branch_01/02` 12개
    - 크기 2배인 작은 `Rock_01~04` 12개
    - 지운 방법: Editor MCP가 Entity가 아닌 프리팹 인스턴스를 찾거나 지울 수 없어, YAML에서 직접 제거했다(20번 C-20).
    - 남긴 것: 큰 바위·절벽(3배 이상), 광장·해변·언덕의 표지 돌, 부서진 목공소의 나뭇가지.
    - 지도를 다시 생성해도 돌아오지 않게, `gen_kawaii_island.ps1`의 Demo 소품 복사에서도 같은 기준으로 뺀다.
  - ③ `CRCookingRules.Chop`을 다시 짰다.
    - 이전 방식: 손을 뗄 때 판정했다. 시작점이 패널 위쪽 절반이고 0.2 이상 내려가야 했다.
    - 새 방식: 누른 채 가장 높았던 지점에서 0.12만 내려가면 그 순간 `쿵`이다. 옆으로 흐른 거리는 내려간 거리의 1.5배까지 허용한다.
    - 한 번 맞힌 뒤에는 조금(0.05) 올리거나 다시 눌러야 다음 타격이 된다.
    - 바꾼 근거: 사용자 Play 로그에서 손가락 끝점이 대부분 줄기 근처(y 0.15~0.48)에 짧게 찍혀 이전 기준에 걸리지 않았다.
  - 검증: 테스트 114/0. 짧은 스윙, 한 스윙 1타, 다시 올려 2타를 추가로 확인했다.
  - 미확인: 바뀐 Scene을 에디터가 다시 불러온 뒤의 화면, 새 판정의 손맛.

### USE-072 — 목공소 건설 흐름(설계도·판자 켜기·돌 다듬기·건설 시작·밤사이 설치)과 ★1 시설 2곳 (2026-11-08)

- 상태 / 일자: **Lua·Scene 적용, 격리 테스트 115/0·저장 43/0, Play에서 건설 터 2곳 읽기(`MATERIALS nodes=20 workshop=true sites=2`)와 이전 저장(4일차, 금고 110 G) 복원 확인(Lua 오류 없음), 설계도 창·톱질·정 쪼기의 실제 조작과 화면 모습 미확인** / 2026-11-08 / 사용자 요청: "다음 구현을 진행해줘"(12번 10절 ③단계).
- 출처·종류:
  - 재미스미스 제공(가져온 KawaiiLand 팩, 이미 Scene에서 쓰던 것): `WoodFence`(울타리, 2배), `Farmland_02`(밭 이랑, 2배).
  - 프로젝트 소품: `Rock_Round`(모닥불 돌 테두리), `Board_Notice`(텃밭 터 팻말).
  - 직접 그린 그림: `UI/Farming/craft_log/saw/block/chisel/crack/mark.png`(`Editor/Tools/make_gather_art.ps1`에 추가, System.Drawing). 재미스미스 제공 실적이 아니다.
  - 재사용한 제공 효과음: `CR_SfxChop` 계열(Slice·Pick·Complete).
  - 재사용한 UI 버튼: 기존 `CR_MixFish/MixHerb` 버튼을 설계도 고르기 버튼으로 쓴다.
- 적용 위치:
  - Scene `CR_Camp/CR_Sites`:
    - `CR_Site_Campfire`(-7, 0, 5, 영업장 모닥불 자리). 아래 `CR_Site_CampfireBroken`(흩어진 돌 2개)·`CR_Site_CampfireBuilt`(돌 10개 테두리).
    - `CR_Site_Garden`(-38, 0, -2.6). 아래 `CR_Site_GardenBroken`(쓰러진 울타리 2개)·`CR_Site_GardenBuilt`(울타리 10개와 이랑 8칸), 그리고 팻말.
    - 텃밭 터를 기획 위치(서문 밖 -33, 8)에서 옮긴 이유: 그 자리에는 이미 Demo 밭이 깔려 있어, 바로 남서쪽 빈 풀밭으로 옮겼다.
  - 패널 그림: `CR_Panel/CR_RefLog·RefSaw·RefBlock·RefChisel·RefCrack1~3·RefMark`(RawImage).
  - `CRCookingRules`:
    - `Config.builds`: Campfire는 판자 2·다듬은 돌 4·30 G, Garden은 판자 3·다듬은 돌 1·50 G.
    - `Config.parts`: 판자 = 나무 2, 다듬은 돌 = 돌 2. `Config.craft` 추가.
    - `Saw`: 점선 띠 안에서 좌우로 6번 밀면 판자가 된다. 띠를 벗어나면 0부터 다시 켠다.
    - `Chisel`: 금 3곳을 순서대로 탭한다.
    - `MaterialKind`가 `Site<Build>`를 인식한다.
  - `CRCampingSession`:
    - 새 명령: `PickBlueprint`·`Craft`(부품 패널 열기)·`BuildStart`(부품과 금고 차감, 한 번에 1건, 다음 날 완성).
    - 영업 중에는 막는다. `metadata.parts`·`blueprint`를 저장·복원한다.
    - 부품 패널은 재료가 남는 동안 계속 열려 있다.
  - `CRGameplayServer.readMaterials`: `CR_Sites/CR_Site_*`를 읽는다.
  - `CRGameplayClient`:
    - 목공소 창(수리 후): 캠핑장 등급, 가진 자재와 창고 부품, 설계도 버튼 2개, 주 버튼 하나. 주 버튼은 다음 할 일(판자 켜기 → 돌 만들기 → 건설 시작)을 알려 준다.
    - 판자 켜기와 돌 다듬기 패널 그림과 연출.
    - 건설 터 팻말 창.
    - 완성 모델 전환과 "○○ 완성! 캠핑장 등급 n" 알림.
    - 부품 패널이 닫히면 목공소 창으로 돌아온다.
- 플레이 상황과 재미:
  - 숲에서 모은 원자재를 목공소에서 직접 손으로 부품으로 바꾼다. 톱은 리듬, 정은 순서 맞히기다.
  - 금고 돈을 내고 건설을 시작하면 다음 날 아침 터의 모습이 바뀐다.
  - 하루 1건이라 무엇을 먼저 지을지 고르게 된다.
- 검증:
  - 새 테스트 1건: 설계도 고르기, 톱질 중 선 이탈 시 초기화, 정 순서, 부품 부족·금고 부족·동시 건설·영업 중 거절, 다음 날 완성, 저장 복원(열린 부품 패널과 모르는 설계도 정리, 이전 저장의 부품 0).
  - Play 로그로 건설 터 읽기와 저장 복원을 확인했고, Lua 오류는 없었다.
- 미확인:
  - 톱질 띠 폭(±0.15)과 정 탭 반경(0.1)의 손맛.
  - 그림 크기와 위치.
  - 모닥불 돌 테두리와 홀 돌(튜토리얼 자재)이 겹쳐 보이는지.
  - 텃밭 터 위치와 지면 높이, 울타리 방향.
- 아직 없는 것:
  - 시설 효과: 모닥불 휴식·분위기는 ⑤단계, 당근 채집은 ④단계에서 넣는다.
  - 밤사이 수레 연출.
  - 설계도 판 전용 모델.

### USE-073 — 엔딩 직행 슬라이스: 평판 표 교체, 당근·버섯 채집, 새 메뉴 3종, 손님 6종, 선물·분위기, ★2~★5 시설 10곳, 시장, 14일차 엔딩 (2026-11-08)

- 상태 / 일자: **Lua·Scene 적용, 격리 테스트 118/0·저장 43/0, Play에서 새 채집 노드 6개·시장·건설 터 12곳 읽기(`NODES extra=6 market=true`, `MATERIALS … sites=12`)와 이전 저장(4일차) 복원 확인(Lua 오류 없음). 새 창·패널·엔딩의 실제 조작과 화면 모습은 미확인** / 2026-11-08 / 사용자 요청: "대화에서 정한 엔딩까지 필요한 컨텐츠 구현해줘" → 범위 선택 "엔딩 직행 슬라이스(새 미니게임은 기존 조작 재사용)".
- 출처·종류:
  - 재미스미스 제공(가져온 KawaiiLand 팩): `Carrot_plant_01~03`(당근밭 노드), `Mushroom_01~03`(버섯 노드), `TreeStump`(버섯 재배 원목), `WoodFence`, `Branch_01/02`, `Box`(쌀 자루·시장), `Carrot`, `FlowerBush_pink`.
  - 프로젝트 소품: `Board_Display`·`Crate_Wood`(시장), `Fence_Arch`(정문·랜턴 아치), `Board_Notice`, `Lamp_Star`(줄전구·별빛 조명·시설 조명), `Floor_Stone_Round`·`Barrier_Rope`·`Rock_Long`(전망대), `Rock_Round`(캠프파이어 광장·부서진 모습), `Stump_Moss`, `PlantPot_Ceramic`, `Mushroom_Glow`, `Bridge_Board`.
  - 가져온 단일 프리팹: `Store`(오두막 대용), `Bench_Fabric`(쉼터·데크·해먹 대용), `Floor_Stone_Pattern`(데크 바닥), `Lamp_Street_Round`(파라솔 대용), `Roof_Gable_Plain`(텐트 대용). 프로젝트에 텐트·해먹·파라솔 프리팹이 없어 대용품을 썼다.
  - 직접 그린 그림: `UI/Farming/gather_carrot.png`·`gather_mushroom.png`(`make_gather_art.ps1`), `UI/Icons/cr_icon_atlas.png`를 4x2에서 4x4로 확장(9 당근, 10 버섯, 11 쌀, 12 당근구이, 13 꼬치, 14 솥밥, 15 선물 상자, 16 모닥불; `make_icon_atlas.ps1`). 재미스미스 제공 실적이 아니다.
- 적용 위치:
  - `CRCookingRules`: `items`에 Carrot·Mushroom·Rice, `itemOrder`, `nodes`에 Carrot1~3·Mushroom1~3, `nodeNeeds`(Carrot→Garden, Mushroom→MushroomLog), `pryKinds`, `market`·`marketStar`, 새 레시피 3종(`HerbCarrot`·`MushroomSkewer`는 Prep, `MushroomRice`는 Soup), `menuOrder` 7종, `guests` 9종(kind·star·wait·gourmet·group·late), `stars` 표 교체, `builds` 12곳(mood·guests·terrace·tables·cabin 효과), `gifts`·`giftAt`·`moodPerTip`·`moodTipMax`, `endingDay`, `Mood`·`MoodTip`·`GuestList`·`NodeOpen`, `GuestTastes(count,star,neighbors)`, `Quality`(Prep 공통식), `Reward(..,gourmet)`, `MaterialKind("Market")`.
  - `CRCampingSession`: 재료 전수 일반화(`zeroItems`·`count`·`stats`), 시설 건설 전 노드 잠금(`refill`·Tick 재생·`NODE_LOCKED`), 당근·버섯은 `rules.Pry`로 뽑아 가방으로(`farmPointer`), 조리대별 요리 선택(`stationRecipes`·`recipeAt`: 등록된 것 우선, 적재 재료에 맞는 것 중 재료 종류가 가장 적은 요리), 적재 판정 일반화, 하루 손님 줄(`GuestList` 회전, 단체, 늦은 손님, 텐트 +1, 이웃 +1), 주문별 대기(`o.wait`)·미식가(`o.gourmet`), 선물(`friendship`을 종류별로 합산, `props`·`lastGift`·`mood`), 시설 완성 효과(`finishBuild`: 테라스·의자 한도·오두막 이웃), `BuyRice`·`EndingSeen` 명령, 14일차 정산 뒤 `metadata.ending`, 복원 정규화(새 재료 0, 옛 `penguin1~3` 호감 합산, props·neighbors·ending·mood).
  - `CRGameplayServer`: `CR_Nodes/CR_Node_<Key>`·`CR_Market` 읽기, 들고 다니는 모델 `CR_HeldCarrot/Mushroom/Rice`, 스폰 후보 Carrot·Mushroom 허용.
  - `CRGameplayClient`: 이름·라벨·사유, 보관함 6칸, 메뉴판 카드 2줄 8장(부품 최대 4개), 아이콘 UV 4x4, 조리 준비 창의 요리 선택(`fx.stationRecipe`), HUD 재료 줄 동적, 주문 목록에 손님 이름, 평판 창에 등급·분위기·선물, 당근·버섯 패널(바위 패널 재사용, 그림 교체), 시장 창(1·5·10개), 선물·이웃 알림과 소품 표시, 엔딩 4장과 손님 모이기, 14일차 HUD "캠핑 축제".
  - Scene: `CR_Camp/CR_Nodes/CR_Node_Carrot1~3`(텃밭 안), `CR_Node_Mushroom1~3`(원목 옆), `CR_Market`(-16, 0, -26), `CR_Sites`에 Tent(13, 0, 22)·Deck(11, 0, 5)·MushroomLog(-69, 0, 2)·Gate(-8, 0, -28)·Cabin1~3(언덕 y 2)·Shelter(-72, 4, 64)·Viewpoint(-4, 0, 17)·Finale(1, 4, 64) 각각 Broken/Built 자식, `CR_Props/CR_Prop_<id>` 7개, `CR_Held*` 3개, `CR_Panel/CR_RefCarrot·RefMushroom`.
- 플레이 상황과 재미: 별이 오를 때마다 새 손님·레시피·설계도가 함께 열려 "채집처 짓기 → 새 재료 → 새 메뉴 → 새 손님"이 한 고리로 돈다. 선물 소품이 캠핑장 곳곳에 쌓이며 팁이 늘고, 오두막을 지으면 선물 준 손님이 이웃이 되어 매일 온다. 14일차 밤 축제 뒤 모두 모닥불에 모여 마시멜로를 굽고 캠핑 일지로 끝난다.
- 검증: 새 테스트 3건(시설 전 노드 잠금·뽑기·시장·옛 저장, 조리대별 요리 선택·별 손님 회전·단체·대기·미식가, 선물·분위기 팁·시설 효과·이웃·엔딩 플래그·복원). 기존 테스트 갱신(별 표, 손님 회전, 노드 반복). 합계 118/0, 저장 43/0. Play 로그로 노드·시장·터 읽기와 저장 복원 확인.
- 미확인: 모든 새 창과 패널의 화면 모습(메뉴판 2줄, 보관함 6칸, 시장, 엔딩), 당근·버섯 패널의 손맛, 대용 모델의 크기·높이(텐트 지붕, 오두막 `Store` 0.8배, 언덕 y 2·4), 엔딩 중 손님 모델 위치·카메라, 별 조건 수치의 난이도.
- 계획과 다른 점(12번 10절에도 기록): 새 미니게임 7개는 기존 조작으로 대체, 소품은 자동 배치(편집 배치 후속), 너구리 상인·비 오는 날·수레 연출·이중 석쇠·큰 냄비·좋은 칼 없음, 시장은 매일 열림, 손님 외형은 펭귄 모델 공용.

### USE-074 — 성장 미니게임 7종: 당근 물주기·뽑기, 버섯 비틀어 따기, 당근 어슷썰기·굴리기·허브 얹기, 꼬치 꿰기, 솥밥 볶기·뚜껑, 마시멜로 (2026-11-08)

- 상태 / 일자: **Lua·Scene 적용, 격리 테스트 119/0·저장 43/0, Play 로드에서 Lua 오류 없음. 각 패널의 실제 손 조작·그림 위치는 미확인** / 2026-11-08 / 사용자 요청: "미니게임 7종 구현"(12번 3~4절·8절의 조작을 앞 슬라이스의 재사용 조작 대신 그대로 넣음).
- 출처·종류: 직접 그린 그림 `UI/Farming/craft_can/sprout/skewer/pan/lid/mallow.png`(`make_gather_art.ps1`, System.Drawing). 재미스미스 제공 실적이 아니다. 기존 `CR_CookKnife`·`CR_FoodArt`(솥)·`CR_FxSteam`·`CR_CutLine1`·`CR_RefCarrot`·`CR_RefMushroom`·`CR_RefDirt` 재사용. 제공 효과음 `Boil`·`Warning`·`Pop`·`Pickup` 재사용.
- 조작(모두 서버 `CRCookingRules.Config.mini`에서 판정, 수치는 [가설]):
  1. **당근 물주기(`Water`)**: 물뿌리개를 끌어 새싹 3개 위에 각각 0.5초 이상 머물면 "퐁"하고 일어선다. 한 곳에 1.6초 넘게 머물면 웅덩이(보너스 없음), 한 표본에 0.14 넘게 뛰면 물이 닿지 않는다.
  2. **당근 뽑기(`Pull`)**: 잎 원(0.5, 0.64, r 0.2)을 잡고 좌우로 3번 흔든 뒤 위로 0.18 이상 튕긴다. 덜 흔들고 당기면 "잎만 끊어졌어요"로 흔들기가 0이 된다. 웅덩이 없이 물을 주면 당근 +1(`lastHarvest.quantity=2`).
  3. **버섯 비틀어 따기(`Twist`)**: 밑동 원을 잡고 작은 원을 그려 1.2바퀴. 14 rad/s보다 빠르거나 반지름 0.3 밖으로 나가면 갓이 부서져 그 버섯은 사라진다(`lastBroken`).
  4. **당근 어슷썰기(`CarrotCut`)**: 길이 0.16 이상, 45°에 가까운 사선 3번. 45°에서 벗어난 각도(허용 30°)만큼 점수가 내려가고, 축에 가까운 획(40° 이상 벗어남)은 세지 않는다.
  5. **석쇠 굴리기(`Alternate`, 3면)**: 좌우 스와이프(80 px 이상, 가로가 세로의 1.2배)가 다음 면으로 굴린다. 2번 굴리고 세 면이 모두 익어야 내릴 수 있다(`ROLL_MORE`). **허브 얹기**: 접시 단계에서 허브를 톡 눌러 올린다(당근·꼬치는 요리가 이미 접시 위).
  6. **꼬치 꿰기(`Skewer`)**: 왼쪽 끝(x≤0.32)에서 시작해 점선(y 0.5)을 따라 오른쪽 끝(x≥0.8)까지 한 번에. 선에서 벗어난 평균 거리로 점수.
  7. **솥밥(`Fry`→`Boil`)**: 팬을 좌우로 6번 흔든다(1.2초 넘게 멈추면 0부터, 리셋마다 -20점). 쌀이 들어가면 끓기 시작하고 6~8.5초 사이에 톡 눌러 뚜껑을 열면 100점, 이르면 최대 70점, 늦으면 내려가 12.5초에 저절로 열린다(`LidScore`). 품질 = 볶기 0.4 + 뚜껑 0.4 + 뜨기 0.2.
  8. **마시멜로(엔딩 3장)**: 화면을 0.18 이상 쓸어 올리면 뒤집힌다. 클라이언트 전용.
- 적용 위치: `CRCookingRules`(`Config.mini`, `NewCarrot`·`Water`·`WaterEven`·`Pull`, `NewTwist`·`Twist`, `NewCarrotCut`·`CarrotCut`, `NewSkewer`·`Skewer`, `NewFry`·`Fry`·`FryScore`, `LidScore`, `GrillVerdict`·`GrillScore` 면 수 일반화, `Quality`에 솥밥식), `CRCampingSession`(채집 분기, 조리 시작 시 레시피별 `cut`·`fry`·단계, 3면 석쇠·굴림 수, 접시 탭, `Fry`·`Boil` 포인터, 솥 자동 개방 Tick, `riceDone`, 복원 정규화), `CRGameplayClient`(`fx.growText`·`drawGrow`·`drawPrep`·`drawRoll`·`drawFry`·`drawBoil`·`drawMallow`·`endingPointer`, 당근 굴림 스와이프, 엔딩 모달을 작업 패널로), Scene `CR_Panel/CR_RefCan·RefSprout1~3·RefSkewer·RefPan·RefLid·RefMallow`.
- 검증: 새 테스트 1건(어슷썰기 거부·3컷·100점, 3면 굴리기와 `UNDERCOOKED`·`ROLL_MORE`, 허브 탭 완성, 꼬치 시작점·100점, 팬 흔들기 리셋과 80점, 뚜껑 점수 표, 솥 완성·품질) + 기존 성장 테스트를 물주기·뽑기(보너스·웅덩이)·비틀기·부서짐으로 갱신. 합계 119/0, 저장 43/0.
- 미확인: 손맛(물주기 반경·속도, 비틀기 속도 한계, 굴리기 스와이프 길이, 뚜껑 창), 패널 그림 위치, 마시멜로 쓸어 올리기 입력이 엔딩 패널에서 들어오는지.

### USE-075 — 처음부터 다시 시작: 식당 개선 창의 "처음부터 시작" 버튼과 서버 개발용 `ResetOnLoad` (2026-11-08)

- 상태 / 일자: **적용·Play 확인(`RESET day=1 … previousDay=4`, `CRCAMP_SAVE CONFIRMED day=1 balance=0`)** / 2026-11-08 / 사용자 요청: "처음부터 플레이하고 싶어 리셋해줘".
- 배경: 옛 옵션 창이 사라지면서 `ResetButton` 바인딩이 비어 있어 게임 안에서 리셋할 길이 없었다.
- 적용: `CRGameplayClient` — 정산 → 식당 개선 창의 세 번째 버튼(`MixClam`)이 "처음부터 시작"이 되어 기존 확인 창(`Reset` 모달)을 연다. `CRGameplayServer` — Inspector 스위치 `ResetOnLoad`(기본 false). 켜 두면 저장을 불러온 뒤 첫 Hello에서 `resetCamp`를 한 번 실행한다. 이번에 켜서 4일차 저장을 1일차로 되돌리고 바로 꺼 두었다(씬 저장).
- 주의: `ResetOnLoad`를 켠 채 두면 Play마다 처음부터 시작한다. 개인 주머니(`cr_player_v1`)는 리셋 대상이 아니다.

### USE-076 — 플레이팅 테이블·손에 드는 모델·연속 손님·칸 자유 배치 (2026-11-08~09)

- 상태 / 일자: **적용·테스트 통과·Play 로드 확인(세션 READY, Lua 오류 없음)** / 2026-11-09 / 사용자 피드백 1일차 묶음.
- 제공 원본: `Table_Dining`(HealingForest 프롭)·`Plate_1_A`(Cooking Kitchen Restaurant 임포트 에셋, 외부 에셋) → Scene `CR_Camp/CR_StationPlate`(월드 −3,0,7, 접시 2개 y 0.78 [hypothesis]). Character `GetMountPoint("Righthand")`·MountPoint `TransformPoint`(공식 Lua API, 클라이언트 읽기) → 손 위치 추적. 기존 UI 복제(`CR_Cell`·`CR_OrderBadge1`·`CR_Hint`) → 창고/가방 칸.
- 추가 구현: `CRCookingRules` `recipes.prep/plate`, `arrivalGap/tentGap/arrivalGapMin`, `basicTables=2`·`tableCap=3`·`tableCosts 6단`, `NormalizeOrder`·`ArrangeOrder`; `CRCampingSession` `needsAt`·`toppingsFull`, Plate 적재·올리기·패널·`Plate` 액션, `dishesLeft`·`freeChairs`·`arrive`·마감 준비(`closing`), `ArrangeSlot`, 복원 정규화; `CRGameplayServer` Plate 그룹 앵커, 서버 부착 제거; `CRGameplayClient` Plate 흐름(`PlateInfo` 모달·라벨·사유), `fx.handPos/heldAt/showCarry`, `place.invOrder`와 칸 드래그 교환.
- 플레이 효과: 손질→굽기→플레이팅이 세 자리로 나뉘어 동선이 생기고, 손에 든 것이 보여 "지금 뭘 들었는지"가 드러나며, 손님이 끊기지 않아 영업이 리듬을 갖는다. 재료가 떨어지면 손님도 끊겨 채집의 이유가 분명해진다.
- 검증: `run_camping_tests.sh` 121/0(새 테스트: 플레이팅 테이블 흐름·저장, 연속 손님·마감·재료 소진·텐트 간격, 칸 정렬·저장), `run_persistence_tests.sh` 43/0. Play 로드: `[CRCAMP] SESSION_READY`, `[CRCAMP_UI] READY`, Lua 오류 없음.
- 미확인: 손 위치 실제 확인(재료를 들어 봐야 `[CR_HELD] Righthand mount in use` 로그가 남음), 접시 높이, Plate 패널 그림(기존 Plating 그림 재사용), 해변 Pier 제거는 씬 다시 불러오기 뒤 화면 확인 필요. Play 콘솔의 `NullReferenceException` 2건은 Lua 바깥(원인 미확인).
- 2026-11-09 수정: (1) 손질이 시작되지 않던 문제 — 클라이언트 재료 창이 손질대에도 허브를 요구해 "조리 시작"이 막혀 있었다(서버 로그에 StartCooking이 한 번도 없음). `fx.needsAt`로 서버와 같은 기준(플레이팅 테이블이 있으면 생선만)을 쓰고, 영업 중 생선을 넣어 재료가 다 차면 확인 응답을 받는 즉시 손질을 자동 시작한다(`fx.autoStart`). (2) 손에 모델이 안 붙던 문제 — 플레이어 Figure(`SuriyunCatCharacter.prefab`의 GenericFigure)에 MountPoint가 없었다. 프리팹에 `MountPointRighthand`(Id `Righthand`, 앵커 `Hand_r_equipment`)를 추가해 Play에서 `[CR_HELD] Righthand mount in use via character` 확인. 마운트가 없을 때의 대체 위치도 몸 오른쪽 허리 높이로 바꿨다. (3) `Bridge_Board`는 해변 다리가 아니라 테라스 데크 건설 터의 부서진 데크(`CR_Site_DeckBroken`) 그림이라 유지(데크 완성 시 `fx.siteTick`이 숨김). 20번 C-21 갱신.

### USE-077 — 팬 흔들기·소금·뒤집기 굽기와 불 조절·조개 건지기 수프 (2026-11-09)

- 상태 / 일자: **적용·테스트 통과** / 2026-11-09 / 사용자 요청: 참고 게시물(브라우저 요리 놀이 사이트 6곳: 사과 깎기·소프트아이스크림 cm·팬 반죽 그림·계란말이·오므라이스 케첩 글씨·경단 꼬치)처럼 한 손가락 연속 제스처 + 수치 표기로 독창적으로, 각 10초 내외, 기존 그림풍 유지.
- 제공 원본·재사용 그림: 기존 패널 그림만 사용 — `CR_CookGrillBG`·`CR_CookFish`·`CR_CookSpatula`, `CR_CookFill`(소금통·소금 알), `CR_Dirt1~6`(소금 알·조개 자리), `CR_RefClam`(조개), `CR_StirRing`(국물), `CR_FxSteam1·2`(거품), `CR_HeatTrack1·2`·`CR_HeatFill1`(장작 슬라이더), `CR_CookLadle`(국자). 새 PNG 없음.
- 추가 구현: `CRCookingRules.Config.pan`·`soup`, `NewPan`·`Pan`·`PanTick`·`SaltScore`, `GrillVerdict(heat,pan)`(`STUCK_FOOD`)·`GrillScore(heat,pan)`, `NewSoup(v3)`·`SoupTick`·`Stir`(불 슬라이더·조개 탭)·`StirScore`, `Quality` 손질 .25·굽기 .5·소금 .25, `heatRate 15`·완벽 띠 60~88; `CRCampingSession` 석쇠 올릴 때 `pan`, 작업 없이 보내는 팬 포인터(`workId`만), 뒤집기=흔들기, 복원(옛 끓어오름 기록은 새 솥으로); `CRGameplayClient` `fx.panPointer`, 팬 흔들림·소금통·알갱이·눌어붙음 색, 수프 패널(국물 색=불, 조개 벌어짐 팝, 슬라이더), 알림 칩·소리.
- 플레이 효과: 굽기 동안 손을 놓을 수 없고(눌어붙음), 소금은 "몇 알"로 보이며, 수프는 불을 쥔 채 조개가 벌어지는 순간을 노린다. 둘 다 약 10초.
- 검증: 규칙 테스트 5건(팬 흔들기·눌어붙음·소금 알·점수, 솥 방치·정시 건지기 약 9초·늦은 건지기·넘침·약불) + 흐름 테스트 갱신(`grillFor`·`salt`·`stir`), 합계 121/0.
- 미확인: 실제 손맛(흔들기 최소폭 .06, 눌어붙음 22%/초, 소금 2알/흔들기, 불 띠 40~70%), 패널 그림 배치, 소금통·조개 그림이 의도대로 보이는지(Play 조작 필요).

### USE-078 — 1일차 플레이 수정 2차: 평판 하향·생선 지점 3곳·한 번에 밤 영업·소금 제거·잔디 타일 충돌 오류 (2026-11-09)

- 상태 / 일자: **적용·테스트 통과** / 2026-11-09 / 사용자 피드백.
- 평판: `CRCookingRules.Config.stars`의 평점(rep)만 ★2 80→50, ★3 220→140, ★4 420→260, ★5 750→470. 서빙 수·한 영업 매출 조건과 보상은 그대로.
- 생선 지점 3곳: `Config.nodes.Fish`에 `Fish3`. 앵커와 모델은 새 Scene 객체 `CR_Camp/CR_Fish3`(제공 `Fish_Mackerel` 프리팹, 프로젝트 에셋)이고, 서버(`anchor`)와 클라이언트(노드 표시)가 이름으로 찾는다(Inspector 슬롯 추가 없음). 하루 3마리를 지점마다 1마리씩 나누고, 지점은 `CR_Spawns`의 생선 후보 6곳 중에서 무작위로 고른다.
- 한 번에 밤 영업: `CRCampingSession` Board — 낮(Day)에서 메뉴판을 쓰면 준비(Prepare)를 거쳐 바로 영업을 연다. 메뉴나 재료가 없으면 명령 전체가 거절되고 낮 그대로다.
- 소금 제거: `Config.pan.shaker` 삭제, `Pan`은 모든 누름을 팬으로 처리, `Quality` 손질 .3 + 굽기 .7, 클라이언트 소금통·알갱이·소금 표기·소리 삭제.
- 잔디 타일 충돌 오류: KawaiiLand 임포트 프리팹 `Tile_Grass_plane.prefab`(BoxCollider 2개, 씬에 2019개)에 WorldObject 컴포넌트가 없어, 캐릭터가 닿을 때마다 `Collider lookup GameObject 'Tile_Grass_plane_*' has no VObject`와 `ClientPhysicsEventRequestHandler.TrySend` NullReferenceException이 났다. 프로젝트 지면 프리팹(`Ground_Sand_Rect`)과 같은 WorldObject 컴포넌트를 프리팹에 추가했다(외부 에셋 수정, 원본 백업 보관).
- 검증: 새 테스트 1건(한 번에 밤 영업·메뉴 없으면 거절·★2 평점 50) + 소금·생선 지점 기대값 갱신, 122/0, 저장 43/0.
- 미확인: 잔디 타일 2019개가 Entity가 된 뒤의 성능, 오류가 완전히 사라졌는지는 이번 Play에서 확인 중.
- 2026-11-09 추가 2: 남은 NullReferenceException(캐릭터가 움직일 때)은 한 오브젝트에 Collider가 두 개인 경우였다(20번 C-23). 잔디 타일 프리팹의 똑같은 BoxCollider 하나를 지우자 72건 → 1건. 같은 구조인 `Stove`·`Board_Notice` 프리팹은 두 번째 BoxCollider를 WorldObject가 있는 자식 `Collider2`로 옮겼다(충돌 모양은 그대로). 요청에 따라 데크 건설 터의 `Bridge_Board`를 지웠다(데크 완성 전 터에는 부서진 판자가 보이지 않는다).
- 2026-11-09 추가: 잔디 타일을 고친 뒤 `Box`(해변 캠프 상자)에서 같은 오류가 났다. 씬이 쓰는 프리팹 144종을 전수 검사해 VObject 없는 Collider를 가진 KawaiiLand 임포트 프리팹 39종을 찾았다(절벽·길·밭 타일, 나무·과일나무, 바위, 덤불·꽃덤불, 울타리, 상자, 나뭇가지, 그루터기, 나무 구멍, 다리; 씬 인스턴스 약 1,360개). 각 Collider 오브젝트에 WorldObject 컴포넌트를 Transform 다음 순서로 추가했다(원본 백업 보관). 씬에 직접 놓인 `WaterBottom`·`WaterBottom Surface`(Demo ToonWater 바닥 평면, 프리팹 아님) 2개도 씬 YAML에 같은 컴포넌트를 넣었다. 남은 VObject 없는 Collider는 0개(정적 검사).
- 2026-11-09 추가 3: 이동할 때 NullReferenceException이 계속 났다. (1) 손에 드는 모델(`CR_HeldClam`·`CR_HeldRice`·`CR_FoodGrill`·`CR_FoodPrepared`·`CR_FoodSoup`·`CR_FoodTea`)에 쓴 제공 음식·식기 프리팹 인스턴스에 중력을 받는 Rigidbody 3개와 MeshCollider·BoxCollider 9개가 남아 있었다. 클라이언트가 이 모델을 켜고 끄며 매 프레임 손 위치로 옮기므로 캐릭터와 계속 부딪혔다. Editor MCP `remove_component`로 씬 인스턴스에서 12개를 지웠다(보이기만 하는 모델, 원본 프리팹은 그대로). (2) 남은 1건은 Play 시작 직후 캐릭터가 처음 디딘 바닥이었다. 임시 진단 로그(`PhysicsService.RaycastAll`·`OverlapSphere`)로 발밑의 `Terrain_L1~L3` 잔디 타일 Collider 3겹이 모두 Lua Collider로 바뀌지 않는 것을 확인했다(같은 위치의 `Zone1`·캐릭터는 정상). `GameFramework.Runtime.dll`을 보면 Collider 변환은 그 GameObject가 현재 Game의 VO 맵에 등록돼 있어야 하고, VO는 `_parent`/`_children`으로 상위 VO에 이어진다. `KawaiiIsland_v3` 루트와 그룹 15개(Terrain_L1~L3·Bank·Beach·Hill 등)에 WorldObject가 없어 앞서 넣은 타일 VO가 계층에서 떨어져 있었다(저장 후에도 `_parent: 0`). 루트와 그룹 16개에 WorldObject 컴포넌트를 씬 YAML로 넣었다(백업 보관, 20번 C-24). 검증(실행): 에디터가 씬을 다시 읽은 뒤 Play에서 발밑 Collider 3개가 `Tile_Grass_plane`·`WaterBottom Surface`·`WaterBottom`으로 정상 변환되고, 주변 타일도 `OverlapSphere` 결과에 들어왔다. Editor.log 기준 NullReferenceException 0건, `has no VObject` 0건. 진단 함수 `fx.probeGround`는 지웠다(클라이언트 Lua가 진단 전 내용과 같은 해시로 돌아옴). 테스트 122/0, 저장 43/0. 미확인: 캐릭터가 지도 전체를 돌아다닐 때와 모바일 2대 접속.

### USE-079 — 건설 즉시 완성 · 1일차에 ★2 (2026-11-10)

- 상태 / 일자: **적용·테스트 통과** / 2026-11-10 / 사용자 피드백.
- 건설: `CRCampingSession`의 건설 시작(`BuildStart`)과 목공소 수리(`BuildDeposit`)가 다음 날 아침을 기다리지 않고 그 자리에서 `Built`가 된다. 같은 명령 안에서 시설 효과(`finishBuild`: 의자 한도·데크·오두막 이웃)와 분위기(`Mood`)를 다시 계산하고, 완성 알림용 `lastBuilt`를 남긴다. 예전 저장에 `Building`으로 남은 시설은 복원할 때 완성한다. 제공 기능 활용은 바뀌지 않았다(직접 구현 규칙 변경).
- 평판: `Config.stars`의 ★2 조건을 평점 50→25, 허브 생선구이 6→2회, 한 영업 매출 120→60 G로 낮췄다. 보상과 ★3 이후 조건은 그대로.
- 검증: 건설 테스트 2건과 평판 테스트 2건의 기대값 갱신, 예전 저장 복원 검사 1줄 추가. 122/0, 저장 43/0, luac 문법 통과.
- 미확인: Play에서 건설 직후 시설 모델이 바로 바뀌는지(서버가 `Built` 상태를 보내면 클라이언트가 같은 프레임에 모델을 바꾸는 기존 경로를 씀). 평점 25는 손님 만족도에 따라 생선구이 2회만으로는 모자랄 수 있다(손님 1명당 평점 1~10).

### USE-080 — 2일차 플레이 수정: 시설을 지으면 당근·버섯이 바로 난다 (2026-11-10)

- 상태 / 일자: **적용·테스트 통과** / 2026-11-10 / USE-079(건설 즉시 완성) 후속.
- 원인: 당근·버섯 지점은 하루 전환의 `refill`에서만 오늘 몫을 받고, 그 전에는 60초마다 1개(하루 2개 한도) 재생으로만 늘었다. 건설이 즉시 완성되자 텃밭을 지은 날에는 당근이 늦게 나왔다.
- 변경: `CRCampingSession`의 `finishBuild`가 `Config.nodeNeeds`에서 방금 지은 시설이 여는 재료(텃밭→당근, 버섯 원목→버섯)를 찾아 각 지점을 `NodeShares` 몫까지 채우고 `relocate`로 출현 위치(CR_Spawns 후보)를 고른다. `relocate`는 앞에서 선언만 하고 같은 로컬에 정의(메인 청크 로컬 수 그대로). 제공 기능 활용은 바뀌지 않았다(직접 구현 규칙 변경).
- 검증: 건설 테스트에 텃밭 건설 직후 당근 1·1, 버섯 0 확인 추가, 성장 테스트는 저장에 직접 쓴 텃밭이 다음 날 채워지는 경로로 남김(주석). 122/0, 저장 43/0, luac 문법 통과.
- 참고: 예전 저장에 `Building`으로 남은 시설은 복원 때 지점 복원(1440행) 뒤에 완성 처리(1523행)되므로 같은 채우기가 덮이지 않고 적용된다(소스 확인, Play 미확인).

### USE-081 — 2일차 플레이 수정: 텃밭 당근·원목 버섯 모델 복구 (2026-11-10)

- 상태 / 일자: **Scene·Lua 적용, Play 확인** / 2026-11-10 / 사용자 피드백("텃밭에 인터랙션할 당근이 없어").
- 원인: USE-073에서 노드 모델로 쓴 KawaiiLand `Carrot_plant_01~03`·`Mushroom_01~03`가 `KawaiiIsland_v3` 재생성 때 빠져 `CR_Node_Carrot1~3`·`CR_Node_Mushroom1~3`가 빈 위치 표시만 남았다. 서버 노드는 동작했지만 화면에 당근이 없었다. 사용자 저장(4일차)은 예전 코드로 텃밭을 지어 그날 당근이 0개였고, 재생(60초)으로 채워진다.
- 출처·종류: 재미스미스 제공(가져온 KawaiiLand 팩) `Prefabs/Vegetable plants/Carrot_plant_01~03`, `Mushroom_01~03`(배율 2). 직접 구현: 표시 규칙.
- 적용 위치: Scene `CR_Camp/CR_NodeLooks/CR_Look_<Key>`(노드와 같은 월드 위치: 당근 (-41,0,-0.5)·(-38,0,1)·(-35,0,-0.5), 버섯 (-70.5,0,3.6)·(-68,0,3.8)·(-69,0,0.2)) 아래 프리팹 인스턴스. 서버가 읽는 `CR_Nodes` 아래가 아니라서 노드 읽기에 영향이 없다. `CRGameplayClient`가 이름으로 한 번 찾아(`fx.looks`) 물고기·허브·조개와 같은 표시 루프에서 남은 수량>0일 때만 켜고, 출현 위치가 바뀌면 옮긴다.
- 검증: luac 문법, 122/0, 저장 43/0. Play에서 사용자 저장 복원 후 당근 모델이 처음엔 꺼져 있다가(남은 0) 재생 뒤 켜짐(클라이언트 `CR_Look_Carrot1` activeSelf true, 위치 -41,0,-0.5), 버섯은 원목 미건설로 꺼짐, Lua 오류·경고 없음.
- 추가 수정(같은 날, 사용자 "여전히 안 보여"): ① 새싹 모델(`Carrot_plant_01·02`, 배율 2)은 밭에서 거의 안 보여 세 지점 모두 다 자란 당근 `Carrot_plant_03` 배율 3(회전 40°·−25°·0°)으로 바꿨다. ② 사용자 저장은 텃밭이 예전 코드로 지어져 매번 당근 0개로 복원됐다(재생분은 저장 전에 Play를 끝내 사라짐). `CRCampingSession`에 `openNodes`(시설이 여는 노드 채우기)를 따로 두고, 저장 표시 `metadata.nodeFill`(이 채우기·하루 리필 때 true)이 없는 예전 저장은 복원 때 지어진 시설의 노드를 한 번 채운다. 테스트 추가(뽑아서 비운 당근은 다시 불러와도 0, 표시 없는 예전 저장은 1개씩, 버섯 0).
- 검증(추가): 122/0, 저장 43/0, luac 통과. Play 화면 캡처(임시로 메인 메뉴 끄기·텃밭 앞 순간이동, 캡처 뒤 원래대로 되돌림)로 텃밭 이랑 위 당근 확인, 복원 직후 바로 켜짐, Lua 오류·경고 없음.
- 미확인: 텃밭 건설 팻말(`CR_Site_Garden/Board_Notice`)이 완성 뒤에도 밭 가운데 앞을 가려 오른쪽 당근이 잘 안 보인다. 버섯 모델 위치(원목 미건설로 화면 미확인).

### USE-082 — 2일차 플레이 수정: 당근·버섯 채집 완료 창 그림·수량 (2026-11-10)

- 상태 / 일자: **Lua 적용** / 2026-11-10 / Play 캡처에서 발견("당근 +2.0"에 허브 다발 그림).
- 원인: 채집 완료 창(`HarvestResult`)이 음식 그림판 `CR_FoodArt`(생선·허브·조개…8칸)에서 생선·조개가 아니면 모두 허브(2번)를 골랐고, 수량을 실수 그대로 이어 붙였다.
- 변경: `CRGameplayClient` — 수량은 반올림 정수. 생선·허브·조개는 그대로, 그 밖(당근·버섯·쌀)은 같은 `CR_FoodArt` 이미지에 USE-073의 아이콘 그림판(`fx.iconTexture`, 4x4)을 끼우고 보관함과 같은 `invIcon` 칸(9 당근·10 버섯·11 쌀)을 쓴다. `art()`가 `CR_FoodArt`를 다시 그릴 때 처음 기록한 원래 그림판(`fx.foodArtTex`)으로 되돌린다. 제공 기능 활용은 바뀌지 않았다(직접 그린 아이콘 재사용).
- 검증: luac 문법, 122/0. Play 캡처는 아래 결과로 갱신.
- Play 확인: 임시 자동 입력(메인 메뉴 끄기·텃밭 순간이동·물주기/뽑기 입력, 확인 뒤 되돌림)으로 당근 채집 완료 창이 "당근 +2"와 당근 아이콘으로 나옴, Lua 오류·경고 없음. 캡처 `output/screens/day2_carrot_result_fixed.png`. 이 확인으로 사용자 저장의 당근 지점 2곳(Carrot1·2)을 뽑았다(가방 당근 +4).
- 미확인: 버섯·쌀 완료 창 그림(같은 경로, 화면 미확인).

### USE-083 — 남은 UI를 Cozy GUI Pack으로 교체: 미니게임 띠·재료 버튼·조작 버튼 (2026-11-10)

- 상태 / 일자: **Scene 적용, Play에서 점프·대시 Cozy 버튼 확인, Lua 오류 0건 / 메인 메뉴 버튼은 같은 날 사용자 요청("메인화면 버튼만 이전 ui로 돌려줘")으로 원래 글자 그림으로 복구** / 2026-11-10 / 사용자 요청: "현재 프로젝트 내 적용된 모든 UI를 Cozy GUI로 교체해줘".
- 출처·종류: **외부 에셋** `ImportAssets/Cozy GUI Pack` — 재미스미스 제공 실적 아님. 쓴 원본: `Buttons/Square/SquareButton2_wood`, `Buttons/Round/RoundButton2_turquoise`, `Buttons/Round/RoundButton1_green·turquoise·cream·wood`, `Headers/Header2`, `Labels/Label2·Label10`.
- 재미스미스 제공 UI는 그대로 쓴다: 기본 조이스틱(`JoyStickUI`, sg.UI.Joystick)과 조작 버튼(`ControlButtonUI`, 점프·대시, 쿨타임 채움)은 장치·스크립트를 유지하고 바탕 그림만 Cozy로 바꿨다. 점프·대시 아이콘(`UI_Icon_Jump`·`UI_Icon_DashAttack`)과 조이스틱 화살표는 Cozy에 같은 뜻의 그림이 없어 재미스미스 원본을 유지한다.
- 변경:
  - `Editor/Tools/make_cozy_fit.ps1` 표에 5개 추가 → `UI/Cozy/Fit_CR_Footer·HerbTitle·BasketLabel·Mix·TargetBadge.png`(기존 16장은 바이트 동일). 나무 버튼은 오른쪽 조각 경계에 원본의 세로선이 비쳐 오른쪽 조각을 64px로 넓혔다. 가져오기 설정은 기존 Fit과 같게(Sprite·알파 투명) meta를 복사하고 GUID만 새로 냈다.
  - 메인 메뉴 `CR_MenuSingle·Coop·Exit`: 한때 Cozy 버튼(초록·노랑·빨강) + 보이는 TMP 글자로 바꿨다가, 사용자 요청으로 원래 글자 그림(`MainMenu_Label_*`)과 투명 TMP(40pt, 알파 0, 커밋본 값)로 되돌렸다. 버튼 그림 3장(`Fit_CR_MenuSingle·Coop·Exit`)과 생성 표의 줄은 삭제.
  - 미니게임 `CR_FishFooter·ClamFooter·HerbFooter`(청록 알약), `CR_HerbTitle`(크림 리본), `CR_HerbBasketLabel`(크림 라벨), `CR_MixFish·Herb·Clam`(나무 버튼), `CR_TargetBadge`(노랑 라벨): 단색 Image → RawImage + Cozy 텍스처(20번 C-18 우회). 글자 없는 띠·제목은 Raycast Target 끔, 버튼은 Button Target Graphic을 새 RawImage로 다시 연결.
  - `CRGameplayClient.lua`: 위 9개를 `skinnedUI`에 추가 — RawImage가 되면서 근접 그림 묶음(arts)에 들어가 자식 글자가 숨겨지는 것을 막는다(함수 안 지역 표, 최상위 지역 변수 수 변화 없음).
  - 조이스틱·점프·대시(Image, MCP로 Sprite 연결 불가): Scene YAML에서 점프 바탕 → `RoundButton1_green`, 대시 바탕 → `RoundButton1_turquoise`, 조이스틱 바탕 → `RoundButton1_cream`(알파 0.6), 손잡이 → `RoundButton1_wood`로 `m_Sprite`·흰색·Preserve Aspect를 바꾸고 점프 테두리(`BG_Btn_Outline`)는 투명으로. 13줄만 바뀐 것을 diff로 확인.
- 추가(같은 날, 사용자 캡처 "안에 있는 애들이 안 바뀌었어" → "완료 창 안쪽" 선택):
  - 결과 창(채집 완료·손님 평가): 첫 줄 제목 뒤에 Cozy 리본 `CR_TitleRibbon`(`Headers/Header10` → `Fit_CR_TitleRibbon` 880×80), 음식·재료 그림 뒤에 Cozy 칸 틀 `CR_ArtSlot`(`Frames/Frame10` → `Fit_CR_ArtSlot` 540×540 9-slice).
  - 그리는 순서: MCP·Lua 모두 형제 순서를 바꿀 수 없어(20번 C-25) `CR_Panel` 아래 전체 크기 투명 컨테이너 `CR_PanelDeco`를 만들고 그 안에 리본·칸 틀을 먼저, 캡션 TMP와 `CR_FoodArt`를 뒤에 옮겨 넣었다(`move_entity`, 위치 유지 확인). 그래서 캡션·음식 그림은 이제 패널의 다른 그림보다 위에 그려진다.
  - `CRGameplayClient.lua`: 캡션 찾기가 `CR_Panel` 바로 아래만 보던 것을 `CR_PanelDeco`까지 보게 고침(안 고치면 캡션 위치 조정이 멈춘다). `fx.panelDeco`(초기화 안에서 정의, 최상위 지역 변수 증가 없음)가 `render()` 뒤에 칸 틀을 `CR_FoodArt`의 표시·위치·크기에 맞추고, 리본은 `HarvestResult`·`Result`일 때만 캡션 첫 줄 위치에 둔다.
  - 기존 버그 수정: `CR_Panel` RawImage의 UV Rect가 예전 그림용 잘라내기(0.165, 0.14, 0.67, 0.71)로 남아 Cozy 나무 테두리가 잘려 안 보였다(커밋본에도 있음). (0,0,1,1)로 바꿔 테두리가 보인다.
- 바꾸지 못한 것: 가까이 가면 뜨는 손 모양 상호작용(E) 버튼은 재미스미스 `InteractPromptUI.prefab`(패키지, 실행 중 생성)이다. 공식 문서상 바꾸려면 InteractPrompt의 UI Type을 Custom + TargetTracker 프리셋으로 바꾸고 길게 누르기·진행 표시·`Interact()` 호출을 직접 만들어야 한다(docs-confirmed, `zammy-docs://guide/01-editor/03-creator-elements/03-entity-reference/17-interact-prompt.md`). 이번에는 하지 않았다.
- 그대로 둔 것: 재료·요리·도구 그림(`UI/Farming`, `UI/Cooking`, 아이콘 그림판) — Cozy GUI Pack에는 음식·도구 그림이 없다. 놓기 미리보기·흙·그릇 같은 단색 게임 요소, 모달 어둡게 하기(`CR_ModalShade`)도 유지.
- 검증: luac 문법 통과(`lua.check_syntax`는 "Unable to validate"로 판정 불가), 122/0·43/0. Play: 메인 메뉴 원래 글자 그림 복구와 점프(초록)·대시(청록) Cozy 바탕 확인(`output/screens/cozy_menu_reverted_controls.png`), 로그에 Lua 오류 0건.
- 주의: Play는 디스크의 Scene을 읽어 조작 버튼이 바뀌어 보이지만, 편집 모드 에디터는 아직 예전 Sprite를 들고 있다(`BG_Btn` read-back = `UI_Base_Cir_100`, 사용자가 다시 열어도 그대로). 편집 모드에서 Scene을 저장하면 이 13줄이 되돌아가므로, 2026-11-10 메뉴 복구 저장 뒤 같은 13줄을 다시 적용했다.
- Play 확인(임시 훅: 메뉴 끄기, 클라이언트에서 HarvestGate·HarvestResult·Result 창 강제 표시 — 확인 뒤 되돌림, CRMainMenu 해시 원본과 일치): 허브 채집 창의 Cozy 리본 제목·바구니 라벨, 채집 완료 창의 리본·칸 틀·나무 테두리, 손님 평가 창의 리본을 화면으로 확인(`output/screens/cozy_herb_panel.png`·`cozy_harvest_result.png`·`cozy_sale_result.png`), Lua 오류 0건, 122/0·43/0.
- 미확인: 생선·조개 채집 중 하단 띠(채집 시작 전 화면만 봄), 재료 버튼·조리대 배지 화면, 조이스틱 바탕·손잡이(PC Play 화면에 조이스틱이 나오지 않음), 모바일 실기기.

### USE-084 — 영업 중 "오늘의 주문" 목록 상자 제거 (2026-11-10)

- 상태 / 일자: **Lua·Scene 적용, Play에서 `CR_OrderList` 없음·Lua 오류 0건 확인** / 2026-11-10 / 사용자 요청: 영업 중 오른쪽에 뜨는 "오늘의 주문" 상자 캡처와 함께 "이거 없애줘", 이어서 "안 없어졌어. 다시 고쳐".
- 변경 1: `CRGameplayClient.lua` `render()` — `CR_OrderList`를 영업 중에도 숨기고 목록 글자 갱신을 뺐다.
- 변경 1만으로 안 사라진 이유(runtime-observed): Play 중 `CR_OrderList`가 두 개(GameVo 아래) 생기고, 스크립트가 잡는 쪽만 숨겨졌다. 다른 쪽은 Scene 기본값(켜짐)대로 남아 예전 실행에서 Scene에 저장된 글자("의자 1 · 조개 수프 · 대기 중 · 107초", 손님 이름 없는 옛 형식)를 그대로 보여 줬다. 두 번째 사본이 왜 생기는지는 [미확인].
- 변경 2: Scene에서 `CR_OrderList`와 자식 TMP를 삭제했다(`delete_entity`). 남은 Lua 참조(`visible`의 nil 검사, 쓰지 않는 `OrderListText` 노출 변수, `skinnedUI` 항목)는 없어도 안전하다. 주문 내용은 좌석 위 주문 배지(`CR_OrderBadge*`)로 계속 보인다.
- 직접 구현: 표시 조건 한 줄. 재미스미스 제공 기능 변화 없음.

### USE-085 — 2일차 플레이 수정: 메뉴판 칸을 평판 별로 바로 해금 (2026-11-10)

- 문제: 메뉴판 2칸이 차면 정산 화면에서 120 G를 내고 칸을 사야 했고, 등록한 메뉴를 내리는 기능이 없어 ★2에서 연 당근구이를 올릴 수 없었다(사용자 "메뉴판은 평판에 따라 바로 해금되도록").
- 변경: `CRCookingRules` — `menuSlotCosts`·`MenuSlotCost` 삭제, ★2·★3 보상에 `{kind="menu",n=1}` 추가, `MenuSlotsFor(star)`(기본 2 + 받은 별의 menu 보상, 최대 4). `CRCampingSession` — `BuyMenuSlot` 명령 삭제(이제 알 수 없는 명령), `ClaimStar`에서 `menuSlots`를 `MenuSlotsFor`로 올림, 복원 때 도달한 별만큼 칸 보정(산 칸은 유지). `CRGameplayClient` — 별 보상 문구 "메뉴판 +1칸", 칸이 찼을 때 안내, 식당 개선 창은 "다음 칸 ★n에서 열림"만 표시하고 구매 버튼 비활성.
- 재미스미스 제공 기능: 새로 쓴 것 없음(기존 평판 창·식당 개선 창 UI 재사용). 직접 구현: 위 Lua 규칙.
- 검증: luac 4파일 통과, 격리 테스트 122/0(구매 테스트를 별 해금·저장 보정 테스트로 교체, 별 테스트에 칸 수 확인 추가), 저장 테스트 43/0, Play 로드 Lua 오류 확인(아래 보고). 실제 별 받기 뒤 메뉴판 화면은 Play에서 직접 보지 않았다[미확인].

### USE-086 — 2일차 플레이 수정: ★2 수달이 허브 당근구이를 주문 (2026-11-10)

- 문제: 손님은 자기 `likes` 목록의 요리만 주문하는데, ★2까지 오는 펭귄 3종·수달 누구에게도 `HerbCarrot`이 없어 당근구이 주문이 들어오지 않았다. ★3 조건(당근구이 8회)을 채울 수 없었다.
- 변경: `CRCookingRules` `guests.otter.likes`를 `{"ClamSoup","HerbCarrot","SeafoodSoup","MushroomRice","HerbGrilledFish"}`로(가중치 6:3:1:1:1). `CRCampingTests`에 "별마다 조건 요리를 그 전 별의 손님이 좋아한다" 검사 추가.
- 재미스미스 제공 기능: 새로 쓴 것 없음. 직접 구현: 손님 취향 설정값.
- 검증: luac 통과, 격리 테스트 123/0, 저장 테스트 43/0. Play에서 실제 수달 주문은 보지 않았다[미확인].

> 2026-11-10 병합: 팀원 커밋(게임플레이 폴리싱 #1·#2)의 USE-070~076은 이 저장소의 같은 번호와 겹쳐 USE-087~093으로 번호를 바꿨다(070→087, 071→088, 072→089, 073→090, 074→091, 075→092, 076→093).

### USE-087 — 필드 HUD를 모바일 목업 구조로 재배치 (2026-11-08)

- 상태 / 일자: **Scene·Lua 적용, Scene 저장, Play·화면 미확인** / 2026-11-08 / 사용자 요청: "이제 현재 가지고 있는 UI를 가지고 위와 같은 형태로 구현해줘"(기준: `output/ui/day-farming-mockup-mobile/01_field_view.png`).
- 출처·종류: 기존 Scene UI 재배치 + **외부 에셋** `Cozy GUI Pack/Buttons/Round/RoundButton1_yellow·cream`(재미스미스 제공 실적 아님). 새 UI는 만들지 않았다.
- 적용 위치(`KawaiiIsland_v3`, AnchoredCanvas 1280×720):
  - `CR_Hud`: 화면 위 가운데 980×104 → 왼쪽 위 상태 막대 500×84, (28, −14).
  - `CR_Use`: 오른쪽 아래 300×72 사각 → 점프·대시 위 원형 156×156, 기준점 가운데, (−250, 363), 텍스처 `RoundButton1_yellow`. 글자 칸(`Text (TMP)`) 여백을 −36×−56으로 늘림(자동 크기 12~24 유지).
  - `CR_Edit`: 메뉴 버튼 왼쪽 원형 84×84, (−100, −14), 텍스처 `RoundButton1_cream`.
  - `CR_OrderList`: 오른쪽 가운데 → 상태 막대 아래 왼쪽 (28, −110). 원형 행동 버튼과 겹치지 않게 옮김.
  - `CRGameplayClient`: HUD 글을 2줄로 줄임(`N일 · 단계  금고 G`, 색 점 + 가방 수(보관함 수), 손에 든 것; 저장 완료면 저장 상태 숨김). `CR_Hint` 아래 고정 안내 줄은 항상 숨김(행동 버튼이 대상 이름을 보여 줌). 경고 칩 `CR_ActionNotice`는 원래대로 위 가운데 알림 자리 사용.
- 하지 않은 것: 목업 02~04의 패널 구조. 작업 패널 `CR_Panel`(1060×650)은 화면을 거의 덮고 안쪽 그림 위치를 Lua가 이 크기 기준으로 잡아, 크기를 바꾸면 채집·조리 화면이 어긋난다. 입고대·귀환 준비 화면은 게임 기능 자체가 아직 없다. "가게로" 귀환 버튼도 대응 기능이 없어 그 자리에 기존 배치 편집 버튼(`CR_Edit`)을 두었다.
- 검증: RectTransform·텍스처 read-back 일치, `scene.save` `saved: true`·`isDirty: false`. `lua.check_syntax`는 "Unable to validate"로 실행되지 않아 문법은 패치 내용 검토로만 확인.
- 미확인: Play 화면에서 원형 버튼 글자 크기·줄바꿈, 상태 막대 글자 넘침, 네이티브 메뉴 버튼과 `CR_Edit` 간격, 실제 모바일 해상도.

### USE-088 — 기본 점프 버튼을 상호작용 버튼으로, 대시 아이콘을 고양이로 교체 (2026-11-08)

- 상태 / 일자: **Scene·Lua 적용, Scene 저장, Play·화면 미확인** / 2026-11-08 / 사용자 요청: "대쉬 버튼의 이미지를 고양이가 대쉬하는 이미지로 바꾸고, 펭귄이 점프하는 이미지는 손 이미지로 바꿔줘. 이걸 상호작용하는 버튼으로 교체할거야. 그리고 위쪽 살색 버튼은 없애줘."
- 출처·종류: **재미스미스 제공** 모바일 조작 버튼 `MainCanvas/ControlButtonUI/ControlUI/Btn_Action_Jump·Btn_Action_Dash`(Btn Action Device)와 `InputBindingHandler`, 제공 스프라이트 `Packages/com.v.gameframework.resources/.../UIResource/Sprite/Icon_Touch.png`(손 아이콘). 고양이 대시 아이콘 `UI/Icons/cr_icon_cat_dash.png`는 직접 제작(System.Drawing, 생성 스크립트는 세션 임시 폴더라 저장소에 없음; 가져오기 설정은 `UI_Icon_DashAttack.png.meta`를 복사해 Sprite·알파 투명) — 제공 실적 아님.
- 적용 위치:
  - `Btn_Action_Jump` `InputBindingHandler`: `Jump`/`Jump Button` → `Interaction`/`Interaction Button`. 기존 `CRGameplayClient.OnInput`이 `Interaction`을 `UseNearest`로 처리하므로 Lua 입력 코드는 그대로.
  - `Btn_Action_Jump/Icon`: Image(`UI_Icon_Jump`) → RawImage(`Icon_Touch`), 88×88. MCP 참조 도구가 PNG를 Texture2D로만 넣을 수 있어 Image(Sprite 전용)를 지우고 RawImage를 붙였다.
  - `Btn_Action_Dash/Icon`: 같은 방식으로 RawImage(`cr_icon_cat_dash`), 80×80. 대시 입력은 그대로.
  - `CR_Use`(USE-087에서 원형으로 만든 위쪽 상호작용 버튼) 삭제. `CRGameplayClient` render는 `this.Use`가 없을 때 건너뛰도록 보강(`UseText`는 기존 `txt`가 nil을 무시).
- 영향: 모바일에서 점프 버튼이 사라지고 그 자리가 상호작용이 된다(PC Space 점프 키 바인딩은 설정에 남아 있음). 버튼 위 행동 이름 글은 없어졌고, 대상 표시는 `CR_TargetBadge`가 맡는다.
- 검증: 바인딩·텍스처·RectTransform read-back 일치, `scene.save` `saved: true`·`isDirty: false`. `lua.check_syntax`는 "Unable to validate"로 실행되지 않음.
- 미확인: 버튼 Animator가 Icon Image 색을 바꾸던 연출이 RawImage에 적용되는지, 단축키 표시(HotKey)가 E로 바뀌는지, 실제 탭으로 상호작용이 열리는지, Play 화면.
- 제거(2026-11-08, 사용자 "대쉬 버튼 없애줘"): 재미스미스 기본 조작 UI의 `MainCanvas/ControlButtonUI/ControlUI/Btn_Action_Dash` Entity를 삭제하고 Scene 저장. 이 버튼을 Inspector 변수 `dashButton`으로 가진 `ControlButtonUIScript`(제공 `ControlButtonUI.lua`)는 선언만 하고 사용하지 않음을 소스로 확인. `KitchenRuntimeClient`는 이름으로 찾아 숨기기만 하므로 없어도 문제없음. 고양이 대쉬 아이콘(`cr_icon_cat_dash.png`)은 화면에서 더 쓰이지 않음. 키보드 대쉬 입력(캐릭터 기본 동작)은 그대로이며 미확인.

### USE-089 — 모든 상호작용 대상 위에 상시 표시되는 핀 (2026-11-08)

- 상태 / 일자: **Lua 적용, Play·화면 미확인** / 2026-11-08 / 사용자 요청: "이것과 같이 상호작용할 수 있는 대상에 대해 UI를 계속 띄워줘"(기준: 모바일 목업 01의 지점 핀).
- 출처·종류: 기존 Scene UI의 실행 중 복제(`CR_OrderBadge1` 아이콘 판, `CR_Cell` 이름판, `CR_Hint` 글자)와 직접 만든 아이콘 아틀라스 `UI/Icons/cr_icon_atlas.png`(USE-068). 새 Scene UI·에셋 없음. 제공 API: `uiService:Instantiate`·`SetParent`, `Camera:WorldToScreenPoint`, `rectTransform:ScreenToLocalPoint`(기존 `project`).
- 적용 위치: `CRGameplayClient` — `place.pinIcon`·`place.pins`·`place.pinClone`·`place.pin`·`place.pinsDraw`(render에서 상자 배지 다음에 호출). 대상: 채집 지점(남은 수가 있을 때만, 아이콘 생선·허브·조개), 생선 화구(4)·손질대(5)·찻주전자(6)·수프 솥(7), 재료 보관함·메뉴판(아이콘 없이 이름판만). 이름판 글은 기존 `targetLabel`("얕은 물 · 2마리" 등). 가장 가까운 대상은 아이콘을 크게(78), 이름판을 노랗게. 상자(자체 배지)·손님 식탁·모닥불·빈 지점은 제외. 작업 패널·메인 메뉴·배치 편집 중에는 숨김. 위치는 기존 `shotConfig.badges` 경로로 매 프레임 따라감. 기존 단일 대상 배지 `CR_TargetBadge`는 필드에서 끔(배치 편집 표시는 그대로).
- 검증: 패치 read-back. `lua.check_syntax`는 "Unable to validate"로 실행되지 않음. RawImage `raycastTarget`은 문서에 Image만 있어 pcall로 감쌌다.
- 미확인: Play 화면에서 핀 크기·이름판 글자 크기와 가독성(`CR_Cell` 원본을 150×36으로 늘린 모양), 핀이 화면 터치·카메라 드래그를 가로막는지, 핀 수가 많을 때 화면 혼잡, 위쪽(y>250) 핀 숨김 규칙이 새 HUD 위치와 맞는지.
- 가림 처리(2026-11-08, 사용자 "다른 메쉬에 가려진 대상은 아이콘이 뜨지 않도록 해줘"): `place.pinVisible` — `GameCamera:ScreenPointToRay`로 대상 위 0.8m 지점을 지나는 카메라 Ray를 만들고 `PhysicsService:RaycastWithHit`(문서 확인)로 검사. 대상 중심 반경 약 1.6m 안의 충돌은 대상 자신으로 보고 표시, 그보다 앞의 실체 Collider면 핀 숨김. Trigger(구역)는 지나쳐 다시 검사(최대 4회); Client에서 `isTrigger`를 못 읽으면 지나침(핀이 잘못 사라지지 않게). 마스크 -197 = 기본(-5)에서 6 Own·7 Other 제외 → 플레이어 캐릭터는 핀을 가리지 않음. 0.2초마다 그리는 `pinsDraw`에서 판정. 미확인: Collider가 없는 모델(풀 등)은 가림 판정 불가, 대상 자기 소품이 1.6m보다 넓으면 스스로 가리는 경우, Client에서 `isTrigger` 읽기 가능 여부.
- 가림 처리 수정(2026-11-08, 사용자 "안가려지는데?" — 천막(Awning, Default 레이어·볼록 MeshCollider) 뒤 핀이 그대로): 콘솔에 `UCollisionWrap: Collider lookup GameObject 'Tree_01' has no VObject` 반복 → `RaycastWithHit`는 Entity가 아닌 Collider에서 오류 로그를 남김. 또 Client에서 `isTrigger` 읽기 실패 시 "지나침" 규칙 때문에 천막도 지나쳐 핀이 남은 것으로 판단. 조치: `PhysicsService:Linecast`(문서 확인, boolean만 반환, 레이어 이름 배열)로 교체 — 카메라 Ray 시작점에서 대상 위 0.8m 지점 1.8m 앞까지 `{"Default"}` 레이어만 검사, 적중이면 숨김. 장면에 Trigger Collider 없음(구역은 거리 기반)을 확인. `[CR_PIN_HIDE]` 진단 로그(첫 오류, 200회마다 숨김 수) 추가. 미확인: Play 결과.
- 가림 처리 수정 2(2026-11-08, 사용자 "이젠 아예 안보여"): 진단 로그상 판정의 약 70%가 가려짐, 막은 물체는 `Zone1`(카메라 3.9m 앞) — `CR_Camp/ZoneManager/Zone1`은 ZoneManager가 실행 중 만드는 Sphere Trigger(Default 레이어)로, 카메라 밖→대상 안쪽 선이 매번 표면에 닿음. 조치: Linecast를 카메라→대상, 대상→카메라 양방향으로 하고 둘 다 맞을 때만 숨김(Unity 물리 조회는 구·상자를 안쪽에서 맞히지 않으므로 대상이나 카메라를 감싼 구역은 한쪽만 맞음; 천막처럼 사이의 실체는 양쪽 다 맞음). 이름 진단 코드는 제거(RaycastWithHit 오류 로그 방지), 200회마다 숨김 수 로그는 유지. 미확인: Play 결과, 오목 MeshCollider(지형) 뒤쪽은 한쪽만 맞아 표시될 수 있음.
- 가림용 충돌체(2026-11-08, 사용자 "아직 보일때가 있어" → "가림용 충돌체 추가"): 물리 판정은 충돌체 기준이라 `Tree_Birch`(줄기 Capsule 반지름 0.5만 있음)의 잎 뒤 대상은 가려지지 않음. 조치: 직접 만든 프리팹 `HealingForest/Environment/CR_PinOccluder.prefab`(레이어 1 TransparentFX, SphereCollider 반지름 1, 렌더러 없음 — 사용처 없던 레이어를 가림 전용으로 지정; 에디터 도구로 레이어 지정 불가해 프리팹 파일에 레이어를 담음). `gameframework.set_layer_collision`으로 TransparentFX와 0·1·2·4·5·6·7 레이어 충돌을 모두 끔(캐릭터 이동·충돌 이벤트 영향 없음). 캠프 `Tree_Birch` 8개·`Tree_Birch(Clone)` 2개 아래 로컬 (0,3.6,0), 배율 1.6으로 배치, Scene 저장. Lua `place.pinLayers`={"Default","TransparentFX"}. 미확인: 잎 크기와 구 크기 일치, 카메라 충돌 회피가 TransparentFX를 장애물로 보는지, 섬 바깥 나무(`Tree_01`, Entity 아님)는 미적용.
- 반경 표시로 교체(2026-11-08, 사용자 "raycasting을 없애고, 플레이어 반경으로 아이콘을 표시하도록 바꿔줘"; 앞서 렌더링 기반 판별 문의 — `Renderer.isVisible`/`rendererVisible`은 문서상 카메라 시야·그림자·Scene 카메라 기준이라 가림 판정 불가로 답함): `place.pinVisible`이 로컬 캐릭터와 대상의 수평 거리 `place.pinRadius`(10m) 이내일 때만 핀 표시. 카메라 Linecast 가림 판정·진단 로그 제거. 가림용 충돌체 되돌림: `CR_PinOccluder` 인스턴스 10개 삭제, 프리팹·meta 삭제, Addressables `GF_User_Config.asset`에 자동 등록된 해당 항목 제거, TransparentFX 레이어 충돌표 원래대로(무시 쌍 0-5·4-5·5-6·5-7만 남음), Scene 저장. 미확인: Play에서 10m가 적당한지.
- 핀 높이(2026-11-08, 사용자 "오브젝트와 위에 뜨는 아이콘 간의 거리를 줄여줘"): 핀을 대상 기준 높이 2.2m → 1.5m(`place.pinHeight`, 미설정 시 1.5)로 낮춤. 미확인: Play에서 키 큰 소품(화로·메뉴판)에 아이콘이 겹치는지.
- 핀 크기(2026-11-08, 사용자 "오브젝트 아이콘 크기를 좀 줄여줘"): 핀 아이콘 64×64 → 48×48(`place.pinSize`, 미설정 시 48). 미확인: Play.

### USE-089 수정 — 핀을 그림만으로, 거리와 관계없이 화면 전체에 (2026-11-08)

- 상태 / 일자: **Lua·텍스처 적용, Expose 값 연결은 동기화 미확인, Play·화면 미확인** / 2026-11-08 / 사용자 요청: "텍스트는 제거하고 모두 그림으로 대체해줘. 그리고 가까이 갔을 때 보이는게 아니라 화면 전체를 대상으로 상호작용할 수 있는 대상에 대해 UI를 띄워줘".
- 변경: 이름판(`CR_Cell` 복제)과 글(`CR_Hint` 복제)을 없애고 아이콘(64×64)만 남김. 가장 가까운 대상 강조(크기·노란 판)와 화면 위쪽(y>250) 숨김 규칙 삭제 → 거리와 화면 위치에 관계없이 화면에 들어온 모든 대상에 같은 크기로 표시. 재료 보관함·메뉴판은 새 아틀라스의 그림 사용.
- 새 에셋(직접 제작, 제공 실적 아님): `UI/Icons/cr_pin_atlas.png`(4×2×256 px, 1 재료 보관함 나무 상자, 2 메뉴 칠판), 생성 스크립트 `Editor/Tools/make_pin_atlas.ps1`(`make_icon_atlas.ps1`과 같은 그림체·칸 배치). 가져오기 설정은 `cr_icon_atlas.png.meta` 복사.
- Lua: `this.PinAtlas=__EX_VARIABLE__.asset.texture2D()`를 Expose 목록 맨 끝(IconAtlas 다음)에 추가(기존 순서 유지, 문서 근거: RawImage.texture 예제의 `asset.texture2D()`). `place.pinIcon`을 {칸, 핀 아틀라스 여부}로 바꾸고, 아틀라스가 없으면 그 대상은 핀을 만들지 않음.
- 미확인: Lua 저장 뒤 `CR_CRGameplayClient`(KawaiiIsland_v3)에 `PinAtlas` 키가 정해진 재시도(약 3.5초) 안에 나타나지 않아 값을 연결하지 못함 — Unity 창으로 돌아가 스크립트가 다시 가져와진 뒤 `PinAtlas`에 `cr_pin_atlas.png`를 연결해야 보관함·메뉴판 핀이 보인다. `lua.check_syntax` 실행 안 됨. Play 화면에서 핀이 많을 때 혼잡·HUD와 겹침.

### USE-089 수정 2 — 식탁·빈 상자 아이콘 추가, HUD를 핀 위에 (2026-11-08)

- 상태 / 일자: **Lua·텍스처·Scene 적용, Scene 저장, PinAtlas 값 연결은 동기화 미확인, Play·화면 미확인** / 2026-11-08 / 사용자 요청: "현재 그림이 없는 대상은 새로 만들어줘. 그리고 HUD에 띄워져 있는 UI가 최상단에 보이게 해줘. 상호작용 아이콘이 더 먼저 보이면 안돼".
- 그림: `cr_pin_atlas.png`에 3 손님 식탁(둥근 탁자·의자), 4 재료 상자(손잡이 바구니) 추가(`make_pin_atlas.ps1` 갱신, 직접 제작). 식탁은 배치된(`metadata.layout`에 있는) 것만, 재료 상자는 비어 있을 때만 핀 표시(채워지면 기존 재료 배지).
- HUD 최상단: Lua API에 형제 순서 변경 함수가 없어(`GameEntity` 메서드 목록 확인), 핀과 상자 배지를 AnchoredCanvas의 첫 자식이자 화면 전체 크기인 재미스미스 제공 `JoyStickUI` 아래에 붙인다(`place.pinLayer`). 그 뒤에 오는 HUD(`CR_Hud`·`CR_OrderList`·`CR_ActionNotice`·`CR_Edit`·메인 메뉴·작업 패널)가 핀 위에 그려지고, MainCanvas(정렬 1000: 점프·대시·메뉴 버튼)는 원래부터 위.
- 입력: 핀·배지 원본 `CR_OrderBadge1` RawImage의 Raycast Target을 꺼서(Scene 값) 복제본이 조이스틱·화면 터치를 가로채지 않게 함. 주문 배지·보관함·메뉴 카드의 탭은 Lua가 좌표로 판정하므로 영향 없음(코드 확인, 실행 미확인).
- 시도 후 되돌림: Scene에 빈 레이어 `CR_PinLayer`를 MCP `create_entity`(ui)로 만들었으나 RectTransform 없이 생성되며 도구가 실패해 바로 삭제했다.
- 미확인: `PinAtlas` Expose 키가 여전히 Inspector에 동기화되지 않아 보관함·메뉴판·식탁·상자 핀은 연결 전까지 안 보임. 조이스틱이 꺼지는 상황(PC 빌드 등)에서 핀도 함께 사라지는지, 핀이 조이스틱 손잡이 위에 그려지는 모습, Play 화면.

### USE-089 수정 3 — 핀 아틀라스 연결 방식 변경 (2026-11-08)

- 상태 / 일자: **Scene·Lua 적용, Scene 저장, Play 미확인** / 2026-11-08 / 사용자 요청: "연결해줘".
- 변경: Expose `PinAtlas`가 Inspector에 끝내 동기화되지 않아 선언을 지우고, AnchoredCanvas에 기존 아틀라스 보관용 RawImage(`CR_OrderBadge1(Clone)`)를 MCP로 복제한 `CR_OrderBadge1(Clone)(Clone)`에 `cr_pin_atlas.png`를 연결(색 알파 0, Raycast Target 끔). `CRGameplayClient.OnStart`가 이 이름으로 찾아 텍스처만 `fx.pinTexture`에 담고 숨긴다. 로그 `[CR_PIN] pinAtlas=true/false`로 연결 확인 가능. 이름 변경 도구가 없어 복제본 이름을 그대로 쓴다(Scene에서 이름을 바꾸면 Lua 문자열도 같이 바꿔야 함).
- 검증: 텍스처·색·Raycast read-back 일치, `scene.save` `saved: true`. Play 미실행이라 로그·화면 미확인.

### USE-088 수정 — 고양이 대시 아이콘을 플레이어 캐릭터 모습으로 다시 그림 (2026-11-08)

- 상태 / 일자: **텍스처 교체, Unity 가져오기·화면 미확인(작업 시 Play 중)** / 2026-11-08 / 사용자 요청: "고양이 대쉬 그림은 얘를 참고해서 다시 그려줘"(참고: 게임 속 플레이어 고양이 캐릭터 캡처).
- 변경: `UI/Icons/cr_icon_cat_dash.png`를 같은 파일(같은 GUID)로 덮어씀 — 흰 실루엣 대신 캐릭터처럼 큰 둥근 머리의 황갈색 고양이, 짙은 갈색 귀 안쪽, 검은 눈과 하이라이트, 분홍 볼, 왼쪽으로 달리는 자세와 흰 속도선. 아이콘 아틀라스와 같은 그림체(굵은 흰 테두리·짙은 선). 생성 스크립트 `Editor/Tools/make_cat_dash_icon.ps1`(직접 제작, 제공 실적 아님). `Btn_Action_Dash/Icon` RawImage 연결은 그대로.
- 미확인: Play 종료 뒤 Unity가 새 그림을 다시 가져오는지, 대시 버튼(70→80 칸) 안에서의 크기·대비.
- 재수정(같은 날): 사용자 요청 "UI_Icon_DashAttack가 기반으로 만들어져야 하긴 해. 다만 보여준 캐릭터는 실루엣을 참고하기 위함이야". 색칠 그림을 버리고 **재미스미스 제공 `UI_Icon_DashAttack` 스타일**로 다시 그림 — 밝은 흰색(240) 한 덩어리 실루엣, 눈·코·앞발·뒷다리 경계는 투명으로 뚫고, 뒤쪽에 반투명 흰 속도선 3줄. 실루엣만 캐릭터를 따름(큰 둥근 머리, 작은 귀, 통통한 몸, 앞으로 뻗은 앞발, 뒤로 찬 뒷다리, 꼬리). `make_cat_dash_icon.ps1`도 이 방식으로 다시 씀. 작업 시 Play 중이라 Unity 가져오기·화면 미확인.
- 재수정 2(같은 날): 사용자 요청 "고양이가 두팔 두다리 벌려서 앞으로 점프하는 느낌으로". 같은 `UI_Icon_DashAttack` 스타일(흰 한 덩어리·투명 컷아웃·반투명 속도선)로 자세만 바꿈 — 큰 둥근 머리를 앞에 두고 앞다리 둘은 앞쪽 위·아래로, 뒷다리 둘은 뒤쪽 위·아래로 쭉 벌린 도약 자세, 꼬리는 위로. 속도선은 다리와 겹치지 않게 위·가운데·아래 뒤쪽으로 옮김. 화면 반영 미확인.
- 재수정 3(같은 날): 사용자 요청 "이런 포즈로 다시 만들어줘"(달려들듯 도약하는 고양이 실루엣 참고 그림, 그림 자체는 쓰지 않음). 같은 `UI_Icon_DashAttack` 스타일로 자세를 바꿈 — 어깨로 솟는 긴 몸, 턱 밑으로 앞으로 뻗은 앞발 둘, 아래 뒤로 쭉 편 뒷다리 둘, 뒤로 휘어 뻗은 긴 꼬리, 뾰족한 두 귀. 오른쪽을 보도록 그린 뒤 좌우를 뒤집어 기본 대시 아이콘처럼 왼쪽으로 달리게 하고 속도선은 오른쪽 뒤에 둠. 눈과 앞발·뒷다리 경계는 투명 컷아웃. 화면 반영 미확인.
- 재수정 4(같은 날): 사용자 요청 "고양이 몸은 모두 흰색으로 채워주고 몸체와 얼굴을 이것처럼 바꿔줘"(이전 둥근 머리 버전 캡처 참고). 도약 자세(앞발 앞으로, 뒷다리 뒤로, 긴 꼬리)는 유지하고, 머리·몸을 캐릭터형으로 — 큰 둥근 머리와 작은 귀, 앞을 보는 얼굴(하이라이트 있는 두 눈·작은 코만 투명 컷아웃), 통통한 몸. 몸·다리의 경계선 컷아웃은 없애 몸 전체를 흰색으로 채움. 왼쪽으로 직접 그려 좌우 뒤집기는 없앰. 화면 반영 미확인.

### 수정 기록 — 가려진 땅에 외곽선이 그려지던 문제 (2026-11-08)

- 상태 / 일자: **프리팹 수정, Play·화면 미확인** / 2026-11-08 / 사용자 보고: "땅 부분이 다른 객체에 가려졌을때만 아웃라인이 그려져".
- 원인: 외부 에셋 KawaiiLand의 지형 타일 프리팹 19종(`Prefabs/Tiles/` Tile_Grass_plane·Tile_Grass_cube·Cliff_Edge_1~4·Cliff_Corner_outside·Cliff_corner_inside·Farmland_01~06·Tile_road·Tile_road_curse·Tile_road_end·Tile_crossroads_3·4)이 Unity 레이어 6을 쓰는데, 이 프로젝트에서 6은 재미스미스 시스템 레이어 **Own**(내 캐릭터, `Project.VLayer.asset`, 읽기 전용)이다. 내 캐릭터가 가려질 때 윤곽을 보여 주는 표시가 땅에도 적용됐다. 땅 재질·셰이더(외곽선 0)·LineRenderer·기즈모는 원인이 아님을 확인.
- 조치: 19개 프리팹의 `m_Layer` 6 → 0(Default). 씬(KawaiiIsland_v3·CampIsland)에는 레이어 재정의나 레이어 6 직접 객체가 없어 프리팹 수정으로 모든 타일에 반영. 레이어 충돌표상 Default는 Own·Other와 충돌하므로 캐릭터가 땅에 서는 것은 그대로(설정 확인, 실행 미확인). Lua는 레이어를 쓰지 않음.
- 미확인: 재미스미스의 가려짐 윤곽 기능이 Own 레이어 기준이라는 점은 문서가 아닌 레이어 이름과 증상으로 추정. Play에서 외곽선이 사라졌는지, 땅 위 이동·충돌이 그대로인지.

### USE-090 — 가장 가까운 상호작용 대상에 플레이어와 같은 툰 외곽선 (시험: 생선 화구) (2026-11-08)

- 상태 / 일자: **Scene·Lua·재질 적용, Scene 저장, Play·화면 미확인** / 2026-11-08 / 사용자 요청: "상호작용 대상이 가까이 있을 때, 아웃라인 효과가 내 캐릭터의 아웃라인 효과처럼 보여졌으면 좋겠어" → 방식 선택 "툰 외곽선".
- 확인한 사실: 플레이어 고양이(`Characters/Player/SuriyunCat`, Suriyun Pspsps `M_Chibi_Cat_*`)는 Unity Toon Shader(`com.unity.toonshader` 0.12.0-preview, `UnityToon.shader`) 재질로 외곽선 두께 2·흰색(광원·기본색과 섞임)을 쓴다. 재미스미스 "Own" 레이어 가림 윤곽은 Lua에서 레이어가 읽기 전용(`GameEntity.layer`)이라 대상별로 켤 수 없어 쓰지 않음. 문서에 외곽선 API 없음.
- 출처·종류: 외부 패키지 Unity Toon Shader(재미스미스 제공 실적 아님). 직접 만든 재질 `HealingForest/Materials/CR_Outline_WinterTheme.mat`(Winter_Theme 아틀라스 텍스처), `CR_Outline_KitchenMetal.mat`(Cooking Kitchen Restaurant 금속 텍스처) — `M_Chibi_Cat_00.mat` 복사, 기본 텍스처만 교체, 노멀맵 제거, 1차 그림자색 회색으로, 외곽선 두께 0.
- 적용 위치: `CR_Camp/CR_StationGrill`의 Stove(→ WinterTheme), Pan_2_A·CookingPot_1_A·Pan_1Cover_A(→ KitchenMetal)의 첫 재질 슬롯. 그루터기·모래 원판은 그대로. `CRGameplayClient` — `place.outlineSet`(시설 그룹 아래 Renderer 중 공유 재질 이름이 `CR_Outline_`인 것의 개별 재질 인스턴스 수집, `[CR_OUTLINE] <키> materials=N` 로그), `place.outlineDraw`(가장 가까운 대상만 `_Outline_Width`=2, 이전 대상 0; 패널·메인 메뉴 중에는 끔). 재질 API는 기존 랜턴 코드와 같은 `Renderer.material`·`Material:SetFloat` 경로, `Renderer.sharedMaterial`은 문서 확인.
- 다음 단계: 아래 확장 적용으로 진행함.
- 확장 적용(2026-11-08, 사용자 "확인 후 나머지 적용"): 사용자 Play에서 `[CR_OUTLINE] Depot materials=0`(전환 전이라 정상) 확인, Lua 오류 없음(같은 Play의 NullReferenceException은 엔진 `ClientPhysicsEventRequestHandler.OnCollisionEnter`에서 발생, 외곽선 코드와 무관). 재질 8개를 같은 방식으로 추가 — `CR_Outline_TableDining`·`CrateWood`(원본 기본색 틴트 반영)·`BarrelOak`·`BoardDisplay`(틴트 0.9)·`Stump`·`KayKitRestaurant`·`GrassBroadLeaf`·`RockFlatMoss`; 원본 재질의 `_BaseMap` 텍스처 사용, 1차 그림자색 = 틴트 × (0.82, 0.8, 0.86). 연결: 손질대 Table_Dining·Crate_Wood(Clone)×3, 수프 솥 Stove(WinterTheme)·stew_pot, 찻주전자 Stove(WinterTheme), 보관함 Barrel_Oak, 메뉴판 Board_Display(첫 슬롯만, 화면 슬롯 유지), 식탁 8개의 Stump, 허브 Grass_BroadLeaf_S×3, 조개 Rock_Flat_Moss×3. Lua: `place.outlineSet`이 그룹이 없는 대상은 `place.outlineFind`로 루트를 찾음 — 식탁은 `worlds.Table`/`CR_TableN` 그룹 전체, 메뉴판·채집 지점은 기존 `rimFx`와 같은 이름·반경 탐색. Asset 가져오기는 기존 `HaonCharacterSetup` 요청 파일 `refresh` 동작으로 수행. 제외: 재료 상자(현재 규칙 `boxes={}`로 비활성), 작살 낚시 지점(대상 모델 없음), 배치 미리보기 그루터기. Lua 문법 검사는 "Unable to validate"로 실행 안 됨.
- 수정(2026-11-08, 사용자 "이상한 빛이 나는데요?" — 찻주전자 근처 큰 흰 번짐): Play 로그상 모든 대상이 `materials=0`이라 외곽선은 켜진 적이 없었고, 번짐은 툰 재질 자체 원인. UTS `_Is_Filter_LightColor`가 0이면 추가 광원(점광원) 색을 상한 없이 더함(`UniversalToonBodyDoubleShadeWithFeather.hlsl` 확인) → 가까운 불빛에서 흰색 초과·블룸으로 추정. 재질 10개 모두 `_Is_Filter_LightColor` 1(셰이더 기본값), `_RimLight` 0. `materials=0` 원인: 문서의 Material 속성에 `name`이 없음 → 식별을 `Material:IsKeywordEnabled("_IS_OUTLINE_CLIPPING_NO")`(문서 확인 메서드, UTS 외곽선 패스 키워드)로 변경. `rimFx.add`는 툰 재질이면 `_RimColor`/`_RimPower`를 건드리지 않음(오류 로그 제거). 미확인: 번짐이 사라졌는지, 키워드 판정이 런타임에서 true인지.
- 수정 2(2026-11-08, 사용자 "번짐 아직도 있어"): 위 수정 뒤 Play에서 외곽선 판정은 동작(`Kettle materials=1`, `Prep=4`, `Soup=2`, `Table2=1`)했으나 번짐 유지. 외곽선이 꺼져 있던 첫 Play에도 번짐이 있었으므로 외곽선 원인 아님. 원인: `HealingForest/Environment/Props/Stove/Stove.fbx`의 가져오기 설정이 접선 없음(`tangentImportMode: 2`)이고, UTS는 노멀맵이 없어도 접선 행렬로 법선을 계산 → 접선 0에서 NaN 화소 → 블룸이 번짐으로 퍼짐(추정, 화로 3곳 모두 해당). 다른 전환 모델(오크통·식탁·나무상자·그루터기·stew_pot·풀·바위·메뉴판·주방 도구)은 모두 MikkTSpace 계산(3). 조치: `Stove.fbx.meta`만 `tangentImportMode` 3으로 바꾸고 다시 가져옴(Lit 재질의 다른 Stove 사용처에는 영향 없음). 미확인: Play에서 번짐 소멸.
- 수정 3(2026-11-08, 사용자 "툰 아웃라인은 제대로 노출되지 않아"): UTS 외곽선은 `_Outline_Width × 0.001`만큼 오브젝트 공간 법선 방향으로 밀어냄(`UniversalToonOutline.hlsl`) → 미터 단위 소품에 두께 2는 약 2mm로 거의 보이지 않음. 또 `_Is_BlendBaseColor` 1이라 외곽선 색이 기본 텍스처 색과 섞여 소품과 구분되지 않음. 조치: Lua `outlineWalk`가 대상 아래 WorldObject를 따라가며 툰 재질과 `lossyScale`(문서 확인)을 모아, 두께를 `place.outlineWorld`(0.035m) ÷ (0.001 × 배율)로 개별 지정. 로그에 첫 재질의 두께 표시. 재질 10개 `_Is_BlendBaseColor` 0(흰 `_Outline_Color` × 주광원색). 미확인: 실제 두께가 적당한지, 각진 모델(분리된 법선)에서 모서리 틈이 보이는지.
- 수정 4(2026-11-08, 사용자 "메인화면에서 버튼 클릭이 안돼"): 수정 3의 `local function outlineWalk`로 `CRGameplayClient.lua` 메인 청크 지역 변수가 Lua 한도 200을 넘어 스크립트가 로드되지 않음(콘솔 `:2548: too many local variables (limit is 200)`) → 메인 메뉴 등 클라이언트 UI 전체 무반응. `place.outlineWalk`(테이블 필드)로 바꿔 지역 변수 수를 수정 3 이전과 같게 되돌림. 이 파일에는 새 최상위 `local`을 추가하지 않는다. 미확인: Play에서 로드 정상 여부.
- 수정 5(2026-11-08, 사용자 "아웃라인을 노멀로 계산하는게 아니라 외곽선에 대해서만 지정할 수 있어?" → 1안 "바꿔줘"): 재질 10개의 외곽선 방식을 UTS 법선 방식(`_OUTLINE_NML`)에서 위치 확대 방식(`_OUTLINE_POS`, `_OUTLINE` 1)으로 변경 — 정점을 모델 중심에서 바깥으로 밀어 각진 모델의 모서리 틈 없이 바깥 윤곽만 따름. 셰이더가 이 방식에서 두께를 2배로 하므로 `place.outlineWorld` 0.0175(화면상 약 3.5cm 유지). 화면 기준 실루엣(렌더러 확장 C#)은 프로젝트 지침상 미채택. 미확인: 기준점이 바닥인 모델의 위·아래 두께 차, 오목한 부분 표현.
- 수정 6(2026-11-08, 사용자 "아웃라인을 더 두껍게 해줘"): `place.outlineWorld` 0.0175 → 0.035(위치 확대 방식 2배 포함 화면상 약 7cm).
- 수정 7(2026-11-08, 사용자 "상호작용 대상의 아웃라인을 캐릭터한테 적용된 아웃라인과 동일하게" → 색 "흰색으로"): 재질 10개를 플레이어 고양이(`M_Chibi_Cat_00`) 외곽선 설정과 같게 — 법선 방식(`_OUTLINE_NML`, `_OUTLINE` 0), `_Is_BlendBaseColor` 1(흰 `_Outline_Color`에 기본색 혼합). 법선 방식은 두께를 2배로 하지 않으므로 `place.outlineWorld` 0.035 = 약 3.5cm. 두께는 소품 배율이 달라 고양이의 값 2를 그대로 쓰지 않고 Lua 계산 유지. 미확인: 각진 모델 모서리 틈 재발, 고양이와 같은 두께로 보이는지, 혼합으로 소품마다 테두리 색이 달라 보이는 정도.
- 수정 8(2026-11-08, 사용자 "상호작용 아웃라인은 하얀색으로 바꿔줘"): 재질 10개 `_Is_BlendBaseColor` 0 — 기본색 혼합 없이 흰 `_Outline_Color` × 주광원색. 미확인: Play 화면.
- 수정 9(2026-11-08, 사용자 "픽셀 쉐이더를 기준으로 그리게 해서 평면 형식으로" → 2안 "화면 픽셀 두께가 일정한 외곽선 셰이더"): Unity Toon Shader 재질을 걷어내고 원래 재질로 되돌린 뒤 외곽선 패스만 추가. 직접 만든 셰이더 3개 `HealingForest/Materials/CR_Outlined_ZammySmithLit`·`CR_Outlined_ZammySmithSimpleLit`·`CR_Outlined_URPLit` — 원본(`ZammySmith/Lit`·`ZammySmith/SimpleLit`(재미스미스 제공 패키지 `com.v.gameframework.resources`), URP `Lit`)의 Properties를 그대로 복사하고 FORWARDLIT·SHADOWCASTER·DEPTHONLY·DEPTHNORMALS·META 패스를 `UsePass`로 재사용, 외곽선 패스(`SRPDefaultUnlit`, Cull Front, 법선을 화면에 투영해 `_OutlinePixels` 픽셀만큼 밀어냄, 0이면 정점을 화면 밖으로 보내 그리지 않음, 단색 `_OutlineColor` 흰색) 추가. 재질 10개 `CR_OL_*`는 원본 재질 복사본(셰이더만 교체, `CR_SCREEN_OUTLINE` 키워드·`_OutlinePixels` 0 추가)으로 같은 26개 렌더러 첫 슬롯에 연결. 재질 슬롯 추가는 에디터 도구가 배열 크기 변경을 지원하지 않아 대신 셰이더 결합 방식 사용. Lua: `place.outlineWalk`가 `CR_SCREEN_OUTLINE` 키워드로 재질을 찾고 `place.outlineDraw`가 `_OutlinePixels`를 `place.outlinePixels`(3)/0으로 전환; `rimFx`는 이 재질을 건너뜀(금색 테두리와 중복 방지). 이전 UTS 재질 `CR_Outline_*` 10개와 Addressables 자동 등록 항목 10개 삭제. 직접 만든 셰이더 사용 — Unity 기본 셰이더 기능만 쓰지만 재미스미스 실행·빌드 호환 미확인. 미확인: Play 화면, 각진 모델 모서리 틈, SRP Batcher 비호환에 따른 그리기 비용(외곽선 속성이 UnityPerMaterial 밖).
- 수정 10(2026-11-08, 사용자 "처음 다가가면 아웃라인이 바로 안 뜨고, 멀어졌다가 다시 다가가면 그때부터 생겨"): 첫 접근 때 `Renderer.material`로 개별 재질 인스턴스가 만들어지는 같은 프레임에 넣은 `_OutlinePixels`가 유지되지 않은 것으로 추정(문서: getter가 인스턴스 초기화를 일으킬 수 있음). `place.outlineDraw`가 같은 대상이 가까이 있는 동안 매 render(0.2초)마다 두께를 다시 넣도록 변경. 미확인: Play.
- 미확인: 재미스미스 실행 환경에서 Unity Toon Shader의 외곽선 패스가 실제로 그려지는지(빌드·출시 포함), 재질 교체 뒤 화구·냄비의 색감 변화, 외곽선 두께 2가 시설 크기에 맞는지, `material.name` 접근이 가능한지(실패 시 해당 시설은 외곽선 없음, pcall로 보호).

### USE-091 — 지도 장식 충돌체를 WorldObject로 등록해 물리 이벤트 NullReferenceException 제거 (2026-11-08)

- 상태 / 일자: **프리팹 적용, Unity 재가져오기·에디터 확인, Play 미확인** / 2026-11-08 / 사용자 요청: 콘솔 `NullReferenceException ... ClientPhysicsEventRequestHandler.TrySend ... OnCollisionExit` "원인 수정해줘".
- 원인(source/editor 확인): 재미스미스 Client 물리 이벤트 처리기가 충돌 상대 Collider의 VObject(Entity)를 찾아 이벤트를 보내는데, 상대가 Entity가 아니면 `UCollisionWrap: Collider lookup GameObject '<이름>' has no VObject` 오류 뒤 `TrySend`에서 NullReferenceException. 섬 지도(`KawaiiIsland_v3/Hill`)의 KawaiiLand 장식 프리팹 중 바닥 타일(Tile_*, Cliff_*, Farmland_*)은 이전 작업(f05d32b7)에서 `WorldGameObjectVo`가 붙어 있었지만, 울타리·나무·바위·덤불 등 25종(장면 인스턴스 약 430개)은 Collider만 있고 Entity 컴포넌트가 없었음.
- 조치: 타일과 같은 `WorldGameObjectVo` 블록(`_uiType` 1, `_parent` 없음, `_networkMode` 0)을 각 프리팹의 Collider가 붙은 GameObject에 추가 — WoodFence, Tree_01/02, Rock_01~04, Bush_01/02, TreeStump, Branch_01/02, TreeHollow_01/02, Bridge, Box, FruitTree 7종(Apple·Avocado·Mango·Orange_juice·Peach·Pear·Pomegranate), FlowerBush_pink/yellow. 도구: `HealingForest/Editor/Tools/add_worldobject_vo.sh`(프리팹 YAML에 컴포넌트 참조와 MonoBehaviour 블록 추가). 에디터 MCP로 Prefab 원본 컴포넌트 추가가 지원되지 않아 파일 편집 후 재가져오기. 확인: `gameframework.find_entity`에서 `Hill/Guest1_Fence_E`가 `sg.WorldObject`로 조회됨.
- 출처·종류: 재미스미스 제공 Entity 컴포넌트(`WorldGameObjectVo`)를 외부 에셋(KawaiiLand)에 적용. 외부 에셋 자체는 재미스미스 제공 실적 아님.
- 미확인: Play에서 해당 오류가 사라졌는지, 수백 개 Entity 추가에 따른 실행·네트워크 부담(`_networkMode` 0 = 타일과 동일 설정), 다른 장면이 같은 프리팹을 쓰는 경우의 영향.
- 재확인(2026-11-08, 사용자 "아직도 에러 로그가 있어"): 적용 뒤 Play 로그에 `UCollisionWrap ... has no VObject`는 0건 → 충돌 상대는 모두 Entity로 인식됨. 그러나 `ClientPhysicsEventRequestHandler.TrySend` NullReferenceException은 남음(OnCollisionEnter 28·Exit 29건). 이미 Entity였던 바닥 타일 충돌에서도 이전부터 나던 오류이므로 "Entity 없음"이 이 NRE의 원인은 아님. 스택에 null 대상이 드러나지 않고 엔진 내부 코드라 프로젝트 데이터로 더 좁히지 못함 — 재미스미스 측 문의 대상(재현: 단일 플레이 시작 후 캐릭터가 지형·울타리에 닿거나 떨어질 때). `_networkMode` 0은 Inspector에서 `Networked`.
- 원인 추가 확인·조치(2026-11-08, 사용자 "이거 원인 모르겠어?" → "Independent로 바꿔줘"): Play 중 컴포넌트 조회 결과 오류를 내는 `ClientPhysicsEventRequestHandler`는 로컬 캐릭터(Client 사본)에 있고 캐릭터는 `Mirage.NetworkIdentity`·`VoNetHub`를 가짐. 장면 최상위 Entity `CR_Camp`도 `NetworkIdentity`·`VoNetHub`를 갖지만, `KawaiiIsland_v3/Hill` 아래 지도 Entity(타일·울타리·나무)는 둘 다 없고 부모도 Entity가 아님 → 캐릭터가 충돌 이벤트를 서버로 보낼 때 상대의 네트워크 허브가 없어 NRE로 추정(엔진 내부는 미확인). 조치: KawaiiLand 프리팹 44개(타일 19·장식 25)의 `WorldGameObjectVo._networkMode`를 0(Networked) → 1(Independent). 장면 인스턴스 재정의 없음 확인. 재가져오기는 Play 종료 후 실행되도록 요청. 미확인: Independent 상대에 대해 엔진이 충돌 이벤트 전송을 건너뛰는지(오류 소멸), Independent가 충돌·이동에 주는 영향.
- 결과·되돌림(2026-11-08, 사용자 "그냥 걸어다녀도 에러가 나와"): 재가져오기 후 장면 인스턴스가 `Independent`로 조회됨을 확인했으나 같은 NRE가 걸을 때 계속 발생 → "상대 네트워크 허브 없음" 가설로는 해결 안 됨. 44개 프리팹을 `_networkMode` 0(Networked)으로 되돌림. 남은 판단: 원인은 재미스미스 엔진 내부(`ClientPhysicsEventRequestHandler.TrySend`)로, 프로젝트 데이터로 확인 가능한 범위를 넘음 — 재미스미스 문의 대상. 같은 Play에서 발견한 Lua 오류(`CRGameplayClient.lua:1240` 외곽선 로그의 `string.format`에 사라진 `width` 값 사용, 수정 9에서 남은 것)는 로그 문구에서 두께 표기를 빼 수정.

### USE-092 — 책 버튼 + 3탭 창(가이드·인벤토리·평판/레시피) (2026-11-09)

- 플레이 아이디어: 편집 버튼 옆 책 버튼 하나로 하루 흐름 안내, 지금 가진 재료, 식당 평판(별)과 레시피 해금 정보를 한 창에서 확인한다.
- 제공 원본·재사용: 기존 HUD 템플릿 UI(`CR_Cell` 판, `CR_OrderBadge1` 아이콘 아틀라스, `CR_Hint` 텍스트)를 런타임 복제해 창을 구성(Inventory·메뉴판 창과 같은 방식). 버튼은 재미스미스 UI 컨트롤 `button`(create_ui_control)에 RawImage를 붙여 사용.
- 직접 구현: `CRGameplayClient.lua`의 `place.book*`·`this.OpenBook`(탭·주제 선택, 렌더, 포인터), 책 아이콘 `UI/Cozy/Fit_CR_Book.png`와 별 `Fit_CR_Star.png`(직접 그린 PNG, 외부 에셋 아님). 평판 점수 = 누적 매출 + 단골 호감도 × 15, 별 기준 0·150·400·800·1400점(프로젝트 결정, 기획서에 별 개념 없음).
- 적용 위치: Scene `CR_Book`(우상단, CR_Edit 오른쪽), `CR_BookStar`(별 원본). 가이드용 `CR_GuideShot1..6`은 아직 없음(없으면 글만 표시).
- 검증: Scene 저장 확인, Play에서 `CRCAMP_UI READY`와 Lua 오류 없음 확인. `lua.check_syntax`는 다른 파일도 실패해 확인 못함. 책 버튼 클릭·탭 전환·화면 표시는 **실행 미검증**.
- 알려진 차이: 서버는 레시피를 일차(`unlockDay`)로만 연다. 창의 "별 N개"는 표시용이다.
- USE-092 갱신(2026-11-09, 사용자 참고 이미지 "cozy gui를 사용해서"): 책 창을 Cozy GUI Pack(`ImportAssets/Cozy GUI Pack`)의 `InventoryModal`(패널 9분할), `InventoryTabs/Short2·Short3`(탭), `ItemSlots/ItemSlot1`·`ItemSlotSelected1`(슬롯), `Buttons/Round/RoundButton1_red`(닫기, X는 직접 그림)로 재구성. 조합 PNG `Fit_CR_BookPanel.png`·`Fit_CR_BookKit.png`(UI/Cozy), Scene 소스 `CR_BookPanel`·`CR_BookKit`. 검증: Play 로그 `[CR_BOOK] ready stars=5 shots=0`(복제 조각 생성 성공)과 기존 NullReferenceException 외 새 오류 없음. 화면 모양·탭 전환·닫기 버튼은 실행 미검증.
- USE-092 재갱신(2026-11-09, 사용자 "직접 만든 UI 말고 Cozy GUI 사용"): 직접 그린 책 아이콘·별 PNG(`Fit_CR_Star.png`, `CR_BookStar`)를 폐기하고 Cozy GUI Pack만 사용. 책 버튼 `Fit_CR_Book.png` = `Buttons/Round/RoundButton1_cream` + `Icons/IconsDefault/128px` 58번(책). 키트 `Fit_CR_BookKit.png` = `InventoryTabs/Short2·Short3`, `ItemSlots/ItemSlot1`·`ItemSlotSelected1`, `Labels/Label1`, `TabsTransparentContainer`, `CozySeparator`(회전), `inventoryPlayerSection`, 아이콘 25(닫기 X)·51(압정)·41(LVL 배지)·58(책)·54(물약병)·8(별). 패널 `Fit_CR_BookPanel.png` = `Inventory/InventoryModal` 9분할. 글자는 `CR_Hint` 복제본(`CR_Hint(Clone)`: 가운데 정렬·자동 크기 끔·22pt)으로 통일. 실행 화면 미검증.

### USE-093 — 날짜·해야 할 일 HUD (Cozy GUI) (2026-11-09)

- 플레이 아이디어: 화면 좌상단 텍스트 HUD(일차·소지금·가방 수량)를 없애고, 날짜(일차·낮/밤 단계)와 지금 해야 할 일 3가지를 체크박스 카드로 보여 준다. 낮은 재료 모으기→보관함 넣기→메뉴 정하기, 밤은 주문 확인→서빙→마감, 정산은 확인→배치→다음 날.
- 제공 원본: Cozy GUI Pack 리본(`Labels/Label1`)·달력 아이콘(`Icons/IconsDefault` 28)·체크박스(`Checkboxes/Checkbox_checked·unchecked`)·카드 틀(`Inventory/InventoryModal` 9분할)을 `Fit_CR_BookKit.png`에 합침. 글자는 `CR_Hint(Clone)`(가운데)·`CR_Hint(Clone)(Clone)`(왼쪽 정렬) 복제본.
- 직접 구현: `CRGameplayClient.lua`의 `place.hud*`(복제 생성, 할 일 판정, 그리기). 서버 변경 없음, 상태(`metadata.day/period/bin/registered/issued/served`, 가방)만 읽는다. 기존 `CR_Hud`는 숨김, `CR_OrderList`는 카드 아래(-250)로 이동.
- 검증: 코드 반영·Scene 저장까지. Play 화면, 할 일 완료 판정 정확도는 실행 미검증. 소지금·가방 수량 표시는 HUD에서 빠졌다(책 인벤토리 탭에서 확인).

### USE-094 — 조리 화면의 빈 네모 틀 제거 (2026-11-10)

- 문제: 결과 창용 Cozy 틀 `CR_ArtSlot`(USE-083)이 `CR_FoodArt`가 켜질 때마다 함께 켜져, 조개 수프 끓이기 등 조리 화면 가운데에 빈 네모 틀로 보였다(사용자 캡처).
- 변경: `CRGameplayClient` `fx.panelDeco` — 틀은 결과 창(`HarvestResult`, `Result`)에서만 켠다. 제공 기능 변화 없음.
- 검증: luac 통과, 격리 테스트 123/0, Play 로드 Lua 오류 없음. 조리 화면에서 틀이 사라진 모습은 Play로 보지 않았다[미확인].

### USE-095 — 주문 말풍선이 당근구이·버섯 요리를 생선구이 그림으로 보이던 것 수정 (2026-11-10)

- 문제: 사용자 보고 "생선구이 주문을 받았는데 요리 시작을 못해". 저장 기록을 보면 기다리던 두 손님은 모두 **허브 당근구이**를 주문했는데, `fx.dishArt`가 수프·차가 아닌 요리를 모두 음식 그림판 4번(생선구이)으로 그려 주문 말풍선이 생선구이로 보였다. 손질대에 생선을 넣어도 생선구이 주문이 없어 조리를 시작할 수 없었다. 서버 규칙은 정상이었다(격리 테스트로 재현 확인).
- 변경: `CRGameplayClient` — `fx.dishArtOn`(음식 그림판에 없는 당근구이·버섯꼬치·버섯 솥밥은 메뉴 카드가 쓰는 아이콘 그림판 12·13·14번 요리 그림으로 바꿈), 주문 말풍선(`CR_OrderBadge*`)·조리 준비 창·플레이팅 안내 창에 적용. `art()`는 이미지마다 원래 텍스처를 기억했다가 다음 그림 때 되돌린다(전에는 `CR_FoodArt`만). `CRCampingTests`에 "주문 뒤 밤에 잡은 생선으로 생선구이 시작" 테스트 추가.
- 재미스미스 제공 기능: 기존 RawImage·아이콘 그림판 재사용, 새로 쓴 것 없음.
- 검증: luac 통과, 격리 테스트 124/0, Play 로드 Lua 오류 없음. 말풍선 그림은 Unity 창이 가려져 캡처하지 못했다[미확인]. 완성 요리 창(`Ready`)은 아직 생선구이 그림을 쓴다[남은 일].

### USE-096 — 20분 판 밸런스와 성장 미니게임 1인칭 배경 자리 (2026-11-11)

- **요청:** "힉스필드를 이용해서 기존의 컨셉과 비슷하게 미니게임을 구현", "엔딩까지 최대 20분".
- **제공 원본:** 없음(자체 Lua 규칙과 자체 제작 그림). 재미스미스 제공 실적이 아니다. 기존 패널의 RawImage 텍스처 교체 방식(UI `RawImage.texture`, `uiService:Find`)을 그대로 쓴다.
- **직접 구현:** `CRCookingRules.lua` 별 조건·건설 비용·재생 속도·톱질 횟수·`endingDay=0`, `CRCampingSession.lua` ClaimStar에서 엔딩 설정, `CRGameplayClient.lua`의 `fx.backdrop`(성장 패널 배경 고르기)과 엔딩 문구. 수치는 12번 성장 정리본 11절.
- **배경 자리:** 클라이언트가 Scene UI `CR_RefTreeBackdrop`(나무 베기), `CR_RefRockBackdrop`(바위), `CR_RefGardenBackdrop`(텃밭 물주기·당근 뽑기), `CR_RefMushroomBackdrop`(버섯 따기), `CR_RefBenchBackdrop`(목공소 톱·정), `CR_RefFireBackdrop`(엔딩 마시멜로)을 찾는다. 없으면 이전처럼 색을 입힌 허브 배경을 쓴다.
- **그림(같은 날 적용):** 사용자가 로그인한 힉스필드 사이트(브라우저)에서 GPT Image 2 · 16:9 · 중간 · 1K로 6장 생성(1344×752, 장당 1크레딧). 첫 시안(어둡고 사실적인 텃밭)은 사용자가 "그림체가 좀 안맞는데"라고 해 버렸고, 기존 허브 채집 패널 그림을 화풍 참고 이미지로 붙여 다시 만든 것을 사용자가 승인("굿 이런 그림체로 계속 진행해")했다. 총 7크레딧 사용. 파일: `UI/Farming/{tree,rock,garden,mushroom,bench,fire}_background_v1.png`(임포트 설정은 `herb_background_v2.png.meta` 복사). 출처 구분: 프로젝트 자체 제작(힉스필드 생성), 재미스미스 제공·외부 에셋 아님. 힉스필드 커넥터는 조회 전용이라 생성에는 쓰지 못했다.
- **Scene:** `KawaiiIsland_v3`의 `CR_Panel` 아래에 위 여섯 UI 개체를 만들고 RawImage와 텍스처를 연결, 저장. `gameframework.create_entity`(kind ui)가 RectTransform 오류를 내면서도 개체는 만들어, Raw Image 추가로 RectTransform이 붙는 것을 확인하고 이어 갔다(20번 문서 기록).
- **상태:** 규칙·코드·그림·Scene 적용.
- **검증:** 격리 테스트 `CRCampingTests` 124건, `CRPersistenceTests` 43건 통과. `luac -p` 4개 파일 통과, `lua.check_syntax`는 `CRGameplayClient.lua`·`CRCookingRules.lua`만 확인(유효). 에디터 Play 1회: `SESSION_READY`, Console Warning·Error 0건. **패널에 새 배경이 실제로 보이는지와 개체(나무·바위·당근 등)와의 어울림, 20분 실측은 확인하지 않았다.**

### USE-097 — 성장 미니게임 오브젝트·필드 아이콘 그림 교체, 당근·꼬치 굽기 분리, 주문 말풍선 4~8번 (2026-11-11)

- **요청(사용자 Play 캡처 4장):** 패널 오브젝트 그림도 배경과 같은 그림체로, 필드 상호작용 아이콘 화질 개선과 나뭇가지·돌 표시, 당근구이 주문 말풍선이 안 뜸, 당근 굽기 로직이 이상하니 생선구이와 다른 방식으로, 버섯 채집·요리 확인.
- **제공 원본:** 없음(자체 Lua, 힉스필드 생성 그림). UI `RawImage.texture`·`uiService:Instantiate`(말풍선·핀 복제)는 기존 사용 방식 그대로다.
- **그림(힉스필드 GPT Image 2, 허브 패널 그림을 화풍 참고로):**
  - 시트 A·B(1:1, 2K, 마젠타 단색 배경 3×3): 나무 밑동·도끼·바위·흙더미·나무 조각·통나무·톱·돌 블록·정 / 당근·버섯·물뿌리개·새싹·꼬치·팬·뚜껑·마시멜로·금. `output/tools/sprites/cut_sprites.ps1`(System.Drawing)이 마젠타를 걷어 내고 칸마다 잘라 **기존 파일 이름·크기 그대로** `UI/Farming/gather_*.png`·`craft_*.png` 18개를 덮어썼다(Scene 참조 유지). `craft_mark.png`(빛나는 표시)는 그대로다.
  - 시트 C(4×4 아이콘, 흰 테두리) → `UI/Icons/cr_pin_atlas_v2.png`(1024, 칸 256). Scene의 핀 텍스처 보관 개체 `CR_OrderBadge1(Clone)(Clone)`에 연결.
  - 배경 2장(16:9, 1K): `UI/Cooking/board_bg_v1.png`(빈 도마), `fire_bg_v1.png`(숯불 석쇠). Scene `CR_Panel` 아래 `CR_CookBoardBG`·`CR_CookFireBG`.
  - 크레딧 8 사용(이 작업), 남은 크레딧 약 2.75. 원본 시트는 `output/tools/sprites/src/`.
- **직접 구현:**
  - 주문 말풍선: Scene에 말풍선은 3개, 손님 모델은 8개라 그날 네 번째 손님부터(★2의 수달·당근구이 포함) 말풍선이 없었다. 시작할 때 1번 말풍선을 복제해 4~8번을 만든다.
  - 당근구이: 생선과 같은 팬(좌우로 흔들지 않으면 눌어붙음)에 좌우 쓸기 굴리기가 겹쳐 있었다. 서버에서 팬을 생선 전용으로 바꿔 당근·꼬치는 눌어붙지 않는다. 당근은 석쇠 위에서 초록 링이 뜰 때 **톡 눌러** 세 면을 굴리는 타이밍 게임(쓸기도 유지), 버섯꼬치는 석쇠 위 꼬치를 **위로 튕겨** 두 면을 뒤집는다(이전엔 팬 위 생선 그림으로 나왔다). 예전 저장의 당근·꼬치 팬 기록은 복원 때 지운다.
  - 당근 썰기·꼬치 꿰기·준비 완료 화면은 생선이 그려진 도마 대신 빈 도마, 당근·꼬치 굽기와 솥밥 버섯 볶기는 석쇠 배경을 쓴다.
  - 필드 아이콘: 새 4×4 아이콘 판으로 바꾸고 크기 48→64. 나뭇가지·조약돌·나무·바위·당근·버섯·목공소·건설 터·시장에도 아이콘이 뜬다(주운 조각, 다 캔 나무·바위, 완성된 터는 숨김).
  - 버섯 채집(밑동 잡고 원 그리기)과 솥밥(볶기 → 뚜껑 열기 → 담기)은 규칙을 다시 읽고 테스트로 확인했으며 규칙은 바꾸지 않았다.
- **검증:** `CRCampingTests` 124건·`CRPersistenceTests` 43건 통과, `luac -p` 통과. 에디터 Play 1회: `[CR_PIN] pinAtlas=true`, 아이콘 복제 실패 로그 없음, Console Warning·Error 0건. **화면에서 새 그림·아이콘·말풍선·굽기 조작이 실제로 어떻게 보이고 느껴지는지는 확인하지 않았다(사용자 확인 대기).** 당근·꼬치에 팬이 없는 것을 직접 검사하는 테스트는 추가하지 않았다.

### USE-098 — 고정 맵 1단계: 아이콘 탭 자동 이동과 배치표 (2026-11-11)

- **제공 기능:** `Character:MoveTo` / `IsMoveToActive`(목표 지점 자동 이동, docs-confirmed), `FreeCameraController`(직교 고정 카메라, Inspector `_orthographic`·`_size`), `CameraService:FindCameraController` + `priority`, `GameCamera:WorldToScreenPoint`·`pixelHeight`(탭 위치와 아이콘 비교).
- **활용 아이디어:** 조이스틱으로 넓은 섬을 걷는 대신, 한 화면 그림 위에서 아이콘을 누르면 3D 캐릭터가 스스로 걸어가 기존 1인칭 패널이 열린다. 자동 이동은 원래 NPC용으로 소개된 기능을 플레이어 캐릭터의 "탭 이동"으로 쓴 것이다.
- **직접 구현:** 배치표(`CRCookingRules.Config.fixedMap`), 서버의 배치표 적용(`CR_FixedMap` 표식이 있을 때), 클라이언트 `fx.fixedTap`/`fx.fixedTick`. 그림은 힉스필드 생성(자체 제작).
- **적용 위치:** `CRGameplayServer.lua`, `CRGameplayClient.lua`, `CRCookingRules.lua`. 시험 Scene `Scenes/FixedMapTest.unity`에서 고정 카메라·자동 이동·그림 바닥을 먼저 확인했다(runtime-observed: 이동 지점마다 위치 변화 로그, 고정 카메라 화면 캡처).
- **상태:** 코드 적용. 게임 Scene(`KawaiiIsland_v3`)에는 아직 표식·바닥·카메라가 없어 예전 섬 배치로 동작한다. 실행 미검증.
- **검증:** `luac -p` 3개 파일, `CRCampingTests` 124건·`CRPersistenceTests` 43건 통과.

### USE-099 — 한 화면 캠핑장: 프로토타입 이식 (2026-11-13)

- **제공 기능:** `UIService:Instantiate`(UI 복제), `UIEntity`의 `anchoredPosition`·`sizeDelta`·`localEulerAngles`·`SetParent`·`SetActive`, `RawImage`의 `texture`·`uvRect`·`color`, `TMP_Text`의 `text`·`color`(크기·정렬은 리치 텍스트 태그), `RectTransform:ScreenToLocalPoint`·`rect`, `InputService.OnActionPosition`(Touch, pointerId), `AudioSource`의 `pitch`·`volume`·`Play`, `ScriptObject:CallServer`·`CallOwner`, 노출 변수 `asset.texture2D()`. 모두 docs-confirmed(2026-11-13).
- **활용 아이디어:** UI 한 칸(RawImage + 글자)을 캔버스의 "그리기 한 번"처럼 쓴다. 칸을 풀에 모아 두고 매 프레임 그리는 순서대로 다시 배치하면 브라우저 캔버스로 만든 2D 게임을 거의 그대로 옮길 수 있다. 그림은 아틀라스 6장에 모으고 `uvRect`로 잘라 쓴다. `uvRect`의 폭을 음수로 주어 좌우를 뒤집고, 색에 어두운 값을 곱해 물속 그림자를 만든다. 효과음 하나를 `pitch`만 바꿔 연속 성공의 음계로 쓴다.
- **직접 구현:** `FMRules.lua`(규칙), `FMServer.lua`(상태·명령), `FMClient.lua`(그리기 도구, 미니게임 엔진과 입력 19종, 창, 검증용 자동 시연), `output/tools/sprites/fm_atlas.ps1`(아틀라스 생성). 그림은 프로토타입용으로 만든 힉스필드 생성물과 게임 자체 패널 그림이며 제공 리소스가 아니다. 도형(원·고리·알약·둥근 사각형·불꽃·화살표·별·체크)은 스크립트로 그렸다.
- **적용 위치:** `Scenes/KawaiiIsland_v3.unity` — `CR_Server/FM_Rules`·`FM_Server`, `CR_Client/FM_Client`·`FM_Mark`, AnchoredCanvas 맨 끝의 스테이지 루트(`CR_Hint(Clone)`, 이름을 바꿀 도구가 없어 복제 이름 그대로)와 그 아래 칸 템플릿. `CRGameplayClient.lua`는 `FM_Mark`가 있으면 그리기·입력·전송을 멈춘다.
- **상태:** 적용, 실행 검증(1인 PC 에디터).
- **검증:** runtime-observed — 자동 시연 로그 `[FM_DEMO]` 40개 단계 점수와 `SHIFT PLAYED coins=35 rep=14 served=1 errors=nil`, Console 경고·오류 0건, 화면 캡처 `output/screens/fm_port_*.png`. 격리 테스트 `FMRulesTests` 12건·`CRCampingTests` 124건·`CRPersistenceTests` 43건 통과. 사람 조작·모바일·2인은 미검증.
- **그림 교체(2026-11-13, 사용자 요청 "허브당근구이, 버섯꼬치, 버섯솥밥 이미지 풍이 안맞아"):** 요리 접시 3종(`p_dish_carrot`·`p_dish_skewer`·`p_dish_rice`)이 사실적인 질감이라 다른 아이콘과 어긋났다. 힉스필드 GPT Image 2(중간·2K, 2크레딧, 잔여 71.75)에서 기존 아이콘 판을 화풍 참고로 넣어 로우폴리 카툰풍으로 다시 만들었다(`output/prototype/src/dishes.png`). `proto_assets.ps1`로 자르고 `fm_atlas.ps1`로 아틀라스를 다시 만들었으며 좌표표는 그대로다. 자체 제작 그림이며 제공 리소스가 아니다. 잘린 그림은 눈으로 확인했고(`output/screens/fm_dishes_new.png`), 게임 안 주문 말풍선에서 보이는 모습은 ★2 이상 진행이 필요해 확인하지 않았다.
- **기능 추가(2026-11-13, 프로토타입 변경 반영):** 자리 치우기, 목공소 테이블 구매와 격자 배치, 첫 가이드 10단계, 가이드 중 손님 대기 멈춤, 조개 수프의 떠오르는 조개(솥 배경 교체, 힉스필드 2크레딧). 새로 쓴 제공 기능은 없다(같은 UI 칸 그리기·`OnActionPosition` 끌기·`CallServer`). 배치 화면은 끌기 좌표를 격자에 맞추는 자체 구현이다. 검증: `FMRulesTests` 15건, 에디터 Play 자동 시연 통과(runtime-observed, `[FM_DEMO] ok: clearing the table pays` 등), Console 경고·오류 0건. 사람 조작은 미검증.
- **치트(테스트 도구) 추가(2026-11-14, 사용자 요청 "이 치트를 재미스미스에서 똑같이 구현해줘"):** 프로토타입의 치트 서랍을 본체로 옮겼다. 화면 위 "소리" 버튼 자리에 "치트" 버튼을 두고(미니게임 화면에도 같은 버튼), 누르면 기존 창 그리기(`A.drawSheet`)로 다섯 쪽짜리 치트 창을 연다: 시간·재화, 콘텐츠, 영업·채집, 미니게임, 기타. 새로 쓴 제공 기능은 없다(같은 UI 칸 그리기·`OnActionPosition`·`CallServer`·`CallOwner`). 직접 구현: 캠핑장 상태를 바꾸는 치트는 서버 명령 `Cheat`(`FMRules.lua`의 `handlers.Cheat`, 21가지)와 `CheatSave`·`CheatLoad`(`FMServer.lua`, 서버 세션 동안만 보관), 시간 속도는 서버 `Tick`과 클라이언트 프레임이 같은 `S.cheat.speed`를 쓴다. 미니게임 단계 바로 열기·점수 지정 종료·난이도 고정, 빠른 걸음, 소리, 상태 보기는 클라이언트(`FMClient.lua`)에만 있다. `FMRules`의 `C.cheats = false`로 전부 끄면 소리 버튼이 돌아온다. 프로토타입과 다른 점: 서랍이 아니라 화면 가운데 창이고, 저장은 브라우저가 아니라 서버 메모리에 두며, "처음부터"는 치트 스위치도 함께 지운다. 상태: 적용, 실행 미검증. 검증: 격리 테스트 `FMRulesTests` 17건 통과(치트 2건 추가), 세 Lua 파일과 테스트 파일이 Lua 5.3(`tolua.dll`)에서 컴파일됨, 편집 뒤 Console 오류 0건(editor-observed). `lua.check_syntax`는 응답하지 않았다(20번 문서). 에디터 Play·사람 조작·모바일·2인은 확인하지 않았다.
- **편법 방지 규칙과 가이드 강제(2026-11-14, 사용자 요청 "지금까지 프로토타입에 적용한 것들 모두 재미스미스에서 구현해줘"):** 접시 폐기, 채집 하루 한도와 밤사이 유지, 미니게임 시작 시 소모, 평점 하락, 행상 수량 제한, 11단계 가이드(단계별 허용 목록, 지점당 한 번 채집, 고정 보상 100 G, 마감 시계 멈춤, 영업 마감 단계, 건너뛰기와 골드 회수)를 본체로 옮겼다. 상세는 12번 문서. 새로 쓴 제공 기능은 없다(같은 UI 칸 그리기·`OnActionPosition`·`CallServer`·`CallOwner`). 직접 구현: `FMRules.lua`의 명령 `GatherStart`·`GatherDone`·`GatherQuit`·`BuildStart`·`BuildQuit`·`Close`·`SkipGuide`와 가이드 잠금(`GuidePass`, 모든 명령 앞에서 검사), `FMClient.lua`의 두 단계 전송, 꺼진 아이콘·버튼 표시, 가이드 카드의 건너뛰기 버튼과 확인 창. 검증용 자동 시연(`FM_Demo`)에는 목공소 창을 열기 전에 가이드를 건너뛰는 단계를 넣었다. 상태: 적용, 실행 미검증. 검증: 격리 테스트 `FMRulesTests` 20건 통과, 세 Lua 파일 Lua 5.3 컴파일 통과(source-observed). 에디터 Play·자동 시연·사람 조작·모바일·2인은 확인하지 않았다.
- **나무·돌 미니게임 교체(2026-11-15):** `FMClient.lua`에 `KIND.charge`(눌렀다 떼기)와 `KIND.sweep`(지나갈 때 누르기), 협동용 `coCharge`·`coSweep`을 넣고 이전 `pryShake`·`pryUp` 단계를 없앴다. 상세는 12번 문서. 새로 쓴 제공 기능은 없다(같은 UI 칸 그리기와 `OnActionPosition`의 누름·뗌). 상태: 적용, 실행 미검증. 검증: Lua 5.3 컴파일 통과(source-observed). 에디터 Play·자동 시연·사람 조작은 확인하지 않았다.
- **조작이 겹치던 미니게임 13개 교체와 치트 바로 시작(2026-11-15):** `FMClient.lua`에 `KIND.align`·`trace`·`lift`·`rain`·`drop`·`level`·`echo`·`rally`·`beat`·`pick`·`spit`·`relay`·`whirl`을 넣고 해당 13개 단계의 정의를 바꿨다. 치트 창의 미니게임 버튼은 누르면 제목 화면 없이 바로 시작한다. 상세는 12번 문서. 새로 쓴 제공 기능은 없다(같은 UI 칸 그리기와 `OnActionPosition`의 누름·끌기·뗌). 직접 구현: 13종의 판정·그리기·가상 동료 동작, 검증용 자동 시연의 13종 조작. 상태: 적용, 실행 미검증. 검증: Lua 5.3 컴파일 통과, `FMRulesTests` 20건 통과(source-observed). 에디터 Play·자동 시연·사람 조작·모바일·2인은 확인하지 않았다.
- **미니게임별 효과음(2026-11-15):** 제공 기능: `AudioSource`의 `pitch`·`volume`·`Play`(기존 `A.tone`과 같은 사용 방식), `world:Find`와 `GetComponentByType`. AssetBox 조회: `sfx`·`sound` 검색 0건이라 가져온 제공 리소스는 없다. 음원은 기존 프로젝트 음원(제공 원본 실적 아님)이다. Scene 변경(`KawaiiIsland_v3`): `CR_Foundation/CR_Client` 아래에 WorldObject `CR_SfxBoil`(음원 `HF_Boil`)과 `CR_SfxWash`(음원 `HF_Wash`)를 새로 만들고 AudioSource를 붙였다(자동 재생 끔, 크기 0.65, 반복 끔). 기존 `CR_SfxChop`·`CR_SfxPickup`·`CR_SfxComplete`는 그대로다. 직접 구현: `FMClient.lua`의 `SOUND`(소리 24종 → 소스·음높이·크기), `SND`(단계 39개 → 소리·음높이), `A.source`·`A.sfx`·`A.hitSound`, `P.mark`에서 판정 때 재생. 활용 아이디어: 음원 5개를 음높이로 나눠 미니게임마다 다른 소리를 낸다. 상세는 12번 문서. 상태: 적용, 실행 미검증. 검증: Lua 5.3 컴파일 통과(source-observed), 두 AudioSource의 음원·속성 재조회와 Scene 저장(`saved: true`, `isDirty: false`, editor-observed). 에디터 Play와 실제 소리는 확인하지 않았다.
- **미니게임 효과음을 자체 제작 음원 24개로 교체(2026-11-15):** 바로 위 기록을 대체한다. 제공 기능: `AudioSource`의 `pitch`·`volume`·`Play`, `world:Find`와 `GetComponentByType`(변경 없음). 가져온 제공 리소스는 없다(AssetBox `sfx`·`sound` 0건). 음원은 이 프로젝트에서 직접 만든 합성음이다(외부 에셋도 제공 원본도 아님): `Assets/Vulcanus/MyAssets/HealingForest/Audio/SFX/HF_Mini_<이름>.wav` 24개, 만드는 스크립트 `output/tools/sfx/make_sfx.pl`. 파일은 편집기 도구가 아니라 파일 복사로 추가했고(음원을 만드는 MCP 도구 없음, 새 파일만 추가), 편집기 창을 앞으로 가져와 가져오기를 일으킨 뒤 Palette 조회로 AudioClip 24개를 확인했다. Scene 변경(`KawaiiIsland_v3`): `CR_Foundation/CR_Client` 아래에 WorldObject `CR_Mini_<이름>` 24개를 만들고 AudioSource를 붙여 음원을 연결했다(자동 재생 끔, 크기 0.7). 앞서 만든 `CR_SfxBoil`·`CR_SfxWash`는 쓰는 곳이 없어져 삭제했다. 기존 `CR_SfxChop`·`CR_SfxPickup`·`CR_SfxComplete`는 그대로다(`A.tone`이 쓴다). 직접 구현: `FMClient.lua`의 `SOUND`가 소리 이름마다 `CR_Mini_<이름>`을 가리키도록 변경. 상세는 12번 문서. 상태: 적용, 실행 미검증. 검증: Lua 5.3 컴파일 통과(source-observed), 소스 24개의 생성·음원 연결 응답과 2개 표본 재조회, Scene 저장(`saved: true`, editor-observed). 에디터 Play와 실제 소리는 확인하지 않았다.
- **미니게임 랜덤 요소와 판자 켜기 판정 변경(2026-11-15):** 새로 쓴 제공 기능·리소스 없음(기존 그리기 도구와 `AudioSource` 사용 방식 그대로). Scene 변경 없음. 직접 구현: `FMClient.lua`의 `P.vary`(단계 시작 때 배치 흔들기)와 `KIND.shake`·`timing`·`juggle`·`place`·`alt`·`rally`·`pick`·`relay`·`whirl`의 변형, 자동 시연(`B.play`)의 판자 켜기·양념 바르기 동작. 상세는 12번 문서. 상태: 적용, 실행 미검증. 검증: Lua 5.3 컴파일 통과, 규칙 테스트 20개 통과(source-observed). `lua.check_syntax`는 이전과 같이 "Unable to validate"로 실패했다. 에디터 Play는 하지 않았다.
- **부채질 바람 소리(2026-11-15):** 제공 기능: `AudioSource`의 `pitch`·`volume`·`Play`(기존과 같은 방식). 가져온 제공 리소스 없음. 음원은 자체 제작 합성음 `Audio/SFX/HF_Mini_fan.wav`(`output/tools/sfx/make_sfx.pl`의 `fan`, 외부 에셋도 제공 원본도 아님). 파일 복사로 추가한 뒤 편집기 창을 앞으로 가져와 가져오기를 일으키고 Palette 조회로 AudioClip을 확인했다. Scene 변경(`KawaiiIsland_v3`): `CR_Foundation/CR_Client` 아래 WorldObject `CR_Mini_fan` + AudioSource(자동 재생 끔, 크기 0.7, 반복 끔). 직접 구현: `FMClient.lua`의 `SOUND`에 `fan` 추가, `KIND.fire.fan`이 이 소리를 낸다. 상태: 적용, 실행 미검증. 검증: Lua 5.3 컴파일 통과(source-observed), AudioSource 속성 재조회와 Scene 저장(`saved: true`, `isDirty: false`, editor-observed). 에디터 Play와 실제 소리는 확인하지 않았다.
- **G키로 치트 창 여닫기(2026-11-15):** 제공 기능: `InputService.OnButtonAction`(키보드 Button Action의 Press 통지)과 Input Setting의 Additional Action. 문서 확인(docs-confirmed): `OnButtonAction` API 문서와 "Input and Controls" 가이드 — 콜백 인자 `(actionName, state, position, pointerId)`, `sg.ButtonState.Press`, 같은 listener로 `RemoveListener`. 입력 설정은 바꾸지 않았다: 프로젝트 Input Setting에 이미 있는 Additional Action `AdditionalAction4`(Button, Keyboard `G`)를 그대로 쓴다(editor-observed, `get_input_settings`). 직접 구현: `FMClient.lua`의 `this.OnKey`와 `OnStart`/`OnDestroy`의 구독·해제. 활용 아이디어: 모바일 화면 버튼은 그대로 두고 PC 테스트 때만 키 하나로 치트 창을 연다. 주의: 이전 구현의 `Scripts/Presentation/KitchenRuntimeClient.lua`도 `AdditionalAction4`를 "다시 하기"에 쓴다. 그 스크립트가 지금 Scene에서 실행되는지는 확인하지 않았다(미확인). 상태: 적용, 실행 미검증. 검증: Lua 5.3 컴파일 통과(source-observed). 에디터 Play에서 G키 동작은 확인하지 않았다.
- **3D 캠핑장 시험: 가져온 FBX를 WorldObject 프리팹으로 감싸 Lua로 세우기(2026-11-22, HealingForest3D 이식 사전 시험):** 제공 기능: `World:Instantiate`(Client 로컬 생성), WorldObject `position`·`localScale`·`SetActive`, `FreeCameraController`(`create_entity` concreteType `free_view_camera`)와 `CameraService:FindCameraController`·`priority`·`GetLiveCameraController`. 문서 확인(docs-confirmed): World `Instantiate`, CameraService, WorldObject `position`/`localPosition`, MeshPiece 가이드. 리소스: Meshy로 만든 텐트 FBX(`Models/Camp3D/HF3D_Tent.fbx`, 외부 생성 에셋, 제공 원본 실적 아님). 파일 복사로 넣었고 에디터가 텍스처(`HF3D_Tent.fbm/texture_0.png`)와 재질(`Materials/HF3D_Tent-Material.001.mat`)을 자동으로 만들었다. 직접 만든 부분: 제공 프리팹 `Crate_Wood.prefab`과 같은 WorldObject 뼈대(GameObject + Transform + WorldObject 스크립트) 아래에 FBX를 자식 PrefabInstance로 넣은 프리팹 `Models/Camp3D/HF3D_Tent.prefab`(YAML 직접 작성). 결과(editor-observed / runtime-observed): `instantiate_prefab`이 이 프리팹을 `sg.WorldObject` Entity로 돌려줬다(2026-11-03 기록의 "FBX 인스턴스는 Entity가 아니다, 첫 MeshPiece는 Inspector에서 손으로" 제약을 이 방법으로 피함). Play에서 ClientScript가 원본을 4번 복제(회전 지정)했고, 복제본 이동·확대·숨김이 로그 값과 화면에서 확인됐다. FreeCameraController를 우선순위 1000으로 올리자 높은 곳에서 50도로 내려다보는 시점이 됐고 Lua로 위치·각도를 바꾸자 화면이 따라 바뀌었다. 캡처: `output/screens/hf3d_spike_tents.png`. 주의: Meshy FBX는 배율 1에서 약 100배 크게 들어온다(시험에서는 Entity 배율 0.03). 상태: 시험만 함(도입). 시험용 Entity `HF3D_Spike`와 스크립트 `HF3DSpike.lua`는 지웠고 Scene에는 남긴 것이 없다. 미확인: 모바일 성능(모델당 약 8,000 삼각형, 5.7 MB), 그림자·밤 조명, Tripo GLB 45개의 FBX 변환, Server 생성과 다른 Client 동기화, 빌드(번들)에 손으로 쓴 프리팹이 포함되는지.
- **HealingForest3D 0단계: 3D 모델 53개 가져오기(2026-11-22):** 설계 `docs/superpowers/specs/2026-11-22-healingforest3d-design.md`, 계획 `docs/superpowers/plans/2026-11-22-hf3d-stage0-model-pipeline.md`. 제공 기능: WorldObject 프리팹 구조(제공 프리팹 `Crate_Wood.prefab`의 뼈대를 그대로 씀), Editor MCP `instantiate_prefab`·`create_entity`, 에디터의 모델 가져오기(OBJ에서 재질 자동 생성). 리소스: Meshy 9개·Tripo 44개 GLB(외부 생성 에셋, 제공 원본 실적 아님). 직접 만든 부분: `output/tools/models/glb_to_obj.ps1`(GLB → OBJ·MTL·JPG, 텍스처 1024 이하, 테스트 `test_glb_to_obj.ps1` 10건 통과), `make_model_prefabs.ps1`(모델 표 `models.csv`의 발자국·높이에 맞춘 배율과 중심 맞춤을 넣은 프리팹 생성, 결과 크기 `model_sizes.csv`). 바로 위 시험 기록의 FBX 방식 대신 GLB에서 OBJ로 바꾸는 한 경로로 통일했고 시험용 텐트 FBX는 지웠다. 적용 위치: `Models/Camp3D/<종류>/HF3D_<종류>.{obj,mtl,jpg,prefab}`(합계 약 98 MB, 대부분 OBJ 글자 파일), Scene `KawaiiIsland_v3`의 `HF3D_World`(0, 40, 0)`/HF3D_Sources` 아래 원본 Entity 53개(9 m 격자). 검증(editor-observed / runtime-observed): 53개 모두 `instantiate_prefab` 결과가 `sg.WorldObject`, Console Error 0건, Play 캡처 `output/screens/hf3d_models_0~8.png`에서 텍스처가 입혀져 바로 서 있음. 에디터가 `GF_User_Config.asset`(Addressable 그룹)과 `GameFrameworkPackingConfig.asset`을 스스로 고쳤다. 상태: 적용, 실행 검증(에디터 Play). 미확인: 빌드·모바일에서의 표시와 성능(Build를 실행하는 MCP 메뉴 항목을 찾지 못함), 모델마다의 앞 방향.
- **HealingForest3D 1·2단계: 3D 캠핑장과 메인 화면·방(2026-11-22):** 제공 기능: `World:Find`·`World:Instantiate`(Client 로컬 복제로 건물·테이블·손님·고양이를 세움), WorldObject `position`·`eulerAngles`·`localScale`·`SetActive`, `FreeCameraController`(Inspector `_fov` 35, Lua로 `position`·`eulerAngles`·`priority`), `CameraService:FindCameraController`·`GetGameCamera`, `GameCamera:WorldToScreenPoint`·`ScreenPointToRay`·`fieldOfView`(실행 로그에서 GameCamera에 직접 있음을 확인: `direct=true`), `RectTransform:ScreenToLocalPoint`, `RawImage.color`, Zone 설정(`maxPlayerCount` 1 → 4), AssetBox 제공 리소스 `Tree Pine L`(새로 가져옴)·기존 `Tree_Oak`·`Bush_Round_L`(넓은 땅의 숲 나무·덤불용 원본으로 Scene에 배치, 수백 그루를 세울 수 있게 가벼운 제공 모델을 고름). 문서 확인(docs-confirmed): World Instantiate, CameraService, GameCamera ScreenPointToRay, Camera WorldToScreenPoint, WorldObject position·localPosition, UIEntity SetTransform. 직접 만든 부분: `Scripts/Restaurant/FMView3D.lua`(ClientScript `CR_Client/FM_View3D`: 모델 복제·재사용 풀, 땅 좌표 ↔ 월드 좌표, 초점 둘레 카메라와 끌기·줌 한계), `FMClient.lua`의 3D 연결(땅 위 표시를 3D 지점의 화면 위치에 그리기, 누르기 판정도 같은 위치, 메인 화면, 방 코드 숫자판, 메인으로 돌아가기), `FMServer.lua`의 방 구조(모드별 캠핑장, 4자리 코드, 빈 방 시간 정지), `FMRules.New(gm)`. 땅 그림은 사각형 OBJ에 기존 그림 `ground.jpg`를 입힌 것(`Models/Camp3D/ground`). Scene 변경(`KawaiiIsland_v3`): `HF3D_World` 아래 `HF3D_ground`·`HF3D_land`(모델 인스턴스, Entity 아님)·`HF3D_Cam`(FreeCameraController), `HF3D_Sources`를 (2000, −300, 2000)로 옮기고 제공 나무·덤불 3종 추가, `CR_Client/FM_View3D`(ClientScriptObject). 아이디어: 2D 무대를 투명하게 두고 그 뒤에 3D 캠핑장을 세워, 검증된 미니게임 40종과 HUD를 그대로 쓰면서 캠핑장만 입체로 바꿨다. 상태: 적용, 실행 검증(에디터 Play). 검증: 규칙 테스트 22건 통과, 자동 시연이 메인 화면 → Quick 방 → 채집·영업·요리·서빙·치우기·테이블 놓기를 오류 없이 통과(`[FM_DEMO] SHIFT PLAYED ... errors=nil`), 캡처 `output/screens/hf3d_menu_1.png`·`hf3d_camp_1.png`·`hf3d_demo_*.png`. 미확인: 2클라이언트 Duo·Multi, 방 코드 손 입력, 실제 터치의 끌기·두 손가락 줌, 모바일 성능, 빌드 포함. 발견: 중첩 모델에 건 프리팹 재정의(위치·배율)가 에디터에서 적용되지 않아 배율과 중심 맞춤을 OBJ 꼭짓점에 직접 넣었다(20번 문서).
- **HealingForest3D 3~5단계: Single·Multi(2026-11-23):** 제공 기능: 위 1·2단계와 같은 것에 더해 Editor MCP `editor.play_test`(서버 + 클라이언트 2개 로컬 시험, UGC 번들 빌드 포함), `gameframework.set_zone_settings`. 가져온 제공 리소스: 없음(새로 추가한 것 없음). 직접 만든 부분: `FMRules.lua`의 V2 규칙(프로토타입 HealingForestV2: 넓은 땅과 숲 생성 `Land`, 개간 톱, 건물 20종 자유 배치와 건설 게임, 꾸미기 22종과 바닥 타일, 평점 해금, 행상 물품, 건물 효과, V2 가이드, `View`로 화면용 값 계산), `Tests/Gameplay/FMRulesV2Tests.lua`(22건), `FMServer.lua`(긴 스냅숏 나눠 보내기 `Part`, 자리 판정 `Probe`, 명령의 요청 번호와 대상 번호 분리 `ref`), `FMClient.lua`(건설 창 3탭, 놓기·옮기기·해제, 나무 베기, V2 목공소·행상·가이드, 채집 건물 지점, 밤 장막, Single 자동 시연), 바닥 타일 모델 5종(`Models/Camp3D/tile_*`, 색 사각형). Scene 변경: `HF3D_Sources`에 바닥 타일 원본 5개. 상태: 적용, 실행 검증(에디터 Play, play_test). 검증: 규칙 테스트 22 + 22건 통과. Single 자동 시연 통과(`[FM_DEMO] V2 TOUR DONE coins=875 rep=14 placed=2 errors=nil`: 목공소 고치기 게임 → 톱 구매 → 숲 치우기 → 허브 화단 건설 게임 → 등불 놓기 → 영업·요리·서빙·치우기). play_test 2클라이언트에서 Multi(`room made multi:9989`, 양쪽 화면 "방 코드 9989 · 2명", 같은 숲)와 Duo(`room made duo:6255`, 자동 2인 모드) 입장 확인, 번들로 실행된 두 번째 클라이언트에도 모델이 보임(캡처 `output/screens/hf3d_multi_client1.png`·`hf3d_multi_client2.png`·`hf3d_duo_client1.png`·`hf3d_single_*.png`). 미확인: 방 코드 손 입력, Multi에서 두 사람이 동시에 건설·영업할 때의 동작, Duo 온라인 협동 미니게임, 실제 터치 조작, 모바일 성능·빌드, 친구가 같은 서버 인스턴스에 들어오는 방법. 알려진 차이: 건설 게임의 단계당 30초 제한 없음, 놓는 중인 건물의 격자·구역 표시 없음, 수달·토끼 손님과 행상·전망 데크는 대체 모델, 밤은 화면 장막뿐(조명·반딧불 없음), 바다·폭포·숲 둘레 장식 없음, Quick·Duo에는 숲이 보이지 않음.
- **HealingForest3D 코드 검토 반영(2026-11-23):** 독립 검토에서 나온 지적을 고쳤다(새로 쓴 제공 기능 없음). `FMServer.lua`: 방의 시계와 화면용 값 계산 때 방 사람들의 열린 패널을 상태에 넣었다 뺌(채집·조리 중에 영업이 스스로 마감되던 문제), 10초 넘게 소식이 없어 빠진 플레이어가 돌아오면 있던 방과 열린 패널을 돌려줌(자리가 없으면 메인 화면으로), 초기화·불러오기 때 숲 목록을 다시 보냄, 방 하나의 오류가 다른 방을 멈추지 않게 함, 새 방을 만들 때 자기의 빈 옛 방을 지움. `FMClient.lua`: 나눠 받은 스냅숏 조각 수가 맞지 않으면 다시 요청. `FMView3D.lua`: 복제 실패한 모델은 다시 시도하지 않음, 시야각 값 범위 확인. 검증: 규칙 테스트 22 + 22건 통과, 현재 Scene으로 다시 빌드한 실행에서 Quick 시연(`SHIFT PLAYED ... errors=nil`)과 Single 시연(`V2 TOUR DONE coins=890 rep=14 placed=2 errors=nil`) 통과. 미확인: 위 수정들의 개별 재현 시험(앱 중단 뒤 복귀, 조각 유실, 조리 중 자동 마감)은 하지 않았다. 고치지 않은 것: `Reset` 명령을 방의 누구나 보낼 수 있음(치트 창 전용 동작), 온라인 Duo에서 친구와 가상 동료 이름표가 함께 보임.
- **HealingForest3D 모습 맞추기(2026-11-23):** 사용자 지적("프로토타입과 너무 달라")에 따라 프로토타입 `camp3d_game.html`의 R3 모듈과 화면을 나란히 비교해 고쳤다. 제공 기능: Scene의 방향광 `Light`와 `sg.Light`의 `color`·`intensity`, WorldObject `eulerAngles`(해의 방향), `EnvironmentService.renderSetting`의 `ambientLight`·`fog`·`fogColor`·`fogStartDistance`·`fogEndDistance`, 주 광원 실시간 그림자, 환경 설정의 블룸(등불 빛이 번짐), `ZAMMYSMITH/Lit` 재질(무광·양면·가산·발광 설정), WorldObject 축별 `localScale`, `World:Instantiate`, Editor MCP `instantiate_prefab`·`set_local_transform`·`get_component_properties`·`get_environment_settings`. 활용 아이디어: 영업을 열면 해가 주황 노을을 지나 푸른 밤빛으로 바뀌고(색·세기·방향을 2.6초에 걸쳐 섞음), 안개 색이 숲 색에서 밤색으로 바뀌며, 등불·모닥불·테이블 아래에 따뜻한 빛 웅덩이가 하나씩 켜진다. 직접 구현: `output/tools/models/bake_scene.ps1`(프로토타입 셰이더 계산을 그림으로 굽기: 넓은 땅·그림 가장자리·모래·바다 물결과 거품·길의 흙, 원경 숲 1,581그루와 들꽃 668송이를 한 메시로, 전구줄 전선과 전구, 나무·덤불·바위의 가벼운 사본, 폐허 목공소, 배치 원판·격자·구역·고리·빛 웅덩이), `FMView3D.lua`(세계 크기 0.5, 축별 크기·기울기, 밤낮 조명 `Night`, `Show`), `FMClient.lua`(프로토타입 나무·덤불 모델, 전구줄 기둥 5개와 등불 기둥 7개, 숲 둘레 나무 169그루, 만의 절벽·폭포·바다 바위 12개, 건물 아래 흙, 배치 표시, 반딧불 40·나뭇잎 30), `FMRules.lua` `Props`(Quick·Duo에도 캠프 소품), `FMServer.lua`(소품 전송). 적용 위치: `Models/Camp3D/{ground2,scene,under,*_lite,fx_*,tile_plot,workshop_ruin}`, Scene `HF3D_World`(크기 0.5) 아래 바닥 4장·`HF3D_farforest`·`HF3D_flowers`·`HF3D_wires`·`HF3D_bulbs`·`HF3D_bulbs_on`·`HF3D_under`, `HF3D_Sources`에 원본 15개 추가. 제거: 숲에 쓰던 제공 리소스 `Tree_Oak`·`Tree Pine L`·`Bush_Round_L`은 더 쓰지 않는다(프로토타입의 나무 모델로 바꿈, Scene의 원본 Entity는 남아 있다). 재질 58개를 무광·양면으로 바꿨다(기본값의 반사 때문에 색이 탁했다). 검증(play_test로 다시 빌드한 실행): 낮·만·숲·배치·옮기기 화면 `output/screens/look_e_*.png`·`look_f_*.png`·`look_g_*.png`, 밤 `look_h_1.png`, Quick `look_q_*.png`(`SHIFT PLAYED ... errors=nil`), Single 시연 `V2 TOUR DONE coins=890 rep=14 placed=2 errors=nil`, Multi 입장 `look_m_1.png`(프로토타입 Multi와 같은 숲 배치), 규칙 테스트 22 + 22건 통과, 콘솔 오류 0. 미확인: 프레임 속도(측정 도구 없음), 모바일 기기, Medium·Low 품질에서의 그림자, Duo 화면. 프로토타입과 남은 차이: 물과 폭포가 움직이지 않음, 밤의 블룸 증가 없음, 등불 머리의 빛점 없음(땅 위 빛만), 벚나무와 꽃잎 없음, 보급품은 장작더미 모델, 건설 단계 30초 제한·카메라 돌리기·놓는 중 가장자리 스크롤 없음.
- **HealingForest3D 숲 가볍게 하기·카메라 회전·휠 확대(2026-11-23):** 사용자 요청("나무 개체수가 너무 많아", "카메라 회전", "마우스 휠로 확대축소, 오른쪽 버튼 제거"). 제공 기능: UI `Scroll View` 컨트롤과 `sg.UI.ScrollRect.onValueChanged`, `UIService:Find`, InputService `OnButtonAction`(이미 있던 액션 `StarExchange5` = Q, `Action 2` = E; 입력 설정은 바꾸지 않음), `FreeCameraController` `position`·`eulerAngles`, Editor MCP `create_ui_control`·`set_component_properties`·`set_rect_transform`·`instantiate_prefab`. 활용 아이디어: 휠 입력을 Lua로 주는 API가 없어, 화면을 덮는 보이지 않는 Scroll View(`HF3D_Wheel`: 제한 없음·관성 없음·내용 4000)를 두고 손가락이 닿지 않은 동안 움직인 양을 휠 칸 수로 읽어 확대·축소한다. 직접 구현: `bake_scene.ps1 -Only forest`(숲을 구역별 한 덩어리 메시로 굽기: 땅 숲 `HF3D_fc_1..16`, 둘레 숲 `HF3D_ring_1..10`; `LandDump.lua`가 규칙의 숲 목록을 뽑음), `FMRules.lua`(숲 간격 .06×.068 → .09×.1, 숲 나무 1.5배·덤불 1.3배로 그림 `g`, 모든 캠프가 같은 숲), `FMClient.lua`(`FOREST`·`A.forestWhole`: 나무를 하나라도 벤 구역만 덩어리를 숨기고 남은 나무를 하나씩 세움; 보이는 범위 판정을 카메라 방향에 맞춤; Q·E와 두 손가락 비틀기로 회전, 두 손가락 위아래로 기울기; 오른쪽 +·− 버튼 제거), `FMView3D.lua`(`Turn`·`Face`, 기울기 38~64도, 시야 범위, 휠 읽기). 적용 위치: `Models/Camp3D/forest/`(26개), Scene `HF3D_World` 아래 26개, `AnchoredCanvas/HF3D_Wheel`. 수치: 숲 개체 약 510 → 211, 둘레 나무 169 → 91, 원경 1,581 → 855그루; 숲 화면의 개별 Entity 290 → 38(`forest view: things 38`); 나무 사본 면 수 3,400 → 1,500. 검증(play_test 실행): 회전·뒤에서 본 화면 `output/screens/turn_c_*.png`, 덩어리 숲 `merge_a_*.png`, 실제 휠 신호 3칸 주입 시 `wheel steps 0.99997`, 실제 클릭이 Scroll View 아래로 전달됨(`REALTOUCH` 임시 로그), 규칙 테스트 22 + 22건 통과, 사용자 확인 "정상 확인했어". 미확인: 덩어리 숲으로 바꾼 뒤의 Single 시연·Quick 영업 회귀(사용자가 직접 하기로 함), 프레임 속도, 모바일 두 손가락 조작. 관측: PlayerCameraController는 화면에 쓰이는 동안에만 휠로 거리가 바뀐다(우선순위를 낮춘 16초 동안만 `GetTargetDistance` 변화).
- **HealingForest3D 흐르는 물·드래그 회전·조리대·원경 숲(2026-11-23):** 사용자 요청(조리대가 캐릭터를 가림, 우클릭 회전, 흐르는 물, 뒤쪽 나무는 보이는 만큼만). 제공 기능: `World:Instantiate`·WorldObject `position`·`localScale`(물줄기 조각 이동), InputService `OnActionPosition`·`OnButtonAction`·`GetInputMousesInAction`, 입력 설정의 버튼 바인딩(마우스 버튼), Editor MCP `instantiate_prefab`·`set_local_transform`·`get_input_settings`. 활용 아이디어: 재질에 닿을 수 없어 그림을 미는 대신, 잔물결 선이 그려진 바다 시트 두 장(`HF3D_sea`, `HF3D_sea_b`)을 서로 반대로 작은 원을 그리며 떠다니게 하고, 폭포와 웅덩이 턱에는 물줄기 조각 9개(`HF3D_fall` 복제)를 위에서 아래로 되풀이해 흘린다. 직접 구현: `bake_scene.ps1 -Only water`(반복되는 잔물결 그림과 바다 모양 시트, 물줄기 그림), 원경 숲을 땅 둘레 32 단위 띠로 제한(855 → 535그루), `FMView3D.lua` `Water`, 기울기 하한 38 → 44도, `FMClient.lua`(조리대 크기 0.7, `A.turnDrag`: 우클릭 드래그와 Left Shift + 왼쪽 드래그로 회전·기울기), 입력 설정 `AdditionalAction1`에 `Mouse Button 2` 바인딩 추가(`add_right_mouse_binding.pl`로 에셋 텍스트 편집: MCP `set_input_binding`은 키보드 키만 바꿈). 적용 위치: `Models/Camp3D/water/`, Scene `HF3D_World` 아래 `HF3D_sea`·`HF3D_sea_b`·`HF3D_fall`. 검증(play_test 실행): 바다 잔물결과 폭포 물줄기 `output/screens/water_g_2.png`, 작아진 조리대 `water_g_1.png`, 실제 입력 주입으로 Shift + 왼쪽 드래그 회전 `water_g_3.png`, 실행 중 `GetInputMousesInAction("AdditionalAction1")` = `Mouse Button 2`, 콘솔 오류 0. 미확인: 우클릭 드래그(주입한 오른쪽·가운데 버튼 입력은 `OnActionPosition`·`OnButtonAction` 어느 쪽으로도 오지 않았다. 주입 방식의 한계인지 엔진이 받지 않는 것인지 가르지 못함), 물이 움직이는 모습 자체(정지 캡처만 봄), 회귀. 관측: `GetComponentInChildrenByType(MeshRenderer)`는 프리팹 안의 모델 자식을 찾지 못한다(자식 Entity 0개), `set_component_asset_reference`로 OBJ의 메시를 MeshFilter에 넣을 수 없다.
- **HealingForest3D 건설·개간 프로토타입 맞추기(2026-11-23):** 사용자 요청("나무가 안 베어져", "건설 컨텐츠를 아티팩트와 동일하게")에 따라 `camp3d_game.html`의 건설·개간 흐름과 맞췄다. 새로 쓴 제공 기능 없음. 직접 만든 부분: `FMClient.lua` — 나무 베기 버튼이 개간 톱이 없으면 톱 창(사기·충전·나무 치우러 가기)을 열고, 있으면 개간 모드를 연다. 개간 모드는 누르는 곳뿐 아니라 끄는 길의 나무를 모두 치우고(나무마다 0.35초 간격), 큰 나무 위에 2 표시, 치운 수와 남은 톱 횟수 띠, 쓰러질 때 잎 효과와 소리, 빨간 버튼으로 끝내기. 화면 가장자리를 누르고 있으면 화면이 그쪽으로 움직임(놓기에도 적용). 건설 창은 프로토타입처럼 제목 평점, 분위기 팁과 다음 해금, 행마다 비용·효과·구역, 자재가 모자라면 끔, 테이블은 시설 탭, `옮기기 · 해제` 고르기 모드. 건설 게임 실패 시 다시 하기 창, 해제 전 돌려받는 것 확인 창, 목공소 창에 건설 목록 열기와 (고치기 전에도) 개간 톱. `FMServer.lua` — 새로 놓을 물건이 화면 가운데에서 가장 가까운 빈 자리에서 시작하도록 `Free` 조회 추가(없으면 "놓을 빈 땅이 없어요"). 상태: 적용. 검증: play_test에서 서버·클라이언트 스크립트가 오류 없이 시작(`[FM] server start`, `client start`). `lua.check_syntax`는 경로 지정 시 이번에 바꾸지 않은 파일까지 모두 "Unable to validate"로 실패해 쓰지 못함. 미확인: 실제 손가락·마우스로 끌어서 개간, 가장자리 이동 방향(카메라를 돌린 상태 포함), 큰 나무 2 표시 위치, Free 조회 시간, 새 창들의 글자 넘침.
- **HealingForest3D 치운 나무가 남아 보이던 문제(2026-11-23):** 사용자 지적("개간 톱을 사용해도 나무가 제거되지 않아"). 원인(실행 관찰): Test Play(서버+클라이언트)에서 장면이 서버용·클라이언트용으로 두 벌 올라오고, 클라이언트가 나무를 치우며 숲 덩어리(`HF3D_fc_<n>`)를 끄면 서버 쪽 같은 덩어리가 그대로 겹쳐 보였다. 서버가 `HF3D_World`를 끄면 Networked라서 클라이언트 쪽도 함께 꺼지는 것을 확인(실행 관찰). 조치: Scene에서 `HF3D_World`의 Network Mode를 Independent로 바꾸고, Independent 아래에서는 `FindCameraController`가 `HF3D_Cam`을 찾지 못해(실행 관찰: `setup error ... no HF3D_Cam`) `HF3D_Cam`을 Scene 최상위로 옮김. `FMServer.lua` 시작 때 서버 쪽 `HF3D_World`를 끔(규칙은 이것을 읽지 않음). `FMView3D.lua` 준비 실패 시 이유를 한 번 로그로 남김. 검증: play_test에서 `server world copy off=true`, 서버 쪽 `HF3D_World` 꺼짐·클라이언트 쪽 켜짐, `[FM3D] ready`, 오류 없음. 미확인: 캠프에 들어가 실제로 나무를 치웠을 때 사라지는지(사용자 확인 필요), Independent 원본에서 복제한 나무·소품이 잘 나오는지, 실제 배포 서버에서의 동작.
- **HealingForest3D 남은 차이 구현(2026-11-23):** 사용자 요청("전부 다 구현 시작"). 제공 기능: Scene WorldObject + Unity AudioSource(배경음 원본 `HF_BgmDay`·`HF_BgmNight`, `CR_Client` 아래), `World:Find`·`GetComponentByType(AudioSource)`·`volume`·`Play`, `fx_ring`·`fx_glow` 효과 모델, Editor MCP `create_entity`·`add_component`·`set_component_asset_reference`·`scene_save`·`play_test`. 가져온 리소스: 없음(배경음 WAV는 직접 만듦). 직접 만든 부분: (1) 건설 게임 단계당 30초 제한과 남은 시간 띠, 통과/실패 결과 카드, 실패한 단계에서 바로 끝냄, 그만두면 "잃은 것은 없어요". (2) 평소 숲의 나무를 누르면 개간 모드. (3) 치트: 나무 전부 치우기, 개간 톱 채우기, 꾸미기 지우기(바닥 빼고), 건설·꾸미기 공짜(`bfree`, 서버 `api.Free`), 건설 게임 건너뛰기(`bskip`), 배경음 켜고 끄기, 다 지은 캠핑장(`pretty`: 프로토타입 SHOW 배치를 FMRules로 옮김, 건물 24·꾸미기 16·테이블 5·길·풀·꽃·등불·별 등, 가리는 나무와 소품을 치움). (4) 축제 장식 `S.extra`: 노점(`market`), 벚나무(`tree_cherry`), 문(프로토타입도 대체 상자라서 `flags`로 대신), 전구줄 기둥과 저녁 전구 빛(줄 자체는 그리지 않음). (5) 온라인 Duo에서 친구가 있으면 가상 동료와 "동료" 이름표를 숨김. (6) `Reset`은 치트가 켜진 빌드에서만. (7) 배경음: 프로토타입 코드를 브라우저의 OfflineAudioContext로 그대로 렌더링해 낮 61.9초·밤 58.2초 반복 WAV(`Audio/BGM/HF_Bgm_Day.wav`, `HF_Bgm_Night.wav`, 꼬리를 앞쪽에 접어 이음매 없음)로 만들고, 클라이언트가 두 소스를 함께 틀어 밤낮에 맞춰 약 2초 동안 바꿈, 미니게임 중에는 작게. (8) 물: 폭포 발치와 해안에서 퍼지는 물결 고리(`fx_ring`). (9) 밤에 등불·별 등·석등·빛나는 버섯 머리에 빛점. (10) 벚나무 주변에 꽃잎이 날림. (11) Quick·Duo에서도 숲 덩어리를 보임. 직접 못 한 것(API 한계, 문서 확인): 밤 블룸 세기 변경(RenderSetting에 블룸 없음), 물·폭포 재질을 움직이는 셰이더(재질 변경 API는 MeshPiece·FigurePart만). 대체 모델 항목(수달·토끼·행상·전망 데크·보급품)은 프로토타입도 대체 상자라 차이가 아님. 상태: 적용. 검증: play_test에서 서버·클라이언트 오류 없이 시작, 클라이언트 `HF_BgmDay` 소스 실행 중 volume 0.55·Loop 켬(실행 관찰). 미확인: 손으로 하는 30초 제한·실패 창, 다 지은 캠핑장의 모습과 성능(놓인 물건 약 700개), 물결·빛점·꽃잎 모양, 배경음이 실제로 들리는지와 크기, Quick 화면 가장자리의 숲 겹침.
- **HealingForest3D 전부 열기 = 다 지은 캠핑장(2026-11-23):** 사용자 요청("치트 전부 열기 시 다 지은 캠핑장과 같은 형태로"). 새로 쓴 제공 기능 없음. `FMRules.lua` `cheats.all`이 Single·Multi에서는 `cheats.pretty`(프로토타입 SHOW 배치)를 그대로 실행하고, Quick·Duo는 이전 동작을 유지. `FMClient.lua` 치트 창의 전부 열기가 결과를 받으면 화면을 야시장 쪽(.3, 1.1)으로 옮김. 손님이 있거나 치울 자리가 있으면 "낮에 손님과 치울 자리가 없을 때" 안내로 거절. 검증: play_test에서 서버·클라이언트 오류 없이 시작. 미확인: 실제로 눌렀을 때의 배치 모습과 성능.
- **HealingForest3D 지은 것은 목공소에서만 옮기기·해제(2026-11-23):** 사용자 요청("설치된 건물들은 클릭했을 때 상호작용되지 않도록, 목공소에서 옮기기 버튼을 눌러야"). 프로토타입 `camp3d_game.html`에 먼저 적용해 허락을 받은 뒤 이식. 새로 쓴 제공 기능 없음. `FMClient.lua`: 평소에 지은 건물·꾸미기·테이블을 눌러도 창이 뜨지 않음(`A.pressV2` 호출 제거), 목공소 창에 `옮기기 · 해제` 버튼(고르기 모드 `V.place.pick`)을 추가. 나무를 눌러 개간 시작, 채집 아이콘, 건설 창의 옮기기·해제 버튼은 그대로. 검증: 프로토타입에서 고른 대상을 고정한 논리 확인(누르면 창 없음, 목공소 버튼 → 고르기 → 옮기기·해제·닫기 창), play_test에서 서버·클라이언트 오류 없이 시작. 미확인: 재미스미스에서 실제로 눌러 본 동작.
- **HealingForest3D 바닥 깨짐(2026-11-23):** 사용자 지적("바닥 깨지는거 고쳐줘"). 원인(코드 관찰): 바닥 꾸미기 타일(흙길·돌길·풀숲·꽃밭·모래길)이 땅과 같은 높이 0에, 건물 밑 흙 자리(`tile_plot`)가 모두 같은 높이 .012에 놓여 서로 겹친 면이 깜빡임(다 지은 캠핑장은 타일 수백 장). 프로토타입은 종류별 높이(ORDER)와 깊이 쓰기 끄기·폴리곤 오프셋으로 피하지만 Lua에서는 재질 설정을 못 바꿔 높이만 나눔. 새로 쓴 제공 기능 없음. `FMClient.lua`: `GROUNDH`(흙 자리 .006, 모래길 .012, 흙길 .018, 돌길 .024, 풀숲 .03, 꽃밭 .036) + 타일마다 id에 따라 0~.004를 더함, 빛(.06~), 고르기 고리(.08), 놓기 표시(.068~.08)를 그 위로 올림. 검증: play_test에서 오류 없이 시작. 미확인: 화면에서 깜빡임이 사라졌는지, 멀리 볼 때 깊이 정밀도로 다시 깜빡이는지.
- **HealingForest3D 아티팩트와 같은 리소스(2026-11-23):** 사용자 요청("아티팩트에서 사용하고 있는 리소스를 재미스미스에도 똑같이"). 비교(공개 아티팩트 파일 목록 162개 기준): 효과음 25개는 해시가 같음, 3D 모델 53개는 같은 `ai3d_test` GLB에서 변환(models.csv), 땅 그림은 같은 `ai3d_test/ground.jpg`로 굽기, 2D 그림은 `output/prototype/site/a`와 같고 건물 그림 15장(b_bench 등)만 없으나 3D 화면에서는 쓰지 않음. 수달·토끼·행상·전망 데크·보급품·문은 아티팩트도 대체 상자. 달랐던 것: 바닥 꾸미기 타일이 색 사각형이었음. 조치: `output/tools/models/make_ground_tiles.ps1`(새 도구)로 프로토타입 `makeGroundTiles`가 그리는 그림(돌길·풀숲·꽃밭·모래길 각 4종, 브라우저에서 원본 코드로 PNG 저장)과 흙길(땅 그림의 흙 자리 = tile_plot 그림)을 프로토타입 크기(픽셀 x 32/1280, x 23.5/720)의 판으로 만들고 tile_plot과 같은 투명 재질을 줌. 기존 tile_* 5개는 GUID를 유지한 채 바꾸고, 변형 2~4(12개)는 새 모델·프리팹, Scene `HF3D_Sources`에 원본 12개 추가. `FMClient.lua`가 타일 자리로 변형을 고르고 한 칸 걸러 돌려 놓음(프로토타입 tileOf). 꽃밭은 프로토타입 3D에서는 입체 꽃 무더기(clumpsOf)로 그리지만 여기서는 프로토타입의 꽃밭 그림 판을 씀. 쓰이지 않던 이전 색 재질(`*-HF3D_tile_*.mat`)과 Scene의 엔진 제공 소품 원본(Tree_Oak·Tree_Pine_L·Bush_Round_L)은 남겨 둠. 검증: Unity 가져오기 확인(팔레트에 그림·모델·프리팹·재질), play_test 오류 없이 시작. 미확인: 화면에서 타일 모습·투명 가장자리·재질 연결.
- **HealingForest3D 화질·원본 리소스(2026-11-23):** 사용자 지적("화질이 떨어져 보여", "나무나 건물도 모두 같은 리소스"). 원인(파일 관찰): 모델 변환(`glb_to_obj.ps1`)이 그림을 1024px로 줄이고 JPEG 88로 다시 저장, Unity는 보통 압축·이방성 1로 가져옴, 바닥 타일 그림은 90~100px. 조치: 공개 아티팩트에서 원본 GLB 53개 중 52개를 받아(`stump`는 아티팩트에 없음) `make_model_prefabs.ps1 -Force`로 다시 변환(새 옵션 `-MaxTexture` 기본 4096, JPEG 96; 파일 이름·GUID 그대로) — Meshy 모델 그림 1024→2048(원본 크기), Tripo는 원본이 1024. `bake_scene.ps1 -Only ruin`으로 무너진 목공소 다시 만듦. 모델·타일 그림 72개의 가져오기 설정을 최대 4096, 고품질 압축(textureCompression 2), 이방성 4로. 바닥 타일 그림을 프로토타입 그림 코드로 4배 크기(400x256 등)로 다시 그림(크기는 그대로). 받은 GLB는 저장소에 두지 않음. 그대로 둔 것: 숲의 가벼운 나무(_lite)·숲 덩어리는 프로토타입처럼 꼭짓점 색으로 구운 것이라 다시 굽지 않음, 땅 그림 조각 해상도. 검증: play_test 오류 없이 시작. 미확인: 화면에서 선명해졌는지, 모바일 메모리(그림이 커짐).
- **HealingForest3D 꾸미기 확인·반투명 재질·조명 맞추기(2026-11-24):** 사용자 요청("꾸미기 요소도 적용되는지 확인", 바닥 타일 원인 파악·수정, 남은 가산 재질 확인, "프로토타입의 조명 느낌이랑 너무 달라"). 제공 기능: 환경 설정의 대비·채도(Editor MCP `set_environment_settings`: 대비 6 → 0, 채도 8 → -10; 프로젝트 전체 설정이라 다른 Scene에도 적용), 방향광 `sg.Light` `intensity`와 `EnvironmentService.renderSetting.ambientLight`(세기 배율 `FMView3D` `M.sunK`·`M.skyK` 1 → 1.3), `ZAMMYSMITH/Lit` 재질의 블렌드 값. 원인(재질·코드 관찰): 재질 템플릿에 `_Blend: 2`가 있어 반투명으로 만든 재질이 모두 가산(Additive)이었다. 바닥 타일 18개(`tile_*`, `tile_plot`)는 땅 색에 더해져 하얗게 번졌고, 배치 원판·격자·구역·고리와 물 재질 10개도 가산이라 "놓을 수 없음" 빨간 원판이 연노랑으로 보이고 격자·구역이 거의 안 보였다. 효과·물 그림과 `tile_plot`·`tile_path` 그림은 색 × 알파로 저장돼 있어 일반 블렌드에서 두 번 어두워졌다. 조명 수치는 이미 프로토타입 표와 같았고, 차이는 엔진 전역 후처리(패키지 `PostprocessGlobalVolumn_*`: ACES 톤매핑·스플릿 토닝·컬러 커브·블룸)와 환경 대비·채도에서 왔다. 공식 문서상 Lua의 `RenderSetting`은 주변광·안개·스카이박스만 바꿀 수 있고 Volume 전체는 공개 API가 아니다(docs-confirmed). 직접 구현: 재질 28개를 일반 알파 블렌드로(`_Blend 0`, `_DstBlend 10`; `fx_glow`는 빛을 더하는 효과라 가산 유지), 그림 11개를 보통 색 + 알파로 다시 저장, `bake_scene.ps1`이 반투명 재질에 `_Blend 0`을 쓰고 그림을 보통 색으로 굽게 함(`fx_glow`만 색 × 알파), `FMView3D.lua` `M.Relight`, `FMClient.lua` 시험 장치 `FM_Demo_deco`(꾸미기 22종을 손 흐름으로 놓고 항목마다 가까이 캡처)·`FM_Demo_light`(조명 세기 비교). 검증(play_test 실행): 꾸미기 22종 모두 놓임, 분위기 같은 종류 3개까지 합산 확인(`DECO ALL ... mood 40`), 항목별 캡처를 모은 `output/screens/deco/all_items.png`(항목별 원본은 커밋하지 않음), 배치 표시 전후 `output/screens/fx_before.png`·`fx_after.png`, 조명 전후 `output/screens/light_after.png`; 첫 화면 풀밭 평균색 프로토타입 136·181·64, 고친 게임 135·183·59(고치기 전 100·150·42). 콘솔 오류 0. 미확인: `bake_scene.ps1`의 C# 변경 실제 굽기(컴파일 안 해 봄), 프로토타입과 밤 화면 비교(프로토타입 가이드가 영업을 막아 못 찍음), Medium·Low 품질 단계의 후처리, 다른 Scene에서 대비·채도 변경의 영향. 남은 차이: ACES 톤매핑 자체는 끌 수 없어 밝은 곳 색이 약간 다르게 휜다.

- **HealingForest3D 물결 고리·화면 빛점 제거와 밤 가볍게 하기(2026-11-24):** 사용자 요청("물 퍼지는 효과 없애줘", "광원이 ui로 되어 있으면 없애줘", "밤일 경우, 최적화 시켜줘"). 제거: 위 "남은 차이 구현"의 (8) 폭포 발치·해안에서 퍼지는 물결 고리(`fx_ring` 8개, `FMClient.lua` `A.view3d`)와 (9) 밤에 화면(UI)에 그리던 등불·별 등·석등·빛나는 버섯 머리의 빛점(`A.life`). 바다 시트 두 장이 떠다니는 것과 폭포 물줄기(`FMView3D.lua` `Water`)는 퍼지는 효과가 아니라 그대로 둔다. `fx_ring`은 배치 중 고리 표시에 계속 쓴다. 밤 최적화(직접 구현): 밤에는 떨어지는 나뭇잎 30 → 10. 같은 날 후속 요청("모든 광원을 다시 켜줘. 대신 ui는 없애줘")으로 잠시 두었던 빛 웅덩이(`fx_glow`) 18개 제한은 풀어 보이는 빛을 모두 다시 세우고, 화면(UI)에 그리던 반딧불(처음 40, 잠시 16)은 없앴다. 이제 밤의 빛은 모두 3D 쪽(`fx_glow` 웅덩이, 전구 `HF3D_bulbs_on`, 해·주변광 `Night`)이고 UI로 그리는 빛은 없다. 문서 확인: `sg.Light`의 Lua 속성은 `color`·`intensity`뿐이라 밤에 해의 그림자를 끄는 방법은 없다(docs-confirmed). 상태: 적용(소스 변경). 검증: 수정 전후 diff 확인. `lua.check_syntax`는 이번에 바꾸지 않은 `FMView3D.lua`에도 "Unable to validate"로 실패해 분석기 자체를 쓸 수 없었다. play_test 실행(임시 표시 `FM_Demo_light`를 넣어 돌린 뒤 지움): 낮 → 영업 시작 → 노을 → 밤 20초까지 진행(`[FM_DEMO] ok: the night`, `V2 TOUR DONE ... errors=nil`), 콘솔 Error 0건. 미확인: 밤 화면 모습(캡처하지 않음), 프레임 속도 변화(측정 도구 없음), 모바일 기기.

- **HealingForest3D 나무·벚나무를 아티팩트 모델 그대로(2026-11-24):** 사용자 요청("일반 나무와 벚꽃 모델링은 아티팩트에서 쓰던 것 그대로 사용해줘"). 가져온 리소스: 없음(아티팩트 "힐링포레스트 3D"의 `ai3d_test/tripo/tree_round·tree_pine·tree_cherry` GLB를 Artifact 읽기로 받아 로컬 시험 서버에서만 잠시 씀, 저장소에는 넣지 않음). 확인한 차이: 게임의 일반 나무는 `bake_scene.ps1`이 격자로 줄인 사본(1,500면, 면마다 그림에서 뽑은 색)이었고, 아티팩트는 원본 모델 색을 꼭짓점에 구운 뒤 three.js SimplifyModifier로 줄인 사본(`lite()`)을 땅과 숲에 쓴다. 벚나무는 게임이 Tripo 모델(분홍 덩어리)을, 아티팩트는 코드로 만든 나무(`makeSakura`)를 쓴다. 직접 구현: `output/tools/models/proto/export_trees.js`(아티팩트와 같은 `camp3d_game.html` 코드로 브라우저에서 만든 메시를 그대로 꺼냄: 둥근 나무 2,377면·소나무 2,324면·벚나무 8,084면, 좌표는 기존 OBJ와 같음을 꼭짓점 대조로 확인), `bake_scene.ps1` `Proto`(꺼낸 메시를 OBJ와 팔레트 그림으로, 면마다 세 꼭짓점 색의 평균)와 `Load`(이미 만든 덤불·바위 사본은 다시 만들지 않고 읽어 숲 조각에 씀), `-Only sakura` 단계. 결과: `HF3D_tree_round_lite`·`HF3D_tree_pine_lite`·`HF3D_tree_cherry`(그림을 `.jpg`에서 `.png` 팔레트로, GUID 유지)와 그 나무로 다시 만든 숲 조각 `HF3D_fc_1~16`·`HF3D_ring_1~10`. Lua 변경 없음(모델 이름 그대로). 함께 고친 것: `bake_scene.ps1`의 `$mat.add` 검사가 해시테이블의 `Add` 메서드로 읽혀 모든 재질에 빛 더하기 값(`_Blend 2`, `_DstBlend 1`)을 넣던 버그(`ContainsKey`로 고침); 이번에 만든 재질은 `_Blend 0`·`_DstBlend 0`. 검증: play_test Single 자동 시연 `V2 TOUR DONE coins=950 rep=14 placed=2 errors=nil`(숲 치우기 포함), 새 OBJ·프리팹 가져오기 로그 확인, `no source`·`clone failed` 없음, 콘솔 Error 0건. 미확인: 화면에서 본 모습(캡처하지 않음), 아티팩트와 남은 차이(꼭짓점마다 부드러운 색 대신 면마다 한 색, 아티팩트의 나무별 무작위 방향과 밝기 차이 0.88~1.0은 게임에 없음, 벚나무 잎 뒷면 밝기), 프레임 속도(숲 조각 면 수가 약 1.5배).

- **HealingForest3D 파티 코드로 같은 방 들어가기·ClientAndServer Play 확인(2026-11-24):** 요청: Duo·Multi에서 코드로 초대한 친구가 같은 방에 들어오게, 에디터 ClientAndServer Play로도 테스트할 수 있게. 공식 문서 조사(docs-confirmed): Lua에는 `PlayerService`·`Room`(`maxPlayerCount`, `OnStartMatch`/`OnFinishMatch`, `Exit`)과 같은 월드 안 위치 이동 `Character:Teleport`만 있고, 파티·초대·서버 인스턴스 지정 API는 가이드·Lua API 검색에서 찾지 못했다(없다고 확인한 것은 아님, 20번 문서). 제공되는 함께하기 수단은 Zone 설정(프로젝트 현재값 `FreeEntry` = 플레이어마다 시작, 진행 중 입장 가능, 최대 4명 — `get_zone_settings`로 확인)과 플랫폼의 Bubblyz "함께하기 → 그룹 만들기 → 친구 초대", 에디터 Group Test다. 그래서 제공 기능(같은 서버 인스턴스에 최대 4명을 받는 FreeEntry 매칭) 위에 게임 안 4자리 방 코드를 얹는 기존 설계를 유지했다. 그룹으로 초대한 친구가 실제 서비스에서 같은 서버 인스턴스에 놓이는지는 [미확인]. 직접 만든 부분: `FMServer.lua` — 코드 입장 실패 문구를 "이 서버에 그 코드의 방이 없어요 · 코드와 모드를 확인해 주세요"로 바꾸고, 코드 방 입장 로그 `[FM] room entered <방> by <id> how=<create|join|resume> members=<n>` 추가. 치트 빌드(시험용)에서만 메인 화면 정보에 입장 순서 `n`과 열린 친구 방 코드 `open`을 실음. `FMClient.lua` — 시험 표시 `FM_Demo_duo`/`FM_Demo_multi`의 자동 입장을 서버가 아무 방이나 골라 주던 `how=auto`에서 실제 손 입력 경로로 바꿈(`A.demoParty`: 1번 플레이어는 "방 만들기", 다음 플레이어는 같은 친구 화면 숫자판에 코드를 0.3초마다 한 자리씩 넣고 "입장" = `A.enter(gm, "join", code)`. 거절되면 6초 뒤 다시 시도). 서버의 `auto` 분기는 남겨 두었지만 이제 시연이 쓰지 않는다. ClientAndServer(실행 관찰, Editor.log의 `[VEditorPlaySetting] Enter Play Mode` 요청): MCP `editor.play`는 `PlayType 1`(번들을 만들지 않음), MCP `editor.play_test`는 `PlayType 3`(UGC 번들을 새로 빌드해 `Bundles/V_GFUser_StandaloneWindows64W.unity3d`에서 읽음), 같은 날 다른 세션의 `PlayType 2`는 Scene 경로를 지정한 실행이다. 모두 `NetworkMode 2`(ServerWithClient)이고 `VulcanusPlayer Initialize Host`로 서버와 클라이언트가 한 에디터 프로세스에 뜬다. 깨지는 것(재현): `PlayType 1`은 시작 직전 `PreLoad UseAssetDatabase` 또는 `PreLoad UseExistingBuild`(Addressables 재생 방식, `CommonFramework.Runtime.dll`)를 직전 Play가 남긴 값 그대로 쓴다. `play_test` 뒤에는 `UseExistingBuild`가 남아 `Skip UGC File Fetching`과 함께 **마지막으로 빌드된 번들의 Scene**을 실행한다 — Scene에 `FM_Demo_single`만 저장했는데 직전 Duo play_test 번들의 `FM_Demo_duo`가 실행돼 Duo 방이 만들어졌다(`room made duo:5660`, 실행 중 Hierarchy에 `FM_Demo_duo` 2개·`FM_Demo_single` 0개). 즉 play_test 뒤 ClientAndServer로 바꾸면 그 사이 고친 Scene·Lua·모델이 반영되지 않는다(Lua도 번들의 `GF_User_Lua` 묶음에서 오는 것으로 보임 [가설]). 반대로 직전이 Asset Database 실행이면 편집 중인 내용을 그대로 실행한다(첫 실행: `UseAssetDatabase` → Single 시연 통과). 게임 Lua 쪽 원인은 없어 Lua는 고치지 않았다. 우회(검증함): ClientAndServer 전에 `play_test`(launcherCount 0이면 충분)로 번들을 다시 빌드하고 멈춘 뒤 `editor.play` — 이렇게 한 실행에서 Single 시연 `V2 TOUR DONE coins=950 rep=14 placed=2 errors=nil err3=nil`, FM 오류 0건. 근본 해결(2026-11-24 사용자 요청 "C# 추가해 줘"로 적용): 에디터 전용 `Editor/PlayModeScriptReset.cs` — Play가 끝날 때(EnteredEditMode) Addressables 재생 방식을 `BuildScriptFastMode`(Use Asset Database)로, 프레임워크의 `USGFramework.Runtime.Core.EditorApplicationHandling.SceneFlowHandlerData.EditorPlayModeScript`(리플렉션으로 찾음, 실제 `PreLoad` 기준값)를 `UseAssetDatabase`로 되돌리고 `[HF_PLAYMODE]` 로그를 남긴다. 메뉴 `HealingForest/Play Mode: Use Asset Database`로 직접 실행도 가능. Unity Addressables 편집기 API와 비공개 프레임워크 속성을 쓰므로 패키지 갱신 때 깨질 수 있다(못 찾으면 로그만 남김). 실행 관찰: 컴파일 오류 0건, Play 종료 시 `addressables play mode 2 -> 0`, `framework play mode (...SceneFlowHandlerData, instance) UseExistingBuild -> UseAssetDatabase`. 그다음 `editor.play`가 편집 중인 Scene을 실행하는지는 사용자가 실행을 멈춰 확인하지 못함 [미확인]. 20번 C-26. 검증(실행): (1) Multi play_test(서버 + 런처 1) — `room made multi:5038` → `room entered multi:5038 by 1 how=create members=1` → `player joined 2` → `room entered multi:5038 by 2 how=join members=2`. (2) Duo play_test(서버 + 런처 1) — `room made duo:9344` → `by 1 how=create` → `by 2 how=join members=2`, 이후 40초 동안 FRAME/ROOM/COMMAND/VIEW3D 오류·전송 실패·player dropped 0건. (3) `editor.play`(ClientAndServer, `PlayType 1`) Single 시연 — Lua 수정 전(`UseAssetDatabase`)과 수정 후(번들 재빌드 뒤 `UseExistingBuild`) 모두 `V2 TOUR DONE coins=950 rep=14 placed=2 errors=nil err3=nil`, FRAME/ROOM/COMMAND/VIEW3D 오류 0건. 구문: Editor `lua.check_syntax`가 두 파일 모두 `Unable to validate`로 실패해 luac 5.3.5 `-p`로 대신 확인(통과). 런처 클라이언트의 Lua 로그는 런처 로그 파일(`Executables~/.Windows/log/player_1.log`)에 남지 않아, 2번 클라이언트가 숫자판에 입력한 과정은 서버의 `how=join` 기록으로만 확인했다. 미확인: 실제 서비스(Bubblyz)에서 친구가 같은 서버 인스턴스에 들어오는지, 사람이 손가락으로 숫자판을 누르는 경우, 모바일, 같은 서버에 Duo·Multi 방이 여럿일 때 다른 사람이 4명 정원을 먼저 채우는 경우(FreeEntry 최대 4명은 서버 전체 정원이라 Multi 방 정원 4와 겹침), Duo 협동 미니게임을 두 사람이 끝까지 하는 경우. 검증용 시험 표시(`FM_Demo_*`)는 끝난 뒤 Scene에서 지우고 저장했다.

- **HealingForest3D 배치 다듬기·손질 화면 화질(2026-11-24):** 사용자 요청(꾸미기 끌기 배치 미리보기, X를 눌러도 깔리는 문제, 생선구이 손질 화면 화질, 배치 가능 판정, 공간이 있는데 시설을 놓을 곳이 없다는 문제). 제공 기능: Input Setting의 `Touch` 포인터(누름·끌기·뗌), UI `RawImage` 위 아틀라스 그림, Unity 텍스처 가져오기 압축 설정. 원인(코드·실행 관찰): 바닥 타일은 끄는 동안 칸마다 바로 돈을 내고 깔려서 빨간 X로 되돌릴 수 없었다. 건물 판정에서 바닥 타일도 "다른 것과 겹쳐요"로 막았다. 채집 지점·땅 소품의 막는 범위가 건물 발판 전체 크기만큼 더해져 해변 시설(텐트·어장·조개밭)이 새 캠핑장에서 놓일 칸이 4칸뿐이었다(규칙만 돌린 빈 칸 지도). 손질 화면의 생선 그림은 512px 원본을 아틀라스에 410px로 줄여 넣고 약 750px로 늘려 그렸고, 일반 압축이었다. 직접 구현: `FMClient.lua` 바닥 타일 칠하기(끌면 칸만 표시 `A.paintCell`, 초록 버튼으로 한꺼번에 깔기, 빨간 버튼은 취소, 칸 수·금액 안내, 미리보기 타일 표시), 빈 땅을 못 찾아도 손에 든 채로 두기; `FMRules.lua` `WhyNot`이 바닥 타일을 건너뛰고, 지점 범위 .05/.06 → .03/.035, 땅 소품·지점에 발판의 60%(가로)·70%(세로)만 계산(`landFoot`); `FMServer.lua` `Free`가 격자에 맞춘 칸에서 찾음; `fm_atlas.ps1`에서 `cookfish`를 원본 크기로 넣고 아틀라스·배경 텍스처 5장을 고품질 압축으로. 검증: 규칙 테스트 `FMRulesV2Tests` 22/22·`FMRulesTests` 22/22(바닥 타일 위 건설 허용·세운 꾸미기는 막음으로 시험 수정), 빈 칸 지도 해변 4 → 49칸·홀 12 → 20칸, play_test `FM_Demo_deco`에서 바닥 5종 모두 끄는 동안 0칸·초록 버튼 뒤 5칸, X 취소 뒤 0칸("칠한 5칸을 깔지 않았어요"), 꾸미기 22종 전부 놓임, 콘솔 오류 0, 미리보기 캡처 `output/screens/paint/stonepath_preview_1.png`, 손질 화면 `output/screens/fishprep/`. 미확인: 모바일 기기의 손질 화면 화질, 고품질 압축의 메모리 증가량(아틀라스 5장), 숲 구역은 여전히 나무를 베어야 자리가 생긴다(설계대로).

- **HealingForest3D 메인 화면 그림과 움직임(2026-11-27):** 사용자 요청("모드를 고르는 부분은 메인화면으로", 제목은 Healing Forest, 버튼은 Quick·Single·Duo·Multi 글자만 가운데 세로로, "2d 그림으로 하되 움직이는 효과", "이미지는 재미스미스에서 사용하는 애셋을 기반으로"). 프로토타입 `camp3d_game.html`에 먼저 적용해 구도와 버튼 배치를 정한 뒤 이식. 새로 쓴 제공 기능 없음(기존 그리기 방식 그대로: UI RawImage 셀과 TextMeshPro 글자). **자체 제작·외부 생성물:** 배경 그림 `output/art/mainmenu/mainmenu_bg.png`은 Higgsfield(Nano Banana Pro, 16:9, 1376×768, 2크레딧)로 생성한 외부 생성물이며, 게임의 엔딩 그림 `ending_1_campfire.png`를 화풍 참고로 붙였다(바위 위 밀짚모자 치즈 고양이 뒷모습, 캠핑장, 산, 바다). 재미스미스 제공 리소스가 아니다. `fm_atlas.ps1`이 `fm_bg3.jpg`의 비어 있던 여섯 번째 칸에 `title_bg`로 넣는다(텍스처 크기와 기존 칸 위치는 그대로). `FMClient.lua`: `A.drawTitleArt`(그림 위에 기존 도형·스프라이트로 그리는 움직임 — 흘러가는 구름 2개, 까딱이는 열기구, 모닥불 불꽃·불빛·연기, 등대 불빛, 바다 반짝임, 날리는 잎), `A.drawTitleMenu`(제목 "Healing Forest"와 글자 버튼 4개, 네모칸·설명·꼬리표 없음), 친구 방 화면(Duo·Multi)은 같은 그림 위에 어둡게 깔고 그대로. 검증: tolua `loadfile`로 문법 통과(에디터 `lua.check_syntax`는 손대지 않은 파일에서도 "Unable to validate"로 실패해 쓰지 못함), play_test에서 서버·클라이언트가 오류 없이 시작하고 메인 화면 단계까지 감(Console Warning 이상 없음, 기존 Convex Mesh 경고 1건 제외). 미확인: 실제 화면 모습(그림 위 움직임의 위치·크기, 글자 가독성), 글자 버튼 터치, 모바일. **같은 날 다듬기(사용자: "나뭇잎하고 불도 배경에 자연스럽게", "색깔이 너무 진해", "버튼 호버 시 인식할 수 있도록 애니메이션"):** 불꽃·불빛·연기·등대 불빛을 작고 옅게, 잎은 3장으로 줄여 작고 반투명한 연두색으로 바꿨다. 글자 버튼은 차례로 살짝 흔들리고, 포인터를 누르고 있는 글자가 커지며 노랗게 변하고 양옆에 도는 별이 붙는다(누른 채 옮기면 따라가고, 글자 위에서 떼면 그 모드로 들어감: `A.pointer`의 `b.hold`). 버튼을 누르지 않은 마우스 위치는 Lua로 받을 길을 찾지 못해(20번 문서) 누르지 않은 호버에는 반응하지 않는다. 검증: `loadfile` 문법 통과, play_test 오류 없이 메인 화면 단계. 미확인: 실제 색·크기와 누름 반응의 모습. **모닥불을 배경으로(같은 날, 사용자: "불은 그냥 움직이지 말고 배경으로"):** Lua의 불빛·불꽃·연기 움직임을 지우고, 모닥불을 배경 그림 `mainmenu_bg.png`에 다각형으로 그려 넣었다(생성 원본은 `mainmenu_bg_src.png`로 보존, 직접 그린 부분). 누르고 있는 글자의 크기는 50 → 80으로 키웠다. 검증: `loadfile` 문법 통과, play_test 오류 없이 메인 화면 단계. **마우스를 올리기만 해도 커지게(같은 날, 사용자: "그냥 마우스를 대는건 커지는게 없어?" → "네, 구현해줘"):** 제공 기능 활용 — 제공 버튼 `Btn_Action_Jump`가 쓰는 방식(UI Button의 Animation 전환 + Animator, 제공 컨트롤러 `Btn_Scale`)을 호버 감지기로 썼다. `Btn_Scale`을 복사한 `Animations/Controllers/HF_TitleHover.controller`(Highlighted 상태가 1.2배가 되도록 고친 사본, 직접 수정)를, AnchoredCanvas 아래 보이지 않는 UI Button 4개(`FM_Hover1..4`: Image 알파 0, Button Transition=Animation, Animator)에 붙였다(Editor MCP `create_ui_control`·`add_component`·`set_component_properties`·`set_component_asset_reference`, Scene 저장). `FMClient.lua`의 `A.hoverList`가 `this.Root.parent:Find("FM_Hover" .. i)`로 찾고, 메인 화면에서 매 프레임 글자 위에 맞춰 놓은 뒤 `localScale.x > 1.04`인 버튼의 글자를 기존 강조(커짐·노란색·별)로 키운다. 친구 방 화면과 게임 중에는 `SetActive(false)`. Unity 기본 부품(Selectable 전환·Animator)에 기대는 방식이라 재미스미스 버전에 따라 달라질 수 있다. Expose 변수로 연결하려던 첫 시도는 새 변수가 Inspector에 나타나지 않아(동기화 미확인) 이름 찾기로 바꿨다. 검증(runtime-observed): play_test 로그 `[FM] hover buttons 4`, `[FM] hover scale read ok=true value=1.0`, `[FM] hover seen on quick`(Game 창 위에 있던 마우스로 추정, 직접 움직여 본 것은 아님). 미확인: 네 글자 각각의 호버 모습, 모바일.

- **HealingForest3D 지금 할 수 없는 것은 비활성 아이콘으로(2026-11-27):** 사용자 요청("현재 행동할 수 있는 것에만 UI를 띄워줘 · 낮에는 채집이나 건설, 밤에는 요리", 이어서 "아예 안보이게는 하지 말고 비활성화로 남겨줘"). 새로 쓴 제공 기능 없음(기존 UI RawImage 셀 그리기와 `Touch` 포인터 판정 그대로). 직접 구현: `FMClient.lua`의 `A.dayOnly`·`A.spotLive` — Single·Multi는 영업 중에 채집 지점·목공소 아이콘을 회색 비활성으로, 행상 이름표를 흐리게 그리고, 누르면 걸어가지 않고 이유를 알린다. 조리대 아이콘은 모든 모드에서 영업 중에만 활성. Scene·서버 규칙 변경 없음. 상태: 적용, 실행 미검증. 검증: `output/tools/luarun` 컴파일 통과, 규칙 테스트 23 + 23건 통과. 미확인: 에디터 Play와 모바일에서의 실제 화면, `lua.check_syntax`("Unable to validate"). 상세는 12번 문서 "지금 할 수 없는 것은 비활성 아이콘으로".

- **HealingForest3D 모드 재편 — Single(Quick → 엔딩 → 확장)·Multi(방 코드 2인)(2026-11-28):** 사용자 요청(프로토타입 확인 뒤 "네, 옮겨줘"). 새로 쓴 제공 기능 없음 — 기존에 쓰던 `CallServer`/`CallOwner` 방 구조와 `Co` 중계(2인 미니게임), UI RawImage 그리기를 그대로 쓴다. 직접 구현: `FMRules.lua`(`v2`가 `S.ext`를 봄, `api.New(gm, ext)`, `handlers.Expand`), `FMServer.lua`(정원 single 1·multi 2, 확장 시 땅 재전송), `FMClient.lua`(메인 화면 2개 모드, 엔딩이 닫히면 `Expand` 요청과 안내 창, `A.online`을 Multi로). Scene 변경 없음. 상태: 적용, 실행 미검증. 검증: `output/tools/luarun` 규칙 테스트 23 + 23건 통과, 클라이언트·서버 컴파일 통과. 미확인: 에디터 Play(확장 전환 화면, Multi 2인 접속·협동 미니게임), 모바일, `lua.check_syntax`("Unable to validate"). 상세는 12번 문서 "모드 재편".

- **HealingForest3D Single 자유 카메라(2026-11-29):** 사용자 요청. 새로 쓴 제공 기능 없음(기존 카메라 리그 이동 그대로). 직접 구현: `FMClient.lua` `A.freeCam`(Single이면 1부에서도 넓은 땅의 카메라 한계와 고양이 따라가기), `FMView3D.lua`는 주석만. 상태: 적용, 실행 미검증. 검증: `luarun` 컴파일 통과. 미확인: 에디터 Play. 상세는 12번 문서 "모드 재편"의 카메라 항목.

- **HealingForest3D 치트 "다 지은 캠핑장"을 Single 1부에서도(2026-11-29):** 사용자 요청. 새로 쓴 제공 기능 없음. 직접 구현: `FMRules.lua` `cheats.pretty`(1부면 먼저 확장), `FMServer.lua`(`expanded` 결과에 땅 재전송), `FMClient.lua`(치트 창 버튼). 상태: 적용, 실행 미검증. 검증: 규칙 테스트 23 + 23건 통과. 미확인: 에디터 Play.

- **HealingForest3D 규칙 통합과 엔딩 전 잠금(2026-11-29):** 사용자 요청(프로토타입 확인 뒤 "네, 옮겨줘"). 새로 쓴 제공 기능 없음. 직접 구현: `FMRules.lua`(모든 캠핑장이 넓은 땅 규칙, `locked`로 엔딩 전 건설·나무 베기·꾸미기 잠금 — 테이블·텃밭·버섯 원목은 허용, `Expand`는 잠금 해제), `FMClient.lua`(`A.locked`로 건설 목록·나무 베기 안내, 메인 화면 문구). 상태: 적용, 실행 미검증. 검증: 규칙 테스트 23 + 23건 통과, 클라이언트 컴파일 통과. 미확인: 에디터 Play, 모바일. 상세는 12번 문서 "규칙 통합".

- **HealingForest3D 새 소품 모델 11종·꾸미기/시설 탭·배치 회전(2026-11-29):** 다른 세션이 전한 사용자 요청. 제공 기능 활용: `gameframework.instantiate_prefab`으로 새 모델 원본 Entity 11개를 `HF3D_World/HF3D_Sources` 아래에 두고(`World:Instantiate` 복제의 원본), Input Setting의 기존 공식 Action `Dash`(R 키)를 `InputService.OnButtonAction`으로 받아 배치 회전 키로 재사용(새 Action 추가 도구 없음 — 20번 C-13). 외부 에셋(재미스미스 제공 아님): Tripo로 만든 모델 11개(`output/art/models_v4/*.glb`, Tripo H3.1, 각 1.5~2만 면) → `output/tools/models/models.csv`에 행 추가, `make_model_prefabs.ps1`가 OBJ+그림+WorldObject 프리팹(`Models/Camp3D/<id>/HF3D_<id>.prefab`, 크기는 꼭짓점에 굽기: 낙엽 더미 1.3 × 1.3, 난로 높이 1.2, 랜턴 1.2, 의자 1.7, 왜건 3.2, 통나무 테이블 3 × 1.9, 줄전구 2.8, 음료 상자 1.2, 통나무 2 × .7, 요트 4.2, 가로등 2.4)으로 바꾸고, 자동 생성된 머티리얼의 광택·반사를 기존 모델처럼 껐다(`_Smoothness 0`, 반사·하이라이트 끔, `_Cull 0`). 직접 구현: `FMRules.lua`(모델에 맞춘 이름, 꾸미기 `kind` 조명/바닥/소품, 풀숲을 바닥 타일에서 소품으로, 둥근 가로등 [제안] 35 G·평점 50·분위기 3, 쿠키 왜건(`dock`)을 숲에, 회전값 `r` 0~3을 `Place`·`ConstructStart/Done`·`Move`에서 정리해 `placed`·`tables`에 저장), `FMClient.lua`(`PUTMODEL` 교체, 놓인 것·테이블·손에 든 것을 `r × 90°`로 돌려 그림, 건설 창 두 번째 탭 줄 — 시설 홀/해변/숲·꾸미기 조명/바닥/소품, 회전 버튼과 R 키, 꾸미기 데모 봇에 탭·회전·새 시설 장면 추가), `FMRulesV2Tests.lua`(회전 테스트 추가). 회전은 서버 상태에 들어가 방 전체 snapshot으로 Multi의 다른 사람에게도 간다(11번 계약). 홀 둘레 고정 기둥과 Scene의 `HF3D_bulbs`는 홀의 고정 조명이라 그대로다. 상태: 적용, 에디터 실행 검증. 검증: `run_fm_tests.sh` 23건·`run_fm_v2_tests.sh` 24건 통과, `lua.check_syntax` 3파일 valid. 핸즈프리 확인 2회(`hf3d_look.ps1 -Marker FM_Demo_deco`, 캡처 `output/screens/deco4_*.png`·`deco5_*.png`, 모음 `deco4_sheet.jpg`·`deco5_sheet.jpg`, 에러 0): 꾸미기 조명·소품 탭과 시설 해변 탭 화면, 로그 `DECO TAB` 6개(조명·바닥·소품·홀·해변·숲), 손에 든 통나무 벤치가 회전 버튼의 각도 표시와 함께 90°씩 돌고 놓인 뒤 `r 3`, 대기 의자·쿠키 왜건(숲, x .100)·해변 요트(x .700)·테이블이 `r 1`로 지어져 돌아간 채 보임, 새 모델 11종이 게임 안에 맞는 크기로 서 있음, 바닥 타일을 칠할 때는 회전 버튼이 숨음. 마지막 번들은 `-Marker none`(에러 0). 미확인: 바닥 탭 화면 캡처(로그만), 모바일 화면과 터치로 누르는 회전 버튼, 실제 2인 Multi에서 다른 사람 화면의 각도(서버 상태 경로는 같음), 실제 키보드 R 키 입력(봇은 `A.turnPlace`를 직접 부름), 새 모델 11개가 늘린 그리기 부담. 상세는 12번 문서 "새 소품 모델 11종·꾸미기/시설 탭·배치 회전".

- **HealingForest3D 처음 소품 없애기·채집 건물 구역 탭·같은 크기 건설 창·소품 칠하기·꾸미기 지우기·통나무 벤치 제거(2026-11-29):** 다른 세션이 전한 사용자 요청 6가지. 새로 쓴 제공 기능 없음. 기존에 쓰던 제공 기능을 그대로 재사용: 3D 미리보기의 빨간/초록 원판은 기존 배치 미리보기가 쓰던 `fx_no`·`fx_ok` 평면 모델을 같은 그리기 경로(`A.view3d` → `R3.Sync`)로 다시 썼다(칠한 소품 아래 원판, 지우는 손가락 아래 원판). 제거: 땅 소품 `pot`(모델 `bigfire`)·`logA`/`logB`(`logbench`)·`supplies`(`woodpile`)를 화면에서, 고정 등불 7개(`post_lantern`)를, 꾸미기 `logbench`(모델 `logseat`)를 게임에서 뺐다 — 모델 프리팹과 Scene의 원본 Entity는 지우지 않았다(`bigfire`·`woodpile`·`post_lantern`은 지은 모닥불·장작더미·등불이 계속 씀, `logseat`는 이제 안 쓰임). 직접 구현: `FMRules.lua`(`landGone`과 땅 항목의 `gone` — 생성 순서를 지켜 땅 id·숲 조각 `FOREST.of`·`S.cut` 유지, `WhyNot`/`quickWhyNot`/쇼케이스가 `gone`을 건너뜀, `logbench` 제거), `FMClient.lua`(땅을 받을 때 `gone` 빼기, `LANDMODEL`·`LAMPS`·`PUTMODEL`, `A.subTabs`와 `A.buildSheet(tab, sub, page)` — 채집 건물 해변/숲·시설 홀/해변/숲·꾸미기 조명/바닥/소품, 한 쪽 5줄과 이전·다음으로 늘 같은 높이, `A.sheetHeights`와 `drawSheet`의 `h`·`blank`, 새 꾸미기 모두 끌어서 칠하기·발자국 간격·손의 각도·초록 버튼으로 끝, 칠하는 화면의 지우기 버튼 `A.paintWipe`·`A.wipeCell`, 창 테두리 `G.rrs`), `FMRulesV2Tests.lua`(새 테스트 1건, 꾸미기 22종, 벤치 예시를 깃발 줄로). 상태: 적용, 에디터 실행 검증. 검증: `run_fm_tests.sh` 23건·`run_fm_v2_tests.sh` 25건 통과, `lua.check_syntax` 3파일 valid, luac 통과. 핸즈프리 확인 2회(`hf3d_look.ps1 -Marker FM_Demo_deco`, 캡처 `output/screens/deco2_*.png`·`deco3_*.png`, 에러 0): 처음 홀에 모닥불·통나무·장작 묶음이 없고 손님 길에 등불 기둥이 없음(`deco2_1`·`deco2_2`), 땅 항목 224개(228 − 4), 채집 건물 숲 탭·시설 숲 탭·꾸미기 소품 2/2쪽이 같은 크기(로그 `DECO TAB` 모두 height 672), 울타리를 끌어서 3개 칠함(손에 든 것은 숨김, `deco3_4`)·초록 버튼으로 3개가 `r 1`로 놓이고 손이 빔(`PROPLAID fence 3 turns 1,1,1 still in hand false`, `deco2_12`). 사용자 정정 뒤(같은 날, 지우기 탭 대신 칠하는 화면의 지우기, 창 가장자리 지글거림) 세 번째 확인(`deco6_*.png`, 에러 0): 창 테두리가 매끈한 작은 모서리(`deco6_1`), 울타리 3개를 칠한 뒤 지우기 버튼을 켜고 가운데 하나 위를 끌어 2개 남음·산 것 없음(`WIPE cells left 2 laid 0`, `deco6_5`·`deco6_6`), 지우기를 끄고 초록 버튼으로 2개가 놓이고 손이 빔(`PROPLAID fence 2 turns 1,1 still in hand false`, `deco6_8`). 마지막 번들은 `-Marker none`. 미확인: 실제 손가락·마우스 드래그(봇은 화면 좌표와 `V.raw`로 `A.putPointer`를 부름), 모바일 화면과 버튼 네 개의 간격, 바닥 타일을 칠하는 중의 지우기 화면. 상세는 12번 문서 "처음 소품 없애기·채집 건물 구역 탭·같은 크기 건설 창·소품 칠하기·꾸미기 지우기·통나무 벤치 제거".

- **HealingForest3D 밤에 켜지는 조명·타오르는 모닥불·판석 돌길(2026-11-29):** 사용자 요청. 제공 기능 검토: AssetBox에서 fire·flame·campfire·torch·smoke와 stone·tile·floor·path·road·cobble·pavement를 찾았다. VFX `flame`(비행 버프 불꽃)은 가져와 보니 5초짜리 한 번 재생(looping 0)이라 계속 타는 모닥불로 쓸 수 없어 가져온 복사본(`Assets/Vulcanus/MyAssets/VFX_Farting_Root.prefab`, `Particle_Transparent.mat`)을 지웠다(가져오기 호출은 응답 시간 초과, 실행 기록 `TimedOut`, 파일은 생겼었다 — 20번 R-02). 제공 `Floor Stone Pattern/Round` 그림은 자기 3D 소품의 UV 배치용 회색 그림이라 바닥 타일로 쓸 수 없었다. 점광원은 Lua에서 종류·범위를 못 바꿔 쓰지 않았다(20번 A-06). 쓴 제공 기능: 기존과 같이 `World:Instantiate` 복제와 위치·크기 갱신(불꽃 일렁임과 머리 빛), `gameframework.instantiate_prefab`으로 불꽃 원본 Entity `HF3D_fx_flame`을 `HF3D_Sources` 아래에 두고 `scene.save`. 직접 구현(재미스미스 제공 아님): 불꽃 모델 `Models/Camp3D/fx_flame/`(`bake_scene.ps1 -Only flame`이 그림·OBJ·더하는 빛 재질·프리팹을 만듦), 판석 타일 그림 4장(`output/tools/models/make_flagstone_tiles.ps1 -Install`, 기존 `tile_stonepath*` PNG를 덮어씀, GUID 유지), `FMClient.lua`(`HEADS`·`FLAMES`·`FIREMODEL`, `lightOf`, 머리 빛을 시선 방향으로 앞에 두기, 데모 봇 `B.scriptLight` 장면). 상태: 적용, 에디터 실행 검증. 검증: `lua.check_syntax` valid, luac 통과, `hf3d_look.ps1 -Marker FM_Demo_light` 6회(에러 0, 캡처 `output/screens/night1_*`~`night6_*`): 낮에 캠프파이어 큰 광장 위 불꽃(`night1_1`), 두 장면 사이 불꽃 영역 픽셀 차이 평균 9(다른 곳 0.3, 움직임 확인), 판석 돌길이 이어진 길로 보임, 밤에 가로등 공·황동 랜턴·줄전구·석유난로·빨간 등불이 켜진 모습(`night6_2`, 빨간 등은 위치를 세 번 고친 뒤). 마지막 번들은 `-Marker none`. 미확인: 모바일 성능, 석등 화면, Multi.
- **HealingForest3D 나무 한 번에 베기·숲 정렬(2026-11-29):** 사용자 요청. 새로 쓴 제공 기능 없음. 직접 구현: `FMRules.lua`(`saw.big` 99, `genLand` 정렬), 숲 조각 모델 `HF3D_fc_1..16` 다시 굽기(`bake_scene.ps1 -Only forest`, 자체 제작 모델), `FMClient.lua`의 `FOREST` 표와 안내 문구. 상태: 적용, 실행 미검증. 검증: 규칙 테스트 23 + 23건 통과. 미확인: 에디터 재가져오기와 Play. 상세는 12번 문서.

- **HealingForest3D 숲은 나무만(2026-11-29):** 사용자 요청. 새로 쓴 제공 기능 없음. 직접 구현: `FMRules.lua` `genLand`(숲의 덤불을 나무로), 숲 조각 모델 다시 굽기, `FMClient.lua` `FOREST` 표. 상태: 적용, 실행 미검증. 검증: 규칙 테스트 23 + 23건 통과. 미확인: 에디터 모습과 Play.

- **HealingForest3D 숲 정렬 취소·나무만 유지(2026-11-29):** 사용자 요청. `FMRules.lua` `genLand` 배치를 정렬 전으로 되돌림(덤불 없이 나무만은 유지), 숲 조각 다시 굽기, `FMClient.lua` `FOREST` 표. 상태: 적용, 실행 미검증. 검증: 규칙 테스트 23 + 23건 통과.

- **HealingForest3D 가장자리 나무도 베기(2026-11-29):** 사용자 요청. 새로 쓴 제공 기능 없음. 직접 구현: `FMRules.lua`(`V.ring`, `genLand`), 굽기 도구(`LandDump.lua`, `bake_scene.ps1`), 자체 제작 모델 `HF3D_ring_1..10`·`HF3D_fc_1..16` 다시 굽기, `FMClient.lua`(`FOREST`, `A.forestWhole`). 상태: 적용, 실행 미검증. 검증: 규칙 테스트 23 + 23건 통과. 미확인: 에디터 모습과 Play.

- **HealingForest3D 가장자리 나무 잔디 안으로·바다 쪽은 배경 나무(2026-11-29):** 사용자 요청. 새로 쓴 제공 기능 없음. 직접 구현: 굽기 도구(`bake_scene.ps1`), `FMRules.lua` `V.ring`(69그루), 자체 제작 모델 `HF3D_ring_1..10`·`HF3D_fc_1..16` 다시 굽기, `FMClient.lua` `FOREST`. 상태: 적용, 실행 미검증. 검증: 규칙 테스트 23 + 23건 통과. 미확인: 에디터 모습과 Play.

- **HealingForest3D 숲 나무 모델 직접 제작(2026-11-29):** 사용자 요청. 제공 리소스 아님 — 자체 제작 모델(`make_trees.ps1`로 만든 둥근 나무·소나무)로 AI 생성 모델의 경량본을 교체. 적용 위치: `Models/Camp3D/tree_round_lite`, `tree_pine_lite`, 숲·가장자리 조각. 상태: 적용, 실행 미검증.

- **HealingForest3D 숲에 세 가지 나무(2026-11-29):** 사용자 요청. 제공 리소스 아님 — 자체 제작 모델 3종(`make_trees.ps1`). Scene에 원본 `HF3D_Sources/HF3D_tree_blob_lite` 추가(Editor MCP `gameframework.instantiate_prefab`, `scene.save` 확인). 상태: 적용, 실행 미검증. 검증: 규칙 테스트 23 + 23건 통과.

- **HealingForest3D 숲 꾸미기 추천 조합(2026-11-29):** 사용자 선택. 제공 리소스 아님 — 자체 제작 모델 12종(색 변형 나무, 자작나무, 바닥 장식 4종). 참고: Unity 애셋 스토어의 로우폴리 숲 팩들(나이별 크기, 팔레트 변형, 여러 수종) — 참고만 했고 가져오지 않았다. Scene 원본 12개 추가(Editor MCP `gameframework.instantiate_prefab`, `scene.save` 확인). 규칙 `FMRules` `genLand`, 클라이언트 `FMClient` `LANDMODEL`. 상태: 적용, 실행 미검증. 검증: 규칙 테스트 23 + 23건 통과, 미리보기 그림.

- **HealingForest3D 참나무 숲과 빈터(2026-11-29):** 사용자 선택. 제공 리소스 아님 — 자체 제작 모델 3종(참나무, 어린나무, 고사리). Scene 원본 3개 추가(Editor MCP `gameframework.instantiate_prefab`, `scene.save` 확인). 규칙 `FMRules` `genLand`(빈터, 수종, 장식), 클라이언트 `FMClient`(`LANDMODEL`, 빈터 장식 그리기). 상태: 적용, 실행 미검증. 검증: 규칙 테스트 23 + 23건 통과, 미리보기 그림.

- **메인화면 배경음(2026-12-01):** 사용자 요청("메인화면에서의 브금 바꿔줘" → "힐링 느낌으로 다시 만들어줘"). 제공 리소스 아님 — 직접 만든 곡 "숲의 아침"(`output/tools/sfx/make_bgm_menu.pl` → `Audio/BGM/HF_Bgm_Menu.wav`). 먼저 AssetBox 제공 곡 `Lobby A`(GUID `a006eca7a5754f24ead3dbae3f2e01cf`)를 가져와 걸었으나, 힐링 느낌으로 새로 만들어 달라는 요청에 따라 교체하고 가져온 파일(`Raw Resource/Audios/BGM/BGM_Wait_Lobby01.wav`)과 `ManagedBundleList.json` 항목을 되돌렸다. 제공 BGM 가운데 로비용은 Lobby A·B·C가 후보로 남는다. 제공 기능 활용: Scene WorldObject `CR_Foundation/CR_Client/HF_BgmMenu` + Unity AudioSource(Editor MCP `create_entity`·`add_component` "Audio/Audio Source"·`set_component_asset_reference` `m_audioClip`·`set_component_properties`, `scene.save` 확인), `World:Find`·`GetComponentByType(AudioSource)`·`volume`·`Play`(기존 낮·밤 배경음과 같은 방식). 직접 구현: 곡, `FMClient.lua` `A.music`의 메인화면 판별과 세 곡 섞기. 상태: 적용, 실행 미검증(소리·Play 확인 안 함).

- **캠핑장·미니게임 배경음 여섯 곡(2026-12-01):** 사용자 요청("이런 느낌으로 인게임 배경음부터 각 미니게임의 bgm 모두 바꿔줘"). 제공 리소스 아님 — 직접 만든 곡(`output/tools/sfx/make_bgm_set.pl` → `Audio/BGM/HF_Bgm_Day·Night·Gather·Build·Cook·Fire.wav`). 제공 기능 활용: Scene WorldObject `CR_Foundation/CR_Client/HF_BgmGather`·`HF_BgmBuild`·`HF_BgmCook`·`HF_BgmFire` + Unity AudioSource(Editor MCP `create_entity`·`add_component` "Audio/Audio Source"·`set_component_asset_reference`·`set_component_properties`, `scene.save` 확인), `World:Find`·`GetComponentByType(AudioSource)`·`volume`·`Play`. 활용 아이디어: 음원을 하는 일마다 하나씩 두고 음량만 섞어, 미니게임에 들어가는 순간 그 일의 곡이 처음부터 들어오고 캠핑장 곡이 물러나게 했다. 직접 구현: 곡, `FMClient.lua` `A.music`(배경 그림으로 곡 고르기, 일곱 음원 섞기). 상태: 적용, 실행 미검증(소리·Play 확인 안 함).

- **낮·밤 곡을 예전 느낌으로 다시 그림(2026-12-01):** 사용자 요청. 제공 리소스 아님 — 직접 만든 곡(`output/tools/sfx/make_bgm_camp.pl` → `Audio/BGM/HF_Bgm_Day.wav`·`HF_Bgm_Night.wav`, 프로토타입의 곡 짜임을 옮김). 새로 쓴 제공 기능 없음(기존 `HF_BgmDay`·`HF_BgmNight` 음원의 파일만 교체, `FMClient.lua` `A.bgmVol`로 곡별 음량). 상태: 적용, 실행 미검증.

- **채집·건설·조리 곡 다시 씀(2026-12-01):** 사용자 요청. 제공 리소스 아님 — 직접 만든 곡(`output/tools/sfx/make_bgm_camp.pl` → `Audio/BGM/HF_Bgm_Gather·Build·Cook.wav`). 새로 쓴 제공 기능 없음(같은 날 추가한 `HF_BgmGather`·`HF_BgmBuild`·`HF_BgmCook` 음원의 파일만 교체, `FMClient.lua` `A.bgmVol` 곡별 음량). 상태: 적용, 실행 미검증.

- **낮·밤 곡을 통기타·휘파람 곡으로 다시 씀(2026-12-23):** 사용자 요청("브금을 동물의 숲처럼 바꿔줘", "실로폰 그만 써"). 제공 리소스 아님 — 직접 만든 곡(`output/tools/sfx/make_bgm_camp.pl` → `Audio/BGM/HF_Bgm_Day.wav` "모닥불 가는 길" 76.8초·`HF_Bgm_Night.wav` "별 헤는 밤" 54.9초). 분위기(통기타 스트럼·휘파람·아코디언·손뼉)만 참고했고 멜로디는 새로 썼으며, 실로폰·마림바·글로켄슈필·오르골 등 타건 음색은 쓰지 않는다. 새로 쓴 제공 기능 없음(기존 `HF_BgmDay`·`HF_BgmNight` 음원의 파일만 교체, 음량은 기존 `FMClient.lua` `A.bgmVol` 그대로). 프로토타입 아티팩트에 먼저 반영. 메인 화면 곡은 그대로다(작은 종·칼림바 음색). 상태: 적용(파일 교체), 에디터 임포트·실행·청취 미검증.

- **미니게임 전용 곡 제거, 낮·밤 곡만 남김(2026-12-23):** 사용자 요청("그냥 미니게임 BGM을 없애고, 낮 / 밤 BGM만 남겨줘"). 채집·건설·조리·불꽃놀이 곡(`HF_Bgm_Gather·Build·Cook·Fire.wav`)과 씬의 음원 개체 `HF_BgmGather`·`HF_BgmBuild`·`HF_BgmCook`·`HF_BgmFire`(제공 `AudioSource` 활용분)를 지웠다. `FMClient.lua` `A.music`에서 미니게임 화면일 때 전용 곡으로 넘어가던 부분을 없애, 미니게임 중에도 낮·밤 곡이 조금 작게 계속 나온다. 남은 제공 기능 활용: `AudioSource` 세 개(`HF_BgmDay`·`HF_BgmNight`·`HF_BgmMenu`)의 `volume`·`Play`. 생성 스크립트는 `make_bgm_camp.pl`(낮·밤)과 `make_bgm_menu.pl`(메인 화면)만 남기고 `make_bgm_set.pl`은 삭제. 상태: 적용(Lua 패치·씬 저장·파일 삭제), 바꾼 Lua 구간 문법 검사 통과(파일 전체 검사는 도구 실패), 실행·청취 미검증.

- **엔딩 두 곳의 전용 곡, 미니게임 중 음량 낮춤(2026-12-23):** 사용자 요청("미니게임할 때는 BGM이 조금 낮춰줘", "마쉬멜로 엔딩과 불꽃놀이 엔딩에서는 별도의 BGM을 만들어줘"). 제공 리소스 아님 — 직접 만든 곡(`output/tools/sfx/make_bgm_camp.pl` → `Audio/BGM/HF_Bgm_Mallow.wav` "마시멜로 굽는 밤" 50.5초·`HF_Bgm_Fin.wav` "불꽃 아래에서" 68.6초, 기타·휘파람·아코디언, 타건 음색 없음). 제공 기능 활용: 월드 개체 `HF_BgmMallow`·`HF_BgmFin`(`CR_Foundation/CR_Client` 아래, 에디터 MCP `create_entity`·`add_component`)에 `AudioSource`(Loop, Play On Awake 끔, Volume 0)와 곡을 연결하고, `FMClient.lua` `A.music`이 `world:Find`·`GetComponentByType(sg.AudioSource)`로 찾아 `Play`·`volume`으로 섞는다. 직접 구현: 엔딩 컷신(`V.sc.which` "mallow"·"fin")과 엔딩 크레딧 동안 해당 곡을 처음부터 틀고 끝나면 캠핑장 곡으로 돌아가는 전환, 미니게임 화면에서 음량 .55 → .4(엔딩 안의 미니게임은 .7). 재미에 기여: 첫 이웃 정착과 마지막 불꽃놀이가 평소 캠핑장과 다른 곡으로 구분된다. 상태: 적용(씬 저장·Lua 패치), 바꾼 Lua 구간 문법 검사 통과, 실행·청취 미검증.

- **HealingForest3D 캐릭터 선택·꾸미기, 펭귄 손님 변형, 멀티 겹침, 조리대 높이(2026-12-01):** 사용자 요청. 제공 리소스 활용: (1) Pspsps Cat 애셋(Suriyun, 프로젝트에 이미 가져와 있던 것 — 재미스미스 제공 실적 아님) `Chibi_Cat_00~09` 10색과 그 애셋의 액세서리 9종(등산 모자, 빨간 꽃, 빵 가방, 프라이팬, 삽, 나무 방망이, 바람개비, 말린 생선, 고기)·애니메이터 컨트롤러 `Pspsps Animations Check`(Walk, Run, IdleA, MakeA, Hi 상태). (2) 재미스미스 AssetBox "Penguin Character"(`assetbox.import_asset`, 호출은 응답 시간 초과·실행 기록 `TimedOut`이었지만 `Assets/Vulcanus/MyAssets/Penguin_Character.prefab` 등 파일은 생김 — 20번 R-02와 같은 증상)와 그 Override 컨트롤러(`isRun` Bool). (3) 재미스미스 Lua API: `Animator:Play`·`SetBool`(문서 확인), `WorldObject:GetComponentByType(typeof(sg.Animator))`, `GameEntity:Find`(자식 Entity만 찾음 — 뼈를 Entity로 만들어 해결), `DataStoreService:GetDataStore`·`GetAsync`·`SetAsync`(플레이어별 모습 저장; 에디터 Test Play에서 실제 저장은 미확인). 직접 구현: `output/tools/models/make_character_prefabs.ps1`(고양이 10종: 원본 복사 + 뿌리 WorldObject + 컨트롤러 + 소켓까지의 뼈 Entity + 액세서리 자식 Entity `acc_<id>`; 펭귄 8종: 캐릭터 뿌리·Rigidbody·Collider·피규어 행동 제거, 색조 재질 `HF3D_guest_<n>.mat`, 일부에 모자), 프리팹 `Models/Characters/HF3D_chibi_00~09`, `HF3D_guest_0~7`(Scene `HF3D_Sources`에 `gameframework.instantiate_prefab`, `scene.save`), `FMView3D.lua`(복제본마다 Animator 상태·Bool·액세서리 켜고 끄기), `FMClient.lua`(`A.LOOK`, 메인 화면 세 번째 단어 Customize와 꾸미기 창 `A.drawWardrobe`, 처음 실행이면 모드보다 꾸미기 먼저, 걷는 방향으로 돌기, 상태별 애니메이션, 친구 고양이를 내 고양이 옆으로 비켜 그리기 `A.sepOf`, 손님 8변형, 조리대 높이 .42), `FMServer.lua`(`Look` 호출, `LOOKS`, 동료 목록에 `look`, DataStore 저장·불러오기). UI 구상: Higgsfield Nano Banana Pro 그림 1장(외부 도구, `output/art/charcreate/`). 상태: 적용, 일부 실행 검증. 검증: luac 3파일 통과, `hf3d_look.ps1 -Marker FM_Demo_ward`(에러 0, `output/screens/ward_*.png`): 꾸미기 창과 Pspsps 고양이 애니메이션, 액세서리 켜짐(등산 모자·빨간 꽃·프라이팬). 미확인: 캠핑장 안의 펭귄 손님 모습·크기, Multi 2인 실제 접속에서 친구 모습과 비켜 그리기, 낮춘 조리대 모습, 처음 실행 흐름, DataStore 실제 저장, 미니게임 안의 모습 연동(아직 2D 그림), 모바일 성능(고양이 2,056 꼭짓점·뼈 애니메이션).

- **HealingForest3D 캐릭터 화면(구상대로)·표정·Tripo 장비 10종·바비큐 그릴·펭귄 염색 변형(2026-12-01, 2차):** 사용자 요청("이 구상대로 캐릭터 화면", "탭 전체·표정·모자·안경·옷·가방·도구, 잠금 없음", "애셋 표정도 고르게", "필요한 모델링 제작, 조리대 대신 바비큐 그릴, 원본 이미지와 3D는 Tripo"). 제공 리소스 활용: Pspsps 표정 재질 `M_Chibi_Emo_03·04·06·08·11·13·14·15·20·22`(Suriyun 애셋, 재미스미스 제공 아님)를 프리팹 표정 조각으로, 펭귄 재질의 염색 색(`_Dyeing_Color_R/G`)을 손님 8변형에, 기존 캠핑장 통나무 테이블 모델을 눌러 납작한 무대로 재사용. 외부 에셋(재미스미스 제공 아님): Tripo Nano Banana 그림 21장(장비 10, 그릴 1, 아이콘용 10 — `output/art/char_acc/`), Tripo H3.1 모델 11개(`output/art/models_char/*.glb` → `models.csv` → `Models/Camp3D/<id>/HF3D_<id>.prefab`, 재질 광택 끔), Higgsfield 화면 구상 1장. 크레딧: Tripo 약 540(980 → 440), Higgsfield 2. 직접 구현: `make_character_prefabs.ps1`(표정 조각, `char_acc.csv`의 몸 기준 위치를 뼈 소켓 기준으로 바꾸는 휴식 자세 계산, 이름 해시로 고정한 id — 순번 id는 Scene 인스턴스와 어긋나 "Prefab mismatch"가 났다), `output/tools/sprites/char_atlas.ps1`(배경 지우기·아이콘 아틀라스 `UI/FixedMap/fm_char.png`, `TexChar` 노출 변수), `FMClient.lua`(`A.LOOK` 7칸 형식 `c|face|hat|glasses|cloth|bag|tool`, 구상대로 그린 캐릭터 화면, 랜덤, 처음 방문이면 모드보다 먼저, 그릴 `A.COUNTER`, 시험 표시 `FM_Demo_guests`), `FMView3D.lua`(`M.ACC`에 장비 10·표정 10, 표정은 `face_XX` 이름), `FMServer.lua`(새 형식 검사). 상태: 적용, 에디터 실행 검증. 검증: luac 3파일 통과, `hf3d_look.ps1` 캡처(에러 0) — 캐릭터 화면 탭·아이콘·표정·쪽 넘김·털색·랜덤(`output/screens/cc_*.png`), 고양이에 밀짚모자·셰프 모자·털모자·안경 3종·스카프·조끼·앞치마·배낭이 붙어 보임, 캠핑장 그릴과 고양이(`camp_*.png`), Single 투어에서 펭귄 손님 착석·서빙(`tour_*.png`), 펭귄 8색(`guests_1.png`), 새 실행에서 서버가 저장된 모습을 돌려줌(로그 `LOOK from server`). 미확인: 처음 방문 흐름(저장된 모습이 있어 이번엔 안 열림), DataStore 저장 경로(서버 `LOOK loaded` 로그 미관측), 조끼·앞치마가 움직일 때 몸에 파고드는 정도, 미니게임 안의 모습 연동, 실제 Multi 2인, 모바일 성능.

- **HealingForest3D 캐릭터 수정(2026-12-01, 3차):** 사용자 지적("텍스처가 이상해, 캐릭터가 중심에 없어, 안경이 접혀 있어, 빨간 꽃이 아니라 빨간 안경, 앞치마·조끼·스카프 위치"). 원인과 수정: (1) 표정 조각의 "보이지 않는 얼굴" 재질이 셰이더가 색의 알파를 무시해 얼굴 그림을 몸 UV로 덮어 그렸다 → 완전히 투명한 4×4 그림 `Models/Characters/HF3D_face_none.png`를 넣었다. (2) Pspsps `GrassA_Red`는 빨간 안경이다 → id `glasses_red`, 안경 탭 "빨간 안경", 아이콘은 Tripo 그림. (3) 안경 3종을 다리가 펴진 모습으로 Tripo 그림·모델 다시 생성(그림 4장 40, 모델 3개 90 크레딧; 접힌 모델은 `output/art/models_char/folded/`). (4) 몸 장비는 휴식 자세 계산보다 애니메이션 중 몸 뼈가 낮아 약 0.3 올리고, 앞치마는 앞으로·크게 — 메시 단면(`Chibi_Cat.fbx` 높이별 너비: 몸 y .08~.72, 앞 z .22, 뒤 -.25; 머리 y .78~1.70, 얼굴 앞 z .47)과 시험 표시 `FM_Demo_fit`(아이템 하나씩 앞·옆 캡처, 화면에 이름) 캡처로 맞췄다. (5) 무대와 카메라 초점을 옮겨 고양이를 무대 중앙·왼쪽 영역 가운데에. 검증: `fit_*.png`·`fitf_*.png`(에러 0) — 모자 4종·안경 4종·스카프·조끼·앞치마·배낭이 앞·옆에서 맞는 위치, 얼룩 사라짐. 미확인: 걷기·작업 애니메이션 중 장비가 몸에 파고드는 정도, 캠핑장 안 크기에서의 모습, 미니게임 모습 연동.

- **HealingForest3D 장비 위치를 애셋 원본 기준으로(2026-12-01, 4차):** 사용자 요청("기준을 원래 있던 모델링(등산모자, 빨간안경, 앞치마)을 기준으로"). 알게 된 것: Pspsps 장비는 고양이 모델 공간에 그대로 만들어져 있다 — `GrassA_Red.fbx`(빨간 안경)는 메시 노드가 머리 소켓 높이만큼 내려가 있어(lclTrans y −88.149 cm) 렌더 위치가 모델 공간 y 1.115~1.428, z 0.285~0.476(눈높이), 너비 0.735; `Hiking_hat_A`는 소켓 높이(0.844)의 뿌리 관절에 스킨된 메시로 챙이 약 1.45, 정수리 1.835. 그래서 새 모자는 등산 모자 챙 높이에, 새 안경은 빨간 안경의 중심(1.27)·앞면(z 0.48)·너비(0.86~0.9)에, 조끼는 앞치마 몸통 범위에 맞춰 너비 0.72로 줄였다(`char_acc.csv`, `models.csv`). 시험 표시 `FM_Demo_fit`이 이제 새 장비를 기준 원본과 겹쳐 앞·옆·걷기로 보여 준다(`V.fitAcc`). 검증: `fit_*.png`(에러 0) — 밀짚모자가 등산 모자를 덮음, 셰프 모자·털모자 높이 일치(등산 모자의 넓은 챙만 보임), 안경 3종이 빨간 안경과 겹쳐 걷는 중에도 얼굴에, 조끼·스카프·배낭이 앞치마와 함께 몸에. 미확인: 작업(MakeA)·뛰기 애니메이션 중 모습, 캠핑장 안 크기.

- **메인 화면 새 게임·이어하기·같이하기와 캠핑장 저장(2026-12-02):** 사용자 요청. 제공 기능 활용: (1) **DataStoreService / DataStore**(`GetDataStore("hf_camp_v1")`, `GetAsync`, `SetAsync`; 문서 `zammy-docs://api/01-editor/06-api-reference/DataType/DataStore.md`와 Method/GetAsync·SetAsync) — 플레이어 계정(`Player.userId`)마다 캠핑장 하나를 저장한다. 값이 scalar뿐이고 여러 Key를 한 번에 쓰는 방법이 없어, 상태 json을 조각(`c_<uid>_<slot>_<i>`)으로 나눠 쓰지 않는 쪽 slot에 먼저 쓰고 머리 Key(`c_<uid>` = `2|slot|조각 수|바이트|합`)를 마지막에 바꾼다(중간에 끊겨도 이전 저장이 남는다). 콜백의 code 1과 돌려받은 값이 보낸 값과 같은지를 함께 확인하고, "Key 없음"은 15번 문서에서 실행으로 확인한 코드(110703·110704)만 인정한다. (2) **PlayerService.OnPlayerLeave**(문서 `…/Service/PlayerService/Event/OnPlayerLeave.md`) — 방 주인이 게임을 나가면 방을 저장하고 닫아 친구를 메인 화면으로 보낸다. (3) 기존 `CallServer`/`CallOwner` 왕복(`Enter` 명령의 답에 `need`, 닫힌 방의 `closed`). 직접 구현: 저장 조각·검사, 혼자↔둘이 규칙 전환(`FMRules` Convert/Restore), 방 주인 판정과 대기, 메인 화면 글자 4개와 알림 창(`FMClient` `A.drawAsk`). 재미에 기여: 캠핑장이 접속 사이에 이어지고, 친구를 내 캠핑장으로 불러 함께 키운 결과가 내 것으로 남는다. 적용 위치: `Scripts/Restaurant/FMServer.lua`·`FMRules.lua`·`FMClient.lua`, 테스트 `Tests/Gameplay/FMServerTests.lua`·`FMRulesV2Tests.lua`. 상태: 적용. 실행 검증 — DataStore 저장·다른 실행에서 복원: 에디터 Play 2회로 확인(로그 `CAMP saved 250705589 bytes=870 pieces=1`, 다음 실행 `CAMP load 250705589 ok bytes=870 day=1`, `room entered single:1 … how=continue saved=true`; 캡처 `output/screens/mm_*.png`). OnPlayerLeave: 구독만 확인(`leave event=true`), 실제 발생은 미검증(2인 실행 필요). 같이하기 2인 흐름: 격리 테스트만, 실행 미검증.

- **꾸미기 글자 제거·새 게임에서 캐릭터 꾸미기·캐릭터를 캠핑장과 함께 저장(2026-12-02, 2차):** 사용자 요청. 새로 쓴 제공 기능 없음 — 같은 날 적용한 DataStore 활용의 확장이다: 캠핑장 저장 글에 방 주인의 캐릭터(`look`)를 넣고, 캐릭터 전용 Key는 접속 번호(`Player.id`) 대신 계정(`Player.userId`)으로 적는다. 직접 구현: 새 게임의 "묻기 → 캐릭터 화면 → 시작" 순서(`Enter`의 `ask`, 답 `need = "look"`), 같이하기에서 캐릭터 없는 사람만 먼저 꾸미게 하는 서버 판정(`FMServer` `adoptLook`), 캐릭터 화면의 이어가기 버튼(`FMClient` `V.wardGo`). 사용하지 않게 된 것: 메인 화면 넷째 글자용 보이지 않는 버튼 `FM_Hover4`(Scene에 남아 있고 꺼 둔다). 상태: 적용. 실행 검증 — 새 게임 흐름과 캐릭터 포함 저장: 에디터 Play 1회(`CAMP saved … bytes=804`, 캡처 `output/screens/mm2_*.png`). 같이하기의 캐릭터 판정: 격리 테스트만, 실행 미검증.

- **치트를 실제 게임의 허용 계정에게만(2026-12-02):** 사용자 요청. 제공 기능 활용: `PlatformService.isEditor`(문서 `zammy-docs://api/01-editor/06-api-reference/Service/PlatformService/Property/isEditor.md` — "현재 실행 프로세스의 분류", 서버가 읽으면 서버 프로세스의 값)를 서버에서도 읽어 에디터 실행이면 누구에게나 치트를 허용하고, 실제 게임에서는 `Player.userId`가 `FMServer` `CHEAT_USERS`에 있는 계정만 허용한다. 직접 구현: 계정 목록, 서버의 치트 명령 거절, 화면 정보의 `adm` 표시와 그에 따른 버튼 표시(`FMClient` `A.cheatsShown`). 상태: 적용. 실행 검증 — 에디터에서 치트 창 열림 확인(`output/screens/mm3_cheat_sheet.png`). 서버가 에디터에서 `isEditor`를 true로 읽는지는 따로 관측하지 못했다(이번 실행 계정이 목록에 있어 그 판정까지 가지 않았다). 실제 게임에서의 표시·거절: 격리 테스트만, 실행 미검증.

- **치트 허용 계정을 데이터 테이블로(2026-12-02):** 사용자 요청. 제공 기능 활용: **데이터테이블 설정 + DataTableService**(문서 `zammy-docs://api/01-editor/06-api-reference/DataType/DataTableSheet.md`: `GetSheet(key)` → `found, sheet`, `sheet:GetIdList()`; CSV는 첫 줄 필드 이름, 둘째 줄 타입). 표 Key `CheatUsers`, 파일 `Assets/Vulcanus/MyAssets/HealingForest/Gameplay/Tables/CheatUsers.csv`(ID = 계정 번호, Name, Note), 등록은 Editor MCP `gameframework.edit_data_table_settings`(add)로 하고 `get_data_table_settings`로 다시 읽어 확인했다. CSV 파일 자체는 MCP에 만드는 도구가 없어 직접 써서 에디터가 가져오게 했다. 직접 구현: 서버가 ID 목록을 읽어 허용 계정으로 쓰는 부분(`FMServer` `cheatUsers`). 문서의 예제는 Client였는데 **서버에서도 읽힌다**는 것을 실행으로 확인했다. 재미·제작에 기여: 코드를 고치지 않고 표에서 테스트 권한을 관리한다. 상태: 적용, 에디터 실행 검증(로그 `[FM] cheats: table CheatUsers accounts=1`). 게시본 미검증.

- **고양이 둘러보기 Idle·멈추면 카메라 보기(2026-12-02):** 사용자 요청. 제공 기능 활용: `Animator` 컴포넌트의 Lua `SetBool`(기존 펭귄 `isRun`과 같은 경로, `FMView3D` `animate`)로 새 층을 켜고 끈다. 직접 만든 것(재미스미스·Pspsps 제공 아님): 동작 클립 `HF3D_LookAround.anim`(손으로 쓴 휴머노이드 근육 곡선), 머리 마스크 `HF3D_HeadMask.mask`, 컨트롤러 `HF3D_Cat.controller`(Pspsps Cat 애셋의 "Pspsps Animations Check" 복사본에 층 추가 — 원본 애셋은 고치지 않았다), 생성기 `make_cat_look_anim.pl`. Editor MCP에는 애니메이션 클립·컨트롤러를 만드는 도구가 없어 파일을 직접 썼다(20번 C절에 기록). 재미에 기여: 서 있는 캐릭터가 화면을 보고 살아 있는 듯 주변을 살핀다. 적용 위치: `Models/Characters/HF3D_chibi_00~09.prefab`의 Animator, `FMClient.lua` `walker`. 상태: 적용, 에디터 실행 검증(캡처 `output/screens/look_sheet.png`).

- **환경설정 창(배경음·효과음 음량, 계정 아이디)(2026-12-02):** 사용자 요청. 제공 기능 활용: `AudioSource.volume`(기존 배경음·효과음 음원에 음량 배수), `PlayerService.localPlayer`의 `Player.userId`(문서 `…/Entity/Player/Property/userId.md` — tostring으로 표시)로 계정 아이디를 클라이언트 화면에 보여 준다. 직접 구현: 설정 창과 음량 단계(`FMClient` `A.settingsSheet`). 재미·운영에 기여: 소리를 끄기만 하던 것을 종류별로 조절하고, 테스트 권한을 줄 계정 번호를 본인이 화면에서 읽어 알려 줄 수 있다. 상태: 적용, 에디터 실행 검증(창과 아이디 표시, `output/screens/set_2.png`); 음량 변화는 청취 미검증.

- **밸런스 전체를 종류별 데이터 테이블로(2026-12-02):** 사용자 요청("재미스미스 게임의 밸런스 전체를 테이블로 제어할 수 있도록 · 종류에 따라 나뉘는 게 좋을 것 같아 · Bal 빼고 각 테이블 이름에 맞게"). 제공 기능 활용: **데이터테이블 설정 + DataTableService**(문서 `zammy-docs://api/01-editor/06-api-reference/DataType/DataTableSheet.md`: `GetSheet(key)` → `found, sheet`, `sheet:GetIdList()`, `sheet:GetRecord(id)` → `ok, row`; CSV 첫 줄 필드 이름, 둘째 줄 타입, 실행 중 시트는 캐시됨). 표 8개(`Assets/Vulcanus/MyAssets/HealingForest/Gameplay/Tables/`): `Recipes`(요리 가격·별 등급·재료 수), `Stars`(별 승급 조건), `Gathering`(지점·건물 하루 횟수, 수확량, 가이드 최소량), `Tools`(도구·톱 가격과 사용 횟수), `Buildings`(해금 평점·자재·가격·최대 수), `Decor`(가격·해금 평점·분위기), `Peddler`(행상 상품 가격·수량·해금 평점), `General`(영업·팁·평점·채집·건설·행상·가이드의 한 개짜리 수치 68개, 열 `Value`는 소수 때문에 String). 등록은 Editor MCP `gameframework.edit_data_table_settings`(add) 8회, 응답의 목록과 `Project.DataTable.asset`으로 확인. 직접 구현: 서버가 시트를 일반 Lua 표로 복사해 규칙에 넘기는 부분(`FMServer` `readTables`·`ready`)과, 규칙이 기본 수치 위에 표를 덮어쓰는 부분(`FMRules.Create(random, tables)`의 "balance tables" 블록 — 모르는 행·빈 칸·숫자가 아닌 값·범위 밖 값은 기본값 유지 후 `TableNotes`로 로그). 계산식 안에 박혀 있던 수치(품질별 평점·팁 단계, 모닥불 팁, 빠른 서빙, 무대·초대장, 한 번에 잡는 최대 수, 도구별 사용 횟수)도 표로 꺼냈고, 숫자가 들어간 효과·상품 문구는 수치에서 만들어지게 했다. 표로 바꾸지 않은 것: 좌표·배치·가이드 문구·모델, 미니게임 판정 수치(클라이언트 `FMClient`의 STEPS — 후속). 표는 있는 항목의 수치만 바꾼다(새 요리·건물 행 추가는 코드 필요). 검증: 격리 Lua 5.3 실행 `run_fm_tests` 23, `run_fm_v2_tests` 33(표 적용·거절 2건 추가), `run_fm_server_tests` 11(서버가 표를 읽어 캠프에 반영 1건 추가) 통과; 만든 CSV 8개를 그대로 넣었을 때 설정 전체가 기본값과 같음(타입 포함)을 임시 비교 테스트로 확인. **에디터 실행 관측(2026-12-02, Test Play):** 서버 로그 `[FM] tables: read Recipes=5 Stars=4 Gathering=7 Tools=6 Buildings=20 Decor=22 Peddler=14 General=68`, 거절 값 없음. 미확인: 표 수치를 바꾼 뒤의 실제 플레이, 빌드·모바일에서의 표 읽기, `lua.check_syntax`(이날 경로 검사가 건드리지 않은 파일에서도 실패해 통과 기록 없음).

- **미니게임 난이도 수치도 데이터 테이블로(2026-12-02, 위 항목에 이어서):** 사용자 승인("네, 진행"). 표 `Minigame`(`Gameplay/Tables/Minigame.csv`, 104행, `gameframework.edit_data_table_settings` add로 등록): 행 ID `<단계>.<항목>` 81개(예: `spear.speed`, `herb.life`, `chop.zone` — `FMClient` `STEPS`의 횟수·시간·빠르기·판정 폭)와 `star.<이름>` 23개(별 등급이 오를 때 종류별로 어려워지는 정도, `FMClient` `P.lv`), 값은 `Value` 열. 흐름: 서버가 시트를 읽어(`FMServer` `readTables`) 규칙에 넘기고, 규칙은 숫자만 걸러 `Config.mini`로 그대로 전달(`FMRules`), 클라이언트가 Config를 받을 때 아는 항목만 덮어쓴다(`FMClient` `P.useMini` — 모르는 행·0 이하·정수가 아닌 횟수·범위 밖 별 계수는 거절하고 로그). `P.tune` 안의 별 등급 계수 리터럴을 `P.lv`로 꺼냈다. 표로 바꾸지 않은 것: 각 미니게임 안의 채점식(완벽·좋아요 기준 등), 배치·그림·문구. 검증: 격리 Lua 5.3 실행 `run_fm_tests` 23, `run_fm_v2_tests` 33, `run_fm_server_tests` 11 통과, CSV 9개 적용 시 설정이 기본값과 같고 `Config.mini` 104개임을 임시 비교 테스트로 확인, `FMClient.lua`는 격리 실행기에서 컴파일됨(실행은 엔진 API가 없어 원본과 같은 자리에서 멈춤). **에디터 실행 관측(Test Play):** 서버 `[FM] tables: read … General=68 Minigame=104`, 클라이언트 `[FM] tables: Minigame values=104`(거절 없음). 미확인: 수치를 바꾼 뒤의 실제 미니게임 플레이, 2인 협동에서 두 클라이언트의 수치 일치(같은 Config를 받으므로 같아야 하나 실행 확인은 안 함), 빌드·모바일.

- **하루 매출 랭킹(2026-12-02):** 사용자 요청. 제공 기능 활용: **LeaderboardService** — 서버 `SetData(playerId, {점수}, callback)`, 클라이언트 `GetInfo`·`GetData(0, 1, 5, callback)`(문서 `zammy-docs://api/01-editor/06-api-reference/Service/LeaderboardService/Method/SetData.md`·`GetInfo.md`·`GetData.md`, `zammy-docs://guide/01-editor/05-tutorials/09-leaderboard.md`). 활용 아이디어: 협동은 그대로 두고 캠핑장마다의 하루 최고 매출만 견준다. 직접 구현: `FMServer.lua` `submitRank`(정산 한 번에 한 번, 방 주인만, 치트 캠핑장 제외), `FMClient.lua` `A.rankAsk`·`A.rankTick`·`A.rankSheet`(제공 LeaderboardUI 대신 게임의 창 모양으로 직접 그림). 상태: 적용, 실행 미검증. 검증: 서버 테스트 12건, 규칙 23 + 33건 통과, 랭킹 창 격리 실행. 미확인: 에디터 문법 검사(응답 시간 초과), Play, 실제 랭킹(에디터 Leaderboard 설정이 아직 꺼져 있음).

- **하루 매출 랭킹 확인(2026-12-02, 위 항목에 이어서):** 사용자가 Leaderboard를 켬(`_useLeaderboard` 1, leaderboardId 생김). 설정 파일에는 title·description·scoreName이 비어 있고 scoreType 0, updateType 2, orderType 0, `publishedLeaderboardId`가 비어 있다(숫자가 뜻하는 선택지는 미확인). 에디터 Play: 메인 화면까지 실행, Console Error 0건. 미확인: 순위 조회·제출.

- **하루 매출 랭킹 설정(2026-12-02, 위 항목에 이어서):** 사용자가 에디터 화면에서 Number·Update·Highest를 확인함(저장 값 scoreType 1, updateType 2, orderType 0). Title·Description·Main Score Name 저장을 파일로 확인함. 미확인: 플랫폼 반영(`publishedLeaderboardId` 비어 있음), 순위 조회·제출.

- **메인 화면 랭킹 버튼(2026-12-02):** 사용자 요청. 제공 기능 활용: 같은 날 적용한 LeaderboardService 조회를 메인 화면에서도 연다(새 API 없음). 직접 구현: `FMClient.lua` `A.drawMenu`(버튼, `V.rankMenu`), `A.rankSheet`. 상태: 적용, 부분 확인(에디터 Play에서 메인 화면까지 오류 0건). 미확인: 버튼을 실제로 누르기, 실제 순위 조회·제출.

- **메인 화면 랭킹 별 버튼(2026-12-02):** 사용자 요청. 새로 쓴 제공 기능 없음(기존 LeaderboardService 조회를 여는 버튼의 모양과 위치만 바꿈). 직접 구현: `FMClient.lua` `A.drawMenu`. 상태: 적용, 부분 확인(에디터 Play에서 메인 화면까지 오류 0건).

- **보석 상점(2026-12-02):** 사용자 요청. 제공 기능 활용: **InGameProductsService**(클라이언트 GetProducts·PurchaseProduct, 서버 RegisterPurchasedCallback·GetPurchaseHistory), DataTable `Products`, 제공 에셋 Pspsps `Butterfly_A`·`Flower_A`·`Mushroom_A`를 고양이 머리 장식으로 재사용, 플랫폼 구매 확인 창. 직접 구현: `FMServer.lua` `shop`·`ShopCheck`, `FMRules.lua` gem 장식, `FMClient.lua` `A.gemSheet`·옷장 아이콘, `FMView3D.lua` ACC, `char_acc.csv`·`make_character_prefabs.ps1`(크기 열). 캠핑장 장식 3종은 프로젝트의 기존 Camp3D 모델이다. 상태: 적용, 부분 확인(격리 테스트, 에디터 Play에서 표 6행 읽기와 구매 콜백 등록, 오류 0건). 미확인: 상품 등록, 실제 구매와 구매 이력, 장식 모습. 등록용 그림 6장·이름·설명은 `output/art/products/`(제공 모델로 직접 렌더). 머리 속에 묻혀 있던 고양이 장식 3종의 위치를 바로잡음(Unity 임포트 확인, 게임 화면 미확인).

- **평점 별 그림 교체(2026-12-02):** 사용자 요청(참고 그림의 통통하고 윤기 나는 별). 새로 쓴 제공 기능 없음(기존 RawImage `uvRect` 아틀라스 그리기 그대로). 직접 구현: 자체 제작 별 그림 2장(받은 별 `gstar`, 아직 못 받은 별 `gstar0`, `output/tools/sprites/fm_atlas.ps1`의 `GlossStar`로 그림)을 `UI/FixedMap/fm_s1.png`의 빈자리 (996, 4)·(1260, 4)에 256 px로 붙였다. `FMClient.lua` R 표에 두 칸 추가, `G.stars`(HUD 평점, 미니게임 결과 별)·창의 별 줄·메인 화면 랭킹 별을 흰 마스크 `star` 대신 이 그림으로 그린다. 외부 에셋 아님, 제공 리소스 아님. 프로토타입 `output/prototype/camp3d_game.html`의 HUD 별도 같은 모양. 상태: 적용, 부분 확인(바뀐 Lua 구문 검사 통과). 미확인: 게임 화면에서의 모습(에디터 Play 미실행), 전체 파일 `lua.check_syntax`(도구가 시간 초과로 실패). 주의: 아틀라스를 통째로 다시 구우면 이 두 그림이 빠진다(스크립트 주석 참고).

- **보석 그림 교체, 보석 상점·매출 랭킹 버튼 축소(2026-12-02):** 사용자 요청(참고 이미지의 다이아몬드 모양, 기존 그림체 유지). 새로 쓴 제공 기능 없음(기존 RawImage 아틀라스 그리기). 직접 구현: 자체 제작 그림 `gem`(`output/tools/sprites/gem_icon.ps1`이 `UI/FixedMap/fm_s1.png`의 (1540, 4)에 256 px로 그림), `FMClient.lua` R 표와 `A.drawMenu`. 외부 에셋·제공 리소스 아님. 상태: 적용, 부분 확인(fm_s1.png의 다른 픽셀 변화 0, 바뀐 Lua 구문 검사 통과, Unity 가져오기). 미확인: 게임 화면 모습, 전체 파일 `lua.check_syntax`(도구 실패). 주의: 아틀라스를 다시 구우면 이 그림도 빠진다. 같은 날 두 버튼을 약 16% 더 줄였다(사용자 요청, 바뀐 Lua 구문 검사 통과, 게임 화면 미확인).

- **기본 채팅창(2026-12-02):** 사용자 요청. 제공 기능 활용: 프로젝트 설정 Chat, **ChatService** `SetChatUIVisible`. 직접 구현: `FMClient.lua` `A.chatShown`·`A.chat`(캠핑장의 낮·밤 화면에서만 보이고, 메인 화면·캐릭터 화면·미니게임·엔딩에서는 숨김). 상태: **제거(2026-12-02)**. 사용자가 채팅을 비활성화해 Chat 설정을 끄고 `A.chatShown`·`A.chat`을 삭제함(대체 방식 없음). 실행 검증은 하지 않았음. **다시 적용(2026-12-02)**: 사용자 요청으로 Chat 설정을 켜고, 처음에는 이어하기에서만, 이어진 요청으로 **같이하기의 낮·밤 화면에서만** 보이게 함(`FMClient.lua` `A.chatShown`·`A.chat`). 검증: 서버 테스트와 `FMClient.lua` 컴파일 통과. 미확인: 실제 표시·숨김, 메시지 전달, 휴대폰에서의 위치.

- **환경설정·개인 기록 저장(2026-12-02):** 사용자 요청. 제공 기능 활용: **DataStoreService / DataStore**(`GetDataStore("hf_player_v1")`, `GetAsync`, `SetAsync`; 문서 `zammy-docs://api/01-editor/06-api-reference/DataType/DataStore.md`). 계정마다 Key 두 개: `set_<uid>`(배경음·효과음 크기), `rec_<uid>`(하루 최고 매출·서빙 수·가장 오래 운영한 날·최다 별·엔딩을 본 캠핑장 수). 직접 구현: `FMServer.lua` `rec`·`Prefs`·`Record`, 캠핑장 저장에 넣는 `S.campId`(같은 캠핑장을 두 번 세지 않음), `FMClient.lua` `A.setTake`·`A.setSend`·`A.recordSheet`(환경설정의 "내 기록 보기"). 기록을 읽지 못하면 덮어쓰지 않고, 치트를 쓴 캠핑장은 기록하지 않으며, 같이하기는 방 주인의 기록에만 쌓인다. 상태: 적용. 검증: 가짜 저장소로 서버 테스트 16개 통과(새 테스트 2개 포함), `FMClient.lua` 컴파일 통과. 미확인: 에디터 Play, 실제 DataStore 저장·복원, 화면 모양, 휴대폰.

- **환경설정의 메인 화면으로 돌아가기(2026-12-02):** 사용자 요청. 새로 쓴 제공 기능 없음(기존 `Leave` 명령 재사용). 직접 구현: `FMClient.lua` `A.leaveSheet`·`A.settingsSheet`. 낮에만 되고 누르면 한 번 더 묻는다. 상태: 적용, 실행 미검증(컴파일 통과).

- 2026-12-02 같이하기 알림 위치(FMClient `A.toastLow`): 재미스미스 기본 채팅창(화면 아래 가운데)이 보이는 동안 게임 알림을 채팅창 아래, 재료 칸과 레시피 버튼 사이에 그린다. 긴 글은 글자를 줄이거나 두 줄로 나눈다. 컴파일 확인, Test Play 미확인.

- 2026-12-02 추가: 혼자 하는 게임(새 게임·이어하기)의 낮·밤에도 알림을 같은 위치에 그린다(`A.campShown`). 컴파일 확인, Test Play 미확인.

- 2026-12-02 보석 상점 상품 번호: 사용자가 등록한 In-Game Products 6개의 Product ID를 `Products.csv`의 ProductId 칸에 넣었다. 실제 조회·구매 미확인.

- 2026-12-02 채팅 아이콘 버튼: 기본 채팅창(ChatService `SetChatUIVisible`)을 같이하기 화면 위쪽 말풍선 버튼을 누를 때만 열고 닫는다(처음에는 닫힘, 방을 나가면 닫힘). 말풍선은 직접 그린 도형. 컴파일 확인, Test Play 미확인.

- 2026-12-02 채팅 버튼 그림: 자체 제작한 고양이 귀 말풍선(`output/tools/sprites/hud_icons.ps1`)을 `UI/FixedMap/fm_s1.png`의 빈자리 (996, 268)에 256 px로 그리고 둥근 버튼에 얹었다. 제공 리소스·외부 에셋 아님. fm_s1.png의 다른 픽셀 변화 없음, 컴파일 확인, 게임 화면 미확인. 아틀라스를 다시 구우면 스크립트를 다시 실행한다.

- 2026-12-02 채팅 버튼 그림 교체: 사용자가 준 그림을 참고해 파란 원 안의 흰 말풍선으로 `hud_icons.ps1`에서 다시 그렸다(자체 제작, 같은 자리). 열림 표시는 노란 테두리. 컴파일 확인, 게임 화면 미확인.

- 2026-12-02 설정·치트 버튼 그림: 채팅과 같은 느낌의 둥근 아이콘(초록 톱니, 보라 번개)을 `hud_icons.ps1`로 `fm_s1.png`의 (1260, 268)·(1540, 268)에 그렸다(자체 제작). 컴파일 확인, 게임 화면 미확인.

- 2026-12-02 보석 상점의 보유 보석 표시: InGameProductsService `LoadShop`·`CloseShop`(문서 `zammy-docs://api/01-editor/06-api-reference/Service/InGameProductsService/Method/LoadShop.md`)로 재미스미스 기본 재화 표시를 상점이 열린 동안 오른쪽 위에 띄운다. 구매 뒤 다시 부른다. 직접 구현: `FMClient.lua` `A.purse`. 컴파일 확인, 게임 화면 미확인.

- 2026-12-02 레시피 버튼 그림: 같은 느낌의 주황 책 아이콘을 `hud_icons.ps1`로 `fm_s1.png`의 (996, 536)에 그렸다(자체 제작). 컴파일 확인, 게임 화면 미확인.

- 2026-12-02 보석 상점 전체 화면: 기본 재화 표시(LoadShop)가 상점 창 위쪽 띠 안에 들어오도록 창을 화면 전체로 키웠다. 출시 전에만 나오는 기본 안내 문구(Guide_Text)는 끄는 API가 없어 같은 색(#befbff) 띠로 가렸다. 컴파일 확인, 게임 화면 미확인.

- 2026-12-02 보석 상점 전체 화면 취소: 창을 보통 크기로 되돌려 화면 오른쪽 위에 두고, 창 위쪽의 어두운 띠에 기본 재화 표시가 들어오게 했다. 안내 문구는 가리지 않는다. 컴파일 확인, 게임 화면 미확인.

- 2026-12-02 기능 켜기·끄기 표: 데이터테이블 `Features`(`Gameplay/Tables/Features.csv`)를 설정에 등록하고 클라이언트가 DataTableService `GetSheet`·`GetIdList`·`GetRecord`로 읽는다(`FMClient.lua` `A.feat`). On이 0이면 그 기능의 버튼을 숨긴다. 보석 상점 창은 가운데 보통 창으로 되돌리고 재화는 기본 표시(오른쪽 위)를 쓴다. 컴파일 확인, 실행 미확인.

- 2026-12-07 이웃 구역과 환영잔치(나무 베기 제거): 숲을 톱으로 한 그루씩 베던 기능(개간 톱 3종, 끌어서 치우기, `BuySaw`·`Clear`)을 없애고, 숲을 이웃 구역 4곳(남쪽 들머리·서쪽 앞숲·남서 숲·서쪽 깊은 숲)으로 나눴다. 낮에 목공소의 환영잔치로 이웃 한 명을 정하면(최고 평점과 G) 그날 밤 영업을 마친 다음 날 이웃이 정착하면서 그 구역의 나무가 모두 사라지고 집이 한 채 자동으로 선다. **제공 원본:** AssetBox `Store`(1f90b286…, Prop_Architecture, managed=false 사본 — `Environment/Props/Store.prefab`·`.fbx`·`.mat`, 텍스처 `Textures/Models/Store.png`)를 이웃의 집으로 쓴다. 가게 건물을 0.42배로 줄여 집으로 세우는 활용이며, Scene `KawaiiIsland_v3`의 `HF3D_World/HF3D_Sources/Store`에 원본 하나를 두고(MeshCollider는 뗌) 실행 중에는 `World:Instantiate`로 구역마다 복제한다. AssetBox 검색에서 house·cabin·hut·cottage·tent는 결과가 없었다. **직접 구현:** `FMRules.lua`(구역 표 `V.nb`·`V.nbHouse`, `api.NbAt`·`NbOpen`·`NbWhy`, `handlers.Party`, 날이 바뀔 때 `nbArrive`, 잠긴 구역과 집 자리 배치 거절, 예전 저장의 남은 톱 값 환급), `FMClient.lua`(환영잔치 창 `A.nbSheet`, 집 표시, 나무 베기 화면 제거). **검증:** 격리 Lua 테스트 통과(FMRulesV2Tests 33·FMRulesTests 23·서버 16·저장 43), `lua.check_syntax` 유효, 에디터 Test Play 30초 동안 콘솔 오류 0건(메뉴 화면까지). 실제 게임 안에서 잔치→정착→집 표시는 미확인(집의 크기·방향·색 포함). **미적용:** 프로토타입의 북쪽 구역 3곳은 이 게임의 땅이 캠핑장 위쪽에서 끝나 넣지 않았다(바닥 그림·먼 숲 다시 굽기 필요). 이웃 캐릭터는 없다. 구역 수치는 아직 데이터테이블로 빼지 않았다.
- 2026-12-07 북쪽 땅과 북쪽 이웃 구역 3곳: 캠핑장 위쪽에서 끝나던 땅을 북쪽으로 넓히고(땅 y -0.75까지, 만 머리 위쪽은 동쪽 곶으로 x 1.3까지), 프로토타입의 북쪽 구역 3곳(북쪽 숲·숲지기 평점 20·150 G, 북서 샘터 숲·샘지기 평점 60·400 G, 북쪽 뒷숲과 곶·등대지기 평점 75·500 G)을 넣어 이웃 구역이 7곳이 됐다. **제공 원본:** 새로 쓴 제공 리소스는 없다. 이웃의 집은 앞 항목의 AssetBox `Store`를 그대로 쓴다. **직접 구현:** `output/tools/models/bake_scene.ps1`(북쪽 땅 끝 `NORTHZ`·곶 `CAPEZ`·`CAPEX`, 캠핑장 그림 위쪽 가장자리 흐리기, 카메라가 닿는 범위)로 바닥 그림 4장(`Models/Camp3D/ground2`, z -20→-36까지), 먼 숲(`scene/HF3D_farforest`), 숲 조각(`forest/HF3D_fc_1~27`, `HF3D_ring_1~11`)을 다시 구웠다. 숲 조각이 16+10개에서 27+11개로 늘어 Scene `KawaiiIsland_v3`의 `HF3D_World` 아래에 `HF3D_fc_17`~`HF3D_fc_27`, `HF3D_ring_11`을 추가했다. `FMRules.lua`(땅 범위 `V.bounds`, 북쪽 숲 나무, 둘레 나무 목록 `V.ring`, 구역 표 `V.nb` 7곳, 저장된 캠핑장의 정착 구역 다시 비우기 `landV`), `FMClient.lua`(숲 조각 표 `FOREST`), `FMView3D.lua`(카메라 북쪽 한계). **검증:** 격리 Lua 테스트 통과(FMRulesV2Tests 33·FMRulesTests 23·서버 16·저장 43), `lua.check_syntax` 유효(4개 파일), Editor.log에서 새 조각 가져오기 확인, 에디터 Test Play 40초 동안 콘솔 오류 0건(메뉴 화면까지). 게임 안에서 북쪽 땅의 모습(바닥 이음매, 그림 위쪽 가장자리, 숲 조각 위치)과 북쪽 구역의 잔치→정착→집 표시는 미확인. **미적용:** 북쪽 땅에는 들꽃을 굽지 않았다. 만 건너편 절벽은 그대로다. 둘레 나무의 번호가 바뀌어, 톱으로 둘레 나무를 벤 예전 저장은 일부 나무가 다르게 보일 수 있다(이웃이 정착한 구역은 불러올 때 다시 비운다).
- 2026-12-09 구역 구매와 이웃 수첩(환영잔치 대기 제거): 프로토타입(아티팩트 `output/prototype/artifact_3d/index.html`)에서 확정한 내용을 옮겼다. 구역은 환영잔치를 잡고 하룻밤 기다리는 대신, 낮에 최고 평점과 돈만 맞으면 순서와 상관없이 바로 사고(먼저 열려야 하는 구역 조건 `need`와 "하루에 한 번" 제거) 그 구역에 정해진 이웃이 즉시 정착한다. 목공소의 버튼과 창 이름을 "이웃 수첩"으로 바꾸고, 오른쪽에 구역 7곳 지도, 왼쪽에 누른 구역의 조건(최고 평점·정착 비용, 채우면 체크)과 구매 버튼 하나를 둔다. 치트 "다 지은 캠핑장"은 북쪽까지 넓어진 땅 기준으로 다시 배치했다(구역마다 이웃 집, 집을 잇는 길, 깊은 숲을 도는 둘레길, 곶까지 모래길, 가장자리 벚나무). **재미스미스 제공 원본:** 새로 가져온 것은 없다. 이웃 집은 기존 AssetBox 프롭 `Store`, 길·등불·별 등·화분 등은 기존 꾸미기 종류, 벚나무·문·노점은 기존 프롭을 그대로 쓴다. 화면은 기존 UI 그리기(`G.rrs`·`G.text`·`G.button`·`G.shape`)로 그린다. **직접 구현:** `FMRules.lua`(`api.NbWhy`, `handlers.Party`가 즉시 정착, `nbArrive(S, id)`, 구역 표에서 `need` 제거, `SHOW` 배치와 `SHOW.house`), `FMClient.lua`(`A.nbSheet`·`A.nbDraw`·`NB_CELL`, 창 항목이 스스로 그리는 `draw`), `FMRulesV2Tests.lua`(9번 테스트). 명령 이름 `Party`는 그대로 두었다. **검증:** 격리 Lua 테스트 통과(FMRulesV2Tests 33·FMRulesTests 23·서버 16·FMSim 14), `lua.check_syntax` 유효(3개 파일). 에디터 실행 검증은 하지 않았다: 이웃 수첩 화면의 모습(칸 크기, 글자 줄바꿈)과 다 지은 캠핑장의 게임 안 모습은 미확인. `output/tools/luarun/run_fm_flow.sh`는 12-07에 없앤 톱(`V.saw`)을 아직 써서 실패한다(이번 변경과 무관, 미수정). **미적용:** 프로토타입의 동물 이웃 8명(집터 8곳)은 옮기지 않았다. 게임은 구역 7곳에 이웃 한 명씩(숲지기·길잡이·나무꾼·샘지기·등대지기·농부·약초꾼) 그대로다. 환영잔치가 잡힌 채 저장된 캠핑장은 다음 날 그 이웃이 정착한다.
- 2026-12-09 화면 위쪽 레시피·이웃 수첩 아이콘: 오른쪽 아래에 있던 레시피 아이콘을 위쪽 둥근 아이콘 줄의 설정 옆으로 옮기고, 그 옆에 이웃 수첩 아이콘(장밋빛 바탕의 집)을 더해 목공소에 가지 않아도 이웃 수첩을 열 수 있게 했다(가이드 중에는 숨김). **재미스미스 제공 원본:** 없음(기존 UI 그리기 사용). **직접 구현:** `output/tools/sprites/hud_icons.ps1`로 `UI/FixedMap/fm_s1.png`의 빈 자리 (1260, 536)에 아이콘을 그렸고, `FMClient.lua`의 `R.hudnb`와 아이콘 줄(간격 66→62)을 고쳤다. **검증:** `lua.check_syntax` 유효, Editor.log에서 그림과 Lua 가져오기 확인, 에디터 실행 35초 동안 받아 본 콘솔에 오류 0건. 아이콘의 게임 안 모습과 눌렀을 때 동작은 미확인.
- 2026-12-09 화면 위쪽 아이콘 정리(수첩·설정·치트): 같은 날 위쪽에 올렸던 레시피 아이콘을 없애고(레시피 창은 낮에 조리대를 누르면 열린다), 이웃 수첩 아이콘을 집 그림에서 고리 수첩 그림으로 다시 그렸다. 순서는 수첩 → 설정 → 치트(에디터에서만) → 채팅(같이하기에서만)이다. **재미스미스 제공 원본:** 없음. **직접 구현:** `output/tools/sprites/hud_icons.ps1`(같은 자리 (1260, 536)에 다시 그림), `FMClient.lua` 아이콘 줄. 기능 표의 `Recipe` 항목은 이제 화면 아이콘에 쓰이지 않는다. **검증:** `lua.check_syntax` 유효, Editor.log에서 그림과 Lua 가져오기 확인, 에디터 실행 40초 동안 받아 본 콘솔에 오류 0건. 아이콘의 게임 안 모습은 미확인.
- 2026-12-09 화면 위쪽 건설 아이콘: 이웃 수첩 아이콘 옆에 건설 아이콘(청록 바탕의 망치)을 더했다. 누르면 목공소의 "건설"과 같은 건설 창이 마지막에 보던 탭으로 열린다(밤이거나 목공소를 고치기 전이면 창 대신 안내 문구, 가이드 중에는 숨김). 순서는 수첩 → 건설 → 설정 → 치트 → 채팅. **재미스미스 제공 원본:** 없음. **직접 구현:** `output/tools/sprites/hud_icons.ps1`(`fm_s1.png`의 빈 자리 (1540, 536)), `FMClient.lua`의 `R.hudbuild`와 아이콘 줄. **검증:** `lua.check_syntax` 유효, Editor.log에서 그림과 Lua 가져오기 확인, 에디터 실행 40초 동안 받아 본 콘솔에 오류 0건. 아이콘의 게임 안 모습과 눌렀을 때 동작은 미확인.
- 2026-12-09 목공소 창에서 이웃 수첩 버튼 제거: 이웃 수첩은 화면 위쪽 수첩 아이콘(또는 나무를 누름)으로만 연다. 목공소 창의 안내 문구와 도움말의 "이웃" 줄도 그에 맞게 고쳤다. **재미스미스 제공 원본:** 없음. **직접 구현:** `FMClient.lua`(`A.shopSheetV2`, 도움말). **검증:** `lua.check_syntax` 유효, Editor.log에서 Lua 가져오기 확인, 에디터 실행 40초 동안 받아 본 콘솔에 오류 0건. 가이드 중에는 수첩 아이콘이 숨겨져 이웃 수첩을 열 수 없다(이전에도 목공소 버튼이 꺼져 있었다).
- 2026-12-09 낮의 조리대 표시: 낮에는 흐리게(꺼진 모습) 나오던 조리대 표시를 켜진 모습으로 바꾸고, 그림을 요리 아이콘 대신 레시피 책(둥근 주황 바탕의 펼친 책, `hudbook`)으로 그린다. 낮에 누르면 레시피 창이 열리는 동작은 그대로다(가이드 중에도). 밤에는 예전처럼 요리 아이콘이다. **재미스미스 제공 원본:** 없음. **직접 구현:** `FMClient.lua`의 지점 그리기. **검증:** `lua.check_syntax` 유효, Editor.log에서 Lua 가져오기 확인, 에디터 실행 40초 동안 받아 본 콘솔에 오류 0건. 게임 안 모습은 미확인.
- 2026-12-09 낮의 조리대 표시를 다른 지점과 같은 모습으로: 둥근 주황 버튼 그림 대신, 채집 지점·목공소처럼 흰 원 안에 아이콘(펼친 책, 갈색 표지와 빨간 책갈피)을 그린다. **재미스미스 제공 원본:** 없음. **직접 구현:** `output/tools/sprites/hud_icons.ps1`(`fm_s1.png`의 빈 자리 (1716, 860)), `FMClient.lua`의 `R.recipebook`과 지점 그리기. **검증:** `lua.check_syntax` 유효, Editor.log에서 그림과 Lua 가져오기 확인, 에디터 실행 40초 동안 받아 본 콘솔에 오류 0건. 게임 안 모습은 미확인.
- 2026-12-09 시작 컷신(할머니 일기) 재미스미스 이식: 새 게임을 시작하면 일기장 그림 7장이 자막과 함께 차례로 나오고, 책장 넘김 중간 그림, 이웃 스티커 붙이기, 모닥불로 확대해 섬으로 넘어가는 연출이 이어진다(약 30초, 누르면 다음, 건너뛰기). **재미스미스 제공 원본:** ClientScriptObject의 Expose 변수(`asset.texture2D`) 2개(`TexIntro`, `TexIntroStk`)로 그림을 연결하고, 기존 그림 그리기 칸(RawImage `uvRect`·색·회전)과 기존 효과음(`CR_Mini_rustle`·`sizzle`·`whoosh`, Audio Source)을 다시 썼다. **직접 구현:** `FMClient.lua`의 `A.startIntro`·`A.drawIntro`·`A.introTap`(장면 시간표, 겹침·넘김·확대 전환, 스티커 튐), 그림 묶음 `UI/FixedMap/fm_intro.jpg`·`fm_intro_stk.png`(`output/tools/sprites/intro_atlas.ps1`, 그림은 Higgsfield Nano Banana Pro·Meshy, 외부 생성물이라 재미스미스 제공 실적이 아니다). **활용 아이디어:** 영상 재생 기능이 없어(20번 문서) 그림 묶음의 창(uvRect)을 좁히며 확대·이동해 영상처럼 보이게 했다. **검증:** 에디터 Play Test(표지 `FM_Demo_intro`)에서 장면 0~6과 끝 로그, 촬영본(`output/screens/intro_sheet.jpg`)으로 스티커·자막·확대·제목 확인, 오류 0. 모바일 실기·실제 새 게임 흐름(캐릭터 꾸미기 뒤)은 미확인.
- 2026-12-10 시작 컷신 수정: 일기장 안의 장면 전환 다섯 곳을 모두 책장 넘김 그림(Meshy 중간 그림 9장)으로 통일하고, 자막을 "할머니" 없이 주인공이 일기 속 고양이와 자기의 닮은 점을 알아채는 쉬운 말로 바꿨다. **재미스미스 제공 원본:** 바뀐 것 없음(Expose 텍스처 `TexIntro` 그대로, 그림 묶음만 다시 만듦). **직접 구현:** `FMClient.lua` `A.INTRO`(장면별 `turn`, 그림 묶음에 있는 프레임만 `flips`로 쓰기), `intro_atlas.ps1`(넘김 9장 546×307). **검증:** 에디터 Play Test(`FM_Demo_intro`) 장면 0~6 로그와 촬영본 `output/screens/intro4_sheet.jpg`(새 자막), 오류 0. 0.3초 넘김 그림 자체는 촬영되지 않아 그림 묶음 파일로만 확인.
- 2026-12-10 시작 컷신 자막 확정(v0.8): '나'를 직접 가리키는 문장을 빼고 처음·끝에만 여운을 남김. 재미스미스 제공 원본 변화 없음, `FMClient.lua` `A.INTRO` 문구만 바꿈.
- 2026-12-09 숲 다시 배치, 구역마다 한 묶음: 나무가 구역 단위로 사라지므로 숲 조각을 격자 칸이 아니라 구역(7곳)마다 하나씩 굽는다(`HF3D_fc_1`~`HF3D_fc_7` = 북쪽 숲·남쪽 들머리·서쪽 앞숲·북서 샘터·북쪽 곶·남서 숲·서쪽 깊은 숲, 땅 둘레 나무도 자기 구역 조각에 들어간다). 씬의 조각 개수(숲 27, 둘레 11)는 그대로이고, 남는 숲 조각은 빈 조각, 둘레 조각은 물 건너 대역 나무만 담는다. 나무 자리는 줄에서 더 크게 흩되 서로 2.8 이내로 붙지 않게 하고, 종류는 고르게 섞지 않고 군락으로(구역마다 소나무 비율이 다름), 거점 바로 옆 나무는 모두 어린 나무로 했다. 빈터는 한때 넣었다가 같은 날 없앴다(사용자: "숲 나무의 빈 부분 다 채워줘"). 나무 수 227(전과 같음), 땅 판(`landV`) 3: 전에 저장한 캠핑장은 이웃이 사는 구역의 나무를 다시 치운다. **재미스미스 제공 원본:** 없음(나무 모델과 조각은 직접 만든 것). **직접 구현:** `FMRules.lua`(`V.forest`, `genLand`), `FMClient.lua`(`FOREST` 표), `output/tools/models/LandDump.lua`(구역 번호 기록), `bake_scene.ps1`(구역별 조각), `Models/Camp3D/forest/HF3D_fc_*`·`HF3D_ring_*`, 프로토타입 `output/prototype/artifact_3d/index.html`. **검증:** 규칙 테스트 33·23·16·14 통과, `lua.check_syntax` 3개 파일 유효, Editor.log에서 조각과 Lua 가져오기 확인, 에디터 실행 45초 동안 받아 본 콘솔에 오류 0건. 게임 안에서 숲이 보이는 모습과 구역을 샀을 때 조각이 통째로 사라지는 모습은 미확인.
- 2026-12-09 숲의 틈 채우기: 나무 줄 사이(나무 세 그루 가운데)마다 잔디가 보여서(사용자가 화면 그림과 함께 "아직 빈 공간이 보이는데?"), 가장 가까운 나무가 2.0 넘게 떨어진 자리마다 작은 나무를 더 세운다(`V.forest.fill`). 채우는 나무는 217그루로 어린 나무 110, 소나무 78, 작은 둥근 나무 29이고(가벼운 모델 위주), 거점 가장자리 띠에는 세우지 않는다. 숲은 모두 444그루, 구역 조각 7개의 면 수는 합쳐 약 17만(가장 큰 서쪽 깊은 숲 5만 1천). **재미스미스 제공 원본:** 없음. **직접 구현:** `FMRules.lua`(`genLand`의 채우기), `FMClient.lua`(`FOREST` 표), 숲 조각 모델, `FMRulesV2Tests.lua` 기대값. **검증:** 규칙 테스트 33·23·16·14 통과, `lua.check_syntax` 유효, Editor.log에서 조각과 Lua 가져오기 확인, 에디터 실행 45초 동안 받아 본 콘솔에 오류 0건. 게임 안 모습과 모바일에서의 무게는 미확인. 프로토타입에는 넣지 않았다(프로토타입 숲은 간격이 촘촘하다).

- **HealingForest3D 이웃 6명 모델(Meshy) 가져오기(2026-12-11):** 사용자 요청("재미스미스 게임에 옮겨줘"). **외부 에셋(재미스미스 제공 아님):** Meshy로 만든 곰·너구리·부엉이·고양이·여우·다람쥐 리깅 FBX(Mixamo 뼈 이름, 그림이 FBX 안에 들어 있음, 원본 `output/art/neighbors/meshy/fbx/`). **제공 기능 활용:** WorldObject 프리팹(토끼·수달과 같은 변형 프리팹 방식), Editor MCP `instantiate_prefab`으로 `HF3D_World/HF3D_Sources/HF3D_nb_<id>` 원본 Entity 6개, `set_component_asset_reference`로 Animator Controller `HF3D_Cat.controller`(Pspsps 동작) 연결, `set_component_properties`로 Apply Root Motion 끔(Scene 인스턴스에만), 복제는 기존 `FMView3D`(`World:Instantiate`). **직접 구현:** `output/tools/models/fbx_embedded_png.ps1`(FBX 안의 PNG와 재질 이름 꺼내기), `make_neighbor_model.sh`에 Meshy FBX 경로 추가(색 그림만 쓰는 무광 재질로 FBX 재질 `Material_0`/`BakedMaterial` 바꿔 끼우기, Humanoid 자동 연결 .meta), `FMClient.lua` `A.NB_MESHY`·`A.NB_S`와 시험 표시 `FM_Demo_nb`에 여섯 명 줄(곰은 1 m로 리깅해 배율 1.1, 나머지 .6). **검증(runtime-observed):** `hf3d_look.ps1 -Marker FM_Demo_nb` 에러 0, 동작 상태 순환 로그, 캡처 `output/screens/nb6_final_*.png`에서 곰·너구리·고양이·여우·다람쥐가 색을 입고 동작함(곰은 척추 뼈 없이도 자동 연결됨). luac 통과; `lua.check_syntax`는 "Unable to validate"(20번 문서의 기존 항목). **부엉이:** Meshy 리깅본은 동작 재생 중 머리가 찌그러져(원인 미확인 — 20번 문서) Tripo로 다시 만들어 바꿨다(3D H3.1·리토폴로지·자동 리깅 85 크레딧, 같은 GUID, 배율 1.3). 다시 확인한 캡처 `output/screens/nbowl3_row*.png`에서 머리가 멀쩡하고 동작함. 이웃 시스템(수첩·대화)에는 아직 연결하지 않음. 모바일 무게(모델당 약 1만 삼각형, 2K 그림 5 MB) 미확인. 상태: 도입·에디터 실행 검증(6명 모두).

### HealingForest3D 이웃 모델을 게임 구역에 연결(2026-12-11)
- 제공 원본: GameFramework Lua(`FMView3D` 아이템 그리기, Animator `Play`), 이웃 집 소품 "Store"(AssetBox Prop_Architecture). 직접 구현: 구역 표(`FMRules` `nb`)에 구역마다 동물(`who` "숲지기 너구리" 등, `nbm` 모델 id), `FMClient`가 정착한 구역의 집 앞 왼쪽에 `HF3D_nb_<nbm>`을 세우고 고양이 동작 `IdleA`를 재생(`A.NB_S` × `A.NB_CAMP` 2.4).
- 짝: 북쪽 숲 너구리 · 남쪽 들머리 다람쥐 · 서쪽 앞숲 곰 · 북서 샘터 숲 수달 · 북쪽 뒷숲과 곶 부엉이 · 남서 숲 토끼 · 서쪽 깊은 숲 여우(직업 기준, 프로토타입 NB 표). 고양이 이웃은 구역이 7개라 자리가 없음.
- 활용 아이디어: 이웃 수첩에서 구역을 사면 집과 함께 그 이웃이 바로 보여 정착이 눈에 보이는 보상이 됨.
- 검증: 장면 표식 `FM_Demo_nbhome`(전원 정착 후 집마다 카메라 이동) 플레이 오류 0, 캡처 `output/screens/nbhome2_sheet.png`·`nbhome3_sheet.png`에서 너구리·곰·수달·부엉이·토끼·여우 확인. 다람쥐 집(남쪽 끝)은 카메라가 닿지 않아 화면 확인 못 함(로그로 집 위치만 확인).
- 상태: 적용·에디터 실행 검증(다람쥐 화면 미확인, 모바일 무게 미확인).

### HealingForest3D 이웃 집 다시 배치, 주민이 잘 보이게(2026-12-12)
- 사용자 요청: "주민들이 잘 보일 수 있도록 집을 다시 배치해줘, 재미스미스에 바로 적용해줘".
- 바뀐 점: 집이 구역 깊숙한 곳(남쪽 집은 카메라가 닿지 않는 끝)에 있어서 다른 구역 나무 뒤에 가려졌다. 이제 모든 집이 **캠핑장 쪽 구역 가장자리**에, 카메라가 닿는 범위 안에 선다. 첫 자리는 북쪽 숲 (.36, -.02) · 남쪽 들머리 (.12, 1.16) · 서쪽 앞숲 (-.16, .56) · 북서 샘터 (-.16, -.17) · 북쪽 곶 (.44, -.61) · 남서 숲 (-.2, 1.16) · 서쪽 깊은 숲 (-.62, .56)이고, 자리마다 대신 쓸 자리 2곳이 더 있다. 주민은 집 앞 모서리 가운데 **캠핑장 쪽**에 선다(캠핑장 가운데 x .44보다 왼쪽 집은 오른쪽, 아니면 왼쪽). 이웃 수첩의 "집 보러 가기"는 구역 가운데(`look`)가 아니라 실제 집 앞으로 카메라를 옮긴다.
- 저장된 캠핑장: `houseV` 1을 새로 두었다. 이 값이 없는 캠핑장의 집은 한 번만 새 자리 중 비어 있는 첫 곳으로 옮기고, 새 자리가 모두 건물로 막혀 있으면 원래 자리에 둔다. 새로 정착하는 집과 "다 지은 캠핑장" 치트의 집은 이 값을 바로 받아서 다시 옮겨지지 않는다(치트의 집 자리 `SHOW.house`는 그대로).
- 재미스미스 제공 원본: 이웃 집 소품 "Store"(AssetBox Prop_Architecture), GameFramework Lua 그리기(`FMView3D`), Editor MCP `gameframework.write_lua_script`·`lua.check_syntax`·`editor.play_test`. 바뀐 것 없음. 직접 구현: `FMRules.lua`(`nb[*].house`, `houseSpot`, `houseV`와 저장본 옮기기), `FMClient.lua`(주민 서는 쪽, `A.nbLook`, 시험 표식 `FM_Demo_nbhome`에 캠핑장 전체 보기 2장면 추가), `FMRulesV2Tests.lua`(집 자리가 자기 구역과 땅 안인지, 저장본 옮기기 시험, 12-11 이름 변경 뒤 맞지 않던 기대 문구 수정).
- 활용 아이디어: 구역을 산 뒤 캠핑장을 돌아다니다 보면 집과 주민이 캠핑장 둘레에 둘러서 있어서, 정착이 자기 캠핑장의 보상으로 늘 눈에 보인다.
- 검증: 규칙 테스트 33·23·16 통과. 에디터에 쓴 세 파일을 다시 읽어 저장소와 같은지 확인했고, `lua.check_syntax` 유효(FMClient). 크기가 큰 파일은 한때 "Unable to validate"가 나와 격리 Lua 실행기로 컴파일을 확인했다. 에디터 Play Test(`FM_Demo_nbhome`) 오류 0, 집 7채가 새 자리에 섰다는 로그를 확인했다. 캡처 `output/screens/nbhome4_sheet.png`·`nbhome5_sheet.png`에서 일곱 주민이 모두 집 앞 캠핑장 쪽에 가려지지 않고 서 있으며, 캠핑장 전체 보기에서 둘레의 집과 주민이 함께 보인다.
- 미확인: 실제 저장본(DataStore)을 불러왔을 때 옮겨지는 모습(규칙 시험으로만 확인), 아직 사지 않은 이웃 구역의 나무가 북서 샘터·북쪽 곶 주민 앞을 일부 가릴 수 있음(보통 앞쪽 구역이 더 싸서 먼저 열림), "다 지은 캠핑장" 치트 배치, 모바일.
- 상태: 적용·에디터 실행 검증.
- 같은 날 고침(사용자: "너구리가 조리대랑 너무 가까워. 그리고 곰도 배치해줘"):
  - 너구리 집 첫 자리를 (.36, -.02)에서 (.62, -.2)로 옮겼다. 북쪽 숲 안쪽, 조리대 동쪽이다. 너구리가 서는 자리는 조리대 위쪽 가장자리에서 약 .1 떨어져 있던 것이 약 .28로 멀어졌다. 정착한 구역은 나무가 모두 없어지고 앞에는 캠핑장뿐이라 가려지지 않는다.
  - 곰 집 첫 자리는 (-.16, .56)에서 (-.12, .46)으로 옮겼다. 서쪽 앞숲에서 캠핑장 쪽 끝이고 조리대 쪽으로 조금 올라왔다. 그래서 곰이 캠핑장 바로 왼쪽에 선다.
  - 저장본도 다시 한 번 옮기도록 `houseV`를 2로 올렸다.
  - 시험 추가: 어느 주민도 조리대에서 .2 안쪽에 서지 않는다. 이전 자리 (.36, -.02)는 이 시험에 걸린다.
  - 시험 표식 `FM_Demo_nbhome`에 조리대와 너구리를 함께 보는 장면을 더했다.
  - 검증: 규칙 테스트 33·23·16 통과. 에디터 사본이 저장소와 같다. `lua.check_syntax`는 FMClient에서 유효로 나왔고, FMRules·시험 파일은 응답이 비어서 격리 실행기의 테스트 실행으로 컴파일을 확인했다.
  - Play Test 오류 0. 캡처 `output/screens/nbhome7_sheet.png` 3번에서 너구리가 조리대·주방 소품과 떨어져 자기 집 앞에 서 있다. 4번에서 곰이 캠핑장 왼쪽 집 앞에 서 있다.

### HealingForest3D 여덟 번째 이웃 요리사 고양이 구역(2026-12-12)
- 사용자 요청: "원래 구현한건 이웃이 8마리인데, 재미스미스엔 7마리야. 1마리 추가해줘". 프로토타입 NB 표의 8마리 중 구역이 없던 **고양이(요리사)** 를 넣었다.
- 바뀐 점: 서쪽 깊은 숲(여우)을 남북으로 나눠 북쪽 절반(y < 0, 북서 샘터 숲 옆)을 새 구역 **북서 깊은 숲**(`nwest`, "요리사 고양이", `nbm = "cat"`, 최고 평점 100 · 700 G)으로 두었다. 여우 구역은 나머지(y ≥ 0)로 줄고 조건(110 · 800 G)은 그대로다. 집 자리 (-.62, -.2) · (-.62, -.44) · (-.86, -.2), 치트 배치 `SHOW.house.nwest` (-.75, -.4), 이웃 수첩 지도에서 왼쪽 줄 맨 위 칸(여우는 아래 두 칸).
- 저장된 캠핑장: 여우가 이미 정착한 캠핑장은 새 구역의 나무도 이미 물러나 있으므로 그 땅은 열린 채로 두고(나무 없는 구역은 열림, `nbOpen`), 고양이는 따로 사서 집을 세울 수 있다.
- 재미스미스 제공 원본: 이웃 집 소품 "Store"(AssetBox Prop_Architecture), GameFramework Lua 그리기(`FMView3D`, Animator `Play`), Editor MCP `gameframework.write_lua_script`·`editor.play_test`. **외부 에셋:** 고양이 모델 `HF3D_nb_cat`(Meshy, 2026-12-11에 가져와 시연 줄에만 쓰던 것). 직접 구현: `FMRules.lua`(`nbOrder`, `nb.nwest`, `nb.deep.r`, `SHOW.house`), `FMClient.lua`(`NB_CELL`), `FMRulesV2Tests.lua`.
- 활용 아이디어: 요리사 고양이가 흰 요리사 모자를 쓰고 캠핑장 왼쪽 위 집 앞에 서서, 캠핑식당 동네에 요리 이웃이 들어온 것이 보인다.
- 검증: 규칙 테스트 33·23·16 통과(구역 8개, 고양이 구역과 여우 구역 경계, 구역마다 나무 5그루 넘게, 치트 "이웃 7집" 문구). 에디터 Play Test(`FM_Demo_nbhome`) 오류 0, 로그 `NBHOME nwest cat at -0.62,-0.20`, 캡처 `output/screens/nbcat_1.png`에서 요리사 고양이가 집 앞에 서 있음. `lua.check_syntax`는 응답이 비어 격리 실행기의 테스트 실행(FMRules)과 Play Test 오류 0으로 대신 확인.
- 미확인: 이웃 수첩 지도 칸 모양(화면 캡처 안 함), 실제 저장본 불러오기, 고양이의 정착 효과(다른 이웃처럼 구역·집만 있고 프로토타입의 "2접시 조리" 효과는 재미스미스 쪽에 없음), 모바일.
- 상태: 적용·에디터 실행 검증.

### HealingForest3D 이웃 집 마당 꾸미기, 이웃마다 다른 구성(2026-12-12)
- 사용자 요청: "각 이웃들의 집을 예쁘게 꾸며줘, 그리고 주민들만의 특색이 있도록 집을 구성해줘".
- 바뀐 점: 모든 집이 같은 "Store" 한 채뿐이던 것을, 집마다 문 앞 돌길(타일 3칸), 이웃 쪽 꽃덤불, 그리고 그 이웃의 일을 보여 주는 마당 소품으로 꾸몄다(`FMClient` `A.NB_YARD`, 크기 배율 `A.NB_YARD_S` 1.4). 소품은 이웃이 서 있지 않은 쪽 옆과 앞에 모아 둔다.
  - 너구리(상인): 시장 가판대, 쌓은 나무 상자, 자루, 통
  - 다람쥐(길잡이): 방향 입간판, 우체통, 소포 상자, 낙엽 더미
  - 곰(나무꾼): 장작더미, 도구걸이, 나무 상자, 통, 자루
  - 수달(샘지기·건어물상): 생선 말리는 건조대, 물 양동이 둘, 물항아리, 통
  - 부엉이(등대지기): 별 가로등, 기둥 랜턴, 놋쇠 랜턴, 빛나는 버섯
  - 토끼(농부): 당근 텃밭(캠핑장 텃밭 모델), 작은 울타리, 튤립, 자루, 양동이
  - 고양이(요리사): 둥근 탁자와 그 위의 주전자, 의자 둘, 항아리, 꽃 화분
  - 여우(약초꾼): 큰 화분, 약초 항아리, 빛나는 버섯, 흰 꽃
- 재미스미스 제공 원본(AssetBox, 이번에 가져옴, `userDestinationRoot=Assets/Vulcanus/MyAssets/HealingForest/Environment/Props`, 모두 Prop_Architecture/Prop_Nature): `Stall Market`(9f148ead…), `Crate Wood`(c4e0c49b…), `Sack Tied`(0b537dea…), `Barrel Oak`(7cc615e9…), `MailBox`(872ec803…), `Sign Turn`(f5991b2d…), `ParcelBox`(73d1a71d…), `WeaponRack`(27e31025…), `Bucket Metal`(86900e1b…), `Lamp Star`(94eafb9f…), `Garden Bed Long`(eb7df8f8…, 가져왔으나 초록 덩어리처럼 보여 마당에서는 빼고 원본만 남김), `Flower Tulip`(a9055abb…), `Fence Rect`(f9ab6ef0…), `Kettle`(aad91bbf…), `Table Round`(be0bf1eb…), `Stool Round`(2d779872…), `Jar L`(6bd61c5e…), `PlantPot Ceramic`(a25fbfad…), `FlowerPot Red`(3c706a1d…), `Mushroom Glow`(29eec2d6…), `Flower White`(3f87a952…), `LeafPile S`(7a5f2999…). `Mat Double`도 가져왔으나 크기를 잴 수 없어(텍스트 FBX) 원본을 Scene에 두지 않았다. `Stall Market` 가져오기는 응답 시간 초과였으나 Palette read-back에서 prefab·fbx·mat·텍스처를 확인해 다시 가져오지 않았다. 22개 원본을 Scene `KawaiiIsland_v3`의 `HF3D_World/HF3D_Sources` 아래 `instantiate_prefab`으로 두고 충돌체(Mesh/Box/Capsule Collider)를 `remove_component`로 뗐다(Store와 같은 방식). 실행 중에는 `FMView3D`가 `World:Instantiate`로 복제한다. 캠핑장 자체 모델(외부 에셋)도 함께 썼다: `woodpile`, `dryrack`, `post_lantern`, `brasslantern`, `garden`, `bush_flower_lite`, `tile_stonepath`.
- 직접 구현: `FMClient.lua`(`A.NB_YARD`, `A.NB_YARD_S`, 집 그리기에서 돌길·꽃덤불·마당 소품 추가).
- 활용 아이디어: 제공 소품을 직업별 소도구로 조합해, 구역을 사서 이웃을 들일 때마다 캠핑장 둘레에 그 이웃다운 작은 집이 하나씩 생긴다. 같은 제공 집 한 채로도 마당만으로 누가 사는지 알 수 있다.
- 검증: 에디터 Play Test(`FM_Demo_nbhome`) 3회, 오류 0. 캡처 `output/screens/nby_sheet.png`(첫 배치, 너무 작음) → `nby2_sheet.png`(1.4배) → `nby3_sheet.png`(텃밭 교체, 랜턴 이동, 꽃덤불)에서 8집 모두 소품이 집 옆에 서 있고 이웃과 겹치지 않음을 확인. 넓은 화면 `nby3_10.png`에서 곰 집 마당이 캠핑장과 겹치지 않음.
- 미확인: 마당 소품은 화면에만 있고 규칙의 땅 차지(`V.nbHouse.foot`)에는 들어가지 않아, 플레이어가 집 옆에 건물을 지으면 소품과 겹칠 수 있음. 밤 조명(별 가로등·랜턴이 밤에 켜지는지), 모바일 그리기 부담(집마다 소품 7~10개 추가).
- 상태: 적용·에디터 실행 검증.

### HealingForest3D 이웃마다 자기 집 모델(Meshy, 2026-12-12)
- 사용자 요청: "이웃들의 집을 모델링해서 추가해줘". 방법은 사용자가 Meshy AI 생성을 골랐다(재미스미스 부품 조립안 대신).
- **외부 에셋(재미스미스 제공 아님):** Meshy로 만든 집 8채. 그림은 Text to Image API(nano-banana-pro, 장당 9크레딧)로 만들고 사용자가 골랐다. 1차 8장(72)은 다람쥐만 남기고 "각 동물들의 특징이 살아있으면" 하여 7장 다시(63), 그중 너구리·부엉이·고양이는 "귀엽게" 하여 두 안씩 6장(54)을 만들어 너구리 B(상인 모자), 부엉이 A(캐러멜 알 모양), 고양이 B(식빵 빵집)를 골랐다. 3D는 image-to-3D API(latest, 1만 삼각형, 2K 텍스처, 채당 30크레딧, 240)로 만들었다. 이번 작업에 쓴 크레딧은 모두 429다.
  - 너구리: 모자 쓴 너구리 얼굴의 상인 집(가판대·줄무늬 꼬리) · 다람쥐: 도토리 지붕 그루터기 집 · 곰: 곰 귀·꿀단지 굴뚝의 통나무집 · 수달: 수달 얼굴 집과 꼬리 미끄럼틀·연못 · 부엉이: 알 모양 부엉이 집과 꼭대기 랜턴 · 토끼: 긴 귀 초가집 · 고양이: 식빵 모양 고양이 빵집 · 여우: 여우 귀·꼬리를 두른 약초집.
- 파일: 그림 `output/art/houses/meshy/`(고른 그림은 `output/art/houses/src/house_<nbm>.png`, 이전 안은 `meshy/v1`·`v2`), 프롬프트 `house_prompts*.json`, 모델 `output/art/houses/models/house_<nbm>.glb`·`.fbx`. 도구: `output/tools/meshy_image.ps1`(새로 만듦), `output/tools/meshy_generate.ps1`(`-SrcDir`·`-OutDir` 추가). Unity: `models.csv`에 `house_<nbm>`(5.6 × 5.6, 0.15 묻음) → `make_model_prefabs.ps1` → `Models/Camp3D/house_<nbm>/HF3D_house_<nbm>.prefab`, 재질은 광택·반사 끔·양면(`_Smoothness 0`, `_SpecularHighlights 0`, `_EnvironmentReflections 0`, `_Cull 0`). Scene `HF3D_World/HF3D_Sources` 아래에 원본 8개를 `instantiate_prefab`으로 두었다.
- 재미스미스 제공 원본 쓰임: GameFramework Lua 그리기(`FMView3D`의 `World:Instantiate` 복제), Editor MCP `instantiate_prefab`·`scene.save`·`editor.play_test`. "Store"는 동물이 정해지지 않은 구역의 예비 집으로만 남는다(지금은 모든 구역에 동물이 있음).
- 직접 구현: `FMClient.lua`(구역 동물 `nbm`이 있으면 `house_<nbm>`을 `A.NB_HOUSE_S` 1로 그림, 돌길 시작을 집 받침 밖으로 .02 옮김).
- 활용 아이디어: 집 모양 자체가 그 동물이라, 이웃이 집 앞에 없어도 캠핑장 둘레에서 누구 집인지 알아본다. 앞 항목의 직업 소품 마당과 겹쳐 "누가 무슨 일을 하며 사는지"가 보인다.
- 검증: Play Test(`FM_Demo_nbhome`) 2회 오류 0, `clone failed` 로그 없음. 캡처 `output/screens/nbh_sheet.png`(첫 넣기), `nbh2_sheet.png`(받침 묻은 뒤)에서 8채가 모두 정면으로 서 있고 이웃·마당 소품과 함께 보인다.
- 미확인: 집 아래 풀 받침이 바닥보다 조금 진하게 보임(잔디밭처럼 두었음), 너구리 집에는 자체 가판대가 있는데 마당 소품의 가판대도 그대로 있음, 모바일 부담(집마다 1만 삼각형 + 2K 텍스처).
- 상태: 적용·에디터 실행 검증.
- 같은 날 고침(사용자: "네, 넓혀줘"): 규칙에서 집이 차지하는 땅 `V.nbHouse.foot`를 .08 × .1(Store)에서 .09 × .11로 넓혔다. 새 집의 받침 포함 크기(약 .175 × .24)에 맞춘 것이다. 넓힌 크기로는 북쪽 곶 집 세 자리가 땅 북쪽 끝(y -.71)을 넘어서 .02 남쪽(-.59)으로 옮겼다. 저장본의 집도 한 번 다시 자리를 잡도록 `houseV`를 3으로 올렸다. 이제 집 옆에 건물·테이블을 놓으면 더 넓게 막고(`WhyNot` "이웃의 집이에요"), 집 자리를 고를 때도 더 넓게 비어 있어야 한다(`houseSpot`). 검증: 규칙 테스트 33·23·16 통과(새 땅 크기 확인 추가, 모든 집 자리가 땅 안·조리대에서 .2 밖), Play Test 오류 0, 로그 `NBHOME cape owl at 0.44,-0.59`, 캡처 `output/screens/nbh3_1.png`. 미확인: 실제 저장본에서 집이 다시 자리를 잡는 모습.

### HealingForest3D 이웃의 마당 순찰과 이웃별 행동(2026-12-12)
- 사용자 요청: "이웃이 가만히 있지 말고, 주변을 패트롤하면서 자신만의 행동을 하게 해줘".
- 바뀐 점: 이웃이 집 앞 한 자리에서 `IdleA`만 하던 것을, 자기 마당 소품 사이를 도는 순찰로 바꿨다(`FMClient` `A.NB_ROUND`, `A.nbRound`). 멈출 곳마다 그 소품을 바라보며 정해진 동작을 몇 초 하고, 그 사이는 `Walk`로 걷는다(초당 .045). 길은 집 앞을 돌아가는 꺾임점을 두어 집을 뚫고 지나지 않는다. 이웃마다 시작 시점을 달리해 함께 움직이지 않는다. 그림 쪽에서만 움직이며 규칙·서버는 그대로다.
  - 너구리: 통 정리 → 상자 나르기 → 가판대에서 손님 손짓 → 물건 진열
  - 다람쥐: 낙엽 쓸기 → 우편함 정리 → 소포 나르기 → 입간판 앞에서 길 안내 → 낙엽 나르기
  - 곰: 도구걸이 정리 → 상자 나르기 → 장작 패기 → 앉아 쉬기
  - 수달: 통 살피기 → 양동이에 물 긷기 → 건조대 생선 뒤집기 → 신나서 뛰기
  - 부엉이: 기둥 랜턴 손질 → 놋쇠 랜턴 손질 → 별 가로등 켜기 → 빛나는 버섯 따기 → 손 흔들기
  - 토끼: 자루 들기 → 튤립 돌보기 → 텃밭 파기 → 심기
  - 고양이: 항아리에서 재료 꺼내기 → 탁자에서 요리 → 의자에 앉아 맛보기 → 화분 물 주기 → 기뻐하기
  - 여우: 버섯 따기 → 돌길에서 춤 → 화분 돌보기 → 약초 항아리 채우기
- 재미스미스 제공 원본 쓰임: GameFramework Lua 그리기(`FMView3D`의 Animator `Play`로 상태 전환, 위치·방향 갱신). 동작은 고양이 컨트롤러 `HF3D_Cat`(Pspsps 동작 복사본)의 상태 `IdleA`·`Walk`·`DigA`·`DigB`·`MakeA`·`Hi`·`Victory`·`Sit`를 이웃 모델에 그대로 쓴다. 직접 구현: `FMClient.lua`(`A.NB_WALK`, `A.NB_ROUND`, `A.nbRound`, 이웃 그리기).
- 활용 아이디어: 이웃이 자기 직업 소품 앞에서 일하는 모습이 보여서, 정착한 이웃이 캠핑장 둘레에서 살아가는 느낌이 난다.
- 검증: 격리 Lua 실행기로 8명의 순찰길을 120초 동안 0.1초마다 따라가 집 안(|dx| < .09, |dy| < .12)에 들어가는 순간이 없음을 확인했다(부엉이 한 구간이 들어가서 멈출 곳을 옮김). 그 과정에서 이웃마다 정해진 동작이 모두 나온다. Play Test(`FM_Demo_nbhome`) 오류 0, Animator `Play` 오류 로그 없음. 집마다 3초 간격으로 찍은 `output/screens/nbr_sheet.png`에서 이웃의 자리와 방향이 바뀌어 있다.
- 미확인: 동작 하나하나가 화면에서 어떻게 보이는지(캡처 간격이 길어 상태 이름과 대조하지 못함), 걸을 때 발이 미끄러져 보이는지(걷는 속도와 `Walk` 동작 보폭), 플레이어가 집 옆에 지은 건물과 순찰길이 겹치는 경우, 모바일 부담.
- 상태: 적용·에디터 실행 검증.
- 같은 날 고침(사용자: "각자 다른 행동을 하게 하고, 각 캐릭터마다 3가지 정도의 패턴으로 나눠줘"): 순찰 하나(`A.NB_ROUND`)를 이웃마다 **패턴 3개**(`A.NB_PATTERNS`)로 바꿨다. 패턴마다 집 앞에서 시작해 돌아오고, 끝나면 다음 패턴을 고른다(바로 전 패턴은 다시 고르지 않음). 걷는 방식도 패턴마다 다르다(다람쥐·토끼는 `Run`, 여우 약초 캐기는 네 발 `Quadruped_Walk`, 곰은 느리게). 고양이 컨트롤러의 상태를 더 넓게 써서 이웃끼리 겹치지 않게 했다. 컨트롤러 상태 54개의 동작 파일을 확인해 모두 휴머노이드(`animationType: 3`)라 이웃 모델에 맞는다.
  - 너구리: 장사(손짓·진열·인사 `Bow`) · 물건 들이기(`DigC`·나르기) · 손님 마중(길 끝에서 손짓·인사, 가판대에서 끄덕 `Yes`)
  - 다람쥐: 길 안내(뛰어다니며 `Alert` 두리번·손짓) · 도토리 모으기(`DigC`, 네 발로 먹기 `Quadruped_Eating`, `Jump`) · 소포 배달(뛰어서 나르기·우편함 `MakeB`·`Victory`)
  - 곰: 장작 패기(도끼질 `ATK1`·`ATK2`, 지침 `Tired`) · 도구 손질(`MakeA`·`MakeB`·나르기) · 낮잠(앉기 `Sit` → 잠 `Sleep` → 기지개)
  - 수달: 물 긷기 · 물놀이(집 연못에서 헤엄 `Swiming`, `Jump`) · 생선 말리며 쉬기(네 발로 늘어지기 `Quadruped_Chiling`)
  - 부엉이: 등불 돌보기 · 망보기(길 끝에서 `Alert`·`Idle03`·망원경 겨누기 `Shoot`) · 버섯 따기(`DigC`·`Cute1`)
  - 토끼: 밭 갈기(`DigA`·`DigC`·`DigB`) · 꽃밭 물 주기 · 당근 간식(뛰어가서 네 발로 먹기, 깡충 `Jump`)
  - 고양이: 요리(`MakeB`, 의자에 앉아 맛보기) · 식빵 굽기(문 앞에서 식빵 자세 `Quadruped_Idle`·늘어지기) · 낮잠과 화분(`Sleep`·물 주기)
  - 여우: 공연(춤 `Victory`·`Cute1`·인사 `Bow`) · 약초 캐기(네 발로 살금살금, `DigC`) · 약 달이기(`MakeB`·`MakeA`·`Worship`)
- 검증: 격리 Lua 실행기로 8명을 10분씩 따라가 패턴 3개가 모두 나오고(10분에 28~43번 바뀜) 집 안을 지나는 순간이 없음을 확인(수달 물놀이는 집 연못이라 뺌). Play Test 오류 0, 로그 `NBPAT <이웃> <패턴>`으로 70초 동안 8명이 패턴을 바꾸는 것을 확인, 캡처 `output/screens/nbp_sheet.png`. 수달 헤엄 자리는 캡처에서 본 연못 위치로 한 번 옮겼다(옮긴 뒤 화면은 못 봄).
- 미확인: 새로 쓴 상태(`Quadruped_*`, `Sleep`, `ATK1/2`, `Swiming`, `Worship` 등)가 이웃 모델에서 어떻게 보이는지 하나씩 가까이 보지 못함(시착 화면 시험 표식 `FM_Demo_nb`는 이웃이 작게 가려져 판정 불가), 수달이 연못 위에서 헤엄치는 모습, 네 발 걷기 속도와 발 미끄러짐.

### HealingForest3D 컴팩트 HUD(2026-12-13)
- 사용자 요청: "UI가 공간을 많이 차지하는 느낌 · 모바일 느낌으로 컴팩트하게"(시안 → 프로토타입에 먼저 적용) → "오른쪽 상단에는 다른 UI가 있기 때문에 뭐가 있으면 안돼 · 가이드 UI는 너무 길게하지 마" → "재미스미스에 적용해줘".
- 바뀐 점(`FMClient.lua` `A.drawMap`·`A.drawGuide`·`A.drawSheet`·`A.buildSheet`):
  - 왼쪽 위 별점 칸(300×48)과 가운데 날짜 칸(270×44)을 상태 칩 하나(별 등급 배지 · 점수 · 일차·단계, 영업 중에는 칩 아래쪽 막대로 남은 시간)로 합쳤다. 칩을 누르면 평판 창이 열린다(`V.hudChip`).
  - 지갑을 오른쪽 위에서 칩 바로 오른쪽으로 옮겼다. 오른쪽 위 모서리는 엔진 메뉴(☰) 자리로 비워 둔다. 방 코드는 지갑 오른쪽.
  - 위쪽 둥근 아이콘(수첩·건설·설정·치트·채팅)을 오른쪽 아래 영업 버튼 왼쪽에 가로로 놓고 이름표를 달았다. 물건을 놓는 중에는 놓기 버튼과 겹치지 않게 숨긴다. 영업 버튼은 192×58.
  - 재료는 기본 5종(생선·조개·허브·나무·돌)만 늘 보이고, 나머지는 `+N` 알약을 눌러 펼친다(`V.invOpen`). 아래쪽 알림은 재료 칸과 아이콘 줄 사이에 선다(`A.toastLow`, `V.invR`·`V.hudL`).
  - 가이드 카드를 오른쪽 위에서 칩 아래 왼쪽으로 옮기고 어두운 색으로 바꿨다(폭 262, 한 줄 14글자). 화살표가 가리키는 채집 지점이 카드 밑에 들어가면 카드가 지갑 오른쪽으로 비켜 선다.
  - 건설 창을 화면 가운데 창에서 오른쪽 서랍(폭 600, 위 110부터 아래 끝까지, 뒤 어둡게 하기 없음)으로 바꾸고 항목을 2열 카드로 놓았다(한 쪽 4개).
- 재미스미스 제공 원본 쓰임: GameFramework Lua 그리기(ClientScriptObject 무대에 직접 그리기). 새 제공 리소스는 쓰지 않았고, 아이콘 그림(`hudnb`·`hudbuild`·`hudset`·`hudcheat`·`chat`)은 기존에 넣은 직접 만든 그림이다. 직접 구현: 위 함수들.
- 활용 아이디어: 휴대폰 가로 화면에서 HUD가 차지하는 면적을 줄여 캠프가 더 넓게 보이게 하고, 엔진 메뉴와 겹치지 않게 한다.
- 검증: 격리 Lua 실행기로 컴파일 통과, Editor MCP `write_lua_script`로 올린 뒤 디스크 내용 일치 확인. `lua.check_syntax`는 고치지 않은 `FMRules.lua`에서도 "Unable to validate"를 돌려줘 이번에는 판정하지 못했다. Play Test(`FM_Demo_deco`) 오류 0: 칩·지갑·아이콘 줄·`+3` 가방, 건설 서랍 2열 카드 확인(`output/screens/hudzs_1.png`, `hudzs_3.png`). Play Test(`FM_Demo_end`) 오류 0: 가이드 카드가 칩 아래에 나오고 2단계 화살표가 새 영업 버튼을 가리킴(`hudzs_h_1.png`, `hudzs_h_3.png`).
- 미확인: 가이드 카드가 지갑 오른쪽으로 비켜 서는 장면(도끼를 사러 나무 지점을 가리키는 단계)은 캡처 시점에 나오지 않아 화면으로 보지 못함. 같이하기의 채팅 창(엔진 UI)과 아이콘 줄이 겹치는지, 휴대폰 실기기.
- 상태: 적용·에디터 실행 검증.
- 같은 날 고침(사용자: "수첩, 건설 등의 아이콘은 오른쪽 상단 재미스미스 UI 아래에 배치해줘"): 아이콘 줄을 영업 버튼 왼쪽에서 오른쪽 위 엔진 메뉴(☰) 아래 세로줄로 옮겼다(가운데 x = W - 52, 첫 아이콘 y 132, 78 간격, 이름표 아래). 오른쪽 아래에는 영업 버튼만 남고, 알림은 재료 칸과 영업 버튼 사이에 선다. 검증: 컴파일 통과, Play Test(`FM_Demo_deco`) 오류 0, `output/screens/hudzs_c_1.png`에서 수첩·건설·설정·치트가 메뉴 아래에 세로로 나옴. 이 캠프에서는 해변 조개 채집 지점이 설정 아이콘에 일부 가린다(미해결).
- 같은 날 고침(사용자: "오른쪽 아이콘의 크기를 조금 늘려줘"): 세로줄 아이콘 50 → 62 px, 이름표 글씨 15 → 17, 간격 78 → 90(첫 아이콘 y 138). 검증: 컴파일 통과, Play Test(`FM_Demo_deco`) 오류 0, `output/screens/hudzs_d_1.png`. 줄이 길어져 이 캠프에서는 조개 지점에 이어 돌 지점도 치트 아이콘에 일부 가린다(미해결).
- 같은 날 고침(사용자: "위쪽에 표시되는 UI의 빈공간이 너무 많아", 미니게임 위쪽 안내 칸): 늘 660×84이던 칸을 글자 폭에 맞추고(양옆 여백 24, 최소 260) 높이 68로 줄였다(`P.draw`, 제목 26·설명 17). 검증: 컴파일 통과, Play Test(`FM_Demo_end`) 오류 0, `output/screens/hudzs_m_2.png`(조개 수프 끓이기)·`hudzs_m_3.png`(바위 깨기)에서 칸이 글자에 맞게 줄어듦.

### HealingForest3D 캐릭터 꾸미기 화면 정리(2026-12-13)
- 사용자 요청: "캐릭터 커스터마이징할 때, 선이나 건물, 조리대 같은것이 안보였으면 좋겠어".
- 바뀐 점(`FMClient.lua` `A.drawMenu`): 꾸미기(옷장) 화면에서는 3D 장면에 목공소·조리대를 놓지 않고, 장면의 줄 전구(`HF3D_wires`·`HF3D_bulbs`·`HF3D_bulbs_on`)를 `R3.Show`로 숨긴다. 메인 화면으로 돌아오면 다시 보이고(낮이라 꺼진 전구), 캠프에서는 밤낮에 맞춰 캠프 쪽 코드가 다시 켠다(전선은 늘 켬).
- 재미스미스 제공 원본 쓰임: GameFramework Lua(`FMView3D` `M.Show`의 Entity `SetActive`, `M.Sync`의 복제·숨김). 새 제공 리소스 없음.
- 검증: 컴파일 통과, Play Test(`FM_Demo_ward`) 오류 0, `output/screens/ward_clean2_1.png`에서 고양이와 나무 받침만 보이고 전선·전구·목공소·조리대가 없음. Play Test(`FM_Demo_deco`) 오류 0, `output/screens/ward_camp_1.png`에서 캠프의 전선·전구·목공소·조리대가 그대로 보임.
- 미확인: 꾸미기 화면을 거친 뒤 같은 플레이에서 캠프로 들어갔을 때 전선이 다시 켜지는 장면(코드상 캠프가 매 프레임 켬, 화면으로는 따로 보지 못함).
- 상태: 적용·에디터 실행 검증.
- 같은 날 고침(사용자: "아이템 선택 UI에서 칸을 벗어나온 것을 고치고, 아래 랜덤 버튼과 게임 시작 버튼도 칸을 벗어나 · 게임 시작 버튼은 빈 공간이 너무 커"): 꾸미기 창의 판을 늘린 둥근 그림(`G.rr`, 판이 크면 모서리도 커져 모서리 칸·버튼을 잘라 먹음) 대신 반지름이 정해진 상자(`G.rrs`, 18~30)로 그리고, 랜덤(110)과 게임 시작/완료(글자 폭 + 여백, 최소 180, 높이 58) 버튼을 가운데에 나란히 놓았다(전에는 게임 시작이 줄 나머지 354를 다 차지). 검증: 컴파일 통과, Play Test(`FM_Demo_ward`) 오류 0, `output/screens/ward_card_1.png`에서 칸과 버튼이 크림색 판 안에 들어옴. 미확인: "게임 시작" 글자의 버튼(새 게임 흐름)은 캡처에서는 "완료"로 대신 봄.
- 같은 날 고침(사용자: "랜덤 / 완료 버튼이 칸 밖에 있으면 더 명확할거 같아"): 크림색 칸을 버튼 위에서 끝나게 줄이고(높이 570 → 494) 랜덤·완료 버튼을 그 아래 갈색 테두리 위로 옮겼다. 쪽 넘김 줄(3줄 칸 아래)은 칸 안에 남는다. 검증: 컴파일 통과, Play Test(`FM_Demo_ward`) 오류 0, `output/screens/ward_btn_1.png`.
- 같은 날 고침(사용자: "왼쪽 아래에 고양이 이름 UI 없애줘"): 털색 동그라미 아래의 "○○ 고양이" 이름표를 지웠다. 검증: 컴파일 통과, Play Test(`FM_Demo_ward`) 오류 0, `output/screens/ward_noname_1.png`.
- 같은 날 고침(사용자: "랜덤 / 게임시작 폰트 크기가 같게 해줘 · 전체에서 표정이 안나와"): 두 버튼 글씨를 24로 맞추고(랜덤 20, 게임 시작 26이었음), 전체 탭 목록 맨 앞에 표정 10가지를 넣었다(`A.wardItems`, 전체는 3쪽이 됨). 검증: 컴파일 통과, Play Test(`FM_Demo_ward`) 오류 0, `output/screens/ward_all_7.png`(전체 탭에 표정이 먼저 나오고 모자가 이어짐).
- 같은 날 고침(사용자: "아래에 노출되는 알림 UI는 위쪽에서 노출되도록 해줘"): 캠프의 알림(`A.toastLow`)을 아래쪽 재료 칸 옆에서 위쪽 지갑 오른쪽~엔진 메뉴 왼쪽 사이(y 18)로 옮겼다. 가이드 카드가 그 줄로 비켜 서 있으면 알림은 y 150에 선다. 미니게임 중 알림도 아래(H - 128)에서 위쪽 안내 칸 밑(y 96)으로 옮겼다. 검증: 컴파일 통과, Play Test(`FM_Demo_deco`) 오류 0, `output/screens/toast_top_1.png`. 미확인: 미니게임 중 알림과 가이드 카드가 위로 비켜 선 때의 알림 자리는 화면으로 보지 못함.
- 같은 날 고침(사용자: "가이드 UI는 골드 옆에 노출하게 하고, 움직이게 하지마"): 가이드 카드를 칩 아래에서 골드(지갑) 오른쪽(y 14)으로 옮기고, 화살표 대상을 피해 비켜 서던 동작을 없앴다. 칩(최소 폭 400)과 지갑(최소 170)에 최소 폭을 줘서, 단계 글자가 "준비"에서 영업 시계로 바뀌거나 골드 자릿수가 늘어도 카드 자리가 그대로다. 위쪽 알림은 가이드가 보이는 동안 카드 오른쪽에 선다. 별 받기 안내는 늘 칩 아래(y 80). 검증: 컴파일 통과, Play Test(`FM_Demo_end`) 오류 0, `output/screens/guide_fix_3.png`(가이드 7단계 카드가 골드 옆, 알림이 그 오른쪽에 두 줄). 남은 점: 조리대처럼 위쪽 가운데를 가리키는 단계에서는 화살표가 카드와 가까울 수 있음(화면으로 못 봄).
- 같은 날 고침(사용자: "가이드는 별점 아래에, 그리고 1일차 준비 UI의 빈공간은 없애줘 · 알림은 알아보기 쉽게 화면 가운데 위쪽에 노출시켜줘"): 가이드 카드를 칩 아래(16, 76)에 고정(비켜 서지 않음), 칩·지갑의 최소 폭을 없애 다시 글자에 맞춤, 캠프 알림을 화면 가운데(폭 최대 660, y 82)로 옮김. 별 받기 안내는 가이드가 보이면 카드 아래. 검증: 컴파일 통과, Play Test(`FM_Demo_end`) 오류 0, `output/screens/guide_chip_1.png`(알림이 가운데 위쪽), `guide_chip_2.png`(가이드 카드가 칩 아래, 칩에 빈 공간 없음). 남은 점: 가이드 7단계처럼 왼쪽 위 채집 지점을 가리킬 때 화살표와 지점이 카드에 겹친다(카드를 움직이지 말라는 요청에 따라 그대로 둠).

### HealingForest3D 가이드 도구 단계 막힘 고침(2026-12-13)
- 사용자 제보: "가이드 중 남은 50G로 곡괭이나 도끼 중 하나를 2번 사버리면 가이드를 진행할 수 없어".
- 원인: 가이드 7단계(도끼·곡괭이 사기)는 나무·돌 채집도 허용한다. 도끼를 사서(25 G) 나무를 한 번 캐면 남은 횟수가 줄어 `BuyTool`이 다시 팔았고, 남은 25 G가 곡괭이 값으로 남지 않아 7단계 조건(`had.axe and had.pick`)을 채울 수 없었다.
- 바뀐 점(`FMRules.lua` `handlers.BuyTool`): V2 가이드 중에는 이미 산 도구를 다시 팔지 않고 "도끼는 이미 있어요 · 남은 돈으로 곡괭이를 사요"라고 알린다. 가이드가 끝나면 전처럼 다시 살 수 있다.
- 재미스미스 제공 원본 쓰임: 없음(규칙 Lua만 고침). 직접 구현: 위 함수, 테스트 `FMRulesV2Tests` "1b".
- 검증: 격리 Lua 실행기 — 새 테스트는 고치기 전 규칙에서 실패, 고친 뒤 통과. `FMRulesV2Tests` 34/34, `FMRulesTests` 23/23, `FMServerTests` 16/16. Editor MCP로 두 파일을 올린 뒤 디스크 일치 확인. Play Test(`FM_Demo_end`) 오류 0.
- 미확인: 이미 이 상태로 막힌 저장 캠프는 자동으로 풀리지 않는다(가이드 건너뛰기로 진행 가능).
- 상태: 적용·에디터 실행 검증.

### HealingForest3D 공용 창 컴팩트(2026-12-13)
- 사용자 요청: "이러한 UI 전부 컴팩트하게 만들어줘. 위쪽에 제목과 설명은 가운데 정렬로 하고, 버튼에 빈공간은 최대한 없애줘"(목공소 창 캡처).
- 바뀐 점(`FMClient.lua` `A.sheetW`·`A.sheetHeights`·`A.drawSheet`, `A.openSheet`으로 여는 모든 창): 폭 680 → 560(스스로 그리는 창인 이웃 수첩과 치트는 680, 건설 서랍 600), 줄 높이 46/56 → 42/50, 줄 간격 8 → 6, 제목과 맨 위 설명을 가운데 정렬. 큰 버튼은 창 폭을 다 채우던 것을 글자 폭(+48, 최소 150)으로 줄이고, 이어지는 큰 버튼은 한 줄에 나란히 가운데 둔다(뒤 버튼은 높이 0). 줄 안 버튼은 최소 84 → 64, 높이 34 → 30.
- 시험 데모: `FM_Demo_deco`가 건설 탭 다음에 목공소·평판·환경설정 창을 4초씩 연다(로그 `DECO SHEET`).
- 재미스미스 제공 원본 쓰임: GameFramework Lua 그리기. 새 제공 리소스 없음.
- 검증: 컴파일 통과, Play Test(`FM_Demo_deco`) 오류 0, `output/screens/sheet_d_3.png`(목공소: 제목·설명 가운데, 건설·옮기기 버튼이 한 줄), `sheet_d_4.png`(평판: ★2 받기·닫기 한 줄), `sheet_d_5.png`(환경설정: 버튼 셋 한 줄).
- 미확인: 다른 창(정산·랭킹·기록·보석 상점·레시피·조리대·이웃 수첩 등)은 화면으로 하나씩 보지 못함. 버튼이 많은 줄에서 왼쪽 글자와 버튼이 겹칠 수 있음.
- 상태: 적용·에디터 실행 검증.

### HealingForest3D 건설 창 정리와 건설 대상 그림(2026-12-13)
- 사용자 요청: "너무 많은 설명은 제거해줘. 제목은 건설, 그 아래에 있는 설명은 제거, 건물은 건설 게임 ~~ 이 설명도 제거. 이전 / 다음 버튼과 닫기 버튼은 서로 다른 열에 있도록 해줘. 건설할 대상에 대해 이미지도 같이 표시해줘".
- 바뀐 점(`FMClient.lua` `A.buildSheet`): 제목 "건설 · 평점 N" → "건설", 맨 위 자원·분위기 줄과 카드 아래 안내 문장(건물·꾸미기 둘 다) 제거, 쪽 넘김 줄(이전·다음)과 닫기 버튼을 두 줄로 나눔. 카드마다 왼쪽에 건설 대상 그림(`A.thumbOf`: 게임에서 그리는 3D 모델 이름 → `bt_<모델>`)을 넣음.
- 그림 만들기: 게임에 쓰는 모델(`Models/Camp3D/<모델>/HF3D_<모델>.obj`, 이 프로젝트에서 만든 Meshy·Tripo 모델) 44개를 `output/tools/sprites/build_thumbs.html`(three.js, 캠프 카메라 쪽 각도, 투명 배경)로 렌더하고 `thumb_server.ps1`로 `output/art/build_thumbs/`에 저장. `build_thumbs_atlas.ps1`이 비어 있던 `UI/FixedMap/fm_char.png`(텍스처 7, TexChar) 아래쪽 절반에 128 칸으로 넣고 rect 줄을 `build_thumbs_rects.txt`로 씀(FMClient `R`의 `bt_*`). `char_atlas.ps1`은 아틀라스를 새로 그리므로 끝에서 이 스크립트를 부른다.
- 재미스미스 제공 원본 쓰임: GameFramework Lua 그리기, 기존 TexChar 텍스처 칸(새 Inspector 값 없음). 직접 구현: 위 렌더·패킹 도구와 카드 그림 그리기.
- 검증: 컴파일 통과, Play Test(`FM_Demo_deco`) 오류 0, `output/screens/bthumb_3.png`(시설: 테이블·모닥불 광장·대기 의자·메뉴 간판 그림), `bthumb_5.png`(꾸미기 조명 그림). 
- 미확인: 채집 건물·바닥 타일·소품 탭 그림은 화면으로 하나씩 보지 않음(렌더 결과 44개는 시트로 확인). 보석 상점 꾸미기 중 모델이 없는 것은 그림 없이 나온다.
- 상태: 적용·에디터 실행 검증.
- 같은 날 고침(사용자: "꾸미기 종류에서 보석은 제거하고, 보석으로 살 수 있는 아이템은 기본적으로 보여준 뒤 비활성화 상태로 남겨둬. 보석으로 사게 되면 그때 활성화로 표시해줘"): 꾸미기의 "보석" 탭을 없애고 보석 상점 꾸미기(벚나무·꽃덤불·바위 장식)를 소품 탭 끝에 늘 보여 준다. 사기 전에는 그림을 흐리게, "보석 상점에서 사면 놓을 수 있어요", 놓기 버튼 꺼짐. 산 뒤(`A.owns`)에는 보통 소품처럼 켜진다. 시험 데모에 소품 3쪽 추가. 검증: 컴파일 통과, Play Test(`FM_Demo_deco`) 오류 0, `output/screens/gemtab3_2.png`(사지 않은 세 개가 흐리고 꺼짐). 미확인: 보석으로 산 뒤 켜진 모습은 화면으로 보지 않음(같은 `A.owns` 조건을 쓰던 기존 동작).
- 같은 날 고침(사용자: "건설할 때 주변 격자 없애줘"): 놓을 것을 들고 있을 때 주변에 깔던 격자(`fx_grid`, R3 항목 `pgrid`)를 그리지 않는다. 초록·빨강 자리 표시와 구역 표시는 그대로. 검증: 컴파일 통과, Play Test(`FM_Demo_deco`) 오류 0, `output/screens/nogrid2_1.png`(울타리를 칠하는 중 격자 없음).

### HealingForest3D 기본 캠프 줄전구 → 석등(2026-12-13)
- 사용자 요청: "기본 캠프에서 줄전구는 빼고 다른 느낌으로 꾸며줘. 대신 야간에 불을 비추는게 있어야 하긴 해".
- 바뀐 점(`FMClient.lua` 캠프 3D 그리기): 홀 둘레 줄전구 기둥(`post_string` 5개)과 씬의 `HF3D_wires`·`HF3D_bulbs`·`HF3D_bulbs_on`을 늘 숨긴다(꾸미기 화면 포함). 대신 홀 네 귀퉁이에 석등(`stonelamp`, 1.15배)을 세우고 바깥쪽에 작은 꽃덤불을 둔다. 조리대 앞 가운데 기둥 자리는 비운다. 석등은 플레이어가 놓은 석등과 같은 밤 조명(머리 빛 `HEADS`, 바닥 빛 웅덩이)을 쓰고, 영업이 시작되면 차례로 켜진다.
- 그대로인 것: 플레이어가 놓는 줄전구 꾸미기, "다 지은 캠핑장" 치트의 축제 전선.
- 재미스미스 제공 원본 쓰임: GameFramework Lua(`R3.Show`로 씬 오브젝트 숨김). 석등·꽃덤불 모델은 이 프로젝트에서 만든 Meshy·Tripo 모델.
- 검증: 컴파일 통과, Play Test(`FM_Demo_end`) 오류 0, `output/screens/hall_lamp2_1.png`(밤: 석등 네 개에 불), `hall_lamp2_2.png`(낮: 석등과 꽃덤불, 전선 없음).
- 상태: 적용·에디터 실행 검증.
- 같은 날 고침(사용자: "석등과 덤불 없애고, 다른 불빛도 없애줘. 가운데 캠프파이어 불 넣어줘"): 석등·꽃덤불을 빼고, 조리대 옆 고정 불빛 둘과 고양이 발밑 불빛도 없앴다. 홀 가운데(조리대와 첫 테이블 사이, `FMRules` `block.fire` x .5 y .465)에 캠프파이어(`bigfire` 모델 0.6배)를 둔다. 놓은 모닥불처럼 낮밤 내내 불꽃이 흔들리고(FLAMES) 밤에는 바닥을 비춘다. 규칙: 그 자리에는 건물·테이블을 놓을 수 없고, 손님 자리(테이블 위 0.085)가 불 위에 오는 테이블도 놓을 수 없다("캠프파이어 자리예요", 테이블 겹침 검사 뒤). 처음 놓은 자리(y .53)는 첫 테이블 손님 자리와 겹쳐 위로 옮겼다. 테스트 `FMRulesV2Tests` "1c" 추가: 고치기 전 규칙에서 실패, 뒤 통과. 검증: V2 35/35, 첫 가이드 23/23, 서버 16/16, Play Test(`FM_Demo_end`) 오류 0, `output/screens/hallfire2_1.png`(밤: 캠프파이어만 빛남), `hallfire2_2.png`(낮). 미확인: 이미 저장된 캠프에서 불 자리에 놓인 테이블·건물은 그대로 겹쳐 보인다.
- 같은 날 고침(사용자: "손님이 테이블에 앉도록 해줘"): 손님이 테이블 뒤(테이블 y − 0.085)에 서 있던 것을, 통나무 테이블의 걸상 둘(모델 좌우 ±1.3, 앞뒤 ±0.6, 높이 0.48; 손님 번호로 고름) 중 하나로 걸어가 그 위에 올라앉아 테이블을 보게 했다(`A.seatOf`, `walker`의 높이 `h`·바라볼 방향 `yaw`). 펭귄에는 앉는 클립이 없어 기다리기 동작으로 걸상 높이에 올린다. 손님이 테이블 위쪽에 서지 않게 되어, 손님 자리가 불 위에 오는 테이블을 막던 규칙은 걷어 냈다(불 자리 자체는 그대로 막음). 검증: 컴파일 통과, V2 35/35·서버 16/16, Play Test(`FM_Demo_end`) 오류 0, `output/screens/seat4_3.png`(펭귄이 앞쪽 걸상에 앉아 테이블을 봄). 미확인: 한 테이블에 손님 둘이 앉는 모습, 테이블을 돌려 놓았을 때 걸상 위치는 화면으로 보지 않음.

### HealingForest3D 창 테마 4종과 건설 창 가운데(2026-12-13)
- 사용자 요청: "수첩 / 건설 / 설정 / 치트 ui를 각자 특징이 있게 ui를 만들어줘. 그리고 건설도 UI 위치가 화면 가운데에 노출되게 해줘".
- 바뀐 점(`FMClient.lua` `A.sheetFrame`, `V.sheet.theme`): 이웃 수첩은 초록 천 표지 공책(줄 쳐진 종이, 빨간 여백선, 위쪽 링, 리본 책갈피, 수첩 아이콘), 건설은 나무판 틀과 못, 제목 뒤 파란 설계도 띠, 망치 아이콘, 환경설정은 차분한 청록 카드와 위 테두리의 톱니 배지, 치트는 어두운 보라 판, 노랑·검정 주의 띠, 번개 아이콘. 다른 창은 기존 갈색 틀. 창 안 설명 글자색도 테마를 따른다. 건설 창은 오른쪽 서랍 대신 화면 가운데(어두운 막 포함)에 연다.
- 시험 데모: `FM_Demo_deco` 창 단계에 이웃 수첩·치트 추가.
- 재미스미스 제공 원본 쓰임: GameFramework Lua 그리기, 기존 HUD 아이콘 스프라이트(`hudnb`·`hudbuild`·`hudset`·`hudcheat`).
- 검증: 컴파일 통과, Play Test 오류 0, `output/screens/theme_1.png`(건설, 가운데), `theme_4.png`(환경설정), `theme_c_1.png`(이웃 수첩), `theme_d_1.png`(치트).
- 상태: 적용·에디터 실행 검증.

### 2026-12-13 가이드 화살표는 화면 UI 아래, 그리고 UI를 피해서
- 요청: "화면 상의 항상 표시되는 ui는 priority가 가장 높아. 즉, 게임 월드에 보여지는 화살표가 화면 ui에 가려지면 안돼"
- 바뀐 점(`FMClient.lua`): 가이드 화살표(`A.drawGuideArrow`)를 HUD보다 먼저 그려 화면 UI가 항상 위에 오게 함. HUD가 그리는 상자(상태 칩, 지갑, 별 받기, 재료, 오른쪽 아이콘, 영업 버튼, 방 코드)를 `A.hudBox`로 모아 두고(`V.hudRects`), 가이드 카드와 함께 피해서 화살표를 둠: 대상 위(아래로) → 아래(위로) → 왼쪽·오른쪽 순서. 대상이 UI 밑이나 화면 밖이면 카메라가 대상 쪽으로 천천히 움직여(`V.guidePan`, `FMView3D.Follow`) 대상이 드러나면 멈춤. 영업 버튼처럼 화면 버튼을 가리킬 때는 카메라를 움직이지 않음.
- 시험 데모: `FM_Demo_end`가 목공소 고치기 직전에 4초 멈춤("guide arrow at the workshop").
- 재미스미스 제공 원본 쓰임: GameFramework Lua 그리기(그리는 순서), 직접 만든 3D 보기 카메라 이동.
- 검증: 컴파일 통과, Play Test 오류 0, `output/screens/garrow3_1.png`(영업 시작 버튼 위 화살표), `garrow7_3.png`(카메라가 움직여 목공소가 가이드 카드 밖으로 나오고 화살표는 아래에서 위로).
- 상태: 적용·에디터 실행 검증. 휴대폰과 다른 가이드 단계 전부는 확인하지 않음.

### 2026-12-13 설치 바닥 표시는 원형, 설치할 수 있는 칸은 격자로
- 요청: "시설 설치 시 대상의 바닥 영역을 표시하는 이펙트는 타원이 아닌 원형으로 바꿔주고, 바닥에서 어느 위치에 설치할 수 있는지 격자 표시로 보여줘"
- 바뀐 점: 손에 든 것 아래의 바닥 표시(`fx_ok`/`fx_no`), 칠해 둔 장식 아래 표시, 옮기기 고리(`fx_ring`)를 발 영역의 긴 쪽 너비의 원으로(`FMClient.lua`). 설치 격자 `A.placeGrid`: 서버에 손 주변 21×17칸을 한 번에 물어(`FMServer.lua` 새 명령 `ProbeGrid`, Probe와 같은 `FMRules.WhyNot`, 상태는 바꾸지 않음) 놓을 수 있는 칸마다 칸보다 조금 작은 연두색 네모(`fx_zone`)를 깔아 틈이 격자선이 됨. 놓을 수 없는 칸은 비워 둠. 손이 4칸 넘게 움직이거나 종류가 바뀌거나 무언가 놓이면 다시 물음. 손 가까운 13×9칸만 그림. 넓은 땅(V2)은 예전의 큰 구역 상자 대신 격자, Quick 모드는 구역 상자 그대로.
- 재미스미스 제공 원본 쓰임: GameFramework 네트워크 호출(`CallServer`/`CallOwner`), 기존 장면의 `fx_*` 효과 원본을 복제해 크기만 바꿔 씀.
- 검증: 컴파일 통과, FMServerTests 16/16, Play Test 오류 0, `output/screens/pgrid2_1.png`·`pgrid2_3.png`(울타리 칠하기: 원형 표시와 설치 가능 칸 격자).
- 테이블 설치 확인(같은 날): `FM_Demo_end`가 가이드의 두 번째 테이블을 놓기 전 4초 멈춤("table grid hold"). `output/screens/tgrid_1.png`: 홀 구역 안에만 칸이 깔리고, 기존 테이블 둘레(간격)·캠프파이어 자리·손님 길에는 칸이 없음. 오류 0.
- 상태: 적용·에디터 실행 검증(울타리, 테이블). 시설 설치 화면, 휴대폰은 확인하지 않음.

### 2026-12-13 설치 자리가 차지하는 칸은 주황색, 시설 설치 격자 확인
- 요청: "시설 설치할 때도 격자 확인해줘 · 그리고 설치되는 위치의 격자 색상을 바꿔서 자리를 얼마나 차지하는지 보여줘"
- 바뀐 점: 손에 든 것이 차지하는 칸(칸 가운데가 `A.footOf` 발 영역 안, `FMRules.WhyNot`과 같은 크기)을 주황색 네모로 그림(`A.placeGrid`). 테이블 5×3칸, 시설 7×5칸, 장식 3×1칸. 넓은 땅에서 놓을 수 있는 자리의 원형 표시는 초록 채움 대신 노란 원 테두리(`fx_ring`)로 바꿔 주황 칸이 가려지지 않게 함(투명 물체끼리 카메라 거리로 겹침 순서가 정해져, 원보다 먼 칸이 흐려졌음). 놓을 수 없는 자리는 빨간 원 채움 그대로.
- 새 효과 원본 `Models/Camp3D/fx_cell/`(HF3D_fx_cell: obj·mtl·재질·래퍼 프리팹은 `fx_zone` 복사, 그림만 주황 32px에 테두리 진하게, 새 GUID). 장면 `HF3D_World/HF3D_Sources/HF3D_fx_cell`에 Editor MCP `gameframework.instantiate_prefab`로 넣고 `scene.save`.
- 시험 데모: `FM_Demo_end`가 첫 테이블·첫 시설을 놓기 전 4초씩 멈춤("table/bld grid hold"). `FM_Demo_deco`의 시설 단계(벤치·부두·텐트·테이블을 3초씩 손에 듦)로 시설 확인.
- 재미스미스 제공 원본 쓰임: GameFramework WorldObject 복제(3D 보기), Editor MCP 프리팹 배치·장면 저장. 그림은 직접 만듦.
- 검증: 컴파일 통과, Play Test 오류 0, `output/screens/cgrid_2.png`(테이블 5×3 주황 칸), `fgrid3_1.png`(쿠키 왜건 7×5 주황 칸, 노란 원 테두리, 주변 설치 가능 칸), `fgrid3_2.png`(해변 요트).
- 상태: 적용·에디터 실행 검증. 놓을 수 없는 자리(빨간 원)와 주황 칸이 겹친 모습, 휴대폰은 확인하지 않음.

### 2026-12-13 설치 시 바닥 원형 표시 제거
- 요청: "설치 시의 바닥 원형 이펙트는 없애"
- 바뀐 점(`FMClient.lua`): 넓은 땅(V2) 설치에서 손에 든 것 아래의 원(채움·테두리)과 칠해 둔 장식 아래의 원을 그리지 않음. 대신 칸으로 알림: 차지하는 칸은 주황(`fx_cell`), 놓을 수 없는 자리와 지우기 위치는 빨강(`fx_cellno`), 칠해 둔 서 있는 장식도 각자 주황 칸(`A.placeGrid`). Quick 모드는 칸이 없어 원을 그대로 둠. 옮길 것을 고를 때의 고리는 그대로.
- 새 효과 원본 `Models/Camp3D/fx_cellno/`(HF3D_fx_cellno, `fx_zone` 복사에 빨간 그림, 새 GUID), 장면 `HF3D_World/HF3D_Sources/HF3D_fx_cellno`에 `gameframework.instantiate_prefab`로 넣고 `scene.save`.
- 검증: 컴파일 통과, Play Test 오류 0, `output/screens/nodisc_1.png`(울타리 3개, 원 없음, 주황 칸), `nodisc_2.png`(지우기: 빨간 칸), `nodisc_5.png`(쿠키 왜건 7×5 주황 칸, 원 없음).
- 상태: 적용·에디터 실행 검증. 놓을 수 없는 자리의 빨간 칸(지우기 말고 거절)은 화면으로 확인하지 않음. 휴대폰 미확인.

### 2026-12-13 도구는 목공소에서, 도구 없는 채집 지점은 무반응
- 요청: "도끼, 작살, 곡괭이가 필요하면 목공소에서 살 수 있게 하고, 도구가 없을 때 채집 시에는 반응이 없게 해줘"
- 바뀐 점: 도구가 없는 채집 지점을 눌러도 아무 일도 일어나지 않음(`FMClient.lua` `A.useSpot`; 전에는 도구를 파는 창이 열렸음). 지점 아래 "도끼 필요" 표시는 그대로. 도구는 목공소 창의 도구 줄에서만 삼(무너진 목공소·고친 목공소 모두, 기존 `A.toolRows`). 가이드 7단계: 문구 "목공소를 눌러 도끼와 곡괭이를 사요", 화살표가 목공소를 가리킴, 7·8단계에서 목공소 창이 열리도록 허용(`FMRules.lua` `tutAllow`에 workshop). 가이드 끝·건너뛰기 안내 문구도 "목공소에서 사요"로.
- 재미스미스 제공 원본 쓰임: GameFramework Lua(서버 규칙·클라이언트 UI).
- 검증: 컴파일 통과, FMRulesV2Tests 35/35(문구 3곳 맞춤), FMRulesTests 23/23, FMServerTests 16/16, Play Test(`FM_Demo_end`) 오류 0, `output/screens/wtool_1.png`(가이드 7: 목공소 화살표와 새 문구), 가이드가 끝까지 진행됨.
- 상태: 적용·에디터 실행 검증. 도구 없는 지점을 직접 눌렀을 때의 무반응과 7단계의 목공소 창은 화면으로 확인하지 않음(데모는 서버 명령으로 바로 삼). 휴대폰 미확인.

### 2026-12-13 이웃 구역 재배치와 조건 순서
- 요청: "남쪽 - 수달, 남서 - 토끼, 서쪽 - 고양이, 북쪽 - 다람쥐, 북서 - 너구리, 북쪽 뒷숲 - 부엉이, 서쪽 깊은 - 곰, 북서 - 여우 순으로 이웃을 배치하고, 평점과 골드가 비싸지게 해줘"
- 바뀐 점(`FMRules.lua` `V.nb`, `nbOrder`): 남쪽 들머리 수달 20/150 G → 남서 숲 토끼 30/200 → 서쪽 앞숲 고양이 45/300 → 북쪽 숲 다람쥐 60/400 → 북서 샘터 숲 너구리 75/500 → 북쪽 뒷숲과 곶 부엉이 90/600 → 서쪽 깊은 숲 곰 100/700 → 북서 깊은 숲 여우 110/800. 동물은 직업 이름·3D 모델·집·순찰을 그대로 가지고 구역만 옮김. 구역의 범위와 집 자리는 그대로. 요청의 두 "북서"는 순서대로 북서 샘터 숲, 북서 깊은 숲으로 읽음. 조건 값은 기존 8단계를 새 순서에 다시 매김.
- 재미스미스 제공 원본 쓰임: GameFramework Lua 서버 규칙. 클라이언트 코드는 바꾸지 않음(구역 설정을 읽어 그림).
- 검증: FMRulesV2Tests 35/35(이웃 테스트를 새 값으로), FMRulesTests 23/23, FMServerTests 16/16, Play Test 오류 0, `output/screens/nbnew_2.png`(이웃 수첩에 새 배치와 조건).
- 상태: 적용·에디터 실행 검증. 각 구역에 새 동물이 집 앞에 서는 모습은 화면으로 확인하지 않음. 이미 이웃이 정착한 저장 캠프는 같은 구역에 새 동물이 나옴. 프로토타입(camp3d_game.html)은 바꾸지 않음.

### 2026-12-13 두 엔딩을 이웃에 걸기: 수달 = 마시멜로 엔딩, 여덟 이웃 = 마무리 엔딩 (밸런스 20분 / 8시간)
- 요청: "게임 시작 후 대략 20분 정도의 플레이 시간으로 수달만 이웃으로 들여올 수 있도록 밸런스를 잡아줘. 다른 이웃은 모두 잠금 처리해줘. 수달을 이웃으로 들여오면 마쉬멜로 엔딩을 보여주고, 다른 이웃들의 잠금을 풀어줘. 다른 이웃들을 전부 들여올려면 8시간의 플레이할 수 있도록 밸런스를 잡아주고, 마무리 엔딩을 보여주게 해줘. 그리고 마쉬멜로 엔딩과 마무리 엔딩을 퀄리티 있게 다시 만들어줘"
- 규칙(`FMRules.lua`):
  - 잠금: 첫 이웃(`nbOrder[1]`, 수달)이 살기 전에는 다른 구역을 살 수 없음(`api.NbWhy` "샘지기 수달 이웃이 먼저 정착해야 열려요", 화면 값 `ui.nb[id].lock`).
  - 엔딩 조건: 수달이 정착하면 `S.ended`와 `extra.ending`(마시멜로 엔딩, 이후 `Expand`로 건설 잠금 해제). 마지막 이웃이 정착하면 `S.fin`과 `extra.finale`(마무리 엔딩). 넓은 땅 캠프에서 ★5는 더 이상 엔딩을 열지 않음. 건설 잠금 안내 문구는 "수달 이웃을 들인 뒤에 열려요".
  - 수치(최고 평점 / 비용): 수달 180 / 200 G, 토끼 450 / 700, 고양이 800 / 1300, 다람쥐 1200 / 2000, 너구리 1700 / 3000, 부엉이 2300 / 4200, 곰 3000 / 5300, 여우 3800 / 6500.
- 밸런스 근거: 새 시뮬레이터 `output/tools/luarun/FMSimLong.lua`(실행 `run_fm_simlong.sh`, 만드는 스크립트는 FMSim 사본에 시계와 이웃 구매를 더한 것). 잠긴 Single 캠프를 마지막 이웃까지 플레이, 시드 5개: 수달 21분(5개 모두), 마지막 이웃 463~475분(약 7.8시간). 시간 가정은 FMSim과 같음(채집 12초, 건설 35초, 조리 단계 5초, 가이드 5분). 사람의 실제 플레이 시간은 재지 않음.
- 엔딩 연출(`FMClient.lua` `A.startScene` / `A.drawScene` / `A.sceneCam` / `A.sceneActors`): 그림 컷신 대신 3D 캠핑장에서 장면을 이어 붙임. 장면마다 카메라 이동(FMView3D `Look`·`Face`), 시간대(`Night`), 배우(플레이어 고양이와 이웃, 고양이 Animator 상태), 위아래 검은 띠, 제목·자막·이름표, 모닥불 불티, 반딧불, 불꽃, 장면 사이 암전. 화면을 누르면 다음 장면, 왼쪽 위 "건너뛰기"로 끝냄.
  - 마시멜로 엔딩(5장면): 수달의 새 집 → 모닥불 초대 → 마시멜로 미니게임 → 마시멜로의 밤 → 캠핑장 전경과 한줄평. 끝나면 확장 안내 창(남은 일곱 이웃 안내 추가).
  - 마무리 엔딩(13장면): 마을 전경 → 이웃 여덟 집을 차례로(이름표와 한마디) → 모두 모닥불에 둘러앉음 → 불꽃놀이 미니게임 → 불꽃 아래 → 캠핑 일지(함께한 날·요리·이웃·시설·한줄평) → 크레딧(배경을 불투명하게 고침).
- 그 밖: 이웃 수첩에 잠긴 구역 표시("잠김 · 수달이 온 뒤에"), 치트 창 "마시멜로 엔딩"·"마무리 엔딩", 자동 플레이 `FM_Demo_end`가 수달을 살 수 있으면 바로 삼, 새 시험 마커 `FM_Demo_fin`(수달 실제 구매 → 마시멜로 엔딩 → 치트로 전원 정착 → 마무리 엔딩).
- 재미스미스 제공 원본 쓰임: GameFramework Lua(서버 규칙·클라이언트 UI), WorldObject 복제와 자유 카메라(3D 보기), 제공 Animator 상태(Pspsps: Hi·Sit·Victory·Cute1 등), 기존 미니게임 `mallow`·`fireworks`. 새 그림·모델 없음. 예전 그림 컷신(`CUTS`)은 넓은 땅이 아닌 캠프용으로 남김.
- 검증: 컴파일 통과, FMRulesV2Tests 35/35(잠금·두 엔딩·새 수치), FMRulesTests 23/23, FMServerTests 16/16, Play Test(`FM_Demo_fin`) 스크립트 오류 0으로 두 엔딩이 끝까지 재생(mallow 5장면, fin 13장면, 확장 `ext true`, 잠금 해제 확인). 캡처 `output/screens/fin3_1.png`(수달 집), `fin_2.png`(마시멜로의 밤), `fin_3.png`(한줄평), `fin_5.png`(이름표), `fin2_2.png`(모두 모닥불), `fin_10.png`(불꽃 아래), `fin_11.png`(캠핑 일지), `fin2_4.png`(크레딧).
- 상태: 적용·에디터 실행 검증. 미확인: 첫 장면 고양이 자리의 마지막 조정(항아리 앞으로 조금 옮김)은 캡처하지 않음, 화면을 눌러 넘기기와 건너뛰기, `FM_Demo_end`로 치트 없이 수달까지 가는 전체 플레이, 멀티(친구 화면)에서의 엔딩, 휴대폰. Play Test 중 한 번 Unity 라이선스 알림("오프라인 유예 기간 종료")으로 화면이 멈춰 다시 실행함. 프로토타입(camp3d_game.html)은 바꾸지 않음.

### 2026-12-13 전체 밸런스 다시 맞춤: 평점·요리 수입·채집·행상을 이웃 8시간 흐름에 맞춤
- 요청: "이웃 뿐만이 아니라 평점 / 요리할때 얻는 금액, 채집, 행상 모두 맞춰서 밸런스 다시 만들어줘"
- 문제: 이웃만 20분/8시간으로 늘렸더니 나머지는 예전 그대로였음. 평점으로 열리는 것(별·시설·꾸미기·행상)이 평점 120에서 모두 끝나고, 요리 가격(28~95 G)과 시설 비용(20~200 G)이 이웃 비용(수천 G)과 자릿수가 달랐음. 당근·버섯은 수백 개씩 남았음.
- 바뀐 수치(`FMRules.lua` 기본값과 `Gameplay/Tables/*.csv`를 같은 값으로; 서버는 CSV를 읽어 기본값 위에 덮어씀):
  - 평점(별): ★2 50 / ★3 150 / ★4 1000 / ★5 2900, 하룻밤 매출 조건 100 / 200 / 450 / 800 (전: 15·40·70·100, 60~120).
  - 요리 가격: 조개 수프 28, 허브 생선구이 40(그대로), 허브 당근구이 36→55, 버섯꼬치 50→90, 버섯 솥밥 95→180. 하룻밤 매출이 약 160 G에서 약 900 G로 자람.
  - 시설: 해금 평점 0~4800, 비용 25~4000 G(전: 0~110, 20~200). 테이블 40 / 120 / 300 / 600 / 1000 G. 건조대 접시당 5→15 G.
  - 채집: 텃밭·버섯 원목 최대 3→2채. 지점 횟수와 수확량은 그대로.
  - 행상: 해금 평점 0~1500, 가격 15~120 G(쌀 8→15, 오늘의 재료 14→15, 채소 16→20, 묶음 20→30, 숫돌 20, 튼튼한 도구 80, 비료 30, 큰 바구니 80, 향신료 30, 차 40, 전단 60, 축제 등불 100, 초대장 120). 행상 전용 꾸미기 60~200 G.
  - 꾸미기: 해금 평점 0~3000, 비용 2~400 G.
  - 이웃(평점 / 비용): 수달 180 / 200, 토끼 500 / 800, 고양이 1000 / 1800, 다람쥐 1500 / 3000, 너구리 2100 / 5000, 부엉이 2900 / 8000, 곰 4000 / 11000, 여우 6000 / 15000.
  - 그대로 둔 것: 서빙당 평점(+12/+10/+7 등), 팁 비율, 영업 시간·손님 간격, 도구 값(가이드가 그 값에 맞춰져 있음), 지점 횟수.
- 시뮬레이터(`output/tools/luarun/FMSimLong.lua`): 모자란 재료만 채집하도록 고침(전에는 매일 모든 지점을 다 써서 하루가 실제보다 2배 길게 나왔음), 쌀은 6개까지만 삼, 하루마다 이동·창 조작 45초를 더함, 건설 순서를 해금 순서로.
- 결과(시드 5개): 수달 20분, 토끼 61~69분, 고양이 105~112분, 다람쥐 152~157분, 너구리 201~211분, 부엉이 275~280분, 곰 362~365분, 여우 473~481분(약 8시간). ★4 약 110분, ★5 약 275분. 하루 평균 낮 172초(채집 140초), 밤 99초.
- 치트: 평점 치트가 양을 받음(`cheats.rep` n), 치트 창에 "+500" 추가, "전부 열기"는 평점 6000으로. 데모 `FM_Demo_deco`의 평점 치트를 3200으로.
- 재미스미스 제공 원본 쓰임: 데이터테이블(DataTableService, `Gameplay/Tables/*.csv` 6개 수정), GameFramework Lua 서버 규칙.
- 검증: FMRulesV2Tests 35/35(기대값을 새 수치로), FMRulesTests 23/23, FMServerTests 16/16, 컴파일 통과, Play Test 오류 0, 서버 로그 `[FM] tables: read Recipes=5 Stars=4 Gathering=7 Tools=6 Buildings=20 Decor=22 Peddler=14 General=68 Minigame=104`(거절된 값 없음), `output/screens/bal_2.png`(평점 3200, "+500" 버튼).
- 상태: 적용·에디터 실행 검증(표 읽기까지). 미확인: 시간은 시뮬레이션 값이고 사람이 플레이한 시간은 재지 않음(시뮬 플레이어는 손님 8명 중 6~7명만 받고, 꾸미기와 행상 부스트는 사지 않음). 건설 창·행상 창에 새 가격이 뜨는 화면, `FM_Demo_end` 전체 자동 플레이, 휴대폰. 이웃 수치는 표가 아니라 규칙 파일에만 있음(데이터테이블 등록은 에디터에서 사람이 해야 해서 표를 새로 만들지 않음). 이미 진행한 저장 캠프는 지어 둔 것을 그대로 가지지만 새로 열리는 조건은 새 평점 기준을 따름. 프로토타입(camp3d_game.html)은 바꾸지 않음.

### 2026-12-13 요리 수입을 줄이고 돈 관련 수치를 전체적으로 낮춤
- 요청: "요리로 주는 돈을 줄이고, 전체 밸런스를 조금 낮춰줘"
- 해석(직접 정함): 요리 가격을 내리고, 돈으로 치르는 값(시설·테이블·행상·꾸미기·이웃)을 함께 약 30% 내림. 평점 조건과 20분 / 8시간 흐름은 그대로 둠.
- 바뀐 수치(`FMRules.lua` 기본값과 `Gameplay/Tables/*.csv` 같은 값):
  - 요리 가격: 조개 수프 28→24, 허브 생선구이 40→34, 허브 당근구이 55→44, 버섯꼬치 90→65, 버섯 솥밥 180→120. 하룻밤 매출 약 130 G에서 약 650 G(전: 160→900).
  - 별의 하룻밤 매출 조건: 100 / 200 / 450 / 800 → 80 / 150 / 320 / 550.
  - 시설 비용 25~4000 → 20~2800 G, 테이블 30 / 80 / 200 / 400 / 700 G, 건조대 접시당 15→10 G.
  - 행상: 쌀 10, 오늘의 재료 12, 채소 15, 묶음 20, 숫돌 15, 튼튼한 도구 60, 비료 20, 큰 바구니 60, 향신료 20, 차 30, 전단 40, 축제 등불 70, 초대장 90. 행상 전용 꾸미기 40~140 G.
  - 꾸미기 비용 2~280 G.
  - 이웃 비용: 150 / 550 / 1250 / 2100 / 3500 / 5600 / 7700 / 10500 G(평점 조건 180~6000은 그대로).
  - 그대로: 가이드 서빙 보상 50 G, 도구 값, 평점 관련 값 전부, 채집.
- 결과(`FMSimLong`, 시드 5개): 수달 22분, 토끼 61~66분, 고양이 105~115분, 다람쥐 153~169분, 너구리 203~215분, 부엉이 271~289분, 곰 356~375분, 여우 460~477분. ★4 약 110분, ★5 약 280분.
- 재미스미스 제공 원본 쓰임: 데이터테이블(CSV 6개 수정), GameFramework Lua 서버 규칙.
- 검증: FMRulesV2Tests 35/35(기대값을 새 수치로), FMRulesTests 23/23, FMServerTests 16/16, Play Test 오류 0, 서버 로그 `[FM] tables: read Recipes=5 Stars=4 Gathering=7 Tools=6 Buildings=20 Decor=22 Peddler=14 General=68 Minigame=104`(거절된 값 없음).
- 상태: 적용·에디터 실행 검증(표 읽기까지). 미확인: 시간은 시뮬레이션 값이고 사람이 플레이한 시간은 재지 않음. 건설 창·행상 창의 새 가격 화면, 휴대폰. 프로토타입(camp3d_game.html)은 바꾸지 않음.

### 2026-12-13 특선 접시: 재료를 2배로 써서 평점을 올림
- 요청: "평점을 높이기 위해 재료를 사용하게 하고 싶은데" → 네 가지 안 중 "1번으로 해줘"(특선 요리).
- 규칙(`FMRules.lua`): `Cook`에 `special = true`를 보내면 재료를 2배로 쓰고 접시에 `sp`가 붙음. 서빙할 때 평점 +10(`V.specialRep`, 값·팁은 그대로). 넓은 캠프에서 가이드를 마친 뒤에만. 화덕의 둘째 접시도 특선이며 재료를 따로 2배 씀. `View`에 `make2`, `specialRep`.
- 화면(`FMClient.lua`): 조리 창에 "특선 ×2" 버튼과 설명 한 줄, 조리대의 특선 접시에 금색 테두리와 "특선" 표시, 조리 결과에 "특선 평점 +10".
- 보너스 크기: +3·+5로는 채집 시간이 하루 140초→230초로 늘어 쓰지 않는 쪽이 약 100분 빨랐음. +10으로 정함.
- 함께 바꾼 이웃 수치(평점 / 비용): 다람쥐 1500 / 1900, 너구리 2300 / 2800, 부엉이 3400 / 4000, 곰 5000 / 4700, 여우 7500 / 6000 (수달·토끼·고양이는 그대로).
- 표: `General.csv`에 `specialRep,10` 행 추가.
- 시뮬(`FMSimLong`, 특선을 만들 수 있을 때마다 만드는 플레이어, 시드 5개): 수달 21분, 마지막 이웃 480~501분, ★5 약 150분. 특선을 전혀 쓰지 않으면 547~555분(시드 2개).
- 재미스미스 제공 원본 쓰임: 데이터테이블(General), GameFramework Lua 서버 규칙·클라이언트 UI.
- 검증: FMRulesV2Tests 36/36(특선 테스트 추가), FMRulesTests 23/23, FMServerTests 16/16, 컴파일 통과, Play Test(`FM_Demo_end`) 스크립트 오류 0.
- 상태: 적용. 미확인: 에디터 실행에서 특선 조리가 실제로 이뤄진 기록과 조리 창·접시 화면은 확인하지 못함(요청으로 중단). 사람이 플레이한 시간, 휴대폰. 초반에는 돈이 모자라 특선을 계속 쓰면 토끼 이웃이 61분→80~90분으로 늦어짐.
### HealingForest3D 치트 "다 지은 캠핑장"을 지금 이웃 8명에 맞춰 다시 배치(2026-12-12)
- 사용자 요청: "재미스미스 다지은캠핑장 치트를 현재 이웃에 맞춰 다시 만들어줘".
- 원인(코드 관찰): 치트가 집을 옛 자리 `SHOW.house`로 옮겼다(남쪽 다람쥐 집은 카메라가 닿지 않는 (.6, 1.74)). 그래서 같은 날 정한 캠핑장 쪽 집 자리와 고양이 구역이 반영되지 않았다. 또 집 자리를 첫 자리로 되돌리면 야시장·밭·길이 남쪽·서쪽 집과 마당에 겹쳤다.
- 바뀐 점: `SHOW.house`를 없앴다. 이제 집 8채가 모두 자기 구역의 첫 집 자리(`V.nb[id].house[1]`)에 선다. `yardOf`에서 집마다 마당 범위를 잡는다. 주민 반대쪽으로 .25, 주민 쪽으로 .17, 집 뒤 .13에서 앞 .34까지이며, `A.NB_YARD` 소품과 `A.NB_PATTERNS` 순찰 범위를 기준으로 했다. 마당이나 건물 밑에 떨어지는 건물·꾸미기·길 타일·등불·별등·풀·꽃·노점·벚나무·전구줄은 놓지 않고, 마당 안의 나무는 베어 낸다. 배치도 새로 짰다.
  - 마을: 수달·고양이 집 아래 북쪽 흙길(y .22), 곰·여우 집 아래 서쪽 흙길(y .92), 두 집 줄 사이 세로길이 있다. 깊은 북쪽 숲은 숲길로 한 바퀴 돌고, 부엉이 집 문까지 북쪽 길이 이어진다.
  - 밭: 고양이 집과 여우 집 사이에 우물·버섯 원목이 있다. 서쪽 끝에는 대장간·돌무더기 터·장작 헛간·쿠키 왜건, 남서 구석에는 텃밭 3·허브 화단이 있다. 수달 집과 너구리 집 사이에는 허브 화단 2, 부엉이 집 옆에는 버섯 원목, 곶 끝에는 건조대가 있다.
  - 야시장: 다람쥐·토끼 집 아래 돌길 거리(y 1.56)로 옮겼다. 거리를 따라 노점 4개가 서고, 가운데에 큰 캠프파이어, 위에 전구줄이 있다. 모닥불 광장은 손님 길 건너편 (.63, 1.5)에 둔다.
  - 홀·해변: 테이블 5개, 해변, 등대는 그대로 둔다. 간판·벤치는 곰 마당을 피해 조금 옮겼다.
  - 치트를 쓴 뒤 보는 위치를 (.2, 1.3)으로 바꿨다. 결과 문구에 이웃 수와 실제로 놓인 개수를 넣는다.
- 재미스미스 제공 원본: 새로 쓴 것 없음(기존 건물·꾸미기·소품 모델, Editor MCP `gameframework.patch_lua_script`·`lua.check_syntax`). 직접 구현: `FMRules.lua` `SHOW`·`yardOf`·`cheats.pretty`.
- 활용 아이디어: 치트 하나로 "이웃이 모두 정착한 마을"을 보여 준다. 집과 주민 마당이 비어 있어 이웃 8명이 저마다 일하는 모습과 야시장이 함께 보인다.
- 검증: 격리 Lua 실행기로 치트를 실행하고 배치를 지도 그림으로 확인했다. 집 8채가 모두 첫 자리에 섰고 마당과 겹치는 것이 없다. 규칙 테스트 FMRulesV2Tests 33·FMRulesTests 23 통과. 에디터 패치 결과 해시가 시험한 파일과 같다. `lua.check_syntax`는 경로 검사에서 바꾸지 않은 FMServer.lua도 "Unable to validate"였다. 내용으로 검사하니 유효로 나왔다(경고만 있음). Editor.log에서 FMRules 가져오기를 확인했다.
- 미확인: 에디터 Play에서 치트를 눌렀을 때 화면(야시장이 카메라 아래쪽 끝 y 1.6~1.8 근처라 가까이 당겨야 보일 수 있음), 모바일.
- 상태: 적용(에디터 실행 검증 전).

### HealingForest3D 수달 집 키우기(2026-12-12)
- 사용자 요청: "수달 집 너무 작은데? 좀 키워줘".
- 원인(코드·원본 그림 관찰): 이웃 집 모델은 모두 받침 5.6 × 5.6에 맞춰져 있다. 수달 집(`house_otter`)은 옆에 붙은 미끄럼틀과 연못까지 이 크기 안에 들어가서, 집 몸체가 다른 집보다 작게 나온다.
- 바뀐 점(`FMClient.lua`):
  - 집마다 따로 곱하는 크기 `A.NB_HOUSE_SZ = { otter = 1.3 }`을 두고 수달 집만 1.3배로 그린다.
  - 집이 커진 만큼 문 앞 돌길 시작을 받침 앞쪽으로 옮겼다(.12 × 0.3).
  - 수달 마당의 건조대(.15 → .2)와 통(-.11 → -.13)을 바깥으로 옮겼다.
  - 순찰 패턴의 서는 자리(연못 헤엄 (.1, .015) → (.13, .02), 건조대·통 앞)도 함께 바깥으로 옮겼다.
- 재미스미스 제공 원본: 새로 쓴 것 없음(Meshy로 만든 집 모델과 AssetBox 소품은 그대로). 직접 구현: 위 Lua 값.
- 검증: 에디터 MCP 패치 뒤 다시 읽어 변경을 확인했다. `lua.check_syntax`는 내용으로 검사해 유효로 나왔다. 격리 Lua 5.3 실행기에서 FMClient 컴파일이 통과했다. Editor.log에서 가져오기를 확인했다.
- 미확인: 에디터 Play에서 본 실제 크기(1.3이 알맞은지), 연못·건조대·수달 동선이 화면에서 겹치지 않는지. 또 규칙의 집 터(`nbHouse.foot` .09 × .11)는 그대로라서, 커진 받침 가장자리(약 .114 × .156) 가까이에 건물을 지을 수 있다.
- 상태: 적용(에디터 실행 검증 전).

### 덤불 소품 Bush_Round_L 충돌체 경고 고침(2026-12-12)
- 사용자 보고: 장면을 열 때 `Couldn't create a Convex Mesh from source mesh "Round_Bush_L" within the maximum polygons limit (256)` 경고가 난다.
- 원인: AssetBox에서 가져온 소품 `Environment/Props/Bush_Round_L.prefab`의 MeshCollider가 Convex로 켜져 있었다. 덤불 메시는 다각형이 256개를 넘어서, Unity가 일부만 감싼 볼록 껍질을 대신 썼다.
- 고침: 프리팹의 MeshCollider `m_Convex`를 1에서 0으로 바꿨다. 이 소품은 Rigidbody 없이 서 있는 장면 소품이라 Convex가 필요 없고, 볼록 껍질 대신 원래 메시 모양 그대로 충돌한다. 장면(`CampingRestaurant`·`KawaiiIsland_v3`)에서 이 값을 따로 덮어쓴 곳은 없다.
- 검증: Unity가 프리팹을 다시 불러온 것을 Editor.log에서 확인했다. 에디터 MCP로 `HF3D_World/HF3D_Sources/Bush_Round_L`의 MeshCollider를 읽어 `Convex = false`임을 확인했다.
- 미확인: 장면을 다시 열었을 때 경고가 사라지는지(경고는 장면을 불러올 때 난다). Convex가 켜진 다른 소품 10개는 다각형 한도 안이라 그대로 두었다.
- 상태: 적용.

### AI 생성 애셋을 전용 폴더 `AIGenerated/`로 모으기 (2026-12-13)
- 사용자 요청: "AI로 생성한 애셋은 프로젝트 내에서 별도의 폴더로 관리해줘".
- 재미스미스 제공 원본: 새로 쓴 것 없음. 옮긴 것은 모두 외부 생성물(Meshy, Tripo, Higgsfield, Codex 내장 이미지 생성)이며 제공 실적이 아니다.
- 한 일: `Assets/Vulcanus/MyAssets/HealingForest/AIGenerated/`를 만들고 AI 생성 애셋을 `.meta`와 함께 옮겼다(`git mv`, 이름 바꿈 1,179건 모두 내용 동일, GUID 그대로).
  - `Models/Camp3D/<id>` 82개(`models.csv`의 모든 행, `tree_cherry` 제외) → `AIGenerated/Models/Camp3D/<id>`
  - `Models/Characters/Neighbors` → `AIGenerated/Models/Neighbors`
  - `UI/FixedMap` → `AIGenerated/UI/FixedMap`
  - `UI/Farming`(`craft_mark.png` 제외), `UI/Cooking`(`cr_cooking_fx_atlas.png` 제외), `UI/Icons/cr_pin_atlas_v2.png` → `AIGenerated/UI/…`
  - `Tests/FixedMap/fm_map.jpg` → `AIGenerated/Tests/FixedMap/`
- 그대로 둔 것: AI 모델에서 파생한 사본(`rock_*_lite`, `bush_*_lite`, `workshop_ruin`), 직접 만든 모델·타일·소리, AI 생성 여부가 기록에 없는 `cr_cooking_fx_atlas.png`. 그림 묶음 `fm_s1`·`fm_s2`·`fm_bg*`에는 직접 그린 아이콘도 섞여 있으나 파일 단위로 옮겼다.
- 함께 고친 것: Addressables `GF_User_Config.asset`과 `GameFrameworkPackingConfig.asset`에 적힌 경로 문자열, 도구 스크립트의 경로(`make_model_prefabs.ps1`, `bake_scene.ps1`, `make_neighbor_model.sh`, `char_acc.csv`, `sprites/` 6개, `Editor/Tools/make_gather_art.ps1`). 폴더 안내와 도구별 목록은 `AIGenerated/README.md`, 옮긴 경로 표는 `output/tools/ai_assets_moves.tsv`.
- 방법: 에디터가 꺼져 있고 Editor MCP(`zammy_editor`) 도구 목록을 불러오지 못해 파일 이동으로 했다(Palette에는 이동 도구가 없다).
- 검증: 옮긴 뒤 `.meta` 짝 누락 0, 남은 고아 `.meta` 0, 프로젝트 안 GUID 중복 0, 고친 PowerShell 스크립트 4개 문법 오류 0.
- 미확인: 에디터를 열어 다시 가져온 뒤 Scene·프리팹 참조가 유지되는지, Addressables 주소가 에디터에서 다시 만들어질 때 같은 값인지, Play Test. Lua 주석에 남은 옛 경로(`FMClient.lua`, `CRGameplayClient.lua`, `CRCookingRules.lua`)는 고치지 않았다.
- 상태: 적용, 실행 미검증.

### 별 등급 제거 · 단계는 이웃 수를 따름 (2026-12-14)

- 사용자 요청: "별점을 없애줘", "앞으로 밸런스는 이웃을 구매를 기점으로 한다", "재미스미스 게임 바로 적용해줘". 프로토타입(`output/prototype/camp3d_game.html`)에서 먼저 바꾼 뒤 옮겼다.
- 변경(제공 기능 활용의 변경): **데이터테이블 `Stars`를 더 이상 읽지 않는다.** `FMRules.lua`에서 `V.stars`와 `Stars` 표 읽기를 뺐다. `Gameplay/Tables/Stars.csv`와 `FMServer.lua`의 표 이름 목록(`BALANCE.names`)에는 `Stars`가 남아 있으나 쓰이지 않는다(정리는 후속). 나머지 8개 표(Recipes·Gathering·Tools·Buildings·Decor·Peddler·General·Minigame)는 그대로다. `Recipes`의 `Star` 열은 이제 "그 요리가 열리는 단계"다.
- 직접 구현(Lua): `FMRules.lua` `syncV2`가 `S.star`를 단계(1 + 정착한 이웃 수, 최대 5)로 맞춘다. 요리 해금·테이블 한도·손님 종류 수·미니게임 난이도가 이 단계를 따른다. 넓은 캠프에서 `Goal`은 nil이라 `CanClaim`·`Claim`은 거절한다. `Party`(구역 구매)는 새로 열린 요리와 테이블 한도를 안내한다. 치트 `star`는 단계 고정(`S.stageFix`, 0이면 자동). `FMClient.lua`는 왼쪽 위 별 배지와 "★ 받기" 창을 빼고 평점·이웃 수·다음 이웃이 여는 것을 보여 준다. 저장 목록의 "별 N개", 기록의 "가장 많이 받은 별", 치트의 "다음 ★ 조건 채우기"도 뺐다. 옛 한 화면 캠프(`quick`)의 별 규칙은 그대로다.
- 플레이 효과: 진행의 기준이 이웃 구매 하나로 모인다. 평점은 건물·꾸미기·행상·이웃 구역의 문턱으로 남는다.
- 검증: FMRulesV2Tests 36/36(별 테스트를 단계 테스트로 교체), FMRulesTests 23/23, FMServerTests 16/16, FMFlowSim 45/45. FMSimLong 5개 시드: 수달 22~27분(전과 같음), 둘째 이웃 108~114분(전 61~66분), 마지막 이웃 502~518분(전 480~501분).
- 미확인: Play Test(화면 배치, 치트 창의 단계 버튼 6개가 한 줄에 들어가는지), `lua.check_syntax`(FMRules·FMClient "Unable to validate", 테스트 파일 시간 초과 — 로컬 실행기로는 세 파일 모두 읽힘). 엔딩 화면의 "별 다섯 캠핑장의 밤" 문구는 엔딩 작업 세션과 겹쳐 손대지 않았다. 둘째 이웃이 늦어진 만큼의 밸런스 재조정은 하지 않았다.
- 상태: 적용, 규칙 테스트 통과, 에디터 실행 미검증.

### 이웃 기준 밸런스 재조정 (2026-12-14)

- 사용자 요청: "밸런스 다시 맞추기". 별 등급을 뺀 뒤 요리가 이웃과 함께 열리면서(당근구이는 수달, 버섯꼬치는 둘째, 솥밥은 셋째 이웃) 이웃 사이의 수입이 줄어 둘째 이웃이 약 110분, 마지막 이웃이 502~518분으로 밀렸다.
- 변경(직접 구현, `FMRules.lua`의 `v2.nb` 기본값. 이웃 값은 데이터테이블에 없다): 정착 비용 토끼 550 → 300, 고양이 1250 → 500, 다람쥐 1900 → 1200, 너구리 2800 → 1700, 부엉이 4000 → 2800, 곰 4700 → 3800 G. 여우는 6000 G 그대로, 평점 문턱만 7500 → 8600. 수달(평점 180, 150 G)과 나머지 평점 문턱은 그대로다. 제공 기능의 추가·제거는 없다.
- 검증(FMSimLong, 시드 5개, 특선 접시를 쓰는 플레이어): 수달 22~27분, 토끼 48~63분, 고양이 105~117분, 다람쥐 143~157분, 너구리 198~202분, 부엉이 252~283분, 곰 358~366분, 여우 462~473분. 재조정 전(별 제거 직후) 22~27 / 108~114 / 162~190 / 214~239 / 298~305 / 373~388 / 430~446 / 502~518분, 별이 있던 때 둘째 61~66분·마지막 480~501분. 특선을 한 번도 안 쓰면 약 10시간(문턱 8200에서 잰 값 569~577분, 8600에서는 다시 재지 않음). FMRulesV2Tests 36/36, FMRulesTests 23/23, FMServerTests 16/16, FMFlowSim 45/45.
- 미확인: 사람 손 플레이 시간(시뮬 플레이어의 시간 모델 기준이다), Play Test. 프로토타입(`camp3d_game.html`)은 이웃을 요리 카드로 들이는 다른 방식이라 옮길 수치가 없다.
- 상태: 적용, 규칙 테스트·시뮬 통과, 에디터 실행 미검증.

### 2026-12-14 두 엔딩(마시멜로·마무리)을 영화처럼 다시 연출
- 요청: "마쉬멜로 엔딩, 마지막 불꽃놀이 엔딩 게임 퀄리티 있게 바꿔줘". 프로토타입(`output/prototype/camp3d_ending.js`, `camp3d_game.html`)에서 먼저 만들어 승인("옮겨 줘")받은 뒤 `FMClient.lua`로 옮김.
- 문제: 장면이 카메라 이동과 자막뿐이라 인물이 서 있기만 했고, 장면 사이가 전부 암전이었으며, 불꽃은 화면 좌표에 무작위로 터지는 원 하나, 크레딧은 단색 배경이었다.
- 바뀐 것(직접 구현, `FMClient.lua` 장면 재생기 `mallowShots`·`finShots`·`K.*`·`A.drawScene`·`A.sceneCam`·`A.sceneActors`·`A.sceneTap`):
  - 장면 박자(`beats`): 정해진 초에 말풍선(타자 효과, 말하는 이 이름표), 머리 위 표시(하트·음표·반짝·느낌표), 효과음, Animator 상태 잠깐 바꾸기, 모닥불 점화 빛, 카메라 밀기.
  - 장면 전환(`tr`): 암전(fade) 외에 빠른 회전(whip, 이웃 집 순회), 흰빛(flash, 미니게임 직후), 이어 찍기(cont). 카메라는 손으로 든 듯한 미세한 흔들림, 불꽃이 터질 때 떨림.
  - 마시멜로 엔딩 8장면: 수달 인사 → 둘의 대화("이사 선물로 마시멜로를…") → 해 질 녘 모닥불로 걸어가 앉고 불이 오름 → 마시멜로 미니게임 → 건배(미니게임 점수에 따라 대사가 달라짐, 꼬치에 꽂은 마시멜로) → 모닥불을 도는 밤 → 캠핑장 전경·한줄평·이웃 여덟 자리(온 이웃/아직 올 이웃) → "첫 번째 이야기 · 첫 이웃" 장 카드.
  - 마무리 엔딩 16장면(이웃 8집일 때): 마을 전경 → 이웃 집 순회(집마다 동작, 음계가 한 음씩 오르는 소리, 스티커·한마디가 타자되는 이름표, 진행 점) → 사방에서 모닥불로 걸어와 앉음 → 고양이의 한마디 → 불꽃놀이 미니게임 → 불꽃 쇼(땅에서 솟아 터지는 로켓 17발: 모란·고리·이중·버들·하트·별·튀는 불꽃, 터질 때 화면·바닥 빛과 이웃들의 점프) → 반대편에서 본 얼굴(불꽃 빛이 얼굴에 비침) → 캠핑 일지(숫자가 올라가고, 이웃 도장이 하나씩 찍히고, "마을 완성" 인장) → 밤의 캠핑장 위로 흐르는 크레딧과 "고마워요!" 끝 카드(탭 한 번은 끝 카드로, 한 번 더는 캠핑장으로).
  - 안내 문구("화면을 누르면…")는 처음 몇 초만 보임. 시연 봇(`FM_Demo_fin`)의 단계 제한 시간을 엔딩 길이에 맞춤(120초·300초).
- 재미스미스 제공 원본 쓰임(새로 들인 것 없음, 쓰임을 넓힘): 제공 Animator 상태(Pspsps: Hi·Cute1·Yes·Victory·Jump·Sit·Walk·IdleA)를 박자에 맞춰 전환, 자유 카메라(FMView3D `Look`·`Face`)로 180도 반대편 샷, `Camera:WorldToScreenPoint`(`A.px`)로 불꽃·말풍선을 캠핑장 좌표에 고정, Scene의 효과음 AudioSource(`CR_Mini_whoosh`·`thud`·`crack`·`sizzle`·`clink`·`pluck`, `CR_SfxPickup`의 pitch로 음계), 기존 미니게임 `mallow`·`fireworks`, 인트로 스티커 그림(`intro_stk_*`)을 이름표·일지 도장에 재사용. 새 그림·모델·소리 없음. 불꽃 모양·말풍선·카드 그리기는 직접 구현(2D 셀 풀 `G.*`).
- 검증: 프로젝트 Lua 런타임(tolua, Lua 5.3)으로 `FMClient.lua` 컴파일 통과. Play Test(임시 마커 `FM_Demo_fin`, 검증 뒤 삭제): 스크립트 오류 0으로 mallow 8/8 장면(미니게임 포함) → 확장 창(`ext true`, 잠금 해제) → fin 16/16 장면(불꽃놀이 미니게임 포함, 크레딧 끝까지) → `SCENE fin over`, `errors=nil err3=nil`. 콘솔 Error 0.
- 미확인: 화면 구도(말풍선·불꽃·이름표 위치는 좌표 계산으로만 맞췄고 눈으로 본 적 없음), 반대편 샷(yaw 160~195)의 배경, 탭으로 넘기기·건너뛰기·크레딧 두 번 탭의 실기 확인(프로토타입에서는 확인), 멀티, 휴대폰. 에디터 MCP `lua.check_syntax`는 이 파일 경로에서 "Unable to validate"로 실패(내용 직접 전달은 동작)해 위 컴파일 검사로 대신함. 프로토타입의 낮은 카메라(고도 22~34도)는 엔진에서 숲 띠 너머가 보일 수 있어 44~46도로 옮김.
- 상태: 적용·에디터 실행 검증(로그 기준). 커밋 안 함.

### 2026-12-15 마무리 엔딩의 불꽃놀이 미니게임 연출 다시 만들기
- 요청: "마지막 엔딩 불꽃 놀이 미니게임을 퀄리티 있게 바꿔줘 그리고 재미스미스에 바로 적용해줘"(프로토타입에는 이 미니게임이 없어 `FMClient.lua`에 바로 적용).
- 문제: 불꽃이 전부 같은 원형 한 겹이었고, 피날레 불꽃은 하늘에 갑자기 나타났으며, 폭죽은 색 막대, 배경은 단색 두 띠, 소리는 톤 하나였다.
- 바뀐 것(직접 구현, `FMClient.lua` `fwBurst`·`KIND.fw.pop`·`starDone`·`tick`(finale)·`draw`). 규칙(불 붙이기 3 → 힘 모아 쏘기 3 → 고리에서 터뜨리기 → 별 그리기 → 피날레)과 판정 수치는 그대로다.
  - 불꽃 모양 5종: 모란(속에 밝은 심), 고리, 버들(길게 늘어져 떨어짐), 하트, 별. 불티는 빠르게 퍼졌다 느려지고, 가라앉고, 깜빡이며, 절반은 꼬리를 남긴다. 터질 때 하늘 전체와 강둑이 불꽃 색으로 물들고 구경꾼 실루엣이 밝아지며 뛴다.
  - 쏘아 올린 세 발은 각각 모란·고리·버들로 터지고 잘 맞추면 흰 고리가 겹친다. 별을 다 그리면 큰 금빛 별 모양으로 터진다. 피날레는 강둑에서 솟아오른 뒤 터지고(솟는 소리), 마지막 한 발은 큰 별과 하트(큰 모닥불이 있으면 더 큼).
  - 화면: 위가 더 어두운 밤하늘, 초승달, 크기가 다른 별과 가끔 떨어지는 별똥별, 먼 언덕 실루엣, 구경꾼 옆 작은 모닥불. 폭죽은 줄무늬 몸통·금색 머리·심지가 있는 로켓 그림. 심지를 붙일 순간에 고리가 떨리고, 붙이면 불티가 튄다. 힘을 모으면 로켓이 떨리고 빛 고리가 조여 오며 초록 구간에서 고리가 초록이 된다. 올라가는 로켓에 불티 꼬리, 목표 고리는 때가 되면 금색으로 굵어진다. 별 그리기는 지나온 선이 금빛으로 이어진다. 안내 문구는 어두운 띠 위에 표시.
  - 끝 문구의 기본값 "별 다섯 캠핑장의 밤" → "숲속 마을의 밤"(한줄평 제목이 있으면 그 제목).
- 재미스미스 제공 원본 쓰임: Scene의 효과음 AudioSource(`CR_Mini_whoosh` 발사·솟음, `CR_Mini_thud`·`CR_Mini_crack` 터짐, `CR_Mini_sizzle` 심지, `CR_SfxPickup` pitch를 올려 힘 모으는 소리), 기존 2D 셀 풀(`G.*`)과 도형 그림(circle·glow·ring·ringthin·star·flame), 구경꾼 스프라이트 재사용. 새 그림·소리 없음.
- 검증: 프로젝트 Lua 런타임(Lua 5.3)으로 `FMClient.lua` 컴파일 통과.
- 미확인: 에디터 실행(패치 시점에 사용자가 직접 시작한 플레이가 돌고 있어 시험 플레이를 돌리지 못함), 화면 구도·색, 소리 크기, 휴대폰 성능(불티 최대 420개에 꼬리 절반이 더해짐).
- 상태: 적용, 컴파일 통과, 에디터 실행 미검증. 커밋 안 함.

### 2026-12-15 사용자 수정 목록(손님 이름표·레시피 UI·걷기·마시멜로·엔딩 제목·수첩 순서)
- 요청: 손님 이름 UI(토끼·수달) 제거, 레시피 말풍선을 책 대신 요리 레시피처럼, 캐릭터 걷기 애니메이션 수정, 마시멜로 굽기 미니게임 개선, "별 다섯 캠핑장" 대신 마지막 캠핑 일지의 칭호를 엔딩 제목으로, 수첩을 수달→토끼→고양이→다람쥐→너구리→등대지기→여우→곰 순서 잠금 해제로 바꾸고 실루엣·그림으로 꾸미기(레이아웃 먼저).
- 손님 이름표: `FMClient.lua` 손님 위의 "수달/토끼" 알약 글씨를 지웠다(손님은 모두 펭귄 모델).
- 걷기(원인 확인 후 수정): 고양이·이웃이 쓰는 Animator Controller `Animations/Characters/HF3D_Cat.controller`(Pspsps Animations Check 사본, 외부 임포트 에셋 기반)의 상태마다 "정수 파라미터 animation ≠ 자기 번호이면 0.25초 만에 허브(New State)로" 전환이 있었다. 기본값이 11(IdleA)이라 Lua가 `Animator:Play("Walk")`를 불러도 곧바로 IdleA로 돌아가 걷지 않고 미끄러졌다(엔딩의 Hi·Victory 등도 같은 이유로 거의 안 보였음). 이 전환 51개를 `m_Mute: 1`로 껐다. 전환 조건·번호표는 그대로라 되돌리기 쉽다.
- 레시피: 낮의 조리대 아이콘(아틀라스 `fm_s1.png` (1716,860), `R.recipebook`)을 펼친 책 → 깅엄 띠·김 나는 그릇·재료 줄·나무 숟가락이 있는 레시피 카드로 다시 그렸다(`output/tools/sprites/hud_icons.ps1`, `-Only`·`-Preview` 추가). 레시피 창에 전용 테마 `recipe`(나무 테두리, 빨강·흰 깅엄 띠 위 흰 이름표, 레시피 카드 아이콘)를 넣었다.
- 마시멜로: 한 번 위로 튕기던 게임(`swipe/power`)을 새 종류 `KIND.roast`로 바꿨다. 꾹 누르면 막대가 불 가까이 내려가 빨리 익고, 떼면 올라가 거의 안 익는다. 불 쪽 면만 익으며 위로 튕기면 뒤집힌다. 가끔 불길이 솟는다(0.8초 전 빨간 경고, 낮게 두면 탐). 두 면이 노릇한 띠(0.58~0.82)에 들면 "꺼내기" 버튼, 1.05를 넘으면 불이 붙어 낮은 점수로 다음 것. 마시멜로 3개, 면마다 게이지, 완성 개수 표시. 봇 조작도 추가. `Minigame.csv`의 `mallow.per` 행을 `mallow.n/rate/lo/hi/burn`으로 바꿨다.
- 엔딩 제목: 크레딧 첫 줄·엔딩 창 제목·옛 컷신 제목이 `A.endTitle()` = 캠핑 일지 한줄평 칭호(`FMRules api.Review` title, 없으면 "숲속 마을의 캠프지기")를 쓴다. "별 다섯" 문구를 남은 곳에서 지웠다(가이드 끝 문구, 불꽃 별 판정 "별이 떴어요!").
- 수첩 순서: `FMRules` `nbOrder`를 `south, swest, west, north, spring, cape, nwest, deep`(여우가 곰보다 먼저)으로 바꾸고, 순서대로 싸지도록 여우와 곰의 조건을 맞바꿨다(여우 평점 5000·3800 G, 곰 8600·6000 G). `api.NbPrev`를 두고 `NbWhy`·`View().nb.lock`이 바로 앞 이웃이 정착해야 열리게 했다. 수첩 칸의 잠김 문구는 "잠김 · ○○ 다음". 테스트 `FMRulesV2Tests`(36/36)·`FMRulesTests`(23/23)·`FMServerTests`(16/16)를 새 규칙에 맞춰 통과.
- 수첩 화면 시안(구현 전, 사용자 확인 대기): `output/mockups/nb_book/index.html`·`nb_book_layout.png`. 순서 띠 1~8(정착 = 금테+그림, 다음 = 주황 테+실루엣, 그 뒤 = 회색+자물쇠), 고른 이웃의 큰 초상 카드, 땅 모양 지도(칸마다 순서 번호·이웃 그림, 캠핑 식당 칸에 게임 고양이 그림). 그림은 기존 이웃 스티커(`fm_intro_stk.png`)와 2D 고양이(`fm_s2.png` `cat`)를 쓰고, 실루엣은 같은 그림을 어둡게 칠해 그린다(새 그림 없음).
- 재미스미스 제공 원본 쓰임: 기존 효과음 AudioSource(`CR_Mini_puff`·`CR_Mini_whoosh`), DataTable `Minigame`, 2D 셀 풀(`G.*`)과 도형(flame·circle·rr). Animator는 엔진 Animator를 Lua `Play`로 쓰는 그대로이며 Controller 자산만 고쳤다.
- 검증: luac 컴파일 통과(에디터 문법 검사는 "Unable to validate"로 응답 없음), 규칙 테스트 통과(위). 에디터 시험 플레이(`FM_Demo_fin`, 오류 0): 봇이 새 마시멜로 게임을 끝까지 함(3개 모두 노릇, 100점, 30.6초), 캡처로 게이지·불길 경고·뒤집힌 두 면 색 확인, 수달 전 잠김 문구가 "농부 토끼 이웃이 먼저 정착해야 열려요", 불꽃놀이 제목이 칭호("숲을 일군 개척자의 밤")로 나옴.
- 미확인: 걷기 애니메이션이 실제로 이어지는지(정지 캡처로는 판단 불가), 크레딧 첫 줄 칭호(캡처 시간 안에 크레딧까지 못 감), 새 레시피 아이콘·레시피 창의 게임 안 모습, 휴대폰.
- 상태: 수첩 순서 잠금·나머지 다섯 항목 적용. 수첩 새 화면은 시안만(구현 전). 커밋 안 함.

### 2026-12-15 수첩 4·5번 순서 교체, Meshy 그림(레시피 아이콘·마시멜로 미니게임)

- 사용자 요청: "순서는 기존 5번 <-> 4번 교체", "레시피 아이콘, 마시멜로 미니게임에 필요한 이미지는 meshy ai 사용해서 추가해줘. 기존 아트풍과 비슷하게(크롬 확장자 이용)".
- 수첩 순서: `FMRules` `nbOrder`를 `south, swest, west, spring, north, cape, nwest, deep`(수달→토끼→고양이→너구리→다람쥐→등대지기→여우→곰)으로 바꾸고, 뒤로 갈수록 비싸도록 너구리·다람쥐 조건을 맞바꿨다(너구리 평점 1500·1200 G, 다람쥐 2300·1700 G). `FMRulesV2Tests` 36/36, `FMRulesTests` 23/23 통과.
- 그림(외부 생성, 재미스미스 제공 아님): Meshy 웹 작업 공간 이미지(Nano Banana Pro, 장당 9 크레딧, 4장 36 크레딧)로 레시피 카드·캠프파이어·흰 마시멜로·굽는 막대를 만들었다. 화풍 참고는 기존 아이템 아이콘 4개를 모은 `output/art/meshy_ui/style_ref.png`. 원본 `output/art/meshy_ui/hfm_*.png`.
- 아틀라스: `output/tools/sprites/meshy_ui_atlas.ps1`이 배경을 지우고(테두리에서 채우기, 가장 큰 덩어리만 남겨 그림자 제거) `fm_s1.png`에 붙인다. 레시피 카드 (1716, 860)는 기존 `R.recipebook` 자리를 바꿨고, 새 자리 `R.roastfire`(384, 1792)·`R.mallow`(704, 1792)·`R.roaststick`(960, 1792)을 `FMClient` R 표에 더했다. `fm_atlas.ps1`로 `fm_s1.png`를 다시 만들면 이 스크립트를 다시 돌린다.
- 마시멜로 게임(`KIND.roast.draw`): 통나무·불꽃 도형 대신 캠프파이어 그림이 숨 쉬듯 흔들리고, 불길이 커질 때만 뒤에 불꽃 도형이 솟는다. 막대는 그림을 마시멜로에서 오른쪽 아래로 돌려 그린다. 흰 마시멜로 그림을 위쪽 면 색으로 칠한 뒤 아래 절반(불 쪽 면)을 그 면 색으로 다시 칠한다. 상단의 구운 개수 표시도 마시멜로 그림.
- 재미스미스 제공 원본 쓰임: 2D 셀 풀(`G.put`/`G.spr`의 RawImage uvRect·색 곱하기)로 같은 흰 그림을 익은 정도마다 다른 색으로 쓴다.
- 검증: luac 컴파일 통과. 에디터 시험 플레이 `FM_Demo_fin`(오류 0): 캡처 `output/screens/roastfull_2.png`에서 캠프파이어·막대·두 색 마시멜로·불길 경고 확인. `FM_Demo_single`(오류 0): `recipefull_1.png`에서 조리대 위 새 레시피 카드 아이콘 확인. 마지막에 표지 없이 한 번 더 돌려 빌드를 깨끗하게 했다.
- 참고: 유니티 창 배치가 바뀌어 `hf3d_look.ps1`의 기본 자르기(314,240,1042,588)가 게임 화면 일부만 잡는다. 이번에는 `-Crop 0,0,3440,1440`으로 찍었다.
- 미확인: 휴대폰, 레시피 창 안의 작은 아이콘 모습.

### 2026-12-15 이웃 수첩 새 화면(시안대로)

- 사용자 요청: "시안대로 수첩 화면 구현해줘"(`output/mockups/nb_book/nb_book_layout.png`).
- `FMClient`: 수첩 창(`A.nbSheet`)을 폭 1000의 넓은 수첩으로 바꿨다(`V.sheet.nbBook`, `A.sheetW`). 틀(`A.sheetFrame` nb)은 왼쪽 제목, 오른쪽 상태 알약("이웃 n / 8 · 가진 돈 · 최고 평점"), 리본, 둥근 닫기 단추. 닫기 단추가 생겨 아래 "닫기" 줄은 없앴다.
- 위 순서 띠(`A.nbStrip`): `nbOrder` 순서대로 8칸. 정착 = 금테+컬러 스티커, 다음 = 주황 테+어두운 실루엣+"다음 이웃!", 그 뒤 = 회색 테+옅은 회색 실루엣+자물쇠. 칸을 누르면 그 이웃이 왼쪽 카드에 뜬다.
- 왼쪽 카드(`A.nbDraw`): 큰 초상(정착 전 실루엣+"?", 정착 후 이웃 색 테+컬러 스티커), 이름, 구역·몇 번째 이웃 또는 잠긴 이유(빨강), 조건 두 줄, "○ G에 이웃 맞이하기" / "집 보러 가기".
- 오른쪽 지도: 땅 모양 칸(`NB_CELL`)마다 순서 번호, 이웃 그림(상태별 컬러/실루엣/회색), 잠김 자물쇠. 캠핑 식당 칸에 플레이어 고양이 2D 그림(`fm_s2` `cat`), 해변 칸에 물결.
- 그림은 기존 이웃 스티커(`fm_intro_stk.png`, `intro_stk_*`)를 색 곱하기로 칠해 실루엣을 만든다(새 그림 없음). 헬퍼 `A.nbStk`·`A.nbLock`·`A.nbState`·`A.nbIndex`.
- 시험용: `B.scriptFin`(표지 `FM_Demo_fin`)에 수첩을 4초씩 여는 단계 두 개(아무도 없을 때, 수달 정착 뒤)를 넣었다.
- 재미스미스 제공 원본 쓰임: 2D 셀 풀(`G.*`, RawImage uvRect·색 곱하기)로 같은 스티커를 컬러·실루엣·회색으로 쓴다.
- 검증: luac 통과. 에디터 시험 플레이 `FM_Demo_fin`(오류 0) 캡처 `output/screens/nbfin3_2.png`(아무도 없음: 수달이 다음 이웃, 나머지 잠김), `nbfin2_6.png`(수달 정착: 금테 수달, 토끼 다음, 지도 수달 칸 초록). 마지막에 표지 없이 한 번 더 돌려 빌드를 깨끗하게 했다.
- 참고: 데모의 평점 치트로 뜨는 "새로 열렸어요" 알림이 수첩 상태 알약을 잠깐 가린다(기존 알림 동작).
- 미확인: 손으로 띠·칸을 눌러 고르기(코드상 버튼 등록만 확인), 휴대폰 화면 크기에서 글자 크기.

### 2026-12-15 레시피 아이콘을 채집 아이콘 화풍으로 다시 만들기

- 사용자 요청: "기존 채집 아이콘 (허브, 목공소, 장작 등)이랑 같은 아트풍으로 레시피 아이콘을 제작해줘".
- 참고 그림 `output/art/meshy_ui/style_ref_gather.png`: `fm_s1.png` 아이콘 격자(`R.icons`)에서 허브·장작 묶음·나무망치·도마를 잘라 모았다. Meshy 웹 이미지(Nano Banana Pro, 2장 18 크레딧)로 같은 화풍(부드러운 손그림 카툰 음영, 흰 스티커 테두리, 3/4 각도)의 레시피 카드를 만들었고, 그중 1번(`hfm_recipe2_1.png`, 체크 테이프·수프 그릇·나무 숟가락)을 골랐다.
- `meshy_ui_atlas.ps1`이 레시피 자리에 이 그림을 쓰도록 바꿔 `fm_s1.png` (1716, 860)에 다시 붙였다(`R.recipebook` 그대로, 코드 변경 없음).
- 검증: 흰 원 위에 채집 아이콘과 나란히 놓고 비교, 에디터 시험 플레이 `FM_Demo_single`(오류 0) 캡처 `output/screens/recipe2_1.png`에서 조리대 위 새 아이콘 확인. 표지 없이 한 번 더 돌려 빌드를 깨끗하게 했다.
- 미확인: 휴대폰.

### 2026-12-15 설치 자리가 차지하는 칸을 주황 대신 초록으로
- 요청: "시설 설치할 때 바닥에 표시되는게 주황색이 아닌 초록색으로 표시해줘"
- 바뀐 점: `Models/Camp3D/fx_cell/HF3D_fx_cell.png`(32px) 그림만 다시 칠함. 칸 속 (255,170,60) → (110,225,90), 3px 테두리 (255,140,40) → (40,165,55), 투명도(140·230)와 모양은 그대로. GUID·재질·프리팹·장면·`FMClient.lua`는 그대로(코드 주석의 "orange"는 바꾸지 않음). 놓을 수 없는 자리 빨강(`fx_cellno`), 주변 설치 가능 칸(`fx_zone`, 흐린 흰색)은 그대로.
- 재미스미스 제공 원본 쓰임: 없음(직접 만든 그림의 색만 바꿈).
- 검증: 바뀐 그림의 픽셀 색을 다시 읽어 확인.
- 미확인: Unity가 꺼져 있어 다시 불러오기·에디터 실행·화면 확인 안 함, 휴대폰 확인 안 함.
- 상태: 적용, 에디터 실행 미검증.

### 2026-12-15 품질 상한(일반 70·특선 100)과 품질에 따른 평점·팁, 특선 버튼 글자
- 요청: "특선에 x2 글자 빼줘. 그리고 일반 조리 시 품질은 최대 70점. 특선 조리 시 재료는 2배 들어가지만 품질은 최대 100점. 품질에 따라 평점과 금액을 조절해줘"
- 바뀐 점(`FMRules.lua`): 넓은 캠프의 `CookDone`에서 접시 품질을 일반 `V.cookMax`(70), 특선 `V.specialMax`(100)로 자름. 특선의 고정 평점(`V.specialRep`)은 0. 평점 단계 `repAt` 90·80·70·50·30 → `repBy` 25·21·12·5·-3·-8, 팁 단계 `tipAt` 90·80·70 → 40%·30%·15%. 화면용 `View`에 `special`·`cookMax`·`specialMax`·평점/팁 단계를 넘김. 같은 수치를 `Gameplay/Tables/General.csv`에 반영(`cookMax`·`specialMax` 줄 추가).
- 바뀐 점(`FMClient.lua`): 조리대 버튼 "특선 ×2" → "특선", 설명 문구를 품질 상한으로 바꿈. 조리 결과 창의 품질은 상한으로 자른 값을 보여 주고(넘으면 "(최대 70)"), 팁·평점·"N점 아래면 평점이 깎여요"를 규칙의 단계에서 계산(`A.repOf`·`A.tipOf`·`A.repFloor`).
- 테스트: `FMRulesV2Tests.lua`·`FMRulesTests.lua`의 평점·팁 기대값을 새 단계로 맞추고, 일반 접시 95점 → 70점, 특선 100점 확인을 더함.
- 재미스미스 제공 원본 쓰임: 없음(규칙·화면 Lua와 데이터 표만 바꿈).
- 검증: 프로젝트 Lua 런타임으로 4개 파일 컴파일 통과, `run_fm_v2_tests` 36/36, `run_fm_tests` 23/23, `run_fm_server_tests` 16/16, `run_fm_flow` 45/45. FMSimLong 5시드: 특선을 쓰는 플레이어 이웃 8명 467~500분(바꾸기 전 462~473분), 안 쓰는 플레이어 499~516분.
- 미확인: Editor MCP(zammy_editor) 도구가 불러와지지 않아 파일을 직접 고침. `lua.check_syntax`·에디터 Play Test·화면 확인·휴대폰 확인 안 함.
- 상태: 적용, 규칙 테스트 통과, 에디터 실행 미검증.

### 2026-12-15 특선 조리 미니게임은 더 어렵게
- 요청: "그리고 특선일때는 게임이 더 어렵게 해줘"
- 바뀐 점(`FMClient.lua`): 특선으로 시작한 조리 미니게임은 난이도 값 L(이웃 수로 0~1)에 `P.lv.special`(0.5 = 이웃 2명 더 늘었을 때만큼)을 더해 같은 공식(`P.tune`)으로 빠르기·크기·시간·횟수를 바꿈. 마지막 단계에서는 1을 넘어 1.5까지 감. 줄어드는 값은 원래의 1/5 아래로 내려가지 않게 막음. 협동 미니게임은 초대에 `hard`를 실어 친구 화면도 같은 난이도. 시작 화면에 "특선 · 난이도 N단계보다 더 어려워요" 표시.
- 데이터: `Gameplay/Tables/Minigame.csv`에 `star.special`(0.5, 0~2) 줄 추가.
- 재미스미스 제공 원본 쓰임: 없음.
- 검증: 프로젝트 Lua 런타임으로 컴파일 통과, `run_fm_v2_tests` 36/36, `run_fm_flow` 45/45(규칙은 바뀌지 않음).
- 미확인: Editor MCP 도구를 불러오지 못해 파일을 직접 고침. 에디터 Play Test, 미니게임별 실제 체감 난이도, 협동 미니게임 두 화면 확인 안 함. 시뮬레이션은 미니게임 점수를 고정 분포로 두므로 어려워진 만큼 특선 품질이 낮아지는 효과는 반영되지 않음.
- 상태: 적용, 에디터 실행 미검증.

### 2026-12-16 레시피 아이콘은 메뉴판으로, 마시멜로 불과 컷신 마시멜로 다시 그리기
- 요청: "레시피 아이콘 이미지 바꿔줘 … 조리하는 아이콘 이미지랑 비슷하게", 이어서 메뉴판 그림을 보여 주며 "레시피 이미지는 이걸로 쓰게 바꿔줘, (기존에 쓰고있던게 있었는지 확인)", "마시멜로 불도 다시 수정해줘. 기존 미니게임 이미지랑 맞춰줘", "컷신에서 보여지는 마시멜로 그림도 너무 로우폴리야"
- 레시피: 아이콘 묶음(fm_s1, R.icons 4x4)의 9번 칸 나무 메뉴판은 ICON 표에 이름이 없어 어디에도 쓰이지 않던 그림이었음(소스 검색으로 확인). `R.recipebook`을 그 칸으로 바꿈. 중간에 만든 Meshy 요리책(`hfm_recipe3_2.png`, 조리 아이콘을 화풍 참고로 한 `style_ref_cook.png`)은 쓰지 않음.
- 마시멜로 불: Meshy(Nano Banana Pro, 배경 bg_camp 잘라낸 `style_ref_bgcamp.png`를 참고 그림으로)로 불꽃 없는 돌·장작 받침(`hfm_firebase.png`)과 불꽃만 있는 그림(`hfm_flame_1.png`)을 새로 만들어 `meshy_ui_atlas.ps1`로 fm_s1에 넣음(받침 384,1792 / 불꽃 1716,860 — 비게 된 레시피 칸). `KIND.roast.draw`는 부드러운 빛(R.glow) 위에 받침, 그 위에 불꽃 그림 세 장(큰 것 하나, 좌우 작은 것 둘)을 따로 흔들리게 그림. 불이 셀수록 커지고, 불길이 솟을 때는 붉게 물듦. 예전의 뾰족한 도형 불꽃과 테두리 진한 원 빛은 없앰.
- 잘라내기: `MeshyCut`이 가장자리 픽셀에서 배경색(자홍색)을 빼내도록 고쳐 보라색 테두리를 없앰. 자홍 배경이면 부드러운 가장자리를 더 넓게 잡음.
- 컷신 마시멜로: 모닥불 앞 두 인물이 든 마시멜로가 선 하나와 타원 두 개였음. 미니게임의 막대(R.roaststick)와 노릇한 마시멜로 그림(R.mallow, 색 입힘)으로 바꿈. 컷신의 3D 모닥불 모델은 그대로.
- 재미스미스 제공 원본 쓰임: 기존 아이콘 묶음(직접 만든 아틀라스)의 안 쓰던 칸 재사용. Meshy 그림은 외부 생성물이며 재미스미스 제공 실적이 아님.
- 검증: `luac -p` 통과, 에디터 Play Test(FM_Demo_fin: 마시멜로 미니게임·컷신, FM_Demo_single: 카운터 메뉴판) 오류 0, 화면 확인(`output/screens/fire1216d_*.png`, `sign1216_3.png`). 끝에 시험 표시 없이 한 번 더 실행, 오류 0.
- 미확인: 휴대폰 화면, 사람이 직접 마시멜로를 구울 때의 느낌.
- 상태: 적용, 에디터 실행 확인.

### 2026-12-16 마시멜로 엔딩 컷신: 막대와 마시멜로를 3D 소품으로
- 요청: "컷신이 좀 어색해 어떻게 자연스럽게 바꿀수있을까?" → 세 가지 방법 중 "2번으로 진행해줘"(3D 소품)
- 만든 것: Meshy 웹(무료 등급으로 바뀐 계정, 그림 Nano Banana Pro 4장 + 이미지→3D Meshy 7.5 30크레딧)으로 마시멜로 꽂힌 나무 막대 3D 모델(`output/art/props_mallow/mallowstick.glb`, 그림 `mallowstick_3.png`). Meshy API는 "free plan"이라며 작업을 받지 않아 웹에서 만듦.
- 프로젝트에 넣기: `models.csv`에 `mallowstick` 줄(길이 2.4) → `make_model_prefabs.ps1 -Only mallowstick -MaxTexture 1024` → `AIGenerated/Models/Camp3D/mallowstick/HF3D_mallowstick.prefab`, 장면 `HF3D_World/HF3D_Sources` 아래에 원본 엔티티(Editor MCP `instantiate_prefab`, 장면 저장), 재질은 다른 모델처럼 Smoothness 0·반사·하이라이트 끔·양면.
- 컷신(`FMClient.lua` mallowShots): 모닥불 앞 건배 장면에서 고양이·수달 앞에 `stickA`가 막대를 손 높이에서 불 쪽으로 기울여 놓음(`A.STICK_S/HAND/H/TILT/END`). 장면 배우가 땅 위 높이(`h`)와 기울기(`tilt`)를 가질 수 있게 `A.sceneActors`를 넓힘. 그림 위에 2D로 그리던 막대·마시멜로는 없앰.
- 재미스미스 제공 원본 쓰임: 없음(Meshy 모델은 외부 생성물). 배치는 기존 3D 소품 복제 방식(`FMView3D` `M.Sync`, WorldObject Instantiate)을 그대로 씀.
- 검증: `luac -p` 통과, 에디터 Play Test(FM_Demo_fin) 오류 0, 화면 확인(`output/screens/stick3d_1.png`, `stick3d_2.png`): 3D 막대가 두 인물 앞에서 불꽃 위로 뻗고 불빛을 받음.
- 미확인: 손 뼈대에 붙이지 않음(손 앞 위치에 고정; 뼈대 부착 API 미확인). 모델이 약 21만 삼각형으로 무거움(컷신 한 장면에만 2개), 휴대폰 성능 미확인. 무료 등급 Meshy 결과물의 이용 조건 미확인.
- 상태: 적용, 에디터 실행 확인.

### 2026-12-16 마시멜로 막대는 땅에 꽂기
- 요청: "차라리 땅에 꽂혀있는건 어때? 지금은 공중에 떠있어"
- 바뀐 점(`FMClient.lua` mallowShots `stickA`): 막대 밑동을 불 중심에서 인물 쪽으로 `A.STICK_BASE`(2.1) 떨어진 땅에 `A.STICK_SINK`(0.08)만큼 묻고, 끝(마시멜로)이 불 중심에서 `A.STICK_TIP`(0.45)까지 오도록 기울기를 계산(지금 약 31도). 건배 장면, "마시멜로의 밤" 장면, 한줄평 장면에 막대가 계속 꽂혀 있음(전에는 첫 장면 뒤 사라짐). 손 위치에 맞추던 `A.STICK_HAND/H/TILT`는 없앰.
- 재미스미스 제공 원본 쓰임: 없음.
- 검증: `luac -p` 통과, 에디터 Play Test(FM_Demo_fin) 오류 0, 화면 확인(`output/screens/stickg_1.png`, `stickh_1~3.png`). 시험 표시 없이 다시 실행해 정리.
- 상태: 적용, 에디터 실행 확인.

### 2026-12-24 싱글 밸런스 재조정: 데이터테이블 수치 변경

- 사용자 요청: "싱글 플레이를 처음부터 엔딩까지 플레이하고, 게임 내 밸런스 맞춰줘".
- 재미스미스 제공 원본 쓰임(변경): 데이터테이블 `General` 16행, `Buildings` 5행, `Decor` 5행의 값. 서버가 DataTableService로 읽는 구조는 그대로다. 제공 기능의 추가·제거는 없다.
- 직접 구현: `FMRules.lua` 기본값을 표와 같은 값으로, 이웃 문턱 8개(표 없음), 등대 효과(그냥 돌아간 손님의 평점 감점도 없앰). 새 시뮬레이터 `output/tools/luarun/FMSimPlay.lua`.
- 전후 수치와 측정: `output/studio/balance/balance-single-2026-12-24.md`.
- 상태: 적용, 규칙 테스트·시뮬·클라이언트 완주 검사 통과. 미확인: 사람이 플레이한 시간, 휴대폰.
- 같은 날 2차("이웃 땅이 너무 비싸고 건설 / 꾸미기 비용은 너무 싸"): 데이터테이블 `Recipes` 가격 5개, `Buildings` 비용 20개, `Decor` 비용 22개, `General` 테이블 값 4개를 다시 바꾸고 이웃 비용(`FMRules.lua`)을 내렸다. 표는 위 보고서의 "2차 조정".

### 2026-12-24 빈 땅을 눌러 이동

- 재미스미스 제공 원본 쓰임(기존 활용 확장, 새로 들인 것 없음): `InputService.OnActionPosition`("Touch")의 짧은 누름과 `GameCamera:ScreenPointToRay`(`FMView3D.lua` `M.Ground`)로 누른 화면 점을 땅 좌표로 바꿔 이동에 쓴다. 전에는 화면 끌기와 배치에만 썼다.
- 직접 구현: `FMClient.lua` `A.walkGround`, `A.canStand`, `A.shutZone`, `A.onErrand`. 새 검사 `output/tools/luarun/play/walk.lua`.
- 검증: 가짜 엔진 검사 walk 6개 통과, 에디터 Test Play에서 실제 마우스 클릭으로 땅 두 곳과 바다를 눌러 확인(`output/screens/walk_sheet.png`), 오류 0.
- 상태: 적용, 에디터 실행 확인. 미확인: 휴대폰 손가락 터치, 두 기기에서 친구 화면에 보이는 이동.

### 2026-12-24 캐릭터 목소리와 반응, 피크 시간대, 상점·출석 메뉴, 메뉴 아이콘

- 재미스미스 제공 원본 쓰임(기존 활용 확장): Scene의 WorldObject + `AudioSource` 4개(`CR_Foundation/CR_Client` 아래 `CR_Voice_1`~`CR_Voice_4`, 자동 재생 끔)를 `pitch`로 캐릭터마다 다른 목소리로 쓴다. 제공 캐릭터 Pspsps·펭귄의 Animator 상태(Hi·Cute1·Yes·Victory·Jump)를 반응 동작으로, `DataStore` `hf_player_v1`을 출석 기록(키 `att_<계정>`)으로, `InputService.OnActionPosition`의 누름·끌기·뗌을 버튼 판정으로, 데이터테이블 `Features`(`GemShop`)를 보석 상점 입구 표시로 쓴다.
- 직접 구현: `FMClient.lua`(`A.pointer`, `A.folk`·`A.meet`·`A.drawTalk`, `A.openWard`, `A.attSheet`), `FMServer.lua`(`rec.attend`), `FMRules.lua`(`V.peak`, `C.attend`, `api.Attend`). 음원 `Audio/SFX/HF_Voice_1~4.wav`는 자체 합성(`output/tools/sfx/make_voice.pl`).
- **외부 에셋(제공 실적 아님):** 메뉴 아이콘 8개는 사용자가 지정한 tripo3d.ai(Nano Banana, 기존 `fm_s1.png`를 화풍 참고로 넣음)에서 만들었다. 원본 `output/art/tripo_ui/menu_sheet_b.png`, 자르기 `output/tools/sprites/tripo_menu_icons.ps1`, 적용 `AIGenerated/UI/FixedMap/fm_s1.png`.
- 문서 확인: 서버의 `os.time`은 재미스미스 문서에서 찾지 못했다. 에디터 실행에서 오늘 날짜가 맞게 나온 것만 확인했다(실서버 미확인).
- 검증: 가짜 엔진 검사 `output/tools/luarun/play/press.lua` 11개, 서버 19개, 규칙 23·45개 통과. 에디터 Test Play(마커 `FM_Demo_talk`)로 상점·출석·피크·대화 화면 확인, 오류 0.
- 상태: 적용, 에디터 실행 확인. 미확인: 휴대폰, 두 기기, 실제로 날이 바뀐 뒤의 출석.

### 2026-12-24 축음기와 배경음악 4곡, UI 원화, 길 찾기

- 재미스미스 제공 원본 쓰임(기존 활용 확장): Scene의 WorldObject + `AudioSource` 4개(`CR_Foundation/CR_Client` 아래 `HF_BgmWaltz`·`HF_BgmBeach`·`HF_BgmRain`·`HF_BgmPicnic`, 반복 켬, 자동 재생 끔, 음량 0에서 시작). 고른 곡은 `DataStore`에 저장되는 캠핑장 상태(`S.tune`)에 넣어 방 사람 모두에게 같은 곡이 들린다. 제공 펭귄·Pspsps 고양이의 뼈 자리에 붙인 모자 위치를 고쳤다. 데이터테이블 `Decor`에 `gramophone` 행을 더했다.
- 직접 구현: `FMClient.lua`(`A.route`, `A.drawWay`, `A.guideShots`, `G.gauge`, `A.plank`·`A.tabRow`, `A.tuneSheet`, `A.attDraw`), `FMRules.lua`(`handlers.Tune`, `gramophone`). 음원 4개는 자체 합성(`output/tools/sfx/make_bgm_camp.pl`).
- **외부 에셋(제공 실적 아님):** UI 그림 `AIGenerated/UI/FixedMap/fm_ui.png`(간판·막대 틀·도토리·이동 표시·화살표·편지·축음기, 원본 `output/art/tripo_ui/`, 자르기 `output/tools/sprites/tripo_ui_atlas.ps1`)와 축음기 3D 모델(`AIGenerated/Models/Camp3D/gramophone`, 원본 `output/art/models_music/gramophone.glb`)은 사용자가 지정한 tripo3d.ai에서 만들었다. 모델에 30크레딧을 썼고 그림은 0크레딧이다.
- 적용 위치: `Scenes/KawaiiIsland_v3.unity`(`HF3D_Sources/HF3D_gramophone`, `FM_Client`의 노출 변수 `TexUi`).
- 검증: 12번 문서의 같은 날짜 항목과 같다. 에디터에서 네 음원의 연결과 창·축음기 화면을 확인했다.
- 상태: 적용, 에디터 실행 확인. 미확인: 휴대폰, 두 기기, 소리를 귀로 들은 느낌.

### 2026-12-24 빛 효과 7가지, 캠핑 가랜드, 머리 장식, 돌 화덕, 일하는 이웃

- 재미스미스 제공 원본 쓰임(기존 활용 확장): 제공 `Light`(Directional)와 그 복제본으로 해·하늘빛을 나누고, 해 쪽 빛에만 부드러운 그림자를 켰다(Editor MCP 컴포넌트 설정, 세기는 두 빛의 밝기 비율로 조절). 캐릭터 가장자리 빛은 제공 셰이더 `ZammySmith/SimpleLit`의 Rim Light를 검은 몸체 위에 더하기 합성으로 얹어 만들었다(`Models/Characters/HF3D_rim.mat`, 색은 Lua `Material:SetColor("_RimColor")`). 출석과 설정은 기존 `DataStore` 저장을 넓혀 썼다(가랜드 순서, 빛 효과 14자리). 효과음 2개는 Scene의 WorldObject + `AudioSource`(`CR_Mini_page`·`CR_Mini_cover`). 제공 Pspsps 고양이·이웃 뼈대의 기존 동작(DigA·DigB·DigC·ATK1·MakeA·MakeB·Run)을 일하는 이웃에 썼다. 제공 고양이 프리팹의 뼈 자리에 머리 장식 8개를 붙이고, 기본 앞치마는 데님 파랑으로 다시 칠하고 옷장 그림을 더했다(`output/tools/sprites/apron_basic.ps1`, 원화는 이전에 Tripo에서 만든 것).
- 활용 아이디어: 이웃이 정착하면 숫자만 오르는 대신 실제로 일터로 걸어가 캐고, 굽고, 나르고, 치운다. 출석 선물은 캠핑장 안의 가랜드에 걸려 눈에 보인다.
- **Unity 기능 직접 사용(호환성 주의):** 번지는 빛·비네트·색 보정은 URP `Volume`(Scene의 `HF3D_World/HF3D_LightFX/vol_*`)이다. 재미스미스 공식 문서에서 안내를 찾지 못한 기능이라, 에디터에서만 확인했고 휴대폰·배포 빌드에서는 미확인이다. Lua에서 Volume 세기를 바꾸는 길을 찾지 못해 카메라와의 거리로 세기를 조절한다. 문제가 생기면 환경설정의 "빛 효과"에서 끌 수 있다.
- 직접 구현: `FMView3D.lua`(빛 효과), `FMClient.lua`(`A.lightItems`, `A.lightSheet`, `A.garland`, `A.ornBoard`, `A.workTick`, `K.talkCam`, `K.talkBox`, `A.sceneClear`), `FMRules.lua`(`V.help`, `helpTick`, `C.orn`), `FMServer.lua`(설정 셋째 자리, 가랜드 상태). 빛 모양 메시·재질(`Models/LightFX`), 가랜드·장식·머리 장식 모델(`output/tools/models/make_props.ps1`, `make_light_fx.ps1`), 종이 소리 2개는 자체 제작이다.
- **외부 에셋(제공 실적 아님):** 돌 화덕 3D 모델(`AIGenerated/Models/Camp3D/grill_stone`, 30크레딧)과 장식 그림 `fm_orn.png`(0크레딧)는 사용자가 지정한 tripo3d.ai에서 만들었다.
- 적용 위치: `Scenes/KawaiiIsland_v3.unity`(`HF3D_Sources`, `HF3D_World/HF3D_LightFX`, `FM_Client`의 노출 변수 `TexOrn`).
- 검증: 12번 문서의 같은 날짜 항목과 같다.
- 상태: 적용, 에디터 실행 확인. 미확인: 휴대폰, 배포 빌드, 두 기기, 소리를 귀로 들은 느낌.

### 2026-12-25 가랜드 판자 벽과 입체 장식, 이웃 재료 효과

- 재미스미스 제공 원본 쓰임(기존 활용 변경): 제공 셰이더 `ZammySmith/SimpleLit`의 Rim Light(`HF3D_rim.mat`)는 이제 고양이와 이웃에게만 켠다(펭귄 손님은 `FMClient` `A.lightItems`에서 제외). 제공 고양이 프리팹의 뼈 자리에서 앞치마 2개를 뺐다(외부 생성 모델이라 제공 실적과 무관).
- 활용 아이디어: 이웃이 일해서 주는 재료를 화면에서 눈으로 따라갈 수 있게 해, 정착한 이웃이 실제로 돕는다는 느낌을 준다.
- 직접 구현: 가랜드의 판자 벽·나무 조각 장식·나무집게(`output/tools/models/make_props.ps1`의 `PlankTex`, `Charm`), 재료 획득 효과(`FMClient.lua` `A.gainSee`·`A.gainCell`·`A.gainFly`), 발자국 그림(`output/tools/sprites/orn_atlas.ps1`).
- 적용 위치: `Models/Camp3D/garland`, `Models/Camp3D/garlandglow`(Scene `HF3D_Sources`에 추가), `Models/Camp3D/orn_01`~`orn_24`, `Models/Characters/HF3D_chibi_00`~`09`, `AIGenerated/UI/FixedMap/fm_orn.png`.
- 검증: 12번 문서의 같은 날짜 항목과 같다.
- 상태: 적용, 에디터 실행 확인. 미확인: 휴대폰, 두 기기.

### 2026-12-25 출석 가랜드 위치 변경

- 변경: 직접 구현한 가랜드(`Models/Camp3D/garland`, `garlandlights`, `garlandglow`, `orn_01`~`orn_24`)를 손님 입구로 옮겼다. 새로 쓴 재미스미스 제공 리소스나 새 에셋은 없다. 적용 위치는 `FMRules.lua`(`block.garland`, `garSpot`, `V.helpAt.road`)와 `FMClient.lua`(`A.garAt`, `A.guestStep`)다.
- 검증: 12번 문서의 같은 제목 항목과 같다. 미확인: 휴대폰, 두 기기.

### 2026-12-25 펭귄 손님 걷기 동작 살리기, 옷 2종 제거, 출석 아이콘

- 재미스미스 제공 원본 쓰임(기존 활용 개선): AssetBox "Penguin Character"의 제공 동작(`Penguin_Animation.overrideController`의 `isRun` → `Party_Penguin_Run`)을 손님 걷기에 쓴다. 이 프리팹에는 같은 뼈대가 네 벌(맨 위, `BodyPart`, `HeadPart`, `FootPart`) 있고 동작은 맨 위 뼈대만 움직이는데 몸·머리·발의 겉모습은 안쪽 뼈대에 달려 있었다. 제공 캐릭터 행동을 뺀 손님용 사본에서는 둘을 이어 주는 것이 없어 동작이 재생돼도 보이지 않았다. `output/tools/models/make_character_prefabs.ps1`의 `BonePaths`가 겉모습의 뼈 28개를 맨 위 뼈대로 옮기고, 모자와 안경도 맨 위 뼈대의 `Head_Acc_Point`에 단다. 적용: `Models/Characters/HF3D_guest_0~7.prefab`.
- 재미스미스 Lua API: `Animator:SetBool`(기존)과 `Animator.speed`(새로 씀, 문서 확인). `FMView3D.lua` `animate`가 걸음 빠르기를 넣고, `FMClient.lua` `walker`의 `gait`가 실제 이동 속도를 재서 정한다.
- 제거(외부 생성 모델이라 제공 실적과 무관): 스카프 `cloth_scarf`, 조끼 `cloth_vest`의 모델 폴더, 고양이 프리팹 10개의 자식, Scene 등록 2줄.
- 직접 구현: 출석 달력 그림 `u_att`(`output/tools/sprites/orn_atlas.ps1` → `fm_orn.png`), 장식 구경 창(`FMClient.lua` `A.garTap`·`A.garVisit`·`A.ornSheet`·`A.ornView`), 길 끝까지 걸어 나가는 손님(`V.out`), `FMRules.lua` `SetOrn`의 `c`(채운 가랜드 수).
- 검증: 12번 문서의 같은 제목 항목과 같다. 미확인: 휴대폰, 두 기기.

### 2026-12-25 손님 길 찾기

- 변경: 직접 구현한 손님 이동(`FMClient.lua` `A.guestStep`, `A.landMap`, `A.route`)만 바꿨다. 새로 쓴 재미스미스 제공 리소스나 새 에셋은 없다. 제공 펭귄의 걷기 동작은 위 항목과 같이 쓴다.
- 검증: 12번 문서의 "손님이 테이블을 돌아서 걷기"와 같다.

### 2026-12-28 가이드 화살표 그림 교체

- 변경: 가이드 화살표 `u_arrow`를 외부 생성 그림(tripo3d.ai)에서 직접 그린 그림으로 바꿨다. 새로 쓴 재미스미스 제공 리소스나 외부 에셋은 없다.
- 직접 구현: `output/tools/sprites/guide_arrow.ps1`(거리 함수로 그려 `AIGenerated/UI/FixedMap/fm_ui.png`의 (600, 268)에 224 x 256으로 넣음), `FMClient.lua`의 `R.u_arrow` 영역. `tripo_ui_atlas.ps1`로 시트를 다시 만들어도 새 화살표가 들어간다.
- 검증: 12번 문서의 같은 날짜 항목과 같다. 미확인: 휴대폰.

### 2026-12-28 발자국 바닥 데칼

- 재미스미스 제공 기능 쓰임(기존 활용 확장): `World:Instantiate`로 복제한 WorldObject를 `position`·`eulerAngles`·`SetActive`로 바닥에 깔고 다시 쓴다(`FMView3D.lua` `M.Sync`의 기존 방식). 새로 쓴 제공 리소스나 외부 에셋은 없다.
- 활용 아이디어: 이동 경로 표시가 캐릭터를 가리지 않고, 걸어온 길이 캠핑장 바닥에 잠시 남는다.
- 직접 구현: 바닥 모델 `Models/Camp3D/fx_paw`, `fx_paw2`, `fx_paw3`(`output/tools/models/make_props.ps1`, 그림은 `fm_orn.png`의 기존 발자국), `FMClient.lua` `A.layWay`·`A.WAY`(예전 `A.drawWay`와 `u_paw`를 대신함). 검사 `output/tools/luarun/play/walk.lua`에 발자국 항목 1개 추가.
- 적용 위치: `Scenes/KawaiiIsland_v3.unity`의 `HF3D_World/HF3D_Sources`(모델 3개 등록).
- 검증: 12번 문서의 같은 제목 항목과 같다.

### 2026-12-28 행상에게 재료 팔기

- 재미스미스 제공 기능 쓰임(기존 활용 확장): `NetworkCall` 서버 호출(`FMClient` → `FMServer.Command`)과 소유자 호출(결과·캠핑장 상태), DataTable(`Gameplay/Tables/General.csv`에 `pedBuyRate`, `pedBuyQty` 두 줄), UIService 캔버스의 기존 창 그리기, 효과음 AudioSource. 새로 쓴 제공 리소스나 외부 에셋은 없다.
- 활용 아이디어: 남는 재료가 행상 방문 날의 작은 거래거리가 된다. 값과 하루 수량은 데이터 테이블만 고쳐 바꾼다.
- 직접 구현: `FMRules.lua`(`SellPed`, `api.SellPrice`, `api.SellLeft`, `View`의 `ui.sell`), `FMServer.lua`(같은 판매 요청 한 번만 처리), `FMClient.lua`(`A.pedTabs`, `A.pedSellSheet`, `A.pedSell`, 재료 그림 줄, 확인용 `B.scriptPed`). 재료 그림은 기존 채집 아이콘이다. 시뮬레이션 `output/tools/luarun/FMSimPlay.lua`에 `sell`, `farm`, `till`, `fert` 옵션을 더했다.
- 적용 위치: `Scenes/KawaiiIsland_v3.unity`의 기존 `FMServer`·`FMClient`(씬 변경 없음).
- 검증: 12번 문서의 같은 제목 항목과 같다.

### 2026-12-30 캠핑장 저장 보호와 연결 안내

- 재미스미스 제공 기능 쓰임(기존 활용 확장): DataStore `hf_camp_v1`에 계정마다 Key `o_<userId>`(캠핑장을 마지막으로 연 서버의 표시)를 더해 `GetAsync`·`SetAsync`로 읽고 쓴다. `NetworkCall`의 기존 `Hello`·`Snapshot`으로 연결을 확인한다. 새로 쓴 제공 리소스나 외부 에셋은 없다.
- 활용 아이디어: 조건부 쓰기가 없는 저장소에서 표시 Key 하나로 옛 서버가 새 저장을 덮는 일을 막는다.
- 직접 구현: `FMServer.lua`(`readClaim`, `checkCamp`, `loadCamp`, `lostCamp`, `writeCamp`, `tickCamps`, 상태에 `sv`), `FMClient.lua`(`A.heard`, `A.netLost`, `A.drawNet`, `A.note`, `A.noAnswer`), 검사 `FMServerTests.lua` 6개와 `output/tools/luarun/play/net.lua`.
- 적용 위치: `Scenes/KawaiiIsland_v3.unity`의 기존 `FMServer`·`FMClient`(씬 변경 없음).
- 검증: 12번 문서의 같은 날짜 항목과 같다. 문서 확인은 저장소 안의 API 설명(`GetAsync` 약 4초 캐시, 조건부 갱신 없음)으로 했다. 미확인: 에디터 실행, 휴대폰, 실제 서버 두 대.

### 2026-12-30 다른 서버의 친구 방 찾기

- 재미스미스 제공 기능 쓰임(기존 활용 확장): DataStore `hf_camp_v1`에 Key `r_<방 코드>`를 더해 열린 방의 시각을 `SetAsync`·`GetAsync`로 나눈다. 새로 쓴 제공 리소스나 외부 에셋은 없다.
- 활용 아이디어: 서버끼리 이야기하는 기능이 없어도 저장소를 게시판처럼 써서 친구 방이 열려 있는지 알려 준다.
- 직접 구현: `FMServer.lua`(`dirWrite`, `dirTick`, `dirFind`), `FMClient.lua` `A.enter`의 안내 창.
- 적용 위치: `Scenes/KawaiiIsland_v3.unity`의 기존 `FMServer`·`FMClient`(씬 변경 없음).
- 검증: 12번 문서의 같은 제목 항목과 같다. 미확인: 에디터 실행, 휴대폰, 실제 서버 두 대.
- Zone 설정: `maxPlayerCount` 2 → 10(`Room.Match.asset`, `GameFrameworkManifest.asset`). 에디터 없이 파일의 값만 바꿨으므로 에디터 Zone 설정에서 10으로 보이는지 확인이 필요하다(미확인).
