class_name ElenaLatticeBuilder
extends RefCounted

## Static builder & deterministic classifier for the RBMK-1000 Schema E ("Elena")
## upper biological shield (~2,040 cast-steel channel caps at 250mm grid pitch).

const CAP_PITCH: float = 0.25
const ELENA_GRID_R: float = 6.38
const REFLECTOR_INNER_R: float = 5.60
const PATH_CAP_GLB: String = "res://assets/models/reactor_hall/elena_shield_cap.glb"

const FLUX_SENSOR_COORDS: Array[Vector2i] = [
	Vector2i(4, 0), Vector2i(-4, 0), Vector2i(0, 4), Vector2i(0, -4),
	Vector2i(12, 4), Vector2i(12, -4), Vector2i(-12, 4), Vector2i(-12, -4),
	Vector2i(4, 12), Vector2i(-4, 12), Vector2i(4, -12), Vector2i(-4, -12),
]


static func get_hero_channel_specs() -> Array[Dictionary]:
	var specs: Array[Dictionary] = [
		{"id": "24-41", "gx": 9, "gz": 15, "initially_open": true},
		{"id": "22-41", "gx": 7, "gz": 15, "initially_open": false},
		{"id": "24-39", "gx": 9, "gz": 13, "initially_open": false},
		{"id": "20-37", "gx": 5, "gz": 11, "initially_open": false},
	]
	return specs


static func is_hero_channel(gx: int, gz: int) -> bool:
	var specs: Array[Dictionary] = get_hero_channel_specs()
	for spec: Dictionary in specs:
		if int(spec["gx"]) == gx and int(spec["gz"]) == gz:
			return true
	return false


static func _hash01(gx: int, gz: int, salt: int) -> float:
	var h: int = (gx * 73856093) ^ (gz * 19349663) ^ (salt * 83492791)
	h = (h ^ (h >> 13)) * 1274126177
	var u: int = (h ^ (h >> 16)) & 0x7FFFFFFF
	return float(u % 10000) / 10000.0


static func _is_flux_sensor(gx: int, gz: int) -> bool:
	var target: Vector2i = Vector2i(gx, gz)
	for coord: Vector2i in FLUX_SENSOR_COORDS:
		if coord == target:
			return true
	return false


static func classify_tile(gx: int, gz: int) -> Dictionary:
	var lx: float = float(gx) * CAP_PITCH
	var lz: float = float(gz) * CAP_PITCH
	var radius: float = sqrt(lx * lx + lz * lz)
	var wear: float = _hash01(gx, gz, 1)
	var phase: float = _hash01(gx, gz, 2)

	if radius > REFLECTOR_INNER_R:
		return {
			"category": 0.0,
			"wear": wear,
			"phase": phase,
			"chatter": 0.0,
			"kind": "reflector",
		}

	var chatter: float = 0.20 + _hash01(gx, gz, 3) * 0.75

	if _is_flux_sensor(gx, gz):
		return {
			"category": 1.0,
			"wear": wear,
			"phase": phase,
			"chatter": chatter,
			"kind": "flux_sensor",
		}

	if absi(gx) % 4 == 0 and absi(gz) % 4 == 0:
		var cell_sum: int = floori(float(gx) / 4.0) + floori(float(gz) / 4.0)
		if posmod(cell_sum, 2) == 0:
			return {
				"category": 0.4,
				"wear": wear,
				"phase": phase,
				"chatter": chatter,
				"kind": "az5_scram",
			}
		return {
			"category": 0.6,
			"wear": wear,
			"phase": phase,
			"chatter": chatter,
			"kind": "manual_rod",
		}

	if absi(gx) % 4 == 2 and absi(gz) % 4 == 2:
		return {
			"category": 0.8,
			"wear": wear,
			"phase": phase,
			"chatter": chatter,
			"kind": "auto_rod",
		}

	return {
		"category": 0.2,
		"wear": wear,
		"phase": phase,
		"chatter": chatter,
		"kind": "fuel_channel",
	}


static func _find_first_mesh_instance(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child: Node in node.get_children():
		var found: MeshInstance3D = _find_first_mesh_instance(child)
		if found != null:
			return found
	return null


static func load_cap_mesh() -> Mesh:
	var packed: PackedScene = ResourceLoader.load(PATH_CAP_GLB) as PackedScene
	if packed == null:
		return null
	var inst: Node = packed.instantiate()
	if inst == null:
		return null
	var mesh: Mesh = null
	var mi: MeshInstance3D = _find_first_mesh_instance(inst)
	if mi != null:
		mesh = mi.mesh
	inst.free()
	return mesh


static func build_static_multimesh(cap_mesh: Mesh, cap_material: Material) -> Dictionary:
	var max_idx: int = ceili(ELENA_GRID_R / CAP_PITCH)
	var positions: Array[Vector3] = []
	var customs: Array[Color] = []
	var stats: Dictionary = {
		"reflector": 0,
		"fuel_channel": 0,
		"az5_scram": 0,
		"manual_rod": 0,
		"auto_rod": 0,
		"flux_sensor": 0,
	}

	for gz: int in range(-max_idx, max_idx + 1):
		for gx: int in range(-max_idx, max_idx + 1):
			var lx: float = float(gx) * CAP_PITCH
			var lz: float = float(gz) * CAP_PITCH
			if sqrt(lx * lx + lz * lz) > ELENA_GRID_R:
				continue
			if is_hero_channel(gx, gz):
				continue

			var info: Dictionary = classify_tile(gx, gz)
			var kind: String = String(info["kind"])
			stats[kind] = int(stats.get(kind, 0)) + 1

			positions.append(Vector3(lx, 0.0, lz))
			customs.append(Color(
				float(info["category"]),
				float(info["wear"]),
				float(info["phase"]),
				float(info["chatter"])
			))

	var count: int = positions.size()
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = false
	mm.use_custom_data = true
	mm.mesh = cap_mesh
	mm.instance_count = count

	for i: int in range(count):
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, positions[i]))
		mm.set_instance_custom_data(i, customs[i])

	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = "RBMKChannelCapsMM"
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if cap_material != null:
		mmi.material_override = cap_material

	return {
		"mmi": mmi,
		"count": count,
		"stats": stats,
	}
