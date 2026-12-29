extends RefCounted
## Puts the cat together, live, every frame. The body is one drawing that
## bends, stretches and wobbles; legs and tail are drawn on the spot; the
## face has its own eyes, ears, brows and mouth, so moods flow into each
## other. It grows with `fat` (0 slim, 1 round, 2 and more is planetary).

const Pen = preload("res://game/pen.gd")
const FATS := [0.0, 0.2, 0.4, 0.6, 0.8, 1.0, 1.35, 1.7, 2.05, 2.4]
const INK := Color("2a1a3e")
const EDGE := 2.6
const NX := 6                 ## the body bends on a grid of this many boxes
const NY := 3

## mood: eyes open, eyes wide, pupil, lid, brow (-1 sad, 1 cross), mouth open,
## tongue out, line of a shut mouth, shape of shut eyes (1 smiling, -1 asleep)
const MOODS := {
	"calm": [1.0, 1.08, 1.0, 0.0, 0.0, 0.0, 0.0, "smile", 0],
	"focus": [1.0, 1.1, 0.86, 0.0, 1.0, 0.0, 0.0, "smile", 0],
	"happy": [0.0, 1.08, 1.0, 0.0, 0.0, 0.0, 0.0, "smile", 1],
	"wild": [1.0, 1.24, 1.24, 0.0, 1.0, 0.58, 1.0, "smile", 0],
	"dizzy": [1.0, 1.05, 1.0, 0.0, 0.0, 0.0, 0.0, "wavy", 0],
	"sad": [1.0, 1.06, 1.0, 0.42, -1.0, 0.0, 0.0, "sad", 0],
	"sleep": [0.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0, "smile", -1],
	"scared": [1.0, 1.26, 0.42, 0.0, -1.0, 0.8, 0.0, "smile", 0],
	"smug": [1.0, 0.99, 1.0, 0.46, 0.0, 0.0, 0.0, "smirk", 0],
	"worried": [1.0, 1.16, 0.68, 0.0, -0.8, 0.0, 0.0, "tight", 0],
	"hungry": [1.0, 1.18, 1.18, 0.0, 0.7, 0.34, 0.0, "smile", 0],
	"puffed": [0.75, 1.08, 1.0, 0.3, -0.5, 0.42, 1.0, "smile", 0],
}


## What the face is doing right now. Whoever shows a cat for longer keeps one
## of these and lets it follow the mood.
class Face:
	var open := 1.0
	var wide := 1.08
	var pupil := 1.0
	var lid := 0.0
	var brow := 0.0
	var mouth := 0.0
	var tongue := 0.0
	var shut_line := "smile"
	var arc := 0
	var dizzy := false
	var look := Vector2.ZERO

	func wear(mood: String) -> void:
		toward(mood, 9.0)

	func toward(mood: String, dt: float) -> void:
		var m: Array = MOODS.get(mood, MOODS.calm)
		var q := 1.0 - exp(-17.0 * dt)
		open = lerpf(open, m[0], minf(1.0, q * 1.5))
		wide = lerpf(wide, m[1], q)
		pupil = lerpf(pupil, m[2], q)
		lid = lerpf(lid, m[3], q)
		brow = lerpf(brow, m[4], q)
		mouth = lerpf(mouth, m[5], q)
		tongue = lerpf(tongue, m[6], q)
		shut_line = m[7]
		if m[8] != 0 or open > 0.5:
			arc = m[8]
		dizzy = mood == "dizzy"


class Look:
	var fur := "marmalade"
	var hat := "none"
	var face := "none"
	var neck := "none"
	var fat := 0.0
	var t := 0.0
	var run := 0.0        ## 0 standing, 1 flat out
	var phase := 0.0      ## where the legs are in their stride
	var air := 0.0
	var rise := 0.0       ## in the air: 1 going up, -1 coming down
	var tilt := 0.0
	var sx := 1.0
	var sy := 1.0
	var jig := Vector2.ZERO
	var mood := "calm"
	var state: Face = null
	var blink := false
	var lids := 1.0       ## 0 shut: a blink that is on its way
	var chomp := 0.0
	var lunge := 0.0
	var wiggle := 0.0
	var crouch := 0.0     ## ready to pounce
	var flop := 0.0       ## belly first
	var head_bob := 0.0
	var nod := 0.0
	var tail := 0.0
	var ears := 0.0       ## how far the wind has them
	var look := Vector2(1.0, 0.0)
	var cheeks := 0.0     ## mouth full
	var slurp := 0.0      ## how much tail is still hanging out
	var slurp_color := Color("eba09e")
	var gulp := -1.0      ## 0 to 1: a lump on its way down
	var blur := 0.0       ## legs too fast to see
	var paws_up := false
	var bare := false     ## a shadow of itself: no clothes, no eyes (for the speed ghosts)
	var wag := NAN        ## how far the tail has swung. Its speed changes with the cat's, so whoever moves the cat adds it up
	var spin := NAN       ## the same for a propeller


static var _tubes: Pen.Tubes


## The size of things for a given fatness.
static func shape(fat: float) -> Dictionary:
	var f := minf(1.0, fat)
	var g := maxf(0.0, fat - 1.0)
	var rx := 36.0 + 17.0 * f + 9.0 * g
	var ry := 20.0 + 25.0 * f + 13.0 * g
	var leg := 21.0 - 6.0 * f
	var cy := -(leg + ry * 0.92)
	return {"f": f, "g": g, "rx": rx, "ry": ry, "leg": leg, "cy": cy, "hx": rx * 0.78 + 10.0, "hy": cy - ry * 0.5 - 13.0}

static func _nearest(fat: float) -> int:
	var best := 0
	for i in FATS.size():
		if absf(FATS[i] - fat) < absf(FATS[best] - fat):
			best = i
	return best

## How far apart the paws land at a given speed. The screen needs it to keep
## them in step with the floor: they push back over 2 x reach in `down` of a stride.
static func reach_of(run: float, fat: float) -> float:
	return lerpf(9.0, 25.0, run) * (1.0 - 0.28 * minf(1.0, fat))

static func down_of(run: float) -> float:
	return lerpf(0.5, 0.36, smoothstep(0.35, 0.8, run))

## Path of one paw over a stride: how far forward, how high, how it is turned.
static func _step(p: float, down: float, reach: float, lift: float) -> Vector3:
	p = fposmod(p, 1.0)
	if p < down:
		var q := p / down
		return Vector3(lerpf(reach, -reach, q), 0.0, smoothstep(0.72, 1.0, q) * 0.7)
	var q := (p - down) / (1.0 - down)
	return Vector3(lerpf(-reach, reach, q * q * (3.0 - 2.0 * q)), sin(pow(q, 0.85) * PI) * lift, lerpf(0.9, -0.5, smoothstep(0.1, 0.9, q)) * sin(minf(1.0, q * 1.6 + 0.35) * PI * 0.5))

static func _loop(n: int, x: float) -> int:
	return int(floorf(fposmod(x, 1.0) * n)) % n


# ---------------- the head ----------------

static func _eye(p: Pen, s: Art.Sheet, o: Look, f: Face, i: int, x: float) -> void:
	const Y := -3.5
	var open := f.open * o.lids * (0.0 if o.blink else 1.0)
	if f.dizzy:
		p.img_at(s, "swirl", x, Y, 0.95, o.t * (7.0 if i else -7.0))
		return
	if open < 0.16:
		if f.arc > 0:
			p.stroke(Pen.quad(Vector2(x - 5.5, Y + 2.0), Vector2(x, Y - 5.0), Vector2(x + 5.5, Y + 2.0), 5), 2.6, INK)
		else:
			p.stroke(Pen.quad(Vector2(x - 5.5, Y + 0.6), Vector2(x, Y + (5.0 if f.arc < 0 else 2.6)), Vector2(x + 5.5, Y + 0.6), 5), 2.5, INK)
		return
	p.push()
	p.move(x, Y + (1.0 - open) * 2.0)
	p.size(f.wide, f.wide * open)
	p.img(s, "eye_%d" % i)
	var at := Vector2(f.look.x * 1.7, f.look.y * 1.3)
	p.img_at(s, "pupil", at.x, at.y, f.pupil)
	p.img_at(s, "glint", at.x - 1.6, at.y - 2.6)
	p.img_at(s, "glint", at.x + 1.5, at.y + 2.3, 0.48, 0.0, Color(1, 1, 1, 0.85))
	if f.lid > 0.04:
		p.move(0.0, -7.0)
		p.size(1.0, f.lid * 2.0)
		p.img(s, "lid")
	p.pop()

## Everything worn on the head, drawn with the face at (0,0).
static func _head(p: Pen, s: Art.Sheet, o: Look, tag: String, sway: float) -> void:
	var w := Art.sheet("cat/wear")
	var side := 1.0 if tag == "s" else 0.0
	var tx := 5.0 * side
	var fat := minf(o.fat, 1.4)
	var broad := 1.0 + 0.1 * (fat - 0.5)
	var f := o.state
	if f == null:
		f = Face.new()
		f.wear(o.mood)
		f.look = o.look if tag == "s" else Vector2.ZERO
	if not o.bare and o.neck != "none" and o.neck != "cape":
		if o.neck == "scarf":
			p.img(w, w.loop("neck_scarf", o.t * 1.273) if sway > 0.35 else "neck_scarf_rest")
		else:
			p.img(w, "neck_%s_0" % o.neck)
	# ears: the wind takes them back, a fright pulls them down
	var back := o.ears
	var low := 0.16 * maxf(0.0, -f.brow)
	for i in 2:
		var k := 1.0 if i else -1.0
		p.push()
		p.move((k * 13.0) * broad + tx * 0.3, -15.0)
		p.turn(k * (0.02 + low) - back)
		p.size(1.0 - (0.1 * side if i else -0.04 * side), 1.0 - 0.12 * minf(1.0, absf(back)))
		p.img(s, "ear_r" if i else "ear_l")
		p.pop()
	var full := o.cheeks > 0.02
	p.push()
	p.size(broad * (1.0 + 0.05 * o.cheeks * sin(o.t * 23.0)), 1.0 - 0.05 * o.cheeks * sin(o.t * 23.0))
	p.img(s, ("puff_" if full else "face_") + tag)
	p.pop()
	if o.bare:
		return
	for i in 2:
		p.push()
		p.move(tx * 0.7, 9.0)
		p.turn((0.05 * sin(o.t * 11.0 + i) - 0.1 * back) * (1.0 if i else 1.0) * minf(1.0, 0.3 + o.run))
		p.size(broad * (1.12 if full else 1.0), 1.0)
		p.move(0.0, -9.0)
		p.img(s, "whisk_r" if i else "whisk_l")
		p.pop()
	var ex: Array[float] = [-10.5 + tx * 0.9, 11.0 + tx * 0.9]
	for i in 2:
		_eye(p, s, o, f, i, ex[i])
	if absf(f.brow) > 0.3 and not f.dizzy:
		var q := f.brow * 0.5 + 0.5
		var up := (f.wide - 1.08) * 9.0
		for i in 2:
			var k := 1.0 if i else -1.0
			p.stroke(PackedVector2Array([Vector2(ex[i] + k * 6.0, lerpf(-12.4, -14.6, q) - up), Vector2(ex[i] - k * 4.5, lerpf(-15.6, -11.4, q) - up)]), 2.7 * smoothstep(0.3, 0.6, absf(f.brow)), INK)
	# mouth
	var mouth := maxf(f.mouth, o.chomp)
	p.push()
	p.move(tx, 0.0)
	if full:
		p.img_at(s, "m_full", 0.0, sin(o.t * 23.0) * 0.8)
		if o.slurp > 0.02:
			# the last of it, on its way in
			var pts := PackedVector2Array()
			var long := 30.0 * o.slurp
			for j in 7:
				var q := j / 6.0
				pts.append(Vector2(2.0 + q * 7.0 + sin(o.t * 30.0 + q * 5.0) * 2.4 * q, 10.6 + long * q))
			var b := _pile()
			b.tube(pts, 1.8, 1.7, 1.3, INK, 1.8)
			b.tube(pts, 1.8, 1.7, 1.3, o.slurp_color)
			p.pour(b)
	elif mouth > 0.09:
		p.img(s, "open_%d" % clampi(roundi((mouth - 0.14) / 0.86 * 7.0), 0, 7))
		if f.tongue > 0.2 and o.chomp < 0.1:
			p.push()
			p.move(3.0, 8.0 + 12.0 * mouth)
			p.turn(-0.25 - 0.5 * o.run * f.tongue + sin(o.t * 15.0) * 0.22)
			p.size(f.tongue, f.tongue * (1.0 + 0.1 * sin(o.t * 15.0 + 1.0)))
			p.img(s, "tongue")
			p.pop()
	else:
		p.img(s, "m_" + f.shut_line)
	p.img(s, "nose")
	p.pop()
	if o.face != "none":
		p.img(w, "face_%s_%s" % [o.face, tag])
	if o.hat != "none":
		var n := 0
		match o.hat:
			"santa", "wizard": n = clampi(roundi((sway + sin(o.t * 5.0) * 0.2) * 8.0), 0, 8)
			"bow": n = clampi(roundi((sway + sin(o.t * 6.0) * 0.12) * 4.0), 0, 4)
			"beanie": n = _loop(3, o.spin if is_finite(o.spin) else o.t * (2.0 + 5.0 * sway))
			"headband": n = _loop(12, o.t * 1.432)
		p.push()
		p.move(2.5 if tag == "s" else 0.0, 0.0)
		p.img(w, "hat_%s_%d" % [o.hat, n])
		p.pop()
	if f.dizzy:
		for i in 3:
			var a := o.t * 4.0 + i * TAU / 3.0
			p.img_at(Art.bits, "starline", cos(a) * 27.0, -36.0 + sin(a) * 7.0, 0.42)

static func _pile() -> Pen.Tubes:
	if _tubes == null:
		_tubes = Pen.Tubes.new()
	return _tubes


# ---------------- running ----------------

## Everything about the body's shape in this frame, so legs, tail and head stay
## stuck to it while it bends. u runs from tail (-1) to chest (1), v from back
## (-1) to belly (1).
class Bend:
	var rx := 36.0
	var ry := 20.0
	var cy := -40.0
	var arch := 0.0       ## back up, like a cat on a fence
	var long := 1.0
	var tilt := 0.0
	var up := 0.0
	var jig := Vector2.ZERO
	var lump := -9.0
	var lump_k := 0.0
	var wave := 0.0
	var _c := 1.0
	var _s := 0.0

	func set_up() -> void:
		_c = cos(tilt)
		_s = sin(tilt)

	func at(u: float, v: float) -> Vector2:
		var low := maxf(0.0, v)
		var x := u * rx * long + jig.x * low * low
		var y := v * ry / long + arch * (u * u - 0.36) + jig.y * low * (0.75 + 0.25 * cos(u * 2.4 + wave))
		if lump_k > 0.01:
			var d := u - lump
			y += v * ry * lump_k * exp(-d * d * 11.0)
		return Vector2(x * _c - y * _s, cy - up + x * _s + y * _c)

	## The same for a whole grid over a sprite that was drawn for a body of
	## near_rx by near_ry around near_cy. Written out, because it runs every frame.
	func grid(box: Rect2, near_rx: float, near_ry: float, near_cy: float) -> PackedVector2Array:
		var out := PackedVector2Array()
		out.resize((NX + 1) * (NY + 1))
		var us := PackedFloat32Array()
		var bows := PackedFloat32Array()
		var waves := PackedFloat32Array()
		var lumps := PackedFloat32Array()
		for i in NX + 1:
			var u := (box.position.x + box.size.x * i / NX) / near_rx
			us.append(u)
			bows.append(arch * (u * u - 0.36))
			waves.append(jig.y * (0.75 + 0.25 * cos(u * 2.4 + wave)))
			lumps.append(ry * lump_k * exp(-(u - lump) * (u - lump) * 11.0) if lump_k > 0.01 else 0.0)
		var tall := ry / long
		var wide := rx * long
		var base := cy - up
		var k := 0
		for j in NY + 1:
			var v := (box.position.y + box.size.y * j / NY - near_cy) / near_ry
			var low := maxf(0.0, v)
			var push := jig.x * low * low
			for i in NX + 1:
				var x := us[i] * wide + push
				var y := v * tall + bows[i] + waves[i] * low + v * lumps[i]
				out[k] = Vector2(x * _c - y * _s, base + x * _s + y * _c)
				k += 1
		return out

## Running, side on, facing right. (0,0) is the floor under it.
static func draw_run(p: Pen, o: Look) -> void:
	var s := Art.sheet("cat/" + o.fur)
	var k := shape(o.fat)
	var f: float = k.f
	var run := o.run
	var ground := 1.0 - o.air
	var gallop := smoothstep(0.35, 0.8, run)
	var ph := o.phase
	var base := Color(s.info.base)
	var shade := Color(s.info.shade)
	var light := Color(s.info.light)
	var sock := Color(s.info.sock)
	var sock_far := Color(s.info.sockfar)
	var ink := INK
	if o.bare:
		ink = base

	# ---- the body: gathers and stretches once a stride
	var gather := cos(TAU * (ph - 0.45)) * gallop * ground
	var hop := (0.5 + 0.5 * cos(2.0 * TAU * (ph - 0.95))) * run * ground
	var b := Bend.new()
	b.rx = k.rx
	b.ry = k.ry
	b.cy = k.cy
	b.jig = o.jig
	b.wave = ph * TAU
	b.arch = 7.5 * gather * (1.0 - 0.45 * f)
	b.long = 1.0 - 0.085 * gather
	b.tilt = o.tilt - 0.115 * gallop * ground * cos(TAU * (ph - 0.8)) * (1.0 - 0.3 * f) + 0.05 * run * (1.0 - gallop) * ground * sin(ph * TAU)
	b.up = hop * lerpf(2.4, 6.5, gallop) * (1.0 - 0.15 * f)
	if o.air > 0.0:
		# up: long and lean. Over the top: rolled up. Down: reaching for the floor
		var mid := 1.0 - minf(1.0, absf(o.rise) * 1.7)
		b.arch = lerpf(b.arch, 8.5 * mid - 3.0 * (1.0 - mid), o.air) * (1.0 - 0.3 * f)
		b.long = lerpf(b.long, 0.94 if mid > 0.5 else 1.07, o.air)
	if o.crouch > 0.0:
		b.tilt += 0.17 * o.crouch
		b.up -= 5.0 * o.crouch
		b.arch -= 3.0 * o.crouch
		b.up += sin(o.t * 25.0) * 1.3 * o.wiggle
	if o.flop > 0.0:
		b.long += 0.12 * o.flop
		b.arch = lerpf(b.arch, -4.0, o.flop)
	if o.gulp >= 0.0:
		b.lump = lerpf(1.15, -0.2, o.gulp)
		b.lump_k = 0.42 * sin(PI * clampf(o.gulp, 0.0, 1.0)) * (1.0 - 0.3 * f)
	b.set_up()

	p.push()
	p.size(o.sx, o.sy)
	var pile := _pile()

	# ---- tail: streams behind, whips, and stands up when there is a fright
	var scared := o.mood == "scared"
	var a := PI + lerpf(1.0, 0.36, run) + o.tail + (0.5 if scared else 0.0) + b.tilt - 0.22 * gather - 0.5 * o.air * o.rise + 0.35 * o.crouch
	var at := b.at(-0.93, -0.3)
	var tail := PackedVector2Array([b.at(-0.72, -0.2), at])
	var wag := o.wag if is_finite(o.wag) else o.t * lerpf(2.4, 13.0, run)
	var curl := lerpf(0.14, 0.02, clampf(run * 2.5, 0.0, 1.0))
	var swing := lerpf(0.1, 0.17, run)
	for i in 9:
		a += curl + sin(wag - i * 0.62) * swing
		at += Vector2(cos(a), sin(a)) * (5.8 + f)
		tail.append(at)
	_tail(p, s, pile, tail, 5.2 + (4.0 if scared else 0.0), ink)

	# ---- legs: a trot when slow, a gallop when fast
	var reach := reach_of(run, o.fat)
	var down := down_of(run)
	var lift := lerpf(4.0, 14.0, run) * (1.0 - 0.2 * f)
	var w := 6.0 + 1.6 * f
	var hips: Array = [b.at(-0.55, 0.34), b.at(-0.5, 0.36), b.at(0.62, 0.42), b.at(0.6, 0.42)]
	var lands: Array[float] = [lerpf(0.0, 0.5, gallop), lerpf(0.5, 0.57, gallop), lerpf(0.5, 1.0, gallop), lerpf(0.0, 0.11, gallop)]
	var stand := absf(b.cy) * 1.02
	var feet: Array[Vector3] = []
	for i in 4:
		var front := i > 1
		var home := (0.56 if front else -0.52) * b.rx + (5.0 if front else 1.0) * run
		var foot := _step(ph - lands[i], down, reach, lift)
		if run < 0.04:
			foot = Vector3.ZERO
		foot.x += home
		if o.air > 0.0:
			var r := o.rise
			var up := maxf(0.0, r)
			var dn := maxf(0.0, -r)
			var over := 1.0 - up - dn
			var to: Vector3
			if front:
				to = Vector3(home + 15.0 * up + 7.0 * over + 19.0 * dn, 17.0 * up + 15.0 * over + 5.0 * dn, -0.5 * up + 0.9 * over - 0.25 * dn)
			else:
				to = Vector3(home - 25.0 * up + 6.0 * over - 13.0 * dn, -3.0 * up + 13.0 * over + 13.0 * dn, 1.1 * up + 0.2 * over + 0.9 * dn)
			to.x += 4.0 * (i % 2) - 2.0
			to.y += 2.0 * (i % 2)
			foot = foot.lerp(to, o.air)
		if o.crouch > 0.0 and front:
			foot.x += 9.0 * o.crouch
		if o.flop > 0.0:
			foot = foot.lerp(Vector3(home + (24.0 if front else -26.0), absf(b.cy) * (0.55 if i % 2 else 0.85), 0.0), o.flop)
		if o.wiggle > 0.0 and not front:
			foot.x += sin(o.t * 25.0 + i * 2.0) * 1.8 * o.wiggle
		feet.append(foot)
	if not o.bare:
		for i: int in [0, 2]:
			_leg(pile, hips[i], feet[i], i > 1, w, stand, shade, shade, sock_far, ink, false, o)
		p.pour(pile)

	# ---- body
	var n := _nearest(o.fat)
	var near := shape(FATS[n])
	var id := "run_%d" % n
	var box: Rect2 = s.dst[id]
	var pts := b.grid(box, near.rx, near.ry, near.cy)
	p.bent(s, id, pts, NX, NY)

	if o.blur > 0.0 and not o.bare:
		# legs so fast that they leave a trace
		for j in 2:
			for i: int in [1, 3]:
				var was := _step(ph - lands[i] - 0.055 * (2 - j), down, reach, lift)
				was.x += (0.56 if i > 1 else -0.52) * b.rx + (5.0 if i > 1 else 1.0) * run
				_leg(pile, hips[i], was, i > 1, w * 0.94, stand, Color(base, 0.16 + 0.12 * j), Color.TRANSPARENT, Color(sock, 0.2 + 0.15 * j), Color.TRANSPARENT, false, o)
	for i: int in [1, 3]:
		_leg(pile, hips[i], feet[i], i > 1, w, stand, base, light, sock, Color.TRANSPARENT if o.bare else ink, not o.bare, o)
	if not o.bare:
		# the curve of the thigh
		var hip: Vector2 = hips[1]
		pile.tube(Pen.quad(hip + Vector2(-w * 1.35, -w * 0.2), hip + Vector2(-w * 0.4, -w * 2.3), hip + Vector2(w * 1.5, -w * 0.3), 5), 1.0, 1.4, 0.7, Color(shade, 0.7))
	p.pour(pile)

	if o.neck == "cape" and not o.bare:
		p.push()
		p.move(0.0, b.cy - b.up)
		p.turn(b.tilt)
		p.size(b.rx / 50.0, b.ry / 40.0)
		p.img(Art.things, Art.things.loop("cape", o.t * 1.75))
		p.pop()

	# ---- head: rides on the neck and keeps its eyes on dinner
	var neck := b.at((float(k.hx) - 6.0) / b.rx, (float(k.hy) - b.cy) / b.ry * 0.9)
	p.push()
	p.move(neck.x + 6.0 - 2.5 * gather + o.lunge * 13.0, neck.y - (0.1 * absf(float(k.hy) - b.cy)) + o.head_bob + 2.0 * run * ground * sin(TAU * (ph + 0.1)) + o.lunge * 5.0 + 3.0 * o.crouch)
	p.turn(-b.tilt * 0.55 + o.nod + o.lunge * 0.12)
	var big := 1.0 + 0.05 * f
	p.size(big, big)
	_head(p, s, o, "s", 0.15 + run * 0.85)
	p.pop()
	p.pop()

static func _tail(p: Pen, s: Art.Sheet, pile: Pen.Tubes, pts: PackedVector2Array, r: float, ink: Color) -> void:
	var pattern: String = s.info.pattern
	var tip := r * 0.94
	if ink == INK:
		pile.tube(pts, r, r, tip, ink, EDGE)
	pile.tube(pts, r, r, tip, Color(s.info.mark) if pattern == "siamese" else Color(s.info.base))
	var n := pts.size()
	var end := pts.slice(n - 3)
	match pattern:
		"tabby":
			for i in [3, 6]:
				pile.tube(pts.slice(i, i + 2), r, r, r, Color(s.info.mark))
			pile.tube(end, r, r, tip, Color(s.info.belly))
		"tux":
			pile.tube(end, r, r, tip, Color(s.info.belly))
		"calico":
			pile.tube(end, r, r, tip, Color(s.info.mark2))
		"robo":
			for i in range(2, n - 1, 2):
				pile.tube(pts.slice(i, i + 2), r, r, r, Color(s.info.mark))
	if ink == INK:
		# a little light along the top
		var hi := PackedVector2Array()
		for i in range(1, n - 1, 2):
			hi.append(pts[i] + Vector2(-0.6, -r * 0.46))
		pile.tube(hi, 1.0, 1.3, 0.8, Color(1.0, 0.98, 0.9, 0.26))
	p.pour(pile)

## One leg: thigh, knee and paw. foot = how far forward, how high, how the paw is turned.
static func _leg(b: Pen.Tubes, hip: Vector2, foot: Vector3, front: bool, w: float, stand: float, color: Color, light: Color, sock: Color, ink: Color, near: bool, o: Look) -> void:
	var at := Vector2(foot.x, -foot.y)
	var ankle := at + Vector2(-1.5 * sin(foot.z), -w * 0.75)
	# the knee goes where two bones of this length would put it
	var line := ankle - hip
	var d := maxf(1.0, line.length())
	var bone := maxf(d * 0.505, lerpf(d * 0.54, stand * 0.5, o.run))
	var out := sqrt(maxf(0.0, bone * bone - d * d * 0.25))
	var side := Vector2(-line.y, line.x) / d
	var knee := hip + line * 0.5 + side * minf(out, 13.0) * (1.0 if front else -1.0)
	var pts := Pen.over(hip, knee, ankle, 9 if near else 6)
	var paw := at + Vector2(3.0, -w * 0.72).rotated(foot.z * 0.8)
	var turn := foot.z * 0.8
	if ink.a > 0.0:
		b.tube(pts, w * 1.24, w, w * 0.82, ink, EDGE)
		b.blob(paw, w * 1.32 + EDGE, w * 0.86 + EDGE, turn, ink)
	b.tube(pts, w * 1.24, w, w * 0.82, color)
	b.blob(paw, w * 1.32, w * 0.86, turn, sock)
	if not near:
		return
	var toe := Color(INK, 0.55)
	for x: float in [0.62, 0.05]:
		b.tube(PackedVector2Array([paw + Vector2(w * x, w * 0.1).rotated(turn), paw + Vector2(w * x, w * 0.62).rotated(turn)]), 0.65, 0.65, 0.65, toe)
	b.blob(hip + Vector2(0.0, -w * 0.3), w * (1.5 if front else 1.85), w * (1.4 if front else 1.7), 0.0, color)    # blends the leg into the body
	b.tube(PackedVector2Array([pts[4] + Vector2(-w * 0.35, 0.0), pts[6] + Vector2(-w * 0.32, w * 0.2)]), 1.0, 1.2, 0.8, Color(light, 0.55))


# ---------------- sitting ----------------

## Sitting and facing you. (0,0) is the floor under it.
static func draw_sit(p: Pen, o: Look) -> void:
	var s := Art.sheet("cat/" + o.fur)
	var f := minf(1.0, o.fat)
	var g := maxf(0.0, o.fat - 1.0)
	var w := 27.0 + 25.0 * f + 14.0 * g
	var h := 54.0 + 16.0 * f + 9.0 * g
	var breathe := 1.0 + sin(o.t * 2.1) * 0.014
	p.push()
	p.size(o.sx, o.sy * breathe)
	var flick := sin(o.t * 1.8) * 6.0 + (sin(o.t * 9.0) * 5.0 if o.mood == "happy" else 0.0)
	_tail(p, s, _pile(), Pen.cubic(Vector2(w * 0.7, -12.0), Vector2(w + 26.0, -8.0), Vector2(w + 34.0, -28.0 + flick * 0.3), Vector2(w + 22.0, -40.0 + flick), 10), 5.6, INK)
	if o.neck == "cape":
		p.push()
		p.size(w / 52.0, h / 70.0)
		p.img(Art.things, "cape_sit")
		p.pop()
	var n := _nearest(o.fat)
	var fn := minf(1.0, FATS[n])
	var gn := maxf(0.0, FATS[n] - 1.0)
	var kx := w / (27.0 + 25.0 * fn + 14.0 * gn)
	var ky := h / (54.0 + 16.0 * fn + 9.0 * gn)
	# the belly wobbles, the paws stay where they are
	var id := ("beg_%d" if o.paws_up else "sit_%d") % n
	var box: Rect2 = s.dst[id]
	var pts := PackedVector2Array()
	for j in NY + 1:
		var v := float(j) / NY
		var soft := sin(clampf(v * 1.15, 0.0, 1.0) * PI)
		for i in NX + 1:
			var u := float(i) / NX
			var q := box.position + Vector2(u, v) * box.size
			pts.append(Vector2(q.x * kx * (1.0 + 0.011 * o.jig.y * soft) + o.jig.x * 0.7 * soft, q.y * ky + o.jig.y * 0.55 * soft))
	p.bent(s, id, pts, NX, NY)
	p.push()
	p.move(0.0, -h - 13.0 + o.head_bob)
	p.turn(o.nod)
	var big := 1.1 + 0.06 * f
	p.size(big, big)
	_head(p, s, o, "f", 0.1 + 0.15 * absf(sin(o.t * 1.4)))
	p.pop()
	if o.paws_up:
		p.push()
		p.size(kx, ky)
		p.move(0.0, sin(o.t * 8.0) * 1.6)
		p.img(s, "arms_%d" % n)
		p.pop()
	p.pop()
