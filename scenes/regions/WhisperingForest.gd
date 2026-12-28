extends RegionBase

func _build_region() -> void:
	map_cols = 46
	map_rows = 34
	TimeWeatherManager.set_region_weather("")
	AudioManager.play_env_loop("")

	# Rich forest floor with darker deep woods perimeter
	fill_ground_noise(0, 0, 4, 101)
	paint_rect(0, 0, 46, 4, 12, 0, 4, 102)
	paint_rect(0, 30, 46, 4, 12, 0, 4, 103)
	paint_rect(0, 0, 4, 34, 12, 0, 4, 104)

	# Winding dirt path from awakening clearing -> Bram's camp -> bridge -> Ruins -> East exit
	paint_path([
		Vector2i(7, 22), Vector2i(13, 21), Vector2i(16, 17),
		Vector2i(24, 16), Vector2i(32, 14), Vector2i(42, 14)
	], 4, 0, 3)
	paint_path([Vector2i(24, 16), Vector2i(26, 9), Vector2i(33, 8)], 4, 0, 2)

	# Mossy ancient ruins plaza in northeast
	paint_rect(28, 4, 10, 8, 8, 0, 4, 105)

	# Flowing Whispering River running N-S around x=19..20 with two wooden bridges!
	paint_water_band(19, 0, 20, 33, 0)
	place_bridge(19, 15, 2, true, false, 0)
	place_bridge(19, 24, 2, true, false, 0)

	# Spawn points
	spawn_points["start"] = Vector2(7 * 32, 22 * 32)
	spawn_points["from_valley"] = Vector2(42 * 32, 14 * 32)

	# Dense varied forest trees framing clearings & hidden glades
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var tree_kinds := ["tree_oak_lush", "tree_oak_small", "tree_pine"]
	for i in range(68):
		var tx := rng.randi_range(2, 43)
		var ty := rng.randi_range(2, 31)
		# Keep paths, river, ruins, and camp clear
		if tx >= 17 and tx <= 22:
			continue
		if tx >= 27 and tx <= 39 and ty >= 4 and ty <= 12:
			continue
		if Vector2(tx, ty).distance_to(Vector2(7, 22)) < 4.0:
			continue
		if Vector2(tx, ty).distance_to(Vector2(14, 18)) < 3.5:
			continue
		if ty >= 13 and ty <= 17 and tx >= 14:
			continue
		add_tree(Vector2(tx * 32 + 16, ty * 32 + 16), tree_kinds[i % 3])

	# Special Spirit Tree at the Awakening Clearing
	add_tree(Vector2(5 * 32, 19 * 32), "tree_spirit")

	# Flowers & rocks for living atmosphere
	var flower_imgs := ["flowers_blue", "flowers_gold", "flowers_violet"]
	for i in range(38):
		var fx := rng.randi_range(4, 42)
		var fy := rng.randi_range(4, 29)
		if fx >= 18 and fx <= 21:
			continue
		add_prop(Vector2(fx * 32 + 12, fy * 32 + 12), flower_imgs[i % 3], false, 0.0, true)

	for rpos in [Vector2(10, 25), Vector2(16, 12), Vector2(23, 22), Vector2(36, 24), Vector2(29, 27)]:
		add_prop(rpos * 32, "boulder_mossy", true, 11.0)

	# Ruins Pillars
	for rp in [Vector2(29, 5), Vector2(36, 5), Vector2(29, 10), Vector2(36, 10)]:
		add_prop(rp * 32, "ruin_pillar", true, 10.0)

	# Campfire + Elder Bram
	add_interactable(Vector2(14 * 32, 18 * 32), {"kind": "campfire", "obj_id": "wf_camp"})
	add_npc(Vector2(15.5 * 32, 17.5 * 32), "bram", "Elder Bram")

	# Ancient Tablet near ruins entrance
	add_interactable(Vector2(28 * 32, 8 * 32), {
		"kind": "document",
		"doc_id": "ruins_tablet",
		"prompt_text": "Read Moss-Covered Tablet"
	})

	# Memory Echo I in the ruins
	add_interactable(Vector2(33 * 32, 7 * 32), {
		"kind": "memory_echo",
		"obj_id": "wf_mem_1",
		"memory_id": "mem_1",
		"quest_id": "q_awakening",
		"quest_step": 2,
		"prompt_text": "Touch Memory Echo I"
	})

	# Bram's Sister's Cedar Locket chest in southeast secret glade (crossed by south bridge!)
	add_interactable(Vector2(27 * 32, 25 * 32), {
		"kind": "chest",
		"obj_id": "wf_locket_chest",
		"reward_item": "wooden_locket",
		"reward_count": 1,
		"quest_id": "q_bram_locket",
		"quest_step": 1,
		"prompt_text": "Open Mossy Chest"
	})

	# Hidden Herb Chest
	add_interactable(Vector2(8 * 32, 10 * 32), {
		"kind": "chest",
		"obj_id": "wf_herb_chest",
		"reward_item": "memory_tonic",
		"reward_count": 2,
		"prompt_text": "Open Hidden Chest"
	})

	# Gatherables
	add_interactable(Vector2(11 * 32, 19 * 32), {"kind": "gather", "obj_id": "wf_berry_1", "reward_item": "forest_berry", "reward_count": 2})
	add_interactable(Vector2(25 * 32, 19 * 32), {"kind": "gather", "obj_id": "wf_herb_1", "reward_item": "healing_herb", "reward_count": 2})
	add_interactable(Vector2(38 * 32, 19 * 32), {"kind": "gather", "obj_id": "wf_herb_2", "reward_item": "healing_herb", "reward_count": 2})

	# Enemies: Briar Stalkers guarding the ruins & south glade
	add_enemy(Vector2(31 * 32, 9 * 32), {
		"enemy_id": "wf_stalker_1",
		"enemy_kind": "briar_stalker",
		"display_name": "Briar Stalker",
		"max_hp": 50,
		"move_speed": 52.0,
		"attack_damage": 10,
		"drop_item": "forest_berry"
	})
	add_enemy(Vector2(25 * 32, 24 * 32), {
		"enemy_id": "wf_stalker_2",
		"enemy_kind": "briar_stalker",
		"display_name": "Briar Stalker",
		"max_hp": 55,
		"move_speed": 55.0,
		"attack_damage": 11,
		"drop_item": "healing_herb"
	})

	# East Portal -> Valley of Waters
	add_interactable(Vector2(44 * 32, 14 * 32), {
		"kind": "portal",
		"target_region": "valley_of_waters",
		"target_spawn": "from_forest",
		"quest_id": "q_awakening",
		"quest_step": 3,
		"prompt_text": "Enter Valley of Waters"
	})
