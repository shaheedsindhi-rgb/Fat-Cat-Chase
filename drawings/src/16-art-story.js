/* ------------------------------------------------------------------
   10. STORY: the Golden Cheese and who has it
   ------------------------------------------------------------------ */
const GOLDEN = { top: '#ffd84d', light: '#fff0a0', rind: '#f0a31c', deep: '#c97a10', cut: '#ffe88a', hole: '#eda92c' };

/* The outline round a set of points. */
function hull(pts) {
  const p = pts.slice().sort((a, b) => a[0] - b[0] || a[1] - b[1]), side = list => { const h = []; for (const q of list) { while (h.length > 1 && (h[h.length - 1][0] - h[h.length - 2][0]) * (q[1] - h[h.length - 2][1]) - (h[h.length - 1][1] - h[h.length - 2][1]) * (q[0] - h[h.length - 2][0]) <= 0) h.pop(); h.push(q); } h.pop(); return h; };
  return [...side(p), ...side(p.slice().reverse())];
}

/* The cheese on its side, seen from above at an angle. have = which of the
   five pieces are there. (0,0) is the middle of its underside. */
function goldWheel(c, have, o = {}) {
  const rx = o.rx || 50, ry = o.ry || 19, H = o.h || 27, gap = o.gap === undefined ? .035 : o.gap;
  const list = have.map(i => ({ i, a0: -Math.PI / 2 + i * TAU / 5 + gap, a1: -Math.PI / 2 + (i + 1) * TAU / 5 - gap }));
  for (const w of list) { w.m = (w.a0 + w.a1) / 2; w.ox = Math.cos(w.m) * (o.out || 0); w.oy = Math.sin(w.m) * (o.out || 0) * ry / rx; }
  list.sort((a, b) => Math.sin(a.m) - Math.sin(b.m));
  const sector = (w, y) => { const p = new Path2D(); p.moveTo(w.ox, w.oy + y); for (let k = 0; k <= 16; k++) { const a = lerp(w.a0, w.a1, k / 16); p.lineTo(w.ox + Math.cos(a) * rx, w.oy + y + Math.sin(a) * ry); } p.closePath(); return p; };
  const around = w => { const pts = []; for (const y of [0, -H]) { pts.push([w.ox, w.oy + y]); for (let k = 0; k <= 16; k++) { const a = lerp(w.a0, w.a1, k / 16); pts.push([w.ox + Math.cos(a) * rx, w.oy + y + Math.sin(a) * ry]); } } return poly(...hull(pts)); };
  c.lineJoin = 'round';
  for (const w of list) {
    solid(c, around(w), GOLDEN.rind, 2.6);
    /* the two cut faces, when they look our way */
    for (const [a, show] of [[w.a0, Math.cos(w.a0) < 0], [w.a1, Math.cos(w.a1) > 0]]) if (show) {
      const x = Math.cos(a) * rx, y = Math.sin(a) * ry, face = poly([w.ox, w.oy], [w.ox + x, w.oy + y], [w.ox + x, w.oy + y - H], [w.ox, w.oy - H]);
      fill(c, face, GOLDEN.cut); clipped(c, face, () => { for (const [q, h, r] of [[.3, .35, 4.4], [.62, .7, 5.2], [.82, .25, 3.2]]) fill(c, oval(w.ox + x * q, w.oy + y * q - H * h, r * Math.max(.45, Math.abs(Math.cos(a))), r), GOLDEN.hole); });
      line(c, poly([w.ox, w.oy], [w.ox + x, w.oy + y], [w.ox + x, w.oy + y - H], [w.ox, w.oy - H]), 'rgba(160,90,10,.55)', 1.4);
    }
    const t = sector(w, -H); fill(c, t, GOLDEN.top); clipped(c, t, () => { for (const [q, da, r] of [[.42, -.25, 4.6], [.72, .28, 5.6], [.8, -.42, 3.2]]) { const a = w.m + da; fill(c, oval(w.ox + Math.cos(a) * rx * q, w.oy - H + Math.sin(a) * ry * q, r, r * .5), GOLDEN.hole); } fill(c, oval(w.ox - rx * .45, w.oy - H - ry * .55, rx * .42, ry * .2, -.3), GOLDEN.light); });
    line(c, t, 'rgba(160,90,10,.5)', 1.3);
  }
}

/* The whole cheese on its edge, for rolling. (0,0) is its middle. */
function goldFace(c, r, turn = 0) {
  solid(c, oval(0, 0, r), GOLDEN.rind, 3); fill(c, oval(0, 0, r * .86), GOLDEN.top);
  c.save(); c.rotate(turn); c.clip(oval(0, 0, r * .86));
  fill(c, oval(0, r * .5, r * 1.05, r * .72), 'rgba(236,160,30,.32)');
  for (const [a, q, s] of [[.4, .58, .15], [1.5, .6, .11], [2.6, .56, .17], [3.7, .62, .12], [4.8, .55, .15], [5.7, .64, .1]]) { fill(c, oval(Math.cos(a) * r * q, Math.sin(a) * r * q, r * s), GOLDEN.hole); fill(c, oval(Math.cos(a) * r * q + r * .02, Math.sin(a) * r * q + r * .03, r * s * .7), GOLDEN.deep); }
  star(c, 0, 0, r * .34, '#fff6c8', 2, 5); c.restore();
  c.lineCap = 'round'; line(c, new Path2D(`M${-r * .6} ${-r * .46}Q${-r * .3} ${-r * .78} ${r * .1} ${-r * .76}`), 'rgba(255,255,255,.75)', r * .08);
}

/* One of the five pieces. (0,0) is the middle of its underside. */
function goldPiece(c, k = 1) {
  at(c, 0, 0, 0, k, k, () => {
    const all = shape('M-25 -9L4 -24L25 -14L25 2L-4 9L-25 5Z'); solid(c, all, GOLDEN.rind, 2.8);
    fill(c, 'M-25 -9L25 -14L25 2L-4 9L-25 5Z', GOLDEN.cut); fill(c, 'M-25 -9L4 -24L25 -14Z', GOLDEN.top); fill(c, 'M25 -14L25 2L20 3L20 -13.4Z', GOLDEN.rind);
    fill(c, oval(-10, -1, 4.6, 5), GOLDEN.hole); fill(c, oval(5, -5, 3.4, 3.8), GOLDEN.hole); fill(c, oval(8, 3, 2.6, 2.4), GOLDEN.hole); fill(c, oval(2, -17, 4, 1.8), GOLDEN.hole); fill(c, 'M-18 -11.4L2 -21.6L6 -19.8L-10 -12.2Z', GOLDEN.light);
  });
}

/* A little round table with a plate. (0,0) is the floor. The plate is at y = -72. */
function storyTable(c) {
  fill(c, oval(0, 1, 34, 6), 'rgba(50,20,30,.3)');
  solid(c, 'M-24 0Q0 -9 24 0L20 3Q0 -3 -20 3Z', '#94612d', 2.6); solid(c, box(-5, -62, 10, 60, 4), '#b87d3c', 2.6);
  solid(c, 'M-44 -64Q0 -48 44 -64L42 -57Q0 -42 -42 -57Z', '#94612d', 2.6); solid(c, oval(0, -65, 45, 9.6), '#c98f48', 2.6); fill(c, oval(-6, -67, 30, 4.6), '#dba765');
  solid(c, oval(0, -68, 35, 7), '#eef3f9', 2.4); fill(c, oval(0, -69.4, 27, 4.4), '#cdd7e4');
}
function storyDome(c) {
  const d = shape('M-35 -70L-35 -98Q-35 -130 0 -130Q35 -130 35 -98L35 -70Q0 -61 -35 -70Z');
  c.globalAlpha = .26; fill(c, d, '#dff6ff'); c.globalAlpha = .85; line(c, d, '#f4fcff', 2.6); c.globalAlpha = .8; c.lineCap = 'round'; line(c, 'M-25 -82L-25 -100Q-24 -114 -14 -119', '#fff', 4); c.globalAlpha = 1; solid(c, oval(0, -134, 5.4), '#ffcf3f', 2.2);
}
function storyCrumbs(c) { for (const [x, y, r] of [[-18, -70, 2.6], [-6, -68, 2], [4, -71, 3], [14, -69, 2.2], [22, -71, 1.8], [-1, -72, 1.6]]) { fill(c, oval(x, y, r + 1.3, r), INK); fill(c, oval(x, y, r, r * .72), GOLDEN.top); } }

/* The owner in other poses. arms = list of [path, hand x, hand y, kind]. */
function ownerPose(c, o) {
  const skin = gradient(c, 0, -16, 0, 14, '#dda47a', '#c98a62', '#b3764e');
  const arm = ([d, x, y, kind, rot = 0]) => {
    limb(c, new Path2D(d), gradient(c, 0, -156, 0, -30, '#ffdf72', '#ffcb42', '#eeae30'), 27, 3);
    c.save(); c.translate(1, 7); line(c, new Path2D(d), 'rgba(176,96,8,.2)', 11); c.translate(-2, -13); line(c, new Path2D(d), 'rgba(255,248,200,.5)', 5); c.restore();
    at(c, x, y, rot, 1, 1, () => {
      if (kind === 'point') { limb(c, 'M4 -2L25 -5', skin, 7.6, 2.6); solid(c, oval(-2, 1, 13, 11.5), skin, 2.8); limb(c, 'M4 -2L25 -5', skin, 7.6, 0); limb(c, 'M4 6L11 7M2 10L8 12', skin, 6, 2); fill(c, oval(-2, 1, 11, 9.6), skin); }
      else if (kind === 'cheek') { solid(c, oval(0, 0, 11, 12.5), skin, 2.6); limb(c, 'M-4 -6L-5 -17M2 -7L3 -18M7 -4L10 -14', skin, 5.8, 2.2); fill(c, oval(0, 0, 9, 10.4), skin); }
      else { solid(c, oval(-2, 2, 13, 11.5), skin, 2.8); limb(c, 'M-8 -5L-10 -13M0 -7L0 -15M8 -5L10 -13', skin, 6.4, 2.4); fill(c, oval(-1, 3, 9, 8), skin); }
    });
  };
  for (const a of o.behind || []) arm(a);
  drawOwner(c, { t: .1, part: 'body', noFar: true, mood: o.mood, look: o.look || 0, nod: o.nod || 0 });
  for (const a of o.arms || []) arm(a);
}

/* Where each boss holds the piece: x, y, size, turn, before (behind the boss). */
const HOLDS = { cheddar: [37, -40, .52, -.1], baroness: [34, -36, .52, -.15], shadow: [30, -43, .52, -.2], king: [36, -40, .52, -.12], mecha: [44, -47, .56, -.1] };
function bossWith(c, type, o = {}) {
  drawMouse(c, { type, t: .4, phase: .1, run: 0, panic: 0, act: 'run', k: 0, hp: 9, hp0: 9, sees: 1, vh: 0, air: 0, ...o });
  const [x, y, k, r] = HOLDS[type]; if (!o.empty) at(c, x, y, r, k * 1.25, k * 1.25, () => goldPiece(c));
}

/* Mecha Mouse's getaway: a rocket with the last piece tied to its nose. (0,0) is its middle. */
function moonRocket(c, f) {
  const flame = 1 + f * .22;
  fill(c, new Path2D(`M-20 62Q${-26 * flame} 96 0 ${128 * flame}Q${26 * flame} 96 20 62Z`), '#ff8a2e'); fill(c, new Path2D(`M-12 62Q${-14 * flame} 84 0 ${102 * flame}Q${14 * flame} 84 12 62Z`), '#fff0a0');
  solid(c, 'M-26 30Q-56 44 -52 80Q-38 64 -20 62Z', '#c5331f', 3); solid(c, 'M26 30Q56 44 52 80Q38 64 20 62Z', '#c5331f', 3);
  solid(c, 'M-24 64C-42 22 -36 -34 0 -74C36 -34 42 22 24 64Q0 72 -24 64Z', '#eef3f9', 3); clipped(c, 'M-24 64C-42 22 -36 -34 0 -74C36 -34 42 22 24 64Q0 72 -24 64Z', () => { fill(c, 'M10 -80C46 -30 46 30 24 74L60 74L60 -80Z', '#c3cede'); fill(c, box(-60, 40, 120, 10), '#ff5135'); fill(c, 'M-60 -90L60 -90L60 -42Q0 -26 -60 -42Z', '#ff5135'); fill(c, 'M12 -90L60 -90L60 -42Q36 -34 20 -34Q34 -58 12 -90Z', '#c5331f'); });
  solid(c, box(-17, 58, 34, 11, 4), '#5a6478', 2.8);
  solid(c, oval(0, 4, 21), '#8b9bb3', 3); solid(c, oval(0, 4, 15.6), '#8fe3ff', 2.2); clipped(c, oval(0, 4, 15.6), () => at(c, -8, 27, 0, .92, .92, () => drawMouse(c, { type: 'mecha', pilot: true, t: .4, phase: 0, run: 0, panic: 0, act: 'run', k: 0, hp: 9, hp0: 9, sees: 1 })));
  c.lineCap = 'round'; line(c, 'M-11 -8Q-5 -13 2 -12', 'rgba(255,255,255,.9)', 3);
  at(c, 0, -70, -.12, 1.15, 1.15, () => goldPiece(c)); line(c, 'M-19 -62Q0 -86 21 -64M-16 -54Q0 -66 17 -56', INK, 5.4); line(c, 'M-19 -62Q0 -86 21 -64M-16 -54Q0 -66 17 -56', '#8a5fae', 2.6);
}

/* The back room where the bosses share it out. x from -230 to 230, y from -330 to 60. */
function storyDen(c) {
  fill(c, box(-230, -330, 460, 390), gradient(c, 0, -330, 0, 60, '#2a1d4a', '#3d2a5e'));
  c.globalAlpha = .5; for (let r = 0; r < 14; r++) for (let i = -5; i < 6; i++) fill(c, box(i * 48 + (r % 2 ? 24 : 0) + 2, -330 + r * 24 + 2, 44, 20, 3), (r * 5 + i * 3) % 4 ? '#332455' : '#412f69'); c.globalAlpha = 1;
  fill(c, box(-230, -262, 460, 11, 5), '#5c4a86'); fill(c, box(-230, -259, 460, 3), '#8671b3'); for (const x of [-150, 40, 190]) fill(c, box(x, -268, 15, 23, 3), '#4b3b72');
  fill(c, box(-230, 0, 460, 60), '#241840'); fill(c, box(-230, 0, 460, 7), '#150d2a');
  const cone = shape('M-24 -214L24 -214L196 16L-196 16Z'), g = c.createLinearGradient(0, -214, 0, 16); g.addColorStop(0, 'rgba(255,226,140,.62)'); g.addColorStop(1, 'rgba(255,226,140,.1)'); fill(c, cone, g); fill(c, oval(0, 14, 190, 24), 'rgba(255,226,140,.2)');
  line(c, 'M0 -330L0 -238', '#150d2a', 4); fill(c, 'M-11 -240L11 -240L34 -212L-34 -212Z', '#ff6a55'); fill(c, 'M3 -240L11 -240L34 -212L14 -212Z', '#c94638'); fill(c, oval(0, -211, 13, 6), '#fff6c8');
}
