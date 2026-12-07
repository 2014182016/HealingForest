// 봇 관전 (watch bot) for camp3d_game.html — Single Play from a new game to the eight-neighbour ending, with no cheats.
// Opened from the main screen's "Watch Bot" button or with ?bot=1 in the address. Needs v2bot_measure.js (the decision maker).
//
// What is different from the measurement run (v2bot_measure.js alone):
//   - the game runs in its own frame loop and is drawn on screen (no stepping of update() in chunks);
//   - every mini-game is PLAYED: HAND reads what the screen shows (the panel's own state) and sends touches through the game's
//     panelPointer, the same function a finger on the canvas reaches; the marks come from the game's own judging;
//   - trees are cut by a touch on the tree's place on the screen (clearAt), not by editing the state;
//   - the hall re-pack (moving tables by setting their coordinates) is off (repack:false);
//   - CH (the cheat switches) is never touched; WATCH checks every frame that all of them are off and pauses if one is on.
// The view speed (×1 … ×8) only runs the game's own update() that many times per frame — the same rules, a faster clock.
(function () {
  if (window.WATCH) return;
  const rr = (a, b) => a + Math.random() * (b - a);

  // ---------------------------------------------------------------- the hand: mini-games played by touch
  const HAND = window.HAND = {
    id: 'bot', isDown: false, x: W / 2, y: H / 2, until: 0, st: {}, key: null, trail: [],
    down(x, y) { if (this.isDown) this.up(); this.x = x; this.y = y; this.isDown = true; panelPointer('down', x, y, this.id); if (!panel || !panel.ptrs[this.id]) this.isDown = false; this.mark() },
    move(x, y) { if (!this.isDown) return; this.x = x; this.y = y; panelPointer('move', x, y, this.id); this.mark() },
    up() { if (!this.isDown) return; this.isDown = false; if (panel) panelPointer('up', this.x, this.y, this.id) },
    tap(x, y) { this.down(x, y); this.up() },
    mark() { this.trail.push({ x: this.x, y: this.y, t: performance.now() }); if (this.trail.length > 24) this.trail.shift() },
    wait(s) { this.until = panel.t + s },
    tick() {
      const p = panel; if (!p || p.remote) return;
      const key = p.steps.join() + '#' + p.i + '#' + p.phase;
      if (key !== this.key) { // a new step or a new phase: forget the old plan, lift the finger
        if (this.key && this.key.endsWith('#play') && p.phase === 'result') WATCH.stepDone(p);
        if (this.isDown) { this.isDown = false; delete p.ptrs[this.id] }
        this.key = key; this.st = {}; this.until = 0; this.at = now + rr(.6, 1.1);
      }
      if (p.phase === 'intro' || p.phase === 'result') { // read the card, then tap it (the game also moves on by itself)
        if (now >= this.at) { this.at = now + 9; panelPointer('down', W / 2, H * .6, this.id); if (panel) panelPointer('up', W / 2, H * .6, this.id) }
        return;
      }
      if (now - p.pt < .3) return; // the game does not take a touch in the first moment of a step
      if (this.isDown && !p.ptrs[this.id]) this.isDown = false; // a touch the game did not take
      if (p.freeze > 0) return;
      const K = PLAY[p.d.kind] || (p.d.mode && PLAY[p.d.kind + ':' + p.d.mode]);
      const f = PLAY[p.d.kind + ':' + p.d.mode] || K;
      if (!f) { if (!this.st.warned) { this.st.warned = 1; WATCH.log('이 미니게임(' + p.d.kind + ')은 봇이 할 줄 몰라요 · 직접 해 주세요') } return }
      if (p.t < this.until) return;
      f(p, p.k, p.d, this.st, this);
    }
  };

  // One function per kind of step (the single-player ones; Single Play never opens a co-op step). Each looks only at what the
  // step draws (positions, bars, rings, arrows) and answers with touches, with a human's reaction time and a little aim noise.
  const PLAY = {
    // 작살 낚시: a shadow swims across; tap its middle once it is well inside the water
    'taps:move'(p, k, d, s, h) {
      const o = k.ts[0]; if (!o) return;
      if (!s.o || s.o !== o) { s.o = o; s.at = p.t + rr(.35, .8) }
      if (p.t >= s.at && o.x > W * .18 && o.x < W * .82) { const lead = o.dir * o.v * .03; h.tap(o.x + lead + rr(-18, 18), o.yy + rr(-14, 14)); h.wait(.3) }
    },
    // 조개 줍기: a clam peeks out; tap it soon after
    'taps:pop'(p, k, d, s, h) {
      for (const o of k.ts) { if (!o.at) o.at = o.born + rr(.22, .5); if (p.t >= o.at) { h.tap(o.x + rr(-15, 15), o.y + rr(-15, 15)); h.wait(.12); return } }
    },
    // 허브 따기: a leaf glows yellow when ripe; tap it while it glows
    'taps:ripe'(p, k, d, s, h) {
      for (const o of k.ts) { const st = KIND.taps.leaf(o, p.t, d); if (o.want == null) o.want = rr(.15, .55);
        if (st.st === 'ripe' && st.g >= o.want) { h.tap(o.x + rr(-12, 12), o.y + rr(-12, 12)); h.wait(.1); return } }
    },
    // 돌 다듬기: tap when the shrinking ring lies on the yellow dot
    'taps:ring'(p, k, d, s, h) {
      const o = k.ts[0]; if (!o || p.t < o.born) return;
      if (o.at == null) o.at = o.born + d.life * rr(.94, 1.04);
      if (p.t >= o.at) { h.tap(o.x + rr(-10, 10), o.y + rr(-10, 10)); h.wait(.2) }
    },
    // 생선 손질: draw along each dotted line, top to bottom
    'swipe:line'(p, k, d, s, h) {
      const g = d.lines[k.i]; if (!g) return;
      const x0 = g[0] * W, y0 = g[1] * H, x1 = g[2] * W, y1 = g[3] * H;
      if (!h.isDown) { s.u = 0; s.n = rr(-6, 6); return h.down(x0 + rr(-6, 6), y0 + rr(-6, 6)) }
      s.u = Math.min(1, s.u + .18); h.move(x0 + (x1 - x0) * s.u + s.n * s.u, y0 + (y1 - y0) * s.u);
      if (s.u >= 1) { h.up(); h.wait(rr(.25, .5)) }
    },
    // 마시멜로 굽기: a quick flick upward
    'swipe:power'(p, k, d, s, h) {
      const x = W * d.pos[0], y = H * d.pos[1], dir = d.dir === 'down' ? 1 : -1;
      if (!h.isDown) { s.n = 0; return h.down(x + rr(-10, 10), y - dir * 60) }
      s.n++; h.move(x + rr(-6, 6), y - dir * 60 + dir * 140 * s.n);
      if (s.n >= 2) { h.up(); h.wait(rr(.35, .6)) }
    },
    swipe(p, k, d, s, h) { return d.judge === 'power' ? PLAY['swipe:power'](p, k, d, s, h) : PLAY['swipe:line'](p, k, d, s, h) },
    // 모래 쓸어 내기: long strokes back and forth over the sand
    'rub:sweep'(p, k, d, s, h) {
      const a = d.area, x0 = a[0] * W, x1 = a[2] * W, rows = [a[1] + (a[3] - a[1]) * .17, (a[1] + a[3]) / 2, a[3] - (a[3] - a[1]) * .17].map(v => v * H);
      if (!h.isDown) { s.r = 0; s.dir = 1; return h.down(x0, rows[0]) }
      let x = h.x + s.dir * 75, y = rows[s.r];
      if (x > x1 || x < x0) { s.dir = -s.dir; s.r = (s.r + 1) % rows.length; x = clamp(x, x0, x1) }
      h.move(x, y + rr(-8, 8));
    },
    // 당근 물주기: hold the can over each sprout until the water reaches the green mark, then move on
    'rub:fill'(p, k, d, s, h) {
      const i = k.done.findIndex(v => !v), y = H * d.pos[1] - 60;
      if (i < 0) { if (h.isDown) { h.move(W - 40, y); h.up() } return }
      if (!h.isDown) return h.down(k.xs[i], y);
      if (Math.abs(h.x - k.xs[i]) > 60) return h.move(k.xs[i], y);
      if (s.want == null || s.for !== i) { s.for = i; s.want = rr(.98, 1.12) }
      if (k.f[i] >= s.want) { const nx = i < 2 ? k.xs[i + 1] : W - 30; h.move(nx, y) }
    },
    // 당근 줄다리기: pull up while the soil is loose (green), let go while it grips
    tug(p, k, d, s, h) {
      const gx = W * d.pos[0], gy = H * d.pos[1] - k.prog * 190 - 40;
      const sp = p.ptrs[h.id]; if (h.isDown && sp && !sp.grab) { h.up(); h.wait(rr(.15, .3)); return } // a carrot came out (or the grip broke): take a new hold
      if (k.st !== 'loose' || p.t < k.lock) { if (h.isDown) { h.up(); h.wait(rr(.1, .25)) } return }
      if (!h.isDown) return h.down(gx + rr(-20, 20), gy + rr(-10, 10));
      h.move(h.x + rr(-3, 3), h.y - rr(14, 22));
      if (h.y < 60) h.up();
    },
    // 버섯 꺾어 따기: flick the way each arrow points, in order
    seq(p, k, d, s, h) {
      if (p.t < k.t0) return;
      const dir = k.arr[k.j]; if (dir == null) return;
      const V = [[-1, 0], [1, 0], [0, -1], [0, 1]][dir], ok = Math.random() > .04 ? V : [-V[0], -V[1]];
      const x = W * d.pos[0], y = H * d.pos[1];
      h.down(x, y); h.move(x + ok[0] * 110, y + ok[1] * 110); h.up(); h.wait(rr(.22, .45));
    },
    // 도끼질: hold to raise the axe, let go when the needle is in the green
    charge(p, k, d, s, h) {
      if (k.fall != null) return;
      if (!h.isDown) { if (p.t - k.hit < .35) return; s.at = k.z + rr(-.035, .035); return h.down(W / 2, H * .6) }
      if (!k.hold) { h.up(); return } // the press came too early and was not taken
      if (k.c >= s.at) { h.up(); h.wait(rr(.3, .6)) }
    },
    // 바위 깨기: tap as the pickaxe passes over each crack
    sweep(p, k, d, s, h) {
      if (k.end != null) return;
      for (const o of k.ts) { if (o.st || o.side !== 'me') continue; if (o.lag == null) o.lag = rr(-.012, .022);
        if ((k.u - o.u) * k.dir >= o.lag) { h.tap(W / 2, H * .56); h.wait(.08); return } }
    },
    // 판자 켜기: push the saw, turn around inside the green band
    shake(p, k, d, s, h) {
      if (!h.isDown) { s.dir = 1; s.x0 = W / 2 - 170; s.pre = 1; return h.down(s.x0, H * .5) }
      if (s.pre) { s.pre = 0; return h.move(h.x + 30, h.y) } // the first 24 px set the direction
      const need = d.judge === 'len' ? k.need + rr(-d.len * .06, d.len * .06) : 260;
      if (k.cur < need - 1) { h.move(h.x + s.dir * Math.min(70, need - k.cur + 2), h.y); return }
      s.dir = -s.dir; h.move(h.x + s.dir * 45, h.y); // turning back 45 px ends the stroke where it is
    },
    // 생선 굽기: keep the pan over the wandering flame
    follow(p, k, d, s, h) {
      if (!h.isDown) return h.down(k.x, H * .56);
      const target = KIND.follow.hot(p, k, d) + (s.err = (s.err || 0) * .9 + rr(-6, 6)), step = clamp(target - k.x, -55, 55);
      h.move(h.x + step * rr(.7, .95), h.y);
    },
    // 조개 수프 끓이기: stir the ladle back and forth over each clam that bobs up
    stir(p, k, d, s, h) {
      const o = k.sp.filter(o => !o.dead).sort((a, b) => a.born - b.born)[0];
      if (!o) return;
      if (!h.isDown) return h.down(o.x, o.y + 36);
      s.ph = (s.ph || 0) + 1; h.move(o.x + (s.ph % 2 ? 38 : -38) + rr(-6, 6), o.y + 36 + rr(-8, 8));
    },
    // 당근 밀어 썰기: drag the carrot until the dotted mark is under the knife, let go
    align(p, k, d, s, h) {
      const m = d.marks[k.i]; if (m == null) return;
      const goal = -m + (s.n == null ? (s.n = rr(-7, 7)) : s.n);
      if (!h.isDown) return h.down(W / 2 - 250, H * .6);
      const diff = goal - k.off;
      if (Math.abs(diff) > 1.5) return h.move(h.x + clamp(diff, -60, 60), h.y);
      h.up(); s.n = null; h.wait(rr(.25, .45));
    },
    // 당근 석쇠구이: roll it when the needle reaches the dark green
    timing(p, k, d, s, h) {
      if (p.t - k.flip < .4) return; const hh = KIND.timing.h(p, k);
      if (s.c !== k.c) { s.c = k.c; s.want = rr(.73, .83) }
      if (hh >= s.want) { h.tap(W / 2, H * .5); h.wait(.2) }
    },
    // 구불구불 꼬치 꿰기: one stroke along the wavy line from the left ring
    trace(p, k, d, s, h) {
      const x0 = W * .24;
      if (!h.isDown) { return h.down(x0 + rr(-8, 8), KIND.trace.y(k, x0) + rr(-8, 8)) }
      const x = Math.min(W * .77, h.x + 26); h.move(x, KIND.trace.y(k, x) + rr(-9, 9));
      if (x >= W * .76) { h.up(); h.wait(rr(.3, .5)) }
    },
    // 꼬치 여러 개 굽기: tap each skewer when it is done (turn it, then take it off)
    juggle(p, k, d, s, h) {
      for (const o of k.s) { if (o.off || p.t - o.flip < .4) continue; if (o.want == null || o.wantSide !== o.side) { o.wantSide = o.side; o.want = rr(.74, .82) }
        if (o.h >= o.want) { h.tap(W / 2 - 70, o.y); h.wait(.15); return } }
    },
    // 솥에 재료 올리기: drag each ingredient onto its own outline
    place(p, k, d, s, h) {
      const o = s.it || k.it.find(o => !o.ok); if (!o) return;
      if (!h.isDown) { s.it = o; s.u = 0; return h.down(o.x, o.y) }
      s.u = Math.min(1, s.u + .2); const tx = o.sx + rr(-8, 8), ty = o.sy + 50 + rr(-8, 8);
      h.move(h.x + (tx - h.x) * s.u, h.y + (ty - h.y) * s.u);
      if (s.u >= 1) { h.up(); s.it = null; h.wait(rr(.2, .4)) }
    },
    // 솥밥 뜸 들이기: hold to let steam out, let go to build it up; keep the needle in the band
    hover(p, k, d, s, h) {
      const tg = KIND.hover.target(p, k, d), band = d.band * .35;
      if (k.v > tg + band && !h.isDown) h.down(W / 2, H * .55);
      else if (k.v < tg - band && h.isDown) h.up();
    }
  };
  PLAY.taps = (p, k, d, s, h) => (PLAY['taps:' + d.mode] || (() => {}))(p, k, d, s, h);
  PLAY.rub = (p, k, d, s, h) => PLAY[d.mode === 'fill' ? 'rub:fill' : 'rub:sweep'](p, k, d, s, h);

  // ---------------------------------------------------------------- the watch screen
  const KO = { // the decision maker's notes, in words for the viewer
    tr(m) {
      const nb = id => (typeof NB !== 'undefined' && NB[id] ? NB[id].name : id), bd = t => (typeof BLD !== 'undefined' && BLD[t] ? BLD[t].name : t), r = [];
      let x;
      if ((x = m.match(/^★(\d) claimed/))) return '⭐ 별 ' + x[1] + '개를 받았어요';
      if (m === 'day starts') return '— ' + S.day + '일째 아침 —';
      if (m.startsWith('open (guide)')) return '가이드 따라 영업을 시작해요';
      if (m.startsWith('open ·')) return '재료를 다 모았어요 · 영업 시작';
      if (m.startsWith('close by hand')) return '손님이 다 갔어요 · 영업 마감';
      if (m.startsWith('settle · sales')) { x = m.match(/sales (\d+) G · guests (\d+) · rep (\d+)/); return x ? '하루 정산 · 매출 ' + x[1] + ' G · 손님 ' + x[2] + '명 · 평점 ' + x[3] : '하루 정산' }
      if (m.startsWith('buy table')) return '목공소에서 테이블을 사요';
      if (m.startsWith('place table')) return '테이블을 놓아요';
      if (m.startsWith('build garden')) return '텃밭을 지어요';
      if ((x = m.match(/^place (\w+)/))) return bd(x[1]) + '을(를) 놓아요';
      if ((x = m.match(/^buy (spear|axe|pick|can|knife|\w+)$/))) return '도구를 새로 사요 (' + x[1] + ')';
      if (m.startsWith('buy rice')) return '행상에게서 쌀을 사요';
      if (m.startsWith('buy clearing saw')) return '목공소에서 개간 톱을 사요';
      if ((x = m.match(/^clearing (\d+) trees/))) return '톱으로 나무 ' + x[1] + '그루를 베요';
      if (m.startsWith('cleared')) return '나무를 다 베었어요';
      if (m.startsWith('a tree would not fall')) return '안 베어지는 나무는 건너뛰어요';
      if ((x = m.match(/^arrive (\w+)/))) return '🧳 여행자 ' + nb(x[1]) + '이(가) 머물기 시작했어요';
      if ((x = m.match(/^settle (\w+) day/))) return '🏡 ' + nb(x[1]) + '이(가) 집터를 정했어요';
      if ((x = m.match(/^settle call (\w+)/))) return nb(x[1]) + '에게 집터를 정해 줘요';
      if ((x = m.match(/^move-in (\w+)/))) return '🎉 ' + nb(x[1]) + '이(가) 이웃으로 입주했어요';
      if (m.startsWith('all ')) return '🎉 이웃 여덟 명이 모두 입주했어요';
      if (m.startsWith('ending sheet')) return '🌟 별 다섯 엔딩 · 마시멜로를 구워요';
      if (m.startsWith('eight-neighbour')) return '🌟 이웃 여덟 명 엔딩';
      if (m.startsWith('guide ends')) return '가이드를 마쳤어요';
      if (m.startsWith('story window')) return '📖 할머니의 수첩 · 목표: 빈 집터 여덟 곳에 이웃 맞기';
      if (m.startsWith('first-neighbour window')) return '🏡 첫 이웃 수달 · 이웃 1 / 8';
      if (m.startsWith('open the neighbour book')) return '수첩을 열어 첫 여행자 카드를 봐요';
      if (m.startsWith('ghost started')) return '놓을 자리를 옮겨요';
      if (m.startsWith('build failed')) return '건설 게임을 통과하지 못했어요 · 다시';
      if (m.startsWith('NO SITE')) return '⚠ 지을 자리를 못 찾았어요';
      if (m.startsWith('STALL')) return '⚠ 더 진행하지 못하고 멈췄어요';
      if (m === 'start') return '새 게임 시작';
      return null; // notes kept out of the viewer's list (diagnostics)
    }
  };
  const css = `#wb{position:absolute;right:8px;top:8px;z-index:6;width:300px;max-height:calc(100% - 16px);overflow:auto;background:#1f3a2be8;color:#fff3d6;
    border-radius:12px;padding:10px 12px;font:13px/1.45 var(--body,sans-serif);box-shadow:0 4px 18px #0006}
    #wb h3{margin:0 0 4px;font-size:15px;display:flex;justify-content:space-between;align-items:center;gap:6px}
    #wb .ok{font-size:12px;background:#3fae3f;color:#fff;border-radius:8px;padding:1px 7px}#wb .ok.bad{background:#b9472a}
    #wb .ph{display:flex;gap:3px;margin:6px 0}#wb .ph span{flex:1;text-align:center;font-size:11px;padding:3px 0;border-radius:6px;background:#ffffff1c}
    #wb .ph span.on{background:#ffd84a;color:#3a2718;font-weight:700}#wb .ph span.done{background:#7be06a55}
    #wb .now{background:#ffffff14;border-radius:8px;padding:6px 8px;margin:6px 0;font-size:14px;min-height:20px}
    #wb .st{display:grid;grid-template-columns:1fr 1fr;gap:2px 10px;font-size:12.5px}
    #wb ol{margin:6px 0 0;padding:0;list-style:none;font-size:12.5px;max-height:190px;overflow:auto}#wb ol li{padding:2px 0;border-top:1px solid #ffffff14}
    #wb ol li b{color:#ffd84a;font-weight:600;margin-right:4px}
    #wb .sp{display:flex;gap:4px;margin-top:6px}#wb .sp button{flex:1;min-height:30px;border:0;border-radius:8px;background:#ffffff22;color:#fff3d6;font:600 13px var(--body,sans-serif);cursor:pointer}
    #wb .sp button[aria-pressed=true]{background:#ffd84a;color:#3a2718}
    #wb .end{background:#ffd84a;color:#3a2718;border-radius:8px;padding:8px;margin-top:6px;font-size:13px}
    #wb.min ol,#wb.min .st,#wb.min .ph{display:none}
    #wb.mg{width:230px;opacity:.92}#wb.mg ol,#wb.mg .st,#wb.mg .ph,#wb.mg #wbend{display:none}#wb .x{background:none;border:0;color:#fff3d6;font-size:16px;cursor:pointer;min-width:28px;min-height:28px}
    body.m #wb{width:240px;font-size:12px}`;
  const PHASES = ['가이드', '별 1~5', '엔딩', '이웃 1~8', '완료'];

  const WATCH = window.WATCH = {
    speed: 1, log0: 0, lines: [], scores: [], t0: performance.now(), cheat: false,
    log(t) { this.lines.unshift({ d: S.day, t }); if (this.lines.length > 80) this.lines.pop(); this.dirty = true },
    stepDone(p) { const st = STEPS[p.steps[p.i]], sc = Math.round(p.score); this.scores.push(sc); this.log('🎮 ' + st.title + ' · ' + sc + '점 (' + GR(sc)[0] + ')') },
    phase() {
      if (window.BOT && BOT.done && !BOT.err) return 4;
      if (S.ext) return 3; if (S.star >= 5 || endingGate) return 2; if (S.tut < TUT.length) return 0; return 1;
    },
    doing() {
      if (window.BOT && BOT.done) return BOT.err ? '멈췄어요 · ' + (BOT.err === 'stalled' ? '진행이 막혔어요' : BOT.err) : '끝까지 다 했어요';
      if (panel) return '🎮 미니게임 · ' + STEPS[panel.steps[panel.i]].title + (panel.phase === 'play' ? ' (' + (KIND[panel.d.kind].prog ? KIND[panel.d.kind].prog(panel, panel.k, panel.d) : '') + ')' : '');
      if (place && place.mode === 'clear') return '🪚 톱으로 나무를 베는 중 · 톱 ' + (S.saw || 0) + '번 남음';
      if (place) return '🔨 ' + (BLD[place.type] ? BLD[place.type].name : place.type === 'table' ? '테이블' : place.type) + ' 놓을 자리 고르는 중';
      if (!sheet.hidden) { const h = sheet.querySelector('h2'); return '📋 ' + (h ? h.textContent : '창') }
      if (cat.path) return '🐾 걸어가는 중';
      if (S.open) { const w = guests.filter(g => g.state === 'sit').length; return '🌙 밤 영업 · 앉은 손님 ' + w + ' · 만든 접시 ' + S.plates.length }
      return '☀️ 낮 · 다음 할 일을 고르는 중';
    },
    build() {
      const st = document.createElement('style'); st.textContent = css; document.head.appendChild(st);
      const el = this.el = document.createElement('div'); el.id = 'wb';
      el.innerHTML = `<h3><span>🤖 봇 관전</span><span class="ok" id="wbok">치트 꺼짐</span><button class="x" id="wbmin" aria-label="접기">–</button></h3>
        <div class="ph" id="wbph">${PHASES.map(n => '<span>' + n + '</span>').join('')}</div><div class="now" id="wbnow"></div>
        <div class="st" id="wbst"></div><div class="sp" id="wbsp">${[0, 1, 2, 4, 8].map(v => `<button data-v="${v}">${v ? '×' + v : '⏸'}</button>`).join('')}</div>
        <div id="wbend"></div><ol id="wblog"></ol>`;
      document.getElementById('stage').appendChild(el);
      el.querySelector('#wbsp').addEventListener('click', e => { const b = e.target.closest('button'); if (b) this.setSpeed(+b.dataset.v) });
      el.querySelector('#wbmin').addEventListener('click', () => el.classList.toggle('min'));
      this.setSpeed(1);
    },
    setSpeed(v) { this.speed = v; for (const b of this.el.querySelectorAll('#wbsp button')) b.setAttribute('aria-pressed', +b.dataset.v === v) },
    cheatsOn() { return Object.keys(CH).filter(k => k === 'speed' ? CH.speed !== 1 : k === 'level' ? !!CH.level : CH[k] === true) },
    ui() {
      const on = this.cheatsOn(), ok = this.el.querySelector('#wbok');
      if (on.length) { if (!this.cheat) { this.cheat = true; this.setSpeed(0); this.log('⚠ 치트가 켜졌어요 (' + on.join(', ') + ') · 관전을 멈췄어요') } ok.textContent = '치트 켜짐!'; ok.classList.add('bad') }
      else { this.cheat = false; ok.textContent = '치트 꺼짐'; ok.classList.remove('bad') }
      const ph = this.phase(); [...this.el.querySelectorAll('#wbph span')].forEach((s, i) => { s.className = i < ph ? 'done' : i === ph ? 'on' : '' });
      this.el.classList.toggle('mg', !!panel); // small during a mini-game, which uses the whole width
      this.el.querySelector('#wbnow').textContent = this.doing();
      const nbN = typeof nbCount === 'function' && S.nb ? nbCount() : 0, game = window.BOT ? Math.round(now - BOT.t0) : 0, real = Math.round((performance.now() - this.t0) / 1000);
      const avg = this.scores.length ? Math.round(this.scores.reduce((a, b) => a + b, 0) / this.scores.length) : '-';
      this.el.querySelector('#wbst').innerHTML = [['일차', S.day + '일째'], ['별', '★' + S.star], ['돈', S.coins + ' G'], ['평점', S.rep],
        ['이웃 입주', nbN + ' / 8'], ['미니게임', this.scores.length + '판 · 평균 ' + avg], ['이웃이 대신', Object.values(this.hand || {}).reduce((a, b) => a + b, 0) + '번'], ['게임 시간', fmt(game)], ['실제 시간', fmt(real)]].map(r => `<span>${r[0]}</span><b>${r[1]}</b>`).join('');
      if (window.BOT) { // new notes from the decision maker
        while (this.log0 < BOT.log.length) { const raw = BOT.log[this.log0++].replace(/^[\d.]+s d\d+ /, ''), t = KO.tr(raw); if (t) this.log(t) }
        if (BOT.done && !this.ended) { this.ended = true; this.summary() }
      }
      if (this.dirty) { this.dirty = false; this.el.querySelector('#wblog').innerHTML = this.lines.slice(0, 40).map(l => `<li><b>${l.d}일</b>${l.t}</li>`).join('') }
    },
    summary() {
      const B = BOT, rows = [];
      for (let i = 1; i <= 5; i++) if (B['star' + i] != null) rows.push('★' + i + ' · ' + B['star' + i + 'Day'] + '일째 (' + fmt(B['star' + i]) + ')');
      if (B.nbd.otter && B.nbd.otter.settle != null) rows.push('첫 이웃 수달 정착 · ' + B.nbd.otter.settle + '일째');
      for (const id of NB_ORDER) { const r = B.nbd[id]; if (r && r.movein != null) rows.push(NB[id].name + ' 입주 · ' + r.movein + '일째') }
      const head = B.err ? '⚠ 여기서 멈췄어요: ' + (B.err === 'stalled' ? '같은 상태가 며칠째 이어졌어요 (지을 자리 없음 등)' : B.err) : '🎉 끝 · ' + S.day + '일째 · 게임 시간 ' + fmt(Math.round(now - B.t0));
      this.el.querySelector('#wbend').innerHTML = `<div class="end"><b>${head}</b><br>${rows.join('<br>')}<br>이웃이 대신 한 일 ${Object.values(this.hand || {}).reduce((a, b) => a + b, 0)}번<br>미니게임 ${this.scores.length}판 · 평균 ${this.scores.length ? Math.round(this.scores.reduce((a, b) => a + b, 0) / this.scores.length) : '-'}점 · 치트 사용 없음</div>`;
      this.log(B.err ? '⚠ 관전 종료 (멈춤)' : '🎉 관전 종료 · 처음부터 이웃 여덟 명까지 완주');
    },
    // the finger, drawn over the mini-game (the bot's touches) and the tap on a tree
    drawHand() {
      const h = HAND, n = performance.now();
      ctx.save(); ctx.lineCap = 'round';
      for (let i = 1; i < h.trail.length; i++) { const a = h.trail[i - 1], b = h.trail[i], age = (n - b.t) / 400; if (age > 1 || b.t - a.t > 200) continue; ctx.strokeStyle = 'rgba(255,216,74,' + (1 - age) * .7 + ')'; ctx.lineWidth = 10 * (1 - age) + 2; ctx.beginPath(); ctx.moveTo(a.x, a.y); ctx.lineTo(b.x, b.y); ctx.stroke() }
      const last = h.trail[h.trail.length - 1];
      if (last && n - last.t < 700 || h.isDown) { ctx.fillStyle = h.isDown ? '#ffd84acc' : '#ffffff88'; ctx.strokeStyle = '#3a2718'; ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(h.x, h.y, h.isDown ? 22 : 16, 0, 7); ctx.fill(); ctx.stroke() }
      ctx.restore();
    },
    drawTap() {
      const t = window.BOT && BOT.tap; if (!t || now - t.t > .5) return; const a = (now - t.t) / .5;
      ctx.save(); ctx.strokeStyle = 'rgba(255,216,74,' + (1 - a) + ')'; ctx.lineWidth = 5; ctx.beginPath(); ctx.arc(t.x, t.y, 16 + a * 30, 0, 7); ctx.stroke(); ctx.restore();
    },
    start() {
      if (GM !== 'single') setGM('single'); // (a saved Single game is set aside: the bot plays a new one)
      applyState(fresh()); MODE = 'solo'; titleEl.hidden = true; closeSheet(); lookAt(.5, .5);
      for (const k of Object.keys(CH)) if (k !== 'speed' && k !== 'level' && typeof CH[k] === 'boolean' && CH[k]) CH[k] = false; // start clean (a cheat from an earlier session)
      CH.speed = 1; CH.level = 0;
      if (!this.el) this.build();
      this.t0 = performance.now(); this.lines = []; this.scores = []; this.log0 = 0; this.ended = false; this.hand = {};
      // the decision maker first: it wraps update() so that it acts after every game step (the view speed below repeats that pair)
      startBot({ target: 5, ext: 8, speed: 1, hand: true, toEnding: true, repack: false, think: 1, placeTime: 2.5, cap: 40000 });
      // view speed: the game's own update() run N times per frame (0 = paused)
      if (!this.wrapped) {
        this.wrapped = true;
        const u = window.update; window.update = function (dt) { const n = WATCH.speed; for (let i = 0; i < n; i++) u(dt) };
        const dp = window.drawPanel; window.drawPanel = function () { dp(); WATCH.drawHand() };
        const dg = window.drawGuide; window.drawGuide = function () { dg(); WATCH.drawTap() };
        const nd = window.nbDid; window.nbDid = function (id) { nd(id); WATCH.hand[id] = (WATCH.hand[id] || 0) + 1; if (WATCH.hand[id] === 1) WATCH.log('🤝 ' + NB[id].name + '이(가) ' + NB_HAND[id].txt + '을(를) 맡기 시작했어요') };
        setInterval(() => { try { WATCH.ui() } catch (e) { console.error(e) } }, 250);
      }
      this.log('새 게임을 시작해요 · 치트 없이 처음부터 이웃 여덟 명까지');
      say('봇 관전 · 치트 없이 새 게임을 처음부터 해요');
    }
  };
  function fmt(s) { s = Math.max(0, s | 0); const h = s / 3600 | 0, m = (s % 3600) / 60 | 0, x = s % 60; return (h ? h + '시간 ' : '') + (h || m ? m + '분 ' : '') + x + '초' }
})();
