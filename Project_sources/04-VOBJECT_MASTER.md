# VObject / 기능성 객체 Master Reference
Version: 1.0  
Last Checked: 2026-10-03 (KST)  
Status: PARTIALLY_VERIFIED / 공식 웹 본문 확인, 에디터 실행 테스트 미수행


## 범위

[검증됨] 이번 조사에서는 InteractPrompt의 실제 객체 타입·생성 메뉴·설정·API를 확인했다. 이를 공식 VObject 전체 목록의 완성으로 보지 않는다. VObject 분류와 Entity 타입의 관계를 임의로 통합하지 않는다.

## InteractPrompt

- 상태: [검증됨], 에디터 실행 테스트 미수행.
- 역할: 월드 대상의 근처에서 입력 안내를 제공하는 Client 객체.
- 생성: WorldObject 선택 → Command Bar → Home → Create → World → InteractPrompt.
- Lua 참조: __EX_VARIABLE__.interactPrompt()로 Inspector에 Scene 인스턴스 연결.
- 기반: WorldEntity 계열 SystemUIProvider.
- 화면 안내: TargetTracker 기반 UI를 별도로 생성·관리.

### Editor 설정

| 설정 | 확인된 의미 | 최초 기능 확인용 예시 |
|---|---|---|
| UI Type | System 또는 Custom | System |
| Custom UI Preset | TargetTracker 타입 필요 | 기본 확인에서는 사용하지 않음 |
| Interact Range | 로컬 Character 거리 | 5 |
| Occlusion Mask | 가림 레이어, 0은 검사 제외 | 0; 벽 판정 검증과 구분 |
| Global Exclusive | 단독 표시 후보 | false |
| Input Action / Binding | Project Input에 실제 등록된 항목 | Interaction / Interaction Button 존재 확인 |
| Prompt Text / Action Text | 대상·행동 문구 | 조리대 / 조리 시작 [프로젝트 예시] |
| Hold Time | 기본 UI의 입력 유지 시간 | 0.5초 |
| Anchor Height / Screen Offset | 월드 높이 / 화면 오프셋 | 레이아웃에 맞춰 설정 |

위 숫자는 공식 기능 확인 예시이며 최종 게임 밸런스가 아니다. [S37]

### API와 제한

[검증됨] promptText·actionText·inputActionName·inputBindingName·holdTime·globalExclusive는 Lua에서 읽기 전용이다. Inspector 문구를 runtime Property 대입으로 변경하는 코드를 만들지 않는다. [S21]

EnablePrompt()/DisablePrompt()는 표시 후보 상태를 제어한다. Interact() 직접 호출은 기본 UI의 Hold Time을 기다리지 않는다. 기본 UI 유지 완료는 게임의 권한 검사나 서버 조리 시간 검증을 대신하지 않는다.

OnInteracted는 Client 이벤트이며 인자 없음. OnUIShown/OnUIHidden은 UI 참조를 전달하고 같은 UI를 재사용할 수 있다. UI 숨김이 먼저 일어나고 OnInteracted가 뒤따를 수 있으므로, 숨김을 임무 완료로 사용하지 않는다. [S27]

### 프로젝트 적용

[프로젝트 결정] 조리대·인계대·손님 테이블·증거 지점에 적용을 먼저 검토한다. OnInteracted → Client 요청 → Server 역할·거리·상태 검사 → 확정 결과 통지 순서로 연결한다.

동일 Action의 여러 프롬프트는 중재되어 모두 동시에 선택되지 않을 수 있다. InteractPromptService.globalMaxCount는 안내 패널 최대치이며 NPC 수·버튼 수·상호작용 권한을 바꾸지 않는다. [S19]

## 나머지 조사 후보

| 필요한 기능 | 실제 문서에서 발견한 관련 타입 | 아직 필요한 근거 |
|---|---|---|
| 음식 운반 | Inventory, Item, MountPoint | 인계·소지 구현과 Sync |
| 손님 표현 | Character, GenericFigure, HumanoidFigure | 생성·이동·AI·Animation |
| 위치 안내 | TargetTracker | 생성·설정·표시 계약 |
| 사용자 시작 | PlayerSpawnPoint | 생성·Respawn 상세 |

이 표는 발견한 타입을 탐색 대상으로 제시한다. VObject 명칭이나 필요한 게임 기능의 지원을 확인한 표가 아니다. 공식 템플릿 구현은 [미확인].

## 공식 근거

- [S21 — InteractPrompt API](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/InteractPrompt)
- [S27 — InteractPrompt.OnInteracted](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/InteractPrompt/Event/OnInteracted)
- [S37 — InteractPrompt 생성·설정](https://developers-zammysmith.onstove.com/ko/01-editor/03-creator-elements/03-entity-reference/17-interact-prompt)
- [S19 — InteractPromptService](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Service/InteractPromptService)
