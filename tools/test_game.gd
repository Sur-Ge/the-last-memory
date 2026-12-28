extends SceneTree

func _init() -> void:
	print("=== THE LAST MEMORY: AUTOMATED VERIFICATION ===")
	call_deferred("_run_tests")

func _run_tests() -> void:
	var gm = root.get_node("GameManager")
	var sm = root.get_node("SaveManager")
	var im = root.get_node("InventoryManager")
	var qm = root.get_node("QuestManager")
	var dm = root.get_node("DialogueManager")

	# 1. Start New Game
	gm.start_new_game()
	await process_frame
	await process_frame
	await process_frame

	assert(gm.current_region == "whispering_forest", "Expected whispering_forest")
	assert(im.has_item("letter_elian"), "Expected starter letter")
	assert(qm.is_active("q_awakening"), "Expected q_awakening active")
	print("[PASS] New Game & Whispering Forest loaded")

	# 2. Test Save & Load
	im.add_item("healing_herb", 2, true)
	im.add_item("forest_berry", 1, true)
	assert(im.craft_tonic(), "Should craft Lantern Brew")
	assert(im.has_item("memory_tonic"), "Should have memory_tonic")
	gm.unlock_memory("mem_1")
	sm.save_game()
	assert(sm.has_save(), "Save file should exist")

	gm.hp = 40
	assert(sm.load_game(), "Should load saved game")
	await process_frame
	await process_frame
	assert(gm.hp == 100, "HP should restore to saved 100")
	assert(gm.unlocked_memories.has("mem_1"), "Memory 1 should persist")
	print("[PASS] Save/Load & Crafting verified")

	# 3. Visit and validate all 6 regions
	var regions := [
		"whispering_forest",
		"valley_of_waters",
		"village_forgotten",
		"ashen_forest",
		"mountains_silence",
		"sanctuary_last_memory"
	]
	for rid in regions:
		var info: Dictionary = StoryData.REGION_INFO[rid]
		var ps := load(info["scene"]) as PackedScene
		assert(ps != null, "Failed to load region scene: " + rid)
		var inst := ps.instantiate()
		root.add_child(inst)
		await process_frame
		var p := inst.get_node_or_null("YSort") # region uses ysort_root inside script
		var players := get_nodes_in_group("player")
		assert(players.size() > 0, "Player missing in " + rid)
		var enemies := get_nodes_in_group("enemies")
		print("[PASS] Region '%s' instantiated (enemies=%d)" % [rid, enemies.size()])
		inst.queue_free()
		await process_frame

	# 4. Validate DialogueScripts for all 6 NPCs & True Ending availability
	gm.unlocked_memories.assign(["mem_1", "mem_2", "mem_3", "mem_4", "mem_5"])
	gm.set_flag("choice_soren_spared", true)
	gm.set_flag("boss_hollow_silence_defeated", true)
	for npc_id in ["bram", "vesper", "mira", "garret", "soren", "lyra"]:
		var d := DialogueScripts.get_npc_dialogue(npc_id, gm)
		assert(not d.is_empty(), "Dialogue empty for " + npc_id)
	var lyra_d := DialogueScripts.get_npc_dialogue("lyra", gm)
	var choices: Array = lyra_d["nodes"]["start"]["choices"]
	assert(choices.size() == 3, "Expected all 3 ending choices unlocked for True Ending path")
	print("[PASS] All NPC dialogues & 3 ending branches verified")

	print("=== ALL AUTOMATED TESTS PASSED ===")
	quit(0)
