# 재료 들고 가기 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 재료를 보관함(`Depot`)에서 1개씩 손에 들고 조리대에 넣어야 조리를 시작할 수 있게 바꾸고, 레시피를 종류별 1개·1인분으로 바꾼다.

**Architecture:** 서버 세션(`CRCampingSession`)이 손 재료(`p.carry`)와 조리대 적재(`station.loaded`)를 소유하고 조리 시작 시 적재분을 소모한다. 클라이언트는 보관함 창과 조리 준비 창에 새 명령을 보낸다. 서버 부트스트랩이 `p.carry`에 맞춰 손 모델을 `Righthand`에 붙인다.

**Tech Stack:** ZammySmith Lua GameFramework (Server/Client ScriptObject), 격리 테스트 `output/tools/luarun`.

**Spec:** `docs/superpowers/specs/2026-11-08-ingredient-carry-design.md`

## Global Constraints

- Lua 수정은 `zammy-lua-scripting` 절차(해시 가드 patch, read-back, `lua.check_syntax`). 파일은 CRLF 유지.
- 레시피: 생선구이 `{Fish=1,Herb=1}` yield 1, 수프 `{Clam=1}` yield 1, 차 `{Herb=1}` yield 1.
- 손에는 재료 1개 또는 요리 1개 중 하나만.
- 재료 운반·적재·회수는 `Closed` 제외 모든 시간대, 조리 시작은 `Business`만.
- 보존 법칙: `bin + Σcarry + Σloaded + stats.used(누적)`이 운반 명령 전후로 같다.

## 설계 문서 대비 구현 결정

- 손 재료는 `FoodItem`이 아니라 참가자 필드 `p.carry = "Fish"|"Clam"|"Herb"|nil`로 둔다(아이템 수명 관리 불필요, 저장에 그대로 실림). 손 칸 점유 판정은 `p.slots[1] or p.carry`.
- 조리대 적재는 `station.loaded = {Fish=0..1, Clam=0..1, Herb=0..1}`, 회수 순서용 `station.loadOrder = {재료,...}`.

## Review Focus

- 재료를 든 채 채집 노드·식탁·그릴 사용 → 거절(`HANDS_BUSY`), 재료 보존. (Task 2 테스트)
- 조리 중인 조리대에 재료 넣기 → `STATION_BUSY`, 재료는 손에 남음. (Task 2)
- 옛 저장(상자 1~3 재고, 씻는 중인 조개3 냄비) 복원 → 재료 손실 없음, 냄비 3그릇 완성. (Task 3)
- 영업 마감·참가자 이탈 시 손 재료 → `bin` 복귀. (Task 3)
- 조리대에 재료만 있고 주문 없음 → `NO_UNASSIGNED_ORDER`, 적재 유지. (Task 2)

---

### Task 1: 레시피와 수량 규칙

**Files:** Modify `Scripts/Restaurant/CRCookingRules.lua:66-74`, `CRCampingSession.lua` (`soupDone`, `teaDone`, StartCooking 작업 생성), Test `Tests/Gameplay/CRCampingTests.lua`

- [ ] 실패 테스트 `"one clam makes one bowl and one herb makes one cup"`: 수프 조리 후 `w.portions==1`, 차 완성 후 `w.portions==1`.
- [ ] `recipes.ClamSoup.needs={Clam=1},yield=1`, `HerbTea.yield=1`, `tea.cups=1`. 새 작업 생성 시 `food.yield=cfg.recipes[recipe].yield`. `soupDone`: `w.portions=w.yield or 3`; `teaDone`: `w.portions=w.yield or 2`, 통계도 같은 값.
- [ ] 기존 테스트의 `{Clam=3}` 등록·3그릇 기대값을 새 규칙으로 갱신, 스위트 통과.

### Task 2: 보관함 꺼내기·되돌리기와 조리대 적재

**Files:** Modify `CRCampingSession.lua` (`use`, `api.Command`, `canPay`/`pay` 대체, 개장 재고 계산), Test `CRCampingTests.lua`

**Interfaces (Produces):**
- 명령 `TakeIngredient {target="Depot", item=재료}` → `bin[item]-1`, `p.carry=item`. 오류: `CLOSED_PERIOD`, `HANDS_BUSY`, `MATERIALS_MISSING`, `OUT_OF_RANGE`.
- `Use Depot` + `p.carry` → `bin[carry]+1`, `p.carry=nil` (요리 임시 보관 분기보다 먼저).
- `Use Prep|Soup|Kettle` + `p.carry` → 적재. 오류: `WRONG_INGREDIENT`(그 조리대 레시피 needs에 없음), `INGREDIENT_LOADED`, `STATION_BUSY`(작업 있음), `CLOSED_PERIOD`. 시간대 검사(`BUSINESS_REQUIRED`)보다 먼저 처리.
- 명령 `UnloadIngredient {target=조리대}` → `loadOrder` 마지막 재료를 손으로. 오류: `HANDS_BUSY`, `NOTHING_LOADED`.
- `local function stock(s)` → `{Fish,Clam,Herb}` = bin + carry 합 + loaded 합. 개장 손님 수·폐기 시 재조리 가능 판정에 사용.
- StartCooking: `canPay` 대신 `loaded`가 레시피 needs를 채웠는지(`MATERIALS_MISSING`), 시작 시 `loaded`/`loadOrder` 비우고 `stats.used` 증가. `bin`은 불변.

- [ ] 실패 테스트들: 꺼내기→적재→시작 성공 경로, 보관함만 있고 적재 없으면 `MATERIALS_MISSING`, 잘못된 조리대 `WRONG_INGREDIENT`, 두 번째 재료 `HANDS_BUSY`, Prepare 시간대 적재 성공·시작 거절, 회수, 주문 없음 시 적재 유지, 보존 법칙.
- [ ] 구현.
- [ ] 테스트 하네스 `cookFish`/`cookSoup`/차 헬퍼가 꺼내기·적재를 거치도록 갱신(`carry(item,station)` 헬퍼), 전체 스위트 통과.

### Task 3: 상자 폐지, 마감·이탈·복원

**Files:** Modify `CRCookingRules.lua:60`(`boxes={}`, movable에서 Box 제거), `CRCampingSession.lua` (Business→Closed, Leave, Restore), `CRGameplayServer.lua:47-53`(Box 키 제거), Test `CRCampingTests.lua`, `CRPersistenceTests.lua`

- [ ] 실패 테스트: 마감 시 carry→bin, Leave 시 carry→bin, carry·loaded 저장 왕복 보존, 상자 재고가 든 옛 저장 복원 시 bin 합계 보존·Box 스테이션 제거, 씻는 중 옛 냄비(`yield` 없음) 복원 후 3그릇.
- [ ] 구현: 복원 시 `Box*` 스테이션 제거(재고는 이미 bin 합), `loaded`/`carry` 정규화.
- [ ] 상자 관련 기존 테스트는 새 규칙에 맞게 바꾸거나 제거, 두 스위트 통과.

### Task 4: 클라이언트 창과 문구

**Files:** Modify `CRGameplayClient.lua`

- [ ] 보관함(빈손): 기존 `Inventory` 모달 재사용. 재료 3종 수량 + 각 재료 "들기" 버튼(`TakeIngredient`), 가방 재료 있으면 "가방 재료 넣기"(기존 Use Depot), 보관 요리 있으면 "보관한 음식 집기".
- [ ] 재료를 든 채: 행동 버튼 문구 — 보관함 "재료 되돌리기", 맞는 조리대 "○○ 넣기", 그 외 기존.
- [ ] 조리 준비 창(`Materials`): 조리대 `loaded` 기준으로 모인/부족 재료 표시, "재료 회수" 버튼(`UnloadIngredient`), 부족하면 시작 버튼 비활성.
- [ ] HUD 운반 표시와 `CR_CarryBadge`에 재료 아이콘, 새 오류 코드 한국어 문구, 메뉴판 "조개 3" 문구 수정.
- [ ] `luac -p`(로컬 변수 200개 제한 확인)와 `lua.check_syntax` 통과.

### Task 5: 손 모델과 Scene

**Files:** Scene `KawaiiIsland_v3.unity`(MCP), Modify `CRGameplayServer.lua`

- [ ] `CR_Box1~3` 비활성화.
- [ ] `CR_Camp/CR_Held` 아래 `CR_HeldFish`(Fish_Mackerel), `CR_HeldHerb`(AssetBox Grass BroadLeaf S 가져오기), `CR_HeldClam`(Egg_Half_A) 배치, 기본 숨김.
- [ ] 서버: 상태 커밋 후 소유자 `p.carry`가 바뀌면 `character:GetMountPoint("Righthand")` 확인 → `AttachToMountPoint`/`DetachFromMountPoint`, 비활성 처리. 실패는 로그만.
- [ ] 플레이 검증: 들기→모델 표시, 넣기→숨김. 결과(성공/미확인)를 기록.

### Task 6: 문서

- [ ] `12-CAMPING_RESTAURANT_DESIGN.md` 재료 운반·레시피 갱신, `13-ZAMMYSMITH_RESOURCE_USAGE.md`(AttachToMountPoint, Fish Mackerel, Grass BroadLeaf S; Egg_Half_A는 외부 에셋으로 구분), `20-ZAMMYSMITH_IMPROVEMENT_REQUESTS.md`(조개 모델 부재).
