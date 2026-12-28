extends Node

var music_player: AudioStreamPlayer
var env_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []

var current_music_name: String = ""
var current_env_name: String = ""
var music_volume: float = 0.8
var sfx_volume: float = 0.85

var _sfx_cache := {}
var _music_cache := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	env_player = AudioStreamPlayer.new()
	add_child(env_player)
	for i in range(8):
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)
	_apply_volumes()

func _apply_volumes() -> void:
	music_player.volume_db = linear_to_db(max(0.001, music_volume * 0.65)) if music_volume > 0.01 else -80.0
	env_player.volume_db = linear_to_db(max(0.001, sfx_volume * 0.45)) if sfx_volume > 0.01 else -80.0
	for p in sfx_players:
		p.volume_db = linear_to_db(max(0.001, sfx_volume)) if sfx_volume > 0.01 else -80.0

func set_volumes(m_vol: float, s_vol: float) -> void:
	music_volume = clamp(m_vol, 0.0, 1.0)
	sfx_volume = clamp(s_vol, 0.0, 1.0)
	_apply_volumes()

func play_music(track_name: String) -> void:
	if track_name == current_music_name and music_player.playing:
		return
	var path := "res://assets/audio/music/%s.wav" % track_name
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = _music_cache.get(track_name)
	if stream == null:
		stream = load(path)
		if stream is AudioStreamWAV:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_end = int(stream.get_length() * stream.mix_rate)
		_music_cache[track_name] = stream
	current_music_name = track_name
	music_player.stream = stream
	music_player.play()

func play_env_loop(env_name: String) -> void:
	if env_name == "":
		current_env_name = ""
		env_player.stop()
		return
	if env_name == current_env_name and env_player.playing:
		return
	var path := "res://assets/audio/sfx/%s.wav" % env_name
	if not ResourceLoader.exists(path):
		return
	var stream := load(path)
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = int(stream.get_length() * stream.mix_rate)
	current_env_name = env_name
	env_player.stream = stream
	env_player.play()

func play_sfx(sfx_name: String, pitch_jitter: float = 0.06) -> void:
	if sfx_volume <= 0.01:
		return
	var path := "res://assets/audio/sfx/%s.wav" % sfx_name
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStream = _sfx_cache.get(sfx_name)
	if stream == null:
		stream = load(path)
		_sfx_cache[sfx_name] = stream
	for p in sfx_players:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
			p.play()
			return
	sfx_players[0].stream = stream
	sfx_players[0].pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	sfx_players[0].play()
