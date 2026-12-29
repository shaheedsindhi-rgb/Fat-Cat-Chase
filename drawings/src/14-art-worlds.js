/* ------------------------------------------------------------------
   8. PLACES
   Each world is a stack of layers that slide at different speeds.
   Layers are painted once into off-screen canvases and then only
   copied, which keeps the game smooth on phones.
   In a layer, y = 0 is the floor line and up is negative.
   ------------------------------------------------------------------ */
/* Paints something three times so it wraps round the edges of a tile. */
function wrapped(c, w, draw) { for (const dx of [0, -w, w]) { c.save(); c.translate(dx, 0); draw(); c.restore(); } }
const each = (n, f) => { for (let i = 0; i < n; i++) f(i); };
const STARS = (() => { const r = makeRng(77); return Array.from({ length: 90 }, () => [r(), r(), r(), r()]); })();
function twinkle(c, v, n, deep, t) {
  for (let i = 0; i < n; i++) { const [a, b, s, q] = STARS[i]; c.globalAlpha = .3 + .7 * Math.abs(Math.sin(t * (.5 + s) + q * 9)); fill(c, oval(v.left + a * (v.right - v.left), -v.top + b * v.top * deep, .8 + s * s * 1.9), q > .85 ? '#ffe58a' : '#fff'); }
  c.globalAlpha = 1;
}

/* ---------------- kitchen ---------------- */
function cabinet(c, x, w, h, col = ['#14868f', '#0e6a74', '#1a99a1']) {
  fill(c, box(x, -h, w, h), col[0]); fill(c, box(x, -18, w, 18), '#0a4f59');
  const n = Math.max(1, Math.round(w / 95)), dw = w / n;
  each(n, i => {
    const dx = x + i * dw + 6; fill(c, box(dx, -h + 40, dw - 12, h - 66, 5), col[1]); fill(c, box(dx + 3, -h + 40, dw - 15, h - 69, 5), col[2]); fill(c, box(dx + 13, -h + 52, dw - 38, h - 92, 4), col[0]);
    fill(c, oval(dx + (i % 2 ? 10 : dw - 23), -h * .55, 5, 5), '#ffcf55'); fill(c, oval(dx + (i % 2 ? 9 : dw - 24), -h * .55 - 1.4, 2, 1.6), '#fff3c4');
    fill(c, box(dx, -h + 12, dw - 12, 21, 4), col[2]); fill(c, box(dx + dw / 2 - 22, -h + 20, 28, 5, 2.5), '#ffcf55');
  });
}
function counterTop(c, x, w, h) { fill(c, box(x, -h - 14, w, 16, 3), '#f7e2bb'); fill(c, box(x, -h - 2, w, 5), '#d3b482'); fill(c, box(x, -h - 14, w, 4, 2), '#fff4dc'); fill(c, box(x, -h + 3, w, 7), 'rgba(4,50,60,.28)'); }
const KITCHEN_ITEMS = {
  kettle(c) { line(c, 'M-22 -40Q0 -76 22 -40', '#4a4560', 7); fill(c, 'M-30 0C-34 -30 -20 -48 0 -48C20 -48 34 -30 30 0Z', '#f0544c'); fill(c, 'M10 -46C26 -42 34 -26 30 0L14 0C20 -18 18 -36 10 -46Z', '#c43a3f'); fill(c, 'M28 -28L50 -42L50 -34L31 -14Z', '#c43a3f'); fill(c, oval(-12, -30, 5, 9, .3), '#ff9b90'); fill(c, oval(0, -50, 7, 5), '#4a4560'); },
  toaster(c) { fill(c, box(-22, -56, 18, 26, 5), '#e3a55a'); fill(c, box(4, -52, 18, 24, 5), '#e3a55a'); fill(c, box(-36, -40, 72, 40, 11), '#cfd9e6'); fill(c, box(8, -40, 28, 40, 11), '#a5b4c8'); fill(c, box(-28, -34, 22, 5, 2.5), '#fff'); fill(c, box(36, -26, 7, 12, 3), '#4a4560'); },
  bowl(c) { fill(c, oval(-16, -30, 12), '#ff6a55'); fill(c, oval(16, -31, 12), '#ffb13d'); fill(c, oval(0, -38, 13), '#8fce5a'); fill(c, oval(-4, -42, 3.4, 2.4), '#d3f0a8'); fill(c, 'M-38 -26C-34 -4 -20 0 0 0C20 0 34 -4 38 -26Z', '#fff'); fill(c, 'M12 -26C14 -12 10 -4 2 0C22 0 34 -4 38 -26Z', '#cfe0ec'); line(c, 'M-34 -18Q0 -10 34 -18', '#3aa7dd', 4); },
  jar(c, col = '#d98841') { fill(c, box(-15, -44, 30, 44, 7), 'rgba(255,255,255,.75)'); fill(c, box(-12, -30, 24, 27, 5), col); fill(c, box(-17, -51, 34, 10, 4), '#c98f48'); fill(c, box(-10, -40, 5, 30, 2.5), 'rgba(255,255,255,.8)'); },
  catjar(c) { fill(c, 'M-18 -40L-16 -56L-5 -47L5 -47L16 -56L18 -40Z', '#fff3df'); fill(c, box(-24, -46, 48, 46, 16), '#fff3df'); fill(c, box(8, -46, 16, 46, 14), '#e2cba6'); fill(c, oval(-8, -27, 2.6, 3.4), INK); fill(c, oval(8, -27, 2.6, 3.4), INK); line(c, 'M0 -21Q-4 -16 -8 -19M0 -21Q4 -16 8 -19', INK, 1.8); },
  utensils(c) { line(c, 'M-8 -30L-14 -72M2 -30L4 -78M10 -30L18 -68', '#b57a3c', 5); fill(c, oval(-15, -76, 7, 10, -.2), '#c98f48'); fill(c, box(-3, -90, 14, 18, 3), '#4a4560'); fill(c, oval(19, -74, 8, 11, .2), '#dfe6ef'); fill(c, 'M-18 -36L-14 0L14 0L18 -36Z', '#7a62c0'); fill(c, 'M5 -36L4 0L14 0L18 -36Z', '#5d479c'); },
  bread(c) { fill(c, 'M-34 0C-42 -14 -34 -30 -16 -28C-6 -34 8 -34 16 -28C34 -30 42 -14 34 0Z', '#e0a052'); fill(c, 'M16 -28C34 -30 42 -14 34 0L18 0C24 -10 24 -20 16 -28Z', '#b9772f'); line(c, 'M-20 -26L-12 -10M-4 -30L4 -12', '#f6cf94', 4); },
  plant(c, s = 1) { c.save(); c.scale(s, s); each(7, i => { const a = -1.15 + i * .38; at(c, 0, -26, a, 1, 1, () => fill(c, 'M0 0C-9 -14 -8 -32 0 -44C8 -32 9 -14 0 0Z', i % 2 ? '#43a564' : '#5fc27a')); }); fill(c, 'M-17 -28L-12 0L12 0L17 -28Z', '#ff8a5c'); fill(c, 'M5 -28L4 0L12 0L17 -28Z', '#d5653a'); c.restore(); }
};
function paintWindow(c, x, y, w, h, sky, view) {
  fill(c, box(x - 14, y - 14, w + 28, h + 28, 6), '#fff8e6'); const p = box(x, y, w, h, 3); fill(c, p, sky); clipped(c, p, view); fill(c, box(x + w / 2 - 4, y, 8, h), '#fff8e6'); fill(c, box(x, y + h * .46, w, 8), '#fff8e6'); fill(c, box(x - 22, y + h + 10, w + 44, 14, 3), '#ffe9bd'); fill(c, box(x - 22, y + h + 20, w + 44, 5, 2), '#dfb878');
}
const KITCHEN = {
  sky: ['#ffe7ad', '#ffd98c'],
  layers: [
    { p: .14, w: 900, h: 820, q: .55, paint(c, w, h) {
      fill(c, box(0, -h, w, h), gradient(c, 0, -h, 0, 0, '#ffefc4', '#ffdd98'));
      c.globalAlpha = .5; each(30, i => { if (i % 2) fill(c, box(i * 30, -h, 30, h), '#ffe4a8'); }); c.globalAlpha = 1;
      each(60, i => { const x = (i % 15) * 60 + 15 + (Math.floor(i / 15) % 2) * 30, y = -h + 40 + Math.floor(i / 15) * 130; c.globalAlpha = .35; at(c, x, y, -.3, .7, .7, () => fill(c, 'M11 0C7 -8 -3 -8 -7 -2L-13 -7Q-10 0 -13 7L-7 2C-3 8 7 8 11 0Z', '#eab968')); c.globalAlpha = 1; });
      fill(c, box(0, -390, w, 150), '#eaf6f3'); for (let r = 0; r < 3; r++) for (let i = 0; i < 19; i++) { const x = i * 50 - (r % 2 ? 25 : 0); fill(c, box(x + 2, -388 + r * 50, 46, 46, 3), (i * 7 + r * 3) % 9 === 0 ? '#8fd3d6' : '#f8fdfb'); }
      wrapped(c, w, () => {
        paintWindow(c, 90, -640, 220, 200, gradient(c, 0, -640, 0, -440, '#8adcf2', '#e4f7ee'), () => { fill(c, oval(150, -430, 90, 44), '#7cc98f'); fill(c, oval(270, -424, 80, 52), '#5fb67b'); fill(c, oval(170, -590, 26, 12), '#fff'); fill(c, oval(194, -596, 22, 13), '#fff'); });
        for (const s of [0, 1]) fill(c, new Path2D(s ? 'M330 -662L262 -662Q300 -560 330 -420Z' : 'M70 -662L138 -662Q100 -560 70 -420Z'), '#ff7a62');
        fill(c, box(60, -668, 280, 12, 6), '#c98f48');
        fill(c, box(420, -520, 330, 12, 2), '#c98f48'); fill(c, box(420, -510, 330, 5), '#94612d');
        at(c, 460, -520, 0, 1, 1, () => KITCHEN_ITEMS.jar(c, '#e8a24c')); at(c, 505, -520, 0, 1, 1, () => KITCHEN_ITEMS.jar(c, '#ff7a62')); at(c, 552, -520, 0, 1, 1, () => KITCHEN_ITEMS.jar(c, '#8fce5a')); at(c, 625, -520, 0, 1, 1, () => KITCHEN_ITEMS.catjar(c)); at(c, 705, -520, 0, 1, 1, () => KITCHEN_ITEMS.plant(c, 1.1));
        fill(c, oval(585, -660, 46), '#ff7a62'); fill(c, oval(585, -660, 37), '#fff8e6'); line(c, 'M585 -660L585 -684M585 -660L601 -652', INK, 4.4); fill(c, 'M548 -690L552 -716L574 -702Z', '#ff7a62'); fill(c, 'M622 -690L618 -716L596 -702Z', '#ff7a62');
        fill(c, box(790, -590, 90, 8, 4), '#94612d'); for (const [x, k, col] of [[806, .9, '#4a4560'], [836, 1.1, '#f0544c'], [866, .8, '#4a4560']]) { line(c, new Path2D(`M${x} -586L${x} -566`), '#4a4560', 4); fill(c, oval(x, -548, 18 * k), col); fill(c, oval(x - 3, -551, 11 * k), 'rgba(255,255,255,.25)'); }
      });
      c.globalAlpha = .28; fill(c, poly([100, -640], [320, -640], [620, 0], [250, 0]), '#fff8d8'); c.globalAlpha = 1;
    } },
    { p: .46, w: 1180, h: 640, q: .8, paint(c, w) {
      cabinet(c, 0, 300, 262); cabinet(c, 480, 190, 262); cabinet(c, 880, 300, 262);
      /* oven */
      fill(c, box(300, -266, 180, 266), '#eef3f6'); fill(c, box(440, -266, 40, 266), '#d3dde6'); fill(c, box(300, -18, 180, 18), '#0a4f59'); fill(c, box(300, -266, 180, 34), '#4a4560'); each(4, i => { fill(c, oval(326 + i * 30, -249, 9), '#cfd9e6'); fill(c, box(324.5 + i * 30, -257, 3, 9), '#4a4560'); }); fill(c, box(443, -258, 28, 17, 3), '#1d3a2f'); fill(c, box(448, -252, 5, 5), '#7dffb0'); fill(c, box(457, -252, 9, 5), '#7dffb0');
      fill(c, box(318, -212, 144, 12, 6), '#9fb0c4'); fill(c, box(318, -190, 144, 116, 12), '#3a3350'); fill(c, box(328, -180, 124, 96, 8), gradient(c, 0, -180, 0, -84, '#ff9d3d', '#ffd45c')); fill(c, 'M352 -104C352 -140 428 -140 428 -104Z', '#c4702a'); fill(c, box(334, -104, 112, 5, 2), '#7a3f1f'); c.globalAlpha = .4; fill(c, poly([334, -84], [366, -180], [384, -180], [352, -84]), '#fff'); c.globalAlpha = 1; fill(c, box(318, -60, 144, 32, 6), '#d3dde6');
      counterTop(c, -4, 676, 262); counterTop(c, 876, 310, 262);
      /* fridge */
      fill(c, box(670, -566, 206, 560, 16), '#ff8468'); fill(c, box(826, -566, 50, 560, 16), '#dd5f4b'); fill(c, box(670, -376, 206, 6), '#b8473a'); fill(c, box(688, -540, 9, 140, 4.5), '#fff0dc'); fill(c, box(688, -350, 9, 150, 4.5), '#fff0dc'); fill(c, box(684, -10, 30, 12, 3), '#4a4560'); fill(c, box(832, -10, 30, 12, 3), '#4a4560');
      fill(c, box(738, -330, 62, 74, 2), '#fff8e6'); at(c, 769, -282, 0, .62, .62, () => drawHead(c, FUR.marmalade, { fur: 'marmalade', fat: .8, turn: 0, t: 0, mood: 'smug' })); fill(c, oval(769, -328, 5), '#3aa7dd'); fill(c, box(744, -500, 44, 34, 2), '#c7f0d8'); fill(c, oval(766, -498, 4), '#ffcf55'); star(c, 812, -440, 9, '#ffcf55', 0); heart(c, 730, -430, 7); c.globalAlpha = .35; fill(c, box(702, -556, 10, 170, 5), '#fff'); fill(c, box(702, -360, 10, 330, 5), '#fff'); c.globalAlpha = 1;
      const top = -276; at(c, 60, top, 0, 1, 1, () => KITCHEN_ITEMS.catjar(c)); at(c, 130, top, 0, 1, 1, () => KITCHEN_ITEMS.utensils(c)); at(c, 222, top, 0, 1, 1, () => KITCHEN_ITEMS.bread(c)); at(c, 390, top, 0, 1.05, 1.05, () => KITCHEN_ITEMS.kettle(c)); at(c, 560, top, 0, 1.1, 1.1, () => KITCHEN_ITEMS.toaster(c)); at(c, 934, top, 0, 1.15, 1.15, () => KITCHEN_ITEMS.bowl(c)); at(c, 1030, top, 0, 1, 1, () => KITCHEN_ITEMS.jar(c, '#e8a24c')); at(c, 1106, top, 0, 1.25, 1.25, () => KITCHEN_ITEMS.plant(c));
      /* tea towel */
      fill(c, 'M530 -220L590 -220L588 -120L532 -120Z', '#fff8e6'); fill(c, box(531, -146, 57, 7), '#ff7a62'); fill(c, box(531, -134, 57, 4), '#ff7a62');
      fill(c, gradientBox(c, w, 70, 'rgba(6,50,60,0)', 'rgba(6,50,60,.34)'), gradient(c, 0, -70, 0, 0, 'rgba(6,50,60,0)', 'rgba(6,50,60,.34)'));
    } }
  ],
  floor(c, v) { checkerFloor(c, v, '#fff4dd', '#ff8468', '#f2d9ae'); }
};
const gradientBox = (c, w, h) => box(0, -h, w, h);

/* A tiled floor in perspective. v = { cam, left, right, mid, depth, t } */
function checkerFloor(c, v, light, dark, edge) {
  fill(c, box(v.left, 0, v.right - v.left, v.depth), light);
  const T = 92, k = .0034, X = (x, d) => v.mid + (x - v.cam) * (1 + d * k);
  const half = (v.right - v.left) / 2 + T, i0 = Math.floor((v.cam - half) / T), i1 = Math.ceil((v.cam + half) / T);
  const p = new Path2D(); let d = 0, r = 0;
  while (d < v.depth) { const e = d + 20 * Math.pow(1.42, r); for (let i = i0; i <= i1; i++) if ((i + r) & 1) { p.moveTo(X(i * T, d), d); p.lineTo(X((i + 1) * T, d), d); p.lineTo(X((i + 1) * T, e), e); p.lineTo(X(i * T, e), e); p.closePath(); } d = e; r++; if (r > 9) break; }
  fill(c, p, dark);
  fill(c, box(v.left, 0, v.right - v.left, 5), edge);
  fill(c, box(v.left, 0, v.right - v.left, v.depth), gradient(c, 0, 0, 0, v.depth, 'rgba(90,20,40,0)', 'rgba(90,20,50,.34)'));
}

/* ---------------- garden ---------------- */
function tree(c, x, y, s, a, b, d) { fill(c, box(x - 7 * s, y - 60 * s, 14 * s, 60 * s, 3), '#8a5a3c'); for (const [dx, dy, r] of [[-26, -74, 30], [24, -72, 32], [0, -100, 38], [-4, -66, 30]]) fill(c, oval(x + dx * s, y + dy * s, r * s), a); for (const [dx, dy, r] of [[-30, -82, 18], [-4, -112, 24], [18, -84, 18]]) fill(c, oval(x + dx * s, y + dy * s, r * s), b); fill(c, oval(x + 26 * s, y - 60 * s, 18 * s, 14 * s), d); }
function bush(c, x, w, h, a, b, d) { const p = new Path2D(); const n = Math.max(3, Math.round(w / 38)); p.moveTo(x, 4); each(n, i => addOval(p, x + (i + .5) * w / n, -h * .52 - (i % 2 ? h * .16 : 0), w / n * .82, h * .5)); fill(c, p, a); fill(c, box(x + 4, -h * .55, w - 8, h * .56), a); each(n, i => fill(c, oval(x + (i + .4) * w / n, -h * .74 - (i % 2 ? h * .16 : 0), w / n * .42, h * .2), b)); fill(c, box(x, -h * .16, w, h * .17, 4), d); }
function sunflower(c, x, h, s = 1) { line(c, new Path2D(`M${x} 0Q${x - 6} ${-h * .5} ${x} ${-h}`), '#3f9150', 6 * s); fill(c, new Path2D(`M${x - 2} ${-h * .45}q22 -18 34 -2q-14 14 -34 2Z`), '#55ad63'); fill(c, new Path2D(`M${x - 2} ${-h * .62}q-22 -16 -32 0q12 14 32 0Z`), '#55ad63'); at(c, x, -h, 0, s, s, () => { each(12, i => at(c, 0, 0, i * TAU / 12, 1, 1, () => fill(c, oval(0, -22, 6.4, 13), i % 2 ? '#ffc62e' : '#ffdb5c'))); fill(c, oval(0, 0, 15), '#7a4524'); fill(c, oval(-3, -3, 9), '#94592f'); }); }
const GARDEN = {
  sky: ['#6fd0ee', '#c9f1ee', '#fff4c6'],
  extra(c, v) { fill(c, oval(v.left + (v.right - v.left) * .76, -v.top * .8, 62), 'rgba(255,250,214,.55)'); fill(c, oval(v.left + (v.right - v.left) * .76, -v.top * .8, 44), '#fffbe0'); },
  layers: [
    { p: .05, w: 1000, h: 820, q: .5, drift: 9, paint(c, w) { wrapped(c, w, () => { for (const [x, y, s] of [[120, -560, 1.1], [430, -680, .8], [700, -520, 1.3], [920, -640, .9]]) at(c, x, y, 0, s, s, () => { const p = new Path2D(); addOval(p, 0, 0, 62, 20); addOval(p, -24, -14, 28, 22); addOval(p, 12, -22, 34, 28); addOval(p, 40, -8, 26, 18); fill(c, p, '#ffffff'); fill(c, oval(6, 9, 52, 9), '#dff3f4'); }); }); } },
    { p: .18, w: 1000, h: 420, q: .55, paint(c, w) {
      wrapped(c, w, () => { fill(c, new Path2D('M-50 0C60 -250 210 -320 330 -210C430 -320 600 -340 700 -200C800 -300 940 -260 1050 0Z'), '#a5ddc0'); });
      wrapped(c, w, () => { fill(c, new Path2D('M-20 0C100 -190 230 -190 340 -110C480 -230 620 -190 720 -120C820 -190 930 -170 1020 0Z'), '#79c79c'); });
      wrapped(c, w, () => { fill(c, box(560, -248, 74, 74, 2), '#fff3d6'); fill(c, 'M548 -246L597 -296L646 -246Z', '#ff8468'); fill(c, box(586, -214, 20, 40, 2), '#8a5a3c'); fill(c, box(612, -232, 14, 14, 2), '#7fd3ea'); });
      each(9, i => wrapped(c, w, () => tree(c, 60 + i * 113, -70 - (i % 3) * 26, .62 + (i % 2) * .16, '#4fae78', '#70c88f', '#3a9068')));
    } },
    { p: .5, w: 1120, h: 480, q: .8, paint(c, w) {
      wrapped(c, w, () => { tree(c, 180, 0, 2.7, '#3d9a63', '#5cb87c', '#2b7c50'); tree(c, 760, 0, 3.1, '#37935f', '#55b178', '#27754c'); });
      wrapped(c, w, () => { sunflower(c, 372, 250, 1.35); sunflower(c, 452, 292, 1.5); sunflower(c, 540, 236, 1.25); sunflower(c, 1010, 262, 1.35); sunflower(c, 1078, 224, 1.15); });
      /* picket fence */
      fill(c, box(0, -138, w, 13), '#e6eef0'); fill(c, box(0, -66, w, 13), '#e6eef0'); each(28, i => { const x = i * 40 + 5; fill(c, poly([x, 0], [x, -158], [x + 14, -178], [x + 28, -158], [x + 28, 0]), '#fffdf6'); fill(c, poly([x + 20, 0], [x + 20, -170], [x + 28, -158], [x + 28, 0]), '#d9e4e6'); });
      wrapped(c, w, () => { bush(c, -20, 210, 96, '#2f8f57', '#4dab6f', '#1f7044'); bush(c, 300, 240, 78, '#37995f', '#55b577', '#25794b'); bush(c, 640, 190, 104, '#2f8f57', '#4dab6f', '#1f7044'); bush(c, 900, 230, 84, '#37995f', '#55b577', '#25794b'); });
      wrapped(c, w, () => { for (const [x, y, k] of [[40, -70, '#ff8fb1'], [110, -92, '#fff'], [160, -60, '#ff6f61'], [360, -60, '#fff'], [430, -74, '#ffd84d'], [500, -52, '#ff8fb1'], [690, -84, '#ff6f61'], [760, -100, '#fff'], [800, -66, '#ff8fb1'], [950, -70, '#ffd84d'], [1060, -72, '#fff']]) { const p = new Path2D(); each(5, i => addOval(p, x + Math.cos(i * 1.257) * 7, y + Math.sin(i * 1.257) * 7, 5.6)); fill(c, p, k); fill(c, oval(x, y, 4), k === '#ffd84d' ? '#e2902a' : '#ffd84d'); } });
      fill(c, box(0, -60, w, 60), gradient(c, 0, -60, 0, 0, 'rgba(16,60,40,0)', 'rgba(16,60,40,.4)'));
    } }
  ],
  bands: [
    { p: 1, w: 640, y: 0, h: 92, paint(c, w, h, r) { fill(c, box(0, 0, w, h), '#e0a766'); fill(c, box(0, 0, w, 8), '#4dab5f'); each(64, i => fill(c, poly([i * 10 - 2, 10], [i * 10 + 3, -7 - r() * 7], [i * 10 + 9, 10]), i % 3 ? '#5fbf6e' : '#3f9a54')); fill(c, box(0, 60, w, 40), '#cc8f50'); wrapped(c, w, () => each(18, i => { const x = (i * 97) % w, y = 20 + (i * 37) % 56; fill(c, oval(x, y, 5 + i % 4, 2.6 + i % 3), i % 2 ? '#f2c78f' : '#b87a40'); })); } },
    { p: 1.24, w: 600, y: 78, h: 150, paint(c, w, h, r) { fill(c, box(0, 14, w, h), '#57b567'); wrapped(c, w, () => { each(46, i => { const x = i * 13.1; fill(c, poly([x - 5, 20], [x + 1, 2 - r() * 10], [x + 9, 20]), i % 3 ? '#6cc97a' : '#48a45a'); }); each(22, i => { const x = (i * 131) % w, y = 34 + (i * 53) % 100; fill(c, poly([x - 7, y + 8], [x - 2, y - 9], [x + 1, y + 8]), '#6cc97a'); fill(c, poly([x, y + 8], [x + 4, y - 6], [x + 8, y + 8]), '#48a45a'); }); each(8, i => { const x = (i * 173 + 40) % w, y = 46 + (i * 61) % 80; each(5, j => fill(c, oval(x + Math.cos(j * 1.257) * 5, y + Math.sin(j * 1.257) * 4, 4, 3.4), i % 2 ? '#fff' : '#ff9ebd')); fill(c, oval(x, y, 3, 2.6), '#ffd84d'); }); }); } },
    { p: 1.6, w: 560, y: 205, h: 330, paint(c, w, h, r) { fill(c, box(0, 22, w, h), gradient(c, 0, 0, 0, 260, '#3f9f58', '#1f6b45')); wrapped(c, w, () => each(30, i => { const x = i * 18.7; fill(c, poly([x - 9, 30], [x + 2, -4 - r() * 18], [x + 15, 30]), i % 3 ? '#4fb067' : '#37904f'); })); } }
  ],
  live(c, v) { each(3, i => { const x = v.left + ((i * 260 + v.t * 26 - v.cam * .7) % (v.right - v.left + 120) + (v.right - v.left + 120)) % (v.right - v.left + 120) - 60, y = -190 - i * 62 + Math.sin(v.t * 1.7 + i * 2) * 26, f = Math.abs(Math.sin(v.t * 11 + i)); at(c, x, y, .2, 1, 1, () => { const k = ['#ff8fb1', '#ffd84d', '#8fd3ff'][i]; fill(c, oval(-6 * f - 1, -3, 7 * f + 1, 8, -.3), k); fill(c, oval(6 * f + 1, -3, 7 * f + 1, 8, .3), k); fill(c, box(-1.4, -8, 2.8, 14, 1.4), INK); }); }); }
};

/* ---------------- rooftops ---------------- */
function tower(c, x, w, h, wall, lit, dark, r, roof) {
  fill(c, box(x, -h, w, h), wall); if (roof === 1) fill(c, poly([x - 6, -h], [x + w / 2, -h - w * .55], [x + w + 6, -h]), wall); if (roof === 2) { fill(c, box(x + w * .2, -h - 40, w * .5, 26, 4), wall); fill(c, poly([x + w * .16, -h - 38], [x + w * .45, -h - 62], [x + w * .74, -h - 38]), wall); for (const k of [.24, .62]) fill(c, box(x + w * k, -h - 16, 4, 18), wall); } if (roof === 3) line(c, new Path2D(`M${x + w * .6} ${-h}l0 -58m-12 14l24 0m-18 14l12 0`), wall, 3);
  const cols = Math.max(1, Math.floor((w - 14) / 22)), rows = Math.floor((h - 26) / 32); each(cols * rows, i => { const cx = x + 12 + (i % cols) * 22, cy = -h + 18 + Math.floor(i / cols) * 32; fill(c, box(cx, cy, 11, 16, 1.5), r() < .36 ? lit : dark); });
}
const ROOFS = {
  sky: ['#241a57', '#5a2f86', '#b34f8f', '#ff9a76'],
  extra(c, v) {
    twinkle(c, v, 50, .62, v.t);
    const mx = v.left + (v.right - v.left) * .7, my = -v.top * .74; fill(c, oval(mx, my, 112), 'rgba(255,233,190,.1)'); fill(c, oval(mx, my, 88), 'rgba(255,233,190,.14)'); fill(c, oval(mx, my, 64), '#ffeec4'); for (const [x, y, r] of [[-20, -16, 12], [18, 10, 16], [-10, 26, 8], [26, -24, 7]]) fill(c, oval(mx + x, my + y, r), '#f3d79c');
  },
  layers: [
    { p: .1, w: 900, h: 420, q: .55, paint(c, w) { const r = makeRng(5); wrapped(c, w, () => { const q = makeRng(5); let x = 0, i = 0; while (x < w - 40) { const bw = 56 + q() * 60, h = 170 + q() * 190; tower(c, x, bw, h, '#6d3f94', '#ffc98a', '#5f3688', q, i++ % 4); x += bw + 2; } }); fill(c, box(0, -120, w, 120), gradient(c, 0, -120, 0, 0, 'rgba(255,154,118,0)', 'rgba(255,154,118,.55)')); r(); } },
    { p: .28, w: 1000, h: 440, q: .7, paint(c, w) { wrapped(c, w, () => { const q = makeRng(11); let x = 0, i = 1; while (x < w - 50) { const bw = 74 + q() * 80, h = 130 + q() * 200; tower(c, x, bw, h, '#47307a', '#ffd76a', '#3c286a', q, i++ % 4); x += bw + 4 + q() * 26; } }); fill(c, box(0, -110, w, 110), gradient(c, 0, -110, 0, 0, 'rgba(120,60,140,0)', 'rgba(150,70,140,.6)')); } },
    { p: .56, w: 1160, h: 420, q: .85, paint(c, w) {
      wrapped(c, w, () => {
        /* gable with a round window */
        fill(c, poly([20, 0], [20, -120], [160, -262], [300, -120], [300, 0]), '#3a2a68'); fill(c, poly([2, -116], [160, -280], [318, -116], [300, -108], [160, -254], [20, -108]), '#7a4aa8'); fill(c, oval(160, -146, 34), '#251a4a'); fill(c, oval(160, -146, 27), '#ffd76a'); line(c, 'M160 -174L160 -118M132 -146L188 -146', '#251a4a', 5); fill(c, 'M150 -124Q152 -146 160 -146Q168 -146 170 -124Z', '#251a4a'); fill(c, 'M152 -142L153 -152L159 -146ZM168 -142L167 -152L161 -146Z', '#251a4a');
        fill(c, box(214, -266, 34, 80), '#5b3a86'); fill(c, box(208, -274, 46, 12, 2), '#7a4aa8');
        /* washing line */
        line(c, 'M330 -196Q500 -160 664 -196', '#251a4a', 3); fill(c, box(324, -206, 8, 206), '#2c2056'); fill(c, box(662, -206, 8, 206), '#2c2056');
        fill(c, 'M372 -184L430 -176L430 -98L372 -106Z', '#ff7a62'); fill(c, 'M456 -174L470 -174L474 -120L486 -120L490 -174L504 -174L502 -86L482 -86L480 -112L478 -86L458 -86Z', '#5aa5f0'); fill(c, 'M536 -176L588 -182L600 -160L588 -152L588 -108L536 -104L536 -148L526 -152Z', '#ffd76a'); fill(c, 'M616 -186L634 -190L636 -140L650 -130L636 -122L620 -130Z', '#8fe0c4');
        /* water tank */
        for (const x of [742, 800, 852]) fill(c, box(x, -120, 8, 120), '#2c2056'); fill(c, box(726, -236, 150, 122, 8), '#5b3a86'); fill(c, box(836, -236, 40, 122, 8), '#472c70'); fill(c, poly([714, -232], [800, -292], [888, -232]), '#7a4aa8'); line(c, 'M726 -206L876 -206M726 -146L876 -146', '#472c70', 4);
        /* dormer */
        fill(c, box(930, -146, 200, 146), '#3a2a68'); fill(c, poly([916, -140], [1030, -222], [1144, -140]), '#7a4aa8'); fill(c, box(986, -124, 88, 76, 4), '#251a4a'); fill(c, box(992, -118, 36, 64, 2), '#ffd76a'); fill(c, box(1032, -118, 36, 64, 2), '#ffb95c'); each(3, i => { fill(c, oval(1000 + i * 30, -44, 12, 9), '#5fbf8a'); fill(c, oval(1000 + i * 30, -52, 5), ['#ff8fb1', '#fff', '#ff8fb1'][i]); }); fill(c, box(982, -42, 96, 12, 2), '#8a5a3c');
      });
      fill(c, box(0, -60, w, 60), gradient(c, 0, -60, 0, 0, 'rgba(24,14,56,0)', 'rgba(24,14,56,.6)'));
    } }
  ],
  floor(c, v) {
    fill(c, box(v.left, 0, v.right - v.left, v.depth), '#8d3f63');
    /* scalloped tiles, nearer rows bigger and faster */
    let y = 26, r = 0; const cols = [['#a94d6e', '#c9647c'], ['#9a4468', '#ba5974']];
    while (y < v.depth + 30) {
      const s = 1 + r * .16, tw = 58 * s, th = 32 * s, off = v.mid - ((v.cam * (1 + r * .14)) % (tw * 2)) - Math.ceil((v.mid - v.left) / tw / 2) * tw * 2 - tw * 2 + (r % 2 ? tw / 2 : 0);
      const p = new Path2D(), q = new Path2D(); for (let i = 0; i < (v.right - v.left) / tw + 6; i++) { const x = off + i * tw; (i % 2 ? p : q).moveTo(x, y - 4); (i % 2 ? p : q).lineTo(x + tw - 2, y - 4); (i % 2 ? p : q).lineTo(x + tw - 2, y + th * .5); (i % 2 ? p : q).quadraticCurveTo(x + tw * .5, y + th * 1.35, x, y + th * .5); (i % 2 ? p : q).closePath(); }
      fill(c, box(v.left, y - 4, v.right - v.left, th * .75), '#6c2c50'); fill(c, p, cols[r % 2][0]); fill(c, q, cols[r % 2][1]); y += th * .82; r++; if (r > 12) break;
    }
    fill(c, box(v.left, -2, v.right - v.left, 24, 0), '#e58c86'); fill(c, box(v.left, 14, v.right - v.left, 9), '#a84f66'); const p = new Path2D(); const T = 74; for (let i = Math.floor((v.cam - (v.mid - v.left)) / T) - 1; i * T < v.cam + (v.right - v.mid) + T; i++) p.rect(v.mid + i * T - v.cam, -2, 3, 22); fill(c, p, '#a84f66'); fill(c, box(v.left, -2, v.right - v.left, 4), '#ffb8a4');
    fill(c, box(v.left, 0, v.right - v.left, v.depth), gradient(c, 0, 0, 0, v.depth, 'rgba(30,12,60,0)', 'rgba(30,12,60,.62)'));
  }
};

/* ---------------- sewers ---------------- */
function bricks(c, w, h, a, b, d, bw = 62, bh = 26, seed = 3) { const r = makeRng(seed); fill(c, box(0, -h, w, h), d); const n = Math.round(w / bw), W = w / n; for (let j = 0; j * bh < h; j++) for (let i = -1; i <= n; i++) { const x = i * W + (j % 2 ? W / 2 : 0); fill(c, box(x + 1.5, -h + j * bh + 1.5, W - 3, bh - 3, 3), r() < .24 ? b : a); } }
const SEWER = {
  sky: ['#152436', '#1c3a47'],
  layers: [
    { p: .2, w: 992, h: 820, q: .6, paint(c, w, h) {
      bricks(c, w, h, '#24475a', '#2b5468', '#1b3646');
      wrapped(c, w, () => { for (const x of [150, 646]) { fill(c, new Path2D(`M${x - 26} 0L${x - 26} -240C${x - 26} -440 ${x + 226} -440 ${x + 226} -240L${x + 226} 0Z`), '#3b6a78'); fill(c, new Path2D(`M${x} 0L${x} -240C${x} -408 ${x + 200} -408 ${x + 200} -240L${x + 200} 0Z`), '#0c1826'); const g = c.createRadialGradient(x + 100, -150, 10, x + 100, -150, 170); g.addColorStop(0, 'rgba(168,224,95,.5)'); g.addColorStop(1, 'rgba(168,224,95,0)'); clipped(c, new Path2D(`M${x} 0L${x} -240C${x} -408 ${x + 200} -408 ${x + 200} -240L${x + 200} 0Z`), () => { c.fillStyle = g; c.fillRect(x, -420, 200, 420); for (const [ex, ey, s] of [[52, -200, 1], [130, -120, .8]]) for (const k of [-9, 9]) fill(c, oval(x + ex + k * s, ey, 4.4 * s, 5.6 * s), '#ffe14d'); }); each(9, i => { const a = Math.PI + i * Math.PI / 8; fill(c, oval(x + 100 + Math.cos(a) * 114, -250 + Math.sin(a) * 146, 7), '#2b5468'); }); } });
      c.globalAlpha = .16; for (const x of [470, 960]) fill(c, poly([x - 14, -h], [x + 14, -h], [x + 130, 0], [x - 130, 0]), '#dffcff'); c.globalAlpha = 1;
    } },
    { p: .52, w: 1200, h: 700, q: .8, paint(c, w) {
      const pipe = (y, r, a, b, l) => { fill(c, box(0, y - r, w, r * 2), a); fill(c, box(0, y + r * .3, w, r * .7), b); fill(c, box(0, y - r * .7, w, r * .28), l); each(5, i => { const x = i * 240 + 60; fill(c, box(x - 11, y - r - 6, 22, r * 2 + 12, 4), b); fill(c, box(x - 8, y - r - 6, 8, r * 2 + 12, 3), a); }); };
      pipe(-430, 24, '#4f8c8a', '#33666a', '#7fbcb2'); pipe(-372, 13, '#c46a4a', '#93482f', '#e8967a');
      wrapped(c, w, () => {
        for (const [x, y] of [[210, -190], [810, -214]]) { fill(c, oval(x, y, 66), '#33666a'); fill(c, oval(x - 3, y - 3, 58), '#4f8c8a'); fill(c, oval(x, y, 45), '#0c1826'); fill(c, new Path2D(`M${x - 34} ${y + 16}Q${x} ${y + 4} ${x + 34} ${y + 16}L${x + 30} 0L${x - 30} 0Z`), '#8fcf4a'); fill(c, new Path2D(`M${x - 18} ${y + 14}Q${x - 4} ${y + 8} ${x + 4} ${y + 12}L${x + 2} 0L${x - 16} 0Z`), '#c4f06a'); each(6, i => { const a = i * TAU / 6 + .5; fill(c, oval(x + Math.cos(a) * 54, y + Math.sin(a) * 54, 5), '#7fbcb2'); }); }
        for (const x of [500, 1090]) { line(c, new Path2D(`M${x} -346L${x} -300`), '#0c1826', 5); fill(c, new Path2D(`M${x - 26} -286L${x - 14} -306L${x + 14} -306L${x + 26} -286Z`), '#e0a52e'); fill(c, oval(x, -284, 13, 9), '#fff7c9'); c.globalAlpha = .16; fill(c, poly([x - 22, -284], [x + 22, -284], [x + 140, 0], [x - 140, 0]), '#fff7c9'); c.globalAlpha = 1; }
        fill(c, box(388, -640, 9, 640), '#0f2230'); fill(c, box(440, -640, 9, 640), '#0f2230'); each(20, i => fill(c, box(388, -30 - i * 32, 60, 7, 3), '#0f2230'));
        fill(c, box(610, -172, 96, 62, 4), '#e0a52e'); fill(c, box(616, -166, 84, 50, 3), '#ffcf3f'); at(c, 658, -141, 0, 1.6, 1.6, () => cheeseIconFlat(c)); line(c, 'M620 -112L694 -170', '#e8433c', 6);
        for (const [x, s] of [[70, 1], [96, .7], [960, 1.1], [990, .75], [1010, .5]]) { fill(c, box(x - 5 * s, -34 * s, 10 * s, 36 * s, 4), '#dff0d0'); fill(c, new Path2D(`M${x - 22 * s} ${-30 * s}C${x - 22 * s} ${-58 * s} ${x + 22 * s} ${-58 * s} ${x + 22 * s} ${-30 * s}Z`), '#b07cff'); fill(c, oval(x - 7 * s, -41 * s, 4 * s, 3 * s), '#e4d0ff'); fill(c, oval(x + 8 * s, -37 * s, 3 * s, 2.4 * s), '#e4d0ff'); }
        each(12, i => { const x = 30 + i * 100, l = 20 + (i * 37) % 46; fill(c, new Path2D(`M${x - 9} -407Q${x - 6} ${-407 + l * .6} ${x} ${-407 + l}Q${x + 6} ${-407 + l * .6} ${x + 9} -407Z`), '#8fcf4a'); });
      });
      fill(c, box(0, -80, w, 80), gradient(c, 0, -80, 0, 0, 'rgba(8,20,32,0)', 'rgba(8,20,32,.55)'));
    } }
  ],
  floor(c, v) {
    const W = v.right - v.left; fill(c, box(v.left, 0, W, v.depth), gradient(c, 0, 60, 0, v.depth, '#7fc243', '#2c6b4a', '#123440'));
    each(16, i => { const y = 92 + i * i * 1.7 + i * 7, sp = 1 + y * .004, x = v.left + (((i * 197 - v.cam * sp + Math.sin(v.t * .8 + i) * 18) % (W + 260)) + W + 260) % (W + 260) - 130, w = 40 + (i * 31) % 70; c.globalAlpha = .5; fill(c, oval(x, y, w * (1 + y * .003), 2.6 + y * .012), i % 3 ? '#c4f06a' : '#e6ffb0'); c.globalAlpha = 1; });
    const dx = v.left + (((420 - v.cam * 1.35) % (W + 900)) + W + 900) % (W + 900) - 200; at(c, dx, 172 + Math.sin(v.t * 1.6) * 5, Math.sin(v.t * 1.3) * .08, 1.6, 1.6, () => { solid(c, 'M-22 0C-26 -12 -14 -14 -8 -10C-6 -26 14 -26 14 -12C14 -8 12 -6 10 -4C16 -4 20 4 12 8C0 12 -18 10 -22 0Z', '#ffd84d', 2.4); solid(c, 'M13 -14L23 -12L13 -8Z', '#ff8a2e', 2); fill(c, oval(6, -15, 1.8), INK); });
    fill(c, box(v.left, 0, W, 58), '#5c6a8a'); fill(c, box(v.left, 40, W, 24), '#39435f'); const p = new Path2D(), T = 108; for (let i = Math.floor((v.cam - (v.mid - v.left)) / T) - 1; i * T < v.cam + (v.right - v.mid) + T; i++) { const x = v.mid + i * T - v.cam; p.rect(x, 0, 4, 62); } fill(c, p, '#2c3550'); fill(c, box(v.left, -1, W, 6), '#8d9cbd');
    const d = new Path2D(); for (let i = Math.floor((v.cam - (v.mid - v.left)) / 87) - 1; i * 87 < v.cam + (v.right - v.mid) + 87; i++) { const x = v.mid + i * 87 - v.cam, l = 18 + ((i * 53) % 34 + 34) % 34; d.moveTo(x - 13, 38); d.quadraticCurveTo(x - 9, 38 + l * .7, x, 38 + l + 12); d.quadraticCurveTo(x + 9, 38 + l * .7, x + 13, 38); d.closePath(); } fill(c, d, '#8fcf4a'); fill(c, box(v.left, 36, W, 6), '#c4f06a');
    fill(c, box(v.left, 0, W, v.depth), gradient(c, 0, 60, 0, v.depth, 'rgba(6,16,30,0)', 'rgba(6,16,30,.6)'));
  },
  live(c, v) { each(5, i => { const q = (v.t * .55 + i * .23) % 1, x = v.left + (((i * 233 - v.cam * .52) % (v.right - v.left + 80)) + v.right - v.left + 80) % (v.right - v.left + 80) - 40; if (q < .8) fill(c, oval(x, -390 + q * q * 600, 3, 5), '#c4f06a'); }); }
};
function cheeseIconFlat(c) { fill(c, 'M-11 5L10 -7L13 5Z', '#7a3f1f'); fill(c, 'M-9 4L9 -5L11 4Z', '#ffe89a'); }

/* ---------------- cheese moon ---------------- */
function cheeseHill(c, w, pts, a, b, holes) { wrapped(c, w, () => { const p = new Path2D(pts); fill(c, p, a); clipped(c, p, () => { for (const [x, y, r] of holes) { fill(c, oval(x, y, r, r * .8), b); } }); }); }
const MOON = {
  sky: ['#120c33', '#241a5c', '#4a3390'],
  extra(c, v) {
    twinkle(c, v, 90, .9, v.t);
    const x = v.left + (v.right - v.left) * .27, y = -v.top * .76, e = oval(x, y, 66); fill(c, oval(x, y, 78), 'rgba(120,200,255,.14)'); fill(c, e, '#3f9fe0'); clipped(c, e, () => { fill(c, oval(x - 34, y - 22, 34, 24, .4), '#6fcf7a'); fill(c, oval(x + 22, y + 20, 30, 26, -.5), '#6fcf7a'); fill(c, oval(x + 40, y - 34, 18, 12), '#6fcf7a'); fill(c, oval(x - 10, y - 46, 40, 7, .1), '#fff'); fill(c, oval(x + 6, y + 4, 34, 6, -.2), 'rgba(255,255,255,.85)'); fill(c, oval(x + 42, y + 34, 74), 'rgba(18,12,51,.42)'); fill(c, oval(x - 4, y - 4, 52), 'rgba(255,255,255,0)'); });
  },
  layers: [
    { p: .12, w: 960, h: 360, q: .55, paint(c, w) { cheeseHill(c, w, 'M-40 0C40 -230 170 -270 270 -170C380 -310 520 -290 610 -170C720 -280 880 -260 1000 0Z', '#5f4aa8', '#4f3c93', [[120, -150, 24], [210, -80, 16], [420, -200, 28], [520, -110, 18], [780, -170, 26], [860, -80, 16], [640, -60, 20]]); } },
    { p: .34, w: 1060, h: 420, q: .7, paint(c, w) {
      cheeseHill(c, w, 'M-30 0C60 -170 220 -200 340 -110C460 -240 640 -220 740 -110C850 -200 980 -170 1090 0Z', '#8a5fae', '#754b99', [[130, -110, 22], [240, -56, 14], [500, -150, 26], [600, -70, 16], [860, -110, 22], [960, -50, 13], [380, -40, 15]]);
      wrapped(c, w, () => { at(c, 540, -198, .06, 1, 1, () => { fill(c, 'M-40 0L-24 -40L24 -40L40 0Z', '#cfd8e6'); fill(c, box(-34, -176, 68, 140, 10), '#eef3f9'); fill(c, box(10, -176, 24, 140, 10), '#c3cede'); fill(c, box(-34, -150, 68, 46), '#ff6a55'); at(c, 0, -127, 0, 1.6, 1.6, () => fill(c, 'M11 0C7 -8 -3 -8 -7 -2L-13 -7Q-10 0 -13 7L-7 2C-3 8 7 8 11 0Z', '#fff')); fill(c, 'M-34 -174C-30 -226 30 -226 34 -174Z', '#ff6a55'); fill(c, oval(0, -80, 14), '#3a3350'); fill(c, oval(0, -80, 10), '#7fd8ff'); line(c, 'M-34 -30L-60 6M34 -30L60 6', '#8b9bb3', 7); }); });
    } },
    { p: .6, w: 1140, h: 360, q: .85, paint(c, w) {
      cheeseHill(c, w, 'M-30 0C40 -110 170 -150 300 -70C420 -160 560 -150 660 -66C790 -160 960 -130 1170 0Z', '#c98338', '#ad6826', [[120, -80, 20], [220, -40, 13], [440, -100, 22], [540, -46, 14], [820, -92, 22], [930, -46, 14], [340, -26, 11], [1040, -40, 15]]);
      wrapped(c, w, () => {
        line(c, 'M250 -88L250 -236', '#dfe6ef', 6); fill(c, 'M252 -236Q290 -250 330 -232L330 -180Q290 -196 252 -182Z', '#ff6a55'); at(c, 291, -208, 0, 1.4, 1.4, () => { const p = new Path2D('M0 -1C5 -1 8 4 6.4 7.4C5 10 2.6 8.6 0 8.6C-2.6 8.6 -5 10 -6.4 7.4C-8 4 -5 -1 0 -1Z'); addOval(p, -7.6, -2.6, 2.6, 3.5); addOval(p, -2.9, -7, 2.7, 3.7); addOval(p, 2.9, -7, 2.7, 3.7); addOval(p, 7.6, -2.6, 2.6, 3.5); fill(c, p, '#fff'); });
        fill(c, 'M640 -58C640 -150 790 -150 790 -58Z', 'rgba(160,230,255,.5)'); fill(c, 'M664 -58C672 -124 700 -134 716 -136C690 -120 680 -90 682 -58Z', 'rgba(255,255,255,.55)'); at(c, 715, -62, 0, .8, .8, () => KITCHEN_ITEMS.plant(c, 1.1)); fill(c, box(630, -62, 170, 14, 5), '#cfd8e6');
        at(c, 960, -104, -.2, 1, 1, () => { line(c, 'M0 0L0 -50', '#cfd8e6', 7); fill(c, 'M-44 -80C-30 -40 30 -40 44 -80Z', '#eef3f9'); fill(c, 'M8 -52C26 -54 40 -66 44 -80L16 -80Z', '#c3cede'); line(c, 'M0 -70L0 -104', '#cfd8e6', 4); fill(c, oval(0, -106, 6), '#ff6a55'); });
      });
      fill(c, box(0, -60, w, 60), gradient(c, 0, -60, 0, 0, 'rgba(60,20,50,0)', 'rgba(60,20,50,.45)'));
    } }
  ],
  bands: [
    { p: 1, w: 700, y: 0, h: 150, paint(c, w, h) { fill(c, box(0, 0, w, h), '#ffd24a'); fill(c, box(0, 0, w, 7), '#fff0a0'); fill(c, box(0, 78, w, 80), '#f0b032'); wrapped(c, w, () => { for (const [x, y, r] of [[60, 34, 17], [170, 58, 11], [250, 26, 9], [340, 46, 20], [450, 30, 10], [540, 60, 15], [640, 34, 12], [120, 82, 8], [400, 84, 10], [600, 92, 9]]) { fill(c, oval(x, y, r, r * .52), '#d2902a'); fill(c, oval(x + 2, y + 2, r * .78, r * .36), '#b0701a'); } }); } },
    { p: 1.42, w: 620, y: 96, h: 420, paint(c, w, h) { wrapped(c, w, () => fill(c, new Path2D(`M-10 26Q80 2 160 22T330 18T500 24T630 20L630 ${h}L-10 ${h}Z`), '#f0a62e')); fill(c, box(0, 60, w, h), gradient(c, 0, 40, 0, 330, 'rgba(240,166,46,0)', '#8c4a1c')); wrapped(c, w, () => { for (const [x, y, r] of [[80, 84, 34], [250, 130, 24], [400, 74, 20], [540, 140, 40], [150, 210, 46], [360, 230, 36], [600, 260, 30]]) { fill(c, oval(x, y, r, r * .6), '#b0641c'); fill(c, oval(x + 3, y + 4, r * .8, r * .44), '#7f4310'); fill(c, oval(x - r * .3, y - r * .5, r * .4, r * .08, -.2), '#ffd982'); } }); } }
  ],
  live(c, v) { const q = (v.t * .11) % 1; if (q < .22) { const x = v.left + (v.right - v.left) * (1.1 - q * 5), y = -v.top * (.95 - q * 1.2); c.globalAlpha = .9; line(c, new Path2D(`M${x} ${y}L${x + 70} ${y - 32}`), '#fff', 2.6); c.globalAlpha = 1; } }
};
const PLACES = { kitchen: KITCHEN, garden: GARDEN, roofs: ROOFS, sewer: SEWER, moon: MOON };

/* Paints and slides the layers of one world. */
class Backdrop {
  constructor(id, scale) {
    this.id = id; this.scale = scale; this.art = PLACES[id];
    this.layers = this.art.layers.map(l => ({ ...l, img: this.render(l, l.w, l.h, l.h, l.q || 1) }));
    this.bands = (this.art.bands || []).map(b => ({ ...b, img: this.render(b, b.w, b.h, 14, 1) }));
  }
  render(l, w, h, up, q) {
    const s = this.scale * q, cv = document.createElement('canvas');
    cv.width = Math.max(1, Math.round(w * s)); cv.height = Math.max(1, Math.round((l.y === undefined ? h : h + up) * s));
    const c = cv.getContext('2d'); c.scale(cv.width / w, s); c.translate(0, l.y === undefined ? h : up);
    l.paint(c, w, h, makeRng(9));
    return cv;
  }
  /* c is already moved so (0,0) is the floor line at the left edge of the
     view; view = { w, top, depth, zoom, focus } in units; cam = world x shown at focus */
  draw(c, view, cam, t) {
    const art = this.art, v = { left: 0, right: view.w, mid: view.focus, cam, top: view.top, depth: view.depth, t };
    fill(c, box(0, -view.top - 2, view.w, view.top + 4), gradient(c, 0, -view.top, 0, 0, ...art.sky));
    if (art.extra) art.extra(c, v);
    for (const l of this.layers) this.slide(c, l, view, cam * l.p + (l.drift || 0) * t, -l.h, l.h, 1 + (view.zoom - 1) * l.p);
    if (art.live) art.live(c, v);
  }
  drawFloor(c, view, cam, t) {
    const v = { left: 0, right: view.w, mid: view.focus, cam, top: view.top, depth: view.depth, t };
    if (this.art.floor) this.art.floor(c, v);
    for (const b of this.bands) this.slide(c, b, view, cam * b.p, b.y - 14, b.h + 14, 1);
  }
  slide(c, l, view, shift, y, h, zoom) {
    /* the view is drawn zoomed; far layers undo part of it so they feel distant */
    const k = zoom / view.zoom, w = l.w * k;
    let x = view.focus - (((shift * k) % w) + w) % w;
    while (x > 0) x -= w;
    for (; x < view.w; x += w) c.drawImage(l.img, x, y * k, w + .6, h * k);
  }
}
