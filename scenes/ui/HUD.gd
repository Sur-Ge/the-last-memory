extends CanvasLayer

var root_ctrl: Control
var hp_fill: ColorRect
var hp_label: Label
var stam_fill: ColorRect
var heal_btn: Button
var obj_label: Label
var region_label: Label
var time_label: Label
var toast_label: Label
var _toast_timer: float = 0.0

var boss_bar_box: PanelContainer
var boss_name_lbl: Label
var boss_hp_fill: ColorRect

# Touch controls
var joy_base: TextureRect
var joy_knob: TextureRect
var joy_default_center := Vector2(78, 282)
var joy_touch_idx: int = -1
var joy_center := Vector2(78, 282)
const JOY_RADIUS := 36.0

var btn_interact: Button
var interact_prompt_lbl: Label
var btn_run: Button

# Modals
var active_modal: Control = null
var dialogue_panel: PanelContainer
var dlg_portrait: TextureRect
var dlg_speaker: Label
var dlg_text: RichTextLabel
var dlg_choices_box: VBoxContainer

var doc_panel: PanelContainer
var doc_title: Label
var doc_body: RichTextLabel

var mem_panel: PanelContainer
var mem_title: Label
var mem_region: Label
var mem_body: RichTextLabel

var inv_panel: PanelContainer
var inv_list: VBoxContainer
var inv_desc: Label

var journal_panel: PanelContainer
var journal_list: VBoxContainer

var map_panel: PanelContainer
var map_canvas: Control

var campfire_panel: PanelContainer
var campfire_brew_btn: Button

var pause_panel: PanelContainer
var settings_panel: PanelContainer

var ending_panel: PanelContainer
var ending_title: Label
var ending_body: RichTextLabel

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_hud()
	_connect_signals()
	_refresh_stats()
	_refresh_objective()
	_refresh_time()

func _connect_signals() -> void:
	GameManager.stats_changed.connect(_refresh_stats)
	GameManager.notification_pushed.connect(_show_toast)
	GameManager.region_loaded.connect(_on_region_loaded)
	GameManager.memory_unlocked.connect(_on_memory_unlocked)
	GameManager.ending_requested.connect(_on_ending_requested)
	InventoryManager.inventory_changed.connect(_refresh_stats)
	QuestManager.quests_updated.connect(_refresh_objective)
	TimeWeatherManager.time_changed.connect(func(_h): _refresh_time())
	TimeWeatherManager.weather_changed.connect(func(_w): _refresh_time())
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_node_updated.connect(_on_dialogue_node)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	DialogueManager.document_opened.connect(_on_document_opened)

func bind_region_nodes() -> void:
	for cf in get_tree().get_nodes_in_group("interactables"):
		if cf.has_signal("campfire_opened") and not cf.campfire_opened.is_connected(_on_campfire_opened):
			cf.campfire_opened.connect(_on_campfire_opened)
	for en in get_tree().get_nodes_in_group("enemies"):
		if en.has_signal("boss_hp_changed") and not en.boss_hp_changed.is_connected(_on_boss_hp_changed):
			en.boss_hp_changed.connect(_on_boss_hp_changed)

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			toast_label.visible = false

	# Update dynamic Interact button prompt
	var p := GameManager.get_player()
	if p and p.has_method("get_interact_prompt") and not GameManager.in_menu:
		var prompt: String = p.get_interact_prompt()
		if prompt != "":
			btn_interact.visible = true
			interact_prompt_lbl.visible = true
			interact_prompt_lbl.text = prompt
		else:
			btn_interact.visible = false
			interact_prompt_lbl.visible = false
	else:
		btn_interact.visible = false
		interact_prompt_lbl.visible = false

func _input(event: InputEvent) -> void:
	if GameManager.in_menu:
		joy_touch_idx = -1
		GameManager.virtual_joystick_vec = Vector2.ZERO
		_reset_joystick_visual()
		return

	if event is InputEventScreenTouch:
		var pos: Vector2 = event.position
		if event.pressed:
			# Left 45% of screen below top bar controls the virtual joystick
			if joy_touch_idx == -1 and pos.x < 280 and pos.y > 70:
				joy_touch_idx = event.index
				if SaveManager.touch_joystick_dynamic:
					joy_center = Vector2(clamp(pos.x, 48, 220), clamp(pos.y, 130, 315))
				else:
					joy_center = joy_default_center
				joy_base.position = joy_center - joy_base.size * 0.5
				_update_joystick(pos)
		else:
			if event.index == joy_touch_idx:
				joy_touch_idx = -1
				GameManager.virtual_joystick_vec = Vector2.ZERO
				joy_center = joy_default_center
				joy_base.position = joy_center - joy_base.size * 0.5
				_reset_joystick_visual()
	elif event is InputEventScreenDrag:
		if event.index == joy_touch_idx:
			_update_joystick(event.position)

	if event.is_action_pressed("ui_cancel"):
		if active_modal != null and active_modal != ending_panel and active_modal != dialogue_panel:
			_close_modal()
		elif active_modal == null:
			_open_pause()

func _update_joystick(pos: Vector2) -> void:
	var delta_v := pos - joy_center
	var dist := delta_v.length()
	if dist > JOY_RADIUS:
		delta_v = delta_v.normalized() * JOY_RADIUS
	GameManager.virtual_joystick_vec = delta_v / JOY_RADIUS
	joy_knob.position = (joy_center + delta_v) - joy_knob.size * 0.5

func _reset_joystick_visual() -> void:
	if joy_knob:
		joy_knob.position = joy_center - joy_knob.size * 0.5

func _build_hud() -> void:
	root_ctrl = Control.new()
	root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root_ctrl)

	# --- TOP LEFT: HP, Stamina, Quick Heal, Objective ---
	var tl_panel := PanelContainer.new()
	tl_panel.position = Vector2(8, 8)
	tl_panel.add_theme_stylebox_override("panel", UITheme.panel_style(Color(0.06, 0.08, 0.13, 0.72), Color(0.4, 0.6, 0.72, 0.55), 3))
	root_ctrl.add_child(tl_panel)

	var tl_box := VBoxContainer.new()
	tl_box.add_theme_constant_override("separation", 3)
	tl_panel.add_child(tl_box)

	var bar_row := HBoxContainer.new()
	bar_row.add_theme_constant_override("separation", 6)
	tl_box.add_child(bar_row)

	var bars := VBoxContainer.new()
	bars.add_theme_constant_override("separation", 2)
	bar_row.add_child(bars)

	var hp_bg := ColorRect.new()
	hp_bg.custom_minimum_size = Vector2(104, 8)
	hp_bg.color = Color(0.16, 0.08, 0.10, 0.9)
	bars.add_child(hp_bg)
	hp_fill = ColorRect.new()
	hp_fill.size = Vector2(104, 8)
	hp_fill.color = Color(0.86, 0.25, 0.34, 1.0)
	hp_bg.add_child(hp_fill)
	hp_label = Label.new()
	hp_label.position = Vector2(3, -2)
	hp_label.add_theme_font_size_override("font_size", 7)
	hp_label.text = "100/100"
	hp_bg.add_child(hp_label)

	var st_bg := ColorRect.new()
	st_bg.custom_minimum_size = Vector2(104, 4)
	st_bg.color = Color(0.08, 0.14, 0.16, 0.9)
	bars.add_child(st_bg)
	stam_fill = ColorRect.new()
	stam_fill.size = Vector2(104, 4)
	stam_fill.color = Color(0.32, 0.85, 0.72, 1.0)
	st_bg.add_child(stam_fill)

	heal_btn = Button.new()
	heal_btn.text = "Heal"
	UITheme.style_button(heal_btn, 8)
	heal_btn.pressed.connect(_on_quick_heal)
	bar_row.add_child(heal_btn)

	obj_label = Label.new()
	obj_label.add_theme_font_size_override("font_size", 8)
	obj_label.add_theme_color_override("font_color", Color(0.95, 0.86, 0.56))
	obj_label.custom_minimum_size = Vector2(165, 0)
	obj_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tl_box.add_child(obj_label)

	# --- TOP RIGHT: Region, Time/Weather, Menu Buttons ---
	var tr_box := VBoxContainer.new()
	tr_box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr_box.offset_left = -210
	tr_box.offset_right = -8
	tr_box.offset_top = 8
	tr_box.add_theme_constant_override("separation", 4)
	root_ctrl.add_child(tr_box)

	var info_panel := PanelContainer.new()
	info_panel.add_theme_stylebox_override("panel", UITheme.panel_style(Color(0.06, 0.08, 0.13, 0.72), Color(0.4, 0.6, 0.72, 0.55), 3))
	tr_box.add_child(info_panel)

	var info_v := VBoxContainer.new()
	info_v.add_theme_constant_override("separation", 1)
	info_panel.add_child(info_v)

	region_label = Label.new()
	region_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	region_label.add_theme_font_size_override("font_size", 9)
	region_label.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0))
	info_v.add_child(region_label)

	time_label = Label.new()
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	time_label.add_theme_font_size_override("font_size", 8)
	time_label.add_theme_color_override("font_color", Color(0.68, 0.84, 0.94))
	info_v.add_child(time_label)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	btn_row.add_theme_constant_override("separation", 4)
	tr_box.add_child(btn_row)

	for pair in [["Map", _open_map], ["Quests", _open_journal], ["Bag", _open_inventory], ["Pause", _open_pause]]:
		var b := Button.new()
		b.text = pair[0]
		UITheme.style_button(b, 8)
		b.pressed.connect(pair[1])
		btn_row.add_child(b)

	# --- TOP CENTER: Boss HP Bar & Toast ---
	boss_bar_box = PanelContainer.new()
	boss_bar_box.visible = false
	boss_bar_box.set_anchors_preset(Control.PRESET_TOP_WIDE)
	boss_bar_box.offset_left = 190
	boss_bar_box.offset_right = -190
	boss_bar_box.offset_top = 10
	boss_bar_box.add_theme_stylebox_override("panel", UITheme.panel_style(Color(0.09, 0.05, 0.09, 0.85), Color(0.85, 0.4, 0.55, 0.85), 3))
	root_ctrl.add_child(boss_bar_box)

	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 2)
	boss_bar_box.add_child(bv)
	boss_name_lbl = Label.new()
	boss_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name_lbl.add_theme_font_size_override("font_size", 9)
	bv.add_child(boss_name_lbl)
	var bbg := ColorRect.new()
	bbg.custom_minimum_size = Vector2(220, 6)
	bbg.color = Color(0.18, 0.08, 0.12)
	bv.add_child(bbg)
	boss_hp_fill = ColorRect.new()
	boss_hp_fill.size = Vector2(220, 6)
	boss_hp_fill.color = Color(0.92, 0.30, 0.48)
	bbg.add_child(boss_hp_fill)

	toast_label = Label.new()
	toast_label.visible = false
	toast_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast_label.offset_left = -120
	toast_label.offset_right = 120
	toast_label.offset_top = 12
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_size_override("font_size", 9)
	toast_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.65))
	toast_label.add_theme_stylebox_override("normal", UITheme.panel_style(Color(0.06, 0.08, 0.13, 0.85), Color(0.9, 0.78, 0.45, 0.6), 3))
	root_ctrl.add_child(toast_label)

	# --- BOTTOM LEFT: Virtual Joystick ---
	joy_base = TextureRect.new()
	joy_base.texture = load("res://assets/sprites/ui/joystick_base.png")
	joy_base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	joy_base.size = Vector2(80, 80)
	joy_base.position = joy_default_center - joy_base.size * 0.5
	joy_base.modulate = Color(1, 1, 1, 0.65)
	joy_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(joy_base)

	joy_knob = TextureRect.new()
	joy_knob.texture = load("res://assets/sprites/ui/joystick_knob.png")
	joy_knob.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	joy_knob.size = Vector2(36, 36)
	joy_knob.position = joy_default_center - joy_knob.size * 0.5
	joy_knob.modulate = Color(1, 1, 1, 0.85)
	joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(joy_knob)

	# --- BOTTOM RIGHT: Touch Action Cluster ---
	var make_touch_btn := func(icon_path: String, pos: Vector2, sz: Vector2, on_press: Callable) -> Button:
		var b := Button.new()
		b.position = pos
		b.size = sz
		b.flat = true
		b.icon = load(icon_path)
		b.expand_icon = true
		b.focus_mode = Control.FOCUS_NONE
		b.button_down.connect(on_press)
		root_ctrl.add_child(b)
		return b

	make_touch_btn.call("res://assets/sprites/ui/btn_attack.png", Vector2(568, 286), Vector2(54, 54), func():
		GameManager.touch_attack_pressed = true
	)
	make_touch_btn.call("res://assets/sprites/ui/btn_dodge.png", Vector2(514, 300), Vector2(44, 44), func():
		GameManager.touch_dodge_pressed = true
	)
	btn_run = make_touch_btn.call("res://assets/sprites/ui/btn_run.png", Vector2(578, 232), Vector2(42, 42), func():
		GameManager.touch_run_active = not GameManager.touch_run_active
		btn_run.modulate = Color(1.2, 1.35, 1.0) if GameManager.touch_run_active else Color(1, 1, 1, 0.78)
	)
	btn_run.modulate = Color(1, 1, 1, 0.78)

	btn_interact = make_touch_btn.call("res://assets/sprites/ui/btn_interact.png", Vector2(518, 240), Vector2(48, 48), func():
		GameManager.touch_interact_pressed = true
	)
	btn_interact.visible = false

	interact_prompt_lbl = Label.new()
	interact_prompt_lbl.visible = false
	interact_prompt_lbl.position = Vector2(430, 222)
	interact_prompt_lbl.size = Vector2(200, 18)
	interact_prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interact_prompt_lbl.add_theme_font_size_override("font_size", 8)
	interact_prompt_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.65))
	interact_prompt_lbl.add_theme_stylebox_override("normal", UITheme.panel_style(Color(0.06, 0.08, 0.13, 0.85), Color(0.95, 0.82, 0.45, 0.75), 3))
	root_ctrl.add_child(interact_prompt_lbl)

	_build_modals()

func _build_modals() -> void:
	# 1. Dialogue Panel
	dialogue_panel = PanelContainer.new()
	dialogue_panel.visible = false
	dialogue_panel.add_theme_stylebox_override("panel", UITheme.panel_style(Color(0.06, 0.08, 0.14, 0.95), Color(0.55, 0.80, 0.95, 0.85), 5))
	dialogue_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue_panel.offset_left = 40
	dialogue_panel.offset_right = -40
	dialogue_panel.offset_top = -168
	dialogue_panel.offset_bottom = -12
	root_ctrl.add_child(dialogue_panel)

	var dh := HBoxContainer.new()
	dh.add_theme_constant_override("separation", 10)
	dialogue_panel.add_child(dh)

	dlg_portrait = TextureRect.new()
	dlg_portrait.custom_minimum_size = Vector2(64, 64)
	dlg_portrait.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	dh.add_child(dlg_portrait)

	var dv := VBoxContainer.new()
	dv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dv.add_theme_constant_override("separation", 4)
	dh.add_child(dv)

	dlg_speaker = Label.new()
	dlg_speaker.add_theme_font_size_override("font_size", 11)
	dlg_speaker.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55))
	dv.add_child(dlg_speaker)

	dlg_text = RichTextLabel.new()
	dlg_text.custom_minimum_size = Vector2(0, 56)
	dlg_text.fit_content = true
	dlg_text.add_theme_font_size_override("normal_font_size", 9)
	dlg_text.add_theme_color_override("default_color", Color(0.92, 0.95, 0.98))
	dv.add_child(dlg_text)

	dlg_choices_box = VBoxContainer.new()
	dlg_choices_box.add_theme_constant_override("separation", 3)
	dv.add_child(dlg_choices_box)

	# 2. Document Reader Panel
	doc_panel = PanelContainer.new()
	doc_panel.visible = false
	doc_panel.add_theme_stylebox_override("panel", UITheme.panel_style(Color(0.14, 0.11, 0.08, 0.96), Color(0.85, 0.72, 0.45, 0.9), 5))
	doc_panel.set_anchors_preset(Control.PRESET_CENTER)
	doc_panel.offset_left = -210
	doc_panel.offset_right = 210
	doc_panel.offset_top = -135
	doc_panel.offset_bottom = 135
	root_ctrl.add_child(doc_panel)

	var doc_v := VBoxContainer.new()
	doc_v.add_theme_constant_override("separation", 8)
	doc_panel.add_child(doc_v)
	doc_title = Label.new()
	doc_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	doc_title.add_theme_font_size_override("font_size", 12)
	doc_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55))
	doc_v.add_child(doc_title)
	doc_body = RichTextLabel.new()
	doc_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	doc_body.add_theme_font_size_override("normal_font_size", 9)
	doc_body.add_theme_color_override("default_color", Color(0.95, 0.90, 0.80))
	doc_v.add_child(doc_body)
	var doc_close := Button.new()
	doc_close.text = "Close"
	UITheme.style_button(doc_close, 10)
	doc_close.pressed.connect(_close_modal)
	doc_v.add_child(doc_close)

	# 3. Memory Unlock Panel
	mem_panel = PanelContainer.new()
	mem_panel.visible = false
	mem_panel.add_theme_stylebox_override("panel", UITheme.panel_style(Color(0.06, 0.10, 0.18, 0.96), Color(0.55, 0.92, 1.0, 0.95), 6))
	mem_panel.set_anchors_preset(Control.PRESET_CENTER)
	mem_panel.offset_left = -205
	mem_panel.offset_right = 205
	mem_panel.offset_top = -115
	mem_panel.offset_bottom = 115
	root_ctrl.add_child(mem_panel)

	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 7)
	mem_panel.add_child(mv)
	var mem_hdr := Label.new()
	mem_hdr.text = "MEMORY UNLOCKED"
	mem_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mem_hdr.add_theme_font_size_override("font_size", 9)
	mem_hdr.add_theme_color_override("font_color", Color(0.55, 0.92, 1.0))
	mv.add_child(mem_hdr)
	mem_title = Label.new()
	mem_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mem_title.add_theme_font_size_override("font_size", 13)
	mem_title.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))
	mv.add_child(mem_title)
	mem_region = Label.new()
	mem_region.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mem_region.add_theme_font_size_override("font_size", 8)
	mv.add_child(mem_region)
	mem_body = RichTextLabel.new()
	mem_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mem_body.add_theme_font_size_override("normal_font_size", 9)
	mv.add_child(mem_body)
	var mem_ok := Button.new()
	mem_ok.text = "Hold Onto This Memory"
	UITheme.style_button(mem_ok, 10)
	mem_ok.pressed.connect(_close_modal)
	mv.add_child(mem_ok)

	# 4. Inventory Panel
	inv_panel = PanelContainer.new()
	inv_panel.visible = false
	inv_panel.add_theme_stylebox_override("panel", UITheme.panel_style())
	inv_panel.set_anchors_preset(Control.PRESET_CENTER)
	inv_panel.offset_left = -210
	inv_panel.offset_right = 210
	inv_panel.offset_top = -135
	inv_panel.offset_bottom = 135
	root_ctrl.add_child(inv_panel)

	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 6)
	inv_panel.add_child(iv)
	var ihdr := Label.new()
	ihdr.text = "INVENTORY"
	ihdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ihdr.add_theme_font_size_override("font_size", 12)
	iv.add_child(ihdr)
	var iscroll := ScrollContainer.new()
	iscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	iv.add_child(iscroll)
	inv_list = VBoxContainer.new()
	inv_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_list.add_theme_constant_override("separation", 4)
	iscroll.add_child(inv_list)
	inv_desc = Label.new()
	inv_desc.add_theme_font_size_override("font_size", 8)
	inv_desc.add_theme_color_override("font_color", Color(0.75, 0.86, 0.96))
	inv_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	iv.add_child(inv_desc)
	var iclose := Button.new()
	iclose.text = "Close"
	UITheme.style_button(iclose, 10)
	iclose.pressed.connect(_close_modal)
	iv.add_child(iclose)

	# 5. Journal Panel (Quests & Memories)
	journal_panel = PanelContainer.new()
	journal_panel.visible = false
	journal_panel.add_theme_stylebox_override("panel", UITheme.panel_style())
	journal_panel.set_anchors_preset(Control.PRESET_CENTER)
	journal_panel.offset_left = -225
	journal_panel.offset_right = 225
	journal_panel.offset_top = -140
	journal_panel.offset_bottom = 140
	root_ctrl.add_child(journal_panel)

	var jv := VBoxContainer.new()
	jv.add_theme_constant_override("separation", 6)
	journal_panel.add_child(jv)
	var jhdr := Label.new()
	jhdr.text = "QUEST JOURNAL & MEMORIES"
	jhdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	jhdr.add_theme_font_size_override("font_size", 11)
	jv.add_child(jhdr)
	var jscroll := ScrollContainer.new()
	jscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	jv.add_child(jscroll)
	journal_list = VBoxContainer.new()
	journal_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_list.add_theme_constant_override("separation", 5)
	jscroll.add_child(journal_list)
	var jclose := Button.new()
	jclose.text = "Close"
	UITheme.style_button(jclose, 10)
	jclose.pressed.connect(_close_modal)
	jv.add_child(jclose)

	# 6. World Map Panel
	map_panel = PanelContainer.new()
	map_panel.visible = false
	map_panel.add_theme_stylebox_override("panel", UITheme.panel_style())
	map_panel.set_anchors_preset(Control.PRESET_CENTER)
	map_panel.offset_left = -235
	map_panel.offset_right = 235
	map_panel.offset_top = -140
	map_panel.offset_bottom = 140
	root_ctrl.add_child(map_panel)

	var mpv := VBoxContainer.new()
	mpv.add_theme_constant_override("separation", 6)
	map_panel.add_child(mpv)
	var mhdr := Label.new()
	mhdr.text = "WORLD OF AETHELGARD  (Tap a visited region to travel)"
	mhdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mhdr.add_theme_font_size_override("font_size", 10)
	mpv.add_child(mhdr)
	map_canvas = Control.new()
	map_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mpv.add_child(map_canvas)
	var mclose := Button.new()
	mclose.text = "Close Map"
	UITheme.style_button(mclose, 10)
	mclose.pressed.connect(_close_modal)
	mpv.add_child(mclose)

	# 7. Campfire Panel
	campfire_panel = PanelContainer.new()
	campfire_panel.visible = false
	campfire_panel.add_theme_stylebox_override("panel", UITheme.panel_style(Color(0.11, 0.08, 0.07, 0.95), Color(0.95, 0.62, 0.30, 0.9), 5))
	campfire_panel.set_anchors_preset(Control.PRESET_CENTER)
	campfire_panel.offset_left = -165
	campfire_panel.offset_right = 165
	campfire_panel.offset_top = -105
	campfire_panel.offset_bottom = 105
	root_ctrl.add_child(campfire_panel)

	var cfv := VBoxContainer.new()
	cfv.add_theme_constant_override("separation", 7)
	campfire_panel.add_child(cfv)
	var cfhdr := Label.new()
	cfhdr.text = "CAMPFIRE EMBER"
	cfhdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cfhdr.add_theme_font_size_override("font_size", 12)
	cfhdr.add_theme_color_override("font_color", Color(1.0, 0.78, 0.45))
	cfv.add_child(cfhdr)

	var rest_btn := Button.new()
	rest_btn.text = "Rest Until Dawn (Restore Full HP & Save)"
	UITheme.style_button(rest_btn, 9)
	rest_btn.pressed.connect(func():
		TimeWeatherManager.advance_to_morning()
		GameManager.heal_player(GameManager.max_hp)
		GameManager.stamina = GameManager.max_stamina
		GameManager.stats_changed.emit()
		AudioManager.play_sfx("heal")
		SaveManager.save_game()
		_show_toast("Rested until morning. Progress saved.")
		_close_modal()
	)
	cfv.add_child(rest_btn)

	campfire_brew_btn = Button.new()
	campfire_brew_btn.text = "Brew Lantern Brew (2 Silverleaf + 1 Berry)"
	UITheme.style_button(campfire_brew_btn, 9)
	campfire_brew_btn.pressed.connect(func():
		if InventoryManager.craft_tonic():
			campfire_brew_btn.disabled = not InventoryManager.can_craft_tonic()
			_show_toast("Brewed Lantern Brew (+55 HP).")
	)
	cfv.add_child(campfire_brew_btn)

	var cf_save := Button.new()
	cf_save.text = "Save Journey"
	UITheme.style_button(cf_save, 9)
	cf_save.pressed.connect(func():
		SaveManager.save_game()
		_show_toast("Journey saved.")
	)
	cfv.add_child(cf_save)

	var cf_close := Button.new()
	cf_close.text = "Leave Campfire"
	UITheme.style_button(cf_close, 9)
	cf_close.pressed.connect(_close_modal)
	cfv.add_child(cf_close)

	# 8. Pause Panel
	pause_panel = PanelContainer.new()
	pause_panel.visible = false
	pause_panel.add_theme_stylebox_override("panel", UITheme.panel_style())
	pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	pause_panel.offset_left = -135
	pause_panel.offset_right = 135
	pause_panel.offset_top = -100
	pause_panel.offset_bottom = 100
	root_ctrl.add_child(pause_panel)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 7)
	pause_panel.add_child(pv)
	var phdr := Label.new()
	phdr.text = "PAUSED"
	phdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	phdr.add_theme_font_size_override("font_size", 12)
	pv.add_child(phdr)

	for p_item in [
		["Resume", _close_modal],
		["Save Progress", _save_from_pause],
		["Settings", _open_settings],
		["Return to Title", _return_to_title]
	]:
		var pb := Button.new()
		pb.text = p_item[0]
		UITheme.style_button(pb, 10)
		pb.pressed.connect(p_item[1])
		pv.add_child(pb)

	# 9. Settings Panel
	settings_panel = PanelContainer.new()
	settings_panel.visible = false
	settings_panel.add_theme_stylebox_override("panel", UITheme.panel_style())
	settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	settings_panel.offset_left = -145
	settings_panel.offset_right = 145
	settings_panel.offset_top = -95
	settings_panel.offset_bottom = 95
	root_ctrl.add_child(settings_panel)

	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	settings_panel.add_child(sv)
	var shdr := Label.new()
	shdr.text = "SETTINGS"
	shdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shdr.add_theme_font_size_override("font_size", 11)
	sv.add_child(shdr)
	var ml := Label.new(); ml.text = "Music Volume"; ml.add_theme_font_size_override("font_size", 9); sv.add_child(ml)
	var ms := HSlider.new(); ms.min_value = 0; ms.max_value = 1; ms.step = 0.05; ms.value = AudioManager.music_volume
	ms.value_changed.connect(func(v): AudioManager.set_volumes(v, AudioManager.sfx_volume)); sv.add_child(ms)
	var sl := Label.new(); sl.text = "SFX Volume"; sl.add_theme_font_size_override("font_size", 9); sv.add_child(sl)
	var ss := HSlider.new(); ss.min_value = 0; ss.max_value = 1; ss.step = 0.05; ss.value = AudioManager.sfx_volume
	ss.value_changed.connect(func(v): AudioManager.set_volumes(AudioManager.music_volume, v)); sv.add_child(ss)
	var jc := CheckButton.new(); jc.text = "Dynamic Touch Joystick"; jc.button_pressed = SaveManager.touch_joystick_dynamic
	jc.add_theme_font_size_override("font_size", 9)
	jc.toggled.connect(func(on): SaveManager.touch_joystick_dynamic = on); sv.add_child(jc)
	var sc := Button.new(); sc.text = "Back"; UITheme.style_button(sc, 10)
	sc.pressed.connect(func(): SaveManager.save_settings(); _open_pause())
	sv.add_child(sc)

	# 10. Ending Panel
	ending_panel = PanelContainer.new()
	ending_panel.visible = false
	ending_panel.add_theme_stylebox_override("panel", UITheme.panel_style(Color(0.04, 0.06, 0.11, 0.98), Color(0.95, 0.85, 0.55, 0.9), 6))
	ending_panel.set_anchors_preset(Control.PRESET_CENTER)
	ending_panel.offset_left = -255
	ending_panel.offset_right = 255
	ending_panel.offset_top = -150
	ending_panel.offset_bottom = 150
	root_ctrl.add_child(ending_panel)

	var ev := VBoxContainer.new()
	ev.add_theme_constant_override("separation", 8)
	ending_panel.add_child(ev)
	ending_title = Label.new()
	ending_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ending_title.add_theme_font_size_override("font_size", 14)
	ending_title.add_theme_color_override("font_color", Color(1.0, 0.90, 0.55))
	ev.add_child(ending_title)
	ending_body = RichTextLabel.new()
	ending_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ending_body.add_theme_font_size_override("normal_font_size", 9)
	ev.add_child(ending_body)
	var ebtn := Button.new()
	ebtn.text = "Return to Title Screen"
	UITheme.style_button(ebtn, 10)
	ebtn.pressed.connect(func():
		GameManager.in_menu = false
		GameManager.in_game = false
		get_tree().change_scene_to_file("res://scenes/ui/TitleScreen.tscn")
	)
	ev.add_child(ebtn)

func _open_modal(m: Control) -> void:
	_close_modal()
	active_modal = m
	m.visible = true
	GameManager.in_menu = true

func _close_modal() -> void:
	if active_modal:
		active_modal.visible = false
		active_modal = null
	GameManager.in_menu = false

func _refresh_stats() -> void:
	if hp_fill:
		hp_fill.size.x = 104.0 * clamp(float(GameManager.hp) / float(max(1, GameManager.max_hp)), 0.0, 1.0)
		hp_label.text = "%d/%d" % [GameManager.hp, GameManager.max_hp]
	if stam_fill:
		stam_fill.size.x = 104.0 * clamp(GameManager.stamina / max(1.0, GameManager.max_stamina), 0.0, 1.0)
	if heal_btn:
		var best := InventoryManager.get_best_heal_item()
		heal_btn.disabled = (best == "")
		heal_btn.text = "Heal" if best == "" else "Heal (%d)" % InventoryManager.get_count(best)

func _refresh_objective() -> void:
	if obj_label:
		obj_label.text = QuestManager.get_current_objective_text()

func _refresh_time() -> void:
	if time_label:
		time_label.text = "%s • %s" % [TimeWeatherManager.get_time_label(), TimeWeatherManager.weather.capitalize()]

func _on_region_loaded(region_id: String) -> void:
	var info: Dictionary = StoryData.REGION_INFO.get(region_id, {})
	region_label.text = info.get("title", region_id)
	boss_bar_box.visible = false
	bind_region_nodes()

func _show_toast(text: String) -> void:
	toast_label.text = text
	toast_label.visible = true
	_toast_timer = 3.2

func _on_quick_heal() -> void:
	var best := InventoryManager.get_best_heal_item()
	if best != "":
		InventoryManager.use_item(best)

func _on_boss_hp_changed(bname: String, bhp: int, bmax: int) -> void:
	if bhp <= 0:
		boss_bar_box.visible = false
	else:
		boss_bar_box.visible = true
		boss_name_lbl.text = bname
		boss_hp_fill.size.x = 220.0 * clamp(float(bhp) / float(max(1, bmax)), 0.0, 1.0)

# --- Dialogue Callbacks ---
func _on_dialogue_started(speaker: String, portrait_path: String) -> void:
	dlg_speaker.text = speaker
	if portrait_path != "" and ResourceLoader.exists(portrait_path):
		dlg_portrait.texture = load(portrait_path)
	_open_modal(dialogue_panel)

func _on_dialogue_node(text: String, choices: Array) -> void:
	dlg_text.text = text
	for c in dlg_choices_box.get_children():
		c.queue_free()
	for i in range(choices.size()):
		var ch: Dictionary = choices[i]
		var btn := Button.new()
		btn.text = ch.get("label", "Continue")
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		UITheme.style_button(btn, 9)
		var idx := i
		btn.pressed.connect(func(): DialogueManager.select_choice(idx))
		dlg_choices_box.add_child(btn)

func _on_dialogue_ended() -> void:
	if active_modal == dialogue_panel:
		_close_modal()
	# Check if Lyra triggered the final boss encounter
	if GameManager.get_flag("trigger_final_boss") and not GameManager.get_flag("boss_hollow_silence_defeated"):
		for en in get_tree().get_nodes_in_group("enemies"):
			if en.enemy_kind == "boss_hollow_silence" and not en.active_initially:
				en.activate_boss()

func _on_document_opened(title: String, body: String) -> void:
	doc_title.text = title
	doc_body.text = body
	_open_modal(doc_panel)

func _on_memory_unlocked(mem_id: String) -> void:
	var m: Dictionary = StoryData.MEMORIES.get(mem_id, {})
	mem_title.text = m.get("title", mem_id)
	mem_region.text = m.get("region", "")
	mem_body.text = m.get("text", "")
	_open_modal(mem_panel)

func _on_campfire_opened(_cf: Node2D) -> void:
	AudioManager.play_sfx("ui_click")
	campfire_brew_btn.disabled = not InventoryManager.can_craft_tonic()
	_open_modal(campfire_panel)

func _open_inventory() -> void:
	AudioManager.play_sfx("ui_click")
	for c in inv_list.get_children():
		c.queue_free()
	inv_desc.text = "Select an item to inspect or use."
	for item_id in InventoryManager.items.keys():
		var cnt: int = InventoryManager.get_count(item_id)
		var info: Dictionary = StoryData.ITEMS.get(item_id, {})
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var ic := TextureRect.new()
		if ResourceLoader.exists(info.get("icon", "")):
			ic.texture = load(info["icon"])
		ic.custom_minimum_size = Vector2(20, 20)
		row.add_child(ic)
		var lbl := Button.new()
		lbl.text = "%s x%d" % [info.get("name", item_id), cnt]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.alignment = HORIZONTAL_ALIGNMENT_LEFT
		UITheme.style_button(lbl, 9)
		lbl.pressed.connect(func(): inv_desc.text = info.get("desc", ""))
		row.add_child(lbl)
		if info.get("type", "") in ["consumable", "material", "document"] and (int(info.get("heal", 0)) > 0 or info.get("type", "") == "document"):
			var act := Button.new()
			act.text = "Read" if info.get("type", "") == "document" else "Use"
			UITheme.style_button(act, 9)
			var iid: String = str(item_id)
			act.pressed.connect(func():
				if InventoryManager.use_item(iid) and info.get("type", "") != "document":
					_open_inventory()
			)
			row.add_child(act)
		inv_list.add_child(row)
	_open_modal(inv_panel)

func _open_journal() -> void:
	AudioManager.play_sfx("ui_click")
	for c in journal_list.get_children():
		c.queue_free()
	for qid in QuestManager.quests.keys():
		var qentry: Dictionary = QuestManager.quests[qid]
		var q: Dictionary = StoryData.QUESTS.get(qid, {})
		var done: bool = qentry.get("completed", false)
		var step: int = int(qentry.get("step", 0))
		var steps: Array = q.get("steps", [])
		var cur_step: String = "Completed" if done else (str(steps[clampi(step, 0, max(0, steps.size() - 1))]) if steps.size() > 0 else "")
		var lbl := Label.new()
		lbl.text = "%s [%s] — %s\n%s" % [
			("✓ " if done else "• ") + q.get("title", qid),
			q.get("type", "main").to_upper(),
			cur_step,
			q.get("desc", "")
		]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 8)
		lbl.add_theme_color_override("font_color", Color(0.58, 0.92, 0.65) if done else Color(0.95, 0.90, 0.72))
		journal_list.add_child(lbl)

	var sep := HSeparator.new()
	journal_list.add_child(sep)
	var mhdr := Label.new()
	mhdr.text = "UNLOCKED MEMORIES (%d / 6)" % GameManager.unlocked_memories.size()
	mhdr.add_theme_font_size_override("font_size", 9)
	mhdr.add_theme_color_override("font_color", Color(0.55, 0.90, 1.0))
	journal_list.add_child(mhdr)
	for mid in GameManager.unlocked_memories:
		var m: Dictionary = StoryData.MEMORIES.get(mid, {})
		var ml := Label.new()
		ml.text = "• %s: %s" % [m.get("title", mid), m.get("text", "")]
		ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ml.add_theme_font_size_override("font_size", 8)
		journal_list.add_child(ml)

	_open_modal(journal_panel)

func _open_map() -> void:
	AudioManager.play_sfx("ui_click")
	for c in map_canvas.get_children():
		c.queue_free()
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.12, 0.18, 0.9)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_canvas.add_child(bg)

	var order := ["whispering_forest", "valley_of_waters", "village_forgotten", "ashen_forest", "mountains_silence", "sanctuary_last_memory"]
	var w := 450.0
	var h := 200.0
	# Draw connecting trails
	for i in range(order.size() - 1):
		var p1: Vector2 = StoryData.REGION_INFO[order[i]]["map_pos"] * Vector2(w, h)
		var p2: Vector2 = StoryData.REGION_INFO[order[i + 1]]["map_pos"] * Vector2(w, h)
		var line := Line2D.new()
		line.points = PackedVector2Array([p1, p2])
		line.width = 2.0
		line.default_color = Color(0.45, 0.65, 0.78, 0.65)
		map_canvas.add_child(line)

	for rid in order:
		var info: Dictionary = StoryData.REGION_INFO[rid]
		var visited: bool = GameManager.visited_regions.has(rid)
		var is_cur: bool = (GameManager.current_region == rid)
		var pos: Vector2 = info["map_pos"] * Vector2(w, h)
		var b := Button.new()
		b.text = ("★ " if is_cur else "") + (info["title"] if visited else "???")
		b.position = pos - Vector2(56, 12)
		b.disabled = (not visited) or is_cur
		UITheme.style_button(b, 8)
		var target_r: String = str(rid)
		b.pressed.connect(func():
			_close_modal()
			GameManager.change_region(target_r, "start")
		)
		map_canvas.add_child(b)

	_open_modal(map_panel)

func _open_pause() -> void:
	AudioManager.play_sfx("ui_click")
	_open_modal(pause_panel)

func _save_from_pause() -> void:
	SaveManager.save_game()
	_show_toast("Game Saved.")

func _return_to_title() -> void:
	SaveManager.save_game()
	GameManager.in_menu = false
	GameManager.in_game = false
	get_tree().change_scene_to_file("res://scenes/ui/TitleScreen.tscn")

func _open_settings() -> void:
	AudioManager.play_sfx("ui_click")
	_open_modal(settings_panel)

func _on_ending_requested(ending_id: String) -> void:
	AudioManager.play_music("sanctuary_ambient")
	var epilogue := ""
	match ending_id:
		"true_dawn":
			ending_title.text = "ENDING I: DAWN OF REMEMBERED NAMES"
			epilogue = "As Elian lifts the Memory Lantern, it no longer burns with the lonely flame of two Archivists—it resounds with Bram's fire, Vesper's river, Mira's bell, and Soren's quiet vigil.\n\nThe Hollow Silence shatters into warm spring rain across Aethelgard. For the first time in three hundred years, forgotten names return to stone ledgers and morning air.\n\nElian's immortality dissolves with the curse—and together, mortal at last, he and Lyra walk hand-in-hand down the thawing mountain toward a living world."
		"eternal_watch":
			ending_title.text = "ENDING II: THE ETERNAL WATCH"
			epilogue = "Elian steps inside the Sanctuary seal before Lyra can stop him, taking three centuries of unmourned sorrow upon his own shoulders.\n\nOutside, sunlight breaks through the clouds over the Mountains of Silence. Lyra wakes beneath an open sky—remembering everything, clutching Elian's warm lantern and a promise written in her own hand: she will never stop searching for a way to bring him home."
		_:
			ending_title.text = "ENDING III: THE QUIET MERCY"
			epilogue = "Hand in hand inside the marble hall, Elian and Lyra extinguish the final Memory Lantern.\n\nNo more endless cycles of waking in the moss. No more burning centuries alone. The pale mist settles softly over Aethelgard like snow at dusk, granting every lingering echo a gentle, dreamless peace."

	epilogue += "\n\n--- EPILOGUE OF AETHELGARD ---\n"
	epilogue += "• Memories Recovered: %d / 6\n" % GameManager.unlocked_memories.size()
	epilogue += "• Elder Bram: %s\n" % ("Found peace holding Clara's cedar locket." if GameManager.get_flag("bram_locket_returned") else "Still tends his lonely campfire in the Whispering Forest.")
	epilogue += "• Mira: %s\n" % ("Carries the Village Ledger forward with courageous grief." if GameManager.get_flag("choice_mira_truth") else "Keeps lighting warm doorway candles in hope.")
	epilogue += "• Garret: %s\n" % ("Reforged the Star-Iron Echo Blade with pride." if GameManager.get_flag("blade_reforged") else "Remained beside his silent anvil.")
	epilogue += "• Soren: %s\n" % ("Stood watch at the Ash Gate, believing in Elian at last." if GameManager.get_flag("choice_soren_spared") else "Vanished into the drifting ash.")

	ending_body.text = epilogue
	_open_modal(ending_panel)
