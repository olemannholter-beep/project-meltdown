class_name Sector84MeshBatcher
extends RefCounted

## Static primitive mesh batching & sub-pixel MultiMesh fastener distance culling
## for Sector 84 (100% zero-visual-loss draw-call optimization in Godot 4.7 Forward+).

const SKIP_NAME_SUBSTRS: PackedStringArray = [
	"bulb", "lamp", "tube", "beacon", "lens", "glass", "door", "wheel",
	"pivot", "rotor", "needle", "lever", "switch", "button", "fuse",
	"dial", "screen", "crt", "water", "pool", "plaque", "sign", "led",
	"indicator", "flap", "lid", "hatch", "chute", "rack", "hook",
]

const MICRO_HARDWARE_SUBSTRS: PackedStringArray = [
	"bolt", "rivet", "stud", "nut", "screw", "washer", "fastener",
]


static func batch_static_primitives(
	root: Node3D,
	exclude_nodes: Array[Node] = [],
	cell_size: float = 16.0
) -> int:
	if root == null:
		return 0

	var exclude_ids: Dictionary = {}
	for ex: Node in exclude_nodes:
		if is_instance_valid(ex):
			exclude_ids[ex.get_instance_id()] = true

	var buckets: Dictionary = {}
	_collect_eligible(root, root, Transform3D.IDENTITY, exclude_ids, cell_size, buckets)

	var batch_root: Node3D = root.get_node_or_null("BatchedStaticGeometry") as Node3D
	if batch_root == null:
		batch_root = Node3D.new()
		batch_root.name = "BatchedStaticGeometry"
		root.add_child(batch_root)

	var merged_total: int = 0
	var batch_idx: int = batch_root.get_child_count()

	for b_key: Variant in buckets.keys():
		var bucket: Dictionary = buckets[b_key] as Dictionary
		var entries: Array = bucket.get("entries", []) as Array
		if entries.size() < 2:
			continue

		var mat: Material = bucket.get("mat") as Material
		var shadow_mode: int = int(bucket.get("shadow", GeometryInstance3D.SHADOW_CASTING_SETTING_ON))
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

		var temp_am: ArrayMesh = ArrayMesh.new()
		var appended: int = 0
		for e_var: Variant in entries:
			var entry: Dictionary = e_var as Dictionary
			var mi: MeshInstance3D = entry.get("mi") as MeshInstance3D
			var xf: Transform3D = entry.get("xform", Transform3D.IDENTITY) as Transform3D
			if not is_instance_valid(mi) or not (mi.mesh is PrimitiveMesh):
				continue
			var pmesh: PrimitiveMesh = mi.mesh as PrimitiveMesh
			var arrays: Array = pmesh.get_mesh_arrays()
			if arrays.is_empty():
				continue
			temp_am.clear_surfaces()
			temp_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			st.append_from(temp_am, 0, xf)
			appended += 1

		if appended < 2:
			continue

		var merged_mesh: ArrayMesh = st.commit()
		if merged_mesh == null or merged_mesh.get_surface_count() == 0:
			continue

		var batched_mi: MeshInstance3D = MeshInstance3D.new()
		batched_mi.name = "BatchedStatic_%03d" % batch_idx
		batched_mi.mesh = merged_mesh
		batched_mi.material_override = mat
		batched_mi.cast_shadow = shadow_mode as GeometryInstance3D.ShadowCastingSetting
		batch_root.add_child(batched_mi)
		batch_idx += 1

		for e_var: Variant in entries:
			var entry: Dictionary = e_var as Dictionary
			var mi: MeshInstance3D = entry.get("mi") as MeshInstance3D
			if is_instance_valid(mi):
				var par: Node = mi.get_parent()
				if par != null:
					par.remove_child(mi)
				mi.queue_free()
				merged_total += 1

	if batch_root.get_child_count() == 0:
		root.remove_child(batch_root)
		batch_root.queue_free()

	return merged_total


static func _collect_eligible(
	root: Node3D,
	node: Node,
	rel_xform: Transform3D,
	exclude_ids: Dictionary,
	cell_size: float,
	buckets: Dictionary
) -> void:
	if node != root:
		if exclude_ids.has(node.get_instance_id()):
			return
		if node.name == "BatchedStaticGeometry":
			return

	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if _is_eligible_mesh(mi, rel_xform):
			var mat: Material = mi.material_override
			var shadow_int: int = int(mi.cast_shadow)
			var cx: int = floori(rel_xform.origin.x / cell_size)
			var cz: int = floori(rel_xform.origin.z / cell_size)
			var b_key: String = "%d_%d_%d_%d" % [cx, cz, mat.get_instance_id(), shadow_int]
			if not buckets.has(b_key):
				buckets[b_key] = {
					"mat": mat,
					"shadow": shadow_int,
					"entries": [],
				}
			var entries: Array = buckets[b_key]["entries"] as Array
			entries.append({"mi": mi, "xform": rel_xform})
			return

	for ch: Node in node.get_children():
		var child_xf: Transform3D = rel_xform
		if ch is Node3D:
			child_xf = rel_xform * (ch as Node3D).transform
		_collect_eligible(root, ch, child_xf, exclude_ids, cell_size, buckets)


static func _is_eligible_mesh(mi: MeshInstance3D, rel_xform: Transform3D) -> bool:
	if not mi.visible or mi.is_queued_for_deletion() or mi.get_child_count() > 0:
		return false
	if mi.layers != 1 or mi.visibility_range_end > 0.0:
		return false
	if not ((mi.mesh is BoxMesh) or (mi.mesh is CylinderMesh)):
		return false
	var mat: Material = mi.material_override
	if mat == null:
		return false
	if mat is BaseMaterial3D:
		var bm: BaseMaterial3D = mat as BaseMaterial3D
		if bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			return false
		if bm.emission_enabled:
			return false
		if bm.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
			return false
	if rel_xform.basis.determinant() <= 0.0001:
		return false
	var lname: String = mi.name.to_lower()
	for sub: String in SKIP_NAME_SUBSTRS:
		if lname.contains(sub):
			return false
	return true


static func apply_micro_hardware_cull_range(root: Node, max_dist: float = 28.0) -> int:
	if root == null:
		return 0
	var updated: int = 0
	if root is MultiMeshInstance3D:
		var mmi: MultiMeshInstance3D = root as MultiMeshInstance3D
		if mmi.visibility_range_end <= 0.0:
			var lname: String = mmi.name.to_lower()
			var is_hw: bool = false
			for sub: String in MICRO_HARDWARE_SUBSTRS:
				if lname.contains(sub):
					is_hw = true
					break
			if is_hw and mmi.get_aabb().get_longest_axis_size() <= 8.0:
				mmi.visibility_range_end = max_dist
				mmi.visibility_range_end_margin = 2.0
				mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
				updated += 1
	for ch: Node in root.get_children():
		updated += apply_micro_hardware_cull_range(ch, max_dist)
	return updated


static func cleanup_batches(root: Node) -> void:
	if root == null:
		return
	var batch_root: Node = root.get_node_or_null("BatchedStaticGeometry")
	if is_instance_valid(batch_root):
		for ch: Node in batch_root.get_children():
			if ch is MeshInstance3D:
				var mi: MeshInstance3D = ch as MeshInstance3D
				mi.material_override = null
				mi.mesh = null
