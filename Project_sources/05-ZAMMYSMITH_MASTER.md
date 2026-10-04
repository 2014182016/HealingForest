# ZAMMYSMITH Master Reference
Version: 1.0  
Last Checked: 2026-10-03 (KST)  
Status: PARTIALLY_VERIFIED / 공식 웹 본문 확인, 에디터 실행 테스트 미수행


## 검증 범위

2026-10-03 로그인 후 공식 Component 목차와 Lua·네트워크·입력·플레이어·상호작용·물리·UI 관련 본문 41개를 확인해 핵심 지침을 선별했다. 전체 API 전수 수집이나 에디터 실행 테스트는 아니다. 출처는 SOURCE_INDEX.md를 따른다.

기존 제품 소개의 Unity 기반·에셋·플랫폼 설명은 이번 핵심 API 조사에서 별도 재검증하지 않았다. 그 사실로 일반 Unity API 노출을 주장하지 않는다.

## 기본 개발 모델

[검증됨] LuaScript는 asset, ScriptObject는 실행 Entity, this는 Lua 테이블이다. ServerScriptObject와 ClientScriptObject는 각각 Server와 각 Client에서 실행한다. Component는 공개된 창작자용 참조이며 일반 엔진 컴포넌트와 같은 전체 표면을 갖는다고 가정하지 않는다. [S03,S07,S10]

| 마스터 | 답변 전 확인할 영역 |
|---|---|
| [08-LUA_MASTER.md](08-LUA_MASTER.md) | 스크립트 선언, lifecycle, Inspector, Event |
| [09-NETWORK_MASTER.md](09-NETWORK_MASTER.md) | 원격 호출, caller, Sync, 상태 복원 |
| [02-INPUT_MASTER.md](02-INPUT_MASTER.md) | Action, callback 인자, Binding·잠금 |
| [01-PLAYER_MASTER.md](01-PLAYER_MASTER.md) | Player/Character 구분, ID, 입퇴장 |
| [03-UI_MASTER.md](03-UI_MASTER.md) | typed Component, text, onClick |
| [04-VOBJECT_MASTER.md](04-VOBJECT_MASTER.md) | InteractPrompt 우선 활용, Editor 설정 |
| [06-API_MASTER_TEMPLATE.md](06-API_MASTER_TEMPLATE.md) | 코드 허용 범위·정확한 계약 |
| [07-LIMITATIONS.md](07-LIMITATIONS.md) | 명시 제한과 미확인·테스트 제약 |

## 요리암살 프로토타입의 구현 경로

아래는 [프로젝트 결정]이다. 행동 권한과 최종 결과는 [10-GAMEPLAY_CONTRACT.md](10-GAMEPLAY_CONTRACT.md)의 통합표를 따른다.

1. WorldObject 조리대와 InteractPrompt를 Editor에 준비한다.
2. Client는 프롬프트 알림을 받아 실제 Networked ServerScriptObject에 요청한다.
3. Server는 caller·행동별 권한·거리·페이즈·음식 상태를 확인한다. 일반 조리는 공유하고 임무 음식 준비 완료는 P1 전용이다.
4. P2 인수와 지정 타겟 서빙도 같은 판정 구조를 사용한다.
5. P2 실행 성공 후 필수 증거를 생성하고, P1 또는 P2의 수습 완료로 임무를 닫는다. 영업은 유지하며 최종 성공은 300초 마감에 별도로 판정한다.
6. ClientScriptObject는 확정 결과를 받아 HUD와 소리·시각 표현을 갱신한다.
7. 지연 참가자·재입장자는 현재 상태를 별도로 받아 복원한다.

음식 운반 방식, 캐릭터 접근·NPC 이동, 서버 기준 거리 조회, 상태 저장 타입은 추가 API 확인 전 구현 완료로 처리하지 않는다.

## 협동·페이즈 요구

- P1 요리사 / P2 서빙·실행 담당은 [프로젝트 결정].
- 일반 행동은 공유하되 같은 C2 임무의 P1 준비와 P2 실행 기여를 모두 요구한다. 정리는 공유한다.
- Stage_01은 기획서 부록 B의 영업·후보 관찰·C2 임무·수습 흐름과 검열 정책을 따른다. 별도 경찰·경호원은 추가하지 않는다.
- Stage_01 타겟은 총 손님 6명 중 1명이며 후보 정보는 2명이다. 이 값은 기획 기준이고 플랫폼 API의 기본값이 아니다.
- 총격·근접 방식은 기본 협동 서빙 흐름의 2인 검증 이후 확장한다.

## 답변 규칙

플랫폼 사실은 [검증됨], 공식 템플릿은 [템플릿 확인], 게임 설계는 [프로젝트 결정], 나머지는 [미확인]으로 표시한다. 공식 템플릿 내부 구현은 이번 조사에서 확인하지 않았다.

기능 정의 → Object → VObject → Component/설정 → Editor → Lua → Event → Server/Client → Network Sync → UI → 테스트 → 디버깅 순으로 답한다. 코드에는 연결 대상과 실제 실행 위치를 적는다.

## 공식 근거

- [S01 — Component 목차](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component)
- [S03 — ScriptObject 이해하기](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/03-script-object)
- [S07 — 서버와 클라이언트 나누기](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/07-server-and-client)
- [S10 — Component 공통 타입](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Component/Component)
- [S21 — InteractPrompt API](https://developers-zammysmith.onstove.com/ko/01-editor/06-api-reference/Entity/InteractPrompt)
- [S08 — 서버-클라이언트 통신 구조](https://developers-zammysmith.onstove.com/ko/01-editor/04-lua/08-network-calls)
