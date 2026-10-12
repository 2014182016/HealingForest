# Healing Forest 프레임워크 기반 코드

이 코드는 Stage_01 개발을 시작하기 위한 Lua 클래스 기반이다. 클래스별 상태 모델, 로컬 의존성 조립, 서버 권한의 공통 처리, C2 실행·수습·마감 규칙을 포함한다. Scene 연결과 콘텐츠 설정을 완료한 플레이 가능한 게임은 아니다.

## 기준과 검증 범위

- V3.0 전체 시스템 설계와 프로젝트의 V3.1 모바일 기획을 참고했다.
- 역할·결과 판정은 `project_sources/10-GAMEPLAY_CONTRACT.md`, 명령·상태·취소는 `11-STATE_COMMAND_CONTRACT.md`를 적용했다.
- Stage_01은 300초, 일반 행동 공유, P1 임무 준비 → P2 인수·실행 → 양측 수습이다.
- 런타임 C#·Unity Native API를 추가하지 않았다.
- 기존 스크립트 및 Scene 바인딩은 수정하지 않았다. 새 Lua asset과 importer metadata만 에디터를 통해 생성했다.
- 74개 Lua 파일 모두 Editor MCP 문법 검사 성공, 오류 0·경고 0. unused 등 hint는 성공 판정과 별도다.
- 에디터에서 다시 읽은 최종 소스를 격리된 프로젝트 Lua 5.3 라이브러리로 실행한 순수 로직 테스트 21개 통과.
- `__CREATOR__.new()`와 플랫폼 어댑터는 테스트 대역이다. 이 결과는 Unity lifecycle, 실제 RPC, 거리·시야, 모바일 복구의 실행 검증이 아니다.
- 상세 파일 hash와 검사 결과는 [foundation_validation.json](Tests/foundation_validation.json)에 기록했다.

## 폴더 구성

| 폴더 | Lua 파일 수 | 영역 |
|---|---:|---|
| Core | 12 | 세션·시계·최종 결과·복구·이벤트·조립 |
| Network | 10 | 명령·중복 제거·작업·권한 상태·snapshot |
| Player | 7 | 역할·입력·선택·운반·핑 |
| Cooking | 7 | 음식·기구·테이블·주문·일반 서빙 |
| Mission | 7 | C2 규칙·임무 진행·식별·C3 확장 계약 |
| AI | 7 | NPC 모델·행동 상태 전이·월드 조회 경계 |
| Evidence | 6 | 증거·목격·의심·수습·검열 계획 |
| Data | 12 | 콘텐츠와 설정 데이터 팩터리 |
| Presentation | 5 | HUD·피드백·카메라·앱 생명주기 |
| Tests | 1 | 순수 로직 테스트 |

## 클래스 사용 방식

각 파일은 재미스미스 LuaScript asset이며 `__CREATOR__.new()`로 팩터리 테이블을 선언한다.

- `factory.GetClassName()`: 파일의 클래스명.
- `factory.Create(registry)`: 해당 세션 또는 클라이언트의 독립 인스턴스 생성.
- 모델·설정 팩터리 인스턴스의 `New(values)`: 상태/정의 레코드 생성.
- 자체 메서드는 점 호출을 사용한다. `GetLua()` 등 실제 ScriptObject API는 콜론 호출을 사용한다.
- `FrameworkBootstrap`이 의존 순서대로 Create를 호출한다. 같은 실행 환경의 모든 서비스가 하나의 registry를 공유한다.
- 다른 ScriptObject의 OnStart를 수동 호출하지 않는다. 이 팩터리들은 OnStart에 의존하는 엔진 작업을 하지 않는다.
- `StateStore`는 서버 논리 상태의 단일 원본이다. Read는 복사본이고 변경은 Commit의 동기 mutator로만 확정한다.
- 데이터는 순환 참조가 없는 평범한 Lua 값/테이블이어야 한다. 엔진 Entity·Component 참조는 어댑터에 보관하고 snapshot에 넣지 않는다.
- C# 상속이나 자동 Lua module loader를 전제하지 않는다. 예를 들어 FoodItem은 CarryItem의 공통 필드 계약을 가진 레코드 팩터리다.

### 로컬 조립

문서로 확인된 참조 경로는 같은 실행 환경의 ScriptObject에서 `GetLua()`로 얻은 테이블이다. LuaScript asset 파일을 실행 객체 참조 대신 전달하지 않는다.

아래 예시는 실제 참조가 준비된 실행 함수 안에서 사용하는 연결 예시다. 이 문서만으로 Scene 객체가 생성되지는 않는다.

```lua
-- bootstrapScript: 같은 실행 환경의 FrameworkBootstrap ScriptObject
-- factoryScripts: 필요한 클래스가 연결된 로컬 ScriptObject 참조의 Lua 배열
-- adapters: 아래 계약을 구현한 로컬 함수 테이블
local factory = bootstrapScript:GetLua()
if factory == nil then return end
local composer = factory.Create({})
local registry, reason = composer.BuildFromScripts(factoryScripts, "Server", adapters)
if registry == nil then
    -- 연결 누락 원인을 표시하고 게임 시작을 보류한다.
    return
end
```

`Build(factoriesByName, role, adapters)`는 이미 얻은 로컬 팩터리 테이블을 받는다. `BuildFromScripts`는 준비되지 않은 참조와 중복 클래스명을 거부한다. role은 실제 실행 환경과 일치하는 Server 또는 Client여야 하며 클라이언트가 전송한 역할 문자열로 결정하지 않는다.

현재 서버 조립은 전체 팩터리를 준비하는 명시적 기반 구현이다. 클라이언트 조립은 입력·표시·클라이언트 상태·공용 모델만 선택한다. 자동 로딩/공유 module 캐시를 도입하기 전 지원 API를 별도 확인한다. 테스트 파일의 ScriptObject 배치는 필요 없다.

### 세션 시작 순서

1. 같은 환경의 팩터리들로 registry를 만든다. 서버·클라이언트 registry는 서로 다른 인스턴스다.
2. 인증된 사용자 매핑으로 GameSession.Initialize(sessionId), Join(participantId, role)를 호출한다.
3. RecipeData·MissionData 등의 콘텐츠 정책과 WorldAdapter 연결을 검증한다.
4. 서버의 신뢰된 초기화 코드에서 모델 팩터리로 음식·기구·NPC·임무를 생성하고 StateStore.Commit으로 등록한다. 사용자 명령이 임의의 root state를 전달해서는 안 된다.
5. StageDirector.Configure에 duration=300과 비어 있지 않은 requiredMissionIds를 제공한다.
6. 양측 준비를 SetReady로 확정한 뒤 GameSession.Start를 호출한다.
7. 서버 실행 함수에서 StageDirector.Tick(deltaTime)을 호출한다. 정지 중에는 별도의 실제 경과 시간으로 SessionRecovery.AccumulatePause를 호출한다.
8. 클라이언트는 승인된 세션 전환 후 ClientStateStore.AuthorizeSession을 호출하고, 검증된 전체 snapshot을 적용한 후에만 입력을 해제한다.

원격 receiver 객체와 그 상위 계층은 Networked 설정이 필요하다. 원격 수신 ClientScriptObject는 월드에 두고 실제 UI Component는 클라이언트에서 연결한다. 현재 소스에는 미검증 인자 타입·직렬화를 사용한 RPC receiver를 임의로 선언하지 않았다.

## 실제 포함된 기반 로직

- 두 참가자의 고정 역할, 준비, 시작 및 유효 시간.
- copy-on-write 상태 확정, rollback이 필요한 부분 적용 방지, 최종 결과 불변.
- 세션+인증된 참가자+epoch+commandId 중복 키, 같은 키의 내용 변경 거부.
- 관련 자원 버전 검사 및 등록되지 않은 명령 거부.
- 작업 점유·취소·시작 전 취소 기록·완료 재검사·점유 해제.
- 음식 인계의 양측 슬롯/소지권 원자적 변경, 일반 서빙과 위험 실행 분리.
- C2의 같은 음식·시도·P1 준비·P2 인수 이력 검사, 검열관 거부와 일반 손님 오대상 실패 구분.
- 실행 결과/음식 소비/필수 증거 생성의 일괄 확정, 양쪽 역할의 수습.
- 마감 미수습 실패, 의심 100 실패, 마감 경계 전 완료와 정확히 경계의 완료 구분.
- 공유 정지와 epoch 교체, 누적 60초 예산 초과의 기술적 중단.
- snapshot 순서/세션 검사, 늦은 응답으로 화면 상태를 되돌리지 않음.
- 목격 중복 제거, 증거 존재 자체로는 의심이 증가하지 않음.
- NPC별 기본 행동 전이표, 검사 확률 환산, 클라이언트 표시 인터페이스.

## 의도적으로 아직 연결하지 않은 영역

기반 코드가 성공처럼 반환하지 않도록 미설정 경로는 사유와 함께 거부한다.

- 실제 이동·집기·놓기·아이템 장착/생성/제거.
- 조리 재료 소비와 취소 시 진행률/환급 정책, 레시피 3종, 임무 준비 완료 규칙.
- NPC 스폰·길찾기·관심 누적·자율 행동 스케줄러와 실제 시야 판정.
- 자연 의심 감소 정책 및 실제 검열관 스폰·경고·방문 스케줄링.
- C3 타이밍과 지연 보정, C4 콘텐츠.
- 네트워크 codec, payload 크기/분할, 인증·전송·수신 함수 연결, 전체 snapshot schema와 수신자별 정보 투영.
- 모바일 앱 중단 감지의 서버 전달, 인증된 재입장, 권한 유지, 양측 준비·3초 재개 확인.
- HUD Component·카메라·소리·진동 연결.
- 별점 합산, 해금/보상량, 영속적 exactly-once 보상 저장.

CookingService.RegisterRecipe는 해당 레시피의 동기 validate/complete 작업 규칙을 등록한다. 이 함수들은 draft state 안에서만 읽고 변경해야 하며 RPC·월드 생성·파일 쓰기 같은 외부 부수 효과를 실행하면 안 된다. 조리 기구의 독립 가열은 플레이어의 취소 가능한 ActionTask와 별도 상태로 연결한다.

현재 bootstrap이 등록한 서버 명령은 Transfer, Serve, ExecuteMission, Cleanup, CancelTask다. 나머지는 해당 검증·콘텐츠·플랫폼 연결을 구현한 뒤 CommandGateway.Register로 등록한다. 일반 행동 권한이 허용된다는 것과 그 행동의 handler가 구현됐다는 것은 별개다.

## 어댑터 계약

어댑터는 프로젝트에서 작성할 로컬 함수다. 다음 이름은 재미스미스 API 이름이 아니다. 누락되면 명시적으로 미확인/미설정 사유를 반환한다.

| 이름 | 계약 |
|---|---|
| canReach(participantId, targetId, range) | 서버에서 실제 위치와 접근 조건을 검증해 boolean, reason 반환 |
| canSee(npcId, subjectId) | 실제 시야·거리·차폐를 검증 |
| moveNpc(npcId, destinationId) | 검증된 이동 기능 연결 |
| presentWorld(value) | 클라이언트 월드 표현 |
| authenticateCaller(callerContext) | 원격 호출 중 확보한 인증 문맥을 participantId에 매핑. 클라이언트 제공 ID 사용 금지 |
| validateDangerConfirmation(participantId, command, state) | 전용 대상 확인/홀드와 실행 조건을 검증 |
| sendCommand(command) | 검증된 codec/RPC로 전송. timeout을 게임 실패로 간주하지 않음 |
| projectSnapshot(state, participantId) | 단일 revision을 유지하며 수신자에게 허용된 정보만 투영 |
| validateSnapshot(snapshot) | 필수 필드·참조·일관성·분할 완성 여부를 검증 |
| sendSnapshot(participantId, snapshot) | 전체 상태 전송 |
| authorityRetained | 실제 유지 검증을 완료한 통합 계층만 true 제공. 문서상 지원 선언이 아님 |
| verifyResume(snapshot) | 원래 참가자 인증·권한 유지·snapshot 적용·양측 준비·재개 카운트다운 완료 확인 |
| buildScheduledOrder(index, now, state) | 유효한 손님/테이블/레시피와 deadline이 있는 주문 반환 |
| observeClue(participantId, npcId, state) | 공개 가능한 관찰 단서만 반환 |
| recognizeEvidence(npcId, evidence) | NPC 유형/인지 정책에 따른 boolean, severity |
| sendPing(participantId, kind, targetId) | 공개 범위에 맞는 팀원 신호 |
| renderHud(model), presentFeedback(event), followCamera(entityId) | 실제 로컬 Component/카메라 연결 |
| releaseInput(), notifyAppState(isForeground) | 입력 해제와 앱 상태 전달 |
| telemetryExport(rows, dropped) | 인증 토큰을 제외한 기록 내보내기 |
| applyRewardOnce(result) | resultId 기반 영속적 원자적 중복 방지. 메모리 캐시는 영속 보장이 아님 |

## 테스트

[FrameworkTests.lua](Tests/FrameworkTests.lua)의 Run(factories)은 독립 서버·클라이언트 registry와 테스트 대역을 생성한다. 테스트용 StateStore 초기화는 실제 사용자 요청 handler에 노출하지 않는다.

[run_foundation_tests.py](Tests/run_foundation_tests.py)는 Editor MCP가 반환한 소스 map JSON만 읽고, 프로젝트의 x86_64 tolua.dll을 별도 프로세스에서 실행한다. target-project Lua 파일을 직접 읽지 않는다.

```powershell
& '<bundled Python 경로>' 'Assets/Vulcanus/MyAssets/Script/Tests/run_foundation_tests.py' --source-json '<Editor MCP read-back source map JSON>' --lua-library 'Packages/com.unity.china.luaframework/Plugins/x86_64/tolua.dll'
```

테스트 항목은 상태 원자성, 역할 권한, 중복 인계/요청 내용 변조, 슬롯 부족, 검열관 거부, 오대상 실패, C2 수습/마감, 빈 증거와 미설정 증거 구분, 선행 취소, 완료 거리 재검사, 마감 경계, 정지/epoch, 기술적 중단, 목격 중복, snapshot 역순/다른 세션, 미설정 어댑터 거부다.

## 근거와 증거 구분

- source-observed: 기존 InputController.lua의 __CREATOR__.new, 로컬 GetLua() 사용 패턴을 Editor MCP로 확인.
- docs-confirmed: [GetLua](https://developers-v2.gate8.com/en/01-editor/06-api-reference/Entity/ScriptObject/Method/GetLua), [서버 클라이언트 통신](https://developers-v2.gate8.com/en/01-editor/04-lua/08-network-calls).
- editor-observed: Custom Palette 아래 새 파일 생성·hash read-back·문법 검사.
- isolated-runtime-observed: 프로젝트 Lua 5.3 라이브러리에서 테스트 21개 통과.
- unconfirmed: 실제 Scene 바인딩·Unity Test Play·원격 호출 및 모바일 2대 실행. 새 코드로 빌드/게시하지 않음.

## 클래스 목록

### Core

| 클래스 | 책임 |
|---|---|
| [ConfigurationCatalog](Core/ConfigurationCatalog.lua) | Copies registered definitions and rejects duplicate keys. Lock before starting a session. |
| [DomainEventBus](Core/DomainEventBus.lua) | Local subscriptions only. No RPC, state mutation or durable delivery guarantee. |
| [FrameworkBootstrap](Core/FrameworkBootstrap.lua) | Explicit composition root. Factories are local GetLua() tables; no require path or runtime asset loading assumed. |
| [FrameworkSupport](Core/FrameworkSupport.lua) | Pure value copying, comparison and guard helpers. |
| [GameClock](Core/GameClock.lua) | Effective gameplay time. Resume never consumes suspended elapsed time. |
| [GameSession](Core/GameSession.lua) | Two distinct participants with fixed roles. A new round requires a new registry/session. |
| [ProgressionService](Core/ProgressionService.lua) | Reward application requires an idempotent durable adapter keyed by resultId. |
| [ResultEvaluator](Core/ResultEvaluator.lua) | Terminal result is immutable. Fatal failures outrank closing success. |
| [SessionRecovery](Core/SessionRecovery.lua) | Logical shared pause. Platform authority retention and authenticated reconnection remain adapter gates. |
| [StageDirector](Core/StageDirector.lua) | Drives effective time and dispatches work deadlines before the closing boundary. |
| [StageResult](Core/StageResult.lua) | StageResult value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [TelemetryRecorder](Core/TelemetryRecorder.lua) | Bounded in-memory telemetry. Export is an injected adapter, not Editor Log persistence. |

### Network

| 클래스 | 책임 |
|---|---|
| [ActionResult](Network/ActionResult.lua) | ActionResult value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [ActionTaskService](Network/ActionTaskService.lua) | Explicit time tasks, owner locks and cancellation tombstones. Mutators must be synchronous and side-effect-free. |
| [ClientStateStore](Network/ClientStateStore.lua) | Atomic snapshot replacement; authorized session transitions are separate from snapshot messages. |
| [Command](Network/Command.lua) | Command value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [CommandGateway](Network/CommandGateway.lua) | Accept only server-authenticated participant IDs; register handlers explicitly. |
| [CommandLedger](Network/CommandLedger.lua) | Session scoped deduplication. Keep records for the full epoch; no unsafe eviction. |
| [NetworkBridge](Network/NetworkBridge.lua) | Transport contract only. Encoding, authentication and RPC bindings must be explicitly supplied. |
| [SessionSnapshot](Network/SessionSnapshot.lua) | SessionSnapshot value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [SnapshotService](Network/SnapshotService.lua) | Fail-closed recipient projection; never broadcasts the authoritative root containing target answers. |
| [StateStore](Network/StateStore.lua) | Copy-on-write root state. Single synchronous writer; failed mutations never publish partial state. |

### Player

| 클래스 | 책임 |
|---|---|
| [ActionPolicy](Player/ActionPolicy.lua) | General actions are shared; mission preparation/execution are role-specific. Deny unknown actions. |
| [CarryItem](Player/CarryItem.lua) | CarryItem value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [InteractionSelector](Player/InteractionSelector.lua) | Deterministic candidate ranking from already-observed local candidates; never grants authority. |
| [InventoryService](Player/InventoryService.lua) | Atomic transfer of one logical item and both participant slots. |
| [Participant](Player/Participant.lua) | Participant value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [PingService](Player/PingService.lua) | Five non-authoritative signals. Transport must preserve recipient visibility rules. |
| [PlayerInputController](Player/PlayerInputController.lua) | Command construction only. Touch bindings and hold validation are separate adapters. |

### Cooking

| 클래스 | 책임 |
|---|---|
| [CookingService](Cooking/CookingService.lua) | Recipe-specific task rules must define consumption and cancellation before registration. |
| [CookingStation](Cooking/CookingStation.lua) | CookingStation value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [DiningTable](Cooking/DiningTable.lua) | DiningTable value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [FoodItem](Cooking/FoodItem.lua) | FoodItem value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [Order](Cooking/Order.lua) | Order value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [OrderScheduler](Cooking/OrderScheduler.lua) | Stage_01 six scheduled orders, active cap two, no patience timer while deferred. |
| [ServingService](Cooking/ServingService.lua) | Normal service only; mission food is explicitly excluded. |

### Mission

| 클래스 | 책임 |
|---|---|
| [FoodMissionRule](Mission/FoodMissionRule.lua) | C2 uses the same item and attempt for distinct P1 preparation and P2 execution. |
| [IMissionRule](Mission/IMissionRule.lua) | Fail-closed interface. Concrete rules override all needed methods. |
| [MissionConditionReader](Mission/MissionConditionReader.lua) | Detached read-only condition projection for mission rules. |
| [MissionDirector](Mission/MissionDirector.lua) | Coordinates C2 execution and cleanup. Outcome changes are committed together. |
| [MissionInstance](Mission/MissionInstance.lua) | MissionInstance value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [SyncMissionRule](Mission/SyncMissionRule.lua) | C3 extension remains gated until timing, compensation and retry policy are approved. |
| [TargetIntelService](Mission/TargetIntelService.lua) | Observation records are separate from hidden target identity and dangerous execution. |

### AI

| 클래스 | 책임 |
|---|---|
| [CustomerBehavior](AI/CustomerBehavior.lua) | Customer or Target state-transition foundation; navigation, timers and autonomous decisions are not bound. |
| [GuardBehavior](AI/GuardBehavior.lua) | Guard state-transition foundation; navigation, timers and autonomous decisions are not bound. |
| [InspectorBehavior](AI/InspectorBehavior.lua) | Inspector state-transition foundation; navigation, timers and autonomous decisions are not bound. |
| [NpcAgent](AI/NpcAgent.lua) | NpcAgent value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [PerceptionService](AI/PerceptionService.lua) | Sensing boundary; recognition is explicitly requested after content-specific filtering. |
| [TargetBehavior](AI/TargetBehavior.lua) | Target state-transition foundation; navigation, timers and autonomous decisions are not bound. |
| [WorldAdapter](AI/WorldAdapter.lua) | Explicit platform boundary. Missing callbacks fail closed; no guessed Unity APIs. |

### Evidence

| 클래스 | 책임 |
|---|---|
| [CleanupService](Evidence/CleanupService.lua) | Shared P1/P2 cleanup with start and completion revalidation. |
| [EvidenceInstance](Evidence/EvidenceInstance.lua) | EvidenceInstance value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [EvidenceService](Evidence/EvidenceService.lua) | Logical evidence registry. Existence never raises suspicion automatically. |
| [InspectionDirector](Evidence/InspectionDirector.lua) | Pure inspection eligibility and probability conversion. Spawning and scheduling remain explicit. |
| [SuspicionService](Evidence/SuspicionService.lua) | Applies explicit recognized-event deltas once. Cleanup does not erase earlier suspicion. |
| [WitnessService](Evidence/WitnessService.lua) | Deduplicates recognized NPC/event pairs for the session; stores facts after successful visibility checks. |

### Data

| 클래스 | 책임 |
|---|---|
| [AIProfile](Data/AIProfile.lua) | AIProfile value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [BalanceData](Data/BalanceData.lua) | BalanceData value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [CustomerProfile](Data/CustomerProfile.lua) | CustomerProfile value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [EvidenceData](Data/EvidenceData.lua) | EvidenceData value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [InspectionData](Data/InspectionData.lua) | InspectionData value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [MissionData](Data/MissionData.lua) | MissionData value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [MobileUXData](Data/MobileUXData.lua) | MobileUXData value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [PerformanceProfile](Data/PerformanceProfile.lua) | PerformanceProfile value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [RecipeData](Data/RecipeData.lua) | RecipeData value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [ScoreData](Data/ScoreData.lua) | ScoreData value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [StageData](Data/StageData.lua) | StageData value factory. Returned records have no engine identity; caller must validate content-specific rules. |
| [TargetProfile](Data/TargetProfile.lua) | TargetProfile value factory. Returned records have no engine identity; caller must validate content-specific rules. |

### Presentation

| 클래스 | 책임 |
|---|---|
| [AppLifecycleBridge](Presentation/AppLifecycleBridge.lua) | Release input before notifying the server. Local focus alone cannot resume gameplay. |
| [CameraController](Presentation/CameraController.lua) | Camera behavior delegates to verified creator-facing camera APIs. |
| [ClientPresenter](Presentation/ClientPresenter.lua) | Builds display models only from authorized client state. |
| [FeedbackPresenter](Presentation/FeedbackPresenter.lua) | Deduplicates presentation event IDs; snapshot application must not replay events. |
| [HudView](Presentation/HudView.lua) | View adapter owns actual UI Component references and lifecycle. |

### Tests

| 클래스 | 책임 |
|---|---|
| [FrameworkTests](Tests/FrameworkTests.lua) | Uses fake adapters and isolated registries. Does not verify Unity, RPC or mobile runtime behavior. |

