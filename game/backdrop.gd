extends RefCounted
## Paints one world: a stack of wide pictures that slide at different
## speeds, and the floor in front of them. y = 0 is the floor line.

const Pen = preload("res://game/pen.gd")
const SKY := {
	"kitchen": [Color("ffe7ad"), Color("ffd98c")],
	"garden": [Color("6fd0ee"), Color("c9f1ee"), Color("fff4c6")],
	"roofs": [Color("241a57"), Color("5a2f86"), Color("b34f8f"), Color("ff9a76")],
	"sewer": [Color("152436"), Color("1c3a47")],
	"moon": [Color("120c33"), Color("241a5c"), Color("4a3390")],
}

class Layer:
	var tex: Texture2D
	var p := 0.0      ## how fast it slides: 0 stays put, 1 moves with the floor
	var w := 0.0
	var h := 0.0
	var y := 0.0
	var drift := 0.0

var id := "kitchen"
var layers: Array[Layer] = []
var floors: Array[Layer] = []
var _extra: Dictionary = {}
static var _stars := PackedVector3Array()


func _init(world_id: String) -> void:
	id = world_id
	var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/worlds/layers.json"))
	for i in 9:
		var key := "worlds/%s_%d" % [id, i]
		if info.has(key):
			layers.append(_layer(key, info[key]))
		key = "worlds/%s_floor%d" % [id, i]
		if info.has(key):
			floors.append(_layer(key, info[key]))
	match id:
		"roofs": _extra = {"row0": _pic("roofs_row0"), "row1": _pic("roofs_row1"), "ridge": _pic("roofs_ridge"), "sky": _pic("sky_roofs")}
		"sewer": _extra = {"ledge": _pic("sewer_ledge")}
		"garden", "moon": _extra = {"sky": _pic("sky_" + id)}
	if _stars.is_empty():
		var r := RandomNumberGenerator.new()
		r.seed = 77
		for i in 90:
			_stars.append(Vector3(r.randf(), r.randf(), r.randf()))

func _pic(name_: String) -> Texture2D:
	return Art.picture("worlds/" + name_)

func _layer(key: String, info: Dictionary) -> Layer:
	var l := Layer.new()
	l.tex = Art.picture(key)
	l.p = info.p
	l.w = info.w
	l.h = info.h
	l.y = info.get("y", -float(info.h))
	l.drift = info.get("drift", 0.0)
	return l


## Must be called on a canvas item that repeats its textures.
## w, top, depth: size of the view in units. focus: where the cat stands.
func draw(p: Pen, w: float, top: float, depth: float, zoom: float, focus: float, cam: float, t: float) -> void:
	var sky: Array = SKY[id]
	var n := sky.size() - 1
	for i in n:
		p.fade_rect(0.0, -top + top * i / n - 1.0, w, top / n + 2.0, sky[i], sky[i + 1])
	match id:
		"garden": _sun(p, w * 0.76, -top * 0.8, 1.0)
		"roofs":
			_twinkle(p, w, top, 50, 0.62, t)
			_sun(p, w * 0.7, -top * 0.74, 1.0)
		"moon":
			_twinkle(p, w, top, 90, 0.9, t)
			_sun(p, w * 0.27, -top * 0.74, 1.0)
	for l in layers:
		_slide(p, l.tex, l.w, l.y, l.h, cam * l.p + l.drift * t, w, focus, (1.0 + (zoom - 1.0) * l.p) / zoom)
	_alive(p, w, top, cam, t)
	_floor(p, w, depth, focus, cam, t)

func _sun(p: Pen, x: float, y: float, k: float) -> void:
	p.ci.draw_set_transform_matrix(p.m)
	p.ci.draw_texture_rect(_extra.sky, Rect2(x - 120.0 * k, y - 120.0 * k, 240.0 * k, 240.0 * k), false)

func _twinkle(p: Pen, w: float, top: float, n: int, deep: float, t: float) -> void:
	for i in n:
		var s := _stars[i]
		var r := 0.8 + s.z * s.z * 1.9
		var c := Color("ffe58a") if i % 8 == 0 else Color.WHITE
		c.a = 0.3 + 0.7 * absf(sin(t * (0.5 + s.z) + i))
		p.oval(s.x * w, -top + s.y * top * deep, r, r, c)

## One picture, repeated from edge to edge.
func _slide(p: Pen, tex: Texture2D, w: float, y: float, h: float, shift: float, view_w: float, focus: float, k := 1.0) -> void:
	var size := tex.get_size()
	var px := size.x / w
	var x0 := fposmod(shift - focus / k, w)
	p.ci.draw_set_transform_matrix(p.m)
	p.ci.draw_texture_rect_region(tex, Rect2(0.0, y * k, view_w, h * k), Rect2(x0 * px, 1.0, view_w / k * px, size.y - 2.0))

func _floor(p: Pen, w: float, depth: float, focus: float, cam: float, t: float) -> void:
	match id:
		"garden", "moon":
			for l in floors:
				_slide(p, l.tex, l.w, l.y, l.h, cam * l.p, w, focus)
			var last := floors[floors.size() - 1]
			if last.y + last.h < depth:
				p.rect(0.0, last.y + last.h - 2.0, w, depth, Color("1f6b45") if id == "garden" else Color("8c4a1c"))
		"roofs":
			p.rect(0.0, 0.0, w, depth, Color("6c2c50"))
			var y := 26.0
			for r in 12:
				if y > depth + 10.0:
					break
				var s := 1.0 + r * 0.16
				_slide(p, _extra["row%d" % (r % 2)], 116.0 * s, y - 4.0, 46.0 * s, cam * (1.0 + r * 0.14) + (29.0 * s if r % 2 else 0.0), w, focus)
				y += 32.0 * s * 0.82
			_slide(p, _extra.ridge, 74.0, -2.0, 26.0, cam, w, focus)
			p.fade_rect(0.0, 0.0, w, depth, Color(0.118, 0.047, 0.235, 0.0), Color(0.118, 0.047, 0.235, 0.62))
		"sewer":
			p.fade_rect(0.0, 50.0, w, depth * 0.45, Color("7fc243"), Color("2c6b4a"))
			p.fade_rect(0.0, 50.0 + depth * 0.45, w, depth * 0.6, Color("2c6b4a"), Color("123440"))
			for i in 16:
				var y := 92.0 + i * i * 1.7 + i * 7.0
				var span := w + 260.0
				var x := fposmod(i * 197.0 - cam * (1.0 + y * 0.004) + sin(t * 0.8 + i) * 18.0, span) - 130.0
				p.oval(x, y, (40.0 + (i * 31) % 70) * (1.0 + y * 0.003), 2.6 + y * 0.012, Color("c4f06a80") if i % 3 else Color("e6ffb080"))
			var far := w + 900.0
			p.img_at(Art.things, "duck", fposmod(420.0 - cam * 1.35, far) - 200.0, 172.0 + sin(t * 1.6) * 5.0, 1.0, sin(t * 1.3) * 0.08)
			_slide(p, _extra.ledge, 1080.0, 0.0, 100.0, cam, w, focus)
			p.fade_rect(0.0, 60.0, w, depth, Color(0.024, 0.063, 0.118, 0.0), Color(0.024, 0.063, 0.118, 0.6))

func _alive(p: Pen, w: float, top: float, cam: float, t: float) -> void:
	match id:
		"garden":
			for i in 3:
				var x := fposmod(i * 260.0 + t * 26.0 - cam * 0.7, w + 120.0) - 60.0
				var y := -190.0 - i * 62.0 + sin(t * 1.7 + i * 2.0) * 26.0
				var f := absf(sin(t * 11.0 + i))
				var c: Color = [Color("ff8fb1"), Color("ffd84d"), Color("8fd3ff")][i]
				p.oval(x - 6.0 * f - 1.0, y - 3.0, 7.0 * f + 1.0, 8.0, c, -0.3)
				p.oval(x + 6.0 * f + 1.0, y - 3.0, 7.0 * f + 1.0, 8.0, c, 0.3)
				p.oval(x, y - 1.0, 1.6, 7.0, Pen.INK)
		"sewer":
			for i in 5:
				var q := fposmod(t * 0.55 + i * 0.23, 1.0)
				if q < 0.8:
					p.oval(fposmod(i * 233.0 - cam * 0.52, w + 80.0) - 40.0, -390.0 + q * q * 600.0, 3.0, 5.0, Color("c4f06a"))
		"moon":
			var q := fposmod(t * 0.11, 1.0)
			if q < 0.22:
				var a := Vector2(w * (1.1 - q * 5.0), -top * (0.95 - q * 1.2))
				p.stroke(PackedVector2Array([a, a + Vector2(70.0, -32.0)]), 2.6, Color(1, 1, 1, 0.9))
