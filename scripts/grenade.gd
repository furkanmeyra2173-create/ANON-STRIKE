extends RigidBody3D
class_name ThrownGrenade

signal grenade_exploded(pos: Vector3, g_type: int)

enum GrenadeType {
	HE,
	SMOKE,
	FLASH
}

var grenade_type: int = GrenadeType.HE
var fuse_time: float = 1.6
var _exploded: bool = false
var _timer: float = 0.0


func _ready() -> void:
	mass = 0.65
	contact_monitor = true
	max_contacts_reported = 4

	var mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.12
	sphere.height = 0.24
	sphere.radial_segments = 10
	sphere.rings = 6
	mesh.mesh = sphere

	var mat := StandardMaterial3D.new()
	if grenade_type == GrenadeType.SMOKE:
		mat.albedo_color = Color(0.78, 0.82, 0.86)
	elif grenade_type == GrenadeType.FLASH:
		mat.albedo_color = Color(1.0, 0.92, 0.25)
	else:
		mat.albedo_color = Color(0.24, 0.56, 0.24)
	mat.roughness = 0.4
	mesh.material_override = mat
	add_child(mesh)

	var col := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.12
	col.shape = shape
	add_child(col)


func _physics_process(delta: float) -> void:
	if _exploded:
		return
	_timer += delta
	if _timer >= fuse_time:
		_detonate()


func _detonate() -> void:
	if _exploded:
		return
	_exploded = true
	grenade_exploded.emit(global_position, grenade_type)
	queue_free()
