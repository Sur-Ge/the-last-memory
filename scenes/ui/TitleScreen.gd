extends Control

var continue_btn: Button
var new_btn: Button
var settings_btn: Button
var quit_btn: Button
var settings_panel: PanelContainer

func _ready() -> void:
	GameManager.in_game = false
	GameManager.in_menu = false
	AudioManager.play_music("title_theme")
	_build_ui()

func _build_ui() -> void:
	# Deep twilight sky gradient backdrop
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.08, 0.14, 1.0)
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)

	# Soft glowing moon/lantern aura
	var aura := TextureRect.new()
	aura.texture = load("res://assets/sprites/ui/light_radial.png")
	aura.modulate = Color(0.35, 0.72, 0.92, 0.28)
	aura.position = Vector2(200, -10)
	aura.size = Vector2(240, 240)
	add_child(aura)

	# Silhouette hills & ancient forest trees for cinematic title vista
	var hill1 := ColorRect.new()
	hill1.color = Color(0.07, 0.12, 0.18, 1.0)
	hill1.position = Vector2(0, 250)
	hill1.size = Vector2(640, 110)
	add_child(hill1)

	for i in range(9):
		var t := TextureRect.new()
		t.texture = load("res://assets/sprites/environment/tree_spirit.png" if i in [2, 6] else "res://assets/sprites/environment/tree_pine.png")
		t.position = Vector2(24 + i * 72, 195 + (i % 3) * 10)
		t.modulate = Color(0.55, 0.68, 0.78, 0.85)
		add_child(t)

	# Floating fireflies on title screen
	var ff := CPUParticles2D.new()
	ff.position = Vector2(320, 200)
	ff.amount = 36
	ff.lifetime = 4.0
	ff.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	ff.emission_rect_extents = Vector2(310, 150)
	ff.direction = Vector2(0, -1)
	ff.spread = 180.0
	ff.gravity = Vector2.ZERO
	ff.initial_velocity_min = 6.0
	ff.initial_velocity_max = 16.0
	ff.scale_amount_min = 1.5
	ff.scale_amount_max = 3.0
	ff.color = Color(1.0, 0.92, 0.55, 0.85)
	add_child(ff)

	# Center content stack
	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(PRESET_CENTER)
	vbox.offset_left = -150
	vbox.offset_right = 150
	vbox.offset_top = -125
	vbox.offset_bottom = 125
	vbox.add_theme_constant_override("separation", 7)
	add_child(vbox)

	var emblem := TextureRect.new()
	emblem.texture = load("res://assets/sprites/ui/icon_shard.png")
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	emblem.custom_minimum_size = Vector2(32, 32)
	vbox.add_child(emblem)

	var title := Label.new()
	title.text = "THE LAST MEMORY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.95, 0.93, 0.84))
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "\"Find me before the world forgets us completely.\""
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 9)
	sub.add_theme_color_override("font_color", Color(0.62, 0.82, 0.94))
	vbox.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 12)
	vbox.add_child(spacer)

	continue_btn = Button.new()
	continue_btn.text = "Continue Journey"
	continue_btn.disabled = not SaveManager.has_save()
	UITheme.style_button(continue_btn, 11)
	continue_btn.pressed.connect(_on_continue)
	vbox.add_child(continue_btn)

	new_btn = Button.new()
	new_btn.text = "Begin New Journey"
	UITheme.style_button(new_btn, 11)
	new_btn.pressed.connect(_on_new_game)
	vbox.add_child(new_btn)

	settings_btn = Button.new()
	settings_btn.text = "Settings"
	UITheme.style_button(settings_btn, 11)
	settings_btn.pressed.connect(_open_settings)
	vbox.add_child(settings_btn)

	quit_btn = Button.new()
	quit_btn.text = "Exit"
	UITheme.style_button(quit_btn, 11)
	quit_btn.pressed.connect(func(): get_tree().quit())
	vbox.add_child(quit_btn)

	var ver := Label.new()
	ver.text = "Aethelgard Chronicles  •  2D Narrative RPG"
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ver.set_anchors_preset(PRESET_BOTTOM_WIDE)
	ver.offset_top = -20
	ver.add_theme_font_size_override("font_size", 8)
	ver.add_theme_color_override("font_color", Color(0.55, 0.65, 0.75, 0.8))
	add_child(ver)

	_build_settings_panel()

func _build_settings_panel() -> void:
	settings_panel = PanelContainer.new()
	settings_panel.visible = false
	settings_panel.add_theme_stylebox_override("panel", UITheme.panel_style())
	settings_panel.set_anchors_preset(PRESET_CENTER)
	settings_panel.offset_left = -140
	settings_panel.offset_right = 140
	settings_panel.offset_top = -85
	settings_panel.offset_bottom = 85
	add_child(settings_panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	settings_panel.add_child(box)

	var hdr := Label.new()
	hdr.text = "SETTINGS"
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 12)
	box.add_child(hdr)

	var mlbl := Label.new()
	mlbl.text = "Music Volume"
	mlbl.add_theme_font_size_override("font_size", 9)
	box.add_child(mlbl)
	var mslider := HSlider.new()
	mslider.min_value = 0.0
	mslider.max_value = 1.0
	mslider.step = 0.05
	mslider.value = AudioManager.music_volume
	mslider.value_changed.connect(func(v): AudioManager.set_volumes(v, AudioManager.sfx_volume))
	box.add_child(mslider)

	var slbl := Label.new()
	slbl.text = "Sound Effects Volume"
	slbl.add_theme_font_size_override("font_size", 9)
	box.add_child(slbl)
	var sslider := HSlider.new()
	sslider.min_value = 0.0
	sslider.max_value = 1.0
	sslider.step = 0.05
	sslider.value = AudioManager.sfx_volume
	sslider.value_changed.connect(func(v): AudioManager.set_volumes(AudioManager.music_volume, v))
	box.add_child(sslider)

	var joy_chk := CheckButton.new()
	joy_chk.text = "Dynamic Touch Joystick"
	joy_chk.button_pressed = SaveManager.touch_joystick_dynamic
	joy_chk.add_theme_font_size_override("font_size", 9)
	joy_chk.toggled.connect(func(on): SaveManager.touch_joystick_dynamic = on)
	box.add_child(joy_chk)

	var close := Button.new()
	close.text = "Save & Close"
	UITheme.style_button(close, 10)
	close.pressed.connect(func():
		SaveManager.save_settings()
		settings_panel.visible = false
	)
	box.add_child(close)

func _on_continue() -> void:
	AudioManager.play_sfx("ui_click")
	SaveManager.load_game()

func _on_new_game() -> void:
	AudioManager.play_sfx("ui_click")
	GameManager.start_new_game()

func _open_settings() -> void:
	AudioManager.play_sfx("ui_click")
	settings_panel.visible = true
