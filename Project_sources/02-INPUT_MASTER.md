# Input Master Reference
Version: 1.0  
Last Checked: 2026-10-03 (KST)  
Status: PARTIALLY_VERIFIED / 공식 웹 본문 확인, 에디터 실행 테스트 미수행


## 획득과 역할

[검증됨] 입력 접근점은 `this.serviceApi.inputService`이며 Client 입력·활성 Scene 문맥을 사용한다. 장치 존재, Action Binding 설정, 실제 입력 수신을 구분한다. [S17]

| 항목 | 의미 | 접근 |
|---|---|---|
| KeyboardEnabled / MouseEnabled / TouchEnabled / GamepadEnabled | 장치 인식 | 읽기 전용 |
| isInputLock | 전역 입력 잠금 | 읽기/쓰기 |
| gate | InputLocks 참조 | 읽기 전용 |
| cursor | Cursor 참조 | 읽기 전용 |

Enabled 값을 대입해 장치를 켜지 않는다. InputLocks·Cursor의 상세 조작은 [미확인].

## Action Event

| Event | 확인된 목적 | 상세 계약 |
|---|---|---|
| OnButtonAction | Button Action Press/Release | 인자까지 확인 [S28] |
| OnActionPosition | 위치를 포함한 Press/Drag/Release | 개별 페이지 추가 확인 |
| OnClickedActionPosition | 클릭으로 인정된 Action | 개별 페이지 추가 확인 |

[검증됨] OnButtonAction 인자는 `(actionName, state, position, pointerId)` 순서다. 타입은 string, ButtonState, Vector2, integer다. keyboard 위치는 (0,0), pointerId는 -99이며 Mouse Button 1은 -1이다. pointerId는 Player ID가 아니다. [S28]

[검증됨] `sg.ButtonState.Press`, Release, Drag, Invalid 값은 각각 0,1,2,3이다. 누름 유지 중 매 프레임 Press를 다시 받는다고 가정하지 않는다. [S39]

## 설정과 구독

[검증됨] VEditor → Input Setting에서 Additional Action의 이름·Button 타입을 정하고 Button Binding을 추가한다. 공식 실습은 Keyboard E와 Mouse Button 1을 사용한다. Action 이름을 중복 생성하지 않고 현재 적용되는 입력 설정을 확인한다. [S28]

구독은 AddListener, 해제는 같은 함수 참조의 RemoveListener다. 여러 Binding에서 같은 Action 통지가 올 수 있으므로 한 번의 게임 행동으로 자동 합쳐진다고 가정하지 않는다. 잠금 도중 Release가 전달되지 않을 수 있어 유지 상태 정리 경로가 필요하다.

## 값 조회

GetActionVector2는 Vector2 Action 값을 읽는 멤버다. GetInputsInAction·GetInputKeysInAction·GetInputMousesInAction은 설정 조회이며 현재 누른 키 목록이 아니다. 이름의 존재는 확인했지만 세부 인자 계약은 추가 확인 후 코드화한다. [S17]

## 게임 적용

[프로젝트 결정] 조리대·서빙·증거 정리는 InteractPrompt를 먼저 사용한다. 이동·추가 조작에 직접 입력이 필요할 때 InputService를 사용한다. 기본 Action/Binding 이름은 실제 Project Input에 존재하는지 확인한다.

요리사/서버 역할 제한은 Client 입력 UI만으로 구현하지 않는다. 서버에서 호출자의 역할을 검사한다. UI와 월드 조작이 겹치면 입력 게이트와 Action 잠금을 조사하며 임의 Unity GetKey/GetMouseButton API를 사용하지 않는다.

## 테스트

Action 이름 오타, 잠금 상태, 범위 밖, E와 마우스 동시 입력, 중복 구독, Scene 비활성, 입력 중 종료를 검사한다. 모바일·Gamepad Binding 상세, Touch begin/move/end 직접 API는 [미확인].

## 공식 근거

- [S17 — InputService](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Service/InputService)
- [S28 — InputService.OnButtonAction](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Service/InputService/Event/OnButtonAction)
- [S39 — ButtonState](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Enum/ButtonState)
- [S21 — InteractPrompt API](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/InteractPrompt)
