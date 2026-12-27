extends "res://game/ui/screen.gd"
## Every mouse you have met: what it does and how to catch it.

var chosen := ""
var _show: VBoxContainer
var _grid: GridContainer

func build() -> void:
	var col := page("Mice", false)
	Save.tips["book"] = 1
	_show = Kit.vbox(0)
	col.add_child(_show)
	_grid = GridContainer.new()
	_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grid.columns = maxi(5, int((minf(620.0, app.size.x) - 28.0) / 92.0))
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	var tail := Kit.margin(_grid, 0.0, 4.0, 0.0, 20.0 + Kit.safe_bottom)
	col.add_child(Kit.scroll(tail))
	chosen = "squeak"
	for id: String in D.DEX:
		if Save.new_mice.has(id):
			chosen = id
	_fill()

func back() -> void:
	Save.new_mice.clear()
	Save.commit()
	Art.keep_only(["cat/" + String(Save.wear.fur)])
	super()

func _fill() -> void:
	clear(_show)
	clear(_grid)
	var m: Dictionary = D.MICE[chosen]
	var boss := D.is_boss(chosen)
	var run := Kit.Runner.new()
	run.type = chosen
	run.zoom = 1.15 if boss else (1.15 if chosen == "float" else 1.75)
	run.custom_minimum_size.y = 196.0
	run.clip_contents = true
	var tin := chosen == "tin"
	run.tag = "hp3" if tin else ("float" if chosen == "float" else "run")
	run.pace = {"float": 1.91, "boo": 1.43}.get(chosen, 1.6 if boss else 2.1)
	_show.add_child(run)
	var v := Kit.vbox(2)
	var top := Kit.hbox(8)
	var name_ := Kit.label(m.name, 23, Kit.INK, 2)
	name_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name_)
	var n: int = Save.dex.get(chosen, 0)
	top.add_child(Kit.label("%s caught" % D.fmt(n) if n > 0 else "Not caught yet", 17, Color("a82a14"), 2))
	v.add_child(top)
	v.add_child(Kit.label(m.act, 18, Kit.INK, 0, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(Kit.label(m.tip, 18, Color("0b5c6b"), 2, HORIZONTAL_ALIGNMENT_LEFT, true))
	var p := Kit.panel(v, Kit.PAPER, 18, 13.0)
	p.custom_minimum_size.y = 148.0
	_show.add_child(_gap(8.0))
	_show.add_child(p)
	_show.add_child(_gap(4.0))
	for id: String in D.DEX:
		_grid.add_child(_badge(id))

func _gap(h: float) -> Control:
	var c := Kit.gap(false)
	c.custom_minimum_size.y = h
	return c

func _badge(id: String) -> Control:
	var known := Save.met.has(id)
	var b := Kit.Chunky.new()
	b.radius = 16
	b.drop = 3.0
	b.pad(4, 4)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.y = 76.0
	b.color = Kit.BUTTER if id == chosen else (Kit.MILK if known else Color("5a7f86"))
	b.ring = Kit.TOMATO if id == chosen else Color.TRANSPARENT
	b.quiet = not known
	var ic := Kit.icon("face_" + id, 58.0)
	if not known:
		ic.modulate = Color(0.13, 0.08, 0.2)
	b.body.add_child(ic)
	if Save.new_mice.has(id):
		var l := Kit.label("New", 14, Color.WHITE, 2, HORIZONTAL_ALIGNMENT_CENTER)
		l.add_theme_stylebox_override("normal", Kit.style(Kit.TOMATO, 10, 2))
		b.add_child(l)
		l.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		l.set_anchor_and_offset(SIDE_LEFT, 1.0, -38.0)
		l.set_anchor_and_offset(SIDE_RIGHT, 1.0, 3.0)
		l.set_anchor_and_offset(SIDE_TOP, 0.0, -5.0)
		l.set_anchor_and_offset(SIDE_BOTTOM, 0.0, 18.0)
	b.pressed.connect(func() -> void:
		if not known:
			Sound.play("nope")
			app.toast("You haven't met this one yet")
			return
		chosen = id
		Sound.play("trip", 1.2)
		_fill.call_deferred())
	return b
