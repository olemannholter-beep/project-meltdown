@tool
class_name ApproachHallway3D
extends Node3D

## Sector 84 South NPP Approach Hallway ("Golden Corridor") & Dosimetry Vestibule leading into DRUCKSCHOTT-84.
## Spans Z = +26.00 (flush against South Bulkhead Wall) to Z = +50.25 (24.25m total length).
## Features:
##   - Airlock Vestibule (Z = 26.0..30.25) with recessed drainage trench & sump water, concrete pilasters & ceiling ribs,
##     framed РАДИАЦИОННАЯ БЕЗОПАСНОСТЬ safety board, ДП-64 wall radiation monitor, Bakelite dispatcher intercom w/ shift
##     logbook shelf, guarded manual ПОЖАР alarm station, lead-lined crates, bolted floor cable ramps, & bulkhead sconces
##   - 5-Bay "Golden Corridor" (Z = 30.25..50.25) with weathered Soviet sea-green dado, steel bumper rub-rails, concrete
##     pilasters w/ bolted knee-braces, secondary mid-corridor drainage grate, galvanized HVAC ventilation trunk w/ louvers,
##     overhead foil-lagged GOST pipes + valve drop manifolds, perforated cable tray w/ sagging bundles, & bolted hex hardware
##   - Walk-through РЗБ-04 Dosimetry Portal (Z = 34.0) with 2.50m clear center aisle, Nearest-filtered dials, & status beacons
##   - Hero Armored South Entry Security Door (Z = 50.25) & 3 Overhauled Armored Technical Side Doors (НАСОСНАЯ, ЩИТОВАЯ 6 кВ,
##     САНПРОПУСКНИК) with stepped doorframes, corner gussets, barrel hinges + strap plates, riveted ribbed kickplates,
##     wired-glass viewports w/ steel security grilles, lever handles + deadbolts, hydraulic closers, & illuminated pilot lamps
##   - Lived-in Night-Shift Dressing: ПК-4 Fire Hydrant w/ guard rail, ЩР-84 Electrical Distribution Cabinet, САНПРОПУСКНИК
##     changing bench w/ overshoe rack & mop/decon bucket, АПТЕЧКА cabinet, breaker panel, stacked lead crates, & valve hand-truck
##   - Tri-tone Chiaroscuro caged ЛСП-2х40 lighting (1 shadow caster + 1 50Hz ballast flicker tube), drifting dust motes,
##     crisp high-res floor stencils & distance-faded Forward+ Decals, and 100% analytical Jolt BoxShape3D proxies (trimesh=0)

const Z_PORTAL: float = 26.00
const Z_VEST_END: float = 30.25
const Z_CORRIDOR_END: float = 50.25

const VEST_HALF_W: float = 2.70
const VEST_HEIGHT: float = 3.95
const CORR_HALF_W: float = 2.10
const CORR_HEIGHT: float = 3.65

const PATH_MAT_DIR: String = "res://modules/turbine_hall/materials/"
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

const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_METAL_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"

const PATH_RUSTY_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_CORR_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_CORR_NOR_GL: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_CORR_ARM: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_arm_2k.png"
const PATH_BLUE_DIFF: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_diff_2k.png"
const PATH_BLUE_NOR_GL: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_nor_gl_2k.png"
const PATH_BLUE_ARM: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_CONC_NOR_GL: String = "res://assets/materials/polyhaven/concrete_wall_007/concrete_wall_007_nor_gl_2k.png"
const PATH_CONC_ARM: String = "res://assets/materials/polyhaven/concrete_wall_007/concrete_wall_007_arm_2k.png"
const PATH_WOOD_GRAIN_DIFF: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_diff_2k.png"
const PATH_WOOD_GRAIN_NOR_GL: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_nor_gl_2k.png"
const PATH_WOOD_GRAIN_ARM: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_arm_2k.png"
const PATH_TASH_PHONE_GLB: String = "res://assets/models/shared/soviet_tash1319_wall_phone.glb"
const PATH_DP6_CABINET_GLB: String = "res://assets/models/shared/soviet_dp6_dosimeter_cabinet.glb"
const PATH_DECON_BUCKET_GLB: String = "res://assets/models/shared/soviet_decon_bucket_mop.glb"
const PATH_DECON_BENCH_GLB: String = "res://assets/models/shared/soviet_decon_bench.glb"
const PATH_FIRST_AID_GLB: String = "res://assets/models/shared/soviet_first_aid_aptechka.glb"
const PATH_BREAKER_SHO4_GLB: String = "res://assets/models/shared/soviet_breaker_cabinet_sho4.glb"
const PATH_CAGE_LAMP_GLB: String = "res://assets/models/shared/soviet_bulkhead_cage_lamp.glb"
const PATH_LEAD_CRATES_GLB: String = "res://assets/models/shared/soviet_lead_sample_crates.glb"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const SOUTH_DOOR_MAX_DEG: float = 96.0
const SOUTH_DOOR_DEFAULT_DEG: float = 92.0
const SOUTH_DOOR_DRAG_PIXELS: float = 220.0
const SOUTH_DOOR_INTERACT_RANGE_M: float = 3.6

const PATH_DOOR_WHEEL_SFX: Array[String] = [
	"res://assets/audio/doors/blast_wheel_spin_v01.wav",
	"res://assets/audio/doors/blast_wheel_spin_v02.wav",
]
const PATH_DOOR_UNLATCH_SFX: Array[String] = [
	"res://assets/audio/doors/blast_bolt_unlatch_v01.wav",
	"res://assets/audio/doors/blast_bolt_unlatch_v02.wav",
]
const PATH_DOOR_SEAL_HISS_SFX: Array[String] = [
	"res://assets/audio/doors/blast_seal_hiss_v01.wav",
	"res://assets/audio/doors/blast_seal_hiss_v02.wav",
]
const PATH_DOOR_HINGE_LOOP_SFX: String = "res://assets/audio/doors/blast_hinge_creak_loop.wav"
const PATH_DOOR_SLAM_SFX: Array[String] = [
	"res://assets/audio/doors/blast_door_slam_v01.wav",
	"res://assets/audio/doors/blast_door_slam_v02.wav",
]
const PATH_DOOR_STOP_SFX: Array[String] = [
	"res://assets/audio/doors/blast_door_stop_v01.wav",
	"res://assets/audio/doors/blast_door_stop_v02.wav",
]
const PATH_DOOR_BLOCKED_SFX: Array[String] = [
	"res://assets/audio/doors/blast_door_blocked_v01.wav",
	"res://assets/audio/doors/blast_door_blocked_v02.wav",
]

var _mat_wet_floor: Material
var _mat_concrete_wall: Material
var _mat_concrete_ceiling: Material
var _mat_concrete_plinth: Material
var _mat_dado_green: Material
var _mat_wall_stripe: Material
var _mat_olive_door: Material
var _mat_armor_door: Material
var _mat_door_frame: Material
var _mat_ribbed_steel: Material
var _mat_metal_grate: Material
var _mat_stainless: Material
var _mat_cabinet_grey: Material
var _mat_aid_cabinet: Material
var _mat_canvas_hose: StandardMaterial3D
var _mat_dark_steel: Material
var _mat_cast_iron: Material
var _mat_galvanized: Material
var _mat_foil_pipe: Material
var _mat_hazard_yellow: Material
var _mat_alarm_red: Material
var _mat_gost_blue: Material
var _mat_rubber: Material
var _mat_wood_bench: StandardMaterial3D
var _mat_paper_ledger: StandardMaterial3D
var _mat_brass: Material
var _mat_plaque: Material
var _mat_wire_glass: Material
var _mat_bakelite: Material
var _mat_beacon_red: StandardMaterial3D
var _mat_lamp_bulb: StandardMaterial3D
var _mat_jewel_green: StandardMaterial3D
var _mat_jewel_amber: StandardMaterial3D
var _mat_jewel_red: StandardMaterial3D
var _mat_interior_amber_glow: StandardMaterial3D
var _mat_clear_wire_glass: StandardMaterial3D

var _collision_body: StaticBody3D
var _proxy_count: int = 0
var _bolt_count: int = 0
var _decal_count: int = 0
var _bolt_xf: Array[Transform3D] = []
var _brass_bolt_xf: Array[Transform3D] = []
var _facility_lights: Array[Dictionary] = []
var _flicker_rig: Dictionary = {}
var _procedural_textures: Array[ImageTexture] = []
var _procedural_mats: Array[StandardMaterial3D] = []
var _owned_fog_mats: Array[ShaderMaterial] = []
var _all_decals: Array[Decal] = []
var _cyrillic_font: SystemFont
var _kremlin_font: Font

var _south_door_pivot: Node3D = null
var _south_door_wheel_pivot: Node3D = null
var _south_door_collider: AnimatableBody3D = null
var _south_wheel_interact_body: StaticBody3D = null
var _south_door_open_frac: float = 0.0
var _south_door_dragging: bool = false
var _south_door_drag_screen_dir: Vector2 = Vector2(-1.0, 0.0)
var _prev_south_door_deg: float = 0.0
var _drag_seal_hiss_armed: bool = true
var _south_door_tween: Tween = null
var _south_wheel_tween: Tween = null
var _door_sfx_player: AudioStreamPlayer3D = null
var _door_sfx_poly: AudioStreamPolyphonic = null
var _door_hinge_player: AudioStreamPlayer3D = null
var _door_wheel_streams: Array[AudioStream] = []
var _door_unlatch_streams: Array[AudioStream] = []
var _door_seal_hiss_streams: Array[AudioStream] = []
var _door_hinge_loop_stream: AudioStream = null
var _door_slam_streams: Array[AudioStream] = []
var _door_stop_streams: Array[AudioStream] = []
var _door_blocked_streams: Array[AudioStream] = []
var _door_rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _exit_tree() -> void:
	if _south_door_tween != null and _south_door_tween.is_valid():
		_south_door_tween.kill()
	_south_door_tween = null
	if _south_wheel_tween != null and _south_wheel_tween.is_valid():
		_south_wheel_tween.kill()
	_south_wheel_tween = null
	if is_instance_valid(_door_sfx_player):
		_door_sfx_player.stop()
		_door_sfx_player.stream = null
	_door_sfx_player = null
	_door_sfx_poly = null
	if is_instance_valid(_door_hinge_player):
		_door_hinge_player.stop()
		_door_hinge_player.stream = null
	_door_hinge_player = null
	_door_wheel_streams.clear()
	_door_unlatch_streams.clear()
	_door_seal_hiss_streams.clear()
	_door_hinge_loop_stream = null
	_door_slam_streams.clear()
	_door_stop_streams.clear()
	_door_blocked_streams.clear()
	_south_door_pivot = null
	_south_door_wheel_pivot = null
	_south_door_collider = null
	_south_wheel_interact_body = null
	_mat_clear_wire_glass = null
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
	_owned_fog_mats.clear()
	_procedural_textures.clear()
	_facility_lights.clear()
	_flicker_rig.clear()
	_mat_wood_bench = null
	_mat_canvas_hose = null
	_mat_paper_ledger = null


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()

	_proxy_count = 0
	_bolt_count = 0
	_decal_count = 0
	_bolt_xf.clear()
	_brass_bolt_xf.clear()
	_facility_lights.clear()
	_flicker_rig.clear()
	_all_decals.clear()
	_procedural_mats.clear()
	_owned_fog_mats.clear()
	_procedural_textures.clear()
	_south_door_pivot = null
	_south_door_wheel_pivot = null
	_south_door_collider = null
	_south_wheel_interact_body = null
	_south_door_dragging = false
	_drag_seal_hiss_armed = true
	_south_door_open_frac = 0.0
	_prev_south_door_deg = 0.0
	_door_rng.randomize()

	if not is_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		add_to_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES)

	_init_materials()
	_setup_collision_root()
	_build_corridor_shell_and_floor()
	_build_ribbed_columns_and_ceiling_beams()
	_build_dado_rails_and_floor_ramps()
	_build_overhead_pipes_hvac_and_cable_trays()
	_build_south_entry_door()
	_build_dosimetry_portal_rzb04()
	_build_technical_side_doors()
	_build_vestibule_and_corridor_props()
	_build_corridor_lighting_fixtures()
	_build_corridor_decals()
	_flush_batched_hex_bolts()


func is_dragging() -> bool:
	return _south_door_dragging


func cancel_drag() -> void:
	if _south_door_dragging:
		_end_south_door_drag()


func is_south_door_open() -> bool:
	return _south_door_open_frac > 0.25


func set_south_door_open_immediate(open_frac: float) -> void:
	if _south_door_tween != null and _south_door_tween.is_valid():
		_south_door_tween.kill()
	if _south_wheel_tween != null and _south_wheel_tween.is_valid():
		_south_wheel_tween.kill()
	_south_door_dragging = false
	_south_door_open_frac = clampf(open_frac, 0.0, 1.0)
	if _south_door_pivot != null:
		_south_door_pivot.rotation_degrees.y = lerpf(0.0, SOUTH_DOOR_MAX_DEG, _south_door_open_frac)
		_prev_south_door_deg = _south_door_pivot.rotation_degrees.y
	if _south_door_wheel_pivot != null:
		var latch_t: float = clampf(_south_door_open_frac / 0.14, 0.0, 1.0)
		_south_door_wheel_pivot.rotation_degrees.z = lerpf(0.0, 210.0, latch_t)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _south_door_pivot == null or delta <= 0.0001:
		return
	var cur_deg: float = _south_door_pivot.rotation_degrees.y
	var ang_vel: float = absf(cur_deg - _prev_south_door_deg) / delta
	_prev_south_door_deg = cur_deg
	if not is_instance_valid(_door_hinge_player) or _door_hinge_player.stream == null:
		return
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var bus_idx: int = AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL)
	if bus_idx != -1:
		_door_hinge_player.bus = TurbineHallAudioRig3D.BUS_TURBINE_HALL
	if not _door_hinge_player.playing:
		_door_hinge_player.play()
	if ang_vel > 4.0:
		var vel_t: float = clampf((ang_vel - 4.0) / 140.0, 0.0, 1.0)
		var target_db: float = lerpf(-34.0, -5.5, vel_t)
		var target_pitch: float = lerpf(0.85, 1.16, vel_t)
		_door_hinge_player.volume_db = lerpf(_door_hinge_player.volume_db, target_db, clampf(delta * 14.0, 0.0, 1.0))
		_door_hinge_player.pitch_scale = lerpf(_door_hinge_player.pitch_scale, target_pitch, clampf(delta * 12.0, 0.0, 1.0))
	else:
		_door_hinge_player.volume_db = lerpf(_door_hinge_player.volume_db, -60.0, clampf(delta * 16.0, 0.0, 1.0))


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_bolt_instance_count() -> int:
	return _bolt_count


func get_decal_count() -> int:
	return _decal_count


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_flicker_rig() -> Dictionary:
	return _flicker_rig


func _get_cyrillic_font() -> Font:
	if _cyrillic_font == null:
		_cyrillic_font = SystemFont.new()
		_cyrillic_font.font_names = PackedStringArray(["Bahnschrift", "Arial", "Segoe UI", "DejaVu Sans"])
		_cyrillic_font.font_weight = 700
	return _cyrillic_font


func _get_kremlin_font() -> Font:
	if _kremlin_font == null:
		_kremlin_font = load(PATH_KREMLIN_FONT) as Font
	return _kremlin_font


func _make_enamel_mat(
	shader: Shader,
	diff_tex: Texture2D,
	nor_tex: Texture2D,
	arm_tex: Texture2D,
	rust_diff_tex: Texture2D,
	enamel_hex: String,
	rough: float,
	metal: float,
	chip: float,
	rust_patch: float,
	oil_str: float = 0.62,
	soot_str: float = 0.56,
	uv_s: float = 1.25,
	nrm_str: float = 2.05
) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("enamel_color", Color(enamel_hex))
	mat.set_shader_parameter("primer_color", Color("#68251a"))
	mat.set_shader_parameter("rust_oxide_color", Color("#7c381f"))
	mat.set_shader_parameter("steel_color", Color("#9aa2a8"))
	mat.set_shader_parameter("oil_color", Color("#080a09"))
	mat.set_shader_parameter("base_roughness", rough)
	mat.set_shader_parameter("base_metallic", metal)
	mat.set_shader_parameter("rust_roughness", 0.90)
	mat.set_shader_parameter("oil_roughness", 0.14)
	mat.set_shader_parameter("soot_strength", soot_str)
	mat.set_shader_parameter("rust_patch_amount", rust_patch)
	mat.set_shader_parameter("uv_scale", uv_s)
	mat.set_shader_parameter("triplanar_sharpness", 8.0)
	mat.set_shader_parameter("diffuse_variation", 0.58)
	mat.set_shader_parameter("chip_amount", chip)
	mat.set_shader_parameter("oil_strength", oil_str)
	mat.set_shader_parameter("oil_height_min", 0.0)
	mat.set_shader_parameter("oil_height_max", 3.6)
	mat.set_shader_parameter("normal_strength", nrm_str)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	mat.set_shader_parameter("rust_albedo_tex", rust_diff_tex)
	return mat


func _make_weathered_mat(
	shader: Shader,
	mode: int,
	base_hex: String,
	sec_hex: String,
	uv_s: float,
	nrm_str: float,
	rough: float,
	metal: float,
	wear: float,
	diff_tex: Texture2D,
	nor_tex: Texture2D,
	arm_tex: Texture2D
) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("wear_mode", mode)
	mat.set_shader_parameter("base_color", Color(base_hex))
	mat.set_shader_parameter("secondary_color", Color(sec_hex))
	mat.set_shader_parameter("uv_scale", uv_s)
	mat.set_shader_parameter("triplanar_sharpness", 8.0)
	mat.set_shader_parameter("normal_strength", nrm_str)
	mat.set_shader_parameter("base_roughness", rough)
	mat.set_shader_parameter("base_metallic", metal)
	mat.set_shader_parameter("wear_amount", wear)
	mat.set_shader_parameter("kickplate_y_max", 0.42)
	mat.set_shader_parameter("soot_period_m", 4.0)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	return mat


func _make_triplanar_pbr(
	hex_col: String,
	rough: float,
	metal: float,
	nor_tex: Texture2D,
	arm_tex: Texture2D = null,
	diff_tex: Texture2D = null,
	tri_scale: float = 1.6,
	nrm_scale: float = 1.0
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(hex_col)
	mat.roughness = rough
	mat.metallic = metal
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(tri_scale, tri_scale, tri_scale)
	if diff_tex != null:
		mat.albedo_texture = diff_tex
	if nor_tex != null:
		mat.normal_enabled = true
		mat.normal_texture = nor_tex
		mat.normal_scale = nrm_scale
	if arm_tex != null:
		mat.ao_enabled = true
		mat.ao_texture = arm_tex
		mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.roughness_texture = arm_tex
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	return mat


func _init_materials() -> void:
	# All 22 bespoke 2K Poly Haven CC0 PBR presets from modules/turbine_hall/materials/ (BasisU nor_gl + arm)
	_mat_wet_floor = load(PATH_CORR_FLOOR_MAT) as Material
	_mat_concrete_wall = load(PATH_CORR_UPPER_MAT) as Material
	_mat_concrete_ceiling = load(PATH_CORR_CEILING_MAT) as Material
	_mat_concrete_plinth = load(PATH_CORR_RIB_MAT) as Material
	_mat_dado_green = load(PATH_CORR_DADO_MAT) as Material
	_mat_wall_stripe = load(PATH_CORR_STRIPE_MAT) as Material
	_mat_olive_door = load(PATH_DOOR_OLIVE_MAT) as Material
	_mat_armor_door = load(PATH_DOOR_SLATE_MAT) as Material
	_mat_door_frame = load(PATH_DOOR_FRAME_MAT) as Material
	_mat_cast_iron = _mat_door_frame
	_mat_dark_steel = load(PATH_DOOR_GUNMETAL_MAT) as Material
	_mat_alarm_red = load(PATH_DOOR_CRIMSON_MAT) as Material
	_mat_hazard_yellow = load(PATH_DOOR_CHEVRON_MAT) as Material
	_mat_wire_glass = load(PATH_DOOR_GLASS_MAT) as Material
	_mat_galvanized = load(PATH_CORR_DUCT_MAT) as Material
	_mat_foil_pipe = _mat_galvanized
	_mat_metal_grate = load(PATH_CORR_GRATE_MAT) as Material
	_mat_gost_blue = load(PATH_CORR_GOST_BLUE_MAT) as Material
	_mat_rubber = load(PATH_IND_RUBBER_MAT) as Material
	_mat_brass = load(PATH_IND_BRASS_MAT) as Material
	_mat_plaque = load(PATH_IND_PLAQUE_MAT) as Material
	_mat_aid_cabinet = load(PATH_IND_CREAM_MAT) as Material
	_mat_bakelite = load(PATH_IND_BAKELITE_MAT) as Material
	_mat_stainless = load(PATH_IND_STAINLESS_MAT) as Material

	var enamel_shader: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var weathered_shader: Shader = load(PATH_WEATHERED_METAL_SHADER) as Shader
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR_GL) as Texture2D
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D
	var corr_diff: Texture2D = load(PATH_CORR_DIFF) as Texture2D
	var corr_nor: Texture2D = load(PATH_CORR_NOR_GL) as Texture2D
	var corr_arm: Texture2D = load(PATH_CORR_ARM) as Texture2D
	var blue_diff: Texture2D = load(PATH_BLUE_DIFF) as Texture2D
	var blue_nor: Texture2D = load(PATH_BLUE_NOR_GL) as Texture2D
	var blue_arm: Texture2D = load(PATH_BLUE_ARM) as Texture2D
	var conc_nor: Texture2D = load(PATH_CONC_NOR_GL) as Texture2D
	var conc_arm: Texture2D = load(PATH_CONC_ARM) as Texture2D
	var wood_diff: Texture2D = load(PATH_WOOD_GRAIN_DIFF) as Texture2D
	var wood_nor: Texture2D = load(PATH_WOOD_GRAIN_NOR_GL) as Texture2D
	var wood_arm: Texture2D = load(PATH_WOOD_GRAIN_ARM) as Texture2D

	_mat_ribbed_steel = _make_weathered_mat(weathered_shader, 2, "#353b40", "#4b2414", 1.65, 1.75, 0.46, 0.78, 0.74, corr_diff, corr_nor, corr_arm)
	_mat_cabinet_grey = _mat_armor_door

	# Auxiliary organic/cloth prop materials carrying 2K normal/ORM micro-grain (ZERO flat untextured solids!)
	# Weathered aged Soviet pine plank grain using concrete_layers_02 2K diff/nor_gl/arm (zero flat orange wood!)
	_mat_wood_bench = _make_triplanar_pbr("#3a2f24", 0.84, 0.02, wood_nor, wood_arm, wood_diff, 1.5, 0.95)
	_mat_canvas_hose = _make_triplanar_pbr("#746a54", 0.92, 0.02, conc_nor, conc_arm, null, 3.2, 0.55)
	_mat_paper_ledger = _make_triplanar_pbr("#d8cfb6", 0.92, 0.0, conc_nor, null, null, 4.0, 0.25)

	_mat_beacon_red = StandardMaterial3D.new()
	_mat_beacon_red.albedo_color = Color("#ff2a2a")
	_mat_beacon_red.roughness = 0.20
	_mat_beacon_red.emission_enabled = true
	_mat_beacon_red.emission = Color("#ff2a2a")
	_mat_beacon_red.emission_energy_multiplier = 2.6

	_mat_lamp_bulb = StandardMaterial3D.new()
	_mat_lamp_bulb.albedo_color = Color("#f2c48c")
	_mat_lamp_bulb.roughness = 0.34
	_mat_lamp_bulb.emission_enabled = true
	_mat_lamp_bulb.emission = Color("#eda962")
	_mat_lamp_bulb.emission_energy_multiplier = 1.25

	_mat_jewel_green = StandardMaterial3D.new()
	_mat_jewel_green.albedo_color = Color("#24cc55")
	_mat_jewel_green.roughness = 0.24
	_mat_jewel_green.emission_enabled = true
	_mat_jewel_green.emission = Color("#24cc55")
	_mat_jewel_green.emission_energy_multiplier = 1.55

	_mat_jewel_amber = StandardMaterial3D.new()
	_mat_jewel_amber.albedo_color = Color("#ffb000")
	_mat_jewel_amber.roughness = 0.24
	_mat_jewel_amber.emission_enabled = true
	_mat_jewel_amber.emission = Color("#ffb000")
	_mat_jewel_amber.emission_energy_multiplier = 1.35

	_mat_jewel_red = StandardMaterial3D.new()
	_mat_jewel_red.albedo_color = Color("#ff2a2a")
	_mat_jewel_red.roughness = 0.24
	_mat_jewel_red.emission_enabled = true
	_mat_jewel_red.emission = Color("#ff2a2a")
	_mat_jewel_red.emission_energy_multiplier = 1.45

	_mat_interior_amber_glow = StandardMaterial3D.new()
	_mat_interior_amber_glow.albedo_color = Color("#1e1a12")
	_mat_interior_amber_glow.roughness = 0.85
	_mat_interior_amber_glow.emission_enabled = true
	_mat_interior_amber_glow.emission = Color("#705024")
	_mat_interior_amber_glow.emission_energy_multiplier = 0.35

	_mat_clear_wire_glass = StandardMaterial3D.new()
	_mat_clear_wire_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_clear_wire_glass.albedo_color = Color(0.54, 0.62, 0.56, 0.24)
	_mat_clear_wire_glass.roughness = 0.22
	_mat_clear_wire_glass.metallic = 0.12
	_mat_clear_wire_glass.normal_enabled = true
	_mat_clear_wire_glass.normal_texture = conc_nor
	_mat_clear_wire_glass.normal_scale = 0.18
	_procedural_mats.append(_mat_clear_wire_glass)


func _setup_collision_root() -> void:
	_collision_body = StaticBody3D.new()
	_collision_body.name = "ApproachHallwayCollisionProxies"
	_collision_body.collision_layer = 1
	_collision_body.collision_mask = 0
	add_child(_collision_body)


func _add_box_proxy(proxy_name: String, size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = proxy_name
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position = pos
	cs.rotation_degrees = rot_deg
	_collision_body.add_child(cs)
	_proxy_count += 1


func _add_box_occluder(parent: Node3D, occ_name: String, box_size: Vector3, pos: Vector3) -> OccluderInstance3D:
	var occ: OccluderInstance3D = OccluderInstance3D.new()
	occ.name = occ_name
	var shape: BoxOccluder3D = BoxOccluder3D.new()
	shape.size = box_size
	occ.occluder = shape
	occ.position = pos
	parent.add_child(occ)
	return occ


func _apply_light_distance_fade(light: Light3D, begin_m: float, length_m: float, shadow_m: float = -1.0) -> void:
	light.distance_fade_enabled = true
	light.distance_fade_begin = begin_m
	light.distance_fade_length = length_m
	if shadow_m > 0.0:
		light.distance_fade_shadow = shadow_m


func _add_mesh_box(
	parent: Node3D,
	node_name: String,
	size: Vector3,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_mesh_cyl(
	parent: Node3D,
	node_name: String,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	segs: int = 16
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_mesh_sphere(
	parent: Node3D,
	node_name: String,
	radius: float,
	pos: Vector3,
	mat: Material,
	segs: int = 12
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = segs
	sm.rings = segs / 2
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_floor_slab(parent: Node3D, slab_name: String, x0: float, x1: float, z0: float, z1: float) -> void:
	var w: float = x1 - x0
	var d: float = z1 - z0
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = slab_name
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(w, d)
	pm.subdivide_width = maxi(1, int(round(w / 1.5)))
	pm.subdivide_depth = maxi(1, int(round(d / 1.5)))
	mi.mesh = pm
	mi.material_override = _mat_wet_floor
	mi.position = Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5)
	parent.add_child(mi)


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


func _add_plaque_with_text(
	parent: Node3D,
	p_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	plate_w: float,
	plate_h: float,
	title_txt: String,
	sub_txt: String = "",
	title_col: Color = Color("#ffb000"),
	use_kremlin: bool = false,
	collect_static_bolts: bool = true
) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = p_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	_add_mesh_box(root, "BackingFrame", Vector3(plate_w + 0.032, plate_h + 0.032, 0.015), Vector3(0.0, 0.0, 0.0075), _mat_door_frame)
	_add_mesh_box(root, "EtchedFace", Vector3(plate_w, plate_h, 0.010), Vector3(0.0, 0.0, 0.016), _mat_plaque)

	if collect_static_bolts:
		var root_in_self: Transform3D = _to_self_transform(parent, pos, rot_deg)
		var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
		for sx: float in [-1.0, 1.0]:
			for sy: float in [-1.0, 1.0]:
				var local_b: Vector3 = Vector3(sx * (plate_w * 0.5 - 0.018), sy * (plate_h * 0.5 - 0.018), 0.024)
				_brass_bolt_xf.append(root_in_self * Transform3D(rot_x90, local_b))

	var lbl: Label3D = Label3D.new()
	lbl.name = "TitleLabel"
	lbl.text = title_txt
	lbl.font = _get_kremlin_font() if use_kremlin else _get_cyrillic_font()
	lbl.font_size = 38
	lbl.pixel_size = clampf(plate_h * 0.0108, 0.00062, 0.00142)
	lbl.modulate = title_col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#0c0d0c")
	lbl.shaded = true
	lbl.position = Vector3(0.0, plate_h * 0.16 if not sub_txt.is_empty() else 0.0, 0.026)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var sub: Label3D = Label3D.new()
		sub.name = "SubLabel"
		sub.text = sub_txt
		sub.font = _get_cyrillic_font()
		sub.font_size = 28
		sub.pixel_size = clampf(plate_h * 0.0080, 0.00052, 0.00108)
		sub.modulate = Color("#e6dec3")
		sub.outline_size = 2
		sub.outline_modulate = Color("#0c0d0c")
		sub.shaded = true
		sub.position = Vector3(0.0, -plate_h * 0.22, 0.026)
		root.add_child(sub)
	return root


func _build_drainage_trench(
	parent: Node3D,
	trench_name: String,
	z_center: float,
	span_w: float,
	trench_w: float,
	depth: float,
	mat_sump_water: Material,
	mat_trench_wall: Material
) -> void:
	var half_tw: float = trench_w * 0.5
	_add_mesh_box(parent, "%s_Floor" % trench_name, Vector3(span_w, 0.06, trench_w + 0.04), Vector3(0.0, -depth, z_center), mat_trench_wall)
	_add_mesh_box(parent, "%s_WallN" % trench_name, Vector3(span_w, depth, 0.04), Vector3(0.0, -depth * 0.5, z_center - half_tw), mat_trench_wall)
	_add_mesh_box(parent, "%s_WallS" % trench_name, Vector3(span_w, depth, 0.04), Vector3(0.0, -depth * 0.5, z_center + half_tw), mat_trench_wall)
	_add_mesh_box(parent, "%s_CurbN" % trench_name, Vector3(span_w + 0.04, 0.022, 0.055), Vector3(0.0, 0.008, z_center - half_tw - 0.01), _mat_door_frame)
	_add_mesh_box(parent, "%s_CurbS" % trench_name, Vector3(span_w + 0.04, 0.022, 0.055), Vector3(0.0, 0.008, z_center + half_tw + 0.01), _mat_door_frame)
	# Longitudinal bearing bars under cast-iron slats
	for bar_z: float in [-half_tw * 0.45, half_tw * 0.45]:
		_add_mesh_box(parent, "%s_CrossBar_%d" % [trench_name, int(bar_z * 100.0)], Vector3(span_w - 0.06, 0.014, 0.022), Vector3(0.0, -0.004, z_center + bar_z), _mat_cast_iron)

	var water: MeshInstance3D = MeshInstance3D.new()
	water.name = "%s_SumpWater" % trench_name
	var wpm: PlaneMesh = PlaneMesh.new()
	wpm.size = Vector2(span_w - 0.06, trench_w - 0.04)
	water.mesh = wpm
	water.material_override = mat_sump_water
	water.position = Vector3(0.0, -depth * 0.52, z_center)
	parent.add_child(water)

	var grate_xf: Array[Transform3D] = []
	var gx: float = -span_w * 0.5 + 0.08
	while gx <= span_w * 0.5 - 0.08:
		grate_xf.append(Transform3D(Basis.IDENTITY, Vector3(gx, 0.009, z_center)))
		gx += 0.115
	var mmi_grate: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi_grate.name = "%s_GrateSlatsMM" % trench_name
	var mm_g: MultiMesh = MultiMesh.new()
	mm_g.transform_format = MultiMesh.TRANSFORM_3D
	var gbm: BoxMesh = BoxMesh.new()
	gbm.size = Vector3(0.024, 0.016, trench_w - 0.02)
	mm_g.mesh = gbm
	mm_g.instance_count = grate_xf.size()
	for i: int in range(grate_xf.size()):
		mm_g.set_instance_transform(i, grate_xf[i])
	mmi_grate.multimesh = mm_g
	mmi_grate.material_override = _mat_metal_grate
	mmi_grate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi_grate)


func _build_corridor_shell_and_floor() -> void:
	var shell: Node3D = Node3D.new()
	shell.name = "ApproachCorridorShell"
	add_child(shell)

	# 1. Wet concrete floor slabs cleanly split around TWO real recessed Drainage Trenches:
	#    Trench A (Vestibule, Z = 27.08..27.52) and Trench B (Mid-Corridor, Z = 37.82..38.18)
	_add_floor_slab(shell, "VestibuleFloor_N", -VEST_HALF_W, VEST_HALF_W, Z_PORTAL - 0.05, 27.08)
	_add_floor_slab(shell, "VestibuleFloor_S", -VEST_HALF_W, VEST_HALF_W, 27.52, Z_VEST_END)
	_add_floor_slab(shell, "CorridorFloor_NorthHalf", -CORR_HALF_W, CORR_HALF_W, Z_VEST_END, 37.82)
	_add_floor_slab(shell, "CorridorFloor_SouthHalf", -CORR_HALF_W, CORR_HALF_W, 38.18, Z_CORRIDOR_END)
	_add_floor_slab(shell, "SouthDoorThresholdSlab", -0.86, 0.86, Z_CORRIDOR_END, Z_CORRIDOR_END + 0.50)

	# Continuous Analytical Jolt Floor Proxy (zero gaps or trip seams through South doorway!)
	_add_box_proxy("ApproachFloorProxy", Vector3(VEST_HALF_W * 2.0, 0.40, Z_CORRIDOR_END - Z_PORTAL + 0.85), Vector3(0.0, -0.20, (Z_PORTAL + Z_CORRIDOR_END + 0.25) * 0.5))

	# Sump water & concrete trench cavity materials
	var mat_sump_water: StandardMaterial3D = StandardMaterial3D.new()
	mat_sump_water.albedo_color = Color("#0e1c1e")
	mat_sump_water.roughness = 0.03
	mat_sump_water.metallic = 0.28
	mat_sump_water.clearcoat_enabled = true
	mat_sump_water.clearcoat = 1.0
	mat_sump_water.clearcoat_roughness = 0.04

	var mat_trench_wall: StandardMaterial3D = _make_triplanar_pbr("#161a19", 0.62, 0.04, load(PATH_CONC_NOR_GL) as Texture2D, load(PATH_CONC_ARM) as Texture2D, null, 1.5, 0.9)
	_procedural_mats.append(mat_trench_wall)

	_build_drainage_trench(shell, "VestibuleTrench", 27.30, 5.30, 0.44, 0.28, mat_sump_water, mat_trench_wall)
	_build_drainage_trench(shell, "MidCorridorTrench", 38.00, 4.10, 0.36, 0.24, mat_sump_water, mat_trench_wall)

	# Recessed Steel Floor Expansion Joint Strips every ~4m (breaks up uniform concrete slabs)
	for jz: float in [29.50, 32.00, 36.00, 42.00, 46.00, 49.40]:
		var jw: float = VEST_HALF_W * 2.0 - 0.14 if jz < Z_VEST_END else CORR_HALF_W * 2.0 - 0.14
		_add_mesh_box(shell, "FloorExpJoint_%d" % int(jz * 10.0), Vector3(jw, 0.006, 0.028), Vector3(0.0, 0.002, jz), _mat_cast_iron)

	# 2. Airlock Vestibule Enclosure (Z = 26.00..30.25, W = 5.40m, H = 3.95m)
	var vest_len: float = Z_VEST_END - Z_PORTAL
	var vest_cz: float = (Z_PORTAL + Z_VEST_END) * 0.5
	_add_mesh_box(shell, "VestibuleCeiling", Vector3(VEST_HALF_W * 2.0 + 0.90, 0.40, vest_len + 0.40), Vector3(0.0, VEST_HEIGHT + 0.20, vest_cz), _mat_concrete_ceiling)
	_add_box_proxy("VestCeilingProxy", Vector3(VEST_HALF_W * 2.0 + 0.4, 0.40, vest_len), Vector3(0.0, VEST_HEIGHT + 0.20, vest_cz))

	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	for side_sign: float in [-1.0, 1.0]:
		var wx: float = side_sign * (VEST_HALF_W + 0.25)
		var tag: String = "W" if side_sign < 0.0 else "E"
		_add_mesh_box(shell, "VestWall_%s" % tag, Vector3(0.50, VEST_HEIGHT, vest_len), Vector3(wx, VEST_HEIGHT * 0.5, vest_cz), _mat_concrete_wall)
		_add_mesh_box(shell, "VestDado_%s" % tag, Vector3(0.032, 1.62, vest_len), Vector3(side_sign * (VEST_HALF_W - 0.016), 0.81, vest_cz), _mat_dado_green)
		# Dark steel dado cap molding & weathered dusty ochre wall stripe
		_add_mesh_box(shell, "VestDadoCap_%s" % tag, Vector3(0.052, 0.045, vest_len), Vector3(side_sign * (VEST_HALF_W - 0.026), 1.635, vest_cz), _mat_door_frame)
		_add_mesh_box(shell, "VestStripe_%s" % tag, Vector3(0.038, 0.095, vest_len), Vector3(side_sign * (VEST_HALF_W - 0.019), 1.705, vest_cz), _mat_wall_stripe)
		_add_mesh_box(shell, "VestBaseSkirt_%s" % tag, Vector3(0.075, 0.16, vest_len), Vector3(side_sign * (VEST_HALF_W - 0.0375), 0.08, vest_cz), _mat_concrete_plinth)
		_add_box_proxy("VestWallProxy_%s" % tag, Vector3(0.50, VEST_HEIGHT, vest_len), Vector3(wx, VEST_HEIGHT * 0.5, vest_cz))
		_add_box_occluder(shell, "VestWallOcc_%s" % tag, Vector3(0.26, VEST_HEIGHT - 0.12, vest_len - 0.16), Vector3(side_sign * (VEST_HALF_W + 0.26), VEST_HEIGHT * 0.5, vest_cz))

		# Transition Shoulder Bulkhead at Z = 30.25 narrowing from ±2.70m down to ±2.10m corridor
		_add_mesh_box(shell, "VestStepShoulder_%s" % tag, Vector3(0.85, VEST_HEIGHT, 0.45), Vector3(side_sign * 2.40, VEST_HEIGHT * 0.5, Z_VEST_END + 0.20), _mat_concrete_plinth)
		_add_mesh_box(shell, "VestStepDado_%s" % tag, Vector3(0.60, 1.62, 0.035), Vector3(side_sign * 2.40, 0.81, Z_VEST_END - 0.015), _mat_dado_green)
		_add_mesh_box(shell, "VestStepCap_%s" % tag, Vector3(0.62, 0.045, 0.055), Vector3(side_sign * 2.40, 1.635, Z_VEST_END - 0.022), _mat_door_frame)
		_add_mesh_box(shell, "VestStepStripe_%s" % tag, Vector3(0.60, 0.095, 0.042), Vector3(side_sign * 2.40, 1.705, Z_VEST_END - 0.018), _mat_wall_stripe)
		# Heavy bolted steel corner armor L-guard & lower hazard chevron bumper on shoulder inner corner!
		_add_mesh_box(shell, "ShoulderCornerArmorN_%s" % tag, Vector3(0.14, CORR_HEIGHT, 0.036), Vector3(side_sign * 2.13, CORR_HEIGHT * 0.5, Z_VEST_END - 0.03), _mat_door_frame)
		_add_mesh_box(shell, "ShoulderCornerArmorIn_%s" % tag, Vector3(0.036, CORR_HEIGHT, 0.48), Vector3(side_sign * 2.085, CORR_HEIGHT * 0.5, Z_VEST_END + 0.19), _mat_door_frame)
		_add_mesh_box(shell, "ShoulderHazardGuard_%s" % tag, Vector3(0.15, 0.95, 0.048), Vector3(side_sign * 2.13, 0.55, Z_VEST_END - 0.035), _mat_hazard_yellow)
		for bh_y: float in [0.22, 0.56, 0.90, 1.48, 2.25, 3.05]:
			_bolt_xf.append(Transform3D(rot_x90, Vector3(side_sign * 2.16, bh_y, Z_VEST_END - 0.055)))
		_add_box_proxy("VestShoulderProxy_%s" % tag, Vector3(0.85, VEST_HEIGHT, 0.45), Vector3(side_sign * 2.40, VEST_HEIGHT * 0.5, Z_VEST_END + 0.20))

	# Overhead ceiling drop-soffit bridging Vestibule (3.95m) -> Main Corridor (3.65m) at Z = 30.25 with steel I-beam edge trim!
	_add_mesh_box(shell, "VestCorridorHeader", Vector3(CORR_HALF_W * 2.0 + 0.60, 0.45, 0.45), Vector3(0.0, CORR_HEIGHT + 0.225, Z_VEST_END + 0.20), _mat_concrete_plinth)
	_add_mesh_box(shell, "VestCorridorSteelTrim", Vector3(CORR_HALF_W * 2.0 + 0.10, 0.10, 0.50), Vector3(0.0, CORR_HEIGHT - 0.03, Z_VEST_END + 0.20), _mat_door_frame)
	_add_mesh_box(shell, "VestHeaderHazardEdge", Vector3(CORR_HALF_W * 2.0 - 0.06, 0.065, 0.03), Vector3(0.0, CORR_HEIGHT + 0.03, Z_VEST_END - 0.03), _mat_hazard_yellow)

	# 3. Main 5-Bay "Golden Corridor" (Z = 30.25..50.25, W = 4.20m, H = 3.65m)
	var corr_len: float = Z_CORRIDOR_END - Z_VEST_END
	var corr_cz: float = (Z_VEST_END + Z_CORRIDOR_END) * 0.5
	_add_mesh_box(shell, "CorridorCeiling", Vector3(CORR_HALF_W * 2.0 + 1.0, 0.40, corr_len + 0.60), Vector3(0.0, CORR_HEIGHT + 0.20, corr_cz), _mat_concrete_ceiling)
	_add_box_proxy("CorridorCeilingProxy", Vector3(CORR_HALF_W * 2.0 + 0.6, 0.40, corr_len), Vector3(0.0, CORR_HEIGHT + 0.20, corr_cz))

	# Split South Bulkhead Wall framing the 1.44m x 2.34m doorway opening into the Spare Parts Workshop (Z = 50.25..50.75)
	_add_mesh_box(shell, "CorridorSouthWall_W", Vector3(1.88, CORR_HEIGHT + 0.4, 0.50), Vector3(-1.66, (CORR_HEIGHT + 0.4) * 0.5 - 0.0, Z_CORRIDOR_END + 0.25), _mat_concrete_wall)
	_add_mesh_box(shell, "CorridorSouthWall_E", Vector3(1.88, CORR_HEIGHT + 0.4, 0.50), Vector3(1.66, (CORR_HEIGHT + 0.4) * 0.5 - 0.0, Z_CORRIDOR_END + 0.25), _mat_concrete_wall)
	_add_mesh_box(shell, "CorridorSouthWall_Top", Vector3(1.44, CORR_HEIGHT - 2.34 + 0.4, 0.50), Vector3(0.0, 2.34 + (CORR_HEIGHT - 2.34 + 0.4) * 0.5, Z_CORRIDOR_END + 0.25), _mat_concrete_wall)
	for sx_d: float in [-1.0, 1.0]:
		var dtag: String = "W" if sx_d < 0.0 else "E"
		var x_mid: float = sx_d * 1.41
		_add_mesh_box(shell, "CorridorSouthDado_%s" % dtag, Vector3(1.38, 1.62, 0.032), Vector3(x_mid, 0.81, Z_CORRIDOR_END - 0.016), _mat_dado_green)
		_add_mesh_box(shell, "CorridorSouthCap_%s" % dtag, Vector3(1.38, 0.045, 0.052), Vector3(x_mid, 1.635, Z_CORRIDOR_END - 0.026), _mat_door_frame)
		_add_mesh_box(shell, "CorridorSouthStripe_%s" % dtag, Vector3(1.38, 0.095, 0.038), Vector3(x_mid, 1.705, Z_CORRIDOR_END - 0.019), _mat_wall_stripe)
		_add_box_proxy("CorridorSouthWallProxy_%s" % dtag, Vector3(1.88, CORR_HEIGHT, 0.50), Vector3(sx_d * 1.66, CORR_HEIGHT * 0.5, Z_CORRIDOR_END + 0.25))
		_add_box_occluder(shell, "CorridorSouthWallOcc_%s" % dtag, Vector3(1.76, CORR_HEIGHT - 0.12, 0.30), Vector3(sx_d * 1.66, CORR_HEIGHT * 0.5, Z_CORRIDOR_END + 0.25))
	_add_box_proxy("CorridorSouthWallProxy_Top", Vector3(1.44, CORR_HEIGHT - 2.34, 0.50), Vector3(0.0, 2.34 + (CORR_HEIGHT - 2.34) * 0.5, Z_CORRIDOR_END + 0.25))
	_add_box_occluder(shell, "CorridorSouthWallOcc_Top", Vector3(1.36, CORR_HEIGHT - 2.42, 0.30), Vector3(0.0, 2.34 + (CORR_HEIGHT - 2.34) * 0.5, Z_CORRIDOR_END + 0.25))

	# Steel armor tunnel reveal lining through the 0.50m concrete bulkhead + flush steel threshold sill
	_add_mesh_box(shell, "SouthRevealSteel_W", Vector3(0.035, 2.34, 0.52), Vector3(-0.702, 1.17, Z_CORRIDOR_END + 0.25), _mat_door_frame)
	_add_mesh_box(shell, "SouthRevealSteel_E", Vector3(0.035, 2.34, 0.52), Vector3(0.702, 1.17, Z_CORRIDOR_END + 0.25), _mat_door_frame)
	_add_mesh_box(shell, "SouthRevealSteel_Top", Vector3(1.44, 0.035, 0.52), Vector3(0.0, 2.322, Z_CORRIDOR_END + 0.25), _mat_door_frame)
	_add_mesh_box(shell, "SouthRevealSillPlate", Vector3(1.46, 0.022, 0.54), Vector3(0.0, 0.011, Z_CORRIDOR_END + 0.25), _mat_cast_iron)

	for side_sign: float in [-1.0, 1.0]:
		var wx: float = side_sign * (CORR_HALF_W + 0.25)
		var tag: String = "W" if side_sign < 0.0 else "E"
		_add_mesh_box(shell, "CorridorWall_%s" % tag, Vector3(0.50, CORR_HEIGHT, corr_len), Vector3(wx, CORR_HEIGHT * 0.5, corr_cz), _mat_concrete_wall)
		_add_mesh_box(shell, "CorridorDado_%s" % tag, Vector3(0.032, 1.62, corr_len), Vector3(side_sign * (CORR_HALF_W - 0.016), 0.81, corr_cz), _mat_dado_green)
		_add_mesh_box(shell, "CorridorDadoCap_%s" % tag, Vector3(0.052, 0.045, corr_len), Vector3(side_sign * (CORR_HALF_W - 0.026), 1.635, corr_cz), _mat_door_frame)
		_add_mesh_box(shell, "CorridorStripe_%s" % tag, Vector3(0.038, 0.095, corr_len), Vector3(side_sign * (CORR_HALF_W - 0.019), 1.705, corr_cz), _mat_wall_stripe)
		_add_mesh_box(shell, "CorridorBaseSkirt_%s" % tag, Vector3(0.072, 0.15, corr_len), Vector3(side_sign * (CORR_HALF_W - 0.036), 0.075, corr_cz), _mat_concrete_plinth)
		_add_box_proxy("CorridorWallProxy_%s" % tag, Vector3(0.50, CORR_HEIGHT, corr_len), Vector3(wx, CORR_HEIGHT * 0.5, corr_cz))
		_add_box_occluder(shell, "CorridorWallOcc_%s" % tag, Vector3(0.26, CORR_HEIGHT - 0.12, corr_len - 0.16), Vector3(side_sign * (CORR_HALF_W + 0.26), CORR_HEIGHT * 0.5, corr_cz))


func _build_ribbed_columns_and_ceiling_beams() -> void:
	var ribs: Node3D = Node3D.new()
	ribs.name = "CorridorConcreteRibs"
	add_child(ribs)

	var rot_z90: Basis = Basis(Vector3.FORWARD, PI * 0.5)

	# A. Airlock Vestibule Concrete Pilaster Ribs & Ceiling Cross-Beams (breaks up foreground walls & ceiling!)
	var vest_beam_zs: Array[float] = [26.60, 28.05, 29.65]
	for vz: float in vest_beam_zs:
		_add_mesh_box(ribs, "VestCeilingRib_%d" % int(vz * 10.0), Vector3(VEST_HALF_W * 2.0 - 0.04, 0.28, 0.30), Vector3(0.0, VEST_HEIGHT - 0.14, vz), _mat_concrete_plinth)
		_add_mesh_box(ribs, "VestCeilingRibFlange_%d" % int(vz * 10.0), Vector3(VEST_HALF_W * 2.0 - 0.08, 0.035, 0.34), Vector3(0.0, VEST_HEIGHT - 0.29, vz), _mat_door_frame)
		for side_sign: float in [-1.0, 1.0]:
			var tag: String = "W" if side_sign < 0.0 else "E"
			_add_mesh_box(ribs, "VestPilaster_%s_%d" % [tag, int(vz * 10.0)], Vector3(0.20, VEST_HEIGHT, 0.30), Vector3(side_sign * (VEST_HALF_W - 0.10), VEST_HEIGHT * 0.5, vz), _mat_concrete_plinth)
			_add_mesh_box(ribs, "VestPilasterCap_%s_%d" % [tag, int(vz * 10.0)], Vector3(0.22, 0.05, 0.33), Vector3(side_sign * (VEST_HALF_W - 0.11), 1.635, vz), _mat_door_frame)
			_add_mesh_box(ribs, "VestPilasterHazard_%s_%d" % [tag, int(vz * 10.0)], Vector3(0.215, 0.44, 0.32), Vector3(side_sign * (VEST_HALF_W - 0.107), 0.36, vz), _mat_hazard_yellow)
			# Bolted steel ceiling-to-pilaster haunch knee-brace
			_add_mesh_box(ribs, "VestHaunch_%s_%d" % [tag, int(vz * 10.0)], Vector3(0.07, 0.58, 0.20), Vector3(side_sign * (VEST_HALF_W - 0.32), VEST_HEIGHT - 0.44, vz), _mat_door_frame, Vector3(0.0, 0.0, side_sign * 42.0))
			_add_mesh_box(ribs, "VestHaunchPlate_%s_%d" % [tag, int(vz * 10.0)], Vector3(0.03, 0.34, 0.26), Vector3(side_sign * (VEST_HALF_W - 0.21), VEST_HEIGHT - 0.62, vz), _mat_cast_iron)
			for by: float in [VEST_HEIGHT - 0.72, VEST_HEIGHT - 0.52]:
				_bolt_xf.append(Transform3D(rot_z90, Vector3(side_sign * (VEST_HALF_W - 0.23), by, vz)))

	# B. Main 5-Bay Corridor Concrete Pilaster Ribs, Ceiling Cross-Beams & Bolted Knee-Braces
	# Positioned at bay boundaries (34.0, 38.0, 42.0, 46.0, 49.85) cleanly framing side doors at 36, 40, 44!
	var beam_zs: Array[float] = [34.0, 38.0, 42.0, 46.0, 49.85]
	for bz: float in beam_zs:
		_add_mesh_box(ribs, "CeilingRib_%d" % int(bz * 10.0), Vector3(CORR_HALF_W * 2.0 - 0.04, 0.26, 0.30), Vector3(0.0, CORR_HEIGHT - 0.13, bz), _mat_concrete_plinth)
		_add_mesh_box(ribs, "CeilingRibFlange_%d" % int(bz * 10.0), Vector3(CORR_HALF_W * 2.0 - 0.08, 0.032, 0.34), Vector3(0.0, CORR_HEIGHT - 0.27, bz), _mat_door_frame)
		for side_sign: float in [-1.0, 1.0]:
			var tag: String = "W" if side_sign < 0.0 else "E"
			_add_mesh_box(ribs, "Pilaster_%s_%d" % [tag, int(bz * 10.0)], Vector3(0.18, CORR_HEIGHT, 0.32), Vector3(side_sign * (CORR_HALF_W - 0.09), CORR_HEIGHT * 0.5, bz), _mat_concrete_plinth)
			_add_mesh_box(ribs, "PilasterSteelEdge_%s_%d" % [tag, int(bz * 10.0)], Vector3(0.03, CORR_HEIGHT - 0.30, 0.35), Vector3(side_sign * (CORR_HALF_W - 0.185), (CORR_HEIGHT - 0.30) * 0.5, bz), _mat_door_frame)
			_add_mesh_box(ribs, "PilasterHazard_%s_%d" % [tag, int(bz * 10.0)], Vector3(0.195, 0.42, 0.34), Vector3(side_sign * (CORR_HALF_W - 0.095), 0.35, bz), _mat_hazard_yellow)
			# Bolted steel knee-brace haunch bracket
			_add_mesh_box(ribs, "CorrHaunch_%s_%d" % [tag, int(bz * 10.0)], Vector3(0.065, 0.46, 0.18), Vector3(side_sign * (CORR_HALF_W - 0.29), CORR_HEIGHT - 0.39, bz), _mat_door_frame, Vector3(0.0, 0.0, side_sign * 42.0))
			_bolt_xf.append(Transform3D(rot_z90, Vector3(side_sign * (CORR_HALF_W - 0.20), CORR_HEIGHT - 0.56, bz)))
			_bolt_xf.append(Transform3D(rot_z90, Vector3(side_sign * (CORR_HALF_W - 0.20), 1.64, bz)))


func _add_wall_rub_rail(parent: Node3D, r_name: String, wall_x: float, side_sign: float, z0: float, z1: float, y_rail: float = 0.92) -> void:
	var rlen: float = z1 - z0
	if rlen < 0.25:
		return
	var rcz: float = (z0 + z1) * 0.5
	var face_dir: float = -side_sign
	var rx: float = wall_x + face_dir * 0.072
	# Heavy steel C-channel bumper bar + dark rubber impact insert
	_add_mesh_box(parent, "%s_Bar" % r_name, Vector3(0.036, 0.095, rlen), Vector3(rx, y_rail, rcz), _mat_door_frame)
	_add_mesh_box(parent, "%s_RubberStrip" % r_name, Vector3(0.016, 0.052, rlen - 0.02), Vector3(rx + face_dir * 0.022, y_rail, rcz), _mat_rubber)
	# Wall standoff brackets every ~1.25m
	var steps: int = maxi(2, int(ceil(rlen / 1.35)) + 1)
	var rot_z90: Basis = Basis(Vector3.FORWARD, PI * 0.5)
	for i: int in range(steps):
		var t: float = float(i) / float(steps - 1)
		var bz: float = lerpf(z0 + 0.12, z1 - 0.12, t)
		_add_mesh_box(parent, "%s_Standoff_%d" % [r_name, i], Vector3(0.068, 0.07, 0.06), Vector3(wall_x + face_dir * 0.038, y_rail, bz), _mat_cast_iron)
		_bolt_xf.append(Transform3D(rot_z90, Vector3(rx + face_dir * 0.024, y_rail + 0.035, bz)))


func _add_floor_cable_ramp(parent: Node3D, ramp_name: String, x_pos: float, z0: float, z1: float) -> void:
	var rlen: float = z1 - z0
	var rcz: float = (z0 + z1) * 0.5
	# Low-profile bolted vulcanized rubber cable ramp (height 0.032m, kept near walls outside |X|<=1.25m!)
	_add_mesh_box(parent, "%s_Body" % ramp_name, Vector3(0.28, 0.028, rlen), Vector3(x_pos, 0.014, rcz), _mat_rubber)
	_add_mesh_box(parent, "%s_YellowLid" % ramp_name, Vector3(0.14, 0.008, rlen - 0.08), Vector3(x_pos, 0.030, rcz), _mat_hazard_yellow)
	# Twin braided heavy power cables entering/exiting lengthwise cleanly inside the ramp track
	for cx_off: float in [-0.042, 0.042]:
		_add_mesh_cyl(parent, "%s_Cable_%d" % [ramp_name, int(cx_off * 1000.0)], 0.016, rlen + 0.55, Vector3(x_pos + cx_off, 0.018, rcz), _mat_rubber, Vector3(90.0, 0.0, 0.0), 10)
	# Bolt-down clamps along ramp edges
	var bz: float = z0 + 0.35
	while bz < z1 - 0.25:
		for sx: float in [-0.115, 0.115]:
			_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(x_pos + sx, 0.032, bz)))
		bz += 1.20


func _build_dado_rails_and_floor_ramps() -> void:
	var trim: Node3D = Node3D.new()
	trim.name = "CorridorDadoRailsAndCableRamps"
	add_child(trim)

	# 1. Dado Steel Bumper Rub-Rails (cleanly segmented so ZERO rails overlap side doors or cabinets!)
	# Vestibule West & East walls (Z = 26.75..29.50)
	_add_wall_rub_rail(trim, "VestRubRail_W", -VEST_HALF_W, -1.0, 26.75, 29.50)
	_add_wall_rub_rail(trim, "VestRubRail_E", VEST_HALF_W, 1.0, 26.75, 29.00)

	# Corridor West wall (Side doors at Z = 36.0 & 44.0, Electrical cabinet at Z = 32.1)
	_add_wall_rub_rail(trim, "CorrRubRail_W0", -CORR_HALF_W, -1.0, 30.55, 31.45)
	_add_wall_rub_rail(trim, "CorrRubRail_W1", -CORR_HALF_W, -1.0, 32.75, 33.75)
	_add_wall_rub_rail(trim, "CorrRubRail_W2", -CORR_HALF_W, -1.0, 38.25, 41.75)
	_add_wall_rub_rail(trim, "CorrRubRail_W3", -CORR_HALF_W, -1.0, 42.25, 43.15)
	_add_wall_rub_rail(trim, "CorrRubRail_W4", -CORR_HALF_W, -1.0, 46.25, 49.60)

	# Corridor East wall (Hydrant at Z = 31.8, Side door at Z = 40.0, Hand-truck at Z = 46.2)
	_add_wall_rub_rail(trim, "CorrRubRail_E0", CORR_HALF_W, 1.0, 32.45, 33.75)
	_add_wall_rub_rail(trim, "CorrRubRail_E1", CORR_HALF_W, 1.0, 34.30, 37.75)
	_add_wall_rub_rail(trim, "CorrRubRail_E2", CORR_HALF_W, 1.0, 42.25, 45.75)
	_add_wall_rub_rail(trim, "CorrRubRail_E3", CORR_HALF_W, 1.0, 46.85, 49.60)

	# 2. Bolted Floor Rubber Cable Ramps running lengthwise near walls (completely clear of |X| <= 1.25m walkway!)
	_add_floor_cable_ramp(trim, "VestCableRamp_W", -2.18, 26.35, 29.85)
	_add_floor_cable_ramp(trim, "CorrCableRamp_W", -1.78, 30.65, 37.55)
	_add_floor_cable_ramp(trim, "CorrCableRamp_E", 1.78, 38.45, 45.20)

	# 3. Painted Worn Yellow/Black Walkway Edge Striping along Floor Boundaries (|X| = 1.32m corridor, 1.68m vestibule)
	for side_sign: float in [-1.0, 1.0]:
		var tag: String = "W" if side_sign < 0.0 else "E"
		_add_mesh_box(trim, "VestWalkStripe_%s" % tag, Vector3(0.065, 0.004, 2.35), Vector3(side_sign * 1.66, 0.002, 28.85), _mat_hazard_yellow)
		_add_mesh_box(trim, "CorrWalkStripeN_%s" % tag, Vector3(0.060, 0.004, 7.20), Vector3(side_sign * 1.32, 0.002, 34.05), _mat_hazard_yellow)
		_add_mesh_box(trim, "CorrWalkStripeS_%s" % tag, Vector3(0.060, 0.004, 11.40), Vector3(side_sign * 1.32, 0.002, 44.10), _mat_hazard_yellow)


func _build_overhead_pipes_hvac_and_cable_trays() -> void:
	var util: Node3D = Node3D.new()
	util.name = "OverheadPipesAndCableTrays"
	add_child(util)

	var z0: float = Z_VEST_END + 0.30
	var z1: float = Z_CORRIDOR_END - 0.04
	var plen: float = z1 - z0
	var pcz: float = (z0 + z1) * 0.5
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	var rot_z90: Basis = Basis(Vector3.FORWARD, PI * 0.5)

	# 1. Clean 90-degree Vertical Ceiling Plenum Risers & Bolted Penetration Collars at BOTH Corridor Ends!
	#    (Eliminates any open floating pipe/tray ends visible from the Vestibule!)
	# North end (Z = 30.55): heavy cast-iron 90° elbow knees & vertical risers entering VestCorridorHeader ceiling plenum
	for r_spec: Array in [
		["WestSteamRiserN", -1.82, 3.08, 0.125, _mat_foil_pipe],
		["WestWaterRiserAN", -1.54, 3.12, 0.068, _mat_gost_blue],
		["WestWaterRiserBN", -1.54, 2.94, 0.056, _mat_gost_blue],
		["EastAirRiserN", 1.52, 3.16, 0.058, _mat_wall_stripe],
	]:
		var rname: String = str(r_spec[0])
		var rx: float = float(r_spec[1])
		var ry: float = float(r_spec[2])
		var rr: float = float(r_spec[3])
		var rmat: Material = r_spec[4] as Material
		var rise_h: float = (CORR_HEIGHT + 0.06) - ry
		_add_mesh_sphere(util, "%s_Elbow" % rname, rr * 1.18, Vector3(rx, ry, z0), _mat_cast_iron, 12)
		_add_mesh_cyl(util, "%s_Vert" % rname, rr, rise_h, Vector3(rx, ry + rise_h * 0.5, z0), rmat, Vector3.ZERO, 14)
		_add_mesh_cyl(util, "%s_CeilCollar" % rname, rr * 1.48, 0.055, Vector3(rx, CORR_HEIGHT - 0.02, z0), _mat_door_frame, Vector3.ZERO, 14)
		# South end wall penetration flange at Z = 50.21
		_add_mesh_cyl(util, "%s_SouthFlange" % rname, rr * 1.45, 0.055, Vector3(rx, ry, z1), _mat_door_frame, Vector3(90.0, 0.0, 0.0), 14)

	# East cable tray vertical steel ceiling-penetration hood at North end (Z = 30.55) & South wall collar (Z = 50.21)
	_add_mesh_box(util, "EastTrayCeilingHoodN", Vector3(0.46, 0.78, 0.30), Vector3(1.80, 3.28, z0), _mat_door_frame)
	_add_mesh_box(util, "EastTraySouthCollar", Vector3(0.48, 0.24, 0.08), Vector3(1.80, 3.00, z1), _mat_door_frame)
	# HVAC ceiling penetration collar at North & South ends
	_add_mesh_box(util, "HVACNorthCollar", Vector3(0.60, 0.34, 0.08), Vector3(-0.74, CORR_HEIGHT - 0.24, z0), _mat_door_frame)
	_add_mesh_box(util, "HVACSouthCollar", Vector3(0.60, 0.34, 0.08), Vector3(-0.74, CORR_HEIGHT - 0.24, z1), _mat_door_frame)

	# Vestibule Upper Overhead Galvanized HVAC Ducts (West & East ceiling corners, Z = 26.05..30.25)
	var vlen: float = Z_VEST_END - Z_PORTAL - 0.06
	var vcz: float = (Z_PORTAL + Z_VEST_END) * 0.5
	_add_mesh_box(util, "VestHVACDuct_W", Vector3(0.48, 0.30, vlen), Vector3(-2.34, VEST_HEIGHT - 0.46, vcz), _mat_galvanized)
	_add_mesh_box(util, "VestHVACDuct_E", Vector3(0.48, 0.30, vlen), Vector3(2.34, VEST_HEIGHT - 0.46, vcz), _mat_galvanized)
	for vdz: float in [26.20, 27.60, 29.10, 30.18]:
		_add_mesh_box(util, "VestHVACFlange_W_%d" % int(vdz * 10.0), Vector3(0.54, 0.36, 0.048), Vector3(-2.34, VEST_HEIGHT - 0.46, vdz), _mat_door_frame)
		_add_mesh_box(util, "VestHVACFlange_E_%d" % int(vdz * 10.0), Vector3(0.54, 0.36, 0.048), Vector3(2.34, VEST_HEIGHT - 0.46, vdz), _mat_door_frame)
	# Slatted intake louver grilles on Vestibule HVAC ducts
	for side_sign: float in [-1.0, 1.0]:
		var tag: String = "W" if side_sign < 0.0 else "E"
		var gx: float = side_sign * 2.09
		_add_mesh_box(util, "VestLouverFrame_%s" % tag, Vector3(0.03, 0.22, 0.62), Vector3(gx, VEST_HEIGHT - 0.46, 28.80), _mat_door_frame)
		for li: int in range(6):
			_add_mesh_box(util, "VestLouverSlat_%s_%d" % [tag, li], Vector3(0.038, 0.016, 0.56), Vector3(gx - side_sign * 0.01, VEST_HEIGHT - 0.54 + float(li) * 0.032, 28.80), _mat_cast_iron, Vector3(0.0, 0.0, side_sign * 24.0))

	# 2. Main Corridor Central-Offset Galvanized HVAC Ventilation Trunking (X = -0.68, Y = 3.30, Z = 30.3..50.1)
	_add_mesh_box(util, "CorridorHVACTrunk", Vector3(0.52, 0.26, plen), Vector3(-0.74, CORR_HEIGHT - 0.24, pcz), _mat_galvanized)
	var hvac_z: float = 31.8
	var h_idx: int = 0
	while hvac_z < Z_CORRIDOR_END - 1.0:
		_add_mesh_box(util, "HVACFlange_%d" % h_idx, Vector3(0.58, 0.31, 0.045), Vector3(-0.74, CORR_HEIGHT - 0.24, hvac_z), _mat_door_frame)
		# Threaded ceiling hanger rods
		for hx_off: float in [-0.28, 0.28]:
			_add_mesh_cyl(util, "HVACHanger_%d_%d" % [h_idx, int(hx_off * 100.0)], 0.009, 0.22, Vector3(-0.74 + hx_off, CORR_HEIGHT - 0.11, hvac_z), _mat_cast_iron, Vector3.ZERO, 8)
		# Slatted side intake louver every alternate bay
		if h_idx % 2 == 0:
			_add_mesh_box(util, "HVACLouverBox_%d" % h_idx, Vector3(0.035, 0.18, 0.54), Vector3(-0.47, CORR_HEIGHT - 0.24, hvac_z + 1.1), _mat_door_frame)
			for ls: int in range(5):
				_add_mesh_box(util, "HVACSlat_%d_%d" % [h_idx, ls], Vector3(0.04, 0.014, 0.48), Vector3(-0.46, CORR_HEIGHT - 0.30 + float(ls) * 0.03, hvac_z + 1.1), _mat_cast_iron, Vector3(0.0, 0.0, -24.0))
		hvac_z += 3.1
		h_idx += 1

	# 3. West Upper Utility Wall Rack (X = -1.50..-1.95, Y = 2.82..3.25)
	_add_mesh_cyl(util, "WestCorridorSteamMain", 0.125, plen, Vector3(-1.82, 3.08, pcz), _mat_foil_pipe, Vector3(90.0, 0.0, 0.0), 18)
	_add_mesh_cyl(util, "WestCorridorWaterPipeA", 0.068, plen, Vector3(-1.54, 3.12, pcz), _mat_gost_blue, Vector3(90.0, 0.0, 0.0), 14)
	_add_mesh_cyl(util, "WestCorridorWaterPipeB", 0.056, plen, Vector3(-1.54, 2.94, pcz), _mat_gost_blue, Vector3(90.0, 0.0, 0.0), 14)

	# 4. East Upper Utility Perforated Cable Tray + Sagging Cable Bundles + Yellow GOST Air/Gas Line
	_add_mesh_box(util, "EastCableTrayBase", Vector3(0.38, 0.022, plen), Vector3(1.80, 2.94, pcz), _mat_metal_grate)
	_add_mesh_box(util, "EastCableTrayLipIn", Vector3(0.022, 0.085, plen), Vector3(1.62, 2.985, pcz), _mat_galvanized)
	_add_mesh_box(util, "EastCableTrayLipOut", Vector3(0.022, 0.085, plen), Vector3(1.98, 2.985, pcz), _mat_galvanized)
	# Straight power cables in tray + subtle catenary-sagging cable bundles suspended below tray!
	for cx_off: float in [-0.11, -0.03, 0.05, 0.12]:
		_add_mesh_cyl(util, "TrayPowerCable_%d" % int(cx_off * 100.0), 0.024, plen, Vector3(1.80 + cx_off, 2.978, pcz), _mat_rubber, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_cyl(util, "EastCorridorAirLine", 0.058, plen, Vector3(1.52, 3.16, pcz), _mat_wall_stripe, Vector3(90.0, 0.0, 0.0), 14)

	# Sagging catenary braided cable bundles slung beneath East tray across 4 bays
	var sag_spans: Array[Vector2] = [Vector2(30.6, 34.0), Vector2(34.0, 38.0), Vector2(38.0, 42.0), Vector2(42.0, 46.0), Vector2(46.0, 49.8)]
	for si: int in range(sag_spans.size()):
		var span: Vector2 = sag_spans[si]
		var pts: Array[Vector3] = []
		for k: int in range(9):
			var t: float = float(k) / 8.0
			var sag: float = sin(t * PI) * 0.14
			pts.append(Vector3(1.68, 2.86 - sag, lerpf(span.x, span.y, t)))
		var sag_mi: MeshInstance3D = MeshInstance3D.new()
		sag_mi.name = "EastSaggingCableBundle_%d" % si
		sag_mi.mesh = _build_swept_tube_mesh(pts, 0.022, 8, false)
		sag_mi.material_override = _mat_rubber
		util.add_child(sag_mi)

	# 5. Wall steel brackets, GOST color bands, flange collars, & MultiMesh cable tray cross-rungs
	var flange_xf: Array[Transform3D] = []
	var rung_xf: Array[Transform3D] = []
	var rz_step: float = z0 + 0.35
	while rz_step < z1 - 0.3:
		rung_xf.append(Transform3D(Basis.IDENTITY, Vector3(1.80, 2.952, rz_step)))
		rz_step += 0.45

	var zc: float = z0 + 1.35
	var b_idx: int = 0
	while zc < z1 - 0.6:
		_add_mesh_box(util, "WestPipeBracket_%d" % b_idx, Vector3(0.68, 0.06, 0.08), Vector3(-1.74, 2.82, zc), _mat_door_frame)
		_add_mesh_box(util, "WestPipeBrace_%d" % b_idx, Vector3(0.05, 0.38, 0.06), Vector3(-2.04, 2.96, zc), _mat_door_frame)
		_add_mesh_cyl(util, "WestSteamGostBand_%d" % b_idx, 0.131, 0.16, Vector3(-1.82, 3.08, zc + 0.55), _mat_alarm_red, Vector3(90.0, 0.0, 0.0), 18)
		flange_xf.append(Transform3D(rot_x90, Vector3(-1.82, 3.08, zc - 0.55)))
		_bolt_xf.append(Transform3D(rot_z90, Vector3(-2.02, 2.82, zc)))

		_add_mesh_box(util, "EastTrayBracket_%d" % b_idx, Vector3(0.68, 0.055, 0.08), Vector3(1.74, 2.89, zc), _mat_door_frame)
		_add_mesh_cyl(util, "EastAirGostBand_%d" % b_idx, 0.064, 0.12, Vector3(1.52, 3.16, zc + 0.45), _mat_hazard_yellow, Vector3(90.0, 0.0, 0.0), 14)
		_bolt_xf.append(Transform3D(rot_z90, Vector3(2.02, 2.89, zc)))
		zc += 2.65
		b_idx += 1

	# 6. Two Wall-Mounted Flanged Valve Drop Manifolds off West Overhead Rack (Z = 33.15 & Z = 48.20)
	for vz: float in [33.15, 48.20]:
		var vm: Node3D = Node3D.new()
		vm.name = "WestValveDropManifold_%d" % int(vz * 10.0)
		vm.position = Vector3(-CORR_HALF_W + 0.16, 0.0, vz)
		util.add_child(vm)
		_add_mesh_cyl(vm, "DropPipe", 0.042, 1.85, Vector3(0.0, 2.18, 0.0), _mat_gost_blue, Vector3.ZERO, 14)
		_add_mesh_cyl(vm, "DropFlangeTop", 0.072, 0.032, Vector3(0.0, 2.75, 0.0), _mat_cast_iron, Vector3.ZERO, 14)
		_add_mesh_cyl(vm, "DropFlangeMid", 0.072, 0.032, Vector3(0.0, 1.56, 0.0), _mat_cast_iron, Vector3.ZERO, 14)
		_add_mesh_cyl(vm, "ValveBody", 0.068, 0.16, Vector3(0.0, 1.40, 0.0), _mat_cast_iron, Vector3.ZERO, 14)
		_add_mesh_cyl(vm, "ValveStem", 0.015, 0.16, Vector3(0.10, 1.40, 0.0), _mat_brass, Vector3(0.0, 0.0, 90.0), 10)
		var v_tm: TorusMesh = TorusMesh.new()
		v_tm.inner_radius = 0.088
		v_tm.outer_radius = 0.108
		v_tm.rings = 18
		v_tm.ring_segments = 8
		var v_wmi: MeshInstance3D = MeshInstance3D.new()
		v_wmi.name = "ValveHandwheel"
		v_wmi.mesh = v_tm
		v_wmi.material_override = _mat_alarm_red
		v_wmi.position = Vector3(0.17, 1.40, 0.0)
		v_wmi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		vm.add_child(v_wmi)
		for sp: int in range(4):
			var ang: float = float(sp) * PI * 0.5
			_add_mesh_box(vm, "WheelSpoke_%d" % sp, Vector3(0.014, 0.19, 0.014), Vector3(0.17, 1.40, 0.0), _mat_alarm_red, Vector3(rad_to_deg(ang), 0.0, 0.0))
		_add_mesh_box(vm, "WallClampA", Vector3(0.16, 0.05, 0.11), Vector3(-0.08, 2.25, 0.0), _mat_door_frame)
		_add_mesh_box(vm, "WallClampB", Vector3(0.16, 0.05, 0.11), Vector3(-0.08, 1.25, 0.0), _mat_door_frame)

	if not flange_xf.is_empty():
		var mmi_fl: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi_fl.name = "CorridorPipeFlangesMM"
		var mm_fl: MultiMesh = MultiMesh.new()
		mm_fl.transform_format = MultiMesh.TRANSFORM_3D
		var cm_fl: CylinderMesh = CylinderMesh.new()
		cm_fl.top_radius = 0.168
		cm_fl.bottom_radius = 0.168
		cm_fl.height = 0.075
		cm_fl.radial_segments = 16
		mm_fl.mesh = cm_fl
		mm_fl.instance_count = flange_xf.size()
		for i: int in range(flange_xf.size()):
			mm_fl.set_instance_transform(i, flange_xf[i])
		mmi_fl.multimesh = mm_fl
		mmi_fl.material_override = _mat_cast_iron
		util.add_child(mmi_fl)

	if not rung_xf.is_empty():
		var mmi_rg: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi_rg.name = "CableTrayCrossRungsMM"
		var mm_rg: MultiMesh = MultiMesh.new()
		mm_rg.transform_format = MultiMesh.TRANSFORM_3D
		var bm_rg: BoxMesh = BoxMesh.new()
		bm_rg.size = Vector3(0.36, 0.014, 0.032)
		mm_rg.mesh = bm_rg
		mm_rg.instance_count = rung_xf.size()
		for i: int in range(rung_xf.size()):
			mm_rg.set_instance_transform(i, rung_xf[i])
		mmi_rg.multimesh = mm_rg
		mmi_rg.material_override = _mat_door_frame
		util.add_child(mmi_rg)


func _build_south_entry_door() -> void:
	# Hero 100+ Part Soviet Bunker Armored Security Bulkhead Door at Z = +50.25 (facing North -Z down corridor!)
	var door: Node3D = Node3D.new()
	door.name = "SouthEntrySecurityDoor"
	door.position = Vector3(0.0, 0.0, Z_CORRIDOR_END - 0.02)
	add_child(door)

	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)

	# 1. Deeply Recessed 2-Tier Armored Steel Doorframe + Outer Concrete Surround Collar + Beveled Floor Threshold Sill
	_add_mesh_box(door, "OuterConcreteArchL", Vector3(0.24, 2.74, 0.16), Vector3(-1.02, 1.37, -0.06), _mat_concrete_plinth)
	_add_mesh_box(door, "OuterConcreteArchR", Vector3(0.24, 2.74, 0.16), Vector3(1.02, 1.37, -0.06), _mat_concrete_plinth)
	_add_mesh_box(door, "OuterConcreteHeader", Vector3(2.28, 0.24, 0.18), Vector3(0.0, 2.66, -0.07), _mat_concrete_plinth)

	# Heavy dark-iron stepped armor jambs projecting 0.24m proud of wall so leaf sits deeply recessed!
	_add_mesh_box(door, "ArmorJambOuterL", Vector3(0.18, 2.54, 0.24), Vector3(-0.84, 1.27, -0.12), _mat_door_frame)
	_add_mesh_box(door, "ArmorJambOuterR", Vector3(0.18, 2.54, 0.24), Vector3(0.84, 1.27, -0.12), _mat_door_frame)
	_add_mesh_box(door, "ArmorHeaderOuter", Vector3(1.86, 0.18, 0.26), Vector3(0.0, 2.48, -0.13), _mat_door_frame)
	# Stepped inner rebate jambs & rubber compression seal gasket
	_add_mesh_box(door, "ArmorRebateL", Vector3(0.06, 2.38, 0.14), Vector3(-0.73, 1.20, -0.08), _mat_cast_iron)
	_add_mesh_box(door, "ArmorRebateR", Vector3(0.06, 2.38, 0.14), Vector3(0.73, 1.20, -0.08), _mat_cast_iron)
	_add_mesh_box(door, "ArmorRebateTop", Vector3(1.52, 0.06, 0.14), Vector3(0.0, 2.36, -0.08), _mat_cast_iron)
	_add_mesh_box(door, "RubberSealGasketL", Vector3(0.018, 2.34, 0.025), Vector3(-0.70, 1.18, -0.125), _mat_rubber)
	_add_mesh_box(door, "RubberSealGasketR", Vector3(0.018, 2.34, 0.025), Vector3(0.70, 1.18, -0.125), _mat_rubber)
	_add_mesh_box(door, "RubberSealGasketTop", Vector3(1.42, 0.018, 0.025), Vector3(0.0, 2.33, -0.125), _mat_rubber)

	# Heavy Beveled Steel Floor Threshold Sill with Raised Tread Ribs + Hazard Toe Edge
	_add_mesh_box(door, "ThresholdSillBase", Vector3(1.88, 0.045, 0.34), Vector3(0.0, 0.0225, -0.16), _mat_cast_iron)
	_add_mesh_box(door, "ThresholdHazardLip", Vector3(1.84, 0.018, 0.055), Vector3(0.0, 0.012, -0.34), _mat_hazard_yellow)
	for tr_i: int in range(4):
		_add_mesh_box(door, "SillTreadRib_%d" % tr_i, Vector3(1.42, 0.010, 0.018), Vector3(0.0, 0.048, -0.08 - float(tr_i) * 0.055), _mat_door_frame)

	# Bolted Triangular Corner Gusset Plates at Upper & Lower Frame Corners
	for sx: float in [-1.0, 1.0]:
		var stag: String = "L" if sx < 0.0 else "R"
		_add_mesh_box(door, "TopCornerGusset_%s" % stag, Vector3(0.24, 0.24, 0.032), Vector3(sx * 0.80, 2.40, -0.245), _mat_cast_iron, Vector3(0.0, 0.0, 45.0))
		_add_mesh_box(door, "BotCornerGusset_%s" % stag, Vector3(0.20, 0.22, 0.032), Vector3(sx * 0.84, 0.15, -0.245), _mat_cast_iron)
		# MultiMesh hex bolts down jamb faces & gussets
		for hy: float in [0.14, 0.45, 0.88, 1.32, 1.76, 2.18, 2.46]:
			_bolt_xf.append(Transform3D(rot_x90, Vector3(sx * 0.84, hy, Z_CORRIDOR_END - 0.265)))
		for gx_off: float in [-0.05, 0.05]:
			_bolt_xf.append(Transform3D(rot_x90, Vector3(sx * 0.78 + gx_off, 2.42, Z_CORRIDOR_END - 0.275)))
	for hx_b: float in [-0.56, -0.20, 0.20, 0.56]:
		_bolt_xf.append(Transform3D(rot_x90, Vector3(hx_b, 2.48, Z_CORRIDOR_END - 0.275)))

	# 2. Interactive Hinged Armored Steel Door Leaf (pivoting on West barrel hinges at X = -0.73, Z = -0.17)
	_south_door_pivot = Node3D.new()
	_south_door_pivot.name = "SouthDoorHingePivot"
	_south_door_pivot.position = Vector3(-0.73, 0.0, -0.17)
	door.add_child(_south_door_pivot)

	var hinge_off: Vector3 = Vector3(0.73, 0.0, 0.17)
	var leaf_iron_bolts: Array[Transform3D] = []
	var leaf_brass_bolts: Array[Transform3D] = []

	# Multi-Layer Armored Steel Door Leaf split cleanly around the 0.36m x 0.44m see-through viewport!
	_add_mesh_box(_south_door_pivot, "DoorCorePlate_L", Vector3(0.51, 2.28, 0.085), Vector3(-0.435, 1.18, -0.075) + hinge_off, _mat_armor_door)
	_add_mesh_box(_south_door_pivot, "DoorCorePlate_R", Vector3(0.51, 2.28, 0.085), Vector3(0.435, 1.18, -0.075) + hinge_off, _mat_armor_door)
	_add_mesh_box(_south_door_pivot, "DoorCorePlate_B", Vector3(0.36, 1.46, 0.085), Vector3(0.0, 0.77, -0.075) + hinge_off, _mat_armor_door)
	_add_mesh_box(_south_door_pivot, "DoorCorePlate_T", Vector3(0.36, 0.38, 0.085), Vector3(0.0, 2.13, -0.075) + hinge_off, _mat_armor_door)

	# Outer raised armor perimeter stiles & rails on BOTH North (corridor) and South (workshop) faces
	for face_z: float in [-0.125, -0.025]:
		var ftag: String = "N" if face_z < -0.075 else "S"
		_add_mesh_box(_south_door_pivot, "DoorStileL_%s" % ftag, Vector3(0.13, 2.26, 0.042), Vector3(-0.625, 1.18, face_z) + hinge_off, _mat_olive_door)
		_add_mesh_box(_south_door_pivot, "DoorStileR_%s" % ftag, Vector3(0.13, 2.26, 0.042), Vector3(0.625, 1.18, face_z) + hinge_off, _mat_olive_door)
		_add_mesh_box(_south_door_pivot, "DoorRailTop_%s" % ftag, Vector3(1.38, 0.14, 0.042), Vector3(0.0, 2.25, face_z) + hinge_off, _mat_olive_door)
		_add_mesh_box(_south_door_pivot, "DoorRailMid_%s" % ftag, Vector3(1.16, 0.12, 0.036), Vector3(0.0, 1.24, face_z) + hinge_off, _mat_door_frame)
		_add_mesh_box(_south_door_pivot, "DoorRailLow_%s" % ftag, Vector3(1.16, 0.09, 0.036), Vector3(0.0, 0.56, face_z) + hinge_off, _mat_door_frame)
	# Riveted Ribbed / Corrugated Cast-Iron Kickplates at Bottom (both sides!)
	_add_mesh_box(_south_door_pivot, "DoorRibbedKickPlate_N", Vector3(1.26, 0.48, 0.028), Vector3(0.0, 0.28, -0.132) + hinge_off, _mat_ribbed_steel)
	_add_mesh_box(_south_door_pivot, "DoorRibbedKickPlate_S", Vector3(1.26, 0.48, 0.028), Vector3(0.0, 0.28, -0.018) + hinge_off, _mat_ribbed_steel)
	for kx: float in [-0.56, -0.28, 0.0, 0.28, 0.56]:
		leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(kx, 0.48, -0.148) + hinge_off))
		leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(kx, 0.10, -0.148) + hinge_off))

	# 3. 3 Oversized Heavy Cast-Iron Barrel Hinges + Horizontal Bolted Strap Plates (West Edge)
	for hy: float in [0.40, 1.24, 2.04]:
		var htag: int = int(hy * 100.0)
		_add_mesh_cyl(door, "BarrelHingePin_%d" % htag, 0.032, 0.16, Vector3(-0.73, hy, -0.17), _mat_cast_iron, Vector3.ZERO, 14)
		_add_mesh_cyl(door, "BarrelHingeCapT_%d" % htag, 0.024, 0.022, Vector3(-0.73, hy + 0.09, -0.17), _mat_brass, Vector3.ZERO, 12)
		_add_mesh_cyl(door, "BarrelHingeCapB_%d" % htag, 0.024, 0.022, Vector3(-0.73, hy - 0.09, -0.17), _mat_brass, Vector3.ZERO, 12)
		_add_mesh_box(door, "HingeStrapJamb_%d" % htag, Vector3(0.14, 0.11, 0.026), Vector3(-0.82, hy, -0.242), _mat_door_frame)
		_add_mesh_box(_south_door_pivot, "HingeStrapLeaf_%d" % htag, Vector3(0.42, 0.095, 0.028), Vector3(-0.50, hy, -0.152) + hinge_off, _mat_door_frame)
		for sbx: float in [-0.62, -0.48, -0.35]:
			leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(sbx, hy, -0.164) + hinge_off))

	# 4. Recessed Wired-Glass Security Viewport (genuinely see-through into warm workshop!) + Both-Side Bezels & Grille
	for vside: Array in [["N", -0.145], ["S", -0.005]]:
		var vtag: String = str(vside[0])
		var vz: float = float(vside[1])
		_add_mesh_box(_south_door_pivot, "ViewportBezelT_%s" % vtag, Vector3(0.48, 0.06, 0.042), Vector3(0.0, 1.97, vz) + hinge_off, _mat_door_frame)
		_add_mesh_box(_south_door_pivot, "ViewportBezelB_%s" % vtag, Vector3(0.48, 0.06, 0.042), Vector3(0.0, 1.47, vz) + hinge_off, _mat_door_frame)
		_add_mesh_box(_south_door_pivot, "ViewportBezelL_%s" % vtag, Vector3(0.06, 0.44, 0.042), Vector3(-0.21, 1.72, vz) + hinge_off, _mat_door_frame)
		_add_mesh_box(_south_door_pivot, "ViewportBezelR_%s" % vtag, Vector3(0.06, 0.44, 0.042), Vector3(0.21, 1.72, vz) + hinge_off, _mat_door_frame)
	_add_mesh_box(_south_door_pivot, "ViewportGlass", Vector3(0.36, 0.44, 0.014), Vector3(0.0, 1.72, -0.075) + hinge_off, _mat_clear_wire_glass)
	# Crisscross bolted steel security grille bars cleanly proud on both sides of the wired glass
	for gz_off: float in [-0.158, 0.008]:
		var gtag: String = "N" if gz_off < -0.05 else "S"
		for gvx: float in [-0.09, 0.09]:
			_add_mesh_cyl(_south_door_pivot, "GrilleBarV_%s_%d" % [gtag, int(gvx * 100.0)], 0.0085, 0.45, Vector3(gvx, 1.72, gz_off) + hinge_off, _mat_dark_steel, Vector3.ZERO, 8)
		for ghy: float in [1.60, 1.84]:
			_add_mesh_cyl(_south_door_pivot, "GrilleBarH_%s_%d" % [gtag, int(ghy * 100.0)], 0.0085, 0.38, Vector3(0.0, ghy, gz_off) + hinge_off, _mat_dark_steel, Vector3(0.0, 0.0, 90.0), 8)
	for vbx: float in [-0.21, 0.0, 0.21]:
		for vby: float in [1.47, 1.97]:
			leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(vbx, vby, -0.172) + hinge_off))

	# 5. Industrial Lever Handle + Deadbolt Escutcheon + Secondary Rotating Spoked Dogging Wheel (North & South!)
	_add_mesh_box(_south_door_pivot, "LockEscutcheonBack", Vector3(0.11, 0.34, 0.028), Vector3(0.54, 1.06, -0.148) + hinge_off, _mat_door_frame)
	_add_mesh_box(_south_door_pivot, "LockEscutcheonBrass", Vector3(0.08, 0.28, 0.018), Vector3(0.54, 1.06, -0.165) + hinge_off, _mat_brass)
	_add_mesh_cyl(_south_door_pivot, "DeadboltCylinder", 0.022, 0.032, Vector3(0.54, 1.14, -0.178) + hinge_off, _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
	_add_mesh_cyl(_south_door_pivot, "LeverSpindle", 0.020, 0.22, Vector3(0.54, 1.01, -0.075) + hinge_off, _mat_cast_iron, Vector3(90.0, 0.0, 0.0), 12)
	_add_mesh_box(_south_door_pivot, "LeverGripArm", Vector3(0.19, 0.030, 0.030), Vector3(0.45, 1.01, -0.220) + hinge_off, _mat_brass)
	# Workshop-side matching brass handle + escutcheon
	_add_mesh_box(_south_door_pivot, "RearLockEscutcheonBack", Vector3(0.11, 0.34, 0.028), Vector3(0.54, 1.06, -0.002) + hinge_off, _mat_door_frame)
	_add_mesh_box(_south_door_pivot, "RearLockEscutcheonBrass", Vector3(0.08, 0.28, 0.018), Vector3(0.54, 1.06, 0.015) + hinge_off, _mat_brass)
	_add_mesh_box(_south_door_pivot, "RearLeverGripArm", Vector3(0.19, 0.030, 0.030), Vector3(0.45, 1.01, 0.055) + hinge_off, _mat_brass)

	# Rotating Spoked Steel Locking Dogging Wheel (both North & South sides under _south_door_wheel_pivot!)
	_south_door_wheel_pivot = Node3D.new()
	_south_door_wheel_pivot.name = "SouthDoorWheelPivot"
	_south_door_wheel_pivot.position = Vector3(0.0, 0.90, -0.075) + hinge_off
	_south_door_pivot.add_child(_south_door_wheel_pivot)
	_add_mesh_cyl(_south_door_wheel_pivot, "DoggingShaft", 0.048, 0.26, Vector3.ZERO, _mat_cast_iron, Vector3(90.0, 0.0, 0.0), 14)
	var dw_tm: TorusMesh = TorusMesh.new()
	dw_tm.inner_radius = 0.155
	dw_tm.outer_radius = 0.185
	dw_tm.rings = 24
	dw_tm.ring_segments = 10
	for w_z: Array in [["N", -0.130], ["S", 0.130]]:
		var wtag: String = str(w_z[0])
		var wz: float = float(w_z[1])
		var dw_mi: MeshInstance3D = MeshInstance3D.new()
		dw_mi.name = "SouthDoorDoggingWheel_%s" % wtag
		dw_mi.mesh = dw_tm
		dw_mi.material_override = _mat_cast_iron
		dw_mi.position = Vector3(0.0, 0.0, wz)
		dw_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		_south_door_wheel_pivot.add_child(dw_mi)
		for sp_i: int in range(5):
			var sa: float = TAU * float(sp_i) / 5.0
			_add_mesh_box(_south_door_wheel_pivot, "DogSpoke_%s_%d" % [wtag, sp_i], Vector3(0.16, 0.022, 0.022), Vector3(cos(sa) * 0.08, sin(sa) * 0.08, wz), _mat_cast_iron, Vector3(0.0, 0.0, rad_to_deg(sa)))

	# 6. Overhead Hydraulic Door Closer Mount on Leaf & Header Shoe
	_add_mesh_box(_south_door_pivot, "CloserMountPlate", Vector3(0.36, 0.095, 0.022), Vector3(-0.32, 2.26, -0.148) + hinge_off, _mat_door_frame)
	_add_mesh_cyl(_south_door_pivot, "CloserCylinder", 0.036, 0.28, Vector3(-0.32, 2.26, -0.188) + hinge_off, _mat_cast_iron, Vector3(0.0, 0.0, 90.0), 14)
	_add_mesh_box(door, "CloserHeaderShoe", Vector3(0.14, 0.06, 0.05), Vector3(0.08, 2.44, -0.248), _mat_cast_iron)

	# 7. Illuminated Overhead НББ Caged Door-Status Pilot Lamps + East Interlock Keycard Box + Armored Conduits
	var lamp_cage: Node3D = Node3D.new()
	lamp_cage.name = "SouthDoorPilotLampCage"
	lamp_cage.position = Vector3(0.0, 3.00, -0.002)
	door.add_child(lamp_cage)
	var sd_globe_red: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#a81c18"), Color("#ff2a2a"), 1.25, 0.90)
	var sd_globe_amb: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#b87c14"), Color("#ffb000"), 1.15, 0.90)
	_spawn_bulkhead_cage_lamp(lamp_cage, "SouthDoorPilotRedGLB", Vector3(-0.115, 0.0, 0.0), Vector3(0.0, 180.0, 0.0), Vector3(0.80, 0.80, 0.80), sd_globe_red)
	_spawn_bulkhead_cage_lamp(lamp_cage, "SouthDoorPilotAmberGLB", Vector3(0.115, 0.0, 0.0), Vector3(0.0, 180.0, 0.0), Vector3(0.80, 0.80, 0.80), sd_globe_amb)
	for lx_p: float in [-0.115, 0.115]:
		var ltag: String = "W" if lx_p < 0.0 else "E"
		_add_mesh_cyl(lamp_cage, "PilotGlandStub_%s" % ltag, 0.010, 0.075, Vector3(lx_p, 0.148, -0.018), _mat_door_frame, Vector3.ZERO, 8)
		_add_mesh_sphere(lamp_cage, "PilotElbow_%s" % ltag, 0.015, Vector3(lx_p, 0.185, -0.018), _mat_cast_iron, 8)
	_add_mesh_cyl(lamp_cage, "PilotCrossConduit", 0.010, 0.23, Vector3(0.0, 0.185, -0.018), _mat_door_frame, Vector3(0.0, 0.0, 90.0), 8)
	_add_mesh_box(lamp_cage, "PilotTJunction", Vector3(0.056, 0.056, 0.044), Vector3(0.0, 0.185, -0.018), _mat_cast_iron)
	_add_mesh_cyl(door, "PilotConduitUp", 0.014, 0.50, Vector3(0.0, 3.43, -0.020), _mat_door_frame, Vector3.ZERO, 10)

	# East Interlock Control Box ("КПП-84") beside South door jamb
	var ilock: Node3D = Node3D.new()
	ilock.name = "SouthDoorInterlockBox"
	ilock.position = Vector3(1.24, 1.38, -0.08)
	door.add_child(ilock)
	_add_mesh_box(ilock, "InterlockBackplate", Vector3(0.32, 0.44, 0.025), Vector3(0.0, 0.0, 0.055), _mat_door_frame)
	_add_mesh_box(ilock, "InterlockBody", Vector3(0.26, 0.36, 0.11), Vector3.ZERO, _mat_armor_door)
	_add_mesh_box(ilock, "InterlockBezel", Vector3(0.23, 0.33, 0.022), Vector3(0.0, 0.0, -0.052), _mat_dark_steel)
	_add_mesh_box(ilock, "InterlockSlot", Vector3(0.14, 0.032, 0.025), Vector3(0.0, -0.08, -0.058), _mat_bakelite)
	_add_mesh_sphere(ilock, "InterlockRedJewel", 0.020, Vector3(-0.05, 0.09, -0.062), _mat_jewel_red, 10)
	_add_mesh_sphere(ilock, "InterlockGreenJewel", 0.020, Vector3(0.05, 0.09, -0.062), _mat_jewel_amber, 10)
	_add_mesh_cyl(ilock, "InterlockGlandTop", 0.022, 0.036, Vector3(0.08, 0.195, 0.03), _mat_brass, Vector3.ZERO, 10)
	_add_mesh_cyl(ilock, "InterlockGlandBot", 0.022, 0.036, Vector3(-0.08, -0.195, 0.03), _mat_brass, Vector3.ZERO, 10)
	_add_mesh_cyl(ilock, "InterlockConduitRiser", 0.015, 2.15, Vector3(0.08, 1.27, 0.03), _mat_door_frame, Vector3.ZERO, 10)
	_add_mesh_cyl(ilock, "InterlockConduitDrop", 0.015, 1.22, Vector3(-0.08, -0.80, 0.03), _mat_door_frame, Vector3.ZERO, 10)
	for icy: float in [0.58, 1.35, 2.02]:
		_add_mesh_box(ilock, "InterlockClamp_%d" % int(icy * 100.0), Vector3(0.056, 0.026, 0.036), Vector3(0.08, icy, 0.042), _mat_cast_iron)

	# 8. Flush Stamped Metal Plaques (leaf plaques mounted to _south_door_pivot with leaf-local brass rivets!)
	_add_plaque_with_text(door, "CorridorElevationPlaque", Vector3(0.0, 2.66, -0.155), Vector3(0.0, 180.0, 0.0), 1.62, 0.28, "SECTOR 84  •  CORRIDOR", "КОРИДОР БЛОКА №4  •  ОТМ. +12.500", Color("#ffb000"), true)
	_add_plaque_with_text(door, "DirectionPlaqueWest", Vector3(-1.44, 1.92, 0.02), Vector3(0.0, 180.0, 0.0), 0.78, 0.22, "МАШИННЫЙ ЗАЛ", "ТУРБИНА К-500  ↑", Color("#e6dec3"), false)

	var leaf_plaque_pos_n: Vector3 = Vector3(0.0, 2.12, -0.148) + hinge_off
	_add_plaque_with_text(_south_door_pivot, "SouthDoorLeafPlaque", leaf_plaque_pos_n, Vector3(0.0, 180.0, 0.0), 0.96, 0.18, "ГЕРМОДВЕРЬ  •  ЮГ-84", "МАСТЕРСКАЯ И СКЛАД ЗИП", Color("#e6dec3"), false, false)
	var leaf_plaque_pos_s: Vector3 = Vector3(0.0, 2.12, -0.002) + hinge_off
	_add_plaque_with_text(_south_door_pivot, "SouthDoorLeafPlaqueRear", leaf_plaque_pos_s, Vector3.ZERO, 0.96, 0.18, "ВЫХОД В КОРИДОР", "МАШИННЫЙ ЗАЛ  •  БЛОК №4", Color("#e6dec3"), false, false)
	for sx_r: float in [-1.0, 1.0]:
		for sy_r: float in [-1.0, 1.0]:
			leaf_brass_bolts.append(Transform3D(rot_x90, leaf_plaque_pos_n + Vector3(sx_r * (0.48 - 0.018), sy_r * (0.09 - 0.018), -0.024)))
			leaf_brass_bolts.append(Transform3D(rot_x90, leaf_plaque_pos_s + Vector3(sx_r * (0.48 - 0.018), sy_r * (0.09 - 0.018), 0.024)))

	# Batch all leaf bolts directly under _south_door_pivot so they rotate cleanly with the door!
	_spawn_local_bolt_mm(_south_door_pivot, "SouthDoorLeafIronBoltsMM", leaf_iron_bolts, _mat_cast_iron)
	_spawn_local_bolt_mm(_south_door_pivot, "SouthDoorLeafBrassBoltsMM", leaf_brass_bolts, _mat_brass)

	# 9. Analytical Jolt Leaf Proxy (AnimatableBody3D) + Layer-2 Wheel Body + Occluder + Spatial Audio
	_south_door_collider = AnimatableBody3D.new()
	_south_door_collider.name = "SouthDoorLeafBody"
	_south_door_collider.sync_to_physics = false
	_south_door_collider.collision_layer = (1 << 0) | (1 << 1)
	_south_door_collider.collision_mask = 0
	_south_door_pivot.add_child(_south_door_collider)
	var door_cs: CollisionShape3D = CollisionShape3D.new()
	door_cs.name = "SouthDoorLeafProxy"
	var door_box: BoxShape3D = BoxShape3D.new()
	door_box.size = Vector3(1.38, 2.28, 0.16)
	door_cs.shape = door_box
	door_cs.position = Vector3(0.0, 1.18, -0.075) + hinge_off
	_south_door_collider.add_child(door_cs)
	_proxy_count += 1
	_add_box_occluder(_south_door_pivot, "SouthDoorLeafOccluder", Vector3(1.26, 2.16, 0.10), Vector3(0.0, 1.18, -0.075) + hinge_off)

	_south_wheel_interact_body = StaticBody3D.new()
	_south_wheel_interact_body.name = "SouthDoorWheelInteractBody"
	_south_wheel_interact_body.collision_layer = (1 << 1)
	_south_wheel_interact_body.collision_mask = 0
	_south_door_wheel_pivot.add_child(_south_wheel_interact_body)
	var wheel_cs: CollisionShape3D = CollisionShape3D.new()
	wheel_cs.name = "SouthDoorWheelProxy"
	var wheel_cyl: CylinderShape3D = CylinderShape3D.new()
	wheel_cyl.radius = 0.22
	wheel_cyl.height = 0.34
	wheel_cs.shape = wheel_cyl
	wheel_cs.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_south_wheel_interact_body.add_child(wheel_cs)
	_proxy_count += 1

	set_south_door_open_immediate(0.0)
	_setup_south_door_audio(door)


func _spawn_local_bolt_mm(parent: Node3D, mm_name: String, xfs: Array[Transform3D], mat: Material) -> void:
	if xfs.is_empty():
		return
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.015
	cm.bottom_radius = 0.015
	cm.height = 0.022
	cm.radial_segments = 6
	mm.mesh = cm
	mm.instance_count = xfs.size()
	for i: int in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	_bolt_count += xfs.size()


func _setup_south_door_audio(door_root: Node3D) -> void:
	if Engine.is_editor_hint():
		return
	_door_wheel_streams = _load_door_stream_pool(PATH_DOOR_WHEEL_SFX)
	_door_unlatch_streams = _load_door_stream_pool(PATH_DOOR_UNLATCH_SFX)
	_door_seal_hiss_streams = _load_door_stream_pool(PATH_DOOR_SEAL_HISS_SFX)
	_door_slam_streams = _load_door_stream_pool(PATH_DOOR_SLAM_SFX)
	_door_stop_streams = _load_door_stream_pool(PATH_DOOR_STOP_SFX)
	_door_blocked_streams = _load_door_stream_pool(PATH_DOOR_BLOCKED_SFX)
	_door_hinge_loop_stream = null
	if ResourceLoader.exists(PATH_DOOR_HINGE_LOOP_SFX):
		var hinge_s: AudioStream = load(PATH_DOOR_HINGE_LOOP_SFX) as AudioStream
		if hinge_s is AudioStreamWAV:
			(hinge_s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		_door_hinge_loop_stream = hinge_s

	_door_sfx_poly = AudioStreamPolyphonic.new()
	_door_sfx_poly.polyphony = 8
	TurbineHallAudioRig3D.ensure_hall_reverb_bus()
	var door_bus: StringName = (
		TurbineHallAudioRig3D.BUS_TURBINE_HALL
		if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL) != -1
		else &"Master"
	)
	_door_sfx_player = AudioStreamPlayer3D.new()
	_door_sfx_player.name = "SouthDoorPolySFX"
	_door_sfx_player.position = Vector3(0.0, 1.30, -0.10)
	_door_sfx_player.stream = _door_sfx_poly
	_door_sfx_player.bus = door_bus
	_door_sfx_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_door_sfx_player.unit_size = 3.2
	_door_sfx_player.max_distance = 24.0
	_door_sfx_player.volume_db = 0.0
	door_root.add_child(_door_sfx_player)
	if TurbineHallAudioRig3D.is_audio_playback_supported():
		_door_sfx_player.play()

	_door_hinge_player = AudioStreamPlayer3D.new()
	_door_hinge_player.name = "SouthDoorHingeLoopSFX"
	_door_hinge_player.position = Vector3(-0.73, 1.30, -0.17)
	_door_hinge_player.stream = _door_hinge_loop_stream
	_door_hinge_player.bus = door_bus
	_door_hinge_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_door_hinge_player.unit_size = 3.2
	_door_hinge_player.max_distance = 24.0
	_door_hinge_player.volume_db = -60.0
	_door_hinge_player.autoplay = false
	door_root.add_child(_door_hinge_player)
	if TurbineHallAudioRig3D.is_audio_playback_supported() and _door_hinge_loop_stream != null:
		_door_hinge_player.play()


func _find_operator_player() -> CharacterBody3D:
	var parent_node: Node = get_parent()
	if parent_node != null:
		var op: CharacterBody3D = parent_node.get_node_or_null("OperatorPlayer") as CharacterBody3D
		if op != null:
			return op
	return null


func _is_player_blocking_south_door_close() -> bool:
	var op: CharacterBody3D = _find_operator_player()
	if op == null:
		return false
	var p: Vector3 = op.global_position
	return absf(p.x) < 0.92 and p.z > (Z_CORRIDOR_END - 1.55) and p.z < (Z_CORRIDOR_END + 0.65) and p.y < 2.55


func _is_south_door_interact_target(obj: Object) -> bool:
	if obj == null:
		return false
	return obj == _south_door_collider or obj == _south_wheel_interact_body


func toggle_south_door() -> void:
	if _south_door_pivot == null:
		return
	if _south_door_tween != null and _south_door_tween.is_valid():
		_south_door_tween.kill()
	if _south_wheel_tween != null and _south_wheel_tween.is_valid():
		_south_wheel_tween.kill()
	_south_door_dragging = false

	var opening: bool = _south_door_open_frac < 0.35
	if not opening and _is_player_blocking_south_door_close():
		_play_door_sfx_pool(_door_blocked_streams, -1.0, _door_rng.randf_range(0.94, 1.04))
		var cur_deg: float = _south_door_pivot.rotation_degrees.y
		var bump_deg: float = maxf(cur_deg - 4.5, 42.0)
		_south_door_tween = create_tween()
		_south_door_tween.tween_property(_south_door_pivot, "rotation_degrees:y", bump_deg, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_south_door_tween.tween_property(_south_door_pivot, "rotation_degrees:y", cur_deg, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		return

	var target_frac: float = (SOUTH_DOOR_DEFAULT_DEG / SOUTH_DOOR_MAX_DEG) if opening else 0.0
	var target_deg: float = lerpf(0.0, SOUTH_DOOR_MAX_DEG, target_frac)
	_south_door_open_frac = target_frac

	_south_door_tween = create_tween()
	if opening:
		_play_door_sfx_pool(_door_wheel_streams, -2.0, _door_rng.randf_range(0.96, 1.04))
		_play_door_sfx_pool(_door_unlatch_streams, -1.5, _door_rng.randf_range(0.95, 1.05))
		if _south_door_wheel_pivot != null:
			_south_door_tween.tween_property(_south_door_wheel_pivot, "rotation_degrees:z", 210.0, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_south_door_tween.parallel().tween_interval(0.10)
			_south_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_seal_hiss_streams, -4.0, 1.0))
		else:
			_play_door_sfx_pool(_door_seal_hiss_streams, -4.0, 1.0)
		_south_door_tween.tween_property(_south_door_pivot, "rotation_degrees:y", target_deg, 0.68).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_south_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_stop_streams, -2.5, 0.96))
	else:
		_south_door_tween.tween_property(_south_door_pivot, "rotation_degrees:y", target_deg, 0.62).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		_south_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_slam_streams, 0.0, 0.96))
		if _south_door_wheel_pivot != null:
			_south_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_wheel_streams, -2.0, 0.92))
			_south_door_tween.tween_property(_south_door_wheel_pivot, "rotation_degrees:z", 0.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_south_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_unlatch_streams, -1.5, 0.90))
		else:
			_south_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_unlatch_streams, -1.5, 0.90))


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode or _south_door_collider == null:
		return

	if event.is_action_pressed("interact"):
		var ray_pos: Vector2 = get_viewport().get_visible_rect().size * 0.5
		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			ray_pos = get_viewport().get_mouse_position()
		if _is_south_door_interact_target(_raycast_south_door(ray_pos, SOUTH_DOOR_INTERACT_RANGE_M)):
			toggle_south_door()
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var screen_pos: Vector2 = mb.position
				if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
					screen_pos = get_viewport().get_visible_rect().size * 0.5
				if _is_south_door_interact_target(_raycast_south_door(screen_pos, SOUTH_DOOR_INTERACT_RANGE_M)):
					_begin_south_door_drag()
					get_viewport().set_input_as_handled()
					return
			elif _south_door_dragging:
				_end_south_door_drag()
				get_viewport().set_input_as_handled()
				return
	elif event is InputEventMouseMotion and _south_door_dragging:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_south_door_drag(mm.relative)
		get_viewport().set_input_as_handled()


func _raycast_south_door(screen_pos: Vector2, max_dist: float) -> Object:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return null
	var world: World3D = get_world_3d()
	if world == null:
		return null
	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * max_dist
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	var op: CharacterBody3D = _find_operator_player()
	if op != null:
		query.exclude = [op.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.get("collider")


func _compute_south_door_open_screen_dir() -> Vector2:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or _south_door_pivot == null:
		return Vector2(-1.0, 0.0)
	var open_world_dir: Vector3 = (-_south_door_pivot.global_transform.basis.z).normalized()
	var cam_right: Vector3 = cam.global_transform.basis.x
	var cam_fwd: Vector3 = -cam.global_transform.basis.z
	var right_dot: float = open_world_dir.dot(cam_right)
	var push_dot: float = open_world_dir.dot(cam_fwd)
	var dir2d: Vector2 = Vector2(right_dot, -push_dot)
	if dir2d.length_squared() < 0.0001:
		return Vector2(-1.0, 0.0)
	return dir2d.normalized()


func _begin_south_door_drag() -> void:
	if _south_door_tween != null and _south_door_tween.is_valid():
		_south_door_tween.kill()
	if _south_wheel_tween != null and _south_wheel_tween.is_valid():
		_south_wheel_tween.kill()
	_south_door_dragging = true
	_drag_seal_hiss_armed = _south_door_open_frac <= 0.06
	_south_door_drag_screen_dir = _compute_south_door_open_screen_dir()
	_play_door_sfx_pool(_door_unlatch_streams, -4.0, _door_rng.randf_range(0.92, 1.02))


func _update_south_door_drag(relative: Vector2) -> void:
	var live_dir: Vector2 = _compute_south_door_open_screen_dir()
	_south_door_drag_screen_dir = _south_door_drag_screen_dir.lerp(live_dir, 0.25).normalized()
	var delta_frac: float = relative.dot(_south_door_drag_screen_dir) / SOUTH_DOOR_DRAG_PIXELS
	var min_frac: float = 0.56 if (_is_player_blocking_south_door_close() and _south_door_open_frac >= 0.52) else 0.0
	var prev_frac: float = _south_door_open_frac
	_south_door_open_frac = clampf(_south_door_open_frac + delta_frac, min_frac, 1.0)
	if _drag_seal_hiss_armed and prev_frac <= 0.06 and _south_door_open_frac > 0.06:
		_drag_seal_hiss_armed = false
		_play_door_sfx_pool(_door_wheel_streams, -3.5, 1.02)
		_play_door_sfx_pool(_door_seal_hiss_streams, -4.5, _door_rng.randf_range(0.96, 1.05))
	elif _south_door_open_frac <= 0.02:
		_drag_seal_hiss_armed = true
	if _south_door_pivot != null:
		_south_door_pivot.rotation_degrees.y = lerpf(0.0, SOUTH_DOOR_MAX_DEG, _south_door_open_frac)
	if _south_door_wheel_pivot != null:
		var latch_t: float = clampf(_south_door_open_frac / 0.14, 0.0, 1.0)
		_south_door_wheel_pivot.rotation_degrees.z = lerpf(0.0, 210.0, latch_t)


func _end_south_door_drag() -> void:
	_south_door_dragging = false
	if _south_door_pivot == null:
		return
	var prev_frac: float = _south_door_open_frac
	var target_frac: float = _south_door_open_frac
	if _south_door_open_frac < 0.18:
		target_frac = 0.0
	elif _south_door_open_frac > 0.88:
		target_frac = SOUTH_DOOR_DEFAULT_DEG / SOUTH_DOOR_MAX_DEG
	_south_door_open_frac = target_frac
	var target_deg: float = lerpf(0.0, SOUTH_DOOR_MAX_DEG, target_frac)
	_south_door_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_south_door_tween.tween_property(_south_door_pivot, "rotation_degrees:y", target_deg, 0.28)
	if target_frac <= 0.01:
		_south_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_slam_streams, 0.0, 0.96))
		_south_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_unlatch_streams, -2.0, 0.90))
	elif absf(target_frac - prev_frac) > 0.04:
		_south_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_stop_streams, -3.0, 0.98))
	if _south_door_wheel_pivot != null:
		var wheel_target: float = 0.0 if target_frac <= 0.01 else 210.0
		_south_wheel_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_south_wheel_tween.tween_property(_south_door_wheel_pivot, "rotation_degrees:z", wheel_target, 0.24)


func _load_door_stream_pool(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		if not ResourceLoader.exists(p):
			continue
		var s: AudioStream = load(p) as AudioStream
		if s != null:
			out.append(s)
	return out


func _play_door_sfx_pool(pool: Array[AudioStream], vol_db: float, pitch_scale: float) -> void:
	if pool.is_empty():
		return
	var clip: AudioStream = pool[_door_rng.randi_range(0, pool.size() - 1)]
	_play_door_sfx(clip, vol_db, pitch_scale)


func _play_door_sfx(stream: AudioStream, vol_db: float, pitch_scale: float) -> void:
	if Engine.is_editor_hint() or stream == null or _door_sfx_player == null:
		return
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var bus_idx: int = AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL)
	if bus_idx != -1:
		_door_sfx_player.bus = TurbineHallAudioRig3D.BUS_TURBINE_HALL
	if not _door_sfx_player.playing:
		_door_sfx_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _door_sfx_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(stream, 0.0, vol_db, pitch_scale)


func _make_dosimeter_dial_texture(needle_frac: float) -> ImageTexture:
	var w: int = 128
	var h: int = 96
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var bg: Color = Color("#132018")
	var rim: Color = Color("#0b0f0d")
	var tick_col: Color = Color("#33ff66")
	var warn_col: Color = Color("#ff2a2a")
	var needle_col: Color = Color("#ffb000")
	img.fill(bg)

	for x: int in range(w):
		for y: int in range(h):
			if x < 6 or x >= w - 6 or y < 6 or y >= h - 6:
				img.set_pixel(x, y, rim)
	var cx: float = 64.0
	var cy: float = 78.0
	for i: int in range(25):
		var frac: float = float(i) / 24.0
		var ang: float = lerpf(-PI * 0.80, -PI * 0.20, frac)
		var r0: float = 34.0 if (i % 4 == 0) else 42.0
		var r1: float = 54.0
		var col: Color = warn_col if frac > 0.72 else tick_col
		for s: int in range(20):
			var rr: float = lerpf(r0, r1, float(s) / 19.0)
			var px: int = int(round(cx + cos(ang) * rr))
			var py: int = int(round(cy + sin(ang) * rr))
			for ox: int in range(-1, 2):
				for oy: int in range(-1, 2):
					if px + ox >= 0 and px + ox < w and py + oy >= 0 and py + oy < h:
						img.set_pixel(px + ox, py + oy, col)
	var nang: float = lerpf(-PI * 0.80, -PI * 0.20, needle_frac)
	for s: int in range(50):
		var px: int = int(round(cx + cos(nang) * float(s)))
		var py: int = int(round(cy + sin(nang) * float(s)))
		for ox: int in range(-2, 3):
			for oy: int in range(-2, 3):
				if px + ox >= 0 and px + ox < w and py + oy >= 0 and py + oy < h:
					img.set_pixel(px + ox, py + oy, needle_col)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _make_safety_board_texture() -> ImageTexture:
	# High-contrast aged 1984 Soviet radiation safety chart ("РАДИАЦИОННАЯ БЕЗОПАСНОСТЬ")
	var w: int = 512
	var h: int = 384
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var paper: Color = Color("#cfc5a6")
	var border_col: Color = Color("#242a26")
	var header_red: Color = Color("#7c1e18")
	var warn_yel: Color = Color("#c8931a")
	var ink_dark: Color = Color("#1d221f")
	var rule_green: Color = Color("#284636")
	img.fill(paper)

	# Aged patina / corner vignette + subtle grime speckles
	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var vx: float = float(x) / float(w - 1)
			var edge: float = maxf(absf(vx - 0.5) * 2.0, absf(vy - 0.5) * 2.0)
			var grime: float = 0.04 * sin(float(x) * 0.13 + cos(float(y) * 0.09) * 2.1) + smoothstep(0.65, 1.0, edge) * 0.18
			var c: Color = paper.darkened(clampf(grime, 0.0, 0.30))
			if x < 10 or x >= w - 10 or y < 10 or y >= h - 10:
				c = border_col
			elif y >= 14 and y < 74 and x >= 14 and x < w - 14:
				c = header_red.darkened(clampf(grime * 0.5, 0.0, 0.2))
			img.set_pixel(x, y, c)

	# Left radiation trefoil emblem inside yellow hazard circle (center x=106, y=184)
	var tcx: float = 106.0
	var tcy: float = 188.0
	for y: int in range(106, 270):
		for x: int in range(24, 188):
			var dx: float = float(x) - tcx
			var dy: float = float(y) - tcy
			var r: float = sqrt(dx * dx + dy * dy)
			if r <= 68.0:
				var col: Color = warn_yel
				if r > 61.0:
					col = ink_dark
				elif r < 13.0:
					col = ink_dark
				elif r > 18.0 and r < 54.0:
					var ang: float = atan2(dy, dx)
					var deg_a: float = fposmod(rad_to_deg(ang) + 360.0, 360.0)
					if (deg_a >= 0.0 and deg_a <= 60.0) or (deg_a >= 120.0 and deg_a <= 180.0) or (deg_a >= 240.0 and deg_a <= 300.0):
						col = ink_dark
				img.set_pixel(x, y, col)

	# Right side: 3 Soviet dosimetry protocol boxes & tabular bars
	for row_i: int in range(3):
		var y0: int = 96 + row_i * 84
		var y1: int = y0 + 68
		var bar_col: Color = rule_green if row_i == 0 else (warn_yel if row_i == 1 else header_red)
		for y: int in range(y0, y1):
			for x: int in range(204, 488):
				if x == 204 or x == 487 or y == y0 or y == y1 - 1:
					img.set_pixel(x, y, ink_dark)
				elif x < 236:
					img.set_pixel(x, y, bar_col)
				elif (y == y0 + 16 or y == y0 + 32 or y == y0 + 48) and x > 248 and x < 470:
					if ((x + row_i * 19) / 14) % 4 != 3:
						img.set_pixel(x, y, ink_dark)
						img.set_pixel(x, y + 1, ink_dark)
						img.set_pixel(x, y + 2, ink_dark)

	# Bottom zone status footer strip
	for y: int in range(336, 364):
		for x: int in range(22, 490):
			if ((x + y) / 18) % 2 == 0:
				img.set_pixel(x, y, warn_yel)
			else:
				img.set_pixel(x, y, ink_dark)

	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _draw_bitmap_cyrillic(img: Image, text: String, ox: int, oy: int, scale_px: int, col: Color, gap: int = 3) -> void:
	var glyphs: Dictionary = {
		"А": ["  ###  ", " #   # ", "#     #", "#######", "#     #", "#     #", "#     #"],
		"Б": ["###### ", "#      ", "###### ", "#     #", "#     #", "#     #", "###### "],
		"В": ["###### ", "#     #", "#     #", "###### ", "#     #", "#     #", "###### "],
		"Г": ["#######", "#      ", "#      ", "#      ", "#      ", "#      ", "#      "],
		"Д": ["  #### ", "  #  # ", "  #  # ", " #   # ", "#######", "#     #", "#     #"],
		"Е": ["#######", "#      ", "#      ", "#####  ", "#      ", "#      ", "#######"],
		"Ж": ["#  #  #", "#  #  #", " # # # ", "  ###  ", " # # # ", "#  #  #", "#  #  #"],
		"З": [" ##### ", "#     #", "      #", "  #### ", "      #", "#     #", " ##### "],
		"И": ["#     #", "#    ##", "#   # #", "#  #  #", "# #   #", "##    #", "#     #"],
		"К": ["#    ##", "#   #  ", "#  #   ", "###    ", "#  #   ", "#   #  ", "#    ##"],
		"Л": ["   ####", "  #   #", "  #   #", " #    #", " #    #", "#     #", "#     #"],
		"М": ["##   ##", "### ###", "# # # #", "#  #  #", "#     #", "#     #", "#     #"],
		"Н": ["#     #", "#     #", "#     #", "#######", "#     #", "#     #", "#     #"],
		"О": [" ##### ", "#     #", "#     #", "#     #", "#     #", "#     #", " ##### "],
		"П": ["#######", "#     #", "#     #", "#     #", "#     #", "#     #", "#     #"],
		"Р": ["###### ", "#     #", "#     #", "###### ", "#      ", "#      ", "#      "],
		"С": [" ##### ", "#     #", "#      ", "#      ", "#      ", "#     #", " ##### "],
		"Т": ["#######", "   #   ", "   #   ", "   #   ", "   #   ", "   #   ", "   #   "],
		"У": ["#     #", "#     #", " #   # ", "  ###  ", "   #   ", "  #    ", "##     "],
		"Ч": ["#     #", "#     #", "#     #", " ######", "      #", "      #", "      #"],
		"Ш": ["#  #  #", "#  #  #", "#  #  #", "#  #  #", "#  #  #", "#  #  #", "#######"],
		"Ы": ["#    # ", "#    # ", "#### # ", "#  # # ", "#  # # ", "#  # # ", "#### # "],
		"Ь": ["#      ", "#      ", "#####  ", "#    # ", "#    # ", "#    # ", "#####  "],
		"№": ["#   # #", "##  # #", "# # # #", "#  ##  ", "#   # #", "#   #  ", "#   #  "],
		"0": [" ##### ", "#    ##", "#   # #", "#  #  #", "# #   #", "##    #", " ##### "],
		"1": ["  ##   ", " ###   ", "  ##   ", "  ##   ", "  ##   ", "  ##   ", "###### "],
		"2": [" ##### ", "#     #", "      #", "  #### ", " #     ", "#      ", "#######"],
		"4": ["#    # ", "#    # ", "#    # ", "#######", "     # ", "     # ", "     # "],
		"5": ["#######", "#      ", "###### ", "      #", "      #", "#     #", " ##### "],
		"6": [" ##### ", "#      ", "###### ", "#     #", "#     #", "#     #", " ##### "],
		"7": ["#######", "     # ", "    #  ", "   #   ", "  #    ", "  #    ", "  #    "],
		"8": [" ##### ", "#     #", "#     #", " ##### ", "#     #", "#     #", " ##### "],
		"-": ["       ", "       ", "       ", " ##### ", "       ", "       ", "       "],
		"+": ["       ", "   #   ", "   #   ", " ##### ", "   #   ", "   #   ", "       "],
		":": ["       ", "  ##   ", "  ##   ", "       ", "  ##   ", "  ##   ", "       "],
		".": ["       ", "       ", "       ", "       ", "       ", "  ##   ", "  ##   "],
		"/": ["     # ", "    #  ", "   #   ", "  #    ", " #     ", "#      ", "       "],
		"•": ["       ", "       ", "  ###  ", "  ###  ", "  ###  ", "       ", "       "],
	}
	var img_w: int = img.get_width()
	var img_h: int = img.get_height()
	var step_x: int = 7 * scale_px + gap
	for ci: int in range(text.length()):
		var ch: String = text.substr(ci, 1)
		if not glyphs.has(ch):
			continue
		var rows: Array = glyphs[ch] as Array
		var gx: int = ox + ci * step_x
		for ry: int in range(rows.size()):
			var rstr: String = str(rows[ry])
			for rx: int in range(rstr.length()):
				if rstr.substr(rx, 1) != "#":
					continue
				for sy: int in range(scale_px):
					for sx: int in range(scale_px):
						var px: int = gx + rx * scale_px + sx
						var py: int = oy + ry * scale_px + sy
						if px >= 0 and px < img_w and py >= 0 and py < img_h:
							img.set_pixel(px, py, col)


func _make_shift_logbook_texture() -> ImageTexture:
	# High-resolution 1024x512 yellowed 1984 Soviet shift ledger ("ЖУРНАЛ СМЕНЫ №4") with ruled columns & Cyrillic log entries!
	var w: int = 1024
	var h: int = 512
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var paper: Color = Color("#ded2b2")
	var rule_blue: Color = Color("#74879a")
	var margin_red: Color = Color("#9b3b36")
	var ink_dark: Color = Color("#1e283c")
	var header_ink: Color = Color("#1c1c1e")
	var stamp_red: Color = Color("#8f241f")

	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var vx: float = float(x) / float(w - 1)
			var edge_v: float = maxf(absf(vx - 0.5) * 2.0, absf(vy - 0.5) * 2.0)
			var spine_dist: float = absf(float(x) - 512.0) / 38.0
			var spine_shade: float = (1.0 - clampf(spine_dist, 0.0, 1.0)) * 0.28
			var fiber: float = 0.025 * sin(float(x) * 0.19 + cos(float(y) * 0.13) * 1.7)
			var dark_amt: float = clampf(smoothstep(0.72, 1.0, edge_v) * 0.22 + spine_shade + fiber, 0.0, 0.45)
			var c: Color = paper.darkened(dark_amt)
			# Subtle coffee-mug ring stain near bottom-right page corner
			var cdx: float = float(x) - 865.0
			var cdy: float = float(y) - 392.0
			var cr: float = sqrt(cdx * cdx + cdy * cdy)
			if cr > 46.0 and cr < 58.0:
				var ring_w: float = 1.0 - absf(cr - 52.0) / 6.0
				c = c.lerp(Color("#6b4a2b"), clampf(ring_w * 0.34, 0.0, 0.34))
			# Ruled horizontal ledger lines & vertical margin/column dividers
			if y >= 78 and y <= 478 and ((y - 78) % 28 == 0):
				if (x >= 36 and x <= 486) or (x >= 538 and x <= 988):
					c = c.lerp(rule_blue, 0.52)
			if y >= 68 and y <= 480:
				if x == 124 or x == 626:
					c = c.lerp(margin_red, 0.62)
				elif x == 356 or x == 846:
					c = c.lerp(rule_blue, 0.48)
			if (y == 68 or y == 70) and ((x >= 36 and x <= 486) or (x >= 538 and x <= 988)):
				c = header_ink
			img.set_pixel(x, y, c)

	# Left & Right Page Headers
	_draw_bitmap_cyrillic(img, "ЖУРНАЛ СМЕНЫ №4", 54, 30, 3, header_ink, 4)
	_draw_bitmap_cyrillic(img, "СЕКТОР 84 • ОТМ +12.5", 554, 30, 3, header_ink, 3)

	# Left Page Shift Entries (time + station + status)
	var left_rows: Array[String] = [
		"00:00  РЗБ-04   НОРМА",
		"01:00  ДП-6     НОРМА",
		"02:00  МАШЗАЛ   100",
		"03:00  НАСОС    РАБОТА",
		"04:00  РЗБ-04   НОРМА",
		"05:00  КПП-84   ЗАКРЫТ",
		"06:00  ОТМ 12.5 ПРОВЕР",
	]
	for ri: int in range(left_rows.size()):
		_draw_bitmap_cyrillic(img, left_rows[ri], 46, 86 + ri * 56, 2, ink_dark, 3)

	# Right Page Shift Entries & Red Inspector Stamp
	var right_rows: Array[String] = [
		"00:00  ЗОНА 4   285",
		"02:00  ДАВЛ     70",
		"04:00  ШЛЮЗ     НОРМА",
		"06:00  СМЕНА    ОЛЕГ",
	]
	for ri: int in range(right_rows.size()):
		_draw_bitmap_cyrillic(img, right_rows[ri], 548, 86 + ri * 56, 2, ink_dark, 3)

	# Red stamped inspector box ("ПРОВЕРЕНО") on bottom-right page
	for sy: int in range(318, 366):
		for sx: int in range(598, 816):
			if sy < 322 or sy > 361 or sx < 602 or sx > 811:
				var chip: float = fposmod(sin(float(sx) * 1.9 + float(sy) * 2.7) * 8192.0, 1.0)
				if chip > 0.16:
					img.set_pixel(sx, sy, img.get_pixel(sx, sy).lerp(stamp_red, 0.72))
	_draw_bitmap_cyrillic(img, "ПРОВЕРЕНО", 622, 334, 2, stamp_red, 4)

	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _make_dp6_microammeter_texture() -> ImageTexture:
	# High-resolution 512x384 aged cream-ivory 1984 Soviet ДП-6 analog microammeter dial (physical 3D needle sits in front!)
	var w: int = 512
	var h: int = 384
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var ivory: Color = Color("#ddd5bc")
	var ink: Color = Color("#181b1a")
	var warn_red: Color = Color("#a81e18")
	var sub_green: Color = Color("#2b5642")

	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var vx: float = float(x) / float(w - 1)
			var edge: float = maxf(absf(vx - 0.5) * 2.0, absf(vy - 0.5) * 2.0)
			var grain: float = 0.02 * sin(float(x) * 0.27 + cos(float(y) * 0.19) * 1.9)
			var vig: float = smoothstep(0.76, 1.0, edge) * 0.36
			var c: Color = ivory.darkened(clampf(vig + grain, 0.0, 0.42))
			if x < 10 or x >= w - 10 or y < 10 or y >= h - 10:
				c = Color("#131615")
			img.set_pixel(x, y, c)

	var cx: float = 256.0
	var cy: float = 320.0
	var a0: float = deg_to_rad(-146.0)
	var a1: float = deg_to_rad(-34.0)

	# Draw concentric scale arcs (main outer black + danger crimson sector + inner secondary green arc)
	for s: int in range(360):
		var t: float = float(s) / 359.0
		var ang: float = lerpf(a0, a1, t)
		var ca: float = cos(ang)
		var sa: float = sin(ang)
		var arc_col: Color = warn_red if t > 0.72 else ink
		var arc_thick: int = 5 if t > 0.72 else 3
		for dr: int in range(-arc_thick, arc_thick + 1):
			var rr: float = 210.0 + float(dr)
			var px: int = int(round(cx + ca * rr))
			var py: int = int(round(cy + sa * rr))
			if px >= 12 and px < w - 12 and py >= 12 and py < h - 12:
				img.set_pixel(px, py, arc_col)
		# Inner fine secondary scale arc
		for dr2: int in range(-1, 2):
			var rr2: float = 166.0 + float(dr2)
			var px2: int = int(round(cx + ca * rr2))
			var py2: int = int(round(cy + sa * rr2))
			if px2 >= 12 and px2 < w - 12 and py2 >= 12 and py2 < h - 12:
				img.set_pixel(px2, py2, sub_green)

	# 41 radial tick graduations (major ticks every 5 divisions)
	for ti: int in range(41):
		var tf: float = float(ti) / 40.0
		var ang: float = lerpf(a0, a1, tf)
		var ca: float = cos(ang)
		var sa: float = sin(ang)
		var is_major: bool = (ti % 5 == 0)
		var r_in: float = 180.0 if is_major else 194.0
		var r_out: float = 224.0 if is_major else 218.0
		var tcol: Color = warn_red if tf > 0.72 else ink
		var half_w: int = 2 if is_major else 1
		for step_i: int in range(48):
			var rr: float = lerpf(r_in, r_out, float(step_i) / 47.0)
			var px: int = int(round(cx + ca * rr))
			var py: int = int(round(cy + sa * rr))
			for ox: int in range(-half_w, half_w + 1):
				for oy: int in range(-half_w, half_w + 1):
					if px + ox >= 12 and px + ox < w - 12 and py + oy >= 12 and py + oy < h - 12:
						img.set_pixel(px + ox, py + oy, tcol)

	# Scale numbers + Soviet ДП-6 Cyrillic face markings
	_draw_bitmap_cyrillic(img, "0", 72, 162, 2, ink, 2)
	_draw_bitmap_cyrillic(img, "50", 148, 86, 2, ink, 2)
	_draw_bitmap_cyrillic(img, "100", 232, 66, 2, ink, 2)
	_draw_bitmap_cyrillic(img, "200", 392, 154, 2, warn_red, 2)
	_draw_bitmap_cyrillic(img, "ДП-6", 220, 174, 3, ink, 4)
	_draw_bitmap_cyrillic(img, "МР/Ч", 224, 214, 2, sub_green, 3)
	_draw_bitmap_cyrillic(img, "СССР • ГОСТ 84", 150, 260, 2, ink, 3)

	# Dark recessed pivot socket shadow at bottom center
	for py: int in range(292, 348):
		for px: int in range(228, 284):
			var d: float = Vector2(float(px) - cx, float(py) - cy).length()
			if d < 22.0:
				img.set_pixel(px, py, Color("#1b1d1c"))

	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _apply_cad_material_slots(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var scount: int = mi.mesh.get_surface_count()
			for si: int in range(scount):
				var surf_mat: Material = mi.mesh.surface_get_material(si)
				var sname: String = ""
				if surf_mat != null:
					sname = surf_mat.resource_name.to_lower()
				if sname.is_empty():
					sname = mi.name.to_lower()
				var matched: bool = false
				for key_var: Variant in slot_map.keys():
					var key: String = str(key_var).to_lower()
					if sname == key:
						mi.set_surface_override_material(si, slot_map[key_var] as Material)
						matched = true
						break
				if not matched:
					for key_var: Variant in slot_map.keys():
						var key: String = str(key_var).to_lower()
						if sname.contains(key):
							mi.set_surface_override_material(si, slot_map[key_var] as Material)
							break
	for ch: Node in node.get_children():
		_apply_cad_material_slots(ch, slot_map)


func _make_clearcoat_glass_mat(
	albedo: Color,
	em_col: Color = Color.BLACK,
	em_energy: float = 0.0,
	alpha_override: float = -1.0
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	var final_a: float = albedo.a if alpha_override < 0.0 else alpha_override
	if final_a < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(albedo.r, albedo.g, albedo.b, final_a)
	mat.roughness = 0.14 if em_energy > 0.0 else 0.08
	mat.metallic = 0.06
	mat.clearcoat_enabled = true
	mat.clearcoat = 0.88
	mat.clearcoat_roughness = 0.08
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	if em_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = em_col
		mat.emission_energy_multiplier = em_energy
	_procedural_mats.append(mat)
	return mat


func _spawn_bulkhead_cage_lamp(
	parent: Node3D,
	node_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	scale_vec: Vector3,
	globe_mat: Material
) -> Node3D:
	var lamp_scene: PackedScene = load(PATH_CAGE_LAMP_GLB) as PackedScene
	if lamp_scene == null:
		return null
	var inst: Node3D = lamp_scene.instantiate() as Node3D
	inst.name = node_name
	inst.position = pos
	inst.rotation_degrees = rot_deg
	inst.scale = scale_vec
	parent.add_child(inst)
	_apply_cad_material_slots(inst, {
		"cast_iron": _mat_cast_iron,
		"chrome": _mat_stainless,
		"brass": _mat_brass,
		"glass_globe": globe_mat,
	})
	return inst


func _build_dosimetry_portal_rzb04() -> void:
	# Walk-through Soviet radiation control frame ("РЗБ-04") at Z = +34.0 (2.52m clear center aisle!)
	var rzb: Node3D = Node3D.new()
	rzb.name = "DosimetryPortalRZB04"
	rzb.position = Vector3(0.0, 0.0, 34.00)
	add_child(rzb)

	var mat_dial_a: StandardMaterial3D = StandardMaterial3D.new()
	mat_dial_a.albedo_texture = _make_dosimeter_dial_texture(0.32)
	mat_dial_a.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_dial_a.roughness = 0.65
	mat_dial_a.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	mat_dial_a.emission_enabled = true
	mat_dial_a.emission_texture = mat_dial_a.albedo_texture
	mat_dial_a.emission_energy_multiplier = 0.75
	_procedural_mats.append(mat_dial_a)

	# Floor checkered/ribbed dark rubber step mat
	_add_mesh_box(rzb, "FloorStepMat", Vector3(2.60, 0.016, 1.16), Vector3(0.0, 0.008, 0.0), _mat_rubber)
	for rg: int in range(-4, 5):
		_add_mesh_box(rzb, "FloorMatRib_%d" % rg, Vector3(2.48, 0.012, 0.042), Vector3(0.0, 0.014, float(rg) * 0.115), _mat_door_frame)
	_add_mesh_box(rzb, "FloorThresholdBarN", Vector3(2.60, 0.020, 0.06), Vector3(0.0, 0.010, -0.57), _mat_hazard_yellow)
	_add_mesh_box(rzb, "FloorThresholdBarS", Vector3(2.60, 0.020, 0.06), Vector3(0.0, 0.010, 0.57), _mat_hazard_yellow)

	# Twin Soviet steel sensor pillars at X = ±1.44m (proxy width 0.36 -> inner edge ±1.26m -> 100% clear |X|<=1.25m!)
	var louver_xfs: Array[Transform3D] = []
	for side_sign: float in [-1.0, 1.0]:
		var px: float = side_sign * 1.44
		var tag: String = "W" if side_sign < 0.0 else "E"
		_add_mesh_box(rzb, "PillarBase_%s" % tag, Vector3(0.46, 0.07, 0.58), Vector3(px, 0.035, 0.0), _mat_cast_iron)
		_add_mesh_box(rzb, "PillarColumn_%s" % tag, Vector3(0.34, 2.38, 0.44), Vector3(px, 1.22, 0.0), _mat_dado_green)
		for cx_c: float in [-0.165, 0.165]:
			for cz_c: float in [-0.215, 0.215]:
				_add_mesh_box(rzb, "PillarCorner_%s_%d_%d" % [tag, int(cx_c * 100), int(cz_c * 100)], Vector3(0.038, 2.34, 0.038), Vector3(px + cx_c, 1.22, cz_c), _mat_door_frame)
				_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(px + cx_c * 1.15, 0.078, 34.0 + cz_c * 1.15)))
		_add_mesh_box(rzb, "HandProbeRecess_%s" % tag, Vector3(0.04, 0.34, 0.24), Vector3(px - side_sign * 0.165, 1.04, 0.0), _mat_stainless)
		_add_mesh_box(rzb, "SensorWindowFrame_%s" % tag, Vector3(0.045, 1.48, 0.28), Vector3(px - side_sign * 0.172, 1.18, 0.0), _mat_door_frame)
		_add_mesh_box(rzb, "SensorDarkCavity_%s" % tag, Vector3(0.02, 1.40, 0.23), Vector3(px - side_sign * 0.185, 1.18, 0.0), _mat_bakelite)
		for li: int in range(16):
			var ly: float = 0.56 + float(li) * 0.082
			var tilt: float = -0.35 * side_sign
			louver_xfs.append(Transform3D(Basis(Vector3.FORWARD, tilt), Vector3(px - side_sign * 0.194, ly, 34.0)))
		# Both North and South facing analog micro-Roentgen dials + status jewels (visible from BOTH approaches!)
		for z_face: float in [-1.0, 1.0]:
			var ftag: String = "N" if z_face < 0.0 else "S"
			_add_mesh_box(rzb, "DialHousing_%s_%s" % [tag, ftag], Vector3(0.22, 0.18, 0.04), Vector3(px, 1.62, z_face * 0.23), _mat_bakelite)
			var df_mi: MeshInstance3D = MeshInstance3D.new()
			df_mi.name = "DialFace_%s_%s" % [tag, ftag]
			var dqm: QuadMesh = QuadMesh.new()
			dqm.size = Vector2(0.18, 0.14)
			df_mi.mesh = dqm
			df_mi.material_override = mat_dial_a
			df_mi.position = Vector3(px, 1.62, z_face * 0.252)
			if z_face < 0.0:
				df_mi.rotation_degrees = Vector3(0.0, 180.0, 0.0)
			rzb.add_child(df_mi)
			_add_mesh_cyl(rzb, "JewelBezelG_%s_%s" % [tag, ftag], 0.025, 0.016, Vector3(px - 0.05, 1.82, z_face * 0.226), _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
			_add_mesh_cyl(rzb, "JewelBezelA_%s_%s" % [tag, ftag], 0.025, 0.016, Vector3(px + 0.05, 1.82, z_face * 0.226), _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
			_add_mesh_sphere(rzb, "JewelGreen_%s_%s" % [tag, ftag], 0.018, Vector3(px - 0.05, 1.82, z_face * 0.236), _mat_jewel_green, 10)
			_add_mesh_sphere(rzb, "JewelAmber_%s_%s" % [tag, ftag], 0.018, Vector3(px + 0.05, 1.82, z_face * 0.236), _mat_jewel_amber, 10)
		# Overhead junction box & steel conduit anchoring cleanly to ceiling
		_add_mesh_box(rzb, "TopJunctionBox_%s" % tag, Vector3(0.24, 0.16, 0.24), Vector3(px, 2.86, 0.0), _mat_cast_iron)
		_add_mesh_cyl(rzb, "TopConduitRiser_%s" % tag, 0.020, 0.85, Vector3(px, 3.28, 0.0), _mat_door_frame, Vector3.ZERO, 10)
		_add_box_proxy("DosimetryPillarProxy_%s" % tag, Vector3(0.36, 2.45, 0.52), Vector3(px, 1.225, 34.00))

	if not louver_xfs.is_empty():
		var mmi_l: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi_l.name = "DosimetryGeigerLouversMM"
		var mm_l: MultiMesh = MultiMesh.new()
		mm_l.transform_format = MultiMesh.TRANSFORM_3D
		var bm_l: BoxMesh = BoxMesh.new()
		bm_l.size = Vector3(0.016, 0.024, 0.22)
		mm_l.mesh = bm_l
		mm_l.instance_count = louver_xfs.size()
		for i: int in range(louver_xfs.size()):
			mm_l.set_instance_transform(i, louver_xfs[i])
		mmi_l.multimesh = mm_l
		mmi_l.material_override = _mat_galvanized
		add_child(mmi_l)

	# Overhead Dosimetry Portal Arch Header (Y = 2.44..2.84m) + Caged Overhead Pass/Alarm Beacons + Flush Plaques
	_add_mesh_box(rzb, "PortalArchBridge", Vector3(3.26, 0.38, 0.50), Vector3(0.0, 2.61, 0.0), _mat_dado_green)
	_add_mesh_box(rzb, "PortalArchTopCap", Vector3(3.30, 0.045, 0.54), Vector3(0.0, 2.81, 0.0), _mat_door_frame)
	_add_mesh_box(rzb, "PortalArchStripe", Vector3(3.28, 0.07, 0.52), Vector3(0.0, 2.44, 0.0), _mat_hazard_yellow)
	# Twin overhead НББ caged status beacons atop arch header (green OK / red alarm, base flush at Y = 2.832!)
	var rzb_globe_grn: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#1e9c44"), Color("#24cc55"), 1.18, 0.90)
	var rzb_globe_red: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#a81c18"), Color("#ff2a2a"), 1.22, 0.90)
	for bs: float in [-1.0, 1.0]:
		var btag: String = "W" if bs < 0.0 else "E"
		var gmat: Material = rzb_globe_grn if bs < 0.0 else rzb_globe_red
		_spawn_bulkhead_cage_lamp(rzb, "PortalBeaconCageLamp_%s" % btag, Vector3(bs * 1.02, 2.832, 0.0), Vector3(-90.0, 0.0, 0.0), Vector3(0.82, 0.82, 0.82), gmat)
	_add_plaque_with_text(rzb, "DosimetryHeaderPlaque_S", Vector3(0.0, 2.63, 0.255), Vector3.ZERO, 1.68, 0.26, "КОНТРОЛЬ РАДИАЦИИ", "РАДИОМЕТР  РЗБ-04  •  НОРМА", Color("#ffb000"), false)
	_add_plaque_with_text(rzb, "DosimetryHeaderPlaque_N", Vector3(0.0, 2.63, -0.255), Vector3(0.0, 180.0, 0.0), 1.68, 0.26, "КОНТРОЛЬ РАДИАЦИИ", "ВЫХОД К МАШИННОМУ ЗАЛУ", Color("#ffb000"), false)


func _build_technical_side_doors() -> void:
	var doors_root: Node3D = Node3D.new()
	doors_root.name = "TechnicalSideDoors"
	add_child(doors_root)

	# [world_x, side_sign (-1=West/+1=East), world_z, label_cyrillic, sub_txt, pilot_is_red]
	var specs: Array[Array] = [
		[-CORR_HALF_W, -1.0, 44.0, "НАСОСНАЯ", "ПОМ. №104  •  ВХОД ПЕРСОНАЛА", false],
		[CORR_HALF_W, 1.0, 40.0, "ЩИТОВАЯ 6 кВ", "ВЫСОКОЕ НАПРЯЖЕНИЕ • ЗАПРЕЩЕНО", true],
		[-CORR_HALF_W, -1.0, 36.0, "САНПРОПУСКНИК", "РЗБ  •  ДЕЗАКТИВАЦИЯ", false],
	]
	var rot_z90: Basis = Basis(Vector3.FORWARD, PI * 0.5)

	for idx: int in range(specs.size()):
		var wx: float = float(specs[idx][0])
		var side_sign: float = float(specs[idx][1])
		var wz: float = float(specs[idx][2])
		var title_t: String = str(specs[idx][3])
		var sub_t: String = str(specs[idx][4])
		var pilot_red: bool = bool(specs[idx][5])
		var face_dir: float = -side_sign
		var rot_y: float = 90.0 if side_sign < 0.0 else -90.0

		var d_node: Node3D = Node3D.new()
		d_node.name = "TechSideDoor_%d" % idx
		d_node.position = Vector3(wx, 0.0, wz)
		doors_root.add_child(d_node)

		# 1. Deeply Recessed 2-Tier Armored Steel Doorframe (projects 0.16m cleanly from wall!)
		_add_mesh_box(d_node, "FramePostN", Vector3(0.16, 2.34, 0.14), Vector3(face_dir * 0.08, 1.17, -0.62), _mat_door_frame)
		_add_mesh_box(d_node, "FramePostS", Vector3(0.16, 2.34, 0.14), Vector3(face_dir * 0.08, 1.17, 0.62), _mat_door_frame)
		_add_mesh_box(d_node, "FrameHeader", Vector3(0.18, 0.15, 1.40), Vector3(face_dir * 0.09, 2.31, 0.0), _mat_door_frame)
		# Inner rebate stop & threshold sill plate
		_add_mesh_box(d_node, "FrameRebateN", Vector3(0.08, 2.22, 0.05), Vector3(face_dir * 0.05, 1.11, -0.535), _mat_cast_iron)
		_add_mesh_box(d_node, "FrameRebateS", Vector3(0.08, 2.22, 0.05), Vector3(face_dir * 0.05, 1.11, 0.535), _mat_cast_iron)
		_add_mesh_box(d_node, "FrameRebateTop", Vector3(0.08, 0.05, 1.12), Vector3(face_dir * 0.05, 2.21, 0.0), _mat_cast_iron)
		_add_mesh_box(d_node, "ThresholdSill", Vector3(0.22, 0.036, 1.38), Vector3(face_dir * 0.10, 0.018, 0.0), _mat_cast_iron)
		_add_mesh_box(d_node, "ThresholdHazard", Vector3(0.04, 0.016, 1.34), Vector3(face_dir * 0.21, 0.008, 0.0), _mat_hazard_yellow)

		# Bolted Corner Gusset Plates & Jamb Hex-Bolt Rows
		for zs: float in [-1.0, 1.0]:
			var ztag: String = "N" if zs < 0.0 else "S"
			_add_mesh_box(d_node, "TopGusset_%s" % ztag, Vector3(0.028, 0.18, 0.18), Vector3(face_dir * 0.168, 2.24, zs * 0.58), _mat_cast_iron, Vector3(45.0, 0.0, 0.0))
			_add_mesh_box(d_node, "BotGusset_%s" % ztag, Vector3(0.028, 0.18, 0.16), Vector3(face_dir * 0.168, 0.12, zs * 0.62), _mat_cast_iron)
			for jy: float in [0.16, 0.56, 1.04, 1.52, 1.98, 2.30]:
				_bolt_xf.append(Transform3D(rot_z90, Vector3(wx + face_dir * 0.172, jy, wz + zs * 0.62)))
		for hz_b: float in [-0.36, 0.0, 0.36]:
			_bolt_xf.append(Transform3D(rot_z90, Vector3(wx + face_dir * 0.188, 2.31, wz + hz_b)))

		# 2. Multi-Layer Armored Recessed Door Leaf + Welded Stiles/Rails + Riveted Ribbed Steel Kickplate
		_add_mesh_box(d_node, "DoorLeafCore", Vector3(0.065, 2.18, 1.04), Vector3(face_dir * 0.045, 1.11, 0.0), _mat_armor_door)
		_add_mesh_box(d_node, "DoorStileN", Vector3(0.032, 2.16, 0.10), Vector3(face_dir * 0.088, 1.11, -0.47), _mat_olive_door)
		_add_mesh_box(d_node, "DoorStileS", Vector3(0.032, 2.16, 0.10), Vector3(face_dir * 0.088, 1.11, 0.47), _mat_olive_door)
		_add_mesh_box(d_node, "DoorRailTop", Vector3(0.032, 0.12, 1.04), Vector3(face_dir * 0.088, 2.13, 0.0), _mat_olive_door)
		_add_mesh_box(d_node, "DoorRailMid", Vector3(0.030, 0.10, 0.88), Vector3(face_dir * 0.086, 1.18, 0.0), _mat_door_frame)
		_add_mesh_box(d_node, "DoorKickPlate", Vector3(0.022, 0.40, 0.96), Vector3(face_dir * 0.094, 0.24, 0.0), _mat_ribbed_steel)
		for kz: float in [-0.40, -0.14, 0.14, 0.40]:
			_bolt_xf.append(Transform3D(rot_z90, Vector3(wx + face_dir * 0.112, 0.40, wz + kz)))
			_bolt_xf.append(Transform3D(rot_z90, Vector3(wx + face_dir * 0.112, 0.08, wz + kz)))

		# 3. 3 Heavy Cast-Iron Barrel Hinges + Bolted Strap Plates spanning jamb to leaf
		for hy: float in [0.40, 1.14, 1.88]:
			var htag: int = int(hy * 100.0)
			_add_mesh_cyl(d_node, "DoorHinge_%d" % htag, 0.024, 0.12, Vector3(face_dir * 0.125, hy, -0.54), _mat_cast_iron, Vector3.ZERO, 12)
			_add_mesh_cyl(d_node, "DoorHingePin_%d" % htag, 0.016, 0.145, Vector3(face_dir * 0.125, hy, -0.54), _mat_brass, Vector3.ZERO, 10)
			_add_mesh_box(d_node, "HingeStrap_%d" % htag, Vector3(0.022, 0.075, 0.30), Vector3(face_dir * 0.108, hy, -0.37), _mat_door_frame)
			for sbz: float in [-0.45, -0.35, -0.26]:
				_bolt_xf.append(Transform3D(rot_z90, Vector3(wx + face_dir * 0.126, hy, wz + sbz)))

		# 4. Recessed Wired-Glass Viewport with HOLLOW 4-Piece Bolted Steel Bezel + Security Grille + Warm Depth Backing
		_add_mesh_box(d_node, "DoorWindowBezelT", Vector3(0.044, 0.05, 0.36), Vector3(face_dir * 0.102, 1.795, 0.0), _mat_door_frame)
		_add_mesh_box(d_node, "DoorWindowBezelB", Vector3(0.044, 0.05, 0.36), Vector3(face_dir * 0.102, 1.405, 0.0), _mat_door_frame)
		_add_mesh_box(d_node, "DoorWindowBezelN", Vector3(0.044, 0.34, 0.05), Vector3(face_dir * 0.102, 1.60, -0.155), _mat_door_frame)
		_add_mesh_box(d_node, "DoorWindowBezelS", Vector3(0.044, 0.34, 0.05), Vector3(face_dir * 0.102, 1.60, 0.155), _mat_door_frame)
		_add_mesh_box(d_node, "DoorWindowBackGlow", Vector3(0.012, 0.34, 0.26), Vector3(face_dir * 0.088, 1.60, 0.0), _mat_interior_amber_glow)
		_add_mesh_box(d_node, "DoorWindowGlass", Vector3(0.014, 0.34, 0.26), Vector3(face_dir * 0.112, 1.60, 0.0), _mat_wire_glass)
		for gvz: float in [-0.065, 0.065]:
			_add_mesh_cyl(d_node, "SideGrilleV_%d" % int(gvz * 1000.0), 0.007, 0.35, Vector3(face_dir * 0.128, 1.60, gvz), _mat_dark_steel, Vector3.ZERO, 8)
		for ghy: float in [1.51, 1.69]:
			_add_mesh_cyl(d_node, "SideGrilleH_%d" % int(ghy * 100.0), 0.007, 0.27, Vector3(face_dir * 0.128, ghy, 0.0), _mat_dark_steel, Vector3(90.0, 0.0, 0.0), 8)
		for vbz: float in [-0.155, 0.155]:
			for vby: float in [1.405, 1.795]:
				_bolt_xf.append(Transform3D(rot_z90, Vector3(wx + face_dir * 0.130, vby, wz + vbz)))

		# 5. Industrial Cast-Brass Lever Handle + Deadbolt Cylinder + Wear Push-Plate
		_add_mesh_box(d_node, "DoorLockBack", Vector3(0.022, 0.28, 0.095), Vector3(face_dir * 0.106, 1.04, 0.42), _mat_door_frame)
		_add_mesh_box(d_node, "DoorLockEscutcheon", Vector3(0.016, 0.23, 0.068), Vector3(face_dir * 0.118, 1.04, 0.42), _mat_brass)
		_add_mesh_cyl(d_node, "DoorDeadbolt", 0.018, 0.028, Vector3(face_dir * 0.126, 1.11, 0.42), _mat_brass, Vector3(0.0, 0.0, 90.0), 12)
		_add_mesh_cyl(d_node, "DoorLeverNeck", 0.016, 0.055, Vector3(face_dir * 0.138, 1.00, 0.42), _mat_cast_iron, Vector3(0.0, 0.0, 90.0), 10)
		_add_mesh_box(d_node, "DoorHandle", Vector3(0.026, 0.026, 0.15), Vector3(face_dir * 0.162, 1.00, 0.36), _mat_brass)

		# 6. Detailed Overhead Hydraulic Door Closer (Cylinder + Articulated Scissor Linkage + Header Bracket)
		_add_mesh_box(d_node, "CloserPlate", Vector3(0.018, 0.08, 0.28), Vector3(face_dir * 0.108, 2.13, -0.24), _mat_door_frame)
		_add_mesh_cyl(d_node, "DoorCloserBody", 0.030, 0.24, Vector3(face_dir * 0.142, 2.13, -0.24), _mat_cast_iron, Vector3(90.0, 0.0, 0.0), 12)
		_add_mesh_box(d_node, "DoorCloserArmA", Vector3(0.018, 0.018, 0.25), Vector3(face_dir * 0.158, 2.20, -0.14), _mat_dark_steel, Vector3(12.0, 18.0 * side_sign, 0.0))
		_add_mesh_box(d_node, "DoorCloserArmB", Vector3(0.018, 0.018, 0.22), Vector3(face_dir * 0.172, 2.27, -0.02), _mat_dark_steel, Vector3(-10.0, -22.0 * side_sign, 0.0))

		# 7. Illuminated НББ Vapor-Tight Caged Door-Status Pilot Lamp above Header + Armored Conduit + Bakelite Rotary Switch
		var pilot_globe_mat: StandardMaterial3D = (
			_make_clearcoat_glass_mat(Color("#a81c18"), Color("#ff2a2a"), 1.22, 0.90)
			if pilot_red
			else _make_clearcoat_glass_mat(Color("#1e9c44"), Color("#24cc55"), 1.18, 0.90)
		)
		_spawn_bulkhead_cage_lamp(d_node, "DoorPilotCageLampGLB", Vector3(face_dir * 0.002, 2.58, 0.0), Vector3(0.0, rot_y, 0.0), Vector3(0.85, 0.85, 0.85), pilot_globe_mat)
		_add_mesh_cyl(d_node, "PilotConduitUp", 0.011, 0.96, Vector3(face_dir * 0.020, 3.18, 0.0), _mat_door_frame, Vector3.ZERO, 8)
		_add_mesh_box(d_node, "PilotConduitClamp", Vector3(0.032, 0.022, 0.048), Vector3(face_dir * 0.016, 3.10, 0.0), _mat_cast_iron)

		_add_mesh_box(d_node, "DoorSwitchBack", Vector3(0.018, 0.16, 0.11), Vector3(face_dir * 0.012, 1.30, 0.80), _mat_door_frame)
		_add_mesh_box(d_node, "DoorLightSwitchBox", Vector3(0.052, 0.12, 0.082), Vector3(face_dir * 0.042, 1.30, 0.80), _mat_bakelite)
		_add_mesh_cyl(d_node, "DoorSwitchKnob", 0.018, 0.028, Vector3(face_dir * 0.072, 1.30, 0.80), _mat_brass, Vector3(0.0, 0.0, 90.0), 10)
		_add_mesh_cyl(d_node, "DoorSwitchGland", 0.018, 0.028, Vector3(face_dir * 0.024, 1.372, 0.80), _mat_brass, Vector3.ZERO, 10)
		_add_mesh_cyl(d_node, "DoorLightSwitchConduit", 0.012, 1.58, Vector3(face_dir * 0.024, 2.18, 0.80), _mat_door_frame, Vector3.ZERO, 10)
		for scy: float in [1.75, 2.45]:
			_add_mesh_box(d_node, "DoorSwitchClamp_%d" % int(scy * 100.0), Vector3(0.032, 0.024, 0.052), Vector3(face_dir * 0.020, scy, 0.80), _mat_cast_iron)

		# 8. Flush Stamped Metal Door Plaque mounted cleanly onto upper door header/rail
		_add_plaque_with_text(doors_root, "SideDoorPlaque_%d" % idx, Vector3(wx + face_dir * 0.105, 1.96, wz), Vector3(0.0, rot_y, 0.0), 0.72, 0.18, title_t, sub_t, Color("#ff2a2a") if pilot_red else Color("#ffb000"), false)


func _build_vestibule_and_corridor_props() -> void:
	var props: Node3D = Node3D.new()
	props.name = "CorridorNightShiftProps"
	add_child(props)

	var rot_z90: Basis = Basis(Vector3.FORWARD, PI * 0.5)

	# =========================================================================
	# SECTION A: AIRLOCK VESTIBULE FOREGROUND DRESSING (Z = 26.2..30.2)
	# =========================================================================

	# 1. Framed Soviet Safety / Dosimetry Instruction Board ("РАДИАЦИОННАЯ БЕЗОПАСНОСТЬ") on Vestibule East Wall (Z = 27.25)
	var sboard: Node3D = Node3D.new()
	sboard.name = "RadiationSafetyBoard"
	sboard.position = Vector3(VEST_HALF_W - 0.04, 1.72, 27.25)
	props.add_child(sboard)
	_add_mesh_box(sboard, "BoardOuterFrame", Vector3(0.055, 0.92, 1.22), Vector3.ZERO, _mat_door_frame)
	_add_mesh_box(sboard, "BoardTopLip", Vector3(0.085, 0.045, 1.26), Vector3(-0.02, 0.46, 0.0), _mat_cast_iron)
	_add_mesh_box(sboard, "BoardBotLip", Vector3(0.085, 0.045, 1.26), Vector3(-0.02, -0.46, 0.0), _mat_cast_iron)
	var sb_mat: StandardMaterial3D = StandardMaterial3D.new()
	sb_mat.albedo_texture = _make_safety_board_texture()
	sb_mat.roughness = 0.72
	sb_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_procedural_mats.append(sb_mat)
	var sb_face: MeshInstance3D = MeshInstance3D.new()
	sb_face.name = "SafetyBoardChartQuad"
	var sb_qm: QuadMesh = QuadMesh.new()
	sb_qm.size = Vector2(1.12, 0.82)
	sb_face.mesh = sb_qm
	sb_face.material_override = sb_mat
	sb_face.position = Vector3(-0.032, 0.0, 0.0)
	sb_face.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	sboard.add_child(sb_face)
	_add_plaque_with_text(props, "SafetyBoardHeaderPlaque", Vector3(VEST_HALF_W - 0.002, 2.28, 27.25), Vector3(0.0, -90.0, 0.0), 1.16, 0.16, "РАДИАЦИОННАЯ БЕЗОПАСНОСТЬ", "ИНСТРУКЦИЯ №84-РЗБ", Color("#ffb000"), false)
	for sbz: float in [-0.56, 0.56]:
		for sby: float in [-0.41, 0.41]:
			_brass_bolt_xf.append(Transform3D(rot_z90, Vector3(VEST_HALF_W - 0.075, 1.72 + sby, 27.25 + sbz)))

	# 2. Museum-Grade 146-Part Blender CAD ДП-6 Wall Radiation Dosimeter Cabinet (Vestibule West Wall Z = 27.25, flush on dado!)
	var dp6_root: Node3D = Node3D.new()
	dp6_root.name = "WallRadiationMonitor_DP6"
	dp6_root.position = Vector3(-VEST_HALF_W + 0.032, 1.38, 27.25)
	props.add_child(dp6_root)

	var dp6_dial_mat: StandardMaterial3D = StandardMaterial3D.new()
	dp6_dial_mat.albedo_texture = _make_dp6_microammeter_texture()
	dp6_dial_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	dp6_dial_mat.roughness = 0.72
	dp6_dial_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	dp6_dial_mat.emission_enabled = true
	dp6_dial_mat.emission_texture = dp6_dial_mat.albedo_texture
	dp6_dial_mat.emission_energy_multiplier = 0.14
	_procedural_mats.append(dp6_dial_mat)

	var dp6_glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	dp6_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dp6_glass_mat.albedo_color = Color(0.74, 0.84, 0.80, 0.22)
	dp6_glass_mat.roughness = 0.08
	dp6_glass_mat.metallic = 0.08
	dp6_glass_mat.clearcoat_enabled = true
	dp6_glass_mat.clearcoat = 0.90
	dp6_glass_mat.clearcoat_roughness = 0.06
	dp6_glass_mat.cull_mode = BaseMaterial3D.CULL_BACK

	var dp6_jred: StandardMaterial3D = StandardMaterial3D.new()
	dp6_jred.albedo_color = Color("#a81c18")
	dp6_jred.roughness = 0.14
	dp6_jred.emission_enabled = true
	dp6_jred.emission = Color("#ff2a2a")
	dp6_jred.emission_energy_multiplier = 1.15

	var dp6_jamb: StandardMaterial3D = StandardMaterial3D.new()
	dp6_jamb.albedo_color = Color("#b87c14")
	dp6_jamb.roughness = 0.14
	dp6_jamb.emission_enabled = true
	dp6_jamb.emission = Color("#ffb000")
	dp6_jamb.emission_energy_multiplier = 1.10

	var dp6_jgrn: StandardMaterial3D = StandardMaterial3D.new()
	dp6_jgrn.albedo_color = Color("#1e9c44")
	dp6_jgrn.roughness = 0.14
	dp6_jgrn.emission_enabled = true
	dp6_jgrn.emission = Color("#24cc55")
	dp6_jgrn.emission_energy_multiplier = 1.15

	var dp6_scene: PackedScene = load(PATH_DP6_CABINET_GLB) as PackedScene
	if dp6_scene != null:
		var dp6_inst: Node3D = dp6_scene.instantiate() as Node3D
		dp6_inst.name = "SovietDP6CabinetGLB"
		dp6_inst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		dp6_root.add_child(dp6_inst)
		_apply_cad_material_slots(dp6_inst, {
			"enamel_cabinet": _mat_olive_door,
			"cast_iron": _mat_door_frame,
			"chrome_bezel": _mat_stainless,
			"brass": _mat_brass,
			"bakelite": _mat_bakelite,
			"armored_cable": _mat_dark_steel,
			"meter_dial": dp6_dial_mat,
			"glass_window": dp6_glass_mat,
			"jewel_red": dp6_jred,
			"jewel_amber": dp6_jamb,
			"jewel_green": dp6_jgrn,
		})

	# Clean elbowed top-gland conduit routed laterally NORTH (world Z = 26.920) with generous clearance past widened 0.54m ДП-6 • ДОЗИМЕТР plaque!
	# Active top brass gland in world coords: X = -2.612, Y = 1.635, Z = 27.138 (dp6_root local: x = +0.056, y = +0.255, z = -0.112)
	_add_mesh_cyl(dp6_root, "DP6ConduitStubUp", 0.013, 0.105, Vector3(0.056, 0.307, -0.112), _mat_door_frame, Vector3.ZERO, 10)
	_add_mesh_sphere(dp6_root, "DP6ElbowA", 0.019, Vector3(0.056, 0.358, -0.112), _mat_cast_iron, 10)
	_add_mesh_cyl(dp6_root, "DP6ConduitHoriz", 0.013, 0.226, Vector3(0.027, 0.358, -0.221), _mat_door_frame, Vector3(90.0, 14.9, 0.0), 10)
	_add_mesh_sphere(dp6_root, "DP6ElbowB", 0.019, Vector3(-0.002, 0.358, -0.330), _mat_cast_iron, 10)
	_add_mesh_cyl(dp6_root, "DP6ConduitRiser", 0.013, 2.22, Vector3(-0.002, 1.468, -0.330), _mat_door_frame, Vector3.ZERO, 10)
	_add_mesh_box(dp6_root, "DP6WallJBox", Vector3(0.072, 0.11, 0.11), Vector3(0.004, 1.02, -0.330), _mat_cast_iron)
	for dcy: float in [0.68, 1.46, 2.18]:
		_add_mesh_box(dp6_root, "DP6ConduitClamp_%d" % int(dcy * 100.0), Vector3(0.036, 0.024, 0.052), Vector3(-0.014, dcy, -0.330), _mat_cast_iron)
	_add_plaque_with_text(props, "DP64Plaque", Vector3(-VEST_HALF_W + 0.002, 1.94, 27.25), Vector3(0.0, 90.0, 0.0), 0.54, 0.12, "ДП-6  •  ДОЗИМЕТР", "ФОН В НОРМЕ", Color("#ffb000"), false)
	_add_box_proxy("DP6CabinetProxy", Vector3(0.24, 0.56, 0.52), Vector3(-VEST_HALF_W + 0.14, 1.38, 27.25))

	# 3. Museum-Grade 148-Part Blender CAD ТАШ-1319 Dispatcher Wall Telephone + Shelf + Open Shift Logbook (West Wall Z = 28.60!)
	var ph: Node3D = Node3D.new()
	ph.name = "VestibuleBakelitePhone"
	ph.position = Vector3(-VEST_HALF_W + 0.032, 1.44, 28.60)
	props.add_child(ph)

	var logbook_mat: StandardMaterial3D = StandardMaterial3D.new()
	logbook_mat.albedo_texture = _make_shift_logbook_texture()
	logbook_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	logbook_mat.roughness = 0.88
	logbook_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_procedural_mats.append(logbook_mat)

	var phone_scene: PackedScene = load(PATH_TASH_PHONE_GLB) as PackedScene
	if phone_scene != null:
		var phone_inst: Node3D = phone_scene.instantiate() as Node3D
		phone_inst.name = "SovietTash1319PhoneGLB"
		phone_inst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		ph.add_child(phone_inst)
		_apply_cad_material_slots(phone_inst, {
			"cast_iron": _mat_door_frame,
			"bakelite": _mat_bakelite,
			"brass": _mat_brass,
			"chrome": _mat_stainless,
			"rubber_cord": _mat_rubber,
			"enamel_cream": _mat_aid_cabinet,
			"enamel_mug": _mat_gost_blue,
			"wood_pencil": _mat_wood_bench,
			"paper_logbook": logbook_mat,
		})

	# Clean elbowed top-gland conduit routed laterally SOUTH (world Z = 28.885) strictly clear of bells & ДИСПЕТЧЕР plaque!
	# Top cable gland in ph local coords: x = +0.042, y = +0.202, z = 0.0
	_add_mesh_cyl(ph, "PhoneConduitStubUp", 0.013, 0.082, Vector3(0.042, 0.242, 0.0), _mat_door_frame, Vector3.ZERO, 10)
	_add_mesh_sphere(ph, "PhoneElbowA", 0.019, Vector3(0.042, 0.282, 0.0), _mat_cast_iron, 10)
	_add_mesh_cyl(ph, "PhoneConduitHoriz", 0.013, 0.288, Vector3(0.020, 0.282, 0.142), _mat_door_frame, Vector3(90.0, -9.0, 0.0), 10)
	_add_mesh_sphere(ph, "PhoneElbowB", 0.019, Vector3(-0.002, 0.282, 0.285), _mat_cast_iron, 10)
	_add_mesh_cyl(ph, "PhoneConduitRiser", 0.013, 2.24, Vector3(-0.002, 1.40, 0.285), _mat_door_frame, Vector3.ZERO, 10)
	_add_mesh_box(ph, "PhoneJunctionBox", Vector3(0.072, 0.11, 0.11), Vector3(0.004, 0.96, 0.285), _mat_cast_iron)
	for phcy: float in [0.62, 1.40, 2.12]:
		_add_mesh_box(ph, "PhoneConduitClamp_%d" % int(phcy * 100.0), Vector3(0.036, 0.024, 0.052), Vector3(-0.014, phcy, 0.285), _mat_cast_iron)
	_add_plaque_with_text(props, "PhonePlaque", Vector3(-VEST_HALF_W + 0.002, 1.94, 28.60), Vector3(0.0, 90.0, 0.0), 0.42, 0.11, "ДИСПЕТЧЕР", "ВНУТР. СВЯЗЬ  №04", Color("#ffb000"), false)
	_add_box_proxy("TashPhoneShelfProxy", Vector3(0.28, 0.72, 0.48), Vector3(-VEST_HALF_W + 0.16, 1.34, 28.60))

	# 4. Upgraded Manual Fire Alarm Pull Station ("ПОЖАР") w/ Ribbed Backing, Guard Bar & LATERALLY OFFSET Conduit (ZERO plaque clipping!)
	var fpull: Node3D = Node3D.new()
	fpull.name = "ManualFirePullBox"
	fpull.position = Vector3(VEST_HALF_W - 0.08, 1.44, 28.60)
	props.add_child(fpull)
	_add_mesh_box(fpull, "PullHazardPanel", Vector3(0.022, 0.56, 0.44), Vector3(0.068, 0.0, 0.0), _mat_door_frame)
	_add_mesh_box(fpull, "PullHazardTop", Vector3(0.028, 0.045, 0.44), Vector3(0.064, 0.26, 0.0), _mat_hazard_yellow)
	_add_mesh_box(fpull, "PullHazardBot", Vector3(0.028, 0.045, 0.44), Vector3(0.064, -0.26, 0.0), _mat_hazard_yellow)
	_add_mesh_box(fpull, "PullChassis", Vector3(0.11, 0.22, 0.18), Vector3.ZERO, _mat_alarm_red)
	_add_mesh_box(fpull, "PullRecessCavity", Vector3(0.03, 0.12, 0.11), Vector3(-0.048, 0.01, 0.0), _mat_bakelite)
	_add_mesh_cyl(fpull, "PullButtonCore", 0.025, 0.026, Vector3(-0.044, 0.01, 0.0), _mat_alarm_red, Vector3(0.0, 0.0, 90.0), 12)
	_add_mesh_box(fpull, "PullGlass", Vector3(0.010, 0.12, 0.11), Vector3(-0.062, 0.01, 0.0), _mat_wire_glass)
	_add_mesh_cyl(fpull, "BreakGlassHammer", 0.0065, 0.12, Vector3(-0.045, -0.02, 0.12), _mat_brass, Vector3.ZERO, 8)
	_add_mesh_sphere(fpull, "AlarmJewel", 0.018, Vector3(-0.058, 0.14, 0.0), _mat_beacon_red, 10)
	# Protective U-shaped steel guard bar around pull box
	_add_mesh_cyl(fpull, "GuardBarFront", 0.012, 0.34, Vector3(-0.11, -0.18, 0.0), _mat_door_frame, Vector3(90.0, 0.0, 0.0), 8)
	for gz: float in [-0.17, 0.17]:
		_add_mesh_cyl(fpull, "GuardBarLeg_%d" % int(gz * 100.0), 0.012, 0.18, Vector3(-0.02, -0.18, gz), _mat_door_frame, Vector3(0.0, 0.0, 90.0), 8)
	# Clean side-exit brass gland -> 90° elbow at local z = +0.27 (completely clear of 0.36m wide ПОЖАР plaque!)
	_add_mesh_cyl(fpull, "PullBrassGland", 0.020, 0.032, Vector3(0.025, 0.04, 0.102), _mat_brass, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_cyl(fpull, "PullHorizStub", 0.013, 0.16, Vector3(0.036, 0.04, 0.19), _mat_door_frame, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_sphere(fpull, "PullElbow", 0.019, Vector3(0.036, 0.04, 0.27), _mat_cast_iron, 10)
	_add_mesh_cyl(fpull, "PullConduitRiser", 0.013, 2.46, Vector3(0.036, 1.27, 0.27), _mat_door_frame, Vector3.ZERO, 10)
	_add_mesh_box(fpull, "PullJunctionBox", Vector3(0.075, 0.11, 0.11), Vector3(0.036, 0.72, 0.27), _mat_cast_iron)
	for pcy: float in [0.35, 1.18, 1.95]:
		_add_mesh_box(fpull, "PullClamp_%d" % int(pcy * 100.0), Vector3(0.036, 0.024, 0.052), Vector3(0.048, pcy, 0.27), _mat_cast_iron)
	_add_plaque_with_text(props, "FirePullPlaque", Vector3(VEST_HALF_W - 0.002, 1.84, 28.60), Vector3(0.0, -90.0, 0.0), 0.36, 0.10, "ПОЖАР", "ТРЕВОГА  •  КНОПКА", Color("#ff2a2a"), false)

	# 5. Museum-Grade 135-Part Blender CAD Stacked Wooden Crate + Lead Isotope Container (Vestibule East Corner X = +2.14, Z = 29.48)
	var vcrates: Node3D = Node3D.new()
	vcrates.name = "VestibuleEquipmentCrates"
	vcrates.position = Vector3(2.14, 0.0, 29.48)
	props.add_child(vcrates)
	var crates_scene: PackedScene = load(PATH_LEAD_CRATES_GLB) as PackedScene
	if crates_scene != null:
		var vc_inst: Node3D = crates_scene.instantiate() as Node3D
		vc_inst.name = "VestibuleLeadCratesGLB"
		vc_inst.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		vcrates.add_child(vc_inst)
		_apply_cad_material_slots(vc_inst, {
			"wood_crate": _mat_wood_bench,
			"dark_steel": _mat_door_frame,
			"enamel_grey": _mat_cabinet_grey,
			"hazard_yellow": _mat_hazard_yellow,
			"cast_iron": _mat_cast_iron,
			"brass": _mat_brass,
		})
	_add_box_proxy("VestibuleCratesProxy", Vector3(0.58, 0.88, 0.86), Vector3(2.14, 0.44, 29.48))

	# =========================================================================
	# SECTION B: MAIN CORRIDOR LIVED-IN NIGHT-SHIFT PROPS (Z = 30.25..50.25)
	# =========================================================================

	# 6. Wall-Mounted Red Fire Hydrant Cabinet ("ПК-4") at East Wall (Z = 31.8) + Protective Guard Rail & Pressure Gauge
	var fhc: Node3D = Node3D.new()
	fhc.name = "FireHydrantCabinet_PK4"
	fhc.position = Vector3(CORR_HALF_W - 0.12, 1.42, 31.80)
	props.add_child(fhc)
	_add_mesh_box(fhc, "CabinetBackplate", Vector3(0.03, 0.78, 0.64), Vector3(0.10, 0.0, 0.0), _mat_door_frame)
	_add_mesh_box(fhc, "CabinetWallTop", Vector3(0.22, 0.04, 0.64), Vector3(0.0, 0.37, 0.0), _mat_alarm_red)
	_add_mesh_box(fhc, "CabinetWallBot", Vector3(0.22, 0.04, 0.64), Vector3(0.0, -0.37, 0.0), _mat_alarm_red)
	_add_mesh_box(fhc, "CabinetWallN", Vector3(0.22, 0.74, 0.04), Vector3(0.0, 0.0, -0.30), _mat_alarm_red)
	_add_mesh_box(fhc, "CabinetWallS", Vector3(0.22, 0.74, 0.04), Vector3(0.0, 0.0, 0.30), _mat_alarm_red)
	_add_mesh_box(fhc, "DoorRimTop", Vector3(0.03, 0.15, 0.58), Vector3(-0.12, 0.30, 0.0), _mat_alarm_red)
	_add_mesh_box(fhc, "DoorRimBot", Vector3(0.03, 0.19, 0.58), Vector3(-0.12, -0.28, 0.0), _mat_alarm_red)
	_add_mesh_box(fhc, "DoorRimN", Vector3(0.03, 0.42, 0.14), Vector3(-0.12, 0.02, -0.22), _mat_alarm_red)
	_add_mesh_box(fhc, "DoorRimS", Vector3(0.03, 0.42, 0.14), Vector3(-0.12, 0.02, 0.22), _mat_alarm_red)
	_add_mesh_box(fhc, "CabinetGlass", Vector3(0.010, 0.36, 0.28), Vector3(-0.115, 0.03, 0.0), _mat_wire_glass)
	var fhc_hose_tm: TorusMesh = TorusMesh.new()
	fhc_hose_tm.inner_radius = 0.072
	fhc_hose_tm.outer_radius = 0.098
	fhc_hose_tm.rings = 20
	fhc_hose_tm.ring_segments = 10
	var fhc_hose_mi: MeshInstance3D = MeshInstance3D.new()
	fhc_hose_mi.name = "InteriorHoseCoil"
	fhc_hose_mi.mesh = fhc_hose_tm
	fhc_hose_mi.material_override = _mat_canvas_hose
	fhc_hose_mi.position = Vector3(0.01, -0.02, -0.06)
	fhc_hose_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	fhc.add_child(fhc_hose_mi)
	_add_mesh_cyl(fhc, "InteriorValveBody", 0.026, 0.12, Vector3(0.01, 0.11, 0.12), _mat_brass, Vector3.ZERO, 12)
	var fhc_wheel: TorusMesh = TorusMesh.new()
	fhc_wheel.inner_radius = 0.042
	fhc_wheel.outer_radius = 0.056
	fhc_wheel.rings = 16
	fhc_wheel.ring_segments = 8
	var fhc_wmi: MeshInstance3D = MeshInstance3D.new()
	fhc_wmi.name = "InteriorValveWheel"
	fhc_wmi.mesh = fhc_wheel
	fhc_wmi.material_override = _mat_alarm_red
	fhc_wmi.position = Vector3(-0.04, 0.13, 0.12)
	fhc_wmi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	fhc.add_child(fhc_wmi)
	for hz: float in [-0.22, 0.22]:
		_add_mesh_cyl(fhc, "CabinetHinge_%d" % int(hz * 100.0), 0.012, 0.06, Vector3(-0.135, hz, -0.29), _mat_cast_iron, Vector3.ZERO, 8)
	_add_mesh_cyl(fhc, "LatchKnob", 0.018, 0.035, Vector3(-0.145, 0.0, 0.24), _mat_brass, Vector3(0.0, 0.0, 90.0), 10)
	# Steel floor bumper rail guarding hydrant cabinet
	_add_mesh_cyl(props, "PK4_GuardBar", 0.020, 0.86, Vector3(CORR_HALF_W - 0.28, 0.42, 31.80), _mat_hazard_yellow, Vector3(90.0, 0.0, 0.0), 10)
	for gbz: float in [31.38, 32.22]:
		_add_mesh_cyl(props, "PK4_GuardPost_%d" % int(gbz * 100.0), 0.020, 0.44, Vector3(CORR_HALF_W - 0.28, 0.22, gbz), _mat_door_frame, Vector3.ZERO, 10)
	_add_mesh_cyl(props, "PK4_StandpipeRiser", 0.038, CORR_HEIGHT, Vector3(CORR_HALF_W - 0.06, CORR_HEIGHT * 0.5, 32.30), _mat_alarm_red, Vector3.ZERO, 14)
	_add_plaque_with_text(props, "PK4_Plaque", Vector3(CORR_HALF_W - 0.258, 1.15, 31.80), Vector3(0.0, -90.0, 0.0), 0.36, 0.12, "ПК-4", "ПОЖАРНЫЙ КРАН", Color("#efe5cc"), false)
	_add_box_proxy("FireHydrantProxy", Vector3(0.32, 1.85, 0.88), Vector3(CORR_HALF_W - 0.16, 0.925, 31.80))

	# Shared clearcoat glass & restrained Fresnel jewels for CAD cabinets (ЩР-84, ЩО-4, АПТЕЧКА)
	var cad_glass_mat: StandardMaterial3D = _make_clearcoat_glass_mat(Color(0.74, 0.84, 0.80, 0.24))
	var cad_jgrn: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#1e9c44"), Color("#24cc55"), 1.15, 1.0)
	var cad_jamb: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#b87c14"), Color("#ffb000"), 1.10, 1.0)
	var breaker_scene: PackedScene = load(PATH_BREAKER_SHO4_GLB) as PackedScene

	# 7. Museum-Grade 131-Part Blender CAD Electrical Distribution Cabinet ("ЩР-84") at West Wall (Z = 32.10, flush on dado!)
	var elec: Node3D = Node3D.new()
	elec.name = "ElectricalDistCabinet_ShR84"
	elec.position = Vector3(-CORR_HALF_W + 0.032, 1.46, 32.10)
	props.add_child(elec)
	var elec_dial_mat: StandardMaterial3D = StandardMaterial3D.new()
	elec_dial_mat.albedo_texture = _make_dosimeter_dial_texture(0.46)
	elec_dial_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	elec_dial_mat.roughness = 0.68
	elec_dial_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	elec_dial_mat.emission_enabled = true
	elec_dial_mat.emission_texture = elec_dial_mat.albedo_texture
	elec_dial_mat.emission_energy_multiplier = 0.18
	_procedural_mats.append(elec_dial_mat)
	if breaker_scene != null:
		var elec_inst: Node3D = breaker_scene.instantiate() as Node3D
		elec_inst.name = "SovietBreakerShR84GLB"
		elec_inst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		elec_inst.scale = Vector3(1.16, 1.18, 1.05)
		elec.add_child(elec_inst)
		_apply_cad_material_slots(elec_inst, {
			"enamel_cabinet": _mat_cabinet_grey,
			"cast_iron": _mat_door_frame,
			"chrome_bezel": _mat_stainless,
			"brass": _mat_brass,
			"bakelite": _mat_bakelite,
			"hazard_yellow": _mat_hazard_yellow,
			"meter_dial": elec_dial_mat,
			"glass_window": cad_glass_mat,
			"jewel_green": cad_jgrn,
			"jewel_amber": cad_jamb,
		})
	# Twin elbowed top-gland risers from exact scaled glands (+0.100, +0.511, ±0.232) back to wall at z = ±0.265 (strictly clear of ЩР-84 plaque!)
	for ez_s: float in [-1.0, 1.0]:
		var etag: String = "N" if ez_s < 0.0 else "S"
		var gz_in: float = ez_s * 0.232
		var gz_out: float = ez_s * 0.265
		_add_mesh_cyl(elec, "ElecStubUp_%s" % etag, 0.013, 0.062, Vector3(0.100, 0.540, gz_in), _mat_door_frame, Vector3.ZERO, 10)
		_add_mesh_sphere(elec, "ElecElbowA_%s" % etag, 0.019, Vector3(0.100, 0.570, gz_in), _mat_cast_iron, 10)
		var h_vec: Vector3 = Vector3(-0.112, 0.0, gz_out - gz_in)
		var h_len: float = h_vec.length()
		var h_yaw: float = rad_to_deg(atan2(h_vec.x, h_vec.z))
		_add_mesh_cyl(elec, "ElecHoriz_%s" % etag, 0.013, h_len, Vector3(0.100 + h_vec.x * 0.5, 0.570, (gz_in + gz_out) * 0.5), _mat_door_frame, Vector3(90.0, h_yaw, 0.0), 10)
		_add_mesh_sphere(elec, "ElecElbowB_%s" % etag, 0.019, Vector3(-0.012, 0.570, gz_out), _mat_cast_iron, 10)
		_add_mesh_cyl(elec, "ElecConduit_%s" % etag, 0.013, 1.62, Vector3(-0.012, 1.38, gz_out), _mat_door_frame, Vector3.ZERO, 10)
		for ecy: float in [0.92, 1.56]:
			_add_mesh_box(elec, "ElecClamp_%s_%d" % [etag, int(ecy * 100.0)], Vector3(0.036, 0.024, 0.052), Vector3(-0.018, ecy, gz_out), _mat_cast_iron)
	_add_plaque_with_text(props, "ElecCabPlaque", Vector3(-CORR_HALF_W + 0.002, 2.12, 32.10), Vector3(0.0, 90.0, 0.0), 0.42, 0.13, "ЩР-84  •  380 В", "НЕ ВЛЕЗАЙ  •  УБЬЁТ", Color("#ffb000"), false)
	_add_box_proxy("ElectricalCabinetProxy", Vector3(0.34, 1.04, 0.74), Vector3(-CORR_HALF_W + 0.18, 1.46, 32.10))

	# 8. Museum-Grade 135-Part Blender CAD САНПРОПУСКНИК Changing Bench w/ 4 Sculpted Rubber Overboots (East Wall Z = 36.15)
	# Rotated 180° so all 4 overboots face -X (into corridor walkway), flush at Y = 0.0, inner edge X = +1.588m (100% clear of |X| <= 1.25m!)
	var bench: Node3D = Node3D.new()
	bench.name = "SanpropusknikChangingBench"
	bench.position = Vector3(1.78, 0.0, 36.15)
	props.add_child(bench)
	var bench_scene: PackedScene = load(PATH_DECON_BENCH_GLB) as PackedScene
	if bench_scene != null:
		var bench_inst: Node3D = bench_scene.instantiate() as Node3D
		bench_inst.name = "SovietDeconBenchGLB"
		bench_inst.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		bench.add_child(bench_inst)
		_apply_cad_material_slots(bench_inst, {
			"dark_steel": _mat_door_frame,
			"wood_pine": _mat_wood_bench,
			"galvanized_steel": _mat_galvanized,
			"rubber_boot": _mat_rubber,
			"cast_iron": _mat_cast_iron,
		})
	_add_box_proxy("SanpropusknikBenchProxy", Vector3(0.40, 0.48, 1.34), Vector3(1.78, 0.24, 36.15))

	# Museum-Grade 81-Part Blender CAD Galvanized Decon Bucket, T-Bar Mop (ШВАБРА), Wet Rag, Decon Tin & Scrub Brush (East Wall Z = 37.34)
	var bucket: Node3D = Node3D.new()
	bucket.name = "DecontaminationBucketAndMop"
	bucket.position = Vector3(1.72, 0.001, 37.34)
	props.add_child(bucket)
	var bucket_water_mat: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#1f2c22"), Color.BLACK, 0.0, 0.88)
	var bucket_scene: PackedScene = load(PATH_DECON_BUCKET_GLB) as PackedScene
	if bucket_scene != null:
		var bucket_inst: Node3D = bucket_scene.instantiate() as Node3D
		bucket_inst.name = "SovietDeconBucketMopGLB"
		bucket.add_child(bucket_inst)
		_apply_cad_material_slots(bucket_inst, {
			"galvanized_steel": _mat_galvanized,
			"wood_aged": _mat_wood_bench,
			"canvas_wet": _mat_canvas_hose,
			"water_murky": bucket_water_mat,
			"cast_iron": _mat_cast_iron,
			"enamel_tin": _mat_dado_green,
		})
	_add_box_proxy("DeconBucketMopProxy", Vector3(0.46, 0.40, 0.50), Vector3(1.74, 0.20, 37.34))
	# Ribbed Rubber Decon Mat flush in front of САНПРОПУСКНИК West door (Z = 36.0)
	_add_mesh_box(props, "SanpropusknikRubberMat", Vector3(0.68, 0.014, 1.18), Vector3(-1.66, 0.007, 36.00), _mat_rubber)

	# 9. Relocated Museum-Grade 91-Part Blender CAD First-Aid Cabinet ("АПТЕЧКА") at Clear West Wall Bay Center (Z = 40.60, Y = 1.26)
	# Strictly clear of pilasters (Z = 38.0 & 42.0), strictly above rub-rail (Y_bot = 1.044 > 0.968), strictly below dado cap (Y_top = 1.476 < 1.6125)!
	var fa: Node3D = Node3D.new()
	fa.name = "FirstAidWallBox"
	fa.position = Vector3(-CORR_HALF_W + 0.032, 1.26, 40.60)
	props.add_child(fa)
	var fa_scene: PackedScene = load(PATH_FIRST_AID_GLB) as PackedScene
	if fa_scene != null:
		var fa_inst: Node3D = fa_scene.instantiate() as Node3D
		fa_inst.name = "SovietFirstAidAptechkaGLB"
		fa_inst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		fa.add_child(fa_inst)
		_apply_cad_material_slots(fa_inst, {
			"enamel_cream": _mat_aid_cabinet,
			"alarm_red": _mat_alarm_red,
			"chrome": _mat_stainless,
			"cast_iron": _mat_door_frame,
			"glass_window": cad_glass_mat,
			"interior_dark": _mat_bakelite,
		})
	_add_plaque_with_text(props, "FirstAidPlaque", Vector3(-CORR_HALF_W + 0.002, 1.88, 40.60), Vector3(0.0, 90.0, 0.0), 0.42, 0.11, "АПТЕЧКА", "ПЕРВАЯ ПОМОЩЬ", Color("#e6dec3"), false)
	_add_box_proxy("FirstAidCabinetProxy", Vector3(0.22, 0.46, 0.44), Vector3(-CORR_HALF_W + 0.14, 1.26, 40.60))

	# 10. Museum-Grade 131-Part Blender CAD Secondary Breaker Panel Cabinet ("ЩО-4") on East Wall (Z = 43.20, flush on dado!)
	var bp: Node3D = Node3D.new()
	bp.name = "SecondaryBreakerPanel"
	bp.position = Vector3(CORR_HALF_W - 0.032, 1.44, 43.20)
	props.add_child(bp)
	var sho4_dial_mat: StandardMaterial3D = StandardMaterial3D.new()
	sho4_dial_mat.albedo_texture = _make_dosimeter_dial_texture(0.62)
	sho4_dial_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sho4_dial_mat.roughness = 0.68
	sho4_dial_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	sho4_dial_mat.emission_enabled = true
	sho4_dial_mat.emission_texture = sho4_dial_mat.albedo_texture
	sho4_dial_mat.emission_energy_multiplier = 0.18
	_procedural_mats.append(sho4_dial_mat)
	if breaker_scene != null:
		var bp_inst: Node3D = breaker_scene.instantiate() as Node3D
		bp_inst.name = "SovietBreakerShO4GLB"
		bp_inst.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		bp.add_child(bp_inst)
		_apply_cad_material_slots(bp_inst, {
			"enamel_cabinet": _mat_olive_door,
			"cast_iron": _mat_door_frame,
			"chrome_bezel": _mat_stainless,
			"brass": _mat_brass,
			"bakelite": _mat_bakelite,
			"hazard_yellow": _mat_hazard_yellow,
			"meter_dial": sho4_dial_mat,
			"glass_window": cad_glass_mat,
			"jewel_green": cad_jgrn,
			"jewel_amber": cad_jamb,
		})
	# Twin elbowed top-gland risers from exact glands (-0.095, +0.433, ±0.20) back to wall at z = ±0.255 (strictly clear of 0.42m ЩО-4 plaque!)
	for bzs: float in [-1.0, 1.0]:
		var btag: String = "N" if bzs < 0.0 else "S"
		var bgz_in: float = bzs * 0.20
		var bgz_out: float = bzs * 0.255
		_add_mesh_cyl(bp, "BPStubUp_%s" % btag, 0.012, 0.056, Vector3(-0.095, 0.460, bgz_in), _mat_door_frame, Vector3.ZERO, 10)
		_add_mesh_sphere(bp, "BPElbowA_%s" % btag, 0.018, Vector3(-0.095, 0.488, bgz_in), _mat_cast_iron, 10)
		var bh_vec: Vector3 = Vector3(0.107, 0.0, bgz_out - bgz_in)
		var bh_len: float = bh_vec.length()
		var bh_yaw: float = rad_to_deg(atan2(bh_vec.x, bh_vec.z))
		_add_mesh_cyl(bp, "BPHoriz_%s" % btag, 0.012, bh_len, Vector3(-0.095 + bh_vec.x * 0.5, 0.488, (bgz_in + bgz_out) * 0.5), _mat_door_frame, Vector3(90.0, bh_yaw, 0.0), 10)
		_add_mesh_sphere(bp, "BPElbowB_%s" % btag, 0.018, Vector3(0.012, 0.488, bgz_out), _mat_cast_iron, 10)
		_add_mesh_cyl(bp, "BPConduit_%s" % btag, 0.012, 1.72, Vector3(0.012, 1.35, bgz_out), _mat_door_frame, Vector3.ZERO, 10)
		for bcy: float in [0.90, 1.56]:
			_add_mesh_box(bp, "BPClamp_%s_%d" % [btag, int(bcy * 100.0)], Vector3(0.036, 0.024, 0.052), Vector3(0.018, bcy, bgz_out), _mat_cast_iron)
	_add_plaque_with_text(props, "BPPlaque", Vector3(CORR_HALF_W - 0.002, 2.04, 43.20), Vector3(0.0, -90.0, 0.0), 0.42, 0.11, "ЩО-4  •  ОСВЕЩЕНИЕ", "220 В", Color("#ffb000"), false)
	_add_box_proxy("SecondaryBreakerProxy", Vector3(0.32, 0.88, 0.66), Vector3(CORR_HALF_W - 0.16, 1.44, 43.20))

	# 11. Museum-Grade 135-Part Blender CAD Stacked Wooden Crate + Lead Isotope Container (West Wall Z = 47.65, X = -1.74 -> inner edge -1.457m!)
	var crates: Node3D = Node3D.new()
	crates.name = "LeadSampleCratesWest"
	crates.position = Vector3(-1.74, 0.0, 47.65)
	props.add_child(crates)
	if crates_scene != null:
		var wc_inst: Node3D = crates_scene.instantiate() as Node3D
		wc_inst.name = "WestLeadSampleCratesGLB"
		wc_inst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		crates.add_child(wc_inst)
		_apply_cad_material_slots(wc_inst, {
			"wood_crate": _mat_wood_bench,
			"dark_steel": _mat_door_frame,
			"enamel_grey": _mat_cabinet_grey,
			"hazard_yellow": _mat_hazard_yellow,
			"cast_iron": _mat_cast_iron,
			"brass": _mat_brass,
		})
	_add_box_proxy("LeadCratesWestProxy", Vector3(0.58, 0.88, 0.86), Vector3(-1.74, 0.44, 47.65))

	# 12. Swept-Frame Steel Hand-Truck with Spoked Cast-Iron Gate Valve & Hubbed Wheels (East Wall X = +1.62, Z = 46.20)
	var ht: Node3D = Node3D.new()
	ht.name = "HandTruckWithSpareValve"
	ht.position = Vector3(1.62, 0.0, 46.20)
	ht.rotation_degrees = Vector3(0.0, -82.0, 0.0)
	props.add_child(ht)
	_add_mesh_cyl(ht, "Axle", 0.016, 0.62, Vector3(0.0, 0.12, 0.18), _mat_door_frame, Vector3(0.0, 0.0, 90.0), 12)
	for wx_off: float in [-0.28, 0.28]:
		_add_mesh_cyl(ht, "WheelTire_%d" % int(wx_off * 100.0), 0.115, 0.06, Vector3(wx_off, 0.115, 0.18), _mat_rubber, Vector3(0.0, 0.0, 90.0), 18)
		_add_mesh_cyl(ht, "WheelRim_%d" % int(wx_off * 100.0), 0.082, 0.064, Vector3(wx_off, 0.115, 0.18), _mat_cast_iron, Vector3(0.0, 0.0, 90.0), 16)
		_add_mesh_cyl(ht, "WheelHub_%d" % int(wx_off * 100.0), 0.034, 0.074, Vector3(wx_off, 0.115, 0.18), _mat_alarm_red, Vector3(0.0, 0.0, 90.0), 12)
		var ht_rail_pts: Array[Vector3] = [
			Vector3(wx_off * 0.72, 0.05, 0.02),
			Vector3(wx_off * 0.72, 0.56, 0.12),
			Vector3(wx_off * 0.72, 1.06, 0.24),
			Vector3(wx_off * 0.72, 1.18, 0.34),
		]
		var rail_mi: MeshInstance3D = MeshInstance3D.new()
		rail_mi.name = "SweptFrameRail_%d" % int(wx_off * 100.0)
		rail_mi.mesh = _build_swept_tube_mesh(ht_rail_pts, 0.015, 10, false)
		rail_mi.material_override = _mat_door_frame
		ht.add_child(rail_mi)
		_add_mesh_cyl(ht, "GripRubber_%d" % int(wx_off * 100.0), 0.022, 0.15, Vector3(wx_off * 0.72, 1.16, 0.32), _mat_rubber, Vector3(-52.0, 0.0, 0.0), 10)
	_add_mesh_cyl(ht, "TopCrossBar", 0.015, 0.44, Vector3(0.0, 1.04, 0.23), _mat_hazard_yellow, Vector3(0.0, 0.0, 90.0), 10)
	_add_mesh_cyl(ht, "MidCrossBar", 0.014, 0.44, Vector3(0.0, 0.56, 0.12), _mat_door_frame, Vector3(0.0, 0.0, 90.0), 10)
	_add_mesh_box(ht, "ToePlate", Vector3(0.46, 0.022, 0.34), Vector3(0.0, 0.04, -0.04), _mat_cast_iron)
	_add_mesh_cyl(ht, "SpareValveBody", 0.135, 0.26, Vector3(0.0, 0.22, -0.04), _mat_cast_iron, Vector3(90.0, 0.0, 0.0), 18)
	_add_mesh_cyl(ht, "SpareValveFlangeF", 0.195, 0.04, Vector3(0.0, 0.22, 0.08), _mat_cast_iron, Vector3(90.0, 0.0, 0.0), 18)
	_add_mesh_cyl(ht, "SpareValveFlangeB", 0.195, 0.04, Vector3(0.0, 0.22, -0.16), _mat_cast_iron, Vector3(90.0, 0.0, 0.0), 18)
	for fbi: int in range(8):
		var fa_a: float = TAU * float(fbi) / 8.0
		_add_mesh_cyl(ht, "ValveFlangeBolt_%d" % fbi, 0.012, 0.06, Vector3(cos(fa_a) * 0.165, 0.22 + sin(fa_a) * 0.165, 0.08), _mat_brass, Vector3(90.0, 0.0, 0.0), 6)
	_add_mesh_cyl(ht, "SpareValveBonnet", 0.075, 0.22, Vector3(0.0, 0.39, -0.04), _mat_olive_door, Vector3.ZERO, 14)
	_add_mesh_cyl(ht, "SpareValveBrassStem", 0.018, 0.18, Vector3(0.0, 0.56, -0.04), _mat_brass, Vector3.ZERO, 12)
	var v_rim: TorusMesh = TorusMesh.new()
	v_rim.inner_radius = 0.145
	v_rim.outer_radius = 0.175
	v_rim.rings = 22
	v_rim.ring_segments = 10
	var v_wheel_mi: MeshInstance3D = MeshInstance3D.new()
	v_wheel_mi.name = "SpareValveSpokedRim"
	v_wheel_mi.mesh = v_rim
	v_wheel_mi.material_override = _mat_alarm_red
	v_wheel_mi.position = Vector3(0.0, 0.56, -0.04)
	ht.add_child(v_wheel_mi)
	for sp_i: int in range(5):
		var sa: float = TAU * float(sp_i) / 5.0
		_add_mesh_box(ht, "ValveSpoke_%d" % sp_i, Vector3(0.15, 0.018, 0.018), Vector3(cos(sa) * 0.075, 0.56, -0.04 + sin(sa) * 0.075), _mat_alarm_red, Vector3(0.0, -rad_to_deg(sa), 0.0))
	_add_box_proxy("HandTruckValveProxy", Vector3(0.62, 1.25, 0.66), Vector3(1.62, 0.625, 46.20))

	# 13. Direction Plaque on North Vestibule Jamb above DRUCKSCHOTT-84 Approach
	_add_plaque_with_text(props, "BulkheadApproachBanner", Vector3(0.0, 3.24, 26.35), Vector3.ZERO, 1.95, 0.24, "SECTOR 84  •  TURBINE HALL", "МАШИННЫЙ ЗАЛ  •  ГЕРМОДВЕРЬ-84", Color("#ffb000"), true)


func _build_corridor_lighting_fixtures() -> void:
	var lights_root: Node3D = Node3D.new()
	lights_root.name = "CorridorChiaroscuroLights"
	add_child(lights_root)

	# 5 Caged Ceiling ЛСП-2х40 Fixtures — Unified Dim Warm Tungsten Chiaroscuro (#eda962 across ALL 5, including blinking fixture!):
	# Note: rotation_degrees.x = -90.0 + pitch_off -> NEGATIVE pitch_off tilts beam SOUTH (+Z), POSITIVE tilts beam NORTH (-Z)!
	# [z, color_hex, energy, is_shadow_caster, is_flickering, pitch_offset_deg, spot_angle, bounce_e]
	const WARM_CEILING_HEX: String = "#eda962"
	var louver_gobo: Texture2D = Sector84Volumetrics.load_louver_fluorescent_gobo()
	var specs: Array[Array] = [
		[48.35, WARM_CEILING_HEX, 14.5, false, false, -20.0, 62.0, 0.44],  # Dim warm pool grazing South Security Door in moody shadow
		[43.40, WARM_CEILING_HEX, 13.5, false, false,   0.0, 62.0, 0.42],  # Moody mid-south dim warm pool
		[38.60, WARM_CEILING_HEX, 15.0, false, true,    0.0, 62.0, 0.45],  # 50Hz failing-ballast blinking fixture — IDENTICAL dim warm color!
		[34.60, WARM_CEILING_HEX, 19.0, true,  false, -10.0, 64.0, 0.48],  # HERO shadow-casting dim warm pool framing РЗБ-04
		[28.40, WARM_CEILING_HEX, 15.5, false, false,  12.0, 64.0, 0.46],  # Moody Vestibule dim warm pool grazing DRUCKSCHOTT-84
	]

	for i: int in range(specs.size()):
		var fz: float = float(specs[i][0])
		var col_hex: String = str(specs[i][1])
		var base_e: float = float(specs[i][2]) * 1.15
		var cast_shad: bool = bool(specs[i][3])
		var flickers: bool = bool(specs[i][4])
		var pitch_off: float = float(specs[i][5])
		var s_ang: float = float(specs[i][6])
		var b_eng: float = float(specs[i][7])
		var ceil_y: float = VEST_HEIGHT if fz < Z_VEST_END else CORR_HEIGHT

		var unit: Node3D = Node3D.new()
		unit.name = "CorridorCeilingLSP_%d" % i
		unit.position = Vector3(0.0, ceil_y - 0.16, fz)
		lights_root.add_child(unit)

		# Suspension conduit stems + ceiling junction box + angled industrial reflector hood + cast-iron end caps
		_add_mesh_box(unit, "CeilingJBox", Vector3(0.14, 0.06, 0.18), Vector3(0.0, 0.14, 0.0), _mat_cast_iron)
		for sz_r: float in [-0.46, 0.46]:
			_add_mesh_cyl(unit, "DropRod_%d" % int(sz_r * 100.0), 0.009, 0.16, Vector3(0.0, 0.09, sz_r), _mat_door_frame, Vector3.ZERO, 8)
		_add_mesh_box(unit, "ReflectorTop", Vector3(0.28, 0.05, 1.36), Vector3(0.0, 0.01, 0.0), _mat_olive_door)
		for sx_w: float in [-1.0, 1.0]:
			_add_mesh_box(unit, "ReflectorWing_%d" % int(sx_w), Vector3(0.11, 0.018, 1.34), Vector3(sx_w * 0.16, -0.025, 0.0), _mat_olive_door, Vector3(0.0, 0.0, -sx_w * 28.0))
		for ez: float in [-0.68, 0.68]:
			_add_mesh_box(unit, "EndCap_%d" % int(ez * 100.0), Vector3(0.32, 0.11, 0.05), Vector3(0.0, -0.02, ez), _mat_cast_iron)
		# Wire protective cage ribs under the fluorescent tubes
		for cg_z: float in [-0.45, -0.15, 0.15, 0.45]:
			_add_mesh_box(unit, "CageRib_%d" % int(cg_z * 100.0), Vector3(0.26, 0.010, 0.012), Vector3(0.0, -0.088, cg_z), _mat_door_frame)
		for cg_x: float in [-0.11, 0.11]:
			_add_mesh_box(unit, "CageRail_%d" % int(cg_x * 100.0), Vector3(0.010, 0.010, 1.30), Vector3(cg_x, -0.088, 0.0), _mat_door_frame)

		var tube_mat: StandardMaterial3D = StandardMaterial3D.new()
		tube_mat.albedo_color = Color("#f4c994")
		tube_mat.roughness = 0.28
		tube_mat.emission_enabled = true
		tube_mat.emission = Color(col_hex)
		tube_mat.emission_energy_multiplier = 1.55
		for tx: float in [-0.055, 0.055]:
			var t_mi: MeshInstance3D = _add_mesh_cyl(unit, "Tube_%d" % int(tx * 1000.0), 0.019, 1.24, Vector3(tx, -0.042, 0.0), tube_mat, Vector3(90.0, 0.0, 0.0), 10)
			t_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		var spot: SpotLight3D = SpotLight3D.new()
		spot.name = "CorridorSpot_%d" % i
		spot.position = Vector3(0.0, -0.10, 0.0)
		spot.rotation_degrees = Vector3(-90.0 + pitch_off, 0.0, 0.0)
		spot.light_color = Color(col_hex)
		spot.light_energy = base_e
		spot.spot_range = 10.5 if cast_shad else 8.8
		spot.spot_angle = s_ang
		spot.spot_attenuation = 1.68
		spot.light_specular = 1.35
		spot.light_volumetric_fog_energy = 1.15 if flickers else (1.35 if cast_shad else 1.05)
		if louver_gobo != null:
			spot.light_projector = louver_gobo
		spot.shadow_enabled = cast_shad
		if cast_shad:
			spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
			spot.light_size = 0.22
			spot.shadow_blur = 1.35
		spot.shadow_bias = 0.05
		_apply_light_distance_fade(spot, 28.0, 8.0, 24.0 if cast_shad else -1.0)
		unit.add_child(spot)

		# Localized 3D-noise corridor dust pocket strictly around the flickering bulb in Approach Hallway!
		if flickers:
			var dust_fog: FogVolume = FogVolume.new()
			dust_fog.name = "FlickeringBulbDustPocket"
			dust_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
			dust_fog.size = Vector3(3.80, 3.00, 5.40)
			dust_fog.position = Vector3(0.0, 2.05, fz)
			var dust_fog_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
				Color("#c8a87e"),
				0.028,
				Vector3(0.20, 0.18, 0.20),
				Vector3(0.40, 0.36, 0.40),
				Vector3(0.022, 0.048, -0.018),
				Vector3(-0.030, 0.072, 0.026),
				Vector3(0.32, 0.26, 0.34),
				0.18,
				0.58,
				1.15,
				0.72,
				0.18,
				1.75
			)
			dust_fog.material = dust_fog_mat
			lights_root.add_child(dust_fog)
			_owned_fog_mats.append(dust_fog_mat)

		# Tight low-energy upper-pipe fill preserving deep shadow pockets between bays (zero fog bloat!)
		var bounce: OmniLight3D = OmniLight3D.new()
		bounce.name = "CorridorPipeFill_%d" % i
		bounce.position = Vector3(0.0, -0.42, 0.0)
		bounce.light_color = Color(col_hex)
		bounce.light_energy = b_eng
		bounce.omni_range = 5.8
		bounce.omni_attenuation = 1.75
		bounce.shadow_enabled = false
		bounce.light_volumetric_fog_energy = 0.0
		_apply_light_distance_fade(bounce, 26.0, 8.0)
		unit.add_child(bounce)

		_facility_lights.append({"light": spot, "base": base_e, "mat": tube_mat, "base_em": 1.55})
		_facility_lights.append({"light": bounce, "base": b_eng})
		if flickers:
			_flicker_rig = {"spot": spot, "base": base_e, "mat": tube_mat, "base_em": 1.55, "phase": 1.73, "bounce": bounce, "bounce_base": b_eng}

	# 4 Wall-Mounted 90-Part Blender CAD НББ Vapor-Tight Bulkhead Cage Sconces (flush on upper concrete walls!)
	var sconce_globe_mat: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#f2c48c"), Color("#eda962"), 1.15, 0.90)
	var sconce_specs: Array[Array] = [
		[VEST_HALF_W - 0.002, 2.55, 29.25, -90.0, VEST_HEIGHT],
		[-VEST_HALF_W + 0.002, 2.55, 29.25, 90.0, VEST_HEIGHT],
		[CORR_HALF_W - 0.002, 2.42, 36.20, -90.0, CORR_HEIGHT],
		[-CORR_HALF_W + 0.002, 2.42, 48.20, 90.0, CORR_HEIGHT],
	]
	for si: int in range(sconce_specs.size()):
		var sx_s: float = float(sconce_specs[si][0])
		var sy_s: float = float(sconce_specs[si][1])
		var sz_s: float = float(sconce_specs[si][2])
		var srot_y: float = float(sconce_specs[si][3])
		var s_ceil: float = float(sconce_specs[si][4])
		var sc: Node3D = Node3D.new()
		sc.name = "WallBulkheadSconce_%d" % si
		sc.position = Vector3(sx_s, sy_s, sz_s)
		sc.rotation_degrees = Vector3(0.0, srot_y, 0.0)
		lights_root.add_child(sc)
		_spawn_bulkhead_cage_lamp(sc, "SconceCageLampGLB", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, sconce_globe_mat)
		var cond_h: float = maxf(0.20, s_ceil - (sy_s + 0.142))
		_add_mesh_cyl(sc, "SconceConduitUp", 0.011, cond_h, Vector3(0.0, 0.142 + cond_h * 0.5, 0.022), _mat_door_frame, Vector3.ZERO, 8)
		_add_mesh_box(sc, "SconceConduitClamp", Vector3(0.044, 0.022, 0.032), Vector3(0.0, 0.142 + cond_h * 0.45, 0.018), _mat_cast_iron)

	# Surgical Crimson 90-Part НББ Caged Beacon above South face of DRUCKSCHOTT-84 (Z = 26.42, Y = 3.58)
	var b_cage: Node3D = Node3D.new()
	b_cage.name = "VestibuleBulkheadCrimsonBeacon"
	b_cage.position = Vector3(0.0, 3.58, 26.42)
	lights_root.add_child(b_cage)
	var vest_beacon_globe: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#c41c18"), Color("#ff2a2a"), 1.65, 0.92)
	_add_mesh_box(b_cage, "BeaconMountPlate", Vector3(0.24, 0.30, 0.04), Vector3(0.0, 0.0, -0.14), _mat_cast_iron)
	_spawn_bulkhead_cage_lamp(b_cage, "VestibuleCrimsonCageLampGLB", Vector3(0.0, 0.0, -0.12), Vector3.ZERO, Vector3(1.12, 1.12, 1.12), vest_beacon_globe)
	var b_light: OmniLight3D = OmniLight3D.new()
	b_light.name = "VestibuleBulkheadBeaconLight"
	b_light.light_color = Sector84Types.COLOR_ALARM_RED
	b_light.light_energy = 2.2
	b_light.omni_range = 4.2
	b_light.omni_attenuation = 2.0
	b_light.shadow_enabled = false
	b_light.light_volumetric_fog_energy = 0.95
	_apply_light_distance_fade(b_light, 28.0, 8.0)
	b_cage.add_child(b_light)

	# Restrained Crimson Pilot Glow over Far South Security Door (stings cleanly against moody dim warm corridor!)
	var sd_light: OmniLight3D = OmniLight3D.new()
	sd_light.name = "SouthDoorPilotRedGlow"
	sd_light.position = Vector3(0.0, 2.96, Z_CORRIDOR_END - 0.24)
	sd_light.light_color = Sector84Types.COLOR_ALARM_RED
	sd_light.light_energy = 1.15
	sd_light.omni_range = 3.2
	sd_light.omni_attenuation = 2.1
	sd_light.shadow_enabled = false
	sd_light.light_volumetric_fog_energy = 0.65
	_apply_light_distance_fade(sd_light, 28.0, 8.0)
	lights_root.add_child(sd_light)

	# Subdued Warm Key Fill in front of South Security Door (carves moody detail without floodlighting!)
	var sd_key: OmniLight3D = OmniLight3D.new()
	sd_key.name = "SouthDoorHeroFillLight"
	sd_key.position = Vector3(0.0, 2.38, Z_CORRIDOR_END - 1.15)
	sd_key.light_color = Color("#eda962")
	sd_key.light_energy = 0.72
	sd_key.omni_range = 4.6
	sd_key.omni_attenuation = 1.70
	sd_key.shadow_enabled = false
	sd_key.light_volumetric_fog_energy = 0.0
	_apply_light_distance_fade(sd_key, 28.0, 8.0)
	lights_root.add_child(sd_key)
	_facility_lights.append({"light": sd_key, "base": 0.72})


func _build_corridor_decals() -> void:
	var decals_root: Node3D = Node3D.new()
	decals_root.name = "ApproachCorridorDecals"
	add_child(decals_root)

	var grime_alb: ImageTexture = _make_blob_decal_texture(Color("#0c0e0c"), 0.56)
	var damp_alb: ImageTexture = _make_blob_decal_texture(Color("#121819"), 0.48)
	var rust_alb: ImageTexture = _make_streak_decal_texture(Color("#431d0f"), 0.94)

	# Crisp High-Resolution Stenciled Floor Markings (readable in BOTH directions!)
	var san_tex: ImageTexture = _make_corridor_stencil_texture("САНПРОПУСКНИК  ^", "#d8ab32")
	var mash_tex: ImageTexture = _make_corridor_stencil_texture("МАШЗАЛ  ^", "#e0b238")
	var otm_tex: ImageTexture = _make_corridor_stencil_texture("ОТМ +12.5", "#cfc4a8")

	# Vestibule stencil rotated 180 deg so operator looking South (+Z) from DRUCKSCHOTT-84 reads "САНПРОПУСКНИК" right-side up!
	_spawn_decal(decals_root, "FloorStencil_Sanpropusknik", Vector3(0.0, 0.04, 29.65), Vector3(2.10, 0.20, 0.56), Vector3(0.0, 180.0, 0.0), san_tex, 0.84)
	# Corridor stencils facing North (-Z) guiding incoming shift operators toward Turbine Hall
	_spawn_decal(decals_root, "FloorStencil_Mashzal", Vector3(0.0, 0.04, 36.45), Vector3(1.75, 0.20, 0.54), Vector3.ZERO, mash_tex, 0.84)
	_spawn_decal(decals_root, "FloorStencil_Otm12", Vector3(0.0, 0.04, 44.60), Vector3(1.65, 0.20, 0.54), Vector3.ZERO, otm_tex, 0.80)

	# Gritty edge/drain-side floor grime & damp patches (keeps center 2K painted_concrete lane free of giant muddy blobs!)
	var grime_spots: Array[Vector2] = [
		Vector2(-0.78, 47.40),
		Vector2(0.84, 41.80),
		Vector2(-0.68, 37.65),
		Vector2(0.76, 32.40),
		Vector2(-0.82, 27.65),
	]
	for idx: int in range(grime_spots.size()):
		var pt: Vector2 = grime_spots[idx]
		var use_tex: Texture2D = damp_alb if (idx % 2 == 0) else grime_alb
		_spawn_decal(decals_root, "FloorGrime_%d" % idx, Vector3(pt.x, 0.02, pt.y), Vector3(0.95, 0.14, 1.15), Vector3(0.0, float(idx) * 41.0, 0.0), use_tex, 0.58)

	# Grounded oil/damp rings directly under hand-truck & decon mop bucket
	_spawn_decal(decals_root, "OilRing_HandTruck", Vector3(1.52, 0.02, 46.20), Vector3(0.84, 0.14, 0.92), Vector3.ZERO, grime_alb, 0.78)
	_spawn_decal(decals_root, "DampPatch_Bucket", Vector3(1.70, 0.02, 37.25), Vector3(0.78, 0.14, 0.84), Vector3.ZERO, damp_alb, 0.74)

	# Physically-grounded doorway threshold boot-scuff & hinge-grease floor decals (all 3 side doors + South Door + DRUCKSCHOTT-84!)
	_spawn_decal(decals_root, "ThresholdGrime_Nasosnaya", Vector3(-1.62, 0.02, 44.00), Vector3(0.74, 0.14, 1.10), Vector3(0.0, 12.0, 0.0), grime_alb, 0.60)
	_spawn_decal(decals_root, "ThresholdGrime_Shchitovaya", Vector3(1.62, 0.02, 40.00), Vector3(0.74, 0.14, 1.10), Vector3(0.0, -14.0, 0.0), grime_alb, 0.56)
	_spawn_decal(decals_root, "ThresholdDamp_Sanpropusknik", Vector3(-1.54, 0.02, 36.00), Vector3(0.84, 0.14, 1.18), Vector3(0.0, 7.0, 0.0), damp_alb, 0.62)
	_spawn_decal(decals_root, "ThresholdGrime_SouthDoor", Vector3(0.0, 0.02, 49.75), Vector3(1.40, 0.14, 0.80), Vector3.ZERO, grime_alb, 0.64)
	_spawn_decal(decals_root, "HingeGrease_SouthDoorW", Vector3(-0.68, 0.02, 49.82), Vector3(0.46, 0.14, 0.50), Vector3(0.0, 22.0, 0.0), grime_alb, 0.65)
	_spawn_decal(decals_root, "ThresholdGrime_Druckschott", Vector3(0.0, 0.02, 26.70), Vector3(1.48, 0.14, 0.78), Vector3(0.0, 180.0, 0.0), grime_alb, 0.58)

	# Wall rust-water runoff streaks below overhead pipes, HVAC louvers & pilasters (Vestibule + Corridor)
	for rz: float in [28.05, 31.80, 38.00, 42.00, 46.00]:
		var wx_wall: float = VEST_HALF_W if rz < Z_VEST_END else CORR_HALF_W
		_spawn_decal(decals_root, "WestWallStreak_%d" % int(rz * 10.0), Vector3(-wx_wall + 0.025, 2.22, rz), Vector3(0.54, 0.28, 1.62), Vector3(90.0, 90.0, 0.0), rust_alb, 0.92)
		_spawn_decal(decals_root, "EastWallStreak_%d" % int(rz * 10.0), Vector3(wx_wall - 0.025, 2.22, rz + 0.6), Vector3(0.54, 0.28, 1.62), Vector3(90.0, -90.0, 0.0), rust_alb, 0.92)

	# Targeted prop-anchored condensation & rust streaks beneath Vestibule sconces, ДП-64, АПТЕЧКА & ЩО-4 breaker cabinet
	_spawn_decal(decals_root, "VestSconceStreak_E", Vector3(VEST_HALF_W - 0.025, 1.96, 29.25), Vector3(0.44, 0.26, 1.18), Vector3(90.0, -90.0, 0.0), rust_alb, 0.86)
	_spawn_decal(decals_root, "VestDP64Streak_W", Vector3(-VEST_HALF_W + 0.025, 0.96, 27.25), Vector3(0.48, 0.26, 1.12), Vector3(90.0, 90.0, 0.0), rust_alb, 0.84)
	_spawn_decal(decals_root, "FirstAidStreak_W", Vector3(-CORR_HALF_W + 0.025, 0.88, 40.60), Vector3(0.44, 0.26, 1.08), Vector3(90.0, 90.0, 0.0), rust_alb, 0.82)
	_spawn_decal(decals_root, "BreakerStreak_E", Vector3(CORR_HALF_W - 0.025, 0.96, 43.20), Vector3(0.48, 0.26, 1.12), Vector3(90.0, -90.0, 0.0), rust_alb, 0.86)


func _spawn_decal(
	parent: Node3D,
	d_name: String,
	pos: Vector3,
	sz: Vector3,
	rot_deg: Vector3,
	tex: Texture2D,
	mix_val: float
) -> void:
	var d: Decal = Decal.new()
	d.name = d_name
	d.position = pos
	d.size = sz
	d.rotation_degrees = rot_deg
	d.texture_albedo = tex
	d.albedo_mix = mix_val
	d.normal_fade = 0.45
	d.distance_fade_enabled = true
	d.distance_fade_begin = 26.0
	d.distance_fade_length = 8.0
	parent.add_child(d)
	_all_decals.append(d)
	_decal_count += 1


func _make_blob_decal_texture(tint: Color, max_alpha: float) -> ImageTexture:
	var sz: int = 256
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y: int in range(sz):
		var dy: float = (float(y) / float(sz - 1)) * 2.0 - 1.0
		for x: int in range(sz):
			var dx: float = (float(x) / float(sz - 1)) * 2.0 - 1.0
			var r: float = sqrt(dx * dx + dy * dy)
			var ang: float = atan2(dy, dx)
			var lobe: float = 0.5 + 0.5 * sin(ang * 3.0 + 1.2) * cos(ang * 5.0 - 0.7)
			var fine: float = 0.5 + 0.5 * sin(dx * 17.0 + sin(dy * 13.0) * 1.8)
			var grit: float = 0.5 + 0.5 * sin(dx * 47.0 - dy * 39.0 + sin(dx * 23.0 + dy * 31.0) * 2.4)
			var spatter: float = fposmod(sin(float(x) * 12.9898 + float(y) * 78.233) * 43758.5453, 1.0)
			var base_mask: float = 1.0 - smoothstep(0.20, 0.90, r - (lobe * 0.16 + fine * 0.08 + grit * 0.07))
			var edge_speck: float = smoothstep(0.55, 0.95, spatter) * (1.0 - smoothstep(0.45, 0.98, r)) * 0.42
			var organic: float = clampf(base_mask * (0.64 + 0.36 * grit) + edge_speck, 0.0, 1.0)
			var a: float = clampf(organic * max_alpha, 0.0, max_alpha)
			img.set_pixel(x, y, Color(tint.r, tint.g, tint.b, a))
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex



func _make_streak_decal_texture(tint: Color, max_alpha: float) -> ImageTexture:
	var w: int = 192
	var h: int = 384
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var ux: float = float(x) / float(w - 1)
			var cx: float = absf(ux - 0.5) * 2.0
			var riv: float = 0.5 + 0.5 * sin(ux * 18.0 + sin(vy * 7.0) * 1.6)
			var fine: float = 0.5 + 0.5 * sin(ux * 41.0 - vy * 11.0)
			var hmask: float = 1.0 - smoothstep(0.20 * (1.0 - vy * 0.58), 0.70 * (1.0 - vy * 0.40), cx)
			var vmask: float = smoothstep(0.0, 0.10, vy) * (1.0 - smoothstep(0.35, 0.98, vy))
			var a: float = clampf(hmask * vmask * (0.58 + 0.28 * riv + 0.14 * fine) * max_alpha, 0.0, max_alpha)
			img.set_pixel(x, y, Color(tint.r, tint.g, tint.b, a))
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex



func _make_corridor_stencil_texture(text: String, hex_col: String) -> ImageTexture:
	var glyph_map: Dictionary = {
		"М": ["##   ##", "### ###", "# # # #", "#  #  #", "#     #", "#     #", "#     #"],
		"А": ["  ###  ", " #   # ", "#     #", "#######", "#     #", "#     #", "#     #"],
		"Ш": ["#  #  #", "#  #  #", "#  #  #", "#  #  #", "#  #  #", "#  #  #", "#######"],
		"З": [" ##### ", "#     #", "      #", "  #### ", "      #", "#     #", " ##### "],
		"Л": ["   ####", "  #   #", "  #   #", " #    #", " #    #", "#     #", "#     #"],
		"О": [" ##### ", "#     #", "#     #", "#     #", "#     #", "#     #", " ##### "],
		"Т": ["#######", "   #   ", "   #   ", "   #   ", "   #   ", "   #   ", "   #   "],
		"С": [" ##### ", "#     #", "#      ", "#      ", "#      ", "#     #", " ##### "],
		"Н": ["#     #", "#     #", "#     #", "#######", "#     #", "#     #", "#     #"],
		"П": ["#######", "#     #", "#     #", "#     #", "#     #", "#     #", "#     #"],
		"Р": ["###### ", "#     #", "#     #", "###### ", "#      ", "#      ", "#      "],
		"У": ["#     #", "#     #", " #   # ", "  ###  ", "   #   ", "  #    ", "##     "],
		"К": ["#    ##", "#   #  ", "#  #   ", "###    ", "#  #   ", "#   #  ", "#    ##"],
		"И": ["#     #", "#    ##", "#   # #", "#  #  #", "# #   #", "##    #", "#     #"],
		"+": ["       ", "   #   ", "   #   ", " ##### ", "   #   ", "   #   ", "       "],
		"1": ["  ##   ", " ###   ", "  ##   ", "  ##   ", "  ##   ", "  ##   ", "###### "],
		"2": [" ##### ", "#     #", "      #", "  #### ", " #     ", "#      ", "#######"],
		".": ["       ", "       ", "       ", "       ", "       ", "  ##   ", "  ##   "],
		"5": ["#######", "#      ", "###### ", "      #", "      #", "#     #", " ##### "],
		"^": ["   #   ", "  ###  ", " ## ## ", "## # ##", "   #   ", "   #   ", "   #   "],
	}
	var scale_px: int = 6
	var cw: int = 7 * scale_px
	var ch: int = 7 * scale_px
	var gap: int = 10
	var pad: int = 24
	var img_w: int = pad * 2 + maxi(text.length(), 1) * (cw + gap)
	var img_h: int = pad * 2 + ch + 18
	var img: Image = Image.create(img_w, img_h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var pc: Color = Color(hex_col)

	# Top & bottom worn industrial stencil framing lines
	for bx: int in range(pad, img_w - pad):
		for by_off: int in [8, 9, 10, img_h - 11, img_h - 10, img_h - 9]:
			var chip_b: float = fposmod(sin(float(bx) * 0.73 + float(by_off) * 1.91) * 7312.4, 1.0)
			if chip_b > 0.22:
				img.set_pixel(bx, by_off, Color(pc.r, pc.g, pc.b, 0.68))

	for ci: int in range(text.length()):
		var letter: String = text.substr(ci, 1)
		if not glyph_map.has(letter):
			continue
		var rows: Array = glyph_map[letter] as Array
		var ox: int = pad + ci * (cw + gap)
		for ry: int in range(rows.size()):
			var rstr: String = str(rows[ry])
			for rx: int in range(rstr.length()):
				if rstr.substr(rx, 1) != "#":
					continue
				for sy: int in range(scale_px):
					for sx: int in range(scale_px):
						var px: int = ox + rx * scale_px + sx
						var py: int = pad + 8 + ry * scale_px + sy
						var chip: float = fposmod(sin(float(px) * 1.37 + float(py) * 2.11) * 9123.1, 1.0)
						if chip > 0.16:
							img.set_pixel(px, py, Color(pc.r, pc.g, pc.b, 0.80))
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex



func _flush_batched_hex_bolts() -> void:
	for entry: Array in [
		["CorridorIronBoltsMM", _bolt_xf, _mat_cast_iron],
		["CorridorBrassBoltsMM", _brass_bolt_xf, _mat_brass],
	]:
		var xfs: Array[Transform3D] = entry[1] as Array[Transform3D]
		if xfs.is_empty():
			continue
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.name = str(entry[0])
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var cm: CylinderMesh = CylinderMesh.new()
		cm.top_radius = 0.015
		cm.bottom_radius = 0.015
		cm.height = 0.022
		cm.radial_segments = 6
		mm.mesh = cm
		mm.instance_count = xfs.size()
		for i: int in range(xfs.size()):
			mm.set_instance_transform(i, xfs[i])
		mmi.multimesh = mm
		mmi.material_override = entry[2] as Material
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)
		_bolt_count += xfs.size()


func _build_swept_tube_mesh(pts: Array[Vector3], radius: float, sides: int = 8, closed_end: bool = false) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if pts.size() < 2:
		return st.commit()

	var rings: Array[Array] = []
	var prev_n: Vector3 = Vector3.ZERO
	var total_len: float = 0.0
	var cum_len: Array[float] = [0.0]
	for idx: int in range(1, pts.size()):
		total_len += pts[idx].distance_to(pts[idx - 1])
		cum_len.append(total_len)
	if total_len < 0.0001:
		total_len = 1.0

	for i: int in range(pts.size()):
		var t: Vector3
		if i == 0:
			t = (pts[1] - pts[0]).normalized()
		elif i == pts.size() - 1:
			t = (pts[i] - pts[i - 1]).normalized()
		else:
			var t_sum: Vector3 = (pts[i] - pts[i - 1]).normalized() + (pts[i + 1] - pts[i]).normalized()
			t = t_sum.normalized() if t_sum.length_squared() > 0.0001 else (pts[i + 1] - pts[i]).normalized()
		if t.length_squared() < 0.0001:
			t = Vector3.UP

		var n: Vector3
		if prev_n.length_squared() < 0.0001:
			var up_ref: Vector3 = Vector3.UP if absf(t.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
			n = t.cross(up_ref).normalized()
		else:
			n = (prev_n - t * prev_n.dot(t))
			if n.length_squared() < 0.0001:
				var up_ref: Vector3 = Vector3.UP if absf(t.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
				n = t.cross(up_ref).normalized()
			else:
				n = n.normalized()
		prev_n = n
		var b: Vector3 = t.cross(n).normalized()

		var ring: Array[Vector3] = []
		for s: int in range(sides):
			var ang: float = TAU * float(s) / float(sides)
			ring.append(pts[i] + (n * cos(ang) + b * sin(ang)) * radius)
		rings.append(ring)

	for i: int in range(rings.size() - 1):
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		var v0: float = cum_len[i] / total_len
		var v1: float = cum_len[i + 1] / total_len
		for s: int in range(sides):
			var sn: int = (s + 1) % sides
			var u0: float = float(s) / float(sides)
			var u1: float = float(s + 1) / float(sides)
			var p00: Vector3 = r0[s] as Vector3
			var p01: Vector3 = r0[sn] as Vector3
			var p10: Vector3 = r1[s] as Vector3
			var p11: Vector3 = r1[sn] as Vector3

			st.set_uv(Vector2(u0, v0))
			st.add_vertex(p00)
			st.set_uv(Vector2(u1, v0))
			st.add_vertex(p01)
			st.set_uv(Vector2(u1, v1))
			st.add_vertex(p11)

			st.set_uv(Vector2(u0, v0))
			st.add_vertex(p00)
			st.set_uv(Vector2(u1, v1))
			st.add_vertex(p11)
			st.set_uv(Vector2(u0, v1))
			st.add_vertex(p10)

	if closed_end and rings.size() >= 2:
		var c0: Vector3 = pts[0]
		var first_r: Array = rings[0]
		for s: int in range(sides):
			var sn: int = (s + 1) % sides
			st.set_uv(Vector2(0.5, 0.5))
			st.add_vertex(c0)
			st.set_uv(Vector2(0.0, 0.0))
			st.add_vertex(first_r[sn] as Vector3)
			st.set_uv(Vector2(1.0, 0.0))
			st.add_vertex(first_r[s] as Vector3)

		var c1: Vector3 = pts[pts.size() - 1]
		var last_r: Array = rings[rings.size() - 1]
		for s: int in range(sides):
			var sn: int = (s + 1) % sides
			st.set_uv(Vector2(0.5, 0.5))
			st.add_vertex(c1)
			st.set_uv(Vector2(1.0, 0.0))
			st.add_vertex(last_r[s] as Vector3)
			st.set_uv(Vector2(0.0, 0.0))
			st.add_vertex(last_r[sn] as Vector3)

	st.generate_normals()
	st.generate_tangents()
	return st.commit()
