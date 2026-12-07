# 이웃 정착 — 프로토타입 구현 계획 (계획 1 / 2)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 브라우저 프로토타입 `output/prototype/camp3d_game.html`에 이웃 정착 시스템(여행자 카드, 집터 칸, 구역 잠금, 시설 효과 이전, 이웃 수첩 화면, 8/8 엔딩)을 넣어 사용자가 처음부터 끝까지 플레이해 볼 수 있게 한다.

**Architecture:** 프로토타입은 한 파일의 전역 상태 `S`와 전역 함수로 돈다. 이웃 규칙은 새 데이터 `NB`·`PLOTS`와 상태 `S.nb`, 그리고 `nb*` 함수 묶음으로 한 곳에 모은다. 기존 코드는 효과 판정(`has('well')` 등 8곳)을 `on()`으로, 나무 베기와 손님 생성·서빙·다음 날을 `nb*` 호출 한 줄씩으로만 고친다.

**Tech Stack:** 한 파일 HTML + 클래식 JS(빌드 없음), Three.js 화면. 검증은 브라우저에 `output/prototype/nb_check.js`를 주입해 `nbCheck()`를 돌린다(`v2bot_measure.js`와 같은 방식).

**Spec:** `docs/superpowers/specs/2026-12-06-neighbor-settlement-design.md` — 실행자는 이 문서를 먼저 읽는다. 화면은 8절과 캔버스 시안을 따른다.

**이 계획의 범위:** 설계 문서 13절의 1~2단계와 6단계의 프로토타입 판. 재미스미스 이식(`FMRules`·`FMServer`·`FMClient`·모델, 13절 3~5단계)은 **계획 2**로, 사용자가 프로토타입을 확인한 뒤에 쓴다(이 프로젝트의 기존 진행 방식: 프로토타입 먼저 → "옮겨줘").

## Global Constraints

- 고치는 파일은 `output/prototype/camp3d_game.html`과 새 파일 `output/prototype/nb_check.js`, 문서 두 개(12번·설계 문서)뿐이다. `Assets/` 아래는 건드리지 않는다.
- 수치는 설계 문서의 [가설] 값을 그대로 쓴다: 접시 수 5·4·3·6·4·4·5·5(순서: 수달·토끼·곰·너구리·부엉이·고양이·여우·다람쥐), 집 값 나무 6·돌 4·150 G, 일터 8종 값은 지금의 절반(반올림), 일터 8종의 `rep` 조건 제거.
- 이웃 순서는 고정: `otter, rabbit, bear, raccoon, owl, cat, fox, squirrel`.
- 엔딩 전(`!S.ext`) 잠금 규칙, 별·평점·메뉴·가이드 단계 수, 효과 수치는 바꾸지 않는다.
- 여행자는 떠나지 않는다. 대사 창을 새로 만들지 않는다. 알림은 기존 `say()` 한 줄을 쓴다.
- 화면 기준(설계 8.1): 누르는 곳 44px 이상, 글자 13px 이상(844×390 기준), 상태는 색 + 글자로 같이, 확인 창은 정착에만.
- Multi(`GM==='multi'`)에서는 방 주인만 정착할 수 있다. 친구 쪽에서는 정착 버튼을 보이지 않는다.
- 프로토타입 실행: 미리보기 설정 `camp3d-test`(`http://localhost:8766/camp3d_game.html`). 파일을 고친 뒤에는 새로 고친다.
- 커밋은 사용자가 요청했을 때만 한다(이 저장소의 약속). 각 태스크의 커밋 단계는 요청이 있을 때 `main`에 바로 한다.
- 구현이 끝나면 `project_sources/12-CAMPING_RESTAURANT_DESIGN.md`에 절을 추가해 무엇을 넣었고 무엇을 확인했는지 적는다(태스크 9).

## Review Focus

1. **이웃 상태가 없는 옛 저장본**(`localStorage` `hf_v2_save`, 방 저장 `hf_room_*`)을 불러와도 오류 없이 돌고, 일터가 서 있던 이웃은 자동 입주해 효과가 유지된다 → 태스크 7.
2. **입주 뒤 일터를 치우거나 옮기는 중**에는 효과가 꺼지고, 다시 놓으면 켜진다. 오류가 나지 않는다 → 태스크 4.
3. **이웃 집은 치울 수 없다.** 옮기기는 같은 구역 안에서만 된다 → 태스크 3.
4. **구역에 속하지 않는 나무와 엔딩 전에 이미 없는 나무**는 구역 잠금의 영향을 받지 않는다 → 태스크 2.
5. **텐트 칸이 2개일 때 두 여행자가 같은 요리**를 좋아하면(수달·너구리 = 생선구이, 토끼·여우 = 당근구이) 한 접시가 두 카드에 모두 1칸씩 찬다. 본인에게 낸 2칸은 그 여행자 카드에만 붙는다 → 태스크 3.

---

## File Structure

| 파일 | 맡는 일 |
|---|---|
| `output/prototype/camp3d_game.html` | 게임 전체. 이웃 코드는 `// ---- neighbours ----` 표시 아래 한 블록으로 모아 `has`(431행 근처) 바로 뒤에 둔다. 화면 코드는 `openSheet`(1491행 근처) 뒤에 `// ---- neighbour book ----` 블록으로 둔다 |
| `output/prototype/nb_check.js` | 브라우저에 주입하는 검사. `window.nbCheck()`가 실패 목록(문자열 배열)을 돌려준다. 빈 배열이면 통과 |

검사 주입 방법(모든 태스크 공통, 미리보기 탭의 `javascript_tool`에서):

```js
await new Promise((ok, no) => { const s = document.createElement('script'); s.src = 'nb_check.js?' + Date.now(); s.onload = ok; s.onerror = no; document.head.appendChild(s) }); nbCheck()
```

검사는 `S`를 바꿨다가 되돌리지만 3D 화면이 붙잡고 있는 건물·나무까지 되돌리지는 않는다. **검사를 돌린 탭에서는 이어서 플레이하지 말고 새로 고친다.**

`nb_check.js`의 뼈대(태스크 1에서 만들고, 이후 태스크는 `T('이름', () => {...})`를 덧붙인다):

```js
window.nbCheck = function () {
  const fail = [], T = (name, f) => { const keep = JSON.stringify(S); try { f() } catch (e) { fail.push(name + ': ' + e.message) } Object.assign(S, JSON.parse(keep)) };
  const eq = (a, b, m) => { if (JSON.stringify(a) !== JSON.stringify(b)) throw new Error((m || '') + ' got ' + JSON.stringify(a) + ' want ' + JSON.stringify(b)) };
  const ext = () => { S.ext = true; S.ended = true; S.star = 5; S.open = false };   // 확장판 낮 상태
  // T(...) 들
  return fail;
};
```

---

### Task 1: 이웃 데이터와 상태

**Files:**
- Modify: `output/prototype/camp3d_game.html` (`has` 정의 뒤에 이웃 블록 추가, 새 게임 상태를 만드는 곳과 `nextDay`)
- Create: `output/prototype/nb_check.js`

**Interfaces:**
- Produces:
  - `NB_ORDER: string[]` — 위 고정 순서.
  - `NB: {[id]: {name, job, dish, need, work, land, first?}}` — `dish`는 `RECIPES`의 키. 생선구이 `fish`, 당근구이 `carrot`, 버섯꼬치 `skewer`, 버섯 솥밥 `rice`(코드에서 실제 키를 확인해 맞춘다). `work`는 `BLD` 키: 수달 `dryrack`, 토끼 `well`, 곰 `smithy`, 너구리 `dock`, 부엉이 `lighthouse`, 고양이 `oven`, 여우 `stage`, 다람쥐 `sign`. `land`는 `'water'|'flower'|'hill'|'wood'`. 수달만 `first: {tables: 2}`.
  - `S.nb = {stay: [{id, dish: number}], home: {[plotId]: {id, built: boolean}}, nextI: number, done: boolean}` — 새 게임에서 `{stay: [], home: {}, nextI: 0, done: false}`.
  - `nbInit()` — `S.nb`가 없으면 위 초기값을 넣는다(옛 저장본용, 태스크 7이 넓힌다).
  - `nbSlots(): number` — 텐트 칸 수. `has('tent') ? 2 : 1`.
  - `nbArrive(): boolean` — `S.nb.stay.length < nbSlots()`이고 `nextI < 8`이면 다음 이웃을 `stay`에 넣고 `nextI++`, `say(이름 + '이(가) 텐트에 묵으러 왔어요')`. 넣었으면 `true`.

- [ ] **Step 1: `nb_check.js`를 뼈대와 다음 검사로 만든다**

```js
T('data', () => {
  eq(NB_ORDER, ['otter', 'rabbit', 'bear', 'raccoon', 'owl', 'cat', 'fox', 'squirrel']);
  eq(NB_ORDER.map(i => NB[i].need), [5, 4, 3, 6, 4, 4, 5, 5]);
  eq(NB_ORDER.map(i => NB[i].work), ['dryrack', 'well', 'smithy', 'dock', 'lighthouse', 'oven', 'stage', 'sign']);
  NB_ORDER.forEach(i => { if (!RECIPES[NB[i].dish]) throw new Error('no recipe ' + i); if (!BLD[NB[i].work]) throw new Error('no bld ' + i) });
});
T('arrive', () => {
  ext(); S.nb = { stay: [], home: {}, nextI: 1, done: false }; S.placed = S.placed.filter(p => p.type !== 'tent');
  eq(nbArrive(), true); eq(S.nb.stay, [{ id: 'rabbit', dish: 0 }]); eq(S.nb.nextI, 2);
  eq(nbArrive(), false, 'one slot');
  S.placed.push({ id: 9001, type: 'tent', x: 0, y: 0 }); eq(nbArrive(), true); eq(S.nb.stay.length, 2);
  S.nb.stay = []; S.nb.nextI = 8; eq(nbArrive(), false, 'none left');
});
```

- [ ] **Step 2: 미리보기를 새로 고치고 검사를 주입해 실패를 확인한다**

기대: `["data: NB_ORDER is not defined", "arrive: ..."]`

- [ ] **Step 3: 이웃 블록에 `NB_ORDER`, `NB`, `nbInit`, `nbSlots`, `nbArrive`를 넣는다**

새 게임 상태를 만드는 곳(`startNew`가 `S`를 채우는 곳을 찾아)에서 `nbInit()`을 부른다. `nextDay()` 끝에서 `S.ext`일 때 `nbArrive()`를 부른다.

- [ ] **Step 4: 검사를 다시 돌린다**

기대: `[]`

- [ ] **Step 5: 커밋(요청이 있을 때)**

```bash
git add output/prototype/camp3d_game.html output/prototype/nb_check.js
git commit -m "프로토타입: 이웃 데이터·상태·여행자 도착"
```

---

### Task 2: 집터 칸과 구역 잠금

**Files:**
- Modify: `output/prototype/camp3d_game.html` (이웃 블록, 숲 나무를 만드는 곳, `clearAt` 1481행 근처)
- Modify: `output/prototype/nb_check.js`

**Interfaces:**
- Consumes: `S.nb.home`(태스크 1).
- Produces:
  - `PLOTS: [{id: 1..8, land, x0, y0, x1, y1}]` — 땅 좌표의 네모 8개. 지형별 2개. 좌표는 실행자가 숲 나무 분포를 보고 정한다(설계 14절). 조건: 네모끼리 겹치지 않는다. 숲 안쪽 나무의 대부분이 어느 한 칸에 든다. 캠핑장 안과 가장자리 나무는 어느 칸에도 들지 않는다. 물가 칸은 해변 쪽, 언덕 칸은 높은 쪽에 둔다.
  - `plotAt(x, y): number|null` — 그 점이 든 칸의 `id`.
  - 숲 나무 객체마다 `o.plot`(만들 때 `plotAt`으로 한 번 정함).
  - `plotOpen(id): boolean` — `!!S.nb.home[id]`.
  - `treeLocked(o): boolean` — `o.plot != null && !plotOpen(o.plot)`.
  - `PLOT_SAY = '살 이웃이 정해지면 열려요'`.

- [ ] **Step 1: 검사를 덧붙인다**

```js
T('plots', () => {
  eq(PLOTS.length, 8);
  eq(['water', 'flower', 'hill', 'wood'].map(l => PLOTS.filter(p => p.land === l).length), [2, 2, 2, 2]);
  PLOTS.forEach(a => PLOTS.forEach(b => { if (a.id < b.id && a.x0 < b.x1 && b.x0 < a.x1 && a.y0 < b.y1 && b.y0 < a.y1) throw new Error('overlap ' + a.id + ',' + b.id) }));
  const p = PLOTS[0]; eq(plotAt((p.x0 + p.x1) / 2, (p.y0 + p.y1) / 2), p.id); eq(plotAt(1e6, 1e6), null);
});
T('lock', () => {
  ext(); S.nb = { stay: [], home: {}, nextI: 1, done: false };
  eq(treeLocked({ plot: 3 }), true); eq(treeLocked({ plot: null }), false, 'free tree');
  S.nb.home[3] = { id: 'bear', built: false }; eq(treeLocked({ plot: 3 }), false, 'opened');
});
```

숲 나무 배열의 이름을 코드에서 확인한 뒤 다음 검사도 덧붙인다(배열 이름만 맞춘다):

```js
T('trees in plots', () => {
  const all = /* 숲 나무 배열 */, inPlot = all.filter(o => o.plot != null).length;
  if (inPlot < all.length * .4 || inPlot > all.length * .8) throw new Error('share ' + inPlot + '/' + all.length);
  PLOTS.forEach(p => { if (all.filter(o => o.plot === p.id).length < 4) throw new Error('thin plot ' + p.id) });
});
```

- [ ] **Step 2: 검사를 돌려 실패를 확인한다** — 기대: `plots`, `lock`, `trees in plots` 세 줄 실패.

- [ ] **Step 3: `PLOTS`, `plotAt`, `plotOpen`, `treeLocked`를 넣고 숲 나무에 `plot`을 붙인다**

`clearAt`은 `pickWild`가 고른 나무가 `treeLocked`면 톱을 쓰지 않고 `say(PLOT_SAY)` 뒤 돌아간다. 치트 `CH.saw`도 잠금을 넘지 못한다.

- [ ] **Step 4: 검사를 다시 돌린다** — 기대: `[]`

- [ ] **Step 5: 손으로 확인한다**

치트로 엔딩을 넘긴 뒤(치트 창 "엔딩 보기") 톱을 사서 숲 안쪽 나무를 누른다. 기대: 나무가 그대로이고 "살 이웃이 정해지면 열려요"가 뜬다. 가장자리 나무는 베인다.

- [ ] **Step 6: 커밋(요청이 있을 때)** — `git commit -m "프로토타입: 집터 8칸과 구역 잠금"`

---

### Task 3: 조건 칸, 정착, 집

**Files:**
- Modify: `output/prototype/camp3d_game.html` (이웃 블록, `BLD` 표 415행 근처, `serveGuest` 1664행 근처, `whyNot` 438행 근처, 건물 치우기·옮기기를 처리하는 곳)
- Modify: `output/prototype/nb_check.js`

**Interfaces:**
- Consumes: `NB`, `S.nb`, `nbSlots`, `PLOTS`, `plotAt`, `plotOpen`.
- Produces:
  - `nbDish(dish: string, to?: string)` — 접시 하나가 서빙될 때 부른다. `stay`의 여행자 가운데 `NB[id].dish === dish`인 이마다 `dish += 1`(상한 `need`). `to`가 그 여행자의 id면 1 대신 2. 칸이 막 찼으면 `say(이름 + '의 요리 칸이 찼어요')`.
  - `nbSlot(id): {dish: boolean, work: boolean, ready: boolean}` — `dish`는 `stay`의 진행이 `need` 이상, `work`는 `has(NB[id].work)`(수달이고 `!S.ext`면 `S.tables.length >= 2`), `ready`는 둘 다.
  - `nbCanSettle(id, plotId): string|null` — 안 되는 이유 문구 또는 `null`. 차례대로: 머무는 여행자가 아님 → `'머무는 여행자가 아니에요'`; `!nbSlot(id).ready` → `'남은 칸을 먼저 채워요'`; 칸 지형이 다름 → `'이 집터는 지형이 달라요'`; 이미 묶인 칸 → `'이미 이웃이 사는 집터예요'`; Multi의 친구 → `'방 주인만 정할 수 있어요'`.
  - `nbSettle(id, plotId): boolean` — `nbCanSettle`이 `null`일 때만 `S.nb.home[plotId] = {id, built: false}`, `stay`에서 뺌, `say(이름 + '이(가) 집터를 정했어요 · 나무 베기가 열렸어요')`.
  - `BLD.house = {name: '이웃 집', own: 1, zone: 'forest', rep: 0, wood: 6, stone: 4, cost: 150, effect: '이웃이 입주해요'}` — 그림은 새 모델이 생길 때까지 기존 `b_woodshed` 스프라이트·모델을 빌려 쓴다(자리 표시). 값은 개수에 따라 오르지 않는다(`costOf`의 예외).
  - `nbHouseSpot(x, y): number|null` — 집을 놓을 수 있는 칸 id: `plotAt(x, y)`가 열린 칸이고 그 칸에 아직 집이 없을 때.
  - 집을 다 지으면 `S.nb.home[plot].built = true`, `say(이름 + '이(가) 입주했어요')`, 그리고 `nbArrive()`는 부르지 않는다(도착은 다음 날 아침).
  - `nbCount(): number` — `built`인 이웃 수.

- [ ] **Step 1: 검사를 덧붙인다**

```js
const stay = (...ids) => { S.nb = { stay: ids.map(id => ({ id, dish: 0 })), home: {}, nextI: 8, done: false } };
const plotOf = land => PLOTS.find(p => p.land === land).id;
T('dish', () => {
  ext(); stay('otter', 'raccoon');                       // 둘 다 생선구이
  nbDish(NB.otter.dish); eq(S.nb.stay.map(s => s.dish), [1, 1], 'both cards');
  nbDish(NB.otter.dish, 'otter'); eq(S.nb.stay.map(s => s.dish), [3, 2], 'own plate is 2');
  for (let i = 0; i < 9; i++) nbDish(NB.otter.dish); eq(S.nb.stay.map(s => s.dish), [5, 6], 'capped at need');
  nbDish(NB.rabbit.dish); eq(S.nb.stay.map(s => s.dish), [5, 6], 'other dish');
});
T('settle', () => {
  ext(); stay('bear'); S.placed = S.placed.filter(p => p.type !== 'smithy');
  const hill = plotOf('hill'), water = plotOf('water');
  eq(nbCanSettle('bear', hill), '남은 칸을 먼저 채워요');
  S.nb.stay[0].dish = 3; eq(nbSlot('bear'), { dish: true, work: false, ready: false });
  S.placed.push({ id: 9002, type: 'smithy', x: 0, y: 0 });
  eq(nbCanSettle('bear', water), '이 집터는 지형이 달라요');
  eq(nbCanSettle('fox', hill), '머무는 여행자가 아니에요');
  eq(nbSettle('bear', hill), true); eq(S.nb.home[hill], { id: 'bear', built: false }); eq(S.nb.stay, []);
  stay('cat'); S.nb.home[hill] = { id: 'bear', built: false }; S.nb.stay[0].dish = 4; S.placed.push({ id: 9003, type: 'oven', x: 0, y: 0 });
  eq(nbCanSettle('cat', hill), '이미 이웃이 사는 집터예요');
});
T('house', () => {
  ext(); stay(); const hill = PLOTS.find(p => p.land === 'hill'), cx = (hill.x0 + hill.x1) / 2, cy = (hill.y0 + hill.y1) / 2;
  eq(nbHouseSpot(cx, cy), null, 'closed plot');
  S.nb.home[hill.id] = { id: 'bear', built: false }; eq(nbHouseSpot(cx, cy), hill.id);
  S.nb.home[hill.id].built = true; eq(nbHouseSpot(cx, cy), null, 'one house'); eq(nbCount(), 1);
  eq([BLD.house.wood, BLD.house.stone, BLD.house.cost], [6, 4, 150]);
});
```

- [ ] **Step 2: 검사를 돌려 실패를 확인한다** — 기대: `dish`, `settle`, `house` 실패.

- [ ] **Step 3: 위 Interfaces의 함수와 `BLD.house`를 넣는다**

- `serveGuest`에서 접시 값이 정해지는 곳 뒤에 `nbDish(plate.dish, g.nb)`를 넣는다(`g.nb`는 태스크 5가 붙이는 여행자 id, 없으면 `undefined`).
- `whyNot(type, x, y, skip)`: `type === 'house'`이고 `nbHouseSpot(x, y) == null`이면 `'이웃이 정한 집터 안에만 지을 수 있어요'`.
- 집을 놓는 순간 그 `placed` 항목에 `plot`을 적고 `built = true`로 한다.
- 집은 치울 수 없다: 치우기 처리에서 `type === 'house'`면 `say('이웃이 사는 집은 치울 수 없어요')`. 옮기기는 `whyNot`이 같은 칸(`plotAt === p.plot`)만 받는다.
- 건설 목록(`buildSheet`)에서 집은 "집 없는 묶인 칸"이 있을 때만 보인다.

- [ ] **Step 4: 검사를 다시 돌린다** — 기대: `[]`

- [ ] **Step 5: 커밋(요청이 있을 때)** — `git commit -m "프로토타입: 여행자 조건 칸·정착·이웃 집"`

---

### Task 4: 시설 효과를 이웃에게 옮기기

**Files:**
- Modify: `output/prototype/camp3d_game.html` (이웃 블록; 471, 494, 501, 1467, 1476, 1503, 1506, 1577, 1640, 1669, 1670행 근처의 `has(...)`; `BLD` 표; `unlocked`·`costOf` 432행)
- Modify: `output/prototype/nb_check.js`

**Interfaces:**
- Consumes: `NB`, `S.nb.home`.
- Produces:
  - `nbOf(work: string): string|null` — 그 건물이 일터인 이웃 id.
  - `nbHome(id): boolean` — 그 이웃이 `built`인 집을 가졌는가.
  - `on(type: string): boolean` — 효과가 켜졌는가. 일터 8종이면 `has(type) && nbHome(nbOf(type))`, 그 밖에는 `has(type)`.
  - 일터 8종의 `BLD[t].rep = 0`, `BLD[t].cost`는 지금 값의 절반(반올림): `dryrack 25, well 20, smithy 30, dock 50, lighthouse 75, oven 45, stage 60, sign 18`.
  - `BLD[t].effect` 문구 앞에 `'<이웃 이름>이(가) 살면: '`을 붙인다.

바꾸는 곳(모두 `has` → `on`): `spotMax`의 `well`, `regenT`의 `well`, `toolMax`의 `smithy`, `peddler`의 `dock`, `clrMax`·`sawUses`의 `smithy`, 요리 창과 조리의 `oven`(2곳), 정산의 `dryrack`, 주문 가중치의 `sign`, 서빙의 `lighthouse`와 `stage`. `tent`, `campfire`, `bench`, `deck`, `bigfire`는 `has`·`count` 그대로 둔다.

- [ ] **Step 1: 검사를 덧붙인다**

```js
T('effects', () => {
  ext(); stay(); S.placed = S.placed.filter(p => !nbOf(p.type));
  const wellBefore = spotMax('herb'); S.placed.push({ id: 9010, type: 'well', x: 0, y: 0 });
  eq(on('well'), false, 'building alone'); eq(spotMax('herb'), wellBefore, 'no bonus yet');
  S.nb.home[plotOf('flower')] = { id: 'rabbit', built: false }; eq(on('well'), false, 'not moved in');
  S.nb.home[plotOf('flower')].built = true; eq(on('well'), true); eq(spotMax('herb'), wellBefore + 1);
  S.placed = S.placed.filter(p => p.type !== 'well'); eq(on('well'), false, 'workplace gone'); eq(spotMax('herb'), wellBefore);
  S.placed.push({ id: 9011, type: 'campfire', x: 0, y: 0 }); eq(on('campfire'), true, 'not a workplace');
  eq(['dryrack', 'well', 'smithy', 'dock', 'lighthouse', 'oven', 'stage', 'sign'].map(t => [BLD[t].rep, BLD[t].cost]),
    [[0, 25], [0, 20], [0, 30], [0, 50], [0, 75], [0, 45], [0, 60], [0, 18]]);
  S.placed.push({ id: 9012, type: 'smithy', x: 0, y: 0 }); eq(toolMax('spear'), 3, 'smithy without bear');
  S.nb.home[plotOf('hill')] = { id: 'bear', built: true }; eq(toolMax('spear'), 5);
});
```

- [ ] **Step 2: 검사를 돌려 실패를 확인한다** — 기대: `effects: on is not defined`

- [ ] **Step 3: `nbOf`, `nbHome`, `on`을 넣고 위 목록의 `has`를 `on`으로 바꾸고 `BLD` 값을 고친다**

바꾼 뒤 파일에서 `has\('(well|smithy|dock|oven|dryrack|sign|lighthouse|stage)'\)`를 찾아 남은 것이 화면 표시용(건물이 서 있는지만 보는 곳)인지 하나씩 확인한다.

- [ ] **Step 4: 검사를 다시 돌린다** — 기대: `[]`

- [ ] **Step 5: 커밋(요청이 있을 때)** — `git commit -m "프로토타입: 일터 8종의 효과를 이웃 입주 조건으로"`

---

### Task 5: 손님 — 펭귄만, 여행자 손님, 1부의 수달

**Files:**
- Modify: `output/prototype/camp3d_game.html` (`spawnGuest` 1633행 근처, 손님 종류를 고르는 곳, 가이드 손님 `GUIDE_GUESTS` 1631행 근처, `claim` 1572행, `endingSheet` 1575행과 컷신 문구, `expand` 2371행)
- Modify: `output/prototype/nb_check.js`

**Interfaces:**
- Consumes: `S.nb`, `NB`, `nbDish`, `nbSettle` 내부 로직, `PLOTS`.
- Produces:
  - 지나가는 손님의 종류는 펭귄(변형)뿐이다. 수달·토끼 그림은 `g.nb`가 `otter`·`rabbit`인 손님만 쓴다. 다른 이웃 여섯은 그림이 없으므로 기존 펭귄 그림 + 이름표로 대신한다(설계 12절의 그림 비용, 자리 표시).
  - `S.nb.seen: {[id]: day}` — 그 여행자가 오늘 밤 이미 왔는지.
  - `spawnGuest()`: 밤마다 `stay`의 각 여행자를 한 번씩, 그 밤의 둘째 손님 차례부터 끼워 넣는다. 여행자 손님은 `g.nb = id`, 주문은 `NB[id].dish`(그 요리가 오늘 주문 가능한 요리일 때. 아니면 그 밤은 오지 않는다).
  - 새 게임: `S.nb.stay = [{id: 'otter', dish: 0}]`, `nextI = 1`. 가이드 밤의 첫 손님이 수달이다(가이드 손님 수는 그대로).
  - `claim()`에서 별 다섯이 되는 순간 `nbFirst()`를 부른다: 수달이 아직 `stay`에 있으면 요리 칸을 채운 것으로 치고 첫 물가 칸(`PLOTS` 중 `land === 'water'`인 앞의 것)에 `{id: 'otter', built: false}`로 묶는다.
  - 엔딩 문구: 엔딩 창 본문 끝에 `' 수달이 이 섬에 닻을 내리기로 했어요.'`를 붙이고, 컷신 A의 제목 글자를 `'첫 이웃을 맞는 밤'`으로 바꾼다.

- [ ] **Step 1: 검사를 덧붙인다**

```js
T('first', () => {
  ext(); S.ext = false; S.star = 4; stay('otter'); S.nb.nextI = 1; S.nb.stay[0].dish = 2;
  nbFirst(); const w = PLOTS.find(p => p.land === 'water').id;
  eq(S.nb.home[w], { id: 'otter', built: false }); eq(S.nb.stay, []);
  nbFirst(); eq(Object.keys(S.nb.home).length, 1, 'only once');
});
```

- [ ] **Step 2: 검사를 돌려 실패를 확인한다** — 기대: `first: nbFirst is not defined`

- [ ] **Step 3: 위 Interfaces대로 넣는다**

- [ ] **Step 4: 검사를 다시 돌린다** — 기대: `[]`

- [ ] **Step 5: 새 게임을 손으로 가이드 밤까지 한다**

가이드 밤의 규칙: 가이드가 만들게 하는 요리(조개 수프)만 주문할 수 있으므로 수달도 그 요리를 주문하고, 그 접시는 요리 칸에 치지 않는다. 수달의 요리 칸은 가이드가 끝난 뒤 생선구이부터 찬다.

기대: 가이드 밤의 첫 손님이 수달 그림이고 이름표는 "수달 · (가이드 요리 이름)"이다. 가이드 단계가 끝까지 가고, 가이드가 끝난 시점에 `S.nb.stay[0].dish`는 0이다.

- [ ] **Step 6: 커밋(요청이 있을 때)** — `git commit -m "프로토타입: 여행자 손님과 1부의 수달, 별 다섯에 첫 이웃"`

---

### Task 6: 화면 — 이웃 수첩, 정착 확인, 진행 칩, 할 일 막대, 건물 정보

**Files:**
- Modify: `output/prototype/camp3d_game.html` (`openSheet` 뒤 화면 블록, HUD 버튼 줄, 건물 정보 창, `expand`의 안내 창, 손님 이름표 그리기, CSS)

**Interfaces:**
- Consumes: `NB`, `S.nb`, `nbSlot`, `nbCanSettle`, `nbSettle`, `nbCount`, `nbSlots`, `PLOTS`, `plotOpen`, `on`, `nbOf`, `nbHome`.
- Produces:
  - `nbBook(tab?: number)` — 이웃 수첩 창을 연다(설계 8.2, 시안 1). `tab`은 텐트 칸 번호.
  - `nbNext(id): {label: string, act: () => void}` — 카드의 큰 버튼. 남은 칸에 따라: 요리 `'<요리> n접시 더'`(창 닫기) → 일터 `'<일터> 지으러 가기'`(건설 목록을 그 건물로 연다) → 집터 `'지도에서 <지형> 칸 고르기'`(지도 칸 강조).
  - `nbConfirm(id, plotId)` — 정착 확인 창(8.3, 시안 2). "정착"은 `nbSettle`, "다른 칸 고르기"는 `nbBook()`.
  - `nbChips()` — 밤 영업 중 왼쪽 위 진행 칩(8.4, 시안 3). 누르면 `nbBook()`.
  - `nbTask(): {n: 1|2|3, text: string, btn: string, act: () => void}|null` — 수달의 확장판 첫 과제 막대(8.5, 시안 4). 1: 수달 구역에 집 놓을 자리가 없으면 `'수달 구역의 나무를 베어 집 자리를 내요'`/`'톱 들기'`; 2: 집이 없으면 `'수달의 집을 지어요'`/`'집 짓기'`; 3: 건조대가 없으면 `'건조대를 지어 수달에게 일터를 줘요'`/`'건조대 짓기'`; 다 됐으면 `null`.
  - 지형 이름: `water '물가'`, `flower '꽃밭'`, `hill '언덕'`, `wood '숲속'`.

- [ ] **Step 1: 이웃 수첩 창을 만든다**

윗줄(제목, `이웃 n / 8`, 텐트 칸 탭, 다음 여행자 이름, 닫기), 왼쪽 카드(초상 원 + 이름·일, `조건 3칸 중 n칸 참`, 세 줄, 효과 한 줄, 큰 버튼), 오른쪽 지도(4열 × 3행: 윗줄 숲속·숲속·언덕·언덕, 가운데 꽃밭·캠핑 식당 2칸·꽃밭, 아랫줄 물가·해변 2칸·물가. `PLOTS`의 id를 이 자리에 맞춘다). 칸 상태 네 가지는 설계 8.2의 표를 따른다. HUD에 `수첩` 버튼을 넣고, 새 일이 있으면 점을 붙인다(칸이 찼을 때, 여행자가 왔을 때. 수첩을 열면 지운다).

- [ ] **Step 2: 정착 확인 창을 만든다**

고를 수 있는 칸을 누르면 `nbCanSettle`을 보고, 문구가 있으면 `say(문구)`, `null`이면 `nbConfirm`. 알림 세 줄은 설계 8.3 그대로.

- [ ] **Step 3: 밤 영업 진행 칩과 여행자 이름표를 넣는다**

여행자 손님 머리 위 이름표는 `'<이름> · <요리>'`, 바탕색을 지나가는 손님의 말풍선과 다르게 한다.

- [ ] **Step 4: 확장판 안내 창을 할 일 막대로 바꾸고 건물 정보 창을 고친다**

`expand()`가 여는 안내 창 대신 화면 아래 막대(`nbTask()`가 `null`이 아닐 때만). 건물 정보 창: 일터면 제목 옆 `'<이름>의 일터'`, 맨 위 `효과 켜짐` 또는 `효과 꺼짐 — <이름>이(가) 입주하면 켜져요`, 큰 버튼은 이웃이 아직 안 왔으면 `'수첩 보기'`, 머무는 중이면 `'<이름> 카드 보기'`, 집이 남았으면 `'<이름> 집터로 가기'`.

- [ ] **Step 5: 눈으로 확인한다**

미리보기를 844×390으로 맞추고(`resize_window`) 치트로 엔딩을 넘긴 뒤 다음을 화면으로 확인하고 각각 화면을 찍는다.

| 볼 것 | 기대 |
|---|---|
| 할 일 막대 | "할 일 1 / 3 · 수달 구역의 나무를 베어 집 자리를 내요", 버튼 "톱 들기" |
| 나무를 베고 집을 지음 | 막대가 2 → 3으로 넘어가고 "수달이(가) 입주했어요" |
| 건조대를 지음 | 막대가 사라지고 건조대 정보 창에 "효과 켜짐" |
| 다음 날 아침 | "토끼이(가) 텐트에 묵으러 왔어요", 수첩 버튼에 점 |
| 수첩 | 토끼 카드, 지도에 수달의 집 "입주", 꽃밭 두 칸은 아직 "닫힌 숲"(요리 칸이 안 참) |
| 밤 영업 | 왼쪽 위 토끼 칩, 토끼 손님 이름표, 당근구이를 낼 때 칩 막대가 참 |
| 조건을 다 채우고 꽃밭 칸을 누름 | 정착 확인 창 → "정착" → 그 구역 나무가 베인다 |
| 글자·버튼 크기 | 창 안의 버튼 높이 44px 이상, 글자 13px 이상(`getComputedStyle`로 확인) |

- [ ] **Step 6: 커밋(요청이 있을 때)** — `git commit -m "프로토타입: 이웃 수첩·정착 확인·진행 칩·할 일 막대"`

---

### Task 7: 저장본 이전, 치트, 같이하기

**Files:**
- Modify: `output/prototype/camp3d_game.html` (치트 `load` 2154행, 방 저장 불러오기 2569행 근처, 치트 표, `showcase` 2231행, Multi 상태 동기화)
- Modify: `output/prototype/nb_check.js`

**Interfaces:**
- Consumes: `NB`, `NB_ORDER`, `PLOTS`, `BLD.house`, `whyNot`.
- Produces:
  - `nbInit()`을 넓힌다: `S.nb`가 없는 상태를 받으면 — `!S.ext`면 `{stay: [{id: 'otter', dish: 0}], home: {}, nextI: 1, done: false}`; `S.ext`면 수달과, 일터가 `S.placed`에 있는 이웃을 `NB_ORDER` 순서로, 지형이 맞는 빈 칸에 `built: true`로 넣고, 그 칸 가운데에서 가장 가까운 놓을 수 있는 자리에 `house`를 놓는다(자리를 가리는 그 칸의 나무는 없앤다). `nextI`는 아직 안 들어온 가장 앞 이웃의 순번, `stay`는 비운다.
  - 치트: `nbOne` "이웃 한 명 정착"(머무는 여행자, 없으면 다음 이웃을 지형이 맞는 빈 칸에 입주시키고 일터도 놓는다), `nbAll` "이웃 전부 정착". `showcase`는 끝에 `nbAll`을 부른다.
  - Multi: `S.nb`는 방 주인의 상태에 실려 가고, 친구의 서빙도 `nbDish`를 탄다(서빙을 방 주인이 처리하는 기존 흐름 그대로).

- [ ] **Step 1: 검사를 덧붙인다**

```js
T('old save, part 1', () => { S.ext = false; delete S.nb; nbInit(); eq(S.nb, { stay: [{ id: 'otter', dish: 0 }], home: {}, nextI: 1, done: false }) });
T('old save, expansion', () => {
  ext(); delete S.nb; S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house');
  S.placed.push({ id: 9020, type: 'well', x: 0, y: 0 }, { id: 9021, type: 'oven', x: 0, y: 0 });
  nbInit(); const ids = Object.values(S.nb.home).map(h => h.id).sort();
  eq(ids, ['cat', 'otter', 'rabbit']); eq(Object.values(S.nb.home).every(h => h.built), true);
  eq(S.placed.filter(p => p.type === 'house').length, 3); eq(on('well'), true); eq(on('oven'), true);
  eq(S.nb.nextI, 2, 'bear is next'); eq(S.nb.stay, []);
  Object.entries(S.nb.home).forEach(([k, h]) => { if (PLOTS.find(p => p.id == k).land !== NB[h.id].land) throw new Error('land ' + h.id) });
});
T('cheat all', () => { ext(); stay(); CHEATS.nbAll(); eq(nbCount(), 8); NB_ORDER.forEach(i => { if (!on(NB[i].work)) throw new Error('off ' + i) }) });
```

(`CHEATS`는 치트 표의 실제 이름으로 맞춘다.)

- [ ] **Step 2: 검사를 돌려 실패를 확인한다**

- [ ] **Step 3: 위 Interfaces대로 넣는다.** 저장을 불러오는 두 곳(`load`, 방 저장) 뒤에 `nbInit()`을 부른다.

- [ ] **Step 4: 검사를 다시 돌린다** — 기대: `[]`

- [ ] **Step 5: 커밋(요청이 있을 때)** — `git commit -m "프로토타입: 옛 저장본 자동 입주, 이웃 치트"`

---

### Task 8: 8/8 엔딩과 막힘 검사

**Files:**
- Modify: `output/prototype/camp3d_game.html` (`settle` 1576행 정산, 엔딩 창 블록)
- Modify: `output/prototype/nb_check.js`

**Interfaces:**
- Consumes: `nbCount`, `S.nb.done`, `NB`, `NB_ORDER`, `whyNot`, `PLOTS`.
- Produces:
  - `nbEnding()` — 창 "모닥불 마을의 밤": 이웃 여덟의 초상 줄, 본문 `'<n>일차, 수첩의 마지막 칸에 이름이 적혔어요. 여덟 이웃이 모닥불 둘레에 모였어요.'`, 한줄평(기존 한줄평 함수의 결과), 버튼 `'계속하기'`. `S.nb.done = true`.
  - 정산 창을 닫을 때 `nbCount() === 8 && !S.nb.done`이면 `nbEnding()`.

- [ ] **Step 1: 검사를 덧붙인다**

```js
T('ending once', () => { ext(); stay(); CHEATS.nbAll(); eq(S.nb.done, false); nbEnding(); eq(S.nb.done, true) });
T('no dead end', () => {      // 순서대로 갈 때 일터마다 놓을 자리가 있다 (설계 6.3 막힘 방지)
  ext(); S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house'); S.nb = { stay: [], home: {}, nextI: 0, done: false };
  const spot = t => { for (let x = -3; x <= 3; x += .1) for (let y = -3; y <= 3; y += .1) if (!whyNot(t, x, y)) return [x, y] };
  NB_ORDER.forEach(id => {
    const at = spot(NB[id].work); if (!at) throw new Error('no ground for ' + NB[id].work + ' before ' + id);
    S.placed.push({ id: 9100 + S.placed.length, type: NB[id].work, x: at[0], y: at[1] });
    S.nb.home[PLOTS.find(p => p.land === NB[id].land && !S.nb.home[p.id]).id] = { id, built: true };
  });
});
```

(`spot`의 좌표 범위와 간격은 땅 좌표계에 맞춘다. `whyNot`이 건물 수 한도로 거절하는 경우는 자리 문제가 아니므로, 그 문구는 통과로 친다.)

- [ ] **Step 2: 검사를 돌려 실패를 확인한다**

- [ ] **Step 3: `nbEnding`과 정산 뒤 호출을 넣는다.** `no dead end`가 실패하면 `PLOTS`의 네모를 줄여 구역 밖 빈 땅을 넓힌다(태스크 2의 `trees in plots` 범위 안에서).

- [ ] **Step 4: 검사를 다시 돌린다** — 기대: `[]`

- [ ] **Step 5: 커밋(요청이 있을 때)** — `git commit -m "프로토타입: 이웃 여덟 엔딩"`

---

### Task 9: 길이 재기와 기록

**Files:**
- Modify: `output/prototype/v2bot_measure.js` (봇이 이웃 조건을 채우도록)
- Modify: `project_sources/12-CAMPING_RESTAURANT_DESIGN.md` (절 추가)
- Modify: `docs/superpowers/specs/2026-12-06-neighbor-settlement-design.md` (15절의 "확장판 한 바퀴 길이"에 잰 값)

**Interfaces:**
- Consumes: `nbNext`, `nbSlot`, `nbCanSettle`, `nbSettle`, `S.nb`, `PLOTS`.

- [ ] **Step 1: 봇에 이웃 행동을 넣는다**

낮: 머무는 여행자의 일터가 없으면 그것부터 짓는다 → 묶인 칸에 집 자리가 없으면 그 칸의 나무를 벤다 → 집을 짓는다. 조건이 다 찼으면 `nbSettle(id, 지형이 맞는 첫 빈 칸)`. 밤: 요리를 고를 때 머무는 여행자의 요리를 먼저 만든다. 로그에 `settle <id> day <n>`과 `move-in <id> day <n>`을 남긴다.

- [ ] **Step 2: 1부 길이가 그대로인지 잰다**

새 게임에서 `startBot({target: 5})`. 기대: 별 다섯까지 걸린 날 수와 게임 시간이 이 변경 전과 같은 범위다(전: 7일차 안팎, 20분대 — 변경 전 값은 같은 봇을 `git stash` 상태에서 한 번 돌려 얻는다). 하루 이상 늘었으면 원인을 찾아 고친다(가장 의심할 곳: 여행자 손님이 손님 수를 하나 더 늘렸는지).

- [ ] **Step 3: 확장판 한 바퀴를 잰다**

별 다섯 뒤 봇을 이웃 8/8까지 돌린다. 이웃마다 입주한 날과 전체 게임 시간을 적는다. 봇이 막히면(같은 날이 5번 넘게 진전 없이 지나감) 그 지점을 버그로 보고 고친다.

- [ ] **Step 4: 문서에 적는다**

12번에 "이웃 정착 — 프로토타입(날짜)" 절: 넣은 것, `nbCheck()` 결과, 봇이 잰 1부 길이와 확장판 길이, 이웃별 입주일, 자리 표시로 둔 그림(집, 이웃 여섯의 손님 그림), 확인하지 않은 것(실제 폰, 두 대 접속). 설계 문서 15절의 길이 항목을 잰 값으로 바꾸고 [미확인]을 뗀다. 접시 수·값이 한 바퀴를 너무 길거나 짧게 만들면 바꿀 값을 **제안으로만** 적는다(수치 변경은 사용자 결정).

- [ ] **Step 5: 커밋(요청이 있을 때)** — `git commit -m "프로토타입: 이웃 정착 길이 측정과 기록"`

---

## 이 계획에 없는 것

- 재미스미스 이식 전체(계획 2).
- 집 모델, 이웃 여섯의 손님 그림·초상, 수첩 화면 그림 — 프로토타입은 자리 표시를 쓴다.
- 여행자 후보 늘리기, 인연 보너스, 일일 부탁, 세로 화면.

---

## 추가 태스크 (2026-12-06, 설계 문서 16절)

아래 세 태스크는 태스크 1~9가 끝난 프로토타입 위에 얹는다. Global Constraints는 그대로 적용한다. 실제 이름(치트 표는 `CHEAT`, 새 게임 상태는 `freshV2()`, 화면 알림은 `nbSay` 등)은 코드에서 확인해 맞춘다.

### Task 10: 일터를 열린 집터 구역에도 짓기

**Files:**
- Modify: `output/prototype/camp3d_game.html` (`whyNot`, 건설 목록의 구역 안내 문구)
- Modify: `output/prototype/nb_check.js` (`no dead end` 검사를 실제 격자로)
- Modify: `output/prototype/v2bot_measure.js` (첫 맞춤 봇이 열린 구역에도 일터를 놓도록)
- Modify: `project_sources/12-CAMPING_RESTAURANT_DESIGN.md` (끝 절에 결과 덧붙임)

**Interfaces:**
- Consumes: `nbOf(type)`, `plotAt(x, y)`, `plotOpen(id)`, `nbFindSpot(plotId)`, `S.nb.home`.
- Produces:
  - `workZoneOk(type, x, y): boolean` — `nbOf(type)`가 있고 `plotOpen(plotAt(x, y))`이면 `true`.
  - `whyNot(type, x, y, skip)`: 일터 8종은 구역 검사에서 "원래 구역이거나 `workZoneOk`"를 통과로 본다. 집이 아직 없는 묶인 칸에 일터를 놓은 뒤 그 칸에 `nbFindSpot`이 자리를 못 찾게 되면 `'이웃의 집 자리는 남겨 둬요'`로 거절한다.
  - 건설 목록에서 일터의 구역 안내 문구 끝에 `' · 열린 집터에도 지을 수 있어요'`.

- [ ] **Step 1: 검사를 덧붙이고 고친다**

```js
T('work zone', () => {
  ext(); stay(); S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house');
  const hill = PLOTS.find(p => p.land === 'hill'), cx = (hill.x0 + hill.x1) / 2, cy = (hill.y0 + hill.y1) / 2;
  eq(workZoneOk('oven', cx, cy), false, 'closed plot');
  S.nb.home[hill.id] = { id: 'bear', built: true };
  eq(workZoneOk('oven', cx, cy), true); eq(workZoneOk('campfire', cx, cy), false, 'not a workplace');
  eq(workZoneOk('table', cx, cy), false);
});
```

같은 검사 안에서 실제 숲으로도 확인한다: 열린 칸에서 `nbFindSpot`과 같은 방식으로 찾은 자리에 `whyNot('oven', x, y)`가 `null`이고, 같은 자리의 `whyNot('campfire', x, y)`는 구역 거절 문구다. 집이 없는 묶인 칸에서는 일터를 가득 채워도 마지막 집 자리를 막는 배치가 `'이웃의 집 자리는 남겨 둬요'`로 거절된다.

`no dead end` 검사를 고친다: 자리 탐색을 게임의 배치 격자(32px, 1280×720 무대 기준 x 0.025 · y 0.0444)로만 하고, 식당 구역에는 테이블 5개와 모닥불 광장을 **그대로 둔 채**(다시 배치하지 않음) 이웃 순서대로 일터를 원래 구역에 먼저, 없으면 열린 집터 구역에 놓는다. 여덟 일터가 모두 놓여야 통과다.

- [ ] **Step 2: 검사를 돌려 실패를 확인한다** — `work zone` 실패, 고친 `no dead end`는 현재 규칙에서 일부 숲에 실패(실패한 씨앗을 보고서에 적는다).
- [ ] **Step 3: `workZoneOk`와 `whyNot` 변경, 안내 문구를 넣는다**
- [ ] **Step 4: 검사를 다시 돌린다** — 씨앗 1~39와 새로 고친 10판에서 `[]`.
- [ ] **Step 5: 첫 맞춤 봇으로 다시 잰다** — 봇의 일터 배치에 "원래 구역에 자리가 없으면 열린 집터 구역" 한 단계만 더한다(테이블을 치우거나 다시 배치하지 않는 `repack:false` 쪽). 10판 이상 돌려 8/8 도달 수, 막힌 판의 상태, ★5부터 8/8까지의 날 수·시간, 8/8 때의 테이블 수를 표로 적는다. 봇 추정치임을 밝힌다.
- [ ] **Step 6: 12번 끝 절에 결과를 덧붙인다** — 규칙 변경, 검사 결과, 봇 수치(전: 11판 중 0판), 남은 막힘이 있으면 그 상태. 설계 문서 15절의 길이 줄에 새 수치를 한 줄 덧붙인다(기존 수치는 지우지 않는다).
- [ ] **Step 7: 커밋(요청이 있을 때)**

### Task 11: 이웃이 같이 운영하는 모습

**Files:**
- Modify: `output/prototype/camp3d_game.html` (이웃 블록, 손님 캐릭터를 그리는 곳, 효과가 발동하는 곳 8군데, 정산 창, 밤 조명)
- Modify: `output/prototype/nb_check.js`

**Interfaces:**
- Consumes: `NB`, `NB_ORDER`, `S.nb.home`, `nbHome(id)`, `on(type)`, `nbOf(type)`, `nbSay`, 손님 캐릭터를 그리는 기존 코드.
- Produces:
  - `nbSpot(id): {x, y}|null` — 입주한 이웃이 서는 자리: 일터가 서 있으면 그 옆, 없으면 집 앞. 입주하지 않았으면 `null`.
  - `nbHelp(id, n?: number, coins?: number)` — 그 이웃의 효과가 발동했을 때 부른다. `S.nb.help[id] = {n, coins}`를 그날 누적하고, 이웃 자리에서 16.2 표의 글자를 띄운다. 입주하지 않았거나 효과가 꺼져 있으면 아무것도 하지 않는다.
  - `nbHelpLines(): string[]` — 정산 창용. 그날 `help`가 있는 이웃만, `NB_ORDER` 순서로: 수달 `'수달 · 남은 접시 n개 +c G'`, 토끼 `'토끼 · 채집 +n번'`, 곰 `'곰 · 도구 n개 벼림'`, 너구리 `'너구리 · 장을 열었어요'`, 부엉이 `'부엉이 · 늦은 서빙 n번 감점 없음'`, 고양이 `'고양이 · 2접시 조리 n번'`, 여우 `'여우 · 평점 +n'`, 다람쥐 `'다람쥐 · 손님 안내'`.
  - `S.nb.help`는 `nextDay()`에서 비운다. `nbInit`의 빈 상태에 `help: {}`를 넣는다.
  - 이웃 캐릭터를 누르면 `nbSay('<이름> · <일> — <일터 이름>에서 일해요')`, 효과가 꺼져 있으면 `nbSay('<일터 이름>이(가) 있으면 일할 수 있어요')`.
  - 집(`BLD.house`)은 밤에 빛난다(기존 건물의 밤 불빛 방식).

- [ ] **Step 1: 검사를 덧붙인다**

```js
T('help', () => {
  ext(); stay(); S.placed = S.placed.filter(p => !nbOf(p.type));
  S.nb.help = {}; nbHelp('otter', 3, 15); eq(S.nb.help, {}, 'not moved in');
  S.nb.home[plotOf('water')] = { id: 'otter', built: true }; nbHelp('otter', 3, 15); eq(S.nb.help, {}, 'no workplace');
  S.placed.push({ id: 9200, type: 'dryrack', x: 0, y: 0 });
  nbHelp('otter', 3, 15); nbHelp('otter', 1, 5); eq(S.nb.help.otter, { n: 4, coins: 20 });
  eq(nbHelpLines(), ['수달 · 남은 접시 4개 +20 G']);
  S.nb.home[plotOf('flower')] = { id: 'fox', built: true }; S.placed.push({ id: 9201, type: 'stage', x: 0, y: 0 });
  nbHelp('fox', 1); nbHelp('fox', 1); eq(nbHelpLines(), ['수달 · 남은 접시 4개 +20 G', '여우 · 평점 +2']);
});
T('spot', () => {
  ext(); stay(); S.placed = S.placed.filter(p => !nbOf(p.type) && p.type !== 'house');
  eq(nbSpot('bear'), null);
  const hill = PLOTS.find(p => p.land === 'hill'); S.nb.home[hill.id] = { id: 'bear', built: true };
  S.placed.push({ id: 9210, type: 'house', x: .1, y: .2, plot: hill.id });
  const atHome = nbSpot('bear'); if (Math.abs(atHome.x - .1) > .08 || Math.abs(atHome.y - .2) > .12) throw new Error('not at the house');
  S.placed.push({ id: 9211, type: 'smithy', x: .4, y: .6 });
  const atWork = nbSpot('bear'); if (Math.abs(atWork.x - .4) > .08 || Math.abs(atWork.y - .6) > .12) throw new Error('not at the workplace');
});
```

실제 발동 지점도 검사한다(게임 함수를 직접 불러): 건조대 + 수달 상태에서 접시 3개를 남기고 정산을 돌리면 `S.nb.help.otter`가 `{n: 3, coins: 15}`; 무대 + 여우 상태에서 한 접시를 서빙하면 `S.nb.help.fox.n`이 1; 다음 날로 넘기면 `S.nb.help`가 비어 있다(토끼·너구리의 아침 발동분은 그 뒤에 다시 쌓인다).

- [ ] **Step 2: 검사를 돌려 실패를 확인한다**
- [ ] **Step 3: 위 Interfaces대로 넣는다.** 발동 지점은 태스크 4에서 `on(...)`으로 바꾼 곳들이다. 효과가 실제로 결과를 만든 때에만 `nbHelp`를 부른다(예: 남은 접시가 0이면 수달은 부르지 않는다).
- [ ] **Step 4: 검사를 다시 돌린다** — 기대: `[]`
- [ ] **Step 5: 눈으로 확인한다(844×390)** — 치트 "이웃 전부 정착" 뒤: 낮 화면에 이웃 여덟이 일터 옆에 서 있다(수달·토끼 그림, 나머지 펭귄 + 이름표). 한 명을 누르면 한 줄이 뜬다. 밤 영업에서 서빙할 때 여우 자리에서 `♪ +1`이 뜬다. 정산 창에 "이웃이 도운 일" 줄이 보인다. 밤에 집 창이 빛난다. 일터 하나를 치우면 그 이웃이 집 앞으로 간다. 캐릭터와 이름표가 건물·손님·HUD를 가리지 않는지 본다.
- [ ] **Step 6: 커밋(요청이 있을 때)**

### Task 12: 엔딩 전 첫 이웃 장면

**Files:**
- Modify: `output/prototype/camp3d_game.html` (`claim`, 엔딩 창을 여는 흐름, 치트 "엔딩 보기", 이웃 화면 블록)
- Modify: `output/prototype/nb_check.js`

**Interfaces:**
- Consumes: `nbFirst()`, `nbCells()`/이웃 수첩의 지도 그리기, `nbCount()`, `S.nb`, 기존 엔딩 창을 여는 함수.
- Produces:
  - `nbFirstScene(then: () => void)` — "첫 이웃" 창을 연다. 내용은 설계 16.3 그대로: 수달 초상, `수달이 이 섬에 닻을 내리기로 했어요`, 줄인 숲 지도(수달 칸만 채움), `이웃 1 / 8`, `숲 아래 집터가 일곱 곳 더 있어요. 여행자를 맞아 이웃을 늘려 가요.`, 버튼 `환영 잔치 열기` → `then()`.
  - `S.nb.firstSeen: boolean` — 한 번 보면 `true`. `nbInit`의 빈 상태에 `firstSeen: false`. 이미 확장판인 옛 저장본은 `true`로 채운다.
  - 별 다섯을 받는 흐름: `nbFirst()` 뒤, 수달이 집터에 묶여 있고 `!S.nb.firstSeen`이면 `nbFirstScene(기존 엔딩 열기)`, 아니면 바로 기존 엔딩.
  - 엔딩 창의 수달 문장은 `' 수달과 함께 맞는 첫 잔치예요.'`.

- [ ] **Step 1: 검사를 덧붙인다**

```js
T('first scene', () => {
  ext(); S.ext = false; S.ended = false; S.star = 4; stay('otter'); S.nb.nextI = 1; S.nb.firstSeen = false;
  let went = 0; nbFirst(); nbFirstScene(() => went++);
  if (sheet.hidden) throw new Error('scene not shown');
  if (!sheet.textContent.includes('이웃 1 / 8') || !sheet.textContent.includes('환영 잔치 열기')) throw new Error('scene text');
  eq(S.nb.firstSeen, true); sheet.querySelector('button').click(); eq(went, 1);
});
```

실제 흐름도 검사한다: 별 넷 상태에서 다섯째 별을 받는 게임 함수(`claim`)를 부르면 첫 이웃 창이 먼저 뜨고, 버튼을 누르면 기존 엔딩 창(제목 `별 다섯 캠핑장의 밤`)이 뜬다. 두 번째로 부르는 경우(치트로 다시 엔딩 보기)에는 첫 이웃 창 없이 엔딩 창이 바로 뜬다. 검사가 끝나면 열린 창을 닫는다.

- [ ] **Step 2: 검사를 돌려 실패를 확인한다**
- [ ] **Step 3: 위 Interfaces대로 넣는다.** 같이하기: 별 다섯이 두 화면에 함께 반영되는 기존 흐름에 얹는다. 친구 화면에 내는 것이 기존 동기화로 간단하지 않으면 방 주인 화면에만 내고 보고서에 적는다.
- [ ] **Step 4: 검사를 다시 돌린다** — 기대: `[]`
- [ ] **Step 5: 눈으로 확인한다(844×390)** — 새 게임에서 치트로 별 넷까지 올린 뒤 다섯째 별을 받는다: 첫 이웃 창(잘림·겹침 없음, 버튼 44px 이상) → `환영 잔치 열기` → 기존 엔딩 흐름 → 엔딩이 닫힌 뒤 할 일 막대 "할 일 1 / 3". 치트 "엔딩 보기"로도 같은 순서인지 본다.
- [ ] **Step 6: 12번 끝 절에 태스크 11·12에서 넣은 것과 확인한 것, 자리 표시, 확인하지 않은 것을 덧붙인다**
- [ ] **Step 7: 커밋(요청이 있을 때)**
