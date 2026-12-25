extends SceneTree
## Bot players for checking balance and hunting bugs. Run with:
##   godot --headless --path . --script res://tests/bots.gd -- [quick|campaign|fuzz]

const D = preload("res://game/data.gd")
const Chase = preload("res://game/chase.gd")
const Bot = preload("res://tests/bot.gd")

func play(level: int, stats: D.Stats, toy: String, lv: int, seed_: int, rate: float, skill: float, dt := 1.0 / 60.0, longest := 900.0) -> Dictionary:
	var g := Chase.new(level, stats, toy, lv, seed_)
	var b := Bot.new()
	b.rate = rate
	b.skill = skill
	b.rng.seed = seed_ * 7919 + 13
	var t := 0.0
	var bad := ""
	while g.phase != "done" and t < longest:
		if g.phase == "snack":
			g.choose_snack(g.offered[b.rng.randi() % g.offered.size()])
		var do := b.decide(g, dt)
		for i in do.taps:
			g.tap()
		if do.toy:
			g.use_toy()
		if do.jump:
			g.jump()
		g.step(dt)
		g.events.clear()
		t += dt
		if not (is_finite(g.cat.x) and is_finite(g.cat.v) and is_finite(g.cat.h)):
			bad = "NaN"
			break
		if g.mice.size() > 12 or g.props.size() > 40 or g.pickups.size() > 200 or g.hazards.size() > 60 or g.shots.size() > 20:
			bad = "too many things: mice %d props %d pickups %d hazards %d shots %d" % [g.mice.size(), g.props.size(), g.pickups.size(), g.hazards.size(), g.shots.size()]
			break
	if g.phase != "done" and bad.is_empty() and level >= 0:
		bad = "never ended: %s wave %d" % [g.phase, g.wave_no]
	return {"g": g, "r": g.result(), "t": t, "bad": bad}

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := args[0] if args.size() > 0 else "quick"
	match mode:
		"quick": quick()
		"campaign": campaign()
		"fuzz": fuzz()
		"feast": feast()
	quit()

func quick() -> void:
	for rate: float in [3.2, 4.5, 6.5]:
		var line := "%.1f taps/s, no upgrades: " % rate
		for lv in D.LEVEL_COUNT:
			var stars := 0
			for s in 6:
				var o := play(lv, D.make_stats({}, {}, []), "yarn", 1, s * 31 + lv, rate, 0.75)
				stars += o.r.stars
				if o.bad != "":
					print("PROBLEM level ", lv, ": ", o.bad)
			line += "%.1f " % (stars / 6.0)
		print(line)

func campaign() -> void:
	for who: Array in [[3.2, 0.6], [4.5, 0.72], [6.5, 0.88]]:
		var treats := 0
		var training := {}
		var helpers := {}
		var toys := {"yarn": 1}
		var toy := "yarn"
		var total := 0.0
		var out := "%.1f taps/s dodges %d%%\n  tries " % [who[0], who[1] * 100]
		var stars := "  stars "
		var lens := "  secs  "
		for lv in D.LEVEL_COUNT:
			var tries := 0
			while tries < 15:
				tries += 1
				var s := D.make_stats(training, helpers, [])
				s.mouse *= 1.0 - minf(0.2, 0.05 * (tries - 1))
				var o := play(lv, s, toy, toys[toy], 1000 + lv * 37 + tries, who[0], who[1])
				if o.bad != "":
					print("PROBLEM level ", lv, ": ", o.bad)
				total += o.t + 14.0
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
					lens += "%d " % int(o.t)
					break
			out += "%d " % tries
		print(out, "\n", stars, "\n", lens, "\n  whole game %d min, upgrades %s %s, toy %s" % [int(total / 60.0), training, helpers, toy])

func fuzz() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var runs := 0
	var problems := 0
	for i in 700:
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
		if o.bad == "" and (r.caught > r.total or r.reward < 0 or r.treats < 0 or r.fat > 2.41 or (r.cleared and r.stars < 1)):
			o.bad = "odd result %s" % [r]
		if o.bad != "":
			problems += 1
			print("PROBLEM level %d toy %s mods %s: %s" % [level, toy, mods, o.bad])
	print("fuzz: %d random games, %d problems" % [runs, problems])

## How long does Midnight feast last, for beginners and for experts?
func feast() -> void:
	for lv: int in [2, 6, 12, 20]:
		var training := {}
		for id: String in D.TRAINING:
			training[id] = mini(D.TRAINING[id].max, lv)
		var line := "training %2d: " % lv
		for rate: float in [3.2, 4.6, 6.5]:
			var secs := 0.0
			var waves := 0
			var got := 0
			var most := 0.0
			for s in 6:
				var o := play(-1, D.make_stats(training, {"kitten": lv / 2, "gang": lv / 3}, []), "yarn", 1 + lv / 5, 77 + s, rate, 0.75, 1.0 / 60.0, 1800.0)
				secs += o.t / 6.0
				most = maxf(most, o.t)
				waves += o.r.waves
				got += o.r.caught
				if o.bad != "":
					print("PROBLEM ", o.bad)
			line += "| %.1f taps/s: %4.0f s (most %4.0f), wave %2d, %3d caught " % [rate, secs, most, waves / 6, got / 6]
		print(line)
