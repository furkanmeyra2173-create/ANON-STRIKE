extends CharacterBody3D

signal bot_died(bot_node, headshot: bool)
signal bot_fired_at_player(damage: float)

var player_path: NodePath
var player: Node3D
var bot_name: String = "BOT_UNIT"
var team: int = 1
var combat_active: bool = false
var difficulty: int = 1
var health := 100.0
var armor := 50.0
var max_health := 100.0
var speed := 3.1
var attack_cooldown := 1.2
var strafe_dir := 1.0
var strafe_timer := 0.0
var patrol_timer := 0.0
var patrol_dir := Vector3.ZERO
var gravity := 18.0

var body_mesh: MeshInstance3D
var head_mesh: MeshInstance3D
var body_mat: StandardMaterial3D
var visor_mat: StandardMaterial3D
var hit_flash_timer := 0.0
var base_color: Color = Color(0.86, 0.16, 0.20)
var last_hit_headshot := false
var procedural_parts: Array[MeshInstance3D] = []
var character_animation_player: AnimationPlayer
var character_idle_animation: String = ""
var character_move_animation: String = ""
var current_character_animation: String = ""


func _ready() -> void:
	base_color = Color(0.14, 0.52, 0.92) if team == 0 else Color(0.86, 0.16, 0.20)

	match difficulty:
		0:
			speed = 2.3
			max_health = 80.0
			armor = 25.0
		2:
			speed = 4.3
			max_health = 120.0
			armor = 80.0
		_:
			speed = 3.2
			max_health = 100.0
			armor = 50.0
	health = max_health

	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	capsule.radial_segments = 12
	capsule.rings = 4
	body_mesh = MeshInstance3D.new()
	body_mesh.mesh = capsule
	body_mesh.position.y = 0.9

	body_mat = StandardMaterial3D.new()
	body_mat.albedo_color = base_color
	body_mat.roughness = 0.62
	body_mesh.material_override = body_mat
	add_child(body_mesh)
	procedural_parts.append(body_mesh)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

	head_mesh = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.24
	sphere.height = 0.48
	sphere.radial_segments = 10
	sphere.rings = 6
	head_mesh.mesh = sphere
	head_mesh.position.y = 1.95
	head_mesh.material_override = body_mat
	add_child(head_mesh)
	procedural_parts.append(head_mesh)

	var visor := MeshInstance3D.new()
	var vmesh := BoxMesh.new()
	vmesh.size = Vector3(0.30, 0.10, 0.14)
	visor.mesh = vmesh
	visor.position = Vector3(0.0, 1.96, -0.19)
	visor_mat = StandardMaterial3D.new()
	visor_mat.albedo_color = Color(0.35, 0.92, 1.0) if team == 0 else Color(1.0, 0.82, 0.22)
	visor_mat.emission_enabled = true
	visor_mat.emission = visor_mat.albedo_color
	visor_mat.emission_energy_multiplier = 1.4
	visor.material_override = visor_mat
	add_child(visor)
	procedural_parts.append(visor)

	var gun := MeshInstance3D.new()
	var gmesh := BoxMesh.new()
	gmesh.size = Vector3(0.10, 0.12, 0.46)
	gun.mesh = gmesh
	gun.position = Vector3(0.28, 1.15, -0.25)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.12, 0.13, 0.15)
	gun.material_override = gmat
	add_child(gun)
	procedural_parts.append(gun)
	_load_team_character_model()

	strafe_dir = -1.0 if randf() < 0.5 else 1.0
	attack_cooldown = randf_range(0.85, 1.75)
	_pick_patrol_dir()

	await get_tree().process_frame
	player = get_node_or_null(player_path)


func _load_team_character_model() -> void:
	var model_path := "res://assets/imported_models/sas__cs2_agent_model_blue.glb" if team == 0 else "res://assets/imported_models/cs2_terrorist.glb"
	if not ResourceLoader.exists(model_path):
		push_warning("Team character model missing: " + model_path)
		return
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_warning("Could not load team character model: " + model_path)
		return
	var model := packed.instantiate() as Node3D
	if model == null:
		push_warning("Team character model root is not Node3D: " + model_path)
		return
	model.name = "TeamCharacterModel"
	model.rotation_degrees.y = 180.0
	add_child(model)

	# Fit imported agents to the existing 1.8 m capsule/collider.
	var bounds := AABB()
	var found_bounds := false
	for item in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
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
		model.position.y = -bounds.position.y * fit_scale

	for item in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance != null:
			mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mesh_instance.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

	# Use clips embedded in the imported GLB when available.
	for item in model.find_children("*", "AnimationPlayer", true, false):
		var animation_player := item as AnimationPlayer
		if animation_player == null:
			continue
		var names := animation_player.get_animation_list()
		if names.is_empty():
			continue
		character_animation_player = animation_player
		for animation_name in names:
			var lower_name := String(animation_name).to_lower()
			if character_idle_animation == "" and (lower_name.contains("idle") or lower_name.contains("stand")):
				character_idle_animation = String(animation_name)
			if character_move_animation == "" and (lower_name.contains("run") or lower_name.contains("walk") or lower_name.contains("move")):
				character_move_animation = String(animation_name)
		if character_idle_animation == "":
			character_idle_animation = String(names[0])
		break
	_update_character_animation()

	# Keep the existing collider and hit logic; hide only placeholder visuals.
	for part in procedural_parts:
		if is_instance_valid(part):
			part.visible = false
func _update_character_animation() -> void:
	if not is_instance_valid(character_animation_player):
		return
	var moving := Vector2(velocity.x, velocity.z).length() > 0.35
	var desired := character_move_animation if moving and character_move_animation != "" else character_idle_animation
	if desired == "" or desired == current_character_animation:
		return
	if character_animation_player.has_animation(desired):
		character_animation_player.play(desired)
		current_character_animation = desired


func _pick_patrol_dir() -> void:
	var ang: float = randf_range(0.0, TAU)
	patrol_dir = Vector3(cos(ang), 0.0, sin(ang)).normalized()
	patrol_timer = randf_range(1.6, 3.4)


func _find_nearest_enemy() -> Node3D:
	var best_target: Node3D = null
	var best_dist: float = 99999.0

	var player_team: int = 0
	if is_instance_valid(player) and "player_team" in player:
		player_team = int(player.player_team)

	if team != player_team and is_instance_valid(player):
		best_target = player
		best_dist = global_position.distance_to(player.global_position)

	for node in get_tree().get_nodes_in_group("bots"):
		if node == self or not is_instance_valid(node):
			continue
		if node.team != team:
			var d: float = global_position.distance_to(node.global_position)
			if d < best_dist:
				best_dist = d
				best_target = node
	return best_target


func _physics_process(delta: float) -> void:
	if hit_flash_timer > 0.0:
		hit_flash_timer -= delta
		if hit_flash_timer <= 0.0 and is_instance_valid(body_mat):
			body_mat.albedo_color = base_color

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	var target: Node3D = _find_nearest_enemy()
	if not is_instance_valid(target):
		patrol_timer -= delta
		if patrol_timer <= 0.0:
			_pick_patrol_dir()
		velocity.x = patrol_dir.x * speed * 0.55
		velocity.z = patrol_dir.z * speed * 0.55
		if patrol_dir.length() > 0.1:
			look_at(global_position + patrol_dir, Vector3.UP)
		move_and_slide()
		_update_character_animation()
		return

	var flat: Vector3 = target.global_position - global_position
	flat.y = 0.0
	var distance: float = flat.length()

	var stop_range: float = 9.5 if combat_active else 2.2
	if distance > stop_range:
		var dir: Vector3 = flat.normalized()
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
	else:
		if combat_active:
			strafe_timer -= delta
			if strafe_timer <= 0.0:
				strafe_dir = -strafe_dir
				strafe_timer = randf_range(1.1, 2.2)
			var right_dir: Vector3 = Vector3(-flat.z, 0.0, flat.x).normalized()
			velocity.x = right_dir.x * speed * 0.70 * strafe_dir
			velocity.z = right_dir.z * speed * 0.70 * strafe_dir
		else:
			velocity.x = move_toward(velocity.x, 0.0, speed)
			velocity.z = move_toward(velocity.z, 0.0, speed)

	if distance > 0.2:
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)

	move_and_slide()
	_update_character_animation()

	if combat_active and distance < 44.0:
		attack_cooldown -= delta
		if attack_cooldown <= 0.0:
			var base_cd: float = 1.75 if difficulty == 0 else (0.85 if difficulty == 2 else 1.25)
			attack_cooldown = randf_range(base_cd * 0.8, base_cd * 1.3)
			_try_fire_at(target)


func _try_fire_at(target: Node3D) -> void:
	if not is_instance_valid(target):
		return
	var from: Vector3 = global_position + Vector3(0.0, 1.45, 0.0)
	var to: Vector3 = target.global_position + Vector3(0.0, 1.1, 0.0)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var collider: Object = hit.get("collider")
	if collider == target:
		var dmg: float = 6.0 if difficulty == 0 else (13.0 if difficulty == 2 else 9.0)
		if target == player:
			bot_fired_at_player.emit(dmg)
		elif is_instance_valid(collider) and collider.has_method("take_damage"):
			collider.take_damage(dmg * 2.4, false)


func take_damage(amount: float, is_headshot: bool = false) -> void:
	last_hit_headshot = is_headshot
	var final_dmg: float = amount * (1.45 if is_headshot else 1.0)
	if armor > 0.0:
		var absorbed: float = minf(armor, final_dmg * 0.35)
		armor -= absorbed
		final_dmg -= absorbed
	health -= final_dmg
	if is_instance_valid(body_mat):
		body_mat.albedo_color = Color(1.0, 0.92, 0.45)
		hit_flash_timer = 0.10
	if health <= 0.0:
		bot_died.emit(self, last_hit_headshot)
		queue_free()
