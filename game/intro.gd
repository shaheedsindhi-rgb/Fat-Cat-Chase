extends Control
## Shadrack Games. Two eyes in the dark, a snap of the fingers, and there he
## is. Tap to skip. The times match sound/shadrack.wav (tools: bake_jingle.py).

signal done

const Pen = preload("res://game/pen.gd")
const Kit = preload("res://game/kit.gd")
const NAME := "Shadrack Games"
const DARK := Color("150c26")
const NIGHT := Color("21143d")
const HALO := Color("45297f")
const LIGHTS := 1.15
const LETTERS := 1.5
const TAIL := 1.92
const GAMES := 2.28
const GLEAM := 2.62
const LENGTH := 3.6

var t := -0.15                ## a breath for the phone to finish loading
var _pen := Pen.new()
var _fox: Art.Sheet
var _over := false
var _sung := false
var _clock := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	Kit.full(self)
	_fox = Art.sheet("intro/fox")

func _process(dt: float) -> void:
	var now := Time.get_ticks_msec()
	var real := (now - _clock) * 0.001
	_clock = now
	# a slow first frame must not swallow the beginning; from there on a slow
	# phone skips frames, so that he keeps time with his music
	t += minf(dt, 0.05) if t < 0.0 else clampf(real, minf(dt, 0.05), 0.4)
	if not _sung and t >= 0.0:
		_sung = true
		Sound.play("shadrack")
	if t > LENGTH:
		finish()
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and t > 0.25:
		finish()

func finish() -> void:
	if not _over:
		_over = true
		done.emit()

## Where he is, for the circle that closes on him.
func middle() -> Vector2:
	return Vector2(size.x * 0.5, size.y * 0.5 - 70.0 * _zoom())

func _zoom() -> float:
	return minf(1.25, minf((size.x - 26.0) / 440.0, size.y / 620.0))


# ---------------- easing ----------------

static func _part(from: float, long: float, now: float) -> float:
	return clampf((now - from) / long, 0.0, 1.0)

## Shoots past the end a little and comes back.
static func _back(q: float, much := 1.7) -> float:
	var r := q - 1.0
	return 1.0 + (much + 1.0) * r * r * r + much * r * r

static func _out(q: float) -> float:
	return 1.0 - pow(1.0 - q, 3.0)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), DARK)
	var k := _zoom()
	var p := _pen
	p.begin(self, Transform2D(0.0, Vector2(k, k), 0.0, middle()))
	if t < LIGHTS:
		_eyes(p)
		return
	_stage(p)
	_him(p)
	# he rises out of the dark, so nobody sees where the jacket ends
	var night := DARK.lerp(NIGHT, minf(1.0, _part(LIGHTS, 0.2, t)))
	var far := size.x / k
	p.fade_rect(-far, 128.0, far * 2.0, 70.0, Color(night, 0.0), night)
	p.rect(-far, 197.0, far * 2.0, size.y / k, night)
	_name(p)
	_gleam(p)
	var flash := 1.0 - _part(LIGHTS, 0.22, t)
	if flash > 0.0:
		draw_set_transform_matrix(Transform2D.IDENTITY)
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.97, 0.9, 0.75 * flash * flash))
	var a := _part(GAMES + 0.25, 0.4, t)
	if a > 0.0:
		draw_set_transform_matrix(Transform2D.IDENTITY)
		var line := "© %d %s" % [2026, NAME]
		var wide := Art.text_bold.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		draw_string(Art.text_bold, Vector2((size.x - wide) * 0.5, size.y - 26.0 - Kit.safe_bottom), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.74, 0.66, 0.92, 0.85 * a))

## Left, right, and then straight at you.
func _eyes(p: Pen) -> void:
	if t < 0.22:
		return
	var id := "eyes_mid"
	if t > 0.95:
		id = "eyes_sly"
	elif t > 0.76:
		id = "eyes_mid"
	elif t > 0.52:
		id = "eyes_right"
	elif t > 0.34:
		id = "eyes_left"
	var open := _out(_part(0.22, 0.12, t))
	if t > 0.9 and t < 0.96:
		open = 0.12
	p.img_at(Art.bits, "glow", 0.0, -8.0, 2.3, 0.0, Color(0.2, 0.75, 0.7, 0.16 * open))
	p.push()
	p.move(0.0, -8.0)
	p.size(1.0, open)
	p.move(0.0, 8.0)
	p.img(_fox, id)
	p.pop()

## The light behind him.
func _stage(p: Pen) -> void:
	var q := _back(_part(LIGHTS, 0.34, t), 2.2)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_rect(Rect2(Vector2.ZERO, size), DARK.lerp(NIGHT, minf(1.0, q)))
	p.disc(0.0, 18.0, 178.0 * q, Color("2f1c5a"))
	p.disc(0.0, 18.0, 156.0 * q, HALO)

func _him(p: Pen) -> void:
	var up := _back(_part(LIGHTS, 0.3, t), 2.6)
	var still := t - LIGHTS
	var breathe := sin(still * 3.0) * 1.2
	p.push()
	p.move(0.0, (1.0 - up) * 46.0)
	p.push()
	p.move(0.0, 210.0)
	p.size(1.0, 1.0 + breathe * 0.004)
	p.move(0.0, -210.0)
	p.img(_fox, "body")
	p.pop()
	# the shades drop onto his nose, and then he looks over them
	var drop := _part(LIGHTS + 0.12, 0.19, t)
	var land := LIGHTS + 0.31
	var slide := _back(_part(1.8, 0.24, t), 2.0)
	var hit := exp(-(t - land) * 13.0) * sin((t - land) * 34.0) if t > land else 0.0
	p.push()
	p.move(0.0, 80.0)
	p.turn(-0.055 * slide + sin(still * 2.2) * 0.008)
	p.move(0.0, -80.0 + breathe + hit * 5.0)
	var face := "head_calm" if t < 1.72 else "head_sly"
	if t > GLEAM + 0.1 and t < GLEAM + 0.42:
		face = "head_wink"
	p.img(_fox, face)
	if drop > 0.0:
		var y := lerpf(-260.0, 0.0, drop * drop) + 35.0 * slide - hit * 4.0
		var shine := clampi(int(_part(1.5, 0.3, t) * 8.0), 0, 7) if t < 2.2 else clampi(int(_part(GLEAM - 0.1, 0.32, t) * 8.0), 0, 7)
		p.push()
		p.move(0.0, y)
		p.turn((1.0 - drop) * 0.5)
		p.img(_fox, "shades_%d" % shine)
		p.pop()
	p.pop()
	p.pop()

func _name(p: Pen) -> void:
	# the tail swings out under the name
	var sweep := _part(TAIL, 0.42, t)
	if sweep > 0.0:
		p.push()
		p.move(176.0, 258.0 + (1.0 - _out(sweep)) * -16.0)
		p.turn((1.0 - _back(sweep, 2.0)) * -0.22)
		p.size(maxf(0.02, _back(sweep, 1.1)), 1.0)
		p.move(-176.0, 0.0)
		p.img(_fox, "tail")
		p.pop()
	for part: String in ["edge", "face"]:
		for i in 8:
			var q := _part(LETTERS + i * 0.045 - 0.05, 0.16, t)
			if q <= 0.0:
				continue
			var mid: Vector2 = _fox.dst["face_%d" % i].get_center()
			var big := lerpf(2.1, 1.0, _back(q, 1.2))
			p.push()
			p.move(mid.x, 212.0 + mid.y)
			p.size(big, big)
			p.move(-mid.x, -mid.y)
			p.alpha = minf(1.0, q * 2.5)
			p.img(_fox, "%s_%d" % [part, i])
			p.pop()
	p.alpha = 1.0
	var pop := _part(GAMES - 0.04, 0.26, t)
	if pop > 0.0:
		var s := _back(pop, 2.4)
		p.push()
		p.move(12.0, 253.0)
		p.size(s, s)
		p.move(0.0, 13.0)
		p.img(_fox, "games")
		p.pop()
	# paws over the top edge
	var slap := _part(1.84, 0.14, t)
	if slap > 0.0:
		for side: float in [-1.0, 1.0]:
			p.push()
			p.move(124.0 * side, 128.0 + (1.0 - _out(slap)) * 34.0)
			p.size(-side * (1.0 + 0.2 * (1.0 - slap)), 1.0 + 0.2 * (1.0 - slap))
			p.img(_fox, "paw")
			p.pop()

func _gleam(p: Pen) -> void:
	var q := _part(GLEAM - 0.04, 0.55, t)
	if q <= 0.0 or q >= 1.0:
		return
	var s := sin(q * PI)
	p.img_at(Art.bits, "glow", 66.0, 14.0, 0.7 * s, 0.0, Color(1, 1, 1, 0.8))
	p.img_at(_fox, "gleam", 66.0, 14.0, 1.25 * s, q * 0.9)
