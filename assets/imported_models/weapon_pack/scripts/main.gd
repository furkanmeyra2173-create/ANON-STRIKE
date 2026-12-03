extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const BOT_SCRIPT = preload("res://scripts/bot.gd")
const SOUND_FX_SCRIPT = preload("res://scripts/sound_fx.gd")
const GRENADE_SCRIPT = preload("res://scripts/grenade.gd")
const SETTINGS_SCRIPT = preload("res://scripts/game_settings.gd")
const SERVER_SCRIPT = preload("res://server/dedicated_server_stub.gd")
const SPRINT_ICON = preload("res://assets/sprint_runner.svg")

# Real GLB props (vinish.dev CC BY 4.0)
const PROP_WOODEN_CRATE = preload("res://assets/game-props/wooden-crate.glb")
const PROP_SUPPLY_CRATE = preload("res://assets/game-props/supply-crate.glb")
const PROP_WOODEN_BARREL = preload("res://assets/game-props/wooden-barrel.glb")
const PROP_OIL_DRUM = preload("res://assets/game-props/oil-drum.glb")
const PROP_SHIPPING_CONTAINER = preload("res://assets/game-props/shipping-container.glb")
const PROP_CONCRETE_BARRIER = preload("res://assets/game-props/concrete-barrier.glb")
const PROP_WOODEN_PALLET = preload("res://assets/game-props/wooden-pallet.glb")
const PROP_FUEL_CAN = preload("res://assets/game-props/fuel-can.glb")

enum GameMode {
	TRAINING,
	CLASH_5V5,
	DEATHMATCH,
	WINGMAN_2V2
}

const MAP_CATALOG: Array[Dictionary] = [
	{"name": "POLİGON MERKEZİ", "desc": "Büyük açık antrenman alanı, hareket ve nişan parkuru, bomba test sahası.", "accent": Color(1.0, 0.72, 0.14)},
	{"name": "KENTSEL SEKTÖR", "desc": "Şehir sokakları, koridorlar, siper konteynerleri ve bomba bölgeleri.", "accent": Color(0.20, 0.78, 1.0)},
	{"name": "ENDÜSTRİYEL LİMAN", "desc": "Liman depoları, metal rampalar, köprüler ve taktiksel çatışma hatları.", "accent": Color(0.95, 0.36, 0.18)},
	{"name": "ÇÖL KARAKOLU", "desc": "Geniş görüş hatları, kum tepeleri, kule siperleri ve keskin nişancı noktaları.", "accent": Color(0.92, 0.72, 0.32)},
	{"name": "GECE DEPO", "desc": "Düşük ışık, neon işaretler, yakın mesafe bina içi ve baskın rotaları.", "accent": Color(0.55, 0.35, 0.95)}
]

const WEAPON_SKINS: Array[String] = ["Vanguard Gold", "Crimson Strike", "Cobalt Cyber", "Emerald SpecOps", "Obsidian Pulse"]
const KNIFE_SKINS: Array[String] = ["Standard Steel", "Crimson Fang", "Cobalt Edge", "Emerald Claw"]
const OUTFITS: Array[String] = ["Recon Taktik", "Assault Zırh", "Night Ops", "Desert Scout"]
const GLOVES: Array[String] = ["Kevlar Gri", "Vanguard Mavi", "Shadow Kırmızı", "SpecOps Yeşil"]
const CARDS: Array[String] = ["Anon Strike Gold", "Cyber Grid", "Vanguard Crest", "Shadow Fang"]
const FRAMES: Array[String] = ["Altın Çerçeve", "Neon Siber", "Krom Kenar", "Alev Çerçeve"]

var current_mode: int = GameMode.TRAINING
var bot_difficulty: int = 1
var bot_count_setting: int = 5
var in_lobby: bool = true

var player
var sound_fx: SoundFX
var settings: GameSettings
var server_ctrl
var lobby_camera: Camera3D
var sun_light: DirectionalLight3D
var world_env: WorldEnvironment
var map_root: Node3D
var lobby_3d_group: Node3D

var blue_kills := 0
var red_kills := 0
var round_number := 1
var match_elapsed := 0.0
var match_player_kills := 0
var match_player_deaths := 0
var match_player_assists := 0
var match_player_headshots := 0
var match_player_damage := 0
var match_shots_fired := 0
var match_shots_hit := 0
var enemy_alive := 0
var wave := 1
var respawn_timer := 0.0
var waiting_next_wave := false
var match_over := false

var lobby_layer: CanvasLayer
var hud_layer: CanvasLayer
var sub_modal: Panel
var sub_modal_title: Label
var sub_modal_content: VBoxContainer
var end_screen_panel: Panel
var end_screen_body: Label

var status_label: Label
var mode_badge_label: Label
var net_stats_label: Label
var ammo_label: Label
var grenade_btn: Button
var hp_bar: ProgressBar
var armor_bar: ProgressBar
var hp_label: Label
var hitmarker_label: Label
var hitmarker_timer := 0.0
var damage_flash: ColorRect
var damage_flash_timer := 0.0
var flashbang_overlay: ColorRect
var flash_timer := 0.0
var banner_label: Label
var killfeed_label: Label
var chat_history: Array[String] = ["[Lobi] ANON STRIKE sunucusuna hoş geldin.", "[Takım] Taktiksel hazırlık aktif."]

var profile_summary_label: Label
var ready_btn: Button
var team_vanguard_btn: Button
var team_shadow_btn: Button
var team_info_label: Label
var lobby_roster_label: Label
var btn_mode_training: Button
var btn_mode_5v5: Button
var btn_mode_dm: Button
var btn_mode_2v2: Button
var lobby_desc_label: Label
var diff_btn: Button

var sprint_btn: Button
var fire_btn: Button
var jump_btn: Button
var ads_btn: Button
var crouch_btn: Button
var reload_btn: Button
var weapon_btn: Button
var inspect_btn: Button

var _mat_cache: Dictionary = {}
var lobby_players: Array[Dictionary] = [
	{"name": "ANON_OPERATIVE", "team": 0, "level": 3, "rank": "OPERATIVE", "ready": false, "ping": 24, "is_leader": true},
	{"name": "KAI_VANGUARD", "team": 0, "level": 5, "rank": "OPERATIVE", "ready": true, "ping": 31, "is_leader": false},
	{"name": "NYX_SHADOW", "team": 1, "level": 7, "rank": "TACTICAL STRIKER", "ready": true, "ping": 29, "is_leader": false},
	{"name": "REX_STRIKE", "team": 1, "level": 4, "rank": "OPERATIVE", "ready": false, "ping": 42, "is_leader": false}
]

const VANGUARD_SPAWNS: Array[Vector3] = [
	Vector3(0.0, 1.0, 30.0),
	Vector3(-10.0, 1.0, 26.0),
	Vector3(10.0, 1.0, 26.0),
	Vector3(-18.0, 1.0, 20.0),
	Vector3(18.0, 1.0, 20.0)
]

const SHADOW_SPAWNS: Array[Vector3] = [
	Vector3(0.0, 1.0, -36.0),
	Vector3(-18.0, 1.0, -34.0),
	Vector3(18.0, 1.0, -34.0),
	Vector3(-28.0, 1.0, -24.0),
	Vector3(28.0, 1.0, -24.0)
]


func _ready() -> void:
	settings = SETTINGS_SCRIPT.new()
	settings.load_from_disk()
	lobby_players[0]["name"] = settings.player_name
	lobby_players[0]["level"] = settings.player_level
	lobby_players[0]["rank"] = settings.get_rank_title()
	lobby_players[0]["team"] = settings.selected_team

	server_ctrl = SERVER_SCRIPT.new()

	sound_fx = SOUND_FX_SCRIPT.new()
	add_child(sound_fx)

	map_root = Node3D.new()
	add_child(map_root)

	lobby_3d_group = Node3D.new()
	add_child(lobby_3d_group)

	_build_vibrant_training_map()
	_build_3d_lobby_showcase()
	_spawn_player()
	_setup_lobby_camera()
	_build_hud()
	_build_lobby_ui()
	_build_sub_modal()
	_build_end_screen()

	settings.apply_runtime_settings(get_viewport(), sun_light, world_env)
	sound_fx.set_music_enabled(not settings.music_muted, false)
	_sync_player_from_settings()

	_enter_lobby()
	get_viewport().size_changed.connect(_sync_hud_touch_rects)
	call_deferred("_sync_hud_touch_rects")


func _sync_player_from_settings() -> void:
	if not is_instance_valid(player):
		return
	player.player_team = settings.selected_team
	player.sensitivity_multiplier = settings.look_sensitivity
	player.ads_sens_multiplier = settings.ads_sensitivity
	player.scope_sens_multiplier = settings.scope_sensitivity
	player.gyro_enabled = settings.gyro_enabled
	player.gyro_sensitivity = settings.gyro_sensitivity
	player.auto_fire_enabled = settings.auto_fire_enabled
	player.vibration_enabled = settings.vibration_enabled
	player.left_handed_hud = settings.left_handed_hud
	player.control_profile = settings.control_profile
	player.joystick_offset = settings.joystick_offset
	player.apply_skin_index(settings.selected_skin, settings.selected_knife_skin)
	if is_instance_valid(player.joystick_base):
		player._update_joystick_geometry()
		player._reset_joystick_visual()


func _process(delta: float) -> void:
	if in_lobby:
		if is_instance_valid(lobby_camera):
			var t: float = Time.get_ticks_msec() * 0.00025
			lobby_camera.position = Vector3(sin(t) * 24.0, 12.5, 16.0 + cos(t) * 12.0)
			lobby_camera.look_at(Vector3(0.0, 2.0, -10.0), Vector3.UP)
		if is_instance_valid(lobby_3d_group):
			lobby_3d_group.rotation.y += delta * 0.12
		return

	if not match_over:
		match_elapsed += delta

	if is_instance_valid(net_stats_label):
		var fps_val: int = Engine.get_frames_per_second()
		var ping_val: int = int(server_ctrl.estimate_ping(settings.server_region))
		net_stats_label.text = "FPS: %d  |  PING: %d ms  |  BÖLGE: %s" % [fps_val, ping_val, settings.server_region]

	if hitmarker_timer > 0.0:
		hitmarker_timer -= delta
		if hitmarker_timer <= 0.0 and is_instance_valid(hitmarker_label):
			hitmarker_label.visible = false

	if damage_flash_timer > 0.0:
		damage_flash_timer -= delta
		if is_instance_valid(damage_flash):
			damage_flash.color.a = clampf(damage_flash_timer * 1.4, 0.0, 0.42)

	if flash_timer > 0.0:
		flash_timer -= delta
		if is_instance_valid(flashbang_overlay):
			flashbang_overlay.color.a = clampf(flash_timer * 0.45, 0.0, 0.95)
			if flash_timer <= 0.0:
				flashbang_overlay.visible = false

	if waiting_next_wave and not match_over:
		respawn_timer -= delta
		if respawn_timer <= 0.0:
			waiting_next_wave = false
			wave += 1
			round_number += 1
			_spawn_mode_entities()
			_update_status_text()


func _setup_lobby_camera() -> void:
	lobby_camera = Camera3D.new()
	lobby_camera.position = Vector3(0.0, 12.5, 22.0)
	lobby_camera.fov = 68.0
	add_child(lobby_camera)


func _get_mat(color: Color, roughness: float = 0.78, emission_strength: float = 0.0, metallic: float = 0.0) -> StandardMaterial3D:
	var tex_mult: float = 0.85 if settings.texture_quality == 0 else (1.08 if settings.texture_quality == 2 else 1.0)
	var key: String = "%s_%.2f_%.2f_%.2f_%.2f" % [color.to_html(false), roughness, emission_strength, metallic, tex_mult]
	if not _mat_cache.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(clampf(color.r * tex_mult, 0.0, 1.0), clampf(color.g * tex_mult, 0.0, 1.0), clampf(color.b * tex_mult, 0.0, 1.0))
		mat.roughness = roughness
		mat.metallic = metallic
		if emission_strength > 0.0:
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = emission_strength
		_mat_cache[key] = mat
	return _mat_cache[key]


func _build_3d_lobby_showcase() -> void:
	for c in lobby_3d_group.get_children():
		c.queue_free()
	var showcase_pos := Vector3(0.0, 0.0, 18.0)
	for idx in range(3):
		var p_root := Node3D.new()
		p_root.position = showcase_pos + Vector3((idx - 1) * 2.4, 0.0, 0.0)
		var body := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.38
		cap.height = 1.65
		body.mesh = cap
		body.position.y = 0.9
		var t_col: Color = Color(0.14, 0.56, 0.95) if idx != 2 else Color(0.90, 0.18, 0.22)
		body.material_override = _get_mat(t_col, 0.45, 0.0, 0.25)
		p_root.add_child(body)

		var head := MeshInstance3D.new()
		var sp := SphereMesh.new()
		sp.radius = 0.22
		sp.height = 0.44
		head.mesh = sp
		head.position.y = 1.9
		head.material_override = _get_mat(t_col, 0.45, 0.0, 0.25)
		p_root.add_child(head)
		lobby_3d_group.add_child(p_root)


func _build_vibrant_training_map() -> void:
	for c in map_root.get_children():
		c.queue_free()
	_mat_cache.clear()

	var m_idx: int = clampi(settings.selected_map_index, 0, MAP_CATALOG.size() - 1)
	var col_ground := Color(0.24, 0.28, 0.33)
	var col_lane := Color(0.31, 0.36, 0.43)
	var col_grass_turf := Color(0.18, 0.48, 0.26)
	if m_idx == 3:
		col_ground = Color(0.68, 0.54, 0.32)
		col_lane = Color(0.76, 0.62, 0.38)
		col_grass_turf = Color(0.60, 0.46, 0.26)
	elif m_idx == 4:
		col_ground = Color(0.14, 0.17, 0.22)
		col_lane = Color(0.20, 0.24, 0.32)
		col_grass_turf = Color(0.12, 0.22, 0.28)
	elif m_idx == 2:
		col_ground = Color(0.20, 0.26, 0.32)
		col_lane = Color(0.28, 0.35, 0.42)

	var col_wall := Color(0.34, 0.38, 0.44)
	var col_wall_stripe: Color = MAP_CATALOG[m_idx]["accent"] as Color
	var col_crate := Color(0.68, 0.44, 0.20)
	var col_container_red := Color(0.82, 0.20, 0.22)
	var col_concrete := Color(0.45, 0.49, 0.55)
	var col_gold := Color(1.0, 0.72, 0.14)
	var col_cyan_neon := Color(0.15, 0.85, 1.0)

	_add_box(Vector3(0.0, -0.5, -10.0), Vector3(96.0, 1.0, 110.0), col_ground, 0.85)
	_add_box(Vector3(0.0, 0.01, -10.0), Vector3(16.0, 0.02, 98.0), col_lane, 0.78)
	_add_box(Vector3(-32.0, 0.01, -10.0), Vector3(24.0, 0.02, 92.0), col_grass_turf, 0.88)
	_add_box(Vector3(32.0, 0.01, -10.0), Vector3(24.0, 0.02, 92.0), col_grass_turf, 0.88)

	for z_mark in [20.0, 4.0, -12.0, -28.0, -44.0]:
		_add_box(Vector3(0.0, 0.025, z_mark), Vector3(90.0, 0.02, 0.40), col_gold, 0.5, 0.35)

	_add_box(Vector3(0.0, 3.5, -65.0), Vector3(96.0, 7.0, 1.5), col_wall)
	_add_box(Vector3(0.0, 4.8, -64.15), Vector3(94.0, 0.55, 0.2), col_wall_stripe, 0.4, 0.5)
	_add_box(Vector3(0.0, 3.5, 45.0), Vector3(96.0, 7.0, 1.5), col_wall)
	_add_box(Vector3(0.0, 4.8, 44.15), Vector3(94.0, 0.55, 0.2), col_cyan_neon, 0.4, 0.5)
	_add_box(Vector3(-48.0, 3.5, -10.0), Vector3(1.5, 7.0, 110.0), col_wall)
	_add_box(Vector3(-47.15, 4.8, -10.0), Vector3(0.2, 0.55, 108.0), col_wall_stripe, 0.4, 0.5)
	_add_box(Vector3(48.0, 3.5, -10.0), Vector3(1.5, 7.0, 110.0), col_wall)
	_add_box(Vector3(47.15, 4.8, -10.0), Vector3(0.2, 0.55, 108.0), col_wall_stripe, 0.4, 0.5)

	# === REAL PROPS — col_size is always LOCAL (model space); rotation is on parent ===
	# Container local: ~2.44 (X) x 2.59 (Y) x 6.16 (Z)
	var cont_col := Vector3(2.50, 2.60, 6.20)
	_add_prop(PROP_SHIPPING_CONTAINER, Vector3(-16.0, 0.0, 8.0), 90.0, 1.0, cont_col, true)
	_add_prop(PROP_SHIPPING_CONTAINER, Vector3(16.0, 0.0, -6.0), -90.0, 1.0, cont_col, true)
	_add_prop(PROP_SHIPPING_CONTAINER, Vector3(-18.0, 0.0, -22.0), 0.0, 1.0, cont_col, true)

	# Crates — local ~0.95 cube / supply 1.21 x 0.31 x 0.44
	_add_prop(PROP_WOODEN_CRATE, Vector3(-11.0, 0.0, 32.0), 12.0, 1.0, Vector3(0.95, 0.95, 0.95), false)
	_add_prop(PROP_WOODEN_CRATE, Vector3(11.0, 0.0, 32.0), -18.0, 1.0, Vector3(0.95, 0.95, 0.95), false)
	_add_prop(PROP_SUPPLY_CRATE, Vector3(0.0, 0.0, 34.0), 0.0, 1.0, Vector3(1.21, 0.35, 0.44), false)

	# Barrels / drums — diameter ~0.58, height ~0.88
	_add_prop(PROP_WOODEN_BARREL, Vector3(-7.5, 0.0, 18.0), 0.0, 1.0, Vector3(0.60, 0.90, 0.60), false)
	_add_prop(PROP_OIL_DRUM, Vector3(7.5, 0.0, 16.0), 25.0, 1.0, Vector3(0.60, 0.90, 0.60), false)
	_add_prop(PROP_OIL_DRUM, Vector3(8.0, 0.0, -12.0), -20.0, 1.0, Vector3(0.60, 0.90, 0.60), false)

	# Barriers — local 3.08 x 0.85 x 0.61
	var bar_col := Vector3(3.10, 0.90, 0.65)
	_add_prop(PROP_CONCRETE_BARRIER, Vector3(-2.0, 0.0, 12.0), 0.0, 1.0, bar_col, false)
	_add_prop(PROP_CONCRETE_BARRIER, Vector3(5.0, 0.0, -4.0), -12.0, 1.0, bar_col, false)
	_add_prop(PROP_CONCRETE_BARRIER, Vector3(-5.0, 0.0, -20.0), 8.0, 1.0, bar_col, false)

	# Small detail
	_add_prop(PROP_WOODEN_PALLET, Vector3(-20.0, 0.0, 6.0), 0.0, 1.0, Vector3(1.20, 0.16, 0.80), false)
	_add_prop(PROP_FUEL_CAN, Vector3(-19.4, 0.0, 6.4), 40.0, 1.0, Vector3(0.36, 0.52, 0.18), false)

	# Structural platform (boxes only)
	_add_box(Vector3(0.0, 4.6, 36.0), Vector3(20.0, 0.4, 8.0), col_concrete)
	_add_box(Vector3(-9.5, 2.3, 32.5), Vector3(0.6, 4.6, 0.6), col_cyan_neon, 0.4, 0.4)
	_add_box(Vector3(9.5, 2.3, 32.5), Vector3(0.6, 4.6, 0.6), col_cyan_neon, 0.4, 0.4)

	# Fewer pillars for performance
	for z_pil in [12.0, -20.0, -44.0]:
		_add_box(Vector3(-7.2, 2.5, z_pil), Vector3(1.4, 5.0, 1.4), col_concrete)
		_add_box(Vector3(7.2, 2.5, z_pil), Vector3(1.4, 5.0, 1.4), col_concrete)

	# Left structure — simplified, clear of prop containers
	_add_box(Vector3(-22.0, 1.8, 10.0), Vector3(1.0, 3.6, 10.0), col_concrete)
	_add_box(Vector3(-22.0, 1.8, -14.0), Vector3(1.0, 3.6, 12.0), col_concrete)
	_add_box(Vector3(-32.0, 1.8, 16.0), Vector3(18.0, 3.6, 1.0), col_concrete)
	_add_box(Vector3(-32.0, 1.8, -28.0), Vector3(18.0, 3.6, 1.0), col_concrete)
	_add_box(Vector3(-30.0, 1.4, 4.0), Vector3(6.0, 2.8, 1.0), col_wall)
	_add_box(Vector3(-34.0, 1.4, -8.0), Vector3(7.0, 2.8, 1.0), col_wall)
	_add_box(Vector3(-38.0, 1.0, 10.0), Vector3(2.2, 2.0, 2.2), col_crate)

	_add_box(Vector3(31.0, 1.2, -6.0), Vector3(14.0, 2.4, 24.0), col_concrete)
	_add_box(Vector3(24.3, 2.9, -6.0), Vector3(0.6, 1.0, 24.0), col_wall)
	_add_box(Vector3(31.0, 2.9, -17.7), Vector3(14.0, 1.0, 0.6), col_wall)
	_add_ramp(Vector3(31.0, 1.2, 11.0), Vector3(6.0, 0.5, 11.0), 22.0, col_crate)
	_add_ramp(Vector3(31.0, 1.2, -23.0), Vector3(6.0, 0.5, 11.0), -22.0, col_crate)

	_add_box(Vector3(19.0, 0.45, 14.0), Vector3(2.4, 0.9, 2.4), col_gold)
	_add_box(Vector3(19.0, 0.90, 10.0), Vector3(2.4, 1.8, 2.4), col_crate)
	_add_box(Vector3(19.0, 1.35, 6.0), Vector3(2.4, 2.7, 2.4), col_gold)

	for i in range(-3, 4):
		var tx: float = i * 11.0
		_add_box(Vector3(tx, 1.8, -58.0), Vector3(3.2, 3.6, 0.8), col_concrete)
		_add_box(Vector3(tx, 2.1, -57.5), Vector3(1.8, 1.8, 0.2), col_gold, 0.4, 0.35)
		_add_box(Vector3(tx, 2.1, -57.35), Vector3(0.7, 0.7, 0.2), col_container_red, 0.4, 0.45)
		_add_box(Vector3(tx + 5.5, 1.3, -48.0), Vector3(0.6, 2.6, 4.0), col_wall)

	if not is_instance_valid(sun_light):
		sun_light = DirectionalLight3D.new()
		sun_light.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
		add_child(sun_light)

	if not is_instance_valid(world_env):
		world_env = WorldEnvironment.new()
		var e := Environment.new()
		e.background_mode = Environment.BG_COLOR
		e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		e.fog_density = 0.0022
		world_env.environment = e
		add_child(world_env)


func _add_box(pos: Vector3, size: Vector3, color: Color, roughness: float = 0.78, emission: float = 0.0, metallic: float = 0.0) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0

	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _get_mat(color, roughness, emission, metallic)
	# Small props / thin markers: no shadows (big win on mobile)
	var volume: float = size.x * size.y * size.z
	if volume < 8.0 or size.y < 0.5:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mesh.visibility_range_end = 70.0
	mesh.visibility_range_end_margin = 5.0
	mesh.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	body.add_child(mesh)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	map_root.add_child(body)


## Spawn a real GLB prop with solid collision + mobile optimisations.
## prop_scale: uniform scale. col_size: local-space box (X width, Y height, Z depth).
## cast_shadow: only large props (containers) cast shadows.
func _add_prop(scene: PackedScene, pos: Vector3, yaw_deg: float = 0.0, prop_scale: float = 1.0, col_size: Vector3 = Vector3.ZERO, cast_shadow: bool = false) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees.y = yaw_deg
	root.scale = Vector3.ONE * prop_scale

	var instance: Node3D = scene.instantiate() as Node3D
	root.add_child(instance)

	_optimise_mesh_tree(instance, cast_shadow)

	# Solid box collider — slightly larger than mesh so player cannot clip inside
	if col_size != Vector3.ZERO:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		# +8% padding on horizontal, full height
		shape.size = Vector3(col_size.x * 1.08, col_size.y * 1.02, col_size.z * 1.08)
		collision.shape = shape
		# Origin of prop GLBs is on the ground; center box vertically
		collision.position = Vector3(0.0, shape.size.y * 0.5, 0.0)
		body.add_child(collision)
		root.add_child(body)

	map_root.add_child(root)
	return root


func _optimise_mesh_tree(node: Node, cast_shadow: bool) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Cull beyond 55 m — mobile FPS
		mi.visibility_range_begin = 0.0
		mi.visibility_range_end = 55.0
		mi.visibility_range_end_margin = 4.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		# Prefer lower GI / extra processing cost
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	for child in node.get_children():
		_optimise_mesh_tree(child, cast_shadow)


func _add_ramp(pos: Vector3, size: Vector3, pitch_deg: float, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation_degrees.x = pitch_deg

	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _get_mat(color, 0.78)
	body.add_child(mesh)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	map_root.add_child(body)


func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.sound_fx = sound_fx
	player.position = Vector3(0.0, 1.0, 30.0)
	player.throw_grenade_requested.connect(_on_throw_grenade)
	player.bullet_impact_requested.connect(_on_bullet_impact)
	add_child(player)


func _on_bullet_impact(pos: Vector3, normal: Vector3, hit_enemy: bool, headshot: bool) -> void:
	if settings.effect_quality <= 0:
		return
	var col: Color = Color(1.0, 0.25, 0.25) if hit_enemy else Color(1.0, 0.82, 0.35)
	var rad: float = 0.22 if headshot else 0.11
	_spawn_visual_burst(pos + normal * 0.03, col, rad, 0.16)


func _clear_all_bots() -> void:
	for b in get_tree().get_nodes_in_group("bots"):
		if is_instance_valid(b):
			b.queue_free()


func _spawn_mode_entities() -> void:
	_clear_all_bots()
	enemy_alive = 0

	var friendly_team: int = settings.selected_team
	var enemy_team: int = 1 if friendly_team == 0 else 0
	var friendly_spawns: Array[Vector3] = SHADOW_SPAWNS if friendly_team == 1 else VANGUARD_SPAWNS
	var enemy_spawns: Array[Vector3] = VANGUARD_SPAWNS if friendly_team == 1 else SHADOW_SPAWNS

	if current_mode == GameMode.TRAINING:
		var n: int = clampi(bot_count_setting, 1, 5)
		for i in range(n):
			_spawn_single_bot(enemy_spawns[i % enemy_spawns.size()], enemy_team, false, "HEDEF_%d" % (i + 1))
			enemy_alive += 1

	elif current_mode == GameMode.CLASH_5V5:
		for i in range(1, mini(5, friendly_spawns.size())):
			_spawn_single_bot(friendly_spawns[i], friendly_team, true, "DOST_%d" % i)
		for i in range(mini(5, enemy_spawns.size())):
			_spawn_single_bot(enemy_spawns[i], enemy_team, true, "RAKİP_%d" % (i + 1))
			enemy_alive += 1

	elif current_mode == GameMode.DEATHMATCH:
		var n: int = clampi(bot_count_setting, 2, 6)
		for i in range(n):
			var sp: Vector3 = enemy_spawns[i % enemy_spawns.size()] if i < enemy_spawns.size() else Vector3(0.0, 1.0, -8.0)
			_spawn_single_bot(sp, enemy_team, true, "DM_BOT_%d" % (i + 1))
			enemy_alive += 1

	elif current_mode == GameMode.WINGMAN_2V2:
		_spawn_single_bot(friendly_spawns[1], friendly_team, true, "ORTAK_1")
		_spawn_single_bot(enemy_spawns[1], enemy_team, true, "RAKİP_A")
		_spawn_single_bot(enemy_spawns[2], enemy_team, true, "RAKİP_B")
		enemy_alive = 2


func _spawn_single_bot(pos: Vector3, team_id: int, combat_on: bool, b_name: String) -> void:
	var bot := CharacterBody3D.new()
	bot.set_script(BOT_SCRIPT)
	bot.bot_name = b_name
	bot.team = team_id
	bot.combat_active = combat_on
	bot.difficulty = bot_difficulty
	bot.position = pos
	bot.player_path = player.get_path()
	bot.add_to_group("bots")
	bot.bot_died.connect(_on_bot_died)
	if combat_on and team_id != settings.selected_team:
		bot.bot_fired_at_player.connect(_on_player_damaged)
	add_child(bot)


func _on_throw_grenade(origin: Vector3, impulse: Vector3, g_type: int) -> void:
	var g := RigidBody3D.new()
	g.set_script(GRENADE_SCRIPT)
	g.grenade_type = g_type
	g.position = origin
	g.linear_velocity = impulse
	g.grenade_exploded.connect(_on_grenade_exploded)
	add_child(g)


func _on_grenade_exploded(pos: Vector3, g_type: int) -> void:
	if g_type == ThrownGrenade.GrenadeType.HE:
		if is_instance_valid(sound_fx):
			sound_fx.play_explosion()
		_spawn_visual_burst(pos, Color(1.0, 0.45, 0.10), 4.5, 0.35)
		for b in get_tree().get_nodes_in_group("bots"):
			if is_instance_valid(b) and b.team != settings.selected_team and b.global_position.distance_to(pos) <= 9.5:
				b.take_damage(75.0, false)
				_on_bot_hit(false, 75.0)
	elif g_type == ThrownGrenade.GrenadeType.SMOKE:
		if is_instance_valid(sound_fx):
			sound_fx.play_smoke()
		_spawn_visual_burst(pos + Vector3(0, 1.5, 0), Color(0.84, 0.87, 0.90), 5.2, 6.5)
	elif g_type == ThrownGrenade.GrenadeType.FLASH:
		if is_instance_valid(sound_fx):
			sound_fx.play_flash()
		_spawn_visual_burst(pos, Color(1.0, 0.98, 0.80), 3.0, 0.25)
		for b in get_tree().get_nodes_in_group("bots"):
			if is_instance_valid(b) and b.team != settings.selected_team and b.global_position.distance_to(pos) <= 12.0:
				b.attack_cooldown += 3.5
		if is_instance_valid(player) and player.global_position.distance_to(pos) <= 11.0 and is_instance_valid(flashbang_overlay):
			flashbang_overlay.visible = true
			flash_timer = 2.0


func _spawn_visual_burst(pos: Vector3, color: Color, radius: float, duration: float) -> void:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	s.radial_segments = 12
	s.rings = 8
	m.mesh = s
	m.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color.r, color.g, color.b, 0.62)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.9
	m.material_override = mat
	add_child(m)

	var t := get_tree().create_timer(duration)
	t.timeout.connect(func():
		if is_instance_valid(m):
			m.queue_free()
	)


func _build_lobby_ui() -> void:
	lobby_layer = CanvasLayer.new()
	lobby_layer.layer = 20
	add_child(lobby_layer)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.07, 0.12, 0.42)
	lobby_layer.add_child(bg)

	var logo := Label.new()
	logo.text = "ANON STRIKE"
	logo.position = Vector2(24, 10)
	logo.add_theme_font_size_override("font_size", 32)
	logo.add_theme_color_override("font_color", Color(1.0, 0.72, 0.14))
	lobby_layer.add_child(logo)

	profile_summary_label = Label.new()
	profile_summary_label.position = Vector2(26, 46)
	profile_summary_label.add_theme_font_size_override("font_size", 13)
	profile_summary_label.add_theme_color_override("font_color", Color(0.68, 0.92, 1.0))
	lobby_layer.add_child(profile_summary_label)

	var top_actions: Array[Array] = [
		["ENVANTER", "_open_inventory_modal"],
		["MAĞAZA", "_open_shop_modal"],
		["PROFİL", "_open_profile_modal"],
		["GÖREV & BP", "_open_missions_modal"],
		["ODA & SOSYAL", "_open_room_social_modal"],
		["AYARLAR", "_open_settings_modal"]
	]
	for idx in range(top_actions.size()):
		var act = top_actions[idx]
		var b := Button.new()
		b.text = act[0]
		b.anchor_left = 1.0
		b.anchor_right = 1.0
		var x_end: int = -18 - (top_actions.size() - 1 - idx) * 116
		b.offset_left = x_end - 108
		b.offset_top = 14
		b.offset_right = x_end
		b.offset_bottom = 48
		b.add_theme_font_size_override("font_size", 12)
		b.add_theme_color_override("font_color", Color.WHITE)
		b.add_theme_stylebox_override("normal", _button_style(Color(0.12, 0.19, 0.30, 0.92), Color(0.45, 0.85, 1.0, 0.75), 2, 10))
		b.pressed.connect(Callable(self, act[1]))
		lobby_layer.add_child(b)

	var panel := Panel.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -450
	panel.offset_top = -195
	panel.offset_right = 450
	panel.offset_bottom = 165
	panel.add_theme_stylebox_override(
		"panel",
		_button_style(Color(0.05, 0.08, 0.14, 0.88), Color(1.0, 0.72, 0.14, 0.85), 2, 18)
	)
	lobby_layer.add_child(panel)

	var team_lbl := Label.new()
	team_lbl.text = "TAKIM:"
	team_lbl.position = Vector2(18, 14)
	team_lbl.add_theme_font_size_override("font_size", 14)
	panel.add_child(team_lbl)

	team_vanguard_btn = Button.new()
	team_vanguard_btn.text = "VANGUARD (CT)"
	team_vanguard_btn.position = Vector2(82, 8)
	team_vanguard_btn.size = Vector2(142, 32)
	team_vanguard_btn.add_theme_font_size_override("font_size", 13)
	team_vanguard_btn.pressed.connect(func(): _select_team(0))
	panel.add_child(team_vanguard_btn)

	team_shadow_btn = Button.new()
	team_shadow_btn.text = "SHADOW (T)"
	team_shadow_btn.position = Vector2(232, 8)
	team_shadow_btn.size = Vector2(142, 32)
	team_shadow_btn.add_theme_font_size_override("font_size", 13)
	team_shadow_btn.pressed.connect(func(): _select_team(1))
	panel.add_child(team_shadow_btn)

	diff_btn = Button.new()
	diff_btn.position = Vector2(384, 8)
	diff_btn.size = Vector2(144, 32)
	diff_btn.add_theme_font_size_override("font_size", 13)
	diff_btn.pressed.connect(_cycle_difficulty)
	panel.add_child(diff_btn)

	var map_btn := Button.new()
	map_btn.text = "HARİTA SEÇ"
	map_btn.position = Vector2(538, 8)
	map_btn.size = Vector2(132, 32)
	map_btn.add_theme_font_size_override("font_size", 13)
	map_btn.pressed.connect(_open_map_modal)
	panel.add_child(map_btn)

	ready_btn = Button.new()
	ready_btn.position = Vector2(680, 8)
	ready_btn.size = Vector2(202, 32)
	ready_btn.add_theme_font_size_override("font_size", 13)
	ready_btn.pressed.connect(_toggle_ready)
	panel.add_child(ready_btn)

	team_info_label = Label.new()
	team_info_label.position = Vector2(20, 44)
	team_info_label.size = Vector2(860, 22)
	team_info_label.add_theme_font_size_override("font_size", 12)
	team_info_label.add_theme_color_override("font_color", Color(0.65, 0.88, 1.0))
	panel.add_child(team_info_label)

	btn_mode_training = Button.new()
	btn_mode_training.text = "TRAINING
(Eğitim)"
	btn_mode_training.position = Vector2(18, 72)
	btn_mode_training.size = Vector2(208, 78)
	btn_mode_training.add_theme_font_size_override("font_size", 15)
	btn_mode_training.pressed.connect(func(): _select_lobby_mode(GameMode.TRAINING))
	panel.add_child(btn_mode_training)

	btn_mode_5v5 = Button.new()
	btn_mode_5v5.text = "5v5 CLASH
(Takım Savaşı)"
	btn_mode_5v5.position = Vector2(236, 72)
	btn_mode_5v5.size = Vector2(208, 78)
	btn_mode_5v5.add_theme_font_size_override("font_size", 15)
	btn_mode_5v5.pressed.connect(func(): _select_lobby_mode(GameMode.CLASH_5V5))
	panel.add_child(btn_mode_5v5)

	btn_mode_dm = Button.new()
	btn_mode_dm.text = "DEATHMATCH
(Sıcak Çatışma)"
	btn_mode_dm.position = Vector2(454, 72)
	btn_mode_dm.size = Vector2(208, 78)
	btn_mode_dm.add_theme_font_size_override("font_size", 15)
	btn_mode_dm.pressed.connect(func(): _select_lobby_mode(GameMode.DEATHMATCH))
	panel.add_child(btn_mode_dm)

	btn_mode_2v2 = Button.new()
	btn_mode_2v2.text = "2v2 WINGMAN
(İkili Kapışma)"
	btn_mode_2v2.position = Vector2(672, 72)
	btn_mode_2v2.size = Vector2(210, 78)
	btn_mode_2v2.add_theme_font_size_override("font_size", 15)
	btn_mode_2v2.pressed.connect(func(): _select_lobby_mode(GameMode.WINGMAN_2V2))
	panel.add_child(btn_mode_2v2)

	lobby_desc_label = Label.new()
	lobby_desc_label.position = Vector2(20, 158)
	lobby_desc_label.size = Vector2(540, 56)
	lobby_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lobby_desc_label.add_theme_font_size_override("font_size", 14)
	lobby_desc_label.add_theme_color_override("font_color", Color(0.88, 0.92, 0.98))
	panel.add_child(lobby_desc_label)

	lobby_roster_label = Label.new()
	lobby_roster_label.position = Vector2(570, 158)
	lobby_roster_label.size = Vector2(310, 120)
	lobby_roster_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lobby_roster_label.add_theme_font_size_override("font_size", 12)
	lobby_roster_label.add_theme_color_override("font_color", Color(0.75, 0.90, 1.0))
	panel.add_child(lobby_roster_label)

	var play_btn := Button.new()
	play_btn.text = "OYNA  ▶"
	play_btn.anchor_left = 1.0
	play_btn.anchor_top = 1.0
	play_btn.anchor_right = 1.0
	play_btn.anchor_bottom = 1.0
	play_btn.offset_left = -250
	play_btn.offset_top = -94
	play_btn.offset_right = -28
	play_btn.offset_bottom = -22
	play_btn.add_theme_font_size_override("font_size", 24)
	play_btn.add_theme_color_override("font_color", Color(0.08, 0.06, 0.02))
	play_btn.add_theme_stylebox_override("normal", _button_style(Color(1.0, 0.72, 0.12, 0.98), Color.WHITE, 2, 16))
	play_btn.pressed.connect(_start_match_from_lobby)
	lobby_layer.add_child(play_btn)

	_refresh_lobby_badges()
	_select_lobby_mode(GameMode.TRAINING)


func _build_sub_modal() -> void:
	sub_modal = Panel.new()
	sub_modal.anchor_left = 0.5
	sub_modal.anchor_top = 0.5
	sub_modal.anchor_right = 0.5
	sub_modal.anchor_bottom = 0.5
	sub_modal.offset_left = -410
	sub_modal.offset_top = -230
	sub_modal.offset_right = 410
	sub_modal.offset_bottom = 230
	sub_modal.visible = false
	sub_modal.add_theme_stylebox_override(
		"panel",
		_button_style(Color(0.05, 0.08, 0.14, 0.97), Color(1.0, 0.72, 0.14, 0.92), 2, 18)
	)
	lobby_layer.add_child(sub_modal)

	sub_modal_title = Label.new()
	sub_modal_title.position = Vector2(24, 16)
	sub_modal_title.add_theme_font_size_override("font_size", 20)
	sub_modal_title.add_theme_color_override("font_color", Color(1.0, 0.72, 0.14))
	sub_modal.add_child(sub_modal_title)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(24, 54)
	scroll.size = Vector2(772, 342)
	sub_modal.add_child(scroll)

	sub_modal_content = VBoxContainer.new()
	sub_modal_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_modal_content.add_theme_constant_override("separation", 10)
	scroll.add_child(sub_modal_content)

	var close_btn := Button.new()
	close_btn.text = "KAPAT"
	close_btn.position = Vector2(646, 404)
	close_btn.size = Vector2(150, 40)
	close_btn.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.58, 0.34, 0.96), Color.WHITE, 2, 10))
	close_btn.pressed.connect(func():
		sound_fx.play_click()
		sub_modal.visible = false
		_refresh_lobby_badges()
	)
	sub_modal.add_child(close_btn)


func _clear_sub_modal(title_text: String) -> void:
	sound_fx.play_click()
	sub_modal_title.text = title_text
	for c in sub_modal_content.get_children():
		c.queue_free()
	sub_modal.visible = true


func _add_modal_row(label_text: String, btn_text: String, cb: Callable) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 15)
	row.add_child(lbl)

	var btn := Button.new()
	btn.text = btn_text
	btn.custom_minimum_size = Vector2(230, 36)
	btn.add_theme_font_size_override("font_size", 13)
	btn.pressed.connect(cb)
	row.add_child(btn)
	sub_modal_content.add_child(row)


func _open_inventory_modal() -> void:
	_clear_sub_modal("ENVANTER, KARAKTER ÖZELLEŞTİRME & KOZMETİK")
	_add_modal_row("Silah Skini: %s" % WEAPON_SKINS[settings.selected_skin], "Değiştir ▶", func():
		settings.selected_skin = (settings.selected_skin + 1) % WEAPON_SKINS.size()
		settings.save_to_disk()
		_sync_player_from_settings()
		_open_inventory_modal()
	)
	_add_modal_row("Bıçak Skini: %s" % KNIFE_SKINS[settings.selected_knife_skin], "Değiştir ▶", func():
		settings.selected_knife_skin = (settings.selected_knife_skin + 1) % KNIFE_SKINS.size()
		settings.save_to_disk()
		_sync_player_from_settings()
		_open_inventory_modal()
	)
	_add_modal_row("Karakter Kıyafeti: %s" % OUTFITS[settings.selected_outfit], "Değiştir ▶", func():
		settings.selected_outfit = (settings.selected_outfit + 1) % OUTFITS.size()
		settings.save_to_disk()
		_open_inventory_modal()
	)
	_add_modal_row("Eldiven: %s" % GLOVES[settings.selected_gloves], "Değiştir ▶", func():
		settings.selected_gloves = (settings.selected_gloves + 1) % GLOVES.size()
		settings.save_to_disk()
		_open_inventory_modal()
	)
	_add_modal_row("Oyuncu Kartı / Çerçeve: %s / %s" % [CARDS[settings.selected_card], FRAMES[settings.selected_frame]], "Değiştir ▶", func():
		settings.selected_card = (settings.selected_card + 1) % CARDS.size()
		settings.selected_frame = (settings.selected_frame + 1) % FRAMES.size()
		settings.save_to_disk()
		_open_inventory_modal()
	)


func _open_shop_modal() -> void:
	_clear_sub_modal("MAĞAZA (Bakiye: %d Kredi)" % settings.credits)
	_add_modal_row("Obsidian Pulse Silah Paketi (400 Kredi)", "Satın Al", func():
		if settings.credits >= 400:
			settings.credits -= 400
			settings.selected_skin = 4
			settings.purchase_history.append("Obsidian Pulse Silah Paketi (-400)")
			settings.save_to_disk()
			_sync_player_from_settings()
		_open_shop_modal()
	)
	_add_modal_row("Crimson Fang Bıçak Skini (550 Kredi)", "Satın Al", func():
		if settings.credits >= 550:
			settings.credits -= 550
			settings.selected_knife_skin = 1
			settings.purchase_history.append("Crimson Fang Bıçak Skini (-550)")
			settings.save_to_disk()
			_sync_player_from_settings()
		_open_shop_modal()
	)
	_add_modal_row("Son İşlem: %s" % settings.purchase_history[settings.purchase_history.size() - 1], "Geçmişi Temizle", func():
		settings.purchase_history = ["Geçmiş sıfırlandı"]
		settings.save_to_disk()
		_open_shop_modal()
	)


func _open_profile_modal() -> void:
	_clear_sub_modal("OPERATÖR PROFİLİ & İSTATİSTİKLER")
	var acc: float = (float(settings.total_shots_hit) / float(maxi(1, settings.total_shots_fired))) * 100.0
	_add_modal_row("Oyuncu: %s  |  Lv.%d (%s)" % [settings.player_name, settings.player_level, settings.get_rank_title()], "İsim Değiştir", func():
		var names := ["ANON_OPERATIVE", "VANGUARD_X", "SHADOW_PRO", "STRIKE_ACE"]
		var idx: int = names.find(settings.player_name)
		settings.player_name = names[(idx + 1) % names.size()]
		lobby_players[0]["name"] = settings.player_name
		settings.save_to_disk()
		_open_profile_modal()
	)
	_add_modal_row("Öldürme: %d  |  Ölüm: %d  |  Asist: %d  |  Kafa: %d" % [settings.total_kills, settings.total_deaths, settings.total_assists, settings.total_headshots], "Maç Sayısı: %d" % settings.total_matches, func(): pass)
	_add_modal_row("Hasar: %d  |  İsabet: %.1f%%" % [settings.total_damage_dealt, acc], "Kredi: %d" % settings.credits, func(): pass)


func _open_missions_modal() -> void:
	_clear_sub_modal("GÖREVLER, BATTLE PASS & GÜNLÜK ÖDÜL")
	_add_modal_row("Battle Pass Kademe %d (XP: %d/150)" % [settings.battle_pass_tier, settings.battle_pass_xp], "+75 BP XP Kazan", func():
		settings.grant_xp(75)
		_open_missions_modal()
	)
	_add_modal_row("Günlük Operasyon Ödülü (+250 Kredi & +100 XP)", "Alındı ✓" if settings.daily_reward_claimed else "Ödülü Al", func():
		if not settings.daily_reward_claimed:
			settings.daily_reward_claimed = true
			settings.credits += 250
			settings.grant_xp(100)
			_open_missions_modal()
	)
	_add_modal_row("Görev: 5 Rakip Etkisiz Hale Getir (İlerleme: %d/5)" % mini(5, settings.total_kills), "Durum Aktif", func(): pass)


func _open_room_social_modal() -> void:
	_clear_sub_modal("ÖZEL ODA, SOSYAL & SOHBET")
	var ping_now: int = int(server_ctrl.estimate_ping(settings.server_region))
	_add_modal_row("Oda Kodu: %s  |  Gizlilik: %s" % [settings.custom_room_code, "ÖZEL" if settings.lobby_private else "AÇIK"], "Gizlilik Değiştir", func():
		settings.lobby_private = not settings.lobby_private
		settings.save_to_disk()
		_open_room_social_modal()
	)
	_add_modal_row("Sunucu Bölgesi: %s (Ping: %d ms)" % [settings.server_region, ping_now], "Bölge Değiştir", func():
		var regs := ["EU-CENTRAL", "TR-ISTANBUL", "US-EAST", "ASIA-SINGAPORE"]
		var idx: int = regs.find(settings.server_region)
		settings.server_region = regs[(idx + 1) % regs.size()]
		settings.save_to_disk()
		_open_room_social_modal()
	)
	_add_modal_row("Takım Kilidi: %s  |  Otomatik Denge: %s" % ["KİLİTLİ" if settings.team_locked else "AÇIK", "AÇIK" if settings.team_balance_enabled else "KAPALI"], "Kilidi Değiştir", func():
		settings.team_locked = not settings.team_locked
		settings.save_to_disk()
		_open_room_social_modal()
	)
	_add_modal_row("Son Sohbet: %s" % chat_history[chat_history.size() - 1], "Mesaj Gönder", func():
		chat_history.append("[%s] Hazırım, saldıralım!" % settings.player_name)
		_open_room_social_modal()
	)


func _open_map_modal() -> void:
	_clear_sub_modal("HARİTA SEÇİMİ")
	for i in range(MAP_CATALOG.size()):
		var m: Dictionary = MAP_CATALOG[i]
		var tag: String = " [SEÇİLİ]" if settings.selected_map_index == i else ""
		_add_modal_row("%s%s — %s" % [m["name"], tag, m["desc"]], "Haritayı Seç", func():
			settings.selected_map_index = i
			settings.save_to_disk()
			_build_vibrant_training_map()
			settings.apply_runtime_settings(get_viewport(), sun_light, world_env)
			_open_map_modal()
		)


func _open_settings_modal() -> void:
	_clear_sub_modal("GRAFİK, SES, HAVA VE KONTROL AYARLARI")
	var g_names := ["ÇOK DÜŞÜK", "DÜŞÜK", "ORTA", "YÜKSEK", "ÇOK YÜKSEK", "ÖZEL"]
	_add_modal_row("Grafik Kalitesi: %s (Ölçek: %.2f)" % [g_names[clampi(settings.graphics_preset, 0, 5)], settings.resolution_scale], "Kalite Değiştir ▶", func():
		settings.graphics_preset = (settings.graphics_preset + 1) % 6
		var scales := [0.65, 0.78, 0.90, 1.0, 1.15, 0.85]
		settings.resolution_scale = scales[settings.graphics_preset]
		_apply_settings_now()
		_open_settings_modal()
	)
	_add_modal_row("FPS Limiti: %s" % ("SINIRSIZ" if settings.fps_limit == 0 else "%d FPS" % settings.fps_limit), "FPS Değiştir ▶", func():
		var fps_list := [30, 60, 90, 120, 0]
		var idx: int = fps_list.find(settings.fps_limit)
		settings.fps_limit = fps_list[(idx + 1) % fps_list.size()]
		_apply_settings_now()
		_open_settings_modal()
	)
	var w_names := ["AÇIK GÜNEŞLİ", "GECE OPERASYONU", "YAĞMUR", "KAR"]
	_add_modal_row("Hava / Işık: %s" % w_names[clampi(settings.weather_mode, 0, 3)], "Hava Değiştir ▶", func():
		settings.weather_mode = (settings.weather_mode + 1) % 4
		_apply_settings_now()
		_open_settings_modal()
	)
	_add_modal_row("Gölgeler: %s  |  Sis: %s  |  Bloom: %s" % ["AÇIK" if settings.shadows_enabled else "KAPALI", "AÇIK" if settings.fog_enabled else "KAPALI", "AÇIK" if settings.bloom_enabled else "KAPALI"], "Gölgeleri Aç/Kapat", func():
		settings.shadows_enabled = not settings.shadows_enabled
		settings.shadow_quality = 2 if settings.shadows_enabled else 0
		_apply_settings_now()
		_open_settings_modal()
	)
	_add_modal_row("Hassasiyet: %.2fx  |  Jiroskop: %s  |  Oto-Ateş: %s" % [settings.look_sensitivity, "AÇIK" if settings.gyro_enabled else "KAPALI", "AÇIK" if settings.auto_fire_enabled else "KAPALI"], "Hassasiyet +0.15", func():
		settings.look_sensitivity = 0.7 if settings.look_sensitivity >= 1.6 else (settings.look_sensitivity + 0.15)
		_apply_settings_now()
		_open_settings_modal()
	)
	_add_modal_row("Solak HUD: %s  |  Müzik: %s" % ["AÇIK" if settings.left_handed_hud else "KAPALI", "KAPALI" if settings.music_muted else "AÇIK"], "Solak / Müzik Toggle", func():
		settings.left_handed_hud = not settings.left_handed_hud
		settings.music_muted = not settings.music_muted
		sound_fx.set_music_enabled(not settings.music_muted, false)
		_apply_settings_now()
		_open_settings_modal()
	)
	_add_modal_row("Donanım Otomatik Algılama veya Sıfırlama", "Otomatik Algıla", func():
		settings.auto_detect_hardware()
		_apply_settings_now()
		_open_settings_modal()
	)


func _apply_settings_now() -> void:
	settings.apply_runtime_settings(get_viewport(), sun_light, world_env)
	_sync_player_from_settings()
	settings.save_to_disk()


func _select_team(t_id: int) -> void:
	if settings.team_locked:
		return
	settings.selected_team = t_id
	lobby_players[0]["team"] = t_id
	settings.save_to_disk()
	_sync_player_from_settings()
	sound_fx.play_click()
	_refresh_lobby_badges()


func _cycle_difficulty() -> void:
	bot_difficulty = (bot_difficulty + 1) % 3
	sound_fx.play_click()
	_refresh_lobby_badges()


func _toggle_ready() -> void:
	settings.player_ready = not settings.player_ready
	lobby_players[0]["ready"] = settings.player_ready
	sound_fx.play_click()
	_refresh_lobby_badges()


func _refresh_lobby_badges() -> void:
	if is_instance_valid(profile_summary_label):
		profile_summary_label.text = "%s  |  LV.%d (%s)  |  XP: %d  |  KREDİ: %d  |  BP: Lv.%d  |  K/D: %d/%d" % [
			settings.player_name,
			settings.player_level,
			settings.get_rank_title(),
			settings.player_xp,
			settings.credits,
			settings.battle_pass_tier,
			settings.total_kills,
			settings.total_deaths
		]

	var blue_active := _button_style(Color(0.14, 0.56, 0.92, 0.98), Color.WHITE, 2, 10)
	var red_active := _button_style(Color(0.88, 0.18, 0.22, 0.98), Color.WHITE, 2, 10)
	var idle_team := _button_style(Color(0.12, 0.16, 0.24, 0.88), Color(0.45, 0.52, 0.65, 0.6), 1, 10)

	if is_instance_valid(team_vanguard_btn):
		team_vanguard_btn.add_theme_stylebox_override("normal", blue_active if settings.selected_team == 0 else idle_team)
	if is_instance_valid(team_shadow_btn):
		team_shadow_btn.add_theme_stylebox_override("normal", red_active if settings.selected_team == 1 else idle_team)

	if is_instance_valid(diff_btn):
		var d_names := ["ZORLUK: KOLAY", "ZORLUK: ORTA", "ZORLUK: ZOR"]
		diff_btn.text = d_names[bot_difficulty]
		diff_btn.add_theme_stylebox_override("normal", _button_style(Color(0.18, 0.24, 0.34, 0.92), Color(1.0, 0.72, 0.14, 0.65), 1, 10))

	if is_instance_valid(ready_btn):
		ready_btn.text = "HAZIR ✓" if settings.player_ready else "HAZIR DEĞİL"
		ready_btn.add_theme_stylebox_override("normal", _button_style(
			Color(0.16, 0.72, 0.38, 0.95) if settings.player_ready else Color(0.35, 0.24, 0.14, 0.92),
			Color.WHITE, 2, 10
		))

	if is_instance_valid(team_info_label):
		var t_name: String = "VANGUARD (Mavi - Güney)" if settings.selected_team == 0 else "SHADOW (Kırmızı - Kuzey)"
		var m_name: String = str(MAP_CATALOG[clampi(settings.selected_map_index, 0, MAP_CATALOG.size() - 1)]["name"])
		team_info_label.text = "Takım: %s  |  Harita: %s  |  Bölge: %s  |  Durum: %s" % [
			t_name, m_name, settings.server_region, "HAZIR" if settings.player_ready else "BEKLİYOR"
		]

	if is_instance_valid(lobby_roster_label):
		var lines: PackedStringArray = PackedStringArray(["LOBİ KADROSU:"])
		for lp in lobby_players:
			var tm: String = "CT" if int(lp["team"]) == 0 else "T"
			var rdy: String = "✓" if bool(lp["ready"]) else "..."
			var ldr: String = " [LİDER]" if bool(lp["is_leader"]) else ""
			lines.append("%s%s (%s Lv.%d) [%s] %dms" % [lp["name"], ldr, tm, lp["level"], rdy, lp["ping"]])
		lobby_roster_label.text = "
".join(lines)


func _select_lobby_mode(mode: int) -> void:
	current_mode = mode
	if is_instance_valid(sound_fx):
		sound_fx.play_click()

	var active_style := _button_style(Color(0.14, 0.56, 0.88, 0.98), Color(1.0, 0.82, 0.25, 1.0), 3, 14)
	var idle_style := _button_style(Color(0.12, 0.16, 0.24, 0.92), Color(0.42, 0.50, 0.62, 0.6), 1, 14)

	btn_mode_training.add_theme_stylebox_override("normal", active_style if mode == GameMode.TRAINING else idle_style)
	btn_mode_5v5.add_theme_stylebox_override("normal", active_style if mode == GameMode.CLASH_5V5 else idle_style)
	btn_mode_dm.add_theme_stylebox_override("normal", active_style if mode == GameMode.DEATHMATCH else idle_style)
	btn_mode_2v2.add_theme_stylebox_override("normal", active_style if mode == GameMode.WINGMAN_2V2 else idle_style)

	if mode == GameMode.TRAINING:
		lobby_desc_label.text = "Eğitim Alanı: Hedef botları, parkur rampaları, bomba testleri ve silah/skin denemeleri."
	elif mode == GameMode.CLASH_5V5:
		lobby_desc_label.text = "5v5 Takım Savaşı: 4 dost bot ile 5 rakip bota karşı taktiksel tur mücadelesi."
	elif mode == GameMode.DEATHMATCH:
		lobby_desc_label.text = "Deathmatch: Sürekli aksiyon, yüksek tempolu çatışma ve nişan antrenmanı."
	elif mode == GameMode.WINGMAN_2V2:
		lobby_desc_label.text = "2v2 Wingman: 1 dost bot ile 2 rakip bota karşı hızlı ikili kapışma."


func _enter_lobby() -> void:
	in_lobby = true
	match_over = false
	waiting_next_wave = false
	_clear_all_bots()
	sound_fx.set_music_enabled(not settings.music_muted, false)
	if is_instance_valid(end_screen_panel):
		end_screen_panel.visible = false
	if is_instance_valid(player):
		player.set_controls_enabled(false)
	if is_instance_valid(hud_layer):
		hud_layer.visible = false
	if is_instance_valid(lobby_layer):
		lobby_layer.visible = true
	if is_instance_valid(lobby_camera):
		lobby_camera.current = true
	_refresh_lobby_badges()


func _start_match_from_lobby() -> void:
	if is_instance_valid(sound_fx):
		sound_fx.play_click()
		sound_fx.set_music_enabled(not settings.music_muted, true)

	in_lobby = false
	match_over = false
	waiting_next_wave = false
	blue_kills = 0
	red_kills = 0
	round_number = 1
	match_elapsed = 0.0
	match_player_kills = 0
	match_player_deaths = 0
	match_player_assists = 0
	match_player_headshots = 0
	match_player_damage = 0
	match_shots_fired = 0
	match_shots_hit = 0
	wave = 1
	settings.total_matches += 1
	settings.save_to_disk()

	if is_instance_valid(lobby_layer):
		lobby_layer.visible = false
	if is_instance_valid(end_screen_panel):
		end_screen_panel.visible = false
	if is_instance_valid(hud_layer):
		hud_layer.visible = true

	var spawn_pos: Vector3 = Vector3(0.0, 1.0, -32.0) if settings.selected_team == 1 else Vector3(0.0, 1.0, 30.0)
	player.reset_for_match(spawn_pos)
	player.rotation.y = PI if settings.selected_team == 1 else 0.0
	player.camera.rotation = Vector3.ZERO
	player.camera.current = true
	_sync_player_from_settings()
	player.set_controls_enabled(true)

	_spawn_mode_entities()
	_update_status_text()
	if is_instance_valid(banner_label):
		banner_label.visible = false
	call_deferred("_sync_hud_touch_rects")


func _build_end_screen() -> void:
	end_screen_panel = Panel.new()
	end_screen_panel.anchor_left = 0.5
	end_screen_panel.anchor_top = 0.5
	end_screen_panel.anchor_right = 0.5
	end_screen_panel.anchor_bottom = 0.5
	end_screen_panel.offset_left = -330
	end_screen_panel.offset_top = -185
	end_screen_panel.offset_right = 330
	end_screen_panel.offset_bottom = 185
	end_screen_panel.visible = false
	end_screen_panel.add_theme_stylebox_override(
		"panel",
		_button_style(Color(0.05, 0.08, 0.14, 0.96), Color(1.0, 0.72, 0.14, 0.95), 2, 18)
	)
	hud_layer.add_child(end_screen_panel)

	var title := Label.new()
	title.text = "MAÇ SONU RAPORU & MVP"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 16)
	title.size = Vector2(660, 34)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1.0, 0.72, 0.14))
	end_screen_panel.add_child(title)

	end_screen_body = Label.new()
	end_screen_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_screen_body.position = Vector2(20, 56)
	end_screen_body.size = Vector2(620, 210)
	end_screen_body.add_theme_font_size_override("font_size", 16)
	end_screen_panel.add_child(end_screen_body)

	var replay_btn := Button.new()
	replay_btn.text = "YENİDEN OYNA"
	replay_btn.position = Vector2(54, 294)
	replay_btn.size = Vector2(260, 48)
	replay_btn.add_theme_stylebox_override("normal", _button_style(Color(0.14, 0.62, 0.36, 0.96), Color.WHITE, 2, 12))
	replay_btn.pressed.connect(_start_match_from_lobby)
	end_screen_panel.add_child(replay_btn)

	var to_lobby_btn := Button.new()
	to_lobby_btn.text = "ANA MENÜYE DÖN"
	to_lobby_btn.position = Vector2(346, 294)
	to_lobby_btn.size = Vector2(260, 48)
	to_lobby_btn.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.24, 0.36, 0.96), Color(1.0, 0.72, 0.14, 0.8), 2, 12))
	to_lobby_btn.pressed.connect(_enter_lobby)
	end_screen_panel.add_child(to_lobby_btn)


func _show_match_summary() -> void:
	match_over = true
	player.set_controls_enabled(false)
	var verification: Dictionary = server_ctrl.verify_match_result(match_player_kills, match_player_deaths, match_player_damage, match_shots_hit, match_shots_fired)
	var xp_earned: int = int(verification["verified_xp"])
	settings.grant_xp(xp_earned)
	var kd: float = float(match_player_kills) / float(maxi(1, match_player_deaths))
	var acc: float = (float(match_shots_hit) / float(maxi(1, match_shots_fired))) * 100.0
	var winner_txt: String = "MAVİ TAKIM KAZANDI" if blue_kills >= red_kills else "KIRMIZI TAKIM KAZANDI"
	var mvp_name: String = settings.player_name if match_player_kills >= 2 else "KAI_VANGUARD"

	if is_instance_valid(end_screen_body):
		end_screen_body.text = "%s  |  MVP: %s
Skor: Mavi %d - Kırmızı %d  |  K/D: %.2f
Öldürme: %d  |  Ölüm: %d  |  Kafa: %d  |  Hasar: %d
İsabet: %.1f%%  |  Kazanılan XP: +%d (%s)" % [
			winner_txt, mvp_name, blue_kills, red_kills, kd,
			match_player_kills, match_player_deaths, match_player_headshots, match_player_damage,
			acc, xp_earned, settings.get_rank_title()
		]
	if is_instance_valid(end_screen_panel):
		end_screen_panel.visible = true


func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 5
	hud_layer.visible = false
	add_child(hud_layer)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(root)

	damage_flash = ColorRect.new()
	damage_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	damage_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	damage_flash.color = Color(0.95, 0.08, 0.12, 0.0)
	root.add_child(damage_flash)

	flashbang_overlay = ColorRect.new()
	flashbang_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flashbang_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flashbang_overlay.color = Color(1.0, 1.0, 0.96, 0.0)
	flashbang_overlay.visible = false
	root.add_child(flashbang_overlay)

	mode_badge_label = Label.new()
	mode_badge_label.text = "ANON STRIKE"
	mode_badge_label.position = Vector2(22, 12)
	mode_badge_label.add_theme_font_size_override("font_size", 18)
	mode_badge_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.14))
	root.add_child(mode_badge_label)

	status_label = Label.new()
	status_label.position = Vector2(22, 36)
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color.WHITE)
	root.add_child(status_label)

	net_stats_label = Label.new()
	net_stats_label.position = Vector2(22, 58)
	net_stats_label.add_theme_font_size_override("font_size", 13)
	net_stats_label.add_theme_color_override("font_color", Color(0.60, 0.90, 1.0))
	root.add_child(net_stats_label)

	killfeed_label = Label.new()
	killfeed_label.text = ""
	killfeed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	killfeed_label.anchor_left = 1.0
	killfeed_label.anchor_right = 1.0
	killfeed_label.offset_left = -360
	killfeed_label.offset_top = 88
	killfeed_label.offset_right = -22
	killfeed_label.offset_bottom = 148
	killfeed_label.add_theme_font_size_override("font_size", 13)
	killfeed_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	root.add_child(killfeed_label)

	var lobby_btn := Button.new()
	lobby_btn.text = "MENÜ"
	lobby_btn.focus_mode = Control.FOCUS_NONE
	lobby_btn.anchor_left = 1.0
	lobby_btn.anchor_right = 1.0
	lobby_btn.offset_left = -104
	lobby_btn.offset_top = 14
	lobby_btn.offset_right = -20
	lobby_btn.offset_bottom = 50
	lobby_btn.add_theme_font_size_override("font_size", 14)
	lobby_btn.add_theme_color_override("font_color", Color.WHITE)
	lobby_btn.add_theme_stylebox_override("normal", _button_style(Color(0.12, 0.16, 0.24, 0.88), Color(1.0, 0.72, 0.14, 0.8), 2, 10))
	lobby_btn.pressed.connect(func():
		if is_instance_valid(sound_fx):
			sound_fx.play_click()
		_enter_lobby()
	)
	root.add_child(lobby_btn)

	weapon_btn = Button.new()
	weapon_btn.text = "SİLAH"
	weapon_btn.focus_mode = Control.FOCUS_NONE
	weapon_btn.anchor_left = 1.0
	weapon_btn.anchor_right = 1.0
	weapon_btn.offset_left = -196
	weapon_btn.offset_top = 14
	weapon_btn.offset_right = -112
	weapon_btn.offset_bottom = 50
	weapon_btn.add_theme_font_size_override("font_size", 13)
	weapon_btn.add_theme_color_override("font_color", Color.WHITE)
	weapon_btn.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.22, 0.32, 0.88), Color(0.55, 0.85, 1.0, 0.75), 2, 10))
	weapon_btn.pressed.connect(player.switch_weapon)
	root.add_child(weapon_btn)

	reload_btn = Button.new()
	reload_btn.text = "ŞARJÖR"
	reload_btn.focus_mode = Control.FOCUS_NONE
	reload_btn.anchor_left = 1.0
	reload_btn.anchor_right = 1.0
	reload_btn.offset_left = -288
	reload_btn.offset_top = 14
	reload_btn.offset_right = -204
	reload_btn.offset_bottom = 50
	reload_btn.add_theme_font_size_override("font_size", 13)
	reload_btn.add_theme_color_override("font_color", Color.WHITE)
	reload_btn.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.22, 0.32, 0.88), Color(0.55, 0.85, 1.0, 0.75), 2, 10))
	reload_btn.pressed.connect(player.trigger_reload)
	root.add_child(reload_btn)

	inspect_btn = Button.new()
	inspect_btn.text = "İNCELE"
	inspect_btn.focus_mode = Control.FOCUS_NONE
	inspect_btn.anchor_left = 1.0
	inspect_btn.anchor_right = 1.0
	inspect_btn.offset_left = -380
	inspect_btn.offset_top = 14
	inspect_btn.offset_right = -296
	inspect_btn.offset_bottom = 50
	inspect_btn.add_theme_font_size_override("font_size", 13)
	inspect_btn.add_theme_color_override("font_color", Color.WHITE)
	inspect_btn.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.22, 0.32, 0.88), Color(1.0, 0.72, 0.14, 0.65), 2, 10))
	inspect_btn.pressed.connect(player.inspect_weapon)
	root.add_child(inspect_btn)

	ammo_label = Label.new()
	ammo_label.text = "AK-47  30 / 120"
	ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo_label.anchor_left = 1.0
	ammo_label.anchor_right = 1.0
	ammo_label.offset_left = -280
	ammo_label.offset_top = 56
	ammo_label.offset_right = -22
	ammo_label.offset_bottom = 82
	ammo_label.add_theme_font_size_override("font_size", 16)
	ammo_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35))
	root.add_child(ammo_label)

	armor_bar = ProgressBar.new()
	armor_bar.min_value = 0
	armor_bar.max_value = 100
	armor_bar.value = 75
	armor_bar.show_percentage = false
	armor_bar.anchor_left = 0.5
	armor_bar.anchor_top = 1.0
	armor_bar.anchor_right = 0.5
	armor_bar.anchor_bottom = 1.0
	armor_bar.offset_left = -130
	armor_bar.offset_top = -54
	armor_bar.offset_right = 130
	armor_bar.offset_bottom = -42
	var ar_bg := StyleBoxFlat.new()
	ar_bg.bg_color = Color(0.08, 0.10, 0.14, 0.82)
	ar_bg.set_corner_radius_all(5)
	var ar_fill := StyleBoxFlat.new()
	ar_fill.bg_color = Color(0.22, 0.68, 1.0, 0.95)
	ar_fill.set_corner_radius_all(5)
	armor_bar.add_theme_stylebox_override("background", ar_bg)
	armor_bar.add_theme_stylebox_override("fill", ar_fill)
	root.add_child(armor_bar)

	hp_bar = ProgressBar.new()
	hp_bar.min_value = 0
	hp_bar.max_value = 100
	hp_bar.value = 100
	hp_bar.show_percentage = false
	hp_bar.anchor_left = 0.5
	hp_bar.anchor_top = 1.0
	hp_bar.anchor_right = 0.5
	hp_bar.anchor_bottom = 1.0
	hp_bar.offset_left = -130
	hp_bar.offset_top = -38
	hp_bar.offset_right = 130
	hp_bar.offset_bottom = -18
	var hp_bg := StyleBoxFlat.new()
	hp_bg.bg_color = Color(0.08, 0.10, 0.14, 0.82)
	hp_bg.set_corner_radius_all(8)
	var hp_fill := StyleBoxFlat.new()
	hp_fill.bg_color = Color(0.18, 0.85, 0.42, 0.95)
	hp_fill.set_corner_radius_all(8)
	hp_bar.add_theme_stylebox_override("background", hp_bg)
	hp_bar.add_theme_stylebox_override("fill", hp_fill)
	root.add_child(hp_bar)

	hp_label = Label.new()
	hp_label.text = "HP 100  |  ZIRH 75"
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.anchor_left = 0.5
	hp_label.anchor_top = 1.0
	hp_label.anchor_right = 0.5
	hp_label.anchor_bottom = 1.0
	hp_label.offset_left = -150
	hp_label.offset_top = -76
	hp_label.offset_right = 150
	hp_label.offset_bottom = -56
	hp_label.add_theme_font_size_override("font_size", 14)
	hp_label.add_theme_color_override("font_color", Color.WHITE)
	root.add_child(hp_label)

	var cross := Label.new()
	cross.text = "+"
	cross.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cross.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cross.offset_left = -20
	cross.offset_top = -22
	cross.offset_right = 20
	cross.offset_bottom = 22
	cross.add_theme_font_size_override("font_size", 32)
	cross.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.92))
	root.add_child(cross)

	hitmarker_label = Label.new()
	hitmarker_label.text = "×"
	hitmarker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hitmarker_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hitmarker_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	hitmarker_label.offset_left = -22
	hitmarker_label.offset_top = -24
	hitmarker_label.offset_right = 22
	hitmarker_label.offset_bottom = 24
	hitmarker_label.add_theme_font_size_override("font_size", 38)
	hitmarker_label.add_theme_color_override("font_color", Color(1.0, 0.22, 0.22, 0.98))
	hitmarker_label.visible = false
	root.add_child(hitmarker_label)

	banner_label = Label.new()
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner_label.anchor_left = 0.5
	banner_label.anchor_top = 0.22
	banner_label.anchor_right = 0.5
	banner_label.anchor_bottom = 0.22
	banner_label.offset_left = -280
	banner_label.offset_top = -24
	banner_label.offset_right = 280
	banner_label.offset_bottom = 24
	banner_label.add_theme_font_size_override("font_size", 26)
	banner_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.22))
	banner_label.visible = false
	root.add_child(banner_label)

	fire_btn = Button.new()
	fire_btn.text = "FIRE"
	fire_btn.focus_mode = Control.FOCUS_NONE
	fire_btn.anchor_left = 1.0
	fire_btn.anchor_top = 1.0
	fire_btn.anchor_right = 1.0
	fire_btn.anchor_bottom = 1.0
	fire_btn.offset_left = -152
	fire_btn.offset_top = -132
	fire_btn.offset_right = -26
	fire_btn.offset_bottom = -26
	fire_btn.add_theme_font_size_override("font_size", 22)
	fire_btn.add_theme_color_override("font_color", Color.WHITE)
	fire_btn.add_theme_stylebox_override("normal", _button_style(Color(0.86, 0.14, 0.18, 0.92), Color(1.0, 0.72, 0.25, 0.85), 2, 53))
	fire_btn.add_theme_stylebox_override("pressed", _button_style(Color(1.0, 0.24, 0.22, 0.98), Color.WHITE, 3, 53))
	root.add_child(fire_btn)
	fire_btn.button_down.connect(player.start_fire)
	fire_btn.button_up.connect(player.stop_fire)

	jump_btn = Button.new()
	jump_btn.text = "JUMP"
	jump_btn.focus_mode = Control.FOCUS_NONE
	jump_btn.anchor_left = 1.0
	jump_btn.anchor_top = 1.0
	jump_btn.anchor_right = 1.0
	jump_btn.anchor_bottom = 1.0
	jump_btn.offset_left = -264
	jump_btn.offset_top = -104
	jump_btn.offset_right = -170
	jump_btn.offset_bottom = -28
	jump_btn.add_theme_font_size_override("font_size", 18)
	jump_btn.add_theme_color_override("font_color", Color.WHITE)
	jump_btn.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.24, 0.34, 0.90), Color(0.55, 0.85, 1.0, 0.75), 2, 38))
	jump_btn.add_theme_stylebox_override("pressed", _button_style(Color(0.24, 0.38, 0.54, 0.96), Color.WHITE, 2, 38))
	root.add_child(jump_btn)
	jump_btn.button_down.connect(player.jump)

	ads_btn = Button.new()
	ads_btn.text = "ADS"
	ads_btn.focus_mode = Control.FOCUS_NONE
	ads_btn.anchor_left = 1.0
	ads_btn.anchor_top = 1.0
	ads_btn.anchor_right = 1.0
	ads_btn.anchor_bottom = 1.0
	ads_btn.offset_left = -126
	ads_btn.offset_top = -204
	ads_btn.offset_right = -48
	ads_btn.offset_bottom = -146
	ads_btn.add_theme_font_size_override("font_size", 15)
	ads_btn.add_theme_color_override("font_color", Color.WHITE)
	ads_btn.add_theme_stylebox_override("normal", _button_style(Color(0.14, 0.20, 0.30, 0.88), Color(1.0, 0.72, 0.14, 0.7), 2, 14))
	ads_btn.pressed.connect(player.toggle_ads)
	root.add_child(ads_btn)

	crouch_btn = Button.new()
	crouch_btn.text = "EĞİL"
	crouch_btn.focus_mode = Control.FOCUS_NONE
	crouch_btn.anchor_left = 1.0
	crouch_btn.anchor_top = 1.0
	crouch_btn.anchor_right = 1.0
	crouch_btn.anchor_bottom = 1.0
	crouch_btn.offset_left = -352
	crouch_btn.offset_top = -84
	crouch_btn.offset_right = -278
	crouch_btn.offset_bottom = -28
	crouch_btn.add_theme_font_size_override("font_size", 14)
	crouch_btn.add_theme_color_override("font_color", Color.WHITE)
	crouch_btn.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.22, 0.30, 0.88), Color(0.55, 0.85, 1.0, 0.65), 2, 14))
	crouch_btn.pressed.connect(player.toggle_crouch)
	root.add_child(crouch_btn)

	grenade_btn = Button.new()
	grenade_btn.text = "HE (3)"
	grenade_btn.focus_mode = Control.FOCUS_NONE
	grenade_btn.anchor_left = 1.0
	grenade_btn.anchor_top = 1.0
	grenade_btn.anchor_right = 1.0
	grenade_btn.anchor_bottom = 1.0
	grenade_btn.offset_left = -224
	grenade_btn.offset_top = -172
	grenade_btn.offset_right = -138
	grenade_btn.offset_bottom = -118
	grenade_btn.add_theme_font_size_override("font_size", 14)
	grenade_btn.add_theme_color_override("font_color", Color.WHITE)
	grenade_btn.add_theme_stylebox_override("normal", _button_style(Color(0.26, 0.34, 0.20, 0.90), Color(0.75, 0.95, 0.45, 0.75), 2, 14))
	grenade_btn.pressed.connect(player.throw_grenade)
	root.add_child(grenade_btn)

	var gtype_btn := Button.new()
	gtype_btn.text = "BOMBA"
	gtype_btn.focus_mode = Control.FOCUS_NONE
	gtype_btn.anchor_left = 1.0
	gtype_btn.anchor_top = 1.0
	gtype_btn.anchor_right = 1.0
	gtype_btn.anchor_bottom = 1.0
	gtype_btn.offset_left = -316
	gtype_btn.offset_top = -172
	gtype_btn.offset_right = -234
	gtype_btn.offset_bottom = -118
	gtype_btn.add_theme_font_size_override("font_size", 13)
	gtype_btn.add_theme_color_override("font_color", Color.WHITE)
	gtype_btn.add_theme_stylebox_override("normal", _button_style(Color(0.20, 0.24, 0.32, 0.88), Color(1.0, 0.72, 0.14, 0.65), 2, 14))
	gtype_btn.pressed.connect(player.cycle_grenade_type)
	root.add_child(gtype_btn)

	sprint_btn = Button.new()
	sprint_btn.text = ""
	sprint_btn.icon = SPRINT_ICON
	sprint_btn.expand_icon = true
	sprint_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sprint_btn.focus_mode = Control.FOCUS_NONE
	sprint_btn.anchor_left = 0.0
	sprint_btn.anchor_top = 1.0
	sprint_btn.anchor_right = 0.0
	sprint_btn.anchor_bottom = 1.0
	sprint_btn.offset_left = 34
	sprint_btn.offset_top = -280
	sprint_btn.offset_right = 110
	sprint_btn.offset_bottom = -204
	sprint_btn.add_theme_stylebox_override("normal", _button_style(Color(0.10, 0.42, 0.66, 0.92), Color(0.45, 0.88, 1.0, 0.85), 2, 38))
	sprint_btn.add_theme_stylebox_override("pressed", _button_style(Color(0.10, 0.72, 0.95, 0.98), Color.WHITE, 3, 38))
	root.add_child(sprint_btn)
	sprint_btn.button_down.connect(player.start_sprint)
	sprint_btn.button_up.connect(player.stop_sprint)

	player.bot_hit.connect(_on_bot_hit)
	player.health_changed.connect(_on_player_health_changed)
	player.ammo_changed.connect(_on_ammo_changed)
	player.grenade_count_changed.connect(_on_grenade_count_changed)
	player.player_died.connect(_on_player_died)


func _sync_hud_touch_rects() -> void:
	if not is_instance_valid(player):
		return
	var pad := Vector2(8.0, 8.0)
	var s_rect: Rect2 = sprint_btn.get_global_rect().grow_individual(pad.x, pad.y, pad.x, pad.y) if is_instance_valid(sprint_btn) else Rect2()
	var f_rect: Rect2 = fire_btn.get_global_rect() if is_instance_valid(fire_btn) else Rect2()
	var j_rect: Rect2 = jump_btn.get_global_rect().grow_individual(pad.x, pad.y, pad.x, pad.y) if is_instance_valid(jump_btn) else Rect2()
	var extras: Array[Rect2] = []
	for b in [ads_btn, crouch_btn, grenade_btn, inspect_btn]:
		if is_instance_valid(b):
			extras.append(b.get_global_rect().grow_individual(6.0, 6.0, 6.0, 6.0))
	player.set_hud_rects(s_rect, f_rect, j_rect, extras)


func _button_style(color: Color, border: Color = Color.TRANSPARENT, border_w: int = 0, radius: int = 16) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	return s


func _update_status_text() -> void:
	if not is_instance_valid(status_label) or not is_instance_valid(mode_badge_label):
		return
	var team_tag: String = "VANGUARD" if settings.selected_team == 0 else "SHADOW"
	var m_name: String = str(MAP_CATALOG[clampi(settings.selected_map_index, 0, MAP_CATALOG.size() - 1)]["name"])
	if current_mode == GameMode.TRAINING:
		mode_badge_label.text = "ANON STRIKE  |  TRAINING (%s - %s)" % [team_tag, m_name]
		status_label.text = "DALGA: %d   |   HEDEF: %d   |   SKOR: %d" % [wave, enemy_alive, blue_kills]
	elif current_mode == GameMode.CLASH_5V5:
		mode_badge_label.text = "ANON STRIKE  |  5v5 CLASH (%s - %s)" % [team_tag, m_name]
		status_label.text = "TUR: %d   |   MAVİ: %d vs KIRMIZI: %d   |   RAKİP: %d" % [round_number, blue_kills, red_kills, enemy_alive]
	elif current_mode == GameMode.DEATHMATCH:
		mode_badge_label.text = "ANON STRIKE  |  DEATHMATCH (%s - %s)" % [team_tag, m_name]
		status_label.text = "DALGA: %d   |   DÜŞMAN: %d   |   ELİMİNASYON: %d" % [wave, enemy_alive, blue_kills]
	elif current_mode == GameMode.WINGMAN_2V2:
		mode_badge_label.text = "ANON STRIKE  |  2v2 WINGMAN (%s - %s)" % [team_tag, m_name]
		status_label.text = "MAVİ: %d vs KIRMIZI: %d   |   KALAN: %d" % [blue_kills, red_kills, enemy_alive]


func _on_ammo_changed(mag: int, reserve: int, w_name: String, reloading: bool) -> void:
	match_shots_fired += 1
	settings.total_shots_fired += 1
	if is_instance_valid(ammo_label):
		if reloading:
			ammo_label.text = "%s  ŞARJÖR YENİLENİYOR..." % w_name
		elif w_name == "KNIFE":
			ammo_label.text = "KNIFE  (YAKIN DÖVÜŞ)"
		else:
			ammo_label.text = "%s  %d / %d" % [w_name, mag, reserve]


func _on_grenade_count_changed(count: int, g_name: String) -> void:
	if is_instance_valid(grenade_btn):
		grenade_btn.text = "%s (%d)" % [g_name, count]


func _on_bot_hit(headshot: bool, dmg: float) -> void:
	match_shots_hit += 1
	settings.total_shots_hit += 1
	var dmg_int: int = int(roundf(dmg))
	match_player_damage += dmg_int
	settings.total_damage_dealt += dmg_int
	if headshot:
		match_player_headshots += 1
		settings.total_headshots += 1
	if is_instance_valid(hitmarker_label):
		hitmarker_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.15, 0.98) if headshot else Color(1.0, 0.22, 0.22, 0.98))
		hitmarker_label.visible = true
		hitmarker_timer = 0.14 if headshot else 0.11


func _on_player_damaged(dmg: float) -> void:
	if in_lobby or match_over:
		return
	player.take_damage(dmg)
	damage_flash_timer = 0.25


func _on_player_health_changed(hp: float, _max_hp: float, armor_val: float) -> void:
	if is_instance_valid(hp_bar):
		hp_bar.value = hp
	if is_instance_valid(armor_bar):
		armor_bar.value = armor_val
	if is_instance_valid(hp_label):
		hp_label.text = "HP %d  |  ZIRH %d" % [int(ceilf(hp)), int(ceilf(armor_val))]


func _on_player_died() -> void:
	if match_over:
		return
	match_player_deaths += 1
	settings.total_deaths += 1
	settings.save_to_disk()
	red_kills += 1
	_update_status_text()

	if current_mode == GameMode.CLASH_5V5 and red_kills >= 5:
		_show_match_summary()
		return

	if is_instance_valid(banner_label):
		banner_label.text = "ELENDİN!  YENİDEN DOĞULUYOR..."
		banner_label.visible = true
	await get_tree().create_timer(1.8).timeout
	if not in_lobby and not match_over and is_instance_valid(player):
		var spawn_pos: Vector3 = Vector3(0.0, 1.0, -32.0) if settings.selected_team == 1 else Vector3(0.0, 1.0, 30.0)
		player.reset_for_match(spawn_pos)
		if is_instance_valid(banner_label):
			banner_label.visible = false


func _on_bot_died(bot_node, headshot: bool) -> void:
	if in_lobby or match_over:
		return
	var bot_team: int = int(bot_node.team) if ("team" in bot_node) else 1
	var b_name: String = str(bot_node.bot_name) if ("bot_name" in bot_node) else "BOT"
	if bot_team != settings.selected_team:
		blue_kills += 1
		match_player_kills += 1
		settings.total_kills += 1
		settings.grant_xp(20)
		enemy_alive = maxi(0, enemy_alive - 1)
		if is_instance_valid(killfeed_label):
			var hs_tag: String = " [KAFA]" if headshot else ""
			killfeed_label.text = "%s  ──▶  %s%s" % [settings.player_name, b_name, hs_tag]
		if is_instance_valid(sound_fx):
			sound_fx.play_kill()
	else:
		red_kills += 1

	_update_status_text()

	if enemy_alive <= 0:
		if current_mode == GameMode.CLASH_5V5 and blue_kills >= 5:
			_show_match_summary()
			return

		waiting_next_wave = true
		respawn_timer = 2.6
		if is_instance_valid(banner_label):
			if current_mode == GameMode.CLASH_5V5:
				banner_label.text = "ROUND KAZANILDI! YENİ TUR BAŞLIYOR..."
			else:
				banner_label.text = "DALGA %d TEMİZLENDİ! YENİ DALGA GELİYOR..." % wave
			banner_label.visible = true
		await get_tree().create_timer(2.4).timeout
		if is_instance_valid(banner_label):
			banner_label.visible = false
