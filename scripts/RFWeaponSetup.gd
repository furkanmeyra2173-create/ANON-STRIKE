@tool
class_name RFWeaponSetup
extends Node3D
## RetroFleshed Arsenal 128 — Drop-in Godot 4 LOD + Toggleable Collider + Socket Helper.
## Attach to or instantiate around any imported Arsenal .gltf scene (`combined_lod` or `with_colliders`).

@export var lod1_distance: float = 12.0
@export var lod2_distance: float = 28.0
@export var max_draw_distance: float = 80.0
@export var enable_collider: bool = true:
	set(value):
		enable_collider = value
		_apply_collider_toggle()

var sockets: Dictionary = {}
var articulated_parts: Dictionary = {}


func _ready() -> void:
	configure_weapon()


func configure_weapon() -> void:
	sockets.clear()
	articulated_parts.clear()
	_walk_tree(self)
	_apply_collider_toggle()


func _walk_tree(node: Node) -> void:
	if node is Marker3D or (node is Node3D and node.name.begins_with("Socket_")):
		sockets[node.name] = node
	if node is MeshInstance3D:
		var nm := node.name
		if nm.ends_with("_LOD0"):
			node.visibility_range_begin = 0.0
			node.visibility_range_end = lod1_distance
			node.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		elif nm.ends_with("_LOD1"):
			node.visibility_range_begin = lod1_distance
			node.visibility_range_end = lod2_distance
			node.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		elif nm.ends_with("_LOD2"):
			node.visibility_range_begin = lod2_distance
			node.visibility_range_end = max_draw_distance
			node.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		for part_key in ["Slide", "Bolt", "Trigger", "Magazine", "Cylinder", "Hammer", "Lever", "Stock", "Charging_Handle", "Top_Cover", "Pump", "Barrel"]:
			if part_key in nm and "_LOD1" not in nm and "_LOD2" not in nm:
				articulated_parts[part_key] = node
	for child in node.get_children():
		_walk_tree(child)


func _apply_collider_toggle() -> void:
	_toggle_colliders_recursive(self, enable_collider)


func _toggle_colliders_recursive(node: Node, enabled: bool) -> void:
	if node is CollisionShape3D or node is CollisionPolygon3D:
		node.disabled = not enabled
	elif node is StaticBody3D or node is PhysicsBody3D:
		if "-convcol" in node.name or "colonly" in String(node.name).to_lower():
			node.collision_layer = 1 if enabled else 0
			node.collision_mask = 1 if enabled else 0
	for child in node.get_children():
		_toggle_colliders_recursive(child, enabled)


func strip_colliders() -> void:
	## Permanently remove collider nodes at runtime (e.g. for FPS first-person viewmodels).
	for child in get_children():
		if "-convcol" in child.name or child is StaticBody3D or child is CollisionShape3D:
			child.queue_free()
		else:
			_strip_recursive(child)


func _strip_recursive(node: Node) -> void:
	for child in node.get_children():
		if "-convcol" in child.name or child is StaticBody3D or child is CollisionShape3D:
			child.queue_free()
		else:
			_strip_recursive(child)


func get_socket(socket_name: String) -> Node3D:
	return sockets.get(socket_name, null)
