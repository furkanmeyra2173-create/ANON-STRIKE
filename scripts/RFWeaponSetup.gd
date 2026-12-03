@tool
class_name RFWeaponSetup
extends Node3D
## Configures an imported weapon model. This helper is a child of the model root,
## so all operations deliberately target the parent model instead of this helper.

@export_range(0.0, 1000.0, 0.1) var lod1_distance: float = 12.0
@export_range(0.0, 2000.0, 0.1) var lod2_distance: float = 28.0
@export_range(0.0, 5000.0, 0.1) var max_draw_distance: float = 80.0
@export var enable_collider: bool = true:
	set(value):
		enable_collider = value
		if is_inside_tree():
			_apply_collider_toggle()

var sockets: Dictionary = {}
var articulated_parts: Dictionary = {}


func _ready() -> void:
	configure_weapon()


func _get_model_root() -> Node:
	var parent_node: Node = get_parent()
	if parent_node is Node3D:
		return parent_node
	return self


func configure_weapon() -> void:
	sockets.clear()
	articulated_parts.clear()
	_walk_tree(_get_model_root())
	_apply_collider_toggle()


func _walk_tree(node: Node) -> void:
	var node_name: String = String(node.name)

	if node is Marker3D or (node is Node3D and node_name.begins_with("Socket_")):
		sockets[node_name] = node

	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if node_name.ends_with("_LOD0"):
			mesh_instance.visibility_range_begin = 0.0
			mesh_instance.visibility_range_end = lod1_distance
			mesh_instance.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		elif node_name.ends_with("_LOD1"):
			mesh_instance.visibility_range_begin = lod1_distance
			mesh_instance.visibility_range_end = lod2_distance
			mesh_instance.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		elif node_name.ends_with("_LOD2"):
			mesh_instance.visibility_range_begin = lod2_distance
			mesh_instance.visibility_range_end = max_draw_distance
			mesh_instance.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF

		for part_key in ["Slide", "Bolt", "Trigger", "Magazine", "Cylinder", "Hammer", "Lever", "Stock", "Charging_Handle", "Top_Cover", "Pump", "Barrel"]:
			if part_key in node_name and "_LOD1" not in node_name and "_LOD2" not in node_name:
				articulated_parts[part_key] = mesh_instance

	for child in node.get_children():
		_walk_tree(child)


func _apply_collider_toggle() -> void:
	_toggle_colliders_recursive(_get_model_root(), enable_collider)


func _toggle_colliders_recursive(node: Node, enabled: bool) -> void:
	var node_name: String = String(node.name).to_lower()

	if node is CollisionShape3D or node is CollisionPolygon3D:
		node.set("disabled", not enabled)
	elif node is StaticBody3D or node is PhysicsBody3D:
		if "-convcol" in node_name or "colonly" in node_name:
			node.collision_layer = 1 if enabled else 0
			node.collision_mask = 1 if enabled else 0

	for child in node.get_children():
		_toggle_colliders_recursive(child, enabled)


func strip_colliders() -> void:
	## Permanently removes imported collider nodes (useful for FPS viewmodels).
	var root: Node = _get_model_root()
	for child in root.get_children():
		if child == self:
			continue
		if _is_collider_node(child):
			child.queue_free()
		else:
			_strip_recursive(child)


func _strip_recursive(node: Node) -> void:
	for child in node.get_children():
		if _is_collider_node(child):
			child.queue_free()
		else:
			_strip_recursive(child)


func _is_collider_node(node: Node) -> bool:
	var node_name: String = String(node.name).to_lower()
	return "-convcol" in node_name or "colonly" in node_name or node is StaticBody3D or node is CollisionShape3D or node is CollisionPolygon3D


func get_socket(socket_name: String) -> Node3D:
	return sockets.get(String(socket_name), null)
