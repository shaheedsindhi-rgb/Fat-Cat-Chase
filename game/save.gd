extends Node
## Your progress. Written to the phone after anything worth keeping, with a
## second copy in case the first one is ever damaged.

const D = preload("res://game/data.gd")
const Board = preload("res://game/board.gd")
const PATH := "user://fat_cat_chase.save"
const COPY := "user://fat_cat_chase.backup"
const FEAST_AFTER := 2            ## the level that opens Midnight feast: 1-3

signal changed ## treats or anything the menus show

var treats := 0.0
var stars: Dictionary = {}        ## level number -> best stars
var fails: Dictionary = {}        ## level number -> tries failed in a row
var training: Dictionary = {}
var helpers: Dictionary = {}
var toys: Dictionary = {"yarn": 1}
var toy := "yarn"
var mods: Array = []
var owned: Dictionary = {}
var wear: Dictionary = {}
var dex: Dictionary = {}          ## mouse -> how many caught
var met: Dictionary = {}
var new_mice: Array = []
var tips: Dictionary = {}
var fat := 0.12
var pets := 0
var feast_best := 0
var feast_runs := 0
var scores: Dictionary = {}       ## level number -> best score
var board: Array = []             ## the leaderboard of this phone, see board.gd
var player := ""                  ## whose turn it is
var totals: Dictionary = {}
var settings: Dictionary = {}
var seen_at := 0.0
var path := PATH                  ## tests point these somewhere else
var copy := COPY


func _init() -> void:
	reset()

func reset() -> void:
	treats = 0.0
	stars = {}
	fails = {}
	training = {}
	helpers = {}
	toys = {"yarn": 1}
	toy = "yarn"
	mods = []
	owned = {"fur": ["marmalade"], "hat": ["none", "santa"], "face": ["none"], "neck": ["none"], "trail": ["none"]}
	wear = {"fur": "marmalade", "hat": "none", "face": "none", "neck": "none", "trail": "none"}
	dex = {}
	met = {}
	new_mice = []
	tips = {}
	fat = 0.12
	pets = 0
	feast_best = 0
	feast_runs = 0
	scores = {}
	board = []
	player = ""
	totals = {"caught": 0.0, "taps": 0.0, "air": 0.0, "plays": 0.0, "heaviest": 4.0}
	settings = {"music": true, "sound": true, "buzz": true, "hold": false, "shake": true, "swap": false}
	seen_at = Time.get_unix_time_from_system()

## Clears the game, but keeps the sound and control choices and the
## leaderboard: other people's scores are on there too.
func start_over() -> void:
	var keep := settings.duplicate()
	var names := board
	var who := player
	reset()
	settings = keep
	board = names
	player = who
	commit()
	changed.emit()

func to_dict() -> Dictionary:
	return {"v": 2, "treats": treats, "stars": stars, "fails": fails, "training": training, "helpers": helpers, "toys": toys, "toy": toy,
		"mods": mods, "owned": owned, "wear": wear, "dex": dex, "met": met, "new_mice": new_mice, "tips": tips, "fat": fat, "pets": pets,
		"feast_best": feast_best, "feast_runs": feast_runs, "scores": scores, "board": board, "player": player, "totals": totals, "settings": settings, "seen_at": seen_at}

static func _num(v: Variant, fallback: float, lo := 0.0, hi := 1.0e15) -> float:
	if (v is float or v is int) and is_finite(float(v)):
		return clampf(float(v), lo, hi)
	return fallback

static func _dict(v: Variant) -> Dictionary:
	return v if v is Dictionary else {}

static func _list(v: Variant) -> Array:
	return v if v is Array else []

## Rebuilds progress from anything: older versions, edited or damaged files.
## Whatever makes no sense is dropped, whatever is missing gets a default.
func from_dict(raw: Dictionary) -> void:
	reset()
	if int(_num(raw.get("v"), 1.0)) < 2:
		raw = _more_levels(raw)
	treats = _num(raw.get("treats"), 0.0)
	for i in D.LEVEL_COUNT:
		var n := int(_num(_dict(raw.get("stars")).get(str(i), _dict(raw.get("stars")).get(i)), 0.0, 0.0, 3.0))
		if n > 0:
			stars[i] = n
		var f := int(_num(_dict(raw.get("fails")).get(str(i), _dict(raw.get("fails")).get(i)), 0.0, 0.0, 9.0))
		if f > 0:
			fails[i] = f
	for id: String in D.TRAINING:
		var n := int(_num(_dict(raw.get("training")).get(id), 0.0, 0.0, D.TRAINING[id].max))
		if n > 0:
			training[id] = n
	for id: String in D.HELPERS:
		var n := int(_num(_dict(raw.get("helpers")).get(id), 0.0, 0.0, D.HELPERS[id].max))
		if n > 0:
			helpers[id] = n
	for id: String in D.TOYS:
		var n := int(_num(_dict(raw.get("toys")).get(id), 0.0, 0.0, D.TOY_MAX))
		if n > 0:
			toys[id] = n
	if raw.get("toy") is String and toys.has(raw.toy):
		toy = raw.toy
	for id: String in D.MODIFIERS:
		if _list(raw.get("mods")).has(id):
			mods.append(id)
	for slot: String in D.WARDROBE:
		var have := _list(_dict(raw.get("owned")).get(slot))
		for id: String in D.WARDROBE[slot].items:
			if have.has(id) and not owned[slot].has(id):
				owned[slot].append(id)
		var on: Variant = _dict(raw.get("wear")).get(slot)
		if on is String and owned[slot].has(on):
			wear[slot] = on
	for id: String in D.DEX:
		var n := int(_num(_dict(raw.get("dex")).get(id), 0.0))
		if n > 0:
			dex[id] = n
		if n > 0 or _dict(raw.get("met")).has(id):
			met[id] = 1
		if met.has(id) and _list(raw.get("new_mice")).has(id):
			new_mice.append(id)
	for k: Variant in _dict(raw.get("tips")):
		if k is String and k.length() <= 16 and tips.size() < 120:
			tips[k] = 1
	fat = _num(raw.get("fat"), 0.12, 0.0, 2.4)
	pets = int(_num(raw.get("pets"), 0.0, 0.0, 999.0))
	feast_best = int(_num(raw.get("feast_best"), 0.0))
	feast_runs = int(_num(raw.get("feast_runs"), 0.0))
	for i in D.LEVEL_COUNT:
		var n := int(_num(_dict(raw.get("scores")).get(str(i), _dict(raw.get("scores")).get(i)), 0.0, 0.0, 1.0e9))
		if n > 0 and stars.has(i):
			scores[i] = n
	for row: Variant in _list(raw.get("board")):
		var r := _dict(row)
		var who: String = Board.clean(r.n) if r.get("n") is String else ""
		var n := int(_num(r.get("s"), 0.0, 0.0, 1.0e9))
		if who == "" or n < 1 or board.size() >= Board.KEEP or board.any(func(b: Dictionary) -> bool: return Board.same(b.n, who)):
			continue
		var fur: Variant = r.get("f")
		board.append({"n": who, "s": n, "w": int(_num(r.get("w"), 0.0, 0.0, 9999.0)), "c": int(_num(r.get("c"), 0.0, 0.0, 99999.0)), "x": int(_num(r.get("x"), 1.0, 1.0, 99.0)),
			"f": fur if fur is String and D.WARDROBE.fur.items.has(fur) else "marmalade"})
	if raw.get("player") is String:
		player = Board.clean(raw.player)
	for k: String in totals:
		totals[k] = _num(_dict(raw.get("totals")).get(k), totals[k])
	for k: String in settings:
		if _dict(raw.get("settings")).get(k) is bool:
			settings[k] = raw.settings[k]
	seen_at = minf(Time.get_unix_time_from_system(), _num(raw.get("seen_at"), Time.get_unix_time_from_system()))

## Up to version 0.3 a world had five levels, now it has eight. What somebody
## has finished moves along to where that level is now.
const MOVED := [[0, 1, 2, 4, 7], [0, 1, 3, 5, 7], [0, 2, 3, 5, 7], [0, 1, 3, 4, 7], [0, 1, 3, 5, 7]]

func _more_levels(raw: Dictionary) -> Dictionary:
	raw = raw.duplicate()
	for part: String in ["stars", "fails", "scores"]:
		var old := _dict(raw.get(part))
		var new := {}
		for i in 25:
			var v: Variant = old.get(str(i), old.get(i))
			if v != null:
				@warning_ignore("integer_division")
				new[str((i / 5) * D.PER + MOVED[i / 5][i % 5])] = v
		raw[part] = new
	if not _dict(raw.get("stars")).is_empty():
		# the cat mentions it on the title screen, until the map has been open
		var tips_ := _dict(raw.get("tips")).duplicate()
		tips_["more"] = 1
		raw["tips"] = tips_
	return raw

func load_file() -> void:
	for p: String in [path, copy]:
		if not FileAccess.file_exists(p):
			continue
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(p)) == OK and parser.data is Dictionary:
			from_dict(parser.data)
			return
	reset()

## Call after anything worth keeping.
func commit() -> void:
	seen_at = Time.get_unix_time_from_system()
	var text := JSON.stringify(to_dict())
	# write next to the old file first, so a dead battery can't ruin both
	var temp := path + ".new"
	if not _store(temp, text):
		return
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(path, copy)
	if DirAccess.rename_absolute(temp, path) != OK:
		_store(path, text)

func _store(p: String, text: String) -> bool:
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f == null:
		return false
	var ok := f.store_string(text)
	f.close()
	return ok

func earn(n: float) -> void:
	if is_finite(n) and n > 0.0:
		treats += n
		changed.emit()

func spend(n: int) -> bool:
	if floorf(treats) < n:
		return false
	treats = maxf(0.0, treats - n)
	changed.emit()
	return true

func stars_of(i: int) -> int:
	return stars.get(i, 0)

func cleared_count() -> int:
	return stars.size()

## The highest level with a star, -1 if there is none yet.
func furthest() -> int:
	var top := -1
	for i: int in stars:
		top = maxi(top, i)
	return top

func is_open(i: int) -> bool:
	return i <= furthest() + 1

func beaten(world: int) -> bool:
	return stars_of(D.boss_of(world)) > 0

func next_level() -> int:
	for i in D.LEVEL_COUNT:
		if stars_of(i) == 0:
			return i
	return D.LEVEL_COUNT - 1

func all_done() -> bool:
	return stars.size() >= D.LEVEL_COUNT

## The endless mode opens early: after three levels you know every button.
func feast_open() -> bool:
	return stars_of(FEAST_AFTER) > 0

func total_stars() -> int:
	var n := 0
	for i: int in stars:
		n += stars[i]
	return n

func buzz(ms: int) -> void:
	if settings.buzz:
		Input.vibrate_handheld(ms)

## What helpers earned while the game was closed. Adds it and returns it.
func collect_away() -> Dictionary:
	var away := maxf(0.0, Time.get_unix_time_from_system() - seen_at)
	var rate := D.idle_per_minute(helpers)
	seen_at = Time.get_unix_time_from_system()
	if rate <= 0.0 or away < 60.0:
		return {}
	var got := floorf(rate * minf(away, D.AWAY_CAP) / 60.0)
	if got < 1.0:
		return {}
	earn(got)
	return {"got": got, "time": away}
