extends Control
## What you see and touch during a chase. Handles every finger itself, so
## one thumb can run while the other one jumps.

const Pen = preload("res://game/pen.gd")
const D = preload("res://game/data.gd")
const Chase = preload("res://game/chase.gd")
const Kit = preload("res://game/kit.gd")
const Board = preload("res://game/board.gd")

signal passed(who: Dictionary, left: int)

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
var _health := 6
var _combo := 1
var _bump := 0.0               ## the multiplier jumps when it changes: 1 up, -1 down
var _shown := 0.0              ## the score, counting up to where it is
var _stars := 0
var _star_t := 0.0
var _dark := StyleBoxFlat.new()
var _ahead: Array = []         ## everybody on the board, the lowest first
var _next := 0                 ## the one to beat now
var _next_t := 0.0
var purse := Vector2(380.0, 70.0)  ## where the treats are counted
var purse_bump := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.full(self)
	_dark.bg_color = D.INK
	_dark.set_corner_radius_all(20)
	visible = false

func start(game: Chase) -> void:
	g = game
	_health = g.health
	_combo = 1
	_bump = 0.0
	_shown = 0.0
	_stars = 1
	_star_t = 0.0
	_ahead = []
	_next = 0
	_next_t = 0.0
	if g.endless:
		_ahead = Board.rows()
		_ahead.reverse()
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
	if g.health != _health:
		if g.health < _health:
			_hit = 0.6
		_health = g.health
	if g.combo != _combo:
		_bump = 1.0 if g.combo > _combo else -1.0
		_combo = g.combo
	_bump = move_toward(_bump, 0.0, dt * 2.6)
	_shown = minf(g.score, lerpf(_shown, g.score, 1.0 - exp(-dt * 12.0)) + 1.0)
	_star_t = maxf(0.0, _star_t - dt)
	if not g.endless:
		# what it would be if you finished now
		var n := g.stars()
		if n > _stars:
			_star_t = 0.6
			Sound.play("star%d" % n)
		_stars = n
	_next_t = maxf(0.0, _next_t - dt)
	while _next < _ahead.size() and g.score > _ahead[_next].score:
		_next += 1
		_next_t = 0.6
		passed.emit(_ahead[_next - 1], _ahead.size() - _next)
	queue_redraw()

func _draw() -> void:
	if g == null:
		return
	var p := _pen
	var icons := Art.sheet("icons")
	p.begin(self)
	var top := Kit.safe_top + 10.0
	@warning_ignore("integer_division")
	var hearts := g.health_max / 2

	# hearts, by halves
	var lw := 16.0 + hearts * 27.0
	_slab(Rect2(10.0, top, lw, 40.0))
	for i in hearts:
		var left_ := clampi(g.health - i * 2, 0, 2)
		@warning_ignore("integer_division")
		var here := i == g.health / 2
		var k := 1.0
		if _hit > 0.0 and here:
			k += 0.6 * sin(_hit / 0.6 * PI)
		elif g.health <= 2 and left_ > 0:
			k += 0.14 * absf(sin(t * 7.0))         # the last heart beats
		var hx := 31.5 + i * 27.0
		p.img_at(icons, "life" if left_ == 2 else "life_off", hx, top + 20.0, k)
		if left_ == 1:
			_half(icons, hx, top + 20.0, k)

	# the race to the hole
	var m := g.target()
	var x0 := 10.0 + lw + 10.0
	var x1 := size.x - 68.0
	var near := false
	if m != null and is_finite(m.hole):
		near = (m.hole - m.x) < m.base * 3.0 and not m.boss
	_dark.bg_color = Color("a3241a") if near and fposmod(t, 0.4) < 0.2 else D.INK
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_style_box(_dark, Rect2(x0, top, x1 - x0, 40.0 if g.endless else 47.0))
	_dark.bg_color = D.INK
	var a := x0 + 22.0
	var b := x1 - 40.0
	draw_line(Vector2(a, top + 18.0), Vector2(b, top + 18.0), Color("59467a"), 6.0)
	p.img_at(icons, "den", x1 - 20.0, top + 21.0, 1.15)
	if m != null:
		var from := m.x0 - 420.0
		for o in g.mice:
			if not o.decoy and o != m and is_finite(o.hole):
				p.img_at(icons, "face_" + o.type, _along(o.x, from, m.hole, a, b), top + 16.0, 0.32)
		p.img_at(icons, "face_" + m.type, _along(m.x, from, m.hole, a, b), top + 16.0, 0.46 if not m.boss else 0.54)
		p.img_at(Art.sheet("thumbs"), "fur_" + String(Save.wear.fur), minf(_along(g.cat.x + 40.0, from, m.hole, a, b), _along(m.x, from, m.hole, a, b) - 9.0), top + 16.0, 0.47)

	if not g.endless:
		_pips(p, (a + b) * 0.5, b - a + 26.0, top + 38.0)

	# pause
	var ps := _spot("pause")
	p.disc(ps.x, ps.y + 3.0, 24.0, D.INK)
	p.disc(ps.x, ps.y, 24.0, D.INK)
	p.disc(ps.x, ps.y, 21.0, Kit.MILK)
	p.img_at(icons, "pause", ps.x, ps.y, 1.0)

	_second_row(p, icons, top + 48.0)
	if m != null and m.boss:
		_boss_bar(p, m, top + (132.0 if g.endless else 98.0))
	_pads(p, icons)

## One dot for every mouse: still to come, running, caught or gone.
func _pips(p: Pen, x: float, wide: float, y: float) -> void:
	var n := g.roster.size()
	if n == 0:
		return
	var step := minf(13.0, wide / n)
	for i in n:
		var e := g.roster[i]
		var at := x + (i - (n - 1) * 0.5) * step
		var r := 3.5
		var color := Color("6d5c92")
		match String(e.status):
			"caught": color = Color("7ddc6f")
			"gone": color = Kit.TOMATO
			"running":
				color = Color.WHITE
				r = 4.2 + 0.9 * sin(t * 8.0)
		if e.type == "gold" and e.status == "waiting":
			color = Color("b58a2e")
		p.oval(at, y, r, r, color)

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

## The left half of a heart.
func _half(icons: Art.Sheet, x: float, y: float, k: float) -> void:
	var src: Rect2 = icons.src["life"]
	var dst: Rect2 = icons.dst["life"]
	src.size.x *= 0.5
	dst.size.x *= 0.5
	draw_set_transform_matrix(Transform2D(0.0, Vector2(k, k), 0.0, Vector2(x, y)))
	draw_texture_rect_region(icons.tex, dst, src)

func _second_row(p: Pen, icons: Art.Sheet, y: float) -> void:
	# the score, and the stars it is worth so far
	var font := Art.text_black
	var points := D.comma(int(_shown))
	var pw := font.get_string_size(points, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	var stars := 0.0 if g.endless else 62.0
	_slab(Rect2(10.0, y, pw + 26.0 + stars, 36.0))
	_text(points, Vector2(23.0, y + 25.5), 21, Color.WHITE, font)
	if not g.endless:
		for i in 3:
			var on := i < _stars
			var pop := 1.0 + (0.8 * sin(_star_t / 0.6 * PI) if on and i == _stars - 1 else 0.0)
			p.img_at(icons, "star_on" if on else "star_off", 40.0 + pw + i * 20.0, y + 18.0, 0.78 * pop)
	var used := 10.0 + pw + 26.0 + stars + 8.0
	used += _badge(p, used, y)

	# treats and weight: on the right, or a row down when the leaderboard is there
	var money := D.fmt(g.treats)
	var kg := "%.1f kg" % D.kg_of(g.cat.fat)
	var tw := font.get_string_size(money, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var kw := font.get_string_size(kg, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var room := size.x - used - 12.0
	var full := g.endless or tw + kw + 74.0 < room
	var wide := tw + 52.0 + (kw + 22.0 if full else 0.0)
	var x := 10.0 if g.endless else size.x - 10.0 - wide
	var y2 := y + 41.0 if g.endless else y + 2.0
	_slab(Rect2(x, y2, wide, 32.0))
	purse = Vector2(x + 22.0, y2 + 16.0)
	p.img_at(Art.things, "treat", purse.x, purse.y, 0.95 * (1.0 + 0.45 * purse_bump))
	_text(money, Vector2(x + 41.0, y2 + 22.5), 18, Kit.BUTTER, font)
	if full:
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_line(Vector2(x + tw + 51.0, y2 + 8.0), Vector2(x + tw + 51.0, y2 + 24.0), Color("6d5c92"), 2.0)
		_text(kg, Vector2(x + tw + 61.0, y2 + 22.5), 18, Color.WHITE, font)
	if g.endless:
		_rival(p, y, font)

## The next one to beat on the leaderboard.
func _rival(p: Pen, y: float, font: Font) -> void:
	var s := "1st place!"
	var who := {}
	if _next < _ahead.size():
		who = _ahead[_next]
		s = D.comma(who.score)
	var sw := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var wide := sw + 60.0
	var x := size.x - wide - 10.0
	_slab(Rect2(x, y, wide, 36.0))
	var k := 1.0 + 0.5 * sin(_next_t / 0.6 * PI)
	if who.is_empty():
		p.img_at(Art.sheet("icons"), "trophy", x + 23.0, y + 18.0, 0.55 * k)
	elif who.rival:
		p.img_at(Art.sheet("icons"), who.icon, x + 23.0, y + 18.0, 0.46 * k)
	else:
		p.img_at(Art.sheet("thumbs"), "fur_" + String(who.fur), x + 23.0, y + 19.0, 0.52 * k)
	_text(s, Vector2(x + 45.0, y + 25.0), 18, Color.WHITE, font)
	# how close you are
	if not who.is_empty():
		var from: float = _ahead[_next - 1].score if _next > 0 else 0.0
		var q := clampf((g.score - from) / maxf(1.0, who.score - from), 0.0, 1.0)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_rect(Rect2(x + 14.0, y + 41.0, wide - 28.0, 5.0), Color(D.INK, 0.75))
		draw_rect(Rect2(x + 14.0, y + 41.0, (wide - 28.0) * q, 5.0), Kit.BUTTER)

## The multiplier, right behind the score. Returns how wide it is.
func _badge(p: Pen, x: float, y: float) -> float:
	var twice := g.double_t > 0.0
	var n := g.combo * (2 if twice else 1)
	if n < 2 and _bump >= 0.0:
		return 0.0
	var s := "x%d" % n
	var wide := Pen.word_width(s, 21.0) + 20.0
	var hot := clampf((g.combo - 1) / 9.0, 0.0, 1.0)
	var color := Kit.BUTTER.lerp(Kit.TOMATO, hot) if hot > 0.1 else Color("8fe3ff")
	if twice:
		color = Color("ffe14d") if fposmod(t, 0.3) < 0.15 else Color.WHITE
	elif _bump < 0.0:
		color = Color("8d86ab")
	var k := 1.0 + 0.4 * maxf(0.0, _bump) * absf(sin(_bump * 7.0)) + (0.05 * absf(sin(t * 6.0)) if hot > 0.6 else 0.0)
	var mid := Vector2(x + wide * 0.5, y + 18.0)
	if _bump < 0.0:
		mid.x += sin(t * 60.0) * 4.0 * -_bump
	draw_set_transform_matrix(Transform2D(-0.07, Vector2(k, k), 0.0, mid))
	var bg := _dark.bg_color
	_dark.bg_color = D.INK
	draw_style_box(_dark, Rect2(-wide * 0.5 - 3.0, -21.0, wide + 6.0, 42.0))
	_dark.bg_color = color
	draw_style_box(_dark, Rect2(-wide * 0.5, -18.0, wide, 36.0))
	_dark.bg_color = bg
	p.push()
	p.m = Transform2D(-0.07, Vector2(k, k), 0.0, mid)
	p.word(s, 0.0, 10.0, 21.0, Color.WHITE)
	p.pop()
	if twice:
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_rect(Rect2(x, y + 41.0, wide * g.double_t / Chase.DOUBLE_TIME, 5.0), Color("ffe14d"))
	return wide + 10.0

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
