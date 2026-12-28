extends Node

signal stats_changed
signal notification_pushed(text: String)
signal region_loaded(region_id: String)
signal memory_unlocked(memory_id: String)
signal ending_requested(ending_id: String)

var in_game: bool = false
var in_menu: bool = false

var max_hp: int = 100
var hp: int = 100
var max_stamina: float = 100.0
var stamina: float = 100.0
var attack_power: int = 20

var current_region: String = "whispering_forest"
var pending_spawn_tag: String = "start"
var last_campfire_region: String = "whispering_forest"
var last_campfire_pos: Vector2 = Vector2(320, 440)
var loaded_player_pos: Vector2 = Vector2.ZERO
var use_loaded_pos: bool = false

var visited_regions: Array[String] = ["whispering_forest"]
var unlocked_memories: Array[String] = []
var collected_ids: Dictionary = {}
var flags: Dictionary = {}
var relationships: Dictionary = {"bram": 0, "vesper": 0, "mira": 0, "garret": 0, "soren": 0, "lyra": 0}
var playtime_seconds: float = 0.0

var virtual_joystick_vec: Vector2 = Vector2.ZERO
var touch_run_active: bool = false
var touch_attack_pressed: bool = false
var touch_interact_pressed: bool = false
var touch_dodge_pressed: bool = false

var _fade_layer: CanvasLayer
var _fade_rect: ColorRect
var _transitioning: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_fade_overlay()

func _setup_fade_overlay() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	add_child(_fade_layer)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.03, 0.04, 0.07, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_layer.add_child(_fade_rect)

func _process(delta: float) -> void:
	if in_game and not in_menu:
		playtime_seconds += delta

func start_new_game() -> void:
	max_hp = 100
	hp = 100
	max_stamina = 100.0
	stamina = 100.0
	attack_power = 20
	current_region = "whispering_forest"
	pending_spawn_tag = "start"
	last_campfire_region = "whispering_forest"
	last_campfire_pos = Vector2(360, 420)
	use_loaded_pos = false
	visited_regions = ["whispering_forest"]
	unlocked_memories = []
	collected_ids.clear()
	flags.clear()
	relationships = {"bram": 0, "vesper": 0, "mira": 0, "garret": 0, "soren": 0, "lyra": 0}
	playtime_seconds = 0.0
	TimeWeatherManager.hour = 8.5
	InventoryManager.reset()
	QuestManager.reset()
	in_game = true
	in_menu = false
	change_region("whispering_forest", "start", false)
	# Auto-open Elian's initial letter shortly after waking
	get_tree().create_timer(0.8).timeout.connect(func():
		if in_game and not get_flag("intro_letter_read"):
			set_flag("intro_letter_read", true)
			DialogueManager.open_document("letter_elian")
	)

func notify(text: String) -> void:
	notification_pushed.emit(text)

func set_flag(key: String, value: Variant = true) -> void:
	flags[key] = value

func get_flag(key: String, default_val: Variant = false) -> Variant:
	return flags.get(key, default_val)

func add_relationship(npc_id: String, delta: int) -> void:
	relationships[npc_id] = int(relationships.get(npc_id, 0)) + delta

func mark_collected(obj_id: String) -> void:
	collected_ids[obj_id] = true

func is_collected(obj_id: String) -> bool:
	return bool(collected_ids.get(obj_id, false))

func unlock_memory(memory_id: String) -> void:
	if not unlocked_memories.has(memory_id):
		unlocked_memories.append(memory_id)
		AudioManager.play_sfx("memory_unlock")
		memory_unlocked.emit(memory_id)
		SaveManager.save_game()

func heal_player(amount: int) -> void:
	hp = clamp(hp + amount, 0, max_hp)
	stats_changed.emit()

func damage_player(amount: int) -> void:
	hp = max(0, hp - amount)
	stats_changed.emit()
	if hp <= 0:
		_on_player_defeated()

func _on_player_defeated() -> void:
	notify("Your lantern flickers... Awakening at the last safe ember.")
	hp = max_hp
	stamina = max_stamina
	stats_changed.emit()
	use_loaded_pos = true
	loaded_player_pos = last_campfire_pos
	change_region(last_campfire_region, "", false)

func change_region(region_id: String, spawn_tag: String = "start", auto_save: bool = true) -> void:
	if _transitioning:
		return
	var info: Dictionary = StoryData.REGION_INFO.get(region_id, {})
	var scene_path: String = info.get("scene", "")
	if scene_path == "":
		return
	_transitioning = true
	current_region = region_id
	pending_spawn_tag = spawn_tag
	if not visited_regions.has(region_id):
		visited_regions.append(region_id)

	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", 1.0, 0.35)
	await tween.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	await get_tree().process_frame

	AudioManager.play_music(info.get("music", "forest_ambient"))
	region_loaded.emit(region_id)
	if auto_save:
		SaveManager.save_game()

	var tween2 := create_tween()
	tween2.tween_property(_fade_rect, "color:a", 0.0, 0.45)
	await tween2.finished
	_transitioning = false
	notify(info.get("title", region_id))

func trigger_ending(ending_id: String) -> void:
	set_flag("ending_id", ending_id)
	SaveManager.save_game()
	ending_requested.emit(ending_id)

func get_player() -> Node2D:
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0] as Node2D
	return null
