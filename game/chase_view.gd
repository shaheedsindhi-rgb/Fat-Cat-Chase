extends Node2D
## Shows a chase: camera, animation, particles, words and sounds.
## Reads the rules' state and never changes it.

const Pen = preload("res://game/pen.gd")
const D = preload("res://game/data.gd")
const Chase = preload("res://game/chase.gd")
const CatArt = preload("res://game/cat_art.gd")
const MouseArt = preload("res://game/mouse_art.gd")
const Backdrop = preload("res://game/backdrop.gd")
const PaintLayer = preload("res://game/paint_layer.gd")

const TRAILS := {"paws": [0.11, "pawprint"], "hearts": [0.09, "heart"], "bubbles": [0.07, "bubble"], "leaves": [0.08, "leaf"],
	"bones": [0.1, "bone"], "embers": [0.035, "ember"], "stars": [0.05, "spark"]}
const LEAF_COLORS := [Color("e8544a"), Color("f0953a"), Color("ffcf3f"), Color("c97a2d")]
const SHARDS := {
	"pot": [Color("e8544a"), Color("b93a3c"), Color("f7c9a8")], "carton": [Color("fffdf7"), Color("3aa7dd")],
	"flowerpot": [Color("d9743f"), Color("ff7fa8"), Color("62c46d")], "gnome": [Color("e8433c"), Color("3a7fd0"), Color("fffdf7")],
	"can": [Color("3ab8a4"), Color("ffd24a")], "chimney": [Color("c25a4a"), Color("8a3a35")], "vent": [Color("8d9ab8"), Color("c3cee2")],
	"crate": [Color("d9a35c"), Color("94612d")], "barrel": [Color("e0a52e"), Color("a8e05f")], "pipe": [Color("5b8f8a"), Color("8fc4ba")],
	"cheeserock": [Color("ffd24a"), Color("e09f2c")], "dish": [Color("eef3f9"), Color("ff6a55")],
	"pan": [Color("565a72"), Color("7f86a3")], "hive": [Color("f0b53d"), Color("e0a02e"), Color("b97a1c")], "tyre": [Color("4a4560"), Color("a8e05f")],
	"mound": [Color("a9744c"), Color("7d5233")], "rock": [Color("8d7fa8"), Color("66597f")],
	"cup": [Color("ff6a55"), Color.WHITE], "vase": [Color("4aa8e8"), Color("dff3ff"), Color("ff8fb1")], "jar": [Color("cdeefa"), Color("e8743b")],
	"plant": [Color("e0763f"), Color("5cc36a")], "birdhouse": [Color("8fd3d6"), Color("ff6a55")], "jug": [Color("eafaff"), Color("ffe14d")],
	"bottle": [Color("58c08a"), Color("9be3bd")], "cactus": [Color("e0763f"), Color("5cb86a")], "radio": [Color("ff6a8a"), Color("dfe6ef")],
	"duckling": [Color("ffd84d"), Color("ff8a2e")], "boot": [Color("8a5a3a"), Color("b07a4f")], "flask": [Color("e8f4ff"), Color("b06bff")],
	"sprout": [Color("9fb0d6"), Color("c9a0ff")], "rover": [Color("eef3f9"), Color("4cc9f0")], "lamp": [Color("5a2f9c"), Color("ffd84d")],
	"ufo": [Color("c3cede"), Color("a9f0e4"), Color("8ddc6f")], "wash": [Color("ff8f7a"), Color("fff3dc")]}
const SHADE := Color(0.12, 0.055, 0.2, 0.28)


class Bit:
	var kind := ""
	var x := 0.0
	var h := 0.0
	var vx := 0.0
	var vh := 0.0
	var g := 0.0
	var life := 0.6
	var ttl := 0.6
	var size := 6.0
	var rot := 0.0
	var vr := 0.0
	var color := Color.WHITE

## Somebody on the way into the cat's mouth, or, for a boss, out of the picture.
class Meal:
	var type := ""
	var id := ""
	var x := 0.0
	var h := 0.0
	var k := 1.0
	var t := 0.0
	var boss := false
	var pilot := false

class Word:
	var text := ""
	var x := 0.0
	var h := 0.0
	var t := 0.0
	var ttl := 0.95
	var size := 20.0
	var color := Color.WHITE
	var fixed := false
	var vx := 0.0
	var up := 0.0         ## pushed up by a newer word,
	var lift := 0.0       ## this far in the end

## A treat on its way to the purse at the top of the screen.
class Coin:
	var at := Vector2.ZERO
	var v := Vector2.ZERO
	var from := Vector2.ZERO
	var t := 0.0
	var turn := 0.0


var g: Chase
var look: Dictionary = {}
var kittens := 0
var has_vacuum := false
var w := 450.0
var vh := 900.0
var ground := 590.0
var t := 0.0
var cam := 0.0
var zoom := 1.0
var focus := 117.0
var shake := 0.0
var flash := 0.0
var pain := 0.0                    ## red at the edges after a hit
var ko := 0.0                      ## how far the cat has keeled over
var fade := 0.0
var cone := 0.0
var bolt_t := 0.0
var bolt_list: Array = []
var dot: Chase.Mouse = null
var cuke_x := 0.0
var cuke_t := -1.0
var hole_x := 0.0
var hole_t := -1.0
var bits: Array[Bit] = []
var words: Array[Word] = []
var splats: Array[Vector4] = []
var pokes: Array[Vector3] = []
var poses: Dictionary = {}
var phase := 0.0
var fat := 0.0
var fat_v := 0.0
var sx := 1.0
var sy := 1.0
var sv := 0.0
var jig := Vector2.ZERO
var jig_v := Vector2.ZERO
var air := 0.0
var tilt := 0.0
var blink := 2.0
var mood := "calm"
var mood_t := 0.0
var trail_t := 0.0
var wag := 0.0
var spin := 0.0
var last_v := 0.0
var trail: Array[Vector2] = []     ## recent jump heights, so kittens can copy them
var face := CatArt.Face.new()
var ear := 0.0
var ear_v := 0.0
var meals: Array[Meal] = []
var eaten_t := -1.0                ## seconds since the last bite that counted
var eaten_skin := Color("eba09e")
var crouch := 1.0
var flop := 0.0
var flip := 0.0                    ## a somersault: 1 at the start, 0 when round
var bump_t := 9.0                  ## seconds since the cat ran into something
var bump_slip := false
var punch := 0.0                   ## the camera leans in for a moment
var finale := 0.0                  ## and longer when a boss goes down
var rise := 0.0                    ## the camera looks up after a high jump
var gy := 590.0                    ## where that puts the floor on the screen
var coins: Array[Coin] = []
var purse := Vector2(380.0, 70.0)  ## where the treats are counted
var purse_bump := 0.0
var _zoom := 1.0
var banner := ""                   ## the boss who is making an entrance
var banner_t := 0.0

var _stage: Node2D
var _back: Node2D
var _world: Node2D
var _night: ColorRect
var _front: Node2D
var _drop: Backdrop
var hour := 0.0                ## endless: how far the day has come
var _thunder := -1
var _pen := Pen.new()
var _pen2 := Pen.new()
var _pen3 := Pen.new()


func _ready() -> void:
	_stage = Node2D.new()
	add_child(_stage)
	_back = _layer(_stage, _paint_back)
	_back.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_world = _layer(_stage, _paint_world)
	_night = ColorRect.new()
	_night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_night.material = ShaderMaterial.new()
	_night.material.shader = preload("res://game/night.gdshader")
	add_child(_night)
	_front = _layer(self, _paint_front)
	visible = false

func _layer(parent: Node, painter: Callable) -> Node2D:
	var l := PaintLayer.new()
	l.painter = painter
	parent.add_child(l)
	return l

func start(game: Chase, p_look: Dictionary, helpers: Dictionary) -> void:
	g = game
	look = p_look
	kittens = mini(3, ceili(helpers.get("kitten", 0) / 3.0))
	has_vacuum = helpers.get("vacuum", 0) > 0
	bits.clear()
	words.clear()
	splats.clear()
	pokes.clear()
	poses.clear()
	trail.clear()
	bolt_list = []
	dot = null
	t = 0.0
	cam = 0.0
	zoom = 1.0
	shake = 0.0
	flash = 0.0
	pain = 0.0
	ko = 0.0
	fade = 0.0
	cone = 0.0
	cuke_t = -1.0
	hole_t = -1.0
	fat = g.cat.fat
	fat_v = 0.0
	sx = 1.0
	sy = 1.0
	sv = 0.0
	jig = Vector2.ZERO
	jig_v = Vector2.ZERO
	mood_t = 0.0
	last_v = 0.0
	face = CatArt.Face.new()
	ear = 0.0
	ear_v = 0.0
	meals.clear()
	eaten_t = -1.0
	crouch = 1.0
	flop = 0.0
	flip = 0.0
	bump_t = 9.0
	punch = 0.0
	finale = 0.0
	rise = 0.0
	gy = ground
	_zoom = 1.0
	coins.clear()
	purse_bump = 0.0
	banner = ""
	var keep: Array = ["cat/" + String(look.fur)]
	for e in g.roster:
		if not keep.has("mice/" + String(e.type)):
			keep.append("mice/" + String(e.type))
	if g.endless:
		# anyone may turn up, so have them all ready; bosses come later
		for id: String in D.DEX:
			if not D.is_boss(id):
				keep.append("mice/" + id)
	if keep.has("mice/king") or g.endless:
		keep.append("mice/guard")
	if keep.has("mice/shadow") or g.endless:
		keep.append("mice/decoy")
	Art.keep_only(keep)
	for n: String in keep:
		Art.sheet(n)
	_set_world(g.world)
	visible = true

func stop() -> void:
	visible = false
	g = null

func _set_world(i: int) -> void:
	_drop = Backdrop.new(D.WORLDS[i].id)
	hour = 0.0
	if g.endless:
		_drop.shift = g.wave_no * 517.0
		_glide(0.0)
	else:
		# every level starts somewhere else along the way, at an hour of its own
		_drop.shift = (int(g.level.i) % D.PER) * 733.0
		_drop.light(g.level.get("mood", ""))
	_world.modulate = _drop.cast

## Endless: the light changes while the waves go by.
func _glide(dt: float) -> void:
	var list: Array = Backdrop.HOURS[_drop.id]
	var to := (g.wave_no % 10) / 9.0 * (list.size() - 1)
	if dt > 0.0 and absf(to - hour) < 0.002:
		return
	hour = move_toward(hour, to, dt * 0.09) if dt > 0.0 else to
	var i := mini(int(hour), list.size() - 2)
	_drop.light(list[i], list[i + 1], hour - i)
	_world.modulate = _drop.cast

func fit(size: Vector2) -> void:
	w = size.x
	vh = size.y
	ground = vh * 0.655
	gy = ground + rise * zoom
	_night.size = size
	if g != null:
		g.view = clampf((w - _focus()) / 0.84 - 60.0, 300.0, 420.0)

func _focus() -> float:
	return clampf(w * 0.26, 112.0, 175.0)


# ---------------- little helpers for effects ----------------

func bit(kind: String, x: float, h: float, life: float, size: float, color := Color.WHITE, vx := 0.0, vup := 0.0, grav := 0.0, vr := 0.0) -> void:
	if bits.size() > 180:
		bits.pop_front()
	var b := Bit.new()
	b.kind = kind
	b.x = x
	b.h = h
	b.vx = vx
	b.vh = vup
	b.g = grav
	b.life = life
	b.ttl = life
	b.size = size
	b.rot = randf() * TAU
	b.vr = vr
	b.color = color
	bits.append(b)

func dust(x: float, h: float, n: int, vx := 0.0, size := 6.0, spread := 90.0, color := Color(1.0, 0.98, 0.92, 0.75)) -> void:
	for i in n:
		bit("dust", x + randf_range(-13.0, 13.0), h + randf() * 7.0, randf_range(0.35, 0.7), size * randf_range(0.7, 1.5), color, vx + randf_range(-0.5, 0.5) * spread, randf_range(20.0, 90.0), 40.0)

func burst(kind: String, x: float, h: float, n: int, speed: float, size: float, colors: Array, grav := 620.0, life := 0.7, vx := 0.0) -> void:
	for i in n:
		var a := randf() * TAU
		var v := speed * randf_range(0.45, 1.2)
		bit(kind, x, h, life * randf_range(0.7, 1.2), size * randf_range(0.7, 1.3), colors[i % colors.size()], cos(a) * v + vx, sin(a) * v + 90.0, grav, randf_range(-7.0, 7.0))

func say(text: String, x: float, h: float, size: float, color := Color.WHITE, ttl := 0.95) -> void:
	if words.size() > 6:
		words.pop_front()
	# whoever is in the way moves up, and whoever is in the way of that one too
	var near: Array[Word] = []
	for w_ in words:
		if not w_.fixed and w_.t < w_.ttl - 0.12 and absf(w_.x - x) < 140.0:
			near.append(w_)
	near.sort_custom(func(a_: Word, b_: Word) -> bool: return a_.h + a_.lift < b_.h + b_.lift)
	var top := h
	var tall := size
	for w_ in near:
		var room := (tall + w_.size) * 0.5 + 9.0
		var at := w_.h + w_.lift
		if at > top - room and at < top + room:
			w_.lift = top + room - w_.h
			top += room
			tall = w_.size
	var o := Word.new()
	o.text = text
	o.x = x
	o.h = h
	o.size = size
	o.color = color
	o.ttl = ttl
	words.append(o)

## A big word in the middle of the screen.
func shout(text: String, size: float, color := Color.WHITE, ttl := 0.95) -> void:
	# two at a time is plenty
	var on := 0
	for i in range(words.size() - 1, -1, -1):
		if words[i].fixed and words[i].t < words[i].ttl - 0.12:
			on += 1
			if on > 1:
				words[i].ttl = words[i].t + 0.12
	say(text, 0.0, 0.0, size, color, ttl)
	words[words.size() - 1].fixed = true

func jolt(n: float) -> void:
	if Save.settings.shake:
		shake = maxf(shake, n)

func feel(m: String, time: float) -> void:
	mood = m
	mood_t = time

func poke(pos: Vector2) -> void:
	pokes.append(Vector3(pos.x, pos.y, 0.0))


# ---------------- turn what happened into pictures and sounds ----------------

func on(e: Dictionary) -> void:
	var c := g.cat
	var nose := c.x + g.front()
	const GOLD := Color("ffd84d")
	const PINK := Color("ff9db0")
	match e.type:
		"tap":
			Sound.play("tap", 0.9 + 0.7 * clampf(c.v / 520.0, 0.0, 1.0))
			jig_v.y += 14.0 * (0.3 + fat)
			sv += 0.5 if e.has("soft") else 0.28
			if e.has("soft"):
				dust(c.x - 34.0, 2.0, 1, -80.0)
			elif c.ground and randf() < 0.55:
				dust(c.x - 40.0, 0.0, 1, -c.ve * 0.25, 5.0)
		"go":
			Sound.play("go")
			shout("GO!", 52.0, GOLD, 0.7)
			dust(c.x - 30.0, 0.0, 9, -170.0, 9.0)
			sv -= 2.4
		"jump":
			Sound.play("jump2" if e.second else "jump")
			sv += 3.4
			dust(c.x, c.h, 7 if e.second else 5, -60.0)
			if e.second:
				flip = 1.0
				bit("ring", c.x + 6.0, c.h + 4.0, 0.3, 58.0, Color(1.0, 1.0, 1.0, 0.8))
		"slam":
			Sound.play("slam")
			sv += 2.0
		"land":
			sv -= 3.0 + 2.0 * fat
			jig_v.y -= 90.0 + 120.0 * fat
			Sound.play("thud" if e.strong else "land")
			dust(c.x, 0.0, 14 if e.strong else 5, 0.0, 9.0 if e.strong else 6.0, 330.0 if e.strong else 130.0)
			if e.strong:
				jolt(5.0 + 5.0 * minf(1.0, fat))
				bit("ring", c.x + 20.0, 3.0, 0.4, 90.0 + 110.0 * minf(1.2, fat), Color(1.0, 0.98, 0.92, 0.8))
				Save.buzz(18)
		"spawn":
			if not e.m.decoy:
				Sound.play("spawn", randf_range(0.9, 1.15))
				dust(e.m.x, 0.0, 6)
		"wave":
			if e.boss:
				Sound.play("boss")
				Sound.music("boss")
				jolt(6.0)
				for m in g.mice:
					if m.boss and not m.dead:
						banner = m.type
						banner_t = 0.0
			elif g.endless:
				Sound.music(D.WORLDS[g.world].id)
			if g.endless and int(e.n) % 10 == 5:
				Art.fetch_early("mice/" + String(Chase.FEAST_BOSSES[(int(e.n) / 10) % 5]))
		"trip":
			Sound.play("trip")
			dust(e.m.x, 0.0, 4)
		"sprint":
			Sound.play("sprint")
			dust(e.m.x - 16.0, 0.0, 5, -90.0)
		"drop": Sound.play("drop")
		"stomp":
			Sound.play("stomp")
			jolt(4.0 if e.has("soft") else 7.0)
			dust(e.m.x, 0.0, 9, 0.0, 8.0, 240.0)
		"hop":
			Sound.play("hop")
			dust(e.m.x, 0.0, 3)
		"dive", "rise":
			Sound.play(e.type)
			burst("shard", e.m.x, 4.0, 7 if e.type == "dive" else 12, 160.0, 6.0, [Color("8a5a3a"), Color("a9744c"), Color("64402a")])
		"throw": Sound.play("throw")
		"vanish":
			Sound.play("vanish")
			for x: float in [e.from, e.m.x]:
				for i in 9:
					bit("smoke", x + randf_range(-15.0, 15.0), 14.0 + randf() * 30.0 * e.m.scale, randf_range(0.5, 0.8), randf_range(10.0, 19.0), Color("5a5480"), randf_range(-30.0, 30.0), randf_range(20.0, 60.0))
			say("POOF", e.from, 60.0, 17.0, Color("cfc7ff"), 0.6)
		"fade": Sound.play("fade")
		"roll": Sound.play("roll")
		"summon":
			Sound.play("summon")
			say("GUARDS!", e.m.x - 20.0, 170.0, 20.0, PINK)
		"rocket":
			Sound.play("rocket")
			dust(e.m.x - 30.0, 60.0, 6, 0.0, 6.0, 90.0, Color(0.9, 0.93, 0.96, 0.8))
		"laser":
			Sound.play("beam")
			jolt(4.0)
		"hover": Sound.play("hover")
		"break":
			Sound.play("break")
			jolt(12.0)
			burst("shard", e.m.x, 50.0, 26, 330.0, 9.0, [Color("c3cede"), Color("8b9bb3"), Color("ff6a55"), Color("ffd24a")], 620.0, 1.0)
			burst("star", e.m.x, 50.0, 8, 240.0, 7.0, [GOLD])
			say("EJECT!", e.m.x, 130.0, 26.0, GOLD)
			Save.buzz(90)
		"bonk":
			Sound.play({"trap": "snaptrap", "slip": "slip"}.get(e.kind, "bonk"))
			if e.kind == "trap":
				Sound.play("bonk")
			Save.buzz(45)
			jolt(9.0)
			sv -= 3.0
			feel("dizzy", 0.65)
			bump_t = 0.0
			bump_slip = e.kind == "slip"
			ear_v -= 9.0
			burst("star", nose - 10.0, c.h + 50.0, 6, 180.0, 7.0, [GOLD])
			dust(c.x, 0.0, 7)
			say({"trap": "SNAP!", "slip": "WHOOPS"}.get(e.kind, "BONK!"), c.x + 30.0, 118.0, 24.0, Color("ff8f7a"))
			pain = 0.45
			if e.what != null and e.what.type == "high":
				e.what.fly = t                    # starts it swinging
			elif e.what != null and e.what.state == "knocked":
				e.what.vx = c.ve * 0.5 + 120.0
				e.what.fly = 260.0
				e.what.tumbling = true
		"goo", "cheesed":
			var cheese: bool = e.type == "cheesed"
			Sound.play("splat" if cheese else "goo")
			Save.buzz(30)
			sv -= 1.5
			say("STUCK!", c.x + 20.0, 112.0, 20.0, GOLD if cheese else Color("c4f06a"))
			if cheese:
				burst("blob", nose, 40.0, 9, 170.0, 7.0, [Color("ffd24a"), Color("eda92c")])
				for i in 4:
					splats.append(Vector4(randf_range(0.16, 0.84), randf_range(0.12, 0.5), randf_range(26.0, 56.0), 0.0))
			else:
				burst("blob", c.x + 20.0, 6.0, 8, 150.0, 7.0, [Color("a8e05f"), Color("79b63c")])
		"smash":
			Sound.play("smash")
			var own: bool = not e.has("by")
			if own:
				jolt(5.0)
				say("+" + D.fmt(e.got), e.p.x, maxf(90.0, e.p.h + 20.0), 17.0, GOLD)
			if e.p.kind == "bat":
				# nobody hurts a bat: it is gone in a puff
				burst("smoke", e.p.x, e.p.h + e.p.tall * 0.5, 9, 120.0, 13.0, [Color("7a62b8"), Color("5b4690")], -40.0, 0.6, c.ve * 0.4 if own else 0.0)
			else:
				burst("shard", e.p.x, e.p.h + e.p.tall * 0.5, 11, 260.0, 8.0, SHARDS.get(e.p.kind, [Color.WHITE]), 620.0, 0.7, c.ve * 0.5 if own else 0.0)
		"treat":
			Sound.play_treat()
			bit("spark", e.p.x, e.p.h, 0.3, 10.0, Color.WHITE, 0.0, 50.0)
		"catnip":
			Sound.play("catnip")
			say("CATNIP!", c.x + 30.0, 124.0, 21.0, Color("b9f27c"))
			burst("leaf", c.x + 30.0, 60.0, 8, 150.0, 9.0, [Color("5cc36a"), Color("8fdc85")], 120.0, 1.0)
		"milk":
			Sound.play("milk")
			say("+1 HEART", c.x + 30.0, 124.0, 21.0, PINK)
			burst("heart", c.x + 30.0, 60.0, 6, 90.0, 8.0, [Color("ff4d63")], -60.0, 1.0)
		"double":
			Sound.play("star3")
			shout("DOUBLE POINTS!", 30.0, GOLD, 1.1)
			burst("spark", c.x + 30.0, 60.0, 12, 220.0, 8.0, [GOLD, Color.WHITE], 0.0, 0.6)
			Save.buzz(25)
		"combo":
			if e.to < e.from and e.from >= 3:
				Sound.play("nope")
		"charged", "caughtfish": Sound.play("charged")
		"notoy": Sound.play("notoy")
		"toy":
			if e.id != "cone" and e.id != "zap":
				Sound.play(e.id)
		"tangle":
			Sound.play("tangle")
			say("TANGLED", e.m.x, 74.0 * e.m.scale, 18.0, Color("ffb3c6"))
		"fishhit":
			Sound.play("hurt")
			burst("star", e.m.x, e.m.h + 24.0, 4, 150.0, 7.0, [GOLD])
		"splat":
			Sound.play("splat")
			burst("blob", e.x, e.h + 8.0, 16, 260.0, 9.0, [Color("c77f3d"), Color("9c5b24"), Color("e0a05c")])
			bit("ring", e.x, e.h + 3.0, 0.35, e.r, Color("e0a05ce6"))
		"baitdown": dust(e.o.x, 0.0, 4)
		"nibble":
			Sound.play("tangle")
			say("OOH, CHEESE", e.m.x, 74.0 * e.m.scale, 17.0, GOLD)
		"laserpointer":
			dot = e.m
			say("HUH?", e.m.x, 78.0 * e.m.scale + e.m.h, 19.0, PINK)
		"cone":
			Sound.play("cone")
			cone = 0.4
			for m: Chase.Mouse in e.list:
				burst("flake", m.x, m.h + 20.0, 8, 150.0, 6.0, [Color.WHITE, Color("8fe3ff"), Color("c9f3ff")])
			say("BRRR!", e.list[0].x, 90.0, 22.0, Color("8fe3ff"))
		"zap":
			Sound.play("zap")
			jolt(8.0)
			flash = 0.16
			bolt_t = 0.32
			bolt_list = e.list
			for m: Chase.Mouse in e.list:
				burst("spark", m.x, m.h + 20.0, 7, 220.0, 8.0, [Color("ffe14d")], 0.0, 0.4)
			Save.buzz(35)
		"cuke":
			feel("scared", 1.4)
			jolt(5.0)
			dust(c.x - 40.0, 0.0, 10, -220.0, 9.0)
			cuke_x = c.x - 70.0
			cuke_t = 0.0
			say("NOPE!", c.x + 20.0, 136.0, 27.0, Color("8fdc85"))
		"shaken": say("SHAKEN", e.m.x, 66.0 * e.m.scale, 16.0, Color("ffe9c0"), 0.7)
		"pop":
			Sound.play("pop")
			burst("shard", e.m.x, e.m.h + 90.0, 9, 210.0, 6.0, [Color("ff5c6c"), Color("d53a50")])
			say("POP!", e.m.x, e.m.h + 90.0, 22.0, Color("ff8f9a"))
		"puff":
			Sound.play("puff")
			for i in 12:
				bit("smoke", e.m.x + randf_range(-20.0, 20.0), 16.0 + randf() * 60.0, 0.5, 13.0, Color("8d86ab"), randf_range(-45.0, 45.0), 30.0)
			say("FAKE!", e.m.x, 116.0, 22.0, Color("cfc7ff"))
		"groundhit":
			Sound.play("groundhit")
			var colors: Dictionary = {"blob": [Color("ffd24a"), Color("eda92c")], "clod": [Color("8a5a3a"), Color("64402a")], "rocket": [Color("ffb02e"), Color("ff5f4c")], "wheel": [Color("ffd24a"), Color("f2b531")], "rock": [Color("8d7fa8"), Color("ff9a2e"), Color("66597f")],
				"roller": [Color("ffb84a"), Color("ff6a55"), Color("fff3dc")]}
			burst("blob", e.z.x, maxf(4.0, e.z.h), 6, 160.0, 6.0, colors.get(e.z.kind, [Color("e6e0d0")]))
			if e.z.kind in ["rocket", "rock"]:
				jolt(5.0 if e.z.kind == "rocket" else 9.0)
				dust(e.z.x, 4.0, 8, 0.0, 10.0)
				if e.z.kind == "rock":
					Sound.play("stomp")
					bit("ring", e.z.x, 3.0, 0.35, 120.0, Color(1.0, 0.9, 0.7, 0.8))
		"stompguard":
			Sound.play("hurt")
			say("+" + D.fmt(e.got), e.z.x, 74.0, 18.0, GOLD)
			dust(e.z.x, 6.0, 7)
			burst("star", e.z.x, 20.0, 4, 150.0, 7.0, [GOLD])
		"hurt":
			var m: Chase.Mouse = e.m
			Sound.play("bite" if e.by == "bite" else "hurt")
			if e.by == "bite":
				Sound.play("hurt")
				jolt(7.0 if m.boss else 4.0)
				Save.buzz(16)
				dust(m.x, 0.0, 6)
			if m.type == "tin":
				burst("shard", m.x, m.h + 28.0, 9, 220.0, 7.0, [Color("cdd7e3"), Color("2f8fd0"), Color("ffd24a")])
			else:
				burst("star", m.x, m.h + 28.0 * m.scale, 6, 220.0, 7.0, [GOLD])
			say("CHOMP!" if m.boss else "CLANK!", m.x, 74.0 * m.scale + m.h, 25.0 if m.boss else 20.0)
		"catch": _on_catch(e, c, GOLD)
		"escape":
			Sound.play("escape")
			if e.m.type != "gold":
				feel("sad", 1.3)
				Save.buzz(60)
				pain = 0.6
			shout("GOLDIE GOT AWAY" if e.m.type == "gold" else "IT GOT AWAY", 25.0, Color("ffb3a6"), 1.2)
			hole_x = e.m.hole
			hole_t = 0.0
		"bounce":
			Sound.play("spring")
			Save.buzz(22)
			sv += 5.0
			jig_v.y += 120.0
			flip = 1.0
			bit("ring", e.p.x, 20.0, 0.35, 80.0, Color(1.0, 1.0, 1.0, 0.9))
			dust(e.p.x, 6.0, 8, 0.0, 8.0, 200.0)
			if e.p.skin == "kitchen":
				say("DING!", e.p.x + 20.0, 96.0, 20.0, GOLD, 0.7)
				for i in 2:
					bit("toast", e.p.x - 11.0 + i * 22.0, 34.0, 1.3, 11.0, Color.WHITE, c.ve * (0.35 + 0.4 * i), 560.0 + 90.0 * i, 1150.0, randf_range(-6.0, 6.0))
			else:
				say(["BOING!", "WHEEE!", "UP!"][randi() % 3], e.p.x + 20.0, 96.0, 20.0, Color("8fe3ff"), 0.7)
		"knock":
			var o: Chase.Thing = e.p
			Sound.play("clink", randf_range(0.85, 1.25))
			o.vx = c.ve * randf_range(0.5, 0.95) + randf_range(20.0, 90.0)
			o.fly = randf_range(120.0, 230.0)
			o.tumbling = true
			if e.p.shelf.gone == 1:
				say(["OOPS", "MY BAD", "WHOOPS", "GRAVITY!", "NOT ME"][randi() % 5], o.x + 20.0, o.h + 70.0, 17.0, Color("ffe9c0"), 0.75)
		"sweep":
			Sound.play("star2")
			shout("CLEAN SWEEP! +" + D.comma(e.got), 27.0, GOLD, 1.1)
		"close":
			Sound.play("whoosh", 1.25)
			say("CLOSE! +" + D.comma(e.got), c.x + 10.0, c.h + 96.0, 17.0, Color("8fe3ff"), 0.75)
		"smooth":
			Sound.play("star1")
			shout("%d IN A ROW! +%s" % [e.n, D.comma(e.got)], 25.0, Color("8fe3ff"), 0.95)
		"fall":
			var wet: bool = e.p.skin in ["garden", "sewer"]
			Sound.play("splash" if wet else "slip")
			var colors := {"garden": [Color("8fd8ff"), Color("d8f4ff")], "sewer": [Color("a8e05f"), Color("79b63c")]}
			if wet:
				burst("blob", c.x + 10.0, 6.0, 18, 300.0, 8.0, colors[e.p.skin], 760.0, 0.8)
			else:
				dust(c.x, 0.0, 10, 0.0, 9.0, 220.0)
		"shield":
			Sound.play("bubble")
			say("BUBBLE!", c.x + 30.0, 124.0, 21.0, Color("a9f0ff"))
			burst("bubble", c.x + 20.0, 50.0, 7, 90.0, 9.0, [Color("e9fbff")], -50.0, 0.8)
		"shieldpop":
			Sound.play("pop")
			Save.buzz(20)
			jolt(4.0)
			say("POP! SAFE", c.x + 30.0, 118.0, 21.0, Color("a9f0ff"))
			burst("bubble", c.x + 10.0, c.h + 44.0, 12, 210.0, 9.0, [Color("e9fbff")], 0.0, 0.6)
			bit("ring", c.x + 6.0, c.h + 40.0, 0.3, 90.0, Color("e9fbff"))
		"rockfall": Sound.play("rockfall")
		"rolling": Sound.play("roll", 1.3, -6.0)
		"zoomies":
			Sound.play("zoomies")
			shout("ZOOMIES!", 44.0, Color("ffe14d"), 1.1)
			jolt(6.0)
			dust(c.x - 30.0, 0.0, 12, -240.0, 10.0)
			burst("spark", c.x, 40.0, 12, 260.0, 9.0, [Color("ffe14d"), Color.WHITE], 0.0)
			Save.buzz(30)
		"won":
			Sound.play("won")
			feel("happy", 9.0)
			var boss: bool = not g.endless and g.level.boss
			shout("WORLD CLEARED!" if boss else "LEVEL CLEARED!", 32.0, GOLD, 2.0)
			for i in 46:
				bit("confetti", c.x + randf_range(-105.0, 315.0), randf_range(330.0, 510.0), 2.0, 6.0, [Color("ff5f4c"), GOLD, Color("38c6c0"), PINK, Color.WHITE][i % 5], c.ve * 0.5 + randf_range(-60.0, 60.0), randf_range(-130.0, -40.0), 60.0, randf_range(-6.0, 6.0))
		"lost":
			Sound.play("lost")
			feel("dizzy" if e.why == "hurt" else "sad", 9.0)
			shout("THE BOSS ESCAPED" if e.why == "boss" else "OUT OF HEARTS", 30.0, Color("ffb3a6"), 2.0)
			if e.why == "hurt":
				jolt(12.0)
				Save.buzz(120)
		"world":
			fade = 1.0
			shout(String(D.WORLDS[e.w].name).to_upper(), 31.0, Color.WHITE, 1.7)
			# the last boss is done for a long while: let go of its pictures
			for i in Chase.FEAST_BOSSES.size():
				if i != e.w:
					Art.drop("mice/" + String(Chase.FEAST_BOSSES[i]))
		"snack":
			Sound.play("snack")
			if e.id == "idol":
				Art.sheet("mice/gold")

func _on_catch(e: Dictionary, c: Chase.Cat, gold: Color) -> void:
	var m: Chase.Mouse = e.m
	Sound.play("bosscatch" if m.boss else "catch%d" % clampi(e.streak, 1, 8))
	Save.buzz(120 if m.boss else 22)
	jolt(16.0 if m.boss else 5.0)
	sv -= 2.6
	jig_v.y -= 130.0
	fat_v += 0.3 + m.fat * 1.5
	punch = 1.0
	_swallow(m)
	burst("spark" if m.type == "gold" else "star", m.x, m.h + 24.0, 22 if m.boss else 7, 360.0 if m.boss else 210.0, 7.0, [gold, Color.WHITE, Color("ff9db0")])
	for i in (16 if m.boss else (12 if m.type == "gold" else 5)):
		var o := Coin.new()
		o.at = Vector2(_sx(m.x), gy - (m.h + 24.0) * zoom)
		o.v = Vector2(randf_range(-40.0, 190.0), randf_range(-430.0, -190.0))
		o.t = -0.02 * i
		coins.append(o)
	dust(m.x, 4.0, 8)
	# what happened to it before doesn't matter any more
	for w_ in words:
		if not w_.fixed and absf(w_.x - m.x) < 130.0:
			w_.ttl = minf(w_.ttl, w_.t + 0.1)
	say("+" + D.comma(e.points), m.x - 10.0, m.h + 78.0, 36.0 if m.boss else 25.0, gold, 0.95)
	words[words.size() - 1].vx = c.ve * 0.72
	if m.boss:
		finale = 1.0
		shout("BOSS DOWN!", 40.0, Color("ff9db0"), 1.5)
		flash = 0.22
	elif e.air:
		shout("AIR POUNCE!", 30.0, Color("8fe3ff"), 0.85)
	elif e.quick:
		shout("QUICK!", 30.0, Color("b9f27c"), 0.85)
	else:
		shout(["CHOMP!", "GULP!", "GOTCHA!", "NOM!"][randi() % 4], 25.0, Color.WHITE, 0.85)


## In it goes: the mouse flies to the mouth, the cheeks fill, down it slides.
## A boss is too big a bite and leaves the picture through the sky.
func _swallow(m: Chase.Mouse) -> void:
	var o := Meal.new()
	o.type = m.type
	o.x = m.x
	o.h = m.h
	o.boss = m.boss
	o.pilot = m.pilot
	var baked := float(D.MICE[m.type].scale) if m.boss and not m.pilot else 1.0
	o.k = m.scale / baked
	if m.pilot:
		o.id = "pilotheld"
	elif m.type == "tin":
		o.id = "held1"
	elif m.type == "boo":
		o.id = "run_0"
	else:
		o.id = "held"
	meals.append(o)
	if not m.boss:
		eaten_t = 0.0
		eaten_skin = Color(Art.sheet("mice/" + m.type).info.get("skin", "eba09e"))

const GULP_AT := 0.6               ## when it goes down, in seconds after the bite
const GULP_FOR := 0.4

func _digest(dt: float) -> void:
	if eaten_t >= 0.0:
		var before := eaten_t
		eaten_t += dt
		if before < GULP_AT and eaten_t >= GULP_AT:
			sv += 1.3
			Sound.play("gulp", randf_range(0.92, 1.1))
		elif before < GULP_AT + GULP_FOR * 0.8 and eaten_t >= GULP_AT + GULP_FOR * 0.8:
			# it lands in the belly
			sv -= 1.5 + fat
			jig_v.y += 70.0 + 60.0 * fat
			fat_v += 0.5
			if randf() < 0.16 and g.phase == "run":
				Sound.play("burp", randf_range(0.9, 1.15) - 0.12 * minf(1.5, fat))
				feel("happy", 0.6)
				var at := g.cat.x + 74.0 + 14.0 * minf(1.0, fat)
				say("BURP", at + 14.0, g.cat.h + 66.0, 15.0, Color("d6ff9a"), 0.8)
				dust(at, g.cat.h + 44.0, 4, g.cat.ve + 60.0, 5.0, 40.0, Color(0.84, 1.0, 0.6, 0.7))
		elif eaten_t > GULP_AT + GULP_FOR:
			eaten_t = -1.0
	for i in range(meals.size() - 1, -1, -1):
		var o := meals[i]
		o.t += dt
		if o.boss:
			if o.t > 1.25:
				bit("spark", o.x + 330.0 * 1.25, 640.0, 0.5, 26.0, Color("fffbe0"))
				meals.remove_at(i)
		elif o.t > 0.13:
			meals.remove_at(i)

# ---------------- movement of everything that is only for show ----------------

func update(dt: float, moving: bool) -> void:
	if g == null:
		return
	var c := g.cat
	t += dt
	if fade > 0.0:
		if fade < 0.55 and _drop.id != D.WORLDS[g.world].id:
			_set_world(g.world)
		fade = maxf(0.0, fade - dt * 1.2)
	if g.endless:
		_glide(dt)
	elif _drop.weather == "storm":
		var f := _drop.bolt(t)
		_world.modulate = _drop.cast * (1.0 + 0.3 * f)
		var n := floori(t / Backdrop.BOLT_EVERY)
		if n != _thunder and _thunder >= 0:
			Sound.play("rockfall", 0.6, -7.0)
		_thunder = n
	var run := clampf((c.ve - 50.0) / 270.0, 0.0, 1.0)
	if moving and c.ve > 12.0:
		# a paw on the floor moves back exactly as fast as the floor does
		phase += clampf(CatArt.down_of(run) * c.ve / (2.0 * CatArt.reach_of(run, fat)), 0.4, 4.6) * dt
	wag += lerpf(2.4, 13.0, run) * dt
	spin += (2.75 + 4.25 * run) * dt

	# springs: belly, squash, and the way a meal makes the cat swell
	var acc := clampf((c.ve - last_v) / maxf(dt, 0.004), -2600.0, 2600.0)
	last_v = c.ve
	var soft := 0.35 + minf(1.4, fat)
	jig_v.x += (-jig.x * 190.0 - jig_v.x * 9.0 - acc * 0.05 * soft) * dt
	jig_v.y += (-jig.y * 230.0 - jig_v.y * 8.0 + sin(phase * TAU + 0.6) * 520.0 * run * soft * (1.0 if c.ground else 0.0)) * dt
	jig += jig_v * dt
	jig = jig.clamp(Vector2(-9.0, -8.0) * soft, Vector2(9.0, 9.0) * soft)
	sv += ((1.0 - sy) * 260.0 - sv * 15.0) * dt
	sy = clampf(sy + sv * dt, 0.72, 1.24)
	sx = 1.0 / sqrt(sy)
	fat_v += ((c.fat - fat) * 90.0 - fat_v * 9.0) * dt
	fat = clampf(fat + fat_v * dt, 0.0, 2.6)
	air = _to(air, 0.0 if c.ground else 1.0, 18.0, dt)
	if c.ground and air < 0.02:
		air = 0.0
	tilt = _to(tilt, 0.0 if c.ground else clampf(-c.vh / 1900.0, -0.32, 0.3), 12.0, dt)
	blink -= dt
	if blink < -0.15:
		blink = randf_range(1.6, 4.6)
	bump_t += dt
	punch = maxf(0.0, punch - dt * 4.0)
	flip = maxf(0.0, flip - dt / 0.44) if not c.ground else 0.0
	crouch = _to(crouch, 1.0 if g.phase == "ready" else 0.0, 14.0, dt)
	flop = _to(flop, 1.0 if c.slam else 0.0, 22.0 if c.slam else 14.0, dt)
	# ears lag behind whatever the rest of the cat does
	var ear_to := 0.42 * run + 0.13 * run * sin(TAU * phase) + clampf(c.vh / 1700.0, -0.4, 0.35) * air
	ear_v += ((ear_to - ear) * 320.0 - ear_v * 17.0 + clampf(acc, -1500.0, 1500.0) * 0.004) * dt
	ear = clampf(ear + ear_v * dt, -0.6, 0.95)
	_digest(dt)
	mood_t -= dt
	trail.append(Vector2(t, c.h))
	while trail.size() > 90:
		trail.pop_front()

	# camera
	var m := g.target()
	var gap := g.gap_to(m) if m != null else 300.0
	var want := 0.9 if c.ve > 420.0 else 1.0
	if m != null:
		want = clampf(w * 0.97 / (_focus() + g.front() + maxf(120.0, gap) + 62.0 * m.scale), 0.78, 1.1)
	# the faster it goes, the further ahead you see
	want = minf(want, lerpf(1.1, 0.8, clampf((c.ve - 190.0) / 260.0, 0.0, 1.0)))
	if g.phase == "ready":
		want = 1.12
	_zoom = _to(_zoom, want, 2.6, dt)
	finale = maxf(0.0, finale - dt / 1.5)
	zoom = _zoom * (1.0 + 0.045 * punch * punch + 0.14 * smoothstep(0.0, 0.5, finale))
	rise = _to(rise, clampf((c.h - 92.0) * 0.62, 0.0, 210.0), 6.0, dt)
	gy = ground + rise * zoom
	_make_face(m, gap, dt)
	focus = _to(focus, _focus() * (1.0 - 0.16 * run), 2.0, dt)
	cam = c.x
	shake = maxf(0.0, shake - dt * 34.0)
	flash = maxf(0.0, flash - dt)
	pain = maxf(0.0, pain - dt)
	ko = move_toward(ko, 1.0, dt * 2.9) if g.phase == "lost" and g.lost_by == "hurt" and c.ground else ko
	cone = maxf(0.0, cone - dt)
	bolt_t = maxf(0.0, bolt_t - dt)
	if dot != null and (dot.dead or dot.daze <= 0.0):
		dot = null
	if cuke_t >= 0.0:
		cuke_t = cuke_t + dt if cuke_t < 1.6 else -1.0
	if hole_t >= 0.0:
		hole_t = hole_t + dt if hole_t < 3.0 else -1.0
	for p in g.props:
		if p.shelf != null and p.tumbling:
			# down it goes, and in a thousand pieces
			p.fly -= 1150.0 * dt
			p.off += p.fly * dt
			p.slide += p.vx * dt
			p.turn += (5.0 + p.id % 5) * dt
			if p.h + p.off < 8.0:
				p.tumbling = false
				p.state = "broken"
				Sound.play("crash", randf_range(0.85, 1.2))
				burst("shard", p.x + p.slide, 8.0, 7, 210.0, 6.0, SHARDS.get(p.kind, [Color.WHITE]), 700.0, 0.6, p.vx * 0.5)
			continue
		if p.tumbling:
			p.fly -= 900.0 * dt
			p.off = maxf(0.0, p.off + p.fly * dt)
			p.slide += p.vx * dt * (1.0 if p.off > 0.0 else 0.2)
			if p.off > 0.0:
				p.turn += 7.0 * dt

	_leave_trail(c, dt, moving)
	if moving and c.ground and run > 0.4 and randf() < dt * 13.0:
		dust(c.x - 34.0, 0.0, 1, -c.ve * 0.1, 4.6)
	if g.zooming() and moving and randf() < dt * 40.0:
		bit("spark", c.x - 40.0 + randf() * 70.0, c.h + randf() * 80.0, 0.4, 8.0, Color("ffe14d") if randf() < 0.5 else Color.WHITE, -40.0)
	for i in range(bits.size() - 1, -1, -1):
		var b := bits[i]
		b.life -= dt
		if b.life <= 0.0:
			bits.remove_at(i)
			continue
		b.vh -= b.g * dt
		b.x += b.vx * dt
		b.h += b.vh * dt
		b.rot += b.vr * dt
		if b.h < 0.0 and b.g > 200.0:
			b.h = 0.0
			b.vh *= -0.35
			b.vx *= 0.6
	purse_bump = maxf(0.0, purse_bump - dt * 5.0)
	if banner != "":
		banner_t += dt
		if banner_t > 2.1:
			banner = ""
	if g.combo >= 8 and moving and c.ve > 160.0 and randf() < dt * (9.0 + g.combo):
		# too hot to stop
		bit("ember", c.x - 30.0 + randf() * 50.0, c.h + 14.0 + randf() * 50.0, 0.6, 6.5, Color("ff9a2e"), c.ve * 0.3, 70.0)
	for i in range(coins.size() - 1, -1, -1):
		var o := coins[i]
		o.t += dt
		if o.t < 0.0:
			continue
		o.turn += dt * 7.0
		if o.t < 0.3:
			o.v.y += 1100.0 * dt
			o.at += o.v * dt
			o.from = o.at
		else:
			var q := (o.t - 0.3) / 0.36
			o.at = o.from.lerp(purse, q * q)
			if q >= 1.0:
				purse_bump = 1.0
				coins.remove_at(i)
	for i in range(words.size() - 1, -1, -1):
		words[i].t += dt
		words[i].x += words[i].vx * dt
		words[i].up = _to(words[i].up, words[i].lift, 20.0, dt)
		if words[i].t >= words[i].ttl:
			words.remove_at(i)
	for i in range(splats.size() - 1, -1, -1):
		splats[i].w += dt
		if splats[i].w > 1.7:
			splats.remove_at(i)
	for i in range(pokes.size() - 1, -1, -1):
		pokes[i].z += dt
		if pokes[i].z > 0.4:
			pokes.remove_at(i)
	_pose_mice(dt, moving)
	Sound.hurry(g.zooming())
	_place()

## What the cat thinks of it all, and where it looks.
func _make_face(m: Chase.Mouse, gap: float, dt: float) -> void:
	var c := g.cat
	var want := "calm"
	if ko > 0.01 or c.stun > 0.02:
		want = "dizzy"
	elif c.boost > 0.0:
		want = "scared"
	elif g.zooming():
		want = "wild"
	elif mood_t > 0.0:
		want = mood
	elif g.phase == "ready":
		want = "hungry" if c.wiggle > 0.35 else "focus"
	elif m != null and gap < 105.0 and not m.dug and not m.phased:
		want = "hungry"
	elif m != null and is_finite(m.hole) and m.hole - m.x < maxf(150.0, m.v) and m.type != "gold":
		want = "worried"
	elif gap < 330.0:
		want = "focus"
	face.toward(want, dt)
	var to := Vector2(1.0, 0.0)
	if m != null:
		to = Vector2(maxf(60.0, m.x - c.x - 50.0), (c.h + 50.0) - (m.h + 16.0 * m.scale)).normalized()
	face.look = face.look.lerp(to, 1.0 - exp(-10.0 * dt))

static func _to(from: float, to: float, rate: float, dt: float) -> float:
	return to + (from - to) * exp(-rate * dt)

func _leave_trail(c: Chase.Cat, dt: float, moving: bool) -> void:
	trail_t -= dt
	if not TRAILS.has(look.trail) or not moving or c.ve < 120.0 or trail_t > 0.0:
		return
	trail_t = TRAILS[look.trail][0]
	var kind: String = TRAILS[look.trail][1]
	var x := c.x - 46.0 - 14.0 * minf(1.0, fat)
	var h := c.h + 12.0 + randf() * 38.0
	match kind:
		"pawprint": bit(kind, x, c.h, 1.1, 9.0, Color(D.INK, 0.75))
		"heart": bit(kind, x, h, 0.8, 9.0, Color("ff5f8a"), c.ve * 0.25, 34.0)
		"bubble": bit(kind, x, h, 0.8, 9.0, Color("e9fbff"), c.ve * 0.25, 34.0)
		"leaf": bit(kind, x, h, 0.9, 10.0, LEAF_COLORS[randi() % 4], c.ve * 0.25, 8.0, 46.0, randf_range(-3.0, 3.0))
		"bone": bit(kind, x, h, 0.8, 8.0, Color.WHITE, c.ve * 0.25, 8.0, 90.0, randf_range(-3.0, 3.0))
		"ember": bit(kind, x, h, 0.7, 6.0, Color("ff9a2e"), c.ve * 0.25, 60.0)
		"spark": bit(kind, x, h, 0.8, 9.0, [Color("ffe14d"), Color.WHITE, Color("c9b6ff")][randi() % 3], c.ve * 0.25, 8.0)

func _pose_mice(dt: float, moving: bool) -> void:
	for m in g.mice:
		var v: MouseArt.Pose = poses.get(m.id)
		if v == null:
			v = MouseArt.Pose.new()
			v.phase = randf()
			poses[m.id] = v
		var gap := g.gap_to(m)
		if moving and absf(m.v) > 14.0:
			v.phase += clampf(absf(m.v) / (46.0 * m.scale), 0.4, 6.2) * dt
		v.panic = _to(v.panic, 1.0 if gap < 150.0 and not m.boss else 0.0, 7.0, dt)
		v.sees = _to(v.sees, 1.0 if gap < 330.0 else 0.0, 6.0, dt)
	if poses.size() > 40:
		var alive: Dictionary = {}
		for m in g.mice:
			alive[m.id] = poses[m.id]
		poses = alive

## Moves the layers into place and asks for a repaint.
func _place() -> void:
	var off := Vector2.ZERO
	var k := 1.0
	if shake > 0.0:
		# a hair bigger while it shakes, so the edges never show
		off = Vector2(randf_range(-0.5, 0.5), randf_range(-0.4, 0.4)) * shake
		k = 1.0 + 1.1 * shake / w
	off += Vector2(w, vh) * (1.0 - k) * 0.5
	if g.stats.mirror:
		_stage.transform = Transform2D(Vector2(-k, 0.0), Vector2(0.0, k), Vector2(w * k, 0.0) + off)
	else:
		_stage.transform = Transform2D(Vector2(k, 0.0), Vector2(0.0, k), off)
	_night.visible = g.stats.dark
	if _night.visible:
		var mat: ShaderMaterial = _night.material
		mat.set_shader_parameter("size", Vector2(w, vh))
		mat.set_shader_parameter("cat", Vector2(_sx(g.cat.x), gy - g.cat.h * zoom - 40.0))
		mat.set_shader_parameter("dir", -1.0 if g.stats.mirror else 1.0)
		var spots := PackedVector3Array()
		for m in g.mice:
			if spots.size() < 6:
				spots.append(Vector3(_sx(m.x), gy - m.h * zoom - 20.0, 100.0 if m.boss else 46.0))
		while spots.size() < 6:
			spots.append(Vector3(-999.0, 0.0, 1.0))
		mat.set_shader_parameter("spots", spots)
	_back.queue_redraw()
	_world.queue_redraw()
	_front.queue_redraw()


# ---------------- drawing ----------------

## World x to view x (inside the zoomed layers) and to screen x.
func _x(x: float) -> float:
	return focus / zoom + (x - cam)

func _sx(x: float) -> float:
	var s := _x(x) * zoom
	return w - s if g.stats.mirror else s

func _seen(x: float, margin := 90.0) -> bool:
	var s := _x(x)
	return s > -margin and s < w / zoom + margin

func _base() -> Transform2D:
	return Transform2D(0.0, Vector2(zoom, zoom), 0.0, Vector2(0.0, gy))

func _paint_back(ci: CanvasItem) -> void:
	if g == null:
		return
	_pen.begin(ci, _base())
	_drop.draw(_pen, w / zoom + 1.0, gy / zoom + 6.0, maxf(0.0, vh - gy) / zoom + 8.0, zoom, focus / zoom, cam, t)

func _paint_world(ci: CanvasItem) -> void:
	if g == null:
		return
	var p := _pen2
	p.begin(ci, _base())
	if hole_t >= 0.0 and _seen(hole_x):
		p.img_at(Art.things, "hole", _x(hole_x), 0.0)
	for m in g.mice:
		if is_finite(m.hole) and _seen(m.hole):
			p.img_at(Art.things, "hole", _x(m.hole), 0.0, 1.6 if m.boss else 1.0)
	for o in g.props:
		if o.type == "gap" and _seen(o.x, 90.0 + o.w * 0.5):
			_paint_gap(p, o)
	for o in g.ledges:
		if _seen(o.x + o.w * 0.5, o.w * 0.5 + 60.0):
			_paint_ledge(p, o)
	for o in g.props:
		if o.state != "broken" and o.type != "gap" and _seen(o.x + o.slide):
			_paint_prop(p, o)
	for o in g.pickups:
		if _seen(o.x):
			_paint_pickup(p, o)
	if cuke_t >= 0.0:
		p.img_at(Art.things, "toy_cuke", _x(cuke_x), -12.0, 1.2, cuke_t * 1.5)
	for z in g.hazards:
		if z.kind != "laser" and _seen(z.x):
			_paint_hazard(p, z)
	_paint_friends(p)
	for m in g.mice:
		if _seen(m.x, 170.0) and poses.has(m.id):
			MouseArt.draw(p, m, poses[m.id], _x(m.x), t)
	for o in g.shots:
		if _seen(o.x):
			_paint_shot(p, o)
	_paint_meals(p)
	_paint_cat(p)
	_paint_effects(p)
	_paint_bits(p)

func _paint_prop(p: Pen, o: Chase.Thing) -> void:
	var x := _x(o.x + o.slide)
	if o.type == "high":
		_paint_high(p, o, x)
		return
	if o.type == "bounce":
		_paint_bounce(p, o, x)
		return
	if o.type == "solid":
		p.oval(x, 2.0, o.w * 0.62, 5.0, Color(SHADE, 0.25))
	p.push()
	p.move(x, -o.h - o.off)
	if o.shelf != null:
		if o.state == "ok":
			# trembles when the cat comes near
			var near := clampf(1.0 - absf(o.x - g.cat.x - 60.0) / 130.0, 0.0, 1.0) if g.cat.on == o.shelf else 0.0
			p.turn(sin(t * 34.0 + o.id) * 0.07 * near)
		else:
			p.move(0.0, -14.0)
			p.turn(o.turn)
			p.move(0.0, 14.0)
		p.img(Art.things, "knock_" + o.kind)
		p.pop()
		return
	p.turn(o.turn)
	paint_kind(p, o.kind, t + o.id * 0.7)
	p.pop()

## A shelf: two ends, as many middles as it takes, and what holds it up.
func _paint_ledge(p: Pen, o: Chase.Thing) -> void:
	var s := Art.things
	var id := "ledge_" + o.skin
	var x := _x(o.x)
	var y := -o.h
	if o.skin == "moon":
		y += sin(t * 1.3 + o.id) * 2.0
	var right := w / zoom + 20.0
	for i in maxi(1, int(o.w / 170.0)):
		var at := x + 70.0 + i * 170.0
		if at > -60.0 and at < right:
			p.push()
			p.move(at, y)
			if o.skin in ["garden", "roofs"]:
				# reaches the floor however high the shelf is
				p.size(1.0, o.h / 98.0)
			p.img(s, id + "_s")
			p.pop()
	p.oval(x + o.w * 0.5, 2.0, o.w * 0.48, 4.0, Color(SHADE, 0.12))
	var from := x + 40.0
	var to := x + o.w - 40.0
	var n := maxi(1, roundi((to - from) / 80.0))
	var k := (to - from) / (n * 80.0)
	for i in n:
		var at := from + i * 80.0 * k
		if at > -90.0 and at < right:
			p.push()
			p.move(at, y)
			p.size(k * 1.004, 1.0)
			p.img(s, id + "_m")
			p.pop()
	p.img_at(s, id + "_l", x, y)
	p.img_at(s, id + "_r", to, y)

func _paint_bounce(p: Pen, o: Chase.Thing, x: float) -> void:
	p.oval(x, 2.0, 34.0, 5.0, Color(SHADE, 0.25))
	# squashed flat, then up with a wobble
	var q := o.t
	var k := 1.0 + 0.03 * sin(t * 4.0 + o.id)
	if q < 1.2:
		k = 1.0 - 0.62 * exp(-q * 5.0) * cos(q * 24.0)
	p.push()
	p.move(x, 0.0)
	p.size(1.0 / sqrt(maxf(0.3, k)), k)
	p.img(Art.things, "bounce_" + o.skin)
	p.pop()
	if q > 1.0:
		# this way up
		var up := fposmod(t * 1.6, 1.0)
		for i in 2:
			var a := 1.0 - absf(fposmod(up + i * 0.5, 1.0) * 2.0 - 1.0)
			var y := -48.0 - 26.0 * fposmod(up + i * 0.5, 1.0)
			p.stroke(PackedVector2Array([Vector2(x - 9.0, y + 7.0), Vector2(x, y), Vector2(x + 9.0, y + 7.0)]), 7.5, Color(D.INK, a * 0.9))
			p.stroke(PackedVector2Array([Vector2(x - 9.0, y + 7.0), Vector2(x, y), Vector2(x + 9.0, y + 7.0)]), 3.6, Color(1, 1, 1, a))

## A hole in the floor, the way each world has them.
func _paint_gap(p: Pen, o: Chase.Thing) -> void:
	p.tone = _drop.ground
	_paint_deep(p, o)
	p.tone = Color.WHITE

func _paint_deep(p: Pen, o: Chase.Thing) -> void:
	var x0 := _x(o.x - o.w * 0.5)
	var x1 := _x(o.x + o.w * 0.5)
	var deep := (vh - gy) / zoom + 20.0
	match o.skin:
		"garden":
			# a pond across the path
			var mid := (x0 + x1) * 0.5
			p.oval(mid, 26.0, o.w * 0.62, 33.0, Color("7a5230"))
			p.oval(mid, 27.0, o.w * 0.57, 28.0, Color("3f9fdc"))
			p.oval(mid, 31.0, o.w * 0.5, 22.0, Color("5cc0f2"))
			for i in 3:
				var q := fposmod(t * 0.35 + i / 3.0, 1.0)
				p.stroke(PackedVector2Array([Vector2(mid - o.w * 0.3 * q, 18.0 + i * 11.0), Vector2(mid + o.w * 0.3 * q, 18.0 + i * 11.0)]), 2.2, Color(1, 1, 1, 0.6 * (1.0 - q)))
			p.oval(mid + o.w * 0.24, 38.0, 15.0, 6.0, D.INK)
			p.oval(mid + o.w * 0.24, 37.0, 13.0, 4.6, Color("5cb85c"))
			p.img_at(Art.things, "duck", mid - o.w * 0.12 + sin(t * 0.9 + o.id) * 8.0, 20.0 + sin(t * 2.2) * 1.5, 0.52)
		"roofs":
			# straight down between two houses
			p.fade_rect(x0, -3.0, x1 - x0, deep, Color("4a2a6e"), Color("1a0f38"))
			for i in 5:
				var y := 60.0 + i * 74.0
				p.rect(x0 + 16.0, y, 13.0, 18.0, Color(1.0, 0.82, 0.45, 0.55 - i * 0.09))
				if x1 - x0 > 100.0:
					p.rect(x1 - 34.0, y + 34.0, 13.0, 18.0, Color(1.0, 0.82, 0.45, 0.5 - i * 0.09))
			for x: float in [x0, x1]:
				p.fade_rect(x - 5.0 if x == x0 else x - 5.0, 0.0, 10.0, deep, Color("e58c86"), Color("6c2c50"))
				p.rect(x - 9.0, -5.0, 18.0, 13.0, D.INK)
				p.rect(x - 6.6, -2.8, 13.2, 8.6, Color("ffb8a4"))
		"sewer":
			# the ledge has broken off, slime below
			p.fade_rect(x0, -2.0, x1 - x0, 104.0, Color("16304a"), Color("2f6b4a"))
			p.rect(x0, 58.0, x1 - x0, 44.0, Color("6fbf45"))
			for i in 4:
				var bx := lerpf(x0 + 12.0, x1 - 12.0, (i + 0.5) / 4.0)
				p.oval(bx, 59.0 + sin(t * 2.4 + i * 1.7) * 2.4, (x1 - x0) * 0.17, 6.0, Color("a8e05f"))
			var bub := fposmod(t * 0.8 + o.id * 0.3, 1.0)
			p.oval(lerpf(x0, x1, 0.4), 62.0 - bub * 14.0, 5.0 * bub + 2.0, 5.0 * bub + 2.0, Color("d6ff9a", 1.0 - bub))
			for x: float in [x0, x1]:
				var k := -1.0 if x == x0 else 1.0
				p.ci.draw_set_transform_matrix(p.m)
				p.ci.draw_colored_polygon(PackedVector2Array([Vector2(x, -2.0), Vector2(x - k * 9.0, 14.0), Vector2(x - k * 2.0, 26.0), Vector2(x - k * 11.0, 42.0), Vector2(x, 60.0)]), p._tint(Color("5c6a8a")))
				p.rect(x - 2.0, -2.0, 4.0, 62.0, Color("2c3550"))
		_:
			# a crack that goes all the way through the cheese
			p.fade_rect(x0, -2.0, x1 - x0, deep, Color("8a4a12"), Color("1d0d2e"))
			for x: float in [x0, x1]:
				var k := -1.0 if x == x0 else 1.0
				p.ci.draw_set_transform_matrix(p.m)
				var pts := PackedVector2Array([Vector2(x + k * 3.0, -2.0)])
				for i in 7:
					pts.append(Vector2(x - k * (4.0 + 9.0 * ((i * 7 + o.id) % 3)), 16.0 + i * deep / 6.5))
				pts.append(Vector2(x + k * 3.0, deep))
				p.ci.draw_colored_polygon(pts, p._tint(Color("e09f2c")))
				p.rect(x - 4.0, -2.0, 8.0, 8.0, Color("fff0a0"))

## Hangs from a rope that goes up and out of sight, and swings when bumped.
func _paint_high(p: Pen, o: Chase.Thing, x: float) -> void:
	p.oval(x, 3.0, o.w * 0.5, 4.0, Color(SHADE, 0.2))
	var hit := t - o.fly if o.state != "ok" else 9.0
	var swing := sin(t * 1.5 + o.id) * 0.012 + sin(hit * 8.0) * 0.16 * exp(-hit * 1.7)
	p.push()
	p.move(x, -430.0)
	p.turn(swing)
	p.move(0.0, 430.0 - o.h)
	if o.kind != "ufo":
		var rope: Color = {"pan": Color("d9a35c"), "tyre": Color("9fb0c4"), "bat": Color("6b5f8a"), "wash": Color("d9cbb4")}.get(o.kind, Color("8a6233"))
		p.stroke(PackedVector2Array([Vector2(0.0, -o.tall + 4.0), Vector2(0.0, -900.0)]), 7.0, D.INK)
		p.stroke(PackedVector2Array([Vector2(0.0, -o.tall + 4.0), Vector2(0.0, -900.0)]), 3.0, rope)
	else:
		p.move(0.0, sin(t * 2.2 + o.id) * 4.0)
	paint_kind(p, o.kind, t + o.id * 0.7)
	if o.state == "ok" and o.x - g.cat.x < 330.0 and o.x > g.cat.x - 10.0:
		# blue means: stay down
		p.img_at(Art.things, "warn_high", 0.0, 24.0, 0.85 + 0.12 * sin(t * 14.0))
	p.pop()

## An obstacle with its base at the pen, with whatever moves on it.
static func paint_kind(p: Pen, kind: String, t_: float) -> void:
	var s := Art.things
	match kind:
		"flowerpot":
			p.img_at(s, "part_flowerpot", 0.0, -26.0, 1.0, sin(t_ * 3.0) * 0.07)
			p.img(s, "prop_flowerpot_0")
		"dish":
			p.img(s, "prop_dish_0")
			p.img_at(s, "part_dish_%d" % (1 if fposmod(t_, 1.05) < 0.5 else 0), 0.0, -30.0, 1.0, -0.35 + sin(t_ * 1.4) * 0.14)
		"slime":
			p.size(1.0 + 0.025 * sin(t_ * 3.0), 1.0 - 0.09 * sin(t_ * 3.0))
			p.img(s, "prop_slime_0")
		"vent": p.img(s, s.loop("prop_vent", t_ * 1.114))
		"barrel": p.img(s, s.loop("prop_barrel", t_ * 0.32))
		"hive":
			p.img(s, "prop_hive_0")
			for i in 3:
				# bees, round and round
				var a := t_ * (3.1 + i * 0.7) + i * 2.1
				var at := Vector2(cos(a) * (33.0 + i * 5.0), -28.0 + sin(a * 1.7) * 20.0)
				p.oval(at.x - 1.0, at.y - 4.4 - absf(sin(t_ * 40.0)) * 1.4, 3.2, 2.6, Color(1, 1, 1, 0.8))
				p.oval(at.x, at.y, 5.4, 4.2, D.INK)
				p.oval(at.x, at.y, 3.6, 2.6, Color("ffd84d"))
		"mound": p.img_at(s, "mound_0", 0.0, 0.0, 1.05)
		"wash":
			# flaps a little, from the pegs down
			p.move(0.0, -70.0)
			p.turn(sin(t_ * 2.7) * 0.05)
			p.size(1.0, 1.0 + 0.03 * sin(t_ * 5.3))
			p.move(0.0, 70.0)
			p.img(s, "prop_wash_0")
		"ufo":
			p.img(s, "prop_ufo_0")
			for i in 4:
				p.oval(-21.0 + i * 14.0, -10.5 + absf(i - 1.5) * -0.8, 2.8, 2.3, Color("ffe14d") if int(t_ * 5.0) % 4 == i else Color("6b7b93"))
		_: p.img(s, "prop_%s_0" % kind)

func _paint_pickup(p: Pen, o: Chase.Thing) -> void:
	var x := _x(o.x)
	match o.kind:
		"treat": p.img_at(Art.things, "treat", x, -o.h + sin(o.t * 4.0 + o.x * 0.02) * 3.0, 1.0, -0.15 + sin(o.t * 3.0 + o.x * 0.02) * 0.15)
		"double":
			var up := -o.h + sin(o.t * 3.0) * 5.0
			p.img_at(Art.bits, "glow", x, up, 0.62 + 0.06 * sin(o.t * 6.0), 0.0, Color(1.0, 0.85, 0.3, 0.7))
			p.push()
			p.move(x, up)
			p.size(1.0 + 0.05 * sin(o.t * 5.0), 1.0)
			p.oval(0.0, 0.0, 22.0, 22.0, D.INK)
			p.oval(0.0, 0.0, 19.0, 19.0, Color("ffcb3d"))
			p.oval(0.0, 0.0, 15.0, 15.0, Color("ffe37a"))
			p.word("x2", 0.0, 7.5, 15.0, Color("ff5135"), false, 0.16)
			p.pop()
		"bubble": p.img_at(Art.things, "bubble", x, -o.h + sin(o.t * 2.6) * 6.0, 1.0 + 0.05 * sin(o.t * 5.0))
		_:
			var y := -o.h + sin(o.t * 3.0) * 4.0
			p.oval(x, y, 25.0, 25.0, Color(0.79, 1.0, 0.6, 0.35 + 0.15 * sin(o.t * 6.0)) if o.kind == "catnip" else Color(1, 1, 1, 0.4))
			p.img_at(Art.things, o.kind, x, y)

func _paint_hazard(p: Pen, z: Chase.Thing) -> void:
	var x := _x(z.x)
	if z.h > 0.0:
		p.oval(x, 2.0, 12.0, 3.0, Color(SHADE, 0.25))
	match z.kind:
		"trap": p.img_at(Art.things, "trap", x, 0.0)
		"shock":
			p.oval(x, 1.0, 26.0, 3.0, Color(SHADE, 0.25))
			p.img_at(Art.things, "shock_%d" % clampi(int(z.t * 14.0), 0, 2), x, 0.0, 1.0 + 0.06 * sin(z.t * 30.0))
		"wheel": p.img_at(Art.things, "wheel", x, -z.r, 1.0, -z.t * 9.0)
		"roller":
			# rolls as fast as it goes, with a bounce now and then
			var up := absf(sin(z.t * 4.2)) * 5.0
			p.oval(x, 2.0, 17.0, 3.6, Color(SHADE, 0.25))
			p.img_at(Art.things, "roller_" + z.skin, x, -21.0 - up, 1.05, (z.x - 1000.0) / 21.0)
			p.img_at(Art.things, "sheen", x, -21.0 - up, 1.05)
		"rock":
			# its shadow grows until it lands
			var q := clampf(1.0 - z.h / 640.0, 0.0, 1.0)
			p.oval(x, 3.0, 14.0 + 26.0 * q, 3.0 + 5.0 * q, Color(0.75, 0.1, 0.05, 0.25 + 0.4 * q))
			p.img_at(Art.things, "warn", x, -34.0, 0.9 + 0.16 * sin(t * 24.0), 0.0, Color(1, 1, 1, 1.0 - smoothstep(0.75, 0.95, q)))
			p.push()
			p.move(x, -z.h)
			p.push()
			p.move(0.0, -24.0)
			p.size(1.0, 1.0 + 0.16 * sin(t * 40.0))
			p.img(Art.things, "flame")
			p.pop()
			p.turn(sin(t * 9.0) * 0.12)
			p.img(Art.things, "prop_rock_0")
			p.pop()
		"guard":
			p.push()
			p.move(x, 0.0)
			p.size(-1.1, 1.1)
			p.img(Art.sheet("mice/guard"), Art.sheet("mice/guard").loop("run", z.t * 2.6 + z.id * 0.2))
			p.pop()
		"rocket":
			p.push()
			p.move(x, -z.h)
			# the sprite flies left, nose first
			p.turn(Vector2(-z.vx, z.vh).angle())
			p.img(Art.things, "rocket_%d" % (int(z.t * 30.0) % 2))
			p.pop()
		"pan":
			# spins round its own middle
			p.push()
			p.move(x, -z.h)
			p.turn(-z.t * 11.0)
			p.move(0.0, 38.0)
			p.img(Art.things, "prop_pan_0")
			p.pop()
		_: p.img_at(Art.things, z.kind, x, -z.h, 1.0, z.t * (18.0 if z.kind == "star" else 7.5))

func _paint_shot(p: Pen, o: Chase.Thing) -> void:
	var x := _x(o.x)
	p.oval(x, 2.0, o.r * 0.8, 3.4, Color(SHADE, 0.22))
	match o.kind:
		"yarn": p.img_at(Art.things, "toy_yarn", x, -o.h, o.r / 17.0, o.t * 14.0)
		"fish": p.img_at(Art.things, "toy_fish", x, -o.h, 1.0, o.t * 22.0)
		"hairball": p.img_at(Art.things, "toy_hairball", x, -o.h, o.r / 17.0, o.t * 9.0)
		"bait": p.img_at(Art.things, "wedge", x, -o.h - (8.0 if o.down else 0.0), 1.25, 0.0 if o.down else o.t * 8.0)

func _paint_cat(p: Pen) -> void:
	var c := g.cat
	var x := _x(c.x)
	var m := g.target()
	var gap := g.gap_to(m) if m != null else 999.0
	var o := CatArt.Look.new()
	o.fur = look.fur
	o.hat = look.hat
	o.face = look.face
	o.neck = look.neck
	o.fat = fat
	o.t = t
	o.run = clampf((c.ve - 50.0) / 270.0, 0.0, 1.0)
	o.phase = phase
	o.wag = wag
	o.spin = spin
	o.air = air
	o.rise = clampf(c.vh / 640.0, -1.0, 1.0)
	o.tilt = tilt
	o.sx = sx
	o.sy = sy
	o.jig = jig
	o.state = face
	o.ears = ear
	o.lunge = c.lunge * 5.0
	o.crouch = crouch
	o.flop = flop
	o.lids = 1.0 - sin(PI * clampf(-blink / 0.15, 0.0, 1.0))
	o.mood = "scared" if c.boost > 0.0 else "calm"
	o.blur = 1.0 if g.zooming() else 0.0
	o.chomp = sin(c.chomp / 0.3 * PI) if c.chomp > 0.0 else 0.0
	if eaten_t >= 0.0:
		o.chomp = 1.0 if eaten_t < 0.12 else 0.0
		if eaten_t >= 0.12 and eaten_t < GULP_AT:
			o.cheeks = 1.0
			o.slurp = 1.0 - smoothstep(0.14, 0.5, eaten_t)
			o.slurp_color = eaten_skin
		elif eaten_t >= GULP_AT:
			o.gulp = (eaten_t - GULP_AT) / GULP_FOR
	if g.phase == "ready":
		o.wiggle = 0.35 + c.wiggle
	elif g.phase == "won" and c.ground and c.ve < 70.0:
		o.sy = sy * (0.93 + 0.12 * absf(sin(t * 7.0)))
		o.sx = 1.0 / sqrt(o.sy)
		o.tail = 0.3 * sin(t * 7.0)
	if ko > 0.01:
		o.run = 0.0
		o.phase = 0.2 + 0.05 * sin(t * 9.0)      # paws in the air, still twitching
	var s := 1.0 - minf(0.5, c.h / 420.0)
	# darker in the air, so you can see where it will land
	var under := g.floor_under(c.x - 8.0, c.x + 26.0, c.h + 2.0, -1.0)
	var low := under.h if under != null else 0.0
	s = 1.0 - minf(0.5, (c.h - low) / 420.0)
	p.oval(x + 6.0, 3.0 - low, (42.0 + 16.0 * minf(1.4, fat)) * s, (7.0 + 1.5 * air) * s, Color(SHADE, 0.3 + 0.22 * air))
	if g.zooming() or c.boost > 0.0:
		var ghost := CatArt.Look.new()
		for k: String in ["fur", "fat", "t", "run", "air", "rise", "tilt", "sx", "sy", "mood", "wag", "ears", "flop"]:
			ghost.set(k, o.get(k))
		ghost.bare = true
		for q: Vector2 in [Vector2(62.0, 0.16), Vector2(32.0, 0.3)]:
			ghost.phase = phase - q.x * 0.004
			p.alpha = q.y
			p.push()
			p.move(x - q.x, -c.h)
			CatArt.draw_run(p, ghost)
			p.pop()
		p.alpha = 1.0
	if g.world >= 2 and look.fur in ["midnight", "galaxy"]:
		# moonlight, so a dark cat stands out from a dark place
		p.img_at(Art.bits, "glow", x + 8.0, -c.h - 42.0 - 14.0 * minf(1.2, fat), 1.75 + 0.35 * minf(1.4, fat), 0.0, Color(0.72, 0.82, 1.0, 0.42))
	p.push()
	p.move(x, -c.h)
	if ko > 0.01:
		# head over heels, and out cold on its back
		var mid := 40.0 + 9.0 * minf(1.4, fat)
		p.move(0.0, -mid - 34.0 * sin(ko * PI) - 5.0 * ko)
		p.turn(PI * 0.96 * ko)
		p.move(0.0, mid)
	elif flip > 0.0:
		# right round, once
		var mid := 42.0 + 12.0 * minf(1.4, fat)
		p.move(4.0, -mid)
		p.turn(TAU * (1.0 - flip * flip * (3.0 - 2.0 * flip)))
		p.move(-4.0, mid)
	elif g.phase == "won" and c.ground and c.ve < 70.0:
		# a little dance
		var beat := absf(sin(t * 7.0))
		p.move(0.0, -15.0 * beat)
		p.turn(0.1 * sin(t * 7.0))
	elif bump_t < 0.5 and air < 0.5:
		# over the nose, or up on the tail after a banana
		var q := sin(PI * minf(1.0, bump_t / 0.5))
		p.move(-22.0 if bump_slip else 26.0, -15.0 * q)
		p.turn((-0.62 if bump_slip else 0.5) * q)
		p.move(22.0 if bump_slip else -26.0, 0.0)
	if c.inv > 0.0 and c.stun <= 0.0 and ko < 0.01 and sin(t * 40.0) > 0.3:
		p.alpha = 0.55
	CatArt.draw_run(p, o)
	p.alpha = 1.0
	p.pop()
	if g.shield:
		var r := 68.0 + 17.0 * minf(1.4, fat)
		var mid := Vector2(x + 11.0, -c.h - 50.0 - 11.0 * minf(1.4, fat))
		var k := 1.0 + 0.03 * sin(t * 5.0)
		p.oval(mid.x, mid.y, r * k, r / k, Color(0.56, 0.92, 1.0, 0.16))
		p.push()
		p.move(mid.x, mid.y)
		p.size(r * k / 50.0, r / k / 50.0)
		p.img(Art.bits, "ring", Color(0.9, 0.99, 1.0, 0.75))
		# the colours that swim over soap
		p.turn(sin(t * 1.1) * 0.2)
		p.size(0.94, 0.95)
		p.img(Art.bits, "ring", Color(1.0, 0.62, 0.9, 0.3))
		p.size(0.95, 0.94)
		p.img(Art.bits, "ring", Color(0.6, 1.0, 0.8, 0.22))
		p.pop()
		p.oval(mid.x + r * 0.5, mid.y + r * 0.55, 7.0, 3.6, Color(1, 1, 1, 0.55), -0.8)
		p.stroke(Pen.quad(mid + Vector2(-r * 0.68, -r * 0.24), mid + Vector2(-r * 0.62, -r * 0.62), mid + Vector2(-r * 0.2, -r * 0.7), 6), 6.0, Color(1, 1, 1, 0.8))
	if c.slow > 0.0:
		for i in 3:
			p.oval(x - 20.0 + i * 24.0, -4.0 - absf(sin(t * 2.0 + i * 2.1)) * 5.0, 11.0, 5.0, Color(1.0, 0.82, 0.29, minf(1.0, c.slow * 2.0)))

func _paint_meals(p: Pen) -> void:
	var c := g.cat
	var k := CatArt.shape(fat)
	for o in meals:
		var sh := Art.sheet("mice/" + o.type)
		if o.boss:
			# up, up and away, getting smaller
			var q := o.t / 1.25
			p.push()
			p.move(_x(o.x + 330.0 * o.t), -o.h - 1050.0 * o.t + 430.0 * o.t * o.t)
			p.turn(o.t * 13.0)
			var small := o.k * lerpf(1.0, 0.06, q * q * (3.0 - 2.0 * q))
			p.size(small, small)
			p.move(0.0, 34.0)
			p.img(sh, o.id)
			p.pop()
			continue
		var q := clampf(o.t / 0.12, 0.0, 1.0)
		var to := Vector2(_x(c.x) + float(k.hx) + 13.0, -c.h + float(k.hy) + 14.0)
		var at := Vector2(_x(o.x), -o.h - 14.0).lerp(to, q * q)
		p.push()
		p.move(at.x, at.y)
		p.turn(-0.9 * q)
		p.size(o.k * lerpf(1.0, 0.3, q), o.k * lerpf(1.0, 0.3, q))
		p.move(0.0, 14.0)
		p.img(sh, o.id)
		p.pop()

## Kittens and the robot vacuum trot along behind.
func _paint_friends(p: Pen) -> void:
	var s := Art.sheet("cat/kittens")
	var base := g.cat.x - 78.0 - 16.0 * minf(1.4, fat)
	var list: Array = []
	for i in kittens:
		list.append([["smoky", "calico", "snowball"][i], base - i * 38.0 - sin(t * 2.0 + i) * 4.0, 0.11 + i * 0.09])
	if g.snacks.has("whistle"):
		list.append(["midnight", base - kittens * 38.0, 0.4])
	if has_vacuum:
		var vx := _x(base - list.size() * 38.0 - 10.0)
		var hop := absf(sin(t * 9.0)) * 1.4
		p.oval(vx, 2.0, 22.0, 4.0, Color(SHADE, 0.25))
		p.img_at(Art.things, "vacuum", vx, -13.0 - hop, 0.9)
		p.img_at(s, "tuxedo_sit_" + ("happy" if g.zooming() else "calm"), vx, -21.0 - hop, 0.5)
	for i in range(list.size() - 1, -1, -1):
		var up := _past_height(list[i][2])
		var x := _x(list[i][1])
		p.oval(x, 2.0, 17.0, 3.4, Color(SHADE, 0.25))
		p.img_at(s, list[i][0] + "_air" if up > 3.0 else s.loop(list[i][0] + "_run", phase * 1.9 + i * 0.3), x, -up)

func _past_height(ago: float) -> float:
	for i in range(trail.size() - 1, -1, -1):
		if trail[i].x <= t - ago:
			if i == trail.size() - 1:
				return trail[i].y
			# between two frames, so nobody stutters
			return lerpf(trail[i].y, trail[i + 1].y, (t - ago - trail[i].x) / maxf(0.0001, trail[i + 1].x - trail[i].x))
	return 0.0

func _paint_effects(p: Pen) -> void:
	var c := g.cat
	for m in g.mice:
		if m.act == "charge" and m.at0 > 0.0:
			var q := 1.0 - m.at / m.at0
			p.rect(-20.0, -24.0, _x(m.x) + 20.0, 5.0 * q + 1.0, Color(1.0, 0.37, 0.54, 0.25 + 0.35 * absf(sin(t * 20.0))))
	for z in g.hazards:
		if z.kind == "laser" and z.aim != null:
			var a := clampf(z.life / 0.12, 0.0, 1.0)
			var wide := 13.0 + 5.0 * sin(t * 70.0)
			var y := (-126.0 if z.high else -20.0) - sin(t * 60.0)
			var line := PackedVector2Array([Vector2(-40.0, y), Vector2(_x(z.aim.x) + 26.0, y)])
			p.stroke(line, wide, Color(1.0, 0.37, 0.54, a))
			p.stroke(line, wide * 0.5, Color(1, 1, 1, a))
	if dot != null and dot.daze > 0.0:
		var at := Vector2(_x(c.x + g.front() + 34.0 + sin(t * 13.0) * 16.0), -5.0 - absf(sin(t * 9.0)) * 6.0)
		p.stroke(PackedVector2Array([Vector2(_x(c.x) + 10.0, -c.h - 50.0), at]), 2.0, Color(1.0, 0.3, 0.39, 0.4))
		p.oval(at.x, at.y, 12.0, 6.0, Color(1.0, 0.3, 0.39, 0.4))
		p.oval(at.x, at.y, 6.0, 4.0, Color("ff2d4a"))
		p.oval(at.x, at.y, 2.6, 1.8, Color.WHITE)
	if cone > 0.0:
		var q := 1.0 - cone / 0.4
		var far := 460.0 * (1.0 - pow(1.0 - q, 3.0))
		var x := _x(c.x + g.front())
		p.ci.draw_set_transform_matrix(p.m)
		p.ci.draw_colored_polygon(PackedVector2Array([Vector2(x, -c.h - 40.0), Vector2(x + far + 1.0, -190.0), Vector2(x + far + 1.0, 10.0), Vector2(x, -c.h - 30.0)]), Color(0.79, 0.95, 1.0, 0.5 * (1.0 - q)))
	if bolt_t > 0.0:
		var from := Vector2(_x(c.x) + 20.0, -c.h - 60.0)
		for m: Chase.Mouse in bolt_list:
			var to := Vector2(_x(m.x), -m.h - 22.0 * m.scale)
			var pts := PackedVector2Array([from])
			for i in range(1, 7):
				pts.append(from.lerp(to, i / 7.0) + Vector2(randf_range(-13.0, 13.0), randf_range(-17.0, 17.0)))
			pts.append(to)
			p.stroke(pts, 10.0, D.INK)
			p.stroke(pts, 5.4, Color("ffe14d"))
			p.stroke(pts, 2.0, Color.WHITE)
			from = to

func _paint_bits(p: Pen) -> void:
	var art := Art.bits
	var right := w / zoom + 60.0
	for b in bits:
		var x := _x(b.x)
		if x < -60.0 or x > right:
			continue
		var y := -b.h
		var q := clampf(b.life / b.ttl, 0.0, 1.0)
		var c := b.color
		match b.kind:
			"dust": p.oval(x, y, b.size * (1.6 - q * 0.6), b.size * (1.6 - q * 0.6), Color(c, c.a * q * 0.9))
			"smoke": p.oval(x, y, b.size * (1.5 - q * 0.5), b.size * (1.5 - q * 0.5), Color(c, q * 0.85))
			"blob": p.oval(x, y, b.size * 0.7 * (0.5 + q * 0.5), b.size * 0.7 * (0.5 + q * 0.5), Color(c, minf(1.0, q * 2.0)))
			"star": p.img_at(art, "starline" if c.b < 0.5 else "star", x, y, b.size / 12.0, b.rot, Color(1, 1, 1, minf(1.0, q * 2.0)) if c.b < 0.5 else Color(c, minf(1.0, q * 2.0)))
			"spark": p.img_at(art, "spark", x, y, b.size / 16.0 * (0.4 + q * 0.6), 0.0, Color(c, q))
			"flake": p.img_at(art, "flake", x, y, b.size / 14.0, b.rot, Color(c, q))
			"shard": p.img_at(art, "shard", x, y, b.size / 12.0, b.rot, Color(c, minf(1.0, q * 2.0)))
			"leaf": p.img_at(art, "leaf", x, y, b.size / 14.0, b.rot, Color(c, minf(1.0, q * 2.0)))
			"heart": p.img_at(art, "heart", x, y, b.size / 11.0, 0.0, Color(c, minf(1.0, q * 2.0)))
			"bubble": p.img_at(art, "bubble", x, y, b.size / 12.0 * (1.2 - q * 0.4), 0.0, Color(c, q))
			"bone": p.img_at(Art.things, "bonebit", x, y, 0.84, b.rot, Color(1, 1, 1, minf(1.0, q * 2.0)))
			"toast": p.img_at(Art.things, "toast", x, y, b.size / 11.0, b.rot, Color(1, 1, 1, minf(1.0, q * 4.0)))
			"treat": p.img_at(Art.things, "treat", x, y, b.size / 11.0, b.rot, Color(1, 1, 1, minf(1.0, q * 3.0)))
			"ember": p.oval(x, y, b.size * q, b.size * q, Color("ffe14d") if q > 0.6 else (Color("ff9a2e") if q > 0.3 else Color("ff5f4c")))
			"pawprint":
				p.push()
				p.move(x, 5.0)
				p.size(b.size / 14.0, b.size / 14.0 * 0.42)
				p.turn(PI * 0.5)
				p.img(art, "paw", Color(c, c.a * q))
				p.pop()
			"confetti":
				p.push()
				p.move(x, y)
				p.turn(b.rot)
				p.size(b.size / 10.0, b.size / 10.0 * (absf(cos(b.rot * 2.0)) + 0.15))
				p.img(art, "confetti", Color(c, minf(1.0, q * 3.0)))
				p.pop()
			"ring":
				var r := b.size * (1.0 - pow(q, 3.0)) / 50.0
				p.push()
				p.move(x, y)
				p.size(r, r * 0.16)
				p.img(art, "ring", Color(c, c.a * q))
				p.pop()

## Rain and snow, in front of everything but the words.
func _paint_weather(p: Pen) -> void:
	if _drop.weather in ["rain", "storm"]:
		var points := PackedVector2Array()
		var colors := PackedColorArray()
		var index := PackedInt32Array()
		var clear := Color(0.85, 0.93, 1.0, 0.0)
		var wet := Color(0.85, 0.93, 1.0, 0.42)
		for i in 46:
			var speed := 900.0 + (i * 53) % 420
			var y := fposmod(i * 71.0 + t * speed, vh + 90.0) - 60.0
			var x := fposmod(i * 113.0 - t * speed * 0.2 - cam * 0.8 * zoom, w + 80.0) - 40.0
			var long := 26.0 + (i * 17) % 24
			var fat_ := 0.7 + (i % 3) * 0.35
			var a := i * 4
			points.append_array(PackedVector2Array([Vector2(x - fat_, y), Vector2(x + fat_, y), Vector2(x + fat_ - long * 0.2, y + long), Vector2(x - fat_ - long * 0.2, y + long)]))
			colors.append_array(PackedColorArray([clear, clear, wet, wet]))
			index.append_array(PackedInt32Array([a, a + 1, a + 2, a, a + 2, a + 3]))
		p.ci.draw_set_transform_matrix(p.m)
		RenderingServer.canvas_item_add_triangle_array(p.ci.get_canvas_item(), index, points, colors)
	elif _drop.weather == "snow":
		for i in 44:
			var near := (i * 37 % 10) / 10.0
			var y := fposmod(i * 83.0 + t * (46.0 + 62.0 * near), vh + 20.0) - 10.0
			var x := fposmod(i * 127.0 + sin(t * 0.9 + i * 1.7) * 20.0 - t * 16.0 - cam * (0.4 + 0.6 * near) * zoom, w + 20.0) - 10.0
			var r := 1.5 + 2.4 * near
			p.oval(x, y, r, r, Color(1.0, 1.0, 1.0, 0.55 + 0.4 * near))

func _paint_front(ci: CanvasItem) -> void:
	if g == null:
		return
	var p := _pen3
	p.begin(ci)
	_paint_weather(p)
	var c := g.cat
	var fast := g.zooming() or c.boost > 0.0
	if fast or c.ve > 330.0:
		var a := 0.5 if fast else clampf((c.ve - 330.0) / 400.0, 0.0, 0.3)
		for i in (12 if fast else 6):
			var long := 70.0 + (i * 37) % 90
			var x := w + 120.0 - fposmod(t * 620.0 * (1.6 + (i % 4) * 0.5) + i * 173.0, w + 320.0)
			var y := gy - g.cat.h * 0.8 * zoom - 14.0 - ((i * 61) % 100) / 100.0 * minf(ground - 60.0, 330.0) * zoom
			if g.stats.mirror:
				x = w - x - long
			var thick := 1.6 + (i % 3) * 0.7
			ci.draw_set_transform_matrix(p.m)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + long * 0.5, y - thick), Vector2(x + long * 1.25, y), Vector2(x + long * 0.5, y + thick)]), Color(1, 1, 1, a))
	if g.level.get("twist", "") == "deep":
		_paint_water(p)
	_paint_arrow(p)
	for o in coins:
		if o.t >= 0.0:
			p.img_at(Art.things, "treat", o.at.x, o.at.y, 0.95 - 0.25 * clampf((o.t - 0.3) / 0.36, 0.0, 1.0), sin(o.turn) * 0.5)
	if banner != "":
		_paint_banner(p)
	_paint_words(p)
	for s in splats:
		# hits the glass, hangs there and runs down
		var a := clampf((1.7 - s.w) / 0.35, 0.0, 1.0)
		var hit := minf(1.0, s.w * 11.0)
		var r := s.z * (hit + 0.22 * sin(hit * PI))
		var at := Vector2(s.x * w, s.y * vh + s.w * s.w * 26.0)
		for i in 3:
			var run := r * (0.55 + 0.3 * ((i * 2 + 1) % 3)) * (0.5 + s.w * 0.9)
			var from := at + Vector2((i - 1) * r * 0.52, r * 0.3)
			p.stroke(PackedVector2Array([from, from + Vector2(0.0, run)]), r * (0.2 - 0.03 * i), Color(0.984, 0.745, 0.2, a))
			p.oval(from.x, from.y + run, r * 0.125, r * 0.15, Color(0.984, 0.745, 0.2, a))
		p.img_at(Art.bits, "splat", at.x, at.y, r / 44.0, s.x * 6.0, Color(1, 1, 1, a))
	for s in pokes:
		var q := s.z / 0.4
		p.img_at(Art.bits, "ring", s.x, s.y, (14.0 + 30.0 * q) / 50.0, 0.0, Color(1, 1, 1, 1.0 - q))
		p.img_at(Art.bits, "paw", s.x, s.y, (10.0 + 5.0 * q) / 14.0, 0.0, Color(1, 1, 1, 1.0 - q))
	if flash > 0.0:
		p.rect(0.0, 0.0, w, vh, Color(1, 1, 1, minf(0.7, flash * 4.0)))
	if pain > 0.0:
		_paint_pain(ci, minf(0.62, pain * 1.5))
	if fade > 0.0:
		p.rect(0.0, 0.0, w, vh, Color(D.INK, 1.0 - absf(fade - 0.5) * 2.0))

## A boss gets his name on a big sash, with his portrait, once.
func _paint_banner(p: Pen) -> void:
	var into := 1.0 - pow(1.0 - clampf(banner_t / 0.32, 0.0, 1.0), 3.0)
	var out := pow(clampf((banner_t - 1.7) / 0.4, 0.0, 1.0), 2.0)
	var y := ground * 0.4
	var tall := 104.0
	var slant := 26.0
	var x0 := -w * 1.2 * (1.0 - into) + w * 1.3 * out
	var info := Art.sheet("mice/" + banner).info
	var color := Color(info.get("base", "8f86a8")).lerp(Color("ff3b30"), 0.35)
	var ci := p.ci
	ci.draw_set_transform_matrix(p.m)
	for band: Array in [[tall * 0.5 + 7.0, Color(D.INK)], [tall * 0.5, color], [tall * 0.5 - 7.0, Color("2a1a3e")]]:
		var r: float = band[0]
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x0 - 40.0 + slant * 0.5, y - r), Vector2(x0 + w + 40.0 + slant * 0.5, y - r - 12.0), Vector2(x0 + w + 40.0 - slant * 0.5, y + r - 12.0), Vector2(x0 - 40.0 - slant * 0.5, y + r)]), band[1])
	# streaks behind the name
	for i in 7:
		var q := fposmod(banner_t * (1.3 + i * 0.13) + i * 0.29, 1.0)
		var at := x0 + w * (1.2 - q * 1.5)
		ci.draw_colored_polygon(PackedVector2Array([Vector2(at, y - 38.0 + i * 11.0), Vector2(at + 90.0, y - 39.5 + i * 11.0), Vector2(at + 90.0, y - 36.5 + i * 11.0)]), Color(1, 1, 1, 0.16))
	var name_ := String(D.MICE[banner].name).to_upper()
	var slide := 1.0 - pow(1.0 - clampf((banner_t - 0.12) / 0.34, 0.0, 1.0), 3.0)
	var nx := x0 + w * 0.6 + w * (1.0 - slide)
	var size_ := minf(34.0, (w * 0.62) / maxf(1.0, Pen.word_width(name_, 34.0)) * 34.0)
	p.word(name_, nx, y + size_ * 0.5 - 6.0, size_, Color.WHITE)
	var pop := 1.0 + 0.5 * exp(-banner_t * 9.0) + 0.02 * sin(banner_t * 20.0)
	p.img_at(Art.sheet("icons"), "face_" + banner, x0 + 58.0, y - 2.0, 1.72 * pop, -0.06)

## Under water: everything a little blue, light moving over it, bubbles.
func _paint_water(p: Pen) -> void:
	p.fade_rect(0.0, 0.0, w, vh, Color(0.35, 0.85, 1.0, 0.16), Color(0.02, 0.3, 0.6, 0.3))
	for i in 4:
		var x := fposmod(i * 163.0 + sin(t * 0.35 + i * 1.7) * 60.0 - g.cat.x * 0.06, w + 200.0) - 100.0
		var a := 0.05 + 0.03 * sin(t * 0.9 + i * 2.2)
		p.ci.draw_set_transform_matrix(Transform2D.IDENTITY)
		p.ci.draw_polygon(PackedVector2Array([Vector2(x, 0.0), Vector2(x + 46.0, 0.0), Vector2(x - 60.0, ground), Vector2(x - 170.0, ground)]),
			PackedColorArray([Color(1, 1, 1, a), Color(1, 1, 1, a), Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.0)]))
	for i in 9:
		var up := fposmod(t * (34.0 + (i * 37) % 40) + i * 131.0, vh + 60.0)
		var x := fposmod(i * 97.0 + sin(t * 1.6 + i) * 12.0 - g.cat.x * 0.35, w + 60.0) - 30.0
		p.img_at(Art.bits, "bubble", x, vh - up, 0.35 + (i % 4) * 0.16, 0.0, Color(0.85, 0.97, 1.0, 0.75))

## Red closing in from the edges.
func _paint_pain(ci: CanvasItem, a: float) -> void:
	var red := Color(1.0, 0.13, 0.17, a)
	var none := Color(1.0, 0.13, 0.17, 0.0)
	var wide := w * 0.2
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	for side: Array in [[Vector2.ZERO, Vector2(0.0, vh), Vector2(wide, 0.0)], [Vector2(w, 0.0), Vector2(w, vh), Vector2(-wide, 0.0)],
			[Vector2.ZERO, Vector2(w, 0.0), Vector2(0.0, wide)], [Vector2(0.0, vh), Vector2(w, vh), Vector2(0.0, -wide)]]:
		ci.draw_polygon(PackedVector2Array([side[0], side[1], side[1] + side[2], side[0] + side[2]]), PackedColorArray([red, red, none, none]))

## Points at a mouse that has run out of view.
func _paint_arrow(p: Pen) -> void:
	var m := g.target()
	if m == null or g.phase != "run" or _x(m.x - 26.0 * m.scale) * zoom < w - 4.0:
		return
	var left: bool = g.stats.mirror
	var x := 50.0 if left else w - 50.0
	var y := gy - 96.0
	var k := 1.0 + 0.07 * sin(t * 9.0)
	p.push()
	p.move(x, y)
	p.size(-k if left else k, k)
	p.ci.draw_set_transform_matrix(p.m)
	p.ci.draw_colored_polygon(PackedVector2Array([Vector2(17.0, -25.0), Vector2(17.0, 25.0), Vector2(40.0, 0.0)]), D.INK)
	p.ci.draw_colored_polygon(PackedVector2Array([Vector2(20.0, -18.0), Vector2(20.0, 18.0), Vector2(36.0, 0.0)]), Color("ff5f4c"))
	if left:
		p.size(-1.0, 1.0)
	p.img_at(Art.sheet("icons"), "face_" + m.type, 0.0, 0.0, 0.86)
	p.pop()
	p.word("%d M" % maxi(1, roundi(g.gap_to(m) / 55.0)), x, y + 48.0, 12.0, Color.WHITE)

func _paint_words(p: Pen) -> void:
	var line := 0.0
	for o in words:
		var pop := 1.0
		if o.t < 0.16:
			var q := o.t / 0.16 - 1.0
			pop = 1.0 + 2.7 * q * q * q + 1.7 * q * q
		pop *= clampf((o.ttl - o.t) / 0.13, 0.02, 1.0)
		var wide := Pen.word_width(o.text, o.size) + o.size * 0.4
		var x := w * 0.5
		var y := 0.0
		if o.fixed:
			y = ground * 0.42 + line + o.size * 0.5 - 8.0 * o.t
			line += o.size + 17.0
			pop *= minf(1.0, (w - 24.0) / wide)
		else:
			x = clampf(_sx(o.x), wide * 0.5 + 6.0, maxf(wide * 0.5 + 6.0, w - wide * 0.5 - 6.0))
			var q := clampf(o.t / o.ttl, 0.0, 1.0)
			y = gy - (o.h + o.up + 56.0 * (1.0 - pow(1.0 - q, 3.0))) * zoom
		p.push()
		p.move(x, y)
		p.size(pop, pop)
		p.word(o.text, 0.0, o.size * 0.5, o.size, o.color)
		p.pop()
	p.alpha = 1.0
