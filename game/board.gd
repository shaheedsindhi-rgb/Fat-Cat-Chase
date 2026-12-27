extends RefCounted
## The leaderboard of Midnight feast, the endless mode.
##
## This is the trial version: it lives on this phone, in the save file, and
## everybody who plays on this phone is on it. Once there is a server, only
## `rows` and `add` have to talk to it. The screens don't care where the
## names come from.

const D = preload("res://game/data.gd")
const NAME_MAX := 12
const KEEP := 40              ## more names than this and the lowest ones go

## The game's own characters, so that there is always somebody to beat. They
## are marked as such on the board: nobody should take them for real players.
const RIVALS := [
	{"name": "Shadrack", "icon": "face_fox", "score": 180000, "line": "He runs the place."},
	{"name": "Mecha Mouse", "icon": "face_mecha", "score": 100000, "line": "Runs on batteries."},
	{"name": "The Rat King", "icon": "face_king", "score": 55000, "line": "Expects a bow."},
	{"name": "Shadow Squeak", "icon": "face_shadow", "score": 28000, "line": "Was never here."},
	{"name": "Baroness Burrow", "icon": "face_baroness", "score": 13000, "line": "Dug her way up."},
	{"name": "Big Cheddar", "icon": "face_cheddar", "score": 6000, "line": "Stopped for a snack."},
	{"name": "Squeak", "icon": "face_squeak", "score": 2000, "line": "Doing his best."},
]


## A name as it goes on the board: one line, no odd spaces, not too long.
static func clean(text: String) -> String:
	var out := ""
	for ch in text:
		var code := ch.unicode_at(0)
		if code < 32 or (code >= 127 and code < 160) or (code >= 0x200B and code <= 0x200F and code != 0x200D) or (code >= 0x2028 and code <= 0x202E) or code == 0xFEFF:
			ch = " "
		if ch != " " or (out != "" and not out.ends_with(" ")):
			out += ch
	return out.substr(0, NAME_MAX).strip_edges()

static func same(a: String, b: String) -> bool:
	return a.to_lower() == b.to_lower()

static func _find(name: String) -> int:
	for i in Save.board.size():
		if same(Save.board[i].n, name):
			return i
	return -1

static func best_of(name: String) -> int:
	var i := _find(name)
	return int(Save.board[i].s) if i >= 0 else 0

## Everybody, best first. Whoever got there first stays ahead of a tie.
static func rows() -> Array:
	var out: Array = []
	for r: Dictionary in RIVALS:
		out.append({"name": r.name, "score": r.score, "rival": true, "icon": r.icon, "line": r.line, "me": false})
	for p: Dictionary in Save.board:
		out.append({"name": p.n, "score": int(p.s), "rival": false, "fur": p.f, "waves": int(p.w), "caught": int(p.c), "combo": int(p.x), "me": same(p.n, Save.player)})
	for i in out.size():
		out[i].order = i
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.score > b.score if a.score != b.score else a.order < b.order)
	for i in out.size():
		out[i].rank = i + 1
	return out

## The place a score would take, for this player.
static func place(score: int, name := "") -> int:
	var n := 1
	for r: Dictionary in RIVALS:
		if r.score >= score:
			n += 1
	for p: Dictionary in Save.board:
		if p.s >= score and not same(p.n, name):
			n += 1
	return n

## Puts a chase on the board under this name. Returns what it replaced, so
## it can be taken back when the name turns out to be wrong.
static func add(name: String, run: Dictionary) -> Dictionary:
	name = clean(name)
	var i := _find(name)
	var old: Dictionary = Save.board[i].duplicate() if i >= 0 else {}
	var better: bool = i < 0 or run.score > int(Save.board[i].s)
	if name != "" and run.score > 0 and better:
		var row := {"n": name, "s": int(run.score), "w": int(run.waves), "c": int(run.caught), "x": int(run.combo), "f": String(Save.wear.fur)}
		if i >= 0:
			Save.board.remove_at(i)
		Save.board.append(row)
		_trim()
	return {"name": name, "old": old, "better": better, "run": run}

static func take_back(entry: Dictionary) -> void:
	if not entry.better:
		return
	var i := _find(entry.name)
	if i >= 0:
		Save.board.remove_at(i)
	if not entry.old.is_empty():
		Save.board.append(entry.old)

static func _trim() -> void:
	while Save.board.size() > KEEP:
		var low := 0
		for i in Save.board.size():
			if Save.board[i].s < Save.board[low].s:
				low = i
		Save.board.remove_at(low)

## Names that played here before, the latest first.
static func names() -> Array:
	var out: Array = []
	for i in range(Save.board.size() - 1, -1, -1):
		out.append(Save.board[i].n)
	return out
