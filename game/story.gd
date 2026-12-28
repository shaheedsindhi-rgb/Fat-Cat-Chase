extends RefCounted
## The story: who stole the Golden Cheese, and how the cat gets it back.
## A part is a list of pages, a page is a list of panels, and a panel is
## [picture, who is talking, what they say]. Nobody talking = the storyteller.
## "l1" and so on are the bits between the levels; which level they go before is
## in data.gd. Most worlds start without one: the boss before it has just told
## where to go.
## Change the words here; the pictures are in story_art.gd and story_bits.gd.
## \n starts a new line.

const NAMES := {"start": "The Golden Cheese", "boss0": "Piece 1 of 5", "boss1": "Piece 2 of 5", "boss2": "Piece 3 of 5", "boss3": "Piece 4 of 5", "boss4": "Piece 5 of 5"}
const D = preload("res://game/data.gd")
const PARTS := {
	"start": [
		[["nap", "", "Every cat has one job."],
		["heist", "", "This one slept right through it."],
		["gone", "owner", "My Golden Cheese!\nIt's gone!"]],
		[["gang", "", "The rats cut it in five.\nOne piece for each boss."],
		["go", "owner", "Get it back! And catch\nevery rat you see. I'll make\nit worth your while."]]],
	"boss0": [
		[["won0", "", "One piece back. Four to go."],
		["next1", "", "The second one went out\nthrough the cat flap."]]],
	"boss1": [
		[["won1", "", "Two pieces. And a second dinner."],
		["next2", "", "Shadow Squeak took the\nthird one up to the roofs."]]],
	"boss2": [
		[["won2", "", "Three! The cat is getting\ngood at this. And heavy."],
		["next3", "", "The fourth is down in\nthe sewer, with the king."]]],
	"boss3": [
		[["won3", "", "Four! Only one left."],
		["next4", "", "And it just left the planet."]]],
	"boss4": [
		[["won4", "", "Five out of five."],
		["home", "owner", "The Golden Cheese!\nNobody touches it\nuntil Sunday."],
		["stare", "", "That night, the cat had one job."]],
		[["end", "owner", "Well. At least the rats\ndidn't get it."]]],
	# the kitchen
	"l1": [[["l1", "", "First, every pot in the kitchen\nended up on the floor."]]],
	"l2": [[["l2", "", "Then the mice found\nthe mousetraps."]]],
	"l3": [[["l3", "", "One of them had been\neating the evidence."]]],
	"l4": [[["l4", "", "At the end of the kitchen:\nBig Cheddar and piece one."]]],
	"n3": [[["n3", "", "There is one rule about shelves.\nNothing stays on them."]]],
	"n5": [[["n5", "", "The toaster has one setting:\nup."]]],
	# the garden
	"l6": [[["l6", "", "By morning, the lawn had hills.\nOne of them was giggling."]]],
	"l7": [[["l7", "", "The clever ones left by balloon."]]],
	"l8": [[["l8", "", "Now they were throwing cheese.\nNot even the good cheese."]]],
	"l9": [[["l9", "", "The Baroness digs her own tunnels.\nIn a dress. With pearls."]]],
	"n10": [[["n10", "", "The mice took the high road.\nThey sang about it, too."]]],
	"n12": [[["n12", "", "The ducks had seen a lot.\nBut never this."]]],
	"n14": [[["n14", "", "Word got around.\nThey all ran at once."]]],
	# the roofs
	"l11": [[["l11", "", "So that's where\nall the soup went."]]],
	"l12": [[["l12", "", "At full moon, one of them\nturns to gold."]]],
	"l13": [[["l13", "", "They hid in the laundry.\nOne sock had two feet."]]],
	"l14": [[["l14", "", "There was one shadow on the\nchimney. Then there were three."]]],
	"n17": [[["n17", "", "Cats land on their feet.\nThere has to be a floor, though."]]],
	"n20": [[["n20", "", "The mice took the stairs.\nThe cat took the awning."]]],
	# the sewer
	"l16": [[["l16", "", "It smells down here.\nThe cat blames the rats.\nThe rats blame the cat."]]],
	"l17": [[["l17", "", "Every pipe leads to the king.\nMost of them leak."]]],
	"l18": [[["l18", "", "Cats hate water. This one\nhates losing cheese more."]]],
	"l19": [[["l19", "guard", "His Majesty will\nsee you now."]]],
	"n26": [[["n26", "", "Somebody was singing in the pipes.\nNobody was in the pipes."]]],
	"n29": [[["n29", "", "They found the green slime.\nThen they had seconds."]]],
	# the moon
	"l20": [[["l20", "", "Luckily, a cat in a box\ncan go anywhere."]]],
	"l21": [[["l21", "", "The moon really is cheese.\nThe rats have checked."]]],
	"l22": [[["l22", "", "Up here, nobody\ncan hear you meow."]]],
	"l23": [[["l23", "", "The rats sat down for one\nlast dinner. So did the cat."]]],
	"n34": [[["n34", "", "On the moon, you don't look for lunch.\nLunch floats past."]]],
	"n36": [[["n36", "", "It rains on the moon, too.\nJust not water."]]],
	"l24": [[["l24", "", "They gave the last piece to\na giant robot. Of course."]]],
}

## Sounds and music that go with a picture.
const SOUNDS := {"heist": "roll", "gone": "lost", "gang": "summon", "go": "go", "won0": "won", "won1": "won", "won2": "won", "won3": "won", "won4": "won",
	"next1": "rise", "next2": "vanish", "next3": "boss", "next4": "rocket", "home": "star3", "stare": "drop", "end": "grump",
	"l1": "smash", "l2": "snaptrap", "l3": "bite", "l4": "boss", "l6": "rise", "l7": "hover", "l8": "splat", "l9": "boss",
	"l11": "bonk", "l12": "star3", "l13": "puff", "l14": "vanish", "l16": "goo", "l17": "drop", "l18": "land", "l19": "boss",
	"n3": "crash", "n5": "spring", "n10": "hop", "n12": "splash", "n14": "sprint", "n17": "trip", "n20": "spring", "n26": "fade", "n29": "gulp", "n34": "bubble", "n36": "bonk",
	"l20": "rocket", "l21": "bite", "l22": "meow", "l23": "snack", "l24": "boss"}
const MUSIC := {"nap": "home", "heist": "sewer", "gone": "home", "gang": "sewer", "go": "home", "next3": "sewer", "home": "home", "stare": "sewer", "end": "home"}

## What the cat has in mind on the title screen, by world.
const GOALS := ["Big Cheddar has a piece of the Golden Cheese.", "The next piece is somewhere in the garden.",
	"Shadow Squeak is up on the roofs with a piece.", "The Rat King keeps his piece in the sewer.", "The last piece is on the moon."]


## The parts you have earned so far, for reading them again. "w0" stands for
## everything between the levels of the first world.
static func so_far(bosses: int) -> Array:
	var out := ["start"]
	for w in D.WORLDS.size():
		if not pages("w%d" % w).is_empty():
			out.append("w%d" % w)
		if w < bosses:
			out.append("boss%d" % w)
	return out

static func pages(id: String) -> Array:
	if not id.begins_with("w"):
		return PARTS[id]
	var bits: Array = []
	var w := int(id.substr(1))
	for n in D.PER:
		var tale: String = D.WORLDS[w].levels[n].get("tale", "")
		if PARTS.has(tale) and (seen(tale) or Save.stars_of(w * D.PER + n) > 0):
			bits.append(PARTS[tale][0][0])
	# two or three to a page
	var out: Array = []
	while not bits.is_empty():
		var n := 3 if bits.size() in [3, 5, 6, 7] else mini(2, bits.size())
		out.append(bits.slice(0, n))
		bits = bits.slice(n)
	return out

static func title(id: String) -> String:
	if NAMES.has(id):
		return NAMES[id]
	return D.WORLDS[world_of(id)].name

## The world of a bit between two levels, -1 for the other parts.
static func world_of(id: String) -> int:
	if id[0] in ["l", "n"]:
		for w in D.WORLDS.size():
			for level: Dictionary in D.WORLDS[w].levels:
				if level.get("tale", "") == id:
					return w
		return 0
	return int(id.substr(1)) if id.length() == 2 and id.begins_with("w") else -1

## What there is to tell before this level: nothing the second time.
static func before(level: int) -> Array:
	var out: Array = []
	if not seen("start"):
		out.append("start")
	var bit: String = D.level(level).tale if level >= 0 else ""
	if PARTS.has(bit) and not seen(bit) and Save.stars_of(level) == 0:
		out.append(bit)
	return out

static func seen(id: String) -> bool:
	return Save.tips.has("st_" + id)

static func mark(id: String) -> void:
	Save.tips["st_" + id] = 1
