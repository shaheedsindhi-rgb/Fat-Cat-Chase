extends "res://game/ui/screen.gd"
## Five worlds, eight levels each. The last one of every world is a boss.

const Story = preload("res://game/story.gd")


## The levels of one world on a winding path: there along the top, back along
## the bottom.
class Trail extends Control:
	var nodes: Array[Control] = []
	var upto := -1                 ## the last one that is open
	var here := -1                 ## where the cat is waiting
	var t := 0.0
	var _line := PackedVector2Array()
	var _near := 0                 ## how many points of the line are walked already

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS
		resized.connect(_place)

	func put(n: Control) -> void:
		nodes.append(n)
		add_child(n)

	func spot(i: int) -> Vector2:
		var edge := 48.0
		var step := (size.x - 2.0 * edge) / 3.0
		var back := i > 3
		var k := float(7 - i if back else i)
		return Vector2(edge + k * step, (222.0 if back else 126.0) + (7.0 if i % 2 else -5.0))

	func _place() -> void:
		var curve := Curve2D.new()
		curve.bake_interval = 6.0
		for i in nodes.size():
			var c := nodes[i]
			c.size = c.custom_minimum_size
			var at := spot(i)
			c.position = at - c.size * 0.5
			var reach := (size.x - 96.0) / 9.0
			var way := Vector2(-reach if i > 3 else reach, 0.0)
			if i == 3:
				curve.add_point(at, -way, Vector2(46.0, 24.0))
			elif i == 4:
				curve.add_point(at, Vector2(46.0, -24.0), way)
			else:
				curve.add_point(at, -way, way)
		_line = curve.get_baked_points()
		_near = 0
		if upto >= 0 and not nodes.is_empty():
			var to := curve.get_closest_offset(spot(upto))
			_near = clampi(int(to / 6.0) + 1, 0, _line.size())
		queue_redraw()

	func _process(dt: float) -> void:
		t += dt
		if here >= 0:
			queue_redraw()

	func _draw() -> void:
		if _line.size() < 2:
			return
		draw_polyline(_line, Kit.INK, 17.0, true)
		draw_polyline(_line, Color("6d6480"), 10.0, true)
		if _near > 1:
			draw_polyline(_line.slice(0, _near), Kit.BUTTER, 10.0, true)
		# footprints along the way
		for i in range(4, _line.size(), 5):
			draw_circle(_line[i], 1.9, Color(Kit.INK, 0.45 if i < _near else 0.3), true, -1.0, true)


var _scroll: ScrollContainer
var _bands: Array[Control] = []

func build() -> void:
	Save.tips.erase("more")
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
	var band := _bands[i / D.PER]
	_scroll.scroll_vertical = int(band.position.y - 4.0) if i >= D.PER else 0

## The comic so far, to read again.
func _story() -> Control:
	var got := 0
	for w in 5:
		if Save.beaten(w):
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
	v.add_child(Kit.label("Endless mode, through every world.", 16, Color.WHITE, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
	h.add_child(v)
	b.body.add_child(h)
	b.pressed.connect(func() -> void: app.open("card", {"level": -1}))
	return b

func _band(w: int) -> Control:
	var world: Dictionary = D.WORLDS[w]
	var open := Save.is_open(w * D.PER)
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var s := Kit.style(Kit.INK, 20)
	s.anti_aliasing = false
	p.add_theme_stylebox_override("panel", s)
	p.custom_minimum_size.y = 276.0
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
		for n in D.PER:
			got += Save.stars_of(w * D.PER + n)
		var pill := Kit.pill("%d/%d" % [got, 3 * D.PER], "star_on")
		head.add_child(pill[0])
	else:
		var l := Kit.label("Beat %s to get in." % D.MICE[_boss_of(w - 1)].name, 17, Color.WHITE, 1)
		l.label_settings.outline_size = 7
		l.label_settings.outline_color = Kit.INK
		over.add_child(l)
		l.position = Vector2(16.0, 46.0)

	var edge := Panel.new()
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge.add_theme_stylebox_override("panel", Kit.style(Color.TRANSPARENT, 20))
	over.add_child(edge)
	Kit.full(edge)
	var trail := Trail.new()
	over.add_child(trail)
	Kit.full(trail)
	var now := Save.next_level()
	for n in D.PER:
		var i := w * D.PER + n
		trail.put(_node(i))
		if Save.is_open(i):
			trail.upto = n
		if i == now and open:
			trail.here = n
	if trail.here >= 0:
		# the cat waits at the next level
		var cat := Kit.icon("fur_" + String(Save.wear.fur), 46.0, "thumbs")
		cat.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cat.pivot_offset = Vector2(23.0, 40.0)
		trail.add_child(cat)
		var sit := func() -> void: cat.position = trail.spot(trail.here) + Vector2(-23.0, -72.0 if trail.here == D.PER - 1 else -64.0)
		trail.resized.connect(sit)
		sit.call()
		var tw := cat.create_tween().set_loops()
		tw.tween_property(cat, "scale", Vector2(1.08, 0.92), 0.4).set_trans(Tween.TRANS_SINE)
		tw.tween_property(cat, "scale", Vector2(0.95, 1.06), 0.4).set_trans(Tween.TRANS_SINE)
	return p

static func _boss_of(w: int) -> String:
	var waves: Array = String(D.WORLDS[w].levels[D.PER - 1].waves).split("|")
	return waves[waves.size() - 1]

func _node(i: int) -> Control:
	var lv := D.level(i)
	var open := Save.is_open(i)
	var stars := Save.stars_of(i)
	var wide := 72.0 if lv.boss else 58.0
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
	if open and lv.twist == "rush" and stars == 0:
		var gift := Kit.icon("rush", 30.0)
		b.add_child(gift)
		gift.position = Vector2(wide - 22.0, -8.0)
	if stars > 0:
		var r := Kit.stars_row(stars, 25.0)
		b.add_child(r)
		r.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		r.offset_left = -36.0
		r.offset_right = 36.0
		r.offset_top = -21.0
		r.offset_bottom = 4.0
	b.quiet = not open
	b.pressed.connect(func() -> void:
		if open:
			app.open("card", {"level": i})
		else:
			Sound.play("nope")
			app.toast("Clear %s first" % D.level(i - 1).id))
	return b
