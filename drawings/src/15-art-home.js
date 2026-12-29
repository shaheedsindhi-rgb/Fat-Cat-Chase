/* ------------------------------------------------------------------
   9. HOME: the living room, the scales and the owner
   ------------------------------------------------------------------ */
/* Colours of the sky outside, by the clock on your phone. */
function windowSky(hour) {
  if (hour < 5 || hour >= 20) return { sky: ['#1d1a4d', '#4a3a8c'], hill: '#2b2560', night: true };
  if (hour < 8) return { sky: ['#7a8fe0', '#ffc9a0'], hill: '#6a7bb8' };
  if (hour < 17) return { sky: ['#6fd0ee', '#dff5e8'], hill: '#7cc98f' };
  return { sky: ['#7a4aa8', '#ff9a76'], hill: '#5b3a86', night: hour >= 19 };
}

const BOSS_FACES = ['cheddar', 'baroness', 'shadow', 'king', 'mecha'];

/* A picture frame: a question mark until that boss is beaten. */
function paintFrame(c, i, won) {
  fill(c, box(-27, -31, 54, 62, 5), won ? '#ffcf3f' : '#0d3d4a'); fill(c, box(-21, -25, 42, 50, 3), won ? '#fff4dd' : '#14586a');
  if (won) clipped(c, box(-21, -25, 42, 50, 3), () => { fill(c, box(-21, -25, 42, 50), ['#8fd3d6', '#ffb3c4', '#ffb27a', '#c4f06a', '#b9a6ff'][i]); at(c, -4, 42, 0, .62, .62, () => drawMouse(c, { type: BOSS_FACES[i], t: .4, phase: 0, run: 0, panic: 0, act: 'run', k: 0, hp: 9, hp0: 9, sees: 0 })); });
  else at(c, 0, 9, 0, .19, .19, () => { c.lineCap = 'round'; line(c, 'M-20 -70Q-15 -100 0 -100Q22 -100 22 -74Q22 -52 2 -42L2 -28M2 4L2 6', '#2b7f90', 22); });
}

/* The window on its own, top left corner of the glass at (0,0). */
function paintWindowOnly(c, hour) {
  const sky = windowSky(hour);
  fill(c, box(0 - 12, 0 - 12, 144, 190, 8), '#fff4dd'); const pane = box(0, 0, 120, 166, 3); fill(c, pane, gradient(c, 0, 0, 0, 0 + 166, ...sky.sky));
  clipped(c, pane, () => { if (sky.night) { fill(c, oval(0 + 84, 0 + 38, 19), '#ffeec4'); each(12, i => fill(c, oval(0 + 8 + (i * 47) % 108, 0 + 8 + (i * 31) % 96, i % 3 ? 1 : 1.7), '#fff')); } else { fill(c, oval(0 + 40, 0 + 46, 24, 10), 'rgba(255,255,255,.9)'); fill(c, oval(0 + 60, 0 + 40, 20, 12), 'rgba(255,255,255,.9)'); } fill(c, oval(0 + 20, 0 + 176, 76, 48), sky.hill); fill(c, oval(0 + 106, 0 + 178, 70, 60), mix(sky.hill, '#163a4a', .25)); });
  fill(c, box(0 + 57, 0, 6, 166), '#fff4dd'); fill(c, box(0, 0 + 76, 120, 6), '#fff4dd'); fill(c, box(0 - 20, 0 + 172, 160, 13, 3), '#ffe3ae'); fill(c, box(0 - 20, 0 + 181, 160, 4, 2), '#c99a58');
  fill(c, new Path2D(`M-24 -24L${0 + 26} ${0 - 24}Q${0 + 14} ${0 + 90} ${0 - 22} ${0 + 214}Z`), '#ff7a62'); fill(c, new Path2D(`M${0 + 144} ${0 - 24}L${0 + 94} ${0 - 24}Q${0 + 106} ${0 + 90} ${0 + 142} ${0 + 214}Z`), '#ff7a62'); fill(c, new Path2D(`M-24 -24L${0 - 4} ${0 - 24}Q${0 - 8} ${0 + 100} ${0 - 22} ${0 + 214}Z`), '#dd5644'); fill(c, new Path2D(`M${0 + 144} ${0 - 24}L${0 + 124} ${0 - 24}Q${0 + 128} ${0 + 100} ${0 + 142} ${0 + 214}Z`), '#dd5644'); fill(c, box(0 - 34, 0 - 32, 188, 11, 5.5), '#c98f48');
}

/* The still part of the room. x = 0 is where the cat sits; L and R are the
   edges of the picture, view.win is where the window goes. */
function paintRoom(c, view, hour, trophies) {
  const L = view.L, w = view.R - view.L, top = view.top;
  fill(c, box(L, -top, w, top), gradient(c, 0, -top, 0, 0, '#114b5a', '#1b7480'));
  c.globalAlpha = .13;
  const rows = Math.ceil(top / 62), cols = Math.ceil(w / 74) + 1;
  each(rows * cols, i => { const r = Math.floor(i / cols); at(c, L + (i % cols) * 74 + (r % 2 ? 37 : 0), -top + 30 + r * 62, r % 2 ? .3 : -.3, .95, .95, () => (i % 3 ? fill(c, 'M11 0C7 -8 -3 -8 -7 -2L-13 -7Q-10 0 -13 7L-7 2C-3 8 7 8 11 0Z', '#9fe3dc') : paw(c, 0, 0, 9, '#9fe3dc'))); });
  c.globalAlpha = 1;
  /* window */
  const wx = view.win, wy = -404;
  if (!view.bare) at(c, wx, wy, 0, 1, 1, () => paintWindowOnly(c, hour));
  /* trophy frames, one per boss */
  if (!view.bare) BOSS_FACES.forEach((id, i) => at(c, L + 48 + (i % 3) * 66 - (i > 2 ? -33 : 0), -386 + (i > 2 ? 78 : 0), 0, 1, 1, () => paintFrame(c, i, trophies[i])));
  /* skirting */
  fill(c, box(L, -20, w, 20), '#0f4b58'); fill(c, box(L, -20, w, 3), '#2f8f98'); fill(c, box(L, -5, w, 5), '#0a323e');
  /* lamp */
  const lx = L + 44; fill(c, box(lx - 4, -236, 8, 236), '#c98f48'); fill(c, box(lx - 4, -236, 2.6, 236), '#f0c07a');
  const g = c.createRadialGradient(lx, -236, 8, lx, -236, 230); g.addColorStop(0, 'rgba(255,226,140,.5)'); g.addColorStop(1, 'rgba(255,226,140,0)'); c.fillStyle = g; c.fillRect(L, -470, w, 470);
  fill(c, new Path2D(`M${lx - 26} -282L${lx + 26} -282L${lx + 44} -216L${lx - 44} -216Z`), '#ffd76a'); fill(c, new Path2D(`M${lx + 10} -282L${lx + 26} -282L${lx + 44} -216L${lx + 18} -216Z`), '#eaa93c');
  /* skirting and the shade the lamp doesn't reach */
  fill(c, box(L, -top, w, top), gradient(c, L + w * .45, 0, L + w, 0, 'rgba(6,28,44,0)', 'rgba(6,28,44,.3)'));
  /* floor and rug */
  fill(c, box(L, 0, w, view.depth), gradient(c, 0, 0, 0, view.depth, '#b9713f', '#6f3b26')); each(9, r => { const y = 26 * Math.pow(1.34, r) - 26, h = 26 * Math.pow(1.34, r) * .34; if (y < view.depth) { fill(c, box(L, y + h * 2.7, w, 2.4 + r * .4), 'rgba(80,36,20,.42)'); each(Math.ceil(w / 105), i => fill(c, box(L + ((i * 107 + r * 61) % (w + 60)), y, 2.4, h * 2.8), 'rgba(80,36,20,.35)')); } });
  fill(c, box(L, 0, w, 22), gradient(c, 0, 0, 0, 22, 'rgba(50,20,20,.5)', 'rgba(50,20,20,0)'));
  /* a shine on the boards */
  c.save(); c.globalAlpha = .5; fill(c, box(L, 60, w, 130), gradient(c, 0, 60, 0, 190, 'rgba(255,196,130,0)', 'rgba(255,196,130,.34)', 'rgba(255,196,130,0)')); c.restore();
  /* the rug, with a fringe and rings of weaving */
  fill(c, oval(3, 53, 206, 44), 'rgba(50,18,14,.34)');
  for (let i = 0; i < 74; i++) { const a = i / 74 * TAU; line(c, new Path2D(`M${Math.cos(a) * 192} ${46 + Math.sin(a) * 40}L${Math.cos(a) * 204} ${47 + Math.sin(a) * 45}`), i % 2 ? '#fff0c9' : '#ffdf9a', 2.6); }
  fill(c, oval(0, 47, 196, 42), '#d9971f');
  for (const [rx, ry, col] of [[196, 40.6, '#ffcb3d'], [172, 34.6, '#ff8a6e'], [152, 29.8, '#ffcb3d'], [140, 27, '#2fa3a5'], [122, 23, '#fff0c9'], [112, 20.8, '#ffcb3d']]) fill(c, oval(0, 45, rx, ry), col);
  c.save(); c.clip(oval(0, 45, 196, 40.6)); for (let r = 30; r < 200; r += 7.4) line(c, oval(0, 45, r, r * .207), 'rgba(140,70,10,.13)', 1.5); fill(c, box(-200, 0, 400, 100), gradient(c, -190, 0, 190, 0, 'rgba(255,250,220,.24)', 'rgba(255,250,220,0)', 'rgba(110,40,20,.26)')); c.restore();
  /* the lamp's foot */
  fill(c, oval(lx + 3, 5, 40, 8), 'rgba(40,14,14,.36)'); fill(c, oval(lx, 1, 30, 7.4), '#7d4f22'); fill(c, oval(lx, -1.4, 30, 7), '#b97a35'); fill(c, oval(lx, -4, 13, 3.4), '#d99a4c'); fill(c, box(lx - 4, -40, 8, 37), '#c98f48'); fill(c, box(lx - 4, -40, 2.6, 37), '#f0c07a');
  /* armchair */
  at(c, 0, 0, 0, 1, 1, () => {
    fill(c, oval(4, 2, 176, 17), 'rgba(20,10,30,.36)');
    for (const x of [-126, 126]) fill(c, new Path2D(`M${x - 9} -8L${x + 9} -8L${x + 5} 6L${x - 5} 6Z`), '#7a4a28');
    const back = box(-128, -214, 256, 214, 46); fill(c, back, gradient(c, 0, -214, 0, 0, '#f57862', '#e35b48', '#c04334'));
    clipped(c, back, () => { fill(c, box(40, -214, 100, 214), gradient(c, 52, 0, 128, 0, 'rgba(140,34,40,0)', 'rgba(140,34,40,.55)')); });
    line(c, 'M-116 -160Q-114 -204 -76 -207L70 -207Q110 -205 117 -164', 'rgba(255,196,178,.75)', 4);
    const pad = box(-104, -194, 208, 130, 32); fill(c, pad, gradient(c, 0, -194, 0, -64, '#ff947a', '#fb7760', '#e55e4b'));
    clipped(c, pad, () => {
      fill(c, box(20, -200, 90, 150), gradient(c, 30, 0, 104, 0, 'rgba(160,44,44,0)', 'rgba(160,44,44,.36)'));
      /* buttons pull the cloth in */
      const B = [[-66, -152], [-22, -164], [22, -164], [66, -152], [-44, -118], [0, -124], [44, -118]];
      for (const [x, y] of B) { for (const [dx, dy] of [[-22, -17], [22, -17], [-22, 17], [22, 17]]) { line(c, new Path2D(`M${x} ${y}Q${x + dx * .5} ${y + dy * .32} ${x + dx} ${y + dy}`), 'rgba(170,48,44,.32)', 2.6); line(c, new Path2D(`M${x} ${y + 1.8}Q${x + dx * .5} ${y + dy * .32 + 1.8} ${x + dx} ${y + dy + 1.8}`), 'rgba(255,190,170,.28)', 1.6); } }
      for (const [x, y] of B) { fill(c, oval(x, y + 1, 5.6), 'rgba(150,40,40,.5)'); fill(c, oval(x, y, 4.6), '#d6503f'); fill(c, oval(x - 1.2, y - 1.4, 1.7), '#ffb7a4'); }
    });
    line(c, pad, 'rgba(255,206,190,.4)', 1.8);
    const seat = box(-110, -66, 220, 66, 16); fill(c, seat, gradient(c, 0, -66, 0, 0, '#f0705b', '#cf4d3d')); line(c, 'M-98 -62L98 -62', 'rgba(255,200,184,.6)', 3); line(c, 'M-104 -26L104 -26', 'rgba(140,34,36,.4)', 3);
    for (const side of [-1, 1]) {
      const x = side < 0 ? -154 : 92, arm = box(x, -118, 62, 118, 27); fill(c, arm, side < 0 ? gradient(c, x, 0, x + 62, 0, '#ff9d85', '#ff836b', '#de5a48') : gradient(c, x, 0, x + 62, 0, '#f0705b', '#dd5846', '#b63d31'));
      clipped(c, arm, () => { fill(c, box(x, -40, 62, 40), gradient(c, 0, -40, 0, 0, 'rgba(130,30,36,0)', 'rgba(130,30,36,.42)')); });
      line(c, new Path2D(`M${x + 11} -92Q${x + 12} -109 ${x + 29} -111Q${x + 46} -111 ${x + 51} -98`), side < 0 ? 'rgba(255,226,214,.95)' : 'rgba(255,190,172,.6)', 4.4);
    }
    /* somebody sharpens claws here */
    for (const [x, y, l] of [[-140, -74, 30], [-132, -78, 38], [-124, -76, 33], [-116, -72, 25]]) { line(c, new Path2D(`M${x} ${y}q-3 ${l * .5} 1 ${l}`), '#fff0dc', 2.6); line(c, new Path2D(`M${x + 1.8} ${y + 1}q-3 ${l * .5} 1 ${l}`), 'rgba(130,34,36,.5)', 1.4); }
    /* a blanket over the other arm */
    const rug = shape('M90 -121Q122 -130 158 -120L161 -44Q152 -38 144 -44Q135 -38 126 -44Q117 -38 108 -44Q99 -39 92 -45Z'); fill(c, rug, gradient(c, 90, 0, 160, 0, '#fff4da', '#f3dcb2', '#d2b27f'));
    clipped(c, rug, () => { for (const [y, h, col] of [[-108, 9, '#2ba6a6'], [-94, 4, '#ffb52e'], [-74, 9, '#2ba6a6'], [-60, 4, '#ffb52e']]) { fill(c, new Path2D(`M86 ${y}Q124 ${y - 7} 164 ${y}L164 ${y + h}Q124 ${y + h - 7} 86 ${y + h}Z`), col); } fill(c, box(132, -130, 40, 100), 'rgba(90,40,50,.18)'); });
    for (let x = 96; x < 160; x += 8) line(c, new Path2D(`M${x} -43l-1 9`), '#f0d8ab', 2.4);
  });
}

/* Retro bathroom scales the cat sits on. Top plate at y = -press. */
function drawScales(c, kg, press, t) {
  fill(c, oval(0, 25, 118, 13), 'rgba(50,20,30,.3)');
  solid(c, 'M-88 0L-98 18Q-98 29 -84 29L84 29Q98 29 98 18L88 0Z', '#eef3f9', 3); fill(c, 'M40 0L46 29L84 29Q98 29 98 18L88 0Z', '#c3cede');
  solid(c, box(-94, -9 + press, 188, 13, 6), '#ff6a55', 3); fill(c, box(-88, -7 + press, 176, 3.4, 1.7), '#ffb3a2');
  /* dial */
  at(c, 0, 22, 0, 1, 1, () => {
    solid(c, oval(0, 0, 45, 25), '#fff', 3); clipped(c, oval(0, 0, 45, 25), () => { each(13, i => { const a = Math.PI * (1.08 + i * .07); line(c, new Path2D(`M${Math.cos(a) * 42} ${6 + Math.sin(a) * 26}L${Math.cos(a) * 36} ${6 + Math.sin(a) * 21}`), i % 3 ? '#9aa7ba' : INK, i % 3 ? 1.4 : 2.2); }); });
    const w = clamp(24 + (kg - 4) * 1.1, 22, 42), big = kg >= 10; chonk(c, kg.toFixed(1), big ? -8 : -6, 11, big ? 16 : 18, '#ff5135', { weight: w, edge: 0, shine: false, gap: 12 }); c.fillStyle = INK; c.font = '700 9px "DM Sans", system-ui, sans-serif'; c.textAlign = 'left'; c.fillText('kg', big ? 24 : 20, 11);
  });
}

/* The owner. (0,0) is the floor under them, o.hand is where the near hand goes. */
function drawOwner(c, o) {
  const t = o.t, skin = '#c98a62', dark = '#a4683f', hair = '#3d2638', sway = Math.sin(t * 1.6) * 2, [hx, hy] = o.hand || [-70, -60];
  const curls = [[-34, -226, 21], [-14, -244, 23], [13, -245, 23], [34, -227, 21], [42, -202, 20], [40, -176, 19], [-42, -202, 20], [-40, -176, 19]];
  c.save(); c.rotate(-.05 + sway * .004);
  if (o.part === 'arm') { ownerArm(c, o, hx, hy, skin); c.restore(); return; }
  const jeans = 'M-60 -10Q-84 26 -62 38L64 38Q88 26 60 -10Z';
  solid(c, jeans, gradient(c, 0, -8, 0, 38, '#5b90d3', '#4274b6', '#305894'), 3);
  clipped(c, jeans, () => { fill(c, box(-10, -20, 110, 70), gradient(c, -10, 0, 78, 0, 'rgba(22,42,92,0)', 'rgba(22,42,92,.42)')); fill(c, box(-90, -14, 180, 18), gradient(c, 0, -14, 0, 4, 'rgba(18,30,70,.5)', 'rgba(18,30,70,0)')); line(c, 'M-56 6Q-64 24 -52 35M56 6Q68 24 54 35', 'rgba(190,214,245,.55)', 1.5); line(c, 'M4 2Q8 24 4 40', 'rgba(20,38,84,.5)', 2.4); });
  const back = new Path2D(); for (const [x, y, r] of curls) addOval(back, x + sway * .4, y, r); addOval(back, 0, -200, 42, 44); solid(c, back, gradient(c, -30, -268, 36, -150, '#6d4664', '#432a3e', '#2d1a2b'), 3);
  for (const [x, y, r] of curls) { line(c, new Path2D(`M${x - r * .62} ${y - r * .1}A${r * .64} ${r * .64} 0 0 1 ${x + r * .3} ${y - r * .58}`), 'rgba(160,112,150,.55)', 2.6); line(c, new Path2D(`M${x + r * .5} ${y + r * .3}A${r * .5} ${r * .5} 0 0 1 ${x - r * .2} ${y + r * .55}`), 'rgba(20,8,20,.38)', 2.4); }
  /* far arm */
  if (!o.noFar) { limb(c, new Path2D(`M44 -120Q76 -78 52 -34`), gradient(c, 40, -120, 74, -40, '#f3b636', '#d99524', '#c17f1b'), 27, 3); line(c, 'M58 -108Q74 -78 58 -46', 'rgba(255,226,140,.45)', 4); }
  const knit = 'M-60 4C-72 -60 -66 -122 -40 -138C-20 -147 20 -147 40 -138C66 -122 72 -60 60 4Z';
  solid(c, knit, gradient(c, -34, -146, 26, 8, '#ffe384', '#ffd04a', '#f4b52f'), 3);
  clipped(c, knit, () => {
    c.lineCap = 'round'; const st = new Path2D(); for (let y = -132; y < 8; y += 8) for (let x = -70; x < 72; x += 9) { st.moveTo(x, y); st.lineTo(x + 3, y + 4.4); st.lineTo(x + 6, y); } line(c, st, 'rgba(190,116,12,.17)', 1.5);
    fill(c, box(-80, -16, 160, 9), '#ff6f5a'); fill(c, box(-80, -31, 160, 5), '#ff6f5a'); fill(c, box(-80, -16, 160, 2.6), 'rgba(255,214,200,.55)'); fill(c, box(-80, -31, 160, 1.8), 'rgba(255,214,200,.55)');
    at(c, -4, -82, 0, .74, .74, () => { fill(c, 'M-22 -6L-22 -25L-9 -15L9 -15L22 -25L22 -6C22 14 -22 14 -22 -6Z', 'rgba(150,70,10,.28)'); fill(c, 'M-22 -8L-22 -27L-9 -17L9 -17L22 -27L22 -8C22 12 -22 12 -22 -8Z', gradient(c, 0, -26, 0, 8, '#ff8a70', '#f2543f')); fill(c, oval(-8, -7, 2.4, 3.4), '#fff'); fill(c, oval(8, -7, 2.4, 3.4), '#fff'); });
    fill(c, box(4, -150, 80, 160), gradient(c, 6, 0, 68, 0, 'rgba(184,104,8,0)', 'rgba(184,104,8,.3)', 'rgba(170,90,6,.62)'));
    fill(c, box(-80, -4, 160, 12), gradient(c, 0, -5, 0, 6, 'rgba(160,84,6,0)', 'rgba(160,84,6,.5)'));
    line(c, 'M-50 -104Q-58 -70 -55 -34', 'rgba(255,250,214,.6)', 6); line(c, 'M34 -58Q22 -48 6 -46M40 -40Q28 -34 16 -34', 'rgba(160,84,6,.35)', 2.4); c.lineCap = 'butt';
  });
  line(c, 'M-20 -140Q0 -122 20 -140', INK, 9); line(c, 'M-20 -140Q0 -122 20 -140', '#f0ae2c', 4.6);
  solid(c, 'M-15 -168L-15 -140Q0 -126 15 -140L15 -168Z', gradient(c, 0, -160, 0, -132, '#8c5533', '#b0734a'), 2.6);
  c.save(); c.translate(sway * .4, 0); c.rotate(o.nod || 0);
  const face = shape('M-33 -204C-35 -236 35 -236 33 -204C34 -180 20 -157 0 -157C-20 -157 -34 -180 -33 -204Z'); solid(c, face, gradient(c, -24, -236, 22, -158, '#e0a67c', '#cc8e66', '#b27850'), 3);
  clipped(c, face, () => { fill(c, box(-2, -240, 44, 90), gradient(c, 2, 0, 34, 0, 'rgba(120,62,34,0)', 'rgba(120,62,34,.42)')); fill(c, box(-40, -240, 80, 26), gradient(c, 0, -228, 0, -213, 'rgba(80,36,30,.5)', 'rgba(80,36,30,0)')); softly(c, -21, -183, 11, 7.4, '#ff6f61', .62); softly(c, 19, -183, 11, 7.4, '#ff6f61', .56); });
  const fr = new Path2D(); for (const [x, y, r] of [[-26, -229, 13], [-9, -236, 14], [10, -236, 14], [27, -228, 12]]) addOval(fr, x, y, r); fill(c, fr, gradient(c, 0, -250, 0, -218, '#5d3b56', '#3d2638')); for (const [x, y] of [[-28, -234], [-10, -243], [11, -243], [30, -232], [44, -206], [-46, -206]]) line(c, new Path2D(`M${x - 6} ${y + 2}q6 -8 12 0`), '#8a5f80', 2.6);
  /* face */
  const happy = o.mood === 'happy', shock = o.mood === 'shock', bl = Math.sin(t * .9) > .985;
  if (shock) for (const x of [-12, 12]) { fill(c, oval(x, -198, 9.4, 10), '#fff'); }
  for (const x of [-12, 12]) { if (happy || bl) line(c, new Path2D(`M${x - 6} -197q6 -7 12 0`), INK, 2.8); else { const lx = x + (o.look || 0) * 2.6; fill(c, oval(lx, -199, shock ? 3 : 3.8, shock ? 3.6 : 4.8), INK); fill(c, oval(lx - 1.2, -201, 1.4), '#fff'); } line(c, new Path2D(shock ? `M${x - 7} -218q7 -7 14 0` : o.mood === 'stern' ? `M${x - 7} ${x < 0 ? -214 : -209}l14 ${x < 0 ? 5 : -5}` : o.mood === 'oops' ? `M${x - 6} ${x < 0 ? -210 : -214}l12 ${x < 0 ? -4 : 4}` : `M${x - 7} -212q7 -5 14 0`), hair, 3); }
  for (const x of [-12.5, 12.5]) { fill(c, oval(x, -198, 11), 'rgba(255,255,255,.14)'); line(c, new Path2D(`M${x - 6.6} -201L${x - 1.6} -206M${x - 5.4} -196.4L${x + 3.6} -205.4`), 'rgba(255,255,255,.6)', 1.6); line(c, oval(x, -198, 11.6), INK, 4.6); line(c, oval(x, -198, 11.6), '#ff6a55', 2.2); line(c, new Path2D(`M${x - 8.4} -206A11.6 11.6 0 0 1 ${x + 3} -209.2`), '#ffc2b4', 1.5); } line(c, 'M-2 -200Q0 -202 2 -200', '#ff6a55', 2.6);
  line(c, 'M-1 -192q-4 6 1 8', dark, 2.4); fill(c, oval(-3.4, -187, 1.6, 2.4), 'rgba(255,232,210,.7)');
  if (happy) { const m = shape('M-11 -177Q0 -173 11 -177Q9 -163 0 -163Q-9 -163 -11 -177Z'); line(c, m, INK, 2.6); fill(c, m, '#7a1f3d'); fill(c, 'M-9 -176Q0 -172.6 9 -176L8 -172.4Q0 -170 -8 -172.4Z', '#fff'); } else if (shock) { solid(c, oval(0, -170, 6.6, 8.4), '#7a1f3d', 2.4); fill(c, oval(0, -165.4, 4, 2.8), '#ff7f92'); } else if (o.mood === 'oops') line(c, 'M-7 -171q7 -5 14 0', INK, 2.6); else line(c, 'M-9 -175q9 8 18 0', INK, 2.6);
  for (const x of [-36, 36]) solid(c, oval(x, -180, 3.4), '#ffcf3f', 1.6);
  c.restore();
  if (o.part !== 'body') ownerArm(c, o, hx, hy, skin);
  c.restore();
}
/* The near arm is drawn on its own so it can pass in front of the cat. */
function ownerArm(c, o, hx, hy, skin) {
  const ex = (-46 + hx) / 2 + 6, ey = Math.max(-118, hy) * .5 - 34;
  limb(c, new Path2D(`M-44 -118Q${ex} ${ey + 30} ${hx} ${hy}`), '#ffd04a', 27, 3); line(c, new Path2D(`M-34 -116Q${ex + 8} ${ey + 34} ${hx + 5} ${hy + 6}`), '#e8a830', 4);
  c.save(); c.translate(hx, hy); if (o.hold) { c.save(); c.translate(-14, -10); c.scale(1.7, 1.7); drawIcon(c, o.hold); c.restore(); }
  solid(c, oval(-4, 2, 13, 11.5), skin, 2.8); limb(c, o.hold ? 'M-10 -5L-12 -13M-2 -7L-2 -15M6 -5L8 -13' : 'M-10 4L-21 7M-10 9L-19 14M-9 -2L-20 -1', skin, 6.4, 2.4); fill(c, oval(-3, 3, 9, 8), skin);
  c.restore();
}
