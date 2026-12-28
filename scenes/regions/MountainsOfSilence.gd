extends RegionBase

func _build_region() -> void:
	map_cols = 46
	map_rows = 34
	TimeWeatherManager.set_region_weather("snow")
	AudioManager.play_env_loop("")
	QuestManager.complete_quest("q_ashen_truth")
	QuestManager.start_quest("q_mountain_trial", true)

	# Slate rock + snow plateaus + Observatory rune plaza
	fill_ground_noise(4, 0, 4, 601)
	paint_rect(4, 4, 38, 14, 4, 4, 4, 602)
	paint_path([Vector2i(8, 28), Vector2i(14, 22), Vector2i(23, 18), Vector2i(23, 8)], 0, 4, 3)
	# Observatory Rune Arena in North
	paint_rect(17, 4, 13, 10, 8, 4, 1, 603)

	spawn_points["start"] = Vector2(8 * 32, 28 * 32)
	spawn_points["from_ashen"] = Vector2(8 * 32, 28 * 32)
	spawn_points["from_sanctuary"] = Vector2(23 * 32, 5 * 32)

	# Frost pines & monolithic pillars
	var rng := RandomNumberGenerator.new()
	rng.seed = 666
	for i in range(42):
		var tx := rng.randi_range(2, 43)
		var ty := rng.randi_range(2, 31)
		if tx >= 15 and tx <= 31 and ty >= 3 and ty <= 16:
			continue
		if Vector2(tx, ty).distance_to(Vector2(8, 28)) < 4.0:
			continue
		if tx >= 20 and tx <= 26 and ty >= 15 and ty <= 26:
			continue
		add_tree(Vector2(tx * 32 + 16, ty * 32 + 16), "tree_frost_pine")

	for p in [Vector2(18, 5), Vector2(28, 5), Vector2(18, 12), Vector2(28, 12)]:
		add_prop(p * 32, "ruin_pillar", true, 10.0)
	add_prop(Vector2(14 * 32, 16 * 32), "ancient_statue", true, 12.0)

	# Campfire + Chronicle Scroll + Healing Shrine
	add_interactable(Vector2(12 * 32, 25 * 32), {"kind": "campfire", "obj_id": "ms_camp"})
	add_interactable(Vector2(19 * 32, 14 * 32), {
		"kind": "document",
		"doc_id": "observatory_scroll",
		"quest_id": "q_mountain_trial",
		"quest_step": 1,
		"prompt_text": "Read Chronicle of the Twin Archivists"
	})
	add_interactable(Vector2(34 * 32, 21 * 32), {
		"kind": "shrine",
		"prompt_text": "Pray at Frost Shrine (Full Heal)"
	})

	# Memory Echo V (Western Ridge)
	add_interactable(Vector2(8 * 32, 12 * 32), {
		"kind": "memory_echo",
		"obj_id": "ms_mem_5",
		"memory_id": "mem_5",
		"prompt_text": "Touch Memory Echo V"
	})

	# Stone Sentinels & Boss: Archivist Sentinel
	add_enemy(Vector2(12 * 32, 15 * 32), {
		"enemy_id": "ms_sent_1",
		"enemy_kind": "stone_sentinel",
		"display_name": "Stone Sentinel",
		"max_hp": 110,
		"move_speed": 48.0,
		"attack_damage": 18,
		"drop_item": "star_iron"
	})
	add_enemy(Vector2(23 * 32, 9 * 32), {
		"enemy_id": "ms_boss_archivist",
		"enemy_kind": "boss_archivist",
		"display_name": "Archivist Sentinel",
		"is_boss": true,
		"max_hp": 240,
		"move_speed": 58.0,
		"attack_damage": 22,
		"aggro_range": 175.0,
		"attack_range": 34.0,
		"drop_item": "archivist_seal",
		"reward_flag": "boss_archivist_defeated",
		"reward_quest": "q_mountain_trial",
		"reward_quest_step": 2
	})

	# Portals: South -> Ashen Forest, North -> Sanctuary
	add_interactable(Vector2(7 * 32, 30 * 32), {
		"kind": "portal",
		"target_region": "ashen_forest",
		"target_spawn": "from_mountains",
		"prompt_text": "Descend to Ashen Forest"
	})
	add_interactable(Vector2(23 * 32, 4 * 32), {
		"kind": "portal",
		"target_region": "sanctuary_last_memory",
		"target_spawn": "from_mountains",
		"required_flag": "boss_archivist_defeated",
		"locked_hint": "The Sanctuary Gate requires defeating the Archivist Sentinel.",
		"quest_id": "q_mountain_trial",
		"quest_step": 3,
		"prompt_text": "Enter Sanctuary of the Last Memory"
	})
