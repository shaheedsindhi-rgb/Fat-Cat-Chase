extends "res://tests/driver.gd"
## Takes a picture of every screen. -- <what> <folder>

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var what: String = args[0] if args.size() > 0 else "menus"
	if args.size() > 1:
		out = args[1]
	DirAccess.make_dir_recursive_absolute(out)
	seed(7)
	await get_tree().process_frame
	await call(what)
	print("tour done, problems: ", fails)
	get_tree().quit(1 if fails > 0 else 0)

func menus() -> void:
	await boot()
	await wait(1.4)
	await shot("01_title_new")
	for i in 12:
		await tap(Vector2(app.size.x * 0.5, app.size.y * 0.6))
	await shot("02_petting")
	rich(7)
	Save.helpers = {"kitten": 7, "vacuum": 2, "gang": 1}
	Save.toys = {"yarn": 2, "fish": 1, "hairball": 1}
	Save.met = {"squeak": 1, "dash": 1, "snap": 1, "chunk": 1, "cheddar": 1, "boing": 1, "dig": 1, "float": 1}
	Save.dex = {"squeak": 31, "dash": 12, "snap": 8, "chunk": 3, "cheddar": 1, "boing": 4, "dig": 2}
	Save.new_mice = ["dig", "float"]
	Save.fat = 0.95
	Save.owned.hat.append("pothelm")
	app.go("title")
	await wait(1.5)
	await shot("03_title_later")
	app.open("map")
	await wait(0.6)
	await shot("04_map")
	app.open("card", {"level": 7})
	await wait(0.6)
	await shot("05_card")
	app.close()
	await wait(0.3)
	app.open("card", {"level": -1})
	await wait(0.5)
	await shot("06_card_feast")
	app.go("shop")
	await wait(0.5)
	await shot("07_shop_training")
	await press("Helpers")
	await shot("08_shop_helpers")
	await press("Toys")
	await shot("09_shop_toys")
	app.go("wardrobe")
	await wait(0.9)
	await shot("10_wardrobe")
	await press("Hats")
	await shot("11_hats")
	app.go("book")
	await wait(0.5)
	await shot("12_book")
	app.go("title")
	app.open("settings")
	await wait(0.5)
	await shot("13_settings")
	await press("Start over")
	await shot("14_confirm")

## The first three levels as a new player sees them.
func lessons() -> void:
	await boot()
	var bot: RefCounted = load("res://tests/bot.gd").new()
	bot.rate = 5.5
	bot.skill = 1.0
	bot.rng.seed = 3
	await wait(1.0)
	await press("Chase")
	await wait(0.5)
	await shot("20_ready")
	await wait(1.7)
	await shot("21_lesson_run")
	await play(bot, 4.0)
	await shot("22_running")
	await play(bot, 60.0, func() -> bool: return app.g.caught >= 1)
	await shot("23_caught")
	await play(bot, 60.0, func() -> bool: return app.g.zooming())
	await wait(0.3)
	await shot("24_zoomies")
	await play(bot, 90.0, func() -> bool: return app.g.phase == "won")
	await wait(0.5)
	await shot("25_won")
	await wait(4.2)
	await shot("26_result")
	await wait(1.6)
	await shot("27_result_paid")
	await start(1)
	bot.skill = 0.0
	await play(bot, 40.0, func() -> bool: return app.hud.nudge == "jump")
	await wait(0.25)
	await shot("28_lesson_jump")
	bot.skill = 1.0
	bot.seen = {}
	await play(bot, 40.0, func() -> bool: return app.notes.busy())
	await wait(0.5)
	await shot("29_new_mouse")
	Save.stars[1] = 1
	app.quit_chase()
	await wait(0.8)
	await start(2)
	bot.toy_wait = 99.0
	await play(bot, 40.0, func() -> bool: return app.hud.nudge == "toy")
	await wait(0.2)
	await shot("30_lesson_toy")
	app.pause()
	await wait(0.4)
	await shot("31_pause")
	app.resume()
	await play(bot, 60.0, func() -> bool: return app.top() == "snack")
	await wait(0.7)
	await shot("32_snack")

func _bot(rate := 6.0, skill := 1.0) -> RefCounted:
	var bot: RefCounted = load("res://tests/bot.gd").new()
	bot.rate = rate
	bot.skill = skill
	bot.rng.seed = 11
	return bot

## One picture every few seconds in every world.
func worlds() -> void:
	await boot()
	rich(39)
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1})
	for id: String in D.DEX:
		Save.met[id] = 1
	Save.helpers = {"kitten": 5, "vacuum": 1}
	var looks := [["marmalade", "santa", "none", "bell", "paws"], ["calico", "flowers", "round", "scarf", "leaves"], ["midnight", "wizard", "shades", "cape", "stars"], ["robo", "pirate", "patch", "bowtie", "bubbles"], ["galaxy", "spacehelm", "none", "medal", "hearts"]]
	var toys := ["yarn", "fish", "cone", "zap", "cuke"]
	for w in 5:
		var k: Array = looks[w]
		Save.wear = {"fur": k[0], "hat": k[1], "face": k[2], "neck": k[3], "trail": k[4]}
		Save.toy = toys[w]
		Save.toys[toys[w]] = 3
		await start(w * D.PER + [4, 5, 3, 3, 5][w])
		var bot := _bot(5.0, 0.85)
		for i in 5:
			await play(bot, 3.7)
			await shot("4%d_%s_%d" % [w, D.WORLDS[w].id, i])
		app.quit_chase()
		await wait(0.8)

## Every boss, once its music starts.
func bosses() -> void:
	await boot()
	rich(39)
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1})
	for id: String in D.DEX:
		Save.met[id] = 1
	for w in 5:
		Save.toy = "bait"
		Save.toys["bait"] = 1
		await start(D.boss_of(w))
		var bot := _bot(7.5, 1.0)
		app.g.stats.tap *= 1.5
		await play(bot, 120.0, func() -> bool: return app.g.target() != null and app.g.target().boss)
		app.g.stats.tap /= 1.5
		bot.rate = 5.2
		for i in 6:
			await play(bot, 2.6)
			await shot("5%d_%s_%d" % [w, D.WORLDS[w].id, i])
		app.quit_chase()
		await wait(0.8)

## How heavy is a frame? Prints the numbers that matter on a phone.
func speed() -> void:
	await boot()
	rich(39)
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1})
	Save.helpers = {"kitten": 9, "vacuum": 3}
	Save.wear.trail = "stars"
	Save.wear.neck = "cape"
	for w in 5:
		await start(w * D.PER + 5)
		var bot := _bot(6.5, 0.9)
		await play(bot, 3.0)
		var most := 0
		var sum := 0.0
		var n := 0
		for i in 40:
			await play(bot, 0.1)
			most = maxi(most, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			sum += Performance.get_monitor(Performance.TIME_PROCESS)
			n += 1
		print("%s: draw calls up to %d, script %.2f ms, pictures %.0f MB, memory %.0f MB, %d frames a second here" % [D.WORLDS[w].id, most, sum / n * 1000.0,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, OS.get_static_memory_usage() / 1048576.0, Engine.get_frames_per_second()])
		app.quit_chase()
		await wait(0.8)
	print("home: pictures %.0f MB" % (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0))

## The screens most likely to break on an unusual phone.
func sizes() -> void:
	await boot()
	rich(7)
	know({"run": 1, "zoom": 1, "book": 1})
	Save.toys = {"yarn": 2, "fish": 1, "hairball": 1, "laser": 1, "bait": 1, "cone": 1, "cuke": 1, "zap": 1}
	Save.helpers = {"kitten": 7, "vacuum": 2}
	Save.fat = 1.4
	Save.wear.hat = "santa"
	app.go("title")
	await wait(1.3)
	await shot("a_title")
	app.open("card", {"level": 7})
	await wait(0.6)
	await shot("b_card")
	app.go("wardrobe")
	await wait(0.9)
	await shot("c_wardrobe")
	app.go("title")
	Save.stars[14] = 1
	await start(15)
	var bot := _bot(6.0, 1.0)
	await play(bot, 90.0, func() -> bool: return app.notes.busy())
	await wait(0.6)
	await shot("d_chase")
	await play(bot, 90.0, func() -> bool: return app.top() == "snack")
	await wait(0.6)
	await shot("e_snack")
	app.g.health = 2
	bot.rate = 9.0
	await play(bot, 200.0)
	await wait(4.5)
	await shot("f_result")

## Modifiers, toys and every kind of dinner.
func extras() -> void:
	await boot()
	rich(39)
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1})
	for id: String in D.DEX:
		Save.met[id] = 1
	var bot := _bot(5.5, 1.0)
	for m: Array in [["dark", 21, "cone"], ["mirror", 6, "laser"], ["belly", 12, "hairball"], ["floaty", 2, "bait"]]:
		Save.toy = m[2]
		Save.toys[m[2]] = 5
		await start(m[1], [m[0]])
		await shot("60_%s_0" % m[0])
		await play(bot, 3.0)
		await shot("60_%s_1" % m[0])
		var toys_used := [false]
		var watch := func() -> bool:
			if app.g.charge < 0.2:
				toys_used[0] = true
			return toys_used[0]
		await play(bot, 14.0, watch)
		await wait(0.25)
		await shot("60_%s_2" % m[0])
		app.quit_chase()
		await wait(0.8)
	for tier in 4:
		var r := {"cleared": tier >= 2, "stars": maxi(0, tier), "tier": tier, "reward": tier * 40, "treats": tier * 31, "caught": tier * 2, "total": 7,
			"escaped": 1, "fat": 0.2 + tier * 0.6, "tally": {}, "waves": 3, "streak": 2, "air": 0, "bonks": 0, "taps": 9, "fat_max": 1.0,
			"level": D.boss_of(0) if tier == 3 else 5, "endless": false, "score": 1200 + tier * 2400, "was": 900, "combo": 3 + tier, "smooth": 4, "boss": tier == 3, "first": true, "best": false, "bonus": 0.4 if tier == 2 else 0.0, "opened": ["dark"] if tier == 2 else [], "feast": tier == 3}
		if tier == 3:
			r.loot = "pothelm"
		Save.fat = r.fat
		app.go("title")
		app.open("result", r)
		await wait(0.7)
		await shot("70_result_%d_a" % tier)
		await wait(1.9)
		await shot("70_result_%d_b" % tier)

## Close-ups at the size of a real phone.
func phone() -> void:
	await boot()
	rich(9)
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1})
	Save.met = {"squeak": 1, "dash": 1, "snap": 1, "chunk": 1, "boing": 1}
	Save.totals.plays = 4.0
	Save.wear = {"fur": "calico", "hat": "party", "face": "round", "neck": "bandana", "trail": "paws"}
	Save.fat = 0.7
	app.go("title")
	await wait(1.6)
	await shot("p_title")
	await start(3)
	var bot := _bot(6.0, 1.0)
	await play(bot, 5.0)
	await shot("p_chase")
	await play(bot, 60.0, func() -> bool: return app.g.caught >= 3)
	await wait(0.15)
	await shot("p_catch")

## Midnight feast through a change of world, and a closer look at the
## bosses' own tricks.
func tricks() -> void:
	await boot()
	rich(39)
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1})
	for id: String in D.DEX:
		Save.met[id] = 1
	var bot := _bot(7.0, 1.0)
	await start(-1)
	for i in 8:
		app.g.waves.append([])
	app.g.wave_no = 8
	app.g.stats.tap *= 1.4
	await play(bot, 90.0, func() -> bool: return app.g.wave_no >= 10)
	await wait(0.35)
	await shot("80_feast_fade")
	await play(bot, 2.0)
	await shot("81_feast_garden")
	app.quit_chase()
	await wait(0.8)
	Save.toy = "yarn"
	for item: Array in [[7, "windup"], [7, "tired"], [15, "dive"], [15, "aim"], [15, "dizzy"], [23, "aimhigh"], [31, "shout"], [31, "windup"], [39, "rockets"], [39, "laser"], [39, "hover"], [39, "hot"]]:
		for id: String in D.TRAINING:
			Save.training[id] = mini(D.TRAINING[id].max, item[0] / 2)
		await start(item[0])
		app.g.stats.tap *= 2.5
		await play(bot, 90.0, func() -> bool: return app.g.target() != null and app.g.target().boss)
		if app.g == null:
			continue
		app.g.stats.tap /= 2.5
		bot.rate = 4.8
		var seen: Dictionary = {}
		var want: String = item[1]
		var hit := func() -> bool:
			var m: RefCounted = app.g.target()
			if m != null and m.boss:
				seen[m.act] = 1
				return String(m.act).begins_with(want)
			return false
		await play(bot, 26.0, hit)
		await wait(0.18)
		await shot("82_%02d_%s" % [item[0], want])
		print(item, " acts seen: ", seen.keys())
		bot.rate = 7.0
		if app.g != null:
			app.quit_chase()
		await wait(0.9)

## The title screen after a chase and after a long time away.
func back_home() -> void:
	await boot()
	rich(3)
	Save.training = {}
	Save.treats = 90.0
	Save.totals.plays = 2.0
	Save.fat = 1.1
	var r := {"cleared": false, "stars": 0, "tier": 1, "reward": 9, "treats": 12, "caught": 2, "total": 7, "escaped": 3, "fat": 0.9, "tally": {}, "waves": 3, "streak": 2, "air": 0,
		"bonks": 0, "taps": 9, "fat_max": 1.0, "level": 3, "endless": false, "boss": false, "first": false, "best": false, "bonus": 0.0, "opened": [], "feast": false}
	app.go("title")
	app.open("result", r)
	await wait(1.5)
	app.go("title")
	await wait(1.4)
	await shot("90_title_after")
	Save.helpers = {"kitten": 5}
	app.away = {"got": 1200.0, "time": 50000.0}
	app.go("title")
	await wait(1.2)
	await shot("91_title_away")

## Every page of the story, with and without a dressed-up cat.
func story() -> void:
	await boot()
	Save.tips = {"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1}
	Save.fat = 0.05
	app.go("title")
	await wait(0.6)
	await shot("st_00_title_new")
	var n := 1
	for id: String in ["start", "boss0", "boss1", "boss2", "boss3", "boss4"]:
		Save.fat = {"start": 0.05, "boss0": 0.35, "boss1": 0.6, "boss2": 0.9, "boss3": 1.2, "boss4": 1.6}[id]
		app.open("story", {"parts": [id], "then": app.close, "last": "Chase!"})
		var s: Node = app.stack[-1]
		while true:
			while s._up < s._pages[s._page].size():
				await wait(0.9)
				s._on()
			await wait(1.7)
			await shot("st_%02d_%s_%d" % [n, id, s._page])
			n += 1
			if s._page == s._pages.size() - 1:
				break
			s._on()
			await wait(0.1)
		s._finish()
		await wait(0.4)
	for i in 5:
		Save.stars[D.boss_of(i)] = 3 if i < 2 else 0
		if i >= 2:
			Save.stars.erase(D.boss_of(i))
	Save.tips.erase("st_boss4")
	app.go("title")
	await wait(1.4)
	await shot("st_90_title_two")
	app.open("map")
	await wait(0.6)
	await shot("st_91_map")

## The bits between the levels, each on its own, then all together.
func bits() -> void:
	await boot()
	Save.tips = {"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1, "st_start": 1}
	for i in D.LEVEL_COUNT:
		var id: String = D.level(i).tale
		if not Story.PARTS.has(id):
			continue
		Save.fat = 0.05 + i * 0.045
		app.open("story", {"parts": [id], "then": app.close, "last": "Chase!", "small": "%s  %s" % [D.level(i).id, D.level(i).name]})
		var s: Node = app.stack[-1]
		await wait(float(OS.get_environment("BIT")) if OS.get_environment("BIT") != "" else 1.62)
		await shot("bit_%02d" % i)
		s._finish()
		await wait(0.3)
	app.open("story", {"parts": Story.so_far(5), "then": app.close, "last": "Back to the map"})
	var book: Node = app.stack[-1]
	var n := 0
	while app.top() == "story" and n < 40:
		while book._up < book._pages[book._page].size():
			await wait(0.8)
			book._on()
		await wait(1.2)
		if book._names[book._page] in ["Crumb Kitchen", "Cheese Moon"]:
			await shot("book_%02d" % n)
		n += 1
		if book._page == book._pages.size() - 1:
			book._finish()
			await wait(0.3)
		else:
			book._on()

## The studio's intro, a picture every 0.1 seconds.
func intro() -> void:
	await boot(true, true)
	var hello: Node = null
	for c in app.get_children():
		if c.has_signal("done") and c.has_method("finish"):
			hello = c
	hello.t = 0.0
	hello.set_process(false)
	for i in 36:
		hello.t = i * 0.1
		hello.queue_redraw()
		await shot("in_%02d" % i)

## The endless mode, the leaderboard and what a chase was worth.
func feast() -> void:
	await boot()
	await wait(1.4)
	await shot("f_01_title_locked")
	app.open("board")
	await wait(0.6)
	await shot("f_02_board_empty")
	rich(8)
	Save.fat = 0.7
	Save.scores = {3: 4210}
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1, "high": 1})
	app.go("title")
	await wait(1.3)
	await shot("f_03_title_open")
	app.open("card", {"level": 3})
	await wait(0.5)
	await shot("f_04_card_twist")
	app.close()
	await wait(0.2)
	app.open("card", {"level": -1})
	await wait(0.5)
	await shot("f_05_card_feast")
	await start(-1)
	var bot := _bot(6.5, 1.0)
	await play(bot, 8.0)
	await shot("f_06_chase")
	await play(bot, 90.0, func() -> bool: return app.hud._next >= 1)
	await wait(0.3)
	await shot("f_07_passed")
	await play(bot, 90.0, func() -> bool: return app.g.score > 7000)
	app.g.health = 1
	app.g.cat.inv = 0.0
	app.g._ouch(1, "hurt")
	await wait(1.2)
	await shot("f_08_out")
	await wait(5.2)
	await shot("f_09_name")
	check(app.top() == "name", "nobody asks for a name")
	for ch in "Shaheed":
		app.stack[-1]._edit.insert_text_at_caret(ch)
	app.stack[-1]._check()
	await wait(0.3)
	await shot("f_10_name_typed")
	await press("Put it on the board")
	await wait(0.8)
	await shot("f_11_result")
	Save.board.append_array([{"n": "Ayesha", "s": 9120, "w": 12, "c": 21, "x": 14, "f": "calico"}, {"n": "Big Mo", "s": 26400, "w": 22, "c": 39, "x": 19, "f": "robo"}, {"n": "Yusuf", "s": 3300, "w": 8, "c": 11, "x": 8, "f": "midnight"}])
	await press("Not you?")
	await wait(0.4)
	await shot("f_12_name_known")
	await press("Back")
	await press("Leaders")
	await wait(0.6)
	await shot("f_13_board")
	app.go("title")
	await wait(0.4)
	var base := {"cleared": true, "tier": 2, "reward": 84, "treats": 61, "caught": 9, "total": 9, "escaped": 0, "fat": 0.8, "tally": {}, "waves": 7, "streak": 9, "air": 2, "bonks": 1,
		"taps": 90, "fat_max": 1.0, "level": 3, "endless": false, "boss": false, "first": true, "best": false, "was": 0, "bonus": 0.0, "opened": ["turbo"], "feast": false, "why": "", "combo": 9}
	for item: Array in [[2, 3600, 0, "two"], [3, 9100, 0, "three"], [2, 9100, 1, "escaped"], [1, 900, 2, "one"]]:
		var r := base.duplicate()
		r.stars = item[0]
		r.tier = item[0]
		r.score = item[1]
		r.escaped = item[2]
		app.go("title")
		app.open("result", r)
		await wait(3.4)
		await shot("f_2%d_result_%s" % [item[0], item[3]])
	var lost := base.duplicate()
	lost.merge({"cleared": false, "stars": 0, "tier": 1, "score": 800, "why": "hurt", "opened": [], "caught": 3}, true)
	app.go("title")
	app.open("result", lost)
	await wait(2.4)
	await shot("f_30_result_hurt")

func knocked() -> void:
	await boot()
	rich(8)
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1, "high": 1})
	await start(3)
	var bot := _bot(6.5, 1.0)
	await play(bot, 5.0)
	app.g.health = 1
	app.g._ouch(1, "hurt")
	for i in 10:
		await wait(0.07 if i < 7 else 0.3)
		await shot("k_%02d" % i)
	app.quit_chase()
	await wait(0.8)
	app.go("title")
	await wait(1.2)
	await shot("k_title")

## Every level that has something of its own, and the bosses' high attacks.
func twists() -> void:
	await boot()
	rich(39)
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1, "high": 1})
	for id: String in D.DEX:
		Save.met[id] = 1
	var bot := _bot(6.0, 0.9)
	for lv in D.LEVEL_COUNT:
		if D.level(lv).twist == "":
			continue
		await start(lv)
		await wait(0.3)
		await shot("t_%02d_%s_a" % [lv, D.level(lv).twist])
		await play(bot, 6.5)
		await shot("t_%02d_%s_b" % [lv, D.level(lv).twist])
		app.quit_chase()
		await wait(0.8)
	for lv: int in [7, 15, 31, 39]:
		await start(lv)
		app.g.wave_no = app.g.waves.size() - 1
		var watch := func() -> bool:
			var m: RefCounted = app.g.target()
			if m != null and m.boss and lv != 15:
				m.high = true
			if app.g.health < 6:
				app.g.health = 6
			if m != null and m.boss and m.hp > 4 and lv == 7:
				m.hp = 4
			if lv == 15:
				return app.g.props.any(func(p: RefCounted) -> bool: return p.kind == "mound" and p.x > app.g.cat.x + 80.0)
			return app.g.hazards.any(func(z: RefCounted) -> bool: return z.high and z.t > 0.12)
		await play(bot, 40.0, watch)
		await shot("t_boss%d" % lv)
		app.quit_chase()
		await wait(0.8)

func mounds() -> void:
	await boot()
	rich(39)
	know({"run": 1, "jump": 1, "toy": 1, "zoom": 1, "book": 1, "high": 1})
	await start(15)
	await wait(2.0)
	for i in 3:
		app.g._molehill(app.g.cat.x + 160.0 + i * 90.0)
	await wait(0.1)
	await shot("m_mounds")
	app.pause()
	await wait(0.5)
	await shot("m_pause")
	app.quit_chase()
	await wait(0.8)
	await start(8)
	await wait(2.0)
	touch(app.hud._spot("jump"), true, 1)
	touch(app.hud._spot("jump"), false, 1)
	await wait(0.3)
	await shot("m_double")

## What the cat says, below a camera and without one.
func bubbles() -> void:
	await boot()
	rich(3)
	Save.totals.plays = 5.0
	Save.new_mice = ["snap", "chunk"]
	know({"run": 1})
	for top in [0.0, 53.0]:
		for fat in [0.2, 1.8]:
			Save.fat = fat
			for away in [false, true]:
				app.away = {"got": 1234.0, "time": 50000.0} if away else {}
				app.go("title")
				app.home.fat = fat
				Kit.safe_top = top
				app.stack[-1].queue_free()
				app.stack.clear()
				app.open("title")
				await wait(1.6)
				await shot("b_%d_%d_%s" % [top, fat * 10, "away" if away else "book"])
	Kit.safe_top = 0.0
