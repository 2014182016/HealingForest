# API Master 등록 표준
Version: 1.0  
Last Checked: 2026-10-03 (KST)  
Status: PARTIALLY_VERIFIED / 공식 웹 본문 확인, 에디터 실행 테스트 미수행


## 등록 원칙

API 존재, 정확한 문법, 실행 권한, 네트워크 동작, 실험 결과를 별도 항목으로 기록한다. 타입 목차의 이름만 확인했으면 ‘발견됨 / 상세 미확인’이다. 검증된 계약만 코드 허용 목록에 넣는다.

## 레코드

| 필드 | 필수 내용 |
|---|---|
| 공식 타입·멤버 | 대소문자와 receiver 포함 |
| 상태 | [검증됨] / [템플릿 확인] / [미확인] |
| 종류 | Type / Method / Property / Event / Enum |
| 검증 범위 | 존재 / 문법 / 실행 위치 / Sync / 실행 테스트 각각 |
| 획득 경로 | Service / typed Inspector / 타입 조회 등 |
| 문법 | 정확한 `.`·`:`·인자 순서 |
| 매개변수 | 타입, 필수, 기본값, 단위, 최대 개수 |
| 반환 | 순서, 타입, nil, 성공 판정 |
| Property | 읽기/쓰기, 범위, 유효 수명 |
| Event | 발생 조건, callback 인자, 구독·해제 |
| 실행 | Server / Client / Both / [미확인] |
| Network | 전파 조건, 모듈, 방향, 수신 확인 여부 |
| Editor | 메뉴, Component 구성, 참조 대상 |
| Source | 공식 URL·제목·절·확인일·문서 갱신 표시 |
| 테스트 | 미수행 / 성공 / 실패, 환경과 재현 |
| 프로젝트 사용 | 기능과 제한 |

## 상세 계약을 확인한 핵심 API

아래는 [검증됨] 문서 기준이며 에디터 테스트는 모두 미수행이다.

| receiver·멤버 | 계약 요약 | 근거 |
|---|---|---|
| ClientScriptObject:CallServer(target, functionName, ...) | Server 수신, __SERVER_CALL__, 최대 8인자, 반환 없음 | S30 |
| ClientScriptObject:RequestServer(target, functionName, callback, ...) | __SERVER_REQUEST__, 완료 bool, 게임 결과 아님 | S31 |
| ServerScriptObject:CallClients(target, functionName, ...) | __CLIENT_CALL__, Client 대상, 완료 응답 없음 | S32 |
| ServerScriptObject:CallOwner(target, playerId, functionName, ...) | __CLIENT_CALL__, 특정 사용자, 소유권 설정 아님 | S33 |
| WorldEntity:SyncTransform() | Server 전용 모듈 갱신, 반환 없음 | S29 |
| WorldObject:GetComponentByType(componentType) | typeof(공개 클래스), bool·Component/nil 반환, 자신만 조회 | S36 |
| InteractPrompt.OnInteracted | Client Event, 인자 없음, 같은 listener로 해제 | S27 |
| InputService.OnButtonAction | actionName, state, position, pointerId | S28 |
| Button.onClick | Client Event, 인자 없음 | S34 |
| TMP_Text.text | string 읽기/쓰기, 유효 대상 필요, 전파 조건 별도 | S40 |
| Transform.position | Vector3 읽기/쓰기, 월드 절대 위치 | S41 |
| AudioSource:Play() | 기본 clip 재생, 반환 없음; 반복 호출 주의 | S35 |
| PhysicsService:RaycastWithHit(ray, maxDistance, layerMask) | bool·hit 반환, 적중 bool 먼저 검사 | S38 |

## 조회·물리 주의

[검증됨] RaycastWithHit의 layerMask는 비트 마스크다. 기본은 -5, 모든 비트는 -1, 레이어 없음은 0이다. layerNames 형식도 있으며 빈 배열은 0으로 해석된다. 실패 시에도 hit 값이 있을 수 있으므로 nil 검사만으로 적중을 결정하지 않는다. [S38]

[검증됨] PhysicsService의 공식 예제는 `sg.Ray.New(direction, origin)` 순서를 사용한다. Unity식 생성 인자 순서로 바꾸지 않는다. Ray 타입 전체와 추가 overload는 별도 확인한다. [S20]

## 지침

테이블에 없는 메서드와 아직 세부 계약을 읽지 않은 후보는 바로 코드화하지 않는다. 마스터 문서의 출처 ID는 SOURCE_INDEX.md에 연결되며 필요하면 공식 개별 페이지를 다시 읽는다. 파일 경로나 식별자 이름을 게임 API처럼 사용하지 않는다.

## 공식 근거

- [S20 — PhysicsService](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Service/PhysicsService)
- [S27 — InteractPrompt.OnInteracted](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/InteractPrompt/Event/OnInteracted)
- [S28 — InputService.OnButtonAction](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Service/InputService/Event/OnButtonAction)
- [S29 — WorldEntity.SyncTransform](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/WorldEntity/Method/SyncTransform)
- [S30 — ClientScriptObject.CallServer](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ClientScriptObject/Method/CallServer)
- [S31 — ClientScriptObject.RequestServer](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ClientScriptObject/Method/RequestServer)
- [S32 — ServerScriptObject.CallClients](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ServerScriptObject/Method/CallClients)
- [S33 — ServerScriptObject.CallOwner](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ServerScriptObject/Method/CallOwner)
- [S34 — Button.onClick](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/Button/Event/onClick)
- [S35 — AudioSource.Play](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/AudioSource/Method/Play)
- [S36 — WorldObject.GetComponentByType](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/WorldObject/Method/GetComponentByType)
- [S38 — PhysicsService.RaycastWithHit](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Service/PhysicsService/Method/RaycastWithHit)
- [S40 — TMP_Text.text](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/TMP_Text/Property/text)
- [S41 — Transform.position](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/Transform/Property/position)
