extends Control
## What every menu has in common: a page or a sheet, a heading and a way back.

const Kit = preload("res://game/kit.gd")
const D = preload("res://game/data.gd")

var app: Node                 ## main.gd
var data: Dictionary = {}
var solid := false            ## fills the screen, so the room behind can rest
var place := "home"           ## where the cat sits while this is open
var purse: Label              ## treat counter, kept up to date by itself
var box: Control              ## the part that slides in


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.full(self)
	build()
	Save.changed.connect(_count_purse)
	if box != null:
		_slide()

func build() -> void:
	pass

## The phone's back button.
func back() -> void:
	app.close()

## Called when a screen that lay on top of this one is closed.
func refresh() -> void:
	pass

func _slide() -> void:
	box.modulate.a = 0.0
	await get_tree().process_frame
	if not is_instance_valid(box):
		return
	var y := box.position.y
	box.position.y = y + 26.0
	var tw := create_tween().set_parallel()
	tw.tween_property(box, "position:y", y, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(box, "modulate:a", 1.0, 0.12)

func _count_purse() -> void:
	if purse != null:
		purse.text = D.fmt(Save.treats)

func add_purse(row: Container) -> void:
	var p := Kit.pill(D.fmt(Save.treats))
	purse = p[1]
	row.add_child(p[0])

func clear(c: Node) -> void:
	for x in c.get_children():
		c.remove_child(x)
		x.queue_free()


# ---------------- page: the whole screen ----------------

## Returns the column that goes under the heading.
func page(title: String, money := true) -> VBoxContainer:
	solid = true
	var bg := ColorRect.new()
	bg.color = Kit.SEA
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)
	Kit.full(bg)
	var side := maxf(14.0, (app.size.x - 620.0) * 0.5)
	var m := Kit.margin(null, side, Kit.safe_top + 10.0, side, 0.0)
	add_child(m)
	Kit.full(m)
	var col := Kit.vbox(8)
	m.add_child(col)
	col.add_child(header(title, money))
	box = m
	return col

func header(title: String, money := true) -> HBoxContainer:
	var h := Kit.hbox(10)
	var b := Kit.round_button("back")
	b.pressed.connect(back)
	h.add_child(b)
	h.add_child(Kit.heading(title, 31.0))
	if money:
		add_purse(h)
	return h


# ---------------- sheet: slides up over what is behind ----------------

## As tall as what is in it, up to the space there is. Then it scrolls.
class Fitted extends ScrollContainer:
	var inner: Control
	var most := 600.0

	func _ready() -> void:
		horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		scroll_deadzone = 12
		inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(inner)
		inner.minimum_size_changed.connect(_fit)
		_fit.call_deferred()

	func _fit() -> void:
		custom_minimum_size.y = minf(most, inner.get_combined_minimum_size().y)

## Returns [body, footer]. The body scrolls if it doesn't fit.
func sheet(title: String, can_close := true, color := Kit.SEA) -> Array:
	var veil := ColorRect.new()
	veil.color = Color(0.08, 0.04, 0.14, 0.62)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(veil)
	Kit.full(veil)
	if can_close:
		veil.gui_input.connect(func(e: InputEvent) -> void:
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				back())
	var holder := Kit.vbox(0)
	holder.alignment = BoxContainer.ALIGNMENT_END
	add_child(holder)
	Kit.full(holder)
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.custom_minimum_size.x = minf(560.0, app.size.x)
	var s := Kit.style(color, 26)
	s.corner_radius_bottom_left = 0
	s.corner_radius_bottom_right = 0
	s.border_width_bottom = 0
	p.add_theme_stylebox_override("panel", s)
	holder.add_child(p)
	var col := Kit.vbox(12)
	p.add_child(Kit.margin(col, 16.0, 14.0, 16.0, 16.0 + Kit.safe_bottom))
	if title != "":
		var head := Kit.hbox(10)
		head.add_child(Kit.heading(title, 29.0))
		if can_close:
			var b := Kit.round_button("close", 48.0)
			b.pressed.connect(back)
			head.add_child(b)
		col.add_child(head)
	var body := Kit.vbox(8)
	var inner := Kit.margin(body, 13.0)
	var paper := PanelContainer.new()
	paper.mouse_filter = Control.MOUSE_FILTER_PASS
	paper.add_theme_stylebox_override("panel", Kit.style(Kit.PAPER, 18))
	var sc := Fitted.new()
	sc.inner = inner
	sc.most = app.size.y - Kit.safe_top - Kit.safe_bottom - 200.0
	paper.add_child(sc)
	col.add_child(paper)
	var foot := Kit.hbox(10)
	col.add_child(foot)
	box = holder
	return [body, foot]


# ---------------- tabs ----------------

## A row of tabs. `pick` is called with the chosen id.
func tabs(list: Array, chosen: String, pick: Callable) -> HBoxContainer:
	var h := Kit.hbox(5)
	for item: Array in list:
		var on: bool = item[0] == chosen
		var b := Kit.Chunky.new()
		b.radius = 14
		b.drop = 0.0
		b.color = Kit.PAPER if on else Kit.SEA_DARK
		b.pad(3, 8)
		b.custom_minimum_size.y = 50.0
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.body.add_child(Kit.label(item[1], 17, Kit.INK if on else Color.WHITE, 2, HORIZONTAL_ALIGNMENT_CENTER))
		b.pressed.connect(func() -> void:
			if item[0] != chosen:
				pick.call(item[0]))
		h.add_child(b)
	return h
