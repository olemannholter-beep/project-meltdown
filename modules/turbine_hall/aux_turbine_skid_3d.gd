@tool
class_name AuxTurbineSkid3D
extends Node3D

## Modular Compact RBMK-1000 Auxiliary Steam-Turbine Skid (185+ Beveled CAD Parts).
## Supports two physical CAD variants:
##   - PTN_FEEDWATER_PUMP (ПТН-1 / ПТН-2): Arched olive steam casing + gearbox + centrifugal volute feedwater pump
##   - TGSN_HOUSE_GENERATOR (ТГ-СН):       Arched olive steam casing + gearbox + compact 6kV generator barrel & copper busbars
## Dressed in Poly Haven 2K CC0 PBR materials, MultiMeshInstance3D M36 flange bolts,
## Nearest-Filtered (#e6dec3) local analog RPM/pressure gauges, riveted Kremlin + Cyrillic nameplates,
## top caged #ff2a2a Fresnel warning beacon, live rotor spin, and analytical Jolt collision proxies.

enum SkidVariant {
	PTN_FEEDWATER_PUMP = 0,
	TGSN_HOUSE_GENERATOR = 1,
}

const PATH_PTN_GLB: String = "res://assets/models/turbine_hall/aux_turbine_ptn.glb"
const PATH_TGSN_GLB: String = "res://assets/models/turbine_hall/aux_turbine_tgsn.glb"
const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_METAL_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_PLINTH_MAT: String = "res://modules/turbine_hall/industrial_concrete_plinth.tres"
const PATH_CONCRETE_WALL_MAT: String = "res://assets/materials/polyhaven/concrete_wall_007/concrete_wall_007.tres"
const PATH_RUSTY_METAL_MAT: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet.tres"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR_GL: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_BLUE_NOR_GL: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_nor_gl_2k.png"
const PATH_BLUE_ARM: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_arm_2k.png"
const PATH_BLUE_ROUGH: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_rough_2k.png"
const PATH_FOIL_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_FOIL_NOR_GL: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_FOIL_ROUGH: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_rough_2k.png"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_BEACON_CAD_GLB: String = "res://assets/models/shared/soviet_caged_crimson_beacon.glb"

const PLINTH_WIDTH: float = 2.70
const PLINTH_HEIGHT: float = 0.45
const PLINTH_LENGTH: float = 6.30

static var _dial_tex_cache: Dictionary = {}

@export var skid_variant: SkidVariant = SkidVariant.PTN_FEEDWATER_PUMP:
	set(value):
		if skid_variant == value:
			return
		skid_variant = value
		_rebuild_if_ready()

@export var unit_code_latin: String = "PTN-1  -  FEEDWATER PUMP":
	set(value):
		if unit_code_latin == value:
			return
		unit_code_latin = value
		_rebuild_if_ready()

@export var unit_title_cyrillic: String = "ПИТАТЕЛЬНЫЙ ТУРБОНАСОС ПТН-1":
	set(value):
		if unit_title_cyrillic == value:
			return
		unit_title_cyrillic = value
		_rebuild_if_ready()

@export var unit_spec_cyrillic: String = "1650 м³/ч  •  4800 ОБ/МИН  •  СССР 1984":
	set(value):
		if unit_spec_cyrillic == value:
			return
		unit_spec_cyrillic = value
		_rebuild_if_ready()

@export var side_plaque_short: String = "ПТН-1  •  4800 ОБ/МИН":
	set(value):
		if side_plaque_short == value:
			return
		side_plaque_short = value
		_rebuild_if_ready()

@export var include_concrete_plinth: bool = true:
	set(value):
		if include_concrete_plinth == value:
			return
		include_concrete_plinth = value
		_rebuild_if_ready()

@export var gauge_stand_side: float = -1.0:
	set(value):
		var clamped_side: float = -1.0 if value < 0.0 else 1.0
		if is_equal_approx(gauge_stand_side, clamped_side):
			return
		gauge_stand_side = clamped_side
		_rebuild_if_ready()

@export var rpm_phase_offset: float = 0.0
@export var circuit_id: String = ""

var _mat_concrete_plinth: Material
var _mat_soviet_olive: ShaderMaterial
var _mat_soviet_dark_olive: ShaderMaterial
var _mat_louver_recess: StandardMaterial3D
var _mat_cast_iron: Material
var _mat_dark_steel: Material
var _mat_polished_steel: StandardMaterial3D
var _mat_thermal_foil: Material
var _mat_rusted_steel: StandardMaterial3D
var _mat_copper_bus: StandardMaterial3D
var _mat_brass: StandardMaterial3D
var _mat_ceramic: StandardMaterial3D
var _mat_alarm_red: Material
var _mat_hazard_yellow: Material
var _mat_aluminum_plaque: StandardMaterial3D
var _mat_bakelite: StandardMaterial3D
var _mat_fresnel_glass: StandardMaterial3D
var _mat_beacon_core: StandardMaterial3D
var _mat_gauge_glass: StandardMaterial3D

var _cyrillic_font: SystemFont
var _kremlin_font: Font

var _skid_root: Node3D
var _rotor_node: Node3D
var _beacon_rotor: Node3D
var _beacon_light: OmniLight3D
var _beacon_sweep_spot: SpotLight3D
var _gauge_needles: Array[Dictionary] = []

var _elapsed_time: float = 0.0
var _rpm_factor: float = 1.0
var _proxy_count: int = 0
var _bolt_count: int = 0


func _ready() -> void:
	_rebuild_skid()


func _exit_tree() -> void:
	_dial_tex_cache.clear()
	_beacon_sweep_spot = null
	Sector84MeshBatcher.cleanup_batches(self)


func _rebuild_if_ready() -> void:
	if is_node_ready():
		_rebuild_skid()


func _rebuild_skid() -> void:
	for existing: Node in get_children():
		remove_child(existing)
		existing.queue_free()

	_rotor_node = null
	_beacon_rotor = null
	_beacon_light = null
	_beacon_sweep_spot = null
	_gauge_needles.clear()
	_proxy_count = 0
	_bolt_count = 0
	Sector84MeshBatcher.cleanup_batches(self)

	_init_materials()

	var base_y: float = PLINTH_HEIGHT if include_concrete_plinth else 0.0
	if include_concrete_plinth:
		_build_concrete_plinth()

	_skid_root = Node3D.new()
	_skid_root.name = "SkidAssemblyRoot"
	_skid_root.position = Vector3(0.0, base_y, 0.0)
	add_child(_skid_root)

	_instance_cad_glb()
	_build_multimesh_hex_bolts()
	_build_riveted_nameplates()
	_build_local_gauge_stand()
	_build_caged_red_beacon()
	_build_analytical_jolt_proxies(base_y)

	var batch_excl: Array[Node] = []
	if is_instance_valid(_rotor_node):
		batch_excl.append(_rotor_node)
	if is_instance_valid(_beacon_rotor):
		batch_excl.append(_beacon_rotor)
	for g_entry: Dictionary in _gauge_needles:
		var npiv: Node = g_entry.get("pivot") as Node
		if is_instance_valid(npiv):
			batch_excl.append(npiv)
	Sector84MeshBatcher.batch_static_primitives(self, batch_excl, 0.0)
	for skip_sub: String in ["gauge", "plate", "plaque", "beacon", "handrail", "ladder", "glass", "dial", "needle", "batch_"]:
		_disable_shadow_on_slot(self, skip_sub)
	Sector84MeshBatcher.batch_static_array_meshes(self, batch_excl, 0.0)
	Sector84MeshBatcher.apply_micro_hardware_cull_range(self, 28.0)


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_bolt_instance_count() -> int:
	return _bolt_count


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not is_visible_in_tree():
		return

	_elapsed_time += delta
	var t: float = _elapsed_time + rpm_phase_offset
	var powered: bool = circuit_id.is_empty() or GameState.is_circuit_powered(circuit_id)
	var target_rpm: float = 1.0 if powered else 0.0
	_rpm_factor = lerpf(_rpm_factor, target_rpm, clampf(delta * 1.8, 0.0, 1.0))

	if _rotor_node != null:
		var speed: float = 34.0 if skid_variant == SkidVariant.PTN_FEEDWATER_PUMP else 24.0
		_rotor_node.rotation.z += delta * speed * _rpm_factor

	if _beacon_rotor != null:
		var b_speed: float = 9.5 if not powered else (6.8 if GameState.is_redline() else 3.8)
		_beacon_rotor.rotation.y += delta * b_speed
	if _beacon_light != null:
		var pulse: float = 0.5 + 0.5 * sin(t * (10.5 if not powered else 4.8))
		var alert_on: bool = (not powered) or GameState.is_redline()
		_beacon_light.light_energy = lerpf(1.1, 3.2 if alert_on else 1.75, pulse)
		if _mat_beacon_core != null:
			_mat_beacon_core.emission_energy_multiplier = lerpf(3.6, 8.8 if alert_on else 6.2, pulse)
	if is_instance_valid(_beacon_sweep_spot):
		var sweep_alert: bool = (not powered) or GameState.is_redline()
		_beacon_sweep_spot.light_energy = 16.0 if sweep_alert else 4.5

	var temp_norm: float = clampf(
		(GameState.core_temp - Sector84Types.AMBIENT_TEMP_C) / (Sector84Types.MELTDOWN_TEMP_C - Sector84Types.AMBIENT_TEMP_C),
		0.0,
		1.0
	)
	var cool_norm: float = clampf(GameState.cooling_mw / Sector84Types.MAX_RAIL_MW, 0.0, 1.0)

	for gi: int in range(_gauge_needles.size()):
		var entry: Dictionary = _gauge_needles[gi]
		var pivot: Node3D = entry["pivot"] as Node3D
		var kind: String = str(entry["kind"])
		var base_frac: float = float(entry["base_frac"])
		var dyn: float = base_frac
		if kind == "rpm":
			dyn = clampf(0.56 + cool_norm * 0.28, 0.25, 0.92) * _rpm_factor
		elif kind == "press":
			dyn = clampf(0.46 + temp_norm * 0.42, 0.15, 0.94) * _rpm_factor
		elif kind == "kv6":
			dyn = clampf(0.62 + (GameState.facility_mw / Sector84Types.MAX_RAIL_MW) * 0.22, 0.20, 0.90) * _rpm_factor

		var flutter: float = (sin(t * 33.0 + float(gi) * 2.4) * 0.014 + cos(t * 67.0 + float(gi)) * 0.008) * maxf(_rpm_factor, 0.15)
		var final_frac: float = clampf(dyn + flutter, 0.04, 0.96)
		pivot.rotation_degrees.z = lerpf(125.0, -125.0, final_frac)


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


func _make_enamel_shader_mat(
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
	oil_min: float,
	oil_max: float,
	oil_str: float = 0.88,
	soot_str: float = 0.65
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
	mat.set_shader_parameter("oil_roughness", 0.08)
	mat.set_shader_parameter("soot_strength", soot_str)
	mat.set_shader_parameter("rust_patch_amount", rust_patch)
	mat.set_shader_parameter("uv_scale", 1.05)
	mat.set_shader_parameter("triplanar_sharpness", 8.0)
	mat.set_shader_parameter("diffuse_variation", 0.58)
	mat.set_shader_parameter("chip_amount", chip)
	mat.set_shader_parameter("oil_strength", oil_str)
	mat.set_shader_parameter("oil_height_min", oil_min)
	mat.set_shader_parameter("oil_height_max", oil_max)
	mat.set_shader_parameter("normal_strength", 2.15)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	mat.set_shader_parameter("rust_albedo_tex", rust_diff_tex)
	return mat


func _make_weathered_metal_mat(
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
	arm_tex: Texture2D,
	kick_y_max: float = 1.62,
	soot_per: float = 4.0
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
	mat.set_shader_parameter("kickplate_y_max", kick_y_max)
	mat.set_shader_parameter("soot_period_m", soot_per)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	return mat


func _make_triplanar_pbr_mat(
	tint_hex: String,
	uv_scale: float,
	metallic_val: float,
	roughness_val: float,
	nor_tex: Texture2D,
	normal_str: float,
	diff_tex: Texture2D = null,
	rough_tex: Texture2D = null,
	rough_chan: BaseMaterial3D.TextureChannel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN,
	ao_tex: Texture2D = null
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_triplanar_sharpness = 8.0
	mat.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	mat.albedo_color = Color(tint_hex)
	mat.albedo_texture = diff_tex
	mat.metallic = metallic_val
	mat.roughness = roughness_val
	if rough_tex != null:
		mat.roughness_texture = rough_tex
		mat.roughness_texture_channel = rough_chan
	if ao_tex != null:
		mat.ao_enabled = true
		mat.ao_texture = ao_tex
		mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	if nor_tex != null:
		mat.normal_enabled = true
		mat.normal_texture = nor_tex
		mat.normal_scale = normal_str
	return mat


func _init_materials() -> void:
	var enamel_shader: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var weathered_shader: Shader = load(PATH_WEATHERED_METAL_SHADER) as Shader
	var base_rust: StandardMaterial3D = load(PATH_RUSTY_METAL_MAT) as StandardMaterial3D
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D
	var green_nor: Texture2D = load(PATH_GREEN_NOR_GL) as Texture2D
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR_GL) as Texture2D
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D
	var blue_nor: Texture2D = load(PATH_BLUE_NOR_GL) as Texture2D
	var blue_arm: Texture2D = load(PATH_BLUE_ARM) as Texture2D
	var blue_rough: Texture2D = load(PATH_BLUE_ROUGH) as Texture2D
	var foil_diff: Texture2D = load(PATH_FOIL_DIFF) as Texture2D
	var foil_nor: Texture2D = load(PATH_FOIL_NOR_GL) as Texture2D
	var foil_rough: Texture2D = load(PATH_FOIL_ROUGH) as Texture2D

	var plinth_res: Material = load(PATH_PLINTH_MAT) as Material
	if plinth_res != null:
		_mat_concrete_plinth = plinth_res
	else:
		var base_wall: StandardMaterial3D = load(PATH_CONCRETE_WALL_MAT) as StandardMaterial3D
		var fallback_plinth: StandardMaterial3D = base_wall.duplicate() as StandardMaterial3D
		fallback_plinth.uv1_triplanar = true
		fallback_plinth.uv1_world_triplanar = true
		fallback_plinth.uv1_triplanar_sharpness = 8.0
		fallback_plinth.uv1_scale = Vector3(0.48, 0.48, 0.48)
		fallback_plinth.albedo_color = Color("#2d302e")
		fallback_plinth.normal_scale = 1.3
		_mat_concrete_plinth = fallback_plinth

	var world_base_y: float = (global_position.y if is_inside_tree() else 0.0) + (PLINTH_HEIGHT if include_concrete_plinth else 0.0)
	_mat_soviet_olive = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#374a34", 0.38, 0.25, 0.74, 0.70, world_base_y + 0.12, world_base_y + 2.35, 0.90, 0.65)
	_mat_soviet_dark_olive = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#16241f", 0.48, 0.22, 0.68, 0.64, world_base_y + 0.12, world_base_y + 2.25, 0.88, 0.65)

	_mat_louver_recess = _make_triplanar_pbr_mat("#101214", 1.1, 0.65, 0.58, rusty_nor, 0.85)
	_mat_louver_recess.uv1_triplanar = false
	_mat_louver_recess.uv1_world_triplanar = false
	_mat_cast_iron = _make_weathered_metal_mat(weathered_shader, 3, "#2e3338", "#5a2815", 1.05, 1.85, 0.56, 0.76, 0.86, rusty_diff, rusty_nor, rusty_arm, world_base_y + 0.55, 3.0)
	_mat_dark_steel = _make_weathered_metal_mat(weathered_shader, 3, "#23282d", "#4d2212", 0.95, 1.65, 0.52, 0.80, 0.82, rusty_diff, rusty_nor, rusty_arm, world_base_y + 0.55, 3.0)

	_mat_rusted_steel = base_rust.duplicate() as StandardMaterial3D
	_mat_rusted_steel.uv1_triplanar = true
	_mat_rusted_steel.uv1_world_triplanar = true
	_mat_rusted_steel.uv1_triplanar_sharpness = 8.0
	_mat_rusted_steel.uv1_scale = Vector3(0.95, 0.95, 0.95)
	_mat_rusted_steel.albedo_color = Color("#5a4438")
	_mat_rusted_steel.metallic = 0.70
	_mat_rusted_steel.metallic_texture = null
	_mat_rusted_steel.roughness = 0.52

	_mat_polished_steel = _make_triplanar_pbr_mat("#b8c2c7", 1.25, 0.96, 0.16, blue_nor, 0.32, null, blue_rough, BaseMaterial3D.TEXTURE_CHANNEL_RED)
	_mat_polished_steel.uv1_triplanar = false
	_mat_polished_steel.uv1_world_triplanar = false
	_mat_thermal_foil = _make_weathered_metal_mat(weathered_shader, 2, "#b4bcc0", "#161718", 0.95, 1.35, 0.40, 0.78, 0.78, foil_diff, foil_nor, foil_rough, world_base_y + 0.30, 3.0)
	_mat_copper_bus = _make_triplanar_pbr_mat("#b85d32", 1.15, 0.92, 0.28, blue_nor, 0.70, null, blue_arm, BaseMaterial3D.TEXTURE_CHANNEL_GREEN, blue_arm)
	_mat_copper_bus.uv1_triplanar = false
	_mat_copper_bus.uv1_world_triplanar = false
	_mat_brass = _make_triplanar_pbr_mat("#88662a", 1.25, 0.78, 0.50, rusty_nor, 1.05, null, rusty_arm, BaseMaterial3D.TEXTURE_CHANNEL_GREEN, rusty_arm)
	_mat_brass.uv1_triplanar = false
	_mat_brass.uv1_world_triplanar = false
	_mat_aluminum_plaque = _make_triplanar_pbr_mat("#86887f", 1.40, 0.36, 0.58, blue_nor, 0.65, null, blue_arm, BaseMaterial3D.TEXTURE_CHANNEL_GREEN, blue_arm)
	_mat_aluminum_plaque.uv1_triplanar = false
	_mat_aluminum_plaque.uv1_world_triplanar = false

	_mat_ceramic = _make_triplanar_pbr_mat("#5c311e", 1.50, 0.04, 0.14, blue_nor, 0.16)
	_mat_ceramic.uv1_triplanar = false
	_mat_ceramic.uv1_world_triplanar = false
	_mat_ceramic.metallic_specular = 0.65

	_mat_alarm_red = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#6b1d17", 0.42, 0.24, 0.74, 0.64, world_base_y + 0.12, world_base_y + 2.35, 0.80, 0.62)
	_mat_hazard_yellow = _make_weathered_metal_mat(weathered_shader, 0, "#9e6e14", "#3c1e15", 0.85, 1.25, 0.86, 0.08, 0.15, green_diff, green_nor, green_arm, world_base_y + 0.30, 3.0)
	_mat_bakelite = _make_triplanar_pbr_mat("#141414", 1.4, 0.06, 0.26, blue_nor, 0.20)
	_mat_bakelite.uv1_triplanar = false
	_mat_bakelite.uv1_world_triplanar = false

	_mat_fresnel_glass = StandardMaterial3D.new()
	_mat_fresnel_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_fresnel_glass.albedo_color = Color(1.0, 0.14, 0.14, 0.56)
	_mat_fresnel_glass.roughness = 0.12
	_mat_fresnel_glass.metallic = 0.08
	_mat_fresnel_glass.emission_enabled = true
	_mat_fresnel_glass.emission = Sector84Types.COLOR_ALARM_RED
	_mat_fresnel_glass.emission_energy_multiplier = 2.4

	_mat_beacon_core = StandardMaterial3D.new()
	_mat_beacon_core.albedo_color = Color("#ff5555")
	_mat_beacon_core.roughness = 0.15
	_mat_beacon_core.emission_enabled = true
	_mat_beacon_core.emission = Sector84Types.COLOR_ALARM_RED
	_mat_beacon_core.emission_energy_multiplier = 5.8

	_mat_gauge_glass = StandardMaterial3D.new()
	_mat_gauge_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_gauge_glass.albedo_color = Color(0.92, 0.96, 0.94, 0.08)
	_mat_gauge_glass.roughness = 0.06
	_mat_gauge_glass.metallic = 0.08


func _build_concrete_plinth() -> void:
	var plinth_root: Node3D = Node3D.new()
	plinth_root.name = "AuxConcretePlinth"
	add_child(plinth_root)

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "ChamferedConcretePlinthMesh"
	mi.mesh = _build_chamfered_plinth_mesh(PLINTH_WIDTH, PLINTH_HEIGHT, PLINTH_LENGTH, 0.08)
	mi.material_override = _mat_concrete_plinth
	plinth_root.add_child(mi)

	# Steel vibration-isolation base curb + yellow hazard safety stripes around plinth top edge
	_add_box(plinth_root, "PlinthCurbS", Vector3(PLINTH_WIDTH + 0.14, 0.06, 0.10), Vector3(0.0, 0.03, PLINTH_LENGTH * 0.5 + 0.04), _mat_dark_steel)
	_add_box(plinth_root, "PlinthCurbN", Vector3(PLINTH_WIDTH + 0.14, 0.06, 0.10), Vector3(0.0, 0.03, -PLINTH_LENGTH * 0.5 - 0.04), _mat_dark_steel)
	_add_box(plinth_root, "PlinthCurbW", Vector3(0.10, 0.06, PLINTH_LENGTH + 0.14), Vector3(-PLINTH_WIDTH * 0.5 - 0.04, 0.03, 0.0), _mat_dark_steel)
	_add_box(plinth_root, "PlinthCurbE", Vector3(0.10, 0.06, PLINTH_LENGTH + 0.14), Vector3(PLINTH_WIDTH * 0.5 + 0.04, 0.03, 0.0), _mat_dark_steel)

	# Heavy dark bolted steel L-angle curb armor along South, West, and East top edges
	var hw: float = PLINTH_WIDTH * 0.5
	var hl: float = PLINTH_LENGTH * 0.5
	var angle_top_y: float = PLINTH_HEIGHT + 0.008
	var angle_drop_y: float = PLINTH_HEIGHT - 0.062
	_add_box(plinth_root, "PlinthCurbAngleTopS", Vector3(PLINTH_WIDTH + 0.03, 0.020, 0.14), Vector3(0.0, angle_top_y, hl - 0.055), _mat_dark_steel)
	_add_box(plinth_root, "PlinthCurbAngleTopW", Vector3(0.14, 0.020, PLINTH_LENGTH - 0.125), Vector3(-hw + 0.055, angle_top_y, -0.0625), _mat_dark_steel)
	_add_box(plinth_root, "PlinthCurbAngleTopE", Vector3(0.14, 0.020, PLINTH_LENGTH - 0.125), Vector3(hw - 0.055, angle_top_y, -0.0625), _mat_dark_steel)

	_add_box(plinth_root, "PlinthCurbAngleDropS", Vector3(PLINTH_WIDTH + 0.03, 0.12, 0.025), Vector3(0.0, angle_drop_y, hl + 0.0025), _mat_dark_steel)
	_add_box(plinth_root, "PlinthCurbAngleDropW", Vector3(0.025, 0.12, PLINTH_LENGTH - 0.010), Vector3(-hw - 0.0025, angle_drop_y, -0.005), _mat_dark_steel)
	_add_box(plinth_root, "PlinthCurbAngleDropE", Vector3(0.025, 0.12, PLINTH_LENGTH - 0.010), Vector3(hw + 0.0025, angle_drop_y, -0.005), _mat_dark_steel)

	var curb_bolt_xf: Array[Transform3D] = []
	var top_bolt_y: float = PLINTH_HEIGHT + 0.020
	var side_rot_z: Basis = Basis(Vector3.FORWARD, PI * 0.5)
	var side_rot_x: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	var s_cnt: int = 6
	for bi: int in range(s_cnt + 1):
		var bx: float = lerpf(-hw + 0.18, hw - 0.18, float(bi) / float(s_cnt))
		curb_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(bx, top_bolt_y, hl - 0.060)))
		curb_bolt_xf.append(Transform3D(side_rot_x, Vector3(bx, angle_drop_y, hl + 0.017)))
	var we_cnt: int = 12
	for bi: int in range(we_cnt + 1):
		var bz: float = lerpf(-hl + 0.25, hl - 0.25, float(bi) / float(we_cnt))
		for side_sign: float in [-1.0, 1.0]:
			curb_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(side_sign * (hw - 0.060), top_bolt_y, bz)))
			curb_bolt_xf.append(Transform3D(side_rot_z, Vector3(side_sign * (hw + 0.017), angle_drop_y, bz)))
	_spawn_mm_cyls(plinth_root, "PlinthCurbHexBoltsMM", 0.016, 0.022, curb_bolt_xf, _mat_cast_iron, 6)


func _build_chamfered_plinth_mesh(width: float, height: float, length: float, bevel: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw: float = width * 0.5
	var hl: float = length * 0.5
	var b: float = clampf(bevel, 0.02, minf(hw, minf(height, hl)) * 0.4)

	var bot: Array[Vector3] = [
		Vector3(-hw, 0.0, hl),
		Vector3(hw, 0.0, hl),
		Vector3(hw, 0.0, -hl),
		Vector3(-hw, 0.0, -hl),
	]
	var mid: Array[Vector3] = [
		Vector3(-hw, height - b, hl),
		Vector3(hw, height - b, hl),
		Vector3(hw, height - b, -hl),
		Vector3(-hw, height - b, -hl),
	]
	var top: Array[Vector3] = [
		Vector3(-hw + b, height, hl - b),
		Vector3(hw - b, height, hl - b),
		Vector3(hw - b, height, -hl + b),
		Vector3(-hw + b, height, -hl + b),
	]

	for i: int in range(4):
		var ni: int = (i + 1) % 4
		_st_add_quad(st, bot[i], bot[ni], mid[ni], mid[i])
		_st_add_quad(st, mid[i], mid[ni], top[ni], top[i])
	_st_add_quad(st, top[0], top[1], top[2], top[3])

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _st_add_quad(st: SurfaceTool, v0: Vector3, v1: Vector3, v2: Vector3, v3: Vector3) -> void:
	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(v0)
	st.set_uv(Vector2(1.0, 1.0))
	st.add_vertex(v2)
	st.set_uv(Vector2(1.0, 0.0))
	st.add_vertex(v1)

	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(v0)
	st.set_uv(Vector2(0.0, 1.0))
	st.add_vertex(v3)
	st.set_uv(Vector2(1.0, 1.0))
	st.add_vertex(v2)


func _instance_cad_glb() -> void:
	var glb_path: String = PATH_PTN_GLB if skid_variant == SkidVariant.PTN_FEEDWATER_PUMP else PATH_TGSN_GLB
	var packed: PackedScene = load(glb_path) as PackedScene
	if packed == null:
		push_error("[AuxTurbineSkid3D] Failed to load %s" % glb_path)
		return
	var inst: Node3D = packed.instantiate() as Node3D
	inst.name = "AuxTurbineGLB"
	_skid_root.add_child(inst)
	_apply_pbr_overrides_and_bind(inst)


func _apply_pbr_overrides_and_bind(node: Node) -> void:
	if node is Node3D:
		var n3: Node3D = node as Node3D
		if n3.name == "Aux_RotatingRotor":
			_rotor_node = n3
			_disable_shadows_recursive(_rotor_node)

	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var node_name: String = mi.name
			var sc: int = mi.mesh.get_surface_count()
			for si: int in range(sc):
				var surf_mat: Material = mi.mesh.surface_get_material(si)
				var surf_name: String = surf_mat.resource_name.to_lower() if surf_mat != null else ""
				var override_mat: Material = _resolve_aux_node_material(node_name, surf_name)
				if override_mat != null:
					mi.set_surface_override_material(si, override_mat)

	for child: Node in node.get_children():
		_apply_pbr_overrides_and_bind(child)


func _resolve_aux_node_material(node_name: String, surf_mat_name: String) -> Material:
	if node_name.contains("Louver"):
		return _mat_louver_recess
	if (
		node_name.contains("ValveStem")
		or node_name.contains("OilCooler_Pipe")
		or node_name.contains("PlaqueFrame")
		or node_name.contains("Rivet")
		or node_name.contains("OilSightCup")
		or node_name.contains("GovernorCap")
		or node_name.contains("TachDome")
	):
		return _mat_brass
	if (
		node_name.contains("Turb_StiffeningArch")
		or node_name.contains("Gen6kV_StiffRib")
		or node_name.contains("CoolerBox")
		or node_name.contains("Gearbox_UpperCover")
		or node_name.contains("Turb_LowerExhaustSkirt")
		or node_name.contains("Pump_VoluteDischargeScroll")
		or node_name.contains("OilCooler_Bonnet")
		or node_name.contains("Turb_AftBearingCap")
	):
		return _mat_soviet_dark_olive
	if (
		node_name.contains("Turb_UpperArchedHood")
		or node_name.contains("Pump_ForgedBarrel")
		or node_name.contains("Gen6kV_StatorBarrel")
		or node_name.contains("ExciterCowl")
		or node_name.contains("GovernorDome")
	):
		return _mat_soviet_olive
	if (
		node_name.contains("SplitFlange")
		or node_name.contains("ForgedCover")
		or node_name.contains("EndShield")
		or node_name.contains("EndFlange")
		or node_name.contains("LowerFootCradle")
		or node_name.contains("LowerCradle")
		or node_name.contains("SkirtGusset")
		or node_name.contains("BearingPedestal")
		or node_name.contains("ShaftGland")
		or node_name.contains("Trunnion")
		or node_name.contains("ValveBody")
		or node_name.contains("SteamChest_Body")
		or node_name.contains("Skid_BasePlate")
		or node_name.contains("Skid_SideBeam")
		or node_name.contains("Skid_EndChannel")
	):
		return _mat_cast_iron
	if surf_mat_name != "":
		return _resolve_pbr_slot(surf_mat_name)
	return null


func _resolve_pbr_slot(mat_name: String) -> Material:
	if mat_name.contains("louver_recess"):
		return _mat_louver_recess
	if mat_name.contains("soviet_dark_olive"):
		return _mat_soviet_dark_olive
	if mat_name.contains("soviet_olive"):
		return _mat_soviet_olive
	if mat_name.contains("cast_iron"):
		return _mat_cast_iron
	if mat_name.contains("dark_steel"):
		return _mat_dark_steel
	if mat_name.contains("polished_steel"):
		return _mat_polished_steel
	if mat_name.contains("thermal_foil"):
		return _mat_thermal_foil
	if mat_name.contains("copper_bus"):
		return _mat_copper_bus
	if mat_name.contains("brass"):
		return _mat_brass
	if mat_name.contains("ceramic"):
		return _mat_ceramic
	if mat_name.contains("alarm_red"):
		return _mat_alarm_red
	if mat_name.contains("hazard_yellow"):
		return _mat_hazard_yellow
	if mat_name.contains("aluminum_plaque"):
		return _mat_aluminum_plaque
	if mat_name.contains("bakelite"):
		return _mat_bakelite
	return _mat_dark_steel


func _build_multimesh_hex_bolts() -> void:
	var bolts_root: Node3D = Node3D.new()
	bolts_root.name = "M36HexBoltFasteners"
	_skid_root.add_child(bolts_root)

	var hex_xf: Array[Transform3D] = []
	var anchor_xf: Array[Transform3D] = []

	# 1. Arched Steam Turbine Horizontal Split-Flange M36 Hex-Bolt Rows (X = ±0.92, Y = 1.095)
	for side_s: float in [-1.0, 1.0]:
		var bx: float = side_s * 0.92
		for i: int in range(10):
			var bz: float = lerpf(-2.06, -0.44, float(i) / 9.0)
			if side_s > 0.0 and absf(bz + 0.85) < 0.25:
				continue
			hex_xf.append(Transform3D(Basis.IDENTITY, Vector3(bx, 1.11, bz)))

	# 2. Gearbox Mid-Flange Bolts (X = ±0.48, Y = 1.06)
	for side_s: float in [-1.0, 1.0]:
		for i: int in range(4):
			var gz: float = lerpf(-0.02, 0.54, float(i) / 3.0)
			hex_xf.append(Transform3D(Basis.IDENTITY, Vector3(side_s * 0.48, 1.065, gz)))

	# 3. Variant-specific Bolted Flange Ring (avoids overlapping SteamPipeGallery3D's 16-bolt ring at the steam admission flange!)
	if skid_variant == SkidVariant.PTN_FEEDWATER_PUMP:
		# 12-Bolt Ring on PTN Volute Discharge Flange at (0.0, 1.62, +1.55)
		for i: int in range(12):
			var a: float = TAU * float(i) / 12.0
			hex_xf.append(Transform3D(Basis.IDENTITY, Vector3(cos(a) * 0.195, 1.625, 1.55 + sin(a) * 0.195)))
	else:
		# 12-Bolt Ring on TG-SN Fore Stator End-Shield Flange at (0.0, 1.00, +2.18)
		var rot_z: Basis = Basis(Vector3.RIGHT, PI * 0.5)
		for i: int in range(12):
			var a: float = TAU * float(i) / 12.0
			hex_xf.append(Transform3D(rot_z, Vector3(cos(a) * 0.725, 1.00 + sin(a) * 0.725, 2.20)))

	# 4. Skid Bedplate Anchor Lugs Brass Hold-Down Studs (10 lugs along X = ±1.14)
	for side_s: float in [-1.0, 1.0]:
		for li: int in range(5):
			var lz: float = -2.40 + float(li) * 1.20
			anchor_xf.append(Transform3D(Basis.IDENTITY, Vector3(side_s * 1.14, 0.065, lz)))

	_spawn_mm_cyls(bolts_root, "SplitFlangeM36BoltsMM", 0.026, 0.065, hex_xf, _mat_polished_steel, 6)
	_spawn_mm_cyls(bolts_root, "SkidAnchorStudsMM", 0.028, 0.075, anchor_xf, _mat_brass, 6)
	_bolt_count = hex_xf.size() + anchor_xf.size()


func _build_riveted_nameplates() -> void:
	var plates: Node3D = Node3D.new()
	plates.name = "RivetedNameplateLabels"
	_skid_root.add_child(plates)

	var kremlin: Font = _get_kremlin_font()
	var cyrillic: Font = _get_cyrillic_font()

	# 1. Fore Pedestal Nameplate (flush 4mm proud of Fore_PlaqueAlumPlate at Z = +2.745!)
	var fore_top: Label3D = Label3D.new()
	fore_top.name = "ForePlaqueKremlin"
	fore_top.text = unit_code_latin
	fore_top.font = kremlin
	fore_top.font_size = 44
	fore_top.pixel_size = 0.00108
	fore_top.modulate = Sector84Types.COLOR_BAKELITE_BLACK
	fore_top.outline_size = 0
	fore_top.position = Vector3(0.0, 0.65, 2.749)
	plates.add_child(fore_top)

	var fore_cyr: Label3D = Label3D.new()
	fore_cyr.name = "ForePlaqueCyrillic"
	fore_cyr.text = unit_title_cyrillic
	fore_cyr.font = cyrillic
	fore_cyr.font_size = 38
	fore_cyr.pixel_size = 0.00102
	fore_cyr.modulate = Color("#141414")
	fore_cyr.outline_size = 0
	fore_cyr.position = Vector3(0.0, 0.56, 2.749)
	plates.add_child(fore_cyr)

	var fore_spec: Label3D = Label3D.new()
	fore_spec.name = "ForePlaqueSpec"
	fore_spec.text = unit_spec_cyrillic
	fore_spec.font = cyrillic
	fore_spec.font_size = 26
	fore_spec.pixel_size = 0.00088
	fore_spec.modulate = Color("#23332b")
	fore_spec.outline_size = 0
	fore_spec.position = Vector3(0.0, 0.47, 2.749)
	plates.add_child(fore_spec)

	# 2. West-Flank Side Nameplate (flush 4mm proud of Turb_WestPlaqueAlum at X = -0.905 -> faces Central Aisle!)
	var side_top: Label3D = Label3D.new()
	side_top.name = "WestPlaqueKremlin"
	side_top.text = unit_code_latin
	side_top.font = kremlin
	side_top.font_size = 36
	side_top.pixel_size = 0.00095
	side_top.modulate = Sector84Types.COLOR_BAKELITE_BLACK
	side_top.outline_size = 0
	side_top.position = Vector3(-0.909, 0.68, -1.25)
	side_top.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	plates.add_child(side_top)

	var side_cyr: Label3D = Label3D.new()
	side_cyr.name = "WestPlaqueCyrillic"
	side_cyr.text = side_plaque_short
	side_cyr.font = cyrillic
	side_cyr.font_size = 34
	side_cyr.pixel_size = 0.00095
	side_cyr.modulate = Color("#141414")
	side_cyr.outline_size = 0
	side_cyr.position = Vector3(-0.909, 0.56, -1.25)
	side_cyr.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	plates.add_child(side_cyr)

	# 3. East-Flank Side Nameplate for TG-SN variant (flush 4mm proud of Gen6kV_EastPlaqueAlum at X = +0.820!)
	if skid_variant == SkidVariant.TGSN_HOUSE_GENERATOR:
		var east_top: Label3D = Label3D.new()
		east_top.name = "EastPlaqueKremlin"
		east_top.text = unit_code_latin
		east_top.font = kremlin
		east_top.font_size = 34
		east_top.pixel_size = 0.00092
		east_top.modulate = Sector84Types.COLOR_BAKELITE_BLACK
		east_top.outline_size = 0
		east_top.position = Vector3(0.824, 0.62, 1.53)
		east_top.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		plates.add_child(east_top)

		var east_cyr: Label3D = Label3D.new()
		east_cyr.name = "EastPlaqueCyrillic"
		east_cyr.text = side_plaque_short
		east_cyr.font = cyrillic
		east_cyr.font_size = 32
		east_cyr.pixel_size = 0.00092
		east_cyr.modulate = Color("#141414")
		east_cyr.outline_size = 0
		east_cyr.position = Vector3(0.824, 0.50, 1.53)
		east_cyr.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		plates.add_child(east_cyr)


func _build_local_gauge_stand() -> void:
	var stand: Node3D = Node3D.new()
	stand.name = "LocalAnalogGaugeStand"
	var sx: float = gauge_stand_side * 1.03
	stand.position = Vector3(sx, 0.0, 1.75)
	_skid_root.add_child(stand)

	# Grounded cast-iron base flange sitting flush ON TOP of Skid_SideBeam (Y = 0.18!) + vertical manifold pipe
	_add_cyl(stand, "GaugeBaseFlange", 0.085, 0.040, Vector3(0.0, 0.200, 0.0), _mat_cast_iron, Vector3.ZERO, 14)
	_add_cyl(stand, "GaugeRiserPipe", 0.032, 1.54, Vector3(0.0, 0.99, 0.0), _mat_dark_steel, Vector3.ZERO, 12)
	_add_cyl(stand, "GaugeTopCap", 0.045, 0.04, Vector3(0.0, 1.76, 0.0), _mat_cast_iron, Vector3.ZERO, 12)
	# Impulse brass line tying stand 100% flush into Pump_LowerFootCradle (X=±0.68) or Gen6kV_LowerCradle (X=±0.76)!
	var cradle_wall_x: float = 0.68 if skid_variant == SkidVariant.PTN_FEEDWATER_PUMP else 0.76
	var tie_dx: float = (gauge_stand_side * cradle_wall_x) - sx
	_add_cyl(stand, "GaugeImpulsePipe", 0.016, absf(tie_dx), Vector3(tie_dx * 0.5, 0.36, 0.0), _mat_brass, Vector3(0.0, 0.0, 90.0), 8)
	_add_cyl(stand, "GaugeImpulseCollar", 0.036, 0.032, Vector3(tie_dx + gauge_stand_side * 0.012, 0.36, 0.0), _mat_cast_iron, Vector3(0.0, 0.0, 90.0), 10)

	# Angled Soviet dark-olive steel backing plate holding 2 Nearest-Filtered (#e6dec3) cylindrical gauges
	var panel: Node3D = Node3D.new()
	panel.name = "GaugePanelHead"
	panel.position = Vector3(0.0, 1.38, 0.0)
	# Angle cleanly toward South-Aisle operator approach!
	panel.rotation_degrees = Vector3(0.0, -32.0 if gauge_stand_side < 0.0 else 32.0, 0.0)
	stand.add_child(panel)

	_add_box(panel, "GaugeBackingPlate", Vector3(0.38, 0.64, 0.048), Vector3.ZERO, _mat_soviet_dark_olive)
	_add_box(panel, "GaugeBorderTop", Vector3(0.40, 0.028, 0.06), Vector3(0.0, 0.32, 0.0), _mat_hazard_yellow)
	_add_box(panel, "GaugeBorderBot", Vector3(0.40, 0.028, 0.06), Vector3(0.0, -0.32, 0.0), _mat_hazard_yellow)

	var second_title: String = "STEAM" if skid_variant == SkidVariant.PTN_FEEDWATER_PUMP else "STATOR"
	var second_unit: String = "МПа" if skid_variant == SkidVariant.PTN_FEEDWATER_PUMP else "кВ"
	var second_kind: String = "press" if skid_variant == SkidVariant.PTN_FEEDWATER_PUMP else "kv6"

	_build_cylindrical_gauge(panel, "Gauge_RPM", Vector3(0.0, 0.145, 0.026), "RPM", "ОБ/МИН", "rpm", 0.66, 0.80)
	_build_cylindrical_gauge(panel, "Gauge_Load", Vector3(0.0, -0.145, 0.026), second_title, second_unit, second_kind, 0.58, 0.76)


func _build_cylindrical_gauge(
	parent: Node3D,
	gauge_name: String,
	local_pos: Vector3,
	title: String,
	unit_text: String,
	kind: String,
	base_frac: float,
	red_start: float
) -> void:
	var g: Node3D = Node3D.new()
	g.name = gauge_name
	g.position = local_pos
	parent.add_child(g)

	_add_cyl(g, "Drum", 0.102, 0.048, Vector3(0.0, 0.0, 0.024), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 20)
	var bezel: MeshInstance3D = MeshInstance3D.new()
	bezel.name = "BrassBezel"
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = 0.088
	tm.outer_radius = 0.108
	tm.rings = 20
	tm.ring_segments = 8
	bezel.mesh = tm
	bezel.material_override = _mat_brass
	bezel.position = Vector3(0.0, 0.0, 0.056)
	bezel.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	g.add_child(bezel)

	var dial_tex: ImageTexture = _generate_nearest_dial_tex(red_start)
	var dial_mat: StandardMaterial3D = StandardMaterial3D.new()
	dial_mat.albedo_texture = dial_tex
	dial_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	dial_mat.roughness = 0.72
	dial_mat.metallic = 0.02
	dial_mat.emission_enabled = true
	dial_mat.emission_texture = dial_tex
	dial_mat.emission = Color("#dcd2b4")
	dial_mat.emission_energy_multiplier = 0.22

	var dial_mi: MeshInstance3D = MeshInstance3D.new()
	dial_mi.name = "NearestDialFace"
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(0.176, 0.176)
	dial_mi.mesh = pm
	dial_mi.material_override = dial_mat
	dial_mi.position = Vector3(0.0, 0.0, 0.050)
	dial_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	g.add_child(dial_mi)

	var unit_lbl: Label3D = Label3D.new()
	unit_lbl.name = "DialScaleMark"
	unit_lbl.text = "%s\n%s" % [title, unit_text]
	unit_lbl.font = _get_cyrillic_font()
	unit_lbl.font_size = 18
	unit_lbl.pixel_size = 0.00068
	unit_lbl.modulate = Color("#141414")
	unit_lbl.outline_size = 0
	unit_lbl.position = Vector3(0.0, -0.038, 0.053)
	g.add_child(unit_lbl)

	var needle_pivot: Node3D = Node3D.new()
	needle_pivot.name = "NeedlePivot"
	needle_pivot.position = Vector3(0.0, 0.0, 0.058)
	g.add_child(needle_pivot)

	_add_box(needle_pivot, "Blade", Vector3(0.009, 0.076, 0.004), Vector3(0.0, 0.028, 0.0), _mat_bakelite)
	_add_box(needle_pivot, "Tail", Vector3(0.014, 0.022, 0.004), Vector3(0.0, -0.014, 0.0), _mat_alarm_red)
	_add_cyl(needle_pivot, "HubPin", 0.012, 0.008, Vector3(0.0, 0.0, 0.002), _mat_brass, Vector3(90.0, 0.0, 0.0), 8)

	_add_cyl(g, "GlassCover", 0.088, 0.003, Vector3(0.0, 0.0, 0.066), _mat_gauge_glass, Vector3(90.0, 0.0, 0.0), 18)

	_disable_shadows_recursive(needle_pivot)
	_gauge_needles.append({
		"pivot": needle_pivot,
		"kind": kind,
		"base_frac": base_frac,
	})


func _generate_nearest_dial_tex(red_start_frac: float) -> ImageTexture:
	var cache_key: int = int(roundf(red_start_frac * 1000.0))
	if _dial_tex_cache.has(cache_key):
		var cached: ImageTexture = _dial_tex_cache[cache_key] as ImageTexture
		if cached != null:
			return cached
	var size: int = 96
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var paper: Color = Sector84Types.COLOR_TRACTOR_PAPER
	var edge: Color = Color("#cfc5a4")
	var ink: Color = Sector84Types.COLOR_BAKELITE_BLACK
	var red_arc: Color = Sector84Types.COLOR_ALARM_RED
	var green_arc: Color = Color("#2d5e42")
	var c: float = float(size) * 0.5
	var outer_r: float = float(size) * 0.47

	for y: int in range(size):
		for x: int in range(size):
			var dx: float = float(x) + 0.5 - c
			var dy: float = float(y) + 0.5 - c
			var dist: float = sqrt(dx * dx + dy * dy)
			if dist > outer_r:
				img.set_pixel(x, y, ink)
				continue
			var col: Color = edge if dist > outer_r * 0.88 else paper
			if dist > outer_r * 0.92:
				col = ink
			else:
				var ang_deg: float = rad_to_deg(atan2(dx, -dy))
				if ang_deg >= -125.0 and ang_deg <= 125.0:
					var frac: float = (ang_deg + 125.0) / 250.0
					if dist >= outer_r * 0.66 and dist <= outer_r * 0.77:
						if frac >= red_start_frac:
							col = red_arc
						elif frac >= 0.25 and frac <= 0.68:
							col = green_arc
					var maj_step: float = 250.0 / 10.0
					var min_step: float = 250.0 / 30.0
					var rem_maj: float = absf(fmod(ang_deg + 125.0 + maj_step * 0.5, maj_step) - maj_step * 0.5)
					var rem_min: float = absf(fmod(ang_deg + 125.0 + min_step * 0.5, min_step) - min_step * 0.5)
					if rem_maj < 2.2 and dist >= outer_r * 0.60 and dist <= outer_r * 0.90:
						col = ink
					elif rem_min < 1.2 and dist >= outer_r * 0.74 and dist <= outer_r * 0.90:
						col = ink
			if dist < 3.5:
				col = ink
			img.set_pixel(x, y, col)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_dial_tex_cache[cache_key] = tex
	return tex


func _build_caged_red_beacon() -> void:
	var beacon: Node3D = Node3D.new()
	beacon.name = "CagedRedWarningBeacon"
	beacon.position = Vector3(0.0, 1.88, -1.25)
	_skid_root.add_child(beacon)

	var cad_scene: PackedScene = load(PATH_BEACON_CAD_GLB) as PackedScene
	if cad_scene != null:
		var inst: Node3D = cad_scene.instantiate() as Node3D
		inst.name = "CagedBeaconCAD"
		inst.scale = Vector3(0.72, 0.72, 0.72)
		beacon.add_child(inst)
		_apply_cad_material_slots(inst, {
			"cast_iron": _mat_cast_iron,
			"forged_steel": _mat_dark_steel,
			"chrome_bezel": _mat_polished_steel,
			"brass": _mat_brass,
			"bakelite": _mat_bakelite,
			"fresnel_glass": _mat_fresnel_glass,
			"beacon_core": _mat_beacon_core,
		})
		_disable_shadow_on_slot(inst, "fresnel")
		_disable_shadow_on_slot(inst, "beacon_core")
		_beacon_rotor = inst.find_child("BeaconRotor", true, false) as Node3D
		if _beacon_rotor != null:
			_disable_shadows_recursive(_beacon_rotor)

	if _beacon_rotor == null:
		_beacon_rotor = Node3D.new()
		_beacon_rotor.name = "BeaconRotorFallback"
		_beacon_rotor.position = Vector3(0.0, 0.27, 0.0)
		beacon.add_child(_beacon_rotor)
	_beacon_rotor.rotation_degrees = Vector3(0.0, rpm_phase_offset * 57.3, 0.0)

	# Sweeping volumetric crimson beam slicing through adjacent steam relief plumes!
	var sweep_spot: SpotLight3D = SpotLight3D.new()
	sweep_spot.name = "AuxCrimsonBeaconSweepSpot"
	sweep_spot.light_color = Sector84Types.COLOR_ALARM_RED
	sweep_spot.light_energy = 4.5
	sweep_spot.spot_range = 10.5
	sweep_spot.spot_angle = 22.0
	sweep_spot.spot_attenuation = 1.65
	sweep_spot.light_specular = 1.8
	sweep_spot.light_volumetric_fog_energy = 0.32
	sweep_spot.shadow_enabled = false
	sweep_spot.distance_fade_enabled = false
	sweep_spot.rotation_degrees = Vector3(14.0, 0.0, 0.0)
	_beacon_rotor.add_child(sweep_spot)
	_beacon_sweep_spot = sweep_spot

	_beacon_light = OmniLight3D.new()
	_beacon_light.name = "AuxCrimsonBeaconLight"
	_beacon_light.position = Vector3(0.0, 0.36, 0.0)
	_beacon_light.light_color = Sector84Types.COLOR_ALARM_RED
	_beacon_light.light_energy = 1.8
	_beacon_light.omni_range = 3.8
	_beacon_light.omni_attenuation = 2.25
	_beacon_light.light_specular = 2.2
	_beacon_light.shadow_enabled = false
	_beacon_light.distance_fade_enabled = false
	beacon.add_child(_beacon_light)


func _build_analytical_jolt_proxies(base_y: float) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "AuxTurbineCollisionProxies"
	body.collision_layer = 1  # Layer 1 = World
	body.collision_mask = 0
	add_child(body)

	if include_concrete_plinth:
		_add_jolt_box(body, "ConcretePlinthProxy", Vector3(PLINTH_WIDTH, PLINTH_HEIGHT, PLINTH_LENGTH), Vector3(0.0, PLINTH_HEIGHT * 0.5, 0.0))

	_add_jolt_box(body, "SkidBedplateProxy", Vector3(2.36, 0.20, 5.72), Vector3(0.0, base_y + 0.10, 0.0))
	_add_jolt_box(body, "SteamTurbineCasingProxy", Vector3(1.98, 1.72, 2.05), Vector3(0.0, base_y + 1.04, -1.25))
	_add_jolt_box(body, "GearboxOilCoolerProxy", Vector3(1.88, 1.48, 1.10), Vector3(-0.15, base_y + 0.92, 0.28))
	_add_jolt_cyl(body, "DrivenMachineCylProxy", 0.80, 1.68, Vector3(0.0, base_y + 1.00, 1.58), Vector3(90.0, 0.0, 0.0))
	_add_jolt_box(body, "GaugeStandProxy", Vector3(0.42, 1.76, 0.42), Vector3(gauge_stand_side * 1.06, base_y + 0.88, 1.75))
	_add_jolt_box(body, "SafetyRailWestProxy", Vector3(0.10, 1.05, 5.70), Vector3(-1.18, base_y + 0.525, 0.0))
	_add_jolt_box(body, "SafetyRailEastProxy", Vector3(0.10, 1.05, 5.70), Vector3(1.18, base_y + 0.525, 0.0))
	_add_jolt_box(body, "SafetyRailAftProxy", Vector3(2.40, 1.05, 0.10), Vector3(0.0, base_y + 0.525, -2.84))


func _add_jolt_box(body: StaticBody3D, proxy_name: String, size: Vector3, pos: Vector3) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = proxy_name
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position = pos
	body.add_child(cs)
	_proxy_count += 1


func _add_jolt_cyl(body: StaticBody3D, proxy_name: String, radius: float, height: float, pos: Vector3, rot_deg: Vector3) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = proxy_name
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	cs.shape = shape
	cs.position = pos
	cs.rotation_degrees = rot_deg
	body.add_child(cs)
	_proxy_count += 1


func _add_box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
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


func _add_cyl(
	parent: Node3D,
	node_name: String,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	radial_segments: int = 16
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = radial_segments
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _spawn_mm_cyls(
	parent: Node3D,
	mm_name: String,
	radius: float,
	height: float,
	transforms: Array[Transform3D],
	mat: Material,
	radial_segments: int = 6
) -> MultiMeshInstance3D:
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = radial_segments
	mm.mesh = cm
	mm.instance_count = transforms.size()
	for i: int in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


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


func _disable_shadow_on_slot(node: Node, slot_substr: String) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		var hit: bool = mi.name.to_lower().contains(slot_substr)
		if not hit and mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				if smat != null and smat.resource_name.to_lower().contains(slot_substr):
					hit = true
					break
		if hit:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_shadow_on_slot(ch, slot_substr)


func _disable_shadows_recursive(node: Node) -> void:
	if node == null:
		return
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_shadows_recursive(ch)
