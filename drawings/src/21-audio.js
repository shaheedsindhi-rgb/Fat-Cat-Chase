/* ------------------------------------------------------------------
   11. SOUND
   Every effect and tune is made on the spot from simple waves,
   so there is nothing to download.
   ------------------------------------------------------------------ */
const NOTE = { c: 0, d: 2, e: 4, f: 5, g: 7, a: 9, b: 11 };
const pitch = n => { const m = /^([a-g])(#|b)?(\d)$/.exec(n); return m ? 440 * Math.pow(2, (NOTE[m[1]] + (m[2] === '#' ? 1 : m[2] === 'b' ? -1 : 0) + (m[3] - 4) * 12 - 9) / 12) : 0; };
const tune = s => s.trim().split(/\s+/).map(x => (x === '.' ? 0 : x === '-' ? -1 : pitch(x)));

/* Each step is a sixteenth note. "." is a rest, "-" holds the note. */
const SONGS = {
  home: { bpm: 88, swing: .16, lead: 'soft', chords: ['f3 a3 c4 e4', 'd3 f3 a3 c4', 'g3 bb3 d4 f4', 'c3 e3 bb3 d4'], bass: ['f2 . . . . . c2 . f2 . . . a2 . . .', 'd2 . . . . . a2 . d2 . . . f2 . . .', 'g2 . . . . . d2 . g2 . . . bb2 . . .', 'c2 . . . . . g2 . c2 . . . e2 . . .'],
    tune: ['a4 - . c5 . . a4 . g4 - f4 . . . . .', 'f4 - . a4 . . f4 . e4 - d4 . . . . .', 'g4 - . bb4 . . d5 . c5 - bb4 . a4 . . .', 'g4 - - . e4 . g4 . c5 - - . . . . .'], stab: [4, 12], drums: ['k . . . h . . . k . k . h . . .'] },
  kitchen: { bpm: 134, swing: .1, lead: 'pluck', chords: ['c4 e4 g4', 'a3 c#4 g4', 'd4 f4 a4', 'g3 b3 f4'], bass: ['c2 . . . g2 . . . c2 . . . g2 . . .', 'a2 . . . e2 . . . a2 . . . e2 . . .', 'd2 . . . a2 . . . d2 . . . a2 . . .', 'g2 . . . d2 . . . g2 . a2 . b2 . . .'],
    tune: ['e5 . g5 . . e5 . c5 . . d5 . e5 . . .', 'c#5 . e5 . . g5 . e5 . . c#5 . a4 . . .', 'd5 . f5 . . a5 . f5 . . d5 . f5 . . .', 'b4 . d5 . f5 . d5 . b4 . g4 . . . . .', 'g5 . . e5 . . c5 . e5 . d5 . c5 . . .', 'a5 . . g5 . . e5 . g5 . e5 . c#5 . . .', 'f5 . . d5 . . a4 . d5 . e5 . f5 . . .', 'd5 . b4 . d5 . f5 . g5 - - . . . . .'], stab: [2, 6, 10, 14], drums: ['k . h . s . h . k . h . s . h h'] },
  garden: { bpm: 126, swing: .12, lead: 'whistle', chords: ['g3 b3 d4', 'c4 e4 g4', 'e3 g3 b3', 'd4 f#4 a4'], bass: ['g2 . . g2 . . d2 . g2 . . . b2 . . .', 'c2 . . c2 . . g2 . c2 . . . e2 . . .', 'e2 . . e2 . . b2 . e2 . . . g2 . . .', 'd2 . . d2 . . a2 . d2 . . . f#2 . . .'],
    tune: ['b4 - d5 . g5 - . . f#5 . e5 . d5 . . .', 'e5 - g5 . e5 - . . c5 . d5 . e5 . . .', 'g5 - . e5 . . b4 . e5 - d5 . b4 . . .', 'a4 . b4 . d5 . f#5 . a5 - - . . . . .'], stab: [4, 12], drums: ['k . . h s . h . k . k h s . h .'] },
  roofs: { bpm: 118, swing: .3, lead: 'reed', chords: ['a3 c4 e4 g4', 'd4 f4 a4 c5', 'e3 g#3 d4', 'a3 c4 e4'], bass: ['a2 . . . c2 . . . e2 . . . g2 . . .', 'd2 . . . f2 . . . a2 . . . f2 . . .', 'e2 . . . g#2 . . . b2 . . . d2 . . .', 'a2 . . . e2 . . . c2 . . . b2 . . .'],
    tune: ['e5 - - . c5 . a4 . . . c5 . e5 . g5 .', 'f5 - - . d5 . a4 . . . d5 . f5 . . .', 'e5 . g#4 . b4 . d5 . . . e5 . d5 . b4 .', 'c5 - . a4 - - - . . . . . e4 . g4 .'], stab: [6, 14], drums: ['k . . h s . . h k . . h s . h .'] },
  sewer: { bpm: 112, swing: .08, lead: 'buzz', chords: ['c4 eb4 g4', 'c4 eb4 g4', 'ab3 c4 eb4', 'g3 bb3 f4'], bass: ['c2 . . c2 . eb2 . c2 . . f2 . f#2 . g2 .', 'c2 . . c2 . eb2 . c2 . . bb2 . g2 . eb2 .', 'ab2 . . ab2 . . eb2 . ab2 . . . c2 . . .', 'g2 . . g2 . . d2 . g2 . f2 . eb2 . d2 .'],
    tune: ['c5 . . eb5 . . f5 . f#5 . f5 . eb5 . c5 .', '. . g4 . bb4 . c5 . . . . . . . . .', 'eb5 . . c5 . . ab4 . c5 . eb5 . g5 . . .', 'f5 . d5 . bb4 . g4 . . . . . . . . .'], stab: [4, 7, 12], drums: ['k . h k s . h . h k h . s . h h'] },
  moon: { bpm: 122, swing: 0, lead: 'glass', chords: ['d4 f#4 a4', 'e4 g#4 b4', 'b3 d4 f#4', 'a3 c#4 e4'], bass: ['d2 . . . . . d2 . . . d2 . . . a2 .', 'e2 . . . . . e2 . . . e2 . . . b2 .', 'b2 . . . . . b2 . . . b2 . . . f#2 .', 'a2 . . . . . a2 . . . a2 . . . e2 .'],
    tune: ['d5 . a5 . f#5 . a5 . d5 . a5 . f#5 . a5 .', 'e5 . b5 . g#5 . b5 . e5 . b5 . g#5 . b5 .', 'd5 . f#5 . b5 . f#5 . d5 . f#5 . b5 . f#5 .', 'c#5 . e5 . a5 . e5 . c#5 - - . . . . .'], stab: [0, 8], drums: ['k . . . h . k . . . k . h . . h'] },
  boss: { bpm: 150, swing: 0, lead: 'buzz', chords: ['e4 g4 b4', 'e4 g4 b4', 'c4 e4 g4', 'b3 d#4 f#4'], bass: ['e2 e2 . e2 . e2 . e2 g2 . e2 . d2 . b2 .', 'e2 e2 . e2 . e2 . e2 g2 . a2 . b2 . a2 .', 'c2 c2 . c2 . c2 . c2 e2 . c2 . g2 . e2 .', 'b2 b2 . b2 . b2 . b2 d#2 . f#2 . a2 . b2 .'],
    tune: ['e5 . . . g5 . . . b5 . a5 . g5 . f#5 .', 'e5 . . b4 . . e5 . g5 . f#5 . e5 . d5 .', 'e5 . . . g5 . . . c5 . d5 . e5 . g5 .', 'f#5 . d#5 . b4 . d#5 . f#5 - - . . . . .'], stab: [0, 6, 12], drums: ['k . h k s . h k k . h k s . s s'] }
};
for (const s of Object.values(SONGS)) { s.chords = s.chords.map(tune); s.bass = s.bass.map(tune); s.tune = s.tune.map(tune); s.drums = s.drums.map(d => d.split(' ')); }

const Sound = {
  ctx: null, out: null, fx: null, band: null, hiss: null, song: null, wanted: null, step: 0, next: 0, clock: 0, rush: 0, taps: 0, last: {},

  /* Browsers only allow sound after a touch, so this runs on every first tap. */
  unlock() {
    if (!Store.save.set.sound && !Store.save.set.music) return;
    try {
      if (!this.ctx) {
        const A = window.AudioContext || window.webkitAudioContext; if (!A) return;
        const x = this.ctx = new A();
        this.out = x.createDynamicsCompressor(); this.out.threshold.value = -14; this.out.ratio.value = 5; this.out.connect(x.destination);
        this.fx = x.createGain(); this.fx.connect(this.out); this.band = x.createGain(); this.band.connect(this.out);
        const n = x.createBuffer(1, x.sampleRate, x.sampleRate), d = n.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1; this.hiss = n;
        this.levels();
        this.clock = setInterval(() => this.pump(), 60);
      }
      if (this.ctx.state === 'suspended' && !document.hidden) { const p = this.ctx.resume(); if (p && p.catch) p.catch(() => {}); }
    } catch (e) { this.ctx = null; }
  },
  levels() { if (!this.ctx) return; this.fx.gain.value = Store.save.set.sound ? .5 : 0; this.band.gain.value = Store.save.set.music ? .2 : 0; },
  sleep() { if (this.ctx && this.ctx.state === 'running') { const p = this.ctx.suspend(); if (p && p.catch) p.catch(() => {}); } },
  wake() { if (this.ctx && this.ctx.state === 'suspended') { const p = this.ctx.resume(); if (p && p.catch) p.catch(() => {}); } },

  tone(f, dur, o = {}) {
    const x = this.ctx; if (!x || !(f > 0)) return;
    const t = (o.at || x.currentTime) + (o.wait || 0), osc = x.createOscillator(), g = x.createGain(), v = o.vol === undefined ? .3 : o.vol;
    osc.type = o.type || 'sine'; osc.frequency.setValueAtTime(f, t);
    if (o.to) osc.frequency.exponentialRampToValueAtTime(Math.max(20, o.to), t + (o.slide || dur));
    if (o.wob) { const l = x.createOscillator(), lg = x.createGain(); l.frequency.value = o.wob; lg.gain.value = f * (o.deep || .03); l.connect(lg); lg.connect(osc.frequency); l.start(t); l.stop(t + dur + .05); }
    g.gain.setValueAtTime(.0001, t); g.gain.linearRampToValueAtTime(v, t + (o.rise || .005)); g.gain.exponentialRampToValueAtTime(.0008, t + dur);
    let last = osc; if (o.cut) { const b = x.createBiquadFilter(); b.type = o.pass || 'lowpass'; b.frequency.setValueAtTime(o.cut, t); if (o.cutTo) b.frequency.exponentialRampToValueAtTime(o.cutTo, t + dur); b.Q.value = o.q || 1; osc.connect(b); last = b; }
    last.connect(g); g.connect(o.bus || this.fx); osc.start(t); osc.stop(t + dur + .03);
  },
  noise(dur, o = {}) {
    const x = this.ctx; if (!x) return;
    const t = (o.at || x.currentTime) + (o.wait || 0), s = x.createBufferSource(), b = x.createBiquadFilter(), g = x.createGain();
    s.buffer = this.hiss; s.loop = true; b.type = o.pass || 'bandpass'; b.frequency.setValueAtTime(o.f || 1200, t); if (o.to) b.frequency.exponentialRampToValueAtTime(o.to, t + dur); b.Q.value = o.q || 1;
    g.gain.setValueAtTime(o.rise ? .0001 : (o.vol || .3), t); if (o.rise) g.gain.linearRampToValueAtTime(o.vol || .3, t + o.rise); g.gain.exponentialRampToValueAtTime(.0008, t + dur);
    s.connect(b); b.connect(g); g.connect(o.bus || this.fx); s.start(t, Math.random() * .5); s.stop(t + dur + .03);
  },
  /* A cat's voice: a buzzy wave through a moving filter. */
  meow(f = 520, dur = .55, vol = .24, wait = 0) {
    const x = this.ctx; if (!x) return;
    const t = x.currentTime + wait, o = x.createOscillator(), b = x.createBiquadFilter(), b2 = x.createBiquadFilter(), g = x.createGain();
    o.type = 'sawtooth'; o.frequency.setValueAtTime(f * .8, t); o.frequency.linearRampToValueAtTime(f * 1.25, t + dur * .35); o.frequency.linearRampToValueAtTime(f * .75, t + dur);
    b.type = 'bandpass'; b.Q.value = 4; b.frequency.setValueAtTime(700, t); b.frequency.linearRampToValueAtTime(1700, t + dur * .4); b.frequency.linearRampToValueAtTime(800, t + dur);
    b2.type = 'lowpass'; b2.frequency.value = 3400; g.gain.setValueAtTime(.0001, t); g.gain.linearRampToValueAtTime(vol, t + dur * .2); g.gain.linearRampToValueAtTime(vol * .8, t + dur * .55); g.gain.exponentialRampToValueAtTime(.0008, t + dur);
    o.connect(b); b.connect(b2); b2.connect(g); g.connect(this.fx); o.start(t); o.stop(t + dur + .03);
  },
  squeak(f = 1500, vol = .1, wait = 0) { this.tone(f, .09, { type: 'triangle', to: f * 1.5, vol, wait }); this.tone(f * 1.3, .1, { type: 'triangle', to: f * .9, vol: vol * .8, wait: wait + .1 }); },

  play(name, a) {
    if (!this.ctx || !Store.save.set.sound || this.ctx.state !== 'running') return;
    const now = this.ctx.currentTime, gap = { tap: .03, treat: .035, land: .08, smash: .06, puff: .06 }[name] || .02;
    if (this.last[name] && now - this.last[name] < gap) return;
    this.last[name] = now;
    const T = (f, d, o) => this.tone(f, d, o), N = (d, o) => this.noise(d, o);
    switch (name) {
      case 'tap': { const k = clamp((a || 0) / 520, 0, 1); T(150 + 130 * k, .07, { to: 70, vol: .2 }); N(.035, { f: 900 + 1400 * k, vol: .09 }); break; }
      case 'jump': T(260, .2, { type: 'triangle', to: 640, vol: .22 }); break;
      case 'jump2': T(380, .2, { type: 'triangle', to: 880, vol: .22 }); break;
      case 'slam': T(700, .16, { type: 'triangle', to: 180, vol: .2 }); break;
      case 'land': N(.06, { f: 320, vol: .16 }); break;
      case 'thud': T(105, .32, { to: 38, vol: .6 }); N(.18, { f: 210, vol: .4 }); break;
      case 'bite': N(.05, { f: 2600, vol: .3 }); N(.06, { f: 1500, vol: .3, wait: .06 }); break;
      case 'catch': { const k = Math.min(7, (a || 1) - 1); N(.05, { f: 2300, vol: .28 }); N(.05, { f: 1500, vol: .26, wait: .055 }); T(300, .13, { to: 120, vol: .3, wait: .1 });
        const base = 523 * Math.pow(2, [0, 2, 4, 5, 7, 9, 11, 12][k] / 12); [1, 1.26, 1.5].forEach((m, i) => T(base * m, .2, { type: 'triangle', vol: .13, wait: .15 + i * .055 })); break; }
      case 'bosscatch': [392, 494, 587, 784, 988, 1175].forEach((f, i) => { T(f, .5, { type: 'triangle', vol: .17, wait: .12 + i * .08 }); T(f / 2, .5, { type: 'square', vol: .04, wait: .12 + i * .08, cut: 1500 }); }); N(.6, { f: 400, to: 90, vol: .5 }); break;
      case 'hurt': T(720, .1, { type: 'square', to: 300, vol: .09, cut: 2400 }); N(.07, { f: 1900, vol: .24 }); break;
      case 'escape': T(440, .22, { type: 'triangle', to: 330, vol: .2 }); T(330, .4, { type: 'triangle', to: 185, vol: .2, wait: .2 }); break;
      case 'lost': [392, 349, 311, 233].forEach((f, i) => T(f, .34, { type: 'triangle', vol: .2, wait: i * .2 })); this.meow(380, .8, .2, .8); break;
      case 'won': [523, 659, 784, 1047].forEach((f, i) => T(f, .3, { type: 'triangle', vol: .2, wait: i * .1 })); this.meow(600, .5, .2, .42); break;
      case 'bonk': T(330, .09, { type: 'square', to: 120, vol: .2, cut: 1400 }); T(170, .2, { to: 70, vol: .4 }); this.meow(760, .22, .15, .05); break;
      case 'slip': T(500, .34, { type: 'sine', to: 1400, vol: .16 }); T(1300, .26, { to: 200, vol: .14, wait: .3 }); break;
      case 'goo': N(.3, { f: 500, to: 140, q: 4, vol: .4 }); T(190, .28, { to: 80, vol: .2, wob: 18, deep: .3 }); break;
      case 'smash': N(.16, { f: 900, to: 300, vol: .4 }); T(200, .12, { type: 'square', to: 90, vol: .1, cut: 900 }); break;
      case 'treat': this.taps = now - (this.last.treatRun || 0) < .5 ? Math.min(9, this.taps + 1) : 0; this.last.treatRun = now; T(880 * Math.pow(1.0595, this.taps * 2), .1, { type: 'triangle', vol: .1 }); T(1320 * Math.pow(1.0595, this.taps * 2), .12, { type: 'sine', vol: .06, wait: .04 }); break;
      case 'catnip': [660, 880, 1100, 1320].forEach((f, i) => T(f, .22, { vol: .1, wait: i * .05, wob: 9 })); break;
      case 'milk': [523, 784, 1047].forEach((f, i) => T(f, .3, { type: 'triangle', vol: .15, wait: i * .09 })); break;
      case 'charged': T(784, .1, { type: 'triangle', vol: .11 }); T(1175, .16, { type: 'triangle', vol: .11, wait: .08 }); break;
      case 'notoy': T(180, .08, { type: 'square', vol: .06, cut: 700 }); T(150, .1, { type: 'square', vol: .06, cut: 700, wait: .08 }); break;
      case 'yarn': N(.22, { f: 700, to: 1700, vol: .16 }); T(330, .2, { to: 520, vol: .15 }); break;
      case 'fish': T(500, .5, { type: 'triangle', vol: .12, wob: 24, deep: .25 }); break;
      case 'hairball': N(.18, { f: 380, vol: .4, q: 3 }); N(.2, { f: 260, vol: .45, q: 3, wait: .14 }); break;
      case 'laser': T(1800, .4, { type: 'square', vol: .035, wob: 30, deep: .1, cut: 4000 }); break;
      case 'bait': T(420, .3, { to: 760, vol: .16 }); break;
      case 'cone': [2093, 1760, 2349, 1568, 2637].forEach((f, i) => T(f, .3, { vol: .07, wait: i * .04 })); N(.4, { f: 5200, vol: .14 }); break;
      case 'cuke': this.meow(980, .4, .28); T(300, .4, { type: 'sawtooth', to: 1300, vol: .06, cut: 2600 }); break;
      case 'zap': for (let i = 0; i < 4; i++) N(.05, { f: 3000 + 900 * i, vol: .26, wait: i * .045 }); T(1500, .3, { type: 'sawtooth', to: 130, vol: .1, cut: 5000 }); break;
      case 'tangle': T(620, .16, { type: 'triangle', to: 260, vol: .16 }); this.squeak(1700, .07, .08); break;
      case 'splat': N(.2, { f: 700, to: 200, vol: .5 }); T(150, .18, { to: 60, vol: .3 }); break;
      case 'spawn': this.squeak(1500 + 400 * Math.random(), .07); break;
      case 'trip': T(900, .2, { type: 'triangle', to: 350, vol: .09 }); break;
      case 'sprint': N(.2, { f: 1400, to: 3000, vol: .1 }); break;
      case 'drop': T(1000, .05, { type: 'square', vol: .06, cut: 3000 }); T(700, .06, { type: 'square', vol: .06, cut: 3000, wait: .06 }); break;
      case 'snaptrap': N(.04, { f: 3400, vol: .5 }); T(240, .08, { type: 'square', to: 120, vol: .14, cut: 1800 }); break;
      case 'stomp': T(120, .3, { to: 42, vol: .5 }); N(.2, { f: 260, vol: .3 }); break;
      case 'hop': T(420, .16, { to: 820, vol: .1 }); break;
      case 'dive': N(.24, { f: 600, to: 220, vol: .26 }); break;
      case 'rise': N(.16, { f: 260, to: 800, vol: .26 }); this.squeak(1300, .06, .06); break;
      case 'spring': this.tone(170, .42, { to: 760, slide: .16, vol: .34, type: 'triangle', wob: 17, deep: .16 }); this.tone(340, .3, { to: 1300, slide: .14, vol: .12, wait: .02, wob: 21, deep: .12 }); break;
      case 'clink': this.tone(2300, .16, { vol: .16 }); this.tone(3420, .11, { vol: .1, wait: .012 }); this.noise(.03, { f: 5200, vol: .1 }); break;
      case 'crash': this.noise(.22, { f: 4200, to: 2300, vol: .3, q: .8 }); this.noise(.1, { f: 1300, vol: .2, q: .7 }); for (let i = 0; i < 6; i++) this.tone(1900 + (i * 733) % 2600, .12, { vol: .09, wait: .015 + i * .024 }); break;
      case 'gulp': this.tone(420, .1, { to: 190, vol: .34 }); this.tone(150, .17, { to: 330, slide: .09, vol: .36, wait: .09 }); this.noise(.05, { f: 500, vol: .1, wait: .08 }); break;
      case 'burp': this.tone(96, .34, { to: 70, vol: .3, type: 'sawtooth', cut: 520, cutTo: 260, wob: 31, deep: .22 }); this.noise(.3, { f: 240, vol: .1, q: .7 }); break;
      case 'whoosh': this.noise(.28, { f: 500, to: 2300, vol: .22, q: .9, rise: .07 }); break;
      case 'bubble': this.tone(520, .16, { to: 1150, vol: .2 }); this.tone(760, .16, { to: 1600, vol: .14, wait: .09 }); this.tone(1000, .18, { to: 2100, vol: .1, wait: .17 }); break;
      case 'rockfall': this.tone(1500, .85, { to: 260, vol: .16, type: 'triangle' }); this.noise(.85, { f: 900, to: 300, vol: .08, rise: .2 }); break;
      case 'splash': this.noise(.4, { f: 900, to: 2600, vol: .34, q: .6 }); this.noise(.24, { f: 300, vol: .3, q: .7 }); this.tone(260, .2, { to: 90, vol: .26 }); break;
      case 'pop': N(.05, { f: 2600, vol: .5 }); T(900, .1, { to: 200, vol: .2 }); break;
      case 'throw': N(.16, { f: 900, to: 2200, vol: .16 }); break;
      case 'vanish': N(.3, { f: 1200, to: 400, vol: .26 }); T(1200, .2, { to: 400, vol: .07 }); break;
      case 'fade': T(700, .4, { to: 1100, vol: .05, wob: 7 }); break;
      case 'roll': N(.6, { f: 180, vol: .4, q: 2 }); break;
      case 'summon': [294, 370, 440].forEach((f, i) => T(f, .3, { type: 'sawtooth', vol: .07, wait: i * .11, cut: 1800 })); break;
      case 'rocket': N(.5, { f: 500, to: 1800, vol: .28 }); break;
      case 'beam': T(220, .5, { type: 'sawtooth', to: 1900, vol: .08, cut: 5000 }); N(.45, { f: 4200, vol: .12 }); break;
      case 'hover': N(.7, { f: 340, vol: .24, rise: .2 }); break;
      case 'break': N(.7, { f: 1200, to: 120, vol: .6 }); [700, 500, 340, 200].forEach((f, i) => T(f, .2, { type: 'square', to: f * .5, vol: .08, wait: i * .08, cut: 2400 })); break;
      case 'groundhit': N(.08, { f: 600, vol: .2 }); break;
      case 'zoomies': this.meow(820, .5, .28); T(300, .5, { type: 'sawtooth', to: 1500, vol: .07, cut: 3200 }); N(.5, { f: 900, to: 4200, vol: .18, rise: .3 }); break;
      case 'puff': N(.14, { f: 900, to: 300, vol: .2 }); break;
      case 'boss': [110, 110, 104, 98].forEach((f, i) => T(f, .4, { type: 'sawtooth', vol: .16, wait: i * .2, cut: 700 })); N(.9, { f: 160, vol: .3 }); break;
      case 'go': T(784, .3, { type: 'triangle', to: 1175, vol: .2 }); break;
      case 'click': T(620, .05, { type: 'triangle', to: 420, vol: .12 }); break;
      case 'buy': T(660, .09, { type: 'triangle', vol: .16 }); T(990, .16, { type: 'triangle', vol: .16, wait: .07 }); N(.05, { f: 6000, vol: .08, wait: .07 }); break;
      case 'nope': T(220, .1, { type: 'triangle', to: 170, vol: .16 }); break;
      case 'wear': N(.1, { f: 2200, vol: .1 }); T(520, .12, { type: 'triangle', to: 780, vol: .13 }); break;
      case 'star': T([784, 988, 1175][(a || 1) - 1] || 784, .4, { type: 'triangle', vol: .2 }); T(([784, 988, 1175][(a || 1) - 1] || 784) * 2, .4, { vol: .07 }); break;
      case 'count': T(1200 + 300 * (a || 0), .04, { type: 'triangle', vol: .05 }); break;
      case 'purr': for (let i = 0; i < 6; i++) N(.05, { f: 130, q: 2, vol: .34, wait: i * .05 }); break;
      case 'meow': this.meow(540 + 80 * Math.random(), .45, .2); break;
      case 'grump': this.meow(300, .4, .24); break;
      case 'snack': [523, 659, 880].forEach((f, i) => T(f, .18, { type: 'triangle', vol: .14, wait: i * .06 })); break;
    }
  },

  /* ---- the band ---- */
  music(id) { this.wanted = id; if (this.song !== id) { this.song = id; this.step = 0; if (this.ctx) this.next = this.ctx.currentTime + .08; } },
  pump() {
    const x = this.ctx; if (!x || x.state !== 'running' || !this.song || !Store.save.set.music) return;
    if (this.next < x.currentTime - .3) this.next = x.currentTime + .05;
    const s = SONGS[this.song]; let guard = 0;
    while (this.next < x.currentTime + .18 && guard++ < 16) {
      const len = 60 / (s.bpm * (1 + .14 * this.rush)) / 4;
      this.beat(s, this.step, this.next + (this.step % 2 ? len * s.swing : 0), len);
      this.next += len; this.step++;
    }
  },
  beat(s, step, t, len) {
    const i = step % 16, bar = Math.floor(step / 16), bus = this.band, bass = s.bass[bar % s.bass.length][i], lead = s.tune[bar % s.tune.length][i], hold = n => { let k = 1; const row = s.tune[bar % s.tune.length]; while (row[n + k] === -1) k++; return k; };
    if (bass > 0) this.tone(bass, len * 2.2, { type: s === SONGS.sewer || s === SONGS.boss ? 'square' : 'triangle', vol: s === SONGS.sewer || s === SONGS.boss ? .22 : .6, cut: 600, at: t, bus });
    if (s.stab.includes(i)) for (const f of s.chords[bar % s.chords.length]) if (f > 0) this.tone(f, len * 1.8, { type: 'triangle', vol: .11, at: t, bus, cut: 1900 });
    if (lead > 0) {
      const d = len * (hold(i) + .7), v = Math.floor(bar / s.tune.length) % 4 === 3 ? .1 : .2;
      if (s.lead === 'whistle') this.tone(lead, d * 1.2, { vol: v * 1.2, at: t, bus, wob: 6, deep: .012, rise: .03 });
      else if (s.lead === 'reed') this.tone(lead, d * 1.2, { type: 'sawtooth', vol: v * .55, at: t, bus, cut: 1300, wob: 5, deep: .01, rise: .03 });
      else if (s.lead === 'buzz') this.tone(lead, d, { type: 'square', vol: v * .45, at: t, bus, cut: 2100 });
      else if (s.lead === 'glass') { this.tone(lead, d * 2, { vol: v * .8, at: t, bus }); this.tone(lead * 2, d, { vol: v * .2, at: t, bus }); }
      else if (s.lead === 'soft') this.tone(lead, d * 1.5, { type: 'triangle', vol: v * 1.1, at: t, bus, cut: 1500 });
      else this.tone(lead, d, { type: 'triangle', vol: v * 1.2, at: t, bus });
    }
    const hit = s.drums[bar % s.drums.length][i];
    if (hit === 'k') this.tone(130, .14, { to: 42, vol: .7, at: t, bus }); else if (hit === 's') { this.noise(.1, { f: 1800, vol: .3, at: t, bus }); this.tone(210, .08, { to: 120, vol: .2, at: t, bus }); } else if (hit === 'h') this.noise(.03, { f: 7500, pass: 'highpass', vol: .12, at: t, bus });
    if (this.rush > .5 && i % 2) this.noise(.025, { f: 8500, pass: 'highpass', vol: .1, at: t, bus });
  }
};

function buzz(ms) { if (Store.save.set.buzz && navigator.vibrate) { try { navigator.vibrate(ms); } catch (e) { /* not allowed here */ } } }
