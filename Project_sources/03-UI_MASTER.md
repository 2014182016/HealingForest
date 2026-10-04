# UI Master Reference
Version: 1.0  
Last Checked: 2026-10-03 (KST)  
Status: PARTIALLY_VERIFIED / 공식 웹 본문 확인, 에디터 실행 테스트 미수행


## 기본 규칙

[검증됨] 화면 텍스트는 Editor에서 만든 TextMeshProUGUI Component를 연결해 사용한다. UI 객체와 Component는 별개이며 화면 배치는 RectTransform을 조사한다. [S15,S40]

| 기능 | 확인된 접근 | 실행·동기화 |
|---|---|---|
| 텍스트 참조 | __EX_VARIABLE__.component.text() | Inspector에 실제 Component 연결 |
| 문구 | label.text, string 읽기/쓰기 | 로컬 값 변경; 소유 경로에 따른 전파 |
| 색 | TMP_Text.color, Color 읽기/쓰기 | 개별 Color 생성·범위 추가 확인 |
| 버튼 참조 | __EX_VARIABLE__.component.button() | 실제 Button Component 연결 |
| 활성 입력 | button.interactable | boolean 읽기/쓰기 |
| 클릭 | button.onClick | Client 이벤트, 인자 없음 |

문구를 빈 문자열로 바꾸는 것은 객체 제거가 아니다. 제거된 UI 참조를 계속 사용하면 invalid 오류가 날 수 있다. 텍스트 값이 맞아도 폰트·색·표시 상태를 별도 검사한다. [S40]

## 버튼 연결

[검증됨] onClick의 AddListener/RemoveListener에는 동일 함수 참조를 사용한다. 시스템 Event를 교체하거나 강제 발행하지 않는다. 클릭은 Server 승인이나 패널 닫기 자체가 아니다. [S34]

공식 실습의 Btn_Close 원본은 저장된 클릭 동작이 비어 있어 이름만으로 닫히지 않는다. Interactable, Image Raycast Target, 다른 UI의 가림, 화면 포커스를 확인한다. 별도 EventSystem이 반드시 필요하다고 추측하여 추가하지 않는다. [S14]

## 요리암살 HUD 설계

다음은 [프로젝트 결정]이며 플랫폼 기본 UI 이름이 아니다.

| HUD | P1 | P2 | 갱신 근거 |
|---|---|---|---|
| 주문·지령 | 조리 및 준비 조건 | 타겟 및 서빙 조건 | 서버 확정 지령 |
| 음식 상태 | 조리·준비 진행 | 소지·서빙 상태 | 서버 확정 상태 |
| 협동 완료 | 준비 기여·공유 수습 여부 | 인수·실행 기여·공유 수습 여부 | 서버 확정 실행/수습/임무 상태 |
| 페이즈·경계도 | 공통 표시 | 공통 표시 | 서버 진행 |
| 요청 결과 | 해당 행동의 실패 이유 | 해당 행동의 실패 이유 | CallOwner 결과 통지 |

역할별 버튼과 결과 표시는 [10-GAMEPLAY_CONTRACT.md](10-GAMEPLAY_CONTRACT.md)를 따른다. 실행 성공·수습 완료·최종 성공을 구분하고, 기술적 중단을 게임 실패로 표시하지 않는다. 일반 조리·서빙·정리는 양쪽에 제공한다.

원격 수신용 ClientScriptObject는 Networked 월드 경로에 준비하고 실제 UI는 Client에서 갱신한다. 지속 상태는 현재 snapshot으로 복원하며 과거 호출 이력에 의존하지 않는다. [S08,S32]

## 미확인 범위

Canvas 생성 전체 흐름, Panel Show/Hide, Slider.value·Image.fillAmount 상세, UI Layout·Safe Area·해상도 대응, WorldCanvas·ScreenCanvas 설정은 개별 근거 확보 후 코드화한다. Component 목차에 이름이 있다는 것만으로 Unity API의 전체 멤버를 사용하지 않는다.

## 테스트

문구 표시, 버튼 1회/연타, 비활성 입력, 가림, 이벤트 중복 등록, UI 제거 후 호출, 2인 서로 다른 역할 안내, 재입장 상태 복원을 확인한다. 현재는 문서 검증만 수행했다.

## 공식 근거

- [S14 — Button](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/Button)
- [S15 — TMP_Text](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/TMP_Text)
- [S34 — Button.onClick](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/Button/Event/onClick)
- [S40 — TMP_Text.text](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/TMP_Text/Property/text)
- [S08 — 서버-클라이언트 통신 구조](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/08-network-calls)
- [S32 — ServerScriptObject.CallClients](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/ServerScriptObject/Method/CallClients)
