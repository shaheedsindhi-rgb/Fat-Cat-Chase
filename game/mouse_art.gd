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

static func _by_k(n: int, k: float) -> int:
	return clampi(int(k * n), 0, n - 1)

static func _loop(n: int, x: float) -> int:
	return int(floorf(fposmod(x, 1.0) * n)) % n

static func frame(m: Chase.Mouse, v: Pose, t: float) -> String:
	var k := _k(m)
	var stride := _loop(8, v.phase)
	if m.type == "mecha" and m.pilot:
		return "pilotheld" if m.stun > 0.0 else "pilot_%d" % stride
	if m.freeze > 0.0:
		return "ice"
	if m.type == "tin":
		var hp := clampi(m.hp, 1, 3)
		return "held%d" % hp if m.stun > 0.0 or m.lure > 0.0 else "hp%d_%d" % [hp, stride]
	if m.type == "boo":
		return "run_%d" % _loop(8, t * 0.8)
	if m.stun > 0.0:
		return "held"
	if m.lure > 0.0:
		return "ice"
	if m.type == "float":
		if m.act == "oops":
			return "oops_%d" % _loop(2, t * 5.0)
		if not m.popped:
			return "floatscared_%d" % _loop(4, t * 0.35) if v.panic > 0.5 else "float_%d" % _loop(8, t * 0.35)
	match m.act:
		"pant": return "pant_%d" % _loop(4, t * 1.6)
		"drop": return "drop_%d" % _by_k(4, k)
		"windup": return "windup_%d" % _by_k(5 if m.type == "cheddar" else 4, k)
		"hop": return "hop_%d" % (0 if m.vh > 350.0 else (1 if m.vh > -150.0 else 2))
		"land": return "land_%d" % _by_k(3, k)
		"dive": return "dive_%d" % _by_k(3, k)
		"rise": return "rise_%d" % _by_k(4, k)
		"aim":
			if m.type == "shadow":
				return ("aimhigh_%d" if m.high else "aim_%d") % _by_k(4, k)
			return "aim_%d" % _by_k(5, k)
		"tired": return "tired_%d" % _loop(4, t * 1.5)
		"dizzy": return "dizzy_%d" % _loop(4, t * 1.2)
		"shout", "summon": return "shout_%d" % _loop(4, t * 2.2)
		"rockets": return "rockets_%d" % _by_k(3, k)
		"charge": return "charge_%d" % _by_k(3, k)
		"laser": return "laser_%d" % _loop(2, t * 12.0)
		"hover": return "hover_%d" % _loop(4, t * 4.0)
		"hot", "fallen": return "hot_%d" % _loop(4, t * 1.1)
	if not m.boss and not m.decoy and (v.panic > 0.5 or v.sees > 0.5):
		return "scared_%d" % stride
	return "run_%d" % stride

## How tall a mouse stands, for putting things above its head.
static func height(m: Chase.Mouse) -> float:
	if m.pilot:
		return 62.0
	return (86.0 if m.boss else (48.0 if m.type in LOW else 58.0)) * m.scale

## (x, 0) is the floor under the mouse.
static func draw(p: Pen, m: Chase.Mouse, v: Pose, x: float, t: float) -> void:
	if m.dug:
		p.img_at(Art.things, "mound_%d" % _loop(2, t * 4.0), x, 0.0, m.scale)
		return
	var baked := 1.0
	if m.boss and not m.pilot:
		baked = float(D.MICE[m.type].scale)
	var k := m.scale / baked
	var up := sin(m.born / 0.35 * PI) * 26.0 if m.born < 0.35 else 0.0
	var small := 1.0 - minf(0.55, m.h / 300.0)
	if not m.phased:
		p.oval(x, 2.0, 25.0 * m.scale * small, 4.6 * small, Color(0.12, 0.055, 0.2, 0.28))
	var shiver := sin(t * 50.0) * 1.4 if m.stun > 0.0 and m.freeze <= 0.0 else 0.0
	if m.trait_id == "swift":
		for i in 3:
			var y := -m.h - 10.0 - i * 11.0
			var x1 := x - 34.0 * m.scale - i * 7.0
			p.stroke(PackedVector2Array([Vector2(x1, y), Vector2(x1 - 20.0 - 8.0 * sin(t * 14.0 + i), y)]), 3.0, Color("8fe3ff80"))
	var s := Art.sheet("mice/" + m.type)
	p.push()
	p.move(x + shiver, -m.h - up)
	p.size(-k if m.daze > 0.0 and m.v < -8.0 else k, k)
	if m.act == "trip":
		p.turn(0.38)
	elif m.act == "fallen":
		p.turn(0.2)
	var fade := 1.0
	if m.phased:
		fade = 0.42
	elif m.type == "shadow" and m.act == "smoke":
		fade = 0.6
	var tint := Color(1, 1, 1, fade)
	if m.hurt > 0.0:
		tint = Color(1.0 + m.hurt * 2.0, 1.0 + m.hurt * 2.0, 1.0 + m.hurt * 2.0, fade)
	p.img(s, frame(m, v, t + m.id * 0.37), tint)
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
	if m.trait_id == "rich":
		for i in 3:
			var q := fposmod(t * 1.4 + i / 3.0, 1.0)
			p.img_at(Art.bits, "spark", x - 20.0 + i * 20.0, -m.h - 12.0 - q * 42.0, (5.0 * (1.0 - q) + 1.0) / 16.0, 0.0, Color("ffe14d"))
	if m.act in ["windup", "aim", "charge", "rockets", "summon"] and m.stun <= 0.0 and m.freeze <= 0.0 and m.lure <= 0.0:
		var high := m.act == "aim" and m.type == "shadow" and m.high
		p.img_at(Art.things, "warn_high" if high else "warn", x - 4.0, -top - (34.0 if m.hp0 > 1 and not m.boss else 20.0), 1.0 + 0.16 * sin(t * 22.0))
