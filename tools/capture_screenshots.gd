extends SceneTree

func _init() -> void:
	call_deferred("_snap")

func _snap() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/tlm_screenshots")
	var gm = root.get_node("GameManager")
	# 1. Title Screen
	var ts: Node = (load("res://scenes/ui/TitleScreen.tscn") as PackedScene).instantiate()
	root.add_child(ts)
	for _i in range(4):
		await process_frame
	var img1: Image = root.get_texture().get_image()
	img1.save_png("/tmp/tlm_screenshots/01_title.png")
	ts.queue_free()
	await process_frame

	# 2. Whispering Forest (start)
	gm.start_new_game()
	for _i in range(6):
		await process_frame
	var img2: Image = root.get_texture().get_image()
	img2.save_png("/tmp/tlm_screenshots/02_whispering_forest.png")

	# 3. Valley of Waters & Sanctuary
	for pair in [["valley_of_waters", "03_valley_of_waters.png"], ["village_forgotten", "04_village.png"], ["sanctuary_last_memory", "05_sanctuary.png"]]:
		gm.change_region(pair[0], "start", false)
		for _i in range(45):
			await process_frame
		var img: Image = root.get_texture().get_image()
		img.save_png("/tmp/tlm_screenshots/" + pair[1])

	print("Captured screenshots.")
	quit(0)
