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

const PATH_ROAD_SHADER: String = "res://modules/exterior/shaders/forest_gravel_road.gdshader"
const PATH_SNOW_TERRAIN_SHADER: String = "res://modules/exterior/shaders/siberian_winter_snow.gdshader"
const PATH_FOLIAGE_SHADER: String = "res://modules/exterior/shaders/siberian_pine_foliage.gdshader"
const PATH_BEAM_CONE_SHADER: String = "res://modules/exterior/shaders/searchlight_beam_cone.gdshader"
const PATH_STEAM_SHADER: String = "res://modules/turbine_hall/shaders/steam_plume_soft.gdshader"
const PATH_NOISE_TEX: String = "res://modules/turbine_hall/materials/wet_floor_puddle_noise_512.png"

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

const PATH_BOUGH_DIFF: String = "res://assets/materials/exterior/foliage/siberian_pine_bough_albedo.png"
const PATH_BOUGH_NOR: String = "res://assets/materials/exterior/foliage/siberian_pine_bough_nor_gl.png"
const PATH_BOUGH_ARM: String = "res://assets/materials/exterior/foliage/siberian_pine_bough_arm.png"

const PATH_PINE_TALL_GLB: String = "res://assets/models/exterior/siberian_pine_tall.glb"
const PATH_PINE_DENSE_GLB: String = "res://assets/models/exterior/siberian_pine_dense.glb"
const PATH_PINE_SAPLING_GLB: String = "res://assets/models/exterior/siberian_pine_sapling.glb"
const PATH_BUS_SHELTER_GLB: String = "res://assets/models/exterior/soviet_forestry_bus_shelter.glb"

const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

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
var _mat_snow_terrain: ShaderMaterial = null
var _mat_bark: StandardMaterial3D = null
var _mat_pine_foliage: ShaderMaterial = null
var _mat_pole_wood: StandardMaterial3D = null
var _mat_stump_wood: StandardMaterial3D = null
var _mat_bench_wood: StandardMaterial3D = null
var _mat_shelter_snow: StandardMaterial3D = null
var _mat_wire: StandardMaterial3D = null
var _mat_boulder: StandardMaterial3D = null
var _mat_mist_shader: ShaderMaterial = null
var _mist_particles: Array[GPUParticles3D] = []
var _shelter_xz: Vector2 = Vector2(-515.0, -52.0)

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
	for gp: GPUParticles3D in _mist_particles:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.process_material = null
			gp.draw_pass_1 = null
	_mist_particles.clear()

	if _mist_shader_mat_valid():
		_mat_mist_shader.set_shader_parameter("billow_tex", null)
	_mat_mist_shader = null

	if _mat_road != null:
		_mat_road.set_shader_parameter("albedo_tex", null)
		_mat_road.set_shader_parameter("normal_tex", null)
		_mat_road.set_shader_parameter("arm_tex", null)
		_mat_road.set_shader_parameter("noise_tex", null)
	_mat_road = null

	if _mat_bark != null:
		_mat_bark.albedo_texture = null
		_mat_bark.normal_texture = null
		_mat_bark.ao_texture = null
		_mat_bark.roughness_texture = null
	_mat_bark = null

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
	_mat_pine_foliage = null
	if _mat_bench_wood != null:
		_mat_bench_wood.albedo_texture = null
		_mat_bench_wood.normal_texture = null
		_mat_bench_wood.ao_texture = null
		_mat_bench_wood.roughness_texture = null
	_mat_bench_wood = null
	if _mat_shelter_snow != null:
		_mat_shelter_snow.albedo_texture = null
		_mat_shelter_snow.normal_texture = null
		_mat_shelter_snow.ao_texture = null
		_mat_shelter_snow.roughness_texture = null
	_mat_shelter_snow = null
	_mat_pole_wood = null
	_mat_stump_wood = null
	_mat_wire = null
	_mat_boulder = null
	_static_body = null
	_curve = null
	_samples.clear()
	_eng_font = null
	_cyr_font = null


func _mist_shader_mat_valid() -> bool:
	return _mat_mist_shader != null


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
	if _samples.is_empty():
		return 999.0
	var min_d2: float = 1.0e12
	for s: Dictionary in _samples:
		var sp: Vector3 = s["pos"] as Vector3
		var dx: float = pos_xz.x - sp.x
		var dz: float = pos_xz.y - sp.z
		var d2: float = dx * dx + dz * dz
		if d2 < min_d2:
			min_d2 = d2
	return sqrt(min_d2)


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_collision_proxy_count() -> int:
	return _proxy_count


func update_runtime(facility_mw: float, _is_redline: bool, delta: float) -> void:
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

	if is_instance_valid(_failing_light):
		_failing_light.light_energy = _failing_base_energy * mw_scale * flicker
	if _failing_cone_mat != null:
		_failing_cone_mat.set_shader_parameter("beam_intensity", 0.044 * mw_scale * flicker)
	if is_instance_valid(_failing_cone_mesh):
		_failing_cone_mesh.visible = (mw_scale * flicker) > 0.12
	if _failing_bulb_mat != null:
		_failing_bulb_mat.emission_energy_multiplier = 2.1 * mw_scale * flicker

	if _steady_cone_mat != null:
		_steady_cone_mat.set_shader_parameter("beam_intensity", 0.042 * mw_scale)
	for cm: MeshInstance3D in _steady_cone_meshes:
		if is_instance_valid(cm):
			cm.visible = mw_scale > 0.10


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
	_build_progressively_clearing_pine_forest()
	_build_telegraph_poles_and_lamps()
	_build_roadside_landmarks()
	_build_forest_mist_banks()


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
	_mat_road.set_shader_parameter("gravel_tint", Color(0.28, 0.26, 0.23, 1.0))
	_mat_road.set_shader_parameter("mud_rut_tint", Color(0.105, 0.092, 0.080, 1.0))
	_mat_road.set_shader_parameter("snow_tint", Color(0.68, 0.75, 0.83, 1.0))
	_mat_road.set_shader_parameter("normal_strength", 1.12)
	_mat_road.set_shader_parameter("puddle_wetness", 0.78)
	_owned_shaders.append(_mat_road)
	_owned_materials.append(_mat_road)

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
	_mat_snow_terrain.set_shader_parameter("tile_macro_m", 13.5)
	_mat_snow_terrain.set_shader_parameter("tile_micro_m", 3.2)
	_mat_snow_terrain.set_shader_parameter("crest_tint", Color(0.78, 0.85, 0.92, 1.0))
	_mat_snow_terrain.set_shader_parameter("hollow_tint", Color(0.45, 0.55, 0.67, 1.0))
	_mat_snow_terrain.set_shader_parameter("normal_strength", 1.32)
	_mat_snow_terrain.set_shader_parameter("sparkle_strength", 0.34)
	_owned_shaders.append(_mat_snow_terrain)
	_owned_materials.append(_mat_snow_terrain)

	_mat_bark = StandardMaterial3D.new()
	_mat_bark.albedo_color = Color("#5a4737")
	_mat_bark.roughness = 0.92
	_mat_bark.metallic = 0.0
	if ResourceLoader.exists(PATH_BARK_DIFF):
		var bd: Texture2D = load(PATH_BARK_DIFF) as Texture2D
		_mat_bark.albedo_texture = bd
		_owned_textures.append(bd)
	if ResourceLoader.exists(PATH_BARK_NOR):
		var bn: Texture2D = load(PATH_BARK_NOR) as Texture2D
		_mat_bark.normal_enabled = true
		_mat_bark.normal_texture = bn
		_mat_bark.normal_scale = 1.35
		_owned_textures.append(bn)
	if ResourceLoader.exists(PATH_BARK_ARM):
		var ba: Texture2D = load(PATH_BARK_ARM) as Texture2D
		_mat_bark.ao_enabled = true
		_mat_bark.ao_texture = ba
		_mat_bark.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		_mat_bark.roughness_texture = ba
		_mat_bark.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		_owned_textures.append(ba)
	_owned_materials.append(_mat_bark)

	_mat_pine_foliage = ShaderMaterial.new()
	if ResourceLoader.exists(PATH_FOLIAGE_SHADER):
		_mat_pine_foliage.shader = load(PATH_FOLIAGE_SHADER) as Shader
	if ResourceLoader.exists(PATH_BOUGH_DIFF):
		var fd: Texture2D = load(PATH_BOUGH_DIFF) as Texture2D
		_mat_pine_foliage.set_shader_parameter("albedo_tex", fd)
		_owned_textures.append(fd)
	if ResourceLoader.exists(PATH_BOUGH_NOR):
		var fn: Texture2D = load(PATH_BOUGH_NOR) as Texture2D
		_mat_pine_foliage.set_shader_parameter("normal_tex", fn)
		_owned_textures.append(fn)
	if ResourceLoader.exists(PATH_BOUGH_ARM):
		var fa: Texture2D = load(PATH_BOUGH_ARM) as Texture2D
		_mat_pine_foliage.set_shader_parameter("arm_tex", fa)
		_owned_textures.append(fa)
	_mat_pine_foliage.set_shader_parameter("alpha_scissor", 0.44)
	_mat_pine_foliage.set_shader_parameter("wind_speed", 1.15)
	_mat_pine_foliage.set_shader_parameter("wind_strength", 0.085)
	_mat_pine_foliage.set_shader_parameter("frost_boost", 1.0)
	_owned_shaders.append(_mat_pine_foliage)
	_owned_materials.append(_mat_pine_foliage)

	_mat_pole_wood = _make_std("ForestTelegraphPoleWood", Color("#261d16"), 0.0, 0.94)
	_mat_stump_wood = _make_std("ForestStumpHeartwood", Color("#4a3826"), 0.0, 0.90)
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

	_mat_wire = _make_std("ForestOverheadCableMat", Color("#17191c"), 0.35, 0.72)
	_mat_boulder = _make_std("ForestMossFrostBoulder", Color("#2d3336"), 0.05, 0.88)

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


func sample_terrain_y(x: float, z: float) -> float:
	var outer_fade: float = _smoothstep_f(-908.0, -882.0, x) * _smoothstep_f(-272.0, -250.0, z) * (1.0 - _smoothstep_f(158.0, 180.0, z))
	var east_fade: float = 1.0 - _smoothstep_f(-212.0, -184.0, x)
	var base_y: float = lerpf(GRADE_Y - 0.046, GRADE_Y - 0.016, outer_fade)

	# Depress strictly under WestApproachHighway pavement (X > -203, Z = -40 +/- 5.15m) so zero snow clips into asphalt/curbs
	var d_hwy_z: float = absf(z - ROAD_JOIN_Z)
	if x > ROAD_JOIN_X - 3.0 and d_hwy_z < 5.60:
		var hwy_x_t: float = _smoothstep_f(ROAD_JOIN_X - 3.0, ROAD_JOIN_X + 0.2, x)
		var hwy_z_t: float = 1.0 - _smoothstep_f(4.80, 5.60, d_hwy_z)
		return lerpf(GRADE_Y - 0.020, GRADE_Y - 0.16, hwy_x_t * hwy_z_t)

	var d_road: float = get_distance_to_road(Vector2(x, z))
	if x > ROAD_JOIN_X:
		d_road = minf(d_road, d_hwy_z)

	# Keep terrain flat at GRADE_Y - 0.020 (4.380m: 2.5cm ABOVE OuterGround_W 4.355m, 3.6-5.6cm BELOW gravel crown!)
	if d_road < 6.40:
		return lerpf(base_y, GRADE_Y - 0.020, outer_fade)

	if outer_fade <= 0.001:
		return base_y

	var d_shelter: float = Vector2(x, z).distance_to(_shelter_xz)

	# Sculpted undulating winter drifts in deep forest + gentle plowed snowbank berms (tapered before KPP-1 asphalt)
	var bank_taper: float = 1.0 - _smoothstep_f(ROAD_JOIN_X - 8.0, ROAD_JOIN_X + 2.0, x)
	var bank_bump: float = exp(-pow((d_road - 9.2) / 2.4, 2.0)) * _smoothstep_f(6.40, 9.20, d_road) * (0.40 + 0.14 * sin(x * 0.09 + z * 0.11)) * bank_taper
	var macro_wave: float = 0.5 + 0.5 * sin(x * 0.024 + cos(z * 0.031) * 1.4)
	var mid_drift: float = 0.5 + 0.5 * cos(x * 0.075 - z * 0.068)
	var forest_mask: float = _smoothstep_f(9.2, 17.5, d_road)
	var plant_clear_atten: float = 1.0 - 0.72 * _smoothstep_f(-340.0, -205.0, x)
	var terrain_drifts: float = (macro_wave * 1.25 + mid_drift * 0.48) * forest_mask * plant_clear_atten

	var shelter_flat: float = 1.0 - _smoothstep_f(3.2, 6.2, d_shelter)
	var total_lift: float = (bank_bump * (1.0 - shelter_flat) + terrain_drifts) * outer_fade * east_fade
	return base_y + total_lift


func _build_sculpted_snow_terrain() -> void:
	var t_root: Node3D = Node3D.new()
	t_root.name = "SculptedSnowTerrain"
	add_child(t_root)

	var x_min: float = -910.0
	var x_max: float = -174.0
	var z_min: float = -275.0
	var z_max: float = 182.0
	var cols: int = 196
	var rows: int = 124

	var grid_v: Array[Array] = []
	for ri: int in range(rows + 1):
		var tz: float = lerpf(z_min, z_max, float(ri) / float(rows))
		var row_pts: Array[Vector3] = []
		for ci: int in range(cols + 1):
			var tx: float = lerpf(x_min, x_max, float(ci) / float(cols))
			var ty: float = sample_terrain_y(tx, tz)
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
	var r_root: Node3D = Node3D.new()
	r_root.name = "WindingGravelRoadbed"
	add_child(r_root)

	# 11-point sculpted cross-section per station (from North/Left -6.20m to South/Right +6.20m)
	# Outer gravel shoulders lift cleanly clear of terrain triangles and dissolve via noise alpha onto real snow terrain
	var prof_x: PackedFloat32Array = PackedFloat32Array([-6.20, -5.20, -4.20, -3.40, -1.80, 0.00, 1.80, 3.40, 4.20, 5.20, 6.20])
	var prof_y: PackedFloat32Array = PackedFloat32Array([0.00, 0.00, 0.012, 0.024, 0.014, 0.036, 0.014, 0.024, 0.012, 0.00, 0.00])
	var prof_u: PackedFloat32Array = PackedFloat32Array([0.00, 0.08, 0.16, 0.23, 0.35, 0.50, 0.65, 0.77, 0.84, 0.92, 1.00])
	var cols: int = prof_x.size()

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var ring_verts: Array[Array] = []
	for si: int in range(_samples.size()):
		var samp: Dictionary = _samples[si]
		var sp: Vector3 = samp["pos"] as Vector3
		var sr: Vector3 = samp["right"] as Vector3
		var dist: float = float(samp["dist"])
		var row: Array[Vector3] = []
		var row_uv: Array[Vector2] = []
		var end_flatten: float = clampf((dist - (_total_length - 10.0)) / 10.0, 0.0, 1.0)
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
			row.append(Vector3(wp.x, final_y, wp.z))
			row_uv.append(Vector2(prof_u[ci], dist))
		ring_verts.append([row, row_uv])

	for si: int in range(ring_verts.size() - 1):
		var r0: Array[Vector3] = ring_verts[si][0] as Array[Vector3]
		var u0: Array[Vector2] = ring_verts[si][1] as Array[Vector2]
		var r1: Array[Vector3] = ring_verts[si + 1][0] as Array[Vector3]
		var u1: Array[Vector2] = ring_verts[si + 1][1] as Array[Vector2]
		for ci: int in range(cols - 1):
			# Top-facing CCW (+Y normal) winding
			st.set_uv(u0[ci]); st.add_vertex(r0[ci])
			st.set_uv(u1[ci + 1]); st.add_vertex(r1[ci + 1])
			st.set_uv(u0[ci + 1]); st.add_vertex(r0[ci + 1])

			st.set_uv(u0[ci]); st.add_vertex(r0[ci])
			st.set_uv(u1[ci]); st.add_vertex(r1[ci])
			st.set_uv(u1[ci + 1]); st.add_vertex(r1[ci + 1])

	st.generate_normals()
	st.generate_tangents()
	var road_mi: MeshInstance3D = MeshInstance3D.new()
	road_mi.name = "ForestGravelRoadRibbon"
	road_mi.mesh = st.commit()
	road_mi.material_override = _mat_road
	road_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r_root.add_child(road_mi)

	# Analytical Jolt Proxies along spline (~15m slabs) + continuous off-road woodland floor proxy (trimesh=0!)
	var step_idx: int = 6
	var idx: int = 0
	while idx < _samples.size() - 1:
		var next_idx: int = mini(idx + step_idx, _samples.size() - 1)
		var p0: Vector3 = _samples[idx]["pos"] as Vector3
		var p1: Vector3 = _samples[next_idx]["pos"] as Vector3
		var mid: Vector3 = (p0 + p1) * 0.5
		var seg_v: Vector3 = p1 - p0
		var seg_len: float = seg_v.length()
		if seg_len > 0.2:
			var yaw: float = atan2(seg_v.x, seg_v.z)
			_add_box_proxy("RoadSegmentProxy_%d" % idx, Vector3(11.4, 0.28, seg_len + 1.8), mid + Vector3(0.0, -0.125, 0.0), Vector3(0.0, rad_to_deg(yaw), 0.0))
		idx = next_idx

	_add_box_proxy("WoodlandOuterGroundProxy", Vector3(740.0, 0.36, 460.0), Vector3(-535.0, GRADE_Y - 0.21, -45.0))


func _build_progressively_clearing_pine_forest() -> void:
	var f_root: Node3D = Node3D.new()
	f_root.name = "TaigaProgressivePineForest"
	add_child(f_root)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 19841984

	var tree_tall_xfs: Array[Transform3D] = []
	var tree_dense_xfs: Array[Transform3D] = []
	var sapling_xfs: Array[Transform3D] = []
	var stump_xfs: Array[Transform3D] = []
	var log_xfs: Array[Transform3D] = []
	var boulder_xfs: Array[Transform3D] = []

	# Landmark exclusion points so pine trunks never clip into Forestry Shelter or roadside signs
	var s_warn_ex: Dictionary = _sample_curve_frame(36.0)
	var warn_xz: Vector2 = Vector2((s_warn_ex["pos"] as Vector3).x + (s_warn_ex["right"] as Vector3).x * 5.2, (s_warn_ex["pos"] as Vector3).z + (s_warn_ex["right"] as Vector3).z * 5.2)
	var bus_xz: Vector2 = _shelter_xz

	# 1. Dedicated Hero Roadside Pine Corridor hugging deep forest bends (ensures thick enclosing pine walls)
	for si: int in range(0, _samples.size() - 5, 3):
		var samp: Dictionary = _samples[si]
		var sp: Vector3 = samp["pos"] as Vector3
		var sr: Vector3 = samp["right"] as Vector3
		var clear_t: float = clampf((sp.x - (-470.0)) / 265.0, 0.0, 1.0)
		if clear_t > 0.62:
			continue
		for side: float in [-1.0, 1.0]:
			var count_side: int = 2 if clear_t < 0.35 else 1
			for _k: int in range(count_side):
				var off_d: float = rng.randf_range(6.6, lerpf(15.5, 29.0, clear_t))
				var cand: Vector3 = sp + sr * (side * off_d) + Vector3(rng.randf_range(-2.2, 2.2), 0.0, rng.randf_range(-2.2, 2.2))
				var cand_xz: Vector2 = Vector2(cand.x, cand.z)
				if get_distance_to_road(cand_xz) < lerpf(6.2, 14.5, clear_t):
					continue
				if cand_xz.distance_to(bus_xz) < 6.8 or cand_xz.distance_to(warn_xz) < 4.8:
					continue
				var ty: float = sample_terrain_y(cand.x, cand.z)
				var sc: float = rng.randf_range(0.84, 1.24)
				var yaw: float = rng.randf_range(0.0, TAU)
				var xf: Transform3D = Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.025, 0.025), yaw, rng.randf_range(-0.025, 0.025))).scaled(Vector3(sc, sc * rng.randf_range(0.95, 1.18), sc)), Vector3(cand.x, ty - 0.14, cand.z))
				if rng.randf() < 0.50:
					tree_tall_xfs.append(xf)
				else:
					tree_dense_xfs.append(xf)
				if rng.randf() < 0.45 and clear_t < 0.45:
					var s_x: float = cand.x + rng.randf_range(-2.0, 2.0)
					var s_z: float = cand.z + rng.randf_range(-2.0, 2.0)
					if get_distance_to_road(Vector2(s_x, s_z)) >= 6.4 and Vector2(s_x, s_z).distance_to(bus_xz) >= 6.5:
						var bsc: float = rng.randf_range(0.75, 1.25)
						sapling_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(bsc, bsc * 0.95, bsc)), Vector3(s_x, sample_terrain_y(s_x, s_z) - 0.08, s_z)))

	# 2. Broad Siberian Taiga Density Field (X = -895..-188, Z = -265..+170) with Progressive Clearing toward KPP-1
	for _ti: int in range(1100):
		var tx: float = rng.randf_range(-895.0, -188.0)
		var tz: float = rng.randf_range(-265.0, 170.0)
		var clear_t: float = clampf((tx - (-465.0)) / 270.0, 0.0, 1.0)
		var min_road_dist: float = lerpf(6.3, 44.0, pow(clear_t, 1.25))
		var d_road: float = get_distance_to_road(Vector2(tx, tz))
		if d_road < min_road_dist:
			continue
		var t_xz: Vector2 = Vector2(tx, tz)
		if t_xz.distance_to(bus_xz) < 6.8 or t_xz.distance_to(warn_xz) < 4.8:
			continue
		var keep_prob: float = lerpf(1.0, 0.14, _smoothstep_f(0.08, 0.92, clear_t))
		if rng.randf() > keep_prob:
			continue
		var ty2: float = sample_terrain_y(tx, tz)
		var sc: float = rng.randf_range(0.76, 1.22) * lerpf(1.06, 0.84, clear_t)
		var yaw: float = rng.randf_range(0.0, TAU)
		var xf2: Transform3D = Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.02, 0.02), yaw, rng.randf_range(-0.02, 0.02))).scaled(Vector3(sc, sc * rng.randf_range(0.92, 1.20), sc)), Vector3(tx, ty2 - 0.14, tz))
		if rng.randf() < 0.55:
			tree_tall_xfs.append(xf2)
		else:
			tree_dense_xfs.append(xf2)

	# 3. Young Spruce Saplings (replacing geometric pyramid bushes!), Cut Clearing Stumps, Deadfall Logs & Frost Boulders
	for _bi: int in range(110):
		var bx: float = rng.randf_range(-860.0, -335.0)
		var bz: float = rng.randf_range(-200.0, 110.0)
		var dr: float = get_distance_to_road(Vector2(bx, bz))
		if dr < 7.2 or dr > 42.0 or Vector2(bx, bz).distance_to(bus_xz) < 6.5:
			continue
		var bsc: float = rng.randf_range(0.65, 1.30)
		sapling_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(bsc, bsc * rng.randf_range(0.8, 1.15), bsc)), Vector3(bx, sample_terrain_y(bx, bz) - 0.08, bz)))

	# Clear-cut stumps in the thinning firebreak zone approaching KPP-1
	for _sti: int in range(52):
		var sx: float = rng.randf_range(-330.0, -196.0)
		var sz: float = rng.randf_range(-115.0, 35.0)
		var dr_s: float = get_distance_to_road(Vector2(sx, sz))
		if dr_s < 8.5 or dr_s > 44.0:
			continue
		var ssc: float = rng.randf_range(0.75, 1.35)
		stump_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(ssc, ssc * rng.randf_range(0.7, 1.3), ssc)), Vector3(sx, sample_terrain_y(sx, sz) - 0.06, sz)))

	# Fallen deadfall logs & ditch frost boulders in deep forest
	for _li: int in range(64):
		var lx: float = rng.randf_range(-840.0, -340.0)
		var lz: float = rng.randf_range(-175.0, 85.0)
		var dr_l: float = get_distance_to_road(Vector2(lx, lz))
		if dr_l < 6.8 or dr_l > 30.0:
			continue
		var lsc: float = rng.randf_range(0.85, 1.45)
		log_xfs.append(Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), deg_to_rad(88.0))).scaled(Vector3(lsc, lsc, lsc)), Vector3(lx, sample_terrain_y(lx, lz) + 0.10, lz)))

	for _ri: int in range(75):
		var rx: float = rng.randf_range(-840.0, -240.0)
		var rz: float = rng.randf_range(-165.0, 75.0)
		var dr_r: float = get_distance_to_road(Vector2(rx, rz))
		if dr_r < 6.7 or dr_r > 22.0 or Vector2(rx, rz).distance_to(bus_xz) < 6.0:
			continue
		var rsc: float = rng.randf_range(0.45, 1.15)
		boulder_xfs.append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(0.0, TAU), rng.randf_range(-0.2, 0.2))).scaled(Vector3(rsc * 1.3, rsc * 0.72, rsc)), Vector3(rx, sample_terrain_y(rx, rz) - 0.04, rz)))

	# Batched MultiMeshInstance3D Botanical GLB Pine Models (5 X-chunks for frustum + distance culling!)
	var pine_slots: Dictionary = {
		"pine_bark": _mat_bark,
		"pine_needles": _mat_pine_foliage,
	}
	_spawn_chunked_glb_multimesh(f_root, "ForestPineTallMM", PATH_PINE_TALL_GLB, tree_tall_xfs, pine_slots, 285.0)
	_spawn_chunked_glb_multimesh(f_root, "ForestPineDenseMM", PATH_PINE_DENSE_GLB, tree_dense_xfs, pine_slots, 285.0)
	_spawn_chunked_glb_multimesh(f_root, "ForestPineSaplingMM", PATH_PINE_SAPLING_GLB, sapling_xfs, pine_slots, 175.0)

	if not stump_xfs.is_empty():
		var stm: CylinderMesh = CylinderMesh.new()
		stm.bottom_radius = 0.38
		stm.top_radius = 0.30
		stm.height = 0.72
		stm.radial_segments = 8
		_spawn_multimesh_transforms(f_root, "ForestClearingStumpsMM", stm, _mat_stump_wood, stump_xfs, Vector3(0.0, 0.36, 0.0), false)

	if not log_xfs.is_empty():
		var lm: CylinderMesh = CylinderMesh.new()
		lm.bottom_radius = 0.24
		lm.top_radius = 0.17
		lm.height = 5.4
		lm.radial_segments = 7
		_spawn_multimesh_transforms(f_root, "ForestDeadfallLogsMM", lm, _mat_bark, log_xfs, Vector3.ZERO, false)

	if not boulder_xfs.is_empty():
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(1.1, 0.75, 0.95)
		_spawn_multimesh_transforms(f_root, "ForestShoulderBouldersMM", bm, _mat_boulder, boulder_xfs, Vector3.ZERO, false)


func _build_telegraph_poles_and_lamps() -> void:
	var p_root: Node3D = Node3D.new()
	p_root.name = "ForestTelegraphAndStreetlamps"
	add_child(p_root)

	var mat_steel: Material = _shared_mats.get("forged_steel", _mat_wire) as Material
	var mat_rust: Material = _shared_mats.get("rusted_iron", _mat_pole_wood) as Material
	var mat_porcelain: Material = _shared_mats.get("porcelain_white", _mat_boulder) as Material
	var mat_lens_steady: StandardMaterial3D = StandardMaterial3D.new()
	mat_lens_steady.albedo_color = Color("#ffbc62")
	mat_lens_steady.emission_enabled = true
	mat_lens_steady.emission = Color("#ff9e3b")
	mat_lens_steady.emission_energy_multiplier = 2.0
	_owned_materials.append(mat_lens_steady)

	var mat_lens_dead: StandardMaterial3D = _make_std("ForestDeadLampLens", Color("#2a2f32"), 0.1, 0.35)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 41984

	# 18 Leaning Soviet timber poles every ~35m along North shoulder (-5.5m)
	var pole_dists: Array[float] = []
	var d_cur: float = 18.0
	while d_cur < _total_length - 20.0:
		pole_dists.append(d_cur)
		d_cur += 35.0

	# Only 6 dim working lamps spaced cleanly across the ~650m drive (index 1, 4, 7, 10, 13, 16), #7 (mid-forest) flickers!
	var lit_indices: Array[int] = [1, 4, 7, 10, 13, 16]
	var failing_pole_idx: int = 7

	var pole_xfs: Array[Transform3D] = []
	var arm_xfs: Array[Transform3D] = []
	var brace_xfs: Array[Transform3D] = []
	var ins_xfs: Array[Transform3D] = []
	var wire_xfs: Array[Transform3D] = []
	var ins_tips_a: Array[Vector3] = []
	var ins_tips_b: Array[Vector3] = []

	var cone_mesh: ArrayMesh = _build_beam_frustum_mesh(0.24, 4.5, 8.2, 18)

	for pi: int in range(pole_dists.size()):
		var samp: Dictionary = _sample_curve_frame(pole_dists[pi])
		var sp: Vector3 = samp["pos"] as Vector3
		var sr: Vector3 = samp["right"] as Vector3
		var sf: Vector3 = samp["fwd"] as Vector3

		var raw_p: Vector3 = sp - sr * 6.35
		var pole_y: float = sample_terrain_y(raw_p.x, raw_p.z) - 0.12
		var base_p: Vector3 = Vector3(raw_p.x, pole_y, raw_p.z)
		var lean_x: float = deg_to_rad(rng.randf_range(-2.2, 2.2))
		var lean_z: float = deg_to_rad(rng.randf_range(-2.2, 2.2))
		var pole_yaw: float = atan2(sr.x, sr.z)
		var pole_b: Basis = Basis.from_euler(Vector3(lean_x, pole_yaw, lean_z))
		var pole_xf: Transform3D = Transform3D(pole_b, base_p)
		pole_xfs.append(pole_xf)

		# Crossarm near top (Y = 6.2m) oriented perpendicular to wire span (across road)
		var arm_xf: Transform3D = pole_xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 6.15, 0.0))
		arm_xfs.append(arm_xf)

		# Diagonal support strut tucked neatly on outer forest side (never protruding onto road!)
		brace_xfs.append(pole_xf * Transform3D(Basis.from_euler(Vector3(deg_to_rad(-22.0), 0.0, 0.0)), Vector3(0.0, 1.35, -0.58)))

		# Twin ceramic insulators on outer ends of crossarm (across road along local Z)
		var ia: Vector3 = arm_xf * Vector3(0.0, 0.14, -0.70)
		var ib: Vector3 = arm_xf * Vector3(0.0, 0.14, 0.70)
		ins_xfs.append(Transform3D(Basis.IDENTITY, ia))
		ins_xfs.append(Transform3D(Basis.IDENTITY, ib))
		ins_tips_a.append(ia + Vector3(0.0, 0.06, 0.0))
		ins_tips_b.append(ib + Vector3(0.0, 0.06, 0.0))

		# Gooseneck lamp arm protruding over road (+Z in pole local, wait: sr = forward x up, -sr points North; wait pole_yaw = atan2(sr.x, sr.z)!)
		var toward_road: Vector3 = sr.normalized()
		var arm_yaw: float = atan2(toward_road.x, toward_road.z)
		var head_pos: Vector3 = base_p + pole_b * Vector3(0.0, 5.85, 0.0) + toward_road * 2.15

		var is_lit: bool = lit_indices.has(pi)
		var is_fail: bool = (pi == failing_pole_idx)

		if is_lit:
			_add_box(p_root, "PoleLampNeck_%d" % pi, Vector3(0.10, 0.08, 2.25), base_p + pole_b * Vector3(0.0, 5.75, 0.0) + toward_road * 1.08, mat_rust, Vector3(-12.0, rad_to_deg(arm_yaw), 0.0))
			_add_box(p_root, "PoleLampHood_%d" % pi, Vector3(0.32, 0.12, 0.56), head_pos + Vector3(0.0, 0.08, 0.0), mat_steel, Vector3(-8.0, rad_to_deg(arm_yaw), 0.0))
			var lens_mat: Material = _failing_bulb_mat if is_fail else mat_lens_steady
			_add_box(p_root, "PoleLampLens_%d" % pi, Vector3(0.24, 0.05, 0.42), head_pos + Vector3(0.0, 0.01, 0.0), lens_mat, Vector3(-8.0, rad_to_deg(arm_yaw), 0.0))

			var sl: SpotLight3D = SpotLight3D.new()
			sl.name = "ForestRoadLampSpot_%d" % pi
			sl.position = head_pos + Vector3(0.0, -0.05, 0.0)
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
			p_root.add_child(sl)
			sl.look_at_from_position(sl.position, sp + sf * 1.2, Vector3.UP)

			var cone_mi: MeshInstance3D = MeshInstance3D.new()
			cone_mi.name = "ForestLampBeamCone_%d" % pi
			cone_mi.mesh = cone_mesh
			cone_mi.material_override = _failing_cone_mat if is_fail else _steady_cone_mat
			cone_mi.transform = sl.transform
			cone_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			p_root.add_child(cone_mi)

			if is_fail:
				_failing_light = sl
				_failing_base_energy = 16.5
				_failing_cone_mesh = cone_mi
			else:
				_steady_cone_meshes.append(cone_mi)
				_facility_lights.append({"light": sl, "base": 16.5})
		elif (pi % 3) == 0:
			# Dead unlit lamp hood flush at tip of short gooseneck
			var dead_tip: Vector3 = base_p + pole_b * Vector3(0.0, 5.87, 0.0) + toward_road * 1.32
			_add_box(p_root, "DeadLampNeck_%d" % pi, Vector3(0.09, 0.07, 1.35), base_p + pole_b * Vector3(0.0, 5.75, 0.0) + toward_road * 0.65, mat_rust, Vector3(-10.0, rad_to_deg(arm_yaw), 0.0))
			_add_box(p_root, "DeadLampHood_%d" % pi, Vector3(0.28, 0.10, 0.46), dead_tip + Vector3(0.0, 0.05, 0.0), mat_steel, Vector3(-8.0, rad_to_deg(arm_yaw), 0.0))
			_add_box(p_root, "DeadLampLens_%d" % pi, Vector3(0.22, 0.05, 0.36), dead_tip, mat_lens_dead, Vector3(-8.0, rad_to_deg(arm_yaw), 0.0))

	# Sagging catenary power wire segments between consecutive poles
	for wi: int in range(ins_tips_a.size() - 1):
		for wire_pair: Array in [[ins_tips_a[wi], ins_tips_a[wi + 1]], [ins_tips_b[wi], ins_tips_b[wi + 1]]]:
			var p_start: Vector3 = wire_pair[0] as Vector3
			var p_end: Vector3 = wire_pair[1] as Vector3
			var segs_w: int = 5
			for s_i: int in range(segs_w):
				var t0: float = float(s_i) / float(segs_w)
				var t1: float = float(s_i + 1) / float(segs_w)
				var w0: Vector3 = p_start.lerp(p_end, t0) - Vector3(0.0, 0.85 * sin(t0 * PI), 0.0)
				var w1: Vector3 = p_start.lerp(p_end, t1) - Vector3(0.0, 0.85 * sin(t1 * PI), 0.0)
				var wmid: Vector3 = (w0 + w1) * 0.5
				var up_w: Vector3 = (w1 - w0).normalized()
				var len_w: float = w0.distance_to(w1)
				var r_w: Vector3 = up_w.cross(Vector3.UP).normalized()
				if r_w.length_squared() < 0.01:
					r_w = Vector3.RIGHT
				var f_w: Vector3 = r_w.cross(up_w).normalized()
				wire_xfs.append(Transform3D(Basis(r_w, up_w * len_w, f_w), wmid))

	var pole_m: CylinderMesh = CylinderMesh.new()
	pole_m.bottom_radius = 0.16
	pole_m.top_radius = 0.11
	pole_m.height = 6.6
	pole_m.radial_segments = 8
	_spawn_multimesh_transforms(p_root, "TelegraphPolesMM", pole_m, _mat_pole_wood, pole_xfs, Vector3(0.0, 3.25, 0.0), false)

	var arm_m: BoxMesh = BoxMesh.new()
	arm_m.size = Vector3(0.11, 0.11, 1.65)
	_spawn_multimesh_transforms(p_root, "TelegraphCrossarmsMM", arm_m, mat_steel, arm_xfs, Vector3.ZERO, false)

	var brace_m: CylinderMesh = CylinderMesh.new()
	brace_m.bottom_radius = 0.11
	brace_m.top_radius = 0.09
	brace_m.height = 3.0
	brace_m.radial_segments = 7
	_spawn_multimesh_transforms(p_root, "TelegraphBracesMM", brace_m, _mat_pole_wood, brace_xfs, Vector3.ZERO, false)

	var ins_m: CylinderMesh = CylinderMesh.new()
	ins_m.bottom_radius = 0.055
	ins_m.top_radius = 0.042
	ins_m.height = 0.16
	ins_m.radial_segments = 8
	_spawn_multimesh_transforms(p_root, "TelegraphInsulatorsMM", ins_m, mat_porcelain, ins_xfs, Vector3.ZERO, false)

	var wire_m: CylinderMesh = CylinderMesh.new()
	wire_m.bottom_radius = 0.018
	wire_m.top_radius = 0.018
	wire_m.height = 1.0
	wire_m.radial_segments = 5
	_spawn_multimesh_transforms(p_root, "TelegraphWiresMM", wire_m, _mat_wire, wire_xfs, Vector3.ZERO, false)


func _build_roadside_landmarks() -> void:
	var l_root: Node3D = Node3D.new()
	l_root.name = "ForestRoadsideLandmarks"
	add_child(l_root)

	var mat_steel: Material = _shared_mats.get("forged_steel", _mat_wire) as Material
	var mat_rust: Material = _shared_mats.get("rusted_iron", _mat_pole_wood) as Material
	var mat_conc: Material = _shared_mats.get("concrete_dark", _mat_boulder) as Material
	var mat_chevron: Material = _shared_mats.get("hazard_yellow", mat_steel) as Material
	var mat_red: Material = _shared_mats.get("alarm_red", mat_rust) as Material
	var mat_porcelain: Material = _shared_mats.get("porcelain_white", _mat_boulder) as Material
	var mat_bulb: Material = _shared_mats.get("lamp_lens", mat_chevron) as Material

	# 1. Start Radiation Warning & Kilometer Marker (~36m from start, South shoulder facing West driver)
	var s_warn: Dictionary = _sample_curve_frame(36.0)
	var p_w_raw: Vector3 = (s_warn["pos"] as Vector3) + (s_warn["right"] as Vector3) * 4.85
	var p_w: Vector3 = Vector3(p_w_raw.x, sample_terrain_y(p_w_raw.x, p_w_raw.z), p_w_raw.z)
	var f_w: Vector3 = s_warn["fwd"] as Vector3
	var w_yaw: float = rad_to_deg(atan2(-f_w.x, -f_w.z))
	_add_box(l_root, "Km4Post", Vector3(0.24, 1.35, 0.24), p_w + Vector3(0.0, 0.65, 0.0), mat_conc, Vector3(0.0, w_yaw, 0.0))
	var s_sign_pos: Vector3 = p_w + (s_warn["right"] as Vector3) * 0.45
	_add_plaque(l_root, "StartZoneSign", s_sign_pos + Vector3(0.0, 2.05, 0.0), Vector3(0.0, w_yaw, 0.0), 1.85, 0.92, "SECTOR 84  •  RESTRICTED ACCESS", "АЭС №4 • ЗАПРЕТНАЯ ЗОНА • КПП-1 600 М", Color("#ffb000"))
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
			var gp: Vector3 = (sg["pos"] as Vector3) + (sg["right"] as Vector3) * (side_g * 4.95)
			var gf: Vector3 = sg["fwd"] as Vector3
			var gyaw: float = rad_to_deg(atan2(gf.x, gf.z))
			_add_box(l_root, "GuardPost_%d_%d" % [int(side_g), gi], Vector3(0.12, 0.92, 0.12), gp + Vector3(0.0, 0.45, 0.0), mat_steel, Vector3(0.0, gyaw, 0.0))
			if gi < 10:
				var sg_n: Dictionary = _sample_curve_frame(dg + 6.0)
				var gp_n: Vector3 = (sg_n["pos"] as Vector3) + (sg_n["right"] as Vector3) * (side_g * 4.95)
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
	_add_plaque(l_root, "ClearingPropagandaSign", pp + Vector3(0.0, 3.10, 0.0), Vector3(0.0, pyaw, 0.0), 3.60, 1.30, "PEACEFUL ATOM  •  KPP-1 AHEAD", "МИРНЫЙ АТОМ — НА СЛУЖБУ КОММУНИЗМУ!\nКПП-1 • 100 М • СНИЗИТЬ СКОРОСТЬ", Color("#ffb000"))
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


func _build_forest_mist_banks() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var st_sh: Shader = load(PATH_STEAM_SHADER) as Shader if ResourceLoader.exists(PATH_STEAM_SHADER) else null
	var b_tex: Texture2D = Sector84Volumetrics.load_steam_billow_tex() if st_sh != null else null
	if st_sh == null or b_tex == null:
		return

	_mat_mist_shader = ShaderMaterial.new()
	_mat_mist_shader.shader = st_sh
	_mat_mist_shader.set_shader_parameter("billow_tex", b_tex)
	_mat_mist_shader.set_shader_parameter("steam_color_core", Color("#8aa8c4"))
	_mat_mist_shader.set_shader_parameter("steam_color_edge", Color("#3b4f66"))
	_mat_mist_shader.set_shader_parameter("ambient_floor_color", Color("#172330"))
	_mat_mist_shader.set_shader_parameter("density_multiplier", 0.28)
	_mat_mist_shader.set_shader_parameter("max_alpha", 0.18)
	_mat_mist_shader.set_shader_parameter("near_fade_start", 2.0)
	_mat_mist_shader.set_shader_parameter("near_fade_end", 6.5)
	_mat_mist_shader.set_shader_parameter("tex_scale", 0.62)
	_owned_shaders.append(_mat_mist_shader)
	_owned_materials.append(_mat_mist_shader)

	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.22, 0.72, 1.0])
	grad.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.52), Color(1, 1, 1, 0)])
	var ramp: GradientTexture1D = GradientTexture1D.new()
	ramp.gradient = grad

	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(1.0, 1.0)
	quad.material = _mat_mist_shader

	var mist_root: Node3D = Node3D.new()
	mist_root.name = "ForestMistBanks"
	add_child(mist_root)

	var bank_dists: Array[float] = [85.0, 195.0, 295.0, 415.0, 505.0, 580.0]
	for bi: int in range(bank_dists.size()):
		var sb: Dictionary = _sample_curve_frame(bank_dists[bi])
		var bp: Vector3 = sb["pos"] as Vector3
		var gp: GPUParticles3D = GPUParticles3D.new()
		gp.name = "ForestMistBank_%d" % bi
		gp.position = bp + Vector3(0.0, 1.25, 0.0)
		gp.amount = 11
		gp.lifetime = 8.5
		gp.preprocess = 7.0
		gp.visibility_aabb = AABB(Vector3(-28.0, -4.0, -28.0), Vector3(56.0, 14.0, 56.0))

		var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(14.0, 0.7, 14.0)
		pm.direction = Vector3(-0.6, 0.05, 0.25)
		pm.spread = 28.0
		pm.initial_velocity_min = 0.45
		pm.initial_velocity_max = 1.1
		pm.gravity = Vector3(0.0, 0.02, 0.0)
		pm.scale_min = 10.5
		pm.scale_max = 14.5
		pm.color_ramp = ramp
		pm.anim_offset_min = 0.0
		pm.anim_offset_max = 1.0
		gp.process_material = pm
		gp.draw_pass_1 = quad
		mist_root.add_child(gp)
		_mist_particles.append(gp)


func _spawn_chunked_glb_multimesh(
	parent: Node3D,
	batch_name: String,
	glb_path: String,
	transforms: Array[Transform3D],
	slot_map: Dictionary,
	vis_range_end: float = 0.0
) -> void:
	if transforms.is_empty():
		return
	var b_0: Array[Transform3D] = []
	var b_1: Array[Transform3D] = []
	var b_2: Array[Transform3D] = []
	var b_3: Array[Transform3D] = []
	var b_4: Array[Transform3D] = []
	for xf: Transform3D in transforms:
		var tx: float = xf.origin.x
		if tx < -740.0:
			b_0.append(xf)
		elif tx < -620.0:
			b_1.append(xf)
		elif tx < -490.0:
			b_2.append(xf)
		elif tx < -350.0:
			b_3.append(xf)
		else:
			b_4.append(xf)
	_spawn_glb_multimesh(parent, "%s_0" % batch_name, glb_path, b_0, slot_map, vis_range_end)
	_spawn_glb_multimesh(parent, "%s_1" % batch_name, glb_path, b_1, slot_map, vis_range_end)
	_spawn_glb_multimesh(parent, "%s_2" % batch_name, glb_path, b_2, slot_map, vis_range_end)
	_spawn_glb_multimesh(parent, "%s_3" % batch_name, glb_path, b_3, slot_map, vis_range_end)
	_spawn_glb_multimesh(parent, "%s_4" % batch_name, glb_path, b_4, slot_map, vis_range_end)


func _spawn_glb_multimesh(
	parent: Node3D,
	batch_name: String,
	glb_path: String,
	transforms: Array[Transform3D],
	slot_map: Dictionary,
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
		mmi.name = "%s_%d" % [batch_name, ei]
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if vis_range_end > 0.0:
			mmi.visibility_range_end = vis_range_end
			mmi.visibility_range_end_margin = 25.0
			mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh_res
		mm.instance_count = transforms.size()
		for ti: int in range(transforms.size()):
			mm.set_instance_transform(ti, transforms[ti] * rel_xf)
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

	var mat_pad: Material = _shared_mats.get("plaque_pad", _mat_boulder) as Material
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
