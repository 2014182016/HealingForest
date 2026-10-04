# ZAMMYSMITH Limitations & Unknowns
Version: 1.0  
Last Checked: 2026-10-03 (KST)  
Status: PARTIALLY_VERIFIED / 공식 웹 본문 확인, 에디터 실행 테스트 미수행


## 증거 상태 규칙

‘공식 본문에 있다’, ‘실제 에디터에서 성공했다’, ‘지원하지 않는다고 명시됐다’, ‘아직 조사하지 않았다’를 각각 구분한다. [검증됨]은 문서 확인이며 실행 성공 보증이 아니다. 공식 페이지 자체에 AI 도움·오류 가능성 안내가 있으므로 실패하거나 근거가 충돌하면 재현과 최신 개별 계약을 조사한다.

## 기존 미확인 항목 중 해소된 범위

| 항목 | 현재 확인 | 남은 범위 |
|---|---|---|
| Rigidbody·Transform 노출 | sg 창작자용 Component 문서 존재 | 전체 멤버를 Unity와 동일시 금지 |
| 현재 ScriptObject | this.scriptObject | 일반 GameObject로 해석 금지 |
| Service | this.serviceApi의 공개 Service 접근 | 모든 Service 생성·권한 일반화 금지 |
| Server/Client | 두 ScriptObject 역할·sg.IsServer/IsClient | ownership 전체·타입별 Sync |
| 통신 | CallServer, RequestServer, CallClients, CallOwner | 사용자 게임 상태 복원 설계 |
| 로컬 Event | sg.Event.new, listener 연결·해제 | 시스템 Event 임의 발행 금지 |
| Component 조회 | GetComponentByType의 bool·결과 반환 | 임의 엔진 Component 조회 금지 |

## 확인한 제한

- Player는 GameEntity 공간 객체가 아니다. Player에 activeSelf·parent·SetActive·SetLocalActive·SetParent를 적용하지 않는다. [S22]
- Component·Transform·Button·Player를 Lua 생성자 호출로 직접 만드는 예제를 추측하지 않는다. [S10,S11,S14,S22]
- GetComponentByType에 문자열 타입 이름을 넘기지 않는다. 단일 변수로 받으면 Component가 아니라 bool이다. [S36]
- RequestServer의 callback은 게임 결과가 아니다. 즉시 실패 또는 요청자 파괴 후 callback 없음도 고려한다. [S31]
- SyncTransform은 서버 전용이며 수신 완료 확인이 아니다. [S29]
- AudioSource의 time·spatialBlend·PlayScheduled는 이 공개 목록에서 확인되지 않았으므로 사용하지 않는다. [S16]
- InteractPrompt의 설정 속성은 읽기 전용이고 직접 Interact는 Hold Time 대기를 생략할 수 있다. [S21]
- Log는 Editor 전용 확인 경로다. 운영 서버 로그 기능으로 설명하지 않는다. [S02,S09]

## 공식 문서가 알리는 테스트 제약

[검증됨] 서버/클라이언트 안내는 한국어 UI의 서버 모드 선택값 처리로 테스트가 시작되지 않을 수 있다고 설명한다. 이번 에디터에서 직접 재현한 사실이 아니다. 현재 에디터 버전과 Test Play 최신 안내를 확인한 뒤 원인을 구분한다. 검증하지 않은 우회 방법을 제시하지 않는다. [S07,S08]

## 여전히 미확인

지원 Lua 버전, 허용 표준 라이브러리, MonoBehaviour 직접 사용, 일반 Unity C# 호출 범위, 공식 VObject 전체 목록, DataStore 상세, 저장 수명·한도, 음식 운반·NPC AI의 확정 구현, 오브젝트 생성/제거의 전체 Sync, Component별 정확한 실행 제한, 프로젝트 성능·동시 접속 한도.

관련 타입 이름이 보인다는 것만으로 내용이 확인되지는 않는다. 미확인 API는 완성 코드에 넣지 않는다.

## 공식 근거

- [S02 — 스크립트 만들고 붙이기](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/02-create-and-attach)
- [S07 — 서버와 클라이언트 나누기](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/07-server-and-client)
- [S08 — 서버-클라이언트 통신 구조](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/08-network-calls)
- [S09 — 디버깅 기본](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/09-debugging)
- [S10 — Component 공통 타입](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/Component)
- [S11 — Transform](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/Transform)
- [S14 — Button](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/Button)
- [S16 — AudioSource](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/AudioSource)
- [S21 — InteractPrompt API](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/InteractPrompt)
- [S22 — Player](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/Player)
- [S29 — WorldEntity.SyncTransform](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/WorldEntity/Method/SyncTransform)
- [S31 — ClientScriptObject.RequestServer](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ClientScriptObject/Method/RequestServer)
- [S36 — WorldObject.GetComponentByType](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/WorldObject/Method/GetComponentByType)
