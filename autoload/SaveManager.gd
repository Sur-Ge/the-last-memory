extends Node

const SAVE_PATH := "user://save_slot_0.json"
const SETTINGS_PATH := "user://settings.json"

var touch_joystick_dynamic: bool = true

func _ready() -> void:
	load_settings()

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_game() -> void:
	if not GameManager.in_game:
		return
	var p := GameManager.get_player()
	var pos := p.global_position if p != null else GameManager.last_campfire_pos
	var data := {
		"version": 1,
		"region": GameManager.current_region,
		"px": pos.x,
		"py": pos.y,
		"hp": GameManager.hp,
		"max_hp": GameManager.max_hp,
		"attack_power": GameManager.attack_power,
		"last_campfire_region": GameManager.last_campfire_region,
		"lcf_x": GameManager.last_campfire_pos.x,
		"lcf_y": GameManager.last_campfire_pos.y,
		"visited_regions": GameManager.visited_regions,
		"unlocked_memories": GameManager.unlocked_memories,
		"collected_ids": GameManager.collected_ids,
		"flags": GameManager.flags,
		"relationships": GameManager.relationships,
		"playtime": GameManager.playtime_seconds,
		"hour": TimeWeatherManager.hour,
		"weather": TimeWeatherManager.weather,
		"inventory": InventoryManager.serialize(),
		"quests": QuestManager.serialize(),
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))
		f.close()

func load_game() -> bool:
	if not has_save():
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = parsed

	GameManager.max_hp = int(d.get("max_hp", 100))
	GameManager.hp = int(d.get("hp", 100))
	GameManager.stamina = GameManager.max_stamina
	GameManager.attack_power = int(d.get("attack_power", 20))
	GameManager.last_campfire_region = str(d.get("last_campfire_region", "whispering_forest"))
	GameManager.last_campfire_pos = Vector2(float(d.get("lcf_x", 360.0)), float(d.get("lcf_y", 420.0)))

	GameManager.visited_regions.clear()
	for r in d.get("visited_regions", ["whispering_forest"]):
		GameManager.visited_regions.append(str(r))

	GameManager.unlocked_memories.clear()
	for m in d.get("unlocked_memories", []):
		GameManager.unlocked_memories.append(str(m))

	GameManager.collected_ids = d.get("collected_ids", {}).duplicate()
	GameManager.flags = d.get("flags", {}).duplicate()
	GameManager.relationships = d.get("relationships", {}).duplicate()
	GameManager.playtime_seconds = float(d.get("playtime", 0.0))

	TimeWeatherManager.hour = float(d.get("hour", 8.5))
	TimeWeatherManager.set_weather(str(d.get("weather", "clear")))

	InventoryManager.deserialize(d.get("inventory", {}))
	QuestManager.deserialize(d.get("quests", {}))

	GameManager.loaded_player_pos = Vector2(float(d.get("px", 320.0)), float(d.get("py", 440.0)))
	GameManager.use_loaded_pos = true
	GameManager.in_game = true
	GameManager.in_menu = false
	GameManager.change_region(str(d.get("region", "whispering_forest")), "", false)
	return true

func save_settings() -> void:
	var data := {
		"music_volume": AudioManager.music_volume,
		"sfx_volume": AudioManager.sfx_volume,
		"dynamic_joystick": touch_joystick_dynamic,
	}
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if not f:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		AudioManager.set_volumes(
			float(parsed.get("music_volume", 0.8)),
			float(parsed.get("sfx_volume", 0.85))
		)
		touch_joystick_dynamic = bool(parsed.get("dynamic_joystick", true))
