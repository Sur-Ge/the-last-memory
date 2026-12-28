extends Node2D

@onready var canvas_mod: CanvasModulate = $CanvasModulate
@onready var fog_rect: ColorRect = $WeatherLayer/FogRect
@onready var rain_particles: CPUParticles2D = $WeatherLayer/RainParticles
@onready var snow_particles: CPUParticles2D = $WeatherLayer/SnowParticles
@onready var firefly_particles: CPUParticles2D = $WeatherLayer/FireflyParticles

func _ready() -> void:
	TimeWeatherManager.weather_changed.connect(_on_weather_changed)
	_on_weather_changed(TimeWeatherManager.weather)

func _process(delta: float) -> void:
	var target := TimeWeatherManager.get_ambient_color()
	if GameManager.current_region == "sanctuary_last_memory":
		target = Color(0.55, 0.58, 0.78)
	elif GameManager.current_region == "ashen_forest":
		target = target.lerp(Color(0.58, 0.50, 0.48), 0.5)
	canvas_mod.color = canvas_mod.color.lerp(target, delta * 2.5)

	var night := TimeWeatherManager.is_night()
	firefly_particles.emitting = night and GameManager.current_region in ["whispering_forest", "valley_of_waters", "village_forgotten"]

func _on_weather_changed(w: String) -> void:
	var mat := fog_rect.material as ShaderMaterial
	rain_particles.emitting = (w == "rain")
	snow_particles.emitting = (w in ["snow", "ash"])
	if w == "ash":
		snow_particles.color = Color(0.95, 0.55, 0.25, 0.75)
	else:
		snow_particles.color = Color(0.9, 0.95, 1.0, 0.75)

	if mat:
		match w:
			"clear":
				mat.set_shader_parameter("density", 0.08)
			"mist":
				mat.set_shader_parameter("density", 0.48)
				mat.set_shader_parameter("fog_color", Color(0.78, 0.85, 0.92, 0.35))
			"rain":
				mat.set_shader_parameter("density", 0.30)
				mat.set_shader_parameter("fog_color", Color(0.55, 0.65, 0.78, 0.32))
			"ash":
				mat.set_shader_parameter("density", 0.62)
				mat.set_shader_parameter("fog_color", Color(0.45, 0.38, 0.36, 0.44))
			"snow":
				mat.set_shader_parameter("density", 0.26)
				mat.set_shader_parameter("fog_color", Color(0.84, 0.90, 0.98, 0.28))
