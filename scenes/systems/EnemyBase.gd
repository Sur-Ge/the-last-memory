extends CharacterBody2D
class_name EnemyBase

signal boss_hp_changed(boss_name: String, hp: int, max_hp: int)
signal enemy_defeated(enemy_id: String)

@export var enemy_id: String = ""
@export var enemy_kind: String = "briar_stalker"
@export var display_name: String = "Briar Stalker"
@export var is_boss: bool = false
@export var max_hp: int = 55
@export var move_speed: float = 52.0
@export var attack_damage: int = 12
@export var aggro_range: float = 155.0
@export var attack_range: float = 28.0
@export var drop_item: String = "forest_berry"
@export var reward_flag: String = ""
@export var reward_quest: String = ""
@export var reward_quest_step: int = 0
@export var active_initially: bool = true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $HitboxArea
@onready var hp_bar_bg: ColorRect = $HPBarBG
@onready var hp_bar_fill: ColorRect = $HPBarBG/Fill

var hp: int = 55
var spawn_pos: Vector2
var patrol_target: Vector2
var patrol_timer: float = 0.0
var state: String = "idle"  # idle, patrol, chase, windup, attack, hurt, dead
var attack_cooldown: float = 0.0
var windup_timer: float = 0.0
var special_timer: float = 3.5
var _boss_music_started: bool = false
var _cell_size: int = 48

func _ready() -> void:
	add_to_group("enemies")
	if enemy_id != "" and GameManager.get_flag(enemy_id + "_defeated"):
		queue_free()
		return
	if is_boss and reward_flag != "" and GameManager.get_flag(reward_flag):
		queue_free()
		return

	if enemy_kind == "boss_hollow_silence":
		_cell_size = 96
	elif enemy_kind.begins_with("boss_"):
		_cell_size = 64
	else:
		_cell_size = 48

	hp = max_hp
	spawn_pos = global_position
	patrol_target = spawn_pos
	sprite.sprite_frames = SpriteSheetHelper.build_enemy_frames(enemy_kind, _cell_size)
	sprite.play("idle")
	sprite.animation_finished.connect(_on_anim_finished)
	hitbox.body_entered.connect(_on_hitbox_body_entered)

	if not active_initially:
		visible = false
		set_physics_process(false)
		$CollisionShape2D.set_deferred("disabled", true)

	_update_hp_bar()

func activate_boss() -> void:
	active_initially = true
	visible = true
	set_physics_process(true)
	$CollisionShape2D.set_deferred("disabled", false)
	if is_boss:
		AudioManager.play_sfx("boss_roar")
		AudioManager.play_music("boss_theme")
		_boss_music_started = true
		boss_hp_changed.emit(display_name, hp, max_hp)

func _physics_process(delta: float) -> void:
	if state == "dead" or GameManager.in_menu:
		return

	if attack_cooldown > 0.0:
		attack_cooldown -= delta

	var player := GameManager.get_player()
	if player == null:
		return

	var dist := global_position.distance_to(player.global_position)
	var dir := (player.global_position - global_position).normalized()

	if is_boss and dist < aggro_range and not _boss_music_started:
		_boss_music_started = true
		AudioManager.play_sfx("boss_roar")
		AudioManager.play_music("boss_theme")
		boss_hp_changed.emit(display_name, hp, max_hp)

	if state == "hurt":
		velocity = velocity.move_toward(Vector2.ZERO, 300.0 * delta)
		move_and_slide()
		return

	if state == "windup":
		windup_timer -= delta
		velocity = Vector2.ZERO
		sprite.modulate = Color(1.4, 0.9, 1.4) if int(windup_timer * 20.0) % 2 == 0 else Color.WHITE
		if windup_timer <= 0.0:
			sprite.modulate = Color.WHITE
			_execute_attack(dir)
		return

	if state == "attack":
		move_and_slide()
		return

	# Boss radial void-orb special attack
	if is_boss and dist < aggro_range:
		special_timer -= delta
		if special_timer <= 0.0:
			special_timer = 3.2 if hp > max_hp / 2 else 2.1
			_fire_boss_orbs(player.global_position)

	# Ranged ash_wraith orb
	if enemy_kind == "ash_wraith" and dist < 130.0 and dist > 45.0 and attack_cooldown <= 0.0:
		attack_cooldown = 2.6
		_spawn_orb(dir, 115.0)

	if dist < aggro_range:
		sprite.flip_h = dir.x < 0
		if dist <= attack_range and attack_cooldown <= 0.0:
			state = "windup"
			windup_timer = 0.35 if not is_boss else 0.42
			sprite.play("idle")
		else:
			state = "chase"
			var spd := move_speed * (1.28 if (is_boss and hp <= max_hp / 2) else 1.0)
			velocity = dir * spd
			if sprite.animation != "move":
				sprite.play("move")
			move_and_slide()
	else:
		# Patrol around spawn
		patrol_timer -= delta
		if patrol_timer <= 0.0:
			patrol_timer = randf_range(2.0, 4.2)
			patrol_target = spawn_pos + Vector2(randf_range(-42, 42), randf_range(-42, 42))
		var pdir := patrol_target - global_position
		if pdir.length() > 6.0:
			velocity = pdir.normalized() * (move_speed * 0.55)
			sprite.flip_h = velocity.x < 0
			if sprite.animation != "move":
				sprite.play("move")
			move_and_slide()
		else:
			velocity = Vector2.ZERO
			if sprite.animation != "idle":
				sprite.play("idle")

func _execute_attack(dir: Vector2) -> void:
	state = "attack"
	attack_cooldown = 1.25 if not is_boss else 1.0
	velocity = dir * (150.0 if not is_boss else 195.0)
	sprite.flip_h = dir.x < 0
	sprite.play("attack")
	await get_tree().create_timer(0.14).timeout
	if state == "dead" or not is_inside_tree():
		return
	for b in hitbox.get_overlapping_bodies():
		if b.is_in_group("player") and b.has_method("take_damage"):
			b.take_damage(attack_damage, dir)

func _fire_boss_orbs(target_pos: Vector2) -> void:
	var base_dir := (target_pos - global_position).normalized()
	var count := 5 if hp <= max_hp / 2 else 3
	var spread := 0.45
	for i in range(count):
		var angle := (i - (count - 1) / 2.0) * spread
		_spawn_orb(base_dir.rotated(angle), 135.0)

func _spawn_orb(dir: Vector2, speed: float) -> void:
	var orb := Area2D.new()
	orb.collision_layer = 0
	orb.collision_mask = 2
	var col := CollisionShape2D.new()
	var cs := CircleShape2D.new()
	cs.radius = 5.0
	col.shape = cs
	orb.add_child(col)

	var vis := ColorRect.new()
	vis.size = Vector2(8, 8)
	vis.position = Vector2(-4, -4)
	vis.color = Color(0.65, 0.92, 1.0, 0.95) if is_boss else Color(1.0, 0.55, 0.25, 0.95)
	orb.add_child(vis)

	get_parent().add_child(orb)
	orb.global_position = global_position + dir * 14.0

	var life := 2.4
	var dmg: int = maxi(8, attack_damage - 3)
	orb.body_entered.connect(func(b):
		if b.is_in_group("player") and b.has_method("take_damage"):
			b.take_damage(dmg, dir)
			orb.queue_free()
	)
	var timer := get_tree().create_timer(life)
	timer.timeout.connect(func():
		if is_instance_valid(orb):
			orb.queue_free()
	)
	var move_script := GDScript.new()
	move_script.source_code = "extends Area2D\nvar vel = Vector2.ZERO\nfunc _physics_process(d):\n\tposition += vel * d\n"
	move_script.reload()
	orb.set_script(move_script)
	orb.set("vel", dir * speed)

func take_damage(amount: int, knock_dir: Vector2) -> void:
	if state == "dead":
		return
	hp -= amount
	AudioManager.play_sfx("hit_enemy")
	_update_hp_bar()
	if is_boss:
		boss_hp_changed.emit(display_name, max(0, hp), max_hp)
	if hp <= 0:
		_die()
		return
	state = "hurt"
	velocity = knock_dir * (95.0 if not is_boss else 45.0)
	sprite.play("hurt")

func _die() -> void:
	state = "dead"
	velocity = Vector2.ZERO
	$CollisionShape2D.set_deferred("disabled", true)
	hp_bar_bg.visible = false
	sprite.play("death")
	if enemy_id != "":
		GameManager.set_flag(enemy_id + "_defeated", true)
	if reward_flag != "":
		GameManager.set_flag(reward_flag, true)
	if reward_quest != "":
		QuestManager.advance_quest(reward_quest, reward_quest_step)
	if drop_item != "":
		InventoryManager.add_item(drop_item, 1)
	if is_boss:
		boss_hp_changed.emit(display_name, 0, max_hp)
		var r_info: Dictionary = StoryData.REGION_INFO.get(GameManager.current_region, {})
		AudioManager.play_music(r_info.get("music", "forest_ambient"))
		GameManager.notify("%s Defeated!" % display_name)
		SaveManager.save_game()
	enemy_defeated.emit(enemy_id)
	await get_tree().create_timer(0.8).timeout
	queue_free()

func _update_hp_bar() -> void:
	if is_boss:
		hp_bar_bg.visible = false
		return
	hp_bar_bg.visible = hp < max_hp
	hp_bar_fill.size.x = 22.0 * clamp(float(hp) / float(max(1, max_hp)), 0.0, 1.0)

func _on_anim_finished() -> void:
	if state in ["attack", "hurt"]:
		state = "chase"

func _on_hitbox_body_entered(body: Node2D) -> void:
	if state == "attack" and body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(attack_damage, (body.global_position - global_position).normalized())
