extends SceneTree
## Test players for checking balance and hunting bugs. Run with:
##   godot --headless --path . --script res://tests/bots.gd -- [quick|table|campaign|feast|duels|blind|fuzz]

const D = preload("res://game/data.gd")
const Chase = preload("res://game/chase.gd")
const Bot = preload("res://tests/bot.gd")
## name, taps a second, skill
const PEOPLE := [["slow", 3.4, 0.45], ["average", 5.2, 0.65], ["good", 6.8, 0.85], ["two thumbs", 10.0, 0.8]]

func play(level: int, stats: D.Stats, toy: String, lv: int, seed_: int, rate: float, skill: float, dt := 1.0 / 60.0, longest := 900.0, other: RefCounted = null) -> Dictionary:
	var g := Chase.new(level, stats, toy, lv, seed_)
	var b: RefCounted = other if other != null else Bot.new()
	if other == null:
		b.rate = rate
		b.skill = skill
	b.rng.seed = seed_ * 7919 + 13
	var t := 0.0
	var bad := ""
	var why := ""
	var ends := 0
	while g.phase != "done" and t < longest:
		if g.phase == "snack":
			g.choose_snack(g.offered[b.rng.randi() % g.offered.size()])
		var do: Dictionary = b.decide(g, dt)
		for i in do.taps:
			g.tap()
		if do.toy:
			g.use_toy()
		if do.jump:
			g.jump()
		if do.get("slam", false):
			g.slam()
		g.step(dt)
		for e: Dictionary in g.events:
			if e.type == "bonk":
				var k: String = e.kind if e.kind != "prop" else ("high" if e.what.type == "high" else "prop")
				b.hit_by[k] = b.hit_by.get(k, 0) + 1
			elif e.type == "lost":
				why = e.why
			if e.type == "lost" or e.type == "won":
				ends += 1
		if ends > 1:
			bad = "a chase that was over ended again"
			break
		g.events.clear()
		t += dt
		if not (is_finite(g.cat.x) and is_finite(g.cat.v) and is_finite(g.cat.h)):
			bad = "NaN"
			break
		if g.mice.size() > 12 or g.props.size() > 90 or g.pickups.size() > 420 or g.hazards.size() > 60 or g.shots.size() > 20:
			bad = "too many things: mice %d props %d pickups %d hazards %d shots %d" % [g.mice.size(), g.props.size(), g.pickups.size(), g.hazards.size(), g.shots.size()]
			break
		if g.health < 0 or g.health > g.health_max or g.combo < 1 or g.combo > (Chase.TOP_COMBO if level >= 0 else Chase.FEAST_COMBO):
			bad = "hearts %d of %d, multiplier %d" % [g.health, g.health_max, g.combo]
			break
	if g.phase != "done" and bad.is_empty() and level >= 0:
		bad = "never ended: %s wave %d" % [g.phase, g.wave_no]
	return {"g": g, "r": g.result(), "t": t, "bad": bad, "why": why, "hits": b.hit_by}

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	call(args[0] if args.size() > 0 else "quick")
	quit()

## What someone who shops sensibly has bought by the time they reach a level.
func _outfit(level: int) -> Array:
	var training := {}
	level = int(level * 0.62)
	for id: String in D.TRAINING:
		training[id] = mini(D.TRAINING[id].max, int(level * {"paws": 0.55, "legs": 0.5, "lungs": 0.45, "belly": 0.35, "pounce": 0.25, "toys": 0.25}[id]))
	return [training, {"kitten": mini(10, level / 3)}, D.TOY_ORDER[mini(4, level / 5)], 1 + level / 8]

## What every build has to get through: an average player on every level,
## and a pile of random games.
func quick() -> void:
	var line := ""
	for lv in D.LEVEL_COUNT:
		var fit := _outfit(lv)
		var won := 0
		for s in 6:
			var o := play(lv, D.make_stats(fit[0], fit[1], []), fit[2], fit[3], s * 31 + lv, 5.2, 0.65)
			if o.bad != "":
				print("PROBLEM level ", lv, ": ", o.bad)
			won += 1 if o.r.cleared else 0
		line += "%s %d of 6, " % [D.level(lv).id, won]
	print("an average player, first try: ", line)
	fuzz(150)

## The points for catching everyone in a row on the ground, without extras.
static func par(waves: Array) -> float:
	var sum := 0.0
	var combo := 1
	for wave: Array in waves:
		for code: String in wave:
			var parts := code.split("+")
			var m: Dictionary = D.MICE[parts[0]]
			var tr: Dictionary = D.TRAITS[parts[1]] if parts.size() > 1 else {}
			if parts[0] == "gold":
				continue
			var hp: int = m.hp + tr.get("hp", 0)
			sum += combo * (float(m.val) * float(tr.get("val", 1.0)) * 10.0 + (hp - 1) * (50.0 if m.get("boss", false) else 20.0))
			combo = mini(10, combo + 1)
	return sum

## Every level, every kind of player: how it ends the first time round.
func table() -> void:
	var args := OS.get_cmdline_user_args()
	for who: Array in PEOPLE if args.size() < 2 else [PEOPLE[int(args[1])]]:
		var share := ""
		var clear := ""
		var stars := ""
		var hits := ""
		var secs := ""
		var lost := {}
		var hit_by := {}
		var all := 0.0
		for lv in D.LEVEL_COUNT:
			var fit := _outfit(lv)
			var won := 0
			var st := 0.0
			var bonks := 0.0
			var time := 0.0
			var ratio: Array = []
			for s in 16:
				var o := play(lv, D.make_stats(fit[0], fit[1], []), fit[2], fit[3], s * 31 + lv, who[1], who[2])
				if o.bad != "":
					print("PROBLEM level ", lv, ": ", o.bad)
				won += 1 if o.r.cleared else 0
				if o.r.cleared:
					ratio.append(o.r.score / par(D.level(lv).waves))
				st += o.r.stars
				bonks += o.r.bonks
				time += o.t
				if o.why != "":
					lost[o.why] = lost.get(o.why, 0) + 1
				for k: String in o.hits:
					hit_by[k] = hit_by.get(k, 0) + o.hits[k]
			ratio.sort()
			share += " %.1f" % (ratio[ratio.size() / 2] if ratio.size() > 0 else 0.0)
			clear += "%4d" % (won * 100 / 16)
			stars += "%4.1f" % (st / maxf(1.0, won))
			hits += "%4.1f" % (bonks / 16.0)
			secs += "%4d" % int(time / 16.0)
			all += time / 16.0
		print("%s, %.1f taps a second\n  cleared %%  %s\n  stars      %s\n  of par     %s\n  bumps      %s\n  seconds    %s   together %d min\n  lost to %s, bumped by %s" % [who[0], who[1], clear, stars, share, hits, secs, int(all / 60.0), lost, hit_by])

## Why do people lose here? why <level> <level> ...
func why() -> void:
	for a in OS.get_cmdline_user_args().slice(1):
		var lv := int(a)
		var fit := _outfit(lv)
		print("%s %s" % [D.level(lv).id, D.level(lv).name])
		for who: Array in PEOPLE:
			var won := 0
			var lost := {}
			var hits := {}
			var gone := {}
			for s in 24:
				var o := play(lv, D.make_stats(fit[0], fit[1], []), fit[2], fit[3], s * 31 + lv, who[1], who[2])
				won += 1 if o.r.cleared else 0
				if o.why != "":
					lost[o.why] = lost.get(o.why, 0) + 1
				for k: String in o.hits:
					hits[k] = hits.get(k, 0) + o.hits[k]
				for e in o.g.roster:
					if e.status == "gone":
						gone[e.type] = gone.get(e.type, 0) + 1
			print("  %-10s %3d%%  lost %s  bumps %s  got away %s" % [who[0], won * 100 / 24, lost, hits, gone])

func campaign() -> void:
	var args := OS.get_cmdline_user_args()
	for who: Array in PEOPLE if args.size() < 2 else [PEOPLE[int(args[1])]]:
		var treats := 0
		var training := {}
		var helpers := {}
		var toys := {"yarn": 1}
		var toy := "yarn"
		var total := 0.0
		var out := "%s, %.1f taps/s\n  tries " % [who[0], who[1]]
		var stars := "  stars "
		var lens := "  secs  "
		var sum := 0
		for lv in D.LEVEL_COUNT:
			var tries := 0
			while tries < 25:
				tries += 1
				var s := D.make_stats(training, helpers, [])
				D.go_easy(s, tries - 1)
				var o := play(lv, s, toy, toys[toy], 1000 + lv * 37 + tries, who[1], who[2])
				if o.bad != "":
					print("PROBLEM level ", lv, ": ", o.bad)
				total += o.t + 16.0
				treats += o.r.treats + o.r.reward + int(D.idle_per_minute(helpers) * (o.t + 14.0) / 60.0)
				while true: # shop: whatever is cheapest for its worth
					var best := []
					for id: String in D.TRAINING:
						var l: int = training.get(id, 0)
						if l < D.TRAINING[id].max:
							best.append([D.cost_of(D.TRAINING[id], l) / {"paws": 1.0, "legs": 0.8, "lungs": 0.9, "belly": 0.75, "pounce": 0.55, "toys": 0.55}[id], D.cost_of(D.TRAINING[id], l), "t", id])
					for id: String in D.HELPERS:
						var l: int = helpers.get(id, 0)
						if l < D.HELPERS[id].max:
							best.append([D.cost_of(D.HELPERS[id], l) / {"kitten": 0.8, "vacuum": 0.35, "gang": 0.5, "cafe": 0.3}[id], D.cost_of(D.HELPERS[id], l), "h", id])
					for id: String in D.TOY_ORDER:
						if not toys.has(id):
							best.append([D.TOYS[id].price / 0.6, D.TOYS[id].price, "w", id])
							break
					best.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
					if best.is_empty() or best[0][1] > treats:
						break
					treats -= best[0][1]
					var id: String = best[0][3]
					match best[0][2]:
						"t": training[id] = training.get(id, 0) + 1
						"h": helpers[id] = helpers.get(id, 0) + 1
						"w":
							toys[id] = 1
							toy = id
				if o.r.cleared:
					stars += "%d " % o.r.stars
					sum += o.r.stars
					lens += "%d " % int(o.t)
					break
			out += "%d " % tries
		print(out, "\n", stars, " = ", sum, "\n", lens, "\n  whole game %d min, upgrades %s %s, toy %s" % [int(total / 60.0), training, helpers, toy])

func fuzz(games := 700) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var runs := 0
	var problems := 0
	for i in games:
		var mods := []
		for id: String in D.MODIFIERS:
			if rng.randf() < 0.3:
				mods.append(id)
		var training := {}
		for id: String in D.TRAINING:
			training[id] = rng.randi_range(0, D.TRAINING[id].max)
		var helpers := {}
		for id: String in D.HELPERS:
			helpers[id] = rng.randi_range(0, D.HELPERS[id].max)
		var level := rng.randi_range(-1, D.LEVEL_COUNT - 1)
		var toy: String = D.TOY_ORDER[rng.randi() % D.TOY_ORDER.size()]
		var o := play(level, D.make_stats(training, helpers, mods), toy, rng.randi_range(1, 5), rng.randi(), rng.randf_range(0.0, 14.0), rng.randf(), [1.0 / 120.0, 1.0 / 60.0, 1.0 / 30.0][rng.randi() % 3], 240.0 if level < 0 else 600.0)
		runs += 1
		var r: Dictionary = o.r
		if o.bad == "" and (r.caught > r.total or r.reward < 0 or r.treats < 0 or r.score < 0 or r.fat > 2.41 or (r.cleared and r.stars < 1)):
			o.bad = "odd result %s" % [r]
		if o.bad != "":
			problems += 1
			print("PROBLEM level %d toy %s mods %s: %s" % [level, toy, mods, o.bad])
	print("%d random games, %d of them with problems" % [runs, problems])

## How long does the endless mode last, and what does it score?
func feast() -> void:
	for lv: int in [0, 4, 11, 27, 39]:
		var fit := _outfit(lv)
		var line := "outfit of level %2d: " % lv
		for who: Array in PEOPLE:
			var secs: Array = []
			var scores: Array = []
			var waves := 0
			var combo := 0
			for s in 15:
				var o := play(-1, D.make_stats(fit[0], fit[1], []), fit[2], fit[3], 77 + s, who[1], who[2], 1.0 / 60.0, 1800.0)
				secs.append(o.t)
				scores.append(o.r.score)
				waves += o.r.waves
				combo += o.r.combo
				if o.bad != "":
					print("PROBLEM ", o.bad)
			secs.sort()
			scores.sort()
			line += "| %s: %3.0f s (longest %4.0f), wave %2d, score %d (best %d), x%.1f " % [who[0], secs[7], secs[14], waves / 15, scores[7], scores[14], combo / 15.0]
		print(line)

## Somebody who doesn't look: steady taps, and a jump every so often. The
## first levels forgive that (tests/phone.py plays this way), later ones
## must not.
class Blind extends RefCounted:
	var rate := 6.0
	var every := 1.0
	var hit_by := {}
	var rng := RandomNumberGenerator.new()
	var _acc := 0.0
	var _t := 0.0
	func decide(g: Chase, dt: float) -> Dictionary:
		var do: Dictionary = {"taps": 0, "jump": false, "toy": g.charge >= 1.0 and fposmod(_t, 1.0) < dt}
		_acc += dt * rate
		while _acc >= 1.0:
			_acc -= 1.0
			do.taps += 1
		_t += dt
		if every > 0.0 and _t >= every:
			_t = 0.0
			do.jump = true
		return do

func blind(levels := 0) -> void:
	# "blind 4" looks at the first four levels only
	var args := OS.get_cmdline_user_args()
	levels = int(args[1]) if args.size() > 1 else D.LEVEL_COUNT
	for rate: float in [6.0, 9.0]:
		for every: float in [0.0, 0.7, 1.0, 1.6]:
			var line := ""
			for lv in levels:
				var fit := _outfit(lv)
				var won := 0
				for s in 16:
					var b := Blind.new()
					b.rate = rate
					b.every = every
					won += 1 if play(lv, D.make_stats(fit[0], fit[1], []), fit[2], fit[3], s * 31 + lv, rate, 1.0, 1.0 / 60.0, 900.0, b).r.cleared else 0
				line += "%4d" % (won * 100 / 16)
			print("%.0f taps a second, %s: %s" % [rate, "never jumps    " if every == 0.0 else "a jump / %.1f s" % every, line])

## The bosses only: how long they last and how often they hit back.
func duels() -> void:
	for lv in [7, 15, 23, 31, 39]:
		var fit := _outfit(lv)
		var line := "%s:" % D.level(lv).name
		for who: Array in PEOPLE + [["never jumps", 6.0, -1.0], ["mashes", 9.0, -1.0]]:
			var won := 0
			var time := 0.0
			var bumps := 0.0
			for s in 24:
				var g := Chase.new(lv, D.make_stats(fit[0], fit[1], []), fit[2], fit[3], s * 77 + lv)
				var b: RefCounted = Bot.new()
				if who[2] < 0.0:
					b = Blind.new()
					b.every = 0.0 if who[0] == "never jumps" else 1.0
				else:
					b.skill = who[2]
				b.rate = who[1]
				b.rng.seed = s * 7919 + 13
				g.wave_no = g.waves.size() - 1          # straight to the boss
				g.cat.fat = 0.5
				var t := 0.0
				while g.phase != "done" and t < 300.0:
					var do: Dictionary = b.decide(g, 1.0 / 60.0)
					for i in do.taps:
						g.tap()
					if do.toy:
						g.use_toy()
					if do.jump:
						g.jump()
					g.step(1.0 / 60.0)
					g.events.clear()
					t += 1.0 / 60.0
				won += 1 if g.cleared else 0
				time += t
				bumps += g.bonks
			line += "  | %s %d%% %.0f s %.1f bumps" % [who[0], won * 100 / 24, time / 24.0, bumps / 24.0]
		print(line)

## What people score on each level when they clear it: for choosing how many
## points the second and third star should take (STARS in data.gd).
func scores() -> void:
	var all: Array = []
	var args := OS.get_cmdline_user_args()
	for lv in range(int(args[1]) if args.size() > 1 else 0, int(args[2]) if args.size() > 2 else D.LEVEL_COUNT):
		var fit := _outfit(lv)
		var line := "%s par %5d |" % [D.level(lv).id, int(par(D.level(lv).waves))]
		var mids: Array = []
		for who: Array in [["average", 5.2, 0.65], ["good", 6.8, 0.85], ["two thumbs", 10.0, 0.8], ["mashes", 9.0, -1.0]]:
			var got: Array = []
			var clean := 0
			for s in 24:
				var b: Blind = null
				if who[2] < 0.0:
					b = Blind.new()
					b.rate = who[1]
				var o := play(lv, D.make_stats(fit[0], fit[1], []), fit[2], fit[3], s * 53 + lv, who[1], maxf(0.0, who[2]), 1.0 / 60.0, 900.0, b)
				if o.r.cleared:
					got.append(o.r.score)
					clean += 1 if o.r.escaped == 0 else 0
			got.sort()
			var n := got.size()
			if n == 0:
				got = [0]
				n = 1
			mids.append([got[n / 4], got[n / 2], got[n * 3 / 4]])
			line += " %s %5d %5d %5d (%d%% without escapes) |" % [who[0], got[n / 4], got[n / 2], got[n * 3 / 4], clean * 100 / 24]
		print(line)
		all.append(mids)
	print("MIDS ", JSON.stringify(all))

## How much of a chase you can't see the mouse you are after.
func sight() -> void:
	for who: Array in PEOPLE:
		var line := ""
		for lv in D.LEVEL_COUNT:
			var fit := _outfit(lv)
			var out := 0
			var all := 0
			for s in 6:
				var g := Chase.new(lv, D.make_stats(fit[0], fit[1], []), fit[2], fit[3], s * 31 + lv)
				var b := Bot.new()
				b.rate = who[1]
				b.skill = who[2]
				b.rng.seed = s * 7919 + 13
				var t := 0.0
				while g.phase != "done" and t < 400.0:
					if g.phase == "snack":
						g.choose_snack(g.offered[0])
					var do := b.decide(g, 1.0 / 60.0)
					for i in do.taps:
						g.tap()
					if do.toy:
						g.use_toy()
					if do.jump:
						g.jump()
					g.step(1.0 / 60.0)
					g.events.clear()
					t += 1.0 / 60.0
					var m := g.target()
					if g.phase == "run" and m != null:
						all += 1
						out += 1 if g.gap_to(m) > g.view + 25.0 else 0
			line += "%4d" % (out * 100 / maxi(1, all))
		print("out of sight %%, %s: %s" % [who[0], line])
