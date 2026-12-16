@tool
class_name SteamPipeGallery3D
extends Node3D

## Heavy Foil-Lagged Overhead Steam Header, Crossover & Relief-Valve Gallery (395+ Beveled CAD Parts).
## Combines steam_pipe_gallery.glb with:
##   - Poly Haven 2K CC0 PBR corrugated thermal aluminum/foil (corrugated_iron_02) + rusted steel flanges (rusty_metal_04)
##   - Batched MultiMeshInstance3D 16-bolt ring flanges every 4.0m along the 800mm & 550mm East headers + branch tees
##   - Riveted Kremlin + Cyrillic steam-line identification plaques (ZERO floating Label3D!)
##   - 100% analytical Jolt BoxShape3D / CylinderShape3D collision proxies (ZERO trimesh!)

const PATH_GALLERY_GLB: String = "res://assets/models/turbine_hall/steam_pipe_gallery.glb"
const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_METAL_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_FOIL_PIPE_MAT: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02.tres"
const PATH_RUSTY_METAL_MAT: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet.tres"
const PATH_DARK_STEEL_MAT: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02.tres"
const PATH_METAL_PLATE_NOR_GL: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_METAL_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR_GL: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_FOIL_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_FOIL_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_FOIL_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const HEADER_800_X: float = 10.18
const HEADER_800_Y: float = 6.75
const HEADER_800_R: float = 0.40
const HEADER_550_X: float = 10.55
const HEADER_550_Y: float = 3.05
const HEADER_550_R: float = 0.275

var _mat_thermal_foil: Material
var _mat_rusted_flange: Material
var _mat_cast_iron: Material
var _mat_dark_steel: Material
var _mat_soviet_olive: Material
var _mat_alarm_red: Material
var _mat_hazard_yellow: Material
var _mat_polished_steel: StandardMaterial3D
var _mat_brass: StandardMaterial3D
var _mat_aluminum_plaque: StandardMaterial3D

var _cyrillic_font: SystemFont
var _kremlin_font: Font
var _proxy_count: int = 0
var _bolt_count: int = 0
var _owned_proc_mats: Array[StandardMaterial3D] = []
var _procedural_textures: Array[ImageTexture] = []


func _exit_tree() -> void:
	for pm: StandardMaterial3D in _owned_proc_mats:
		if pm != null:
			pm.albedo_texture = null
			pm.normal_texture = null
			pm.emission_texture = null
	_owned_proc_mats.clear()
	_procedural_textures.clear()
	Sector84MeshBatcher.cleanup_batches(self)


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()

	_proxy_count = 0
	_bolt_count = 0
	_owned_proc_mats.clear()
	_procedural_textures.clear()
	Sector84MeshBatcher.cleanup_batches(self)

	_init_materials()
	_instance_gallery_glb()
	_build_multimesh_16bolt_flanges()
	_build_gost_pipe_bands_and_torn_lagging()
	_build_line_id_plaques()
	_build_analytical_jolt_proxies()

	var empty_excl: Array[Node] = []
	Sector84MeshBatcher.batch_static_primitives(self, empty_excl, 0.0)
	_disable_shadow_on_slot_recursive(self)
	Sector84MeshBatcher.batch_static_array_meshes(self, empty_excl, 0.0)
	Sector84MeshBatcher.apply_micro_hardware_cull_range(self, 28.0)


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
	oil_max: float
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
	mat.set_shader_parameter("soot_strength", 0.62)
	mat.set_shader_parameter("rust_patch_amount", rust_patch)
	mat.set_shader_parameter("uv_scale", 1.0)
	mat.set_shader_parameter("triplanar_sharpness", 8.0)
	mat.set_shader_parameter("diffuse_variation", 0.58)
	mat.set_shader_parameter("chip_amount", chip)
	mat.set_shader_parameter("oil_strength", 0.80)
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
	kick_y_max: float = 2.0,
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
	var base_dark: StandardMaterial3D = load(PATH_DARK_STEEL_MAT) as StandardMaterial3D
	var metal_nor: Texture2D = load(PATH_METAL_PLATE_NOR_GL) as Texture2D
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D
	var green_nor: Texture2D = load(PATH_GREEN_NOR_GL) as Texture2D
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR_GL) as Texture2D
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D
	var foil_diff: Texture2D = load(PATH_FOIL_DIFF) as Texture2D
	var foil_nor: Texture2D = load(PATH_FOIL_NOR_GL) as Texture2D
	var foil_arm: Texture2D = load(PATH_FOIL_ARM) as Texture2D

	# Smooth sheet-aluminum thermal lagging w/ crisp lap seams & heat soot (Poly Haven 2K metal_plate, zero vertical roofing flutes!)
	_mat_thermal_foil = _make_weathered_metal_mat(weathered_shader, 2, "#a4aaae", "#161718", 0.92, 0.95, 0.36, 0.82, 0.76, foil_diff, foil_nor, foil_arm, 1.62, 4.0)

	# Pitted, rust-crusted flanges, cast-iron saddles & dark steel hangers (wear_mode = 3)
	_mat_rusted_flange = _make_weathered_metal_mat(weathered_shader, 3, "#38231a", "#5e2a16", 1.15, 1.90, 0.62, 0.72, 0.90, rusty_diff, rusty_nor, rusty_arm, 2.0, 4.0)
	_mat_cast_iron = _make_weathered_metal_mat(weathered_shader, 3, "#2e3338", "#5a2815", 1.05, 1.85, 0.56, 0.76, 0.86, rusty_diff, rusty_nor, rusty_arm, 2.0, 4.0)
	_mat_dark_steel = _make_weathered_metal_mat(weathered_shader, 3, "#23282d", "#4d2212", 0.95, 1.65, 0.52, 0.80, 0.82, rusty_diff, rusty_nor, rusty_arm, 2.0, 4.0)

	_mat_soviet_olive = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#374a34", 0.40, 0.25, 0.72, 0.68, 0.5, 8.5)
	_mat_alarm_red = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#6b1d17", 0.44, 0.24, 0.74, 0.62, 0.5, 8.5)
	_mat_hazard_yellow = _make_weathered_metal_mat(weathered_shader, 0, "#9e6e14", "#3c1e15", 0.85, 1.25, 0.56, 0.16, 0.82, green_diff, green_nor, green_arm, 2.0, 4.0)

	_mat_polished_steel = StandardMaterial3D.new()
	_mat_polished_steel.albedo_color = Color("#ccd4da")
	_mat_polished_steel.metallic = 0.96
	_mat_polished_steel.roughness = 0.16

	# Heavily aged grimy brass bolts & fittings
	_mat_brass = base_dark.duplicate() as StandardMaterial3D
	_mat_brass.uv1_triplanar = false
	_mat_brass.uv1_world_triplanar = false
	_mat_brass.uv1_scale = Vector3(1.25, 1.25, 1.25)
	_mat_brass.albedo_texture = null
	_mat_brass.albedo_color = Color("#88662a")
	_mat_brass.metallic = 0.78
	_mat_brass.metallic_texture = null
	_mat_brass.roughness = 0.50
	_mat_brass.roughness_texture = rusty_arm
	_mat_brass.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	_mat_brass.ao_enabled = true
	_mat_brass.ao_texture = rusty_arm
	_mat_brass.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	_mat_brass.normal_enabled = true
	_mat_brass.normal_texture = rusty_nor
	_mat_brass.normal_scale = 1.05

	# Weathered aged-metal plaque (#8f8876 renders at target #aca38e under ACES without white glow!)
	_mat_aluminum_plaque = base_dark.duplicate() as StandardMaterial3D
	_mat_aluminum_plaque.uv1_triplanar = false
	_mat_aluminum_plaque.uv1_world_triplanar = false
	_mat_aluminum_plaque.uv1_scale = Vector3(1.4, 1.4, 1.4)
	_mat_aluminum_plaque.albedo_texture = null
	_mat_aluminum_plaque.albedo_color = Color("#8f8876")
	_mat_aluminum_plaque.metallic = 0.32
	_mat_aluminum_plaque.metallic_texture = null
	_mat_aluminum_plaque.roughness = 0.58
	_mat_aluminum_plaque.roughness_texture = null
	_mat_aluminum_plaque.ao_enabled = false
	_mat_aluminum_plaque.normal_enabled = true
	_mat_aluminum_plaque.normal_texture = metal_nor
	_mat_aluminum_plaque.normal_scale = 0.35


func _instance_gallery_glb() -> void:
	var packed: PackedScene = load(PATH_GALLERY_GLB) as PackedScene
	if packed == null:
		push_error("[SteamPipeGallery3D] Failed to load %s" % PATH_GALLERY_GLB)
		return
	var inst: Node3D = packed.instantiate() as Node3D
	inst.name = "SteamPipeGalleryGLB"
	add_child(inst)
	_apply_pbr_overrides(inst)


func _apply_pbr_overrides(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var sc: int = mi.mesh.get_surface_count()
			for si: int in range(sc):
				var surf_mat: Material = mi.mesh.surface_get_material(si)
				if surf_mat != null:
					var ov: Material = _resolve_pbr_slot(surf_mat.resource_name.to_lower())
					if ov != null:
						mi.set_surface_override_material(si, ov)
	for child: Node in node.get_children():
		_apply_pbr_overrides(child)


func _resolve_pbr_slot(mat_name: String) -> Material:
	if mat_name.contains("thermal_foil"):
		return _mat_thermal_foil
	if mat_name.contains("rusted_flange"):
		return _mat_rusted_flange
	if mat_name.contains("cast_iron"):
		return _mat_cast_iron
	if mat_name.contains("dark_steel"):
		return _mat_dark_steel
	if mat_name.contains("soviet_olive"):
		return _mat_soviet_olive
	if mat_name.contains("alarm_red"):
		return _mat_alarm_red
	if mat_name.contains("hazard_yellow"):
		return _mat_hazard_yellow
	if mat_name.contains("polished_steel"):
		return _mat_polished_steel
	if mat_name.contains("brass"):
		return _mat_brass
	if mat_name.contains("aluminum_plaque"):
		return _mat_aluminum_plaque
	return _mat_dark_steel


func _build_multimesh_16bolt_flanges() -> void:
	var bolts_root: Node3D = Node3D.new()
	bolts_root.name = "Header16BoltRingFlanges"
	add_child(bolts_root)

	var bolt_xf: Array[Transform3D] = []

	# 1. 16-Bolt Ring Flanges EVERY 4.0m along BOTH East 800mm & 550mm Steam/Feedwater Headers!
	for fi: int in range(14):
		var fz: float = 24.0 - float(fi) * 4.0
		_append_bolt_ring(bolt_xf, Vector3(HEADER_800_X, HEADER_800_Y, fz), Vector3.BACK, HEADER_800_R + 0.068, 16, 1.0)
		_append_bolt_ring(bolt_xf, Vector3(HEADER_550_X, HEADER_550_Y, fz), Vector3.BACK, HEADER_550_R + 0.056, 16, 0.85)

	# 2. 16-Bolt Rings on K-500 Overhead Crossover Tees, Mid-Flanges & Chest Mating Flanges
	for ki: int in range(2):
		var vz: float = -3.60 if ki == 0 else -5.20
		var chest_z: float = vz + (0.35 if ki == 0 else -0.35)
		_append_bolt_ring(bolt_xf, Vector3(HEADER_800_X - 0.58, HEADER_800_Y, vz), Vector3.RIGHT, 0.305, 16, 0.88)
		_append_bolt_ring(bolt_xf, Vector3(3.60, HEADER_800_Y, vz), Vector3.RIGHT, 0.300, 16, 0.88)
		_append_bolt_ring(bolt_xf, Vector3(1.88, 2.91, chest_z), Vector3.BACK, 0.295, 16, 0.85)

	# 3. 16-Bolt Rings on PTN-1 & PTN-2 Steam Drops & TG-SN Overhead Drop Flanges
	for adm_z: float in [7.55, -10.25]:
		_append_bolt_ring(bolt_xf, Vector3(HEADER_800_X - 0.54, HEADER_800_Y, adm_z), Vector3.RIGHT, 0.235, 16, 0.78)
		_append_bolt_ring(bolt_xf, Vector3(8.45, 2.12, adm_z), Vector3.UP, 0.235, 16, 0.78)

	_append_bolt_ring(bolt_xf, Vector3(HEADER_800_X - 0.56, HEADER_800_Y, -20.05), Vector3.RIGHT, 0.270, 16, 0.82)
	_append_bolt_ring(bolt_xf, Vector3(0.55, 3.02, -20.05), Vector3.UP, 0.265, 16, 0.82)
	_append_bolt_ring(bolt_xf, Vector3(-10.02, HEADER_800_Y, -20.05), Vector3.RIGHT, 0.250, 16, 0.80)

	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = "Flange16BoltHexRingsMM"
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.024
	cm.bottom_radius = 0.024
	cm.height = 0.20
	cm.radial_segments = 6
	mm.mesh = cm
	mm.instance_count = bolt_xf.size()
	for i: int in range(bolt_xf.size()):
		mm.set_instance_transform(i, bolt_xf[i])
	mmi.multimesh = mm
	mmi.material_override = _mat_brass
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bolts_root.add_child(mmi)
	_bolt_count = bolt_xf.size()


func _make_gost_band_material(band_hex: String, arrow_hex: String, flow_sign: float) -> StandardMaterial3D:
	var w: int = 512
	var h: int = 256
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var base_c: Color = Color(band_hex)
	var arrow_c: Color = Color(arrow_hex)
	var border_c: Color = Color("#161716")
	var rust_c: Color = Color("#3b1c10")

	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var ux: float = float(x) / float(w - 1)
			var n: float = fposmod(sin(float(x) * 12.9898 + float(y) * 78.233) * 43758.5453, 1.0)
			var n2: float = 0.5 + 0.5 * sin(ux * TAU * 7.0 + sin(vy * TAU * 3.0) * 1.4)
			var col: Color = base_c * lerpf(0.84, 1.08, n2)
			if vy < 0.08 or vy > 0.92:
				col = border_c * lerpf(0.85, 1.15, n)
			elif n > 0.93 and (vy < 0.22 or vy > 0.78):
				col = col.lerp(rust_c, 0.55)

			var cell_u: float = fposmod(ux * 4.0, 1.0) - 0.5
			var cy: float = (vy - 0.5) * flow_sign
			var in_shaft: bool = absf(cell_u) < 0.075 and cy >= -0.30 and cy <= 0.06
			var head_half: float = clampf((0.30 - cy) * 0.85, 0.0, 0.24)
			var in_head: bool = cy >= 0.04 and cy <= 0.30 and absf(cell_u) <= head_half
			if in_shaft or in_head:
				var chip: float = 0.5 + 0.5 * sin(ux * 47.0 + vy * 31.0)
				if chip > 0.14:
					col = arrow_c * lerpf(0.86, 1.04, n)
			img.set_pixel(x, y, col)

	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.roughness = 0.56
	mat.metallic = 0.18
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_owned_proc_mats.append(mat)
	return mat


func _make_fiberglass_wool_material() -> StandardMaterial3D:
	var sz: int = 256
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var c_a: Color = Color("#8f7333")
	var c_b: Color = Color("#5d4822")
	var c_c: Color = Color("#b09248")
	for y: int in range(sz):
		for x: int in range(sz):
			var fiber_h: float = 0.5 + 0.5 * sin(float(y) * 1.15 + sin(float(x) * 0.22) * 3.1)
			var grit: float = fposmod(sin(float(x) * 19.31 + float(y) * 91.7) * 28411.3, 1.0)
			var col: Color = c_b.lerp(c_a, fiber_h * 0.7 + grit * 0.3)
			if grit > 0.82:
				col = col.lerp(c_c, 0.45)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.roughness = 0.95
	mat.metallic = 0.02
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_owned_proc_mats.append(mat)
	return mat


func _build_gost_pipe_bands_and_torn_lagging() -> void:
	var root: Node3D = Node3D.new()
	root.name = "GOSTPipeBandsAndTornLagging"
	add_child(root)

	# Authentic Soviet GOST 14202-69 industrial pipe color-coding bands + directional flow arrows:
	#   Red (#9e221a)   = Live High-Pressure Steam (800mm main header, K-500 crossovers, PTN steam drops)
	#   Blue (#235680)  = Condensate / Feedwater (550mm lower East header, PTN discharge ties)
	#   Yellow (#b8881e)= Turbine Lube Oil (dedicated East oil manifold serving PTN-1/PTN-2 & oil bay)
	var mat_gost_steam: StandardMaterial3D = _make_gost_band_material("#9e221a", "#e6dec3", 1.0)
	var mat_gost_condensate: StandardMaterial3D = _make_gost_band_material("#235680", "#e6dec3", -1.0)
	var mat_gost_oil: StandardMaterial3D = _make_gost_band_material("#b8881e", "#181818", 1.0)
	var mat_fiberglass: StandardMaterial3D = _make_fiberglass_wool_material()

	# 1. GOST Red Steam Bands along East 800mm Main Steam Header (every ~6m)
	for bz: float in [21.6, 15.2, 9.6, 2.4, -5.8, -13.6, -21.6]:
		_add_pipe_collar_band(root, "GOST_Steam800_%d" % int(bz * 10.0), HEADER_800_R + 0.012, 0.46, Vector3(HEADER_800_X, HEADER_800_Y, bz), Vector3(90.0, 0.0, 0.0), mat_gost_steam)

	# GOST Red Steam Bands on K-500 HP Overhead Crossovers & PTN-1 / PTN-2 Vertical Drops
	_add_pipe_collar_band(root, "GOST_K500Cross_0", 0.252, 0.42, Vector3(6.40, HEADER_800_Y, -3.60), Vector3(0.0, 0.0, 90.0), mat_gost_steam)
	_add_pipe_collar_band(root, "GOST_K500Cross_1", 0.252, 0.42, Vector3(6.40, HEADER_800_Y, -5.20), Vector3(0.0, 0.0, 90.0), mat_gost_steam)
	_add_pipe_collar_band(root, "GOST_PTN1Drop", 0.192, 0.36, Vector3(8.45, 4.10, 7.55), Vector3.ZERO, mat_gost_steam)
	_add_pipe_collar_band(root, "GOST_PTN2Drop", 0.192, 0.36, Vector3(8.45, 4.10, -10.25), Vector3.ZERO, mat_gost_steam)

	# 2. GOST Blue Condensate/Feedwater Bands along East 550mm Lower Header
	for bz: float in [22.2, 18.2, 13.4, 8.6, 2.2, -4.2, -11.4, -18.6]:
		_add_pipe_collar_band(root, "GOST_Cond550_%d" % int(bz * 10.0), HEADER_550_R + 0.012, 0.40, Vector3(HEADER_550_X, HEADER_550_Y, bz), Vector3(90.0, 0.0, 0.0), mat_gost_condensate)

	# 3. Dedicated East Turbine Lube-Oil Supply Pipe (X=11.38, Y=2.42, Z=-12.0..+12.4) with GOST Yellow Oil Bands!
	var oil_pipe_len: float = 24.4
	var oil_pipe_cz: float = 0.20
	var oil_mi: MeshInstance3D = MeshInstance3D.new()
	oil_mi.name = "EastTurbineOilLine"
	var oil_cm: CylinderMesh = CylinderMesh.new()
	oil_cm.top_radius = 0.095
	oil_cm.bottom_radius = 0.095
	oil_cm.height = oil_pipe_len
	oil_cm.radial_segments = 16
	oil_mi.mesh = oil_cm
	oil_mi.material_override = _mat_dark_steel
	oil_mi.position = Vector3(11.38, 2.42, oil_pipe_cz)
	oil_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	root.add_child(oil_mi)

	# Wall hanger brackets + GOST Yellow Oil Bands along the turbine oil line (prominently visible in Shot 06!)
	for oz: float in [11.2, 6.2, 0.2, -5.8, -10.8]:
		_add_pipe_collar_band(root, "GOST_OilBand_%d" % int(oz * 10.0), 0.102, 0.34, Vector3(11.38, 2.42, oz), Vector3(90.0, 0.0, 0.0), mat_gost_oil)
		var br_mi: MeshInstance3D = MeshInstance3D.new()
		br_mi.name = "OilPipeWallBracket_%d" % int(oz * 10.0)
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.68, 0.06, 0.08)
		br_mi.mesh = bm
		br_mi.material_override = _mat_rusted_flange
		br_mi.position = Vector3(11.66, 2.30, oz + 0.45)
		root.add_child(br_mi)

	# 4. Torn-Foil Fiberglass Insulation Patches on Insulated 550mm & 800mm Steam/Feedwater Pipes
	# Placed in camera-visible locations (Shot 01, Shot 03, Shot 05, Shot 06)
	var tear_specs: Array[Array] = [
		["TornFoil_550_HVBay", Vector3(HEADER_550_X, HEADER_550_Y, 17.65), HEADER_550_R, 0.72],
		["TornFoil_550_PTN1", Vector3(HEADER_550_X, HEADER_550_Y, 9.45), HEADER_550_R, 0.66],
		["TornFoil_800_Fore", Vector3(HEADER_800_X, HEADER_800_Y, 13.10), HEADER_800_R, 0.88],
		["TornFoil_800_Mid", Vector3(HEADER_800_X, HEADER_800_Y, 5.30), HEADER_800_R, 0.78],
	]
	for spec: Array in tear_specs:
		_build_torn_foil_fiberglass_patch(root, str(spec[0]), spec[1] as Vector3, float(spec[2]), float(spec[3]), mat_fiberglass)


func _add_pipe_collar_band(
	parent: Node3D,
	band_name: String,
	radius: float,
	length: float,
	pos: Vector3,
	rot_deg: Vector3,
	mat: Material
) -> void:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = band_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = length
	cm.radial_segments = 24
	cm.cap_top = false
	cm.cap_bottom = false
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)


func _build_torn_foil_fiberglass_patch(
	parent: Node3D,
	patch_name: String,
	center: Vector3,
	pipe_r: float,
	patch_len: float,
	mat_wool: Material
) -> void:
	var p_root: Node3D = Node3D.new()
	p_root.name = patch_name
	p_root.position = center
	parent.add_child(p_root)

	# Bulging fibrous yellow-ochre mineral wool core exposed where outer corrugated aluminum jacket tore away
	var wool_mi: MeshInstance3D = MeshInstance3D.new()
	wool_mi.name = "FiberglassWoolCore"
	var wcm: CylinderMesh = CylinderMesh.new()
	wcm.top_radius = pipe_r + 0.008
	wcm.bottom_radius = pipe_r + 0.014
	wcm.height = patch_len
	wcm.radial_segments = 18
	wool_mi.mesh = wcm
	wool_mi.material_override = mat_wool
	wool_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	p_root.add_child(wool_mi)

	# Peeled/curled metallic lagging edge collars flanking the tear (North & South edges)
	for side_s: float in [-1.0, 1.0]:
		var lip_mi: MeshInstance3D = MeshInstance3D.new()
		lip_mi.name = "PeeledFoilLip_%d" % int(side_s)
		var lcm: CylinderMesh = CylinderMesh.new()
		lcm.top_radius = pipe_r + (0.032 if side_s < 0.0 else 0.010)
		lcm.bottom_radius = pipe_r + (0.010 if side_s < 0.0 else 0.032)
		lcm.height = 0.095
		lcm.radial_segments = 18
		lcm.cap_top = false
		lcm.cap_bottom = false
		lip_mi.mesh = lcm
		lip_mi.material_override = _mat_thermal_foil
		lip_mi.position = Vector3(0.0, 0.0, side_s * (patch_len * 0.5 + 0.025))
		lip_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		p_root.add_child(lip_mi)

	# Loose rusted steel tie-wire retaining bands cinched across the exposed mineral wool
	for wire_z: float in [-patch_len * 0.24, patch_len * 0.22]:
		var wire_mi: MeshInstance3D = MeshInstance3D.new()
		wire_mi.name = "TieWireBand_%d" % int(wire_z * 100.0)
		var tm: TorusMesh = TorusMesh.new()
		tm.inner_radius = pipe_r + 0.006
		tm.outer_radius = pipe_r + 0.022
		tm.rings = 20
		tm.ring_segments = 8
		wire_mi.mesh = tm
		wire_mi.material_override = _mat_rusted_flange
		wire_mi.position = Vector3(0.0, -0.008, wire_z)
		wire_mi.rotation_degrees = Vector3(90.0, 0.0, 8.0)
		p_root.add_child(wire_mi)


func _append_bolt_ring(
	out_xf: Array[Transform3D],
	center: Vector3,
	normal_dir: Vector3,
	radius: float,
	bolt_count: int,
	bolt_scale: float
) -> void:
	var up_axis: Vector3 = normal_dir.normalized()
	var ref_axis: Vector3 = Vector3.RIGHT if absf(up_axis.dot(Vector3.UP)) > 0.9 else Vector3.UP
	var tangent: Vector3 = ref_axis.cross(up_axis).normalized()
	var bitangent: Vector3 = up_axis.cross(tangent).normalized()
	var basis_align: Basis = Basis(tangent, up_axis, bitangent).scaled_local(Vector3(bolt_scale, bolt_scale, bolt_scale))
	for i: int in range(bolt_count):
		var a: float = TAU * float(i) / float(bolt_count)
		var radial: Vector3 = (tangent * cos(a) + bitangent * sin(a)) * radius
		out_xf.append(Transform3D(basis_align, center + radial))


func _build_line_id_plaques() -> void:
	var plates: Node3D = Node3D.new()
	plates.name = "SteamLineIDPlaques"
	add_child(plates)

	var kremlin: Font = _get_kremlin_font()
	var cyrillic: Font = _get_cyrillic_font()

	# 1. East 800mm Header ID Plaque (4mm proud of PlaqueAlum_Main800 at X = 9.6525, facing West -X!)
	_add_plaque_pair(
		plates,
		"Main800",
		"MAIN STEAM 800MM  -  LINE 1",
		"ГЛАВНЫЙ ПАРОПРОВОД 800мм  •  6.5 МПа",
		Vector3(9.648, HEADER_800_Y, 11.20),
		Vector3(0.0, -90.0, 0.0),
		kremlin,
		cyrillic
	)

	# 2. K-500 HP Overhead Crossover Plaque (4mm proud of PlaqueAlum_K500Line at Z = -3.192, facing South +Z!)
	_add_plaque_pair(
		plates,
		"K500Line",
		"K-500 HP STEAM SUPPLY",
		"ПАРОПРОВОД ЦВД К-500  •  ПЕРЕПУСК",
		Vector3(4.30, HEADER_800_Y, -3.188),
		Vector3.ZERO,
		kremlin,
		cyrillic
	)

	# 3. TG-SN Auxiliary Steam Header Plaque (4mm proud of PlaqueAlum_TGSNLine at Z = -19.692, facing South +Z!)
	_add_plaque_pair(
		plates,
		"TGSNLine",
		"TG-SN AUXILIARY STEAM",
		"ПАР СОБСТВЕННЫХ НУЖД ТГ-СН",
		Vector3(3.95, HEADER_800_Y, -19.688),
		Vector3.ZERO,
		kremlin,
		cyrillic
	)


func _add_plaque_pair(
	parent: Node3D,
	tag: String,
	latin_text: String,
	cyrillic_text: String,
	center_pos: Vector3,
	rot_deg: Vector3,
	kremlin: Font,
	cyrillic: Font
) -> void:
	var lbl_top: Label3D = Label3D.new()
	lbl_top.name = "%s_Kremlin" % tag
	lbl_top.text = latin_text
	lbl_top.font = kremlin
	lbl_top.font_size = 44
	lbl_top.pixel_size = 0.00142
	lbl_top.modulate = Color("#8c241e")
	lbl_top.outline_size = 0
	lbl_top.position = center_pos + Vector3(0.0, 0.072, 0.0)
	lbl_top.rotation_degrees = rot_deg
	parent.add_child(lbl_top)

	var lbl_sub: Label3D = Label3D.new()
	lbl_sub.name = "%s_Cyrillic" % tag
	lbl_sub.text = cyrillic_text
	lbl_sub.font = cyrillic
	lbl_sub.font_size = 38
	lbl_sub.pixel_size = 0.00138
	lbl_sub.modulate = Sector84Types.COLOR_BAKELITE_BLACK
	lbl_sub.outline_size = 0
	lbl_sub.position = center_pos + Vector3(0.0, -0.068, 0.0)
	lbl_sub.rotation_degrees = rot_deg
	parent.add_child(lbl_sub)


func _build_analytical_jolt_proxies() -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "SteamGalleryCollisionProxies"
	body.collision_layer = 1  # Layer 1 = World
	body.collision_mask = 0
	add_child(body)

	# East 800mm & 550mm longitudinal wall headers
	_add_jolt_cyl(body, "EastMainSteam800Proxy", HEADER_800_R + 0.05, 55.6, Vector3(HEADER_800_X, HEADER_800_Y, -2.1), Vector3(90.0, 0.0, 0.0))
	_add_jolt_cyl(body, "EastFeedwater550Proxy", HEADER_550_R + 0.05, 55.6, Vector3(HEADER_550_X, HEADER_550_Y, -2.1), Vector3(90.0, 0.0, 0.0))

	# Vertical steam drops & relief stacks down to PTN-1, PTN-2, TG-SN & K-500
	_add_jolt_cyl(body, "PTN1DropProxy", 0.24, 4.65, Vector3(8.45, 4.42, 7.55), Vector3.ZERO)
	_add_jolt_cyl(body, "PTN2DropProxy", 0.24, 4.65, Vector3(8.45, 4.42, -10.25), Vector3.ZERO)
	_add_jolt_cyl(body, "TGSNDropProxy", 0.26, 3.90, Vector3(0.55, 4.92, -20.05), Vector3.ZERO)
	_add_jolt_cyl(body, "K500DropProxy_0", 0.26, 3.90, Vector3(1.88, 4.82, -2.84), Vector3.ZERO)
	_add_jolt_cyl(body, "K500DropProxy_1", 0.26, 3.90, Vector3(1.88, 4.82, -5.96), Vector3.ZERO)
	_add_jolt_cyl(body, "PTN1ReliefProxy", 0.16, 11.8, Vector3(8.72, 7.90, 6.85), Vector3.ZERO)
	_add_jolt_cyl(body, "PTN2ReliefProxy", 0.16, 11.8, Vector3(8.72, 7.90, -10.95), Vector3.ZERO)
	_add_jolt_cyl(body, "TGSNReliefProxy", 0.16, 10.9, Vector3(0.92, 8.35, -20.75), Vector3.ZERO)
	_add_jolt_cyl(body, "K500ReliefProxy_0", 0.16, 7.0, Vector3(2.45, 10.35, -3.60), Vector3.ZERO)
	_add_jolt_cyl(body, "K500ReliefProxy_1", 0.16, 7.0, Vector3(2.45, 10.35, -5.20), Vector3.ZERO)

	# PTN-1 & PTN-2 centrifugal volute feedwater discharge ties to lower 550mm header
	_add_jolt_box(body, "PTN1DischProxy", Vector3(2.70, 1.10, 0.40), Vector3(9.20, 2.65, 9.95))
	_add_jolt_box(body, "PTN2DischProxy", Vector3(2.70, 1.10, 0.40), Vector3(9.20, 2.65, -7.85))

	# Overhead K-500 & TG-SN cross-hall steam bridges
	_add_jolt_box(body, "K500OverheadBridgeProxy", Vector3(8.6, 0.72, 2.4), Vector3(6.0, HEADER_800_Y, -4.40))
	_add_jolt_box(body, "TGSNOverheadBridgeProxy", Vector3(20.6, 0.65, 0.72), Vector3(-0.1, HEADER_800_Y, -20.05))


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


func _disable_shadow_on_slot_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		var ln: String = mi.name.to_lower()
		if ln.contains("tie") or ln.contains("gost") or ln.contains("plaque") or ln.contains("plate") or ln.contains("batch_") or ln.contains("wool") or ln.contains("foil"):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_shadow_on_slot_recursive(ch)
