extends RegionBase

func _build_region() -> void:
	map_cols = 46
	map_rows = 34
	TimeWeatherManager.set_region_weather("mist")
	AudioManager.play_env_loop("")

	# Overgrown cobble village & dirt lanes
	fill_ground_noise(2, 8, 4, 401)
	paint_rect(12, 8, 22, 18, 0, 2, 4, 402)
	paint_path([Vector2i(4, 18), Vector2i(23, 18), Vector2i(42, 18)], 4, 2, 3)
	paint_path([Vector2i(23, 6), Vector2i(23, 28)], 0, 2, 2)

	spawn_points["start"] = Vector2(5 * 32, 18 * 32)
	spawn_points["from_valley"] = Vector2(5 * 32, 18 * 32)
	spawn_points["from_ashen"] = Vector2(42 * 32, 18 * 32)

	# Cottages forming the abandoned village
	add_cottage(Vector2(14 * 32, 12 * 32), true)
	add_cottage(Vector2(30 * 32, 12 * 32), false)
	add_cottage(Vector2(14 * 32, 25 * 32), false)
	add_cottage(Vector2(30 * 32, 25 * 32), false)

	# Bell Tower Square Ruins in North
	for px in [20, 26]:
		for py in [5, 9]:
			add_prop(Vector2(px * 32, py * 32), "ruin_pillar", true, 10.0)
	add_prop(Vector2(23 * 32, 5 * 32), "ancient_statue", true, 12.0)

	# Trees framing village outskirts
	var rng := RandomNumberGenerator.new()
	rng.seed = 444
	for i in range(36):
		var tx := rng.randi_range(2, 43)
		var ty := rng.randi_range(2, 31)
		if tx >= 11 and tx <= 35 and ty >= 4 and ty <= 29:
			continue
		if ty >= 16 and ty <= 20:
			continue
		add_tree(Vector2(tx * 32 + 16, ty * 32 + 16), "tree_oak_small" if i % 2 == 0 else "tree_pine")

	# Mira (by lit cottage), Garret (by south forge), Campfire
	add_npc(Vector2(16 * 32, 14.5 * 32), "mira", "Mira")
	add_npc(Vector2(23 * 32, 26 * 32), "garret", "Garret, Smith")
	add_interactable(Vector2(20 * 32, 19 * 32), {"kind": "campfire", "obj_id": "vf_camp"})

	# Ledger of Names in eastern cottage ruins
	add_interactable(Vector2(33 * 32, 14 * 32), {
		"kind": "document",
		"obj_id": "vf_ledger",
		"doc_id": "ledger_names",
		"reward_item": "ledger_names",
		"prompt_text": "Inspect Village Ledger"
	})

	# Memory Echo III in village square after boss or hidden behind tower
	add_interactable(Vector2(23 * 32, 4 * 32), {
		"kind": "memory_echo",
		"obj_id": "vf_mem_3",
		"memory_id": "mem_3",
		"prompt_text": "Touch Memory Echo III"
	})

	# Supplies chest
	add_interactable(Vector2(12 * 32, 27 * 32), {
		"kind": "chest",
		"obj_id": "vf_chest_1",
		"reward_item": "star_iron",
		"reward_count": 1
	})

	# Hollow Shades & Boss: The Name-Thief at Bell Tower
	add_enemy(Vector2(34 * 32, 21 * 32), {
		"enemy_id": "vf_shade_1",
		"enemy_kind": "hollow_shade",
		"display_name": "Hollow Shade",
		"max_hp": 70,
		"move_speed": 60.0,
		"attack_damage": 14,
		"drop_item": "healing_herb"
	})
	add_enemy(Vector2(23 * 32, 7 * 32), {
		"enemy_id": "vf_boss_thief",
		"enemy_kind": "boss_name_thief",
		"display_name": "The Name-Thief",
		"is_boss": true,
		"max_hp": 195,
		"move_speed": 70.0,
		"attack_damage": 18,
		"aggro_range": 170.0,
		"attack_range": 32.0,
		"drop_item": "bell_clapper",
		"reward_flag": "boss_name_thief_defeated",
		"reward_quest": "q_village_bell",
		"reward_quest_step": 2
	})

	# Portals: West -> Valley of Waters, East -> Ashen Forest
	add_interactable(Vector2(2 * 32, 18 * 32), {
		"kind": "portal",
		"target_region": "valley_of_waters",
		"target_spawn": "from_village",
		"prompt_text": "Return to Valley of Waters"
	})
	add_interactable(Vector2(44 * 32, 18 * 32), {
		"kind": "portal",
		"target_region": "ashen_forest",
		"target_spawn": "from_village",
		"required_flag": "boss_name_thief_defeated",
		"locked_hint": "A veil of stolen names seals the eastern gate. Defeat the Name-Thief first!",
		"prompt_text": "Enter Ashen Forest"
	})
