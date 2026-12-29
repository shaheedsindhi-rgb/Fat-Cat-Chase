extends Node
## Plays the real game through real touches. Shared by the test scenes.

const D = preload("res://game/data.gd")
const Kit = preload("res://game/kit.gd")
const Story = preload("res://game/story.gd")

var app: Node
var out := "user://shots"
var fails := 0
var _finger := 0


## Starts the game. Without `story` the comic pages count as read.
func boot(fresh := true, intro := false, story := false) -> void:
	# a file of its own, so two tests can run side by side
	Save.path = "user://test_%d.save" % OS.get_process_id()
	Save.copy = "user://test_%d.backup" % OS.get_process_id()
	if fresh:
		for p in [Save.path, Save.copy, Save.path + ".new"]:
			if FileAccess.file_exists(p):
				DirAccess.remove_absolute(p)
		Save.reset()
	app = load("res://game/main.tscn").instantiate()
	app.get_script().with_intro = intro
	get_tree().root.add_child(app)
	if not story:
		for id: String in Story.PARTS:
			Story.mark(id)
	await wait(0.4)

## Lessons and story count as seen, so a test can get to the point.
func know(tips: Dictionary) -> void:
	Save.tips = tips
	for id: String in Story.PARTS:
		Story.mark(id)

## Reads the comic like a person would, or skips it.
func read_story(skip := false) -> int:
	var taps := 0
	while app.top() == "story" and taps < 160:
		taps += 1
		var s: Node = app.stack[-1]
		if skip:
			await press("Skip")
		elif s._go.visible and not s._go.disabled:
			await press(s.data.last)
		else:
			await tap(Vector2(app.size.x * 0.5, app.size.y * 0.5))
			await wait(0.4)
		if app.busy():
			await wait(0.8)
	check(app.top() != "story", "the story never ends")
	return taps

func wait(time: float) -> void:
	await get_tree().create_timer(time).timeout

func check(ok: bool, text: String) -> void:
	if not ok:
		fails += 1
		print("PROBLEM: ", text)

func shot(name_: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png("%s/%s.png" % [out, name_])

func _scale() -> float:
	return float(DisplayServer.window_get_size().x) / app.size.x

func touch(pos: Vector2, down: bool, finger := 0) -> void:
	var e := InputEventScreenTouch.new()
	e.index = finger
	e.position = pos * _scale()
	e.pressed = down
	Input.parse_input_event(e)

func tap(pos: Vector2, finger := 0) -> void:
	touch(pos, true, finger)
	await get_tree().process_frame
	touch(pos, false, finger)
	await get_tree().process_frame

## Finds the button that carries this text on the top screen.
func find(text: String, from: Node = null) -> Control:
	if from == null:
		if app.stack.is_empty():
			return null
		from = app.stack[-1]
	for c in from.get_children():
		if c is Kit.Chunky and c.is_visible_in_tree() and _has_text(c, text):
			return c
		var hit := find(text, c)
		if hit != null:
			return hit
	return null

func _has_text(n: Node, text: String) -> bool:
	if n is Label and n.text == text:
		return true
	for c in n.get_children():
		if _has_text(c, text):
			return true
	return false

func press(text: String) -> bool:
	var b := find(text)
	check(b != null, "no button says '%s' on %s" % [text, app.top()])
	if b == null:
		return false
	await tap(b.get_global_rect().get_center())
	await wait(0.32)
	return true

func _exit_tree() -> void:
	for p in [Save.path, Save.copy, Save.path + ".new"]:
		if p.begins_with("user://test_") and FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)

func rich(level := 0) -> void:
	Save.treats = 250000.0
	for i in level:
		Save.stars[i] = 1 + i % 3
	for id: String in D.TRAINING:
		Save.training[id] = mini(D.TRAINING[id].max, level / 2 + 2)

## Plays the chase on screen with real touches until `stop_when` says so.
func play(bot: RefCounted, longest: float, stop_when := Callable()) -> void:
	var t := 0.0
	while t < longest and app.g != null and app.g.phase != "done":
		if stop_when.is_valid() and stop_when.call():
			return
		var dt := minf(0.1, get_process_delta_time())
		t += dt
		if app.top() == "snack":
			await wait(0.75)
			if app.top() == "snack":
				await press(D.SNACKS[app.g.offered[bot.rng.randi() % 3]].name)
			continue
		if app.hud.active:
			var do: Dictionary = bot.decide(app.g, dt)
			for i in mini(2, do.taps):
				_finger = 2 + (_finger + 1) % 3
				touch(Vector2(app.size.x * 0.5 + randf_range(-60.0, 60.0), app.size.y * 0.87), true, _finger)
				touch(Vector2(app.size.x * 0.5, app.size.y * 0.87), false, _finger)
			if do.jump and app.hud.show_jump:
				touch(app.hud._spot("jump"), true, 1)
				touch(app.hud._spot("jump"), false, 1)
			if do.slam and app.hud.active:
				app.hud.slam_tap.emit()
			if do.toy and app.hud.show_toy:
				touch(app.hud._spot("toy"), true, 0)
				touch(app.hud._spot("toy"), false, 0)
		await get_tree().process_frame

func start(level: int, mods: Array = []) -> void:
	app.start_chase(level, mods)
	await wait(0.75)
