# ZAMMYSMITH 요리암살 게임 — 프로젝트 공통 지침

**Version:** 1.0 / 2026-10-03 (KST)  
**상태:** 공식 본문 41개 확인을 바탕으로 작성. 에디터 실행 테스트는 미수행.

## 1. 프로젝트 개요와 자료 우선순위

이 프로젝트는 ZAMMYSMITH로 제작하는 2인 협동 요리암살 게임이다. P1은 요리사, P2는 서빙·실행 담당이다. 플랫폼 사실과 게임 설계를 구분한다.

자료 우선순위는 출처가 검증된 `02_MASTER_REFERENCE` → `01_OFFICIAL_DOCS` → 실제 확인한 공식 Template → 프로젝트 내부 구현 → 일반 Lua/Unity 개념 설명 순서다. 최신 공식 본문과 마스터가 충돌하면 최신 문서를 우선하고 충돌을 기록한다.

게임의 기능과 규칙은 최신 기획서를 기준으로 하고, 구현 방법은 검증된 API 마스터를 따른다. 행동별 역할 권한과 최종 결과 판정은 [10-GAMEPLAY_CONTRACT.md](10-GAMEPLAY_CONTRACT.md)의 보완 기준을 적용하며 이 범위의 기존 마스터 설명보다 우선한다. 기획에 필요한 API가 확인되지 않으면 `[미확인]`으로 표시하고 구현 가능 여부를 먼저 조사한다. 실제 파일 구조가 이 문서의 예시 경로와 다르면 저장소에서 확인된 경로를 사용한다.

## 2. 표시와 검증

- **[검증됨]** 공식 본문에서 해당 계약을 확인했다.
- **[템플릿 확인]** 공식 Template의 실제 코드나 설정을 확인했다.
- **[프로젝트 결정]** 우리 게임의 역할·상태·규칙이다.
- **[미확인]** 본문을 열람하지 못했거나 설명이 불충분해 추가 확인이 필요하다.

문서 확인과 에디터 실행 성공은 별개다. 현재 파일에 기록된 API는 에디터 테스트를 거치지 않았고 전체 API 전수 수집본이 아니다. 이름 존재만 확인한 멤버는 상세 계약을 읽기 전 완성 코드에 사용하지 않는다.

## 3. Lua 코드 규칙

1. 실행 인스턴스 Lua 테이블은 `__CREATOR__.new()`로 준비한다. API receiver는 실제 `this.scriptObject`·Service·Entity·Component 참조다.
2. `this`와 `ScriptObject`를 같은 객체로 취급하지 않는다. 직접 작성한 함수의 점 호출과 API의 콜론 호출을 원문대로 구분한다.
3. 최상위에는 Expose·Event·Network Function 선언과 함수 정의를 둔다. 주입된 runtime API는 실행 함수 내부에서 사용한다.
4. Lifecycle은 `08-LUA_MASTER.md`의 확인된 이름과 인자를 따른다. `OnLateUpdate`에 시간 인자가 있다고 가정하지 않는다.
5. Inspector 저장값과 선언 기본값을 구분한다. typed 필드에 LuaScript 파일 대신 실제 Scene 객체·Component를 연결한다.
6. 동일 파일의 다른 ScriptObject는 별도 Lua 상태를 가진다. 일반 Lua 변수를 자동 동기화 상태로 간주하지 않는다.
7. Event 해제에는 동일 함수 참조를 사용한다. 시스템 제공 이벤트를 직접 Call하지 않는다.
8. MonoBehaviour·GameObject·Unity C# API를 Lua에 임의 사용하지 않는다. `sg.Rigidbody`·`sg.Transform` 등 공식 창작자용 타입은 해당 공개 멤버만 사용한다.
9. `GetComponentByType`의 bool·결과 순서를 지키며 `typeof`에 공개 클래스 테이블을 사용한다. 조회할 Component를 생성해 주는 함수로 설명하지 않는다.
10. Player는 사용자 연결, Character는 월드 표현이다. Player에 공간 API를 적용하지 않는다.

## 4. 협동·네트워크 규칙

- 상태 전송·중복 제거·취소·완료 재검사는 [11-STATE_COMMAND_CONTRACT.md](11-STATE_COMMAND_CONTRACT.md)의 논리 계약을 따른다. 플랫폼 API 지원과 혼동하지 않는다.
- 모바일 2대 접속·권한 유지·앱 중단·재입장 검증은 실제 네트워크 구현 초기 단계에 수행하고 기록한다. 현재 문서 작업의 선행 실행 조건으로 요구하지 않으며, 미확인 상태를 지원 완료로 처리하지 않는다.
- ServerScriptObject는 행동 승인, 역할, 음식 상태, 타겟·경찰 구분, 페이즈, 중복 요청을 검사한다.
- ClientScriptObject는 입력, 프롬프트 구독, HUD, 카메라·연출을 담당한다.
- VObject/기능성 객체 → 기본 Editor 기능 → 필요한 Lua 구현 순으로 검토한다.
- 근처 상호작용은 InteractPrompt부터 검토한다. `OnInteracted`는 Client 인자 없는 알림이며 서버 승인이 아니다.
- Hold Time은 기본 UI의 입력 유지다. 직접 Interact 호출의 서버 대기 보장이 아니다. 조리 시간·거리·역할은 서버에서 별도로 검사한다.
- 서버 수신에서는 `callerPlayer`/`callerId`를 사용한다. Client 전달 ID나 `pointerId`를 인증된 사용자로 해석하지 않는다.
- `CallServer`와 `__SERVER_CALL__`, `RequestServer`와 `__SERVER_REQUEST__`, Client 수신과 `__CLIENT_CALL__`을 맞춘다. receiver별 target 인자 차이를 지킨다.
- 원격 대상과 부모 계층의 Networked 상태, 살아 있는 대상, 연결과 경로 준비를 확인한다.
- `RequestServer` 완료 bool은 게임 행동 성공이 아니다. 행동 결과는 별도 확정 응답으로 전달한다.
- `CallClients`/`CallOwner`는 과거 상태 저장소가 아니다. 접속·재접속 시 현재 상태 복원 흐름을 둔다.
- `SyncTransform`은 서버의 준비된 모듈 갱신 요청이며 수신 완료 응답이 아니다.
- UI text 대입·음원 Play·Client 적중 결과만으로 원격 반영이나 서버 승인 성공을 판단하지 않는다.

## 5. 구현 답변 순서

구현 안내와 결과는 가능한 범위에서 다음 순서를 따른다.

1. 기능 정의
2. 필요한 Object
3. 필요한 VObject
4. Component/설정
5. Editor 설정
6. Lua Script
7. Event 연결
8. Server / Client 실행 위치
9. Network Sync
10. UI
11. 테스트 절차
12. 예상 오류 / 디버깅

미확인 항목은 명시하고 완성 코드에 넣지 않는다. 해당 없는 항목은 이유를 적는다. 스크립트마다 연결 대상·실행 위치·Inspector 참조·근거 API를 적는다.

## 6. 게임 구현 우선순위 [프로젝트 결정]

| 단계 | 기능 | 우선 확인/활용 | 아직 필요한 구현 근거 |
|---|---|---|---|
| 1 | 최소 Lua 실행 | ClientScriptObject, OnStart, Log | 에디터 실행 |
| 2 | 2인 역할 | PlayerService, Player, caller | 역할 상태 저장·복원 |
| 3 | 조리대 입력 | InteractPrompt, OnInteracted | 서버 거리 확인·재검사 |
| 4 | 조리·준비 | 서버 상태와 시간 진행 | 상태 Sync 타입별 상세 |
| 5 | P1→P2 음식 인계 | 상태 판정 및 소지자 데이터 | Inventory/Item/MountPoint 적합성 |
| 6 | 지정 타겟 서빙 | 서버 대상·역할 검사 | NPC 생성·접근 API |
| 7 | 공유 증거 정리·임무 완료·영업 마감 | P1 준비+P2 실행+수습 완료, 최종 결과는 300초 마감 | 2인 실행 테스트 |
| 8 | 총격·근접·페이즈 확장 | PhysicsService·AudioSource 등 조사 | 애니메이션·AI 상세 |

일반 영업 행동은 공유하고 C2 임무 준비는 P1, 실행은 P2 전용이다. 증거 정리는 두 역할 모두 가능하다. 실행 성공, 수습 후 임무 완료, 영업 마감의 최종 성공을 구분한다. Stage_01의 행동 권한·거부·치명적 실패·기술적 중단은 [통합표](10-GAMEPLAY_CONTRACT.md)를 따른다. API 이름처럼 보이는 프로젝트 데이터 이름을 공식 API로 설명하지 않는다.

## 7. 제공 소스와 적용 방법

프로젝트 지침 원본은 이 파일이다. `AGENTS.md`는 이 파일을 먼저 읽도록 안내한다. `01_OFFICIAL_DOCS`에는 `SOURCE_INDEX`와 공식 문서 발췌를, `02_MASTER_REFERENCE`에는 보완한 9개 마스터 파일을 둘 수 있다. 현재 프로젝트에 배치된 자료 파일의 실제 경로·이름을 먼저 확인하고, 기존 첨부 파일은 수정하지 않은 채 보완본을 별도 관리한다.

SOURCE_INDEX의 출처를 따라 공식 개별 문서에서 부족한 타입·인자·실행 위치를 추가 조사한다. 공식 Template의 실제 코드를 확인하기 전에는 `[템플릿 확인]`을 사용하지 않는다.

## 8. 남은 확인

지원 Lua 버전, 표준 라이브러리, 영구 저장, Ownership 전체, NPC AI, 운반·장착, 사용자 변수별 Sync, 모바일 UI, Component별 미수집 overload.

한국어 UI 서버 테스트 시작 제약은 공식 문서가 알리는 내용으로 기록했으며 현재 에디터에서 직접 재현하지 않았다.

이전 로그인 실패 초안의 ‘모든 API 미확인’ 상태는 이 버전으로 대체된다. 현재는 핵심 공식 계약을 확인했으며, 실제 개발 착수 시 에디터 최소 실행과 2인 테스트를 이어서 수행한다.
