extends RegionBase

func _build_region() -> void:
	map_cols = 40
	map_rows = 32
	TimeWeatherManager.set_region_weather("mist")
	AudioManager.play_env_loop("")
	QuestManager.complete_quest("q_mountain_trial")
	QuestManager.start_quest("q_last_memory", true)

	# Astral water surrounding an ancient Sanctuary Marble Bridge & Grand Hall
	fill_ground_noise(5, 8, 1, 701)
	paint_water_band(0, 0, 39, 31, 8)
	# Southern Marble Entry Terrace
	paint_rect(15, 22, 10, 7, 12, 4, 4, 702)
	# Stone Bridge connecting to the Sanctuary Dais
	place_bridge(19, 16, 6, false, true, 8)
	# Grand Marble Sanctuary Dais
	paint_rect(11, 4, 18, 13, 12, 4, 4, 703)
	paint_rect(15, 7, 10, 7, 8, 4, 1, 704)

	spawn_points["start"] = Vector2(20 * 32, 26 * 32)
	spawn_points["from_mountains"] = Vector2(20 * 32, 26 * 32)

	# Marble colonnade & spirit trees
	for px in [12, 27]:
		for py in [5, 10, 15]:
			add_prop(Vector2(px * 32, py * 32), "ruin_pillar", true, 10.0)
	add_prop(Vector2(14 * 32, 6 * 32), "ancient_statue", true, 12.0)
	add_prop(Vector2(25 * 32, 6 * 32), "ancient_statue", true, 12.0)
	add_tree(Vector2(16 * 32, 24 * 32), "tree_spirit")
	add_tree(Vector2(23 * 32, 24 * 32), "tree_spirit")

	# Final Campfire & Memory Echo VI ("Her Name")
	add_interactable(Vector2(17 * 32, 26 * 32), {"kind": "campfire", "obj_id": "sanctuary_camp"})
	add_interactable(Vector2(20 * 32, 20 * 32), {
		"kind": "memory_echo",
		"obj_id": "slm_mem_6",
		"memory_id": "mem_6",
		"prompt_text": "Touch Memory Echo VI"
	})

	# Supply Chest before final encounter
	add_interactable(Vector2(23 * 32, 26 * 32), {
		"kind": "chest",
		"obj_id": "slm_chest",
		"reward_item": "memory_tonic",
		"reward_count": 3
	})

	# Lyra at the center of the Sanctuary Seal
	add_npc(Vector2(20 * 32, 9 * 32), "lyra", "Lyra")

	# Final Boss: The Hollow Silence (activates when Elian speaks with Lyra!)
	add_enemy(Vector2(20 * 32, 12 * 32), {
		"enemy_id": "slm_boss_silence",
		"enemy_kind": "boss_hollow_silence",
		"display_name": "The Hollow Silence",
		"is_boss": true,
		"active_initially": GameManager.get_flag("trigger_final_boss"),
		"max_hp": 310,
		"move_speed": 68.0,
		"attack_damage": 24,
		"aggro_range": 260.0,
		"attack_range": 42.0,
		"drop_item": "memory_shard",
		"reward_flag": "boss_hollow_silence_defeated",
		"reward_quest": "q_last_memory",
		"reward_quest_step": 2
	})

	# Return portal to Mountains
	add_interactable(Vector2(20 * 32, 28 * 32), {
		"kind": "portal",
		"target_region": "mountains_silence",
		"target_spawn": "from_sanctuary",
		"prompt_text": "Return to Mountains of Silence"
	})
