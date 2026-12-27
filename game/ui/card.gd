extends "res://game/ui/screen.gd"
## A level before you play it: who is running, which toy to take and how
## hard to make it.

const Board = preload("res://game/board.gd")

var level := 0
var _foot: HBoxContainer
var _toys: HFlowContainer
var _mods: GridContainer
var _bonus: Label
var _twist := {}

func build() -> void:
	level = data.level
	var feast := level < 0
	var lv := D.level(level) if not feast else {}
	var parts := sheet("Midnight feast" if feast else "%s %s" % [lv.id, lv.name])
	var body: VBoxContainer = parts[0]
	_foot = parts[1]
	if feast:
		body.add_child(Kit.label("Mice keep coming until your hearts run out. A new world every ten waves, with a boss before each.", 17, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
		body.add_child(_ladder())
	else:
		_twist = D.TWISTS.get(lv.twist, {})
		var top := Kit.hbox(6)
		top.add_child(Kit.label("Who's running", 18, Kit.INK, 2))
		top.add_child(Kit.gap())
		if Save.stars_of(level) > 0:
			top.add_child(Kit.stars_row(Save.stars_of(level), 27.0))
		body.add_child(top)
		body.add_child(_who(lv))
		if not _twist.is_empty():
			var t := Kit.hbox(9)
			t.add_child(Kit.icon(_twist.icon, 40.0))
			var v := Kit.vbox(-3)
			v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			v.add_child(Kit.label(_twist.name, 18, Kit.INK, 2))
			v.add_child(Kit.label(_twist.text, 16, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
			t.add_child(v)
			body.add_child(Kit.panel(t, Color("ffe08a"), 14, 7.0))
		body.add_child(_goals(lv))
	if feast or level >= 2 or Save.toys.size() > 1:
		body.add_child(Kit.label("Toy to take", 18, Kit.INK, 2))
		_toys = HFlowContainer.new()
		_toys.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_toys.add_theme_constant_override("h_separation", 7)
		_toys.add_theme_constant_override("v_separation", 7)
		body.add_child(_toys)
		_fill_toys()
	if Save.cleared_count() >= 2:
		body.add_child(Kit.label("Make it harder for more points and treats", 18, Kit.INK, 2, HORIZONTAL_ALIGNMENT_LEFT, true))
		_mods = GridContainer.new()
		_mods.columns = 2
		_mods.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_mods.add_theme_constant_override("h_separation", 8)
		_mods.add_theme_constant_override("v_separation", 8)
		body.add_child(_mods)
		_fill_mods()
	var go := Kit.button("Chase", "pri", 24)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.pressed.connect(func() -> void: app.start_chase(level, _chosen()))
	_bonus = Kit.label("", 17, Color.WHITE, 2)
	_foot.add_child(_bonus)
	_foot.add_child(go)
	_count()

func refresh() -> void:
	app.swap("card", data)

## What each star asks for, and your best score so far.
func _goals(lv: Dictionary) -> Control:
	var h := Kit.hbox(6)
	for n in 3:
		var v := Kit.vbox(-2)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var row := Kit.hbox(-5)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		for i in n + 1:
			row.add_child(Kit.icon("star_on", 23.0))
		v.add_child(row)
		v.add_child(Kit.label("Finish" if n == 0 else D.comma(lv.stars[n]), 17, Kit.INK, 2, HORIZONTAL_ALIGNMENT_CENTER))
		if n == 2:
			v.add_child(Kit.label("no escapes", 15, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_CENTER))
		elif n == 1:
			v.add_child(Kit.label("points", 15, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_CENTER))
		elif Save.scores.has(level):
			v.add_child(Kit.label("Best: %s" % D.comma(Save.scores[level]), 15, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_CENTER))
		h.add_child(v)
	return Kit.panel(h, Kit.MILK, 14, 7.0)

## Who is next on the leaderboard.
func _ladder() -> Control:
	var best := Board.best_of(Save.player)
	var next: Dictionary = {}
	for r: Dictionary in Board.rows():
		if r.score > best and not r.me:
			next = r
	var h := Kit.hbox(9)
	h.add_child(Kit.icon("trophy", 44.0))
	var v := Kit.vbox(-3)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(Kit.label("%s, your best is %s" % [Save.player, D.comma(best)] if best > 0 else "Get on the leaderboard", 17, Kit.INK, 2, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(Kit.label("Next to beat: %s, %s" % [next.name, D.comma(next.score)] if not next.is_empty() else "Nobody is ahead of you.", 16, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
	h.add_child(v)
	var b := Kit.Chunky.new()
	b.radius = 14
	b.drop = 4.0
	b.color = Kit.BUTTER
	b.pad(12, 7)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.body.add_child(Kit.label("Leaders", 17, Kit.INK, 2))
	b.pressed.connect(func() -> void:
		if app.under() == "board":
			app.close()
		else:
			app.open("board"))
	h.add_child(b)
	return Kit.panel(h, Kit.MILK, 14, 7.0)

## The chosen modifiers, without the one this level has by itself.
func _chosen() -> Array:
	return Save.mods.filter(func(id: String) -> bool: return id != _twist.get("mod", ""))

func _count() -> void:
	var sum := 0.0
	for id: String in _chosen():
		sum += D.MODIFIERS[id].bonus
	_bonus.text = "Reward\n+%d%%" % roundi(sum * 100.0)
	_bonus.visible = sum > 0.0

func _who(lv: Dictionary) -> Control:
	var count: Dictionary = {}
	var order: Array = []
	for wave: Array in lv.waves:
		for code: String in wave:
			var type := code.split("+")[0]
			if not count.has(type):
				order.append(type)
			count[type] = count.get(type, 0) + 1
	var flow := HFlowContainer.new()
	flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 6)
	for type: String in order:
		var h := Kit.hbox(1)
		var known := Save.met.has(type) or type == "squeak"
		var ic := Kit.icon("face_" + type, 48.0)
		if not known:
			ic.modulate = Color(0.16, 0.1, 0.24)
		h.add_child(ic)
		h.add_child(Kit.label("×%d" % count[type] if known else "?", 17, Kit.SOFT, 2))
		flow.add_child(h)
	return flow

func _fill_toys() -> void:
	clear(_toys)
	for id: String in D.TOY_ORDER:
		if not Save.toys.has(id):
			continue
		var on := Save.toy == id
		var b := Kit.Chunky.new()
		b.radius = 14
		b.drop = 3.0
		b.pad(5, 5)
		b.color = Kit.BUTTER if on else Kit.MILK
		b.ring = Kit.TOMATO if on else Color.TRANSPARENT
		b.body.add_child(Kit.icon(id, 48.0))
		b.pressed.connect(func() -> void:
			Save.toy = id
			_fill_toys.call_deferred())
		_toys.add_child(b)
	if Save.toys.size() < D.TOYS.size():
		var more := Kit.Chunky.new()
		more.radius = 14
		more.drop = 3.0
		more.pad(8, 5)
		more.custom_minimum_size = Vector2(76.0, 61.0)
		more.body.add_child(Kit.label("More\ntoys", 16, Kit.INK, 2, HORIZONTAL_ALIGNMENT_CENTER))
		more.pressed.connect(func() -> void: app.open("shop", {"tab": "toys"}))
		_toys.add_child(more)
	var l := Kit.label("%s. %s" % [D.TOYS[Save.toy].name, D.TOYS[Save.toy].text], 16, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_LEFT, true)
	l.custom_minimum_size.x = maxf(200.0, minf(560.0, app.size.x) - 66.0)
	_toys.add_child(l)

func _fill_mods() -> void:
	clear(_mods)
	var done := Save.cleared_count()
	for id: String in D.MODIFIERS:
		if id == _twist.get("mod", ""):
			continue
		var m: Dictionary = D.MODIFIERS[id]
		var open: bool = done >= m.need
		var on := Save.mods.has(id) and open
		var b := Kit.Chunky.new()
		b.radius = 14
		b.drop = 3.0
		b.pad(7, 5)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.color = Kit.BUTTER if on else (Kit.MILK if open else Color("ddd3c2"))
		b.ring = Kit.TOMATO if on else Color.TRANSPARENT
		b.quiet = not open
		var h := Kit.hbox(6)
		var ic := Kit.icon(id if open else "lock", 38.0)
		h.add_child(ic)
		var v := Kit.vbox(-3)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var top := Kit.label(m.name, 16, Kit.INK, 2, HORIZONTAL_ALIGNMENT_LEFT, true)
		v.add_child(top)
		if open:
			v.add_child(Kit.label("+%d%%" % roundi(m.bonus * 100.0), 16, Color("a82a14"), 2))
			v.add_child(Kit.label(m.text, 15, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
		else:
			v.add_child(Kit.label("Clear %d levels" % m.need, 15, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
		h.add_child(v)
		b.body.add_child(h)
		b.pressed.connect(func() -> void:
			if not open:
				Sound.play("nope")
				return
			if Save.mods.has(id):
				Save.mods.erase(id)
			else:
				Save.mods.append(id)
			_fill_mods.call_deferred()
			_count())
		_mods.add_child(b)
