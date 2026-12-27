extends RefCounted
## Picks the right sprite for what a mouse is doing and draws it, along
## with whatever has happened to it (tangled, frozen, seeing stars...).

const Pen = preload("res://game/pen.gd")
const Chase = preload("res://game/chase.gd")
const D = preload("res://game/data.gd")
const LOW := ["squeak", "dash", "dig", "tin", "gold", "boo"] ## runs on four paws


## Things that are only for show, kept per mouse by the screen.
class Pose:
	var phase := 0.0
	var panic := 0.0
	var sees := 0.0


static func _k(m: Chase.Mouse) -> float:
	return clampf(1.0 - m.at / m.at0, 0.0, 1.0) if m.at0 > 0.0 else 0.0

## Loops run at the speed they were drawn for: the number after `t *` is how
## often a second they go round. Whatever runs keeps step with the floor.
static func frame(m: Chase.Mouse, v: Pose, t: float) -> String:
	var s := Art.sheet("mice/" + m.type)
	var k := _k(m)
	if m.type == "mecha" and m.pilot:
		return "pilotheld" if m.stun > 0.0 else s.loop("pilot", v.phase)
	if m.freeze > 0.0:
		return "ice"
	if m.type == "tin":
		var hp := clampi(m.hp, 1, 3)
		return "held%d" % hp if m.stun > 0.0 or m.lure > 0.0 else s.loop("hp%d" % hp, v.phase)
	if m.type == "boo":
		return s.loop("run", t * 1.432)
	if m.stun > 0.0:
		return "held"
	if m.lure > 0.0:
		return "ice"
	if m.type == "float":
		if m.act == "oops":
			return s.loop("oops", t * 2.07)
		if not m.popped:
			return s.loop("floatscared" if v.panic > 0.5 else "float", t * 1.91)
	match m.act:
		"pant": return s.loop("pant", t * 1.6)
		"drop": return s.loop("drop", v.phase)
		"windup", "dive", "rise", "rockets", "charge": return s.once(m.act, k)
		"hop": return s.loop("hop", t * 1.91)
		"land": return "land_0"
		"aim": return s.once("aimhigh" if m.type == "shadow" and m.high else "aim", k)
		"tired": return s.loop("tired", t * 1.432)
		"dizzy": return s.loop("dizzy", t * 0.955)
		"shout", "summon": return s.loop("shout", t * 1.114)
		"laser": return s.loop("laser", v.phase)
		"hover": return s.loop("hover", t * 1.114)
		"hot", "fallen": return s.loop("hot", t * 1.035)
	if not m.boss and not m.decoy and (v.panic > 0.5 or v.sees > 0.5):
		return s.loop("scared", v.phase)
	return s.loop("run", v.phase)

## One frame of a mouse with its feet at the pen. The balloon, and a ghost's
## bobbing, move by themselves.
static func figure(p: Pen, type: String, id: String, t: float, tint := Color.WHITE) -> void:
	var s := Art.sheet("mice/" + type)
	if type == "float" and id.begins_with("float"):
		var sway := sin(t * 2.2) * 0.08
		p.push()
		p.move(0.0, -22.0)
		p.turn(sway)
		p.move(0.0, 22.0)
		p.img(s, id, tint)
		p.move(4.4, -82.9)
		p.turn(sway * 1.5)
		p.size(1.0 + sin(t * 3.0) * 0.015, 1.0)
		p.img(s, "balloon", tint)
		p.pop()
	elif type == "boo" and id.begins_with("run"):
		p.push()
		p.move(0.0, sin(t * 5.0) * 2.8)
		p.img(s, id, tint)
		p.pop()
	else:
		p.img(s, id, tint)

## How tall a mouse stands, for putting things above its head.
static func height(m: Chase.Mouse) -> float:
	if m.pilot:
		return 62.0
	return (86.0 if m.boss else (48.0 if m.type in LOW else 58.0)) * m.scale

## (x, 0) is the floor under the mouse.
static func draw(p: Pen, m: Chase.Mouse, v: Pose, x: float, t: float) -> void:
	if m.dug:
		p.push()
		p.move(x, 0.0)
		p.size(m.scale, m.scale * (1.0 + 0.07 * sin(t * 31.0)))
		p.img(Art.things, "mound_%d" % (int(t * 9.0) % 2))
		p.pop()
		return
	var baked := 1.0
	if m.boss and not m.pilot:
		baked = float(D.MICE[m.type].scale)
	var k := m.scale / baked
	var act := _k(m)
	var up := sin(m.born / 0.35 * PI) * 26.0 if m.born < 0.35 else 0.0
	if m.act == "rise" or (m.act == "dizzy" and m.type == "baroness"):
		up = maxf(up, sin(minf(1.0, m.at0 * act / 0.3) * PI) * 24.0)      # pops out of the ground
	elif m.act == "trip":
		up = maxf(up, sin(minf(1.0, act * 1.7) * PI) * 9.0)
	var small := 1.0 - minf(0.55, m.h / 300.0)
	if not m.phased:
		p.oval(x, 2.0, 25.0 * m.scale * small, 4.6 * small, Color(0.12, 0.055, 0.2, 0.28))
	var shiver := sin(t * 50.0) * 1.4 if m.stun > 0.0 and m.freeze <= 0.0 else 0.0
	if m.trait_id == "swift":
		for i in 3:
			var y := -m.h - 10.0 - i * 11.0
			var x1 := x - 34.0 * m.scale - i * 7.0
			p.stroke(PackedVector2Array([Vector2(x1, y), Vector2(x1 - 20.0 - 8.0 * sin(t * 14.0 + i), y)]), 3.0, Color("8fe3ff80"))
	p.push()
	p.move(x + shiver, -m.h - up)
	p.size(-k if m.daze > 0.0 and m.v < -8.0 else k, k)
	match m.act:
		"trip": p.turn(0.5 * sin(minf(1.0, act * 1.25) * PI))
		"fallen": p.turn(0.2 * minf(1.0, act * 7.0) * minf(1.0, (1.0 - act) * 7.0))
		"hop":
			var q := clampf(m.vh / 700.0, -1.0, 1.0)
			p.size(1.0 - 0.12 * absf(q), 1.0 + 0.14 * absf(q))
		"land":
			var low := pow(1.0 - act, 1.5)
			p.size(1.0 + 0.22 * low, 1.0 - 0.28 * low)
	var fade := 1.0
	if m.phased:
		fade = 0.42
	elif m.type == "shadow" and m.act == "smoke":
		fade = 0.6
	var tint := Color(1, 1, 1, fade)
	if m.hurt > 0.0:
		tint = Color(1.0 + m.hurt * 2.0, 1.0 + m.hurt * 2.0, 1.0 + m.hurt * 2.0, fade)
	figure(p, m.type, frame(m, v, t + m.id * 0.37), t + m.id * 0.37, tint)
	p.pop()
	_effects(p, m, x, t, up)

static func _effects(p: Pen, m: Chase.Mouse, x: float, t: float, up: float) -> void:
	var top := m.h + up + height(m)
	if m.slow > 0.0:
		p.img_at(Art.things, "tangle", x, -m.h - 17.0 * m.scale, m.scale, sin(t * 9.0) * 0.05)
	if m.freeze > 0.0:
		var k := (top - m.h + 6.0) / 62.0
		p.push()
		p.move(x, -m.h)
		p.size(m.scale * (1.0 if not m.pilot else 1.0), k)
		p.img(Art.things, "ice")
		p.pop()
	elif m.stun > 0.0:
		for i in 3:
			var a := t * 6.0 + i * TAU / 3.0
			p.img_at(Art.bits, "starline", x + 6.0 + cos(a) * 19.0, -top - 4.0 + sin(a) * 5.0, 0.42)
	if m.lure > 0.0:
		p.img_at(Art.things, "wedge", x + 26.0 * m.scale, -7.0, 1.1)
		p.img_at(Art.things, "heart", x + 8.0, -top - 8.0 + sin(t * 8.0) * 3.0, 0.6)
	if not m.boss and m.hp0 > 1:
		for i in m.hp0:
			p.img_at(Art.things, "heart" if i < m.hp else "heart_off", x + (i - (m.hp0 - 1) / 2.0) * 13.0, -top - 14.0, 0.5)
	if m.stun <= 0.0 and m.freeze <= 0.0 and not m.dug:
		_steam(p, m, x, t, m.scale if not m.boss else m.scale * 0.82)
	if m.type == "gold":
		for i in 3:
			var q := fposmod(t * 0.9 + i / 3.0, 1.0)
			p.img_at(Art.bits, "spark", x - 16.0 + i * 17.0, -m.h - 14.0 - [16.0, 2.0, 11.0][i], 0.42 * sin(q * PI), t * 1.5 + i, Color("fffbe0"))
	if m.trait_id == "rich":
		for i in 3:
			var q := fposmod(t * 1.4 + i / 3.0, 1.0)
			p.img_at(Art.bits, "spark", x - 20.0 + i * 20.0, -m.h - 12.0 - q * 42.0, (5.0 * (1.0 - q) + 1.0) / 16.0, 0.0, Color("ffe14d"))
	if m.act in ["windup", "aim", "charge", "rockets", "summon"] and m.stun <= 0.0 and m.freeze <= 0.0 and m.lure <= 0.0:
		var high := m.act == "aim" and m.type == "shadow" and m.high
		p.img_at(Art.things, "warn_high" if high else "warn", x - 4.0, -top - (34.0 if m.hp0 > 1 and not m.boss else 20.0), 1.0 + 0.16 * sin(t * 22.0))

## Drops of sweat, stars and steam round someone who has had enough.
static func _steam(p: Pen, m: Chase.Mouse, x: float, t: float, k: float) -> void:
	if m.act == "pant" or m.act == "tired":
		var at := Vector2(8.0, -36.0) if m.act == "pant" else (Vector2(6.0, -78.0) if m.type == "cheddar" else Vector2(8.0, -66.0))
		for i in 4:
			var q := fposmod(t * 1.5 + i / 4.0, 1.0)
			var side := 1.0 if i % 2 else -1.0
			p.oval(x + (at.x + side * (8.0 + q * 14.0)) * k, -m.h + (at.y - q * 12.0 + q * q * 18.0) * k, 2.0 * k, 2.9 * k, Color(0.5, 0.85, 1.0, 1.0 - q))
	elif m.act == "dizzy" and m.type == "baroness":
		for i in 4:
			var a := t * 4.0 + i * TAU / 4.0
			p.img_at(Art.bits, "starline", x + (4.0 + cos(a) * 20.0) * k, -m.h + (-84.0 + sin(a) * 5.0) * k, 0.36 * k)
	elif m.act in ["hot", "fallen"] and m.type == "mecha" and not m.pilot:
		for i in 4:
			var q := fposmod(t * 1.1 + i / 4.0, 1.0)
			p.img_at(Art.bits, "dust", x + (-6.0 + sin(i * 4.0 + t) * 9.0 - q * 8.0) * k, -m.h + (-70.0 - q * 34.0) * k, (4.0 + q * 8.0) * k / 14.0, 0.0, Color(0.91, 0.94, 0.96, (1.0 - q) * 0.75))
