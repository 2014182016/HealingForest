# 재미스미스 리소스·기능 활용 기록

**Version:** 1.7 / 2026-10-27 (KST)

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
| 2026-10-27 | USE-012 조리 애니메이션·오디오·개인 모달, USE-013 야외 화구·색감·조명 추가. 자체 생성 아트·기존 음원·외부 모델·Unity Light를 제공 원본과 구분. 사용자 요청대로 Play 미실행. |
| 2026-10-26 | 여섯 단계 조리의 UI/RawImage 활용 USE-010, 캠핑장 소품 조합 USE-011 추가. 제공 기능과 자체 생성 아트를 분리하고 사용자 직접 실행 검증으로 상태를 표시. |
| 2026-10-26 | 사용자 평가 기준에 따라 활용 기록 신설. 실제 적용 기록 양식과 검증 상태를 정의하고, 직전 검토의 후보 12건을 분리 등록. 리소스 도입·코드·Scene 변경 없음. |
| 2026-10-26 | 새 CampingRestaurant Scene의 InventoryManager·Data store Manager·기본 UI·공식 Lua 기반 활용 USE-001~004 등록. 실제 배치·참조 및 격리 테스트와 미구현 플레이를 구분. 로컬 암살 기능 복원은 14번 문서에 기록. |
| 2026-10-26 | 리소스 중심 배치 후보 18종과 Palette의 같은 파일명 후보 7종 확인, 구역별 배치안 기록. 사용자 요청으로 실행 중 테스트 유지. 가져오기·Scene 배치·저장 미수행. |
| 2026-10-26 | USE-002·004·005에 DataStore 초기 생성·계정별 RPC·제공 UI 성공 안내 적용. 등록 전 403 이력과 격리 테스트 32건 보존. 사용자의 healingforest 등록 후 실제 두 기록 생성·새 실행 읽기 전용 복원·상단 UI 표시 확인, 제공 원본과 자체 확장 및 모바일/협동 미검증 범위 구분. |
