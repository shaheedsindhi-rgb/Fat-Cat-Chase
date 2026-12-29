extends Node2D
## The cat at home: title screen, wardrobe mirror and the owner's visit.

const Pen = preload("res://game/pen.gd")
const D = preload("res://game/data.gd")
const CatArt = preload("res://game/cat_art.gd")
const Story = preload("res://game/story.gd")
const SHADE := Color(0.2, 0.08, 0.12, 0.3)

## How far down the screen the floor line is: on the title screen, above a
## panel, and during the owner's visit.
const FLOOR := {"home": 0.615, "dock": 0.4, "result": 0.42}

signal gift_given

var w := 450.0
var vh := 900.0
var t := 0.0
var mode := "home"
var floor_at := 0.675
var want_floor := 0.675
var wear: Dictionary = {}     ## clothes being tried on, or empty for the real ones
var fat := 0.12
var fat_v := 0.0
var fat_goal := -1.0          ## weight to show before dinner; -1 = the real one
var sy := 1.0
var sv := 0.0
var press := 0.0
var press_v := 0.0
var jig := Vector2.ZERO
var jig_v := Vector2.ZERO
var mood := "calm"
var mood_t := 0.0
var pet_t := 0.0
var nod := 0.0
var blink := 2.0
var owner_tier := -1          ## 0 to 3 while the owner is visiting
var owner_t := 0.0
var owner_x := 1.0
var given := false
var hearts: Array[Dictionary] = []

var _pen := Pen.new()
var _bits: Art.Sheet
var _room: Texture2D
var _window: Texture2D
var _window_id := ""
var _sky_at := 0.0


func _ready() -> void:
	_room = Art.picture("home/room")
	_bits = Art.sheet("home/bits")

func fit(size: Vector2) -> void:
	w = size.x
	vh = size.y
	place(mode)
	floor_at = want_floor

## home = title screen, dock = room for a panel below, result = owner's visit
func place(p_mode: String) -> void:
	mode = p_mode
	want_floor = FLOOR[mode]
	if mode != "result":
		owner_tier = -1

func pet() -> void:
	pet_t = 0.5
	sv -= 2.2
	jig_v.y -= 70.0
	press_v += 40.0
	nod = sin(t * 9.0) * 0.08

func feel(m: String, time: float) -> void:
	mood = m
	mood_t = time

func pop(text := "") -> void:
	if hearts.size() > 30:
		hearts.pop_front()
	hearts.append({"text": text, "x": randf_range(-50.0, 50.0), "y": randf_range(-200.0, -160.0), "vx": randf_range(-15.0, 15.0), "vy": randf_range(-95.0, -65.0), "t": 0.0})

func visit(tier: int) -> void:
	owner_tier = tier
	owner_t = 0.0
	owner_x = 1.0
	given = false

## Is this point on the cat?
func hits(pos: Vector2) -> bool:
	var y := floor_at * vh
	return absf(pos.x - w * 0.5) < 125.0 and pos.y < y + 60.0 and pos.y > y - 250.0

func _process(dt: float) -> void:
	if not visible:
		return
	dt = minf(dt, 0.05)
	t += dt
	floor_at = _to(floor_at, want_floor, 9.0, dt)
	fat_v += (((Save.fat if fat_goal < 0.0 else fat_goal) - fat) * 60.0 - fat_v * 8.0) * dt
	fat = clampf(fat + fat_v * dt, 0.0, 2.6)
	sv += ((1.0 - sy) * 240.0 - sv * 12.0) * dt
	sy = clampf(sy + sv * dt, 0.8, 1.16)
	press_v += (-press * 260.0 - press_v * 13.0) * dt
	press = clampf(press + press_v * dt, -2.0, 6.0)
	var soft := 0.35 + minf(1.4, fat)
	jig_v += (-jig * 200.0 - jig_v * 7.0) * dt
	jig = (jig + jig_v * dt).clamp(Vector2(-8.0, -8.0) * soft, Vector2(8.0, 8.0) * soft)
	mood_t -= dt
	pet_t -= dt
	blink -= dt
	if blink < -0.14:
		blink = randf_range(1.8, 5.0)
	nod = _to(nod, 0.0, 6.0, dt)
	for i in range(hearts.size() - 1, -1, -1):
		var h := hearts[i]
		h.t += dt
		h.x += h.vx * dt
		h.y += h.vy * dt
		if h.t > 1.1:
			hearts.remove_at(i)
	if owner_tier >= 0:
		owner_t += dt
		owner_x = _to(owner_x, 0.0, 7.0, dt)
		if not given and owner_t > 0.95:
			given = true
			sv -= 2.0
			press_v += 60.0
			jig_v.y -= 110.0
			feel("smug" if owner_tier == 0 else "happy", 99.0)
			gift_given.emit()
	queue_redraw()

static func _to(from: float, to: float, rate: float, dt: float) -> float:
	return to + (from - to) * exp(-rate * dt)

## The sky outside follows the clock on your phone.
func _sky() -> Texture2D:
	if t >= _sky_at:
		_sky_at = t + 10.0
		var hour: int = Time.get_datetime_dict_from_system().hour
		var id := "night" if hour < 5 or hour >= 20 else ("dawn" if hour < 8 else ("day" if hour < 17 else "dusk"))
		if id != _window_id:
			_window_id = id
			_window = Art.picture("home/window_" + id)
	return _window

func _draw() -> void:
	var p := _pen
	p.begin(self, Transform2D(0.0, Vector2(roundf(w * 0.5), roundf(floor_at * vh))))
	# room: 680 units wide, 700 above the floor and 520 below
	draw_set_transform_matrix(p.m)
	var spare := maxf(1.0, w / 680.0)
	draw_texture_rect(_room, Rect2(-340.0 * spare, -700.0, 680.0 * spare, 1220.0), false)
	draw_rect(Rect2(-w, -1500.0, w * 2.0, 801.0), Color("114b5a"))
	draw_texture_rect(_sky(), Rect2(53.0 - 40.0, -404.0 - 40.0, 200.0, 270.0), false)
	for i in 5:
		p.img_at(_bits, "frame_%d_%d" % [i, 1 if Save.beaten(i) else 0], -177.0 + (i % 3) * 66.0 + (33.0 if i > 2 else 0.0), -386.0 + (78.0 if i > 2 else 0.0))
	if mode != "result":
		_cheese(p)
	if mode == "home":
		_helpers(p)
	var visiting := owner_tier >= 0
	var off := -48.0 if visiting else 0.0
	if visiting:
		var happy := "oops" if owner_tier == 0 else "happy"
		p.img_at(_bits, "owner_%s_%d" % [happy, 1 if fposmod(t, 3.1) > 2.95 else 0], 142.0 + owner_x * w * 0.6, 22.0, 0.98, sin(t * 1.6) * 0.008)
	_scales(p, off)
	_cat(p, off, visiting)
	if visiting:
		_gift(p, off)
	for h in hearts:
		p.alpha = clampf((1.1 - h.t) * 3.0, 0.0, 1.0)
		if h.text == "":
			p.img_at(Art.things, "heart", off + h.x, h.y, 0.85)
		else:
			p.word(h.text, off + h.x, h.y, 19.0, Color("ffd84d"))
	p.alpha = 1.0

## The Golden Cheese on its table: whole until the story starts, then as
## much of it as you have won back. And once it's complete, well.
func _cheese(p: Pen) -> void:
	var n := 0
	for i in 5:
		if Save.beaten(i):
			n += 1
	if not Story.seen("start"):
		n = 5
	elif Story.seen("boss4"):
		n = 0
	p.push()
	p.move(minf(190.0, w * 0.5 - 43.0), 9.0)
	p.size(0.8, 0.8)
	p.img(_bits, "table")
	if n > 0:
		p.img_at(_bits, "gold_%d" % n, 0.0, -69.0)
		p.img(_bits, "dome")
	else:
		p.img(_bits, "crumbs")
	p.pop()

func _helpers(p: Pen) -> void:
	var half := w * 0.5
	var s := Art.sheet("cat/kittens")
	if Save.helpers.get("vacuum", 0) > 0:
		var x := sin(t * 0.35) * (half - 50.0)
		p.oval(x, 76.0, 26.0, 5.0, SHADE)
		p.img_at(Art.things, "vacuum", x, 64.0, 1.05)
	for i in mini(3, ceili(Save.helpers.get("kitten", 0) / 3.0)):
		var x: float = [-half + 52.0, half - 52.0, -half + 108.0][i]
		var hop := absf(sin(t * 2.2 + i * 2.0)) * 7.0 if sin(t * 0.7 + i * 3.0) > 0.0 else 0.0
		p.oval(x, 40.0 + i * 5.0, 23.0, 5.0, SHADE)
		var face := "happy" if hop > 1.0 else ("blink" if fposmod(t + i * 1.3, 3.0) > 2.85 else "calm")
		p.push()
		p.move(x, 38.0 + i * 5.0 - hop)
		p.size(-1.0 if x > 0.0 else 1.0, 1.0)
		p.img(s, "%s_sit_%s" % [["smoky", "calico", "snowball"][i], face])
		p.pop()

func _scales(p: Pen, off: float) -> void:
	p.img_at(_bits, "scales", off, 20.0)
	p.img_at(_bits, "plate", off, 20.0 + press)
	p.img_at(_bits, "dial", off, 42.0)
	var kg := D.kg_of(fat)
	var text := "%.1f" % kg
	var tall := 16.0 if kg < 10.0 else (14.0 if kg < 20.0 else 13.0)
	var wide := Pen.word_width(text, tall)
	var x := off - (wide + 17.0) * 0.5
	p.word(text, x + wide * 0.5, 53.0, tall, Color("ff5135"), false, 0.0)
	draw_set_transform_matrix(p.m)
	draw_string(Art.text_bold, Vector2(x + wide + 3.0, 53.0), "kg", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, D.INK)

func _cat(p: Pen, off: float, visiting: bool) -> void:
	var on: Dictionary = wear if not wear.is_empty() else Save.wear
	var o := CatArt.Look.new()
	o.fur = on.fur
	o.hat = on.hat
	o.face = on.face
	o.neck = on.neck
	o.fat = fat
	o.t = t
	o.sy = sy
	o.sx = 1.0 / sqrt(sy)
	o.jig = jig
	o.nod = nod + sin(t * 0.8) * 0.015
	o.lids = 1.0 - sin(PI * clampf(-blink / 0.14, 0.0, 1.0))
	o.mood = "happy" if pet_t > 0.0 else (mood if mood_t > 0.0 else "calm")
	if visiting and given and owner_tier > 0:
		o.paws_up = true
		if owner_t < 3.4:
			o.chomp = absf(sin(owner_t * 9.0)) * 0.9
	p.push()
	p.move(off, 14.0 + press)
	p.size(1.24, 1.24)
	CatArt.draw_sit(p, o)
	p.pop()

func _gift(p: Pen, off: float) -> void:
	var q := clampf((owner_t - 0.45) / 0.5, 0.0, 1.0)
	var rise := 1.0 - pow(1.0 - q, 3.0)
	if owner_tier > 0:
		p.alpha = clampf(q * 3.0, 0.0, 1.0)
		p.img_at(Art.sheet("icons"), D.REWARDS[owner_tier].id, off + 78.0, lerpf(-120.0, 6.0, rise), 1.75)
		p.alpha = 1.0
	# the near arm passes in front of the cat, to pat it or to set the dish down
	p.push()
	p.move(142.0 + owner_x * w * 0.6, 22.0)
	p.size(0.98, 0.98)
	var hand := Vector2(-66.0, -40.0 - 40.0 * (1.0 - q))
	var patting := owner_tier == 0 or given
	if patting:
		var tall := 1.24 * (54.0 + 16.0 * minf(1.0, fat) + 9.0 * maxf(0.0, fat - 1.0)) + 62.0
		hand = Vector2(-150.0 + fat * 4.0, -tall - 26.0 + sin(t * 9.0) * 5.0)
	var elbow := Vector2((-46.0 + hand.x) * 0.5 + 6.0, maxf(-118.0, hand.y) * 0.5 - 4.0)
	var arm := Pen.quad(Vector2(-44.0, -118.0), elbow, hand, 9)
	p.limb(arm, 27.0, Color("ffcb42"), 3.0)
	# light along the top of the sleeve, shade along the bottom
	var lit := PackedVector2Array()
	var dim := PackedVector2Array()
	var side := 0.0
	for i in range(1, arm.size()):
		var along := (arm[i] - arm[i - 1]).normalized()
		var up := Vector2(along.y, -along.x)
		if side == 0.0:
			side = 1.0 if up.dot(Vector2(-0.4, -1.0)) > 0.0 else -1.0
		lit.append(arm[i] + up * side * 6.4)
		dim.append(arm[i] - up * side * 7.0)
	p.stroke(dim, 8.0, Color("eab135"))
	p.stroke(lit, 4.6, Color("ffe68c"))
	p.img_at(_bits, "hand_pat" if patting else "hand_hold", hand.x, hand.y)
	p.pop()
