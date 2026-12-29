extends RefCounted
## A drawing helper for use inside _draw(): keeps a stack of positions and
## draws sprites, soft round strokes and the fat lettering.

const INK := Color("2a1a3e")

var ci: CanvasItem
var m := Transform2D.IDENTITY
var alpha := 1.0
var tone := Color.WHITE       ## goes over every colour: the light of the hour
var _stack: Array[Transform2D] = []


func begin(item: CanvasItem, base := Transform2D.IDENTITY) -> void:
	ci = item
	m = base
	alpha = 1.0
	tone = Color.WHITE
	_stack.clear()

func push() -> void:
	_stack.append(m)

func pop() -> void:
	m = _stack.pop_back()

func move(x: float, y: float) -> void:
	m = m.translated_local(Vector2(x, y))

func turn(r: float) -> void:
	m = m.rotated_local(r)

func size(x: float, y: float) -> void:
	m = m.scaled_local(Vector2(x, y))

func _tint(c: Color) -> Color:
	return Color(c.r * tone.r, c.g * tone.g, c.b * tone.b, c.a * alpha)

## One sprite, at the current position.
func img(s: Art.Sheet, id: String, tint := Color.WHITE) -> void:
	if not s.src.has(id):
		return
	ci.draw_set_transform_matrix(m)
	ci.draw_texture_rect_region(s.tex, s.dst[id], s.src[id], _tint(tint))

func img_at(s: Art.Sheet, id: String, x: float, y: float, k := 1.0, rot := 0.0, tint := Color.WHITE) -> void:
	if not s.src.has(id):
		return
	var t := m.translated_local(Vector2(x, y))
	if rot != 0.0:
		t = t.rotated_local(rot)
	if k != 1.0:
		t = t.scaled_local(Vector2(k, k))
	ci.draw_set_transform_matrix(t)
	ci.draw_texture_rect_region(s.tex, s.dst[id], s.src[id], _tint(tint))

## A sprite that wobbles like jelly: the lower it is, the more it moves.
func jelly(s: Art.Sheet, id: String, jig: Vector2) -> void:
	if not s.src.has(id):
		return
	if absf(jig.x) + absf(jig.y) < 0.15:
		img(s, id)
		return
	var dst: Rect2 = s.dst[id]
	var src: Rect2 = s.src[id]
	var full := s.tex.get_size()
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	var tint := _tint(Color.WHITE)
	for j in 5:
		var q := j / 4.0
		var pull := q * q * (3.0 - 2.0 * q)
		for i in 5:
			var u := i / 4.0
			points.append(dst.position + Vector2(u, q) * dst.size + Vector2(jig.x * pull, jig.y * pull))
			uvs.append((src.position + Vector2(u, q) * src.size) / full)
	for j in 4:
		for i in 4:
			var a := j * 5 + i
			idx.append_array(PackedInt32Array([a, a + 1, a + 6, a, a + 6, a + 5]))
	ci.draw_set_transform_matrix(m)
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), idx, points, PackedColorArray([tint]), uvs, PackedInt32Array(), PackedFloat32Array(), s.tex.get_rid())

## Soft-edged ellipse.
func oval(x: float, y: float, rx: float, ry: float, color: Color, rot := 0.0) -> void:
	if rx <= 0.0 or ry <= 0.0:
		return
	var t := m.translated_local(Vector2(x, y))
	if rot != 0.0:
		t = t.rotated_local(rot)
	ci.draw_set_transform_matrix(t)
	var k := Vector2(rx, ry) / 16.0
	var box: Rect2 = Art.bits.dst["disc"]
	ci.draw_texture_rect_region(Art.bits.tex, Rect2(box.position * k, box.size * k), Art.bits.src["disc"], _tint(color))

## Big circle with a crisp edge, for buttons.
func disc(x: float, y: float, r: float, color: Color) -> void:
	ci.draw_set_transform_matrix(m)
	ci.draw_circle(Vector2(x, y), r, _tint(color), true, -1.0, true)

## Thick line with round ends, drawn from the brush sprites so its edges
## stay smooth on every phone.
func stroke(points: PackedVector2Array, width: float, color: Color) -> void:
	var b := Art.bits
	var c := _tint(color)
	var disc_: Rect2 = b.src["disc"]
	var bar: Rect2 = b.src["bar"]
	bar = Rect2(bar.position.x + 40.0, bar.position.y, bar.size.x - 80.0, bar.size.y)
	var r := width * 0.5 / 16.0 * -float(b.dst["disc"].position.x)
	ci.draw_set_transform_matrix(m)
	for p in points:
		ci.draw_texture_rect_region(b.tex, Rect2(p.x - r, p.y - r, r * 2.0, r * 2.0), disc_, c)
	for i in points.size() - 1:
		var d := points[i + 1] - points[i]
		var l := d.length()
		if l < 0.05:
			continue
		ci.draw_set_transform_matrix(m * Transform2D(d.angle(), points[i]))
		ci.draw_texture_rect_region(b.tex, Rect2(0.0, -r, l, r * 2.0), bar, c)

## A pile of soft tubes and blobs that goes to the screen in one piece: legs,
## tails and paws. They can be thick at one end and thin at the other.
class Tubes:
	var at := PackedVector2Array()
	var uv := PackedVector2Array()
	var col := PackedColorArray()
	var idx := PackedInt32Array()

	static var ready := false
	static var pad := 16.0
	static var side_u := 0.0
	static var v0 := 0.0
	static var v1 := 0.0
	static var disc := Rect2()
	static var _uvs: Dictionary = {}
	static var _disc_uv := PackedVector2Array()

	func _init() -> void:
		if ready:
			return
		ready = true
		var b := Art.bits
		var full := b.tex.get_size()
		var bar: Rect2 = b.src["bar"]
		var d: Rect2 = b.src["disc"]
		pad = -float(b.dst["disc"].position.x) / 16.0
		side_u = bar.get_center().x / full.x
		v0 = bar.position.y / full.y
		v1 = bar.end.y / full.y
		disc = Rect2(d.position / full, d.size / full)
		_disc_uv = PackedVector2Array([disc.position, Vector2(disc.end.x, disc.position.y), disc.end, Vector2(disc.position.x, disc.end.y)])

	## r0 and r1 are the radius at the start and at the end, mid the one halfway.
	## Runs dozens of times a frame, so it keeps everything local.
	func tube(points: PackedVector2Array, r0: float, mid: float, r1: float, color: Color, grow := 0.0) -> void:
		var n := points.size()
		if n < 2:
			return
		var first := at.size()
		var pa := PackedVector2Array()
		pa.resize(n * 2)
		var last := n - 1
		var prev := points[0]
		var here := prev
		for i in n:
			var next := points[i + 1] if i < last else here
			var q := 2.0 * i / last
			var r := ((r0 + (mid - r0) * q if q < 1.0 else mid + (r1 - mid) * (q - 1.0)) + grow) * pad
			var dx := next.x - prev.x
			var dy := next.y - prev.y
			var l := sqrt(dx * dx + dy * dy)
			if l > 0.0001:
				r /= l
			var side := Vector2(-dy * r, dx * r)
			pa[i * 2] = here - side
			pa[i * 2 + 1] = here + side
			prev = here
			here = next
		at.append_array(pa)
		var ca := PackedColorArray()
		ca.resize(n * 2)
		ca.fill(color)
		col.append_array(ca)
		if not _uvs.has(n):
			var u := PackedVector2Array()
			for i in n:
				u.append(Vector2(side_u, v0))
				u.append(Vector2(side_u, v1))
			_uvs[n] = u
		uv.append_array(_uvs[n])
		var ia := PackedInt32Array()
		ia.resize(last * 6)
		var k := 0
		var o := first
		for i in last:
			ia[k] = o
			ia[k + 1] = o + 1
			ia[k + 2] = o + 3
			ia[k + 3] = o
			ia[k + 4] = o + 3
			ia[k + 5] = o + 2
			k += 6
			o += 2
		idx.append_array(ia)
		blob(points[0], r0 + grow, r0 + grow, 0.0, color)
		blob(points[last], r1 + grow, r1 + grow, 0.0, color)

	func blob(c: Vector2, rx: float, ry: float, rot: float, color: Color) -> void:
		var x := Vector2(rx * pad, 0.0)
		var y := Vector2(0.0, ry * pad)
		if rot != 0.0:
			var cs := cos(rot)
			var sn := sin(rot)
			x = Vector2(cs * x.x, sn * x.x)
			y = Vector2(-sn * y.y, cs * y.y)
		var a := at.size()
		at.append_array(PackedVector2Array([c - x - y, c + x - y, c + x + y, c - x + y]))
		uv.append_array(_disc_uv)
		col.append_array(PackedColorArray([color, color, color, color]))
		idx.append_array(PackedInt32Array([a, a + 1, a + 2, a, a + 2, a + 3]))

## Draws what is in the pile, at the pen, and empties it.
func pour(b: Tubes) -> void:
	if b.idx.is_empty():
		return
	if alpha < 1.0:
		for i in b.col.size():
			b.col[i].a *= alpha
	ci.draw_set_transform_matrix(m)
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), b.idx, b.at, b.col, b.uv, PackedInt32Array(), PackedFloat32Array(), Art.bits.tex.get_rid())
	b.at.clear()
	b.uv.clear()
	b.col.clear()
	b.idx.clear()

## A sprite on a grid of points that somebody has pulled out of shape.
## points = (nx + 1) * (ny + 1) places for the corners, row by row.
func bent(s: Art.Sheet, id: String, points: PackedVector2Array, nx: int, ny: int, tint := Color.WHITE) -> void:
	var key := nx * 100 + ny
	if not _grids.has(key):
		var idx := PackedInt32Array()
		for j in ny:
			for i in nx:
				var a := j * (nx + 1) + i
				idx.append_array(PackedInt32Array([a, a + 1, a + nx + 2, a, a + nx + 2, a + nx + 1]))
		_grids[key] = idx
	var uv_key := "%s_%d" % [id, key]
	if not s.grids.has(uv_key):
		var src: Rect2 = s.src[id]
		var full := s.tex.get_size()
		var uvs := PackedVector2Array()
		for j in ny + 1:
			for i in nx + 1:
				uvs.append((src.position + Vector2(float(i) / nx, float(j) / ny) * src.size) / full)
		s.grids[uv_key] = uvs
	ci.draw_set_transform_matrix(m)
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _grids[key], points, PackedColorArray([_tint(tint)]), s.grids[uv_key], PackedInt32Array(), PackedFloat32Array(), s.tex.get_rid())

static var _grids: Dictionary = {}

func limb(points: PackedVector2Array, width: float, color: Color, edge := 2.6) -> void:
	stroke(points, width + edge * 2.0, INK)
	stroke(points, width, color)

func rect(x: float, y: float, w: float, h: float, color: Color) -> void:
	ci.draw_set_transform_matrix(m)
	ci.draw_rect(Rect2(x, y, w, h), _tint(color))

## Box whose colour fades from top to bottom.
func fade_rect(x: float, y: float, w: float, h: float, top: Color, bottom: Color) -> void:
	ci.draw_set_transform_matrix(m)
	var a := _tint(top)
	var b := _tint(bottom)
	ci.draw_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)]), PackedColorArray([a, a, b, b]))

static func word_width(text: String, size_: float) -> float:
	return Art.chonk.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(size_ / 0.7)).x

## The fat lettering, centred on x with its feet on y. size_ = letter height.
func word(text: String, x: float, y: float, size_: float, color: Color, fat := false, edge := 0.13) -> void:
	var f: Font = Art.chonk_fat if fat else Art.chonk
	var px := maxi(6, roundi(size_ / 0.7))
	var w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var at := Vector2(x - w * 0.5, y)
	var rid := ci.get_canvas_item()
	ci.draw_set_transform_matrix(m)
	if edge > 0.0:
		var o := maxi(1, roundi(size_ * edge * 2.0 * OUTLINE))
		f.draw_string_outline(rid, at + Vector2(0.0, size_ * 0.07), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, o, _tint(INK))
		f.draw_string_outline(rid, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, o, _tint(INK))
	f.draw_string(rid, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, _tint(color))
	if edge > 0.0 and not fat:
		Art.chonk_shine.draw_string(rid, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, _tint(Color(1, 1, 1, 0.5)))

## Godot counts outline size as a diameter; kept here so it is easy to tune.
const OUTLINE := 1.0


## Points along a curve, for limbs and tails.
## A curve from a to c that goes through b halfway.
static func over(a: Vector2, b: Vector2, c: Vector2, n := 6) -> PackedVector2Array:
	return quad(a, b * 2.0 - (a + c) * 0.5, c, n)

static func quad(a: Vector2, b: Vector2, c: Vector2, n := 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1:
		var q := float(i) / n
		out.append(a.lerp(b, q).lerp(b.lerp(c, q), q))
	return out

static func cubic(a: Vector2, b: Vector2, c: Vector2, d: Vector2, n := 9) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1:
		out.append(a.bezier_interpolate(b, c, d, float(i) / n))
	return out
