extends "res://game/ui/screen.gd"
## Sound, controls and starting over.

const ROWS := [
	["music", "Music", ""], ["sound", "Sounds", ""], ["buzz", "Vibration", ""],
	["hold", "Hold to run", "Rest a finger on the screen instead of tapping."],
	["shake", "Screen shake", ""], ["swap", "Swap jump and toy", "Puts the jump button on the right."]]

var _body: VBoxContainer

func build() -> void:
	var parts := sheet("Settings")
	_body = parts[0]
	_fill()
	var over := Kit.button("Start over", "plain", 18)
	over.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	over.pressed.connect(func() -> void: app.open("confirm", {
		"title": "Start over?", "text": "This clears every star, treat, toy and hat. The names on the leaderboard stay. You can't undo it.",
		"yes": "Clear it all", "no": "Keep my cat", "do": app.start_over}))
	if not data.get("in_chase", false):
		parts[1].add_child(over)
	var ok := Kit.button("Done", "sec", 20)
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok.pressed.connect(back)
	parts[1].add_child(ok)

func back() -> void:
	Save.commit()
	super()

func _fill() -> void:
	clear(_body)
	for i in ROWS.size():
		var id: String = ROWS[i][0]
		if i > 0:
			_body.add_child(Kit.Dots.new())
		var h := Kit.hbox(10)
		var v := Kit.vbox(-2)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(Kit.label(ROWS[i][1], 19, Kit.INK, 2))
		if ROWS[i][2] != "":
			v.add_child(Kit.label(ROWS[i][2], 16, Kit.SOFT, 0, HORIZONTAL_ALIGNMENT_LEFT, true))
		h.add_child(v)
		var on: bool = Save.settings[id]
		var b := Kit.Chunky.new()
		b.radius = 14
		b.drop = 4.0
		b.custom_minimum_size = Vector2(78.0, 50.0)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.color = Kit.GREEN if on else Kit.FAINT
		b.body.add_child(Kit.label("On" if on else "Off", 18, Kit.INK, 2, HORIZONTAL_ALIGNMENT_CENTER))
		b.pressed.connect(func() -> void:
			Save.settings[id] = not Save.settings[id]
			Sound.apply()
			if id == "buzz":
				Save.buzz(40)
			_fill.call_deferred())
		h.add_child(b)
		_body.add_child(h)
	_body.add_child(Kit.Dots.new())
	_body.add_child(Kit.label("Fat Cat Chase %s, test build. © 2026 Shadrack Games. Made with Godot. Lettering: DM Sans, Open Font License." % ProjectSettings.get_setting("application/config/version"), 15, Kit.SOFT, 0, HORIZONTAL_ALIGNMENT_LEFT, true))
