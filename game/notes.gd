extends Control
## Short messages during a chase: lessons, and a card for everything new.
## They sit on the floor, under the cat, where they cover nothing.

const Kit = preload("res://game/kit.gd")
const D = preload("res://game/data.gd")

var ground := 590.0
var hint_text := ""
var _hint: PanelContainer
var _hint_label: Label
var _card: PanelContainer
var _queue: Array = []
var _card_t := 0.0
var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Kit.full(self)
	_hint_label = Kit.label("", 21, Kit.INK, 2, HORIZONTAL_ALIGNMENT_CENTER)
	_hint = Kit.panel(_hint_label, Kit.BUTTER, 18, 12.0)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.visible = false
	add_child(_hint)

func wipe() -> void:
	_queue.clear()
	hint("")
	_card_t = 0.0
	if _card != null:
		_card.queue_free()
		_card = null

func hint(text: String) -> void:
	if hint_text == text:
		return
	hint_text = text
	_hint.visible = text != ""
	_hint_label.text = text
	_hint.reset_size()

func meet(type: String) -> void:
	var m: Dictionary = D.MICE[type]
	tell("face_" + type, m.name if D.is_boss(type) else "New: %s" % m.name, m.tip)

## A card with a picture, a line in bold and what there is to say.
func tell(icon: String, title: String, text: String) -> void:
	if _queue.size() < 3:
		_queue.append([icon, title, text])

func busy() -> bool:
	return _card != null

func _process(dt: float) -> void:
	_t += dt
	if _card == null and not _queue.is_empty():
		_show_card(_queue.pop_front())
	if _card != null:
		_card_t -= dt
		var q := clampf((3.6 - _card_t) / 0.22, 0.0, 1.0)
		var out := clampf(_card_t / 0.2, 0.0, 1.0)
		_card.reset_size()
		var home := (size.x - _card.size.x) * 0.5
		_card.position = Vector2(home + (1.0 - q) * (1.0 - q) * size.x, ground + 12.0)
		_card.modulate.a = out
		if _card_t <= 0.0:
			_card.queue_free()
			_card = null
	if _hint.visible:
		_hint.modulate.a = 0.0 if _card != null else 1.0
		_hint.position = Vector2((size.x - _hint.size.x) * 0.5, ground + 26.0 + sin(_t * 5.0) * 4.0)

func _show_card(what: Array) -> void:
	var h := Kit.hbox(11)
	h.add_child(Kit.icon(what[0], 60.0))
	var v := Kit.vbox(-1)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(Kit.label(what[1], 20, Kit.INK, 2))
	v.add_child(Kit.label(what[2], 17, Kit.INK, 1, HORIZONTAL_ALIGNMENT_LEFT, true))
	h.add_child(v)
	_card = Kit.panel(h, Kit.MILK, 18, 9.0)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.custom_minimum_size.x = minf(430.0, size.x - 20.0)
	_card.position = Vector2(size.x * 2.0, ground + 12.0)
	_card_t = 3.6
	add_child(_card)
