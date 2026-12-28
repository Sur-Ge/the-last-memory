extends RegionBase

func _build_region() -> void:
	map_cols = 48
	map_rows = 34
	TimeWeatherManager.set_region_weather("")
	AudioManager.play_env_loop("waterfall_loop")

	# Lush turquoise-moss valley grass
	fill_ground_noise(1, 0, 4, 201)
	# Pebble shoreline
	paint_rect(12, 6, 26, 22, 4, 1, 4, 202)
	paint_rect(14, 8, 22, 18, 0, 1, 4, 203)

	# Sparkling central river & Sunken Weir lake
	paint_water_band(18, 4, 20, 33, 4)
	paint_water_band(26, 12, 36, 22, 4)
	# Cascading waterfall in north cliff!
	paint_rect(17, 0, 5, 3, 0, 7, 4, 204)
	for wx in range(18, 21):
		for wy in range(1, 5):
			set_ground(wx, wy, 0, 6)

	# Stone & timber bridges
	place_bridge(18, 16, 3, true, true, 4)
	place_bridge(26, 17, 3, true, false, 4)
	# Sunken Weir central island
	paint_rect(29, 14, 6, 6, 8, 1, 4, 205)

	# Western Waterfall Cave Floor
	paint_rect(3, 5, 9, 9, 12, 1, 4, 206)
	paint_path([Vector2i(2, 16), Vector2i(14, 16), Vector2i(24, 16)], 4, 1, 2)
	paint_path([Vector2i(14, 16), Vector2i(10, 10)], 4, 1, 2)
	paint_path([Vector2i(24, 16), Vector2i(24, 4), Vector2i(36, 4)], 8, 1, 2)

	spawn_points["start"] = Vector2(5 * 32, 16 * 32)
	spawn_points["from_forest"] = Vector2(4 * 32, 16 * 32)
	spawn_points["from_village"] = Vector2(36 * 32, 5 * 32)

	# Lush trees & spirit willows
	var rng := RandomNumberGenerator.new()
	rng.seed = 303
	for i in range(44):
		var tx := rng.randi_range(2, 45)
		var ty := rng.randi_range(3, 31)
		if tx >= 17 and tx <= 37 and ty >= 11 and ty <= 23:
			continue
		if tx >= 17 and tx <= 21:
			continue
		if tx <= 12 and ty <= 15:
			continue
		if ty >= 14 and ty <= 18 and tx <= 26:
			continue
		add_tree(Vector2(tx * 32 + 16, ty * 32 + 16), "tree_spirit" if i % 4 == 0 else "tree_oak_lush")

	for i in range(28):
		var fx := rng.randi_range(4, 44)
		var fy := rng.randi_range(5, 30)
		if fx >= 17 and fx <= 22:
			continue
		if fx >= 25 and fx <= 37 and fy >= 11 and fy <= 23:
			continue
		add_prop(Vector2(fx * 32 + 10, fy * 32 + 10), "flowers_blue" if i % 2 == 0 else "flowers_gold", false, 0.0, true)

	# Vesper + Campfire
	add_npc(Vector2(23 * 32, 14 * 32), "vesper", "Vesper, River Warden")
	add_interactable(Vector2(15 * 32, 19 * 32), {"kind": "campfire", "obj_id": "vw_camp"})

	# Cave Star-Iron Ore Veins & Secret Chest
	add_interactable(Vector2(5 * 32, 7 * 32), {"kind": "gather", "obj_id": "vw_ore_1", "reward_item": "star_iron", "reward_count": 1})
	add_interactable(Vector2(9 * 32, 8 * 32), {"kind": "gather", "obj_id": "vw_ore_2", "reward_item": "star_iron", "reward_count": 1})
	add_interactable(Vector2(7 * 32, 6 * 32), {"kind": "chest", "obj_id": "vw_cave_chest", "reward_item": "memory_tonic", "reward_count": 2})

	# Memory Echo II by northern waterfall pool
	add_interactable(Vector2(15 * 32, 6 * 32), {
		"kind": "memory_echo",
		"obj_id": "vw_mem_2",
		"memory_id": "mem_2",
		"prompt_text": "Touch Memory Echo II"
	})

	# Enemies & Boss: Tide Serpent on the Sunken Weir Island
	add_enemy(Vector2(9 * 32, 11 * 32), {
		"enemy_id": "vw_lurker_1",
		"enemy_kind": "tide_lurker",
		"display_name": "Tide Lurker",
		"max_hp": 65,
		"move_speed": 58.0,
		"attack_damage": 12,
		"drop_item": "healing_herb"
	})
	add_enemy(Vector2(32 * 32, 17 * 32), {
		"enemy_id": "vw_boss_serpent",
		"enemy_kind": "boss_tide_serpent",
		"display_name": "Leviathan of the Sunken Weir",
		"is_boss": true,
		"max_hp": 160,
		"move_speed": 64.0,
		"attack_damage": 16,
		"aggro_range": 175.0,
		"attack_range": 34.0,
		"drop_item": "memory_shard",
		"reward_flag": "boss_tide_serpent_defeated",
		"reward_quest": "q_valley_shrine",
		"reward_quest_step": 2
	})

	# Portals: West -> Whispering Forest, North -> Village of the Forgotten
	add_interactable(Vector2(2 * 32, 16 * 32), {
		"kind": "portal",
		"target_region": "whispering_forest",
		"target_spawn": "from_valley",
		"prompt_text": "Return to Whispering Forest"
	})
	add_interactable(Vector2(36 * 32, 3 * 32), {
		"kind": "portal",
		"target_region": "village_forgotten",
		"target_spawn": "from_valley",
		"required_flag": "boss_tide_serpent_defeated",
		"locked_hint": "The Tide Serpent's storm blocks the bridge! Defeat it at the Sunken Weir.",
		"quest_id": "q_valley_shrine",
		"quest_step": 3,
		"prompt_text": "Cross to Village of the Forgotten"
	})
