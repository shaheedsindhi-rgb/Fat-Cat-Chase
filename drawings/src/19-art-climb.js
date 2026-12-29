/* ------------------------------------------------------------------
   SHELVES, WHAT STANDS ON THEM, AND THINGS THAT THROW YOU UP
   A shelf is a strip with its top at y = 0, made of a left end (40 wide),
   a middle that repeats (80) and a right end (40).
   ------------------------------------------------------------------ */
const LEDGE_ART = {
  kitchen(c, x0, x1, end) {
    const b = box(x0, 0, x1 - x0, 15, end ? 4 : 0); solid(c, b, '#d9954f', 2.6); clipped(c, b, () => { fill(c, box(x0, 0, x1 - x0, 5), '#f6c98a'); fill(c, box(x0, 11, x1 - x0, 5), '#b06f33'); for (let x = Math.floor(x0 / 40) * 40; x < x1; x += 40) { line(c, new Path2D(`M${x + 8} 8L${x + 26} 8`), 'rgba(140,80,30,.45)', 1.4); } });
    c.save(); const lace = new Path2D(); for (let x = Math.floor(x0 / 20) * 20; x < x1; x += 20) if (x >= x0 - 1 && x + 20 <= x1 + 1) { lace.moveTo(x, 15); lace.arc(x + 10, 15, 10, Math.PI, 0, true); lace.closePath(); } solid(c, lace, '#fff7ea', 1.8); for (let x = Math.floor(x0 / 20) * 20; x < x1; x += 20) if (x >= x0 - 1 && x + 20 <= x1 + 1) fill(c, oval(x + 10, 19, 2.2), '#ff7a66'); line(c, new Path2D(`M${x0 + (end ? 2 : -9)} 15.4L${x1 - (end ? 2 : -9)} 15.4`), INK, 2.4); c.restore();
  },
  garden(c, x0, x1, end) {
    const b = box(x0, 0, x1 - x0, 14, end ? 5 : 0); solid(c, b, '#c98f55', 2.6); clipped(c, b, () => { fill(c, box(x0, 0, x1 - x0, 4.4), '#eec38b'); fill(c, box(x0, 10, x1 - x0, 5), '#9c6634'); line(c, new Path2D(`M${x0} 7L${x1} 7`), 'rgba(120,70,30,.35)', 1.3); });
    for (let x = Math.floor(x0 / 40) * 40; x < x1; x += 40) for (const [dx, y, r, k, col] of [[6, 15, .5, 1, '#5cb85c'], [16, 20, -.4, .8, '#7fd06f'], [27, 14, .2, .9, '#4aa552']]) if (x + dx > x0 + 4 && x + dx < x1 - 4) at(c, x + dx, y, r, k, k, () => { solid(c, 'M0 -4C-9 0 -8 10 0 15C8 10 9 0 0 -4Z', col, 1.7); line(c, 'M0 -1L0 11', 'rgba(20,70,40,.45)', 1.2); });
  },
  roofs(c, x0, x1, end) {
    const b = box(x0, 0, x1 - x0, 13, end ? 3 : 0); solid(c, b, '#6f7cab', 2.6); clipped(c, b, () => { fill(c, box(x0, 0, x1 - x0, 4), '#aab8e6'); fill(c, box(x0, 9.4, x1 - x0, 5), '#4c5784'); });
    for (let x = Math.floor(x0 / 20) * 20; x < x1; x += 20) if (x + 10 > x0 + 5 && x + 10 < x1 - 5) { line(c, new Path2D(`M${x + 10} 13L${x + 10} 27`), INK, 5); line(c, new Path2D(`M${x + 10} 13L${x + 10} 27`), '#7f8cbd', 2); }
    line(c, new Path2D(`M${x0 + (end ? 3 : -9)} 27L${x1 - (end ? 3 : -9)} 27`), INK, 7); line(c, new Path2D(`M${x0 + (end ? 3 : -9)} 27L${x1 - (end ? 3 : -9)} 27`), '#6f7cab', 2.8);
  },
  sewer(c, x0, x1, end) {
    const b = box(x0, 0, x1 - x0, 25, end ? 3 : 0); solid(c, b, '#4f9d95', 2.6); clipped(c, b, () => { fill(c, box(x0, 0, x1 - x0, 9), '#7cc7ba'); fill(c, box(x0, 3, x1 - x0, 3), '#c4efe2'); fill(c, box(x0, 17, x1 - x0, 9), '#35726f'); });
    const ring = x => { const r = box(x - 5, -3.4, 10, 32, 2.6); solid(c, r, '#c0785e', 2.2); clipped(c, r, () => { fill(c, box(x - 5, -4, 10, 11), '#e6a283'); fill(c, box(x - 5, 18, 10, 12), '#8f5140'); }); };
    if (end) { ring(end < 0 ? x0 + 6 : x1 - 6); } else ring(40);
    if (!end) { solid(c, 'M58 25Q59 38 63 42Q68 38 69 25Z', '#a8e05f', 1.8); fill(c, 'M57 22L70 22L70 26L57 26Z', '#a8e05f'); }
  },
  moon(c, x0, x1, end) {
    const L = end < 0, R = end > 0, p = new Path2D(); p.moveTo(L ? x0 + 9 : x0 - 9, 0); p.lineTo(R ? x1 - 9 : x1 + 9, 0);
    if (R) p.quadraticCurveTo(x1 + 1, 3, x1 - 5, 15); else p.lineTo(x1 + 9, 17);
    const n = Math.round((x1 - x0) / 20); for (let i = n; i > 0; i--) { const a = x0 + i * 20 - (i === n && R ? 6 : 0), z = x0 + (i - 1) * 20 + (i === 1 && L ? 6 : 0), dp = [24, 19, 28, 21][((i % 4) + 4) % 4]; if (!R && !L || true) p.quadraticCurveTo((a + z) / 2, dp + 6, z, 17); }
    if (L) p.quadraticCurveTo(x0 - 1, 4, x0 + 9, 0); else p.lineTo(x0 - 9, 17);
    p.closePath(); solid(c, p, '#ffcf45', 2.6); clipped(c, p, () => { fill(c, box(x0 - 10, 0, x1 - x0 + 20, 5), '#fff0a0'); fill(c, box(x0 - 10, 15, x1 - x0 + 20, 20), '#e9a92b'); for (const [x, y, rx] of [[14, 10, 5], [32, 14, 3.4], [55, 9.6, 6], [71, 15, 3.6]]) if (x > x0 + 6 && x < x1 - 6) { fill(c, oval(x, y, rx, rx * .7), '#c98518'); fill(c, oval(x + .8, y + 1, rx * .72, rx * .46), '#a86a10'); } });
  }
};
/* what holds it up: scenery, so without an outline. From y = 10 down to the floor or the wall */
const PROP_UP = {
  kitchen(c) { fill(c, 'M-4 12L4 12L4 44L-4 44Z', '#9b6a3d'); fill(c, 'M4 16L30 16L30 21Q12 24 9 42L4 42Z', '#b98350'); },
  garden(c) { fill(c, box(-5, 8, 10, 92), '#a87847'); fill(c, box(-5, 8, 3.6, 92), '#c4925d'); fill(c, 'M-14 100Q-6 88 0 96Q8 86 14 100Z', '#3f9a4e'); },
  roofs(c) { fill(c, 'M-3 26L3 26L3 96L-3 96Z', '#3b3566'); fill(c, 'M3 30L30 30L30 34L8 60L3 60Z', '#3b3566'); },
  sewer(c) { for (let i = 0; i < 6; i++) { line(c, oval(0, 34 + i * 11, 3.4, 5.6), '#5b6b8c', 2.4); } },
  moon(c) { for (const [x, y, r] of [[-10, 40, 4], [8, 52, 3], [-2, 66, 2]]) fill(c, oval(x, y, r, r * .8), '#c4a1ff'); }
};

const KNOCK_ART = {
  cup(c) { line(c, 'M8 -17Q19 -18 17 -9Q15 -3 7 -4', INK, 7); line(c, 'M8 -17Q19 -18 17 -9Q15 -3 7 -4', '#ff7a66', 3); solid(c, 'M-11 -21L11 -21L9 0L-9 0Z', '#ff6a55', 2.4); fill(c, 'M4 -21L11 -21L9 0L4 0Z', '#cf4334'); fill(c, 'M-2 -7C-9 -12 -6 -17 -2 -13.6C2 -17 5 -12 -2 -7Z', '#fff'); },
  vase(c) { flower(c, -4, -33, 7, '#ff8fb1'); flower(c, 7, -30, 6, '#ffd84d', '#ff8a2e'); solid(c, 'M-6 -24L6 -24Q4 -19 10 -13Q12 -4 6 0L-6 0Q-12 -4 -10 -13Q-4 -19 -6 -24Z', '#4aa8e8', 2.4); fill(c, 'M3 -23Q2 -19 8 -13Q10 -4 4 0L6 0Q12 -4 10 -13Q4 -19 6 -24Z', '#2f7fc4'); line(c, 'M-9 -9Q0 -5 9 -9', '#dff3ff', 2.4); },
  jar(c) { solid(c, box(-11, -22, 22, 22, 5), '#cdeefa', 2.4); clipped(c, box(-11, -22, 22, 22, 5), () => { fill(c, box(-11, -15, 22, 16), '#e8743b'); fill(c, box(4, -22, 7, 22), 'rgba(120,40,30,.25)'); }); solid(c, box(-12, -27, 24, 7, 2.5), '#ffd84d', 2.2); solid(c, box(-7, -13, 14, 8, 2), '#fff7ea', 1.4); },
  plant(c) { for (const a of [-.75, -.25, .3, .8]) at(c, 0, -13, a, 1, 1, () => solid(c, 'M0 0C-7 -8 -5 -18 0 -23C5 -18 7 -8 0 0Z', '#5cc36a', 2)); solid(c, 'M-10 -14L10 -14L7 0L-7 0Z', '#e0763f', 2.4); fill(c, 'M3 -14L10 -14L7 0L3 0Z', '#b9542a'); },
  birdhouse(c) { solid(c, box(-11, -19, 22, 19, 2), '#8fd3d6', 2.4); fill(c, box(4, -19, 7, 19), '#62aeb4'); solid(c, 'M-15 -17L0 -33L15 -17Z', '#ff6a55', 2.4); fill(c, 'M0 -33L15 -17L6 -17Z', '#cf4334'); fill(c, oval(-1, -10, 4.2), INK); },
  jug(c) { line(c, 'M9 -19Q20 -18 17 -8Q15 -3 8 -4', INK, 7); line(c, 'M9 -19Q20 -18 17 -8Q15 -3 8 -4', '#dff3ff', 3); solid(c, 'M-10 -25L9 -25L10 0L-10 0Z', '#eafaff', 2.4); fill(c, 'M-9.4 -16L9.4 -16L10 0L-10 0Z', '#ffe14d'); fill(c, 'M4 -16L9.4 -16L10 0L4 0Z', '#e8b92c'); solid(c, oval(-6, -25, 5.4), '#ffe14d', 1.6); },
  bottle(c) { solid(c, 'M-4 -33L4 -33L4 -23Q9 -19 9 -13L9 0L-9 0L-9 -13Q-9 -19 -4 -23Z', '#58c08a', 2.4); fill(c, 'M3 -22Q9 -19 9 -13L9 0L3 0Z', '#35936a'); solid(c, box(-5, -37, 10, 5, 1.5), '#ffd84d', 1.8); fill(c, box(-9, -13, 18, 8), '#fff7ea'); },
  cactus(c) { solid(c, box(-5, -34, 10, 26, 5), '#5cb86a', 2.2); limb(c, 'M-4 -18Q-12 -18 -12 -26', '#5cb86a', 5, 2); limb(c, 'M4 -15Q12 -15 12 -22', '#5cb86a', 5, 2); flower(c, 1, -35, 5, '#ff8fb1'); solid(c, 'M-9 -11L9 -11L6 0L-6 0Z', '#e0763f', 2.2); },
  radio(c) { line(c, 'M7 -20L14 -36', INK, 4); line(c, 'M7 -20L14 -36', '#dfe6ef', 1.6); solid(c, box(-14, -21, 28, 21, 4), '#ff6a8a', 2.4); fill(c, box(-14, -7, 28, 7, 3), '#cf3f62'); solid(c, oval(-6, -11, 5.6), '#ffe9c9', 1.6); fill(c, oval(-6, -11, 2), INK); for (const y of [-16, -12.5]) fill(c, box(3, y, 8, 2), '#fff3dc'); },
  duckling(c) { at(c, -1, -11, 0, .74, .74, () => { solid(c, 'M-22 0C-26 -12 -14 -14 -8 -10C-6 -26 14 -26 14 -12C14 -8 12 -6 10 -4C16 -4 20 4 12 8C0 12 -18 10 -22 0Z', '#ffd84d', 3); solid(c, 'M13 -14L24 -12L13 -8Z', '#ff8a2e', 2.4); fill(c, oval(6, -15, 2), INK); }); },
  boot(c) { solid(c, 'M-9 -30L5 -30L5 -12Q18 -12 18 0L-9 0Z', '#8a5a3a', 2.4); fill(c, 'M1 -30L5 -30L5 -12Q18 -12 18 -4L1 -8Z', '#64402a'); solid(c, box(-11, -31, 18, 7, 2), '#b07a4f', 1.8); line(c, 'M-5 -20L3 -18M-5 -15L3 -13', '#ffe9c9', 1.8); fill(c, box(-9, -3, 27, 3), INK); },
  flask(c) { solid(c, 'M-4 -32L4 -32L4 -21L13 -3Q13 0 9 0L-9 0Q-13 0 -13 -3L-4 -21Z', '#e8f4ff', 2.4); clipped(c, 'M-4 -32L4 -32L4 -21L13 -3Q13 0 9 0L-9 0Q-13 0 -13 -3L-4 -21Z', () => { fill(c, box(-14, -13, 28, 14), '#b06bff'); fill(c, box(3, -13, 12, 14), '#8a45d8'); fill(c, oval(-4, -6, 2.2), '#e4c9ff'); fill(c, oval(2, -10, 1.6), '#e4c9ff'); }); solid(c, box(-5.5, -36, 11, 5, 1.5), '#c98f55', 1.6); },
  sprout(c) { limb(c, 'M0 -8Q-3 -18 2 -25', '#7ce0a0', 4, 2); solid(c, oval(4, -28, 6.6), '#c9a0ff', 2.2); fill(c, oval(2.4, -29.4, 2), '#fff'); limb(c, 'M-2 -12Q-9 -14 -11 -21', '#7ce0a0', 3.4, 1.8); solid(c, oval(-11, -23, 4.2), '#ff9ed0', 1.8); solid(c, 'M-10 -10L10 -10L7 0L-7 0Z', '#9fb0d6', 2.4); },
  rover(c) { for (const x of [-10, 0, 10]) solid(c, oval(x, -4.4, 4.6), '#4a4560', 1.8); solid(c, box(-14, -17, 28, 10, 3), '#eef3f9', 2.2); fill(c, box(4, -17, 10, 10, 3), '#c3cede'); line(c, 'M-6 -17L-6 -28', INK, 4.4); line(c, 'M-6 -17L-6 -28', '#dfe6ef', 1.8); solid(c, box(-12, -33, 13, 7, 2), '#4cc9f0', 1.8); },
  lamp(c) { solid(c, 'M-7 -31L7 -31L10 -9L-10 -9Z', '#5a2f9c', 2.4); clipped(c, 'M-7 -31L7 -31L10 -9L-10 -9Z', () => { fill(c, oval(-1, -13, 5.4, 4.4), '#ff8fd0'); fill(c, oval(3, -22, 3.4, 4), '#ff8fd0'); fill(c, oval(-4, -27, 2, 2.4), '#ff8fd0'); }); solid(c, 'M-10 -9L10 -9L7 0L-7 0Z', '#ffd84d', 2.2); solid(c, 'M-7 -31L7 -31L4 -37L-4 -37Z', '#ffd84d', 2); }
};

const BOUNCE_ART = {
  kitchen(c) { solid(c, box(-27, -29, 54, 27, 9), '#dbe4ee', 2.8); clipped(c, box(-27, -29, 54, 27, 9), () => { fill(c, box(-27, -29, 54, 7), '#fbfdff'); fill(c, box(-27, -10, 54, 9), '#a9b7cb'); fill(c, box(12, -29, 16, 28), 'rgba(110,130,160,.3)'); }); fill(c, box(-20, -30.4, 17, 4.4, 2), '#3b3652'); fill(c, box(3, -30.4, 17, 4.4, 2), '#3b3652'); solid(c, box(26, -21, 7, 9, 2), '#ff6a55', 2); solid(c, oval(-14, -14, 4.6), '#ff6a55', 1.8); line(c, 'M-14 -17L-14 -14', '#fff', 1.6); fill(c, box(-21, -3, 9, 4, 1.5), INK); fill(c, box(12, -3, 9, 4, 1.5), INK); },
  garden(c) { solid(c, 'M-9 -14Q-11 -2 -13 0L13 0Q11 -2 9 -14Z', '#fff3dc', 2.6); fill(c, 'M3 -14Q5 -2 5 0L13 0Q11 -2 9 -14Z', '#e4cfa6'); solid(c, 'M-31 -12C-31 -40 31 -40 31 -12Q0 -3 -31 -12Z', '#ff5a4a', 2.8); clipped(c, 'M-31 -12C-31 -40 31 -40 31 -12Q0 -3 -31 -12Z', () => { fill(c, 'M-32 -12Q0 0 32 -14L32 0L-32 0Z', '#cf3528'); for (const [x, y, r] of [[-17, -20, 5.4], [0, -27, 6.4], [17, -19, 5], [6, -13, 3.6], [-7, -12, 3]]) fill(c, oval(x, y, r, r * .8), '#fff6e6'); }); },
  roofs(c) { fill(c, box(-25, -8, 4, 8), '#4c5784'); fill(c, box(21, -8, 4, 8), '#4c5784'); solid(c, 'M-31 -9C-28 -34 28 -34 31 -9Z', '#fff7ea', 2.8); clipped(c, 'M-31 -9C-28 -34 28 -34 31 -9Z', () => { for (const [a, b] of [[-31, -19], [-7, 6], [19, 32]]) fill(c, new Path2D(`M${a} -8L${b} -8Q${b * .62} -30 ${b * .3} -40L${a * .3} -40Q${a * .62} -30 ${a} -8Z`), '#ff5a78'); }); for (let i = 0; i < 5; i++) solid(c, oval(-24.8 + i * 12.4, -8, 6.2, 5), i % 2 ? '#fff7ea' : '#ff5a78', 1.8); },
  sewer(c) { const p = shape('M-30 0C-36 -14 -24 -30 -6 -28C2 -36 24 -30 25 -18C36 -14 34 -2 29 0Z'); solid(c, p, '#9be34f', 2.8); clipped(c, p, () => { fill(c, 'M-36 -5Q0 4 36 -8L36 4L-36 4Z', '#66ad2e'); fill(c, oval(-10, -21, 9, 4, -.2), '#dcffae'); fill(c, oval(14, -20, 4, 2.4), '#dcffae'); }); for (const x of [-7, 9]) { solid(c, oval(x, -13, 4.6, 5.4), '#fff', 1.6); fill(c, oval(x + 1, -12.4, 2, 2.6), INK); } line(c, 'M-3 -5Q1 -2 5 -5', INK, 2); },
  moon(c) { const p = shape('M-30 0C-34 -20 -16 -32 0 -32C16 -32 34 -20 30 0Q0 6 -30 0Z'); solid(c, p, '#6fd6ff', 2.8); clipped(c, p, () => { fill(c, 'M-36 -6Q0 8 36 -10L36 6L-36 6Z', '#3a9be0'); fill(c, oval(-10, -23, 10, 4.6, -.3), '#e6fbff'); fill(c, oval(10, -14, 3, 3), 'rgba(255,255,255,.6)'); fill(c, oval(17, -8, 2, 2), 'rgba(255,255,255,.6)'); }); star(c, 0, -13, 6, '#fff6c0', 1.6); }
};
/* round things that come rolling at you; (0,0) is the middle, 20 is the radius */
const ROLLER_ART = {
  kitchen(c) { const e = oval(0, 0, 20); solid(c, e, '#ff9f2e', 2.8); clipped(c, e, () => { fill(c, oval(0, 0, 16.4), '#ffe9c0'); for (let i = 0; i < 8; i++) at(c, 0, 0, i * TAU / 8, 1, 1, () => fill(c, 'M2.6 0L14 -4.6Q16.4 0 14 4.6Z', '#ffb84a')); fill(c, oval(0, 0, 2.2), '#ffe9c0'); }); },
  garden(c) { const e = oval(0, 0, 20); solid(c, e, '#3f9e4d', 2.8); clipped(c, e, () => { for (let i = 0; i < 5; i++) at(c, 0, 0, i * TAU / 5, 1, 1, () => { fill(c, 'M-3 -22Q4 -12 -2 -5L4 -4Q10 -12 6 -22Z', '#8fd86a'); }); fill(c, oval(0, 0, 5), '#2c7a3d'); fill(c, oval(-1, -1, 2), '#c98f55'); }); },
  roofs(c) { const e = oval(0, 0, 20); solid(c, e, '#aebbe0', 2.8); clipped(c, e, () => { const K = ['#dfe8ff', '#8fe3ff', '#ff9ed0', '#aebbe0', '#ffe14d', '#b79bff']; for (let y = -3; y <= 3; y++) for (let x = -3; x <= 3; x++) fill(c, box(x * 6.6 - 2.8, y * 6.6 - 2.8, 5.6, 5.6, 1), K[((x * 5 + y * 3) % 6 + 6) % 6]); }); },
  sewer(c) { const e = oval(0, 0, 20); solid(c, e, '#6f7f9c', 2.8); clipped(c, e, () => { fill(c, oval(0, 0, 15.6), '#c79a3a'); for (const x of [-9, -2.6, 3.8, 10]) line(c, new Path2D(`M${x} -20L${x} 20`), '#9a7424', 1.8); fill(c, 'M0 -10L9.4 7L-9.4 7Z', INK); fill(c, 'M0 -6.4L6.2 5L-6.2 5Z', '#ffe14d'); fill(c, box(-1, -2.6, 2, 4, .8), INK); fill(c, oval(0, 3.2, 1.1), INK); }); },
  moon(c) { const e = oval(0, 0, 20); solid(c, e, '#e8433c', 2.8); clipped(c, e, () => { fill(c, 'M0 0L26 -12L26 14Z', '#ffd24a'); for (const [x, y, r] of [[11, -1, 2.4], [15, 4, 1.8]]) fill(c, oval(x, y, r), '#e59f2c'); line(c, 'M0 0L26 -12M0 0L26 14', '#ffb3a2', 2.4); fill(c, oval(-7, -6, 5, 3.4, -.6), '#ff8f7a'); fill(c, box(-13, 4, 12, 7, 2), '#fff3dc'); }); }
};
const EXTRA_ART = {
  toast(c) { solid(c, 'M-11 9L-11 -3C-17 -13 17 -13 11 -3L11 9Z', '#d98c3f', 2.4); fill(c, 'M-8 7L-8 -2.6C-11 -9.6 11 -9.6 8 -2.6L8 7Z', '#ffd694'); },
  rock(c) { solid(c, 'M-24 0L-26 -12L-16 -30L2 -36L20 -29L26 -12L22 0Z', '#8d7fa8', 2.8); clipped(c, 'M-24 0L-26 -12L-16 -30L2 -36L20 -29L26 -12L22 0Z', () => { fill(c, 'M4 -36L30 -30L30 2L8 2Q22 -14 4 -36Z', '#66597f'); fill(c, 'M-16 -30L2 -36L-2 -28L-14 -22Z', '#b8abd0'); for (const [x, y, r] of [[-10, -14, 5], [8, -20, 4], [6, -6, 3.4]]) { fill(c, oval(x, y, r, r * .8), '#574a70'); fill(c, oval(x - .6, y + .8, r * .7, r * .5), '#75678f'); } }); },
  flame(c) { fill(c, 'M-22 4C-30 -20 -12 -34 -14 -62C-2 -50 2 -40 4 -70C16 -50 14 -40 22 -52C30 -26 28 -8 22 4Z', '#ff7a2e'); fill(c, 'M-13 4C-18 -14 -6 -24 -6 -42C2 -32 6 -30 8 -46C16 -26 18 -10 13 4Z', '#ffc93d'); fill(c, 'M-6 4C-8 -8 -2 -14 0 -24C6 -14 8 -6 6 4Z', '#fff6c8'); },
  bubble(c) { c.globalAlpha = .4; fill(c, oval(0, 0, 21), '#8fe9ff'); c.globalAlpha = 1; line(c, oval(0, 0, 21), INK, 5); line(c, oval(0, 0, 21), '#eafcff', 2.4); paw(c, 0, 1, 11, '#ffffff'); line(c, 'M-15 -7Q-12 -15 -4 -17', '#fff', 3.4); fill(c, oval(13, 9, 2.4), 'rgba(255,255,255,.85)'); }
};
/* the matching little pictures for the level cards */
Object.assign(ICONS, {
  shelf(c) { at(c, 0, 5, 0, .52, .72, () => { LEDGE_ART.kitchen(c, -40, 40, 1); }); at(c, -8, 5, 0, .62, .62, () => KNOCK_ART.vase(c)); at(c, 10, 4, .5, .62, .62, () => KNOCK_ART.cup(c)); },
  toaster(c) { at(c, -5, -15, -.3, .72, .72, () => EXTRA_ART.toast(c)); at(c, 7, -17, .3, .72, .72, () => EXTRA_ART.toast(c)); at(c, -1, 18, 0, .74, .74, () => BOUNCE_ART.kitchen(c)); },
  rush(c) { for (const [x, y, k, r] of [[-11, 9, .78, -.3], [11, 10, .78, .3], [0, 13, .86, 0], [-6, -3, .82, .2], [8, -4, .82, -.2], [0, -14, .95, 0]]) at(c, x, y, r, k, k, () => treat(c, 0, 0, 11, 0)); star(c, 17, -16, 5, '#fff6c0', 1.6, 4); star(c, -18, -12, 4, '#fff6c0', 1.6, 4); },
  bubble(c) { at(c, 0, 0, 0, 1.12, 1.12, () => EXTRA_ART.bubble(c)); },
  gap(c) { solid(c, box(-26, 6, 16, 14, 3), '#ff8f7a', 2.4); solid(c, box(10, 6, 16, 14, 3), '#ff8f7a', 2.4); c.setLineDash([4.5, 4]); line(c, 'M-18 1Q0 -30 16 -1', INK, 7); line(c, 'M-18 1Q0 -30 16 -1', '#fff', 3.4); c.setLineDash([]); solid(c, 'M10 -5L22 -5L16 5Z', '#fff', 1.8); },
  giant(c) { at(c, -4, 20, 0, .72, .72, () => drawMouse(c, { type: 'squeak', t: .4, phase: 0, run: 0, panic: 0, act: 'run', k: 0, hp: 1, hp0: 1, sees: 0 })); solid(c, 'M-14 -8L-14 -18L-19 -18L-11 -27L-3 -18L-8 -18L-8 -8Z', '#ff5f4c', 2); },
  rock(c) { at(c, 1, 8, -.5, .56, .56, () => EXTRA_ART.flame(c)); at(c, -1, 19, 0, .72, .72, () => EXTRA_ART.rock(c)); }
});
