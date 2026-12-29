extends "res://tests/driver.gd"
## Opens the game with a save of version 0.3 and looks around.
## godot --path . res://tests/upgrade.tscn -- <folder> <old save>

func _ready() -> void:
	await get_tree().process_frame
	var args := OS.get_cmdline_user_args()
	out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	Save.path = "user://test_%d.save" % OS.get_process_id()
	Save.copy = "user://test_%d.backup" % OS.get_process_id()
	DirAccess.copy_absolute(args[1], Save.path)
	Save.load_file()
	print("stars %s\nscores %s\ntreats %s toy %s training %s player %s feast %s" % [Save.stars, Save.scores, Save.treats, Save.toy, Save.training, Save.player, Save.feast_best])
	print("next level %d, furthest %d, more hint %s" % [Save.next_level(), Save.furthest(), Save.tips.has("more")])
	app = load("res://game/main.tscn").instantiate()
	app.get_script().with_intro = false
	get_tree().root.add_child(app)
	await wait(2.0)
	await shot("u_1_title")
	await press("Map")
	await wait(1.2)
	await shot("u_2_map")
	app.go("title")
	await wait(1.0)
	await shot("u_3_title")
	Save.commit()
	Save.load_file()
	check(Save.stars.size() == 13, "stars got lost in the second save: %s" % [Save.stars])
	print("upgrade done, problems: %d" % fails)
	get_tree().quit()
