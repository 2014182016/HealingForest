// ===== The two endings, played in the camp itself (prototype, 2026-12-14; user: "마쉬멜로 엔딩, 마지막 불꽃놀이 엔딩 게임
// 퀄리티 있게 바꿔줘"). The ZammySmith game already plays both endings as a list of shots of the 3D camp (FMClient.lua,
// A.startScene "mallow" / "fin", 2026-12-13); this file is that player written for the prototype, with what the pass adds:
//   - cuts that are not all dips to black: a whip pan between the neighbours' houses, a warm flash out of a mini-game,
//     moves that go on from the shot before (tr: 'fade' | 'whip' | 'flash' | 'cont')
//   - a camera that drifts a little by hand, kicks in on a beat and shakes under a big firework
//   - beats inside a shot (at a second of the shot): a speech bubble typed out over the one who speaks, an emote over a
//     head (heart, note, spark, !), a sound, another pose, the fire flaring up
//   - fireworks that stand in the world: a rocket climbs from the ground behind the fire, bursts at its top in one of
//     seven kinds (peony, ring, double, willow, heart, star, crackle), lights the ground under it and makes everyone hop
//   - title cards with a rule that grows, a row of the eight neighbours' places, a journal page whose numbers count up
//     and whose stamps are pressed on one by one, a chapter card, and credits rolling over the camp at night
// Everything is drawn with what the ZammySmith client's own 2D drawing has (circle, soft glow, ring, star, triangle, line,
// box, text) and moves the camera through look(yaw, elev, x, y, zoom), so it can be carried over shot by shot.
// A shot: { d seconds, cam: [from, to] each [x, y, zoom, yaw°, elev°], night: [from, to] 0..1, tr, ease, actors, beats,
//   title, cap, plate, row, review, journal, chapter, sparks, flies, stars, fw (a firework programme), cheer }.
// { game: step } plays that mini-game. A tap goes to the next shot; 건너뛰기 ends the scene. =====
(() => {
const TAU = Math.PI * 2, rad = d => d * Math.PI / 180;
const lerp = (a, b, k) => a + (b - a) * k, cl = (v, a, b) => Math.max(a, Math.min(b, v)), c01 = v => cl(v, 0, 1);
const eio = k => { k = c01(k); return k * k * (3 - 2 * k) }, eout = k => { k = c01(k); return 1 - (1 - k) ** 3 };
const back = k => { k = c01(k); const c1 = 1.70158, c3 = c1 + 1; return 1 + c3 * (k - 1) ** 3 + c1 * (k - 1) ** 2 };
const GOLD = '#ffd84a', CREAM = '#fff3d6', SOFT = '#cfe8d4', INK = '#0b1624';
const FWC = { gold: '#ffd76a', rose: '#ff8fb0', mint: '#8ff2c8', sky: '#8fd0ff', violet: '#c9a6ff', white: '#fff6e0', orange: '#ffac5a' };
const clock = () => performance.now() / 1000;
const hex2 = a => ('0' + Math.round(c01(a) * 255).toString(16)).slice(-2);
// a seeded random number for whatever must look the same every frame
const hash = n => { const s = Math.sin(n * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s) };
const stage = document.getElementById('stage');
{ const st = document.createElement('style'); st.textContent = '#stage.scn>:not(#gl):not(#cv):not(#sheet):not(#intro):not(#close){visibility:hidden!important}'; document.head.append(st) }

// ---- words ----
const QUOTE = { otter: '맑은 샘물은 제가 지킬게요', rabbit: '밭에서 딴 당근, 제일 먼저 가져올게요', cat: '오늘 저녁은 제가 한 접시 거들게요',
  squirrel: '숲길은 제가 다 알아요. 손님을 모셔 올게요', raccoon: '숲 구석구석은 제가 돌볼게요', owl: '밤에는 등대 불을 밝혀 둘게요',
  bear: '장작 걱정은 하지 말아요', fox: '아플 땐 약초 차를 끓여 줄게요' };
const MOVES = ['Hi', 'Cute1', 'Yes', 'Victory', 'Bow', 'Jump', 'Hi', 'Victory'];
const NBCOL = { otter: '#6fb7d9', rabbit: '#f4a9c0', bear: '#c08a5a', raccoon: '#9aa3ad', owl: '#b79ad9', cat: '#f2b25c', fox: '#f08a4a', squirrel: '#d9a05a' };
const SCALE = [523, 587, 659, 698, 784, 880, 988, 1046];   // one note for each neighbour: the eighth closes the octave
const CREDITS = [['Healing Forest', 52, GOLD], [''], ['만든 사람', 22, GOLD], ['김민정', 32], ['박세준', 32], [''],
  ['함께 만든 AI', 22, GOLD], ['Claude (Anthropic)', 28], ['게임 코드 · 규칙 · 자동 플레이 봇 · 밸런스 · 기획 문서', 17, SOFT], [''],
  ['Codex (OpenAI)', 28], ['초기 캠핑 식당 구현과 검증', 17, SOFT], [''],
  ['GPT Image 2 · Nano Banana Pro (Higgsfield)', 26], ['미니게임 그림 · 캐릭터 · 컷신 그림', 17, SOFT], [''],
  ['Meshy · Tripo', 26], ['캠핑장 3D 모델', 17, SOFT], [''], ['엔진', 22, GOLD], ['재미스미스 (ZammySmith)', 28], [''],
  ['그리고', 22, GOLD], ['캠핑장을 찾아 준 모든 손님과', 24], ['끝까지 함께한 당신', 28]];

// ---- places ----
const faceTo = (ax, ay, tx, ty) => Math.atan2((tx - ax) * 32, (ty - ay) * 23.5);
function firePos() { const p = S.placed.find(p => p.type === 'bigfire') || S.placed.find(p => p.type === 'fire'); if (p) return [p.x, p.y + .02];
  const o = OBJS().find(o => o.k === 'pot'); return o ? [o.x, o.y] : [.5, .47] }
const houseOf = id => S.nb && S.placed.find(p => p.type === 'house' && p.plot != null && S.nb.home[p.plot] && S.nb.home[p.plot].id === id) || null;
const modelOf = id => id === 'otter' || id === 'rabbit' ? id : 'penguin';   // (the prototype has two neighbour models; the game has all eight)
const nameOf = id => NB[id] ? NB[id].name : id;
const nbA = (id, x, y, anim, yaw) => ({ key: 'nb_' + id, id, model: modelOf(id), x, y, anim, yaw, ph: NB_ORDER.indexOf(id) * 1.7 });
const catA = (x, y, anim, yaw) => ({ key: 'cat', id: 'me', model: 'cat', x, y, anim, yaw, ph: 0 });
const walk = (a, fx, fy, t0, t1) => { a.from = [fx, fy]; a.mv = [t0, t1]; return a };
// the cat and the neighbours round the fire, facing it: an arc open to the far side (the cat first, on the right)
function ring(ids, anim) { const [fx, fy] = firePos(), n = ids.length + 1, out = [];
  for (let i = 0; i < n; i++) { const a = rad(-52 + i * 284 / Math.max(1, n - 1)), x = fx + Math.cos(a) * .118, y = fy + Math.sin(a) * .16, yaw = faceTo(x, y, fx, fy);
    out.push(i ? nbA(ids[i - 1], x, y, typeof anim === 'function' ? anim(i) : anim, yaw) : catA(x, y, typeof anim === 'function' ? anim(0) : anim, yaw)) }
  return out }

// ---- the prototype's stand-in for the Animator's states: how a pose lifts, leans and squashes a model ----
function pose(anim, t, ph) { switch (anim) {
  case 'Walk': return { h: Math.abs(Math.sin(t * 9 + ph)) * .1 };
  case 'Hi': return { tilt: Math.sin(t * 7 + ph) * .16, h: Math.max(0, Math.sin(t * 3.5 + ph)) * .06 };
  case 'Jump': case 'Victory': return { h: Math.abs(Math.sin(t * 5.2 + ph)) * .42, sy: 1 + .06 * Math.sin(t * 10.4 + ph) };
  case 'Cute1': return { tilt: Math.sin(t * 3 + ph) * .1, sy: 1 + .03 * Math.sin(t * 6 + ph) };
  case 'Yes': return { bow: .1 + .1 * Math.sin(t * 8 + ph) };
  case 'Bow': return { bow: .34 * Math.max(0, Math.sin(t * 2.4 + ph)) };
  case 'Sit': return { sy: .84, tilt: Math.sin(t * 1.6 + ph) * .03 };
  default: return { sy: 1 + .015 * Math.sin(t * 2.4 + ph) } } }

// ---- shots ----
function mallowShots() { const [fx, fy] = firePos(), sh = [], id = 'otter', who = nameOf(id), hs = houseOf(id);
  const cx = fx - .095, cy = fy + .06, ox = fx + .095, oy = fy + .06, cyaw = faceTo(cx, cy, fx, fy), oyaw = faceTo(ox, oy, fx, fy);
  // 1 the new neighbour: at its house when it stands, otherwise coming up the road with its bundle
  let ax, ay, bx, by, c1, c2;
  if (hs) { ax = hs.x; ay = hs.y + .11; bx = ax - .1; by = ay + .03; c1 = [hs.x - .04, hs.y + .08, 1.4, -10, 54]; c2 = [hs.x - .05, hs.y + .1, 2.15, 6, 48] }
  else { const s = fx > .5 ? -1 : 1;   // (toward the inside of the land, whichever side the fire stands on)
    ax = fx + s * .2; ay = fy + .2; bx = ax - .1; by = ay + .02; c1 = [ax - .05, ay - .02, 1.4, -10, 54]; c2 = [ax - .05, ay, 2.15, 6, 48] }
  sh.push({ d: 6.5, night: [.1, .3], cam: [c1, c2], tr: 'fade',
    actors: [hs ? nbA(id, ax, ay, 'IdleA', faceTo(ax, ay, bx, by)) : walk(nbA(id, ax, ay, 'IdleA', faceTo(ax, ay, bx, by)), ax + .16, ay + .14, 0, .34), walk(catA(bx, by, 'IdleA', faceTo(bx, by, ax, ay)), bx - .06, by + .2, .08, .46)],
    beats: [{ t: 2.5, anim: ['nb_' + id, 'Hi'] }, { t: 2.5, emo: ['nb_' + id, 'bang'] }, { t: 2.5, tone: [784, .14] }, { t: 3.4, anim: ['cat', 'Hi'] }, { t: 3.6, emo: ['cat', 'heart'] }, { t: 3.6, tone: [1046, .2] }],
    title: [who + '이 이사 왔어요', '캠핑장에 첫 이웃이 생겼어요'] });
  // 2 the two of them, closer: the invitation, said by the ones who say it
  sh.push({ d: 7.2, night: [.3, .46], cam: [[(ax + bx) / 2, ay + .02, 2.5, 10, 46], [(ax + bx) / 2, ay + .03, 2.85, -4, 44]], tr: 'cont', ease: 'io',
    actors: [nbA(id, ax, ay, 'Cute1', faceTo(ax, ay, bx, by)), catA(bx, by, 'IdleA', faceTo(bx, by, ax, ay))],
    beats: [{ t: .5, say: ['nb_' + id, who, '이사 선물로 마시멜로를 가져왔어요!', 2.9] }, { t: .5, sfx: ['puff', 1.3, .5] }, { t: 2.2, emo: ['cat', 'spark'] },
      { t: 3.7, say: ['cat', '나', '그럼 오늘 밤, 모닥불 앞에서 같이 구워요', 3.1] }, { t: 3.7, anim: ['cat', 'Yes'] }, { t: 5.6, anim: ['nb_' + id, 'Victory'] }, { t: 5.6, emo: ['nb_' + id, 'note'] }] });
  // 3 dusk turns to night on the way to the fire; it flares up when they sit down
  sh.push({ d: 6.2, night: [.5, .95], cam: [[fx + .05, fy + .09, 1.55, -14, 50], [fx, fy + .04, 2.2, 4, 46]], tr: 'fade', ease: 'io',
    actors: [walk(catA(cx, cy, 'Sit', cyaw), cx + .2, cy + .2, 0, .62), walk(nbA(id, ox, oy, 'Sit', oyaw), ox + .22, oy + .19, .08, .74)],
    beats: [{ t: 4.7, flare: 1 }, { t: 4.7, sfx: ['sizzle', 1, .6] }, { t: 4.9, emo: ['nb_' + id, 'spark'] }],
    cap: '해가 지고, 모닥불에 불이 올랐어요', sparks: 1, flies: 1 });
  sh.push({ game: 'mallow' });
  // 4 out of the game with a warm flash: the toast, with a word for how the roasting went
  sh.push({ d: 7.5, night: [1, 1], cam: [[fx, fy + .045, 3.1, 12, 43], [fx, fy + .045, 2.85, 2, 44]], tr: 'flash', ease: 'io',
    actors: [catA(cx + .015, cy, 'Sit', cyaw), nbA(id, ox - .015, oy, 'Sit', oyaw)],
    beats: [{ t: .9, say: ['cat', '나', s => s >= 80 ? '노릇노릇, 딱 좋게 구워졌어요!' : s >= 50 ? '겉은 바삭, 속은 말랑해요' : '조금 탔지만… 그래서 더 맛있어요', 2.7] },
      { t: 3.1, toast: ['cat', 'nb_' + id] }, { t: 3.1, sfx: ['clink', 1.2, .8] }, { t: 3.1, punch: .05 }, { t: 3.2, emo: ['cat', 'heart'] }, { t: 3.35, emo: ['nb_' + id, 'heart'] },
      { t: 3.1, anim: ['cat', 'Victory', .9] }, { t: 3.1, anim: ['nb_' + id, 'Victory', .9] }, { t: 4.4, say: ['nb_' + id, who, '여기, 오래오래 살고 싶어요', 2.7] }],
    mallows: 1, sparks: 1, flies: 1 });
  // 5 the camera goes round the fire once, slowly
  sh.push({ d: 6.5, night: [1, 1], cam: [[fx, fy + .045, 2.85, 2, 44], [fx, fy + .04, 2.4, -34, 40]], tr: 'cont', ease: 'io',
    actors: [catA(cx + .015, cy, 'Sit', cyaw), nbA(id, ox - .015, oy, 'Cute1', oyaw)],
    beats: [{ t: 1.6, emo: ['nb_' + id, 'note'] }, { t: 3, emo: ['cat', 'note'] }, { t: 4.4, emo: ['nb_' + id, 'note'] }],
    title: ['마시멜로의 밤', '노릇하게 구운 마시멜로를 나눠 먹었어요'], mallows: 1, sparks: 1, flies: 1 });
  // 6 up and away over the whole camp: the review, and the seven places still empty
  sh.push({ d: 10.5, night: [1, 1], cam: [[fx, fy + .04, 2.4, -34, 40], [.5, .52, .92, 0, 56]], tr: 'cont', ease: 'io',
    actors: [catA(cx + .015, cy, 'Victory', cyaw), nbA(id, ox - .015, oy, 'Victory', oyaw)],
    review: 1, row: { got: [id], top: '숲에는 아직 일곱 이웃이 기다리고 있어요' }, sparks: 1, flies: 1 });
  sh.push({ d: 4.6, black: 1, tr: 'fade', chapter: ['첫 번째 이야기', '첫 이웃', '이야기는 숲으로 이어져요'], beats: [{ t: .6, tone: [659, .5, 'sine', .5] }, { t: 1.1, tone: [988, .7, 'sine', .4] }] });
  return sh }

function finShots() { const [fx, fy] = firePos(), sh = [], ids = NB_ORDER.filter(id => houseOf(id));
  const home = ids.map(id => { const h = houseOf(id); return nbA(id, h.x, h.y + .11, 'IdleA') });
  // 1 the village from above, in the last light
  const xs = home.map(a => a.x).concat([fx]), ys = home.map(a => a.y).concat([fy]), mx = (Math.min(...xs) + Math.max(...xs)) / 2, my = (Math.min(...ys) + Math.max(...ys)) / 2;
  const wide = cl(.82 / Math.max(.6, Math.max(...xs) - Math.min(...xs), (Math.max(...ys) - Math.min(...ys)) * 1.15), .36, .7);   // (so that every house is in the picture)
  sh.push({ d: 6.5, night: [.08, .28], cam: [[mx - .03, my - .02, wide * .86, -8, 60], [mx, my + .02, wide, 4, 57]], tr: 'fade', ease: 'io', actors: home.concat([catA(fx - .07, fy + .07, 'IdleA')]),
    title: ['숲속 마을이 된 캠핑장', '이웃 ' + ids.length + '집이 모두 정착했어요'], beats: [{ t: 1, tone: [523, .4, 'sine', .5] }, { t: 1.25, tone: [784, .6, 'sine', .4] }] });
  // 2 house after house without a dip to black: the camera whips from one door to the next, and each neighbour adds a note
  ids.forEach((id, i) => { const h = houseOf(id), f = h.x < .44 ? -1 : 1, k = i / Math.max(1, ids.length - 1);
    sh.push({ d: 3.1, night: [.28 + .5 * k, .28 + .5 * Math.min(1, k + .14)], cam: [[h.x - f * .02, h.y + .1, 1.95, 9 * f, 50], [h.x - f * .03, h.y + .12, 2.3, 2 * f, 47]], tr: i ? 'whip' : 'fade',
      actors: [nbA(id, h.x, h.y + .11, 'IdleA')], beats: [{ t: .75, anim: ['nb_' + id, MOVES[i % MOVES.length]] }, { t: .75, tone: [SCALE[i % 8], .32, 'triangle', .5] }, { t: 1.5, emo: ['nb_' + id, i % 2 ? 'note' : 'heart'] }],
      plate: [nameOf(id), NB[id] ? NB[id].job : '', QUOTE[id] || '', i + 1, ids.length, NBCOL[id] || GOLD], flies: k > .5 }) });
  // 3 they all come to the fire, from where their houses stand
  const seat = ring(ids, 'Sit'); const come = seat.map((a, i) => { if (!i) return Object.assign(a, { anim: 'Hi' });
    const h = houseOf(a.id), dx = (h.x - a.x) * 32, dy = (h.y - a.y) * 23.5, L = Math.hypot(dx, dy) || 1, s = .2 + .12 * hash(i);
    return walk(a, a.x + dx / L * s * .7, a.y + dy / L * s * 1.05, .04 * i, .5 + .05 * i) });
  sh.push({ d: 8, night: [.9, 1], cam: [[fx, fy + .03, 1.25, -18, 52], [fx, fy + .02, 1.9, 10, 47]], tr: 'fade', ease: 'io', actors: come,
    beats: [{ t: 7.1, flare: 1 }, { t: 7.1, sfx: ['sizzle', 1, .6] }], cap: '오늘 밤은 모두 모닥불 앞에 모였어요', sparks: 1, flies: 1 });
  // 4 the present
  sh.push({ d: 5.2, night: [1, 1], cam: [[fx, fy + .02, 1.9, 10, 47], [fx, fy + .03, 2.15, 22, 44]], tr: 'cont', ease: 'io', actors: ring(ids, i => i % 3 ? 'Sit' : 'Cute1'),
    beats: [{ t: .5, say: ['cat', '나', '모두 와 줘서 고마워요. 준비한 선물이 있어요', 2.6] }, { t: 3.2, say: ['cat', '나', '다 같이, 하늘을 봐요!', 1.8] }, { t: 3.2, anim: ['cat', 'Victory'] },
      ...ids.map((id, i) => ({ t: 3.5 + i * .09, emo: ['nb_' + id, 'bang'] })), { t: 3.5, tone: [880, .12] }], sparks: 1, flies: 1 });
  sh.push({ game: 'fireworks' });
  // 5 the show: a low camera, so that the dark of the far forest is the sky the rockets climb into
  const P = (t, dx, dy, h, kind, col, size) => ({ t, x: fx + dx, y: fy - .2 + dy, h, kind, col, size: size || 1 });
  sh.push({ d: 15, night: [1, 1], cam: [[fx, fy - .1, 1, 0, 24], [fx, fy - .13, .9, -5, 22]], tr: 'flash', ease: 'io', actors: ring(ids, 'Sit'), cheer: 1, stars: 1, sparks: 1,
    fw: [P(.4, 0, -.05, 4.8, 'peony', 'gold', 1.3), P(2.4, -.24, 0, 4, 'ring', 'rose'), P(2.9, .24, -.04, 4.2, 'ring', 'sky'), P(4.3, 0, -.1, 5.2, 'willow', 'gold', 1.25),
      P(5.9, -.16, 0, 3.8, 'double', 'mint'), P(6.3, .17, -.03, 4.4, 'double', 'violet'), P(7.6, 0, -.05, 4.8, 'heart', 'rose', 1.25), P(9.1, -.3, -.05, 3.8, 'crackle', 'white'), P(9.5, .3, 0, 4, 'crackle', 'white'),
      P(10.4, -.12, -.1, 4.9, 'star', 'gold', 1.2), P(11, .12, 0, 4.3, 'peony', 'orange'), P(11.5, -.3, -.04, 4, 'peony', 'sky'), P(11.9, .3, -.06, 4.2, 'peony', 'mint'), P(12.3, 0, -.12, 5.4, 'willow', 'gold', 1.4),
      P(12.8, -.18, 0, 4.4, 'ring', 'violet'), P(13.1, .19, -.02, 4.3, 'ring', 'rose'), P(13.5, 0, -.06, 5, 'peony', 'white', 1.45)],
    title: ['숲속 마을의 밤', '모두 함께 올려다본 불꽃'], titleAt: 2.6 });
  // 6 the other side: their faces in the fireworks' light
  sh.push({ d: 6.8, night: [1, 1], cam: [[fx, fy + .02, 2.2, 160, 32], [fx, fy + .02, 2.4, 195, 34]], tr: 'whip', ease: 'io', actors: ring(ids, 'Sit'), cheer: 1, sparks: 1, faces: 1,
    fwAuto: { every: [.5, .9], x: [fx - .3, fx + .3], y: [fy - .5, fy - .25], h: [4, 5.2] },   // (behind the camera now: only their light is seen)
    beats: [{ t: 1.2, say: ['nb_' + (ids[0] || 'otter'), nameOf(ids[0] || 'otter'), '내년에도, 다 같이 봐요', 2.6] }, ...ids.map((id, i) => ({ t: 3.6 + i * .28, emo: ['nb_' + id, i % 2 ? 'heart' : 'note'] })), { t: 4, emo: ['cat', 'heart'] }] });
  // 7 away over the village: the journal
  sh.push({ d: 13, night: [1, 1], cam: [[fx, fy - .02, 1.15, 0, 44], [.36, .74, .6, 0, 58]], tr: 'fade', ease: 'io', actors: ring(ids, 'Victory'), journal: ids,
    fwAuto: { every: [.8, 1.3], x: [fx - .5, fx + .4], y: [fy - .1, fy + .5], h: [4, 7], dim: .55 } });
  // 8 the credits, over the camp at night
  sh.push({ d: 30, night: [1, 1], cam: [[.36, .74, .6, 0, 58], [.4, .7, .72, 40, 50]], tr: 'cont', ease: 'lin', actors: ring(ids, 'Sit'), credits: 1, hold: 1,
    fwAuto: { every: [1.1, 1.9], x: [fx - .5, fx + .4], y: [fy - .1, fy + .5], h: [4, 7], dim: .5 } });
  return sh }

// ---- the player ----
const SCN = window.SCN = { on: false, night: null, sc: null, outAt: -9,
  start(which, done) { if (SCN.on || !window.R3 || !R3.ready) { if (done && !SCN.on) done(); return false }
    try { closeSheet() } catch (e) {} cat.path = null;
    const c = R3.cam; let shots = which === 'fin' ? finShots() : mallowShots();
    // (a mini-game the prototype does not have is a note in its place: the game itself has it)
    shots = shots.map(s => s.game && !STEPS[s.game] ? { d: 3.2, black: 1, tr: 'fade', note: ['불꽃놀이 미니게임', '재미스미스에 이미 있는 게임이 여기서 열려요 · 프로토타입에는 없어 건너뛰어요'] } : s);
    SCN.sc = { which, done, t0: clock(), shots, i: 0, at: clock() + .6, cam0: [c.yaw, c.elev, c.focus.x, c.focus.y, c.zoom], fired: {}, rockets: [], parts: [], bursts: [], score: 80, flare: -9, punch: -9, burstAt: -9, list: [], cur: null };
    SCN.on = true; stage.classList.add('scn'); return true },
  end(skipped) { const sc = SCN.sc; if (!sc) return; SCN.on = false; SCN.sc = null; SCN.night = null; SCN.outAt = clock(); stage.classList.remove('scn');
    if (panel && sc.gameOn) { panel = null; btnClose.hidden = true; btnOpen.hidden = false }   // (ended while its mini-game was up)
    R3.look(...sc.cam0); if (sc.which === 'fin') say('이웃들과 함께 캠핑장을 이어 가세요'); if (sc.done) sc.done(skipped) },
  // the camera, the hour and the actors of the shot on screen (every frame, before the 3D view is drawn)
  cam() { const sc = SCN.sc; if (!SCN.on || !sc) return; const T = clock(), sh = sc.shots[sc.i]; if (!sh) return;
    const lt = T - sc.at, pv = sc.shots[sc.i - 1], whip = sh.tr === 'whip' && pv && pv.cam ? .42 : 0;
    let c = sc.cur;
    if (sh.cam) { let k = c01((lt - whip) / (sh.d - whip)); k = sh.ease === 'io' ? eio(k) : sh.ease === 'lin' ? k : k * (2 - k);
      c = sh.cam[0].map((v, j) => lerp(v, sh.cam[1][j], k));
      if (whip && lt < whip) { const q = eio(lt / whip), e = pv.cam[1]; c = e.map((v, j) => lerp(v, sh.cam[0][j], q)) }
      SCN.night = lerp(sh.night[0], sh.night[1], c01(lt / sh.d)) }
    if (!c) return; sc.cur = c;
    // by hand: a slow drift; a kick in on a beat; a shake under a big burst
    const pk = Math.max(0, 1 - (T - sc.punch) / .5), shk = Math.max(0, 1 - (T - sc.burstAt) / .35) * (sc.burstSize || 0);
    R3.look(rad(c[3] + Math.sin(T * .7) * .5), c[4] + Math.sin(T * .9) * .25, c[0] + Math.sin(T * .53) * .0016 + (hash(Math.floor(T * 40)) - .5) * .006 * shk, c[1] + Math.cos(T * .41) * .0012 + (hash(Math.floor(T * 40) + 7) - .5) * .006 * shk, c[2] * (1 + (sc.punchK || 0) * pk * pk));
    // the actors: where each stands now, which way it faces, its pose
    const list = []; const kf = c01(lt / (sh.d || 1));
    for (const a of sh.actors || []) { let x = a.x, y = a.y, anim = a.anim, yaw = a.yaw == null ? rad(c[3]) : a.yaw;
      for (const b of sh.beats || []) if (b.anim && b.anim[0] === a.key && lt >= b.t && (!b.anim[2] || lt < b.t + b.anim[2])) anim = b.anim[1];
      if (sh.cheer && T - sc.burstAt < .75) anim = 'Jump';
      if (a.from) { const m = c01((kf - a.mv[0]) / (a.mv[1] - a.mv[0])); if (m < 1) { x = lerp(a.from[0], a.x, m); y = lerp(a.from[1], a.y, m); anim = 'Walk'; yaw = faceTo(a.from[0], a.from[1], a.x, a.y) } }
      const p = pose(anim, T, a.ph || 0); list.push({ key: a.key + '@' + a.model, a, model: a.model, x, y, yaw, h: p.h || 0, tilt: p.tilt || 0, bow: p.bow || 0, sy: p.sy || 1, snap: sc.drawn !== sc.i }) }
    sc.list = list; sc.drawn = sc.i },
  actors3() { return SCN.on && SCN.sc ? SCN.sc.list : null },
  tap(x, y) { const sc = SCN.sc; if (!sc) return; const T = clock();
    if (x < 176 && y < 66) return SCN.end(true);
    const sh = sc.shots[sc.i]; if (!sh || sh.game) return; const lt = T - sc.at, nx = sc.shots[sc.i + 1];
    if (sh.credits && lt > 1) { if (sc.credEnd) SCN.end(); else sc.credSkip = T; return }
    if (lt > .8 && lt < sh.d - .7) sc.at = T - sh.d + (nx && (nx.tr === 'cont' || nx.tr === 'whip') ? 0 : .5) },
  draw() { const T = clock(), sc = SCN.sc;
    if (!SCN.on || !sc) { const a = 1 - (T - SCN.outAt) / .7; if (a > 0) { ctx.globalAlpha = a; ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, H); ctx.globalAlpha = 1 } return }
    if (panel) return;   // (a mini-game is on screen)
    ctx.save(); ctx.clearRect(0, 0, W, H); ctx.globalAlpha = 1;
    // the game view goes dark first
    if (T < sc.at && sc.i === 0) { ctx.globalAlpha = c01((T - sc.t0) / .45); ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, H); ctx.restore(); return }
    let sh = sc.shots[sc.i];
    if (sh && !sh.game && T - sc.at >= sh.d) { sc.i++; sc.at = T; sh = sc.shots[sc.i] }
    if (!sh) { ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, H); ctx.restore(); SCN.end(); return }
    if (sh.game) { ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, H); ctx.restore();
      if (sc.gameOn) { sc.gameOn = false; sc.i++; sc.at = T } else { sc.gameOn = true; startPanel([sh.game], s => { sc.score = s }); panel.free = true }
      return }
    drawShot(sc, sh, T); ctx.restore() } };

// ---- beats: what happens once (a sound, a flare, a kick), told apart from what is drawn for a while ----
function fire1(sc, sh, lt, T) { (sh.beats || []).forEach((b, j) => { const k = sc.i + ':' + j; if (sc.fired[k] || lt < b.t) return; sc.fired[k] = 1; if (lt - b.t > .6) return;
  if (b.sfx) sfx(...b.sfx); if (b.tone) tone(b.tone[0], b.tone[1], b.tone[2] || 'triangle', b.tone[3]); if (b.flare) sc.flare = T; if (b.punch) { sc.punch = T; sc.punchK = b.punch } }) }
const head = (sc, key, up) => { const o = sc.list.find(o => o.a.key === key); if (!o) return null; return R3.proj(o.x, o.y, (o.model === 'cat' ? 2.3 : 2.1) * o.sy + o.h + (up || 0)) };

// ---- drawing: small things ----
function glow(x, y, r, col, a) { if (a <= 0 || r <= 0) return; const g = ctx.createRadialGradient(x, y, 0, x, y, r); g.addColorStop(0, col + hex2(a)); g.addColorStop(1, col + '00'); ctx.fillStyle = g; ctx.fillRect(x - r, y - r, r * 2, r * 2) }
function circ(x, y, r, col) { ctx.fillStyle = col; ctx.beginPath(); ctx.arc(x, y, r, 0, TAU); ctx.fill() }
function line(x1, y1, x2, y2, col, w) { ctx.strokeStyle = col; ctx.lineWidth = w; ctx.lineCap = 'round'; ctx.beginPath(); ctx.moveTo(x1, y1); ctx.lineTo(x2, y2); ctx.stroke() }
function rr(x, y, w, h, r, col) { ctx.fillStyle = col; ctx.beginPath(); ctx.roundRect(x, y, w, h, r); ctx.fill() }
function star5(x, y, R, col, rot) { ctx.fillStyle = col; ctx.beginPath(); for (let i = 0; i < 10; i++) { const a = (rot || 0) - Math.PI / 2 + i * Math.PI / 5, r = i % 2 ? R * .45 : R; ctx.lineTo(x + r * Math.cos(a), y + r * Math.sin(a)) } ctx.closePath(); ctx.fill() }
function heart(x, y, s, col) { circ(x - s * .27, y - s * .1, s * .3, col); circ(x + s * .27, y - s * .1, s * .3, col); ctx.fillStyle = col; ctx.beginPath(); ctx.moveTo(x - s * .56, y + .02 * s); ctx.lineTo(x + s * .56, y + .02 * s); ctx.lineTo(x, y + s * .62); ctx.closePath(); ctx.fill() }
function note(x, y, s, col) { circ(x - s * .12, y + s * .3, s * .22, col); line(x + s * .08, y + s * .3, x + s * .08, y - s * .42, col, s * .11); line(x + s * .08, y - s * .42, x + s * .4, y - s * .28, col, s * .13) }
function wrap(t, x, y, size, col, w, lh) { ctx.font = size + 'px Jua, "Malgun Gothic", sans-serif'; const out = []; let l = ''; for (const ch of t) { if (ctx.measureText(l + ch).width > w && l) { out.push(l); l = ch } else l += ch } out.push(l);
  out.forEach((s, i) => text(s, x, y + (i - (out.length - 1) / 2) * (lh || size * 1.35), size, col, 'center')) }
const tw = (t, size) => { ctx.font = size + 'px Jua, "Malgun Gothic", sans-serif'; return ctx.measureText(t).width };

// an emote rising over a head for 1.5 s
function emote(q, kind, age) { if (!q || age < 0 || age > 1.5) return; const k = age / 1.5, s = 30 * back(Math.min(1, age / .25)) * q[2], x = q[0] + Math.sin(age * 5) * 6, y = q[1] - 18 - k * 34;
  ctx.globalAlpha = c01((1.5 - age) / .4);
  if (kind === 'heart') heart(x, y, s, '#ff7a9c'); else if (kind === 'note') note(x, y, s * 1.1, '#9fe8ff');
  else if (kind === 'spark') { star5(x, y, s * .62, GOLD, age * 2); star5(x + s * .55, y - s * .4, s * .3, '#fff', -age * 3) }
  else { rr(x - s * .34, y - s * .62, s * .68, s * 1.2, s * .3, '#fff'); text('!', x, y, s, '#e8873a', 'center') }
  ctx.globalAlpha = 1 }
// a speech bubble over the one who speaks: pops in, its words typed out, a tail down to the head
function bubble(q, who, words, age, dur, col) { if (!q || age < 0 || age > dur) return; const size = 25, shown = words.slice(0, Math.max(0, Math.floor((age - .12) * 26)));
  const w = Math.min(560, Math.max(200, tw(words, size) + 54)), h = 64, k = back(Math.min(1, age / .22)) * c01((dur - age) / .18), x = cl(q[0], w / 2 + 24, W - w / 2 - 24), y = Math.max(140, q[1] - 62);
  ctx.save(); ctx.translate(x, y); ctx.scale(k, k); ctx.globalAlpha = c01(k);
  rr(-w / 2 + 3, -h / 2 + 5, w, h, 26, '#00000055'); rr(-w / 2, -h / 2, w, h, 26, '#fffaf0');
  ctx.fillStyle = '#fffaf0'; ctx.beginPath(); const tx = cl(q[0] - x, -w / 2 + 40, w / 2 - 40); ctx.moveTo(tx - 13, h / 2 - 2); ctx.lineTo(tx + 13, h / 2 - 2); ctx.lineTo(tx, h / 2 + 18); ctx.closePath(); ctx.fill();
  const nw = tw(who, 17) + 26; rr(-w / 2 + 18, -h / 2 - 15, nw, 28, 14, col || '#e9b24c'); text(who, -w / 2 + 18 + nw / 2, -h / 2 - 1, 17, '#3a2718', 'center');
  text(shown, -tw(words, size) / 2, 5, size, '#3a2718', 'left'); ctx.restore() }
// a title: a rule that grows from the middle with a star on it, the words settling in from a little larger
function titleCard(lt, d, main, sub, y) { const a = c01((lt - .5) / .7) * c01((d - lt - .5) / .5); if (a <= 0) return; const k = eout((lt - .5) / 1.1);
  ctx.globalAlpha = a; ctx.save(); ctx.translate(W / 2, y); ctx.scale(1.1 - .1 * k, 1.1 - .1 * k); outlined(main, 0, 0, 56, GOLD); ctx.restore();
  const rw = 250 * k; rr(W / 2 - rw, y + 40, rw * 2, 3, 2, GOLD + 'cc'); star5(W / 2, y + 41, 11 * k, GOLD, lt * .6);
  if (sub) { ctx.globalAlpha = a * c01((lt - 1) / .6); outlined(sub, W / 2, y + 76, 24, CREAM) } ctx.globalAlpha = 1 }
// the eight places: the ones who have come in colour with their name, the others waiting
function nbRow(lt, got, y, top) { const a = c01((lt - 1.4) / .6); if (a <= 0) return; ctx.globalAlpha = a; if (top) outlined(top, W / 2, y - 62, 28, CREAM);
  NB_ORDER.forEach((id, i) => { const x = W / 2 + (i - 3.5) * 84, on = got.includes(id), p = back(c01((lt - 1.6 - i * .09) / .3)); ctx.globalAlpha = a * c01(p);
    circ(x, y, 30 * p, on ? (NBCOL[id] || GOLD) : '#0b1624cc'); ctx.strokeStyle = on ? '#fff3d6' : '#ffffff55'; ctx.lineWidth = 3; ctx.beginPath(); ctx.arc(x, y, 30 * p, 0, TAU); ctx.stroke();
    text(on ? nameOf(id).charAt(0) : '?', x, y + 1, 26, on ? '#3a2718' : '#ffffff88', 'center'); if (on) text(nameOf(id), x, y + 46, 15, CREAM, 'center') }); ctx.globalAlpha = 1 }

// ---- fireworks that stand in the world. A rocket leaves the ground at (x, y) .9 s before its time and bursts h units up;
// a spark is a direction and a speed, and where it is now is worked out from its age (nothing is stepped), so the
// programme looks the same on every device. At most 260 sparks are alive. ----
const RISE = .9, CAP = 260;
function dirs(kind, n, yaw) { const out = [], rx = Math.cos(yaw), rz = -Math.sin(yaw);   // (rx, rz): the camera's right, so flat shapes face it
  const flat = (u, v, s) => out.push([rx * u, v, rz * u, s || 1]);
  if (kind === 'ring') for (let i = 0; i < n; i++) flat(Math.cos(i / n * TAU), Math.sin(i / n * TAU));
  else if (kind === 'heart') for (let i = 0; i < n; i++) { const a = i / n * TAU; flat(16 * Math.sin(a) ** 3 / 17, (13 * Math.cos(a) - 5 * Math.cos(2 * a) - 2 * Math.cos(3 * a) - Math.cos(4 * a)) / 17 + .15) }
  else if (kind === 'star') for (let i = 0; i < n; i++) { const e = i / n * 5, c = Math.floor(e), f = e - c, a0 = -Math.PI / 2 + c * 4 * Math.PI / 5, a1 = a0 + 4 * Math.PI / 5; flat(lerp(Math.cos(a0), Math.cos(a1), f), -lerp(Math.sin(a0), Math.sin(a1), f)) }
  else for (let i = 0; i < n; i++) { const u = hash(i * 3.1 + n) * 2 - 1, a = hash(i * 7.7 + n) * TAU, r = Math.sqrt(1 - u * u), s = kind === 'double' && i % 2 ? .55 : 1; out.push([r * Math.cos(a) * s, u * s, r * Math.sin(a) * s, .82 + .36 * hash(i * 1.3)]) }
  return out }
function launch(sc, f, T) { sc.rockets.push({ x: f.x, y: f.y, h: f.h, kind: f.kind, col: FWC[f.col] || f.col, size: f.size || 1, t0: T, dim: f.dim || 1, R: (f.R || 2.2) * (f.size || 1) }); sfx('whoosh', 1.5 + hash(T) * .4, .22 * (f.dim || 1)) }
function burst(sc, r, T) { const n = r.kind === 'willow' ? 30 : r.kind === 'heart' || r.kind === 'star' ? 30 : r.kind === 'crackle' ? 24 : 28, yaw = rad(sc.cur ? sc.cur[3] : 0);
  const b = { x: r.x, y: r.y, h: r.h, t0: T, col: r.col, col2: r.kind === 'double' ? '#fff6e0' : null, kind: r.kind, size: r.size, R: r.R, dim: r.dim, life: r.kind === 'willow' ? 2.6 : 1.7, dirs: dirs(r.kind, n, yaw) };
  sc.bursts.push(b); let total = sc.bursts.reduce((s, b) => s + b.dirs.length, 0); while (total > CAP && sc.bursts.length > 1) total -= sc.bursts.shift().dirs.length;
  sc.burstAt = T; sc.burstSize = r.size * r.dim; sfx('thud', .55 + hash(T) * .2, .8 * r.dim); sfx('puff', .7, .5 * r.dim); if (r.kind === 'crackle') setTimeout(() => sfx('chip', 1.6, .4), 520) }
function fireworks(sc, sh, lt, T) {
  for (const f of sh.fw || []) { const k = sc.i + 'f' + f.t; if (!sc.fired[k] && lt >= f.t - RISE) { sc.fired[k] = 1; if (lt - (f.t - RISE) < .5) launch(sc, f, T) } }
  if (sh.fwAuto) { const A = sh.fwAuto; if (!sc.autoAt || T >= sc.autoAt) { sc.autoAt = T + lerp(A.every[0], A.every[1], Math.random()); const kinds = ['peony', 'ring', 'double', 'peony', 'willow', 'crackle'], cols = Object.keys(FWC);
      launch(sc, { x: lerp(A.x[0], A.x[1], Math.random()), y: lerp(A.y[0], A.y[1], Math.random()), h: lerp(A.h[0], A.h[1], Math.random()), kind: kinds[Math.floor(Math.random() * kinds.length)], col: cols[Math.floor(Math.random() * cols.length)], size: .9 + Math.random() * .3, dim: A.dim || 1 }, T) } }
  for (let i = sc.rockets.length - 1; i >= 0; i--) { const r = sc.rockets[i], a = (T - r.t0) / RISE; if (a >= 1) { sc.rockets.splice(i, 1); burst(sc, r, T); continue }
    const e = 1 - (1 - a) ** 2, p = R3.proj(r.x + Math.sin(a * 9) * .002, r.y, r.h * e), q = R3.proj(r.x, r.y, r.h * (1 - (1 - Math.max(0, a - .09)) ** 2));
    if (p[3] || p[1] < -200 || p[1] > H + 200) continue;
    ctx.globalAlpha = r.dim; line(q[0], q[1], p[0], p[1], '#ffd9a0', 3 * p[2]); glow(p[0], p[1], 16 * p[2], '#ffe9c0', .9); circ(p[0], p[1], 3 * p[2], '#fff') }
  for (let i = sc.bursts.length - 1; i >= 0; i--) { const b = sc.bursts[i], age = T - b.t0; if (age > b.life + .5) { sc.bursts.splice(i, 1); continue }
    const R = b.R, drag = b.kind === 'willow' ? 1.5 : 2.4, grav = b.kind === 'willow' ? 1.5 : .8, fade = c01(1 - age / b.life), c0 = R3.proj(b.x, b.y, b.h);
    // the flash at its heart, and its light on the ground under it
    if (age < .3 && !c0[3]) glow(c0[0], c0[1], (60 + age * 520) * c0[2] * b.size, '#ffffff', (1 - age / .3) * .85 * b.dim);
    if (age < 1.1) { const g = R3.proj(b.x, b.y, 0), ga = g[3] ? 0 : (1 - age / 1.1) * .34 * b.dim; ctx.save(); ctx.translate(g[0], g[1]); ctx.scale(1, .42); glow(0, 0, 330 * g[2] * b.size, b.col, ga); ctx.restore() }
    const pos = (d, t) => { const s = (1 - Math.exp(-drag * t)) / drag * R * d[3]; return R3.proj(b.x + d[0] * s / 32, b.y + d[2] * s / 23.5, b.h + d[1] * s - grav * t * t) };
    if (c0[3] || c0[0] < -400 || c0[0] > W + 400 || c0[1] < -400 || c0[1] > H + 400) continue;
    b.dirs.forEach((d, j) => { const p = pos(d, age), col = b.col2 && j % 2 ? b.col2 : b.col, tw2 = b.kind === 'crackle' && age > .55 ? (hash(j + Math.floor(T * 18)) > .5 ? 1 : .15) : 1, a = fade * tw2 * b.dim;
      if (a <= .02) return; ctx.globalAlpha = a;
      if (age < b.life * (b.kind === 'willow' ? 1 : .55)) { const q = pos(d, Math.max(0, age - (b.kind === 'willow' ? .22 : .1))); line(q[0], q[1], p[0], p[1], col, 2.2 * p[2]) }
      circ(p[0], p[1], (b.kind === 'crackle' && age > .55 ? 2.2 : 3.2) * p[2] * (.6 + .4 * fade), age < .25 ? '#fff' : col) });
    ctx.globalAlpha = 1 } }
// the whole screen takes a little of the newest burst's colour
function tint(sc, T) { const b = sc.bursts[sc.bursts.length - 1]; if (!b) return; const a = (1 - (T - b.t0) / .6) * .1 * b.dim; if (a > 0) { ctx.globalAlpha = a; ctx.fillStyle = b.col; ctx.fillRect(0, 0, W, H); ctx.globalAlpha = 1 } }

// ---- drawing: a shot ----
function drawShot(sc, sh, T) { const lt = T - sc.at, nx = sc.shots[sc.i + 1], d = sh.d, [fx, fy] = firePos(), c = sc.cur || [fx, fy, 1, 0, 50];
  fire1(sc, sh, lt, T);
  const bh = 62 * eio((T - sc.t0 - .6) / .8);
  if (sh.black) { ctx.fillStyle = '#05080d'; ctx.fillRect(0, 0, W, H) }
  else {
    // night's edge
    const K = SCN.night || 0; if (K > 0) { const v = ctx.createRadialGradient(W / 2, H * .52, H * .42, W / 2, H * .52, H * 1.02); v.addColorStop(0, 'rgba(6,9,28,0)'); v.addColorStop(1, 'rgba(6,9,28,' + (.1 + .42 * K) + ')'); ctx.fillStyle = v; ctx.fillRect(0, 0, W, H) }
    // stars where the far forest has gone dark (above the line the land ends at)
    if (sh.stars) { const top = H * .34;
      for (let i = 0; i < 46; i++) { const x = hash(i * 2.3) * W, y = bh + hash(i * 5.1) * Math.max(10, top - bh - 10), s = 1.4 + hash(i) * 2; ctx.globalAlpha = (.3 + .5 * (.5 + .5 * Math.sin(T * (1 + i % 5) + i))) * c01((top - y) / 60); circ(x, y, s, '#fff6e0') } ctx.globalAlpha = 1 }
    // the fire: a glow that breathes and flares, sparks that climb and drift
    if (sh.sparks) { const f = R3.proj(fx, fy, .8), z = Math.min(f[2], 2.2), fl = Math.max(0, 1 - (T - sc.flare) / 1.4);
      glow(f[0], f[1], (120 + 26 * Math.sin(T * 9) + 12 * Math.sin(T * 23) + 220 * fl) * z, '#ffb060', .3 + .3 * fl);
      const n = 26 + Math.round(26 * fl); for (let j = 0; j < n; j++) { const ph = (T * (.3 + (j % 5) * .05) + hash(j) * 7) % 1, r = (1.6 + j % 3) * z, a = (1 - ph) * .9 * (.6 + .4 * Math.sin(T * 12 + j));
        ctx.globalAlpha = c01(a); circ(f[0] + Math.sin(j * 12.9 + T * (1 + j % 3)) * (8 + ph * (30 + 30 * fl)) * z + ph * ph * 24 * z, f[1] - ph * (150 + 130 * fl) * z, r, j % 2 ? GOLD : '#ffb347') } ctx.globalAlpha = 1 }
    if (sh.flies) for (let j = 0; j < 18; j++) { const x = (j * 173 + Math.sin(T * .4 + j) * 60) % W, y = (j * 97 + Math.cos(T * .3 + j * 2) * 40) % H, a = .3 + .3 * Math.sin(T * 2 + j); glow(x, y, 16, '#e8ff9a', a * .6); ctx.globalAlpha = a; circ(x, y, 3.5, '#f4ffc0'); ctx.globalAlpha = 1 }
    if (sh.fw || sh.fwAuto || sc.bursts.length || sc.rockets.length) { fireworks(sc, sh, lt, T); tint(sc, T) }
    // their faces take the colour of the burst (a soft light over each head)
    if (sh.faces) { const b = sc.bursts[sc.bursts.length - 1]; if (b) { const a = c01(1 - (T - b.t0) / .9) * .4; for (const o of sc.list) { const q = R3.proj(o.x, o.y, 1.2); glow(q[0], q[1], 70 * q[2], b.col, a) } } }
    // the marshmallows held to the fire, and the toast
    if (sh.mallows) for (const o of sc.list) { const q = R3.proj(o.x, o.y, 1.5 + o.h), f = R3.proj(fx, fy, 1.1), tb = (sh.beats || []).find(b => b.toast), up = tb && lt > tb.t ? Math.sin(c01((lt - tb.t) / .7) * Math.PI) : 0;
      const k = .58 - .1 * up, x = lerp(q[0], f[0], k), y = lerp(q[1], f[1], k) - 22 * q[2] - up * 60 * q[2]; line(q[0], q[1] - 6 * q[2], x, y, '#8a5a34', 3.5 * q[2]); rr(x - 9 * q[2], y - 12 * q[2], 18 * q[2], 21 * q[2], 6 * q[2], sc.score >= 50 ? '#f6e3c0' : '#c9a071'); rr(x - 9 * q[2], y - 12 * q[2], 18 * q[2], 7 * q[2], 4 * q[2], sc.score >= 80 ? '#e8b46a' : sc.score >= 50 ? '#d99a52' : '#7a5234');
      if (tb && lt > tb.t && lt < tb.t + .8) { const m = R3.proj(fx, fy, 2.2), a = lt - tb.t; ctx.globalAlpha = 1 - a / .8; star5(m[0], m[1] - 30, (14 + a * 60) * m[2], '#fff', a * 3); for (let j = 0; j < 8; j++) circ(m[0] + Math.cos(j / 8 * TAU) * a * 130 * m[2], m[1] - 30 + Math.sin(j / 8 * TAU) * a * 130 * m[2], 4 * m[2], GOLD); ctx.globalAlpha = 1 } }
    // over the heads
    for (const b of sh.beats || []) { if (b.emo) emote(head(sc, b.emo[0], .2), b.emo[1], lt - b.t);
      if (b.say) { const o = sc.list.find(o => o.a.key === b.say[0]); bubble(head(sc, b.say[0], .5), b.say[1], typeof b.say[2] === 'function' ? b.say[2](sc.score) : b.say[2], lt - b.t, b.say[3], b.say[0] === 'cat' ? '#bfe6c9' : o && NBCOL[o.a.id]) } } }
  // the whip between two shots: the screen streaks sideways while the camera flies
  if (sh.tr === 'whip' && lt < .42) { const a = Math.sin(lt / .42 * Math.PI); for (let j = 0; j < 22; j++) { const y = hash(j * 3.7) * H, w = 260 + hash(j) * 520, x = ((hash(j * 9.1) * (W + w) + lt * 5200) % (W + w)) - w; ctx.globalAlpha = a * (.1 + .16 * hash(j * 2)); rr(x, y, w, 2 + hash(j * 4) * 5, 3, '#fff6e0') } ctx.globalAlpha = 1 }
  // the cut in, and the cut out to what follows
  let dip = 0, wht = 0;
  if (sh.tr === 'fade') dip = Math.max(dip, 1 - lt / .55); if (sh.tr === 'flash') wht = Math.max(wht, 1 - lt / .7);
  if (!nx) dip = Math.max(dip, (lt - (d - 1.3)) / 1.2); else if (nx.game || nx.tr === 'fade') dip = Math.max(dip, (lt - (d - .5)) / .5); else if (nx.tr === 'flash') wht = Math.max(wht, (lt - (d - .2)) / .2);
  if (dip > 0) { ctx.globalAlpha = c01(dip); ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, H) } if (wht > 0) { ctx.globalAlpha = c01(wht); ctx.fillStyle = '#fff3dc'; ctx.fillRect(0, 0, W, H) }
  ctx.globalAlpha = 1; ctx.fillStyle = '#000'; ctx.fillRect(0, 0, W, bh); ctx.fillRect(0, H - bh, W, bh);
  // what is written over the shot
  if (sh.title) { const t0 = sh.titleAt || 0; titleCard(lt - t0, d - t0, sh.title[0], sh.title[1], bh + 86) }
  const ca = c01((lt - .6) / .6) * c01((d - lt - .6) / .5);
  if (sh.cap && ca > 0) { ctx.globalAlpha = ca; const w = tw(sh.cap, 27) + 90; rr(W / 2 - w / 2, H - bh - 96, w, 58, 29, INK + 'c4'); outlined(sh.cap, W / 2, H - bh - 66, 27, CREAM); ctx.globalAlpha = 1 }
  if (sh.plate && ca > 0) { const p = sh.plate, k = eout((lt - .45) / .5), x0 = 64 - (1 - k) * 90, y0 = H - bh - 160; ctx.globalAlpha = ca;
    rr(x0 + 4, y0 + 6, 500, 128, 18, '#00000055'); rr(x0, y0, 500, 128, 18, INK + 'dc'); rr(x0, y0 + 16, 8, 96, 4, p[5]);
    circ(x0 + 62, y0 + 48, 30, p[5]); text(p[0].charAt(0), x0 + 62, y0 + 49, 28, '#3a2718', 'center');
    text(p[0], x0 + 106, y0 + 38, 31, GOLD); text(p[1], x0 + 106, y0 + 68, 16, SOFT);
    const q = '"' + p[2] + '"'; text(q.slice(0, Math.max(0, Math.floor((lt - .9) * 30))), x0 + 34, y0 + 102, 19, CREAM);
    // the row of places at the foot: one more lit with every house
    for (let i = 0; i < p[4]; i++) { const x = W / 2 + (i - (p[4] - 1) / 2) * 30, on = i < p[3], nw = i === p[3] - 1; circ(x, H - bh - 22, on ? (nw ? 8 + 4 * back(c01((lt - .75) / .3)) - 4 : 8) : 5, on ? GOLD : '#ffffff55') }
    ctx.globalAlpha = 1 }
  if (sh.review && ca > 0) { ctx.globalAlpha = ca; const y0 = H - bh - 170, rv = S.ui && S.ui.review; rr(W / 2 - 400, y0, 800, 140, 22, INK + 'cc');
    outlined(rv ? '한줄평 · ' + rv.title : '첫 이웃과 함께한 밤', W / 2, y0 + 42, 32, GOLD); wrap(rv ? rv.line : S.day + '일차, 캠핑장에 첫 이웃이 생겼어요. 모닥불 앞의 자리가 하나 늘었어요.', W / 2, y0 + 96, 19, CREAM, 720); ctx.globalAlpha = 1 }
  if (sh.row) nbRow(lt, sh.row.got, bh + 130, sh.row.top);
  if (sh.chapter) { const a = c01((lt - .4) / .8) * c01((d - lt - .3) / .8), k = eout((lt - .4) / 1.4); ctx.globalAlpha = a; text(sh.chapter[0], W / 2, H / 2 - 74, 22, SOFT, 'center'); outlined(sh.chapter[1], W / 2, H / 2 - 22, 64, GOLD);
    rr(W / 2 - 180 * k, H / 2 + 26, 360 * k, 3, 2, GOLD + 'cc'); ctx.globalAlpha = a * c01((lt - 1.5) / .8); text(sh.chapter[2], W / 2, H / 2 + 66, 24, CREAM, 'center'); ctx.globalAlpha = 1 }
  if (sh.note) { const a = c01(lt / .5) * c01((d - lt) / .5); ctx.globalAlpha = a; outlined(sh.note[0], W / 2, H / 2 - 20, 40, GOLD); text(sh.note[1], W / 2, H / 2 + 30, 18, SOFT, 'center'); ctx.globalAlpha = 1 }
  if (sh.journal) journal(sc, sh, lt, T, bh);
  if (sh.credits) credits(sc, sh, lt, T, bh);
  // skip, and for the first seconds how to go on
  ctx.globalAlpha = Math.min(1, bh / 62) * .9; rr(24, 12, 136, 38, 19, '#ffffff26'); text('건너뛰기', 92, 32, 18, '#ffffffd0', 'center');
  const ha = c01((T - sc.t0 - 1.2) / .8) * c01((7 - (T - sc.t0)) / 1); if (ha > 0) { ctx.globalAlpha = ha * .7; text('화면을 누르면 다음 장면으로 넘어가요', W - 28, H - bh / 2, 15, '#ffffff', 'right') }
  ctx.globalAlpha = 1 }

// the camping journal: a page that lands, numbers that count up, the neighbours' stamps pressed on one by one, a seal
function journal(sc, sh, lt, T, bh) { const a = c01((lt - 1.6) / .6) * c01((sh.d - lt - .4) / .6); if (a <= 0) return; const ids = sh.journal, cw = 760, ch = 452, k = back(c01((lt - 1.6) / .5));
  const rv = S.ui && S.ui.review, built = S.placed.filter(p => BLD[p.type] && p.type !== 'house').length;
  ctx.save(); ctx.globalAlpha = a; ctx.translate(W / 2, H / 2 + (1 - k) * 40); ctx.rotate(rad(-1.5 * (1 - k) - .6)); ctx.scale(.9 + .1 * k, .9 + .1 * k); const x0 = -cw / 2, y0 = -ch / 2;
  rr(x0 + 8, y0 + 12, cw, ch, 26, '#00000066'); rr(x0, y0, cw, ch, 26, '#f3dfb0'); rr(x0 + 12, y0 + 12, cw - 24, ch - 24, 18, '#fff8e4');
  for (let i = 0; i < 9; i++) { ctx.fillStyle = '#eadfc2'; ctx.fillRect(x0 + 50, y0 + 104 + i * 38, cw - 100, 1.5) }
  text('캠핑 일지', 0, y0 + 52, 36, '#7a4a22', 'center'); rr(-150, y0 + 80, 300, 3, 2, '#d9b98a');
  const cnt = (v, at) => Math.round(v * eout((lt - at) / .9));
  [[cnt(S.day, 2.3) + '일', '함께한 날'], [cnt(ids.length, 2.5) + '집', '이웃'], [cnt(built, 2.7) + '곳', '지은 시설'], [cnt(S.best || 0, 2.9) + ' G', '하루 최고 매출']].forEach((s, i) => { const cx = x0 + cw * (i + .5) / 4;
    ctx.globalAlpha = a * c01((lt - 2.2 - i * .2) / .3); text(s[0], cx, y0 + 132, 36, '#3a2718', 'center'); text(s[1], cx, y0 + 170, 16, '#8a6540', 'center') });
  // the stamps
  ids.forEach((id, i) => { const at = 4 + i * .26, p = c01((lt - at) / .28); if (p <= 0) return; const key = sc.i + 's' + i; if (!sc.fired[key]) { sc.fired[key] = 1; if (lt - at < .4) tone(SCALE[i % 8], .16, 'triangle', .4) }
    const cx = x0 + cw * (i + .5) / ids.length * .86 + cw * .07, cy = y0 + 244, s = 1.6 - .6 * back(p), rot = ((i * 37) % 11 - 5) * .03;
    ctx.save(); ctx.globalAlpha = a * c01(p * 3); ctx.translate(cx, cy); ctx.rotate(rot); ctx.scale(s, s); circ(2, 3, 30, '#00000026'); circ(0, 0, 30, NBCOL[id] || GOLD); ctx.strokeStyle = '#fff8e4'; ctx.lineWidth = 3; ctx.setLineDash([5, 4]); ctx.beginPath(); ctx.arc(0, 0, 25, 0, TAU); ctx.stroke(); ctx.setLineDash([]);
    text(nameOf(id).charAt(0), 0, 1, 26, '#3a2718', 'center'); ctx.restore(); ctx.globalAlpha = a * c01((lt - at - .2) / .3); text(nameOf(id), cx, cy + 46, 14, '#8a6540', 'center') });
  const ra = c01((lt - 6.4) / .5); ctx.globalAlpha = a * ra; rr(-150, y0 + 312, 300, 2, 1, '#d9b98a'); text('한줄평', 0, y0 + 334, 16, '#b5762f', 'center'); text(rv ? rv.title : '숲속 마을의 캠프지기', 0, y0 + 366, 28, '#3a2718', 'center');
  wrap(rv ? rv.line : '빈 집터 여덟 곳에 모두 불이 켜졌어요. 모닥불 둘레가 다시 북적여요.', 0, y0 + 406, 17, '#6b4a2c', cw - 140);
  // the seal: thumps down last
  const sp = c01((lt - 7.6) / .22); if (sp > 0) { const key = sc.i + 'seal'; if (!sc.fired[key]) { sc.fired[key] = 1; if (lt - 7.6 < .4) { sfx('thud', 1.1, .9); sc.punch = T; sc.punchK = .03 } }
    ctx.save(); ctx.globalAlpha = a * c01(sp * 2) * .88; ctx.translate(x0 + cw - 104, y0 + 82); ctx.rotate(rad(-14)); const s = 2.2 - 1.2 * eout(sp); ctx.scale(s, s); ctx.strokeStyle = '#c9412b'; ctx.lineWidth = 4; ctx.beginPath(); ctx.arc(0, 0, 44, 0, TAU); ctx.stroke(); ctx.lineWidth = 1.5; ctx.beginPath(); ctx.arc(0, 0, 37, 0, TAU); ctx.stroke();
    text('마을', 0, -11, 23, '#c9412b', 'center'); text('완성', 0, 15, 23, '#c9412b', 'center'); ctx.restore() }
  ctx.restore(); ctx.globalAlpha = 1 }

// the credits roll up over the camp; then the last card, which waits for a tap
function credits(sc, sh, lt, T, bh) { const g = ctx.createLinearGradient(W / 2 - 420, 0, W / 2 + 420, 0); g.addColorStop(0, '#0b162400'); g.addColorStop(.3, '#0b1624b0'); g.addColorStop(.7, '#0b1624b0'); g.addColorStop(1, '#0b162400');
  ctx.globalAlpha = c01(lt / 1.2); ctx.fillStyle = g; ctx.fillRect(0, bh, W, H - bh * 2);
  let total = 0; for (const l of CREDITS) total += (l[1] || 24) + 14; const speed = 52, endAt = (H - 124 + total) / speed, at = lt;
  if (!sc.credInit) { sc.credInit = 1; sh.d = endAt + 14 }   // (the shot lasts as long as the roll, and the last card waits 14 s for a tap)
  if (sc.credSkip && !sc.credJump) { sc.credJump = 1; sc.at -= Math.max(0, endAt - lt); return }
  let y = H - bh + 20 - at * speed; ctx.save(); ctx.beginPath(); ctx.rect(0, bh, W, H - bh * 2); ctx.clip();
  for (const l of CREDITS) { const size = l[1] || 24; if (l[0] && y > bh - 60 && y < H - bh + 60) { ctx.globalAlpha = c01((y - bh) / 70) * c01((H - bh - y) / 70); outlined(l[0], W / 2, y, size, l[2] || CREAM) } y += size + 14 } ctx.restore();
  const e = lt - endAt; if (e > 0) { sc.credEnd = 1; const a = c01(e / 1); ctx.globalAlpha = a; const k = back(c01(e / .8)); ctx.save(); ctx.translate(W / 2, H / 2 - 30); ctx.scale(.8 + .2 * k, .8 + .2 * k); ctx.font = '92px "Titan One", Jua, sans-serif'; ctx.textAlign = 'center'; ctx.textBaseline = 'middle'; ctx.lineJoin = 'round'; ctx.lineWidth = 16; ctx.strokeStyle = '#8a3a1acc'; ctx.strokeText('Healing Forest', 0, 0); ctx.fillStyle = '#fff6e2'; ctx.fillText('Healing Forest', 0, 0); ctx.restore();
    ctx.globalAlpha = a * c01((e - .8) / .6); outlined('고마워요!', W / 2, H / 2 + 56, 40, GOLD); ctx.globalAlpha = a * c01((e - 1.8) / .6) * (.6 + .4 * Math.sin(T * 3)); text('화면을 누르면 캠핑장으로 돌아가요', W / 2, H - bh - 40, 20, CREAM, 'center'); }
  ctx.globalAlpha = 1 }
})();
