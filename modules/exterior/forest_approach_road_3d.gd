@tool
class_name ForestApproachRoad3D
extends Node3D

## Sector 84 Winding Taiga Pine-Forest Approach Road (Future Drive Intro Corridor):
##   - ~650m smooth Curve3D winding dirt/gravel/mud road leading from X=-820 -> X=-200 (KPP-1 transition)
##   - Thick 5-tier Siberian pine forest & spruce undergrowth crowding deep bends, progressively clearing
##     as you approach the RBMK-1000 power plant and KPP-1 perimeter wall
##   - Dim atmospheric nocturnal lighting: 6 sparse sodium streetlamps (with 1 failing ballast flicker),
##     leaning timber telegraph poles + sagging wires, low forest mist banks, and weathered Soviet signage
##   - 100% Static GDScript typing, MultiMeshInstance3D batching, analytical Jolt proxies (trimesh=0),
##     and zero-leak _exit_tree() cleanup. No vehicle or driving logic yet.

const GRADE_Y: float = 4.40
const ROAD_JOIN_X: float = -200.0
const ROAD_JOIN_Z: float = -40.0

const AZS_CENTER: Vector3 = Vector3(-378.0, GRADE_Y, -10.0)
const WH_CENTER: Vector3 = Vector3(-685.0, GRADE_Y, -158.0)
const TURNAROUND_CENTER: Vector3 = Vector3(-1604.0, GRADE_Y, -112.0)
const SOUTH_POI_CENTER: Vector3 = Vector3(-840.0, GRADE_Y, 245.0)
const NORTH_POI_CENTER: Vector3 = Vector3(-1040.0, GRADE_Y, -365.0)
const EASTER_EGG_CENTER: Vector3 = Vector3(-1185.0, GRADE_Y, 340.0)
const TAIGA_CABIN_CENTER: Vector3 = Vector3(-1576.0, GRADE_Y, -198.0)

const WEST_EXT_WAYPOINTS: Array[Vector3] = [
	Vector3(-820.0, GRADE_Y, -62.0),
	Vector3(-960.0, GRADE_Y, -98.0),
	Vector3(-1130.0, GRADE_Y, -132.0),
	Vector3(-1320.0, GRADE_Y, -124.0),
	Vector3(-1485.0, GRADE_Y, -114.0),
	Vector3(-1631.5, GRADE_Y, -112.0),
]

const AZS_SPUR_WAYPOINTS: Array[Vector3] = [
	Vector3(-320.0, GRADE_Y, -58.0),
	Vector3(-348.0, GRADE_Y, -16.0),
	Vector3(-378.0, GRADE_Y, -10.0),
	Vector3(-408.0, GRADE_Y, -22.0),
	Vector3(-422.0, GRADE_Y, -80.0),
]

const WH_SPUR_WAYPOINTS: Array[Vector3] = [
	Vector3(-538.0, GRADE_Y, -42.0),
	Vector3(-595.0, GRADE_Y, -82.0),
	Vector3(-652.0, GRADE_Y, -114.0),
	Vector3(-685.0, GRADE_Y, -135.2),
]

const SOUTH_POI_WAYPOINTS: Array[Vector3] = [
	Vector3(-404.0, GRADE_Y, -24.0),
	Vector3(-510.0, GRADE_Y, 115.0),
	Vector3(-680.0, GRADE_Y, 220.0),
	Vector3(-840.0, GRADE_Y, 245.0),
	Vector3(-1050.0, GRADE_Y, 185.0),
	Vector3(-1210.0, GRADE_Y, 45.0),
	Vector3(-1320.0, GRADE_Y, -124.0),
]

const NORTH_POI_WAYPOINTS: Array[Vector3] = [
	Vector3(-664.0, GRADE_Y, -124.0),
	Vector3(-738.0, GRADE_Y, -152.0),
	Vector3(-805.0, GRADE_Y, -238.0),
	Vector3(-915.0, GRADE_Y, -320.0),
	Vector3(-1040.0, GRADE_Y, -365.0),
	Vector3(-1215.0, GRADE_Y, -290.0),
	Vector3(-1340.0, GRADE_Y, -195.0),
	Vector3(-1420.0, GRADE_Y, -118.0),
]

const PATH_ROAD_SHADER: String = "res://modules/exterior/shaders/forest_gravel_road.gdshader"
const PATH_SNOW_TERRAIN_SHADER: String = "res://modules/exterior/shaders/siberian_winter_snow.gdshader"
const PATH_BEAM_CONE_SHADER: String = "res://modules/exterior/shaders/searchlight_beam_cone.gdshader"
const PATH_WIRE_WIND_SHADER: String = "res://modules/exterior/shaders/taiga_telegraph_wire_wind.gdshader"
const PATH_STEAM_SHADER: String = "res://shared/shaders/steam_plume_soft.gdshader"
const PATH_NOISE_TEX: String = "res://shared/materials/wet_floor_puddle_noise_512.png"

const PATH_GRAVEL_DIFF: String = "res://assets/materials/polyhaven/gravel_road/gravel_road_diff_2k.png"
const PATH_GRAVEL_NOR: String = "res://assets/materials/polyhaven/gravel_road/gravel_road_nor_gl_2k.png"
const PATH_GRAVEL_ARM: String = "res://assets/materials/polyhaven/gravel_road/gravel_road_arm_2k.png"

const PATH_SNOW2_DIFF: String = "res://assets/materials/polyhaven/snow_02/snow_02_diff_2k.png"
const PATH_SNOW2_NOR: String = "res://assets/materials/polyhaven/snow_02/snow_02_nor_gl_2k.png"
const PATH_SNOW2_ARM: String = "res://assets/materials/polyhaven/snow_02/snow_02_arm_2k.png"

const PATH_SNOW3_DIFF: String = "res://assets/materials/polyhaven/snow_03/snow_03_diff_2k.png"
const PATH_SNOW3_NOR: String = "res://assets/materials/polyhaven/snow_03/snow_03_nor_gl_2k.png"
const PATH_SNOW3_ARM: String = "res://assets/materials/polyhaven/snow_03/snow_03_arm_2k.png"

const PATH_BARK_DIFF: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_diff_2k.png"
const PATH_BARK_NOR: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_nor_gl_2k.png"
const PATH_BARK_ARM: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_arm_2k.png"

const PATH_PLANKS_DIFF: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_diff_2k.png"
const PATH_PLANKS_NOR: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_nor_gl_2k.png"
const PATH_PLANKS_ARM: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_arm_2k.png"

const PATH_RUST_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_diff_2k.png"
const PATH_RUST_NOR: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_nor_gl_2k.png"
const PATH_RUST_ARM: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_arm_2k.png"

const PATH_BUS_SHELTER_GLB: String = "res://assets/models/exterior/soviet_forestry_bus_shelter.glb"
const PATH_SNOW_STAKE_GLB: String = "res://assets/models/exterior/soviet_snow_guide_stake.glb"
const PATH_SNOW_FENCE_GLB: String = "res://assets/models/exterior/soviet_snow_fence_panel.glb"
const PATH_TELEGRAPH_POLE_GLB: String = "res://assets/models/exterior/soviet_telegraph_pole_cad.glb"
const PATH_LAMP_ARM_GLB: String = "res://assets/models/exterior/soviet_sodium_lamp_arm_cad.glb"
const PATH_HANGING_ARM_RIGID_GLB: String = "res://assets/models/exterior/taiga_hanging_lamp_arm_rigid.glb"
const PATH_HANGING_SHADE_PEND_GLB: String = "res://assets/models/exterior/taiga_hanging_lamp_shade_pendulum.glb"

const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const ROAD_GRID_CELL_M: float = 50.0
const TRUNK_GRID_CELL_M: float = 4.0

const ROAD_WAYPOINTS: Array[Vector3] = [
	Vector3(-820.0, GRADE_Y, -62.0),  # P0: Start of drive deep inside enclosing dark pines
	Vector3(-720.0, GRADE_Y, -34.0),  # P1: First sweeping bend northwards
	Vector3(-620.0, GRADE_Y, -14.0),  # P2: Northern pine tunnel crown
	Vector3(-515.0, GRADE_Y, -52.0),  # P3: Deep S-curve & forestry shelter
	Vector3(-415.0, GRADE_Y, -84.0),  # P4: Southern curve where VT-2 stack hints above pines
	Vector3(-325.0, GRADE_Y, -62.0),  # P5: Thinning treeline opening toward cooling towers
	Vector3(-255.0, GRADE_Y, -42.0),  # P6: Clearing reveal before KPP-1
	Vector3(-200.0, GRADE_Y, -40.0),  # P7: Straight flush handoff to KPP-1 paved asphalt apron
]

var _shared_mats: Dictionary = {}
var _curve: Curve3D = null
var _samples: Array[Dictionary] = []
var _west_ext_samples: Array[Dictionary] = []
var _azs_spur_samples: Array[Dictionary] = []
var _wh_spur_samples: Array[Dictionary] = []
var _south_poi_samples: Array[Dictionary] = []
var _north_poi_samples: Array[Dictionary] = []
var _total_length: float = 0.0

var _static_body: StaticBody3D = null
var _proxy_count: int = 0
var _facility_lights: Array[Dictionary] = []
var _failing_light: SpotLight3D = null
var _failing_base_energy: float = 11.5
var _failing_cone_mesh: MeshInstance3D = null
var _failing_cone_mat: ShaderMaterial = null
var _failing_bulb_mat: StandardMaterial3D = null
var _steady_cone_mat: ShaderMaterial = null
var _steady_cone_meshes: Array[MeshInstance3D] = []
var _anim_time: float = 0.0

var _mat_road: ShaderMaterial = null
var _mat_road_pad: ShaderMaterial = null
var _mat_snow_terrain: ShaderMaterial = null
var _mat_pole_wood: StandardMaterial3D = null
var _mat_fence_wood: StandardMaterial3D = null
var _mat_crossarm_wood: StandardMaterial3D = null
var _mat_cad_rust: StandardMaterial3D = null
var _mat_porcelain_aged: StandardMaterial3D = null
var _mat_stake_white: StandardMaterial3D = null
var _mat_stake_red: StandardMaterial3D = null
var _mat_stake_refl_red: StandardMaterial3D = null
var _mat_stake_refl_white: StandardMaterial3D = null
var _mat_bench_wood: StandardMaterial3D = null
var _mat_shelter_snow: StandardMaterial3D = null
var _mat_wire: StandardMaterial3D = null
var _mat_wire_wind: ShaderMaterial = null
var _fog_volumes: Array[FogVolume] = []
var _fog_volume_base_pos: Array[Vector3] = []
var _fog_volume_mat: FogMaterial = null
var _fog_volume_noise_3d: ImageTexture3D = null
var _shelter_xz: Vector2 = Vector2(-515.0, -52.0)

var _road_grid: Dictionary = {}
var _all_road_pts_xz: PackedVector2Array = PackedVector2Array()
var _pole_positions_xz: Array[Vector2] = []
var _fence_positions_xz: Array[Vector2] = []
var _telegraph_wire_midpoints: Array[Vector3] = []
var _lamp_pendulums: Array[Dictionary] = []
var _roadside_trunk_records: Array[Dictionary] = []
var _deep_forest_trunk_records: Array[Dictionary] = []
var _roadside_crown_positions: Array[Vector3] = []
var _roadside_brush_records: Array[Dictionary] = []
var _qa_birch_pine_focus: Dictionary = {}
var _immersion_rig: TaigaImmersionRig3D = null
var _road_signs: SovietRoadSigns3D = null
var _road_sign_positions_xz: Array[Vector2] = []
var _stag_herd: SiberianTaigaStagHerd3D = null
var _all_tree_trunks_xz: Array[Vector2] = []
var _flora_catalog: TaigaFloraV1Catalog = null
var _flora_stats: Dictionary = {}
var _flora_collider_count: int = 0

var _owned_materials: Array[Material] = []
var _owned_shaders: Array[ShaderMaterial] = []
var _owned_textures: Array[Texture2D] = []
var _eng_font: Font = null
var _cyr_font: SystemFont = null


func setup_and_build(shared_mats: Dictionary) -> void:
	_shared_mats = shared_mats.duplicate()
	_rebuild_road()


func _exit_tree() -> void:
	_cleanup_resources()


func _cleanup_resources() -> void:
	for fv: FogVolume in _fog_volumes:
		if is_instance_valid(fv):
			fv.material = null
	_fog_volumes.clear()
	_fog_volume_base_pos.clear()
	if _fog_volume_mat != null:
		_fog_volume_mat.density_texture = null
	_fog_volume_mat = null
	_fog_volume_noise_3d = null
	_telegraph_wire_midpoints.clear()
	_lamp_pendulums.clear()
	_roadside_trunk_records.clear()
	_deep_forest_trunk_records.clear()
	_roadside_crown_positions.clear()
	_roadside_brush_records.clear()
	_qa_birch_pine_focus.clear()
	_immersion_rig = null
	_mat_wire_wind = null

	if _mat_road != null:
		_mat_road.set_shader_parameter("albedo_tex", null)
		_mat_road.set_shader_parameter("normal_tex", null)
		_mat_road.set_shader_parameter("arm_tex", null)
		_mat_road.set_shader_parameter("noise_tex", null)
	_mat_road = null
	_mat_road_pad = null

	if _flora_catalog != null:
		_flora_catalog.dispose()
		_flora_catalog = null
	_flora_stats.clear()
	_flora_collider_count = 0
	_road_grid.clear()
	_all_road_pts_xz = PackedVector2Array()
	_pole_positions_xz.clear()
	_fence_positions_xz.clear()

	for sm: ShaderMaterial in _owned_shaders:
		if sm != null:
			sm.set_shader_parameter("albedo_tex", null)
			sm.set_shader_parameter("normal_tex", null)
			sm.set_shader_parameter("arm_tex", null)
			sm.set_shader_parameter("snow_albedo_tex", null)
			sm.set_shader_parameter("snow_normal_tex", null)
			sm.set_shader_parameter("snow_arm_tex", null)
			sm.set_shader_parameter("dirty_albedo_tex", null)
			sm.set_shader_parameter("dirty_normal_tex", null)
			sm.set_shader_parameter("dirty_arm_tex", null)
			sm.set_shader_parameter("noise_tex", null)
			sm.set_shader_parameter("billow_tex", null)
	_owned_shaders.clear()
	for om: Material in _owned_materials:
		if om is StandardMaterial3D:
			var sm_std: StandardMaterial3D = om as StandardMaterial3D
			sm_std.albedo_texture = null
			sm_std.normal_texture = null
			sm_std.ao_texture = null
			sm_std.roughness_texture = null
			sm_std.emission_texture = null
	_owned_materials.clear()
	_owned_textures.clear()
	_facility_lights.clear()
	_steady_cone_meshes.clear()
	_failing_light = null
	_failing_cone_mesh = null
	_failing_cone_mat = null
	_failing_bulb_mat = null
	_steady_cone_mat = null
	_mat_snow_terrain = null
	_mat_bench_wood = null
	_mat_shelter_snow = null
	_mat_pole_wood = null
	_mat_fence_wood = null
	_mat_crossarm_wood = null
	_mat_cad_rust = null
	_mat_porcelain_aged = null
	_mat_stake_white = null
	_mat_stake_red = null
	_mat_stake_refl_red = null
	_mat_stake_refl_white = null
	_mat_wire = null
	_static_body = null
	_curve = null
	_samples.clear()
	_west_ext_samples.clear()
	_azs_spur_samples.clear()
	_wh_spur_samples.clear()
	_south_poi_samples.clear()
	_north_poi_samples.clear()
	_road_signs = null
	_road_sign_positions_xz.clear()
	_stag_herd = null
	_all_tree_trunks_xz.clear()
	_eng_font = null
	_cyr_font = null


func get_road_curve() -> Curve3D:
	return _curve


func get_total_length() -> float:
	return _total_length


func get_start_transform() -> Transform3D:
	if _samples.is_empty():
		return Transform3D(Basis.IDENTITY, Vector3(-816.0, GRADE_Y, -62.0))
	var s0: Dictionary = _samples[0]
	var p: Vector3 = s0["pos"] as Vector3
	var f: Vector3 = (s0["fwd"] as Vector3).normalized()
	var r: Vector3 = Vector3.UP.cross(-f).normalized()
	var b: Basis = Basis(r, Vector3.UP, -f)
	return Transform3D(b, p + Vector3(0.0, 0.05, 0.0))


func get_distance_to_road(pos_xz: Vector2) -> float:
	if _all_road_pts_xz.is_empty():
		return 999.0
	var px: float = pos_xz.x
	var pz: float = pos_xz.y
	var cx: int = int(floor(px / ROAD_GRID_CELL_M))
	var cz: int = int(floor(pz / ROAD_GRID_CELL_M))
	var min_d2: float = 1.0e12
	var found_any: bool = false
	for dx_c: int in range(-1, 2):
		for dz_c: int in range(-1, 2):
			var key: Vector2i = Vector2i(cx + dx_c, cz + dz_c)
			if not _road_grid.has(key):
				continue
			var segs: PackedFloat32Array = _road_grid[key] as PackedFloat32Array
			found_any = true
			var n: int = segs.size()
			var i: int = 0
			while i < n:
				var ax: float = segs[i]
				var az: float = segs[i + 1]
				var abx: float = segs[i + 2]
				var abz: float = segs[i + 3]
				var inv_ab2: float = segs[i + 4]
				var t: float = clampf(((px - ax) * abx + (pz - az) * abz) * inv_ab2, 0.0, 1.0)
				var dx: float = px - (ax + abx * t)
				var dz: float = pz - (az + abz * t)
				var d2: float = dx * dx + dz * dz
				if d2 < min_d2:
					min_d2 = d2
				i += 5
	if found_any:
		return sqrt(min_d2)
	# Outside 50m of all road grid cells: coarse stride scan for exact fallback distance
	for i2: int in range(0, _all_road_pts_xz.size(), 4):
		var p2: Vector2 = _all_road_pts_xz[i2]
		var dx2: float = px - p2.x
		var dz2: float = pz - p2.y
		var d22: float = dx2 * dx2 + dz2 * dz2
		if d22 < min_d2:
			min_d2 = d22
	return sqrt(min_d2)


func _get_distance_to_road_fast(pos_xz: Vector2) -> float:
	## Exact continuous point-to-segment distance whenever < 50m from any road; O(1) 99.0 fallback outside.
	if _all_road_pts_xz.is_empty():
		return 999.0
	var px: float = pos_xz.x
	var pz: float = pos_xz.y
	var cx: int = int(floor(px / ROAD_GRID_CELL_M))
	var cz: int = int(floor(pz / ROAD_GRID_CELL_M))
	var min_d2: float = 1.0e12
	var found_any: bool = false
	for dx_c: int in range(-1, 2):
		for dz_c: int in range(-1, 2):
			var key: Vector2i = Vector2i(cx + dx_c, cz + dz_c)
			if not _road_grid.has(key):
				continue
			var segs: PackedFloat32Array = _road_grid[key] as PackedFloat32Array
			found_any = true
			var n: int = segs.size()
			var i: int = 0
			while i < n:
				var ax: float = segs[i]
				var az: float = segs[i + 1]
				var abx: float = segs[i + 2]
				var abz: float = segs[i + 3]
				var inv_ab2: float = segs[i + 4]
				var t: float = clampf(((px - ax) * abx + (pz - az) * abz) * inv_ab2, 0.0, 1.0)
				var dx: float = px - (ax + abx * t)
				var dz: float = pz - (az + abz * t)
				var d2: float = dx * dx + dz * dz
				if d2 < min_d2:
					min_d2 = d2
				i += 5
	return sqrt(min_d2) if found_any else 99.0


func get_flora_catalog() -> TaigaFloraV1Catalog:
	return _flora_catalog


func get_flora_stats() -> Dictionary:
	return _flora_stats.duplicate()


func get_flora_collider_count() -> int:
	return _flora_collider_count


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_collision_proxy_count() -> int:
	var n: int = _proxy_count
	if is_instance_valid(_immersion_rig):
		n += _immersion_rig.get_collision_proxy_count()
	if is_instance_valid(_road_signs):
		n += _road_signs.get_collision_proxy_count()
	if is_instance_valid(_stag_herd):
		n += _stag_herd.get_collision_proxy_count()
	return n


func sample_main_road_frame(dist: float) -> Dictionary:
	return _sample_curve_frame(dist)


func get_pole_positions_xz() -> Array[Vector2]:
	return _pole_positions_xz


func get_road_signs() -> SovietRoadSigns3D:
	return _road_signs


func get_stag_herd() -> SiberianTaigaStagHerd3D:
	return _stag_herd


func get_distance_to_drivable_xz(pos_xz: Vector2) -> float:
	return minf(_get_distance_to_road_fast(pos_xz), _distance_to_nearest_drivable_or_apron(pos_xz))


func sample_road_frame(road_id: String, dist_m: float) -> Dictionary:
	if road_id == "main":
		return _sample_curve_frame(dist_m)
	var arr: Array[Dictionary] = []
	match road_id:
		"west_ext":
			arr = _west_ext_samples
		"azs_spur":
			arr = _azs_spur_samples
		"wh_spur":
			arr = _wh_spur_samples
		"south_poi":
			arr = _south_poi_samples
		"north_poi":
			arr = _north_poi_samples
	if arr.is_empty():
		return _sample_curve_frame(dist_m)
	var max_d: float = float(arr[arr.size() - 1]["dist"])
	var cd: float = clampf(dist_m, 0.0, max_d)
	for i: int in range(arr.size() - 1):
		var d0: float = float(arr[i]["dist"])
		var d1: float = float(arr[i + 1]["dist"])
		if cd <= d1 or i == arr.size() - 2:
			var t: float = clampf((cd - d0) / maxf(d1 - d0, 0.001), 0.0, 1.0)
			var pos: Vector3 = (arr[i]["pos"] as Vector3).lerp(arr[i + 1]["pos"] as Vector3, t)
			var fwd: Vector3 = (arr[i]["fwd"] as Vector3).lerp(arr[i + 1]["fwd"] as Vector3, t).normalized()
			var right: Vector3 = fwd.cross(Vector3.UP).normalized()
			return {"pos": pos, "fwd": fwd, "right": right, "dist": cd}
	return arr[arr.size() - 1]


func get_immersion_rig() -> TaigaImmersionRig3D:
	return _immersion_rig


func get_deep_forest_trunk_records() -> Array[Dictionary]:
	return _deep_forest_trunk_records


func get_qa_birch_pine_focus() -> Dictionary:
	return _qa_birch_pine_focus.duplicate()


func get_telegraph_wire_midpoints() -> Array[Vector3]:
	return _telegraph_wire_midpoints


func get_lamp_flicker_states() -> Array[Dictionary]:
	return _lamp_pendulums


func update_runtime(
	facility_mw: float,
	_is_redline: bool,
	delta: float,
	wind_dir: Vector2 = Vector2(-0.93, 0.37),
	gust_strength: float = 1.0,
	gust_swell: float = 0.5
) -> void:
	_anim_time += delta
	var mw_scale: float = 1.0
	if facility_mw <= 0.5:
		mw_scale = 0.03
	elif facility_mw < 25.0:
		var brown: float = 1.0 - (facility_mw / 25.0)
		var bwave: float = 0.5 + 0.5 * sin(_anim_time * 24.0)
		mw_scale = lerpf(1.0, 0.28 + 0.72 * bwave, brown)

	var flicker: float = 0.78
	if not GameState.qa_smoke_mode:
		var w1: float = 0.5 + 0.5 * sin(_anim_time * 2.9 + sin(_anim_time * 8.1) * 0.7)
		var sag: float = 0.25 if sin(_anim_time * 2.1 + cos(_anim_time * 5.3)) > 0.88 else 1.0
		flicker = clampf(lerpf(0.55, 1.0, w1) * sag, 0.18, 1.0)

	# Update overhead swaying telegraph wires shader in sync with unified Taiga gusts
	if _mat_wire_wind != null:
		_mat_wire_wind.set_shader_parameter("wind_dir", wind_dir.normalized())
		_mat_wire_wind.set_shader_parameter("wind_gust_strength", gust_strength)

	# Subtle pendulum swing on hanging wooden-pole streetlamp shades/light pools + gust/facility_mw ballast flicker
	var mw_dip_stress: float = clampf((36.0 - facility_mw) / 28.0, 0.0, 1.0)
	var gust_stress: float = clampf((gust_swell - 0.65) / 0.35, 0.0, 1.0)
	for lp: Dictionary in _lamp_pendulums:
		var piv: Node3D = lp.get("pivot") as Node3D
		var sl: SpotLight3D = lp.get("light") as SpotLight3D
		var cone_m: MeshInstance3D = lp.get("cone") as MeshInstance3D
		var cone_mat: ShaderMaterial = lp.get("cone_mat") as ShaderMaterial
		var bulb_mat: StandardMaterial3D = lp.get("bulb_mat") as StandardMaterial3D
		var phase: float = float(lp.get("phase", 0.0))
		var is_fail: bool = bool(lp.get("is_fail", false))
		var is_aging: bool = bool(lp.get("is_aging", false))
		var base_e: float = float(lp.get("base", 16.5))

		# Wind pendulum sway (subtle 1.6..4.0 deg swing of lantern shade, SpotLight pool & beam cone together!)
		if is_instance_valid(piv):
			var sw_rad: float = deg_to_rad((1.4 + 2.5 * clampf(gust_strength, 0.4, 1.6)) * (0.65 * sin(_anim_time * 1.85 + phase) + 0.35 * sin(_anim_time * 3.15 + phase * 1.4)))
			var sw_z: float = deg_to_rad((0.8 + 1.5 * clampf(gust_strength, 0.4, 1.6)) * cos(_anim_time * 1.42 + phase * 0.7))
			piv.rotation = Vector3(sw_rad, 0.0, sw_z)

		var lamp_flicker: float = 1.0
		if is_fail:
			lamp_flicker = flicker
		elif is_aging:
			var stress: float = maxf(mw_dip_stress, gust_stress * 0.85)
			if stress > 0.05:
				var pulse_s: float = sin(_anim_time * 17.0 + phase * 3.1) * cos(_anim_time * 6.7 - phase)
				var dip_hit: float = 0.52 if pulse_s > 0.72 else (0.82 if pulse_s > 0.42 else 1.0)
				lamp_flicker = lerpf(1.0, dip_hit, stress)
		var eff_mult: float = mw_scale * lamp_flicker
		lp["flicker_sag"] = clampf(1.0 - lamp_flicker, 0.0, 1.0)
		if is_instance_valid(sl):
			sl.light_energy = base_e * eff_mult
		if cone_mat != null:
			cone_mat.set_shader_parameter("beam_intensity", 0.044 * eff_mult)
		if is_instance_valid(cone_m):
			cone_m.visible = eff_mult > 0.10
		if bulb_mat != null:
			bulb_mat.emission_energy_multiplier = 2.1 * eff_mult

	# Non-pendulum outer highway / POI steady cones still scale cleanly with facility_mw
	if _steady_cone_mat != null:
		_steady_cone_mat.set_shader_parameter("beam_intensity", 0.042 * mw_scale)
	for cm: MeshInstance3D in _steady_cone_meshes:
		if is_instance_valid(cm):
			cm.visible = mw_scale > 0.10

	# Gentle drift of localized cold mist pockets in road hollows
	for fi: int in range(mini(_fog_volumes.size(), _fog_volume_base_pos.size())):
		var fv: FogVolume = _fog_volumes[fi]
		if is_instance_valid(fv):
			var bp: Vector3 = _fog_volume_base_pos[fi]
			var drift: float = sin(_anim_time * 0.18 + float(fi) * 1.15) * 2.4
			fv.position = Vector3(bp.x + wind_dir.x * drift, bp.y, bp.z + wind_dir.y * drift)


func _rebuild_road() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_cleanup_resources()
	_proxy_count = 0

	_init_materials()

	_static_body = StaticBody3D.new()
	_static_body.name = "ForestApproachProxies"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	_build_road_curve()
	_build_sculpted_gravel_ribbon()
	_build_sculpted_snow_terrain()
	_build_plowed_snowbank_berms()
	_build_telegraph_poles_and_lamps()
	_build_road_signs()
	_build_soviet_roadside_cad_props()
	_build_progressively_clearing_pine_forest()
	_build_roadside_landmarks()
	_build_forest_mist_banks()
	_immersion_rig = TaigaImmersionRig3D.new()
	_immersion_rig.name = "TaigaImmersionRig3D"
	add_child(_immersion_rig)
	_immersion_rig.setup_and_build(self, _shared_mats, _roadside_trunk_records, _roadside_crown_positions, _roadside_brush_records)
	_build_taiga_stag_herd()


func _init_materials() -> void:
	var noise_tex: Texture2D = load(PATH_NOISE_TEX) as Texture2D if ResourceLoader.exists(PATH_NOISE_TEX) else null
	if noise_tex != null:
		_owned_textures.append(noise_tex)

	_mat_road = ShaderMaterial.new()
	if ResourceLoader.exists(PATH_ROAD_SHADER):
		_mat_road.shader = load(PATH_ROAD_SHADER) as Shader
	if ResourceLoader.exists(PATH_GRAVEL_DIFF):
		var td: Texture2D = load(PATH_GRAVEL_DIFF) as Texture2D
		_mat_road.set_shader_parameter("albedo_tex", td)
		_owned_textures.append(td)
	if ResourceLoader.exists(PATH_GRAVEL_NOR):
		var tn: Texture2D = load(PATH_GRAVEL_NOR) as Texture2D
		_mat_road.set_shader_parameter("normal_tex", tn)
		_owned_textures.append(tn)
	if ResourceLoader.exists(PATH_GRAVEL_ARM):
		var ta: Texture2D = load(PATH_GRAVEL_ARM) as Texture2D
		_mat_road.set_shader_parameter("arm_tex", ta)
		_owned_textures.append(ta)
	if noise_tex != null:
		_mat_road.set_shader_parameter("noise_tex", noise_tex)

	var sn2_d: Texture2D = load(PATH_SNOW2_DIFF) as Texture2D if ResourceLoader.exists(PATH_SNOW2_DIFF) else null
	var sn2_n: Texture2D = load(PATH_SNOW2_NOR) as Texture2D if ResourceLoader.exists(PATH_SNOW2_NOR) else null
	var sn2_a: Texture2D = load(PATH_SNOW2_ARM) as Texture2D if ResourceLoader.exists(PATH_SNOW2_ARM) else null
	for sn_t: Texture2D in [sn2_d, sn2_n, sn2_a]:
		if sn_t != null:
			_owned_textures.append(sn_t)
	if sn2_d != null:
		_mat_road.set_shader_parameter("snow_albedo_tex", sn2_d)
	if sn2_n != null:
		_mat_road.set_shader_parameter("snow_normal_tex", sn2_n)
	if sn2_a != null:
		_mat_road.set_shader_parameter("snow_arm_tex", sn2_a)

	_mat_road.set_shader_parameter("tile_size_m", 4.4)
	_mat_road.set_shader_parameter("gravel_tint", Color(0.34, 0.32, 0.30, 1.0))
	_mat_road.set_shader_parameter("mud_rut_tint", Color(0.185, 0.182, 0.178, 1.0))
	_mat_road.set_shader_parameter("snow_tint", Color(0.78, 0.84, 0.92, 1.0))
	_mat_road.set_shader_parameter("normal_strength", 1.10)
	_mat_road.set_shader_parameter("puddle_wetness", 0.72)
	_mat_road.set_shader_parameter("pad_mode", 0.0)
	_owned_shaders.append(_mat_road)
	_owned_materials.append(_mat_road)

	_mat_road_pad = _mat_road.duplicate() as ShaderMaterial
	_mat_road_pad.set_shader_parameter("pad_mode", 1.0)
	_mat_road_pad.set_shader_parameter("puddle_wetness", 0.45)
	_owned_shaders.append(_mat_road_pad)
	_owned_materials.append(_mat_road_pad)

	_mat_snow_terrain = ShaderMaterial.new()
	if ResourceLoader.exists(PATH_SNOW_TERRAIN_SHADER):
		_mat_snow_terrain.shader = load(PATH_SNOW_TERRAIN_SHADER) as Shader
	if sn2_d != null:
		_mat_snow_terrain.set_shader_parameter("albedo_tex", sn2_d)
	if sn2_n != null:
		_mat_snow_terrain.set_shader_parameter("normal_tex", sn2_n)
	if sn2_a != null:
		_mat_snow_terrain.set_shader_parameter("arm_tex", sn2_a)
	var sn3_d: Texture2D = load(PATH_SNOW3_DIFF) as Texture2D if ResourceLoader.exists(PATH_SNOW3_DIFF) else null
	var sn3_n: Texture2D = load(PATH_SNOW3_NOR) as Texture2D if ResourceLoader.exists(PATH_SNOW3_NOR) else null
	var sn3_a: Texture2D = load(PATH_SNOW3_ARM) as Texture2D if ResourceLoader.exists(PATH_SNOW3_ARM) else null
	for sn3_t: Texture2D in [sn3_d, sn3_n, sn3_a]:
		if sn3_t != null:
			_owned_textures.append(sn3_t)
	if sn3_d != null:
		_mat_snow_terrain.set_shader_parameter("dirty_albedo_tex", sn3_d)
	if sn3_n != null:
		_mat_snow_terrain.set_shader_parameter("dirty_normal_tex", sn3_n)
	if sn3_a != null:
		_mat_snow_terrain.set_shader_parameter("dirty_arm_tex", sn3_a)
	if noise_tex != null:
		_mat_snow_terrain.set_shader_parameter("noise_tex", noise_tex)
	_mat_snow_terrain.set_shader_parameter("tile_macro_m", 15.5)
	_mat_snow_terrain.set_shader_parameter("tile_micro_m", 3.4)
	_mat_snow_terrain.set_shader_parameter("crest_tint", Color(0.82, 0.88, 0.95, 1.0))
	_mat_snow_terrain.set_shader_parameter("hollow_tint", Color(0.50, 0.60, 0.72, 1.0))
	_mat_snow_terrain.set_shader_parameter("needle_humus_tint", Color(0.20, 0.22, 0.19, 1.0))
	_mat_snow_terrain.set_shader_parameter("normal_strength", 1.28)
	_mat_snow_terrain.set_shader_parameter("sparkle_strength", 0.34)
	_owned_shaders.append(_mat_snow_terrain)
	_owned_materials.append(_mat_snow_terrain)

	_mat_pole_wood = _make_pbr_std("ForestTelegraphPoleWood", PATH_BARK_DIFF, PATH_BARK_NOR, PATH_BARK_ARM, Color("#453528"), Vector3(1.1, 1.1, 1.1), 0.0, 0.92, 1.05)
	_mat_fence_wood = _make_pbr_std("SovietSnowFencePlanks", PATH_PLANKS_DIFF, PATH_PLANKS_NOR, PATH_PLANKS_ARM, Color("#7c6854"), Vector3(0.85, 0.85, 0.85), 0.0, 0.88, 1.12)
	_mat_crossarm_wood = _make_pbr_std("TelegraphCrossarmWood", PATH_PLANKS_DIFF, PATH_PLANKS_NOR, PATH_PLANKS_ARM, Color("#564436"), Vector3(1.0, 1.0, 1.0), 0.0, 0.90, 1.0)
	_mat_cad_rust = _make_pbr_std("RoadsideCadRustedIron", PATH_RUST_DIFF, PATH_RUST_NOR, PATH_RUST_ARM, Color("#704834"), Vector3(1.3, 1.3, 1.3), 0.52, 0.72, 0.95)
	# Dimmed weathered glazed ceramic insulators (fixes bright floating white dots in forest_01!)
	_mat_porcelain_aged = _make_std("TelegraphAgedCeramic", Color("#58554d"), 0.04, 0.42)
	_mat_stake_white = _make_pbr_std("VeshkaStakeWhitePaint", PATH_PLANKS_DIFF, PATH_PLANKS_NOR, PATH_PLANKS_ARM, Color("#cbc6b4"), Vector3(1.4, 1.4, 1.4), 0.02, 0.68, 0.55)
	_mat_stake_red = _make_pbr_std("VeshkaStakeRedPaint", PATH_PLANKS_DIFF, PATH_PLANKS_NOR, PATH_PLANKS_ARM, Color("#a8241d"), Vector3(1.4, 1.4, 1.4), 0.04, 0.56, 0.55)

	# Retroreflective prism tabs on snow-guide stakes ('вешки') that glint vividly ahead in Lada high-beams!
	_mat_stake_refl_red = _make_std("VeshkaReflectorRed", Color("#e2261c"), 0.30, 0.10)
	_mat_stake_refl_red.metallic_specular = 1.0
	_mat_stake_refl_red.clearcoat_enabled = true
	_mat_stake_refl_red.clearcoat = 0.95
	_mat_stake_refl_red.clearcoat_roughness = 0.06
	_mat_stake_refl_red.emission_enabled = true
	_mat_stake_refl_red.emission = Color("#ff4226")
	_mat_stake_refl_red.emission_energy_multiplier = 0.34

	_mat_stake_refl_white = _make_std("VeshkaReflectorWhite", Color("#f2ecdc"), 0.30, 0.10)
	_mat_stake_refl_white.metallic_specular = 1.0
	_mat_stake_refl_white.clearcoat_enabled = true
	_mat_stake_refl_white.clearcoat = 0.95
	_mat_stake_refl_white.clearcoat_roughness = 0.06
	_mat_stake_refl_white.emission_enabled = true
	_mat_stake_refl_white.emission = Color("#ffebb8")
	_mat_stake_refl_white.emission_energy_multiplier = 0.32

	_mat_bench_wood = _make_std("ForestShelterBenchTimber", Color("#563f2c"), 0.0, 0.86)
	if ResourceLoader.exists(PATH_BARK_NOR):
		var bwn: Texture2D = load(PATH_BARK_NOR) as Texture2D
		_mat_bench_wood.normal_enabled = true
		_mat_bench_wood.normal_texture = bwn
		_mat_bench_wood.normal_scale = 0.95
		_owned_textures.append(bwn)
	if ResourceLoader.exists(PATH_BARK_ARM):
		var bwa: Texture2D = load(PATH_BARK_ARM) as Texture2D
		_mat_bench_wood.ao_enabled = true
		_mat_bench_wood.ao_texture = bwa
		_mat_bench_wood.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		_mat_bench_wood.roughness_texture = bwa
		_mat_bench_wood.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		_owned_textures.append(bwa)

	_mat_shelter_snow = _make_std("ForestShelterRoofSnow", Color("#a8bdd1"), 0.0, 0.78)
	if sn2_d != null:
		_mat_shelter_snow.albedo_texture = sn2_d
	if sn2_n != null:
		_mat_shelter_snow.normal_enabled = true
		_mat_shelter_snow.normal_texture = sn2_n
		_mat_shelter_snow.normal_scale = 1.15
	if sn2_a != null:
		_mat_shelter_snow.ao_enabled = true
		_mat_shelter_snow.ao_texture = sn2_a
		_mat_shelter_snow.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		_mat_shelter_snow.roughness_texture = sn2_a
		_mat_shelter_snow.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN

	_mat_wire = _make_pbr_std("ForestOverheadCableMat", PATH_RUST_DIFF, PATH_RUST_NOR, PATH_RUST_ARM, Color("#1d2024"), Vector3(1.5, 1.5, 1.5), 0.55, 0.65, 0.80)
	_mat_wire_wind = ShaderMaterial.new()
	if ResourceLoader.exists(PATH_WIRE_WIND_SHADER):
		_mat_wire_wind.shader = load(PATH_WIRE_WIND_SHADER) as Shader
	for wspec: Array in [["albedo_tex", PATH_RUST_DIFF], ["normal_tex", PATH_RUST_NOR], ["arm_tex", PATH_RUST_ARM]]:
		var wp: String = str(wspec[1])
		if ResourceLoader.exists(wp):
			var wt: Texture2D = load(wp) as Texture2D
			_mat_wire_wind.set_shader_parameter(str(wspec[0]), wt)
			_owned_textures.append(wt)
	_mat_wire_wind.set_shader_parameter("wind_dir", Vector2(-0.93, 0.37).normalized())
	_mat_wire_wind.set_shader_parameter("wind_gust_strength", 1.0)
	_mat_wire_wind.set_shader_parameter("wind_speed", 1.15)
	_mat_wire_wind.set_shader_parameter("sway_amplitude", 0.28)
	_owned_shaders.append(_mat_wire_wind)
	_owned_materials.append(_mat_wire_wind)

	var cone_sh: Shader = load(PATH_BEAM_CONE_SHADER) as Shader if ResourceLoader.exists(PATH_BEAM_CONE_SHADER) else null
	_steady_cone_mat = ShaderMaterial.new()
	_failing_cone_mat = ShaderMaterial.new()
	for cm_idx: int in range(2):
		var cm: ShaderMaterial = _steady_cone_mat if cm_idx == 0 else _failing_cone_mat
		if cone_sh != null:
			cm.shader = cone_sh
			cm.set_shader_parameter("beam_color", Color("#e89038"))
			cm.set_shader_parameter("beam_core_color", Color("#ffd08e"))
			cm.set_shader_parameter("beam_intensity", 0.055)
			cm.set_shader_parameter("edge_falloff", 2.25)
			cm.set_shader_parameter("entry_fade_end", 0.08)
			cm.set_shader_parameter("length_falloff", 1.55)
			cm.set_shader_parameter("depth_fade_distance", 1.6)
			cm.set_shader_parameter("near_fade_start", 0.8)
			cm.set_shader_parameter("near_fade_end", 2.6)
			cm.set_shader_parameter("haze_drift_speed", 0.045)
			cm.set_shader_parameter("beam_seed", 2.4 + float(cm_idx) * 3.1)
		_owned_shaders.append(cm)
		_owned_materials.append(cm)

	_failing_bulb_mat = StandardMaterial3D.new()
	_failing_bulb_mat.albedo_color = Color("#ffbc62")
	_failing_bulb_mat.roughness = 0.25
	_failing_bulb_mat.emission_enabled = true
	_failing_bulb_mat.emission = Color("#ff9e3b")
	_failing_bulb_mat.emission_energy_multiplier = 2.1
	_owned_materials.append(_failing_bulb_mat)


func _build_road_curve() -> void:
	_curve = Curve3D.new()
	_curve.bake_interval = 1.0
	var n_pts: int = ROAD_WAYPOINTS.size()
	for i: int in range(n_pts):
		var p: Vector3 = ROAD_WAYPOINTS[i]
		var prev_p: Vector3 = ROAD_WAYPOINTS[maxi(i - 1, 0)]
		var next_p: Vector3 = ROAD_WAYPOINTS[mini(i + 1, n_pts - 1)]
		var tangent: Vector3 = (next_p - prev_p).normalized()
		var d_in: float = p.distance_to(prev_p) * 0.28 if i > 0 else 0.0
		var d_out: float = p.distance_to(next_p) * 0.28 if i < n_pts - 1 else 0.0
		var h_in: Vector3 = -tangent * d_in
		var h_out: Vector3 = tangent * d_out
		if i == n_pts - 1:
			# Dead-straight tangent flush into KPP-1 paved approach road along +X
			h_in = Vector3(-18.0, 0.0, 0.0)
			h_out = Vector3(14.0, 0.0, 0.0)
		_curve.add_point(p, h_in, h_out)

	_total_length = _curve.get_baked_length()
	_samples.clear()
	var step: float = 2.5
	var d: float = 0.0
	while d < _total_length:
		_samples.append(_sample_curve_frame(d))
		d += step
	_samples.append(_sample_curve_frame(_total_length))

	var s_sh: Dictionary = _sample_curve_frame(330.0)
	_shelter_xz = Vector2((s_sh["pos"] as Vector3).x + (s_sh["right"] as Vector3).x * 6.5, (s_sh["pos"] as Vector3).z + (s_sh["right"] as Vector3).z * 6.5)

	_west_ext_samples = _build_spur_samples(WEST_EXT_WAYPOINTS)
	_azs_spur_samples = _build_spur_samples(AZS_SPUR_WAYPOINTS)
	_wh_spur_samples = _build_spur_samples(WH_SPUR_WAYPOINTS)
	_south_poi_samples = _build_spur_samples(SOUTH_POI_WAYPOINTS)
	_north_poi_samples = _build_spur_samples(NORTH_POI_WAYPOINTS)
	_build_road_distance_grid()


func _build_road_distance_grid() -> void:
	_road_grid.clear()
	var all_pts: Array[Vector2] = []
	var temp_buckets: Dictionary = {}
	for arr: Array[Dictionary] in [_samples, _west_ext_samples, _azs_spur_samples, _wh_spur_samples, _south_poi_samples, _north_poi_samples]:
		for s_i: int in range(arr.size()):
			var sp: Vector3 = arr[s_i]["pos"] as Vector3
			all_pts.append(Vector2(sp.x, sp.z))
			if s_i + 1 >= arr.size():
				continue
			var sp_next: Vector3 = arr[s_i + 1]["pos"] as Vector3
			var ax: float = sp.x
			var az: float = sp.z
			var abx: float = sp_next.x - ax
			var abz: float = sp_next.z - az
			var ab2: float = abx * abx + abz * abz
			var inv_ab2: float = 1.0 / maxf(ab2, 1.0e-5)
			var mid_x: float = ax + abx * 0.5
			var mid_z: float = az + abz * 0.5
			var key: Vector2i = Vector2i(int(floor(mid_x / ROAD_GRID_CELL_M)), int(floor(mid_z / ROAD_GRID_CELL_M)))
			if not temp_buckets.has(key):
				var bucket_arr: Array[float] = []
				temp_buckets[key] = bucket_arr
			var b_arr: Array[float] = temp_buckets[key] as Array[float]
			b_arr.append(ax)
			b_arr.append(az)
			b_arr.append(abx)
			b_arr.append(abz)
			b_arr.append(inv_ab2)
	_all_road_pts_xz = PackedVector2Array(all_pts)
	for k_var: Variant in temp_buckets.keys():
		_road_grid[k_var] = PackedFloat32Array(temp_buckets[k_var] as Array[float])


func _build_spur_samples(waypoints: Array[Vector3]) -> Array[Dictionary]:
	var sp_curve: Curve3D = Curve3D.new()
	sp_curve.bake_interval = 1.0
	var n_pts: int = waypoints.size()
	for i: int in range(n_pts):
		var p: Vector3 = waypoints[i]
		var prev_p: Vector3 = waypoints[maxi(i - 1, 0)]
		var next_p: Vector3 = waypoints[mini(i + 1, n_pts - 1)]
		var tangent: Vector3 = (next_p - prev_p).normalized()
		var d_in: float = p.distance_to(prev_p) * 0.28 if i > 0 else 0.0
		var d_out: float = p.distance_to(next_p) * 0.28 if i < n_pts - 1 else 0.0
		sp_curve.add_point(p, -tangent * d_in, tangent * d_out)

	var len_tot: float = sp_curve.get_baked_length()
	var out: Array[Dictionary] = []
	var d: float = 0.0
	while d < len_tot:
		out.append(_sample_given_curve_frame(sp_curve, len_tot, d))
		d += 3.0
	out.append(_sample_given_curve_frame(sp_curve, len_tot, len_tot))
	return out


func _sample_given_curve_frame(c: Curve3D, len_tot: float, dist: float) -> Dictionary:
	var cd: float = clampf(dist, 0.0, len_tot)
	var pos: Vector3 = c.sample_baked(cd)
	var d0: float = maxf(cd - 0.8, 0.0)
	var d1: float = minf(cd + 0.8, len_tot)
	var fwd: Vector3 = c.sample_baked(d1) - c.sample_baked(d0)
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		fwd = Vector3(1.0, 0.0, 0.0)
	else:
		fwd = fwd.normalized()
	var right: Vector3 = fwd.cross(Vector3.UP).normalized()
	return {"pos": pos, "fwd": fwd, "right": right, "dist": cd}


func _is_in_landmark_clear(pos_xz: Vector2) -> bool:
	if absf(pos_xz.x - (-377.0)) < 27.0 and absf(pos_xz.y - AZS_CENTER.z) < 19.0:
		return true
	if absf(pos_xz.x - WH_CENTER.x) < 28.0 and absf(pos_xz.y - (-152.0)) < 23.0:
		return true
	if pos_xz.x < -1582.0 and absf(pos_xz.y - TURNAROUND_CENTER.z) < 22.0:
		return true
	if absf(pos_xz.x - SOUTH_POI_CENTER.x) < 24.0 and absf(pos_xz.y - SOUTH_POI_CENTER.z) < 20.0:
		return true
	if absf(pos_xz.x - NORTH_POI_CENTER.x) < 24.0 and absf(pos_xz.y - NORTH_POI_CENTER.z) < 20.0:
		return true
	return false


func _is_in_tree_clear(pos_xz: Vector2) -> bool:
	return (
		_is_in_landmark_clear(pos_xz)
		or pos_xz.distance_to(Vector2(EASTER_EGG_CENTER.x, EASTER_EGG_CENTER.z)) < 6.8
		or pos_xz.distance_to(Vector2(TAIGA_CABIN_CENTER.x, TAIGA_CABIN_CENTER.z)) < 9.6
	)


static func _hash2d(ix: int, iz: int) -> float:
	var n: int = ix * 374761393 + iz * 668265263
	n = (n ^ (n >> 13)) * 1274126177
	n = n ^ (n >> 16)
	return float(n & 0x7fffffff) / 2147483647.0


static func _value_noise2d(x: float, z: float) -> float:
	var ix: int = int(floor(x))
	var iz: int = int(floor(z))
	var fx: float = x - float(ix)
	var fz: float = z - float(iz)
	var ux: float = fx * fx * (3.0 - 2.0 * fx)
	var uz: float = fz * fz * (3.0 - 2.0 * fz)
	var a: float = _hash2d(ix, iz)
	var b: float = _hash2d(ix + 1, iz)
	var c: float = _hash2d(ix, iz + 1)
	var d: float = _hash2d(ix + 1, iz + 1)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)


static func _fbm2d(x: float, z: float) -> float:
	# 3-octave rotated deterministic 2D fBM (zero axis-aligned grid artifacts)
	var n0: float = _value_noise2d(x, z)
	var x1: float = (x * 0.7986355 - z * 0.6018150) * 2.03 + 17.3
	var z1: float = (x * 0.6018150 + z * 0.7986355) * 2.03 - 11.7
	var n1: float = _value_noise2d(x1, z1)
	var x2: float = (x1 * 0.3255682 - z1 * 0.9455186) * 2.07 - 23.1
	var z2: float = (x1 * 0.9455186 + z1 * 0.3255682) * 2.07 + 9.4
	var n2: float = _value_noise2d(x2, z2)
	return n0 * 0.56 + n1 * 0.30 + n2 * 0.14


func _box_signed_dist_2d(p: Vector2, center: Vector2, half_ext: Vector2) -> float:
	var q: Vector2 = Vector2(absf(p.x - center.x), absf(p.y - center.y)) - half_ext
	return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0)


func _poi_clearing_factor(pos_xz: Vector2, allow_understory_closer: bool = false) -> float:
	## Returns 0.0 inside hard POI aprons/pads and smoothly feathers 0->1 across noise-perturbed organic perimeters.
	var margin_shift: float = -1.6 if allow_understory_closer else 0.0
	var fbm_edge: float = (_fbm2d(pos_xz.x * 0.048, pos_xz.y * 0.048) - 0.5) * 14.0

	# 1. AZS-84 Gas Station apron (-377, -10)
	var sd_azs: float = _box_signed_dist_2d(pos_xz, Vector2(-377.0, AZS_CENTER.z), Vector2(25.5, 17.8))
	if sd_azs < 1.2 + margin_shift:
		return 0.0
	var f_azs: float = _smoothstep_f(1.2 + margin_shift, 17.5 + fbm_edge, sd_azs)

	# 2. OMTS-4 Warehouse yard (-685, -152)
	var sd_wh: float = _box_signed_dist_2d(pos_xz, Vector2(WH_CENTER.x, -152.0), Vector2(27.2, 22.0))
	if sd_wh < 1.2 + margin_shift:
		return 0.0
	var f_wh: float = _smoothstep_f(1.2 + margin_shift, 18.0 + fbm_edge, sd_wh)

	# 3. South POI Clearing Pad (-840, 245)
	var sd_sp: float = _box_signed_dist_2d(pos_xz, Vector2(SOUTH_POI_CENTER.x, SOUTH_POI_CENTER.z), Vector2(21.2, 17.8))
	if sd_sp < 1.0 + margin_shift:
		return 0.0
	var f_sp: float = _smoothstep_f(1.0 + margin_shift, 16.5 + fbm_edge, sd_sp)

	# 4. North POI Clearing Pad (-1040, -365)
	var sd_np: float = _box_signed_dist_2d(pos_xz, Vector2(NORTH_POI_CENTER.x, NORTH_POI_CENTER.z), Vector2(21.2, 17.8))
	if sd_np < 1.0 + margin_shift:
		return 0.0
	var f_np: float = _smoothstep_f(1.0 + margin_shift, 16.5 + fbm_edge, sd_np)

	# 5. Blocked Tunnel turnaround apron (X < -1582, Z = -112 +/- 20)
	if pos_xz.x < -1582.0 and absf(pos_xz.y - TURNAROUND_CENTER.z) < 20.5:
		return 0.0

	# 6. Secret Easter Egg Clearing ("РУБЕЖ ТАЙГИ") + NE camera sightline
	var d_egg: float = pos_xz.distance_to(Vector2(EASTER_EGG_CENTER.x, EASTER_EGG_CENTER.z))
	if d_egg < (5.3 if allow_understory_closer else 6.8):
		return 0.0
	# Keep NE approach & discovery camera line from (-1182.8, 333.8) -> (-1185.12, 339.92) clean
	var cam_a: Vector2 = Vector2(-1182.80, 333.80)
	var cam_b: Vector2 = Vector2(-1185.12, 339.92)
	var ab: Vector2 = cam_b - cam_a
	var t_seg: float = clampf((pos_xz - cam_a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	if pos_xz.distance_to(cam_a + ab * t_seg) < (2.2 if allow_understory_closer else 3.0):
		return 0.0

	# 7. Deep Taiga Creepy Watchman Cabin Glade ("ПОСТ №7") — tucked deep in untouched pines NNE of Tunnel
	var d_cabin: float = pos_xz.distance_to(Vector2(TAIGA_CABIN_CENTER.x, TAIGA_CABIN_CENTER.z))
	if d_cabin < (7.6 if allow_understory_closer else 9.6):
		return 0.0

	return minf(minf(f_azs, f_wh), minf(f_sp, f_np))


func _distance_to_nearest_drivable_or_apron(pos_xz: Vector2) -> float:
	var d: float = _get_distance_to_road_fast(pos_xz)
	d = minf(d, maxf(0.0, _box_signed_dist_2d(pos_xz, Vector2(-377.0, AZS_CENTER.z), Vector2(25.5, 17.8))))
	d = minf(d, maxf(0.0, _box_signed_dist_2d(pos_xz, Vector2(WH_CENTER.x, -152.0), Vector2(27.2, 22.0))))
	d = minf(d, maxf(0.0, _box_signed_dist_2d(pos_xz, Vector2(SOUTH_POI_CENTER.x, SOUTH_POI_CENTER.z), Vector2(21.2, 17.8))))
	d = minf(d, maxf(0.0, _box_signed_dist_2d(pos_xz, Vector2(NORTH_POI_CENTER.x, NORTH_POI_CENTER.z), Vector2(21.2, 17.8))))
	d = minf(d, maxf(0.0, pos_xz.distance_to(Vector2(TURNAROUND_CENTER.x, TURNAROUND_CENTER.z)) - 15.5))
	return d


func _poi_apron_signed_dist(pos_xz: Vector2) -> float:
	var sd: float = _box_signed_dist_2d(pos_xz, Vector2(-377.0, AZS_CENTER.z), Vector2(27.0, 19.0))
	sd = minf(sd, _box_signed_dist_2d(pos_xz, Vector2(WH_CENTER.x, -152.0), Vector2(28.0, 23.0)))
	sd = minf(sd, _box_signed_dist_2d(pos_xz, Vector2(SOUTH_POI_CENTER.x, SOUTH_POI_CENTER.z), Vector2(24.0, 20.0)))
	sd = minf(sd, _box_signed_dist_2d(pos_xz, Vector2(NORTH_POI_CENTER.x, NORTH_POI_CENTER.z), Vector2(24.0, 20.0)))
	sd = minf(sd, pos_xz.distance_to(Vector2(TURNAROUND_CENTER.x, TURNAROUND_CENTER.z)) - 20.5)
	if pos_xz.x < -1582.0 and absf(pos_xz.y - TURNAROUND_CENTER.z) < 22.0:
		sd = minf(sd, -1.0)
	return sd


func sample_terrain_y(x: float, z: float) -> float:
	var outer_fade: float = _smoothstep_f(-1716.0, -1680.0, x) * _smoothstep_f(-876.0, -840.0, z) * (1.0 - _smoothstep_f(620.0, 656.0, z))
	var east_fade: float = 1.0 - _smoothstep_f(-212.0, -184.0, x)
	var mtn_sd: float = SiberianMountainRing3D.signed_valley_dist(x, z)
	var mtn_taper: float = 1.0 - _smoothstep_f(-18.0, 6.0, mtn_sd)
	var base_y: float = lerpf(GRADE_Y - 0.16, GRADE_Y - 0.016, outer_fade)

	var pos_xz: Vector2 = Vector2(x, z)
	# Keep outer gas station, warehouse yards, POI pads & west tunnel turnaround flat under aprons
	if _is_in_landmark_clear(pos_xz):
		return GRADE_Y - 0.025

	# Depress strictly under WestApproachHighway pavement (X > -203, Z = -40 +/- 5.15m) so zero snow clips into asphalt/curbs
	var d_hwy_z: float = absf(z - ROAD_JOIN_Z)
	if x > ROAD_JOIN_X - 3.0 and d_hwy_z < 5.60:
		var hwy_x_t: float = _smoothstep_f(ROAD_JOIN_X - 3.0, ROAD_JOIN_X + 0.2, x)
		var hwy_z_t: float = 1.0 - _smoothstep_f(4.80, 5.60, d_hwy_z)
		return lerpf(GRADE_Y - 0.020, GRADE_Y - 0.16, hwy_x_t * hwy_z_t)

	var d_road: float = _get_distance_to_road_fast(pos_xz)
	if x > ROAD_JOIN_X:
		d_road = minf(d_road, d_hwy_z)

	# Keep drivable gravel bed strictly flat at GRADE_Y - 0.022 (below gravel crown!)
	if d_road < 4.20:
		return lerpf(base_y, GRADE_Y - 0.022, outer_fade * mtn_taper)

	if outer_fade * mtn_taper <= 0.001:
		return base_y

	var d_shelter: float = pos_xz.distance_to(_shelter_xz)

	# Tighter plowed road-shoulder snowbank berms peaking smoothly at 4.8-6.2m from road centerline
	var bank_taper: float = 1.0 - _smoothstep_f(ROAD_JOIN_X - 44.0, ROAD_JOIN_X - 8.0, x)
	var bank_center: float = 5.45 + 0.48 * sin(x * 0.024 + z * 0.019) * cos(x * 0.015 - z * 0.022)
	var bank_height_mod: float = 0.40 + 0.11 * sin(x * 0.032 - z * 0.027 + cos(z * 0.018) * 1.1)
	var bank_bump: float = exp(-pow((d_road - bank_center) / 1.50, 2.0)) * _smoothstep_f(4.15, 5.00, d_road) * bank_height_mod * bank_taper

	# Multi-angle non-orthogonal Siberian winter snow drift waves (zero axis-aligned grid waves!)
	var u1: float = x * 0.9205 + z * 0.3907
	var v1: float = -x * 0.3907 + z * 0.9205
	var u2: float = x * 0.1908 + z * 0.9816
	var v2: float = -x * 0.9816 + z * 0.1908
	var u3: float = x * 0.7547 - z * 0.6561
	var macro_wave: float = 0.5 + 0.5 * sin(u1 * 0.021 + cos(v1 * 0.027) * 1.35)
	var mid_drift: float = 0.5 + 0.5 * cos(u2 * 0.049 + sin(v2 * 0.043) * 0.95)
	var fine_sastrugi: float = 0.5 + 0.5 * sin(u3 * 0.091 + v1 * 0.058)
	var forest_mask: float = _smoothstep_f(6.2, 14.5, d_road)
	var plant_clear_atten: float = 1.0 - 0.72 * _smoothstep_f(-340.0, -205.0, x)
	var terrain_drifts: float = (macro_wave * 1.12 + mid_drift * 0.44 + fine_sastrugi * 0.18) * forest_mask * plant_clear_atten

	var shelter_flat: float = 1.0 - _smoothstep_f(3.4, 6.4, d_shelter)
	var d_egg: float = pos_xz.distance_to(Vector2(EASTER_EGG_CENTER.x, EASTER_EGG_CENTER.z))
	var egg_fade: float = _smoothstep_f(5.5, 20.0, d_egg)
	var d_cabin: float = pos_xz.distance_to(Vector2(TAIGA_CABIN_CENTER.x, TAIGA_CABIN_CENTER.z))
	var cabin_fade: float = _smoothstep_f(7.8, 22.0, d_cabin)
	# Feather terrain lift softly away from POI apron edges so snowbanks never drop off as vertical cliffs
	var poi_feather: float = 1.0
	for p_spec: Array in [
		[Vector2(-377.0, AZS_CENTER.z), Vector2(27.0, 19.0)],
		[Vector2(WH_CENTER.x, -152.0), Vector2(28.0, 23.0)],
		[Vector2(SOUTH_POI_CENTER.x, SOUTH_POI_CENTER.z), Vector2(24.0, 20.0)],
		[Vector2(NORTH_POI_CENTER.x, NORTH_POI_CENTER.z), Vector2(24.0, 20.0)],
	]:
		var sd_p: float = _box_signed_dist_2d(pos_xz, p_spec[0] as Vector2, p_spec[1] as Vector2)
		poi_feather = minf(poi_feather, _smoothstep_f(0.0, 7.5, sd_p))

	var total_lift: float = (bank_bump * (1.0 - shelter_flat) + terrain_drifts) * outer_fade * east_fade * mtn_taper * egg_fade * cabin_fade * poi_feather
	return base_y + total_lift


func _build_sculpted_snow_terrain() -> void:
	var t_root: Node3D = Node3D.new()
	t_root.name = "SculptedSnowTerrain"
	add_child(t_root)

	var x_min: float = -1720.0
	var x_max: float = -174.0
	var z_min: float = -880.0
	var z_max: float = 660.0
	var cols: int = 310
	var rows: int = 270

	var grid_v: Array[Array] = []
	for ri: int in range(rows + 1):
		var tz: float = lerpf(z_min, z_max, float(ri) / float(rows))
		var row_pts: Array[Vector3] = []
		for ci: int in range(cols + 1):
			var tx: float = lerpf(x_min, x_max, float(ci) / float(cols))
			var ty: float = sample_terrain_y(tx, tz)
			# Keep coarse ~5.5m terrain grid cleanly depressed beneath road + spline snowbank strip (d_road < 9.5m)
			# so diagonal coarse grid triangles NEVER bridge across a road curve and poke zigzags through gravel!
			var p_xz: Vector2 = Vector2(tx, tz)
			var d_r: float = _get_distance_to_road_fast(p_xz)
			var sd_poi: float = _poi_apron_signed_dist(p_xz)
			if d_r < 9.5 and sd_poi > 0.0:
				var trench_t: float = _smoothstep_f(7.4, 9.5, d_r)
				ty = lerpf(GRADE_Y - 0.14, ty, trench_t)
			elif sd_poi <= 0.0:
				ty = GRADE_Y - 0.015
			row_pts.append(Vector3(tx, ty, tz))
		grid_v.append(row_pts)

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ri: int in range(rows):
		var r0: Array[Vector3] = grid_v[ri] as Array[Vector3]
		var r1: Array[Vector3] = grid_v[ri + 1] as Array[Vector3]
		for ci: int in range(cols):
			var p00: Vector3 = r0[ci]
			var p10: Vector3 = r0[ci + 1]
			var p11: Vector3 = r1[ci + 1]
			var p01: Vector3 = r1[ci]
			# +Y upward winding (CCW seen from above: p00 -> p10 -> p11, p00 -> p11 -> p01)
			st.set_uv(Vector2(p00.x, p00.z)); st.add_vertex(p00)
			st.set_uv(Vector2(p10.x, p10.z)); st.add_vertex(p10)
			st.set_uv(Vector2(p11.x, p11.z)); st.add_vertex(p11)

			st.set_uv(Vector2(p00.x, p00.z)); st.add_vertex(p00)
			st.set_uv(Vector2(p11.x, p11.z)); st.add_vertex(p11)
			st.set_uv(Vector2(p01.x, p01.z)); st.add_vertex(p01)

	st.generate_normals()
	st.generate_tangents()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "TaigaSculptedSnowMesh"
	mi.mesh = st.commit()
	mi.material_override = _mat_snow_terrain
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t_root.add_child(mi)


func _build_plowed_snowbank_berms() -> void:
	## High-resolution spline-aligned plowed snowbank berms (4.8-6.2m from centerline) along all 6 roads.
	## Automatically depresses cleanly at T-junctions, POI aprons, Forestry Shelter, and KPP-1 highway join!
	var b_root: Node3D = Node3D.new()
	b_root.name = "PlowedSnowbankBerms"
	add_child(b_root)

	var road_sets: Array[Array] = [
		[_samples, "MainRoadSnowbanks"],
		[_west_ext_samples, "WestExtSnowbanks"],
		[_azs_spur_samples, "AZSSpurSnowbanks"],
		[_wh_spur_samples, "WHSpurSnowbanks"],
		[_south_poi_samples, "SouthPOISnowbanks"],
		[_north_poi_samples, "NorthPOISnowbanks"],
	]
	var offsets: PackedFloat32Array = PackedFloat32Array([3.55, 4.15, 4.75, 5.35, 6.05, 6.95, 8.10, 9.35, 10.40])
	var n_off: int = offsets.size()

	for rs: Array in road_sets:
		var samples: Array[Dictionary] = rs[0] as Array[Dictionary]
		var mesh_name: String = str(rs[1])
		if samples.size() < 2:
			continue
		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

		for side: float in [-1.0, 1.0]:
			var rings: Array[Array] = []
			for si: int in range(samples.size()):
				var samp: Dictionary = samples[si]
				var sp: Vector3 = samp["pos"] as Vector3
				var sr: Vector3 = samp["right"] as Vector3
				var row: Array[Vector3] = []
				for oi: int in range(n_off):
					var off_d: float = offsets[oi]
					var wp: Vector3 = sp + sr * (side * off_d)
					var wp_xz: Vector2 = Vector2(wp.x, wp.z)
					var ty: float = sample_terrain_y(wp.x, wp.z)
					# Smooth continuous attenuation across T-junctions, POI aprons & KPP-1 highway (zero notches/cliffs!)
					var d_any: float = _get_distance_to_road_fast(wp_xz)
					var junc_fade: float = _smoothstep_f(4.05, 5.05, d_any)
					var poi_fade: float = _smoothstep_f(0.2, 5.8, _poi_apron_signed_dist(wp_xz))
					var kpp_fade: float = 1.0 - _smoothstep_f(ROAD_JOIN_X - 24.0, ROAD_JOIN_X - 5.0, wp.x)
					var berm_env: float = junc_fade * poi_fade * kpp_fade
					var inner_tuck: float = _smoothstep_f(3.55, 4.35, off_d)
					var outer_tuck: float = -0.055 if oi == n_off - 1 else (-0.015 if oi == n_off - 2 else 0.008)
					var smooth_y: float = lerpf(GRADE_Y - 0.038, ty + outer_tuck, berm_env * inner_tuck)
					if oi == 0:
						smooth_y = minf(smooth_y, GRADE_Y - 0.032)
					row.append(Vector3(wp.x, smooth_y, wp.z))
				rings.append(row)

			for si: int in range(rings.size() - 1):
				var r0: Array[Vector3] = rings[si] as Array[Vector3]
				var r1: Array[Vector3] = rings[si + 1] as Array[Vector3]
				for oi: int in range(n_off - 1):
					var p00: Vector3 = r0[oi]
					var p10: Vector3 = r0[oi + 1]
					var p11: Vector3 = r1[oi + 1]
					var p01: Vector3 = r1[oi]
					if side > 0.0:
						# +Y upward winding for +right side
						st.set_uv(Vector2(p00.x, p00.z)); st.add_vertex(p00)
						st.set_uv(Vector2(p11.x, p11.z)); st.add_vertex(p11)
						st.set_uv(Vector2(p10.x, p10.z)); st.add_vertex(p10)

						st.set_uv(Vector2(p00.x, p00.z)); st.add_vertex(p00)
						st.set_uv(Vector2(p01.x, p01.z)); st.add_vertex(p01)
						st.set_uv(Vector2(p11.x, p11.z)); st.add_vertex(p11)
					else:
						# +Y upward winding for -right side
						st.set_uv(Vector2(p00.x, p00.z)); st.add_vertex(p00)
						st.set_uv(Vector2(p10.x, p10.z)); st.add_vertex(p10)
						st.set_uv(Vector2(p11.x, p11.z)); st.add_vertex(p11)

						st.set_uv(Vector2(p00.x, p00.z)); st.add_vertex(p00)
						st.set_uv(Vector2(p11.x, p11.z)); st.add_vertex(p11)
						st.set_uv(Vector2(p01.x, p01.z)); st.add_vertex(p01)

		st.generate_normals()
		st.generate_tangents()
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = mesh_name
		mi.mesh = st.commit()
		mi.material_override = _mat_snow_terrain
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b_root.add_child(mi)


func _sample_curve_frame(dist: float) -> Dictionary:
	var cd: float = clampf(dist, 0.0, _total_length)
	var pos: Vector3 = _curve.sample_baked(cd)
	var d0: float = maxf(cd - 0.8, 0.0)
	var d1: float = minf(cd + 0.8, _total_length)
	var fwd: Vector3 = (_curve.sample_baked(d1) - _curve.sample_baked(d0))
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		fwd = Vector3(1.0, 0.0, 0.0)
	else:
		fwd = fwd.normalized()
	var right: Vector3 = fwd.cross(Vector3.UP).normalized()
	return {"pos": pos, "fwd": fwd, "right": right, "dist": cd}


func _build_sculpted_gravel_ribbon() -> void:
	_build_gravel_ribbon_from_samples(_samples, "ForestGravelRoadRibbon", "RoadSegmentProxy", true, false)
	_build_gravel_ribbon_from_samples(_west_ext_samples, "WestExtGravelRibbon", "WestExtProxy", false, false)
	_build_gravel_ribbon_from_samples(_azs_spur_samples, "AZSSpurGravelRibbon", "AZSSpurProxy", false, true)
	_build_gravel_ribbon_from_samples(_wh_spur_samples, "WHSpurGravelRibbon", "WHSpurProxy", false, false)
	_build_gravel_ribbon_from_samples(_south_poi_samples, "SouthPOILoopRibbon", "SouthPOILoopProxy", false, false)
	_build_gravel_ribbon_from_samples(_north_poi_samples, "NorthPOILoopRibbon", "NorthPOILoopProxy", false, false)

	# Wide gravel turnaround pad at Blocked Tunnel Mouth (X=-1609, Z=-112) with centered radial UVs for feathered pad shader
	var tp_st: SurfaceTool = SurfaceTool.new()
	tp_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tp_segs: int = 28
	var tp_rad: float = 21.5
	for ti: int in range(tp_segs):
		var a0: float = (float(ti) / float(tp_segs)) * TAU
		var a1: float = (float(ti + 1) / float(tp_segs)) * TAU
		var p1: Vector3 = Vector3(cos(a0) * tp_rad, 0.0, sin(a0) * tp_rad)
		var p2: Vector3 = Vector3(cos(a1) * tp_rad, 0.0, sin(a1) * tp_rad)
		tp_st.set_uv(Vector2(0.5, 0.5)); tp_st.add_vertex(Vector3.ZERO)
		tp_st.set_uv(Vector2(0.5 + cos(a0) * 0.5, 0.5 + sin(a0) * 0.5)); tp_st.add_vertex(p1)
		tp_st.set_uv(Vector2(0.5 + cos(a1) * 0.5, 0.5 + sin(a1) * 0.5)); tp_st.add_vertex(p2)
	tp_st.generate_normals()
	tp_st.generate_tangents()
	var tp_mi: MeshInstance3D = MeshInstance3D.new()
	tp_mi.name = "WestTurnaroundGravelPad"
	tp_mi.mesh = tp_st.commit()
	tp_mi.material_override = _mat_road_pad
	tp_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tp_mi.position = Vector3(-1609.0, GRADE_Y + 0.014, TURNAROUND_CENTER.z)
	add_child(tp_mi)
	_add_box_proxy("WestTurnaroundProxy", Vector3(30.0, 0.28, 30.0), Vector3(TURNAROUND_CENTER.x, GRADE_Y - 0.125, TURNAROUND_CENTER.z))

	# Cleared Gravel Pads for Future Outer POIs (South Taiga Clearing & North Ridge Clearing)
	for pad_spec: Array in [
		["SouthPOIGravelPad", SOUTH_POI_CENTER],
		["NorthPOIGravelPad", NORTH_POI_CENTER],
	]:
		var pad_name: String = str(pad_spec[0])
		var pad_c: Vector3 = pad_spec[1] as Vector3
		var pad_pm: PlaneMesh = PlaneMesh.new()
		pad_pm.size = Vector2(40.0, 32.0)
		var pad_mi: MeshInstance3D = MeshInstance3D.new()
		pad_mi.name = pad_name
		pad_mi.mesh = pad_pm
		pad_mi.material_override = _mat_road_pad
		pad_mi.position = Vector3(pad_c.x, GRADE_Y + 0.024, pad_c.z)
		pad_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(pad_mi)
		_add_box_proxy(pad_name + "Proxy", Vector3(38.0, 0.28, 30.0), Vector3(pad_c.x, GRADE_Y - 0.125, pad_c.z))

	_add_box_proxy("WoodlandOuterGroundProxy", Vector3(1560.0, 0.36, 1540.0), Vector3(-940.0, GRADE_Y - 0.21, -110.0))


func _build_gravel_ribbon_from_samples(
	samples: Array[Dictionary],
	ribbon_name: String,
	proxy_prefix: String,
	flatten_end: bool,
	azs_apron_cut: bool
) -> void:
	if samples.size() < 2:
		return
	var r_root: Node3D = Node3D.new()
	r_root.name = ribbon_name + "_Root"
	add_child(r_root)

	var total_len_local: float = float(samples[samples.size() - 1]["dist"])
	var prof_x: PackedFloat32Array = PackedFloat32Array([-6.20, -5.20, -4.20, -3.40, -1.80, 0.00, 1.80, 3.40, 4.20, 5.20, 6.20])
	var prof_y: PackedFloat32Array = PackedFloat32Array([0.00, 0.00, 0.012, 0.024, 0.014, 0.036, 0.014, 0.024, 0.012, 0.00, 0.00])
	var prof_u: PackedFloat32Array = PackedFloat32Array([0.00, 0.08, 0.16, 0.23, 0.35, 0.50, 0.65, 0.77, 0.84, 0.92, 1.00])
	var cols: int = prof_x.size()

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var ring_verts: Array[Array] = []
	for si: int in range(samples.size()):
		var samp: Dictionary = samples[si]
		var sp: Vector3 = samp["pos"] as Vector3
		var sr: Vector3 = samp["right"] as Vector3
		var dist: float = float(samp["dist"])
		var row: Array[Vector3] = []
		var row_uv: Array[Vector2] = []
		var end_flatten: float = clampf((dist - (total_len_local - 10.0)) / 10.0, 0.0, 1.0) if flatten_end else 0.0
		for ci: int in range(cols):
			var px: float = prof_x[ci]
			var abs_x: float = absf(px)
			var wp: Vector3 = sp + sr * px
			var final_y: float = sp.y + lerpf(prof_y[ci], minf(prof_y[ci], 0.018), end_flatten)
			if abs_x > 3.40:
				var road_y: float = sp.y + lerpf(prof_y[ci], minf(prof_y[ci], 0.016), end_flatten)
				var ty: float = sample_terrain_y(wp.x, wp.z)
				var conform_y: float = maxf(ty + 0.025, sp.y + 0.005)
				var skirt_t: float = _smoothstep_f(3.40, 5.00, abs_x)
				final_y = lerpf(lerpf(road_y, conform_y, skirt_t), sp.y + 0.016, end_flatten * skirt_t)
			if azs_apron_cut and absf(wp.x - AZS_CENTER.x) < 21.6 and absf(wp.z - AZS_CENTER.z) < 14.6:
				final_y = sp.y - 0.012
			row.append(Vector3(wp.x, final_y, wp.z))
			row_uv.append(Vector2(prof_u[ci], dist))
		ring_verts.append([row, row_uv])

	for si: int in range(ring_verts.size() - 1):
		var r0: Array[Vector3] = ring_verts[si][0] as Array[Vector3]
		var u0: Array[Vector2] = ring_verts[si][1] as Array[Vector2]
		var r1: Array[Vector3] = ring_verts[si + 1][0] as Array[Vector3]
		var u1: Array[Vector2] = ring_verts[si + 1][1] as Array[Vector2]
		for ci: int in range(cols - 1):
			st.set_uv(u0[ci]); st.add_vertex(r0[ci])
			st.set_uv(u1[ci + 1]); st.add_vertex(r1[ci + 1])
			st.set_uv(u0[ci + 1]); st.add_vertex(r0[ci + 1])

			st.set_uv(u0[ci]); st.add_vertex(r0[ci])
			st.set_uv(u1[ci]); st.add_vertex(r1[ci])
			st.set_uv(u1[ci + 1]); st.add_vertex(r1[ci + 1])

	st.generate_normals()
	st.generate_tangents()
	var road_mi: MeshInstance3D = MeshInstance3D.new()
	road_mi.name = ribbon_name
	road_mi.mesh = st.commit()
	road_mi.material_override = _mat_road
	road_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r_root.add_child(road_mi)

	var step_idx: int = 5
	var idx: int = 0
	while idx < samples.size() - 1:
		var next_idx: int = mini(idx + step_idx, samples.size() - 1)
		var p0: Vector3 = samples[idx]["pos"] as Vector3
		var p1: Vector3 = samples[next_idx]["pos"] as Vector3
		var mid: Vector3 = (p0 + p1) * 0.5
		var seg_v: Vector3 = p1 - p0
		var seg_len: float = seg_v.length()
		if seg_len > 0.2:
			var yaw: float = atan2(seg_v.x, seg_v.z)
			_add_box_proxy("%s_%d" % [proxy_prefix, idx], Vector3(11.4, 0.28, seg_len + 1.8), mid + Vector3(0.0, -0.125, 0.0), Vector3(0.0, rad_to_deg(yaw), 0.0))
		idx = next_idx


func _pick_canopy_species(
	biome_n: float,
	grove_n: float,
	d_road: float,
	m_sd: float,
	rng: RandomNumberGenerator,
	road_margin_birch_boost: bool = false
) -> String:
	var r: float = rng.randf()
	# Dead lightning-shattered snags (~5-6% accent in groves & ridges)
	if r < 0.055:
		return TaigaFloraV1Catalog.SPECIES_DEAD_SNAG_11M
	# Silver winter birch accenting road margins, glade perimeters & lighter biome patches
	var birch_prob: float = 0.09
	if road_margin_birch_boost and d_road < 18.0:
		birch_prob = 0.22
	elif grove_n < 0.44 and m_sd < -12.0:
		birch_prob = 0.20
	if r < 0.055 + birch_prob:
		return TaigaFloraV1Catalog.SPECIES_BIRCH_WINTER_13M
	# Wind-scoured Scots pine favoring exposed ridges, foothill slopes & sandy patches
	var pine_prob: float = 0.34 if (m_sd > -25.0 or biome_n > 0.58) else 0.18
	if r < 0.055 + birch_prob + pine_prob:
		return TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M
	# Old-growth 18m vs Medium 12m Siberian spruce forming the deep evergreen taiga wall
	if biome_n < 0.48:
		return TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M if rng.randf() < 0.58 else TaigaFloraV1Catalog.SPECIES_SPRUCE_MEDIUM_12M
	return TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M if rng.randf() < 0.44 else TaigaFloraV1Catalog.SPECIES_SPRUCE_MEDIUM_12M


func _is_clear_of_roadside_props(pos_xz: Vector2, min_sign_dist: float, min_pole_dist: float) -> bool:
	if pos_xz.distance_to(_shelter_xz) < (min_sign_dist + 2.2):
		return false
	# Keep the one-shot bus-stop stag crossing corridor (d=336.5m) free of pine trunks
	if _curve != null and _total_length > 350.0:
		var s_cross: Dictionary = _sample_curve_frame(SiberianTaigaStagHerd3D.BUS_STOP_CROSS_DIST_M)
		var c_p: Vector3 = s_cross["pos"] as Vector3
		var c_f: Vector3 = s_cross["fwd"] as Vector3
		var c_r: Vector3 = s_cross["right"] as Vector3
		for c_off: Vector3 in [
			c_p - c_r * 12.5 - c_f * 3.5,
			c_p - c_r * 7.8 - c_f * 1.5,
			c_p + c_r * 11.2 + c_f * 6.0,
		]:
			if pos_xz.distance_to(Vector2(c_off.x, c_off.z)) < 4.4:
				return false
	for pp: Vector2 in _pole_positions_xz:
		if pos_xz.distance_to(pp) < min_pole_dist:
			return false
	for fp: Vector2 in _fence_positions_xz:
		if pos_xz.distance_to(fp) < (min_pole_dist + 1.2):
			return false
	# Keep known roadside signposts & billboards clear of branches/trunks
	var sign_pts: Array[Vector2] = [
		Vector2(-784.0, -52.0),  # StartZoneSign near d=36m
		Vector2(-282.0, -40.0),  # ClearingPropagandaSign near d=550m
		Vector2(-314.0, -68.0),  # AZSJunctionSign
		Vector2(-534.0, -34.0),  # WHJunctionSign
		Vector2(-412.0, 16.0),   # SouthPOIStartSign
		Vector2(-1395.0, -108.0), # TunnelAdvanceSign
	]
	for sp: Vector2 in sign_pts:
		if pos_xz.distance_to(sp) < min_sign_dist:
			return false
	for rsp: Vector2 in _road_sign_positions_xz:
		if pos_xz.distance_to(rsp) < min_sign_dist:
			return false
	return true


func _build_road_signs() -> void:
	_road_signs = SovietRoadSigns3D.new()
	_road_signs.name = "SovietRoadSigns3D"
	add_child(_road_signs)
	_road_signs.setup_and_build(self, _shared_mats)
	_road_sign_positions_xz = _road_signs.get_sign_positions_xz()
	for lt_entry: Dictionary in _road_signs.get_facility_lights():
		_facility_lights.append(lt_entry)


func _build_taiga_stag_herd() -> void:
	_stag_herd = SiberianTaigaStagHerd3D.new()
	_stag_herd.name = "SiberianTaigaStagHerd3D"
	add_child(_stag_herd)
	_stag_herd.setup_and_build(self, _all_tree_trunks_xz)


func _trunk_grid_try_insert(grid: Dictionary, pos_xz: Vector2, min_sep: float) -> bool:
	var cell: float = TRUNK_GRID_CELL_M
	var cx: int = int(floor(pos_xz.x / cell))
	var cz: int = int(floor(pos_xz.y / cell))
	var min_d2: float = min_sep * min_sep
	for dx: int in range(-1, 2):
		for dz: int in range(-1, 2):
			var k: Vector2i = Vector2i(cx + dx, cz + dz)
			if not grid.has(k):
				continue
			var pts: Array[Vector2] = grid[k] as Array[Vector2]
			for p: Vector2 in pts:
				if pos_xz.distance_squared_to(p) < min_d2:
					return false
	var home: Vector2i = Vector2i(cx, cz)
	if not grid.has(home):
		var arr: Array[Vector2] = []
		grid[home] = arr
	(grid[home] as Array[Vector2]).append(pos_xz)
	return true


func _build_progressively_clearing_pine_forest() -> void:
	var f_root: Node3D = Node3D.new()
	f_root.name = "TaigaProgressivePineForest"
	add_child(f_root)

	if _flora_catalog != null:
		_flora_catalog.dispose()
	_flora_catalog = TaigaFloraV1Catalog.new()
	_flora_catalog.ensure_initialized()
	_flora_catalog.set_snow_amount(0.68)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 19841984

	var all_placements: Array[Dictionary] = []
	var collider_placements: Array[Dictionary] = []
	var trunk_grid: Dictionary = {}

	var s_warn_ex: Dictionary = _sample_curve_frame(36.0)
	var warn_xz: Vector2 = Vector2((s_warn_ex["pos"] as Vector3).x + (s_warn_ex["right"] as Vector3).x * 5.2, (s_warn_ex["pos"] as Vector3).z + (s_warn_ex["right"] as Vector3).z * 5.2)
	var s_prop_ex: Dictionary = _sample_curve_frame(550.0)
	var prop_xz: Vector2 = Vector2((s_prop_ex["pos"] as Vector3).x + (s_prop_ex["right"] as Vector3).x * 6.8, (s_prop_ex["pos"] as Vector3).z + (s_prop_ex["right"] as Vector3).z * 6.8)

	var register_entry: Callable = func(species_id: String, xf: Transform3D, d_road: float, collidable: bool) -> void:
		var is_near: bool = d_road <= 14.5
		var entry: Dictionary = {
			"species": species_id,
			"transform": xf,
			"near_road": is_near,
		}
		all_placements.append(entry)
		if collidable or (species_id != TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_A and species_id != TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_B and species_id != TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M):
			_all_tree_trunks_xz.append(Vector2(xf.origin.x, xf.origin.z))
		if is_near and xf.origin.x < -215.0:
			var sc_y: float = xf.basis.y.length()
			if species_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M or species_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_MEDIUM_12M or species_id == TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M:
				var crown_h: float = (11.5 if species_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M else (9.2 if species_id == TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M else 8.0)) * sc_y
				_roadside_crown_positions.append(xf.origin + Vector3(0.0, crown_h, 0.0))
				if d_road <= 13.8:
					var tr_r: float = (0.30 if species_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M else 0.24) * xf.basis.x.length()
					_roadside_trunk_records.append({"pos": xf.origin, "d_road": d_road, "radius": tr_r, "species": species_id})
			elif (species_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M or species_id == TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_A or species_id == TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_B) and d_road <= 11.5 and _roadside_brush_records.size() < 900:
				var is_sap: bool = species_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M
				_roadside_brush_records.append({
					"pos": xf.origin,
					"rad": 1.65 if is_sap else 1.35,
					"height": (3.6 if is_sap else 1.45) * sc_y,
				})
		if xf.origin.x < -225.0 and d_road >= 24.0 and d_road <= 68.0 and _deep_forest_trunk_records.size() < 2200:
			if (
				species_id == TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M
				or species_id == TaigaFloraV1Catalog.SPECIES_BIRCH_WINTER_13M
				or species_id == TaigaFloraV1Catalog.SPECIES_DEAD_SNAG_11M
				or species_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M
				or species_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_MEDIUM_12M
			):
				_deep_forest_trunk_records.append({"pos": xf.origin, "d_road": d_road, "species": species_id})
		if collidable:
			var pos_xz: Vector2 = Vector2(xf.origin.x, xf.origin.z)
			if d_road <= 30.0 or _distance_to_nearest_drivable_or_apron(pos_xz) <= 30.0 or pos_xz.distance_to(Vector2(EASTER_EGG_CENTER.x, EASTER_EGG_CENTER.z)) <= 22.0 or pos_xz.distance_to(Vector2(TAIGA_CABIN_CENTER.x, TAIGA_CABIN_CENTER.z)) <= 24.0:
				collider_placements.append(entry)

	# =========================================================================
	# 1. HERO ROADSIDE CORRIDOR (3 Depth Bands + 4 Vertical Strata hugging main road)
	#    Stacks Canopy + Sub-Canopy Saplings + Low Understory Brush + Ground Boulders/Logs
	# =========================================================================
	for si: int in range(0, _samples.size() - 4, 2):
		var samp: Dictionary = _samples[si]
		var sp: Vector3 = samp["pos"] as Vector3
		var sr: Vector3 = samp["right"] as Vector3
		var clear_t: float = clampf((sp.x - (-455.0)) / 255.0, 0.0, 1.0)
		if clear_t > 0.78:
			continue
		for side: float in [-1.0, 1.0]:
			# Band A (Front Wall, 6.1..15.5m)
			var count_a: int = 3 if clear_t < 0.42 else (2 if clear_t < 0.65 else 1)
			for _ka: int in range(count_a):
				var off_da: float = rng.randf_range(6.1, lerpf(15.5, 22.0, clear_t))
				var cand_a: Vector3 = sp + sr * (side * off_da) + Vector3(rng.randf_range(-2.4, 2.4), 0.0, rng.randf_range(-2.4, 2.4))
				var cand_a_xz: Vector2 = Vector2(cand_a.x, cand_a.z)
				var d_ra: float = _get_distance_to_road_fast(cand_a_xz)
				if d_ra < lerpf(6.0, 16.0, clear_t):
					continue
				if cand_a_xz.distance_to(warn_xz) < 4.8 or cand_a_xz.distance_to(prop_xz) < 5.5:
					continue
				if not _is_clear_of_roadside_props(cand_a_xz, 6.8, 2.7):
					continue
				var poi_fa: float = _poi_clearing_factor(cand_a_xz, false)
				if poi_fa <= 0.01 or rng.randf() > poi_fa:
					continue
				if not _trunk_grid_try_insert(trunk_grid, cand_a_xz, 2.6):
					continue
				var ty_a: float = sample_terrain_y(cand_a.x, cand_a.z)
				var grove_na: float = _fbm2d(cand_a.x * 0.011, cand_a.z * 0.011)
				var biome_na: float = _fbm2d(cand_a.x * 0.015 + 47.3, cand_a.z * 0.015 - 29.1)
				var sp_id_a: String = _pick_canopy_species(biome_na, grove_na, d_ra, -50.0, rng, true)
				var sc_a: float = rng.randf_range(0.88, 1.34)
				var yaw_a: float = rng.randf_range(0.0, TAU)
				var xf_a: Transform3D = Transform3D(
					Basis.from_euler(Vector3(rng.randf_range(-0.025, 0.025), yaw_a, rng.randf_range(-0.025, 0.025))).scaled(Vector3(sc_a, sc_a * rng.randf_range(0.94, 1.18), sc_a)),
					Vector3(cand_a.x, ty_a - 0.16, cand_a.z)
				)
				register_entry.call(sp_id_a, xf_a, d_ra, true)

				# Companion sapling tucked beside front-wall stand to seal sightlines
				if rng.randf() < lerpf(0.86, 0.34, clear_t):
					var sap_xa: float = cand_a.x + rng.randf_range(-3.0, 3.0)
					var sap_za: float = cand_a.z + rng.randf_range(-3.0, 3.0)
					var sap_xza: Vector2 = Vector2(sap_xa, sap_za)
					var d_rsa: float = _get_distance_to_road_fast(sap_xza)
					if d_rsa >= 5.7 and sap_xza.distance_to(warn_xz) >= 4.2 and _is_clear_of_roadside_props(sap_xza, 5.8, 2.2) and _poi_clearing_factor(sap_xza, true) > 0.12:
						var bsc_a: float = rng.randf_range(0.76, 1.34)
						var sxf_a: Transform3D = Transform3D(
							Basis.from_euler(Vector3(rng.randf_range(-0.03, 0.03), rng.randf_range(0.0, TAU), rng.randf_range(-0.03, 0.03))).scaled(Vector3(bsc_a, bsc_a * rng.randf_range(0.88, 1.18), bsc_a)),
							Vector3(sap_xa, sample_terrain_y(sap_xa, sap_za) - 0.08, sap_za)
						)
						register_entry.call(TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M, sxf_a, d_rsa, false)

			# Band B (Mid-Depth Wall, 14.5..38.0m)
			var count_b: int = 4 if clear_t < 0.45 else 2
			for _kb: int in range(count_b):
				var off_db: float = rng.randf_range(14.5, 38.0)
				var cand_b: Vector3 = sp + sr * (side * off_db) + Vector3(rng.randf_range(-2.6, 2.6), 0.0, rng.randf_range(-2.6, 2.6))
				var cand_b_xz: Vector2 = Vector2(cand_b.x, cand_b.z)
				var d_rb: float = _get_distance_to_road_fast(cand_b_xz)
				if d_rb < lerpf(6.2, 16.0, clear_t):
					continue
				if cand_b_xz.distance_to(warn_xz) < 4.8 or cand_b_xz.distance_to(prop_xz) < 5.5:
					continue
				if not _is_clear_of_roadside_props(cand_b_xz, 4.6, 2.7):
					continue
				var poi_fb: float = _poi_clearing_factor(cand_b_xz, false)
				if poi_fb <= 0.01 or rng.randf() > poi_fb:
					continue
				if not _trunk_grid_try_insert(trunk_grid, cand_b_xz, 2.75):
					continue
				var ty_b: float = sample_terrain_y(cand_b.x, cand_b.z)
				var grove_nb: float = _fbm2d(cand_b.x * 0.011, cand_b.z * 0.011)
				var biome_nb: float = _fbm2d(cand_b.x * 0.015 + 47.3, cand_b.z * 0.015 - 29.1)
				var sp_id_b: String = _pick_canopy_species(biome_nb, grove_nb, d_rb, -50.0, rng, true)
				var sc_b: float = rng.randf_range(0.90, 1.40)
				var yaw_b: float = rng.randf_range(0.0, TAU)
				var xf_b: Transform3D = Transform3D(
					Basis.from_euler(Vector3(rng.randf_range(-0.025, 0.025), yaw_b, rng.randf_range(-0.025, 0.025))).scaled(Vector3(sc_b, sc_b * rng.randf_range(0.94, 1.20), sc_b)),
					Vector3(cand_b.x, ty_b - 0.16, cand_b.z)
				)
				register_entry.call(sp_id_b, xf_b, d_rb, true)

				if rng.randf() < lerpf(0.55, 0.20, clear_t):
					var sap_xb: float = cand_b.x + rng.randf_range(-3.2, 3.2)
					var sap_zb: float = cand_b.z + rng.randf_range(-3.2, 3.2)
					var sap_xzb: Vector2 = Vector2(sap_xb, sap_zb)
					var d_rsb: float = _get_distance_to_road_fast(sap_xzb)
					if d_rsb >= 5.7 and sap_xzb.distance_to(warn_xz) >= 4.2 and _is_clear_of_roadside_props(sap_xzb, 4.0, 2.2) and _poi_clearing_factor(sap_xzb, true) > 0.12:
						var bsc_b: float = rng.randf_range(0.76, 1.34)
						var sxf_b: Transform3D = Transform3D(
							Basis.from_euler(Vector3(rng.randf_range(-0.03, 0.03), rng.randf_range(0.0, TAU), rng.randf_range(-0.03, 0.03))).scaled(Vector3(bsc_b, bsc_b * rng.randf_range(0.88, 1.18), bsc_b)),
							Vector3(sap_xb, sample_terrain_y(sap_xb, sap_zb) - 0.08, sap_zb)
						)
						register_entry.call(TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M, sxf_b, d_rsb, false)

			# Band C (Deep Backing Belt, 34.0..74.0m)
			if clear_t < 0.62:
				for _kc: int in range(3):
					var off_dc: float = rng.randf_range(34.0, 74.0)
					var cand_c: Vector3 = sp + sr * (side * off_dc) + Vector3(rng.randf_range(-3.0, 3.0), 0.0, rng.randf_range(-3.0, 3.0))
					var cand_c_xz: Vector2 = Vector2(cand_c.x, cand_c.z)
					var d_rc: float = _get_distance_to_road_fast(cand_c_xz)
					if d_rc < lerpf(6.5, 18.0, clear_t):
						continue
					if cand_c_xz.distance_to(warn_xz) < 4.8 or cand_c_xz.distance_to(prop_xz) < 5.5:
						continue
					if not _is_clear_of_roadside_props(cand_c_xz, 4.6, 2.7):
						continue
					var poi_fc: float = _poi_clearing_factor(cand_c_xz, false)
					if poi_fc <= 0.01 or rng.randf() > poi_fc:
						continue
					if not _trunk_grid_try_insert(trunk_grid, cand_c_xz, 2.9):
						continue
					var ty_c: float = sample_terrain_y(cand_c.x, cand_c.z)
					var grove_nc: float = _fbm2d(cand_c.x * 0.011, cand_c.z * 0.011)
					var biome_nc: float = _fbm2d(cand_c.x * 0.015 + 47.3, cand_c.z * 0.015 - 29.1)
					var sp_id_c: String = _pick_canopy_species(biome_nc, grove_nc, d_rc, -50.0, rng, false)
					var sc_c: float = rng.randf_range(0.90, 1.44)
					var yaw_c: float = rng.randf_range(0.0, TAU)
					var xf_c: Transform3D = Transform3D(
						Basis.from_euler(Vector3(rng.randf_range(-0.025, 0.025), yaw_c, rng.randf_range(-0.025, 0.025))).scaled(Vector3(sc_c, sc_c * rng.randf_range(0.94, 1.24), sc_c)),
						Vector3(cand_c.x, ty_c - 0.16, cand_c.z)
					)
					register_entry.call(sp_id_c, xf_c, d_rc, true)

			# 1c. Dense Low Understory Brush & Saplings (0.6-4.0m) sealing trunk-level sightlines
			if clear_t < 0.65:
				for _bk: int in range(2):
					if rng.randf() >= 0.88:
						continue
					var br_d: float = rng.randf_range(5.35, 16.5)
					var br_p: Vector3 = sp + sr * (side * br_d) + Vector3(rng.randf_range(-2.2, 2.2), 0.0, rng.randf_range(-2.2, 2.2))
					var br_xz: Vector2 = Vector2(br_p.x, br_p.z)
					var d_rb_u: float = _get_distance_to_road_fast(br_xz)
					if d_rb_u >= 5.35 and br_xz.distance_to(warn_xz) >= 3.8 and br_xz.distance_to(prop_xz) >= 4.5 and _is_clear_of_roadside_props(br_xz, 5.6, 1.8) and _poi_clearing_factor(br_xz, true) > 0.08:
						var br_sc: float = rng.randf_range(0.75, 1.38)
						var br_roll: float = rng.randf()
						var br_id: String = TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M if br_roll < 0.30 else (TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_A if br_roll < 0.65 else TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_B)
						var br_xf: Transform3D = Transform3D(
							Basis.from_euler(Vector3(rng.randf_range(-0.05, 0.05), rng.randf_range(0.0, TAU), rng.randf_range(-0.05, 0.05))).scaled(Vector3(br_sc, br_sc * rng.randf_range(0.85, 1.18), br_sc)),
							Vector3(br_p.x, sample_terrain_y(br_p.x, br_p.z) - 0.06, br_p.z)
						)
						register_entry.call(br_id, br_xf, d_rb_u, false)

	# 2. Outer Highway & POI Loop 4-Strata Roadside Flanking (West Ext, AZS Spur, WH Spur, South & North POI Loops)
	for loop_arr: Array[Dictionary] in [_west_ext_samples, _azs_spur_samples, _wh_spur_samples, _south_poi_samples, _north_poi_samples]:
		for lsi: int in range(0, loop_arr.size(), 2):
			var lsamp: Dictionary = loop_arr[lsi]
			var lsp: Vector3 = lsamp["pos"] as Vector3
			var lsr: Vector3 = lsamp["right"] as Vector3
			for lside: float in [-1.0, 1.0]:
				for lband: int in range(2):
					var l_min_d: float = 6.2 if lband == 0 else 18.5
					var l_max_d: float = 20.0 if lband == 0 else 48.0
					for _lk: int in range(3):
						var loff_d: float = rng.randf_range(l_min_d, l_max_d)
						var lcand: Vector3 = lsp + lsr * (lside * loff_d) + Vector3(rng.randf_range(-2.6, 2.6), 0.0, rng.randf_range(-2.6, 2.6))
						var lcand_xz: Vector2 = Vector2(lcand.x, lcand.z)
						var d_lr: float = _get_distance_to_road_fast(lcand_xz)
						if d_lr < 6.1:
							continue
						var lm_sd: float = SiberianMountainRing3D.signed_valley_dist(lcand.x, lcand.z)
						if lm_sd > 14.0:
							continue
						var l_poi: float = _poi_clearing_factor(lcand_xz, false)
						if l_poi <= 0.01 or rng.randf() > l_poi:
							continue
						if not _is_clear_of_roadside_props(lcand_xz, 6.8, 2.5):
							continue
						if not _trunk_grid_try_insert(trunk_grid, lcand_xz, 2.75):
							continue
						var lty: float = maxf(sample_terrain_y(lcand.x, lcand.z), SiberianMountainRing3D.sample_mountain_y(lcand.x, lcand.z)) if lm_sd > -6.0 else sample_terrain_y(lcand.x, lcand.z)
						var l_grove: float = _fbm2d(lcand.x * 0.011, lcand.z * 0.011)
						var l_biome: float = _fbm2d(lcand.x * 0.015 + 47.3, lcand.z * 0.015 - 29.1)
						var lsp_id: String = _pick_canopy_species(l_biome, l_grove, d_lr, lm_sd, rng, true)
						var lsc: float = rng.randf_range(0.88, 1.42)
						var lxf: Transform3D = Transform3D(
							Basis.from_euler(Vector3(rng.randf_range(-0.025, 0.025), rng.randf_range(0.0, TAU), rng.randf_range(-0.025, 0.025))).scaled(Vector3(lsc, lsc * rng.randf_range(0.95, 1.24), lsc)),
							Vector3(lcand.x, lty - 0.16, lcand.z)
						)
						register_entry.call(lsp_id, lxf, d_lr, true)

				# Outer loop roadside understory brush & saplings
				for _lbk: int in range(2):
					if rng.randf() < 0.80:
						var lb_p: Vector3 = lsp + lsr * (lside * rng.randf_range(5.5, 18.5)) + Vector3(rng.randf_range(-2.2, 2.2), 0.0, rng.randf_range(-2.2, 2.2))
						var lb_xz: Vector2 = Vector2(lb_p.x, lb_p.z)
						var d_lb: float = _get_distance_to_road_fast(lb_xz)
						if d_lb >= 5.5 and SiberianMountainRing3D.signed_valley_dist(lb_p.x, lb_p.z) < 8.0 and _poi_clearing_factor(lb_xz, true) > 0.08 and _is_clear_of_roadside_props(lb_xz, 3.6, 1.8):
							var lby: float = sample_terrain_y(lb_p.x, lb_p.z)
							var is_sap: bool = rng.randf() < 0.45
							var u_id: String = TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M if is_sap else (TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_A if rng.randf() < 0.5 else TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_B)
							var u_sc: float = rng.randf_range(0.75, 1.32)
							var u_xf: Transform3D = Transform3D(
								Basis.from_euler(Vector3(rng.randf_range(-0.04, 0.04), rng.randf_range(0.0, TAU), rng.randf_range(-0.04, 0.04))).scaled(Vector3(u_sc, u_sc * rng.randf_range(0.88, 1.16), u_sc)),
								Vector3(lb_p.x, lby - 0.07, lb_p.z)
							)
							register_entry.call(u_id, u_xf, d_lb, false)

	# 2b. Dense Pine & Granite Stands Flanking Blocked Tunnel Wing-Walls & Rock Cut
	for _twi: int in range(150):
		var side_t: float = -1.0 if (_twi % 2 == 0) else 1.0
		var twx: float = rng.randf_range(-1633.0, -1586.0)
		var twz: float = TURNAROUND_CENTER.z + side_t * rng.randf_range(14.5, 48.0)
		var tw_xz: Vector2 = Vector2(twx, twz)
		var d_tw: float = _get_distance_to_road_fast(tw_xz)
		if d_tw < 6.8 or _poi_clearing_factor(tw_xz, false) <= 0.01:
			continue
		var twy: float = maxf(sample_terrain_y(twx, twz), SiberianMountainRing3D.sample_mountain_y(twx, twz))
		if twy > GRADE_Y + 24.0:
			continue
		if not _trunk_grid_try_insert(trunk_grid, tw_xz, 2.7):
			continue
		var twsc: float = rng.randf_range(0.90, 1.40)
		var tw_sp: String = _pick_canopy_species(_fbm2d(twx * 0.015, twz * 0.015), 0.65, d_tw, 5.0, rng, false)
		var twxf: Transform3D = Transform3D(
			Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(twsc, twsc * rng.randf_range(0.96, 1.24), twsc)),
			Vector3(twx, twy - 0.20, twz)
		)
		register_entry.call(tw_sp, twxf, d_tw, true)

	# 2c. Enchanted 4-Strata Taiga Grove tightly framing Secret Easter Egg Clearing ("РУБЕЖ ТАЙГИ")
	#     Blocks ALL bare snow horizon sightlines behind the soldier & toller while keeping NE camera corridor crisp!
	for _egi: int in range(72):
		var eg_ang: float = (float(_egi) / 72.0) * TAU + rng.randf_range(-0.08, 0.08)
		var tier: int = _egi % 3
		var eg_r: float = rng.randf_range(7.4, 15.5) if tier == 0 else (rng.randf_range(13.0, 26.0) if tier == 1 else rng.randf_range(6.0, 14.5))
		var eg_x: float = EASTER_EGG_CENTER.x + cos(eg_ang) * eg_r
		var eg_z: float = EASTER_EGG_CENTER.z + sin(eg_ang) * eg_r
		var eg_xz: Vector2 = Vector2(eg_x, eg_z)
		if _poi_clearing_factor(eg_xz, tier == 2) <= 0.01:
			continue
		var eg_y: float = sample_terrain_y(eg_x, eg_z)
		if tier == 2:
			# Sub-canopy saplings & brush sealing the trunk-level horizon around the clearing!
			var is_eg_sap: bool = rng.randf() < 0.56
			var eg_u: String = TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M if is_eg_sap else (TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_A if rng.randf() < 0.5 else TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_B)
			var u_sc2: float = rng.randf_range(0.85, 1.38)
			var u_xf2: Transform3D = Transform3D(
				Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(u_sc2, u_sc2 * rng.randf_range(0.92, 1.20), u_sc2)),
				Vector3(eg_x, eg_y - 0.08, eg_z)
			)
			register_entry.call(eg_u, u_xf2, 40.0, false)
		else:
			if not _trunk_grid_try_insert(trunk_grid, eg_xz, 2.8):
				continue
			var eg_sc: float = rng.randf_range(0.92, 1.36)
			var eg_sp: String = _pick_canopy_species(_fbm2d(eg_x * 0.02, eg_z * 0.02), 0.55, 14.0, -40.0, rng, true)
			var eg_xf: Transform3D = Transform3D(
				Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(eg_sc, eg_sc * rng.randf_range(0.96, 1.24), eg_sc)),
				Vector3(eg_x, eg_y - 0.16, eg_z)
			)
			register_entry.call(eg_sp, eg_xf, 40.0, true)

	# 2d. Feathered Organic POI Perimeter Rim (Saplings + Birch + Brush softening AZS, WH, South & North POI aprons)
	for poi_spec: Array in [
		[Vector2(-377.0, AZS_CENTER.z), Vector2(27.0, 19.5), 56],
		[Vector2(WH_CENTER.x, -152.0), Vector2(28.5, 23.5), 62],
		[Vector2(SOUTH_POI_CENTER.x, SOUTH_POI_CENTER.z), Vector2(22.5, 19.0), 56],
		[Vector2(NORTH_POI_CENTER.x, NORTH_POI_CENTER.z), Vector2(22.5, 19.0), 56],
	]:
		var pc: Vector2 = poi_spec[0] as Vector2
		var phe: Vector2 = poi_spec[1] as Vector2
		var p_cnt: int = int(poi_spec[2])
		for pi_r: int in range(p_cnt):
			var ang_p: float = (float(pi_r) / float(p_cnt)) * TAU + rng.randf_range(-0.12, 0.12)
			var fbm_r: float = _fbm2d(cos(ang_p) * 3.1 + pc.x * 0.01, sin(ang_p) * 3.1 + pc.y * 0.01)
			var rad_out: float = lerpf(2.2, 15.0, fbm_r)
			var px_p: float = pc.x + cos(ang_p) * (phe.x + rad_out)
			var pz_p: float = pc.y + sin(ang_p) * (phe.y + rad_out)
			var p_xz: Vector2 = Vector2(px_p, pz_p)
			var d_pr: float = _get_distance_to_road_fast(p_xz)
			if d_pr < 6.0 or _poi_clearing_factor(p_xz, true) <= 0.02 or not _is_clear_of_roadside_props(p_xz, 4.0, 2.0):
				continue
			var py_p: float = sample_terrain_y(px_p, pz_p)
			var roll_p: float = rng.randf()
			if roll_p < 0.44:
				var br_id_p: String = TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_A if rng.randf() < 0.5 else TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_B
				var bsc_p: float = rng.randf_range(0.80, 1.35)
				register_entry.call(br_id_p, Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(bsc_p, bsc_p, bsc_p)), Vector3(px_p, py_p - 0.06, pz_p)), d_pr, false)
			elif roll_p < 0.80:
				var ssc_p: float = rng.randf_range(0.75, 1.28)
				register_entry.call(TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M, Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(ssc_p, ssc_p * 1.05, ssc_p)), Vector3(px_p, py_p - 0.08, pz_p)), d_pr, false)
			else:
				if _trunk_grid_try_insert(trunk_grid, p_xz, 3.2):
					var tsc_p: float = rng.randf_range(0.84, 1.18)
					var t_id_p: String = TaigaFloraV1Catalog.SPECIES_BIRCH_WINTER_13M if rng.randf() < 0.42 else TaigaFloraV1Catalog.SPECIES_SPRUCE_MEDIUM_12M
					register_entry.call(t_id_p, Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(tsc_p, tsc_p * 1.08, tsc_p)), Vector3(px_p, py_p - 0.14, pz_p)), d_pr, true)

	# =========================================================================
	# 3. COHERENT 2D fBM VALLEY TAIGA GROVE & GLADE FIELD (X = -1634..-188, Z = -818..+598)
	#    Dense old-growth spruce/pine groves alternating with snowy birch-rimmed glades
	# =========================================================================
	var valley_canopy_spawned: int = 0
	for _ti: int in range(36000):
		if valley_canopy_spawned >= 11000:
			break
		var tx: float = rng.randf_range(-1634.0, -188.0)
		var tz: float = rng.randf_range(-818.0, 598.0)
		var m_sd: float = SiberianMountainRing3D.signed_valley_dist(tx, tz)
		if m_sd > -3.0:
			continue
		var clear_t: float = clampf((tx - (-460.0)) / 270.0, 0.0, 1.0)
		var t_xz: Vector2 = Vector2(tx, tz)
		var poi_f: float = _poi_clearing_factor(t_xz, false)
		if poi_f <= 0.01:
			continue
		var d_road: float = _get_distance_to_road_fast(t_xz)
		var min_road_dist: float = lerpf(6.3, 44.0, pow(clear_t, 1.25))
		if d_road < min_road_dist:
			continue
		if not _is_clear_of_roadside_props(t_xz, 4.6, 2.6):
			continue

		# Coherent 2D macro stand + grove + glade density field: organic dense boreal groves & natural micro-clearings
		var macro_stand: float = _fbm2d(tx * 0.0042 + 11.7, tz * 0.0042 - 8.3)
		var grove_n: float = _fbm2d(tx * 0.011, tz * 0.011)
		var glade_n: float = _fbm2d(tx * 0.0055 - 19.4, tz * 0.0055 + 31.2)
		var stand_d: float = clampf(macro_stand * 0.50 + grove_n * 0.34 + glade_n * 0.16, 0.0, 1.0)
		var raw_grove: float = _smoothstep_f(0.28, 0.62, stand_d)
		var fbm_prob: float = lerpf(0.14, 1.0, raw_grove)
		if macro_stand < 0.30 and glade_n < 0.36:
			fbm_prob *= 0.25
		var plant_prob: float = lerpf(1.0, 0.14, _smoothstep_f(0.08, 0.92, clear_t))
		if rng.randf() > (fbm_prob * plant_prob * poi_f):
			continue
		if not _trunk_grid_try_insert(trunk_grid, t_xz, lerpf(3.4, 2.32, raw_grove)):
			continue

		var ty2: float = sample_terrain_y(tx, tz)
		var biome_n: float = _fbm2d(tx * 0.015 + 47.3, tz * 0.015 - 29.1)
		var sp_id2: String = _pick_canopy_species(biome_n, grove_n, d_road, m_sd, rng, false)
		var sc: float = rng.randf_range(0.65, 1.35) * lerpf(0.86, 1.06, raw_grove) * lerpf(1.06, 0.84, clear_t)
		var yaw: float = rng.randf_range(0.0, TAU)
		var lean_r: float = deg_to_rad(rng.randf_range(1.0, 3.5))
		var lean_az: float = rng.randf_range(-0.65, 0.65) + atan2(0.37, -0.93)
		var xf2: Transform3D = Transform3D(
			Basis.from_euler(Vector3(sin(lean_az) * lean_r, yaw, cos(lean_az) * lean_r)).scaled(Vector3(sc, sc * rng.randf_range(0.92, 1.24), sc)),
			Vector3(tx, ty2 - 0.18, tz)
		)
		register_entry.call(sp_id2, xf2, d_road, true)
		valley_canopy_spawned += 1

		# Pair mature grove stands with sub-canopy saplings & understory brush (4-strata occlusion!)
		if grove_n > 0.28 and rng.randf() < 0.44:
			var sx_c: float = tx + rng.randf_range(-3.8, 3.8)
			var sz_c: float = tz + rng.randf_range(-3.8, 3.8)
			var s_xz_c: Vector2 = Vector2(sx_c, sz_c)
			var d_rsc: float = _get_distance_to_road_fast(s_xz_c)
			if d_rsc >= 6.0 and _poi_clearing_factor(s_xz_c, true) > 0.10:
				var s_sc: float = rng.randf_range(0.70, 1.32)
				var s_xf: Transform3D = Transform3D(
					Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(s_sc, s_sc * rng.randf_range(0.86, 1.18), s_sc)),
					Vector3(sx_c, sample_terrain_y(sx_c, sz_c) - 0.08, sz_c)
				)
				register_entry.call(TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M, s_xf, d_rsc, false)

	# =========================================================================
	# 4. ALPINE MOUNTAIN FOOTHILL CONIFER BELT (Climbing up N/S/W ridges via LOD2 impostors!)
	# =========================================================================
	var border_spawned: int = 0
	for _bi_m: int in range(24000):
		if border_spawned >= 5200:
			break
		var mx: float = rng.randf_range(-1740.0, -195.0)
		var mz: float = rng.randf_range(-920.0, 695.0)
		var m_sd: float = SiberianMountainRing3D.signed_valley_dist(mx, mz)
		if m_sd < -72.0 or m_sd > 110.0:
			continue
		if mx < -1575.0 and absf(mz - TURNAROUND_CENTER.z) < 22.0:
			continue
		var m_xz: Vector2 = Vector2(mx, mz)
		var d_mr: float = _get_distance_to_road_fast(m_xz)
		if d_mr < 7.2 or _poi_clearing_factor(m_xz, false) <= 0.01:
			continue
		var m_y: float = maxf(sample_terrain_y(mx, mz), SiberianMountainRing3D.sample_mountain_y(mx, mz))
		var alt_above: float = m_y - GRADE_Y
		if alt_above > 48.0:
			continue
		# Feather alpine timberline organically with fBM noise so forest climbs ridges in tongues, not a flat contour!
		var timber_n: float = _fbm2d(mx * 0.014, mz * 0.014)
		var alt_keep: float = 1.0 - _smoothstep_f(22.0 + timber_n * 18.0, 48.0 + timber_n * 6.0, alt_above)
		if rng.randf() > alt_keep:
			continue
		if not _trunk_grid_try_insert(trunk_grid, m_xz, 2.65):
			continue
		var alt_scale: float = lerpf(1.10, 0.68, clampf(alt_above / 48.0, 0.0, 1.0))
		var msc: float = rng.randf_range(0.65, 1.35) * alt_scale
		var m_biome: float = _fbm2d(mx * 0.015 + 47.3, mz * 0.015 - 29.1)
		var m_sp: String = _pick_canopy_species(m_biome, timber_n, d_mr, m_sd, rng, false)
		var m_lean: float = deg_to_rad(rng.randf_range(1.0, 3.5))
		var m_laz: float = rng.randf_range(-0.7, 0.7) + atan2(0.37, -0.93)
		var mxf: Transform3D = Transform3D(
			Basis.from_euler(Vector3(sin(m_laz) * m_lean, rng.randf_range(0.0, TAU), cos(m_laz) * m_lean)).scaled(Vector3(msc, msc * rng.randf_range(0.94, 1.24), msc)),
			Vector3(mx, m_y - 0.28, mz)
		)
		register_entry.call(m_sp, mxf, d_mr, true)
		border_spawned += 1

	# =========================================================================
	# 5. DEDICATED UNDERSTORY BRUSH, SAPLINGS & GROUND HARDWARE (Strata 1, 2 & 3)
	#    Real TaigaFloraV1Catalog granite boulders, cut stumps, and 8m fallen nurse-logs
	# =========================================================================
	# 5a. Broad valley sub-canopy saplings & understory brush clusters (sealing grove/glade edges)
	var extra_understory: int = 0
	for _ui: int in range(11000):
		if extra_understory >= 4200:
			break
		var ux: float = rng.randf_range(-1610.0, -300.0)
		var uz: float = rng.randf_range(-780.0, 560.0)
		if SiberianMountainRing3D.signed_valley_dist(ux, uz) > 6.0:
			continue
		var u_xz: Vector2 = Vector2(ux, uz)
		var dr_u: float = _get_distance_to_road_fast(u_xz)
		if dr_u < 5.6 or _poi_clearing_factor(u_xz, true) <= 0.05 or not _is_clear_of_roadside_props(u_xz, 3.8, 1.9):
			continue
		var u_grove: float = _fbm2d(ux * 0.011, uz * 0.011)
		# Concentrate understory near roads, grove fringes & mid-density stands
		var u_prob: float = 0.92 if dr_u < 28.0 else lerpf(0.45, 0.96, _smoothstep_f(0.22, 0.62, u_grove))
		if rng.randf() > u_prob:
			continue
		var uy: float = sample_terrain_y(ux, uz)
		var u_roll: float = rng.randf()
		var u_sp: String = TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M if u_roll < 0.42 else (TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_A if u_roll < 0.72 else TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_B)
		var usc: float = rng.randf_range(0.72, 1.35)
		var uxf: Transform3D = Transform3D(
			Basis.from_euler(Vector3(rng.randf_range(-0.04, 0.04), rng.randf_range(0.0, TAU), rng.randf_range(-0.04, 0.04))).scaled(Vector3(usc, usc * rng.randf_range(0.86, 1.18), usc)),
			Vector3(ux, uy - 0.07, uz)
		)
		register_entry.call(u_sp, uxf, dr_u, false)
		extra_understory += 1

	# 5b. Ground Stratum: Clear-Cut Logging Stumps (KPP-1 firebreak + glade margins)
	var stumps_spawned: int = 0
	for _sti: int in range(820):
		if stumps_spawned >= 260:
			break
		var in_firebreak: bool = _sti < 340
		var sx: float = rng.randf_range(-375.0, -196.0) if in_firebreak else rng.randf_range(-1560.0, -340.0)
		var sz: float = rng.randf_range(-135.0, 55.0) if in_firebreak else rng.randf_range(-620.0, 440.0)
		if SiberianMountainRing3D.signed_valley_dist(sx, sz) > -4.0:
			continue
		var s_xz: Vector2 = Vector2(sx, sz)
		var dr_s: float = _get_distance_to_road_fast(s_xz)
		if dr_s < 6.4 or (in_firebreak and dr_s > 48.0) or _poi_clearing_factor(s_xz, false) <= 0.05 or not _is_clear_of_roadside_props(s_xz, 4.0, 2.2):
			continue
		var ssc: float = rng.randf_range(0.78, 1.32)
		var st_id: String = TaigaFloraV1Catalog.SPECIES_CUT_STUMP_A if rng.randf() < 0.5 else TaigaFloraV1Catalog.SPECIES_CUT_STUMP_B
		var st_xf: Transform3D = Transform3D(
			Basis.from_euler(Vector3(rng.randf_range(-0.04, 0.04), rng.randf_range(0.0, TAU), rng.randf_range(-0.04, 0.04))).scaled(Vector3(ssc, ssc * rng.randf_range(0.82, 1.24), ssc)),
			Vector3(sx, sample_terrain_y(sx, sz) - 0.06, sz)
		)
		register_entry.call(st_id, st_xf, dr_s, true)
		stumps_spawned += 1

	# 5c. Ground Stratum: Sculpted 8m Fallen Nurse-Logs (safe clearance from road so ends never protrude)
	var logs_spawned: int = 0
	for _li: int in range(880):
		if logs_spawned >= 280:
			break
		var lx: float = rng.randf_range(-1580.0, -350.0)
		var lz: float = rng.randf_range(-720.0, 500.0)
		if SiberianMountainRing3D.signed_valley_dist(lx, lz) > -6.0:
			continue
		var l_xz: Vector2 = Vector2(lx, lz)
		var dr_l: float = _get_distance_to_road_fast(l_xz)
		if dr_l < 11.2 or _poi_clearing_factor(l_xz, false) <= 0.25 or not _is_clear_of_roadside_props(l_xz, 6.5, 4.5):
			continue
		var lsc: float = rng.randf_range(0.84, 1.22)
		var log_xf: Transform3D = Transform3D(
			Basis.from_euler(Vector3(rng.randf_range(-0.05, 0.05), rng.randf_range(0.0, TAU), rng.randf_range(-0.04, 0.04))).scaled(Vector3(lsc, lsc, lsc)),
			Vector3(lx, sample_terrain_y(lx, lz) - 0.05, lz)
		)
		register_entry.call(TaigaFloraV1Catalog.SPECIES_FALLEN_NURSELOG_8M, log_xf, dr_l, true)
		logs_spawned += 1

	# 5d. Ground Stratum: Sculpted Poly Haven tiger_rock Siberian Granite Boulders
	var boulders_spawned: int = 0
	for _ri: int in range(1200):
		if boulders_spawned >= 380:
			break
		var rx: float = rng.randf_range(-1625.0, -230.0)
		var rz: float = rng.randf_range(-800.0, 580.0)
		var rm_sd: float = SiberianMountainRing3D.signed_valley_dist(rx, rz)
		if rm_sd > 14.0:
			continue
		var r_xz: Vector2 = Vector2(rx, rz)
		var dr_r: float = _get_distance_to_road_fast(r_xz)
		if dr_r < 6.4 or _poi_clearing_factor(r_xz, false) <= 0.08 or not _is_clear_of_roadside_props(r_xz, 4.2, 2.4):
			continue
		# Favor roadside ditches, foothill toes & occasional glade outcrops
		if dr_r > 28.0 and rm_sd < -38.0 and rng.randf() > 0.32:
			continue
		var ry: float = maxf(sample_terrain_y(rx, rz), SiberianMountainRing3D.sample_mountain_y(rx, rz)) if rm_sd > -6.0 else sample_terrain_y(rx, rz)
		var rsc: float = rng.randf_range(0.65, 1.38)
		var rk_id: String = TaigaFloraV1Catalog.SPECIES_GRANITE_BOULDER_A if rng.randf() < 0.52 else TaigaFloraV1Catalog.SPECIES_GRANITE_BOULDER_B
		var rk_xf: Transform3D = Transform3D(
			Basis.from_euler(Vector3(rng.randf_range(-0.14, 0.14), rng.randf_range(0.0, TAU), rng.randf_range(-0.14, 0.14))).scaled(Vector3(rsc, rsc, rsc)),
			Vector3(rx, ry - 0.12, rz)
		)
		register_entry.call(rk_id, rk_xf, dr_r, true)
		boulders_spawned += 1

	# 5e. New Winter Understory Micro-Ecology Props (0m-95m fade, non-colliding visual grounding)
	#     Clustered logically near tree bases & road shoulders — NEVER blocking drivable road or clearings!
	var understory_anchors: Array[Vector3] = []
	for tr_rec: Dictionary in _roadside_trunk_records:
		understory_anchors.append(tr_rec["pos"] as Vector3)
	for si_u: int in range(2, _samples.size() - 6, 3):
		var su: Dictionary = _samples[si_u]
		var sp_u: Vector3 = su["pos"] as Vector3
		var sr_u: Vector3 = su["right"] as Vector3
		for s_side: float in [-1.0, 1.0]:
			understory_anchors.append(sp_u + sr_u * (s_side * rng.randf_range(6.4, 13.8)))

	# Ensure a guaranteed rich roadside hero micro-habitat (birch + pine + snow boulder + fallen log + winter brush + sapling cluster)
	var hero_samp: Dictionary = _sample_curve_frame(218.0)
	var hero_sp: Vector3 = hero_samp["pos"] as Vector3
	var hero_sr: Vector3 = hero_samp["right"] as Vector3
	var hero_sf: Vector3 = hero_samp["fwd"] as Vector3
	var hero_base: Vector3 = hero_sp + hero_sr * 7.8
	var hero_birch_p: Vector3 = Vector3(hero_base.x, sample_terrain_y(hero_base.x, hero_base.z) - 0.16, hero_base.z)
	var hero_pine_p: Vector3 = hero_base + hero_sf * 2.5 + hero_sr * 1.4
	hero_pine_p.y = sample_terrain_y(hero_pine_p.x, hero_pine_p.z) - 0.18
	register_entry.call(
		TaigaFloraV1Catalog.SPECIES_BIRCH_WINTER_13M,
		Transform3D(Basis.from_euler(Vector3(0.02, 0.7, -0.025)).scaled(Vector3(1.06, 1.08, 1.06)), hero_birch_p),
		7.8, true
	)
	register_entry.call(
		TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M,
		Transform3D(Basis.from_euler(Vector3(-0.02, 2.2, 0.02)).scaled(Vector3(0.95, 1.02, 0.95)), hero_pine_p),
		9.2, true
	)
	var hb_boulder: Vector3 = hero_base - hero_sf * 1.65 - hero_sr * 0.85
	hb_boulder.y = sample_terrain_y(hb_boulder.x, hb_boulder.z) - 0.08
	register_entry.call(
		TaigaFloraV1Catalog.SPECIES_PROP_SNOW_BOULDER,
		Transform3D(Basis.from_euler(Vector3(0.04, 0.9, -0.05)).scaled(Vector3(1.08, 1.02, 1.08)), hb_boulder),
		7.0, false
	)
	var hb_log: Vector3 = hero_base + hero_sf * 1.35 - hero_sr * 0.55
	hb_log.y = sample_terrain_y(hb_log.x, hb_log.z) - 0.05
	register_entry.call(
		TaigaFloraV1Catalog.SPECIES_PROP_FALLEN_LOG,
		Transform3D(Basis.from_euler(Vector3(0.02, 0.52, -0.02)).scaled(Vector3(1.05, 1.0, 1.05)), hb_log),
		7.4, false
	)
	for hbi: int in range(4):
		var hbr_p: Vector3 = hero_base + hero_sf * (float(hbi) * 1.15 - 1.4) + hero_sr * rng.randf_range(-1.4, 1.6)
		hbr_p.y = sample_terrain_y(hbr_p.x, hbr_p.z) - 0.04
		register_entry.call(
			TaigaFloraV1Catalog.SPECIES_PROP_WINTER_BRUSH,
			Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(1.12, rng.randf_range(0.92, 1.24), 1.12)), hbr_p),
			7.2, false
		)
	var hb_sap: Vector3 = hero_base + hero_sf * 3.6 - hero_sr * 0.1
	hb_sap.y = sample_terrain_y(hb_sap.x, hb_sap.z) - 0.06
	register_entry.call(
		TaigaFloraV1Catalog.SPECIES_PROP_SAPLING_CLUSTER,
		Transform3D(Basis.from_euler(Vector3(0.0, 1.2, 0.0)).scaled(Vector3(1.08, 1.06, 1.08)), hb_sap),
		7.7, false
	)
	_qa_birch_pine_focus = {
		"birch_pos": hero_birch_p,
		"pine_pos": hero_pine_p,
		"road_pos": hero_sp,
		"right": hero_sr,
		"fwd": hero_sf,
	}

	var prop_boulder_n: int = 0
	var prop_log_n: int = 0
	var prop_brush_n: int = 0
	var prop_sap_n: int = 0
	var anchor_count: int = understory_anchors.size()

	for _pui: int in range(4200):
		if prop_boulder_n >= 280 and prop_log_n >= 220 and prop_brush_n >= 680 and prop_sap_n >= 460:
			break
		var use_anchor: bool = anchor_count > 0 and rng.randf() < 0.88
		var px_u: float = 0.0
		var pz_u: float = 0.0
		if use_anchor:
			var anch: Vector3 = understory_anchors[rng.randi_range(0, anchor_count - 1)]
			var off_r: float = rng.randf_range(1.15, 3.65)
			var off_a: float = rng.randf_range(0.0, TAU)
			px_u = anch.x + cos(off_a) * off_r
			pz_u = anch.z + sin(off_a) * off_r
		else:
			px_u = rng.randf_range(-1580.0, -255.0)
			pz_u = rng.randf_range(-680.0, 480.0)
		if SiberianMountainRing3D.signed_valley_dist(px_u, pz_u) > 4.0:
			continue
		var pu_xz: Vector2 = Vector2(px_u, pz_u)
		var dr_pu: float = _get_distance_to_road_fast(pu_xz)
		if dr_pu < 5.75:
			continue
		if _poi_clearing_factor(pu_xz, false) <= 0.12:
			continue
		if not _is_clear_of_roadside_props(pu_xz, 5.6, 2.0):
			continue
		var py_u: float = sample_terrain_y(px_u, pz_u)
		var roll_u: float = rng.randf()
		if roll_u < 0.17 and prop_boulder_n < 280:
			var bs: float = rng.randf_range(0.72, 1.32)
			var bxf: Transform3D = Transform3D(
				Basis.from_euler(Vector3(rng.randf_range(-0.10, 0.10), rng.randf_range(0.0, TAU), rng.randf_range(-0.10, 0.10))).scaled(Vector3(bs, bs * rng.randf_range(0.86, 1.14), bs)),
				Vector3(px_u, py_u - 0.08, pz_u)
			)
			register_entry.call(TaigaFloraV1Catalog.SPECIES_PROP_SNOW_BOULDER, bxf, dr_pu, false)
			prop_boulder_n += 1
		elif roll_u < 0.30 and prop_log_n < 220 and dr_pu >= 7.1:
			var ls: float = rng.randf_range(0.82, 1.26)
			var lxf: Transform3D = Transform3D(
				Basis.from_euler(Vector3(rng.randf_range(-0.04, 0.04), rng.randf_range(0.0, TAU), rng.randf_range(-0.04, 0.04))).scaled(Vector3(ls, ls, ls)),
				Vector3(px_u, py_u - 0.05, pz_u)
			)
			register_entry.call(TaigaFloraV1Catalog.SPECIES_PROP_FALLEN_LOG, lxf, dr_pu, false)
			prop_log_n += 1
		elif roll_u < 0.72 and prop_brush_n < 680:
			var ws: float = rng.randf_range(0.78, 1.36)
			var wxf: Transform3D = Transform3D(
				Basis.from_euler(Vector3(rng.randf_range(-0.05, 0.05), rng.randf_range(0.0, TAU), rng.randf_range(-0.05, 0.05))).scaled(Vector3(ws, ws * rng.randf_range(0.82, 1.24), ws)),
				Vector3(px_u, py_u - 0.04, pz_u)
			)
			register_entry.call(TaigaFloraV1Catalog.SPECIES_PROP_WINTER_BRUSH, wxf, dr_pu, false)
			if dr_pu <= 11.5 and _roadside_brush_records.size() < 900:
				_roadside_brush_records.append({"pos": wxf.origin, "rad": 1.2, "height": 1.2 * ws})
			prop_brush_n += 1
		elif prop_sap_n < 460 and dr_pu >= 6.1:
			var ss: float = rng.randf_range(0.74, 1.22)
			var sxf: Transform3D = Transform3D(
				Basis.from_euler(Vector3(rng.randf_range(-0.03, 0.03), rng.randf_range(0.0, TAU), rng.randf_range(-0.03, 0.03))).scaled(Vector3(ss, ss * rng.randf_range(0.88, 1.16), ss)),
				Vector3(px_u, py_u - 0.06, pz_u)
			)
			register_entry.call(TaigaFloraV1Catalog.SPECIES_PROP_SAPLING_CLUSTER, sxf, dr_pu, false)
			if dr_pu <= 11.5 and _roadside_brush_records.size() < 900:
				_roadside_brush_records.append({"pos": sxf.origin, "rad": 1.5, "height": 2.1 * ss})
			prop_sap_n += 1

	# Spawn 64m spatial MultiMeshInstance3D chunks with dithered LOD0/LOD1/LOD2 + near-road LOD0 trunk shadows
	_flora_stats = _flora_catalog.spawn_chunked_forest(f_root, all_placements, true)

	# Attach shared analytical Jolt CylinderShape3D / SphereShape3D / BoxShape3D proxies to _static_body (0 runtime trimeshes!)
	_flora_catalog.spawn_analytical_colliders(self, collider_placements, 1, _static_body)
	_flora_collider_count = int(_static_body.get_meta("collider_count", 0))
	_proxy_count += _flora_collider_count


func _build_telegraph_poles_and_lamps() -> void:
	var p_root: Node3D = Node3D.new()
	p_root.name = "ForestTelegraphAndStreetlamps"
	add_child(p_root)

	var mat_steel: Material = _shared_mats.get("forged_steel", _mat_wire) as Material
	var mat_conc: Material = _shared_mats.get("concrete_dark", _mat_wire) as Material
	var mat_lens_steady: StandardMaterial3D = StandardMaterial3D.new()
	mat_lens_steady.albedo_color = Color("#ffbc62")
	mat_lens_steady.emission_enabled = true
	mat_lens_steady.emission = Color("#ff9e3b")
	mat_lens_steady.emission_energy_multiplier = 2.0
	_owned_materials.append(mat_lens_steady)

	var mat_lens_dead: StandardMaterial3D = _make_std("ForestDeadLampLens", Color("#2a2f32"), 0.1, 0.35)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 41984

	# 18 Leaning 1984 Soviet CAD timber poles ('столб с пасынком') every ~35m along North shoulder
	var pole_dists: Array[float] = []
	var d_cur: float = 18.0
	while d_cur < _total_length - 20.0:
		pole_dists.append(d_cur)
		d_cur += 35.0

	# Only 6 dim working lamps spaced cleanly across the ~650m drive (index 1, 4, 7, 10, 13, 16)
	# Older wooden poles (1, 4, 7, 13) experience subtle ballast flicker on facility_mw dips or sharp gusts; #7 is failing!
	var lit_indices: Array[int] = [1, 4, 7, 10, 13, 16]
	var aging_indices: Array[int] = [1, 4, 7, 13]
	var failing_pole_idx: int = 7

	var pole_xfs: Array[Transform3D] = []
	var rigid_arm_xfs: Array[Transform3D] = []
	var dead_arm_xfs: Array[Transform3D] = []
	var ins_tips_a: Array[Vector3] = []
	var ins_tips_b: Array[Vector3] = []
	var shade_pend_ps: PackedScene = load(PATH_HANGING_SHADE_PEND_GLB) as PackedScene if ResourceLoader.exists(PATH_HANGING_SHADE_PEND_GLB) else null
	var mat_shade_enamel: Material = _shared_mats.get("enamel_olive", _mat_cad_rust) as Material
	var mat_brass: Material = _shared_mats.get("brass", mat_steel) as Material
	var mat_bakelite: Material = _shared_mats.get("bakelite", _mat_wire) as Material

	var cone_mesh: ArrayMesh = _build_beam_frustum_mesh(0.24, 4.5, 8.2, 18)

	for pi: int in range(pole_dists.size()):
		var samp: Dictionary = _sample_curve_frame(pole_dists[pi])
		var sp: Vector3 = samp["pos"] as Vector3
		var sr: Vector3 = samp["right"] as Vector3
		var sf: Vector3 = samp["fwd"] as Vector3

		var raw_p: Vector3 = sp - sr * 6.35
		_pole_positions_xz.append(Vector2(raw_p.x, raw_p.z))
		var pole_y: float = sample_terrain_y(raw_p.x, raw_p.z) - 0.12
		var base_p: Vector3 = Vector3(raw_p.x, pole_y, raw_p.z)
		var lean_x: float = deg_to_rad(rng.randf_range(-2.0, 2.0))
		var lean_z: float = deg_to_rad(rng.randf_range(-2.0, 2.0))
		var pole_yaw: float = atan2(sr.x, sr.z)
		var pole_b: Basis = Basis.from_euler(Vector3(lean_x, pole_yaw, lean_z))
		var pole_xf: Transform3D = Transform3D(pole_b, base_p)
		pole_xfs.append(pole_xf)

		# Insulator tie-groove tips match soviet_telegraph_pole_cad.glb exact geometry (Y=6.35, Z=+/-0.70)
		ins_tips_a.append(pole_xf * Vector3(0.0, 6.35, -0.70))
		ins_tips_b.append(pole_xf * Vector3(0.0, 6.35, 0.70))

		# Gooseneck lamp arm mounted at pole local Y = 5.65m protruding +2.27m toward road (+Z in pole local!)
		var arm_mount_xf: Transform3D = pole_xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 5.65, 0.0))
		var lamp_emit_pos: Vector3 = arm_mount_xf * Vector3(0.0, 0.14, 2.27)

		var is_lit: bool = lit_indices.has(pi)
		var is_fail: bool = (pi == failing_pole_idx)
		var is_aging: bool = aging_indices.has(pi)

		if is_lit:
			# 1. Rigid steel gooseneck bracket bolted flush to wooden pole (zero pole detachment!)
			rigid_arm_xfs.append(arm_mount_xf)

			# 2. Articulated pendulum pivot at gooseneck tip eyelet (0.0, 0.32, 2.27 in arm_mount_xf)
			#    ONLY the hanging conical shade, sodium diffuser, SpotLight pool & beam cone swing in wind gusts!
			var eyelet_world: Vector3 = arm_mount_xf * Vector3(0.0, 0.32, 2.27)
			var lamp_anchor: Node3D = Node3D.new()
			lamp_anchor.name = "ForestLampAnchor_%d" % pi
			lamp_anchor.transform = Transform3D(arm_mount_xf.basis, eyelet_world)
			p_root.add_child(lamp_anchor)

			var pend_piv: Node3D = Node3D.new()
			pend_piv.name = "ForestLampPendulumPivot_%d" % pi
			lamp_anchor.add_child(pend_piv)

			var bulb_mat_inst: StandardMaterial3D = _failing_bulb_mat if is_fail else (mat_lens_steady.duplicate() as StandardMaterial3D)
			if not is_fail:
				_owned_materials.append(bulb_mat_inst)
			var cone_mat_inst: ShaderMaterial = _failing_cone_mat if is_fail else (_steady_cone_mat.duplicate() as ShaderMaterial)
			if not is_fail:
				_owned_shaders.append(cone_mat_inst)
				_owned_materials.append(cone_mat_inst)

			if shade_pend_ps != null:
				var shade_inst: Node3D = shade_pend_ps.instantiate() as Node3D
				shade_inst.name = "HangingLanternShadeCAD_%d" % pi
				pend_piv.add_child(shade_inst)
				_apply_slot_materials(shade_inst, {
					"enamel_olive": mat_shade_enamel,
					"forged_steel": mat_steel,
					"rusted_iron": _mat_cad_rust,
					"brass": mat_brass,
					"lamp_lens": bulb_mat_inst,
					"snow_cap": _mat_shelter_snow,
				})

			var sl: SpotLight3D = SpotLight3D.new()
			sl.name = "ForestRoadLampSpot_%d" % pi
			sl.light_color = Color("#e89038")
			sl.light_energy = 16.5
			sl.light_volumetric_fog_energy = 2.8
			sl.spot_range = 29.0
			sl.spot_angle = 64.0
			sl.spot_attenuation = 1.18
			sl.shadow_enabled = false
			sl.distance_fade_enabled = true
			sl.distance_fade_begin = 260.0
			sl.distance_fade_length = 60.0
			pend_piv.add_child(sl)
			var aim_local: Vector3 = lamp_anchor.transform.affine_inverse() * (sp + sf * 1.2)
			sl.look_at_from_position(Vector3(0.0, -0.34, 0.0), aim_local, Vector3.UP)

			var cone_mi: MeshInstance3D = MeshInstance3D.new()
			cone_mi.name = "ForestLampBeamCone_%d" % pi
			cone_mi.mesh = cone_mesh
			cone_mi.material_override = cone_mat_inst
			cone_mi.transform = sl.transform
			cone_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pend_piv.add_child(cone_mi)

			# Managed exclusively by _lamp_pendulums (NOT added to _facility_lights / _steady_cone_meshes so aging flicker is never overwritten!)
			_lamp_pendulums.append({
				"pivot": pend_piv,
				"light": sl,
				"cone": cone_mi,
				"cone_mat": cone_mat_inst,
				"bulb_mat": bulb_mat_inst,
				"world_pos": eyelet_world + Vector3(0.0, -0.34, 0.0),
				"base": 16.5,
				"phase": float(pi) * 1.17,
				"is_fail": is_fail,
				"is_aging": is_aging,
				"flicker_sag": 0.0,
			})

			if is_fail:
				_failing_light = sl
				_failing_base_energy = 16.5
				_failing_cone_mesh = cone_mi
		elif (pi % 3) == 0:
			dead_arm_xfs.append(arm_mount_xf)

	# Continuous wind-swaying catenary telegraph power wires pinned strictly at consecutive CAD pole insulators!
	_build_wind_catenary_wires(p_root, ins_tips_a, ins_tips_b)

	# Batch 73-part Soviet CAD Telegraph Poles & Dead Lamp Arms via MultiMeshInstance3D
	var pole_slots: Dictionary = {
		"pole_wood": _mat_pole_wood,
		"crossarm_wood": _mat_crossarm_wood,
		"concrete_dark": mat_conc,
		"forged_steel": mat_steel,
		"rusted_iron": _mat_cad_rust,
		"porcelain_aged": _mat_porcelain_aged,
		"snow_cap": _mat_shelter_snow,
	}
	_spawn_batched_glb_multimesh(p_root, "TelegraphPolesCAD_MM", PATH_TELEGRAPH_POLE_GLB, pole_xfs, pole_slots, false, 360.0)

	var rigid_arm_slots: Dictionary = {
		"enamel_olive": mat_shade_enamel,
		"forged_steel": mat_steel,
		"rusted_iron": _mat_cad_rust,
		"brass": mat_brass,
		"bakelite": mat_bakelite,
		"snow_cap": _mat_shelter_snow,
	}
	if ResourceLoader.exists(PATH_HANGING_ARM_RIGID_GLB):
		_spawn_batched_glb_multimesh(p_root, "HangingLampRigidArmsCAD_MM", PATH_HANGING_ARM_RIGID_GLB, rigid_arm_xfs, rigid_arm_slots, false, 320.0)

	var arm_slots_dead: Dictionary = {
		"forged_steel": mat_steel,
		"rusted_iron": _mat_cad_rust,
		"lamp_lens": mat_lens_dead,
		"snow_cap": _mat_shelter_snow,
	}
	_spawn_batched_glb_multimesh(p_root, "DeadLampArmsCAD_MM", PATH_LAMP_ARM_GLB, dead_arm_xfs, arm_slots_dead, false, 300.0)

	# Reserve clearings around the 5 outer highway & POI CAD sodium lamp poles before forest generation
	for ext_p: Vector2 in [
		Vector2(-1040.0, -106.0),
		Vector2(-1350.0, -114.0),
		Vector2(-1560.0, -105.0),
		Vector2(SOUTH_POI_CENTER.x + 14.0, SOUTH_POI_CENTER.z + 12.0),
		Vector2(NORTH_POI_CENTER.x - 14.0, NORTH_POI_CENTER.z - 12.0),
	]:
		_pole_positions_xz.append(ext_p)


func _build_wind_catenary_wires(parent: Node3D, ins_tips_a: Array[Vector3], ins_tips_b: Array[Vector3]) -> void:
	## Builds a single batched GPU wind-swaying catenary mesh for all overhead forest telegraph wires.
	## Endpoints are mathematically pinned to ceramic insulator grooves (UV.x == 0 or 1 -> sin(UV.x * PI) == 0).
	if ins_tips_a.size() < 2:
		return
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var span_segs: int = 10
	var tube_sides: int = 5
	var wire_r: float = 0.021
	var span_idx: int = 0

	for wi: int in range(ins_tips_a.size() - 1):
		var mid_span: Vector3 = (ins_tips_a[wi] + ins_tips_a[wi + 1] + ins_tips_b[wi] + ins_tips_b[wi + 1]) * 0.25 - Vector3(0.0, 0.72, 0.0)
		if wi % 3 == 1:
			_telegraph_wire_midpoints.append(mid_span)
		for pair_idx: int in range(2):
			var p_start: Vector3 = ins_tips_a[wi] if pair_idx == 0 else ins_tips_b[wi]
			var p_end: Vector3 = ins_tips_a[wi + 1] if pair_idx == 0 else ins_tips_b[wi + 1]
			var chord: Vector3 = p_end - p_start
			var horiz: Vector3 = Vector3(chord.x, 0.0, chord.z)
			var lat_v: Vector3 = Vector3(-horiz.z, 0.0, horiz.x).normalized() if horiz.length_squared() > 0.01 else Vector3(0.0, 0.0, 1.0)
			var phase_u: float = fposmod(float(span_idx) * 0.371 + float(pair_idx) * 0.19, 1.0)
			var v_col: Color = Color(phase_u, lat_v.x * 0.5 + 0.5, lat_v.z * 0.5 + 0.5, 1.0)
			var sag_m: float = 0.88 + 0.14 * float(pair_idx)

			var rings: Array[Array] = []
			for si: int in range(span_segs + 1):
				var u: float = float(si) / float(span_segs)
				var u_prev: float = maxf(u - 0.04, 0.0)
				var u_next: float = minf(u + 0.04, 1.0)
				var p_c: Vector3 = p_start.lerp(p_end, u) - Vector3(0.0, sag_m * sin(u * PI), 0.0)
				var p_p: Vector3 = p_start.lerp(p_end, u_prev) - Vector3(0.0, sag_m * sin(u_prev * PI), 0.0)
				var p_n: Vector3 = p_start.lerp(p_end, u_next) - Vector3(0.0, sag_m * sin(u_next * PI), 0.0)
				var tang: Vector3 = (p_n - p_p).normalized()
				var side_b: Vector3 = tang.cross(Vector3.UP).normalized()
				if side_b.length_squared() < 0.01:
					side_b = Vector3.RIGHT
				var up_b: Vector3 = side_b.cross(tang).normalized()
				var ring: Array[Vector3] = []
				for ti: int in range(tube_sides):
					var ang: float = (float(ti) / float(tube_sides)) * TAU
					var nrm_off: Vector3 = side_b * cos(ang) + up_b * sin(ang)
					ring.append(p_c + nrm_off * wire_r)
				rings.append(ring)

			for si: int in range(span_segs):
				var u0: float = float(si) / float(span_segs)
				var u1: float = float(si + 1) / float(span_segs)
				var r0: Array[Vector3] = rings[si] as Array[Vector3]
				var r1: Array[Vector3] = rings[si + 1] as Array[Vector3]
				for ti: int in range(tube_sides):
					var tn: int = (ti + 1) % tube_sides
					var v0: float = float(ti) / float(tube_sides)
					var v1: float = float(ti + 1) / float(tube_sides)
					st.set_color(v_col); st.set_uv(Vector2(u0, v0)); st.add_vertex(r0[ti])
					st.set_color(v_col); st.set_uv(Vector2(u1, v1)); st.add_vertex(r1[tn])
					st.set_color(v_col); st.set_uv(Vector2(u0, v1)); st.add_vertex(r0[tn])

					st.set_color(v_col); st.set_uv(Vector2(u0, v0)); st.add_vertex(r0[ti])
					st.set_color(v_col); st.set_uv(Vector2(u1, v0)); st.add_vertex(r1[ti])
					st.set_color(v_col); st.set_uv(Vector2(u1, v1)); st.add_vertex(r1[tn])
			span_idx += 1

	st.generate_normals()
	st.generate_tangents()
	var wire_mi: MeshInstance3D = MeshInstance3D.new()
	wire_mi.name = "TaigaWindCatenaryTelegraphWires"
	wire_mi.mesh = st.commit()
	wire_mi.material_override = _mat_wire_wind if _mat_wire_wind != null else _mat_wire
	wire_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wire_mi.extra_cull_margin = 2.0
	parent.add_child(wire_mi)


func _build_soviet_roadside_cad_props() -> void:
	## Places MultiMesh-batched 1984 Soviet Roadside CAD Props:
	##   1. Reflective Soviet Snow-Guide Stakes ('вешки') lining tight S-bends & curves
	##   2. Slatted Wooden Soviet Snow Fences ('снегозадерживающие щиты') lining wind-exposed clearings & KPP-1 approach
	var rp_root: Node3D = Node3D.new()
	rp_root.name = "SovietRoadsideCadProps"
	add_child(rp_root)

	var mat_steel: Material = _shared_mats.get("forged_steel", _mat_wire) as Material
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 841984

	# 1. Reflective Snow-Guide Stakes ('вешки') along main road bends + western approach S-curves
	var stake_xfs: Array[Transform3D] = []
	var d_st: float = 24.0
	while d_st < _total_length - 26.0:
		var s_prev: Dictionary = _sample_curve_frame(maxf(d_st - 12.0, 0.0))
		var s_cur: Dictionary = _sample_curve_frame(d_st)
		var s_next: Dictionary = _sample_curve_frame(minf(d_st + 12.0, _total_length))
		var f_prev: Vector3 = s_prev["fwd"] as Vector3
		var f_cur: Vector3 = s_cur["fwd"] as Vector3
		var f_next: Vector3 = s_next["fwd"] as Vector3
		var sp: Vector3 = s_cur["pos"] as Vector3
		var sr: Vector3 = s_cur["right"] as Vector3
		var curve_bend: float = (f_next - f_prev).length()
		# Place tighter stakes (~16m) through S-bends and spaced markers (~32m) on gentler stretches
		var is_bend: bool = curve_bend > 0.085 or (d_st >= 310.0 and d_st <= 540.0)
		var step_st: float = 16.0 if is_bend else 28.0
		var yaw_road: float = atan2(f_cur.x, f_cur.z)
		for side: float in [-1.0, 1.0]:
			var cand_p: Vector3 = sp + sr * (side * 4.42)
			var cand_xz: Vector2 = Vector2(cand_p.x, cand_p.z)
			# Strictly clear of gravel driving bed, POI aprons, shelter, and side-road T-junctions!
			if _get_distance_to_road_fast(cand_xz) < 4.10:
				continue
			if _poi_apron_signed_dist(cand_xz) < 1.8:
				continue
			if cand_xz.distance_to(_shelter_xz) < 5.5:
				continue
			var too_close_sign: bool = false
			for s_xz: Vector2 in _road_sign_positions_xz:
				if cand_xz.distance_to(s_xz) < 4.8:
					too_close_sign = true
					break
			if too_close_sign:
				continue
			var sy: float = sample_terrain_y(cand_p.x, cand_p.z)
			# Align stake X-axis along road forward so its twin red/white reflector prisms face oncoming headlights!
			var stake_yaw: float = yaw_road - PI * 0.5
			var tilt_x: float = deg_to_rad(rng.randf_range(-2.6, 2.6))
			var tilt_z: float = deg_to_rad(rng.randf_range(-2.6, 2.6))
			var b_st: Basis = Basis.from_euler(Vector3(tilt_x, stake_yaw, tilt_z))
			stake_xfs.append(Transform3D(b_st, Vector3(cand_p.x, sy - 0.03, cand_p.z)))
		d_st += step_st

	# Also line the Western Highway S-curves (towards Tunnel No. 4) with snow-guide stakes
	for wsi: int in range(6, _west_ext_samples.size() - 8, 9):
		var wsamp: Dictionary = _west_ext_samples[wsi]
		var wsp: Vector3 = wsamp["pos"] as Vector3
		var wsr: Vector3 = wsamp["right"] as Vector3
		var wsf: Vector3 = wsamp["fwd"] as Vector3
		var wyaw: float = atan2(wsf.x, wsf.z) - PI * 0.5
		for wside: float in [-1.0, 1.0]:
			var wp: Vector3 = wsp + wsr * (wside * 4.45)
			var wxz: Vector2 = Vector2(wp.x, wp.z)
			if _get_distance_to_road_fast(wxz) < 4.10 or _poi_apron_signed_dist(wxz) < 2.0:
				continue
			var too_close_wsign: bool = false
			for sw_xz: Vector2 in _road_sign_positions_xz:
				if wxz.distance_to(sw_xz) < 4.8:
					too_close_wsign = true
					break
			if too_close_wsign:
				continue
			var wsy: float = sample_terrain_y(wp.x, wp.z)
			var wb: Basis = Basis.from_euler(Vector3(deg_to_rad(rng.randf_range(-2.2, 2.2)), wyaw, deg_to_rad(rng.randf_range(-2.2, 2.2))))
			stake_xfs.append(Transform3D(wb, Vector3(wp.x, wsy - 0.03, wp.z)))

	var stake_slots: Dictionary = {
		"pole_wood": _mat_pole_wood,
		"forged_steel": mat_steel,
		"rusted_iron": _mat_cad_rust,
		"stake_white": _mat_stake_white,
		"stake_red": _mat_stake_red,
		"stake_reflector_red": _mat_stake_refl_red,
		"stake_reflector_white": _mat_stake_refl_white,
		"snow_cap": _mat_shelter_snow,
	}
	_spawn_batched_glb_multimesh(rp_root, "SovietSnowGuideStakes_MM", PATH_SNOW_STAKE_GLB, stake_xfs, stake_slots, false, 185.0)

	# 2. Slatted Wooden Soviet Snow Fences ('снегозадерживающие щиты') lining wind-exposed clearings & KPP-1 transition
	# Each panel is 2.40m wide along local X, front facing local +Z (toward road).
	var fence_xfs: Array[Transform3D] = []
	var fence_runs: Array[Array] = [
		# [d_start, d_end, side (+1=South, -1=North), offset_m]
		[448.0, 526.0, -1.0, 10.6],  # North wind-exposed clearing approaching KPP-1 (visible in forest_04 & lada_p2_05!)
		[538.0, 586.0, -1.0, 10.2],  # North snow-fence run flanking KPP-1 clearing transition (forest_05)
		[482.0, 536.0, 1.0, 11.4],   # South windbreak run near thinning treeline clearing
		[222.0, 258.0, -1.0, 11.2],  # Short wind-drift snow fence along open northern bend shoulder
		[56.0, 82.0, -1.0, 10.8],    # Deep start clearing wind-drift fence tucked behind snowbank
	]
	for fr_spec: Array in fence_runs:
		var d0: float = float(fr_spec[0])
		var d1: float = float(fr_spec[1])
		var side_f: float = float(fr_spec[2])
		var off_f: float = float(fr_spec[3])
		var df: float = d0
		while df <= d1:
			var sf_d: Dictionary = _sample_curve_frame(df)
			var fsp: Vector3 = sf_d["pos"] as Vector3
			var fsr: Vector3 = sf_d["right"] as Vector3
			var fsf: Vector3 = sf_d["fwd"] as Vector3
			var fp_raw: Vector3 = fsp + fsr * (side_f * off_f)
			var fp_xz: Vector2 = Vector2(fp_raw.x, fp_raw.z)
			# Ensure zero overlap with side roads, junctions, POI aprons, shelter, or telegraph poles!
			if _get_distance_to_road_fast(fp_xz) >= 8.2 and _poi_apron_signed_dist(fp_xz) > 3.2 and fp_xz.distance_to(_shelter_xz) > 8.0:
				var clear_poles: bool = true
				for pp: Vector2 in _pole_positions_xz:
					if fp_xz.distance_to(pp) < 2.6:
						clear_poles = false
						break
				if clear_poles:
					var fy: float = sample_terrain_y(fp_raw.x, fp_raw.z)
					# Face front (+Z) toward road centerline (-side_f * fsr)
					var toward_rd: Vector3 = (-fsr * side_f).normalized()
					var fyaw: float = atan2(toward_rd.x, toward_rd.z) + deg_to_rad(rng.randf_range(-3.2, 3.2))
					var ftilt: float = deg_to_rad(rng.randf_range(-2.2, 2.2))
					var fb: Basis = Basis.from_euler(Vector3(ftilt, fyaw, deg_to_rad(rng.randf_range(-1.8, 1.8))))
					fence_xfs.append(Transform3D(fb, Vector3(fp_raw.x, fy - 0.04, fp_raw.z)))
					_fence_positions_xz.append(fp_xz)
			df += 2.58

	var fence_slots: Dictionary = {
		"fence_wood": _mat_fence_wood,
		"pole_wood": _mat_pole_wood,
		"forged_steel": mat_steel,
		"rusted_iron": _mat_cad_rust,
		"snow_cap": _mat_shelter_snow,
	}
	_spawn_batched_glb_multimesh(rp_root, "SovietSnowFences_MM", PATH_SNOW_FENCE_GLB, fence_xfs, fence_slots, false, 240.0)


func _build_roadside_landmarks() -> void:
	var l_root: Node3D = Node3D.new()
	l_root.name = "ForestRoadsideLandmarks"
	add_child(l_root)

	var mat_steel: Material = _shared_mats.get("forged_steel", _mat_wire) as Material
	var mat_rust: Material = _shared_mats.get("rusted_iron", _mat_pole_wood) as Material
	var mat_conc: Material = _shared_mats.get("concrete_dark", _mat_wire) as Material
	var mat_chevron: Material = _shared_mats.get("hazard_yellow", mat_steel) as Material
	var mat_red: Material = _shared_mats.get("alarm_red", mat_rust) as Material
	var mat_porcelain: Material = _shared_mats.get("porcelain_white", _mat_wire) as Material
	var mat_bulb: Material = _shared_mats.get("lamp_lens", mat_chevron) as Material

	# 1. Start Radiation Warning & Kilometer Marker (~36m from start, South shoulder facing West driver)
	var s_warn: Dictionary = _sample_curve_frame(36.0)
	var p_w_raw: Vector3 = (s_warn["pos"] as Vector3) + (s_warn["right"] as Vector3) * 4.85
	var p_w: Vector3 = Vector3(p_w_raw.x, sample_terrain_y(p_w_raw.x, p_w_raw.z), p_w_raw.z)
	var f_w: Vector3 = s_warn["fwd"] as Vector3
	var w_yaw: float = rad_to_deg(atan2(-f_w.x, -f_w.z))
	_add_box(l_root, "Km4Post", Vector3(0.24, 1.35, 0.24), p_w + Vector3(0.0, 0.65, 0.0), mat_conc, Vector3(0.0, w_yaw, 0.0))
	var s_sign_pos: Vector3 = p_w + (s_warn["right"] as Vector3) * 0.45
	_add_plaque(l_root, "StartZoneSign", s_sign_pos + Vector3(0.0, 2.05, 0.0), Vector3(0.0, w_yaw, 0.0), 1.85, 0.92, "POWER PLANT (NPP-4) • 600M AHEAD", "АЭС №4 • ЗАПРЕТНАЯ ЗОНА • КПП-1 600 М", Color("#ffb000"))
	var wz_lt: OmniLight3D = OmniLight3D.new()
	wz_lt.name = "StartZoneSignGlow"
	wz_lt.position = s_sign_pos - f_w * 0.8 + Vector3(0.0, 2.35, 0.0)
	wz_lt.light_color = Color("#ffab52")
	wz_lt.light_energy = 2.4
	wz_lt.omni_range = 6.0
	wz_lt.shadow_enabled = false
	wz_lt.distance_fade_enabled = true
	wz_lt.distance_fade_begin = 220.0
	wz_lt.distance_fade_length = 45.0
	l_root.add_child(wz_lt)
	_facility_lights.append({"light": wz_lt, "base": 2.4})
	_add_box(l_root, "StartZonePostL", Vector3(0.09, 2.44, 0.09), s_sign_pos + (s_warn["right"] as Vector3) * 0.72 + f_w * 0.080 + Vector3(0.0, 1.22, 0.0), mat_rust, Vector3(0.0, w_yaw, 0.0))
	_add_box(l_root, "StartZonePostR", Vector3(0.09, 2.44, 0.09), s_sign_pos - (s_warn["right"] as Vector3) * 0.72 + f_w * 0.080 + Vector3(0.0, 1.22, 0.0), mat_rust, Vector3(0.0, w_yaw, 0.0))

	# 2. Mid-Forest 226-Part Soviet Corrugated Forestry Bus Shelter ("ПОСТ ЛЕСХОЗА") at d = 330m
	var s_bus: Dictionary = _sample_curve_frame(330.0)
	var b_right: Vector3 = s_bus["right"] as Vector3
	var b_pos_raw: Vector3 = (s_bus["pos"] as Vector3) + b_right * 6.50
	var b_pos: Vector3 = Vector3(b_pos_raw.x, sample_terrain_y(b_pos_raw.x, b_pos_raw.z), b_pos_raw.z)
	var b_yaw: float = rad_to_deg(atan2(-b_right.x, -b_right.z))
	var shelter: Node3D = Node3D.new()
	shelter.name = "ForestryBusShelter"
	shelter.position = b_pos
	shelter.rotation_degrees = Vector3(0.0, b_yaw, 0.0)
	l_root.add_child(shelter)

	var sh_slot_map: Dictionary = {
		"concrete_dark": mat_conc,
		"precast_concrete": _shared_mats.get("precast_concrete", mat_conc) as Material,
		"forged_steel": mat_steel,
		"cast_iron": _shared_mats.get("cast_iron", mat_steel) as Material,
		"corrugated_cladding": _shared_mats.get("corrugated_cladding", mat_steel) as Material,
		"enamel_olive": _shared_mats.get("enamel_olive", mat_steel) as Material,
		"rusted_iron": mat_rust,
		"bench_wood": _mat_bench_wood,
		"brass": _shared_mats.get("brass", mat_steel) as Material,
		"plaque_pad": _shared_mats.get("plaque_pad", mat_conc) as Material,
		"hazard_yellow": mat_chevron,
		"alarm_red": mat_red,
		"glass_window": _shared_mats.get("glass_window", mat_porcelain) as Material,
		"lamp_lens": mat_bulb,
		"porcelain_white": mat_porcelain,
		"snow_cap": _mat_shelter_snow,
	}
	if ResourceLoader.exists(PATH_BUS_SHELTER_GLB):
		var sh_sc: PackedScene = load(PATH_BUS_SHELTER_GLB) as PackedScene
		if sh_sc != null:
			var sh_inst: Node3D = sh_sc.instantiate() as Node3D
			sh_inst.name = "ForestryBusShelterCAD"
			shelter.add_child(sh_inst)
			_apply_slot_materials(sh_inst, sh_slot_map)

	# Flush engraved/stenciled signage mounted onto physical CAD sign plates (zero floating text!)
	_add_flush_sign_labels(shelter, "ShelterSignLabels", Vector3(0.0, 2.46, 1.389), Vector3.ZERO, 2.86, 0.38, "FORESTRY POST  •  SECTOR 84", "ПОСТ ЛЕСХОЗА  •  ОСТАНОВКА", Color("#ffb000"), true)
	_add_flush_sign_labels(shelter, "NoticeBoardLabels", Vector3(-1.15, 1.53, -0.912), Vector3.ZERO, 0.84, 0.52, "SHIFT BUS SCHEDULE", "СМЕНА 1: 06:00 • СМЕНА 2: 14:00\nНОЧНАЯ СМЕНА: 22:00 • АЭС №4", Color("#ffb000"), false)
	for tot_face: Array in [
		["TotemSignW", Vector3(-3.294, 2.76, 1.16), Vector3(0.0, -90.0, 0.0)],
		["TotemSignE", Vector3(-2.666, 2.76, 1.16), Vector3(0.0, 90.0, 0.0)],
		["TotemSignF", Vector3(-2.98, 2.76, 1.474), Vector3.ZERO],
		["TotemSignB", Vector3(-2.98, 2.76, 0.846), Vector3(0.0, 180.0, 0.0)],
	]:
		_add_flush_sign_labels(shelter, str(tot_face[0]), tot_face[1] as Vector3, tot_face[2] as Vector3, 0.44, 0.44, "A", "АВТОБУС", Color("#ffb000"), true)

	# Warm Shelter Interior & Fascia Illumination (wired to facility_mw brownout loop)
	var sh_lt: OmniLight3D = OmniLight3D.new()
	sh_lt.name = "ShelterBulbOmni"
	sh_lt.position = Vector3(0.0, 2.34, 0.18)
	sh_lt.light_color = Color("#ff9e3b")
	sh_lt.light_energy = 7.5
	sh_lt.omni_range = 12.0
	sh_lt.omni_attenuation = 1.35
	sh_lt.shadow_enabled = false
	sh_lt.light_volumetric_fog_energy = 0.55
	sh_lt.distance_fade_enabled = true
	sh_lt.distance_fade_begin = 240.0
	sh_lt.distance_fade_length = 50.0
	shelter.add_child(sh_lt)
	_facility_lights.append({"light": sh_lt, "base": 7.5})

	var sh_fascia_lt: OmniLight3D = OmniLight3D.new()
	sh_fascia_lt.name = "ShelterFasciaLight"
	sh_fascia_lt.position = Vector3(-0.35, 2.58, 1.98)
	sh_fascia_lt.light_color = Color("#ffb45c")
	sh_fascia_lt.light_energy = 4.5
	sh_fascia_lt.omni_range = 6.4
	sh_fascia_lt.omni_attenuation = 1.40
	sh_fascia_lt.shadow_enabled = false
	sh_fascia_lt.light_volumetric_fog_energy = 0.18
	sh_fascia_lt.distance_fade_enabled = true
	sh_fascia_lt.distance_fade_begin = 240.0
	sh_fascia_lt.distance_fade_length = 50.0
	shelter.add_child(sh_fascia_lt)
	_facility_lights.append({"light": sh_fascia_lt, "base": 4.5})

	# Analytical Jolt Collision Proxies (trimesh=0)
	var sh_xf: Transform3D = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(b_yaw), 0.0)), b_pos)
	var sh_rot: Vector3 = Vector3(0.0, b_yaw, 0.0)
	_add_box_proxy("ShelterSlabProxy", Vector3(4.90, 0.24, 2.80), sh_xf * Vector3(0.0, 0.02, -0.02), sh_rot)
	_add_box_proxy("ShelterBackWallProxy", Vector3(4.52, 2.60, 0.24), sh_xf * Vector3(0.0, 1.40, -1.08), sh_rot)
	_add_box_proxy("ShelterSideWProxy", Vector3(0.24, 2.60, 2.18), sh_xf * Vector3(-2.18, 1.40, -0.08), sh_rot)
	_add_box_proxy("ShelterSideEProxy", Vector3(0.24, 2.60, 2.18), sh_xf * Vector3(2.18, 1.40, -0.08), sh_rot)
	_add_box_proxy("ShelterBenchProxy", Vector3(3.20, 0.72, 0.62), sh_xf * Vector3(0.0, 0.54, -0.62), sh_rot)
	_add_box_proxy("ShelterTotemProxy", Vector3(0.62, 3.12, 0.62), sh_xf * Vector3(-2.98, 1.56, 1.16), sh_rot)

	# Hazard Bend Chevron Posts along outer S-curve (d = 355..435m)
	for ci: int in range(6):
		var cd_ch: float = 355.0 + float(ci) * 16.0
		var sch: Dictionary = _sample_curve_frame(cd_ch)
		var cp_raw: Vector3 = (sch["pos"] as Vector3) - (sch["right"] as Vector3) * 4.55
		var cp: Vector3 = Vector3(cp_raw.x, sample_terrain_y(cp_raw.x, cp_raw.z), cp_raw.z)
		var cf: Vector3 = sch["fwd"] as Vector3
		var cyaw: float = rad_to_deg(atan2(-cf.x, -cf.z))
		_add_box(l_root, "BendPost_%d" % ci, Vector3(0.10, 1.35, 0.10), cp + Vector3(0.0, 0.65, 0.0), mat_steel, Vector3(0.0, cyaw, 0.0))
		_add_box(l_root, "BendChevron_%d" % ci, Vector3(0.58, 0.42, 0.08), cp + Vector3(0.0, 1.18, 0.0), mat_chevron, Vector3(0.0, cyaw, 0.0))

	# 3. Clearing Approach W-Beam Guardrails & Soviet Roadside Archway (d = 562..616m)
	for side_g: float in [-1.0, 1.0]:
		for gi: int in range(11):
			var dg: float = 556.0 + float(gi) * 6.0
			var sg: Dictionary = _sample_curve_frame(dg)
			var gp_raw: Vector3 = (sg["pos"] as Vector3) + (sg["right"] as Vector3) * (side_g * 4.95)
			var gp: Vector3 = Vector3(gp_raw.x, maxf(GRADE_Y, sample_terrain_y(gp_raw.x, gp_raw.z)), gp_raw.z)
			var gf: Vector3 = sg["fwd"] as Vector3
			var gyaw: float = rad_to_deg(atan2(gf.x, gf.z))
			_add_box(l_root, "GuardPost_%d_%d" % [int(side_g), gi], Vector3(0.12, 0.92, 0.12), gp + Vector3(0.0, 0.45, 0.0), mat_steel, Vector3(0.0, gyaw, 0.0))
			if gi < 10:
				var sg_n: Dictionary = _sample_curve_frame(dg + 6.0)
				var gp_n_raw: Vector3 = (sg_n["pos"] as Vector3) + (sg_n["right"] as Vector3) * (side_g * 4.95)
				var gp_n: Vector3 = Vector3(gp_n_raw.x, maxf(GRADE_Y, sample_terrain_y(gp_n_raw.x, gp_n_raw.z)), gp_n_raw.z)
				var gmid: Vector3 = (gp + gp_n) * 0.5
				var gdir: Vector3 = gp_n - gp
				_add_box(l_root, "GuardRail_%d_%d" % [int(side_g), gi], Vector3(0.09, 0.28, gdir.length() + 0.15), gmid + Vector3(0.0, 0.70, 0.0), mat_rust, Vector3(0.0, rad_to_deg(atan2(gdir.x, gdir.z)), 0.0))

	# Roadside Propaganda Billboard before KPP-1 Clearing (d = 550m, South shoulder facing West approaching player)
	var s_prop: Dictionary = _sample_curve_frame(550.0)
	var pp_raw: Vector3 = (s_prop["pos"] as Vector3) + (s_prop["right"] as Vector3) * 6.80
	var pp: Vector3 = Vector3(pp_raw.x, sample_terrain_y(pp_raw.x, pp_raw.z), pp_raw.z)
	var pf: Vector3 = s_prop["fwd"] as Vector3
	var pyaw: float = rad_to_deg(atan2(-pf.x, -pf.z))
	_add_box(l_root, "ClearingSignPostL", Vector3(0.18, 3.76, 0.18), pp + (s_prop["right"] as Vector3) * 1.4 + pf * 0.130 + Vector3(0.0, 1.88, 0.0), mat_steel, Vector3(0.0, pyaw, 0.0))
	_add_box(l_root, "ClearingSignPostR", Vector3(0.18, 3.76, 0.18), pp - (s_prop["right"] as Vector3) * 1.4 + pf * 0.130 + Vector3(0.0, 1.88, 0.0), mat_steel, Vector3(0.0, pyaw, 0.0))
	_add_box(l_root, "ClearingSignBraceTop", Vector3(3.10, 0.10, 0.08), pp + pf * 0.070 + Vector3(0.0, 3.55, 0.0), mat_steel, Vector3(0.0, pyaw, 0.0))
	_add_box(l_root, "ClearingSignBraceBot", Vector3(3.10, 0.10, 0.08), pp + pf * 0.070 + Vector3(0.0, 2.65, 0.0), mat_steel, Vector3(0.0, pyaw, 0.0))
	_add_box(l_root, "ClearingSignRedStrip", Vector3(3.66, 0.16, 0.08), pp + Vector3(0.0, 3.85, 0.0), mat_red, Vector3(0.0, pyaw, 0.0))
	_add_plaque(l_root, "ClearingPropagandaSign", pp + Vector3(0.0, 3.10, 0.0), Vector3(0.0, pyaw, 0.0), 3.60, 1.30, "POWER PLANT (NPP-4) • KPP-1 AHEAD", "МИРНЫЙ АТОМ — НА СЛУЖБУ КОММУНИЗМУ!\nКПП-1 • 100 М • СНИЗИТЬ СКОРОСТЬ", Color("#ffb000"))
	var cs_lt: OmniLight3D = OmniLight3D.new()
	cs_lt.name = "ClearingSignGlow"
	cs_lt.position = pp - pf * 1.1 + Vector3(0.0, 3.35, 0.0)
	cs_lt.light_color = Color("#ffab52")
	cs_lt.light_energy = 3.2
	cs_lt.omni_range = 7.5
	cs_lt.shadow_enabled = false
	cs_lt.distance_fade_enabled = true
	cs_lt.distance_fade_begin = 240.0
	cs_lt.distance_fade_length = 50.0
	l_root.add_child(cs_lt)
	_facility_lights.append({"light": cs_lt, "base": 3.2})

	# 4. Outer District Highway Junction Signposts (POI Loops & Blocked Tunnel advance warning; AZS/WH replaced by SovietRoadSigns3D)
	var signs: Array[Array] = [
		["SouthPOIStartSign", Vector3(-412.0, GRADE_Y, 16.0), Vector3(0.0, 125.0, 0.0), "SOUTH TAIGA LOOP", "ЮЖНАЯ ПЕТЛЯ ТАЙГИ • ОБЪЕЗД 1.1 КМ"],
		["SouthPOIPadSign", SOUTH_POI_CENTER + Vector3(0.0, 0.0, 16.5), Vector3(0.0, 180.0, 0.0), "SECTOR 84 SOUTH POST", "ПЛОЩАДКА №2 • ОЖИДАНИЕ СТРОЙКИ"],
		["NorthPOIPadSign", NORTH_POI_CENTER + Vector3(0.0, 0.0, -16.5), Vector3.ZERO, "NORTH RIDGE OUTPOST", "СЕВЕРНЫЙ ХРЕБЕТ • ГЕОРАЗВЕДКА"],
		["TunnelAdvanceSign", Vector3(-1395.0, GRADE_Y, -108.0), Vector3(0.0, 88.0, 0.0), "TUNNEL No. 4  250M ->", "ТОННЕЛЬ №4 • 250 М • ДВИЖЕНИЕ ЗАПРЕЩЕНО"],
	]
	for sg_spec: Array in signs:
		var sname: String = str(sg_spec[0])
		var spos: Vector3 = sg_spec[1] as Vector3
		var srot: Vector3 = sg_spec[2] as Vector3
		_add_box(l_root, sname + "_Post", Vector3(0.14, 2.35, 0.14), spos + Vector3(0.0, 1.15, 0.0), mat_rust, srot)
		_add_plaque(l_root, sname, spos + Vector3(0.0, 2.15, 0.0), srot, 2.45, 0.96, str(sg_spec[3]), str(sg_spec[4]), Color("#ffb000"))
		if sname == "SouthPOIPadSign" or sname == "NorthPOIPadSign":
			var fwd_s: Vector3 = Basis.from_euler(Vector3(0.0, deg_to_rad(srot.y), 0.0)) * Vector3(0.0, 0.0, 1.0)
			var p_lt: OmniLight3D = OmniLight3D.new()
			p_lt.name = sname + "_Glow"
			p_lt.position = spos + fwd_s * 1.15 + Vector3(0.0, 2.55, 0.0)
			p_lt.light_color = Color("#ffbe72")
			p_lt.light_energy = 2.8
			p_lt.omni_range = 6.5
			p_lt.shadow_enabled = false
			p_lt.distance_fade_enabled = true
			p_lt.distance_fade_begin = 220.0
			p_lt.distance_fade_length = 45.0
			l_root.add_child(p_lt)
			_facility_lights.append({"light": p_lt, "base": 2.8})

	# 5. Sparse Dim Highway CAD Sodium Lamps along Western Mountain Approach & POI Clearings
	#    Uses the exact same 73-part CAD telegraph pole + 32-part arched RKU-01 sodium lamp arm GLBs (zero BoxMesh sticks!)
	var ext_lamp_pts: Array[Array] = [
		[Vector3(-1040.0, GRADE_Y, -106.0), Vector3(-1040.0, GRADE_Y, -118.0)],
		[Vector3(-1350.0, GRADE_Y, -114.0), Vector3(-1350.0, GRADE_Y, -124.0)],
		[Vector3(-1560.0, GRADE_Y, -105.0), Vector3(-1560.0, GRADE_Y, -114.0)],
		[SOUTH_POI_CENTER + Vector3(14.0, 0.0, 12.0), SOUTH_POI_CENTER],
		[NORTH_POI_CENTER + Vector3(-14.0, 0.0, -12.0), NORTH_POI_CENTER],
	]
	var ext_pole_xfs: Array[Transform3D] = []
	var ext_arm_xfs: Array[Transform3D] = []
	var ext_cone_mesh: ArrayMesh = _build_beam_frustum_mesh(0.24, 4.5, 8.2, 18)
	for eli: int in range(ext_lamp_pts.size()):
		var lp_base: Vector3 = ext_lamp_pts[eli][0] as Vector3
		var lp_aim: Vector3 = ext_lamp_pts[eli][1] as Vector3
		var to_aim: Vector3 = lp_aim - lp_base
		to_aim.y = 0.0
		var aim_dir: Vector3 = to_aim.normalized() if to_aim.length_squared() > 0.001 else Vector3(0.0, 0.0, 1.0)
		var ext_yaw: float = atan2(aim_dir.x, aim_dir.z)
		var ext_y: float = sample_terrain_y(lp_base.x, lp_base.z) - 0.12
		var ext_pole_xf: Transform3D = Transform3D(Basis.from_euler(Vector3(0.0, ext_yaw, 0.0)), Vector3(lp_base.x, ext_y, lp_base.z))
		var ext_arm_xf: Transform3D = ext_pole_xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 5.65, 0.0))
		var ext_emit_pos: Vector3 = ext_arm_xf * Vector3(0.0, 0.14, 2.27)
		ext_pole_xfs.append(ext_pole_xf)
		ext_arm_xfs.append(ext_arm_xf)

		var el_spot: SpotLight3D = SpotLight3D.new()
		el_spot.name = "ExtHighwaySpot_%d" % eli
		el_spot.light_color = Color("#e89038")
		el_spot.light_energy = 16.5
		el_spot.light_volumetric_fog_energy = 2.6
		el_spot.spot_range = 32.0
		el_spot.spot_angle = 66.0
		el_spot.spot_attenuation = 1.15
		el_spot.shadow_enabled = false
		el_spot.distance_fade_enabled = true
		el_spot.distance_fade_begin = 260.0
		el_spot.distance_fade_length = 60.0
		l_root.add_child(el_spot)
		el_spot.look_at_from_position(ext_emit_pos, lp_aim, Vector3.UP)
		_facility_lights.append({"light": el_spot, "base": 16.5})

		var ext_cone: MeshInstance3D = MeshInstance3D.new()
		ext_cone.name = "ExtHighwayBeamCone_%d" % eli
		ext_cone.mesh = ext_cone_mesh
		ext_cone.material_override = _steady_cone_mat
		ext_cone.transform = el_spot.transform
		ext_cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l_root.add_child(ext_cone)
		_steady_cone_meshes.append(ext_cone)

	var ext_pole_slots: Dictionary = {
		"pole_wood": _mat_pole_wood,
		"crossarm_wood": _mat_crossarm_wood,
		"concrete_dark": mat_conc,
		"forged_steel": mat_steel,
		"rusted_iron": _mat_cad_rust,
		"porcelain_aged": _mat_porcelain_aged,
		"snow_cap": _mat_shelter_snow,
	}
	_spawn_batched_glb_multimesh(l_root, "ExtHighwayPolesCAD_MM", PATH_TELEGRAPH_POLE_GLB, ext_pole_xfs, ext_pole_slots, false, 340.0)

	var mat_ext_lens: StandardMaterial3D = StandardMaterial3D.new()
	mat_ext_lens.albedo_color = Color("#ffbc62")
	mat_ext_lens.emission_enabled = true
	mat_ext_lens.emission = Color("#ff9e3b")
	mat_ext_lens.emission_energy_multiplier = 2.0
	_owned_materials.append(mat_ext_lens)

	var ext_arm_slots: Dictionary = {
		"forged_steel": mat_steel,
		"rusted_iron": _mat_cad_rust,
		"lamp_lens": mat_ext_lens,
		"snow_cap": _mat_shelter_snow,
	}
	_spawn_batched_glb_multimesh(l_root, "ExtHighwayLampArmsCAD_MM", PATH_LAMP_ARM_GLB, ext_arm_xfs, ext_arm_slots, false, 320.0)


func _build_forest_mist_banks() -> void:
	## Ground-hugging Godot 4.7 FogVolume drift banks (Y = GRADE_Y + 0.1..2.6m) replacing floating
	## particle billboards so Lada headlights and sodium streetlamps carve real volumetric shafts!
	if DisplayServer.get_name() == "headless":
		return

	_fog_volume_noise_3d = _build_procedural_3d_drift_noise()

	_fog_volume_mat = FogMaterial.new()
	_fog_volume_mat.density = 0.145
	_fog_volume_mat.albedo = Color("#6383a8")
	_fog_volume_mat.emission = Color.BLACK
	_fog_volume_mat.height_falloff = 0.85
	_fog_volume_mat.edge_fade = 0.45
	_fog_volume_mat.density_texture = _fog_volume_noise_3d
	_owned_materials.append(_fog_volume_mat)

	var mist_root: Node3D = Node3D.new()
	mist_root.name = "ForestGroundFogVolumes"
	add_child(mist_root)

	# Low, wide elliptical freezing fog pockets hugging forest floor Y = GRADE_Y + 0.0m..3.5m (10 well-spaced non-overlapping banks)
	var bank_specs: Array[Array] = [
		[45.0,  Vector3(48.0, 3.25, 44.0)], # Deep western pine dip
		[125.0, Vector3(50.0, 3.35, 46.0)], # First culvert drainage dip
		[222.0, Vector3(52.0, 3.25, 46.0)], # Birch/pine understory close-up pocket
		[305.0, Vector3(54.0, 3.40, 48.0)], # Pine tunnel hollow
		[372.0, Vector3(54.0, 3.40, 48.0)], # Clearing / Lada headlight mist pocket
		[435.0, Vector3(54.0, 3.45, 48.0)], # S-bend hollow ahead of Lada high-beams
		[498.0, Vector3(56.0, 3.55, 50.0)], # Dir_KPPFinal_EB illuminated sign corridor
		[558.0, Vector3(50.0, 3.30, 46.0)], # Thinning clearing hollow
	]
	for bi: int in range(bank_specs.size()):
		var sb: Dictionary = _sample_curve_frame(float(bank_specs[bi][0]))
		var bp: Vector3 = sb["pos"] as Vector3
		var fsz: Vector3 = bank_specs[bi][1] as Vector3
		var fv: FogVolume = FogVolume.new()
		fv.name = "ForestDriftFogVolume_%d" % bi
		fv.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
		fv.size = fsz
		var base_pos: Vector3 = Vector3(bp.x, GRADE_Y + 1.55, bp.z)
		fv.position = base_pos
		fv.material = _fog_volume_mat
		mist_root.add_child(fv)
		_fog_volumes.append(fv)
		_fog_volume_base_pos.append(base_pos)

	# 2 additional localized freezing mist pockets along western highway toward Tunnel No. 4
	for wp_spec: Array in [
		[Vector3(-995.0, GRADE_Y + 1.55, -106.0), Vector3(58.0, 3.35, 50.0)],
		[Vector3(-1315.0, GRADE_Y + 1.55, -124.0), Vector3(58.0, 3.35, 50.0)],
	]:
		var wfv: FogVolume = FogVolume.new()
		wfv.name = "WestHollowMistVolume_%d" % _fog_volumes.size()
		wfv.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
		wfv.size = wp_spec[1] as Vector3
		var wb: Vector3 = wp_spec[0] as Vector3
		wfv.position = wb
		wfv.material = _fog_volume_mat
		mist_root.add_child(wfv)
		_fog_volumes.append(wfv)
		_fog_volume_base_pos.append(wb)


static func _build_procedural_3d_drift_noise() -> ImageTexture3D:
	## Deterministic synchronous 32x16x32 seamless 3D wispy ground-drift noise for FogMaterial.density_texture.
	var sx: int = 32
	var sy: int = 16
	var sz: int = 32
	var slices: Array[Image] = []
	for iz: int in range(sz):
		var img: Image = Image.create(sx, sy, false, Image.FORMAT_L8)
		var fz: float = (float(iz) / float(sz)) * TAU
		for iy: int in range(sy):
			var vy: float = float(iy) / float(sy - 1)
			# Denser low hugging snow surface (vy = 0..0.45), softly feathering out toward top (vy = 1.0)
			var h_prof: float = clampf(1.0 - pow(vy, 1.35) * 0.82, 0.12, 1.0)
			for ix: int in range(sx):
				var fx: float = (float(ix) / float(sx)) * TAU
				var w1: float = 0.5 + 0.5 * sin(fx * 2.0 + cos(fz * 2.0 + vy * 2.4) * 1.3)
				var w2: float = 0.5 + 0.5 * cos(fz * 3.0 - sin(fx * 2.0 - fz) * 1.1 + vy * 3.1)
				var w3: float = 0.5 + 0.5 * sin(fx * 4.0 + fz * 3.0 + 1.2)
				var d: float = clampf((w1 * 0.52 + w2 * 0.33 + w3 * 0.15) * h_prof, 0.05, 1.0)
				img.set_pixel(ix, iy, Color(d, d, d, 1.0))
		slices.append(img)
	var tex3d: ImageTexture3D = ImageTexture3D.new()
	tex3d.create(Image.FORMAT_L8, sx, sy, sz, false, slices)
	return tex3d


func _spawn_batched_glb_multimesh(
	parent: Node3D,
	batch_name: String,
	glb_path: String,
	transforms: Array[Transform3D],
	slot_map: Dictionary,
	cast_shadow_on: bool = false,
	vis_range_end: float = 0.0
) -> void:
	if transforms.is_empty() or not ResourceLoader.exists(glb_path):
		return
	var ps: PackedScene = load(glb_path) as PackedScene
	if ps == null:
		return
	var tmp: Node3D = ps.instantiate() as Node3D
	if tmp == null:
		return
	var mesh_entries: Array[Dictionary] = []
	_collect_glb_mesh_entries(tmp, Transform3D.IDENTITY, mesh_entries)

	# Spatially chunk roadside MultiMesh batches into 128m x 128m centroid-anchored cells so
	# poles/lamps/stakes/fences NEVER pop out at the far ends of the 1km highway AND frustum-cull cleanly!
	var chunk_buckets: Dictionary = {}
	if vis_range_end > 0.0 and transforms.size() > 1:
		for xf: Transform3D in transforms:
			var cx: int = int(floor(xf.origin.x / 128.0))
			var cz: int = int(floor(xf.origin.z / 128.0))
			var ckey: String = "%d_%d" % [cx, cz]
			if not chunk_buckets.has(ckey):
				var arr: Array[Transform3D] = []
				chunk_buckets[ckey] = arr
			(chunk_buckets[ckey] as Array[Transform3D]).append(xf)
	else:
		chunk_buckets["all"] = transforms

	var effective_vis_end: float = maxf(vis_range_end, 340.0) if vis_range_end > 0.0 else 0.0
	for ckey_v: Variant in chunk_buckets.keys():
		var ctag: String = str(ckey_v).replace("-", "m")
		var cell_xfs: Array[Transform3D] = chunk_buckets[ckey_v] as Array[Transform3D]
		var centroid: Vector3 = Vector3.ZERO
		for cxf: Transform3D in cell_xfs:
			centroid += cxf.origin
		centroid /= float(cell_xfs.size())
		for ei: int in range(mesh_entries.size()):
			var entry: Dictionary = mesh_entries[ei]
			var mesh_res: Mesh = entry["mesh"] as Mesh
			var rel_xf: Transform3D = entry["xf"] as Transform3D
			var mat_name: String = str(entry["mat_name"]).to_lower()
			var mat_ovr: Material = null
			for k_var: Variant in slot_map.keys():
				var ks: String = str(k_var).to_lower()
				if mat_name == ks or mat_name.contains(ks):
					mat_ovr = slot_map[k_var] as Material
					break
			if mat_ovr == null:
				mat_ovr = entry["orig_mat"] as Material
			var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
			mmi.name = "%s_%s_%d" % [batch_name, ctag, ei]
			mmi.position = centroid
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow_on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if effective_vis_end > 0.0:
				mmi.visibility_range_end = effective_vis_end
				mmi.visibility_range_end_margin = 45.0
				mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			var mm: MultiMesh = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh_res
			mm.instance_count = cell_xfs.size()
			for ti: int in range(cell_xfs.size()):
				var local_t: Transform3D = cell_xfs[ti] * rel_xf
				local_t.origin -= centroid
				mm.set_instance_transform(ti, local_t)
			mmi.multimesh = mm
			if mat_ovr != null:
				mmi.material_override = mat_ovr
			parent.add_child(mmi)
	tmp.free()


func _collect_glb_mesh_entries(node: Node, acc_xf: Transform3D, out: Array[Dictionary]) -> void:
	var cur_xf: Transform3D = acc_xf
	if node is Node3D:
		cur_xf = acc_xf * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var orig_m: Material = mi.mesh.surface_get_material(0) if mi.mesh.get_surface_count() > 0 else null
			var mname: String = orig_m.resource_name if orig_m != null else mi.name
			out.append({"mesh": mi.mesh, "xf": cur_xf, "mat_name": mname, "orig_mat": orig_m})
	for ch: Node in node.get_children():
		_collect_glb_mesh_entries(ch, cur_xf, out)


func _make_pbr_std(
	m_name: String,
	diff_p: String,
	nor_p: String,
	arm_p: String,
	tint: Color,
	uv_sc: Vector3,
	met: float,
	rgh: float,
	nor_scale: float = 1.0
) -> StandardMaterial3D:
	var m: StandardMaterial3D = _make_std(m_name, tint, met, rgh)
	m.uv1_scale = uv_sc
	if not diff_p.is_empty() and ResourceLoader.exists(diff_p):
		var td: Texture2D = load(diff_p) as Texture2D
		if td != null:
			m.albedo_texture = td
			_owned_textures.append(td)
	if not nor_p.is_empty() and ResourceLoader.exists(nor_p):
		var tn: Texture2D = load(nor_p) as Texture2D
		if tn != null:
			m.normal_enabled = true
			m.normal_texture = tn
			m.normal_scale = nor_scale
			_owned_textures.append(tn)
	if not arm_p.is_empty() and ResourceLoader.exists(arm_p):
		var ta: Texture2D = load(arm_p) as Texture2D
		if ta != null:
			m.ao_enabled = true
			m.ao_texture = ta
			m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			m.roughness_texture = ta
			m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
			_owned_textures.append(ta)
	return m


func _spawn_multimesh_transforms(parent: Node3D, mm_name: String, mesh: Mesh, mat: Material, xfs: Array[Transform3D], local_off: Vector3, cast_sh: bool) -> void:
	if xfs.is_empty():
		return
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	var off_xf: Transform3D = Transform3D(Basis.IDENTITY, local_off)
	for i: int in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i] * off_xf)
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)


func _add_box(parent: Node3D, m_name: String, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _apply_slot_materials(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				var sname: String = smat.resource_name.to_lower() if smat != null else mi.name.to_lower()
				for k_var: Variant in slot_map.keys():
					var ks: String = str(k_var).to_lower()
					if sname == ks or sname.contains(ks):
						mi.set_surface_override_material(si, slot_map[k_var] as Material)
						break
	for ch: Node in node.get_children():
		_apply_slot_materials(ch, slot_map)


func _add_flush_sign_labels(
	parent: Node3D,
	s_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	pw: float,
	ph: float,
	title_txt: String,
	sub_txt: String,
	col: Color,
	use_kremlin: bool
) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = s_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	var t_lines: PackedStringArray = title_txt.split("\n")
	var max_t_len: int = 1
	for tl: String in t_lines:
		max_t_len = maxi(max_t_len, tl.length())

	var lbl: Label3D = Label3D.new()
	lbl.name = "TitleLabel"
	lbl.text = title_txt
	lbl.font = _get_eng_font() if use_kremlin else _get_cyr_font()
	lbl.font_size = 38
	var t_px: float = 26.0 if use_kremlin else 20.0
	lbl.pixel_size = clampf((pw * 0.86) / maxf(float(max_t_len) * t_px, 1.0), 0.0005, ph * 0.0085)
	lbl.modulate = col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#080a09")
	lbl.shaded = true
	lbl.position = Vector3(0.0, ph * 0.20 if not sub_txt.is_empty() else 0.0, 0.0)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var s_lines: PackedStringArray = sub_txt.split("\n")
		var max_s_len: int = 1
		for sl: String in s_lines:
			max_s_len = maxi(max_s_len, sl.length())
		var sub: Label3D = Label3D.new()
		sub.name = "SubLabel"
		sub.text = sub_txt
		sub.font = _get_cyr_font()
		sub.font_size = 26
		var fit_s_w: float = (pw * 0.88) / maxf(float(max_s_len) * 16.0, 1.0)
		var fit_s_h: float = (ph * 0.44) / maxf(float(s_lines.size()) * 32.0, 1.0)
		sub.pixel_size = clampf(minf(ph * 0.0068, minf(fit_s_w, fit_s_h)), 0.0004, 0.008)
		sub.modulate = Color("#e6dec3")
		sub.outline_size = 2
		sub.outline_modulate = Color("#080a09")
		sub.shaded = true
		sub.position = Vector3(0.0, -ph * 0.18, 0.0)
		root.add_child(sub)

	return root


func _add_plaque(parent: Node3D, p_name: String, pos: Vector3, rot_deg: Vector3, pw: float, ph: float, title_txt: String, sub_txt: String, col: Color) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = p_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	var mat_pad: Material = _shared_mats.get("plaque_pad", _mat_wire) as Material
	var mat_steel: Material = _shared_mats.get("forged_steel", _mat_wire) as Material
	_add_box(root, "BackingPlate", Vector3(pw, ph, 0.05), Vector3.ZERO, mat_pad)
	_add_box(root, "FrameTop", Vector3(pw + 0.06, 0.04, 0.06), Vector3(0.0, ph * 0.5, 0.0), mat_steel)
	_add_box(root, "FrameBot", Vector3(pw + 0.06, 0.04, 0.06), Vector3(0.0, -ph * 0.5, 0.0), mat_steel)

	var t_lines: PackedStringArray = title_txt.split("\n")
	var max_t_len: int = 1
	for tl: String in t_lines:
		max_t_len = maxi(max_t_len, tl.length())

	var lbl: Label3D = Label3D.new()
	lbl.name = "TitleLabel"
	lbl.text = title_txt
	lbl.font = _get_eng_font()
	lbl.font_size = 38
	lbl.pixel_size = clampf((pw * 0.86) / maxf(float(max_t_len) * 26.0, 1.0), 0.0008, ph * 0.0085)
	lbl.modulate = col
	lbl.outline_size = 3
	lbl.outline_modulate = Color("#080a09")
	lbl.shaded = true
	lbl.position = Vector3(0.0, ph * 0.18, 0.032)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var s_lines: PackedStringArray = sub_txt.split("\n")
		var max_s_len: int = 1
		for sl: String in s_lines:
			max_s_len = maxi(max_s_len, sl.length())
		var sub: Label3D = Label3D.new()
		sub.name = "SubLabel"
		sub.text = sub_txt
		sub.font = _get_cyr_font()
		sub.font_size = 26
		sub.pixel_size = clampf((pw * 0.86) / maxf(float(max_s_len) * 16.0, 1.0), 0.0007, ph * 0.0068)
		sub.modulate = Color("#e6dec3")
		sub.outline_size = 2
		sub.outline_modulate = Color("#080a09")
		sub.shaded = true
		sub.position = Vector3(0.0, -ph * 0.18, 0.032)
		root.add_child(sub)

	return root


func _add_box_proxy(p_name: String, size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = pos
	cs.rotation_degrees = rot_deg
	_static_body.add_child(cs)
	_proxy_count += 1


func _get_eng_font() -> Font:
	if _eng_font == null and ResourceLoader.exists(PATH_KREMLIN_FONT):
		_eng_font = load(PATH_KREMLIN_FONT) as Font
	if _eng_font == null:
		return _get_cyr_font()
	return _eng_font


func _get_cyr_font() -> SystemFont:
	if _cyr_font == null:
		_cyr_font = SystemFont.new()
		_cyr_font.font_names = PackedStringArray(["Consolas", "Courier New", "Liberation Mono", "DejaVu Sans Mono"])
	return _cyr_font


func _make_std(m_name: String, col: Color, met: float, rgh: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = col
	m.metallic = met
	m.roughness = rgh
	_owned_materials.append(m)
	return m


func _smoothstep_f(e0: float, e1: float, x: float) -> float:
	var t: float = clampf((x - e0) / maxf(e1 - e0, 0.0001), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _build_beam_frustum_mesh(r0: float, r1: float, length: float, segs: int = 18) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step_ang: float = TAU / float(segs)
	var slope: float = (r1 - r0) / maxf(length, 0.001)
	for i: int in range(segs):
		var a0: float = float(i) * step_ang
		var a1: float = float(i + 1) * step_ang
		var u0: float = float(i) / float(segs)
		var u1: float = float(i + 1) / float(segs)
		var c0: float = cos(a0)
		var s0: float = sin(a0)
		var c1: float = cos(a1)
		var s1: float = sin(a1)
		var p00: Vector3 = Vector3(c0 * r0, s0 * r0, 0.0)
		var p10: Vector3 = Vector3(c1 * r0, s1 * r0, 0.0)
		var p11: Vector3 = Vector3(c1 * r1, s1 * r1, -length)
		var p01: Vector3 = Vector3(c0 * r1, s0 * r1, -length)
		var n0: Vector3 = Vector3(c0, s0, slope).normalized()
		var n1: Vector3 = Vector3(c1, s1, slope).normalized()
		var ref_n: Vector3 = (n0 + n1).normalized()
		if (p10 - p00).cross(p11 - p00).dot(ref_n) > 0.0:
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)
			st.set_normal(n1); st.set_uv(Vector2(u1, 0.0)); st.add_vertex(p10)
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n0); st.set_uv(Vector2(u0, 1.0)); st.add_vertex(p01)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)
		else:
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n1); st.set_uv(Vector2(u1, 0.0)); st.add_vertex(p10)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)
			st.set_normal(n0); st.set_uv(Vector2(u0, 1.0)); st.add_vertex(p01)
	return st.commit()
