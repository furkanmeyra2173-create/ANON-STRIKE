extends RefCounted
class_name GameSettings

const SAVE_PATH := "user://anon_strike_settings_v6.cfg"

var graphics_preset: int = 2
var fps_limit: int = 60
var resolution_scale: float = 0.90
var shadow_quality: int = 1
var texture_quality: int = 2
var effect_quality: int = 2
var aa_mode: int = 1
var shadows_enabled: bool = false
var vsync_enabled: bool = true
var motion_blur_enabled: bool = false
var bloom_enabled: bool = false
var fog_enabled: bool = true
var weather_mode: int = 0
var performance_mode: bool = false
var battery_saver: bool = false

var master_volume_db: float = 0.0
var sfx_volume_db: float = 0.0
var music_volume_db: float = -6.0
var sfx_muted: bool = false
var music_muted: bool = false
var voice_chat_enabled: bool = true

var look_sensitivity: float = 1.0
var ads_sensitivity: float = 0.72
var scope_sensitivity: float = 0.48
var gyro_enabled: bool = false
var gyro_sensitivity: float = 0.85
var auto_fire_enabled: bool = false
var vibration_enabled: bool = true
var left_handed_hud: bool = false
var hud_scale: float = 1.0
var hud_alpha: float = 0.90
var control_profile: int = 0
var joystick_offset: Vector2 = Vector2.ZERO
var fire_btn_offset: Vector2 = Vector2.ZERO
var jump_btn_offset: Vector2 = Vector2.ZERO

var selected_team: int = 0
var auto_team_select: bool = false
var team_balance_enabled: bool = true
var team_locked: bool = false
var selected_map_index: int = 0
var selected_skin: int = 0
var selected_knife_skin: int = 0
var selected_outfit: int = 0
var selected_gloves: int = 0
var selected_card: int = 0
var selected_frame: int = 0
var selected_spray: int = 0
var selected_sticker: int = 0
var player_ready: bool = false
var lobby_private: bool = false
var custom_room_code: String = "ANON-404"
var room_password: String = ""
var room_max_players: int = 10

var server_region: String = "EU-CENTRAL"
var player_name: String = "ANON_OPERATIVE"
var player_xp: int = 240
var player_level: int = 3
var battle_pass_tier: int = 4
var battle_pass_xp: int = 140
var daily_reward_claimed: bool = false
var total_kills: int = 0
var total_deaths: int = 0
var total_assists: int = 0
var total_headshots: int = 0
var total_damage_dealt: int = 0
var total_shots_fired: int = 0
var total_shots_hit: int = 0
var total_matches: int = 0
var credits: int = 1850
var owned_items: Array[String] = ["skin_0", "skin_1", "knife_0", "outfit_0", "glove_0", "card_0", "frame_0"]
var purchase_history: Array[String] = ["Kayıt Bonusu: Vanguard Gold (Ücretsiz)"]
var blocked_players: Array[String] = []
var reported_players: Array[String] = []
var error_logs: Array[String] = []


func log_error(msg: String) -> void:
	var entry: String = "[%s] %s" % [Time.get_datetime_string_from_system(), msg]
	error_logs.append(entry)
	if error_logs.size() > 50:
		error_logs.remove_at(0)


func auto_detect_hardware() -> void:
	var cores: int = OS.get_processor_count()
	# Godot 4: get_static_memory_peak_usage() returns bytes (debug builds only)
	var mem_mb: int = int(OS.get_static_memory_peak_usage() / (1024 * 1024))
	# Prefer physical RAM from get_memory_info when available
	var mem_info: Dictionary = OS.get_memory_info()
	if mem_info.has("physical") and int(mem_info["physical"]) > 0:
		mem_mb = int(mem_info["physical"] / (1024 * 1024))
	if OS.has_feature("mobile") or cores <= 4 or mem_mb < 3500:
		graphics_preset = 1
		fps_limit = 60
		resolution_scale = 0.80
		shadows_enabled = false
		shadow_quality = 0
	elif cores >= 8:
		graphics_preset = 3
		fps_limit = 90
		resolution_scale = 1.0
		shadows_enabled = true
		shadow_quality = 2
	else:
		graphics_preset = 2
		fps_limit = 60
		resolution_scale = 0.90
		shadows_enabled = false
		shadow_quality = 1
	save_to_disk()


func reset_graphics_defaults() -> void:
	graphics_preset = 2
	fps_limit = 60
	resolution_scale = 0.90
	shadow_quality = 1
	texture_quality = 2
	effect_quality = 2
	aa_mode = 1
	shadows_enabled = false
	vsync_enabled = true
	motion_blur_enabled = false
	bloom_enabled = false
	fog_enabled = true
	performance_mode = false
	battery_saver = false
	save_to_disk()


func reset_controls_defaults() -> void:
	look_sensitivity = 1.0
	ads_sensitivity = 0.72
	scope_sensitivity = 0.48
	gyro_enabled = false
	gyro_sensitivity = 0.85
	auto_fire_enabled = false
	vibration_enabled = true
	left_handed_hud = false
	hud_scale = 1.0
	hud_alpha = 0.90
	control_profile = 0
	joystick_offset = Vector2.ZERO
	fire_btn_offset = Vector2.ZERO
	jump_btn_offset = Vector2.ZERO
	save_to_disk()


func load_from_disk() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	graphics_preset = int(cfg.get_value("graphics", "preset", graphics_preset))
	fps_limit = int(cfg.get_value("graphics", "fps_limit", fps_limit))
	resolution_scale = float(cfg.get_value("graphics", "resolution_scale", resolution_scale))
	shadow_quality = int(cfg.get_value("graphics", "shadow_quality", shadow_quality))
	texture_quality = int(cfg.get_value("graphics", "texture_quality", texture_quality))
	effect_quality = int(cfg.get_value("graphics", "effect_quality", effect_quality))
	aa_mode = int(cfg.get_value("graphics", "aa_mode", aa_mode))
	shadows_enabled = bool(cfg.get_value("graphics", "shadows_enabled", shadows_enabled))
	vsync_enabled = bool(cfg.get_value("graphics", "vsync_enabled", vsync_enabled))
	motion_blur_enabled = bool(cfg.get_value("graphics", "motion_blur_enabled", motion_blur_enabled))
	bloom_enabled = bool(cfg.get_value("graphics", "bloom_enabled", bloom_enabled))
	fog_enabled = bool(cfg.get_value("graphics", "fog_enabled", fog_enabled))
	weather_mode = int(cfg.get_value("graphics", "weather_mode", weather_mode))
	performance_mode = bool(cfg.get_value("graphics", "performance_mode", performance_mode))
	battery_saver = bool(cfg.get_value("graphics", "battery_saver", battery_saver))

	master_volume_db = float(cfg.get_value("audio", "master_volume_db", master_volume_db))
	sfx_volume_db = float(cfg.get_value("audio", "sfx_volume_db", sfx_volume_db))
	music_volume_db = float(cfg.get_value("audio", "music_volume_db", music_volume_db))
	sfx_muted = bool(cfg.get_value("audio", "sfx_muted", sfx_muted))
	music_muted = bool(cfg.get_value("audio", "music_muted", music_muted))
	voice_chat_enabled = bool(cfg.get_value("audio", "voice_chat_enabled", voice_chat_enabled))

	look_sensitivity = float(cfg.get_value("controls", "look_sensitivity", look_sensitivity))
	ads_sensitivity = float(cfg.get_value("controls", "ads_sensitivity", ads_sensitivity))
	scope_sensitivity = float(cfg.get_value("controls", "scope_sensitivity", scope_sensitivity))
	gyro_enabled = bool(cfg.get_value("controls", "gyro_enabled", gyro_enabled))
	gyro_sensitivity = float(cfg.get_value("controls", "gyro_sensitivity", gyro_sensitivity))
	auto_fire_enabled = bool(cfg.get_value("controls", "auto_fire_enabled", auto_fire_enabled))
	vibration_enabled = bool(cfg.get_value("controls", "vibration_enabled", vibration_enabled))
	left_handed_hud = bool(cfg.get_value("controls", "left_handed_hud", left_handed_hud))
	hud_scale = float(cfg.get_value("controls", "hud_scale", hud_scale))
	hud_alpha = float(cfg.get_value("controls", "hud_alpha", hud_alpha))
	control_profile = int(cfg.get_value("controls", "control_profile", control_profile))

	selected_team = int(cfg.get_value("loadout", "selected_team", selected_team))
	auto_team_select = bool(cfg.get_value("loadout", "auto_team_select", auto_team_select))
	team_balance_enabled = bool(cfg.get_value("loadout", "team_balance_enabled", team_balance_enabled))
	team_locked = bool(cfg.get_value("loadout", "team_locked", team_locked))
	selected_map_index = int(cfg.get_value("loadout", "selected_map_index", selected_map_index))
	selected_skin = int(cfg.get_value("loadout", "selected_skin", selected_skin))
	selected_knife_skin = int(cfg.get_value("loadout", "selected_knife_skin", selected_knife_skin))
	selected_outfit = int(cfg.get_value("loadout", "selected_outfit", selected_outfit))
	selected_gloves = int(cfg.get_value("loadout", "selected_gloves", selected_gloves))
	selected_card = int(cfg.get_value("loadout", "selected_card", selected_card))
	selected_frame = int(cfg.get_value("loadout", "selected_frame", selected_frame))
	selected_spray = int(cfg.get_value("loadout", "selected_spray", selected_spray))
	selected_sticker = int(cfg.get_value("loadout", "selected_sticker", selected_sticker))
	lobby_private = bool(cfg.get_value("loadout", "lobby_private", lobby_private))
	custom_room_code = str(cfg.get_value("loadout", "custom_room_code", custom_room_code))
	room_password = str(cfg.get_value("loadout", "room_password", room_password))
	room_max_players = int(cfg.get_value("loadout", "room_max_players", room_max_players))

	server_region = str(cfg.get_value("profile", "server_region", server_region))
	player_name = str(cfg.get_value("profile", "player_name", player_name))
	player_xp = int(cfg.get_value("profile", "player_xp", player_xp))
	player_level = int(cfg.get_value("profile", "player_level", player_level))
	battle_pass_tier = int(cfg.get_value("profile", "battle_pass_tier", battle_pass_tier))
	battle_pass_xp = int(cfg.get_value("profile", "battle_pass_xp", battle_pass_xp))
	daily_reward_claimed = bool(cfg.get_value("profile", "daily_reward_claimed", daily_reward_claimed))
	total_kills = int(cfg.get_value("profile", "total_kills", total_kills))
	total_deaths = int(cfg.get_value("profile", "total_deaths", total_deaths))
	total_assists = int(cfg.get_value("profile", "total_assists", total_assists))
	total_headshots = int(cfg.get_value("profile", "total_headshots", total_headshots))
	total_damage_dealt = int(cfg.get_value("profile", "total_damage_dealt", total_damage_dealt))
	total_shots_fired = int(cfg.get_value("profile", "total_shots_fired", total_shots_fired))
	total_shots_hit = int(cfg.get_value("profile", "total_shots_hit", total_shots_hit))
	total_matches = int(cfg.get_value("profile", "total_matches", total_matches))
	credits = int(cfg.get_value("profile", "credits", credits))

	var loaded_owned = cfg.get_value("profile", "owned_items", owned_items)
	if loaded_owned is Array:
		owned_items.clear()
		for it in loaded_owned:
			owned_items.append(str(it))

	var loaded_hist = cfg.get_value("profile", "purchase_history", purchase_history)
	if loaded_hist is Array:
		purchase_history.clear()
		for h in loaded_hist:
			purchase_history.append(str(h))

	var loaded_blk = cfg.get_value("profile", "blocked_players", blocked_players)
	if loaded_blk is Array:
		blocked_players.clear()
		for bp in loaded_blk:
			blocked_players.append(str(bp))


func save_to_disk() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("graphics", "preset", graphics_preset)
	cfg.set_value("graphics", "fps_limit", fps_limit)
	cfg.set_value("graphics", "resolution_scale", resolution_scale)
	cfg.set_value("graphics", "shadow_quality", shadow_quality)
	cfg.set_value("graphics", "texture_quality", texture_quality)
	cfg.set_value("graphics", "effect_quality", effect_quality)
	cfg.set_value("graphics", "aa_mode", aa_mode)
	cfg.set_value("graphics", "shadows_enabled", shadows_enabled)
	cfg.set_value("graphics", "vsync_enabled", vsync_enabled)
	cfg.set_value("graphics", "motion_blur_enabled", motion_blur_enabled)
	cfg.set_value("graphics", "bloom_enabled", bloom_enabled)
	cfg.set_value("graphics", "fog_enabled", fog_enabled)
	cfg.set_value("graphics", "weather_mode", weather_mode)
	cfg.set_value("graphics", "performance_mode", performance_mode)
	cfg.set_value("graphics", "battery_saver", battery_saver)

	cfg.set_value("audio", "master_volume_db", master_volume_db)
	cfg.set_value("audio", "sfx_volume_db", sfx_volume_db)
	cfg.set_value("audio", "music_volume_db", music_volume_db)
	cfg.set_value("audio", "sfx_muted", sfx_muted)
	cfg.set_value("audio", "music_muted", music_muted)
	cfg.set_value("audio", "voice_chat_enabled", voice_chat_enabled)

	cfg.set_value("controls", "look_sensitivity", look_sensitivity)
	cfg.set_value("controls", "ads_sensitivity", ads_sensitivity)
	cfg.set_value("controls", "scope_sensitivity", scope_sensitivity)
	cfg.set_value("controls", "gyro_enabled", gyro_enabled)
	cfg.set_value("controls", "gyro_sensitivity", gyro_sensitivity)
	cfg.set_value("controls", "auto_fire_enabled", auto_fire_enabled)
	cfg.set_value("controls", "vibration_enabled", vibration_enabled)
	cfg.set_value("controls", "left_handed_hud", left_handed_hud)
	cfg.set_value("controls", "hud_scale", hud_scale)
	cfg.set_value("controls", "hud_alpha", hud_alpha)
	cfg.set_value("controls", "control_profile", control_profile)

	cfg.set_value("loadout", "selected_team", selected_team)
	cfg.set_value("loadout", "auto_team_select", auto_team_select)
	cfg.set_value("loadout", "team_balance_enabled", team_balance_enabled)
	cfg.set_value("loadout", "team_locked", team_locked)
	cfg.set_value("loadout", "selected_map_index", selected_map_index)
	cfg.set_value("loadout", "selected_skin", selected_skin)
	cfg.set_value("loadout", "selected_knife_skin", selected_knife_skin)
	cfg.set_value("loadout", "selected_outfit", selected_outfit)
	cfg.set_value("loadout", "selected_gloves", selected_gloves)
	cfg.set_value("loadout", "selected_card", selected_card)
	cfg.set_value("loadout", "selected_frame", selected_frame)
	cfg.set_value("loadout", "selected_spray", selected_spray)
	cfg.set_value("loadout", "selected_sticker", selected_sticker)
	cfg.set_value("loadout", "lobby_private", lobby_private)
	cfg.set_value("loadout", "custom_room_code", custom_room_code)
	cfg.set_value("loadout", "room_password", room_password)
	cfg.set_value("loadout", "room_max_players", room_max_players)

	cfg.set_value("profile", "server_region", server_region)
	cfg.set_value("profile", "player_name", player_name)
	cfg.set_value("profile", "player_xp", player_xp)
	cfg.set_value("profile", "player_level", player_level)
	cfg.set_value("profile", "battle_pass_tier", battle_pass_tier)
	cfg.set_value("profile", "battle_pass_xp", battle_pass_xp)
	cfg.set_value("profile", "daily_reward_claimed", daily_reward_claimed)
	cfg.set_value("profile", "total_kills", total_kills)
	cfg.set_value("profile", "total_deaths", total_deaths)
	cfg.set_value("profile", "total_assists", total_assists)
	cfg.set_value("profile", "total_headshots", total_headshots)
	cfg.set_value("profile", "total_damage_dealt", total_damage_dealt)
	cfg.set_value("profile", "total_shots_fired", total_shots_fired)
	cfg.set_value("profile", "total_shots_hit", total_shots_hit)
	cfg.set_value("profile", "total_matches", total_matches)
	cfg.set_value("profile", "credits", credits)
	cfg.set_value("profile", "owned_items", owned_items)
	cfg.set_value("profile", "purchase_history", purchase_history)
	cfg.set_value("profile", "blocked_players", blocked_players)
	cfg.save(SAVE_PATH)


func apply_runtime_settings(viewport: Viewport, sun_light: DirectionalLight3D, world_env: WorldEnvironment) -> void:
	var effective_fps: int = fps_limit
	if battery_saver and (effective_fps == 0 or effective_fps > 60):
		effective_fps = 60
	Engine.max_fps = effective_fps
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync_enabled else DisplayServer.VSYNC_DISABLED)

	var scale_1d: float = resolution_scale
	if performance_mode:
		scale_1d = minf(scale_1d, 0.72)
	elif battery_saver:
		scale_1d = minf(scale_1d, 0.75)

	# Project uses GL Compatibility — SSR and screen-space AA are not supported.
	var is_compatibility: bool = true
	if is_instance_valid(viewport):
		viewport.scaling_3d_scale = clampf(scale_1d, 0.5, 1.35)
		# Never use SCREEN_SPACE_AA on Compatibility (causes engine warning)
		viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		match aa_mode:
			2:
				viewport.msaa_3d = Viewport.MSAA_2X
			3:
				viewport.msaa_3d = Viewport.MSAA_4X
			_:
				# 0 and 1 (FXAA) → no MSAA on Compatibility; FXAA skipped
				viewport.msaa_3d = Viewport.MSAA_DISABLED

	if is_instance_valid(sun_light):
		var use_shadows: bool = shadows_enabled and shadow_quality > 0 and not performance_mode
		sun_light.shadow_enabled = use_shadows
		match shadow_quality:
			1:
				sun_light.directional_shadow_max_distance = 35.0
			2:
				sun_light.directional_shadow_max_distance = 65.0
			3:
				sun_light.directional_shadow_max_distance = 110.0

	if is_instance_valid(world_env) and world_env.environment != null:
		var env: Environment = world_env.environment
		env.fog_enabled = fog_enabled and not performance_mode
		env.glow_enabled = bloom_enabled and effect_quality >= 1 and not performance_mode and not battery_saver
		# SSR / SSAO only work on Forward+ — keep off for Compatibility
		env.ssr_enabled = false
		env.ssao_enabled = false
		# silence unused warning if we later branch on is_compatibility
		if not is_compatibility:
			env.ssr_enabled = effect_quality >= 2 and not performance_mode and not battery_saver
			env.ssao_enabled = effect_quality >= 2 and not performance_mode and not battery_saver

		match weather_mode:
			1:
				env.background_color = Color(0.06, 0.10, 0.18)
				env.ambient_light_color = Color(0.24, 0.34, 0.52)
				env.ambient_light_energy = 0.78
				env.fog_light_color = Color(0.10, 0.16, 0.26)
				if is_instance_valid(sun_light):
					sun_light.light_color = Color(0.45, 0.65, 0.95)
					sun_light.light_energy = 0.55
			2:
				env.background_color = Color(0.22, 0.29, 0.38)
				env.ambient_light_color = Color(0.42, 0.48, 0.56)
				env.ambient_light_energy = 0.85
				env.fog_light_color = Color(0.30, 0.37, 0.46)
				if is_instance_valid(sun_light):
					sun_light.light_color = Color(0.72, 0.80, 0.90)
					sun_light.light_energy = 0.90
			3:
				env.background_color = Color(0.66, 0.76, 0.88)
				env.ambient_light_color = Color(0.78, 0.84, 0.92)
				env.ambient_light_energy = 1.15
				env.fog_light_color = Color(0.76, 0.83, 0.91)
				if is_instance_valid(sun_light):
					sun_light.light_color = Color(0.95, 0.98, 1.0)
					sun_light.light_energy = 1.35
			_:
				env.background_color = Color(0.28, 0.62, 0.94)
				env.ambient_light_color = Color(0.66, 0.75, 0.88)
				env.ambient_light_energy = 1.05
				env.fog_light_color = Color(0.45, 0.72, 0.96)
				if is_instance_valid(sun_light):
					sun_light.light_color = Color(1.0, 0.97, 0.90)
					sun_light.light_energy = 1.55

	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		AudioServer.set_bus_mute(bus_idx, sfx_muted and music_muted)
		AudioServer.set_bus_volume_db(bus_idx, master_volume_db)


func grant_xp(amount: int) -> void:
	player_xp += amount
	battle_pass_xp += int(amount * 0.8)
	credits += maxi(10, amount / 2)
	while player_xp >= player_level * 100:
		player_xp -= player_level * 100
		player_level += 1
	while battle_pass_xp >= 150:
		battle_pass_xp -= 150
		battle_pass_tier += 1
		credits += 100
	save_to_disk()


func get_rank_title() -> String:
	if player_level >= 20:
		return "APEX MARSHAL"
	elif player_level >= 15:
		return "APEX COMMANDER"
	elif player_level >= 10:
		return "VANGUARD ELITE"
	elif player_level >= 6:
		return "TACTICAL STRIKER"
	elif player_level >= 3:
		return "OPERATIVE"
	return "RECRUIT"
