extends Node

signal time_changed(hour: float)
signal weather_changed(weather: String)

# 0.0 to 24.0 (start at morning ~8.5)
var hour: float = 8.5
# Real seconds per full 24h cycle = 240s (4 minutes)
var day_length_seconds: float = 240.0
var weather: String = "clear"  # clear, mist, rain, ash, snow
var region_forced_weather: String = ""
var _weather_timer: float = 0.0
var paused: bool = false

func _process(delta: float) -> void:
	if paused or GameManager.in_menu or not GameManager.in_game:
		return
	hour += (24.0 / day_length_seconds) * delta
	if hour >= 24.0:
		hour -= 24.0
	time_changed.emit(hour)

	if region_forced_weather == "":
		_weather_timer -= delta
		if _weather_timer <= 0.0:
			_weather_timer = randf_range(45.0, 85.0)
			var roll := randf()
			if roll < 0.55:
				set_weather("clear")
			elif roll < 0.80:
				set_weather("mist")
			else:
				set_weather("rain")

func set_region_weather(forced: String) -> void:
	region_forced_weather = forced
	if forced != "":
		set_weather(forced)
	else:
		set_weather("clear")
		_weather_timer = 40.0

func set_weather(w: String) -> void:
	if weather == w:
		return
	weather = w
	weather_changed.emit(weather)
	if weather == "rain":
		AudioManager.play_env_loop("rain_loop")
	elif AudioManager.current_env_name == "rain_loop":
		AudioManager.play_env_loop("")

func is_night() -> bool:
	return hour < 5.5 or hour >= 19.5

func get_ambient_color() -> Color:
	# Smooth color-temperature curve over 24h
	var c: Color
	if hour < 5.0:
		c = Color(0.24, 0.28, 0.46)
	elif hour < 7.5:
		var t := (hour - 5.0) / 2.5
		c = Color(0.24, 0.28, 0.46).lerp(Color(1.0, 0.84, 0.72), t)
	elif hour < 10.0:
		var t := (hour - 7.5) / 2.5
		c = Color(1.0, 0.84, 0.72).lerp(Color(1.0, 1.0, 0.98), t)
	elif hour < 16.5:
		c = Color(1.0, 1.0, 0.98)
	elif hour < 19.0:
		var t := (hour - 16.5) / 2.5
		c = Color(1.0, 1.0, 0.98).lerp(Color(0.95, 0.65, 0.50), t)
	elif hour < 21.0:
		var t := (hour - 19.0) / 2.0
		c = Color(0.95, 0.65, 0.50).lerp(Color(0.24, 0.28, 0.46), t)
	else:
		c = Color(0.24, 0.28, 0.46)

	if weather == "rain":
		c = c.lerp(Color(0.55, 0.63, 0.76), 0.35)
	elif weather == "ash":
		c = c.lerp(Color(0.66, 0.54, 0.50), 0.42)
	elif weather == "snow":
		c = c.lerp(Color(0.76, 0.84, 0.95), 0.28)
	return c

func get_time_label() -> String:
	var h := int(floor(hour))
	var m := int((hour - h) * 60.0)
	var period := "AM" if h < 12 else "PM"
	var disp_h := h % 12
	if disp_h == 0:
		disp_h = 12
	return "%d:%02d %s" % [disp_h, m, period]

func advance_to_morning() -> void:
	hour = 7.0
	time_changed.emit(hour)
