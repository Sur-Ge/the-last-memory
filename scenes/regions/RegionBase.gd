extends Node2D
class_name RegionBase

const TILE_SIZE := 32

var map_cols: int = 44
var map_rows: int = 32

var ground_layer: TileMapLayer
var overlay_layer: TileMapLayer
var ysort_root: Node2D
var player: Player
var hud: CanvasLayer
var weather_overlay: Node2D
var spawn_points: Dictionary = {}

var _wind_shader: Shader
var _tile_set: TileSet

func _ready() -> void:
	_wind_shader = load("res://assets/shaders/wind_sway.gdshader")
	_tile_set = _build_tileset()

	ground_layer = TileMapLayer.new()
	ground_layer.tile_set = _tile_set
	ground_layer.z_index = -2
	add_child(ground_layer)

	overlay_layer = TileMapLayer.new()
	overlay_layer.tile_set = _tile_set
	overlay_layer.z_index = -1
	add_child(overlay_layer)

	ysort_root = Node2D.new()
	ysort_root.y_sort_enabled = true
	add_child(ysort_root)

	_build_region()
	_build_world_bounds()

	weather_overlay = preload("res://scenes/systems/WeatherOverlay.tscn").instantiate()
	add_child(weather_overlay)

	player = preload("res://scenes/systems/Player.tscn").instantiate()
	ysort_root.add_child(player)
	player.set_camera_limits(Rect2i(0, 0, map_cols * TILE_SIZE, map_rows * TILE_SIZE))

	if GameManager.use_loaded_pos:
		player.global_position = GameManager.loaded_player_pos
		GameManager.use_loaded_pos = false
	elif spawn_points.has(GameManager.pending_spawn_tag):
		player.global_position = spawn_points[GameManager.pending_spawn_tag]
	elif spawn_points.has("start"):
		player.global_position = spawn_points["start"]
	else:
		player.global_position = Vector2(200, 200)

	hud = preload("res://scenes/ui/HUD.tscn").instantiate()
	add_child(hud)
	hud.bind_region_nodes()

func _build_region() -> void:
	# Override in each region script
	pass

func _build_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)

	var src := TileSetAtlasSource.new()
	src.texture = load("res://assets/sprites/environment/world_tileset.png")
	src.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	ts.add_source(src, 0)

	# Create static ground tiles (rows 0..4, cols 0..15)
	for r in range(5):
		for c in range(16):
			src.create_tile(Vector2i(c, r))

	# Animated water strips (row 5: cols 0, 4, 8, 12) with solid water collision
	for c in [0, 4, 8, 12]:
		var coord := Vector2i(c, 5)
		src.create_tile(coord)
		src.set_tile_animation_columns(coord, 4)
		src.set_tile_animation_frames_count(coord, 4)
		src.set_tile_animation_speed(coord, 3.5)
		var td := src.get_tile_data(coord, 0)
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, PackedVector2Array([
			Vector2(-16, -16), Vector2(16, -16), Vector2(16, 16), Vector2(-16, 16)
		]))

	# Animated waterfalls (row 6: cols 0, 4) with collision
	for c in [0, 4]:
		var coord := Vector2i(c, 6)
		src.create_tile(coord)
		src.set_tile_animation_columns(coord, 4)
		src.set_tile_animation_frames_count(coord, 4)
		src.set_tile_animation_speed(coord, 6.0)
		var td := src.get_tile_data(coord, 0)
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, PackedVector2Array([
			Vector2(-16, -16), Vector2(16, -16), Vector2(16, 16), Vector2(-16, 16)
		]))

	# Bridges (row 6: cols 8..11) walkable!
	for c in [8, 9, 10, 11]:
		src.create_tile(Vector2i(c, 6))

	# Cliffs (row 7: cols 0..3) with collision; stairs (col 4) walkable
	for c in range(4):
		var coord := Vector2i(c, 7)
		src.create_tile(coord)
		var td := src.get_tile_data(coord, 0)
		td.add_collision_polygon(0)
		td.set_collision_polygon_points(0, 0, PackedVector2Array([
			Vector2(-16, -16), Vector2(16, -16), Vector2(16, 16), Vector2(-16, 16)
		]))
	src.create_tile(Vector2i(4, 7))

	return ts

func set_ground(x: int, y: int, col: int, row: int) -> void:
	if x >= 0 and x < map_cols and y >= 0 and y < map_rows:
		ground_layer.set_cell(Vector2i(x, y), 0, Vector2i(col, row))

func fill_ground_noise(row_idx: int, col_start: int = 0, count: int = 4, seed_val: int = 1) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	for y in range(map_rows):
		for x in range(map_cols):
			var c := col_start + (rng.randi() % count)
			set_ground(x, y, c, row_idx)

func paint_rect(x0: int, y0: int, w: int, h: int, col_start: int, row_idx: int, variants: int = 4, seed_val: int = 7) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	for y in range(y0, y0 + h):
		for x in range(x0, x0 + w):
			set_ground(x, y, col_start + (rng.randi() % variants), row_idx)

func paint_path(points: Array[Vector2i], col_start: int, row_idx: int, width: int = 2) -> void:
	for i in range(points.size() - 1):
		var p0 := points[i]
		var p1 := points[i + 1]
		var steps := maxi(abs(p1.x - p0.x), abs(p1.y - p0.y)) * 2 + 1
		for s in range(steps + 1):
			var t := float(s) / float(max(1, steps))
			var cx := int(round(lerp(float(p0.x), float(p1.x), t)))
			var cy := int(round(lerp(float(p0.y), float(p1.y), t)))
			for dy in range(-width / 2, width / 2 + 1):
				for dx in range(-width / 2, width / 2 + 1):
					set_ground(cx + dx, cy + dy, col_start + ((cx + cy) % 4), row_idx)

func paint_water_band(x0: int, y0: int, x1: int, y1: int, water_col: int = 0) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			set_ground(x, y, water_col, 5)

func place_bridge(x0: int, y0: int, length: int, horizontal: bool, stone: bool = false, bg_water_col: int = 0) -> void:
	var tile_col := (10 if stone else 8) + (0 if horizontal else 1)
	for i in range(length):
		var tx := x0 + (i if horizontal else 0)
		var ty := y0 + (0 if horizontal else i)
		# Replace ground water tile with walkable bridge on ground layer (so no water collision!),
		# or paint grass-under-bridge + overlay_layer bridge
		ground_layer.set_cell(Vector2i(tx, ty), 0, Vector2i(tile_col, 6))
		if horizontal:
			ground_layer.set_cell(Vector2i(tx, ty + 1), 0, Vector2i(tile_col, 6))
		else:
			ground_layer.set_cell(Vector2i(tx + 1, ty), 0, Vector2i(tile_col, 6))

func _build_world_bounds() -> void:
	var w := float(map_cols * TILE_SIZE)
	var h := float(map_rows * TILE_SIZE)
	var bounds := StaticBody2D.new()
	bounds.collision_layer = 1
	add_child(bounds)
	var rects := [
		Rect2(0, -16, w, 16),
		Rect2(0, h, w, 16),
		Rect2(-16, 0, 16, h),
		Rect2(w, 0, 16, h)
	]
	for r in rects:
		var cs := CollisionShape2D.new()
		var rs := RectangleShape2D.new()
		rs.size = r.size
		cs.shape = rs
		cs.position = r.position + r.size * 0.5
		bounds.add_child(cs)

# --- Prop & Entity Spawners ---
func add_tree(pos: Vector2, kind: String = "tree_oak_lush") -> void:
	var body := StaticBody2D.new()
	body.position = pos
	body.collision_layer = 1
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/environment/%s.png" % kind)
	spr.offset = Vector2(0, -spr.texture.get_height() * 0.45)
	var mat := ShaderMaterial.new()
	mat.shader = _wind_shader
	mat.set_shader_parameter("phase_offset", pos.x * 0.05)
	mat.set_shader_parameter("strength", 1.6 if kind != "tree_ashen" else 0.4)
	spr.material = mat
	body.add_child(spr)

	var col := CollisionShape2D.new()
	var cs := CircleShape2D.new()
	cs.radius = 8.0
	col.shape = cs
	col.position = Vector2(0, -2)
	body.add_child(col)
	ysort_root.add_child(body)

func add_prop(pos: Vector2, img_name: String, solid: bool = true, radius: float = 10.0, sway: bool = false) -> void:
	var root: Node2D
	if solid:
		var sb := StaticBody2D.new()
		sb.collision_layer = 1
		var col := CollisionShape2D.new()
		var cs := CircleShape2D.new()
		cs.radius = radius
		col.shape = cs
		sb.add_child(col)
		root = sb
	else:
		root = Node2D.new()
	root.position = pos
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/environment/%s.png" % img_name)
	if solid:
		spr.offset = Vector2(0, -spr.texture.get_height() * 0.35)
	if sway:
		var mat := ShaderMaterial.new()
		mat.shader = _wind_shader
		mat.set_shader_parameter("phase_offset", pos.y * 0.08)
		mat.set_shader_parameter("strength", 2.0)
		spr.material = mat
	root.add_child(spr)
	if solid:
		ysort_root.add_child(root)
	else:
		root.z_index = -1
		add_child(root)

func add_cottage(pos: Vector2, lit: bool = false) -> void:
	var sb := StaticBody2D.new()
	sb.position = pos
	sb.collision_layer = 1
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/environment/%s.png" % ("cottage_lit" if lit else "cottage_ruined"))
	spr.offset = Vector2(0, -34)
	sb.add_child(spr)
	var col := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(64, 34)
	col.shape = rs
	col.position = Vector2(0, -10)
	sb.add_child(col)
	ysort_root.add_child(sb)

func add_interactable(pos: Vector2, cfg: Dictionary) -> Interactable:
	var node: Interactable = preload("res://scenes/systems/Interactable.tscn").instantiate()
	node.position = pos
	for k in cfg.keys():
		node.set(k, cfg[k])
	ysort_root.add_child(node)
	return node

func add_npc(pos: Vector2, npc_id: String, disp_name: String) -> NPC:
	var npc: NPC = preload("res://scenes/systems/NPC.tscn").instantiate()
	npc.position = pos
	npc.npc_id = npc_id
	npc.display_name = disp_name
	ysort_root.add_child(npc)
	return npc

func add_enemy(pos: Vector2, cfg: Dictionary) -> EnemyBase:
	var en: EnemyBase = preload("res://scenes/systems/EnemyBase.tscn").instantiate()
	en.position = pos
	for k in cfg.keys():
		en.set(k, cfg[k])
	ysort_root.add_child(en)
	return en
