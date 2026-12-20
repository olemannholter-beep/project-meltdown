class_name FootstepSurfaceDetector
extends RefCounted

## Physical 3D floor surface & acoustic reverb zone detector for Sector 84.
## Combines PhysicsRayQueryParameters3D shape/collider inspection with Sector 84's
## real recessed drainage grates, Elena biological shield, cable ramps, and shader puddle zones.

enum SurfaceType {
	CONCRETE_DRY,
	CONCRETE_WET,
	METAL_GRATE,
	CAST_IRON_ELENA,
	METAL_PLATE,
	RUBBER_MAT,
	EXTERIOR_GRAVEL,
	EXTERIOR_SNOW,
}

const ELENA_WORLD_CENTER: Vector2 = Vector2(0.0, -54.50 + RBMKRefuelState.HALL_Z_SHIFT)
const ELENA_RADIUS_M: float = 7.45
const AIRLOCK_GRATE_WORLD_Z: float = -33.00 + RBMKRefuelState.HALL_Z_SHIFT

const RAY_MASK_ENVIRONMENT: int = 1
const RAY_UP_OFFSET: float = 0.25
const RAY_DOWN_OFFSET: float = -0.55

const DRAIN_GRATE_Z_CENTERS: Array[float] = [
	27.30,
	38.00,
	-32.20,
	-44.00,
	AIRLOCK_GRATE_WORLD_Z,
]

const DRIP_POOLS: Array[Array] = [
	[Vector2(1.85, 20.15), 2.0],
	[Vector2(6.15, 11.40), 1.8],
	[Vector2(4.95, -3.60), 1.6],
	[Vector2(10.18, 19.95), 1.5],
	[Vector2(1.35, 20.15), 2.8],
]


static func detect_surface(world: World3D, foot_world_pos: Vector3, exclude_rid: RID) -> SurfaceType:
	var shape_name: String = ""
	var collider_name: String = ""
	var shape_node: Node = null
	var collider_node: Node = null

	if world != null:
		var ray_from: Vector3 = foot_world_pos + Vector3(0.0, RAY_UP_OFFSET, 0.0)
		var ray_to: Vector3 = foot_world_pos + Vector3(0.0, RAY_DOWN_OFFSET, 0.0)
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			ray_from,
			ray_to,
			RAY_MASK_ENVIRONMENT
		)
		if exclude_rid.is_valid():
			query.exclude = [exclude_rid]
		var hit: Dictionary = world.direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			collider_node = hit.get("collider") as Node
			if collider_node != null:
				collider_name = collider_node.name
				if collider_node is CollisionObject3D:
					var col_obj: CollisionObject3D = collider_node as CollisionObject3D
					var shape_idx: int = int(hit.get("shape", 0))
					var owner_id: int = col_obj.shape_find_owner(shape_idx)
					if owner_id != -1:
						var owner_obj: Object = col_obj.shape_owner_get_owner(owner_id)
						if owner_obj is Node:
							shape_node = owner_obj as Node
							shape_name = shape_node.name

	# 1. Explicit metadata override on hit CollisionShape3D or collider
	if shape_node != null and shape_node.has_meta("footstep_surface"):
		return _parse_meta_surface(shape_node.get_meta("footstep_surface"))
	if collider_node != null and collider_node.has_meta("footstep_surface"):
		return _parse_meta_surface(collider_node.get_meta("footstep_surface"))

	# 2. CAST_IRON_ELENA: Elena biological shield lid & cap mosaic
	var xz: Vector2 = Vector2(foot_world_pos.x, foot_world_pos.z)
	if _contains_any(shape_name, ["ElenaLid"]) or (
		foot_world_pos.y < 0.25 and xz.distance_to(ELENA_WORLD_CENTER) <= ELENA_RADIUS_M
	):
		return SurfaceType.CAST_IRON_ELENA

	# 3. METAL_GRATE: elevated grates/stairs/bridges or recessed floor drainage trenches
	if _contains_any(shape_name, ["Stair", "Landing", "Catwalk", "PoolBridge", "Grate", "Trench", "Walkway"]) or (
		foot_world_pos.y < 0.25 and _is_on_floor_drain_grate(foot_world_pos.x, foot_world_pos.z)
	):
		return SurfaceType.METAL_GRATE

	# 4. METAL_PLATE: booth steel deck, elevator cab floor, steel/metal plates
	if _contains_any(shape_name, ["BoothFloor", "CabFloor", "Elevator", "Steel", "Metal"]):
		return SurfaceType.METAL_PLATE

	# 5. RUBBER_MAT: floor cable ramps, rubber mats, service dolly
	if _contains_any(shape_name, ["CableRamp", "Rubber", "Mat", "Dolly"]) or _contains_any(collider_name, ["CableRamp", "Rubber", "Dolly"]):
		return SurfaceType.RUBBER_MAT

	# 6. CONCRETE_WET: damp drain margins, turbine drip pools, wet side aisles & pool apron
	if foot_world_pos.y < 0.25 and _is_wet_concrete(foot_world_pos.x, foot_world_pos.z):
		return SurfaceType.CONCRETE_WET

	return SurfaceType.CONCRETE_DRY


static func surface_name(s: SurfaceType) -> String:
	match s:
		SurfaceType.CONCRETE_DRY:
			return "CONCRETE_DRY"
		SurfaceType.CONCRETE_WET:
			return "CONCRETE_WET"
		SurfaceType.METAL_GRATE:
			return "METAL_GRATE"
		SurfaceType.CAST_IRON_ELENA:
			return "CAST_IRON_ELENA"
		SurfaceType.METAL_PLATE:
			return "METAL_PLATE"
		SurfaceType.RUBBER_MAT:
			return "RUBBER_MAT"
		SurfaceType.EXTERIOR_GRAVEL:
			return "EXTERIOR_GRAVEL"
		SurfaceType.EXTERIOR_SNOW:
			return "EXTERIOR_SNOW"
	return "CONCRETE_DRY"


static func detect_acoustic_zone(world_pos: Vector3) -> StringName:
	if world_pos.x < -18.5:
		return &"Master"
	if world_pos.z < -47.0:
		return &"ReactorHallReverb"
	if world_pos.z >= -26.0 and world_pos.z <= 25.0:
		return &"TurbineHallReverb"
	return &"CorridorReverb"


static func _parse_meta_surface(val: Variant) -> SurfaceType:
	if val is int:
		var idx: int = int(val)
		if idx >= 0 and idx <= SurfaceType.EXTERIOR_SNOW:
			return idx as SurfaceType
	var s: String = str(val).strip_edges().to_upper()
	match s:
		"CONCRETE_DRY":
			return SurfaceType.CONCRETE_DRY
		"CONCRETE_WET":
			return SurfaceType.CONCRETE_WET
		"METAL_GRATE":
			return SurfaceType.METAL_GRATE
		"CAST_IRON_ELENA":
			return SurfaceType.CAST_IRON_ELENA
		"METAL_PLATE":
			return SurfaceType.METAL_PLATE
		"RUBBER_MAT":
			return SurfaceType.RUBBER_MAT
		"EXTERIOR_GRAVEL":
			return SurfaceType.EXTERIOR_GRAVEL
		"EXTERIOR_SNOW":
			return SurfaceType.EXTERIOR_SNOW
	return SurfaceType.CONCRETE_DRY


static func _contains_any(haystack: String, tokens: Array[String]) -> bool:
	if haystack.is_empty():
		return false
	for tok: String in tokens:
		if haystack.contains(tok):
			return true
	return false


static func _is_on_floor_drain_grate(x: float, z: float) -> bool:
	var ax: float = absf(x)
	# Turbine Hall side trenches
	if absf(ax - 5.80) <= 0.34 and z >= -24.5 and z <= 21.5:
		return true
	# Turbine Hall South cross-trench
	if ax <= 5.51 and z >= 22.12 and z <= 22.68:
		return true
	# Approach Hallway, North Connecting Hallway & Reactor Hall Airlock transverse grates
	if ax <= 2.15:
		for gz: float in DRAIN_GRATE_Z_CENTERS:
			if absf(z - gz) <= 0.32:
				return true
	return false


static func _is_wet_concrete(x: float, z: float) -> bool:
	var ax: float = absf(x)
	# Hallway & Airlock damp margins around drain grates (grates already matched above)
	if ax <= 2.25:
		for gz: float in DRAIN_GRATE_Z_CENTERS:
			if absf(z - gz) <= 1.35:
				return true

	# Turbine Hall (-26.0 <= z <= 23.0) & Reactor Hall (z <= -55.0 outside Elena disc)
	var in_turbine_hall: bool = z >= -26.0 and z <= 23.0
	var in_reactor_hall_wet_zone: bool = z <= -55.0 and Vector2(x, z).distance_to(ELENA_WORLD_CENTER) > ELENA_RADIUS_M
	if not in_turbine_hall and not in_reactor_hall_wet_zone:
		return false

	if in_turbine_hall:
		var xz: Vector2 = Vector2(x, z)
		for pool_spec: Array in DRIP_POOLS:
			var center: Vector2 = pool_spec[0] as Vector2
			var radius: float = float(pool_spec[1])
			if xz.distance_to(center) <= radius:
				return true
		# Wet side aisles matching deterministic puddle breakup
		if ax >= 4.2 and ax <= 6.6 and z >= -24.5 and z <= 21.5:
			if _side_aisle_puddle_noise(x, z) >= 0.54:
				return true

	# Spent Fuel Pool wet apron in Reactor Hall
	if x >= 6.8 and x <= 11.8 and z >= -78.5 and z <= -66.5:
		return true

	return false


static func _side_aisle_puddle_noise(x: float, z: float) -> float:
	var n1: float = sin(x * 0.85 + 1.3) * cos(z * 0.37 - 0.7)
	var n2: float = sin((x * 1.4 - z * 0.65) * 0.72 + 2.1) * cos((x * 0.55 + z * 1.15) * 0.54)
	return (n1 * 0.60 + n2 * 0.40) * 0.5 + 0.5
