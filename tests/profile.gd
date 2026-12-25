extends "res://tests/driver.gd"
## Times each part of a frame, so slow phones can be looked after.

var spent: Dictionary = {}
var frames := 0

func _ready() -> void:
	await get_tree().process_frame
	await boot()
	rich(24)
	Save.tips = {"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1}
	Save.helpers = {"kitten": 9, "vacuum": 3}
	Save.wear.trail = "stars"
	Save.wear.neck = "cape"
	Save.wear.hat = "wizard"
	for w in 5:
		await start(w * 5 + 3)
		var bot: RefCounted = load("res://tests/bot.gd").new()
		bot.rate = 6.0
		await play(bot, 4.0)
		var v: Node2D = app.view
		var real_back: Callable = v._back.painter
		var real_world: Callable = v._world.painter
		var real_front: Callable = v._front.painter
		v._back.painter = func(ci: CanvasItem) -> void: _time("back", real_back.bind(ci))
		v._world.painter = func(ci: CanvasItem) -> void: _time("world", real_world.bind(ci))
		v._front.painter = func(ci: CanvasItem) -> void: _time("front", real_front.bind(ci))
		frames = 0
		var t0 := Time.get_ticks_usec()
		var stop := [0]
		while stop[0] < 600 and app.g != null and app.g.phase == "run":
			await play(bot, 0.0001)
			await get_tree().process_frame
			stop[0] += 1
		frames = stop[0]
		var all := (Time.get_ticks_usec() - t0) / 1000.0 / maxi(1, frames)
		print("%s: %.2f ms a frame over %d frames" % [D.WORLDS[w].id, all, frames])
		v._back.painter = real_back
		v._world.painter = real_world
		v._front.painter = real_front
		var g: RefCounted = app.g
		if g != null and g.phase == "run":
			var a := Time.get_ticks_usec()
			for i in 200:
				g.step(1.0 / 60.0)
			g.events.clear()
			print("   rules %.3f ms" % ((Time.get_ticks_usec() - a) / 200000.0))
			a = Time.get_ticks_usec()
			for i in 200:
				v.update(1.0 / 60.0, true)
			print("   view.update %.3f ms" % ((Time.get_ticks_usec() - a) / 200000.0))
		for k: String in spent:
			print("   %s %.3f ms" % [k, spent[k] / 1000.0 / frames])
		spent.clear()
		app.quit_chase()
		await wait(0.8)
	get_tree().quit()

func _time(id: String, what: Callable) -> void:
	var a := Time.get_ticks_usec()
	what.call()
	spent[id] = spent.get(id, 0) + Time.get_ticks_usec() - a
