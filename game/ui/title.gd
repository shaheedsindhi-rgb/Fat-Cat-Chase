extends "res://game/ui/screen.gd"
## The title screen: the cat at home, one big Chase button, four doors.

const Pen = preload("res://game/pen.gd")
const Story = preload("res://game/story.gd")
const Board = preload("res://game/board.gd")


## FAT CAT CHASE, one letter at a time.
class Logo extends Control:
	var t := 0.0
	var _pen := Pen.new()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(dt: float) -> void:
		t += dt
		queue_redraw()

	func _draw() -> void:
		var wide := Art.chonk_fat.get_string_size("FAT CAT", HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x / 70.0
		var big := minf(size.y * 0.445, (size.x - 14.0) / (wide + 0.24))
		_pen.begin(self)
		_line("FAT CAT", big, big * 1.12 + 20.0, Kit.BUTTER, 0.0)
		_line("CHASE", big * 0.74, big * 2.11 + 20.0, Color.WHITE, 0.32)

	func _line(s: String, tall: float, y: float, color: Color, late: float) -> void:
		var f: Font = Art.chonk_fat
		var px := maxi(8, roundi(tall / 0.7))
		var wide := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var x := size.x * 0.5 - wide * 0.5
		var rid := get_canvas_item()
		for pass_ in 2:
			for i in s.length():
				var ch := s.substr(i, 1)
				var cw := f.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
				var q := clampf((t - late - i * 0.05) / 0.42, 0.0, 1.0)
				# drops in, squashes, settles
				var drop := 0.0
				var sy := 1.0
				if q < 0.55:
					drop = -(1.0 - pow(q / 0.55, 2.0)) * 260.0
				elif q < 1.0:
					sy = 1.0 - 0.3 * sin((q - 0.55) / 0.45 * PI)
				else:
					sy = 1.0 + 0.025 * sin(t * 2.4 + i * 0.7)
				if q <= 0.0:
					continue
				var left := x + f.get_string_size(s.substr(0, i), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
				draw_set_transform_matrix(Transform2D(Vector2(1.0 / sqrt(sy), 0.0), Vector2(0.0, sy), Vector2(left + cw * 0.5, y + drop)))
				if pass_ == 0:
					var o := roundi(tall * 0.24)
					f.draw_string_outline(rid, Vector2(-cw * 0.5, tall * 0.08), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, px, o, Kit.INK)
					f.draw_string_outline(rid, Vector2(-cw * 0.5, 0.0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, px, o, Kit.INK)
				else:
					f.draw_string(rid, Vector2(-cw * 0.5, 0.0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)


var _col: VBoxContainer
var _logo: Logo
var _bubble: Bubble


func build() -> void:
	var side := maxf(14.0, (app.size.x - 560.0) * 0.5)
	var m := Kit.margin(null, side, Kit.safe_top + 10.0, side, Kit.safe_bottom + 16.0)
	add_child(m)
	Kit.full(m)
	_col = Kit.vbox(0)
	m.add_child(_col)
	_fill()

func refresh() -> void:
	_fill()

func back() -> void:
	app.leave()

func _fill() -> void:
	var t := _logo.t if _logo != null else 0.0
	clear(_col)
	var bar := Kit.hbox(10)
	add_purse(bar)
	var rate := D.idle_per_minute(Save.helpers)
	if rate > 0.0:
		var l := Kit.label("+%s a minute" % D.fmt(rate), 17, Color.WHITE, 2)
		l.label_settings.outline_size = 8
		l.label_settings.outline_color = Kit.INK
		bar.add_child(l)
	bar.add_child(Kit.gap())
	var gear := Kit.round_button("gear")
	gear.pressed.connect(func() -> void: app.open("settings"))
	bar.add_child(gear)
	_col.add_child(bar)
	_logo = Logo.new()
	_logo.t = t
	# below a camera there is less room: the logo makes way for what the cat says
	var note := _note()
	var tall := clampf(app.size.y * 0.215, 130.0, 230.0)
	if note != "":
		tall = clampf(_ears() - _bubble_size(note).y - 20.0 - Kit.safe_top - 66.0, 130.0, tall)
	_logo.custom_minimum_size.y = tall
	_col.add_child(_logo)
	_col.add_child(Kit.gap())

	_say(note)

	var i := Save.next_level()
	var lv := D.level(i)
	var go := Kit.button("Chase", "pri", 27, "%s  %s" % [lv.id, lv.name] if not Save.all_done() else "Every world beaten")
	go.custom_minimum_size.y = 80.0
	go.pressed.connect(func() -> void:
		if Save.all_done():
			app.open("map")
		else:
			app.start_chase(i, []))
	_col.add_child(go)
	_col.add_child(_space(7.0))
	_col.add_child(_feast())
	_col.add_child(_space(9.0))

	var tiles := Kit.hbox(9)
	var shop_dot := _can_afford()
	for item: Array in [["map", "Map", 0], ["shop", "Shop", shop_dot], ["wardrobe", "Wardrobe", 0], ["book", "Mice", Save.new_mice.size()]]:
		tiles.add_child(_tile(item[0], item[1], item[2]))
	_col.add_child(tiles)

## The endless mode, and the board that goes with it.
func _feast() -> Control:
	var open := Save.feast_open()
	var row := Kit.hbox(8)
	var b := Kit.Chunky.new()
	b.color = Kit.INK if open else Color("5d4f72")
	b.pad(11, 4)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.quiet = not open
	var h := Kit.hbox(9)
	h.add_child(Kit.icon("feast" if open else "lock", 46.0 if open else 32.0))
	var v := Kit.vbox(-4)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(Kit.label("Midnight feast", 20, Kit.BUTTER if open else Color("d8d0e4"), 2))
	var best := Board.best_of(Save.player)
	var small := "Endless mode" if best < 1 else "Endless mode. Best: %s" % D.comma(best)
	v.add_child(Kit.label(small if open else "Endless mode. Finish 1-3 first.", 16, Color.WHITE, 1))
	h.add_child(v)
	b.body.add_child(h)
	b.pressed.connect(func() -> void:
		if open:
			app.open("card", {"level": -1})
		else:
			Sound.play("nope")
			app.toast("Finish level 1-3 first"))
	row.add_child(b)
	var t := Kit.Chunky.new()
	t.color = Kit.BUTTER
	t.pad(9, 4)
	t.body.add_child(Kit.icon("trophy", 46.0))
	t.pressed.connect(func() -> void: app.open("board"))
	row.add_child(t)
	return row

## The cat's speech bubble.
func _say(text: String) -> void:
	if _bubble != null:
		_bubble.queue_free()
		_bubble = null
	if text == "":
		return
	var l := Kit.label(text, 18, Kit.INK, 1, HORIZONTAL_ALIGNMENT_CENTER, true)
	l.custom_minimum_size.x = _bubble_size(text).x - 24.0
	_bubble = Bubble.new()
	_bubble.add_child(l)
	add_child(_bubble)
	move_child(_bubble, 0)
	_bubble.foot = Vector2(app.size.x * 0.5, _ears())

## Just above the ears, which are higher on a rounder cat.
func _ears() -> float:
	return app.home.FLOOR.home * app.size.y - 148.0 - 26.0 * minf(1.0, Save.fat) - 12.0 * maxf(0.0, Save.fat - 1.0)

## Two lines are easier to read than three.
func _bubble_size(text: String) -> Vector2:
	var wide := minf(minf(app.size.x - 70.0, 370.0), 26.0 + Art.text_bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x)
	return Vector2(wide + 24.0, Art.text_bold.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, wide, 18).y + 24.0)

class Bubble extends PanelContainer:
	var foot := Vector2.ZERO
	var _t := 0.0
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s := Kit.style(Kit.MILK, 18)
		s.set_content_margin_all(12.0)
		add_theme_stylebox_override("panel", s)
	func _process(dt: float) -> void:
		_t += dt
		var q := clampf(_t / 0.3, 0.0, 1.0)
		var k := 1.0 + 1.7 * pow(q - 1.0, 2.0) + 2.7 * pow(q - 1.0, 3.0)
		pivot_offset = Vector2(size.x * 0.5, size.y)
		scale = Vector2(k, k)
		position = Vector2(foot.x - size.x * 0.5, foot.y - size.y - 14.0 + sin(_t * 2.0) * 2.0)
	func _draw() -> void:
		var x := size.x * 0.5
		var y := size.y - 3.0
		draw_colored_polygon(PackedVector2Array([Vector2(x - 15.0, y), Vector2(x + 13.0, y), Vector2(x + 1.0, y + 20.0)]), Kit.INK)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 10.0, y - 1.0), Vector2(x + 8.0, y - 1.0), Vector2(x, y + 13.0)]), Kit.MILK)

func _space(h: float) -> Control:
	var c := Kit.gap(false)
	c.custom_minimum_size.y = h
	return c

func _note() -> String:
	if not app.away.is_empty():
		var a: Dictionary = app.away
		if a.time > D.AWAY_CAP:
			return "Your helpers earned %s treats. After 2 hours they got bored." % D.fmt(a.got)
		return "While you were away (%s) your helpers earned %s treats." % [D.fmt_time(a.time), D.fmt(a.got)]
	if Save.tips.has("more"):
		return "Psst. There are 15 new levels on the map."
	if Save.totals.plays < 1.0:
		return "There are rats in the kitchen."
	if Save.new_mice.size() >= 2 and not Save.tips.has("book"):
		return "New mice are in the book. Read up on them before the next chase."
	if Save.training.is_empty() and Save.treats >= 16.0:
		return "You have treats to spend. Training makes the cat faster."
	if Story.seen("start"):
		for w in 5:
			if not Save.beaten(w):
				return Story.GOALS[w]
	return ""

func _can_afford() -> int:
	var n := 0
	for id: String in D.TRAINING:
		var l: int = Save.training.get(id, 0)
		if l < D.TRAINING[id].max and Save.treats >= D.cost_of(D.TRAINING[id], l):
			n += 1
	for id: String in D.HELPERS:
		var l: int = Save.helpers.get(id, 0)
		if l < D.HELPERS[id].max and Save.treats >= D.cost_of(D.HELPERS[id], l):
			n += 1
	return n

func _tile(id: String, text: String, dot: int) -> Control:
	var b := Kit.Chunky.new()
	b.color = Kit.BUTTER
	b.pad(2, 6)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := Kit.vbox(0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(Kit.icon("menu_" + {"map": "map", "shop": "shop", "wardrobe": "wear", "book": "mice"}[id], 46.0))
	v.add_child(Kit.label(text, 16, Kit.INK, 2, HORIZONTAL_ALIGNMENT_CENTER))
	b.body.add_child(v)
	b.pressed.connect(func() -> void: app.open(id))
	if dot > 0:
		var l := Kit.label(str(dot), 16, Color.WHITE, 2, HORIZONTAL_ALIGNMENT_CENTER)
		l.custom_minimum_size = Vector2(28.0, 28.0)
		l.add_theme_stylebox_override("normal", Kit.style(Kit.TOMATO, 14))
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(l)
		l.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		l.position = Vector2(-22.0, -10.0)
		l.set_anchor_and_offset(SIDE_LEFT, 1.0, -22.0)
		l.set_anchor_and_offset(SIDE_RIGHT, 1.0, 6.0)
		l.set_anchor_and_offset(SIDE_TOP, 0.0, -10.0)
		l.set_anchor_and_offset(SIDE_BOTTOM, 0.0, 18.0)
	return b
