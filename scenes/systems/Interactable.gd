extends Node2D
class_name Interactable

signal campfire_opened(campfire_node: Node2D)

@export var obj_id: String = ""
@export_enum("campfire", "chest", "memory_echo", "gather", "document", "portal", "shrine") var kind: String = "campfire"
@export var prompt_text: String = "Interact"

# Item / Quest / Lore fields
@export var reward_item: String = ""
@export var reward_count: int = 1
@export var memory_id: String = ""
@export var doc_id: String = ""
@export var set_flag_name: String = ""
@export var quest_id: String = ""
@export var quest_step: int = 0

# Portal fields
@export var target_region: String = ""
@export var target_spawn: String = "start"
@export var required_flag: String = ""
@export var locked_hint: String = "The path ahead is sealed."

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var light: PointLight2D = $PointLight2D

var _used: bool = false

func _ready() -> void:
	add_to_group("interactables")
	if obj_id != "" and GameManager.is_collected(obj_id):
		_used = true

	match kind:
		"campfire":
			sprite.visible = false
			anim_sprite.visible = true
			anim_sprite.sprite_frames = SpriteSheetHelper.build_simple_frames(
				"res://assets/sprites/environment/campfire_sheet.png", "burn", 4, 32, 32, 7.0, true
			)
			anim_sprite.play("burn")
			light.enabled = true
			light.color = Color(1.0, 0.72, 0.35)
			light.texture_scale = 1.6
			if prompt_text == "Interact":
				prompt_text = "Rest at Campfire"
		"memory_echo":
			if _used:
				queue_free()
				return
			sprite.visible = false
			anim_sprite.visible = true
			anim_sprite.sprite_frames = SpriteSheetHelper.build_simple_frames(
				"res://assets/sprites/environment/memory_crystal_sheet.png", "float", 4, 32, 48, 5.5, true
			)
			anim_sprite.play("float")
			light.enabled = true
			light.color = Color(0.55, 0.92, 1.0)
			light.texture_scale = 1.1
			if prompt_text == "Interact":
				prompt_text = "Touch Memory Echo"
		"chest":
			anim_sprite.visible = false
			sprite.visible = true
			var tex: Texture2D = load("res://assets/sprites/environment/chest_sheet.png")
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(32 if _used else 0, 0, 32, 32)
			sprite.texture = at
			light.enabled = false
			if prompt_text == "Interact":
				prompt_text = "Open Chest"
		"gather":
			if _used:
				queue_free()
				return
			anim_sprite.visible = false
			sprite.visible = true
			light.enabled = false
			if reward_item == "healing_herb":
				sprite.texture = load("res://assets/sprites/environment/healing_herb.png")
				prompt_text = "Gather Silverleaf Herb"
			elif reward_item == "star_iron":
				sprite.texture = load("res://assets/sprites/environment/ore_vein.png")
				prompt_text = "Mine Star-Iron Ore"
			else:
				sprite.texture = load("res://assets/sprites/environment/berry_bush.png")
				prompt_text = "Pick Sunlit Berries"
		"document":
			anim_sprite.visible = false
			sprite.visible = true
			sprite.texture = load("res://assets/sprites/environment/letter_prop.png")
			light.enabled = true
			light.color = Color(1.0, 0.92, 0.65)
			light.texture_scale = 0.5
			if prompt_text == "Interact":
				prompt_text = "Read Document"
		"portal":
			anim_sprite.visible = false
			sprite.visible = true
			sprite.texture = load("res://assets/sprites/ui/icon_shard.png")
			sprite.modulate = Color(0.7, 0.95, 1.0, 0.85)
			light.enabled = true
			light.color = Color(0.6, 0.9, 1.0)
			light.texture_scale = 0.9
		"shrine":
			anim_sprite.visible = false
			sprite.visible = true
			sprite.texture = load("res://assets/sprites/environment/ancient_statue.png")
			light.enabled = true
			light.color = Color(0.6, 0.9, 1.0)
			light.texture_scale = 1.2

func _process(_delta: float) -> void:
	if kind == "campfire" and light.enabled:
		light.energy = 1.15 + sin(Time.get_ticks_msec() * 0.011 + position.x) * 0.14
	elif kind == "portal":
		sprite.position.y = -4.0 + sin(Time.get_ticks_msec() * 0.004) * 3.0

func can_interact() -> bool:
	if kind in ["chest", "memory_echo", "gather"] and _used:
		return false
	return true

func get_prompt() -> String:
	return prompt_text

func interact(player: Node2D) -> void:
	match kind:
		"campfire":
			GameManager.last_campfire_region = GameManager.current_region
			GameManager.last_campfire_pos = player.global_position
			campfire_opened.emit(self)
		"chest":
			if _used:
				return
			_used = true
			if obj_id != "":
				GameManager.mark_collected(obj_id)
			AudioManager.play_sfx("chest_open")
			var at := sprite.texture as AtlasTexture
			if at:
				at.region = Rect2(32, 0, 32, 32)
			if reward_item != "":
				InventoryManager.add_item(reward_item, reward_count)
			if set_flag_name != "":
				GameManager.set_flag(set_flag_name, true)
			if quest_id != "":
				QuestManager.advance_quest(quest_id, quest_step)
			SaveManager.save_game()
		"memory_echo":
			if _used:
				return
			_used = true
			if obj_id != "":
				GameManager.mark_collected(obj_id)
			if memory_id != "":
				GameManager.unlock_memory(memory_id)
			if reward_item != "":
				InventoryManager.add_item(reward_item, reward_count)
			if quest_id != "":
				QuestManager.advance_quest(quest_id, quest_step)
			queue_free()
		"gather":
			if _used:
				return
			_used = true
			if obj_id != "":
				GameManager.mark_collected(obj_id)
			AudioManager.play_sfx("pickup")
			if reward_item != "":
				InventoryManager.add_item(reward_item, reward_count)
			queue_free()
		"document":
			if reward_item != "" and not _used:
				_used = true
				if obj_id != "":
					GameManager.mark_collected(obj_id)
				InventoryManager.add_item(reward_item, 1)
			if set_flag_name != "":
				GameManager.set_flag(set_flag_name, true)
			if quest_id != "":
				QuestManager.advance_quest(quest_id, quest_step)
			if doc_id != "":
				DialogueManager.open_document(doc_id)
		"portal":
			if required_flag != "" and not GameManager.get_flag(required_flag):
				GameManager.notify(locked_hint)
				return
			if quest_id != "":
				QuestManager.advance_quest(quest_id, quest_step)
			GameManager.change_region(target_region, target_spawn)
		"shrine":
			AudioManager.play_sfx("heal")
			GameManager.heal_player(GameManager.max_hp)
			GameManager.stamina = GameManager.max_stamina
			GameManager.stats_changed.emit()
			GameManager.notify("Sanctuary Shrine restores your spirit.")
			if doc_id != "":
				DialogueManager.open_document(doc_id)
