# 힐링포레스트 (Healing Forest)

> 숲속 캠핑장에서 재료를 모으고, 요리하고, 서빙하는 **모바일 협동 캠핑식당 운영 게임**

ZAMMYSMITH 엔진으로 만들며, 스마일게이트 사내 창작 프로그램 **CCL(Creative Challengers League)** 참여작이다. 작지만 완성도 높은 플레이 경험을 목표로 한다.

> 이 문서는 통합 기획서 V4.0 초안([16-HEALING_FOREST_GDD_V4.md](Project_sources/16-HEALING_FOREST_GDD_V4.md))과 캠핑식당 기획(12번)을 기준으로 한다. 이전 README의 전투·무기·적 기반 설계와 요리암살(Stage_01) 설정은 폐기했다. 수치는 모두 플레이테스트 전의 가설이다.

## 게임 소개

플레이어는 자기 식당을 가지고, 낮에는 해변과 숲에서 재료를 채집하고, 밤에는 손님에게 요리를 내어 판다. 혼자서도 운영할 수 있고, 친구를 초대하면 한 식당을 함께 꾸려 갈 수 있다.

- **장르:** 협동 캠핑식당 운영 (채집 → 조리 → 서빙, 식당 성장)
- **플랫폼:** ZAMMYSMITH 기반 모바일 가로 화면, 터치 우선
- **톤:** 코지·힐링. 게임오버와 스테이지 실패가 없고, 하루는 반드시 끝난다.
- **아트:** 숲 캠핑 소품과 둥근 동물 캐릭터
- **하루 길이:** 1인 약 6~10분, 2인 약 8~12분 [가설]

## 하루의 흐름

```mermaid
flowchart LR
    A["☀️ 낮 파밍<br/>생선·조개·허브 채집"] --> B["📋 개점 준비<br/>메뉴·판매량·입고"]
    B --> C["🌙 밤 영업<br/>주문 → 조리 → 서빙"]
    C --> D["💰 마감·정산<br/>식당 매출 / 개인 보상"]
    D -.-> E["🔥 캠핑 휴식<br/>(선택)"]
    C -. "재료 부족" .-> F["🧺 보충 채집"]
    F -.-> C
```

| 단계 | 하는 일 |
|---|---|
| 낮 파밍 | 작살로 생선, 모래를 쓸어 조개, 잎을 탭해 허브를 채집하고 세션 가방(12칸)에 담는다 |
| 개점 준비 | 오늘의 메뉴와 판매량을 정하고 재료를 입고한다 |
| 밤 영업 | 주문을 받아 조리하고 서빙한다. 재료가 모자라면 보충 채집을 한다 |
| 마감·정산 | 식당 매출과 개인 보상을 따로 정산하고 저장한다 |
| 선택 휴식 | 모닥불 곁에서 쉰다. 체류 의무나 필수 보상은 없다 |

개인 패널을 열고 있어도 공동 시간과 가열은 계속 흐른다. 구이를 올려 두고 다른 일을 하는 것이 기본 압박이다.

## 핵심 콘텐츠

**채집** (재료당 2~3개 지점으로 나뉜다)

| 재료 | 조작 |
|---|---|
| 생선 | 조준 후 작살 찌르기. 움직이는 물고기를 맞혀야 한다 |
| 조개 | 기포 탭 → 길게 쓸어 모래 걷기 → 튀어나온 조개 탭 |
| 허브 | 성숙한 잎 탭 (어린잎은 "아직"만 표시) |

**조리** (조작 정확도가 품질로 이어진다)

| 메뉴 | 공정 |
|---|---|
| 허브 생선구이 | 손질(칼 놓기·배 스와이프·가시 탭) → 굽기(튕겨 뒤집기, 탄 음식은 낼 수 없음) |
| 조개탕 | 씻기 → 젓기(끓어오름 3회 대응) → 서빙할 때 한 그릇씩 뜨기 |

**손님** 기본 1인 3명·2인 6명. 테이블을 사면 늘어난다. 주문 후 120초 안에 서빙하지 못하면 손님이 대금 없이 떠난다. 팁은 품질에 따라 0/5/15/25%다.

## 협동과 소유권

```mermaid
flowchart TB
    subgraph R["주인의 식당 (한 식당을 함께 운영)"]
        H["주인<br/>식당 관리 권한"]
        V["방문자<br/>식당 관리 권한"]
        M["공동 재료함"]
        F["식당 자금"]
    end
    H -- "채집 재료 입고" --> M
    V -- "채집 재료 입고" --> M
    R -- "영업 매출" --> F
    V -- "협동 보상" --> W["방문자 개인 지갑"]
    H -- "개인 보상" --> W2["주인 개인 지갑"]
```

| 항목 | 규칙 |
|---|---|
| 혼자 운영 | 누구나 자기 식당 1개를 갖고 혼자 영업할 수 있다 |
| 함께 운영 | 방을 만든 **주인**의 식당 하나를 다 같이 운영한다. 방문자는 그동안 자기 식당을 열지 않는다 |
| 권한 | 주인·방문자는 식당 관리 권한이다. 요리·서빙 역할은 고정하지 않는다 |
| 매출 | 주인 식당 자금으로 들어간다 |
| 개인 보상 | 방문자는 개인 지갑에 협동 보상을 받는다. 혼자 영업해도 매일 참여 보상이 있다 |
| 재료 | 세션에서 캔 재료는 공동 재료함에 입고한다. 개인 재료는 본인이 기부한 수량만 쓴다 |
| 개인 집 | 개인 창고·꾸미기·휴식 공간 |

제외 범위: 비밀 임무·암살, 거래소, 자유 절단, 로컬 분할 화면, 2인 필수 시작, 광고·가챠·인앱결제. 4인 확장과 추가 메뉴는 후순위다.

## 현재 구현 상태 (2026-11-01 기준)

문서와 코드를 구분해서 적는다. 아래 "확인"은 에디터 단독 Play 기준이다.

| 영역 | 상태 |
|---|---|
| 1인 하루 루프 | 구현. 채집·조리·서빙·정산·저장을 에디터 Play에서 사용자가 확인 |
| 채집·조리 패널 | 굽기, 손질, 조개탕, 조개·허브 채집, 패널 전환 UX 구현 |
| 저장 | 식당(`cr_restaurant_v1`)과 개인 기록을 분리 저장. 생성·복원 확인 |
| 규칙 테스트 | 격리 Lua 테스트(`CRCampingTests`) 71건 통과 |
| 손님 대기 시간·영업 중 재생·참여 보상·개인 집 | 기획 확정, 일부 미구현 |
| 방문 협동(2인 접속) | **미구현·미검증** |
| 모바일 실기기, 앱 중단·재입장 | **미검증** |

기획이 확정된 범위와 코드 반영 범위는 다를 수 있다. 자세한 대조는 기획서 0.4.1을 본다.

## 기술 구조

- **엔진:** ZAMMYSMITH (Unity 기반 에디터, Lua 스크립트)
- **Scene:** `Assets/Vulcanus/MyAssets/HealingForest/Scenes/CampingRestaurant.unity`
- **자체 Lua:** `Assets/Vulcanus/MyAssets/HealingForest/Scripts/Restaurant/`의 `CR*.lua` (테스트는 `HealingForest/Tests/Gameplay/`)
  - `CRCookingRules`: 조리·채집 판정 규칙. 순수 로직이라 격리 테스트가 가능하다
  - `CRCampingSession`: 하루 진행, 재료, 주문, 작업 상태
  - `CRGameplayServer` / `CRGameplayClient`: 서버 검증과 입력·패널·HUD
  - `CRCampingTests`: 격리 테스트
- **서버 권한:** 획득, 입고, 조리, 서빙, 정산은 서버가 판정한다. 클라이언트는 입력과 표시만 한다.
- **저장:** 제공 DataStore 기능을 확장해 식당과 개인을 서로 다른 키로 저장한다.

```mermaid
flowchart LR
    subgraph C["클라이언트 (입력·표시)"]
        CL["CRGameplayClient<br/>입력 · 패널 · HUD"]
    end
    subgraph S["서버 (판정)"]
        SV["CRGameplayServer<br/>획득·입고·조리·서빙·정산 검증"]
        SE["CRCampingSession<br/>하루 진행 · 재료 · 주문"]
        RU["CRCookingRules<br/>조리·채집 판정 (순수 로직)"]
    end
    DS[("DataStore<br/>cr_restaurant_v1 / 개인 기록")]
    T["CRCampingTests<br/>격리 테스트"]
    CL -- "명령 (명령 ID)" --> SV
    SV -- "상태" --> CL
    SV --> SE
    SV --> RU
    SE --> DS
    T -. "검증" .-> RU
```

### 재미스미스(ZAMMYSMITH) 제공 기능 활용

InventoryManager, Data store Manager, Water Volume, 기본 UI·카메라·조이스틱, 공식 입력·UI·오디오 API, AssetBox 소품 등을 쓴다. 제공 원본과 직접 구현, 외부 에셋, 자체 생성 아트를 구분해 [13-ZAMMYSMITH_RESOURCE_USAGE.md](Project_sources/13-ZAMMYSMITH_RESOURCE_USAGE.md)에 기록한다.

## 문서 안내

| 문서 | 내용 |
|---|---|
| [00_PROJECT_RULES.md](Project_sources/00_PROJECT_RULES.md) | 프로젝트 공통 지침 |
| [16-HEALING_FOREST_GDD_V4.md](Project_sources/16-HEALING_FOREST_GDD_V4.md) | 통합 게임 기획서 V4.0 (최상위 기획) |
| [12-CAMPING_RESTAURANT_DESIGN.md](Project_sources/12-CAMPING_RESTAURANT_DESIGN.md) | 캠핑식당 개발 방향과 방문 협동 |
| [10-GAMEPLAY_CONTRACT.md](Project_sources/10-GAMEPLAY_CONTRACT.md) | 소유권·행동 권한·정산 계약 (충돌 시 우선) |
| [11-STATE_COMMAND_CONTRACT.md](Project_sources/11-STATE_COMMAND_CONTRACT.md) | 상태 전송·중복 제거·저장 계약 |
| [14-CAMPING_FOUNDATION.md](Project_sources/14-CAMPING_FOUNDATION.md) | 구현 기반과 Lua 구조 |
| [15-OWN_RESTAURANT_PERSISTENCE.md](Project_sources/15-OWN_RESTAURANT_PERSISTENCE.md) | 저장 연결과 검증 |
| [17-PLAY_FLOW_AND_CONTENT_PROPOSAL.md](Project_sources/17-PLAY_FLOW_AND_CONTENT_PROPOSAL.md) | 플레이 흐름·콘텐츠 제안 |
| [13-ZAMMYSMITH_RESOURCE_USAGE.md](Project_sources/13-ZAMMYSMITH_RESOURCE_USAGE.md) | 재미스미스 리소스 활용 기록 |
| [legacy-stage01/](Project_sources/legacy-stage01) | 이전 요리암살 구현 참고 자료 (현재 기획 아님) |

문서끼리 충돌하면 10·11번 계약, 최신 기획(12·16번) 순으로 따른다.

## 개발 원칙

1. **범위를 작게 유지한다.** 캠핑장·해변 각 1구역, 메뉴 2종으로 시작한다.
2. **빠르게 플레이한다.** 그래픽보다 손맛과 하루 루프 검증을 먼저 한다.
3. **서버가 판정한다.** 소유권·재료·정산은 서버 검증과 명령 ID 중복 제거를 따른다.
4. **제공 기능을 먼저 쓴다.** 새로 만들기 전에 ZAMMYSMITH 제공 기능의 재사용·조합을 검토하고 활용 기록을 남긴다.
5. **확인한 것과 못 한 것을 구분한다.** 문서 확인, 에디터 실행, 모바일 실기기, 2인 접속은 서로 다른 검증이다.

## 프로젝트 정보

| 항목 | 내용 |
|---|---|
| 개발 인원 | 2명 |
| 개발 기간 | 약 12주 (3개월) |
| 목표 | CCL 시연 가능한 모바일 빌드 |
| 개발 보조 | GPT·Claude 등 AI 도구를 기획, Lua 구현, 디버깅, QA, 문서화에 활용 |
