extends "res://game/ui/screen.gd"
## Comic pages. Tap for the next panel. This is a game about tapping fast, so
## a panel has to be up for a moment before a tap counts.

const Story = preload("res://game/story.gd")
const StoryArt = preload("res://game/story_art.gd")
const StoryBits = preload("res://game/story_bits.gd")
const PaintLayer = preload("res://game/paint_layer.gd")
const READ := 0.75
const GAP := 10.0


## One picture with its words.
class Frame extends Control:
	var id := ""
	var t := 0.0
	var art: StoryArt
	var _back := PaintLayer.new()
	var _front := PaintLayer.new()

	func _init(p_id: String) -> void:
		id = p_id
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		art = StoryBits.new() if Story.world_of(id) >= 0 else StoryArt.new()
		art.wear = Save.wear
		art.fat = Save.fat
		art.ready_for(id)
		var stage := Control.new()
		stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.clip_contents = true
		add_child(stage)
		Kit.full(stage)
		# a touch smaller than its frame, whose corners are round
		stage.offset_left = 2.0
		stage.offset_top = 2.0
		stage.offset_right = -2.0
		stage.offset_bottom = -2.0
		_back.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_back.painter = func(ci: CanvasItem) -> void: art.back(ci, id)
		_front.painter = func(ci: CanvasItem) -> void: art.front(ci, id)
		stage.add_child(_back)
		stage.add_child(_front)
		var edge := Panel.new()
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		edge.add_theme_stylebox_override("panel", Kit.style(Color.TRANSPARENT, 4, 4))
		add_child(edge)
		Kit.full(edge)

	func _process(dt: float) -> void:
		t += minf(dt, 0.1)
		art.w = size.x
		art.h = size.y
		art.t = t
		pivot_offset = size * 0.5
		_back.queue_redraw()
		_front.queue_redraw()


## What the owner says, with a tail that points at her.
class Voice extends PanelContainer:
	var aim := Vector2.ZERO       ## where her mouth is, inside the panel
	func _init(l: Label) -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s := Kit.style(Kit.MILK, 18)
		s.content_margin_left = 13.0
		s.content_margin_right = 13.0
		s.content_margin_top = 8.0
		s.content_margin_bottom = 9.0
		add_theme_stylebox_override("panel", s)
		add_child(l)
	func _draw() -> void:
		var tip := aim - position
		var x := clampf(tip.x, 30.0, size.x - 30.0)
		var y := size.y - 3.0
		tip = Vector2(clampf(tip.x, x - 34.0, x + 34.0), clampf(tip.y, y + 14.0, y + 34.0))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 13.0, y), Vector2(x + 13.0, y), tip]), Kit.INK)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 8.5, y - 1.0), Vector2(x + 8.5, y - 1.0), tip.lerp(Vector2(x, y), 0.26)]), Kit.MILK)


var _pages: Array = []        ## [[picture, voice, words], ...] for every page
var _names: Array[String] = []
var _title: Kit.Heading
var _page := 0
var _up := 0                  ## panels showing on this page
var _wait := 0.0              ## how long the newest one has been up
var _auto := 0.0              ## when the next one comes by itself
var _over := false
var _sheet: Control
var _spots: Array[Rect2] = []
var _hint: Label
var _go: Kit.Chunky


func build() -> void:
	solid = true
	for id: String in data.parts:
		for page_: Array in Story.pages(id):
			_pages.append(page_)
			_names.append(Story.title(id))
	_page = clampi(int(data.get("page", 0)), 0, _pages.size() - 1)
	var bg := ColorRect.new()
	bg.color = Kit.DEEP
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.gui_input.connect(_touched)
	add_child(bg)
	Kit.full(bg)
	_sheet = Control.new()
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sheet)
	Kit.full(_sheet)
	_title = Kit.heading("", 24.0, Kit.BUTTER)
	add_child(_title)
	_title.position = Vector2(maxf(10.0, (app.size.x - 600.0) * 0.5), Kit.safe_top + 11.0)
	_title.size = Vector2(app.size.x - _title.position.x - 100.0, 40.0)
	var skip := Kit.button("Skip", "plain", 17)
	skip.custom_minimum_size = Vector2(78.0, 44.0)
	skip.pad(12, 4)
	skip.pressed.connect(_finish)
	add_child(skip)
	skip.position = Vector2(app.size.x - 88.0, Kit.safe_top + 8.0)
	_hint = Kit.label("Tap to go on", 18, Color("bfe9ec"), 1, HORIZONTAL_ALIGNMENT_CENTER)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_top = -58.0 - Kit.safe_bottom
	_hint.offset_bottom = -24.0 - Kit.safe_bottom
	_go = Kit.button(data.get("last", "Go on"), "pri", 23, data.get("small", ""))
	_go.visible = false
	_go.pressed.connect(_finish)
	add_child(_go)
	var wide := minf(app.size.x, 600.0) - 20.0
	_go.size = Vector2(wide, maxf(62.0, _go.get_combined_minimum_size().y))
	_go.position = Vector2((app.size.x - wide) * 0.5, app.size.y - Kit.safe_bottom - 10.0 - _go.size.y)
	_open_page(int(data.get("up", 1)))

## The phone's back button skips, like the button does.
func back() -> void:
	_finish()

func _open_page(show_now := 1) -> void:
	clear(_sheet)
	_spots.clear()
	_up = 0
	var page_: Array = _pages[_page]
	_title.set_text(_names[_page].to_upper())
	var wide := minf(app.size.x, 600.0) - 20.0
	var left: float = (app.size.x - wide) * 0.5
	var y := Kit.safe_top + 62.0
	var room: float = app.size.y - Kit.safe_bottom - 84.0 - y - GAP * (page_.size() - 1)
	var tall := floorf(room / page_.size())
	if Story.world_of(page_[0][0]) >= 0:
		# these are meant to be nearly square
		var most := floorf(wide * 1.14)
		y += maxf(0.0, (tall - most) * page_.size() * 0.42)
		tall = minf(tall, most)
	for i in page_.size():
		_spots.append(Rect2(left, y, wide, tall))
		y += tall + GAP
	for i in clampi(show_now, 1, page_.size()):
		_show_next(i < show_now - 1)

func _show_next(quietly := false) -> void:
	var item: Array = _pages[_page][_up]
	var spot := _spots[_up]
	_up += 1
	data.page = _page
	data.up = _up
	_wait = 0.0
	_auto = 1.9 + 0.05 * String(item[2]).length()
	var f := Frame.new(item[0])
	_sheet.add_child(f)
	f.position = spot.position
	f.size = spot.size
	f.pivot_offset = spot.size * 0.5
	_words(f, item)
	_hint.modulate.a = 0.0
	var last: bool = _up == _pages[_page].size() and _page == _pages.size() - 1
	_go.visible = last
	_hint.visible = not last
	if last:
		# not at once, or a tap meant for the picture would land on it
		_go.modulate.a = 0.0
		_go.disabled = true
		var show_go := create_tween()
		show_go.tween_interval(READ + 0.35)
		show_go.tween_callback(func() -> void: _go.disabled = false)
		show_go.tween_property(_go, "modulate:a", 1.0, 0.2)
	if Story.MUSIC.has(item[0]):
		Sound.music(Story.MUSIC[item[0]])
	elif Story.world_of(item[0]) >= 0:
		Sound.music(Story.D.WORLDS[Story.world_of(item[0])].id)
	if quietly:
		return
	Sound.play("hop", 0.8 + 0.12 * _up)
	if Story.SOUNDS.has(item[0]):
		Sound.play(Story.SOUNDS[item[0]])
	f.modulate.a = 0.0
	f.scale = Vector2(0.84, 0.84)
	f.rotation = -0.035 if _up % 2 else 0.035
	var tw := create_tween().set_parallel()
	tw.tween_property(f, "modulate:a", 1.0, 0.12)
	tw.tween_property(f, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(f, "rotation", 0.0, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _words(f: Frame, item: Array) -> void:
	var said: String = item[2]
	var told: bool = item[1] == ""
	var l := Kit.label(said, 18, Kit.INK, 1, HORIZONTAL_ALIGNMENT_LEFT if told else HORIZONTAL_ALIGNMENT_CENTER, true)
	var widest := 0.0
	for line in said.split("\n"):
		widest = maxf(widest, l.label_settings.font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x)
	l.custom_minimum_size.x = minf(f.size.x - 50.0, widest + 6.0)
	if told:
		var box_ := PanelContainer.new()
		box_.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s := Kit.style(Kit.BUTTER, 5)
		s.content_margin_left = 11.0
		s.content_margin_right = 11.0
		s.content_margin_top = 6.0
		s.content_margin_bottom = 7.0
		box_.add_theme_stylebox_override("panel", s)
		box_.add_child(l)
		f.add_child(box_)
		box_.position = Vector2(10.0, 10.0)
		return
	var v := Voice.new(l)
	v.aim = StoryArt.MOUTHS.get(item[0], Vector2(0.5, 0.5)) * f.size
	f.add_child(v)
	v.reset_size()
	var big := v.get_combined_minimum_size()
	# beside her head if there is room above the others, else over it
	var high := maxf(10.0, v.aim.y - big.y - 130.0) if f.size.y > 500.0 else 10.0
	var x := v.aim.x - big.x * 0.8 if high > 10.0 else (10.0 if v.aim.x > f.size.x * 0.5 else f.size.x - big.x - 10.0)
	if Story.world_of(item[0]) >= 0:
		# a mouse is small, so its bubble sits right on top
		high = maxf(10.0, v.aim.y - big.y - 34.0)
		x = v.aim.x - big.x * 0.6
	v.position = Vector2(clampf(x, 10.0, f.size.x - big.x - 10.0), high)
	v.pivot_offset = Vector2(big.x * 0.5, big.y)
	v.scale = Vector2.ZERO
	var tw := v.create_tween()
	tw.tween_interval(0.3)
	tw.tween_property(v, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _process(dt: float) -> void:
	if _over:
		return
	_wait += dt
	_hint.modulate.a = clampf((_wait - 1.2) * 2.0, 0.0, 1.0) * (0.72 + 0.28 * sin(_wait * 4.0))
	if _up < _pages[_page].size() and _wait > _auto:
		_show_next()

func _touched(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_on()

func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_RIGHT]:
		_on()

func _on() -> void:
	if _over or _wait < READ:
		return
	if _up < _pages[_page].size():
		_show_next()
	elif _page < _pages.size() - 1:
		_page += 1
		_open_page()
	elif not _go.visible:
		_finish()

func _finish() -> void:
	if _over or app.busy():
		return
	_over = true
	for id: String in data.parts:
		if Story.PARTS.has(id):
			Story.mark(id)
	Save.commit()
	# straight on to the chase with the music of that world
	if Story.world_of(data.parts[-1]) < 0 or not (data.parts[-1][0] in ["l", "n"]):
		Sound.music("home")
	(data.then as Callable).call()
