/* ------------------------------------------------------------------
   THE APP ICON
   Drawn on a square of 1024 units, the part a phone shows. Everything
   may run on for another 256 units on every side, because phones cut
   the icon into circles, squares and drops and slide it about a bit.
   K = picture pixels per unit, needed for the soft shadows.
   ------------------------------------------------------------------ */
const both = (f) => { f(1); f(-1); };
function soft(c, K, n, draw) { c.save(); c.filter = `blur(${(n * K).toFixed(2)}px)`; draw(); c.restore(); }
function glowLine(c, p, color, w) { c.lineJoin = 'round'; c.lineCap = 'round'; line(c, p, color, w); }

function iconSky(c, K, style = 'teal') {
  const T = { teal: ['#4ff0dc', '#12a7ad', '#06545f', 'rgba(255,255,255,.17)'], violet: ['#b06bff', '#6a2fd0', '#2a0f66', 'rgba(255,255,255,.13)'],
    sun: ['#fff08a', '#ffb31f', '#f2661b', 'rgba(255,255,255,.3)'], pink: ['#ff9ac0', '#f0447e', '#8d1450', 'rgba(255,255,255,.16)'], blue: ['#86e6ff', '#2a8df0', '#123a9c', 'rgba(255,255,255,.17)'], lagoon: ['#8dfbe9', '#12a9c9', '#0b3f86', 'rgba(255,255,255,.2)'] }[style];
  const g = c.createRadialGradient(512, 430, 40, 512, 480, 780);
  g.addColorStop(0, T[0]); g.addColorStop(.45, T[1]); g.addColorStop(1, T[2]);
  c.fillStyle = g; c.fillRect(-256, -256, 1536, 1536);
  c.save(); c.translate(512, 470);
  for (let i = 0; i < 14; i++) {
    const a = i * TAU / 14 + .1, w = .115;
    const r = c.createRadialGradient(0, 0, 120, 0, 0, 1000); r.addColorStop(0, T[3]); r.addColorStop(1, 'rgba(255,255,255,0)');
    c.fillStyle = r; c.beginPath(); c.moveTo(0, 0); c.lineTo(Math.cos(a - w) * 1200, Math.sin(a - w) * 1200); c.lineTo(Math.cos(a + w) * 1200, Math.sin(a + w) * 1200); c.closePath(); c.fill();
  }
  c.restore();
}

const ICON_FUR = { top: '#ffb950', mid: '#ff9a36', low: '#ec7420', deep: '#c94f14', stripe: '#d25a17', white: '#fff6e6', whiteLow: '#f1c9a0', ear: '#ff9aa0', earLow: '#d9566a' };

/* The outline of the head: broad, with cheeks that have seen a few dinners. */
function iconHeadPath(fatness = 1) {
  const p = new Path2D(), x = (v) => 512 + (v - 512), k = fatness;
  p.moveTo(512, 182);
  p.bezierCurveTo(650, 178, 792, 196, 862, 306);
  p.bezierCurveTo(926, 392, 976 + 20 * k, 452, 974 + 24 * k, 560);
  p.quadraticCurveTo(1012 + 24 * k, 596, 1024 + 20 * k, 640);         // tuft
  p.quadraticCurveTo(996 + 20 * k, 640, 978 + 22 * k, 650);
  p.quadraticCurveTo(1010 + 20 * k, 694, 1006 + 18 * k, 742);         // tuft
  p.quadraticCurveTo(978 + 16 * k, 730, 958 + 18 * k, 740);
  p.bezierCurveTo(920, 900, 760, 1040, 512, 1040);
  p.bezierCurveTo(264, 1040, 104, 900, 66 - 18 * k, 740);
  p.quadraticCurveTo(46 - 16 * k, 730, 18 - 18 * k, 742);
  p.quadraticCurveTo(14 - 20 * k, 694, 46 - 22 * k, 650);
  p.quadraticCurveTo(28 - 20 * k, 640, -20 * k, 640);
  p.quadraticCurveTo(12 - 24 * k, 596, 58 - 24 * k, 560);
  p.bezierCurveTo(48 - 20 * k, 452, 98, 392, 162, 306);
  p.bezierCurveTo(232, 196, 374, 178, 512, 182);
  p.closePath();
  return p;
}

function iconEars(c, K, W, perk = 0) {
  both(s => {
    c.save(); c.translate(512, 0); c.scale(s, 1); c.translate(300, 330); c.rotate(perk); c.translate(-300, -330);
    const ear = new Path2D('M108 236C170 150 236 88 300 62C340 130 352 250 336 372C270 330 180 270 108 236Z');
    solid(c, ear, ICON_FUR.mid, W);
    clipped(c, ear, () => {
      fill(c, ear, gradient(c, 300, 60, 200, 340, ICON_FUR.top, ICON_FUR.low));
      soft(c, K, 14, () => glowLine(c, s > 0 ? 'M336 372C352 250 340 130 300 62' : 'M108 236C170 150 236 88 300 62', s > 0 ? 'rgba(160,40,30,.5)' : 'rgba(255,240,190,.95)', 26));
      const inner = new Path2D('M168 252C210 190 250 146 288 120C312 180 318 270 306 346C260 316 210 280 168 252Z');
      fill(c, inner, gradient(c, 300, 110, 210, 330, ICON_FUR.ear, ICON_FUR.earLow));
      clipped(c, inner, () => soft(c, K, 16, () => glowLine(c, inner, 'rgba(120,20,50,.55)', 34)));
      /* tufts of white fur inside */
      for (const [x, y, r, l] of [[196, 300, -.5, 88], [232, 318, -.28, 104], [268, 338, -.08, 100]]) at(c, x, y, r, 1, 1, () => fill(c, new Path2D(`M-16 30Q-10 ${-l * .4} 4 ${-l}Q16 ${-l * .4} 18 30Z`), ICON_FUR.white));
    });
    c.restore();
  });
}

/* Head with stripes and light, but no face yet. */
function iconHead(c, K, W, o = {}) {
  const head = iconHeadPath(o.fat === undefined ? 1 : o.fat);
  solid(c, head, ICON_FUR.mid, W);
  clipped(c, head, () => {
    fill(c, head, gradient(c, 512, 180, 512, 1040, ICON_FUR.top, [.42, ICON_FUR.mid], ICON_FUR.low));
    /* shadow of the cheeks, and light from the top left */
    soft(c, K, 60, () => { fill(c, oval(512, 1060, 620, 190), 'rgba(190,60,20,.55)'); both(s => fill(c, oval(512 + s * 505, 770, 110, 260, s * -.3), 'rgba(196,66,20,.5)')); });
    soft(c, K, 40, () => fill(c, oval(400, 252, 220, 56, -.12), 'rgba(255,244,190,.75)'));
    /* stripes */
    c.save(); c.globalAlpha = .96;
    fill(c, new Path2D('M480 150L544 150C548 220 536 292 512 326C488 292 476 220 480 150Z'), ICON_FUR.stripe);
    both(s => { c.save(); c.translate(512, 0); c.scale(s, 1);
      fill(c, new Path2D('M84 160L142 172C140 226 120 268 92 292C80 256 76 206 84 160Z'), ICON_FUR.stripe);
      fill(c, new Path2D('M540 520C470 520 420 532 372 560C420 574 480 578 540 580Z'), ICON_FUR.stripe);
      fill(c, new Path2D('M560 640C490 634 428 640 376 660C430 684 490 690 560 700Z'), ICON_FUR.stripe);
      c.restore(); });
    c.restore();
    /* rim of light, and a warm glow from below */
    soft(c, K, 12, () => { c.save(); c.translate(9, 11); glowLine(c, new Path2D('M26 610C30 452 98 392 162 306C232 196 374 178 512 182'), 'rgba(255,246,200,.95)', 18); c.restore(); });
    soft(c, K, 20, () => glowLine(c, new Path2D('M1000 640C980 860 760 1036 540 1040'), 'rgba(255,90,120,.55)', 34));
  });
  return head;
}

function iconEye(c, K, W, x, y, rx, ry, o = {}) {
  const e = oval(x, y, rx, ry, o.rot || 0);
  line(c, e, INK, W * 2); fill(c, e, '#fff');
  clipped(c, e, () => {
    fill(c, e, gradient(c, x, y - ry, x, y + ry, '#d9fff0', '#ffffff'));
    const ix = x + (o.lx || 0), iy = y + (o.ly || 0), ir = o.iris || rx * .8;
    const g = c.createRadialGradient(ix, iy + ir * .45, ir * .1, ix, iy, ir); g.addColorStop(0, '#d8ff8a'); g.addColorStop(.55, '#4fd96b'); g.addColorStop(1, '#0f8a5a');
    fill(c, oval(ix, iy, ir + 7), INK); fill(c, oval(ix, iy, ir), g);
    const pr = o.pupil || ir * .56; fill(c, oval(ix, iy, pr, pr * (o.slit || 1.16)), '#160a26');
    fill(c, oval(ix - ir * .34, iy - ir * .4, ir * .27, ir * .31, -.4), '#fff'); fill(c, oval(ix + ir * .36, iy + ir * .4, ir * .13), 'rgba(255,255,255,.9)');
    soft(c, K, 12, () => fill(c, oval(x, y - ry * 1.02, rx * 1.1, ry * .42), 'rgba(30,8,60,.5)'));
    if (o.lid) { /* half shut: a lid from above, slanting to the nose */
      const s = o.side, d = o.lid, h = ry * 2 * d, k = (o.slant || .3) * rx;
      const lid = new Path2D(`M${x - rx * 1.4} ${y - ry * 1.5}L${x + rx * 1.4} ${y - ry * 1.5}L${x + rx * 1.4} ${y - ry + h - s * k}L${x - rx * 1.4} ${y - ry + h + s * k}Z`);
      line(c, lid, INK, W * 1.7); fill(c, lid, gradient(c, x, y - ry, x, y - ry + h, ICON_FUR.top, ICON_FUR.low));
    }
  });
}

function iconBrow(c, W, s, x, y, len, thick, rise) {
  c.save(); c.translate(x, y); c.scale(s, 1);
  const p = new Path2D(`M${-len * .5} ${rise}Q${-len * .1} ${-thick * .9 + rise * .2} ${len * .52} ${-rise}Q${len * .1} ${thick * .6 + rise * .15} ${-len * .5} ${rise}Z`);
  c.lineJoin = 'round'; line(c, p, INK, thick * .7); fill(c, p, INK); c.restore();
}

function iconNose(c, K, W, y = 0) {
  const n = new Path2D(`M452 ${476 + y}Q512 ${450 + y} 572 ${476 + y}Q584 ${486 + y} 572 ${506 + y}Q548 ${548 + y} 512 ${552 + y}Q476 ${548 + y} 452 ${506 + y}Q440 ${486 + y} 452 ${476 + y}Z`);
  solid(c, n, '#f0557a', W * .8);
  clipped(c, n, () => { fill(c, n, gradient(c, 512, 460 + y, 512, 552 + y, '#ff8fa6', '#d92f5f')); fill(c, oval(484, 480 + y, 24, 11, -.15), 'rgba(255,255,255,.92)'); });
}

function iconWhiskers(c, W, y = 0, len = 1) {
  both(s => { c.save(); c.translate(512, y); c.scale(s, 1);
    for (const [a, b, d, e] of [[190, 596, 470, 560], [196, 628, 486, 634], [188, 660, 462, 708]]) {
      const p = new Path2D(`M${a} ${b}Q${(a + d * len) / 2} ${(b + e) / 2 - 14} ${d * len} ${e}`); c.lineCap = 'round'; line(c, p, INK, W * .92); line(c, p, '#fffdf6', W * .42);
    } c.restore(); });
}

/* A wedge of cheese, wide as 230, resting on y = 0. */
function iconCheese(c, K, W) {
  const top = new Path2D('M-122 -34L58 -104Q116 -84 124 -34Z'), side = new Path2D('M-122 -34L124 -34L122 26Q0 40 -118 26Z');
  c.lineJoin = 'round'; line(c, top, INK, W * 2); line(c, side, INK, W * 2);
  fill(c, top, gradient(c, 0, -104, 0, -34, '#fff3a6', '#ffdb4a')); fill(c, side, gradient(c, 0, -34, 0, 34, '#ffc92e', '#f29a1c'));
  clipped(c, side, () => { for (const [x, y, r] of [[-62, 2, 17], [14, 14, 22], [78, -8, 14]]) { fill(c, oval(x, y, r), '#d9780f'); fill(c, oval(x + 3, y + 4, r * .8), '#f0a22a'); } });
  fill(c, oval(40, -62, 20, 9, -.2), '#f0b62c'); line(c, 'M-112 -34L118 -34', 'rgba(255,255,255,.75)', 6);
}

/* The little one, facing you and in a hurry. (0,0) is between its feet. */
function iconMouse(c, K, W, o = {}) {
  const base = '#cfc6df', low = '#8f83ad', skin = '#ffa7b4', skinLow = '#e2738c';
  const tail = new Path2D('M46 -58C110 -40 150 -66 142 -112C136 -146 172 -168 190 -140');
  c.lineCap = 'round'; line(c, tail, INK, 14 + W * 1.7); line(c, tail, skinLow, 14); line(c, tail, skin, 7);
  /* feet: one flung forward */
  solid(c, oval(48, -16, 34, 19, -.25), skinLow, W); solid(c, oval(-44, -14, 44, 25, .12), skin, W);
  for (const x of [-64, -46, -28]) line(c, new Path2D(`M${x} -2L${x + 2} -14`), 'rgba(120,30,60,.5)', 5);
  const body = new Path2D('M0 -150C52 -150 78 -96 74 -56C70 -22 40 -8 0 -8C-40 -8 -70 -22 -74 -56C-78 -96 -52 -150 0 -150Z');
  solid(c, body, base, W);
  clipped(c, body, () => { fill(c, body, gradient(c, 0, -150, 0, 0, base, low)); fill(c, oval(0, -52, 46, 50), '#f7f1fb'); soft(c, K, 14, () => fill(c, oval(0, -152, 80, 34), 'rgba(50,20,90,.6)')); });
  /* arms thrown up */
  if (!o.loot) both(s => { const a = new Path2D(`M${s * 58} -108Q${s * 108} -104 ${s * 122} -152`); line(c, a, INK, 26 + W * 1.8); line(c, a, base, 26); solid(c, oval(s * 124, -166, 22, 24), skin, W); });
  /* ears */
  both(s => { solid(c, oval(s * 88, -268, 62, 64), base, W); clipped(c, oval(s * 88, -268, 62, 64), () => { fill(c, oval(s * 88, -268, 62, 64), gradient(c, 0, -330, 0, -200, '#e6e0f0', low)); }); fill(c, oval(s * 88, -262, 42, 45), gradient(c, 0, -310, 0, -214, '#ffb9c2', '#e0708a')); });
  const head = new Path2D('M0 -286C70 -286 108 -240 106 -196C104 -146 62 -122 0 -122C-62 -122 -104 -146 -106 -196C-108 -240 -70 -286 0 -286Z');
  solid(c, head, base, W);
  clipped(c, head, () => { fill(c, head, gradient(c, 0, -286, 0, -122, '#e3dcef', [.55, base], low)); fill(c, oval(0, -146, 60, 36), '#fbf7fd'); soft(c, K, 8, () => fill(c, oval(-34, -272, 46, 12, -.2), 'rgba(255,255,255,.95)')); });
  /* eyes on stalks */
  both(s => { const e = oval(s * 42, -218, 38, 44); line(c, e, INK, W * 1.25); fill(c, e, '#fff'); const lx = (o.lx || 0), ly = (o.ly || 0); fill(c, oval(s * 42 + lx, -214 + ly, 12, 14), '#160a26'); fill(c, oval(s * 42 + lx - 4, -219 + ly, 4.4), '#fff'); });
  const m = new Path2D('M-32 -160Q0 -172 32 -160Q38 -118 0 -112Q-38 -118 -32 -160Z');
  line(c, m, INK, W * 1.6); fill(c, m, '#7a1f3d'); clipped(c, m, () => { fill(c, oval(0, -116, 22, 14), '#ff7f92'); fill(c, box(-13, -172, 12, 20, 3), '#fff'); fill(c, box(1, -172, 12, 20, 3), '#fff'); });
  solid(c, oval(0, -178, 17, 13), '#ff7f98', W * .7); fill(c, oval(-5, -182, 5, 3.4), 'rgba(255,255,255,.9)');
  if (o.loot) { /* hugging what it came for */
    soft(c, K, 8, () => fill(c, oval(4, -84, 92, 20), 'rgba(40,10,70,.6)'));
    at(c, 4, -36, -.06, .96, .92, () => iconCheese(c, K, W * .95));
    both(s => { const a = new Path2D(`M${s * 66} -112Q${s * 128} -104 ${s * 96} -52`); line(c, a, INK, 26 + W * 1.8); line(c, a, gradient(c, 0, -120, 0, -40, base, low), 26); solid(c, oval(s * 88, -46, 27, 23, s * -.4), skin, W); });
  }
}

/* Icon A: dinner time. A huge open mouth, and the mouse still running. */
function iconFeast(c, K) {
  const W = 17;
  c.save(); c.translate(512, 560); c.scale(.93, .93); c.translate(-512, -560);
  soft(c, K, 34, () => fill(c, oval(512, 660, 520, 460), 'rgba(4,30,50,.5)'));
  iconEars(c, K, W, .03); iconHead(c, K, W);
  /* chin and muzzle */
  const mouth = new Path2D('M282 606C292 690 396 716 452 684C486 664 504 640 512 612C520 640 538 664 572 684C628 716 732 690 742 606C800 760 720 1000 512 1000C304 1000 224 760 282 606Z');
  soft(c, K, 5, () => fill(c, oval(512, 806, 300, 232), ICON_FUR.whiteLow)); fill(c, oval(512, 800, 292, 226), ICON_FUR.white);
  line(c, mouth, INK, W * 2); fill(c, mouth, '#5e0f2e');
  clipped(c, mouth, () => {
    fill(c, mouth, gradient(c, 512, 620, 512, 1000, '#3a0420', [.6, '#7d1438'], '#a32248'));
    const tongue = new Path2D('M300 1040C300 860 400 830 470 850Q512 866 554 850C624 830 724 860 724 1040Z');
    line(c, tongue, 'rgba(60,4,30,.8)', 14); fill(c, tongue, gradient(c, 512, 840, 512, 1010, '#ff8b9c', '#e84a6d'));
    soft(c, K, 10, () => fill(c, oval(420, 884, 62, 18, -.35), 'rgba(255,230,235,.85)'));
    soft(c, K, 26, () => fill(c, oval(512, 640, 260, 60), 'rgba(20,0,20,.7)'));
    both(s => { c.save(); c.translate(512, 0); c.scale(s, 1); const f = new Path2D('M78 660C100 690 146 700 166 676C164 742 146 792 122 818C98 786 80 726 78 660Z'); line(c, f, INK, W * 1.2); fill(c, f, gradient(c, 0, 680, 0, 820, '#ffffff', '#dfe3f3')); const g = new Path2D('M112 1010C116 960 128 926 146 904C166 928 178 966 178 1010Z'); line(c, g, INK, W); fill(c, g, '#ffffff'); c.restore(); });
  });
  both(s => { c.save(); c.translate(512, 0); c.scale(s, 1);
    const puff = new Path2D('M0 536C60 520 176 530 214 586C252 652 160 704 88 676C40 658 12 636 0 600Z'); fill(c, puff, gradient(c, 0, 530, 0, 700, '#ffffff', ICON_FUR.whiteLow));
    line(c, 'M0 604C16 640 40 660 76 678C130 700 206 690 226 624', INK, W);
    for (const [x, y] of [[104, 596], [140, 622], [98, 640]]) fill(c, oval(x, y, 7.5), 'rgba(120,60,40,.55)'); c.restore(); });
  /* eyes on the prize */
  both(s => soft(c, K, 14, () => fill(c, oval(512 + s * 150, 410, 118, 130), 'rgba(190,64,16,.55)')));
  iconEye(c, K, W, 364, 398, 98, 112, { side: -1, lx: 20, ly: 24, pupil: 52, rot: .06 }); iconEye(c, K, W, 660, 398, 98, 112, { side: 1, lx: -20, ly: 24, pupil: 52, rot: -.06 });
  iconBrow(c, W, -1, 352, 268, 190, 30, 30); iconBrow(c, W, 1, 672, 268, 190, 30, 30);
  line(c, 'M512 548L512 610', INK, W); iconNose(c, K, W, 0); iconWhiskers(c, W, 0);
  c.restore();
  at(c, 512, 1000, 0, .92, .92, () => { soft(c, K, 12, () => fill(c, oval(0, -4, 120, 24), 'rgba(40,0,20,.6)')); iconMouse(c, K, W * 1.02, { ly: -6 }); });
}

/* Icon B: what mouse? Cheeks full, a tail still hanging out. */
function iconGuilty(c, K) {
  const W = 17;
  c.save(); c.translate(512, 560); c.scale(.93, .93); c.translate(-512, -560);
  soft(c, K, 34, () => fill(c, oval(512, 660, 520, 460), 'rgba(4,30,50,.5)'));
  iconEars(c, K, W, .05); iconHead(c, K, W, { fat: 1.35 });
  /* stuffed cheeks */
  c.save(); c.clip(iconHeadPath(1.35));
  both(s => { const p = oval(512 + s * 262, 706, 236, 200, s * .12); soft(c, K, 20, () => fill(c, oval(512 + s * 262, 726, 236, 200, s * .12), 'rgba(176,58,16,.6)')); fill(c, p, gradient(c, 0, 520, 0, 900, '#ffc064', '#f3852a')); soft(c, K, 24, () => fill(c, oval(512 + s * 262 - 60, 600, 92, 34, -.3), 'rgba(255,248,214,.9)')); soft(c, K, 24, () => fill(c, oval(512 + s * 330, 760, 74, 44), 'rgba(255,80,90,.6)')); });
  both(s => { c.save(); c.translate(512, 0); c.scale(s, 1); fill(c, new Path2D('M540 640C470 634 420 642 380 660C430 680 490 684 540 690Z'), ICON_FUR.stripe); fill(c, new Path2D('M520 740C460 740 420 750 390 768C430 782 470 784 520 784Z'), ICON_FUR.stripe); c.restore(); });
  c.restore();
  both(s => { c.save(); c.translate(512, 0); c.scale(s, 1); const puff = new Path2D('M0 560C70 540 190 566 214 640C232 716 150 762 70 744C30 734 6 716 0 700Z'); fill(c, puff, gradient(c, 0, 560, 0, 750, '#ffffff', ICON_FUR.whiteLow)); for (const [x, y] of [[120, 640], [156, 668], [112, 690]]) fill(c, oval(x, y, 7.5), 'rgba(120,60,40,.55)'); c.restore(); });
  fill(c, oval(512, 790, 120, 66), ICON_FUR.white);
  /* the tail it forgot about */
  const tail = new Path2D('M566 742C600 800 560 860 610 900C664 944 742 900 716 846');
  c.lineCap = 'round'; line(c, tail, INK, 26 + W * 2); line(c, tail, '#e2607e', 26); line(c, tail, '#ff9fb0', 13);
  line(c, 'M512 560L512 672C500 742 420 760 372 716M512 672C524 742 604 760 652 716', INK, W * 1.15);
  both(s => soft(c, K, 14, () => fill(c, oval(512 + s * 150, 420, 118, 126), 'rgba(190,64,16,.55)')));
  iconEye(c, K, W, 364, 408, 102, 108, { side: -1, lx: 38, ly: -8, pupil: 46, lid: .3, slant: -.12 }); iconEye(c, K, W, 660, 408, 102, 108, { side: 1, lx: 38, ly: -8, pupil: 46, lid: .2, slant: -.12 });
  iconBrow(c, W, -1, 350, 262, 180, 28, -16); iconBrow(c, W, 1, 676, 234, 180, 28, -26);
  iconNose(c, K, W, 26); iconWhiskers(c, W, 40, 1.02);
  c.restore();
}

/* Icon C: the chase. The cat looms, the mouse runs for it. */
function iconChase(c, K, o = {}) {
  const W = 16;
  /* all the rest of the cat */
  const bod = new Path2D('M-420 1320C-420 980 -160 800 300 800C740 800 900 1010 900 1320Z');
  if (o.body !== false) { solid(c, bod, ICON_FUR.low, W); clipped(c, bod, () => { fill(c, bod, gradient(c, 0, 720, 0, 1200, '#f0842a', '#c9500f')); fill(c, oval(372, 1190, 330, 210), ICON_FUR.white); soft(c, K, 40, () => fill(c, oval(330, 930, 560, 110), 'rgba(120,30,20,.6)')); for (const [x, r] of [[-60, .5], [30, .3]]) at(c, x, 760, r, 1, 1, () => fill(c, new Path2D('M-34 -60L34 -60Q26 120 0 210Q-26 120 -34 -60Z'), ICON_FUR.stripe)); }); }
  if (o.chin !== false) { /* a chin for every dinner */
    const roll = new Path2D('M-140 800C-150 960 120 1010 372 1006C640 1002 820 900 812 730Z');
    solid(c, roll, ICON_FUR.low, W);
    clipped(c, roll, () => { fill(c, roll, gradient(c, 0, 800, 0, 1010, '#ffa03c', '#e26a1c')); soft(c, K, 14, () => glowLine(c, 'M-150 880C-60 960 180 986 372 982C560 980 700 930 780 850', 'rgba(255,214,140,.55)', 16)); soft(c, K, 26, () => fill(c, oval(400, 850, 470, 80, -.08), 'rgba(110,30,20,.75)')); });
  }
  c.save(); c.translate(430, 446); c.rotate(-.1); c.scale(.87, .87); c.translate(-512, -560);
  soft(c, K, 34, () => fill(c, oval(540, 700, 520, 460), 'rgba(4,30,50,.5)'));
  iconEars(c, K, W, .02); iconHead(c, K, W);
  const mouth = new Path2D('M300 640C330 700 420 704 470 676Q500 656 512 628Q524 656 554 676C604 704 694 700 724 640C760 800 650 900 512 900C374 900 264 800 300 640Z');
  soft(c, K, 5, () => fill(c, oval(512, 746, 284, 202), ICON_FUR.whiteLow)); fill(c, oval(512, 738, 278, 196), ICON_FUR.white); line(c, mouth, INK, W * 2); fill(c, mouth, '#7d1438');
  clipped(c, mouth, () => { fill(c, mouth, gradient(c, 512, 630, 512, 900, '#3a0420', '#a32248')); const tongue = new Path2D('M340 960C340 800 430 800 474 818Q512 832 550 818C594 800 684 800 684 960Z'); line(c, tongue, 'rgba(60,4,30,.8)', 12); fill(c, tongue, gradient(c, 512, 800, 512, 910, '#ff93a4', '#e84a6d')); soft(c, K, 8, () => fill(c, oval(432, 838, 44, 13, -.3), 'rgba(255,230,235,.9)')); soft(c, K, 22, () => fill(c, oval(512, 650, 230, 46), 'rgba(20,0,20,.7)'));
    both(s => { c.save(); c.translate(512, 0); c.scale(s, 1); const f = new Path2D('M84 660C104 688 142 692 164 672C162 740 146 790 124 814C102 784 86 720 84 660Z'); line(c, f, INK, W * 1.2); fill(c, f, gradient(c, 0, 680, 0, 814, '#ffffff', '#dfe3f3')); const g = new Path2D('M104 912C108 872 118 848 134 832C150 850 158 880 158 912Z'); line(c, g, INK, W); fill(c, g, '#fff'); c.restore(); }); });
  both(s => { c.save(); c.translate(512, 0); c.scale(s, 1); const puff = new Path2D('M0 540C60 526 166 536 204 596C232 654 160 700 88 676C40 660 12 640 0 606Z'); fill(c, puff, gradient(c, 0, 530, 0, 700, '#ffffff', ICON_FUR.whiteLow)); line(c, 'M0 612C16 646 40 664 76 680C130 700 196 690 214 632', INK, W); for (const [x, y] of [[104, 600], [140, 626], [98, 644]]) fill(c, oval(x, y, 7.5), 'rgba(120,60,40,.55)'); c.restore(); });
  both(s => soft(c, K, 14, () => fill(c, oval(512 + s * 150, 410, 118, 130), 'rgba(190,64,16,.55)')));
  iconEye(c, K, W, 362, 398, 102, 114, { side: -1, lx: 32, ly: 30, pupil: 48 }); iconEye(c, K, W, 662, 398, 102, 114, { side: 1, lx: 32, ly: 30, pupil: 48 });
  iconBrow(c, W, -1, 350, 264, 196, 32, 30); iconBrow(c, W, 1, 674, 264, 196, 32, 30);
  line(c, 'M512 548L512 616', INK, W); iconNose(c, K, W, 0); iconWhiskers(c, W, 0);
  if (o.drool !== false) { const d = new Path2D('M300 800C306 836 338 862 336 900C334 930 312 944 292 940C270 936 258 914 266 890C274 862 296 838 300 800Z'); solid(c, d, '#a9ecff', W * .7); clipped(c, d, () => { fill(c, d, gradient(c, 0, 800, 0, 940, '#e6fbff', '#6fd0f5')); fill(c, oval(284, 904, 9, 16, .2), '#fff'); }); }
  c.restore();
  if (o.paw !== false) at(c, 250, 930, .25, 1, 1, () => { /* and a paw that is almost there */
    const arm = new Path2D('M-260 140C-220 0 -140 -70 -20 -84C90 -96 150 -50 146 16C142 84 70 112 -20 112C-90 112 -130 130 -170 220Z');
    soft(c, K, 20, () => { c.save(); c.translate(10, 22); fill(c, arm, 'rgba(40,10,50,.5)'); c.restore(); });
    for (const [x, y, r] of [[128, -40, -.25], [150, 12, .05], [128, 66, .35]]) at(c, x, y, r, 1, 1, () => solid(c, new Path2D('M-20 -18Q40 -20 66 4Q30 14 -20 18Z'), '#fff', W * .8));
    solid(c, arm, ICON_FUR.white, W); clipped(c, arm, () => { fill(c, arm, gradient(c, 0, -90, 0, 120, '#ffffff', ICON_FUR.whiteLow)); fill(c, new Path2D('M-300 -120L-96 -120Q-60 30 -120 260L-300 260Z'), ICON_FUR.mid); });
    line(c, 'M62 -44Q92 -40 106 -30M70 16Q100 18 118 20M58 72Q86 74 104 70', INK, W * .8);
  });
  at(c, o.mx || 694, o.my || 944, .1, o.ms || 1.08, o.ms || 1.08, () => { soft(c, K, 12, () => fill(c, oval(0, 0, 130, 24), 'rgba(4,30,50,.6)')); iconMouse(c, K, W, { lx: -10, ly: -8, loot: o.loot }); });
}

/* One colour only, for phones that tint all icons alike: a cut-out of icon C. */
function iconPlain(c) {
  const W = '#fff', cut = f => { c.save(); c.globalCompositeOperation = 'destination-out'; f(); c.restore(); };
  c.save(); c.translate(512, 512); c.scale(.8, .8); c.translate(-512, -512);
  c.save(); c.translate(440, 470); c.rotate(-.1); c.scale(.9, .9); c.translate(-512, -560);
  both(s => { c.save(); c.translate(512, 0); c.scale(s, 1); fill(c, 'M108 236C170 150 236 88 300 62C340 130 352 250 336 372C270 330 180 270 108 236Z', W); c.restore(); });
  cut(() => line(c, iconHeadPath(1), '#000', 26)); fill(c, iconHeadPath(1), W);
  cut(() => {
    both(s => { const x = 512 + s * 150; fill(c, oval(x, 400, 104, 116), '#000'); });
    fill(c, 'M300 640C330 700 420 704 470 676Q500 656 512 628Q524 656 554 676C604 704 694 700 724 640C760 800 650 900 512 900C374 900 264 800 300 640Z', '#000');
    both(s => { c.save(); c.translate(512, 0); c.scale(s, 1); c.lineCap = 'round'; line(c, 'M250 606L470 566M256 640L478 640M248 672L456 712', '#000', 15); c.restore(); });
    fill(c, 'M446 480Q512 448 578 480Q590 548 512 560Q434 548 446 480Z', '#000');
  });
  both(s => { fill(c, oval(512 + s * 150 + 30, 430, 56, 64), W); c.save(); c.translate(512, 0); c.scale(s, 1); fill(c, 'M84 664C104 690 142 694 164 676C162 742 146 792 124 816C102 786 86 722 84 664Z', W); c.restore(); });
  cut(() => both(s => { c.save(); c.translate(512 + s * 150, 288); c.scale(s, 1); fill(c, 'M-104 40Q-10 -34 116 -50L96 -8Q10 10 -104 40Z', '#000'); c.restore(); }));
  c.restore();
  c.save(); c.translate(720, 960); c.rotate(.1); c.scale(1.12, 1.12);
  const all = new Path2D('M0 -286C70 -286 108 -240 106 -196C104 -146 82 -130 72 -116C116 -84 104 -6 40 -6L-40 -6C-104 -6 -116 -84 -72 -116C-82 -130 -104 -146 -106 -196C-108 -240 -70 -286 0 -286Z'); addOval(all, 88, -268, 62, 64); addOval(all, -88, -268, 62, 64);
  cut(() => { c.lineJoin = 'round'; line(c, all, '#000', 52); fill(c, all, '#000'); }); fill(c, all, W);
  cut(() => { both(s => { fill(c, oval(s * 42, -214, 34, 40), '#000'); fill(c, oval(s * 90, -270, 34, 36), '#000'); }); fill(c, 'M-26 -158Q0 -168 26 -158Q30 -122 0 -118Q-30 -122 -26 -158Z', '#000'); });
  both(s => fill(c, oval(s * 42 - 6, -208, 14, 17), W));
  c.restore(); c.restore();
}
