/* ------------------------------------------------------------------
   4. DRAWING BASICS
   Everything on screen is drawn in code, there are no image files.
   Characters and things you can touch get a dark outline, scenery
   doesn't, so the chase always reads clearly.
   ------------------------------------------------------------------ */
const INK = '#2a1a3e';
const PATHS = new Map();
/* A cached shape from an SVG path string. */
function shape(d) {
  let p = PATHS.get(d);
  if (!p) { p = new Path2D(d); PATHS.set(d, p); }
  return p;
}
const oval = (x, y, rx, ry = rx, rot = 0) => { const p = new Path2D(); p.ellipse(x, y, Math.max(.01, rx), Math.max(.01, ry), rot, 0, TAU); return p; };
const addOval = (p, x, y, rx, ry = rx, rot = 0) => { p.moveTo(x + rx * Math.cos(rot), y + rx * Math.sin(rot)); p.ellipse(x, y, rx, ry, rot, 0, TAU); return p; };
function box(x, y, w, h, r = 0) {
  const p = new Path2D(), k = Math.min(r, w / 2, h / 2);
  p.moveTo(x + k, y);
  p.arcTo(x + w, y, x + w, y + h, k); p.arcTo(x + w, y + h, x, y + h, k);
  p.arcTo(x, y + h, x, y, k); p.arcTo(x, y, x + w, y, k);
  p.closePath();
  return p;
}
function poly(...pts) { const p = new Path2D(); pts.forEach((v, i) => (i ? p.lineTo(v[0], v[1]) : p.moveTo(v[0], v[1]))); p.closePath(); return p; }

function fill(c, p, color) { c.fillStyle = color; c.fill(typeof p === 'string' ? shape(p) : p); }
function line(c, p, color, w) { c.strokeStyle = color; c.lineWidth = w; c.stroke(typeof p === 'string' ? shape(p) : p); }
/* Filled shape with a dark outline around it. */
function solid(c, p, color, w = 2.6) {
  const s = typeof p === 'string' ? shape(p) : p;
  c.lineJoin = 'round';
  line(c, s, INK, w * 2);
  fill(c, s, color);
}
/* Several shapes that share one outline, so no lines show where they overlap. */
function merged(c, list, w = 2.6) {
  c.lineJoin = 'round';
  for (const [p] of list) line(c, p, INK, w * 2);
  for (const [p, color] of list) fill(c, p, color);
}
function clipped(c, p, draw) { c.save(); c.clip(typeof p === 'string' ? shape(p) : p); draw(); c.restore(); }
function at(c, x, y, rot, sx, sy, draw) {
  c.save(); c.translate(x, y); if (rot) c.rotate(rot); if (sx !== 1 || sy !== 1) c.scale(sx, sy); draw(); c.restore();
}
/* A limb: a thick rounded stroke with an outline. */
function limb(c, p, color, w, o = 2.6) { c.lineCap = 'round'; c.lineJoin = 'round'; if (o) line(c, p, INK, w + o * 2); line(c, p, color, w); }

function mix(a, b, t) {
  const n = h => [parseInt(h.slice(1, 3), 16), parseInt(h.slice(3, 5), 16), parseInt(h.slice(5, 7), 16)];
  const x = n(a), y = n(b);
  return '#' + x.map((v, i) => Math.round(v + (y[i] - v) * t).toString(16).padStart(2, '0')).join('');
}
function gradient(c, x0, y0, x1, y1, ...stops) {
  const g = c.createLinearGradient(x0, y0, x1, y1);
  stops.forEach((s, i) => (Array.isArray(s) ? g.addColorStop(s[0], s[1]) : g.addColorStop(i / (stops.length - 1), s)));
  return g;
}

/* ---- Chonk letters: a home-made alphabet drawn with fat round
   strokes. The heavier the weight, the fatter the letters, so the
   title and the scales can put on weight along with the cat. ---- */
const GLYPHS = {
  A: [54, 'M0 100L27 0L54 100M11 68L43 68'], B: [48, 'M0 0L0 100L25 100Q48 100 48 75Q48 52 25 50L0 50M25 50Q44 48 44 25Q44 0 24 0L0 0'],
  C: [48, 'M48 20Q42 0 25 0Q0 0 0 50Q0 100 25 100Q42 100 48 80'], D: [50, 'M0 0L0 100L20 100Q50 100 50 50Q50 0 20 0L0 0'],
  E: [42, 'M42 0L0 0L0 100L42 100M0 50L34 50'], F: [42, 'M42 0L0 0L0 100M0 50L34 50'],
  G: [52, 'M49 20Q42 0 26 0Q0 0 0 50Q0 100 27 100Q52 100 52 58L32 58'], H: [48, 'M0 0L0 100M48 0L48 100M0 50L48 50'],
  I: [2, 'M1 0L1 100'], J: [34, 'M34 0L34 70Q34 100 15 100Q3 100 0 84'], K: [46, 'M0 0L0 100M45 0L3 56M17 42L46 100'],
  L: [40, 'M0 0L0 100L40 100'], M: [64, 'M0 100L4 0L32 62L60 0L64 100'], N: [48, 'M0 100L0 0L48 100L48 0'],
  O: [54, 'M27 0Q0 0 0 50Q0 100 27 100Q54 100 54 50Q54 0 27 0'], P: [48, 'M0 100L0 0L25 0Q48 0 48 28Q48 56 25 56L0 56'],
  Q: [54, 'M27 0Q0 0 0 50Q0 100 27 100Q54 100 54 50Q54 0 27 0M36 74L54 104'], R: [48, 'M0 100L0 0L25 0Q47 0 47 27Q47 54 25 54L0 54M24 54L48 100'],
  S: [46, 'M45 17Q40 0 23 0Q1 0 1 24Q1 45 23 50Q46 55 46 76Q46 100 23 100Q5 100 0 83'], T: [50, 'M0 0L50 0M25 0L25 100'],
  U: [48, 'M0 0L0 64Q0 100 24 100Q48 100 48 64L48 0'], V: [52, 'M0 0L26 100L52 0'], W: [72, 'M0 0L15 100L36 34L57 100L72 0'],
  X: [48, 'M0 0L48 100M48 0L0 100'], Y: [50, 'M0 0L25 52L50 0M25 52L25 100'], Z: [46, 'M0 0L46 0L0 100L46 100'],
  0: [48, 'M24 0Q0 0 0 50Q0 100 24 100Q48 100 48 50Q48 0 24 0'], 1: [18, 'M0 18L18 0L18 100'], 2: [46, 'M1 22Q6 0 24 0Q46 0 46 26Q46 46 0 100L46 100'],
  3: [44, 'M1 12Q9 0 22 0Q42 0 42 24Q42 47 18 47Q44 47 44 73Q44 100 22 100Q6 100 0 87'], 4: [50, 'M35 100L35 0L0 68L50 68'],
  5: [44, 'M41 0L5 0L2 45Q11 37 23 37Q44 37 44 68Q44 100 21 100Q6 100 0 88'], 6: [46, 'M39 6Q32 0 25 0Q0 0 0 58Q0 100 23 100Q46 100 46 71Q46 44 24 44Q4 44 0 64'],
  7: [44, 'M0 0L44 0L16 100'], 8: [46, 'M23 47Q3 45 3 23Q3 0 23 0Q43 0 43 23Q43 45 23 47Q0 49 0 74Q0 100 23 100Q46 100 46 74Q46 49 23 47'],
  9: [46, 'M46 36Q42 56 22 56Q0 56 0 29Q0 0 23 0Q46 0 46 42Q46 100 21 100Q14 100 7 94'],
  '!': [2, 'M1 0L1 62M1 98L1 100'], '?': [40, 'M0 20Q5 0 20 0Q40 0 40 24Q40 44 20 54L20 66M20 98L20 100'], '+': [40, 'M0 54L40 54M20 34L20 74'],
  '-': [30, 'M0 54L30 54'], '.': [2, 'M1 98L1 100'], ',': [8, 'M7 96L2 112'], "'": [2, 'M1 0L1 18'], ':': [2, 'M1 34L1 36M1 92L1 94'],
  x: [34, 'M0 44L34 92M34 44L0 92'], k: [32, 'M0 0L0 100M30 42L4 74M14 64L32 100'], g: [32, 'M32 66Q32 42 16 42Q0 42 0 66Q0 90 16 90Q32 90 32 66L32 42L32 108Q32 128 15 128Q4 128 0 119'],
  '/': [34, 'M34 -4L0 104'], '&': [54, 'M54 100L12 28Q4 0 23 0Q42 0 36 24Q32 38 10 50Q0 58 0 74Q0 100 24 100Q46 100 52 56'], '%': [60, 'M52 0L8 100M12 6Q0 6 0 22Q0 38 12 38Q24 38 24 22Q24 6 12 6M48 62Q36 62 36 78Q36 94 48 94Q60 94 60 78Q60 62 48 62']
};
/* Lays a word out. Returns letters with x offsets and the full width, at 100 units tall. */
function setWord(text, weight, gap = 9) {
  let x = weight / 2;
  const out = [];
  for (const ch of String(text)) {
    if (ch === ' ') { x += 34; continue; }
    const g = GLYPHS[ch] || GLYPHS[ch.toUpperCase()] || GLYPHS['-'];
    out.push([shape(g[1]), x, g[1]]);
    x += g[0] + weight + gap;
  }
  return { letters: out, width: Math.max(1, x - weight / 2 - gap) };
}
/* Draws a word centred on x, with its baseline at y. size = letter height. */
function chonk(c, text, x, y, size, color, opt = {}) {
  const weight = opt.weight || 30, edge = opt.edge === undefined ? 13 : opt.edge, k = size / 100;
  const word = setWord(text, weight, opt.gap);
  const left = opt.align === 'left' ? 0 : opt.align === 'right' ? -word.width : -word.width / 2;
  c.save();
  c.translate(x, y); c.scale(k, k); c.translate(left, -100);
  c.lineCap = 'round'; c.lineJoin = 'round';
  const pass = (style, w, dx, dy) => { c.strokeStyle = style; c.lineWidth = w; for (const [p, lx] of word.letters) { c.save(); c.translate(lx + dx, dy); c.stroke(p); c.restore(); } };
  if (edge) { pass(opt.ink || INK, weight + edge * 2, 0, opt.drop === undefined ? 7 : opt.drop); pass(opt.ink || INK, weight + edge * 2, 0, 0); }
  pass(color, weight, 0, 0);
  if (opt.shine !== false) pass(opt.shine || 'rgba(255,255,255,.5)', Math.max(3, weight * .17), -weight * .17, -weight * .2);
  c.restore();
  return word.width * k;
}
/* The same letters as an inline picture for headings outside the canvas. */
function chonkSVG(text, opt = {}) {
  const weight = opt.weight || 30, edge = opt.edge === undefined ? 13 : opt.edge;
  const word = setWord(text, weight, opt.gap), pad = edge + 2, h = 100 + weight + pad * 2 + 8;
  const run = (style, w, dx, dy) => word.letters.map(([, x, d]) => `<path transform="translate(${(x + dx).toFixed(1)} ${dy.toFixed(1)})" d="${d}" stroke="${style}" stroke-width="${w.toFixed(1)}"/>`).join('');
  const label = String(text).replace(/[&<>"]/g, '');
  return `<svg class="chonk" role="img" aria-label="${label}" viewBox="${-pad} ${-weight / 2 - pad} ${(word.width + pad * 2).toFixed(1)} ${h.toFixed(1)}" fill="none" stroke-linecap="round" stroke-linejoin="round">`
    + (edge ? run(opt.ink || INK, weight + edge * 2, 0, 8) + run(opt.ink || INK, weight + edge * 2, 0, 0) : '')
    + run(opt.color || '#fff', weight, 0, 0)
    + (opt.shine === false ? '' : run('rgba(255,255,255,.5)', Math.max(3, weight * .17), -weight * .17, -weight * .2)) + '</svg>';
}
