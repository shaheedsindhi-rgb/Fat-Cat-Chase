/* Turns the drawing code into sprite sheets for Godot. Runs in a browser page. */
const PXU = 2.5;                                  // texture pixels per world unit
/* light from above over a finished drawing; the dark outlines stay as they are */
function sunny(d, w, x0, y0, x1, y1, hi, lo) {
  const h = Math.max(1, y1 - y0);
  for (let y = y0; y <= y1; y++) {
    const q = (y - y0) / h, up = q < .5 ? hi * (1 - q * 2) * (1 - q * 2) : 0, dn = q > .5 ? lo * (q * 2 - 1) : 0;
    if (!up && !dn) continue;
    for (let x = x0; x <= x1; x++) {
      const i = (y * w + x) * 4; if (!d[i + 3]) continue;
      const lum = (d[i] * .3 + d[i + 1] * .59 + d[i + 2] * .11) / 255, k = Math.min(1, Math.max(0, (lum - .2) / .2));
      for (let j = 0; j < 3; j++) d[i + j] = d[i + j] + ([255, 250, 228][j] - d[i + j]) * up * k - d[i + j] * [1, 1.12, .85][j] * dn * k;
    }
  }
}
function trimmed(b, scale, draw, light) {                // b = [x0,y0,x1,y1] in units, big enough to hold the drawing
  const w = Math.ceil((b[2] - b[0]) * scale), h = Math.ceil((b[3] - b[1]) * scale), cv = new OffscreenCanvas(w, h), c = cv.getContext('2d', { willReadFrequently: true });
  c.scale(scale, scale); c.translate(-b[0], -b[1]); c.lineCap = 'butt'; draw(c);
  const img = c.getImageData(0, 0, w, h), d = img.data; let x0 = w, y0 = h, x1 = -1, y1 = -1;
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) if (d[(y * w + x) * 4 + 3] > 2) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
  if (x1 < 0) return { cv, x: 0, y: 0, w: 1, h: 1, ox: 0, oy: 0, cut: false };
  if (light) { sunny(d, w, x0, y0, x1, y1, light[0], light[1]); c.putImageData(img, 0, 0); }
  const cut = x0 === 0 || y0 === 0 || x1 === w - 1 || y1 === h - 1;
  return { cv, x: x0, y: y0, w: x1 - x0 + 1, h: y1 - y0 + 1, ox: b[0] + x0 / scale, oy: b[1] + y0 / scale, cut };
}
class Sheet {
  constructor(name, maxW = 2048, pad = 3) { this.name = name; this.maxW = maxW; this.pad = pad; this.list = []; this.extra = {}; this.warn = []; }
  add(id, b, draw, scale = PXU, light = this.light) { const f = trimmed(b, scale, draw, light); f.id = id; f.scale = scale; f.box = b; if (f.cut) this.warn.push(id); this.list.push(f); return this; }
  async build() {
    const pad = this.pad, order = this.list.slice().sort((a, b) => b.h - a.h || b.w - a.w); let area = 0, widest = 0; for (const f of order) { area += (f.w + pad) * (f.h + pad); widest = Math.max(widest, f.w + pad * 2); }
    let W = 128; while (W < widest || (W < this.maxW && W * W < area * 1.12)) W *= 2;
    let x = pad, y = pad, row = 0; for (const f of order) { if (x + f.w + pad > W) { x = pad; y += row + pad; row = 0; } f.ax = x; f.ay = y; x += f.w + pad; row = Math.max(row, f.h); }
    const H = Math.ceil((y + row + pad) / 4) * 4, cv = new OffscreenCanvas(W, H), c = cv.getContext('2d'); for (const f of order) c.drawImage(f.cv, f.x, f.y, f.w, f.h, f.ax, f.ay, f.w, f.h);
    const frames = {}; for (const f of this.list) frames[f.id] = [f.ax, f.ay, f.w, f.h, +f.ox.toFixed(3), +f.oy.toFixed(3), f.scale, ...f.box];
    return { name: this.name, png: await b64(cv), meta: { frames, ...this.extra }, size: [W, H], warn: this.warn };
  }
}
async function b64(cv) { const blob = await cv.convertToBlob({ type: 'image/png' }), a = new Uint8Array(await blob.arrayBuffer()); let s = ''; for (let i = 0; i < a.length; i += 32768) s += String.fromCharCode.apply(null, a.subarray(i, i + 32768)); return btoa(s); }
async function picture(name, w, h, scale, draw) { const cv = new OffscreenCanvas(Math.round(w * scale), Math.round(h * scale)), c = cv.getContext('2d'); c.scale(cv.width / w, cv.height / h); draw(c); return { name, png: await b64(cv), size: [cv.width, cv.height], meta: null, warn: [] }; }

const FATS = [0, .2, .4, .6, .8, 1, 1.35, 1.7, 2.05, 2.4];
const MOODS = [['calm', {}], ['blink', { mood: 'calm', blink: 1 }], ['focus', {}], ['happy', {}], ['wild', {}], ['dizzy', {}], ['sad', {}], ['sleep', {}], ['scared', {}], ['smug', {}], ['bite', { mood: 'focus', chomp: .5 }], ['chomp', { mood: 'focus', chomp: 1 }], ['yum', { mood: 'happy', chomp: .7 }]];

const BAKE = {
  /* one sheet per coat: the parts of the head, running bodies, sitting bodies, raised paws */
  async cat(fur) {
    const f = FUR[fur], s = new Sheet('cat/' + fur, 2048, 7), H = [-60, -62, 60, 40], ck = 3.5, S = 3.2;
    for (const [side, id] of [[-1, 'ear_l'], [1, 'ear_r']]) s.add(id, H, c => headEar(c, f, side), S);
    for (const [turn, tag] of [[1, 's'], [0, 'f']]) { s.add('face_' + tag, H, c => headFace(c, f, turn, .3, ck, false), S); s.add('puff_' + tag, H, c => headFace(c, f, turn, .3, ck, true), S); }
    for (const [side, id] of [[-1, 'whisk_l'], [1, 'whisk_r']]) s.add(id, H, c => headWhiskers(c, f, fur, side, ck), S);
    s.add('eye_0', H, c => headEye(c, f.eye), S); s.add('eye_1', H, c => headEye(c, f.eye2 || f.eye), S); s.add('lid', H, c => headLid(c, f), S);
    s.add('pupil', H, c => fill(c, oval(0, 0, 3.7, 5.74), '#1b1029'), S); s.add('glint', H, c => fill(c, oval(0, 0, 1.8), '#fff'), S); s.add('nose', H, c => headNose(c, f), S);
    s.add('swirl', H, c => { const e = oval(0, 0, 6.8, 7.4); line(c, e, INK, 3); fill(c, e, '#fff'); const q = new Path2D(); for (let i = 0; i <= 40; i++) { const a = i / 40 * TAU * 2.1, r = .4 + i / 40 * 5; i ? q.lineTo(Math.cos(a) * r, Math.sin(a) * r) : q.moveTo(Math.cos(a) * r, Math.sin(a) * r); } c.lineCap = 'round'; line(c, q, INK, 1.5); }, S);
    for (const id of Object.keys(MOUTHS)) s.add('m_' + id, H, c => { c.lineCap = 'round'; line(c, MOUTHS[id], INK, 2.1); }, S);
    for (let i = 0; i < 8; i++) s.add('open_' + i, H, c => headMouthOpen(c, .14 + .86 * i / 7), S);
    s.add('tongue', H, c => { solid(c, 'M-3.6 -2C-4.6 6 -4.4 13 0 13C4.4 13 4.6 6 3.6 -2Z', '#ff7f92', 1.6); line(c, 'M0 0L0 8', '#d9506e', 1.3); }, S);
    FATS.forEach((fat, i) => {
      const k = catShape(fat);
      s.add('run_' + i, [-110, -190, 110, 20], c => paintBody(c, f, k, 0, 0, .3));
      s.add('sit_' + i, [-120, -130, 120, 20], c => drawCatSit(c, { fur, fat, t: 0, mood: 'calm', only: 'body' }));
      s.add('beg_' + i, [-120, -130, 120, 20], c => drawCatSit(c, { fur, fat, t: 0, mood: 'calm', only: 'body', paws: 'up' }));
      s.add('arms_' + i, [-120, -130, 120, 20], c => { const F = Math.min(1, fat), G = Math.max(0, fat - 1), w = 27 + 25 * F + 14 * G, h = 54 + 16 * F + 9 * G; sitArms(c, f, w, h, -h, 0); });
    });
    s.extra = { base: f.base, shade: f.shade, light: f.light, sock: f.sock, sockfar: mix(f.sock, f.shade, .35), mark: f.mark, mark2: f.mark2 || f.mark, belly: f.belly, pattern: f.pattern };
    return s.build();
  },
  async wear() {
    const s = new Sheet('cat/wear'), B = [-95, -95, 70, 70];
    const frames = { santa: 9, bow: 5, beanie: 3, wizard: 9, headband: 12 };
    for (const id of Object.keys(HATS)) { const n = frames[id] || 1; for (let i = 0; i < n; i++) s.add('hat_' + id + '_' + i, B, c => { const sway = n > 1 && id !== 'beanie' && id !== 'headband' ? i / (n - 1) : .3; HATS[id](c, id === 'beanie' ? [0, .035, .0714][i] : id === 'headband' ? i * TAU / 9 / n : .2, sway, 3.5); }); }
    for (const [turn, tag] of [[1, 's'], [0, 'f']]) for (const id of Object.keys(FACEWEAR)) { const tx = 5 * turn; s.add('face_' + id + '_' + tag, B, c => FACEWEAR[id](c, [-10.5 + tx * .9, 11 + tx * .9], -3.5, tx, .2)); }
    for (const id of Object.keys(NECKWEAR)) { if (id === 'cape') continue; const n = id === 'scarf' ? 12 : 1; for (let i = 0; i < n; i++) s.add('neck_' + id + '_' + i, B, c => NECKWEAR[id](c, i * TAU / 8 / n, id === 'scarf' ? .9 : .15, 3.5)); }
    s.add('neck_scarf_rest', B, c => { const y = 1.4; limb(c, new Path2D(`M8 ${20 + y}Q12 ${32 + y} 8 ${44 + y}`), '#ffd84d', 9); limb(c, new Path2D(`M12 ${20 + y}Q20 ${30 + y} 19 ${40 + y}`), '#e8433c', 9); band(c, '#e8433c', 11, 3.5); for (const x of [-11, 0, 11]) line(c, new Path2D(`M${x} ${17 + y + (8 - Math.abs(x) * .5)}l0 7`), '#ffd84d', 3.4); });
    return s.build();
  },
  async kittens() {
    const s = new Sheet('cat/kittens'), k = .42;
    for (const fur of ['smoky', 'calico', 'snowball', 'midnight', 'tuxedo']) {
      const neck = fur === 'midnight' || fur === 'tuxedo' ? 'none' : 'bell';
      for (let i = 0; i < 16; i++) s.add(fur + '_run_' + i, [-60, -60, 50, 15], c => { c.scale(k, k); drawCat(c, { fur, fat: .1, t: .3 + i / 16 * TAU / 13, run: 1, phase: i / 16, mood: 'happy', turn: 1, neck }); });
      s.add(fur + '_air', [-60, -60, 50, 15], c => { c.scale(k, k); drawCat(c, { fur, fat: .1, t: .3, run: 1, phase: .2, air: 1, rise: .4, mood: 'wild', turn: 1, neck }); });
      for (const m of ['happy', 'calm', 'blink', 'sleep']) s.add(fur + '_sit_' + m, [-40, -90, 50, 12], c => { c.scale(.56, .56); drawCatSit(c, { fur, fat: .1, t: .4, mood: m === 'blink' ? 'calm' : m, blink: m === 'blink' ? 1 : 0, neck, turn: .5, lookX: 1 }); });
    }
    return s.build();
  },
  async mouse(type) {
    const boss = MICE[type] && MICE[type].boss, sc = boss ? 1.95 : PXU, size = MOUSE_SIZE[type] * (boss ? MICE[type].scale : 1), s = new Sheet('mice/' + type, boss ? 4096 : 2048);
    const B = boss ? [-175, -250, 175, 45] : [-75, -160, 75, 30];
    const put = (id, o) => s.add(id, B, c => { if (o.act === 'dive') c.clip(box(-300, -300, 600, 303)); c.scale(size * (o.pilot ? .85 / (MICE[type].scale || 1) * 1.15 : 1), size * (o.pilot ? .85 / (MICE[type].scale || 1) * 1.15 : 1)); drawMouse(c, { type, t: .4, phase: 0, run: 1, panic: 0, act: 'run', k: 0, hp: 9, hp0: 9, sees: 0, vh: 0, air: 0, ...o }); }, sc);
    /* a movement that goes round and round: n frames for T seconds, `steps` strides in it */
    const R = TAU / 13, loop = (tag, n, T, o, steps = 1) => { for (let i = 0; i < n; i++) { const u = i / n; put(tag + '_' + i, { phase: u * steps, t: .4 + u * T, loop: { u, T }, ...o }); } };
    /* a movement that happens once: k runs from `from` to `to` in T seconds */
    const once = (tag, n, T, o, from = 0, to = 1, steps = 1) => { for (let i = 0; i < n; i++) { const q = n > 1 ? i / (n - 1) : 0; put(tag + '_' + i, { k: lerp(from, to, q), t: .4 + q * T, phase: q * steps, ...o }); } };
    if (type !== 'tin' && type !== 'boo' && type !== 'float') loop('run', 16, R, {});
    if (!boss && !['tin', 'boo', 'float', 'guard', 'decoy'].includes(type)) loop('scared', 16, R, { panic: 1, sees: 1 });
    if (type !== 'guard') put('held', { run: 0, panic: .9, sees: 1, act: 'run', dizzy: true, popped: type === 'float' }); put('ice', { run: 0, panic: 1, sees: 1, act: 'run', popped: type === 'float' });
    if (type === 'dash') loop('pant', 14, .625, { act: 'pant', run: .1, panic: 0, sees: 1 });
    if (type === 'snap') loop('drop', 8, R, { act: 'drop', run: 1, sees: 1, panic: 0 });
    if (type === 'chunk') once('windup', 12, .6, { act: 'windup', run: .4, sees: 1 }, .1, 1, 1);
    if (type === 'boing') { loop('hop', 10, TAU / 12, { act: 'hop', vh: 0, air: 1, sees: 1, k: .3 }, 0); put('land_0', { act: 'land', run: 0, sees: 1, k: 1 }); }
    if (type === 'dig') { once('dive', 10, .28, { act: 'dive', run: .5 }, 0, 1, .6); once('rise', 10, .7, { act: 'rise', run: 0, panic: .4 }, 0, .69, 0); }
    if (type === 'float') { loop('float', 10, TAU / 12, { panic: 0, sees: 0, run: 0, air: 1 }, 0); loop('floatscared', 10, TAU / 12, { panic: 1, sees: 1, run: 0, air: 1 }, 0); s.add('balloon', [-40, -50, 40, 50], c => { c.scale(size, size); balloon(c); }, sc); loop('run', 16, R, { popped: true }); loop('scared', 16, R, { popped: true, panic: 1, sees: 1 }); loop('oops', 8, R, { popped: true, act: 'oops', run: 0, panic: 1, sees: 1 }); }
    if (type === 'sling') once('aim', 12, .45, { act: 'aim', run: .7, sees: 1 }, 0, 1, 1);
    if (type === 'tin') for (const hp of [3, 2, 1]) { loop('hp' + hp, 16, R, { hp, hp0: 3 }); put('held' + hp, { hp, run: 0, panic: .9, sees: 1, dizzy: true }); }
    if (type === 'boo') loop('run', 14, TAU / 9, {}, 0);
    if (type === 'cheddar') { once('windup', 14, .65, { act: 'windup', run: .8 }, 0, 1, 1.5); loop('tired', 12, TAU / 9, { act: 'tired', run: .2 }); }
    if (type === 'baroness') { once('aim', 12, .55, { act: 'aim', run: .8 }, 0, 1, 1.2); once('dive', 10, .35, { act: 'dive', run: .4 }, 0, 1, .5); loop('dizzy', 18, TAU / 6, { act: 'dizzy', run: .1 }); }
    if (type === 'shadow') { once('aim', 12, .6, { act: 'aim', run: .9 }, 0, 1, 1.4); once('aimhigh', 12, .6, { act: 'aim', run: .9, high: true }, 0, 1, 1.4); loop('tired', 12, TAU / 9, { act: 'tired', run: .2 }); }
    if (type === 'king') { once('windup', 14, .7, { act: 'windup', run: .5 }, 0, 1, 1); loop('shout', 14, TAU / 7, { act: 'shout', run: .1 }); }
    if (type === 'mecha') { once('rockets', 10, .55, { act: 'rockets', run: .9 }, 0, 1, 1.2); once('charge', 12, .95, { act: 'charge', run: .9 }, 0, 1, 2); loop('laser', 14, R, { act: 'laser', run: .9 }); loop('hover', 14, TAU / 7, { act: 'hover', air: 1, run: 0 }, 0); loop('hot', 14, R * 2, { act: 'hot', run: .15 }); loop('pilot', 16, R, { pilot: true, panic: 1, sees: 1 }); put('pilotheld', { pilot: true, run: 0, panic: 1, sees: 1, dizzy: true }); }
    s.extra = { light: RATS[type].light, base: RATS[type].base, skin: RATS[type].skin };
    return s.build();
  },
  async things() {
    const s = new Sheet('things', 2048, 4), B = [-80, -110, 100, 60]; s.light = [.3, .17];
    for (const id of Object.keys(PROP_ART)) { const n = { vent: 12, barrel: 10 }[id] || 1, per = { vent: TAU / 7, barrel: TAU / 2 }[id] || 1; for (let i = 0; i < n; i++) s.add('prop_' + id + '_' + i, B, c => PROP_ART[id](c, i / n * per)); }
    s.add('part_flowerpot', B, c => potPlant(c)); for (const on of [0, 1]) s.add('part_dish_' + on, B, c => dishHead(c, on)); s.add('trap', B, c => mousetrap(c)); s.add('trap_shut', B, c => mousetrap(c, false));
    for (let i = 0; i < 3; i++) s.add('shock_' + i, B, c => HAZARD_ART.shock(c, { t: [.05, .1, 1][i] }));
    s.add('wheel', B, c => cheeseWheel(c, 25, 0)); for (const [id, z] of [['blob', { t: 0 }], ['clod', { t: 0 }], ['star', { t: 0 }]]) s.add(id, B, c => HAZARD_ART[id](c, z));
    for (let i = 0; i < 2; i++) s.add('rocket_' + i, B, c => HAZARD_ART.rocket(c, { t: i * .026, vx: -300, vh: 0 }));
    s.add('treat', B, c => treat(c, 0, 0, 11, 0)); s.add('catnip', B, c => { for (const a of [-.95, 0, .95]) at(c, 0, 6, a, 1, 1, () => { solid(c, 'M0 0C-9 -8 -7 -20 0 -25C7 -20 9 -8 0 0Z', '#5cc36a', 2.4); line(c, 'M0 -2L0 -20', '#2f8a48', 1.8); }); line(c, 'M0 6L0 16', INK, 6); line(c, 'M0 6L0 16', '#2f8a48', 3); }); s.add('milk', B, c => milkBottle(c));
    for (const id of Object.keys(TOY_ART)) s.add('toy_' + id, B, c => TOY_ART[id](c)); s.add('wedge', B, c => cheeseWedge(c));
    s.add('hole', [-60, -90, 100, 20], c => mouseHole(c, 1.57)); for (let i = 0; i < 2; i++) s.add('mound_' + i, B, c => { const w = i * 3 - 1.5; solid(c, new Path2D(`M-27 2Q-20 ${-15 - w} -4 ${-19 - w}Q14 ${-19 + w} 26 2Z`), '#a9744c'); fill(c, new Path2D(`M4 ${-19 - w}Q18 -14 26 2L6 2Q12 -8 4 ${-19 - w}Z`), '#7d5233'); for (const [a, b] of [[-14, -7], [-2, -12], [9, -6]]) fill(c, oval(a, b, 3, 2), '#c9976a'); });
    /* shelves, what stands on them, and what throws you up */
    for (const w of Object.keys(LEDGE_ART)) {
      const L = [-20, -30, 110, 80];
      s.add('ledge_' + w + '_l', L, c => { c.beginPath(); c.rect(-20, -30, 60, 110); c.clip(); LEDGE_ART[w](c, 0, 140, -1); }, PXU, null);
      s.add('ledge_' + w + '_m', L, c => { c.beginPath(); c.rect(0, -30, 80, 110); c.clip(); LEDGE_ART[w](c, -80, 160, 0); }, PXU, null);
      s.add('ledge_' + w + '_r', L, c => { c.beginPath(); c.rect(0, -30, 80, 110); c.clip(); LEDGE_ART[w](c, -100, 40, 1); }, PXU, null);
      s.add('ledge_' + w + '_s', [-40, 0, 60, 120], c => PROP_UP[w](c), PXU, null);
      s.add('bounce_' + w, B, c => BOUNCE_ART[w](c));
    }
    for (const id of Object.keys(ROLLER_ART)) s.add('roller_' + id, B, c => ROLLER_ART[id](c), PXU, null); s.add('sheen', B, c => { const e = oval(0, 0, 20); clipped(c, e, () => { fill(c, box(-20, -20, 40, 40), gradient(c, 0, -20, 0, 20, [0, 'rgba(255,255,255,.34)'], [.45, 'rgba(255,255,255,0)'], [.6, 'rgba(60,20,70,0)'], [1, 'rgba(60,20,70,.3)'])); fill(c, oval(-8, -10, 5, 2.8, -.6), 'rgba(255,255,255,.7)'); }); }, PXU, null);
    for (const id of Object.keys(KNOCK_ART)) s.add('knock_' + id, B, c => KNOCK_ART[id](c));
    s.add('toast', B, c => EXTRA_ART.toast(c)); s.add('prop_rock_0', B, c => EXTRA_ART.rock(c)); s.add('flame', B, c => EXTRA_ART.flame(c), PXU, null); s.add('bubble', B, c => EXTRA_ART.bubble(c), PXU, null);
    s.add('duck', B, c => at(c, 0, 0, 0, 1.6, 1.6, () => { solid(c, 'M-22 0C-26 -12 -14 -14 -8 -10C-6 -26 14 -26 14 -12C14 -8 12 -6 10 -4C16 -4 20 4 12 8C0 12 -18 10 -22 0Z', '#ffd84d', 2.4); solid(c, 'M13 -14L23 -12L13 -8Z', '#ff8a2e', 2); fill(c, oval(6, -15, 1.8), INK); }));
    s.add('heart', B, c => heart(c, 0, 0, 10)); s.add('heart_off', B, c => heart(c, 0, 0, 10, '#6b5f80', '#544a68')); s.add('star3', B, c => star(c, 0, 0, 10, '#ffd84d', 2)); s.add('vacuum', B, c => drawVacuum(c, 0, 0)); s.add('bonebit', B, c => at(c, 0, 0, 0, .5, .5, () => TOY_ART.fish(c)));
    for (const [id, col] of [['warn', '#ff5f4c'], ['warn_high', '#4fb9ff']]) s.add(id, B, c => { solid(c, 'M-13 -13Q0 -19 13 -13Q19 0 13 9Q6 13 3 13L-2 21L-5 13Q-10 12 -13 9Q-19 0 -13 -13Z', col, 2.4); line(c, 'M0 -10L0 1', '#fff', 5); fill(c, oval(0, 7, 2.8), '#fff'); });
    s.add('tangle', B, c => { for (const r of [-.35, .1, .5]) { const e = oval(0, 0, 25, 11, r); line(c, e, INK, 4.6); line(c, e, '#ff6f91', 2.4); } });
    s.add('ice', [-60, -90, 60, 20], c => { const w = 36, h = 62, p = box(-w, -h, w * 2, h + 3, 9); c.globalAlpha = .55; fill(c, p, '#8fe3ff'); c.globalAlpha = 1; line(c, p, INK, 5); line(c, p, '#d8f6ff', 2.4); line(c, `M${-w * .6} ${-h * .86}L${-w * .76} ${-h * .4}M${w * .4} ${-h * .2}L${w * .66} ${-h * .5}`, '#fff', 4); });
    for (let i = 0; i < 12; i++) s.add('cape_' + i, [-130, -120, 90, 60], c => { const rx = 50, ry = 40, cy = 0, run = 1, t = i * TAU / 11 / 12, g = Math.sin(t * 11) * 6.5, g2 = Math.cos(t * 11) * 7.8, up = 24, cape = new Path2D(`M${rx * .74} ${cy - ry * .62}Q${rx * .1} ${cy - ry * 1.36} ${-rx * .7} ${cy - ry * .9 - up * .5}Q${-rx * 1.2} ${cy - ry * .7 - up + g} ${-rx * 1.5 - 8 * run} ${cy - ry * .4 - up + g2}Q${-rx * 1.2} ${cy + ry * .06 - up * .4 - g} ${-rx * .8} ${cy - ry * .02}Q${-rx * .1} ${cy - ry * .4} ${rx * .5} ${cy - ry * .18}Z`); solid(c, cape, '#e8433c'); clipped(c, cape, () => fill(c, new Path2D(`M${-rx * 1.7} ${cy - ry * .3 - up + g2}Q${-rx * 1.1} ${cy - ry * .32 - up * .5} ${-rx * .3} ${cy - ry * .52}Q${rx * .2} ${cy - ry * .6} ${rx * .5} ${cy - ry * .2}L${-rx} ${cy + ry}Z`), '#b92c33')); });
    s.add('cape_sit', [-120, -130, 120, 30], c => { const w = 52, top = -70; solid(c, new Path2D(`M-15 ${top + 6}Q${-w - 16} ${top + 30} ${-w - 15} -3Q0 7 ${w + 15} -3Q${w + 16} ${top + 30} 15 ${top + 6}Z`), '#c8353a'); });
    return s.build();
  },
  /* white shapes that the game tints: brush, sparks, dust and the like */
  async bits() {
    const s = new Sheet('bits', 1024, 14), W = '#fff', B = [-30, -30, 30, 30], S = 4;
    s.add('disc', [-17, -17, 17, 17], c => fill(c, oval(0, 0, 16), W), S); s.add('bar', [-34, -17, 34, 17], c => fill(c, box(-40, -16, 80, 32), W), S); s.add('dust', B, c => { fill(c, oval(0, 0, 14), W); }, 3);
    s.add('star', B, c => star(c, 0, 0, 14, W, 0), S); s.add('starline', B, c => star(c, 0, 0, 12, '#ffd84d', 2.6), S); s.add('spark', B, c => star(c, 0, 0, 16, W, 0, 4), S); s.add('flake', B, c => star(c, 0, 0, 14, W, 0, 6), S); s.add('shard', B, c => fill(c, poly([-10, -6], [8, -9], [7, 8], [-6, 7]), W), S); s.add('leaf', B, c => fill(c, 'M-14 0Q0 -11 14 0Q0 11 -14 0Z', W), S);
    s.add('heart', B, c => fill(c, 'M0 10C-16 0 -11 -11 -4.6 -9.6C-1.6 -9 0 -6 0 -5C0 -6 1.6 -9 4.6 -9.6C11 -11 16 0 0 10Z', W), S); s.add('bubble', B, c => { line(c, oval(0, 0, 12), W, 2.6); fill(c, oval(-4, -5, 3), W); }, S); s.add('paw', B, c => paw(c, 0, 0, 14, W), S); s.add('ring', [-60, -60, 60, 60], c => line(c, oval(0, 0, 50), W, 6), 3);
    s.add('glow', [-64, -64, 64, 64], c => { const g = c.createRadialGradient(0, 0, 0, 0, 0, 62); g.addColorStop(0, 'rgba(255,255,255,1)'); g.addColorStop(.5, 'rgba(255,255,255,.4)'); g.addColorStop(1, 'rgba(255,255,255,0)'); c.fillStyle = g; c.fillRect(-64, -64, 128, 128); }, 2); s.add('confetti', B, c => fill(c, box(-9, -6, 18, 12, 2), W), S);
    s.add('splat', [-90, -90, 90, 90], c => { c.lineCap = 'round'; cheeseSplat(c); }, 2.6);
    return s.build();
  },
  async icons() {
    const s = new Sheet('icons', 2048, 8), B = [-30, -30, 30, 30], S = 3;
    for (const id of [...Object.keys(ICONS), ...Object.keys(TOY_ART)]) { const k = { lucky: .9, turbo: .8, belly: .7, gang: .92, clutter: .95 }[id] || 1; s.add(id, B, c => at(c, 0, 0, 0, k, k, () => drawIcon(c, id)), S); }
    for (const type of DEX_ORDER) s.add('face_' + type, [-33, -33, 33, 33], c => { const disc = oval(0, 0, 32); fill(c, disc, INK); const inner = oval(0, 0, 28.6); fill(c, inner, mix(RATS[type].light, '#ffffff', .35)); c.save(); c.clip(inner); const [x, y, r] = FACE_AT[type]; c.scale(27.5 / r, 27.5 / r); c.translate(-x, -y); drawMouse(c, { type, t: .4, phase: 0, run: 0, panic: 0, act: 'run', k: 0, hp: 9, hp0: 9, sees: 0, popped: type === 'float' }); c.restore(); }, S);
    s.add('catface', [-60, -62, 60, 40], c => drawHead(c, FUR.marmalade, { fur: 'marmalade', fat: .5, turn: 0, t: .3, mood: 'happy' }), 1.6);
    const ic = (id, f) => s.add(id, [-14, -14, 14, 14], f, 6), L = (c, d, w = 3.2, col = '#fff') => { c.lineCap = 'round'; c.lineJoin = 'round'; line(c, d, INK, w + 3); line(c, d, col, w); };
    const plain = (c, d, w, col = INK) => { c.lineCap = 'round'; c.lineJoin = 'round'; line(c, d, col, w); };
    ic('back', c => plain(c, 'M4 -7L-4 0L4 7', 4)); ic('pause', c => plain(c, 'M-4 -6L-4 6M4 -6L4 6', 4.4)); ic('close', c => plain(c, 'M-6 -6L6 6M6 -6L-6 6', 4)); ic('play', c => fill(c, 'M-5 -8L9 0L-5 8Z', INK));
    ic('gear', c => { const p = new Path2D(); for (let i = 0; i < 8; i++) { const a = i * TAU / 8; p.moveTo(0, 0); p.lineTo(Math.cos(a) * 9.4, Math.sin(a) * 9.4); } c.lineCap = 'butt'; line(c, p, INK, 5); fill(c, oval(0, 0, 7.4), INK); fill(c, oval(0, 0, 3), '#fffaf0'); });
    ic('lock', c => { plain(c, 'M-4 -1L-4 -5A4 4 0 0 1 4 -5L4 -1', 3); fill(c, box(-7, -2, 14, 11, 2.5), INK); fill(c, oval(0, 3, 1.8), '#fff'); });
    ic('jump', c => { L(c, 'M0 9L0 -6M-6 0L0 -7L6 0', 4.6); }); ic('pawbig', c => paw(c, 0, 0, 12, INK)); ic('den', c => { fill(c, 'M-10 10L-10 0C-10 -13 10 -13 10 0L10 10Z', '#c48a4c'); fill(c, 'M-6.4 10L-6.4 1C-6.4 -8 6.4 -8 6.4 1L6.4 10Z', '#1d1230'); });
    ic('star_on', c => star(c, 0, .6, 11.4, '#ffcf3f', 1.6)); ic('star_off', c => star(c, 0, .6, 11.4, '#6b5f80', 1.6)); ic('life', c => heart(c, 0, 0, 9.4)); ic('life_off', c => heart(c, 0, 0, 9.4, '#6b5f80', '#544a68')); ic('tick', c => plain(c, 'M-6 0L-2 5L7 -6', 4, '#fff')); ic('cross', c => plain(c, 'M-5 -5L5 5M5 -5L-5 5', 4, '#fff'));
    /* the four big home buttons */
    s.add('menu_map', B, c => { solid(c, 'M-22 -14L-8 -19L8 -13L22 -18L22 14L8 19L-8 13L-22 18Z', '#8fd3d6'); fill(c, 'M-8 -19L8 -13L8 19L-8 13Z', '#c9f0e4'); c.setLineDash([4, 4]); line(c, 'M-15 9Q-6 -10 2 2Q8 10 14 -6', '#ff5135', 3); c.setLineDash([]); plain(c, 'M11 -11L18 -4M18 -11L11 -4', 3.4, '#ff5135'); }, S);
    s.add('menu_shop', B, c => { solid(c, 'M-17 -4L-14 20L14 20L17 -4Z', '#ff5135'); fill(c, 'M6 -4L5 20L14 20L17 -4Z', '#c5331f'); line(c, 'M-8 -2C-8 -20 8 -20 8 -2', INK, 7); line(c, 'M-8 -2C-8 -20 8 -20 8 -2', '#fff', 2.6); paw(c, 0, 9, 8, '#fff'); }, S);
    s.add('menu_wear', B, c => { at(c, 0, 26, 0, 1, 1, () => HATS.tophat(c)); }, S); s.add('menu_mice', B, c => { solid(c, box(-18, -21, 36, 42, 4), '#8a5fae'); fill(c, box(-18, -21, 7, 42, 3), '#6b3f90'); solid(c, oval(-2.6, -5, 5.4), '#cdbdaf', 2); solid(c, oval(10.6, -5, 5.4), '#cdbdaf', 2); solid(c, oval(4, 3, 9, 8), '#cdbdaf', 2); fill(c, oval(1, 1, 1.5), INK); fill(c, oval(7, 1, 1.5), INK); fill(c, oval(4, 5, 2), '#ff7f92'); }, S);
    /* for the leaderboard */
    s.add('trophy', B, c => {
      for (const k of [-1, 1]) at(c, 0, 0, 0, k, 1, () => { c.lineCap = 'round'; line(c, 'M13 -16C27 -19 27 2 11 3', INK, 8); line(c, 'M13 -16C27 -19 27 2 11 3', '#f0a92c', 3.4); });
      solid(c, 'M-5 8L5 8L6 17L-6 17Z', '#e0951f', 2.6); solid(c, box(-13, 16, 26, 8, 3), '#7a4fa0', 2.6); fill(c, box(4, 17, 8, 6, 2), '#5d3a80');
      solid(c, 'M-16 -23L16 -23C17 -4 11 10 0 11C-11 10 -17 -4 -16 -23Z', '#ffcf3f', 2.8); fill(c, 'M7 -21.6L14.6 -21.6C15 -6 10 7 2 9.4C8 1 9 -10 7 -21.6Z', '#eda72c'); fill(c, box(-14.6, -21.6, 29, 4.4, 1), '#fff0a8'); paw(c, -1, -6, 7.4, '#fff8dc');
    }, S);
    s.add('face_fox', [-33, -33, 33, 33], c => { fill(c, oval(0, 0, 32), INK); const inner = oval(0, 0, 28.6); fill(c, inner, '#2aa8a4'); c.save(); c.clip(inner); c.translate(0, 5); c.scale(.262, .262); foxHead(c, { lid: .4, grin: 1 }); foxShades(c, { shine: .35 }); c.restore(); }, S);
    s.add('app', [-60, -62, 60, 60], c => { }, 1);
    return s.build();
  },
  /* pictures of the clothes for the wardrobe */
  async thumbs() {
    const s = new Sheet('thumbs', 2048, 8), B = [-36, -34, 36, 34], S = 2.6, head = (c, o, k = .62, y = 12) => { c.save(); c.translate(0, y); c.scale(k, k); drawHead(c, FUR[o.fur || 'marmalade'], { fur: 'marmalade', fat: .3, turn: 0, t: .3, mood: 'calm', ...o }); c.restore(); };
    for (const id of Object.keys(FUR)) s.add('fur_' + id, B, c => head(c, { fur: id }, .72, 7), S);
    for (const id of Object.keys(HATS)) s.add('hat_' + id, B, c => { if (id === 'spacehelm') head(c, { hat: id }, .66, 6); else { const [hx, hy, hk] = { wizard: [6, 33, .7], santa: [6, 25, .82], bow: [11, 21, .95], pothelm: [-6, 24, .85], headband: [10, 14, .8], party: [0, 33, .9], viking: [0, 28, .85] }[id] || [0, id === 'goggles' || id === 'flowers' ? 20 : 29, .92]; at(c, hx, hy, 0, hk, hk, () => HATS[id](c, .02, .2, 0)); } }, S);
    for (const id of Object.keys(FACEWEAR)) s.add('face_' + id, B, c => head(c, { face: id }, .84, 6), S);
    for (const id of Object.keys(NECKWEAR)) s.add('neck_' + id, B, c => { if (id === 'cape') at(c, 0, 26, 0, .72, .72, () => { solid(c, 'M-15 -64Q-50 -40 -44 -2Q0 8 44 -2Q50 -40 15 -64Q0 -54 -15 -64Z', '#e8433c'); fill(c, 'M15 -64Q50 -40 44 -2Q30 4 16 4Q26 -30 6 -60Z', '#b92c33'); }); else at(c, 0, id === 'medal' || id === 'bandana' ? -26 : id === 'scarf' ? -27 : -20, 0, .95, .95, () => { if (id === 'scarf') { limb(c, 'M8 21Q12 33 8 45', '#ffd84d', 9); limb(c, 'M12 21Q20 31 19 41', '#e8433c', 9); band(c, '#e8433c', 11, 0); for (const x of [-11, 0, 11]) line(c, new Path2D(`M${x} ${17 + (8 - Math.abs(x) * .5)}l0 7`), '#ffd84d', 3.4); } else NECKWEAR[id](c, .2, .1, 0); }); }, S);
    const T = { paws: ['paw', '#5b4680'], hearts: ['heart', '#ff5f8a'], bubbles: ['bubble', '#e9fbff'], leaves: ['leaf', '#f0953a'], bones: ['bone', ''], embers: ['ember', ''], stars: ['spark', '#ffe14d'] };
    for (const id of Object.keys(T)) s.add('trail_' + id, B, c => { [[-18, 8, .7], [2, -9, 1], [19, 9, .8]].forEach(([x, y, k], i) => at(c, x, y, i * .5 - .5, k, k, () => { const [kind, col] = T[id]; if (kind === 'paw') paw(c, 0, 0, 11, col); if (kind === 'heart') heart(c, 0, 0, 11); if (kind === 'bubble') { line(c, oval(0, 0, 12), INK, 6); line(c, oval(0, 0, 12), '#c9f3ff', 3); fill(c, oval(-4, -5, 3), '#fff'); } if (kind === 'leaf') { solid(c, 'M-15 0Q0 -12 15 0Q0 12 -15 0Z', LEAVES[i]); line(c, 'M-12 0L12 0', 'rgba(42,26,62,.4)', 2); } if (kind === 'bone') at(c, 0, 0, 0, .7, .7, () => TOY_ART.fish(c)); if (kind === 'ember') { solid(c, 'M0 -14C10 -4 11 6 0 12C-11 6 -10 -2 -4 -6C-4 -2 -1 -1 0 -3C2 -6 -1 -10 0 -14Z', '#ff8a2e'); fill(c, 'M0 -3C5 2 5 7 0 9C-5 7 -5 3 0 -3Z', '#ffe14d'); } if (kind === 'spark') star(c, 0, 0, 13, ['#ffe14d', '#fff', '#c9b6ff'][i], 2, 4); })); }, S);
    for (const id of ['hat_none', 'face_none', 'neck_none', 'trail_none']) s.add(id, B, c => { if (id === 'trail_none') { c.globalAlpha = .8; for (const [x, y, r] of [[-18, 8, 7], [-2, 2, 11], [18, 6, 8]]) { fill(c, oval(x, y, r), '#d8cbb4'); } c.globalAlpha = 1; } else { line(c, oval(0, 0, 19), '#8a7a9c', 5); line(c, 'M-13 13L13 -13', '#8a7a9c', 5); } }, S);
    return s.build();
  },
  /* wide strips for each world, tiling left to right */
  async world(id) {
    const out = [], art = PLACES[id]; let i = 0;
    for (const l of art.layers) { const q = i === art.layers.length - 1 ? 2 : i === 0 ? (id === 'kitchen' || id === 'sewer' ? 2 : 1.6) : 1.9, w = l.w, h = l.h; out.push({ ...await picture(`worlds/${id}_${i}`, w, h, q, c => { c.translate(0, h); l.paint(c, w, h, makeRng(9)); }), info: { p: l.p, w, h, drift: l.drift || 0 } }); i++; }
    (art.bands || []).forEach((b, j) => { out.push({ band: b, j }); });
    const done = []; for (const o of out) { if (!o.band) { done.push(o); continue; } const b = o.band; done.push({ ...await picture(`worlds/${id}_floor${o.j}`, b.w, b.h + 14, 2.1, c => { c.translate(0, 14); b.paint(c, b.w, b.h, makeRng(9)); }), info: { p: b.p, w: b.w, h: b.h + 14, y: b.y - 14, band: true } }); }
    return done;
  },
  async floors() {
    const out = [], cols = [['#a94d6e', '#c9647c'], ['#9a4468', '#ba5974']];
    for (let r = 0; r < 2; r++) out.push(await picture('worlds/roofs_row' + r, 116, 46, 4, c => { fill(c, box(0, 0, 116, 26), '#6c2c50'); wrapped(c, 116, () => { for (let i = 0; i < 2; i++) { const x = i * 58, p = new Path2D(`M${x} 0L${x + 56.6} 0L${x + 56.6} 20Q${x + 28.3} 47 ${x} 20Z`); fill(c, p, cols[r][i ? 0 : 1]); fill(c, new Path2D(`M${x + 6} 4L${x + 12} 4L${x + 12} 18Q${x + 9} 20 ${x + 6} 17Z`), 'rgba(255,220,220,.16)'); } }); }));
    out.push(await picture('worlds/roofs_ridge', 74, 26, 4, c => { fill(c, box(0, 0, 74, 26), '#e58c86'); fill(c, box(0, 16, 74, 10), '#a84f66'); fill(c, box(0, 0, 3, 24), '#a84f66'); fill(c, box(0, 0, 74, 4), '#ffb8a4'); }));
    out.push(await picture('worlds/sewer_ledge', 1080, 100, 2, c => { fill(c, box(0, 0, 1080, 60), '#5c6a8a'); fill(c, box(0, 40, 1080, 24), '#39435f'); for (let i = 0; i < 10; i++) { fill(c, box(i * 108, 0, 4, 62), '#2c3550'); fill(c, box(i * 108 + 22, 14, 40, 5, 2.5), 'rgba(255,255,255,.10)'); } fill(c, box(0, 0, 1080, 6), '#8d9cbd'); const r = makeRng(4), d = new Path2D(); wrapped(c, 1080, () => { }); for (let i = 0; i < 12; i++) { const x = 45 + i * 90, l = 16 + r() * 34; d.moveTo(x - 13, 38); d.quadraticCurveTo(x - 9, 38 + l * .7, x, 38 + l + 12); d.quadraticCurveTo(x + 9, 38 + l * .7, x + 13, 38); d.closePath(); } fill(c, d, '#8fcf4a'); fill(c, box(0, 36, 1080, 6), '#c4f06a'); }));
    /* big things in the sky */
    out.push(await picture('worlds/sky_roofs', 240, 240, 2.4, c => { c.translate(120, 120); fill(c, oval(0, 0, 112), 'rgba(255,233,190,.1)'); fill(c, oval(0, 0, 88), 'rgba(255,233,190,.14)'); fill(c, oval(0, 0, 64), '#ffeec4'); for (const [x, y, r] of [[-20, -16, 12], [18, 10, 16], [-10, 26, 8], [26, -24, 7]]) fill(c, oval(x, y, r), '#f3d79c'); }));
    out.push(await picture('worlds/sky_garden', 240, 240, 2.4, c => { c.translate(120, 120); fill(c, oval(0, 0, 62), 'rgba(255,250,214,.55)'); fill(c, oval(0, 0, 44), '#fffbe0'); }));
    out.push(await picture('worlds/sky_moon', 240, 240, 2.4, c => { c.translate(120, 120); const e = oval(0, 0, 66); fill(c, oval(0, 0, 78), 'rgba(120,200,255,.14)'); fill(c, e, '#3f9fe0'); clipped(c, e, () => { fill(c, oval(-34, -22, 34, 24, .4), '#6fcf7a'); fill(c, oval(22, 20, 30, 26, -.5), '#6fcf7a'); fill(c, oval(40, -34, 18, 12), '#6fcf7a'); fill(c, oval(-10, -46, 40, 7, .1), '#fff'); fill(c, oval(6, 4, 34, 6, -.2), 'rgba(255,255,255,.85)'); fill(c, oval(42, 34, 74), 'rgba(18,12,51,.42)'); }); }));
    return out;
  },
  async home() {
    const out = [], L = -340, R = 340, top = 700, depth = 520, q = 1.9;
    out.push(await picture('home/room', R - L, top + depth, q, c => { c.translate(-L, top); paintRoom(c, { L, R, top, depth, win: 53, bare: true }, 12, []); }));
    for (const [id, hour] of [['dawn', 6], ['day', 12], ['dusk', 18], ['night', 22]]) out.push(await picture('home/window_' + id, 200, 270, 2.2, c => { c.translate(40, 40); paintWindowOnly(c, hour); }));
    const s = new Sheet('home/bits');
    BOSS_FACES.forEach((id, i) => { for (const won of [0, 1]) s.add('frame_' + i + '_' + won, [-32, -36, 32, 36], c => paintFrame(c, i, !!won)); });
    s.add('scales', [-125, -20, 125, 60], c => { fill(c, oval(0, 25, 118, 13), 'rgba(50,20,30,.3)'); solid(c, 'M-88 0L-98 18Q-98 29 -84 29L84 29Q98 29 98 18L88 0Z', '#eef3f9', 3); fill(c, 'M40 0L46 29L84 29Q98 29 98 18L88 0Z', '#c3cede'); }); s.add('plate', [-125, -30, 125, 30], c => { solid(c, box(-94, -9, 188, 13, 6), '#ff6a55', 3); fill(c, box(-88, -7, 176, 3.4, 1.7), '#ffb3a2'); });
    s.add('dial', [-60, -40, 60, 40], c => { solid(c, oval(0, 0, 45, 25), '#fff', 3); clipped(c, oval(0, 0, 45, 25), () => { for (let i = 0; i < 13; i++) { const a = Math.PI * (1.08 + i * .07); line(c, new Path2D(`M${Math.cos(a) * 42} ${6 + Math.sin(a) * 26}L${Math.cos(a) * 36} ${6 + Math.sin(a) * 21}`), i % 3 ? '#9aa7ba' : INK, i % 3 ? 1.4 : 2.2); } }); });
    for (const mood of ['happy', 'calm', 'oops']) for (const b of [0, 1]) s.add('owner_' + mood + '_' + b, [-110, -290, 110, 60], c => drawOwner(c, { t: b ? 1.78 : .1, mood, part: 'body' }));
    s.add('hand_pat', [-40, -40, 40, 40], c => { const k = gradient(c, 0, -14, 0, 14, '#dda47a', '#c98a62', '#b3764e'); solid(c, oval(-4, 2, 13, 11.5), k, 2.8); limb(c, 'M-10 4L-21 7M-10 9L-19 14M-9 -2L-20 -1', k, 6.4, 2.4); fill(c, oval(-3, 3, 9, 8), k); }); s.add('hand_hold', [-40, -40, 40, 40], c => { const k = gradient(c, 0, -14, 0, 14, '#dda47a', '#c98a62', '#b3764e'); solid(c, oval(-4, 2, 13, 11.5), k, 2.8); limb(c, 'M-10 -5L-12 -13M-2 -7L-2 -15M6 -5L8 -13', k, 6.4, 2.4); fill(c, oval(-3, 3, 9, 8), k); });
    s.add('table', [-60, -90, 60, 20], c => storyTable(c)); s.add('dome', [-60, -150, 60, 10], c => storyDome(c)); s.add('crumbs', [-60, -90, 60, 10], c => storyCrumbs(c));
    for (let n = 1; n <= 5; n++) s.add('gold_' + n, [-60, -60, 60, 40], c => c.scale(.62, .62) || goldWheel(c, [0, 1, 2, 3, 4].slice(0, n)), 3);
    s.add('piece', [-40, -40, 40, 20], c => goldPiece(c), 3);
    out.push(await s.build()); return out;
  },
  async appicon() {
    const S = 1024, whole = (c, K) => { iconSky(c, K, 'lagoon'); iconChase(c, K, { paw: false, loot: 1 }); }, out = [];
    out.push(await picture('icon', S, S, .5, c => { c.clip(box(0, 0, S, S, S * .24)); whole(c, .5); }));
    const layer = (name, f) => picture(name, 1536, 1536, 432 / 1536, c => { c.translate(256, 256); f(c, 432 / 1536); });
    out.push(await layer('icon_front', (c, K) => iconChase(c, K, { paw: false, loot: 1 })), await layer('icon_back', (c, K) => iconSky(c, K, 'lagoon')), await layer('icon_mono', c => iconPlain(c)));
    return out;
  }
};
/* strips for the map screen: a still view of each world with its boss waiting */
BAKE.maps = async () => {
  const out = [];
  for (const [i, id] of Object.keys(PLACES).entries()) out.push(await picture('worlds/map_' + id, 700, 300, 1.7, c => {
    const real = document.createElement.bind(document), bd = new Backdrop(id, 1.7), view = { w: 700, top: 215, depth: 90, zoom: 1, focus: 117 }, cam = [60, 330, 90, 40, 470][i];
    c.save(); c.translate(0, 212); const z = .62; c.scale(z, z); const v2 = { w: 700 / z, top: 215 / z, depth: 95 / z, zoom: 1, focus: 117 }; bd.draw(c, v2, cam, 1.3); bd.drawFloor(c, v2, cam, 1.3); c.restore();
    fill(c, box(0, 150, 700, 150), gradient(c, 0, 150, 0, 300, 'rgba(20,10,36,0)', 'rgba(20,10,36,.45)')); fill(c, box(0, 0, 700, 90), gradient(c, 0, 0, 0, 90, 'rgba(20,10,36,.42)', 'rgba(20,10,36,0)'));
  }));
  return out;
};

/* everything that only the story shows */
BAKE.story = async function () {
  const s = new Sheet('story/cast'), K = 1.5, Q = 2.2, B = [-160, -190, 170, 40], bosses = ['cheddar', 'baroness', 'shadow', 'king', 'mecha'];
  s.add('face', [-60, -60, 60, 60], c => goldFace(c, 46), Q);
  for (let i = 0; i < 16; i++) s.add('push_' + i, B, c => { c.scale(K, K); drawMouse(c, { type: 'cheddar', t: .4, loop: { u: i / 16, T: TAU / 13 }, phase: i / 16, run: 1, panic: 0, act: 'run', k: 0, hp: 9, hp0: 9, sees: 0, vh: 0, air: 0 }); }, Q);
  for (const id of bosses) s.add('with_' + id, B, c => { c.scale(K, K); bossWith(c, id); }, Q);
  for (const id of bosses) s.add('ko_' + id, B, c => { c.scale(K, K); drawMouse(c, { type: id, pilot: id === 'mecha', t: .4, phase: 0, run: 0, panic: .9, act: 'run', k: 0, hp: 1, hp0: 9, sees: 1, dizzy: true, vh: 0, air: 0 }); }, Q);
  const O = [-150, -290, 170, 60], hip = ['M-44 -118Q-84 -84 -52 -40', -50, -34, 'rest'];
  s.add('owner_shock', O, c => ownerPose(c, { mood: 'shock', arms: [['M-44 -118Q-104 -104 -44 -152', -37, -163, 'cheek', .3], ['M44 -118Q104 -104 44 -152', 37, -163, 'cheek', -.3]] }), Q);
  s.add('owner_point', O, c => ownerPose(c, { mood: 'stern', look: 1, arms: [['M44 -118Q84 -112 118 -138', 126, -142, 'point'], hip] }), Q);
  s.add('owner_proud', O, c => ownerPose(c, { mood: 'happy', arms: [['M44 -118Q86 -100 74 -56', 74, -50, 'rest'], hip] }), Q);
  s.add('owner_huh', O, c => ownerPose(c, { mood: 'oops', look: -1, arms: [['M44 -118Q88 -84 54 -42', 52, -36, 'rest'], hip] }), Q);
  for (const i of [0, 1]) s.add('rocket_' + i, [-80, -130, 80, 160], c => moonRocket(c, i), Q);
  return [await s.build(), await picture('story/den', 460, 390, 1.7, c => { c.translate(230, 330); storyDen(c); })];
};

/* what lies on the floor of each world */
BAKE.decor = async function () {
  const out = [];
  for (const w of Object.keys(DECOR_ART)) { const s = new Sheet('decor/' + w); for (const [id, f] of Object.entries(DECOR_ART[w])) s.add(id, [-190, -90, 190, 60], c => { c.lineCap = 'round'; f(c); }, 2.3); out.push(await s.build()); }
  return out;
};

/* the studio's mascot, in pieces */
BAKE.fox = async function () {
  const s = new Sheet('intro/fox', 2048), Q = 2.3, B = [-240, -190, 240, 320];
  const put = (id, f) => s.add(id, B, f, Q);
  put('body', c => foxBody(c));
  put('head_calm', c => foxHead(c, { lid: .4, look: 0, grin: .35 })); put('head_sly', c => foxHead(c, { lid: .55, look: .25, grin: 1, low: 1 })); put('head_wink', c => foxHead(c, { lid: .45, look: .2, grin: 1, low: 1, wink: 1 }));
  put('eyes_shut', c => foxEyes(c, { bare: 1, lid: 1 })); put('eyes_mid', c => foxEyes(c, { bare: 1, lid: .4, look: 0 })); put('eyes_left', c => foxEyes(c, { bare: 1, lid: .4, look: -1 })); put('eyes_right', c => foxEyes(c, { bare: 1, lid: .4, look: 1 })); put('eyes_sly', c => foxEyes(c, { bare: 1, lid: .7, look: 0 }));
  for (let i = 0; i < 8; i++) put('shades_' + i, c => foxShades(c, { shine: -.1 + i / 7 * 1.2 }));
  put('gleam', c => foxGleam(c)); put('paw', c => foxPaw(c)); put('tail', c => foxTail(c));
  for (let i = 0; i < 8; i++) for (const pass of ['edge', 'face']) put(`${pass}_${i}`, c => foxLetter(c, i, FOX_NAME[2], 'SHADRACK', { pass }));
  put('games', c => { for (const pass of ['edge', 'face']) for (let i = 0; i < 5; i++) foxGames(c, i, pass); });
  s.extra = { name: FOX_NAME, games: FOX_GAMES, paws: FOX_PAWS };
  return s.build();
};
