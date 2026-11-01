# 내 식당 최초 생성·복원 연결

**Version:** 1.2 / 2026-11-01 (KST)

**현재 상태:** 초기 생성·복원 코드, Scene 배선, 상태 UI 완료. 격리 테스트 32/32 통과. 사용자가 `healingforest` 이름으로 등록을 진행한 뒤 Project ID 연결을 확인했다. 실제 저장 서버에 식당·개인 초기 기록을 각각 생성했고, Play를 종료한 뒤 신규 생성을 끈 새 실행에서 같은 계정의 두 기록이 쓰기 요청 없이 복원됐다. 실제 다른 계정·모바일 2대·친구 방문·재고 변경 저장은 미구현이다. 식당 매출 잔액 갱신은 2026-11-01에 추가했다(7절).

## 1. 범위와 구조

기존 `Base.unity`는 변경하지 않았다. 작업 Scene은 `CampingRestaurant.unity`다. 기존 12개 실행 기반에 서버 팩토리 3개를 추가하고 두 Bootstrap을 확장했다. C# 런타임 코드·제공 Lua 원본은 수정하지 않았다.

| 자체 파일 | 역할과 위치 |
|---|---|
| CRProfileRecords.lua | CR_Server. 인증된 Player.userId를 문자열로 보존하고 계정 키·초기 기록·소유자·schemaVersion·금액 형식을 검증 |
| CRProfileGateway.lua | CR_Server. 제공 LoadData를 재사용하고 명시적 없음 판별·최초 SetAsync 결과 검증을 보강 · 식당 장부 갱신 Update(실제 SetAsync 반환 확인) |
| CRProfileRepository.lua | CR_Server. 식당 → 개인 순서로 로드/최초 생성, 둘 모두 유효해야 Ready. 부분 저장 복구·계정별 진행 중 요청·시간 초과·이탈 정리 · SaveRestaurant(version+1, Busy, 미확인 시 1회 재전송) |
| CRServerBootstrap.lua | 인증 callerPlayer에서 계정 결정, 서비스·팩토리 조립, 접속자에게만 결과 전송, 본인 로드 결과를 서버 메모리에 보관 · 같은 서버 전용 SaveOwnRestaurant |
| CRClientBootstrap.lua | 자동 첫 조회·수동 다시 불러오기, 로딩/생성/복원/오류/결과 미확인 표시, 이전 요청 결과 무시 |
| CRPersistenceTests.lua | Scene에 연결하지 않는 격리 테스트 40건(2026-11-01). 실제 플랫폼 테스트가 아님 |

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
- 두 저장소 생성은 원자적 트랜잭션이 아니다. DataStore의 같은 ref 요청 순서는 여러 서버 간 배타 잠금이 아니다. CAS/조건부 갱신을 확인하지 못했다. GetAsync의 캐시와 다중 서버를 고려하면 precheck는 일반적인 overwrite 방지 잠금으로 사용할 수 없다. 식당 매출 잔액 갱신(7절)은 **주인 서버 1곳이 유일한 작성자**라는 전제로만 제공한다. 개인 지갑·재고·정산·교환 갱신 API는 여전히 없다.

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
3. 재료·협동 보상 변경 저장 전에 동시 갱신·중복 반영·부분 실패 복구를 확정한다. 식당 매출 잔액은 단일 작성자 전제로 7절에서 연결했으며, 친구 방문(다중 서버) 단계에서 작성자 단일화를 다시 검증한다.

## 6. 공식 근거·제공 활용

공식 문서는 2026-10-26 `zammy_docs`로 본문을 확인했다. [DataStore](https://developers-v2.gate8.com/en/01-editor/06-api-reference/DataType/DataStore), [GetAsync](https://developers-v2.gate8.com/en/01-editor/06-api-reference/DataType/DataStore/Method/GetAsync), [SetAsync](https://developers-v2.gate8.com/en/01-editor/06-api-reference/DataType/DataStore/Method/SetAsync), [저장 실습](https://developers-v2.gate8.com/en/01-editor/05-tutorials/08-save-data), [실패 진단](https://developers-v2.gate8.com/en/01-editor/07-troubleshooting/06-data-not-saved), [Inspector 선언](https://developers-v2.gate8.com/en/01-editor/04-lua/05-inspector-variables).

제공 LoadData·UI·이벤트·ScriptObject·RPC의 실제 역할, 원본/자체 확장 구분, 창의적 활용과 미검증 범위는 [13번 USE-002·004·005](13-ZAMMYSMITH_RESOURCE_USAGE.md)에 같은 작업에서 갱신했다.

## 7. 식당 돈 장부 통합 (2026-11-01)

결정: 16번 0.4 — 식당 돈의 정본은 `cr_restaurant_v1/restaurant_<userId>`의 salesBalance 하나다. `cr_solo_v2/owner_<userId>` 세션 스냅샷은 진행 중 작업 복구용이며 돈을 기록하지 않는다.

변경 전(source-observed): 세션 저장이 `metadata.coins`(서빙 +, 테이블 구매 −)를 3초 디바운스 SetAsync로 기록했고, `cr_restaurant_v1`은 최초 생성 1회만 써서 salesBalance가 항상 0이었다. 두 값 사이 동기화는 없었다.

| 파일 | 변경 |
|---|---|
| CRProfileGateway.lua | `Update(store,key,record)`: 공식 SetAsync, code=1과 실제 반환 payload 일치 시 Saved. 그 외 Unknown |
| CRProfileRepository.lua | OpenOwn 완료 시 식당 기록 보관. `SaveRestaurant(uid,{salesBalance,dayIndex,ledgerMigrated})`: 마지막 확인 기록 복사 → version+1 → Validate → Update. 동시 요청 Busy, 이탈 시 정리. 결과 미확인(Unknown, 30초 타임아웃 포함)이면 5초 뒤 같은 레코드·같은 version을 1회 재전송. 첫 시도의 늦은 성공은 완료로 받고 늦은 실패는 무시. 결과에 attempts 포함 |
| CRServerBootstrap.lua | `SaveOwnRestaurant(player,changes,done)`(같은 서버 전용, RPC 아님). 성공 시 보관 프로필 갱신. GetFoundationStatus.mutablePersistenceEnabled는 repository 준비 여부 |
| CRCampingSession.lua | `SetBalance(n)` 추가. Export가 coins를 빼고, Restore는 기록의 coins를 무시하고 현재 장부 값을 유지. 스키마 v2 유지(이전 기록 읽힘) |
| CRGameplayServer.lua | 세션 시작 시 salesBalance로 SetBalance. 저장 1회 = cr_solo_v2 확인 → 잔액·날짜가 바뀌었으면 SaveOwnRestaurant. 둘 다 확인돼야 `[CRCAMP_SAVE] CONFIRMED day=… balance=…`. 실패 시 `[CRCAMP_SAVE] FAILED day=… balance=… reason=…`(재시도 성공 시 `LEDGER_RETRY_OK`). 장부 쓰기 중에는 자체 30초 타임아웃을 멈춘다. `SESSION_READY`에 `ledgerDay`/`snapshotDay` 표시 |

쓰기 순서 근거: 세션 확인 뒤 장부를 쓰므로 중간 실패 시 최대 디바운스 1회분 매출이 빠질 수 있지만, 같은 주문 대금이 두 번 들어가는 일은 없다. 재전송은 같은 전체 레코드이므로 먼저 보낸 쓰기가 반영됐어도 두 번 적용되지 않는다. 최종 실패 후에는 persistence=Unknown이 되어 그 실행 동안 자동 저장이 멈춘다(기존 동작 유지).

1회 마이그레이션: 로드 시 식당 기록에 `ledgerMigrated`가 없으면 cr_solo_v2 기록의 정수 coins(≥0)와 day(≥1)를 salesBalance·dayIndex로 옮기고 `ledgerMigrated="cr_solo_v2"`를 함께 쓴다(기록이 없으면 현재 값 유지 + 표시만). 성공 로그 `[CRCAMP_SAVE] LEDGER_MIGRATED`. 실패 시 세션을 시작하지 않고 SAVE_LOAD_FAILED를 돌려준다. 이후 cr_solo_v2에 남은 coins는 읽지 않는다.

검증:
- 격리 Lua 5.3(tolua): CRPersistenceTests **40/40**(장부 갱신·version·새 repository 복원, 미로드/음수·소수 거부, 미확인 후 재전송·Busy, 두 번째도 미확인이면 Unknown·version 유지, 타임아웃 재시도 후 늦은 응답 무시, 첫 시도 늦은 성공으로 완료, 이탈 후 무시, raw Update echo·중복 콜백·잘못된 키). CRCampingTests **50/50**(스냅샷에 coins 없음·Restore가 장부 값 유지, SetBalance 거부 포함). 결과: [output/camping-ledger](../output/camping-ledger/). 소스 묶음은 `output/camping-ledger/build_sources.py`가 패치 파일의 SHA-256을 MCP contentHash와 대조한 뒤 만든다.
- lua.check_syntax: 변경 7개 파일 isValid=true(동적 전역 등 기존 유형 경고만).
- 에디터 Play(server_with_client, 사용자 수동 플레이 포함): 첫 행동 뒤 `CONFIRMED day=3 balance=321`, 판매 3건 321→371→399→449 CONFIRMED, Stop→Play 후 `balance=449` 유지. 다음 날 전환 저장 1회는 장부 쓰기가 확인되지 않아(`ledgerDay=3 snapshotDay=4`, 원인 미확인·당시 로그 소실) 진단 로그와 1회 재시도를 추가했다. 이후 플레이 뒤 재시작에서 `SESSION_READY restored=true ok=true balance=491.0 ledgerDay=4.0 snapshotDay=4.0` — 판매와 날짜가 모두 cr_restaurant_v1에 저장됐다. Console Warning/Error 0. 재시도가 실제로 발동했는지는 로그가 남지 않아 미확인.

미확인: 다중 서버·다중 기기 동시 쓰기, 동일 키 연속 쓰기 제한(공식 문서에 없음), DataStore 수명·한도(16번 16.3), 모바일 앱 재입장, 주인 이탈 중 쓰기 결과.

## 8. Project ID 불일치로 인한 403 (2026-11-01)

팀원 커밋이 Project ID를 다른 계정의 프로젝트(`um01m63qdttdkzj`)로 바꾼 뒤 사용자 계정의 모든 DataStore 읽기가 `403 / Api ErrorCode 100001`로 실패했다(`LOAD_FAILED`, 세션 미시작). 작업 트리의 Project ID를 사용자가 등록한 `um01m5w4w06wj12`로 되돌려 복원을 확인했다(`SESSION_READY restored=true balance=310 day=3`). 커밋된 값과 다르므로 팀이 공통 Project ID와 멤버 권한을 정해야 한다. 상세는 18번 13.3.

**결정 (2026-11-01):** 사용자 결정으로 팀 공통 Project ID를 사용자 프로젝트 `um01m5w4w06wj12`로 통일하고 main에 커밋했다(`87ec6878`, 원격 push 전). 팀원(박세준) 계정을 이 프로젝트 멤버로 추가해야 팀원 쪽 DataStore 접근이 된다 — Creator Hub 작업이며 Editor MCP로 할 수 없다. 팀원 프로젝트 `um01m63qdttdkzj`에 저장된 데이터는 이 프로젝트로 넘어오지 않는다.

**멤버 추가 확인 (2026-11-01, docs-confirmed):** Creator Hub 홈 대시보드 문서(`zammy-docs://guide/10-creator-hub/01-dashboard.md`)에 "그룹 멤버 초대 기능은 추후 업데이트될 예정"으로 명시돼 있어, 현재는 팀원 계정을 이 프로젝트에 추가할 수 없다. 그룹 문서는 권한 문제를 Project ID 변경으로 우회하지 말라고 안내한다. 기능이 나오기 전까지 팀원은 자기 계정의 Project ID로 로컬에서만 테스트하고 그 줄을 커밋하지 않는다(예: `git update-index --skip-worktree`), 또는 DataStore 없이 테스트한다.
