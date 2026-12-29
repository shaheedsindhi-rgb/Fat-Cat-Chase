/* ------------------------------------------------------------------
   6. MICE, RATS AND BOSSES
   Two skeletons: "quad" runs on four paws, "upright" on two.
   Every type adds its own colours, clothes and moves on top.
   o: { type, t, phase, run, panic, act, k (progress of the action, 0..1),
        hp, hp0, phased, popped, pilot, air, vh, sees (0..1 looking back) }
   ------------------------------------------------------------------ */
const RATS = {
  squeak: { base: '#b9a899', shade: '#8d7b6e', light: '#d6c8ba', belly: '#efe3d7', ear: '#f4aaa8', skin: '#eba09e' },
  dash: { base: '#5cc0c9', shade: '#37919d', light: '#90dde0', belly: '#dcf5f3', ear: '#ffb3b0', skin: '#f3a3a0' },
  snap: { base: '#a489dc', shade: '#7a60b5', light: '#c5b0ee', belly: '#ece3fb', ear: '#ffb0c0', skin: '#f3a3b0' },
  chunk: { base: '#8797b3', shade: '#64738f', light: '#aebad0', belly: '#dfe5ef', ear: '#f0a3ab', skin: '#e89aa0' },
  boing: { base: '#cfd957', shade: '#9fae36', light: '#e8ef93', belly: '#f8fad9', ear: '#ffb3a8', skin: '#f3a598' },
  dig: { base: '#7a5848', shade: '#543a30', light: '#9c7866', belly: '#c9a894', ear: '#d98f94', skin: '#ff9fae' },
  float: { base: '#ffd9bf', shade: '#e2ad8e', light: '#fff0e2', belly: '#fff7ef', ear: '#ffa9b5', skin: '#f59aa5' },
  sling: { base: '#d9b26c', shade: '#ae8543', light: '#efd29c', belly: '#faecd0', ear: '#f7a8a0', skin: '#ec9a92' },
  ninja: { base: '#3b4470', shade: '#272d50', light: '#5a659a', belly: '#4a5486', ear: '#3b4470', skin: '#f0c7a8' },
  tin: { base: '#c79f86', shade: '#9b7560', light: '#e2c2ad', belly: '#f3e2d6', ear: '#f4aaa8', skin: '#eba09e' },
  boo: { base: '#e6f8ff', shade: '#a9d9f2', light: '#ffffff', belly: '#ffffff', ear: '#c7b8ff', skin: '#bfe6fb' },
  gold: { base: '#ffcb3d', shade: '#dc9429', light: '#fff0a0', belly: '#fff0b8', ear: '#ffe08a', skin: '#ffb35c' },
  guard: { base: '#8f86a8', shade: '#6a6186', light: '#b3abc9', belly: '#ded9ea', ear: '#eba0ac', skin: '#e39aa6' },
  cheddar: { base: '#b08e6f', shade: '#86674d', light: '#cfb093', belly: '#ecd9c3', ear: '#efa39a', skin: '#e6988f' },
  baroness: { base: '#6a4c57', shade: '#48323d', light: '#8b6a76', belly: '#c4a2a6', ear: '#d18a97', skin: '#ff9fb0' },
  shadow: { base: '#35305a', shade: '#221e40', light: '#554e86', belly: '#443e70', ear: '#35305a', skin: '#e9bfa3' },
  king: { base: '#8f8aa8', shade: '#676284', light: '#b5b1ca', belly: '#dcd9e8', ear: '#e698a8', skin: '#dc92a2' },
  mecha: { base: '#c3cede', shade: '#8b9bb3', light: '#e9eff6', belly: '#74869f', ear: '#ff6a55', skin: '#ffb35c' }
};
RATS.decoy = RATS.shadow;

/* Time-driven wiggles. While a loop is being drawn frame by frame, o.loop = { u, T }:
   how far round it is (0..1) and how many seconds one round takes. Every wiggle then
   makes a whole number of swings, so the last frame runs into the first. */
const wt = (o, w) => o.loop ? Math.max(1, Math.round(w * o.loop.T / TAU)) * TAU * o.loop.u : o.t * w;
const run01 = o => clamp(o.run || 0, 0, 1);
function ratTail(c, x, y, len, o, color, w = 3.4) {
  const p = new Path2D(), n = 7; let a = Math.PI + .25 - .3 * (o.run || 0); p.moveTo(x, y);
  for (let i = 0; i < n; i++) { a += Math.sin(wt(o, 13) - i * .9) * .24 + .07; x += Math.cos(a) * len / n; y += Math.sin(a) * len / n; p.lineTo(x, y); }
  limb(c, p, color, w, 2);
  return [x, y];
}

/* The face, side on, nose to the right. (0,0) is the eye. */
function ratFace(c, p, o, opt = {}) {
  const panic = o.panic || 0, dizzy = o.dizzy;
  if (dizzy) { line(c, 'M-3.6 -3.6L3.6 3.6M3.6 -3.6L-3.6 3.6', INK, 2.4); return; }
  if (o.closed) { line(c, 'M-4 0Q0 4 4 0', INK, 2.2); return; }
  const r = 3.1 + 2.1 * panic + (opt.big || 0);
  const e = oval(0, 0, r, r * 1.12);
  line(c, e, INK, 2.6); fill(c, e, opt.eye || '#fff');
  const lx = lerp(1, -1.7, o.sees || 0), pr = lerp(2, 1.5, panic);
  fill(c, oval(lx, .3, pr, pr * 1.15), '#1b1029'); fill(c, oval(lx - .6, -.6, .7), '#fff');
  if (opt.brow) line(c, new Path2D(`M${-r - 1} ${-r - 2.6}L${r + 1} ${-r + .6}`), INK, 2.2);
}

/* On four paws: bounds along, one leap to a stride, ears and tail a moment behind. */
function quad(c, p, o, parts = {}) {
  const run = o.run, ph = o.phase, len = parts.long || 1, panic = o.panic || 0;
  const g = Math.cos(TAU * (ph - .28)) * run, bob = (.5 + .5 * Math.cos(TAU * (ph - .78))) * run * (3.4 + 1.6 * panic), tilt = -Math.sin(TAU * (ph - .28)) * .105 * run + (o.tilt || 0);
  const cs = Math.cos(tilt), sn = Math.sin(tilt), kx = 1 + .075 * g, ky = 1 - .075 * g;
  const spot = (x, y) => { x *= kx; y = (y + 12) * ky; return [x * cs - y * sn, -12 - bob + x * sn + y * cs]; };
  const inBody = draw => { c.save(); c.translate(0, -12 - bob); c.rotate(tilt); c.scale(kx, ky); c.translate(0, 12); draw(); c.restore(); };
  const foot = (hip, land, far, front) => {
    let [x, up, z] = pawPath(ph - land, .4, 12.5 * run, 7.6 * run), fx = hip + x + 1.5 * run, fy = -up;
    if (o.air) { fx = hip + (front ? 9 : -9); fy = -3; z = front ? -.3 : .8; }
    const [hx, hy] = spot(hip, -9), q = new Path2D(`M${hx} ${hy}Q${(hx + fx) / 2 + (front ? -2.4 : 2.4)} ${(hy + fy) / 2} ${fx} ${fy - 2.6}`);
    limb(c, q, far ? p.shade : p.base, 5.6, 2.2); solid(c, oval(fx + 1.9 * Math.cos(z), fy - 2 + 1.9 * Math.sin(z), 4.5, 2.6, z), far ? mix(p.skin, p.shade, .4) : p.skin, 2);
    if (!far) { const [ux, uy] = spot(hip, -11.4); fill(c, oval(ux, uy, 5.4, 5), p.base); }
  };
  const flap = Math.sin(TAU * (ph - .05)) * .17 * run, flop = -.12 - .34 * run - panic * .3 + flap;
  inBody(() => { if (parts.under) parts.under(); if (!parts.noTail) ratTail(c, -22 * len, -9, 33, o, p.skin); });
  foot(-13 * len, .55, true, false); foot(12 * len, .08, true, true);
  const body = new Path2D(`M29 -12C22 -20 15 -25 4 -27C${-12 * len} -31 ${-26 * len} -23 ${-26 * len} -11C${-26 * len} -3 ${-18 * len} -1 -8 -1C6 -1 15 -2 21 -5C26 -7 29 -9 29 -12Z`);
  inBody(() => {
    at(c, 9, -22, flop * .8, 1, 1, () => { solid(c, oval(0, -8, 7.6, 8.2), p.shade); fill(c, oval(.4, -7.6, 4.6, 5.2), mix(p.ear, p.shade, .35)); });
    solid(c, body, p.base);
    clipped(c, body, () => {
      fill(c, new Path2D(`M${-30 * len} -9Q-8 0 30 -10L30 4L${-30 * len} 4Z`), p.shade); fill(c, oval(7, -2, 17, 6), p.belly);
      fill(c, oval(-7, -24.5, 13, 3.4, -.1), p.light);
      if (parts.coat) parts.coat();
    });
    lit(c, body, -26 * len, -28, 29, 0, { hi: .24, lo: .16, rx: 1, ry: 1.4 });
  });
  foot(-15 * len, .62, false, false); foot(11 * len, .16, false, true);
  inBody(() => {
    if (parts.over) parts.over();
    at(c, 0, -25, flop, 1, 1, () => { const e = oval(0, -8, 9.6, 10); solid(c, e, p.base); lit(c, e, -10, -18, 10, 2, { hi: .3, lo: .18, rx: 1, ry: 1.2 }); fill(c, oval(.6, -7.4, 6.2, 6.8), p.ear); fill(c, oval(1.6, -5.4, 4.2, 4), mix(p.ear, '#ffffff', .3)); });
    const w = Math.sin(TAU * ph * 2) * .8 * run;
    line(c, new Path2D(`M21 -10L31 ${-6 + w}M21 -9L29 ${-3 - w}M21 -11L32 ${-10 + w}`), 'rgba(42,26,62,.5)', 1);
    solid(c, oval(28.4, -12.4, 3, 2.7), parts.nose || '#ff7f92', 2); fill(c, oval(27.6, -13.4, 1, .7), 'rgba(255,255,255,.75)');
    if (panic > .5 || o.act === 'pant') { const wide = panic > .5 ? .8 * Math.sin(TAU * ph * 2) : 0, m = oval(19, -6.2, 3.7 + wide * .3, 3.4 + wide); line(c, m, INK, 2.2); fill(c, m, '#7a1f3d'); fill(c, oval(19.4, -4.6 + wide * .4, 2, 1.3), '#ff7f92'); if (o.act === 'pant') limb(c, 'M20 -5.4L22 .4', '#ff8fa0', 3, 1.4); }
    else { fill(c, box(18.5, -7.4, 3.6, 4, .8), '#fff'); line(c, 'M14 -7.6Q18 -6 23 -7.6', INK, 1.6); }
    at(c, 14, -17, 0, 1, 1, () => ratFace(c, p, o, parts));
    if (parts.front) parts.front();
  });
}

/* arms: [backHand, frontHand] each [x, y] measured from the shoulder. */
function upright(c, p, o, parts = {}) {
  const run = o.run, ph = o.phase, b = parts.belly || 0, bx = 13 + 8 * b, by = 15 + 3.5 * b, hip = parts.hip || -13;
  const panic = o.panic || 0, step2 = Math.cos(ph * TAU * 2 + .5), bob = o.air ? 0 : (.5 - .5 * step2) * (4.6 - 1.4 * b) * run, squash = o.air ? 0 : step2 * (.045 + .03 * b) * run;
  const lean = (parts.lean === undefined ? .17 : parts.lean) * run + (o.tilt || 0) + (o.air ? 0 : Math.sin(ph * TAU) * .025 * run), cl = Math.cos(lean), sl = Math.sin(lean);
  const cy = hip - by + 5, hy = cy - by - 9 + step2 * 1.3 * run, hx = 4 + (parts.headX || 0) + 1.2 * run * Math.sin(ph * TAU * 2);
  c.save(); c.translate(0, -bob); c.rotate(lean);
  if (parts.under) parts.under({ cy, by, bx, hy, hx });
  if (!parts.noTail) ratTail(c, -bx + 3, hip + 1, parts.tail || 32, o, p.skin, 3.6);
  const leg = (x0, off, far) => {
    let [x, up, z] = pawPath(ph + off, .44, 14 * run, 10 * run);
    let fx = x0 + x + 2 * run, fy = (-up + bob - fx * sl) / cl;
    if (o.air) { z = 0; const l = parts.legs || 0; fx = x0 + (far ? 5 : -5) - l * 3; fy = l * 9 + Math.sin(wt(o, 12) + (far ? 2 : 0)) * 2; }
    if (parts.stamp && !far) fy -= parts.stamp * 16;
    const fw = parts.foot || 1;
    limb(c, new Path2D(`M${x0} ${hip}Q${(x0 + fx) / 2 + 4} ${(hip + fy) / 2} ${fx} ${fy - 3}`), far ? p.shade : (parts.trouser || p.base), 6.4 + b * 1.6, 2.2);
    z = z * .75 - lean; solid(c, oval(fx + 3.6 * fw * Math.cos(z), fy - 2.6 + 3.6 * fw * Math.sin(z), 6.4 * fw, 3.4, z), parts.shoe || (far ? mix(p.skin, p.shade, .35) : p.skin), 2.2);
  };
  leg(3 + b * 3, .5, true);
  const sw = Math.cos(ph * TAU), arms = parts.arms || (panic > .6 && run > .5 && !parts.calmArms
    ? [[-9 + 3 * Math.sin(ph * TAU * 2), -13 + 4.5 * sw], [12 + 3 * Math.cos(ph * TAU * 2), -13 - 4.5 * sw]]      // waves them about
    : [[-12 * sw * run - 2, 9.5 - 2.5 * Math.abs(sw) * run], [12 * sw * run + 5, 9 - 2.5 * Math.abs(sw) * run]]);
  const arm = (i) => {
    const sx = i ? 5 : -2, sy = cy - by * .42, [ax, ay] = arms[i];
    limb(c, new Path2D(`M${sx} ${sy}Q${sx + ax * .5 - (i ? -2 : 3)} ${sy + ay * .5 + 3} ${sx + ax} ${sy + ay}`), i ? p.shade : (parts.sleeve || p.base), 5 + b, 2.2);
    solid(c, oval(sx + ax, sy + ay, 3.7 + b * .5), i ? mix(p.skin, p.shade, .3) : p.skin, 2);
    if (parts.hold) { c.save(); c.translate(sx + ax, sy + ay); parts.hold(i); c.restore(); }
  };
  if (!parts.armsFront) arm(1);
  c.save(); c.translate(0, hip); c.scale(1 + squash, 1 - squash); c.translate(0, -hip);
  const body = new Path2D(`M0 ${cy - by}C${bx * .9} ${cy - by} ${bx} ${cy - by * .2} ${bx} ${cy + by * .25}C${bx} ${cy + by} ${bx * .6} ${cy + by} 0 ${cy + by}C${-bx * .6} ${cy + by} ${-bx} ${cy + by} ${-bx} ${cy + by * .25}C${-bx} ${cy - by * .2} ${-bx * .9} ${cy - by} 0 ${cy - by}Z`);
  solid(c, body, p.base);
  clipped(c, body, () => {
    fill(c, oval(bx * .3, cy + by * .3, bx * .72, by * .78), p.belly); fill(c, new Path2D(`M${-bx - 3} ${cy}Q${-bx * .6} ${cy + by * .8} ${bx} ${cy + by * .85}L${bx} ${cy + by + 4}L${-bx - 3} ${cy + by + 4}Z`), p.shade);
    if (parts.torso) parts.torso({ cy, by, bx });
  });
  lit(c, body, -bx, cy - by, bx, cy + by, { hi: .22, lo: .17, rx: 1, ry: 1.4 });
  c.restore();
  leg(-3 - b * 3, 0, false);
  if (parts.waist) parts.waist({ cy, by, bx });
  if (parts.armsFront) arm(1);
  /* head */
  c.save(); c.translate(hx, hy); c.rotate((parts.nod || 0) - lean * .5);
  const hs = parts.head || 1; c.scale((parts.back ? -1 : 1) * hs, hs);
  if (parts.behindHead) parts.behindHead();
  const eh = parts.earLong || 1, fl = (-.16 * run - .3 * panic + .15 * run * Math.sin(ph * TAU * 2 - .8)) * (eh > 1.2 ? 1.5 : 1);
  if (!parts.noEars) at(c, 8.4, -5, fl * .8, 1, 1, () => { solid(c, oval(1.1, -6, 7.4, 8.4 * eh, .3), p.shade, 2.4); fill(c, oval(1.6, -5.4, 4.4, 5.4 * eh, .3), mix(p.ear, p.shade, .35)); });
  const head = shape('M-13 1C-14 -10 -6 -14 1 -14C9 -14 14 -8 20 -1C24 3 24 7 19 9C12 13 4 14 -3 13C-10 12 -13 8 -13 1Z');
  solid(c, head, p.base, 2.4);
  clipped(c, head, () => { fill(c, 'M-15 4Q2 14 26 3L26 18L-15 18Z', p.shade); fill(c, oval(13, 9, 11, 5.6), p.belly); fill(c, oval(-2, -10.5, 8, 2.6, -.1), p.light); if (parts.mask) parts.mask(); });
  lit(c, head, -13, -14, 24, 14, { hi: .24, lo: .18, rx: 1, ry: 1.4 });
  if (!parts.noEars) at(c, -4.4, -5, fl, 1, 1, () => { const e = oval(-1.6, -7, 8.6, 9.4 * eh, -.25); solid(c, e, p.base, 2.4); lit(c, e, -10, -7 - 9.4 * eh, 8, 2, { hi: .3, lo: .16, rx: 1, ry: 1.2 }); fill(c, oval(-1.1, -6.4, 5.4, 6.2 * eh, -.25), p.ear); fill(c, oval(-.2, -4.6, 3.6, 3.8 * eh, -.25), mix(p.ear, '#ffffff', .3)); });
  if (!parts.noMouth) {
    line(c, 'M14 4L25 1M14 6L25 6M14 8L23 11', 'rgba(42,26,62,.45)', 1);
    solid(c, oval(21.5, 2.4, 3, 2.7), parts.nose || '#ff7f92', 2); fill(c, oval(20.7, 1.4, 1, .7), 'rgba(255,255,255,.75)');
    if ((o.panic || 0) > .5 || parts.shout) { const yell = parts.shout ? 0 : .7 * Math.sin(ph * TAU * 2) * run, m = oval(11.5, 9.6, 4.6 + (parts.shout ? 2 : 0), 3.9 + yell + (parts.shout ? 1.7 : 0)); line(c, m, INK, 2.2); fill(c, m, '#7a1f3d'); clipped(c, m, () => { fill(c, oval(12, 13.4, 4, 2.4), '#ff7f92'); fill(c, box(9.6, 4.4, 3.6, 3.2, .8), '#fff'); }); if (parts.pant) limb(c, 'M12 11L14 17', '#ff8fa0', 3.6, 1.4); }
    else { fill(c, box(11.6, 8.2, 3.4, 4, .8), '#fff'); line(c, 'M5 8Q11 10.6 18 7.6', INK, 1.7); }
  }
  at(c, 5, -2, 0, 1, 1, () => ratFace(c, p, parts.back ? { ...o, sees: 0 } : o, parts));
  if (parts.onHead) parts.onHead();
  c.restore();
  if (parts.scarf) { const [k1, k2] = parts.scarf, w = Math.sin(wt(o, 11)) * 3; limb(c, new Path2D(`M${hx - 6} ${hy + 12}Q${hx - 22} ${hy + 8 + w} ${hx - 36} ${hy + 14 - w}`), k1, 5.4, 2.2); limb(c, new Path2D(`M${hx - 6} ${hy + 13}Q${hx - 18} ${hy + 18 - w} ${hx - 30} ${hy + 24 + w}`), k2, 5.4, 2.2); line(c, new Path2D(`M${hx - 9} ${hy + 11}Q${hx} ${hy + 17} ${hx + 9} ${hy + 11}`), INK, 11); line(c, new Path2D(`M${hx - 9} ${hy + 11}Q${hx} ${hy + 17} ${hx + 9} ${hy + 11}`), k1, 6.4); }
  arm(0);
  if (parts.over) parts.over({ cy, by, bx, hy, hx });
  c.restore();
}

/* ---- small props the mice carry ---- */
function cheeseWedge(c, s = 1) {
  c.save(); c.scale(s, s);
  solid(c, 'M-11 5L10 -7L13 5Z', '#ffd24a', 2.2); fill(c, 'M-11 5L13 5L12.4 2L-6 2Z', '#eda92c'); fill(c, oval(5, -.6, 1.9), '#eda92c'); fill(c, oval(9.4, 2.6, 1.3), '#d98f1f'); c.restore();
}
function cheeseWheel(c, r, spin) {
  solid(c, oval(0, 0, r), '#f2b531', 2.8); c.save(); c.rotate(spin); fill(c, oval(0, 0, r * .8), '#ffd75e');
  for (const [x, y, q] of [[.32, -.3, .17], [-.36, .12, .13], [.12, .42, .15], [-.18, -.46, .1], [.52, .22, .08]]) fill(c, oval(x * r, y * r, q * r), '#e59f2c');
  fill(c, new Path2D(`M0 0L${r * .84} ${-r * .12}L${r * .84} ${r * .12}Z`), '#c97a1d'); c.restore();
  c.globalAlpha = .55; line(c, new Path2D(`M${-r * .62} ${-r * .46}Q${-r * .3} ${-r * .8} ${r * .1} ${-r * .76}`), '#fff8d8', r * .11); c.globalAlpha = 1;
}
function mousetrap(c, armed = true) {
  solid(c, 'M-17 0L-13 -7L15 -7L18 0Z', '#dca868', 2.4); fill(c, 'M-17 0L-16 -2L17 -2L18 0Z', '#b5803f');
  if (armed) { line(c, 'M-13 -7Q-13 -19 -2 -19L2 -19', INK, 5); line(c, 'M-13 -7Q-13 -19 -2 -19L2 -19', '#cfd8e6', 2.2); at(c, 8, -10, 0, .55, .55, () => cheeseWedge(c)); }
  else { line(c, 'M-13 -9L14 -9', INK, 5); line(c, 'M-13 -9L14 -9', '#cfd8e6', 2.2); }
}

function balloon(c) {
  solid(c, 'M0 26C-24 12 -26 -28 0 -28C26 -28 24 12 0 26Z', '#ff5c6c'); fill(c, 'M4 24C26 10 24 -26 4 -28C18 -16 16 10 4 24Z', '#d53a50'); fill(c, oval(-9, -13, 4.4, 7.5, .4), '#ffc2c8'); solid(c, 'M-4 31L4 31L0 25Z', '#d53a50', 2);
}

const MOUSE_ART = {
  squeak(c, p, o) { quad(c, p, o, { front: () => at(c, 25, -5, .1, .62, .62, () => cheeseWedge(c)) }); },
  dash(c, p, o) {
    const pant = o.act === 'pant';
    c.save(); if (!pant) c.scale(1.08, .94);
    quad(c, p, o, {
      long: 1.02, coat: () => { fill(c, box(-14, -34, 4, 40), '#fff'); fill(c, box(-8, -34, 4, 40), '#fff'); },
      front: () => {
        const w = Math.sin(wt(o, 14)) * 3;
        limb(c, new Path2D(`M-1 -24Q-12 ${-30 + w} -21 ${-25 - w}`), '#ff5f4c', 4, 2); limb(c, new Path2D(`M-1 -23Q-10 ${-22 - w} -17 ${-17 + w}`), '#d8412f', 4, 2);
        line(c, 'M-2 -24Q8 -31 18 -22', INK, 8.4); line(c, 'M-2 -24Q8 -31 18 -22', '#ff5f4c', 4.4);
        if (pant && !o.loop) for (let i = 0; i < 3; i++) { const q = (o.t * 1.6 + i / 3) % 1; fill(c, oval(8 - q * 16 + i * 5, -34 - q * 12, 2.2 * (1 - q) + .6, 3 * (1 - q) + .8), '#7fd8ff'); }
      }
    });
    c.restore();
  },
  snap(c, p, o) {
    const d = o.act === 'drop';
    upright(c, p, o, {
      under: ({ cy, by }) => { solid(c, box(-29, cy - by - 5, 18, 26, 3), '#c48a4c'); line(c, new Path2D(`M-29 ${cy - by + 3}L-11 ${cy - by + 3}M-29 ${cy - by + 12}L-11 ${cy - by + 12}`), '#94612d', 2.2); at(c, -21, cy - by - 5, -.5, .72, .72, () => mousetrap(c)); },
      torso: ({ cy }) => { line(c, new Path2D(`M-6 ${cy - 20}L-1 ${cy + 20}`), '#94612d', 4.4); },
      brow: true, arms: d ? [[-17, 6], [8, 6]] : undefined, back: d, hold: i => { if (d && !i) at(c, -4, 4, -.4, .8, .8, () => mousetrap(c)); }
    });
  },
  chunk(c, p, o) {
    const w = o.act === 'windup' ? o.k : 0, j = Math.sin(o.phase * TAU * 2) * 1.5;
    c.save(); c.scale(1.12, 1.12);
    upright(c, p, o, {
      belly: 1.25, head: 1.06, lean: .04, stamp: w, arms: w ? [[-12, -14 * w], [14, -14 * w]] : [[-9, 11 + j], [14, 9 - j]], shout: w > .2,
      torso: ({ cy, by, bx }) => { c.save(); fill(c, new Path2D(`M${-bx} ${cy - by * .1}L${bx} ${cy - by * .35}L${bx} ${cy + by * .22}L${-bx} ${cy + by * .42}Z`), '#ff8a5c'); fill(c, new Path2D(`M${-bx} ${cy + by * .06}L${bx} ${cy - by * .16}L${bx} ${cy - by * .02}L${-bx} ${cy + by * .2}Z`), '#fff3d6'); c.restore(); },
      over: ({ cy, by }) => { line(c, new Path2D(`M5 ${cy + by * .56 + j * .4}q4 3 8 0`), p.shade, 2); }
    });
    c.restore();
  },
  boing(c, p, o) {
    const hop = o.act === 'hop', sq = o.act === 'land' ? 1 - o.k : 0;
    c.save(); c.scale(1 + .22 * sq, 1 - .28 * sq); if (hop) { const q = clamp(o.vh / 700, -1, 1); c.scale(1 - .12 * Math.abs(q), 1 + .14 * Math.abs(q)); }
    upright(c, p, { ...o, air: hop }, {
      head: 1.02, earLong: 1.7, foot: 1.75, tail: 46, legs: hop ? 1 : 0, arms: hop ? [[-11, -12], [13, -12]] : undefined,
      torso: ({ cy, by }) => { for (const [x, y] of [[-8, -.5], [-10, .1], [-4, -.15]]) fill(c, oval(x, cy + y * by, 2.2), p.shade); }
    });
    c.restore();
  },
  dig(c, p, o) {
    const dive = o.act === 'dive' ? o.k : 0;
    c.save(); if (dive) { c.translate(0, 14 * dive); c.rotate(.75 * dive); }
    quad(c, p, { ...o, dizzy: o.act === 'rise' && o.k < .7 }, {
      long: 1.04, nose: '#ff8fb0',
      over: () => { const q = Math.sin(o.phase * TAU * 2) * 3 * run01(o); for (const [x, y] of [[11 + q, -4], [19 - q, -5]]) { for (const a of [-.5, 0, .5]) at(c, x + 3, y, a + .25, 1, 1, () => solid(c, 'M2 -1.8L9 0L2 1.8Z', '#fff1e4', 1.3)); solid(c, oval(x, y, 5, 4), '#ff9fae', 2); } },
      front: () => {
        star(c, 29.5, -12.4, 5.6, '#ff8fb0', 1.6, 7);
        solid(c, 'M-3 -26C-3 -41 20 -41 22 -23Z', '#ffcf3f'); fill(c, 'M12 -37C18 -34 21 -29 22 -23L15 -24Z', '#e2a02b'); solid(c, 'M-6 -24.5L27 -21.5L27 -18.5L-6 -21.5Z', '#ffcf3f', 2); solid(c, oval(17, -32, 4.4), '#fff7c9', 2);
      }
    });
    c.restore();
  },
  float(c, p, o) {
    const sw = o.loop ? 0 : Math.sin(o.t * 2.2) * .08;
    if (o.popped) { upright(c, p, { ...o, panic: 1 }, { arms: o.act === 'oops' ? [[-12, -14], [14, -14]] : undefined }); return; }
    c.save(); c.translate(0, -30); c.rotate(sw); c.translate(0, 30);
    line(c, 'M7 -48Q10 -70 6 -86', INK, 2);
    upright(c, p, { ...o, air: 1, run: .2 }, { arms: [[9, -19], [3, -20]], armsFront: false, legs: 1, lean: 0 });
    if (!o.loop) at(c, 6, -112, sw * 1.5, 1 + Math.sin(o.t * 3) * .015, 1, () => balloon(c));
    c.restore();
  },
  sling(c, p, o) {
    const aim = o.act === 'aim', k = o.k;
    upright(c, p, o, {
      back: aim, brow: true, arms: aim ? [[lerp(-6, 13, k), lerp(6, -22, k)], [6, 4]] : undefined,
      hold: i => { if (i) return; c.save(); c.rotate(aim ? lerp(-1.5, .4, k) : -.75); line(c, 'M0 4L0 -17', INK, 6.4); line(c, 'M0 4L0 -17', '#c48a4c', 3); solid(c, oval(0, -20, 5.6, 6.6), '#dca868', 2); if (aim || k > .5) solid(c, oval(0, -22, 5.4, 5), '#ffd24a', 2); c.restore(); },
      onHead: () => { solid(c, 'M-13 -4C-13 -15 8 -17 14 -7Q2 -11 -13 -4Z', '#e8433c', 2.2); solid(c, 'M-12 -5L-23 -10L-20 -1Z', '#c22f35', 2); for (const [x, y] of [[-6, -10], [1, -12], [7, -10]]) fill(c, oval(x, y, 1.3), '#fff'); },
      noEars: false
    });
  },
  ninja(c, p, o) { ninjaBody(c, p, o, ['#35c9b0', '#1f9c8a'], '#ffe58a', 1); },
  tin(c, p, o) {
    const left = o.hp, can = left >= 2;
    quad(c, p, o, {
      noTail: false,
      over: () => {
        if (!can) { solid(c, 'M-21 -17Q-15 -21 -6 -19L-5 -3Q-13 -1 -20 -3Z', '#fff', 2.2); for (const [x, y] of [[-16, -14], [-10, -9], [-17, -7]]) fill(c, oval(x, y, 1.9), '#ff5f6d'); return; }
        const g = new Path2D('M-27 -33Q-30 -18 -27 -3L10 -3Q13 -18 10 -33Z');
        solid(c, g, '#cdd7e3', 2.8);
        clipped(c, g, () => {
          fill(c, box(-20, -40, 24, 44), '#2f8fd0'); fill(c, box(-20, -40, 24, 6 + 6), '#ffd24a'); fill(c, box(-20, -8, 24, 8), '#ffd24a');
          fill(c, 'M-13 -18Q-8 -24 -1 -18Q-8 -12 -13 -18ZM-13 -18L-18 -22L-18 -14Z', '#fff'); fill(c, oval(-4, -18.6, 1), INK);
          line(c, 'M-24 -36L-24 0M7 -36L7 0', '#9fb0c4', 2); fill(c, 'M-30 -8Q-8 -2 14 -8L14 2L-30 2Z', 'rgba(42,26,62,.2)');
          if (left === 2) { fill(c, 'M-12 -40L-6 -30L-10 -25L-3 -20L-2 -40Z', '#cdd7e3'); line(c, 'M-12 -34L-6 -30L-10 -25L-3 -20', '#7d8ea6', 2); }
        });
        solid(c, oval(-28, -18, 3.2, 14.6), '#e6edf5', 2.2);
      },
      front: () => { if (left >= 3) { solid(c, 'M-4 -26C-3 -38 18 -38 21 -22Z', '#cdd7e3'); fill(c, 'M10 -35C17 -32 20 -28 21 -22L13 -23Z', '#9fb0c4'); line(c, 'M-4 -26L21 -22', '#7d8ea6', 2); solid(c, oval(7, -36, 3, 2.4), '#e6edf5', 1.8); } }
    });
  },
  boo(c, p, o) {
    const f = o.loop ? 0 : Math.sin(o.t * 5) * 3, fade = o.phased;
    c.save(); c.translate(0, -8 + f);
    if (fade) c.globalAlpha *= .42;
    const hem = i => -2 + Math.sin(wt(o, 9) + i * 1.8) * 3;
    const b = new Path2D(`M22 -22C20 -42 -14 -46 -21 -24C-24 -14 -30 -8 -36 ${hem(0) - 2}Q-28 ${hem(1) + 3} -22 ${hem(1) - 3}Q-14 ${hem(2) + 6} -8 ${hem(2) - 2}Q0 ${hem(3) + 6} 6 ${hem(3) - 2}Q14 ${hem(4) + 3} 18 -8C21 -12 23 -15 22 -22Z`);
    at(c, 9, -39, .25, 1, 1, () => solid(c, oval(0, 0, 7, 8.4), p.shade)); solid(c, b, p.base);
    clipped(c, b, () => { fill(c, 'M-40 -12Q-6 4 24 -16L24 10L-40 10Z', p.shade); fill(c, oval(-4, -36, 10, 3.6, -.15), '#fff'); });
    at(c, -7, -39, -.3, 1, 1, () => { solid(c, oval(0, 0, 8.4, 9.6), p.base); fill(c, oval(.4, .6, 5.2, 6.2), p.ear); });
    fill(c, oval(2, -24, 4, 5.6), INK); fill(c, oval(14, -24, 3.6, 5.2), INK); fill(c, oval(1, -26, 1.3), '#fff'); fill(c, oval(13, -26, 1.2), '#fff');
    fill(c, oval(9, -14, 3.6, fade ? 2 : 4.6), INK); c.globalAlpha *= .55; fill(c, oval(-5, -17, 3.6, 2.2), '#ff9fc0'); fill(c, oval(19, -17, 2.4, 2), '#ff9fc0');
    c.restore();
  },
  gold(c, p, o) {
    quad(c, p, o, {
      coat: () => { if (o.loop) return; const x = ((o.t * 70) % 110) - 50; c.globalAlpha = .8; fill(c, poly([x, -40], [x + 9, -40], [x - 6, 4], [x - 15, 4]), '#fffbe0'); c.globalAlpha = 1; },
      over: () => { solid(c, 'M-26 -24C-36 -40 -12 -48 -7 -30C-5 -21 -20 -17 -26 -24Z', '#c98a4b'); fill(c, 'M-10 -38C-6 -30 -7 -23 -16 -21C-10 -26 -10 -32 -10 -38Z', '#a56a31'); solid(c, oval(-16, -41, 4.4, 2.8), '#e6b277', 2); at(c, -17, -30, 0, .8, .8, () => treat(c, 0, 0, 6, 0)); },
      front: () => { at(c, 8, -34, .12, .62, .62, () => at(c, 0, 18, 0, 1, 1, () => HATS.tophat(c))); }
    });
  },
  guard(c, p, o) {
    upright(c, p, { ...o, panic: 0 }, {
      brow: true, arms: [[13, 2], [9, 3]], head: .95,
      onHead: () => { solid(c, 'M-14 -5C-14 -21 12 -21 14 -6Q0 -9 -14 -5Z', '#a9b6c8', 2.2); solid(c, 'M-3 -17Q0 -29 -10 -30Q-3 -24 -6 -16Z', '#e8433c', 2); },
      hold: i => { if (i) return; line(c, 'M-20 3L22 -3', INK, 6); line(c, 'M-20 3L22 -3', '#c48a4c', 2.8); line(c, 'M22 -3L34 -9M22 -3L35 -5M22 -3L34 0', INK, 5); line(c, 'M22 -3L34 -9M22 -3L35 -5M22 -3L34 0', '#dfe6ef', 2); },
      over: ({ cy }) => { solid(c, oval(13, cy + 3, 10, 12), '#8f9db3'); fill(c, oval(15, cy + 4.4, 6.4, 8), '#a9b6c8'); solid(c, oval(13, cy + 3, 2.8), '#4a4560', 1.6); }
    });
  },
  decoy(c, p, o) { ninjaBody(c, p, o, ['#8d86ab', '#6d668c'], '#ffffff', 1.02, true); },

  /* ---- bosses ---- */
  cheddar(c, p, o) {
    const w = o.act === 'windup' ? ease(clamp(o.k * 1.25, 0, 1)) : 0, tired = o.act === 'tired', h = Math.sin(wt(o, 9)) * 1.4;
    upright(c, p, { ...o, sees: 1 }, {
      belly: 1.5, head: 1.02, lean: tired ? .22 : .03, nod: tired ? .2 : 0, back: w > 0, shout: tired, pant: tired, brow: !tired,
      arms: w ? [[lerp(-6, 4, w), lerp(8, -34, w)], [lerp(10, 12, w), lerp(8, -32, w)]] : tired ? [[-4, 17 + h], [12, 16 + h]] : undefined,
      torso: ({ cy, by, bx }) => { fill(c, box(-bx * .5, cy - by * .5, bx * 2, by * 2), '#fff7ea'); for (let i = 0; i < 7; i++) fill(c, box(-bx * .5 + i * 7, cy - by * .5, 3.4, by * 2), '#e8433c'); },
      waist: ({ cy, by, bx }) => { line(c, new Path2D(`M${-bx} ${cy - by * .1}Q0 ${cy + by * .16} ${bx} ${cy - by * .1}`), '#fff7ea', 3); },
      onHead: () => at(c, 0, 5, .04, .78, .78, () => HATS.pothelm(c)),
      over: ({ cy, by, hx }) => { if (w > .15) at(c, hx + 6, cy - by * .42 - 58 * w + 6, 0, 1, 1, () => cheeseWheel(c, 12.5, o.t * 3)); }
    });
    if (tired && !o.loop) sweat(c, o.t, 6, -78);
  },
  baroness(c, p, o) {
    const aim = o.act === 'aim', k = o.k, dizzy = o.act === 'dizzy', dive = o.act === 'dive' ? o.k : 0;
    c.save(); if (dive) { c.translate(0, 34 * dive); c.rotate(.5 * dive); }
    upright(c, p, { ...o, dizzy, panic: dizzy ? .4 : 0 }, {
      belly: 1, lean: .05, back: aim, nod: dizzy ? Math.sin(wt(o, 6)) * .25 : 0, nose: '#ff8fb0', brow: !dizzy,
      arms: aim ? [[lerp(-8, 16, k), lerp(8, -24, k)], [10, 4]] : dizzy ? [[-12, 4], [15, 4]] : undefined,
      torso: ({ cy, by, bx }) => { fill(c, box(-bx - 2, cy - by * .15, bx * 2 + 4, by * 2), '#7a3fa0'); fill(c, box(-bx - 2, cy + by * .5, bx * 2 + 4, 5), '#ffd24a'); },
      waist: ({ cy, by, bx }) => { solid(c, new Path2D(`M${-bx + 1} ${cy + by * .3}Q${-bx - 9} ${cy + by + 3} ${-bx - 5} ${cy + by + 5}Q0 ${cy + by + 11} ${bx + 5} ${cy + by + 5}Q${bx + 9} ${cy + by + 3} ${bx - 1} ${cy + by * .3}Q0 ${cy + by * .55} ${-bx + 1} ${cy + by * .3}Z`), '#8d4bb8'); for (let i = -2; i <= 2; i++) line(c, new Path2D(`M${i * 7} ${cy + by * .52}L${i * 9} ${cy + by + 6}`), '#6b3390', 2); },
      hold: i => { for (const a of [-.5, 0, .5]) at(c, 0, 0, (i ? .6 : .9) + a, 1, 1, () => solid(c, 'M2 -2L10 -.6L2 2Z', '#ffe9dc', 1.3)); if (aim && !i) solid(c, oval(4, -7, 9, 8), '#8a5a3a', 2.4); },
      onHead: () => { star(c, 22, 2.4, 6, '#ff8fb0', 1.6, 8); at(c, 0, 5, .05, .7, .7, () => HATS.goggles(c)); },
      over: ({ hy, hx }) => { for (let i = -3; i <= 3; i++) solid(c, oval(hx - 1 + i * 4, hy + 15 - Math.abs(i) * 1.3, 2.4), '#fff', 1.4); }
    });
    c.restore();
    if (dizzy && !o.loop) for (let i = 0; i < 4; i++) { const a = o.t * 4 + i * TAU / 4; star(c, 4 + Math.cos(a) * 20, -84 + Math.sin(a) * 5, 4.4, '#ffd84d', 1.4); }
  },
  shadow(c, p, o) { ninjaBody(c, p, o, ['#f0443f', '#c22f35'], '#ff6a55', 1.02, true); if (o.act === 'tired' && !o.loop) sweat(c, o.t, 8, -66); },
  king(c, p, o) {
    const w = o.act === 'windup' ? o.k : 0, shout = o.act === 'shout' || o.act === 'summon', h = Math.sin(wt(o, 14));
    upright(c, p, o, {
      belly: 1.6, head: 1.05, lean: .02, stamp: w * 1.3, shout, armsFront: true, brow: true, nod: shout ? -.16 + h * .03 : 0,
      under: ({ cy, by, bx }) => {
        const g = Math.sin(wt(o, 6)) * 3, cape = new Path2D(`M4 ${cy - by - 1}Q${-bx - 4} ${cy - by * .6} ${-bx - 11} ${cy + by * .3 + g}Q${-bx - 16} ${cy + by + 6} ${-bx - 22 + g} ${-3}Q${-bx} 3 ${-2} ${-8}Z`);
        solid(c, cape, '#d2323a'); clipped(c, cape, () => { fill(c, new Path2D(`M${-bx - 30} -11L6 -11L6 6L${-bx - 30} 6Z`), '#fff7ea'); for (let i = 0; i < 5; i++) fill(c, oval(-bx - 17 + i * 8, -5, 1.5, 2.6), INK); });
      },
      arms: w ? [[-12, -13 * w], [23, 2]] : shout ? [[-14, -11 + h], [24, -9 - h]] : [[-7, 10], [23, 4]],
      hold: i => { if (!i) return; line(c, 'M0 24L0 -20', INK, 7); line(c, 'M0 24L0 -20', '#ffcb3d', 3.4); at(c, 1, -25, 0, .95, .95, () => cheeseWedge(c)); },
      over: ({ cy, by, bx }) => { const f = new Path2D(`M${-bx * .7} ${cy - by * .8}Q3 ${cy - by * .28} ${bx * .86} ${cy - by * .8}Q3 ${cy - by * .02} ${-bx * .7} ${cy - by * .8}Z`); solid(c, f, '#fff7ea', 2.2); solid(c, oval(3, cy - by * .42, 3.4), '#ffcb3d', 1.8); },
      onHead: () => at(c, 0, 4.5, -.02, .8, .8, () => HATS.crown(c))
    });
  },
  mecha(c, p, o) {
    if (o.pilot) { upright(c, RATS.sling, { ...o, panic: 1, sees: 1 }, { head: .95, arms: [[-8 + Math.sin(wt(o, 22)) * 5, -15], [10 + Math.cos(wt(o, 22)) * 5, -15]], torso: ({ cy, by, bx }) => { fill(c, box(-bx, cy - by, bx * 2, by * 2), '#f2f5fa'); fill(c, box(-bx, cy - 1, bx * 2, 5), '#ff6a55'); }, onHead: () => at(c, 3, 1, 0, .62, .62, () => HATS.spacehelm(c, o.t, 0, 0)) }); return; }
    const run = o.run, ph = o.phase, hov = o.air, hot = o.act === 'hot' || o.act === 'fallen', ch = o.act === 'charge' ? o.k : o.act === 'laser' ? 1 : 0;
    const bob = hov ? Math.sin(wt(o, 7)) * 1.5 : Math.abs(Math.sin(ph * TAU)) * 3 * run;
    c.save(); c.translate(0, -bob); c.rotate(hot ? .1 : .03);
    ratTail(c, -22, -26, 34, o, '#8b9bb3', 4.6);
    const leg = (x, off, far) => {
      let [sx, up] = stride(ph + off, 12 * run, 8 * run); let fx = x + sx, fy = -up + bob; if (hov) { fx = x - 3; fy = 1; }
      limb(c, new Path2D(`M${x} -21L${(x + fx) / 2 + 5} ${-11 + fy * .5}L${fx} ${fy - 4}`), far ? '#6b7b93' : '#8b9bb3', 5.6, 2.2); solid(c, new Path2D(`M${fx - 6} ${fy}L${fx - 4} ${fy - 6}L${fx + 6} ${fy - 6}L${fx + 11} ${fy}Z`), far ? '#6b7b93' : '#c3cede', 2.2);
      if (hov) { const g = .7 + .3 * Math.sin(wt(o, 40) + off * 9); fill(c, new Path2D(`M${fx - 4} ${fy + 1}L${fx + 8} ${fy + 1}L${fx + 2} ${fy + 24 * g}Z`), '#ffb02e'); fill(c, new Path2D(`M${fx - 1} ${fy + 1}L${fx + 5} ${fy + 1}L${fx + 2} ${fy + 14 * g}Z`), '#fff3b0'); }
    };
    leg(8, .5, true);
    solid(c, oval(12, -66, 7, 10, .35), '#8b9bb3'); fill(c, oval(12.5, -65, 4, 6.4, .35), '#b9492f');
    const b = shape('M-25 -40C-26 -60 -10 -66 2 -66C18 -66 27 -54 27 -42C36 -40 36 -30 27 -27C22 -16 10 -14 0 -14C-16 -14 -24 -22 -25 -40Z');
    solid(c, b, p.base, 3);
    clipped(c, b, () => { fill(c, 'M-30 -34Q0 -14 40 -32L40 0L-30 0Z', p.shade); fill(c, oval(-6, -61, 13, 3.4, -.1), p.light); line(c, 'M-26 -36Q2 -20 36 -36', '#74869f', 2); fill(c, box(-12, -31, 14, 9, 2), '#ff6a55'); fill(c, box(-10, -29, 4, 5, 1), '#ffd24a'); fill(c, box(-4, -29, 4, 5, 1), '#ffd24a'); });
    lit(c, b, -25, -66, 34, -14, { hi: .3, lo: .2 });
    leg(-8, 0, false);
    /* cockpit */
    const d = oval(6, -52, 14, 12.5); fill(c, d, '#26364d'); clipped(c, d, () => { at(c, 5, -48, 0, .72, .72, () => { solid(c, oval(-6, -9, 6), '#d9b26c', 2); solid(c, oval(7, -9, 5.4), '#ae8543', 2); solid(c, 'M-11 1C-12 -8 -4 -10 2 -9C9 -9 13 -4 17 1C12 9 -8 10 -11 1Z', '#d9b26c', 2); at(c, 5, -1, 0, 1, 1, () => ratFace(c, p, o, { brow: !hot })); solid(c, oval(16, 1, 2.2), '#ff7f92', 1.6); }); });
    c.globalAlpha = .3; fill(c, d, '#8fe9ff'); c.globalAlpha = 1; line(c, d, INK, 5.6); line(c, d, '#eef4fb', 2.6); line(c, 'M-3 -58Q0 -63 6 -63', '#fff', 2.4);
    solid(c, oval(-13, -68, 8.4, 11, -.3), p.base); fill(c, oval(-12.4, -67, 5, 7.4, -.3), '#ff6a55'); fill(c, oval(-12.4, -67, 2, 3, -.3), '#ffd24a');
    /* nose cannon and rocket pod */
    solid(c, oval(32, -34, 4.4 + ch * 2, 4.2 + ch * 2), ch ? mix('#ff7f92', '#fff3b0', .5 + .5 * Math.sin(wt(o, 40))) : '#ff7f92', 2.2);
    const rk = o.act === 'rockets' ? -.55 * o.k : 0;
    at(c, -16, -44, rk, 1, 1, () => { solid(c, box(-16, -9, 25, 16, 5), '#8b9bb3'); for (const y of [-4.4, 2.6]) { solid(c, oval(-14, y, 3), '#4a4560', 1.4); } fill(c, box(-6, -6, 3, 10), '#ff6a55'); });
    if (hot && !o.loop) for (let i = 0; i < 4; i++) { const q = (o.t * 1.1 + i / 4) % 1; c.globalAlpha = (1 - q) * .75; fill(c, oval(-6 + Math.sin(i * 4 + o.t) * 9 - q * 8, -70 - q * 34, 4 + q * 8), '#e9eff6'); c.globalAlpha = 1; }
    c.restore();
  }
};

function sweat(c, t, x, y) { for (let i = 0; i < 4; i++) { const q = (t * 1.5 + i / 4) % 1, s = i % 2 ? 1 : -1; c.globalAlpha = 1 - q; fill(c, oval(x + s * (8 + q * 14), y - q * 12 + q * q * 18, 2, 2.9), '#7fd8ff'); c.globalAlpha = 1; } }

function ninjaBody(c, p, o, scarf, eye, size, boss) {
  const aim = o.act === 'aim', k = o.k, tired = o.act === 'tired';
  c.save(); c.scale(size, size);
  upright(c, p, o, {
    lean: tired ? .2 : .3, scarf, noMouth: true, big: 1, eye, back: aim, trouser: p.base,
    arms: aim ? [[lerp(-4, 14, k), lerp(6, o.high ? -16 : 0, k)], [8, 4]] : tired ? [[-3, 14], [8, 14]] : [[-16, 2], [-10, 1]],
    torso: ({ cy, by, bx }) => { fill(c, box(-bx, cy - by, bx * 2, by * 2), p.base); fill(c, new Path2D(`M${-bx} ${cy + 3}L${bx} ${cy + 1}L${bx} ${cy + 6}L${-bx} ${cy + 8}Z`), scarf[1]); fill(c, new Path2D(`M${-bx} ${cy + by * .4}L${bx} ${cy + by * .6}L${bx} ${cy + by * 1.2}L${-bx} ${cy + by * 1.2}Z`), p.shade); line(c, new Path2D(`M-2 ${cy - by}L6 ${cy + 2}`), p.shade, 2.4); },
    mask: () => { fill(c, 'M-14 -14L26 -14L26 14L-14 14Z', p.base); fill(c, 'M-4 -7L16 -6L19 3L-5 3Z', p.skin); fill(c, 'M-15 6Q4 13 26 4L26 18L-15 18Z', p.shade); },
    hold: i => { if (aim && !i) at(c, 2, -2, o.t * 9, 1, 1, () => throwingStar(c, 7)); },
    onHead: () => { line(c, 'M12 -2l5 1', INK, 2); if (boss) at(c, 0, 4, .05, .62, .62, () => { const w = Math.sin(wt(o, 12)) * 5; limb(c, new Path2D(`M-20 -13Q-38 ${-20 + w} -52 ${-12 - w}`), scarf[0], 6); line(c, 'M-22 -12Q0 -25 24 -11', INK, 12); line(c, 'M-22 -12Q0 -25 24 -11', scarf[0], 7); solid(c, box(-4, -24, 17, 8, 2), '#cfd8e6', 1.8); }); }
  });
  c.restore();
}
function throwingStar(c, r) { const p = new Path2D(); for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4, q = i % 2 ? r * .4 : r; i ? p.lineTo(Math.cos(a) * q, Math.sin(a) * q) : p.moveTo(Math.cos(a) * q, Math.sin(a) * q); } p.closePath(); solid(c, p, '#dfe6ef', 2.2); fill(c, oval(0, 0, r * .18), INK); }

/* Draws one mouse with its feet at (0,0), facing right. */
function drawMouse(c, o) {
  const p = RATS[o.type] || RATS.squeak;
  (MOUSE_ART[o.type] || MOUSE_ART.squeak)(c, p, o);
}
/* Upright mice are drawn taller, so they are scaled to match the others. */
const MOUSE_SIZE = { snap: .84, chunk: .84, boing: .8, float: .74, sling: .84, ninja: .84, guard: .74, boo: .95, squeak: 1, dash: 1, dig: 1.02, tin: 1.02, gold: 1,
  cheddar: .82, baroness: .82, shadow: .86, decoy: .86, king: .8, mecha: .8 };
