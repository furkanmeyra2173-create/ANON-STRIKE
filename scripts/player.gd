extends CharacterBody3D

signal bot_hit(headshot: bool, dmg: float)
signal player_died
signal health_changed(hp: float, max_hp: float, armor_val: float)
signal ammo_changed(mag: int, reserve: int, weapon_name: String, reloading: bool)
signal grenade_count_changed(count: int, g_name: String)
signal sprint_state_changed(active: bool)
signal throw_grenade_requested(origin: Vector3, impulse: Vector3, g_type: int)
signal bullet_impact_requested(pos: Vector3, normal: Vector3, hit_enemy: bool, headshot: bool)

const SPEED: float = 7.8
const SPRINT_SPEED: float = 13.8
const CROUCH_SPEED: float = 4.2
const JUMP_VELOCITY: float = 5.6
const BASE_SENSITIVITY: float = 0.0033
const JOYSTICK_DEADZONE: float = 0.12
const BASE_FOV: float = 75.0
const SPRINT_FOV: float = 85.0
const ADS_FOV: float = 46.0

var gravity: float = 18.0
var max_health: float = 100.0
var health: float = 100.0
var max_armor: float = 100.0
var armor: float = 75.0
var controls_enabled: bool = false
var player_team: int = 0:
	set(value):
		player_team = clampi(value, 0, 1)
		if is_inside_tree() and is_instance_valid(camera):
			_refresh_fps_arms()
var sensitivity_multiplier: float = 1.0
var ads_sens_multiplier: float = 0.72
var scope_sens_multiplier: float = 0.48
var gyro_enabled: bool = false
var gyro_sensitivity: float = 0.85
var auto_fire_enabled: bool = false
var vibration_enabled: bool = true
var left_handed_hud: bool = false
var control_profile: int = 0
var joystick_offset: Vector2 = Vector2.ZERO

var camera: Camera3D
var weapon_root: Node3D
var fps_arms_root: Node3D
var weapon_model_holder: Node3D  # holds loaded glTF instance
var weapon_fallback_visual: Node3D  # box mesh fallback
var weapon_body_mat: StandardMaterial3D
var weapon_stripe_mat: StandardMaterial3D
var muzzle_flash: MeshInstance3D
var _loaded_model_path: String = ""
var muzzle_timer: float = 0.0
var fire_timer: float = 0.0
var firing: bool = false
var ads_active: bool = false
var crouching: bool = false
var manual_sprint_held: bool = false
var drag_sprint_locked: bool = false
var is_sprinting_now: bool = false
var weapon_recoil: float = 0.0
var weapon_inspect_timer: float = 0.0
var step_timer: float = 0.0
var sound_fx: SoundFX

var current_weapon: int = 0  # index into WeaponDatabase.WEAPONS
var owned_weapons: Array[int] = [0, 11, 29]  # AK-47, Glock-18, Knife
var mag_ammo: PackedInt32Array = PackedInt32Array()
var reserve_ammo: PackedInt32Array = PackedInt32Array()
var is_reloading: bool = false
var reload_timer: float = 0.0
var money: int = 800
var armor_value: float = 0.0  # 0-100, separate from health armor for buy system

var current_grenade_type: int = 0
var grenade_names: PackedStringArray = PackedStringArray(["HE", "SMOKE", "FLASH"])
var grenade_count: int = 3

var look_touch: int = -1
var move_touch: int = -1
var fire_touch: int = -1
var move_origin: Vector2 = Vector2.ZERO
var move_vector: Vector2 = Vector2.ZERO
var look_last: Vector2 = Vector2.ZERO
var fire_last: Vector2 = Vector2.ZERO

var sprint_touch_rect: Rect2 = Rect2()
var fire_touch_rect: Rect2 = Rect2()
var jump_touch_rect: Rect2 = Rect2()
var extra_hud_rects: Array[Rect2] = []

var joystick_layer: CanvasLayer
var joystick_root: Control
var joystick_base: Panel
var joystick_knob: Panel
var sprint_lock_badge: Panel
var sprint_lock_icon: TextureRect
var joystick_radius: float = 68.0
var joystick_knob_size: float = 48.0
var last_viewport_size: Vector2 = Vector2.ZERO


func _ready() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.8
	collision.shape = capsule
	add_child(collision)

	camera = Camera3D.new()
	camera.position = Vector3(0.0, 0.55, 0.0)
	camera.fov = BASE_FOV
	camera.far = 240.0
	camera.current = true
	add_child(camera)

	_refresh_fps_arms()
	_make_weapon()
	_init_ammo_arrays()
	current_weapon = owned_weapons[0] if owned_weapons.size() > 0 else 0
	_update_weapon_visual()

	if _is_touch_device():
		_create_touch_joystick()

	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _update_weapon_visual() -> void:
	var w: Dictionary = get_current_weapon_data()
	var path: String = str(w.get("model_path", ""))
	if path != "" and path != _loaded_model_path:
		_load_weapon_model(path)
	elif path == "" and _loaded_model_path != "":
		_clear_weapon_model()
		if is_instance_valid(weapon_fallback_visual):
			weapon_fallback_visual.visible = true
	# Fallback stripe color when no real model
	if is_instance_valid(weapon_stripe_mat) and (path == "" or not is_instance_valid(weapon_model_holder) or weapon_model_holder.get_child_count() == 0):
		weapon_stripe_mat.albedo_color = w.get("accent", Color(1.0, 0.62, 0.12)) as Color
	# FPS viewmodel scale / offset by category
	if is_instance_valid(weapon_root):
		var cat: int = int(w["cat"])
		match cat:
			WeaponDatabase.Category.SNIPER:
				weapon_root.scale = Vector3(0.55, 0.55, 0.55)
			WeaponDatabase.Category.PISTOL:
				weapon_root.scale = Vector3(0.70, 0.70, 0.70)
			WeaponDatabase.Category.SMG:
				weapon_root.scale = Vector3(0.60, 0.60, 0.60)
			WeaponDatabase.Category.SHOTGUN:
				weapon_root.scale = Vector3(0.55, 0.55, 0.55)
			WeaponDatabase.Category.LMG:
				weapon_root.scale = Vector3(0.50, 0.50, 0.50)
			WeaponDatabase.Category.KNIFE:
				weapon_root.scale = Vector3(0.65, 0.65, 0.65)
			_:
				weapon_root.scale = Vector3(0.55, 0.55, 0.55)


func _load_weapon_model(path: String) -> void:
	_clear_weapon_model()
	if not ResourceLoader.exists(path):
		push_warning("Weapon model missing: " + path)
		if is_instance_valid(weapon_fallback_visual):
			weapon_fallback_visual.visible = true
		_loaded_model_path = ""
		return
	var packed = load(path)
	if packed == null:
		if is_instance_valid(weapon_fallback_visual):
			weapon_fallback_visual.visible = true
		return
	var instance: Node3D = null
	if packed is PackedScene:
		instance = (packed as PackedScene).instantiate() as Node3D
	elif packed is Node3D:
		instance = (packed as Node3D).duplicate() as Node3D
	if instance == null:
		if is_instance_valid(weapon_fallback_visual):
			weapon_fallback_visual.visible = true
		return
	# Hide procedural boxes
	if is_instance_valid(weapon_fallback_visual):
		weapon_fallback_visual.visible = false
	# Attach RFWeaponSetup helper for LOD if present
	var setup := RFWeaponSetup.new()
	setup.enable_collider = false  # viewmodel — no world collision
	instance.add_child(setup)
	setup.strip_colliders()
	# First-person imports already use the camera-facing convention.
	# Only the static weapon-pack models need the 180-degree forward-axis correction.
	var lower_path := path.to_lower()
	var is_first_person_asset := lower_path.contains("fps_") or lower_path.contains("first_person") or lower_path.contains("knife_animated")
	instance.rotation_degrees = Vector3.ZERO if is_first_person_asset else Vector3(0.0, 180.0, 0.0)
	instance.position = Vector3.ZERO
	weapon_model_holder.add_child(instance)
	_loaded_model_path = path
	# Disable shadows on viewmodel meshes
	_disable_viewmodel_shadows(instance)
	_play_weapon_idle(instance)


func _play_weapon_idle(root: Node) -> void:
	for item in root.find_children("*", "AnimationPlayer", true, false):
		var animation_player := item as AnimationPlayer
		if animation_player == null:
			continue
		for animation_name in animation_player.get_animation_list():
			if String(animation_name).to_lower().contains("idle"):
				var callback := _on_weapon_animation_finished.bind(animation_player, String(animation_name))
				if not animation_player.animation_finished.is_connected(callback):
					animation_player.animation_finished.connect(callback)
				animation_player.play(animation_name)
				return


func _play_weapon_action(keywords: PackedStringArray) -> void:
	if not is_instance_valid(weapon_model_holder):
		return
	for item in weapon_model_holder.find_children("*", "AnimationPlayer", true, false):
		var animation_player := item as AnimationPlayer
		if animation_player == null:
			continue
		for animation_name in animation_player.get_animation_list():
			var lower_name := String(animation_name).to_lower()
			for keyword in keywords:
				if lower_name.contains(String(keyword).to_lower()) and not lower_name.contains("idle"):
					animation_player.play(animation_name)
					return


func _on_weapon_animation_finished(_finished_animation: StringName, animation_player: AnimationPlayer, idle_animation: String) -> void:
	if is_instance_valid(animation_player) and animation_player.has_animation(idle_animation):
		animation_player.play(idle_animation)
func _clear_weapon_model() -> void:
	if is_instance_valid(weapon_model_holder):
		for c in weapon_model_holder.get_children():
			c.queue_free()
	_loaded_model_path = ""


func _disable_viewmodel_shadows(node: Node) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(node as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	for c in node.get_children():
		_disable_viewmodel_shadows(c)


func _is_touch_device() -> bool:
	return OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()


func apply_skin_index(skin_idx: int, knife_skin_idx: int = 0) -> void:
	if not is_instance_valid(weapon_stripe_mat):
		return
	var w: Dictionary = get_current_weapon_data()
	var is_knife: bool = int(w["cat"]) == WeaponDatabase.Category.KNIFE
	var active_idx: int = knife_skin_idx if is_knife else skin_idx
	match active_idx:
		1:
			weapon_stripe_mat.albedo_color = Color(0.95, 0.18, 0.24)
		2:
			weapon_stripe_mat.albedo_color = Color(0.16, 0.78, 1.0)
		3:
			weapon_stripe_mat.albedo_color = Color(0.18, 0.92, 0.48)
		_:
			weapon_stripe_mat.albedo_color = w.get("accent", Color(1.0, 0.62, 0.12)) as Color
	_update_weapon_visual()


func set_controls_enabled(enabled: bool) -> void:
	controls_enabled = enabled
	if is_instance_valid(joystick_layer):
		joystick_layer.visible = enabled
	if not enabled:
		firing = false
		ads_active = false
		manual_sprint_held = false
		drag_sprint_locked = false
		move_touch = -1
		look_touch = -1
		fire_touch = -1
		move_vector = Vector2.ZERO
		_reset_joystick_visual()


func set_hud_rects(sprint_rect: Rect2, fire_rect: Rect2, jump_rect: Rect2, extra_rects: Array[Rect2] = []) -> void:
	sprint_touch_rect = sprint_rect
	fire_touch_rect = fire_rect
	jump_touch_rect = jump_rect
	extra_hud_rects = extra_rects


func _init_ammo_arrays() -> void:
	var count: int = WeaponDatabase.count()
	mag_ammo.resize(count)
	reserve_ammo.resize(count)
	for i in range(count):
		var w: Dictionary = WeaponDatabase.get_weapon(i)
		mag_ammo[i] = int(w["mag"])
		reserve_ammo[i] = int(w["reserve"])


func get_current_weapon_data() -> Dictionary:
	return WeaponDatabase.get_weapon(current_weapon)


func reset_for_match(spawn_pos: Vector3) -> void:
	global_position = spawn_pos
	velocity = Vector3.ZERO
	health = max_health
	armor = 75.0
	money = 800
	drag_sprint_locked = false
	manual_sprint_held = false
	firing = false
	ads_active = false
	crouching = false
	is_reloading = false
	grenade_count = 3
	if mag_ammo.is_empty():
		_init_ammo_arrays()
	for i in owned_weapons:
		var w: Dictionary = WeaponDatabase.get_weapon(i)
		mag_ammo[i] = int(w["mag"])
		reserve_ammo[i] = int(w["reserve"])
	current_weapon = owned_weapons[0] if owned_weapons.size() > 0 else 0
	health_changed.emit(health, max_health, armor)
	_emit_ammo_hud()
	grenade_count_changed.emit(grenade_count, grenade_names[current_grenade_type])


func _emit_ammo_hud() -> void:
	var w: Dictionary = get_current_weapon_data()
	if int(w["cat"]) == WeaponDatabase.Category.KNIFE:
		ammo_changed.emit(99, 99, str(w["name"]), false)
	else:
		ammo_changed.emit(mag_ammo[current_weapon], reserve_ammo[current_weapon], str(w["name"]), is_reloading)


func take_damage(amount: float) -> void:
	if not controls_enabled:
		return
	var dmg_left: float = amount
	if armor > 0.0:
		var absorbed: float = minf(armor, dmg_left * 0.40)
		armor = maxf(0.0, armor - absorbed)
		dmg_left -= absorbed
	health = maxf(0.0, health - dmg_left)
	if vibration_enabled and _is_touch_device():
		Input.vibrate_handheld(45, 0.35)
	health_changed.emit(health, max_health, armor)
	if health <= 0.0:
		player_died.emit()


func _refresh_fps_arms() -> void:
	if not is_instance_valid(camera):
		return
	if is_instance_valid(fps_arms_root):
		fps_arms_root.queue_free()

	fps_arms_root = Node3D.new()
	fps_arms_root.name = "FPSArmsRoot"
	camera.add_child(fps_arms_root)

	var model_path := "res://assets/imported_models/sas__cs2_agent_model_blue.glb" if player_team == 0 else "res://assets/imported_models/cs2_terrorist.glb"
	if not ResourceLoader.exists(model_path):
		push_warning("FPS arm model missing: " + model_path)
		_create_fallback_fps_arms()
		return

	var packed := load(model_path) as PackedScene
	if packed == null:
		push_warning("Could not load FPS arm model: " + model_path)
		_create_fallback_fps_arms()
		return

	var model := packed.instantiate() as Node3D
	if model == null:
		push_warning("FPS arm model root is not Node3D: " + model_path)
		_create_fallback_fps_arms()
		return

	model.name = "FPSArmRig"
	model.rotation_degrees.y = 180.0
	fps_arms_root.add_child(model)

	var bounds := AABB()
	var found_bounds := false
	var mesh_instances: Array[MeshInstance3D] = []
	for item in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		mesh_instances.append(mesh_instance)
		var relative := model.global_transform.affine_inverse() * mesh_instance.global_transform
		var part_bounds: AABB = mesh_instance.get_aabb() * relative
		if not found_bounds:
			bounds = part_bounds
			found_bounds = true
		else:
			bounds = bounds.merge(part_bounds)

	if found_bounds and bounds.size.y > 0.001:
		var fit_scale := 1.72 / bounds.size.y
		model.scale = Vector3.ONE * fit_scale
		# The camera sits at eye height; the full body stays hidden while the forearms
		# extend into the lower edge of the first-person view.
		model.position = Vector3(0.0, -1.52 - bounds.position.y * fit_scale, -0.22)
	else:
		model.position = Vector3(0.0, -1.52, -0.22)

	# Some imported characters separate their arms into their own mesh nodes.
	var visible_arm_parts := 0
	for mesh_instance in mesh_instances:
		mesh_instance.visible = _is_fps_arm_mesh(mesh_instance)
		if mesh_instance.visible:
			visible_arm_parts += 1

	# If the model uses one combined skinned body mesh, keep only the triangles
	# weighted to upper-arm, forearm, hand and finger bones.
	if visible_arm_parts == 0:
		var skeleton: Skeleton3D = null
		var skeleton_nodes := model.find_children("*", "Skeleton3D", true, false)
		if not skeleton_nodes.is_empty():
			skeleton = skeleton_nodes[0] as Skeleton3D
		if is_instance_valid(skeleton):
			var arm_bones := _collect_fps_arm_bones(skeleton)
			if not arm_bones.is_empty():
				for source_mesh in mesh_instances:
					var arm_mesh := _make_fps_arm_mesh(source_mesh, skeleton, arm_bones, model)
					if is_instance_valid(arm_mesh):
						source_mesh.visible = false
						visible_arm_parts += 1

	# Never leave a full-body mesh in front of the camera if this asset's rig
	# cannot be separated safely.
	if visible_arm_parts == 0:
		for mesh_instance in mesh_instances:
			mesh_instance.visible = false
		_create_fallback_fps_arms()
	else:
		for item in model.find_children("*", "MeshInstance3D", true, false):
			var mesh_instance := item as MeshInstance3D
			if mesh_instance != null and mesh_instance.visible:
				mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mesh_instance.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

	_play_fps_arm_idle(model)


func _is_fps_arm_mesh(mesh_instance: MeshInstance3D) -> bool:
	var label := String(mesh_instance.name).to_lower()
	if mesh_instance.mesh != null and mesh_instance.mesh.resource_name != "":
		label += " " + String(mesh_instance.mesh.resource_name).to_lower()
	var tokens := ["upperarm", "lowerarm", "forearm", "arm_l", "arm_r", "armleft", "armright", "hand", "glove", "sleeve", "wrist"]
	for token in tokens:
		if label.contains(token):
			return true
	return false


func _collect_fps_arm_bones(skeleton: Skeleton3D) -> PackedInt32Array:
	var result := PackedInt32Array()
	for bone_idx in range(skeleton.get_bone_count()):
		var bone_name := String(skeleton.get_bone_name(bone_idx)).to_lower()
		if bone_name.contains("arm") or bone_name.contains("hand") or bone_name.contains("finger") or bone_name.contains("wrist") or bone_name.contains("clavicle") or bone_name.contains("shoulder"):
			result.append(bone_idx)
	return result


func _fps_vertex_arm_weight(vertex_idx: int, bones: PackedInt32Array, weights: PackedFloat32Array, slots_per_vertex: int, arm_bones: PackedInt32Array) -> float:
	var total := 0.0
	for slot in range(slots_per_vertex):
		var data_idx := vertex_idx * slots_per_vertex + slot
		if data_idx >= bones.size() or data_idx >= weights.size():
			break
		if arm_bones.has(bones[data_idx]):
			total += weights[data_idx]
	return total


func _make_fps_arm_mesh(source: MeshInstance3D, skeleton: Skeleton3D, arm_bones: PackedInt32Array, model_root: Node3D) -> MeshInstance3D:
	if source.mesh == null or not (source.mesh is ArrayMesh) or source.skin == null:
		return null

	var original_mesh := source.mesh as ArrayMesh
	var arm_only_mesh := ArrayMesh.new()
	for surface_idx in range(original_mesh.get_surface_count()):
		var arrays := original_mesh.surface_get_arrays(surface_idx)
		if arrays.size() <= Mesh.ARRAY_WEIGHTS:
			continue

		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		if vertices.is_empty() or bones.is_empty() or weights.is_empty():
			continue

		var slots_per_vertex := int(bones.size() / vertices.size())
		if slots_per_vertex <= 0 or weights.size() < bones.size():
			continue

		var source_indices := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array:
			source_indices = arrays[Mesh.ARRAY_INDEX]
		else:
			for vertex_idx in range(vertices.size()):
				source_indices.append(vertex_idx)

		var filtered_indices := PackedInt32Array()
		for tri_start in range(0, source_indices.size() - 2, 3):
			var a := source_indices[tri_start]
			var b := source_indices[tri_start + 1]
			var c := source_indices[tri_start + 2]
			if a < 0 or b < 0 or c < 0 or a >= vertices.size() or b >= vertices.size() or c >= vertices.size():
				continue
			var arm_weight := (
				_fps_vertex_arm_weight(a, bones, weights, slots_per_vertex, arm_bones)
				+ _fps_vertex_arm_weight(b, bones, weights, slots_per_vertex, arm_bones)
				+ _fps_vertex_arm_weight(c, bones, weights, slots_per_vertex, arm_bones)
			) / 3.0
			if arm_weight >= 0.38:
				filtered_indices.append(a)
				filtered_indices.append(b)
				filtered_indices.append(c)

		if filtered_indices.size() < 3:
			continue
		arrays[Mesh.ARRAY_INDEX] = filtered_indices
		var new_surface := arm_only_mesh.get_surface_count()
		arm_only_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var surface_material: Material = original_mesh.surface_get_material(surface_idx)
		if surface_material != null:
			arm_only_mesh.surface_set_material(new_surface, surface_material)

	if arm_only_mesh.get_surface_count() == 0:
		return null

	var arm_instance := MeshInstance3D.new()
	arm_instance.name = String(source.name) + "_FPSArms"
	arm_instance.mesh = arm_only_mesh
	arm_instance.skin = source.skin
	arm_instance.material_override = source.material_override
	arm_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arm_instance.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	model_root.add_child(arm_instance)
	arm_instance.skeleton = arm_instance.get_path_to(skeleton)
	return arm_instance


func _play_fps_arm_idle(model: Node3D) -> void:
	for item in model.find_children("*", "AnimationPlayer", true, false):
		var animation_player := item as AnimationPlayer
		if animation_player == null:
			continue
		var names := animation_player.get_animation_list()
		if names.is_empty():
			continue
		for animation_name in names:
			var lower_name := String(animation_name).to_lower()
			if lower_name.contains("idle") or lower_name.contains("stand"):
				animation_player.play(animation_name)
				return
		animation_player.play(names[0])
		return


func _create_fallback_fps_arms() -> void:
	if not is_instance_valid(fps_arms_root):
		return
	var sleeve_material := StandardMaterial3D.new()
	sleeve_material.albedo_color = Color(0.17, 0.23, 0.30) if player_team == 0 else Color(0.30, 0.22, 0.16)
	sleeve_material.roughness = 0.92
	var glove_material := StandardMaterial3D.new()
	glove_material.albedo_color = Color(0.055, 0.065, 0.075)
	glove_material.roughness = 0.82

	for side in [-1.0, 1.0]:
		var sleeve := MeshInstance3D.new()
		var sleeve_mesh := CapsuleMesh.new()
		sleeve_mesh.radius = 0.085
		sleeve_mesh.height = 0.58
		sleeve_mesh.radial_segments = 12
		sleeve.mesh = sleeve_mesh
		sleeve.position = Vector3(side * 0.25, -0.42, -0.63)
		sleeve.rotation_degrees = Vector3(72.0, 0.0, side * -17.0)
		sleeve.material_override = sleeve_material
		sleeve.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fps_arms_root.add_child(sleeve)

		var glove := MeshInstance3D.new()
		var glove_mesh := SphereMesh.new()
		glove_mesh.radius = 0.105
		glove_mesh.height = 0.19
		glove_mesh.radial_segments = 12
		glove.mesh = glove_mesh
		glove.position = Vector3(side * 0.19, -0.52, -0.91)
		glove.material_override = glove_material
		glove.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fps_arms_root.add_child(glove)


func _make_weapon() -> void:
	weapon_root = Node3D.new()
	# FPS viewmodel offset (right-hand)
	weapon_root.position = Vector3(0.22, -0.18, -0.42)
	camera.add_child(weapon_root)

	weapon_model_holder = Node3D.new()
	weapon_model_holder.name = "ModelHolder"
	weapon_root.add_child(weapon_model_holder)

	# Procedural fallback (shown only if glTF missing)
	weapon_fallback_visual = Node3D.new()
	weapon_fallback_visual.name = "FallbackVisual"
	weapon_root.add_child(weapon_fallback_visual)

	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(0.13, 0.14, 0.58)
	body.mesh = body_mesh
	weapon_body_mat = StandardMaterial3D.new()
	weapon_body_mat.albedo_color = Color(0.12, 0.13, 0.16)
	weapon_body_mat.roughness = 0.38
	weapon_body_mat.metallic = 0.45
	body.material_override = weapon_body_mat
	weapon_fallback_visual.add_child(body)

	var stripe := MeshInstance3D.new()
	var stripe_mesh := BoxMesh.new()
	stripe_mesh.size = Vector3(0.136, 0.03, 0.34)
	stripe.mesh = stripe_mesh
	stripe.position = Vector3(0.0, 0.03, -0.04)
	weapon_stripe_mat = StandardMaterial3D.new()
	weapon_stripe_mat.albedo_color = Color(1.0, 0.62, 0.12)
	weapon_stripe_mat.roughness = 0.28
	weapon_stripe_mat.metallic = 0.55
	stripe.material_override = weapon_stripe_mat
	weapon_fallback_visual.add_child(stripe)

	var barrel := MeshInstance3D.new()
	var barrel_mesh := BoxMesh.new()
	barrel_mesh.size = Vector3(0.055, 0.055, 0.26)
	barrel.mesh = barrel_mesh
	barrel.position = Vector3(0.0, 0.03, -0.37)
	var barrel_mat := StandardMaterial3D.new()
	barrel_mat.albedo_color = Color(0.25, 0.28, 0.33)
	barrel_mat.metallic = 0.75
	barrel.material_override = barrel_mat
	weapon_fallback_visual.add_child(barrel)

	muzzle_flash = MeshInstance3D.new()
	var mf_mesh := SphereMesh.new()
	mf_mesh.radius = 0.06
	mf_mesh.height = 0.12
	muzzle_flash.mesh = mf_mesh
	muzzle_flash.position = Vector3(0.0, 0.02, -0.55)
	var mf_mat := StandardMaterial3D.new()
	mf_mat.albedo_color = Color(1.0, 0.85, 0.25)
	mf_mat.emission_enabled = true
	mf_mat.emission = Color(1.0, 0.65, 0.10)
	mf_mat.emission_energy_multiplier = 3.0
	muzzle_flash.material_override = mf_mat
	muzzle_flash.visible = false
	muzzle_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	weapon_root.add_child(muzzle_flash)


func _create_touch_joystick() -> void:
	joystick_layer = CanvasLayer.new()
	joystick_layer.layer = 10
	joystick_layer.visible = controls_enabled
	add_child(joystick_layer)

	joystick_root = Control.new()
	joystick_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	joystick_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick_layer.add_child(joystick_root)

	joystick_base = Panel.new()
	joystick_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick_base.add_theme_stylebox_override(
		"panel",
		_make_circle_style(
			Color(0.04, 0.06, 0.09, 0.46),
			Color(1.0, 0.72, 0.18, 0.85),
			3
		)
	)
	joystick_root.add_child(joystick_base)

	sprint_lock_badge = Panel.new()
	sprint_lock_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sprint_lock_badge.size = Vector2(44.0, 44.0)
	sprint_lock_badge.add_theme_stylebox_override(
		"panel",
		_make_circle_style(
			Color(0.08, 0.14, 0.22, 0.68),
			Color(0.35, 0.85, 1.0, 0.85),
			2
		)
	)
	sprint_lock_badge.visible = false
	joystick_root.add_child(sprint_lock_badge)

	sprint_lock_icon = TextureRect.new()
	sprint_lock_icon.texture = load("res://assets/sprint_runner.svg")
	sprint_lock_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprint_lock_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprint_lock_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sprint_lock_icon.offset_left = 7
	sprint_lock_icon.offset_top = 7
	sprint_lock_icon.offset_right = -7
	sprint_lock_icon.offset_bottom = -7
	sprint_lock_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sprint_lock_badge.add_child(sprint_lock_icon)

	joystick_knob = Panel.new()
	joystick_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick_knob.add_theme_stylebox_override(
		"panel",
		_make_circle_style(
			Color(1.0, 0.56, 0.12, 0.94),
			Color(1.0, 0.94, 0.78, 0.96),
			2
		)
	)
	joystick_root.add_child(joystick_knob)

	_update_joystick_geometry()
	_reset_joystick_visual()


func _make_circle_style(fill_color: Color, border_color: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill_color
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.corner_radius_top_left = 999
	style.corner_radius_top_right = 999
	style.corner_radius_bottom_left = 999
	style.corner_radius_bottom_right = 999
	return style


func _update_joystick_geometry() -> void:
	if not is_instance_valid(joystick_base) or not is_instance_valid(joystick_knob):
		return

	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	last_viewport_size = viewport_size
	joystick_radius = clampf(minf(viewport_size.x, viewport_size.y) * 0.105, 48.0, 76.0)
	joystick_knob_size = joystick_radius * 0.70
	joystick_base.size = Vector2.ONE * joystick_radius * 2.0
	joystick_knob.size = Vector2.ONE * joystick_knob_size


func _default_joystick_center() -> Vector2:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var base_x: float = (viewport_size.x - joystick_radius - 44.0) if (left_handed_hud or control_profile == 2) else (joystick_radius + 44.0)
	return Vector2(base_x, viewport_size.y - joystick_radius - 44.0) + joystick_offset


func _place_joystick(center: Vector2, stick_offset: Vector2) -> void:
	if not is_instance_valid(joystick_base) or not is_instance_valid(joystick_knob):
		return

	joystick_base.position = center - Vector2.ONE * joystick_radius
	var knob_center: Vector2 = center + stick_offset
	joystick_knob.position = knob_center - Vector2.ONE * (joystick_knob_size * 0.5)

	if is_instance_valid(sprint_lock_badge):
		sprint_lock_badge.position = center + Vector2(-22.0, -joystick_radius - 56.0)
		if drag_sprint_locked:
			sprint_lock_badge.add_theme_stylebox_override(
				"panel",
				_make_circle_style(Color(0.08, 0.72, 0.95, 0.96), Color.WHITE, 2)
			)
		else:
			sprint_lock_badge.add_theme_stylebox_override(
				"panel",
				_make_circle_style(Color(0.08, 0.14, 0.22, 0.68), Color(0.35, 0.85, 1.0, 0.85), 2)
			)


func _reset_joystick_visual() -> void:
	if is_instance_valid(sprint_lock_badge):
		sprint_lock_badge.visible = drag_sprint_locked
	if is_instance_valid(joystick_base):
		_place_joystick(_default_joystick_center(), Vector2.ZERO)


func _detect_surface_type() -> int:
	if absf(global_position.x) > 20.0:
		return 1
	if absf(global_position.x) > 9.0 and absf(global_position.z) < 25.0:
		return 2
	return 0


func _physics_process(delta: float) -> void:
	if not controls_enabled:
		return

	if gyro_enabled:
		var g: Vector3 = Input.get_gyroscope()
		if g.length() > 0.02:
			_rotate_camera(Vector2(g.y * 12.0 * gyro_sensitivity, g.x * 12.0 * gyro_sensitivity))

	if auto_fire_enabled and not firing:
		var aim_query := PhysicsRayQueryParameters3D.create(camera.global_position, camera.global_position - camera.global_transform.basis.z * 55.0)
		aim_query.exclude = [get_rid()]
		var aim_hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(aim_query)
		if not aim_hit.is_empty():
			var c: Object = aim_hit.get("collider")
			if is_instance_valid(c) and "team" in c and int(c.team) != player_team:
				start_fire()

	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	if is_instance_valid(joystick_base) and viewport_size != last_viewport_size:
		_update_joystick_geometry()
		if move_touch == -1:
			_reset_joystick_visual()

	if is_reloading:
		reload_timer -= delta
		if reload_timer <= 0.0:
			is_reloading = false
			var wdata: Dictionary = get_current_weapon_data()
			var needed: int = int(wdata["mag"]) - mag_ammo[current_weapon]
			var take: int = mini(needed, reserve_ammo[current_weapon])
			mag_ammo[current_weapon] += take
			reserve_ammo[current_weapon] -= take
			_emit_ammo_hud()

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	var movement_input := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)

	if move_touch != -1:
		movement_input = move_vector
		if drag_sprint_locked and move_vector.y > 0.35:
			drag_sprint_locked = false
			if is_instance_valid(sprint_lock_badge):
				sprint_lock_badge.visible = false
	elif drag_sprint_locked:
		movement_input = Vector2(0.0, -1.0)

	movement_input = movement_input.limit_length(1.0)

	var sprint_active: bool = false
	if not crouching and not ads_active:
		if manual_sprint_held or Input.is_key_pressed(KEY_SHIFT):
			sprint_active = true
			if movement_input.length() < 0.05:
				movement_input = Vector2(0.0, -1.0)
		elif drag_sprint_locked and movement_input.y <= -0.15:
			sprint_active = true

	if sprint_active != is_sprinting_now:
		is_sprinting_now = sprint_active
		sprint_state_changed.emit(is_sprinting_now)

	var direction: Vector3 = (transform.basis * Vector3(movement_input.x, 0.0, movement_input.y)).normalized()
	var current_speed: float = SPRINT_SPEED if is_sprinting_now else (CROUCH_SPEED if crouching else SPEED)

	velocity.x = direction.x * current_speed
	velocity.z = direction.z * current_speed
	move_and_slide()

	if is_instance_valid(camera):
		var target_cam_y: float = 0.12 if crouching else 0.55
		camera.position.y = lerpf(camera.position.y, target_cam_y, clampf(delta * 12.0, 0.0, 1.0))

		var wdata: Dictionary = get_current_weapon_data()
		var is_sniper: bool = int(wdata["cat"]) == WeaponDatabase.Category.SNIPER
		var target_fov: float = (28.0 if is_sniper else ADS_FOV) if ads_active else (SPRINT_FOV if is_sprinting_now else BASE_FOV)
		camera.fov = lerpf(camera.fov, target_fov, clampf(delta * 12.0, 0.0, 1.0))

	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and horiz_speed > 1.5:
		step_timer -= delta * (1.55 if is_sprinting_now else (0.75 if crouching else 1.0))
		if step_timer <= 0.0:
			step_timer = 0.42
			if is_instance_valid(sound_fx):
				sound_fx.play_footstep(is_sprinting_now, _detect_surface_type())
	else:
		step_timer = 0.12

	if muzzle_timer > 0.0:
		muzzle_timer -= delta
		if muzzle_timer <= 0.0 and is_instance_valid(muzzle_flash):
			muzzle_flash.visible = false

	if weapon_inspect_timer > 0.0:
		weapon_inspect_timer -= delta

	if is_instance_valid(weapon_root):
		weapon_recoil = lerpf(weapon_recoil, 0.0, clampf(delta * 15.0, 0.0, 1.0))
		var ads_pos := Vector3(0.0, -0.14, -0.38)
		var hip_pos := Vector3(0.27, -0.21, -0.50)
		var base_wpos: Vector3 = ads_pos if ads_active else hip_pos
		var inspect_roll: float = sin(weapon_inspect_timer * 6.0) * 0.25 if weapon_inspect_timer > 0.0 else 0.0
		weapon_root.position = weapon_root.position.lerp(base_wpos + Vector3(0.0, 0.0, weapon_recoil * 0.075), clampf(delta * 16.0, 0.0, 1.0))
		weapon_root.rotation = Vector3(weapon_recoil * 0.09, inspect_roll * 0.5, inspect_roll)

	if firing and not is_reloading:
		fire_timer -= delta
		if fire_timer <= 0.0:
			shoot()
			fire_timer = float(get_current_weapon_data()["fire_rate"])


func _is_blocked_by_hud(point: Vector2) -> bool:
	if sprint_touch_rect.has_point(point) or jump_touch_rect.has_point(point):
		return true
	for r in extra_hud_rects:
		if r.has_point(point):
			return true
	return false


func _input(event: InputEvent) -> void:
	if not controls_enabled:
		return

	var viewport_size: Vector2 = get_viewport().get_visible_rect().size

	if event is InputEventMouseMotion:
		if not _is_touch_device() and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_rotate_camera(event.relative)
		return

	if event is InputEventScreenTouch:
		if event.pressed:
			if fire_touch_rect.has_point(event.position):
				if fire_touch == -1:
					fire_touch = event.index
					fire_last = event.position
				return

			if _is_blocked_by_hud(event.position):
				return

			var move_zone_max_x: float = viewport_size.x * (0.58 if (left_handed_hud or control_profile == 2) else 0.48)
			var is_move_side: bool = (event.position.x > viewport_size.x * 0.52) if (left_handed_hud or control_profile == 2) else (event.position.x < move_zone_max_x)
			if is_move_side:
				if move_touch == -1 and event.position.y > viewport_size.y * 0.14:
					move_touch = event.index
					move_origin = _clamp_joystick_center(event.position, viewport_size)
					move_vector = Vector2.ZERO
					if is_instance_valid(joystick_base):
						_place_joystick(move_origin, Vector2.ZERO)
					if is_instance_valid(sprint_lock_badge):
						sprint_lock_badge.visible = true
			else:
				if look_touch == -1:
					look_touch = event.index
					look_last = event.position
		else:
			if event.index == move_touch:
				move_touch = -1
				move_vector = Vector2.ZERO
				_reset_joystick_visual()
			elif event.index == look_touch:
				look_touch = -1
			elif event.index == fire_touch:
				fire_touch = -1

	elif event is InputEventScreenDrag:
		if event.index == move_touch:
			var raw_offset: Vector2 = event.position - move_origin
			if raw_offset.y < -joystick_radius * 1.15 and absf(raw_offset.x) < joystick_radius * 1.1:
				drag_sprint_locked = true
			elif raw_offset.y > joystick_radius * 0.35:
				drag_sprint_locked = false

			var clamped_offset: Vector2 = raw_offset.limit_length(joystick_radius)
			move_vector = clamped_offset / joystick_radius
			if move_vector.length() < JOYSTICK_DEADZONE:
				move_vector = Vector2.ZERO
			_place_joystick(move_origin, clamped_offset)

		elif event.index == look_touch:
			var look_delta: Vector2 = event.position - look_last
			_rotate_camera(look_delta)
			look_last = event.position

		elif event.index == fire_touch:
			var aim_delta: Vector2 = event.position - fire_last
			_rotate_camera(aim_delta * 1.05)
			fire_last = event.position


func _clamp_joystick_center(point: Vector2, viewport_size: Vector2) -> Vector2:
	var margin: float = joystick_radius + 8.0
	return Vector2(
		clampf(point.x, margin, maxf(margin, viewport_size.x * 0.45 - margin)),
		clampf(point.y, margin, maxf(margin, viewport_size.y - margin))
	)


func _rotate_camera(relative: Vector2) -> void:
	var zoom_scale: float = 1.0
	if ads_active:
		var is_sniper: bool = int(get_current_weapon_data()["cat"]) == WeaponDatabase.Category.SNIPER
		zoom_scale = scope_sens_multiplier if is_sniper else ads_sens_multiplier
	var sens: float = BASE_SENSITIVITY * 2.8 * sensitivity_multiplier * zoom_scale
	rotate_y(-relative.x * sens)
	camera.rotate_x(-relative.y * sens)
	camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-80.0), deg_to_rad(80.0))


func inspect_weapon() -> void:
	if not controls_enabled:
		return
	weapon_inspect_timer = 1.2
	if is_instance_valid(sound_fx):
		sound_fx.play_weapon_swap()


func start_fire() -> void:
	if not controls_enabled:
		return
	firing = true
	fire_timer = 0.0


func stop_fire() -> void:
	firing = false


func toggle_ads() -> void:
	if not controls_enabled:
		return
	ads_active = not ads_active
	if is_instance_valid(sound_fx):
		sound_fx.play_click()


func toggle_crouch() -> void:
	if not controls_enabled:
		return
	crouching = not crouching
	if crouching:
		drag_sprint_locked = false
		manual_sprint_held = false
	if is_instance_valid(sound_fx):
		sound_fx.play_click()


func switch_weapon() -> void:
	if not controls_enabled or is_reloading:
		return
	if owned_weapons.is_empty():
		return
	var idx_in_owned: int = owned_weapons.find(current_weapon)
	if idx_in_owned < 0:
		idx_in_owned = 0
	idx_in_owned = (idx_in_owned + 1) % owned_weapons.size()
	current_weapon = owned_weapons[idx_in_owned]
	ads_active = false
	_update_weapon_visual()
	if is_instance_valid(weapon_root):
		weapon_root.visible = true
		weapon_recoil = 0.65
	if is_instance_valid(sound_fx):
		sound_fx.play_weapon_swap()
	_emit_ammo_hud()


## Buy a weapon by database index. Returns true if successful.
func buy_weapon(weapon_index: int) -> bool:
	if weapon_index < 0 or weapon_index >= WeaponDatabase.count():
		return false
	var w: Dictionary = WeaponDatabase.get_weapon(weapon_index)
	var price: int = int(w["price"])
	if money < price:
		return false
	if owned_weapons.has(weapon_index):
		# already owned → just refill ammo
		mag_ammo[weapon_index] = int(w["mag"])
		reserve_ammo[weapon_index] = int(w["reserve"])
		current_weapon = weapon_index
		_update_weapon_visual()
		_emit_ammo_hud()
		return true
	money -= price
	owned_weapons.append(weapon_index)
	mag_ammo[weapon_index] = int(w["mag"])
	reserve_ammo[weapon_index] = int(w["reserve"])
	current_weapon = weapon_index
	_update_weapon_visual()
	_emit_ammo_hud()
	return true


func add_money(amount: int) -> void:
	money = maxi(0, money + amount)


func trigger_reload() -> void:
	if not controls_enabled or is_reloading:
		return
	var w: Dictionary = get_current_weapon_data()
	if int(w["cat"]) == WeaponDatabase.Category.KNIFE:
		return
	if mag_ammo[current_weapon] >= int(w["mag"]) or reserve_ammo[current_weapon] <= 0:
		return
	is_reloading = true
	reload_timer = float(w["reload"])
	_play_weapon_action(PackedStringArray(["reload"]))
	if is_instance_valid(sound_fx):
		sound_fx.play_reload()
	_emit_ammo_hud()


func cycle_grenade_type() -> void:
	if not controls_enabled:
		return
	current_grenade_type = (current_grenade_type + 1) % grenade_names.size()
	if is_instance_valid(sound_fx):
		sound_fx.play_click()
	grenade_count_changed.emit(grenade_count, grenade_names[current_grenade_type])


func throw_grenade() -> void:
	if not controls_enabled or grenade_count <= 0:
		return
	grenade_count -= 1
	grenade_count_changed.emit(grenade_count, grenade_names[current_grenade_type])
	if is_instance_valid(sound_fx):
		sound_fx.play_click()
	var origin: Vector3 = camera.global_position + (-camera.global_transform.basis.z * 0.85) + Vector3(0.0, -0.1, 0.0)
	var forward_dir: Vector3 = (-camera.global_transform.basis.z + Vector3(0.0, 0.22, 0.0)).normalized()
	throw_grenade_requested.emit(origin, forward_dir * 16.5, current_grenade_type)


func start_sprint() -> void:
	if not controls_enabled:
		return
	crouching = false
	manual_sprint_held = true


func stop_sprint() -> void:
	manual_sprint_held = false


func jump() -> void:
	if not controls_enabled:
		return
	if crouching:
		crouching = false
		return
	if is_on_floor():
		velocity.y = JUMP_VELOCITY
		if is_instance_valid(sound_fx):
			sound_fx.play_jump()


func shoot() -> void:
	var w: Dictionary = get_current_weapon_data()
	var is_knife: bool = int(w["cat"]) == WeaponDatabase.Category.KNIFE
	_play_weapon_action(PackedStringArray(["slash", "stab", "knife", "attack"]) if is_knife else PackedStringArray(["fire", "shoot", "attack"]))

	if is_knife:
		weapon_recoil = 1.1
		if is_instance_valid(sound_fx):
			sound_fx.play_gunshot(0)  # temporary
		var k_from: Vector3 = camera.global_position
		var k_to: Vector3 = k_from + (-camera.global_transform.basis.z * 2.4)
		var k_q := PhysicsRayQueryParameters3D.create(k_from, k_to)
		k_q.exclude = [get_rid()]
		var k_hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(k_q)
		if not k_hit.is_empty():
			var kt: Object = k_hit.get("collider")
			var kpos: Vector3 = k_hit.get("position", k_to)
			var knorm: Vector3 = k_hit.get("normal", Vector3.UP)
			if is_instance_valid(kt) and kt.has_method("take_damage"):
				if "team" in kt and int(kt.team) == player_team:
					return
				var hs: bool = kpos.y > (kt.global_position.y + 1.65)
				var dmg: float = float(w["damage"]) * (float(w["hs_mult"]) if hs else 1.0)
				kt.take_damage(dmg, hs)
				bot_hit.emit(hs, dmg)
				bullet_impact_requested.emit(kpos, knorm, true, hs)
				if is_instance_valid(sound_fx):
					if hs:
						sound_fx.play_headshot()
					else:
						sound_fx.play_hit()
			else:
				bullet_impact_requested.emit(kpos, knorm, false, false)
		return

	if mag_ammo[current_weapon] <= 0:
		trigger_reload()
		return

	mag_ammo[current_weapon] -= 1
	_emit_ammo_hud()

	# Recoil from data
	weapon_recoil = float(w["recoil_p"]) * 0.55
	if is_instance_valid(muzzle_flash):
		muzzle_flash.visible = true
		muzzle_timer = 0.045
	if is_instance_valid(sound_fx):
		sound_fx.play_gunshot(0)

	var from: Vector3 = camera.global_position
	var base_spread: float = float(w["spread"])
	if ads_active:
		base_spread *= 0.35
	if is_sprinting_now:
		base_spread += float(w["spread_move"])
	elif Vector2(velocity.x, velocity.z).length() > 1.0:
		base_spread += float(w["spread_move"]) * 0.5

	var dir: Vector3 = (-camera.global_transform.basis.z + Vector3(
		randf_range(-base_spread, base_spread),
		randf_range(-base_spread, base_spread),
		randf_range(-base_spread, base_spread)
	)).normalized()
	var to: Vector3 = from + dir * 180.0

	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [get_rid()]
	query.collide_with_bodies = true
	query.collide_with_areas = true
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)

	if not hit.is_empty():
		var target: Object = hit.get("collider")
		var hit_pos: Vector3 = hit.get("position", to)
		var hit_norm: Vector3 = hit.get("normal", Vector3.UP)
		if is_instance_valid(target) and target.has_method("take_damage"):
			if "team" in target and int(target.team) == player_team:
				return
			var is_hs: bool = hit_pos.y > (target.global_position.y + 1.65)
			var base_dmg: float = float(w["damage"])
			var dealt: float = base_dmg * (float(w["hs_mult"]) if is_hs else 1.0)
			# simple armor pen later
			target.take_damage(dealt, is_hs)
			bot_hit.emit(is_hs, dealt)
			bullet_impact_requested.emit(hit_pos, hit_norm, true, is_hs)
			if is_instance_valid(sound_fx):
				if is_hs:
					sound_fx.play_headshot()
				else:
					sound_fx.play_hit()
		else:
			bullet_impact_requested.emit(hit_pos, hit_norm, false, false)

	if mag_ammo[current_weapon] <= 0:
		trigger_reload()
