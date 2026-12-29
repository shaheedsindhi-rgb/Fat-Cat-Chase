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

## What lies on the floor in front of the chase, in lanes:
## how far down, how far apart, how big, and which things take turns.
const LYING := {
	"kitchen": [[74.0, 1130.0, 1.5, ["sun"]], [104.0, 560.0, 1.05, ["bowl", "crumbs", "egg", "yarn", "spoon"]], [206.0, 860.0, 1.4, ["mat", "prints", "spill", "crumbs"]]],
	"garden": [[150.0, 700.0, 1.3, ["shade"]], [122.0, 520.0, 1.0, ["stones", "daisies", "snail", "shrooms", "puddle"]], [250.0, 640.0, 1.4, ["shrooms", "hose", "daisies", "stones"]]],
	"roofs": [[104.0, 640.0, 1.0, ["window", "pigeon", "moss", "loose", "dish"]], [224.0, 760.0, 1.4, ["prints", "window", "moss", "loose"]]],
	"sewer": [[168.0, 720.0, 1.5, ["glow"]], [124.0, 560.0, 0.95, ["boat", "foam", "bottle", "bone"]], [228.0, 700.0, 1.35, ["lily", "foam", "bone", "bottle"]]],
	"moon": [[132.0, 560.0, 1.0, ["prints", "crystal", "star", "peek", "pit"]], [246.0, 720.0, 1.4, ["pit", "tracks", "star", "crystal"]]],
}

const TILE := 92.0
const RIM := 0.3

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
var _decor: Art.Sheet
static var _stars := PackedVector3Array()
static var _tile_index := PackedInt32Array()
static var _tile_colors := PackedColorArray()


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
	_decor = Art.sheet("decor/" + id)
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
	_alive(p, w, top, cam, t, zoom, focus)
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
		"kitchen":
			_tiles(p, w, depth, focus, cam)
			_lying(p, w, depth, focus, cam, t)
			p.fade_rect(-4.0, 0.0, w + 8.0, depth, Color(0.353, 0.078, 0.196, 0.0), Color(0.353, 0.078, 0.196, 0.34))
		"garden", "moon":
			for l in floors:
				_slide(p, l.tex, l.w, l.y, l.h, cam * l.p, w, focus)
			var last := floors[floors.size() - 1]
			if last.y + last.h < depth:
				p.rect(0.0, last.y + last.h - 2.0, w, depth, Color("1f6b45") if id == "garden" else Color("8c4a1c"))
			_lying(p, w, depth, focus, cam, t)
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
			_lying(p, w, depth, focus, cam, t)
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
			_lying(p, w, depth, focus, cam, t)
			_slide(p, _extra.ledge, 1080.0, 0.0, 100.0, cam, w, focus)
			p.fade_rect(0.0, 60.0, w, depth, Color(0.024, 0.063, 0.118, 0.0), Color(0.024, 0.063, 0.118, 0.6))

## How fast the floor slides, this far down. The same as what is painted there.
func _pace(y: float) -> float:
	match id:
		"kitchen": return 1.0 + y * 0.0034
		"garden": return 1.24 if y < 196.0 else 1.6
		"moon": return 1.42
		"sewer": return 1.0 + y * 0.004
	var at := 26.0
	var r := 0
	while at + 32.0 * (1.0 + r * 0.16) * 0.82 < y:
		at += 32.0 * (1.0 + r * 0.16) * 0.82
		r += 1
	return 1.0 + r * 0.14

func _lying(p: Pen, w: float, depth: float, focus: float, cam: float, t: float) -> void:
	var lanes: Array = LYING[id]
	for i in lanes.size():
		var y: float = lanes[i][0]
		var every: float = lanes[i][1]
		var big: float = lanes[i][2]
		var list: Array = lanes[i][3]
		if y > depth + 30.0:
			continue
		var k := _pace(y)
		var wide := 125.0 * big
		var n := floori((cam - (focus + wide) / k) / every) - 1
		while true:
			var r := fposmod(sin(n * 12.9898 + i * 78.233) * 43758.5453, 1.0)
			var x := focus + ((n + 0.1 + 0.8 * r) * every - cam) * k
			n += 1
			if x > w + wide:
				break
			if x < -wide:
				continue
			var what: String = list[posmod(n, list.size())]
			var down := y + (r - 0.5) * 12.0
			var turn := 0.0
			var size := big
			if id == "sewer":
				# everything here floats
				down += sin(t * 1.7 + n * 2.1) * 3.6
				turn = sin(t * 1.25 + n) * 0.07 if what != "glow" else 0.0
			elif what == "star":
				size *= 1.0 + 0.06 * sin(t * 4.0 + n)
				turn = sin(t * 1.6 + n) * 0.1
			elif what == "snail":
				x += fposmod(t * 5.0, 90.0) - 45.0
			elif what == "pigeon":
				down += absf(sin(t * 2.2 + n)) * -1.6
			p.img_at(_decor, what, x, down, size, turn)

## A tiled floor in perspective. Every dark tile is a shape with a soft rim, so
## its edges are smooth on any phone.
func _tiles(p: Pen, w: float, depth: float, focus: float, cam: float) -> void:
	p.rect(-4.0, 0.0, w + 8.0, depth, Color("fff4dd"))
	var points := PackedVector2Array()
	var y0 := 0.0
	var row := 0
	while y0 < depth:
		var y1 := (pow(1.42, row + 1) - 1.0) / 0.021
		var s0 := 1.0 + y0 * 0.0034
		var s1 := 1.0 + y1 * 0.0034
		var i := floori((cam - focus / s0) / TILE) - 1
		if posmod(i + row, 2) == 0:
			i += 1
		while focus + (i * TILE - cam) * s0 < w + 4.0:
			var a := i * TILE - cam
			var b := a + TILE
			var top_l := Vector2(focus + a * s0, y0)
			var top_r := Vector2(focus + b * s0, y0)
			var low_r := Vector2(focus + b * s1, y1)
			var low_l := Vector2(focus + a * s1, y1)
			points.append_array([
				top_l + Vector2(RIM, RIM), top_r + Vector2(-RIM, RIM), low_r - Vector2(RIM, RIM), low_l + Vector2(RIM, -RIM),
				top_l - Vector2(RIM, RIM), top_r + Vector2(RIM, -RIM), low_r + Vector2(RIM, RIM), low_l + Vector2(-RIM, RIM)])
			i += 2
		y0 = y1
		row += 1
	var n := points.size() / 8
	while _tile_index.size() < n * 30:
		var o := _tile_colors.size()
		for j in 4:
			_tile_colors.append(Color("ff8468"))
		for j in 4:
			_tile_colors.append(Color("ff846800"))
		_tile_index.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
		for j in 4:
			var k := (j + 1) % 4
			_tile_index.append_array([o + j, o + k, o + 4 + k, o + j, o + 4 + k, o + 4 + j])
	p.ci.draw_set_transform_matrix(p.m)
	RenderingServer.canvas_item_add_triangle_array(p.ci.get_canvas_item(), _tile_index.slice(0, n * 30), points, _tile_colors.slice(0, n * 8))
	p.rect(-4.0, 0.0, w + 8.0, 4.0, Color("f2d9ae"))

## Where a spot on one of the layers is right now, however often it comes by.
## x, y as in the picture: from its left side, and up from the floor.
func _spots(i: int, x: float, y: float, w: float, cam: float, t: float, zoom: float, focus: float) -> PackedVector2Array:
	var l := layers[i]
	var k := (1.0 + (zoom - 1.0) * l.p) / zoom
	var x0 := fposmod(cam * l.p + l.drift * t - focus / k, l.w)
	var out := PackedVector2Array()
	var at := (x - x0) * k
	while at > -120.0:
		at -= l.w * k
	while at < w + 120.0:
		if at > -120.0:
			out.append(Vector2(at, -y * k))
		at += l.w * k
	return out

## Everything in the scenery that moves by itself.
func _alive(p: Pen, w: float, top: float, cam: float, t: float, zoom: float, focus: float) -> void:
	match id:
		"kitchen":
			for at in _spots(1, 446.0, 322.0, w, cam, t, zoom, focus):
				# the kettle is on
				for i in 4:
					var q := fposmod(t * 0.55 + i / 4.0, 1.0)
					p.oval(at.x + 6.0 + q * 16.0 + sin(q * 7.0 + i) * 5.0, at.y - q * 74.0, 5.0 + q * 13.0, 4.0 + q * 11.0, Color(1, 1, 1, 0.5 * sin(q * PI)))
			for at in _spots(1, 390.0, 130.0, w, cam, t, zoom, focus):
				p.img_at(Art.bits, "glow", at.x, at.y, 1.25, 0.0, Color(1.0, 0.72, 0.3, 0.16 + 0.07 * sin(t * 7.0) + 0.04 * sin(t * 17.0)))
			# somebody is after the bread up there as well
			var run := fposmod(t * 74.0 + 260.0, 1900.0)
			if run < 640.0 and Art.has_sheet("mice/squeak"):
				for at in _spots(1, fposmod(run - 120.0 + 860.0, 1180.0), 268.0, w, cam, t, zoom, focus):
					var s := Art.sheet("mice/squeak")
					p.img_at(s, s.loop("run", t * 2.6), at.x, at.y, 0.72, 0.0, Color(0.86, 0.9, 0.96))
			_motes(p, w, top, cam, t, Color(1.0, 0.97, 0.85, 0.5), 7, 5.0)
		"garden":
			for i in 3:
				var x := fposmod(i * 260.0 + t * 26.0 - cam * 0.7, w + 120.0) - 60.0
				var y := -190.0 - i * 62.0 + sin(t * 1.7 + i * 2.0) * 26.0
				var f := absf(sin(t * 11.0 + i))
				var c: Color = [Color("ff8fb1"), Color("ffd84d"), Color("8fd3ff")][i]
				p.oval(x - 6.0 * f - 1.0, y - 3.0, 7.0 * f + 1.0, 8.0, c, -0.3)
				p.oval(x + 6.0 * f + 1.0, y - 3.0, 7.0 * f + 1.0, 8.0, c, 0.3)
				p.oval(x, y - 1.0, 1.6, 7.0, Pen.INK)
			# birds, far off
			for i in 4:
				var x := fposmod(i * 34.0 + t * 21.0 - cam * 0.06, w + 700.0) - 90.0
				var y: float = -top * 0.62 + [0.0, 17.0, -13.0, 30.0][i] + sin(t * 0.8) * 9.0
				var f := sin(t * 8.0 + i * 1.3) * 4.4
				p.stroke(PackedVector2Array([Vector2(x - 8.0, y - f), Vector2(x, y + 1.6), Vector2(x + 8.0, y - f)]), 2.6, Color(0.18, 0.36, 0.45, 0.55))
			# petals on the wind
			for i in 7:
				var q := fposmod(t * (0.09 + (i % 3) * 0.025) + i * 0.37, 1.0)
				var x := fposmod(i * 131.0 - t * 34.0 - cam * 0.85, w + 60.0) - 30.0
				p.img_at(Art.bits, "leaf", x + sin(t * 1.4 + i) * 14.0, -330.0 + q * 318.0, 0.36, t * (0.9 + i * 0.2) + i, Color(1.0, 0.72 + (i % 2) * 0.24, 0.82, 0.9 * minf(1.0, (1.0 - q) * 5.0)))
		"roofs":
			for at in _spots(2, 233.0, 284.0, w, cam, t, zoom, focus):
				# somebody has the fire on
				for i in 4:
					var q := fposmod(t * 0.32 + i / 4.0, 1.0)
					p.oval(at.x + q * 24.0 + sin(q * 6.0 + i) * 5.0, at.y - q * 92.0, 6.0 + q * 15.0, 5.0 + q * 12.0, Color(0.72, 0.62, 0.9, 0.34 * sin(q * PI)))
			# bats
			for i in 3:
				var x := w + 60.0 - fposmod(t * (46.0 + i * 9.0) + i * 190.0 + cam * 0.12, w + 520.0)
				var y := -top * (0.6 + 0.07 * i) + sin(t * 2.3 + i * 2.0) * 17.0
				var f := sin(t * 13.0 + i) * 7.0
				var c := Color(0.09, 0.05, 0.22, 0.85)
				p.stroke(PackedVector2Array([Vector2(x - 13.0, y - f), Vector2(x - 6.0, y - 3.0 + f * 0.3), Vector2(x, y + 1.0), Vector2(x + 6.0, y - 3.0 + f * 0.3), Vector2(x + 13.0, y - f)]), 3.6, c)
				p.oval(x, y, 4.0, 4.6, c)
			# fireflies
			for i in 8:
				var x := fposmod(i * 83.0 + sin(t * 0.7 + i) * 26.0 - cam * 0.8, w + 40.0) - 20.0
				var y := -44.0 - (i * 47) % 170 + sin(t * 1.1 + i * 2.2) * 16.0
				var a := 0.5 + 0.5 * sin(t * 2.6 + i * 1.9)
				p.img_at(Art.bits, "glow", x, y, 0.2, 0.0, Color(1.0, 0.9, 0.45, 0.55 * a))
				p.oval(x, y, 1.9, 1.9, Color(1.0, 0.96, 0.7, a))
		"sewer":
			for i in 5:
				var q := fposmod(t * 0.55 + i * 0.23, 1.0)
				if q < 0.8:
					p.oval(fposmod(i * 233.0 - cam * 0.52, w + 80.0) - 40.0, -390.0 + q * q * 600.0, 3.0, 5.0, Color("c4f06a"))
			# somebody lives in the pipes
			for j in 2:
				var open := smoothstep(0.55, 0.75, sin(t * 0.5 + j * 2.4))
				if open > 0.02:
					for at in _spots(1, [208.0, 808.0][j], [212.0, 236.0][j], w, cam, t, zoom, focus):
						var blink := 0.1 if fposmod(t * 0.45 + j * 0.4, 1.0) > 0.94 else 1.0
						for side: float in [-1.0, 1.0]:
							p.oval(at.x + side * 9.0, at.y, 5.4, 6.4 * open * blink, Color("ffe36b"))
							p.oval(at.x + side * 9.0 - 1.4, at.y + 0.6, 2.2, 3.4 * open * blink, Color("0d1a28"))
			for i in 9:
				var q := fposmod(t * 0.13 + i * 0.29, 1.0)
				var x := fposmod(i * 91.0 + sin(t * 0.8 + i * 1.7) * 18.0 - cam * 0.75, w + 40.0) - 20.0
				p.oval(x, -20.0 - q * 300.0, 2.2 + i % 3, 2.2 + i % 3, Color(0.77, 0.95, 0.42, 0.55 * sin(q * PI)))
		"moon":
			var q := fposmod(t * 0.11, 1.0)
			if q < 0.22:
				var a := Vector2(w * (1.1 - q * 5.0), -top * (0.95 - q * 1.2))
				p.stroke(PackedVector2Array([a, a + Vector2(70.0, -32.0)]), 2.6, Color(1, 1, 1, 0.9))
			# visitors
			var far := w + 900.0
			var ux := fposmod(t * 31.0 - cam * 0.05 + 300.0, far) - 80.0
			if ux < w + 80.0:
				p.img_at(Art.things, "prop_ufo_0", ux, -top * 0.5 + sin(t * 1.4) * 12.0, 0.6, sin(t * 1.1) * 0.12, Color(0.8, 0.8, 1.0))
			_motes(p, w, top, cam, t, Color(1.0, 0.94, 0.7, 0.75), 10, -7.0)

## Dust in the light.
func _motes(p: Pen, w: float, _top: float, cam: float, t: float, c: Color, n: int, fall: float) -> void:
	for i in n:
		var x := fposmod(i * 97.0 + sin(t * 0.6 + i * 1.3) * 22.0 - cam * 0.78, w + 40.0) - 20.0
		var y := -24.0 - fposmod(i * 71.0 - t * fall, 330.0)
		var a := 0.45 + 0.55 * absf(sin(t * 0.9 + i * 2.1))
		p.oval(x, y, 1.5 + (i % 3) * 0.6, 1.5 + (i % 3) * 0.6, Color(c, c.a * a))
