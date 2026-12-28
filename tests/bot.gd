extends RefCounted
## Plays like a person does: taps at a steady rate, only sees what is on the
## screen, needs a moment to react, presses a little early or late, and now
## and then doesn't look at all. skill goes from 0 (first time) to 1 (hooked).

const Chase = preload("res://game/chase.gd")
const D = preload("res://game/data.gd")

var rate := 5.0
var skill := 0.8
var acc := 0.0
var seen: Dictionary = {}      ## what it noticed -> {at, press, blind}
var t := 0.0
var toy_wait := 0.0
var again := 0.0               ## seconds until it presses JUMP once more, as people do
var idle_jump := 3.0           ## jumps for treats, or just for fun
var hit_by: Dictionary = {}    ## what knocked it over, for the balance sheets
var rng := RandomNumberGenerator.new()

func _notice(id: Variant, best := 0.3) -> Dictionary:
	if not seen.has(id):
		seen[id] = {
			"at": t + maxf(0.16, rng.randfn(0.36 - 0.1 * skill, 0.06)),
			"press": maxf(0.06, rng.randfn(best, 0.11 - 0.07 * skill)),
			"blind": rng.randf() < 0.02 + 0.2 * (1.0 - skill)}
	return seen[id]

## How far ahead of the cat the screen shows; the same sum as the camera's.
static func ahead(g: Chase) -> float:
	var m := g.target()
	var gap := g.gap_to(m) if m != null else 300.0
	var zoom := clampf(436.0 / (117.0 + g.front() + maxf(120.0, gap) + 62.0), 0.78, 1.1)
	zoom = minf(zoom, lerpf(1.1, 0.8, clampf((g.cat.ve - 190.0) / 260.0, 0.0, 1.0)))
	return 340.0 / zoom

## What to press this instant: how many taps, and whether to jump or throw.
func decide(g: Chase, dt: float) -> Dictionary:
	var do := {"taps": 0, "jump": false, "toy": false, "slam": false}
	if g.phase == "snack":
		return do
	t += dt
	acc += dt * rate * rng.randf_range(0.85, 1.15)
	while acc >= 1.0:
		acc -= 1.0
		do.taps += 1
	if g.phase != "run":
		return do
	var c := g.cat
	var sp := maxf(120.0, c.ve)
	var far := ahead(g)
	var need := false
	var stay := false
	var low_at := 99.0          # seconds to the next thing to jump
	var high_from := 99.0       # and to the next thing to stay under
	var high_to := 99.0
	var low_wait := 0.3
	for p in g.props:
		if p.state != "ok" or p.x - c.x > far or p.type in ["shelf", "bounce"] or (c.on != null and p.x < c.on.x + c.on.w):
			continue
		var half := p.w * 0.36
		var d := ((p.x - half) - (c.x + 30.0)) / sp
		if p.type == "gap":
			d = ((p.x - p.w * 0.5) - (c.x - 4.0)) / sp
		if p.type == "high":
			var till := ((p.x + half) - (c.x - 20.0)) / sp
			var n := _notice(p.id)
			if till > 0.0 and not n.blind and t >= n.at and till < high_to:
				high_from = maxf(0.0, d)
				high_to = till
		elif d > 0.0:
			var n := _notice(p.id)
			if not n.blind and t >= n.at and d < low_at:
				low_at = d
				low_wait = n.press
	# two close together need a later jump
	for p in g.props:
		if p.state == "ok" and p.type in ["solid", "slip", "goo"]:
			var d := ((p.x - p.w * 0.36) - (c.x + 30.0)) / sp
			if d > low_at + 0.05 and d < low_at + 0.55:
				low_wait = minf(low_wait, 0.18)
	if low_at < 90.0:
		# would that jump end under something that hangs?
		if high_from > low_at and high_from - low_at < 1.0 and high_from < 90.0:
			low_wait = maxf(low_wait, 0.5)
		if low_at < low_wait:
			need = true
	for z in g.hazards:
		if z.dead or z.x - c.x > far + 40.0:
			continue
		if z.kind == "rock" and z.h > 170.0:
			continue
		var rel := sp - z.vx
		var d := (z.x - (c.x + g.front() - 16.0)) / maxf(60.0, rel)
		if z.kind == "laser":
			# the sign above its head says which kind is coming
			if z.high:
				stay = stay or not _notice(z.id).blind
			else:
				need = need or not _notice(z.id).blind
			continue
		var n := _notice(z.id, 0.24)
		if n.blind or t < n.at:
			continue
		if z.high:
			if d < 0.95 and d > -0.1:
				stay = true
		elif z.g > 0.0:
			if d > 0.0 and d < 0.34 and z.h < 120.0:
				need = true
		elif d > -0.05 and d < n.press:
			need = true
	var m := g.target()
	if m != null:
		var gap := g.gap_to(m)
		if m.act == "charge" and m.at < 0.8 and not _notice("c%d_%d" % [m.id, int(g.t)]).blind:
			if m.high:
				stay = true
			elif m.at < 0.16:
				need = true
		if ((m.type == "float" and not m.popped) or m.act == "hover" or (m.act == "hop" and m.h > 30.0)) and gap < 26.0 and not m.phased:
			need = need or rng.randf() < dt * 6.0 * (0.4 + 0.6 * skill)
		toy_wait -= dt
		if g.charge >= 1.0 and toy_wait <= 0.0 and gap < 330.0 and gap > 30.0 and g.touchable(m) and m.freeze <= 0.0 and m.stun <= 0.0:
			do.toy = true
			toy_wait = 0.4
	# shelves: some like to climb, and a mouse up there is a good reason
	for l in g.ledges:
		var d := (l.x - (c.x + 10.0)) / sp
		if c.ground and l.h > c.h + 40.0 and l.h < c.h + 130.0 and d > -0.9 * l.w / sp and d < 0.24:
			var n := _notice("l%d" % l.id)
			var up: bool = m != null and m.h > 60.0 and m.type != "float"
			if not n.has("keen"):
				n.keen = rng.randf() < 0.25 + 0.5 * skill
			if (n.keen and d > -0.12) or (up and rng.randf() < dt * 4.0):
				need = true
	do.slam = c.on != null and m != null and m.h < c.h - 60.0 and g.gap_to(m) < 60.0 and rng.randf() < dt * 5.0 * skill
	idle_jump -= dt
	if idle_jump <= 0.0 and c.ground and low_at > 1.2:
		idle_jump = rng.randf_range(3.0, 9.0)
		need = true
	if high_to < 90.0 and high_from < 0.86 and high_to > 0.02:
		stay = true
	do.jump = need and not stay and c.ground
	if do.jump:
		do.taps = maxi(0, do.taps - 1)
		again = rng.randf_range(0.08, 0.4) if rng.randf() < 0.5 else 0.0
	elif again > 0.0:
		again -= dt
		if again <= 0.0:
			do.jump = true
	return do
