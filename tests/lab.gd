extends Node2D
## Draws the cat in many poses side by side, to look at. -- <what> <file>

const Pen = preload("res://game/pen.gd")
const CatArt = preload("res://game/cat_art.gd")
var what := "run"
var fur := "marmalade"
var pen := Pen.new()

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	what = args[0]
	if args.size() > 2:
		fur = args[2]
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(args[1])
	get_tree().quit()

func look(fat: float) -> CatArt.Look:
	var o := CatArt.Look.new()
	o.fur = fur
	o.fat = fat
	o.t = 0.4
	return o

func put(x: float, y: float, k: float, o: CatArt.Look) -> void:
	pen.push()
	pen.move(x, y)
	pen.size(k, k)
	pen.oval(4.0, 2.0, 44.0, 6.0, Color(0.1, 0.05, 0.2, 0.25))
	CatArt.draw_run(pen, o)
	pen.pop()

func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), Color("bfe0dc"))
	pen.begin(self)
	call("_" + what, size)

func _run(size: Vector2) -> void:
	var fats := [0.0, 0.45, 1.0, 1.8]
	for r in 4:
		for i in 8:
			var o := look(fats[r])
			o.run = 1.0
			o.phase = i / 8.0
			o.mood = "focus"
			o.wag = i / 8.0 * TAU
			o.ears = 0.4 + 0.12 * sin(TAU * i / 8.0)
			put(100.0 + i * size.x / 8.05, 190.0 + r * 205.0, 1.35, o)

func _trot(size: Vector2) -> void:
	for r in 4:
		for i in 8:
			var o := look(0.35)
			o.run = [0.0, 0.25, 0.5, 0.75][r]
			o.phase = i / 8.0
			o.wag = i / 8.0 * TAU
			o.ears = 0.3 * o.run
			put(100.0 + i * size.x / 8.05, 190.0 + r * 205.0, 1.35, o)

func _air(size: Vector2) -> void:
	for r in 3:
		for i in 8:
			var o := look([0.0, 0.6, 1.4][r])
			o.run = 1.0
			o.air = 1.0
			o.rise = 1.0 - i / 3.5
			o.tilt = -0.3 * o.rise
			o.mood = "focus" if i < 5 else "calm"
			o.ears = -0.2 * o.rise + 0.2
			put(100.0 + i * size.x / 8.05, 190.0 + r * 205.0, 1.35, o)
	for i in 4:
		var o := look([0.0, 0.5, 1.0, 1.6][i])
		o.air = 1.0
		o.flop = 1.0
		o.mood = "wild"
		put(100.0 + i * size.x / 8.05, 805.0, 1.35, o)
	for i in 4:
		var o := look([0.0, 0.5, 1.0, 1.6][i])
		o.crouch = 1.0
		o.wiggle = 0.6
		o.mood = "hungry"
		put(100.0 + (i + 4) * size.x / 8.05, 805.0, 1.35, o)

func _faces(size: Vector2) -> void:
	var list := CatArt.MOODS.keys()
	for i in list.size():
		var o := look(0.4)
		o.mood = list[i]
		o.run = 0.8
		o.ears = 0.3
		put(110.0 + (i % 6) * 245.0, 190.0 + (i / 6) * 205.0, 1.5, o)
	for i in 5:
		var o := look(0.3)
		o.mood = "happy" if i % 2 else "focus"
		o.run = 0.8
		o.phase = 0.3
		o.cheeks = 1.0
		o.slurp = [1.0, 0.6, 0.3, 0.0, 0.0][i]
		o.gulp = [-1.0, -1.0, -1.0, 0.3, 0.65][i]
		if i > 2:
			o.cheeks = 0.0
		put(110.0 + i * 245.0, 190.0 + 2 * 205.0, 1.5, o)
	for i in 6:
		var o := look([0.0, 0.3, 0.6, 1.0, 1.5, 2.2][i])
		o.mood = list[i]
		pen.push()
		pen.move(130.0 + i * 245.0, 860.0)
		pen.size(1.2, 1.2)
		CatArt.draw_sit(pen, o)
		pen.pop()
