extends "res://game/story_art.gd"
## Paints the small pictures between the levels. Which level each one goes
## before is in data.gd ("tale"), its words are in story.gd.

const MouseArt = preload("res://game/mouse_art.gd")
const FUMES := Color(0.62, 0.86, 0.25)
const CARD := Color("c98f4e")
const CARD_DARK := Color("a56e35")

## The pictures that came with the forty levels: world, scenery, who is in it.
const LATER := {
	"n3": [0, 760.0, ["squeak"]], "n5": [0, 200.0, ["squeak"]], "n10": [1, 640.0, ["squeak", "dash", "boing"]], "n12": [1, 240.0, ["dash"]],
	"n14": [1, 980.0, ["squeak", "dash", "boing"]], "n17": [2, 420.0, ["ninja"]], "n20": [2, 900.0, ["squeak", "boing"]], "n26": [3, 700.0, ["boo"]],
	"n29": [3, 1040.0, ["squeak"]], "n34": [4, 240.0, ["boing", "squeak"]], "n36": [4, 700.0, ["sling"]]}

var half := 165.0             ## from the middle to the side, in units
var sky := 200.0              ## from the floor up to the words, in units


func ready_for(id: String) -> void:
	_cast = Art.sheet("story/cast")
	_parts = Art.sheet("home/bits")
	if LATER.has(id):
		_drop = Backdrop.new(WORLDS[LATER[id][0]])
		for kind: String in LATER[id][2]:
			Art.sheet("mice/" + kind)
		return
	var n := int(id.substr(1))
	_drop = Backdrop.new(WORLDS[2 if n == 20 else floori(n / 5.0)])
	for kind: String in {1: ["dash"], 2: ["snap"], 3: ["chunk", "squeak"], 6: ["dig"], 7: ["float"], 8: ["sling"], 11: ["tin"],
			12: ["gold", "squeak", "dash"], 13: ["snap", "sling", "boing"], 16: ["squeak", "chunk"], 17: ["squeak"], 18: ["ninja", "squeak"],
			19: ["guard"], 21: ["squeak", "boing", "chunk"], 23: ["sling", "snap", "chunk", "boing", "guard"]}.get(n, []):
		Art.sheet("mice/" + kind)

func _zoom(_id: String) -> float:
	return clampf(minf(h / 300.0, w / 330.0), 0.6, 1.5)

func _floor(id: String) -> float:
	return h + 260.0 if id == "l20" else h - 44.0 * _zoom(id)

func back(ci: CanvasItem, id: String) -> void:
	var k := _zoom(id)
	var at := _floor(id)
	var cam := {"l1": 90.0, "l2": 640.0, "l3": 1010.0, "l4": 380.0, "l6": 120.0, "l7": 520.0, "l8": 860.0, "l9": 300.0, "l11": 640.0,
		"l13": 240.0, "l16": 120.0, "l17": 520.0, "l18": 860.0, "l19": 300.0, "l21": 1000.0, "l22": 640.0, "l23": 900.0, "l24": 420.0}.get(id, LATER[id][1] if LATER.has(id) else 240.0) as float
	_pen.begin(ci, Transform2D(0.0, Vector2(k, k), 0.0, Vector2(0.0, at)))
	var tall := maxf(20.0, at / k + 6.0)
	if id in ["l12", "l14"]:
		# brings the moon down to where the action is
		_pen.rect(-4.0, -tall, w / k + 8.0, tall, Color("241a57"))
		tall *= 0.8
	_drop.draw(_pen, w / k + 1.0, tall, maxf(12.0, (h - at) / k + 8.0), k, w * 0.3 / k, cam, t)
	var dim: Color = {"l4": Color(0.2, 0.06, 0.24, 0.5), "l9": Color(0.3, 0.08, 0.3, 0.42), "l19": Color(0.05, 0.05, 0.2, 0.36),
		"l22": Color(0.04, 0.02, 0.12, 0.84), "l24": Color(0.16, 0.05, 0.3, 0.45)}.get(id, Color.TRANSPARENT)
	if dim.a > 0.0:
		_pen.rect(-4.0, -at / k - 8.0, w / k + 8.0, h / k + 300.0, dim)

func front(ci: CanvasItem, id: String) -> void:
	var p := _start(ci, id)
	half = w * 0.5 / p.m.x.x
	sky = (_floor(id) - 78.0) / p.m.x.x
	call("_" + id, p)


# ---------------- helpers ----------------

func _mouse(p: Pen, kind: String, tag: String, x: float, y: float, k: float, flip := false, rot := 0.0, shade := true) -> void:
	if shade:
		p.oval(x, 9.0 if y < 0.0 else y + 3.0, 26.0 * k, 4.5 * k, SHADE)
	p.push()
	p.move(x, y)
	p.turn(rot)
	p.size(-k if flip else k, k)
	MouseArt.figure(p, kind, tag, t + x * 0.01)
	p.pop()

func _trot(p: Pen, kind: String, x: float, y: float, k: float, speed: float, flip := false, tag := "run") -> void:
	_mouse(p, kind, Art.sheet("mice/" + kind).loop(tag, t * speed + x * 0.013), x, y, k, flip)

## Letters that float up and fade.
func _call(p: Pen, text: String, x: float, y: float, big: float, c := Color.WHITE, speed := 0.45, late := 0.0) -> void:
	var q := fposmod(t * speed + late, 1.0)
	p.alpha = clampf(minf(q * 7.0, (1.0 - q) * 3.0), 0.0, 1.0)
	p.word(text, x + sin(q * 7.0) * 3.0, y - q * 26.0, big, c)
	p.alpha = 1.0

func _crumbs(p: Pen, x: float, y: float, n: int, wide: float, c := GOLD) -> void:
	for i in n:
		var q := fposmod(t * 1.1 + i / float(n), 1.0)
		var way := (i - (n - 1) * 0.5) / float(n) * 2.0
		p.img_at(Art.bits, "shard", x + way * wide * q, y - sin(q * PI) * 26.0 + q * 18.0, 0.34 * (1.0 - q * 0.6), t * 6.0 + i, c)

## A filled shape with the fat outline that everything here has.
func _shape(p: Pen, points: PackedVector2Array, c: Color, edge := 5.0) -> void:
	p.ci.draw_set_transform_matrix(p.m)
	p.ci.draw_colored_polygon(points, c)
	var line := points.duplicate()
	line.append(points[0])
	p.stroke(line, edge, Pen.INK)

## The cat on one side, a boss with his piece of cheese on the other.
func _versus(p: Pen, boss: String, k: float) -> void:
	var beat := fposmod(t, 1.6)
	var stamp := maxf(0.0, 1.0 - beat * 5.0)
	var x := half * 0.56
	_shine(p, x, -72.0 * k, 1.5)
	p.oval(x, 12.0, 62.0 * k, 8.0 * k, SHADE)
	_who(p, "with_" + boss, x, 8.0 - absf(sin(minf(beat, 0.5) * TAU)) * 7.0, k, 0.0, true)
	for i in 2:
		p.img_at(Art.bits, "dust", x + (-66.0 if i == 0 else 66.0) * k, 4.0 - (1.0 - stamp) * 10.0, 0.9 * stamp + 0.1, 0.0, Color(1, 1, 1, 0.55 * stamp))
	var o := _look("focus", minf(fat, 1.0))
	o.wiggle = 0.5 + 0.35 * sin(t * 1.7)
	o.head_bob = 5.0 + stamp * 3.0
	_stand(p, -half * 0.68, 16.0 - stamp * 4.0, 1.04, o)


# ---------------- the kitchen ----------------

func _l1(p: Pen) -> void:
	p.img_at(Art.things, "prop_pot_0", half * 0.5, -40.0, 1.3, PI - 0.1)
	p.img_at(Art.things, "prop_carton_0", half * 0.2, -4.0, 1.1, 1.5)
	p.img_at(Art.things, "prop_banana_0", half * 0.26, 28.0, 1.0)
	_trot(p, "dash", half * 0.76, 26.0, 1.2, 2.3)
	var o := _look("scared", minf(fat, 1.0))
	_sit(p, -half * 0.56, 16.0, 1.1, o)
	# and one more comes down
	var q := fposmod(t * 0.62, 1.0)
	var y := 0.0
	if q < 0.4:
		y = -(sky + 40.0) * (1.0 - pow(q / 0.4, 2.0))
	elif q < 0.62:
		y = -26.0 * sin((q - 0.4) / 0.22 * PI)
	p.alpha = clampf((1.0 - q) * 8.0, 0.0, 1.0)
	p.img_at(Art.things, "prop_pot_0", half * 0.02, y + 8.0, 1.35, 0.3 * sin(minf(q, 0.62) * 16.0))
	p.alpha = 1.0
	if q > 0.4 and q < 0.75:
		p.word("CLANG!", half * 0.2, -86.0 - (q - 0.4) * 40.0, 25.0, GOLD)

func _l2(p: Pen) -> void:
	var o := _look("wild", minf(fat, 1.0))
	o.nod = 0.12
	_sit(p, -half * 0.58, 14.0, 1.12, o)
	var q := fposmod(t * 0.55, 1.0)
	for i in 4:
		var x := lerpf(-half * 0.1, half * 0.56, i / 3.0)
		var shut := i == 0 and q > 0.5
		var hop := -sin(clampf((q - 0.5) * 6.0, 0.0, 1.0) * PI) * 16.0 if i == 0 else 0.0
		p.oval(x, 21.0, 30.0, 4.0, SHADE)
		p.img_at(Art.things, "trap_shut" if shut else "trap", x, 18.0 + hop, 1.25)
	if q > 0.5 and q < 0.85:
		p.word("SNAP!", -half * 0.06, -34.0 - (q - 0.5) * 40.0, 22.0, Color.WHITE)
	_mouse(p, "snap", Art.sheet("mice/snap").loop("drop", t * 1.3), half * 0.76, 14.0, 1.45)

func _l3(p: Pen) -> void:
	var chew := sin(t * 9.0)
	for at: Vector3 in [Vector3(-0.08, 20.0, 1.3), Vector3(0.12, 26.0, 1.1), Vector3(0.78, 24.0, 1.3), Vector3(0.6, 30.0, 1.0)]:
		p.img_at(Art.things, "wedge", half * at.x, at.y - 6.0, at.z, at.x * 2.0)
	p.oval(half * 0.4, 14.0, 62.0, 8.0, SHADE)
	p.push()
	p.move(half * 0.4, 12.0)
	p.size(1.95 + chew * 0.03, 1.95 - chew * 0.05)
	p.img(Art.sheet("mice/chunk"), Art.sheet("mice/chunk").once("windup", 0.3 + 0.3 * chew))
	p.pop()
	p.img_at(Art.things, "wedge", half * 0.4 + 60.0, -86.0 + chew * 2.0, 1.5, -0.5)
	_crumbs(p, half * 0.4 + 40.0, -70.0, 5, 34.0)
	_call(p, "NOM", half * 0.02, -118.0, 20.0, Color.WHITE, 0.7)
	_call(p, "NOM", half * 0.8, -138.0, 16.0, Color.WHITE, 0.7, 0.5)
	var o := _look("sad", minf(fat, 1.0))
	_sit(p, -half * 0.6, 16.0, 1.06, o)

func _l4(p: Pen) -> void:
	_versus(p, "cheddar", 1.22)


# ---------------- the garden ----------------

func _l6(p: Pen) -> void:
	for at: Vector3 in [Vector3(-0.92, 2.0, 1.2), Vector3(-0.08, -2.0, 1.4), Vector3(0.94, 2.0, 1.5)]:
		p.img_at(Art.things, "mound_0", half * at.x, at.y, at.z)
	# the cat sits on one that moves
	var lift := maxf(0.0, sin(t * 2.6)) * 9.0
	var o := _look("scared" if lift > 3.0 else "calm", minf(fat, 1.0))
	_sit(p, -half * 0.5, -26.0 - lift, 1.05, o)
	p.push()
	p.move(-half * 0.5, 24.0)
	p.size(2.5, 2.3 + lift * 0.05)
	p.img(Art.things, "mound_1" if lift > 3.0 else "mound_0")
	p.pop()
	var up := clampf(sin(t * 1.7 + 0.5) * 1.6, 0.0, 1.0)
	if up > 0.0:
		var k := lerpf(0.7, 1.35, up)
		p.push()
		p.move(half * 0.46, 14.0 - 24.0 * up)
		p.turn(-0.42 * up)
		p.size(-k, k)
		p.img(Art.sheet("mice/dig"), Art.sheet("mice/dig").loop("run", t * 1.2))
		p.pop()
	p.img_at(Art.things, "mound_%d" % (int(t * 5.0) % 2), half * 0.46, 26.0, 2.3)
	_crumbs(p, half * 0.46, -20.0, 5, 60.0, Color("7d5233"))
	_call(p, "HEE HEE", half * 0.4, -66.0, 17.0, Color("ffd3dc"), 0.42)

func _l7(p: Pen) -> void:
	var room := maxf(20.0, sky - 128.0)
	for i in 3:
		var x: float = half * [-0.08, 0.36, 0.76][i] + sin(t * 0.9 + i * 2.0) * 5.0
		var y: float = -room * [0.34, 0.96, 0.55][i] - 16.0 + sin(t * 1.5 + i * 1.7) * 6.0
		_mouse(p, "float", Art.sheet("mice/float").loop("float", t * 1.91 + i * 0.3), x, y, 1.12, false, sin(t * 1.1 + i) * 0.06, i != 1)
	var o := _look("wild", minf(fat, 1.0))
	o.paws_up = true
	_sit(p, -half * 0.6, 14.0 - absf(sin(t * 3.4)) * 12.0, 1.1, o)
	_call(p, "BYE!", half * 0.0, -room * 0.96 - 62.0, 19.0, Color.WHITE, 0.4)

func _l8(p: Pen) -> void:
	var q := fposmod(t * 0.6, 1.0)
	var hit := q > 0.52
	var head := Vector2(-half * 0.56, -92.0)
	var o := _look("sad" if hit else "scared", minf(fat, 1.0))
	o.nod = -0.12 * maxf(0.0, 1.0 - absf(q - 0.56) * 12.0)
	_sit(p, -half * 0.56, 16.0, 1.1, o)
	var from := Vector2(half * 0.42, -84.0)
	if q > 0.2 and not hit:
		var s := (q - 0.2) / 0.32
		var at := from.lerp(head, s) + Vector2(0.0, -sin(s * PI) * 46.0)
		p.img_at(Art.things, "blob", at.x, at.y, 1.2, t * 9.0)
	elif hit:
		p.alpha = clampf((1.0 - q) * 5.0, 0.0, 1.0)
		p.img_at(Art.bits, "splat", head.x + 4.0, head.y - 8.0 + (q - 0.52) * 24.0, 0.42 + 0.14 * minf(1.0, (q - 0.52) * 14.0))
		p.alpha = 1.0
		if q < 0.82:
			p.word("SPLAT!", head.x + 52.0, head.y - 34.0, 21.0, GOLD)
	for i in 2:
		var s := fposmod(q + i * 0.5, 1.0)
		var pull := s / 0.2 if s < 0.2 else maxf(0.0, 1.0 - (s - 0.2) / 0.12)
		_mouse(p, "sling", Art.sheet("mice/sling").once("aim", pull), half * [0.5, 0.86][i], [16.0, 2.0][i], [1.5, 1.25][i], true)
	for i in 3:
		p.img_at(Art.things, "blob", half * [-0.12, 0.04, 0.2][i], 30.0 - (i % 2) * 5.0, 0.7)

func _l9(p: Pen) -> void:
	for at: Vector3 in [Vector3(-0.1, 0.0, 1.2), Vector3(0.96, 4.0, 1.7), Vector3(-0.96, 0.0, 1.3)]:
		p.img_at(Art.things, "mound_0", half * at.x, at.y, at.z)
	_versus(p, "baroness", 1.24)


# ---------------- the roofs ----------------

func _l11(p: Pen) -> void:
	var road := half * 2.0 + 150.0
	var o := _look("calm", minf(fat, 1.0))
	o.nod = 0.05
	_sit(p, -half * 0.58, -2.0, 1.08, o)
	for i in 3:
		var x := fposmod(t * 34.0 + i * road / 3.0, road) - half - 75.0
		_mouse(p, "tin", Art.sheet("mice/tin").loop("hp3", t * 1.0 + i * 0.37), x, 30.0 - absf(sin(t * 7.0 + i)) * 4.0, 1.4)
	_call(p, "CLANK", half * 0.1, -58.0, 18.0, Color("d5e2ec"), 0.55)
	_call(p, "CLANK", half * 0.66, -72.0, 15.0, Color("d5e2ec"), 0.55, 0.5)

func _l12(p: Pen) -> void:
	_shine(p, half * 0.24, -50.0, 1.7)
	_trot(p, "gold", half * 0.26, 14.0 - absf(sin(t * 2.6)) * 10.0, 1.8, 0.9)
	_sparkle(p, half * 0.24, -52.0, 84.0, 7)
	var bow := maxf(0.0, sin(t * 2.4))
	_mouse(p, "squeak", "run_0", half * 0.84, 30.0, 1.15, true, bow * -0.2)
	_mouse(p, "dash", "run_0", -half * 0.12, 32.0, 1.05, false, bow * 0.2)
	var o := _look("wild", minf(fat, 1.0))
	_sit(p, -half * 0.68, 12.0, 1.06, o)

func _l13(p: Pen) -> void:
	var high := -minf(150.0, sky - 24.0)
	var line := Pen.quad(Vector2(-half - 12.0, high - 6.0), Vector2(half * 0.2, high + 26.0), Vector2(half + 12.0, high - 10.0), 14)
	p.stroke(line, 3.4, Pen.INK)
	var things := ["shirt", "sock", "towel"]
	for i in 3:
		var x: float = half * [-0.16, 0.34, 0.76][i]
		var y := line[clampi(roundi((x + half + 12.0) / (half * 2.0 + 24.0) * 14.0), 0, 14)].y
		p.push()
		p.move(x, y)
		p.turn(sin(t * 1.6 + i * 1.3) * 0.045)
		# whoever hides behind it has forgotten about his feet
		p.push()
		p.move([2.0, -2.0, 0.0][i], [97.0, 98.0, 94.0][i] + absf(sin(t * 5.0 + i * 2.0)) * -3.0)
		p.size(1.16, 1.16)
		p.img(Art.sheet("mice/" + String(["sling", "boing", "snap"][i])), "ice")
		p.pop()
		call("_" + things[i], p)
		for side in [-1.0, 1.0]:
			p.stroke(PackedVector2Array([Vector2(side * [18.0, 9.0, 24.0][i], -7.0), Vector2(side * [18.0, 9.0, 24.0][i], 6.0)]), 5.4, Pen.INK)
			p.stroke(PackedVector2Array([Vector2(side * [18.0, 9.0, 24.0][i], -6.0), Vector2(side * [18.0, 9.0, 24.0][i], 5.0)]), 2.8, Color("f2c98a"))
		p.pop()
	var o := _look("focus", minf(fat, 1.0))
	o.nod = 0.04 + 0.03 * sin(t * 6.0)
	_sit(p, -half * 0.64, 16.0, 1.06, o)
	p.word("?", -half * 0.4, -126.0 + sin(t * 3.0) * 3.0, 24.0, Color.WHITE)

func _shirt(p: Pen) -> void:
	_shape(p, PackedVector2Array([Vector2(-20, 0), Vector2(-50, 20), Vector2(-39, 38), Vector2(-27, 31), Vector2(-27, 76), Vector2(27, 76), Vector2(27, 31), Vector2(39, 38), Vector2(50, 20), Vector2(20, 0), Vector2(8, 9), Vector2(-8, 9)]), Color("ff6f5e"))
	p.img_at(Art.bits, "paw", 0.0, 46.0, 0.8, 0.0, Color("ffe2c4"))

func _sock(p: Pen) -> void:
	_shape(p, PackedVector2Array([Vector2(-15, 0), Vector2(15, 0), Vector2(15, 44), Vector2(37, 54), Vector2(40, 70), Vector2(28, 78), Vector2(0, 76), Vector2(-15, 62)]), Color("2fb8ac"))
	for y in [12.0, 26.0]:
		p.stroke(PackedVector2Array([Vector2(-10.0, y), Vector2(10.0, y)]), 6.0, Color("ffd84d"))

func _towel(p: Pen) -> void:
	_shape(p, PackedVector2Array([Vector2(-31, 0), Vector2(31, 0), Vector2(31, 74), Vector2(-31, 74)]), Color("fff3df"))
	for y in [50.0, 62.0]:
		p.stroke(PackedVector2Array([Vector2(-26.0, y), Vector2(26.0, y)]), 5.0, Color("8a6bd1"))

func _l14(p: Pen) -> void:
	var there := [1.0, 0.0, 0.0]
	for i in [1, 2]:
		there[i] = clampf((fposmod(t, 5.0) - 0.7 - i * 0.55) * 5.0, 0.0, 1.0) * clampf((4.8 - fposmod(t, 5.0)) * 6.0, 0.0, 1.0)
	for i in [1, 2, 0]:
		var x: float = half * [0.04, -0.68, 0.72][i]
		var y: float = [30.0, 4.0, 10.0][i]
		var k: float = [1.7, 1.35, 1.4][i]
		p.img_at(Art.things, "prop_chimney_0", x, y, k)
		var puff := 1.0 - absf(there[i] - 0.5) * 2.0
		if there[i] > 0.0:
			p.alpha = there[i]
			_who(p, "with_shadow", x + 2.0, y - 63.0 * k + 4.0 + sin(t * 1.8 + i) * 1.5, 0.94 if i == 0 else 0.72, 0.0, i == 2)
			p.alpha = 1.0
		if puff > 0.01:
			for j in 5:
				p.img_at(Art.bits, "dust", x + cos(j * 1.3) * 36.0, y - 63.0 * k - 44.0 + sin(j * 2.1) * 30.0, 1.5 * puff, 0.0, Color(0.72, 0.68, 0.9, 0.8 * puff))


# ---------------- the sewer ----------------

func _l16(p: Pen) -> void:
	p.img_at(Art.things, "prop_slime_0", -half * 0.02, 34.0, 1.5)
	for i in 8:
		var q := fposmod(t * 0.26 + i / 8.0, 1.0)
		var x := lerpf(-half * 0.86, half * 0.9, fposmod(i * 0.37, 1.0)) + sin(q * 9.0 + i) * 9.0
		p.img_at(Art.bits, "dust", x, 20.0 - q * minf(190.0, sky), 1.0 + q * 1.3, 0.0, Color(FUMES, 0.36 * sin(q * PI)))
	var o := _look("sad", minf(fat, 1.0))
	o.nod = sin(t * 2.0) * 0.03
	_sit(p, -half * 0.56, 14.0, 1.12, o)
	_mouse(p, "chunk", "run_0", half * 0.42, 12.0, 1.5, true, sin(t * 2.0) * 0.03)
	_mouse(p, "squeak", "run_0", half * 0.82, 26.0, 1.15, true, maxf(0.0, sin(t * 3.0)) * 0.1)
	_call(p, "YOU!", half * 0.2, -112.0, 19.0, Color.WHITE, 0.4)
	_call(p, "?!", -half * 0.24, -112.0, 21.0, Color.WHITE, 0.4, 0.5)

func _l17(p: Pen) -> void:
	var high := -minf(150.0, sky - 14.0)
	for i in 7:
		p.img_at(Art.things, "prop_pipe_0", -half - 20.0 + i * 64.0, high + 22.0, 1.02)
	# a drop on the nose, every time
	for i in 3:
		var x: float = half * [-0.52, 0.06, 0.92][i]
		var q := fposmod(t * [0.9, 0.7, 0.8][i] + i * 0.4, 1.0)
		var stop: float = [-104.0, 28.0, 28.0][i]
		var fall := clampf(q / 0.7, 0.0, 1.0)
		if fall < 1.0:
			var y := lerpf(high + 24.0, stop, fall * fall)
			p.oval(x, y, 5.6, 8.0, Pen.INK)
			p.oval(x, y, 3.6, 6.0, Color("8fe04a"))
		else:
			p.img_at(Art.bits, "ring", x, stop, 0.1 + (q - 0.7) * 1.1, 0.0, Color(0.7, 0.95, 0.4, 1.0 - (q - 0.7) / 0.3))
	var o := _look("sad", minf(fat, 1.0))
	o.blink = fposmod(t * 0.9, 1.0) > 0.68
	_sit(p, -half * 0.54, 16.0, 1.1, o)
	# somebody lives in there
	var peek := clampf(sin(t * 1.3) * 2.0, 0.0, 1.0)
	_mouse(p, "squeak", "run_0", half * 0.5 - 40.0 - 26.0 * peek, 14.0, 1.2, true, 0.0, false)
	p.oval(half * 0.6, 24.0, 76.0, 6.0, SHADE)
	p.img_at(Art.things, "prop_pipe_0", half * 0.6, 18.0, 1.75)

func _l18(p: Pen) -> void:
	var bob := sin(t * 1.9) * 5.0
	var far := sin(t * 1.9 + 1.4) * 4.0
	# two of them have a lead, on a crate
	p.push()
	p.move(half * 0.66, -8.0 + far)
	p.turn(sin(t * 1.4) * 0.05)
	_mouse(p, "ninja", "run_0", -16.0, -48.0, 1.1, true, 0.0, false)
	_mouse(p, "squeak", "scared_0", 26.0, -47.0, 0.9, true, 0.0, false)
	p.img_at(Art.things, "prop_crate_0", 0.0, 24.0, 1.5)
	p.pop()
	p.push()
	p.move(-half * 0.34, bob)
	p.turn(sin(t * 1.4 + 0.6) * 0.05)
	var o := _look("scared", minf(fat, 1.0))
	o.nod = sin(t * 3.0) * 0.04
	p.push()
	p.move(-20.0, -30.0)
	p.size(1.05, 1.05)
	CatArt.draw_sit(p, o)
	p.pop()
	p.img_at(Art.things, "duck", 6.0, -8.0, 1.9)
	p.pop()
	# the water comes up to everyone's belly
	var top := PackedVector2Array()
	for i in 25:
		var x := lerpf(-half - 8.0, half + 8.0, i / 24.0)
		top.append(Vector2(x, 2.0 + sin(x * 0.05 + t * 2.2) * 4.0 + sin(x * 0.021 - t * 1.3) * 3.0))
	var body := top.duplicate()
	body.append(Vector2(half + 8.0, 90.0))
	body.append(Vector2(-half - 8.0, 90.0))
	p.ci.draw_set_transform_matrix(p.m)
	p.ci.draw_colored_polygon(body, Color(0.36, 0.72, 0.3, 0.9))
	p.stroke(top, 5.0, Color("b9f27c"))

func _l19(p: Pen) -> void:
	_shine(p, half * 0.6, -92.0, 1.6)
	p.oval(half * 0.6, 6.0, 78.0, 9.0, SHADE)
	_who(p, "with_king", half * 0.6, 4.0 + sin(t * 1.8) * 1.5, 1.2, 0.0, true)
	var o := _look("calm", minf(fat, 1.0))
	_sit(p, -half * 0.7, 14.0, 0.98, o)
	var bow := maxf(0.0, sin(t * 2.2))
	_mouse(p, "guard", "run_0", -half * 0.02, 32.0, 1.4, true, -bow * 0.12)


# ---------------- the moon ----------------

## Straight up, in a box.
func _l20(p: Pen) -> void:
	var mid := -(_floor("l20") - h * 0.6) / p.m.x.x
	var x := -half * 0.2 + sin(t * 23.0) * 0.9
	var y := mid + 34.0 + sin(t * 2.0) * 5.0
	for i in 9:
		var q := fposmod(t * 0.8 + i / 9.0, 1.0)
		p.img_at(Art.bits, "dust", x - 26.0 - q * 110.0 + sin(i * 3.0) * 12.0, y + 44.0 + q * 130.0 + cos(i * 5.0) * 10.0, 0.9 + q * 1.5, 0.0, Color(0.95, 0.92, 1.0, 0.6 * (1.0 - q)))
	p.push()
	p.move(x, y)
	p.turn(0.34 + sin(t * 1.7) * 0.03)
	p.size(1.12, 1.12)
	# flames
	for i in 3:
		var f := 1.0 + 0.25 * sin(t * 31.0 + i * 2.0)
		p.oval(-24.0 + i * 24.0, 54.0, 11.0, 24.0 * f, Color("ff7a2e"))
		p.oval(-24.0 + i * 24.0, 49.0, 6.0, 15.0 * f, Color("ffd84d"))
	_shape(p, PackedVector2Array([Vector2(-52, -34), Vector2(-86, -50), Vector2(-80, -20), Vector2(-52, -18)]), CARD_DARK)
	var o := _look("wild", 0.05)
	o.nod = sin(t * 2.6) * 0.04
	p.push()
	p.move(0.0, 22.0)
	p.size(1.06, 1.06)
	CatArt.draw_sit(p, o)
	p.pop()
	_shape(p, PackedVector2Array([Vector2(-54, -34), Vector2(54, -34), Vector2(50, 40), Vector2(-50, 40)]), CARD)
	p.rect(-9.0, -31.0, 18.0, 68.0, Color("e0b57c"))
	_shape(p, PackedVector2Array([Vector2(52, -34), Vector2(86, -50), Vector2(82, -20), Vector2(52, -18)]), CARD_DARK)
	p.word("MOON", 0.0, 12.0, 17.0, Pen.INK, false, 0.0)
	p.pop()
	_sparkle(p, x, y - 40.0, 104.0, 6)

func _l21(p: Pen) -> void:
	p.oval(half * 0.36, 12.0, 84.0, 9.0, SHADE)
	p.img_at(Art.things, "prop_cheeserock_0", half * 0.36, 12.0, 2.5)
	var chew := sin(t * 11.0)
	_mouse(p, "squeak", "run_0", half * 0.36 - 112.0 + chew, 20.0, 1.2)
	_crumbs(p, half * 0.36 - 66.0, -8.0, 4, 26.0)
	_mouse(p, "boing", Art.sheet("mice/boing").loop("hop", t * 1.91) if sin(t * 2.6) > 0.0 else "land_0", half * 0.36, -104.0 - maxf(0.0, sin(t * 2.6)) * 26.0, 1.05, false, 0.0, false)
	_mouse(p, "chunk", Art.sheet("mice/chunk").once("windup", 0.3 + 0.3 * chew), half * 0.84, 30.0, 1.12, true)
	var o := _look("focus", minf(fat, 1.0))
	_sit(p, -half * 0.68, 10.0 - (0.5 + 0.5 * sin(t * 1.5)) * 26.0, 1.0, o)
	_call(p, "MMM", half * 0.8, -72.0, 17.0, Color.WHITE, 0.45)

func _l22(p: Pen) -> void:
	p.img_at(Art.bits, "glow", -half * 0.4, -40.0, 2.5, 0.0, Color(0.72, 0.8, 1.0, 0.5))
	for i in 7:
		var x: float = half * [0.1, 0.44, 0.8, 0.26, 0.64, 0.92, -0.86][i]
		var y: float = [-24.0, -66.0, -34.0, -118.0, -132.0, -96.0, -128.0][i]
		if -y > sky - 8.0:
			continue
		var blink := 0.12 if fposmod(t * 0.7 + i * 0.37, 1.0) > 0.93 else 1.0
		var big: float = [1.2, 1.0, 1.3, 0.8, 1.0, 0.8, 0.9][i]
		for side in [-1.0, 1.0]:
			p.oval(x + side * 9.0 * big, y, 6.2 * big, 7.4 * big * blink, Color("ffe36b"))
			p.oval(x + side * 9.0 * big - 1.5, y + 1.0, 2.6 * big, 3.8 * big * blink, Color("2a1030"))
	var o := _look("scared", minf(fat, 1.0))
	o.nod = sin(t * 1.4) * 0.05
	_sit(p, -half * 0.4, 12.0, 1.14, o)
	p.alpha = 0.55
	p.word("MEOW", -half * 0.02, -118.0, 11.0 + sin(t * 2.0) * 0.6, Color.WHITE, false, 0.0)
	p.alpha = 1.0

func _l23(p: Pen) -> void:
	var kinds := ["sling", "snap", "chunk", "boing", "guard"]
	for i in 5:
		var x := lerpf(-half * 0.86, half * 0.5, i / 4.0)
		var k := 1.6 if i == 2 else 1.34
		_mouse(p, kinds[i], Art.sheet("mice/chunk").once("windup", 0.3 + 0.3 * sin(t * 8.0)) if i == 2 else "run_0", x, -34.0 - absf(sin(t * 3.0 + i * 1.4)) * 4.0, k, i > 2, 0.0, false)
	var a := -half * 1.1
	var wide := half * 1.78
	_shape(p, PackedVector2Array([Vector2(a, -46.0), Vector2(a + wide, -46.0), Vector2(a + wide, 18.0), Vector2(a, 18.0)]), Color("fff3df"))
	for i in 8:
		p.oval(a + (i + 0.5) * wide / 8.0, 13.0, wide / 17.0, 7.0, Color("e8d3f5"))
	for i in 5:
		p.img_at(Art.things, ["wedge", "milk", "wedge", "treat", "wedge"][i], lerpf(-half * 0.8, half * 0.44, i / 4.0), [-55.0, -66.0, -56.0, -57.0, -55.0][i], 1.1 if i != 1 else 0.9)
	var o := _look("yum" if fposmod(t, 2.0) > 0.9 else "happy", fat)
	_sit(p, half * 0.74, 26.0, 1.06, o)

func _l24(p: Pen) -> void:
	_versus(p, "mecha", 1.12)


# ---------------- the levels that came later ----------------

## A shelf from x0 to x1, with its top at y.
func _shelf(p: Pen, world: String, x0: float, x1: float, y: float, k := 1.0) -> void:
	var s := Art.things
	var id := "ledge_" + world
	var n := maxi(1, roundi((x1 - x0 - 80.0 * k) / (80.0 * k)))
	var step := (x1 - x0 - 80.0 * k) / n
	for i in n:
		p.push()
		p.move(x0 + 40.0 * k + i * step, y)
		p.size(step / 80.0 * 1.004, k)
		p.img(s, id + "_m")
		p.pop()
	p.img_at(s, id + "_l", x0, y, k)
	p.img_at(s, id + "_r", x1 - 40.0 * k, y, k)

func _n3(p: Pen) -> void:
	var y := -minf(74.0, sky * 0.5)
	_shelf(p, "kitchen", -half * 0.34, half * 1.2, y)
	# one after the other, always looking the other way
	var q := fposmod(t * 0.55, 1.0)
	var list := ["cup", "vase", "jar", "cup"]
	var round_ := int(t * 0.55) % 4
	for i in 3:
		p.img_at(Art.things, "knock_" + String(list[(round_ + i + 1) % 4]), half * (0.18 + 0.36 * i) - half * 0.36 * smoothstep(0.55, 0.95, q), y, 1.25)
	if q < 0.62:
		var push := smoothstep(0.08, 0.3, q)
		var fall := maxf(0.0, (q - 0.3) / 0.32)
		p.img_at(Art.things, "knock_" + String(list[round_]), -half * 0.18 - 34.0 * push - 16.0 * fall, y + (112.0 - y * 0.0) * fall * fall, 1.25, -2.4 * fall)
	else:
		p.alpha = clampf((0.95 - q) * 6.0, 0.0, 1.0)
		for i in 5:
			p.img_at(Art.bits, "shard", -half * 0.18 - 50.0 + (i - 2) * 26.0 * (q - 0.55) * 4.0, 24.0 - sin((q - 0.62) * 8.0) * 22.0, 0.5, i * 1.3 + q * 6.0, [Color("ff6a55"), Color("4aa8e8"), Color.WHITE][i % 3])
		p.word("CRASH!", -half * 0.2, -14.0 - (q - 0.6) * 60.0, 19.0, Color.WHITE)
		p.alpha = 1.0
	var o := _look("smug", minf(fat, 1.0))
	o.nod = -0.05
	_sit(p, -half * 0.66, 16.0, 1.1, o)
	var paw := smoothstep(0.02, 0.2, q) * (1.0 - smoothstep(0.3, 0.45, q))
	if paw > 0.02:
		var base := Color(Art.sheet("cat/" + o.fur).info.base)
		var from := Vector2(-half * 0.66 + 34.0, -34.0)
		var to := from.lerp(Vector2(-half * 0.18 - 26.0, y - 16.0), paw)
		p.limb(Pen.quad(from, (from + to) * 0.5 + Vector2(-4.0, -12.0), to, 6), 13.0, base)
		p.oval(to.x, to.y, 11.0, 10.0, Pen.INK)
		p.oval(to.x, to.y, 8.4, 7.4, Color(Art.sheet("cat/" + o.fur).info.sock))

func _n5(p: Pen) -> void:
	var q := fposmod(t * 0.7, 1.0)
	var up := sin(q * PI)
	var high := minf(118.0, sky - 72.0)
	var squash := 1.0 - 0.4 * exp(-q * 14.0) * cos(q * 40.0)
	p.oval(-half * 0.1, 18.0, 70.0, 8.0, SHADE)
	p.push()
	p.move(-half * 0.1, 16.0)
	p.size(2.0 / sqrt(squash), 2.0 * squash)
	p.img(Art.things, "bounce_kitchen")
	p.pop()
	for i in 2:
		p.img_at(Art.things, "toast", -half * 0.1 + (-46.0 if i == 0 else 60.0) * (0.4 + q), -40.0 - sin(minf(1.0, q * 1.2) * PI) * high * 0.8, 1.3, q * (5.0 if i else -4.0))
	var o := _look("wild" if q < 0.55 else "scared", minf(fat, 1.0))
	o.run = 0.9
	o.air = 1.0
	o.rise = cos(q * PI)
	o.ears = 0.3 * cos(q * PI)
	p.push()
	p.move(-half * 0.1, -34.0 - up * high)
	p.turn(-0.25 * cos(q * PI))
	p.size(1.0, 1.0)
	CatArt.draw_run(p, o)
	p.pop()
	_mouse(p, "squeak", "run_0", half * 0.72, 22.0, 1.35, true, -0.1 * up)
	if q < 0.4:
		p.word("DING!", half * 0.44, -72.0 - q * 40.0, 22.0, GOLD)

func _n10(p: Pen) -> void:
	var y := -minf(78.0, sky * 0.52)
	for x: float in [-half * 0.72, half * 0.2, half * 0.94]:
		p.push()
		p.move(x, y)
		p.size(1.0, 1.0)
		p.img(Art.things, "ledge_garden_s")
		p.pop()
	_shelf(p, "garden", -half * 1.2, half * 1.2, y)
	var road := half * 2.0 + 140.0
	for i in 3:
		var x := fposmod(t * 70.0 + i * road / 3.0, road) - half - 70.0
		_mouse(p, ["squeak", "dash", "boing"][i], Art.sheet("mice/" + String(["squeak", "dash", "boing"][i])).loop("run", t * 2.2 + i * 0.3), x, y - 2.0, 1.15, false, 0.0, false)
	var o := _look("focus", minf(fat, 1.0))
	o.nod = -0.12 + 0.03 * sin(t * 3.0)
	_sit(p, -half * 0.3, 18.0, 0.98, o)
	_call(p, "NA NA NA", half * 0.5, y - 52.0, 16.0, Color("ffd3dc"), 0.42)

func _n12(p: Pen) -> void:
	p.oval(half * 0.08, 18.0, half * 0.78, 34.0, Color("7a5230"))
	p.oval(half * 0.08, 19.0, half * 0.73, 29.0, Color("3f9fdc"))
	p.oval(half * 0.08, 23.0, half * 0.66, 23.0, Color("5cc0f2"))
	var q := fposmod(t * 0.42, 1.0)
	for i in 3:
		# they all look up at the same moment
		var look := -0.32 * sin(clampf((q - 0.12 - i * 0.05) * 2.2, 0.0, 1.0) * PI)
		p.img_at(Art.things, "duck", half * (-0.3 + i * 0.38), 16.0 + [4.0, -6.0, 8.0][i] + sin(t * 2.0 + i) * 1.6, 0.92, look)
	var o := _look("wild", minf(fat, 1.0))
	o.run = 1.0
	o.air = 1.0
	o.rise = cos(q * PI)
	o.ears = 0.45
	var x := lerpf(-half - 90.0, half + 90.0, q)
	p.push()
	p.move(x, -14.0 - sin(q * PI) * minf(92.0, sky - 90.0))
	p.turn(-0.28 * cos(q * PI))
	CatArt.draw_run(p, o)
	p.pop()
	_call(p, "QUACK?", half * 0.5, -40.0, 17.0, Color.WHITE, 0.42, 0.55)

func _n14(p: Pen) -> void:
	var road := half * 2.0 + 160.0
	for r in 3:
		if r == 2:
			var o := _look("dizzy", minf(fat, 1.0))
			_sit(p, -half * 0.12, 18.0, 1.06, o)
		for i in 5:
			var x := fposmod(t * (120.0 + r * 34.0) + i * road / 5.0 + r * 41.0, road) - half - 80.0
			var kind: String = ["squeak", "dash", "squeak", "boing", "squeak"][(i + r) % 5]
			_mouse(p, kind, Art.sheet("mice/" + kind).loop("scared", t * 2.6 + i * 0.21), x, [-14.0, 6.0, 40.0][r], [0.85, 1.0, 1.25][r], false, 0.0, r > 0)

func _n17(p: Pen) -> void:
	var wide := half * 0.42
	p.fade_rect(-wide, -2.0, wide * 2.0, 120.0, Color("4a2a6e"), Color("1a0f38"))
	for x: float in [-wide, wide]:
		p.rect(x - 9.0, -5.0, 18.0, 13.0, Pen.INK)
		p.rect(x - 6.6, -2.8, 13.2, 8.6, Color("ffb8a4"))
	var q := fposmod(t * 0.36, 1.0)
	# hangs there for a moment, looks down, and only then...
	var x := lerpf(-half * 0.9, 0.0, smoothstep(0.0, 0.3, q))
	var fall := maxf(0.0, (q - 0.72) / 0.28)
	var o := _look("wild" if q < 0.32 else ("calm" if q < 0.5 else ("worried" if q < 0.64 else "scared")), minf(fat, 1.0))
	o.run = 1.0
	o.phase = t * 3.4
	o.blur = 1.0 if q > 0.2 and q < 0.72 else 0.0
	o.look = Vector2(0.2, 1.0) if q > 0.5 else Vector2(1.0, 0.0)
	o.ears = 0.4 if q < 0.35 else -0.35 * fall
	p.push()
	p.move(x, -4.0 + 260.0 * fall * fall)
	CatArt.draw_run(p, o)
	p.pop()
	if q > 0.5 and q < 0.74:
		p.word("OH.", x + 74.0, -112.0, 21.0, Color.WHITE)
	_mouse(p, "ninja", "run_0", half * 0.74, 12.0, 1.5, true, 0.05 * sin(t * 5.0))

func _n20(p: Pen) -> void:
	var high := -minf(132.0, sky - 30.0)
	_shelf(p, "roofs", half * 0.16, half * 1.3, -44.0)
	_shelf(p, "roofs", half * 0.34, half * 1.3, high)
	var step := fposmod(t * 0.5, 1.0)
	_mouse(p, "squeak", Art.sheet("mice/squeak").loop("run", t * 1.6), lerpf(half * 0.24, half * 0.9, step), -46.0, 1.1, false, 0.0, false)
	_mouse(p, "boing", "run_0", half * 0.78, high - 2.0, 1.15, true, 0.04 * sin(t * 4.0), false)
	var q := fposmod(t * 0.6, 1.0)
	var up := sin(q * PI)
	var squash := 1.0 - 0.4 * exp(-q * 14.0) * cos(q * 40.0)
	p.oval(-half * 0.44, 18.0, 66.0, 8.0, SHADE)
	p.push()
	p.move(-half * 0.44, 16.0)
	p.size(1.9 / sqrt(squash), 1.9 * squash)
	p.img(Art.things, "bounce_roofs")
	p.pop()
	var o := _look("happy" if q > 0.3 and q < 0.75 else "wild", minf(fat, 1.0))
	o.run = 0.8
	o.air = 1.0
	o.rise = cos(q * PI)
	p.push()
	p.move(-half * 0.44, -32.0 - up * (-high - 16.0))
	p.turn(-0.2 * cos(q * PI))
	CatArt.draw_run(p, o)
	p.pop()

func _n26(p: Pen) -> void:
	var y := -minf(96.0, sky * 0.6)
	for i in 3:
		var peek := clampf(sin(t * 1.5 + i * 1.9) * 1.7, 0.0, 1.0)
		_mouse(p, "boo", Art.sheet("mice/boo").loop("run", t * 1.4 + i * 0.3), half * [-0.02, 0.44, 0.88][i], y + 26.0 - 34.0 * peek, 1.2, true, 0.05 * sin(t * 3.0 + i), false)
	_shelf(p, "sewer", -half * 0.5, half * 1.3, y)
	for i in 3:
		_call(p, ["LA", "LA", "LAAA"][i], half * [0.02, 0.46, 0.84][i], y - 58.0, [15.0, 17.0, 19.0][i], Color("d9f7ff"), 0.4, i * 0.33)
	var o := _look("worried", minf(fat, 1.0))
	o.nod = -0.1 + 0.05 * sin(t * 2.0)
	_sit(p, -half * 0.6, 16.0, 1.1, o)

func _n29(p: Pen) -> void:
	# the more it drinks, the bigger it gets
	var q := fposmod(t * 0.3, 1.0)
	var grow := lerpf(1.3, 3.1, smoothstep(0.1, 0.8, q)) * (1.0 + 0.05 * sin(t * 12.0) * (1.0 - smoothstep(0.8, 0.9, q)))
	if q > 0.92:
		grow = lerpf(3.1, 1.3, (q - 0.92) / 0.08)
	_mouse(p, "squeak", "run_0", half * 0.5, 16.0, grow, true, -0.05 * sin(t * 6.0))
	p.img_at(Art.things, "prop_barrel_0", half * -0.06, 24.0, 1.5)
	for i in 3:
		var s := fposmod(t * 1.3 + i / 3.0, 1.0)
		p.oval(half * -0.06 + 20.0 + sin(i * 2.0) * 12.0, -58.0 - s * 34.0, 4.0 + 3.0 * s, 4.0 + 3.0 * s, Color(0.66, 0.88, 0.37, 1.0 - s))
	_call(p, "GLUG", half * 0.18, -96.0, 18.0, Color("b9f27c"), 0.9)
	var o := _look("scared" if grow > 2.4 else "worried", minf(fat, 1.0))
	_sit(p, -half * 0.68, 18.0, 0.98, o)

func _n34(p: Pen) -> void:
	for i in 2:
		var y: float = -minf(150.0, sky) * [0.36, 0.78][i] + sin(t * 1.2 + i * 2.0) * 5.0
		var x: float = fposmod(-t * [22.0, 14.0][i] + [0.0, 190.0][i], half * 2.0 + 260.0) - half - 130.0
		_shelf(p, "moon", x - 78.0, x + 78.0, y)
		_mouse(p, ["squeak", "boing"][i], "run_0", x + 10.0, y - 2.0, 1.15, true, 0.05 * sin(t * 3.0 + i), false)
	var o := _look("hungry", minf(fat, 1.0))
	o.run = 0.35
	o.phase = t * 0.8
	o.air = 0.6
	p.push()
	p.move(-half * 0.34 + sin(t * 0.7) * 12.0, -36.0 + sin(t * 1.1) * 14.0)
	p.move(0.0, -40.0)
	p.turn(sin(t * 0.6) * 0.5)
	p.move(0.0, 40.0)
	CatArt.draw_run(p, o)
	p.pop()

func _n36(p: Pen) -> void:
	var q := fposmod(t * 0.8, 1.0)
	var o := _look("dizzy" if q > 0.45 and q < 0.75 else "worried", minf(fat, 1.0))
	o.hat = "pothelm"
	o.sy = 1.0 - 0.16 * exp(-maxf(0.0, q - 0.45) * 14.0) * (1.0 if q > 0.45 else 0.0)
	_sit(p, -half * 0.4, 16.0, 1.12, o)
	var top := -178.0
	var x := -half * 0.4
	if q < 0.45:
		var f := q / 0.45
		p.push()
		p.move(x, lerpf(-sky - 70.0, top + 40.0, f * f))
		p.img_at(Art.things, "flame", 0.0, -22.0, 0.8)
		p.img_at(Art.things, "prop_rock_0", 0.0, 0.0, 0.9, f * 2.0)
		p.pop()
	else:
		var f := (q - 0.45) / 0.55
		p.img_at(Art.things, "prop_rock_0", x + 190.0 * f, top + 40.0 - sin(f * PI * 0.8) * 60.0 + 190.0 * f * f, 0.9, f * 5.0)
		if q < 0.8:
			p.word("DONG!", x + 78.0, -168.0 - f * 20.0, 23.0, GOLD)
	for i in 3:
		p.img_at(Art.things, "prop_rock_0", half * [0.2, 0.56, 0.96][i], [30.0, 14.0, 34.0][i], [0.8, 1.15, 0.7][i], [0.2, 0.0, -0.3][i])
	_mouse(p, "sling", "run_0", half * 0.74, 30.0, 1.35, true, 0.04 * sin(t * 4.0))
