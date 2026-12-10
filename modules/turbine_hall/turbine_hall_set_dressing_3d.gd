@tool
class_name TurbineHallSetDressing3D
extends Node3D

## Lived-In Sector 84 RBMK-1000 Turbine Hall Industrial Set-Dressing Assemblies.
## Strictly grounded, zero Z-fighting, zero wall/equipment clipping, Poly Haven PBR textures,
## SurfaceTool swept curves/tubes, MultiMeshInstance3D bolt & rung batching, and
## 100% analytical Jolt BoxShape3D / CylinderShape3D collision proxies on Layer 1 (zero trimesh!).
##
## Assemblies:
##   1. Weathered Bolted Crimson Soviet Safety Banner + Twin Gooseneck Spotlights (North Wall)
##   2. Overhead Bridge Crane Catenary Festoon Cables & Hanging Push-Button Pendant
##   3. Wall-Mounted Perforated Galvanized Cable Trays + HV Switchgear Drop Branch
##   4. Grounded Maintenance Clutter (2x 200L Lube Drums, Mechanic's Cart, Wall Coiled Hose)

const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_METAL_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_METAL_PLATE_MAT: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02.tres"
const PATH_RUSTY_METAL_MAT: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet.tres"
const PATH_CORRUGATED_MAT: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02.tres"

const PATH_METAL_NOR_GL: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_METAL_ROUGH: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_rough_2k.png"
const PATH_METAL_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR_GL: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_SHEET_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_SHEET_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_SHEET_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_CORR_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_CORR_NOR_GL: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_CORR_ROUGH: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_rough_2k.png"

const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const HALL_HALF_W: float = 12.0
const HALL_Z_NORTH: float = -30.0

var _mat_crimson_enamel: Material
var _mat_crimson_seam: StandardMaterial3D
var _mat_dark_iron: Material
var _mat_rusted_steel: StandardMaterial3D
var _mat_lamp_shade_green: StandardMaterial3D
var _mat_lamp_bulb: StandardMaterial3D
var _mat_galvanized_steel: Material
var _mat_rubber_black: StandardMaterial3D
var _mat_conduit_ochre: StandardMaterial3D
var _mat_hazard_yellow: Material
var _mat_alarm_red: Material
var _mat_soviet_olive: Material
var _mat_drum_blue: Material
var _mat_brass: StandardMaterial3D
var _mat_copper: StandardMaterial3D
var _mat_porcelain_white: StandardMaterial3D
var _mat_forged_steel: Material
var _mat_wood_cradle: StandardMaterial3D
var _mat_oil_slick: StandardMaterial3D

var _cyrillic_font: SystemFont
var _kremlin_font: Font

var _collision_body: StaticBody3D
var _proxy_count: int = 0
var _bolt_count: int = 0
var _bolt_transforms: Array[Transform3D] = []
var _brass_bolt_transforms: Array[Transform3D] = []
var _procedural_textures: Array[ImageTexture] = []
var _owned_quad_mats: Array[StandardMaterial3D] = []


func _exit_tree() -> void:
	for qm: StandardMaterial3D in _owned_quad_mats:
		if qm != null:
			qm.albedo_texture = null
			qm.emission_texture = null
	_owned_quad_mats.clear()
	_procedural_textures.clear()


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()

	_proxy_count = 0
	_bolt_count = 0
	_bolt_transforms.clear()
	_brass_bolt_transforms.clear()

	_init_materials()
	_setup_collision_root()

	_build_north_safety_banner_and_lamps()
	_build_bridge_crane_festoon_and_pendant()
	_build_wall_cable_trays_and_hv_drop()
	_build_grounded_maintenance_clutter()
	_flush_batched_hex_bolts()


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_bolt_instance_count() -> int:
	return _bolt_count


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
	oil_str: float = 0.84,
	soot_str: float = 0.62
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
	mat.set_shader_parameter("normal_strength", 2.0)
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
	kick_y_max: float = 0.55,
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


func _init_materials() -> void:
	var enamel_shader: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var weathered_shader: Shader = load(PATH_WEATHERED_METAL_SHADER) as Shader
	var base_dark: StandardMaterial3D = load(PATH_METAL_PLATE_MAT) as StandardMaterial3D
	var base_rust: StandardMaterial3D = load(PATH_RUSTY_METAL_MAT) as StandardMaterial3D

	var metal_nor: Texture2D = load(PATH_METAL_NOR_GL) as Texture2D
	var metal_rough: Texture2D = load(PATH_METAL_ROUGH) as Texture2D
	var metal_arm: Texture2D = load(PATH_METAL_ARM) as Texture2D
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR_GL) as Texture2D
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D
	var green_nor: Texture2D = load(PATH_GREEN_NOR_GL) as Texture2D
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D
	var rusty_sheet_diff: Texture2D = load(PATH_RUSTY_SHEET_DIFF) as Texture2D
	var rusty_sheet_nor: Texture2D = load(PATH_RUSTY_SHEET_NOR_GL) as Texture2D
	var rusty_sheet_arm: Texture2D = load(PATH_RUSTY_SHEET_ARM) as Texture2D
	var corr_diff: Texture2D = load(PATH_CORR_DIFF) as Texture2D
	var corr_nor: Texture2D = load(PATH_CORR_NOR_GL) as Texture2D
	var corr_rough: Texture2D = load(PATH_CORR_ROUGH) as Texture2D

	# Peeling weathered crimson sheet-metal propaganda banner
	_mat_crimson_enamel = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_sheet_diff, "#521513", 0.66, 0.14, 0.68, 0.62, 6.5, 9.0, 0.55, 0.62)

	_mat_crimson_seam = base_dark.duplicate() as StandardMaterial3D
	_mat_crimson_seam.uv1_triplanar = true
	_mat_crimson_seam.uv1_world_triplanar = true
	_mat_crimson_seam.uv1_scale = Vector3(0.45, 0.45, 0.45)
	_mat_crimson_seam.albedo_texture = null
	_mat_crimson_seam.albedo_color = Color("#46110f")
	_mat_crimson_seam.metallic = 0.22
	_mat_crimson_seam.roughness = 0.72
	_mat_crimson_seam.roughness_texture = metal_rough
	_mat_crimson_seam.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	_mat_crimson_seam.normal_enabled = true
	_mat_crimson_seam.normal_texture = metal_nor
	_mat_crimson_seam.normal_scale = 0.90

	# Pitted, rust-crusted & grease-caked cast brackets & iron frames (wear_mode = 3)
	_mat_dark_iron = _make_weathered_metal_mat(weathered_shader, 3, "#1c2024", "#5a2815", 0.95, 1.75, 0.54, 0.80, 0.84, rusty_sheet_diff, rusty_sheet_nor, rusty_sheet_arm, 0.55, 4.0)

	# Rusted steel gusset brackets & weathered drip tray (rusty_metal_04)
	_mat_rusted_steel = base_rust.duplicate() as StandardMaterial3D
	_mat_rusted_steel.uv1_triplanar = true
	_mat_rusted_steel.uv1_world_triplanar = true
	_mat_rusted_steel.uv1_scale = Vector3(1.10, 1.10, 1.10)
	_mat_rusted_steel.albedo_texture = rusty_diff
	_mat_rusted_steel.albedo_color = Color("#825a48")
	_mat_rusted_steel.metallic = 0.56
	_mat_rusted_steel.metallic_texture = null
	_mat_rusted_steel.roughness = 0.80
	_mat_rusted_steel.normal_enabled = true
	_mat_rusted_steel.normal_texture = rusty_nor
	_mat_rusted_steel.normal_scale = 1.15

	# Gooseneck enamel lamp shade (deep Soviet industrial green-iron)
	_mat_lamp_shade_green = base_dark.duplicate() as StandardMaterial3D
	_mat_lamp_shade_green.uv1_triplanar = true
	_mat_lamp_shade_green.uv1_world_triplanar = true
	_mat_lamp_shade_green.uv1_scale = Vector3(1.10, 1.10, 1.10)
	_mat_lamp_shade_green.albedo_texture = null
	_mat_lamp_shade_green.albedo_color = Color("#24382d")
	_mat_lamp_shade_green.metallic = 0.28
	_mat_lamp_shade_green.metallic_texture = null
	_mat_lamp_shade_green.roughness = 0.36
	_mat_lamp_shade_green.normal_texture = metal_nor
	_mat_lamp_shade_green.normal_scale = 0.45

	# Muted warm tungsten gooseneck bulb (emission_energy_multiplier <= 0.85 -> zero bloom blowout)
	_mat_lamp_bulb = StandardMaterial3D.new()
	_mat_lamp_bulb.albedo_color = Color("#ffbe6b")
	_mat_lamp_bulb.roughness = 0.24
	_mat_lamp_bulb.emission_enabled = true
	_mat_lamp_bulb.emission = Color("#ffbe6b")
	_mat_lamp_bulb.emission_energy_multiplier = 0.80

	# Weathered & soot-stained galvanized steel cable trays
	_mat_galvanized_steel = _make_weathered_metal_mat(weathered_shader, 2, "#788086", "#161718", 1.15, 0.85, 0.46, 0.78, 0.72, corr_diff, corr_nor, corr_rough, 0.55, 4.0)

	# Matte #141414 rubber (cables, coiled pendant cord, tires, hose, bumper boot)
	_mat_rubber_black = StandardMaterial3D.new()
	_mat_rubber_black.albedo_color = Color("#141414")
	_mat_rubber_black.roughness = 0.86
	_mat_rubber_black.metallic = 0.04

	# Weathered ochre conduit sleeve
	_mat_conduit_ochre = StandardMaterial3D.new()
	_mat_conduit_ochre.albedo_color = Color("#6a502c")
	_mat_conduit_ochre.roughness = 0.80
	_mat_conduit_ochre.metallic = 0.06
	_mat_conduit_ochre.normal_enabled = true
	_mat_conduit_ochre.normal_texture = metal_nor
	_mat_conduit_ochre.normal_scale = 0.35

	# Hand-worn ochre crane pendant (#9e6e14), crimson valves (#6b1d17), battered olive & blue 200L oil drums
	_mat_hazard_yellow = _make_weathered_metal_mat(weathered_shader, 0, "#9e6e14", "#3c1e15", 1.4, 1.15, 0.56, 0.16, 0.82, green_diff, green_nor, green_arm, 0.55, 4.0)
	_mat_alarm_red = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_sheet_diff, "#6b1d17", 0.44, 0.22, 0.72, 0.60, 0.0, 2.5, 0.78, 0.60)
	_mat_soviet_olive = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_sheet_diff, "#31422e", 0.44, 0.24, 0.76, 0.72, 0.0, 1.6, 0.88, 0.64)
	_mat_drum_blue = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_sheet_diff, "#2a3740", 0.48, 0.28, 0.78, 0.74, 0.0, 1.4, 0.90, 0.64)

	# Heavily aged grimy brass (bung plugs, glands, oil can, hose valve/nozzle)
	_mat_brass = base_dark.duplicate() as StandardMaterial3D
	_mat_brass.uv1_triplanar = true
	_mat_brass.uv1_world_triplanar = true
	_mat_brass.uv1_scale = Vector3(1.5, 1.5, 1.5)
	_mat_brass.albedo_texture = null
	_mat_brass.albedo_color = Color("#88662a")
	_mat_brass.metallic = 0.80
	_mat_brass.metallic_texture = null
	_mat_brass.roughness = 0.48
	_mat_brass.roughness_texture = rusty_sheet_arm
	_mat_brass.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	_mat_brass.normal_texture = rusty_sheet_nor
	_mat_brass.normal_scale = 0.95

	# Copper fuse ferrule caps
	_mat_copper = StandardMaterial3D.new()
	_mat_copper.albedo_color = Color("#d47038")
	_mat_copper.metallic = 0.94
	_mat_copper.roughness = 0.24

	# White glazed porcelain HV cartridge fuses (ПК-6)
	_mat_porcelain_white = StandardMaterial3D.new()
	_mat_porcelain_white.albedo_color = Color("#ede9de")
	_mat_porcelain_white.roughness = 0.14
	_mat_porcelain_white.metallic = 0.04
	_mat_porcelain_white.clearcoat_enabled = true
	_mat_porcelain_white.clearcoat = 0.88
	_mat_porcelain_white.clearcoat_roughness = 0.10

	# Pitted, rust-crusted forged steel (wrenches, caster forks, crane trolley, strain cable)
	_mat_forged_steel = _make_weathered_metal_mat(weathered_shader, 3, "#32383e", "#5a2815", 1.2, 1.65, 0.46, 0.84, 0.82, rusty_sheet_diff, rusty_sheet_nor, rusty_sheet_arm, 0.55, 4.0)

	# Dark oiled wood cradle for HV fuses
	_mat_wood_cradle = StandardMaterial3D.new()
	_mat_wood_cradle.albedo_color = Color("#4b3624")
	_mat_wood_cradle.roughness = 0.78
	_mat_wood_cradle.metallic = 0.02
	_mat_wood_cradle.normal_enabled = true
	_mat_wood_cradle.normal_texture = metal_nor
	_mat_wood_cradle.normal_scale = 0.25

	# Glossy dark oil film inside drip pan
	_mat_oil_slick = StandardMaterial3D.new()
	_mat_oil_slick.albedo_color = Color("#10120d")
	_mat_oil_slick.roughness = 0.08
	_mat_oil_slick.metallic = 0.12


func _setup_collision_root() -> void:
	_collision_body = StaticBody3D.new()
	_collision_body.name = "SetDressingCollisionProxies"
	_collision_body.collision_layer = 1
	_collision_body.collision_mask = 0
	add_child(_collision_body)


func _add_box_proxy(
	proxy_name: String,
	size: Vector3,
	pos: Vector3,
	rot_deg: Vector3 = Vector3.ZERO
) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = proxy_name
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position = pos
	cs.rotation_degrees = rot_deg
	_collision_body.add_child(cs)
	_proxy_count += 1


func _add_cyl_proxy(
	proxy_name: String,
	radius: float,
	height: float,
	pos: Vector3,
	rot_deg: Vector3 = Vector3.ZERO
) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = proxy_name
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	cs.shape = shape
	cs.position = pos
	cs.rotation_degrees = rot_deg
	_collision_body.add_child(cs)
	_proxy_count += 1


# ==============================================================================
# 1. WEATHERED BOLTED CRIMSON SOVIET SAFETY BANNER & TWIN GOOSENECK LAMPS
# ==============================================================================
func _build_north_safety_banner_and_lamps() -> void:
	var root: Node3D = Node3D.new()
	root.name = "NorthSafetyBannerAssembly"
	add_child(root)

	# Centered at X = 0.0, Y = 7.60. Front crimson face sits at Z = -29.81 so it sits
	# cleanly proud of NorthSectorPlaque* (Z_max = -29.83) while its 4 rusted gusset
	# brackets anchor flush into the North concrete wall at Z = -30.00!
	const SIGN_W: float = 9.80
	const SIGN_H: float = 1.55
	const SIGN_D: float = 0.08
	const SIGN_Y: float = 7.60
	const SIGN_CENTER_Z: float = -29.85
	const SIGN_FRONT_Z: float = SIGN_CENTER_Z + SIGN_D * 0.5  # -29.81
	const SIGN_BACK_Z: float = SIGN_CENTER_Z - SIGN_D * 0.5   # -29.89

	# Main crimson enamel sheet-metal backing panel
	_add_mesh_box(
		root,
		"BannerCrimsonPlate",
		Vector3(SIGN_W - 0.12, SIGN_H - 0.10, SIGN_D - 0.02),
		Vector3(0.0, SIGN_Y, SIGN_FRONT_Z - 0.03),
		_mat_crimson_enamel
	)

	# 4 Vertical sheet-metal lap-seam strips (0.003m proud of crimson face, behind 0.006m text)
	var seam_xs: Array[float] = [-3.26, -1.09, 1.09, 3.26]
	for si: int in range(seam_xs.size()):
		var sx: float = seam_xs[si]
		_add_mesh_box(
			root,
			"BannerSheetSeam_%d" % si,
			Vector3(0.044, SIGN_H - 0.11, 0.006),
			Vector3(sx, SIGN_Y, SIGN_FRONT_Z + 0.0005),
			_mat_crimson_seam
		)

	# Chamfered dark-iron perimeter angle-iron frame (#1c2024)
	var frame_t: float = 0.075
	var frame_d: float = SIGN_D + 0.015
	var top_bar: MeshInstance3D = MeshInstance3D.new()
	top_bar.name = "BannerFrameTop"
	top_bar.mesh = _build_chamfered_bar_mesh(SIGN_W, frame_t, frame_d, 0.014)
	top_bar.material_override = _mat_dark_iron
	top_bar.position = Vector3(0.0, SIGN_Y + SIGN_H * 0.5 - frame_t * 0.5, SIGN_CENTER_Z + 0.004)
	root.add_child(top_bar)

	var bot_bar: MeshInstance3D = MeshInstance3D.new()
	bot_bar.name = "BannerFrameBot"
	bot_bar.mesh = _build_chamfered_bar_mesh(SIGN_W, frame_t, frame_d, 0.014)
	bot_bar.material_override = _mat_dark_iron
	bot_bar.position = Vector3(0.0, SIGN_Y - SIGN_H * 0.5 + frame_t * 0.5, SIGN_CENTER_Z + 0.004)
	root.add_child(bot_bar)

	for side_i: int in range(2):
		var side_sign: float = -1.0 if side_i == 0 else 1.0
		var v_bar: MeshInstance3D = MeshInstance3D.new()
		v_bar.name = "BannerFrameSide_%d" % side_i
		v_bar.mesh = _build_chamfered_bar_mesh(frame_t, SIGN_H - frame_t * 2.0, frame_d, 0.014)
		v_bar.material_override = _mat_dark_iron
		v_bar.position = Vector3(side_sign * (SIGN_W * 0.5 - frame_t * 0.5), SIGN_Y, SIGN_CENTER_Z + 0.004)
		root.add_child(v_bar)

		# Corner reinforcement gusset plates
		for cy_sign: float in [-1.0, 1.0]:
			_add_mesh_box(
				root,
				"BannerCornerPlate_%d_%d" % [side_i, int(cy_sign)],
				Vector3(0.22, 0.22, 0.016),
				Vector3(side_sign * (SIGN_W * 0.5 - 0.11), SIGN_Y + cy_sign * (SIGN_H * 0.5 - 0.11), SIGN_FRONT_Z + 0.008),
				_mat_dark_iron
			)

	# 4 Rusted steel gusset mounting brackets anchored flush into North concrete wall (Z = -30.00)
	var bracket_xs: Array[float] = [-3.80, -1.30, 1.30, 3.80]
	var wall_z: float = HALL_Z_NORTH  # -30.00
	var standoff_d: float = SIGN_BACK_Z - wall_z  # 0.11m
	for bi: int in range(bracket_xs.size()):
		var bx: float = bracket_xs[bi]
		for tier_i: int in range(2):
			var ty_off: float = -0.62 if tier_i == 0 else 0.62
			var by: float = SIGN_Y + ty_off
			# Wall anchor plate flush at Z = -30.00
			_add_mesh_box(
				root,
				"BannerGussetWallPlate_%d_%d" % [bi, tier_i],
				Vector3(0.22, 0.26, 0.022),
				Vector3(bx, by, wall_z + 0.011),
				_mat_rusted_steel
			)
			# Horizontal standoff arm spanning flush from wall to sign rear
			_add_mesh_box(
				root,
				"BannerGussetArm_%d_%d" % [bi, tier_i],
				Vector3(0.08, 0.06, standoff_d + 0.02),
				Vector3(bx, by + 0.06, wall_z + standoff_d * 0.5),
				_mat_rusted_steel
			)
			# Triangular gusset web under standoff arm
			var gusset_mi: MeshInstance3D = MeshInstance3D.new()
			gusset_mi.name = "BannerGussetTri_%d_%d" % [bi, tier_i]
			gusset_mi.mesh = _build_triangle_gusset_mesh(0.022, 0.16, standoff_d + 0.01)
			gusset_mi.material_override = _mat_rusted_steel
			gusset_mi.position = Vector3(bx, by + 0.03, wall_z + 0.018)
			root.add_child(gusset_mi)

	# 24 MultiMesh hex bolts/rivets across the crimson banner face & frame
	var rot_z90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	for hi: int in range(8):
		var hx: float = lerpf(-4.55, 4.55, float(hi) / 7.0)
		_bolt_transforms.append(Transform3D(rot_z90, Vector3(hx, SIGN_Y + SIGN_H * 0.5 - 0.038, SIGN_FRONT_Z + 0.015)))
		_bolt_transforms.append(Transform3D(rot_z90, Vector3(hx, SIGN_Y - SIGN_H * 0.5 + 0.038, SIGN_FRONT_Z + 0.015)))
	for sx: float in seam_xs:
		_bolt_transforms.append(Transform3D(rot_z90, Vector3(sx, SIGN_Y + 0.42, SIGN_FRONT_Z + 0.008)))
		_bolt_transforms.append(Transform3D(rot_z90, Vector3(sx, SIGN_Y - 0.42, SIGN_FRONT_Z + 0.008)))

	# Weathered cream #c4b89c / #b8ad94 stencil text mounted 0.006m proud of crimson face (shaded = true, ZERO self-illumination!)
	var cyrillic_font: Font = _get_cyrillic_font()
	var main_lbl: Label3D = Label3D.new()
	main_lbl.name = "BannerMainSloganLabel"
	main_lbl.text = "МИРНЫЙ АТОМ — СЕРДЦЕ ПЯТИЛЕТКИ!"
	main_lbl.font = cyrillic_font
	main_lbl.font_size = 96
	main_lbl.pixel_size = 0.0038
	main_lbl.modulate = Color("#c4b89c")
	main_lbl.outline_size = 4
	main_lbl.outline_modulate = Color("#240a09")
	main_lbl.shaded = true
	main_lbl.position = Vector3(0.0, SIGN_Y + 0.23, SIGN_FRONT_Z + 0.006)
	root.add_child(main_lbl)

	var sub_lbl: Label3D = Label3D.new()
	sub_lbl.name = "BannerSubSectorLabel"
	sub_lbl.text = "СЕКТОР 84  •  РБМК-1000  •  МАШИННЫЙ ЗАЛ"
	sub_lbl.font = cyrillic_font
	sub_lbl.font_size = 68
	sub_lbl.pixel_size = 0.0034
	sub_lbl.modulate = Color("#b8ad94")
	sub_lbl.outline_size = 4
	sub_lbl.outline_modulate = Color("#240a09")
	sub_lbl.shaded = true
	sub_lbl.position = Vector3(0.0, SIGN_Y - 0.30, SIGN_FRONT_Z + 0.006)
	root.add_child(sub_lbl)

	# Three Caged Gooseneck Sign Lamps spanning the full North Wall Banner (X = -3.15, 0.0, +3.15)
	var lamp_xs: Array[float] = [-3.15, 0.0, 3.15]
	for lamp_idx: int in range(lamp_xs.size()):
		var lx: float = lamp_xs[lamp_idx]
		var lamp_root: Node3D = Node3D.new()
		lamp_root.name = "BannerGooseneckLamp_%d" % lamp_idx
		root.add_child(lamp_root)

		# Wall mounting rosette flange anchored flush into Z = -30.00
		_add_mesh_cyl(
			lamp_root,
			"WallFlange",
			0.082,
			0.032,
			Vector3(lx, 8.65, -29.984),
			_mat_dark_iron,
			Vector3(90.0, 0.0, 0.0),
			14
		)
		_add_mesh_cyl(
			lamp_root,
			"ConduitHub",
			0.036,
			0.075,
			Vector3(lx, 8.65, -29.94),
			_mat_dark_iron,
			Vector3(90.0, 0.0, 0.0),
			12
		)
		for b_ang_i: int in range(4):
			var ba: float = PI * 0.25 + float(b_ang_i) * PI * 0.5
			_bolt_transforms.append(Transform3D(rot_z90, Vector3(lx + cos(ba) * 0.060, 8.65 + sin(ba) * 0.060, -29.965)))

		# Smooth SurfaceTool swept gooseneck pipe arching from Z = -29.94 out to Z = -28.92
		var neck_pts: Array[Vector3] = []
		var neck_steps: int = 18
		for ni: int in range(neck_steps + 1):
			var t: float = float(ni) / float(neck_steps)
			var nz: float = lerpf(-29.94, -28.92, t)
			var ny: float = 8.65 + sin(t * PI) * 0.38 - t * 0.04
			neck_pts.append(Vector3(lx, ny, nz))

		var neck_mi: MeshInstance3D = MeshInstance3D.new()
		neck_mi.name = "GooseneckPipe"
		neck_mi.mesh = _build_swept_tube_mesh(neck_pts, 0.020, 12, true)
		neck_mi.material_override = _mat_dark_iron
		lamp_root.add_child(neck_mi)

		# Compact socket + green enamel hood collar + muted caged WarmTungstenBulb
		var shade_pivot: Node3D = Node3D.new()
		shade_pivot.name = "LampShadePivot"
		shade_pivot.position = Vector3(lx, 8.61, -28.92)
		shade_pivot.look_at_from_position(shade_pivot.position, Vector3(lx, SIGN_Y - 0.10, SIGN_FRONT_Z), Vector3.UP)
		lamp_root.add_child(shade_pivot)

		# Note: look_at aims -Z toward target; orient cone so its open mouth faces -Z (toward banner)
		_add_mesh_cyl(shade_pivot, "SocketNeck", 0.032, 0.075, Vector3(0.0, 0.0, 0.035), _mat_dark_iron, Vector3(90.0, 0.0, 0.0), 12)
		_add_mesh_cone(shade_pivot, "EnamelConeShade", 0.038, 0.115, 0.095, Vector3(0.0, 0.0, -0.042), _mat_lamp_shade_green, Vector3(90.0, 0.0, 0.0), 18)
		_add_mesh_sphere(shade_pivot, "WarmTungstenBulb", 0.042, Vector3(0.0, 0.0, -0.092), _mat_lamp_bulb, 12)

		# Compact dark-steel wire bulb cage: 4 curved guard ribs + 1 lower guard hoop around the bulb
		var cage_collar: MeshInstance3D = MeshInstance3D.new()
		cage_collar.name = "BulbCageCollarRing"
		var cage_tm: TorusMesh = TorusMesh.new()
		cage_tm.inner_radius = 0.062
		cage_tm.outer_radius = 0.068
		cage_tm.rings = 16
		cage_tm.ring_segments = 6
		cage_collar.mesh = cage_tm
		cage_collar.material_override = _mat_dark_iron
		cage_collar.position = Vector3(0.0, 0.0, -0.108)
		cage_collar.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		shade_pivot.add_child(cage_collar)

		for rib_i: int in range(4):
			var rib_ang: float = float(rib_i) * PI * 0.5
			var dir_xy: Vector3 = Vector3(cos(rib_ang), sin(rib_ang), 0.0)
			var rib_pts: Array[Vector3] = [
				dir_xy * 0.056 + Vector3(0.0, 0.0, -0.046),
				dir_xy * 0.068 + Vector3(0.0, 0.0, -0.088),
				dir_xy * 0.058 + Vector3(0.0, 0.0, -0.128),
				dir_xy * 0.018 + Vector3(0.0, 0.0, -0.152),
			]
			var rib_mi: MeshInstance3D = MeshInstance3D.new()
			rib_mi.name = "BulbCageGuardRib_%d" % rib_i
			rib_mi.mesh = _build_swept_tube_mesh(rib_pts, 0.0042, 6, true)
			rib_mi.material_override = _mat_dark_iron
			shade_pivot.add_child(rib_mi)

		# Warm downward SpotLight3D illuminating left, center & right spans of the crimson banner
		var spot: SpotLight3D = SpotLight3D.new()
		spot.name = "GooseneckBannerSpot_%d" % lamp_idx
		spot.shadow_enabled = false
		spot.light_color = Color("#ffbe6b")
		spot.light_energy = 10.5
		spot.spot_range = 7.2
		spot.spot_angle = 62.0
		spot.spot_attenuation = 1.25
		spot.light_volumetric_fog_energy = 1.0
		spot.light_specular = 0.55
		spot.distance_fade_enabled = true
		spot.distance_fade_begin = 42.0
		spot.distance_fade_length = 10.0
		spot.look_at_from_position(Vector3(lx, 8.52, -29.02), Vector3(lx, SIGN_Y, SIGN_FRONT_Z), Vector3.UP)
		lamp_root.add_child(spot)

	_add_box_proxy("NorthBannerProxy", Vector3(SIGN_W + 0.08, SIGN_H + 0.08, 0.24), Vector3(0.0, SIGN_Y, -29.88))


# ==============================================================================
# 2. OVERHEAD BRIDGE CRANE CATENARY FESTOON CABLES & HANGING PENDANT
# ==============================================================================
func _build_bridge_crane_festoon_and_pendant() -> void:
	var crane_dressing: Node3D = Node3D.new()
	crane_dressing.name = "BridgeCraneFestoonAndPendant"
	add_child(crane_dressing)

	const RAIL_Y: float = 9.12
	const RAIL_Z: float = 5.64
	const GIRDER_SOUTH_Z: float = 5.53
	const X_START: float = -10.3
	const X_END: float = 2.8
	const TROLLEY_COUNT: int = 7

	# I-track rail + tensioned steel messenger cable along South face of crane front girder
	var rail_len: float = (X_END - X_START) + 0.30
	var rail_cx: float = (X_START + X_END) * 0.5
	_add_mesh_box(crane_dressing, "FestoonITrackWeb", Vector3(rail_len, 0.055, 0.024), Vector3(rail_cx, RAIL_Y + 0.02, RAIL_Z), _mat_forged_steel)
	_add_mesh_box(crane_dressing, "FestoonITrackTop", Vector3(rail_len, 0.016, 0.055), Vector3(rail_cx, RAIL_Y + 0.05, RAIL_Z), _mat_forged_steel)
	_add_mesh_box(crane_dressing, "FestoonITrackBot", Vector3(rail_len, 0.016, 0.055), Vector3(rail_cx, RAIL_Y - 0.01, RAIL_Z), _mat_forged_steel)
	_add_mesh_cyl(
		crane_dressing,
		"FestoonMessengerWire",
		0.007,
		rail_len,
		Vector3(rail_cx, RAIL_Y - 0.032, RAIL_Z),
		_mat_forged_steel,
		Vector3(0.0, 0.0, 90.0),
		8
	)

	# 8 Standoff wall/girder brackets anchoring I-track flush to crane front girder (Z = 5.53)
	for bi: int in range(8):
		var bx: float = lerpf(X_START - 0.05, X_END + 0.05, float(bi) / 7.0)
		_add_mesh_box(
			crane_dressing,
			"FestoonTrackBracket_%d" % bi,
			Vector3(0.045, 0.06, (RAIL_Z - GIRDER_SOUTH_Z) + 0.04),
			Vector3(bx, RAIL_Y + 0.04, (RAIL_Z + GIRDER_SOUTH_Z) * 0.5),
			_mat_dark_iron
		)

	# 7 Wheeled steel festoon carrier trolleys
	var trolley_xs: Array[float] = []
	for ti: int in range(TROLLEY_COUNT):
		var tx: float = lerpf(X_START, X_END, float(ti) / float(TROLLEY_COUNT - 1))
		trolley_xs.append(tx)
		_add_mesh_box(crane_dressing, "FestoonTrolleyBody_%d" % ti, Vector3(0.11, 0.085, 0.072), Vector3(tx, RAIL_Y + 0.01, RAIL_Z), _mat_dark_iron)
		for wx: float in [-0.036, 0.036]:
			_add_mesh_cyl(
				crane_dressing,
				"FestoonTrolleyWheel_%d_%d" % [ti, int(wx * 100.0)],
				0.022,
				0.016,
				Vector3(tx + wx, RAIL_Y + 0.032, RAIL_Z + 0.028),
				_mat_forged_steel,
				Vector3(90.0, 0.0, 0.0),
				10
			)
		_add_mesh_cyl(
			crane_dressing,
			"FestoonCableSaddle_%d" % ti,
			0.028,
			0.095,
			Vector3(tx, RAIL_Y - 0.048, RAIL_Z),
			_mat_hazard_yellow,
			Vector3(0.0, 0.0, 90.0),
			10
		)

	# 6 Parabolic Black Rubber Power Cable Loops drooping 1.05m-1.35m below messenger rail
	var sags: Array[float] = [1.14, 1.28, 1.18, 1.32, 1.22, 1.10]
	for li: int in range(TROLLEY_COUNT - 1):
		var x0: float = trolley_xs[li]
		var x1: float = trolley_xs[li + 1]
		var sag: float = sags[li]
		var loop_pts: Array[Vector3] = []
		var steps: int = 22
		for si: int in range(steps + 1):
			var t: float = float(si) / float(steps)
			var px: float = lerpf(x0, x1, t)
			var parabola: float = 4.0 * t * (1.0 - t)
			var py: float = (RAIL_Y - 0.03) - sag * parabola
			var pz: float = RAIL_Z + sin(t * PI) * (0.025 if (li % 2 == 0) else -0.020)
			loop_pts.append(Vector3(px, py, pz))

		var loop_mi: MeshInstance3D = MeshInstance3D.new()
		loop_mi.name = "FestoonPowerLoop_%d" % li
		loop_mi.mesh = _build_swept_tube_mesh(loop_pts, 0.026, 10, false)
		loop_mi.material_override = _mat_rubber_black
		crane_dressing.add_child(loop_mi)

	# Hanging Yellow/Black Push-Button Crane Pendant at X = -3.35, Z = 5.58, Y = 9.10 -> 2.88
	var pend_x: float = -3.35
	var pend_z: float = 5.58
	var pend_top_y: float = 9.10
	var pend_center_y: float = 2.88

	# Top trolley clamp anchored onto crane girder bottom cap
	_add_mesh_box(crane_dressing, "PendantTrolleyClamp", Vector3(0.14, 0.09, 0.14), Vector3(pend_x, 9.14, 5.56), _mat_dark_iron)
	_add_mesh_cyl(crane_dressing, "PendantTopGland", 0.024, 0.075, Vector3(pend_x, pend_top_y - 0.02, pend_z), _mat_rubber_black, Vector3.ZERO, 12)

	# Braided steel strain-relief wire rope from Y = 9.08 straight down to pendant top boot (Y = 3.16)
	var rope_top: float = 9.08
	var rope_bot: float = 3.16
	_add_mesh_cyl(
		crane_dressing,
		"PendantStrainReliefCable",
		0.006,
		rope_top - rope_bot,
		Vector3(pend_x, (rope_top + rope_bot) * 0.5, pend_z),
		_mat_forged_steel,
		Vector3.ZERO,
		8
	)

	# Coiled black rubber power cord spiraling cleanly down around the strain-relief rope
	var coil_pts: Array[Vector3] = []
	var coil_turns: float = 42.0
	var coil_segs: int = 336
	var coil_r: float = 0.028
	for ci: int in range(coil_segs + 1):
		var t: float = float(ci) / float(coil_segs)
		var cy: float = lerpf(8.98, 3.22, t)
		var ang: float = t * coil_turns * TAU
		coil_pts.append(Vector3(pend_x + cos(ang) * coil_r, cy, pend_z + sin(ang) * coil_r))

	var coil_mi: MeshInstance3D = MeshInstance3D.new()
	coil_mi.name = "PendantCoiledCord"
	coil_mi.mesh = _build_swept_tube_mesh(coil_pts, 0.011, 7, false)
	coil_mi.material_override = _mat_rubber_black
	crane_dressing.add_child(coil_mi)

	# Beveled Hazard-Yellow #c48a18 Pendant Enclosure at Y = 2.88 (1.53m above K-500 island deck Y=1.35!)
	var pendant: Node3D = Node3D.new()
	pendant.name = "CranePushButtonPendant"
	pendant.position = Vector3(pend_x, pend_center_y, pend_z)
	pendant.rotation_degrees = Vector3(0.0, 22.0, 0.0)
	crane_dressing.add_child(pendant)

	# Top ribbed conical strain-relief boot (local Y = +0.22..+0.34)
	_add_mesh_cone(pendant, "StrainBootCone", 0.018, 0.038, 0.12, Vector3(0.0, 0.28, 0.0), _mat_rubber_black, Vector3.ZERO, 14)

	# Beveled yellow enclosure body (0.115m x 0.44m x 0.088m)
	var body_mi: MeshInstance3D = MeshInstance3D.new()
	body_mi.name = "PendantYellowBody"
	body_mi.mesh = _build_chamfered_bar_mesh(0.115, 0.44, 0.088, 0.014)
	body_mi.material_override = _mat_hazard_yellow
	pendant.add_child(body_mi)

	# Black rubber bottom protective bumper boot + hanging loop eye
	_add_mesh_box(pendant, "PendantBottomBumper", Vector3(0.128, 0.072, 0.102), Vector3(0.0, -0.205, 0.0), _mat_rubber_black)
	_add_mesh_box(pendant, "PendantTopCollar", Vector3(0.122, 0.036, 0.096), Vector3(0.0, 0.215, 0.0), _mat_rubber_black)

	# Recessed dark-steel button faceplate on front (+Z) face
	_add_mesh_box(pendant, "PendantButtonPlate", Vector3(0.084, 0.34, 0.010), Vector3(0.0, 0.005, 0.042), _mat_dark_iron)

	# Red Emergency Stop Mushroom Button (top center)
	_add_mesh_cyl(pendant, "EStopCollar", 0.025, 0.012, Vector3(0.0, 0.128, 0.048), _mat_hazard_yellow, Vector3(90.0, 0.0, 0.0), 16)
	_add_mesh_cyl(pendant, "EStopStem", 0.011, 0.020, Vector3(0.0, 0.128, 0.056), _mat_forged_steel, Vector3(90.0, 0.0, 0.0), 12)
	_add_mesh_cyl(pendant, "EStopMushroom", 0.022, 0.016, Vector3(0.0, 0.128, 0.068), _mat_alarm_red, Vector3(90.0, 0.0, 0.0), 18)

	# 6 Black Directional Push-Buttons (3 rows x 2 columns)
	for row_i: int in range(3):
		var by: float = 0.042 - float(row_i) * 0.066
		for col_i: int in range(2):
			var bx: float = -0.021 if col_i == 0 else 0.021
			_add_mesh_cyl(pendant, "BtnBezel_%d_%d" % [row_i, col_i], 0.016, 0.008, Vector3(bx, by, 0.047), _mat_forged_steel, Vector3(90.0, 0.0, 0.0), 12)
			_add_mesh_cyl(pendant, "BtnCap_%d_%d" % [row_i, col_i], 0.012, 0.014, Vector3(bx, by, 0.053), _mat_rubber_black, Vector3(90.0, 0.0, 0.0), 12)

	# Flush nameplate on pendant top front strip
	_add_mesh_box(pendant, "PendantTagPlate", Vector3(0.078, 0.032, 0.006), Vector3(0.0, 0.178, 0.046), _mat_dark_iron)
	var p_lbl: Label3D = Label3D.new()
	p_lbl.name = "PendantLabel"
	p_lbl.text = "КРАН  50т"
	p_lbl.font = _get_cyrillic_font()
	p_lbl.font_size = 24
	p_lbl.pixel_size = 0.00055
	p_lbl.modulate = Color("#e2d7bc")
	p_lbl.shaded = true
	p_lbl.position = Vector3(0.0, 0.178, 0.051)
	pendant.add_child(p_lbl)

	_add_box_proxy("CranePendantProxy", Vector3(0.16, 0.52, 0.14), Vector3(pend_x, pend_center_y, pend_z), Vector3(0.0, 22.0, 0.0))


# ==============================================================================
# 3. WALL-MOUNTED PERFORATED GALVANIZED CABLE TRAYS & HV SWITCHGEAR DROP
# ==============================================================================
func _build_wall_cable_trays_and_hv_drop() -> void:
	var trays_root: Node3D = Node3D.new()
	trays_root.name = "WallGalvanizedCableTrays"
	add_child(trays_root)

	const TRAY_Y: float = 3.68
	const TRAY_OFFSET_FROM_WALL: float = 0.16  # 12.00 - 0.16 = 11.84
	const Z_MIN: float = -26.0
	const Z_MAX: float = 23.5

	# Concrete columns occur at Z = 26, 19, 12, 5, -2, -9, -16, -23, -30 with ColShaft Z-half = 0.43m.
	# Building tray bays cleanly between column faces + firestop pass-through collars avoids ANY clipping!
	var bay_spans: Array[Vector2] = [
		Vector2(Z_MIN, -23.43),
		Vector2(-22.57, -16.43),
		Vector2(-15.57, -9.43),
		Vector2(-8.57, -2.43),
		Vector2(-1.57, 4.57),
		Vector2(5.43, 11.57),
		Vector2(12.43, 18.57),
		Vector2(19.43, Z_MAX),
	]
	var column_zs: Array[float] = [-23.0, -16.0, -9.0, -2.0, 5.0, 12.0, 19.0]

	var rung_transforms: Array[Transform3D] = []
	var tie_transforms: Array[Transform3D] = []

	for side_sign: float in [1.0, -1.0]:
		var wall_x: float = side_sign * HALL_HALF_W       # +12.0 or -12.0
		var tray_x: float = side_sign * (HALL_HALF_W - TRAY_OFFSET_FROM_WALL)  # +11.84 or -11.84
		var inner_rail_x: float = tray_x - side_sign * 0.105
		var outer_rail_x: float = tray_x + side_sign * 0.105
		var tag: String = "East" if side_sign > 0.0 else "West"

		# Tray bay spans between columns
		for bi: int in range(bay_spans.size()):
			var z0: float = bay_spans[bi].x
			var z1: float = bay_spans[bi].y
			var span_len: float = z1 - z0
			var span_cz: float = (z0 + z1) * 0.5

			# Twin galvanized steel side C-rails (#7a8288)
			_add_mesh_box(trays_root, "%sTrayRailIn_%d" % [tag, bi], Vector3(0.022, 0.095, span_len), Vector3(inner_rail_x, TRAY_Y, span_cz), _mat_galvanized_steel)
			_add_mesh_box(trays_root, "%sTrayRailOut_%d" % [tag, bi], Vector3(0.022, 0.095, span_len), Vector3(outer_rail_x, TRAY_Y, span_cz), _mat_galvanized_steel)

			# 3 Parallel bundled rubber power conduits inside the tray (2 matte black, 1 ochre)
			for ci: int in range(3):
				var cx: float = tray_x + float(ci - 1) * 0.054
				var cmat: Material = _mat_conduit_ochre if ci == 1 else _mat_rubber_black
				_add_mesh_cyl(
					trays_root,
					"%sTrayConduit_%d_%d" % [tag, bi, ci],
					0.021,
					span_len,
					Vector3(cx, TRAY_Y - 0.002, span_cz),
					cmat,
					Vector3(90.0, 0.0, 0.0),
					10
				)

			# Perforated ladder rungs every 0.35m (batched into MultiMeshInstance3D!)
			var rz: float = z0 + 0.18
			while rz <= z1 - 0.16:
				rung_transforms.append(Transform3D(Basis.IDENTITY, Vector3(tray_x, TRAY_Y - 0.036, rz)))
				rz += 0.35

			# Cable bundle tie straps every 1.75m
			var tz: float = z0 + 0.85
			while tz <= z1 - 0.50:
				tie_transforms.append(Transform3D(Basis.IDENTITY, Vector3(tray_x, TRAY_Y + 0.002, tz)))
				tz += 1.75

			# Wall standoff L-brackets every ~2.5m cleanly clear of columns
			var bz: float = z0 + 0.70
			while bz <= z1 - 0.55:
				_add_mesh_box(
					trays_root,
					"%sTrayWallCleat_%d_%d" % [tag, bi, int(bz * 10.0)],
					Vector3(0.022, 0.22, 0.06),
					Vector3(wall_x - side_sign * 0.011, TRAY_Y - 0.11, bz),
					_mat_dark_iron
				)
				_add_mesh_box(
					trays_root,
					"%sTrayBracketArm_%d_%d" % [tag, bi, int(bz * 10.0)],
					Vector3(0.28, 0.028, 0.055),
					Vector3(wall_x - side_sign * 0.145, TRAY_Y - 0.058, bz),
					_mat_dark_iron
				)
				_add_mesh_box(
					trays_root,
					"%sTrayBracketBrace_%d_%d" % [tag, bi, int(bz * 10.0)],
					Vector3(0.22, 0.022, 0.036),
					Vector3(wall_x - side_sign * 0.10, TRAY_Y - 0.125, bz),
					_mat_dark_iron,
					Vector3(0.0, 0.0, side_sign * 34.0)
				)
				bz += 2.5

			# Analytical Jolt BoxShape3D proxy per bay
			_add_box_proxy("%sCableTrayProxy_%d" % [tag, bi], Vector3(0.28, 0.22, span_len), Vector3(tray_x, TRAY_Y - 0.02, span_cz))

		# Bolted galvanized steel firestop pass-through collars flush against each concrete column face
		for col_i: int in range(column_zs.size()):
			var cz: float = column_zs[col_i]
			for face_sign: float in [-1.0, 1.0]:
				var collar_z: float = cz + face_sign * 0.445
				_add_mesh_box(
					trays_root,
					"%sColCollar_%d_%d" % [tag, col_i, int(face_sign)],
					Vector3(0.26, 0.135, 0.032),
					Vector3(tray_x, TRAY_Y - 0.005, collar_z),
					_mat_galvanized_steel
				)

	# Batch all perforated ladder rungs & cable ties via MultiMeshInstance3D
	_spawn_multimesh_boxes(trays_root, "CableTrayPerforatedRungsMM", Vector3(0.20, 0.016, 0.038), rung_transforms, _mat_galvanized_steel, false)
	_spawn_multimesh_boxes(trays_root, "CableBundleStrapsMM", Vector3(0.165, 0.048, 0.018), tie_transforms, _mat_dark_iron, false)

	# HV Switchgear Drop Branch at Z = 16.95 descending cleanly from East tray (Y=3.68)
	# straight into the top of HVSwitchgear6kV3D (X = 11.82, Y = 2.48, Z = 16.95), centered
	# cleanly between the switchgear's existing side conduits at Z = 16.69 and Z = 17.21!
	const DROP_Z: float = 16.95
	const DROP_X: float = 11.82
	const DROP_TOP_Y: float = 3.68
	const DROP_BOT_Y: float = 2.34

	var drop_root: Node3D = Node3D.new()
	drop_root.name = "HVSwitchgearCableDropBranch"
	trays_root.add_child(drop_root)

	# Curved waterfall dropout flange on East tray
	_add_mesh_box(drop_root, "DropWaterfallFlange", Vector3(0.24, 0.09, 0.28), Vector3(11.84, 3.64, DROP_Z), _mat_galvanized_steel)

	# Vertical steel C-channel drop housing anchored to East wall (X = 12.00)
	var chan_h: float = 3.60 - 2.42
	_add_mesh_box(drop_root, "DropChannelBack", Vector3(0.024, chan_h, 0.22), Vector3(11.90, 3.01, DROP_Z), _mat_galvanized_steel)
	for cz_off: float in [-0.10, 0.10]:
		_add_mesh_box(drop_root, "DropChannelSide_%d" % int(cz_off * 100.0), Vector3(0.075, chan_h, 0.018), Vector3(11.86, 3.01, DROP_Z + cz_off), _mat_galvanized_steel)
	for clamp_y: float in [3.38, 2.74]:
		_add_mesh_box(drop_root, "DropWallClamp_%d" % int(clamp_y * 10.0), Vector3(0.14, 0.045, 0.26), Vector3(11.93, clamp_y, DROP_Z), _mat_dark_iron)

	# 3 Bundled conduits curving smoothly down via SurfaceTool into brass compression glands at Y = 2.48
	for di: int in range(3):
		var dz: float = DROP_Z + float(di - 1) * 0.048
		var dmat: Material = _mat_conduit_ochre if di == 1 else _mat_rubber_black
		var drop_pts: Array[Vector3] = [
			Vector3(11.84, DROP_TOP_Y, dz - 0.18),
			Vector3(11.84, DROP_TOP_Y - 0.01, dz - 0.06),
			Vector3(11.83, DROP_TOP_Y - 0.08, dz - 0.01),
			Vector3(DROP_X, DROP_TOP_Y - 0.22, dz),
			Vector3(DROP_X, 2.95, dz),
			Vector3(DROP_X, DROP_BOT_Y + 0.14, dz),
			Vector3(DROP_X, DROP_BOT_Y, dz),
		]
		var d_mi: MeshInstance3D = MeshInstance3D.new()
		d_mi.name = "HVDropConduit_%d" % di
		d_mi.mesh = _build_swept_tube_mesh(drop_pts, 0.018, 10, false)
		d_mi.material_override = dmat
		drop_root.add_child(d_mi)

		# Machined brass compression gland + hex locknut at top of switchgear (Y = 2.48 / 2.34)
		_add_mesh_cyl(drop_root, "HVDropBrassGland_%d" % di, 0.026, 0.055, Vector3(DROP_X, 2.46, dz), _mat_brass, Vector3.ZERO, 8)
		_add_mesh_cyl(drop_root, "HVDropLocknut_%d" % di, 0.032, 0.022, Vector3(DROP_X, 2.36, dz), _mat_brass, Vector3.ZERO, 6)

	_add_box_proxy("HVSwitchgearDropProxy", Vector3(0.22, 1.32, 0.26), Vector3(11.86, 3.02, DROP_Z))


# ==============================================================================
# 4. GROUNDED MAINTENANCE CLUTTER (DRUMS, MECHANIC'S CART, COILED WALL HOSE)
# ==============================================================================
func _build_grounded_maintenance_clutter() -> void:
	var clutter: Node3D = Node3D.new()
	clutter.name = "GroundedMaintenanceClutter"
	add_child(clutter)

	_build_oil_drums(clutter)
	_build_mechanics_cart(clutter)
	_build_wall_coiled_hose(clutter)
	_build_floor_power_cables_and_ramps(clutter)
	_build_soviet_fire_station_board(clutter)
	_build_intercom_clock_and_dosimeter(clutter)
	_build_night_shift_human_traces(clutter)


func _build_oil_drums(parent: Node3D) -> void:
	# Drum 1: Soviet Olive 200L Lube-Oil Drum with rotary hand-crank pump at (10.75, 0.0, 13.65)
	var d1: Node3D = Node3D.new()
	d1.name = "SovietOilDrum_01"
	d1.position = Vector3(10.75, 0.0, 13.65)
	d1.rotation_degrees = Vector3(0.0, -72.0, 0.0)
	parent.add_child(d1)

	_populate_200l_drum_shell(d1, _mat_soviet_olive, true)

	# Rotary hand-crank drum oil pump threaded into top bung
	var pump_x: float = 0.11
	var pump_z: float = 0.06
	_add_mesh_cyl(d1, "PumpStandpipe", 0.016, 0.44, Vector3(pump_x, 1.07, pump_z), _mat_forged_steel, Vector3.ZERO, 12)
	_add_mesh_cyl(d1, "PumpHousing", 0.068, 0.095, Vector3(pump_x, 1.30, pump_z), _mat_dark_iron, Vector3(0.0, 0.0, 90.0), 16)
	_add_mesh_cyl(d1, "PumpCrankAxle", 0.012, 0.14, Vector3(pump_x + 0.075, 1.30, pump_z), _mat_forged_steel, Vector3(0.0, 0.0, 90.0), 10)
	_add_mesh_box(d1, "PumpCrankArm", Vector3(0.018, 0.18, 0.028), Vector3(pump_x + 0.135, 1.37, pump_z), _mat_forged_steel)
	_add_mesh_cyl(d1, "PumpCrankHandle", 0.016, 0.10, Vector3(pump_x + 0.19, 1.44, pump_z), _mat_rubber_black, Vector3(0.0, 0.0, 90.0), 12)

	# Arched goose-neck discharge spout via SurfaceTool swept tube
	var spout_pts: Array[Vector3] = [
		Vector3(pump_x, 1.34, pump_z + 0.02),
		Vector3(pump_x, 1.46, pump_z + 0.05),
		Vector3(pump_x, 1.49, pump_z + 0.15),
		Vector3(pump_x, 1.42, pump_z + 0.25),
		Vector3(pump_x, 1.29, pump_z + 0.28),
	]
	var spout_mi: MeshInstance3D = MeshInstance3D.new()
	spout_mi.name = "PumpGooseneckSpout"
	spout_mi.mesh = _build_swept_tube_mesh(spout_pts, 0.013, 10, true)
	spout_mi.material_override = _mat_forged_steel
	d1.add_child(spout_mi)

	# Drum 2: Weathered steel-blue/rusty drum at (11.12, 0.0, 12.92) in a grounded drip tray
	var d2_root: Node3D = Node3D.new()
	d2_root.name = "SovietOilDrum_02"
	d2_root.position = Vector3(11.12, 0.0, 12.92)
	d2_root.rotation_degrees = Vector3(0.0, 28.0, 0.0)
	parent.add_child(d2_root)

	# Steel drip tray grounded strictly at Y = 0.0
	_add_mesh_box(d2_root, "DripTrayBase", Vector3(0.72, 0.020, 0.72), Vector3(0.0, 0.010, 0.0), _mat_rusted_steel)
	_add_mesh_box(d2_root, "DripTrayOilFilm", Vector3(0.68, 0.004, 0.68), Vector3(0.0, 0.022, 0.0), _mat_oil_slick)
	for side_i: int in range(2):
		var s: float = -1.0 if side_i == 0 else 1.0
		_add_mesh_box(d2_root, "DripTrayWallZ_%d" % side_i, Vector3(0.72, 0.055, 0.020), Vector3(0.0, 0.0275, s * 0.35), _mat_rusted_steel)
		_add_mesh_box(d2_root, "DripTrayWallX_%d" % side_i, Vector3(0.020, 0.055, 0.68), Vector3(s * 0.35, 0.0275, 0.0), _mat_rusted_steel)

	var d2_body: Node3D = Node3D.new()
	d2_body.name = "Drum2BodyPivot"
	d2_body.position = Vector3(0.0, 0.022, 0.0)
	d2_root.add_child(d2_body)
	_populate_200l_drum_shell(d2_body, _mat_drum_blue, false)

	# Top rag + forged bung wrench resting flush on lid (Y = 0.858)
	_add_mesh_box(d2_body, "Drum2ShopRag", Vector3(0.18, 0.026, 0.14), Vector3(-0.08, 0.870, 0.04), _mat_alarm_red, Vector3(0.0, 18.0, 0.0))
	_add_mesh_box(d2_body, "Drum2BungWrench", Vector3(0.032, 0.014, 0.28), Vector3(0.09, 0.865, -0.02), _mat_forged_steel, Vector3(0.0, -34.0, 0.0))

	# Analytical Jolt CylinderShape3D proxies on Layer 1
	_add_cyl_proxy("OilDrum1Proxy", 0.30, 0.88, Vector3(10.75, 0.44, 13.65))
	_add_cyl_proxy("OilDrum2Proxy", 0.30, 0.90, Vector3(11.12, 0.45, 12.92))


func _populate_200l_drum_shell(drum_root: Node3D, body_mat: Material, include_pump_bung: bool) -> void:
	const R: float = 0.29
	const H: float = 0.88

	# Main ribbed steel drum barrel (bottom chime at Y = 0.0, top chime at Y = 0.88)
	_add_mesh_cyl(drum_root, "BarrelBody", R, H - 0.02, Vector3(0.0, H * 0.5, 0.0), body_mat, Vector3.ZERO, 24)
	# Recessed top lid
	_add_mesh_cyl(drum_root, "TopLid", R - 0.018, 0.014, Vector3(0.0, H - 0.022, 0.0), body_mat, Vector3.ZERO, 24)

	# Top & bottom rolled chimes + 2 rolled stiffening hoops
	for y_ring: float in [0.014, 0.295, 0.585, H - 0.014]:
		var hoop_mi: MeshInstance3D = MeshInstance3D.new()
		hoop_mi.name = "StiffeningHoop_%d" % int(y_ring * 100.0)
		var tm: TorusMesh = TorusMesh.new()
		tm.inner_radius = R - 0.008
		tm.outer_radius = R + 0.015
		tm.rings = 24
		tm.ring_segments = 10
		hoop_mi.mesh = tm
		hoop_mi.material_override = body_mat
		hoop_mi.position = Vector3(0.0, y_ring, 0.0)
		drum_root.add_child(hoop_mi)

	# Brass bung plugs on top lid
	_add_mesh_cyl(drum_root, "BrassBungMain", 0.026, 0.022, Vector3(0.11, H - 0.010, 0.06), _mat_brass, Vector3.ZERO, 6)
	if not include_pump_bung:
		_add_mesh_cyl(drum_root, "BrassBungVent", 0.016, 0.020, Vector3(-0.12, H - 0.010, -0.07), _mat_brass, Vector3.ZERO, 6)

	# Flush front stencil plaque "МАСЛО Тп-22" mounted on dark backing plate (+Z local, deep enough to seat cleanly into cylinder curvature)
	_add_mesh_box(drum_root, "StencilPlateBack", Vector3(0.28, 0.13, 0.060), Vector3(0.0, 0.44, R - 0.024), _mat_dark_iron)
	var lbl: Label3D = Label3D.new()
	lbl.name = "OilDrumStencilLabel"
	lbl.text = "МАСЛО\nТп-22"
	lbl.font = _get_cyrillic_font()
	lbl.font_size = 42
	lbl.pixel_size = 0.00125
	lbl.modulate = Color("#e2d7bc")
	lbl.outline_size = 3
	lbl.outline_modulate = Color("#141414")
	lbl.shaded = true
	lbl.position = Vector3(0.0, 0.44, R + 0.010)
	drum_root.add_child(lbl)


func _build_mechanics_cart(parent: Node3D) -> void:
	var cart: Node3D = Node3D.new()
	cart.name = "MechanicsToolCart_PTN1"
	cart.position = Vector3(7.15, 0.0, 12.55)
	cart.rotation_degrees = Vector3(0.0, -22.0, 0.0)
	parent.add_child(cart)

	const CART_W: float = 0.94
	const CART_D: float = 0.54
	const WHEEL_R: float = 0.065

	# 4 Rubber-tired caster wheels strictly grounded at Y = 0.0 (wheel center Y = 0.065!)
	for cx: float in [-0.40, 0.40]:
		for cz: float in [-0.20, 0.20]:
			var tag: String = "%d_%d" % [int(cx * 100.0), int(cz * 100.0)]
			_add_mesh_cyl(cart, "CasterTire_%s" % tag, WHEEL_R, 0.036, Vector3(cx, WHEEL_R, cz), _mat_rubber_black, Vector3(90.0, 0.0, 0.0), 16)
			_add_mesh_cyl(cart, "CasterHub_%s" % tag, 0.034, 0.042, Vector3(cx, WHEEL_R, cz), _mat_forged_steel, Vector3(90.0, 0.0, 0.0), 12)
			_add_mesh_box(cart, "CasterFork_%s" % tag, Vector3(0.055, 0.095, 0.052), Vector3(cx, 0.112, cz), _mat_forged_steel)
			_add_mesh_box(cart, "CasterPlate_%s" % tag, Vector3(0.085, 0.014, 0.085), Vector3(cx, 0.162, cz), _mat_dark_iron)

	# 4 Corner angle-iron uprights (Y = 0.165 .. 0.885)
	for ux: float in [-CART_W * 0.5 + 0.018, CART_W * 0.5 - 0.018]:
		for uz: float in [-CART_D * 0.5 + 0.018, CART_D * 0.5 - 0.018]:
			_add_mesh_box(
				cart,
				"CartUpright_%d_%d" % [int(ux * 100.0), int(uz * 100.0)],
				Vector3(0.036, 0.72, 0.036),
				Vector3(ux, 0.525, uz),
				_mat_dark_iron
			)

	# Lower & upper lipped steel tool trays
	for ti: int in range(2):
		var ty: float = 0.22 if ti == 0 else 0.82
		_add_mesh_box(cart, "TrayFloor_%d" % ti, Vector3(CART_W, 0.018, CART_D), Vector3(0.0, ty, 0.0), _mat_soviet_olive)
		_add_mesh_box(cart, "TrayLipN_%d" % ti, Vector3(CART_W, 0.055, 0.018), Vector3(0.0, ty + 0.028, -CART_D * 0.5 + 0.009), _mat_soviet_olive)
		_add_mesh_box(cart, "TrayLipS_%d" % ti, Vector3(CART_W, 0.055, 0.018), Vector3(0.0, ty + 0.028, CART_D * 0.5 - 0.009), _mat_soviet_olive)
		_add_mesh_box(cart, "TrayLipW_%d" % ti, Vector3(0.018, 0.055, CART_D - 0.036), Vector3(-CART_W * 0.5 + 0.009, ty + 0.028, 0.0), _mat_soviet_olive)
		_add_mesh_box(cart, "TrayLipE_%d" % ti, Vector3(0.018, 0.055, CART_D - 0.036), Vector3(CART_W * 0.5 - 0.009, ty + 0.028, 0.0), _mat_soviet_olive)

	# Tubular side push handle on +X end via SurfaceTool swept tube
	var handle_pts: Array[Vector3] = [
		Vector3(CART_W * 0.5 - 0.01, 0.82, -0.22),
		Vector3(CART_W * 0.5 + 0.09, 0.90, -0.22),
		Vector3(CART_W * 0.5 + 0.12, 0.93, -0.18),
		Vector3(CART_W * 0.5 + 0.12, 0.93, 0.18),
		Vector3(CART_W * 0.5 + 0.09, 0.90, 0.22),
		Vector3(CART_W * 0.5 - 0.01, 0.82, 0.22),
	]
	var handle_mi: MeshInstance3D = MeshInstance3D.new()
	handle_mi.name = "CartPushHandle"
	handle_mi.mesh = _build_swept_tube_mesh(handle_pts, 0.015, 10, true)
	handle_mi.material_override = _mat_forged_steel
	cart.add_child(handle_mi)

	# Upper Tray Clutter (seated cleanly on Y = 0.829):
	# 1) Wooden slotted cradle + 3 spare white glazed porcelain HV cartridge fuses (ПК-6)
	const TRAY_TOP_Y: float = 0.829
	_add_mesh_box(cart, "FuseCradleBase", Vector3(0.30, 0.016, 0.26), Vector3(-0.22, TRAY_TOP_Y + 0.008, -0.06), _mat_wood_cradle)
	for cx_off: float in [-0.11, 0.11]:
		_add_mesh_box(cart, "FuseCradleRail_%d" % int(cx_off * 100.0), Vector3(0.024, 0.036, 0.26), Vector3(-0.22 + cx_off, TRAY_TOP_Y + 0.024, -0.06), _mat_wood_cradle)

	for fi: int in range(3):
		var fz: float = -0.14 + float(fi) * 0.08
		var fy: float = TRAY_TOP_Y + 0.044
		_add_mesh_cyl(cart, "SpareHVFusePorcelain_%d" % fi, 0.027, 0.28, Vector3(-0.22, fy, fz), _mat_porcelain_white, Vector3(0.0, 0.0, 90.0), 16)
		_add_mesh_cyl(cart, "SpareHVFuseCapL_%d" % fi, 0.030, 0.044, Vector3(-0.37, fy, fz), _mat_copper, Vector3(0.0, 0.0, 90.0), 16)
		_add_mesh_cyl(cart, "SpareHVFuseCapR_%d" % fi, 0.030, 0.044, Vector3(-0.07, fy, fz), _mat_copper, Vector3(0.0, 0.0, 90.0), 16)

	# 2) 2 Heavy forged steel open-end flange wrenches resting flat on upper tray
	_build_open_end_wrench(cart, "FlangeWrench_01", Vector3(0.18, TRAY_TOP_Y + 0.009, 0.06), 14.0, 0.42, 0.048)
	_build_open_end_wrench(cart, "FlangeWrench_02", Vector3(0.24, TRAY_TOP_Y + 0.009, -0.08), -28.0, 0.36, 0.040)

	# 3) Brass pump oil can on upper tray
	_add_mesh_cyl(cart, "BrassOilCanBody", 0.048, 0.085, Vector3(-0.26, TRAY_TOP_Y + 0.042, 0.16), _mat_brass, Vector3.ZERO, 14)
	_add_mesh_cone(cart, "BrassOilCanDome", 0.018, 0.048, 0.035, Vector3(-0.26, TRAY_TOP_Y + 0.10, 0.16), _mat_brass, Vector3.ZERO, 14)
	var oil_spout_pts: Array[Vector3] = [
		Vector3(-0.26, TRAY_TOP_Y + 0.115, 0.16),
		Vector3(-0.21, TRAY_TOP_Y + 0.17, 0.15),
		Vector3(-0.15, TRAY_TOP_Y + 0.19, 0.14),
	]
	var oil_spout: MeshInstance3D = MeshInstance3D.new()
	oil_spout.name = "BrassOilCanSpout"
	oil_spout.mesh = _build_swept_tube_mesh(oil_spout_pts, 0.0045, 8, true)
	oil_spout.material_override = _mat_brass
	cart.add_child(oil_spout)

	# 4) Night-shift operator clipboard + aged log sheet ("ЖУРНАЛ СМЕНЫ") & brushed aluminum thermos on upper tray!
	var mat_board: StandardMaterial3D = StandardMaterial3D.new()
	mat_board.albedo_color = Color("#4a3420")
	mat_board.roughness = 0.78
	var mat_paper: StandardMaterial3D = StandardMaterial3D.new()
	mat_paper.albedo_color = Sector84Types.COLOR_TRACTOR_PAPER
	mat_paper.roughness = 0.86
	var mat_aluminum: StandardMaterial3D = StandardMaterial3D.new()
	mat_aluminum.albedo_color = Color("#adb5ba")
	mat_aluminum.metallic = 0.88
	mat_aluminum.roughness = 0.30

	var clip_root: Node3D = Node3D.new()
	clip_root.name = "ShiftClipboard"
	clip_root.position = Vector3(0.02, TRAY_TOP_Y + 0.006, 0.11)
	clip_root.rotation_degrees = Vector3(0.0, 18.0, 0.0)
	cart.add_child(clip_root)
	_add_mesh_box(clip_root, "ClipboardMasonite", Vector3(0.22, 0.008, 0.29), Vector3.ZERO, mat_board)
	_add_mesh_box(clip_root, "ClipboardSheet", Vector3(0.19, 0.003, 0.25), Vector3(0.0, 0.006, 0.01), mat_paper)
	_add_mesh_box(clip_root, "ClipboardSteelClip", Vector3(0.085, 0.016, 0.026), Vector3(0.0, 0.014, -0.125), _mat_forged_steel)
	var clip_lbl: Label3D = Label3D.new()
	clip_lbl.name = "ClipboardHeader"
	clip_lbl.text = "ЖУРНАЛ СМЕНЫ\nПТН-1 • К-500"
	clip_lbl.font = _get_cyrillic_font()
	clip_lbl.font_size = 24
	clip_lbl.pixel_size = 0.00072
	clip_lbl.modulate = Color("#1d201e")
	clip_lbl.outline_size = 0
	clip_lbl.shaded = true
	clip_lbl.position = Vector3(0.0, 0.010, -0.055)
	clip_lbl.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	clip_root.add_child(clip_lbl)

	# Ribbed brushed-aluminum Soviet night-shift vacuum thermos + screw-on Bakelite cup cap
	var therm_pos: Vector3 = Vector3(0.35, TRAY_TOP_Y, 0.14)
	_add_mesh_cyl(cart, "AluminumThermosBody", 0.044, 0.21, therm_pos + Vector3(0.0, 0.105, 0.0), mat_aluminum, Vector3.ZERO, 16)
	_add_mesh_cyl(cart, "AluminumThermosRibA", 0.0465, 0.010, therm_pos + Vector3(0.0, 0.055, 0.0), mat_aluminum, Vector3.ZERO, 16)
	_add_mesh_cyl(cart, "AluminumThermosRibB", 0.0465, 0.010, therm_pos + Vector3(0.0, 0.155, 0.0), mat_aluminum, Vector3.ZERO, 16)
	_add_mesh_cone(cart, "AluminumThermosShoulder", 0.030, 0.044, 0.028, therm_pos + Vector3(0.0, 0.224, 0.0), mat_aluminum, Vector3.ZERO, 16)
	_add_mesh_cyl(cart, "AluminumThermosBakeliteCup", 0.042, 0.062, therm_pos + Vector3(0.0, 0.262, 0.0), _mat_rubber_black, Vector3.ZERO, 16)
	_add_mesh_box(cart, "AluminumThermosHandle", Vector3(0.016, 0.11, 0.032), therm_pos + Vector3(0.052, 0.12, 0.0), _mat_rubber_black)

	# Lower Tray Clutter (Y = 0.229)
	const TRAY_BOT_Y: float = 0.229
	_add_mesh_box(cart, "LowerTrayShopRag", Vector3(0.24, 0.024, 0.18), Vector3(-0.20, TRAY_BOT_Y + 0.012, 0.05), _mat_alarm_red, Vector3(0.0, 12.0, 0.0))
	_add_mesh_cyl(cart, "LowerTraySpareFlange", 0.115, 0.032, Vector3(0.18, TRAY_BOT_Y + 0.016, -0.04), _mat_rusted_steel, Vector3.ZERO, 16)

	_add_box_proxy("MechanicCartProxy", Vector3(0.98, 0.92, 0.58), Vector3(7.15, 0.46, 12.55), Vector3(0.0, -22.0, 0.0))


func _build_open_end_wrench(
	parent: Node3D,
	wname: String,
	pos: Vector3,
	yaw_deg: float,
	length: float,
	jaw_w: float
) -> void:
	var w_root: Node3D = Node3D.new()
	w_root.name = wname
	w_root.position = pos
	w_root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(w_root)

	_add_mesh_box(w_root, "Shank", Vector3(length, 0.014, jaw_w * 0.44), Vector3.ZERO, _mat_forged_steel)
	for end_sign: float in [-1.0, 1.0]:
		var ex: float = end_sign * (length * 0.5 + jaw_w * 0.28)
		var head: Node3D = Node3D.new()
		head.name = "Head_%d" % int(end_sign)
		head.position = Vector3(ex, 0.0, 0.0)
		head.rotation_degrees = Vector3(0.0, end_sign * 15.0, 0.0)
		w_root.add_child(head)
		_add_mesh_box(head, "Neck", Vector3(jaw_w * 0.65, 0.016, jaw_w * 0.95), Vector3(-end_sign * jaw_w * 0.18, 0.0, 0.0), _mat_forged_steel)
		_add_mesh_box(head, "ProngA", Vector3(jaw_w * 0.72, 0.016, jaw_w * 0.26), Vector3(end_sign * jaw_w * 0.30, 0.0, jaw_w * 0.34), _mat_forged_steel)
		_add_mesh_box(head, "ProngB", Vector3(jaw_w * 0.72, 0.016, jaw_w * 0.26), Vector3(end_sign * jaw_w * 0.30, 0.0, -jaw_w * 0.34), _mat_forged_steel)


func _build_wall_coiled_hose(parent: Node3D) -> void:
	# Note: HVSwitchgear6kV3D's Maintenance Door (ВЫХОД) sits at World Z = 13.32..14.58.
	# Mounting flush on the East dado wall at Z = 15.48 (between exit door Z <= 14.58 and
	# switchgear cabinet Z >= 16.43, clear of drums Z <= 13.94) keeps it 100% collision-free!
	var hose_root: Node3D = Node3D.new()
	hose_root.name = "WallMountedCoiledHose"
	hose_root.position = Vector3(11.94, 1.42, 15.48)
	parent.add_child(hose_root)

	# Cast-iron wall backing plate flush against East dado face (X = 11.96)
	_add_mesh_box(hose_root, "HoseWallPlate", Vector3(0.032, 0.52, 0.44), Vector3(0.004, 0.0, 0.0), _mat_dark_iron)
	for by: float in [-0.21, 0.21]:
		for bz: float in [-0.17, 0.17]:
			_brass_bolt_transforms.append(
				Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(11.922, 1.42 + by, 15.48 + bz))
			)

	# Arched cast-iron hose saddle + outer retainer lip
	_add_mesh_cyl(hose_root, "SaddleDrum", 0.145, 0.22, Vector3(-0.11, 0.03, 0.0), _mat_dark_iron, Vector3(0.0, 0.0, 90.0), 18)
	_add_mesh_cyl(hose_root, "SaddleFrontFlange", 0.185, 0.018, Vector3(-0.22, 0.03, 0.0), _mat_dark_iron, Vector3(0.0, 0.0, 90.0), 18)

	# Vertical galvanized steel supply riser pipe grounded at Y = 0.0 + brass angle shutoff valve
	_add_mesh_cyl(hose_root, "SupplyFloorFlange", 0.068, 0.026, Vector3(-0.04, -1.42 + 0.013, -0.30), _mat_dark_iron, Vector3.ZERO, 14)
	_add_mesh_cyl(hose_root, "SupplyRiserPipe", 0.020, 1.24, Vector3(-0.04, -1.42 + 0.62, -0.30), _mat_galvanized_steel, Vector3.ZERO, 12)
	_add_mesh_box(hose_root, "SupplyWallClamp", Vector3(0.075, 0.038, 0.085), Vector3(-0.02, -0.78, -0.30), _mat_dark_iron)

	# Machined brass angle shutoff valve + red cast-iron handwheel
	_add_mesh_cyl(hose_root, "BrassValveBody", 0.038, 0.11, Vector3(-0.04, -0.18, -0.30), _mat_brass, Vector3.ZERO, 12)
	_add_mesh_cyl(hose_root, "BrassValveSpindle", 0.014, 0.08, Vector3(-0.09, -0.18, -0.30), _mat_brass, Vector3(0.0, 0.0, 90.0), 10)
	var wheel_mi: MeshInstance3D = MeshInstance3D.new()
	wheel_mi.name = "ValveHandwheel"
	var wtm: TorusMesh = TorusMesh.new()
	wtm.inner_radius = 0.065
	wtm.outer_radius = 0.085
	wtm.rings = 18
	wtm.ring_segments = 8
	wheel_mi.mesh = wtm
	wheel_mi.material_override = _mat_alarm_red
	wheel_mi.position = Vector3(-0.13, -0.18, -0.30)
	wheel_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	hose_root.add_child(wheel_mi)

	# 7-Turn Helical Black Rubber Hose Coil (SurfaceTool swept tube)
	var hose_pts: Array[Vector3] = []
	# Inlet lead from brass shutoff valve up onto saddle
	hose_pts.append(Vector3(-0.04, -0.13, -0.30))
	hose_pts.append(Vector3(-0.05, -0.02, -0.26))

	var turns: int = 7
	var pts_per_turn: int = 20
	var total_steps: int = turns * pts_per_turn
	for hi: int in range(total_steps + 1):
		var t: float = float(hi) / float(total_steps)
		var ang: float = t * float(turns) * TAU - PI * 0.55
		var rx: float = lerpf(-0.035, -0.185, t)
		var ry: float = -0.10 + sin(ang) * 0.245
		var rz: float = cos(ang) * 0.215
		hose_pts.append(Vector3(rx, ry, rz))

	# Outlet tail rising to brass jet nozzle clip
	hose_pts.append(Vector3(-0.14, 0.06, 0.22))
	hose_pts.append(Vector3(-0.10, 0.14, 0.24))

	var hose_mi: MeshInstance3D = MeshInstance3D.new()
	hose_mi.name = "CoiledRubberHoseMesh"
	hose_mi.mesh = _build_swept_tube_mesh(hose_pts, 0.016, 10, false)
	hose_mi.material_override = _mat_rubber_black
	hose_root.add_child(hose_mi)

	# Machined brass jet nozzle clipped neatly to saddle side
	_add_mesh_box(hose_root, "NozzleClipBracket", Vector3(0.04, 0.04, 0.04), Vector3(-0.06, 0.14, 0.24), _mat_forged_steel)
	_add_mesh_cyl(hose_root, "BrassNozzleGrip", 0.022, 0.09, Vector3(-0.10, 0.19, 0.24), _mat_brass, Vector3.ZERO, 12)
	_add_mesh_cone(hose_root, "BrassNozzleTip", 0.008, 0.020, 0.11, Vector3(-0.10, 0.29, 0.24), _mat_brass, Vector3.ZERO, 12)

	_add_box_proxy("WallCoiledHoseProxy", Vector3(0.32, 0.90, 0.74), Vector3(11.80, 1.28, 15.48))


# ==============================================================================
# 5. FLOOR POWER CABLES & BOLTED YELLOW/BLACK RUBBER CABLE RAMPS
# ==============================================================================
func _build_floor_power_cables_and_ramps(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "FloorPowerCablesAndRamps"
	parent.add_child(root)

	# Heavy black rubber power cable snaking from TripodWorkLamp3D (2.68, 1.35, 9.45) across deck,
	# down East concrete curb, straight lengthwise THROUGH Cable Ramp #1 & #2, and up into HVSwitchgear6kV3D!
	var tripod_cable_pts: Array[Vector3] = [
		Vector3(2.68, 1.375, 9.45),
		Vector3(3.05, 1.375, 10.25),
		Vector3(3.48, 1.375, 11.40),
		Vector3(3.64, 1.375, 12.65),
		Vector3(3.74, 1.375, 13.70),
		Vector3(3.84, 1.32, 13.78),
		Vector3(3.84, 0.45, 13.84),
		Vector3(3.92, 0.020, 13.94),
		Vector3(4.24, 0.020, 14.49),
		Vector3(4.82, 0.020, 14.88),  # Runs lengthwise INSIDE Cable Ramp #1 (yaw = -34 deg)!
		Vector3(5.38, 0.020, 15.26),
		Vector3(5.80, 0.026, 15.38),  # Hugs flush over East drainage grate curb
		Vector3(6.55, 0.020, 15.56),
		Vector3(7.55, 0.020, 15.78),
		Vector3(8.55, 0.020, 15.93),
		Vector3(9.35, 0.020, 16.16),  # Runs lengthwise INSIDE Cable Ramp #2 (yaw = -16 deg)!
		Vector3(10.18, 0.020, 16.40),
		Vector3(11.15, 0.020, 16.72),
		Vector3(11.66, 0.026, 16.84),
		Vector3(11.74, 0.45, 16.84),
		Vector3(11.78, 0.92, 16.84),
	]
	var tc_mi: MeshInstance3D = MeshInstance3D.new()
	tc_mi.name = "TripodFeederPowerCable"
	tc_mi.mesh = _build_swept_tube_mesh(tripod_cable_pts, 0.017, 10, false)
	tc_mi.material_override = _mat_rubber_black
	root.add_child(tc_mi)

	# Second heavy armored rubber power cable exiting HV Switchgear bottom gland toward PTN-1 skid
	var hv_cable_pts: Array[Vector3] = [
		Vector3(11.78, 0.92, 17.08),
		Vector3(11.74, 0.42, 17.08),
		Vector3(11.62, 0.020, 17.08),
		Vector3(10.85, 0.020, 16.82),
		Vector3(10.12, 0.020, 16.46),
		Vector3(9.35, 0.020, 16.24),  # Parallel pass lengthwise INSIDE Cable Ramp #2 (yaw = -16 deg)!
		Vector3(8.62, 0.020, 16.03),
		Vector3(8.35, 0.020, 14.85),
		Vector3(8.15, 0.020, 13.45),
		Vector3(8.10, 0.020, 11.75),
		Vector3(8.10, 0.34, 11.45),
	]
	var hc_mi: MeshInstance3D = MeshInstance3D.new()
	hc_mi.name = "HVToPTN1ArmoredCable"
	hc_mi.mesh = _build_swept_tube_mesh(hv_cable_pts, 0.019, 10, false)
	hc_mi.material_override = _mat_rubber_black
	root.add_child(hc_mi)

	# Bolted Yellow/Black Ribbed Rubber Cable Ramps aligned EXACTLY along cable axes (negative yaw for +X/+Z!)
	_build_rubber_cable_ramp(root, "RubberCableRamp_EastAisle", Vector3(4.82, 0.0, 14.88), -34.0, 1.12)
	_build_rubber_cable_ramp(root, "RubberCableRamp_HVBay", Vector3(9.35, 0.0, 16.20), -16.0, 1.24)


func _build_rubber_cable_ramp(parent: Node3D, ramp_name: String, pos: Vector3, yaw_deg: float, length: float) -> void:
	var r_root: Node3D = Node3D.new()
	r_root.name = ramp_name
	r_root.position = pos
	r_root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(r_root)

	# Center flat bridge crown + sloped rubber side aprons (length along X, crossing width along Z)
	_add_mesh_box(r_root, "RampCrownBlack", Vector3(length, 0.048, 0.16), Vector3(0.0, 0.024, 0.0), _mat_rubber_black)
	_add_mesh_box(r_root, "RampShoulderN", Vector3(length, 0.028, 0.14), Vector3(0.0, 0.014, -0.14), _mat_rubber_black, Vector3(13.0, 0.0, 0.0))
	_add_mesh_box(r_root, "RampShoulderS", Vector3(length, 0.028, 0.14), Vector3(0.0, 0.014, 0.14), _mat_rubber_black, Vector3(-13.0, 0.0, 0.0))

	# Hinged weathered hazard-yellow ribbed lid segments alternating with black rubber cleats
	var seg_cnt: int = 4
	var seg_w: float = (length - 0.10) / float(seg_cnt)
	for si: int in range(seg_cnt):
		var sx: float = -length * 0.5 + 0.05 + (float(si) + 0.5) * seg_w
		var mat_seg: Material = _mat_hazard_yellow if (si % 2 == 0) else _mat_rubber_black
		_add_mesh_box(r_root, "RampTreadSeg_%d" % si, Vector3(seg_w - 0.014, 0.012, 0.145), Vector3(sx, 0.052, 0.0), mat_seg)

	# 6 Bolted floor anchor bolts clamping ramp flanges flush to concrete floor
	var ramp_xform: Transform3D = Transform3D(Basis(Vector3.UP, deg_to_rad(yaw_deg)), pos)
	for bx: float in [-length * 0.44, 0.0, length * 0.44]:
		for bz: float in [-0.19, 0.19]:
			_bolt_transforms.append(ramp_xform * Transform3D(Basis.IDENTITY, Vector3(bx, 0.016, bz)))


# ==============================================================================
# 6. SOVIET FIRE STATION BOARD ("ПОЖАРНЫЙ ЩИТ") ON EAST CONCRETE PILLAR
# ==============================================================================
func _make_fire_board_panel_texture() -> ImageTexture:
	var w: int = 128
	var h: int = 128
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var base_c: Color = Color("#6e6656")
	var grime_c: Color = Color("#3a362d")
	var border_red: Color = Color("#7d1c16")
	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var ux: float = float(x) / float(w - 1)
			var n: float = fposmod(sin(float(x) * 15.7 + float(y) * 63.1) * 31942.7, 1.0)
			var streak: float = 0.5 + 0.5 * sin(ux * 19.0 + sin(vy * 7.0) * 1.5)
			var edge_d: float = minf(minf(ux, 1.0 - ux), minf(vy, 1.0 - vy))
			var col: Color = base_c.lerp(grime_c, clampf((1.0 - edge_d * 5.0) * 0.55 + streak * 0.25 + n * 0.14, 0.0, 0.72))
			# Inner stenciled Soviet crimson perimeter pinstripe
			if edge_d > 0.045 and edge_d < 0.068:
				col = col.lerp(border_red, 0.82)
			img.set_pixel(x, y, col)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _build_soviet_fire_station_board(parent: Node3D) -> void:
	# Mounted flush on West face of East Concrete Pillar b_idx=1 (X = 10.94, Y = 1.94, Z = 19.0)
	# Uses the new 128-Part Blender 5.3 CAD SovietFireStation3D (BasisU =2, battle-worn crimson PBR!)
	var board: SovietFireStation3D = SovietFireStation3D.new()
	board.name = "SovietFireStationBoard"
	board.position = Vector3(10.94, 1.94, 19.00)
	parent.add_child(board)
	_bolt_count += board.get_bolt_instance_count()

	_add_box_proxy("FireStationBoardProxy", Vector3(0.28, 1.08, 0.98), Vector3(10.84, 1.94, 19.00))


func _make_dp64_meter_texture() -> ImageTexture:
	var w: int = 128
	var h: int = 96
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color("#152019"))
	for x: int in range(w):
		for y: int in range(h):
			if x < 5 or x >= w - 5 or y < 5 or y >= h - 5:
				img.set_pixel(x, y, Color("#0c100e"))
	var cx: float = 64.0
	var cy: float = 78.0
	for i: int in range(25):
		var frac: float = float(i) / 24.0
		var ang: float = lerpf(-PI * 0.80, -PI * 0.20, frac)
		var r0: float = 34.0 if (i % 4 == 0) else 42.0
		var r1: float = 54.0
		var col: Color = Color("#ff2a2a") if frac > 0.72 else Color("#33ff66")
		for s: int in range(18):
			var rr: float = lerpf(r0, r1, float(s) / 17.0)
			var px: int = int(round(cx + cos(ang) * rr))
			var py: int = int(round(cy + sin(ang) * rr))
			for ox: int in range(-1, 2):
				for oy: int in range(-1, 2):
					if px + ox >= 0 and px + ox < w and py + oy >= 0 and py + oy < h:
						img.set_pixel(px + ox, py + oy, col)
	var nang: float = lerpf(-PI * 0.80, -PI * 0.20, 0.28)
	for s: int in range(48):
		var px: int = int(round(cx + cos(nang) * float(s)))
		var py: int = int(round(cy + sin(nang) * float(s)))
		for ox: int in range(-2, 3):
			for oy: int in range(-2, 3):
				if px + ox >= 0 and px + ox < w and py + oy >= 0 and py + oy < h:
					img.set_pixel(px + ox, py + oy, Color("#ffb000"))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


# ==============================================================================
# 7. BAKELITE WALL INTERCOM ("ДИСПЕТЧЕР") + ANALOG WALL CLOCK & DOSIMETER PANEL
# ==============================================================================
func _make_analog_clock_dial_texture() -> ImageTexture:
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var bg: Color = Color("#d8cfb4")
	var ink: Color = Color("#181a18")
	var red: Color = Color("#a8221c")
	var cx: float = 64.0
	var cy: float = 64.0
	for y: int in range(sz):
		for x: int in range(sz):
			var dx: float = float(x) - cx
			var dy: float = float(y) - cy
			var r: float = sqrt(dx * dx + dy * dy)
			var stain: float = 0.90 + 0.10 * sin(float(x) * 0.18 + float(y) * 0.14)
			var col: Color = bg * stain
			if r > 61.5:
				col = Color(0.0, 0.0, 0.0, 0.0)
			elif r > 57.0:
				col = ink
			img.set_pixel(x, y, col)

	# 12 Soviet industrial hour ticks + 4 bold cardinal ticks
	for hi: int in range(12):
		var a: float = TAU * float(hi) / 12.0
		var is_card: bool = (hi % 3 == 0)
		var r_in: float = 42.0 if is_card else 47.0
		var r_out: float = 55.0
		var half_w: int = 2 if is_card else 1
		for s: int in range(16):
			var rr: float = lerpf(r_in, r_out, float(s) / 15.0)
			var px: int = int(round(cx + sin(a) * rr))
			var py: int = int(round(cy - cos(a) * rr))
			for oy: int in range(-half_w, half_w + 1):
				for ox: int in range(-half_w, half_w + 1):
					if px + ox >= 0 and px + ox < sz and py + oy >= 0 and py + oy < sz:
						img.set_pixel(px + ox, py + oy, ink)

	# Clock hands frozen on 03:17 night-shift hour + crimson second hand
	var hands: Array[Array] = [
		[deg_to_rad(98.5), 32.0, 2, ink],
		[deg_to_rad(102.0), 46.0, 1, ink],
		[deg_to_rad(228.0), 48.0, 1, red],
	]
	for hspec: Array in hands:
		var ang: float = float(hspec[0])
		var hlen: float = float(hspec[1])
		var hw: int = int(hspec[2])
		var hc: Color = hspec[3] as Color
		for s: int in range(int(hlen)):
			var px: int = int(round(cx + sin(ang) * float(s)))
			var py: int = int(round(cy - cos(ang) * float(s)))
			for oy: int in range(-hw, hw + 1):
				for ox: int in range(-hw, hw + 1):
					if px + ox >= 0 and px + ox < sz and py + oy >= 0 and py + oy < sz:
						img.set_pixel(px + ox, py + oy, hc)

	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _build_intercom_clock_and_dosimeter(parent: Node3D) -> void:
	# Mounted flush on East dado wall right beside the "ВЫХОД" maintenance door (X = 11.95, Z = 13.10)
	# Unobstructed above Oil Drum 02 (Y <= 0.90) and clearly visible right beside "ВЫХОД" in Shot 05!
	var panel_root: Node3D = Node3D.new()
	panel_root.name = "WallIntercomClockDosimeter"
	panel_root.position = Vector3(11.95, 0.0, 13.10)
	parent.add_child(panel_root)

	var mat_bakelite: StandardMaterial3D = StandardMaterial3D.new()
	mat_bakelite.albedo_color = Color("#161717")
	mat_bakelite.roughness = 0.28
	mat_bakelite.metallic = 0.06

	var mat_jewel_green: StandardMaterial3D = StandardMaterial3D.new()
	mat_jewel_green.albedo_color = Color("#24cc55")
	mat_jewel_green.emission_enabled = true
	mat_jewel_green.emission = Color("#24cc55")
	mat_jewel_green.emission_energy_multiplier = 1.8

	var mat_jewel_amber: StandardMaterial3D = StandardMaterial3D.new()
	mat_jewel_amber.albedo_color = Color("#ffb000")
	mat_jewel_amber.emission_enabled = true
	mat_jewel_amber.emission = Color("#ffb000")
	mat_jewel_amber.emission_energy_multiplier = 1.6

	# 1. Bakelite Wall Intercom ("ДИСПЕТЧЕР") at Y = 1.32
	var ic: Node3D = Node3D.new()
	ic.name = "BakeliteWallIntercom"
	ic.position = Vector3(0.0, 1.32, 0.0)
	panel_root.add_child(ic)

	_add_mesh_box(ic, "IntercomBackplate", Vector3(0.022, 0.34, 0.26), Vector3(-0.011, 0.0, 0.0), _mat_dark_iron)
	_add_mesh_box(ic, "IntercomBakeliteBox", Vector3(0.095, 0.28, 0.20), Vector3(-0.062, 0.0, 0.0), mat_bakelite)
	_add_mesh_cyl(ic, "IntercomSpeakerGrille", 0.056, 0.016, Vector3(-0.112, 0.045, 0.0), _mat_forged_steel, Vector3(0.0, 0.0, 90.0), 16)
	_add_mesh_cyl(ic, "IntercomCallButton", 0.014, 0.018, Vector3(-0.114, -0.062, -0.036), _mat_brass, Vector3(0.0, 0.0, 90.0), 12)
	_add_mesh_sphere(ic, "IntercomPilotJewel", 0.010, Vector3(-0.114, -0.062, 0.036), mat_jewel_amber, 10)
	# Flush stamped nameplate "ДИСПЕТЧЕР"
	_add_mesh_box(ic, "IntercomNamePlate", Vector3(0.010, 0.044, 0.165), Vector3(-0.112, -0.106, 0.0), _mat_dark_iron)
	var ic_lbl: Label3D = Label3D.new()
	ic_lbl.name = "IntercomLabel"
	ic_lbl.text = "ДИСПЕТЧЕР"
	ic_lbl.font = _get_cyrillic_font()
	ic_lbl.font_size = 28
	ic_lbl.pixel_size = 0.00072
	ic_lbl.modulate = Color("#efe2c2")
	ic_lbl.outline_size = 1
	ic_lbl.outline_modulate = Color("#0c0d0c")
	ic_lbl.shaded = true
	ic_lbl.position = Vector3(-0.119, -0.106, 0.0)
	ic_lbl.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	ic.add_child(ic_lbl)

	# Bakelite Handset resting on steel side cradle + coiled helical cord!
	_add_mesh_box(ic, "HandsetCradleHook", Vector3(0.035, 0.045, 0.050), Vector3(-0.072, 0.08, -0.112), _mat_forged_steel)
	_add_mesh_cyl(ic, "HandsetGrip", 0.016, 0.19, Vector3(-0.085, 0.0, -0.128), mat_bakelite, Vector3.ZERO, 12)
	_add_mesh_cyl(ic, "HandsetEarCap", 0.028, 0.040, Vector3(-0.085, 0.085, -0.118), mat_bakelite, Vector3(0.0, 0.0, 90.0), 12)
	_add_mesh_cyl(ic, "HandsetMouthCap", 0.028, 0.040, Vector3(-0.085, -0.085, -0.118), mat_bakelite, Vector3(0.0, 0.0, 90.0), 12)
	var cord_pts: Array[Vector3] = []
	for ci: int in range(18):
		var t: float = float(ci) / 17.0
		var ang: float = t * TAU * 5.0
		var cx: float = -0.085 + cos(ang) * 0.012
		var cy: float = lerpf(-0.105, -0.26, t) + sin(t * PI) * (-0.04)
		var cz: float = lerpf(-0.122, -0.02, t) + sin(ang) * 0.012
		cord_pts.append(Vector3(cx, cy, cz))
	var cord_mi: MeshInstance3D = MeshInstance3D.new()
	cord_mi.name = "IntercomCoiledCord"
	cord_mi.mesh = _build_swept_tube_mesh(cord_pts, 0.0042, 6, false)
	cord_mi.material_override = _mat_rubber_black
	ic.add_child(cord_mi)

	# 2. Wall Dosimeter Panel ("ДП-64") at Y = 1.72 with Real Nearest-Filtered Meter Dial, Toggle Switches & Conduit
	var dos: Node3D = Node3D.new()
	dos.name = "WallDosimeterDP64"
	dos.position = Vector3(0.0, 1.72, 0.0)
	panel_root.add_child(dos)

	_add_mesh_box(dos, "DosimeterChassis", Vector3(0.085, 0.22, 0.24), Vector3(-0.044, 0.0, 0.0), _mat_soviet_olive)
	_add_mesh_box(dos, "DosimeterDialBezel", Vector3(0.018, 0.095, 0.115), Vector3(-0.090, 0.032, -0.035), mat_bakelite)
	var mat_dos_dial: StandardMaterial3D = StandardMaterial3D.new()
	mat_dos_dial.albedo_texture = _make_dp64_meter_texture()
	mat_dos_dial.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat_dos_dial.roughness = 0.65
	mat_dos_dial.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	mat_dos_dial.emission_enabled = true
	mat_dos_dial.emission_texture = mat_dos_dial.albedo_texture
	mat_dos_dial.emission_energy_multiplier = 0.55
	_owned_quad_mats.append(mat_dos_dial)
	var dos_dial_mi: MeshInstance3D = MeshInstance3D.new()
	dos_dial_mi.name = "DosimeterDialFace"
	var d_qm: QuadMesh = QuadMesh.new()
	d_qm.size = Vector2(0.095, 0.075)
	dos_dial_mi.mesh = d_qm
	dos_dial_mi.material_override = mat_dos_dial
	dos_dial_mi.position = Vector3(-0.100, 0.032, -0.035)
	dos_dial_mi.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	dos.add_child(dos_dial_mi)

	# Knurled brass range selector with pointer bar + twin steel toggle switches + steel conduit pipe
	_add_mesh_cyl(dos, "DosimeterRangeKnob", 0.018, 0.024, Vector3(-0.094, -0.045, 0.055), _mat_brass, Vector3(0.0, 0.0, 90.0), 12)
	_add_mesh_box(dos, "DosimeterKnobPointer", Vector3(0.010, 0.028, 0.008), Vector3(-0.107, -0.040, 0.055), _mat_forged_steel, Vector3(0.0, 0.0, -28.0))
	for sw_z: float in [0.035, 0.072]:
		_add_mesh_cyl(dos, "ToggleCollar_%d" % int(sw_z * 1000.0), 0.008, 0.010, Vector3(-0.090, 0.008, sw_z), _mat_forged_steel, Vector3(0.0, 0.0, 90.0), 8)
		_add_mesh_cyl(dos, "ToggleBat_%d" % int(sw_z * 1000.0), 0.0035, 0.024, Vector3(-0.100, 0.014, sw_z), _mat_forged_steel, Vector3(0.0, 0.0, 62.0), 8)
	_add_mesh_sphere(dos, "DosimeterOKJewel", 0.011, Vector3(-0.092, 0.054, 0.068), mat_jewel_green, 10)
	_add_mesh_cyl(panel_root, "PanelSteelConduit", 0.015, 2.35, Vector3(-0.036, 2.10, 0.06), _mat_dark_iron, Vector3.ZERO, 10)
	_add_mesh_box(panel_root, "PanelConduitClamp", Vector3(0.04, 0.028, 0.06), Vector3(-0.025, 2.48, 0.06), _mat_forged_steel)
	var dos_lbl: Label3D = Label3D.new()
	dos_lbl.name = "DosimeterPlateLabel"
	dos_lbl.text = "ДП-64 • мкР/ч"
	dos_lbl.font = _get_cyrillic_font()
	dos_lbl.font_size = 24
	dos_lbl.pixel_size = 0.00068
	dos_lbl.modulate = Color("#efe2c2")
	dos_lbl.outline_size = 1
	dos_lbl.outline_modulate = Color("#0c0d0c")
	dos_lbl.shaded = true
	dos_lbl.position = Vector3(-0.092, -0.072, -0.025)
	dos_lbl.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	dos.add_child(dos_lbl)

	# 3. Soviet Industrial Analog Wall Clock at Y = 2.12
	var clk: Node3D = Node3D.new()
	clk.name = "SovietAnalogWallClock"
	clk.position = Vector3(0.0, 2.12, 0.0)
	panel_root.add_child(clk)

	_add_mesh_cyl(clk, "ClockSteelDrum", 0.168, 0.068, Vector3(-0.034, 0.0, 0.0), _mat_dark_iron, Vector3(0.0, 0.0, 90.0), 24)
	_add_mesh_cyl(clk, "ClockFrontBezel", 0.174, 0.018, Vector3(-0.068, 0.0, 0.0), _mat_forged_steel, Vector3(0.0, 0.0, 90.0), 24)
	var mat_clock_face: StandardMaterial3D = StandardMaterial3D.new()
	mat_clock_face.albedo_texture = _make_analog_clock_dial_texture()
	mat_clock_face.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat_clock_face.alpha_scissor_threshold = 0.5
	mat_clock_face.roughness = 0.45
	mat_clock_face.emission_enabled = true
	mat_clock_face.emission = Color("#5a523e")
	mat_clock_face.emission_energy_multiplier = 0.24
	var dial_mi: MeshInstance3D = MeshInstance3D.new()
	dial_mi.name = "ClockDialFace"
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.32, 0.32)
	dial_mi.mesh = qm
	dial_mi.material_override = mat_clock_face
	dial_mi.position = Vector3(-0.075, 0.0, 0.0)
	dial_mi.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	clk.add_child(dial_mi)


# ==============================================================================
# 8. SMALL HUMAN TRACES (DRAPED RAG, WET-FLOOR SIGN, HALF-OPEN INSPECTION HATCH)
# ==============================================================================
func _build_night_shift_human_traces(parent: Node3D) -> void:
	var root: Node3D = Node3D.new()
	root.name = "NightShiftHumanTraces"
	parent.add_child(root)

	# 1. Oily Shop Rag Draped Organically over K-500 East Top Handrail (X = 3.24, Y = 2.41, Z = 9.95)
	# Prominently visible in Shot 02 & Shot 03 right beside the Tripod Work Lamp in warm sodium pool!
	var mat_oily_rag: StandardMaterial3D = StandardMaterial3D.new()
	mat_oily_rag.albedo_color = Color("#6b352a")
	mat_oily_rag.roughness = 0.88
	mat_oily_rag.cull_mode = BaseMaterial3D.CULL_DISABLED

	var rag_st: SurfaceTool = SurfaceTool.new()
	rag_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rag_u_steps: int = 10
	var rag_v_steps: int = 14
	var rag_w: float = 0.26
	var rail_r: float = 0.032
	var grid: Array[Array] = []
	for iv: int in range(rag_v_steps + 1):
		var tv: float = float(iv) / float(rag_v_steps)  # 0..1 draped over top rail from West to East
		var row: Array[Vector3] = []
		for iu: int in range(rag_u_steps + 1):
			var tu: float = float(iu) / float(rag_u_steps)
			var z_off: float = (tu - 0.5) * rag_w
			var fold: float = sin(tu * PI * 3.0 + tv * 2.2) * 0.012
			var px: float = 0.0
			var py: float = 0.0
			if tv < 0.35:
				var d: float = (0.35 - tv) / 0.35
				px = -rail_r - 0.008 - d * 0.018 + fold * d
				py = -d * 0.21
			elif tv > 0.65:
				var d: float = (tv - 0.65) / 0.35
				px = rail_r + 0.008 + d * 0.022 + fold * d
				py = -d * 0.25
			else:
				var arc_t: float = (tv - 0.35) / 0.30
				var ang: float = lerpf(PI, 0.0, arc_t)
				px = cos(ang) * (rail_r + 0.008)
				py = sin(ang) * (rail_r + 0.008) + absf(fold) * 0.3
			row.append(Vector3(px, py, z_off))
		grid.append(row)

	for iv: int in range(rag_v_steps):
		var ra: Array = grid[iv]
		var rb: Array = grid[iv + 1]
		for iu: int in range(rag_u_steps):
			var p00: Vector3 = ra[iu] as Vector3
			var p10: Vector3 = ra[iu + 1] as Vector3
			var p11: Vector3 = rb[iu + 1] as Vector3
			var p01: Vector3 = rb[iu] as Vector3
			rag_st.add_vertex(p00)
			rag_st.add_vertex(p10)
			rag_st.add_vertex(p11)
			rag_st.add_vertex(p00)
			rag_st.add_vertex(p11)
			rag_st.add_vertex(p01)
	rag_st.generate_normals()
	var rag_mi: MeshInstance3D = MeshInstance3D.new()
	rag_mi.name = "DrapedOilyShopRag"
	rag_mi.mesh = rag_st.commit()
	rag_mi.material_override = mat_oily_rag
	rag_mi.position = Vector3(3.24, 2.41, 9.95)
	root.add_child(rag_mi)

	# 2. Half-Open Floor Inspection Hatch over REAL 0.34m Recessed Concrete Pit + Wrenches on a Black Rubber Mat!
	# Centered at X = 4.78, Z = 12.80 matching the exact 0.56m x 0.56m floor slab cutout in TurbineHallShell!
	var hatch: Node3D = Node3D.new()
	hatch.name = "HalfOpenInspectionHatch"
	hatch.position = Vector3(4.78, 0.0, 12.80)
	root.add_child(hatch)

	const HW: float = 0.68
	const PIT_D: float = 0.34
	var mat_pit_wall: StandardMaterial3D = StandardMaterial3D.new()
	mat_pit_wall.albedo_color = Color("#121514")
	mat_pit_wall.roughness = 0.68
	mat_pit_wall.metallic = 0.04

	# Grounded cast-iron perimeter curb collar flush at Y = 0.0 framing the 0.56m x 0.56m recessed floor opening
	_add_mesh_box(hatch, "HatchFrameN", Vector3(HW, 0.024, 0.065), Vector3(0.0, 0.012, -HW * 0.5 + 0.0325), _mat_dark_iron)
	_add_mesh_box(hatch, "HatchFrameS", Vector3(HW, 0.024, 0.065), Vector3(0.0, 0.012, HW * 0.5 - 0.0325), _mat_dark_iron)
	_add_mesh_box(hatch, "HatchFrameW", Vector3(0.065, 0.024, HW - 0.13), Vector3(-HW * 0.5 + 0.0325, 0.012, 0.0), _mat_dark_iron)
	_add_mesh_box(hatch, "HatchFrameE", Vector3(0.065, 0.024, HW - 0.13), Vector3(HW * 0.5 - 0.0325, 0.012, 0.0), _mat_dark_iron)

	# Real 0.34m-deep dark concrete utility pit (4 concrete walls + oily sump floor + recessed brass valve BELOW Y=0!)
	_add_mesh_box(hatch, "HatchPitFloor", Vector3(0.60, 0.04, 0.60), Vector3(0.0, -PIT_D, 0.0), _mat_oil_slick)
	_add_mesh_box(hatch, "HatchPitWallN", Vector3(0.60, PIT_D, 0.04), Vector3(0.0, -PIT_D * 0.5, -0.29), mat_pit_wall)
	_add_mesh_box(hatch, "HatchPitWallS", Vector3(0.60, PIT_D, 0.04), Vector3(0.0, -PIT_D * 0.5, 0.29), mat_pit_wall)
	_add_mesh_box(hatch, "HatchPitWallW", Vector3(0.04, PIT_D, 0.56), Vector3(-0.29, -PIT_D * 0.5, 0.0), mat_pit_wall)
	_add_mesh_box(hatch, "HatchPitWallE", Vector3(0.04, PIT_D, 0.56), Vector3(0.29, -PIT_D * 0.5, 0.0), mat_pit_wall)
	# Internal valve & pipe safely recessed below Y = 0.0 so the steel hatch lid can close cleanly!
	_add_mesh_cyl(hatch, "HatchInternalPipe", 0.034, 0.54, Vector3(-0.08, -0.18, 0.0), _mat_forged_steel, Vector3(90.0, 0.0, 0.0), 12)
	_add_mesh_cyl(hatch, "HatchInternalBrassValve", 0.042, 0.065, Vector3(0.08, -0.15, -0.03), _mat_brass, Vector3.ZERO, 12)
	_add_mesh_cyl(hatch, "HatchInternalStem", 0.012, 0.08, Vector3(0.08, -0.10, -0.03), _mat_forged_steel, Vector3.ZERO, 8)
	_add_mesh_cyl(hatch, "HatchInternalWheel", 0.062, 0.016, Vector3(0.08, -0.065, -0.03), _mat_alarm_red, Vector3.ZERO, 14)

	# Hinged diamond-plate steel hatch lid propped half-open at 44° + steel safety prop rod
	var lid_pivot: Node3D = Node3D.new()
	lid_pivot.name = "HatchLidPivot"
	lid_pivot.position = Vector3(0.0, 0.026, -HW * 0.5 + 0.055)
	lid_pivot.rotation_degrees = Vector3(-44.0, 0.0, 0.0)
	hatch.add_child(lid_pivot)
	_add_mesh_box(lid_pivot, "HatchLidPlate", Vector3(HW - 0.10, 0.024, HW - 0.10), Vector3(0.0, 0.012, (HW - 0.10) * 0.5), _mat_dark_iron)
	_add_mesh_box(lid_pivot, "HatchLidHandle", Vector3(0.14, 0.016, 0.016), Vector3(0.0, 0.032, HW - 0.16), _mat_hazard_yellow)
	_add_mesh_cyl(hatch, "HatchPropRod", 0.009, 0.44, Vector3(0.24, 0.21, -0.02), _mat_forged_steel, Vector3(14.0, 0.0, 0.0), 8)
	for hx: float in [-0.20, 0.20]:
		_add_mesh_cyl(hatch, "HatchHingeBarrel_%d" % int(hx * 100.0), 0.016, 0.075, Vector3(hx, 0.028, -HW * 0.5 + 0.055), _mat_forged_steel, Vector3(0.0, 0.0, 90.0), 10)

	# Ribbed Black Dielectric Rubber Mechanic's Mat right beside the open hatch holding wrenches & flashlight!
	var mat_pos: Vector3 = Vector3(0.04, 0.0, 0.64)
	_add_mesh_box(hatch, "MechanicRubberMat", Vector3(0.58, 0.012, 0.40), mat_pos + Vector3(0.0, 0.006, 0.0), _mat_rubber_black)
	for ri: int in range(6):
		var rz: float = -0.15 + float(ri) * 0.06
		_add_mesh_box(hatch, "MatRib_%d" % ri, Vector3(0.54, 0.004, 0.014), mat_pos + Vector3(0.0, 0.014, rz), _mat_dark_iron)

	_build_open_end_wrench(hatch, "MatWrench_Large", mat_pos + Vector3(-0.08, 0.020, -0.05), 18.0, 0.36, 0.044)
	_build_open_end_wrench(hatch, "MatWrench_Small", mat_pos + Vector3(0.04, 0.020, 0.07), -32.0, 0.26, 0.032)
	# Soviet olive-steel mechanic's flashlight + 4 loose brass hex nuts on rubber mat
	_add_mesh_cyl(hatch, "MatFlashlightBody", 0.024, 0.19, mat_pos + Vector3(0.18, 0.036, -0.04), _mat_soviet_olive, Vector3(0.0, 35.0, 90.0), 12)
	_add_mesh_cyl(hatch, "MatFlashlightHead", 0.034, 0.038, mat_pos + Vector3(0.10, 0.038, 0.02), _mat_forged_steel, Vector3(0.0, 35.0, 90.0), 12)
	for ni: int in range(4):
		var nx: float = -0.18 + float(ni) * 0.045
		var nz: float = 0.11 + (0.02 if ni % 2 == 0 else -0.02)
		_brass_bolt_transforms.append(Transform3D(Basis.IDENTITY, Vector3(4.78, 0.020, 12.80) + mat_pos + Vector3(nx, 0.0, nz)))

	_add_box_proxy("InspectionHatchLidProxy", Vector3(0.70, 0.46, 0.70), Vector3(4.78, 0.23, 12.80))


func _flush_batched_hex_bolts() -> void:
	var bolts_root: Node3D = Node3D.new()
	bolts_root.name = "SetDressingBatchedHexBolts"
	add_child(bolts_root)

	if not _bolt_transforms.is_empty():
		_spawn_multimesh_cyls(bolts_root, "IronHexBoltsMM", 0.016, 0.018, _bolt_transforms, _mat_dark_iron, 6, false)
		_bolt_count += _bolt_transforms.size()

	if not _brass_bolt_transforms.is_empty():
		_spawn_multimesh_cyls(bolts_root, "BrassAnchorBoltsMM", 0.012, 0.018, _brass_bolt_transforms, _mat_brass, 6, false)
		_bolt_count += _brass_bolt_transforms.size()


# ==============================================================================
# PROCEDURAL CAD & SURFACETOOL HELPERS (100% STATICALLY TYPED)
# ==============================================================================
func _build_swept_tube_mesh(
	points: Array[Vector3],
	radius: float,
	radial_segments: int,
	cap_ends: bool
) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	if points.size() < 2:
		return st.commit()

	var rings: Array[Array] = []
	var u_axis: Vector3 = Vector3.RIGHT
	var v_axis: Vector3 = Vector3.UP

	for i: int in range(points.size()):
		var tangent: Vector3
		if i == 0:
			tangent = (points[1] - points[0]).normalized()
		elif i == points.size() - 1:
			tangent = (points[i] - points[i - 1]).normalized()
		else:
			tangent = ((points[i + 1] - points[i]).normalized() + (points[i] - points[i - 1]).normalized()).normalized()
		if tangent.length_squared() < 0.0001:
			tangent = Vector3.UP

		if i == 0:
			var ref_vec: Vector3 = Vector3.RIGHT if absf(tangent.dot(Vector3.UP)) > 0.92 else Vector3.UP
			u_axis = ref_vec.cross(tangent).normalized()
			v_axis = tangent.cross(u_axis).normalized()
		else:
			# Parallel transport frame prevents twisting on 3D gooseneck arcs and helical coils
			var proj_u: Vector3 = u_axis - tangent * u_axis.dot(tangent)
			if proj_u.length_squared() > 0.0001:
				u_axis = proj_u.normalized()
			else:
				var fallback: Vector3 = Vector3.RIGHT if absf(tangent.dot(Vector3.UP)) > 0.92 else Vector3.UP
				u_axis = fallback.cross(tangent).normalized()
			v_axis = tangent.cross(u_axis).normalized()

		var ring: Array[Vector3] = []
		for s: int in range(radial_segments):
			var ang: float = TAU * float(s) / float(radial_segments)
			var offset: Vector3 = (u_axis * cos(ang) + v_axis * sin(ang)) * radius
			ring.append(points[i] + offset)
		rings.append(ring)

	for i: int in range(rings.size() - 1):
		var r0: Array[Vector3] = rings[i] as Array[Vector3]
		var r1: Array[Vector3] = rings[i + 1] as Array[Vector3]
		var v_coord0: float = float(i) / float(rings.size() - 1)
		var v_coord1: float = float(i + 1) / float(rings.size() - 1)
		for s: int in range(radial_segments):
			var ns: int = (s + 1) % radial_segments
			var u0: float = float(s) / float(radial_segments)
			var u1: float = float(s + 1) / float(radial_segments)
			_st_add_quad_uv(st, r0[s], r0[ns], r1[ns], r1[s], u0, u1, v_coord0, v_coord1)

	if cap_ends:
		var r_start: Array[Vector3] = rings[0] as Array[Vector3]
		var r_end: Array[Vector3] = rings[rings.size() - 1] as Array[Vector3]
		for s: int in range(1, radial_segments - 1):
			st.set_uv(Vector2(0.5, 0.5))
			st.add_vertex(r_start[0])
			st.add_vertex(r_start[s])
			st.add_vertex(r_start[s + 1])

			st.set_uv(Vector2(0.5, 0.5))
			st.add_vertex(r_end[0])
			st.add_vertex(r_end[s + 1])
			st.add_vertex(r_end[s])

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_chamfered_bar_mesh(width: float, height: float, depth: float, bevel: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var hx: float = width * 0.5
	var hy: float = height * 0.5
	var hz: float = depth * 0.5
	var b: float = clampf(bevel, 0.002, minf(hx, minf(hy, hz)) * 0.42)

	# Front (+Z) inset, Mid front, Mid back, Back (-Z) inset
	var z_vals: Array[float] = [-hz, -hz + b, hz - b, hz]
	var x_inset: Array[float] = [hx - b, hx, hx, hx - b]
	var y_inset: Array[float] = [hy - b, hy, hy, hy - b]

	var loops: Array[Array] = []
	for li: int in range(4):
		var ix: float = x_inset[li]
		var iy: float = y_inset[li]
		var iz: float = z_vals[li]
		var ring: Array[Vector3] = [
			Vector3(-ix, -iy, iz),
			Vector3(ix, -iy, iz),
			Vector3(ix, iy, iz),
			Vector3(-ix, iy, iz),
		]
		loops.append(ring)

	for li: int in range(3):
		var r0: Array[Vector3] = loops[li] as Array[Vector3]
		var r1: Array[Vector3] = loops[li + 1] as Array[Vector3]
		for ci: int in range(4):
			var nci: int = (ci + 1) % 4
			_st_add_quad(st, r0[ci], r0[nci], r1[nci], r1[ci])

	var back_r: Array[Vector3] = loops[0] as Array[Vector3]
	var front_r: Array[Vector3] = loops[3] as Array[Vector3]
	_st_add_quad(st, back_r[3], back_r[2], back_r[1], back_r[0])
	_st_add_quad(st, front_r[0], front_r[1], front_r[2], front_r[3])

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_triangle_gusset_mesh(thickness: float, height: float, depth: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var ht: float = thickness * 0.5
	# Right-angle gusset web extending +Z (depth) and -Y (height) from origin
	var left_pts: Array[Vector3] = [
		Vector3(-ht, 0.0, 0.0),
		Vector3(-ht, 0.0, depth),
		Vector3(-ht, -height, 0.0),
	]
	var right_pts: Array[Vector3] = [
		Vector3(ht, 0.0, 0.0),
		Vector3(ht, 0.0, depth),
		Vector3(ht, -height, 0.0),
	]

	# Side triangles (-X and +X)
	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(left_pts[0])
	st.set_uv(Vector2(1.0, 0.0))
	st.add_vertex(left_pts[1])
	st.set_uv(Vector2(0.0, 1.0))
	st.add_vertex(left_pts[2])

	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(right_pts[0])
	st.set_uv(Vector2(0.0, 1.0))
	st.add_vertex(right_pts[2])
	st.set_uv(Vector2(1.0, 0.0))
	st.add_vertex(right_pts[1])

	# 3 rectangular perimeter faces
	for i: int in range(3):
		var ni: int = (i + 1) % 3
		_st_add_quad(st, left_pts[i], right_pts[i], right_pts[ni], left_pts[ni])

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _st_add_quad(st: SurfaceTool, v0: Vector3, v1: Vector3, v2: Vector3, v3: Vector3) -> void:
	_st_add_quad_uv(st, v0, v1, v2, v3, 0.0, 1.0, 0.0, 1.0)


func _st_add_quad_uv(
	st: SurfaceTool,
	v0: Vector3,
	v1: Vector3,
	v2: Vector3,
	v3: Vector3,
	u0: float,
	u1: float,
	t0: float,
	t1: float
) -> void:
	st.set_uv(Vector2(u0, t0))
	st.add_vertex(v0)
	st.set_uv(Vector2(u1, t1))
	st.add_vertex(v2)
	st.set_uv(Vector2(u1, t0))
	st.add_vertex(v1)

	st.set_uv(Vector2(u0, t0))
	st.add_vertex(v0)
	st.set_uv(Vector2(u0, t1))
	st.add_vertex(v3)
	st.set_uv(Vector2(u1, t1))
	st.add_vertex(v2)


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
	radial_segments: int = 16
) -> MeshInstance3D:
	return _add_mesh_cone(parent, node_name, radius, radius, height, pos, mat, rot_deg, radial_segments)


func _add_mesh_cone(
	parent: Node3D,
	node_name: String,
	top_radius: float,
	bottom_radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	radial_segments: int = 16
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = top_radius
	cm.bottom_radius = bottom_radius
	cm.height = height
	cm.radial_segments = radial_segments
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
	radial_segments: int = 12
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = radial_segments
	sm.rings = 8
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _spawn_multimesh_boxes(
	parent: Node3D,
	mm_name: String,
	box_size: Vector3,
	transforms: Array[Transform3D],
	mat: Material,
	cast_shadows: bool = true
) -> MultiMeshInstance3D:
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm: BoxMesh = BoxMesh.new()
	bm.size = box_size
	mm.mesh = bm
	mm.instance_count = transforms.size()
	for i: int in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


func _spawn_multimesh_cyls(
	parent: Node3D,
	mm_name: String,
	radius: float,
	height: float,
	transforms: Array[Transform3D],
	mat: Material,
	radial_segments: int = 8,
	cast_shadows: bool = true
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
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi
