# Player Master Reference
Version: 1.0  
Last Checked: 2026-10-03 (KST)  
Status: PARTIALLY_VERIFIED / 공식 웹 본문 확인, 에디터 실행 테스트 미수행


## 사용자와 캐릭터 구분

[검증됨] Player는 Room의 연결·소유 context이며 Entity 계열이다. Character는 월드 표현으로 생성·재생성될 수 있다. Player 자체에 Transform·SetActive·SetParent 등 GameEntity 공간 기능을 적용하지 않는다. [S22]

## 획득 경로

`this.serviceApi.playerService`를 실행 함수 안에서 얻는다. Client의 localPlayer는 준비 전 nil일 수 있다. Server의 요청자는 localPlayer 대신 callerPlayer/callerId로 식별한다. [S18,S07]

| 멤버 | 확인된 의미 | 주의 |
|---|---|---|
| localPlayer | 현재 Client의 Player | 할당 전 nil 가능 |
| GetPlayers | 새 Player 참조 배열 | 배열 순서를 P1/P2 역할로 사용하지 않음 |
| GetPlayer | 접속 ID로 조회 | userId·배열 인덱스와 구분 |
| GetPlayerCount | 등록된 Player 수 | 보이는 Character 수와 다름 |
| OnPlayerJoin / OnPlayerReady / OnPlayerLeave | 참가·준비·퇴장 통지 | 기존 상태와 이후 알림 분리 |

GetPlayers/GetPlayer 개별 호출 인자·이벤트 상세 인자 계약은 추가 확인 후 코드화한다. GetPlayerCount() 호출은 공식 예제에서 확인했다.

## Player 속성

| 속성 | 타입·접근 | 의미 |
|---|---|---|
| id | integer, 읽기 전용 | 현재 Room connection ID |
| userId | int64, 읽기 전용 | 사용자 식별 번호 |
| nickname | string, 읽기 전용 | 표시 이름 |
| isLocalPlayer | boolean, 읽기 전용 | 해당 Client의 Player 여부 |
| character | Character 또는 nil, 읽기 전용 | 현재 월드 표현 |
| inventory | Inventory 또는 nil, 읽기 전용 | 아이템 관리 참조 |
| customProperties | 컨테이너 또는 nil, 읽기 전용 | 커스텀 속성 컨테이너; 쓰기 방식 별도 확인 |
| savePlayerSpawnPoint | PlayerSpawnPoint 또는 nil, 읽기/쓰기 | 서버에서 저장 지점 지정 |

startPlayerSpawnPoint·lastPlayerSpawnPoint는 읽기 전용 참조다. 지점 참조의 존재만으로 실제 Spawn 성공을 판단하지 않는다. [S22]

## 생성과 이벤트

[검증됨] SpawnCharacter·RespawnCharacter는 서버 생성·재생성 멤버다. OnCharacterCreated·OnCharacterDestroying은 구독 대상이며 직접 발행하지 않는다. 정확한 Spawn 인자와 이벤트 인자는 개별 문서 확인 전 보류한다.

리스폰 후 현재 player.character를 다시 읽는다. Player나 PlayerService를 직접 만들어 사용자 수를 늘리지 않는다. 아이템 지급은 Player 임의 메서드가 아니라 Inventory API 조사 대상으로 둔다.

## 프로젝트 결정

- 역할은 서버가 확정한 별도 데이터로 관리한다. 일반 행동 공유와 C2 전용 행동은 [10-GAMEPLAY_CONTRACT.md](10-GAMEPLAY_CONTRACT.md)를 따른다. 한 판 동안 역할 교체·타인 대체는 허용하지 않는다.
- Player.id를 현재 연결 판정에 사용하고 영구 저장 식별자는 별도 검토한다.
- 이탈 시 진행 중 입력·작업을 정리하되 아이템은 서버 권한 snapshot의 소지권을 유지한다. 로컬 삭제·재생성으로 복구하지 않는다.
- 재입장 시 인증된 원래 사용자의 역할을 복원한다. 권한 상태 유지 불가·복구 예산 초과는 무패널티 기술적 중단으로 처리한다. 인증·복구 API 지원은 별도 확인한다.

## 남은 근거 및 테스트

Character 이동·Teleport·Animation 상세, Inventory의 음식 표현 적합성, 사용자 커스텀 속성의 타입별 Sync는 [미확인]. 2명 입장, 지연 Character 생성, 리스폰, 이탈/재입장, 서버 요청자와 Client 전달 ID 불일치를 검사한다.

## 공식 근거

- [S18 — PlayerService](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Service/PlayerService)
- [S22 — Player](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/Player)
- [S07 — 서버와 클라이언트 나누기](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/07-server-and-client)
