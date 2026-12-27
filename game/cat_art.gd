extends RefCounted
## Puts the cat together from its sprites: legs and tail are drawn live,
## the rest comes from the sheets. It grows with `fat` (0 slim, 1 round,
## 2 and more is planetary).

const Pen = preload("res://game/pen.gd")
const FATS := [0.0, 0.2, 0.4, 0.6, 0.8, 1.0, 1.35, 1.7, 2.05, 2.4]
const INK := Color("2a1a3e")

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
	var rise := 0.0
	var tilt := 0.0
	var sx := 1.0
	var sy := 1.0
	var jig := Vector2.ZERO
	var mood := "calm"
	var blink := false
	var chomp := 0.0
	var lunge := 0.0
	var wiggle := 0.0
	var head_bob := 0.0
	var nod := 0.0
	var tail := 0.0
	var paws_up := false
	var bare := false     ## leave the clothes off (used for the speed ghosts)
	var wag := NAN        ## how far the tail has swung. Its speed changes with the cat's, so whoever moves the cat adds it up
	var spin := NAN       ## the same for a propeller


## The size of things for a given fatness.
static func shape(fat: float) -> Dictionary:
	var f := minf(1.0, fat)
	var g := maxf(0.0, fat - 1.0)
	var rx := 36.0 + 17.0 * f + 9.0 * g
	var ry := 20.0 + 25.0 * f + 13.0 * g
	var leg := 18.0 - 3.0 * f
	var cy := -(leg + ry * 0.92)
	return {"f": f, "g": g, "rx": rx, "ry": ry, "leg": leg, "cy": cy, "hx": rx * 0.78 + 10.0, "hy": cy - ry * 0.5 - 13.0}

static func _nearest(fat: float) -> int:
	var best := 0
	for i in FATS.size():
		if absf(FATS[i] - fat) < absf(FATS[best] - fat):
			best = i
	return best

## Foot path of one leg over a stride: how far forward, how high.
static func _stride(p: float, reach: float, lift: float) -> Vector2:
	p = fposmod(p, 1.0)
	if p < 0.46:
		return Vector2(lerpf(reach, -reach, p / 0.46), 0.0)
	var q := (p - 0.46) / 0.54
	return Vector2(lerpf(-reach, reach, q * q * (3.0 - 2.0 * q)), sin(q * PI) * lift)

static func _head_id(o: Look, tag: String) -> String:
	var mood := o.mood
	if o.chomp > 0.6:
		mood = "yum" if mood == "happy" else "chomp"
	elif o.chomp > 0.12:
		mood = "yum" if mood == "happy" else "bite"
	elif o.blink and mood in ["calm", "focus"]:
		mood = "blink"
	return "head_%s_%s" % [tag, mood]

static func _loop(n: int, x: float) -> int:
	return int(floorf(fposmod(x, 1.0) * n)) % n

## Everything worn on the head, drawn with the face at (0,0).
static func _head(p: Pen, s: Art.Sheet, o: Look, tag: String, sway: float) -> void:
	var w := Art.sheet("cat/wear")
	if not o.bare and o.neck != "none" and o.neck != "cape":
		if o.neck == "scarf":
			p.img(w, w.loop("neck_scarf", o.t * 1.273) if sway > 0.35 else "neck_scarf_rest")
		else:
			p.img(w, "neck_%s_0" % o.neck)
	p.push()
	p.size(1.0 + 0.1 * (minf(o.fat, 1.4) - 0.5), 1.0)
	p.img(s, _head_id(o, tag))
	p.pop()
	if o.bare:
		return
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
	if o.mood == "dizzy":
		for i in 3:
			var a := o.t * 4.0 + i * TAU / 3.0
			p.img_at(Art.bits, "starline", cos(a) * 27.0, -36.0 + sin(a) * 7.0, 0.42)


## Running, side on, facing right. (0,0) is the floor under it.
static func draw_run(p: Pen, o: Look) -> void:
	var s := Art.sheet("cat/" + o.fur)
	var k := shape(o.fat)
	var f: float = k.f
	var rx: float = k.rx
	var ry: float = k.ry
	var cy: float = k.cy
	var run := o.run
	var w := 12.5 + 3.0 * f
	var reach := (9.0 + 15.0 * run) * (1.0 - 0.25 * f)
	var lift := 5.0 + 13.0 * run
	var bob := 0.0 if o.air > 0.0 else sin(o.phase * TAU * 2.0) * 2.2 * run
	var tilt := o.tilt + (0.0 if o.air > 0.0 else sin(o.phase * TAU) * 0.055 * run)
	var base := Color(s.info.base)
	var shade := Color(s.info.shade)
	var sock := Color(s.info.sock)
	var sock_far := Color(s.info.sockfar)

	p.push()
	p.size(o.sx, o.sy)
	p.move(0.0, -bob)
	p.push()
	p.move(0.0, cy)
	p.turn(tilt)
	p.move(0.0, -cy)

	# tail
	var a := PI + lerpf(0.95, 0.42, run) + o.tail + (0.5 if o.mood == "scared" else 0.0)
	var at := Vector2(-rx * 0.9, cy - ry * 0.12)
	var tail := PackedVector2Array([at + Vector2(6.0, 2.0), at])
	var wag := o.wag if is_finite(o.wag) else o.t * lerpf(2.4, 13.0, run)
	for i in 9:
		a += lerpf(0.13, 0.02, clampf(run * 2.5, 0.0, 1.0)) + sin(wag - i * 0.6) * lerpf(0.1, 0.15, run)
		at += Vector2(cos(a), sin(a)) * (5.6 + f)
		tail.append(at)
	_draw_tail(p, s, tail, 10.0 + (8.0 if o.mood == "scared" else 0.0))

	# gallop when fast, trot when slow
	_leg(p, o, k, -rx * 0.5, lerpf(0.5, 0.12, run), false, 0, w, reach, lift, shade, sock_far, Color.TRANSPARENT)
	_leg(p, o, k, rx * 0.52, lerpf(0.0, 0.62, run), true, 2, w, reach, lift, shade, sock_far, Color.TRANSPARENT)

	# body: nearest size on the sheet, stretched the last little bit
	var n := _nearest(o.fat)
	var b := shape(FATS[n])
	p.push()
	p.move(0.0, cy)
	p.size(rx / float(b.rx), ry / float(b.ry))
	p.move(0.0, -float(b.cy))
	p.jelly(s, "run_%d" % n, o.jig)
	p.pop()

	_leg(p, o, k, -rx * 0.46, 0.0, false, 1, w, reach, lift, base, sock, base)
	p.stroke(Pen.quad(Vector2(-rx * 0.72, cy + ry * 0.16), Vector2(-rx * 0.5, cy - ry * 0.24), Vector2(-rx * 0.2, cy + ry * 0.2)), 2.6, shade)
	_leg(p, o, k, rx * 0.5, 0.5, true, 3, w, reach, lift, base, sock, base)

	if o.neck == "cape" and not o.bare:
		p.push()
		p.move(0.0, cy)
		p.size(rx / 50.0, ry / 40.0)
		p.img(Art.things, Art.things.loop("cape", o.t * 1.75))
		p.pop()

	# head
	p.push()
	p.move(float(k.hx) + o.lunge * 11.0, float(k.hy) + o.head_bob + (0.0 if o.air > 0.0 else sin(o.phase * TAU + 0.7) * 1.6 * run) + o.lunge * 5.0)
	p.turn(-tilt * 0.6 + o.nod)
	var big := 1.0 + 0.05 * f
	p.size(big, big)
	_head(p, s, o, "s", 0.15 + run * 0.85)
	p.pop()
	p.pop()
	p.pop()

static func _draw_tail(p: Pen, s: Art.Sheet, pts: PackedVector2Array, width: float) -> void:
	var pattern: String = s.info.pattern
	p.stroke(pts, width + 5.2, INK)
	p.stroke(pts, width, Color(s.info.mark) if pattern == "siamese" else Color(s.info.base))
	var n := pts.size()
	var tip := pts.slice(n - 3)
	match pattern:
		"tabby":
			for i in [3, 6]:
				p.stroke(pts.slice(i, i + 2), width, Color(s.info.mark))
			p.stroke(tip, width, Color(s.info.belly))
		"tux":
			p.stroke(tip, width, Color(s.info.belly))
		"calico":
			p.stroke(tip, width, Color(s.info.mark2))
		"robo":
			for i in range(2, n - 1, 2):
				p.stroke(pts.slice(i, i + 2), width, Color(s.info.mark))

static func _leg(p: Pen, o: Look, k: Dictionary, hip: float, off: float, front: bool, i: int, w: float, reach: float, lift: float, color: Color, sock: Color, patch: Color) -> void:
	var step := _stride(o.phase + off, reach, lift)
	if o.run < 0.04:
		step = Vector2.ZERO
	var foot := Vector2(hip + step.x, -step.y)
	if o.air > 0.0:
		var tuck := Vector2(hip + 21.0 + 3.0 * i, -(9.0 + 12.0 * o.rise)) if front else Vector2(hip - 19.0 - 4.0 * i, -(6.0 - 8.0 * o.rise))
		foot = foot.lerp(tuck, o.air)
	if o.wiggle > 0.0:
		foot.x += sin(o.t * 26.0 + i * 2.0) * 2.4 * o.wiggle * (0.3 if front else 1.0)
	var top := Vector2(hip, float(k.cy) + float(k.ry) * 0.42)
	var knee := Vector2((hip + foot.x) * 0.5 + (5.0 if front else -6.0) * (0.4 + o.run * 0.6), (top.y + foot.y) * 0.5)
	var pts := Pen.quad(top, knee, foot - Vector2(0.0, w * 0.42), 5)
	var paw := foot + Vector2(3.2, -w * 0.36)
	p.stroke(pts, w + 5.2, INK)
	p.oval(paw.x, paw.y, w * 0.66 + 2.6, w * 0.42 + 2.6, INK)
	p.stroke(pts, w, color)
	p.oval(paw.x, paw.y, w * 0.66, w * 0.42, sock)
	if patch.a > 0.0:
		var toe := Color(INK, 0.55)
		p.stroke(PackedVector2Array([foot + Vector2(5.0, -1.5), foot + Vector2(5.0, -4.5)]), 1.3, toe)
		p.stroke(PackedVector2Array([foot + Vector2(1.4, -1.3), foot + Vector2(1.4, -4.3)]), 1.3, toe)
		p.oval(top.x, top.y - w * 0.12, w * 0.72, w * 0.66, patch)    # blends the leg into the body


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
	_draw_tail(p, s, Pen.cubic(Vector2(w * 0.7, -12.0), Vector2(w + 26.0, -8.0), Vector2(w + 34.0, -28.0 + flick * 0.3), Vector2(w + 22.0, -40.0 + flick), 10), 11.0)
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
	p.push()
	p.size(kx, ky)
	# the belly wobbles most in the middle, so push the whole body a touch
	p.move(o.jig.x * 0.25, 0.0)
	p.size(1.0 + o.jig.y * 0.006, 1.0 - o.jig.y * 0.006)
	p.img(s, ("beg_%d" if o.paws_up else "sit_%d") % n)
	p.pop()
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
