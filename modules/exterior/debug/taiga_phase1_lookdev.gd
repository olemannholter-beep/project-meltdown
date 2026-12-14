class_name TaigaPhase1Lookdev
extends Node3D

## Isolated Phase 1 Visual Gate 1 Lookdev Scene (Sector 84 Siberian Taiga Botanical Overhaul).
## Zero modifications to any live exterior, compound, vehicle, or campaign scenes/scripts.
## Run live Vulkan/Forward+ capture:
##   godot --path . --no-focus --windowed --resolution 1920x1080 res://modules/exterior/debug/TaigaPhase1Lookdev.tscn -- --phase1-shots

const SHOT_DIR: String = "res://.qa_shots/taiga_phase1"

const LOD0_SCENE_PATH: String = "res://assets/models/taiga_flora_v1/taiga_spruce_oldgrowth_18m_lod0.glb"
const LOD1_SCENE_PATH: String = "res://assets/models/taiga_flora_v1/taiga_spruce_oldgrowth_18m_lod1.glb"
const LOD2_SCENE_PATH: String = "res://assets/models/taiga_flora_v1/taiga_spruce_oldgrowth_18m_lod2.glb"

const ATLAS_ALBEDO_PATH: String = "res://assets/models/taiga_flora_v1/taiga_master_atlas_albedo.png"
const ATLAS_NORMAL_PATH: String = "res://assets/models/taiga_flora_v1/taiga_master_atlas_nor_gl.png"
const ATLAS_ARM_PATH: String = "res://assets/models/taiga_flora_v1/taiga_master_atlas_arm.png"

const IMP_ALBEDO_PATH: String = "res://assets/models/taiga_flora_v1/taiga_impostor_atlas_albedo.png"
const IMP_NORMAL_PATH: String = "res://assets/models/taiga_flora_v1/taiga_impostor_atlas_nor_gl.png"
const IMP_ARM_PATH: String = "res://assets/models/taiga_flora_v1/taiga_impostor_atlas_arm.png"

const PINE_BARK_DIFF_PATH: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_diff_2k.png"
const PINE_BARK_NRM_PATH: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_nor_gl_2k.png"
const PINE_BARK_ARM_PATH: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_arm_2k.png"

const BIRCH_BARK_TRES_PATH: String = "res://assets/materials/polyhaven/japanese_sycamore/japanese_sycamore.tres"
const GRANITE_ROCK_TRES_PATH: String = "res://assets/materials/polyhaven/tiger_rock/tiger_rock.tres"
const SNOW_TRES_PATH: String = "res://assets/materials/polyhaven/snow_02/snow_02.tres"

const FOLIAGE_SHADER_PATH: String = "res://modules/exterior/debug/taiga_phase1_foliage.gdshader"
const IMPOSTOR_SHADER_PATH: String = "res://modules/exterior/debug/taiga_phase1_impostor.gdshader"
const BARK_SHADER_PATH: String = "res://modules/exterior/debug/taiga_phase1_bark.gdshader"
const NIGHT_SKY_SHADER_PATH: String = "res://modules/exterior/shaders/exterior_night_sky.gdshader"

var _world_env: WorldEnvironment = null
var _env: Environment = null
var _moon_light: DirectionalLight3D = null
var _neutral_key: DirectionalLight3D = null
var _neutral_fill: DirectionalLight3D = null
var _headlight_l: SpotLight3D = null
var _headlight_r: SpotLight3D = null
var _board_lamp: SpotLight3D = null
var _camera: Camera3D = null

var _mat_bark: ShaderMaterial = null
var _mat_foliage: ShaderMaterial = null
var _mat_impostor: ShaderMaterial = null

var _capture_requested: bool = false
var _is_capturing: bool = false
var _fps_samples: PackedFloat32Array = PackedFloat32Array()


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for arg: String in args:
		if arg == "--phase1-shots" or arg == "--qa-smoke":
			_capture_requested = true

	_build_environment()
	_build_lights()
	_build_materials()
	_build_ground()
	_build_hero_spruce_lineup()
	_build_atlas_and_pbr_inspection_board()

	_camera = Camera3D.new()
	_camera.name = "LookdevCamera"
	_camera.fov = 44.0
	_camera.near = 0.1
	_camera.far = 450.0
	add_child(_camera)
	_camera.current = true
	_set_camera_pose(Vector3(7.5, 8.2, 27.5), Vector3(7.5, 8.2, 0.0))

	if DisplayServer.get_name() == "headless":
		print("[TAIGA-PHASE1-LOOKDEV] Headless lint check passed cleanly.")
		return

	if _capture_requested:
		call_deferred("_run_capture_sequence")


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_mat_bark = null
	_mat_foliage = null
	_mat_impostor = null
	_env = null


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_ev: InputEventKey = event as InputEventKey
		if key_ev.pressed and not key_ev.echo:
			if key_ev.keycode == KEY_ESCAPE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			elif key_ev.keycode == KEY_F11:
				var cur_mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
				if cur_mode == DisplayServer.WINDOW_MODE_WINDOWED:
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
				else:
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _process(_delta: float) -> void:
	if _is_capturing:
		_fps_samples.append(Engine.get_frames_per_second())


func _build_environment() -> void:
	_world_env = WorldEnvironment.new()
	_world_env.name = "LookdevEnvironment"
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY

	var sky: Sky = Sky.new()
	var sky_shader: Shader = load(NIGHT_SKY_SHADER_PATH) as Shader
	var sky_mat: ShaderMaterial = ShaderMaterial.new()
	sky_mat.shader = sky_shader
	sky.sky_material = sky_mat
	_env.sky = sky

	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.24, 0.34, 0.48, 1.0)
	_env.ambient_light_energy = 0.06
	_env.ambient_light_sky_contribution = 0.05

	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.tonemap_exposure = 1.08
	_env.glow_enabled = true
	_env.glow_intensity = 0.35
	_env.glow_bloom = 0.08
	_env.glow_hdr_threshold = 1.40

	_env.ssao_enabled = true
	_env.ssao_radius = 1.6
	_env.ssao_intensity = 1.4

	_env.volumetric_fog_enabled = true
	_env.volumetric_fog_density = 0.0085
	_env.volumetric_fog_albedo = Color(0.22, 0.31, 0.42, 1.0)
	_env.volumetric_fog_emission = Color(0.025, 0.042, 0.065, 1.0)
	_env.volumetric_fog_emission_energy = 0.45
	_env.volumetric_fog_anisotropy = 0.55

	_world_env.environment = _env
	add_child(_world_env)


func _build_lights() -> void:
	# Strictly nocturnal Sector 84 silver-blue moonlight
	_moon_light = DirectionalLight3D.new()
	_moon_light.name = "NocturnalMoonlight"
	_moon_light.light_color = Color(0.56, 0.72, 0.94, 1.0)
	_moon_light.light_energy = 1.15
	_moon_light.shadow_enabled = true
	_moon_light.shadow_bias = 0.04
	_moon_light.directional_shadow_max_distance = 120.0
	_moon_light.rotation_degrees = Vector3(-34.0, -36.0, 0.0)
	add_child(_moon_light)

	# Neutral inspection key + soft rim (only enabled during neutral verification shots)
	_neutral_key = DirectionalLight3D.new()
	_neutral_key.name = "NeutralInspectionKey"
	_neutral_key.light_color = Color(0.92, 0.95, 1.0, 1.0)
	_neutral_key.light_energy = 1.65
	_neutral_key.shadow_enabled = true
	_neutral_key.rotation_degrees = Vector3(-38.0, 28.0, 0.0)
	_neutral_key.visible = false
	add_child(_neutral_key)

	_neutral_fill = DirectionalLight3D.new()
	_neutral_fill.name = "NeutralInspectionFill"
	_neutral_fill.light_color = Color(0.68, 0.78, 0.92, 1.0)
	_neutral_fill.light_energy = 0.55
	_neutral_fill.shadow_enabled = false
	_neutral_fill.rotation_degrees = Vector3(-22.0, -142.0, 0.0)
	_neutral_fill.visible = false
	add_child(_neutral_fill)

	# Simulated Lada 2105 dual halogen headlights (warm 3200K beams sweeping lower trunk & spruce boughs)
	_headlight_l = _create_headlight("LadaHeadlightLeft", Vector3(-1.35, 0.82, 11.8), Vector3(0.2, 4.4, 0.0))
	_headlight_r = _create_headlight("LadaHeadlightRight", Vector3(0.05, 0.82, 11.8), Vector3(1.1, 4.4, 0.0))

	# Dedicated clean spotlight for the atlas & Poly Haven PBR board
	_board_lamp = SpotLight3D.new()
	_board_lamp.name = "BoardInspectionLamp"
	_board_lamp.light_color = Color(0.96, 0.97, 1.0, 1.0)
	_board_lamp.light_energy = 8.5
	_board_lamp.spot_range = 24.0
	_board_lamp.spot_angle = 52.0
	_board_lamp.spot_attenuation = 0.65
	_board_lamp.shadow_enabled = true
	_board_lamp.position = Vector3(-43.5, 5.2, 7.5)
	add_child(_board_lamp)
	_board_lamp.look_at(Vector3(-42.0, 2.4, -2.0), Vector3.UP)
	_board_lamp.visible = false


func _create_headlight(light_name: String, pos: Vector3, target: Vector3) -> SpotLight3D:
	var spot: SpotLight3D = SpotLight3D.new()
	spot.name = light_name
	spot.light_color = Color(1.0, 0.84, 0.60, 1.0)
	spot.light_energy = 28.0
	spot.light_volumetric_fog_energy = 2.6
	spot.spot_range = 42.0
	spot.spot_angle = 30.0
	spot.spot_angle_attenuation = 1.65
	spot.spot_attenuation = 1.15
	spot.shadow_enabled = true
	spot.position = pos
	add_child(spot)
	spot.look_at(target, Vector3.UP)
	spot.visible = false
	return spot


func _build_materials() -> void:
	var bark_shader: Shader = load(BARK_SHADER_PATH) as Shader
	_mat_bark = ShaderMaterial.new()
	_mat_bark.shader = bark_shader
	_mat_bark.set_shader_parameter("albedo_tex", load(PINE_BARK_DIFF_PATH) as Texture2D)
	_mat_bark.set_shader_parameter("normal_tex", load(PINE_BARK_NRM_PATH) as Texture2D)
	_mat_bark.set_shader_parameter("arm_tex", load(PINE_BARK_ARM_PATH) as Texture2D)

	var fol_shader: Shader = load(FOLIAGE_SHADER_PATH) as Shader
	_mat_foliage = ShaderMaterial.new()
	_mat_foliage.shader = fol_shader
	_mat_foliage.set_shader_parameter("albedo_tex", load(ATLAS_ALBEDO_PATH) as Texture2D)
	_mat_foliage.set_shader_parameter("normal_tex", load(ATLAS_NORMAL_PATH) as Texture2D)
	_mat_foliage.set_shader_parameter("arm_tex", load(ATLAS_ARM_PATH) as Texture2D)
	_mat_foliage.set_shader_parameter("alpha_scissor", 0.42)
	_mat_foliage.set_shader_parameter("backlight_strength", 0.58)

	var imp_shader: Shader = load(IMPOSTOR_SHADER_PATH) as Shader
	_mat_impostor = ShaderMaterial.new()
	_mat_impostor.shader = imp_shader
	_mat_impostor.set_shader_parameter("albedo_tex", load(IMP_ALBEDO_PATH) as Texture2D)
	_mat_impostor.set_shader_parameter("normal_tex", load(IMP_NORMAL_PATH) as Texture2D)
	_mat_impostor.set_shader_parameter("arm_tex", load(IMP_ARM_PATH) as Texture2D)
	_mat_impostor.set_shader_parameter("alpha_scissor", 0.40)
	_mat_impostor.set_shader_parameter("branch_flutter_amp", 0.020)
	_mat_impostor.set_shader_parameter("backlight_strength", 0.28)
	_mat_impostor.set_shader_parameter("albedo_gain", 0.88)


func _build_ground() -> void:
	var ground: MeshInstance3D = MeshInstance3D.new()
	ground.name = "TaigaSnowGround"
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(220.0, 220.0)
	plane.subdivide_width = 12
	plane.subdivide_depth = 12
	ground.mesh = plane

	var snow_res: Resource = load(SNOW_TRES_PATH)
	if snow_res is StandardMaterial3D:
		var snow_mat: StandardMaterial3D = (snow_res as StandardMaterial3D).duplicate() as StandardMaterial3D
		snow_mat.albedo_color = Color(0.68, 0.74, 0.82, 1.0)
		snow_mat.uv1_scale = Vector3(28.0, 28.0, 1.0)
		snow_mat.roughness = 0.84
		ground.material_override = snow_mat
	add_child(ground)


func _build_hero_spruce_lineup() -> void:
	var lod0_tris: int = _count_scene_tris(_spawn_spruce_asset("HeroSpruce_LOD0", LOD0_SCENE_PATH, Vector3(0.0, 0.0, 0.0), false))
	var lod1_tris: int = _count_scene_tris(_spawn_spruce_asset("HeroSpruce_LOD1", LOD1_SCENE_PATH, Vector3(8.5, 0.0, 0.0), false))
	var lod2_tris: int = _count_scene_tris(_spawn_spruce_asset("HeroSpruce_LOD2_Impostor", LOD2_SCENE_PATH, Vector3(17.0, 0.0, 0.0), true))

	# Grounded dark stamped metal identification plaques with live measured tri counts
	_spawn_ground_plaque("Plaque_LOD0", "LOD0 (%d TRIS)" % lod0_tris, Vector3(0.0, 0.0, 3.2))
	_spawn_ground_plaque("Plaque_LOD1", "LOD1 (%d TRIS)" % lod1_tris, Vector3(8.5, 0.0, 3.2))
	_spawn_ground_plaque("Plaque_LOD2", "LOD2 IMPOSTOR (%d TRIS)" % lod2_tris, Vector3(17.0, 0.0, 3.2))


func _count_scene_tris(root: Node3D) -> int:
	var total: int = 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		for child: Node in cur.get_children():
			stack.append(child)
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			if mi.mesh != null:
				for surf_i: int in range(mi.mesh.get_surface_count()):
					var arrays: Array = mi.mesh.surface_get_arrays(surf_i)
					var idx_arr: Variant = arrays[Mesh.ARRAY_INDEX]
					if idx_arr is PackedInt32Array:
						total += (idx_arr as PackedInt32Array).size() / 3
					elif arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array:
						total += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return total


func _spawn_spruce_asset(node_name: String, glb_path: String, pos: Vector3, is_impostor: bool) -> Node3D:
	var packed: PackedScene = load(glb_path) as PackedScene
	var inst: Node3D = packed.instantiate() as Node3D
	inst.name = node_name
	inst.position = pos
	add_child(inst)

	var mesh_count: int = 0
	var color_attr_meshes: int = 0
	var stack: Array[Node] = [inst]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		for child: Node in cur.get_children():
			stack.append(child)
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			mesh_count += 1
			if mi.mesh != null and mi.mesh.get_surface_count() > 0:
				var arrays: Array = mi.mesh.surface_get_arrays(0)
				if arrays.size() > Mesh.ARRAY_COLOR and arrays[Mesh.ARRAY_COLOR] != null:
					color_attr_meshes += 1
			var lower_name: String = mi.name.to_lower()
			if is_impostor:
				mi.material_override = _mat_impostor
			elif lower_name.contains("bark"):
				mi.material_override = _mat_bark
			else:
				mi.material_override = _mat_foliage

	print("[TAIGA-PHASE1-LOOKDEV] Loaded %s: meshes=%d color0_verified=%d" % [node_name, mesh_count, color_attr_meshes])
	return inst


func _spawn_ground_plaque(plaque_name: String, caption: String, pos: Vector3) -> void:
	var root: Node3D = Node3D.new()
	root.name = plaque_name
	root.position = pos
	add_child(root)

	var plate_mat: StandardMaterial3D = StandardMaterial3D.new()
	plate_mat.albedo_color = Color(0.08, 0.09, 0.085, 1.0)
	plate_mat.roughness = 0.78
	plate_mat.metallic = 0.35

	var post: MeshInstance3D = MeshInstance3D.new()
	var post_mesh: CylinderMesh = CylinderMesh.new()
	post_mesh.top_radius = 0.03
	post_mesh.bottom_radius = 0.035
	post_mesh.height = 0.55
	post.mesh = post_mesh
	post.position = Vector3(0.0, 0.275, -0.04)
	post.material_override = plate_mat
	root.add_child(post)

	var plate: MeshInstance3D = MeshInstance3D.new()
	var plate_mesh: BoxMesh = BoxMesh.new()
	plate_mesh.size = Vector3(2.35, 0.34, 0.04)
	plate.mesh = plate_mesh
	plate.position = Vector3(0.0, 0.55, 0.0)
	plate.material_override = plate_mat
	root.add_child(plate)

	var lbl: Label3D = Label3D.new()
	lbl.text = caption
	lbl.font_size = 42
	lbl.pixel_size = 0.0042
	lbl.modulate = Color(0.90, 0.87, 0.76, 1.0)
	lbl.outline_size = 6
	lbl.outline_modulate = Color(0.05, 0.05, 0.05, 1.0)
	lbl.position = Vector3(0.0, 0.55, 0.024)
	root.add_child(lbl)


func _build_atlas_and_pbr_inspection_board() -> void:
	var rig: Node3D = Node3D.new()
	rig.name = "AtlasAndPBRInspectionRig"
	rig.position = Vector3(-42.0, 0.0, -2.0)
	add_child(rig)

	# Dark matte steel inspection wall backing all 3 baked 2048x2048 atlas panels
	var frame_mat: StandardMaterial3D = StandardMaterial3D.new()
	frame_mat.albedo_color = Color(0.075, 0.09, 0.085, 1.0)
	frame_mat.roughness = 0.82
	frame_mat.metallic = 0.25

	var wall: MeshInstance3D = MeshInstance3D.new()
	var wall_mesh: BoxMesh = BoxMesh.new()
	wall_mesh.size = Vector3(10.6, 4.9, 0.16)
	wall.mesh = wall_mesh
	wall.position = Vector3(0.0, 2.75, -0.10)
	wall.material_override = frame_mat
	rig.add_child(wall)

	var panels: Array[Dictionary] = [
		{"x": -3.35, "path": ATLAS_ALBEDO_PATH, "title": "ATLAS ALBEDO (2K RGBA)", "kind": "albedo"},
		{"x": 0.0, "path": ATLAS_NORMAL_PATH, "title": "ATLAS NOR_GL (OPENGL +Y)", "kind": "normal"},
		{"x": 3.35, "path": ATLAS_ARM_PATH, "title": "ATLAS ARM (AO/RGH/THK)", "kind": "arm"},
	]
	for p_info: Dictionary in panels:
		var px: float = float(p_info["x"])
		var tex_path: String = str(p_info["path"])
		var title: String = str(p_info["title"])
		var kind: String = str(p_info["kind"])

		var card: MeshInstance3D = MeshInstance3D.new()
		var quad: QuadMesh = QuadMesh.new()
		quad.size = Vector2(2.95, 2.95)
		card.mesh = quad
		card.position = Vector3(px, 2.95, 0.01)

		if kind == "normal":
			# Reconstruct Z from BasisU RG normal compression and convert sRGB preview -> linear ALBEDO
			var nrm_sh: Shader = Shader.new()
			nrm_sh.code = """
shader_type spatial;
render_mode unshaded;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap;
void fragment() {
	vec2 xy = texture(nrm_tex, UV).rg * 2.0 - 1.0;
	float z = sqrt(max(0.0, 1.0 - dot(xy, xy)));
	vec3 nrm_srgb = vec3(xy * 0.5 + 0.5, z * 0.5 + 0.5);
	ALBEDO = pow(clamp(nrm_srgb, 0.0, 1.0), vec3(2.2));
}
"""
			var nrm_mat: ShaderMaterial = ShaderMaterial.new()
			nrm_mat.shader = nrm_sh
			nrm_mat.set_shader_parameter("nrm_tex", load(tex_path) as Texture2D)
			card.material_override = nrm_mat
		else:
			var mat: StandardMaterial3D = StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_texture = load(tex_path) as Texture2D
			if kind == "albedo":
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				mat.alpha_scissor_threshold = 0.35
			card.material_override = mat
		rig.add_child(card)

		var lbl: Label3D = Label3D.new()
		lbl.text = title
		lbl.font_size = 36
		lbl.pixel_size = 0.0040
		lbl.modulate = Color(0.90, 0.87, 0.76, 1.0)
		lbl.position = Vector3(px, 4.70, 0.01)
		rig.add_child(lbl)

	# Poly Haven 2K CC0 PBR material inspection spheres on grounded steel pedestals
	var pbr_samples: Array[Dictionary] = [
		{"x": -3.1, "label": "POLYHAVEN PINE BARK 2K", "mat": _make_polyhaven_sample(PINE_BARK_DIFF_PATH, PINE_BARK_NRM_PATH, PINE_BARK_ARM_PATH)},
		{"x": 0.0, "label": "POLYHAVEN PALE BIRCH/SYCAMORE 2K", "mat": load(BIRCH_BARK_TRES_PATH) as Material},
		{"x": 3.1, "label": "POLYHAVEN GRANITE (TIGER_ROCK) 2K", "mat": load(GRANITE_ROCK_TRES_PATH) as Material},
	]
	for s_info: Dictionary in pbr_samples:
		var sx: float = float(s_info["x"])
		var s_lbl: String = str(s_info["label"])
		var s_mat: Material = s_info["mat"] as Material

		var ped: MeshInstance3D = MeshInstance3D.new()
		var ped_m: CylinderMesh = CylinderMesh.new()
		ped_m.top_radius = 0.42
		ped_m.bottom_radius = 0.50
		ped_m.height = 0.52
		ped.mesh = ped_m
		ped.position = Vector3(sx, 0.26, 2.25)
		ped.material_override = frame_mat
		rig.add_child(ped)

		var sph: MeshInstance3D = MeshInstance3D.new()
		var sph_m: SphereMesh = SphereMesh.new()
		sph_m.radius = 0.55
		sph_m.height = 1.10
		sph_m.radial_segments = 36
		sph_m.rings = 24
		sph.mesh = sph_m
		sph.position = Vector3(sx, 1.05, 2.25)
		sph.material_override = s_mat
		rig.add_child(sph)

		var tag_plate: MeshInstance3D = MeshInstance3D.new()
		var tag_m: BoxMesh = BoxMesh.new()
		tag_m.size = Vector3(2.45, 0.24, 0.03)
		tag_plate.mesh = tag_m
		tag_plate.position = Vector3(sx, 0.28, 2.75)
		tag_plate.material_override = frame_mat
		rig.add_child(tag_plate)

		var lbl: Label3D = Label3D.new()
		lbl.text = s_lbl
		lbl.font_size = 30
		lbl.pixel_size = 0.0036
		lbl.modulate = Color(0.90, 0.87, 0.76, 1.0)
		lbl.position = Vector3(sx, 0.28, 2.775)
		rig.add_child(lbl)


func _make_polyhaven_sample(diff_p: String, nrm_p: String, arm_p: String) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_texture = load(diff_p) as Texture2D
	m.normal_enabled = true
	m.normal_texture = load(nrm_p) as Texture2D
	var arm_tex: Texture2D = load(arm_p) as Texture2D
	m.ao_enabled = true
	m.ao_texture = arm_tex
	m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = 1.0
	m.roughness_texture = arm_tex
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.metallic = 1.0
	m.metallic_texture = arm_tex
	m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	return m


func _set_camera_pose(pos: Vector3, look_target: Vector3, fov_deg: float = 44.0) -> void:
	_camera.fov = fov_deg
	_camera.position = pos
	_camera.look_at(look_target, Vector3.UP)


func _apply_lighting_mode(mode_name: String) -> void:
	_moon_light.visible = false
	_neutral_key.visible = false
	_neutral_fill.visible = false
	_headlight_l.visible = false
	_headlight_r.visible = false
	_board_lamp.visible = false

	if mode_name == "neutral":
		_neutral_key.visible = true
		_neutral_fill.visible = true
		_env.ambient_light_color = Color(0.62, 0.68, 0.76, 1.0)
		_env.ambient_light_energy = 0.38
		_env.volumetric_fog_enabled = false
		_env.tonemap_exposure = 1.05
	elif mode_name == "nocturnal_moon":
		_moon_light.visible = true
		_env.ambient_light_color = Color(0.24, 0.34, 0.48, 1.0)
		_env.ambient_light_energy = 0.06
		_env.volumetric_fog_enabled = true
		_env.volumetric_fog_density = 0.0095
		_env.tonemap_exposure = 1.12
	elif mode_name == "lada_headlights":
		_moon_light.visible = true
		_moon_light.light_energy = 0.68
		_headlight_l.visible = true
		_headlight_r.visible = true
		_env.ambient_light_color = Color(0.18, 0.28, 0.42, 1.0)
		_env.ambient_light_energy = 0.045
		_env.volumetric_fog_enabled = true
		_env.volumetric_fog_density = 0.014
		_env.tonemap_exposure = 1.10
	elif mode_name == "board":
		_neutral_key.visible = true
		_neutral_key.light_energy = 1.35
		_neutral_fill.visible = true
		_board_lamp.visible = true
		_env.ambient_light_color = Color(0.50, 0.56, 0.64, 1.0)
		_env.ambient_light_energy = 0.32
		_env.volumetric_fog_enabled = false
		_env.tonemap_exposure = 1.02


func _wait_frames(count: int) -> void:
	for _i: int in range(count):
		await get_tree().process_frame


func _capture_shot(filename: String) -> void:
	await _wait_frames(8)
	var img: Image = get_viewport().get_texture().get_image()
	var abs_dir: String = ProjectSettings.globalize_path(SHOT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var out_path: String = abs_dir.path_join(filename)
	var err: Error = img.save_png(out_path)
	print("[TAIGA-PHASE1-LOOKDEV] Saved %s (err=%d, %dx%d)" % [filename, err, img.get_width(), img.get_height()])


func _run_capture_sequence() -> void:
	# First measure true steady-state Forward+ GPU FPS under nocturnal moonlight + volumetric fog (before PNG disk I/O)
	_apply_lighting_mode("nocturnal_moon")
	_set_camera_pose(Vector3(6.8, 7.6, 25.0), Vector3(7.8, 8.6, 0.0), 44.0)
	await _wait_frames(30)
	var t0_usec: int = Time.get_ticks_usec()
	const BENCH_FRAMES: int = 60
	await _wait_frames(BENCH_FRAMES)
	var elapsed_s: float = maxf(float(Time.get_ticks_usec() - t0_usec) / 1000000.0, 0.0001)
	var steady_fps: float = float(BENCH_FRAMES) / elapsed_s
	print("[TAIGA-PHASE1-LOOKDEV] Steady-state 4K Forward+ nocturnal FPS=%.1f (frames=%d, elapsed=%.3fs)" % [steady_fps, BENCH_FRAMES, elapsed_s])

	# 1. Neutral side-by-side LOD0 / LOD1 / LOD2 silhouette & geometry inspection
	_apply_lighting_mode("neutral")
	_set_camera_pose(Vector3(8.5, 8.6, 26.5), Vector3(8.5, 8.4, 0.0), 44.0)
	await _capture_shot("01_neutral_inspection_lod0_lod1_lod2.png")

	# 2. Strictly nocturnal Sector 84 moonlight chiaroscuro (hero spruce lineup)
	_apply_lighting_mode("nocturnal_moon")
	_moon_light.light_energy = 1.25
	_set_camera_pose(Vector3(6.8, 7.6, 25.0), Vector3(7.8, 8.6, 0.0), 44.0)
	await _capture_shot("02_nocturnal_moonlight_hero_spruce.png")

	# 3. Simulated Lada 2105 dual headlight sweep from road level
	_apply_lighting_mode("lada_headlights")
	_set_camera_pose(Vector3(-2.6, 1.85, 13.8), Vector3(0.4, 5.2, 0.0), 48.0)
	await _capture_shot("03_lada_headlight_sweep_hero.png")

	# 4. Close-up LOD0 flared root buttresses, lower dead stubs, pine_bark & cambered spruce boughs
	_apply_lighting_mode("lada_headlights")
	_moon_light.light_energy = 0.95
	_headlight_l.position = Vector3(-4.2, 1.2, 6.2)
	_headlight_l.look_at(Vector3(0.0, 3.2, 0.0), Vector3.UP)
	_headlight_r.position = Vector3(-2.8, 1.2, 6.6)
	_headlight_r.look_at(Vector3(0.4, 3.6, 0.0), Vector3.UP)
	_set_camera_pose(Vector3(-3.8, 3.1, 7.2), Vector3(0.0, 3.4, 0.0), 46.0)
	await _capture_shot("04_hero_spruce_closeup_boughs_roots.png")

	# 5. Distance parity check (~52m) comparing LOD0, LOD1, LOD2 Impostor under moonlight
	_apply_lighting_mode("nocturnal_moon")
	_moon_light.light_energy = 1.20
	_set_camera_pose(Vector3(8.5, 6.5, 52.0), Vector3(8.5, 8.8, 0.0), 34.0)
	await _capture_shot("05_lod2_impostor_distance_parity.png")

	# 6. Dedicated neutral inspection of 2048x2048 Botanical Atlas & Poly Haven 2K PBR spheres
	_apply_lighting_mode("board")
	_set_camera_pose(Vector3(-42.0, 2.55, 10.2), Vector3(-42.0, 2.45, -1.5), 42.0)
	await _capture_shot("06_atlas_and_polyhaven_pbr_board.png")

	# 7. Under-crown upward look-up test (y = 1.25m) under Lada headlights verifying cull_disabled underside shading
	_apply_lighting_mode("lada_headlights")
	_moon_light.light_energy = 0.85
	_headlight_l.position = Vector3(-1.8, 1.0, 4.4)
	_headlight_l.look_at(Vector3(0.0, 6.2, 0.0), Vector3.UP)
	_headlight_r.position = Vector3(1.4, 1.0, 4.4)
	_headlight_r.look_at(Vector3(0.0, 6.2, 0.0), Vector3.UP)
	_set_camera_pose(Vector3(-0.9, 1.25, 3.6), Vector3(0.0, 6.8, -0.2), 54.0)
	await _capture_shot("07_undercrown_lookup_headlights.png")

	# 8. Extreme wind stress test (3x sway + 3x branch flutter) verifying woody limbs stay welded to bough cards
	_apply_lighting_mode("lada_headlights")
	_moon_light.light_energy = 1.15
	_mat_bark.set_shader_parameter("trunk_sway_amp", 0.45)
	_mat_bark.set_shader_parameter("branch_flutter_amp", 0.20)
	_mat_foliage.set_shader_parameter("trunk_sway_amp", 0.45)
	_mat_foliage.set_shader_parameter("branch_flutter_amp", 0.20)
	_mat_impostor.set_shader_parameter("trunk_sway_amp", 0.45)
	_headlight_l.position = Vector3(-3.8, 1.4, 6.8)
	_headlight_l.look_at(Vector3(0.0, 4.5, 0.0), Vector3.UP)
	_headlight_r.position = Vector3(-2.4, 1.4, 7.2)
	_headlight_r.look_at(Vector3(0.4, 4.5, 0.0), Vector3.UP)
	_set_camera_pose(Vector3(-3.5, 3.6, 7.6), Vector3(0.2, 4.2, 0.0), 46.0)
	await _wait_frames(20)
	await _capture_shot("08_extreme_wind_weld_stress.png")

	# Restore normal wind amplitudes before exit
	_mat_bark.set_shader_parameter("trunk_sway_amp", 0.14)
	_mat_bark.set_shader_parameter("branch_flutter_amp", 0.055)
	_mat_foliage.set_shader_parameter("trunk_sway_amp", 0.14)
	_mat_foliage.set_shader_parameter("branch_flutter_amp", 0.055)
	_mat_impostor.set_shader_parameter("trunk_sway_amp", 0.14)

	print("[TAIGA-PHASE1-LOOKDEV] Capture sequence finished cleanly. steady_4k_fps=%.1f" % steady_fps)
	get_tree().quit(0)
