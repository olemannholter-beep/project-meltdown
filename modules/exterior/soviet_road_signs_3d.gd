class_name SovietRoadSigns3D
extends Node3D

## 1984 Soviet GOST (ГОСТ 10807-78) Taiga Roadside Speed Limit & Directional Highway Signs.
## Instantiates 10 circular speed limit signs (20/40/50/60 km/h) and 16 twin-post illuminated
## directional signs guiding drivers clearly to the Power Plant (АЭС №4 / NPP-4), Gas Station (АЗС №84),
## Warehouse (СКЛАД ОМТС №4), and Collapsed Tunnel №4 along ForestApproachRoad3D.
##
## Standards:
##   - 100% static GDScript typing, BasisU =2 CAD GLBs w/ FLOAT_COLOR COLOR_0 wear
##   - 2K Poly Haven CC0 PBR + opt-in vertex_wear_strength=0.85 shaders
##   - Flush Label3D text seated 0.004m proud of physical recessed sign plates
##   - Analytical Jolt CylinderShape3D proxies (trimesh=0) + zero-leak _exit_tree().

const PATH_SPEED_SIGN_GLB: String = "res://assets/models/exterior/soviet_speed_limit_sign_cad.glb"
const PATH_HIGHWAY_SIGN_GLB: String = "res://assets/models/exterior/soviet_highway_direction_sign_cad.glb"
const PATH_ENAMEL_SHADER: String = "res://shared/shaders/soviet_machinery_enamel.gdshader"
const PATH_METAL_SHADER: String = "res://shared/shaders/weathered_industrial_metal.gdshader"

const PATH_CONC_DIFF: String = "res://assets/materials/polyhaven/concrete_wall_008/concrete_wall_008_diff_2k.png"
const PATH_CONC_NOR: String = "res://assets/materials/polyhaven/concrete_wall_008/concrete_wall_008_nor_gl_2k.png"
const PATH_CONC_ARM: String = "res://assets/materials/polyhaven/concrete_wall_008/concrete_wall_008_arm_2k.png"

const PATH_RUST3_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_diff_2k.png"
const PATH_RUST3_NOR: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_nor_gl_2k.png"
const PATH_RUST3_ARM: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_arm_2k.png"

const PATH_GREEN_RUST_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_RUST_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_RUST_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUST_SHEET_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"

const PATH_METAL2_DIFF: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_diff_2k.png"
const PATH_METAL2_NOR: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_METAL2_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"

const PATH_MARBLE_DIFF: String = "res://assets/materials/polyhaven/marble_01/marble_01_diff_2k.png"
const PATH_SNOW2_DIFF: String = "res://assets/materials/polyhaven/snow_02/snow_02_diff_2k.png"
const PATH_SNOW2_NOR: String = "res://assets/materials/polyhaven/snow_02/snow_02_nor_gl_2k.png"
const PATH_SNOW2_ARM: String = "res://assets/materials/polyhaven/snow_02/snow_02_arm_2k.png"

var _shared_mats: Dictionary = {}
var _static_body: StaticBody3D = null
var _proxy_count: int = 0
var _facility_lights: Array[Dictionary] = []
var _sign_positions_xz: Array[Vector2] = []
var _qa_targets: Array[Dictionary] = []
var _owned_mats: Array[Material] = []
var _owned_shader_mats: Array[ShaderMaterial] = []
var _owned_textures: Array[Texture2D] = []
var _sign_font: SystemFont = null
var _sign_font_bold: SystemFont = null


func setup_and_build(road: Node3D, shared_mats: Dictionary = {}) -> void:
	_shared_mats = shared_mats.duplicate()
	_rebuild_signs(road)


func _exit_tree() -> void:
	_cleanup_resources()


func _cleanup_resources() -> void:
	_facility_lights.clear()
	_sign_positions_xz.clear()
	_qa_targets.clear()
	_shared_mats.clear()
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
	_static_body = null
	_sign_font = null
	_sign_font_bold = null


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_sign_positions_xz() -> Array[Vector2]:
	return _sign_positions_xz


func get_qa_shot_targets() -> Array[Dictionary]:
	return _qa_targets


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
	rough_val: float,
	metal_val: float
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.albedo_texture = _load_tex(diff_path)
	mat.normal_enabled = true
	mat.normal_texture = _load_tex(nor_path)
	mat.normal_scale = 0.85
	var arm_tex: Texture2D = _load_tex(arm_path)
	if arm_tex != null:
		mat.ao_enabled = true
		mat.ao_texture = arm_tex
		mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.ao_light_affect = 0.65
		mat.roughness_texture = arm_tex
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		mat.metallic_texture = arm_tex
		mat.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	mat.roughness = rough_val
	mat.metallic = metal_val
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = false
	mat.uv1_scale = uv_scale
	mat.uv1_triplanar_sharpness = 8.0
	_owned_mats.append(mat)
	return mat


func _make_metal_shader_mat(base_col: Color, sec_col: Color, base_rough: float, base_metal: float, vcol_wear: float) -> ShaderMaterial:
	var sh: Shader = load(PATH_METAL_SHADER) as Shader
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("wear_mode", 3)
	sm.set_shader_parameter("base_color", base_col)
	sm.set_shader_parameter("secondary_color", sec_col)
	sm.set_shader_parameter("uv_scale", 1.55)
	sm.set_shader_parameter("base_roughness", base_rough)
	sm.set_shader_parameter("base_metallic", base_metal)
	sm.set_shader_parameter("wear_amount", 0.78)
	sm.set_shader_parameter("vertex_wear_strength", vcol_wear)
	sm.set_shader_parameter("albedo_tex", _load_tex(PATH_RUST3_DIFF))
	sm.set_shader_parameter("normal_tex", _load_tex(PATH_RUST3_NOR))
	sm.set_shader_parameter("arm_tex", _load_tex(PATH_RUST3_ARM))
	_owned_shader_mats.append(sm)
	return sm


func _make_enamel_shader_mat(enamel_col: Color, vcol_wear: float) -> ShaderMaterial:
	var sh: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("enamel_color", enamel_col)
	sm.set_shader_parameter("base_roughness", 0.30)
	sm.set_shader_parameter("base_metallic", 0.14)
	sm.set_shader_parameter("diffuse_variation", 0.25)
	sm.set_shader_parameter("chip_amount", 0.24)
	sm.set_shader_parameter("rust_patch_amount", 0.06)
	sm.set_shader_parameter("soot_strength", 0.05)
	sm.set_shader_parameter("oil_strength", 0.04)
	sm.set_shader_parameter("uv_scale", 1.75)
	sm.set_shader_parameter("vertex_wear_strength", vcol_wear)
	sm.set_shader_parameter("albedo_tex", _load_tex(PATH_MARBLE_DIFF))
	sm.set_shader_parameter("normal_tex", _load_tex(PATH_GREEN_RUST_NOR))
	sm.set_shader_parameter("arm_tex", _load_tex(PATH_GREEN_RUST_ARM))
	sm.set_shader_parameter("rust_albedo_tex", _load_tex(PATH_RUST_SHEET_DIFF))
	_owned_shader_mats.append(sm)
	return sm


func _build_material_map() -> Dictionary:
	var m_conc: Material = _make_pbr_std(PATH_CONC_DIFF, PATH_CONC_NOR, PATH_CONC_ARM, Color("#858785"), Vector3(1.1, 1.1, 1.1), 0.92, 0.02)
	var m_steel: Material = _make_metal_shader_mat(Color("#5c6360"), Color("#68251a"), 0.52, 0.72, 0.85)
	var m_iron: Material = _make_metal_shader_mat(Color("#2a2d2e"), Color("#5c2818"), 0.44, 0.86, 0.85)
	var m_red: Material = _make_enamel_shader_mat(Color("#bf241e"), 0.85)
	var m_blue_sh: ShaderMaterial = _make_enamel_shader_mat(Color("#083068"), 0.45)
	m_blue_sh.set_shader_parameter("base_roughness", 0.72)
	m_blue_sh.set_shader_parameter("base_metallic", 0.02)
	m_blue_sh.set_shader_parameter("diffuse_variation", 0.06)
	m_blue_sh.set_shader_parameter("chip_amount", 0.04)
	m_blue_sh.set_shader_parameter("rust_patch_amount", 0.0)
	m_blue_sh.set_shader_parameter("soot_strength", 0.02)
	m_blue_sh.set_shader_parameter("oil_strength", 0.0)
	var m_blue: Material = m_blue_sh
	var m_face: StandardMaterial3D = _make_pbr_std(PATH_MARBLE_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM, Color("#ede5cc"), Vector3(1.4, 1.4, 1.4), 0.36, 0.04)
	m_face.normal_scale = 0.35
	m_face.emission_enabled = true
	m_face.emission = Color("#d8e0ec")
	m_face.emission_energy_multiplier = 0.14
	var m_trim: Material = _make_pbr_std(PATH_MARBLE_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM, Color("#e2dac0"), Vector3(1.4, 1.4, 1.4), 0.38, 0.08)
	var m_snow: Material = _make_pbr_std(PATH_SNOW2_DIFF, PATH_SNOW2_NOR, PATH_SNOW2_ARM, Color("#c9d4e2"), Vector3(0.9, 0.9, 0.9), 0.88, 0.0)

	var m_bulb: StandardMaterial3D = StandardMaterial3D.new()
	m_bulb.albedo_color = Color("#e8f2ff")
	m_bulb.roughness = 0.18
	m_bulb.emission_enabled = true
	m_bulb.emission = Color("#cfe4ff")
	m_bulb.emission_energy_multiplier = 2.0
	_owned_mats.append(m_bulb)

	return {
		"mat_sign_concrete": m_conc,
		"mat_sign_post_steel": m_steel,
		"mat_sign_iron": m_iron,
		"mat_sign_red_border": m_red,
		"mat_sign_blue_enamel": m_blue,
		"mat_sign_face": m_face,
		"mat_sign_trim": m_trim,
		"mat_sign_snow": m_snow,
		"mat_sign_lamp_bulb": m_bulb,
	}


func _apply_mats(root_node: Node, mat_map: Dictionary) -> void:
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
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 260.0
			mi.visibility_range_end_margin = 35.0
			mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF


func _is_near_any_pole(pos_xz: Vector2, poles: Array[Vector2], min_dist: float) -> bool:
	for p: Vector2 in poles:
		if pos_xz.distance_to(p) < min_dist:
			return true
	return false


func _compute_shoulder_transform(
	road: Node3D,
	road_id: String,
	dist_m: float,
	travel_dir_sign: float,
	lat_offset: float,
	poles: Array[Vector2]
) -> Dictionary:
	var d_use: float = dist_m
	for shift: float in [0.0, -4.0, 4.0, -8.0, 8.0]:
		var samp_try: Dictionary = road.call("sample_road_frame", road_id, maxf(2.0, dist_m + shift)) as Dictionary
		if samp_try.is_empty():
			continue
		var fwd_t: Vector3 = (samp_try["fwd"] as Vector3) * travel_dir_sign
		fwd_t.y = 0.0
		fwd_t = fwd_t.normalized()
		var right_t: Vector3 = fwd_t.cross(Vector3.UP).normalized()
		var p_try: Vector3 = (samp_try["pos"] as Vector3) + right_t * lat_offset
		var xz_try: Vector2 = Vector2(p_try.x, p_try.z)
		if not _is_near_any_pole(xz_try, poles, 3.6):
			d_use = maxf(2.0, dist_m + shift)
			break

	var samp: Dictionary = road.call("sample_road_frame", road_id, d_use) as Dictionary
	var pos_c: Vector3 = samp["pos"] as Vector3
	var travel_dir: Vector3 = (samp["fwd"] as Vector3) * travel_dir_sign
	travel_dir.y = 0.0
	travel_dir = travel_dir.normalized()
	var right_shoulder: Vector3 = travel_dir.cross(Vector3.UP).normalized()

	var base_pos: Vector3 = pos_c + right_shoulder * lat_offset
	var ground_y: float = float(road.call("sample_terrain_y", base_pos.x, base_pos.z)) - 0.06
	base_pos.y = ground_y

	# Face directly toward oncoming traffic (-travel_dir), canted 10 deg toward centerline for driver readability
	var face_dir: Vector3 = (-travel_dir - right_shoulder * 0.18).normalized()
	var yaw_rad: float = atan2(face_dir.x, face_dir.z)
	return {
		"pos": base_pos,
		"yaw_rad": yaw_rad,
		"face_dir": face_dir,
	}


func _add_cyl_proxy(p_name: String, radius: float, height: float, pos: Vector3) -> void:
	if _static_body == null:
		return
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var cy: CylinderShape3D = CylinderShape3D.new()
	cy.radius = radius
	cy.height = height
	cs.shape = cy
	cs.position = pos
	_static_body.add_child(cs)
	_proxy_count += 1


func _rebuild_signs(road: Node3D) -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_cleanup_resources()
	_proxy_count = 0

	_static_body = StaticBody3D.new()
	_static_body.name = "SovietRoadSignsStaticBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	_sign_font = SystemFont.new()
	_sign_font.font_names = PackedStringArray(["Bahnschrift", "Arial", "DejaVu Sans"])
	_sign_font_bold = SystemFont.new()
	_sign_font_bold.font_names = PackedStringArray(["Bahnschrift", "Arial Black", "DejaVu Sans"])
	_sign_font_bold.font_weight = 800

	var ps_speed: PackedScene = load(PATH_SPEED_SIGN_GLB) as PackedScene if ResourceLoader.exists(PATH_SPEED_SIGN_GLB) else null
	var ps_hwy: PackedScene = load(PATH_HIGHWAY_SIGN_GLB) as PackedScene if ResourceLoader.exists(PATH_HIGHWAY_SIGN_GLB) else null
	if ps_speed == null or ps_hwy == null:
		push_warning("[SovietRoadSigns3D] Missing road sign GLBs")
		return

	var mat_map: Dictionary = _build_material_map()
	var poles: Array[Vector2] = road.call("get_pole_positions_xz") as Array[Vector2]

	# 1. Ten Bidirectional Paired Circular GOST Speed Limit Signs (20 signs total — visible from BOTH sides of the road!)
	# Each entry: [base_id, road_id, dist_m, limit_fwd (+1.0), limit_rev (-1.0)]
	var speed_pair_specs: Array[Array] = [
		["Speed_KPPGate", "main", 600.0, "20", "40"],
		["Speed_BeforeAZS", "main", 525.0, "40", "40"],
		["Speed_PastAZS", "main", 385.0, "50", "60"],
		["Speed_BeforeWH", "main", 325.0, "40", "40"],
		["Speed_MidApproach", "main", 210.0, "50", "50"],
		["Speed_WHSpur", "wh_spur", 42.0, "20", "20"],
		["Speed_WestExt_A", "west_ext", 65.0, "60", "60"],
		["Speed_WestExt_B", "west_ext", 380.0, "60", "60"],
		["Speed_WestMid", "west_ext", 220.0, "60", "60"],
		["Speed_TunnelApproach", "west_ext", 665.0, "40", "40"],
	]
	for pair_spec: Array in speed_pair_specs:
		var base_id: String = str(pair_spec[0])
		var rid: String = str(pair_spec[1])
		var dist_m: float = float(pair_spec[2])
		var lim_fwd: String = str(pair_spec[3])
		var lim_rev: String = str(pair_spec[4])
		var lat_s: float = 5.75 if (rid == "main" and dist_m > 544.0) else 4.95

		for dir_cfg: Array in [[1.0, lim_fwd, "EB"], [-1.0, lim_rev, "WB"]]:
			var tdir: float = float(dir_cfg[0])
			var limit_str: String = str(dir_cfg[1])
			var dir_tag: String = str(dir_cfg[2])
			var sid: String = "%s_%s_%s" % [base_id, dir_tag, limit_str]

			var xf_data: Dictionary = _compute_shoulder_transform(road, rid, dist_m, tdir, lat_s, poles)
			var base_pos: Vector3 = xf_data["pos"] as Vector3
			var yaw_rad: float = float(xf_data["yaw_rad"])
			var face_dir: Vector3 = xf_data["face_dir"] as Vector3

			var inst: Node3D = ps_speed.instantiate() as Node3D
			inst.name = sid
			inst.position = base_pos
			inst.rotation = Vector3(0.0, yaw_rad, 0.0)
			add_child(inst)
			_apply_mats(inst, mat_map)

			var lbl: Label3D = Label3D.new()
			lbl.name = sid + "_Numeral"
			lbl.text = limit_str
			lbl.font = _sign_font_bold
			lbl.font_size = 220
			lbl.pixel_size = 0.00195
			lbl.modulate = Color("#101010")
			lbl.outline_size = 6
			lbl.outline_modulate = Color("#101010")
			lbl.shaded = false
			lbl.visibility_range_end = 115.0
			lbl.position = Vector3(0.0, 2.28, 0.088)
			inst.add_child(lbl)

			_add_cyl_proxy(sid + "_Proxy", 0.12, 2.75, base_pos + Vector3(0.0, 1.35, 0.0))
			_sign_positions_xz.append(Vector2(base_pos.x, base_pos.z))
			_qa_targets.append({
				"id": sid,
				"pair_id": base_id,
				"kind": "speed",
				"pos": base_pos,
				"face_pos": base_pos + Vector3(0.0, 2.28, 0.0),
				"forward": face_dir,
				"travel_dir": tdir,
			})

	# 2. Sixteen Twin-Post Illuminated GOST Directional Highway Signs (3.20m x 1.56m High-Contrast 2-Row Layout)
	# Each entry: [id, road_id, dist_m, tdir, arrow1, label1, dist1, cyr1, is_priority_npp, arrow2, label2, dist2]
	var hwy_specs: Array[Array] = [
		["Dir_SpawnExit_EB", "west_ext", 766.0, -1.0, "↑", "POWER PLANT", "1.4 KM", "АЭС №4 • КПП-1", true, "↑", "KPP-1 CHECKPOINT", "1.4 KM"],
		["Dir_NorthLoopFork_EB", "west_ext", 638.0, -1.0, "↑", "POWER PLANT", "1.2 KM", "АЭС №4 ПРЯМО", true, "←", "NORTH OUTPOST", "550 M"],
		["Dir_SouthLoopFork_EB", "west_ext", 538.0, -1.0, "↑", "POWER PLANT", "1.1 KM", "АЭС №4 ПРЯМО", true, "→", "SOUTH LOOP", "650 M"],
		["Dir_WestMid_EB", "west_ext", 335.0, -1.0, "↑", "POWER PLANT", "920 M", "АЭС №4 • КПП-1", true, "↑", "GAS STATION", "750 M"],
		["Dir_WestExt_EB", "west_ext", 155.0, -1.0, "↑", "POWER PLANT", "760 M", "АЭС №4 • АЗС №84", true, "↑", "WAREHOUSE", "420 M"],
		["Dir_KPPExit_WB", "main", 595.0, -1.0, "←", "GAS STATION", "180 M", "АЗС №84 НАЛЕВО", false, "↑", "WAREHOUSE", "360 M"],
		["Dir_AZSTurnoff_WB", "main", 505.0, -1.0, "←", "GAS STATION", "60 M", "АЗС №84 НАЛЕВО", false, "↑", "WAREHOUSE", "240 M"],
		["Dir_BusStopPast_EB", "main", 374.0, 1.0, "↑", "POWER PLANT", "280 M", "АЭС №4 • КПП-1", true, "→", "GAS STATION", "90 M"],
		["Dir_AZSPast_EB", "main", 408.0, 1.0, "↑", "POWER PLANT", "240 M", "АЭС №4 • АЗС №84", true, "→", "GAS STATION", "50 M"],
		["Dir_KPPFinal_EB", "main", 502.0, 1.0, "↑", "POWER PLANT", "150 M", "АЭС №4 • КПП-1", true, "↑", "KPP-1 GATE", "150 M"],
		["Dir_WHTurnoff_WB", "main", 305.0, -1.0, "→", "WAREHOUSE", "150 M", "СКЛАД ОМТС №4", false, "↑", "TUNNEL №4", "1.1 KM"],
		["Dir_WHTurnoff_EB", "main", 260.0, 1.0, "↑", "POWER PLANT", "390 M", "АЭС №4 • КПП-1", true, "←", "WAREHOUSE", "150 M"],
		["Dir_WHSpurExit_NW", "wh_spur", 24.0, -1.0, "←", "POWER PLANT", "340 M", "АЭС №4 • АЗС №84", true, "→", "TUNNEL №4", "1.1 KM"],
		["Dir_NorthLoop_EB", "north_poi", 95.0, -1.0, "↑", "POWER PLANT", "520 M", "АЭС №4 К ШОССЕ", true, "→", "WAREHOUSE", "110 M"],
		["Dir_AZSExit_EB", "azs_spur", 26.0, -1.0, "→", "POWER PLANT", "160 M", "АЭС №4 НАПРАВО", true, "←", "WAREHOUSE", "380 M"],
		["Dir_SouthLoopRejoin_NB", "south_poi", 45.0, -1.0, "→", "POWER PLANT", "210 M", "АЭС №4 • АЗС №84", true, "↑", "GAS STATION", "40 M"],
	]
	for hw_spec: Array in hwy_specs:
		var hid: String = str(hw_spec[0])
		var hrid: String = str(hw_spec[1])
		var hdist: float = float(hw_spec[2])
		var htdir: float = float(hw_spec[3])
		var arrow1: String = str(hw_spec[4])
		var label1: String = str(hw_spec[5])
		var dist1: String = str(hw_spec[6])
		var cyr1: String = str(hw_spec[7])
		var is_prio: bool = bool(hw_spec[8])
		var arrow2: String = str(hw_spec[9])
		var label2: String = str(hw_spec[10])
		var dist2: String = str(hw_spec[11])

		var lat_h: float = 6.35 if (hrid == "main" and hdist > 544.0) else 5.55
		var xf_h: Dictionary = _compute_shoulder_transform(road, hrid, hdist, htdir, lat_h, poles)
		var hpos: Vector3 = xf_h["pos"] as Vector3
		var hyaw: float = float(xf_h["yaw_rad"])
		var hdir: Vector3 = xf_h["face_dir"] as Vector3

		var hinst: Node3D = ps_hwy.instantiate() as Node3D
		hinst.name = hid
		hinst.position = hpos
		hinst.rotation = Vector3(0.0, hyaw, 0.0)
		add_child(hinst)
		_apply_mats(hinst, mat_map)

		var row1_col: Color = Color("#ffe675") if is_prio else Color("#f8fbff")
		_add_hwy_label(hinst, hid + "_Arr1", arrow1, Vector3(-1.34, 2.84, 0.090), 140, 0.0023, row1_col, HORIZONTAL_ALIGNMENT_CENTER)
		_add_hwy_label(hinst, hid + "_Dst1", label1, Vector3(-1.12, 2.84, 0.090), 94, 0.00215, row1_col, HORIZONTAL_ALIGNMENT_LEFT)
		_add_hwy_label(hinst, hid + "_Km1", dist1, Vector3(1.42, 2.84, 0.090), 94, 0.00215, row1_col, HORIZONTAL_ALIGNMENT_RIGHT)
		_add_hwy_label(hinst, hid + "_Cyr1", cyr1, Vector3(-1.12, 2.53, 0.090), 54, 0.00195, Color("#d8e8ff"), HORIZONTAL_ALIGNMENT_LEFT)

		_add_hwy_label(hinst, hid + "_Arr2", arrow2, Vector3(-1.34, 2.04, 0.090), 120, 0.00215, Color("#f6f9ff"), HORIZONTAL_ALIGNMENT_CENTER)
		_add_hwy_label(hinst, hid + "_Dst2", label2, Vector3(-1.12, 2.04, 0.090), 86, 0.0021, Color("#f6f9ff"), HORIZONTAL_ALIGNMENT_LEFT)
		_add_hwy_label(hinst, hid + "_Km2", dist2, Vector3(1.42, 2.04, 0.090), 86, 0.0021, Color("#f6f9ff"), HORIZONTAL_ALIGNMENT_RIGHT)

		# Even cool-neutral overhead sign flood (true Soviet GOST blue readability, zero warm wash)
		var lamp_lt: OmniLight3D = OmniLight3D.new()
		lamp_lt.name = hid + "_LampLight"
		lamp_lt.position = Vector3(0.0, 3.24, 1.05)
		lamp_lt.light_color = Color("#eaf2ff")
		lamp_lt.light_energy = 3.2
		lamp_lt.omni_range = 7.2
		lamp_lt.omni_attenuation = 1.15
		lamp_lt.shadow_enabled = false
		lamp_lt.light_volumetric_fog_energy = 0.25
		lamp_lt.distance_fade_enabled = true
		lamp_lt.distance_fade_begin = 190.0
		lamp_lt.distance_fade_length = 45.0
		hinst.add_child(lamp_lt)
		_facility_lights.append({"light": lamp_lt, "base": 2.8})

		var b_rot: Basis = Basis(Vector3.UP, hyaw)
		for px_off: float in [-1.12, 1.12]:
			_add_cyl_proxy(
				"%s_PostProxy_%d" % [hid, 0 if px_off < 0.0 else 1],
				0.12, 3.30,
				hpos + b_rot * Vector3(px_off, 1.62, 0.0)
			)
		_sign_positions_xz.append(Vector2(hpos.x, hpos.z))
		_qa_targets.append({
			"id": hid,
			"kind": "highway",
			"pos": hpos,
			"face_pos": hpos + Vector3(0.0, 2.48, 0.0),
			"forward": hdir,
		})


func _add_hwy_label(
	parent: Node3D,
	l_name: String,
	txt: String,
	pos: Vector3,
	f_size: int,
	px_size: float,
	col: Color,
	h_align: HorizontalAlignment
) -> Label3D:
	var lbl: Label3D = Label3D.new()
	lbl.name = l_name
	lbl.text = txt
	lbl.font = _sign_font_bold
	lbl.font_size = f_size
	lbl.pixel_size = px_size
	lbl.horizontal_alignment = h_align
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.modulate = col
	lbl.outline_size = 10
	lbl.outline_modulate = Color("#031024")
	lbl.shaded = false
	lbl.visibility_range_end = 115.0
	lbl.position = pos
	parent.add_child(lbl)
	return lbl
