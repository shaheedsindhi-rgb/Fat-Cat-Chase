extends RefCounted
## Everything you would want to tweak: mice, bosses, toys, levels,
## modifiers, snacks, upgrades, helpers and the wardrobe.

const INK := Color("2a1a3e")

## hp = bites needed, spd = share of the level's speed, val = treats,
## fat = how much it fattens the cat, extra = seconds added before it
## reaches its hole.
const MICE := {
	"squeak": {"name": "Squeak", "hp": 1, "spd": 1.0, "val": 4.0, "fat": 0.085, "extra": 0.0,
		"act": "Runs, and now and then trips over its own tail.", "tip": "Just tap."},
	"dash": {"name": "Dash", "hp": 1, "spd": 0.98, "val": 6.0, "fat": 0.07, "extra": 1.5,
		"act": "Sprints in bursts, then stops to catch its breath.", "tip": "Pour on the taps while it pants."},
	"snap": {"name": "Snapper", "hp": 1, "spd": 0.98, "val": 7.0, "fat": 0.09, "extra": 1.5,
		"act": "Drops mousetraps behind it.", "tip": "Jump the traps."},
	"chunk": {"name": "Chunk", "hp": 2, "spd": 0.82, "val": 11.0, "fat": 0.2, "extra": 3.0,
		"act": "Slow, heavy, and stomps hard enough to trip you.", "tip": "Jump the shockwave. It takes two bites."},
	"boing": {"name": "Boing", "hp": 1, "spd": 1.0, "val": 8.0, "fat": 0.09, "extra": 2.5,
		"act": "Bounces over your paws.", "tip": "Bite as it lands, or jump and catch it in the air."},
	"dig": {"name": "Digger", "hp": 1, "spd": 0.96, "val": 9.0, "fat": 0.1, "extra": 3.0,
		"act": "Tunnels underground, where you can't bite.", "tip": "Be right behind it when it comes up. A heavy cat landing nearby shakes it out."},
	"float": {"name": "Floaty", "hp": 1, "spd": 0.94, "val": 9.0, "fat": 0.08, "extra": 3.0,
		"act": "Drifts overhead on a balloon.", "tip": "Jump for it, or pop the balloon with a toy."},
	"sling": {"name": "Slinger", "hp": 1, "spd": 0.98, "val": 9.0, "fat": 0.09, "extra": 2.5,
		"act": "Turns round and throws cheese at you.", "tip": "Jump the cheese. If it lands on you, you slow down."},
	"ninja": {"name": "Smoky", "hp": 1, "spd": 1.0, "val": 11.0, "fat": 0.08, "extra": 5.0,
		"act": "Vanishes in a puff of smoke when you get close. Twice.", "tip": "Keep your speed up and close the gap again."},
	"tin": {"name": "Tinhead", "hp": 3, "spd": 0.92, "val": 14.0, "fat": 0.11, "extra": 7.0,
		"act": "Wears a soup can and smashes through obstacles.", "tip": "Three bites. Most toys knock the tin off faster."},
	"boo": {"name": "Boo", "hp": 1, "spd": 0.98, "val": 12.0, "fat": 0.05, "extra": 4.0,
		"act": "Fades out, and your teeth go straight through it.", "tip": "Bite while it's solid."},
	"gold": {"name": "Goldie", "hp": 1, "spd": 1.12, "val": 45.0, "fat": 0.1, "extra": 0.0,
		"act": "Rare, quick and leaking treats.", "tip": "Drop everything and tap."},
	"decoy": {"name": "Decoy", "hp": 1, "spd": 1.0, "val": 0.0, "fat": 0.0, "extra": 99.0, "act": "", "tip": ""},
	"cheddar": {"name": "Big Cheddar", "boss": true, "hp": 7, "spd": 1.0, "val": 40.0, "fat": 0.3, "extra": 60.0, "scale": 2.05,
		"act": "Rolls whole cheeses at you, then has to catch his breath.", "tip": "Jump the cheese. Bite while he pants."},
	"baroness": {"name": "Baroness Burrow", "boss": true, "hp": 10, "spd": 1.0, "val": 48.0, "fat": 0.3, "extra": 78.0, "scale": 1.95,
		"act": "Digs, throws dirt, then comes up dizzy.", "tip": "Dodge the dirt, then bite while she sees stars."},
	"shadow": {"name": "Shadow Squeak", "boss": true, "hp": 10, "spd": 1.0, "val": 56.0, "fat": 0.25, "extra": 92.0, "scale": 1.7,
		"act": "Throws stars high and low, and hides among copies.", "tip": "Jump the low stars, stay down for the high ones. The real one wears the red scarf."},
	"king": {"name": "The Rat King", "boss": true, "hp": 11, "spd": 1.0, "val": 64.0, "fat": 0.35, "extra": 104.0, "scale": 2.2,
		"act": "Sends his guards at you and stamps his feet.", "tip": "Land on the guards, jump the shockwaves, bite when he stops to shout."},
	"mecha": {"name": "Mecha Mouse", "boss": true, "hp": 16, "spd": 1.0, "val": 80.0, "fat": 0.4, "extra": 130.0, "scale": 2.1,
		"act": "Rockets, a laser and a jetpack.", "tip": "Jump the laser. When it hovers, jump and bite."},
}
const DEX := ["squeak", "dash", "snap", "chunk", "boing", "dig", "float", "sling", "ninja", "tin", "boo", "gold",
	"cheddar", "baroness", "shadow", "king", "mecha"]

## Traits a mouse can carry in later levels and in Midnight feast.
const TRAITS := {
	"swift": {"name": "Swift", "spd": 1.14, "val": 1.6},
	"tough": {"name": "Tough", "hp": 1, "val": 1.7},
	"rich": {"name": "Rich", "val": 3.0},
	"tiny": {"name": "Tiny", "scale": 0.68, "spd": 1.04, "val": 1.5},
}

## goal: the points for the second and third star, from what test players of
## all kinds score (tests/bots.gd, scores).
## waves: mice separated by | come one after another, mice separated by a
## comma come together. "dash+swift" is a Dash with the Swift trait.
## shelf, bounce, gap: how often there is a shelf to climb, something that
## throws you up, or no floor at all. tale: the bit of story that goes before.
const WORLDS := [
	{"id": "kitchen", "name": "Crumb Kitchen", "mult": 1.0, "grav": 1.0, "props": ["pot", "carton", "banana"], "high": "pan", "loot": "pothelm", "gap": "", "knocks": ["cup", "vase", "jar"], "levels": [
		{"name": "First crumbs", "goal": [1400, 2000], "waves": "squeak|squeak|squeak|squeak|squeak", "obs": 0.0},
		{"name": "Mind the pots", "mood": "morning", "goal": [3700, 4600], "waves": "squeak|dash|squeak|dash|squeak|dash", "obs": 0.55, "tale": "l1"},
		{"name": "Oh, snap", "mood": "gold", "goal": [4800, 6900], "waves": "squeak|snap|dash|snap|squeak|dash|snap", "obs": 0.42, "snack": 4, "tale": "l2"},
		{"name": "Top shelf", "goal": [11500, 14500], "waves": "squeak|dash|squeak,squeak|snap|dash|squeak,dash|squeak", "obs": 0.35, "snack": 4, "twist": "shelves", "shelf": 0.5, "tale": "n3"},
		{"name": "Second helping", "goal": [13000, 21500], "waves": "dash|chunk|snap|squeak,squeak|chunk|dash|snap,squeak", "obs": 0.5, "snack": 4, "twist": "spill", "tale": "l3", "more": 3.2},
		{"name": "Pop goes the toaster", "mood": "morning", "goal": [8500, 11000], "waves": "dash|squeak,squeak|snap|chunk|dash,squeak|snap|chunk", "obs": 0.45, "snack": 4, "twist": "toast", "bounce": 0.36, "shelf": 0.12, "tale": "n5"},
		{"name": "Midnight snack", "mood": "night", "goal": [40000, 52000], "waves": "gold|gold|gold,gold|gold|gold,gold|gold,gold", "obs": 0.3, "twist": "rush", "shelf": 0.34, "bounce": 0.16},
		{"name": "Big Cheddar", "mood": "dusk", "goal": [5500, 6900], "waves": "squeak|snap|dash|chunk|cheddar", "obs": 0.5, "snack": 4, "boss": true, "tale": "l4"}]},
	{"id": "garden", "name": "Wild Garden", "mult": 1.7, "grav": 1.0, "props": ["flowerpot", "gnome", "can"], "high": "hive", "loot": "goggles", "gap": "pond", "knocks": ["plant", "birdhouse", "jug"], "levels": [
		{"name": "Spring heels", "mood": "morning", "goal": [10000, 14500], "waves": "squeak|boing|dash|boing|snap|squeak,boing|chunk|boing", "obs": 0.75, "snack": 4, "twist": "springs"},
		{"name": "Molehills", "goal": [13000, 16000], "waves": "dig|snap|dig|boing|dig,squeak|chunk|dash|dig", "obs": 0.75, "snack": 4, "tale": "l6"},
		{"name": "On the fence", "mood": "gold", "goal": [18000, 22500], "waves": "boing|squeak,dash|dig|boing,boing|snap|dash|boing|dig", "obs": 0.55, "snack": 4, "twist": "fence", "shelf": 0.42, "tale": "n10"},
		{"name": "Up, up and away", "goal": [10500, 15000], "waves": "float|squeak|float|dig|float,dash|snap|boing|float", "obs": 0.75, "snack": 4, "twist": "breeze", "tale": "l7", "more": 2.5},
		{"name": "Duck pond", "mood": "rain", "goal": [10500, 13000], "waves": "dash|boing|float|dig|squeak,boing|snap|dash,dash|float", "obs": 0.5, "snack": 4, "twist": "pond", "gap": 0.42, "tale": "n12"},
		{"name": "Food fight", "goal": [11500, 14500], "waves": "sling|boing|sling|float|chunk|sling,dig|dash|sling", "obs": 0.8, "snack": 4, "bounce": 0.1, "tale": "l8"},
		{"name": "Stampede", "mood": "gold", "goal": [15000, 19000], "waves": "squeak,squeak,squeak|dash,dash|squeak,squeak,boing|dig,dig|squeak,dash,squeak,dash|boing,boing,boing", "obs": 0.34, "snack": 3, "twist": "stampede", "tale": "n14", "more": 1.5},
		{"name": "Baroness Burrow", "mood": "dusk", "goal": [6900, 11000], "waves": "boing|sling|float|dig|baroness", "obs": 0.7, "snack": 4, "boss": true, "tale": "l9"}]},
	{"id": "roofs", "name": "Moonlit Roofs", "mult": 2.8, "grav": 1.0, "props": ["chimney", "vent", "crate"], "high": "bat", "loot": "headband", "gap": "drop", "knocks": ["bottle", "cactus", "radio"], "levels": [
		{"name": "Smoke signals", "goal": [19000, 24000], "waves": "ninja|dash|ninja|boing|snap|ninja,squeak|float|sling|ninja", "obs": 0.55, "snack": 5, "more": 3.0},
		{"name": "Mind the gap", "mood": "late", "goal": [13500, 17000], "waves": "dash|ninja|boing|float|dash+swift|snap|ninja,squeak|sling|boing", "obs": 0.5, "snack": 5, "twist": "gaps", "gap": 0.44, "tale": "n17"},
		{"name": "Tin hats", "mood": "snow", "goal": [18500, 23000], "waves": "tin|ninja|float|tin|dash,dash|sling|tin+swift|chunk|ninja,snap", "obs": 0.9, "snack": 4, "tale": "l11"},
		{"name": "Full moon", "goal": [20500, 26500], "waves": "dash+swift|float|ninja|gold|sling|boing,boing|tin|dig|snap+swift", "obs": 0.85, "snack": 5, "twist": "moon", "tale": "l12"},
		{"name": "Fire escape", "mood": "sunset", "goal": [25000, 36000], "waves": "ninja|boing,boing|tin|dash+swift|sling|ninja|gold|float|dash,dash", "obs": 0.5, "snack": 5, "twist": "escape", "shelf": 0.32, "bounce": 0.2, "tale": "n20"},
		{"name": "Laundry day", "mood": "dawn", "goal": [28500, 36000], "waves": "snap,ninja|tin|float+rich|sling|ninja|dig|chunk+swift|gold|boing,sling|tin", "obs": 0.58, "snack": 5, "twist": "laundry", "tale": "l13", "more": 2.0},
		{"name": "Moonlight picnic", "mood": "late", "goal": [62000, 78000], "waves": "gold,gold|gold|gold,gold|gold|gold,gold,gold|gold,gold", "obs": 0.35, "twist": "rush", "shelf": 0.3, "bounce": 0.18, "gap": 0.1},
		{"name": "Shadow Squeak", "mood": "storm", "goal": [7800, 9500], "waves": "ninja|tin|sling|boing+swift|shadow", "obs": 0.6, "snack": 4, "boss": true, "tale": "l14"}]},
	{"id": "sewer", "name": "Slime Sewers", "mult": 4.4, "grav": 1.0, "props": ["barrel", "pipe", "slime"], "high": "tyre", "loot": "crown", "gap": "slime", "knocks": ["duckling", "boot", "flask"], "levels": [
		{"name": "Boo!", "goal": [17000, 23000], "waves": "boo|dash|boo|snap|boo,squeak|sling|boo|tin|boo+swift", "obs": 0.95, "snack": 5, "twist": "dark"},
		{"name": "Slime time", "goal": [23500, 29000], "waves": "sling|dig|boo|tin|float,snap|ninja|boo,boing|chunk|dash+swift|sling,dash", "obs": 0.76, "snack": 5, "twist": "slime", "tale": "l16", "more": 2.5},
		{"name": "Pipe dreams", "mood": "blue", "goal": [31000, 39000], "waves": "boo|dash,dash|sling|boing+swift|ninja|tin|squeak,squeak,squeak|boo|sling", "obs": 0.6, "snack": 5, "twist": "pipes", "shelf": 0.36, "bounce": 0.14, "gap": 0.08, "tale": "n26"},
		{"name": "Bad plumbing", "mood": "drip", "goal": [22000, 27500], "waves": "snap+swift|boo|dash,dash|tin+rich|boing|sling|gold|boo|ninja|dig+tough", "obs": 0.85, "snack": 5, "gap": 0.16, "tale": "l17", "more": 1.0},
		{"name": "The deep end", "mood": "blue", "goal": [27000, 34000], "waves": "chunk+tough|ninja+swift|boo|float,sling|tin|dig+rich|boo+swift|snap,dash|boing+tiny|tin", "obs": 0.64, "snack": 5, "twist": "deep", "tale": "l18", "more": 2.0},
		{"name": "Growth spurt", "mood": "purple", "goal": [20000, 25000], "waves": "dash|chunk|boing|snap|boo|tin|sling|chunk,dash", "obs": 0.7, "snack": 4, "twist": "giants", "tale": "n29"},
		{"name": "Lost and found", "mood": "gold", "goal": [97000, 121000], "waves": "gold,gold|gold,gold|gold|gold,gold,gold|gold,gold|gold,gold,gold", "obs": 0.4, "twist": "rush", "shelf": 0.32, "bounce": 0.16, "gap": 0.1},
		{"name": "The Rat King", "mood": "red", "goal": [8500, 12000], "waves": "boo|tin|sling|snap+swift|king", "obs": 0.5, "snack": 4, "boss": true, "tale": "l19"}]},
	{"id": "moon", "name": "Cheese Moon", "mult": 6.8, "grav": 0.62, "props": ["cheeserock", "crater", "dish"], "high": "ufo", "loot": "spacehelm", "gap": "crack", "knocks": ["sprout", "rover", "lamp"], "levels": [
		{"name": "One small step", "goal": [17000, 26000], "waves": "boing|float|dash+swift|boing,boing|dig|ninja|boing+rich|chunk|float,snap", "obs": 0.75, "snack": 5, "tale": "l20", "more": 2.5},
		{"name": "Crater hop", "mood": "blue", "goal": [17000, 22500], "waves": "tin|boo|float+swift|sling|chunk+tough|ninja|gold|dig|boo,dash|tin+rich", "obs": 0.68, "snack": 5, "twist": "craters", "tale": "l21", "more": 2.0, "roller": 0.2},
		{"name": "Cheese in the sky", "mood": "pink", "goal": [31000, 39000], "waves": "boing|float|dash+swift|ninja|gold|boing,boing|sling|boo|tin", "obs": 0.5, "snack": 5, "twist": "islands", "shelf": 0.42, "bounce": 0.16, "gap": 0.08, "tale": "n34"},
		{"name": "The dark side", "goal": [30000, 38000], "waves": "boo,boo|snap+swift|ninja+tough|tin|float,float|dash+tiny|sling+rich|boo|dig,sling|chunk+swift", "obs": 0.78, "snack": 5, "twist": "dark", "tale": "l22"},
		{"name": "Falling rocks", "mood": "red", "goal": [15000, 21500], "waves": "snap|boo|dash+swift|tin|ninja|float,float|dig|sling+rich|boing+swift", "obs": 0.12, "snack": 5, "twist": "rocks", "tale": "n36", "more": 4.0, "roller": 0.0},
		{"name": "Last supper", "mood": "aurora", "goal": [34000, 43000], "waves": "chunk,snap|boing+swift|tin+tough|ninja,boo|gold|dig+swift|sling,float|chunk+rich|dash+swift,squeak+tiny|tin", "obs": 0.5, "snack": 5, "twist": "spill", "tale": "l23", "more": 2.0, "roller": 0.2},
		{"name": "Lift-off", "mood": "pink", "goal": [97000, 130000], "waves": "gold,gold,gold|gold,gold|gold,gold,gold|gold|gold,gold,gold|gold,gold,gold", "obs": 0.4, "twist": "rush", "shelf": 0.34, "bounce": 0.24, "gap": 0.08},
		{"name": "Mecha Mouse", "mood": "red", "goal": [9000, 12500], "waves": "ninja|tin+swift|sling|boo|mecha", "obs": 0.6, "snack": 4, "boss": true, "tale": "l24"}]},
]
const PER := 8                 ## levels in a world, the last one with its boss
const LEVEL_COUNT := 40

## What makes one level different from its neighbours. Its card says so, and
## it is called out at the start. `mod` is the modifier that does the same.
const TWISTS := {
	"shelves": {"name": "Up on the shelves", "text": "Jump up there. Push everything off. You know you want to.", "icon": "shelf"},
	"spill": {"name": "Treats everywhere", "text": "Somebody dropped the whole biscuit tin.", "icon": "belly"},
	"toast": {"name": "Toasters", "text": "Run over one and up you go.", "icon": "toaster"},
	"rush": {"name": "Treat rush", "text": "Nothing can hurt you here. Grab all you can!", "icon": "rush"},
	"springs": {"name": "Double jump", "text": "Jump again while you are in the air.", "icon": "jump"},
	"fence": {"name": "Planks to climb", "text": "The clever mice take the high road.", "icon": "shelf"},
	"breeze": {"name": "Strong breeze", "text": "Everything floats, and so do you.", "icon": "floaty", "mod": "floaty"},
	"pond": {"name": "Mind the water", "text": "Cats don't swim. Jump over the ponds.", "icon": "gap"},
	"stampede": {"name": "Here they all come", "text": "They run in bunches. Quick, before they scatter!", "icon": "crowd"},
	"gaps": {"name": "From roof to roof", "text": "It's a long way down. Jump before the edge.", "icon": "gap"},
	"moon": {"name": "Wild night", "text": "Zoomies come twice as fast under a full moon.", "icon": "catnip"},
	"escape": {"name": "Balconies to climb", "text": "And awnings to bounce on.", "icon": "shelf"},
	"laundry": {"name": "Stay low", "text": "Somebody's shirts hang low over the roofs.", "icon": "clutter"},
	"dark": {"name": "Lights out", "text": "You only see what your torch sees.", "icon": "dark", "mod": "dark"},
	"slime": {"name": "Slime everywhere", "text": "It doesn't hurt. It does slow you down.", "icon": "sticky"},
	"pipes": {"name": "Pipes to climb", "text": "It's drier up there.", "icon": "shelf"},
	"deep": {"name": "Under water", "text": "Hold your breath. You float in here.", "icon": "floaty", "mod": "floaty"},
	"giants": {"name": "Giant mice", "text": "They have been drinking the slime. One more bite each.", "icon": "giant"},
	"craters": {"name": "Full of holes", "text": "Craters all over, and they are slippery.", "icon": "clutter"},
	"islands": {"name": "Floating cheese", "text": "Jump, and jump again in the air.", "icon": "shelf"},
	"rocks": {"name": "Heads up", "text": "Rocks fall from the sky. Watch the shadows on the ground.", "icon": "rock"},
}
## The owner's reward: the more rats you bring home, the better it gets.
const REWARDS := [
	{"id": "pat", "name": "A pat on the head", "line": "No rats? Then no treat. Good effort, though.", "mult": 0.0},
	{"id": "kibble", "name": "A bowl of kibble", "line": "A few less rats. Have some kibble.", "mult": 1.0},
	{"id": "tuna", "name": "A whole tin of tuna", "line": "Good hunting! That deserves the good tin.", "mult": 2.0},
	{"id": "feast", "name": "A feast and a belly rub", "line": "Every last one! Best cat in the house.", "mult": 3.0},
]

## Toys are the weapons. cd = seconds to recharge without tapping.
const TOYS := {
	"yarn": {"name": "Ball of yarn", "price": 0, "cd": 10.0, "base": 1.9, "power": "Tangles for", "text": "Rolls along the floor and tangles the first mouse it hits."},
	"fish": {"name": "Fishbone boomerang", "price": 160, "cd": 9.5, "base": 0.7, "power": "Dazes for", "text": "Counts as a bite going out, and another coming back. Pops balloons."},
	"hairball": {"name": "Hairball", "price": 380, "cd": 10.5, "base": 1.25, "power": "Stuns for", "text": "Arcs over obstacles and splats. The fatter the cat, the bigger the hairball."},
	"laser": {"name": "Laser pointer", "price": 800, "cd": 12.0, "base": 1.35, "power": "Fools for", "text": "The mouse forgets itself and runs back towards the red dot."},
	"bait": {"name": "Cheese bait", "price": 1500, "cd": 11.5, "base": 1.7, "power": "Nibbles for", "text": "Lands ahead of the mouse, which can't help stopping for a nibble."},
	"cone": {"name": "Snow cone", "price": 3000, "cd": 13.0, "base": 1.6, "power": "Freezes for", "text": "Freezes every mouse in front of you, even one full of smoke bombs."},
	"cuke": {"name": "Cucumber", "price": 5200, "cd": 13.5, "base": 1.35, "power": "Panics for", "text": "Appears behind you. You leave, very fast, through anything in the way."},
	"zap": {"name": "Static fur", "price": 9000, "cd": 13.0, "base": 0.9, "power": "Stuns for", "text": "Lightning jumps to every mouse on screen and counts as a bite."},
}
const TOY_ORDER := ["yarn", "fish", "hairball", "laser", "bait", "cone", "cuke", "zap"]
const TOY_MAX := 5

## Modifiers make a level harder and the owner more generous.
const MODIFIERS := {
	"turbo": {"name": "Turbo mice", "bonus": 0.4, "need": 3, "text": "Every mouse runs 14% faster."},
	"clutter": {"name": "Messy floor", "bonus": 0.25, "need": 4, "text": "Twice as many things to jump."},
	"belly": {"name": "Full belly", "bonus": 0.3, "need": 6, "text": "You start huge and stay huge."},
	"dark": {"name": "Lights out", "bonus": 0.3, "need": 8, "text": "You only see what your torch sees."},
	"floaty": {"name": "Moon gravity", "bonus": 0.1, "need": 10, "text": "Big, slow, floaty jumps."},
	"bare": {"name": "Bare paws", "bonus": 0.35, "need": 12, "text": "No toys allowed."},
	"mirror": {"name": "Mirror world", "bonus": 0.2, "need": 15, "text": "Everything runs the other way."},
	"crowd": {"name": "Rush hour", "bonus": 0.4, "need": 18, "text": "An extra mouse joins every other wave."},
	"tough": {"name": "Hard hats", "bonus": 0.5, "need": 22, "text": "Every mouse takes one more bite."},
	"onelife": {"name": "One heart", "bonus": 0.6, "need": 26, "text": "One escape or two bumps and it's over."},
}

## Snacks are offered three at a time in the middle of a level.
const SNACKS := {
	"espresso": {"name": "Espresso cream", "text": "Each tap pushes 22% harder."},
	"salmon": {"name": "Salmon jerky", "text": "Top speed up 18%."},
	"catnip": {"name": "Catnip tea", "text": "Zoomies fill 45% faster."},
	"cookies": {"name": "Zoomie cookies", "text": "Zoomies last 1.6 seconds longer."},
	"sardine": {"name": "Spicy sardine", "text": "Toys recharge 50% faster."},
	"milk": {"name": "Warm milk", "text": "One more heart."},
	"magnet": {"name": "Magnet collar", "text": "Treats fly to you from far away."},
	"sticky": {"name": "Sticky paws", "text": "Pounce from 60% further away."},
	"butter": {"name": "Buttered floor", "text": "Mice slip about and run 9% slower."},
	"cream": {"name": "Double cream", "text": "Jump a second time in the air."},
	"lucky": {"name": "Lucky anchovy", "text": "Every mouse is worth 60% more treats."},
	"lunch": {"name": "Heavy lunch", "text": "Fatten up now and smash through every obstacle."},
	"whistle": {"name": "Kitten whistle", "text": "A stray joins in and taps for you."},
	"idol": {"name": "Golden rind", "text": "A Goldie joins the next wave."},
}

## Training: buy a level at a time, each costs more than the last.
const TRAINING := {
	"paws": {"name": "Strong paws", "max": 20, "base": 20.0, "grow": 1.45, "text": "Each tap pushes harder", "show": "+%d%% per tap", "per": 4},
	"legs": {"name": "Long legs", "max": 20, "base": 27.0, "grow": 1.45, "text": "Higher top speed", "show": "+%d%% speed", "per": 2},
	"lungs": {"name": "Big lungs", "max": 15, "base": 37.0, "grow": 1.5, "text": "Keep your speed between taps", "show": "+%d%% stamina", "per": 3},
	"pounce": {"name": "Long pounce", "max": 10, "base": 56.0, "grow": 1.75, "text": "Catch from further away", "show": "+%d%% reach", "per": 9},
	"toys": {"name": "Playtime", "max": 10, "base": 62.0, "grow": 1.75, "text": "Toys recharge faster", "show": "+%d%% recharge", "per": 7},
	"belly": {"name": "Big appetite", "max": 15, "base": 52.0, "grow": 1.55, "text": "More treats from every mouse", "show": "+%d%% treats", "per": 8},
}

## Helpers earn on their own, also while the game is closed, and lend a
## paw in the chase.
const HELPERS := {
	"kitten": {"name": "Kitten", "max": 10, "base": 45.0, "grow": 1.6, "idle": 2, "text": "Runs behind you and taps along"},
	"vacuum": {"name": "Robot vacuum", "max": 10, "base": 240.0, "grow": 1.6, "idle": 9, "text": "Sweeps treats towards you"},
	"gang": {"name": "Alley gang", "max": 8, "base": 1300.0, "grow": 1.75, "idle": 38, "text": "Heckles mice so they stumble"},
	"cafe": {"name": "Cat cafe", "max": 10, "base": 6500.0, "grow": 1.75, "idle": 150, "text": "Humans pay to be ignored"},
}
const AWAY_CAP := 7200.0 ## seconds of helper earnings kept while you are away

## Wardrobe. Purely for looks. loot = given for beating that world's boss.
const WARDROBE := {
	"fur": {"label": "Fur", "items": {
		"marmalade": {"name": "Marmalade", "price": 0}, "tuxedo": {"name": "Tuxedo", "price": 60}, "snowball": {"name": "Snowball", "price": 90},
		"smoky": {"name": "Chimney smoke", "price": 140}, "calico": {"name": "Calico", "price": 220}, "siamese": {"name": "Siamese", "price": 320},
		"midnight": {"name": "Midnight", "price": 480}, "strawberry": {"name": "Strawberry milk", "price": 800}, "swamp": {"name": "Swamp thing", "price": 1400},
		"robo": {"name": "Tin tom", "price": 2600}, "galaxy": {"name": "Galaxy", "price": 4800}, "gold": {"name": "Solid gold", "price": 12000}}},
	"hat": {"label": "Hats", "items": {
		"none": {"name": "No hat", "price": 0}, "santa": {"name": "Santa hat", "price": 0}, "party": {"name": "Party hat", "price": 40},
		"bow": {"name": "Big bow", "price": 70}, "beanie": {"name": "Propeller cap", "price": 180}, "flowers": {"name": "Flower crown", "price": 300},
		"pirate": {"name": "Pirate hat", "price": 520}, "tophat": {"name": "Top hat", "price": 900}, "viking": {"name": "Viking helmet", "price": 1600},
		"wizard": {"name": "Wizard hat", "price": 2800}, "pothelm": {"name": "Cheddar's pot", "loot": 0}, "goggles": {"name": "Burrow goggles", "loot": 1},
		"headband": {"name": "Shadow headband", "loot": 2}, "crown": {"name": "The king's crown", "loot": 3}, "spacehelm": {"name": "Moon helmet", "loot": 4}}},
	"face": {"label": "Glasses", "items": {
		"none": {"name": "Bare face", "price": 0}, "round": {"name": "Reading glasses", "price": 50}, "shades": {"name": "Shades", "price": 160},
		"patch": {"name": "Eye patch", "price": 260}, "stars": {"name": "Star glasses", "price": 600}, "monocle": {"name": "Monocle", "price": 1100},
		"three": {"name": "3D glasses", "price": 1900}}},
	"neck": {"label": "Neck", "items": {
		"none": {"name": "Bare neck", "price": 0}, "bell": {"name": "Bell collar", "price": 30}, "bandana": {"name": "Bandana", "price": 90},
		"bowtie": {"name": "Bow tie", "price": 200}, "scarf": {"name": "Long scarf", "price": 420}, "medal": {"name": "Gold medal", "price": 1000},
		"cape": {"name": "Hero cape", "price": 2400}}},
	"trail": {"label": "Trails", "items": {
		"none": {"name": "Just dust", "price": 0}, "paws": {"name": "Paw prints", "price": 80}, "hearts": {"name": "Hearts", "price": 240},
		"bubbles": {"name": "Bubbles", "price": 450}, "leaves": {"name": "Autumn leaves", "price": 700}, "bones": {"name": "Fishbones", "price": 1200},
		"embers": {"name": "Embers", "price": 2200}, "stars": {"name": "Stardust", "price": 5000}}},
}

const PROPS := {
	"pot": {"w": 46.0, "h": 36.0}, "carton": {"w": 40.0, "h": 50.0}, "banana": {"w": 36.0, "h": 12.0, "kind": "slip"},
	"flowerpot": {"w": 42.0, "h": 44.0}, "gnome": {"w": 36.0, "h": 52.0}, "can": {"w": 54.0, "h": 40.0},
	"chimney": {"w": 46.0, "h": 48.0}, "vent": {"w": 50.0, "h": 34.0}, "crate": {"w": 46.0, "h": 46.0},
	"barrel": {"w": 44.0, "h": 50.0}, "pipe": {"w": 58.0, "h": 34.0}, "slime": {"w": 68.0, "h": 10.0, "kind": "goo"},
	"cheeserock": {"w": 54.0, "h": 42.0}, "crater": {"w": 62.0, "h": 8.0, "kind": "slip"}, "dish": {"w": 46.0, "h": 48.0},
	"mound": {"w": 44.0, "h": 22.0}, "rock": {"w": 48.0, "h": 38.0},
	# these hang down from above
	"pan": {"w": 52.0, "h": 70.0, "kind": "high"}, "hive": {"w": 50.0, "h": 60.0, "kind": "high"}, "bat": {"w": 48.0, "h": 60.0, "kind": "high"},
	"wash": {"w": 54.0, "h": 78.0, "kind": "high"},
	"tyre": {"w": 56.0, "h": 60.0, "kind": "high"}, "ufo": {"w": 66.0, "h": 44.0, "kind": "high"},
}
const HIGH_UP := 128.0        ## how far off the floor the hanging things end
const HIGH_FREE := 42.0       ## a cat lower than this passes under them


## The numbers one chase runs on, before snacks picked up on the way.
class Stats:
	var tap := 50.0
	var drag := 1.0
	var top := 500.0
	var base := 66.0
	var pounce := 30.0
	var jump := 700.0
	var grav := 1.0
	var jumps := 1
	var charge := 1.0
	var zoom_tap := 1.25
	var zoom_time := 2.8
	var treat := 1.0
	var reward := 1.0
	var magnet := 62.0
	var auto := 0.0
	var lives := 3
	var mouse := 1.0
	var obst := 1.0
	var fat_start := 0.0
	var fat_burn := 1.0
	var extra_hp := 0
	var crowd := false
	var toy := true
	var smash := false
	var dark := false
	var mirror := false
	var spill := false        ## treats all over the floor
	var hang := false         ## washing everywhere
	var only := ""            ## mostly this one kind of obstacle
	var shelf := 0.0          ## how often there is a shelf,
	var bounce := 0.0         ## something springy,
	var gap := 0.0            ## or a hole in the floor
	var rush := false         ## nothing to lose, treats everywhere
	var giant := false
	var rocks := false


## Every failed try makes the next one a little kinder, so nobody stays stuck.
static func go_easy(s: Stats, fails: int) -> void:
	s.mouse *= 1.0 - 0.045 * mini(4, fails)
	if s.lives > 1:
		@warning_ignore("integer_division")
		s.lives += mini(2, fails / 2)

static func apply_twist(s: Stats, id: String) -> void:
	match id:
		"spill": s.spill = true
		"springs": s.jumps = maxi(2, s.jumps)
		"breeze", "deep": s.grav *= 0.6
		"moon": s.zoom_tap *= 2.0
		"laundry": s.hang = true
		"dark": s.dark = true
		"slime": s.only = "slime"
		"craters": s.only = "crater"
		"islands": s.jumps = maxi(2, s.jumps)
		"giants": s.giant = true
		"rocks": s.rocks = true
		"rush":
			s.rush = true
			s.spill = true

static func make_stats(training: Dictionary, helpers: Dictionary, mods: Array) -> Stats:
	var s := Stats.new()
	s.tap *= 1.0 + 0.04 * training.get("paws", 0)
	s.top *= 1.0 + 0.02 * training.get("legs", 0)
	s.drag /= 1.0 + 0.03 * training.get("lungs", 0)
	s.pounce *= 1.0 + 0.09 * training.get("pounce", 0)
	s.charge *= 1.0 + 0.07 * training.get("toys", 0)
	s.treat *= 1.0 + 0.08 * training.get("belly", 0)
	s.auto += 0.12 * helpers.get("kitten", 0)
	s.magnet += 14.0 * helpers.get("vacuum", 0)
	s.mouse *= 1.0 - 0.012 * helpers.get("gang", 0)
	s.treat *= 1.0 + 0.03 * helpers.get("cafe", 0)
	for id: String in mods:
		if not MODIFIERS.has(id):
			continue
		s.reward += MODIFIERS[id].bonus
		match id:
			"turbo": s.mouse *= 1.14
			"clutter": s.obst = s.obst * 2.0 + 0.35
			"belly":
				s.fat_start = 0.85
				s.fat_burn = 0.0
			"dark": s.dark = true
			"floaty": s.grav *= 0.55
			"bare": s.toy = false
			"mirror": s.mirror = true
			"crowd": s.crowd = true
			"tough": s.extra_hp += 1
			"onelife": s.lives = 1
	return s


static func snack_allowed(id: String, s: Stats) -> bool:
	match id:
		"sardine": return s.toy
		"cream": return s.jumps < 2
	return true


static func apply_snack(id: String, s: Stats) -> void:
	match id:
		"espresso": s.tap *= 1.22
		"salmon":
			s.top *= 1.18
			s.tap *= 1.04
		"catnip": s.zoom_tap *= 1.45
		"cookies": s.zoom_time += 1.6
		"sardine": s.charge *= 1.5
		"magnet": s.magnet += 170.0
		"sticky": s.pounce *= 1.6
		"butter": s.mouse *= 0.91
		"cream": s.jumps = 2
		"lucky": s.treat *= 1.6
		"lunch": s.smash = true
		"whistle": s.auto += 0.8


static func toy_power(lv: int) -> float:
	return 1.0 + 0.2 * (lv - 1)

static func toy_upgrade_cost(id: String, lv: int) -> int:
	return roundi((70.0 + TOYS[id].price * 0.45) * pow(1.85, lv - 1) / 5.0) * 5

static func cost_of(item: Dictionary, level: int) -> int:
	return roundi(item.base * pow(item.grow, level))

static func helper_shows(id: String, l: int) -> String:
	match id:
		"kitten": return "%.1f extra taps a second" % (0.12 * l)
		"vacuum": return "+%d treat magnet" % (14 * l)
		"gang": return "mice %.1f%% slower" % (1.2 * l)
	return "+%d%% treats" % (3 * l)

static func idle_per_minute(helpers: Dictionary) -> float:
	var sum := 0.0
	for id: String in HELPERS:
		sum += HELPERS[id].idle * helpers.get(id, 0)
	return sum

static func is_boss(type: String) -> bool:
	return MICE[type].get("boss", false)

static func kg_of(fat: float) -> float:
	return 4.0 + 12.0 * fat

## One level's facts, by number 0 to 39.
static func level(i: int) -> Dictionary:
	i = clampi(i, 0, LEVEL_COUNT - 1)
	@warning_ignore("integer_division")
	var w := i / PER
	var n := i % PER
	var raw: Dictionary = WORLDS[w].levels[n]
	var waves: Array = []
	for part in String(raw.waves).split("|"):
		waves.append(Array(part.split(",")))
	var boss: bool = raw.get("boss", false)
	# a little of everything, once you have met it
	var some := 1.0 if i > 5 and not boss else 0.0
	return {"i": i, "w": w, "n": n, "id": "%d-%d" % [w + 1, n + 1], "name": raw.name, "waves": waves, "obs": raw.obs * (1.0 + 0.3 * i / (LEVEL_COUNT - 1.0)),
		"snack": raw.get("snack", -1), "boss": boss, "spd": 212.0 + 390.0 * (1.0 - pow(1.0 - float(i) / (LEVEL_COUNT - 1), 1.2)), "twist": raw.get("twist", ""),
		"tricks": clampf((i - 3) / 18.0, 0.0, 1.0), "stars": [0, raw.goal[0], raw.goal[1]], "tale": raw.get("tale", ""), "mood": raw.get("mood", ""), "more": raw.get("more", 0.0),
		"shelf": raw.get("shelf", 0.08 * some), "bounce": raw.get("bounce", 0.05 * some), "gap": raw.get("gap", 0.06 * some),
		"roller": raw.get("roller", clampf((i - 8) / 28.0, 0.0, 0.42) if not boss else 0.0)}

## The number of the level where a world's boss waits.
static func boss_of(w: int) -> int:
	return w * PER + PER - 1

## Short numbers: 950, 1.2K, 3.4M.
static func fmt(n: float) -> String:
	if not is_finite(n) or n < 0.0:
		n = 0.0
	n = floorf(n)
	if n < 1000.0:
		return str(int(n))
	var units := ["K", "M", "B", "T", "Q"]
	var i := -1
	while n >= 1000.0 and i < units.size() - 1:
		n /= 1000.0
		i += 1
	if n >= 100.0:
		return str(int(n)) + units[i]
	var digits := 2 if n < 10.0 else 1
	var p := pow(10.0, digits)
	var text := ("%.2f" if digits == 2 else "%.1f") % (floorf(n * p + 0.000001) / p)
	return text.rstrip("0").rstrip(".") + units[i]

## The whole number, with commas: 12,345.
static func comma(n: int) -> String:
	var s := str(n)
	var at := s.length() - 3
	while at > (1 if n < 0 else 0):
		s = s.insert(at, ",")
		at -= 3
	return s

## 1st, 2nd, 3rd, 4th.
static func nth(n: int) -> String:
	var tail := "th"
	@warning_ignore("integer_division")
	if (n / 10) % 10 != 1:
		tail = {1: "st", 2: "nd", 3: "rd"}.get(n % 10, "th")
	return str(n) + tail

static func fmt_time(seconds: float) -> String:
	var m := int(seconds / 60.0)
	if m < 1:
		return "less than a minute"
	if m < 60:
		return "%d min" % m
	@warning_ignore("integer_division")
	var h := m / 60
	return "%d h" % h + (" %d min" % (m % 60) if m % 60 else "")
