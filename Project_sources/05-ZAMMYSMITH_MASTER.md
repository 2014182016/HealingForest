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

## 캠핑식당 적용

게임 규칙과 권한은 [16번 기획서](16-HEALING_FOREST_GDD_V4.md), [12번 기획](12-CAMPING_RESTAURANT_DESIGN.md), [10번](10-GAMEPLAY_CONTRACT.md)·[11번](11-STATE_COMMAND_CONTRACT.md) 계약을 따른다. 일반적인 구현 경로는 다음과 같다.

1. WorldObject 조리대·채집 지점과 InteractPrompt를 Editor에 준비한다.
2. Client는 프롬프트 알림을 받아 실제 Networked ServerScriptObject에 요청한다.
3. Server는 caller·식당 권한·거리·영업 단계·음식 상태를 확인한다. 작업 역할은 고정하지 않는다.
4. ClientScriptObject는 확정 결과를 받아 HUD와 소리·시각 표현을 갱신한다.
5. 지연 참가자·재입장자는 현재 상태를 별도로 받아 복원한다.

캐릭터 접근·NPC 이동, 서버 기준 거리 조회, 상태 저장 타입은 추가 API 확인 전 구현 완료로 처리하지 않는다. 이전 요리암살 프로토타입 경로와 P1/P2 역할 규칙은 2026-11-01에 이 문서에서 제거했다(이전 내용은 git 기록에 있다).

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
