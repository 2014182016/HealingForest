# 엔딩 이후 확장 (프로토타입) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 브라우저 프로토타입에 ★5 엔딩 이후 콘텐츠(숲 언덕 구역, 영업 중 이동과 손님 알림 띠, 캠핑장 넓히기, 가구 제작·배치와 분위기 팁, 캠핑장 등급, 테이블 리모델링)를 세 단계로 넣는다.

**Architecture:** 한 파일짜리 캔버스 게임(`index.html`)을 그대로 확장한다. 새 규칙은 DOM을 건드리지 않는 순수 함수로 두고, 같은 파일 끝의 자체 점검(`?selftest=1`)이 그 함수를 검사한다. 캠핑장 지도는 그리기·터치 좌표에 배율 변환만 걸고 기존 좌표는 바꾸지 않는다.

**Tech Stack:** HTML + Canvas 2D + 순수 JavaScript(빌드 없음). 이 PC에는 Node와 Python이 없다. 실행은 `.claude/launch.json`의 `fixed-map-prototype`(PowerShell 정적 서버, 포트 8765)와 내장 브라우저.

**Spec:** `docs/superpowers/specs/2026-11-15-post-ending-expansion-design.md`

## Global Constraints

- 수정 파일은 `output/prototype/site/index.html` 하나다(그림은 `output/prototype/site/a/`). 본체 Lua(`FMRules` 등)와 Scene은 건드리지 않는다.
- `S.ended`가 거짓인 동안의 규칙·수치·화면은 지금과 같아야 한다. `S.wide === 0`이면 캠핑장 화면이 픽셀 단위로 지금과 같다.
- 기존 `SPOTS`·`PLOTS`·`GRID`·`TABLE_START`·`HOME`·`COUNTER`·`PED` 좌표 값은 바꾸지 않는다.
- 수치는 설계 문서의 표를 그대로 쓴다. 이 계획에 적힌 값과 설계 문서가 다르면 설계 문서가 맞다.
- 화면 문구는 지금 말투(해요체, 가운뎃점 `·` 구분)를 따른다.
- 새 그림이 없으면 임시로 그린다(단색 도형 + 기존 스프라이트). 그림 파일이 없어도 오류 없이 돌아야 한다(`sprite()`·`full()`은 이미 없는 그림을 건너뛴다).
- 커밋은 `main`에 바로 한다. 메시지는 한국어 한 줄 + `Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>`.
- 아티팩트 재게시는 사용자 소유 링크 `https://claude.ai/artifact/J2iicKSKpEBLr4dsKEp6Rm`에 `Artifact` 도구로 한다(`file_path` = `index.html`, 새 그림은 `files`에 `a/<이름>`으로).

## 설계 문서 대비 구현 결정

- 구역 잠금은 `S.unlocked` 대신 기존 `S.builds`를 쓴다. 숲길을 닦으면 `S.builds.path = true`이고, 출구는 `need:'path'`로 열린다.
- 숲 언덕 지점은 새 노드 키 `bigwood`·`rubble`을 쓴다. `DAY_USES`가 `NODE_MAX + 2`라서 설계의 하루 횟수 5·4와 그대로 맞는다.
- 넓어진 땅의 마당 칸은 기존 `GRID` 격자를 같은 간격으로 바깥까지 이어서 만들고, 기존 지도 안쪽(0~1)에는 새 칸을 만들지 않는다. 위쪽(HUD에 가림)과 오른쪽(바다)은 쓰지 않는다.
- 치트 "분위기 +10"은 `S.cheatMood`에 더해 `moodOf('camp')`에 합산한다.

## 확인 방법 (모든 Task 공통)

1. `preview_start {name:"fixed-map-prototype"}` 후 `http://localhost:8765/index.html?selftest=1`로 이동.
2. `javascript_tool`로 `window.HF_TEST` 읽기. 기대: `{pass:N, fail:0, log:[]}`. `fail > 0`이면 `log`에 실패한 이름과 메시지가 있다.
3. `read_console_messages {onlyErrors:true}`가 비어 있어야 한다.
4. 화면 확인은 `?selftest` 없이 열어 치트로 상태를 만든 뒤 스크린샷.

## Review Focus

- 다른 구역에 있는 동안 영업이 마감되고 정산 창이 뜬 뒤 "다음 날" → 고양이가 `camp`의 `HOME`에 있고 `S.area==='camp'`. (Task 1)
- 이동 중(`trip`)에 손님 말풍선·지점·출구를 누름 → 아무 일도 일어나지 않고 이동이 끝난다. (Task 1)
- 꾸미기 중 테이블을 가구 위나 가구 바로 아래 칸으로 옮김 → 거절, 테이블과 가구 수 불변. (Task 5)
- 새 항목이 없는 옛 저장(`hf_proto_save`)을 불러옴 → 오류 없이 기본값으로 채워진다. (Task 8)
- 넓힌 화면에서 가장자리 칸의 테이블에 앉은 손님 말풍선을 누름 → 서빙된다(터치 반경이 화면 기준). (Task 4)

---

### Task 0: 아티팩트 판 맞추기와 자체 점검 틀

**Files:** Modify `output/prototype/site/index.html`

**Interfaces (Produces):**
- `T(name, fn)`: 점검 등록. `fn`이 던지면 실패.
- `eq(actual, expected, msg)`: `JSON.stringify`로 비교해 다르면 던진다.
- `window.HF_TEST = {pass, fail, log}`: `?selftest=1`일 때만 채운다.
- `migrate(s)`: 저장 상태에 없는 항목을 기본값으로 채워 돌려준다. `applyState`가 부른다. 지금 `applyState` 첫 줄의 `S.used=S.used||{}` 등 세 줄을 이 함수로 옮긴다.

- [ ] 아티팩트 저장본(`…/tool-results/artifact-89e8cf6c-1794734908-a3c6.html`)의 2~1151행(`<title>`부터 `</script>`까지, 게시할 때 붙은 첫 줄의 문서 뼈대와 끝의 `</body></html>` 제외)을 `index.html`로 덮어쓴다. `git diff --stat`으로 이 파일만 바뀌었는지 본다.
- [ ] 파일 끝 `say('가이드를…')` 앞에 점검 틀을 넣는다. `?selftest=1`이면 `requestAnimationFrame` 루프와 무관하게 등록된 점검을 차례로 돌린다. 각 점검 앞에서 `S=fresh(); guests=[]; place=null; panel=null`로 되돌린다.
- [ ] 점검 `'fresh state keeps the 20-minute start'`: `eq(S.star,1)`, `eq(S.tables.length,1)`, `eq(tableCap(),2)`, `eq(Object.keys(S.nodes).sort(), Object.keys(NODE_MAX).sort())`.
- [ ] 점검 `'migrate fills what an old save lacks'`: `migrate({day:3,star:2,tables:[{x:.485,y:.64}],inv:{},builds:{},nodes:{},tools:{},dirty:{}})`가 던지지 않고 `used`·`gdone`·`riceToday`가 채워진다.
- [ ] 확인 방법 1~3. 기대 `fail:0`.
- [ ] 커밋: `프로토타입을 아티팩트 판으로 맞추고 자체 점검 틀 추가`

### Task 1: 구역 구조와 이동

**Files:** Modify `output/prototype/site/index.html`

**Interfaces (Produces):**
- `AREAS = {camp:{name:'캠핑장',bg:'map2',exits:[{to:'hill',x:.03,y:.5,need:'path',label:'숲길'}]}, hill:{name:'숲 언덕',bg:'map_hill',exits:[{to:'camp',x:.97,y:.5,label:'캠핑장'}]}}`
- `S.area`(기본 `'camp'`, `fresh()`와 `migrate()`에 추가).
- `inArea(o)` → `(o.area||'camp')===S.area`.
- `exitsOpen()` → 지금 구역에서 열린 출구 배열(`!e.need||S.builds[e.need]`, 가이드 중에는 빈 배열).
- `TRAVEL = 2`, `let trip = null`(`{to, t}`), `travel(to)`: 출구까지 걷고 → `trip` 시작 → `TRAVEL`초 뒤 `S.area=to`, 고양이를 도착 구역의 반대 출구 옆에 둔다. 동료(`pal`)도 같은 자리로 옮긴다.
- `goCamp()`: `S.area!=='camp'`이면 `travel('camp')`.

- [ ] 점검 `'spots and plots are filtered by the area'`: `S.area='hill'`일 때 `SPOTS.filter(s=>spotOn(s)&&inArea(s))`에 `cook`이 없다. `S.area='camp'`일 때는 있다.
- [ ] 점검 `'exits stay shut until the path is built and during the guide'`: 기본 상태 `exitsOpen().length===0`; `S.tut=TUT.length; S.builds.path=true` 뒤 1개; `S.tut=0`이면 0개.
- [ ] 점검 `'travel moves the cat after TRAVEL seconds and not before'`: `S.tut=TUT.length; S.builds.path=true; travel('hill')` 후 `update(.05)`를 고양이가 출구에 닿고 `trip`이 생길 때까지 돌린다(상한 400회). 그 뒤 `update(1.9)`에서는 `S.area==='camp'`, `update(.2)` 뒤 `S.area==='hill'`, `trip===null`.
- [ ] 점검 `'taps are ignored while travelling'`(Review Focus): `trip`이 있는 동안 지도 누름 처리 함수 `mapDown(x,y)`(지금 `pointerdown` 안의 지도 부분을 이 이름으로 빼낸다)를 출구·지점 자리로 불러도 `cat.path`와 `trip.to`가 바뀌지 않고 창이 열리지 않는다.
- [ ] 점검 `'the next day starts at the camp'`(Review Focus): `S.area='hill'; nextDay()` 대신 정산 창의 "다음 날" 처리 함수를 불러 `S.area==='camp'`, `cat.x===HOME.x`.
- [ ] 구현:
  - `drawMap`의 `full('map2')` → `full(AREAS[S.area].bg)`. `map_hill` 그림이 없으면 `#4f7f4a` 바탕에 `trunk`·`rock` 스프라이트 몇 개로 임시 언덕을 그린다.
  - 지점·터·행상·조리대·테이블·손님·완성 접시는 `S.area==='camp'`일 때만 그리고 누른다. `SPOTS`·`PLOTS`는 `inArea`로 거른다.
  - 출구 아이콘: 열린 출구마다 흰 원 + 화살표 + 이름 알약. 누르면 `travel(e.to)`.
  - `trip` 동안: 화면을 0.3초에 걸쳐 어둡게 했다가 도착 후 밝힌다. `pointerdown`은 무시한다(Review Focus). `update`에서 `trip.t`를 줄인다.
  - `panel`·열린 창·`place`·`cat.carry`·`cat.path`가 있으면 `travel`은 아무것도 하지 않는다.
  - `S.area!=='camp'`이면 `#open` 버튼 글자를 `캠핑장으로`로 바꾸고 누르면 `goCamp()`.
  - 정산 창의 "다음 날": `S.area='camp'`, 고양이 `HOME`, `trip=null` 뒤 `nextDay()`.
  - `applyState`도 `trip=null`로 되돌린다.
  - 치트 "콘텐츠 열기"에 `숲길 열기`(`S.builds.path=true`), `언덕으로/캠핑장으로`(`idle()`일 때 `S.area` 전환) 버튼.
- [ ] 확인 방법 1~4. 치트로 숲길을 열고 언덕에 다녀오는 화면을 스크린샷.
- [ ] 커밋: `구역 구조와 구역 이동 추가`

### Task 2: 숲길 편지, 숲길 닦기, 숲 언덕 지점

**Files:** Modify `output/prototype/site/index.html`

**Interfaces:**
- Consumes: `AREAS`, `inArea`, `travel`(Task 1).
- Produces:
  - `NODE_MAX.bigwood = 3`, `NODE_MAX.rubble = 2`; `TOOL_OF.bigwood='axe'`, `TOOL_OF.rubble='pick'`; `nodeOn`은 두 키에 `S.builds.path`를 요구.
  - `GAMES.bigchop = {steps:['chop'],co:['coChop'],give:'wood',n:4}`, `GAMES.bigpry = {steps:['pry'],co:['coPry'],give:'stone',n:4}`.
  - `SPOTS`에 `{id:'bigwood',area:'hill',x:.25,y:.4,icon:'wood',label:'큰 나무',game:'bigchop',node:'bigwood'}`, `{id:'rubble',area:'hill',x:.72,y:.45,icon:'stone',label:'돌무더기',game:'bigpry',node:'rubble'}`.
  - `PLOTS.path = {x:.03,y:.5}`; `BLUEPRINTS.path = {name:'숲길 닦기',wood:4,stone:4,cost:50,effect:'숲 언덕으로 가는 길이 열려요',need:()=>S.ended,needText:'별 다섯 캠핑장이 되면 열려요'}`.
  - 설계도 잠금 일반화: `bpLocked(b)` → `(b.star||0)>S.star || (b.need&&!b.need())`. 잠긴 이유 글은 `b.needText || '★N에 열려요'`.
  - `S.letter`(편지를 봤는지), `letterSheet()`.
  - `CHEAT.ending`: `S.star=5; S.ended=true` 뒤 `endingSheet()`.

- [ ] 점검 `'hill nodes use the camp tools and keep their own counts'`: `S.builds.path=true; S.tools.axe=3`; `usesLeft('bigwood')===5`, `usesLeft('rubble')===4`; `wear('bigwood')` 뒤 `S.tools.axe===2`; `S.nodes.wood` 불변.
- [ ] 점검 `'a big tree gives 4, 5 at 85 and 3 under 40'`: `useSpot`의 수확량 식을 `gatherAmount(game, score, hits, duo, tier, inGuide)`로 빼내고(기존 식 그대로), `gatherAmount(GAMES.bigchop,60,0,false,false,false)===4`, 85점 5, 39점 3. 기존 `GAMES.chop` 60점은 2.
- [ ] 점검 `'the path blueprint opens only after the ending'`: `bpLocked(BLUEPRINTS.path)` 참 → `S.ended=true` 뒤 거짓. `bpLocked(BLUEPRINTS.mushlog)`는 `S.star=2`에서 참, 3에서 거짓(기존 규칙 유지).
- [ ] 점검 `'the letter comes once, the morning after the ending'`: `S.ended=true` 뒤 "다음 날" 처리 → `S.letter===true`이고 창이 열려 있다. 한 번 더 넘기면 창이 열리지 않는다.
- [ ] 구현: 위 데이터와 함수. `build('path')` 완료 시 `say('숲길이 열렸어요 · 왼쪽 끝 숲길을 눌러요')`. 닦기 전에는 `PLOTS.path` 자리에 `b_gate`를 반투명으로, 닦은 뒤에는 그대로 그린다. `starSheet`의 ★5 문구를 `'별 다섯 캠핑장이에요 · 내일 아침 소식이 올 거예요'`(편지 전)로 바꾼다. `drawDebug`의 지점 줄에 `ITEM`에 없는 키 이름(`큰 나무`, `돌무더기`)을 보탠다.
- [ ] 확인 방법 1~4. 치트 "엔딩 보기" → 다음 날 → 편지 → 숲길 닦기 → 언덕에서 나무 수확까지 손으로 해 보고 스크린샷.
- [ ] 커밋: `숲길 편지·숲길 닦기·숲 언덕 채집 지점 추가`

### Task 3: 손님 알림 띠 — 단계 ① 마무리

**Files:** Modify `output/prototype/site/index.html`, `docs/superpowers/specs/…-design.md`(수치를 바꿨다면)

**Interfaces (Produces):**
- `alertInfo()` → `{guests:[{dish, f}], dirty:n, plates:n}`. `guests`는 `state==='sit'`인 손님, `f`는 남은 대기 비율(0~1), 낮은 순.
- `alertOn()` → `S.open && (S.area!=='camp' || (panel && 고양이가 camp가 아님))`. 즉 캠핑장이 화면에 없을 때만.
- `drawAlert(inPanel)`: 지도에서는 날짜 알약 아래 가운데, 패널에서는 제목 알약 아래 오른쪽에 작게.
- `alertHit(x,y)` → 지도에서 띠를 눌렀는지. 눌리면 `goCamp()`.
- 손님마다 `g.warned`: `f<.25`로 처음 내려갈 때 `tone(300,.2,'square',.06)`, `buzz(80)`, `say('손님이 오래 기다리고 있어요')`.

- [ ] 점검 `'the alert lists waiting guests, lowest patience first'`: 손님 둘을 `sit`으로 만들고 `wait` 40/45, 9/45 → `alertInfo().guests.map(g=>g.dish)` 순서와 `f` 값.
- [ ] 점검 `'the alert shows only while the camp is off screen'`: `S.open=true; S.area='camp'` → 거짓; `S.area='hill'` → 참; `S.open=false` → 거짓.
- [ ] 점검 `'a guest warns once below a quarter'`: `S.tut=TUT.length; S.open=true; S.left=999`, 손님 `wait=12,wait0=45`로 `tickGuests(1)` 두 번 → `g.warned===true`, 경고 횟수 1(경고 함수를 세는 변수 `warnCount`로 확인).
- [ ] 구현: 위 함수. 칩은 흰 원 + `dishIcon` + 대기 고리(색 규칙은 지금 말풍선과 같다). 패널 안에서는 누를 수 없다.
- [ ] 확인 방법 1~4. 영업 중 언덕에서 미니게임을 열어 띠가 보이는 화면, 지도에서 띠를 눌러 돌아오는 화면 스크린샷. 가이드를 처음부터 끝까지 한 번 해서 이전과 같은지 본다(치트 속도 4×).
- [ ] 커밋: `영업 중 다른 구역에서 보는 손님 알림 띠 추가`
- [ ] 아티팩트 재게시(단계 ①) 후 사용자에게 해 볼 것을 알린다: 영업 중 다녀오는 긴장감이 재미있는지.

### Task 4: 캠핑장 넓히기 — 지도 배율

**Files:** Modify `output/prototype/site/index.html`

**Interfaces (Produces):**
- `S.wide`(0·1·2, 기본 0), `S.rank`(기본 1, 등급 창은 Task 7) — `fresh()`와 `migrate()`에. `VIEW = [1, 1/1.2, 1/1.4]`.
- `viewK()` → `S.area==='camp' ? 지금 배율 : 1`. 넓히기 직후 1초 동안은 이전 배율에서 새 배율로 보간한 값.
- `sx(x)` = `W/2 + (x-.5)*W*viewK()`, `sy(y)` = `H/2 + (y-.5)*H*viewK()`; 역변환 `ux(px)`, `uy(py)`.
- `zs(h)` = `h*viewK()`(지도 위 그림 크기).
- `viewBounds()` → `{x0,x1,y0,y1}`: 화면에 보이는 지도 좌표 범위(`wide=1`이면 −0.1~1.1, `wide=2`이면 −0.2~1.2).
- `BLUEPRINTS.wide1 = {name:'캠핑장 넓히기 1',wood:10,stone:6,cost:120,effect:'캠핑장이 넓어지고 테이블을 6개까지 놓아요',need:()=>S.builds.path,needText:'숲길을 닦으면 열려요'}`, `BLUEPRINTS.wide2 = {name:'캠핑장 넓히기 2',wood:16,stone:10,cost:250,effect:'더 넓어지고 테이블을 8개까지 놓아요',need:()=>S.wide>=1&&S.rank>=3,needText:'등급 3에 열려요'}`. 터가 없는 공사다: `build()` 완료 시 `S.builds[id]=true`와 함께 `S.wide`를 올리고 고양이는 `HOME`으로 간다.
- `TABLE_MAX = 8`, `TABLE_COST = [0,30,60,100,150,200,260,330]`, `tableCap()` → `S.ended ? [5,6,8][S.wide] : Math.min(5,S.star+1)`.

- [ ] 점검 `'with no widening the view is the identity'`: `sx(.3)===.3*W`, `sy(.7)===.7*H`, `zs(150)===150`, `ux(sx(.42))`≈`.42`.
- [ ] 점검 `'widening shrinks the map around its middle'`: `S.wide=2`(보간 끝난 상태) → `sx(.5)===W/2`, `sx(-.2)`≈`0`, `sx(1.2)`≈`W`, `zs(140)`≈`100`; `S.area='hill'`이면 `viewK()===1`.
- [ ] 점검 `'a guest bubble is tapped at its place on the widened screen'`(Review Focus): `guestAt(px,py)`(지도 누름에서 손님을 찾는 부분을 이 이름으로 빼낸다)에 대해 `S.wide=2`, 손님이 `(-.1,1.0)`에 `sit` → `guestAt(sx(-.1)+52, sy(1.0)-62)`가 그 손님, 70px 떨어진 곳은 `null`.
- [ ] 점검 `'the table cap grows only after the ending'`: `S.star=5` → 5; `S.ended=true; S.wide=1` → 6; `S.wide=2` → 8; `S.star=2; S.ended=false` → 3.
- [ ] 구현:
  - `drawMap`에서 지도 위에 놓이는 모든 것의 위치를 `sx/sy`로, 크기를 `zs`로 바꾼다: 배경, 터 건물, 행상, 테이블, 조리대, 고양이, 동료, 손님, 발자국 점선, 가구(Task 6).
  - 화면 기준 크기를 유지하는 것(위치만 `sx/sy`): 지점 아이콘과 배지, 출구 아이콘, 손님 말풍선과 대기 막대, "치우기" 알약, 가이드 화살표. HUD는 그대로.
  - 배경: `map_big` 그림이 있으면 지도 좌표 −0.2~1.2 사각형에 그린다. 없으면 `#5f9a4e`로 채우고 `map2`를 0~1 사각형에 그린다.
  - `pointerdown`의 지도 판정은 화면 좌표끼리 비교한다(`Math.hypot(x-sx(s.x), y-sy(s.y))`). 반경 값은 지금 숫자 그대로 둔다(Review Focus).
  - 손님이 들어오고 나가는 y는 `viewBounds().y1 + .06`. 캠핑장 쪽 숲길 출구와 `PLOTS.path`는 `x = viewBounds().x0 + .03`에 그린다.
  - 넓히기 완료 시 `viewAnim = {from, t:1}`로 1초 보간.
  - 치트: `넓히기 0/1/2` 버튼(`S.wide` 설정, `builds.wide1/2` 맞춤).
- [ ] 확인 방법 1~4. `S.wide=0` 스크린샷을 Task 3 끝 화면과 눈으로 비교(같아야 한다). `wide=2`에서 가장자리 테이블 손님 말풍선을 눌러 서빙되는지 손으로 확인.
- [ ] 커밋: `캠핑장 넓히기: 지도 배율과 넓히기 공사 추가`

### Task 5: 마당 칸, 가구 규칙, 분위기 팁

**Files:** Modify `output/prototype/site/index.html`

**Interfaces:**
- Consumes: `viewBounds`, `S.wide`(Task 4).
- Produces:
  - `FURN`: 설계 7.1 표 그대로. `{stool:{name:'통나무 의자',wood:2,stone:0,cost:10,mood:2,rank:1}, pot:{화분 1/1/10/2/1}, lantern:{랜턴 1/2/20/3/1}, logs:{장작더미 3/0/10/2/2}, fence:{나무 울타리 2/1/15/2/2}, bench:{벤치 4/1/30/4/3}, hearth:{돌 화덕 1/5/40/5/3}, parasol:{파라솔 4/2/60/6/4}}`.
  - `S.furn = []`(`{id,area,x,y,fine}`), `S.stock = {}`(`{id:{n,fine}}`), `S.cheatMood = 0` — `fresh()`와 `migrate()`에.
  - `GRID_HILL = {x0:.3,y0:.55,dx:.065,dy:.1,cols:6,rows:3}`.
  - `yardCells(area)` → `[{x,y}]`. `hill`: `GRID_HILL`의 18칸. `camp`: `GRID`의 24칸 + 넓어진 땅 칸.
    넓어진 땅 칸: `GRID`의 격자점을 같은 `dx`·`dy`로 `viewBounds()` 안쪽 0.03까지 이어 만든 점 가운데 `x<0 || y>1`인 것. 다음은 뺀다: `y<0`(위쪽), `x>1`(바다), 손님 길 `y>1 && .3<x<.7`, 숲길 `x<0 && .4<y<.6`.
  - `snapYard(area,x,y)` → 가장 가까운 칸.
  - `furnOk(area,x,y,skipIndex)` → 같은 구역의 다른 가구와 같은 칸이 아니고, 테이블 칸과 그 바로 위 칸(`y-dy`)이 아니다.
  - `tableOk(x,y,skipIndex)` → 기존 `placeOk`의 간격 규칙 + 가구가 있는 칸과 그 아래 칸(`y+dy`)이 아니다.
  - `moodOf(area)`: 구역의 가구를 종류별로 묶어 값(`mood + (fine?1:0)`) 큰 순으로 2개는 제값, 나머지는 `Math.floor(값/2)`. `camp`에는 `S.cheatMood`를 더한다.
  - `moodTip()` → `Math.min(20, moodOf('camp'))/100`.
  - `tipRateFor(q, tableIndex)` → 품질 팁(지금 식) + 모닥불 `.1` + `moodTip()` + `tableTip(tableIndex)`. `tableTip`은 이 Task에서 `0`을 돌려주는 함수로 두고 Task 7이 채운다.

- [ ] 점검 `'the yard is the hall grid until the camp is widened'`: `yardCells('camp').length===24`; `S.wide=1` 뒤 24보다 크고 모든 새 칸이 `x<0||y>1`; 손님 길·숲길·위쪽·바다 칸이 없다; `S.wide=2`는 `wide=1`보다 많다. `yardCells('hill').length===18`.
- [ ] 점검 `'mood halves from the third piece of a kind and counts careful work'`: 랜턴 3개(하나는 `fine`) → `4+3+1 = 8`; 의자 1개 추가 → `10`; `hill`의 가구는 `moodOf('camp')`에 안 들어간다.
- [ ] 점검 `'the mood tip stops at 20 percent and adds to the campfire'`: `S.cheatMood=50` → `moodTip()===.2`; `S.builds.campfire=true` → `tipRateFor(95,0)===.25+.1+.2`; 가구 없고 모닥불 없으면 `tipRateFor(95,0)===.25`(지금 값).
- [ ] 점검 `'furniture keeps off tables and the seat above them'`(Review Focus 포함): 테이블 `(.485,.64)` → `furnOk('camp',.485,.64)` 거짓, `furnOk('camp',.485,.54)` 거짓, `furnOk('camp',.355,.74)` 참. 가구가 `(.355,.74)`에 있으면 `tableOk(.355,.74)`·`tableOk(.355,.64)` 거짓. `hill`에서는 테이블 규칙이 걸리지 않는다.
- [ ] 구현: 위 함수와 데이터. `serveGuest`의 `tipRate` 계산을 `tipRateFor(plate.q, g.table)`로 바꾼다. `placeOk`를 `tableOk(place.x,place.y,place.i)`로 바꾼다. `snap`은 `snapYard('camp',…)`를 부른다. 정산 창에 `moodTip()>0`이면 `분위기 팁 +N%` 줄을 넣는다. HUD 별 알약 오른쪽 끝에 `♪ N`(캠핑장 분위기)을 `S.furn.length>0`일 때만 적는다.
- [ ] 확인 방법 1~3.
- [ ] 커밋: `배치 마당 칸·가구 규칙·분위기 팁 추가`

### Task 6: 가구 제작과 꾸미기 화면 — 단계 ② 마무리

**Files:** Modify `output/prototype/site/index.html`, `output/prototype/site/a/`(가구 그림이 있으면)

**Interfaces:**
- Consumes: `FURN`, `S.furn`, `S.stock`, `yardCells`, `snapYard`, `furnOk`, `tableOk`(Task 5), `sx/sy/zs`(Task 4).
- Produces:
  - `craft(id)`: 재료·돈을 내고 `startPanel(coop()?['coSaw']:['saw'], score=>addStock(id, score>=85))`.
  - `addStock(id, fine)`, `takeStock(id)` → `{id, fine}`(정성 들인 것부터 꺼낸다) 또는 `null`.
  - `furnCount(id)` → 놓인 수 + 보관함 수.
  - 꾸미기 상태는 기존 `place`를 넓힌다: `place = {mode:'decor', area, held:null | {kind:'table',i} | {kind:'furn',id,fine,from:index|-1}, x, y}`. 기존 테이블 사기(`startPlace(-1)`)와 옮기기는 그대로 두되 판정만 `tableOk`를 쓴다.
  - `startDecor(area)`, `decorPointer(x,y)`, `drawDecor()`, `endDecor()`.
  - `furnSprite(id)` → `'f_'+id`. 그림이 없으면 `FURN[id].name` 첫 글자를 적은 색 원으로 그린다.

- [ ] 점검 `'crafting pays once and puts the piece in the stock'`: `S.inv.wood=5;S.inv.stone=5;S.coins=100` → `craft('lantern')` 뒤 `finishStep(90)` 상당(패널 `done`을 직접 부름) → 나무 4·돌 3·80 G, `S.stock.lantern` `{n:1,fine:1}`; 70점이면 `fine:0`.
- [ ] 점검 `'placing, moving and putting back never changes the count'`(실패로 볼 것 4번): 랜턴 2개 보관 → 하나 놓기 → 옮기기 → 거두기 → 다시 놓기. 매 단계 `furnCount('lantern')===2`. 막힌 칸에 놓으려 하면 거절되고 수가 같다.
- [ ] 점검 `'decorating is shut while the shop is open'`: `S.open=true; startDecor('camp')` → `place===null`.
- [ ] 점검 `'a table cannot be put back in the stock'`: 꾸미기에서 테이블을 집고 거두기 → `S.tables.length` 불변, 테이블은 원래 자리.
- [ ] 구현:
  - 목공소 창: `S.builds.path`이면 "가구" 묶음(각 줄: 이름, 값, 분위기, 가진 수, `만들기` 버튼; `FURN[id].rank>S.rank`이면 `등급 N에 열려요`)과 `꾸미기` 버튼. `sheetNeed`에 `d.craft`, `d.decor`를 `workshop`으로 더한다.
  - 언덕: 마당 옆에 `꾸미기` 아이콘(지점과 같은 모양, 영업 중에는 흐리게).
  - 꾸미기 화면: 쓸 수 있는 칸을 흰 점으로 표시, 아래에 보관함 줄(가구 아이콘 + 수), 오른쪽 아래 초록 확인/빨강 취소(지금 위치), 집은 것이 가구이면 `거두기` 알약. 칸을 누르면 집은 것이 그 칸으로 간다. 초록은 놓기, 빨강은 원래 자리로. 아무것도 안 집은 상태의 빨강은 꾸미기 끝.
  - 놓인 가구는 `drawMap`의 `actors`에 넣어 y 순서로 그린다(`zs` 적용). 손님과 고양이의 길은 막지 않는다.
  - 치트: `가구 전부 지급`(종류마다 보관함 +2), `분위기 +10`.
- [ ] 확인 방법 1~4. 치트로 넓히기 1 + 가구 지급 → 새 땅에 가구와 테이블을 놓은 화면, 언덕 마당 화면 스크린샷. 휴대폰 크기(`resize_window` mobile, 가로)에서 칸이 눌리는지 본다.
- [ ] 커밋: `가구 제작과 꾸미기 화면 추가`
- [ ] 아티팩트 재게시(단계 ②) 후 사용자에게 알린다: 놓고 옮기는 조작이 손가락으로 편한지, 넓어진 화면에서 글자와 캐릭터 크기가 괜찮은지.

### Task 7: 캠핑장 등급, 테이블 리모델링, 쉼터, 두 번째 엔딩

**Files:** Modify `output/prototype/site/index.html`

**Interfaces:**
- Consumes: `moodOf`, `tipRateFor`, `tableTip`(Task 5), `BLUEPRINTS.wide2`(Task 4), `bpLocked`(Task 2).
- Produces:
  - `RANKS = [{rank:2,score:12,shift:150},{rank:3,score:30,shift:220},{rank:4,score:55,shift:300},{rank:5,score:85,shift:400}]`.
  - `S.best2`(엔딩 뒤 하루 최고 매출, 기본 0), `S.ended2`(두 번째 엔딩을 봤는지).
  - `TIERS = [null,{name:'원목',wood:4,stone:1,cost:40,rank:2,tip:.05,wait:8,score:3},{name:'파라솔',wood:6,stone:3,cost:90,rank:4,tip:.1,wait:15,score:6}]`; 테이블 `tier`(없으면 0).
  - `tableTip(i)`, `tableWait(i)` → `45 + wait`, `tableScore()` → 모든 테이블 `score` 합.
  - `facScore()` → `garden`·`campfire`·`tent`·`mushlog` 각 2, `wide1`·`wide2` 각 6, `shelter` 10.
  - `rankScore()` → `moodOf('camp') + moodOf('hill') + tableScore() + facScore()`.
  - `canRank()` → 다음 `RANKS` 항목이 있고 `rankScore()>=score && S.best2>=shift && !S.open`.
  - `rankUp()`, `rankSheet()`, `remodel(i)`, `ending2Sheet()`.
  - `PLOTS.shelter = {x:.5,y:.28,area:'hill'}`, `BLUEPRINTS.shelter = {name:'쉼터',wood:12,stone:8,cost:150,effect:'언덕에 쉴 곳이 생겨요',need:()=>S.rank>=4,needText:'등급 4에 열려요'}`.

- [ ] 점검 `'the rank score adds mood, tables and facilities'`: 시설 넷 + `wide1` → `facScore()===14`; 테이블 둘 중 하나 `tier:1` → `tableScore()===3`; 캠핑장 랜턴 1 + 언덕 의자 1 → `rankScore()===14+3+3+2`.
- [ ] 점검 `'a rank needs the score, a day's sales after the ending and a closed shop'`: `S.ended=true`, 점수 12, `S.best2=149` → 거짓; `150` → 참; `S.open=true` → 거짓; `rankUp()` 뒤 `S.rank===2`. `S.best=999`만으로는 참이 되지 않는다.
- [ ] 점검 `'sales before the ending do not count for the rank'`: `S.ended=false`에서 `cleanTable` 경로로 매출 → `S.best2===0`; `S.ended=true` 뒤 같은 매출 → `S.best2`가 오른다.
- [ ] 점검 `'a remodelled table tips more, waits longer and keeps its tier when moved'`: `S.rank=2`, 재료·돈 충분 → `remodel(0)` 뒤 `tier===1`, 나무 −4·돌 −1·−40 G; `tableTip(0)===.05`; `tableWait(0)===53`; 꾸미기로 옮긴 뒤에도 `tier===1`; `S.rank=1`이면 `remodel` 거절; `tier 1→2`는 `S.rank<4`에서 거절.
- [ ] 점검 `'the second ending comes once at rank 5'`: 등급 5로 올리면 `S.ended2===true`이고 창이 열린다. 다시 조건을 채워도 `canRank()`는 거짓.
- [ ] 구현:
  - `S.ended`이면 왼쪽 위 알약을 `캠핑장 등급 N · 점수 M`으로 바꾸고 누르면 `rankSheet()`. 창은 `starSheet`와 같은 모양: 점수 줄, 하루 매출 줄, 다음에 열리는 것, `등급 올리기` 버튼. `canRank()`일 때의 반짝임·안내는 지금 `canClaim()` 연출을 같이 쓴다.
  - `cleanTable`에서 `S.ended`이면 `S.best2=Math.max(S.best2,S.shift)`.
  - `spawnGuest`의 `wait`·`wait0`를 `tableWait(free)`로.
  - 목공소 테이블 줄에 `리모델링` 버튼 → 테이블을 고르는 화면(기존 `place.pick`과 같은 방식, `place={pick:true,remodel:true}`) → 고르면 값 확인 창 → `remodel(i)`. 테이블 그림은 `p_table_1`·`p_table_2`가 있으면 쓰고, 없으면 `p_table` 위에 색 띠(원목 갈색, 파라솔 주황)를 그린다.
  - `rankUp()`의 이야기 창: 등급마다 한 줄 + 열린 것 목록. 등급 5는 `ending2Sheet()`(지은 시설 수·놓인 가구 수·테이블 수 요약 + `마시멜로 굽기` 재사용).
  - 쉼터: `build('shelter')` 뒤 언덕 터에 `b_tent`를 임시 그림으로.
  - 치트: `등급 조건 채우기`(`S.cheatMood`와 `S.best2`를 다음 조건까지), `등급 올리기`.
  - `drawDebug`에 등급 줄: `등급 N · 점수 a(분위기 b + 테이블 c + 시설 d) · 엔딩 뒤 최고 매출`.
- [ ] 확인 방법 1~4. 치트로 등급 1→5를 올리며 열리는 것(리모델링, 넓히기 2, 쉼터, 파라솔)을 확인하고 두 번째 엔딩 화면 스크린샷.
- [ ] 커밋: `캠핑장 등급·테이블 리모델링·쉼터·두 번째 엔딩 추가`

### Task 8: 저장 호환, 전체 점검, 기록 — 단계 ③ 마무리

**Files:** Modify `output/prototype/site/index.html`, `Project_sources/12-CAMPING_RESTAURANT_DESIGN.md`, `docs/superpowers/specs/…-design.md`

- [ ] 점검 `'an old save loads with the new fields filled'`(Review Focus): Task 0 이전 모양의 저장 객체(`area`·`furn`·`stock`·`rank`·`best2`·`wide`·`cheatMood`·`letter` 없음, 테이블에 `tier` 없음, `nodes`에 `bigwood`·`rubble` 없음)를 `applyState(migrate(o))` → 던지지 않고 `S.area==='camp'`, `S.furn.length===0`, `S.rank===1`, `S.wide===0`, `S.nodes.bigwood===3`, `tableTip(0)===0`.
- [ ] 점검 `'save and load round-trips the new state'`: 가구·등급·넓히기·리모델링이 있는 상태에서 `CHEAT.save()` → `CHEAT.reset()` → `CHEAT.load()` → `rankScore()`와 `S.furn`이 같다. 불러온 뒤 `trip===null`, `S.area`는 저장한 값이되 고양이는 그 구역의 시작 자리.
- [ ] 점검 `'before the ending nothing new is reachable'`: 가이드를 건너뛴 ★4 상태에서 `exitsOpen().length===0`, 목공소 창 HTML에 `가구`·`리모델링`·`넓히기` 글자가 없다(잠긴 설계도 줄 `숲길 닦기`는 보여도 된다), `tableCap()===5`.
- [ ] `migrate`에 빠진 항목을 채워 통과시킨다.
- [ ] 전체 확인: `?selftest=1` `fail:0`, 콘솔 오류 없음. 처음부터 치트 없이 가이드 → 치트 속도 8×로 ★5 → 엔딩 → 편지 → 숲길 → 넓히기 1 → 가구 → 등급 2까지 한 번 이어서 해 본다.
- [ ] `Project_sources/12-CAMPING_RESTAURANT_DESIGN.md` 끝에 "엔딩 이후 확장(프로토타입, 2026-11-15)" 절을 더한다: 설계 문서 경로, 넣은 것, 수치가 [가설]이라는 것, 확인한 것과 못 한 것(실제 휴대폰 조작, 한 기기 2명 두 손가락). 본체에는 아직 없다고 적는다. 13번 활용 기록은 재미스미스 기능을 쓰지 않았으므로 갱신하지 않는다.
- [ ] 플레이하며 바꾼 수치가 있으면 설계 문서의 표를 고친다.
- [ ] 커밋: `엔딩 이후 확장: 저장 호환과 기획서 기록`
- [ ] 아티팩트 재게시(단계 ③) 후 사용자에게 알린다: 엔딩 뒤에도 할 일이 이어지는지, 등급 조건 수치가 맞는지.
