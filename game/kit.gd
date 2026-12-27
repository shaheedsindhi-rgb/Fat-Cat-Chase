extends RefCounted
## Buttons, panels, headings and other pieces the menus are made of.

const INK := Color("2a1a3e")
const MILK := Color("fffaf0")
const PAPER := Color("fff1d2")
const BUTTER := Color("ffcf3f")
const TOMATO := Color("ff5135")
const SEA := Color("12818a")
const RIM := Color("1c98a1")
const DEEP := Color("0d3d4a")
const SEA_DARK := Color("0e6b76")
const SOFT := Color("4b3a5e")
const GREEN := Color("8fdc85")
const FAINT := Color("efe4cb")

static var safe_top := 0.0
static var safe_bottom := 0.0


## A fat, pressable button. Put anything inside `body`.
class Chunky extends BaseButton:
	var body: MarginContainer
	var color := MILK
	var radius := 18
	var drop := 5.0
	var ring := Color.TRANSPARENT     ## coloured inner ring for "chosen"
	var hops := false                 ## bounces gently to be noticed
	var quiet := false                ## makes no click of its own
	var _lift := 0.0
	var _t := 0.0
	var _style := StyleBoxFlat.new()
	var _shadow := StyleBoxFlat.new()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS
		focus_mode = Control.FOCUS_NONE
		body = MarginContainer.new()
		body.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(body)
		pad(14, 8)
		body.minimum_size_changed.connect(update_minimum_size)
		button_down.connect(_press)
		button_up.connect(_refresh)

	func _ready() -> void:
		set_process(hops)

	func _process(dt: float) -> void:
		_t += dt
		_lift = -absf(sin(_t * 3.2)) * 6.0 if not is_pressed() else 0.0
		_refresh()

	func _press() -> void:
		if not quiet:
			Sound.play("click")
		_refresh()

	func pad(side: int, updown: int) -> Chunky:
		body.add_theme_constant_override("margin_left", side)
		body.add_theme_constant_override("margin_right", side)
		body.add_theme_constant_override("margin_top", updown)
		body.add_theme_constant_override("margin_bottom", updown)
		return self

	func _get_minimum_size() -> Vector2:
		return body.get_combined_minimum_size() + Vector2(0.0, drop)

	func paint(c: Color) -> void:
		color = c
		queue_redraw()

	func _refresh() -> void:
		_arrange()
		queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			_arrange()
		elif what == NOTIFICATION_SCROLL_BEGIN:
			_refresh.call_deferred()

	func _down() -> float:
		return drop - 1.0 if drop > 0.0 and is_pressed() and not disabled else _lift

	func _arrange() -> void:
		body.position = Vector2(0.0, _down())
		body.size = Vector2(size.x, size.y - drop)

	func _draw() -> void:
		var d := _down()
		var edge := INK if not disabled else Color("7d7389")
		_shadow.bg_color = edge
		_shadow.set_corner_radius_all(radius)
		if drop > 0.0:
			draw_style_box(_shadow, Rect2(0.0, drop, size.x, size.y - drop))
		_style.bg_color = color if not disabled else Color("d9d2c6")
		_style.border_color = edge
		_style.set_border_width_all(3)
		_style.set_corner_radius_all(radius)
		_style.anti_aliasing_size = 0.7
		draw_style_box(_style, Rect2(0.0, d, size.x, size.y - drop))
		if ring.a > 0.0:
			_shadow.bg_color = Color.TRANSPARENT
			_shadow.border_color = ring
			_shadow.set_border_width_all(4)
			_shadow.set_corner_radius_all(maxi(0, radius - 3))
			draw_style_box(_shadow, Rect2(3.0, d + 3.0, size.x - 6.0, size.y - drop - 6.0))
			_shadow.set_border_width_all(0)


## A heading in the fat lettering.
class Heading extends Control:
	const Pen = preload("res://game/pen.gd")
	var text := ""
	var tall := 32.0
	var color := Color.WHITE
	var align := 0.0                  ## 0 left, 0.5 centre
	var fat := false
	var _pen := Pen.new()

	func _init(p_text: String, p_tall: float, p_color: Color, p_align: float) -> void:
		text = p_text
		tall = p_tall
		color = p_color
		align = p_align
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _get_minimum_size() -> Vector2:
		return Vector2(0.0, tall * 1.62)

	func set_text(s: String) -> void:
		text = s
		queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			queue_redraw()

	func _draw() -> void:
		_pen.begin(self)
		var wide := Pen.word_width(text, tall) + tall * 0.34
		var k := minf(1.0, size.x / maxf(1.0, wide))
		_pen.move(lerpf(wide * k * 0.5, size.x * 0.5, align * 2.0), size.y * 0.5)
		_pen.size(k, k)
		_pen.word(text, 0.0, tall * 0.64, tall, color, fat)


## A mouse running on the spot, for the book of mice.
class Runner extends Control:
	const Pen = preload("res://game/pen.gd")
	const MouseArt = preload("res://game/mouse_art.gd")
	var type := "squeak"
	var tag := "run"
	var pace := 2.1            ## rounds a second
	var zoom := 1.0
	var _t := 0.0
	var _pen := Pen.new()
	var _back := StyleBoxFlat.new()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_back.bg_color = Color("8fd3d6")
		_back.border_color = INK
		_back.set_border_width_all(3)
		_back.set_corner_radius_all(18)

	func _process(dt: float) -> void:
		_t += dt
		queue_redraw()

	func _draw() -> void:
		var s := Art.sheet("mice/" + type)
		draw_style_box(_back, Rect2(Vector2.ZERO, size))
		_pen.begin(self, Transform2D(0.0, Vector2(zoom, zoom), 0.0, Vector2(size.x * 0.5, size.y - 26.0)))
		_pen.oval(0.0, 2.0, 44.0, 6.0, Color(0.12, 0.055, 0.2, 0.28))
		MouseArt.figure(_pen, type, s.loop(tag, _t * pace), _t)


static func style(bg: Color, radius := 18, border := 3, edge := INK) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(border)
	s.set_corner_radius_all(radius)
	s.anti_aliasing_size = 0.7
	return s

static func label(text: String, size := 18, color := INK, weight := 1, align := HORIZONTAL_ALIGNMENT_LEFT, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	var s := LabelSettings.new()
	s.font = [Art.text, Art.text_bold, Art.text_black][weight]
	s.font_size = size
	s.font_color = color
	s.line_spacing = -1.0
	l.label_settings = s
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func icon(id: String, size := 40.0, sheet := "icons") -> TextureRect:
	var r := TextureRect.new()
	r.texture = Art.icon(id, sheet)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(size, size)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func hbox(gap := 10) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override("separation", gap)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

static func vbox(gap := 10) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", gap)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

static func gap(grow := true) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if grow:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c

static func margin(child: Control, left: float, top := -1.0, right := -1.0, bottom := -1.0) -> MarginContainer:
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", int(left))
	m.add_theme_constant_override("margin_top", int(left if top < 0.0 else top))
	m.add_theme_constant_override("margin_right", int(left if right < 0.0 else right))
	m.add_theme_constant_override("margin_bottom", int((left if top < 0.0 else top) if bottom < 0.0 else bottom))
	if child != null:
		m.add_child(child)
	return m

static func panel(child: Control, bg := PAPER, radius := 18, pad := 14.0) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.add_theme_stylebox_override("panel", style(bg, radius))
	if child != null:
		p.add_child(margin(child, pad))
	return p

## A plain text button: "pri" red, "sec" yellow, "plain" white.
static func button(text: String, kind := "plain", size := 19, small := "") -> Chunky:
	var b := Chunky.new()
	b.color = {"pri": TOMATO, "sec": BUTTER, "plain": MILK}[kind]
	b.custom_minimum_size.y = 62.0
	var ink := Color.WHITE if kind == "pri" else INK
	var v := vbox(-2)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(label(text, size, ink, 2, HORIZONTAL_ALIGNMENT_CENTER))
	if small != "":
		v.add_child(label(small, 16, ink, 1, HORIZONTAL_ALIGNMENT_CENTER))
	b.body.add_child(v)
	b.tooltip_text = ""
	return b

## A box to type a name in.
static func edit(text: String, hint: String, most: int) -> LineEdit:
	var e := LineEdit.new()
	e.text = text
	e.placeholder_text = hint
	e.max_length = most
	e.context_menu_enabled = false
	e.caret_blink = true
	e.alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.custom_minimum_size.y = 62.0
	e.add_theme_font_override("font", Art.text_black)
	e.add_theme_font_size_override("font_size", 27)
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("font_placeholder_color", Color(INK, 0.4))
	e.add_theme_color_override("caret_color", TOMATO)
	e.add_theme_constant_override("caret_width", 3)
	for id in ["normal", "focus"]:
		var s := style(Color.WHITE, 16, 3, INK if id == "normal" else TOMATO)
		s.set_content_margin_all(10.0)
		e.add_theme_stylebox_override(id, s)
	return e

static func round_button(id: String, size := 52.0) -> Chunky:
	var b := Chunky.new()
	b.radius = int(size * 0.5)
	b.drop = 4.0
	b.custom_minimum_size = Vector2(size, size + 4.0)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pad(6, 6)
	b.body.add_child(icon(id, size - 18.0))
	return b

## The treat counter. Keep the label to update it.
static func pill(text: String, id := "treat") -> Array:
	var l := label(text, 20, BUTTER, 2)
	var h := hbox(5)
	h.add_child(icon("treat", 30.0, "things") if id == "treat" else icon(id, 28.0))
	h.add_child(l)
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.add_theme_stylebox_override("panel", style(INK, 22, 0))
	p.add_child(margin(h, 9, 6, 15, 6))
	return [p, l]

static func heading(text: String, tall := 32.0, color := Color.WHITE, align := 0.0) -> Heading:
	var h := Heading.new(text.to_upper(), tall, color, align)
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return h

static func stars_row(n: int, size := 24.0) -> HBoxContainer:
	var h := hbox(-3)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		h.add_child(icon("star_on" if i < n else "star_off", size))
	return h

## A price on a button: number plus biscuit.
static func price(n: float, size := 18) -> HBoxContainer:
	var h := hbox(3)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(icon("treat", size + 6.0, "things"))
	h.add_child(label(preload("res://game/data.gd").fmt(n), size, INK, 2))
	return h

static func scroll(child: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	s.scroll_deadzone = 12
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(child)
	return s

## Dotted line between rows, like a price list.
class Dots extends Control:
	func _init() -> void:
		custom_minimum_size.y = 3.0
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var x := 0.0
		while x < size.x:
			draw_rect(Rect2(x, 0.5, 7.0, 2.0), Color(INK, 0.22))
			x += 13.0

static func full(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
