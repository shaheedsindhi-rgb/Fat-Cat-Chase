extends "res://game/ui/screen.gd"
## The leaderboard of the endless mode.

const Board = preload("res://game/board.gd")
const MEDALS := [Color("ffcf3f"), Color("d3dbe8"), Color("e8a05c")]

var _scroll: ScrollContainer
var _mine: Control

func build() -> void:
	var col := page("Leaderboard", false)
	var note := Kit.hbox(10)
	note.add_child(Kit.icon("trophy", 52.0))
	note.add_child(Kit.label("Midnight feast. This is the trial board: it stays on this phone, so pass the phone around and beat each other.", 16, Kit.INK, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
	col.add_child(Kit.panel(note, Kit.PAPER, 18, 9.0))
	var list := Kit.vbox(6)
	_scroll = Kit.scroll(list)
	col.add_child(_scroll)
	var rows := Board.rows()
	for r: Dictionary in rows:
		var c := _row(r)
		list.add_child(c)
		if r.me:
			_mine = c
	if Save.board.is_empty():
		var l := Kit.label("Your name could be here. Play once to get on the board.", 17, Color.WHITE, 1, HORIZONTAL_ALIGNMENT_CENTER, true)
		list.add_child(Kit.margin(l, 10.0))
	list.add_child(_end())
	var go := Kit.button("Play Midnight feast", "pri", 22) if Save.feast_open() else Kit.button("Finish 1-3 to play", "plain", 20)
	go.pressed.connect(func() -> void:
		if app.under() == "card":
			app.close()                 # that is where we came from
		elif Save.feast_open():
			app.open("card", {"level": -1})
		else:
			app.go("title"))
	col.add_child(Kit.margin(go, 0.0, 0.0, 0.0, 14.0 + Kit.safe_bottom))
	if _mine != null:
		_show_mine()

func _end() -> Control:
	var c := Kit.gap(false)
	c.custom_minimum_size.y = 6.0
	return c

func _show_mine() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(_mine):
		_scroll.scroll_vertical = int(_mine.position.y - _scroll.size.y * 0.5 + _mine.size.y * 0.5)

func _row(r: Dictionary) -> Control:
	var h := Kit.hbox(9)
	var rank := Kit.label(str(r.rank), 22, Kit.INK, 2, HORIZONTAL_ALIGNMENT_CENTER)
	rank.custom_minimum_size = Vector2(38.0, 38.0)
	rank.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if r.rank <= 3:
		rank.add_theme_stylebox_override("normal", Kit.style(MEDALS[r.rank - 1], 19))
	h.add_child(rank)
	h.add_child(Kit.icon(r.icon, 46.0) if r.rival else Kit.icon("fur_" + r.fur, 50.0, "thumbs"))
	var v := Kit.vbox(-3)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var who := Kit.label(r.name, 19, Kit.INK, 2)
	who.clip_text = true
	who.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(who)
	var sub := "Game character" if r.rival else "%d mice, x%d" % [r.caught, r.combo]
	var under := Kit.label(sub, 15, Kit.SOFT, 1)
	under.clip_text = true
	v.add_child(under)
	h.add_child(v)
	h.add_child(Kit.label(D.comma(r.score), 20, Kit.INK, 2, HORIZONTAL_ALIGNMENT_RIGHT))
	var bg: Color = Kit.BUTTER if r.me else (Color("bfe3df") if r.rival else Kit.MILK)
	var p := Kit.panel(h, bg, 16, 0.0)
	(p.get_child(0) as MarginContainer).add_theme_constant_override("margin_left", 9)
	(p.get_child(0) as MarginContainer).add_theme_constant_override("margin_right", 13)
	(p.get_child(0) as MarginContainer).add_theme_constant_override("margin_top", 6)
	(p.get_child(0) as MarginContainer).add_theme_constant_override("margin_bottom", 6)
	return p

func refresh() -> void:
	app.swap("board", data)
