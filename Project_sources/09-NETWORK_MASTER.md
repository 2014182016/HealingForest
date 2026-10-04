# Network Master Reference
Version: 1.0  
Last Checked: 2026-10-03 (KST)  
Status: PARTIALLY_VERIFIED / 공식 웹 본문 확인, 에디터 실행 테스트 미수행


## 실행 역할

[검증됨] ServerScriptObject는 서버, ClientScriptObject는 각 클라이언트에서 lifecycle을 실행한다. `sg.IsServer`·`sg.IsClient`는 현재 context 판별이며 실행 객체의 역할을 바꾸지 않는다. 일반 Lua 인스턴스 변수는 공유 상태가 아니다. [S07,S25,S26]

## 확인된 통신 계약

| 송신 receiver | 호출 형식 | 수신 마커 | 결과 |
|---|---|---|---|
| ClientScriptObject | CallServer(target, functionName, ...) | __SERVER_CALL__ | 직접 반환·callback 없음 |
| ClientScriptObject | RequestServer(target, functionName, callback, ...) | __SERVER_REQUEST__ | 호출 완료 bool; 게임 결과 아님 |
| ServerScriptObject | CallClients(target, functionName, ...) | __CLIENT_CALL__ | 클라이언트별 완료 확인 없음 |
| ServerScriptObject | CallOwner(target, playerId, functionName, ...) | __CLIENT_CALL__ | 지정 사용자 전달; 소유권 설정 아님 |

모두 실제 ScriptObject 참조를 receiver로 `:` 호출한다. Client→Server target은 ServerScriptObject, Server→Client target은 ClientScriptObject다. LuaScript asset을 target으로 넣지 않는다. 네트워크 인자는 선언 타입과 순서를 맞추며 최대 8개다. 수신 마커는 바로 다음 함수 하나에 적용된다. [S08,S30-S33]

ServerScriptObject의 자기 서버 함수 호출에는 target 인자가 없으므로 위 Client 송신 형태와 섞지 않는다. ClientScriptObject의 CallClients/CallOwner도 서버 실행 전용 형태가 있으며, 클래스 이름으로 실행 권한을 판단하지 않는다. [S25,S26]

## Editor 필수 설정

- 월드 영역에 ServerScriptObject와 ClientScriptObject를 준비한다.
- 상대 실행 객체를 typed Expose 참조로 연결한다.
- 원격 대상 자신과 모든 상위 계층의 유효 NetworkMode가 Networked인지 확인한다.
- 같은 실행의 살아 있는 대상, 연결된 Client, 준비된 네트워크 경로가 필요하다.
- UI 영역 네트워크 토글은 비활성화되므로 원격 수신 객체를 UI에 배치하는 설계를 기본으로 삼지 않는다. [S08]

## 호출자와 게임 판정

[검증됨] 서버 수신 함수 안의 `this.callerPlayer`·`this.callerId`는 인증된 호출자 context다. 유효 기간은 해당 호출 실행 중이다. Client가 보내는 ID나 pointerId를 인증된 신원으로 사용하지 않는다. 지연 작업에서 caller 필드를 다시 읽지 않는다. [S07,S33]

[프로젝트 결정] 요리·집기·인계·서빙·증거 정리는 서버에서 행동별 권한, 현재 상태, 거리, 페이즈, 중복 요청을 검사한다. 일반 행동 공유와 임무 전용 행동, 최종 성공·실패·기술적 중단은 [10-GAMEPLAY_CONTRACT.md](10-GAMEPLAY_CONTRACT.md)를 따른다. 지속 작업은 시작과 완료에 조건을 재검사한다. 호출 인증과 행동 권한은 별도로 검사한다. 게임 결과는 별도 __CLIENT_CALL__ 응답으로 전달한다.

## RequestServer 주의

[검증됨] callback은 직접 반환값이 아니며 게임 함수의 임의 반환 데이터를 받는 통로도 아니다. 조기 실패는 호출이 돌아오기 전 callback을 실행할 수 있다. 요청자 ScriptObject가 파괴되면 callback 없이 정리될 수 있다. pending 상태는 요청 전에 준비하고 파괴 때 정리한다. [S31]

## 상태 동기화

[프로젝트 결정] 전송·명령 ID·epoch·자원 버전·snapshot 적용·취소·완료 재검사는 [11-STATE_COMMAND_CONTRACT.md](11-STATE_COMMAND_CONTRACT.md)를 따른다. 초기 진행 상태는 전체 snapshot을 기준으로 하며, 이름이 유사한 플랫폼 API의 존재를 가정하지 않는다.

| 대상 | 확인 결과 | 프로젝트 규칙 |
|---|---|---|
| 일반 Lua 변수 | 자동 공유 아님 | 서버 상태와 Client 표시 분리 |
| Expose Variable | 설정 저장과 지원되는 서버 변경 동기화 구분 | 변수 타입별 계약 추가 확인 |
| WorldEntity.SyncTransform() | 서버 전용, 준비된 모듈 갱신 요청 | 호출 반환을 수신 완료로 보지 않음 |
| TMP_Text.text | 해당 컴포넌트 값 갱신; 전파는 소유 경로에 따름 | HUD는 Client에서 확정 상태 반영 |
| Network Call 이력 | 늦은 참가자 상태 복원 아님 | 현재 상태 요청·snapshot 응답 설계 |

[검증됨] SyncTransform은 모듈이 없으면 중단할 수 있고, 모듈 전체 갱신으로 다른 변경이 포함될 수 있다. 위치만의 독립 패킷이나 성공 bool을 보장하지 않는다. [S29]

Ownership 전체 규칙, 사용자 상태 동기화 타입별 지원 범위, Spawn/Destroy·Animation 상세 전파는 [미확인].

## 필수 2인 테스트

모바일 2대의 접속·권한 유지·앱 중단·재입장 지원은 실제 네트워크 구현 초기 단계에서 확인한다. 지금은 미수행이며 지원 여부도 미확인이다. 상세 중복·취소·복원 검증 사례는 [11번 계약](11-STATE_COMMAND_CONTRACT.md)을 따른다.

[프로젝트 결정] 정상 인계, 동시 집기, 일반 행동 공유, 임무의 잘못된 역할 요청, 중복 서빙, 검열관 대상 거부, 위험 실행 오대상 실패, 요청 중 종료, 늦은 참가, 재접속 복원, 300초 경계 및 중복 최종 결과를 각각 검사한다. 서버 로그와 두 Client의 실제 상태를 비교한다. 실제 실행 테스트는 미수행이다.

## 공식 근거

- [S07 — 서버와 클라이언트 나누기](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/07-server-and-client)
- [S08 — 서버-클라이언트 통신 구조](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/08-network-calls)
- [S25 — ServerScriptObject](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ServerScriptObject)
- [S26 — ClientScriptObject](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ClientScriptObject)
- [S29 — WorldEntity.SyncTransform](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/WorldEntity/Method/SyncTransform)
- [S30 — ClientScriptObject.CallServer](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ClientScriptObject/Method/CallServer)
- [S31 — ClientScriptObject.RequestServer](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ClientScriptObject/Method/RequestServer)
- [S32 — ServerScriptObject.CallClients](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ServerScriptObject/Method/CallClients)
- [S33 — ServerScriptObject.CallOwner](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ServerScriptObject/Method/CallOwner)
- [S40 — TMP_Text.text](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/TMP_Text/Property/text)
