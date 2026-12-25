extends "res://game/ui/screen.gd"
## Dress the cat. Tap something to try it on, buy it if you like it.

var tab := "fur"
var trying := ""                 ## something you don't own yet
var _tabs: MarginContainer
var _grid: GridContainer
var _scroll: ScrollContainer
var _bar: HBoxContainer

func build() -> void:
	place = "dock"
	app.home.wear = {}
	var side := maxf(0.0, (app.size.x - 640.0) * 0.5)
	var top := Kit.margin(header("Wardrobe"), side + 14.0, Kit.safe_top + 10.0, side + 14.0, 0.0)
	add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)

	var dock := PanelContainer.new()
	var s := Kit.style(Kit.SEA, 26)
	s.corner_radius_bottom_left = 0
	s.corner_radius_bottom_right = 0
	s.border_width_bottom = 0
	dock.add_theme_stylebox_override("panel", s)
	add_child(dock)
	dock.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dock.anchor_top = 0.485
	dock.offset_left = side
	dock.offset_right = -side
	var col := Kit.vbox(0)
	dock.add_child(Kit.margin(col, 13.0, 12.0, 13.0, 12.0 + Kit.safe_bottom))
	_bar = Kit.hbox(10)
	_bar.custom_minimum_size.y = 58.0
	col.add_child(_bar)
	_tabs = Kit.margin(null, 8.0, 7.0, 8.0, -1.0)
	_tabs.add_theme_constant_override("margin_bottom", -3)
	col.add_child(_tabs)
	var paper := PanelContainer.new()
	paper.mouse_filter = Control.MOUSE_FILTER_PASS
	paper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	paper.add_theme_stylebox_override("panel", Kit.style(Kit.PAPER, 18))
	_grid = GridContainer.new()
	_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grid.columns = maxi(4, int((minf(640.0, app.size.x) - 40.0) / 104.0))
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	_scroll = Kit.scroll(Kit.margin(_grid, 9.0, 11.0))
	paper.add_child(Kit.margin(_scroll, 3.0))
	col.add_child(paper)
	box = dock
	_fill()

func back() -> void:
	app.home.wear = {}
	Save.commit()
	super()

func _fill() -> void:
	# each fur is a big picture: keep only the ones in use
	Art.keep_only(["cat/" + String(Save.wear.fur), "cat/" + String(app.home.wear.get("fur", Save.wear.fur))])
	clear(_tabs)
	var list: Array = []
	for slot: String in D.WARDROBE:
		list.append([slot, D.WARDROBE[slot].label])
	_tabs.add_child(tabs(list, tab, func(id: String) -> void:
		tab = id
		trying = ""
		app.home.wear = {}
		_scroll.scroll_vertical = 0
		_fill.call_deferred()))
	clear(_grid)
	for id: String in D.WARDROBE[tab].items:
		_grid.add_child(_item(id))
	_fill_bar()

func _fill_bar() -> void:
	clear(_bar)
	var id: String = trying if trying != "" else Save.wear[tab]
	var it: Dictionary = D.WARDROBE[tab].items[id]
	var v := Kit.vbox(-2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(Kit.label(it.name, 22, Color.WHITE, 2, HORIZONTAL_ALIGNMENT_LEFT, true))
	_bar.add_child(v)
	if trying == "":
		v.add_child(Kit.label("Wearing it" if id != "none" else "Tap something to try it on", 17, Color("c9f3ee"), 1))
		return
	if it.has("loot"):
		v.add_child(Kit.label("Beat %s to win it" % D.MICE[_boss_of(it.loot)].name, 17, Color("c9f3ee"), 1, HORIZONTAL_ALIGNMENT_LEFT, true))
		return
	var short := ceilf(it.price - Save.treats)
	v.add_child(Kit.label("Trying it on" if short <= 0.0 else "%s treats short" % D.fmt(short), 17, Color("c9f3ee"), 1))
	var b := Kit.Chunky.new()
	b.color = Kit.BUTTER if short <= 0.0 else Kit.FAINT
	b.custom_minimum_size = Vector2(128.0, 56.0)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pad(10, 5)
	b.quiet = true
	var h := Kit.hbox(6)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(Kit.label("Buy", 19, Kit.INK, 2))
	h.add_child(Kit.price(it.price, 19))
	if short > 0.0:
		h.modulate.a = 0.6
	b.body.add_child(h)
	var slot := tab
	b.pressed.connect(func() -> void:
		if slot != tab or Save.owned[slot].has(id):
			return
		if not Save.spend(it.price):
			Sound.play("nope")
			return
		Save.owned[slot].append(id)
		Sound.play("buy")
		Save.buzz(15)
		app.home.pop()
		app.home.pop()
		_put_on(id))
	_bar.add_child(b)

static func _boss_of(w: int) -> String:
	var waves: Array = String(D.WORLDS[w].levels[4].waves).split("|")
	return waves[waves.size() - 1]

func _put_on(id: String) -> void:
	trying = ""
	Save.wear[tab] = id
	Save.commit()
	app.home.wear = {}
	app.home.pet()
	Sound.play("wear")
	_fill.call_deferred()

func _item(id: String) -> Control:
	var it: Dictionary = D.WARDROBE[tab].items[id]
	var have: bool = Save.owned[tab].has(id)
	var on: bool = (trying if trying != "" else Save.wear[tab]) == id
	var b := Kit.Chunky.new()
	b.radius = 14
	b.drop = 3.0
	b.pad(3, 4)
	b.quiet = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.color = Kit.BUTTER if on else Kit.MILK
	b.ring = Kit.TOMATO if on else Color.TRANSPARENT
	var v := Kit.vbox(0)
	v.add_child(Kit.icon("%s_%s" % [tab, id], 64.0, "thumbs"))
	if have:
		var worn: bool = Save.wear[tab] == id
		var h := Kit.hbox(2)
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		if worn:
			h.add_child(Kit.label("On", 17, Kit.INK, 2))
		else:
			h.add_child(Kit.label("Yours", 16, Color("0b5c6b"), 2))
		h.custom_minimum_size.y = 24.0
		v.add_child(h)
	elif it.has("loot"):
		var ic := Kit.icon("lock", 24.0)
		v.get_child(0).modulate = Color(0.35, 0.3, 0.45)
		v.add_child(ic)
	else:
		v.add_child(Kit.price(it.price, 16))
	b.body.add_child(v)
	var slot := tab
	b.pressed.connect(func() -> void:
		# another finger may have just switched to a different tab
		if slot != tab:
			return
		if have:
			_put_on(id)
			return
		trying = id
		var w: Dictionary = Save.wear.duplicate()
		w[tab] = id
		app.home.wear = w
		app.home.pet()
		Sound.play("wear")
		_fill.call_deferred())
	return b
