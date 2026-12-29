/* ------------------------------------------------------------------
   1. SMALL HELPERS
   ------------------------------------------------------------------ */
const TAU = Math.PI * 2;
const clamp = (v, a, b) => (v < a ? a : v > b ? b : v);
const lerp = (a, b, t) => a + (b - a) * t;
const damp = (from, to, rate, dt) => to + (from - to) * Math.exp(-rate * dt);
const ease = t => t * t * (3 - 2 * t);
const easeOut = t => 1 - (1 - t) * (1 - t) * (1 - t);
const easeBack = t => 1 + 2.7 * Math.pow(t - 1, 3) + 1.7 * Math.pow(t - 1, 2);
const wave = (t, speed, phase = 0) => Math.sin(t * speed + phase);
const finite = (v, fallback) => (typeof v === 'number' && isFinite(v) ? v : fallback);

/* Repeatable random numbers, so a level can be replayed exactly in tests. */
function makeRng(seed) {
  let s = (seed >>> 0) || 1;
  const next = () => {
    s = (s + 0x6D2B79F5) >>> 0;
    let t = s;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
  next.range = (a, b) => a + (b - a) * next();
  next.pick = list => list[Math.floor(next() * list.length)];
  next.chance = p => next() < p;
  return next;
}

/* Short numbers, the same way the first clicker showed them: 950, 1.2K, 3.4M. */
function fmt(n) {
  n = Math.floor(finite(n, 0));
  if (n < 1000) return String(n);
  const units = ['K', 'M', 'B', 'T', 'Q'];
  let i = -1;
  while (n >= 1000 && i < units.length - 1) { n /= 1000; i++; }
  const text = n < 10 ? (Math.floor(n * 100) / 100).toFixed(2) : n < 100 ? (Math.floor(n * 10) / 10).toFixed(1) : String(Math.floor(n));
  return text.replace(/(\.\d*?)0+$/, '$1').replace(/\.$/, '') + units[i];
}

function fmtTime(seconds) {
  const m = Math.floor(seconds / 60);
  if (m < 1) return 'less than a minute';
  if (m < 60) return m + ' min';
  const h = Math.floor(m / 60), r = m % 60;
  return h + ' h' + (r ? ' ' + r + ' min' : '');
}
