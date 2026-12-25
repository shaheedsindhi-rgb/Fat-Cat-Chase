extends "res://game/ui/screen.gd"
## Spend treats on training, helpers and toys.

var tab := "training"
var _tabs: MarginContainer
var _list: VBoxContainer
var _scroll: ScrollContainer

func build() -> void:
	tab = data.get("tab", "training")
	var col := page("Shop")
	col.add_theme_constant_override("separation", 0)
	_tabs = Kit.margin(null, 10.0, 10.0, 10.0, -1.0)
	_tabs.add_theme_constant_override("margin_bottom", -3)
	col.add_child(_tabs)
	_list = Kit.vbox(0)
	var paper := PanelContainer.new()
	paper.mouse_filter = Control.MOUSE_FILTER_PASS
	paper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	paper.add_theme_stylebox_override("panel", Kit.style(Kit.PAPER, 18))
	_scroll = Kit.scroll(Kit.margin(_list, 13.0, 8.0))
	paper.add_child(Kit.margin(_scroll, 3.0))
	col.add_child(paper)
	col.add_child(Kit.margin(null, 0.0, 0.0, 0.0, 14.0 + Kit.safe_bottom))
	_fill()

func _fill() -> void:
	clear(_tabs)
	_tabs.add_child(tabs([["training", "Training"], ["helpers", "Helpers"], ["toys", "Toys"]], tab, func(id: String) -> void:
		tab = id
		_scroll.scroll_vertical = 0
		_fill.call_deferred()))
	clear(_list)
	var lead: String = {
		"training": "Makes the cat better at every chase.",
		"helpers": "They earn treats by themselves, also while the game is closed (up to 2 hours), and lend a paw in the chase.",
		"toys": "Your weapons. Take one along on every chase. It recharges as you tap."}[tab]
	_list.add_child(Kit.margin(Kit.label(lead, 17, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_LEFT, true), 2.0, 5.0, 2.0, 7.0))
	match tab:
		"training":
			for id: String in D.TRAINING:
				_training(id)
		"helpers":
			for id: String in D.HELPERS:
				_helper(id)
		"toys":
			for id: String in D.TOY_ORDER:
				_toy(id)

func _row(icon: String, name_: String, chip: String, text: String, now: String, actions: Array) -> void:
	_list.add_child(Kit.Dots.new())
	var h := Kit.hbox(11)
	var disc := PanelContainer.new()
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	disc.add_theme_stylebox_override("panel", Kit.style(Kit.SEA, 30))
	disc.add_child(Kit.margin(Kit.icon(icon, 46.0), 7.0))
	h.add_child(disc)
	var v := Kit.vbox(-1)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(Kit.label(name_, 19, Kit.INK, 2, HORIZONTAL_ALIGNMENT_LEFT, true))
	if chip != "":
		v.add_child(Kit.label(chip, 16, Color("a82a14"), 2))
	v.add_child(Kit.label(text, 16, Kit.SOFT, 0, HORIZONTAL_ALIGNMENT_LEFT, true))
	if now != "":
		v.add_child(Kit.label(now, 16, Color("0b5c6b"), 2, HORIZONTAL_ALIGNMENT_LEFT, true))
	h.add_child(v)
	var a := Kit.vbox(5)
	a.alignment = BoxContainer.ALIGNMENT_CENTER
	a.custom_minimum_size.x = 98.0
	for b: Control in actions:
		a.add_child(b)
	h.add_child(a)
	_list.add_child(Kit.margin(h, 0.0, 10.0, 0.0, 10.0))

func _small(text: String, color: Color) -> Kit.Chunky:
	var b := Kit.Chunky.new()
	b.radius = 14
	b.drop = 4.0
	b.color = color
	b.pad(8, 5)
	b.custom_minimum_size.y = 50.0
	b.body.add_child(Kit.label(text, 17, Kit.INK, 2, HORIZONTAL_ALIGNMENT_CENTER))
	return b

## A button that takes treats. `word` goes above the price.
func _pay(cost: int, word: String, done: Callable) -> Kit.Chunky:
	var rich := Save.treats >= cost
	var b := Kit.Chunky.new()
	b.radius = 14
	b.drop = 4.0
	b.color = Kit.BUTTER if rich else Kit.FAINT
	b.pad(6, 4)
	b.quiet = true
	b.custom_minimum_size.y = 50.0
	var v := Kit.vbox(-4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	if word != "":
		v.add_child(Kit.label(word, 15, Kit.INK, 1, HORIZONTAL_ALIGNMENT_CENTER))
	var p := Kit.price(cost, 18)
	if not rich:
		p.modulate.a = 0.6
	v.add_child(p)
	b.body.add_child(v)
	b.pressed.connect(func() -> void:
		if not Save.spend(cost):
			Sound.play("nope")
			app.toast("You need %s more treats" % D.fmt(ceilf(cost - Save.treats)))
			return
		b.disabled = true # until the list is redrawn, so nobody pays twice
		Sound.play("buy")
		Save.buzz(15)
		done.call()
		Save.commit()
		_fill.call_deferred())
	return b

func _maxed() -> Kit.Chunky:
	var b := _small("Max", Kit.GREEN)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return b

func _training(id: String) -> void:
	var it: Dictionary = D.TRAINING[id]
	var l: int = Save.training.get(id, 0)
	var now: String = it.show % (it.per * l) if l > 0 else ""
	var act: Control = _maxed() if l >= it.max else _pay(D.cost_of(it, l), "Train", func() -> void: Save.training[id] = l + 1)
	_row("appetite" if id == "belly" else id, it.name, "Level %d of %d" % [l, it.max], it.text + ".", now, [act])

func _helper(id: String) -> void:
	var it: Dictionary = D.HELPERS[id]
	var l: int = Save.helpers.get(id, 0)
	var now := "%s treats a minute, %s" % [D.fmt(it.idle * maxi(1, l)), D.helper_shows(id, maxi(1, l))]
	var act: Control = _maxed() if l >= it.max else _pay(D.cost_of(it, l), "Hire" if l == 0 else "Upgrade", func() -> void: Save.helpers[id] = l + 1)
	_row(id, it.name, "Level %d of %d" % [l, it.max], it.text + ".", now, [act])

func _toy(id: String) -> void:
	var it: Dictionary = D.TOYS[id]
	var l: int = Save.toys.get(id, 0)
	var acts: Array = []
	if l == 0:
		acts.append(_pay(it.price, "Buy", func() -> void:
			Save.toys[id] = 1
			Save.toy = id))
	else:
		if Save.toy == id:
			var b := _small("Taking it", Kit.GREEN)
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			acts.append(b)
		else:
			var b := _small("Take", Kit.MILK)
			b.pressed.connect(func() -> void:
				Save.toy = id
				Save.commit()
				_fill.call_deferred())
			acts.append(b)
		if l < D.TOY_MAX:
			acts.append(_pay(D.toy_upgrade_cost(id, l), "Upgrade", func() -> void: Save.toys[id] = l + 1))
	var power: String = "%s %.1f seconds" % [it.power, it.base * D.toy_power(maxi(1, l))]
	_row(id, it.name, "Level %d of %d" % [l, D.TOY_MAX] if l > 0 else "", it.text, power, acts)
