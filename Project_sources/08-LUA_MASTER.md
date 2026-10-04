# Lua Master Reference
Version: 1.0  
Last Checked: 2026-10-03 (KST)  
Status: PARTIALLY_VERIFIED / 공식 웹 본문 확인, 에디터 실행 테스트 미수행


## 1. 코드 생성 기준

[검증됨] 실행용 Lua 테이블은 `__CREATOR__.new()`로 준비한다. 직접 작성한 함수와 값은 `this`, 실제 ScriptObject API는 `this.scriptObject`, Service 접근은 `this.serviceApi`로 구분한다. [S02,S03]

- 최상위: Expose Variable·Event·Network Function 선언과 함수 정의.
- 실행 함수 내부: 주입된 ScriptObject/Service 사용, 실제 runtime 작업.
- `this.ShowMessage()`와 `this.scriptObject:Log(...)`의 호출 문법을 섞지 않는다.
- 같은 파일을 여러 ScriptObject에 연결해도 Lua 인스턴스 상태는 각각 별개다.
- ScriptObject는 GameEntity가 아니므로 이동할 대상 참조를 별도 연결한다.
- 지원 Lua 버전·표준 라이브러리 전체 범위는 [미확인].

## 2. Editor 연결

[검증됨] WorldObject를 선택해 공개 생성 메뉴에서 ClientScriptObject를 만든다. Inspector의 LuaScript 필드가 비어 있을 때 Create를 사용하거나 기존 LuaScript asset을 연결한다. 기존 연결이 있으면 Create로 생성한 새 파일이 자동으로 그 연결을 대체하지 않는다. [S02]

Palette의 파일만으로 실행되지 않는다. 연결된 파일과 Scene을 저장한 뒤 Editor Console에서 시작 로그를 확인한다. 실제 게임 규칙용 인스턴스는 ServerScriptObject, 화면·입력용 인스턴스는 ClientScriptObject를 사용한다. [S07]

## 3. Lifecycle

아래는 공식 문서의 예약 함수다. 실행은 연결된 ScriptObject의 역할에 따른다. 다른 ScriptObject 사이의 시작 순서는 보장된 것으로 가정하지 않는다. [S04,S07]

| 함수 | 인자 | 배치할 작업 |
|---|---|---|
| OnAwake() | 없음 | 초기 동작 |
| OnStart() | 없음 | 참조 준비, 초기화, 구독 |
| OnEnable() / OnDisable() | 없음 | 활성 수명 관리 |
| OnUpdate(deltaTime) | 프레임 간격 | 시간 누적, 일반 반복 |
| OnLateUpdate() | 없음 | 후반 갱신; deltaTime을 기대하지 않음 |
| OnFixedUpdate(fixedDeltaTime) | 고정 갱신 간격 | 고정 갱신 작업 |
| OnApplicationFocus(focus) | 포커스 여부 | 포커스 변화 대응 |
| OnApplicationPause(pause) | 일시정지 여부 | 일시정지 대응 |
| OnDestroy() | 없음 | 외부에 남은 구독 정리 |

Trigger/Collision 함수의 이름은 공식 목록에서 확인했지만 상세 인자·물리 구성은 별도 검증 전 사용을 보류한다. OnDestroy에서 이미 중단된 비동기 작업의 완료를 기다리지 않는다.

## 4. Inspector 선언

[검증됨] `__EX_VARIABLE__` 빌더는 설정 필드 선언이며 runtime 객체 생성자가 아니다. 저장된 인스턴스 설정은 코드의 기본값과 구분한다. Inspector 노출은 모든 Lua 변수의 자동 동기화를 뜻하지 않는다. [S05]

| 목적 | 확인된 빌더 |
|---|---|
| 기본 값 | int, long, float, double, bool, string |
| 좌표·색·목록 | vector2, vector3, vector4, color, hdrColor, gradient, hdrGradient, list |
| 실행 객체 | script(), serverScript(), clientScript() |
| 월드·사용자 | worldEntity(), gameEntity(), player(), character(), interactPrompt() |
| UI Component | component.button(), component.text(), component.image(), component.slider() |
| 공간·물리 | component.transform(), component.collider(), component.boxCollider(), component.rigidbody() |
| 연출 | component.animation(), component.animator(), component.audioSource(), component.particleSystem() |
| 자산 | asset.audioClip(), asset.animationClip(), asset.sprite(), asset.texture(), asset.material() |

옵션은 `:group(...)`, `:tooltip(...)`, `:default(...)`, `:private()`, `:lua()`가 문서에 있다. 모든 빌더의 기본 인자·세부 타입을 동일하게 가정하지 않는다. 위 표는 필요한 선언의 선별 목록이지 전체 목록이 아니다.

## 5. Event와 시간

[검증됨] `sg.Event.new(...)`에 `sg.Type` 토큰을 선언 순서대로 전달한다. 인자 없는 Event도 가능하며 인자 있는 Event는 1~9개다. 직접 선언한 로컬 Event는 AddListener/Call/RemoveListener로 연결하며, 시스템 제공 Event에는 임의 발행을 적용하지 않는다. 해제에는 등록했던 동일 함수 참조를 사용한다. [S06]

[프로젝트 결정] 조리 시간은 서버의 진행 상태로 관리하고 클라이언트는 표시를 담당한다. OnUpdate 시간 누적은 기준을 넘긴 프레임에 반응하며 정확한 오디오 스케줄러가 아니다. Timer/Coroutine 상세 API는 [미확인].

## 6. 최소 문법 확인용 코드

연결 대상: ClientScriptObject. Editor Console 확인용. 네트워크 공유 상태 없음. 아래는 확인한 문법으로 작성한 프로젝트 예제이며 에디터 실행 테스트는 미수행이다.

```lua
local this = __CREATOR__.new()
function this.OnStart()
    this.scriptObject:Log("Cooking prototype ready")
end
```

## 7. 디버깅

[검증됨] Log는 Editor 확인용이며 배포 Player·zone server 운영 로그를 대신하지 않는다. 시작 로그 없음 → 연결 파일 → 문법/분석 오류 → 정확한 예약 함수명 → 실행 역할 순으로 점검한다. 입력·통신 오류를 파일 연결 문제와 분리한다. [S09]

[프로젝트 결정] 검증 로그는 요청 접수·조건 실패·상태 확정 경계에 둔다. 매 프레임 전체 상태 출력은 피한다.

## 공식 근거

- [S02 — 스크립트 만들고 붙이기](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/02-create-and-attach)
- [S03 — ScriptObject 이해하기](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/03-script-object)
- [S04 — ScriptObject 라이프사이클](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/04-lifecycle)
- [S05 — 변수와 Inspector 노출](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/05-inspector-variables)
- [S06 — 이벤트로 동작시키기](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/06-events)
- [S07 — 서버와 클라이언트 나누기](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/07-server-and-client)
- [S09 — 디버깅 기본](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/09-debugging)
