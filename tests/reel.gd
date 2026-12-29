extends "res://tests/driver.gd"
## Films a chase and says at which frame things happened.
## -- <level> <seconds> <taps a second> <fat> [seed] [fur] [skill]
const Bot = preload("res://tests/bot.gd")

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var sd := int(a[4]) if a.size() > 4 else 7
	seed(sd)
	await get_tree().process_frame
	await boot(true, false, false)
	rich(8)
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1, "high": 1, "double": 1, "bonk": 1, "combo": 1, "coin": 1, "bubble": 1, "knock": 1, "smooth": 1})
	for id: String in D.DEX:
		Save.met[id] = 1
	Save.training = {"paws": 5, "legs": 5, "lungs": 5, "pounce": 3}
	Save.fat = float(a[3])
	if a.size() > 5:
		Save.wear.fur = a[5]
	app.start_chase(int(a[0]), [])
	await wait(0.6)
	app.g.cat.fat = float(a[3])
	if OS.has_environment("BOSS"):
		app.g.wave_no = app.g.waves.size() - 1
		app.g.combo = 5
	if OS.has_environment("HP"):
		var hp := int(OS.get_environment("HP"))
		get_tree().create_timer(3.0).timeout.connect(func() -> void: app.g.target().hp = hp)
	var bot := Bot.new()
	bot.rate = float(a[2])
	bot.skill = float(a[6]) if a.size() > 6 else 1.0
	bot.rng.seed = sd
	var view: Node = app.view
	var old: Callable = view.on
	print("first frame ", Engine.get_frames_drawn())
	app.set_meta("log", true)
	var t0 := Engine.get_frames_drawn()
	var was := {"caught": 0, "bonks": 0, "ground": true, "zoom": false, "phase": "", "slam": false}
	await play(bot, float(a[1]), func() -> bool:
		var g = app.g
		if g == null:
			return true
		var f := Engine.get_frames_drawn()
		if g.caught != was.caught: print("catch ", f)
		if g.bonks != was.bonks: print("bonk ", f)
		if g.cat.ground != was.ground: print("land " if g.cat.ground else "jump ", f)
		if g.zooming() != was.zoom: print("zoom " if g.zooming() else "zoomend ", f)
		if g.phase != was.phase: print(g.phase, " ", f)
		if g.cat.slam and not was.slam: print("slam ", f)
		was.merge({"caught": g.caught, "bonks": g.bonks, "ground": g.cat.ground, "zoom": g.zooming(), "phase": g.phase, "slam": g.cat.slam}, true)
		return g.phase == "done")
	get_tree().quit()
