/* ------------------------------------------------------------------
   13. THE CAT AT HOME: title screen, wardrobe mirror and owner's reward
   ------------------------------------------------------------------ */
const Home = {
  t: 0, room: null, key: '', floor: .67, cx: .5, wantFloor: .67, wantCx: .5, mode: 'home',
  fat: .12, fatV: 0, press: 0, pressV: 0, sy: 1, sv: 0, jigX: 0, jigVX: 0, jigY: 0, jigVY: 0, mood: 'calm', moodT: 0, blink: 2, nod: 0, look: 0,
  bits: [], owner: null, ownerX: 1, zzz: 0, petT: 0, wear: null,

  /* where the cat goes: home = title, dock = wardrobe, result = owner's visit */
  place(mode) {
    this.mode = mode; const wide = Stage.w > Stage.h * 1.15;
    this.wantCx = wide ? (mode === 'home' ? .29 : .28) : .5;
    this.wantFloor = wide ? .74 : { home: .675, dock: .385, result: .43 }[mode];
    if (mode !== 'result') this.owner = null;
  },
  snap() { this.floor = this.wantFloor; this.cx = this.wantCx; },
  fit() { this.place(this.mode); this.snap(); this.room = null; },
  geometry() {
    const s = Math.min(Stage.w / 430, Stage.h / 640), VW = Stage.w / s, VH = Stage.h / s;
    return { s, VW, VH };
  },
  paint() {
    const { s, VW, VH } = this.geometry(), hour = new Date().getHours(), trophies = WORLDS.map((w, i) => starsOf(i * 5 + 4) > 0);
    const wide = Stage.w > Stage.h * 1.15, key = [Stage.w, Stage.h, Stage.dpr, hour, trophies.join(''), this.wantCx].join('|');
    if (this.room && this.key === key) return;
    this.key = key; const cv = this.room || document.createElement('canvas'); cv.width = Math.round(Stage.w * Stage.dpr); cv.height = Math.round(Stage.h * 1.4 * Stage.dpr);
    const c = cv.getContext('2d'), k = s * Stage.dpr, L = -this.wantCx * VW, R = (1 - this.wantCx) * VW, seen = wide ? -L : R;
    c.setTransform(k, 0, 0, k, this.wantCx * cv.width, .76 * VH * k);
    paintRoom(c, { L, R, top: .76 * VH + 2, depth: .66 * VH, win: seen - 172 }, hour, trophies); this.room = cv;
  },
  pet() {
    this.petT = .5; this.sv -= 2.2; this.jigVY -= 70; this.pressV += 40; this.nod = Math.sin(this.t * 9) * .08;
  },
  startle(mood, time) { this.mood = mood; this.moodT = time; },
  heart(kind = 'heart', text) { this.bits.push({ kind, text, x: (Math.random() - .5) * 90, y: -150 - Math.random() * 40, vx: (Math.random() - .5) * 30, vy: -60 - Math.random() * 30, t: 0, ttl: 1.1 }); if (this.bits.length > 40) this.bits.shift(); },
  visit(tier, onGift) { this.owner = { tier, t: 0, given: false, onGift }; this.ownerX = 1; },

  update(dt) {
    this.t += dt; const s = Store.save, ease1 = 1 - Math.exp(-9 * dt);
    this.floor += (this.wantFloor - this.floor) * ease1; this.cx = this.wantCx;
    this.fatV += ((s.fat - this.fat) * 60 - this.fatV * 8) * dt; this.fat = clamp(this.fat + this.fatV * dt, 0, 2.6);
    this.sv += ((1 - this.sy) * 240 - this.sv * 12) * dt; this.sy = clamp(this.sy + this.sv * dt, .8, 1.16);
    this.pressV += (-this.press * 260 - this.pressV * 13) * dt; this.press = clamp(this.press + this.pressV * dt, -2, 6);
    const soft = .35 + Math.min(1.4, this.fat); this.jigVY += (-this.jigY * 200 - this.jigVY * 7) * dt; this.jigY = clamp(this.jigY + this.jigVY * dt, -8 * soft, 8 * soft); this.jigVX += (-this.jigX * 180 - this.jigVX * 7) * dt; this.jigX = clamp(this.jigX + this.jigVX * dt, -8, 8);
    this.moodT -= dt; this.petT -= dt; this.blink -= dt; if (this.blink < -.14) this.blink = 1.8 + Math.random() * 3.4; this.look = damp(this.look, Math.sin(this.t * .5) * .8, 2, dt); this.nod = damp(this.nod, 0, 6, dt);
    for (const b of this.bits) { b.t += dt; b.x += b.vx * dt; b.y += b.vy * dt; b.vy += 20 * dt; } this.bits = this.bits.filter(b => b.t < b.ttl);
    if (this.owner) { const o = this.owner; o.t += dt; this.ownerX = damp(this.ownerX, 0, 7, dt); if (!o.given && o.t > .95) { o.given = true; this.sv -= 2; this.pressV += 60; this.jigVY -= 110; this.startle(o.tier === 0 ? 'smug' : 'happy', 99); if (o.onGift) o.onGift(); } }
  },
  draw(c) {
    this.paint(); const { s, VW, VH } = this.geometry(), k = s * Stage.dpr, wide = Stage.w > Stage.h * 1.15, S = Store.save, wear = this.wear || S.wear;
    c.setTransform(1, 0, 0, 1, 0, 0); c.globalAlpha = 1; const fy = this.floor * VH;
    c.drawImage(this.room, 0, Math.round((fy - .76 * VH) * k));
    c.setTransform(k, 0, 0, k, this.cx * Stage.w * Stage.dpr, fy * k); c.lineCap = 'butt';
    /* helpers potter about */
    if (this.mode === 'home') {
      const n = Math.min(3, Math.ceil((S.helpers.kitten || 0) / 3)); const half = (wide ? this.cx : .5) * VW;
      if (S.helpers.vacuum) { const x = Math.sin(this.t * .35) * (half - 50); fill(c, oval(x, 66, 26, 5), 'rgba(50,20,30,.3)'); at(c, x, 54, 0, 1.05, 1.05, () => drawVacuum(c, 0, this.t)); }
      for (let i = 0; i < n; i++) { const x = [-half + 52, half - 50, -half + 104][i], hop = Math.abs(Math.sin(this.t * 2.2 + i * 2)) * 7 * (Math.sin(this.t * .7 + i * 3) > 0 ? 1 : 0); fill(c, oval(x, 40 + i * 5, 23, 5), 'rgba(50,20,30,.3)'); at(c, x, 38 + i * 5 - hop, 0, .56, .56, () => drawCatSit(c, { fur: ['smoky', 'calico', 'snowball'][i], fat: .1, t: this.t + i * 2, mood: hop > 1 ? 'happy' : 'calm', lookX: i % 2 ? -1 : 1, neck: 'bell', turn: i % 2 ? -.6 : .6 })); }
    }
    const show = this.owner, off = show ? -44 : 0, kg = kgOf(this.fat);
    if (show) { const slide = this.ownerX * (VW * .6), hold = ['pat', 'kibble', 'tuna', 'feast'][show.tier], patting = show.tier === 0 || show.given, q = clamp((show.t - .45) / .5, 0, 1), pat = Math.sin(this.t * 9) * 5; show.pose = { slide, hold, patting, q, pat }; at(c, 142 + slide, 22, 0, .98, .98, () => drawOwner(c, { t: this.t, mood: show.tier === 0 ? 'oops' : 'happy', part: 'body', nod: Math.sin(this.t * 2) * .03 })); }
    at(c, off, 20, 0, 1, 1, () => { drawScales(c, kg, this.press, this.t); });
    const mood = this.petT > 0 ? 'happy' : this.moodT > 0 ? this.mood : this.blink < 0 ? 'calm' : 'calm';
    at(c, off, 14 + this.press, 0, 1.24, 1.24, () => drawCatSit(c, { fur: wear.fur, hat: wear.hat, face: wear.face, neck: wear.neck, fat: this.fat, t: this.t, mood, blink: this.blink < 0 ? 1 : 0, lookX: show ? 1 : this.look, lookY: show ? -.4 : .1, sx: 1 / Math.sqrt(this.sy), sy: this.sy, jigX: this.jigX, jigY: this.jigY, nod: this.nod, turn: show ? .5 : this.look * .35, paws: show && show.given && show.tier > 0 ? 'up' : '', twitch: this.blink < .5 ? Math.sin(this.t * 30) * .07 : 0, chomp: show && show.given && show.tier > 0 && show.t < 3.2 ? Math.abs(Math.sin(show.t * 9)) * .8 : 0 }));
    if (show) {
      const { slide, hold, patting, q, pat } = show.pose, ch = 1.24 * (54 + 16 * Math.min(1, this.fat) + 9 * Math.max(0, this.fat - 1)) + 62;
      if (show.tier > 0) at(c, off + 74, lerp(-120, 8, easeOut(q)), 0, 1.75, 1.75, () => { c.globalAlpha = clamp(q * 3, 0, 1); drawIcon(c, hold); c.globalAlpha = 1; });
      if (patting) at(c, 142 + slide, 22, 0, .98, .98, () => drawOwner(c, { t: this.t, part: 'arm', hand: [-150 + this.fat * 4, -ch - 26 + pat] })); else at(c, 142 + slide, 22, 0, .98, .98, () => drawOwner(c, { t: this.t, part: 'arm', hand: [-66, -40 - 40 * (1 - q)] }));
    }
    for (const b of this.bits) { const a = clamp((b.ttl - b.t) * 3, 0, 1); c.globalAlpha = a; if (b.kind === 'heart') heart(c, off + b.x, b.y, 8); else if (b.kind === 'text') chonk(c, b.text, off + b.x, b.y, 19, '#ffd84d'); else if (b.kind === 'treat') treat(c, off + b.x, b.y, 9, b.t * 5); c.globalAlpha = 1; }
  },
  /* Is this point (in css pixels) on the cat? */
  hits(x, y) { const { s, VH } = this.geometry(), cx = this.cx * Stage.w, fy = this.floor * VH * s; return Math.abs(x - cx) < 95 * s + 20 && y < fy + 50 * s && y > fy - 235 * s; }
};
