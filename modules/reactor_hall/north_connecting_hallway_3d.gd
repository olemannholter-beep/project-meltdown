@tool
class_name NorthConnectingHallway3D
extends Node3D

## Sector 84 Long North Connecting Hallway ("Golden Corridor II") spanning Z = -30.00 (Turbine Hall North
## bulkhead portal) to Z = -54.00 (Reactor Hall South portal, 24.00 m total length).
## Styled identically to ApproachHallway3D (6 x 4.0m structural bays):
##   - Twin interactive "ГЕРМОЗАТВОР ЦЗ" radiation blast doors at Z = -30.40 & Z = -53.62
##   - Bay 3 (Z = -38..-42) East portal cleanly houses Sector84Elevator3D (Z = -40.62..-39.38)
##   - Two recessed floor drainage trenches with cast-iron grates & sump water (Z = -32.20, Z = -44.00)
##   - Segmented weathered sea-green dado, dark-steel cap rail, ochre stripe, and steel C-channel rub-rails
##     with strict non-overlapping Y/Z margins (zero Z-fighting)
##   - Overhead galvanized HVAC trunk, GOST steam/condensate pipes & perforated cable tray with sagging bundles
##   - Walk-through РЗБ-04 dosimetry portal, technical side doors, PK-4 hydrant, ДП-64, ТАШ-1319, АПТЕЧКА,
##     ЩР-84 / ЩО-4 breaker panels, changing bench, crates, warm caged ЛСП-2х40 luminaires, Forward+ decals,
##     and 100% analytical Jolt BoxShape3D proxies (trimesh=0)

const Z_SOUTH_PORTAL: float = -30.00
const Z_CORR_S: float = -30.70
const Z_CORR_N: float = -53.30
const Z_NORTH_PORTAL: float = -54.00

const CORR_HALF_W: float = 2.20
const CORR_HEIGHT: float = 3.60

const ELEV_PORTAL_Z_MIN: float = -40.62
const ELEV_PORTAL_Z_MAX: float = -39.38
const ELEV_PORTAL_Z_CENTER: float = -40.00
const ELEV_PORTAL_H: float = 2.38

const TRENCH_S_Z: float = -32.20
const TRENCH_N_Z: float = -44.00
const TRENCH_WIDTH: float = 0.76
const TRENCH_DEPTH: float = 0.34

const AIRLOCK_DOOR_MAX_DEG: float = 82.0
const AIRLOCK_DOOR_DRAG_PIXELS: float = 240.0
const AIRLOCK_INTERACT_RANGE_M: float = 4.4

const PATH_CORR_FLOOR_MAT: String = "res://modules/turbine_hall/materials/corridor_floor_wet.tres"
const PATH_CORR_UPPER_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_upper.tres"
const PATH_CORR_CEILING_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_ceiling.tres"
const PATH_CORR_RIB_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_rib.tres"
const PATH_CORR_DADO_MAT: String = "res://modules/turbine_hall/materials/corridor_dado_green.tres"
const PATH_CORR_STRIPE_MAT: String = "res://modules/turbine_hall/materials/corridor_stripe_ochre.tres"
const PATH_DOOR_OLIVE_MAT: String = "res://modules/turbine_hall/materials/blast_door_armor_olive.tres"
const PATH_DOOR_SLATE_MAT: String = "res://modules/turbine_hall/materials/blast_door_armor_slate.tres"
const PATH_DOOR_FRAME_MAT: String = "res://modules/turbine_hall/materials/doorframe_cast_iron.tres"
const PATH_DOOR_GUNMETAL_MAT: String = "res://modules/turbine_hall/materials/doorframe_gunmetal_trim.tres"
const PATH_DOOR_CRIMSON_MAT: String = "res://modules/turbine_hall/materials/door_hardware_crimson.tres"
const PATH_DOOR_CHEVRON_MAT: String = "res://modules/turbine_hall/materials/door_hazard_chevron.tres"
const PATH_DOOR_GLASS_MAT: String = "res://modules/turbine_hall/materials/door_armored_glass.tres"
const PATH_CORR_DUCT_MAT: String = "res://modules/turbine_hall/materials/corridor_galvanized_duct.tres"
const PATH_CORR_GRATE_MAT: String = "res://modules/turbine_hall/materials/corridor_metal_grate.tres"
const PATH_CORR_GOST_BLUE_MAT: String = "res://modules/turbine_hall/materials/corridor_pipe_gost_blue.tres"
const PATH_IND_RUBBER_MAT: String = "res://modules/turbine_hall/materials/industrial_rubber_gasket.tres"
const PATH_IND_BRASS_MAT: String = "res://modules/turbine_hall/materials/industrial_brass_aged.tres"
const PATH_IND_PLAQUE_MAT: String = "res://modules/turbine_hall/materials/industrial_enamel_plaque.tres"
const PATH_IND_CREAM_MAT: String = "res://modules/turbine_hall/materials/industrial_enamel_cream.tres"
const PATH_IND_BAKELITE_MAT: String = "res://modules/turbine_hall/materials/industrial_bakelite.tres"
const PATH_IND_STAINLESS_MAT: String = "res://modules/turbine_hall/materials/industrial_stainless_brushed.tres"

const PATH_WEATHERED_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_PLATE_DIFF: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_diff_2k.png"
const PATH_PLATE_NOR_GL: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_nor_gl_2k.png"
const PATH_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_CONC_DIFF: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_diff_2k.png"
const PATH_CONC_NOR_GL: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_nor_gl_2k.png"
const PATH_CONC_ARM: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_arm_2k.png"

const PATH_TASH_PHONE_GLB: String = "res://assets/models/shared/soviet_tash1319_wall_phone.glb"
const PATH_DP6_CABINET_GLB: String = "res://assets/models/shared/soviet_dp6_dosimeter_cabinet.glb"
const PATH_DECON_BENCH_GLB: String = "res://assets/models/shared/soviet_decon_bench.glb"
const PATH_DECON_BUCKET_GLB: String = "res://assets/models/shared/soviet_decon_bucket_mop.glb"
const PATH_FIRST_AID_GLB: String = "res://assets/models/shared/soviet_first_aid_aptechka.glb"
const PATH_BREAKER_SHO4_GLB: String = "res://assets/models/shared/soviet_breaker_cabinet_sho4.glb"
const PATH_CAGE_LAMP_GLB: String = "res://assets/models/shared/soviet_bulkhead_cage_lamp.glb"
const PATH_LEAD_CRATES_GLB: String = "res://assets/models/shared/soviet_lead_sample_crates.glb"

const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_DOOR_WHEEL_SPIN: Array[String] = [
	"res://assets/audio/doors/blast_wheel_spin_v01.wav",
	"res://assets/audio/doors/blast_wheel_spin_v02.wav",
]
const PATH_DOOR_BOLT_UNLATCH: Array[String] = [
	"res://assets/audio/doors/blast_bolt_unlatch_v01.wav",
	"res://assets/audio/doors/blast_bolt_unlatch_v02.wav",
]
const PATH_DOOR_SEAL_HISS: Array[String] = [
	"res://assets/audio/doors/blast_seal_hiss_v01.wav",
	"res://assets/audio/doors/blast_seal_hiss_v02.wav",
]
const PATH_DOOR_HINGE_LOOP: String = "res://assets/audio/doors/blast_hinge_creak_loop.wav"
const PATH_DOOR_SLAM: Array[String] = [
	"res://assets/audio/doors/blast_door_slam_v01.wav",
	"res://assets/audio/doors/blast_door_slam_v02.wav",
]
const PATH_DOOR_STOP: Array[String] = [
	"res://assets/audio/doors/blast_door_stop_v01.wav",
	"res://assets/audio/doors/blast_door_stop_v02.wav",
]
const PATH_DOOR_BLOCKED: Array[String] = [
	"res://assets/audio/doors/blast_door_blocked_v01.wav",
	"res://assets/audio/doors/blast_door_blocked_v02.wav",
]

var _mat_wet_floor: Material
var _mat_concrete_wall: Material
var _mat_concrete_ceiling: Material
var _mat_concrete_rib: Material
var _mat_dado_green: Material
var _mat_stripe_ochre: Material
var _mat_olive_door: Material
var _mat_armor_door: Material
var _mat_cast_iron: Material
var _mat_dark_steel: Material
var _mat_alarm_red: Material
var _mat_hazard_yellow: Material
var _mat_wire_glass: Material
var _mat_galvanized: Material
var _mat_metal_grate: Material
var _mat_gost_blue: Material
var _mat_rubber: Material
var _mat_brass: Material
var _mat_plaque: Material
var _mat_aid_cabinet: Material
var _mat_bakelite: Material
var _mat_stainless: Material
var _mat_tread_plate: Material
var _mat_ribbed_steel: Material
var _mat_cabinet_grey: Material
var _mat_wood_bench: StandardMaterial3D
var _mat_canvas_hose: StandardMaterial3D
var _mat_sump_water: StandardMaterial3D
var _mat_beacon_red: StandardMaterial3D
var _mat_lamp_bulb: StandardMaterial3D
var _mat_jewel_green: StandardMaterial3D
var _mat_jewel_amber: StandardMaterial3D
var _mat_interior_amber: StandardMaterial3D

var _collision_body: StaticBody3D = null
var _proxy_count: int = 0
var _bolt_count: int = 0
var _decal_count: int = 0
var _bolt_xf: Array[Transform3D] = []
var _brass_bolt_xf: Array[Transform3D] = []
var _facility_lights: Array[Dictionary] = []
var _beacon_lights: Array[OmniLight3D] = []
var _procedural_textures: Array[ImageTexture] = []
var _procedural_mats: Array[StandardMaterial3D] = []
var _all_decals: Array[Decal] = []
var _cyrillic_font: SystemFont = null
var _kremlin_font: Font = null

var _airlock_doors: Array[Dictionary] = []
var _dragging_door_idx: int = -1
var _dragging_leaf_sign: float = 1.0
var _dragging_screen_dir: Vector2 = Vector2.RIGHT
var _drag_moved: bool = false
var _door_wheel_streams: Array[AudioStream] = []
var _door_bolt_streams: Array[AudioStream] = []
var _door_seal_streams: Array[AudioStream] = []
var _door_hinge_stream: AudioStream = null
var _door_slam_streams: Array[AudioStream] = []
var _door_stop_streams: Array[AudioStream] = []
var _door_blocked_streams: Array[AudioStream] = []
var _door_rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()

	_proxy_count = 0
	_bolt_count = 0
	_decal_count = 0
	_bolt_xf.clear()
	_brass_bolt_xf.clear()
	_facility_lights.clear()
	_beacon_lights.clear()
	_procedural_textures.clear()
	_procedural_mats.clear()
	_all_decals.clear()
	_airlock_doors.clear()
	_dragging_door_idx = -1
	_drag_moved = false

	if not is_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		add_to_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES)

	_init_materials()
	_setup_collision_root()
	_build_corridor_shell_and_trenches()
	_build_pilasters_beams_and_walls_trim()
	_build_overhead_utilities()
	_build_blast_doors()
	_build_dosimetry_portal_rzb04()
	_build_technical_side_doors()
	_build_corridor_props()
	_build_lighting_fixtures()
	_build_corridor_decals()
	_flush_batched_hex_bolts()


func _exit_tree() -> void:
	for entry: Dictionary in _airlock_doors:
		_kill_door_tweens(entry)
		var sp: AudioStreamPlayer3D = entry.get("sfx_player") as AudioStreamPlayer3D
		if is_instance_valid(sp):
			sp.stop()
			sp.stream = null
		var hp: AudioStreamPlayer3D = entry.get("hinge_player") as AudioStreamPlayer3D
		if is_instance_valid(hp):
			hp.stop()
			hp.stream = null
		entry["sfx_player"] = null
		entry["sfx_poly"] = null
		entry["hinge_player"] = null
	_airlock_doors.clear()
	_dragging_door_idx = -1
	_door_wheel_streams.clear()
	_door_bolt_streams.clear()
	_door_seal_streams.clear()
	_door_hinge_stream = null
	_door_slam_streams.clear()
	_door_stop_streams.clear()
	_door_blocked_streams.clear()

	for d: Decal in _all_decals:
		if is_instance_valid(d):
			d.texture_albedo = null
			d.texture_orm = null
			d.texture_normal = null
	_all_decals.clear()
	for pm: StandardMaterial3D in _procedural_mats:
		if pm != null:
			pm.albedo_texture = null
			pm.emission_texture = null
			pm.normal_texture = null
			pm.ao_texture = null
			pm.roughness_texture = null
	_procedural_mats.clear()
	_procedural_textures.clear()
	_facility_lights.clear()
	_beacon_lights.clear()
	_bolt_xf.clear()
	_brass_bolt_xf.clear()
	_collision_body = null
	_mat_wood_bench = null
	_mat_canvas_hose = null
	_mat_sump_water = null


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_bolt_instance_count() -> int:
	return _bolt_count


func get_decal_count() -> int:
	return _decal_count


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_beacon_lights() -> Array[OmniLight3D]:
	return _beacon_lights


func is_dragging() -> bool:
	return _dragging_door_idx >= 0


func cancel_drag() -> void:
	if _dragging_door_idx >= 0:
		_end_door_drag()


func set_airlock_door_open_immediate(idx: int, open_frac: float) -> void:
	if idx < 0 or idx >= _airlock_doors.size():
		return
	var entry: Dictionary = _airlock_doors[idx]
	_kill_door_tweens(entry)
	var frac: float = clampf(open_frac, 0.0, 1.0)
	var deg: float = lerpf(0.0, AIRLOCK_DOOR_MAX_DEG, frac)
	var pivot: Node3D = entry.get("pivot") as Node3D
	var pivot_r: Node3D = entry.get("pivot_r") as Node3D
	var wheel: Node3D = entry.get("wheel") as Node3D
	var wheel_r: Node3D = entry.get("wheel_r") as Node3D
	if pivot != null:
		pivot.rotation_degrees.y = deg
	if pivot_r != null:
		pivot_r.rotation_degrees.y = -deg
	if wheel != null:
		wheel.rotation_degrees.z = frac * 180.0
	if wheel_r != null:
		wheel_r.rotation_degrees.z = -frac * 180.0
	entry["open_frac"] = frac
	entry["prev_rot_deg"] = deg
	entry["ang_vel_smoothed"] = 0.0
	var hp: AudioStreamPlayer3D = entry.get("hinge_player") as AudioStreamPlayer3D
	if is_instance_valid(hp):
		hp.volume_db = -60.0
		if hp.playing:
			hp.stop()


func _get_cyrillic_font() -> Font:
	if _cyrillic_font == null:
		_cyrillic_font = SystemFont.new()
		_cyrillic_font.font_names = PackedStringArray(["Bahnschrift", "Arial", "Segoe UI", "DejaVu Sans"])
		_cyrillic_font.font_weight = 700
	return _cyrillic_font


func _get_kremlin_font() -> Font:
	if _kremlin_font == null:
		_kremlin_font = load(PATH_KREMLIN_FONT) as Font
	return _kremlin_font if _kremlin_font != null else _get_cyrillic_font()


func _init_materials() -> void:
	_mat_wet_floor = load(PATH_CORR_FLOOR_MAT) as Material
	_mat_concrete_wall = load(PATH_CORR_UPPER_MAT) as Material
	_mat_concrete_ceiling = load(PATH_CORR_CEILING_MAT) as Material
	_mat_concrete_rib = load(PATH_CORR_RIB_MAT) as Material
	_mat_dado_green = load(PATH_CORR_DADO_MAT) as Material
	_mat_stripe_ochre = load(PATH_CORR_STRIPE_MAT) as Material
	_mat_olive_door = load(PATH_DOOR_OLIVE_MAT) as Material
	_mat_armor_door = load(PATH_DOOR_SLATE_MAT) as Material
	_mat_cast_iron = load(PATH_DOOR_FRAME_MAT) as Material
	_mat_dark_steel = load(PATH_DOOR_GUNMETAL_MAT) as Material
	_mat_alarm_red = load(PATH_DOOR_CRIMSON_MAT) as Material
	_mat_hazard_yellow = load(PATH_DOOR_CHEVRON_MAT) as Material
	_mat_wire_glass = load(PATH_DOOR_GLASS_MAT) as Material
	_mat_galvanized = load(PATH_CORR_DUCT_MAT) as Material
	_mat_metal_grate = load(PATH_CORR_GRATE_MAT) as Material
	_mat_gost_blue = load(PATH_CORR_GOST_BLUE_MAT) as Material
	_mat_rubber = load(PATH_IND_RUBBER_MAT) as Material
	_mat_brass = load(PATH_IND_BRASS_MAT) as Material
	_mat_plaque = load(PATH_IND_PLAQUE_MAT) as Material
	_mat_aid_cabinet = load(PATH_IND_CREAM_MAT) as Material
	_mat_bakelite = load(PATH_IND_BAKELITE_MAT) as Material
	_mat_stainless = load(PATH_IND_STAINLESS_MAT) as Material

	var weathered_sh: Shader = load(PATH_WEATHERED_SHADER) as Shader
	var p_diff: Texture2D = load(PATH_PLATE_DIFF) as Texture2D
	var p_nor: Texture2D = load(PATH_PLATE_NOR_GL) as Texture2D
	var p_arm: Texture2D = load(PATH_PLATE_ARM) as Texture2D
	var r_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var r_nor: Texture2D = load(PATH_RUSTY_NOR_GL) as Texture2D
	var r_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D

	if weathered_sh != null:
		var mt: ShaderMaterial = ShaderMaterial.new()
		mt.shader = weathered_sh
		mt.set_shader_parameter("wear_mode", 1)
		mt.set_shader_parameter("base_color", Color("#262b29"))
		mt.set_shader_parameter("secondary_color", Color("#2c170d"))
		mt.set_shader_parameter("uv_scale", 1.35)
		mt.set_shader_parameter("triplanar_sharpness", 8.0)
		mt.set_shader_parameter("normal_strength", 1.35)
		mt.set_shader_parameter("base_roughness", 0.64)
		mt.set_shader_parameter("base_metallic", 0.58)
		mt.set_shader_parameter("wear_amount", 0.55)
		mt.set_shader_parameter("albedo_tex", p_diff)
		mt.set_shader_parameter("normal_tex", p_nor)
		mt.set_shader_parameter("arm_tex", p_arm)
		_mat_tread_plate = mt
		_mat_ribbed_steel = mt

		var mc: ShaderMaterial = ShaderMaterial.new()
		mc.shader = weathered_sh
		mc.set_shader_parameter("wear_mode", 3)
		mc.set_shader_parameter("base_color", Color("#3a423e"))
		mc.set_shader_parameter("secondary_color", Color("#4a2514"))
		mc.set_shader_parameter("uv_scale", 1.2)
		mc.set_shader_parameter("triplanar_sharpness", 8.0)
		mc.set_shader_parameter("normal_strength", 1.2)
		mc.set_shader_parameter("base_roughness", 0.52)
		mc.set_shader_parameter("base_metallic", 0.48)
		mc.set_shader_parameter("wear_amount", 0.52)
		mc.set_shader_parameter("albedo_tex", r_diff)
		mc.set_shader_parameter("normal_tex", r_nor)
		mc.set_shader_parameter("arm_tex", r_arm)
		_mat_cabinet_grey = mc
	else:
		_mat_tread_plate = _mat_cast_iron
		_mat_ribbed_steel = _mat_cast_iron
		_mat_cabinet_grey = _mat_cast_iron

	_mat_wood_bench = StandardMaterial3D.new()
	_mat_wood_bench.albedo_color = Color("#4d3824")
	_mat_wood_bench.roughness = 0.86
	var w_diff: Texture2D = load(PATH_CONC_DIFF) as Texture2D
	var w_nor: Texture2D = load(PATH_CONC_NOR_GL) as Texture2D
	var w_arm: Texture2D = load(PATH_CONC_ARM) as Texture2D
	if w_diff != null:
		_mat_wood_bench.albedo_texture = w_diff
	if w_nor != null:
		_mat_wood_bench.normal_enabled = true
		_mat_wood_bench.normal_texture = w_nor
		_mat_wood_bench.normal_scale = 0.75
	if w_arm != null:
		_mat_wood_bench.roughness_texture = w_arm
		_mat_wood_bench.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	_mat_wood_bench.uv1_triplanar = true
	_mat_wood_bench.uv1_scale = Vector3(1.5, 1.5, 1.5)

	_mat_canvas_hose = StandardMaterial3D.new()
	_mat_canvas_hose.albedo_color = Color("#9c8f72")
	_mat_canvas_hose.roughness = 0.92

	_mat_sump_water = StandardMaterial3D.new()
	_mat_sump_water.albedo_color = Color("#08100f")
	_mat_sump_water.roughness = 0.06
	_mat_sump_water.metallic = 0.22
	_mat_sump_water.metallic_specular = 0.85

	_mat_lamp_bulb = StandardMaterial3D.new()
	_mat_lamp_bulb.albedo_color = Color("#f4c994")
	_mat_lamp_bulb.roughness = 0.30
	_mat_lamp_bulb.emission_enabled = true
	_mat_lamp_bulb.emission = Color("#eda962")
	_mat_lamp_bulb.emission_energy_multiplier = 1.55

	_mat_beacon_red = _make_jewel_mat(Color("#a81c18"), Color("#ff2a2a"), 2.0)
	_mat_jewel_green = _make_jewel_mat(Color("#1e9c44"), Color("#33ff66"), 1.6)
	_mat_jewel_amber = _make_jewel_mat(Color("#b87c14"), Color("#ffb000"), 1.5)
	_mat_interior_amber = _make_jewel_mat(Color("#2a1c10"), Color("#d68438"), 0.75)


func _make_jewel_mat(alb: Color, em: Color, energy: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = alb
	m.roughness = 0.16
	m.emission_enabled = true
	m.emission = em
	m.emission_energy_multiplier = energy
	return m


func _make_clearcoat_glass_mat(albedo: Color, em_col: Color = Color.BLACK, em_energy: float = 0.0, alpha_override: float = -1.0) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	var fa: float = albedo.a if alpha_override < 0.0 else alpha_override
	if fa < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(albedo.r, albedo.g, albedo.b, fa)
	m.roughness = 0.12 if em_energy > 0.0 else 0.08
	m.metallic = 0.06
	m.clearcoat_enabled = true
	m.clearcoat = 0.88
	m.clearcoat_roughness = 0.08
	if em_energy > 0.0:
		m.emission_enabled = true
		m.emission = em_col
		m.emission_energy_multiplier = em_energy
	_procedural_mats.append(m)
	return m


func _setup_collision_root() -> void:
	_collision_body = StaticBody3D.new()
	_collision_body.name = "NorthHallwayStaticProxies"
	_collision_body.collision_layer = 1
	_collision_body.collision_mask = 0
	add_child(_collision_body)


func _add_box_proxy(p_name: String, sz: Vector3, pos: Vector3) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var box: BoxShape3D = BoxShape3D.new()
	box.size = sz
	cs.shape = box
	cs.position = pos
	_collision_body.add_child(cs)
	_proxy_count += 1


func _add_mesh_box(parent: Node3D, m_name: String, sz: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_mesh_cyl(parent: Node3D, m_name: String, r: float, h: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 16) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_mesh_sphere(parent: Node3D, m_name: String, r: float, pos: Vector3, mat: Material, segs: int = 12) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = segs
	sm.rings = segs / 2
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_mesh_torus(parent: Node3D, m_name: String, inner_r: float, outer_r: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, rings: int = 24, ring_segs: int = 10) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = inner_r
	tm.outer_radius = outer_r
	tm.rings = rings
	tm.ring_segments = ring_segs
	mi.mesh = tm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _build_chamfered_mesh(size: Vector3, bevel: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var bx: float = minf(bevel, hx * 0.4)
	var by: float = minf(bevel, hy * 0.4)
	var bz: float = minf(bevel, hz * 0.4)
	var b: float = minf(bx, minf(by, bz))
	var xf: float = hx - b
	var yf: float = hy - b
	var zf: float = hz

	var _add_quad := func(a: Vector3, c0: Vector3, c1: Vector3, d: Vector3) -> void:
		st.add_vertex(a)
		st.add_vertex(c0)
		st.add_vertex(c1)
		st.add_vertex(a)
		st.add_vertex(c1)
		st.add_vertex(d)

	_add_quad.call(Vector3(-xf, -yf, zf), Vector3(xf, -yf, zf), Vector3(xf, yf, zf), Vector3(-xf, yf, zf))
	_add_quad.call(Vector3(xf, -yf, -zf), Vector3(-xf, -yf, -zf), Vector3(-xf, yf, -zf), Vector3(xf, yf, -zf))
	_add_quad.call(Vector3(-hx, -yf, -zf + b), Vector3(-hx, -yf, zf - b), Vector3(-hx, yf, zf - b), Vector3(-hx, yf, -zf + b))
	_add_quad.call(Vector3(hx, -yf, zf - b), Vector3(hx, -yf, -zf + b), Vector3(hx, yf, -zf + b), Vector3(hx, yf, zf - b))
	_add_quad.call(Vector3(-xf, hy, zf - b), Vector3(xf, hy, zf - b), Vector3(xf, hy, -zf + b), Vector3(-xf, hy, -zf + b))
	_add_quad.call(Vector3(-xf, -hy, -zf + b), Vector3(xf, -hy, -zf + b), Vector3(xf, -hy, zf - b), Vector3(-xf, -hy, zf - b))
	_add_quad.call(Vector3(-xf, yf, zf), Vector3(xf, yf, zf), Vector3(xf, hy, zf - b), Vector3(-xf, hy, zf - b))
	_add_quad.call(Vector3(-xf, -hy, zf - b), Vector3(xf, -hy, zf - b), Vector3(xf, -yf, zf), Vector3(-xf, -yf, zf))
	_add_quad.call(Vector3(-hx, -yf, zf - b), Vector3(-xf, -yf, zf), Vector3(-xf, yf, zf), Vector3(-hx, yf, zf - b))
	_add_quad.call(Vector3(xf, -yf, zf), Vector3(hx, -yf, zf - b), Vector3(hx, yf, zf - b), Vector3(xf, yf, zf))
	_add_quad.call(Vector3(xf, yf, -zf), Vector3(-xf, yf, -zf), Vector3(-xf, hy, -zf + b), Vector3(xf, hy, -zf + b))
	_add_quad.call(Vector3(xf, -hy, -zf + b), Vector3(-xf, -hy, -zf + b), Vector3(-xf, -yf, -zf), Vector3(xf, -yf, -zf))
	_add_quad.call(Vector3(hx, -yf, -zf + b), Vector3(xf, -yf, -zf), Vector3(xf, yf, -zf), Vector3(hx, yf, -zf + b))
	_add_quad.call(Vector3(-xf, -yf, -zf), Vector3(-hx, -yf, -zf + b), Vector3(-hx, yf, -zf + b), Vector3(-xf, yf, -zf))

	st.generate_normals()
	return st.commit()


func _add_chamfered_panel(parent: Node3D, m_name: String, size: Vector3, pos: Vector3, mat: Material, bevel: float = 0.012, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	mi.mesh = _build_chamfered_mesh(size, bevel)
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _spawn_mm_boxes(parent: Node3D, m_name: String, sz: Vector3, xfs: Array[Transform3D], mat: Material, cast_shadow: bool = false) -> void:
	if xfs.is_empty():
		return
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = m_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	mm.mesh = bm
	mm.instance_count = xfs.size()
	for i: int in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)


func _spawn_mm_cyls(parent: Node3D, m_name: String, r: float, h: float, xfs: Array[Transform3D], mat: Material, segs: int = 6, cast_shadow: bool = false) -> void:
	if xfs.is_empty():
		return
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = m_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = segs
	mm.mesh = cm
	mm.instance_count = xfs.size()
	for i: int in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)


func _to_self_transform(parent: Node3D, local_pos: Vector3, rot_deg: Vector3) -> Transform3D:
	var to_self: Transform3D = Transform3D.IDENTITY
	var cur: Node = parent
	while cur != null and cur != self:
		if cur is Node3D:
			to_self = (cur as Node3D).transform * to_self
		cur = cur.get_parent()
	return to_self * Transform3D(
		Basis.from_euler(Vector3(deg_to_rad(rot_deg.x), deg_to_rad(rot_deg.y), deg_to_rad(rot_deg.z))),
		local_pos
	)


func _add_plaque(
	parent: Node3D,
	p_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	pw: float,
	ph: float,
	title_txt: String,
	sub_txt: String = "",
	title_col: Color = Color("#ffb000"),
	use_kremlin: bool = false
) -> void:
	var root: Node3D = Node3D.new()
	root.name = p_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	_add_mesh_box(root, "BackingFrame", Vector3(pw + 0.032, ph + 0.032, 0.014), Vector3(0.0, 0.0, 0.007), _mat_cast_iron)
	_add_mesh_box(root, "EtchedFace", Vector3(pw, ph, 0.008), Vector3(0.0, 0.0, 0.018), _mat_plaque)

	var root_in_self: Transform3D = _to_self_transform(parent, pos, rot_deg)
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var lb: Vector3 = Vector3(sx * (pw * 0.5 - 0.018), sy * (ph * 0.5 - 0.018), 0.024)
			_brass_bolt_xf.append(root_in_self * Transform3D(rot_x90, lb))

	var lbl: Label3D = Label3D.new()
	lbl.name = "TitleLabel"
	lbl.text = title_txt
	lbl.font = _get_kremlin_font() if use_kremlin else _get_cyrillic_font()
	lbl.font_size = 38
	var fit_ps: float = (pw * 0.88) / maxf(float(title_txt.length()) * 22.0, 1.0)
	lbl.pixel_size = clampf(minf(ph * 0.0108, fit_ps), 0.00055, 0.00142)
	lbl.modulate = title_col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#0c0d0c")
	lbl.shaded = true
	lbl.position = Vector3(0.0, ph * 0.16 if not sub_txt.is_empty() else 0.0, 0.027)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var sub: Label3D = Label3D.new()
		sub.name = "SubLabel"
		sub.text = sub_txt
		sub.font = _get_cyrillic_font()
		sub.font_size = 28
		var sfit: float = (pw * 0.88) / maxf(float(sub_txt.length()) * 16.0, 1.0)
		sub.pixel_size = clampf(minf(ph * 0.0080, sfit), 0.00048, 0.00108)
		sub.modulate = Color("#e6dec3")
		sub.outline_size = 2
		sub.outline_modulate = Color("#0c0d0c")
		sub.shaded = true
		sub.position = Vector3(0.0, -ph * 0.22, 0.027)
		root.add_child(sub)


func _add_floor_slab(parent: Node3D, s_name: String, x0: float, x1: float, z0: float, z1: float) -> void:
	var w: float = x1 - x0
	var d: float = z1 - z0
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = s_name
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(w, d)
	pm.subdivide_width = maxi(1, int(round(w / 1.5)))
	pm.subdivide_depth = maxi(1, int(round(d / 1.5)))
	mi.mesh = pm
	mi.material_override = _mat_wet_floor
	mi.position = Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5)
	parent.add_child(mi)


func _build_drainage_trench(parent: Node3D, t_name: String, z_center: float) -> void:
	var span_w: float = CORR_HALF_W * 2.0 - 0.06
	var half_tw: float = TRENCH_WIDTH * 0.5
	_add_mesh_box(parent, "%s_Floor" % t_name, Vector3(span_w, 0.06, TRENCH_WIDTH + 0.04), Vector3(0.0, -TRENCH_DEPTH, z_center), _mat_cast_iron)
	_add_mesh_box(parent, "%s_WallN" % t_name, Vector3(span_w, TRENCH_DEPTH, 0.04), Vector3(0.0, -TRENCH_DEPTH * 0.5, z_center - half_tw), _mat_cast_iron)
	_add_mesh_box(parent, "%s_WallS" % t_name, Vector3(span_w, TRENCH_DEPTH, 0.04), Vector3(0.0, -TRENCH_DEPTH * 0.5, z_center + half_tw), _mat_cast_iron)
	_add_mesh_box(parent, "%s_CurbN" % t_name, Vector3(span_w - 0.02, 0.020, 0.052), Vector3(0.0, 0.008, z_center - half_tw - 0.01), _mat_cast_iron)
	_add_mesh_box(parent, "%s_CurbS" % t_name, Vector3(span_w - 0.02, 0.020, 0.052), Vector3(0.0, 0.008, z_center + half_tw + 0.01), _mat_cast_iron)
	for bar_z: float in [-half_tw * 0.45, half_tw * 0.45]:
		_add_mesh_box(parent, "%s_CrossBar_%d" % [t_name, int(bar_z * 100.0)], Vector3(span_w - 0.08, 0.014, 0.022), Vector3(0.0, -0.004, z_center + bar_z), _mat_cast_iron)
	_add_mesh_cyl(parent, "%s_SumpPipeMain" % t_name, 0.058, span_w - 0.14, Vector3(0.0, -0.15, z_center - 0.08), _mat_cast_iron, Vector3(0.0, 0.0, 90.0), 12)
	_add_mesh_cyl(parent, "%s_SumpPipeAux" % t_name, 0.028, span_w - 0.14, Vector3(0.0, -0.16, z_center + 0.12), _mat_brass, Vector3(0.0, 0.0, 90.0), 10)

	var water: MeshInstance3D = MeshInstance3D.new()
	water.name = "%s_SumpWater" % t_name
	var wpm: PlaneMesh = PlaneMesh.new()
	wpm.size = Vector2(span_w - 0.08, TRENCH_WIDTH - 0.06)
	water.mesh = wpm
	water.material_override = _mat_sump_water
	water.position = Vector3(0.0, -0.21, z_center)
	parent.add_child(water)

	var grate_xf: Array[Transform3D] = []
	var gx: float = -span_w * 0.5 + 0.10
	while gx <= span_w * 0.5 - 0.10:
		grate_xf.append(Transform3D(Basis.IDENTITY, Vector3(gx, 0.009, z_center)))
		gx += 0.115
	_spawn_mm_boxes(parent, "%s_GrateSlatsMM" % t_name, Vector3(0.024, 0.016, TRENCH_WIDTH - 0.04), grate_xf, _mat_metal_grate, false)


func _build_corridor_shell_and_trenches() -> void:
	var shell: Node3D = Node3D.new()
	shell.name = "CorridorShellAndTrenches"
	add_child(shell)

	var half_tw: float = TRENCH_WIDTH * 0.5  # 0.38
	# Clean portal throat floors (strictly |X| <= 1.70 so zero overlap with TurbineHall/ReactorHall walls!)
	_add_floor_slab(shell, "PortalFloor_South", -1.70, 1.70, Z_CORR_S, Z_SOUTH_PORTAL)
	_add_floor_slab(shell, "PortalFloor_North", -1.70, 1.70, Z_NORTH_PORTAL, Z_CORR_N)

	# Main corridor floor slabs split around Trenches at Z = -32.20 and Z = -44.00
	_add_floor_slab(shell, "FloorSlab_Bay1S", -CORR_HALF_W, CORR_HALF_W, TRENCH_S_Z + half_tw, Z_CORR_S)
	_add_floor_slab(shell, "FloorSlab_Mid", -CORR_HALF_W, CORR_HALF_W, TRENCH_N_Z + half_tw, TRENCH_S_Z - half_tw)
	_add_floor_slab(shell, "FloorSlab_North", -CORR_HALF_W, CORR_HALF_W, Z_CORR_N, TRENCH_N_Z - half_tw)

	# Continuous walkable Jolt proxy slab (top strictly at Y = 0.000)
	_add_box_proxy("NorthCorridorFloorProxy", Vector3(CORR_HALF_W * 2.0, 0.24, Z_SOUTH_PORTAL - Z_NORTH_PORTAL), Vector3(0.0, -0.12, (Z_SOUTH_PORTAL + Z_NORTH_PORTAL) * 0.5))

	_build_drainage_trench(shell, "DrainTrench_South", TRENCH_S_Z)
	_build_drainage_trench(shell, "DrainTrench_North", TRENCH_N_Z)

	# Ceiling slab spanning Z = -53.30..-30.70 (bottom at Y = 3.600)
	var corr_len: float = Z_CORR_S - Z_CORR_N  # 22.60m
	var corr_cz: float = (Z_CORR_S + Z_CORR_N) * 0.5  # -42.00m
	_add_mesh_box(shell, "CorridorCeiling", Vector3(CORR_HALF_W * 2.0 + 0.88, 0.24, corr_len), Vector3(0.0, CORR_HEIGHT + 0.12, corr_cz), _mat_concrete_ceiling)
	_add_box_proxy("CorridorCeilingProxy", Vector3(CORR_HALF_W * 2.0 + 0.88, 0.24, corr_len), Vector3(0.0, CORR_HEIGHT + 0.12, corr_cz))

	# West concrete wall (solid Z = -53.30..-30.70)
	_add_mesh_box(shell, "CorridorWall_W", Vector3(0.44, CORR_HEIGHT, corr_len), Vector3(-CORR_HALF_W - 0.22, CORR_HEIGHT * 0.5, corr_cz), _mat_concrete_wall)
	_add_box_proxy("CorridorWallProxy_W", Vector3(0.44, CORR_HEIGHT, corr_len), Vector3(-CORR_HALF_W - 0.22, CORR_HEIGHT * 0.5, corr_cz))

	# East concrete wall split around Bay 3 Elevator Portal (Z = -40.62..-39.38, Y = 0..2.38)
	var east_segs: Array[Array] = [
		["S", ELEV_PORTAL_Z_MAX, Z_CORR_S],
		["N", Z_CORR_N, ELEV_PORTAL_Z_MIN],
	]
	for es: Array in east_segs:
		var etag: String = str(es[0])
		var ez0: float = float(es[1])
		var ez1: float = float(es[2])
		var elen: float = ez1 - ez0
		var ecz: float = (ez0 + ez1) * 0.5
		_add_mesh_box(shell, "CorridorWall_E_%s" % etag, Vector3(0.44, CORR_HEIGHT, elen), Vector3(CORR_HALF_W + 0.22, CORR_HEIGHT * 0.5, ecz), _mat_concrete_wall)
		_add_box_proxy("CorridorWallProxy_E_%s" % etag, Vector3(0.44, CORR_HEIGHT, elen), Vector3(CORR_HALF_W + 0.22, CORR_HEIGHT * 0.5, ecz))

	var lintel_h: float = CORR_HEIGHT - ELEV_PORTAL_H
	var lintel_w: float = ELEV_PORTAL_Z_MAX - ELEV_PORTAL_Z_MIN
	_add_mesh_box(shell, "CorridorWall_E_ElevLintel", Vector3(0.44, lintel_h, lintel_w), Vector3(CORR_HALF_W + 0.22, ELEV_PORTAL_H + lintel_h * 0.5, ELEV_PORTAL_Z_CENTER), _mat_concrete_wall)
	_add_box_proxy("CorridorWallProxy_E_ElevLintel", Vector3(0.44, lintel_h, lintel_w), Vector3(CORR_HALF_W + 0.22, ELEV_PORTAL_H + lintel_h * 0.5, ELEV_PORTAL_Z_CENTER))

	# Portal Side Cheeks bridging |X| = 1.70..2.20 cleanly at South & North ends (zero overlap with TurbineHall/ReactorHall walls!)
	for p_end: Array in [
		["S", Z_CORR_S, 1.0],
		["N", Z_CORR_N, -1.0],
	]:
		var ptag: String = str(p_end[0])
		var pz: float = float(p_end[1])
		var pdir: float = float(p_end[2])
		for sx: float in [-1.0, 1.0]:
			var stag: String = "W" if sx < 0.0 else "E"
			_add_mesh_box(shell, "PortalShoulder_%s_%s" % [ptag, stag], Vector3(0.50, CORR_HEIGHT, 0.04), Vector3(sx * 1.95, CORR_HEIGHT * 0.5, pz + pdir * 0.02), _mat_concrete_rib)


func _add_wall_trim_span(parent: Node3D, tag: String, side_sign: float, z0: float, z1: float, add_rub: bool = true) -> void:
	var slen: float = z1 - z0
	if slen <= 0.14:
		return
	var cz: float = (z0 + z1) * 0.5
	var fdir: float = -side_sign
	# Strictly separated in X & Y so ZERO coplanar overlap occurs!
	_add_mesh_box(parent, "Baseboard_%s" % tag, Vector3(0.072, 0.134, slen), Vector3(side_sign * (CORR_HALF_W - 0.038), 0.068, cz), _mat_concrete_rib)
	_add_mesh_box(parent, "Dado_%s" % tag, Vector3(0.032, 1.396, slen), Vector3(side_sign * (CORR_HALF_W - 0.018), 0.840, cz), _mat_dado_green)
	_add_mesh_box(parent, "DadoCap_%s" % tag, Vector3(0.060, 0.042, slen), Vector3(side_sign * (CORR_HALF_W - 0.032), 1.564, cz), _mat_cast_iron)
	_add_mesh_box(parent, "Stripe_%s" % tag, Vector3(0.038, 0.086, slen), Vector3(side_sign * (CORR_HALF_W - 0.021), 1.632, cz), _mat_stripe_ochre)

	if add_rub and slen > 0.35:
		var rlen: float = slen - 0.12
		var rx: float = side_sign * CORR_HALF_W + fdir * 0.072
		_add_mesh_box(parent, "RubBar_%s" % tag, Vector3(0.034, 0.092, rlen), Vector3(rx, 0.92, cz), _mat_cast_iron)
		_add_mesh_box(parent, "RubRubber_%s" % tag, Vector3(0.016, 0.050, rlen - 0.02), Vector3(rx + fdir * 0.022, 0.92, cz), _mat_rubber)
		var rot_z90: Basis = Basis(Vector3.FORWARD, PI * 0.5)
		var steps: int = maxi(2, int(ceil(rlen / 1.40)) + 1)
		for i: int in range(steps):
			var t: float = float(i) / float(steps - 1)
			var bz: float = lerpf(z0 + 0.16, z1 - 0.16, t)
			_add_mesh_box(parent, "RubStandoff_%s_%d" % [tag, i], Vector3(0.064, 0.068, 0.058), Vector3(side_sign * CORR_HALF_W + fdir * 0.040, 0.92, bz), _mat_cast_iron)
			_bolt_xf.append(Transform3D(rot_z90, Vector3(rx + fdir * 0.024, 0.955, bz)))


func _build_pilasters_beams_and_walls_trim() -> void:
	var trim: Node3D = Node3D.new()
	trim.name = "CorridorPilastersAndDadoTrim"
	add_child(trim)

	# Structural concrete pilasters + bolted haunches + ceiling cross-beams at Z = -34, -38, -42, -46, -50
	var pil_zs: Array[float] = [-34.0, -38.0, -42.0, -46.0, -50.0]
	var rot_z90: Basis = Basis(Vector3.FORWARD, PI * 0.5)
	for pi: int in range(pil_zs.size()):
		var pz: float = pil_zs[pi]
		_add_mesh_box(trim, "CeilBeam_%d" % pi, Vector3(3.98, 0.22, 0.28), Vector3(0.0, CORR_HEIGHT - 0.114, pz), _mat_concrete_rib)
		_add_mesh_box(trim, "CeilBeamFlange_%d" % pi, Vector3(3.92, 0.032, 0.31), Vector3(0.0, CORR_HEIGHT - 0.236, pz), _mat_cast_iron)
		for side_sign: float in [-1.0, 1.0]:
			var tag: String = "W" if side_sign < 0.0 else "E"
			_add_mesh_box(trim, "Pilaster_%s_%d" % [tag, pi], Vector3(0.18, CORR_HEIGHT - 0.008, 0.32), Vector3(side_sign * (CORR_HALF_W - 0.092), CORR_HEIGHT * 0.5, pz), _mat_concrete_rib)
			_add_mesh_box(trim, "PilasterBoot_%s_%d" % [tag, pi], Vector3(0.22, 0.28, 0.36), Vector3(side_sign * (CORR_HALF_W - 0.112), 0.142, pz), _mat_cast_iron)
			_add_mesh_box(trim, "PilasterGuard_%s_%d" % [tag, pi], Vector3(0.022, 0.52, 0.33), Vector3(side_sign * (CORR_HALF_W - 0.192), 0.58, pz), _mat_hazard_yellow)
			_add_mesh_box(trim, "Haunch_%s_%d" % [tag, pi], Vector3(0.32, 0.13, 0.22), Vector3(side_sign * (CORR_HALF_W - 0.24), CORR_HEIGHT - 0.29, pz), _mat_cast_iron, Vector3(0.0, 0.0, side_sign * 42.0))
			_bolt_xf.append(Transform3D(rot_z90, Vector3(side_sign * (CORR_HALF_W - 0.20), CORR_HEIGHT - 0.30, pz)))

	# Segmented West Wall trim strictly between pilasters (zero overlap with pilasters or technical doors at Z = -36 & -48!)
	var west_spans: Array[Array] = [
		["W0", -33.83, -30.76, true],
		["W1a", -35.34, -34.17, false],
		["W1b", -37.83, -36.66, false],
		["W2a", -39.55, -38.17, true],
		["W2b", -41.83, -40.45, false],
		["W3", -45.83, -42.17, true],
		["W4", -49.83, -46.17, false],
		["W5", -53.24, -50.17, true],
	]
	for ws: Array in west_spans:
		_add_wall_trim_span(trim, str(ws[0]), -1.0, float(ws[1]), float(ws[2]), bool(ws[3]))

	# Segmented East Wall trim strictly between pilasters & clear of Elevator Portal (Z = -40.78..-39.22) and East door (-45.0)
	var east_spans: Array[Array] = [
		["E0a", -32.25, -30.76, true],
		["E0b", -33.83, -33.15, true],
		["E1", -37.83, -34.17, true],
		["E2_S", -39.20, -38.17, false],
		["E2_N", -41.83, -40.80, false],
		["E3a", -44.34, -42.17, false],
		["E3b", -45.83, -45.66, false],
		["E4", -49.83, -46.17, true],
		["E5", -53.24, -50.17, true],
	]
	for es: Array in east_spans:
		_add_wall_trim_span(trim, str(es[0]), 1.0, float(es[1]), float(es[2]), bool(es[3]))

	# Bolted Floor Rubber Cable Ramps running lengthwise along edges (clear of center walkway & trenches)
	_add_floor_cable_ramp(trim, "NorthCableRamp_W", -1.78, -43.40, -32.80)
	_add_floor_cable_ramp(trim, "NorthCableRamp_E", 1.78, -52.80, -44.60)


func _add_floor_cable_ramp(parent: Node3D, r_name: String, x_pos: float, z0: float, z1: float) -> void:
	var rlen: float = z1 - z0
	var rcz: float = (z0 + z1) * 0.5
	_add_mesh_box(parent, "%s_Body" % r_name, Vector3(0.28, 0.028, rlen), Vector3(x_pos, 0.014, rcz), _mat_rubber)
	_add_mesh_box(parent, "%s_Lid" % r_name, Vector3(0.14, 0.008, rlen - 0.08), Vector3(x_pos, 0.030, rcz), _mat_hazard_yellow)
	for cx_off: float in [-0.042, 0.042]:
		_add_mesh_cyl(parent, "%s_Cable_%d" % [r_name, int(cx_off * 1000.0)], 0.015, rlen + 0.30, Vector3(x_pos + cx_off, 0.018, rcz), _mat_rubber, Vector3(90.0, 0.0, 0.0), 10)
	var bz: float = z0 + 0.40
	while bz < z1 - 0.30:
		for sx: float in [-0.115, 0.115]:
			_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(x_pos + sx, 0.032, bz)))
		bz += 1.40


func _build_overhead_utilities() -> void:
	var util: Node3D = Node3D.new()
	util.name = "OverheadPipesHVACAndTray"
	add_child(util)

	var z0: float = Z_CORR_N + 0.18
	var z1: float = Z_CORR_S - 0.18
	var ulen: float = z1 - z0
	var ucz: float = (z0 + z1) * 0.5
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	var rot_z90: Basis = Basis(Vector3.FORWARD, PI * 0.5)

	# 1. Overhead Galvanized Rectangular HVAC Trunk (West center X = -0.82, Y = 3.22, clears 3.36m cross-beams below or runs tight!)
	# Ceiling cross-beams occupy Y = 3.364..3.586, so utility runs at Y = 2.94..3.24 cleanly pass underneath cross-beams!
	_add_mesh_box(util, "NorthHVACTrunk", Vector3(0.48, 0.24, ulen), Vector3(-1.38, 3.04, ucz), _mat_galvanized)
	_add_mesh_box(util, "HVACCollar_N", Vector3(0.56, 0.32, 0.08), Vector3(-1.38, 3.04, z0), _mat_cast_iron)
	_add_mesh_box(util, "HVACCollar_S", Vector3(0.56, 0.32, 0.08), Vector3(-1.38, 3.04, z1), _mat_cast_iron)
	var hz: float = -51.5
	var h_idx: int = 0
	while hz <= -32.0:
		_add_mesh_box(util, "HVACFlange_%d" % h_idx, Vector3(0.54, 0.29, 0.045), Vector3(-1.38, 3.04, hz), _mat_cast_iron)
		for hx_off: float in [-0.22, 0.22]:
			_add_mesh_cyl(util, "HVACHanger_%d_%d" % [h_idx, int(hx_off * 100.0)], 0.009, 0.42, Vector3(-1.38 + hx_off, 3.38, hz), _mat_cast_iron, Vector3.ZERO, 8)
		hz += 3.20
		h_idx += 1

	# 2. West Wall GOST Process Pipes (Live Steam + Condensate Blue at X = -1.94 / -1.78, Y = 2.86 / 3.08)
	_add_mesh_cyl(util, "NorthSteamMain", 0.115, ulen, Vector3(-1.90, 3.04, ucz), _mat_galvanized, Vector3(90.0, 0.0, 0.0), 18)
	_add_mesh_cyl(util, "NorthWaterPipe", 0.060, ulen, Vector3(-1.90, 2.80, ucz), _mat_gost_blue, Vector3(90.0, 0.0, 0.0), 14)

	# 3. East Ceiling Perforated Cable Tray + Bundled Cables + Yellow Gas/Air Line
	_add_mesh_box(util, "EastCableTrayBase", Vector3(0.38, 0.022, ulen), Vector3(1.66, 2.94, ucz), _mat_metal_grate)
	_add_mesh_box(util, "EastCableTrayLipIn", Vector3(0.022, 0.080, ulen), Vector3(1.48, 2.98, ucz), _mat_galvanized)
	_add_mesh_box(util, "EastCableTrayLipOut", Vector3(0.022, 0.080, ulen), Vector3(1.84, 2.98, ucz), _mat_galvanized)
	for cx_off: float in [-0.10, -0.02, 0.06, 0.13]:
		_add_mesh_cyl(util, "EastTrayCable_%d" % int(cx_off * 100.0), 0.022, ulen, Vector3(1.66 + cx_off, 2.976, ucz), _mat_rubber, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_cyl(util, "EastAirPipe", 0.052, ulen, Vector3(1.32, 3.10, ucz), _mat_stripe_ochre, Vector3(90.0, 0.0, 0.0), 14)

	# Pipe brackets, GOST color bands & tray cross-rungs
	var flange_xf: Array[Transform3D] = []
	var rung_xf: Array[Transform3D] = []
	var rz: float = z0 + 0.45
	while rz < z1 - 0.35:
		rung_xf.append(Transform3D(Basis.IDENTITY, Vector3(1.66, 2.952, rz)))
		rz += 0.50

	var b_idx: int = 0
	var bz: float = z0 + 1.2
	while bz < z1 - 0.8:
		_add_mesh_box(util, "WestRackBracket_%d" % b_idx, Vector3(0.42, 0.055, 0.075), Vector3(-1.98, 2.70, bz), _mat_cast_iron)
		_add_mesh_cyl(util, "SteamGostRed_%d" % b_idx, 0.121, 0.15, Vector3(-1.90, 3.04, bz + 0.65), _mat_alarm_red, Vector3(90.0, 0.0, 0.0), 16)
		flange_xf.append(Transform3D(rot_x90, Vector3(-1.90, 3.04, bz - 0.55)))
		_bolt_xf.append(Transform3D(rot_z90, Vector3(-2.14, 2.70, bz)))

		_add_mesh_box(util, "EastTrayBracket_%d" % b_idx, Vector3(0.68, 0.055, 0.075), Vector3(1.84, 2.89, bz), _mat_cast_iron)
		_add_mesh_cyl(util, "AirGostYellow_%d" % b_idx, 0.058, 0.12, Vector3(1.32, 3.10, bz + 0.45), _mat_hazard_yellow, Vector3(90.0, 0.0, 0.0), 14)
		_bolt_xf.append(Transform3D(rot_z90, Vector3(2.14, 2.89, bz)))
		bz += 2.80
		b_idx += 1

	_spawn_mm_cyls(util, "NorthPipeFlangesMM", 0.156, 0.070, flange_xf, _mat_cast_iron, 16, false)
	_spawn_mm_boxes(util, "NorthTrayRungsMM", Vector3(0.36, 0.014, 0.032), rung_xf, _mat_cast_iron, false)


func _build_blast_doors() -> void:
	var bd_root: Node3D = Node3D.new()
	bd_root.name = "RadiationBlastDoors"
	add_child(bd_root)

	for d_idx: int in range(2):
		var door_z: float = -30.40 if d_idx == 0 else -53.62
		var open_deg: float = 80.0 if d_idx == 0 else 82.0
		_build_blast_doorframe(bd_root, d_idx, door_z)
		var leaves: Array[Dictionary] = []
		for leaf_i: int in range(2):
			leaves.append(_build_blast_door_leaf(bd_root, d_idx, leaf_i, door_z, open_deg))
		_airlock_doors.append({
			"door_z": door_z,
			"pivot": leaves[0]["pivot"],
			"wheel": leaves[0]["wheel"],
			"collider": leaves[0]["collider"],
			"wheel_collider": leaves[0]["wheel_collider"],
			"pivot_r": leaves[1]["pivot"],
			"wheel_r": leaves[1]["wheel"],
			"collider_r": leaves[1]["collider"],
			"wheel_collider_r": leaves[1]["wheel_collider"],
			"open_frac": clampf(open_deg / AIRLOCK_DOOR_MAX_DEG, 0.0, 1.0),
			"prev_rot_deg": open_deg,
			"ang_vel_smoothed": 0.0,
			"drag_hiss_armed": open_deg < 5.0,
			"tween": null,
			"tween_r": null,
			"wheel_tween": null,
			"wheel_tween_r": null,
			"sfx_tween": null,
			"sfx_player": null,
			"sfx_poly": null,
			"hinge_player": null,
		})

	# Overhead portal banners strictly flush on lintel faces (zero floating Text)
	_add_plaque(bd_root, "TurbineToNorthHallBanner", Vector3(0.0, 3.46, -29.92), Vector3.ZERO, 2.30, 0.30, "NORTH CORRIDOR  •  SECTOR 84", "ПЕРЕХОД В ЦЕНТРАЛЬНЫЙ ЗАЛ  •  ЛИФТ", Color("#e0a626"), true)
	_add_plaque(bd_root, "NorthCorridorSouthReturnBanner", Vector3(0.0, 3.12, -30.80), Vector3(0.0, 180.0, 0.0), 2.06, 0.24, "TURBINE HALL  •  SECTOR 84", "МАШИННЫЙ ЗАЛ  •  СЕКТОР 84", Color("#e0a626"), true)
	_add_plaque(bd_root, "NorthCorridorReactorEntryBanner", Vector3(0.0, 3.12, -53.20), Vector3.ZERO, 2.10, 0.24, "SCHEMA E  •  UNIT 4", "ЦЕНТРАЛЬНЫЙ ЗАЛ  •  РБМК-1000", Color("#e0a626"), true)
	_add_plaque(bd_root, "ReactorSideExitBanner", Vector3(0.0, 3.46, -54.08), Vector3(0.0, 180.0, 0.0), 2.28, 0.30, "RADIATION AIRLOCK  •  04", "САНШЛЮЗ  •  ДЕЗАКТИВАЦИЯ", Color("#e0a626"), true)

	# Crimson caged interlock beacons at both blast door ends
	for b_cfg: Array in [
		["NorthHallBeacon_S", Vector3(0.0, 3.44, -30.86)],
		["NorthHallBeacon_N", Vector3(0.0, 3.44, -53.14)],
	]:
		var bname: String = str(b_cfg[0])
		var bp: Vector3 = b_cfg[1] as Vector3
		_add_mesh_cyl(bd_root, "%s_MountBase" % bname, 0.10, 0.055, bp + Vector3(0.0, 0.09, 0.0), _mat_cast_iron, Vector3.ZERO, 14)
		_add_mesh_cyl(bd_root, "%s_Globe" % bname, 0.070, 0.14, bp, _mat_beacon_red, Vector3.ZERO, 14)
		_add_mesh_cyl(bd_root, "%s_Cap" % bname, 0.085, 0.026, bp - Vector3(0.0, 0.082, 0.0), _mat_cast_iron, Vector3.ZERO, 14)
		var bl: OmniLight3D = OmniLight3D.new()
		bl.name = bname
		bl.position = bp - Vector3(0.0, 0.12, 0.0)
		bl.light_color = Sector84Types.COLOR_ALARM_RED
		bl.light_energy = 1.65
		bl.omni_range = 4.6
		bl.omni_attenuation = 2.0
		bl.light_volumetric_fog_energy = 0.0
		bl.shadow_enabled = false
		bl.distance_fade_enabled = true
		bl.distance_fade_begin = 32.0
		bl.distance_fade_length = 8.0
		bd_root.add_child(bl)
		_beacon_lights.append(bl)

	if not Engine.is_editor_hint():
		_door_rng.randomize()
		TurbineHallAudioRig3D.ensure_hall_reverb_bus()
		_door_wheel_streams = _load_door_variants(PATH_DOOR_WHEEL_SPIN)
		_door_bolt_streams = _load_door_variants(PATH_DOOR_BOLT_UNLATCH)
		_door_seal_streams = _load_door_variants(PATH_DOOR_SEAL_HISS)
		_door_hinge_stream = _load_door_loop(PATH_DOOR_HINGE_LOOP)
		_door_slam_streams = _load_door_variants(PATH_DOOR_SLAM)
		_door_stop_streams = _load_door_variants(PATH_DOOR_STOP)
		_door_blocked_streams = _load_door_variants(PATH_DOOR_BLOCKED)

		var playback_ok: bool = TurbineHallAudioRig3D.is_audio_playback_supported()
		for d_i: int in range(_airlock_doors.size()):
			var d_entry: Dictionary = _airlock_doors[d_i]
			var dz: float = float(d_entry.get("door_z", -30.40))
			var pref_bus: StringName = TurbineHallAudioRig3D.BUS_CORRIDOR_REVERB if dz > -42.0 else TurbineHallAudioRig3D.BUS_REACTOR_HALL
			var bus_name: StringName = _resolve_door_bus(pref_bus)

			var poly: AudioStreamPolyphonic = AudioStreamPolyphonic.new()
			poly.polyphony = 8
			var sp: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
			sp.name = "NorthBlastDoorPolySFX_%d" % d_i
			sp.position = Vector3(0.0, 1.45, dz)
			sp.stream = poly
			sp.bus = bus_name
			sp.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
			sp.unit_size = 3.2
			sp.max_distance = 24.0
			sp.volume_db = 0.0
			bd_root.add_child(sp)
			if playback_ok:
				sp.play()

			var hp: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
			hp.name = "NorthBlastDoorHingeLoop_%d" % d_i
			hp.position = Vector3(0.0, 1.45, dz)
			hp.stream = _door_hinge_stream
			hp.bus = bus_name
			hp.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
			hp.unit_size = 3.2
			hp.max_distance = 24.0
			hp.volume_db = -60.0
			hp.pitch_scale = 0.90
			bd_root.add_child(hp)

			d_entry["sfx_poly"] = poly
			d_entry["sfx_player"] = sp
			d_entry["hinge_player"] = hp


func _build_blast_doorframe(parent: Node3D, d_idx: int, door_z: float) -> void:
	var frame: Node3D = Node3D.new()
	frame.name = "RadiationBlastDoorframe_%d" % d_idx
	parent.add_child(frame)

	var tz_front: float = -29.96 if d_idx == 0 else -53.24
	var tz_back: float = -30.74 if d_idx == 0 else -54.06
	var t_depth: float = tz_front - tz_back
	var t_cz: float = (tz_front + tz_back) * 0.5
	var portal_hw: float = 1.55
	var seal_top_y: float = 2.872
	var lintel_h: float = 0.36
	var lintel_cy: float = seal_top_y + lintel_h * 0.5
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)

	for sx: float in [-1.0, 1.0]:
		var stag: String = "L" if sx < 0.0 else "R"
		_add_mesh_box(frame, "JambCore_%s" % stag, Vector3(0.18, seal_top_y + lintel_h, t_depth), Vector3(sx * (portal_hw + 0.09), (seal_top_y + lintel_h) * 0.5, t_cz), _mat_cast_iron)
		_add_mesh_box(frame, "JambRubberSeal_%s" % stag, Vector3(0.028, seal_top_y, 0.026), Vector3(sx * (portal_hw - 0.014), seal_top_y * 0.5, door_z + 0.096), _mat_rubber)
		for fz: float in [tz_front + 0.036, tz_back - 0.036]:
			var ftag: String = "F" if fz > t_cz else "B"
			var fsign: float = 1.0 if fz > t_cz else -1.0
			_add_chamfered_panel(frame, "JambFlange_%s_%s" % [stag, ftag], Vector3(0.28, seal_top_y, 0.068), Vector3(sx * (portal_hw + 0.14), seal_top_y * 0.5, fz), _mat_cast_iron, 0.016)
			_add_chamfered_panel(frame, "CornerGusset_%s_%s" % [stag, ftag], Vector3(0.32, lintel_h, 0.068), Vector3(sx * (portal_hw + 0.14), lintel_cy, fz), _mat_cast_iron, 0.014)
			var by: float = 0.32
			while by <= 2.95:
				_bolt_xf.append(Transform3D(rot_x90, Vector3(sx * (portal_hw + 0.17), by, fz + fsign * 0.040)))
				by += 0.36

	var lintel_w: float = portal_hw * 2.0
	_add_mesh_box(frame, "LintelCore", Vector3(lintel_w, lintel_h, t_depth), Vector3(0.0, lintel_cy, t_cz), _mat_cast_iron)
	_add_mesh_box(frame, "LintelRubberSeal", Vector3(lintel_w + 0.02, 0.028, 0.032), Vector3(0.0, seal_top_y - 0.004, door_z + 0.096), _mat_rubber)
	for fz: float in [tz_front + 0.036, tz_back - 0.036]:
		var ftag: String = "F" if fz > t_cz else "B"
		_add_chamfered_panel(frame, "LintelFace_%s" % ftag, Vector3(lintel_w - 0.02, lintel_h, 0.068), Vector3(0.0, lintel_cy, fz), _mat_cast_iron, 0.016)
		_add_mesh_box(frame, "LintelBrow_%s" % ftag, Vector3(lintel_w - 0.04, 0.080, 0.026), Vector3(0.0, seal_top_y + 0.044, fz + (0.044 if fz > t_cz else -0.044)), _mat_hazard_yellow)

	# Threshold sill raised 1.2 cm cleanly above floor PlaneMesh
	_add_chamfered_panel(frame, "ThresholdBeveledSill", Vector3(portal_hw * 2.0 + 0.12, 0.024, t_depth + 0.08), Vector3(0.0, 0.012, t_cz), _mat_tread_plate, 0.010)
	_add_mesh_box(frame, "ThresholdKeeper", Vector3(0.14, 0.012, 0.12), Vector3(0.0, 0.028, door_z), _mat_brass)


func _build_blast_door_leaf(parent: Node3D, d_idx: int, leaf_i: int, door_z: float, open_deg: float) -> Dictionary:
	var is_left: bool = leaf_i == 0
	var dir_x: float = 1.0 if is_left else -1.0
	var leaf_w: float = 1.56
	var cx: float = dir_x * (leaf_w * 0.5)

	var door_root: Node3D = Node3D.new()
	door_root.name = ("RadiationBlastDoor_%d" % d_idx) if is_left else ("RadiationBlastDoor_%d_Right" % d_idx)
	door_root.position = Vector3(-1.55 if is_left else 1.55, 0.0, door_z)
	door_root.rotation_degrees = Vector3(0.0, open_deg if is_left else -open_deg, 0.0)
	parent.add_child(door_root)

	var leaf_iron_bolts: Array[Transform3D] = []
	var leaf_brass_bolts: Array[Transform3D] = []
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)

	# Core armor leaf + top/bottom rubber gaskets
	_add_mesh_box(door_root, "DoorLeaf", Vector3(leaf_w, 2.84, 0.132), Vector3(cx, 1.43, 0.0), _mat_armor_door)
	_add_mesh_box(door_root, "DoorGasketTop", Vector3(leaf_w, 0.024, 0.155), Vector3(cx, 2.862, 0.0), _mat_rubber)
	_add_mesh_box(door_root, "DoorGasketBot", Vector3(leaf_w, 0.026, 0.155), Vector3(cx, 0.013, 0.0), _mat_rubber)

	var astragal_z: float = 0.088 if is_left else -0.088
	_add_chamfered_panel(door_root, "CentralAstragal", Vector3(0.090, 2.82, 0.036), Vector3(dir_x * (leaf_w - 0.012), 1.43, astragal_z), _mat_dark_steel, 0.010)

	# Non-overlapping perimeter stiles, horizontal rails & kickplates on both faces
	for sz: float in [1.0, -1.0]:
		var ftag: String = "F" if sz > 0.0 else "B"
		var fz: float = sz * 0.082
		_add_chamfered_panel(door_root, "ArmorStileJamb_%s" % ftag, Vector3(0.140, 2.82, 0.030), Vector3(dir_x * 0.072, 1.43, fz), _mat_dark_steel, 0.008)
		_add_chamfered_panel(door_root, "ArmorStileMeet_%s" % ftag, Vector3(0.140, 2.82, 0.030), Vector3(dir_x * (leaf_w - 0.072), 1.43, fz), _mat_dark_steel, 0.008)
		var rail_w: float = leaf_w - 0.290
		_add_chamfered_panel(door_root, "ArmorRailTop_%s" % ftag, Vector3(rail_w, 0.12, 0.030), Vector3(cx, 2.77, fz), _mat_dark_steel, 0.008)
		_add_chamfered_panel(door_root, "ArmorRailMid_%s" % ftag, Vector3(rail_w, 0.10, 0.030), Vector3(cx, 1.92, fz), _mat_dark_steel, 0.008)
		_add_chamfered_panel(door_root, "ArmorRailKick_%s" % ftag, Vector3(rail_w, 0.09, 0.030), Vector3(cx, 0.56, fz), _mat_dark_steel, 0.008)
		_add_chamfered_panel(door_root, "Kickplate_%s" % ftag, Vector3(rail_w, 0.44, 0.022), Vector3(cx, 0.28, sz * 0.077), _mat_tread_plate, 0.006)

		var vp_x: float = dir_x * 0.78
		var vp_y: float = 1.62
		_add_mesh_cyl(door_root, "ViewportCollar_%s" % ftag, 0.165, 0.036, Vector3(vp_x, vp_y, sz * 0.084), _mat_dark_steel, Vector3(90.0, 0.0, 0.0), 20)
		_add_mesh_cyl(door_root, "ViewportBezel_%s" % ftag, 0.125, 0.042, Vector3(vp_x, vp_y, sz * 0.088), _mat_brass, Vector3(90.0, 0.0, 0.0), 20)
		_add_mesh_cyl(door_root, "ViewportGlass_%s" % ftag, 0.108, 0.012, Vector3(vp_x, vp_y, sz * 0.106), _mat_wire_glass, Vector3(90.0, 0.0, 0.0), 20)

		var gb_x: float = dir_x * 1.16
		var gb_y: float = 1.18
		_add_mesh_cyl(door_root, "GearboxHousing_%s" % ftag, 0.118, 0.052, Vector3(gb_x, gb_y, sz * 0.090), _mat_dark_steel, Vector3(90.0, 0.0, 0.0), 16)
		_add_mesh_cyl(door_root, "DogRodUp_%s" % ftag, 0.014, 1.32, Vector3(gb_x, 1.84, sz * 0.092), _mat_stainless, Vector3.ZERO, 10)
		_add_mesh_cyl(door_root, "DogRodDn_%s" % ftag, 0.014, 0.84, Vector3(gb_x, 0.74, sz * 0.092), _mat_stainless, Vector3.ZERO, 10)

		var pq_x: float = dir_x * 0.65
		var pq_rot: Vector3 = Vector3.ZERO if sz > 0.0 else Vector3(0.0, 180.0, 0.0)
		_add_plaque(door_root, "BlastDoorPlaque_%s" % ftag, Vector3(pq_x, 2.22, sz * 0.072), pq_rot, 0.76, 0.19, "ГЕРМОЗАТВОР ЦЗ", "ДЗ-4М  •  СЕКТОР 84", Color("#d89c28"), false)
		for by_s: float in [0.24, 0.72, 1.20, 1.68, 2.16, 2.64]:
			leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(dir_x * 0.072, by_s, sz * 0.100)))
			leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(dir_x * (leaf_w - 0.072), by_s, sz * 0.100)))

	for hy: float in [0.44, 1.43, 2.42]:
		var htag: int = int(hy * 10.0)
		_add_mesh_cyl(door_root, "BarrelHinge_%d" % htag, 0.044, 0.28, Vector3(dir_x * 0.018, hy, 0.095), _mat_dark_steel, Vector3.ZERO, 16)
		_add_mesh_cyl(door_root, "HingeCapTop_%d" % htag, 0.048, 0.024, Vector3(dir_x * 0.018, hy + 0.15, 0.095), _mat_brass, Vector3.ZERO, 14)
		_add_chamfered_panel(door_root, "HingeStrap_%d" % htag, Vector3(0.42, 0.11, 0.028), Vector3(dir_x * 0.23, hy, 0.104), _mat_dark_steel, 0.008)

	var wheel_pivot: Node3D = Node3D.new()
	wheel_pivot.name = ("BlastDoorWheelPivot_%d" % d_idx) if is_left else ("BlastDoorWheelPivot_%d_R" % d_idx)
	wheel_pivot.position = Vector3(dir_x * 1.16, 1.18, 0.0)
	wheel_pivot.rotation_degrees.z = 180.0 if is_left else -180.0
	door_root.add_child(wheel_pivot)
	for side_z: float in [1.0, -1.0]:
		var wz: float = side_z * 0.175
		_add_mesh_cyl(wheel_pivot, "WheelShaft_%d" % int(side_z), 0.042, 0.13, Vector3(0.0, 0.0, side_z * 0.12), _mat_brass, Vector3(90.0, 0.0, 0.0), 14)
		_add_mesh_torus(wheel_pivot, "WheelRim_%d" % int(side_z), 0.205, 0.240, Vector3(0.0, 0.0, wz), _mat_alarm_red, Vector3(90.0, 0.0, 0.0), 24, 10)
		for si: int in range(3):
			_add_mesh_cyl(wheel_pivot, "WheelSpoke_%d_%d" % [int(side_z), si], 0.014, 0.42, Vector3(0.0, 0.0, wz), _mat_alarm_red, Vector3(0.0, 0.0, float(si) * 60.0), 8)
		_add_mesh_cyl(wheel_pivot, "WheelCrankKnob_%d" % int(side_z), 0.017, 0.078, Vector3(0.18, 0.12, wz + side_z * 0.036), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 10)

	_spawn_mm_cyls(door_root, "LeafIronBoltsMM", 0.015, 0.020, leaf_iron_bolts, _mat_dark_steel, 6, false)
	_spawn_mm_cyls(door_root, "LeafBrassBoltsMM", 0.013, 0.018, leaf_brass_bolts, _mat_brass, 6, false)
	_bolt_count += leaf_iron_bolts.size() + leaf_brass_bolts.size()

	var door_body: AnimatableBody3D = AnimatableBody3D.new()
	door_body.name = ("RadiationDoorBody_%d" % d_idx) if is_left else ("RadiationDoorBody_%d_R" % d_idx)
	door_body.sync_to_physics = false
	door_body.collision_layer = (1 << 0) | (1 << 1)
	door_body.collision_mask = 0
	door_root.add_child(door_body)
	var door_cs: CollisionShape3D = CollisionShape3D.new()
	var door_box: BoxShape3D = BoxShape3D.new()
	door_box.size = Vector3(leaf_w + 0.04, 2.86, 0.22)
	door_cs.shape = door_box
	door_cs.position = Vector3(cx, 1.43, 0.0)
	door_body.add_child(door_cs)
	_proxy_count += 1

	var wheel_body: StaticBody3D = StaticBody3D.new()
	wheel_body.name = ("RadiationDoorWheelInteract_%d" % d_idx) if is_left else ("RadiationDoorWheelInteract_%d_R" % d_idx)
	wheel_body.collision_layer = (1 << 1)
	wheel_body.collision_mask = 0
	wheel_pivot.add_child(wheel_body)
	var wheel_cs: CollisionShape3D = CollisionShape3D.new()
	var wheel_cyl: CylinderShape3D = CylinderShape3D.new()
	wheel_cyl.radius = 0.26
	wheel_cyl.height = 0.44
	wheel_cs.shape = wheel_cyl
	wheel_cs.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	wheel_body.add_child(wheel_cs)
	_proxy_count += 1

	return {
		"pivot": door_root,
		"wheel": wheel_pivot,
		"collider": door_body,
		"wheel_collider": wheel_body,
	}


func _build_dosimetry_portal_rzb04() -> void:
	# Walk-through РЗБ-04 portal at Z = -44.00 (framing Drain Trench North; X = ±1.76 -> 3.16m wide center aisle!)
	var rzb: Node3D = Node3D.new()
	rzb.name = "NorthDosimetryPortalRZB04"
	rzb.position = Vector3(0.0, 0.0, TRENCH_N_Z)
	add_child(rzb)

	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	for side_sign: float in [-1.0, 1.0]:
		var tag: String = "W" if side_sign < 0.0 else "E"
		var px: float = side_sign * 1.76
		var in_dir: float = -side_sign
		var in_rot_y: float = -90.0 if side_sign > 0.0 else 90.0
		_add_mesh_box(rzb, "BasePlate_%s" % tag, Vector3(0.40, 0.032, 0.48), Vector3(px, 0.016, 0.0), _mat_cast_iron)
		_add_mesh_box(rzb, "Column_%s" % tag, Vector3(0.28, 2.24, 0.36), Vector3(px, 1.15, 0.0), _mat_armor_door)
		_add_mesh_box(rzb, "Hood_%s" % tag, Vector3(0.32, 0.16, 0.40), Vector3(px, 2.34, 0.0), _mat_cast_iron)
		_add_mesh_cyl(rzb, "GreenLamp_%s" % tag, 0.016, 0.024, Vector3(px + in_dir * 0.145, 1.88, -0.06), _mat_jewel_green, Vector3(0.0, 0.0, 90.0), 12)
		_add_mesh_cyl(rzb, "AmberLamp_%s" % tag, 0.016, 0.024, Vector3(px + in_dir * 0.145, 1.88, 0.06), _mat_jewel_amber, Vector3(0.0, 0.0, 90.0), 12)
		_add_plaque(rzb, "RZBPlate_%s" % tag, Vector3(px + in_dir * 0.142, 2.04, 0.0), Vector3(0.0, in_rot_y, 0.0), 0.28, 0.09, "РЗБ-04", "КОНТРОЛЬ", Color("#e0a626"), false)
		_add_mesh_cyl(rzb, "TopConduit_%s" % tag, 0.020, 1.18, Vector3(px, 3.00, 0.0), _mat_galvanized, Vector3.ZERO, 10)
		_add_box_proxy("NorthRZBProxy_%s" % tag, Vector3(0.36, 2.40, 0.42), Vector3(px, 1.20, TRENCH_N_Z))
		for bz_o: float in [-0.19, 0.19]:
			_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(px + in_dir * 0.15, 0.040, TRENCH_N_Z + bz_o)))

	_add_mesh_box(rzb, "PortalArchBridge", Vector3(3.60, 0.34, 0.44), Vector3(0.0, 2.58, 0.0), _mat_dado_green)
	_add_mesh_box(rzb, "PortalArchStripe", Vector3(3.62, 0.065, 0.46), Vector3(0.0, 2.40, 0.0), _mat_hazard_yellow)
	_add_plaque(rzb, "ArchPlaque_S", Vector3(0.0, 2.58, 0.225), Vector3.ZERO, 1.60, 0.24, "КОНТРОЛЬ РАДИАЦИИ", "РЗБ-04  •  СЕКТОР 84", Color("#ffb000"), false)
	_add_plaque(rzb, "ArchPlaque_N", Vector3(0.0, 2.58, -0.225), Vector3(0.0, 180.0, 0.0), 1.60, 0.24, "КОНТРОЛЬ РАДИАЦИИ", "РЕАКТОРНЫЙ ЗАЛ  ↑", Color("#ffb000"), false)
	_bolt_xf.append(Transform3D(rot_x90, Vector3(-1.45, 2.58, TRENCH_N_Z + 0.23)))


func _build_technical_side_doors() -> void:
	var doors_root: Node3D = Node3D.new()
	doors_root.name = "TechnicalSideDoors"
	add_child(doors_root)

	var specs: Array[Array] = [
		[-CORR_HALF_W, -1.0, -36.0, "ЩИТОВАЯ • 0.4 кВ", "ВХОД ЗАПРЕЩЁН", true],
		[CORR_HALF_W, 1.0, -45.0, "ВЕНТКАМЕРА №4", "ПРИТОЧНАЯ ВЕНТИЛЯЦИЯ", false],
		[-CORR_HALF_W, -1.0, -48.0, "ДЕЗАКТИВАЦИЯ", "САНИТАРНЫЙ ШЛЮЗ", false],
	]
	var rot_z90: Basis = Basis(Vector3.FORWARD, PI * 0.5)

	for idx: int in range(specs.size()):
		var wx: float = float(specs[idx][0])
		var side_sign: float = float(specs[idx][1])
		var wz: float = float(specs[idx][2])
		var title_t: String = str(specs[idx][3])
		var sub_t: String = str(specs[idx][4])
		var pilot_red: bool = bool(specs[idx][5])
		var fdir: float = -side_sign
		var rot_y: float = 90.0 if side_sign < 0.0 else -90.0

		var d_node: Node3D = Node3D.new()
		d_node.name = "NorthTechDoor_%d" % idx
		d_node.position = Vector3(wx, 0.0, wz)
		doors_root.add_child(d_node)

		_add_mesh_box(d_node, "FramePostN", Vector3(0.16, 2.34, 0.14), Vector3(fdir * 0.08, 1.17, -0.60), _mat_cast_iron)
		_add_mesh_box(d_node, "FramePostS", Vector3(0.16, 2.34, 0.14), Vector3(fdir * 0.08, 1.17, 0.60), _mat_cast_iron)
		_add_mesh_box(d_node, "FrameHeader", Vector3(0.18, 0.15, 1.36), Vector3(fdir * 0.09, 2.31, 0.0), _mat_cast_iron)
		_add_mesh_box(d_node, "ThresholdSill", Vector3(0.22, 0.032, 1.34), Vector3(fdir * 0.10, 0.016, 0.0), _mat_cast_iron)
		_add_mesh_box(d_node, "DoorLeafCore", Vector3(0.065, 2.18, 1.02), Vector3(fdir * 0.045, 1.11, 0.0), _mat_armor_door)
		_add_mesh_box(d_node, "DoorKickPlate", Vector3(0.022, 0.40, 0.94), Vector3(fdir * 0.090, 0.24, 0.0), _mat_ribbed_steel)
		_add_mesh_box(d_node, "WindowBezelT", Vector3(0.044, 0.05, 0.36), Vector3(fdir * 0.098, 1.795, 0.0), _mat_cast_iron)
		_add_mesh_box(d_node, "WindowBezelB", Vector3(0.044, 0.05, 0.36), Vector3(fdir * 0.098, 1.405, 0.0), _mat_cast_iron)
		_add_mesh_box(d_node, "WindowBezelN", Vector3(0.044, 0.34, 0.05), Vector3(fdir * 0.098, 1.60, -0.155), _mat_cast_iron)
		_add_mesh_box(d_node, "WindowBezelS", Vector3(0.044, 0.34, 0.05), Vector3(fdir * 0.098, 1.60, 0.155), _mat_cast_iron)
		_add_mesh_box(d_node, "WindowBack", Vector3(0.012, 0.34, 0.26), Vector3(fdir * 0.086, 1.60, 0.0), _mat_interior_amber)
		_add_mesh_box(d_node, "WindowGlass", Vector3(0.014, 0.34, 0.26), Vector3(fdir * 0.110, 1.60, 0.0), _mat_wire_glass)
		_add_mesh_box(d_node, "DoorHandle", Vector3(0.026, 0.026, 0.15), Vector3(fdir * 0.145, 1.00, 0.36), _mat_brass)
		for hy: float in [0.40, 1.14, 1.88]:
			_add_mesh_cyl(d_node, "DoorHinge_%d" % int(hy * 100.0), 0.022, 0.12, Vector3(fdir * 0.120, hy, -0.52), _mat_cast_iron, Vector3.ZERO, 10)
			_bolt_xf.append(Transform3D(rot_z90, Vector3(wx + fdir * 0.165, hy, wz + 0.60)))

		var pilot_mat: StandardMaterial3D = _mat_beacon_red if pilot_red else _mat_jewel_green
		_spawn_cage_lamp(d_node, "DoorPilotLamp", Vector3(fdir * 0.005, 2.56, 0.0), Vector3(0.0, rot_y, 0.0), Vector3(0.85, 0.85, 0.85), pilot_mat)
		_add_plaque(doors_root, "NorthSideDoorPlaque_%d" % idx, Vector3(wx + fdir * 0.095, 1.98, wz), Vector3(0.0, rot_y, 0.0), 0.72, 0.18, title_t, sub_t, Color("#ff2a2a") if pilot_red else Color("#ffb000"), false)


func _apply_cad_material_slots(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				var sname: String = smat.resource_name.to_lower() if smat != null else mi.name.to_lower()
				for key_var: Variant in slot_map.keys():
					var key: String = str(key_var).to_lower()
					if sname == key or sname.contains(key):
						mi.set_surface_override_material(si, slot_map[key_var] as Material)
						break
	for ch: Node in node.get_children():
		_apply_cad_material_slots(ch, slot_map)


func _spawn_cage_lamp(parent: Node3D, l_name: String, pos: Vector3, rot_deg: Vector3, sc: Vector3, globe_mat: Material) -> void:
	var lamp_scene: PackedScene = load(PATH_CAGE_LAMP_GLB) as PackedScene
	if lamp_scene == null:
		return
	var inst: Node3D = lamp_scene.instantiate() as Node3D
	inst.name = l_name
	inst.position = pos
	inst.rotation_degrees = rot_deg
	inst.scale = sc
	parent.add_child(inst)
	_apply_cad_material_slots(inst, {
		"cast_iron": _mat_cast_iron,
		"chrome": _mat_stainless,
		"brass": _mat_brass,
		"glass_globe": globe_mat,
	})


func _build_corridor_props() -> void:
	var props: Node3D = Node3D.new()
	props.name = "CorridorNightShiftProps"
	add_child(props)

	var cad_glass: StandardMaterial3D = _make_clearcoat_glass_mat(Color(0.74, 0.84, 0.80, 0.24))
	var breaker_scene: PackedScene = load(PATH_BREAKER_SHO4_GLB) as PackedScene
	var crates_scene: PackedScene = load(PATH_LEAD_CRATES_GLB) as PackedScene
	var bench_scene: PackedScene = load(PATH_DECON_BENCH_GLB) as PackedScene
	var bucket_scene: PackedScene = load(PATH_DECON_BUCKET_GLB) as PackedScene
	var fa_scene: PackedScene = load(PATH_FIRST_AID_GLB) as PackedScene
	var dp6_scene: PackedScene = load(PATH_DP6_CABINET_GLB) as PackedScene
	var phone_scene: PackedScene = load(PATH_TASH_PHONE_GLB) as PackedScene

	# 1. Bay 1 (East Wall Z = -32.70): Red Fire Hydrant Cabinet "ПК-4" + Guard Rail
	var fhc: Node3D = Node3D.new()
	fhc.name = "FireHydrantCabinet_PK4"
	fhc.position = Vector3(CORR_HALF_W - 0.14, 1.42, -32.70)
	props.add_child(fhc)
	_add_mesh_box(fhc, "CabBack", Vector3(0.03, 0.78, 0.64), Vector3(0.10, 0.0, 0.0), _mat_cast_iron)
	_add_mesh_box(fhc, "CabBody", Vector3(0.22, 0.76, 0.62), Vector3.ZERO, _mat_alarm_red)
	_add_mesh_box(fhc, "CabGlass", Vector3(0.012, 0.36, 0.28), Vector3(-0.115, 0.04, 0.0), _mat_wire_glass)
	_add_mesh_cyl(props, "PK4_GuardBar", 0.020, 0.84, Vector3(CORR_HALF_W - 0.28, 0.42, -32.70), _mat_hazard_yellow, Vector3(90.0, 0.0, 0.0), 10)
	_add_plaque(props, "PK4_Plaque", Vector3(CORR_HALF_W - 0.26, 1.15, -32.70), Vector3(0.0, -90.0, 0.0), 0.36, 0.12, "ПК-4", "ПОЖАРНЫЙ КРАН", Color("#efe5cc"), false)
	_add_box_proxy("FireHydrantProxy", Vector3(0.32, 1.85, 0.86), Vector3(CORR_HALF_W - 0.16, 0.925, -32.70))

	# 2. Bay 3 West Wall opposite Elevator Portal (Z = -40.00): "ШЛЮЗ-84 • БЛОКИРОВКА" Control Cabinet
	var ctrl: Node3D = Node3D.new()
	ctrl.name = "ElevatorBayInterlockCabinet"
	ctrl.position = Vector3(-CORR_HALF_W + 0.04, 1.48, ELEV_PORTAL_Z_CENTER)
	ctrl.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	props.add_child(ctrl)
	_add_chamfered_panel(ctrl, "CabinetBody", Vector3(0.68, 0.92, 0.18), Vector3(0.0, 0.0, 0.09), _mat_olive_door, 0.018)
	_add_mesh_box(ctrl, "CabinetRecess", Vector3(0.58, 0.74, 0.024), Vector3(0.0, -0.02, 0.184), _mat_cast_iron)
	var jms: Array[Material] = [_mat_beacon_red, _mat_jewel_amber, _mat_jewel_green]
	for ji: int in range(3):
		var jx: float = -0.16 + float(ji) * 0.16
		_add_mesh_cyl(ctrl, "StatusBezel_%d" % ji, 0.022, 0.022, Vector3(jx, 0.02, 0.198), _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
		_add_mesh_cyl(ctrl, "StatusJewel_%d" % ji, 0.015, 0.026, Vector3(jx, 0.02, 0.206), jms[ji], Vector3(90.0, 0.0, 0.0), 12)
	_add_plaque(ctrl, "InterlockPlaque", Vector3(0.0, 0.34, 0.188), Vector3.ZERO, 0.54, 0.11, "ШЛЮЗ-84  •  БЛОКИРОВКА", "ДАВЛЕНИЕ И ГАММА-ФОН", Color("#e0a626"), false)
	for cx_c: float in [-0.16, 0.16]:
		_add_mesh_cyl(ctrl, "CabCondUp_%d" % int(cx_c * 100.0), 0.017, 0.90, Vector3(cx_c, 0.90, 0.07), _mat_galvanized, Vector3.ZERO, 10)
	_add_box_proxy("InterlockCabinetProxy", Vector3(0.24, 1.00, 0.72), Vector3(-CORR_HALF_W + 0.14, 1.48, ELEV_PORTAL_Z_CENTER))

	# Bay 3 West Changing Bench (Z = -38.80) + Decon Mop Bucket (Z = -41.00)
	if bench_scene != null:
		var bench: Node3D = Node3D.new()
		bench.name = "CorridorChangingBench"
		bench.position = Vector3(-1.82, 0.0, -38.80)
		props.add_child(bench)
		var bi: Node3D = bench_scene.instantiate() as Node3D
		bench.add_child(bi)
		_apply_cad_material_slots(bi, {
			"dark_steel": _mat_cast_iron,
			"wood_pine": _mat_wood_bench,
			"galvanized_steel": _mat_galvanized,
			"rubber_boot": _mat_rubber,
			"cast_iron": _mat_cast_iron,
		})
		_add_box_proxy("CorridorBenchProxy", Vector3(0.40, 0.48, 1.30), Vector3(-1.82, 0.24, -38.80))

	if bucket_scene != null:
		var bk: Node3D = Node3D.new()
		bk.name = "DeconBucketAndMop"
		bk.position = Vector3(-1.76, 0.002, -41.05)
		props.add_child(bk)
		var bki: Node3D = bucket_scene.instantiate() as Node3D
		bk.add_child(bki)
		_apply_cad_material_slots(bki, {
			"galvanized_steel": _mat_galvanized,
			"wood_aged": _mat_wood_bench,
			"canvas_wet": _mat_canvas_hose,
			"cast_iron": _mat_cast_iron,
			"enamel_tin": _mat_dado_green,
		})

	# 3. Bay 4 West Wall (Z = -45.45): "АПТЕЧКА" First Aid Cabinet + "ДП-6" Dosimeter (Z = -43.10)
	if fa_scene != null:
		var fa: Node3D = Node3D.new()
		fa.name = "FirstAidCabinet"
		fa.position = Vector3(-CORR_HALF_W + 0.05, 1.26, -45.45)
		props.add_child(fa)
		var fai: Node3D = fa_scene.instantiate() as Node3D
		fai.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		fa.add_child(fai)
		_apply_cad_material_slots(fai, {
			"enamel_cream": _mat_aid_cabinet,
			"alarm_red": _mat_alarm_red,
			"chrome": _mat_stainless,
			"cast_iron": _mat_cast_iron,
			"glass_window": cad_glass,
			"interior_dark": _mat_bakelite,
		})
		_add_plaque(props, "FirstAidPlaque", Vector3(-CORR_HALF_W + 0.04, 1.88, -45.45), Vector3(0.0, 90.0, 0.0), 0.42, 0.11, "АПТЕЧКА", "ПЕРВАЯ ПОМОЩЬ", Color("#e6dec3"), false)

	if dp6_scene != null:
		var dp6: Node3D = Node3D.new()
		dp6.name = "WallDosimeterDP6"
		dp6.position = Vector3(-CORR_HALF_W + 0.05, 1.38, -43.10)
		props.add_child(dp6)
		var dp6i: Node3D = dp6_scene.instantiate() as Node3D
		dp6i.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		dp6.add_child(dp6i)
		_apply_cad_material_slots(dp6i, {
			"enamel_cabinet": _mat_olive_door,
			"cast_iron": _mat_cast_iron,
			"chrome_bezel": _mat_stainless,
			"brass": _mat_brass,
			"bakelite": _mat_bakelite,
			"armored_cable": _mat_dark_steel,
			"glass_window": cad_glass,
			"jewel_red": _mat_beacon_red,
			"jewel_amber": _mat_jewel_amber,
			"jewel_green": _mat_jewel_green,
		})
		_add_plaque(props, "DP6Plaque", Vector3(-CORR_HALF_W + 0.04, 1.94, -43.10), Vector3(0.0, 90.0, 0.0), 0.50, 0.11, "ДП-6  •  ДОЗИМЕТР", "ФОН В НОРМЕ", Color("#ffb000"), false)

	# 4. Bay 5 (Z = -48.00): East Wall "ЩО-4" Breaker Cabinet + Crates
	if breaker_scene != null:
		var bp: Node3D = Node3D.new()
		bp.name = "NorthBreakerCabinet"
		bp.position = Vector3(CORR_HALF_W - 0.05, 1.44, -47.40)
		props.add_child(bp)
		var bpi: Node3D = breaker_scene.instantiate() as Node3D
		bpi.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		bp.add_child(bpi)
		_apply_cad_material_slots(bpi, {
			"enamel_cabinet": _mat_olive_door,
			"cast_iron": _mat_cast_iron,
			"chrome_bezel": _mat_stainless,
			"brass": _mat_brass,
			"bakelite": _mat_bakelite,
			"hazard_yellow": _mat_hazard_yellow,
			"glass_window": cad_glass,
			"jewel_green": _mat_jewel_green,
			"jewel_amber": _mat_jewel_amber,
		})
		_add_plaque(props, "BreakerPlaque", Vector3(CORR_HALF_W - 0.04, 2.04, -47.40), Vector3(0.0, -90.0, 0.0), 0.42, 0.11, "ЩО-4  •  ОСВЕЩЕНИЕ", "220 В", Color("#ffb000"), false)
		_add_box_proxy("BreakerProxy", Vector3(0.32, 0.90, 0.66), Vector3(CORR_HALF_W - 0.16, 1.44, -47.40))

	if crates_scene != null:
		var cr: Node3D = Node3D.new()
		cr.name = "CorridorLeadCrates"
		cr.position = Vector3(1.78, 0.0, -49.10)
		props.add_child(cr)
		var cri: Node3D = crates_scene.instantiate() as Node3D
		cri.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		cr.add_child(cri)
		_apply_cad_material_slots(cri, {
			"wood_crate": _mat_wood_bench,
			"dark_steel": _mat_cast_iron,
			"enamel_grey": _mat_cabinet_grey,
			"hazard_yellow": _mat_hazard_yellow,
			"cast_iron": _mat_cast_iron,
			"brass": _mat_brass,
		})
		_add_box_proxy("CorridorCratesProxy", Vector3(0.58, 0.88, 0.86), Vector3(1.78, 0.44, -49.10))

	# 5. Bay 6 (Z = -51.60): "ТРЕВОГА" Alarm Pull Station + ТАШ-1319 Dispatcher Intercom
	if phone_scene != null:
		var ph: Node3D = Node3D.new()
		ph.name = "NorthBakelitePhone"
		ph.position = Vector3(-CORR_HALF_W + 0.05, 1.44, -51.50)
		props.add_child(ph)
		var phi: Node3D = phone_scene.instantiate() as Node3D
		phi.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		ph.add_child(phi)
		_apply_cad_material_slots(phi, {
			"cast_iron": _mat_cast_iron,
			"bakelite": _mat_bakelite,
			"brass": _mat_brass,
			"chrome": _mat_stainless,
			"rubber_cord": _mat_rubber,
			"enamel_cream": _mat_aid_cabinet,
			"enamel_mug": _mat_gost_blue,
			"wood_pencil": _mat_wood_bench,
		})
		_add_plaque(props, "NorthPhonePlaque", Vector3(-CORR_HALF_W + 0.04, 1.94, -51.50), Vector3(0.0, 90.0, 0.0), 0.42, 0.11, "ДИСПЕТЧЕР", "РЕАКТОРНЫЙ ЦЕХ  №04", Color("#ffb000"), false)

	var alarm_box: Node3D = Node3D.new()
	alarm_box.name = "NorthAlarmPullStation"
	alarm_box.position = Vector3(CORR_HALF_W - 0.04, 1.46, -51.50)
	alarm_box.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	props.add_child(alarm_box)
	_add_mesh_box(alarm_box, "AlarmBackBoard", Vector3(0.52, 0.66, 0.024), Vector3(0.0, 0.0, 0.012), _mat_cast_iron)
	_add_chamfered_panel(alarm_box, "AlarmHousing", Vector3(0.20, 0.28, 0.09), Vector3(0.0, -0.06, 0.064), _mat_alarm_red, 0.012)
	_add_mesh_box(alarm_box, "AlarmGlass", Vector3(0.12, 0.12, 0.014), Vector3(0.0, -0.06, 0.112), _mat_wire_glass)
	_add_mesh_cyl(alarm_box, "AlarmJewel", 0.014, 0.020, Vector3(0.0, 0.05, 0.114), _mat_beacon_red, Vector3(90.0, 0.0, 0.0), 10)
	_add_plaque(alarm_box, "AlarmSign", Vector3(0.0, 0.20, 0.024), Vector3.ZERO, 0.34, 0.11, "ТРЕВОГА", "ВЫЗОВ БЛОКИРОВКИ", Color("#ff4c3b"), false)


func _build_lighting_fixtures() -> void:
	var lights_root: Node3D = Node3D.new()
	lights_root.name = "NorthCorridorChiaroscuroLights"
	add_child(lights_root)

	# 6 Caged Ceiling ЛСП-2х40 Fixtures (one centered in every 4.0m bay)
	var louver_gobo: Texture2D = Sector84Volumetrics.load_louver_fluorescent_gobo()
	var bay_zs: Array[float] = [-32.0, -36.0, -40.0, -44.0, -48.0, -52.0]
	for i: int in range(bay_zs.size()):
		var fz: float = bay_zs[i]
		var cast_shad: bool = (i == 2)  # Single hero shadow light in Elevator Bay keeps 4K >= 60 FPS
		var unit: Node3D = Node3D.new()
		unit.name = "NorthCeilingLSP_%d" % i
		unit.position = Vector3(0.0, CORR_HEIGHT - 0.15, fz)
		lights_root.add_child(unit)

		_add_mesh_box(unit, "CeilingJBox", Vector3(0.14, 0.05, 0.18), Vector3(0.0, 0.12, 0.0), _mat_cast_iron)
		for sz_r: float in [-0.46, 0.46]:
			_add_mesh_cyl(unit, "DropRod_%d" % int(sz_r * 100.0), 0.009, 0.15, Vector3(0.0, 0.08, sz_r), _mat_cast_iron, Vector3.ZERO, 8)
		_add_mesh_box(unit, "ReflectorTop", Vector3(0.28, 0.048, 1.34), Vector3(0.0, 0.01, 0.0), _mat_olive_door)
		for sx_w: float in [-1.0, 1.0]:
			_add_mesh_box(unit, "ReflectorWing_%d" % int(sx_w), Vector3(0.11, 0.018, 1.32), Vector3(sx_w * 0.16, -0.025, 0.0), _mat_olive_door, Vector3(0.0, 0.0, -sx_w * 28.0))
		for ez: float in [-0.67, 0.67]:
			_add_mesh_box(unit, "EndCap_%d" % int(ez * 100.0), Vector3(0.32, 0.10, 0.048), Vector3(0.0, -0.02, ez), _mat_cast_iron)
		for cg_z: float in [-0.45, -0.15, 0.15, 0.45]:
			_add_mesh_box(unit, "CageRib_%d" % int(cg_z * 100.0), Vector3(0.26, 0.010, 0.012), Vector3(0.0, -0.086, cg_z), _mat_cast_iron)
		for cg_x: float in [-0.11, 0.11]:
			_add_mesh_box(unit, "CageRail_%d" % int(cg_x * 100.0), Vector3(0.010, 0.010, 1.28), Vector3(cg_x, -0.086, 0.0), _mat_cast_iron)

		for tx: float in [-0.055, 0.055]:
			var t_mi: MeshInstance3D = _add_mesh_cyl(unit, "Tube_%d" % int(tx * 1000.0), 0.019, 1.22, Vector3(tx, -0.042, 0.0), _mat_lamp_bulb, Vector3(90.0, 0.0, 0.0), 10)
			t_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		var spot: SpotLight3D = SpotLight3D.new()
		spot.name = "NorthCorridorSpot_%d" % i
		spot.position = Vector3(0.0, -0.10, 0.0)
		spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		spot.light_color = Color("#eda962")
		var base_e: float = (34.0 if i == 2 else 28.0) * 1.15
		spot.light_energy = base_e
		spot.spot_range = 10.2
		spot.spot_angle = 62.0
		spot.spot_attenuation = 1.65
		spot.light_specular = 1.35
		spot.light_volumetric_fog_energy = 1.10 if i == 2 else 0.72
		if louver_gobo != null:
			spot.light_projector = louver_gobo
		spot.shadow_enabled = cast_shad
		if cast_shad:
			spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
			spot.shadow_bias = 0.05
			spot.light_size = 0.22
			spot.shadow_blur = 1.35
		spot.distance_fade_enabled = true
		spot.distance_fade_begin = 30.0
		spot.distance_fade_length = 8.0
		unit.add_child(spot)

		var bounce: OmniLight3D = OmniLight3D.new()
		bounce.name = "NorthCorridorFill_%d" % i
		bounce.position = Vector3(0.0, -0.45, 0.0)
		bounce.light_color = Color("#eda962")
		var b_e: float = 1.25 if i == 2 else 1.05
		bounce.light_energy = b_e
		bounce.omni_range = 5.6
		bounce.omni_attenuation = 1.75
		bounce.shadow_enabled = false
		bounce.light_volumetric_fog_energy = 0.0
		bounce.distance_fade_enabled = true
		bounce.distance_fade_begin = 28.0
		bounce.distance_fade_length = 8.0
		unit.add_child(bounce)

		_facility_lights.append({"light": spot, "base": base_e})
		_facility_lights.append({"light": bounce, "base": b_e})


func _build_corridor_decals() -> void:
	var decals_root: Node3D = Node3D.new()
	decals_root.name = "NorthCorridorDecals"
	add_child(decals_root)

	var cw: int = 512
	var ch: int = 128
	var c_alb: Image = Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	var c_orm: Image = Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	var y_col: Color = Color("#b88418")
	var d_col: Color = Color("#131413")
	for y: int in range(ch):
		var vy: float = float(y) / float(ch - 1)
		for x: int in range(cw):
			var ux: float = float(x) / float(cw - 1)
			var is_y: bool = fposmod(ux * 10.0 + vy * 1.15, 1.0) < 0.50
			var wear: float = fposmod(sin(float(x) * 0.73 + float(y) * 1.41) * 9143.2, 1.0)
			var fade: float = smoothstep(0.03, 0.16, vy) * (1.0 - smoothstep(0.84, 0.97, vy))
			var col: Color = y_col if is_y else d_col
			var a: float = clampf(fade * lerpf(0.55, 0.95, wear) * 0.82, 0.0, 0.85)
			c_alb.set_pixel(x, y, Color(col.r, col.g, col.b, a))
			c_orm.set_pixel(x, y, Color(0.90, 0.74 if is_y else 0.84, 0.02, a))
	c_alb.generate_mipmaps()
	c_orm.generate_mipmaps()
	var chev_alb: ImageTexture = ImageTexture.create_from_image(c_alb)
	var chev_orm: ImageTexture = ImageTexture.create_from_image(c_orm)
	_procedural_textures.append(chev_alb)
	_procedural_textures.append(chev_orm)

	for cz: float in [-31.02, -31.74, -32.66, -43.54, -44.46, -52.98]:
		var d: Decal = Decal.new()
		d.name = "HazardChevron_%d" % int(-cz * 100.0)
		d.position = Vector3(0.0, 0.04, cz)
		d.size = Vector3(3.15, 0.22, 0.22)
		d.texture_albedo = chev_alb
		d.texture_orm = chev_orm
		d.albedo_mix = 0.84
		d.distance_fade_enabled = true
		d.distance_fade_begin = 26.0
		d.distance_fade_length = 8.0
		decals_root.add_child(d)
		_all_decals.append(d)
		_decal_count += 1


func _flush_batched_hex_bolts() -> void:
	_spawn_mm_cyls(self, "NorthHallIronBoltsMM", 0.015, 0.022, _bolt_xf, _mat_cast_iron, 6, false)
	_spawn_mm_cyls(self, "NorthHallBrassBoltsMM", 0.012, 0.018, _brass_bolt_xf, _mat_brass, 6, false)
	_bolt_count += _bolt_xf.size() + _brass_bolt_xf.size()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode or _airlock_doors.is_empty():
		return

	if event.is_action_pressed("interact"):
		var ray_pos: Vector2 = get_viewport().get_visible_rect().size * 0.5
		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			ray_pos = get_viewport().get_mouse_position()
		var hit_info: Vector2i = _raycast_door_info(ray_pos, AIRLOCK_INTERACT_RANGE_M)
		if hit_info.x >= 0:
			_toggle_door(hit_info.x)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var sp: Vector2 = mb.position
				if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
					sp = get_viewport().get_visible_rect().size * 0.5
				var hit_info: Vector2i = _raycast_door_info(sp, AIRLOCK_INTERACT_RANGE_M)
				if hit_info.x >= 0:
					_begin_door_drag(hit_info.x, float(hit_info.y))
					get_viewport().set_input_as_handled()
			elif _dragging_door_idx >= 0:
				_end_door_drag()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _dragging_door_idx >= 0:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_door_drag(mm.relative)
		get_viewport().set_input_as_handled()


func _raycast_door_info(screen_pos: Vector2, max_dist: float) -> Vector2i:
	var vp: Viewport = get_viewport()
	if vp == null:
		return Vector2i(-1, 1)
	var cam: Camera3D = vp.get_camera_3d()
	if cam == null:
		return Vector2i(-1, 1)
	var world: World3D = get_world_3d()
	if world == null:
		return Vector2i(-1, 1)
	var r_from: Vector3 = cam.project_ray_origin(screen_pos)
	var r_to: Vector3 = r_from + cam.project_ray_normal(screen_pos) * max_dist
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(r_from, r_to, (1 << 0) | (1 << 1))
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return Vector2i(-1, 1)
	var col: Object = hit.get("collider")
	if col == null:
		return Vector2i(-1, 1)
	for i: int in range(_airlock_doors.size()):
		var entry: Dictionary = _airlock_doors[i]
		if col == entry.get("collider") or col == entry.get("wheel_collider"):
			return Vector2i(i, 1)
		if col == entry.get("collider_r") or col == entry.get("wheel_collider_r"):
			return Vector2i(i, -1)
	return Vector2i(-1, 1)


func _is_player_blocking_door_close(idx: int) -> bool:
	if idx < 0 or idx >= _airlock_doors.size():
		return false
	var op: CharacterBody3D = get_parent().get_node_or_null("OperatorPlayer") as CharacterBody3D if get_parent() != null else null
	if op == null:
		return false
	var door_z: float = float(_airlock_doors[idx].get("door_z", -30.40))
	return absf(op.global_position.z - door_z) < 0.72 and absf(op.global_position.x) < 1.80


func _kill_door_tweens(entry: Dictionary) -> void:
	for k: String in ["tween", "tween_r", "wheel_tween", "wheel_tween_r", "sfx_tween"]:
		var tw: Tween = entry.get(k) as Tween
		if tw != null and tw.is_valid():
			tw.kill()
		entry[k] = null


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _airlock_doors.is_empty() or delta <= 0.0:
		return
	var playback_ok: bool = TurbineHallAudioRig3D.is_audio_playback_supported()
	var smooth_step: float = clampf(delta * 12.0, 0.0, 1.0)
	for entry: Dictionary in _airlock_doors:
		var pivot: Node3D = entry.get("pivot") as Node3D
		var hp: AudioStreamPlayer3D = entry.get("hinge_player") as AudioStreamPlayer3D
		if not is_instance_valid(pivot):
			continue
		var cur_deg: float = pivot.rotation_degrees.y
		var prev_deg: float = float(entry.get("prev_rot_deg", cur_deg))
		entry["prev_rot_deg"] = cur_deg
		var inst_vel: float = absf(cur_deg - prev_deg) / delta
		var smoothed_vel: float = lerpf(float(entry.get("ang_vel_smoothed", 0.0)), inst_vel, smooth_step)
		entry["ang_vel_smoothed"] = smoothed_vel

		if not is_instance_valid(hp):
			continue
		if smoothed_vel > 4.0:
			var speed_norm: float = clampf((smoothed_vel - 4.0) / 140.0, 0.0, 1.0)
			hp.volume_db = lerpf(-34.0, -5.5, speed_norm)
			hp.pitch_scale = lerpf(0.85, 1.16, speed_norm)
			if playback_ok and hp.stream != null and not hp.playing:
				hp.play()
		else:
			hp.volume_db = move_toward(hp.volume_db, -60.0, delta * 90.0)
			if hp.volume_db <= -59.5 and hp.playing:
				hp.stop()


func _compute_door_screen_dir(idx: int, leaf_sign: float = 1.0) -> Vector2:
	var cam: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
	if cam == null or idx < 0 or idx >= _airlock_doors.size():
		return Vector2(1.0, 0.0)
	var pivot: Node3D = (_airlock_doors[idx].get("pivot") if leaf_sign > 0.0 else _airlock_doors[idx].get("pivot_r")) as Node3D
	if pivot == null:
		return Vector2(1.0, 0.0)
	var p_open: Vector3 = pivot.to_global(Vector3(-0.35 * leaf_sign, 1.18, -1.22))
	var p_closed: Vector3 = pivot.to_global(Vector3(1.18 * leaf_sign, 1.18, 0.0))
	var delta: Vector2 = cam.unproject_position(p_open) - cam.unproject_position(p_closed)
	if delta.length() < 6.0:
		return Vector2(1.0, 0.0)
	return delta.normalized()


func _begin_door_drag(idx: int, leaf_sign: float = 1.0) -> void:
	var entry: Dictionary = _airlock_doors[idx]
	_kill_door_tweens(entry)
	_dragging_door_idx = idx
	_dragging_leaf_sign = leaf_sign
	_drag_moved = false
	_dragging_screen_dir = _compute_door_screen_dir(idx, leaf_sign)
	var cur_frac: float = float(entry.get("open_frac", 0.0))
	entry["drag_hiss_armed"] = cur_frac < 0.06
	_play_door_variant(idx, _door_bolt_streams, -3.5, 0.94)
	if cur_frac < 0.12:
		_play_door_variant(idx, _door_wheel_streams, -5.5, 0.92)


func _update_door_drag(relative: Vector2) -> void:
	if _dragging_door_idx < 0 or _dragging_door_idx >= _airlock_doors.size():
		return
	var live_dir: Vector2 = _compute_door_screen_dir(_dragging_door_idx, _dragging_leaf_sign)
	_dragging_screen_dir = live_dir
	var entry: Dictionary = _airlock_doors[_dragging_door_idx]
	var cur_frac: float = float(entry.get("open_frac", 0.0))
	var min_frac: float = 0.56 if (_is_player_blocking_door_close(_dragging_door_idx) and cur_frac >= 0.52) else 0.0
	var frac: float = clampf(cur_frac + relative.dot(_dragging_screen_dir) / AIRLOCK_DOOR_DRAG_PIXELS, min_frac, 1.0)
	if absf(frac - cur_frac) > 0.004:
		_drag_moved = true
		entry["open_frac"] = frac
		if bool(entry.get("drag_hiss_armed", false)) and frac >= 0.06:
			entry["drag_hiss_armed"] = false
			_play_door_variant(_dragging_door_idx, _door_seal_streams, -3.0, 1.0)
		elif frac <= 0.03:
			entry["drag_hiss_armed"] = true
		var deg: float = lerpf(0.0, AIRLOCK_DOOR_MAX_DEG, frac)
		var pivot: Node3D = entry.get("pivot") as Node3D
		var pivot_r: Node3D = entry.get("pivot_r") as Node3D
		var wheel: Node3D = entry.get("wheel") as Node3D
		var wheel_r: Node3D = entry.get("wheel_r") as Node3D
		if pivot != null:
			pivot.rotation_degrees.y = deg
		if pivot_r != null:
			pivot_r.rotation_degrees.y = -deg
		if wheel != null:
			wheel.rotation_degrees.z = frac * 180.0
		if wheel_r != null:
			wheel_r.rotation_degrees.z = -frac * 180.0


func _end_door_drag() -> void:
	if _dragging_door_idx < 0 or _dragging_door_idx >= _airlock_doors.size():
		_dragging_door_idx = -1
		return
	var idx: int = _dragging_door_idx
	_dragging_door_idx = -1
	var entry: Dictionary = _airlock_doors[idx]
	var frac: float = float(entry.get("open_frac", 0.0))
	if not _drag_moved:
		_toggle_door(idx)
		return
	if frac < 0.18 and not _is_player_blocking_door_close(idx):
		frac = 0.0
		entry["open_frac"] = 0.0
		var deg: float = 0.0
		var pivot: Node3D = entry.get("pivot") as Node3D
		var pivot_r: Node3D = entry.get("pivot_r") as Node3D
		var wheel: Node3D = entry.get("wheel") as Node3D
		var wheel_r: Node3D = entry.get("wheel_r") as Node3D
		if pivot != null:
			var tw: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(pivot, "rotation_degrees:y", deg, 0.22)
			tw.tween_callback(_on_door_snap_shut.bind(idx))
			entry["tween"] = tw
		if pivot_r != null:
			var tw_r: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw_r.tween_property(pivot_r, "rotation_degrees:y", -deg, 0.22)
			entry["tween_r"] = tw_r
		if wheel != null:
			var wtw: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			wtw.tween_property(wheel, "rotation_degrees:z", 0.0, 0.22)
			entry["wheel_tween"] = wtw
		if wheel_r != null:
			var wtw_r: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			wtw_r.tween_property(wheel_r, "rotation_degrees:z", 0.0, 0.22)
			entry["wheel_tween_r"] = wtw_r
	else:
		_play_door_variant(idx, _door_stop_streams, -5.5, 0.96)


func _on_door_snap_shut(idx: int) -> void:
	_play_door_variant(idx, _door_slam_streams, 0.0, 0.94)
	_play_door_variant(idx, _door_bolt_streams, -2.5, 0.88)


func _toggle_door(idx: int) -> void:
	if idx < 0 or idx >= _airlock_doors.size():
		return
	var entry: Dictionary = _airlock_doors[idx]
	_kill_door_tweens(entry)
	var cur_frac: float = float(entry.get("open_frac", 0.0))
	var opening: bool = cur_frac < 0.50
	if not opening and _is_player_blocking_door_close(idx):
		_play_door_variant(idx, _door_blocked_streams, -1.5, 0.95)
		return
	var target_frac: float = (80.0 / AIRLOCK_DOOR_MAX_DEG) if opening else 0.0
	var target_deg: float = lerpf(0.0, AIRLOCK_DOOR_MAX_DEG, target_frac)
	entry["open_frac"] = target_frac

	if opening:
		_play_door_variant(idx, _door_wheel_streams, -2.5, 1.0)
		var stw_open: Tween = create_tween()
		stw_open.tween_interval(0.14)
		stw_open.tween_callback(_play_door_variant.bind(idx, _door_bolt_streams, -2.0, 1.02))
		stw_open.tween_interval(0.08)
		stw_open.tween_callback(_play_door_variant.bind(idx, _door_seal_streams, -3.0, 1.0))
		entry["sfx_tween"] = stw_open

	var pivot: Node3D = entry.get("pivot") as Node3D
	var pivot_r: Node3D = entry.get("pivot_r") as Node3D
	var wheel: Node3D = entry.get("wheel") as Node3D
	var wheel_r: Node3D = entry.get("wheel_r") as Node3D
	if pivot != null:
		var tw: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(pivot, "rotation_degrees:y", target_deg, 1.05)
		if opening:
			tw.tween_callback(_play_door_variant.bind(idx, _door_stop_streams, -3.0, 0.96))
		else:
			tw.tween_callback(_on_door_close_finish.bind(idx))
		entry["tween"] = tw
	if pivot_r != null:
		var tw_r: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw_r.tween_property(pivot_r, "rotation_degrees:y", -target_deg, 1.05)
		entry["tween_r"] = tw_r
	if wheel != null:
		var wtw: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if not opening:
			wtw.tween_interval(0.65)
		wtw.tween_property(wheel, "rotation_degrees:z", target_frac * 180.0, 0.42)
		entry["wheel_tween"] = wtw
	if wheel_r != null:
		var wtw_r: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if not opening:
			wtw_r.tween_interval(0.65)
		wtw_r.tween_property(wheel_r, "rotation_degrees:z", -target_frac * 180.0, 0.42)
		entry["wheel_tween_r"] = wtw_r


func _on_door_close_finish(idx: int) -> void:
	_play_door_variant(idx, _door_slam_streams, 0.0, 0.94)
	if idx < 0 or idx >= _airlock_doors.size():
		return
	var entry: Dictionary = _airlock_doors[idx]
	var stw: Tween = entry.get("sfx_tween") as Tween
	if stw != null and stw.is_valid():
		stw.kill()
	var nstw: Tween = create_tween()
	nstw.tween_interval(0.10)
	nstw.tween_callback(_play_door_variant.bind(idx, _door_wheel_streams, -3.0, 0.92))
	nstw.tween_interval(0.16)
	nstw.tween_callback(_play_door_variant.bind(idx, _door_bolt_streams, -2.0, 0.86))
	entry["sfx_tween"] = nstw


func _resolve_door_bus(preferred: StringName) -> StringName:
	if AudioServer.get_bus_index(preferred) != -1:
		return preferred
	if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL) != -1:
		return TurbineHallAudioRig3D.BUS_TURBINE_HALL
	return &"Master"


func _load_door_variants(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		if ResourceLoader.exists(p):
			var s: AudioStream = load(p) as AudioStream
			if s != null:
				out.append(s)
	return out


func _load_door_loop(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path) as AudioStream
	if s is AudioStreamWAV:
		(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	return s


func _play_door_variant(idx: int, variants: Array[AudioStream], vol_db: float, pitch_scale: float) -> void:
	if Engine.is_editor_hint() or variants.is_empty() or idx < 0 or idx >= _airlock_doors.size():
		return
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var sp: AudioStreamPlayer3D = _airlock_doors[idx].get("sfx_player") as AudioStreamPlayer3D
	if not is_instance_valid(sp):
		return
	if not sp.playing:
		sp.play()
	var pb: AudioStreamPlaybackPolyphonic = sp.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		var clip: AudioStream = variants[_door_rng.randi_range(0, variants.size() - 1)]
		if clip != null:
			pb.play_stream(clip, 0.0, vol_db, pitch_scale * _door_rng.randf_range(0.97, 1.03))
