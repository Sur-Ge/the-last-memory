class_name SpriteSheetHelper
extends RefCounted

static func add_row_anim(
	frames: SpriteFrames,
	tex: Texture2D,
	anim_name: String,
	row: int,
	count: int,
	cell_w: int,
	cell_h: int,
	fps: float,
	loop: bool = true
) -> void:
	if not frames.has_animation(anim_name):
		frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, loop)
	for i in range(count):
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * cell_w, row * cell_h, cell_w, cell_h)
		frames.add_frame(anim_name, at)

static func build_elian_frames() -> SpriteFrames:
	var tex: Texture2D = load("res://assets/sprites/characters/elian_sheet.png")
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	add_row_anim(sf, tex, "idle_down", 0, 4, 48, 48, 5.0, true)
	add_row_anim(sf, tex, "idle_side", 1, 4, 48, 48, 5.0, true)
	add_row_anim(sf, tex, "idle_up", 2, 4, 48, 48, 5.0, true)
	add_row_anim(sf, tex, "walk_down", 3, 6, 48, 48, 9.0, true)
	add_row_anim(sf, tex, "walk_side", 4, 6, 48, 48, 9.0, true)
	add_row_anim(sf, tex, "walk_up", 5, 6, 48, 48, 9.0, true)
	add_row_anim(sf, tex, "run_down", 6, 6, 48, 48, 13.0, true)
	add_row_anim(sf, tex, "run_side", 7, 6, 48, 48, 13.0, true)
	add_row_anim(sf, tex, "run_up", 8, 6, 48, 48, 13.0, true)
	add_row_anim(sf, tex, "attack_down", 9, 4, 48, 48, 16.0, false)
	add_row_anim(sf, tex, "attack_side", 10, 4, 48, 48, 16.0, false)
	add_row_anim(sf, tex, "attack_up", 11, 4, 48, 48, 16.0, false)
	add_row_anim(sf, tex, "dodge", 12, 4, 48, 48, 14.0, false)
	add_row_anim(sf, tex, "interact", 13, 3, 48, 48, 8.0, false)
	add_row_anim(sf, tex, "hurt", 14, 2, 48, 48, 10.0, false)
	add_row_anim(sf, tex, "death", 15, 4, 48, 48, 6.0, false)
	return sf

static func build_npc_frames(npc_id: String) -> SpriteFrames:
	var tex: Texture2D = load("res://assets/sprites/characters/npc_%s.png" % npc_id)
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	add_row_anim(sf, tex, "idle", 0, 4, 48, 48, 4.5, true)
	add_row_anim(sf, tex, "walk", 1, 4, 48, 48, 7.0, true)
	add_row_anim(sf, tex, "interact", 2, 3, 48, 48, 6.0, false)
	add_row_anim(sf, tex, "hurt", 3, 2, 48, 48, 5.0, false)
	return sf

static func build_enemy_frames(kind: String, cell_size: int) -> SpriteFrames:
	var tex: Texture2D = load("res://assets/sprites/enemies/%s.png" % kind)
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	add_row_anim(sf, tex, "idle", 0, 4, cell_size, cell_size, 5.0, true)
	add_row_anim(sf, tex, "move", 1, 6, cell_size, cell_size, 9.0, true)
	add_row_anim(sf, tex, "attack", 2, 4, cell_size, cell_size, 11.0, false)
	add_row_anim(sf, tex, "hurt", 3, 2, cell_size, cell_size, 10.0, false)
	add_row_anim(sf, tex, "death", 4, 4, cell_size, cell_size, 7.0, false)
	return sf

static func build_simple_frames(path: String, anim_name: String, count: int, w: int, h: int, fps: float, loop: bool = true) -> SpriteFrames:
	var tex: Texture2D = load(path)
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	add_row_anim(sf, tex, anim_name, 0, count, w, h, fps, loop)
	return sf
