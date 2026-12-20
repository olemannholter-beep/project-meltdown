@tool
class_name SovietForklift3D
extends RigidBody3D

## Playable 1984 Balkancar DV 1792 Soviet Diesel Forklift (3.5t / 1.25m tines).
## Built on Jolt Physics 3D with:
##   - 4-wheel raycast suspension + authentic rear-wheel Ackermann steering
##   - Genuine 2-joint Jolt mast & fork carriage (Chassis -> MastTiltBody -> ForkCarriageBody)
##     using Generic6DOFJoint3D active motors and analytical beveled BoxShape3D fork tines
##     (100% physical contact & friction; ZERO fake crate reparenting or magnetic attach!)
##   - Poly Haven API CC0 PBR + weathered Soviet enamel/metal shaders + flush stamped plaques
##   - SubViewport TEXTURE_FILTER_NEAREST analog dash gauges + pointer-dragged 3D hydraulic levers
##   - 48 kHz mono spatial audio rig gated against headless/Dummy drivers + zero-leak cleanup.

const PATH_FORKLIFT_GLB: String = "res://assets/models/vehicles/balkancar_dv1792_forklift.glb"
const PATH_VEHICLE_SHADER: String = "res://modules/vehicles/shaders/balkancar_vehicle_pbr.gdshader"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const PATH_PLATE2_DIFF: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_diff_2k.png"
const PATH_PLATE2_NOR: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_PLATE2_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"

const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"

const PATH_RUST3_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_diff_2k.png"
const PATH_RUST3_NOR: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_nor_gl_2k.png"
const PATH_RUST3_ARM: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_arm_2k.png"

const PATH_RUST_COARSE_DIFF: String = "res://assets/materials/polyhaven/rust_coarse_01/rust_coarse_01_diff_1k.png"
const PATH_RUST_COARSE_NOR: String = "res://assets/materials/polyhaven/rust_coarse_01/rust_coarse_01_nor_gl_1k.png"
const PATH_RUST_COARSE_ARM: String = "res://assets/materials/polyhaven/rust_coarse_01/rust_coarse_01_arm_1k.png"

const PATH_GRATE_DIFF: String = "res://assets/materials/polyhaven/metal_grate_rusty/metal_grate_rusty_diff_2k.png"
const PATH_GRATE_NOR: String = "res://assets/materials/polyhaven/metal_grate_rusty/metal_grate_rusty_nor_gl_2k.png"
const PATH_GRATE_ARM: String = "res://assets/materials/polyhaven/metal_grate_rusty/metal_grate_rusty_arm_2k.png"

const PATH_PLATE_DIFF: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_diff_2k.png"
const PATH_PLATE_NOR: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_nor_gl_2k.png"
const PATH_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_arm_2k.png"

const PATH_RUBBER_DIFF: String = "res://assets/materials/polyhaven/rubber_tiles/rubber_tiles_diff_2k.png"
const PATH_RUBBER_NOR: String = "res://assets/materials/polyhaven/rubber_tiles/rubber_tiles_nor_gl_2k.png"
const PATH_RUBBER_ARM: String = "res://assets/materials/polyhaven/rubber_tiles/rubber_tiles_arm_2k.png"

const PATH_BROWN_LEATHER_DIFF: String = "res://assets/materials/polyhaven/brown_leather/brown_leather_diff_1k.png"
const PATH_BROWN_LEATHER_NOR: String = "res://assets/materials/polyhaven/brown_leather/brown_leather_nor_gl_1k.png"
const PATH_BROWN_LEATHER_ARM: String = "res://assets/materials/polyhaven/brown_leather/brown_leather_arm_1k.png"

# Physics & Wheel Suspension Constants (3,800 kg total: 2,760 chassis + 520 mast + 520 carriage)
const CHASSIS_BODY_MASS_KG: float = 2760.0
const MAST_BODY_MASS_KG: float = 520.0
const CARRIAGE_BODY_MASS_KG: float = 520.0

const FRONT_WHEEL_RADIUS: float = 0.395
const REAR_WHEEL_RADIUS: float = 0.305
const WHEEL_RADII: Array[float] = [FRONT_WHEEL_RADIUS, FRONT_WHEEL_RADIUS, REAR_WHEEL_RADIUS, REAR_WHEEL_RADIUS]
const WHEEL_HARDPOINTS: Array[Vector3] = [
	Vector3(-0.59, 0.445, -0.78),
	Vector3(0.59, 0.445, -0.78),
	Vector3(-0.53, 0.355, 0.92),
	Vector3(0.53, 0.355, 0.92),
]
const SUSP_REST_LEN: float = 0.110
const SUSP_MAX_TRAVEL: float = 0.145
const SPRING_K: float = 195000.0
const DAMP_COMPRESS: float = 34000.0
const DAMP_REBOUND: float = 30000.0
const ANTI_ROLL_FRONT: float = 34000.0
const ANTI_ROLL_REAR: float = 26000.0

const TIRE_MU: float = 1.28
const CORNERING_STIFFNESS: float = 24000.0
const MAX_DRIVE_FORCE: float = 14800.0
const SERVICE_BRAKE_FORCE: float = 22500.0
const HANDBRAKE_FORCE: float = 18500.0
const MAX_FORWARD_SPEED_MPS: float = 5.4
const MAX_REVERSE_SPEED_MPS: float = 3.8
const MAX_REAR_STEER_DEG: float = 40.0

# Mast Geometry & Limits (MastOuterPivot sits at (0.0, 0.36, -0.96); ForkCarriage mesh at Y=-0.325 -> rest tine bottom 0.035m)
const MAST_PIVOT_LOCAL: Vector3 = Vector3(0.0, 0.36, -0.96)
const CARRIAGE_MESH_OFFSET_Y: float = -0.325
const LIFT_MIN_M: float = 0.0
const LIFT_MAX_M: float = 2.815
const LIFT_SPEED_MPS: float = 0.72
# Tilt convention: negative = tilted BACK toward cab (-6 deg cradle); positive = tilted FORWARD toward floor (+10 deg dump)
const TILT_BACK_MIN_DEG: float = -6.0
const TILT_FWD_MAX_DEG: float = 10.0
const TILT_SPEED_DPS: float = 11.5

# Cockpit Camera & Interaction Ranges
const COCKPIT_EYE_LOCAL: Vector3 = Vector3(0.0, 1.91, 0.08)
const COCKPIT_MOUSE_SENS: float = 0.0023
const COCKPIT_YAW_LIMIT_DEG: float = 135.0
const COCKPIT_PITCH_MIN_DEG: float = -58.0
const COCKPIT_PITCH_MAX_DEG: float = 42.0
const COCKPIT_DEFAULT_PITCH_RAD: float = -0.34
const COCKPIT_BASE_FOV: float = 80.0
const COCKPIT_PEEK_FOV: float = 64.0
const FORK_SIGHT_FOV: float = 70.0
const EXTERIOR_CHASE_FOV: float = 68.0
const ENTER_INTERACT_RANGE_M: float = 3.4
const LEVER_INTERACT_RANGE_M: float = 2.2
const LEVER_DRAG_MIN_PX: float = 7.0

enum CameraMode {
	CAB_FIRST_PERSON = 0,
	FORK_SIGHT = 1,
	EXTERIOR_CHASE = 2,
}

const IDLE_RPM: float = 680.0
const MAX_RPM: float = 2450.0
const CRANK_DURATION_SEC: float = 0.85
const FUEL_CAPACITY_L: float = 40.0
const FUEL_IDLE_LPS: float = 0.009
const FUEL_DRIVE_LPS: float = 0.055
const FUEL_HYD_LPS: float = 0.030

var _player: TurbineHallPlayerController = null
var _inventory_ctrl: PlayerInventoryController3D = null
var _is_driven: bool = false
var _input_blocked: bool = false
var _park_pose_xf: Transform3D = Transform3D.IDENTITY
var _park_pose_saved: bool = false

# Visual & CAD Hierarchy
var _visual_root: Node3D = null
var _chassis_root: Node3D = null
var _mast_visual: Node3D = null
var _mast_inner_stage: Node3D = null
var _carriage_visual: Node3D = null
var _steer_wheel_node: Node3D = null
var _steer_wheel_base_basis: Basis = Basis.IDENTITY
var _lever_lift_node: Node3D = null
var _lever_tilt_node: Node3D = null
var _handbrake_node: Node3D = null
var _beacon_rotor: Node3D = null
var _fuel_cap_pivot: Node3D = null
var _tween_fuel_cap: Tween = null
var _wheel_nodes: Array[Node3D] = [null, null, null, null]
var _wheel_spin_nodes: Array[Node3D] = [null, null, null, null]
var _wheel_spin_rad: Array[float] = [0.0, 0.0, 0.0, 0.0]

# Jolt Mast & Carriage Physics Bodies
var _mast_body: RigidBody3D = null
var _carriage_body: RigidBody3D = null
var _mast_tilt_joint: Generic6DOFJoint3D = null
var _fork_lift_joint: Generic6DOFJoint3D = null

# Lighting, Gauge Viewports & Needles
var _headlight_spots: Array[SpotLight3D] = []
var _fork_work_spot: SpotLight3D = null
var _rear_work_spot: SpotLight3D = null
var _beacon_spot: SpotLight3D = null
var _beacon_omni: OmniLight3D = null
var _headlights_on: bool = true
var _beacon_on: bool = true
var _beacon_angle_rad: float = 0.0
var _exhaust_particles: GPUParticles3D = null

var _gauge_viewports: Array[SubViewport] = []
var _gauge_needles: Array[Node3D] = []
var _gauge_textures: Array[ViewportTexture] = []

# Cockpit Rig & Interactables
var _head_rig: Node3D = null
var _cockpit_cam: Camera3D = null
var _cockpit_listener: AudioListener3D = null
var _head_yaw_rad: float = 0.0
var _head_pitch_rad: float = COCKPIT_DEFAULT_PITCH_RAD
var _camera_mode: int = CameraMode.CAB_FIRST_PERSON
var _peek_active: bool = false
var _qa_peek_side: float = 0.0
var _cam_pos_cur: Vector3 = COCKPIT_EYE_LOCAL
var _cam_roll_cur: float = 0.0
var _interactables: Dictionary = {} # RID -> String tag
var _enter_cab_col: CollisionShape3D = null
var _fuel_cap_col: CollisionShape3D = null
var _cockpit_control_cols: Array[CollisionShape3D] = []
var _active_drag_tag: String = ""
var _drag_accum_px: float = 0.0
var _drag_val_norm: float = 0.0
var _hover_tag: String = ""

# Mechanical & Hydraulic State
var _ignition_on: bool = false
var _cranking: bool = false
var _crank_timer: float = 0.0
var _drive_force_smooth: float = 0.0
var _engine_running: bool = false
var _fuel_liters: float = 26.0
var _fuel_cap_open: bool = false
var _rpm: float = 0.0
var _speed_mps: float = 0.0
var _steer_norm: float = 0.0
var _handbrake_latched: bool = true
var _horn_active: bool = false
var _reversing: bool = false

var _mast_lift_target_m: float = 0.0
var _mast_lift_cur_m: float = 0.0
var _mast_tilt_target_deg: float = 0.0
var _mast_tilt_cur_deg: float = 0.0
var _hyd_active_prev: bool = false
var _chain_sfx_accum: float = 0.0

var _wheel_grounded: Array[bool] = [false, false, false, false]
var _wheel_comp: Array[float] = [0.06, 0.06, 0.06, 0.06]
var _prev_comp: Array[float] = [0.06, 0.06, 0.06, 0.06]
var _wheel_contact_pos: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]

# QA Override Inputs
var _qa_override_active: bool = false
var _qa_throttle: float = 0.0
var _qa_reverse: float = 0.0
var _qa_steer: float = 0.0
var _qa_brake: bool = false
var _qa_lift_in: float = 0.0
var _qa_tilt_in: float = 0.0

# Audio & Material Caches
var _audio_rig: SovietForkliftAudioRig3D = null
var _mats_cache: Dictionary = {}
var _headlight_lens_mat: StandardMaterial3D = null
var _beacon_dome_mat: StandardMaterial3D = null
var _fuel_warn_lamp_mat: StandardMaterial3D = null
var _proxy_count: int = 0


func _ready() -> void:
	name = "SovietForklift3D"
	mass = CHASSIS_BODY_MASS_KG
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0.0, 0.42, 0.56)
	linear_damp = 0.08
	angular_damp = 0.38
	can_sleep = false
	continuous_cd = true
	collision_layer = 1
	collision_mask = 1

	if not is_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		add_to_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES)

	var chassis_pm: PhysicsMaterial = PhysicsMaterial.new()
	chassis_pm.friction = 0.65
	chassis_pm.bounce = 0.0
	physics_material_override = chassis_pm

	_init_pbr_materials()
	_fuel_liters = clampf(GameState.forklift_fuel_liters, 0.0, FUEL_CAPACITY_L)
	_build_analytical_chassis_colliders()
	_build_visual_assembly()

	if not Engine.is_editor_hint():
		_build_jolt_mast_and_carriage()
		_build_cockpit_camera_rig()
		_build_gauges_and_lights()
		_build_interactable_proxies()
		_audio_rig = SovietForkliftAudioRig3D.new()
		_audio_rig.name = "SovietForkliftAudioRig3D"
		add_child(_audio_rig)
		_park_pose_xf = transform
		_park_pose_saved = true
		_update_lights_visuals()


func _exit_tree() -> void:
	_is_driven = false
	_qa_override_active = false
	_active_drag_tag = ""
	if _tween_fuel_cap != null and _tween_fuel_cap.is_valid():
		_tween_fuel_cap.kill()
	_tween_fuel_cap = null
	_fuel_cap_pivot = null
	_fuel_cap_col = null
	if is_instance_valid(_carriage_body):
		if _carriage_body.body_entered.is_connected(_on_carriage_body_entered):
			_carriage_body.body_entered.disconnect(_on_carriage_body_entered)
	for vp: SubViewport in _gauge_viewports:
		if is_instance_valid(vp):
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_gauge_viewports.clear()
	_gauge_needles.clear()
	_gauge_textures.clear()
	_interactables.clear()
	_enter_cab_col = null
	_fuel_cap_col = null
	_cockpit_control_cols.clear()
	_headlight_spots.clear()
	_fork_work_spot = null
	_rear_work_spot = null
	_beacon_spot = null
	_beacon_omni = null
	for k: Variant in _mats_cache.keys():
		var mv: Variant = _mats_cache[k]
		if mv is StandardMaterial3D:
			var sm: StandardMaterial3D = mv as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
			sm.metallic_texture = null
			sm.emission_texture = null
		elif mv is ShaderMaterial:
			var sh: ShaderMaterial = mv as ShaderMaterial
			sh.set_shader_parameter("albedo_tex", null)
			sh.set_shader_parameter("normal_tex", null)
			sh.set_shader_parameter("arm_tex", null)
			sh.set_shader_parameter("rust_albedo_tex", null)
			sh.set_shader_parameter("rust_normal_tex", null)
			sh.set_shader_parameter("rust_arm_tex", null)
	_mats_cache.clear()
	_headlight_lens_mat = null
	_beacon_dome_mat = null
	_fuel_warn_lamp_mat = null
	_player = null
	_inventory_ctrl = null
	_audio_rig = null
	_mast_body = null
	_carriage_body = null
	_mast_tilt_joint = null
	_fork_lift_joint = null
	_cockpit_cam = null
	_cockpit_listener = null
	if is_instance_valid(_exhaust_particles):
		_exhaust_particles.emitting = false
		_exhaust_particles.draw_pass_1 = null
		_exhaust_particles.process_material = null
	_exhaust_particles = null


func setup_world_refs(player: TurbineHallPlayerController, inv_ctrl: PlayerInventoryController3D) -> void:
	_player = player
	_inventory_ctrl = inv_ctrl


func set_input_blocked(blocked: bool) -> void:
	_input_blocked = blocked
	if blocked:
		_horn_active = false
		_active_drag_tag = ""
		_peek_active = false
	elif _is_driven and not GameState.qa_smoke_mode and DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func is_driven() -> bool:
	return _is_driven


func is_dragging() -> bool:
	return _active_drag_tag != ""


func cancel_drag() -> void:
	_active_drag_tag = ""
	_drag_accum_px = 0.0


func get_proxy_count() -> int:
	return _proxy_count


func get_fork_carriage_body() -> RigidBody3D:
	return _carriage_body


func get_mast_tilt_body() -> RigidBody3D:
	return _mast_body


func get_cockpit_camera() -> Camera3D:
	return _cockpit_cam


func get_cockpit_hover_prompt() -> String:
	if _hover_tag == "lever_lift":
		return "[DRAG] HYDRAULIC LIFT LEVER (Q/Z)"
	if _hover_tag == "lever_tilt":
		return "[DRAG] MAST TILT LEVER (R/F)"
	if _hover_tag == "handbrake":
		return "[CLICK] PARKING BRAKE (SPACE)"
	if _hover_tag == "horn":
		return "[HOLD] SIGNAL HORN (H)"
	return ""


func get_fork_tip_world_position() -> Vector3:
	if is_instance_valid(_carriage_body):
		return _carriage_body.global_transform * Vector3(0.0, CARRIAGE_MESH_OFFSET_Y + 0.03, -1.62)
	return global_transform * Vector3(0.0, 0.05, -2.58)


func get_fork_blade_world_center() -> Vector3:
	if is_instance_valid(_carriage_body):
		return _carriage_body.global_transform * Vector3(0.0, CARRIAGE_MESH_OFFSET_Y + 0.03, -0.92)
	return global_transform * Vector3(0.0, 0.05, -1.88)


func reset_to_charging_bay() -> void:
	if not _park_pose_saved:
		return
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	transform = _park_pose_xf
	_mast_lift_target_m = 0.0
	_mast_lift_cur_m = 0.0
	_mast_tilt_target_deg = 0.0
	_mast_tilt_cur_deg = 0.0
	_handbrake_latched = true
	_sync_mast_bodies_to_pose(0.0, 0.0)


func enter_vehicle(player: TurbineHallPlayerController) -> void:
	if _is_driven or player == null:
		return
	_player = player
	_is_driven = true
	_input_blocked = false
	_camera_mode = CameraMode.CAB_FIRST_PERSON
	_peek_active = false
	_qa_peek_side = 0.0
	_head_yaw_rad = 0.0
	_head_pitch_rad = COCKPIT_DEFAULT_PITCH_RAD
	_cam_pos_cur = COCKPIT_EYE_LOCAL
	_cam_roll_cur = 0.0
	_sync_interact_proxies_state()
	_update_cockpit_camera(1.0, true)
	if _cockpit_cam != null:
		_cockpit_cam.current = true
	if _cockpit_listener != null:
		_cockpit_listener.current = true

	_player.set_vehicle_mode(true)
	if _inventory_ctrl != null:
		_inventory_ctrl.set_vehicle_stowed(true)

	# Auto-crank diesel engine on boarding if not running
	if not _engine_running and not _cranking:
		_ignition_on = true
		_cranking = true
		_crank_timer = 0.0
		if _audio_rig != null:
			if _fuel_liters > 0.001:
				_audio_rig.play_engine_start()
			else:
				_audio_rig.play_dry_crank()

	if not GameState.qa_smoke_mode and DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func exit_vehicle() -> bool:
	if not _is_driven or _player == null:
		return false
	if absf(_speed_mps) > 2.4:
		_handbrake_latched = true
		return false

	_handbrake_latched = true
	_horn_active = false
	_active_drag_tag = ""
	_peek_active = false
	_qa_peek_side = 0.0
	_camera_mode = CameraMode.CAB_FIRST_PERSON
	_cam_pos_cur = COCKPIT_EYE_LOCAL
	_cam_roll_cur = 0.0
	_is_driven = false
	_input_blocked = false
	_sync_interact_proxies_state()
	if is_instance_valid(_cockpit_listener):
		_cockpit_listener.clear_current()

	var exit_pos: Vector3 = _find_safe_exit_position()
	_player.global_position = exit_pos
	_player.orient_toward(global_position + Vector3(0.0, 0.95, 0.0))
	_player.set_vehicle_mode(false)
	if _inventory_ctrl != null:
		_inventory_ctrl.set_vehicle_stowed(false)
	return true


func exit_vehicle_for_warp() -> void:
	if not _is_driven or _player == null:
		return
	_handbrake_latched = true
	_horn_active = false
	_active_drag_tag = ""
	_peek_active = false
	_qa_peek_side = 0.0
	_camera_mode = CameraMode.CAB_FIRST_PERSON
	_cam_pos_cur = COCKPIT_EYE_LOCAL
	_cam_roll_cur = 0.0
	_is_driven = false
	_input_blocked = false
	_sync_interact_proxies_state()
	if is_instance_valid(_cockpit_listener):
		_cockpit_listener.clear_current()
	_player.set_vehicle_mode(false)
	if _inventory_ctrl != null:
		_inventory_ctrl.set_vehicle_stowed(false)


func qa_set_inputs(
	override_on: bool,
	throttle: float = 0.0,
	reverse: float = 0.0,
	steer: float = 0.0,
	brake: bool = false,
	lift_in: float = 0.0,
	tilt_in: float = 0.0
) -> void:
	_qa_override_active = override_on
	_qa_throttle = clampf(throttle, 0.0, 1.0)
	_qa_reverse = clampf(reverse, 0.0, 1.0)
	_qa_steer = clampf(steer, -1.0, 1.0)
	_qa_brake = brake
	_qa_lift_in = clampf(lift_in, -1.0, 1.0)
	_qa_tilt_in = clampf(tilt_in, -1.0, 1.0)
	if override_on:
		_ignition_on = true
		_engine_running = (_fuel_liters > 0.001)
		_cranking = (_fuel_liters <= 0.001) and (throttle > 0.05 or reverse > 0.05)
		if not brake and (throttle > 0.05 or reverse > 0.05):
			_handbrake_latched = false


func get_fuel_liters() -> float:
	return _fuel_liters


func get_fuel_capacity() -> float:
	return FUEL_CAPACITY_L


func get_fuel_fraction() -> float:
	return clampf(_fuel_liters / FUEL_CAPACITY_L, 0.0, 1.0)


func set_fuel_liters(liters: float) -> void:
	_fuel_liters = clampf(liters, 0.0, FUEL_CAPACITY_L)
	if _fuel_liters <= 0.001:
		_fuel_liters = 0.0
		_engine_running = false
	GameState.set_vehicle_fuel("forklift_dv1792", _fuel_liters, FUEL_CAPACITY_L)


func add_fuel(amount_l: float) -> float:
	if amount_l <= 0.0:
		return 0.0
	var room: float = maxf(0.0, FUEL_CAPACITY_L - _fuel_liters)
	var added: float = minf(amount_l, room)
	if added > 0.0:
		set_fuel_liters(_fuel_liters + added)
	return added


func is_fuel_cap_open() -> bool:
	return _fuel_cap_open


func set_fuel_cap_open(open_on: bool, immediate: bool = false) -> void:
	if _fuel_cap_open == open_on and not immediate:
		return
	_fuel_cap_open = open_on
	if _tween_fuel_cap != null and _tween_fuel_cap.is_valid():
		_tween_fuel_cap.kill()
	_tween_fuel_cap = null
	var tgt_pos: Vector3 = Vector3(-0.662, 0.750, 0.705) if open_on else Vector3(-0.642, 0.808, 0.68)
	var tgt_rot: Vector3 = Vector3(0.0, 0.0, 62.0) if open_on else Vector3(0.0, 0.0, 0.0)
	if immediate:
		if is_instance_valid(_fuel_cap_pivot):
			_fuel_cap_pivot.position = tgt_pos
			_fuel_cap_pivot.rotation_degrees = tgt_rot
	else:
		_tween_fuel_cap = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if is_instance_valid(_fuel_cap_pivot):
			_tween_fuel_cap.tween_property(_fuel_cap_pivot, "position", tgt_pos, 0.24)
			_tween_fuel_cap.tween_property(_fuel_cap_pivot, "rotation_degrees", tgt_rot, 0.24)
		if _audio_rig != null:
			_audio_rig.play_fuel_cap_clink()


func toggle_fuel_cap() -> void:
	set_fuel_cap_open(not _fuel_cap_open, false)


func get_fuel_cap_world_position() -> Vector3:
	if is_instance_valid(_fuel_cap_col):
		return _fuel_cap_col.global_position
	return global_transform * Vector3(-0.665, 0.79, 0.68)


func qa_get_fuel_gauge_state() -> Dictionary:
	var deg: float = 125.0
	if _gauge_needles.size() >= 4 and is_instance_valid(_gauge_needles[3]):
		deg = _gauge_needles[3].rotation_degrees.y
	return {
		"fuel_liters": _fuel_liters,
		"fuel_capacity": FUEL_CAPACITY_L,
		"needle_deg": deg,
		"low_fuel_lamp": (_ignition_on and _fuel_liters < FUEL_CAPACITY_L * 0.15),
		"cap_open": _fuel_cap_open,
	}


func qa_set_mast_targets(lift_m: float, tilt_deg: float, immediate: bool = false) -> void:
	_mast_lift_target_m = clampf(lift_m, LIFT_MIN_M, LIFT_MAX_M)
	_mast_tilt_target_deg = clampf(tilt_deg, TILT_BACK_MIN_DEG, TILT_FWD_MAX_DEG)
	if immediate:
		_mast_lift_cur_m = _mast_lift_target_m
		_mast_tilt_cur_deg = _mast_tilt_target_deg
		_sync_mast_bodies_to_pose(_mast_lift_cur_m, _mast_tilt_cur_deg)


func qa_set_visual_pose(lift_m: float, tilt_deg: float, steer_norm: float, headlights_on: bool, beacon_on: bool) -> void:
	_mast_lift_target_m = clampf(lift_m, LIFT_MIN_M, LIFT_MAX_M)
	_mast_lift_cur_m = _mast_lift_target_m
	_mast_tilt_target_deg = clampf(tilt_deg, TILT_BACK_MIN_DEG, TILT_FWD_MAX_DEG)
	_mast_tilt_cur_deg = _mast_tilt_target_deg
	_steer_norm = clampf(steer_norm, -1.0, 1.0)
	_headlights_on = headlights_on
	_beacon_on = beacon_on
	_ignition_on = true
	_engine_running = true
	_rpm = 1150.0
	_sync_mast_bodies_to_pose(_mast_lift_cur_m, _mast_tilt_cur_deg)
	_update_lights_visuals()
	_update_visual_rig(0.016)
	_update_cockpit_camera(1.0, true)


func qa_set_camera_view(mode: int, peek_active: bool = false, peek_side: float = -1.0, yaw_deg: float = 0.0, pitch_deg: float = -19.5) -> void:
	_camera_mode = posmod(mode, 3)
	_peek_active = peek_active and (_camera_mode == CameraMode.CAB_FIRST_PERSON)
	_qa_peek_side = clampf(peek_side, -1.0, 1.0)
	_head_yaw_rad = deg_to_rad(clampf(yaw_deg, -COCKPIT_YAW_LIMIT_DEG, COCKPIT_YAW_LIMIT_DEG))
	_head_pitch_rad = deg_to_rad(clampf(pitch_deg, COCKPIT_PITCH_MIN_DEG, COCKPIT_PITCH_MAX_DEG))
	_update_cockpit_camera(1.0, true)


func qa_get_state() -> Dictionary:
	var grounded_cnt: int = 0
	for g: bool in _wheel_grounded:
		if g:
			grounded_cnt += 1
	return {
		"is_driven": _is_driven,
		"engine_running": _engine_running,
		"speed_mps": _speed_mps,
		"rpm": _rpm,
		"steer_norm": _steer_norm,
		"lift_m": _mast_lift_cur_m,
		"lift_target_m": _mast_lift_target_m,
		"tilt_deg": _mast_tilt_cur_deg,
		"tilt_target_deg": _mast_tilt_target_deg,
		"grounded_wheels": grounded_cnt,
		"upright_dot": global_transform.basis.y.dot(Vector3.UP),
		"headlights_on": _headlights_on,
		"beacon_on": _beacon_on,
		"fuel_liters": _fuel_liters,
		"fuel_capacity": FUEL_CAPACITY_L,
		"fuel_cap_open": _fuel_cap_open,
		"low_fuel_warning": (_ignition_on and _fuel_liters < FUEL_CAPACITY_L * 0.15),
		"global_position": global_position,
		"fork_tip_world": get_fork_tip_world_position(),
		"proxy_count": _proxy_count,
		"camera_mode": _camera_mode,
		"peek_active": _peek_active,
	}


func _make_polyhaven_obj_std(
	col: Color,
	met: float,
	rgh: float,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	tri_scale: Vector3,
	n_scale: float = 1.0,
	disable_spec: bool = false
) -> StandardMaterial3D:
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.albedo_color = col
	sm.metallic = met
	sm.roughness = rgh
	sm.uv1_triplanar = true
	sm.uv1_world_triplanar = false
	sm.uv1_scale = tri_scale
	if disable_spec:
		sm.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if ResourceLoader.exists(p_diff):
		sm.albedo_texture = load(p_diff) as Texture2D
	if ResourceLoader.exists(p_nor):
		sm.normal_enabled = true
		sm.normal_texture = load(p_nor) as Texture2D
		sm.normal_scale = n_scale
	if ResourceLoader.exists(p_arm):
		var t_arm: Texture2D = load(p_arm) as Texture2D
		if t_arm != null:
			sm.ao_enabled = true
			sm.ao_texture = t_arm
			sm.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			sm.roughness_texture = t_arm
			sm.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
			if met > 0.05:
				sm.metallic_texture = t_arm
				sm.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	return sm


func _make_vehicle_shader_mat(
	sh_veh: Shader,
	enamel_col: Color,
	base_rgh: float,
	base_met: float,
	wear_amt: float,
	uv_sc: float,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	r_diff: Texture2D,
	r_nor: Texture2D,
	r_arm: Texture2D
) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = sh_veh
	mat.set_shader_parameter("enamel_color", enamel_col)
	mat.set_shader_parameter("base_roughness", base_rgh)
	mat.set_shader_parameter("base_metallic", base_met)
	mat.set_shader_parameter("wear_amount", wear_amt)
	mat.set_shader_parameter("uv_scale", uv_sc)
	mat.set_shader_parameter("normal_strength", 1.15)
	mat.set_shader_parameter("lower_grime_y", 0.48)
	if ResourceLoader.exists(p_diff):
		mat.set_shader_parameter("albedo_tex", load(p_diff) as Texture2D)
	if ResourceLoader.exists(p_nor):
		mat.set_shader_parameter("normal_tex", load(p_nor) as Texture2D)
	if ResourceLoader.exists(p_arm):
		mat.set_shader_parameter("arm_tex", load(p_arm) as Texture2D)
	if r_diff != null:
		mat.set_shader_parameter("rust_albedo_tex", r_diff)
	if r_nor != null:
		mat.set_shader_parameter("rust_normal_tex", r_nor)
	if r_arm != null:
		mat.set_shader_parameter("rust_arm_tex", r_arm)
	return mat


func _init_pbr_materials() -> void:
	var sh_veh: Shader = load(PATH_VEHICLE_SHADER) as Shader if ResourceLoader.exists(PATH_VEHICLE_SHADER) else null
	var rc_diff: Texture2D = load(PATH_RUST_COARSE_DIFF) as Texture2D if ResourceLoader.exists(PATH_RUST_COARSE_DIFF) else null
	var rc_nor: Texture2D = load(PATH_RUST_COARSE_NOR) as Texture2D if ResourceLoader.exists(PATH_RUST_COARSE_NOR) else null
	var rc_arm: Texture2D = load(PATH_RUST_COARSE_ARM) as Texture2D if ResourceLoader.exists(PATH_RUST_COARSE_ARM) else null

	if sh_veh != null and rc_diff != null:
		_mats_cache["ochre_yellow"] = _make_vehicle_shader_mat(
			sh_veh, Color("#c98e1e"), 0.44, 0.18, 0.40, 1.35,
			PATH_PLATE2_DIFF, PATH_PLATE2_NOR, PATH_PLATE2_ARM, rc_diff, rc_nor, rc_arm
		)
		_mats_cache["olive_steel"] = _make_vehicle_shader_mat(
			sh_veh, Color("#26382e"), 0.46, 0.24, 0.38, 1.30,
			PATH_GREEN_DIFF, PATH_GREEN_NOR, PATH_GREEN_ARM, rc_diff, rc_nor, rc_arm
		)
		_mats_cache["cast_iron"] = _make_vehicle_shader_mat(
			sh_veh, Color("#222629"), 0.62, 0.72, 0.50, 1.55,
			PATH_RUST3_DIFF, PATH_RUST3_NOR, PATH_RUST3_ARM, rc_diff, rc_nor, rc_arm
		)
		var tip_mat: ShaderMaterial = _make_vehicle_shader_mat(
			sh_veh, Color("#ffb014"), 0.40, 0.14, 0.26, 1.85,
			PATH_PLATE2_DIFF, PATH_PLATE2_NOR, PATH_PLATE2_ARM, rc_diff, rc_nor, rc_arm
		)
		tip_mat.set_shader_parameter("lower_grime_y", -0.35)
		_mats_cache["fork_tip_hazard"] = tip_mat
	else:
		_mats_cache["ochre_yellow"] = _make_polyhaven_obj_std(Color("#c98e1e"), 0.18, 0.48, PATH_PLATE2_DIFF, PATH_PLATE2_NOR, PATH_PLATE2_ARM, Vector3(1.4, 1.4, 1.4))
		_mats_cache["olive_steel"] = _make_polyhaven_obj_std(Color("#26382e"), 0.24, 0.50, PATH_GREEN_DIFF, PATH_GREEN_NOR, PATH_GREEN_ARM, Vector3(1.3, 1.3, 1.3))
		_mats_cache["cast_iron"] = _make_polyhaven_obj_std(Color("#222629"), 0.72, 0.62, PATH_RUST3_DIFF, PATH_RUST3_NOR, PATH_RUST3_ARM, Vector3(1.5, 1.5, 1.5))
		_mats_cache["fork_tip_hazard"] = _make_polyhaven_obj_std(Color("#ffb014"), 0.14, 0.42, PATH_PLATE2_DIFF, PATH_PLATE2_NOR, PATH_PLATE2_ARM, Vector3(1.85, 1.85, 1.85))

	_mats_cache["fork_steel"] = _make_polyhaven_obj_std(
		Color("#9ca5ae"), 0.76, 0.44, PATH_PLATE_DIFF, PATH_PLATE_NOR, PATH_PLATE_ARM, Vector3(2.2, 2.2, 2.2), 0.75
	)

	_mats_cache["exhaust_grate"] = _make_polyhaven_obj_std(
		Color("#5a4d44"), 0.72, 0.78, PATH_GRATE_DIFF, PATH_GRATE_NOR, PATH_GRATE_ARM, Vector3(2.4, 2.4, 2.4), 1.35
	)
	_mats_cache["oiled_steel"] = _make_polyhaven_obj_std(
		Color("#7b8289"), 0.88, 0.34, PATH_PLATE_DIFF, PATH_PLATE_NOR, PATH_PLATE_ARM, Vector3(2.2, 2.2, 2.2), 0.75
	)
	_mats_cache["chrome_rod"] = _make_polyhaven_obj_std(
		Color("#cbd4dc"), 0.96, 0.14, PATH_PLATE2_DIFF, PATH_PLATE2_NOR, PATH_PLATE2_ARM, Vector3(2.4, 2.4, 2.4), 0.25
	)
	_mats_cache["tire_rubber"] = _make_polyhaven_obj_std(
		Color("#232527"), 0.04, 0.86, PATH_RUBBER_DIFF, PATH_RUBBER_NOR, PATH_RUBBER_ARM, Vector3(2.8, 2.8, 2.8), 1.05
	)
	_mats_cache["leather_seat"] = _make_polyhaven_obj_std(
		Color("#382d25"), 0.02, 0.76, PATH_BROWN_LEATHER_DIFF, PATH_BROWN_LEATHER_NOR, PATH_BROWN_LEATHER_ARM, Vector3(2.6, 2.6, 2.6), 1.05
	)
	_mats_cache["bakelite"] = _make_polyhaven_obj_std(
		Color("#18191b"), 0.08, 0.38, PATH_PLATE2_DIFF, PATH_PLATE2_NOR, PATH_PLATE2_ARM, Vector3(3.0, 3.0, 3.0), 0.35
	)
	_mats_cache["brass"] = _make_polyhaven_obj_std(
		Color("#b38934"), 0.88, 0.30, PATH_PLATE2_DIFF, PATH_PLATE2_NOR, PATH_PLATE2_ARM, Vector3(2.6, 2.6, 2.6), 0.45
	)
	_mats_cache["plaque_plate"] = _make_polyhaven_obj_std(
		Color("#151918"), 0.42, 0.72, PATH_PLATE2_DIFF, PATH_PLATE2_NOR, PATH_PLATE2_ARM, Vector3(2.2, 2.2, 2.2), 0.55, true
	)

	_headlight_lens_mat = StandardMaterial3D.new()
	_headlight_lens_mat.albedo_color = Color("#f2e4b8")
	_headlight_lens_mat.roughness = 0.14
	_headlight_lens_mat.emission_enabled = true
	_headlight_lens_mat.emission = Color("#ffd98a")
	_headlight_lens_mat.emission_energy_multiplier = 1.65
	_mats_cache["headlight_lens"] = _headlight_lens_mat

	_beacon_dome_mat = StandardMaterial3D.new()
	_beacon_dome_mat.albedo_color = Color("#ff8a12")
	_beacon_dome_mat.roughness = 0.18
	_beacon_dome_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_beacon_dome_mat.albedo_color.a = 0.84
	_beacon_dome_mat.emission_enabled = true
	_beacon_dome_mat.emission = Color("#ff7b08")
	_beacon_dome_mat.emission_energy_multiplier = 2.05
	_mats_cache["amber_beacon"] = _beacon_dome_mat

	var tail_red: StandardMaterial3D = StandardMaterial3D.new()
	tail_red.albedo_color = Color("#8f1612")
	tail_red.roughness = 0.22
	tail_red.emission_enabled = true
	tail_red.emission = Color("#ff2a2a")
	tail_red.emission_energy_multiplier = 0.45
	_mats_cache["tail_red"] = tail_red


func _build_analytical_chassis_colliders() -> void:
	# Strictly analytical Jolt proxies (zero create_trimesh_collision!), keeping Z >= -0.84 so
	# MastTiltBody (-0.96) & ForkCarriageBody move unobstructed.
	var c_main: CollisionShape3D = CollisionShape3D.new()
	c_main.name = "ChassisBodyProxy"
	var b_main: BoxShape3D = BoxShape3D.new()
	b_main.size = Vector3(1.22, 0.72, 1.78)
	c_main.shape = b_main
	c_main.position = Vector3(0.0, 0.64, 0.04)
	add_child(c_main)
	_proxy_count += 1

	var c_cw: CollisionShape3D = CollisionShape3D.new()
	c_cw.name = "CounterweightProxy"
	var b_cw: BoxShape3D = BoxShape3D.new()
	b_cw.size = Vector3(1.20, 0.70, 0.48)
	c_cw.shape = b_cw
	c_cw.position = Vector3(0.0, 0.63, 1.18)
	add_child(c_cw)
	_proxy_count += 1

	var c_rops: CollisionShape3D = CollisionShape3D.new()
	c_rops.name = "ROPSRoofProxy"
	var b_rops: BoxShape3D = BoxShape3D.new()
	b_rops.size = Vector3(1.06, 0.09, 1.14)
	c_rops.shape = b_rops
	c_rops.position = Vector3(0.0, 2.11, 0.25)
	add_child(c_rops)
	_proxy_count += 1


func _build_visual_assembly() -> void:
	if not ResourceLoader.exists(PATH_FORKLIFT_GLB):
		return
	var ps: PackedScene = load(PATH_FORKLIFT_GLB) as PackedScene
	if ps == null:
		return
	_visual_root = ps.instantiate() as Node3D
	_visual_root.name = "BalkancarCADVisuals"
	add_child(_visual_root)

	_apply_pbr_overrides_recursive(_visual_root)

	_chassis_root = _visual_root.find_child("ChassisRoot", true, false) as Node3D
	_mast_visual = _visual_root.find_child("MastOuterPivot", true, false) as Node3D
	_mast_inner_stage = _visual_root.find_child("MastInnerStage", true, false) as Node3D
	_carriage_visual = _visual_root.find_child("ForkCarriage", true, false) as Node3D
	_steer_wheel_node = _visual_root.find_child("SteeringWheel", true, false) as Node3D
	if _steer_wheel_node != null:
		_steer_wheel_base_basis = _steer_wheel_node.transform.basis
	_lever_lift_node = _visual_root.find_child("LeverLiftPivot", true, false) as Node3D
	_lever_tilt_node = _visual_root.find_child("LeverTiltPivot", true, false) as Node3D
	_handbrake_node = _visual_root.find_child("HandbrakePivot", true, false) as Node3D
	_beacon_rotor = _visual_root.find_child("BeaconRotor", true, false) as Node3D

	var wheel_names: Array[String] = ["Wheel_FL", "Wheel_FR", "Wheel_RL_Steer", "Wheel_RR_Steer"]
	var spin_names: Array[String] = ["WheelSpin_FL", "WheelSpin_FR", "WheelSpin_RL", "WheelSpin_RR"]
	for wi: int in range(4):
		_wheel_nodes[wi] = _visual_root.find_child(wheel_names[wi], true, false) as Node3D
		_wheel_spin_nodes[wi] = _visual_root.find_child(spin_names[wi], true, false) as Node3D

	_mount_stamped_plaques()
	_mount_left_fuel_filler()


func _mount_left_fuel_filler() -> void:
	if _chassis_root == null:
		return
	var mat_iron: Material = _mats_cache.get("cast_iron") as Material
	var mat_steel: Material = _mats_cache.get("oiled_steel") as Material
	var mat_brass: Material = _mats_cache.get("brass") as Material
	var mat_plaque: Material = _mats_cache.get("plaque_plate") as Material
	var mat_rubber: Material = _mats_cache.get("tire_rubber") as Material
	var kremlin_font: Font = load(PATH_KREMLIN_FONT) as Font if ResourceLoader.exists(PATH_KREMLIN_FONT) else null

	# Flush cast-iron filler housing mounted cleanly above SidePlaque_L ("БАЛКАНКАР ДВ-1792") on SideSkirtRear_L
	var collar: MeshInstance3D = MeshInstance3D.new()
	collar.name = "FuelFillerHousing"
	var cbox: BoxMesh = BoxMesh.new()
	cbox.size = Vector3(0.12, 0.095, 0.12)
	collar.mesh = cbox
	collar.material_override = mat_iron
	collar.position = Vector3(-0.585, 0.775, 0.68)
	_chassis_root.add_child(collar)

	var neck: MeshInstance3D = MeshInstance3D.new()
	neck.name = "FuelFillerNeck"
	var ncyl: CylinderMesh = CylinderMesh.new()
	ncyl.top_radius = 0.028
	ncyl.bottom_radius = 0.032
	ncyl.height = 0.075
	ncyl.radial_segments = 16
	neck.mesh = ncyl
	neck.material_override = mat_steel
	neck.position = Vector3(-0.622, 0.792, 0.68)
	neck.rotation_degrees = Vector3(0.0, 0.0, 62.0)
	_chassis_root.add_child(neck)

	# Stamped metal plaque "ТОПЛИВО • 40Л" mounted flush above the filler collar
	var ppad: MeshInstance3D = MeshInstance3D.new()
	ppad.name = "FuelFillerPlaquePad"
	var pbox: BoxMesh = BoxMesh.new()
	pbox.size = Vector3(0.012, 0.042, 0.21)
	ppad.mesh = pbox
	ppad.material_override = mat_plaque
	ppad.position = Vector3(-0.652, 0.862, 0.68)
	_chassis_root.add_child(ppad)

	var flbl: Label3D = Label3D.new()
	flbl.name = "FuelFillerPlaqueText"
	flbl.text = "ТОПЛИВО • 40Л"
	if kremlin_font != null:
		flbl.font = kremlin_font
	flbl.font_size = 24
	flbl.pixel_size = 0.0010
	flbl.shaded = true
	flbl.modulate = Color("#e6dec3")
	flbl.outline_size = 2
	flbl.outline_modulate = Color("#0c0d0c")
	flbl.position = Vector3(-0.660, 0.862, 0.68)
	flbl.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	_chassis_root.add_child(flbl)

	# Tether chain & pivoted brass screw cap
	var tether: MeshInstance3D = MeshInstance3D.new()
	tether.name = "FuelCapTether"
	var tbox: BoxMesh = BoxMesh.new()
	tbox.size = Vector3(0.006, 0.055, 0.008)
	tether.mesh = tbox
	tether.material_override = mat_rubber
	tether.position = Vector3(-0.648, 0.768, 0.718)
	tether.rotation_degrees = Vector3(-16.0, 0.0, 0.0)
	_chassis_root.add_child(tether)

	_fuel_cap_pivot = Node3D.new()
	_fuel_cap_pivot.name = "ForkliftFuelCapPivot"
	_fuel_cap_pivot.position = Vector3(-0.642, 0.808, 0.68)
	_chassis_root.add_child(_fuel_cap_pivot)

	var cap_cyl: MeshInstance3D = MeshInstance3D.new()
	cap_cyl.name = "ForkliftBrassFuelCap"
	var ccyl: CylinderMesh = CylinderMesh.new()
	ccyl.top_radius = 0.033
	ccyl.bottom_radius = 0.033
	ccyl.height = 0.022
	ccyl.radial_segments = 18
	cap_cyl.mesh = ccyl
	cap_cyl.material_override = mat_brass
	cap_cyl.rotation_degrees = Vector3(0.0, 0.0, 62.0)
	_fuel_cap_pivot.add_child(cap_cyl)

	var cap_bar: MeshInstance3D = MeshInstance3D.new()
	cap_bar.name = "ForkliftBrassCapGrip"
	var cbar: BoxMesh = BoxMesh.new()
	cbar.size = Vector3(0.012, 0.014, 0.058)
	cap_bar.mesh = cbar
	cap_bar.material_override = mat_brass
	cap_bar.position = Vector3(-0.011, 0.006, 0.0)
	cap_bar.rotation_degrees = Vector3(0.0, 0.0, 62.0)
	_fuel_cap_pivot.add_child(cap_bar)


func _apply_pbr_overrides_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var sc: int = mi.mesh.get_surface_count()
			for si: int in range(sc):
				var smat: Material = mi.get_active_material(si)
				if smat == null:
					continue
				var mname: String = smat.resource_name.to_lower()
				for key_v: Variant in _mats_cache.keys():
					var key: String = str(key_v)
					if key in mname:
						mi.set_surface_override_material(si, _mats_cache[key] as Material)
						break
	for ch: Node in node.get_children():
		_apply_pbr_overrides_recursive(ch)


func _mount_stamped_plaques() -> void:
	if _chassis_root == null:
		return
	var kremlin_font: Font = load(PATH_KREMLIN_FONT) as Font if ResourceLoader.exists(PATH_KREMLIN_FONT) else null
	for sx: float in [-1.0, 1.0]:
		var stag: String = "L" if sx < 0.0 else "R"
		var lbl: Label3D = Label3D.new()
		lbl.name = "SidePlaqueText_%s" % stag
		lbl.text = "БАЛКАНКАР ДВ-1792\n3.5Т  •  СЕКТОР 84"
		if kremlin_font != null:
			lbl.font = kremlin_font
		lbl.font_size = 38
		lbl.pixel_size = 0.00115
		lbl.shaded = true
		lbl.modulate = Color("#e6dec3")
		lbl.outline_size = 2
		lbl.outline_modulate = Color("#0c0d0c")
		lbl.position = Vector3(sx * 0.664, 0.62, 0.42)
		lbl.rotation_degrees = Vector3(0.0, 90.0 if sx > 0.0 else -90.0, 0.0)
		_chassis_root.add_child(lbl)

	var r_lbl: Label3D = Label3D.new()
	r_lbl.name = "RearPlaqueText"
	r_lbl.text = "БАЛКАНКАР ДВ-1792"
	if kremlin_font != null:
		r_lbl.font = kremlin_font
	r_lbl.font_size = 40
	r_lbl.pixel_size = 0.0012
	r_lbl.shaded = true
	r_lbl.modulate = Color("#e6dec3")
	r_lbl.outline_size = 2
	r_lbl.outline_modulate = Color("#0c0d0c")
	r_lbl.position = Vector3(0.0, 0.78, 1.416)
	_chassis_root.add_child(r_lbl)

	# Diegetic 3D operator keybind plaque mounted flush under front ROPS header
	var mat_plaque: Material = _mats_cache.get("plaque_plate") as Material
	var cab_pad: MeshInstance3D = MeshInstance3D.new()
	cab_pad.name = "CabControlsPlaquePad"
	var cpad_box: BoxMesh = BoxMesh.new()
	cpad_box.size = Vector3(0.70, 0.046, 0.012)
	cab_pad.mesh = cpad_box
	cab_pad.material_override = mat_plaque
	cab_pad.position = Vector3(0.0, 2.056, -0.236)
	cab_pad.rotation_degrees = Vector3(22.0, 0.0, 0.0)
	_chassis_root.add_child(cab_pad)

	var cab_lbl: Label3D = Label3D.new()
	cab_lbl.name = "CabControlsPlaqueText"
	cab_lbl.text = "WASD DRIVE • Q-Z LIFT • R-F TILT • RMB PEEK • V VIEW • L LIGHTS • E EXIT"
	if kremlin_font != null:
		cab_lbl.font = kremlin_font
	cab_lbl.font_size = 18
	cab_lbl.pixel_size = 0.00084
	cab_lbl.shaded = true
	cab_lbl.modulate = Color("#e6dec3")
	cab_lbl.outline_size = 2
	cab_lbl.outline_modulate = Color("#0c0d0c")
	cab_lbl.position = Vector3(0.0, 2.053, -0.2286)
	cab_lbl.rotation_degrees = Vector3(22.0, 0.0, 0.0)
	_chassis_root.add_child(cab_lbl)


func _build_jolt_mast_and_carriage() -> void:
	# 1. RigidBody3D for Tilting Mast Outer Assembly
	_mast_body = RigidBody3D.new()
	_mast_body.name = "MastTiltBody"
	_mast_body.top_level = true
	_mast_body.mass = MAST_BODY_MASS_KG
	_mast_body.continuous_cd = true
	_mast_body.can_sleep = false
	_mast_body.collision_layer = 1
	_mast_body.collision_mask = 1
	add_child(_mast_body)
	_mast_body.global_transform = global_transform * Transform3D(Basis.IDENTITY, MAST_PIVOT_LOCAL)

	# Analytical Mast Channel & Cross-Tie Proxies (strictly behind carriage Z <= -0.10)
	for sx: float in [-1.0, 1.0]:
		var mc: CollisionShape3D = CollisionShape3D.new()
		mc.name = "MastChannelProxy_%s" % ("L" if sx < 0.0 else "R")
		var mb: BoxShape3D = BoxShape3D.new()
		mb.size = Vector3(0.11, 2.04, 0.12)
		mc.shape = mb
		mc.position = Vector3(sx * 0.41, 1.06, 0.02)
		_mast_body.add_child(mc)
		_proxy_count += 1

	# Reparent CAD MastOuterPivot visual inside MastTiltBody so tilt tracks Jolt body 1:1
	if is_instance_valid(_mast_visual):
		if _mast_visual.get_parent() != null:
			_mast_visual.get_parent().remove_child(_mast_visual)
		_mast_visual.position = Vector3.ZERO
		_mast_visual.rotation = Vector3.ZERO
		_mast_body.add_child(_mast_visual)

	# Generic6DOFJoint3D connecting Chassis (A) -> MastTiltBody (B) with X-axis tilt motor
	_mast_tilt_joint = Generic6DOFJoint3D.new()
	_mast_tilt_joint.name = "MastTiltJoint"
	_mast_tilt_joint.position = MAST_PIVOT_LOCAL
	add_child(_mast_tilt_joint)
	_mast_tilt_joint.node_a = get_path()
	_mast_tilt_joint.node_b = _mast_body.get_path()
	_mast_tilt_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_mast_tilt_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_mast_tilt_joint.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_mast_tilt_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	_mast_tilt_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)
	_mast_tilt_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	_mast_tilt_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)
	_mast_tilt_joint.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	_mast_tilt_joint.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)

	_mast_tilt_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_mast_tilt_joint.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_mast_tilt_joint.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
	_mast_tilt_joint.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
	_mast_tilt_joint.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
	_mast_tilt_joint.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)

	# +X rotation tilts top back (-tilt_deg); -X tilts top forward (+tilt_deg).
	# In Jolt 6DOF, joint X angle theta = -B.rot.x, so lower=-6 deg (back) and upper=+10 deg (fwd).
	_mast_tilt_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_mast_tilt_joint.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, deg_to_rad(TILT_BACK_MIN_DEG))
	_mast_tilt_joint.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, deg_to_rad(TILT_FWD_MAX_DEG))
	_mast_tilt_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_MOTOR, true)
	_mast_tilt_joint.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_MOTOR_FORCE_LIMIT, 180000.0)
	_mast_tilt_joint.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_MOTOR_TARGET_VELOCITY, 0.0)

	# Twin Jolt PinJoint3Ds at left/right Mast Trunnion Pins to eliminate 6DOF linear sag under 420 kg cantilever load
	for sx_p: float in [-1.0, 1.0]:
		var pj: PinJoint3D = PinJoint3D.new()
		pj.name = "MastTrunnionPinJoint_%s" % ("L" if sx_p < 0.0 else "R")
		pj.position = MAST_PIVOT_LOCAL + Vector3(sx_p * 0.41, 0.0, 0.0)
		add_child(pj)
		pj.node_a = get_path()
		pj.node_b = _mast_body.get_path()

	# 2. RigidBody3D for ForkCarriage + Forged Tines + Backrest Guard (100% real Jolt contact!)
	_carriage_body = RigidBody3D.new()
	_carriage_body.name = "ForkCarriageBody"
	_carriage_body.top_level = true
	_carriage_body.mass = CARRIAGE_BODY_MASS_KG
	_carriage_body.continuous_cd = true
	_carriage_body.can_sleep = false
	_carriage_body.contact_monitor = true
	_carriage_body.max_contacts_reported = 8
	_carriage_body.collision_layer = 1
	_carriage_body.collision_mask = 1

	var fork_pm: PhysicsMaterial = PhysicsMaterial.new()
	fork_pm.friction = 0.62
	fork_pm.bounce = 0.0
	fork_pm.rough = true
	_carriage_body.physics_material_override = fork_pm
	add_child(_carriage_body)
	_carriage_body.global_transform = global_transform * Transform3D(Basis.IDENTITY, MAST_PIVOT_LOCAL)
	_carriage_body.body_entered.connect(_on_carriage_body_entered)

	# Analytical Fork Tine & Backrest BoxShape3D Proxies aligned to CARRIAGE_MESH_OFFSET_Y (-0.325)
	# At lift = 0.0, tine bottom sits at local Y = 0.037m, top at 0.081m (tip top 0.061m): glides cleanly inside
	# FuelPalletBox3D's open 0.26m x 0.14m fork tunnels (Y = 0.025..0.165 relative to crate bottom)!
	var y0: float = CARRIAGE_MESH_OFFSET_Y
	var c_back: CollisionShape3D = CollisionShape3D.new()
	c_back.name = "BackrestGuardProxy"
	var b_back: BoxShape3D = BoxShape3D.new()
	b_back.size = Vector3(1.36, 0.84, 0.056)
	c_back.shape = b_back
	c_back.position = Vector3(0.0, y0 + 0.50, -0.158)
	_carriage_body.add_child(c_back)
	_proxy_count += 1

	for sx: float in [-1.0, 1.0]:
		var stag: String = "L" if sx < 0.0 else "R"
		var fx: float = sx * 0.65

		var c_shank: CollisionShape3D = CollisionShape3D.new()
		c_shank.name = "ForkShankProxy_%s" % stag
		var b_shank: BoxShape3D = BoxShape3D.new()
		b_shank.size = Vector3(0.132, 0.42, 0.048)
		c_shank.shape = b_shank
		c_shank.position = Vector3(fx, y0 + 0.24, -0.195)
		_carriage_body.add_child(c_shank)
		_proxy_count += 1

		var c_blade: CollisionShape3D = CollisionShape3D.new()
		c_blade.name = "ForkBladeHeelProxy_%s" % stag
		var b_blade: BoxShape3D = BoxShape3D.new()
		b_blade.size = Vector3(0.132, 0.044, 1.10)
		c_blade.shape = b_blade
		c_blade.position = Vector3(fx, y0 + 0.024, -0.77)
		_carriage_body.add_child(c_blade)
		_proxy_count += 1

		var c_tip: CollisionShape3D = CollisionShape3D.new()
		c_tip.name = "ForkBladeTipProxy_%s" % stag
		var b_tip: BoxShape3D = BoxShape3D.new()
		b_tip.size = Vector3(0.128, 0.036, 0.30)
		c_tip.shape = b_tip
		c_tip.position = Vector3(fx, y0 + 0.028, -1.47)
		_carriage_body.add_child(c_tip)
		_proxy_count += 1

	# Reparent CAD ForkCarriage visual into ForkCarriageBody
	if is_instance_valid(_carriage_visual):
		if _carriage_visual.get_parent() != null:
			_carriage_visual.get_parent().remove_child(_carriage_visual)
		_carriage_visual.position = Vector3(0.0, CARRIAGE_MESH_OFFSET_Y, 0.0)
		_carriage_visual.rotation = Vector3.ZERO
		_carriage_body.add_child(_carriage_visual)

	# Generic6DOFJoint3D connecting MastTiltBody (A) -> ForkCarriageBody (B) with linear Y lift motor + upper roller guide bearing
	_fork_lift_joint = Generic6DOFJoint3D.new()
	_fork_lift_joint.name = "ForkLiftJoint"
	_fork_lift_joint.position = Vector3(0.0, 0.35, 0.0)
	_mast_body.add_child(_fork_lift_joint)
	_fork_lift_joint.node_a = _mast_body.get_path()
	_fork_lift_joint.node_b = _carriage_body.get_path()

	_fork_lift_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_fork_lift_joint.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_fork_lift_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	_fork_lift_joint.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)
	_fork_lift_joint.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	_fork_lift_joint.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)

	_fork_lift_joint.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_fork_lift_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_fork_lift_joint.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	_fork_lift_joint.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
	_fork_lift_joint.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
	_fork_lift_joint.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
	_fork_lift_joint.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
	_fork_lift_joint.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
	_fork_lift_joint.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)

	_fork_lift_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	_fork_lift_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, LIFT_MIN_M)
	_fork_lift_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, LIFT_MAX_M)
	_fork_lift_joint.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_MOTOR, true)
	_fork_lift_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_MOTOR_FORCE_LIMIT, 180000.0)
	_fork_lift_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_MOTOR_TARGET_VELOCITY, 0.0)

	var guide_top: Generic6DOFJoint3D = Generic6DOFJoint3D.new()
	guide_top.name = "ForkCarriageRollerGuideTop"
	guide_top.position = Vector3(0.0, 1.55, 0.0)
	_mast_body.add_child(guide_top)
	guide_top.node_a = _mast_body.get_path()
	guide_top.node_b = _carriage_body.get_path()
	guide_top.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	guide_top.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	guide_top.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_LINEAR_LIMIT, true)
	guide_top.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	guide_top.set_param_x(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)
	guide_top.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, LIFT_MIN_M)
	guide_top.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, LIFT_MAX_M)
	guide_top.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_LOWER_LIMIT, 0.0)
	guide_top.set_param_z(Generic6DOFJoint3D.PARAM_LINEAR_UPPER_LIMIT, 0.0)
	guide_top.set_flag_x(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	guide_top.set_flag_y(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	guide_top.set_flag_z(Generic6DOFJoint3D.FLAG_ENABLE_ANGULAR_LIMIT, true)
	guide_top.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
	guide_top.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
	guide_top.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
	guide_top.set_param_y(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)
	guide_top.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_LOWER_LIMIT, 0.0)
	guide_top.set_param_z(Generic6DOFJoint3D.PARAM_ANGULAR_UPPER_LIMIT, 0.0)

	# Pairwise self-collision exclusion so chassis, mast & carriage never bind
	add_collision_exception_with(_mast_body)
	add_collision_exception_with(_carriage_body)
	_mast_body.add_collision_exception_with(self)
	_mast_body.add_collision_exception_with(_carriage_body)
	_carriage_body.add_collision_exception_with(self)
	_carriage_body.add_collision_exception_with(_mast_body)


func _sync_mast_bodies_to_pose(lift_m: float, tilt_deg: float) -> void:
	if not is_instance_valid(_mast_body) or not is_instance_valid(_carriage_body):
		return
	var tilt_rad: float = deg_to_rad(-tilt_deg)
	var mast_xf: Transform3D = global_transform * Transform3D(Basis(Vector3.RIGHT, tilt_rad), MAST_PIVOT_LOCAL)
	_mast_body.global_transform = mast_xf
	_mast_body.linear_velocity = linear_velocity
	_mast_body.angular_velocity = angular_velocity

	var car_xf: Transform3D = mast_xf * Transform3D(Basis.IDENTITY, Vector3(0.0, lift_m, 0.0))
	_carriage_body.global_transform = car_xf
	_carriage_body.linear_velocity = linear_velocity
	_carriage_body.angular_velocity = angular_velocity


func _build_cockpit_camera_rig() -> void:
	_head_rig = Node3D.new()
	_head_rig.name = "CockpitHeadRig"
	_head_rig.position = COCKPIT_EYE_LOCAL
	add_child(_head_rig)

	_cockpit_cam = Camera3D.new()
	_cockpit_cam.name = "ForkliftCockpitCamera"
	_cockpit_cam.fov = 80.0
	_cockpit_cam.near = 0.05
	_cockpit_cam.far = 380.0
	_cockpit_cam.rotation.x = _head_pitch_rad
	_head_rig.add_child(_cockpit_cam)

	_cockpit_listener = AudioListener3D.new()
	_cockpit_listener.name = "ForkliftCockpitListener"
	_cockpit_cam.add_child(_cockpit_listener)


func _build_gauges_and_lights() -> void:
	# 1. Three SubViewport (TEXTURE_FILTER_NEAREST) Circular Gauges on Sloped Upper Dash Brow (+48 deg)
	var pod_pivot: Node3D = Node3D.new()
	pod_pivot.name = "DashGaugeReadouts"
	pod_pivot.position = Vector3(0.0, 1.1118, -0.3830)
	pod_pivot.rotation_degrees = Vector3(48.0, 0.0, 0.0)
	add_child(pod_pivot)

	var dial_titles: Array[String] = ["ОБОРОТЫ", "МАЧТА", "ДАВЛ.ГИД"]
	var dial_units: Array[String] = ["x100", "М", "АТМ"]
	var dial_xs: Array[float] = [-0.115, 0.0, 0.115]
	var dial_font: SystemFont = SystemFont.new()
	dial_font.font_names = PackedStringArray(["Bahnschrift", "Consolas", "Arial", "DejaVu Sans"])
	dial_font.font_weight = 700

	for di: int in range(3):
		var vp: SubViewport = SubViewport.new()
		vp.name = "GaugeVP_%d" % di
		vp.size = Vector2i(128, 128)
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(vp)
		_gauge_viewports.append(vp)

		var dial_draw: _ForkliftGaugeDialControl = _ForkliftGaugeDialControl.new()
		dial_draw.setup(dial_titles[di], dial_units[di], dial_font, di == 0 or di == 2)
		dial_draw.set_anchors_preset(Control.PRESET_FULL_RECT)
		vp.add_child(dial_draw)

		var vtex: ViewportTexture = vp.get_texture()
		_gauge_textures.append(vtex)

		var dial_mi: MeshInstance3D = MeshInstance3D.new()
		dial_mi.name = "GaugeDialQuad_%d" % di
		var qm_face: QuadMesh = QuadMesh.new()
		qm_face.size = Vector2(0.074, 0.074)
		dial_mi.mesh = qm_face
		dial_mi.position = Vector3(dial_xs[di], 0.010, 0.0)
		dial_mi.rotation_degrees = Vector3(-90.0, 0.0, 0.0)

		var dmat: StandardMaterial3D = StandardMaterial3D.new()
		dmat.albedo_texture = vtex
		dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		dmat.alpha_scissor_threshold = 0.5
		dmat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		dmat.roughness = 0.45
		dmat.emission_enabled = true
		dmat.emission_texture = vtex
		dmat.emission_energy_multiplier = 0.55
		dial_mi.material_override = dmat
		_mats_cache["gauge_mat_%d" % di] = dmat
		pod_pivot.add_child(dial_mi)

		# 3D Brass Gauge Needle Pivot
		var needle_piv: Node3D = Node3D.new()
		needle_piv.name = "GaugeNeedlePivot_%d" % di
		needle_piv.position = Vector3(dial_xs[di], 0.012, 0.0)
		pod_pivot.add_child(needle_piv)

		var needle_mi: MeshInstance3D = MeshInstance3D.new()
		var nbox: BoxMesh = BoxMesh.new()
		nbox.size = Vector3(0.004, 0.002, 0.030)
		needle_mi.mesh = nbox
		needle_mi.position = Vector3(0.0, 0.0, -0.011)
		var nmat: StandardMaterial3D = StandardMaterial3D.new()
		nmat.albedo_color = Color("#ff2a2a")
		nmat.roughness = 0.35
		needle_mi.material_override = nmat
		_mats_cache["needle_mat_%d" % di] = nmat
		needle_piv.add_child(needle_mi)
		_gauge_needles.append(needle_piv)

	# 1B. 4th SubViewport (TEXTURE_FILTER_NEAREST) Auxiliary Dash Fuel Gauge ("ТОПЛИВО / 40Л") on Left Dash Cowl Brow
	var fuel_pod_pos: Vector3 = Vector3(-0.205, 0.010, 0.016)
	var pod_bracket: MeshInstance3D = MeshInstance3D.new()
	pod_bracket.name = "FuelGaugePodBracket"
	var br_box: BoxMesh = BoxMesh.new()
	br_box.size = Vector3(0.11, 0.022, 0.115)
	pod_bracket.mesh = br_box
	pod_bracket.material_override = _mats_cache.get("olive_steel") as Material
	pod_bracket.position = Vector3(-0.185, -0.012, 0.022)
	pod_pivot.add_child(pod_bracket)

	var pod_shell: MeshInstance3D = MeshInstance3D.new()
	pod_shell.name = "FuelGaugeBakelitePod"
	var pod_cyl: CylinderMesh = CylinderMesh.new()
	pod_cyl.top_radius = 0.041
	pod_cyl.bottom_radius = 0.044
	pod_cyl.height = 0.028
	pod_cyl.radial_segments = 20
	pod_shell.mesh = pod_cyl
	pod_shell.material_override = _mats_cache.get("bakelite") as Material
	pod_shell.position = Vector3(-0.205, -0.002, 0.016)
	pod_pivot.add_child(pod_shell)

	var fvp: SubViewport = SubViewport.new()
	fvp.name = "GaugeVP_Fuel"
	fvp.size = Vector2i(128, 128)
	fvp.transparent_bg = true
	fvp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(fvp)
	_gauge_viewports.append(fvp)

	var fdial_draw: _ForkliftGaugeDialControl = _ForkliftGaugeDialControl.new()
	fdial_draw.setup("ТОПЛИВО", "40Л", dial_font, false, true)
	fdial_draw.set_anchors_preset(Control.PRESET_FULL_RECT)
	fvp.add_child(fdial_draw)

	var fvtex: ViewportTexture = fvp.get_texture()
	_gauge_textures.append(fvtex)

	var fdial_mi: MeshInstance3D = MeshInstance3D.new()
	fdial_mi.name = "GaugeDialQuad_Fuel"
	var fqm: QuadMesh = QuadMesh.new()
	fqm.size = Vector2(0.068, 0.068)
	fdial_mi.mesh = fqm
	fdial_mi.position = Vector3(fuel_pod_pos.x, 0.014, fuel_pod_pos.z)
	fdial_mi.rotation_degrees = Vector3(-90.0, 0.0, 0.0)

	var fdmat: StandardMaterial3D = StandardMaterial3D.new()
	fdmat.albedo_texture = fvtex
	fdmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	fdmat.alpha_scissor_threshold = 0.5
	fdmat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	fdmat.roughness = 0.45
	fdmat.emission_enabled = true
	fdmat.emission_texture = fvtex
	fdmat.emission_energy_multiplier = 0.58
	fdial_mi.material_override = fdmat
	_mats_cache["gauge_mat_fuel"] = fdmat
	pod_pivot.add_child(fdial_mi)

	var fneedle_piv: Node3D = Node3D.new()
	fneedle_piv.name = "GaugeNeedlePivot_Fuel"
	fneedle_piv.position = Vector3(fuel_pod_pos.x, 0.016, fuel_pod_pos.z)
	pod_pivot.add_child(fneedle_piv)

	var fneedle_mi: MeshInstance3D = MeshInstance3D.new()
	var fnbox: BoxMesh = BoxMesh.new()
	fnbox.size = Vector3(0.004, 0.002, 0.028)
	fneedle_mi.mesh = fnbox
	fneedle_mi.position = Vector3(0.0, 0.0, -0.010)
	var fnmat: StandardMaterial3D = StandardMaterial3D.new()
	fnmat.albedo_color = Color("#ff2a2a")
	fnmat.roughness = 0.35
	fneedle_mi.material_override = fnmat
	_mats_cache["needle_mat_fuel"] = fnmat
	fneedle_piv.add_child(fneedle_mi)
	_gauge_needles.append(fneedle_piv)

	# Low-Fuel Warning Lamp (< 15%) mounted flush below/beside the 4th gauge
	var wbezel: MeshInstance3D = MeshInstance3D.new()
	wbezel.name = "FuelWarnLampBezel"
	var wbc: CylinderMesh = CylinderMesh.new()
	wbc.top_radius = 0.011
	wbc.bottom_radius = 0.012
	wbc.height = 0.010
	wbc.radial_segments = 14
	wbezel.mesh = wbc
	wbezel.material_override = _mats_cache.get("brass") as Material
	wbezel.position = Vector3(-0.205, 0.009, 0.066)
	pod_pivot.add_child(wbezel)

	_fuel_warn_lamp_mat = StandardMaterial3D.new()
	_fuel_warn_lamp_mat.albedo_color = Color("#6a1410")
	_fuel_warn_lamp_mat.roughness = 0.22
	_fuel_warn_lamp_mat.emission_enabled = true
	_fuel_warn_lamp_mat.emission = Color("#ff2a2a")
	_fuel_warn_lamp_mat.emission_energy_multiplier = 0.08
	_mats_cache["fuel_warn_lamp"] = _fuel_warn_lamp_mat

	var wlamp: MeshInstance3D = MeshInstance3D.new()
	wlamp.name = "FuelWarnLampJewel"
	var wlc: SphereMesh = SphereMesh.new()
	wlc.radius = 0.008
	wlc.height = 0.014
	wlc.radial_segments = 12
	wlc.rings = 6
	wlamp.mesh = wlc
	wlamp.material_override = _fuel_warn_lamp_mat
	wlamp.position = Vector3(-0.205, 0.014, 0.066)
	pod_pivot.add_child(wlamp)

	# 2. Caged Work Headlights (outboard & aimed slightly steeper for near-field fork visibility) + Carriage Fork Work Lamp
	for sx: float in [-1.0, 1.0]:
		var sp: SpotLight3D = SpotLight3D.new()
		sp.name = "WorkHeadlightSpot_%s" % ("L" if sx < 0.0 else "R")
		sp.position = Vector3(sx * 0.585, 1.66, -0.62)
		sp.rotation_degrees = Vector3(-19.0, sx * -5.0, 0.0)
		sp.light_color = Color("#ffe2a8")
		sp.light_energy = 16.0
		sp.spot_range = 30.0
		sp.spot_angle = 50.0
		sp.spot_attenuation = 1.4
		sp.light_volumetric_fog_energy = 0.85
		sp.shadow_enabled = (sx < 0.0)
		add_child(sp)
		_headlight_spots.append(sp)

	if is_instance_valid(_carriage_body):
		_fork_work_spot = SpotLight3D.new()
		_fork_work_spot.name = "ForkCarriageWorkSpot"
		_fork_work_spot.position = Vector3(0.0, CARRIAGE_MESH_OFFSET_Y + 0.41, -0.25)
		_fork_work_spot.rotation_degrees = Vector3(-22.0, 0.0, 0.0)
		_fork_work_spot.light_color = Color("#ffe6b2")
		_fork_work_spot.light_energy = 7.5
		_fork_work_spot.spot_range = 8.0
		_fork_work_spot.spot_angle = 56.0
		_fork_work_spot.spot_attenuation = 1.25
		_fork_work_spot.light_volumetric_fog_energy = 0.30
		_fork_work_spot.shadow_enabled = false
		_carriage_body.add_child(_fork_work_spot)

	_rear_work_spot = SpotLight3D.new()
	_rear_work_spot.name = "RearBackupWorkSpot"
	_rear_work_spot.position = Vector3(0.34, 2.01, 0.88)
	_rear_work_spot.rotation_degrees = Vector3(-24.0, 180.0, 0.0)
	_rear_work_spot.light_color = Color("#ffe5b4")
	_rear_work_spot.light_energy = 0.0
	_rear_work_spot.spot_range = 16.0
	_rear_work_spot.spot_angle = 48.0
	_rear_work_spot.shadow_enabled = false
	add_child(_rear_work_spot)

	_beacon_omni = OmniLight3D.new()
	_beacon_omni.name = "AmberBeaconGlow"
	_beacon_omni.position = Vector3(0.0, 2.26, 0.68)
	_beacon_omni.light_color = Color("#ff8814")
	_beacon_omni.light_energy = 2.4
	_beacon_omni.omni_range = 8.5
	_beacon_omni.light_volumetric_fog_energy = 1.1
	_beacon_omni.shadow_enabled = false
	add_child(_beacon_omni)

	_beacon_spot = SpotLight3D.new()
	_beacon_spot.name = "AmberBeaconSweep"
	_beacon_spot.position = Vector3(0.0, 2.25, 0.68)
	_beacon_spot.light_color = Color("#ff8814")
	_beacon_spot.light_energy = 11.5
	_beacon_spot.spot_range = 18.0
	_beacon_spot.spot_angle = 36.0
	_beacon_spot.shadow_enabled = false
	add_child(_beacon_spot)

	# 3. Diesel Exhaust Smoke Puff Emitter (gated off in headless/editor)
	if not Engine.is_editor_hint() and DisplayServer.get_name() != "headless":
		_exhaust_particles = GPUParticles3D.new()
		_exhaust_particles.name = "DieselExhaustPuffs"
		_exhaust_particles.position = Vector3(-0.48, 2.03, 1.10)
		_exhaust_particles.amount = 18
		_exhaust_particles.lifetime = 1.15
		_exhaust_particles.emitting = false
		var pmat: ParticleProcessMaterial = ParticleProcessMaterial.new()
		pmat.direction = Vector3(0.0, 1.0, 0.45)
		pmat.spread = 22.0
		pmat.initial_velocity_min = 1.1
		pmat.initial_velocity_max = 2.0
		pmat.gravity = Vector3(0.0, 0.85, 0.0)
		pmat.scale_min = 0.08
		pmat.scale_max = 0.24
		pmat.color = Color(0.24, 0.24, 0.22, 0.34)
		_exhaust_particles.process_material = pmat
		var pm_mesh: SphereMesh = SphereMesh.new()
		pm_mesh.radius = 0.25
		pm_mesh.height = 0.50
		pm_mesh.radial_segments = 8
		pm_mesh.rings = 4
		var psm: StandardMaterial3D = StandardMaterial3D.new()
		psm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		psm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		psm.albedo_color = Color(0.22, 0.22, 0.20, 0.32)
		pm_mesh.material = psm
		_exhaust_particles.draw_pass_1 = pm_mesh
		add_child(_exhaust_particles)


func _build_interactable_proxies() -> void:
	_cockpit_control_cols.clear()
	# Layer 2 (1 << 1) on-foot cab boarding proxy (scoped cleanly above Y=0.97 / Z<=0.51 so it never overlaps ForkliftFuelCapTrigger!)
	_enter_cab_col = _make_interact_body("EnterCabInteract", "cab_enter", Vector3(1.36, 0.90, 0.90), Vector3(0.0, 1.42, 0.06), self)
	# Layer 2 on-foot left-side fuel cap proxy (disabled while seated!)
	_fuel_cap_col = _make_interact_body("ForkliftFuelCapTrigger", "forklift_fuel_cap", Vector3(0.24, 0.26, 0.26), Vector3(-0.665, 0.79, 0.68), self)
	if _fuel_cap_col != null and _fuel_cap_col.get_parent() != null:
		var fcap_sb: StaticBody3D = _fuel_cap_col.get_parent() as StaticBody3D
		fcap_sb.set_meta("forklift_fuel_cap", true)
		fcap_sb.set_meta("forklift_vehicle", self)
	# Layer 2 cockpit hydraulic & cab levers (pointer-dragged, separated cleanly in X!)
	_cockpit_control_cols.append(_make_interact_body("LeverLiftInteract", "lever_lift", Vector3(0.054, 0.28, 0.085), Vector3(0.165, 1.18, -0.30), self))
	_cockpit_control_cols.append(_make_interact_body("LeverTiltInteract", "lever_tilt", Vector3(0.054, 0.28, 0.085), Vector3(0.235, 1.18, -0.30), self))
	_cockpit_control_cols.append(_make_interact_body("HandbrakeInteract", "handbrake", Vector3(0.10, 0.28, 0.22), Vector3(-0.25, 1.12, 0.02), self))
	_cockpit_control_cols.append(_make_interact_body("HornInteract", "horn", Vector3(0.14, 0.10, 0.14), Vector3(0.0, 1.32, -0.220), self))
	_sync_interact_proxies_state()


func _sync_interact_proxies_state() -> void:
	if is_instance_valid(_enter_cab_col):
		_enter_cab_col.disabled = _is_driven
	if is_instance_valid(_fuel_cap_col):
		_fuel_cap_col.disabled = _is_driven
	for cs: CollisionShape3D in _cockpit_control_cols:
		if is_instance_valid(cs):
			cs.disabled = not _is_driven


func _make_interact_body(bname: String, tag: String, sz: Vector3, pos: Vector3, parent: Node) -> CollisionShape3D:
	var sb: StaticBody3D = StaticBody3D.new()
	sb.name = bname
	sb.collision_layer = 1 << 1
	sb.collision_mask = 0
	sb.position = pos
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bx: BoxShape3D = BoxShape3D.new()
	bx.size = sz
	cs.shape = bx
	sb.add_child(cs)
	parent.add_child(sb)
	_interactables[sb.get_rid()] = tag
	return cs


func qa_raycast_cockpit_tag(world_target: Vector3) -> String:
	if _cockpit_cam == null or not is_inside_tree():
		return ""
	var world: World3D = get_world_3d()
	if world == null:
		return ""
	var ray_from: Vector3 = _cockpit_cam.global_position
	var ray_dir: Vector3 = (world_target - ray_from).normalized()
	var ray_to: Vector3 = ray_from + ray_dir * LEVER_INTERACT_RANGE_M
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	var excl: Array[RID] = [get_rid()]
	if _player != null:
		excl.append(_player.get_rid())
	if is_instance_valid(_mast_body):
		excl.append(_mast_body.get_rid())
	if is_instance_valid(_carriage_body):
		excl.append(_carriage_body.get_rid())
	query.exclude = excl
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return ""
	var col: CollisionObject3D = hit.get("collider") as CollisionObject3D
	if col == null:
		return ""
	return str(_interactables.get(col.get_rid(), ""))


func qa_get_cockpit_control_world_pos(tag: String) -> Vector3:
	match tag:
		"lever_lift":
			return global_transform * Vector3(0.165, 1.18, -0.30)
		"lever_tilt":
			return global_transform * Vector3(0.235, 1.18, -0.30)
		"handbrake":
			return global_transform * Vector3(-0.25, 1.12, 0.02)
		"horn":
			return global_transform * Vector3(0.0, 1.32, -0.220)
	return global_transform * Vector3(0.0, 1.36, 0.06)


func qa_drive_cockpit_drag_input(tag: String, drag_rel_y_px: float) -> void:
	if not _is_driven:
		return
	if drag_rel_y_px == 0.0:
		_active_drag_tag = ""
		_drag_accum_px = 0.0
		_drag_val_norm = 0.0
		return
	_active_drag_tag = tag
	_drag_accum_px = LEVER_DRAG_MIN_PX + absf(drag_rel_y_px)
	_drag_val_norm = clampf(-drag_rel_y_px * 0.014, -1.0, 1.0)


func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or not _is_driven:
		return
	if event.is_action_pressed("toggle_mouse"):
		cancel_drag()
		_horn_active = false
		_peek_active = false


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return

	if not _is_driven:
		_handle_on_foot_input(event)
		return

	if _input_blocked:
		return

	if event.is_action_pressed("vehicle_exit"):
		exit_vehicle()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("vehicle_lights"):
		_headlights_on = not _headlights_on
		_update_lights_visuals()
		if _audio_rig != null:
			_audio_rig.play_lever_clack()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("vehicle_beacon"):
		_beacon_on = not _beacon_on
		_update_lights_visuals()
		if _audio_rig != null:
			_audio_rig.play_lever_clack()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("vehicle_park_brake"):
		_handbrake_latched = not _handbrake_latched
		if _audio_rig != null:
			_audio_rig.play_lever_clack()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("vehicle_camera"):
		_camera_mode = (_camera_mode + 1) % 3
		_peek_active = false
		_head_yaw_rad = 0.0
		_head_pitch_rad = COCKPIT_DEFAULT_PITCH_RAD if _camera_mode == CameraMode.CAB_FIRST_PERSON else -0.22
		if _audio_rig != null:
			_audio_rig.play_lever_clack()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("vehicle_recenter_view"):
		_head_yaw_rad = 0.0
		_head_pitch_rad = COCKPIT_DEFAULT_PITCH_RAD if _camera_mode == CameraMode.CAB_FIRST_PERSON else -0.22
		get_viewport().set_input_as_handled()
		return
	if event.is_action("vehicle_peek"):
		_peek_active = event.is_pressed() and (_camera_mode == CameraMode.CAB_FIRST_PERSON)
		get_viewport().set_input_as_handled()
		return

	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed and not ek.echo and ek.physical_keycode == KEY_TAB:
			if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			else:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var tag: String = _raycast_interactable_from_camera(_cockpit_cam, mb.position, LEVER_INTERACT_RANGE_M)
				if tag == "lever_lift" or tag == "lever_tilt":
					_active_drag_tag = tag
					_drag_accum_px = 0.0
					_drag_val_norm = 0.0
					get_viewport().set_input_as_handled()
					return
				elif tag == "handbrake":
					_handbrake_latched = not _handbrake_latched
					if _audio_rig != null:
						_audio_rig.play_lever_clack()
					get_viewport().set_input_as_handled()
					return
				elif tag == "horn":
					_horn_active = true
					get_viewport().set_input_as_handled()
					return
				if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
					Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
					get_viewport().set_input_as_handled()
					return
			else:
				_horn_active = false
				if _active_drag_tag != "":
					_active_drag_tag = ""
					_drag_accum_px = 0.0
					_drag_val_norm = 0.0
					get_viewport().set_input_as_handled()
					return
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			_peek_active = mb.pressed and (_camera_mode == CameraMode.CAB_FIRST_PERSON)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if _active_drag_tag != "":
			_drag_accum_px += mm.relative.length()
			if _drag_accum_px >= LEVER_DRAG_MIN_PX:
				_drag_val_norm = clampf(_drag_val_norm - mm.relative.y * 0.014, -1.0, 1.0)
			get_viewport().set_input_as_handled()
			return

		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			_hover_tag = _raycast_interactable_from_camera(_cockpit_cam, mm.position, LEVER_INTERACT_RANGE_M)
			return

		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			var yaw_lim: float = deg_to_rad(COCKPIT_YAW_LIMIT_DEG)
			_head_yaw_rad = clampf(_head_yaw_rad - mm.relative.x * COCKPIT_MOUSE_SENS, -yaw_lim, yaw_lim)
			_head_pitch_rad = clampf(
				_head_pitch_rad - mm.relative.y * COCKPIT_MOUSE_SENS,
				deg_to_rad(COCKPIT_PITCH_MIN_DEG),
				deg_to_rad(COCKPIT_PITCH_MAX_DEG)
			)
			get_viewport().set_input_as_handled()


func apply_gamepad_drag_delta(delta_px: Vector2) -> void:
	if _active_drag_tag != "":
		_drag_accum_px += delta_px.length()
		if _drag_accum_px >= LEVER_DRAG_MIN_PX:
			_drag_val_norm = clampf(_drag_val_norm - delta_px.y * 0.014, -1.0, 1.0)


func _handle_on_foot_input(event: InputEvent) -> void:
	if _player == null or not _player.is_controls_enabled() or _player.is_in_vehicle():
		return
	var pcam: Camera3D = _player.get_camera()
	if pcam == null:
		return

	var want_check: bool = false
	var screen_pt: Vector2 = Vector2.ZERO
	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"primary_action"):
		want_check = true
		screen_pt = InputRouter.get_aim_screen_pos(get_viewport(), event)

	if not want_check:
		return
	var tag: String = _raycast_interactable_from_camera(pcam, screen_pt, ENTER_INTERACT_RANGE_M)
	if tag == "cab_enter":
		enter_vehicle(_player)
		get_viewport().set_input_as_handled()


func _raycast_interactable_from_camera(cam: Camera3D, screen_pos: Vector2, max_dist: float) -> String:
	if cam == null or not is_inside_tree():
		return ""
	var world: World3D = get_world_3d()
	if world == null:
		return ""
	var vp: Viewport = get_viewport()
	var pos: Vector2 = screen_pos
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and vp != null:
		pos = vp.get_visible_rect().size * 0.5
	var ray_from: Vector3 = cam.project_ray_origin(pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(pos) * max_dist
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	var excl: Array[RID] = [get_rid()]
	if _player != null:
		excl.append(_player.get_rid())
	if is_instance_valid(_mast_body):
		excl.append(_mast_body.get_rid())
	if is_instance_valid(_carriage_body):
		excl.append(_carriage_body.get_rid())
	query.exclude = excl
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return ""
	var col: CollisionObject3D = hit.get("collider") as CollisionObject3D
	if col == null:
		return ""
	return str(_interactables.get(col.get_rid(), ""))


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or not is_inside_tree():
		return

	var throttle_in: float = 0.0
	var reverse_in: float = 0.0
	var steer_in: float = 0.0
	var brake_in: bool = false
	var lift_in: float = 0.0
	var tilt_in: float = 0.0

	if _qa_override_active:
		throttle_in = _qa_throttle
		reverse_in = _qa_reverse
		steer_in = _qa_steer
		brake_in = _qa_brake
		lift_in = _qa_lift_in
		tilt_in = _qa_tilt_in
	elif _is_driven and not _input_blocked and not GameState.qa_smoke_mode:
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
			throttle_in = 1.0
		throttle_in = maxf(throttle_in, InputRouter.get_trigger_right())
		if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
			reverse_in = 1.0
		reverse_in = maxf(reverse_in, InputRouter.get_trigger_left())
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
			steer_in += 1.0
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
			steer_in -= 1.0
		steer_in = clampf(steer_in - InputRouter.get_left_stick_x(), -1.0, 1.0)
		brake_in = Input.is_action_pressed("vehicle_handbrake")

		# Mast Lift: Q / PageUp raises, Z / C / PageDown lowers (E remains vehicle Exit like Lada2106!)
		if Input.is_physical_key_pressed(KEY_Q) or Input.is_physical_key_pressed(KEY_PAGEUP):
			lift_in += 1.0
		if Input.is_physical_key_pressed(KEY_Z) or Input.is_physical_key_pressed(KEY_C) or Input.is_physical_key_pressed(KEY_PAGEDOWN):
			lift_in -= 1.0

		# Mast Tilt: R tilts back (-6 deg cradle), F tilts forward (+10 deg dump)
		if Input.is_physical_key_pressed(KEY_R):
			tilt_in -= 1.0
		if Input.is_physical_key_pressed(KEY_F):
			tilt_in += 1.0

		# LB + Right Stick -> Proportional Hydraulics; Right Stick alone -> Cab / Orbit Look
		if Input.is_action_pressed("vehicle_hydraulics_mod"):
			var rs_hyd: Vector2 = InputRouter.get_right_stick_curved()
			if absf(rs_hyd.y) > 0.01:
				lift_in = clampf(lift_in - rs_hyd.y, -1.0, 1.0)
			if absf(rs_hyd.x) > 0.01:
				tilt_in = clampf(tilt_in + rs_hyd.x, -1.0, 1.0)
		elif InputRouter.is_gamepad_mode() and _active_drag_tag == "":
			var look_rad: Vector2 = InputRouter.get_look_delta_rad(delta, 0.85)
			if look_rad.length_squared() > 0.0000001:
				var yaw_lim: float = deg_to_rad(COCKPIT_YAW_LIMIT_DEG)
				_head_yaw_rad = clampf(_head_yaw_rad - look_rad.x, -yaw_lim, yaw_lim)
				_head_pitch_rad = clampf(
					_head_pitch_rad - look_rad.y,
					deg_to_rad(COCKPIT_PITCH_MIN_DEG),
					deg_to_rad(COCKPIT_PITCH_MAX_DEG)
				)

		# Pointer-dragged 3D hydraulic levers override keyboard if dragged >= threshold
		if _active_drag_tag == "lever_lift" and _drag_accum_px >= LEVER_DRAG_MIN_PX:
			lift_in = clampf(_drag_val_norm, -1.0, 1.0)
		elif _active_drag_tag == "lever_tilt" and _drag_accum_px >= LEVER_DRAG_MIN_PX:
			tilt_in = clampf(-_drag_val_norm, -1.0, 1.0)

		if Input.is_action_pressed("vehicle_horn"):
			_horn_active = true
		elif not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_horn_active = false
	else:
		_horn_active = false

	if (_is_driven or _qa_override_active) and (throttle_in > 0.05 or reverse_in > 0.05):
		if not _ignition_on and not _cranking:
			_ignition_on = true
			_cranking = true
			_crank_timer = 0.0
			if _audio_rig != null and _fuel_liters <= 0.001:
				_audio_rig.play_dry_crank()
		elif _ignition_on and not _engine_running and not _cranking:
			_cranking = true
			_crank_timer = 0.0
			if _audio_rig != null and _fuel_liters <= 0.001:
				_audio_rig.play_dry_crank()
		if _handbrake_latched and not brake_in:
			_handbrake_latched = false

	if _cranking:
		_crank_timer += delta
		if _crank_timer >= CRANK_DURATION_SEC:
			_cranking = false
			if _ignition_on and _fuel_liters > 0.001:
				_engine_running = true
				_rpm = IDLE_RPM
			else:
				_engine_running = false
				_rpm = 0.0
				if _audio_rig != null:
					_audio_rig.play_dry_crank()

	# Real 40.0 L Diesel Consumption & Empty-Tank Stall
	if _engine_running and not freeze:
		var drive_cmd: float = maxf(throttle_in, reverse_in)
		var hyd_cmd: float = 1.0 if (absf(lift_in) > 0.05 or absf(tilt_in) > 0.05) else 0.0
		var burn: float = (FUEL_IDLE_LPS + FUEL_DRIVE_LPS * drive_cmd + FUEL_HYD_LPS * hyd_cmd) * delta
		if burn > 0.0:
			set_fuel_liters(_fuel_liters - burn)
		if _fuel_liters <= 0.001:
			_engine_running = false
			_rpm = 0.0

	# Update Mast Lift & Tilt Targets & Jolt 6DOF Motors
	_update_jolt_mast_physics(delta, lift_in, tilt_in)

	var b: Basis = global_transform.basis
	var fwd_vec: Vector3 = -b.z
	var up_vec: Vector3 = b.y
	_speed_mps = linear_velocity.dot(fwd_vec)

	# Rear-wheel steering response (smooth hydraulic power steering)
	var steer_rate: float = 3.8 if absf(steer_in) > 0.05 else 5.2
	_steer_norm = move_toward(_steer_norm, steer_in, delta * steer_rate)
	var rear_steer_rad: float = _steer_norm * deg_to_rad(MAX_REAR_STEER_DEG)

	# 4-Wheel Raycast Suspension (excludes chassis + mast + carriage)
	var world: World3D = get_world_3d()
	if world == null:
		return
	var space_state: PhysicsDirectSpaceState3D = world.direct_space_state
	var ray_excl: Array[RID] = [get_rid()]
	if is_instance_valid(_mast_body):
		ray_excl.append(_mast_body.get_rid())
	if is_instance_valid(_carriage_body):
		ray_excl.append(_carriage_body.get_rid())

	var susp_forces: Array[float] = [0.0, 0.0, 0.0, 0.0]
	for wi: int in range(4):
		var r_wheel: float = WHEEL_RADII[wi]
		var ray_len: float = SUSP_REST_LEN + r_wheel
		var hp_world: Vector3 = global_transform * WHEEL_HARDPOINTS[wi]
		var ray_end: Vector3 = hp_world - up_vec * ray_len
		var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(hp_world, ray_end, 1)
		q.exclude = ray_excl
		var hit: Dictionary = space_state.intersect_ray(q)
		if hit.is_empty():
			_wheel_grounded[wi] = false
			_wheel_comp[wi] = move_toward(_wheel_comp[wi], 0.0, delta * 2.2)
			_prev_comp[wi] = _wheel_comp[wi]
			susp_forces[wi] = 0.0
		else:
			_wheel_grounded[wi] = true
			var hit_pos: Vector3 = hit["position"] as Vector3
			_wheel_contact_pos[wi] = hit_pos
			var dist: float = hp_world.distance_to(hit_pos)
			var comp: float = clampf(SUSP_REST_LEN - (dist - r_wheel), 0.0, SUSP_MAX_TRAVEL)
			var vel_comp: float = (comp - _prev_comp[wi]) / maxf(delta, 0.001)
			_prev_comp[wi] = comp
			_wheel_comp[wi] = comp
			var damp_k: float = DAMP_COMPRESS if vel_comp >= 0.0 else DAMP_REBOUND
			var bump_extra: float = 0.0
			if comp > SUSP_MAX_TRAVEL * 0.80:
				bump_extra = (comp - SUSP_MAX_TRAVEL * 0.80) * SPRING_K * 2.4
			susp_forces[wi] = maxf(0.0, comp * SPRING_K + vel_comp * damp_k + bump_extra)

	var ar_front: float = (_wheel_comp[0] - _wheel_comp[1]) * ANTI_ROLL_FRONT
	var ar_rear: float = (_wheel_comp[2] - _wheel_comp[3]) * ANTI_ROLL_REAR
	if _wheel_grounded[0]:
		susp_forces[0] = maxf(0.0, susp_forces[0] + ar_front)
	if _wheel_grounded[1]:
		susp_forces[1] = maxf(0.0, susp_forces[1] - ar_front)
	if _wheel_grounded[2]:
		susp_forces[2] = maxf(0.0, susp_forces[2] + ar_rear)
	if _wheel_grounded[3]:
		susp_forces[3] = maxf(0.0, susp_forces[3] - ar_rear)

	# Drive & Brake Computation (Front-Axle Drive like real Balkancar DV 1792)
	var service_braking: bool = brake_in or _handbrake_latched or (reverse_in > 0.1 and _speed_mps > 0.65) or (throttle_in > 0.1 and _speed_mps < -0.65)
	_reversing = (_engine_running and reverse_in > 0.1 and not service_braking) or (_speed_mps < -0.35)

	var drive_target: float = 0.0
	if _engine_running and not service_braking and not _handbrake_latched:
		if throttle_in > 0.05:
			var f_taper: float = clampf(1.0 - maxf(_speed_mps, 0.0) / MAX_FORWARD_SPEED_MPS, 0.0, 1.0)
			drive_target = MAX_DRIVE_FORCE * f_taper * throttle_in
		elif reverse_in > 0.05:
			var r_taper: float = clampf(1.0 - maxf(-_speed_mps, 0.0) / MAX_REVERSE_SPEED_MPS, 0.0, 1.0)
			drive_target = -MAX_DRIVE_FORCE * 0.82 * r_taper * reverse_in
	var ramp_rate: float = 36000.0 if service_braking or absf(drive_target) < absf(_drive_force_smooth) else 22000.0
	_drive_force_smooth = move_toward(_drive_force_smooth, drive_target, delta * ramp_rate)
	var drive_total: float = _drive_force_smooth

	var grounded_sum: int = 0
	for wi: int in range(4):
		if not _wheel_grounded[wi]:
			continue
		grounded_sum += 1
		var is_front: bool = wi < 2
		# Rear wheels steer OPPOSITE to front turn direction around +Y so pushing rear +X turns nose -X (left)
		var w_steer: float = 0.0 if is_front else -rear_steer_rad
		var w_basis: Basis = b.rotated(up_vec, w_steer)
		var w_fwd: Vector3 = -w_basis.z
		var w_right: Vector3 = w_basis.x

		var contact_pos: Vector3 = _wheel_contact_pos[wi]
		var f_offset_susp: Vector3 = contact_pos - global_position
		var f_offset_tire: Vector3 = (contact_pos + up_vec * 0.14) - global_position

		var fn: float = susp_forces[wi]
		apply_force(up_vec * fn, f_offset_susp)

		var r_vel: Vector3 = contact_pos - global_position
		var v_contact: Vector3 = linear_velocity + angular_velocity.cross(r_vel)
		var v_long: float = v_contact.dot(w_fwd)
		var v_lat: float = v_contact.dot(w_right)

		var f_long: float = 0.0
		if is_front:
			f_long += drive_total * 0.5

		if service_braking:
			if absf(v_long) > 0.12:
				f_long += -signf(v_long) * SERVICE_BRAKE_FORCE * 0.25 * (1.2 if is_front else 0.9)
			else:
				f_long += -v_long * 4600.0
		elif _handbrake_latched:
			f_long += -v_long * 4200.0

		f_long -= v_long * (0.024 * fn * 0.025 + 6.5)

		var max_tire_f: float = maxf(fn * TIRE_MU, 420.0)
		var f_lat: float = clampf(-v_lat * CORNERING_STIFFNESS, -max_tire_f, max_tire_f)
		f_long = clampf(f_long, -max_tire_f * 1.15, max_tire_f * 1.15)
		apply_force(w_fwd * f_long + w_right * f_lat, f_offset_tire)

	if grounded_sum >= 3 and (_handbrake_latched or brake_in) and throttle_in < 0.05 and reverse_in < 0.05 and linear_velocity.length() < 0.35:
		linear_velocity.x = move_toward(linear_velocity.x, 0.0, delta * 9.5)
		linear_velocity.z = move_toward(linear_velocity.z, 0.0, delta * 9.5)
		angular_velocity.y = move_toward(angular_velocity.y, 0.0, delta * 9.5)

	# Engine RPM & Audio Update
	var hyd_active: bool = (absf(lift_in) > 0.08 or absf(tilt_in) > 0.08) and _engine_running
	if _engine_running:
		var spd_rpm: float = (absf(_speed_mps) / MAX_FORWARD_SPEED_MPS) * 1150.0
		var load_rpm: float = maxf(throttle_in, reverse_in) * 1350.0 + (480.0 if hyd_active else 0.0)
		var target_rpm: float = clampf(IDLE_RPM + maxf(spd_rpm, load_rpm), IDLE_RPM, MAX_RPM)
		_rpm = move_toward(_rpm, target_rpm, delta * 2400.0)
	elif _cranking:
		_rpm = move_toward(_rpm, 220.0, delta * 1600.0)
	else:
		_rpm = move_toward(_rpm, 0.0, delta * 1800.0)

	if _audio_rig != null:
		var rpm_norm: float = clampf((_rpm - IDLE_RPM) / (MAX_RPM - IDLE_RPM), 0.0, 1.0) if _engine_running else 0.0
		_audio_rig.update_audio(delta, _engine_running, rpm_norm, maxf(throttle_in, reverse_in), hyd_active, _reversing, _horn_active)
		if hyd_active and not _hyd_active_prev:
			_audio_rig.play_lever_clack()
			if _is_driven:
				InputRouter.rumble(0.18, 0.32, 0.07)
		_hyd_active_prev = hyd_active
		if absf(lift_in) > 0.1 and _mast_lift_cur_m > LIFT_MIN_M + 0.02 and _mast_lift_cur_m < LIFT_MAX_M - 0.02:
			_chain_sfx_accum += delta
			if _chain_sfx_accum >= 0.62:
				_chain_sfx_accum = 0.0
				_audio_rig.play_chain_clink()
		else:
			_chain_sfx_accum = 0.35

	_update_visual_rig(delta, lift_in, tilt_in)


func _update_jolt_mast_physics(delta: float, lift_in: float, tilt_in: float) -> void:
	if _engine_running:
		if absf(lift_in) > 0.05:
			_mast_lift_target_m = clampf(_mast_lift_target_m + lift_in * LIFT_SPEED_MPS * delta, LIFT_MIN_M, LIFT_MAX_M)
		if absf(tilt_in) > 0.05:
			_mast_tilt_target_deg = clampf(_mast_tilt_target_deg + tilt_in * TILT_SPEED_DPS * delta, TILT_BACK_MIN_DEG, TILT_FWD_MAX_DEG)

	if is_instance_valid(_mast_body) and is_instance_valid(_mast_tilt_joint):
		var rel_mast: Transform3D = global_transform.affine_inverse() * _mast_body.global_transform
		var cur_rot_x: float = rel_mast.basis.get_euler().x
		_mast_tilt_cur_deg = -rad_to_deg(cur_rot_x)
		var target_rot_x: float = deg_to_rad(-_mast_tilt_target_deg)
		var ang_err: float = target_rot_x - cur_rot_x
		var ang_vel: float = -clampf(ang_err * 18.0, -0.95, 0.95)
		_mast_tilt_joint.set_param_x(Generic6DOFJoint3D.PARAM_ANGULAR_MOTOR_TARGET_VELOCITY, ang_vel)

	if is_instance_valid(_mast_body) and is_instance_valid(_carriage_body) and is_instance_valid(_fork_lift_joint):
		var rel_car: Transform3D = _mast_body.global_transform.affine_inverse() * _carriage_body.global_transform
		_mast_lift_cur_m = clampf(rel_car.origin.y, LIFT_MIN_M, LIFT_MAX_M)
		var lift_err: float = _mast_lift_target_m - _mast_lift_cur_m
		var lin_vel: float = clampf(lift_err * 22.0, -1.35, 1.35)
		_fork_lift_joint.set_param_y(Generic6DOFJoint3D.PARAM_LINEAR_MOTOR_TARGET_VELOCITY, lin_vel)


func _update_visual_rig(delta: float, lift_in: float = 0.0, tilt_in: float = 0.0) -> void:
	# Telescoping 2nd Mast Stage (starts rising cleanly once carriage passes half inner mast height)
	if is_instance_valid(_mast_inner_stage):
		_mast_inner_stage.position.y = maxf(0.0, _mast_lift_cur_m - 1.18)

	# Steering Wheel & 4 Wheels (suspension travel + rear-wheel steer + forward/reverse spin)
	if is_instance_valid(_steer_wheel_node):
		_steer_wheel_node.transform.basis = _steer_wheel_base_basis * Basis(Vector3.UP, _steer_norm * deg_to_rad(320.0))

	var rear_steer_deg: float = -_steer_norm * MAX_REAR_STEER_DEG
	for wi: int in range(4):
		var wn: Node3D = _wheel_nodes[wi]
		if is_instance_valid(wn):
			var rest_comp: float = 0.06
			wn.position.y = WHEEL_RADII[wi] + (_wheel_comp[wi] - rest_comp)
			if wi >= 2:
				wn.rotation_degrees.y = rear_steer_deg
		var wsn: Node3D = _wheel_spin_nodes[wi]
		if is_instance_valid(wsn):
			_wheel_spin_rad[wi] -= (_speed_mps * delta) / WHEEL_RADII[wi]
			wsn.rotation.x = _wheel_spin_rad[wi]

	# Cockpit Hydraulic Levers & Handbrake
	if is_instance_valid(_lever_lift_node):
		var targ_lift_deg: float = -18.0 * clampf(lift_in, -1.0, 1.0)
		_lever_lift_node.rotation_degrees.x = lerpf(_lever_lift_node.rotation_degrees.x, targ_lift_deg, clampf(delta * 16.0, 0.0, 1.0))
	if is_instance_valid(_lever_tilt_node):
		var targ_tilt_deg: float = 18.0 * clampf(tilt_in, -1.0, 1.0)
		_lever_tilt_node.rotation_degrees.x = lerpf(_lever_tilt_node.rotation_degrees.x, targ_tilt_deg, clampf(delta * 16.0, 0.0, 1.0))
	if is_instance_valid(_handbrake_node):
		var hb_deg: float = -32.0 if _handbrake_latched else 6.0
		_handbrake_node.rotation_degrees.x = lerpf(_handbrake_node.rotation_degrees.x, hb_deg, clampf(delta * 14.0, 0.0, 1.0))

	# Spinning Amber Roof Beacon
	if _beacon_on and (_engine_running or _is_driven or _qa_override_active or GameState.qa_smoke_mode):
		_beacon_angle_rad = fmod(_beacon_angle_rad + delta * 6.8, TAU)
		if is_instance_valid(_beacon_rotor):
			_beacon_rotor.rotation.y = _beacon_angle_rad
		if is_instance_valid(_beacon_spot):
			_beacon_spot.visible = true
			_beacon_spot.rotation.y = _beacon_angle_rad
		if is_instance_valid(_beacon_omni):
			_beacon_omni.visible = true
	else:
		if is_instance_valid(_beacon_spot):
			_beacon_spot.visible = false
		if is_instance_valid(_beacon_omni):
			_beacon_omni.visible = false

	# Backup Work Lamp when reversing
	if is_instance_valid(_rear_work_spot):
		_rear_work_spot.light_energy = 10.5 if (_reversing and _headlights_on) else 0.0

	# Diesel Exhaust Puffs
	if is_instance_valid(_exhaust_particles):
		_exhaust_particles.emitting = _engine_running and not Engine.is_editor_hint()

	# Analog Dial Needles (0: RPM, 1: Mast Lift Height, 2: Hydraulic Pressure, 3: Diesel Fuel 40L)
	if _gauge_needles.size() >= 3:
		var rpm_n: float = clampf(_rpm / MAX_RPM, 0.0, 1.0)
		var lift_n: float = clampf(_mast_lift_cur_m / LIFT_MAX_M, 0.0, 1.0)
		var hyd_n: float = 0.72 if (_engine_running and (absf(lift_in) > 0.05 or absf(tilt_in) > 0.05)) else (0.38 if _engine_running else 0.0)
		var vals: Array[float] = [rpm_n, lift_n, hyd_n]
		if _gauge_needles.size() >= 4:
			var fuel_n: float = clampf(_fuel_liters / FUEL_CAPACITY_L, 0.0, 1.0) if (_ignition_on or _engine_running) else 0.0
			vals.append(fuel_n)
		for ni: int in range(vals.size()):
			var piv: Node3D = _gauge_needles[ni]
			if is_instance_valid(piv):
				var deg: float = lerpf(125.0, -125.0, vals[ni])
				piv.rotation_degrees.y = lerpf(piv.rotation_degrees.y, deg, clampf(delta * 10.0, 0.0, 1.0))
	if _fuel_warn_lamp_mat != null:
		var warn_on: bool = (_ignition_on or _engine_running) and (_fuel_liters < FUEL_CAPACITY_L * 0.15)
		_fuel_warn_lamp_mat.emission_energy_multiplier = 2.2 if warn_on else 0.08

	_update_cockpit_camera(delta, false)


func _update_cockpit_camera(delta: float, immediate: bool = false) -> void:
	if not is_instance_valid(_head_rig) or not is_instance_valid(_cockpit_cam):
		return
	var t: float = 1.0 if immediate else clampf(delta * 10.5, 0.0, 1.0)
	var target_pos: Vector3 = COCKPIT_EYE_LOCAL
	var target_fov: float = COCKPIT_BASE_FOV
	var target_roll: float = 0.0

	if _camera_mode == CameraMode.CAB_FIRST_PERSON:
		var look_lean_dir: float = clampf(-_head_yaw_rad / deg_to_rad(32.0), -1.0, 1.0)
		if _peek_active:
			var side: float = _qa_peek_side if absf(_qa_peek_side) > 0.1 else (1.0 if look_lean_dir > 0.15 else -1.0)
			var raw_peek: Vector3 = COCKPIT_EYE_LOCAL + Vector3(side * 0.88, -0.02, -0.22)
			target_pos = _resolve_camera_collision_local(COCKPIT_EYE_LOCAL, raw_peek, 0.14)
			target_fov = COCKPIT_PEEK_FOV
			target_roll = -side * deg_to_rad(4.5)
		else:
			target_pos = COCKPIT_EYE_LOCAL + Vector3(look_lean_dir * 0.28, 0.0, -absf(look_lean_dir) * 0.06)
			target_fov = COCKPIT_BASE_FOV
			target_roll = -look_lean_dir * deg_to_rad(2.5)
		_cam_pos_cur = _cam_pos_cur.lerp(target_pos, t)
		_cam_roll_cur = lerpf(_cam_roll_cur, target_roll, t)
		_head_rig.position = _cam_pos_cur
		_head_rig.rotation = Vector3(0.0, _head_yaw_rad, 0.0)
		_cockpit_cam.position = Vector3.ZERO
		_cockpit_cam.rotation = Vector3(_head_pitch_rad, 0.0, _cam_roll_cur)
		_cockpit_cam.fov = lerpf(_cockpit_cam.fov, target_fov, t)
	elif _camera_mode == CameraMode.FORK_SIGHT:
		var raw_local: Vector3 = Vector3(-0.56, clampf(2.26 + _mast_lift_cur_m * 0.55, 2.26, 3.45), -0.42)
		target_pos = _resolve_camera_collision_local(Vector3(0.0, 2.05, -0.10), raw_local, 0.20)
		_cam_pos_cur = _cam_pos_cur.lerp(target_pos, t)
		_cam_roll_cur = lerpf(_cam_roll_cur, 0.0, t)
		var look_pt: Vector3 = Vector3(0.0, 0.10 + _mast_lift_cur_m * 0.95, -2.05)
		var base_basis: Basis = Transform3D.IDENTITY.looking_at(look_pt - _cam_pos_cur, Vector3.UP).basis
		var yaw_off: float = clampf(_head_yaw_rad, -0.75, 0.75)
		var pitch_off: float = clampf(_head_pitch_rad + 0.22, -0.45, 0.45)
		_head_rig.position = _cam_pos_cur
		_head_rig.basis = base_basis * Basis(Vector3.UP, yaw_off)
		_cockpit_cam.position = Vector3.ZERO
		_cockpit_cam.rotation = Vector3(pitch_off, 0.0, 0.0)
		_cockpit_cam.fov = lerpf(_cockpit_cam.fov, FORK_SIGHT_FOV, t)
	else:
		var pivot_local: Vector3 = Vector3(0.0, 1.32 + _mast_lift_cur_m * 0.25, -0.35)
		var orbit_pitch: float = clampf(_head_pitch_rad, -0.55, 0.30)
		var base_off: Vector3 = Vector3(-1.10, 1.30, 3.45)
		var raw_chase: Vector3 = pivot_local + (Basis(Vector3.UP, _head_yaw_rad) * Basis(Vector3.RIGHT, orbit_pitch)) * base_off
		target_pos = _resolve_camera_collision_local(pivot_local, raw_chase, 0.28)
		_cam_pos_cur = _cam_pos_cur.lerp(target_pos, t)
		_cam_roll_cur = lerpf(_cam_roll_cur, 0.0, t)
		var chase_look: Vector3 = Vector3(0.0, 1.10 + _mast_lift_cur_m * 0.25, -0.85)
		_head_rig.position = _cam_pos_cur
		_head_rig.basis = Transform3D.IDENTITY.looking_at(chase_look - _cam_pos_cur, Vector3.UP).basis
		_cockpit_cam.position = Vector3.ZERO
		_cockpit_cam.rotation = Vector3.ZERO
		_cockpit_cam.fov = lerpf(_cockpit_cam.fov, EXTERIOR_CHASE_FOV, t)


func _resolve_camera_collision_local(from_local: Vector3, to_local: Vector3, margin_m: float) -> Vector3:
	if not is_inside_tree():
		return to_local
	var world: World3D = get_world_3d()
	if world == null:
		return to_local
	var from_w: Vector3 = global_transform * from_local
	var to_w: Vector3 = global_transform * to_local
	var ray_vec: Vector3 = to_w - from_w
	var ray_len: float = ray_vec.length()
	if ray_len < 0.05:
		return to_local
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from_w, to_w, 1)
	var excl: Array[RID] = [get_rid()]
	if _player != null:
		excl.append(_player.get_rid())
	if is_instance_valid(_mast_body):
		excl.append(_mast_body.get_rid())
	if is_instance_valid(_carriage_body):
		excl.append(_carriage_body.get_rid())
	query.exclude = excl
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return to_local
	var hit_pos: Vector3 = hit["position"] as Vector3
	var hit_dist: float = from_w.distance_to(hit_pos)
	var safe_dist: float = clampf(hit_dist - margin_m, 0.15, ray_len)
	var safe_w: Vector3 = from_w + (ray_vec / ray_len) * safe_dist
	return global_transform.affine_inverse() * safe_w


func _update_lights_visuals() -> void:
	for sp: SpotLight3D in _headlight_spots:
		if is_instance_valid(sp):
			sp.visible = _headlights_on
			sp.light_energy = 16.0 if _headlights_on else 0.0
	if is_instance_valid(_fork_work_spot):
		_fork_work_spot.visible = _headlights_on
		_fork_work_spot.light_energy = 7.5 if _headlights_on else 0.0
	if _headlight_lens_mat != null:
		_headlight_lens_mat.emission_energy_multiplier = 1.65 if _headlights_on else 0.05
	if _beacon_dome_mat != null:
		_beacon_dome_mat.emission_energy_multiplier = 2.05 if _beacon_on else 0.15


func _on_carriage_body_entered(body: Node) -> void:
	if _audio_rig == null or not (_is_driven or _qa_override_active):
		return
	if body is FuelPalletBox3D:
		var rel_spd: float = 0.0
		if is_instance_valid(_carriage_body):
			rel_spd = (_carriage_body.linear_velocity - (body as RigidBody3D).linear_velocity).length()
		if rel_spd > 0.55:
			_audio_rig.play_fork_crate_thud()
		else:
			_audio_rig.play_fork_crate_scrape()


func _find_safe_exit_position() -> Vector3:
	var world: World3D = get_world_3d()
	var candidates: Array[Vector3] = [
		Vector3(-1.35, 0.25, 0.10),
		Vector3(1.35, 0.25, 0.10),
		Vector3(-1.35, 0.25, 0.85),
		Vector3(0.0, 0.25, 2.05),
		Vector3(0.0, 2.30, 0.25),
	]
	if world == null:
		return global_transform * candidates[0]

	var space_state: PhysicsDirectSpaceState3D = world.direct_space_state
	var excl: Array[RID] = [get_rid()]
	if is_instance_valid(_mast_body):
		excl.append(_mast_body.get_rid())
	if is_instance_valid(_carriage_body):
		excl.append(_carriage_body.get_rid())

	var center_origin: Vector3 = global_position + Vector3(0.0, 0.85, 0.0)
	for c_local: Vector3 in candidates:
		var cand_world: Vector3 = global_transform * c_local
		var q_side: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(center_origin, cand_world, 1)
		q_side.exclude = excl
		var h_side: Dictionary = space_state.intersect_ray(q_side)
		if not h_side.is_empty():
			continue
		var q_down: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			cand_world + Vector3(0.0, 1.1, 0.0),
			cand_world + Vector3(0.0, -3.5, 0.0),
			1
		)
		q_down.exclude = excl
		var h_down: Dictionary = space_state.intersect_ray(q_down)
		if not h_down.is_empty():
			var hp: Vector3 = h_down["position"] as Vector3
			return hp + Vector3(0.0, 0.04, 0.0)
	return global_position + Vector3(0.0, 2.30, 0.25)


class _ForkliftGaugeDialControl extends Control:
	var _title: String = ""
	var _units: String = ""
	var _font: Font = null
	var _redline: bool = false
	var _reserve_low: bool = false

	func setup(title_txt: String, units_txt: String, fnt: Font, has_redline: bool, has_reserve_low: bool = false) -> void:
		_title = title_txt
		_units = units_txt
		_font = fnt
		_redline = has_redline
		_reserve_low = has_reserve_low

	func _draw() -> void:
		var center: Vector2 = Vector2(64.0, 64.0)
		draw_circle(center, 60.0, Color("#181c18"))
		draw_circle(center, 52.0, Color("#e6dec3"))
		draw_arc(center, 52.0, 0.0, TAU, 36, Color("#2c322c"), 2.0)

		var start_ang: float = deg_to_rad(-90.0 - 125.0)
		var end_ang: float = deg_to_rad(-90.0 + 125.0)
		if _redline:
			var red_start: float = lerpf(start_ang, end_ang, 0.75)
			draw_arc(center, 45.0, red_start, end_ang, 14, Color("#c8221a"), 4.0)
		if _reserve_low:
			var res_end: float = lerpf(start_ang, end_ang, 0.16)
			draw_arc(center, 45.0, start_ang, res_end, 10, Color("#c8221a"), 4.5)

		var tick_count: int = 11
		for ti: int in range(tick_count):
			var frac: float = float(ti) / float(tick_count - 1)
			var ang: float = lerpf(start_ang, end_ang, frac)
			var dir: Vector2 = Vector2(cos(ang), sin(ang))
			var is_major: bool = (ti % 2) == 0
			var r_in: float = 37.0 if is_major else 42.0
			var r_out: float = 49.0
			var is_red: bool = (_redline and frac >= 0.75) or (_reserve_low and frac <= 0.16)
			var col: Color = Color("#c8221a") if is_red else Color("#141414")
			draw_line(center + dir * r_in, center + dir * r_out, col, 2.5 if is_major else 1.5)

		if _font != null:
			draw_string(_font, Vector2(14.0, 44.0), _title, HORIZONTAL_ALIGNMENT_CENTER, 100.0, 14, Color("#141414"))
			draw_string(_font, Vector2(14.0, 104.0), _units, HORIZONTAL_ALIGNMENT_CENTER, 100.0, 14, Color("#8a2016"))
		draw_circle(center, 6.0, Color("#202420"))
