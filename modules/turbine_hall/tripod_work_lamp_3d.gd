@tool
class_name TripodWorkLamp3D
extends Node3D

## Portable Soviet Industrial Halogen Tripod Work Lamp (Переносной прожектор на треноге).
## Origin Y = 0.0 sits strictly at the bottom of the 3 rubber tripod foot pads.
## Designed to cast a low-angle grazing tungsten spotlight across the K-500 turbine deck.

const PATH_WEATHERED_METAL_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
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

	var bolt_xf: Array[Transform3D] = []

	# 1. Three splayed yellow tubular-steel tripod legs + rubber feet grounded flush at Y = 0.0
	var leg_angles_deg: Array[float] = [25.0, 145.0, 265.0]
	var r_foot: float = 0.31
	var r_hub: float = 0.056
	var y_hub: float = 0.645
	var y_spreader: float = 0.255

	for i: int in range(3):
		var ang: float = deg_to_rad(leg_angles_deg[i])
		var dir_xz: Vector3 = Vector3(cos(ang), 0.0, sin(ang))
		var foot_pos: Vector3 = dir_xz * r_foot

		# Rubber foot pad flush at Y = 0.0 (height = 0.022 -> center at Y = 0.011)
		_add_cyl(geo, "RubberFootPad_%d" % i, 0.032, 0.022, foot_pos + Vector3(0.0, 0.011, 0.0), _mat_rubber, 14)
		# Steel ankle ferrule + foot cap
		_add_cyl(geo, "FootFerrule_%d" % i, 0.021, 0.034, foot_pos + Vector3(0.0, 0.038, 0.0), _mat_cast_iron, 12)

		var p_leg_bot: Vector3 = foot_pos + Vector3(0.0, 0.042, 0.0)
		var p_leg_top: Vector3 = dir_xz * r_hub + Vector3(0.0, y_hub, 0.0)
		_add_strut_cyl(geo, "TripodLeg_%d" % i, p_leg_bot, p_leg_top, 0.0155, _mat_yellow_enamel, 12)

		# Cast-iron hub clevis ear & spreader clamp collar
		_add_box(geo, "HubClevisEar_%d" % i, Vector3(0.034, 0.048, 0.052), p_leg_top, _mat_cast_iron, Vector3(0.0, -rad_to_deg(ang) + 90.0, 0.0))
		var p_mid: Vector3 = p_leg_bot.lerp(p_leg_top, 0.44)
		_add_cyl(geo, "LegSpreaderCollar_%d" % i, 0.022, 0.036, p_mid, _mat_cast_iron, 12)
		var p_ring: Vector3 = dir_xz * 0.040 + Vector3(0.0, y_spreader, 0.0)
		_add_strut_cyl(geo, "LegSpreaderStrut_%d" % i, p_ring, p_mid, 0.0095, _mat_cast_iron, 8)

		# Pivot bolts on hub clevis & leg spreader collar
		var tang_xz: Vector3 = Vector3(-dir_xz.z, 0.0, dir_xz.x)
		var bolt_basis: Basis = _basis_from_y(tang_xz)
		bolt_xf.append(Transform3D(bolt_basis, p_leg_top))
		bolt_xf.append(Transform3D(bolt_basis, p_mid))
		bolt_xf.append(Transform3D(bolt_basis, p_ring))

	# 2. Central cast-iron tripod hub collar, lower spreader ring & telescoping steel mast
	_add_cyl(geo, "LowerSpreaderRing", 0.044, 0.048, Vector3(0.0, y_spreader, 0.0), _mat_cast_iron, 16)
	_add_cyl(geo, "CentralTripodHub", 0.052, 0.072, Vector3(0.0, y_hub, 0.0), _mat_cast_iron, 18)
	_add_cyl(geo, "HubTopChamfer", 0.036, 0.024, Vector3(0.0, y_hub + 0.048, 0.0), _mat_dark_steel, 16)

	# Lower yellow mast tube & upper telescoping chrome mast rod
	_add_cyl(geo, "LowerMastTube", 0.024, 0.82, Vector3(0.0, 0.57, 0.0), _mat_yellow_enamel, 16)
	_add_cyl(geo, "LowerMastCapPlug", 0.026, 0.018, Vector3(0.0, 0.16, 0.0), _mat_rubber, 14)
	_add_cyl(geo, "TelescopeLockCollar", 0.035, 0.068, Vector3(0.0, 0.99, 0.0), _mat_cast_iron, 16)
	_add_cyl(geo, "UpperMastRod", 0.016, 0.37, Vector3(0.0, 1.17, 0.0), _mat_chrome_steel, 14)

	# Brass locking T-thumbscrews on lower spreader, central hub, and upper telescope collar
	_add_brass_thumbscrew(geo, "SpreaderThumbscrew", Vector3(0.0, y_spreader, 0.046), Vector3.BACK)
	_add_brass_thumbscrew(geo, "HubThumbscrew", Vector3(0.048, y_hub, 0.015), Vector3(0.95, 0.0, 0.30).normalized())
	_add_brass_thumbscrew(geo, "TelescopeThumbscrew", Vector3(0.0, 0.99, 0.038), Vector3.BACK)

	# Cable clips on mast
	_add_cyl(geo, "MastCableClipLow", 0.029, 0.018, Vector3(0.0, 0.42, 0.0), _mat_dark_steel, 12)
	_add_cyl(geo, "MastCableClipHigh", 0.029, 0.018, Vector3(0.0, 0.84, 0.0), _mat_dark_steel, 12)

	# 3. Crossbar yoke bracket & caged industrial halogen floodlamp housing aimed diagonally northwest
	var aim_target: Vector3 = Vector3(-2.6, 0.95, -4.4)
	var head_origin: Vector3 = Vector3(0.0, 1.48, 0.0)
	var aim_vec: Vector3 = aim_target - head_origin
	var yoke_yaw_rad: float = atan2(-aim_vec.x, -aim_vec.z)
	var horiz_len: float = Vector2(aim_vec.x, aim_vec.z).length()
	var head_pitch_rad: float = atan2(aim_vec.y, maxf(horiz_len, 0.001))

	var yoke_pivot: Node3D = Node3D.new()
	yoke_pivot.name = "YokePivot"
	yoke_pivot.position = Vector3(0.0, 1.35, 0.0)
	yoke_pivot.rotation = Vector3(0.0, yoke_yaw_rad, 0.0)
	geo.add_child(yoke_pivot)

	_add_cyl(yoke_pivot, "MastTopCollar", 0.028, 0.036, Vector3(0.0, 0.01, 0.0), _mat_cast_iron, 14)
	_add_box(yoke_pivot, "YokeCrossbar", Vector3(0.35, 0.026, 0.044), Vector3(0.0, 0.038, 0.0), _mat_dark_steel)
	_add_box(yoke_pivot, "YokeArmL", Vector3(0.022, 0.125, 0.040), Vector3(-0.164, 0.095, 0.0), _mat_dark_steel)
	_add_box(yoke_pivot, "YokeArmR", Vector3(0.022, 0.125, 0.040), Vector3(0.164, 0.095, 0.0), _mat_dark_steel)
	_add_brass_thumbscrew(yoke_pivot, "YokeTiltKnobL", Vector3(-0.180, 0.130, 0.0), Vector3.LEFT)
	_add_brass_thumbscrew(yoke_pivot, "YokeTiltKnobR", Vector3(0.180, 0.130, 0.0), Vector3.RIGHT)

	var head_pivot: Node3D = Node3D.new()
	head_pivot.name = "LampHeadPivot"
	head_pivot.position = Vector3(0.0, 0.13, 0.0)
	head_pivot.rotation = Vector3(head_pitch_rad, 0.0, 0.0)
	yoke_pivot.add_child(head_pivot)

	# Build floodlamp housing with cast_shadow=OFF so the grazing SpotLight3D at head_origin never clips its own grill
	var lamp_body: MeshInstance3D = _add_box(head_pivot, "FloodlampRearBody", Vector3(0.28, 0.185, 0.105), Vector3(0.0, 0.0, 0.035), _mat_dark_steel)
	lamp_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 5 Rear cooling fins
	for fi: int in range(5):
		var fx: float = -0.10 + float(fi) * 0.05
		var fin: MeshInstance3D = _add_box(head_pivot, "CoolingFin_%d" % fi, Vector3(0.012, 0.16, 0.032), Vector3(fx, 0.0, 0.098), _mat_cast_iron)
		fin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Rear junction box + brass cable gland
	var jbox: MeshInstance3D = _add_box(head_pivot, "RearJunctionBox", Vector3(0.075, 0.068, 0.048), Vector3(0.0, -0.025, 0.106), _mat_cast_iron)
	jbox.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gland: MeshInstance3D = _add_cyl(head_pivot, "BrassCableGland", 0.014, 0.028, Vector3(0.0, -0.068, 0.110), _mat_brass, 10)
	gland.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Top carry handle with rubber grip sleeve
	var h_post_l: MeshInstance3D = _add_box(head_pivot, "HandleBracketL", Vector3(0.016, 0.060, 0.024), Vector3(-0.085, 0.118, 0.02), _mat_dark_steel)
	var h_post_r: MeshInstance3D = _add_box(head_pivot, "HandleBracketR", Vector3(0.016, 0.060, 0.024), Vector3(0.085, 0.118, 0.02), _mat_dark_steel)
	var h_grip: MeshInstance3D = _add_cyl(head_pivot, "HandleRubberGrip", 0.015, 0.185, Vector3(0.0, 0.145, 0.02), _mat_rubber, 12, Vector3(0.0, 0.0, 90.0))
	h_post_l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h_post_r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h_grip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Shroud bezel + reflective inner backplate + emissive halogen tube + ceramic sockets
	var shroud_top: MeshInstance3D = _add_box(head_pivot, "ShroudTop", Vector3(0.296, 0.022, 0.082), Vector3(0.0, 0.098, -0.052), _mat_yellow_enamel)
	var shroud_bot: MeshInstance3D = _add_box(head_pivot, "ShroudBot", Vector3(0.296, 0.022, 0.082), Vector3(0.0, -0.098, -0.052), _mat_yellow_enamel)
	var shroud_l: MeshInstance3D = _add_box(head_pivot, "ShroudL", Vector3(0.022, 0.184, 0.082), Vector3(-0.137, 0.0, -0.052), _mat_yellow_enamel)
	var shroud_r: MeshInstance3D = _add_box(head_pivot, "ShroudR", Vector3(0.022, 0.184, 0.082), Vector3(0.137, 0.0, -0.052), _mat_yellow_enamel)
	var ref_plate: MeshInstance3D = _add_box(head_pivot, "InnerReflector", Vector3(0.245, 0.155, 0.014), Vector3(0.0, 0.0, -0.018), _mat_reflector)
	var tube: MeshInstance3D = _add_cyl(head_pivot, "HalogenTube", 0.014, 0.175, Vector3(0.0, 0.0, -0.044), _mat_halogen_tube, 12, Vector3(0.0, 0.0, 90.0))
	var sock_l: MeshInstance3D = _add_box(head_pivot, "CeramicSocketL", Vector3(0.028, 0.036, 0.034), Vector3(-0.100, 0.0, -0.044), _mat_ceramic)
	var sock_r: MeshInstance3D = _add_box(head_pivot, "CeramicSocketR", Vector3(0.028, 0.036, 0.034), Vector3(0.100, 0.0, -0.044), _mat_ceramic)
	for m_part: MeshInstance3D in [shroud_top, shroud_bot, shroud_l, shroud_r, ref_plate, tube, sock_l, sock_r]:
		m_part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Front welded wire protective grill (4 horizontal + 4 vertical guard bars)
	for gi: int in range(4):
		var gy: float = -0.063 + float(gi) * 0.042
		var gx: float = -0.096 + float(gi) * 0.064
		var gh: MeshInstance3D = _add_cyl(head_pivot, "GrillHoriz_%d" % gi, 0.0038, 0.275, Vector3(0.0, gy, -0.088), _mat_dark_steel, 8, Vector3(0.0, 0.0, 90.0))
		var gv: MeshInstance3D = _add_cyl(head_pivot, "GrillVert_%d" % gi, 0.0038, 0.185, Vector3(gx, 0.0, -0.092), _mat_dark_steel, 8)
		gh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gv.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 4 Bezel corner hex bolts
	for bx: float in [-0.125, 0.125]:
		for by: float in [-0.082, 0.082]:
			var local_xf: Transform3D = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(bx, by, -0.094))
			var world_like_xf: Transform3D = yoke_pivot.transform * head_pivot.transform * local_xf
			bolt_xf.append(world_like_xf)

	# Spawn batched hex bolts via MultiMeshInstance3D
	_spawn_hex_bolts(geo, bolt_xf)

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


func _basis_from_y(dir_y: Vector3) -> Basis:
	var up: Vector3 = dir_y.normalized()
	var ref: Vector3 = Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.92 else Vector3.RIGHT
	var x_axis: Vector3 = ref.cross(up).normalized()
	var z_axis: Vector3 = x_axis.cross(up).normalized()
	return Basis(x_axis, up, z_axis)


func _add_box(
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


func _add_cyl(
	parent: Node3D,
	node_name: String,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	radial_segments: int = 12,
	rot_deg: Vector3 = Vector3.ZERO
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


func _add_strut_cyl(
	parent: Node3D,
	node_name: String,
	p0: Vector3,
	p1: Vector3,
	radius: float,
	mat: Material,
	radial_segments: int = 10
) -> MeshInstance3D:
	var diff: Vector3 = p1 - p0
	var length: float = diff.length()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = length
	cm.radial_segments = radial_segments
	mi.mesh = cm
	mi.material_override = mat
	mi.transform = Transform3D(_basis_from_y(diff), (p0 + p1) * 0.5)
	parent.add_child(mi)
	return mi


func _add_brass_thumbscrew(parent: Node3D, node_name: String, pos: Vector3, outward_dir: Vector3) -> void:
	var nrm: Vector3 = outward_dir.normalized()
	var root: Node3D = Node3D.new()
	root.name = node_name
	root.transform = Transform3D(_basis_from_y(nrm), pos)
	parent.add_child(root)

	_add_cyl(root, "Stud", 0.0055, 0.026, Vector3(0.0, 0.008, 0.0), _mat_brass, 10)
	_add_cyl(root, "KnurledCollar", 0.011, 0.012, Vector3(0.0, 0.022, 0.0), _mat_brass, 12)
	_add_cyl(root, "TBar", 0.0045, 0.042, Vector3(0.0, 0.031, 0.0), _mat_brass, 8, Vector3(0.0, 0.0, 90.0))


func _spawn_hex_bolts(parent: Node3D, transforms: Array[Transform3D]) -> void:
	if transforms.is_empty():
		return
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = "TripodHexBoltsMM"
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.009
	cm.bottom_radius = 0.009
	cm.height = 0.044
	cm.radial_segments = 6
	mm.mesh = cm
	mm.instance_count = transforms.size()
	for i: int in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	mmi.multimesh = mm
	mmi.material_override = _mat_brass
	parent.add_child(mmi)
	_bolt_count = transforms.size()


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
