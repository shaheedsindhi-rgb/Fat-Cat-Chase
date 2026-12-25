extends RefCounted
## Decides like a player would: taps at a steady rate, sees some dangers in
## time and misses others.

const Chase = preload("res://game/chase.gd")

var rate := 5.0
var skill := 0.8
var acc := 0.0
var judged: Dictionary = {}
var toy_wait := 0.0
var again := 0.0              ## seconds until it presses JUMP once more, as people do
var rng := RandomNumberGenerator.new()

func sees(id: Variant) -> bool:
	if not judged.has(id):
		judged[id] = rng.randf() < skill
	return judged[id]

## What to press this instant: how many taps, and whether to jump or throw.
func decide(g: Chase, dt: float) -> Dictionary:
	var do := {"taps": 0, "jump": false, "toy": false}
	if g.phase == "snack":
		return do
	acc += dt * rate * rng.randf_range(0.85, 1.15)
	while acc >= 1.0:
		acc -= 1.0
		do.taps += 1
	if g.phase != "run":
		return do
	var c := g.cat
	var sp := maxf(120.0, c.ve)
	var need := false
	var stay := false
	for p in g.props:
		if p.state == "ok":
			var d := (p.x - p.w * 0.36) - (c.x + 30.0)
			if d > 0.0 and d / sp < 0.2 and sees(p.id):
				need = true
	for z in g.hazards:
		if z.dead:
			continue
		var rel := sp - z.vx
		var d := z.x - (c.x + g.front() - 16.0)
		if z.kind == "laser":
			need = need or sees(z.id)
		elif z.kind == "star" and z.high:
			if d / rel < 0.75 and d > -60.0 and sees(z.id):
				stay = true
		elif z.g > 0.0:
			if d / rel > 0.0 and d / rel < 0.3 and z.h < 110.0 and sees(z.id):
				need = true
		elif d > -20.0 and d / rel < 0.2 and sees(z.id):
			need = true
	var m := g.target()
	if m != null:
		var gap := g.gap_to(m)
		if m.act == "charge" and m.at < 0.12 and sees("c%d_%d" % [m.id, int(g.t)]):
			need = true
		if ((m.type == "float" and not m.popped) or m.act == "hover" or (m.act == "hop" and m.h > 30.0)) and gap < 26.0 and not m.phased:
			need = need or rng.randf() < dt * 6.0 * skill
		toy_wait -= dt
		if g.charge >= 1.0 and toy_wait <= 0.0 and gap < 330.0 and gap > 30.0 and g.touchable(m) and m.freeze <= 0.0 and m.stun <= 0.0:
			do.toy = true
			toy_wait = 0.4
	do.jump = need and not stay and c.ground
	if do.jump:
		again = rng.randf_range(0.08, 0.4) if rng.randf() < 0.5 else 0.0
	elif again > 0.0:
		again -= dt
		if again <= 0.0:
			do.jump = true
	return do
