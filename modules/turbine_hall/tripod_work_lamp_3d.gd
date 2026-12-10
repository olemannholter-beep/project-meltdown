@tool
class_name TripodWorkLamp3D
extends Node3D

## Portable Soviet Industrial Halogen Tripod Work Lamp (Переносной прожектор на треноге).
## Origin Y = 0.0 sits strictly at the bottom of the 3 rubber tripod foot pads.
## Designed to cast a low-angle grazing tungsten spotlight across the K-500 turbine deck.

const PATH_WEATHERED_METAL_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_TRIPOD_LAMP_GLB: String = "res://assets/models/shared/soviet_tripod_work_lamp.glb"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR_GL: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"

var _mat_yellow_enamel: Material
var _mat_dark_steel: Material
var _mat_cast_iron: Material
var _mat_chrome_steel: StandardMaterial3D
var _mat_brass: StandardMaterial3D
var _mat_rubber: StandardMaterial3D
var _mat_reflector: StandardMaterial3D
var _mat_halogen_tube: StandardMaterial3D
var _mat_ceramic: StandardMaterial3D

var _proxy_count: int = 0
var _bolt_count: int = 0
var _spot_light: SpotLight3D = null
var _spot_base_energy: float = 32.0
var _tube_base_emission: float = 1.18


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()
	_proxy_count = 0
	_bolt_count = 0
	_spot_light = null

	_init_materials()
	_build_tripod_and_lamp()
	_build_collision_proxy()


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_bolt_instance_count() -> int:
	return _bolt_count


func set_power_scale(scale: float) -> void:
	var s: float = clampf(scale, 0.0, 2.2)
	if is_instance_valid(_spot_light):
		_spot_light.light_energy = _spot_base_energy * s
	if _mat_halogen_tube != null:
		_mat_halogen_tube.emission_energy_multiplier = _tube_base_emission * minf(s, 1.4)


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
	mat.set_shader_parameter("kickplate_y_max", 1.65)
	mat.set_shader_parameter("soot_period_m", 4.0)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	return mat


func _init_materials() -> void:
	var weathered_shader: Shader = load(PATH_WEATHERED_METAL_SHADER) as Shader
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D
	var green_nor: Texture2D = load(PATH_GREEN_NOR_GL) as Texture2D
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR_GL) as Texture2D
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D

	_mat_yellow_enamel = _make_weathered_metal_mat(weathered_shader, 0, "#9e6e14", "#3c1e15", 1.6, 1.25, 0.56, 0.16, 0.84, green_diff, green_nor, green_arm)
	_mat_dark_steel = _make_weathered_metal_mat(weathered_shader, 3, "#23282d", "#4d2212", 1.5, 1.65, 0.52, 0.80, 0.82, rusty_diff, rusty_nor, rusty_arm)
	_mat_cast_iron = _make_weathered_metal_mat(weathered_shader, 3, "#2e3338", "#5a2815", 1.8, 1.85, 0.56, 0.76, 0.86, rusty_diff, rusty_nor, rusty_arm)

	_mat_chrome_steel = StandardMaterial3D.new()
	_mat_chrome_steel.albedo_color = Color("#9ea5aa")
	_mat_chrome_steel.metallic = 0.90
	_mat_chrome_steel.roughness = 0.24

	_mat_brass = StandardMaterial3D.new()
	_mat_brass.albedo_color = Color("#88662a")
	_mat_brass.metallic = 0.80
	_mat_brass.roughness = 0.48

	_mat_rubber = StandardMaterial3D.new()
	_mat_rubber.albedo_color = Color("#141414")
	_mat_rubber.metallic = 0.04
	_mat_rubber.roughness = 0.86

	_mat_reflector = StandardMaterial3D.new()
	_mat_reflector.albedo_color = Color("#d4dadf")
	_mat_reflector.metallic = 0.94
	_mat_reflector.roughness = 0.16

	_mat_halogen_tube = StandardMaterial3D.new()
	_mat_halogen_tube.albedo_color = Color("#ffe6b0")
	_mat_halogen_tube.roughness = 0.20
	_mat_halogen_tube.emission_enabled = true
	_mat_halogen_tube.emission = Color("#ffe6b0")
	_mat_halogen_tube.emission_energy_multiplier = 1.18

	_mat_ceramic = StandardMaterial3D.new()
	_mat_ceramic.albedo_color = Color("#d8d1be")
	_mat_ceramic.roughness = 0.45
	_mat_ceramic.metallic = 0.02


func _build_collision_proxy() -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "TripodWorkLampCollision"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)

	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = "TripodBodyProxy"
	var cyl: CylinderShape3D = CylinderShape3D.new()
	cyl.radius = 0.36
	cyl.height = 1.68
	cs.shape = cyl
	cs.position = Vector3(0.0, 0.84, 0.0)
	body.add_child(cs)
	_proxy_count = 1


func _build_tripod_and_lamp() -> void:
	var geo: Node3D = Node3D.new()
	geo.name = "TripodGeometry"
	add_child(geo)

	var aim_target: Vector3 = Vector3(-2.6, 0.95, -4.4)
	var head_origin: Vector3 = Vector3(0.0, 1.48, 0.0)
	var aim_vec: Vector3 = aim_target - head_origin
	var yoke_yaw_rad: float = atan2(-aim_vec.x, -aim_vec.z)
	var horiz_len: float = Vector2(aim_vec.x, aim_vec.z).length()
	var head_pitch_rad: float = atan2(aim_vec.y, maxf(horiz_len, 0.001))

	var tripod_scene: PackedScene = load(PATH_TRIPOD_LAMP_GLB) as PackedScene
	if tripod_scene != null:
		var inst: Node3D = tripod_scene.instantiate() as Node3D
		inst.name = "SovietTripodWorkLampGLB"
		geo.add_child(inst)
		_apply_cad_material_slots(inst, {
			"yellow_enamel": _mat_yellow_enamel,
			"dark_steel": _mat_dark_steel,
			"cast_iron": _mat_cast_iron,
			"chrome_steel": _mat_chrome_steel,
			"brass": _mat_brass,
			"rubber": _mat_rubber,
			"reflector": _mat_reflector,
			"halogen_tube": _mat_halogen_tube,
			"ceramic": _mat_ceramic,
		})
		var yoke_pivot: Node3D = inst.find_child("YokePivot", true, false) as Node3D
		if yoke_pivot != null:
			yoke_pivot.rotation = Vector3(0.0, yoke_yaw_rad, 0.0)
		var head_pivot: Node3D = inst.find_child("LampHeadPivot", true, false) as Node3D
		if head_pivot != null:
			head_pivot.rotation = Vector3(head_pitch_rad, 0.0, 0.0)
			_disable_shadows_recursive(head_pivot)
	_bolt_count = 16

	# 4. Coiled black rubber power cord running down the mast onto deck (Y = 0.018)
	var cord_mi: MeshInstance3D = MeshInstance3D.new()
	cord_mi.name = "CoiledPowerCord"
	cord_mi.mesh = _build_coiled_power_cord_mesh(yoke_yaw_rad)
	cord_mi.material_override = _mat_rubber
	geo.add_child(cord_mi)

	# 5. Low-angle grazing SpotLight3D aimed diagonally northwest
	var spot: SpotLight3D = SpotLight3D.new()
	spot.name = "TripodGrazingSpotLight"
	spot.look_at_from_position(head_origin, aim_target, Vector3.UP)
	spot.light_color = Color("#ffd27d")
	spot.light_energy = 32.0
	spot.spot_range = 13.5
	spot.spot_angle = 46.0
	spot.spot_attenuation = 1.35
	spot.light_specular = 2.0
	spot.light_volumetric_fog_energy = 2.8
	spot.shadow_enabled = true
	spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	spot.shadow_bias = 0.04
	spot.distance_fade_enabled = true
	spot.distance_fade_begin = 42.0
	spot.distance_fade_length = 10.0
	spot.distance_fade_shadow = 34.0
	add_child(spot)
	_spot_light = spot


func _apply_cad_material_slots(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				if smat != null and slot_map.has(smat.resource_name):
					mi.set_surface_override_material(si, slot_map[smat.resource_name] as Material)
	for ch: Node in node.get_children():
		_apply_cad_material_slots(ch, slot_map)


func _disable_shadows_recursive(node: Node) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_shadows_recursive(ch)


func _build_coiled_power_cord_mesh(yoke_yaw_rad: float) -> ArrayMesh:
	var pts: Array[Vector3] = []
	var rear_dir: Vector3 = Vector3(sin(yoke_yaw_rad), 0.0, cos(yoke_yaw_rad)).normalized()
	var start_pt: Vector3 = rear_dir * 0.115 + Vector3(0.0, 1.40, 0.0)
	pts.append(start_pt)
	pts.append(rear_dir * 0.085 + Vector3(0.0, 1.24, 0.0))

	# Gentle helical wrap down the telescoping mast to Y = 0.06
	var mast_steps: int = 18
	for si: int in range(mast_steps + 1):
		var t: float = float(si) / float(mast_steps)
		var y: float = lerpf(1.12, 0.055, t)
		var a: float = yoke_yaw_rad + PI * 0.5 + t * TAU * 1.35
		var r: float = lerpf(0.026, 0.036, t)
		pts.append(Vector3(cos(a) * r, y, sin(a) * r))

	# Transition smoothly onto deck coil at Y = 0.018
	var last_a: float = yoke_yaw_rad + PI * 0.5 + TAU * 1.35
	pts.append(Vector3(cos(last_a + 0.35) * 0.11, 0.024, sin(last_a + 0.35) * 0.11))

	var coil_steps: int = 24
	for ci: int in range(coil_steps + 1):
		var t: float = float(ci) / float(coil_steps)
		var a: float = last_a + 0.70 + t * TAU * 1.45
		var r: float = lerpf(0.165, 0.215, t)
		pts.append(Vector3(cos(a) * r, 0.018, sin(a) * r))

	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tube_r: float = 0.0105
	var sides: int = 8
	var rings: Array[Array] = []
	var n_pts: int = pts.size()

	for i: int in range(n_pts):
		var tangent: Vector3
		if i == 0:
			tangent = (pts[1] - pts[0]).normalized()
		elif i == n_pts - 1:
			tangent = (pts[n_pts - 1] - pts[n_pts - 2]).normalized()
		else:
			tangent = (pts[i + 1] - pts[i - 1]).normalized()
		var up_ref: Vector3 = Vector3.UP if absf(tangent.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
		var binormal: Vector3 = tangent.cross(up_ref).normalized()
		var normal: Vector3 = binormal.cross(tangent).normalized()
		var ring: Array[Vector3] = []
		for s: int in range(sides):
			var ang: float = TAU * float(s) / float(sides)
			ring.append(pts[i] + (normal * cos(ang) + binormal * sin(ang)) * tube_r)
		rings.append(ring)

	for i: int in range(n_pts - 1):
		var r_a: Array = rings[i]
		var r_b: Array = rings[i + 1]
		var seg_mid: Vector3 = (pts[i] + pts[i + 1]) * 0.5
		for s: int in range(sides):
			var ns: int = (s + 1) % sides
			var v0: Vector3 = r_a[s] as Vector3
			var v1: Vector3 = r_a[ns] as Vector3
			var v2: Vector3 = r_b[ns] as Vector3
			var v3: Vector3 = r_b[s] as Vector3
			var ref_n: Vector3 = (((v0 + v1 + v2 + v3) * 0.25) - seg_mid).normalized()
			_st_add_oriented_tri(st, v0, v2, v1, ref_n)
			_st_add_oriented_tri(st, v0, v3, v2, ref_n)

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _st_add_oriented_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ref_normal: Vector3) -> void:
	var n: Vector3 = (c - a).cross(b - a)
	if n.dot(ref_normal) >= 0.0:
		st.set_uv(Vector2.ZERO)
		st.add_vertex(a)
		st.set_uv(Vector2.ONE)
		st.add_vertex(b)
		st.set_uv(Vector2(1.0, 0.0))
		st.add_vertex(c)
	else:
		st.set_uv(Vector2.ZERO)
		st.add_vertex(a)
		st.set_uv(Vector2(1.0, 0.0))
		st.add_vertex(c)
		st.set_uv(Vector2.ONE)
		st.add_vertex(b)
