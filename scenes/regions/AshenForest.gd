extends RegionBase

func _build_region() -> void:
	map_cols = 46
	map_rows = 34
	TimeWeatherManager.set_region_weather("ash")
	AudioManager.play_env_loop("")
	QuestManager.start_quest("q_ashen_truth", true)

	# Ash soil, scorched earth, ember cracks
	fill_ground_noise(3, 0, 4, 501)
	paint_rect(12, 8, 22, 18, 4, 3, 4, 502)
	paint_rect(18, 12, 12, 10, 8, 3, 4, 503)
	paint_path([Vector2i(4, 17), Vector2i(16, 17), Vector2i(26, 14), Vector2i(36, 8), Vector2i(41, 6)], 12, 3, 2)
	paint_path([Vector2i(16, 17), Vector2i(22, 26), Vector2i(34, 26)], 12, 3, 2)

	spawn_points["start"] = Vector2(5 * 32, 17 * 32)
	spawn_points["from_village"] = Vector2(5 * 32, 17 * 32)
	spawn_points["from_mountains"] = Vector2(40 * 32, 7 * 32)

	# Charred dead trees
	var rng := RandomNumberGenerator.new()
	rng.seed = 555
	for i in range(56):
		var tx := rng.randi_range(2, 43)
		var ty := rng.randi_range(2, 31)
		if ty >= 14 and ty <= 19 and tx <= 20:
			continue
		if Vector2(tx, ty).distance_to(Vector2(38, 8)) < 4.0:
			continue
		if Vector2(tx, ty).distance_to(Vector2(24, 16)) < 3.5:
			continue
		add_tree(Vector2(tx * 32 + 16, ty * 32 + 16), "tree_ashen")

	for bp in [Vector2(14, 11), Vector2(28, 20), Vector2(35, 14), Vector2(19, 28)]:
		add_prop(bp * 32, "boulder_mossy", true, 11.0)

	# Campfire + Soren at North-East Mountain Pass
	add_interactable(Vector2(10 * 32, 19 * 32), {"kind": "campfire", "obj_id": "af_camp"})
	add_npc(Vector2(38 * 32, 8 * 32), "soren", "Soren, the Hollowed")

	# Lyra's Torn Diary Page
	add_interactable(Vector2(23 * 32, 16 * 32), {
		"kind": "document",
		"obj_id": "af_diary_1",
		"doc_id": "lyra_diary_1",
		"reward_item": "lyra_diary_1",
		"quest_id": "q_ashen_truth",
		"quest_step": 1,
		"prompt_text": "Read Lyra's Torn Page"
	})

	# Memory Echo IV in Southeast ember hollow
	add_interactable(Vector2(34 * 32, 26 * 32), {
		"kind": "memory_echo",
		"obj_id": "af_mem_4",
		"memory_id": "mem_4",
		"prompt_text": "Touch Memory Echo IV"
	})

	# Hidden Star-Iron & Tonic Chest
	add_interactable(Vector2(16 * 32, 6 * 32), {
		"kind": "chest",
		"obj_id": "af_chest_1",
		"reward_item": "star_iron",
		"reward_count": 1
	})
	add_interactable(Vector2(28 * 32, 27 * 32), {
		"kind": "chest",
		"obj_id": "af_chest_2",
		"reward_item": "memory_tonic",
		"reward_count": 2
	})

	# Ash Wraiths
	add_enemy(Vector2(24 * 32, 14 * 32), {
		"enemy_id": "af_wraith_1",
		"enemy_kind": "ash_wraith",
		"display_name": "Ash Wraith",
		"max_hp": 85,
		"move_speed": 62.0,
		"attack_damage": 16,
		"drop_item": "healing_herb"
	})
	add_enemy(Vector2(31 * 32, 24 * 32), {
		"enemy_id": "af_wraith_2",
		"enemy_kind": "ash_wraith",
		"display_name": "Ash Wraith",
		"max_hp": 90,
		"move_speed": 64.0,
		"attack_damage": 17,
		"drop_item": "memory_tonic"
	})

	# Portals: West -> Village, NE -> Mountains of Silence
	add_interactable(Vector2(2 * 32, 17 * 32), {
		"kind": "portal",
		"target_region": "village_forgotten",
		"target_spawn": "from_ashen",
		"prompt_text": "Return to Village"
	})
	add_interactable(Vector2(42 * 32, 5 * 32), {
		"kind": "portal",
		"target_region": "mountains_silence",
		"target_spawn": "from_ashen",
		"required_flag": "soren_resolved",
		"locked_hint": "Speak with Soren before ascending the Mountain Gate.",
		"quest_id": "q_ashen_truth",
		"quest_step": 3,
		"prompt_text": "Ascend Mountains of Silence"
	})
