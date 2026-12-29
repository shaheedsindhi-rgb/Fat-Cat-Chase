/* ------------------------------------------------------------------
   3. THE CHASE (rules only, nothing here draws or makes a sound)
   Distances are in world units: a slim cat is about 110 long.
   x grows to the right, h is height above the floor.
   ------------------------------------------------------------------ */
const GRAVITY = 2100;
const PROPS = {
  pot: { w: 46, h: 36 }, carton: { w: 40, h: 50 }, banana: { w: 36, h: 12, kind: 'slip' },
  flowerpot: { w: 42, h: 44 }, gnome: { w: 36, h: 52 }, can: { w: 54, h: 40 },
  chimney: { w: 46, h: 48 }, vent: { w: 50, h: 34 }, crate: { w: 46, h: 46 },
  barrel: { w: 44, h: 50 }, pipe: { w: 58, h: 34 }, slime: { w: 68, h: 10, kind: 'goo' },
  cheeserock: { w: 54, h: 42 }, crater: { w: 62, h: 8, kind: 'slip' }, dish: { w: 46, h: 48 }
};

const setAct = (m, act, time) => { m.act = act; m.at = m.at0 = time; };

/* One small brain per mouse. Each frame it picks an action and sets
   m.mul, its share of normal running speed. gap = distance to the cat's
   mouth. */
const BRAINS = {
  squeak(m, g, gap) {
    m.mul = 1;
    if (m.act === 'trip') { m.mul = .3; if (m.at <= 0) setAct(m, 'run', g.rng.range(2.2, 3.6)); }
    else if (m.at <= 0) {
      if (gap < 330 && g.rng.chance(.35)) { setAct(m, 'trip', .55); g.emit('trip', { m }); }
      else setAct(m, 'run', g.rng.range(1.2, 2.4));
    }
  },
  dash(m, g) {
    if (m.act === 'pant') { m.mul = .36; if (m.at <= 0) { setAct(m, 'sprint', g.rng.range(1.1, 1.5)); g.emit('sprint', { m }); } }
    else { m.mul = 1.42; if (m.at <= 0) setAct(m, 'pant', 1.1); }
    if (m.act === 'run') setAct(m, 'sprint', 1.2);
  },
  snap(m, g, gap) {
    m.mul = 1;
    if (m.at > 0) return;
    if (m.act === 'drop') setAct(m, 'run', g.rng.range(1.3, 2.1));
    else if (gap < g.view && gap > 60) {
      g.addHazard('trap', m.x - 30, 0, { r: 17 });
      setAct(m, 'drop', .25);
      g.emit('drop', { m });
    } else setAct(m, 'run', .4);
  },
  chunk(m, g, gap) {
    m.mul = 1;
    if (m.act === 'windup') {
      m.mul = .55;
      if (m.at <= 0) { g.addHazard('shock', m.x - 26, 0, { vx: -190, r: 20 }); g.emit('stomp', { m }); setAct(m, 'run', g.rng.range(2.2, 3)); }
    } else if (m.at <= 0) {
      if (gap > 40 && gap < g.view) setAct(m, 'windup', .6); else setAct(m, 'run', .4);
    }
  },
  boing(m, g, gap) {
    m.mul = 1;
    if (m.act === 'hop') { m.mul = 1.12; if (m.h <= 0 && m.vh <= 0) { setAct(m, 'land', .3); m.cool = .75; g.emit('land', { m }); } return; }
    if (m.act === 'land') { m.mul = .4; if (m.at <= 0) setAct(m, 'run', g.rng.range(.7, 1.3)); return; }
    if (m.at <= 0 || (gap < 95 && m.cool <= 0)) { g.leap(m, 720); setAct(m, 'hop', 9); g.emit('hop', { m }); }
  },
  dig(m, g, gap) {
    m.mul = 1;
    if (m.act === 'dive') { m.mul = .5; if (m.at <= 0) { m.dug = true; setAct(m, 'under', g.rng.range(1.1, 1.5)); } return; }
    if (m.act === 'under') { m.mul = 1.28; if (m.at <= 0) { m.dug = false; setAct(m, 'rise', .7); g.emit('rise', { m }); } return; }
    if (m.act === 'rise') { m.mul = .22; if (m.at <= 0) setAct(m, 'run', g.rng.range(1.5, 2.2)); return; }
    if (m.at <= 0) { if (gap < g.view + 60) { setAct(m, 'dive', .28); g.emit('dive', { m }); } else setAct(m, 'run', .5); }
  },
  float(m, g) {
    if (m.popped) { m.mul = m.act === 'oops' ? .1 : .96; if (m.act === 'oops' && m.at <= 0) setAct(m, 'run', 9); return; }
    m.mul = 1; m.act = 'float'; m.at = m.at0 = 9;
    m.h = damp(m.h, 114 + 24 * Math.sin(m.t * 1.9), 5, g.dt); m.vh = 0;
  },
  sling(m, g, gap) {
    m.mul = 1;
    if (m.act === 'aim') { m.mul = .72; if (m.at <= 0) { g.lob(m, 'blob', .78); g.emit('throw', { m }); setAct(m, 'run', g.rng.range(1.7, 2.5)); } }
    else if (m.at <= 0) { if (gap > 70 && gap < g.view + 20) setAct(m, 'aim', .45); else setAct(m, 'run', .35); }
  },
  ninja(m, g, gap) {
    m.mul = m.act === 'smoke' ? 1.2 : 1;
    if (m.act === 'smoke' && m.at <= 0) setAct(m, 'run', 1);
    if (gap < 58 && m.charges > 0 && m.act !== 'smoke') {
      m.charges--;
      const from = m.x;
      m.x += g.rng.range(230, 280); m.inv = .2;
      setAct(m, 'smoke', .3);
      g.emit('vanish', { m, from });
    }
  },
  tin(m) { m.mul = 1; if (m.at <= 0) setAct(m, 'run', 3); },
  boo(m, g) {
    m.mul = m.phased ? 1.05 : .97;
    if (m.act === 'fade') { if (m.at <= 0) { m.phased = false; setAct(m, 'solid', g.rng.range(1.5, 2)); g.emit('unfade', { m }); } }
    else if (m.act !== 'solid') setAct(m, 'solid', g.rng.range(.8, 1.4));
    else if (m.at <= 0) { m.phased = true; setAct(m, 'fade', g.rng.range(1, 1.35)); g.emit('fade', { m }); }
  },
  gold(m, g, gap) {
    m.mul = 1;
    if (m.act === 'burst') { m.mul = 1.65; if (m.at <= 0) setAct(m, 'run', 5); }
    else if (gap < 90 && !m.used) { m.used = true; setAct(m, 'burst', .75); g.emit('sprint', { m }); }
    m.cool2 -= g.dt;
    if (m.cool2 <= 0 && gap < g.view + 200) { m.cool2 = .34; g.addPickup('treat', m.x - 20, 26); }
  },
  decoy(m) { m.mul = 1; if (m.life < .01) m.dead = true; },

  /* ---- bosses ---- */
  cheddar(m, g, gap) {
    m.mul = 1;
    if (m.act === 'windup') {
      m.mul = .95;
      if (m.at <= 0) {
        g.addHazard('wheel', m.x - 60, 0, { vx: -150, r: 25 }); g.emit('roll', { m });
        m.count--;
        if (m.count > 0) setAct(m, 'windup', .62); else setAct(m, 'tired', 1.9);
      }
    } else if (m.act === 'tired') { m.mul = .34; if (m.at <= 0) setAct(m, 'run', g.rng.range(1, 1.5)); }
    else if (m.at <= 0) {
      if (gap < g.view + 40) { m.count = m.hp <= 2 ? 3 : m.hp <= 4 ? 2 : 1; setAct(m, 'windup', .65); } else setAct(m, 'run', .3);
    }
  },
  baroness(m, g, gap) {
    m.mul = 1;
    if (m.act === 'aim') {
      m.mul = .95;
      if (m.at <= 0) { g.lob(m, 'clod', .85); g.emit('throw', { m }); m.count--; if (m.count > 0) setAct(m, 'aim', .5); else { setAct(m, 'dive', .35); g.emit('dive', { m }); } }
    } else if (m.act === 'dive') { m.mul = .5; if (m.at <= 0) { m.dug = true; setAct(m, 'under', 1.5); } }
    else if (m.act === 'under') { m.mul = 1.12; if (m.at <= 0) { m.dug = false; setAct(m, 'dizzy', 2); g.emit('rise', { m }); } }
    else if (m.act === 'dizzy') { m.mul = .3; if (m.at <= 0) setAct(m, 'run', g.rng.range(.8, 1.3)); }
    else if (m.at <= 0) { if (gap < g.view + 40) { m.count = m.hp <= 3 ? 3 : 2; setAct(m, 'aim', .55); } else setAct(m, 'run', .3); }
  },
  shadow(m, g, gap) {
    m.mul = 1;
    if (m.act === 'aim') {
      m.mul = .97;
      if (m.at <= 0) {
        g.addHazard('star', m.x - 40, m.high ? 96 : 24, { vx: -170, r: 15, high: m.high }); g.emit('throw', { m });
        m.count--;
        if (m.count > 0) { m.high = g.rng.chance(.4); setAct(m, 'aim', .6); } else setAct(m, 'tired', 1.6);
      }
    } else if (m.act === 'tired') { m.mul = .36; if (m.at <= 0) setAct(m, 'run', g.rng.range(.8, 1.2)); }
    else if (m.act === 'smoke') { m.mul = 1.1; if (m.at <= 0) setAct(m, 'run', .8); }
    else if (m.at <= 0) { if (gap < g.view + 40) { m.count = m.hp <= 4 ? 3 : 2; m.high = g.rng.chance(.35); setAct(m, 'aim', .65); } else setAct(m, 'run', .3); }
  },
  king(m, g, gap) {
    m.mul = 1;
    if (m.act === 'windup') {
      m.mul = .95;
      if (m.at <= 0) {
        g.addHazard('shock', m.x - 50, 0, { vx: -200, r: 24 }); g.emit('stomp', { m });
        m.count--;
        setAct(m, m.count > 0 ? 'windup' : 'summon', .7);
      }
    } else if (m.act === 'summon') {
      m.mul = .95;
      if (m.at <= 0) {
        const n = m.hp <= 4 ? 3 : 2;
        for (let i = 0; i < n; i++) g.addHazard('guard', m.x - 40 + i * 175, 0, { vx: -70, r: 20 });
        g.emit('summon', { m });
        setAct(m, 'shout', 2.2);
      }
    } else if (m.act === 'shout') { m.mul = .3; if (m.at <= 0) setAct(m, 'run', g.rng.range(1, 1.5)); }
    else if (m.at <= 0) { if (gap < g.view + 40) { m.count = m.hp <= 5 ? 2 : 1; setAct(m, 'windup', .7); } else setAct(m, 'run', .3); }
  },
  mecha(m, g, gap) {
    m.mul = 1;
    if (m.pilot) { m.mul = m.act === 'trip' ? .3 : 1.08; if (m.at <= 0) { if (m.act === 'trip') setAct(m, 'run', g.rng.range(1.2, 1.8)); else { setAct(m, 'trip', .7); g.emit('trip', { m }); } } return; }
    if (m.act === 'rockets') {
      m.mul = .97;
      if (m.at <= 0) { g.lob(m, 'rocket', .9); g.emit('rocket', { m }); m.count--; setAct(m, m.count > 0 ? 'rockets' : 'hot', m.count > 0 ? .55 : 1.7); }
    } else if (m.act === 'charge') { m.mul = .97; if (m.at <= 0) { setAct(m, 'laser', .45); m.beam = g.addHazard('laser', m.x, 0, { owner: m, life: .45, r: 0 }); g.emit('laser', { m }); } }
    else if (m.act === 'laser') { m.mul = .97; if (m.at <= 0) setAct(m, 'hot', 1.7); }
    else if (m.act === 'hover') {
      m.mul = .9; m.h = damp(m.h, 100 + 10 * Math.sin(m.t * 3), 5, g.dt); m.vh = 0;
      if (m.at <= 0) { setAct(m, 'fallen', 1.5); }
    } else if (m.act === 'hot' || m.act === 'fallen') { m.mul = .32; if (m.at <= 0) setAct(m, 'run', g.rng.range(.7, 1.1)); }
    else if (m.at <= 0) {
      if (gap > g.view + 40) return setAct(m, 'run', .3);
      m.step = (m.step + 1) % 3;
      if (m.step === 0) { m.count = m.hp <= 6 ? 3 : 2; setAct(m, 'rockets', .6); }
      else if (m.step === 1) setAct(m, 'charge', .95);
      else { setAct(m, 'hover', 3.4); g.emit('hover', { m }); }
    }
  }
};

class Chase {
  /* cfg: level (from LEVELS, or null for Midnight feast), stats, toy, toyLv, seed */
  constructor(cfg) {
    this.level = cfg.level;
    this.endless = !cfg.level;
    this.stats = cfg.stats;
    this.toy = cfg.toy || 'yarn';
    this.toyLv = cfg.toyLv || 1;
    this.rng = makeRng(cfg.seed || 1);
    this.view = cfg.view || 330;      // how far ahead of the cat the screen shows
    this.world = this.level ? this.level.w : 0;
    this.phase = 'ready';
    this.timer = 1.7;
    this.t = 0;
    this.dt = 0;
    this.stop = 0;                    // brief freeze on impact
    this.events = [];
    const s = this.stats;
    this.cat = {
      x: 0, h: 0, v: 0, ve: 0, vh: 0, ground: true, jumps: 0, fat: s.fatStart, stun: 0, inv: 0, slow: 0,
      zoom: 0, zoomT: 0, boost: 0, lunge: 0, chomp: 0, buffer: 0, slam: false, wiggle: 0
    };
    this.lives = s.lives;
    this.startLives = s.lives;
    this.treats = 0;
    this.caught = 0;
    this.escaped = 0;
    this.streak = 0;
    this.tally = {};
    this.record = { streak: 0, air: 0, bonks: 0, taps: 0, smashed: 0, fatMax: s.fatStart };
    this.charge = .7;
    this.mice = [];
    this.props = [];
    this.pickups = [];
    this.hazards = [];
    this.shots = [];
    this.nextId = 1;
    this.genX = 520;
    this.waveNo = 0;
    this.gapT = 0;
    this.goldNext = false;
    this.pendingSnack = false;
    this.offered = null;
    this.snacks = [];
    this.cleared = false;
    this.roster = [];
    this.total = 0;
    if (this.level) {
      this.waves = this.level.waves.map((w, i) => {
        const list = w.slice();
        if (s.crowd && i % 2 === 1 && !w.some(x => MICE[x.split('+')[0]].boss)) list.push('squeak');
        return list;
      });
      this.waves.forEach((w, i) => w.forEach(code => this.enlist(code, i)));
    } else this.waves = [];
  }

  emit(type, data) { this.events.push(Object.assign({ type }, data)); }
  get mult() { return this.level ? WORLDS[this.level.w].mult : 1 + .22 * this.waveNo + .012 * this.waveNo * this.waveNo; }
  get speedNow() { return this.level ? this.level.spd : Math.min(520, 196 + 5 * this.waveNo); }
  get gravity() { return GRAVITY * this.stats.grav * WORLDS[this.world].grav; }
  get front() { return 58 + 12 * Math.min(1.2, this.cat.fat); }
  get zooming() { return this.cat.zoomT > 0; }
  get unstoppable() { return this.cat.zoomT > 0 || this.cat.boost > 0; }
  gapTo(m) { return m.x - 24 * m.scale - (this.cat.x + this.front); }
  alive() { return this.mice.filter(m => !m.dead && !m.decoy); }
  target() {
    let best = null;
    for (const m of this.mice) if (!m.dead && !m.decoy && (!best || m.x < best.x)) best = m;
    return best;
  }

  enlist(code, wave) {
    const [type, trait] = code.split('+');
    const entry = { type, trait: trait || null, status: 'waiting', wave, bonus: type === 'gold' };
    this.roster.push(entry);
    if (!entry.bonus) this.total++;
    return entry;
  }

  /* ---------------- things the player does ---------------- */
  tap() {
    const c = this.cat, s = this.stats;
    if (this.phase === 'done' || this.phase === 'snack') return;
    this.record.taps++;
    if (this.phase === 'ready') { c.wiggle = Math.min(1, c.wiggle + .12); this.emit('tap', { soft: true }); return; }
    this.push(1);
    if (c.zoomT <= 0 && this.phase === 'run') c.zoom = Math.min(100, c.zoom + s.zoomTap);
    if (s.toy) this.addCharge(.006 * s.charge);
    if (c.stun > 0) c.stun = Math.max(0, c.stun - .05);
    c.fat = Math.max(0, c.fat - .0011 * s.fatBurn);
    this.emit('tap', {});
  }
  push(power) {
    const c = this.cat, s = this.stats;
    const heavy = 1 - .24 * Math.min(1, c.fat);
    const room = Math.max(0, 1 - Math.pow(c.v / s.top, 4));
    c.v += s.tap * power * heavy * room;
  }
  addCharge(amount) {
    if (this.charge >= 1) return;
    this.charge = Math.min(1, this.charge + amount);
    if (this.charge >= 1) this.emit('charged', {});
  }

  jump() {
    const c = this.cat;
    if (this.phase !== 'run' && this.phase !== 'won') return false;
    if (c.stun > .12) { c.buffer = .14; return false; }
    if (c.ground) return this.takeOff(1);
    if (c.jumps < this.stats.jumps) { c.slam = false; return this.takeOff(.86); }
    if (!c.slam && c.vh < 380) { c.slam = true; c.vh = Math.min(c.vh, -640); this.emit('slam', {}); return true; }
    c.buffer = .14;
    return false;
  }
  takeOff(power) {
    const c = this.cat;
    c.vh = this.stats.jump * 1.055 * Math.pow(this.gravity / GRAVITY, .35) * (1 - .07 * Math.min(1, c.fat)) * power;
    c.ground = false; c.jumps++; c.buffer = 0; c.slam = false;
    this.emit('jump', { second: c.jumps > 1 });
    return true;
  }

  /* Returns true if the toy went off. */
  useToy() {
    const c = this.cat, s = this.stats, id = this.toy, power = toyPower(this.toyLv);
    if (!s.toy || this.phase !== 'run' || this.charge < 1 || c.stun > 0) { this.emit('notoy', {}); return false; }
    const inView = this.mice.filter(m => !m.dead && this.gapTo(m) < 640);
    if (!inView.length) { this.emit('notoy', { why: 'far' }); return false; }
    const mouth = { x: c.x + this.front, h: c.h + 34 };
    const first = this.target() || inView[0];
    const time = TOYS[id].base * power;
    if (id === 'yarn') this.addShot('yarn', mouth.x, Math.max(16, mouth.h - 10), { vx: c.ve + 430, vh: 40, r: 17, time });
    else if (id === 'fish') this.addShot('fish', mouth.x, mouth.h + 12, { vx: c.ve + 560, r: 25, time, hits: [], back: false, aim: first });
    else if (id === 'hairball') this.addShot('hairball', mouth.x, mouth.h, { r: 15 + 11 * Math.min(1.2, c.fat), time, ...this.lobTo(first, mouth, .5) });
    else if (id === 'bait') this.addShot('bait', mouth.x, mouth.h, { r: 14, time, land: true, ...this.lobTo(first, mouth, .55, 190) });
    else if (id === 'laser') {
      const m = this.toyTarget(inView);
      if (!m) { this.emit('notoy', { why: 'hidden' }); return false; }
      m.daze = m.boss ? time * .6 : time;
      this.emit('laserpointer', { m });
    } else if (id === 'cone') {
      const list = inView.filter(m => this.touchable(m));
      if (!list.length) { this.emit('notoy', { why: 'hidden' }); return false; }
      for (const m of list) { m.freeze = m.boss ? time * .45 : time; if (m.act === 'hop' || m.act === 'float') m.vh = Math.min(m.vh, 0); }
      this.emit('cone', { list });
    } else if (id === 'zap') {
      const list = inView.filter(m => this.touchable(m));
      if (!list.length) { this.emit('notoy', { why: 'hidden' }); return false; }
      for (const m of list) { this.pop(m); m.stun = Math.max(m.stun, m.boss ? time * .5 : time); this.hurt(m, this.toyLv >= 4 ? 2 : 1, 'toy'); }
      this.emit('zap', { list });
    } else if (id === 'cuke') {
      c.boost = time; c.v = Math.max(c.v, this.stats.top * .8);
      if (c.ground) { this.takeOff(.8); }
      this.emit('cuke', {});
    }
    this.charge = 0;
    this.emit('toy', { id });
    return true;
  }
  touchable(m) { return !m.dead && !m.phased && !m.dug; }
  toyTarget(list) {
    let best = null;
    for (const m of list) if (this.touchable(m) && !m.decoy && (!best || m.x < best.x)) best = m;
    return best;
  }
  /* Throw speeds that land on (or a little past) a moving mouse. */
  lobTo(m, from, time, past = 0) {
    const tx = m.x + m.v * time + past, g = 1500;
    return { vx: (tx - from.x) / time, vh: (0 - from.h) / time + .5 * g * time, g };
  }
  addShot(kind, x, h, extra) { const s = Object.assign({ id: this.nextId++, kind, x, h, vx: 0, vh: 0, r: 14, t: 0, dead: false }, extra); this.shots.push(s); return s; }
  addHazard(kind, x, h, extra) { const z = Object.assign({ id: this.nextId++, kind, x, h, vx: 0, vh: 0, r: 16, t: 0, dead: false, life: 9 }, extra); this.hazards.push(z); return z; }
  addPickup(kind, x, h) { this.pickups.push({ id: this.nextId++, kind, x, h, vx: 0, vh: 0, t: 0, dead: false }); }
  /* A mouse throws something at where the cat is going to be. */
  lob(m, kind, time) {
    const c = this.cat, g = 1100, h = 44 * m.scale + m.h;
    const tx = c.x + 24 + c.ve * time;
    this.addHazard(kind, m.x - 14, h, { vx: (tx - m.x) / time, vh: (14 - h) / time + .5 * g * time, g, r: kind === 'rocket' ? 17 : 14 });
  }
  leap(m, power) { m.vh = power * Math.pow(this.gravity / GRAVITY, .35); m.ground = false; }

  /* ---------------- waves ---------------- */
  spawn(code, order, entry) {
    const [type, trait] = code.split('+');
    const def = MICE[type], tr = trait ? TRAITS[trait] : {};
    const L = this.level ? this.level.i : Math.min(24, this.waveNo);
    let hp = def.hp + (tr.hp || 0) + (type === 'gold' ? 0 : this.stats.extraHp);
    if (this.endless && def.boss) hp = Math.round(hp * (.8 + this.waveNo / 60));
    const base = this.speedNow * def.spd * (tr.spd || 1);
    const time = 14.5 - .1 * L + def.extra + (hp - def.hp) * (def.boss ? 6 : 4) + order * 3;
    const x = this.cat.x + this.front + (def.boss ? 330 : Math.min(400, this.view + 70)) + order * 180;
    const m = {
      id: this.nextId++, type, trait: trait || null, boss: !!def.boss, scale: (def.scale || 1) * (tr.scale || 1),
      x, x0: x, h: 0, vh: 0, v: this.cat.ve * .6, ground: true, hp, hp0: hp, base, hole: x + base * time,
      val: def.val * (tr.val || 1), fat: def.fat * (tr.scale ? .6 : 1), entry, t: this.rng.range(0, 6), born: 0,
      act: 'run', at: this.rng.range(.7, 1.3), at0: 1, mul: 1, count: 0, step: this.rng.chance(.5) ? 0 : 1, cool: 0, cool2: 0,
      charges: 2, used: false, phased: false, dug: false, popped: false, pilot: false, high: false,
      slow: 0, stun: 0, freeze: 0, lure: 0, daze: 0, boost: 0, inv: 0, hurt: 0, shake: 0, dead: false, decoy: type === 'decoy', life: 99
    };
    if (type === 'float') m.h = 90;
    if (entry) entry.status = 'running';
    this.mice.push(m);
    this.emit('spawn', { m });
    return m;
  }
  nextWave() {
    if (this.endless) this.waves.push(this.makeWave(this.waveNo));
    const list = this.waves[this.waveNo];
    const entries = this.endless ? list.map(code => this.enlist(code, this.waveNo)) : this.roster.filter(e => e.wave === this.waveNo && e.status === 'waiting');
    list.forEach((code, i) => this.spawn(code, i, entries[i]));
    if (this.goldNext) { this.goldNext = false; this.spawn('gold', list.length, this.enlist('gold', this.waveNo)); }
    this.emit('wave', { n: this.waveNo, boss: list.some(code => MICE[code.split('+')[0]].boss) });
  }
  makeWave(n) {
    const r = this.rng;
    if (n % 10 === 9) return [['cheddar', 'baroness', 'shadow', 'king', 'mecha'][Math.floor(n / 10) % 5]];
    const pool = ['squeak', 'dash'];
    [['snap', 2], ['boing', 3], ['chunk', 4], ['dig', 6], ['float', 7], ['sling', 9], ['ninja', 11], ['tin', 13], ['boo', 15]]
      .forEach(([id, from]) => { if (n >= from) { pool.push(id); if (n < from + 4) pool.push(id); } });
    if (n > 12) pool.shift();
    const one = () => {
      let code = r.pick(pool);
      if (n >= 8 && r.chance(Math.min(.5, (n - 7) * .04))) code += '+' + r.pick(['swift', 'tough', 'rich', 'tiny']);
      return code;
    };
    const list = [one()];
    if (n >= 5 && r.chance(Math.min(.55, (n - 4) * .06))) list.push(one());
    if (n >= 4 && r.chance(.1)) list.push('gold');
    if (this.stats.crowd && n % 2 === 1) list.push('squeak');
    return list;
  }

  /* ---------------- one tick ---------------- */
  step(dt) {
    if (this.phase === 'done' || this.phase === 'snack') return;
    if (this.stop > 0) { this.stop -= dt; return; }
    this.dt = dt;
    this.t += dt;
    if (this.phase === 'ready') {
      this.timer -= dt;
      this.cat.wiggle = Math.max(0, this.cat.wiggle - dt * .35);
      if (this.timer <= 0) {
        this.phase = 'run';
        this.cat.v = this.stats.base + 60 + 170 * this.cat.wiggle;
        this.emit('go', { boost: this.cat.wiggle });
        this.nextWave();
      }
      return;
    }
    this.stepCat(dt);
    this.layTrack();
    this.stepMice(dt);
    this.stepProps();
    this.stepShots(dt);
    this.stepHazards(dt);
    this.stepPickups(dt);
    this.bite();
    this.flow(dt);
    this.tidy();
  }

  stepCat(dt) {
    const c = this.cat, s = this.stats;
    for (const k of ['inv', 'slow', 'boost', 'lunge', 'chomp', 'buffer']) if (c[k] > 0) c[k] = Math.max(0, c[k] - dt);
    if (c.stun > 0) { c.stun = Math.max(0, c.stun - dt); if (c.stun === 0) this.emit('recover', {}); }
    if (this.phase === 'run') {
      if (s.auto > 0) this.push(s.auto * dt);
      if (s.toy) this.addCharge(dt / TOYS[this.toy].cd * s.charge);
      if (c.zoomT <= 0 && c.zoom >= 100 && this.mice.some(m => !m.dead) && c.stun <= 0) {
        c.zoom = 0; c.zoomT = s.zoomTime; c.v = Math.max(c.v, s.top * .62); c.slow = 0;
        this.emit('zoomies', {});
      }
    }
    if (c.zoomT > 0 && (this.phase !== 'run' || this.mice.some(m => !m.dead))) {
      c.zoomT = Math.max(0, c.zoomT - dt);
      if (c.zoomT === 0) this.emit('zoomend', {});
    }
    const drag = s.drag * (1 - .24 * Math.min(1, c.fat));
    const floor = this.phase === 'run' ? s.base : 0;
    c.v = damp(c.v, floor, this.phase === 'run' ? drag : 2.2, dt);
    let ve = c.v;
    if (c.zoomT > 0) ve = ve * 1.45 + 60;
    if (c.boost > 0) ve = Math.max(ve, s.top * 1.3);
    if (c.slow > 0) ve *= .58;
    if (c.stun > 0) ve *= .35;
    if (!c.ground && this.phase === 'run') ve = Math.max(ve, 215);
    c.ve = damp(c.ve, ve, 14, dt);
    c.x += c.ve * dt;
    if (!c.ground) {
      c.vh -= this.gravity * dt;
      c.h += c.vh * dt;
      if (c.h <= 0) {
        c.h = 0; c.vh = 0; c.ground = true; c.jumps = 0;
        this.thud(c.slam);
        c.slam = false;
        if (c.buffer > 0 && c.stun <= 0) this.takeOff(1);
      }
    } else if (c.buffer > 0 && c.stun <= 0) this.takeOff(1);
    this.record.fatMax = Math.max(this.record.fatMax, c.fat);
  }

  /* A heavy cat landing shakes the floor. */
  thud(slam) {
    const c = this.cat, f = Math.min(1.2, c.fat);
    const strong = f >= .55 || (slam && f >= .2);
    this.emit('land', { cat: true, strong });
    if (!strong) return;
    const reach = 70 + 130 * f;
    for (const m of this.mice) {
      if (m.dead || m.phased || m.h > 24 || m.thudAt > this.t) continue;
      if (this.gapTo(m) > reach) continue;
      m.thudAt = this.t + 2.4;
      if (m.dug) { m.dug = false; setAct(m, m.boss ? 'dizzy' : 'rise', m.boss ? 1.6 : .9); this.emit('rise', { m }); }
      else m.stun = Math.max(m.stun, m.boss ? .22 : .45);
      this.emit('shaken', { m });
    }
  }

  layTrack() {
    const c = this.cat, r = this.rng, s = this.stats;
    if (this.phase !== 'run') return;
    while (this.genX < c.x + 1300) {
      const x = this.genX;
      const boss = this.mice.some(m => m.boss && !m.dead);
      const dens = (this.level ? this.level.obs : Math.min(.95, .35 + this.waveNo * .04)) * s.obst * (boss ? .55 : 1);
      const nearHole = this.mice.some(m => !m.dead && Math.abs(m.hole - x) < 170);
      const put = !nearHole && r.chance(Math.min(.95, dens * 1.15));
      if (put) {
        const kind = r.pick(WORLDS[this.world].props);
        this.props.push({ id: this.nextId++, kind, x, w: PROPS[kind].w, h: PROPS[kind].h, type: PROPS[kind].kind || 'solid', state: 'ok', t: 0 });
        if (r.chance(.55)) for (let i = -2; i <= 2; i++) this.addPickup('treat', x + i * 42, 74 + 46 * Math.cos(i * .62));
      } else if (r.chance(.6)) for (let i = 0; i < 4; i++) this.addPickup('treat', x + i * 38, 24);
      const roll = r();
      if (roll < .045) this.addPickup('catnip', x + 190, 60);
      else if (roll < .07 && this.lives < this.startLives) this.addPickup('milk', x + 190, 60);
      const calm = 760 - 300 * Math.min(1, dens * .8);
      this.genX += Math.max(calm * r.range(.85, 1.25), c.ve * 1.25);
    }
  }

  stepMice(dt) {
    const c = this.cat, s = this.stats;
    for (const m of this.mice) {
      if (m.dead) continue;
      m.t += dt; m.born += dt; m.at -= dt;
      for (const k of ['slow', 'stun', 'freeze', 'lure', 'daze', 'boost', 'inv', 'hurt', 'cool', 'shake', 'life']) if (m[k] > 0) m[k] = Math.max(0, m[k] - dt);
      const gap = this.gapTo(m);
      const held = m.freeze > 0 || m.stun > 0 || m.lure > 0;
      if (held || m.daze > 0) m.at += dt;                  // its plan waits while it is stuck
      else if (m.born > .35) BRAINS[m.type](m, this, gap);
      if (m.dead) continue;

      let want = m.base * s.mouse * m.mul;
      if (gap > this.view + 130) want *= .74;              // waits for you, cheekily
      else if (gap < 110 && !m.boss) want *= 1.05;         // panics
      if (m.born < .35) want *= .5;
      if (m.boost > 0) want = Math.max(want, m.base * s.mouse) * 1 + 330;
      if (m.slow > 0) want *= .38;
      if (m.daze > 0) want = m.boss ? want * .3 : -Math.min(150, m.base * .5);
      if (held) want = 0;
      if (this.phase === 'lost') want = m.base * 1.4;
      m.v = damp(m.v, want, held ? 16 : 9, dt);
      m.x += m.v * dt;

      const flying = (m.type === 'float' && !m.popped) || m.act === 'hover';
      if (!flying || m.freeze > 0 || m.stun > 0) {
        if (m.h > 0 || m.vh > 0) {
          m.vh -= this.gravity * (m.act === 'hop' ? .92 : 1) * dt;
          m.h += m.vh * dt;
          if (m.h <= 0) { m.h = 0; m.vh = 0; m.ground = true; if (m.act === 'fallen') this.emit('stomp', { m, soft: true }); }
        }
      }
      if (m.type === 'gold' || m.type === 'squeak' || !m.boss) this.hopProps(m);
      else this.smashProps(m);

      /* Untouchable mice stay just ahead: the cat never runs past one. */
      const nose = c.x + this.front + 24 * m.scale - 12;
      if (m.x < nose && !this.canBite(m)) m.x = nose;

      if (m.x >= m.hole && this.phase === 'run' && (m.h < 60 || m.boss || (m.type === 'float' && !m.popped))) this.escape(m);
    }
  }
  hopProps(m) {
    if (m.h > 0 || m.dug || m.phased || m.v < 60) { return; }
    for (const p of this.props) {
      if (p.state !== 'ok') continue;
      const d = p.x - m.x;
      if (d > -10 && d < 40) {
        if (m.type === 'tin') { p.state = 'broken'; this.emit('smash', { p, by: m }); }
        else if (m.act !== 'hop') { m.vh = 300 * Math.pow(this.gravity / GRAVITY, .5); m.h = .1; }
        return;
      }
    }
  }
  smashProps(m) {
    if (m.dug || m.h > 60) return;
    for (const p of this.props) if (p.state === 'ok' && Math.abs(p.x - m.x) < 46) { p.state = 'broken'; this.emit('smash', { p, by: m }); }
  }

  escape(m) {
    m.dead = true;
    if (m.entry) m.entry.status = 'gone';
    this.emit('escape', { m });
    if (m.type === 'gold') return;                         // Goldies are a bonus, losing one is free
    this.escaped++;
    this.streak = 0;
    this.cat.v *= .7;
    this.lives = m.boss ? 0 : this.lives - 1;
    if (this.lives <= 0) { this.lives = 0; this.phase = 'lost'; this.timer = 1.8; this.emit('lost', { boss: m.boss }); }
  }

  canBite(m) {
    if (m.dead || m.phased || m.dug || m.inv > 0) return false;
    const c = this.cat;
    if (c.h < 14) return m.h <= 50;
    return Math.abs((m.h + 16 * m.scale) - (c.h + 40)) < 84 + 14 * (m.scale - 1);
  }
  bite() {
    const c = this.cat;
    if (this.phase !== 'run' || c.stun > 0 || c.lunge > .14) return;
    const reach = this.stats.pounce + (c.ground ? 0 : 16) + (c.zoomT > 0 ? 14 : 0);
    let best = null, bestGap = 1e9;
    for (const m of this.mice) {
      if (!this.canBite(m) || m.born < .3) continue;
      const gap = this.gapTo(m);
      if (gap <= reach && gap < bestGap) { best = m; bestGap = gap; }
    }
    if (!best) return;
    c.lunge = .2; c.chomp = .3;
    this.hurt(best, 1, 'bite');
  }

  /* Toys wear a mouse down, but only a bite can catch it. */
  hurt(m, amount, by) {
    if (m.dead) return;
    if (m.decoy) { m.dead = true; this.emit('puff', { m }); return; }
    const byBite = by === 'bite';
    const n = byBite ? amount : Math.min(amount, m.hp - 1);
    if (n <= 0) return;
    m.hp -= n;
    if (m.hp <= 0) { this.catchMouse(m); return; }
    m.hurt = .4;
    m.inv = byBite ? .5 : .12;
    if (byBite) { m.boost = m.boss ? .7 : .55; m.stun = m.freeze = m.lure = m.daze = 0; m.slow *= .3; this.cat.v *= .8; this.stop = .05; if (m.act === 'hover') { m.at = 0; } }
    this.emit('hurt', { m, by, n });
    if (m.type === 'mecha' && !m.pilot && m.hp <= 3) {
      m.pilot = true; m.scale = 1; m.dug = m.phased = false; m.h = Math.max(m.h, 30); m.vh = 420; m.stun = .5;
      if (m.beam) { m.beam.dead = true; m.beam = null; }
      setAct(m, 'run', 1.4);
      this.emit('break', { m });
    } else if (m.type === 'shadow' && (m.hp === 5 || m.hp === 3 || m.hp === 1)) this.hideAmongCopies(m);
    else if (m.boss && byBite && m.act !== 'hover' && !m.pilot) setAct(m, 'run', .9);
  }
  hideAmongCopies(m) {
    const from = m.x;
    const spots = [150, 245, 340].map(d => this.cat.x + this.front + d + 40);
    const mine = this.rng.range(0, 3) | 0;
    spots.forEach((x, i) => {
      if (i === mine) { m.x = Math.max(x, m.x + 60); return; }
      const d = this.spawn('decoy', 0, null);
      d.x = x + (i > mine ? 40 : 0); d.scale = m.scale; d.base = m.base; d.hole = Infinity; d.life = 6; d.v = m.v; d.born = .4;
    });
    m.inv = .35; m.boost = .2;
    setAct(m, 'smoke', .5);
    this.emit('vanish', { m, from });
  }

  catchMouse(m) {
    const c = this.cat, air = c.h > 24;
    m.dead = true;
    if (m.entry) m.entry.status = 'caught';
    this.streak++;
    const bonus = 1 + Math.min(1, .1 * (this.streak - 1));
    const got = Math.max(1, Math.round(m.val * this.mult * this.stats.treat * this.stats.reward * bonus * (air ? 1.5 : 1)));
    this.treats += got;
    this.caught += m.entry && m.entry.bonus ? 0 : 1;
    this.tally[m.type] = (this.tally[m.type] || 0) + 1;
    this.record.streak = Math.max(this.record.streak, this.streak);
    if (air) this.record.air++;
    c.fat = Math.min(2.4, c.fat + m.fat);
    if (c.zoomT <= 0) c.zoom = Math.min(100, c.zoom + 6);
    this.addCharge(.05);
    this.stop = m.boss ? .22 : .07;
    if (m.boss) for (const o of this.mice) if (o.decoy) o.dead = true;
    if (m.boss) this.hazards.length = 0;
    this.emit('catch', { m, got, air, streak: this.streak });
  }

  pop(m) {
    if (m.type !== 'float' || m.popped) return;
    m.popped = true; m.vh = 0; setAct(m, 'oops', 1.1);
    this.emit('pop', { m });
  }

  stepProps() {
    const c = this.cat, s = this.stats;
    for (const p of this.props) {
      p.t += this.dt;
      if (p.state !== 'ok') continue;
      const half = p.w * .36;
      if (c.x + 30 < p.x - half || c.x - 12 > p.x + half) continue;
      if (c.h > p.h * .72) continue;
      if (this.unstoppable || ((s.smash || c.fat >= 1) && p.type === 'solid')) {
        p.state = p.type === 'solid' ? 'broken' : 'used';
        if (p.type === 'solid') {
          this.record.smashed++;
          const got = Math.max(1, Math.round(this.mult * this.stats.reward));
          this.treats += got;
          this.emit('smash', { p, got });
        }
        continue;
      }
      if (c.inv > 0) continue;
      p.state = p.type === 'solid' ? 'knocked' : 'used';
      if (p.type === 'goo') { c.slow = 1.1; this.emit('goo', { p }); }
      else this.bonk(p.type === 'slip' ? 'slip' : 'prop', p);
    }
  }

  bonk(kind, what) {
    const c = this.cat;
    if (this.unstoppable) return false;
    if (c.inv > 0) return false;
    c.stun = kind === 'slip' ? .4 : .5;
    c.v *= kind === 'slip' ? .55 : .4;
    c.inv = 1.15;
    this.record.bonks++;
    this.emit('bonk', { kind, what });
    return true;
  }

  stepShots(dt) {
    const c = this.cat;
    for (const o of this.shots) {
      if (o.dead) continue;
      o.t += dt;
      if (o.kind === 'yarn') {
        if (o.h > o.r || o.vh > 0) { o.vh -= 1500 * dt; o.h = Math.max(o.r, o.h + o.vh * dt); if (o.h === o.r) o.vh = o.vh < -120 ? -o.vh * .4 : 0; }
        o.x += o.vx * dt;
        for (const m of this.mice) if (this.touchable(m) && m.h < 60 && Math.abs(m.x - o.x) < o.r + 22 * m.scale) {
          m.slow = Math.max(m.slow, m.boss ? o.time * .6 : o.time); if (m.act === 'hop') m.vh = Math.min(m.vh, 0);
          o.dead = true; this.emit('tangle', { m });
          if (m.decoy) this.hurt(m, 1, 'toy');
          break;
        }
        if (o.t > 2.4) o.dead = true;
      } else if (o.kind === 'fish') {
        if (!o.back) {
          const m = o.aim && !o.aim.dead ? o.aim : null;
          const goal = m ? m.h + 18 * m.scale : 40;
          o.h = damp(o.h, goal, 7, dt);
          o.x += (o.vx - 500 * o.t) * dt;
          if (o.t > .72) { o.back = true; o.hits = []; }
        } else {
          const tx = c.x + 40, th = c.h + 44, d = Math.hypot(tx - o.x, th - o.h) || 1;
          const sp = 620 + c.ve;
          o.x += (tx - o.x) / d * sp * dt; o.h += (th - o.h) / d * sp * dt;
          if (d < 46) { o.dead = true; this.addCharge(.12); this.emit('caughtfish', {}); }
        }
        for (const m of this.mice) if (this.touchable(m) && !o.hits.includes(m.id) && Math.hypot(m.x - o.x, m.h + 18 * m.scale - o.h) < o.r + 24 * m.scale) {
          o.hits.push(m.id);
          this.pop(m);
          m.stun = Math.max(m.stun, m.boss ? o.time * .4 : o.time);
          this.emit('fishhit', { m });
          this.hurt(m, 1, 'toy');
        }
        if (o.t > 3) o.dead = true;
      } else if (o.kind === 'hairball' || (o.kind === 'bait' && !o.down)) {
        o.vh -= o.g * dt; o.x += o.vx * dt; o.h += o.vh * dt;
        const hit = o.kind === 'hairball' && this.mice.some(m => this.touchable(m) && Math.hypot(m.x - o.x, m.h + 18 * m.scale - o.h) < o.r + 20 * m.scale);
        if (o.h <= 4 || hit) {
          if (o.kind === 'bait') { o.down = true; o.h = 0; o.t = 0; this.emit('baitdown', { o }); continue; }
          o.dead = true;
          const range = 62 + o.r * 2.2;
          for (const m of this.mice) if (this.touchable(m) && Math.abs(m.x - o.x) < range + 14 * m.scale && Math.abs(m.h - o.h) < 90) {
            this.pop(m); m.stun = Math.max(m.stun, m.boss ? o.time * .4 : o.time); this.hurt(m, 1, 'toy');
          }
          this.emit('splat', { x: o.x, h: Math.max(0, o.h), r: range });
        }
        if (o.t > 3) o.dead = true;
      } else if (o.kind === 'bait') {
        for (const m of this.mice) if (this.touchable(m) && m.h < 60 && Math.abs(m.x - o.x) < 24 + 10 * m.scale) {
          m.lure = Math.max(m.lure, m.boss ? o.time * .45 : o.time); o.dead = true; this.emit('nibble', { m }); break;
        }
        if (o.t > 5 || o.x < c.x - 200) o.dead = true;
      }
    }
  }

  stepHazards(dt) {
    const c = this.cat, front = this.front;
    for (const z of this.hazards) {
      if (z.dead) continue;
      z.t += dt; z.life -= dt;
      if (z.kind === 'laser') {
        const m = z.owner;
        if (!m || m.dead || m.pilot || z.life <= 0) { z.dead = true; continue; }
        z.x = m.x;
        if (z.t > .06 && c.h < 26 && !z.hit) { z.hit = true; this.bonk('laser', z); }
        continue;
      }
      z.x += z.vx * dt;
      if (z.g) {
        z.vh -= z.g * dt; z.h += z.vh * dt;
        if (z.h <= 4) { z.dead = true; this.emit('groundhit', { z }); continue; }
      }
      if (z.x < c.x - 320 || z.life <= 0) { z.dead = true; continue; }
      const nearX = clamp(z.x, c.x - 18, c.x + front - 16);
      const dx = Math.abs(z.x - nearX);
      if (z.kind === 'trap' || z.kind === 'shock' || z.kind === 'wheel' || z.kind === 'guard') {
        const top = z.kind === 'trap' ? 14 : z.kind === 'shock' ? 20 : z.kind === 'wheel' ? 36 : 34;
        if (dx > z.r * .7) continue;
        if (z.kind === 'guard' && !c.ground && c.vh < 0 && c.h < 62 && c.h > 4) { this.stompGuard(z); continue; }
        if (c.h > top) continue;
        if (this.unstoppable) { z.dead = true; if (z.kind === 'guard') this.stompGuard(z); else this.emit('groundhit', { z }); continue; }
        if (this.bonk(z.kind, z)) { if (z.kind !== 'shock') z.dead = true; }
      } else {
        const nearH = clamp(z.h, c.h + 6, c.h + 52 + 16 * Math.min(1, c.fat));
        if (Math.hypot(dx, z.h - nearH) > z.r) continue;
        z.dead = true;
        if (this.unstoppable) { this.emit('groundhit', { z }); continue; }
        if (z.kind === 'blob') { if (c.inv <= 0) { c.slow = 1.25; c.inv = .5; this.record.bonks++; this.emit('cheesed', { z }); } }
        else this.bonk(z.kind, z);
      }
    }
  }
  stompGuard(z) {
    z.dead = true;
    const c = this.cat;
    if (!c.ground) c.vh = 430;
    const got = Math.max(1, Math.round(3 * this.mult * this.stats.reward));
    this.treats += got; c.fat = Math.min(2.4, c.fat + .02);
    this.emit('stompguard', { z, got });
  }

  stepPickups(dt) {
    const c = this.cat, cx = c.x + 26, ch = c.h + 38;
    const range = this.stats.magnet + (c.zoomT > 0 ? 90 : 0);
    for (const p of this.pickups) {
      p.t += dt;
      const dx = cx - p.x, dh = ch - p.h, d = Math.hypot(dx, dh);
      if (d < range || p.pull) {
        p.pull = true;
        const sp = 520 + c.ve;
        p.x += dx / (d || 1) * sp * dt; p.h += dh / (d || 1) * sp * dt;
      }
      if (d < 44) {
        p.dead = true;
        if (p.kind === 'treat') { const got = Math.max(1, Math.round(this.mult * this.stats.reward)); this.treats += got; this.emit('treat', { p, got }); }
        else if (p.kind === 'catnip') { if (c.zoomT <= 0) c.zoom = Math.min(100, c.zoom + 45); else c.zoomT += 1; this.emit('catnip', { p }); }
        else if (p.kind === 'milk') { this.lives = Math.min(this.lives + 1, Math.max(3, this.startLives)); this.emit('milk', { p }); }
      } else if (p.x < c.x - 260) p.dead = true;
    }
  }

  flow(dt) {
    if (this.phase === 'won' || this.phase === 'lost') {
      this.timer -= dt;
      if (this.timer <= 0) { this.phase = 'done'; this.emit('done', {}); }
      return;
    }
    if (this.mice.some(m => !m.dead && !m.decoy)) { this.gapT = -1; return; }
    if (this.gapT < 0) {                                     // the wave has just ended
      this.gapT = .85;
      this.waveNo++;
      if (this.endless && this.waveNo % 10 === 0) { this.world = Math.floor(this.waveNo / 10) % WORLDS.length; this.emit('world', { w: this.world }); }
      const lastWave = !this.endless && this.waveNo >= this.waves.length;
      if (lastWave) { this.phase = 'won'; this.cleared = true; this.timer = 1.6; this.emit('won', {}); return; }
      this.pendingSnack = this.endless ? this.waveNo % 5 === 0 : this.level.snack === this.waveNo;
    }
    this.gapT -= dt;
    if (this.gapT <= 0) {
      if (this.pendingSnack) {
        this.pendingSnack = false;
        this.offered = this.offerSnacks();
        this.phase = 'snack'; this.gapT = .5;
        this.emit('snacktime', { list: this.offered });
        return;
      }
      this.nextWave();
      this.gapT = -1;
    }
  }
  offerSnacks() {
    const pool = Object.keys(SNACKS).filter(id => !SNACKS[id].need || SNACKS[id].need(this.stats));
    const list = [];
    while (list.length < 3 && pool.length) list.push(pool.splice(Math.floor(this.rng() * pool.length), 1)[0]);
    return list;
  }
  chooseSnack(id) {
    if (this.phase !== 'snack' || !SNACKS[id]) return false;
    SNACKS[id].apply(this.stats);
    if (SNACKS[id].now) SNACKS[id].now(this);
    this.snacks.push(id);
    this.offered = null;
    this.phase = 'run';
    this.emit('snack', { id });
    return true;
  }

  tidy() {
    const x = this.cat.x;
    if (this.mice.some(m => m.dead)) this.mice = this.mice.filter(m => !m.dead);
    if (this.shots.some(o => o.dead)) this.shots = this.shots.filter(o => !o.dead);
    if (this.hazards.some(o => o.dead)) this.hazards = this.hazards.filter(o => !o.dead);
    if (this.pickups.some(o => o.dead)) this.pickups = this.pickups.filter(o => !o.dead);
    if (this.props.length && this.props[0].x < x - 420) this.props = this.props.filter(p => p.x >= x - 420);
  }

  /* What the owner makes of it all. */
  result() {
    const total = this.endless ? this.caught + this.escaped : this.total;
    const share = total ? this.caught / total : 0;
    let tier = this.caught > 0 ? 1 : 0;
    if (this.endless) tier = this.caught >= 25 ? 3 : this.caught >= 10 ? 2 : tier;
    else if (this.cleared && tier) tier = this.escaped === 0 ? 3 : 2;
    const world = this.level ? WORLDS[this.level.w].mult : 1;
    const pay = this.endless ? 4 * this.caught + .5 * this.caught * this.caught : (9 + 2.2 * this.total) * world * share;
    const chonk = 1 + .3 * Math.min(1.5, this.cat.fat);
    const reward = Math.round(pay * REWARDS[tier].mult * this.stats.reward * chonk);
    return {
      cleared: this.cleared, stars: this.cleared ? clamp(3 - this.escaped, 1, 3) : 0, tier, reward, treats: this.treats,
      caught: this.caught, total, escaped: this.escaped, fat: this.cat.fat, chonk, tally: this.tally, record: this.record, waves: this.waveNo
    };
  }
}

const kgOf = fat => 4 + 12 * fat; // what the scales say
