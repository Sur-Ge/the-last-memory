extends StaticBody2D
class_name NPC

@export var npc_id: String = "bram"
@export var display_name: String = "Elder Bram"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var marker_label: Label = $MarkerLabel

func _ready() -> void:
	add_to_group("npcs")
	sprite.sprite_frames = SpriteSheetHelper.build_npc_frames(npc_id)
	sprite.play("idle")

func _process(_delta: float) -> void:
	var p := GameManager.get_player()
	if p and global_position.distance_to(p.global_position) < 90.0:
		sprite.flip_h = p.global_position.x < global_position.x
	marker_label.position.y = -38.0 + sin(Time.get_ticks_msec() * 0.005) * 2.0

func get_prompt() -> String:
	return "Talk to " + display_name

func interact(_player: Node2D) -> void:
	sprite.play("interact")
	DialogueManager.start_npc_dialogue(npc_id)
	await sprite.animation_finished
	if is_inside_tree():
		sprite.play("idle")
