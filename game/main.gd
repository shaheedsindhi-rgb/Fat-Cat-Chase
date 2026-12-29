extends Node
## Runs the game: which screen is open, the chase itself, the lessons in
## the first levels, and when to save.

const D = preload("res://game/data.gd")
const Kit = preload("res://game/kit.gd")
const Chase = preload("res://game/chase.gd")
const HomeView = preload("res://game/home_view.gd")
const ChaseView = preload("res://game/chase_view.gd")
const Hud = preload("res://game/hud.gd")
const Notes = preload("res://game/notes.gd")
const Screen = preload("res://game/ui/screen.gd")
const Story = preload("res://game/story.gd")
const Intro = preload("res://game/intro.gd")
const Board = preload("res://game/board.gd")
const SCREENS := {
	"title": preload("res://game/ui/title.gd"), "map": preload("res://game/ui/map.gd"), "card": preload("res://game/ui/card.gd"),
	"shop": preload("res://game/ui/shop.gd"), "wardrobe": preload("res://game/ui/wardrobe.gd"), "book": preload("res://game/ui/book.gd"),
	"settings": preload("res://game/ui/settings.gd"), "confirm": preload("res://game/ui/confirm.gd"), "pause": preload("res://game/ui/pause.gd"),
	"snack": preload("res://game/ui/snack.gd"), "result": preload("res://game/ui/result.gd"),
	"story": preload("res://game/ui/story.gd"), "board": preload("res://game/ui/board.gd"), "name": preload("res://game/ui/name.gd")}
const STEP := 1.0 / 60.0
const HOLD_RATE := 5.2         ## taps a second while a finger rests on the screen
const PET_LIMIT := 40
const MEALS := [0.0, 0.05, 0.12, 0.25]

static var with_intro := true  ## the tests go straight to the title

var size := Vector2(450.0, 900.0)
var home: HomeView
var view: ChaseView
var hud: Hud
var notes: Notes
var ui: Control
var stack: Array[Screen] = []
var g: Chase
var level_i := 0
var mods_now: Array = []
var paused := false
var ramp := 1.0                ## eases back in after a break
var away: Dictionary = {}

var _guard: Control            ## swallows touches just after a screen opens
var _guard_t := 0.0
var _wipe: ColorRect
var _wiping := false
var _toast: PanelContainer
var _toast_label: Label
var _toast_t := 0.0
var _hold_t := 0.0
var _save_t := 0.0
var _whole := 0.0
var _jumps_seen := 0
var _ducked := 0
var _pointed: Dictionary = {}  ## first-time hint -> the things it was shown for
var _pet_note := 0.0
var _left := false
var _back_t := 0.0             ## counts down after the back button
var _told := ""


func _ready() -> void:
	Save.load_file()
	Sound.apply()
	away = Save.collect_away()
	home = HomeView.new()
	add_child(home)
	view = ChaseView.new()
	add_child(view)
	hud = Hud.new()
	add_child(hud)
	notes = Notes.new()
	add_child(notes)
	ui = Control.new()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)
	Kit.full(ui)
	_guard = Control.new()
	_guard.visible = false
	add_child(_guard)
	Kit.full(_guard)
	_toast_label = Kit.label("", 18, Color.WHITE, 2, HORIZONTAL_ALIGNMENT_CENTER)
	_toast = Kit.panel(_toast_label, Kit.INK, 18, 11.0)
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.visible = false
	add_child(_toast)
	_wipe = ColorRect.new()
	_wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wipe.material = ShaderMaterial.new()
	_wipe.material.shader = preload("res://game/wipe.gdshader")
	_wipe.visible = false
	add_child(_wipe)
	Kit.full(_wipe)

	hud.run_tap.connect(_on_tap)
	hud.jump_tap.connect(_on_jump)
	hud.slam_tap.connect(_on_slam)
	hud.toy_tap.connect(_on_toy)
	hud.pause_tap.connect(pause)
	hud.passed.connect(_on_passed)
	home.gift_given.connect(_on_gift)
	get_viewport().size_changed.connect(fit)
	fit()
	_log("kept: %d levels, %d treats, board %s" % [Save.cleared_count(), Save.treats, Board.names()])
	Save.commit()
	if with_intro:
		var hello := Intro.new()
		add_child(hello)
		move_child(hello, _wipe.get_index())
		hello.done.connect(func() -> void: _change(func() -> void:
			hello.queue_free()
			_welcome(), hello.middle()))
	else:
		_welcome()

func _welcome() -> void:
	Sound.music("home")
	open("title")


# ---------------- the screen ----------------

func fit() -> void:
	size = get_viewport().get_visible_rect().size
	Kit.safe_top = 0.0
	Kit.safe_bottom = 0.0
	if OS.has_feature("mobile"):
		# stay clear of cameras and rounded corners
		var win := Vector2(DisplayServer.window_get_size())
		var safe := DisplayServer.get_display_safe_area()
		if win.y > 0.0 and safe.size.y > 0:
			var k := size.y / win.y
			Kit.safe_top = clampf(safe.position.y * k, 0.0, 90.0)
			Kit.safe_bottom = clampf((win.y - safe.end.y) * k, 0.0, 60.0)
	_log("size: %.1f %.1f %.1f %.1f" % [size.x, size.y, Kit.safe_top, Kit.safe_bottom])
	home.fit(size)
	view.fit(size)
	notes.ground = view.ground
	# built for one size, so build them again
	for i in stack.size():
		if stack[i].get_meta("id") != "result":
			_rebuild(i)

func _rebuild(i: int) -> void:
	var old := stack[i]
	var fresh := _make(old.get_meta("id"), old.data)
	stack[i] = fresh
	ui.add_child(fresh)
	ui.move_child(fresh, old.get_index())
	ui.remove_child(old)
	old.queue_free()
	_arrange()

func _make(id: String, data: Dictionary) -> Screen:
	var s: Screen = SCREENS[id].new()
	s.app = self
	s.data = data
	s.set_meta("id", id)
	return s

func open(id: String, data: Dictionary = {}) -> void:
	_let_go(ui)
	var s := _make(id, data)
	stack.append(s)
	ui.add_child(s)
	_block(0.22)
	_arrange()

## A second finger still resting on another button must not press it too.
func _let_go(from: Node) -> void:
	for c in from.get_children():
		if c is BaseButton and c.is_pressed():
			c.disabled = true
			c.disabled = false
		_let_go(c)

## Replaces the top screen with a fresh copy, for when its numbers changed.
func swap(id: String, data: Dictionary = {}) -> void:
	if stack.is_empty():
		return
	var old: Screen = stack.pop_back()
	ui.remove_child(old)
	old.queue_free()
	open(id, data)

func close() -> void:
	if stack.size() < 2:
		return
	_drop_top()
	stack[-1].refresh()
	_block(0.15)
	_arrange()

func _drop_top() -> void:
	var s: Screen = stack.pop_back()
	ui.remove_child(s)
	s.queue_free()

## Back to the title, or to something opened from it.
func go(id: String) -> void:
	home.wear = {}
	while not stack.is_empty():
		_drop_top()
	open("title")
	if id != "title":
		open(id)

func _arrange() -> void:
	var covered := false
	for i in range(stack.size() - 1, -1, -1):
		stack[i].visible = not covered
		if stack[i].solid:
			covered = true
	if g != null or stack.is_empty():
		home.visible = false
		return
	home.visible = not covered
	for i in range(stack.size() - 1, -1, -1):
		if stack[i].place != "home":
			stack[0].visible = false
			home.place(stack[i].place)
			return
	home.place("home")

func top() -> String:
	return String(stack[-1].get_meta("id")) if not stack.is_empty() else ""

## The screen below the top one.
func under() -> String:
	return String(stack[-2].get_meta("id")) if stack.size() > 1 else ""

## Between two scenes.
func busy() -> bool:
	return _wiping

func _block(time: float) -> void:
	_guard_t = time
	_guard.visible = true

func toast(text: String) -> void:
	_toast_label.text = text
	_toast.reset_size()
	_toast.visible = true
	_toast_t = 1.7

## Closes a circle on the cat, changes the scene, opens it again.
func _change(what: Callable, middle: Vector2) -> void:
	if _wiping:
		return
	_wiping = true
	_let_go(ui)
	_block(0.5)
	var far := size.length()
	var mat: ShaderMaterial = _wipe.material
	mat.set_shader_parameter("size", size)
	mat.set_shader_parameter("middle", middle)
	_wipe.visible = true
	var tw := create_tween()
	tw.tween_method(func(q: float) -> void: mat.set_shader_parameter("hole", q), far, -4.0, 0.26).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(what)
	tw.tween_interval(0.05)
	tw.tween_callback(func() -> void: mat.set_shader_parameter("middle", Vector2(size.x * 0.3, view.ground - 40.0) if g != null else Vector2(size.x * 0.5, size.y * 0.5)))
	tw.tween_method(func(q: float) -> void: mat.set_shader_parameter("hole", q), -4.0, far, 0.34).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func() -> void:
		_wipe.visible = false
		_wiping = false)


# ---------------- a chase ----------------

## level 0 to 24, or -1 for Midnight feast.
func start_chase(level: int, mods: Array) -> void:
	var tell := Story.before(level)
	if not tell.is_empty():
		var small := "%s  %s" % [D.level(level).id, D.level(level).name] if level >= 0 else ""
		_change(open.bind("story", {"parts": tell, "then": start_chase.bind(level, mods.duplicate()), "last": "Chase!", "small": small}), Vector2(size.x * 0.5, home.floor_at * size.y - 90.0))
		return
	_change(_begin.bind(level, mods.duplicate()), Vector2(size.x * 0.5, home.floor_at * size.y - 90.0) if g == null else Vector2(size.x * 0.3, view.ground - 40.0))

func _begin(level: int, mods: Array) -> void:
	while not stack.is_empty():
		_drop_top()
	level_i = level
	mods_now = mods
	away = {}
	home.wear = {}
	var stats := D.make_stats(Save.training, Save.helpers, mods)
	# a big dinner still shows a little the next day
	stats.fat_start = maxf(stats.fat_start, minf(0.34, Save.fat * 0.25))
	if level >= 0:
		D.go_easy(stats, Save.fails.get(level, 0))
	g = Chase.new(level, stats, Save.toy, Save.toys.get(Save.toy, 1), randi())
	paused = false
	ramp = 1.0
	_hold_t = 0.0
	_jumps_seen = 0
	home.visible = false
	view.start(g, Save.wear, Save.helpers)
	view.fit(size)
	hud.start(g)
	hud.show_jump = level != 0 or Save.stars_of(1) > 0 or Save.tips.has("jump")
	hud.show_toy = (level < 0 or level >= 2 or Save.tips.has("toy"))
	hud.active = true
	notes.wipe()
	Sound.music(D.WORLDS[g.world].id)
	view.shout("MIDNIGHT FEAST" if g.endless else String(g.level.name).to_upper(), 30.0, Color.WHITE, 1.6)
	if not g.endless and g.level.twist != "":
		view.shout(String(D.TWISTS[g.level.twist].name).to_upper() + "!", 27.0, Kit.BUTTER, 1.9)
	view.update(0.0, false)

## Somebody on the leaderboard has just been beaten.
func _on_passed(who: Dictionary, left: int) -> void:
	if left == 0:
		view.shout("FIRST PLACE!", 38.0, Kit.BUTTER, 1.8)
	elif who.me:
		view.shout("NEW BEST!", 34.0, Kit.BUTTER, 1.5)
	else:
		var text: String = "%s BEATEN!" % String(who.name).to_upper()
		for ch in text:
			if not Art.chonk.has_char(ch.unicode_at(0)):
				text = "ONE PLACE UP!"       # a name the fat letters can't spell
				break
		view.shout(text, 27.0, Kit.BUTTER, 1.4)
	Sound.play("star%d" % (3 if left < 3 else 2))
	Save.buzz(30)

func pause() -> void:
	if g == null or paused or g.phase == "done" or g.phase == "snack" or _wiping:
		return
	paused = true
	hud.active = false
	hud.release_all()
	Sound.play("click")
	open("pause")
	_block(0.3)

func resume() -> void:
	if g == null or not paused:
		return
	paused = false
	while not stack.is_empty():
		_drop_top()
	hud.active = true
	ramp = 0.0

func quit_chase() -> void:
	_change(func() -> void:
		_end()
		go("title"), Vector2(size.x * 0.3, view.ground - 40.0))

func _end() -> void:
	g = null
	paused = false
	view.stop()
	hud.stop()
	notes.wipe()
	while not stack.is_empty():
		_drop_top()
	Sound.music("home")
	Sound.hurry(false)

func eat(id: String) -> void:
	if g == null or not g.choose_snack(id):
		return
	while not stack.is_empty():
		_drop_top()
	_feed_events()
	hud.active = true
	ramp = 0.0

func _on_tap(pos: Vector2) -> void:
	if g == null or paused:
		return
	g.tap()
	view.poke(pos)

func _on_jump() -> void:
	if g != null and not paused:
		g.jump()

func _on_slam() -> void:
	if g != null and not paused:
		g.slam()

func _on_toy() -> void:
	if g != null and not paused and not g.use_toy():
		hud.refuse_toy()

func _process(dt: float) -> void:
	_back_t = maxf(0.0, _back_t - dt)
	_idle(minf(dt, 1.0))
	_tell()
	dt = minf(dt, 0.1)
	if _guard_t > 0.0:
		_guard_t -= dt
		if _guard_t <= 0.0:
			_guard.visible = false
	if _toast_t > 0.0:
		_toast_t -= dt
		_toast.modulate.a = clampf(_toast_t * 5.0, 0.0, 1.0)
		_toast.position = Vector2((size.x - _toast.size.x) * 0.5, Kit.safe_top + 78.0)
		_toast.visible = _toast_t > 0.0
	_pet_note = maxf(0.0, _pet_note - dt)
	if g == null or paused:
		return
	ramp = minf(1.0, ramp + dt * 1.5)
	dt *= 0.25 + 0.75 * ramp
	if Save.settings.hold and hud.holding > 0 and g.phase in ["ready", "run"]:
		_hold_t += dt
		while _hold_t >= 1.0 / HOLD_RATE:
			_hold_t -= 1.0 / HOLD_RATE
			g.tap()
	else:
		_hold_t = 0.0
	var moving := g.stop <= 0.0 and g.phase != "snack"
	var left := dt
	while left > 0.0001:
		var s := minf(left, STEP)
		left -= s
		g.step(s)
		_feed_events()
	view.purse = hud.purse
	hud.purse_bump = view.purse_bump
	view.update(dt, moving)
	_lessons()
	if g.phase == "snack" and stack.is_empty():
		hud.active = false
		hud.release_all()
		Sound.play("snack")
		open("snack", {"offered": g.offered})
		_block(0.6)
	elif g.phase == "done" and not _wiping:
		_finish()

## A line in the phone's own log, so that tests/phone.py can follow.
func _log(line: String) -> void:
	if OS.has_feature("mobile"):
		print(line)

func _tell() -> void:
	var now := top()
	if now == "" and g != null:
		now = "chase"
	if now != _told and not _wiping:
		_told = now
		_log("screen: " + now)

func _feed_events() -> void:
	var list := g.events
	g.events = []
	for e: Dictionary in list:
		view.on(e)
		match e.type:
			"spawn":
				if not e.m.decoy:
					_meet(e.m.type)
			"won", "lost":
				hud.active = false
				hud.release_all()
				notes.hint("")
				hud.nudge = ""
			"jump":
				_jumps_seen += 1
				if e.second:
					Save.tips["double"] = 1
			"catch":
				if e.m.boss:
					ramp = 0.12                     # a moment to enjoy it
				if not Save.tips.has("run"):
					Save.tips["run"] = 1
				if g.combo >= 3:
					_once("combo", "star_on", "Three in a row", "Every catch makes the next one count for more. Don't let one get away!")
			"bonk" when g.stats.rush: pass
			"bonk": _once("bonk", "life", "That cost half a heart", "Jump over things in the way. No hearts left means the chase is over.")
			"double": _once("coin", "trophy", "A x2 coin", "Everything counts double for a while.")
			"toy": Save.tips["toy"] = 1
			"bounce": Save.tips["pad"] = 1
			"land" when g.cat.on != null: Save.tips["shelf"] = 1
			"shield": _once("bubble", "bubble", "A bubble", "The next bump only pops the bubble.")
			"knock": _once("knock", "shelf", "Cats and shelves", "Push things off for points. Get them all for a bonus!")
			"smooth": _once("smooth", "jump", "Five in a row", "Jump over things without a bump and points keep coming.")

## Explains something the first time it happens.
func _once(tip: String, icon: String, title: String, text: String) -> void:
	if not Save.tips.has(tip):
		Save.tips[tip] = 1
		notes.tell(icon, title, text)

func _meet(type: String) -> void:
	if Save.met.has(type):
		return
	Save.met[type] = 1
	Save.new_mice.append(type)
	if type != "squeak":
		notes.meet(type)

## The first levels teach one button at a time.
func _lessons() -> void:
	var say := ""
	var pad := ""
	if g.phase == "run" or g.phase == "ready":
		var m := g.target()
		if level_i == 0 and not Save.tips.has("run"):
			pad = "run"
			say = "Tap, tap, tap!" if g.taps < 10 else "Faster! Catch that mouse!"
		elif level_i == 0 and not Save.tips.has("zoom") and g.cat.zoom > 45.0:
			say = "Fill the red ring for zoomies!"
		elif hud.show_jump and not Save.tips.has("jump") and g.phase == "run":
			for o in g.props:
				var ahead := o.x - g.cat.x
				if o.state == "ok" and not o.type in ["high", "shelf", "bounce"] and ahead > 0.0 and ahead < 330.0 and g.cat.ground:
					pad = "jump"
					say = "Tap JUMP to clear it!"
					if ahead < 210.0:
						ramp = minf(ramp, 0.12)
					break
			if _jumps_seen >= 3:
				Save.tips["jump"] = 1
		elif not Save.tips.has("double") and g.stats.jumps > 1 and not g.cat.ground and g.cat.jumps == 1:
			pad = "jump"
			say = "Press JUMP again, in the air!"
		elif hud.show_toy and g.stats.toy and not Save.tips.has("toy") and g.charge >= 1.0 and m != null and g.gap_to(m) < 420.0:
			pad = "toy"
			say = "Your toy is ready. Throw it!"
		elif not Save.tips.has("high") and g.phase == "run" and m != null and m.high and m.act in ["aim", "windup", "charge"]:
			say = "Stay down! Don't jump."
		elif not Save.tips.has("high") and g.phase == "run":
			for o in g.props:
				var ahead := o.x - g.cat.x
				if o.type == "high" and o.state == "ok" and ahead > -20.0 and ahead < 380.0:
					say = "Stay down! Don't jump."
					if ahead < 30.0:
						_ducked += 1
						if _ducked > 45:
							Save.tips["high"] = 1
					break
		if say == "" and g.phase == "run":
			var first := _first_time()
			if not first.is_empty():
				say = first[0]
				pad = first[1]
	if g.zooming():
		Save.tips["zoom"] = 1
	hud.nudge = pad
	notes.hint(say)

## A word about shelves, springy things and gaps, the first time one comes near.
## Gone for good once the cat has used it, or has walked past a few.
func _first_time() -> Array:
	if not Save.tips.has("shelf") and hud.show_jump:
		for l in g.ledges:
			var ahead := l.x - g.cat.x
			if l.h < 120.0 and ahead > -l.w * 0.5 and ahead < 300.0 and g.cat.on == null:
				if _seen_first("shelf", l.id):
					return []
				return ["Jump up there!", "jump"]
	for o in g.props:
		var ahead := o.x - g.cat.x
		if o.type == "gap" and o.passed and o.state == "ok":
			Save.tips["gap"] = 1
		elif o.type == "gap" and not Save.tips.has("gap") and ahead > 0.0 and ahead < 340.0 and g.cat.ground:
			if _seen_first("gap", o.id):
				return []
			if ahead < 200.0:
				ramp = minf(ramp, 0.12)
			return ["Mind the gap. Jump!", "jump"]
		elif o.type == "bounce" and not Save.tips.has("pad") and ahead > 0.0 and ahead < 360.0:
			if _seen_first("pad", o.id):
				return []
			return ["Run onto it and fly!", ""]
	return []

## True once this kind has been pointed at often enough.
func _seen_first(tip: String, id: int) -> bool:
	var ids: Array = _pointed.get_or_add(tip, [])
	if not ids.has(id):
		ids.append(id)
	if ids.size() > 3:
		Save.tips[tip] = 1
		return true
	return false

func _finish() -> void:
	var r := g.result()
	r.level = level_i
	r.endless = g.endless
	r.boss = not g.endless and g.level.boss
	r.first = false
	r.best = false
	r.bonus = 0.0
	for id: String in mods_now:
		r.bonus += D.MODIFIERS[id].bonus
	var before := Save.cleared_count()
	var feast_before := Save.feast_open()
	if g.endless:
		Save.feast_runs += 1
		Save.feast_best = maxi(Save.feast_best, r.caught)
		r.was = Board.best_of(Save.player)
		r.place = Board.place(r.score, Save.player)
		r.entry = Board.add(Save.player, {"score": r.score, "waves": r.waves, "caught": r.caught, "combo": r.combo}) if Save.player != "" else {}
		r.best = r.score > r.was and Save.player != ""
	elif r.cleared:
		r.first = Save.stars_of(level_i) == 0
		r.was = Save.scores.get(level_i, 0)
		r.best = r.score > r.was and r.was > 0
		Save.stars[level_i] = maxi(Save.stars_of(level_i), r.stars)
		Save.scores[level_i] = maxi(r.was, r.score)
		Save.fails.erase(level_i)
		if r.boss:
			for id: String in D.WARDROBE.hat.items:
				if D.WARDROBE.hat.items[id].get("loot", -1) == g.world and not Save.owned.hat.has(id):
					Save.owned.hat.append(id)
					r.loot = id
	else:
		Save.fails[level_i] = mini(9, Save.fails.get(level_i, 0) + 1)
	r.feast = Save.feast_open() and not feast_before
	r.opened = []
	for id: String in D.MODIFIERS:
		var need: int = D.MODIFIERS[id].need
		if before < need and Save.cleared_count() >= need:
			r.opened.append(id)
	for type: String in r.tally:
		Save.dex[type] = Save.dex.get(type, 0) + r.tally[type]
	Save.earn(r.treats + r.reward)
	Save.pets = 0
	Save.totals.plays += 1
	Save.totals.caught += r.caught
	Save.totals.taps += r.taps
	Save.totals.air += r.air
	Save.fat = clampf(r.fat + MEALS[r.tier], 0.05, 2.4)
	Save.totals.heaviest = maxf(Save.totals.heaviest, D.kg_of(Save.fat))
	Save.commit()
	_log("chase over: %s %s, %d stars, %d points, %d of %d caught" % ["feast" if g.endless else g.level.id, "cleared" if r.cleared else "lost", r.stars, r.score, r.caught, r.total])
	_change(func() -> void:
		home.fat = r.fat
		home.fat_goal = r.fat
		_end()
		open("title")
		var part := "boss%d" % D.level(level_i).w
		if r.boss and r.cleared and not Story.seen(part):
			open("story", {"parts": [part], "last": "Go on", "then": func() -> void: _change(func() -> void:
				_drop_top()
				open("result", r)
				_block(0.6), size * 0.5)})
		else:
			open("result", r)
			_block(0.6), Vector2(size.x * 0.3, view.ground - 40.0))

func _on_gift() -> void:
	home.fat_goal = -1.0
	var r: Dictionary = stack[-1].data if top() == "result" else {}
	if r.is_empty():
		return
	if r.tier == 0:
		Sound.play("purr")
		home.pop()
	else:
		Sound.play("snack")
		Sound.play("meow")
		for i in 3 + r.tier * 2:
			home.pop()


# ---------------- at home ----------------

## Helpers earn while you look on.
func _idle(dt: float) -> void:
	var rate := D.idle_per_minute(Save.helpers)
	if rate <= 0.0:
		return
	Save.treats += rate * dt / 60.0
	if floorf(Save.treats) != _whole:
		_whole = floorf(Save.treats)
		Save.changed.emit()
	_save_t += dt
	if _save_t > 20.0:
		_save_t = 0.0
		Save.commit()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and g == null and not _wiping and home.visible and home.hits(event.position):
		if top() in ["title", "wardrobe", "result"]:
			_pet()
			get_viewport().set_input_as_handled()

func _pet() -> void:
	home.pet()
	Save.buzz(10)
	if Save.pets < PET_LIMIT:
		Save.pets += 1
		var worlds := 0
		while worlds < 4 and Save.beaten(worlds):
			worlds += 1
		var n := roundi(D.WORLDS[worlds].mult)
		Save.earn(n)
		home.pop("+%d" % n if n > 1 or Save.pets % 3 == 1 else "")
		Sound.play("purr" if Save.pets % 8 == 1 else "tap", 1.0 + 0.02 * (Save.pets % 8))
	elif _pet_note <= 0.0:
		_pet_note = 4.0
		home.feel("smug", 1.5)
		Sound.play("grump")
		toast("Enough petting. The cat wants to hunt.")

func start_over() -> void:
	Save.start_over()
	away = {}
	home.wear = {}
	go("title")


# ---------------- the phone ----------------

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_back()
		elif event.keycode == KEY_P and paused and top() == "pause":
			resume()
			get_viewport().set_input_as_handled()

func _back() -> void:
	if _wiping:
		return
	if g != null and not paused:
		if g.phase == "snack":
			return
		pause()
	elif not stack.is_empty():
		stack[-1].back()

## Back on the title screen leaves the game.
func leave() -> void:
	Save.commit()
	if OS.has_feature("web"):
		# a page can't close itself; the Android app around it can
		JavaScriptBridge.eval("window.FatCatPhone && setTimeout(() => FatCatPhone.close(), 150)")
		return
	get_tree().quit()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			# Android 16 tells us twice about one press of the back button
			if _back_t <= 0.0:
				_back()
			_back_t = 0.35
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			if is_node_ready() and not _left:
				_left = true
				if g != null and g.phase in ["ready", "run"]:
					pause()
				Save.commit()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN:
			if is_node_ready() and _left:
				_left = false
				var got := Save.collect_away()
				if not got.is_empty():
					away = got
					Save.commit()
					if top() == "title":
						stack[-1].refresh()
		NOTIFICATION_WM_CLOSE_REQUEST:
			if is_node_ready():
				Save.commit()
