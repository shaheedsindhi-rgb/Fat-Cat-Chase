extends RefCounted
## The story: who stole the Golden Cheese, and how the cat gets it back.
## A part is a list of pages, a page is a list of panels, and a panel is
## [picture, who is talking, what they say]. Nobody talking = the storyteller.
## Change the words here; the pictures are in story_art.gd. \n starts a new line.

const NAMES := {"start": "The Golden Cheese", "boss0": "Piece 1 of 5", "boss1": "Piece 2 of 5", "boss2": "Piece 3 of 5", "boss3": "Piece 4 of 5", "boss4": "Piece 5 of 5"}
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
}

## Sounds and music that go with a picture.
const SOUNDS := {"heist": "roll", "gone": "lost", "gang": "summon", "go": "go", "won0": "won", "won1": "won", "won2": "won", "won3": "won", "won4": "won",
	"next1": "rise", "next2": "vanish", "next3": "boss", "next4": "rocket", "home": "star3", "stare": "drop", "end": "grump"}
const MUSIC := {"nap": "home", "heist": "sewer", "gone": "home", "gang": "sewer", "go": "home", "next3": "sewer", "home": "home", "stare": "sewer", "end": "home"}

## What the cat has in mind on the title screen, by world.
const GOALS := ["Big Cheddar has a piece of the Golden Cheese.", "The next piece is somewhere in the garden.",
	"Shadow Squeak is up on the roofs with a piece.", "The Rat King keeps his piece in the sewer.", "The last piece is on the moon."]


## The parts you have earned so far, for reading them again.
static func so_far(bosses: int) -> Array:
	var out := ["start"]
	for w in bosses:
		out.append("boss%d" % w)
	return out

static func seen(id: String) -> bool:
	return Save.tips.has("st_" + id)

static func mark(id: String) -> void:
	Save.tips["st_" + id] = 1
