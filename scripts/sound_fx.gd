extends Node
class_name SoundFX

const MIX_RATE := 22050

var _rifle_stream: AudioStreamWAV
var _smg_stream: AudioStreamWAV
var _sniper_stream: AudioStreamWAV
var _pistol_stream: AudioStreamWAV
var _knife_stream: AudioStreamWAV
var _reload_stream: AudioStreamWAV
var _swap_stream: AudioStreamWAV
var _explosion_stream: AudioStreamWAV
var _smoke_stream: AudioStreamWAV
var _flash_stream: AudioStreamWAV
var _hit_stream: AudioStreamWAV
var _headshot_stream: AudioStreamWAV
var _kill_stream: AudioStreamWAV
var _footstep_stone_stream: AudioStreamWAV
var _footstep_grass_stream: AudioStreamWAV
var _footstep_metal_stream: AudioStreamWAV
var _jump_stream: AudioStreamWAV
var _glass_stream: AudioStreamWAV
var _door_stream: AudioStreamWAV
var _click_stream: AudioStreamWAV
var _music_loop: AudioStreamWAV
var _music_player: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_rifle_stream = _build_gun_sound(0.24, 155.0, 48.0, 0.26, 1.45)
	_smg_stream = _build_gun_sound(0.14, 195.0, 65.0, 0.34, 1.30)
	_sniper_stream = _build_gun_sound(0.42, 110.0, 32.0, 0.16, 1.85)
	_pistol_stream = _build_gun_sound(0.17, 175.0, 58.0, 0.30, 1.35)
	_knife_stream = _build_knife_sound()
	_reload_stream = _build_reload_sound()
	_swap_stream = _build_swap_sound()
	_explosion_stream = _build_explosion_sound()
	_smoke_stream = _build_smoke_sound()
	_flash_stream = _build_flash_sound()
	_hit_stream = _build_hitmarker()
	_headshot_stream = _build_headshot_sound()
	_kill_stream = _build_kill_chime()
	_footstep_stone_stream = _build_footstep(0.14, 95.0, 0.22)
	_footstep_grass_stream = _build_footstep(0.22, 65.0, 0.45)
	_footstep_metal_stream = _build_footstep(0.16, 240.0, 0.12)
	_jump_stream = _build_jump()
	_glass_stream = _build_glass_sound()
	_door_stream = _build_door_sound()
	_click_stream = _build_ui_click()
	_music_loop = _build_ambient_pulse()

	_music_player = AudioStreamPlayer.new()
	_music_player.stream = _music_loop
	_music_player.volume_db = -18.0
	_music_player.bus = "Master"
	add_child(_music_player)


func set_music_enabled(enabled: bool, in_match: bool = false) -> void:
	if not is_instance_valid(_music_player):
		return
	if not enabled:
		_music_player.stop()
		return
	_music_player.volume_db = -21.0 if in_match else -15.0
	if not _music_player.playing:
		_music_player.play()


func _play_stream(stream: AudioStreamWAV, volume_db: float = 0.0, pitch_min: float = 0.96, pitch_max: float = 1.04) -> void:
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = _rng.randf_range(pitch_min, pitch_max)
	p.bus = "Master"
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func play_gunshot(weapon_id: int = 0) -> void:
	match weapon_id:
		1:
			_play_stream(_smg_stream, -3.5, 0.96, 1.06)
		2:
			_play_stream(_sniper_stream, -0.5, 0.95, 1.02)
		3:
			_play_stream(_pistol_stream, -3.0, 0.96, 1.05)
		4:
			_play_stream(_knife_stream, -2.5, 0.95, 1.08)
		_:
			_play_stream(_rifle_stream, -2.5, 0.94, 1.06)


func play_weapon_swap() -> void:
	_play_stream(_swap_stream, -5.0, 0.97, 1.04)


func play_reload() -> void:
	_play_stream(_reload_stream, -4.0, 0.98, 1.03)


func play_explosion() -> void:
	_play_stream(_explosion_stream, 1.5, 0.90, 1.05)


func play_smoke() -> void:
	_play_stream(_smoke_stream, -3.0, 0.94, 1.06)


func play_flash() -> void:
	_play_stream(_flash_stream, -1.0, 0.97, 1.04)


func play_hit() -> void:
	_play_stream(_hit_stream, -1.0, 0.98, 1.05)


func play_headshot() -> void:
	_play_stream(_headshot_stream, 0.5, 0.98, 1.04)


func play_kill() -> void:
	_play_stream(_kill_stream, 0.0, 1.0, 1.0)


func play_footstep(sprinting: bool = false, surface_type: int = 0) -> void:
	var stream: AudioStreamWAV = _footstep_stone_stream
	if surface_type == 1:
		stream = _footstep_grass_stream
	elif surface_type == 2:
		stream = _footstep_metal_stream
	_play_stream(stream, -8.5 if sprinting else -12.0, 1.05 if sprinting else 0.92, 1.18 if sprinting else 1.04)


func play_jump() -> void:
	_play_stream(_jump_stream, -7.0, 0.96, 1.04)


func play_glass_break() -> void:
	_play_stream(_glass_stream, -2.0, 0.95, 1.08)


func play_door_toggle() -> void:
	_play_stream(_door_stream, -4.0, 0.96, 1.04)


func play_click() -> void:
	_play_stream(_click_stream, -4.0, 0.98, 1.02)


func _pack_pcm16(samples: PackedFloat32Array, loop_mode: AudioStreamWAV.LoopMode = AudioStreamWAV.LOOP_DISABLED) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v: int = int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.loop_mode = loop_mode
	wav.data = data
	return wav


func _build_gun_sound(duration: float, start_freq: float, end_freq: float, lp_alpha: float, drive: float) -> AudioStreamWAV:
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	var lp: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var env_crack: float = exp(-t * 58.0)
		var env_body: float = exp(-t * 22.0)
		var env_tail: float = exp(-t * 11.0)
		var white: float = _rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, lp_alpha)
		var sub_punch: float = sin(TAU * (start_freq * exp(-t * 18.0) + end_freq) * t) * exp(-t * 30.0)
		var sample: float = white * env_crack * 0.72 + lp * env_body * 0.65 + sub_punch * 0.85 + white * env_tail * 0.14
		buf[i] = tanh(sample * drive)
	return _pack_pcm16(buf)


func _build_knife_sound() -> AudioStreamWAV:
	var duration: float = 0.16
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var ring: float = sin(TAU * (1850.0 + t * 2400.0) * t) * exp(-t * 26.0) * 0.45
		var slash: float = _rng.randf_range(-1.0, 1.0) * sin(minf(t / 0.04, 1.0) * PI * 0.5) * exp(-t * 24.0) * 0.65
		buf[i] = clampf(ring + slash, -1.0, 1.0)
	return _pack_pcm16(buf)


func _build_swap_sound() -> AudioStreamWAV:
	var duration: float = 0.14
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var click: float = sin(TAU * (640.0 + t * 1800.0) * t) * exp(-t * 38.0) * 0.5
		buf[i] = clampf(click, -1.0, 1.0)
	return _pack_pcm16(buf)


func _build_reload_sound() -> AudioStreamWAV:
	var duration: float = 0.36
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var s: float = 0.0
		if t < 0.10:
			s += sin(TAU * 920.0 * t) * exp(-t * 50.0) * 0.45
		elif t > 0.18 and t < 0.34:
			var lt: float = t - 0.18
			s += sin(TAU * 1380.0 * lt) * exp(-lt * 45.0) * 0.55
			s += _rng.randf_range(-0.3, 0.3) * exp(-lt * 60.0)
		buf[i] = clampf(s, -1.0, 1.0)
	return _pack_pcm16(buf)


func _build_explosion_sound() -> AudioStreamWAV:
	var duration: float = 0.65
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	var lp: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var white: float = _rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, 0.09)
		var boom: float = sin(TAU * (72.0 * exp(-t * 6.5) + 28.0) * t) * exp(-t * 6.5)
		var env: float = exp(-t * 5.2)
		buf[i] = tanh((lp * 1.4 * env + boom * 1.1) * 1.35)
	return _pack_pcm16(buf)


func _build_smoke_sound() -> AudioStreamWAV:
	var duration: float = 0.55
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	var hp: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var n: float = _rng.randf_range(-1.0, 1.0)
		hp = n - lerpf(hp, n, 0.25)
		var env: float = sin(minf(t / 0.08, 1.0) * PI * 0.5) * exp(-t * 3.2)
		buf[i] = clampf(hp * env * 0.75, -1.0, 1.0)
	return _pack_pcm16(buf)


func _build_flash_sound() -> AudioStreamWAV:
	var duration: float = 0.45
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var ring: float = sin(TAU * 2950.0 * t) * exp(-t * 6.0) * 0.42
		var pop: float = _rng.randf_range(-1.0, 1.0) * exp(-t * 38.0) * 0.9
		buf[i] = tanh((ring + pop) * 1.2)
	return _pack_pcm16(buf)


func _build_hitmarker() -> AudioStreamWAV:
	var duration: float = 0.09
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var env: float = exp(-t * 55.0)
		var tone: float = sin(TAU * 1420.0 * t) * 0.55 + sin(TAU * 2350.0 * t) * 0.35
		var snap: float = _rng.randf_range(-1.0, 1.0) * exp(-t * 110.0) * 0.45
		buf[i] = (tone * env + snap) * 0.85
	return _pack_pcm16(buf)


func _build_headshot_sound() -> AudioStreamWAV:
	var duration: float = 0.14
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var env: float = exp(-t * 32.0)
		buf[i] = (sin(TAU * 2150.0 * t) * 0.6 + sin(TAU * 3220.0 * t) * 0.4) * env * 0.9
	return _pack_pcm16(buf)


func _build_kill_chime() -> AudioStreamWAV:
	var duration: float = 0.22
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var freq: float = 880.0 if t < 0.085 else 1318.5
		var local_t: float = t if t < 0.085 else (t - 0.085)
		var env: float = exp(-local_t * 22.0)
		buf[i] = (sin(TAU * freq * t) * 0.6 + sin(TAU * freq * 1.5 * t) * 0.22) * env * 0.85
	return _pack_pcm16(buf)


func _build_footstep(duration: float, base_freq: float, lp_alpha: float) -> AudioStreamWAV:
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	var lp: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var env: float = exp(-t * 42.0)
		var white: float = _rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, lp_alpha)
		var thud: float = sin(TAU * (base_freq * exp(-t * 18.0) + 36.0) * t) * exp(-t * 34.0)
		buf[i] = (lp * 0.72 + thud * 0.68 + white * exp(-t * 85.0) * 0.20) * env
	return _pack_pcm16(buf)


func _build_jump() -> AudioStreamWAV:
	var duration: float = 0.14
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	var lp: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var env: float = sin(minf(t / 0.03, 1.0) * PI * 0.5) * exp(-t * 24.0)
		var white: float = _rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, 0.20)
		var whoosh: float = sin(TAU * (120.0 + t * 420.0) * t) * 0.35
		buf[i] = (lp * 0.65 + whoosh) * env
	return _pack_pcm16(buf)


func _build_glass_sound() -> AudioStreamWAV:
	var duration: float = 0.26
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var shimmer: float = sin(TAU * (3400.0 + sin(t * 95.0) * 700.0) * t) * exp(-t * 18.0) * 0.45
		var shard: float = _rng.randf_range(-1.0, 1.0) * exp(-t * 28.0) * 0.55
		buf[i] = clampf(shimmer + shard, -1.0, 1.0)
	return _pack_pcm16(buf)


func _build_door_sound() -> AudioStreamWAV:
	var duration: float = 0.20
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var clunk: float = sin(TAU * (160.0 * exp(-t * 12.0) + 65.0) * t) * exp(-t * 22.0) * 0.75
		buf[i] = clampf(clunk, -1.0, 1.0)
	return _pack_pcm16(buf)


func _build_ui_click() -> AudioStreamWAV:
	var duration: float = 0.055
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var env: float = exp(-t * 75.0)
		buf[i] = sin(TAU * 1050.0 * t) * env * 0.65
	return _pack_pcm16(buf)


func _build_ambient_pulse() -> AudioStreamWAV:
	var duration: float = 4.0
	var count: int = int(MIX_RATE * duration)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i in range(count):
		var t: float = float(i) / float(MIX_RATE)
		var beat: float = fmod(t, 0.5)
		var pulse: float = exp(-beat * 14.0) * sin(TAU * 110.0 * t) * 0.22
		var pad: float = sin(TAU * 220.0 * t) * 0.08 + sin(TAU * 330.0 * t) * 0.05
		buf[i] = clampf(pulse + pad, -1.0, 1.0)
	return _pack_pcm16(buf, AudioStreamWAV.LOOP_FORWARD)
