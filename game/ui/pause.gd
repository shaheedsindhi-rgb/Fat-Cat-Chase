extends "res://game/ui/screen.gd"
## A break in the middle of a chase.

func build() -> void:
	var parts := sheet("Paused", false)
	var body: VBoxContainer = parts[0]
	var g: RefCounted = app.g
	body.add_child(Kit.label("Midnight feast" if g.endless else "%s %s" % [g.level.id, g.level.name], 20, Kit.INK, 2))
	var note := "%s points. %d caught, %d got away." % [D.comma(g.score), g.caught, g.escaped]
	body.add_child(Kit.label(note, 18, Kit.SOFT, 1))
	var extras: Array = []
	if not g.endless and g.level.twist != "":
		extras.append([D.TWISTS[g.level.twist].icon, D.TWISTS[g.level.twist].name])
	for id: String in g.snacks:
		extras.append([id, D.SNACKS[id].name])
	for id: String in app.mods_now:
		extras.append([id, D.MODIFIERS[id].name])
	if not extras.is_empty():
		var flow := HFlowContainer.new()
		flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flow.add_theme_constant_override("h_separation", 12)
		for e: Array in extras:
			var h := Kit.hbox(4)
			h.add_child(Kit.icon(e[0], 34.0))
			h.add_child(Kit.label(e[1], 16, Kit.INK, 1))
			flow.add_child(h)
		body.add_child(flow)
	body.add_child(Kit.label("JUMP or flick up to jump. Flick down to land fast.", 16, Kit.SOFT, 0, HORIZONTAL_ALIGNMENT_LEFT, true))
	var set_ := Kit.button("Settings", "plain", 18)
	set_.pressed.connect(func() -> void: app.open("settings", {"in_chase": true}))
	body.add_child(set_)
	var again := Kit.button("Start again", "plain", 18)
	again.pressed.connect(func() -> void: app.start_chase(app.level_i, app.mods_now))
	body.add_child(again)
	var quit := Kit.button("Leave the chase", "plain", 18)
	quit.pressed.connect(func() -> void: app.quit_chase())
	body.add_child(quit)
	var go := Kit.button("Keep chasing", "pri", 23)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.pressed.connect(back)
	parts[1].add_child(go)

func back() -> void:
	app.resume()
