extends "res://game/ui/screen.gd"
## Halfway through a level the cat finds a snack. Pick one of three.

func build() -> void:
	var parts := sheet("Snack time", false)
	var body: VBoxContainer = parts[0]
	body.add_child(Kit.label("Pick one. It lasts until the end of this chase.", 17, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
	for id: String in data.offered:
		var s: Dictionary = D.SNACKS[id]
		var b := Kit.Chunky.new()
		b.pad(12, 9)
		var h := Kit.hbox(13)
		h.add_child(Kit.icon(id, 62.0))
		var v := Kit.vbox(-1)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_child(Kit.label(s.name, 21, Kit.INK, 2))
		v.add_child(Kit.label(s.text, 17, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
		h.add_child(v)
		b.body.add_child(h)
		b.pressed.connect(func() -> void: app.eat(id))
		body.add_child(b)
	parts[1].visible = false

## The back button pauses instead of skipping the snack.
func back() -> void:
	pass
