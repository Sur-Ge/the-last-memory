extends CharacterBody2D
class_name Player

const WALK_SPEED := 92.0
const RUN_SPEED := 146.0
const DODGE_SPEED := 230.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var lantern_light: PointLight2D = $LanternLight
@onready var camera: Camera2D = $Camera2D
@onready var interact_area: Area2D = $InteractArea
@onready var attack_area: Area2D = $AttackArea

var facing_dir: Vector2 = Vector2.DOWN
var facing_key: String = "down"
var is_attacking: bool = false
var is_dodging: bool = false
var is_interacting: bool = false
var invuln_timer: float = 0.0
var step_timer: float = 0.0
var _shake_timer: float = 0.0
var _shake_strength: float = 0.0

var nearby_interactables: Array[Node] = []

func _ready() -> void:
	add_to_group("player")
	sprite.sprite_frames = SpriteSheetHelper.build_elian_frames()
	sprite.play("idle_down")
	sprite.animation_finished.connect(_on_anim_finished)
	interact_area.area_entered.connect(_on_interact_area_entered)
	interact_area.area_exited.connect(_on_interact_area_exited)
	interact_area.body_entered.connect(_on_interact_body_entered)
	interact_area.body_exited.connect(_on_interact_body_exited)

func set_camera_limits(rect: Rect2i) -> void:
	camera.limit_left = rect.position.x
	camera.limit_top = rect.position.y
	camera.limit_right = rect.position.x + rect.size.x
	camera.limit_bottom = rect.position.y + rect.size.y

func _physics_process(delta: float) -> void:
	if invuln_timer > 0.0:
		invuln_timer -= delta
		sprite.modulate.a = 0.65 if int(invuln_timer * 18.0) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0

	if _shake_timer > 0.0:
		_shake_timer -= delta
		camera.offset = Vector2(randf_range(-_shake_strength, _shake_strength), randf_range(-_shake_strength, _shake_strength))
	else:
		camera.offset = Vector2.ZERO

	# Dynamic lantern glow based on time of day & region
	var target_energy := 0.55
	if TimeWeatherManager.is_night() or GameManager.current_region in ["ashen_forest", "sanctuary_last_memory"]:
		target_energy = 1.15
	lantern_light.energy = lerp(lantern_light.energy, target_energy + sin(Time.get_ticks_msec() * 0.005) * 0.06, delta * 3.0)

	if GameManager.in_menu:
		velocity = Vector2.ZERO
		_play_idle()
		return

	# Check action inputs (keyboard + Android touch buttons)
	var want_attack := Input.is_action_just_pressed("attack") or GameManager.touch_attack_pressed
	var want_dodge := Input.is_action_just_pressed("dodge") or GameManager.touch_dodge_pressed
	var want_interact := Input.is_action_just_pressed("interact") or GameManager.touch_interact_pressed
	GameManager.touch_attack_pressed = false
	GameManager.touch_dodge_pressed = false
	GameManager.touch_interact_pressed = false

	if want_interact and not is_attacking and not is_dodging:
		if _try_interact():
			return

	if want_dodge and not is_dodging and not is_attacking and GameManager.stamina >= 22.0:
		_start_dodge()
		return

	if want_attack and not is_attacking and not is_dodging:
		_start_attack()
		return

	if is_dodging:
		velocity = facing_dir.normalized() * DODGE_SPEED
		move_and_slide()
		return

	if is_attacking or is_interacting:
		velocity = velocity.move_toward(Vector2.ZERO, 600.0 * delta)
		move_and_slide()
		return

	# 8-directional movement vector
	var move_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if GameManager.virtual_joystick_vec.length() > 0.15:
		move_vec = GameManager.virtual_joystick_vec

	if move_vec.length() > 1.0:
		move_vec = move_vec.normalized()

	var want_run := (Input.is_action_pressed("run") or GameManager.touch_run_active) and move_vec.length() > 0.2 and GameManager.stamina > 5.0
	var speed := RUN_SPEED if want_run else WALK_SPEED

	if want_run:
		GameManager.stamina = max(0.0, GameManager.stamina - 22.0 * delta)
		GameManager.stats_changed.emit()
	else:
		if GameManager.stamina < GameManager.max_stamina:
			GameManager.stamina = min(GameManager.max_stamina, GameManager.stamina + 26.0 * delta)
			GameManager.stats_changed.emit()

	velocity = move_vec * speed
	move_and_slide()

	if move_vec.length() > 0.12:
		facing_dir = move_vec.normalized()
		_update_facing(move_vec)
		var anim_prefix := "run_" if want_run else "walk_"
		if sprite.animation != anim_prefix + facing_key:
			sprite.play(anim_prefix + facing_key)
		step_timer -= delta
		if step_timer <= 0.0:
			step_timer = 0.26 if want_run else 0.38
			var sfx := "footstep_stone" if GameManager.current_region in ["village_forgotten", "mountains_silence", "sanctuary_last_memory"] else "footstep_grass"
			AudioManager.play_sfx(sfx, 0.12)
	else:
		_play_idle()

func _update_facing(v: Vector2) -> void:
	if abs(v.x) > abs(v.y) * 1.1:
		facing_key = "side"
		sprite.flip_h = v.x < 0
	elif v.y < 0:
		facing_key = "up"
		sprite.flip_h = false
	else:
		facing_key = "down"
		sprite.flip_h = false
	attack_area.position = facing_dir.normalized() * 18.0

func _play_idle() -> void:
	if not is_attacking and not is_dodging and not is_interacting:
		var anim := "idle_" + facing_key
		if sprite.animation != anim:
			sprite.play(anim)

func _start_attack() -> void:
	is_attacking = true
	AudioManager.play_sfx("slash")
	sprite.play("attack_" + facing_key)
	attack_area.position = facing_dir.normalized() * 18.0
	await get_tree().create_timer(0.08).timeout
	if not is_inside_tree():
		return
	for body in attack_area.get_overlapping_bodies():
		if body.has_method("take_damage"):
			var dmg := GameManager.attack_power
			body.take_damage(dmg, facing_dir.normalized())
			shake_camera(2.5, 0.12)

func _start_dodge() -> void:
	is_dodging = true
	invuln_timer = 0.34
	GameManager.stamina = max(0.0, GameManager.stamina - 22.0)
	GameManager.stats_changed.emit()
	AudioManager.play_sfx("dodge")
	sprite.flip_h = facing_dir.x < 0
	sprite.play("dodge")

func _try_interact() -> bool:
	var best := get_closest_interactable()
	if best == null:
		return false
	is_interacting = true
	sprite.play("interact")
	if best.has_method("interact"):
		best.interact(self)
	return true

func get_closest_interactable() -> Node:
	var best: Node = null
	var best_d := 999999.0
	for n in nearby_interactables:
		if not is_instance_valid(n):
			continue
		if n.has_method("can_interact") and not n.can_interact():
			continue
		var d := global_position.distance_to(n.global_position)
		if d < best_d:
			best_d = d
			best = n
	return best

func get_interact_prompt() -> String:
	var best := get_closest_interactable()
	if best and best.has_method("get_prompt"):
		return best.get_prompt()
	return ""

func take_damage(amount: int, knock_dir: Vector2 = Vector2.ZERO) -> void:
	if invuln_timer > 0.0 or GameManager.in_menu:
		return
	invuln_timer = 0.85
	AudioManager.play_sfx("hit_player")
	shake_camera(4.0, 0.18)
	velocity = knock_dir * 120.0
	sprite.play("hurt")
	GameManager.damage_player(amount)

func shake_camera(strength: float, duration: float) -> void:
	_shake_strength = strength
	_shake_timer = duration

func _on_anim_finished() -> void:
	if sprite.animation.begins_with("attack"):
		is_attacking = false
	elif sprite.animation == "dodge":
		is_dodging = false
	elif sprite.animation == "interact":
		is_interacting = false
	elif sprite.animation == "hurt":
		is_attacking = false
		is_dodging = false
		is_interacting = false

func _on_interact_area_entered(area: Area2D) -> void:
	var p := area.get_parent()
	if p and p.has_method("interact") and not nearby_interactables.has(p):
		nearby_interactables.append(p)
	elif area.has_method("interact") and not nearby_interactables.has(area):
		nearby_interactables.append(area)

func _on_interact_area_exited(area: Area2D) -> void:
	var p := area.get_parent()
	nearby_interactables.erase(p)
	nearby_interactables.erase(area)

func _on_interact_body_entered(body: Node2D) -> void:
	if body != self and body.has_method("interact") and not nearby_interactables.has(body):
		nearby_interactables.append(body)

func _on_interact_body_exited(body: Node2D) -> void:
	nearby_interactables.erase(body)
