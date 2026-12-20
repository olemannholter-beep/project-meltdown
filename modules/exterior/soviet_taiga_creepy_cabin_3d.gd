class_name SovietTaigaCreepyCabin3D
extends Node3D

## Creepy 1984 Soviet Forestry / Watchman Cabin ("ПОСТ №7 • СЕКТОР 84") tucked deep
## inside the Siberian taiga forest North (-Z, right) of Collapsed Tunnel №4.
## Features:
##   - 355-part Blender 5.3 CAD assembly (`soviet_taiga_creepy_cabin.glb`, BasisU =2)
##   - 2K Poly Haven CC0 PBR materials + opt-in FLOAT_COLOR (COLOR_0) shader wear
##   - Uneasy amber kerosene lantern & boarded-window spill lights subtly visible through pines
##   - Slow rising woodsmoke plume (headless-gated), flush Cyrillic/Kremlin plaques,
##     analytical Jolt BoxShape3D/CylinderShape3D proxies (trimesh=0), zero-leak _exit_tree().

const PATH_CABIN_GLB: String = "res://assets/models/exterior/soviet_taiga_creepy_cabin.glb"
const PATH_ENAMEL_SHADER: String = "res://shared/shaders/soviet_machinery_enamel.gdshader"
const PATH_METAL_SHADER: String = "res://shared/shaders/weathered_industrial_metal.gdshader"
const PATH_STEAM_SHADER: String = "res://shared/shaders/steam_plume_soft.gdshader"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_NOISE_TEX: String = "res://shared/materials/wet_floor_puddle_noise_512.png"

const PATH_BARK_DIFF: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_diff_2k.png"
const PATH_BARK_NOR: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_nor_gl_2k.png"
const PATH_BARK_ARM: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_arm_2k.png"

const PATH_PLANKS_DIFF: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_diff_2k.png"
const PATH_PLANKS_NOR: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_nor_gl_2k.png"
const PATH_PLANKS_ARM: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_arm_2k.png"

const PATH_STONE_DIFF: String = "res://assets/materials/polyhaven/rock_boulder_cracked/rock_boulder_cracked_diff_2k.png"
const PATH_STONE_NOR: String = "res://assets/materials/polyhaven/rock_boulder_cracked/rock_boulder_cracked_nor_gl_2k.png"
const PATH_STONE_ARM: String = "res://assets/materials/polyhaven/rock_boulder_cracked/rock_boulder_cracked_arm_2k.png"

const PATH_SNOW2_DIFF: String = "res://assets/materials/polyhaven/snow_02/snow_02_diff_2k.png"
const PATH_SNOW2_NOR: String = "res://assets/materials/polyhaven/snow_02/snow_02_nor_gl_2k.png"
const PATH_SNOW2_ARM: String = "res://assets/materials/polyhaven/snow_02/snow_02_arm_2k.png"

const PATH_CORR_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_CORR_NOR: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_CORR_ARM: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_arm_2k.png"

const PATH_RUST3_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_diff_2k.png"
const PATH_RUST3_NOR: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_nor_gl_2k.png"
const PATH_RUST3_ARM: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_arm_2k.png"

const PATH_GREEN_RUST_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_RUST_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_RUST_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"

const PATH_RUST_SHEET_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"

var _shared_mats: Dictionary = {}
var _static_body: StaticBody3D = null
var _proxy_count: int = 0
var _cabin_root: Node3D = null
var _lantern_lt: OmniLight3D = null
var _porch_spot: SpotLight3D = null
var _interior_lt: OmniLight3D = null
var _moon_rim_spot: SpotLight3D = null
var _smoke_particles: GPUParticles3D = null
var _smoke_mat: ShaderMaterial = null
var _owned_mats: Array[Material] = []
var _owned_shader_mats: Array[ShaderMaterial] = []
var _owned_textures: Array[Texture2D] = []
var _eng_font: Font = null
var _cyr_font: SystemFont = null
var _anim_time: float = 0.0


func setup_and_build(shared_mats: Dictionary = {}) -> void:
	_shared_mats = shared_mats.duplicate()
	_rebuild_cabin()


func _exit_tree() -> void:
	_cleanup_resources()


func _cleanup_resources() -> void:
	if is_instance_valid(_smoke_particles):
		_smoke_particles.emitting = false
		_smoke_particles.process_material = null
		_smoke_particles.draw_pass_1 = null
	_smoke_particles = null
	if _smoke_mat != null:
		_smoke_mat.set_shader_parameter("noise_tex", null)
	_smoke_mat = null
	for m: Material in _owned_mats:
		if m is StandardMaterial3D:
			var sm: StandardMaterial3D = m as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
			sm.metallic_texture = null
	for shm: ShaderMaterial in _owned_shader_mats:
		if shm != null:
			shm.set_shader_parameter("albedo_tex", null)
			shm.set_shader_parameter("normal_tex", null)
			shm.set_shader_parameter("arm_tex", null)
			shm.set_shader_parameter("rust_albedo_tex", null)
	_owned_shader_mats.clear()
	_owned_mats.clear()
	_owned_textures.clear()
	_shared_mats.clear()
	_cabin_root = null
	_lantern_lt = null
	_porch_spot = null
	_interior_lt = null
	_moon_rim_spot = null
	_static_body = null
	_eng_font = null
	_cyr_font = null


func get_collision_proxy_count() -> int:
	return _proxy_count


func update_runtime(delta: float) -> void:
	_anim_time += delta
	if GameState.qa_smoke_mode:
		if is_instance_valid(_lantern_lt):
			_lantern_lt.light_energy = 7.4
		if is_instance_valid(_interior_lt):
			_interior_lt.light_energy = 5.8
		return

	# Uneasy kerosene lantern draft & faint hearth pulse inside the dark taiga
	var flicker: float = 0.88 + 0.12 * sin(_anim_time * 6.7 + sin(_anim_time * 2.9) * 0.8)
	var draft_dip: float = 0.68 if sin(_anim_time * 17.3) * sin(_anim_time * 4.1) > 0.78 else 1.0
	if is_instance_valid(_lantern_lt):
		_lantern_lt.light_energy = 7.4 * flicker * draft_dip
	if is_instance_valid(_porch_spot):
		_porch_spot.light_energy = 8.2 * flicker * draft_dip
	if is_instance_valid(_interior_lt):
		_interior_lt.light_energy = 5.8 * (0.92 + 0.08 * sin(_anim_time * 4.3 + 1.1))


func _rebuild_cabin() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_cleanup_resources()
	_proxy_count = 0

	_static_body = StaticBody3D.new()
	_static_body.name = "TaigaCabinStaticBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	if ResourceLoader.exists(PATH_KREMLIN_FONT):
		_eng_font = load(PATH_KREMLIN_FONT) as Font
	_cyr_font = SystemFont.new()
	_cyr_font.font_names = PackedStringArray(["Bahnschrift", "Arial", "DejaVu Sans"])

	if not ResourceLoader.exists(PATH_CABIN_GLB):
		push_warning("[SovietTaigaCreepyCabin3D] Missing GLB: %s" % PATH_CABIN_GLB)
		return
	var ps: PackedScene = load(PATH_CABIN_GLB) as PackedScene
	if ps == null:
		return
	_cabin_root = ps.instantiate() as Node3D
	if _cabin_root == null:
		return
	_cabin_root.name = "TaigaCreepyCabinGLB"
	add_child(_cabin_root)

	_apply_pbr_materials(_cabin_root)
	_build_flush_plaques()
	_build_cabin_lighting()
	_build_analytical_proxies()

	if DisplayServer.get_name() != "headless" and not Engine.is_editor_hint():
		_build_chimney_woodsmoke()


func _load_tex(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	var t: Texture2D = load(path) as Texture2D
	if t != null:
		_owned_textures.append(t)
	return t


func _make_pbr_std(
	diff_path: String,
	nor_path: String,
	arm_path: String,
	tint: Color,
	uv_scale: Vector3,
	rough_bias: float = 1.0,
	metal_val: float = 0.0
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.albedo_texture = _load_tex(diff_path)
	mat.normal_enabled = true
	mat.normal_texture = _load_tex(nor_path)
	mat.normal_scale = 1.15
	var arm_tex: Texture2D = _load_tex(arm_path)
	if arm_tex != null:
		mat.ao_enabled = true
		mat.ao_texture = arm_tex
		mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.ao_light_affect = 0.72
		mat.roughness_texture = arm_tex
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		mat.metallic_texture = arm_tex
		mat.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	mat.roughness = rough_bias
	mat.metallic = metal_val
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = false
	mat.uv1_scale = uv_scale
	mat.uv1_triplanar_sharpness = 8.0
	_owned_mats.append(mat)
	return mat


func _make_metal_shader_mat(
	wear_mode: int,
	base_col: Color,
	sec_col: Color,
	diff_path: String,
	nor_path: String,
	arm_path: String,
	uv_scale: float,
	base_rough: float,
	base_metal: float,
	wear_amt: float,
	vcol_wear: float
) -> ShaderMaterial:
	var sh: Shader = load(PATH_METAL_SHADER) as Shader
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("wear_mode", wear_mode)
	sm.set_shader_parameter("base_color", base_col)
	sm.set_shader_parameter("secondary_color", sec_col)
	sm.set_shader_parameter("uv_scale", uv_scale)
	sm.set_shader_parameter("base_roughness", base_rough)
	sm.set_shader_parameter("base_metallic", base_metal)
	sm.set_shader_parameter("wear_amount", wear_amt)
	sm.set_shader_parameter("vertex_wear_strength", vcol_wear)
	sm.set_shader_parameter("albedo_tex", _load_tex(diff_path))
	sm.set_shader_parameter("normal_tex", _load_tex(nor_path))
	sm.set_shader_parameter("arm_tex", _load_tex(arm_path))
	_owned_shader_mats.append(sm)
	return sm


func _make_enamel_shader_mat(enamel_col: Color, vcol_wear: float) -> ShaderMaterial:
	var sh: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("enamel_color", enamel_col)
	sm.set_shader_parameter("base_roughness", 0.42)
	sm.set_shader_parameter("base_metallic", 0.22)
	sm.set_shader_parameter("chip_amount", 0.78)
	sm.set_shader_parameter("rust_patch_amount", 0.62)
	sm.set_shader_parameter("oil_strength", 0.55)
	sm.set_shader_parameter("uv_scale", 1.8)
	sm.set_shader_parameter("vertex_wear_strength", vcol_wear)
	sm.set_shader_parameter("albedo_tex", _load_tex(PATH_GREEN_RUST_DIFF))
	sm.set_shader_parameter("normal_tex", _load_tex(PATH_GREEN_RUST_NOR))
	sm.set_shader_parameter("arm_tex", _load_tex(PATH_GREEN_RUST_ARM))
	sm.set_shader_parameter("rust_albedo_tex", _load_tex(PATH_RUST_SHEET_DIFF))
	_owned_shader_mats.append(sm)
	return sm


func _apply_pbr_materials(root_node: Node) -> void:
	var m_logs: Material = _make_pbr_std(PATH_BARK_DIFF, PATH_BARK_NOR, PATH_BARK_ARM, Color("#6b5542"), Vector3(0.85, 0.85, 0.85), 0.94, 0.02)
	var m_planks: Material = _make_pbr_std(PATH_PLANKS_DIFF, PATH_PLANKS_NOR, PATH_PLANKS_ARM, Color("#735b46"), Vector3(1.15, 1.15, 1.15), 0.88, 0.02)
	var m_trim: Material = _make_pbr_std(PATH_PLANKS_DIFF, PATH_PLANKS_NOR, PATH_PLANKS_ARM, Color("#3a4d3f"), Vector3(1.25, 1.25, 1.25), 0.78, 0.04)
	var m_stone: Material = _make_pbr_std(PATH_STONE_DIFF, PATH_STONE_NOR, PATH_STONE_ARM, Color("#6d6b68"), Vector3(0.95, 0.95, 0.95), 0.95, 0.02)
	var m_snow: Material = _make_pbr_std(PATH_SNOW2_DIFF, PATH_SNOW2_NOR, PATH_SNOW2_ARM, Color("#c7d2e0"), Vector3(0.65, 0.65, 0.65), 0.88, 0.0)
	var m_interior: Material = _make_pbr_std(PATH_PLANKS_DIFF, PATH_PLANKS_NOR, PATH_PLANKS_ARM, Color("#1a1511"), Vector3(1.10, 1.10, 1.10), 0.96, 0.0)

	var m_roof: Material = _make_metal_shader_mat(
		3, Color("#49534e"), Color("#6b2f1b"), PATH_CORR_DIFF, PATH_CORR_NOR, PATH_CORR_ARM, 1.10, 0.58, 0.52, 0.82, 0.85
	)
	var m_rust: Material = _make_metal_shader_mat(
		3, Color("#563222"), Color("#68251a"), PATH_RUST3_DIFF, PATH_RUST3_NOR, PATH_RUST3_ARM, 1.35, 0.74, 0.48, 0.86, 0.85
	)
	var m_iron: Material = _make_metal_shader_mat(
		3, Color("#242728"), Color("#522618"), PATH_RUST3_DIFF, PATH_RUST3_NOR, PATH_RUST3_ARM, 1.60, 0.46, 0.84, 0.72, 0.82
	)
	var m_brass: Material = _make_metal_shader_mat(
		0, Color("#8a682a"), Color("#3c2a12"), PATH_RUST3_DIFF, PATH_RUST3_NOR, PATH_RUST3_ARM, 1.80, 0.34, 0.88, 0.55, 0.75
	)
	var m_enamel: Material = _make_enamel_shader_mat(Color("#23332b"), 0.85)

	var m_glass_lit: StandardMaterial3D = StandardMaterial3D.new()
	m_glass_lit.albedo_color = Color("#ffaa48")
	m_glass_lit.roughness = 0.28
	m_glass_lit.emission_enabled = true
	m_glass_lit.emission = Color("#ff8a24")
	m_glass_lit.emission_energy_multiplier = 2.65
	_owned_mats.append(m_glass_lit)

	var m_lantern_glass: StandardMaterial3D = StandardMaterial3D.new()
	m_lantern_glass.albedo_color = Color("#ffc46b")
	m_lantern_glass.roughness = 0.16
	m_lantern_glass.emission_enabled = true
	m_lantern_glass.emission = Color("#ff922b")
	m_lantern_glass.emission_energy_multiplier = 4.10
	_owned_mats.append(m_lantern_glass)

	var mat_map: Dictionary = {
		"mat_cabin_logs": m_logs,
		"mat_cabin_planks": m_planks,
		"mat_cabin_trim": m_trim,
		"mat_cabin_stone": m_stone,
		"mat_cabin_snow": m_snow,
		"mat_cabin_roof": m_roof,
		"mat_cabin_rust": m_rust,
		"mat_cabin_iron": m_iron,
		"mat_cabin_brass": m_brass,
		"mat_cabin_enamel": m_enamel,
		"mat_cabin_glass_lit": m_glass_lit,
		"mat_lantern_glass": m_lantern_glass,
		"mat_cabin_interior_dark": m_interior,
	}

	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var n: Node = stack.pop_back() as Node
		for ch: Node in n.get_children():
			stack.append(ch)
		if n is MeshInstance3D:
			var mi: MeshInstance3D = n as MeshInstance3D
			var mesh_res: Mesh = mi.mesh
			if mesh_res == null:
				continue
			for si: int in range(mesh_res.get_surface_count()):
				var smat: Material = mesh_res.surface_get_material(si)
				if smat != null and mat_map.has(smat.resource_name):
					mi.set_surface_override_material(si, mat_map[smat.resource_name] as Material)
				elif mat_map.has(mi.name.trim_prefix("Cabin_")):
					mi.set_surface_override_material(si, mat_map[mi.name.trim_prefix("Cabin_")] as Material)


func _build_flush_plaques() -> void:
	# 1. Porch Forestry Plaque: Blender loc=(-1.55, -1.21, 1.98), rot=(+90, 0, 0) -> Godot (-1.55, 1.98, 1.21)
	var porch_lbl: Label3D = Label3D.new()
	porch_lbl.name = "PorchForestryLabel3D"
	porch_lbl.text = "POST No. 7 - SECTOR 84"
	if _eng_font != null:
		porch_lbl.font = _eng_font
	porch_lbl.font_size = 18
	porch_lbl.pixel_size = 0.0010
	porch_lbl.modulate = Color("#e6dec3")
	porch_lbl.outline_size = 0
	porch_lbl.shaded = false
	porch_lbl.position = Vector3(-1.55, 1.98, 1.219)
	add_child(porch_lbl)

	# 2. Glade Warning Sign: Blender loc=(2.33, -3.56, 1.28), rot=(90, 0, -20) -> Godot (2.33, 1.28, 3.56), yaw=-20 deg
	var yaw_b: Basis = Basis(Vector3.UP, deg_to_rad(-20.0))
	var face_center: Vector3 = Vector3(2.33, 1.28, 3.56) + yaw_b * Vector3(0.0, 0.0, 0.011)
	var warn_lbl: Label3D = Label3D.new()
	warn_lbl.name = "GladeWarningLabel3D"
	warn_lbl.text = "ОПАСНАЯ ЗОНА\nПОСТ № 7"
	if _cyr_font != null:
		warn_lbl.font = _cyr_font
	warn_lbl.font_size = 28
	warn_lbl.pixel_size = 0.0012
	warn_lbl.modulate = Color("#ffb000")
	warn_lbl.outline_size = 2
	warn_lbl.outline_modulate = Color("#141414")
	warn_lbl.shaded = false
	warn_lbl.line_spacing = 4.0
	warn_lbl.transform = Transform3D(yaw_b, face_center)
	add_child(warn_lbl)


func _build_cabin_lighting() -> void:
	# 1. Porch Storm Lantern OmniLight3D (volumetric amber haze dimly visible through taiga pines from tunnel!)
	_lantern_lt = OmniLight3D.new()
	_lantern_lt.name = "CabinPorchLanternLight"
	_lantern_lt.position = Vector3(0.08, 1.88, 2.54)
	_lantern_lt.light_color = Color("#ff8e2c")
	_lantern_lt.light_energy = 7.4
	_lantern_lt.omni_range = 21.0
	_lantern_lt.omni_attenuation = 1.15
	_lantern_lt.light_volumetric_fog_energy = 3.8
	_lantern_lt.shadow_enabled = false
	_lantern_lt.distance_fade_enabled = true
	_lantern_lt.distance_fade_begin = 210.0
	_lantern_lt.distance_fade_length = 45.0
	add_child(_lantern_lt)

	# 2. Single-pass downward shadow SpotLight3D from storm lantern carving porch posts, axe stump & steps
	_porch_spot = SpotLight3D.new()
	_porch_spot.name = "CabinPorchShadowSpot"
	_porch_spot.light_color = Color("#ff9838")
	_porch_spot.light_energy = 8.2
	_porch_spot.spot_range = 14.5
	_porch_spot.spot_angle = 62.0
	_porch_spot.spot_attenuation = 1.10
	_porch_spot.light_volumetric_fog_energy = 2.0
	_porch_spot.shadow_enabled = true
	_porch_spot.shadow_bias = 0.04
	_porch_spot.shadow_normal_bias = 1.25
	_porch_spot.distance_fade_enabled = true
	_porch_spot.distance_fade_begin = 140.0
	_porch_spot.distance_fade_shadow = 80.0
	_porch_spot.distance_fade_length = 35.0
	add_child(_porch_spot)
	_porch_spot.look_at_from_position(Vector3(0.08, 1.98, 2.60), Vector3(0.35, 0.20, 3.25), Vector3.UP)

	# 3. Interior Hearth Spill OmniLight3D bleeding through ajar doorway slit & crooked window gaps
	_interior_lt = OmniLight3D.new()
	_interior_lt.name = "CabinInteriorSpillLight"
	_interior_lt.position = Vector3(-0.32, 1.48, 0.55)
	_interior_lt.light_color = Color("#ff6f1c")
	_interior_lt.light_energy = 5.8
	_interior_lt.omni_range = 14.0
	_interior_lt.omni_attenuation = 1.18
	_interior_lt.light_volumetric_fog_energy = 2.4
	_interior_lt.shadow_enabled = false
	_interior_lt.distance_fade_enabled = true
	_interior_lt.distance_fade_begin = 190.0
	_interior_lt.distance_fade_length = 45.0
	add_child(_interior_lt)

	# 4. Cold Steel-Blue Moonlight Silhouette Rim (zero volumetric fog injection, reveals snow roof & chimney)
	_moon_rim_spot = SpotLight3D.new()
	_moon_rim_spot.name = "CabinColdMoonRimSpot"
	_moon_rim_spot.light_color = Color("#6f9ec4")
	_moon_rim_spot.light_energy = 11.0
	_moon_rim_spot.spot_range = 18.0
	_moon_rim_spot.spot_angle = 52.0
	_moon_rim_spot.spot_attenuation = 1.10
	_moon_rim_spot.light_volumetric_fog_energy = 0.0
	_moon_rim_spot.shadow_enabled = false
	_moon_rim_spot.distance_fade_enabled = true
	_moon_rim_spot.distance_fade_begin = 110.0
	_moon_rim_spot.distance_fade_length = 30.0
	add_child(_moon_rim_spot)
	_moon_rim_spot.look_at_from_position(Vector3(-6.2, 8.2, -5.8), Vector3(0.0, 2.2, 0.4), Vector3.UP)


func _build_chimney_woodsmoke() -> void:
	var sh: Shader = load(PATH_STEAM_SHADER) as Shader
	_smoke_mat = ShaderMaterial.new()
	_smoke_mat.shader = sh
	_smoke_mat.set_shader_parameter("steam_tint", Color(0.56, 0.61, 0.68, 1.0))
	_smoke_mat.set_shader_parameter("softness", 0.72)
	_smoke_mat.set_shader_parameter("density", 0.42)
	_smoke_mat.set_shader_parameter("noise_tex", _load_tex(PATH_NOISE_TEX))
	_owned_shader_mats.append(_smoke_mat)

	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.95, 1.10)
	qm.material = _smoke_mat

	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.14
	pm.direction = Vector3(0.18, 1.0, 0.10)
	pm.spread = 16.0
	pm.initial_velocity_min = 0.65
	pm.initial_velocity_max = 1.15
	pm.gravity = Vector3(0.12, 0.18, 0.04)
	pm.scale_min = 0.55
	pm.scale_max = 1.85
	_owned_mats.append(pm)

	_smoke_particles = GPUParticles3D.new()
	_smoke_particles.name = "CabinStovepipeSmoke"
	_smoke_particles.position = Vector3(1.35, 5.05, 0.25)
	_smoke_particles.amount = 18
	_smoke_particles.lifetime = 4.6
	_smoke_particles.preprocess = 1.5
	_smoke_particles.visibility_aabb = AABB(Vector3(-4.0, -0.5, -4.0), Vector3(8.0, 8.0, 8.0))
	_smoke_particles.process_material = pm
	_smoke_particles.draw_pass_1 = qm
	add_child(_smoke_particles)


func _build_analytical_proxies() -> void:
	_add_box_proxy("CabinMainWallProxy", Vector3(4.65, 2.85, 3.75), Vector3(0.0, 1.62, -0.70))
	_add_box_proxy("WestChimneyProxy", Vector3(0.76, 4.45, 0.92), Vector3(-2.48, 2.22, -0.70))
	_add_box_proxy("PorchDeckProxy", Vector3(4.55, 0.36, 1.80), Vector3(0.0, 0.18, 1.98))
	_add_box_proxy("PorchStepsProxy", Vector3(1.32, 0.28, 0.72), Vector3(-0.50, 0.14, 3.16))
	for idx: int in range(4):
		var px: float = [-2.12, -1.14, 0.16, 2.12][idx]
		_add_cyl_proxy("PorchPostProxy_%d" % idx, 0.08, 2.25, Vector3(px, 1.32, 2.72))
	_add_cyl_proxy("ChoppingStumpProxy", 0.30, 0.65, Vector3(3.15, 0.32, 2.95))
	_add_cyl_proxy("KeroseneBarrelProxy", 0.31, 0.95, Vector3(2.95, 0.50, 0.55))
	_add_cyl_proxy("LeaningWarningPostProxy", 0.10, 1.60, Vector3(2.30, 0.80, 3.52))


func _add_box_proxy(p_name: String, size: Vector3, pos: Vector3) -> void:
	if _static_body == null:
		return
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = pos
	_static_body.add_child(cs)
	_proxy_count += 1


func _add_cyl_proxy(p_name: String, rad: float, h: float, pos: Vector3) -> void:
	if _static_body == null:
		return
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var cy: CylinderShape3D = CylinderShape3D.new()
	cy.radius = rad
	cy.height = h
	cs.shape = cy
	cs.position = pos
	_static_body.add_child(cs)
	_proxy_count += 1
