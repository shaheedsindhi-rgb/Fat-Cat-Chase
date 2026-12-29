/* ------------------------------------------------------------------
   12. THE STAGE AND THE CHASE ON SCREEN
   Reads the rules' state, never changes it.
   ------------------------------------------------------------------ */
const Stage = {
  cv: null, c: null, w: 1, h: 1, dpr: 1, cap: 2, scale: 1, units: 440, ground: 1, focus: 117, calm: false,
  fit() {
    const r = this.cv.parentElement.getBoundingClientRect();
    this.w = Math.max(200, Math.round(r.width)); this.h = Math.max(200, Math.round(r.height));
    this.dpr = Math.min(window.devicePixelRatio || 1, this.cap);
    const W = Math.round(this.w * this.dpr), H = Math.round(this.h * this.dpr);
    if (this.cv.width !== W || this.cv.height !== H) { this.cv.width = W; this.cv.height = H; }
    const shape = this.w / this.h, wide = clamp((shape - .62) / 1.2, 0, 1);
    this.units = clamp(440 * Math.max(1, shape / .62), 440, 980);
    this.scale = this.w / this.units;
    this.ground = lerp(.655, .72, wide) * this.h / this.scale;
    this.focus = this.units * lerp(.27, .235, wide);
  },
  /* If a phone can't keep up, draw fewer pixels rather than fewer frames. */
  times: [],
  pace(ms) {
    if (ms > 200) { this.times.length = 0; return false; }
    this.times.push(ms);
    if (this.times.length < 100) return false;
    const mean = this.times.reduce((a, b) => a + b, 0) / this.times.length; this.times.length = 0;
    if (mean > 24 && this.cap > 1.1 && this.dpr > 1.1) { this.cap = Math.max(1, Math.min(this.cap, this.dpr) - .4); this.fit(); return true; }
    return false;
  }
};

const Places = { cache: new Map(), get(id) {
  const key = id + '@' + (Stage.scale * Stage.dpr).toFixed(3);
  let b = this.cache.get(key);
  if (!b) { b = new Backdrop(id, Stage.scale * Stage.dpr); this.cache.set(key, b); while (this.cache.size > 2) this.cache.delete(this.cache.keys().next().value); }
  return b;
} };

/* Words that pop up are painted once and kept. */
const Words = { cache: new Map(), get(text, color, size, k) {
  const key = text + color + size + k.toFixed(2);
  let w = this.cache.get(key);
  if (w) return w;
  const word = setWord(text, 30), pad = 24, cv = document.createElement('canvas'), s = size / 100 * k;
  cv.width = Math.max(1, Math.ceil((word.width + pad * 2) * s)); cv.height = Math.max(1, Math.ceil((130 + pad * 2) * s));
  const c = cv.getContext('2d'); chonk(c, text, cv.width / 2, (pad + 115) * s, size * k, color);
  w = { cv, w: cv.width / k, h: cv.height / k }; this.cache.set(key, w);
  while (this.cache.size > 70) this.cache.delete(this.cache.keys().next().value);
  return w;
} };

/* Round portraits of the mice for the chase bar, map and book. */
const FACE_AT = { squeak: [9, -19, 25], dash: [9, -19, 25], dig: [11, -21, 26], tin: [7, -22, 28], gold: [7, -30, 32], boo: [0, -25, 28], snap: [4, -52, 26], chunk: [6, -61, 31], boing: [2, -57, 31], float: [4, -51, 25], sling: [2, -52, 26],
  ninja: [9, -46, 26], cheddar: [7, -66, 32], baroness: [8, -58, 30], shadow: [9, -47, 28], king: [6, -70, 38], mecha: [3, -46, 38] };
function mouseBadge(type, px, bg) {
  const k = Math.min(3, window.devicePixelRatio || 1), cv = document.createElement('canvas'); cv.width = cv.height = Math.round(px * k); cv.className = 'badge';
  const c = cv.getContext('2d'), [x, y, r] = FACE_AT[type] || FACE_AT.squeak, s = cv.width / 2;
  c.translate(s, s); const disc = oval(0, 0, s * .93); fill(c, disc, INK); const inner = oval(0, 0, s * .83); fill(c, inner, bg || mix(RATS[type].light, '#ffffff', .35));
  c.save(); c.clip(inner); c.scale(s / r * .86, s / r * .86); c.translate(-x, -y); drawMouse(c, { type, t: .4, phase: 0, run: 0, panic: 0, act: 'run', k: 0, hp: 9, hp0: 9, sees: 0, popped: type === 'float' }); c.restore();
  return cv;
}
/* A menu icon as its own little canvas. */
function iconCanvas(id, px, cls = 'icon') {
  const k = Math.min(3, window.devicePixelRatio || 1), cv = document.createElement('canvas'); cv.width = cv.height = Math.round(px * k); cv.className = cls; cv.style.width = cv.style.height = px + 'px';
  const c = cv.getContext('2d'); c.scale(cv.width / 52, cv.width / 52); c.translate(26, 26); drawIcon(c, id); return cv;
}

const TRAILS = {
  none: null,
  paws: { every: .11, kind: 'pawprint' }, hearts: { every: .09, kind: 'heart' }, bubbles: { every: .07, kind: 'bubble' }, leaves: { every: .08, kind: 'leaf' },
  bones: { every: .1, kind: 'bone' }, embers: { every: .035, kind: 'ember' }, stars: { every: .05, kind: 'spark' }
};
const LEAVES = ['#e8544a', '#f0953a', '#ffcf3f', '#c97a2d'];

class ChaseView {
  constructor(g, look) {
    this.g = g; this.look = look; this.t = 0; this.cam = 0; this.zoom = 1; this.focus = Stage.focus; this.shake = 0; this.kick = 0;
    this.bits = []; this.words = []; this.splats = []; this.taps = []; this.flash = 0; this.bolts = null; this.dot = null; this.cone = 0;
    this.phase = 0; this.fat = g.cat.fat; this.fatV = 0; this.sx = 1; this.sy = 1; this.sv = 0; this.jigX = 0; this.jigVX = 0; this.jigY = 0; this.jigVY = 0; this.air = 0; this.tilt = 0;
    this.blink = 2; this.mood = 'calm'; this.moodT = 0; this.trailT = 0; this.path = []; this.mouse = new Map(); this.twitch = 0; this.lastV = 0; this.nod = 0; this.guide = 0;
    this.back = Places.get(WORLDS[g.world].id); this.world = g.world; this.fade = 0;
    this.dark = null;
  }
  resize() { this.back = Places.get(WORLDS[this.world].id); this.focus = Stage.focus; this.dark = null; }

  /* ---- little helpers for effects ---- */
  bit(kind, x, h, o = {}) { if (this.bits.length > 190) this.bits.shift(); this.bits.push(Object.assign({ kind, x, h, vx: 0, vh: 0, g: 0, life: .6, ttl: .6, size: 6, rot: 0, vr: 0, color: '#fff' }, o, { ttl: o.life || .6 })); }
  dust(x, h, n, o = {}) { for (let i = 0; i < n; i++) this.bit('dust', x + (Math.random() - .5) * 26, h + Math.random() * 7, { vx: (o.vx || 0) + (Math.random() - .5) * (o.spread || 90), vh: 20 + Math.random() * (o.up || 70), life: .35 + Math.random() * .35, size: (o.size || 6) * (.7 + Math.random() * .8), color: o.color || 'rgba(255,250,235,.75)', g: 40 }); }
  burst(kind, x, h, n, o = {}) { for (let i = 0; i < n; i++) { const a = Math.random() * TAU, v = (o.v || 190) * (.45 + Math.random() * .75); this.bit(kind, x, h, { vx: Math.cos(a) * v + (o.vx || 0), vh: Math.sin(a) * v + (o.up || 90), g: o.g === undefined ? 620 : o.g, life: (o.life || .7) * (.7 + Math.random() * .5), size: (o.size || 7) * (.7 + Math.random() * .6), rot: Math.random() * TAU, vr: (Math.random() - .5) * 14, color: Array.isArray(o.color) ? o.color[i % o.color.length] : o.color || '#ffd84d' }); } }
  say(text, x, h, o = {}) { if (this.words.length > 6) this.words.shift(); this.words.push({ text, x, h, t: 0, ttl: o.ttl || .95, size: o.size || 20, color: o.color || '#fff', fixed: !!o.fixed, rise: o.rise === undefined ? 62 : o.rise }); }
  jolt(n) { if (Store.save.set.shake && !Stage.calm) this.shake = Math.max(this.shake, n); }
  feel(mood, time) { this.mood = mood; this.moodT = time; }
  squash(v) { this.sv += v; }

  /* ---- turn rule events into pictures and sounds ---- */
  on(e) {
    const g = this.g, c = g.cat, cx = c.x, front = c.x + g.front;
    switch (e.type) {
      case 'tap': Sound.play('tap', c.v); this.jigVY += 14 * (.3 + this.fat); this.squash(e.soft ? .5 : .28); if (e.soft) this.dust(cx - 34, 2, 1, { vx: -80 }); else if (c.ground && Math.random() < .55) this.dust(cx - 40, 0, 1, { vx: -c.ve * .25, size: 5 }); break;
      case 'go': Sound.play('go'); this.say('GO!', 0, 0, { fixed: true, size: 52, color: '#ffd84d', ttl: .7 }); this.dust(cx - 30, 0, 9, { vx: -170, size: 9 }); this.squash(-2.4); break;
      case 'jump': Sound.play(e.second ? 'jump2' : 'jump'); this.squash(3.4); this.dust(cx, c.h, e.second ? 7 : 5, { vx: -60 }); break;
      case 'slam': Sound.play('slam'); this.squash(2); break;
      case 'land': if (e.cat) { this.squash(-3 - 2 * this.fat); this.jigVY -= 90 + 120 * this.fat; Sound.play(e.strong ? 'thud' : 'land'); this.dust(cx, 0, e.strong ? 14 : 5, { spread: e.strong ? 330 : 130, size: e.strong ? 9 : 6 }); if (e.strong) { this.jolt(5 + 5 * Math.min(1, this.fat)); this.bit('ring', cx + 20, 3, { life: .4, size: 90 + 110 * Math.min(1.2, this.fat), color: 'rgba(255,250,235,.8)' }); buzz(18); } } break;
      case 'spawn': if (!e.m.decoy) { Sound.play('spawn'); this.dust(e.m.x, 0, 6); } break;
      case 'wave': if (e.boss) { Sound.play('boss'); Sound.music('boss'); this.jolt(6); } break;
      case 'trip': Sound.play('trip'); this.dust(e.m.x, 0, 4); break;
      case 'sprint': Sound.play('sprint'); this.dust(e.m.x - 16, 0, 5, { vx: -90 }); break;
      case 'drop': Sound.play('drop'); break;
      case 'stomp': Sound.play('stomp'); this.jolt(e.soft ? 4 : 7); this.dust(e.m.x, 0, 9, { spread: 240, size: 8 }); break;
      case 'hop': Sound.play('hop'); this.dust(e.m.x, 0, 3); break;
      case 'dive': Sound.play('dive'); this.burst('shard', e.m.x, 4, 7, { color: ['#8a5a3a', '#a9744c'], v: 130, size: 5 }); break;
      case 'rise': Sound.play('rise'); this.burst('shard', e.m.x, 4, 12, { color: ['#8a5a3a', '#a9744c', '#64402a'], v: 190, size: 6 }); break;
      case 'throw': Sound.play('throw'); break;
      case 'vanish': Sound.play('vanish'); for (const x of [e.from, e.m.x]) for (let i = 0; i < 9; i++) this.bit('smoke', x + (Math.random() - .5) * 30, 14 + Math.random() * 30 * e.m.scale, { vx: (Math.random() - .5) * 60, vh: 20 + Math.random() * 40, life: .5 + Math.random() * .3, size: 10 + Math.random() * 9, color: '#5a5480' }); this.say('POOF', e.from, 60, { size: 17, color: '#cfc7ff', ttl: .6 }); break;
      case 'fade': case 'unfade': Sound.play('fade'); break;
      case 'roll': Sound.play('roll'); break;
      case 'summon': Sound.play('summon'); this.say('GUARDS!', e.m.x - 20, 150, { size: 20, color: '#ff9db0' }); break;
      case 'rocket': Sound.play('rocket'); this.dust(e.m.x - 30, 60, 6, { color: 'rgba(230,236,245,.8)' }); break;
      case 'laser': Sound.play('beam'); this.jolt(4); break;
      case 'hover': Sound.play('hover'); break;
      case 'break': Sound.play('break'); this.jolt(12); this.burst('shard', e.m.x, 50, 26, { color: ['#c3cede', '#8b9bb3', '#ff6a55', '#ffd24a'], v: 330, size: 9, life: 1 }); this.burst('star', e.m.x, 50, 8, { v: 240 }); this.say('EJECT!', e.m.x, 120, { size: 26, color: '#ffd84d' }); buzz([30, 40, 60]); break;
      case 'bonk': {
        const trap = e.kind === 'trap'; Sound.play(trap ? 'snaptrap' : e.kind === 'slip' ? 'slip' : 'bonk'); if (trap) Sound.play('bonk'); buzz(45);
        this.jolt(9); this.squash(-3); this.feel('dizzy', .65); this.burst('star', front - 10, c.h + 50, 6, { v: 180 }); this.dust(cx, 0, 7);
        this.say(e.kind === 'slip' ? 'WHOOPS' : trap ? 'SNAP!' : 'BONK!', cx + 30, 110, { size: 24, color: '#ff8f7a' }); if (e.what && e.what.state === 'knocked') { e.what.vx = c.ve * .5 + 120; e.what.spin = 7; e.what.fly = 260; } break;
      }
      case 'goo': case 'cheesed': Sound.play(e.type === 'goo' ? 'goo' : 'splat'); buzz(30); this.squash(-1.5); this.say('STUCK!', cx + 20, 105, { size: 20, color: e.type === 'goo' ? '#c4f06a' : '#ffd84d' });
        if (e.type === 'cheesed') { this.burst('blob', front, 40, 9, { color: ['#ffd24a', '#eda92c'], v: 170 }); for (let i = 0; i < 4; i++) this.splats.push({ x: .16 + Math.random() * .68, y: .1 + Math.random() * .42, r: 26 + Math.random() * 30, t: 0, s: Math.random() * 9 }); } else this.burst('blob', cx + 20, 6, 8, { color: ['#a8e05f', '#79b63c'], v: 150 }); break;
      case 'smash': { const y = e.p.h * .5; Sound.play('smash'); if (!e.by) { this.jolt(5); this.say('+' + fmt(e.got), e.p.x, 90, { size: 17, color: '#ffd84d' }); } this.burst('shard', e.p.x, y, 11, { color: SHARDS[e.p.kind] || ['#fff'], v: 260, vx: e.by ? 0 : c.ve * .5, size: 8 }); break; }
      case 'treat': Sound.play('treat'); this.bit('spark', e.p.x, e.p.h, { life: .3, size: 10, vh: 50 }); break;
      case 'catnip': Sound.play('catnip'); this.say('CATNIP!', cx + 30, 118, { size: 21, color: '#b9f27c' }); this.burst('leaf', cx + 30, 60, 8, { color: ['#5cc36a', '#8fdc85'], g: 120, life: 1 }); break;
      case 'milk': Sound.play('milk'); this.say('+1 LIFE', cx + 30, 118, { size: 21, color: '#ff9db0' }); this.burst('heart', cx + 30, 60, 6, { g: -60, v: 90, life: 1, color: '#ff4d63' }); break;
      case 'charged': Sound.play('charged'); break;
      case 'notoy': Sound.play('notoy'); break;
      case 'toy': if (e.id !== 'cone' && e.id !== 'zap') Sound.play(e.id); this.feel('focus', .3); break;
      case 'caughtfish': Sound.play('charged'); break;
      case 'tangle': Sound.play('tangle'); this.say('TANGLED', e.m.x, 70 * e.m.scale, { size: 18, color: '#ffb3c6' }); break;
      case 'fishhit': Sound.play('hurt'); this.burst('star', e.m.x, e.m.h + 24, 4, { v: 150 }); break;
      case 'splat': Sound.play('splat'); this.burst('blob', e.x, e.h + 8, 16, { color: ['#c77f3d', '#9c5b24', '#e0a05c'], v: 260, size: 9 }); this.bit('ring', e.x, e.h + 3, { life: .35, size: e.r, color: 'rgba(224,160,92,.9)' }); break;
      case 'baitdown': this.dust(e.o.x, 0, 4); break;
      case 'nibble': Sound.play('tangle'); this.say('OOH, CHEESE', e.m.x, 70 * e.m.scale, { size: 17, color: '#ffd84d' }); break;
      case 'laserpointer': this.dot = e.m; this.say('HUH?', e.m.x, 74 * e.m.scale + e.m.h, { size: 19, color: '#ff9db0' }); break;
      case 'cone': Sound.play('cone'); this.cone = .4; for (const m of e.list) this.burst('ice', m.x, m.h + 20, 8, { color: ['#fff', '#8fe3ff', '#c9f3ff'], v: 150, size: 6 }); this.say('BRRR!', e.list[0].x, 80, { size: 22, color: '#8fe3ff' }); break;
      case 'zap': Sound.play('zap'); this.jolt(8); this.flash = .16; this.bolts = { t: .32, list: e.list }; for (const m of e.list) this.burst('spark', m.x, m.h + 20, 7, { v: 220, color: '#ffe14d', g: 0, life: .4 }); buzz(35); break;
      case 'cuke': this.feel('scared', 1.4); this.jolt(5); this.dust(cx - 40, 0, 10, { vx: -220, size: 9 }); this.cuke = { x: cx - 70, t: 0 }; this.say('NOPE!', cx + 20, 130, { size: 27, color: '#8fdc85' }); break;
      case 'shaken': this.say('SHAKEN', e.m.x, 60 * e.m.scale, { size: 16, color: '#ffe9c0', ttl: .7 }); break;
      case 'pop': Sound.play('pop'); this.burst('shard', e.m.x, e.m.h + 100, 9, { color: ['#ff5c6c', '#d53a50'], v: 210, size: 6 }); this.say('POP!', e.m.x, e.m.h + 90, { size: 22, color: '#ff8f9a' }); break;
      case 'puff': Sound.play('puff'); for (let i = 0; i < 12; i++) this.bit('smoke', e.m.x + (Math.random() - .5) * 40, 16 + Math.random() * 60, { vx: (Math.random() - .5) * 90, vh: 30, life: .5, size: 13, color: '#8d86ab' }); this.say('FAKE!', e.m.x, 110, { size: 22, color: '#cfc7ff' }); break;
      case 'groundhit': Sound.play('groundhit'); this.burst('blob', e.z.x, Math.max(4, e.z.h), 6, { color: { blob: ['#ffd24a', '#eda92c'], clod: ['#8a5a3a', '#64402a'], rocket: ['#ffb02e', '#ff5f4c'], wheel: ['#ffd24a', '#f2b531'] }[e.z.kind] || ['#e6e0d0'], v: 160, size: 6 }); if (e.z.kind === 'rocket') { this.jolt(5); this.dust(e.z.x, 4, 8, { size: 10 }); } break;
      case 'stompguard': Sound.play('hurt'); this.say('+' + fmt(e.got), e.z.x, 70, { size: 18, color: '#ffd84d' }); this.dust(e.z.x, 6, 7); this.burst('star', e.z.x, 20, 4, { v: 150 }); break;
      case 'hurt': {
        const m = e.m; Sound.play(e.by === 'bite' ? 'bite' : 'hurt'); if (e.by === 'bite') { Sound.play('hurt'); this.jolt(m.boss ? 7 : 4); buzz(16); this.dust(m.x, 0, 6); }
        this.burst(m.type === 'tin' ? 'shard' : 'star', m.x, m.h + 28 * m.scale, m.type === 'tin' ? 9 : 6, { color: m.type === 'tin' ? ['#cdd7e3', '#2f8fd0', '#ffd24a'] : '#ffd84d', v: 220 });
        this.say(m.boss ? 'CHOMP!' : 'CLANK!', m.x, 70 * m.scale + m.h, { size: m.boss ? 25 : 20, color: '#fff' }); break;
      }
      case 'catch': {
        const m = e.m; Sound.play(m.boss ? 'bosscatch' : 'catch', e.streak); buzz(m.boss ? [40, 40, 90] : 22); this.jolt(m.boss ? 16 : 5); this.squash(-2.6); this.jigVY -= 130; this.fatV += .55 + m.fat * 3;
        this.burst(m.type === 'gold' ? 'spark' : 'star', m.x, m.h + 24, m.boss ? 22 : 7, { v: m.boss ? 360 : 210, color: ['#ffd84d', '#fff', '#ff9db0'] }); for (let i = 0; i < (m.boss ? 14 : m.type === 'gold' ? 12 : 4); i++) this.bit('treat', m.x, m.h + 24, { vx: (Math.random() - .3) * 220, vh: 190 + Math.random() * 200, g: 700, life: .9, size: 8, vr: 8 }); this.dust(m.x, 4, 8);
        this.say('+' + fmt(e.got), m.x - 10, m.h + 64, { size: m.boss ? 38 : 25, color: '#ffd84d', ttl: 1.1 });
        const word = m.boss ? 'BOSS DOWN!' : e.air ? 'AIR POUNCE!' : e.streak >= 3 ? e.streak + ' IN A ROW' : ['CHOMP!', 'GULP!', 'GOTCHA!', 'NOM!'][Math.floor(Math.random() * 4)];
        this.say(word, 0, 0, { fixed: true, size: m.boss ? 40 : e.air ? 30 : 25, color: m.boss ? '#ff9db0' : e.air ? '#8fe3ff' : '#fff', ttl: m.boss ? 1.5 : .85 }); if (m.boss) this.flash = .22; break;
      }
      case 'escape': Sound.play('escape'); if (e.m.type !== 'gold') { this.feel('sad', 1.3); buzz(60); } this.say(e.m.type === 'gold' ? 'GOLDIE GOT AWAY' : 'IT GOT AWAY', 0, 0, { fixed: true, size: 25, color: '#ffb3a6', ttl: 1.2 }); this.hole = { x: e.m.hole, t: 0 }; break;
      case 'zoomies': Sound.play('zoomies'); this.say('ZOOMIES!', 0, 0, { fixed: true, size: 44, color: '#ffe14d', ttl: 1.1 }); this.jolt(6); this.dust(cx - 30, 0, 12, { vx: -240, size: 10 }); this.burst('spark', cx, 40, 12, { v: 260, g: 0, color: ['#ffe14d', '#fff'] }); buzz(30); break;
      case 'won': Sound.play('won'); this.feel('happy', 9); this.say(g.level && g.level.boss ? 'WORLD CLEARED!' : 'LEVEL CLEARED!', 0, 0, { fixed: true, size: g.level && g.level.boss ? 32 : 33, color: '#ffd84d', ttl: 2 }); for (let i = 0; i < 46; i++) this.bit('confetti', cx + (Math.random() - .25) * 420, 330 + Math.random() * 180, { vx: c.ve * .5 + (Math.random() - .5) * 120, vh: -40 - Math.random() * 90, g: 60, life: 2, size: 6, rot: Math.random() * 6, vr: (Math.random() - .5) * 12, color: ['#ff5f4c', '#ffd84d', '#38c6c0', '#ff9db0', '#fff'][i % 5] }); break;
      case 'lost': Sound.play('lost'); this.feel('sad', 9); this.say(e.boss ? 'THE BOSS ESCAPED' : 'OUT OF LIVES', 0, 0, { fixed: true, size: 30, color: '#ffb3a6', ttl: 2 }); break;
      case 'world': this.fade = 1; break;
      case 'snack': Sound.play('snack'); break;
    }
  }

  /* ---- movement of everything that is only for show ---- */
  update(dt, moving) {
    const g = this.g, c = g.cat; this.t += dt;
    if (this.world !== g.world && this.fade > 0 && this.fade < .55) { this.world = g.world; this.back = Places.get(WORLDS[g.world].id); }
    if (this.fade > 0) this.fade = Math.max(0, this.fade - dt * 1.2);
    const run = clamp((c.ve - 50) / 270, 0, 1), live = moving ? 1 : 0;
    this.phase += clamp(c.ve * .0092, .4, 4.6) * dt * live * (c.ve > 12 ? 1 : 0);
    /* springs: belly, squash and the way a meal makes the cat swell */
    const acc = clamp((c.ve - this.lastV) / Math.max(dt, .004), -2600, 2600); this.lastV = c.ve;
    const soft = .35 + Math.min(1.4, this.fat);
    this.jigVX += (-this.jigX * 190 - this.jigVX * 9 - acc * .05 * soft) * dt; this.jigX = clamp(this.jigX + this.jigVX * dt, -9 * soft, 9 * soft);
    this.jigVY += (-this.jigY * 230 - this.jigVY * 9 + Math.sin(this.phase * TAU * 2) * 420 * run * soft * (c.ground ? 1 : 0)) * dt; this.jigY = clamp(this.jigY + this.jigVY * dt, -8 * soft, 9 * soft);
    this.sv += ((1 - this.sy) * 260 - this.sv * 15) * dt; this.sy = clamp(this.sy + this.sv * dt, .72, 1.24); this.sx = 1 / Math.sqrt(this.sy);
    this.fatV += ((c.fat - this.fat) * 90 - this.fatV * 9) * dt; this.fat = clamp(this.fat + this.fatV * dt, 0, 2.6);
    this.air = damp(this.air, c.ground ? 0 : 1, 18, dt); this.tilt = damp(this.tilt, c.ground ? (c.stun > 0 ? .12 : 0) : clamp(-c.vh / 1900, -.32, .3), 12, dt);
    this.blink -= dt; if (this.blink < -.13) this.blink = 1.6 + Math.random() * 3; this.moodT -= dt; this.twitch = Math.sin(this.t * 31) * (this.blink < .4 ? .06 : 0);
    this.path.push([this.t, c.h]); while (this.path.length > 60) this.path.shift();
    /* camera */
    const m = g.target(), gap = m ? g.gapTo(m) : 300, room = Stage.units;
    let want = c.ve > 420 ? .9 : 1; if (m) want = clamp(room * .97 / (Stage.focus + g.front + Math.max(120, gap) + 62 * m.scale), .78, 1.1); if (g.phase === 'ready') want = 1.12;
    this.zoom = damp(this.zoom, want, 2.6, dt); this.focus = damp(this.focus, Stage.focus * (1 - .16 * run), 2, dt); this.cam = c.x;
    this.shake = Math.max(0, this.shake - dt * 34); this.flash = Math.max(0, this.flash - dt); this.cone = Math.max(0, this.cone - dt); if (this.bolts && (this.bolts.t -= dt) <= 0) this.bolts = null; if (this.dot && (this.dot.dead || this.dot.daze <= 0)) this.dot = null;
    if (this.cuke && (this.cuke.t += dt) > 1.6) this.cuke = null; if (this.hole && (this.hole.t += dt) > 3) this.hole = null;
    for (const p of g.props) if (p.fly !== undefined) { p.fly -= 900 * dt; p.off = Math.max(0, (p.off || 0) + p.fly * dt); p.slide = (p.slide || 0) + p.vx * dt * (p.off > 0 ? 1 : .2); p.turn = (p.turn || 0) + p.spin * dt * (p.off > 0 ? 1 : 0); }
    /* trail */
    const tr = TRAILS[this.look.trail]; this.trailT -= dt;
    if (tr && live && c.ve > 120 && this.trailT <= 0) { this.trailT = tr.every; const k = tr.kind; this.bit(k, c.x - 46 - 14 * Math.min(1, this.fat), c.h + (k === 'pawprint' ? 0 : 12 + Math.random() * 38), { vx: k === 'pawprint' ? 0 : c.ve * .25, vh: k === 'ember' ? 60 : k === 'bubble' || k === 'heart' ? 34 : k === 'pawprint' ? 0 : 8, g: k === 'leaf' ? 46 : k === 'bone' ? 90 : 0, life: k === 'pawprint' ? 1.1 : .8, size: k === 'ember' ? 6 : 8, rot: Math.random() * 6, vr: (Math.random() - .5) * 5, color: k === 'leaf' ? LEAVES[Math.floor(Math.random() * 4)] : k === 'heart' ? '#ff5f8a' : k === 'spark' ? ['#ffe14d', '#fff', '#c9b6ff'][Math.floor(Math.random() * 3)] : '#fff' }); }
    if (live && c.ground && run > .4 && Math.random() < dt * 13) this.dust(c.x - 34, 0, 1, { vx: -c.ve * .1, size: 4.6 });
    if (g.zooming && live && Math.random() < dt * 40) this.bit('spark', c.x - 40 + Math.random() * 70, c.h + Math.random() * 80, { vx: -40, life: .4, size: 8, color: Math.random() < .5 ? '#ffe14d' : '#fff' });
    for (const b of this.bits) { b.life -= dt; b.vh -= b.g * dt; b.x += b.vx * dt; b.h += b.vh * dt; b.rot += b.vr * dt; if (b.h < 0 && b.g > 200) { b.h = 0; b.vh *= -.35; b.vx *= .6; } } this.bits = this.bits.filter(b => b.life > 0);
    for (const w of this.words) w.t += dt; this.words = this.words.filter(w => w.t < w.ttl); for (const s of this.splats) s.t += dt; this.splats = this.splats.filter(s => s.t < 1.7); for (const s of this.taps) s.t += dt; this.taps = this.taps.filter(s => s.t < .4);
    /* per-mouse show state */
    for (const x of g.mice) { let v = this.mouse.get(x.id); if (!v) this.mouse.set(x.id, v = { phase: Math.random(), panic: 0, sees: 0, run: 0 }); const q = g.gapTo(x), sp = Math.abs(x.v); v.phase += clamp(sp * .0135 / Math.sqrt(x.scale), .3, 5.4) * dt * live * (sp > 14 ? 1 : 0); v.run = damp(v.run, clamp(sp / 190, 0, 1), 12, dt); v.panic = damp(v.panic, q < 150 && !x.boss ? 1 : 0, 7, dt); v.sees = damp(v.sees, q < 330 ? 1 : 0, 6, dt); } if (this.mouse.size > 40) for (const id of this.mouse.keys()) if (!g.mice.some(m2 => m2.id === id)) this.mouse.delete(id);
  }

  /* ---- drawing ---- */
  X(x) { return this.focus / this.zoom + (x - this.cam); }
  draw(c) {
    const g = this.g, k = Stage.scale * Stage.dpr, W = Stage.units, G = Stage.ground, z = this.zoom, sh = this.shake;
    c.setTransform(1, 0, 0, 1, 0, 0); c.globalAlpha = 1; c.lineCap = 'butt';
    c.save(); c.scale(k, k);
    if (g.stats.mirror) { c.translate(W, 0); c.scale(-1, 1); }
    if (sh > 0) c.translate((Math.random() - .5) * sh, (Math.random() - .5) * sh * .8);
    c.translate(0, G); c.scale(z, z);
    const view = { w: W / z + 1, top: G / z + 6, depth: (Stage.h / Stage.scale - G) / z + 8, zoom: z, focus: this.focus / z };
    this.back.draw(c, view, this.cam, this.t); this.back.drawFloor(c, view, this.cam, this.t);
    const seen = (x, m = 90) => { const s = this.X(x); return s > -m && s < view.w + m; };
    if (this.hole && seen(this.hole.x)) at(c, this.X(this.hole.x), 0, 0, 1, 1, () => mouseHole(c, this.t));
    for (const m of g.mice) if (!m.dead && isFinite(m.hole) && seen(m.hole)) at(c, this.X(m.hole), 0, 0, m.boss ? 1.6 : 1, m.boss ? 1.6 : 1, () => mouseHole(c, this.t));
    for (const p of g.props) if (seen(p.x + (p.slide || 0)) && p.state !== 'broken') { const x = this.X(p.x + (p.slide || 0)), off = p.off || 0; if (p.type === 'solid') fill(c, oval(x, 2, p.w * .62, 5), 'rgba(30,14,50,.25)'); at(c, x, -off, p.turn || 0, 1, 1, () => PROP_ART[p.kind](c, this.t + p.id)); }
    for (const p of g.pickups) if (seen(p.x)) at(c, this.X(p.x), -p.h, 0, 1, 1, () => PICKUP_ART[p.kind](c, p));
    if (this.cuke) at(c, this.X(this.cuke.x), -12, this.cuke.t * 1.5, 1.2, 1.2, () => TOY_ART.cuke(c));
    for (const h of g.hazards) if (h.kind !== 'laser' && seen(h.x)) { if (h.h > 0) fill(c, oval(this.X(h.x), 2, 12, 3), 'rgba(30,14,50,.25)'); at(c, this.X(h.x), -h.h, 0, 1, 1, () => HAZARD_ART[h.kind](c, h)); }
    this.friends(c);
    for (const m of g.mice) if (!m.dead && seen(m.x, 160)) this.drawMouse(c, m);
    for (const o of g.shots) if (seen(o.x)) { fill(c, oval(this.X(o.x), 2, o.r * .8, 3.4), 'rgba(30,14,50,.22)'); at(c, this.X(o.x), -o.h, 0, 1, 1, () => SHOT_ART[o.kind](c, o)); }
    this.drawCatHere(c);
    for (const h of g.hazards) if (h.kind === 'laser' && h.owner) this.beam(c, h);
    this.effects(c, view);
    this.drawBits(c);
    c.restore();
    /* things fixed to the screen */
    c.save(); c.scale(k, k);
    if (g.cat.ve > 330 || g.zooming) this.speedLines(c, W, G, z);
    if (g.stats.dark) this.night(c, W, G, z);
    this.arrow(c, W, G, z);
    this.drawWords(c, W, G, z);
    this.splash(c, W);
    for (const s of this.taps) { const q = s.t / .4; c.globalAlpha = 1 - q; line(c, oval(s.x / Stage.scale, s.y / Stage.scale, 14 + 30 * q), '#fff', 4 * (1 - q) + .5); paw(c, s.x / Stage.scale, s.y / Stage.scale, 10 + 5 * q, '#fff'); c.globalAlpha = 1; }
    if (this.flash > 0) { c.globalAlpha = Math.min(.7, this.flash * 4); fill(c, box(0, 0, W, Stage.h / Stage.scale), '#fff'); c.globalAlpha = 1; }
    if (this.fade > 0) { c.globalAlpha = 1 - Math.abs(this.fade - .5) * 2; fill(c, box(0, 0, W, Stage.h / Stage.scale), INK); c.globalAlpha = 1; }
    c.restore();
  }

  drawCatHere(c) {
    const g = this.g, k = g.cat, x = this.X(k.x), lk = this.look, m = g.target(), gap = m ? g.gapTo(m) : 999;
    let mood = k.stun > .02 ? 'dizzy' : k.boost > 0 ? 'scared' : g.zooming ? 'wild' : this.moodT > 0 ? this.mood : gap < 300 ? 'focus' : 'calm'; if (g.phase === 'ready') mood = 'focus';
    const o = { fur: lk.fur, hat: lk.hat, face: lk.face, neck: lk.neck, fat: this.fat, t: this.t, run: clamp((k.ve - 50) / 270, 0, 1), phase: this.phase, air: this.air, rise: clamp(k.vh / 700, -1, 1), tilt: this.tilt, sx: this.sx, sy: this.sy, jigX: this.jigX, jigY: this.jigY,
      lunge: k.lunge * 5, chomp: k.chomp > 0 ? Math.sin(k.chomp / .3 * Math.PI) : 0, blink: this.blink < 0 ? 1 : 0, mood, lookX: 1, lookY: m && m.h > 60 ? -.8 : 0, twitch: this.twitch, wiggle: g.phase === 'ready' ? .35 + k.wiggle : 0, headBob: g.phase === 'ready' ? 6 + 4 * k.wiggle : 0, tail: Math.sin(this.t * 3) * .1 };
    const s = 1 - Math.min(.5, k.h / 420); fill(c, oval(x + 6, 3, (42 + 16 * Math.min(1.4, this.fat)) * s, 7 * s), 'rgba(30,14,50,.3)');
    if (g.zooming || k.boost > 0) for (const [d, a] of [[62, .16], [32, .3]]) { c.save(); c.globalAlpha = a; c.translate(x - d, -k.h); drawCat(c, { ...o, neck: 'none', phase: this.phase - d * .004 }); c.restore(); }
    c.save(); c.translate(x, -k.h); if (k.inv > 0 && k.stun <= 0 && Math.sin(this.t * 40) > .3) c.globalAlpha = .55; drawCat(c, o); c.restore();
    if (k.slow > 0) { c.globalAlpha = Math.min(1, k.slow * 2); for (let i = 0; i < 3; i++) { const a = this.t * 2 + i * 2.1; fill(c, oval(x - 20 + i * 24, -4 - Math.abs(Math.sin(a)) * 5, 11, 5), '#ffd24a'); } c.globalAlpha = 1; }
  }
  /* Kittens and the robot vacuum trot along behind. */
  friends(c) {
    const h = this.look.helpers || {}, n = Math.min(3, Math.ceil((h.kitten || 0) / 3)), run = clamp((this.g.cat.ve - 50) / 270, 0, 1), base = this.g.cat.x - 78 - 16 * Math.min(1.4, this.fat);
    const late = d => { const t = this.t - d; for (let i = this.path.length - 1; i >= 0; i--) if (this.path[i][0] <= t) return this.path[i][1]; return 0; };
    if (h.vacuum) { const x = this.X(base - 6 - n * 38); fill(c, oval(x, 2, 22, 4), 'rgba(30,14,50,.25)'); drawVacuumAt(c, x, this.t, run); }
    for (let i = n - 1; i >= 0; i--) { const up = late(.11 + i * .09), x = this.X(base - i * 38 - Math.sin(this.t * 2 + i) * 4); fill(c, oval(x, 2, 17, 3.4), 'rgba(30,14,50,.25)'); c.save(); c.translate(x, -up); c.scale(.4, .4); drawCat(c, { fur: ['smoky', 'calico', 'snowball'][i], fat: .1, t: this.t + i, run, phase: this.phase * 1.35 + i * .3, air: up > 3 ? 1 : 0, rise: 0, mood: this.g.zooming ? 'wild' : 'happy', turn: 1, neck: 'bell' }); c.restore(); }
    if ((this.g.snacks || []).includes('whistle')) { const up = late(.42), x = this.X(base - n * 38 - (h.vacuum ? 44 : 0)); c.save(); c.translate(x, -up); c.scale(.42, .42); drawCat(c, { fur: 'midnight', fat: .2, t: this.t, run, phase: this.phase * 1.3 + .6, mood: 'focus', turn: 1 }); c.restore(); }
  }
  drawMouse(c, m) {
    const v = this.mouse.get(m.id) || { phase: 0, panic: 0, sees: 1, run: 1 }, x = this.X(m.x), k = m.scale * (MOUSE_SIZE[m.type] || 1) * (m.pilot ? .85 : 1), held = m.freeze > 0 || m.stun > 0 || m.lure > 0, up = m.born < .35 ? Math.sin(m.born / .35 * Math.PI) * 26 : 0;
    if (m.dug) { this.mound(c, x, m); return; }
    const sh = 1 - Math.min(.55, m.h / 300); if (!m.phased) fill(c, oval(x, 2, 25 * m.scale * sh, 4.6 * sh), 'rgba(30,14,50,.28)');
    const shiver = m.freeze > 0 ? 0 : m.stun > 0 ? Math.sin(this.t * 50) * 1.4 : 0;
    const flying = (m.type === 'float' && !m.popped) || m.act === 'hover' || m.h > 30;
    c.save(); c.translate(x + shiver, -m.h - up); if (m.trait === 'swift') { c.globalAlpha = .5; for (let i = 0; i < 3; i++) line(c, new Path2D(`M${-34 * m.scale - i * 7} ${-10 - i * 11}l${-20 - 8 * Math.sin(this.t * 14 + i)} 0`), '#8fe3ff', 3); c.globalAlpha = 1; }
    c.scale(k * (m.daze > 0 && m.v < -8 ? -1 : 1), k); if (m.act === 'trip') c.rotate(.38); if (m.act === 'fallen') c.rotate(.2); if (m.type === 'shadow' && m.act === 'smoke') c.globalAlpha = .6;
    drawMouse(c, { type: m.type, t: m.freeze > 0 ? 1 : this.t + m.id * .37, phase: v.phase, run: held ? 0 : v.run, panic: Math.max(v.panic, held ? .8 : 0), act: m.act, k: m.at0 ? clamp(1 - m.at / m.at0, 0, 1) : 0, hp: m.hp, hp0: m.hp0, sees: v.sees, phased: m.phased, popped: m.popped, pilot: m.pilot, high: m.high, vh: m.vh, air: flying ? 1 : 0, dizzy: m.stun > 0 && m.freeze <= 0 });
    c.restore();
    const top = m.h + up + (m.boss ? 86 : MOUSE_ART[m.type] && ['squeak', 'dash', 'dig', 'tin', 'gold', 'boo'].includes(m.type) ? 48 : 60) * m.scale;
    if (m.hurt > 0) { c.globalAlpha = m.hurt; fill(c, oval(x, -m.h - 28 * m.scale, 30 * m.scale), 'rgba(255,255,255,.6)'); c.globalAlpha = 1; }
    if (m.slow > 0) at(c, x, -m.h - 17 * m.scale, 0, m.scale, m.scale, () => { for (const r of [-.35, .1, .5]) { const e = oval(0, 0, 25, 11, r + Math.sin(this.t * 9) * .05); line(c, e, INK, 4.6); line(c, e, '#ff6f91', 2.4); } });
    if (m.freeze > 0) { const w = 34 * m.scale, h = top - m.h + 6, p = box(x - w, -m.h - h, w * 2, h + 3, 9); c.globalAlpha = .55; fill(c, p, '#8fe3ff'); c.globalAlpha = 1; line(c, p, INK, 5); line(c, p, '#d8f6ff', 2.4); line(c, new Path2D(`M${x - w * .6} ${-m.h - h * .86}L${x - w * .76} ${-m.h - h * .4}M${x + w * .4} ${-m.h - h * .2}L${x + w * .66} ${-m.h - h * .5}`), '#fff', 4); }
    if (m.stun > 0 && m.freeze <= 0) for (let i = 0; i < 3; i++) { const a = this.t * 6 + i * TAU / 3; star(c, x + 6 + Math.cos(a) * 19, -top - 4 + Math.sin(a) * 5, 5, '#ffd84d', 1.6); }
    if (m.lure > 0) { at(c, x + 26 * m.scale, -7, 0, 1.1, 1.1, () => cheeseWedge(c)); heart(c, x + 8, -top - 8 + Math.sin(this.t * 8) * 3, 6); }
    if (!m.boss && m.hp0 > 1) for (let i = 0; i < m.hp0; i++) { const px = x + (i - (m.hp0 - 1) / 2) * 13; heart(c, px, -top - 14, 5, i < m.hp ? '#ff4d63' : '#6b5f80', i < m.hp ? '#c92d49' : '#544a68'); }
    if (m.trait === 'rich') for (let i = 0; i < 3; i++) { const q = (this.t * 1.4 + i / 3) % 1; star(c, x - 20 + i * 20, -m.h - 12 - q * 42, 5 * (1 - q) + 1, '#ffe14d', 0, 4); }
    if (['windup', 'aim', 'charge', 'rockets', 'summon'].includes(m.act) && !held) { const p = 1 + .16 * Math.sin(this.t * 22), hi = m.act === 'aim' && m.type === 'shadow' && m.high; at(c, x - 4, -top - (m.hp0 > 1 && !m.boss ? 34 : 20), 0, p, p, () => { solid(c, 'M-13 -13Q0 -19 13 -13Q19 0 13 9Q6 13 3 13L-2 21L-5 13Q-10 12 -13 9Q-19 0 -13 -13Z', hi ? '#8fe3ff' : '#ff5f4c', 2.4); line(c, 'M0 -10L0 1', '#fff', 5); fill(c, oval(0, 7, 2.8), '#fff'); }); }
  }
  mound(c, x, m) { const k = m.scale, w = Math.sin(this.t * 24) * 2; at(c, x, 0, 0, k, k, () => { solid(c, new Path2D(`M-27 2Q-20 ${-15 - w} -4 ${-19 - w}Q14 ${-19 + w} 26 2Z`), '#a9744c'); fill(c, new Path2D(`M4 ${-19 - w}Q18 -14 26 2L6 2Q12 -8 4 ${-19 - w}Z`), '#7d5233'); for (const [a, b] of [[-14, -7], [-2, -12], [9, -6]]) fill(c, oval(a, b, 3, 2), '#c9976a'); }); if (Math.random() < .5 && this.bits.length < 150) this.bit('shard', m.x + (Math.random() - .5) * 30, 6, { vx: -60 + Math.random() * 60, vh: 110 + Math.random() * 80, g: 700, life: .4, size: 4, color: '#8a5a3a' }); }
  beam(c, h) { const x1 = this.X(h.owner.x) + 26, y = -26 - Math.sin(this.t * 60), a = clamp(h.life / .12, 0, 1), w = 13 + 5 * Math.sin(this.t * 70); c.globalAlpha = a; fill(c, box(-40, y + 6 - w / 2, x1 + 40, w, w / 2), '#ff5f8a'); fill(c, box(-40, y + 6 - w / 4, x1 + 40, w / 2, w / 4), '#fff'); c.globalAlpha = 1; }

  effects(c) {
    const g = this.g, cat = g.cat;
    const ch = g.mice.find(m => m.act === 'charge' && !m.dead); if (ch) { const q = 1 - ch.at / ch.at0; c.globalAlpha = .25 + .35 * Math.abs(Math.sin(this.t * 20)); fill(c, box(-20, -24, this.X(ch.x) + 20, 5 * q + 1), '#ff5f8a'); c.globalAlpha = 1; }
    if (this.dot && this.dot.daze > 0) { const x = this.X(cat.x + g.front + 34 + Math.sin(this.t * 13) * 16), y = -5 - Math.abs(Math.sin(this.t * 9)) * 6; c.globalAlpha = .4; line(c, new Path2D(`M${this.X(cat.x) + 10} ${-cat.h - 50}L${x} ${y}`), '#ff4d63', 2); c.globalAlpha = .4; fill(c, oval(x, y, 12, 6), '#ff4d63'); c.globalAlpha = 1; fill(c, oval(x, y, 6, 4), '#ff2d4a'); fill(c, oval(x, y, 2.6, 1.8), '#fff'); }
    if (this.cone > 0) { const q = 1 - this.cone / .4, x = this.X(cat.x + g.front); c.globalAlpha = .5 * (1 - q); fill(c, new Path2D(`M${x} ${-cat.h - 40}L${x + 460 * easeOut(q)} -190L${x + 460 * easeOut(q)} 10L${x} ${-cat.h - 30}Z`), '#c9f3ff'); c.globalAlpha = 1; }
    if (this.bolts) { let x0 = this.X(cat.x) + 20, y0 = -cat.h - 60; for (const m of this.bolts.list) { const x1 = this.X(m.x), y1 = -m.h - 22 * m.scale, p = new Path2D(); p.moveTo(x0, y0); for (let i = 1; i < 7; i++) p.lineTo(lerp(x0, x1, i / 7) + (Math.random() - .5) * 26, lerp(y0, y1, i / 7) + (Math.random() - .5) * 34); p.lineTo(x1, y1); c.lineJoin = 'round'; line(c, p, INK, 10); line(c, p, '#ffe14d', 5.4); line(c, p, '#fff', 2); x0 = x1; y0 = y1; } }
  }
  drawBits(c) {
    for (const b of this.bits) {
      const x = this.X(b.x), y = -b.h, q = clamp(b.life / b.ttl, 0, 1), s = b.size; if (x < -60 || x > Stage.units / this.zoom + 60) continue;
      switch (b.kind) {
        case 'dust': c.globalAlpha = q * .9; fill(c, oval(x, y, s * (1.6 - q * .6)), b.color); break;
        case 'smoke': c.globalAlpha = q * .85; fill(c, oval(x, y, s * (1.5 - q * .5)), b.color); break;
        case 'star': c.globalAlpha = Math.min(1, q * 2); at(c, x, y, b.rot, 1, 1, () => star(c, 0, 0, s, b.color, 1.4)); break;
        case 'spark': c.globalAlpha = q; star(c, x, y, s * (.4 + q * .6), b.color, 0, 4); break;
        case 'shard': c.globalAlpha = Math.min(1, q * 2); at(c, x, y, b.rot, 1, 1, () => fill(c, poly([-s * .7, -s * .4], [s * .6, -s * .6], [s * .5, s * .6], [-s * .4, s * .5]), b.color)); break;
        case 'blob': c.globalAlpha = Math.min(1, q * 2); fill(c, oval(x, y, s * .7 * (.5 + q * .5)), b.color); break;
        case 'treat': c.globalAlpha = Math.min(1, q * 3); treat(c, x, y, s, b.rot); break;
        case 'heart': c.globalAlpha = Math.min(1, q * 2); heart(c, x, y, s * .8, b.color); break;
        case 'bubble': c.globalAlpha = q; line(c, oval(x, y, s * (1.2 - q * .4)), '#e9fbff', 2); fill(c, oval(x - s * .3, y - s * .4, s * .25), '#fff'); break;
        case 'leaf': c.globalAlpha = Math.min(1, q * 2); at(c, x, y, b.rot, 1, 1, () => { fill(c, new Path2D(`M${-s} 0Q0 ${-s * .8} ${s} 0Q0 ${s * .8} ${-s} 0Z`), b.color); }); break;
        case 'bone': c.globalAlpha = Math.min(1, q * 2); at(c, x, y, b.rot, .42, .42, () => TOY_ART.fish(c)); break;
        case 'ember': c.globalAlpha = q; fill(c, oval(x, y, s * q), q > .6 ? '#ffe14d' : q > .3 ? '#ff9a2e' : '#ff5f4c'); break;
        case 'ice': c.globalAlpha = q; star(c, x, y, s, b.color, 0, 6); break;
        case 'pawprint': c.globalAlpha = q * .8; c.save(); c.translate(x, 5); c.scale(1, .42); paw(c, 0, 0, s, 'rgba(42,26,62,.75)', Math.PI / 2); c.restore(); break;
        case 'confetti': c.globalAlpha = Math.min(1, q * 3); at(c, x, y, b.rot, 1, Math.abs(Math.cos(b.rot * 2)) + .15, () => fill(c, box(-s * .7, -s * .5, s * 1.4, s), b.color)); break;
        case 'ring': c.globalAlpha = q; line(c, oval(x, y, s * easeOut(1 - q), s * .16 * easeOut(1 - q)), b.color, 5 * q); break;
      }
    }
    c.globalAlpha = 1;
  }
  speedLines(c, W, G, z) { const g = this.g, a = g.zooming || g.cat.boost > 0 ? .55 : clamp((g.cat.ve - 330) / 400, 0, .3), n = g.zooming ? 13 : 7; c.globalAlpha = a; c.lineCap = 'round'; for (let i = 0; i < n; i++) { const sp = 1.6 + (i % 4) * .5, L = 70 + (i * 37) % 90, x = W + 120 - ((this.t * 620 * sp + i * 173) % (W + 320)), y = G - 14 - ((i * 61) % 100) / 100 * Math.min(G - 60, 330) * z; line(c, new Path2D(`M${g.stats.mirror ? W - x : x} ${y}l${g.stats.mirror ? -L : L} 0`), '#fff', 2 + (i % 3)); } c.globalAlpha = 1; }
  night(c, W, G, z) {
    const q = .25, H = Stage.h / Stage.scale, w = Math.ceil(W * q), h = Math.ceil(H * q); if (!this.dark || this.dark.width !== w || this.dark.height !== h) { this.dark = document.createElement('canvas'); this.dark.width = w; this.dark.height = h; }
    const d = this.dark.getContext('2d'); d.setTransform(1, 0, 0, 1, 0, 0); d.globalCompositeOperation = 'source-over'; d.clearRect(0, 0, w, h); d.fillStyle = 'rgba(14,8,34,.93)'; d.fillRect(0, 0, w, h); d.scale(q, q); d.globalCompositeOperation = 'destination-out';
    const mir = this.g.stats.mirror, sx = x => { const s = this.X(x) * z; return mir ? W - s : s; }, dir = mir ? -1 : 1, x = sx(this.g.cat.x), y = G - this.g.cat.h * z - 40, hole = (hx, hy, r, a) => { const gr = d.createRadialGradient(hx, hy, r * .25, hx, hy, r); gr.addColorStop(0, `rgba(0,0,0,${a})`); gr.addColorStop(1, 'rgba(0,0,0,0)'); d.fillStyle = gr; d.fillRect(hx - r, hy - r, r * 2, r * 2); };
    hole(x, y, 150, 1); const gr = d.createLinearGradient(x, 0, x + dir * 360, 0); gr.addColorStop(0, 'rgba(0,0,0,.95)'); gr.addColorStop(1, 'rgba(0,0,0,0)'); d.fillStyle = gr; d.beginPath(); d.moveTo(x + dir * 30, y - 6); d.lineTo(x + dir * 380, y - 130); d.lineTo(x + dir * 380, y + 90); d.lineTo(x + dir * 30, y + 10); d.closePath(); d.fill();
    for (const m of this.g.mice) if (!m.dead) hole(sx(m.x), G - m.h * z - 20, m.boss ? 100 : 46, .5); for (const p of this.g.pickups) if (p.kind !== 'treat') hole(sx(p.x), G - p.h * z, 40, .6);
    c.drawImage(this.dark, 0, 0, W, H);
  }
  /* Points at a mouse that has run out of view. */
  arrow(c, W, G, z) {
    const m = this.g.target(); if (!m || this.g.phase !== 'run') return; const x = this.X(m.x) * z; if (x < W - 8) return;
    const mir = this.g.stats.mirror, px = mir ? 40 : W - 40, y = G - 96, p = 1 + .07 * Math.sin(this.t * 9);
    at(c, px, y, 0, p, p, () => { solid(c, mir ? 'M-20 -21L-20 21L-35 0Z' : 'M20 -21L20 21L35 0Z', '#ff5f4c', 2.6); solid(c, oval(0, 0, 25), '#fff', 2.8); const [fx, fy, r] = FACE_AT[m.type] || FACE_AT.squeak; c.save(); c.clip(oval(0, 0, 25)); c.scale(22 / r, 22 / r); c.translate(-fx, -fy); drawMouse(c, { type: m.type, t: .4, phase: 0, run: 0, panic: 0, act: 'run', k: 0, hp: 9, hp0: 9, sees: 0, popped: true, phased: m.phased }); c.restore(); });
    chonk(c, Math.max(1, Math.round(this.g.gapTo(m) / 55)) + ' M', px, y + 46, 12, '#fff', { weight: 32, shine: false });
  }
  drawWords(c, W, G, z) {
    let line2 = 0;
    for (const w of this.words) {
      const pop = w.t < .16 ? easeBack(w.t / .16) : 1, a = clamp((w.ttl - w.t) / .25, 0, 1), img = Words.get(w.text, w.color, w.size, Stage.scale * Stage.dpr); let x, y, k = pop;
      if (w.fixed) { x = W / 2; y = G * .43 + line2 * (w.size + 16) - 8 * w.t; line2++; k = Math.min(pop, pop * (W - 24) / Math.max(img.w, 1)); }
      else { x = this.X(w.x) * z; if (this.g.stats.mirror) x = W - x; y = G - (w.h + w.rise * easeOut(clamp(w.t / w.ttl, 0, 1))) * z; x = clamp(x, img.w / 2 + 4, Math.max(img.w / 2 + 4, W - img.w / 2 - 4)); }
      c.globalAlpha = a; c.drawImage(img.cv, x - img.w * k / 2, y - img.h * k / 2, img.w * k, img.h * k); c.globalAlpha = 1;
    }
  }
  splash(c, W) { const H = Stage.h / Stage.scale; for (const s of this.splats) { const a = clamp((1.7 - s.t) / .5, 0, 1), x = s.x * W, y = s.y * H + s.t * s.t * 26, r = s.r * Math.min(1, s.t * 9), p = new Path2D(); addOval(p, x, y, r, r * .9); for (let i = 0; i < 7; i++) { const q = i * .9 + s.s; addOval(p, x + Math.cos(q) * r * .95, y + Math.sin(q) * r * .85, r * .34); } p.rect(x - r * .14, y, r * .28, r * (1 + s.t)); addOval(p, x, y + r * (1 + s.t), r * .18); c.globalAlpha = a * .92; fill(c, p, '#ffd24a'); fill(c, oval(x - r * .3, y - r * .35, r * .22, r * .14, -.5), '#fff3b8'); fill(c, oval(x + r * .25, y + r * .1, r * .16), '#eda92c'); c.globalAlpha = 1; } }
}
const SHARDS = { pot: ['#e8544a', '#b93a3c', '#f7c9a8'], carton: ['#fffdf7', '#3aa7dd'], flowerpot: ['#d9743f', '#ff7fa8', '#62c46d'], gnome: ['#e8433c', '#3a7fd0', '#fffdf7'], can: ['#3ab8a4', '#ffd24a'], chimney: ['#c25a4a', '#8a3a35'], vent: ['#8d9ab8', '#c3cee2'], crate: ['#d9a35c', '#94612d'], barrel: ['#e0a52e', '#a8e05f'], pipe: ['#5b8f8a', '#8fc4ba'], cheeserock: ['#ffd24a', '#e09f2c'], dish: ['#eef3f9', '#ff6a55'] };
function drawVacuumAt(c, x, t, run) { at(c, x, -13 - Math.abs(Math.sin(t * 9)) * 1.4 * run, 0, .9, .9, () => { drawVacuum(c, 0, t); at(c, 0, -9, 0, .3, .3, () => drawCatSit(c, { fur: 'tuxedo', fat: .4, t, mood: run > .6 ? 'wild' : 'smug' })); }); }
