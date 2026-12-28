extends "res://tests/driver.gd"
## Checks the whole game from the outside, with touches only. Run with:
##   godot --headless --fixed-fps 60 --path . res://tests/flow.tscn -- <what>

const Bot = preload("res://tests/bot.gd")
const Board = preload("res://game/board.gd")
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var what: String = args[0] if args.size() > 0 else "campaign"
	rng.seed = int(args[1]) if args.size() > 1 else 1
	seed(rng.seed)
	await get_tree().process_frame
	await call(what)
	print("%s done, problems: %d" % [what, fails])
	get_tree().quit(1 if fails > 0 else 0)

func _bot(rate: float, skill: float) -> Bot:
	var b := Bot.new()
	b.rate = rate
	b.skill = skill
	b.rng.seed = rng.randi()
	return b

## What is in the file must be what is in memory.
func _check_file(where: String) -> void:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(Save.path))
	check(raw is Dictionary, "save file unreadable " + where)
	if not raw is Dictionary:
		return
	check(absf(raw.treats - Save.treats) < 3.0 + D.idle_per_minute(Save.helpers) * 0.4, "treats differ %s: %s / %s" % [where, raw.treats, Save.treats])
	check(raw.stars.size() == Save.stars.size(), "stars differ " + where)
	check(raw.owned.hat.size() == Save.owned.hat.size(), "hats differ " + where)

func _buttons(from: Node, out_: Array) -> Array:
	for c in from.get_children():
		if c is Kit.Chunky and c.is_visible_in_tree() and not c.disabled and c.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			out_.append(c)
		_buttons(c, out_)
	return out_

func _shopping() -> void:
	for tab: String in ["Training", "Helpers", "Toys"]:
		if tab != "Training":
			await press(tab)
		for i in 14:
			var bought := false
			for b: Control in _buttons(app.stack[-1], []):
				var r := b.get_global_rect()
				if b.quiet and b.color == Kit.BUTTER and r.position.y > 140.0 and r.end.y < app.size.y - 20.0:
					var before := Save.treats
					await tap(r.get_center())
					await wait(0.3)
					check(Save.treats < before, "buying didn't cost anything")
					bought = true
					break
			if not bought:
				break

func campaign() -> void:
	await boot(true, false, true)
	var parts := 0
	var args := OS.get_cmdline_user_args()
	var bot := _bot(float(args[2]) if args.size() > 2 else 4.6, float(args[3]) if args.size() > 3 else 0.75)
	var chases := 0
	await wait(1.0)
	while not Save.all_done() and chases < 130:
		var i := Save.next_level()
		var tell := Story.before(i)
		if app.top() == "title":
			await press("Chase")
		else:
			var b := find("Next chase")
			await press("Next chase" if b != null else "Try again")
		await wait(0.8)
		check((app.top() == "story") != tell.is_empty(), "story before %s: %s" % [D.level(i).id, app.top()])
		if app.top() == "story":
			check(app.stack[-1].data.parts == tell, "told %s instead of %s" % [app.stack[-1].data.parts, tell])
			parts += tell.size()
			await read_story(i % 8 == 3)
			await wait(0.8)
		check(app.g != null, "chase didn't start")
		if app.g == null:
			return
		check(app.level_i == i, "wrong level: %d instead of %d" % [app.level_i, i])
		chases += 1
		if chases % 4 == 0:
			# a break in the middle must change nothing
			await play(bot, 5.0)
			if app.hud.active:
				var x: float = app.g.cat.x
				app._back()
				await wait(1.0)
				check(app.paused and app.top() == "pause", "back button didn't pause")
				check(app.g.cat.x == x, "the cat ran on while paused")
				await press("Keep chasing")
				check(not app.paused and app.stack.is_empty(), "didn't resume")
		await play(bot, 400.0)
		await wait(2.2)
		if app.top() == "story":
			parts += 1
			check(D.level(i).boss, "a story page after %s" % D.level(i).id)
			await read_story(i == 15)
			await wait(1.6)
		check(app.top() == "result", "no result screen, but " + app.top())
		check(app.g == null, "chase still running behind the result")
		_check_file("after %d" % i)
		var r: Dictionary = app.stack[-1].data
		print("%s  %s  stars %d  caught %d of %d  +%d +%d  %.1f kg" % [D.level(i).id, "cleared" if r.cleared else "failed ", r.stars, r.caught, r.total, r.treats, r.reward, D.kg_of(Save.fat)])
		await wait(2.5)
		if find("Put it on") != null:
			await press("Put it on")
			check(Save.wear.hat != "none", "won hat not worn")
		if chases % 2 == 0:
			await press("Shop")
			await _shopping()
			app._back()
			await wait(0.3)
			check(app.top() == "title", "back from shop went to " + app.top())
			_check_file("after shopping")
	check(Save.all_done(), "never finished the game")
	check(parts == Story.PARTS.size(), "%d of %d parts of the story were told" % [parts, Story.PARTS.size()])
	print("beat the game in %d chases, %d stars" % [chases, Save.total_stars()])
	app.go("title")
	await wait(0.4)
	# and all of it again, from the map
	app.open("map")
	await wait(0.4)
	await press("The story so far")
	await wait(0.4)
	check(app.top() == "story", "the map doesn't tell the story")
	var pages := 0
	for page_: Array in app.stack[-1]._pages:
		pages += page_.size()
	check(pages == 38, "%d pictures in the whole story" % pages)
	await read_story()
	await wait(0.4)
	check(app.top() == "map", "after the story comes " + app.top())
	app._back()
	await wait(0.4)
	await endless(bot)

## The endless mode, the name that goes with it, and the leaderboard.
func endless(bot: Bot = null) -> void:
	if bot == null:
		await boot()
		rich(4)
		app.go("title")
		await wait(0.5)
		bot = _bot(6.0, 0.8)
	await press("Midnight feast")
	await press("Chase")
	await wait(0.8)
	await play(bot, 900.0)
	await wait(5.5)
	check(app.top() == "name" and Save.feast_best > 0, "nobody asks for a name, but " + app.top())
	await _type("  Sam ")
	await press("Put it on the board")
	check(app.top() == "result" and Save.player == "Sam" and Save.board.size() == 1, "the name didn't get on the board")
	var first: Dictionary = app.stack[-1].data
	print("feast: %d caught in %d waves, %d points" % [Save.feast_best, first.waves, first.score])
	check(Board.best_of("sam") == first.score, "wrong score on the board")
	await press("Not you?")
	await _type("Zoë")
	await press("Put it on the board")
	check(Save.board.size() == 1 and Board.best_of("Zoë") == first.score and Board.best_of("Sam") == 0, "the score stayed under the wrong name")
	Save.commit()
	_check_file("after feast")
	# the second time nobody asks
	await press("Try again")
	await wait(0.8)
	await play(bot, 900.0)
	await wait(5.5)
	check(app.top() == "result", "asked for a name again: " + app.top())
	check(Save.board.size() == 1 and Board.best_of("Zoë") == maxi(first.score, app.stack[-1].data.score), "the best score isn't on the board")
	await press("Leaders")
	check(app.top() == "board", "no leaderboard")
	app._back()
	await wait(0.4)
	check(app.top() == "result", "back from the leaderboard went to " + app.top())
	_check_file("after the second feast")

func _type(text: String) -> void:
	var e: LineEdit = app.stack[-1]._edit
	e.text = ""
	for ch in text:
		e.insert_text_at_caret(ch)
	e.text_changed.emit(e.text)
	await get_tree().process_frame

## The leaderboard by itself.
func board() -> void:
	Save.path = "user://test_board.save"
	Save.copy = "user://test_board.backup"
	Save.reset()
	var run := func(n: int) -> Dictionary: return {"score": n, "waves": 3, "caught": 4, "combo": 5}
	check(Board.rows().size() == Board.RIVALS.size() and Board.rows()[0].name == "Shadrack", "the empty board is wrong")
	var low: int = Board.RIVALS[-1].score
	check(Board.place(0) == 8 and Board.place(low + 1) == 7 and Board.place(low) == 8 and Board.place(9999999) == 1, "wrong places")
	Save.player = "Ann"
	Board.add("Ann", run.call(2000))
	Board.add("bob", run.call(2000))
	var names := Board.rows().map(func(r: Dictionary) -> String: return r.name)
	check(names.find("Ann") == names.find("bob") - 1, "a tie puts the last one on top: %s" % [names])
	check(Board.rows().filter(func(r: Dictionary) -> bool: return r.me).size() == 1, "who am I")
	var e := Board.add("ANN", run.call(1000))
	check(not e.better and Board.best_of("ann") == 2000 and Save.board.size() == 2, "a lower score replaced a better one")
	Board.take_back(e)
	check(Board.best_of("ann") == 2000, "taking back a lower score lost the better one")
	e = Board.add("ann", run.call(7000))
	check(e.better and Board.best_of("Ann") == 7000 and Save.board.size() == 2, "a better score wasn't kept")
	check(Board.place(7000, "Ann") == 6 and Board.place(7000, "bob") == 7, "place with my own score on it")
	Board.take_back(e)
	check(Board.best_of("ann") == 2000 and Save.board.size() == 2, "the old score didn't come back")
	for i in 60:
		Board.add("n%d" % i, run.call(10 + i))
	check(Save.board.size() == Board.KEEP and Board.best_of("Ann") == 2000 and Board.best_of("n59") == 69 and Board.best_of("n0") == 0, "the board doesn't stay short")
	for item: Array in [["  a  b ", "a b"], ["", ""], ["   ", ""], ["abcdefghijklmnop", "abcdefghijkl"], ["x\ny\tz", "x y z"], ["\u202Eevil", "evil"], ["Zoë 🐱", "Zoë 🐱"], ["abcdefghijk mno", "abcdefghijk"]]:
		check(Board.clean(item[0]) == item[1], "'%s' became '%s'" % [item[0], Board.clean(item[0])])
	for item: Array in [[1, "1st"], [2, "2nd"], [3, "3rd"], [4, "4th"], [11, "11th"], [12, "12th"], [13, "13th"], [21, "21st"], [22, "22nd"], [103, "103rd"], [111, "111th"]]:
		check(D.nth(item[0]) == item[1], "%d is %s" % [item[0], D.nth(item[0])])
	for item: Array in [[0, "0"], [999, "999"], [1000, "1,000"], [1234567, "1,234,567"]]:
		check(D.comma(item[0]) == item[1], "%d is %s" % [item[0], D.comma(item[0])])
	# start over keeps the names, and everything survives a trip to the file
	Save.scores = {0: 500}
	Save.stars = {0: 2}
	Save.commit()
	var was := JSON.stringify(_plain(Save.to_dict()))
	Save.reset()
	Save.load_file()
	check(JSON.stringify(_plain(Save.to_dict())) == was, "the board changed on its way through the file")
	Save.start_over()
	check(Save.board.size() == Board.KEEP and Save.stars.is_empty() and Save.scores.is_empty(), "start over cleared the wrong things")
	for v: Variant in [[1, 2], [{}], [{"n": 3, "s": 5}], [{"n": "ok", "s": "x"}], [{"n": "ok", "s": -5}], [{"n": "", "s": 5}], [{"n": "a", "s": 5}, {"n": "A", "s": 9}], [{"n": "a", "s": 1e300, "f": "nope", "w": [], "c": {}, "x": null}]]:
		var d := Save.to_dict().duplicate(true)
		d.board = v
		Save.from_dict(d)
		check(Save.board.size() <= 1, "%s made %d rows" % [v, Save.board.size()])
		Board.rows()

## However often you hit JUMP, a jump is a whole jump. Only a flick down
## cuts it short.
func jumping() -> void:
	await boot()
	rich(3)
	await start(1)
	while app.g.phase != "run":
		await get_tree().process_frame
	var spot: Vector2 = app.hud._spot("jump")
	for how: Array in [[1, 0.0], [2, 0.07], [2, 0.2], [3, 0.13], [6, 0.11], [9, 0.07]]:
		var air := await _one_jump(spot, how[0], how[1])
		check(air > 0.82 and air < 1.1, "JUMP pressed %d times: %.2f s in the air" % [how[0], air])
		print("JUMP x%d every %.2f s: %.2f s in the air" % [how[0], how[1], air])
	var low := await _one_jump(spot, 1, 0.0, true)
	check(low < 0.62, "a flick down doesn't bring the cat down: %.2f s" % low)
	print("with a flick down: %.2f s" % low)

func _one_jump(spot: Vector2, presses: int, gap: float, flick := false) -> float:
	while not app.g.cat.ground:
		await get_tree().process_frame
	await wait(0.3)
	app.g.props.clear()
	app.g.hazards.clear()
	app.g.gen_x = 1.0e9
	app.g.cat.fat = 0.0
	app.g.health = 6
	touch(spot, true, 1)
	touch(spot, false, 1)
	var air := 0.0
	var n := 1
	while air < 3.0:
		await get_tree().process_frame
		air += get_process_delta_time()
		if n < presses and air >= gap * n:
			n += 1
			touch(spot, true, 1)
			touch(spot, false, 1)
		if flick and air > 0.25:
			flick = false
			await _drag(Vector2(app.size.x * 0.5, app.size.y * 0.7), Vector2(app.size.x * 0.5, app.size.y * 0.85), 4)
		if app.g.cat.ground and air > 0.05:
			break
	return air

## Wild pressing everywhere: buttons, empty space, several fingers, the
## back button, calls coming in, the window changing shape.
func monkey() -> void:
	await boot(true, false, rng.randf() < 0.5)
	rich(rng.randi_range(0, 39))
	Save.treats = rng.randf_range(0.0, 30000.0)
	app.go("title")
	await wait(0.5)
	var steps := 1500
	for i in steps:
		var roll := rng.randf()
		var chase: bool = app.g != null and app.hud.active
		if roll < 0.03:
			if app.top() != "title" or app.g != null:
				app._back()
		elif roll < 0.04:
			app._notification(NOTIFICATION_APPLICATION_PAUSED)
			await wait(0.2)
			app._notification(NOTIFICATION_APPLICATION_RESUMED)
		elif roll < 0.05:
			get_tree().root.size = Vector2i(rng.randi_range(320, 900), rng.randi_range(560, 1400))
			await get_tree().process_frame
		elif roll < 0.8 and not chase and not app.stack.is_empty():
			var list := _buttons(app.stack[-1], [])
			if not list.is_empty():
				var b: Control = list[rng.randi() % list.size()]
				if app.top() == "name" and rng.randf() < 0.5:
					await _type(["Bo", "", "   ", "A very long name indeed", "éß🐭", "x\ny", "Sam"][rng.randi() % 7])
				await tap(b.get_global_rect().get_center(), rng.randi() % 3)
		else:
			for f in rng.randi_range(1, 4):
				var pos := Vector2(rng.randf() * app.size.x, rng.randf() * app.size.y)
				touch(pos, true, f)
				if rng.randf() < 0.3:
					var e := InputEventScreenDrag.new()
					e.index = f
					e.position = pos + Vector2(rng.randf_range(-80.0, 80.0), rng.randf_range(-160.0, 80.0))
					e.relative = e.position - pos
					Input.parse_input_event(e)
				if rng.randf() < 0.85:
					touch(pos, false, f)
		await wait(rng.randf_range(0.0, 0.35))
		_sane()
		if fails > 5:
			return
	for f in 5:
		touch(Vector2.ZERO, false, f)
	# whatever state it ended in, the way home must work
	for i in 12:
		while app.busy():
			await get_tree().process_frame
		if app.top() == "title" and app.g == null:
			break
		if app.g != null and app.paused and app.top() != "pause":
			app._back()
			await wait(0.4)
		elif app.g != null and app.paused:
			await press("Leave the chase")
			await wait(0.8)
		elif app.top() == "snack":
			await wait(0.7)
			await press(D.SNACKS[app.g.offered[0]].name)
			await wait(0.4)
		elif app.g != null:
			app._back()
			await wait(0.5)
		else:
			app._back()
			await wait(0.4)
	await wait(1.0)
	check(app.top() == "title" and app.g == null, "stuck in " + app.top())

func _sane() -> void:
	check(is_finite(Save.treats) and Save.treats >= 0.0, "treats %s" % Save.treats)
	check(app.stack.size() <= 6, "screens pile up: %d" % app.stack.size())
	check(app.ui.get_child_count() == app.stack.size(), "leftover screens: %d for %d" % [app.ui.get_child_count(), app.stack.size()])
	if app.g == null:
		check(app.stack.size() > 0 or app._wiping, "nothing on screen")
		check(not app.paused, "paused without a chase")
	elif app.g.phase == "run" and not app.paused and not app._wiping:
		check(app.hud.active, "can't tap in a running chase")
	for slot: String in Save.wear:
		check(Save.owned[slot].has(Save.wear[slot]), "wearing something not owned")

## Progress must survive anything: garbage, old files, a flat battery.
func saves() -> void:
	Save.path = "user://test_saves.save"
	Save.copy = "user://test_saves.backup"
	Save.reset()
	rich(9)
	Save.owned.hat.append("wizard")
	Save.wear.hat = "wizard"
	Save.toys = {"yarn": 3, "zap": 5}
	Save.toy = "zap"
	Save.mods = ["dark", "mirror"]
	Save.settings.hold = true
	Save.dex = {"squeak": 12}
	Save.met = {"squeak": 1, "boo": 1}
	Save.new_mice = ["boo"]
	Save.commit()
	Save.commit()
	var before := JSON.stringify(_plain(Save.to_dict()))
	Save.reset()
	Save.load_file()
	check(JSON.stringify(_plain(Save.to_dict())) == before, "a round trip changed the save:\n%s\n%s" % [before, JSON.stringify(_plain(Save.to_dict()))])
	# damaged file: the backup takes over
	for junk: String in ["", "{", "null", "[1,2]", "\u0000\u0001garbage", "{\"treats\":"]:
		_write(Save.path, junk)
		Save.reset()
		Save.load_file()
		check(Save.toys.get("zap", 0) == 5, "backup not used after '%s'" % junk)
	# both damaged: a fresh start instead of a crash
	_write(Save.path, "{")
	_write(Save.copy, "}")
	Save.load_file()
	check(Save.stars.is_empty() and Save.wear.fur == "marmalade", "no clean start after damage")
	# values that make no sense
	var bad: Array = [null, true, -5, 1e308, "x", [], {}, [1, "a"], {"yarn": "x", "0": 99, "fur": 3}, {"fur": "gold", "hat": ["crown"]}, NAN]
	var keys: Array = Save.to_dict().keys()
	var n := 0
	for key: String in keys:
		for v: Variant in bad:
			var d := Save.to_dict().duplicate(true)
			d[key] = v
			Save.from_dict(d)
			check(is_finite(Save.treats) and Save.treats >= 0.0 and Save.toys.has("yarn") and Save.toys.has(Save.toy), "bad %s=%s broke it" % [key, v])
			for slot: String in D.WARDROBE:
				check(Save.owned[slot].has(Save.wear[slot]), "bad %s=%s: wears what it doesn't own" % [key, v])
			Save.commit()
			n += 1
	print("%d odd values tried" % n)
	# a file from version 0.2, which knew no scores and no names
	Save.reset()
	rich(40)
	Save.feast_best = 41
	Save.fat = 1.3
	Save.commit()
	var older: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Save.path))
	for key: String in ["scores", "board", "player"]:
		older.erase(key)
	_write(Save.path, JSON.stringify(older))
	Save.reset()
	Save.load_file()
	check(Save.all_done() and Save.feast_open() and Save.feast_best == 41 and Save.scores.is_empty() and Save.board.is_empty() and Save.player == "", "a save from 0.2 didn't come over")
	# time away
	Save.reset()
	Save.helpers = {"kitten": 5}
	Save.seen_at = Time.get_unix_time_from_system() - 3600.0
	var got := Save.collect_away()
	check(absf(got.get("got", 0.0) - 600.0) <= 1.0, "an hour away paid %s" % got)
	check(Save.collect_away().is_empty(), "paid twice for the same hour")
	Save.seen_at = Time.get_unix_time_from_system() - 9.0e6
	check(absf(Save.collect_away().get("got", 0.0) - 1200.0) <= 1.0, "the 2 hour limit doesn't hold")
	Save.seen_at = Time.get_unix_time_from_system() + 9.0e6
	check(Save.collect_away().is_empty(), "a clock set back paid out")

static func _plain(d: Dictionary) -> Variant:
	d.erase("seen_at")
	return JSON.parse_string(JSON.stringify(d))

func _write(p: String, text: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(text)
	f.close()

func _drag(from: Vector2, to: Vector2, steps := 12) -> void:
	touch(from, true, 0)
	await get_tree().process_frame
	var last := from
	for i in steps:
		var at := from.lerp(to, (i + 1.0) / steps)
		var e := InputEventScreenDrag.new()
		e.index = 0
		e.position = at * _scale()
		e.relative = (at - last) * _scale()
		e.velocity = e.relative * 60.0
		Input.parse_input_event(e)
		last = at
		await get_tree().process_frame
	touch(to, false, 0)
	await get_tree().process_frame

func _scroller(from: Node) -> ScrollContainer:
	for c in from.get_children():
		if c is ScrollContainer:
			return c
		var hit := _scroller(c)
		if hit != null:
			return hit
	return null

## Fingers do more than tap.
func fingers() -> void:
	await boot()
	rich(9)
	Save.treats = 5000.0
	app.go("title")
	await wait(0.5)
	# dragging a list scrolls it and buys nothing
	for id: String in ["shop", "map", "wardrobe"]:
		app.go(id)
		await wait(0.6)
		if id == "shop":
			await press("Toys")
		var sc := _scroller(app.stack[-1])
		check(sc != null, "no list on " + id)
		sc.scroll_vertical = 0
		await wait(0.1)
		var money := Save.treats
		var level: String = app.top()
		var r := sc.get_global_rect()
		var x := r.position.x + r.size.x * 0.8
		await _drag(Vector2(x, r.end.y - 40.0), Vector2(x, r.position.y + 30.0))
		await wait(0.3)
		var bar := sc.get_v_scroll_bar()
		var most := minf(60.0, bar.max_value - bar.page - 1.0)
		check(sc.scroll_vertical >= most, "%s doesn't scroll: %d" % [id, sc.scroll_vertical])
		check(Save.treats == money, "a drag bought something on " + id)
		check(app.top() == level, "a drag opened something on " + id)
	# the level card is a sheet that scrolls as well
	app.go("title")
	Save.toys = {"yarn": 1, "fish": 1, "hairball": 1, "laser": 1, "bait": 1, "cone": 1, "cuke": 1}
	app.open("card", {"level": 13})
	await wait(0.6)
	var card := _scroller(app.stack[-1])
	var mods := Save.mods.duplicate()
	await _drag(card.get_global_rect().get_center() + Vector2(100.0, 150.0), card.get_global_rect().get_center() + Vector2(100.0, -250.0))
	await wait(0.2)
	check(card.scroll_vertical > 30, "the level card doesn't scroll: %d" % card.scroll_vertical)
	check(Save.mods == mods, "a drag switched a modifier on")
	# two fingers let go of two buttons at once: only one opens
	app.go("title")
	await wait(0.5)
	var a := find("Shop").get_global_rect().get_center()
	var b := find("Map").get_global_rect().get_center()
	touch(a, true, 0)
	touch(b, true, 1)
	await get_tree().process_frame
	touch(a, false, 0)
	touch(b, false, 1)
	await wait(0.5)
	check(app.stack.size() == 2, "two buttons opened %d screens" % app.stack.size())
	# a finger that slides off a button doesn't press it
	app.go("title")
	await wait(0.5)
	a = find("Shop").get_global_rect().get_center()
	await _drag(a, a - Vector2(0.0, 300.0), 6)
	await wait(0.3)
	check(app.top() == "title", "sliding off Shop still opened " + app.top())
	# flick up to jump
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1})
	await start(6)
	while app.g.phase == "ready":
		await get_tree().process_frame
	await wait(0.3)
	check(app.g.cat.ground, "already in the air")
	await _drag(Vector2(225.0, 560.0), Vector2(225.0, 420.0), 4)
	check(not app.g.cat.ground, "a flick up didn't jump")
	# one thumb runs while the other jumps
	await wait(1.2)
	var taps: int = app.g.taps
	touch(Vector2(225.0, 780.0), true, 0)
	touch(app.hud._spot("jump"), true, 1)
	await get_tree().process_frame
	await get_tree().process_frame
	check(app.g.taps == taps + 1 and not app.g.cat.ground, "run and jump together failed")
	touch(Vector2(225.0, 780.0), false, 0)
	touch(app.hud._spot("jump"), false, 1)
	# the phone's back button and home button
	get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait(0.5)
	check(app.paused and app.top() == "pause", "back didn't pause")
	get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait(0.5)
	check(not app.paused and app.stack.is_empty(), "back didn't resume")
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_PAUSED)
	await wait(0.2)
	check(app.paused, "going to the home screen didn't pause")
	get_tree().root.propagate_notification(NOTIFICATION_APPLICATION_RESUMED)
	await wait(0.5)
	check(app.paused, "coming back should wait for the player")
	# one press that arrives twice, as on Android 16, is still one press
	await press("Settings")
	check(app.top() == "settings", "no settings in a pause")
	get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait(0.5)
	check(app.top() == "pause", "back from settings went to " + app.top())
	await press("Settings")
	for i in 2:
		get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		await wait(0.1)
	await wait(0.5)
	check(app.top() == "pause", "one press of back counted twice: " + app.top())
	await press("Leave the chase")
	await wait(0.9)
	check(app.top() == "title" and app.g == null, "leaving didn't go home")
	# hold to run
	Save.settings.hold = true
	await start(0)
	touch(Vector2(225.0, 780.0), true, 0)
	await wait(3.0)
	check(app.g.taps > 12, "holding gave only %d taps" % app.g.taps)
	touch(Vector2(225.0, 780.0), false, 0)
	Save.settings.hold = false
	# petting stops paying after a while
	app.quit_chase()
	await wait(0.9)
	Save.pets = 0
	Save.helpers = {}
	var before := Save.treats
	for i in 60:
		await tap(Vector2(app.size.x * 0.5, app.home.floor_at * app.size.y - 60.0))
	check(Save.pets == 40, "petted %d times" % Save.pets)
	check(Save.treats > before and Save.treats <= before + 40.0 * 7.0, "petting paid %s" % (Save.treats - before))
	# start over really clears it
	await wait(0.2)
	app.open("settings")
	await wait(0.4)
	await press("Start over")
	await press("Clear it all")
	await wait(0.4)
	check(Save.treats == 0.0 and Save.stars.is_empty() and app.top() == "title", "start over left something behind")
