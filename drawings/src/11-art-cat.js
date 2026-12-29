/* ------------------------------------------------------------------
   5. THE CAT
   drawCat   = running, side on, facing right
   drawCatSit = sitting, facing you (home, shop, owner's reward)
   Both get fatter with o.fat (0 slim, 1 round, 2+ planetary).
   ------------------------------------------------------------------ */
const FUR = {
  marmalade: { base: '#f8993f', shade: '#d8712a', light: '#ffbb6b', belly: '#fff4e2', bellyShade: '#efcfae', sock: '#fff4e2', mark: '#cd5f1f', ear: '#ffb3ad', nose: '#e8607c', eye: '#74d18f', pattern: 'tabby' },
  tuxedo: { base: '#3f3a5c', shade: '#292443', light: '#5e5784', belly: '#ffffff', bellyShade: '#ccd3e6', sock: '#ffffff', mark: '#292443', ear: '#f3a3b5', nose: '#f07f98', eye: '#f6c945', pattern: 'tux' },
  snowball: { base: '#ffffff', shade: '#c9d4e8', light: '#ffffff', belly: '#ffffff', bellyShade: '#dde5f2', sock: '#ffffff', mark: '#dde5f2', ear: '#ffc2cb', nose: '#f58ca3', eye: '#4fb3e8', eye2: '#f2a93b', pattern: 'plain' },
  smoky: { base: '#9ba7bb', shade: '#717d97', light: '#bcc6d6', belly: '#eff2f8', bellyShade: '#ccd3e0', sock: '#eff2f8', mark: '#59647e', ear: '#f0aab8', nose: '#e2758e', eye: '#f0b93a', pattern: 'tabby' },
  calico: { base: '#fffaf2', shade: '#d9cdc6', light: '#ffffff', belly: '#fffaf2', bellyShade: '#e4d9d1', sock: '#fffaf2', mark: '#f08b3a', mark2: '#443c58', ear: '#ffb8b0', nose: '#ea6f87', eye: '#7ccb70', pattern: 'calico' },
  siamese: { base: '#f8ead2', shade: '#d9bd97', light: '#fff8ea', belly: '#fff6e6', bellyShade: '#e3cbaa', sock: '#5f4537', mark: '#5f4537', ear: '#8a6656', nose: '#3d2a22', eye: '#45b4ff', pattern: 'siamese' },
  midnight: { base: '#332e51', shade: '#1f1b38', light: '#544c7c', belly: '#3d375f', bellyShade: '#28234a', sock: '#332e51', mark: '#ffe58a', ear: '#7a5f9c', nose: '#8f78b8', eye: '#ffe14d', pattern: 'moon' },
  strawberry: { base: '#ffb0c4', shade: '#ee829f', light: '#ffd3de', belly: '#fff3f6', bellyShade: '#f7cdd8', sock: '#fff3f6', mark: '#fff0b8', ear: '#ff7f9f', nose: '#d9466d', eye: '#7c57c4', pattern: 'seeds' },
  swamp: { base: '#97c46f', shade: '#6b994a', light: '#bbdf95', belly: '#e2edbf', bellyShade: '#bfd193', sock: '#7dab58', mark: '#4f7a3b', ear: '#d58fb0', nose: '#6d4a8f', eye: '#ffe46b', eye2: '#ff8f6b', pattern: 'patch' },
  robo: { base: '#bac8d9', shade: '#8596ad', light: '#e3ecf5', belly: '#93a5bc', bellyShade: '#7488a1', sock: '#8596ad', mark: '#5a6b84', ear: '#4cc9f0', nose: '#ff5c5c', eye: '#4cf0ff', pattern: 'robo' },
  galaxy: { base: '#4d3199', shade: '#2b1965', light: '#8558d6', belly: '#7d52c8', bellyShade: '#4d3199', sock: '#8558d6', mark: '#ffffff', ear: '#ff8fd0', nose: '#ff8fd0', eye: '#8ff5ff', pattern: 'galaxy' },
  gold: { base: '#ffcb3d', shade: '#da8f27', light: '#fff2ab', belly: '#ffe58f', bellyShade: '#eebb4c', sock: '#ffe58f', mark: '#e2a02b', ear: '#ffe9a8', nose: '#c8442f', eye: '#e2483a', pattern: 'gold' }
};

/* Marks on the coat. Drawn inside the body's outline. */
function coat(c, f, rx, ry, cy, t) {
  const p = f.pattern, top = cy - ry;
  if (p === 'tabby') {
    for (let i = -2; i <= 2; i++) {
      const x = i * rx * .36 - 3, l = ry * (.95 - Math.abs(i) * .1);
      fill(c, new Path2D(`M${x - 5} ${top - 4}Q${x - 7} ${top + l * .5} ${x - 11} ${top + l}Q${x + 2} ${top + l * .55} ${x + 6} ${top - 4}Z`), f.mark);
    }
  } else if (p === 'calico') {
    fill(c, oval(-rx * .55, cy - ry * .5, rx * .5, ry * .62, .3), f.mark);
    fill(c, oval(rx * .28, cy - ry * .85, rx * .42, ry * .5, -.2), f.mark2);
    fill(c, oval(-rx * .1, cy + ry * .2, rx * .16, ry * .2), f.mark);
  } else if (p === 'seeds') {
    for (let r = 0; r < 4; r++) for (let i = -3; i <= 3; i++) {
      const x = i * rx * .32 + (r % 2 ? rx * .16 : 0), y = top + ry * (.25 + r * .4);
      fill(c, oval(x, y, 1.7, 3), f.mark);
    }
  } else if (p === 'patch') {
    fill(c, oval(-rx * .45, cy - ry * .45, rx * .36, ry * .42, .4), f.mark);
    fill(c, oval(rx * .4, cy + ry * .1, rx * .22, ry * .26), f.mark);
    c.lineCap = 'round';
    line(c, new Path2D(`M${-rx * .1} ${top + ry * .2}q6 ${ry * .3} -2 ${ry * .6}`), INK, 2);
    for (let i = 0; i < 4; i++) line(c, new Path2D(`M${-rx * .1 - 4} ${top + ry * (.3 + i * .15)}l9 -1`), INK, 1.8);
  } else if (p === 'robo') {
    line(c, new Path2D(`M${-rx * .25} ${top - 2}Q${-rx * .4} ${cy} ${-rx * .25} ${cy + ry + 6}M${rx * .35} ${top - 2}Q${rx * .5} ${cy} ${rx * .35} ${cy + ry + 6}`), f.mark, 2);
    for (const [x, y] of [[-.42, -.55], [-.42, .1], [.52, -.5], [.52, .1], [.05, -.75]]) { fill(c, oval(x * rx, cy + y * ry, 2.4), f.mark); fill(c, oval(x * rx - .7, cy + y * ry - .7, 1), f.light); }
    fill(c, box(-rx * .14, cy - ry * .4, rx * .36, ry * .3, 3), '#26364d');
    for (let i = 0; i < 3; i++) fill(c, oval(-rx * .14 + 6 + i * rx * .1, cy - ry * .25, 1.9), Math.sin(t * 6 + i * 2) > 0 ? '#5dffb0' : '#2d6b5a');
  } else if (p === 'galaxy') {
    c.globalAlpha = .5;
    fill(c, oval(-rx * .2, cy - ry * .2, rx * .75, ry * .26, -.5), '#ff6fc6');
    fill(c, oval(rx * .3, cy + ry * .3, rx * .5, ry * .2, -.5), '#4fd8ff');
    c.globalAlpha = 1;
    for (let i = 0; i < 14; i++) {
      const x = Math.sin(i * 7.3) * rx * .85, y = cy + Math.cos(i * 4.7) * ry * .8, a = .5 + .5 * Math.sin(t * 3 + i * 1.7);
      fill(c, oval(x, y, .8 + a * 1.3), '#ffffff');
    }
  } else if (p === 'gold') {
    const x = ((t * 46) % (rx * 4)) - rx * 2;
    c.globalAlpha = .75;
    fill(c, poly([x, top - 4], [x + 11, top - 4], [x - 9, cy + ry + 8], [x - 20, cy + ry + 8]), '#fffbe0');
    fill(c, poly([x + 17, top - 4], [x + 21, top - 4], [x + 1, cy + ry + 8], [x - 3, cy + ry + 8]), '#fffbe0');
    c.globalAlpha = 1;
  } else if (p === 'moon') {
    c.globalAlpha = .35;
    fill(c, oval(-rx * .3, top + ry * .32, rx * .5, ry * .13, -.12), f.light);
    c.globalAlpha = 1;
  }
}

/* Light from the top left on a finished shape: brighter above, darker below, a thin
   rim inside the outline. Makes flat colours look round. */
function lit(c, p, x0, y0, x1, y1, o = {}) {
  clipped(c, p, () => {
    fill(c, box(x0 - 20, y0 - 20, x1 - x0 + 40, y1 - y0 + 40), gradient(c, 0, y0, 0, y1, [0, `rgba(255,250,225,${o.hi === undefined ? .26 : o.hi})`], [.45, 'rgba(255,250,225,0)'], [.55, 'rgba(70,20,70,0)'], [1, `rgba(70,20,70,${o.lo === undefined ? .2 : o.lo})`]));
    if (o.rim !== 0) { c.save(); c.translate(o.rx || 1.5, o.ry || 1.9); c.lineJoin = 'round'; c.globalCompositeOperation = 'source-over'; const r = new Path2D(); r.addPath(p); line(c, r, `rgba(255,252,235,${o.rim || .3})`, 2.2); c.restore(); }
  });
}

/* ---- the parts of a head. The game puts them together live, so ears flap,
   eyes follow the mouse and every mood flows into the next. ---- */
const TX = 5;                       // how far the face slides when it looks to the side
function headEar(c, f, side) {      // (0,0) = where it joins the head
  const col = f.pattern === 'siamese' ? f.mark : f.pattern === 'calico' && side < 0 ? f.mark2 : f.pattern === 'calico' ? f.mark : f.base;
  const e = shape('M-10 8C-13 -8 -2 -23 7 -24.5C12.6 -21 14 -4 12 10Z');
  solid(c, e, col); lit(c, e, -12, -24, 14, 10, { hi: .3, lo: .28 });
  const inn = shape('M-4.4 5C-5.6 -6 .8 -15.6 6 -17.6C9.2 -13.6 9.6 -3 8.6 6Z');
  fill(c, inn, f.ear); clipped(c, inn, () => { fill(c, 'M-6 6C-7 -8 0 -18 6 -20L9 -20L3 -6L2 8Z', 'rgba(90,10,60,.22)'); fill(c, 'M9 7Q3 -1 1 -8Q5 -4 9 -6Z', mix(f.belly, f.ear, .25)); });
}
function headPath(ck) {
  const hw = 24 + ck * .3, cw = 27 + ck, cy = -3 - ck * .7;
  return new Path2D(`M${-hw} -7C${-hw} -19 -12 -23.5 0 -23.5C12 -23.5 ${hw} -19 ${hw} -7C${hw} -4 ${cw} ${cy} ${cw} 8C${cw} ${19 + ck * .3} 15 ${22 + ck * .5} 0 ${22 + ck * .5}C-15 ${22 + ck * .5} ${-cw} ${19 + ck * .3} ${-cw} 8C${-cw} ${cy} ${-hw} -4 ${-hw} -7Z`);
}
/* the same, with both cheeks full */
function headPathFull(ck) {
  const hw = 24 + ck * .3, cw = 35 + ck, b = 23 + ck * .5;
  return new Path2D(`M${-hw} -8C${-hw} -19 -12 -23.5 0 -23.5C12 -23.5 ${hw} -19 ${hw} -8C${hw + 9} -9 ${cw} -2 ${cw} 9C${cw} 21 ${cw - 9} ${b + 2} 19 ${b}C13 ${b - 1.5} 7 ${b - 1} 0 ${b - 1}C-7 ${b - 1} -13 ${b - 1.5} -19 ${b}C${-cw + 9} ${b + 2} ${-cw} 21 ${-cw} 9C${-cw} -2 ${-hw - 9} -9 ${-hw} -8Z`);
}
function headFace(c, f, turn, t, ck, full) {
  const tx = TX * turn, face = full ? headPathFull(ck) : headPath(ck), wide = full ? 8 : 0;
  solid(c, face, f.base);
  clipped(c, face, () => {
    fill(c, new Path2D(`M${-34 - ck - wide} 30L${-34 - ck - wide} 6Q-20 19 0 19Q20 19 ${34 + ck + wide} 4L${34 + ck + wide} 34Z`), f.shade);
    fill(c, oval(-6, -17, 15, 5, -.12), f.light);
    const k = ck + wide;
    if (f.pattern === 'tabby') {
      fill(c, `M-3 -26L3 -26L1.4 -12Q0 -10 -1.4 -12Z`, f.mark);
      fill(c, `M-12 -25L-7 -25L-6 -13Q-8 -12 -9 -14Z`, f.mark);
      fill(c, `M12 -25L7 -25L6 -13Q8 -12 9 -14Z`, f.mark);
      for (const s of [-1, 1]) { fill(c, poly([s * (30 + k), 1], [s * (18 + k * .7), 5], [s * (30 + k), 6]), f.mark); fill(c, poly([s * (30 + k), 10], [s * (19 + k * .7), 12], [s * (30 + k), 15]), f.mark); }
    } else if (f.pattern === 'tux') {
      fill(c, new Path2D(`M${tx - 3} -26Q${tx} -8 ${tx - 15} 6Q${tx - 18} 26 ${tx} 26Q${tx + 18} 26 ${tx + 15} 6Q${tx} -8 ${tx + 3} -26Z`), f.belly);
    } else if (f.pattern === 'calico') {
      fill(c, new Path2D(`M${tx + 1} -28Q${tx + 4} 6 ${32 + wide} 10L${36 + wide} -28Z`), f.mark);
      fill(c, new Path2D(`M-34 -28L-9 -28Q-10 -12 -34 -8Z`), f.mark2);
    } else if (f.pattern === 'siamese') {
      fill(c, oval(tx, 6, 17 + ck * .4 + wide * .6, 15), f.mark);
    } else if (f.pattern === 'moon') {
      fill(c, `M3 -20A6 6 0 1 0 3 -10A5 5 0 1 1 3 -20Z`, f.mark);
    } else if (f.pattern === 'seeds') {
      for (const [x, y] of [[-13, -15], [0, -18], [13, -15], [-20, -4], [20, -4], [6, -12], [-7, -11]]) fill(c, oval(x, y, 1.5, 2.6), f.mark);
    } else if (f.pattern === 'patch') {
      fill(c, oval(14, -8, 13, 11, .3), f.mark);
      line(c, 'M-20 -20L-8 -16', INK, 1.8);
      for (let i = 0; i < 3; i++) line(c, new Path2D(`M${-18 + i * 4} ${-22 + i * 1.4}l-1.5 5`), INK, 1.6);
    } else if (f.pattern === 'robo') {
      line(c, 'M-24 -9Q0 -14 24 -9', f.mark, 1.8);
      fill(c, oval(-19, 12, 2), f.mark); fill(c, oval(19, 12, 2), f.mark); fill(c, oval(0, -18, 2.2), f.mark);
    } else if (f.pattern === 'galaxy') {
      c.globalAlpha = .55; fill(c, oval(-4, -10, 24, 6, -.4), '#ff6fc6'); c.globalAlpha = 1;
      for (let i = 0; i < 8; i++) fill(c, oval(Math.sin(i * 5.1) * 22, -4 + Math.cos(i * 3.7) * 17, .7 + .9 * (.5 + .5 * Math.sin(t * 3 + i))), '#fff');
    } else if (f.pattern === 'gold') {
      const x = ((t * 46 + 30) % 150) - 60; c.globalAlpha = .7;
      fill(c, poly([x, -28], [x + 8, -28], [x - 8, 30], [x - 16, 30]), '#fffbe0'); c.globalAlpha = 1;
    }
  });
  lit(c, face, -30 - ck, -24, 30 + ck, 23 + ck * .5, { hi: .22, lo: .22 });
  clipped(c, face, () => {
    if (full) for (const s of [-1, 1]) { fill(c, oval(s * (24 + ck * .8) - 4, 1, 7, 3, -.3 * s), 'rgba(255,255,255,.4)'); c.lineCap = 'round'; line(c, new Path2D(`M${s * (15 + ck * .3)} -1Q${s * (12 + ck * .2)} 9 ${s * (16 + ck * .3)} 18`), 'rgba(70,20,50,.25)', 2); }
    /* muzzle */
    if (f.pattern !== 'siamese' && f.pattern !== 'midnight' && f.pattern !== 'moon') {
      const mz = new Path2D(); addOval(mz, tx - 6.5, 9, 8.6, 7); addOval(mz, tx + 6.5, 9, 8.6, 7); addOval(mz, tx, 15, 7.5, 5.5);
      fill(c, mz, f.belly); clipped(c, mz, () => fill(c, oval(tx, 23, 17, 7), 'rgba(90,40,80,.13)'));
      for (const s of [-1, 1]) for (const [x, y] of [[8, 8.4], [10.6, 11], [7.4, 12]]) fill(c, oval(tx + s * x, y, .62), 'rgba(60,20,50,.38)');
    }
    if (f.pattern !== 'robo') { c.globalAlpha = .4; fill(c, oval(tx * .6 - 19 - ck * .6 - wide * .7, 9, 5, 3.2), '#ff6f7d'); fill(c, oval(tx * .6 + 20 + ck * .6 + wide * .7, 9, 5, 3.2), '#ff6f7d'); c.globalAlpha = 1; }
  });
}
/* whiskers of one side; (0,0) is the middle of the muzzle */
function headWhiskers(c, f, fur, side, ck, w = 0) {
  const dark = ['tuxedo', 'midnight', 'galaxy'].includes(fur), s = side;
  c.lineCap = 'round';
  line(c, new Path2D(`M${s * 15} 8L${s * (34 + ck)} ${4 - s * w}M${s * 15} 10.5L${s * (35.5 + ck)} ${11 + s * w}M${s * 14} 13L${s * (31.5 + ck)} ${18 - s * w}`), dark ? 'rgba(255,255,255,.8)' : 'rgba(42,26,62,.62)', 1.35);
}
/* one eye without its pupil, wide open, 5.6 by 7 */
function headEye(c, col) {
  const e = oval(0, 0, 5.6, 7);
  line(c, e, INK, 3); fill(c, e, col);
  clipped(c, e, () => { fill(c, oval(0, 4.4, 5, 4.6), mix(col, '#ffffff', .45)); fill(c, oval(0, -7.4, 6.4, 4), 'rgba(30,8,60,.3)'); });
}
function headPupil(c, x, y, lx, ly, pr, ry) {
  fill(c, oval(x + lx, y + ly, pr, Math.min(ry - .6, pr * 1.55)), '#1b1029');
  fill(c, oval(x + lx - 1.7, y + ly - 2.7, 1.8), '#fff');
  fill(c, oval(x + lx + 1.6, y + ly + 2.4, .9), 'rgba(255,255,255,.8)');
}
/* the top half of an eye, shut. (0,0) is the top of the eye, it comes down to y = 7 */
function headLid(c, f) {
  const col = f.pattern === 'siamese' ? mix(f.base, f.mark, .5) : f.base, p = shape('M-6.4 7A6.4 7.6 0 0 1 6.4 7Z');
  fill(c, p, mix(col, f.shade, .25)); c.lineCap = 'round'; line(c, 'M-6 7L6 7', INK, 2.2);
}
const MOUTHS = {
  smile: 'M0 6L0 9Q-4 14 -9.5 10M0 9Q4 14 9.5 10', smirk: 'M0 6L0 9Q-4 14 -9.5 10M0 9Q4 14 9.5 10L12.5 8', sad: 'M-7 14Q0 8 7 14',
  wavy: 'M-8 12Q-4 8 0 12Q4 16 8 12', full: 'M0 6L0 8.4M-6 11.4Q-3 8.6 0 8.6Q3 8.6 6 11.4', tight: 'M0 6L0 9M-9 10.4Q-5 12.4 0 9Q5 12.4 9 10.4'
};
/* an open mouth: `open` from 0 to 1. tongue: 0 inside, 1 hanging out to the side */
function headMouthOpen(c, open, tongue = 0) {
  const m = new Path2D(`M-10 8Q0 5 10 8Q11 ${9 + 14 * open} 0 ${10 + 17 * open}Q-11 ${9 + 14 * open} -10 8Z`);
  line(c, m, INK, 3); fill(c, m, gradient(c, 0, 6, 0, 10 + 17 * open, '#4a0f2a', '#8d2747'));
  clipped(c, m, () => {
    fill(c, oval(0, 13 + 13 * open, 7, 6), '#ff7f92'); fill(c, oval(-2, 10 + 13 * open, 2.6, 1.2, -.2), 'rgba(255,255,255,.5)');
    fill(c, poly([-8, 5], [-3.5, 5], [-5.6, 13]), '#fff'); fill(c, poly([8, 5], [3.5, 5], [5.6, 13]), '#fff');
  });
  if (tongue) { const y = 9 + 12 * open, q = shape(`M0 ${y - 3}C1 ${y + 5} 2 ${y + 12} 7 ${y + 12}C12 ${y + 12} 12 ${y + 3} 8 ${y - 4}Z`); solid(c, q, '#ff7f92', 1.6); line(c, new Path2D(`M4.4 ${y}Q5 ${y + 5} 7 ${y + 8}`), '#d9506e', 1.2); }
}
function headNose(c, f) {
  const n = shape('M-4.6 1.6Q0 -.6 4.6 1.6Q3.4 6.2 0 6.6Q-3.4 6.2 -4.6 1.6Z');
  line(c, n, INK, 2); fill(c, n, f.nose); fill(c, oval(-1.4, 2.4, 1.3, .8), 'rgba(255,255,255,.7)');
}

/* A whole head in one go, for pictures that stand still.
   o.turn 0 = facing you, 1 = turned to the right.
   o.mood: calm focus happy wild dizzy sad sleep scared smug */
function drawHead(c, f, o) {
  const tx = TX * o.turn, fat = Math.min(1.4, o.fat), ck = 7 * fat, t = o.t, mood = o.mood || 'calm';
  const back = o.earBack || 0, perk = mood === 'scared' ? -.12 : 0;
  for (const side of [-1, 1]) at(c, side * 13 + tx * .3, -15, side * (.02 + perk) - back * .5 + (side < 0 ? (o.twitch || 0) : 0), side * (side > 0 ? 1 - .1 * o.turn : 1 + .04 * o.turn), 1, () => headEar(c, f, side));
  headFace(c, f, o.turn, t, ck, o.full);
  const w = Math.sin(t * 7) * (o.run || 0) * 1.6;
  c.save(); c.translate(tx * .7, 0); headWhiskers(c, f, o.fur, -1, ck, w); headWhiskers(c, f, o.fur, 1, ck, w); c.restore();

  /* eyes */
  const ex = [-10.5 + tx * .9, 11 + tx * .9], ey = -3.5;
  const lx = clamp(o.lookX || 0, -1, 1) * 1.9, ly = clamp(o.lookY || 0, -1, 1) * 1.9;
  const wide = mood === 'wild' || mood === 'scared' ? 1.22 : mood === 'smug' ? .95 : 1.08;
  const shut = mood === 'happy' || mood === 'sleep' || (o.blink || 0) > .5;
  ex.forEach((x, i) => {
    if (mood === 'dizzy') {
      line(c, new Path2D(`M${x - 4.5} ${ey - 4.5}L${x + 4.5} ${ey + 4.5}M${x + 4.5} ${ey - 4.5}L${x - 4.5} ${ey + 4.5}`), INK, 2.8);
    } else if (shut) {
      line(c, mood === 'sleep' ? new Path2D(`M${x - 5.5} ${ey}Q${x} ${ey + 5} ${x + 5.5} ${ey}`) : new Path2D(`M${x - 5.5} ${ey + 2}Q${x} ${ey - 5} ${x + 5.5} ${ey + 2}`), INK, 2.5);
    } else {
      at(c, x, ey, 0, wide, wide, () => headEye(c, i && f.eye2 ? f.eye2 : f.eye));
      const pr = mood === 'wild' ? 4.6 : mood === 'scared' ? 1.5 : mood === 'focus' ? 3.1 : 3.7;
      clipped(c, oval(x, ey, 5.6 * wide, 7 * wide), () => headPupil(c, x, ey, lx, ly, pr, 7 * wide));
      if (mood === 'smug' || mood === 'sad') at(c, x, ey - 7 * wide, 0, wide, wide, () => headLid(c, f));
    }
  });
  if (mood === 'focus' || mood === 'wild') { line(c, new Path2D(`M${ex[0] - 6} ${ey - 11}L${ex[0] + 4.5} ${ey - 8}M${ex[1] + 6} ${ey - 11}L${ex[1] - 4.5} ${ey - 8}`), INK, 2.6); }
  if (mood === 'sad' || mood === 'scared') { line(c, new Path2D(`M${ex[0] - 5} ${ey - 9}L${ex[0] + 4} ${ey - 12}M${ex[1] + 5} ${ey - 9}L${ex[1] - 4} ${ey - 12}`), INK, 2.3); }

  /* mouth, then nose on top */
  const open = clamp(Math.max(o.chomp || 0, mood === 'wild' ? .55 : mood === 'scared' ? .8 : 0), 0, 1);
  c.save(); c.translate(tx, 0);
  if (open > .06) headMouthOpen(c, open);
  else { c.lineCap = 'round'; line(c, MOUTHS[o.full ? 'full' : mood === 'sad' ? 'sad' : mood === 'dizzy' ? 'wavy' : mood === 'smug' ? 'smirk' : 'smile'], INK, 2.1); }
  headNose(c, f);
  c.restore();

  if (o.face && o.face !== 'none') FACEWEAR[o.face](c, ex, ey, tx, t);
  if (o.hat && o.hat !== 'none') at(c, tx * .5, 0, o.hatTilt || 0, 1, 1, () => HATS[o.hat](c, t, o.sway || 0, ck));
  if (mood === 'dizzy' && o.star !== false) for (let i = 0; i < 3; i++) { const a = t * 4 + i * TAU / 3; star(c, Math.cos(a) * 27, -36 + Math.sin(a) * 7, 5, '#ffd84d'); }
}

function star(c, x, y, r, color, edge = 1.8, points = 5) {
  const p = new Path2D();
  for (let i = 0; i < points * 2; i++) { const a = -Math.PI / 2 + i * Math.PI / points, q = i % 2 ? r * .46 : r; if (i) p.lineTo(x + Math.cos(a) * q, y + Math.sin(a) * q); else p.moveTo(x + Math.cos(a) * q, y + Math.sin(a) * q); }
  p.closePath();
  if (edge) { c.lineJoin = 'round'; line(c, p, INK, edge * 2); }
  fill(c, p, color);
}
function flower(c, x, y, r, petal, heart = '#ffd84d') {
  const p = new Path2D(); for (let i = 0; i < 5; i++) { const a = i * TAU / 5 - .3; addOval(p, x + Math.cos(a) * r * .62, y + Math.sin(a) * r * .62, r * .5); }
  line(c, p, INK, 3); fill(c, p, petal); fill(c, oval(x, y, r * .36), heart);
}

/* ---- hats: drawn in head space, brim around y = -20 ---- */
const HATS = {
  santa(c, t, sway) {
    solid(c, new Path2D(`M17 -20C15 -40 0 -52 -15 -46C-29 -41 ${-36 - sway * 5} -31 ${-37 - sway * 7} ${-22 + sway * 6}C-29 -31 -21 -30 -17 -19Z`), '#e8433c');
    fill(c, `M-14 -44C-26 -40 -32 -32 -34 -27C-28 -33 -21 -33 -16 -26Z`, '#b92c33');
    solid(c, box(-21, -26, 42, 11, 5.5), '#fffdf7');
    solid(c, oval(-38 - sway * 7, -19 + sway * 6, 6.5), '#fffdf7');
  },
  party(c) {
    const p = poly([-13, -19], [13, -19], [3, -54]);
    solid(c, p, '#38c6c0');
    clipped(c, p, () => { fill(c, poly([-14, -26], [14, -34], [14, -40], [-14, -32]), '#ffd84d'); fill(c, poly([-14, -39], [14, -47], [14, -52], [-14, -44]), '#ff6f91'); });
    solid(c, oval(3, -55, 5.5), '#ff6f91');
  },
  bow(c, t, sway) {
    at(c, -15, -25, -.25 + sway * .12, 1, 1, () => {
      solid(c, 'M0 0C-8 -14 -24 -14 -22 -1C-24 11 -9 11 0 0Z', '#ff5c8a'); solid(c, 'M0 0C8 -14 24 -14 22 -1C24 11 9 11 0 0Z', '#ff5c8a');
      fill(c, 'M-4 0C-10 -5 -16 -5 -18 -1C-13 -2 -9 1 -4 0Z', '#d43868'); fill(c, 'M4 0C10 -5 16 -5 18 -1C13 -2 9 1 4 0Z', '#d43868');
      solid(c, oval(0, 0, 5.5), '#ff87a8');
    });
  },
  beanie(c, t) {
    const dome = shape('M-19 -17C-19 -38 19 -38 19 -17Z');
    solid(c, dome, '#ffd84d');
    clipped(c, dome, () => { fill(c, 'M-19 -17C-19 -30 -11 -34 -5 -35L-5 -17Z', '#ff5f4c'); fill(c, 'M19 -17C19 -30 11 -34 5 -35L5 -17Z', '#3bb8d8'); });
    solid(c, box(-21, -20, 42, 6, 3), '#ff5f4c');
    line(c, 'M0 -34L0 -42', INK, 5); line(c, 'M0 -34L0 -42', '#cfd8e6', 2);
    const s = Math.cos(t * 22);
    solid(c, oval(-9 * s, -43, 9 * Math.abs(s) + 1.5, 3), '#7ce08a', 2); solid(c, oval(9 * s, -43, 9 * Math.abs(s) + 1.5, 3), '#7ce08a', 2);
    solid(c, oval(0, -43, 2.6), '#fff', 1.6);
  },
  flowers(c) { [[-19, -15, '#ff8fb1'], [-10.5, -21, '#ffffff'], [0, -24, '#ff6f61'], [10.5, -21, '#ffffff'], [19, -15, '#b58cff']].forEach(([x, y, k]) => flower(c, x, y, 7.6, k)); },
  pirate(c) {
    solid(c, 'M-30 -16C-27 -34 -16 -47 0 -47C16 -47 27 -34 30 -16C16 -26 -16 -26 -30 -16Z', '#332c4c');
    line(c, 'M-25 -22C-22 -34 -13 -42 0 -42C13 -42 22 -34 25 -22', '#f5d67a', 2.2);
    line(c, 'M-7 -34L6 -31', '#fff', 2.4); fill(c, oval(8, -30.6, 3.6, 3), '#fff'); fill(c, poly([-7, -34], [-12, -38], [-12, -31]), '#fff');
    line(c, 'M-3 -37L-2 -30M1 -36.5L2 -29', '#fff', 1.7);
  },
  tophat(c) {
    solid(c, 'M-15 -20L-17 -50Q0 -55 17 -50L15 -20Z', '#3a3357'); fill(c, 'M8 -20L10 -52Q15 -51 17 -50L15 -20Z', '#28223f');
    fill(c, 'M-15.4 -30L15.4 -30L15 -22L-15 -22Z', '#e8433c'); solid(c, oval(0, -19, 25, 5), '#3a3357');
  },
  viking(c) {
    for (const s of [-1, 1]) solid(c, new Path2D(`M${s * 15} -24C${s * 26} -24 ${s * 33} -34 ${s * 30} -46C${s * 38} -36 ${s * 36} -16 ${s * 18} -15Z`), '#fff3d6');
    solid(c, 'M-20 -16C-20 -42 20 -42 20 -16Z', '#a9b6c8'); fill(c, 'M6 -34C15 -31 20 -25 20 -16L8 -16Z', '#8494ab');
    solid(c, box(-22, -21, 44, 7, 3), '#c98f3e'); solid(c, box(-3.5, -37, 7, 22, 2), '#c98f3e');
    for (const x of [-15, -8, 9, 16]) fill(c, oval(x, -17.5, 1.5), '#fff0c0');
  },
  wizard(c, t, sway) {
    const p = new Path2D(`M-19 -19C-14 -34 -9 -50 ${-4 - sway * 4} -60C${-13 - sway * 8} -66 ${-22 - sway * 8} -62 ${-26 - sway * 8} -56C${-20 - sway * 6} -76 2 -74 6 -62C11 -46 15 -32 19 -19Z`);
    solid(c, p, '#5b46b8');
    clipped(c, p, () => { fill(c, poly([8, -62], [30, -10], [10, -10]), '#46349a'); star(c, -2, -44, 5, '#ffe14d', 0); star(c, 7, -30, 3.6, '#ffe14d', 0); star(c, -9, -29, 3, '#ffe14d', 0); });
    solid(c, oval(0, -18.5, 28, 5.5), '#5b46b8'); line(c, 'M-18 -22Q0 -17 18 -22', '#ffe14d', 3.4);
  },
  pothelm(c) {
    limb(c, shape('M18 -30L38 -36'), '#3b3b4f', 5); solid(c, 'M-20 -16L-18 -38Q0 -43 18 -38L20 -16Q0 -11 -20 -16Z', '#93a3b8');
    fill(c, 'M6 -40Q13 -39.6 18 -38L20 -16Q14 -14 8 -13.6Z', '#74859d'); fill(c, 'M-14 -35L-10 -36L-12 -18L-16 -19Z', '#d9e3ee'); line(c, 'M-20 -18Q0 -13 20 -18', '#5f6f87', 2);
  },
  goggles(c) {
    line(c, 'M-25 -10Q0 -25 25 -10', INK, 9); line(c, 'M-25 -10Q0 -25 25 -10', '#7a4a2f', 4.5);
    for (const x of [-9, 9]) { solid(c, oval(x, -19, 9), '#d9a13c'); fill(c, oval(x, -19, 6), '#7fe0e8'); fill(c, oval(x - 2, -21, 2, 1.4), '#fff'); }
  },
  headband(c, t, sway) {
    const w = Math.sin(t * 9) * 4;
    limb(c, new Path2D(`M-22 -12Q-36 ${-16 + w} -47 ${-9 - w}`), '#e8433c', 5); limb(c, new Path2D(`M-22 -11Q-34 ${-6 - w} -43 ${2 + w}`), '#c22f35', 5);
    line(c, 'M-25 -10Q0 -23 25 -10', INK, 11.5); line(c, 'M-25 -10Q0 -23 25 -10', '#e8433c', 6.6); solid(c, box(-8, -21, 16, 8, 2), '#cfd8e6', 1.8);
  },
  crown(c) {
    solid(c, 'M-18 -17L-21 -40L-9 -29L0 -45L9 -29L21 -40L18 -17Q0 -12 -18 -17Z', '#ffcb3d'); fill(c, 'M9 -29L21 -40L18 -17Q14 -15.6 10 -15Z', '#e59f2c');
    line(c, 'M-18 -20Q0 -15 18 -20', '#e59f2c', 2.4);
    for (const [x, y, k] of [[-21, -41, '#ff5f6d'], [0, -46, '#4cc9f0'], [21, -41, '#ff5f6d']]) solid(c, oval(x, y, 3.2), k, 1.8);
    fill(c, oval(0, -23, 3.4), '#ff5f6d');
  },
  spacehelm(c, t, sway, ck) {
    const r = 37 + ck * .5; c.globalAlpha = .28; fill(c, oval(0, -4, r), '#a5eaff'); c.globalAlpha = 1;
    line(c, oval(0, -4, r), INK, 6); line(c, oval(0, -4, r), '#eef4fb', 2.6);
    line(c, new Path2D(`M${-r * .72} -20Q${-r * .55} ${-r * .8} -8 ${-r * .93}`), 'rgba(255,255,255,.95)', 4); fill(c, oval(r * .62, -20, 3, 5, .6), 'rgba(255,255,255,.8)');
    solid(c, box(-22, r - 10, 44, 9, 4), '#eef4fb'); solid(c, oval(r - 1, 2, 5, 8), '#ff5f4c');
  }
};

const FACEWEAR = {
  round(c, ex, ey) { for (const x of ex) { c.globalAlpha = .25; fill(c, oval(x, ey, 9.4), '#fff'); c.globalAlpha = 1; line(c, oval(x, ey, 9.4), INK, 3.2); line(c, oval(x, ey, 9.4), '#c8463a', 1.3); } line(c, new Path2D(`M${ex[0] + 9} ${ey - 1}Q${(ex[0] + ex[1]) / 2} ${ey - 4} ${ex[1] - 9} ${ey - 1}`), INK, 2.6); },
  shades(c, ex, ey) {
    line(c, new Path2D(`M${ex[0] - 12} ${ey - 5}L${ex[1] + 13} ${ey - 5}`), INK, 4);
    for (const x of ex) { const p = new Path2D(`M${x - 11} ${ey - 7}L${x + 10} ${ey - 7}L${x + 8} ${ey + 5}Q${x} ${ey + 9} ${x - 8} ${ey + 5}Z`); solid(c, p, '#2b2540', 1.6); clipped(c, p, () => { c.globalAlpha = .5; fill(c, poly([x - 6, ey - 9], [x, ey - 9], [x - 7, ey + 9], [x - 13, ey + 9]), '#8fd8ff'); c.globalAlpha = 1; }); }
  },
  patch(c, ex, ey) { line(c, new Path2D(`M${ex[1] - 34} ${ey - 13}L${ex[1] + 14} ${ey + 3}`), INK, 3); solid(c, new Path2D(`M${ex[1] - 9} ${ey - 7}Q${ex[1]} ${ey - 11} ${ex[1] + 9} ${ey - 5}Q${ex[1] + 8} ${ey + 9} ${ex[1]} ${ey + 9}Q${ex[1] - 8} ${ey + 8} ${ex[1] - 9} ${ey - 7}Z`), '#332c4c', 1.4); },
  stars(c, ex, ey) { line(c, new Path2D(`M${ex[0]} ${ey}L${ex[1]} ${ey}`), INK, 3); for (const x of ex) { star(c, x, ey, 12.5, '#ff5fa2', 2); c.globalAlpha = .85; star(c, x, ey, 8, '#ffd1e6', 0); c.globalAlpha = 1; fill(c, oval(x, ey, 2.6), '#1b1029'); } },
  monocle(c, ex, ey, tx, t) { const x = ex[1]; line(c, new Path2D(`M${x + 7} ${ey + 6}Q${x + 16} ${ey + 18 + Math.sin(t * 5) * 2} ${x + 9} ${ey + 28}`), '#e0a52e', 1.8); c.globalAlpha = .3; fill(c, oval(x, ey, 10), '#fff'); c.globalAlpha = 1; line(c, oval(x, ey, 10), INK, 5); line(c, oval(x, ey, 10), '#ffcb3d', 2.4); },
  three(c, ex, ey) { const x0 = ex[0] - 12, w = ex[1] - ex[0] + 24; solid(c, box(x0, ey - 9, w, 17, 3), '#fffdf7', 1.8); c.globalAlpha = .92; fill(c, box(ex[0] - 8.5, ey - 6, 16, 11, 2), '#ff4d5e'); fill(c, box(ex[1] - 7.5, ey - 6, 16, 11, 2), '#28c3e8'); c.globalAlpha = 1; for (const x of ex) fill(c, oval(x, ey - .5, 2.6, 3.4), '#1b1029'); }
};

/* Collars and such: drawn in head space just before the head. */
const NECKWEAR = {
  bell(c, t, sway, ck) { band(c, '#e8433c', 5.5, ck); at(c, 0, 24 + ck * .4, sway * .3, 1, 1, () => { solid(c, oval(0, 5, 6.5), '#ffcb3d'); line(c, 'M-5 6L5 6', INK, 1.6); fill(c, oval(0, 8.5, 1.6), INK); fill(c, oval(-2, 2.6, 1.8, 1.2), '#fff6c8'); }); },
  bandana(c, t, sway, ck) { const y = ck * .4; solid(c, new Path2D(`M${-21 - ck * .6} ${12 + y}Q0 ${27 + y} ${21 + ck * .6} ${12 + y}L${3 + sway * 4} ${45 + y}Z`), '#2fa3d8'); for (const [x, dy] of [[-9, 23], [0, 27], [9, 23], [-3, 34], [5, 33]]) fill(c, oval(x, dy + y, 1.9), '#fff'); },
  bowtie(c, t, sway, ck) { band(c, '#332c4c', 4, ck); at(c, 0, 25 + ck * .4, sway * .12, 1, 1, () => { solid(c, 'M0 0L-15 -8Q-17 0 -15 9Z', '#e8433c'); solid(c, 'M0 0L15 -8Q17 0 15 9Z', '#e8433c'); for (const x of [-10, 10]) fill(c, oval(x, 0, 2), '#fff'); solid(c, box(-4, -4.5, 8, 9, 3), '#ff7468'); }); },
  scarf(c, t, sway, ck) {
    const w = Math.sin(t * 8) * 5 * (.4 + Math.abs(sway)), y = ck * .4, l = 26 + 14 * Math.abs(sway);
    limb(c, new Path2D(`M-16 ${18 + y}Q${-26 - l * .3} ${22 + y + w} ${-22 - l} ${17 + y - w}`), '#ffd84d', 9); limb(c, new Path2D(`M-14 ${20 + y}Q${-22 - l * .3} ${30 + y - w} ${-14 - l} ${30 + y + w}`), '#e8433c', 9);
    band(c, '#e8433c', 11, ck); for (const x of [-11, 0, 11]) line(c, new Path2D(`M${x} ${17 + y + (8 - Math.abs(x) * .5)}l0 7`), '#ffd84d', 3.4);
  },
  medal(c, t, sway, ck) { const y = ck * .4; solid(c, new Path2D(`M-13 ${15 + y}L-5 ${18 + y}L2 ${36 + y}L-3 ${39 + y}Z`), '#2f7fd8', 1.8); solid(c, new Path2D(`M13 ${15 + y}L5 ${18 + y}L-2 ${36 + y}L3 ${39 + y}Z`), '#5aa5f0', 1.8); solid(c, oval(0, 43 + y, 9), '#ffcb3d'); star(c, 0, 43 + y, 5.4, '#fff3b8', 0); },
  cape() { }
};
function band(c, color, w, ck) { const p = new Path2D(`M${-20 - ck * .7} ${12 + ck * .3}Q0 ${32 + ck * .5} ${20 + ck * .7} ${12 + ck * .3}`); c.lineCap = 'round'; line(c, p, INK, w + 5); line(c, p, color, w); }


/* The size of things for a given fatness; the renderer uses it too. */
function catShape(fat) {
  const F = Math.min(1, fat), G = Math.max(0, fat - 1);
  const rx = 36 + 17 * F + 9 * G, ry = 20 + 25 * F + 13 * G, leg = 21 - 6 * F;
  return { F, G, rx, ry, leg, cy: -(leg + ry * .92), hx: rx * .78 + 10, hy: -(leg + ry * .92) - ry * .5 - 13 };
}

/* Foot path of one leg over a stride. Returns [x, lift]. */
function stride(p, reach, lift) {
  p = ((p % 1) + 1) % 1;
  if (p < .46) return [lerp(reach, -reach, p / .46), 0];
  const q = (p - .46) / .54;
  return [lerp(-reach, reach, ease(q)), Math.sin(q * Math.PI) * lift];
}

/* A smooth closed line through a ring of points. */
function ring(pts, pull = .5) {
  const p = new Path2D(), n = pts.length, k = pull / 3 * 2; p.moveTo(...pts[0]);
  for (let i = 0; i < n; i++) { const a = pts[(i + n - 1) % n], b = pts[i], d = pts[(i + 1) % n], e = pts[(i + 2) % n]; p.bezierCurveTo(b[0] + (d[0] - a[0]) * k * .5, b[1] + (d[1] - a[1]) * k * .5, d[0] - (e[0] - b[0]) * k * .5, d[1] - (e[1] - b[1]) * k * .5, d[0], d[1]); }
  p.closePath(); return p;
}
/* Side view of the body: a lean hunter when slim, a ball when not. In shares of rx and ry. */
const LEAN = [[.62, -.9], [.04, -.8], [-.5, -.95], [-.9, -.62], [-1.02, .02], [-.86, .62], [-.42, .62], [.12, .8], [.6, 1], [.95, .58], [1.02, -.08], [.9, -.64]];
const BALL = [[.54, -.88], [0, -1.02], [-.53, -.9], [-.88, -.52], [-1.03, .06], [-.9, .64], [-.48, .99], [.05, 1.12], [.56, 1], [.93, .62], [1.04, .02], [.88, -.52]];
function sidePath(F, rx, ry, cy, jx = 0, jy = 0) {
  const q = F * F * (3 - 2 * F);
  return ring(LEAN.map(([x, y], i) => { const X = lerp(x, BALL[i][0], q), Y = lerp(y, BALL[i][1], q), low = Math.max(0, Y); return [X * rx + jx * low, cy + Y * ry + jy * low]; }), .52);
}
/* The barrel of the running cat, without legs, tail or head. */
function paintBody(c, f, s, jx, jy, t) {
  const { F, G, rx, ry, cy } = s, body = sidePath(F, rx, ry, cy, jx, jy);
  solid(c, body, f.base);
  clipped(c, body, () => {
    fill(c, new Path2D(`M${-rx * 1.2} ${cy + ry * .1}Q${-rx * .7} ${cy + ry * .62} ${jx} ${cy + ry * .66 + jy}Q${rx * .8} ${cy + ry * .62} ${rx * 1.2} ${cy + ry * .1}L${rx * 1.2} ${cy + ry * 2}L${-rx * 1.2} ${cy + ry * 2}Z`), f.shade);
    fill(c, oval(-rx * .12, cy - ry * .7, rx * .62, ry * .17, -.04), f.light);
    coat(c, f, rx, ry, cy, t);
    if (f.pattern !== 'midnight' && f.pattern !== 'moon') {
      const bx = rx * .2 + jx, by = cy + ry * .78 + jy * 1.3;
      fill(c, oval(bx - 1, by + 1, rx * .76, ry * .5), f.bellyShade); fill(c, oval(bx + 2, by - 1, rx * .72, ry * .45), f.belly);
      if (f.pattern === 'tux') fill(c, oval(rx * .86, cy - ry * .05, rx * .34, ry * .7, .3), f.belly);
      if (F > .5) line(c, new Path2D(`M${bx - 7} ${by - ry * .1}q7 5 14 0`), f.bellyShade, 2.4);
    }
  });
  lit(c, body, -rx, cy - ry, rx, cy + ry * 1.1, { hi: .3, lo: .19 });
}

/* A limb that is thick at one end and thin at the other. */
function tube(c, pts, r0, mid, r1, color, grow = 0) {
  const n = pts.length, L = [], R = [];
  const rad = q => (q < .5 ? lerp(r0, mid, q * 2) : lerp(mid, r1, q * 2 - 1)) + grow;
  for (let i = 0; i < n; i++) { const a = pts[Math.max(0, i - 1)], b = pts[Math.min(n - 1, i + 1)], dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy) || 1, r = rad(i / (n - 1)); L.push([pts[i][0] + dy / l * r, pts[i][1] - dx / l * r]); R.push([pts[i][0] - dy / l * r, pts[i][1] + dx / l * r]); }
  fill(c, poly(...L, ...R.reverse()), color); fill(c, oval(pts[0][0], pts[0][1], r0 + grow), color); fill(c, oval(pts[n - 1][0], pts[n - 1][1], r1 + grow), color);
}
function overCurve(a, b, d, n = 8) { const k = [b[0] * 2 - (a[0] + d[0]) / 2, b[1] * 2 - (a[1] + d[1]) / 2], out = []; for (let i = 0; i <= n; i++) { const q = i / n, u = 1 - q; out.push([u * u * a[0] + 2 * u * q * k[0] + q * q * d[0], u * u * a[1] + 2 * u * q * k[1] + q * q * d[1]]); } return out; }
const sstep = (a, b, x) => { x = clamp((x - a) / (b - a), 0, 1); return x * x * (3 - 2 * x); };
/* path of a paw over one stride: how far forward, how high, how it is turned */
function pawPath(p, down, reach, lift) {
  p = ((p % 1) + 1) % 1;
  if (p < down) { const q = p / down; return [lerp(reach, -reach, q), 0, sstep(.72, 1, q) * .7]; }
  const q = (p - down) / (1 - down); return [lerp(-reach, reach, ease(q)), Math.sin(Math.pow(q, .85) * Math.PI) * lift, lerp(.9, -.5, sstep(.1, .9, q)) * Math.sin(Math.min(1, q * 1.6 + .35) * Math.PI / 2)];
}

/* The running cat. The game itself puts its cat together live (cat_art.gd); this is
   the same movement for the kittens and for pictures. */
function drawCat(c, o) {
  const f = FUR[o.fur] || FUR.marmalade, s = catShape(o.fat), t = o.t, { F, rx, ry, cy } = s, run = o.run, ph = o.phase, air = o.air || 0, rise = o.rise || 0;
  const gallop = sstep(.35, .8, run), ground = 1 - air, gather = Math.cos(TAU * (ph - .45)) * gallop * ground, hop = (.5 + .5 * Math.cos(2 * TAU * (ph - .95))) * run * ground;
  let arch = 7.5 * gather * (1 - .45 * F), long = 1 - .085 * gather;
  const tilt = (o.tilt || 0) - .115 * gallop * ground * Math.cos(TAU * (ph - .8)) * (1 - .3 * F) + .05 * run * (1 - gallop) * ground * Math.sin(ph * TAU), up = hop * lerp(2.4, 6.5, gallop) * (1 - .15 * F), cs = Math.cos(tilt), sn = Math.sin(tilt);
  if (air) { const mid = 1 - Math.min(1, Math.abs(rise) * 1.7); arch = lerp(arch, 8.5 * mid - 3 * (1 - mid), air); long = lerp(long, mid > .5 ? .94 : 1.07, air); }
  const spot = (u, v) => { const x = u * rx * long, y = v * ry / long + arch * (u * u - .36); return [x * cs - y * sn, cy - up + x * sn + y * cs]; };
  c.save(); c.scale(o.sx || 1, o.sy || 1);
  /* tail */
  let a = Math.PI + lerp(1, .36, run) + (o.tail || 0) + tilt - .22 * gather - .5 * air * rise, at0 = spot(-.93, -.3); const tail = [spot(-.72, -.2), at0], r = 5.2;
  for (let i = 0; i < 9; i++) { a += lerp(.14, .02, clamp(run * 2.5, 0, 1)) + Math.sin(t * lerp(2.4, 13, run) - i * .62) * lerp(.1, .17, run); at0 = [at0[0] + Math.cos(a) * (5.8 + F), at0[1] + Math.sin(a) * (5.8 + F)]; tail.push(at0); }
  tube(c, tail, r, r, r * .94, INK, 2.6); tube(c, tail, r, r, r * .94, f.pattern === 'siamese' ? f.mark : f.base);
  const end = tail.slice(-3);
  if (f.pattern === 'tabby') { for (const i of [3, 6]) tube(c, tail.slice(i, i + 2), r, r, r, f.mark); tube(c, end, r, r, r * .94, f.belly); } else if (f.pattern === 'tux') tube(c, end, r, r, r * .94, f.belly); else if (f.pattern === 'calico') tube(c, end, r, r, r * .94, f.mark2);
  /* legs */
  const reach = lerp(9, 25, run) * (1 - .28 * F), down = lerp(.5, .36, gallop), lift = lerp(4, 14, run) * (1 - .2 * F), w = 6 + 1.6 * F, stand = Math.abs(cy) * 1.02;
  const hips = [spot(-.55, .34), spot(-.5, .36), spot(.62, .42), spot(.6, .42)], lands = [lerp(0, .5, gallop), lerp(.5, .57, gallop), lerp(.5, 1, gallop), lerp(0, .11, gallop)];
  const leg = (i, far) => {
    const front = i > 1, home = (front ? .56 : -.52) * rx + (front ? 5 : 1) * run; let ft = pawPath(ph - lands[i], down, reach, lift); if (run < .04) ft = [0, 0, 0]; ft[0] += home;
    if (air) { const u = Math.max(0, rise), d = Math.max(0, -rise), m = 1 - u - d, to = front ? [home + 15 * u + 7 * m + 19 * d, 17 * u + 15 * m + 5 * d, -.5 * u + .9 * m - .25 * d] : [home - 25 * u + 6 * m - 13 * d, -3 * u + 13 * m + 13 * d, 1.1 * u + .2 * m + .9 * d]; to[0] += 4 * (i % 2) - 2; ft = ft.map((v, j) => lerp(v, to[j], air)); }
    const hip = hips[i], z = ft[2], at1 = [ft[0], -ft[1]], ankle = [at1[0] - 1.5 * Math.sin(z), at1[1] - w * .75], lx = ankle[0] - hip[0], ly = ankle[1] - hip[1], d = Math.max(1, Math.hypot(lx, ly)), bone = Math.max(d * .505, lerp(d * .54, stand * .5, run)), out = Math.min(13, Math.sqrt(Math.max(0, bone * bone - d * d * .25))) * (front ? 1 : -1);
    const pts = overCurve(hip, [hip[0] + lx / 2 - ly / d * out, hip[1] + ly / 2 + lx / d * out], ankle, 8), pt = z * .8, px = at1[0] + 3 * Math.cos(pt) + w * .72 * Math.sin(pt), py = at1[1] + 3 * Math.sin(pt) - w * .72 * Math.cos(pt), col = far ? f.shade : f.base;
    tube(c, pts, w * 1.24, w, w * .82, INK, 2.6); fill(c, oval(px, py, w * 1.32 + 2.6, w * .86 + 2.6, pt), INK); tube(c, pts, w * 1.24, w, w * .82, col); fill(c, oval(px, py, w * 1.32, w * .86, pt), far ? mix(f.sock, f.shade, .35) : f.sock);
    if (!far) fill(c, oval(hip[0], hip[1] - w * .3, w * (front ? 1.5 : 1.85), w * (front ? 1.4 : 1.7)), col);
  };
  leg(0, true); leg(2, true);
  c.save(); c.translate(0, cy - up); c.rotate(tilt); c.scale(long, 1 / long); c.translate(0, -cy); paintBody(c, f, s, 0, 0, t); c.restore();
  leg(1, false); leg(3, false);
  if (o.neck === 'cape') {
    const g = Math.sin(t * 11) * 6.5, g2 = Math.cos(t * 11) * 7.8, u = 24, cape = new Path2D(`M${rx * .74} ${cy - ry * .62}Q${rx * .1} ${cy - ry * 1.36} ${-rx * .7} ${cy - ry * .9 - u * .5}Q${-rx * 1.2} ${cy - ry * .7 - u + g} ${-rx * 1.5 - 8 * run} ${cy - ry * .4 - u + g2}Q${-rx * 1.2} ${cy + ry * .06 - u * .4 - g} ${-rx * .8} ${cy - ry * .02}Q${-rx * .1} ${cy - ry * .4} ${rx * .5} ${cy - ry * .18}Z`);
    solid(c, cape, '#e8433c');
  }
  /* head */
  const nk = spot((s.hx - 6) / rx, (s.hy - cy) / ry * .9);
  c.save(); c.translate(nk[0] + 6 - 2.5 * gather + (o.lunge || 0) * 11, nk[1] - .1 * Math.abs(s.hy - cy) + (o.headBob || 0) + 2 * run * ground * Math.sin(TAU * (ph + .1))); c.rotate(-tilt * .55 + (o.nod || 0));
  const k = 1 + .05 * F; c.scale(k, k);
  const ho = { ...o, turn: o.turn === undefined ? 1 : o.turn, sway: .15 + run * .85, earBack: run * .6 + .22 * run * Math.sin(TAU * ph) + (air ? .3 : 0) };
  if (o.neck && o.neck !== 'none' && o.neck !== 'cape') NECKWEAR[o.neck](c, t, ho.sway, 7 * Math.min(1.4, o.fat));
  drawHead(c, f, ho);
  c.restore(); c.restore();
}

/* Paws held up to the mouth, begging or eating. */
function sitArms(c, f, w, h, top, t) {
  c.lineCap = 'round';
  for (const s of [-1, 1]) {
    const lift = Math.sin(t * 8 + s) * 2, p = new Path2D(`M${s * (w * .5 + 4)} ${top + h * .4}Q${s * (w * .66 + 8)} ${top + 14} ${s * 19} ${top + 10 + lift}`);
    line(c, p, INK, 17); line(c, p, f.base, 11.8); solid(c, oval(s * 17, top + 9 + lift, 7.6, 7), f.sock);
  }
}
/* Sitting cat, face on. Origin is the floor under it. */
function drawCatSit(c, o) {
  const f = FUR[o.fur] || FUR.marmalade, F = Math.min(1, o.fat), G = Math.max(0, o.fat - 1), t = o.t;
  const w = 27 + 25 * F + 14 * G, h = 54 + 16 * F + 9 * G, jx = o.jigX || 0, jy = o.jigY || 0, breathe = Math.sin(t * 2.1) * 1.1;
  const top = -h - breathe, sh = lerp(.72, .98, F), sy = lerp(.22, .17, F);
  c.save(); c.scale(o.sx || 1, o.sy || 1);
  /* tail curls round the front */
  const flick = Math.sin(t * 1.8) * 6 + (o.mood === 'happy' ? Math.sin(t * 9) * 5 : 0);
  const tail = new Path2D(`M${w * .7} -12C${w + 26} -8 ${w + 34} ${-28 + flick * .3} ${w + 22} ${-40 + flick}`);
  c.lineCap = 'round';
  if (!o.only) {
  line(c, tail, INK, 16.4); line(c, tail, f.pattern === 'siamese' ? f.mark : f.base, 11);
  const tip = new Path2D(`M${w + 28.6} ${-31 + flick * .7}Q${w + 27} ${-36 + flick * .9} ${w + 22} ${-40 + flick}`);
  if (['tabby', 'tux'].includes(f.pattern)) line(c, tip, f.belly, 11); else if (f.pattern === 'calico') line(c, tip, f.mark2, 11);
  if (o.neck === 'cape') { const g = Math.sin(t * 2.4) * 3; solid(c, new Path2D(`M-15 ${top + 6}Q${-w - 16} ${top + 30} ${-w - 15 + g} -3Q0 7 ${w + 15 + g} -3Q${w + 16} ${top + 30} 15 ${top + 6}Z`), '#c8353a'); }
  }

  /* hind paws */
  for (const s of [-1, 1]) solid(c, oval(s * (w * .74 + 1), -7, 14 + 3 * F, 9.5, s * .12), f.sock);
  const body = new Path2D(`M0 ${top}C${15 + 12 * F} ${top} ${w * sh} ${top + h * sy} ${w * .97 + jx} ${top + h * .56}C${w * 1.12 + jx} ${-h * .1} ${w * .84} 0 ${w * .5} 0L${-w * .5} 0C${-w * .84} 0 ${-w * 1.12 + jx} ${-h * .1} ${-w * .97 + jx} ${top + h * .56}C${-w * sh} ${top + h * sy} ${-15 - 12 * F} ${top} 0 ${top}Z`);
  solid(c, body, f.base);
  clipped(c, body, () => {
    fill(c, new Path2D(`M${-w * 1.3} ${-h * .5}Q${-w * .9} ${-h * .04} 0 ${-2}Q${w * .9} ${-h * .04} ${w * 1.3} ${-h * .5}L${w * 1.3} 8L${-w * 1.3} 8Z`), f.shade);
    c.save(); c.translate(0, 0); coat(c, f, w, h * .52, -h * .52, t); c.restore();
    if (f.pattern !== 'midnight') { fill(c, oval(jx * 1.2, -h * .37 + jy + 2, w * .67, h * .41), f.bellyShade); fill(c, oval(jx * 1.2, -h * .4 + jy, w * .64, h * .38), f.belly); fill(c, oval(0, top + 12, 14 + 6 * F, 16), f.belly); }
    if (F > .4) { line(c, new Path2D(`M${-6 + jx} ${-h * .3 + jy}q6 5 12 0`), f.bellyShade, 2.6); line(c, new Path2D(`M${-w * .55} ${-h * .1}Q0 ${h * .06} ${w * .55} ${-h * .1}`), f.shade, 2.2); }
  });
  lit(c, body, -w, top, w, 0, { hi: .22, lo: .17 });
  /* front legs */
  const lx = 11 + 4 * F, ly = lerp(-30, -17, F);
  if (o.paws !== 'up') for (const s of [-1, 1]) {
    const p = new Path2D(`M${s * lx} ${ly}L${s * lx} -8`);
    line(c, p, INK, 18.4); line(c, p, f.pattern === 'tux' || f.pattern === 'tabby' ? f.belly : f.base, 13);
    const paw = oval(s * (lx + .5), -5.5, 9.6, 6.4); solid(c, paw, f.sock);
    line(c, new Path2D(`M${s * lx - 3} -2.5l0 -3.5M${s * lx + 3} -2.5l0 -3.5`), 'rgba(42,26,62,.55)', 1.4);
  }
  if (!o.only) {
  c.save();
  c.translate(o.headX || 0, top - 13 + (o.headBob || 0)); c.rotate(o.nod || 0);
  const k = 1.1 + .06 * F; c.scale(k, k);
  const ho = { ...o, turn: o.turn || 0, sway: o.sway || 0 };
  if (o.neck && o.neck !== 'none') NECKWEAR[o.neck](c, t, .12 * Math.sin(t * 1.4), 7 * Math.min(1.4, o.fat));
  drawHead(c, f, ho);
  c.restore();
  }
  if (o.paws === 'up' && o.only !== 'body') sitArms(c, f, w, h, top, t);
  c.restore();
}
