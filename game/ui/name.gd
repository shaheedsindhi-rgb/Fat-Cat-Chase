extends "res://game/ui/screen.gd"
## Whose score is this? Sits at the top, clear of the phone's keyboard.
## data: score, place, now (the name it has already), then (called with the
## name), skip (called when nobody wants to say).

const Board = preload("res://game/board.gd")

var _edit: LineEdit
var _go: Kit.Chunky

func build() -> void:
	var veil := ColorRect.new()
	veil.color = Color(0.08, 0.04, 0.14, 0.72)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(veil)
	Kit.full(veil)
	var wide := minf(520.0, app.size.x - 24.0)
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.add_theme_stylebox_override("panel", Kit.style(Kit.SEA, 26))
	p.custom_minimum_size.x = wide
	add_child(p)
	p.position = Vector2((app.size.x - wide) * 0.5, Kit.safe_top + 14.0)
	var col := Kit.vbox(10)
	p.add_child(Kit.margin(col, 16.0, 10.0, 16.0, 14.0))
	col.add_child(Kit.heading("%s place!" % D.nth(data.place), 33.0, Kit.BUTTER, 0.5))
	col.add_child(Kit.label("%s points. Who was that?" % D.comma(data.score), 19, Color.WHITE, 2, HORIZONTAL_ALIGNMENT_CENTER))
	_edit = Kit.edit(data.now, "Your name", Board.NAME_MAX)
	col.add_child(_edit)
	var known: Array = Board.names().filter(func(n: String) -> bool: return not Board.same(n, data.now)).slice(0, 6)
	if not known.is_empty():
		# somebody who played before only has to tap
		var flow := HFlowContainer.new()
		flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flow.alignment = FlowContainer.ALIGNMENT_CENTER
		flow.add_theme_constant_override("h_separation", 7)
		flow.add_theme_constant_override("v_separation", 7)
		for n: String in known:
			var b := Kit.Chunky.new()
			b.radius = 14
			b.drop = 3.0
			b.pad(12, 8)
			b.body.add_child(Kit.label(n, 17, Kit.INK, 2))
			b.pressed.connect(_done.bind(n))
			flow.add_child(b)
		col.add_child(flow)
	var acts := Kit.hbox(10)
	var no := Kit.button("Skip" if data.now == "" else "Back", "plain", 19)
	no.pressed.connect(back)
	acts.add_child(no)
	_go = Kit.button("Put it on the board", "pri", 20)
	_go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_go.pressed.connect(func() -> void: _done(_edit.text))
	acts.add_child(_go)
	col.add_child(acts)
	_edit.text_changed.connect(func(t: String) -> void:
		# a finger that was still running lands on the space bar of the keyboard
		if t.begins_with(" "):
			_edit.text = t.lstrip(" ")
			_edit.caret_column = _edit.text.length()
		_check())
	_edit.text_submitted.connect(func(t: String) -> void:
		if Board.clean(t) != "":
			_done(t))
	_check()
	box = p
	_edit.grab_focus.call_deferred()

func _check() -> void:
	_go.disabled = Board.clean(_edit.text) == ""
	_go.queue_redraw()

func _done(text: String) -> void:
	var who := Board.clean(text)
	if who == "":
		return
	_edit.release_focus()
	var then: Callable = data.then
	app.close()
	then.call(who)

func back() -> void:
	_edit.release_focus()
	app.close()
