/* ------------------------------------------------------------------
   11. SHADRACK, the fox of Shadrack Games
   ------------------------------------------------------------------ */
const FOX = { fur: '#f0682e', light: '#ff9152', dark: '#c4471d', cream: '#fff1dc', creamDark: '#efd3b3', sock: '#3b2350', sockLight: '#5a3a78', jacket: '#2f2a68', jacketLight: '#4a43a0', lining: '#27b8b2' };

/* Head seen from the front. (0,0) is between the eyes. */
function foxEars(c, o = {}) {
  for (const s of [-1, 1]) at(c, s * 46, -52, s * (o.ear || 0), s, 1, () => {
    const cut = s > 0, ear = shape(cut ? 'M-34 14L22 -84L30 -56L21 -50L33 -42Q42 -8 30 26Z' : 'M-34 14L22 -84Q46 -26 30 26Z');
    solid(c, ear, FOX.fur, 3.4); clipped(c, ear, () => { fill(c, 'M-30 -100L70 -100L70 -43Q30 -39 -20 -60Z', FOX.sock); fill(c, 'M33 -43Q42 -10 26 30L46 30L56 -43Z', FOX.dark); });
    fill(c, 'M-12 10L15 -46Q26 -14 18 18Z', '#7a2f3f'); fill(c, 'M-4 12L13 -26Q19 -4 14 18Z', '#ffb59a');
  });
}
const FOX_HEAD = 'M0 -74C40 -78 70 -56 79 -20L104 8L84 14L95 36L68 38C50 62 24 80 0 86C-24 80 -50 62 -68 38L-95 36L-84 14L-104 8L-79 -20C-70 -56 -40 -78 0 -74Z';
function foxHead(c, o = {}) {
  foxEars(c, o);
  const head = shape(FOX_HEAD); solid(c, head, FOX.fur, 3.4);
  clipped(c, head, () => {
    fill(c, 'M34 -90C70 -60 74 -20 60 6L120 10L120 -90Z', FOX.dark);
    /* cream cheeks and chin, with the red running down to the nose */
    fill(c, 'M-112 4C-84 -4 -52 -2 -30 14C-22 20 -16 30 -13 42L13 42C16 30 22 20 30 14C52 -2 84 -4 112 4L112 100L-112 100Z', FOX.cream); fill(c, 'M40 60C70 40 78 20 74 2L120 0L120 100L10 100Q28 78 40 60Z', FOX.creamDark);
  });
  /* the quiff */
  solid(c, 'M-34 -62C-30 -98 6 -116 46 -104C36 -100 32 -95 32 -89C42 -90 50 -87 55 -80C38 -82 24 -76 16 -62Q-8 -72 -34 -62Z', FOX.light, 3.2); fill(c, 'M-20 -68C-14 -90 8 -102 32 -101C14 -94 2 -84 -4 -68Z', '#ffb27c');
  foxEyes(c, o);
  /* nose and the crooked smile */
  solid(c, 'M-15 37Q0 30 15 37Q12 53 0 55Q-12 53 -15 37Z', INK, 1.4); fill(c, oval(-4.6, 39.6, 4.8, 2.6, -.2), 'rgba(255,255,255,.75)');
  const g = o.grin === undefined ? 1 : o.grin; c.lineCap = 'round'; c.lineJoin = 'round';
  /* with the shades low, the corner of his mouth has to stay below them */
  const x = 26 + 16 * g, y = o.low ? 59 : 62 - 12 * g;
  if (g > .3) { const [x0, y0, x1, y1, tx, ty] = o.low ? [17, 68.4, 27, 68, 22.6, 78.5] : [x * .5, 68 - 2 * g, x * .5 + 9, 66 - 3 * g, x * .5 + 5.4, 76 - g]; fill(c, poly([x0, y0], [x1, y1], [tx, ty]), '#fff'); line(c, new Path2D(`M${x0} ${y0}L${tx} ${ty}L${x1} ${y1}`), INK, 2.4); }
  line(c, new Path2D(`M0 55L0 62M-20 63Q-8 70 0 64Q${x * .6} ${74 - (o.low ? 0 : 2 * g)} ${x} ${y}`), INK, 3.8); if (!o.low) line(c, new Path2D(`M${x - 5} ${y - 6}Q${x + 5} ${y - 2} ${x + 4} ${y + 7}`), INK, 3);
}
/* lid 0 = wide open, 1 = shut. look -1 to 1. */
function foxEyes(c, o = {}) {
  const lid = o.lid === undefined ? .5 : o.lid, look = o.look || 0;
  for (const s of [-1, 1]) at(c, s * 37, -10, 0, s, 1, () => {
    const eye = shape('M-22 9C-15 -11 7 -18 25 -10C24 6 10 16 -4 16C-13 16 -19 14 -22 9Z');
    const shut = s < 0 && o.wink ? 1 : lid;
    if (shut > .95) { line(c, 'M-22 7Q2 18 25 -4', INK, 4.6); return; }
    solid(c, eye, '#fff6d2', 2.8);
    clipped(c, eye, () => { const ex = s * look * 9 + 1; fill(c, oval(ex, 0, 11.4, 13), '#1f9f9a'); fill(c, oval(ex, 2, 8.4, 9.6), '#39d6c4'); fill(c, oval(ex, 0, 3.4, 10.4), INK); fill(c, oval(ex - 4 * s, -1 + 7 * shut, 2.6, 2.8), '#fff');
      const drop = -26 + 28 * shut; fill(c, new Path2D(`M-40 -40L40 -40L40 ${drop + 2}Q4 ${drop - 3} -40 ${drop + 15}Z`), s > 0 ? FOX.dark : '#d9551f'); c.lineCap = 'butt'; line(c, new Path2D(`M-40 ${drop + 15}Q4 ${drop - 3} 40 ${drop + 2}`), INK, 4.4); });
    if (!o.bare) { c.lineCap = 'round'; line(c, s > 0 ? 'M-17 -26Q6 -40 28 -30' : 'M-20 -17Q4 -30 28 -25', INK, 6.4); }
  });
}
/* The shades. (0,0) is the same point as for the head. shine 0 to 1 sweeps across. */
function foxShades(c, o = {}) {
  const lens = 'M-75 -31L-9 -29C-8 -2 -20 17 -42 17C-66 17 -76 -4 -75 -31Z';
  c.lineJoin = 'round'; c.lineCap = 'round';
  line(c, 'M-76 -24L-93 -15M76 -24L93 -15', INK, 7); line(c, 'M-13 -22Q0 -29 13 -22', INK, 8.4);
  for (const s of [-1, 1]) at(c, 0, 0, 0, -s, 1, () => {
    const p = shape(lens); line(c, p, INK, 9); fill(c, p, gradient(c, 0, -32, 0, 18, '#15224a', '#1a6f86', '#3fe0d2'));
    clipped(c, p, () => { c.globalAlpha = .9; const q = o.shine === undefined ? .3 : o.shine, base = -110 + q * 170; for (const [dx, w] of [[0, 9], [15, 4]]) { const x = (s < 0 ? base + dx : -(base + dx) - 84); fill(c, s < 0 ? poly([x, 24], [x + w, 24], [x + w + 30, -40], [x + 30, -40]) : poly([x + 30, 24], [x + 30 + w, 24], [x + w, -40], [x, -40]), 'rgba(255,255,255,.82)'); } c.globalAlpha = 1; });
    line(c, 'M-75 -31L-9 -29', INK, 8);
  });
}
/* Shoulders in a jacket with the collar up. */
function foxBody(c) {
  const coat = shape('M-112 210C-118 138 -92 104 -48 92L48 92C92 104 118 138 112 210Z'); solid(c, coat, FOX.jacket, 3.4);
  clipped(c, coat, () => { fill(c, 'M40 80C96 100 124 140 116 220L62 220Q84 140 40 80Z', '#231e52'); fill(c, 'M-104 150C-96 118 -78 104 -58 100L-62 108C-82 116 -92 132 -96 156Z', FOX.jacketLight); });
  solid(c, 'M-20 70L20 70L30 118L20 114L12 142L2 132L-8 150L-14 126L-28 124Z', FOX.cream, 3); fill(c, 'M10 72L20 70L30 118L20 114L12 142Z', FOX.creamDark);
  for (const s of [-1, 1]) at(c, 0, 0, 0, s, 1, () => { solid(c, 'M20 92C40 84 56 66 62 40C82 54 90 78 82 104C70 126 46 150 26 172C32 140 30 114 20 92Z', FOX.jacket, 3.4); fill(c, 'M30 96C48 88 60 74 65 54C74 66 77 82 72 98C62 114 48 130 36 144C38 124 36 108 30 96Z', FOX.lining); });
}
/* A paw hooked over the edge of something. */
function foxPaw(c) { solid(c, 'M-25 22C-31 -2 -24 -20 -10 -21C-5 -26 5 -26 9 -21C23 -21 31 -2 25 22Q0 30 -25 22Z', FOX.sock, 3.2); fill(c, 'M-18 -4C-18 -14 -12 -17 -7 -16C-10 -10 -12 -6 -12 2Z', FOX.sockLight); c.lineCap = 'round'; line(c, 'M-9 24L-9 4M8 24L8 4', INK, 3.4); }
/* The tail that runs under the name, tip on the left. About 330 wide, middle at (0,0). */
function foxTail(c) {
  const t = shape('M150 -84C204 -72 214 -22 172 8C142 28 96 32 40 31C-10 31 -62 38 -104 32C-134 27 -158 12 -190 -14C-164 -12 -148 -16 -132 -22C-98 -36 -46 -34 6 -32C58 -31 104 -26 132 -40C152 -51 152 -68 150 -84Z');
  solid(c, t, FOX.fur, 3.4);
  clipped(c, t, () => { fill(c, 'M-190 40L220 40L220 -60C206 -14 160 14 100 16C40 16 -40 20 -90 20C-120 18 -136 12 -150 4Z', FOX.dark); fill(c, 'M-200 -40L-106 -40L-114 -24L-96 -12L-116 2L-98 14L-118 24L-108 44L-200 44Z', FOX.cream); fill(c, 'M-190 40L-108 40L-118 24L-104 16C-130 14 -150 8 -170 -4Z', FOX.creamDark); });
}
/* The name. Slanted, so it looks as if it's up to something. */
/* One letter of the name at a time, each where it belongs. */
function foxLetter(c, i, size, text = 'SHADRACK', o = {}) {
  const weight = o.weight || 32, edge = o.edge || 15, k = size / 100, word = setWord(text, weight, o.gap === undefined ? 5 : o.gap), [p, x] = word.letters[i];
  c.save(); c.transform(1, 0, -.16, 1, 0, 0); c.scale(k, k); c.translate(-word.width / 2 + x, -100); c.lineCap = 'round'; c.lineJoin = 'round';
  if (o.pass !== 'face') { c.strokeStyle = INK; c.lineWidth = weight + edge * 2; c.save(); c.translate(0, o.drop || 11); c.stroke(p); c.restore(); c.stroke(p); }
  if (o.pass !== 'edge') { c.strokeStyle = o.color || '#fff'; c.lineWidth = weight; c.stroke(p); }
  c.restore();
}
function foxName(c, size, o = {}) { c.save(); c.transform(1, 0, -.16, 1, 0, 0); chonk(c, 'SHADRACK', 0, 0, size, o.color || '#fff', { weight: 32, edge: 15, drop: 11, gap: 5, shine: false }); c.restore(); }
const FOX_NAME = [0, 212, 57], FOX_GAMES = [12, 266, 25], FOX_PAWS = [[-124, 128], [124, 128]];
function foxGames(c, i, pass) { foxLetter(c, i, FOX_GAMES[2], 'GAMES', { weight: 30, edge: 13, drop: 6, gap: 14, color: '#fff1dc', pass }); }
function foxLogo(c, o = {}) {
  foxBody(c); at(c, 0, 0, o.tilt || 0, 1, 1, () => { foxHead(c, o); if (o.shades !== undefined) at(c, 0, o.shades, 0, 1, 1, () => foxShades(c, o)); });
  at(c, 0, 258, 0, 1, 1, () => foxTail(c));
  for (const pass of ['edge', 'face']) at(c, FOX_NAME[0], FOX_NAME[1], 0, 1, 1, () => { for (let i = 0; i < 8; i++) foxLetter(c, i, FOX_NAME[2], 'SHADRACK', { pass }); });
  for (const pass of ['edge', 'face']) at(c, FOX_GAMES[0], FOX_GAMES[1], 0, 1, 1, () => { for (let i = 0; i < 5; i++) foxGames(c, i, pass); });
  FOX_PAWS.forEach(([x, y], i) => at(c, x, y, 0, i ? -1 : 1, 1, () => foxPaw(c)));
}
/* A long thin twinkle. */
function foxGleam(c) { fill(c, 'M0 -34Q2.6 -2.6 34 0Q2.6 2.6 0 34Q-2.6 2.6 -34 0Q-2.6 -2.6 0 -34Z', '#fff'); fill(c, oval(0, 0, 4.4), '#fff'); }
