extends Control
## What you see and touch during a chase. Handles every finger itself, so
## one thumb can run while the other one jumps.

const Pen = preload("res://game/pen.gd")
const D = preload("res://game/data.gd")
const Chase = preload("res://game/chase.gd")
const Kit = preload("res://game/kit.gd")

signal run_tap(pos: Vector2)
signal jump_tap
signal slam_tap
signal toy_tap
signal pause_tap

var g: Chase
var active := false            ## taking input
var show_jump := true
var show_toy := true
var nudge := ""                ## pad to wiggle in a lesson: "run", "jump" or "toy"
var holding := 0               ## fingers resting on the run area
var t := 0.0
var _pen := Pen.new()
var _fingers: Dictionary = {}  ## finger -> {pad, pos, at, jumped}
var _press: Dictionary = {"run": 0.0, "jump": 0.0, "toy": 0.0}
var _no := 0.0
var _hit := 0.0
var _lives := 3
var _dark := StyleBoxFlat.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.full(self)
	_dark.bg_color = D.INK
	_dark.set_corner_radius_all(20)
	visible = false

func start(game: Chase) -> void:
	g = game
	_lives = g.lives
	_fingers.clear()
	holding = 0
	nudge = ""
	t = 0.0
	visible = true
	queue_redraw()

func stop() -> void:
	g = null
	active = false
	visible = false
	_fingers.clear()
	holding = 0

func refuse_toy() -> void:
	_no = 0.25

# ---------------- where things are ----------------

func _spot(pad: String) -> Vector2:
	var y := size.y - Kit.safe_bottom
	var left: bool = Save.settings.swap
	match pad:
		"run": return Vector2(size.x * 0.5, y - 106.0)
		"jump": return Vector2(size.x - 64.0 if left else 64.0, y - 84.0)
		"toy": return Vector2(64.0 if left else size.x - 64.0, y - 84.0)
	return Vector2(size.x - 34.0, Kit.safe_top + 30.0)

func _pad_at(pos: Vector2) -> String:
	if pos.distance_to(_spot("pause")) < 34.0:
		return "pause"
	if show_jump and pos.distance_to(_spot("jump")) < 64.0:
		return "jump"
	if show_toy and pos.distance_to(_spot("toy")) < 64.0:
		return "toy"
	return "run"


# ---------------- touch and keys ----------------

func _input(event: InputEvent) -> void:
	if not active or g == null:
		return
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		if touch.pressed:
			var pad := _pad_at(touch.position)
			_fingers[touch.index] = {"pad": pad, "pos": touch.position, "at": t, "jumped": false}
			_press_pad(pad, touch.position)
		else:
			_fingers.erase(touch.index)
		_count()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event
		var f: Dictionary = _fingers.get(drag.index, {})
		# a quick flick up also jumps, a quick flick down drops the cat fast
		if not f.is_empty() and f.pad in ["run", "jump"] and not f.jumped and t - f.at < 0.28 and show_jump:
			var up: float = f.pos.y - drag.position.y
			if up > 58.0 and f.pad == "run":
				f.jumped = true
				_press_pad("jump", drag.position)
			elif up < -58.0:
				f.jumped = true
				slam_tap.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE, KEY_RIGHT, KEY_D, KEY_ENTER: _press_pad("run", _spot("run"))
			KEY_UP, KEY_W: _press_pad("jump", Vector2.ZERO)
			KEY_DOWN, KEY_S: slam_tap.emit()
			KEY_F, KEY_E, KEY_X: _press_pad("toy", Vector2.ZERO)
			KEY_P: pause_tap.emit()

func _count() -> void:
	holding = 0
	for i: int in _fingers:
		if _fingers[i].pad == "run":
			holding += 1

func _press_pad(pad: String, pos: Vector2) -> void:
	match pad:
		"pause": pause_tap.emit()
		"jump":
			if show_jump:
				_press.jump = 1.0
				jump_tap.emit()
		"toy":
			if show_toy:
				_press.toy = 1.0
				toy_tap.emit()
		_:
			_press.run = 1.0
			run_tap.emit(pos)

func release_all() -> void:
	_fingers.clear()
	holding = 0


# ---------------- drawing ----------------

func _process(dt: float) -> void:
	if g == null:
		return
	t += dt
	for k: String in _press:
		_press[k] = maxf(0.0, _press[k] - dt * 9.0)
	_no = maxf(0.0, _no - dt)
	_hit = maxf(0.0, _hit - dt)
	if g.lives != _lives:
		if g.lives < _lives:
			_hit = 0.5
		_lives = g.lives
	queue_redraw()

func _draw() -> void:
	if g == null:
		return
	var p := _pen
	var icons := Art.sheet("icons")
	p.begin(self)
	var top := Kit.safe_top + 10.0
	var hearts := maxi(g.start_lives, g.lives)

	# lives
	var lw := 16.0 + hearts * 27.0
	_slab(Rect2(10.0, top, lw, 40.0))
	for i in hearts:
		var on := i < g.lives
		var k := 1.0 + (0.6 * sin(_hit / 0.5 * PI) if not on and i == g.lives and _hit > 0.0 else 0.0)
		p.img_at(icons, "life" if on else "life_off", 31.5 + i * 27.0, top + 20.0, k)

	# the race to the hole
	var m := g.target()
	var x0 := 10.0 + lw + 10.0
	var x1 := size.x - 68.0
	var near := false
	if m != null and is_finite(m.hole):
		near = (m.hole - m.x) < m.base * 3.0 and not m.boss
	_dark.bg_color = Color("a3241a") if near and fposmod(t, 0.4) < 0.2 else D.INK
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_style_box(_dark, Rect2(x0, top, x1 - x0, 40.0))
	_dark.bg_color = D.INK
	var a := x0 + 22.0
	var b := x1 - 40.0
	draw_line(Vector2(a, top + 20.0), Vector2(b, top + 20.0), Color("59467a"), 7.0)
	p.img_at(icons, "den", x1 - 20.0, top + 20.0, 1.15)
	if m != null:
		var from := m.x0 - 420.0
		for o in g.mice:
			if not o.decoy and o != m and is_finite(o.hole):
				p.img_at(icons, "face_" + o.type, _along(o.x, from, m.hole, a, b), top + 20.0, 0.34)
		p.img_at(icons, "face_" + m.type, _along(m.x, from, m.hole, a, b), top + 20.0, 0.5 if not m.boss else 0.56)
		p.img_at(Art.sheet("thumbs"), "fur_" + String(Save.wear.fur), minf(_along(g.cat.x + 40.0, from, m.hole, a, b), _along(m.x, from, m.hole, a, b) - 9.0), top + 20.0, 0.5)

	# pause
	var ps := _spot("pause")
	p.disc(ps.x, ps.y + 3.0, 24.0, D.INK)
	p.disc(ps.x, ps.y, 24.0, D.INK)
	p.disc(ps.x, ps.y, 21.0, Kit.MILK)
	p.img_at(icons, "pause", ps.x, ps.y, 1.0)

	_second_row(p, icons, top + 48.0)
	if m != null and m.boss:
		_boss_bar(p, m, top + 104.0)
	_pads(p, icons)

static func _along(x: float, from: float, to: float, a: float, b: float) -> float:
	return lerpf(a, b, clampf((x - from) / maxf(1.0, to - from), 0.0, 1.0))

func _slab(r: Rect2) -> void:
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_style_box(_dark, r)

func _text(s: String, at: Vector2, size_: int, color: Color, font: Font, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		at.x -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x * 0.5
	draw_string(font, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, color)

func _second_row(p: Pen, icons: Art.Sheet, y: float) -> void:
	var money := D.fmt(g.treats)
	var tw := Art.text_black.get_string_size(money, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
	_slab(Rect2(10.0, y, tw + 58.0, 36.0))
	p.img_at(Art.things, "treat", 34.0, y + 18.0, 1.05)
	_text(money, Vector2(55.0, y + 25.0), 19, Kit.BUTTER, Art.text_black)
	var kg := "%.1f kg" % D.kg_of(g.cat.fat)
	var kw := Art.text_black.get_string_size(kg, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	_slab(Rect2(10.0, y + 41.0, kw + 26.0, 32.0))
	_text(kg, Vector2(23.0, y + 63.0), 18, Color.WHITE, Art.text_black)
	if g.endless:
		var s := "%d caught" % g.caught
		var sw := Art.text_black.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		_slab(Rect2(size.x - sw - 36.0, y, sw + 26.0, 36.0))
		_text(s, Vector2(size.x - sw - 23.0, y + 25.0), 19, Color.WHITE, Art.text_black)
		return
	# who is still to come
	var per := mini(8, int((size.x - tw - 100.0) / 30.0))
	var n := g.roster.size()
	for i in n:
		var e := g.roster[i]
		@warning_ignore("integer_division")
		var row := i / per
		var in_row := mini(per, n - row * per)
		var at := Vector2(size.x - 26.0 - (in_row - 1 - i % per) * 30.0, y + 17.0 + row * 33.0)
		var tint := Color.WHITE
		if e.status == "waiting":
			tint = Color(0.55, 0.5, 0.66)
		elif e.status == "gone":
			tint = Color(0.5, 0.32, 0.34)
		if e.status == "running":
			at.y -= absf(sin(t * 6.0)) * 4.0
		p.img_at(icons, "face_" + String(e.type), at.x, at.y, 0.42, 0.0, tint)
		if e.status == "caught" or e.status == "gone":
			p.oval(at.x + 9.0, at.y + 9.0, 7.5, 7.5, D.INK)
			p.oval(at.x + 9.0, at.y + 9.0, 5.6, 5.6, Color("7ddc6f") if e.status == "caught" else Kit.TOMATO)

func _boss_bar(p: Pen, m: Chase.Mouse, y: float) -> void:
	var name_: String = D.MICE[m.type].name if not m.pilot else "Tiny pilot"
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var wide := Art.text_black.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
	var at := Vector2(size.x * 0.5 - wide * 0.5, y + 14.0)
	draw_string_outline(Art.text_black, at, name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 10, D.INK)
	draw_string(Art.text_black, at, name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color.WHITE)
	var w := minf(330.0, size.x - 90.0)
	var x := size.x * 0.5 - w * 0.5
	_slab(Rect2(x, y + 22.0, w, 24.0))
	var cell := (w - 10.0) / m.hp0
	for i in m.hp0:
		var full := i < m.hp
		p.rect(x + 5.0 + i * cell + 1.0, y + 27.0, cell - 2.0, 14.0, (Color.WHITE if m.hurt > 0.2 and i == m.hp else Kit.TOMATO) if full or (m.hurt > 0.2 and i == m.hp) else Color("5a2438"))

func _pads(p: Pen, icons: Art.Sheet) -> void:
	# run: a paw with the zoomies ring round it
	var c := _spot("run")
	var down: float = _press.run
	var wob := 1.0 + (0.1 * absf(sin(t * 6.0)) if nudge == "run" else 0.0)
	var zoomy := g.zooming()
	p.disc(c.x, c.y + 7.0, 76.0 * wob, D.INK)
	p.disc(c.x, c.y, 76.0 * wob, D.INK)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_arc(c, 65.0 * wob, 0.0, TAU, 48, Color("5b4680"), 13.0, true)
	var full := g.cat.zoom_t / g.stats.zoom_time if zoomy else g.cat.zoom / 100.0
	if full > 0.004:
		draw_arc(c, 65.0 * wob, -PI * 0.5, -PI * 0.5 + TAU * minf(1.0, full), 48, (Color("ffe14d") if fposmod(t, 0.16) < 0.08 else Color.WHITE) if zoomy else Kit.TOMATO, 13.0, true)
	p.disc(c.x, c.y, 57.0 * wob, D.INK)
	p.disc(c.x, c.y, 53.0 * wob, Color("ffe37a") if down > 0.3 else Kit.BUTTER)
	p.img_at(icons, "pawbig", c.x, c.y + 2.0, 2.9 * wob * (1.0 - 0.13 * down))
	_tag("RUN", c + Vector2(0.0, 82.0))
	if show_jump:
		c = _spot("jump")
		down = _press.jump
		wob = 1.0 + (0.16 * absf(sin(t * 7.0)) if nudge == "jump" else 0.0)
		p.disc(c.x, c.y + 6.0, 47.0 * wob, D.INK)
		p.disc(c.x, c.y + 5.0 * down, 47.0 * wob, D.INK)
		p.disc(c.x, c.y + 5.0 * down, 43.0 * wob, Color("8fe3ff"))
		p.img_at(icons, "jump", c.x, c.y + 5.0 * down, 2.1 * wob)
		_tag("JUMP", c + Vector2(0.0, 55.0))
	if show_toy:
		c = _spot("toy")
		if _no > 0.0:
			c.x += sin(_no * 60.0) * 5.0
		down = _press.toy
		var ready := g.charge >= 1.0 and g.stats.toy
		wob = 1.0 + (0.16 * absf(sin(t * 7.0)) if nudge == "toy" else (0.05 * absf(sin(t * 4.5)) if ready else 0.0))
		p.disc(c.x, c.y + 6.0, 47.0 * wob, D.INK)
		p.disc(c.x, c.y + 5.0 * down, 47.0 * wob, D.INK)
		var mid := c + Vector2(0.0, 5.0 * down)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_arc(mid, 39.5 * wob, 0.0, TAU, 40, Color("5b4680"), 8.0, true)
		if g.stats.toy and g.charge > 0.004:
			draw_arc(mid, 39.5 * wob, -PI * 0.5, -PI * 0.5 + TAU * g.charge, 40, Kit.BUTTER, 8.0, true)
		p.disc(mid.x, mid.y, 35.0 * wob, Kit.MILK if ready else Color("d8cbb4"))
		p.img_at(icons, g.toy, mid.x, mid.y, 1.02 * wob, 0.0, Color.WHITE if ready else Color(1, 1, 1, 0.45))
		if not g.stats.toy:
			draw_line(mid + Vector2(-26.0, 26.0), mid + Vector2(26.0, -26.0), Kit.TOMATO, 7.0, true)
		_tag("NO TOYS" if not g.stats.toy else "TOY", c + Vector2(0.0, 55.0))

func _tag(s: String, at: Vector2) -> void:
	var w := Art.text_black.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	_slab_small(Rect2(at.x - w * 0.5 - 9.0, at.y - 11.0, w + 18.0, 23.0))
	_text(s, at + Vector2(0.0, 5.5), 15, Color.WHITE, Art.text_black, HORIZONTAL_ALIGNMENT_CENTER)

func _slab_small(r: Rect2) -> void:
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_dark.set_corner_radius_all(10)
	draw_style_box(_dark, r)
	_dark.set_corner_radius_all(20)
