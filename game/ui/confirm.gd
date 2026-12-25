extends "res://game/ui/screen.gd"
## Are you sure?

func build() -> void:
	var parts := sheet(data.title)
	parts[0].add_child(Kit.label(data.text, 19, Kit.INK, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
	var no := Kit.button(data.no, "sec", 19)
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no.pressed.connect(back)
	parts[1].add_child(no)
	var yes := Kit.button(data.yes, "pri", 19)
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yes.pressed.connect(func() -> void:
		app.close()
		data["do"].call())
	parts[1].add_child(yes)
