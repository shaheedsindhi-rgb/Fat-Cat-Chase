/* ------------------------------------------------------------------
   2. GAME DATA
   Everything you would want to tweak lives here: mice, bosses, toys,
   levels, modifiers, snacks, upgrades, helpers and the wardrobe.
   ------------------------------------------------------------------ */

/* hp = bites needed, spd = share of the level's speed, val = treats,
   fat = how much it fattens the cat, extra = seconds added before it
   reaches its hole. */
const MICE = {
  squeak: { name: 'Squeak', hp: 1, spd: 1, val: 4, fat: .085, extra: 0,
    act: 'Runs, and now and then trips over its own tail.', tip: 'Just tap.' },
  dash: { name: 'Dash', hp: 1, spd: .98, val: 6, fat: .07, extra: 1.5,
    act: 'Sprints in bursts, then stops to catch its breath.', tip: 'Pour on the taps while it pants.' },
  snap: { name: 'Snapper', hp: 1, spd: .98, val: 7, fat: .09, extra: 1.5,
    act: 'Drops mousetraps behind it.', tip: 'Jump the traps.' },
  chunk: { name: 'Chunk', hp: 2, spd: .82, val: 11, fat: .2, extra: 3,
    act: 'Slow, heavy, and stomps hard enough to trip you.', tip: 'Jump the shockwave. It takes two bites.' },
  boing: { name: 'Boing', hp: 1, spd: 1, val: 8, fat: .09, extra: 2.5,
    act: 'Bounces over your paws.', tip: 'Bite as it lands, or jump and catch it in the air.' },
  dig: { name: 'Digger', hp: 1, spd: .96, val: 9, fat: .1, extra: 3,
    act: 'Tunnels underground, where you can\'t bite.', tip: 'Be right behind it when it comes up. A heavy cat landing nearby shakes it out.' },
  float: { name: 'Floaty', hp: 1, spd: .94, val: 9, fat: .08, extra: 3,
    act: 'Drifts overhead on a balloon.', tip: 'Jump for it, or pop the balloon with a toy.' },
  sling: { name: 'Slinger', hp: 1, spd: .98, val: 9, fat: .09, extra: 2.5,
    act: 'Turns round and throws cheese at you.', tip: 'Jump the cheese. If it lands on you, you slow down.' },
  ninja: { name: 'Smoky', hp: 1, spd: 1, val: 11, fat: .08, extra: 5,
    act: 'Vanishes in a puff of smoke when you get close. Twice.', tip: 'Keep your speed up and close the gap again.' },
  tin: { name: 'Tinhead', hp: 3, spd: .92, val: 14, fat: .11, extra: 7,
    act: 'Wears a soup can and smashes through obstacles.', tip: 'Three bites. Most toys knock the tin off faster.' },
  boo: { name: 'Boo', hp: 1, spd: .98, val: 12, fat: .05, extra: 4,
    act: 'Fades out, and your teeth go straight through it.', tip: 'Bite while it\'s solid.' },
  gold: { name: 'Goldie', hp: 1, spd: 1.12, val: 45, fat: .1, extra: 0,
    act: 'Rare, quick and leaking treats.', tip: 'Drop everything and tap.' },
  decoy: { name: 'Decoy', hp: 1, spd: 1, val: 0, fat: 0, extra: 99, hidden: true, act: '', tip: '' },
  guard: { name: 'Royal guard', hp: 1, spd: 1, val: 3, fat: .04, extra: 99, hidden: true, act: '', tip: '' },

  cheddar: { name: 'Big Cheddar', boss: true, hp: 6, spd: 1, val: 40, fat: .3, extra: 44, scale: 2.05,
    act: 'Rolls whole cheeses at you, then has to catch his breath.', tip: 'Jump the cheese. Bite while he pants.' },
  baroness: { name: 'Baroness Burrow', boss: true, hp: 7, spd: 1, val: 48, fat: .3, extra: 52, scale: 1.95,
    act: 'Digs, throws dirt, then comes up dizzy.', tip: 'Dodge the dirt, then bite while she sees stars.' },
  shadow: { name: 'Shadow Squeak', boss: true, hp: 8, spd: 1, val: 56, fat: .25, extra: 60, scale: 1.7,
    act: 'Throws stars high and low, and hides among copies.', tip: 'Jump the low stars, stay down for the high ones. The real one wears the red scarf.' },
  king: { name: 'The Rat King', boss: true, hp: 9, spd: 1, val: 64, fat: .35, extra: 66, scale: 2.2,
    act: 'Sends his guards at you and stamps his feet.', tip: 'Eat the guards, jump the shockwaves, bite when he stops to shout.' },
  mecha: { name: 'Mecha Mouse', boss: true, hp: 12, spd: 1, val: 80, fat: .4, extra: 80, scale: 2.1,
    act: 'Rockets, a laser and a jetpack.', tip: 'Jump the laser. When it hovers, jump and bite.' }
};
const DEX_ORDER = ['squeak', 'dash', 'snap', 'chunk', 'boing', 'dig', 'float', 'sling', 'ninja', 'tin', 'boo', 'gold',
  'cheddar', 'baroness', 'shadow', 'king', 'mecha'];

/* Traits a mouse can carry in later levels and in Midnight feast. */
const TRAITS = {
  swift: { name: 'Swift', spd: 1.14, val: 1.6 },
  tough: { name: 'Tough', hp: 1, val: 1.7 },
  rich: { name: 'Rich', val: 3 },
  tiny: { name: 'Tiny', scale: .68, spd: 1.04, val: 1.5 }
};

const WORLDS = [
  { id: 'kitchen', name: 'Crumb Kitchen', mult: 1, grav: 1, props: ['pot', 'carton', 'banana'], loot: 'pothelm',
    ui: ['#12818a', '#ffd35c'],
    levels: [
      { name: 'First crumbs', waves: 'squeak|squeak|squeak|squeak|squeak', obs: 0 },
      { name: 'Mind the pots', waves: 'squeak|dash|squeak|dash|squeak|dash', obs: .55 },
      { name: 'Oh, snap', waves: 'squeak|snap|dash|snap|squeak|dash|snap', obs: .5, snack: 4 },
      { name: 'Second helping', waves: 'dash|chunk|snap|squeak,squeak|chunk|dash|snap,squeak', obs: .6, snack: 4 },
      { name: 'Big Cheddar', waves: 'squeak|snap|dash|chunk|cheddar', obs: .5, snack: 4, boss: true }
    ] },
  { id: 'garden', name: 'Wild Garden', mult: 1.7, grav: 1, props: ['flowerpot', 'gnome', 'can'], loot: 'goggles',
    ui: ['#2f8f57', '#fff0a8'],
    levels: [
      { name: 'Spring heels', waves: 'squeak|boing|dash|boing|snap|squeak,boing|chunk|boing', obs: .65, snack: 4 },
      { name: 'Molehills', waves: 'dig|snap|dig|boing|dig,squeak|chunk|dash|dig', obs: .65, snack: 4 },
      { name: 'Up, up and away', waves: 'float|squeak|float|dig|float,dash|snap|boing|float', obs: .65, snack: 4 },
      { name: 'Food fight', waves: 'sling|boing|sling|float|chunk|sling,dig|dash|sling', obs: .7, snack: 4 },
      { name: 'Baroness Burrow', waves: 'boing|sling|float|dig|baroness', obs: .5, snack: 4, boss: true }
    ] },
  { id: 'roofs', name: 'Moonlit Roofs', mult: 2.8, grav: 1, props: ['chimney', 'vent', 'crate'], loot: 'headband',
    ui: ['#5b3a96', '#ffb27a'],
    levels: [
      { name: 'Smoke signals', waves: 'ninja|dash|ninja|boing|snap|ninja,squeak|float|sling|ninja', obs: .7, snack: 5 },
      { name: 'Tin hats', waves: 'tin|ninja|float|tin|dash,dash|sling|tin|chunk', obs: .75, snack: 4 },
      { name: 'Full moon', waves: 'dash+swift|float|ninja|gold|sling|boing,boing|tin|dig|snap+swift', obs: .75, snack: 5 },
      { name: 'Laundry day', waves: 'snap,ninja|tin|float+rich|sling|ninja|dig|chunk+swift|gold|boing,sling|tin', obs: .8, snack: 5 },
      { name: 'Shadow Squeak', waves: 'ninja|tin|sling|boing+swift|shadow', obs: .5, snack: 4, boss: true }
    ] },
  { id: 'sewer', name: 'Slime Sewers', mult: 4.4, grav: 1, props: ['barrel', 'pipe', 'slime'], loot: 'crown',
    ui: ['#2d5d63', '#c4f06a'],
    levels: [
      { name: 'Boo!', waves: 'boo|dash|boo|snap|boo,squeak|sling|boo|tin|boo+swift', obs: .75, snack: 5 },
      { name: 'Slime time', waves: 'sling|dig|boo|tin|float|ninja|boo,boing|chunk|dash+swift', obs: .8, snack: 5 },
      { name: 'Bad plumbing', waves: 'snap+swift|boo|dash,dash|tin+rich|boing|sling|gold|boo|ninja|dig+tough', obs: .85, snack: 5 },
      { name: 'The deep end', waves: 'chunk+tough|ninja+swift|boo|float,sling|tin|dig+rich|boo+swift|snap,dash|boing+tiny|tin', obs: .85, snack: 5 },
      { name: 'The Rat King', waves: 'boo|tin|sling|snap+swift|king', obs: .45, snack: 4, boss: true }
    ] },
  { id: 'moon', name: 'Cheese Moon', mult: 6.8, grav: .62, props: ['cheeserock', 'crater', 'dish'], loot: 'spacehelm',
    ui: ['#4b3f9e', '#ffd84d'],
    levels: [
      { name: 'One small step', waves: 'boing|float|dash+swift|boing,boing|dig|ninja|boing+rich|chunk|float,snap', obs: .75, snack: 5 },
      { name: 'Crater hop', waves: 'tin|boo|float+swift|sling|chunk+tough|ninja|gold|dig|boo,dash|tin+rich', obs: .8, snack: 5 },
      { name: 'The dark side', waves: 'boo,boo|snap+swift|ninja+tough|tin|float,float|dash+tiny|sling+rich|boo|dig,sling|chunk+swift', obs: .85, snack: 5 },
      { name: 'Last supper', waves: 'chunk,snap|boing+swift|tin+tough|ninja,boo|gold|dig+swift|sling,float|chunk+rich|dash+swift,squeak+tiny|tin', obs: .9, snack: 5 },
      { name: 'Mecha Mouse', waves: 'ninja|tin+swift|sling|boo|mecha', obs: .4, snack: 4, boss: true }
    ] }
];

const LEVELS = [];
WORLDS.forEach((world, w) => world.levels.forEach((lv, n) => {
  const waves = lv.waves.split('|').map(part => part.split(','));
  LEVELS.push({ ...lv, waves, w, n, i: LEVELS.length, id: (w + 1) + '-' + (n + 1), spd: 0, count: waves.reduce((a, b) => a + b.length, 0) });
}));
/* How fast mice run: rises gently with every level. */
LEVELS.forEach(lv => { lv.spd = 212 + 12.5 * lv.i; });

/* The owner's reward: the more rats you bring home, the better it gets. */
const REWARDS = [
  { id: 'pat', name: 'A pat on the head', line: 'No rats? Then no treat. Good effort, though.', mult: 0 },
  { id: 'kibble', name: 'A bowl of kibble', line: 'A few less rats. Have some kibble.', mult: 1 },
  { id: 'tuna', name: 'A whole tin of tuna', line: 'Good hunting! That deserves the good tin.', mult: 2 },
  { id: 'feast', name: 'A feast and a belly rub', line: 'Every last one! Best cat in the house.', mult: 3 }
];

/* Toys are the weapons. cd = seconds to recharge without tapping. */
const TOYS = {
  yarn: { name: 'Ball of yarn', price: 0, cd: 10, text: 'Rolls along the floor and tangles the first mouse it hits.', power: 'Tangled for', base: 1.9, unit: 's' },
  fish: { name: 'Fishbone boomerang', price: 160, cd: 9.5, text: 'Counts as a bite going out, and another coming back. Pops balloons.', power: 'Dazes for', base: .7, unit: 's' },
  hairball: { name: 'Hairball', price: 380, cd: 10.5, text: 'Arcs over obstacles and splats. The fatter the cat, the bigger the hairball.', power: 'Stuns for', base: 1.25, unit: 's' },
  laser: { name: 'Laser pointer', price: 800, cd: 12, text: 'The mouse forgets itself and runs back towards the red dot.', power: 'Fooled for', base: 1.35, unit: 's' },
  bait: { name: 'Cheese bait', price: 1500, cd: 11.5, text: 'Lands ahead of the mouse, which can\'t help stopping for a nibble.', power: 'Nibbles for', base: 1.7, unit: 's' },
  cone: { name: 'Snow cone', price: 3000, cd: 13, text: 'Freezes every mouse in front of you, even one full of smoke bombs.', power: 'Frozen for', base: 1.6, unit: 's' },
  cuke: { name: 'Cucumber', price: 5200, cd: 13.5, text: 'Appears behind you. You leave, very fast, through anything in the way.', power: 'Panics for', base: 1.35, unit: 's' },
  zap: { name: 'Static fur', price: 9000, cd: 13, text: 'Lightning jumps to every mouse on screen and counts as a bite.', power: 'Stuns for', base: .9, unit: 's' }
};
const TOY_ORDER = ['yarn', 'fish', 'hairball', 'laser', 'bait', 'cone', 'cuke', 'zap'];
const TOY_MAX = 5;
const toyPower = lv => 1 + .2 * (lv - 1);
const toyUpgradeCost = (id, lv) => Math.round((70 + TOYS[id].price * .45) * Math.pow(1.85, lv - 1) / 5) * 5;

/* Modifiers make a level harder and the owner more generous. */
const MODIFIERS = {
  turbo: { name: 'Turbo mice', bonus: .4, need: 2, text: 'Every mouse runs 14% faster.', apply: s => { s.mouse *= 1.14; } },
  clutter: { name: 'Messy floor', bonus: .25, need: 3, text: 'Twice as many things to jump.', apply: s => { s.obst = s.obst * 2 + .35; } },
  belly: { name: 'Full belly', bonus: .3, need: 4, text: 'You start huge and stay huge.', apply: s => { s.fatStart = .85; s.fatBurn = 0; } },
  dark: { name: 'Lights out', bonus: .3, need: 5, text: 'You only see what your torch sees.', apply: s => { s.dark = true; } },
  floaty: { name: 'Moon gravity', bonus: .1, need: 6, text: 'Big, slow, floaty jumps.', apply: s => { s.grav *= .55; } },
  bare: { name: 'Bare paws', bonus: .35, need: 8, text: 'No toys allowed.', apply: s => { s.toy = false; } },
  mirror: { name: 'Mirror world', bonus: .2, need: 10, text: 'Everything runs the other way.', apply: s => { s.mirror = true; } },
  crowd: { name: 'Rush hour', bonus: .4, need: 12, text: 'An extra mouse joins every other wave.', apply: s => { s.crowd = 1; } },
  tough: { name: 'Hard hats', bonus: .5, need: 14, text: 'Every mouse takes one more bite.', apply: s => { s.extraHp += 1; } },
  onelife: { name: 'Last life', bonus: .6, need: 16, text: 'One escape and it\'s over.', apply: s => { s.lives = 1; } }
};
const MOD_ORDER = Object.keys(MODIFIERS);

/* Snacks are offered three at a time in the middle of a level. */
const SNACKS = {
  espresso: { name: 'Espresso cream', text: 'Each tap pushes 22% harder.', apply: s => { s.tap *= 1.22; } },
  salmon: { name: 'Salmon jerky', text: 'Top speed up 18%.', apply: s => { s.top *= 1.18; s.tap *= 1.04; } },
  catnip: { name: 'Catnip tea', text: 'Zoomies fill 45% faster.', apply: s => { s.zoomTap *= 1.45; } },
  cookies: { name: 'Zoomie cookies', text: 'Zoomies last 1.6 seconds longer.', apply: s => { s.zoomTime += 1.6; } },
  sardine: { name: 'Spicy sardine', text: 'Toys recharge 50% faster.', need: s => s.toy, apply: s => { s.charge *= 1.5; } },
  milk: { name: 'Warm milk', text: 'One more heart.', apply: () => {}, now: g => { g.lives = Math.min(g.lives + 1, 5); } },
  magnet: { name: 'Magnet collar', text: 'Treats fly to you from far away.', apply: s => { s.magnet += 170; } },
  sticky: { name: 'Sticky paws', text: 'Pounce from 60% further away.', apply: s => { s.pounce *= 1.6; } },
  butter: { name: 'Buttered floor', text: 'Mice slip about and run 9% slower.', apply: s => { s.mouse *= .91; } },
  cream: { name: 'Double cream', text: 'Jump a second time in the air.', need: s => s.jumps < 2, apply: s => { s.jumps = 2; } },
  lucky: { name: 'Lucky anchovy', text: 'Every mouse is worth 60% more treats.', apply: s => { s.treat *= 1.6; } },
  lunch: { name: 'Heavy lunch', text: 'Fatten up now and smash through every obstacle.', apply: s => { s.smash = true; }, now: g => { g.cat.fat += .3; } },
  whistle: { name: 'Kitten whistle', text: 'A stray joins in and taps for you.', apply: s => { s.auto += .8; } },
  idol: { name: 'Golden rind', text: 'A Goldie joins the next wave.', apply: () => {}, now: g => { g.goldNext = true; } }
};

/* Training: buy a level at a time, each costs more than the last. */
const TRAINING = {
  paws: { name: 'Strong paws', max: 20, base: 16, grow: 1.45, text: 'Each tap pushes harder', show: l => '+' + 4 * l + '% per tap', apply: (s, l) => { s.tap *= 1 + .04 * l; } },
  legs: { name: 'Long legs', max: 20, base: 22, grow: 1.45, text: 'Higher top speed', show: l => '+' + 2 * l + '% speed', apply: (s, l) => { s.top *= 1 + .02 * l; } },
  lungs: { name: 'Big lungs', max: 15, base: 30, grow: 1.5, text: 'Keep your speed between taps', show: l => '+' + 3 * l + '% stamina', apply: (s, l) => { s.drag /= 1 + .03 * l; } },
  pounce: { name: 'Long pounce', max: 10, base: 45, grow: 1.75, text: 'Catch from further away', show: l => '+' + 9 * l + '% reach', apply: (s, l) => { s.pounce *= 1 + .09 * l; } },
  toys: { name: 'Playtime', max: 10, base: 50, grow: 1.75, text: 'Toys recharge faster', show: l => '+' + 7 * l + '% recharge', apply: (s, l) => { s.charge *= 1 + .07 * l; } },
  belly: { name: 'Big appetite', max: 15, base: 40, grow: 1.55, text: 'More treats from every mouse', show: l => '+' + 8 * l + '% treats', apply: (s, l) => { s.treat *= 1 + .08 * l; } }
};
const TRAIN_ORDER = Object.keys(TRAINING);

/* Helpers work like the ones in the thinking machine: they earn on
   their own, also while the page is closed, and lend a paw in the chase. */
const HELPERS = {
  kitten: { name: 'Kitten', max: 10, base: 45, grow: 1.6, idle: 2, text: 'Runs behind you and taps along',
    show: l => (.12 * l).toFixed(1) + ' extra taps a second', apply: (s, l) => { s.auto += .12 * l; } },
  vacuum: { name: 'Robot vacuum', max: 10, base: 240, grow: 1.6, idle: 9, text: 'Sweeps treats towards you',
    show: l => '+' + 14 * l + ' treat magnet', apply: (s, l) => { s.magnet += 14 * l; } },
  gang: { name: 'Alley gang', max: 8, base: 1300, grow: 1.75, idle: 38, text: 'Heckles mice so they stumble',
    show: l => 'mice ' + (1.2 * l).toFixed(1) + '% slower', apply: (s, l) => { s.mouse *= 1 - .012 * l; } },
  cafe: { name: 'Cat cafe', max: 10, base: 6500, grow: 1.75, idle: 150, text: 'Humans pay to be ignored',
    show: l => '+' + 3 * l + '% treats', apply: (s, l) => { s.treat *= 1 + .03 * l; } }
};
const HELPER_ORDER = Object.keys(HELPERS);
const AWAY_CAP = 2 * 60 * 60; // seconds of helper earnings kept while you are away

const costOf = (item, level) => Math.round(item.base * Math.pow(item.grow, level));

/* Wardrobe. Purely for looks. */
const WARDROBE = {
  fur: {
    label: 'Fur', items: {
      marmalade: { name: 'Marmalade', price: 0 },
      tuxedo: { name: 'Tuxedo', price: 60 },
      snowball: { name: 'Snowball', price: 90 },
      smoky: { name: 'Chimney smoke', price: 140 },
      calico: { name: 'Calico', price: 220 },
      siamese: { name: 'Siamese', price: 320 },
      midnight: { name: 'Midnight', price: 480 },
      strawberry: { name: 'Strawberry milk', price: 800 },
      swamp: { name: 'Swamp thing', price: 1400 },
      robo: { name: 'Tin tom', price: 2600 },
      galaxy: { name: 'Galaxy', price: 4800 },
      gold: { name: 'Solid gold', price: 12000 }
    }
  },
  hat: {
    label: 'Hats', items: {
      none: { name: 'No hat', price: 0 },
      santa: { name: 'Santa hat', price: 0 },
      party: { name: 'Party hat', price: 40 },
      bow: { name: 'Big bow', price: 70 },
      beanie: { name: 'Propeller cap', price: 180 },
      flowers: { name: 'Flower crown', price: 300 },
      pirate: { name: 'Pirate hat', price: 520 },
      tophat: { name: 'Top hat', price: 900 },
      viking: { name: 'Viking helmet', price: 1600 },
      wizard: { name: 'Wizard hat', price: 2800 },
      pothelm: { name: 'Cheddar\'s pot', loot: 0 },
      goggles: { name: 'Burrow goggles', loot: 1 },
      headband: { name: 'Shadow headband', loot: 2 },
      crown: { name: 'The king\'s crown', loot: 3 },
      spacehelm: { name: 'Moon helmet', loot: 4 }
    }
  },
  face: {
    label: 'Glasses', items: {
      none: { name: 'Bare face', price: 0 },
      round: { name: 'Reading glasses', price: 50 },
      shades: { name: 'Shades', price: 160 },
      patch: { name: 'Eye patch', price: 260 },
      stars: { name: 'Star glasses', price: 600 },
      monocle: { name: 'Monocle', price: 1100 },
      three: { name: '3D glasses', price: 1900 }
    }
  },
  neck: {
    label: 'Neck', items: {
      none: { name: 'Bare neck', price: 0 },
      bell: { name: 'Bell collar', price: 30 },
      bandana: { name: 'Bandana', price: 90 },
      bowtie: { name: 'Bow tie', price: 200 },
      scarf: { name: 'Long scarf', price: 420 },
      medal: { name: 'Gold medal', price: 1000 },
      cape: { name: 'Hero cape', price: 2400 }
    }
  },
  trail: {
    label: 'Trails', items: {
      none: { name: 'Just dust', price: 0 },
      paws: { name: 'Paw prints', price: 80 },
      hearts: { name: 'Hearts', price: 240 },
      bubbles: { name: 'Bubbles', price: 450 },
      leaves: { name: 'Autumn leaves', price: 700 },
      bones: { name: 'Fishbones', price: 1200 },
      embers: { name: 'Embers', price: 2200 },
      stars: { name: 'Stardust', price: 5000 }
    }
  }
};
const WARDROBE_ORDER = ['fur', 'hat', 'face', 'neck', 'trail'];

/* Base numbers for one chase before upgrades, snacks and modifiers. */
const BASE_STATS = {
  tap: 50, drag: 1, top: 500, base: 66, pounce: 30, jump: 700, grav: 1, jumps: 1,
  charge: 1, zoomTap: 1.25, zoomTime: 2.8, treat: 1, reward: 1, magnet: 62, auto: 0,
  lives: 3, mouse: 1, obst: 1, fatStart: 0, fatBurn: 1, extraHp: 0, crowd: 0,
  toy: true, smash: false, dark: false, mirror: false
};

function makeStats(training, helpers, mods, snacks) {
  const s = { ...BASE_STATS };
  for (const id of TRAIN_ORDER) if (training[id]) TRAINING[id].apply(s, training[id]);
  for (const id of HELPER_ORDER) if (helpers[id]) HELPERS[id].apply(s, helpers[id]);
  for (const id of mods) if (MODIFIERS[id]) { MODIFIERS[id].apply(s); s.reward += MODIFIERS[id].bonus; }
  for (const id of snacks) if (SNACKS[id]) SNACKS[id].apply(s);
  return s;
}
const idlePerMinute = helpers => HELPER_ORDER.reduce((sum, id) => sum + HELPERS[id].idle * (helpers[id] || 0), 0);
