extends RefCounted
## The rules of one chase. Nothing here draws or makes a sound: it keeps a
## list of `events` that the screen and the speakers read each frame.
## Distances are in units: a slim cat is about 110 long. x grows to the
## right, h is height above the floor.

const D = preload("res://game/data.gd")
const GRAVITY := 2100.0
const HANG := 190.0           ## slower than this, up or down, counts as the top of a jump
const FEAST_BOSSES := ["cheddar", "baroness", "shadow", "king", "mecha"]
const TOP_COMBO := 10         ## the multiplier goes no higher in a level,
const FEAST_COMBO := 25       ## and this far in the endless mode
const HEAT := 0.02            ## mice run this much faster for each step of it
const SLOWEST := 0.62         ## the share of its speed that a mouse waits for you at
const QUICK := 0.36           ## caught within this share of its time is quick
const DOUBLE_TIME := 8.0      ## seconds a x2 coin lasts
const SHELF := 96.0           ## how high the first shelf is, within one jump
const SHELF_2 := 190.0        ## and the one above it
const CLIMBERS := ["squeak", "dash", "gold", "ninja", "boing", "sling"] ## mice that like it up there
const LATE := 30.0            ## jumping this close to something is a close call


class Cat:
	var x := 0.0
	var h := 0.0
	var v := 0.0          ## speed built up by tapping
	var ve := 0.0         ## speed it is really moving at
	var vh := 0.0
	var ground := true
	var jumps := 0
	var fat := 0.0
	var stun := 0.0
	var inv := 0.0
	var slow := 0.0
	var zoom := 0.0       ## how full the zoomies ring is, 0 to 100
	var zoom_t := 0.0
	var boost := 0.0
	var lunge := 0.0
	var chomp := 0.0
	var buffer := 0.0     ## a jump pressed a moment too early
	var slam := false
	var wiggle := 0.0
	var on: Thing = null  ## the shelf it stands on
	var late := 0.0       ## just ran off an edge: a jump still counts


class Mouse:
	var id := 0
	var type := ""
	var trait_id := ""
	var boss := false
	var decoy := false
	var scale := 1.0
	var x := 0.0
	var x0 := 0.0
	var h := 0.0
	var vh := 0.0
	var v := 0.0
	var hp := 1
	var hp0 := 1
	var base := 0.0
	var hole := 0.0
	var spare := 0.0               ## how much of the way there is a present
	var val := 0.0
	var fat := 0.0
	var entry: Dictionary = {}
	var t := 0.0
	var born := 0.0
	var act := "run"
	var at := 0.0
	var at0 := 1.0
	var mul := 1.0
	var count := 0
	var step := 0
	var cool := 0.0
	var cool2 := 0.0
	var charges := 2
	var used := false
	var phased := false
	var dug := false
	var popped := false
	var pilot := false
	var high := false
	var slow := 0.0
	var stun := 0.0
	var freeze := 0.0
	var lure := 0.0
	var daze := 0.0
	var boost := 0.0
	var inv := 0.0
	var hurt := 0.0
	var life := 99.0
	var thud_at := 0.0
	var beam: Thing = null
	var dead := false
	var asked: Thing = null    ## the last shelf it made up its mind about

	func set_act(name: String, time: float) -> void:
		act = name
		at = time
		at0 = time


## Anything that isn't a cat or a mouse: obstacles, treats, toys in
## flight and things thrown at you.
class Thing:
	var id := 0
	var kind := ""
	var x := 0.0
	var h := 0.0
	var vx := 0.0
	var vh := 0.0
	var g := 0.0
	var r := 16.0
	var t := 0.0
	var life := 9.0
	var time := 0.0
	var w := 0.0
	var tall := 0.0
	var type := "solid"
	var state := "ok"
	var back := false
	var down := false
	var pull := false
	var high := false
	var hit := false
	var hits: Array[int] = []
	var aim: Mouse = null
	var dead := false
	# only for show, once it has been knocked over
	var fly := 0.0
	var off := 0.0
	var slide := 0.0
	var turn := 0.0
	var tumbling := false
	# shelves and what stands on them
	var shelf: Thing = null
	var skin := ""           ## the world it was made for
	var items := 0
	var gone := 0
	var near := false          ## the cat jumped at the last moment
	var passed := false


var level: Dictionary = {}
var endless := false
var stats: D.Stats
var toy := "yarn"
var toy_lv := 1
var rng := RandomNumberGenerator.new()
var view := 330.0             ## how far ahead of the cat the screen shows
var world := 0
var phase := "ready"          ## ready, run, snack, won, lost, done
var timer := 1.7
var t := 0.0
var dt := 0.0
var stop := 0.0               ## brief freeze on impact
var events: Array[Dictionary] = []
var cat := Cat.new()
var health := 6               ## in half hearts
var health_max := 6
var score := 0
var combo := 1                ## the multiplier: up with every catch, down when things go wrong
var best_combo := 1
var double_t := 0.0           ## seconds left of a x2 coin
var crowd := 1                 ## how many run in this wave
var hurry := 0.0              ## how much faster the mice run because you are so quick
var treats := 0
var caught := 0
var escaped := 0
var streak := 0
var tally: Dictionary = {}
var best_streak := 0
var air_catches := 0
var bonks := 0
var taps := 0
var fat_max := 0.0
var charge := 0.7
var mice: Array[Mouse] = []
var props: Array[Thing] = []
var pickups: Array[Thing] = []
var hazards: Array[Thing] = []
var ledges: Array[Thing] = []
var rollers: Array[Thing] = []
var smooth := 0               ## jumped over this many things in a row without a bump
var shield := false           ## a bubble that takes one bump
var rock_t := 3.0             ## seconds to the next falling rock
var knocked := 0              ## things pushed off shelves
var shots: Array[Thing] = []
var next_id := 1
var gen_x := 520.0
var wave_no := 0
var gap_t := 0.0
var gold_next := false
var pending_snack := false
var offered: Array = []
var snacks: Array = []
var cleared := false
var lost_by := ""             ## "escape", "hurt" or "boss"
var roster: Array[Dictionary] = []
var total := 0
var waves: Array = []


## level_index 0 to 39, or -1 for Midnight feast.
func _init(level_index: int, p_stats: D.Stats, p_toy: String, p_toy_lv: int, rng_seed: int) -> void:
	stats = p_stats
	toy = p_toy
	toy_lv = maxi(1, p_toy_lv)
	rng.seed = rng_seed
	endless = level_index < 0
	if not endless:
		var facts := D.level(level_index)
		D.apply_twist(stats, facts.twist)
		stats.shelf = facts.shelf
		stats.bounce = facts.bounce
		stats.gap = facts.gap
	cat.fat = stats.fat_start
	fat_max = stats.fat_start
	health = stats.lives * 2
	health_max = health
	if not endless:
		level = D.level(level_index)
		world = level.w
		for i in level.waves.size():
			var list: Array = level.waves[i].duplicate()
			if stats.crowd and i % 2 == 1 and not _has_boss(list):
				list.append("squeak")
			waves.append(list)
			for code: String in list:
				_enlist(code, i)


func _has_boss(list: Array) -> bool:
	for code: String in list:
		if D.is_boss(code.split("+")[0]):
			return true
	return false

func say(type: String, data: Dictionary = {}) -> void:
	data["type"] = type
	events.append(data)

func mult() -> float:
	return 1.0 + 0.2 * wave_no + 0.006 * wave_no * wave_no if endless else float(D.WORLDS[level.w].mult)

func speed_now() -> float:
	return 198.0 + 5.5 * wave_no + 0.23 * wave_no * wave_no if endless else float(level.spd)

## The better it goes, the faster they run. That keeps a chase exciting for
## two quick thumbs and for one slow finger.
func heat() -> float:
	return 1.0 + HEAT * (combo - 1) + hurry

## Adds points, multiplied by whatever is running. Returns what was added.
func gain(points: float) -> int:
	var got := roundi(points * combo * (2.0 if double_t > 0.0 else 1.0) * stats.reward)
	score += got
	return got

func _set_combo(n: int) -> void:
	n = clampi(n, 1, FEAST_COMBO if endless else TOP_COMBO)
	if n == combo:
		return
	say("combo", {"from": combo, "to": n})
	combo = n
	best_combo = maxi(best_combo, combo)

## Takes half hearts away. Returns false if that was the last of them.
func _ouch(halves: int, why: String) -> bool:
	if phase == "lost":
		return false
	if stats.rush or phase == "won":
		return true                          # nothing to lose in a treat rush, or after the last mouse
	health = maxi(0, health - halves)
	if health > 0:
		return true
	phase = "lost"
	lost_by = why
	timer = 1.8
	say("lost", {"why": why})
	return false

func gravity() -> float:
	return GRAVITY * stats.grav * float(D.WORLDS[world].grav)

func front() -> float:
	return 58.0 + 12.0 * minf(1.2, cat.fat)

func zooming() -> bool:
	return cat.zoom_t > 0.0

func unstoppable() -> bool:
	return cat.zoom_t > 0.0 or cat.boost > 0.0

func gap_to(m: Mouse) -> float:
	return m.x - 24.0 * m.scale - (cat.x + front())

func target() -> Mouse:
	var best: Mouse = null
	for m in mice:
		if not m.dead and not m.decoy and (best == null or m.x < best.x):
			best = m
	return best

func _any_mouse() -> bool:
	for m in mice:
		if not m.dead:
			return true
	return false

func _enlist(code: String, wave: int) -> Dictionary:
	var parts := code.split("+")
	var entry := {"type": parts[0], "trait": parts[1] if parts.size() > 1 else "", "status": "waiting", "wave": wave, "bonus": parts[0] == "gold" and not stats.rush}
	roster.append(entry)
	if not entry.bonus:
		total += 1
	return entry


# ---------------- things the player does ----------------

func tap() -> void:
	if phase == "done" or phase == "snack":
		return
	taps += 1
	if phase == "ready":
		cat.wiggle = minf(1.0, cat.wiggle + 0.12)
		say("tap", {"soft": true})
		return
	push(1.0)
	if cat.zoom_t <= 0.0 and phase == "run":
		cat.zoom = minf(100.0, cat.zoom + stats.zoom_tap)
	if stats.toy:
		add_charge(0.006 * stats.charge)
	if cat.stun > 0.0:
		cat.stun = maxf(0.0, cat.stun - 0.05)
	cat.fat = maxf(0.0, cat.fat - 0.0011 * stats.fat_burn)
	say("tap")

func push(power: float) -> void:
	var heavy := 1.0 - 0.24 * minf(1.0, cat.fat)
	var room := maxf(0.0, 1.0 - pow(cat.v / stats.top, 4.0))
	cat.v += stats.tap * power * heavy * room

func add_charge(amount: float) -> void:
	if charge >= 1.0:
		return
	charge = minf(1.0, charge + amount)
	if charge >= 1.0:
		say("charged")

func jump() -> bool:
	if phase != "run" and phase != "won":
		return false
	if cat.stun > 0.12:
		cat.buffer = 0.14
		return false
	if cat.ground or cat.late > 0.0:
		return _take_off(1.0)
	if cat.jumps < stats.jumps:
		cat.slam = false
		return _take_off(0.86)
	# pressed again in the air: that only counts just before landing. People
	# press the button more than once, and that must never cut a jump short.
	cat.buffer = 0.16
	return false

## Drops the cat like a stone, for landing on something. Only on purpose.
## On a shelf it means: down from there.
func slam() -> bool:
	if cat.ground and cat.on != null and (phase == "run" or phase == "won"):
		cat.on = null
		cat.ground = false
		cat.jumps = 1
		cat.h -= 8.0
	if cat.ground or cat.slam or (phase != "run" and phase != "won"):
		return false
	cat.slam = true
	cat.buffer = 0.0
	cat.vh = minf(cat.vh, -640.0)
	say("slam")
	return true

## A jump hangs for a moment at the top and comes down softer than it went
## up. Where gravity is low already, it is left as it is.
func _pull() -> float:
	var pull := gravity()
	if cat.slam or cat.vh > HANG:
		return pull
	var soft := smoothstep(0.34, 1.0, pull / GRAVITY)
	return pull * lerpf(1.0, 0.5 if cat.vh > -HANG else 0.66, soft)

func _take_off(power: float) -> bool:
	cat.vh = stats.jump * 1.055 * pow(gravity() / GRAVITY, 0.35) * (1.0 - 0.07 * minf(1.0, cat.fat)) * power
	if cat.ground or cat.late > 0.0:
		# at the very last moment?
		for p in props:
			var d := p.x - p.w * 0.36 - (cat.x + 30.0)
			if p.state == "ok" and p.type in ["solid", "slip", "gap"] and p.h < cat.h + 20.0 and p.h > cat.h - 20.0 and d > -12.0 and d < LATE:
				p.near = true
	cat.ground = false
	cat.on = null
	cat.late = 0.0
	cat.jumps += 1
	cat.buffer = 0.0
	cat.slam = false
	say("jump", {"second": cat.jumps > 1})
	return true

## Thrown up by a toaster, a mushroom or the like.
func _bounce(p: Thing) -> void:
	cat.vh = 1010.0 * pow(gravity() / GRAVITY, 0.4) * (1.0 - 0.05 * minf(1.0, cat.fat))
	cat.ground = false
	cat.on = null
	cat.jumps = 1
	cat.slam = false
	cat.buffer = 0.0
	p.t = 0.0
	say("bounce", {"p": p})

## Returns true if the toy went off.
func use_toy() -> bool:
	if not stats.toy or phase != "run" or charge < 1.0 or cat.stun > 0.0:
		say("notoy")
		return false
	var in_view: Array[Mouse] = []
	for m in mice:
		if not m.dead and gap_to(m) < 640.0:
			in_view.append(m)
	if in_view.is_empty():
		say("notoy")
		return false
	var mx := cat.x + front()
	var mh := cat.h + 34.0
	var first := target()
	if first == null:
		first = in_view[0]
	var time: float = D.TOYS[toy].base * D.toy_power(toy_lv)
	match toy:
		"yarn":
			var o := _shot("yarn", mx, maxf(16.0, mh - 10.0), 17.0, time)
			o.vx = cat.ve + 430.0
			o.vh = 40.0
		"fish":
			var o := _shot("fish", mx, mh + 12.0, 25.0, time)
			o.vx = cat.ve + 560.0
			o.aim = first
		"hairball":
			_lob_shot(_shot("hairball", mx, mh, 15.0 + 11.0 * minf(1.2, cat.fat), time), first, 0.5, 0.0)
		"bait":
			_lob_shot(_shot("bait", mx, mh, 14.0, time), first, 0.55, 190.0)
		"laser":
			var m := _toy_target(in_view)
			if m == null:
				say("notoy")
				return false
			m.daze = time * 0.6 if m.boss else time
			say("laserpointer", {"m": m})
		"cone":
			var list := _touchable(in_view)
			if list.is_empty():
				say("notoy")
				return false
			for m in list:
				m.freeze = time * 0.45 if m.boss else time
				if m.act == "hop" or m.act == "float":
					m.vh = minf(m.vh, 0.0)
			say("cone", {"list": list})
		"zap":
			var list := _touchable(in_view)
			if list.is_empty():
				say("notoy")
				return false
			for m in list:
				_pop(m)
				m.stun = maxf(m.stun, time * 0.5 if m.boss else time)
				hurt(m, 2 if toy_lv >= 4 else 1, "toy")
			say("zap", {"list": list})
		"cuke":
			cat.boost = time
			cat.v = maxf(cat.v, stats.top * 0.8)
			if cat.ground:
				_take_off(0.8)
			say("cuke")
	charge = 0.0
	say("toy", {"id": toy})
	return true

func touchable(m: Mouse) -> bool:
	return not m.dead and not m.phased and not m.dug

func _touchable(list: Array[Mouse]) -> Array[Mouse]:
	var out: Array[Mouse] = []
	for m in list:
		if touchable(m):
			out.append(m)
	return out

func _toy_target(list: Array[Mouse]) -> Mouse:
	var best: Mouse = null
	for m in list:
		if touchable(m) and not m.decoy and (best == null or m.x < best.x):
			best = m
	return best

func _thing(kind: String, x: float, h: float, r: float) -> Thing:
	var o := Thing.new()
	o.id = next_id
	next_id += 1
	o.kind = kind
	o.x = x
	o.h = h
	o.r = r
	return o

func _shot(kind: String, x: float, h: float, r: float, time: float) -> Thing:
	var o := _thing(kind, x, h, r)
	o.time = time
	shots.append(o)
	return o

## Throws a toy so it lands on (or a little past) a moving mouse.
func _lob_shot(o: Thing, m: Mouse, time: float, past: float) -> void:
	o.g = 1500.0
	o.vx = (m.x + m.v * time + past - o.x) / time
	o.vh = (0.0 - o.h) / time + 0.5 * o.g * time

func _hazard(kind: String, x: float, h: float, r: float, vx := 0.0) -> Thing:
	var z := _thing(kind, x, h, r)
	z.vx = vx
	hazards.append(z)
	return z

func _pickup(kind: String, x: float, h: float) -> void:
	pickups.append(_thing(kind, x, h, 12.0))

## A mouse throws something at where the cat is going to be.
func _lob(m: Mouse, kind: String, time: float) -> void:
	var h := 44.0 * m.scale + m.h
	var tx := cat.x + 24.0 + cat.ve * time
	var z := _hazard(kind, m.x - 14.0, h, 17.0 if kind == "rocket" else 14.0, (tx - m.x) / time)
	z.g = 1100.0
	z.vh = (14.0 - h) / time + 0.5 * z.g * time

func _leap(m: Mouse, power: float) -> void:
	m.vh = power * pow(gravity() / GRAVITY, 0.35)


# ---------------- waves ----------------

func _spawn(code: String, order: int, entry: Dictionary) -> Mouse:
	var parts := code.split("+")
	var def: Dictionary = D.MICE[parts[0]]
	var tr: Dictionary = D.TRAITS[parts[1]] if parts.size() > 1 else {}
	var depth: float = mini(24, wave_no) if endless else 24.0 * float(level.i) / (D.LEVEL_COUNT - 1)
	var m := Mouse.new()
	m.id = next_id
	next_id += 1
	m.type = parts[0]
	m.trait_id = parts[1] if parts.size() > 1 else ""
	m.boss = def.get("boss", false)
	m.decoy = m.type == "decoy"
	m.scale = float(def.get("scale", 1.0)) * float(tr.get("scale", 1.0))
	m.hp = int(def.hp) + int(tr.get("hp", 0)) + (0 if m.type == "gold" else stats.extra_hp) + (1 if stats.giant and not m.boss and m.type != "decoy" else 0)
	if endless and m.boss:
		m.hp = roundi(m.hp * (0.8 + wave_no / 60.0))
	m.hp0 = m.hp
	m.base = speed_now() * float(def.spd) * float(tr.get("spd", 1.0))
	var time: float = 14.5 - 0.16 * depth + float(def.extra) + (m.hp - int(def.hp)) * (6.0 if m.boss else 4.0) + order * 3.0
	if not endless and not m.boss:
		# some levels are hard enough as they are: a later hole, and nobody runs
		# any faster because of it
		m.spare = m.base * float(level.more)
	m.x = cat.x + front() + (330.0 if m.boss else view + 40.0) + order * 180.0
	m.x0 = m.x
	m.hole = m.x + m.base * time + m.spare
	m.v = cat.ve * 0.6
	m.val = float(def.val) * float(tr.get("val", 1.0))
	m.fat = float(def.fat) * (0.6 if tr.has("scale") else 1.0)
	if stats.giant and not m.boss and not m.decoy:
		m.scale *= 1.42
		m.val *= 1.5
		m.fat *= 1.5
	m.entry = entry
	m.t = rng.randf_range(0.0, 6.0)
	m.at = rng.randf_range(0.7, 1.3)
	m.step = 0 if rng.randf() < 0.5 else 1
	if m.type == "float":
		m.h = 90.0
	if not entry.is_empty():
		entry.status = "running"
	mice.append(m)
	say("spawn", {"m": m})
	return m

func _next_wave() -> void:
	if endless:
		waves.append(_make_wave(wave_no))
	var list: Array = waves[wave_no]
	var entries: Array[Dictionary] = []
	if endless:
		for code: String in list:
			entries.append(_enlist(code, wave_no))
	else:
		for e in roster:
			if e.wave == wave_no and e.status == "waiting":
				entries.append(e)
	crowd = maxi(1, list.size())
	for i in list.size():
		_spawn(list[i], i, entries[i])
	if gold_next:
		gold_next = false
		_spawn("gold", list.size(), _enlist("gold", wave_no))
	say("wave", {"n": wave_no, "boss": _has_boss(list)})

func _make_wave(n: int) -> Array:
	if n % 10 == 9:
		@warning_ignore("integer_division")
		return [FEAST_BOSSES[(n / 10) % 5]]
	var pool: Array[String] = ["squeak", "dash"]
	var intro := {"snap": 2, "boing": 3, "chunk": 4, "dig": 6, "float": 7, "sling": 9, "ninja": 11, "tin": 13, "boo": 15}
	for id: String in intro:
		if n >= intro[id]:
			pool.append(id)
			if n < intro[id] + 4:
				pool.append(id)
	if n > 12:
		pool.remove_at(0)
	var list: Array = [_one(pool, n)]
	if n >= 5 and rng.randf() < minf(0.55, (n - 4) * 0.06):
		list.append(_one(pool, n))
	if n >= 4 and rng.randf() < 0.1:
		list.append("gold")
	if stats.crowd and n % 2 == 1:
		list.append("squeak")
	return list

func _one(pool: Array[String], n: int) -> String:
	var code: String = pool[rng.randi() % pool.size()]
	if n >= 8 and rng.randf() < minf(0.5, (n - 7) * 0.04):
		code += "+" + ["swift", "tough", "rich", "tiny"][rng.randi() % 4]
	return code


# ---------------- one tick ----------------

func step(delta: float) -> void:
	if phase == "done" or phase == "snack":
		return
	if stop > 0.0:
		stop -= delta
		return
	dt = delta
	t += delta
	if phase == "ready":
		timer -= delta
		cat.wiggle = maxf(0.0, cat.wiggle - delta * 0.35)
		if timer <= 0.0:
			phase = "run"
			cat.v = stats.base + 60.0 + 170.0 * cat.wiggle
			say("go")
			_next_wave()
		return
	_step_cat()
	_lay_track()
	_step_rollers()
	_step_rocks()
	_step_mice()
	_step_props()
	_step_shots()
	_step_hazards()
	_step_pickups()
	_bite()
	_flow()
	_tidy()

func _step_cat() -> void:
	var c := cat
	c.inv = maxf(0.0, c.inv - dt)
	c.slow = maxf(0.0, c.slow - dt)
	c.boost = maxf(0.0, c.boost - dt)
	c.lunge = maxf(0.0, c.lunge - dt)
	c.chomp = maxf(0.0, c.chomp - dt)
	c.buffer = maxf(0.0, c.buffer - dt)
	c.stun = maxf(0.0, c.stun - dt)
	c.late = maxf(0.0, c.late - dt)
	double_t = maxf(0.0, double_t - dt)
	if phase == "run":
		if stats.auto > 0.0:
			push(stats.auto * dt)
		if stats.toy:
			add_charge(dt / float(D.TOYS[toy].cd) * stats.charge)
		if c.zoom_t <= 0.0 and c.zoom >= 100.0 and c.stun <= 0.0 and _any_mouse():
			c.zoom = 0.0
			c.zoom_t = stats.zoom_time
			c.v = maxf(c.v, stats.top * 0.62)
			c.slow = 0.0
			say("zoomies")
	if c.zoom_t > 0.0 and (phase != "run" or _any_mouse()):
		c.zoom_t = maxf(0.0, c.zoom_t - dt)
	var drag := stats.drag * (1.0 - 0.24 * minf(1.0, c.fat))
	c.v = _damp(c.v, stats.base if phase == "run" else 0.0, drag if phase == "run" else 2.2)
	var ve := c.v
	if c.zoom_t > 0.0:
		ve = ve * 1.45 + 60.0
	if c.boost > 0.0:
		ve = maxf(ve, stats.top * 1.3)
	if c.slow > 0.0:
		ve *= 0.58
	if c.stun > 0.0:
		ve *= 0.35
	if not c.ground and phase == "run":
		ve = maxf(ve, 215.0)
	c.ve = _damp(c.ve, ve, 14.0)
	c.x += c.ve * dt
	if c.ground and c.on != null and c.x - 6.0 > c.on.x + c.on.w:
		# ran out of shelf
		c.on = null
		c.ground = false
		c.jumps = 1
		c.vh = 0.0
		c.late = 0.11
	if not c.ground:
		var was := c.h
		c.vh -= _pull() * dt
		c.h += c.vh * dt
		var floor_ := floor_under(c.x - 8.0, c.x + 26.0, was, c.h) if c.vh <= 0.0 else null
		if c.h <= 0.0 or floor_ != null:
			c.h = floor_.h if floor_ != null else 0.0
			c.on = floor_
			c.vh = 0.0
			c.ground = true
			c.jumps = 0
			_thud(c.slam)
			c.slam = false
			if c.buffer > 0.0 and c.stun <= 0.0:
				_take_off(1.0)
	elif c.buffer > 0.0 and c.stun <= 0.0:
		_take_off(1.0)
	fat_max = maxf(fat_max, c.fat)

## The shelf that something falling from `was` to `now` lands on.
func floor_under(x0: float, x1: float, was: float, now: float) -> Thing:
	var best: Thing = null
	for l in ledges:
		if x1 > l.x and x0 < l.x + l.w and was >= l.h - 1.0 and now <= l.h and (best == null or l.h > best.h):
			best = l
	return best

func _damp(from: float, to: float, rate: float) -> float:
	return to + (from - to) * exp(-rate * dt)

## A heavy cat landing shakes the floor.
func _thud(slam: bool) -> void:
	var f := minf(1.2, cat.fat)
	var strong := f >= 0.55 or (slam and f >= 0.2)
	say("land", {"strong": strong})
	if not strong:
		return
	if cat.on != null:
		# everything on the shelf hops off
		for p in props:
			if p.shelf == cat.on and p.state == "ok" and slam:
				_knock(p)
		return
	var reach := 70.0 + 130.0 * f
	for m in mice:
		if m.dead or m.phased or m.h > 24.0 or m.thud_at > t or gap_to(m) > reach:
			continue
		m.thud_at = t + 2.4
		if m.dug:
			m.dug = false
			m.set_act("dizzy" if m.boss else "rise", 1.6 if m.boss else 0.9)
			say("rise", {"m": m})
		else:
			m.stun = maxf(m.stun, 0.22 if m.boss else 0.45)
		say("shaken", {"m": m})

func _lay_track() -> void:
	if phase != "run":
		return
	while gen_x < cat.x + 1300.0:
		var x := gen_x
		var boss := false
		var hole := INF                      # the nearest way out
		for m in mice:
			if not m.dead:
				boss = boss or m.boss
				if absf(m.hole - x) < absf(hole - x):
					hole = m.hole
		var dens: float = (minf(1.0, 0.45 + wave_no * 0.03) if endless else float(level.obs)) * stats.obst * (0.55 if boss else 1.0)
		var tricks: float = minf(1.0, 0.25 + wave_no / 22.0) if endless else float(level.tricks)
		var roller: float = clampf((wave_no - 12) * 0.02, 0.0, 0.3) if endless else float(level.roller)
		var pace := maxf(cat.ve, 240.0)
		var last := x                        # where the last thing of this group stands
		var special := "" if boss or absf(hole - x) < 1000.0 else _special()
		var clear := absf(hole - x) >= 170.0
		if special == "shelf":
			last = _put_ledge(x, pace, tricks, dens)
		elif special == "bounce":
			last = _put_bounce(x, pace)
		elif special == "gap":
			last = _put_gap(x, pace, tricks)
		elif clear and rng.randf() < minf(0.95, dens * 1.15):
			var roll_ := rng.randf()
			var hang := 0.5 if stats.hang else tricks * 0.34
			if roll_ < hang:
				# hangs down: stay on the floor
				_put_high(x)
				if stats.spill or rng.randf() < 0.6:
					for i in range(-2, 3):
						_pickup("treat", x + i * 38.0, 22.0)
				if not boss and rng.randf() < tricks * 0.6:
					last = x + pace * 0.95
					_put_prop(last)
			elif roll_ < hang + tricks * 0.26 and not boss:
				# two in a row, for one good jump
				last = x + pace * 0.3
				_put_prop(x, true)
				_put_prop(last, true)
				if stats.spill or rng.randf() < 0.7:
					for i in range(-1, 4):
						_pickup("treat", x + i * pace * 0.1, 112.0)
			else:
				_put_prop(x)
				if stats.spill or rng.randf() < 0.55:
					for i in range(-2, 3):
						_pickup("treat", x + i * 42.0, 74.0 + 46.0 * cos(i * 0.62))
						if stats.spill:
							_pickup("treat", x + i * 42.0, 108.0 + 46.0 * cos(i * 0.62))
		elif stats.spill or rng.randf() < 0.6:
			for i in (8 if stats.spill else 4):
				_pickup("treat", x + i * 38.0, 24.0)
				if stats.spill:
					_pickup("treat", x + i * 38.0 + 19.0, 54.0)
		if clear and special == "" and not boss and not stats.rush and rng.randf() < roller * dens:
			# something round, on its way to you: it starts when you can see it
			var r := _thing("roller", last + pace * 1.15 + 120.0, 0.0, 20.0)
			r.skin = D.WORLDS[world].id
			rollers.append(r)
			last = r.x
		var roll := rng.randf()
		if roll < 0.045:
			_pickup("catnip", last + 190.0, 60.0)
		elif roll < 0.045 + (0.016 if health < health_max else 0.0) + (0.03 if health <= 2 else 0.0):
			_pickup("milk", last + 190.0, 60.0)
		elif roll > 0.955 and (endless or level.i >= 2):
			_pickup("double", last + 190.0, 96.0)
		elif roll > 0.925 and not shield and (endless or level.i >= 4):
			_pickup("bubble", last + 190.0, 78.0)
		var calm := 720.0 - 300.0 * minf(1.0, dens * 0.8) - 100.0 * tricks
		gen_x = last + maxf(calm * rng.randf_range(0.85, 1.25), pace * lerpf(1.2, 0.95, tricks))

## Sets them rolling when they come into view.
func _step_rollers() -> void:
	for i in range(rollers.size() - 1, -1, -1):
		var r := rollers[i]
		if r.x - cat.x < view + 170.0:
			var z := _hazard("roller", r.x, 0.0, 20.0, -110.0 - 60.0 * rng.randf())
			z.skin = r.skin
			z.life = 9.0
			rollers.remove_at(i)
			say("rolling", {"z": z})

## Now and then something bigger than an obstacle.
func _special() -> String:
	var shelf := stats.shelf
	var bounce := stats.bounce
	var gap := stats.gap
	if endless:
		shelf = clampf((wave_no - 1) * 0.03, 0.0, 0.17)
		bounce = clampf((wave_no - 3) * 0.02, 0.0, 0.1)
		gap = clampf((wave_no - 9) * 0.02, 0.0, 0.13)
	if String(D.WORLDS[world].gap) == "":
		gap = 0.0
	var roll := rng.randf()
	if roll < shelf:
		return "shelf"
	if roll < shelf + bounce:
		return "bounce"
	return "gap" if roll < shelf + bounce + gap else ""

## A shelf to jump on, with treats and with things that ask to be pushed off.
func _put_ledge(x: float, pace: float, tricks: float, dens: float) -> float:
	var l := _ledge(x + 40.0, SHELF, clampf(pace * rng.randf_range(1.2, 1.75), 360.0, 680.0))
	var upstairs := rng.randf() < 0.45
	_fill(l, 110.0, l.w * (0.4 if upstairs else 1.0) - 40.0, 0.8)
	for i in int((l.w - 40.0) / 42.0):
		_pickup("treat", l.x + 26.0 + i * 42.0, l.h + 30.0)
	if upstairs:
		var u := _ledge(l.x + l.w * 0.42, SHELF_2, l.w * rng.randf_range(0.6, 0.85))
		_fill(u, 100.0, u.w - 40.0, 0.7)
		for i in int((u.w - 30.0) / 40.0):
			_pickup("treat", u.x + 22.0 + i * 40.0, u.h + 28.0)
			_pickup("treat", u.x + 22.0 + i * 40.0 + 20.0, u.h + 58.0)
		var roll := rng.randf()
		if roll < 0.55:
			_pickup("double" if roll < 0.2 else ("bubble" if roll < 0.35 else ("catnip" if roll < 0.45 else "milk")), u.x + u.w - 30.0, u.h + 48.0)
	if rng.randf() < dens * (0.45 + 0.4 * tricks):
		_put_prop(l.x + l.w * rng.randf_range(0.35, 0.6), true)
	return l.x + l.w

func _ledge(x: float, h: float, w: float) -> Thing:
	var l := _thing("ledge", x, h, 0.0)
	l.w = w
	l.skin = D.WORLDS[world].id
	l.type = "ledge"
	ledges.append(l)
	return l

## Puts things on a shelf, from here to there.
func _fill(l: Thing, from: float, to: float, share: float) -> void:
	var at := from
	while at < to:
		if rng.randf() < share:
			var list: Array = D.WORLDS[world].knocks
			var p := _thing(list[rng.randi() % list.size()], l.x + at, l.h, 0.0)
			p.w = 30.0
			p.tall = 30.0
			p.type = "shelf"
			p.shelf = l
			l.items += 1
			props.append(p)
		at += rng.randf_range(62.0, 104.0)

## Something springy on the floor, and a trail of treats to show the way up.
func _put_bounce(x: float, pace: float) -> float:
	var p := _thing("bounce", x, 0.0, 0.0)
	p.w = 58.0
	p.tall = 26.0
	p.type = "bounce"
	p.skin = D.WORLDS[world].id
	p.t = 9.0
	props.append(p)
	var v := 1010.0 * pow(gravity() / GRAVITY, 0.4)
	var h := 0.0
	var time := 0.0
	var next := 0.12
	var top := false
	while h >= 0.0 and time < 3.0:
		time += 0.02
		var soft := smoothstep(0.34, 1.0, gravity() / GRAVITY)
		v -= gravity() * (1.0 if v > HANG else lerpf(1.0, 0.5 if v > -HANG else 0.66, soft)) * 0.02
		h += v * 0.02
		if v < 0.0 and not top:
			top = true
			var roll := rng.randf()
			if roll < 0.4:
				_pickup("double" if roll < 0.15 else ("bubble" if roll < 0.28 else "catnip"), x + pace * time, h + 74.0)
		if time > next and h > 40.0:
			next += 0.095
			_pickup("treat", x + pace * time, h + 36.0)
	return x + pace * time

## No floor here.
func _put_gap(x: float, pace: float, tricks: float) -> float:
	var p := _thing("gap", x, 0.0, 0.0)
	p.w = minf(lerpf(96.0, 150.0, tricks) * rng.randf_range(0.9, 1.15), pace * 0.42 + 20.0)
	p.x += p.w * 0.5
	p.tall = 1.0
	p.type = "gap"
	p.skin = D.WORLDS[world].id
	props.append(p)
	for i in range(-2, 3):
		_pickup("treat", p.x + i * 46.0, 78.0 + 46.0 * cos(i * 0.62))
	return p.x + p.w * 0.5

## Rocks from the sky: a shadow first, then the bang, then something to jump.
func _step_rocks() -> void:
	if phase != "run" or not (stats.rocks or (endless and world == 4)):
		return
	rock_t -= dt
	if rock_t > 0.0:
		return
	rock_t = rng.randf_range(3.2, 5.0) * (1.0 if stats.rocks else 1.8)
	for m in mice:
		if m.boss and not m.dead:
			return
	var x := cat.x + maxf(cat.ve, 240.0) * rng.randf_range(1.3, 1.6) + 50.0
	for p in props:
		if absf(p.x - x) < 130.0 + p.w * 0.5 and p.h < 20.0:
			return
	for l in ledges:
		if x > l.x - 60.0 and x < l.x + l.w + 60.0:
			return
	var z := _hazard("rock", x, 640.0, 24.0)
	z.vh = -640.0
	z.life = 3.0
	say("rockfall", {"z": z})

func _molehill(x: float) -> void:
	var p := _thing("mound", x, 0.0, 0.0)
	p.w = D.PROPS.mound.w
	p.tall = D.PROPS.mound.h
	props.append(p)

## Something to jump over, of the kind this world has.
func _put_prop(x: float, solid := false) -> void:
	var list: Array = D.WORLDS[world].props
	var kind: String = list[rng.randi() % list.size()]
	if stats.only != "" and not solid and list.has(stats.only) and rng.randf() < 0.75:
		kind = stats.only
	while solid and D.PROPS[kind].has("kind"):
		kind = list[rng.randi() % list.size()]
	var p := _thing(kind, x, 0.0, 0.0)
	p.w = D.PROPS[kind].w
	p.tall = D.PROPS[kind].h
	p.type = D.PROPS[kind].get("kind", "solid")
	props.append(p)

## Something that hangs down over the way: only trouble if you jump.
func _put_high(x: float) -> void:
	var kind: String = "wash" if stats.hang else D.WORLDS[world].high
	var p := _thing(kind, x, D.HIGH_UP, 0.0)
	p.w = D.PROPS[kind].w
	p.tall = D.PROPS[kind].h
	p.type = "high"
	props.append(p)

func _step_mice() -> void:
	# a brain can add decoys while we are looping, so walk a copy
	for m: Mouse in mice.duplicate():
		if m.dead:
			continue
		m.t += dt
		m.born += dt
		m.at -= dt
		m.slow = maxf(0.0, m.slow - dt)
		m.stun = maxf(0.0, m.stun - dt)
		m.freeze = maxf(0.0, m.freeze - dt)
		m.lure = maxf(0.0, m.lure - dt)
		m.daze = maxf(0.0, m.daze - dt)
		m.boost = maxf(0.0, m.boost - dt)
		m.inv = maxf(0.0, m.inv - dt)
		m.hurt = maxf(0.0, m.hurt - dt)
		m.cool = maxf(0.0, m.cool - dt)
		m.life = maxf(0.0, m.life - dt)
		var gap := gap_to(m)
		var held := m.freeze > 0.0 or m.stun > 0.0 or m.lure > 0.0
		if held or m.daze > 0.0:
			m.at += dt                       # its plan waits while it is stuck
		elif m.born > 0.35:
			_think(m, gap)
		if m.dead:
			continue
		var want := m.base * stats.mouse * m.mul * (heat() if phase == "run" else 1.0)
		if gap > view - 120.0:
			# it likes to see your face: near the edge of the screen it keeps to your
			# speed, so you can see who you are after. Unless you are really slow
			var far := clampf((gap - view) / 200.0, 0.0, 1.0)
			want = lerpf(want, clampf(cat.ve * (0.97 - 0.4 * far), want * (SLOWEST - 0.15 * far), want), smoothstep(view - 120.0, view + 10.0, gap))
		elif gap < 110.0 and not m.boss:
			want *= 1.05                     # panics
		if m.born < 0.35:
			want *= 0.5
		if m.boost > 0.0:
			want = maxf(want, m.base * stats.mouse) + 330.0
			if m.boss:
				want = maxf(want, cat.ve + 330.0)   # always gets clear of you, however fast you are
		if m.slow > 0.0:
			want *= 0.38
		if m.daze > 0.0:
			want = want * 0.3 if m.boss else -minf(150.0, m.base * 0.5)
		if held:
			want = 0.0
		if phase == "lost":
			want = m.base * 1.4
		m.v = _damp(m.v, want, 16.0 if held else 9.0)
		m.x += m.v * dt
		var flying := (m.type == "float" and not m.popped) or m.act == "hover"
		if not flying or m.freeze > 0.0 or m.stun > 0.0:
			if m.h > 0.0 or m.vh > 0.0:
				var was := m.h
				m.vh -= gravity() * (0.92 if m.act == "hop" else 1.0) * dt
				m.h += m.vh * dt
				var on := floor_under(m.x - 6.0, m.x + 6.0, was, m.h) if m.vh <= 0.0 and not m.boss else null
				if on != null:
					m.h = on.h
					m.vh = 0.0
				elif m.h <= 0.0:
					m.h = 0.0
					m.vh = 0.0
					if m.act == "fallen":
						say("stomp", {"m": m, "soft": true})
		if m.boss:
			_smash_props(m)
		else:
			_hop_props(m)
		# Untouchable mice stay just ahead: the cat never runs past one.
		var nose := cat.x + front() + 24.0 * m.scale - 12.0
		if m.x < nose and not _can_bite(m):
			m.x = nose
		if m.x >= m.hole and phase == "run" and (m.h < 60.0 or m.boss or (m.type == "float" and not m.popped)):
			_escape(m)

func _hop_props(m: Mouse) -> void:
	if m.vh != 0.0 or m.dug or m.phased or m.v < 60.0:
		return
	if m.h <= 0.0 and CLIMBERS.has(m.type) and m.act != "hop":
		for l in ledges:
			var d := l.x - m.x
			if l != m.asked and d > -20.0 and d < 26.0 + m.v * 0.12 and l.h < SHELF + 20.0:
				m.asked = l
				if rng.randf() < 0.6 and absf(m.hole - l.x - l.w) > 300.0:
					m.vh = sqrt(2.0 * gravity() * (l.h + 34.0))
					m.h = 0.1
					say("hop", {"m": m})
					return
	for p in props:
		if p.state != "ok" or p.type == "high" or p.type == "bounce" or absf(p.h - m.h) > 12.0:
			continue
		var d := p.x - m.x
		if p.type == "gap":
			# a good run-up and over it
			d -= p.w * 0.5
			if d > -30.0 and d < 24.0:
				var time := (p.w + 46.0) / maxf(120.0, m.v)
				m.vh = maxf(250.0, 0.5 * gravity() * time)
				m.h = 0.1
				return
			continue
		if d > -10.0 and d < 40.0:
			if m.type == "tin":
				p.state = "broken"
				say("smash", {"p": p, "by": m})
			elif m.act != "hop":
				m.vh = 300.0 * sqrt(gravity() / GRAVITY)
				m.h = 0.1
			return

func _smash_props(m: Mouse) -> void:
	if m.dug or m.h > 60.0:
		return
	for p in props:
		if p.state == "ok" and p.type in ["solid", "slip", "goo"] and absf(p.x - m.x) < 46.0:
			p.state = "broken"
			say("smash", {"p": p, "by": m})

func _escape(m: Mouse) -> void:
	m.dead = true
	if not m.entry.is_empty():
		m.entry.status = "gone"
	say("escape", {"m": m})
	if m.type == "gold":
		return                               # Goldies are a bonus, losing one is free
	escaped += 1
	streak = 0
	cat.v *= 0.7
	_set_combo(1)
	hurry = maxf(-0.06, hurry - 0.22)
	_ouch(health if m.boss else 2, "boss" if m.boss else "escape")

func _can_bite(m: Mouse) -> bool:
	if m.dead or m.phased or m.dug or m.inv > 0.0:
		return false
	if cat.ground:
		return m.h > cat.h - 40.0 and m.h <= cat.h + 50.0
	return absf((m.h + 16.0 * m.scale) - (cat.h + 40.0)) < 84.0 + 14.0 * (m.scale - 1.0)

func _bite() -> void:
	if phase != "run" or cat.stun > 0.0 or cat.lunge > 0.14:
		return
	var reach := stats.pounce + (0.0 if cat.ground else 16.0) + (14.0 if cat.zoom_t > 0.0 else 0.0)
	var best: Mouse = null
	var best_gap := 1.0e9
	for m in mice:
		if m.born < 0.3 or not _can_bite(m):
			continue
		var gap := gap_to(m)
		if gap <= reach and gap < best_gap:
			best = m
			best_gap = gap
	if best == null:
		return
	cat.lunge = 0.2
	cat.chomp = 0.3
	hurt(best, 1, "bite")

## Toys wear a mouse down, but only a bite can catch it.
func hurt(m: Mouse, amount: int, by: String) -> void:
	if m.dead:
		return
	if m.decoy:
		m.dead = true
		say("puff", {"m": m})
		return
	var by_bite := by == "bite"
	var n := amount if by_bite else mini(amount, m.hp - 1)
	if n <= 0:
		return
	m.hp -= n
	if m.hp <= 0:
		_catch(m)
		return
	gain(50.0 if m.boss else 20.0)
	m.hurt = 0.4
	m.inv = 0.5 if by_bite else 0.12
	if by_bite:
		m.boost = 0.8 if m.boss else 0.55
		m.stun = 0.0
		m.freeze = 0.0
		m.lure = 0.0
		m.daze = 0.0
		m.slow *= 0.3
		cat.v *= 0.8
		stop = 0.05
		if m.act == "hover":
			m.at = 0.0
	say("hurt", {"m": m, "by": by})
	if m.type == "mecha" and not m.pilot and m.hp <= 3:
		m.pilot = true
		m.scale = 1.0
		m.dug = false
		m.phased = false
		m.h = maxf(m.h, 30.0)
		m.vh = 420.0
		m.stun = 0.5
		if m.beam != null:
			m.beam.dead = true
			m.beam = null
		m.set_act("run", 1.4)
		say("break", {"m": m})
	elif m.type == "shadow" and (m.hp == 5 or m.hp == 3 or m.hp == 1):
		_hide_among_copies(m)
	elif m.boss and by_bite and m.act != "hover" and not m.pilot:
		m.set_act("run", 0.45)                  # and hits back

func _hide_among_copies(m: Mouse) -> void:
	var from := m.x
	var mine := rng.randi_range(0, 2)
	var old := m.x
	for i in 3:
		var x: float = cat.x + front() + [190.0, 285.0, 380.0][i]
		if i == mine:
			m.x = maxf(x, old + 60.0)
			continue
		var d := _spawn("decoy", 0, {})
		d.x = x + (40.0 if i > mine else 0.0)
		d.scale = m.scale
		d.base = m.base
		d.hole = INF
		d.life = 6.0
		d.v = m.v
		d.born = 0.4
	m.inv = 0.35
	m.boost = 0.2
	m.set_act("smoke", 0.5)
	say("vanish", {"m": m, "from": from})

func _catch(m: Mouse) -> void:
	var air := not cat.ground and cat.h > 24.0
	m.dead = true
	if not m.entry.is_empty():
		m.entry.status = "caught"
	streak += 1
	var bonus := 1.0 + 0.1 * (combo - 1)
	var got := maxi(1, roundi(m.val * mult() * stats.treat * stats.reward * bonus * (1.5 if air else 1.0)))
	treats += got
	var used := (m.born * m.base) / maxf(1.0, m.hole - m.spare - m.x0)
	var quick := used < QUICK and not m.boss and m.type != "gold"
	# a bunch caught quickly counts for less than all of its mice one by one
	hurry = clampf(hurry + (0.62 - used) * 0.62 / (sqrt(crowd) if used < 0.62 else 1.0), -0.06, 1.4)
	var points := gain(m.val * 10.0 * (1.5 if air else 1.0) * (1.25 if quick else 1.0))
	_set_combo(combo + (2 if air else 1))
	if m.entry.is_empty() or not m.entry.bonus:
		caught += 1
	tally[m.type] = tally.get(m.type, 0) + 1
	best_streak = maxi(best_streak, streak)
	if air:
		air_catches += 1
	cat.fat = minf(2.4, cat.fat + m.fat)
	if cat.zoom_t <= 0.0:
		cat.zoom = minf(100.0, cat.zoom + 6.0)
	add_charge(0.05)
	stop = 0.22 if m.boss else 0.07
	if m.boss:
		for o in mice:
			if o.decoy:
				o.dead = true
		for z in hazards:
			z.dead = true
	say("catch", {"m": m, "got": got, "points": points, "air": air, "quick": quick, "streak": streak})

func _pop(m: Mouse) -> void:
	if m.type != "float" or m.popped:
		return
	m.popped = true
	m.vh = 0.0
	m.set_act("oops", 1.1)
	say("pop", {"m": m})

func _step_props() -> void:
	for p in props:
		p.t += dt
		if p.type == "gap":
			_step_gap(p)
			continue
		if p.type == "bounce":
			if p.t > 0.3 and cat.h <= p.tall and cat.vh <= 0.0 and cat.on == null and absf(cat.x + 6.0 - p.x) < p.w * 0.5 + 6.0 and cat.stun <= 0.1:
				_bounce(p)
			continue
		if p.state != "ok":
			continue
		var half := p.w * 0.36
		if p.type == "shelf":
			if cat.h > p.h - 34.0 and cat.h < p.h + p.tall and cat.x + 40.0 > p.x - half and cat.x - 24.0 < p.x + half:
				_knock(p)
			continue
		if not p.passed and cat.x - 12.0 > p.x + half:
			p.passed = true
			if not cat.ground and p.type != "high":
				_cleared(p)
		if p.type == "high":
			# its underside is above a cat on the floor, however fat
			if cat.x + 34.0 < p.x - half or cat.x - 20.0 > p.x + half or cat.h < D.HIGH_FREE:
				continue
		elif cat.x + 30.0 < p.x - half or cat.x - 12.0 > p.x + half or cat.h > p.tall * 0.72:
			continue
		if unstoppable() or ((stats.smash or cat.fat >= 1.0) and p.type == "solid"):
			p.state = "used" if p.type in ["slip", "goo"] else "broken"
			if p.state == "broken":
				var got := maxi(1, roundi(mult() * stats.reward))
				treats += got
				say("smash", {"p": p, "got": gain(10.0)})
			continue
		if cat.inv > 0.0:
			continue
		p.state = "knocked" if p.type == "solid" else "used"
		if p.type == "high":
			cat.vh = minf(cat.vh, -120.0)
		if p.type == "goo":
			cat.slow = 1.1
			smooth = 0
			say("goo", {"p": p})
		else:
			_bonk("slip" if p.type == "slip" else "prop", p)

func _step_gap(p: Thing) -> void:
	if p.passed:
		return
	if cat.x - 14.0 > p.x + p.w * 0.5:
		p.passed = true
		if p.state == "ok" and not cat.ground:
			_cleared(p)
		return
	if p.state != "ok" or not cat.ground or cat.on != null or absf(cat.x + 6.0 - p.x) > p.w * 0.5 - 14.0 or unstoppable():
		return
	# in it goes, and out again like a cat out of a bath
	p.state = "used"
	_bonk("gap", p)
	if phase == "run":
		cat.vh = 640.0 * pow(gravity() / GRAVITY, 0.35)
		cat.ground = false
		cat.jumps = stats.jumps
		cat.slam = false
	say("fall", {"p": p})

## Over it without a scratch.
func _cleared(p: Thing) -> void:
	smooth += 1
	gain(8.0)
	if p.near:
		if cat.zoom_t <= 0.0:
			cat.zoom = minf(100.0, cat.zoom + 4.0)
		say("close", {"p": p, "got": gain(25.0)})
	if smooth % 5 == 0:
		if cat.zoom_t <= 0.0:
			cat.zoom = minf(100.0, cat.zoom + 8.0)
		say("smooth", {"n": smooth, "got": gain(12.0 * minf(25.0, smooth))})

## Things on shelves have one purpose in life.
func _knock(p: Thing) -> void:
	p.state = "knocked"
	p.shelf.gone += 1
	knocked += 1
	say("knock", {"p": p, "got": gain(12.0)})
	if p.shelf.gone == p.shelf.items and p.shelf.items >= 3:
		say("sweep", {"p": p, "got": gain(70.0)})

func _bonk(kind: String, what: Thing) -> bool:
	if unstoppable() or cat.inv > 0.0 or phase == "won" or phase == "lost":
		return false
	if shield:
		shield = false
		cat.inv = 1.3
		say("shieldpop", {"what": what})
		return false
	cat.stun = 0.4 if kind == "slip" else 0.5
	cat.v *= 0.55 if kind == "slip" else 0.4
	cat.inv = 1.5
	bonks += 1
	smooth = 0
	say("bonk", {"kind": kind, "what": what})
	_set_combo(ceili(combo * 0.5))
	hurry = maxf(-0.06, hurry - 0.04)
	_ouch(1, "hurt")
	return true

func _step_shots() -> void:
	for o in shots:
		if o.dead:
			continue
		o.t += dt
		if o.kind == "yarn":
			_step_yarn(o)
		elif o.kind == "fish":
			_step_fish(o)
		elif o.kind == "hairball" or not o.down:
			_step_lobbed(o)
		else:
			for m in mice:
				if touchable(m) and m.h < 60.0 and absf(m.x - o.x) < 24.0 + 10.0 * m.scale:
					m.lure = maxf(m.lure, o.time * 0.45 if m.boss else o.time)
					o.dead = true
					say("nibble", {"m": m})
					break
			if o.t > 5.0 or o.x < cat.x - 200.0:
				o.dead = true

func _step_yarn(o: Thing) -> void:
	if o.h > o.r or o.vh > 0.0:
		o.vh -= 1500.0 * dt
		o.h = maxf(o.r, o.h + o.vh * dt)
		if o.h == o.r:
			o.vh = -o.vh * 0.4 if o.vh < -120.0 else 0.0
	o.x += o.vx * dt
	for m in mice:
		if touchable(m) and m.h < 60.0 and absf(m.x - o.x) < o.r + 22.0 * m.scale:
			m.slow = maxf(m.slow, o.time * 0.6 if m.boss else o.time)
			if m.act == "hop":
				m.vh = minf(m.vh, 0.0)
			o.dead = true
			say("tangle", {"m": m})
			if m.decoy:
				hurt(m, 1, "toy")
			break
	if o.t > 2.4:
		o.dead = true

func _step_fish(o: Thing) -> void:
	if not o.back:
		var goal := 40.0
		if o.aim != null and not o.aim.dead:
			goal = o.aim.h + 18.0 * o.aim.scale
		o.h = _damp(o.h, goal, 7.0)
		o.x += (o.vx - 500.0 * o.t) * dt
		if o.t > 0.72:
			o.back = true
			o.hits.clear()
	else:
		var to := Vector2(cat.x + 40.0 - o.x, cat.h + 44.0 - o.h)
		var far := to.length()
		if far > 0.01:
			to *= (620.0 + cat.ve) * dt / far
			o.x += to.x
			o.h += to.y
		if far < 46.0:
			o.dead = true
			add_charge(0.12)
			say("caughtfish")
	for m in mice:
		if touchable(m) and not o.hits.has(m.id) and Vector2(m.x - o.x, m.h + 18.0 * m.scale - o.h).length() < o.r + 24.0 * m.scale:
			o.hits.append(m.id)
			_pop(m)
			m.stun = maxf(m.stun, o.time * 0.4 if m.boss else o.time)
			say("fishhit", {"m": m})
			hurt(m, 1, "toy")
	if o.t > 3.0:
		o.dead = true

func _step_lobbed(o: Thing) -> void:
	o.vh -= o.g * dt
	o.x += o.vx * dt
	o.h += o.vh * dt
	var hit := false
	if o.kind == "hairball":
		for m in mice:
			if touchable(m) and Vector2(m.x - o.x, m.h + 18.0 * m.scale - o.h).length() < o.r + 20.0 * m.scale:
				hit = true
				break
	if o.h <= 4.0 or hit:
		if o.kind == "bait":
			o.down = true
			o.h = 0.0
			o.t = 0.0
			say("baitdown", {"o": o})
			return
		o.dead = true
		var reach := 62.0 + o.r * 2.2
		for m in mice:
			if touchable(m) and absf(m.x - o.x) < reach + 14.0 * m.scale and absf(m.h - o.h) < 90.0:
				_pop(m)
				m.stun = maxf(m.stun, o.time * 0.4 if m.boss else o.time)
				hurt(m, 1, "toy")
		say("splat", {"x": o.x, "h": maxf(0.0, o.h), "r": reach})
	elif o.t > 3.0:
		o.dead = true

func _step_hazards() -> void:
	var nose := front()
	for z in hazards:
		if z.dead:
			continue
		z.t += dt
		z.life -= dt
		if z.kind == "laser":
			var m := z.aim
			if m == null or m.dead or m.pilot or z.life <= 0.0:
				z.dead = true
				continue
			z.x = m.x
			if z.t > 0.06 and (cat.h > 40.0 if z.high else cat.h < 26.0) and not z.hit:
				z.hit = true
				_bonk("laser", z)
			continue
		if z.kind == "rock":
			z.h += z.vh * dt
			if z.h <= 0.0:
				z.dead = true
				say("groundhit", {"z": z})
				var p := _thing("rock", z.x, 0.0, 0.0)
				p.w = D.PROPS.rock.w
				p.tall = D.PROPS.rock.h
				props.append(p)
				continue
		z.x += z.vx * dt
		if z.g > 0.0:
			z.vh -= z.g * dt
			z.h += z.vh * dt
			if z.h <= 4.0:
				z.dead = true
				say("groundhit", {"z": z})
				continue
		if z.x < cat.x - 320.0 or z.life <= 0.0:
			z.dead = true
			continue
		var dx := absf(z.x - clampf(z.x, cat.x - 18.0, cat.x + nose - 16.0))
		if z.kind in ["trap", "shock", "wheel", "guard", "roller"]:
			if dx > z.r * 0.7:
				continue
			if z.kind == "guard" and not cat.ground and cat.vh < 0.0 and cat.h < 62.0 and cat.h > 4.0:
				_stomp_guard(z)
				continue
			var tall: float = {"trap": 14.0, "shock": 20.0, "wheel": 36.0, "guard": 34.0, "roller": 32.0}[z.kind]
			if cat.h > tall:
				continue
			if unstoppable():
				if z.kind == "guard":
					_stomp_guard(z)
				else:
					z.dead = true
					say("groundhit", {"z": z})
				continue
			if _bonk(z.kind, z) and z.kind != "shock":
				z.dead = true
		else:
			var nh := clampf(z.h, cat.h + 6.0, cat.h + 52.0 + 16.0 * minf(1.0, cat.fat))
			if Vector2(dx, z.h - nh).length() > z.r:
				continue
			z.dead = true
			if unstoppable():
				say("groundhit", {"z": z})
			elif z.kind == "blob":
				if cat.inv <= 0.0:
					cat.slow = 1.25
					cat.inv = 0.5
					bonks += 1
					say("cheesed", {"z": z})
			else:
				_bonk(z.kind, z)

func _stomp_guard(z: Thing) -> void:
	z.dead = true
	if not cat.ground:
		cat.vh = 430.0
	treats += maxi(1, roundi(3.0 * mult() * stats.reward))
	cat.fat = minf(2.4, cat.fat + 0.02)
	say("stompguard", {"z": z, "got": gain(40.0)})

func _step_pickups() -> void:
	var reach := stats.magnet + (90.0 if cat.zoom_t > 0.0 else 0.0)
	for p in pickups:
		p.t += dt
		var to := Vector2(cat.x + 26.0 - p.x, cat.h + 38.0 - p.h)
		var far := to.length()
		if far < reach or p.pull:
			p.pull = true
			if far > 0.01:
				to *= (520.0 + cat.ve) * dt / far
				p.x += to.x
				p.h += to.y
		if far < 44.0:
			p.dead = true
			match p.kind:
				"treat":
					var got := maxi(1, roundi(mult() * stats.reward))
					treats += got
					gain(5.0)
					say("treat", {"p": p, "got": got})
				"double":
					double_t = DOUBLE_TIME
					say("double", {"p": p})
				"catnip":
					if cat.zoom_t <= 0.0:
						cat.zoom = minf(100.0, cat.zoom + 45.0)
					else:
						cat.zoom_t += 1.0
					say("catnip", {"p": p})
				"milk":
					health = mini(health + 2, health_max)
					say("milk", {"p": p})
				"bubble":
					shield = true
					say("shield", {"p": p})
		elif p.x < cat.x - 260.0:
			p.dead = true

func _flow() -> void:
	if phase == "won" or phase == "lost":
		timer -= dt
		if timer <= 0.0:
			phase = "done"
			say("done")
		return
	for m in mice:
		if not m.dead and not m.decoy:
			gap_t = -1.0
			return
	if gap_t < 0.0:                          # the wave has just ended
		gap_t = 0.85
		wave_no += 1
		if endless and wave_no % 10 == 0:
			@warning_ignore("integer_division")
			world = (wave_no / 10) % D.WORLDS.size()
			say("world", {"w": world})
			# nothing of the old world may hang on in the new one
			for list: Array[Thing] in [props, ledges]:
				for i in range(list.size() - 1, -1, -1):
					if list[i].x > cat.x + 500.0:
						list.remove_at(i)
			rollers.clear()
			gen_x = cat.x + 520.0
		if not endless and wave_no >= waves.size():
			phase = "won"
			cleared = true
			timer = 1.6
			say("won")
			return
		pending_snack = wave_no % 5 == 0 if endless else int(level.snack) == wave_no
	gap_t -= dt
	if gap_t <= 0.0:
		if pending_snack:
			pending_snack = false
			offered = _offer_snacks()
			phase = "snack"
			gap_t = 0.5
			say("snacktime")
			return
		_next_wave()
		gap_t = -1.0

func _offer_snacks() -> Array:
	var pool: Array = []
	for id: String in D.SNACKS:
		# in Midnight feast most snacks come round only once
		if D.snack_allowed(id, stats) and (not snacks.has(id) or id in ["milk", "lunch", "idol"]):
			pool.append(id)
	var list: Array = []
	while list.size() < 3 and not pool.is_empty():
		list.append(pool.pop_at(rng.randi() % pool.size()))
	return list

func choose_snack(id: String) -> bool:
	if phase != "snack" or not D.SNACKS.has(id):
		return false
	D.apply_snack(id, stats)
	match id:
		"milk":
			health_max = mini(health_max + 2, 10)
			health = mini(health + 2, health_max)
		"lunch": cat.fat = minf(2.4, cat.fat + 0.3)
		"idol": gold_next = true
	snacks.append(id)
	offered = []
	phase = "run"
	say("snack", {"id": id})
	return true

func _tidy() -> void:
	for i in range(mice.size() - 1, -1, -1):
		if mice[i].dead:
			mice.remove_at(i)
	for list: Array[Thing] in [shots, hazards, pickups]:
		for i in range(list.size() - 1, -1, -1):
			if list[i].dead:
				list.remove_at(i)
	for i in range(props.size() - 1, -1, -1):
		if props[i].x + props[i].w < cat.x - 420.0:
			props.remove_at(i)
	while not ledges.is_empty() and ledges[0].x + ledges[0].w < cat.x - 420.0:
		ledges.remove_at(0)

## One star for getting through, the others for points.
func stars() -> int:
	if endless:
		return 0
	return 3 if score >= level.stars[2] else (2 if score >= level.stars[1] else 1)

## What the owner makes of it all.
func result() -> Dictionary:
	var all := caught + escaped if endless else total
	var share := float(caught) / all if all > 0 else 0.0
	var tier := 1 if caught > 0 else 0
	if endless:
		tier = 3 if caught >= 25 else (2 if caught >= 10 else tier)
	elif cleared and tier > 0:
		tier = stars()
	var pay: float = 4.0 * caught + 0.5 * caught * caught if endless else (9.0 + 2.2 * total) * float(D.WORLDS[level.w].mult) * share
	var chonk := 1.0 + 0.3 * minf(1.5, cat.fat)
	return {"cleared": cleared, "stars": stars() if cleared else 0, "tier": tier,
		"reward": roundi(pay * float(D.REWARDS[tier].mult) * stats.reward * chonk), "treats": treats, "caught": caught, "total": all,
		"escaped": escaped, "score": score, "combo": best_combo, "fat": cat.fat, "tally": tally, "waves": wave_no, "streak": best_streak, "air": air_catches,
		"bonks": bonks, "taps": taps, "fat_max": fat_max, "why": lost_by}


# ---------------- brains ----------------
# One small brain per mouse. Each frame it picks an action and sets m.mul,
# its share of normal running speed. gap = distance to the cat's mouth.

func _think(m: Mouse, gap: float) -> void:
	match m.type:
		"squeak": _think_squeak(m, gap)
		"dash": _think_dash(m)
		"snap": _think_snap(m, gap)
		"chunk": _think_chunk(m, gap)
		"boing": _think_boing(m, gap)
		"dig": _think_dig(m, gap)
		"float": _think_float(m)
		"sling": _think_sling(m, gap)
		"ninja": _think_ninja(m, gap)
		"tin":
			m.mul = 1.0
			if m.at <= 0.0:
				m.set_act("run", 3.0)
		"boo": _think_boo(m)
		"gold": _think_gold(m, gap)
		"decoy":
			m.mul = 1.0
			if m.life < 0.01:
				m.dead = true
		"cheddar": _think_cheddar(m, gap)
		"baroness": _think_baroness(m, gap)
		"shadow": _think_shadow(m, gap)
		"king": _think_king(m, gap)
		"mecha": _think_mecha(m, gap)

func _think_squeak(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	if m.act == "trip":
		m.mul = 0.3
		if m.at <= 0.0:
			m.set_act("run", rng.randf_range(2.2, 3.6))
	elif m.at <= 0.0:
		if gap < 330.0 and rng.randf() < 0.35:
			m.set_act("trip", 0.55)
			say("trip", {"m": m})
		else:
			m.set_act("run", rng.randf_range(1.2, 2.4))

func _think_dash(m: Mouse) -> void:
	if m.act == "pant":
		m.mul = 0.36
		if m.at <= 0.0:
			m.set_act("sprint", rng.randf_range(1.1, 1.5))
			say("sprint", {"m": m})
	else:
		m.mul = 1.42
		if m.act == "run":
			m.set_act("sprint", 1.2)
		elif m.at <= 0.0:
			m.set_act("pant", 1.1)

func _think_snap(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	if m.at > 0.0:
		return
	if m.act == "drop":
		m.set_act("run", rng.randf_range(1.3, 2.1))
	elif gap < view and gap > 60.0:
		_hazard("trap", m.x - 30.0, 0.0, 17.0)
		m.set_act("drop", 0.25)
		say("drop", {"m": m})
	else:
		m.set_act("run", 0.4)

func _think_chunk(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	if m.act == "windup":
		m.mul = 0.55
		if m.at <= 0.0:
			_hazard("shock", m.x - 26.0, 0.0, 20.0, -190.0)
			say("stomp", {"m": m})
			m.set_act("run", rng.randf_range(2.2, 3.0))
	elif m.at <= 0.0:
		m.set_act("windup" if gap > 40.0 and gap < view else "run", 0.6 if gap > 40.0 and gap < view else 0.4)

func _think_boing(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	if m.act == "hop":
		m.mul = 1.12
		if m.h <= 0.0 and m.vh <= 0.0:
			m.set_act("land", 0.3)
			m.cool = 0.75
		return
	if m.act == "land":
		m.mul = 0.4
		if m.at <= 0.0:
			m.set_act("run", rng.randf_range(0.7, 1.3))
		return
	if m.at <= 0.0 or (gap < 95.0 and m.cool <= 0.0):
		_leap(m, 720.0)
		m.set_act("hop", 9.0)
		say("hop", {"m": m})

func _think_dig(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	match m.act:
		"dive":
			m.mul = 0.5
			if m.at <= 0.0:
				m.dug = true
				m.set_act("under", rng.randf_range(1.1, 1.5))
		"under":
			m.mul = 1.28
			if m.at <= 0.0:
				m.dug = false
				m.set_act("rise", 0.7)
				say("rise", {"m": m})
		"rise":
			m.mul = 0.22
			if m.at <= 0.0:
				m.set_act("run", rng.randf_range(1.5, 2.2))
		_:
			if m.at <= 0.0:
				if gap < view + 60.0:
					m.set_act("dive", 0.28)
					say("dive", {"m": m})
				else:
					m.set_act("run", 0.5)

func _think_float(m: Mouse) -> void:
	if m.popped:
		m.mul = 0.1 if m.act == "oops" else 0.96
		if m.act == "oops" and m.at <= 0.0:
			m.set_act("run", 9.0)
		return
	m.mul = 1.0
	if m.act != "float":
		m.set_act("float", 9.0)
	m.h = _damp(m.h, 114.0 + 24.0 * sin(m.t * 1.9), 5.0)
	m.vh = 0.0

func _think_sling(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	if m.act == "aim":
		m.mul = 0.72
		if m.at <= 0.0:
			_lob(m, "blob", 0.78)
			say("throw", {"m": m})
			m.set_act("run", rng.randf_range(1.7, 2.5))
	elif m.at <= 0.0:
		var good := gap > 70.0 and gap < view + 20.0
		m.set_act("aim" if good else "run", 0.45 if good else 0.35)

func _think_ninja(m: Mouse, gap: float) -> void:
	m.mul = 1.2 if m.act == "smoke" else 1.0
	if m.act == "smoke" and m.at <= 0.0:
		m.set_act("run", 1.0)
	if gap < 58.0 and m.charges > 0 and m.act != "smoke":
		m.charges -= 1
		var from := m.x
		m.x += rng.randf_range(230.0, 280.0)
		m.inv = 0.2
		m.set_act("smoke", 0.3)
		say("vanish", {"m": m, "from": from})

func _think_boo(m: Mouse) -> void:
	m.mul = 1.05 if m.phased else 0.97
	if m.act == "fade":
		if m.at <= 0.0:
			m.phased = false
			m.set_act("solid", rng.randf_range(1.5, 2.0))
			say("fade", {"m": m})
	elif m.act != "solid":
		m.set_act("solid", rng.randf_range(0.8, 1.4))
	elif m.at <= 0.0:
		m.phased = true
		m.set_act("fade", rng.randf_range(1.0, 1.35))
		say("fade", {"m": m})

func _think_gold(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	if m.act == "burst":
		m.mul = 1.65
		if m.at <= 0.0:
			m.set_act("run", 5.0)
	elif gap < 90.0 and not m.used:
		m.used = true
		m.set_act("burst", 0.75)
		say("sprint", {"m": m})
	m.cool2 -= dt
	if m.cool2 <= 0.0 and gap < view + 200.0:
		m.cool2 = 0.34
		_pickup("treat", m.x - 20.0, 26.0)

## Something that flies at the height of a jumping cat: stay on the floor.
func _throw_high(m: Mouse, kind: String) -> void:
	var z := _hazard(kind, m.x - 40.0, 100.0, 16.0, -190.0)
	z.high = true
	say("throw", {"m": m})

func _think_cheddar(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	if m.act == "windup":
		m.mul = 0.95
		if m.at <= 0.0:
			if m.high:
				_throw_high(m, "pan")
			else:
				_hazard("wheel", m.x - 60.0, 0.0, 25.0, -150.0)
				say("roll", {"m": m})
			m.count -= 1
			m.high = m.hp <= 4 and rng.randf() < 0.45
			m.set_act("windup" if m.count > 0 else "tired", 0.62 if m.count > 0 else 1.9)
	elif m.act == "tired":
		m.mul = 0.34
		if m.at <= 0.0:
			m.set_act("run", rng.randf_range(1.0, 1.5))
	elif m.at <= 0.0:
		if gap < view + 40.0:
			m.count = 3 if m.hp <= 3 else (2 if m.hp <= 5 else 1)
			m.high = m.hp <= 4 and rng.randf() < 0.4
			m.set_act("windup", 0.65)
		else:
			m.set_act("run", 0.3)

func _think_baroness(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	match m.act:
		"aim":
			m.mul = 0.95
			if m.at <= 0.0:
				_lob(m, "clod", 0.85)
				say("throw", {"m": m})
				m.count -= 1
				if m.count > 0:
					m.set_act("aim", 0.45)
				else:
					m.set_act("dive", 0.35)
					say("dive", {"m": m})
		"dive":
			m.mul = 0.5
			if m.at <= 0.0:
				m.dug = true
				m.set_act("under", 1.5)
		"under":
			m.mul = 1.12
			if m.cool <= 0.0 and gap > 170.0:
				# leaves molehills behind, for you to jump
				m.cool = 0.62
				_molehill(m.x - 34.0)
			if m.at <= 0.0:
				m.dug = false
				m.set_act("dizzy", 1.8)
				say("rise", {"m": m})
		"dizzy":
			m.mul = 0.3
			if m.at <= 0.0:
				m.set_act("run", rng.randf_range(0.8, 1.3))
		_:
			if m.at <= 0.0:
				if gap < view + 40.0:
					m.count = 4 if m.hp <= 4 else 3
					m.set_act("aim", 0.5)
				else:
					m.set_act("run", 0.3)

func _think_shadow(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	match m.act:
		"aim":
			m.mul = 0.97
			if m.at <= 0.0:
				var z := _hazard("star", m.x - 40.0, 96.0 if m.high else 24.0, 15.0, -170.0)
				z.high = m.high
				say("throw", {"m": m})
				m.count -= 1
				if m.count > 0:
					m.high = rng.randf() < 0.4
					m.set_act("aim", 0.6)
				else:
					m.set_act("tired", 1.6)
		"tired":
			m.mul = 0.36
			if m.at <= 0.0:
				m.set_act("run", rng.randf_range(0.8, 1.2))
		"smoke":
			m.mul = 1.1
			if m.at <= 0.0:
				m.set_act("run", 0.8)
		_:
			if m.at <= 0.0:
				if gap < view + 40.0:
					m.count = 3 if m.hp <= 4 else 2
					m.high = rng.randf() < 0.35
					m.set_act("aim", 0.65)
				else:
					m.set_act("run", 0.3)

func _think_king(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	match m.act:
		"windup":
			m.mul = 0.95
			if m.at <= 0.0:
				if m.high:
					_throw_high(m, "wedge")
				else:
					_hazard("shock", m.x - 50.0, 0.0, 24.0, -200.0)
					say("stomp", {"m": m})
				m.count -= 1
				m.high = rng.randf() < 0.45
				m.set_act("windup" if m.count > 0 else "summon", 0.7)
		"summon":
			m.mul = 0.95
			if m.at <= 0.0:
				for i in (3 if m.hp <= 4 else 2):
					_hazard("guard", m.x - 40.0 + i * 175.0, 0.0, 20.0, -70.0)
				say("summon", {"m": m})
				m.set_act("shout", 2.2)
		"shout":
			m.mul = 0.3
			if m.at <= 0.0:
				m.set_act("run", rng.randf_range(1.0, 1.5))
		_:
			if m.at <= 0.0:
				if gap < view + 40.0:
					m.count = 3 if m.hp <= 5 else 2
					m.high = rng.randf() < 0.45
					m.set_act("windup", 0.7)
				else:
					m.set_act("run", 0.3)

func _think_mecha(m: Mouse, gap: float) -> void:
	m.mul = 1.0
	if m.pilot:
		m.mul = 0.3 if m.act == "trip" else 1.14
		if m.at <= 0.0:
			if m.act == "trip":
				m.set_act("run", rng.randf_range(1.2, 1.8))
			else:
				m.set_act("trip", 0.7)
				say("trip", {"m": m})
		return
	match m.act:
		"rockets":
			m.mul = 0.97
			if m.at <= 0.0:
				_lob(m, "rocket", 0.9)
				say("rocket", {"m": m})
				m.count -= 1
				m.set_act("rockets" if m.count > 0 else "hot", 0.5 if m.count > 0 else 1.5)
		"charge":
			m.mul = 0.97
			if m.at <= 0.0:
				m.set_act("laser", 0.45)
				m.beam = _hazard("laser", m.x, 0.0, 0.0)
				m.beam.aim = m
				m.beam.high = m.high
				m.beam.life = 0.45
				say("laser", {"m": m})
		"laser":
			m.mul = 0.97
			if m.at <= 0.0:
				m.beam = null
				m.set_act("hot", 1.5)
		"hover":
			m.mul = 0.9
			m.h = _damp(m.h, 100.0 + 10.0 * sin(m.t * 3.0), 5.0)
			m.vh = 0.0
			if m.cool <= 0.0 and gap > 90.0 and gap < view + 60.0:
				m.cool = 1.0
				_lob(m, "rocket", 0.8)
				say("rocket", {"m": m})
			if m.at <= 0.0:
				m.set_act("fallen", 1.5)
		"hot", "fallen":
			m.mul = 0.32
			if m.at <= 0.0:
				m.set_act("run", rng.randf_range(0.7, 1.1))
		_:
			if m.at <= 0.0:
				if gap > view + 40.0:
					m.set_act("run", 0.3)
					return
				m.step = (m.step + 1) % 3
				if m.step == 0:
					m.count = 4 if m.hp <= 8 else 3
					m.set_act("rockets", 0.6)
				elif m.step == 1:
					m.high = rng.randf() < 0.45
					m.set_act("charge", 0.95)
				else:
					m.set_act("hover", 3.4)
					say("hover", {"m": m})
