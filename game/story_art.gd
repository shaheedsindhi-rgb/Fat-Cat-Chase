extends RefCounted
## Paints the comic panels. `back` is the scenery, `front` is everyone in it.
## Both get a pen whose (0, 0) is the floor in the middle of the panel.

const Pen = preload("res://game/pen.gd")
const Backdrop = preload("res://game/backdrop.gd")
const CatArt = preload("res://game/cat_art.gd")
const NIGHT := Color(0.055, 0.035, 0.24, 0.6)
const SHADE := Color(0.12, 0.055, 0.2, 0.3)
const GOLD := Color("ffd84d")
const WORLDS := ["kitchen", "garden", "roofs", "sewer", "moon"]
const BOSSES := ["cheddar", "baroness", "shadow", "king", "mecha"]
## Where a voice comes from, as a share of the panel: the bubble points there.
const MOUTHS := {"gone": Vector2(0.63, 0.4), "go": Vector2(0.33, 0.45), "home": Vector2(0.72, 0.4), "end": Vector2(0.78, 0.46), "l19": Vector2(0.44, 0.72)}

var w := 420.0
var h := 250.0
var t := 0.0
var wear: Dictionary = {}
var fat := 0.0
var _pen := Pen.new()
var _drop: Backdrop
var _cast: Art.Sheet
var _parts: Art.Sheet
var _room: Texture2D
var _window: Texture2D
var _den: Texture2D


## Loads what this picture needs before it is shown.
func ready_for(id: String) -> void:
	_cast = Art.sheet("story/cast")
	_parts = Art.sheet("home/bits")
	var world := _world_of(id)
	if world >= 0:
		_drop = Backdrop.new(WORLDS[world])
	elif id == "gang":
		_den = Art.picture("story/den")
	else:
		_room = Art.picture("home/room")
		_window = Art.picture("home/window_" + ("night" if id == "stare" else "day"))
	if id in ["nap", "heist", "next3"]:
		Art.sheet("mice/squeak")

static func _world_of(id: String) -> int:
	if id in ["heist", "gone", "go"]:
		return 0
	if id == "next4":
		return 2
	if id.begins_with("won") or id.begins_with("next"):
		return int(id.right(1))
	return -1

## How far down the floor is, and how big things are drawn.
func _floor(id: String) -> float:
	match id:
		"gang": return h - 58.0 * _zoom(id)
		"next4": return h + 250.0
		"end": return h * 0.66
	return h - 40.0

func _zoom(id: String) -> float:
	var tall := clampf(h / 250.0, 0.8, 1.6)
	match id:
		"gang": return maxf(w / 456.0, h / 386.0)
		"nap": return 0.96 * minf(tall, 1.3)
		"heist": return 0.9 * minf(tall, 1.25)
		"gone", "home": return 0.74 * minf(tall, 1.4)
		"go": return clampf(h / 372.0, 0.7, 1.1)
		"stare": return 0.94 * minf(tall, 1.3)
		"end": return clampf(w / 440.0, 0.85, 1.3)
	return clampf(h / 330.0, 0.72, 1.15)

func _start(ci: CanvasItem, id: String) -> Pen:
	var k := _zoom(id)
	_pen.begin(ci, Transform2D(0.0, Vector2(k, k), 0.0, Vector2(w * 0.5, _floor(id))))
	return _pen


# ---------------- scenery ----------------

func back(ci: CanvasItem, id: String) -> void:
	var k := _zoom(id)
	var at := _floor(id)
	if _drop != null:
		var cam := {"heist": 610.0 + t * 74.0, "gone": 545.0, "go": 1190.0, "won0": 60.0, "next3": 260.0, "won3": 700.0}.get(id, 240.0) as float
		_pen.begin(ci, Transform2D(0.0, Vector2(k, k), 0.0, Vector2(0.0, at)))
		var tall := maxf(20.0, at / k + 6.0)
		if id == "next2":
			# brings the moon down behind Shadow Squeak
			_pen.rect(-4.0, -tall, w / k + 8.0, tall, Color("241a57"))
			tall *= 0.74
		_drop.draw(_pen, w / k + 1.0, tall, maxf(12.0, (h - at) / k + 8.0), k, w * 0.3 / k, cam, t)
		if id == "heist":
			_pen.rect(-4.0, -at / k - 8.0, w / k + 8.0, h / k + 20.0, NIGHT)
		elif id == "next1":
			_pen.rect(-4.0, -at / k - 8.0, w / k + 8.0, h / k + 20.0, Color(0.35, 0.1, 0.3, 0.3))
		return
	var p := _start(ci, id)
	ci.draw_set_transform_matrix(p.m)
	if id == "gang":
		ci.draw_texture_rect(_den, Rect2(-230.0, -330.0, 460.0, 390.0), false)
		return
	var spare := maxf(1.0, w / k / 680.0)
	ci.draw_texture_rect(_room, Rect2(-340.0 * spare, -700.0, 680.0 * spare, 1220.0), false)
	ci.draw_rect(Rect2(-w / k, -1500.0, w * 2.0 / k, 801.0), Color("114b5a"))
	ci.draw_texture_rect(_window, Rect2(13.0, -444.0, 200.0, 270.0), false)
	if id == "end":
		for i in 5:
			p.img_at(_parts, "frame_%d_1" % i, -177.0 + (i % 3) * 66.0 + (33.0 if i > 2 else 0.0), -386.0 + (78.0 if i > 2 else 0.0))
	if id == "stare":
		p.rect(-w / k, -at / k - 8.0, w * 2.0 / k, h / k + 20.0, NIGHT)
		# moonlight from the window
		p.alpha = 0.16
		p.ci.draw_set_transform_matrix(p.m)
		p.ci.draw_colored_polygon(PackedVector2Array([Vector2(60.0, -300.0), Vector2(170.0, -300.0), Vector2(60.0, 60.0), Vector2(-150.0, 60.0)]), Color(0.72, 0.8, 1.0, 0.16))
		p.alpha = 1.0


# ---------------- everyone ----------------

func front(ci: CanvasItem, id: String) -> void:
	var p := _start(ci, id)
	if id.begins_with("won"):
		_won(p, int(id.right(1)))
		return
	call("_" + id, p)

func _look(mood: String, how_fat: float) -> CatArt.Look:
	var o := CatArt.Look.new()
	o.fur = wear.get("fur", "marmalade")
	o.hat = wear.get("hat", "none")
	o.face = wear.get("face", "none")
	o.neck = wear.get("neck", "none")
	o.t = t
	o.fat = how_fat
	o.mood = mood
	o.blink = fposmod(t, 3.4) > 3.28
	return o

func _sit(p: Pen, x: float, y: float, k: float, o: CatArt.Look) -> void:
	p.oval(x, y + 3.0, (44.0 + 26.0 * o.fat) * k, 7.0 * k, SHADE)
	p.push()
	p.move(x, y)
	p.size(k, k)
	CatArt.draw_sit(p, o)
	p.pop()

func _stand(p: Pen, x: float, y: float, k: float, o: CatArt.Look) -> void:
	p.oval(x + 6.0, y + 3.0, (46.0 + 16.0 * o.fat) * k, 7.0 * k, SHADE)
	p.push()
	p.move(x, y)
	p.size(k, k)
	CatArt.draw_run(p, o)
	p.pop()

func _who(p: Pen, id: String, x: float, y: float, k: float, rot := 0.0, flip := false) -> void:
	p.push()
	p.move(x, y)
	p.turn(rot)
	p.size(-k if flip else k, k)
	p.img(_cast, id)
	p.pop()

func _squeak(p: Pen, x: float, y: float, k: float, speed: float, tag := "run") -> void:
	p.oval(x, y + 2.0, 24.0 * k, 4.0 * k, SHADE)
	p.img_at(Art.sheet("mice/squeak"), "%s_%d" % [tag, int(fposmod(t * speed + x * 0.013, 1.0) * 8.0) % 8], x, y, k)

func _stars(p: Pen, x: float, y: float, wide: float) -> void:
	for i in 3:
		var a := t * 4.4 + i * TAU / 3.0
		p.img_at(Art.bits, "starline", x + cos(a) * wide, y + sin(a) * wide * 0.24, 0.62)

## Rays and a glow, for something precious.
func _shine(p: Pen, x: float, y: float, k: float) -> void:
	p.img_at(Art.bits, "glow", x, y, 1.9 * k, 0.0, Color(1.0, 0.86, 0.4, 0.75))
	p.ci.draw_set_transform_matrix(p.m)
	for i in 8:
		var a := t * 0.35 + i * TAU / 8.0
		var r := 92.0 * k
		p.ci.draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + cos(a - 0.12) * r, y + sin(a - 0.12) * r), Vector2(x + cos(a + 0.12) * r, y + sin(a + 0.12) * r)]), Color(1.0, 0.9, 0.5, 0.2))

func _sparkle(p: Pen, x: float, y: float, wide: float, n := 4) -> void:
	for i in n:
		var q := fposmod(t * 0.7 + i / float(n), 1.0)
		var a := i * 2.4 + 0.6
		p.img_at(Art.bits, "spark", x + cos(a) * wide, y + sin(a) * wide * 0.7, 0.55 * sin(q * PI), t, Color.WHITE)

func _table(p: Pen, x: float, y: float, k: float, pieces: int, dome: bool) -> void:
	p.push()
	p.move(x, y)
	p.size(k, k)
	p.img(_parts, "table")
	if pieces > 0:
		p.img_at(_parts, "gold_%d" % pieces, 0.0, -69.0)
	else:
		p.img(_parts, "crumbs")
	if dome:
		p.img(_parts, "dome")
	p.pop()


func _nap(p: Pen) -> void:
	var half := w * 0.5 / p.m.x.x
	var o := _look("sleep", 0.05)
	o.nod = 0.1 + sin(t * 1.3) * 0.03
	_sit(p, 0.0, -46.0, 1.16, o)
	for i in 3:
		var q := fposmod(t * 0.36 + i / 3.0, 1.0)
		p.alpha = clampf(minf(q * 6.0, (1.0 - q) * 3.0), 0.0, 1.0)
		p.word("Z", 48.0 + q * 34.0 + sin(q * 9.0) * 4.0, -136.0 - q * 62.0, 11.0 + 11.0 * q, Color.WHITE)
	p.alpha = 1.0
	# nobody minds the mice
	var road := half * 2.0 + 190.0
	for i in 2:
		var x := fposmod(t * 58.0 + i * 96.0 + 60.0, road) - half - 95.0
		_squeak(p, x, 22.0 + i * 5.0, 1.15, 1.5)
		p.img_at(Art.things, "treat" if i == 0 else "wedge", x - 3.0, -21.0 + i * 3.0 + absf(sin(t * 9.0 + i)) * -2.0, 0.9)

func _heist(p: Pen) -> void:
	var bump := absf(sin(t * 7.0)) * -2.0
	p.oval(24.0, 4.0, 52.0, 7.0, SHADE)
	_shine(p, 24.0, -46.0, 0.75)
	_who(p, "push_%d" % (int(t * 11.0) % 8), -58.0, 0.0, 1.0)
	p.oval(-58.0, 3.0, 50.0, 6.0, SHADE)
	p.img_at(_cast, "face", 24.0, -47.0 + bump, 1.0, t * 1.6)
	_squeak(p, 128.0, 6.0, 1.15, 2.4)
	_squeak(p, 176.0, 10.0, 1.05, 2.5)
	p.word("SHHH!", 146.0, -62.0 + sin(t * 6.0) * 2.0, 17.0, Color.WHITE)
	for i in 3:
		var q := fposmod(t * 1.6 + i / 3.0, 1.0)
		p.img_at(Art.bits, "dust", -112.0 - q * 34.0, -4.0 - q * 10.0, 0.5 * (1.0 - q) + 0.1, 0.0, Color(1, 1, 1, 0.5 * (1.0 - q)))

func _gone(p: Pen) -> void:
	var shake := sin(t * 34.0) * 1.6 * maxf(0.0, 1.0 - t * 0.7)
	_who(p, "owner_shock", 74.0 + shake, 26.0, 1.0, sin(t * 2.0) * 0.01)
	_table(p, -84.0, 14.0, 1.22, 0, false)
	p.img_at(Art.things, "warn", -84.0, -124.0 + sin(t * 8.0) * 3.0, 1.4)
	var o := _look("scared", 0.05)
	o.nod = sin(t * 3.0) * 0.03
	_sit(p, 212.0, 20.0, 0.95, o)

func _gang(p: Pen) -> void:
	var order := ["cheddar", "baroness", "king", "shadow", "mecha"]
	for i in 5:
		var x: float = [-166.0, -90.0, -4.0, 78.0, 150.0][i]
		var y := 12.0 + (8.0 if i % 2 else 0.0)
		var k := 0.78 if i == 2 else 0.68
		p.oval(x, y + 2.0, 40.0 * k * 1.3, 6.0, SHADE)
		_who(p, "with_" + String(order[i]), x - 6.0, y - absf(sin(t * 3.2 + i * 1.1)) * 4.0, k)
	for i in 2:
		var q := fposmod(t * 0.4 + i * 0.5, 1.0)
		p.alpha = clampf(minf(q * 6.0, (1.0 - q) * 3.0), 0.0, 1.0)
		p.word("HEE HEE", [-120.0, 116.0][i] + sin(q * 7.0) * 5.0, -118.0 - q * 44.0, 14.0, Color("ff9db0"))
	p.alpha = 1.0

func _go(p: Pen) -> void:
	_who(p, "owner_point", -88.0, 28.0, 1.0, sin(t * 2.0) * 0.012)
	var o := _look("focus", 0.05)
	o.wiggle = 0.5 + 0.35 * sin(t * 1.7)
	o.head_bob = 5.0
	_stand(p, 74.0, 22.0, 1.2, o)

func _won(p: Pen, n: int) -> void:
	var half := w * 0.5 / p.m.x.x
	var up := -(_floor("won0") / p.m.x.x) * 0.6 - 12.0 + sin(t * 2.0) * 3.0
	_shine(p, 0.0, up, 1.15)
	p.img_at(_parts, "gold_%d" % (n + 1), 0.0, up + 18.0, 1.75)
	_sparkle(p, 0.0, up, 74.0, 5)
	var o := _look("happy", fat)
	o.head_bob = -absf(sin(t * 3.0)) * 2.0
	_stand(p, -half * 0.5, 6.0, 1.08, o)
	var x := half * 0.5
	var k := 0.94 if n != 4 else 1.2
	p.oval(x, 6.0, 52.0, 7.0, SHADE)
	_who(p, "ko_" + String(BOSSES[n]), x, 6.0, k, 0.16 + sin(t * 2.4) * 0.05, true)
	_stars(p, x - 8.0, -118.0 * k if n != 4 else -96.0, 34.0)

func _next1(p: Pen) -> void:
	for i in 4:
		p.img_at(Art.things, "mound_0", -160.0 + i * 46.0, 8.0 - i * 1.0, 0.55 + i * 0.12)
	var y := 34.0 - 12.0 * absf(sin(t * 1.5))
	_who(p, "with_baroness", 72.0, y, 1.12)
	p.img_at(Art.things, "mound_%d" % (int(t * 4.0) % 2), 66.0, 24.0, 2.5)
	for i in 5:
		var q := fposmod(t * 0.9 + i * 0.2, 1.0)
		p.img_at(Art.bits, "shard", 66.0 + (i - 2.0) * 30.0 * (0.5 + q), -8.0 - sin(q * PI) * 52.0, 0.3 * (1.0 - q * 0.5), t * 5.0 + i, Color("7d5233"))

func _next2(p: Pen) -> void:
	var half := w * 0.5 / p.m.x.x
	var x := half * 0.36
	p.img_at(Art.things, "prop_chimney_0", x, 10.0, 2.3)
	_who(p, "with_shadow", x + 2.0, -96.0 + sin(t * 1.8) * 1.5, 0.98)
	for i in 4:
		var q := fposmod(t * 0.3 + i * 0.25, 1.0)
		p.img_at(Art.bits, "dust", x - 40.0 - q * 60.0, -100.0 - q * 70.0, 0.5 + q, 0.0, Color(0.5, 0.45, 0.68, 0.4 * (1.0 - q)))

func _next3(p: Pen) -> void:
	for at: Vector2 in [Vector2(42.0, 8.0), Vector2(106.0, 8.0)]:
		p.img_at(Art.things, "prop_barrel_0", at.x, at.y, 1.3)
	p.img_at(Art.things, "prop_barrel_1", 74.0, -44.0, 1.3)
	_who(p, "with_king", 74.0, -101.0 + sin(t * 2.0) * 1.5, 0.92)
	for i in 2:
		var bow := maxf(0.0, sin(t * 2.4 + i * 0.7))
		p.oval(-128.0 + i * 58.0, 12.0, 24.0, 4.0, SHADE)
		p.img_at(Art.sheet("mice/squeak"), "run_0", -128.0 + i * 58.0, 10.0, 1.2, bow * 0.22)

func _next4(p: Pen) -> void:
	var half := w * 0.5 / p.m.x.x
	var mid := -(_floor("next4") - h * 0.56) / p.m.x.x
	var x := -half * 0.16 + sin(t * 23.0) * 1.2
	var y := mid + sin(t * 19.0) * 1.4
	for i in 9:
		var q := fposmod(t * 0.7 + i / 9.0, 1.0)
		p.img_at(Art.bits, "dust", x - 62.0 - q * 150.0 + sin(i * 3.0) * 12.0, y + 92.0 + q * 150.0 + cos(i * 5.0) * 12.0, 1.1 + q * 1.4, 0.0, Color(0.95, 0.92, 1.0, 0.6 * (1.0 - q)))
	p.push()
	p.move(x, y)
	p.turn(0.62)
	p.size(1.12, 1.12)
	p.img(_cast, "rocket_%d" % (int(t * 16.0) % 2))
	p.pop()
	_sparkle(p, x + 52.0, y - 76.0, 34.0, 3)

func _home(p: Pen) -> void:
	_who(p, "owner_proud", 128.0, 26.0, 1.0, sin(t * 2.0) * 0.012)
	_shine(p, 8.0, -84.0, 1.0)
	_table(p, 8.0, 16.0, 1.22, 5, true)
	_sparkle(p, 8.0, -88.0, 56.0, 5)
	var o := _look("focus", fat)
	_sit(p, -150.0, 20.0, 0.92, o)

func _stare(p: Pen) -> void:
	# a little closer every time you look
	var step := minf(4.0, floorf(t / 1.5))
	var inch := step + smoothstep(0.0, 0.25, fposmod(t, 1.5) if t < 7.5 else 1.0) - 1.0
	_shine(p, 92.0, -76.0, 0.85)
	_table(p, 92.0, 14.0, 1.12, 5, true)
	var o := _look("wild", fat)
	o.nod = 0.05
	o.blink = false
	_sit(p, -96.0 + maxf(0.0, inch) * 17.0, 16.0, 1.08, o)

func _end(p: Pen) -> void:
	_who(p, "owner_huh", 132.0, 20.0, 1.02, sin(t * 1.6) * 0.012)
	_table(p, -160.0, 34.0, 1.2, 0, false)
	var o := _look("smug", 2.4)
	o.sy = 1.0 + 0.02 * sin(t * 1.7)
	_sit(p, -24.0, 70.0, 1.24, o)
	var q := fposmod(t * 0.34, 1.0)
	if q < 0.5:
		p.alpha = clampf(minf(q * 10.0, (0.5 - q) * 8.0), 0.0, 1.0)
		p.word("BURP", 58.0 + q * 34.0, -118.0 - q * 50.0, 17.0, Color("b9f27c"))
		p.alpha = 1.0
	p.word("THE END", 0.0, (h - _floor("end")) / p.m.x.x - 26.0, 46.0, GOLD, true)
