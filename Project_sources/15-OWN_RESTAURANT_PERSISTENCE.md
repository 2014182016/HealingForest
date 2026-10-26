# 내 식당 최초 생성·복원 연결

**Version:** 1.1 / 2026-10-26 (KST)

**현재 상태:** 초기 생성·복원 코드, Scene 배선, 상태 UI 완료. 격리 테스트 32/32 통과. 사용자가 `healingforest` 이름으로 등록을 진행한 뒤 Project ID 연결을 확인했다. 실제 저장 서버에 식당·개인 초기 기록을 각각 생성했고, Play를 종료한 뒤 신규 생성을 끈 새 실행에서 같은 계정의 두 기록이 쓰기 요청 없이 복원됐다. 실제 다른 계정·모바일 2대·친구 방문·잔액/재고 변경 저장은 아직 미검증/미구현이다.

## 1. 범위와 구조

기존 `Base.unity`는 변경하지 않았다. 작업 Scene은 `CampingRestaurant.unity`다. 기존 12개 실행 기반에 서버 팩토리 3개를 추가하고 두 Bootstrap을 확장했다. C# 런타임 코드·제공 Lua 원본은 수정하지 않았다.

| 자체 파일 | 역할과 위치 |
|---|---|
| CRProfileRecords.lua | CR_Server. 인증된 Player.userId를 문자열로 보존하고 계정 키·초기 기록·소유자·schemaVersion·금액 형식을 검증 |
| CRProfileGateway.lua | CR_Server. 제공 LoadData를 재사용하고 명시적 없음 판별·최초 SetAsync 결과 검증을 보강 |
| CRProfileRepository.lua | CR_Server. 식당 → 개인 순서로 로드/최초 생성, 둘 모두 유효해야 Ready. 부분 저장 복구·계정별 진행 중 요청·시간 초과·이탈 정리 |
| CRServerBootstrap.lua | 인증 callerPlayer에서 계정 결정, 서비스·팩토리 조립, 접속자에게만 결과 전송, 본인 로드 결과를 서버 메모리에 보관 |
| CRClientBootstrap.lua | 자동 첫 조회·수동 다시 불러오기, 로딩/생성/복원/오류/결과 미확인 표시, 이전 요청 결과 무시 |
| CRPersistenceTests.lua | Scene에 연결하지 않는 격리 테스트 32건. 실제 플랫폼 테스트가 아님 |

경로: `Assets/Vulcanus/MyAssets/CampingRestaurant/Scripts/`. 기존 CRServicePorts의 다른 서비스는 미구현 상태를 유지한다. `GetOwnProfile(player)`는 같은 서버의 후속 기능을 위한 조회이며 RPC로 등록하지 않았다. 입장 확정·친구 방문·영업을 자동 시작하지 않는다.

## 2. 저장 규칙

| 구분 | store code | entry key | 주요 데이터 |
|---|---|---|---|
| 식당 | cr_restaurant_v1 | restaurant_<userId> | 소유자, 설비·장식·배치, 식당 재고·매출·단골·이력 |
| 개인 | cr_player_v1 | player_<userId> | 개인 창고·지갑·숙련·참여·보상 이력 |

- uid는 인증된 `callerPlayer.userId`의 `tostring` 결과다. `Player.id`는 현재 연결용으로만 사용한다. 클라이언트가 계정·역할·보상·전체 저장 데이터를 지정하는 API는 없다.
- schemaVersion=1, recordType, version=1을 저장한다. 첫 기록은 잔액 0·빈 보관함이며 실제 시작 자금/레시피 보상 정책을 추가한 것이 아니다. 시간·무작위 값·최초 보너스를 넣지 않아 같은 계정 초기화가 같은 논리 데이터를 만든다.
- LoadData는 빈 값·깨진 JSON도 생성 가능 신호로 바꾼다. 그 신호만으로 쓰지 않고 raw GetAsync의 **110703/110704**만 없음으로 인정한다. 403·시간 초과·code=1이지만 값 없음·손상 데이터는 초기화하지 않는다.
- 제공 SaveData는 실제 반환값 대신 요청 JSON을 콜백에 돌려준다. 초기 생성은 공식 SetAsync를 직접 호출해 code=1과 실제 반환 payload 일치를 검사한다. 제공 원본은 유지한다.
- 식당 저장 후 개인 저장 실패 시 Ready로 표시하지 않는다. 재시도는 먼저 읽어서 이미 저장된 식당을 유지하고 없는 개인 기록만 생성한다.
- 결과 중복은 한 번만 처리한다. 이탈·종료 뒤 콜백을 무시하고, 30초 미확인 결과는 Unknown으로 처리한다. 이미 보낸 원격 쓰기가 취소됐다고 주장하지 않는다. 자동 쓰기 재시도는 없다.
- 두 저장소 생성은 원자적 트랜잭션이 아니다. DataStore의 같은 ref 요청 순서는 여러 서버 간 배타 잠금이 아니다. CAS/조건부 갱신을 확인하지 못했으므로 **기존 잔액·재고 갱신, 정산, 교환 API는 제공하지 않는다.** GetAsync의 캐시와 다중 서버를 고려하면 precheck는 일반적인 overwrite 방지 잠금으로 사용할 수 없다. 현재 초기화 전용 범위를 넘어설 때 작성자 단일화·일관성 설계가 선행되어야 한다.

## 3. Scene·UI·RPC 연결

기존 Expose 상대 순서를 유지하고 Server Bootstrap 끝에 ProfileRecords/Gateway/Repository Factory, RestaurantStore, PlayerStore, AllowInitialCreate를 추가했다. AllowInitialCreate의 저장값은 true다. Client에는 StatusText·ReloadButton Component를 연결했다. 모든 기존 Factory·Inventory·Storage·Server/Client 참조도 유지했다.

`AnchoredCanvas/CR_ProfilePanel`은 표준 UI Button 구성에서 Button만 제거한 표시 패널이다. Text는 제공 Katuri_Merged 폰트를 사용한다. `CR_ReloadProfile`의 클릭은 `Button.onClick:AddListener`로 구독하고 같은 함수로 해제한다. 초기 화면 이름표와 겹치는 것을 확인해 패널을 상단 앵커로 옮겼다. 등록 후 두 번의 16:9 Editor 실행에서 생성·복원 문구와 잔액을 읽을 수 있고 캐릭터 이름표와 겹치지 않는 것을 확인했다. 모바일 가독성은 미검증이다.

RPC trace:

1. Client `CRClientBootstrap` → `this.scriptObject:CallServer(Server, "RequestOwnProfile", requestId)`.
2. Server `__SERVER_CALL__(this, sg.Type.int)` → callerPlayer 인증 → 본인 기록만 조회.
3. 응답 시 GetPlayer(connectionId)와 계정 문자열을 다시 비교. 연결 재사용·이탈 시 이전 응답을 보내지 않음.
4. Server `CallOwner(Client, connectionId, "ProfileStatus", requestId, json)` → Client `__CLIENT_CALL__(this, sg.Type.int, sg.Type.string)`.
5. 클라이언트에는 결과 상태·생성 여부·본인 식당 매출·개인 지갑만 보낸다. 다른 사용자의 보관함이나 계정 데이터를 브로드캐스트하지 않는다.

source-observed: MCP Lua read-back. docs-confirmed: 공식 CallServer/CallOwner·Player.userId·GetPlayer·OnPlayerLeave·Button.onClick 문서. editor-observed: Bootstrap과 부모의 Networked·참조·저장. runtime-observed: 실패 결과 왕복·수동 버튼 재요청, 등록 후 최초 생성·새 실행의 읽기 전용 복원·성공 결과의 UI 표시.

## 4. 검증 결과

- 격리 Lua 5.3: **32 passed, 0 failed**. 키 정밀도, 두 계정 격리, 새 repository 복원, 부분 저장 복구, 소유자/schema/금액 거부, 읽기 전용 모드, 중복·타임아웃·이탈, 제공 신호 보강, 실제 반환값 확인, 인증 요청자·응답 대상·연결 재사용 차단을 포함한다. DataStore·RPC·PlayerService·cjson은 테스트 대역이다.
- 정적 검사: 신규 저장 팩토리 3개 진단 0. 최종 Bootstrap·테스트도 문법 오류 0. 동적 엔진 전역·모듈·조건 추론 등 경고는 [진단 JSON](../output/camping-persistence/verification.json)에 그대로 남겼다. 경고를 런타임 성공으로 대체 해석하지 않는다.
- 등록 전 로컬 Test Play 이력: server_with_client, 추가 launcher 0. 인증 계정 키 조회, Server 시작 로그, Client 오류 응답, 다시 불러오기 클릭을 확인했다. 제공 GetAsync 응답은 code=76001, HTTP 403, API code=100001. 2회 READ와 2회 오류 결과를 관찰했으며 CREATE_REQUEST는 0회다. 이때 Unity Console Error/Exception 항목은 0이나 저장 실패는 제공 Log 항목에 기록되어 있다.
- 등록 연결: 처음 Data 창 Project ID는 `없음`이었다. Game Registration 기본 그룹은 `Eager Almond Marshmallow 99`였고, 사용자가 게임 이름을 `healingforest`로 지정한 뒤 등록을 직접 진행했다고 알렸다. 이후 Data 창에서 Project ID `um01m5w4w06wj12`가 표시되는 것을 확인했다. Hub의 최종 제목은 별도로 재열람하지 않았다. 등록은 Publish와 별개다.
- 등록 후 첫 실행: AllowInitialCreate=true, 새 UGC 빌드, server_with_client, 추가 launcher 0. 실제 인증 userId `250705589`에 대해 두 저장소 각각 CREATE_REQUEST → CREATE_CONFIRMED, `READY restaurantCreated=true playerCreated=true`, Client Ready를 확인했다. UI는 ‘나만의 식당이 준비되었습니다.’와 식당 매출 0.0·개인 지갑 0.0을 표시했다. 403 재발 없음, Console Error 0.
- 별도 실행의 복원: 첫 Play 종료 → AllowInitialCreate=false로 Scene 저장 → UGC 재빌드 → 새 Play. 동일 userId와 저장소에서 READ 2회, **CREATE_REQUEST 0회**, `READY restaurantCreated=false playerCreated=false`, Client Ready를 확인했다. UI는 ‘내 식당을 다시 불러왔습니다.’와 동일한 두 잔액을 표시했다. Console Error 0. 이 검증은 같은 프로젝트·계정의 Editor 재실행 범위이며 모바일 앱 재입장 검증을 대신하지 않는다.
- 최종 소스의 서버 로드 상태 보관·정리와 같은 서버 조회 함수 보강도 등록 후 실제 실행에 포함됐다. 함수별 이탈/연결 재사용 분기는 기존 격리 테스트로 검증했으며 실제 다른 계정/연결 강제 이탈은 아직 미검증이다.
- 두 Play 종료 뒤 AllowInitialCreate=true를 복구하고 Scene 저장·read-back을 확인했다. 최종 isPlaying/isPaused/isCompiling/isUpdating/isPlayingOrWillChangePlaymode는 모두 false, Scene isDirty=false다. 현재 도구는 실행 중 isPlayingOrWillChangePlaymode=true를 유지하므로, ‘실행 중이거나 진입 예정’이라는 live schema와 Ready 실행 로그를 기준으로 확인했다.
- Scene 저장 완료, Test Play 종료. Base의 Git diff 없음. Test Play가 갱신한 Addressables 그룹·Manifest·PackingConfig·StartUpSetting·플랫폼 설정 등은 자동 생성 변경이며 원래 폰트/문서 변경과 함께 보존했다. Git commit/push는 하지 않았다.

[테스트 결과](../output/camping-persistence/test-results.txt), [최종 MCP 소스](../output/camping-persistence/test-sources-final.json), [Bootstrap 소스](../output/camping-persistence/runtime-sources.json), [등록 전 Editor·403 이력](../output/camping-persistence/verification.json), [등록 후 생성·복원 근거](../output/camping-persistence/post-registration-verification.json), [수정 전 Bootstrap](../output/camping-persistence/before-sources.json).

```powershell
python Assets/Vulcanus/MyAssets/Script/Tests/run_foundation_tests.py --source-json output/camping-persistence/test-sources-final.json --runtime-source-json output/camping-persistence/runtime-sources.json --lua-library Packages/com.unity.china.luaframework/Plugins/x86_64/tolua.dll --suite CRPersistenceTests
```

## 5. 이어서 완료할 검증

등록 연결·본인 최초 저장·새 실행 읽기 전용 복원은 4절 절차로 완료했다. 남은 범위는 다음과 같다.

1. 실제 다른 계정에서도 자기 기록만 보이는지 검증한다. 격리 테스트의 두 계정은 실제 온라인 두 계정 테스트를 대신하지 않는다.
2. 주인 캠핑장 접속·친구 방문과 관리 권한을 구현하고, 초기 단계에 모바일 2대·앱 중단·재입장·주인 이탈을 검증한다. 현재 지원 여부는 미확인이다.
3. 재료·매출·협동 보상 변경 저장 전에 작성자 단일화·동시 갱신·중복 반영·부분 실패 복구를 확정한다. 초기 프로필의 생성·복원 성공을 경제 시스템 저장 완료로 해석하지 않는다.

## 6. 공식 근거·제공 활용

공식 문서는 2026-10-26 `zammy_docs`로 본문을 확인했다. [DataStore](https://developers-v2.gate8.com/en/01-editor/06-api-reference/DataType/DataStore), [GetAsync](https://developers-v2.gate8.com/en/01-editor/06-api-reference/DataType/DataStore/Method/GetAsync), [SetAsync](https://developers-v2.gate8.com/en/01-editor/06-api-reference/DataType/DataStore/Method/SetAsync), [저장 실습](https://developers-v2.gate8.com/en/01-editor/05-tutorials/08-save-data), [실패 진단](https://developers-v2.gate8.com/en/01-editor/07-troubleshooting/06-data-not-saved), [Inspector 선언](https://developers-v2.gate8.com/en/01-editor/04-lua/05-inspector-variables).

제공 LoadData·UI·이벤트·ScriptObject·RPC의 실제 역할, 원본/자체 확장 구분, 창의적 활용과 미검증 범위는 [13번 USE-002·004·005](13-ZAMMYSMITH_RESOURCE_USAGE.md)에 같은 작업에서 갱신했다.
