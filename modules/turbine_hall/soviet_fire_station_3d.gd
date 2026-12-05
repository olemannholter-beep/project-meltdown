@tool
class_name SovietFireStation3D
extends Node3D

## Reusable 128-Part Blender 5.3 CAD Soviet Fire Station Board & ОП-5 Extinguisher Kit.
## Instantiates res://assets/models/shared/soviet_fire_station_kit.glb facing -X (West) at origin (0,0,0),
## applies battle-worn Sector 84 weathered enamel & PBR shaders (ZERO flat untextured red!),
## mounts crisp flush Label3D signage (ПОЖАРНЫЙ ЩИТ, ОП-5 • ГОСТ 15855, ПЕСОК), and cleans up in _exit_tree().

const PATH_KIT_GLB: String = "res://assets/models/shared/soviet_fire_station_kit.glb"
const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_DARK_STEEL_MAT: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02.tres"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR_GL: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_CORR_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_CORR_NOR_GL: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_CORR_ROUGH: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_rough_2k.png"

var _mat_fire_red: Material
var _mat_board_cream: StandardMaterial3D
var _mat_dark_steel: Material
var _mat_cast_iron: Material
var _mat_forged_steel: Material
var _mat_brass: StandardMaterial3D
var _mat_rubber: StandardMaterial3D
var _mat_canvas_hose: StandardMaterial3D
var _mat_wood: StandardMaterial3D
var _mat_plaque: StandardMaterial3D
var _mat_gauge_face: StandardMaterial3D

var _cyrillic_font: SystemFont
var _procedural_textures: Array[ImageTexture] = []


func _exit_tree() -> void:
	if _mat_board_cream != null:
		_mat_board_cream.albedo_texture = null
		_mat_board_cream.normal_texture = null
	if _mat_gauge_face != null:
		_mat_gauge_face.albedo_texture = null
	_mat_fire_red = null
	_mat_dark_steel = null
	_mat_cast_iron = null
	_mat_forged_steel = null
	_mat_brass = null
	_mat_rubber = null
	_mat_canvas_hose = null
	_mat_wood = null
	_mat_plaque = null
	_mat_board_cream = null
	_mat_gauge_face = null
	_procedural_textures.clear()


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()
	_procedural_textures.clear()

	_init_materials()
	_instance_kit_glb()
	_build_flush_signage()


func get_bolt_instance_count() -> int:
	return 28


func _get_cyrillic_font() -> Font:
	if _cyrillic_font == null:
		_cyrillic_font = SystemFont.new()
		_cyrillic_font.font_names = PackedStringArray(["Bahnschrift", "Arial", "Segoe UI", "DejaVu Sans"])
		_cyrillic_font.font_weight = 700
	return _cyrillic_font


func _init_materials() -> void:
	var enamel_shader: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var weathered_shader: Shader = load(PATH_WEATHERED_SHADER) as Shader
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D
	var green_nor: Texture2D = load(PATH_GREEN_NOR_GL) as Texture2D
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR_GL) as Texture2D
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D
	var corr_diff: Texture2D = load(PATH_CORR_DIFF) as Texture2D
	var corr_nor: Texture2D = load(PATH_CORR_NOR_GL) as Texture2D
	var corr_rough: Texture2D = load(PATH_CORR_ROUGH) as Texture2D
	var base_dark: StandardMaterial3D = load(PATH_DARK_STEEL_MAT) as StandardMaterial3D

	# Weathered Soviet Fire-Crimson Enamel (chipping primer + rust grain + grease streaks, ZERO flat red!)
	var fred: ShaderMaterial = ShaderMaterial.new()
	fred.shader = enamel_shader
	fred.set_shader_parameter("enamel_color", Color("#8f1c16"))
	fred.set_shader_parameter("primer_color", Color("#5c2016"))
	fred.set_shader_parameter("rust_oxide_color", Color("#7c381f"))
	fred.set_shader_parameter("steel_color", Color("#9aa2a8"))
	fred.set_shader_parameter("oil_color", Color("#080a09"))
	fred.set_shader_parameter("base_roughness", 0.42)
	fred.set_shader_parameter("base_metallic", 0.22)
	fred.set_shader_parameter("rust_roughness", 0.90)
	fred.set_shader_parameter("oil_roughness", 0.14)
	fred.set_shader_parameter("soot_strength", 0.48)
	fred.set_shader_parameter("rust_patch_amount", 0.52)
	fred.set_shader_parameter("uv_scale", 1.85)
	fred.set_shader_parameter("triplanar_sharpness", 8.0)
	fred.set_shader_parameter("diffuse_variation", 0.55)
	fred.set_shader_parameter("chip_amount", 0.65)
	fred.set_shader_parameter("oil_strength", 0.45)
	fred.set_shader_parameter("oil_height_min", 0.0)
	fred.set_shader_parameter("oil_height_max", 3.5)
	fred.set_shader_parameter("normal_strength", 1.85)
	fred.set_shader_parameter("albedo_tex", green_diff)
	fred.set_shader_parameter("normal_tex", green_nor)
	fred.set_shader_parameter("arm_tex", green_arm)
	fred.set_shader_parameter("rust_albedo_tex", rusty_diff)
	_mat_fire_red = fred

	_mat_board_cream = StandardMaterial3D.new()
	_mat_board_cream.albedo_texture = _make_board_panel_texture()
	_mat_board_cream.roughness = 0.80
	_mat_board_cream.metallic = 0.10
	_mat_board_cream.normal_enabled = true
	_mat_board_cream.normal_texture = green_nor
	_mat_board_cream.normal_scale = 0.45

	_mat_dark_steel = _make_weathered(weathered_shader, 3, "#23282d", "#4d2212", 1.25, 1.55, 0.48, 0.82, 0.75, rusty_diff, rusty_nor, rusty_arm)
	_mat_cast_iron = _make_weathered(weathered_shader, 3, "#2e3338", "#5a2815", 1.35, 1.75, 0.54, 0.78, 0.80, rusty_diff, rusty_nor, rusty_arm)
	_mat_forged_steel = _make_weathered(weathered_shader, 2, "#8c9499", "#242628", 1.45, 1.15, 0.30, 0.88, 0.55, corr_diff, corr_nor, corr_rough)

	_mat_brass = base_dark.duplicate() as StandardMaterial3D
	_mat_brass.uv1_triplanar = true
	_mat_brass.uv1_world_triplanar = true
	_mat_brass.albedo_texture = null
	_mat_brass.albedo_color = Color("#8f6c2e")
	_mat_brass.metallic = 0.82
	_mat_brass.roughness = 0.38
	_mat_brass.normal_enabled = true
	_mat_brass.normal_texture = rusty_nor

	_mat_rubber = StandardMaterial3D.new()
	_mat_rubber.albedo_color = Color("#161717")
	_mat_rubber.roughness = 0.84
	_mat_rubber.metallic = 0.04
	_mat_rubber.normal_enabled = true
	_mat_rubber.normal_texture = green_nor
	_mat_rubber.normal_scale = 0.35

	_mat_canvas_hose = StandardMaterial3D.new()
	_mat_canvas_hose.albedo_color = Color("#746a54")
	_mat_canvas_hose.roughness = 0.92
	_mat_canvas_hose.metallic = 0.02
	_mat_canvas_hose.uv1_triplanar = true
	_mat_canvas_hose.uv1_world_triplanar = true
	_mat_canvas_hose.uv1_scale = Vector3(3.0, 3.0, 3.0)
	_mat_canvas_hose.normal_enabled = true
	_mat_canvas_hose.normal_texture = corr_nor
	_mat_canvas_hose.normal_scale = 0.85

	_mat_wood = StandardMaterial3D.new()
	_mat_wood.albedo_color = Color("#5b3b24")
	_mat_wood.roughness = 0.76
	_mat_wood.normal_enabled = true
	_mat_wood.normal_texture = green_nor
	_mat_wood.normal_scale = 0.40

	_mat_plaque = StandardMaterial3D.new()
	_mat_plaque.albedo_color = Color("#181e1b")
	_mat_plaque.roughness = 0.86
	_mat_plaque.metallic = 0.12
	_mat_plaque.specular_mode = BaseMaterial3D.SPECULAR_DISABLED

	_mat_gauge_face = StandardMaterial3D.new()
	_mat_gauge_face.albedo_texture = _make_manometer_dial_texture()
	_mat_gauge_face.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_mat_gauge_face.roughness = 0.55
	_mat_gauge_face.specular_mode = BaseMaterial3D.SPECULAR_DISABLED


func _make_weathered(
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
	mat.set_shader_parameter("kickplate_y_max", 0.35)
	mat.set_shader_parameter("soot_period_m", 4.0)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	return mat


func _make_board_panel_texture() -> ImageTexture:
	var sz: int = 256
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var cream: Color = Color("#b8ae94")
	var grime: Color = Color("#5a5446")
	var border_red: Color = Color("#8f1c16")
	for y: int in range(sz):
		for x: int in range(sz):
			var n: float = fposmod(sin(float(x) * 12.7 + float(y) * 41.3) * 9123.7, 1.0)
			var col: Color = cream.lerp(grime, n * 0.28)
			var edge_d: int = mini(mini(x, sz - 1 - x), mini(y, sz - 1 - y))
			if edge_d <= 10:
				col = col.lerp(border_red, 0.78)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _make_manometer_dial_texture() -> ImageTexture:
	var sz: int = 256
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var bg: Color = Color("#dcd3b8")
	var green: Color = Color("#249844")
	var red: Color = Color("#b8241e")
	var ink: Color = Color("#141614")
	img.fill(bg)
	var cx: float = float(sz) * 0.5
	var cy: float = float(sz) * 0.5
	var r_outer: float = float(sz) * 0.425
	var r_arc_hi: float = float(sz) * 0.390
	var r_arc_lo: float = float(sz) * 0.300
	for y: int in range(sz):
		for x: int in range(sz):
			var dx: float = float(x) - cx
			var dy: float = float(y) - cy
			var r: float = sqrt(dx * dx + dy * dy)
			if r > r_outer:
				img.set_pixel(x, y, ink)
			elif r > r_arc_lo and r < r_arc_hi:
				var ang: float = atan2(dy, dx)
				if ang < -0.5 or ang > 1.8:
					img.set_pixel(x, y, green)
				else:
					img.set_pixel(x, y, red)
	for s: int in range(88):
		var px: int = int(round(cx - float(s) * 0.65))
		var py: int = int(round(cy - float(s) * 0.65))
		for oy: int in range(-1, 2):
			for ox: int in range(-1, 2):
				if px + ox >= 0 and px + ox < sz and py + oy >= 0 and py + oy < sz:
					img.set_pixel(px + ox, py + oy, ink)
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _instance_kit_glb() -> void:
	var packed: PackedScene = load(PATH_KIT_GLB) as PackedScene
	if packed == null:
		push_error("[SovietFireStation3D] Failed to load %s" % PATH_KIT_GLB)
		return
	var inst: Node3D = packed.instantiate() as Node3D
	inst.name = "SovietFireStationKitGLB"
	add_child(inst)
	_apply_pbr_overrides_recursive(inst)


func _apply_pbr_overrides_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				if sm != null:
					mi.set_surface_override_material(si, _resolve_slot(sm.resource_name.to_lower()))
	for ch: Node in node.get_children():
		_apply_pbr_overrides_recursive(ch)


func _resolve_slot(mn: String) -> Material:
	if mn.contains("fire_red"):
		return _mat_fire_red
	if mn.contains("board_cream"):
		return _mat_board_cream
	if mn.contains("cast_iron"):
		return _mat_cast_iron
	if mn.contains("forged_steel"):
		return _mat_forged_steel
	if mn.contains("brass"):
		return _mat_brass
	if mn.contains("rubber"):
		return _mat_rubber
	if mn.contains("canvas_hose"):
		return _mat_canvas_hose
	if mn.contains("wood"):
		return _mat_wood
	if mn.contains("plaque"):
		return _mat_plaque
	if mn.contains("gauge_face"):
		return _mat_gauge_face
	return _mat_dark_steel


func _build_flush_signage() -> void:
	# 1. Header Sign ("ПОЖАРНЫЙ ЩИТ") flush on Board_HeaderInset (-X = -0.038)
	var hdr: Label3D = Label3D.new()
	hdr.name = "FireBoardTitleLabel"
	hdr.text = "ПОЖАРНЫЙ ЩИТ"
	hdr.font = _get_cyrillic_font()
	hdr.font_size = 42
	hdr.pixel_size = 0.00142
	hdr.modulate = Color("#efe5cc")
	hdr.outline_size = 2
	hdr.outline_modulate = Color("#121412")
	hdr.shaded = true
	hdr.position = Vector3(-0.040, 0.415, 0.0)
	hdr.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	add_child(hdr)

	# 2. Extinguisher Spec Label ("ОП-5 • ГОСТ") flush on OP5_InstructionPlate (Blender Y=-0.29 -> Godot Z=+0.29)
	var ext_lbl: Label3D = Label3D.new()
	ext_lbl.name = "OP5SpecLabel"
	ext_lbl.text = "ОП-5\nГОСТ 15855"
	ext_lbl.font = _get_cyrillic_font()
	ext_lbl.font_size = 28
	ext_lbl.pixel_size = 0.00086
	ext_lbl.modulate = Color("#efe5cc")
	ext_lbl.outline_size = 2
	ext_lbl.outline_modulate = Color("#121412")
	ext_lbl.shaded = true
	ext_lbl.position = Vector3(-0.193, -0.155, 0.29)
	ext_lbl.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	add_child(ext_lbl)

	# 3. Conical Sand Bucket Label ("ПЕСОК") pitched -19 deg against bucket cone (Blender Y=+0.185 -> Godot Z=-0.185)
	var sand_lbl: Label3D = Label3D.new()
	sand_lbl.name = "BucketSandLabel"
	sand_lbl.text = "ПЕСОК"
	sand_lbl.font = _get_cyrillic_font()
	sand_lbl.font_size = 30
	sand_lbl.pixel_size = 0.00105
	sand_lbl.modulate = Color("#efe5cc")
	sand_lbl.outline_size = 2
	sand_lbl.outline_modulate = Color("#121412")
	sand_lbl.shaded = true
	sand_lbl.position = Vector3(-0.236, 0.035, -0.185)
	sand_lbl.rotation_degrees = Vector3(-19.0, -90.0, 0.0)
	add_child(sand_lbl)
