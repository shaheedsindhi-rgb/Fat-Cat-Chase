/* ------------------------------------------------------------------
   7. THINGS: obstacles, hazards, treats, toys and icons
   ------------------------------------------------------------------ */
/* The currency: a fish-shaped biscuit. */
function treat(c, x, y, r, rot = 0) {
  at(c, x, y, rot, r / 10, r / 10, () => {
    solid(c, 'M11 0C7 -8 -3 -8 -7 -2L-13 -7Q-10 0 -13 7L-7 2C-3 8 7 8 11 0Z', '#f0a94f', 2.4);
    fill(c, 'M9 1.4C5 7 -3 6.6 -7 1.4L-12 5.4Q-11 3 -10.6 1.4Z', '#cf7f2c'); fill(c, 'M7 -2.6C4 -5.6 -1 -5.8 -4 -3.4C0 -4.4 4 -4 7 -2.6Z', '#ffd79a');
    fill(c, oval(5, -1.2, 1.3), INK); line(c, 'M0 -3.4Q1.6 0 0 3.4', '#a9601c', 1.5);
  });
}
function heart(c, x, y, r, color = '#ff4d63', dark = '#c92d49') {
  at(c, x, y, 0, r / 10, r / 10, () => { const p = shape('M0 10C-16 0 -11 -11 -4.6 -9.6C-1.6 -9 0 -6 0 -5C0 -6 1.6 -9 4.6 -9.6C11 -11 16 0 0 10Z'); solid(c, p, color, 2.4); clipped(c, p, () => { fill(c, 'M-14 2Q0 10 14 -4L14 14L-14 14Z', dark); fill(c, oval(-5, -5, 2.6, 1.9, -.6), 'rgba(255,255,255,.85)'); }); });
}
function paw(c, x, y, r, color, rot = 0) {
  at(c, x, y, rot, r / 10, r / 10, () => { const p = new Path2D('M0 -1C5 -1 8 4 6.4 7.4C5 10 2.6 8.6 0 8.6C-2.6 8.6 -5 10 -6.4 7.4C-8 4 -5 -1 0 -1Z'); addOval(p, -7.6, -2.6, 2.6, 3.5, -.5); addOval(p, -2.9, -7, 2.7, 3.7, -.12); addOval(p, 2.9, -7, 2.7, 3.7, .12); addOval(p, 7.6, -2.6, 2.6, 3.5, .5); fill(c, p, color); });
}
function bolt(c, x, y, r, color = '#ffe14d', edge = 2.2) { at(c, x, y, 0, r / 10, r / 10, () => (edge ? solid(c, 'M3 -11L-7 2L-1 2L-4 11L7 -3L1 -3Z', color, edge) : fill(c, 'M3 -11L-7 2L-1 2L-4 11L7 -3L1 -3Z', color))); }

/* parts of obstacles that move by themselves, drawn round the point they turn on */
function potPlant(c) { line(c, 'M0 4Q-2 -14 0 -24', INK, 7); line(c, 'M0 4Q-2 -14 0 -24', '#4fa85a', 3.4); solid(c, 'M0 -8Q12 -18 17 -8Q10 0 0 -8Z', '#62c46d', 2); flower(c, 0, -28, 13, '#ff7fa8'); }
function dishHead(c, on) { solid(c, 'M-24 -6C-20 14 20 14 24 -6Z', '#eef3f9'); fill(c, 'M4 9C14 8 22 2 24 -6L10 -6Z', '#b9c6d8'); solid(c, oval(0, -6, 24, 6), '#cfdae8', 2.2); line(c, 'M0 -6L0 -21', INK, 5); line(c, 'M0 -6L0 -21', '#eef3f9', 2); solid(c, oval(0, -22, 3.6), on ? '#ff6a55' : '#b9492f', 1.8); }

/* ---- obstacles. Base of each is at (0,0). ---- */
const PROP_ART = {
  pot(c) { limb(c, 'M20 -24L40 -30', '#3b3b4f', 5.4); solid(c, 'M-22 -30L-19 -3Q0 2 19 -3L22 -30Q0 -25 -22 -30Z', '#e8544a'); fill(c, 'M7 -26Q15 -28 22 -30L19 -3Q13 -1 7 -.6Z', '#b93a3c'); fill(c, 'M-17 -25L-12 -24L-10 -6L-14 -7Z', '#ff9b8a'); solid(c, oval(0, -30, 22, 5), '#f7c9a8'); fill(c, oval(0, -29.4, 17, 3.2), '#c98a5a'); fill(c, oval(-5, -30, 4, 1.6), '#ffd24a'); fill(c, oval(6, -29, 3, 1.4), '#7bc96f'); },
  carton(c) { solid(c, 'M-17 0L-17 -36L-9 -50L11 -50L18 -36L18 0Z', '#fffdf7'); fill(c, 'M8 0L8 -36L4 -50L11 -50L18 -36L18 0Z', '#cfe2ee'); fill(c, 'M-17 -10L-17 -26L8 -26L8 -10Z', '#3aa7dd'); fill(c, 'M8 -10L8 -26L18 -26L18 -10Z', '#2a83b4'); solid(c, box(-10, -56, 22, 8, 1), '#3aa7dd', 2.2); line(c, 'M-17 -36L8 -36L18 -36', '#9fbccd', 2); fill(c, 'M-10 -18Q-5 -25 1 -18Q-5 -11 -10 -18ZM-10 -18L-14 -22L-14 -14Z', '#fff'); },
  banana(c) { solid(c, 'M-2 -13C-12 -14 -22 -9 -26 0C-19 -2 -13 -4 -8 -5C-10 -2 -10 0 -8 1C-4 -2 -1 -4 1 -5C4 -3 9 -1 15 1C15 -2 12 -4 9 -6C15 -6 21 -4 26 -1C24 -9 14 -15 4 -13L5 -19L-1 -19Z', '#ffe05c', 2.4); fill(c, 'M-26 0C-19 -2 -13 -4 -8 -5C-5 -7 -4 -10 -3 -13C-9 -8 -18 -6 -26 0Z', '#e8b52f'); fill(c, 'M26 -1C20 -7 12 -8 5 -12C6 -9 7 -7 9 -6C15 -6 21 -4 26 -1Z', '#e8b52f'); fill(c, box(-1, -20, 6, 3), '#7a5a2a'); },
  flowerpot(c, t) { solid(c, 'M-17 -22L-13 0L13 0L17 -22Z', '#d9743f'); fill(c, 'M5 -22L4 0L13 0L17 -22Z', '#ad5527'); solid(c, box(-21, -28, 42, 9, 3), '#ec8a52'); fill(c, box(5, -28, 16, 9, 3), '#c96a35'); },
  gnome(c) { solid(c, box(-13, -20, 26, 20, 6), '#3a7fd0'); fill(c, box(3, -20, 10, 20, 5), '#2b61a6'); line(c, 'M-13 -9L13 -9', INK, 5); line(c, 'M-13 -9L13 -9', '#7a4a2f', 3); solid(c, 'M-13 -26C-15 -12 -5 -6 0 -4C5 -6 15 -12 13 -26Z', '#fffdf7'); solid(c, oval(0, -28, 9.5, 8), '#ffcfa8', 2.2); solid(c, 'M-15 -30Q-7 -52 5 -60Q9 -44 15 -30Q0 -36 -15 -30Z', '#e8433c'); fill(c, 'M5 -60Q9 -44 15 -30Q10 -32 6 -33Z', '#b92c33'); fill(c, oval(-3.6, -28, 1.4), INK); fill(c, oval(4, -28, 1.4), INK); solid(c, oval(0, -24.6, 3), '#ff9f90', 1.6); solid(c, oval(-8, -1, 7, 4), '#5b3c2a', 2); solid(c, oval(8, -1, 7, 4), '#5b3c2a', 2); },
  can(c) { line(c, 'M-16 -30C-34 -36 -36 -6 -20 -8', INK, 9); line(c, 'M-16 -30C-34 -36 -36 -6 -20 -8', '#2f9c8c', 4); solid(c, 'M16 -8L34 -30L38 -27L20 -2Z', '#3ab8a4'); solid(c, 'M29 -36L43 -27L39 -22L27 -31Z', '#ffd24a', 2.2); solid(c, 'M-21 -30L-18 0L19 0L22 -30Z', '#3ab8a4'); fill(c, 'M8 -30L7 0L19 0L22 -30Z', '#2a8c7d'); solid(c, oval(0, -30, 22, 5), '#56d6c0'); fill(c, oval(0, -29.6, 16, 3), '#1f6b60'); flower(c, -6, -14, 7, '#fff'); },
  chimney(c) { solid(c, box(-20, -40, 40, 42, 1), '#c25a4a'); fill(c, box(7, -40, 13, 42), '#97403a'); for (let r = 0; r < 4; r++) for (let i = 0; i < 3; i++) line(c, new Path2D(`M${-20 + i * 16 + (r % 2 ? 8 : 0)} ${-39 + r * 10}l0 10`), '#8a3a35', 1.8); for (let r = 1; r < 4; r++) line(c, new Path2D(`M-20 ${-39 + r * 10}L20 ${-39 + r * 10}`), '#8a3a35', 1.8); solid(c, box(-24, -48, 48, 10, 2), '#e07a62'); solid(c, box(-9, -56, 18, 9, 2), '#5a4a6e', 2.2); },
  vent(c, t) { solid(c, box(-25, -24, 50, 24, 4), '#8d9ab8'); fill(c, box(6, -24, 19, 24, 4), '#6b7896'); for (let i = 0; i < 4; i++) line(c, new Path2D(`M-19 ${-19 + i * 5}L19 ${-19 + i * 5}`), '#4a5470', 2.4); solid(c, 'M-12 -24L-9 -33L9 -33L12 -24Z', '#a9b6d0', 2.4); at(c, 0, -33, 0, 1, 1, () => { const s = Math.cos(t * 7); solid(c, oval(0, -3, 14, 5), '#c3cee2', 2.2); fill(c, oval(-7 * s, -3, 5 * Math.abs(s) + .5, 3), '#5b6888'); }); },
  crate(c) { solid(c, box(-22, -44, 44, 44, 3), '#d9a35c'); fill(c, box(8, -44, 14, 44, 3), '#b27d3a'); line(c, 'M-20 -31L20 -31M-20 -16L20 -16', '#94612d', 2.4); line(c, 'M-18 -5L18 -39', INK, 10); line(c, 'M-18 -5L18 -39', '#e9bb78', 5.4); solid(c, box(-24, -47, 48, 8, 2), '#e9bb78', 2.4); solid(c, box(-24, -6, 48, 8, 2), '#c98f48', 2.4); },
  barrel(c, t) { solid(c, 'M-19 0Q-25 -25 -19 -50L19 -50Q25 -25 19 0Z', '#e0a52e'); fill(c, 'M7 0Q12 -25 7 -50L19 -50Q25 -25 19 0Z', '#b57a1c'); line(c, 'M-22 -35Q0 -31 22 -35M-22 -14Q0 -10 22 -14', '#5a4a6e', 4.4); solid(c, oval(0, -50, 19, 4.6), '#a8e05f', 2.4); solid(c, new Path2D(`M-16 -50Q-15 ${-36 + Math.sin(t * 2) * 2} -10 -39Q-7 -28 -3 -40Q0 -46 4 -49Z`), '#a8e05f', 1.8); solid(c, 'M0 -32L9 -17L-9 -17Z', '#2a1a3e', 1); fill(c, 'M0 -28.5L5.8 -18.6L-5.8 -18.6Z', '#ffe14d'); fill(c, box(-1, -26, 2, 4.4), INK); fill(c, oval(0, -20, 1.1), INK); },
  pipe(c) { solid(c, box(-26, -30, 52, 30, 4), '#5b8f8a'); fill(c, box(-26, -10, 52, 10, 4), '#3d6a68'); fill(c, box(-24, -27, 48, 5, 2), '#8fc4ba'); solid(c, box(-32, -34, 12, 36, 3), '#6fa8a0'); solid(c, box(20, -34, 12, 36, 3), '#6fa8a0'); for (const x of [-26, 26]) for (const y of [-28, -5]) fill(c, oval(x, y, 2), '#2f5553'); solid(c, oval(0, -32, 8, 4), '#c94f45', 2.2); line(c, 'M0 -32L0 -26', INK, 4); },
  slime(c, t) { const w = Math.sin(t * 3) * 1.4; solid(c, new Path2D(`M-36 1C-38 ${-6 - w} -24 -5 -19 ${-10 - w}C-10 ${-15 + w} 2 ${-8 - w} 10 ${-12 + w}C20 -16 28 -6 34 ${-5 + w}C40 -2 37 2 32 2L-32 2Z`), '#a8e05f', 2.4); fill(c, 'M-34 0Q0 -7 36 0L32 2L-32 2Z', '#79b63c'); solid(c, oval(-14, -11 - w, 3.6), '#c9f28a', 1.8); solid(c, oval(16, -13 + w, 2.6), '#c9f28a', 1.6); fill(c, oval(-20, -7, 5, 1.5), '#e4ffb8'); },
  cheeserock(c) { solid(c, 'M-28 0C-32 -18 -22 -34 -8 -40C6 -46 24 -36 27 -20C30 -8 28 0 26 0Z', '#ffd24a'); fill(c, 'M9 -41C22 -36 26 -28 27 -20C30 -8 28 0 26 0L4 0C16 -12 16 -28 9 -41Z', '#e09f2c'); for (const [x, y, r] of [[-12, -24, 6.4], [4, -11, 4.6], [-18, -8, 3.6], [15, -26, 3.8]]) { fill(c, oval(x, y, r, r * .85), '#c97f1f'); fill(c, oval(x + .8, y + 1, r * .8, r * .62), '#a9620f'); } fill(c, 'M-20 -29Q-14 -36 -6 -38Q-13 -33 -17 -26Z', '#fff0a8'); },
  crater(c) { solid(c, oval(0, 0, 34, 8), '#ffdf70', 2.4); fill(c, oval(0, .4, 27, 5.4), '#b06a14'); fill(c, oval(2, 1.8, 22, 3.6), '#8a4e0c'); fill(c, oval(-24, -3, 7, 1.8, -.2), '#fff3b8'); },
  dish(c, t) { line(c, 'M0 0L0 -22M0 -8L-14 0M0 -8L14 0', INK, 8); line(c, 'M0 0L0 -22M0 -8L-14 0M0 -8L14 0', '#aebad0', 3.6); },
  /* these hang down from above: (0,0) is the lowest point, the rope starts at the top */
  pan(c) {
    line(c, 'M0 -72L0 -44', INK, 13); line(c, 'M0 -72L0 -44', '#6a4a3a', 7.6); solid(c, oval(0, -74, 5, 5), '#8d99ae', 2.2); fill(c, oval(0, -74, 2), INK);
    solid(c, oval(0, -23, 26, 24), '#565a72', 3); fill(c, oval(0, -22, 20.5, 18.5), '#3e4157'); fill(c, 'M-17 -28C-13 -41 6 -43 14 -36C5 -39 -9 -36 -13 -24Z', '#7f86a3'); fill(c, oval(10, -12, 4.6, 2.4, -.5), '#6f7694');
  },
  hive(c) {
    const rows = [[-52, 13, 8], [-43, 20, 9], [-31, 25, 10], [-18, 24, 10], [-7, 16, 8]];
    merged(c, rows.map(([y, w, h], i) => [oval(0, y, w, h), i % 2 ? '#e0a02e' : '#f0b53d']), 2.8);
    for (const [y, w] of rows) line(c, new Path2D(`M${-w * .8} ${y + 4}Q0 ${y + 9} ${w * .8} ${y + 4}`), '#b97a1c', 2.2);
    fill(c, 'M9 -58C24 -50 28 -34 24 -18C21 -8 14 -2 8 -1C20 -14 20 -42 9 -58Z', 'rgba(150,80,10,.28)');
    solid(c, oval(-3, -23, 7.5, 7), '#3b2110', 2.2); solid(c, 'M-9 -58L-20 -66M9 -58L20 -66', '#7a5a2a', 0);
    line(c, 'M-24 -64Q0 -56 24 -66', INK, 10); line(c, 'M-24 -64Q0 -56 24 -66', '#8a6233', 5); solid(c, 'M20 -66C28 -78 40 -72 38 -64C32 -58 24 -60 20 -66Z', '#62c46d', 2);
  },
  bat(c) {
    line(c, 'M-6 -60L-5 -50M6 -60L5 -50', INK, 6); line(c, 'M-6 -60L-5 -50M6 -60L5 -50', '#8a6bd1', 2.6);
    solid(c, 'M0 -56C-18 -56 -24 -42 -21 -28C-19 -20 -12 -16 0 -16C12 -16 19 -20 21 -28C24 -42 18 -56 0 -56Z', '#5b4690');
    solid(c, 'M-3 -55C-22 -58 -30 -38 -22 -17C-18 -22 -15 -22 -12 -17C-9 -22 -6 -24 -3 -21Z', '#7a62b8', 2.4); solid(c, 'M3 -55C22 -58 30 -38 22 -17C18 -22 15 -22 12 -17C9 -22 6 -24 3 -21Z', '#6a52a6', 2.4);
    line(c, 'M-6 -52Q-18 -40 -20 -24M6 -52Q18 -40 20 -24', '#4a3878', 1.8);
    solid(c, 'M-12 -8L-14 6L-3 0Z', '#5b4690', 2.4); solid(c, 'M12 -8L14 6L3 0Z', '#5b4690', 2.4); solid(c, oval(0, -13, 14, 12), '#7a62b8');
    line(c, 'M-9 -13Q-5.5 -16.5 -2 -13M2 -13Q5.5 -16.5 9 -13', INK, 2.2); fill(c, oval(-9, -18, 3, 1.8), '#ff9fc0'); fill(c, oval(9, -18, 3, 1.8), '#ff9fc0'); line(c, 'M-4 -21Q0 -23 4 -21', INK, 1.8); fill(c, 'M-3.6 -21.4L-2.4 -26L-1 -21.8ZM3.6 -21.4L2.4 -26L1 -21.8Z', '#fff');
  },
  tyre(c) {
    const o = oval(0, -28, 29, 28), h = oval(0, -28, 13, 12.6), ring = new Path2D(); ring.addPath(o); ring.addPath(h);
    line(c, o, INK, 5.6); c.fillStyle = '#4a4560'; c.fill(ring, 'evenodd'); line(c, h, INK, 5);
    for (let i = 0; i < 14; i++) { const a = i * TAU / 14; line(c, new Path2D(`M${Math.cos(a) * 24} ${-28 + Math.sin(a) * 23.4}L${Math.cos(a) * 28.4} ${-28 + Math.sin(a) * 27.4}`), '#2f2a44', 3.4); }
    line(c, 'M-17 -39Q-8 -50 6 -48', '#7d7896', 3.4); fill(c, 'M-20 -14Q-16 -4 -10 -7Q-7 6 -3 -4Q2 8 6 -5Q12 2 14 -10Q0 -2 -20 -14Z', '#a8e05f');
  },
  /* somebody's washing, still on its peg */
  wash(c) {
    const shirt = 'M-13 -62Q0 -54 13 -62L30 -50L22 -33L15 -37L16 -3Q8 2 0 -2Q-8 -6 -16 -1L-15 -37L-22 -33L-30 -50Z';
    solid(c, shirt, '#ff8f7a'); clipped(c, shape(shirt), () => { fill(c, 'M4 -70L34 -70L34 10L6 10Q12 -28 4 -70Z', '#e86a58'); for (const y of [-26, -14]) fill(c, box(-34, y, 68, 5.4, 0), '#fff3dc'); });
    line(c, 'M-8.4 -59Q0 -51.6 8.4 -59', INK, 2.6);
    for (const x of [-11, 11]) { solid(c, box(x - 3, -70, 6, 13, 2), '#e9c07a', 2.2); line(c, `M${x - 1} -63.4L${x + 1} -63.4`, INK, 1.6); }
    line(c, 'M-11 -69Q-7 -78 0 -79Q7 -78 11 -69', INK, 4.4); line(c, 'M-11 -69Q-7 -78 0 -79Q7 -78 11 -69', '#d9cbb4', 1.8);
  },
  ufo(c) {
    solid(c, 'M-15 -24C-15 -48 15 -48 15 -24Z', '#a9f0e4', 2.6); solid(c, oval(0, -29, 6.4, 7.4), '#8ddc6f', 2); fill(c, oval(-2.6, -30, 1.7, 2.3), INK); fill(c, oval(2.6, -30, 1.7, 2.3), INK); line(c, 'M-2 -26Q0 -24.6 2 -26', INK, 1.4); c.globalAlpha = .5; fill(c, oval(-7, -36, 3, 5, .5), '#fff'); c.globalAlpha = 1;
    solid(c, 'M-37 -14C-34 -28 34 -28 37 -14C34 -2 -34 -2 -37 -14Z', '#c3cede', 2.8); fill(c, 'M-37 -14C-34 -2 34 -2 37 -14Q0 -6 -37 -14Z', '#8b9bb3'); fill(c, oval(-12, -21, 13, 2.6, -.08), '#eef3f9');
  }
};

/* The hole each mouse is running for. */
function mouseHole(c, t) {
  solid(c, 'M-34 0L-34 -30C-34 -66 34 -66 34 -30L34 0Z', '#c48a4c', 3); fill(c, 'M14 -55C28 -50 34 -42 34 -30L34 0L24 0L24 -30Z', '#94612d');
  solid(c, 'M-23 0L-23 -28C-23 -52 23 -52 23 -28L23 0Z', '#1d1230', 2); c.globalAlpha = .5 + .5 * Math.sin(t * 5); fill(c, oval(-6, -20, 2.4, 3), '#ffe14d'); fill(c, oval(5, -20, 2.4, 3), '#ffe14d'); c.globalAlpha = 1;
  line(c, 'M46 0L46 -44', INK, 8); line(c, 'M46 0L46 -44', '#94612d', 4); solid(c, 'M32 -62L60 -62L70 -52L60 -42L32 -42Z', '#ffd24a', 2.4); fill(c, box(38, -57, 16, 3, 1), '#a9620f'); fill(c, box(38, -50, 11, 3, 1), '#a9620f');
}

/* ---- toys, as icons about 40 units across ---- */
const TOY_ART = {
  yarn(c, spin = 0) { c.save(); c.rotate(spin); solid(c, oval(0, 0, 17), '#ff6f91'); clipped(c, oval(0, 0, 17), () => { fill(c, oval(6, 7, 16), '#e04a72'); fill(c, oval(-2, -2, 14.6), '#ff6f91'); line(c, 'M-18 -4Q0 -16 18 -6M-18 4Q0 -8 18 2M-16 11Q0 0 17 10M-9 -18Q-14 0 -4 18M0 -18Q-6 0 5 18', '#ffb3c6', 2.4); }); c.restore(); line(c, 'M12 12Q24 18 20 8Q17 0 26 2', INK, 5); line(c, 'M12 12Q24 18 20 8Q17 0 26 2', '#ff6f91', 2.4); },
  fish(c, spin = 0) { c.save(); c.rotate(spin); c.lineCap = 'round'; const b = 'M-11 0L12 0M-5 -8L-3 8M1 -8.6L3 8.6M7 -7L8.6 7'; line(c, b, INK, 8.4); line(c, b, '#fffaf0', 3.8); solid(c, 'M10 -9Q24 -9 24 0Q24 9 10 9Q14 0 10 -9Z', '#fffaf0'); solid(c, 'M-9 0L-22 -10Q-17 0 -22 10Z', '#fffaf0'); fill(c, oval(18, -2, 2), INK); c.restore(); },
  hairball(c, spin = 0) { c.save(); c.rotate(spin); const p = new Path2D(); for (let i = 0; i < 26; i++) { const a = i * TAU / 26, r = i % 2 ? 13 : 18.5; i ? p.lineTo(Math.cos(a) * r, Math.sin(a) * r) : p.moveTo(Math.cos(a) * r, Math.sin(a) * r); } p.closePath(); solid(c, p, '#c77f3d'); fill(c, oval(3, 4, 12), '#9c5b24'); fill(c, oval(-2, -2, 10.6), '#c77f3d'); line(c, 'M-10 -3Q-3 -11 6 -7M-8 5Q0 -3 10 2M-3 11Q4 5 9 8', '#f0b070', 2.2); c.restore(); },
  laser(c) { at(c, 0, 0, -.6, 1, 1, () => { solid(c, box(-21, -6, 29, 12, 4), '#5b5478'); fill(c, box(-21, 1, 29, 5, 3), '#433d5c'); solid(c, box(8, -4.6, 8, 9.2, 2), '#cfd8e6', 2.2); solid(c, box(-10, -9, 8, 5, 2), '#ff4d63', 2); fill(c, poly([17, -2], [30, -7], [30, 7], [17, 2]), 'rgba(255,60,80,.45)'); fill(c, oval(18, 0, 3), '#ff4d63'); }); fill(c, oval(16, -14, 3.4), '#fff'); },
  bait(c) { at(c, 0, 1, -.08, 1.5, 1.5, () => cheeseWedge(c)); star(c, 14, -13, 5, '#fff', 1.6, 4); },
  cone(c) { solid(c, 'M-12 0L0 23L12 0Z', '#e6a75a'); line(c, 'M-7 1L4 15M-1 1L8 8M7 1L-4 15M1 1L-8 8', '#b5762c', 1.6); solid(c, 'M-15 1C-20 -8 -13 -13 -11 -13C-10 -23 10 -23 11 -13C14 -13 20 -8 15 1Q0 6 -15 1Z', '#8fe3ff'); fill(c, 'M4 -20C10 -19 10 -15 11 -13C14 -13 20 -8 15 1Q10 3 5 3C11 -4 9 -14 4 -20Z', '#4fb9ea'); fill(c, oval(-5, -12, 3.6, 2.4, -.5), '#fff'); star(c, -13, -18, 4.6, '#fff', 1.6, 6); },
  cuke(c) { at(c, 0, 0, -.65, 1, 1, () => { solid(c, 'M-22 0C-22 -11 -12 -10 0 -10C12 -10 23 -11 23 0C23 11 12 10 0 10C-12 10 -22 11 -22 0Z', '#4fae5b'); fill(c, 'M-22 0C-20 6 -10 5 0 5C12 5 21 6 23 0C23 11 12 10 0 10C-12 10 -22 11 -22 0Z', '#2f7f42'); line(c, 'M-15 -5L13 -5M-13 0L16 0', '#8fdc85', 2.2); for (const x of [-12, -3, 7, 14]) fill(c, oval(x, -2.4, 1.3), '#d8f7b8'); solid(c, oval(23, 0, 3.4), '#d8b04a', 2); }); },
  zap(c) { solid(c, oval(-3, -4, 14, 15.5), '#5aa5f0'); fill(c, oval(-8, -10, 3.4, 5, .5), '#d6ecff'); solid(c, 'M-6 12L0 12L-3 8Z', '#3a7fd0', 2); bolt(c, 10, 6, 13); }
};
/* Toys in flight */
const SHOT_ART = {
  yarn(c, s) { at(c, 0, 0, s.t * 14, s.r / 17, s.r / 17, () => TOY_ART.yarn(c)); },
  fish(c, s) { at(c, 0, 0, s.t * 22, 1, 1, () => TOY_ART.fish(c)); },
  hairball(c, s) { at(c, 0, 0, s.t * 9, s.r / 17, s.r / 17, () => TOY_ART.hairball(c)); },
  bait(c, s) { at(c, 0, s.down ? -8 : 0, s.down ? 0 : s.t * 8, 1.25, 1.25, () => cheeseWedge(c)); }
};
const HAZARD_ART = {
  trap(c) { mousetrap(c); },
  shock(c, z) { const k = Math.min(1, z.t * 6); c.globalAlpha = .95; for (const [x, h, w] of [[0, 30, 15], [16, 19, 11], [-15, 15, 10]]) solid(c, new Path2D(`M${x - w} 1Q${x - w * .3} ${-h * k * .5} ${x - 3} ${-h * k}Q${x + w * .7} ${-h * k * .4} ${x + w} 1Z`), '#f4e3c4', 2.4); c.globalAlpha = 1; fill(c, oval(0, 1, 26, 3), 'rgba(42,26,62,.25)'); },
  wheel(c, z) { c.translate(0, -z.r); cheeseWheel(c, z.r, -z.t * 9); },
  guard(c, z) { c.scale(-1, 1); const k = MOUSE_SIZE.guard * 1.1; c.scale(k, k); drawMouse(c, { type: 'guard', t: z.t + z.id, phase: z.t * 2.6, run: 1, panic: 0, act: 'run', k: 0, hp: 1, hp0: 1, sees: 0 }); },
  blob(c, z) { at(c, 0, 0, z.t * 8, 1, 1, () => { solid(c, 'M12 0C13 8 4 13 -3 12C-11 12 -14 4 -12 -3C-11 -11 -2 -13 4 -11C10 -9 12 -5 12 0Z', '#ffd24a'); fill(c, oval(3, 4, 7, 5), '#eda92c'); fill(c, oval(-4, -4, 2.6), '#e59f2c'); }); },
  clod(c, z) { at(c, 0, 0, z.t * 7, 1, 1, () => { solid(c, 'M13 -1C13 9 4 13 -5 11C-13 9 -14 0 -11 -7C-7 -13 4 -13 9 -9Z', '#8a5a3a'); fill(c, 'M13 -1C13 9 4 13 -5 11C4 9 10 4 9 -9Z', '#64402a'); fill(c, oval(-4, -3, 3, 2), '#b07c56'); solid(c, 'M-9 -9L-12 -17L-5 -11Z', '#62c46d', 1.6); }); },
  star(c, z) { at(c, 0, 0, z.t * 18, 1, 1, () => throwingStar(c, 16)); },
  rocket(c, z) { at(c, 0, 0, Math.atan2(-z.vh, z.vx) + Math.PI, -1, 1, () => { const f = .7 + .3 * Math.sin(z.t * 60); fill(c, new Path2D(`M-13 -5L${-13 - 18 * f} 0L-13 5Z`), '#ffb02e'); fill(c, new Path2D(`M-13 -2.6L${-13 - 10 * f} 0L-13 2.6Z`), '#fff3b0'); solid(c, 'M-13 -7L5 -7Q15 -5 18 0Q15 5 5 7L-13 7Z', '#eef3f9'); fill(c, 'M5 -7Q15 -5 18 0Q15 5 5 7Z', '#ff5f4c'); solid(c, 'M-13 -7L-18 -12L-6 -7Z', '#ff5f4c', 2); solid(c, 'M-13 7L-18 12L-6 7Z', '#ff5f4c', 2); fill(c, oval(-2, 0, 3), '#4cc9f0'); }); }
};
const PICKUP_ART = {
  treat(c, p) { treat(c, 0, Math.sin(p.t * 4 + p.x * .02) * 3, 11, -.15 + Math.sin(p.t * 3 + p.x * .02) * .15); },
  catnip(c, p) { c.translate(0, Math.sin(p.t * 3) * 4); c.globalAlpha = .35 + .15 * Math.sin(p.t * 6); fill(c, oval(0, 0, 25), '#c9ff9a'); c.globalAlpha = 1; for (const a of [-.95, 0, .95]) at(c, 0, 6, a, 1, 1, () => { solid(c, 'M0 0C-9 -8 -7 -20 0 -25C7 -20 9 -8 0 0Z', '#5cc36a', 2.4); line(c, 'M0 -2L0 -20', '#2f8a48', 1.8); }); line(c, 'M0 6L0 16', INK, 6); line(c, 'M0 6L0 16', '#2f8a48', 3); },
  milk(c, p) { c.translate(0, Math.sin(p.t * 3) * 4); c.globalAlpha = .4; fill(c, oval(0, 0, 25), '#fff'); c.globalAlpha = 1; milkBottle(c); }
};
function milkBottle(c) { solid(c, 'M-5 -17L5 -17L5 -9Q12 -5 12 3L12 14Q12 18 8 18L-8 18Q-12 18 -12 14L-12 3Q-12 -5 -5 -9Z', '#fffdf7'); fill(c, 'M3 -9Q12 -5 12 3L12 14Q12 18 8 18L2 18Q7 6 3 -9Z', '#cfe0ec'); solid(c, box(-7, -21, 14, 6, 2), '#3aa7dd', 2.2); heart(c, -2, 5, 5.4); }

/* ---- small round icons used in menus: each fits a 48 x 48 square ---- */
const cup = (c, liquid, body = '#fffdf7') => { line(c, 'M12 -2C24 -5 23 13 9 11', INK, 8); line(c, 'M12 -2C24 -5 23 13 9 11', body, 3.4); solid(c, 'M-16 -6L-12 15Q0 20 10 15L14 -6Z', body); fill(c, 'M4 -5L3 17Q7 17 10 15L14 -6Z', 'rgba(42,26,62,.13)'); solid(c, oval(-1, -7, 15, 5), body); fill(c, oval(-1, -6.4, 12, 3.4), liquid); };
const steam = c => line(c, 'M-7 -14Q-11 -19 -6 -23M2 -14Q-2 -19 3 -23', 'rgba(255,255,255,.9)', 2.6);
const ICONS = {
  /* snacks */
  espresso(c) { cup(c, '#7a4a2b'); fill(c, oval(-1, -6.6, 6, 1.9), '#e9c79b'); steam(c); bolt(c, 14, -14, 8); },
  salmon(c) { at(c, 0, 0, -.4, 1, 1, () => { solid(c, 'M-20 -6Q-10 -12 0 -7Q10 -2 20 -8Q22 2 18 7Q8 12 -2 7Q-12 2 -19 8Q-23 1 -20 -6Z', '#ff8a70'); line(c, 'M-13 -7Q-9 -1 -14 4M-4 -6Q0 0 -5 5M5 -3Q9 2 4 7M14 -5Q17 0 13 6', '#ffd0bf', 2.2); }); },
  catnip(c) { cup(c, '#8fce5a', '#d6f2c0'); steam(c); at(c, 0, 5, 0, .5, .5, () => PICKUP_ART.catnip(c, { t: 0 })); },
  cookies(c) { solid(c, oval(0, 0, 17), '#d9974f'); fill(c, 'M14 -9A17 17 0 0 1 -9 14A19 19 0 0 0 14 -9Z', '#b0702c'); for (const [x, y] of [[-8, -7], [4, -10], [-3, 2], [9, 3], [-10, 6], [2, 11]]) fill(c, oval(x, y, 2.4), '#5a3420'); bolt(c, 11, -11, 10); },
  sardine(c) { solid(c, box(-20, -9, 40, 22, 9), '#cfd8e6'); solid(c, box(-16, -6, 32, 15, 6), '#c94f35', 2); for (const y of [-2, 5]) fill(c, new Path2D(`M-12 ${y}Q-2 ${y - 5} 8 ${y}Q-2 ${y + 5} -12 ${y}ZM7 ${y}L13 ${y - 3}L13 ${y + 3}Z`), '#dfe8f1'); solid(c, 'M8 -10C2 -18 10 -20 9 -26C18 -22 20 -14 15 -9Z', '#ff8a2e', 2.2); fill(c, 'M10 -10C8 -14 12 -16 12 -19C16 -16 16 -12 14 -9Z', '#ffe14d'); },
  milk(c) { milkBottle(c); },
  magnet(c) { at(c, 0, 0, .5, 1, 1, () => { solid(c, 'M-16 -16L-7 -16L-7 2A7 7 0 0 0 7 2L7 -16L16 -16L16 2A16 16 0 0 1 -16 2Z', '#f0443f'); fill(c, 'M7 -16L16 -16L16 2A16 16 0 0 1 4 17Q14 8 7 2Z', '#b92c33'); solid(c, box(-16, -18, 9, 8), '#eef3f9', 2.2); solid(c, box(7, -18, 9, 8), '#eef3f9', 2.2); }); treat(c, 3, -17, 5.5); },
  sticky(c) { solid(c, 'M-14 -2C-14 -16 14 -16 14 -2L14 6Q14 15 10 14Q7 13 7 8Q6 4 4 8L4 14Q3 20 0 20Q-3 20 -3 14L-3 9Q-5 5 -7 8Q-8 13 -11 12Q-14 11 -14 6Z', '#ffc23d'); fill(c, oval(-7, -8, 3, 2, -.5), '#fff3b8'); paw(c, 0, -3, 8, '#8a4e0c'); },
  butter(c) { solid(c, 'M-20 4L-8 -8L20 -8L20 6L8 16L-20 16Z', '#ffe36e'); fill(c, 'M8 4L20 -8L20 6L8 16Z', '#dba93a'); line(c, 'M-20 4L8 4L20 -8M8 4L8 16', '#dba93a', 1.8); solid(c, 'M-10 4L2 -8L8 -8L-4 4Z', '#fffbe0', 1.6); line(c, 'M-22 20Q0 24 22 18', '#fff', 2.4); },
  cream(c) { solid(c, 'M-15 14C-22 6 -14 0 -9 1C-14 -6 -6 -11 -3 -9C-6 -16 2 -22 5 -21C4 -16 9 -13 7 -8C14 -8 15 -1 10 1C18 1 20 9 14 14Z', '#fffdf7'); line(c, 'M-10 8Q0 12 12 6M-5 0Q2 3 8 -2', '#d6dfec', 2.4); solid(c, oval(6, -20, 4), '#ff4d63', 2); solid(c, 'M-16 14L16 14L12 21L-12 21Z', '#3ab8a4', 2.2); },
  lucky(c) { treat(c, -2, 2, 17, -.3); star(c, 13, -12, 7, '#ffe14d', 1.8, 4); star(c, -13, -13, 5, '#ffe14d', 1.6, 4); },
  lunch(c) { solid(c, 'M-18 2C-20 -20 20 -20 18 2Z', '#e8a24c'); for (const [x, y] of [[-8, -9], [0, -12], [8, -9]]) fill(c, oval(x, y, 1.8, 1.2), '#fff3d6'); solid(c, box(-20, 0, 40, 6, 3), '#6fbf58', 2); solid(c, box(-18, 4, 36, 7, 3), '#7a3f26', 2); solid(c, 'M-18 11L18 11Q18 19 10 19L-10 19Q-18 19 -18 11Z', '#e8a24c'); },
  whistle(c) { solid(c, 'M-20 -8L6 -8A12 12 0 1 1 -4 9L-20 2Z', '#ffcb3d'); fill(c, oval(4, 5, 6), '#c98a1f'); solid(c, oval(4, 5, 3), '#fff', 1.4); line(c, 'M8 -13L10 -20M15 -11L20 -17', '#fff', 2.6); },
  idol(c) { at(c, 0, 2, 0, 1.55, 1.55, () => cheeseWedge(c)); star(c, 14, -13, 7, '#fff3b8', 1.8, 4); star(c, -14, -10, 5, '#fff3b8', 1.6, 4); },
  /* modifiers */
  turbo(c) { fill(c, 'M-22 -8L-6 -8M-22 0L-8 0', '#fff'); line(c, 'M-22 -9L-10 -9M-24 0L-12 0M-22 9L-10 9', '#fff', 3); at(c, 4, 13, 0, .72, .72, () => drawMouse(c, { type: 'dash', t: .3, phase: .2, run: 1, panic: 0, act: 'sprint', k: 0, hp: 1, hp0: 1 })); },
  clutter(c) { at(c, -9, 13, -.15, .62, .62, () => PROP_ART.pot(c)); at(c, 11, 15, .1, .6, .6, () => PROP_ART.banana(c)); at(c, 8, 0, .2, .4, .4, () => PROP_ART.crate(c)); },
  belly(c) { at(c, 0, 19, 0, .42, .42, () => drawCatSit(c, { fur: 'marmalade', fat: 1.7, t: 0, mood: 'smug' })); },
  dark(c) { solid(c, oval(0, 0, 18), '#2b2454'); fill(c, 'M4 -13A13 13 0 1 0 12 7A11 11 0 1 1 4 -13Z', '#ffe58a'); star(c, 8, -6, 3.4, '#fff', 0, 4); star(c, 12, 4, 2.4, '#fff', 0, 4); },
  floaty(c) { solid(c, oval(-3, 5, 14), '#ffd84d'); fill(c, oval(-7, 1, 3), '#dba12c'); fill(c, oval(2, 9, 4), '#dba12c'); fill(c, oval(3, 0, 2), '#dba12c'); line(c, 'M14 2L14 -17M7 -11L14 -18L21 -11', INK, 8); line(c, 'M14 2L14 -17M7 -11L14 -18L21 -11', '#fff', 3.6); },
  bare(c) { solid(c, oval(0, 0, 18), '#fff3df'); paw(c, 0, 1, 13, '#e8607c'); },
  mirror(c) { solid(c, box(-13, -20, 26, 34, 12), '#ffcb3d'); fill(c, box(-9, -16, 18, 26, 9), '#bfefff'); fill(c, poly([-6, 8], [5, -14], [9, -12], [-2, 9]), '#fff'); line(c, 'M0 14L0 21M-8 21L8 21', INK, 6); line(c, 'M0 14L0 20M-7 21L7 21', '#ffcb3d', 2.6); },
  crowd(c) { for (const [x, y, k] of [[-11, 6, .52], [11, 6, .52], [0, 14, .62]]) at(c, x, y, 0, k, k, () => { solid(c, oval(-13, -18, 11), '#b9a899'); solid(c, oval(13, -18, 11), '#b9a899'); fill(c, oval(-13, -18, 6), '#f4aaa8'); fill(c, oval(13, -18, 6), '#f4aaa8'); solid(c, oval(0, 0, 18, 16), '#b9a899'); fill(c, oval(-6, -3, 2.8, 3.6), INK); fill(c, oval(6, -3, 2.8, 3.6), INK); solid(c, oval(0, 5, 3.4, 2.8), '#ff7f92', 1.8); }); },
  tough(c) { solid(c, 'M-18 6C-18 -18 18 -18 18 6Z', '#ffcf3f'); fill(c, 'M6 -11C14 -8 18 -2 18 6L10 6Z', '#e2a02b'); solid(c, box(-4, -16, 8, 20, 3), '#ffe48a', 2); solid(c, box(-22, 4, 44, 7, 3), '#ffcf3f'); },
  onelife(c) { heart(c, 0, 0, 18); line(c, 'M2 -12L-4 -4L4 2L-2 11', INK, 5); line(c, 'M2 -12L-4 -4L4 2L-2 11', '#fff', 2); },
  /* training */
  paws(c) { solid(c, oval(0, 0, 18), '#f8993f'); paw(c, 0, 1, 13.5, '#fff3df'); },
  legs(c) { line(c, 'M-20 -10L-9 -10M-22 -1L-12 -1M-20 8L-10 8', '#fff', 3); solid(c, 'M-4 -20L9 -20L8 -4Q18 0 20 8Q20 14 15 14L-5 14Q-8 6 -4 -4Z', '#f8993f'); solid(c, 'M8 2Q18 1 20 8Q20 14 15 14L4 14Q2 6 8 2Z', '#fff3df', 2); line(c, 'M11 13.6L11 9M16 13L16 9', INK, 1.6); },
  lungs(c) { line(c, 'M0 -20L0 -6', INK, 8); line(c, 'M0 -20L0 -6', '#ffd1da', 3.6); solid(c, 'M-3 -8C-3 -14 -10 -15 -14 -6C-19 4 -19 16 -12 16C-6 16 -3 12 -3 6Z', '#ff8fa3'); solid(c, 'M3 -8C3 -14 10 -15 14 -6C19 4 19 16 12 16C6 16 3 12 3 6Z', '#ff8fa3'); fill(c, 'M14 -6C19 4 19 16 12 16C16 8 15 0 10 -10Z', '#d95f7a'); line(c, 'M-7 -2Q-10 4 -11 10M7 -2Q10 4 11 10', '#ffd1da', 2.2); },
  pounce(c) { line(c, 'M-18 12Q0 -26 16 4', INK, 8); c.setLineDash([5, 5]); line(c, 'M-18 12Q0 -26 16 4', '#fff', 3.4); c.setLineDash([]); solid(c, 'M8 2L22 0L16 14Z', '#ff5f4c', 2.2); paw(c, -16, 12, 7, '#fff3df'); },
  toys(c) { at(c, 0, 0, 0, .8, .8, () => TOY_ART.yarn(c)); line(c, 'M-14 -14A20 20 0 0 1 14 -14M14 -14L15 -21M14 -14L7 -15', INK, 7); line(c, 'M-14 -14A20 20 0 0 1 14 -14M14 -14L15 -21M14 -14L7 -15', '#fff', 3); },
  appetite(c) { treat(c, -7, -8, 7.5, -.5); treat(c, 7, -9, 7.5, .5); treat(c, 0, -14, 7.5, .1); solid(c, 'M-20 -4L-14 15Q0 19 14 15L20 -4Z', '#3aa7dd'); fill(c, 'M8 -4L6 17Q11 16.4 14 15L20 -4Z', '#2a7fb0'); solid(c, oval(0, -4, 20, 4.4), '#6fcbf2', 2.2); paw(c, 0, 7, 5.6, '#fff'); },
  /* helpers */
  kitten(c) { at(c, 0, 4, 0, .74, .74, () => drawHead(c, FUR.smoky, { fur: 'smoky', fat: 0, turn: 0, t: .3, mood: 'happy' })); },
  vacuum(c) { drawVacuum(c, 0, 0, 1); },
  gang(c) { at(c, -8, 5, 0, .56, .56, () => drawHead(c, FUR.midnight, { fur: 'midnight', fat: .3, turn: .4, t: .3, mood: 'smug', face: 'patch' })); at(c, 10, 9, 0, .52, .52, () => drawHead(c, FUR.calico, { fur: 'calico', fat: .1, turn: 0, t: .3, mood: 'smug', hat: 'none' })); },
  cafe(c) { cup(c, '#8a5a3a'); heart(c, -1, -6.4, 4, '#ffe9d0', '#e9c79b'); steam(c); paw(c, -1, 6, 6, '#e8607c'); },
  /* rewards */
  pat(c) { at(c, 0, 0, -.2, 1, 1, () => { solid(c, 'M-12 18C-18 8 -20 0 -17 -3C-14 -5 -12 0 -10 3L-11 -13C-11 -18 -5 -18 -5 -13L-3 -2L-2 -17C-1 -22 5 -21 4 -16L4 -2L8 -14C10 -18 15 -16 14 -12L10 2L15 -5C18 -8 22 -5 19 -1L11 14L10 19Z', '#c98a62'); }); },
  kibble(c) { solid(c, 'M-20 0L-14 15Q0 19 14 15L20 0Z', '#e8544a'); fill(c, 'M8 0L6 17Q11 16.4 14 15L20 0Z', '#b93a3c'); for (const [x, y] of [[-10, -3], [-3, -7], [4, -4], [10, -2], [0, -1], [-6, 0], [6, -9]]) solid(c, oval(x, y, 4, 3.2), '#b0702c', 1.6); solid(c, 'M-20 0Q0 6 20 0L19 4Q0 10 -19 4Z', '#ff7a6a', 2); },
  tuna(c) { solid(c, 'M-20 -4L-20 9Q0 19 20 9L20 -4Z', '#3aa7dd'); fill(c, 'M7 1L7 14Q16 12 20 9L20 -4Z', '#2a7fb0'); fill(c, 'M-13 6Q-6 0 1 6Q-6 12 -13 6ZM-13 6L-17 2L-17 10Z', '#fff'); solid(c, oval(0, -5, 20, 7), '#dfe8f1'); fill(c, oval(0, -5, 15, 4.6), '#ff9f8a'); fill(c, oval(-3, -6, 6, 1.6), '#ffd0bf'); solid(c, 'M4 -9C14 -26 26 -20 20 -8Q12 -10 4 -9Z', '#dfe8f1', 2.2); line(c, 'M17 -15L22 -20', '#8b9bb3', 2.4); },
  feast(c) { solid(c, oval(0, 11, 24, 7), '#eef3f9'); fill(c, oval(0, 11, 19, 4.4), '#cfdae8'); solid(c, 'M-15 9C-16 -10 -2 -14 6 -10C15 -6 16 4 14 9Z', '#d98841'); fill(c, 'M6 -10C15 -6 16 4 14 9L6 9C12 2 11 -5 6 -10Z', '#ad5f22'); limb(c, 'M-12 0L-20 -7', '#fff7ea', 4.4, 2); solid(c, oval(-21, -9, 3), '#fff7ea', 1.8); solid(c, oval(16, 7, 4), '#ff4d63', 1.8); solid(c, oval(-15, 9, 3.6), '#7bc96f', 1.8); star(c, 13, -15, 5.4, '#ffe14d', 1.6, 4); star(c, -8, -18, 4.4, '#ffe14d', 1.6, 4); }
};
const ICON_ALIAS = { bellyTrain: 'appetite' };

function drawVacuum(c, x, t, k = 1) { at(c, x, 0, 0, k, k, () => { solid(c, 'M-20 8C-20 -4 -14 -8 0 -8C14 -8 20 -4 20 8L18 12L-18 12Z', '#4a4560'); fill(c, 'M-20 8L20 8L18 12L-18 12Z', '#2f2b44'); solid(c, oval(0, -6, 15, 4.6), '#6d668c', 2); solid(c, oval(0, -8.6, 5, 2.4), Math.sin((t || 0) * 6) > -.3 ? '#5dffb0' : '#2d6b5a', 1.6); fill(c, box(9, 0, 7, 3, 1.5), '#ff6a55'); line(c, 'M-17 12L-20 16M-12 12L-13 16', '#ffd24a', 2.4); }); }

/* Draws any menu icon in a 48 x 48 box centred on (0,0). */
function drawIcon(c, id) {
  if (TOY_ART[id]) { TOY_ART[id](c); return; }
  if (ICONS[id]) ICONS[id](c);
}
