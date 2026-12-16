class_name FreshFuelJibHoist3D
extends Node3D

## True Multi-Body Jolt Physics 180-deg Swinging Overhead I-Beam Jib Crane ("Таль-кран")
## for Phase 4 Fresh Fuel Loading Station.
##
## Joint Architecture (ZERO fake animations, ZERO trimesh colliders):
##   - PillarStaticBody (StaticBody3D) -> HingeJoint3D (Y-axis, +/-92 deg) -> JibBoomBody (RigidBody3D)
##   - JibBoomBody -> Generic6DOFJoint3D (X-axis slider, 1.40..4.75m) -> JibTrolleyBody (RigidBody3D)
##   - JibTrolleyBody -> Generic6DOFJoint3D (motorized cable Y + free damped X/Z pendulum) -> GrappleTongsBody (RigidBody3D)
##   - GrappleTongsBody -> Generic6DOFJoint3D (pintle ball/cone joint) -> live 227 kg Fresh Fuel Rod RigidBody3D
##
## Winching UP applies real Jolt gravity to the rod's offset center of mass, naturally
## upending the horizontal fuel assembly into a gently swaying vertical pendulum!

signal boom_angle_changed(deg: float)
signal grapple_clamped_changed(clamped: bool, has_rod: bool)
signal rod_seated_in_magazine(slot_idx: int)

const PATH_JIB_GLB: String = "res://assets/models/reactor/soviet_jib_hoist_tvs.glb"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_PLATE_DIFF: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_diff_2k.png"
const PATH_PLATE_NOR: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_nor_gl_2k.png"
const PATH_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_arm_2k.png"

const PATH_WINCH_MOTOR_LOOP: String = "res://assets/audio/reactor/jib_winch_motor_loop.wav"
const PATH_WINCH_RATCHET_LOOP: String = "res://assets/audio/reactor/jib_winch_ratchet_loop.wav"
const PATHS_CHAIN_RATTLE: Array[String] = [
	"res://assets/audio/reactor/jib_chain_rattle_v1.wav",
	"res://assets/audio/reactor/jib_chain_rattle_v2.wav",
]
const PATHS_GRAPPLE_CLAMP: Array[String] = [
	"res://assets/audio/reactor/jib_grapple_clamp_v1.wav",
	"res://assets/audio/reactor/jib_grapple_clamp_v2.wav",
]

const BOOM_PIVOT_Y: float = 6.18
const TROLLEY_Y: float = 5.99
const WINCH_THROAT_LOCAL_Y: float = -0.49  # world Y = 5.50
const GRAPPLE_JAW_CENTER_LOCAL_Y: float = -0.22
const TROLLEY_MIN_R: float = 1.40
const TROLLEY_MAX_R: float = 4.78
const CABLE_MIN_LEN: float = 0.48
const CABLE_MAX_LEN: float = 4.92
const BOOM_SWING_MAX_DEG: float = 92.0
const DEFAULT_BOOM_YAW_DEG: float = -58.0  # Parked clear of RZM-488 and Elena!
const DEFAULT_TROLLEY_R: float = 2.65
const DEFAULT_CABLE_LEN: float = 1.35

const GRAPPLE_CAPTURE_RADIUS_M: float = 0.72
const FUNNEL_SEAT_RADIUS_XZ_M: float = 0.34
const FUNNEL_SEAT_MAX_PINTLE_Y: float = 1.32

var _station: Node3D = null
var _pillar_body: StaticBody3D = null
var _boom_body: RigidBody3D = null
var _trolley_body: RigidBody3D = null
var _grapple_body: RigidBody3D = null

var _boom_hinge: HingeJoint3D = null
var _trolley_joint: Generic6DOFJoint3D = null
var _winch_joint: Generic6DOFJoint3D = null
var _rod_pintle_joint: Generic6DOFJoint3D = null

var _jaw_left: Node3D = null
var _jaw_right: Node3D = null
var _jaw_tween: Tween = null
var _chain_links_mm: MultiMeshInstance3D = null
var _chain_link_mesh: CylinderMesh = null

var _held_rod_body: RigidBody3D = null
var _held_source_crate: FuelPalletBox3D = null
var _grapple_clamped: bool = false
var _sleeve_entry_slot: int = -1

var _boom_cmd: float = 0.0
var _trolley_cmd: float = 0.0
var _winch_cmd: float = 0.0
var _target_cable_len: float = DEFAULT_CABLE_LEN
var _last_reported_deg: float = 0.0
var _proxy_count: int = 0
var _mats_cache: Dictionary = {}

var _winch_motor_player: AudioStreamPlayer3D = null
var _winch_ratchet_player: AudioStreamPlayer3D = null
var _chain_rattle_player: AudioStreamPlayer3D = null
var _grapple_clamp_player: AudioStreamPlayer3D = null
var _chain_streams: Array[AudioStream] = []
var _clamp_streams: Array[AudioStream] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _rattle_cooldown: float = 0.0


func setup(p_station: Node3D) -> void:
	_station = p_station


func _ready() -> void:
	_rng.randomize()
	_init_pbr_materials()
	_build_multi_body_jib_rig()
	_build_dynamic_chain_visual()
	_setup_audio()
	_apply_jaw_visual_pose(false, true)
	qa_reset_parked_pose()


func _exit_tree() -> void:
	if _jaw_tween != null and _jaw_tween.is_valid():
		_jaw_tween.kill()
	_jaw_tween = null

	release_rod_joint()

	for asp: AudioStreamPlayer3D in [_winch_motor_player, _winch_ratchet_player, _chain_rattle_player, _grapple_clamp_player]:
		if is_instance_valid(asp):
			asp.stop()
			asp.stream = null
	_winch_motor_player = null
	_winch_ratchet_player = null
	_chain_rattle_player = null
	_grapple_clamp_player = null
	_chain_streams.clear()
	_clamp_streams.clear()

	if is_instance_valid(_chain_links_mm):
		_chain_links_mm.multimesh = null
		_chain_links_mm.material_override = null
	_chain_links_mm = null
	_chain_link_mesh = null

	for k: Variant in _mats_cache.keys():
		var mv: Variant = _mats_cache[k]
		if mv is StandardMaterial3D:
			var sm: StandardMaterial3D = mv as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
		elif mv is ShaderMaterial:
			var sh: ShaderMaterial = mv as ShaderMaterial
			sh.set_shader_parameter("albedo_tex", null)
			sh.set_shader_parameter("normal_tex", null)
			sh.set_shader_parameter("arm_tex", null)
			sh.set_shader_parameter("rust_albedo_tex", null)
	_mats_cache.clear()

	_jaw_left = null
	_jaw_right = null
	_boom_hinge = null
	_trolley_joint = null
	_winch_joint = null
	_rod_pintle_joint = null
	_pillar_body = null
	_boom_body = null
	_trolley_body = null
	_grapple_body = null
	_held_rod_body = null
	_held_source_crate = null
	_station = null


func _init_pbr_materials() -> void:
	_mats_cache.clear()
	var sh_enamel: Shader = load(PATH_ENAMEL_SHADER) as Shader if ResourceLoader.exists(PATH_ENAMEL_SHADER) else null
	var sh_weath: Shader = load(PATH_WEATHERED_SHADER) as Shader if ResourceLoader.exists(PATH_WEATHERED_SHADER) else null
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D if ResourceLoader.exists(PATH_GREEN_DIFF) else null
	var green_nor: Texture2D = load(PATH_GREEN_NOR) as Texture2D if ResourceLoader.exists(PATH_GREEN_NOR) else null
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D if ResourceLoader.exists(PATH_GREEN_ARM) else null
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D if ResourceLoader.exists(PATH_RUSTY_DIFF) else null
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR) as Texture2D if ResourceLoader.exists(PATH_RUSTY_NOR) else null
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D if ResourceLoader.exists(PATH_RUSTY_ARM) else null
	var plate_diff: Texture2D = load(PATH_PLATE_DIFF) as Texture2D if ResourceLoader.exists(PATH_PLATE_DIFF) else null
	var plate_nor: Texture2D = load(PATH_PLATE_NOR) as Texture2D if ResourceLoader.exists(PATH_PLATE_NOR) else null
	var plate_arm: Texture2D = load(PATH_PLATE_ARM) as Texture2D if ResourceLoader.exists(PATH_PLATE_ARM) else null

	if sh_enamel != null and green_diff != null:
		var olive: ShaderMaterial = ShaderMaterial.new()
		olive.shader = sh_enamel
		olive.set_shader_parameter("enamel_color", Color("#2a3e34"))
		olive.set_shader_parameter("base_roughness", 0.46)
		olive.set_shader_parameter("base_metallic", 0.24)
		olive.set_shader_parameter("rust_patch_amount", 0.48)
		olive.set_shader_parameter("chip_amount", 0.56)
		olive.set_shader_parameter("oil_strength", 0.62)
		olive.set_shader_parameter("uv_scale", 0.85)
		olive.set_shader_parameter("albedo_tex", green_diff)
		olive.set_shader_parameter("normal_tex", green_nor)
		olive.set_shader_parameter("arm_tex", green_arm)
		olive.set_shader_parameter("rust_albedo_tex", rusty_diff)
		_mats_cache["olive"] = olive

		var accent: ShaderMaterial = olive.duplicate() as ShaderMaterial
		accent.set_shader_parameter("enamel_color", Color("#364940"))
		_mats_cache["accent"] = accent

	if sh_weath != null and rusty_diff != null:
		var dark_st: ShaderMaterial = ShaderMaterial.new()
		dark_st.shader = sh_weath
		dark_st.set_shader_parameter("wear_mode", 3)
		dark_st.set_shader_parameter("base_color", Color("#262b30"))
		dark_st.set_shader_parameter("secondary_color", Color("#552414"))
		dark_st.set_shader_parameter("uv_scale", 1.15)
		dark_st.set_shader_parameter("normal_strength", 1.35)
		dark_st.set_shader_parameter("base_roughness", 0.46)
		dark_st.set_shader_parameter("base_metallic", 0.82)
		dark_st.set_shader_parameter("wear_amount", 0.72)
		dark_st.set_shader_parameter("albedo_tex", rusty_diff)
		dark_st.set_shader_parameter("normal_tex", rusty_nor)
		dark_st.set_shader_parameter("arm_tex", rusty_arm)
		_mats_cache["dark_steel"] = dark_st

		var cast_iron: ShaderMaterial = dark_st.duplicate() as ShaderMaterial
		cast_iron.set_shader_parameter("base_color", Color("#191c1f"))
		cast_iron.set_shader_parameter("base_roughness", 0.56)
		_mats_cache["cast_iron"] = cast_iron

		var yel: ShaderMaterial = ShaderMaterial.new()
		yel.shader = sh_weath
		yel.set_shader_parameter("wear_mode", 0)
		yel.set_shader_parameter("base_color", Color("#e59d14"))
		yel.set_shader_parameter("secondary_color", Color("#381e12"))
		yel.set_shader_parameter("uv_scale", 1.10)
		yel.set_shader_parameter("normal_strength", 0.90)
		yel.set_shader_parameter("base_roughness", 0.44)
		yel.set_shader_parameter("base_metallic", 0.14)
		yel.set_shader_parameter("wear_amount", 0.30)
		yel.set_shader_parameter("kickplate_y_max", -1.0)
		yel.set_shader_parameter("albedo_tex", plate_diff if plate_diff != null else rusty_diff)
		yel.set_shader_parameter("normal_tex", plate_nor if plate_nor != null else rusty_nor)
		yel.set_shader_parameter("arm_tex", plate_arm if plate_arm != null else rusty_arm)
		_mats_cache["yellow"] = yel

	var stainless: StandardMaterial3D = StandardMaterial3D.new()
	stainless.albedo_color = Color("#b8c2c8")
	if plate_diff != null:
		stainless.albedo_texture = plate_diff
	if plate_nor != null:
		stainless.normal_enabled = true
		stainless.normal_texture = plate_nor
		stainless.normal_scale = 0.50
	if plate_arm != null:
		stainless.ao_enabled = true
		stainless.ao_texture = plate_arm
		stainless.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		stainless.roughness_texture = plate_arm
		stainless.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	stainless.metallic = 0.90
	stainless.roughness = 0.26
	_mats_cache["stainless"] = stainless

	var brass: StandardMaterial3D = StandardMaterial3D.new()
	brass.albedo_color = Color("#a88332")
	brass.metallic = 0.88
	brass.roughness = 0.30
	_mats_cache["brass"] = brass

	var alarm_red: StandardMaterial3D = StandardMaterial3D.new()
	alarm_red.albedo_color = Color("#b8221c")
	alarm_red.metallic = 0.20
	alarm_red.roughness = 0.40
	_mats_cache["alarm_red"] = alarm_red

	var rubber: StandardMaterial3D = StandardMaterial3D.new()
	rubber.albedo_color = Color("#141414")
	rubber.roughness = 0.86
	_mats_cache["rubber"] = rubber

	var plaque: StandardMaterial3D = StandardMaterial3D.new()
	plaque.albedo_color = Color("#131615")
	plaque.metallic = 0.55
	plaque.roughness = 0.50
	_mats_cache["plaque"] = plaque


func _apply_pbr_overrides_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				if sm != null:
					var mn: String = sm.resource_name.to_lower()
					mi.set_surface_override_material(si, _resolve_mat(mn))
	for ch: Node in node.get_children():
		_apply_pbr_overrides_recursive(ch)


func _resolve_mat(mn: String) -> Material:
	if mn.contains("olive"):
		return _mats_cache.get("olive", _mats_cache.get("dark_steel")) as Material
	if mn.contains("accent"):
		return _mats_cache.get("accent", _mats_cache.get("olive")) as Material
	if mn.contains("yellow"):
		return _mats_cache.get("yellow") as Material
	if mn.contains("cast_iron") or mn.contains("iron"):
		return _mats_cache.get("cast_iron", _mats_cache.get("dark_steel")) as Material
	if mn.contains("stainless"):
		return _mats_cache.get("stainless") as Material
	if mn.contains("brass"):
		return _mats_cache.get("brass") as Material
	if mn.contains("alarm_red"):
		return _mats_cache.get("alarm_red") as Material
	if mn.contains("rubber"):
		return _mats_cache.get("rubber") as Material
	if mn.contains("plaque"):
		return _mats_cache.get("plaque") as Material
	return _mats_cache.get("dark_steel") as Material


func _build_multi_body_jib_rig() -> void:
	_proxy_count = 0
	var packed: PackedScene = load(PATH_JIB_GLB) as PackedScene if ResourceLoader.exists(PATH_JIB_GLB) else null
	var cad_inst: Node3D = packed.instantiate() as Node3D if packed != null else Node3D.new()
	if cad_inst != null:
		_apply_pbr_overrides_recursive(cad_inst)

	var vis_pillar: Node3D = cad_inst.find_child("JibPillarFixed", true, false) as Node3D
	var vis_boom: Node3D = cad_inst.find_child("JibBoomSwing", true, false) as Node3D
	var vis_trolley: Node3D = cad_inst.find_child("JibTrolleyCarriage", true, false) as Node3D
	var vis_chain_head: Node3D = cad_inst.find_child("HoistChainHead", true, false) as Node3D
	var vis_tongs: Node3D = cad_inst.find_child("GrappleTongsPivot", true, false) as Node3D
	_jaw_left = cad_inst.find_child("GrappleJawLeft", true, false) as Node3D
	_jaw_right = cad_inst.find_child("GrappleJawRight", true, false) as Node3D

	# 1. Static Bolted Jib Pillar
	_pillar_body = StaticBody3D.new()
	_pillar_body.name = "PillarStaticBody"
	_pillar_body.collision_layer = 1
	_pillar_body.collision_mask = 0
	add_child(_pillar_body)
	_reparent_local(vis_pillar, _pillar_body, Vector3.ZERO)
	_add_cyl_proxy(_pillar_body, "PillarColumnProxy", 0.28, 6.25, Vector3(0.0, 3.125, 0.0))
	_add_cyl_proxy(_pillar_body, "PillarBaseProxy", 0.58, 0.14, Vector3(0.0, 0.07, 0.0))

	# 2. Swinging Boom RigidBody3D (connected via real Jolt HingeJoint3D!)
	_boom_body = RigidBody3D.new()
	_boom_body.name = "JibBoomBody"
	_boom_body.mass = 420.0
	_boom_body.gravity_scale = 0.0
	_boom_body.can_sleep = false
	_boom_body.linear_damp = 4.5
	_boom_body.angular_damp = 5.5
	_boom_body.collision_layer = 1 << 4
	_boom_body.collision_mask = 0
	_boom_body.position = Vector3(0.0, BOOM_PIVOT_Y, 0.0)
	add_child(_boom_body)
	_reparent_local(vis_boom, _boom_body, Vector3.ZERO)
	_add_box_proxy(_boom_body, "BoomBeamProxy", Vector3(5.05, 0.38, 0.24), Vector3(2.525, 0.0, 0.0))

	var kremlin_font: Font = load(PATH_KREMLIN_FONT) as Font if ResourceLoader.exists(PATH_KREMLIN_FONT) else null
	for side_z: float in [-1.0, 1.0]:
		var lbl: Label3D = Label3D.new()
		lbl.name = "BoomPlaqueLabel_%s" % ("N" if side_z < 0.0 else "S")
		lbl.text = "ТАЛЬ-КРАН"
		if kremlin_font != null:
			lbl.font = kremlin_font
		lbl.font_size = 54
		lbl.pixel_size = 0.0022
		lbl.shaded = true
		lbl.modulate = Color("#ffb000")
		lbl.outline_size = 2
		lbl.outline_modulate = Color("#0c0d0c")
		lbl.position = Vector3(2.50, 0.0, side_z * 0.135)
		lbl.rotation_degrees = Vector3(0.0, 180.0 if side_z < 0.0 else 0.0, 0.0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_boom_body.add_child(lbl)

	# 3. Sliding Trolley Carriage RigidBody3D
	_trolley_body = RigidBody3D.new()
	_trolley_body.name = "JibTrolleyBody"
	_trolley_body.mass = 85.0
	_trolley_body.gravity_scale = 0.0
	_trolley_body.can_sleep = false
	_trolley_body.linear_damp = 2.5
	_trolley_body.angular_damp = 12.0
	_trolley_body.collision_layer = 1 << 4
	_trolley_body.collision_mask = 0
	_trolley_body.position = Vector3(DEFAULT_TROLLEY_R, TROLLEY_Y, 0.0)
	add_child(_trolley_body)
	_reparent_local(vis_trolley, _trolley_body, Vector3.ZERO)
	_add_box_proxy(_trolley_body, "TrolleyCarriageProxy", Vector3(0.46, 0.44, 0.34), Vector3(0.0, -0.18, 0.0))

	# 4. Suspended Pendulum Grapple Tongs RigidBody3D (real gravity = 1.0!)
	_grapple_body = RigidBody3D.new()
	_grapple_body.name = "GrappleTongsBody"
	_grapple_body.mass = 28.0
	_grapple_body.gravity_scale = 1.0
	_grapple_body.can_sleep = false
	_grapple_body.continuous_cd = true
	_grapple_body.linear_damp = 2.2
	_grapple_body.angular_damp = 4.5
	_grapple_body.collision_layer = 1 << 4
	_grapple_body.collision_mask = 1
	_grapple_body.position = Vector3(DEFAULT_TROLLEY_R, TROLLEY_Y + WINCH_THROAT_LOCAL_Y - DEFAULT_CABLE_LEN, 0.0)
	add_child(_grapple_body)
	_reparent_local(vis_chain_head, _grapple_body, Vector3(0.0, 0.05, 0.0))
	_reparent_local(vis_tongs, _grapple_body, Vector3.ZERO)
	_add_box_proxy(_grapple_body, "GrappleTongsProxy", Vector3(0.18, 0.32, 0.12), Vector3(0.0, -0.06, 0.0))

	if is_instance_valid(cad_inst):
		cad_inst.queue_free()

	# Exclusion between crane bodies so they never internally bind
	_pillar_body.add_collision_exception_with(_boom_body)
	_boom_body.add_collision_exception_with(_trolley_body)
	_boom_body.add_collision_exception_with(_grapple_body)
	_trolley_body.add_collision_exception_with(_grapple_body)

	# 5. Real Jolt HingeJoint3D: Pillar -> Boom (Y-axis vertical swivel +/-92 deg)
	_boom_hinge = HingeJoint3D.new()
	_boom_hinge.name = "BoomHingeJoint"
	_boom_hinge.position = Vector3(0.0, BOOM_PIVOT_Y, 0.0)
	_boom_hinge.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_pillar_body.add_child(_boom_hinge)
	_boom_hinge.node_a = _pillar_body.get_path()
	_boom_hinge.node_b = _boom_body.get_path()
	_boom_hinge.set_flag(HingeJoint3D.FLAG_USE_LIMIT, true)
	_boom_hinge.set_param(HingeJoint3D.PARAM_LIMIT_LOWER, deg_to_rad(-BOOM_SWING_MAX_DEG))
	_boom_hinge.set_param(HingeJoint3D.PARAM_LIMIT_UPPER, deg_to_rad(BOOM_SWING_MAX_DEG))
	_boom_hinge.set_flag(HingeJoint3D.FLAG_ENABLE_MOTOR, true)
	_boom_hinge.set_param(HingeJoint3D.PARAM_MOTOR_MAX_IMPULSE, 18000.0)
	_boom_hinge.set_param(HingeJoint3D.PARAM_MOTOR_TARGET_VELOCITY, 0.0)

	# 6. Real Jolt Generic6DOFJoint3D: Boom -> Trolley (X-axis slider along boom 1.40..4.78m)
	_trolley_joint = Generic6DOFJoint3D.new()
	_trolley_joint.name = "TrolleySliderJoint"
	_trolley_joint.position = Vector3(0.0, TROLLEY_Y - BOOM_PIVOT_Y, 0.0)
	_boom_body.add_child(_trolley_joint)
	_trolley_joint.node_a = _boom_body.get_path()
	_trolley_joint.node_b = _trolley_body.get_path()
	_trolley_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_trolley_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_trolley_joint.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_trolley_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, TROLLEY_MIN_R - DEFAULT_TROLLEY_R)
	_trolley_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, TROLLEY_MAX_R - DEFAULT_TROLLEY_R)
	_trolley_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	_trolley_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)
	_trolley_joint.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	_trolley_joint.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)
	_trolley_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_trolley_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_trolley_joint.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_trolley_joint.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
	_trolley_joint.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
	_trolley_joint.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
	_trolley_joint.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
	_trolley_joint.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
	_trolley_joint.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
	_trolley_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_MOTOR, true)
	_trolley_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_MOTOR_FORCE_LIMIT, 24000.0)
	_trolley_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_MOTOR_TARGET_VELOCITY, 0.0)

	# 7. Real Jolt Generic6DOFJoint3D: Trolley -> Grapple (Motorized Y cable + free damped X/Z pendulum swing!)
	_winch_joint = Generic6DOFJoint3D.new()
	_winch_joint.name = "WinchPendulumJoint"
	_winch_joint.position = Vector3(0.0, WINCH_THROAT_LOCAL_Y, 0.0)
	_trolley_body.add_child(_winch_joint)
	_winch_joint.node_a = _trolley_body.get_path()
	_winch_joint.node_b = _grapple_body.get_path()
	_winch_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_winch_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_winch_joint.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_winch_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, -0.02)
	_winch_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.02)
	_winch_joint.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, -0.02)
	_winch_joint.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.02)
	_winch_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, -(CABLE_MAX_LEN - DEFAULT_CABLE_LEN))
	_winch_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, DEFAULT_CABLE_LEN - CABLE_MIN_LEN)
	_winch_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_MOTOR, true)
	_winch_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_MOTOR_FORCE_LIMIT, 48000.0)
	_winch_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_MOTOR_TARGET_VELOCITY, 0.0)

	# Allow damped X/Z pendulum sway & gentle yaw
	_winch_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_winch_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_winch_joint.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_winch_joint.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, deg_to_rad(-28.0))
	_winch_joint.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, deg_to_rad(28.0))
	_winch_joint.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, deg_to_rad(-28.0))
	_winch_joint.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, deg_to_rad(28.0))
	_winch_joint.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, deg_to_rad(-25.0))
	_winch_joint.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, deg_to_rad(25.0))


func _build_dynamic_chain_visual() -> void:
	_chain_link_mesh = CylinderMesh.new()
	_chain_link_mesh.top_radius = 0.011
	_chain_link_mesh.bottom_radius = 0.011
	_chain_link_mesh.height = 0.072
	_chain_link_mesh.radial_segments = 10

	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _chain_link_mesh
	mm.instance_count = 72
	mm.visible_instance_count = 0

	_chain_links_mm = MultiMeshInstance3D.new()
	_chain_links_mm.name = "HoistChainLinksMM"
	_chain_links_mm.multimesh = mm
	_chain_links_mm.material_override = _mats_cache.get("cast_iron") as Material
	_chain_links_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(_chain_links_mm)


func _setup_audio() -> void:
	var bus_name: StringName = &"ReactorHallReverb" if AudioServer.get_bus_index(&"ReactorHallReverb") != -1 else &"Master"
	if is_instance_valid(_trolley_body):
		_winch_motor_player = _make_spatial_player(_trolley_body, "JibWinchMotor3D", Vector3(0.0, -0.34, 0.0), -10.0, 2.2, 20.0, bus_name)
		if ResourceLoader.exists(PATH_WINCH_MOTOR_LOOP):
			var st_m: AudioStream = load(PATH_WINCH_MOTOR_LOOP) as AudioStream
			if st_m is AudioStreamWAV:
				(st_m as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
			_winch_motor_player.stream = st_m

		_winch_ratchet_player = _make_spatial_player(_trolley_body, "JibWinchRatchet3D", Vector3(0.0, -0.34, 0.0), -12.0, 2.0, 18.0, bus_name)
		if ResourceLoader.exists(PATH_WINCH_RATCHET_LOOP):
			var st_r: AudioStream = load(PATH_WINCH_RATCHET_LOOP) as AudioStream
			if st_r is AudioStreamWAV:
				(st_r as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
			_winch_ratchet_player.stream = st_r

	if is_instance_valid(_grapple_body):
		_chain_rattle_player = _make_spatial_player(_grapple_body, "JibChainRattle3D", Vector3(0.0, 0.18, 0.0), -8.0, 1.8, 16.0, bus_name)
		_grapple_clamp_player = _make_spatial_player(_grapple_body, "JibGrappleClamp3D", Vector3(0.0, -0.15, 0.0), -4.0, 2.0, 18.0, bus_name)

	_chain_streams = _load_streams(PATHS_CHAIN_RATTLE)
	_clamp_streams = _load_streams(PATHS_GRAPPLE_CLAMP)


func _make_spatial_player(parent_node: Node3D, p_name: String, pos: Vector3, vol_db: float, u_sz: float, m_dist: float, bus_name: StringName) -> AudioStreamPlayer3D:
	var p: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	p.name = p_name
	p.position = pos
	p.volume_db = vol_db
	p.unit_size = u_sz
	p.max_distance = m_dist
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	p.bus = bus_name
	parent_node.add_child(p)
	return p


func _load_streams(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		if ResourceLoader.exists(p):
			var st: AudioStream = load(p) as AudioStream
			if st != null:
				out.append(st)
	return out


func _play_one_shot(player: AudioStreamPlayer3D, streams: Array[AudioStream], vol_db: float = -4.0) -> void:
	if Engine.is_editor_hint() or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if streams.is_empty() or not is_instance_valid(player) or not player.is_inside_tree():
		return
	player.stream = streams[_rng.randi_range(0, streams.size() - 1)]
	player.volume_db = vol_db
	player.pitch_scale = _rng.randf_range(0.94, 1.06)
	player.play()


func _clear_owner_recursive(node: Node) -> void:
	node.owner = null
	for ch: Node in node.get_children():
		_clear_owner_recursive(ch)


func _reparent_local(child_node: Node3D, new_parent: Node3D, local_pos: Vector3) -> void:
	if child_node == null or new_parent == null:
		return
	if child_node.get_parent() != null:
		child_node.get_parent().remove_child(child_node)
	_clear_owner_recursive(child_node)
	new_parent.add_child(child_node)
	child_node.position = local_pos
	child_node.rotation = Vector3.ZERO
	child_node.scale = Vector3.ONE


func _add_box_proxy(body: Node3D, p_name: String, sz: Vector3, pos: Vector3) -> CollisionShape3D:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = pos
	body.add_child(cs)
	_proxy_count += 1
	return cs


func _add_cyl_proxy(body: Node3D, p_name: String, rad: float, h: float, pos: Vector3) -> CollisionShape3D:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var csh: CylinderShape3D = CylinderShape3D.new()
	csh.radius = rad
	csh.height = h
	cs.shape = csh
	cs.position = pos
	body.add_child(cs)
	_proxy_count += 1
	return cs


func set_boom_command(cmd: float) -> void:
	_boom_cmd = clampf(cmd, -1.0, 1.0)


func set_trolley_command(cmd: float) -> void:
	_trolley_cmd = clampf(cmd, -1.0, 1.0)


func set_winch_command(cmd: float) -> void:
	_winch_cmd = clampf(cmd, -1.0, 1.0)


func is_grapple_clamped() -> bool:
	return _grapple_clamped


func has_held_rod() -> bool:
	return is_instance_valid(_held_rod_body)


func get_held_rod_body() -> RigidBody3D:
	return _held_rod_body


func get_grapple_jaw_world_pos() -> Vector3:
	if is_instance_valid(_grapple_body):
		return _grapple_body.global_transform * Vector3(0.0, GRAPPLE_JAW_CENTER_LOCAL_Y, 0.0)
	return global_position + Vector3(DEFAULT_TROLLEY_R, 3.8, 0.0)


func get_boom_angle_deg() -> float:
	if not is_instance_valid(_boom_body):
		return 0.0
	var bx: Vector3 = _boom_body.transform.basis.x
	return rad_to_deg(atan2(-bx.z, bx.x))


func get_trolley_radius_m() -> float:
	if not is_instance_valid(_boom_body) or not is_instance_valid(_trolley_body):
		return DEFAULT_TROLLEY_R
	var rel: Vector3 = _boom_body.global_transform.affine_inverse() * _trolley_body.global_position
	return rel.x


func get_cable_length_m() -> float:
	return _target_cable_len


func get_collision_proxy_count() -> int:
	return _proxy_count


func qa_reset_parked_pose() -> void:
	qa_set_pose_immediate(DEFAULT_BOOM_YAW_DEG, DEFAULT_TROLLEY_R, DEFAULT_CABLE_LEN)


func qa_set_pose_immediate(boom_deg: float, trolley_r: float, cable_len: float) -> void:
	var b_rad: float = deg_to_rad(clampf(boom_deg, -BOOM_SWING_MAX_DEG, BOOM_SWING_MAX_DEG))
	var r_clamped: float = clampf(trolley_r, TROLLEY_MIN_R, TROLLEY_MAX_R)
	var c_clamped: float = clampf(cable_len, CABLE_MIN_LEN, CABLE_MAX_LEN)
	_target_cable_len = c_clamped
	_boom_cmd = 0.0
	_trolley_cmd = 0.0
	_winch_cmd = 0.0

	var b_basis: Basis = Basis(Vector3.UP, b_rad)
	if is_instance_valid(_boom_body):
		_boom_body.linear_velocity = Vector3.ZERO
		_boom_body.angular_velocity = Vector3.ZERO
		_boom_body.transform = Transform3D(b_basis, Vector3(0.0, BOOM_PIVOT_Y, 0.0))
	if is_instance_valid(_trolley_body):
		_trolley_body.linear_velocity = Vector3.ZERO
		_trolley_body.angular_velocity = Vector3.ZERO
		_trolley_body.transform = Transform3D(b_basis, Vector3(cos(b_rad) * r_clamped, TROLLEY_Y, -sin(b_rad) * r_clamped))
	if is_instance_valid(_grapple_body):
		_grapple_body.linear_velocity = Vector3.ZERO
		_grapple_body.angular_velocity = Vector3.ZERO
		_grapple_body.transform = Transform3D(b_basis, Vector3(cos(b_rad) * r_clamped, TROLLEY_Y + WINCH_THROAT_LOCAL_Y - c_clamped, -sin(b_rad) * r_clamped))
	_update_dynamic_chain_visual()


func toggle_grapple_clamp() -> bool:
	if _grapple_clamped:
		release_rod_joint()
		_grapple_clamped = false
		_apply_jaw_visual_pose(false, false)
		_play_one_shot(_grapple_clamp_player, _clamp_streams, -4.5)
		grapple_clamped_changed.emit(false, false)
		return true

	_grapple_clamped = true
	var latched: bool = _try_latch_nearest_fuel_rod()
	_apply_jaw_visual_pose(true, false)
	_play_one_shot(_grapple_clamp_player, _clamp_streams, -3.0 if latched else -5.5)
	grapple_clamped_changed.emit(true, latched)
	return latched


func _apply_jaw_visual_pose(clamped: bool, immediate: bool) -> void:
	var target_l: float = 0.0 if clamped else deg_to_rad(-24.0)
	var target_r: float = 0.0 if clamped else deg_to_rad(24.0)
	if _jaw_tween != null and _jaw_tween.is_valid():
		_jaw_tween.kill()
	_jaw_tween = null
	if immediate or not is_inside_tree():
		if is_instance_valid(_jaw_left):
			_jaw_left.rotation.z = target_l
		if is_instance_valid(_jaw_right):
			_jaw_right.rotation.z = target_r
		return
	_jaw_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(_jaw_left):
		_jaw_tween.tween_property(_jaw_left, "rotation:z", target_l, 0.18)
	if is_instance_valid(_jaw_right):
		_jaw_tween.tween_property(_jaw_right, "rotation:z", target_r, 0.18)


func _try_latch_nearest_fuel_rod() -> bool:
	if not is_instance_valid(_grapple_body):
		return false
	var jaw_pos: Vector3 = get_grapple_jaw_world_pos()
	var tree: SceneTree = get_tree()

	# 1. First check any already-extracted live RigidBody3D fresh rods (so unclamping & re-clamping works cleanly!)
	if tree != null:
		var best_live_rod: RigidBody3D = null
		var best_live_dist: float = GRAPPLE_CAPTURE_RADIUS_M
		for node: Node in tree.get_nodes_in_group("live_fresh_fuel_rods"):
			if node is RigidBody3D:
				var rb: RigidBody3D = node as RigidBody3D
				var p_world: Vector3 = rb.to_global(Vector3(0.0, 0.0, 1.75))
				var d: float = Vector2(p_world.x - jaw_pos.x, p_world.z - jaw_pos.z).length()
				if d <= best_live_dist and absf(p_world.y - jaw_pos.y) <= 0.72:
					best_live_dist = d
					best_live_rod = rb
		if best_live_rod != null:
			_bind_rod_pintle_joint(best_live_rod, null)
			return true

	# 2. Otherwise search OPEN_FULL FuelPalletBox3D crates in range
	var best_crate: FuelPalletBox3D = null
	var best_dist: float = GRAPPLE_CAPTURE_RADIUS_M
	if tree != null:
		for node: Node in tree.get_nodes_in_group("fuel_pallet_boxes"):
			if node is FuelPalletBox3D:
				var crate: FuelPalletBox3D = node as FuelPalletBox3D
				if crate.box_state == FuelPalletBox3D.BoxState.OPEN_FULL and crate.has_fresh_fuel_rod():
					var p_pos: Vector3 = crate.get_fresh_rod_grapple_world_pos()
					var d: float = Vector2(p_pos.x - jaw_pos.x, p_pos.z - jaw_pos.z).length()
					if d <= best_dist and absf(p_pos.y - jaw_pos.y) <= 0.72:
						best_dist = d
						best_crate = crate

	if best_crate == null:
		return false

	# Extract real 227 kg RigidBody3D fresh rod from crate (crate transitions to OPEN_EMPTY!)
	var extracted: Node3D = best_crate.extract_fresh_fuel_rod(true)
	if not (extracted is RigidBody3D):
		return false
	var rod_rb: RigidBody3D = extracted as RigidBody3D
	_bind_rod_pintle_joint(rod_rb, best_crate)
	return true


func _bind_rod_pintle_joint(rod_rb: RigidBody3D, src_crate: FuelPalletBox3D) -> void:
	_held_rod_body = rod_rb
	if src_crate != null:
		_held_source_crate = src_crate
	_sleeve_entry_slot = -1
	rod_rb.collision_mask = 1 | (1 << 5)
	rod_rb.angular_damp = 2.4
	rod_rb.linear_damp = 0.85

	_grapple_body.add_collision_exception_with(rod_rb)

	var pintle_world: Vector3 = rod_rb.to_global(Vector3(0.0, 0.0, 1.75))
	_grapple_body.global_position = pintle_world - (_grapple_body.global_transform.basis * Vector3(0.0, GRAPPLE_JAW_CENTER_LOCAL_Y, 0.0))

	_rod_pintle_joint = Generic6DOFJoint3D.new()
	_rod_pintle_joint.name = "RodPintleJoint"
	_rod_pintle_joint.position = Vector3(0.0, GRAPPLE_JAW_CENTER_LOCAL_Y, 0.0)
	_grapple_body.add_child(_rod_pintle_joint)
	_rod_pintle_joint.node_a = _grapple_body.get_path()
	_rod_pintle_joint.node_b = rod_rb.get_path()

	# Tight linear lock at the pintle eye; FREE X/Z angular swing so Jolt gravity naturally upends the 227 kg tail!
	_rod_pintle_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_rod_pintle_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_rod_pintle_joint.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_rod_pintle_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	_rod_pintle_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)
	_rod_pintle_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	_rod_pintle_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)
	_rod_pintle_joint.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	_rod_pintle_joint.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)

	_rod_pintle_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, false)
	_rod_pintle_joint.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, false)
	_rod_pintle_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_rod_pintle_joint.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, deg_to_rad(-35.0))
	_rod_pintle_joint.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, deg_to_rad(35.0))


func release_rod_joint() -> void:
	if is_instance_valid(_rod_pintle_joint):
		if _rod_pintle_joint.get_parent() != null:
			_rod_pintle_joint.get_parent().remove_child(_rod_pintle_joint)
		_rod_pintle_joint.queue_free()
	_rod_pintle_joint = null
	if is_instance_valid(_held_rod_body):
		_held_rod_body.collision_mask = 1 | (1 << 5)
		_held_rod_body.linear_damp = 0.65
		_held_rod_body.angular_damp = 1.65
		if is_instance_valid(_grapple_body):
			_grapple_body.remove_collision_exception_with(_held_rod_body)
	_held_rod_body = null
	_sleeve_entry_slot = -1


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	# 1. Drive Boom Hinge Motor (+/-0.65 rad/s unloaded, +/-0.48 rad/s loaded)
	if is_instance_valid(_boom_hinge):
		var cur_deg: float = get_boom_angle_deg()
		var boom_speed: float = 0.48 if has_held_rod() else 0.65
		var boom_vel: float = _boom_cmd * boom_speed
		_boom_hinge.set_param(HingeJoint3D.PARAM_MOTOR_TARGET_VELOCITY, boom_vel)
		if absf(cur_deg - _last_reported_deg) > 0.5:
			_last_reported_deg = cur_deg
			boom_angle_changed.emit(cur_deg)

	# 2. Drive Trolley Linear X Motor (+/-1.30 m/s)
	if is_instance_valid(_trolley_joint):
		_trolley_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_MOTOR_TARGET_VELOCITY, _trolley_cmd * 1.30)

	# 3. Drive Winch Cable Length via WinchPendulumJoint Y motor (+1.0 = UP / shorten, -1.0 = DOWN / lengthen)
	if is_instance_valid(_winch_joint) and is_instance_valid(_trolley_body) and is_instance_valid(_grapple_body):
		if absf(_winch_cmd) > 0.02:
			_target_cable_len = clampf(_target_cable_len - _winch_cmd * 1.15 * delta, CABLE_MIN_LEN, CABLE_MAX_LEN)
		var throat_world: Vector3 = _trolley_body.global_transform * Vector3(0.0, WINCH_THROAT_LOCAL_Y, 0.0)
		var cur_drop_y: float = _grapple_body.global_position.y - throat_world.y
		var desired_drop_y: float = -_target_cable_len
		var err_y: float = desired_drop_y - cur_drop_y
		var vel_y: float = clampf(err_y * 14.0, -1.55, 1.55)
		_winch_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_MOTOR_TARGET_VELOCITY, vel_y)

	# 4. Check if held vertical rod has physically descended into an empty beveled funnel collar on the Magazine!
	_check_magazine_funnel_seating()

	# 5. Update spatial motor/ratchet/chain audio
	_update_hoist_audio(delta)


func _check_magazine_funnel_seating() -> void:
	if not _grapple_clamped or not is_instance_valid(_held_rod_body) or _station == null:
		return
	if not _station.has_method("find_nearest_open_slot"):
		return
	var up_dot: float = _held_rod_body.global_transform.basis.z.dot(Vector3.UP)
	if up_dot < 0.86:
		return
	var pintle_pos: Vector3 = _held_rod_body.to_global(Vector3(0.0, 0.0, 1.75))
	var nose_pos: Vector3 = _held_rod_body.to_global(Vector3(0.0, 0.0, -1.76))
	if _sleeve_entry_slot < 0 and nose_pos.y <= 1.06:
		var cand_slot: int = int(_station.call("find_nearest_open_slot", nose_pos, FUNNEL_SEAT_RADIUS_XZ_M))
		if cand_slot >= 0:
			_sleeve_entry_slot = cand_slot
			# Inside the sub-floor fuel storage tube: let rod glide down through the floor plane without snagging
			_held_rod_body.collision_mask = 0
			_held_rod_body.linear_damp = 4.0
			_held_rod_body.angular_damp = 6.0
	elif _sleeve_entry_slot >= 0:
		if nose_pos.y > 1.18:
			_sleeve_entry_slot = -1
			_held_rod_body.collision_mask = 1 | (1 << 5)
			_held_rod_body.linear_damp = 0.65
			_held_rod_body.angular_damp = 1.65
		elif _station.has_method("get_slot_world_pos"):
			# Physical sleeve wall centering guidance
			var sw: Vector3 = _station.call("get_slot_world_pos", _sleeve_entry_slot) as Vector3
			var lat_err: Vector3 = Vector3(sw.x - nose_pos.x, 0.0, sw.z - nose_pos.z)
			_held_rod_body.apply_central_force(lat_err * 2200.0)

	if pintle_pos.y > FUNNEL_SEAT_MAX_PINTLE_Y:
		return
	var slot_idx: int = _sleeve_entry_slot if _sleeve_entry_slot >= 0 else int(_station.call("find_nearest_open_slot", pintle_pos, FUNNEL_SEAT_RADIUS_XZ_M))
	if slot_idx < 0:
		return

	var rod_ref: RigidBody3D = _held_rod_body
	release_rod_joint()
	_grapple_clamped = false
	_apply_jaw_visual_pose(false, false)
	_play_one_shot(_grapple_clamp_player, _clamp_streams, -3.5)
	var seated_ok: bool = bool(_station.call("insert_fresh_rod_into_slot", slot_idx, rod_ref))
	grapple_clamped_changed.emit(false, false)
	if seated_ok:
		rod_seated_in_magazine.emit(slot_idx)


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_update_dynamic_chain_visual()


func _update_dynamic_chain_visual() -> void:
	if not is_instance_valid(_chain_links_mm) or _chain_links_mm.multimesh == null:
		return
	if not is_instance_valid(_trolley_body) or not is_instance_valid(_grapple_body):
		return

	var top_w: Vector3 = _trolley_body.global_transform * Vector3(0.0, WINCH_THROAT_LOCAL_Y, 0.0)
	var bot_w: Vector3 = _grapple_body.global_transform * Vector3(0.0, 0.34, 0.0)
	var span: Vector3 = bot_w - top_w
	var dist: float = span.length()
	var mm: MultiMesh = _chain_links_mm.multimesh
	if dist < 0.06:
		mm.visible_instance_count = 0
		return

	var step_m: float = 0.068
	var count: int = mini(int(ceilf(dist / step_m)), mm.instance_count)
	mm.visible_instance_count = count

	var dir_y: Vector3 = span / dist
	var ref_x: Vector3 = Vector3.RIGHT if absf(dir_y.dot(Vector3.RIGHT)) < 0.9 else Vector3.FORWARD
	var basis_z: Vector3 = ref_x.cross(dir_y).normalized()
	var basis_x: Vector3 = dir_y.cross(basis_z).normalized()
	var base_basis: Basis = Basis(basis_x, dir_y, basis_z)
	var local_inv: Transform3D = global_transform.affine_inverse()

	for i: int in range(count):
		var frac: float = (float(i) + 0.5) / float(count)
		var world_p: Vector3 = top_w.lerp(bot_w, frac)
		var link_rot: Basis = base_basis * Basis(Vector3.UP, (PI * 0.5) if (i % 2 == 1) else 0.0)
		var link_xf: Transform3D = local_inv * Transform3D(link_rot, world_p)
		mm.set_instance_transform(i, link_xf)


func _update_hoist_audio(delta: float) -> void:
	if Engine.is_editor_hint() or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var moving_winch: bool = absf(_winch_cmd) > 0.05
	var moving_drive: bool = absf(_boom_cmd) > 0.05 or absf(_trolley_cmd) > 0.05

	if is_instance_valid(_winch_motor_player) and _winch_motor_player.stream != null:
		if moving_winch or moving_drive:
			if not _winch_motor_player.playing:
				_winch_motor_player.play()
			_winch_motor_player.volume_db = -8.0 if moving_winch else -12.0
			_winch_motor_player.pitch_scale = 1.08 if _winch_cmd > 0.0 else 0.94
		elif _winch_motor_player.playing:
			_winch_motor_player.stop()

	if is_instance_valid(_winch_ratchet_player) and _winch_ratchet_player.stream != null:
		if moving_winch:
			if not _winch_ratchet_player.playing:
				_winch_ratchet_player.play()
		elif _winch_ratchet_player.playing:
			_winch_ratchet_player.stop()

	_rattle_cooldown = maxf(0.0, _rattle_cooldown - delta)
	if _rattle_cooldown <= 0.0 and is_instance_valid(_grapple_body):
		var swing_speed: float = _grapple_body.angular_velocity.length() + _grapple_body.linear_velocity.length() * 0.35
		if swing_speed > 0.65:
			_play_one_shot(_chain_rattle_player, _chain_streams, -10.5)
			_rattle_cooldown = 1.35


func qa_aim_boom_and_trolley_over_world(world_pos: Vector3) -> Dictionary:
	## Helper returning boom target angle (deg) and trolley radius (m) in Jib coordinates for any world target.
	var local_p: Vector3 = to_local(world_pos)
	var r: float = clampf(Vector2(local_p.x, local_p.z).length(), TROLLEY_MIN_R, TROLLEY_MAX_R)
	var ang_deg: float = clampf(rad_to_deg(atan2(-local_p.z, local_p.x)), -BOOM_SWING_MAX_DEG, BOOM_SWING_MAX_DEG)
	return {"angle_deg": ang_deg, "radius_m": r}
