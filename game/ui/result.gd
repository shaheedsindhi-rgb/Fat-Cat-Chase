extends "res://game/ui/screen.gd"
## The owner comes to see how many rats you caught, and pays up.

const Board = preload("res://game/board.gd")

var r: Dictionary
var _points: Kit.Heading
var _who: Control
var _asked := false
var _stars: Array[TextureRect] = []
var _sum: Label
var _total := 0.0
var _shown := 0.0

func build() -> void:
	place = "result"
	r = data
	var side := maxf(0.0, (app.size.x - 600.0) * 0.5)
	var dock := PanelContainer.new()
	var s := Kit.style(Kit.SEA, 26)
	s.corner_radius_bottom_left = 0
	s.corner_radius_bottom_right = 0
	s.border_width_bottom = 0
	dock.add_theme_stylebox_override("panel", s)
	dock.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(dock)
	dock.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	dock.grow_vertical = Control.GROW_DIRECTION_BEGIN
	dock.offset_left = side
	dock.offset_right = -side
	box = dock
	var col := Kit.vbox(8)
	dock.add_child(Kit.margin(col, 14.0, 6.0, 14.0, 14.0 + Kit.safe_bottom))

	var title := "Level cleared" if r.cleared else ("Too many bumps" if r.get("why", "") == "hurt" else "They got away")
	if r.endless:
		title = "New best" if r.best else "Feast over"
	elif r.cleared and r.boss:
		title = "World cleared"
	col.add_child(Kit.heading(title, 36.0, Kit.BUTTER if r.cleared or r.endless else Color.WHITE, 0.5))
	if r.cleared:
		var row := Kit.hbox(2)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		for i in 3:
			var ic := Kit.icon("star_off", 60.0)
			row.add_child(ic)
			_stars.append(ic)
		col.add_child(row)
	if r.endless or r.cleared:
		_points = Kit.heading("0 points", 27.0 if r.cleared else 34.0, Color.WHITE, 0.5)
		col.add_child(_points)

	var v := Kit.vbox(3)
	col.add_child(Kit.panel(v, Kit.PAPER, 18, 12.0))
	if r.endless:
		_who = VBoxContainer.new()
		_who.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(_who)
		_fill_who()
	else:
		v.add_child(Kit.label(_line(), 18, Kit.INK, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
		if r.cleared:
			v.add_child(Kit.label(_goal(), 16, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(Kit.Dots.new())
	_pay_row(v, "%d of %d mice" % [r.caught, r.total] if not r.endless else "%d mice, best multiplier x%d" % [r.caught, r.combo], r.treats)
	_pay_row(v, D.REWARDS[r.tier].name, r.reward)
	if r.has("bonus") and r.bonus > 0.0:
		v.add_child(Kit.label("Includes +%d%% for making it harder" % roundi(r.bonus * 100.0), 16, Color("a82a14"), 1))
	v.add_child(Kit.Dots.new())
	var h := Kit.hbox(6)
	h.add_child(Kit.label("Your treats", 19, Kit.INK, 2))
	h.add_child(Kit.gap())
	h.add_child(Kit.icon("treat", 28.0, "things"))
	_total = Save.treats
	_shown = maxf(0.0, _total - r.treats - r.reward)
	_sum = Kit.label(D.fmt(_shown), 21, Kit.INK, 2)
	h.add_child(_sum)
	v.add_child(h)

	for item: Array in _news():
		var n := Kit.hbox(10)
		n.add_child(Kit.icon(item[0], 50.0, item[1]))
		n.add_child(Kit.label(item[2], 17, Kit.INK, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
		if item.size() > 3:
			var b := Kit.Chunky.new()
			b.radius = 14
			b.drop = 4.0
			b.color = Kit.BUTTER
			b.pad(12, 6)
			b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			b.body.add_child(Kit.label("Put it on", 17, Kit.INK, 2))
			b.pressed.connect(func() -> void:
				Save.wear.hat = item[3]
				Save.commit()
				app.home.pet()
				Sound.play("wear")
				b.queue_free())
			n.add_child(b)
		col.add_child(Kit.panel(n, Kit.MILK, 16, 8.0))

	var acts := Kit.hbox(10)
	var home := Kit.round_button("back", 58.0)
	home.radius = 18
	home.pressed.connect(func() -> void: app.go("title"))
	acts.add_child(home)
	var shop := Kit.button("Shop" if not r.endless else "Leaders", "sec", 20)
	shop.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop.size_flags_stretch_ratio = 0.7
	shop.pressed.connect(func() -> void:
		if r.endless:
			app.open("board")
		else:
			app.go("shop"))
	acts.add_child(shop)
	var next: Kit.Chunky
	if r.endless or not r.cleared:
		next = Kit.button("Try again", "pri", 22)
		next.pressed.connect(func() -> void: app.start_chase(r.level, app.mods_now))
	elif r.level + 1 < D.LEVEL_COUNT:
		next = Kit.button("Next chase", "pri", 22, D.level(r.level + 1).id)
		next.pressed.connect(func() -> void: app.start_chase(r.level + 1, []))
	else:
		next = Kit.button("Map", "pri", 22)
		next.pressed.connect(func() -> void: app.go("map"))
	next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	acts.add_child(next)
	col.add_child(acts)

	app.home.visit(r.tier)
	dock.resized.connect(func() -> void:
		# keep the scales in view above the panel, however tall it is
		app.home.want_floor = clampf((app.size.y - dock.size.y - 82.0) / app.size.y, 0.3, 0.47))
	_play()

func back() -> void:
	app.go("title")

## Who made this score, and what place that is.
func _fill_who() -> void:
	clear(_who)
	var h := Kit.hbox(9)
	h.add_child(Kit.icon("trophy", 50.0))
	var v := Kit.vbox(-3)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var named: bool = not r.get("entry", {}).is_empty()
	var big := ""
	var small := ""
	if named and not r.entry.better:
		big = r.entry.name
		small = "Your best is still %s." % D.comma(Board.best_of(r.entry.name))
	elif named:
		big = r.entry.name
		small = "%s place on the leaderboard." % D.nth(r.place)
	else:
		big = "%s place" % D.nth(r.place)
		small = "Not on the board yet." if r.score > 0 else "No points, no place."
	var l := Kit.label(big, 21, Kit.INK, 2)
	l.clip_text = true
	v.add_child(l)
	v.add_child(Kit.label(small, 16, Kit.SOFT, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
	h.add_child(v)
	if r.score > 0:
		var b := Kit.Chunky.new()
		b.radius = 14
		b.drop = 4.0
		b.color = Kit.BUTTER
		b.pad(12, 7)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.body.add_child(Kit.label("Not you?" if named else "Add name", 17, Kit.INK, 2))
		b.pressed.connect(ask)
		h.add_child(b)
	_who.add_child(h)

func ask() -> void:
	var now: String = r.entry.name if not r.get("entry", {}).is_empty() else Save.player
	app.open("name", {"score": r.score, "place": r.place, "now": now, "then": _named})

func _named(who: String) -> void:
	if not r.get("entry", {}).is_empty():
		Board.take_back(r.entry)
	Save.player = who
	r.was = Board.best_of(who)
	r.place = Board.place(r.score, who)
	r.entry = Board.add(who, {"score": r.score, "waves": r.waves, "caught": r.caught, "combo": r.combo})
	Save.commit()
	Sound.play("star3")
	_fill_who()

## What it takes to get the next star, or how this compares to last time.
func _goal() -> String:
	var need: Array = D.level(r.level).stars
	if r.stars < 2:
		return "Second star: %s points." % D.comma(need[1])
	if r.stars < 3:
		if r.score >= need[2]:
			return "Third star: let nobody get away."
		return "Third star: %s points%s." % [D.comma(need[2]), "" if r.escaped == 0 else " and nobody gets away"]
	if r.get("best", false):
		return "Three stars, and your best score here."
	return "Three stars. Your best here is %s." % D.comma(Save.scores.get(r.level, r.score))

func _line() -> String:
	if r.level == D.LEVEL_COUNT - 1 and r.cleared and r.first:
		return "Every world, every boss. The moon is yours, and so is the sofa."
	return D.REWARDS[r.tier].line

func _pay_row(v: Container, text: String, n: int) -> void:
	var h := Kit.hbox(5)
	var l := Kit.label(text, 18, Kit.INK, 1)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	h.add_child(l)
	h.add_child(Kit.label("+" + D.fmt(n), 18, Color("a82a14"), 2))
	v.add_child(h)

func _news() -> Array:
	var out: Array = []
	if r.has("loot"):
		out.append(["hat_" + r.loot, "thumbs", "New hat: %s." % D.WARDROBE.hat.items[r.loot].name, r.loot])
	if r.get("feast", false):
		out.append(["trophy", "icons", "Midnight feast is open: the endless mode, with a leaderboard."])
	if r.has("opened"):
		for id: String in r.opened:
			out.append([id, "icons", "New on the map: %s. %s" % [D.MODIFIERS[id].name, D.MODIFIERS[id].text]])
	if not r.cleared and not r.endless and out.is_empty():
		var why: String = "Every bump costs half a heart. Jump over things, and stay down under a blue sign." if r.get("why", "") == "hurt" and Save.fails.get(r.level, 0) < 2 else "Training in the shop makes the cat faster." if Save.fails.get(r.level, 0) < 2 else "The mice will run a little slower next time."
		out.append(["paws", "icons", why])
	return out.slice(0, 2)

func _play() -> void:
	var tw := create_tween()
	tw.tween_interval(0.35)
	if _points != null:
		tw.tween_method(func(q: float) -> void:
			_points.set_text("%s points" % D.comma(roundi(r.score * q))), 0.0, 1.0, minf(1.1, 0.35 + r.score / 9000.0))
		if r.endless and r.best:
			tw.tween_callback(func() -> void:
				Sound.play("star3")
				Save.buzz(60))
	for i in _stars.size():
		if i >= r.stars:
			break
		tw.tween_callback(func() -> void:
			var ic := _stars[i]
			ic.texture = Art.icon("star_on")
			ic.pivot_offset = ic.size * 0.5
			ic.scale = Vector2(0.2, 0.2)
			ic.rotation = -0.8
			var t2 := create_tween().set_parallel()
			t2.tween_property(ic, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t2.tween_property(ic, "rotation", 0.0, 0.3)
			Sound.play("star%d" % (i + 1))
			Save.buzz(20))
		tw.tween_interval(0.28)
	tw.tween_interval(0.25)
	var last := [-1.0]
	tw.tween_method(func(q: float) -> void:
		_sum.text = D.fmt(lerpf(_shown, _total, q))
		if q - last[0] > 0.08:
			last[0] = q
			if _total > _shown:
				Sound.play("count", 0.9 + q * 0.6), 0.0, 1.0, 0.9)
	if r.endless and r.score > 0 and Save.player == "":
		tw.tween_callback(func() -> void:
			# the first time, ask who is playing
			if not _asked and app.top() == "result":
				_asked = true
				ask())
