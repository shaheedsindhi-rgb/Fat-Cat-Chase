extends "res://game/ui/screen.gd"
## Five worlds, five levels each. The last one of every world is a boss.

const Story = preload("res://game/story.gd")


## The dashed path between the levels.
class Path extends Control:
	var row: Control
	var upto := 0
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var last := Vector2.INF
		for i in row.get_child_count():
			var c: Control = row.get_child(i)
			var at := row.position + c.position + Vector2(c.size.x * 0.5, c.size.y * 0.5)
			if last != Vector2.INF:
				draw_line(last, at, Kit.INK, 15.0, true)
				draw_line(last, at, Kit.BUTTER if i <= upto else Color("6d6480"), 8.0, true)
			last = at


var _scroll: ScrollContainer
var _bands: Array[Control] = []

func build() -> void:
	var col := page("Map")
	if Story.seen("start"):
		# above the list, which opens further down later in the game
		col.add_child(_story())
	var list := Kit.vbox(12)
	_scroll = Kit.scroll(list)
	col.add_child(_scroll)
	if Save.feast_open():
		list.add_child(_feast())
	for w in D.WORLDS.size():
		var b := _band(w)
		_bands.append(b)
		list.add_child(b)
	list.add_child(Kit.gap(false))
	var tail := Kit.gap(false)
	tail.custom_minimum_size.y = 10.0 + Kit.safe_bottom
	list.add_child(tail)
	_jump_to(Save.next_level())

func refresh() -> void:
	app.swap("map")

func _jump_to(i: int) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	@warning_ignore("integer_division")
	var band := _bands[i / 5]
	_scroll.scroll_vertical = int(band.position.y - 4.0) if i >= 5 else 0

## The comic so far, to read again.
func _story() -> Control:
	var got := 0
	for w in 5:
		if Save.stars_of(w * 5 + 4) > 0:
			got += 1
	var b := Kit.Chunky.new()
	b.color = Kit.SEA_DARK
	b.pad(14, 9)
	var h := Kit.hbox(12)
	h.add_child(Kit.icon("piece", 52.0, "home/bits"))
	var v := Kit.vbox(-2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(Kit.label("The story so far", 20, Kit.BUTTER, 2))
	v.add_child(Kit.label("%d of 5 pieces of the Golden Cheese" % got, 16, Color.WHITE, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
	h.add_child(v)
	b.body.add_child(h)
	b.pressed.connect(func() -> void: app.open("story", {"parts": Story.so_far(got), "then": app.close, "last": "Back to the map"}))
	return b

func _feast() -> Control:
	var b := Kit.Chunky.new()
	b.color = Kit.INK
	b.pad(14, 9)
	var h := Kit.hbox(12)
	h.add_child(Kit.icon("feast", 52.0))
	var v := Kit.vbox(-2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(Kit.label("Midnight feast", 20, Kit.BUTTER, 2))
	v.add_child(Kit.label("Endless mice through every world." if Save.feast_best < 1 else "Best so far: %d caught" % Save.feast_best, 16, Color.WHITE, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
	h.add_child(v)
	b.body.add_child(h)
	b.pressed.connect(func() -> void: app.open("card", {"level": -1}))
	return b

func _band(w: int) -> Control:
	var world: Dictionary = D.WORLDS[w]
	var open := Save.is_open(w * 5)
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var s := Kit.style(Kit.INK, 20)
	s.anti_aliasing = false
	p.add_theme_stylebox_override("panel", s)
	p.custom_minimum_size.y = 214.0
	var pic := TextureRect.new()
	pic.texture = Art.picture("worlds/map_" + world.id)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not open:
		pic.modulate = Color(0.36, 0.33, 0.46)
	p.add_child(pic)
	var over := Control.new()
	over.mouse_filter = Control.MOUSE_FILTER_PASS
	p.add_child(over)

	var head := Kit.hbox(8)
	over.add_child(head)
	head.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	head.offset_left = 10.0
	head.offset_right = -12.0
	head.offset_top = 6.0
	head.add_child(Kit.heading(world.name, 24.0, Color.WHITE if open else Color("b9b0cc")))
	if open:
		var got := 0
		for n in 5:
			got += Save.stars_of(w * 5 + n)
		var pill := Kit.pill("%d/15" % got, "star_on")
		head.add_child(pill[0])
	else:
		var l := Kit.label("Beat %s to get in." % D.MICE[_boss_of(w - 1)].name, 17, Color.WHITE, 1)
		l.label_settings.outline_size = 7
		l.label_settings.outline_color = Kit.INK
		over.add_child(l)
		l.position = Vector2(16.0, 52.0)

	var edge := Panel.new()
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.add_theme_stylebox_override("panel", Kit.style(Color.TRANSPARENT, 20))
	over.add_child(edge)
	Kit.full(edge)
	var row := Kit.hbox(0)
	row.alignment = BoxContainer.ALIGNMENT_END
	var path := Path.new()
	path.row = row
	over.add_child(path)
	Kit.full(path)
	over.add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	row.offset_left = 12.0
	row.offset_right = -12.0
	row.offset_top = -96.0
	row.offset_bottom = -12.0
	for n in 5:
		if n > 0:
			row.add_child(Kit.gap())
		row.add_child(_node(w * 5 + n))
		if Save.is_open(w * 5 + n):
			path.upto = row.get_child_count() - 1
	row.sort_children.connect(path.queue_redraw)
	return p

static func _boss_of(w: int) -> String:
	var waves: Array = String(D.WORLDS[w].levels[4].waves).split("|")
	return waves[waves.size() - 1]

func _node(i: int) -> Control:
	var lv := D.level(i)
	var open := Save.is_open(i)
	var stars := Save.stars_of(i)
	var wide := 74.0 if lv.boss else 62.0
	var b := Kit.Chunky.new()
	b.radius = int(wide * 0.5)
	b.custom_minimum_size = Vector2(wide, wide + 5.0)
	b.size_flags_vertical = Control.SIZE_SHRINK_END
	b.pad(4, 4)
	b.color = Kit.TOMATO if open and stars == 0 else (Kit.BUTTER if stars > 0 else Color("8a8198"))
	b.hops = open and stars == 0
	if lv.boss:
		var ic := Kit.icon("face_" + _boss_of(lv.w), wide - 10.0)
		if not open:
			ic.modulate = Color(0.3, 0.27, 0.38)
		b.body.add_child(ic)
		if stars == 0:
			# this one still has a piece of the cheese
			var bit := Kit.icon("piece", 34.0, "home/bits")
			b.add_child(bit)
			bit.position = Vector2(wide - 26.0, wide - 26.0)
	elif open:
		b.body.add_child(Kit.label(str(lv.n + 1), 25, Color.WHITE if stars == 0 else Kit.INK, 2, HORIZONTAL_ALIGNMENT_CENTER))
	else:
		b.body.add_child(Kit.icon("lock", 28.0))
	if stars > 0:
		var r := Kit.stars_row(stars, 25.0)
		b.add_child(r)
		r.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		r.offset_left = -36.0
		r.offset_right = 36.0
		r.offset_top = -23.0
		r.offset_bottom = 2.0
	b.quiet = not open
	b.pressed.connect(func() -> void:
		if open:
			app.open("card", {"level": i})
		else:
			Sound.play("nope")
			app.toast("Clear %s first" % D.level(i - 1).id))
	return b
