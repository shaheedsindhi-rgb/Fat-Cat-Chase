/* ------------------------------------------------------------------
   10. SAVING
   Progress is written to this browser straight away. When the page can
   reach your account's private storage it also keeps a copy there, so
   the same cat turns up on your other devices.
   ------------------------------------------------------------------ */
const SAVE_KEY = 'fat-cat-chase.save';

function freshSave() {
  return {
    v: 1, epoch: 0, life: 0, at: 0, seenAt: Date.now(), treats: 0, stars: {}, fails: {},
    training: {}, helpers: {}, toys: { yarn: 1 }, toy: 'yarn', mods: [],
    owned: { fur: ['marmalade'], hat: ['none', 'santa'], face: ['none'], neck: ['none'], trail: ['none'] },
    wear: { fur: 'marmalade', hat: 'none', face: 'none', neck: 'none', trail: 'none' },
    dex: {}, met: {}, newMice: [], tips: {}, fat: .12, pets: 0,
    feast: { best: 0, runs: 0 },
    totals: { caught: 0, taps: 0, air: 0, plays: 0, heaviest: 4 },
    set: { music: true, sound: true, buzz: true, hold: false, shake: true, swap: false }
  };
}

/* Rebuilds a save from anything: old versions, edited or damaged data.
   Whatever makes no sense is dropped, whatever is missing gets a default. */
function cleanSave(raw) {
  const s = freshSave();
  if (!raw || typeof raw !== 'object') return s;
  const num = (v, d, lo = 0, hi = 1e15) => clamp(finite(v, d), lo, hi);
  const whole = (v, d, lo, hi) => Math.floor(num(v, d, lo, hi));
  const obj = v => (v && typeof v === 'object' && !Array.isArray(v) ? v : {});
  s.epoch = whole(raw.epoch, 0); s.life = num(raw.life, 0); s.at = num(raw.at, 0); s.treats = num(raw.treats, 0);
  s.seenAt = Math.min(Date.now(), num(raw.seenAt, Date.now()));
  for (const lv of LEVELS) { const v = whole(obj(raw.stars)[lv.i], 0, 0, 3); if (v) s.stars[lv.i] = v; const f = whole(obj(raw.fails)[lv.i], 0, 0, 9); if (f) s.fails[lv.i] = f; }
  for (const id of TRAIN_ORDER) { const v = whole(obj(raw.training)[id], 0, 0, TRAINING[id].max); if (v) s.training[id] = v; }
  for (const id of HELPER_ORDER) { const v = whole(obj(raw.helpers)[id], 0, 0, HELPERS[id].max); if (v) s.helpers[id] = v; }
  for (const id of TOY_ORDER) { const v = whole(obj(raw.toys)[id], 0, 0, TOY_MAX); if (v) s.toys[id] = v; }
  if (s.toys[raw.toy]) s.toy = raw.toy;
  if (Array.isArray(raw.mods)) s.mods = MOD_ORDER.filter(id => raw.mods.includes(id));
  for (const slot of WARDROBE_ORDER) {
    const have = Array.isArray(obj(raw.owned)[slot]) ? raw.owned[slot] : [];
    for (const id of Object.keys(WARDROBE[slot].items)) if (have.includes(id) && !s.owned[slot].includes(id)) s.owned[slot].push(id);
    const on = obj(raw.wear)[slot]; if (s.owned[slot].includes(on)) s.wear[slot] = on;
  }
  for (const id of DEX_ORDER) { const v = whole(obj(raw.dex)[id], 0); if (v) s.dex[id] = v; if (obj(raw.met)[id] || v) s.met[id] = 1; }
  if (Array.isArray(raw.newMice)) s.newMice = DEX_ORDER.filter(id => raw.newMice.includes(id) && s.met[id]);
  for (const k of Object.keys(obj(raw.tips)).slice(0, 40)) if (/^[a-z]{1,16}$/.test(k)) s.tips[k] = 1;
  s.fat = num(raw.fat, .12, 0, 2.4); s.pets = whole(raw.pets, 0, 0, 999);
  s.feast.best = whole(obj(raw.feast).best, 0); s.feast.runs = whole(obj(raw.feast).runs, 0);
  for (const k of Object.keys(s.totals)) s.totals[k] = num(obj(raw.totals)[k], s.totals[k]);
  for (const k of Object.keys(s.set)) if (typeof obj(raw.set)[k] === 'boolean') s.set[k] = raw.set[k];
  return s;
}

/* Is save a further along than save b? Starting over counts as newest. */
function isAhead(a, b) {
  if (a.epoch !== b.epoch) return a.epoch > b.epoch;
  if (Math.abs(a.life - b.life) > .5) return a.life > b.life;
  return a.at > b.at;
}

const Store = {
  save: freshSave(),
  local: false,                 // true once this browser has accepted a write
  doc: null, sure: false, busy: false, again: false, timer: 0, waiting: null, status: 'here',

  load(spare) {
    let raw = null;
    try { raw = JSON.parse(localStorage.getItem(SAVE_KEY)); } catch (e) { raw = null; }
    this.save = cleanSave(raw);
    if (spare) { const other = cleanSave(spare); if (isAhead(other, this.save)) this.save = other; }
  },
  /* Call after anything worth keeping. */
  commit() {
    this.save.at = Date.now();
    this.save.seenAt = Date.now();
    this.writeLocal();
    clearTimeout(this.timer);
    this.timer = setTimeout(() => this.push(), 1800);
  },
  writeLocal() {
    try { localStorage.setItem(SAVE_KEY, JSON.stringify(this.save)); this.local = true; } catch (e) { this.local = false; }
  },
  earn(n) { n = Math.max(0, finite(n, 0)); this.save.treats += n; this.save.life += n; },
  spend(n) { if (Math.floor(this.save.treats) < n) return false; this.save.treats = Math.max(0, this.save.treats - n); return true; },
  startOver() {
    const old = this.save, s = freshSave();
    s.epoch = old.epoch + 1; s.set = old.set;
    this.save = s; this.commit();
  },

  /* ---- copy in the player's own private storage ---- */
  async connect(onRemote) {
    try {
      const claude = window.claude;
      if (!claude || !claude.use) return;
      const [db, user] = await Promise.all([claude.use('db'), claude.use('user')]);
      if (!db || !user) return;
      const id = await user.id();
      if (!id) return;
      this.doc = db.doc('data/users/' + id + '/save');
      this.doc.onSnapshot(snap => {
        if (snap.metadata && snap.metadata.fromCache) return;     // wait for the real answer
        this.sure = true;
        this.status = 'account';
        if (snap.exists) {
          const remote = cleanSave(snap.data());
          if (isAhead(remote, this.save)) { this.waiting = remote; onRemote(); return; }
        }
        if (this.save.life > 0 && !(snap.exists && !isAhead(this.save, cleanSave(snap.data())))) this.push();
      }, () => { this.sure = false; this.status = 'here'; });
    } catch (e) { this.status = 'here'; }
  },
  /* Swaps in a save from another device. Only called between chases. */
  adopt() {
    if (!this.waiting) return false;
    const next = this.waiting; this.waiting = null;
    if (!isAhead(next, this.save)) return false;
    const set = this.save.set; this.save = next; this.save.set = set;
    this.writeLocal();
    return true;
  },
  async push() {
    if (!this.doc || !this.sure || this.waiting) return;
    if (this.busy) { this.again = true; return; }
    this.busy = true;
    try { await this.doc.set(JSON.parse(JSON.stringify(this.save))); this.status = 'account'; }
    catch (e) { this.status = 'here'; }
    this.busy = false;
    if (this.again) { this.again = false; clearTimeout(this.timer); this.timer = setTimeout(() => this.push(), 2500); }
  }
};

/* ---- questions the rest of the game asks about progress ---- */
const starsOf = i => Store.save.stars[i] || 0;
const clearedCount = () => LEVELS.filter(lv => starsOf(lv.i) > 0).length;
const isOpen = i => i === 0 || starsOf(i - 1) > 0;
const nextLevel = () => { const lv = LEVELS.find(l => !starsOf(l.i)); return lv ? lv.i : LEVELS.length - 1; };
const worldReached = () => LEVELS[nextLevel()].w;
const feastOpen = () => starsOf(4) > 0;
const totalStars = () => LEVELS.reduce((n, lv) => n + starsOf(lv.i), 0);
