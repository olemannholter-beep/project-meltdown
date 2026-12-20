@tool
class_name Lada2106Vehicle3D
extends RigidBody3D

## Drivable 1984 VAZ-2106 "Zhiguli" Lada Sedan for Sector 84.
## Uses a custom 4-wheel raycast suspension + surface-aware RWD tire model on Jolt Physics 3D,
## analytical BoxShape3D chassis proxies (trimesh=0), 100% physical 3D cockpit instruments,
## procedural inline-4 spatial audio, and seamless enter/exit handoff with TurbineHallPlayerController.

const CHASSIS_MASS_KG: float = 1045.0
const WHEEL_RADIUS: float = 0.305
const SUSP_REST_LEN: float = 0.34
const SUSP_MAX_TRAVEL: float = 0.24
const WHEEL_BASE_X: float = 0.68
const WHEEL_BASE_Y: float = 0.54
const WHEEL_BASE_Z: float = 1.212

const WHEEL_LOCAL_POSITIONS: Array[Vector3] = [
	Vector3(-WHEEL_BASE_X, WHEEL_BASE_Y, -WHEEL_BASE_Z), # 0: FL
	Vector3(WHEEL_BASE_X, WHEEL_BASE_Y, -WHEEL_BASE_Z),  # 1: FR
	Vector3(-WHEEL_BASE_X, WHEEL_BASE_Y, WHEEL_BASE_Z),  # 2: RL
	Vector3(WHEEL_BASE_X, WHEEL_BASE_Y, WHEEL_BASE_Z),   # 3: RR
]

const BASE_SPRING_K: float = 25500.0
const BASE_DAMP_COMPRESS: float = 3450.0
const BASE_DAMP_REBOUND: float = 2850.0
const ANTI_ROLL_FRONT: float = 3600.0
const ANTI_ROLL_REAR: float = 2500.0

const BASE_TIRE_MU: float = 1.32
const BASE_CORNERING_STIFFNESS: float = 4900.0
const BASE_MAX_DRIVE_FORCE: float = 6400.0
const SERVICE_BRAKE_FORCE: float = 10400.0
const HANDBRAKE_FORCE: float = 6400.0
const IDLE_RPM: float = 880.0
const REDLINE_RPM: float = 6400.0
const SHIFT_CLUTCH_DURATION: float = 0.26
const WALL_PROBE_LENGTH_M: float = 6.0
const CRANK_DURATION_SEC: float = 0.36
const FUEL_CAPACITY_L: float = 39.0
const FUEL_IDLE_LPS: float = 0.008
const FUEL_THROTTLE_LPS: float = 0.057
const FUEL_BOOST_LPS: float = 0.045
const BOOST_DRIVE_MULT: float = 2.05
const BOOST_THRUST_N: float = 2850.0
const BOOST_DRAIN_PER_SEC: float = 0.23
const BOOST_RECHARGE_PER_SEC: float = 0.16
const BOOST_DRIFT_RECHARGE_BONUS: float = 0.16
const BOOST_RELOCK_THRESHOLD: float = 0.22
const DRIFT_ANGLE_THRESHOLD_DEG: float = 10.0

const COCKPIT_EYE_LOCAL: Vector3 = Vector3(-0.35, 1.175, 0.08)
const COCKPIT_BASE_FOV: float = 72.0
const COCKPIT_FAST_FOV: float = 78.0
const COCKPIT_BOOST_FOV: float = 83.5
const COCKPIT_MOUSE_SENS: float = 0.0022
const COCKPIT_YAW_LIMIT_DEG: float = 115.0
const COCKPIT_PITCH_MIN_DEG: float = -36.0
const COCKPIT_PITCH_MAX_DEG: float = 34.0
const DOOR_INTERACT_RANGE_M: float = 3.8
const DASH_INTERACT_RANGE_M: float = 1.9

@export_range(0.5, 2.0, 0.05) var engine_power_scale: float = 1.00
@export_range(0.5, 1.8, 0.05) var tire_grip_scale: float = 0.84
@export_range(0.6, 1.8, 0.05) var suspension_stiffness_scale: float = 0.95

var _spawn_transform: Transform3D = Transform3D.IDENTITY
var _player: TurbineHallPlayerController = null
var _inventory_ctrl: PlayerInventoryController3D = null
var _exterior: ExteriorCompound3D = null
var _audio_rig: Lada2106AudioRig3D = null
var _trunk_inventory: InventoryContainer = null
var _trunk_cargo_triggers: Array[StaticBody3D] = []
var _trunk_cargo_visuals: Array[Dictionary] = [{}, {}]

var _head_rig: Node3D = null
var _cockpit_cam: Camera3D = null
var _cockpit_cam_attrs: CameraAttributesPractical = null
var _cockpit_listener: AudioListener3D = null

var _visual_root: Node3D = null
var _door_fl_pivot: Node3D = null
var _door_fr_pivot: Node3D = null
var _trunk_pivot: Node3D = null
var _trunk_cradle_strap_pivot: Node3D = null
var _fuel_flap_pivot: Node3D = null
var _fuel_cap_pivot: Node3D = null
var _fuel_cap_trigger: StaticBody3D = null
var _cargo_slots: Array = []
var _wiper_pivots: Array[Node3D] = []
var _wiper_stalk_pivot: Node3D = null
var _mirror_viewport: SubViewport = null
var _mirror_camera: Camera3D = null
var _mirror_cam_mount: Node3D = null
var _mirror_mat: StandardMaterial3D = null
var _glb_meshes: Array[MeshInstance3D] = []
var _owned_materials: Array[Material] = []
var _owned_textures: Array[Texture2D] = []
var _wheel_pivots: Array[Node3D] = []
var _wheel_spins: Array[Node3D] = []
var _steering_wheel: Node3D = null
var _speedo_needle: Node3D = null
var _tach_needle: Node3D = null
var _fuel_needle: Node3D = null
var _temp_needle: Node3D = null
var _boost_needle: Node3D = null
var _shifter_pivot: Node3D = null
var _handbrake_pivot: Node3D = null
var _ignition_key_pivot: Node3D = null
var _headlight_switch_pivot: Node3D = null
var _gear_label: Label3D = null
var _dash_backlight_mats: Array[StandardMaterial3D] = []
var _jewel_ign_mat: StandardMaterial3D = null
var _jewel_brake_mat: StandardMaterial3D = null
var _jewel_highbeam_mat: StandardMaterial3D = null
var _jewel_low_fuel_mat: StandardMaterial3D = null
var _jewel_boost_mat: StandardMaterial3D = null
var _headlight_lens_mat: StandardMaterial3D = null
var _taillight_lens_mat: StandardMaterial3D = null
var _brakelight_lens_mat: StandardMaterial3D = null
var _reverselight_lens_mat: StandardMaterial3D = null
var _headlight_spots: Array[SpotLight3D] = []
var _taillight_omni: OmniLight3D = null
var _exhaust_particles: GPUParticles3D = null
var _boost_flame_particles: GPUParticles3D = null
var _boost_tail_light: OmniLight3D = null
var _tire_slip_particles: Array[GPUParticles3D] = []
var _tire_slip_mats: Array[StandardMaterial3D] = []
var _interactables: Dictionary = {}

var _is_driven: bool = false
var _input_blocked: bool = false
var _ignition_on: bool = false
var _engine_running: bool = false
var _cranking: bool = false
var _crank_timer: float = 0.0
var _headlight_mode: int = 0 # 0=OFF, 1=LOW, 2=HIGH
var _park_brake_latched: bool = true
var _horn_active: bool = false

var _gear: int = 0 # -1=R, 0=N, 1..4
var _rpm: float = 0.0
var _speed_mps: float = 0.0
var _steer_norm: float = 0.0
var _effective_steer_rad: float = 0.0
var _wheel_spin_rad: float = 0.0
var _wheel_omega: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _wheel_spin_angles: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _wheel_slip_ratio: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _wheel_slip_angle: Array[float] = [0.0, 0.0, 0.0, 0.0]
var _fuel_liters: float = 22.0
var _fuel_level: float = 22.0 / 39.0
var _fuel_cap_open: bool = false
var _coolant_temp_c: float = 76.0
var _throttle_cur: float = 0.0
var _brake_cur: float = 0.0
var _handbrake_cur: bool = true
var _current_surface: int = 0
var _slip_intensity: float = 0.0
var _rear_slip_intensity: float = 0.0
var _drift_angle_deg: float = 0.0
var _drift_intensity: float = 0.0
var _is_drifting: bool = false
var _boost_charge: float = 1.0
var _boost_active: bool = false
var _boost_intensity: float = 0.0
var _boost_locked_out: bool = false
var _boost_flicker_acc: float = 0.0
var _headlight_flicker_timer: float = 0.0
var _headlight_flicker_dur: float = 0.55
var _headlight_flicker_mult: float = 1.0
var _cam_jolt_timer: float = 0.0
var _cam_jolt_dur: float = 0.42
var _cam_jolt_strength: float = 0.0

var _prev_comp: Array[float] = [0.10, 0.10, 0.10, 0.10]
var _wheel_comp: Array[float] = [0.10, 0.10, 0.10, 0.10]
var _wheel_grounded: Array[bool] = [false, false, false, false]
var _wheel_contact_pos: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var _wheel_surface: Array[int] = [0, 0, 0, 0]

# Acoustic & virtual 4-speed manual transmission state
var _shift_clutch_timer: float = 0.0
var _shift_from_rpm: float = IDLE_RPM
var _throttle_load: float = 0.0
var _overrun_intensity: float = 0.0
var _idle_lope_phase: float = 0.0
var _wall_probe_left: RayCast3D = null
var _wall_probe_right: RayCast3D = null
var _wall_prox_l: float = 0.0
var _wall_prox_r: float = 0.0
var _prev_surface: int = 0
var _prev_x_pos: float = 0.0
var _has_prev_x_pos: bool = false
var _bump_cooldown: float = 0.0
var _steer_creak_cooldown: float = 0.0
var _prev_steer_norm: float = 0.0
var _max_susp_comp_vel: float = 0.0
var _max_susp_comp: float = 0.0

var _head_yaw_rad: float = 0.0
var _head_pitch_rad: float = -0.08
var _head_sway: Vector3 = Vector3.ZERO
var _prev_local_vel: Vector3 = Vector3.ZERO

var _qa_override_active: bool = false
var _qa_throttle: float = 0.0
var _qa_brake: float = 0.0
var _qa_steer: float = 0.0
var _qa_handbrake: bool = false
var _qa_boost: bool = false

var _door_fl_open: bool = false
var _door_fr_open: bool = false
var _trunk_open: bool = false
var _wipers_on: bool = false
var _wiper_phase: float = 0.0
var _mirror_frame_acc: int = 0
var _qa_mirror_force: bool = false
var _tween_door_fl: Tween = null
var _tween_door_fr: Tween = null
var _tween_trunk: Tween = null
var _tween_strap: Tween = null
var _tween_fuel_cap: Tween = null


func _ready() -> void:
	mass = CHASSIS_MASS_KG
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0.0, 0.36, -0.06)
	linear_damp = 0.04
	angular_damp = 0.45
	can_sleep = false
	continuous_cd = true
	collision_layer = 1
	collision_mask = 1

	if not is_in_group("lada_vehicle_3d"):
		add_to_group("lada_vehicle_3d")

	_fuel_liters = clampf(GameState.lada_fuel_liters, 0.0, FUEL_CAPACITY_L)
	_fuel_level = _fuel_liters / FUEL_CAPACITY_L

	_spawn_transform = global_transform

	_build_analytical_chassis_colliders()

	var built: Dictionary = Lada2106CockpitBuilder.build_lada_visuals(self)
	_visual_root = built["visual_root"] as Node3D
	_door_fl_pivot = built["door_fl_pivot"] as Node3D
	_door_fr_pivot = built["door_fr_pivot"] as Node3D
	_trunk_pivot = built["trunk_pivot"] as Node3D
	_trunk_cradle_strap_pivot = built.get("trunk_cradle_strap_pivot") as Node3D
	_fuel_flap_pivot = built.get("fuel_flap_pivot") as Node3D
	_fuel_cap_pivot = built.get("fuel_cap_pivot") as Node3D
	_fuel_cap_trigger = built.get("fuel_cap_trigger") as StaticBody3D
	_cargo_slots = built["cargo_slots"] as Array
	_trunk_cargo_triggers.clear()
	for trig: Variant in built.get("trunk_cargo_triggers", []) as Array:
		if trig is StaticBody3D:
			_trunk_cargo_triggers.append(trig as StaticBody3D)

	if _trunk_inventory == null:
		_trunk_inventory = InventoryContainer.new()
		_trunk_inventory.name = "TrunkCargoInventory"
		add_child(_trunk_inventory)
		_trunk_inventory.initialize_slots(2, true)
		_trunk_inventory.inventory_changed.connect(_refresh_trunk_cargo_visuals)
	_wiper_pivots = built["wiper_pivots"] as Array[Node3D]
	_wiper_stalk_pivot = built["wiper_stalk_pivot"] as Node3D
	_mirror_viewport = built["mirror_viewport"] as SubViewport
	_mirror_camera = built["mirror_camera"] as Camera3D
	_mirror_cam_mount = built["mirror_cam_mount"] as Node3D
	_mirror_mat = built["mirror_mat"] as StandardMaterial3D
	_glb_meshes = built["glb_meshes"] as Array[MeshInstance3D]
	_owned_materials = built["materials"] as Array[Material]
	_owned_textures = built["textures"] as Array[Texture2D]
	_wheel_pivots = built["wheel_pivots"] as Array[Node3D]
	_wheel_spins = built["wheel_spins"] as Array[Node3D]
	_steering_wheel = built["steering_wheel"] as Node3D
	_speedo_needle = built["speedo_needle"] as Node3D
	_tach_needle = built["tach_needle"] as Node3D
	_fuel_needle = built["fuel_needle"] as Node3D
	_temp_needle = built["temp_needle"] as Node3D
	_boost_needle = built.get("boost_needle") as Node3D
	_shifter_pivot = built["shifter_pivot"] as Node3D
	_handbrake_pivot = built["handbrake_pivot"] as Node3D
	_ignition_key_pivot = built["ignition_key_pivot"] as Node3D
	_headlight_switch_pivot = built["headlight_switch_pivot"] as Node3D
	_gear_label = built["gear_label"] as Label3D
	_dash_backlight_mats = built["dash_backlight_mats"] as Array[StandardMaterial3D]
	_jewel_ign_mat = built["jewel_ign_mat"] as StandardMaterial3D
	_jewel_brake_mat = built["jewel_brake_mat"] as StandardMaterial3D
	_jewel_highbeam_mat = built["jewel_highbeam_mat"] as StandardMaterial3D
	_jewel_low_fuel_mat = built.get("jewel_low_fuel_mat") as StandardMaterial3D
	_jewel_boost_mat = built.get("jewel_boost_mat") as StandardMaterial3D
	_headlight_lens_mat = built["headlight_lens_mat"] as StandardMaterial3D
	_taillight_lens_mat = built["taillight_lens_mat"] as StandardMaterial3D
	_brakelight_lens_mat = built["brakelight_lens_mat"] as StandardMaterial3D
	_reverselight_lens_mat = built["reverselight_lens_mat"] as StandardMaterial3D
	_headlight_spots = built["headlight_spots"] as Array[SpotLight3D]
	_taillight_omni = built["taillight_omni"] as OmniLight3D
	_exhaust_particles = built["exhaust_particles"] as GPUParticles3D
	_boost_flame_particles = built.get("boost_flame_particles") as GPUParticles3D
	_boost_tail_light = built.get("boost_tail_light") as OmniLight3D
	_tire_slip_particles.clear()
	for sp_node: Variant in built.get("tire_slip_particles", []) as Array:
		if sp_node is GPUParticles3D:
			_tire_slip_particles.append(sp_node as GPUParticles3D)
	_tire_slip_mats.clear()
	for sp_mat: Variant in built.get("tire_slip_mats", []) as Array:
		if sp_mat is StandardMaterial3D:
			_tire_slip_mats.append(sp_mat as StandardMaterial3D)
	_interactables = built["interactables"] as Dictionary

	_head_rig = Node3D.new()
	_head_rig.name = "CockpitHeadRig"
	_head_rig.position = COCKPIT_EYE_LOCAL
	add_child(_head_rig)

	_cockpit_cam = Camera3D.new()
	_cockpit_cam.name = "CockpitCamera3D"
	_cockpit_cam.fov = COCKPIT_BASE_FOV
	_cockpit_cam.near = 0.05
	_cockpit_cam.far = 1150.0
	_cockpit_cam.rotation.x = _head_pitch_rad
	_cockpit_cam_attrs = SovietFilmPostPack.create_camera_attributes(false, 0.0)
	_cockpit_cam.attributes = _cockpit_cam_attrs
	_head_rig.add_child(_cockpit_cam)

	_cockpit_listener = AudioListener3D.new()
	_cockpit_listener.name = "CockpitAudioListener"
	_cockpit_cam.add_child(_cockpit_listener)

	_audio_rig = Lada2106AudioRig3D.new()
	_audio_rig.name = "Lada2106AudioRig3D"
	add_child(_audio_rig)

	# 6.0m lateral wall reflection RayCast3D probes for KPP-1 canopy & brick building slapback
	_wall_probe_left = RayCast3D.new()
	_wall_probe_left.name = "WallProbeLeft"
	_wall_probe_left.position = Vector3(-0.85, 1.05, 0.15)
	_wall_probe_left.target_position = Vector3(-WALL_PROBE_LENGTH_M, 0.0, 0.0)
	_wall_probe_left.collision_mask = 1
	_wall_probe_left.enabled = not Engine.is_editor_hint()
	_wall_probe_left.add_exception(self)
	add_child(_wall_probe_left)

	_wall_probe_right = RayCast3D.new()
	_wall_probe_right.name = "WallProbeRight"
	_wall_probe_right.position = Vector3(0.85, 1.05, 0.15)
	_wall_probe_right.target_position = Vector3(WALL_PROBE_LENGTH_M, 0.0, 0.0)
	_wall_probe_right.collision_mask = 1
	_wall_probe_right.enabled = not Engine.is_editor_hint()
	_wall_probe_right.add_exception(self)
	add_child(_wall_probe_right)

	if Engine.is_editor_hint():
		freeze = true

	if not Engine.is_editor_hint() and _trunk_inventory != null and _trunk_inventory.is_slot_empty(0):
		var starter_can: InventoryItemData = InventoryItemRegistry.get_item("soviet_jerrycan_20l")
		if starter_can != null:
			_trunk_inventory.add_item_with_state(starter_can, 1, {"fuel_liters": 12.0}, 0)

	_apply_headlight_state()
	_update_visual_cockpit(0.016)


func _exit_tree() -> void:
	for tw: Tween in [_tween_door_fl, _tween_door_fr, _tween_trunk, _tween_strap, _tween_fuel_cap]:
		if tw != null and tw.is_valid():
			tw.kill()
	_tween_door_fl = null
	_tween_door_fr = null
	_tween_trunk = null
	_tween_strap = null
	_tween_fuel_cap = null
	if is_instance_valid(_mirror_viewport):
		_mirror_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if is_instance_valid(_mirror_camera):
		_mirror_camera.environment = null
	if _mirror_mat != null:
		_mirror_mat.albedo_texture = null
		_mirror_mat.emission_texture = null
	_mirror_mat = null
	_mirror_camera = null
	_mirror_viewport = null
	_mirror_cam_mount = null
	for gm: MeshInstance3D in _glb_meshes:
		if is_instance_valid(gm) and gm.mesh != null:
			for si: int in range(gm.mesh.get_surface_count()):
				gm.set_surface_override_material(si, null)
	_glb_meshes.clear()
	for vis_d: Dictionary in _trunk_cargo_visuals:
		InventoryItemVisuals.cleanup_visual_dict(vis_d)
	_trunk_cargo_visuals.clear()
	_trunk_cargo_triggers.clear()
	if _trunk_inventory != null and _trunk_inventory.inventory_changed.is_connected(_refresh_trunk_cargo_visuals):
		_trunk_inventory.inventory_changed.disconnect(_refresh_trunk_cargo_visuals)
	_trunk_inventory = null
	_inventory_ctrl = null
	_cargo_slots.clear()
	_wiper_pivots.clear()
	_wiper_stalk_pivot = null
	_door_fl_pivot = null
	_door_fr_pivot = null
	_trunk_pivot = null
	_trunk_cradle_strap_pivot = null
	_fuel_flap_pivot = null
	_fuel_cap_pivot = null
	_fuel_cap_trigger = null
	if is_instance_valid(_cockpit_cam):
		_cockpit_cam.attributes = null
	_cockpit_cam_attrs = null
	_cockpit_cam = null
	_cockpit_listener = null
	_head_rig = null
	if is_instance_valid(_exhaust_particles):
		_exhaust_particles.emitting = false
		_exhaust_particles.process_material = null
		_exhaust_particles.draw_pass_1 = null
	_exhaust_particles = null
	if is_instance_valid(_boost_flame_particles):
		_boost_flame_particles.emitting = false
		_boost_flame_particles.process_material = null
		_boost_flame_particles.draw_pass_1 = null
	_boost_flame_particles = null
	_boost_tail_light = null
	for tsp: GPUParticles3D in _tire_slip_particles:
		if is_instance_valid(tsp):
			tsp.emitting = false
			tsp.process_material = null
			tsp.draw_pass_1 = null
	_tire_slip_particles.clear()
	_tire_slip_mats.clear()
	for dm: StandardMaterial3D in _dash_backlight_mats:
		if dm != null:
			dm.albedo_texture = null
			dm.emission_texture = null
	_dash_backlight_mats.clear()
	for om: Material in _owned_materials:
		if om is StandardMaterial3D:
			var sm: StandardMaterial3D = om as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
			sm.emission_texture = null
		elif om is ParticleProcessMaterial:
			var pm: ParticleProcessMaterial = om as ParticleProcessMaterial
			pm.color_ramp = null
			pm.scale_curve = null
	_owned_materials.clear()
	_owned_textures.clear()
	_wheel_pivots.clear()
	_wheel_spins.clear()
	_headlight_spots.clear()
	_interactables.clear()
	_player = null
	_exterior = null
	_audio_rig = null
	_wall_probe_left = null
	_wall_probe_right = null
	_visual_root = null
	_steering_wheel = null
	_speedo_needle = null
	_tach_needle = null
	_fuel_needle = null
	_temp_needle = null
	_boost_needle = null
	_shifter_pivot = null
	_handbrake_pivot = null
	_ignition_key_pivot = null
	_headlight_switch_pivot = null
	_gear_label = null
	_jewel_ign_mat = null
	_jewel_brake_mat = null
	_jewel_highbeam_mat = null
	_jewel_low_fuel_mat = null
	_jewel_boost_mat = null
	_headlight_lens_mat = null
	_taillight_lens_mat = null
	_brakelight_lens_mat = null
	_reverselight_lens_mat = null
	_taillight_omni = null


func setup_world_refs(player: TurbineHallPlayerController, exterior: ExteriorCompound3D, inv_ctrl: PlayerInventoryController3D = null) -> void:
	_player = player
	_exterior = exterior
	_inventory_ctrl = inv_ctrl


func set_spawn_transform(xf: Transform3D) -> void:
	_spawn_transform = xf
	global_transform = xf


func reset_to_parking_spot() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = _spawn_transform
	_gear = 0
	_steer_norm = 0.0
	_effective_steer_rad = 0.0
	_park_brake_latched = true
	_handbrake_cur = true
	_speed_mps = 0.0
	_prev_local_vel = Vector3.ZERO
	_head_sway = Vector3.ZERO
	_drift_angle_deg = 0.0
	_drift_intensity = 0.0
	_is_drifting = false
	_slip_intensity = 0.0
	_rear_slip_intensity = 0.0
	_throttle_cur = 0.0
	_brake_cur = 0.0
	_boost_charge = 1.0
	_boost_active = false
	_boost_intensity = 0.0
	_boost_locked_out = false
	_boost_flicker_acc = 0.0
	_headlight_flicker_timer = 0.0
	_headlight_flicker_mult = 1.0
	_cam_jolt_timer = 0.0
	_cam_jolt_strength = 0.0
	if is_instance_valid(_cockpit_cam):
		_cockpit_cam.rotation.z = 0.0
	for wi: int in range(4):
		_wheel_omega[wi] = 0.0
		_wheel_spin_angles[wi] = 0.0
		_wheel_slip_ratio[wi] = 0.0
		_wheel_slip_angle[wi] = 0.0


func is_driven() -> bool:
	return _is_driven


func get_audio_rig() -> Lada2106AudioRig3D:
	return _audio_rig


func get_player_ref() -> TurbineHallPlayerController:
	return _player


func get_gear() -> int:
	return _gear


func get_rpm() -> float:
	return _rpm


func set_input_blocked(blocked: bool) -> void:
	_input_blocked = blocked
	if blocked:
		_horn_active = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif _is_driven and not GameState.qa_smoke_mode and DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func set_headlight_mode(mode: int) -> void:
	_headlight_mode = posmod(mode, 3)
	_apply_headlight_state()


func get_headlight_mode() -> int:
	return _headlight_mode


func get_headlight_beam_info() -> Dictionary:
	var on_any: bool = _headlight_mode > 0
	var is_high: bool = _headlight_mode == 2
	var origin: Vector3 = global_transform * Vector3(0.0, 0.72, -2.05)
	var valid_n: int = 0
	var sum_p: Vector3 = Vector3.ZERO
	for sp: SpotLight3D in _headlight_spots:
		if is_instance_valid(sp):
			sum_p += sp.global_position
			valid_n += 1
	if valid_n > 0:
		origin = sum_p / float(valid_n)
	var tilt_rad: float = deg_to_rad(-1.6 if is_high else -5.2)
	var local_dir: Vector3 = Basis(Vector3.RIGHT, tilt_rad) * Vector3.FORWARD
	var world_dir: Vector3 = (global_transform.basis * local_dir).normalized()
	return {
		"active": on_any,
		"mode": _headlight_mode,
		"origin": origin,
		"dir": world_dir,
		"range": 88.0 if is_high else 52.0,
		"half_angle_rad": deg_to_rad(36.0 if is_high else 42.0),
		"flicker_mult": _headlight_flicker_mult,
	}


func trigger_headlight_flicker(duration: float = 0.55) -> void:
	_headlight_flicker_dur = maxf(0.15, duration)
	_headlight_flicker_timer = _headlight_flicker_dur
	_headlight_flicker_mult = 0.0


func trigger_camera_jolt(strength: float = 1.0, duration: float = 0.42) -> void:
	_cam_jolt_dur = maxf(0.10, duration)
	_cam_jolt_timer = _cam_jolt_dur
	_cam_jolt_strength = clampf(strength, 0.1, 2.0)


func is_headlight_flicker_active() -> bool:
	return _headlight_flicker_timer > 0.0


func is_camera_jolt_active() -> bool:
	return _cam_jolt_timer > 0.0


func set_ignition_running(running: bool) -> void:
	_ignition_on = running
	_engine_running = running and (_fuel_liters > 0.001)
	_cranking = false
	_rpm = IDLE_RPM if _engine_running else 0.0


func get_fuel_liters() -> float:
	return _fuel_liters


func get_fuel_capacity() -> float:
	return FUEL_CAPACITY_L


func get_fuel_fraction() -> float:
	return clampf(_fuel_liters / FUEL_CAPACITY_L, 0.0, 1.0)


func set_fuel_liters(liters: float) -> void:
	_fuel_liters = clampf(liters, 0.0, FUEL_CAPACITY_L)
	_fuel_level = _fuel_liters / FUEL_CAPACITY_L
	if _fuel_liters <= 0.001:
		_fuel_liters = 0.0
		_fuel_level = 0.0
		_engine_running = false
	GameState.set_vehicle_fuel("lada_2106", _fuel_liters, FUEL_CAPACITY_L)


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
	var flap_y: float = 105.0 if open_on else 0.0
	var cap_pos: Vector3 = Vector3(0.028, -0.050, 0.022) if open_on else Vector3(0.012, 0.0, 0.0)
	var cap_rot: Vector3 = Vector3(0.0, 0.0, -52.0) if open_on else Vector3.ZERO
	if immediate:
		if is_instance_valid(_fuel_flap_pivot):
			_fuel_flap_pivot.rotation_degrees.y = flap_y
		if is_instance_valid(_fuel_cap_pivot):
			_fuel_cap_pivot.position = cap_pos
			_fuel_cap_pivot.rotation_degrees = cap_rot
	else:
		_tween_fuel_cap = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if is_instance_valid(_fuel_flap_pivot):
			_tween_fuel_cap.tween_property(_fuel_flap_pivot, "rotation_degrees:y", flap_y, 0.28)
		if is_instance_valid(_fuel_cap_pivot):
			_tween_fuel_cap.tween_property(_fuel_cap_pivot, "position", cap_pos, 0.24)
			_tween_fuel_cap.tween_property(_fuel_cap_pivot, "rotation_degrees", cap_rot, 0.24)
		if _audio_rig != null:
			_audio_rig.play_fuel_cap_clink()


func toggle_fuel_cap() -> void:
	set_fuel_cap_open(not _fuel_cap_open, false)


func get_fuel_cap_world_position() -> Vector3:
	if is_instance_valid(_fuel_cap_trigger):
		return _fuel_cap_trigger.global_position
	return global_transform * Vector3(0.835, 0.750, 1.495)


func qa_set_inputs(throttle: float, brake: float, steer: float, handbrake: bool, boost: bool = false) -> void:
	_qa_override_active = true
	_qa_throttle = clampf(throttle, 0.0, 1.0)
	_throttle_cur = _qa_throttle
	_qa_brake = clampf(brake, 0.0, 1.0)
	_qa_steer = clampf(steer, -1.0, 1.0)
	_qa_handbrake = handbrake
	_qa_boost = boost


func qa_clear_inputs() -> void:
	_qa_override_active = false
	_qa_throttle = 0.0
	_throttle_cur = 0.0
	_qa_brake = 0.0
	_qa_steer = 0.0
	_qa_handbrake = false
	_qa_boost = false


func qa_get_cockpit_camera() -> Camera3D:
	return _cockpit_cam


func qa_set_visual_pose(
	world_pos: Vector3,
	yaw_deg: float,
	speed_mps: float,
	steer_norm: float,
	rpm: float,
	gear: int,
	headlight_mode: int,
	ignition_on: bool,
	park_brake: bool,
	brake_cur: float = 0.0,
	trunk_open: bool = false,
	door_fl_open: bool = false,
	wipers_on: bool = false,
	mirror_preview: bool = false,
	wiper_phase_override: float = -1.0
) -> void:
	freeze = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(yaw_deg), 0.0)), world_pos)
	_speed_mps = speed_mps
	_steer_norm = clampf(steer_norm, -1.0, 1.0)
	_rpm = rpm
	_gear = gear
	_ignition_on = ignition_on
	_engine_running = ignition_on
	_cranking = false
	_park_brake_latched = park_brake
	_handbrake_cur = park_brake
	_brake_cur = brake_cur
	_trunk_open = trunk_open
	_door_fl_open = door_fl_open
	_wipers_on = wipers_on
	_wiper_phase = wiper_phase_override if wiper_phase_override >= 0.0 else (0.95 if wipers_on else 0.0)
	_qa_mirror_force = mirror_preview
	if is_instance_valid(_trunk_pivot):
		_trunk_pivot.rotation_degrees.x = -68.0 if trunk_open else 0.0
	_sync_trunk_cargo_triggers()
	if is_instance_valid(_door_fl_pivot):
		_door_fl_pivot.rotation_degrees.y = -58.0 if door_fl_open else 0.0
	for wi: int in range(4):
		_wheel_comp[wi] = 0.105
		_prev_comp[wi] = 0.105
		_wheel_grounded[wi] = true
	set_headlight_mode(headlight_mode)
	_update_visual_cockpit(0.016)
	_update_rear_view_mirror(true)


func qa_get_state() -> Dictionary:
	var grounded_cnt: int = 0
	for g: bool in _wheel_grounded:
		if g:
			grounded_cnt += 1
	return {
		"driven": _is_driven,
		"engine_running": _engine_running,
		"ignition_on": _ignition_on,
		"gear": _gear,
		"rpm": _rpm,
		"speed_mps": _speed_mps,
		"speed_kmh": absf(_speed_mps) * 3.6,
		"grounded_wheels": grounded_cnt,
		"surface": _current_surface,
		"upright_dot": global_transform.basis.y.dot(Vector3.UP),
		"headlight_mode": _headlight_mode,
		"park_brake": _park_brake_latched,
		"fuel_liters": _fuel_liters,
		"fuel_capacity": FUEL_CAPACITY_L,
		"fuel_cap_open": _fuel_cap_open,
		"low_fuel_warning": (_ignition_on and _fuel_liters < FUEL_CAPACITY_L * 0.15),
		"drift_angle_deg": _drift_angle_deg,
		"is_drifting": _is_drifting,
		"drift_intensity": _drift_intensity,
		"slip_intensity": _slip_intensity,
		"rear_slip_intensity": _rear_slip_intensity,
		"boost_active": _boost_active,
		"boost_charge": _boost_charge,
		"boost_intensity": _boost_intensity,
		"boost_locked_out": _boost_locked_out,
		"rear_wheel_omega_avg": (_wheel_omega[2] + _wheel_omega[3]) * 0.5,
		"global_position": global_position,
	}


func get_snow_interaction_snapshot() -> Dictionary:
	return {
		"pos": global_position,
		"vel": linear_velocity,
		"fwd": -global_transform.basis.z,
		"speed_mps": absf(_speed_mps),
		"slip": maxf(_slip_intensity, _rear_slip_intensity),
		"grounded": _wheel_grounded,
		"contacts": _wheel_contact_pos,
		"surfaces": _wheel_surface,
		"horn": _horn_active,
		"rpm": _rpm,
		"throttle": _throttle_cur,
		"boost": _boost_active,
	}


func get_door_approach_transform() -> Transform3D:
	var side_pos: Vector3 = global_transform * Vector3(-2.35, 0.02, 0.08)
	var look_pos: Vector3 = global_transform * Vector3(-0.30, 0.90, 0.05)
	var dir: Vector3 = (look_pos - side_pos)
	dir.y = 0.0
	var b: Basis = Basis.IDENTITY
	if dir.length_squared() > 0.001:
		b = Transform3D.IDENTITY.looking_at(dir.normalized(), Vector3.UP).basis
	return Transform3D(b, side_pos)


func enter_vehicle(player: TurbineHallPlayerController) -> void:
	if _is_driven or player == null:
		return
	_player = player
	_is_driven = true
	_input_blocked = false
	_head_yaw_rad = 0.0
	_head_pitch_rad = -0.08
	if _head_rig != null:
		_head_rig.rotation = Vector3.ZERO
	if _cockpit_cam != null:
		_cockpit_cam.rotation.x = _head_pitch_rad
		_cockpit_cam.current = true
	if _cockpit_listener != null:
		_cockpit_listener.current = true

	# Auto-enable low-beam headlights on entry if currently off; stay ON when exiting.
	if _headlight_mode == 0:
		set_headlight_mode(1)

	_player.set_vehicle_mode(true)
	if _inventory_ctrl != null:
		_inventory_ctrl.set_vehicle_stowed(true)
	if not GameState.qa_smoke_mode and DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		_animate_driver_door_enter()
	if _audio_rig != null:
		_audio_rig.play_door_clunk()


func exit_vehicle() -> bool:
	if not _is_driven or _player == null:
		return false
	if maxf(absf(_speed_mps), linear_velocity.length()) > 5.8:
		# Safety auto-brake above safe step-out speed instead of tossing player mid-highway
		_park_brake_latched = true
		return false

	_park_brake_latched = true
	_horn_active = false
	_is_driven = false
	_input_blocked = false

	var exit_pos: Vector3 = _find_safe_exit_position()
	if _cockpit_listener != null:
		_cockpit_listener.clear_current()
	_player.global_position = exit_pos
	_player.orient_toward(global_position + Vector3(0.0, 0.85, 0.0))
	_player.set_vehicle_mode(false)
	if _inventory_ctrl != null:
		_inventory_ctrl.set_vehicle_stowed(false)
	if not GameState.qa_smoke_mode and DisplayServer.get_name() != "headless":
		_animate_driver_door_enter()
	if is_instance_valid(_mirror_viewport):
		_mirror_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED

	if _audio_rig != null:
		_audio_rig.play_door_clunk()
	return true


func exit_vehicle_for_warp() -> void:
	if not _is_driven or _player == null:
		return
	_park_brake_latched = true
	_horn_active = false
	_is_driven = false
	_input_blocked = false
	if _cockpit_listener != null:
		_cockpit_listener.clear_current()
	_player.set_vehicle_mode(false)
	if _inventory_ctrl != null:
		_inventory_ctrl.set_vehicle_stowed(false)


func _build_analytical_chassis_colliders() -> void:
	# 6 analytical Jolt BoxShape3D proxies (trimesh=0) leaving rear trunk well
	# (Y > 0.46, Z = +1.10..+1.96, X = -0.60..+0.60) genuinely hollow for live raycasts!
	var specs: Array[Array] = [
		["ChassisFrontMidProxy", Vector3(1.56, 0.56, 3.13), Vector3(0.0, 0.62, -0.465)],
		["ChassisTrunkFloorProxy", Vector3(1.56, 0.13, 0.93), Vector3(0.0, 0.385, 1.565)],
		["ChassisTrunkLeftWallProxy", Vector3(0.18, 0.43, 0.93), Vector3(-0.69, 0.665, 1.565)],
		["ChassisTrunkRightWallProxy", Vector3(0.18, 0.43, 0.93), Vector3(0.69, 0.665, 1.565)],
		["ChassisRearValanceProxy", Vector3(1.20, 0.17, 0.09), Vector3(0.0, 0.535, 2.005)],
		["ChassisCabinProxy", Vector3(1.40, 0.48, 1.96), Vector3(0.0, 1.13, 0.14)],
	]
	for sp: Array in specs:
		var cs: CollisionShape3D = CollisionShape3D.new()
		cs.name = str(sp[0])
		var bs: BoxShape3D = BoxShape3D.new()
		bs.size = sp[1] as Vector3
		cs.shape = bs
		cs.position = sp[2] as Vector3
		add_child(cs)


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
		_cycle_headlights()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("vehicle_ignition"):
		_toggle_ignition()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("vehicle_park_brake"):
		_toggle_park_brake()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("vehicle_wipers"):
		toggle_wipers()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("vehicle_recenter_view"):
		_head_yaw_rad = 0.0
		_head_pitch_rad = 0.0
		if _head_rig != null:
			_head_rig.rotation.y = 0.0
		if _cockpit_cam != null:
			_cockpit_cam.rotation.x = 0.0
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("vehicle_dash_click"):
		var vp_d: Viewport = get_viewport()
		var scr_c: Vector2 = vp_d.get_visible_rect().size * 0.5 if vp_d != null else Vector2.ZERO
		var dash_tag: String = _raycast_interactable_from_camera(_cockpit_cam, scr_c, DASH_INTERACT_RANGE_M)
		if dash_tag.begins_with("dash_"):
			_activate_dash_control(dash_tag, true)
			get_viewport().set_input_as_handled()
			return
	elif event.is_action_released("vehicle_dash_click"):
		_horn_active = false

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
				var dash_tag: String = _raycast_interactable_from_camera(_cockpit_cam, mb.position, DASH_INTERACT_RANGE_M)
				if dash_tag.begins_with("dash_"):
					_activate_dash_control(dash_tag, true)
					get_viewport().set_input_as_handled()
					return
				if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
					Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
					get_viewport().set_input_as_handled()
					return
			else:
				_horn_active = false

	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
			return
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var yaw_limit: float = deg_to_rad(COCKPIT_YAW_LIMIT_DEG)
		_head_yaw_rad = clampf(_head_yaw_rad - mm.relative.x * COCKPIT_MOUSE_SENS, -yaw_limit, yaw_limit)
		_head_pitch_rad = clampf(
			_head_pitch_rad - mm.relative.y * COCKPIT_MOUSE_SENS,
			deg_to_rad(COCKPIT_PITCH_MIN_DEG),
			deg_to_rad(COCKPIT_PITCH_MAX_DEG)
		)
		if _head_rig != null:
			_head_rig.rotation.y = _head_yaw_rad
		if _cockpit_cam != null:
			_cockpit_cam.rotation.x = _head_pitch_rad
		get_viewport().set_input_as_handled()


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
	var tag: String = _raycast_interactable_from_camera(pcam, screen_pt, DOOR_INTERACT_RANGE_M)
	if tag == "door_enter":
		enter_vehicle(_player)
		get_viewport().set_input_as_handled()
	elif tag == "door_pass_toggle":
		toggle_pass_door()
		get_viewport().set_input_as_handled()
	elif tag == "trunk_toggle":
		toggle_trunk()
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
	if _player != null:
		query.exclude = [_player.get_rid(), get_rid()]
	else:
		query.exclude = [get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return ""
	var col: CollisionObject3D = hit.get("collider") as CollisionObject3D
	if col == null:
		return ""
	return str(_interactables.get(col.get_rid(), ""))


func _activate_dash_control(tag: String, pressed: bool) -> void:
	if not pressed:
		return
	match tag:
		"dash_ignition":
			_toggle_ignition()
		"dash_headlights":
			_cycle_headlights()
		"dash_handbrake":
			_toggle_park_brake()
		"dash_horn":
			_horn_active = true
		"dash_wipers":
			toggle_wipers()


func is_trunk_open() -> bool:
	return _trunk_open


func is_wipers_on() -> bool:
	return _wipers_on


func get_cargo_slots() -> Array:
	return _cargo_slots


func toggle_trunk() -> void:
	_trunk_open = not _trunk_open
	_sync_trunk_cargo_triggers()
	if is_instance_valid(_trunk_pivot):
		if _tween_trunk != null and _tween_trunk.is_valid():
			_tween_trunk.kill()
		var target_x: float = -68.0 if _trunk_open else 0.0
		_tween_trunk = create_tween().set_trans(Tween.TRANS_BACK if _trunk_open else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_tween_trunk.tween_property(_trunk_pivot, "rotation_degrees:x", target_x, 0.48)
	if _audio_rig != null:
		_audio_rig.play_door_clunk()


func _sync_trunk_cargo_triggers() -> void:
	for tb: StaticBody3D in _trunk_cargo_triggers:
		if is_instance_valid(tb) and tb.get_child_count() > 0:
			var cs: CollisionShape3D = tb.get_child(0) as CollisionShape3D
			if cs != null:
				cs.disabled = not _trunk_open


func get_trunk_inventory() -> InventoryContainer:
	return _trunk_inventory


func try_interact_trunk_cargo_slot(slot_idx: int, inv: PlayerInventoryController3D) -> bool:
	if not _trunk_open or _trunk_inventory == null or inv == null:
		return false
	var target_idx: int = clampi(slot_idx, 0, 1)
	var sl: InventorySlot = _trunk_inventory.get_slot(target_idx)
	var held: InventoryItemData = inv.get_active_held_item()
	if held != null:
		if sl == null:
			return false
		var held_state: Dictionary = inv.get_active_held_state()
		if sl.is_empty() or sl.can_stack(held, held_state):
			var leftover: int = sl.add_to_stack(held, 1, held_state)
			if leftover == 0:
				inv.consume_active_held_one()
				if target_idx == 0:
					_animate_trunk_strap(true)
				_trunk_inventory.item_added.emit(held, 1)
				_trunk_inventory.inventory_changed.emit()
				if _audio_rig != null:
					if target_idx == 0:
						_audio_rig.play_trunk_strap_latch()
					else:
						_audio_rig.play_door_clunk()
				return true
		return false
	else:
		if sl == null or sl.is_empty():
			var alt_idx: int = 1 - target_idx
			var alt_sl: InventorySlot = _trunk_inventory.get_slot(alt_idx)
			if alt_sl != null and not alt_sl.is_empty():
				target_idx = alt_idx
				sl = alt_sl
		if sl == null or sl.is_empty():
			return false
		var taken_item: InventoryItemData = sl.item
		var taken_state: Dictionary = sl.item_state.duplicate(true)
		var rem_pick: int = inv.try_pickup_item(taken_item, 1, taken_state)
		if rem_pick == 0:
			if target_idx == 0:
				_animate_trunk_strap(false)
			_trunk_inventory.remove_at(target_idx, 1)
			if _audio_rig != null:
				if target_idx == 0:
					_audio_rig.play_trunk_strap_latch()
				else:
					_audio_rig.play_door_clunk()
			return true
		return false


func _animate_trunk_strap(fastened: bool, immediate: bool = false) -> void:
	if not is_instance_valid(_trunk_cradle_strap_pivot):
		return
	if _tween_strap != null and _tween_strap.is_valid():
		_tween_strap.kill()
	_tween_strap = null
	var target_x: float = 0.0 if fastened else -68.0
	if immediate:
		_trunk_cradle_strap_pivot.rotation_degrees.x = target_x
	else:
		_tween_strap = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_tween_strap.tween_property(_trunk_cradle_strap_pivot, "rotation_degrees:x", target_x, 0.28)


func _refresh_trunk_cargo_visuals() -> void:
	if _trunk_inventory == null:
		return
	var slot0_filled: bool = not _trunk_inventory.is_slot_empty(0)
	if _tween_strap == null or not _tween_strap.is_valid():
		_animate_trunk_strap(slot0_filled, true)
	for ci: int in range(mini(_cargo_slots.size(), 2)):
		if ci < _trunk_cargo_visuals.size():
			InventoryItemVisuals.cleanup_visual_dict(_trunk_cargo_visuals[ci])
			_trunk_cargo_visuals[ci] = {}
		var marker: Marker3D = _cargo_slots[ci] as Marker3D
		if not is_instance_valid(marker):
			continue
		var sl: InventorySlot = _trunk_inventory.get_slot(ci)
		if sl == null or sl.is_empty():
			continue
		var built_vis: Dictionary = InventoryItemVisuals.build_item_visual(sl.item, false)
		var vis_root: Node3D = built_vis.get("root") as Node3D
		if vis_root != null:
			vis_root.scale = sl.item.world_scale * 0.85
			vis_root.position = Vector3(0.0, sl.item.proxy_size.y * 0.42 + (0.018 if sl.item.id == "soviet_jerrycan_20l" else 0.0), 0.0)
			if sl.item.id == "soviet_jerrycan_20l":
				vis_root.rotation_degrees = Vector3(0.0, 90.0, 0.0)
				var liters: float = float(sl.item_state.get("fuel_liters", 12.0))
				InventoryItemVisuals.update_jerrycan_visual_fuel(built_vis, liters)
			marker.add_child(vis_root)
		if ci < _trunk_cargo_visuals.size():
			_trunk_cargo_visuals[ci] = built_vis


func toggle_pass_door() -> void:
	_door_fr_open = not _door_fr_open
	if is_instance_valid(_door_fr_pivot):
		if _tween_door_fr != null and _tween_door_fr.is_valid():
			_tween_door_fr.kill()
		var target_y: float = 58.0 if _door_fr_open else 0.0
		_tween_door_fr = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_tween_door_fr.tween_property(_door_fr_pivot, "rotation_degrees:y", target_y, 0.38)
	if _audio_rig != null:
		_audio_rig.play_door_clunk()


func toggle_wipers() -> void:
	_wipers_on = not _wipers_on
	if _audio_rig != null:
		_audio_rig.play_switch_click()


func _animate_driver_door_enter() -> void:
	if not is_instance_valid(_door_fl_pivot):
		return
	if _tween_door_fl != null and _tween_door_fl.is_valid():
		_tween_door_fl.kill()
	_tween_door_fl = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween_door_fl.tween_property(_door_fl_pivot, "rotation_degrees:y", -52.0, 0.22)
	_tween_door_fl.tween_property(_door_fl_pivot, "rotation_degrees:y", 0.0, 0.26).set_ease(Tween.EASE_IN)


func _cycle_headlights() -> void:
	_headlight_mode = (_headlight_mode + 1) % 3
	_apply_headlight_state()
	if _audio_rig != null:
		_audio_rig.play_switch_click()


func _toggle_ignition() -> void:
	if _ignition_on:
		_ignition_on = false
		_engine_running = false
		_cranking = false
	else:
		_ignition_on = true
		_cranking = true
		_crank_timer = 0.0
	if _audio_rig != null:
		_audio_rig.play_switch_click()


func _toggle_park_brake() -> void:
	_park_brake_latched = not _park_brake_latched
	if _audio_rig != null:
		_audio_rig.play_gear_shift()


func _apply_headlight_state() -> void:
	var is_low: bool = _headlight_mode == 1
	var is_high: bool = _headlight_mode == 2
	var on_any: bool = _headlight_mode > 0

	for i: int in range(_headlight_spots.size()):
		var sp: SpotLight3D = _headlight_spots[i]
		if is_instance_valid(sp):
			sp.visible = on_any
			sp.shadow_enabled = on_any
			sp.light_energy = 22.0 if is_low else (38.0 if is_high else 0.0)
			sp.light_volumetric_fog_energy = 2.25 if is_low else (3.35 if is_high else 0.0)
			sp.spot_range = 52.0 if is_low else 88.0
			sp.spot_angle = 42.0 if is_low else 36.0
			sp.rotation_degrees.x = -5.2 if is_low else -1.6

	if _headlight_lens_mat != null:
		_headlight_lens_mat.emission_energy_multiplier = 1.65 if is_low else (2.45 if is_high else 0.05)

	var dash_em: float = 0.95 if on_any else (0.35 if _ignition_on else 0.0)
	for dm: StandardMaterial3D in _dash_backlight_mats:
		if dm != null:
			dm.emission_energy_multiplier = dash_em

	if _jewel_highbeam_mat != null:
		_jewel_highbeam_mat.emission_energy_multiplier = 1.85 if is_high else 0.0

	if _headlight_switch_pivot != null:
		_headlight_switch_pivot.rotation_degrees.x = -18.0 if is_low else (-32.0 if is_high else 14.0)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or not is_inside_tree():
		return

	var inputs: Dictionary = _read_driving_inputs(delta)
	var throttle_in: float = float(inputs["throttle"])
	var brake_in: float = float(inputs["brake"])
	var steer_in: float = float(inputs["steer"])
	var handbrake_in: bool = bool(inputs["handbrake"])
	var boost_in: bool = bool(inputs["boost"])

	_throttle_cur = throttle_in
	_brake_cur = brake_in
	_handbrake_cur = handbrake_in or _park_brake_latched

	var b: Basis = global_transform.basis
	var fwd_vec: Vector3 = -b.z
	var up_vec: Vector3 = b.y
	_speed_mps = linear_velocity.dot(fwd_vec)
	var speed_kmh: float = absf(_speed_mps) * 3.6
	var local_vel: Vector3 = b.inverse() * linear_velocity
	var speed_total: float = linear_velocity.length()

	var dyn: Dictionary = _step_boost_fuel_and_transmission(
		delta, throttle_in, brake_in, steer_in, boost_in, speed_kmh, speed_total, local_vel
	)
	var beta_rad: float = float(dyn["beta_rad"])
	var steer_angle_rad: float = float(dyn["steer_angle_rad"])

	var susp_forces: Array[float] = _step_raycast_suspension(delta, up_vec)
	if susp_forces.is_empty():
		return

	_step_tire_forces_and_stability(
		delta, b, fwd_vec, up_vec, speed_kmh, speed_total,
		throttle_in, steer_in, handbrake_in, beta_rad, steer_angle_rad, susp_forces
	)
	_step_rpm_cockpit_and_audio(delta, local_vel, speed_kmh)


func _read_driving_inputs(delta: float) -> Dictionary:
	var throttle_in: float = 0.0
	var brake_in: float = 0.0
	var steer_in: float = 0.0
	var handbrake_in: bool = false
	var boost_in: bool = false

	if _qa_override_active:
		throttle_in = _qa_throttle
		brake_in = _qa_brake
		steer_in = _qa_steer
		handbrake_in = _qa_handbrake
		boost_in = _qa_boost
	elif _is_driven and not _input_blocked and not GameState.qa_smoke_mode:
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
			throttle_in = 1.0
		throttle_in = maxf(throttle_in, InputRouter.get_trigger_right())
		if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
			brake_in = 1.0
		brake_in = maxf(brake_in, InputRouter.get_trigger_left())
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
			steer_in += 1.0
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
			steer_in -= 1.0
		steer_in = clampf(steer_in - InputRouter.get_left_stick_x(), -1.0, 1.0)
		handbrake_in = Input.is_action_pressed("vehicle_handbrake")
		boost_in = Input.is_action_pressed("vehicle_boost")
		if Input.is_action_pressed("vehicle_horn"):
			_horn_active = true
		elif not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not Input.is_action_pressed("vehicle_dash_click"):
			_horn_active = false
		if InputRouter.is_gamepad_mode():
			var look_rad: Vector2 = InputRouter.get_look_delta_rad(delta, 0.85)
			if look_rad.length_squared() > 0.0000001:
				var yaw_lim: float = deg_to_rad(COCKPIT_YAW_LIMIT_DEG)
				_head_yaw_rad = clampf(_head_yaw_rad - look_rad.x, -yaw_lim, yaw_lim)
				_head_pitch_rad = clampf(
					_head_pitch_rad - look_rad.y,
					deg_to_rad(COCKPIT_PITCH_MIN_DEG),
					deg_to_rad(COCKPIT_PITCH_MAX_DEG)
				)
				if _head_rig != null:
					_head_rig.rotation.y = _head_yaw_rad
				if _cockpit_cam != null:
					_cockpit_cam.rotation.x = _head_pitch_rad
	else:
		_horn_active = false

	# Auto-crank when pressing gas/reverse while seated and ignition is off (or stalled dry)
	if (_is_driven or _qa_override_active) and (throttle_in > 0.1 or brake_in > 0.1):
		if not _ignition_on and not _cranking:
			_ignition_on = true
			_cranking = true
			_crank_timer = 0.0
		elif _ignition_on and not _engine_running and not _cranking:
			_cranking = true
			_crank_timer = 0.0
		if _park_brake_latched and (throttle_in > 0.1 or brake_in > 0.1) and not handbrake_in:
			_park_brake_latched = false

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
				if _audio_rig != null and (_is_driven or _qa_override_active):
					_audio_rig.play_dry_crank_burst()

	return {
		"throttle": throttle_in,
		"brake": brake_in,
		"steer": steer_in,
		"handbrake": handbrake_in,
		"boost": boost_in,
	}


func _step_boost_fuel_and_transmission(
	delta: float,
	throttle_in: float,
	brake_in: float,
	steer_in: float,
	boost_in: bool,
	speed_kmh: float,
	speed_total: float,
	local_vel: Vector3
) -> Dictionary:
	# Forsazh Boost State Machine (Shift key: 1.95x torque, recharges faster while drifting!)
	if _boost_locked_out and _boost_charge >= BOOST_RELOCK_THRESHOLD:
		_boost_locked_out = false
	var can_boost: bool = _engine_running and not freeze and not _handbrake_cur and _brake_cur < 0.1 and _gear >= 1 and _throttle_cur > 0.1
	var prev_boost: bool = _boost_active
	_boost_active = boost_in and can_boost and not _boost_locked_out and _boost_charge > 0.001
	if _boost_active:
		_boost_charge = maxf(0.0, _boost_charge - BOOST_DRAIN_PER_SEC * delta)
		if _boost_charge <= 0.005:
			_boost_charge = 0.0
			_boost_locked_out = true
			_boost_active = false
		_boost_intensity = move_toward(_boost_intensity, 1.0, delta * 9.0)
	else:
		var recharge_rate: float = BOOST_RECHARGE_PER_SEC + (BOOST_DRIFT_RECHARGE_BONUS if _is_drifting else 0.0)
		_boost_charge = minf(1.0, _boost_charge + recharge_rate * delta)
		_boost_intensity = move_toward(_boost_intensity, 0.0, delta * 6.5)

	if _boost_active and not prev_boost and _audio_rig != null and (_is_driven or _qa_override_active):
		_audio_rig.play_boost_ignite()
		if _is_driven:
			InputRouter.rumble(0.42, 0.72, 0.16)

	# Real Fuel Consumption (0.008 L/s idle + 0.057 L/s * throttle/reverse + 0.045 L/s boost) & Empty-Tank Stall
	if _engine_running and not freeze:
		var drive_load: float = throttle_in if _gear >= 0 else brake_in
		var boost_fuel: float = FUEL_BOOST_LPS if _boost_active else 0.0
		var burn: float = (FUEL_IDLE_LPS + FUEL_THROTTLE_LPS * drive_load + boost_fuel) * delta
		if burn > 0.0:
			set_fuel_liters(_fuel_liters - burn)
		if _fuel_liters <= 0.001:
			_engine_running = false
			_boost_active = false
			_rpm = 0.0

	# Chassis drift slip angle (beta) & physical caster self-alignment
	var beta_rad: float = 0.0
	if speed_total > 1.8 and _gear >= 0:
		beta_rad = atan2(local_vel.x, maxf(-local_vel.z, 0.65))
	_drift_angle_deg = rad_to_deg(beta_rad)

	var steer_rate: float = 7.5 if (absf(steer_in) > 0.05 and steer_in * _steer_norm < -0.05) else (3.2 if absf(steer_in) > 0.05 else 6.0)
	_steer_norm = move_toward(_steer_norm, steer_in, delta * steer_rate)
	var max_steer_rad: float = lerpf(deg_to_rad(28.0), deg_to_rad(13.5), clampf(speed_kmh / 95.0, 0.0, 1.0))
	var cs_lock_rad: float = max_steer_rad
	if _steer_norm * beta_rad < 0.0 and absf(beta_rad) > deg_to_rad(10.0):
		cs_lock_rad = maxf(max_steer_rad, minf(absf(beta_rad) * 1.15, deg_to_rad(34.0)))
	var steer_angle_rad: float = _steer_norm * cs_lock_rad
	_effective_steer_rad = steer_angle_rad

	# Real VAZ-2106 4-Speed Manual + Reverse transmission logic (~4,300 RPM upshifts)
	var prev_gear: int = _gear
	var is_reversing: bool = _brake_cur > 0.1 and _speed_mps <= 1.2
	if is_reversing:
		_gear = -1
	elif _throttle_cur > 0.1 and _speed_mps >= -1.2:
		if _gear <= 0:
			_gear = 1
		elif _gear == 1 and speed_kmh > 32.5:
			_gear = 2
		elif _gear == 2 and speed_kmh > 57.5:
			_gear = 3
		elif _gear == 3 and speed_kmh > 88.5:
			_gear = 4
		elif _gear == 4 and speed_kmh < 74.0:
			_gear = 3
		elif _gear == 3 and speed_kmh < 46.0:
			_gear = 2
		elif _gear == 2 and speed_kmh < 21.0:
			_gear = 1
	elif speed_kmh >= 2.0 and _gear >= 1:
		# Coasting / engine braking downshifts with hysteresis
		if _gear == 4 and speed_kmh < 74.0:
			_gear = 3
		elif _gear == 3 and speed_kmh < 46.0:
			_gear = 2
		elif _gear == 2 and speed_kmh < 21.0:
			_gear = 1
	elif absf(_speed_mps) < 0.8 and _throttle_cur < 0.05 and _brake_cur < 0.05:
		_gear = 0

	if _shift_clutch_timer > 0.0:
		_shift_clutch_timer = maxf(0.0, _shift_clutch_timer - delta)

	if _gear != prev_gear:
		if _gear >= 1 and prev_gear >= 1:
			_shift_clutch_timer = SHIFT_CLUTCH_DURATION
			_shift_from_rpm = _rpm
		if _audio_rig != null and (_is_driven or _qa_override_active):
			_audio_rig.play_gear_shift()

	return {"beta_rad": beta_rad, "steer_angle_rad": steer_angle_rad}


func _step_raycast_suspension(delta: float, up_vec: Vector3) -> Array[float]:
	var world: World3D = get_world_3d()
	if world == null:
		return []
	var space_state: PhysicsDirectSpaceState3D = world.direct_space_state
	var ray_len: float = SUSP_REST_LEN + WHEEL_RADIUS
	var susp_forces: Array[float] = [0.0, 0.0, 0.0, 0.0]
	_max_susp_comp_vel = 0.0
	_max_susp_comp = 0.0
	var k_spring: float = BASE_SPRING_K * suspension_stiffness_scale
	var d_comp: float = BASE_DAMP_COMPRESS * sqrt(suspension_stiffness_scale)
	var d_reb: float = BASE_DAMP_REBOUND * sqrt(suspension_stiffness_scale)

	for wi: int in range(4):
		var hardpoint_world: Vector3 = global_transform * WHEEL_LOCAL_POSITIONS[wi]
		var ray_end: Vector3 = hardpoint_world - up_vec * ray_len
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(hardpoint_world, ray_end, 1)
		query.exclude = [get_rid()]
		var hit: Dictionary = space_state.intersect_ray(query)
		if hit.is_empty():
			_wheel_grounded[wi] = false
			_wheel_comp[wi] = move_toward(_wheel_comp[wi], 0.0, delta * 2.4)
			_prev_comp[wi] = _wheel_comp[wi]
			susp_forces[wi] = 0.0
		else:
			_wheel_grounded[wi] = true
			var hit_pos: Vector3 = hit["position"] as Vector3
			_wheel_contact_pos[wi] = hit_pos
			var dist: float = hardpoint_world.distance_to(hit_pos)
			var comp: float = clampf(SUSP_REST_LEN - (dist - WHEEL_RADIUS), 0.0, SUSP_MAX_TRAVEL)
			var vel_comp: float = (comp - _prev_comp[wi]) / maxf(delta, 0.001)
			_prev_comp[wi] = comp
			_wheel_comp[wi] = comp
			_max_susp_comp_vel = maxf(_max_susp_comp_vel, vel_comp)
			_max_susp_comp = maxf(_max_susp_comp, comp)
			var damp_k: float = d_comp if vel_comp >= 0.0 else d_reb
			var bump_extra: float = 0.0
			if comp > SUSP_MAX_TRAVEL * 0.84:
				bump_extra = (comp - SUSP_MAX_TRAVEL * 0.84) * k_spring * 2.2
			susp_forces[wi] = maxf(0.0, comp * k_spring + vel_comp * damp_k + bump_extra)
			if _exterior != null:
				_wheel_surface[wi] = _exterior.get_surface_type_at(hit_pos)
			else:
				_wheel_surface[wi] = 0

	# Anti-roll bars (Front FL-FR, Rear RL-RR)
	var ar_front: float = (_wheel_comp[0] - _wheel_comp[1]) * ANTI_ROLL_FRONT * suspension_stiffness_scale
	var ar_rear: float = (_wheel_comp[2] - _wheel_comp[3]) * ANTI_ROLL_REAR * suspension_stiffness_scale
	if _wheel_grounded[0]:
		susp_forces[0] = maxf(0.0, susp_forces[0] + ar_front)
	if _wheel_grounded[1]:
		susp_forces[1] = maxf(0.0, susp_forces[1] - ar_front)
	if _wheel_grounded[2]:
		susp_forces[2] = maxf(0.0, susp_forces[2] + ar_rear)
	if _wheel_grounded[3]:
		susp_forces[3] = maxf(0.0, susp_forces[3] - ar_rear)

	return susp_forces


func _step_tire_forces_and_stability(
	delta: float,
	b: Basis,
	fwd_vec: Vector3,
	up_vec: Vector3,
	speed_kmh: float,
	speed_total: float,
	throttle_in: float,
	steer_in: float,
	handbrake_in: bool,
	beta_rad: float,
	steer_angle_rad: float,
	susp_forces: Array[float]
) -> void:
	# Compute drive force, service brake & handbrake
	var drive_total: float = 0.0
	var panic_stop: bool = _handbrake_cur and _brake_cur > 0.05 and speed_total > 0.15
	var service_braking: bool = panic_stop or (_brake_cur > 0.05 and _speed_mps > 1.2) or (_throttle_cur > 0.05 and _speed_mps < -1.2)
	if _engine_running:
		if _gear >= 1 and _throttle_cur > 0.05 and not service_braking and not _handbrake_cur:
			var gear_mult: float = 1.08 if _gear == 1 else (0.86 if _gear == 2 else (0.66 if _gear == 3 else 0.50))
			var top_limit_kmh: float = lerpf(114.0, 152.0, _boost_intensity)
			var top_tapering: float = clampf(1.0 - maxf(speed_kmh - (top_limit_kmh - 24.0), 0.0) / 30.0, 0.08, 1.0)
			var boost_mult: float = lerpf(1.0, BOOST_DRIVE_MULT, _boost_intensity)
			var thr_shaped: float = pow(_throttle_cur, 1.35)
			drive_total = BASE_MAX_DRIVE_FORCE * engine_power_scale * boost_mult * gear_mult * top_tapering * thr_shaped
		elif _gear == -1 and _brake_cur > 0.05 and not service_braking and not _handbrake_cur:
			var rev_taper: float = clampf(1.0 - (speed_kmh / 44.0), 0.15, 1.0)
			drive_total = -BASE_MAX_DRIVE_FORCE * engine_power_scale * 0.78 * rev_taper * _brake_cur

	# Apply Pacejka-Inspired Combined-Slip Tire + Suspension Forces per Wheel
	var total_slip: float = 0.0
	var rear_slip_sum: float = 0.0
	var grounded_sum: int = 0
	var surface_sum: int = 0
	for wi: int in range(4):
		if not _wheel_grounded[wi]:
			_wheel_omega[wi] = move_toward(_wheel_omega[wi], _speed_mps / WHEEL_RADIUS, delta * 8.0)
			_wheel_slip_ratio[wi] = 0.0
			_wheel_slip_angle[wi] = 0.0
			continue
		grounded_sum += 1
		var surf: int = _wheel_surface[wi]
		surface_sum += surf
		var surf_peak: float = 0.80 if surf == 0 else (0.64 if surf == 1 else 0.52)
		var surf_slide: float = 0.56 if surf == 0 else (0.45 if surf == 1 else 0.36)
		var alpha_peak: float = deg_to_rad(6.5) if surf == 0 else (deg_to_rad(6.0) if surf == 1 else deg_to_rad(5.5))
		var surf_drag: float = 0.016 if surf == 0 else (0.020 if surf == 1 else 0.028)
		var axle_surf_bite: float = 0.98 if wi < 2 else 1.04
		if surf == 1:
			axle_surf_bite = 0.97 if wi < 2 else 1.03
		elif surf == 2:
			axle_surf_bite = 0.96 if wi < 2 else 1.02
		var mu_peak: float = BASE_TIRE_MU * tire_grip_scale * surf_peak * axle_surf_bite

		var is_front: bool = wi < 2
		var is_rear: bool = wi >= 2
		var w_steer: float = 0.0
		if is_front:
			var ack: float = 1.0
			if absf(steer_angle_rad) > 0.01:
				var turning_left: bool = steer_angle_rad > 0.0
				var is_inside: bool = (wi == 0 and turning_left) or (wi == 1 and not turning_left)
				ack = 1.06 if is_inside else 0.94
			w_steer = steer_angle_rad * ack
		var w_basis: Basis = b.rotated(up_vec, w_steer)
		var w_fwd: Vector3 = -w_basis.z
		var w_right: Vector3 = w_basis.x

		var contact_pos: Vector3 = _wheel_contact_pos[wi]
		var f_offset_susp: Vector3 = contact_pos - global_position
		var f_offset_tire: Vector3 = (contact_pos + up_vec * 0.11) - global_position

		# Vertical spring force
		var fn: float = susp_forces[wi]
		apply_force(up_vec * fn, f_offset_susp)

		# Contact velocity
		var r_vel: Vector3 = contact_pos - global_position
		var v_contact: Vector3 = linear_velocity + angular_velocity.cross(r_vel)
		var v_long: float = v_contact.dot(w_fwd)
		var v_lat: float = v_contact.dot(w_right)

		var f_peak_max: float = maxf(fn * mu_peak, 260.0)
		var omega_ground: float = v_long / WHEEL_RADIUS

		# Longitudinal force + real wheel angular speed (burnout wheelspin & rear handbrake lock)
		var f_long: float = 0.0
		var drive_wheel_f: float = (drive_total * 0.5) if is_rear else 0.0
		if service_braking:
			var brk_dir: float = -signf(v_long) if absf(v_long) > 0.12 else 0.0
			var brk_amt: float = SERVICE_BRAKE_FORCE * 0.25 * (1.28 if is_front else 0.82)
			f_long = brk_dir * clampf(brk_amt, 0.0, f_peak_max * 1.32)
			_wheel_omega[wi] = move_toward(_wheel_omega[wi], 0.0, delta * 42.0)
			_wheel_slip_ratio[wi] = clampf((_wheel_omega[wi] * WHEEL_RADIUS - v_long) / maxf(absf(v_long), 2.5), -1.0, 1.0)
		elif is_rear and _handbrake_cur:
			_wheel_omega[wi] = move_toward(_wheel_omega[wi], 0.0, delta * 68.0)
			_wheel_slip_ratio[wi] = clampf(-v_long / maxf(absf(v_long), 2.5), -1.0, 1.0)
			if absf(v_long) > 0.10:
				f_long = -signf(v_long) * minf(HANDBRAKE_FORCE * 0.5, f_peak_max * surf_slide * 0.92)
			else:
				f_long = -v_long * 3200.0
		else:
			if is_rear and absf(drive_wheel_f) > 5.0:
				var traction_cap: float = f_peak_max * (1.32 if _boost_active else 1.24)
				var clamped_drive: float = clampf(drive_wheel_f, -traction_cap, traction_cap)
				var excess_drive: float = drive_wheel_f - clamped_drive
				var torque_spin_hint: float = signf(drive_wheel_f) * maxf(0.0, absf(drive_wheel_f) - traction_cap * 0.72) * 0.40
				var max_wheel_omega: float = ((185.0 if _boost_active else 138.0) / 3.6) / WHEEL_RADIUS
				var target_spin_omega: float = clampf(
					omega_ground + ((excess_drive + torque_spin_hint) / (traction_cap * 0.60 + 1.0)) * 20.0,
					-max_wheel_omega,
					max_wheel_omega
				)
				_wheel_omega[wi] = lerpf(_wheel_omega[wi], target_spin_omega, clampf(delta * 10.5, 0.0, 1.0))
				var kappa: float = clampf((_wheel_omega[wi] * WHEEL_RADIUS - v_long) / maxf(absf(v_long), 2.5), -1.5, 1.5)
				_wheel_slip_ratio[wi] = kappa
				var spin_eff: float = 1.0 if _boost_active else lerpf(1.0, 0.93, clampf((absf(kappa) - 0.50) * 1.1, 0.0, 1.0))
				f_long = clamped_drive * spin_eff
			else:
				_wheel_omega[wi] = lerpf(_wheel_omega[wi], omega_ground, clampf(delta * 18.0, 0.0, 1.0))
				_wheel_slip_ratio[wi] = clampf((_wheel_omega[wi] * WHEEL_RADIUS - v_long) / maxf(absf(v_long), 2.5), -1.0, 1.0)
			f_long -= v_long * (surf_drag * fn * 0.025 + 4.2)

		# Lateral slip angle + Pacejka peak/slide curve + Friction Circle coupling
		var v_long_abs: float = absf(v_long)
		var alpha: float = atan2(v_lat, maxf(v_long_abs, 1.5))
		_wheel_slip_angle[wi] = alpha
		var u_alpha: float = absf(alpha) / alpha_peak
		var shape: float = sin(u_alpha * PI * 0.5) if u_alpha <= 1.0 else lerpf(surf_slide, 1.0, exp(-(u_alpha - 1.0) * 1.35))
		var long_sat: float = clampf(absf(f_long) / maxf(f_peak_max, 1.0), 0.0, 0.78)
		var min_lat_sq: float = 0.22 if _boost_active else 0.25
		var lat_circle: float = sqrt(maxf(min_lat_sq, 1.0 - long_sat * long_sat))
		if is_front:
			lat_circle = maxf(lat_circle, 0.48)
		var spin_lat_factor: float = 1.0
		if is_rear:
			spin_lat_factor = lerpf(1.0, 0.68, clampf((absf(_wheel_slip_ratio[wi]) - 0.14) / 0.86, 0.0, 1.0))
		var hb_drift_pull: bool = is_rear and handbrake_in and speed_total > 2.2 and _brake_cur <= 0.10
		var hb_surf_factor: float = 0.28 if surf == 0 else (0.22 if surf == 1 else 0.18)
		var hb_lat_factor: float = hb_surf_factor if hb_drift_pull else (0.78 if (is_rear and _handbrake_cur) else 1.0)
		var icy_turn_factor: float = 1.0
		if is_rear and not _handbrake_cur and speed_kmh > 30.0 and absf(steer_in) > 0.45 and (steer_in * beta_rad >= -0.02):
			var speed_excess: float = clampf((speed_kmh - 30.0) / 30.0, 0.0, 1.0)
			var steer_excess: float = clampf((absf(steer_in) - 0.45) / 0.50, 0.0, 1.0)
			icy_turn_factor = 1.0 - 0.38 * speed_excess * steer_excess

		var f_lat_pacejka: float = -signf(v_lat) * f_peak_max * shape * lat_circle * spin_lat_factor * hb_lat_factor * icy_turn_factor
		var surf_visc_scale: float = 1.0 if surf == 0 else (0.74 if surf == 1 else 0.54)
		var f_lat_viscous: float = clampf(
			-v_lat * BASE_CORNERING_STIFFNESS * tire_grip_scale * surf_visc_scale * hb_lat_factor,
			-f_peak_max,
			f_peak_max
		)
		var high_speed_blend: float = clampf((Vector2(v_long, v_lat).length() - 0.7) / 1.5, 0.0, 1.0)
		var f_lat: float = lerpf(f_lat_viscous, f_lat_pacejka, high_speed_blend)

		var w_slip: float = clampf(maxf(absf(v_lat) / 4.8, maxf(0.0, absf(_wheel_slip_ratio[wi]) - 0.18) * 1.25), 0.0, 1.0)
		if is_rear and _handbrake_cur and absf(v_long) > 1.5:
			w_slip = maxf(w_slip, clampf(absf(v_long) / 8.0, 0.25, 1.0))
		total_slip += w_slip
		if is_rear:
			rear_slip_sum += w_slip

		apply_force(w_fwd * f_long + w_right * f_lat, f_offset_tire)

	if grounded_sum > 0:
		_current_surface = int(round(float(surface_sum) / float(grounded_sum)))
		_slip_intensity = clampf(total_slip / float(grounded_sum), 0.0, 1.0)
		_rear_slip_intensity = clampf(rear_slip_sum * 0.5, 0.0, 1.0)
	else:
		_slip_intensity = 0.0
		_rear_slip_intensity = 0.0

	var abs_drift_deg: float = absf(_drift_angle_deg)
	var speed_total_kmh: float = speed_total * 3.6
	_is_drifting = grounded_sum >= 2 and speed_total_kmh >= 12.0 and (abs_drift_deg >= DRIFT_ANGLE_THRESHOLD_DEG or _rear_slip_intensity > 0.45)
	_drift_intensity = clampf((abs_drift_deg - 6.0) / 36.0, 0.0, 1.0) if (grounded_sum >= 2 and speed_total_kmh >= 10.0) else 0.0

	# Forsazh Auxiliary Tailpipe Thrust (active when grounded during Boost)
	if grounded_sum >= 2 and _engine_running and _gear >= 1 and _boost_intensity > 0.01 and not _handbrake_cur and not service_braking:
		apply_central_force(fwd_vec * (BOOST_THRUST_N * _boost_intensity))

	# Smooth steer-tapered yaw damping for straight-line stability + progressive excess-yaw control on icy slides
	if grounded_sum >= 2:
		var straight_yaw_damp: float = lerpf(300.0, 145.0, clampf(absf(_steer_norm) / 0.45, 0.0, 1.0))
		apply_torque(up_vec * (-angular_velocity.y * straight_yaw_damp))
	if grounded_sum >= 2 and absf(beta_rad) > deg_to_rad(20.0) and angular_velocity.y * beta_rad > 0.0:
		var excess_yaw: float = clampf((absf(beta_rad) - deg_to_rad(20.0)) / deg_to_rad(24.0), 0.0, 1.0)
		apply_torque(up_vec * (-angular_velocity.y * 1550.0 * excess_yaw))

	# Aerodynamic quadratic drag + zero-creep parking lock
	if speed_total > 0.01:
		apply_central_force(-linear_velocity.normalized() * (0.40 * speed_total * speed_total))

	if grounded_sum >= 3 and _handbrake_cur and absf(throttle_in) < 0.05 and speed_total < 0.48:
		linear_velocity.x = move_toward(linear_velocity.x, 0.0, delta * 9.0)
		linear_velocity.z = move_toward(linear_velocity.z, 0.0, delta * 9.0)
		angular_velocity.y = move_toward(angular_velocity.y, 0.0, delta * 9.0)


func _step_rpm_cockpit_and_audio(delta: float, local_vel: Vector3, speed_kmh: float) -> void:
	# Virtual VAZ-2106 4-speed manual gearbox RPM curve (4.10 final drive, WHEEL_RADIUS=0.305m)
	# Idle ~880 RPM w/ cold-carburetor lope -> upshifts ~4,300 RPM w/ 0.26s clutch dip
	var target_rpm: float = 0.0
	var drive_pedal: float = _brake_cur if _gear == -1 else _throttle_cur
	var clutch_dip: float = 0.0
	if _shift_clutch_timer > 0.0:
		var u_shift: float = 1.0 - (_shift_clutch_timer / SHIFT_CLUTCH_DURATION)
		clutch_dip = 1.0 if u_shift < 0.72 else clampf(1.0 - (u_shift - 0.72) / 0.28, 0.0, 1.0)

	_idle_lope_phase += delta
	var cold_lope: float = 20.0 * sin(_idle_lope_phase * 7.8) + 14.0 * sin(_idle_lope_phase * 13.4 + 0.9)

	if _engine_running:
		var gear_ratio: float = 15.05 if _gear == 1 else (8.61 if _gear == 2 else (5.58 if _gear == 3 else (4.10 if _gear == 4 else 14.47)))
		var rear_wheel_mps: float = (absf(_wheel_omega[2]) + absf(_wheel_omega[3])) * 0.5 * WHEEL_RADIUS
		# Blend subtle wheelspin flare without pinning RPM to redline during snow/gravel boost launches
		var eff_wheel_mps: float = absf(_speed_mps) + maxf(0.0, rear_wheel_mps - absf(_speed_mps)) * 0.16
		var wheel_rpm: float = (eff_wheel_mps / (TAU * WHEEL_RADIUS)) * 60.0
		var gear_rpm: float = wheel_rpm * gear_ratio if _gear != 0 else 0.0
		var boost_rpm_bump: float = 340.0 * _boost_intensity
		var lope_weight: float = clampf(1.0 - drive_pedal * 2.5, 0.0, 1.0) * clampf(1.0 - speed_kmh / 18.0, 0.0, 1.0)
		var idle_target: float = IDLE_RPM + cold_lope * lope_weight
		if _shift_clutch_timer > 0.0 and _gear >= 1:
			var u_s: float = 1.0 - (_shift_clutch_timer / SHIFT_CLUTCH_DURATION)
			var matched_rpm: float = maxf(idle_target, gear_rpm + drive_pedal * 180.0 + boost_rpm_bump * 0.30)
			target_rpm = lerpf(_shift_from_rpm, matched_rpm, clampf(u_s * 1.35, 0.0, 1.0))
		else:
			target_rpm = maxf(idle_target + drive_pedal * 1650.0 + boost_rpm_bump, gear_rpm + drive_pedal * 220.0 + boost_rpm_bump * 0.35)
		target_rpm = clampf(target_rpm, 760.0, REDLINE_RPM)
	elif _cranking:
		target_rpm = 310.0

	var rpm_rate: float = 14.0 if _shift_clutch_timer > 0.0 else 9.8
	_rpm = lerpf(_rpm, target_rpm, clampf(delta * rpm_rate, 0.0, 1.0))

	# Smooth throttle-load vs. closed-throttle overrun split
	var target_load: float = drive_pedal * (1.0 - clutch_dip * 0.85) if _engine_running else 0.0
	_throttle_load = move_toward(_throttle_load, target_load, delta * 5.8)
	var target_overrun: float = 0.0
	if _engine_running and _gear != 0 and _shift_clutch_timer <= 0.0 and _throttle_load < 0.14 and _rpm > 1250.0 and speed_kmh > 6.0:
		target_overrun = clampf((_rpm - 1250.0) / 2600.0, 0.0, 1.0)
	_overrun_intensity = move_toward(_overrun_intensity, target_overrun, delta * 6.0)

	# 6.0m lateral wall reflection RayCast3D probes
	var target_wl: float = 0.0
	var target_wr: float = 0.0
	if is_instance_valid(_wall_probe_left) and _wall_probe_left.enabled:
		if _wall_probe_left.is_colliding():
			var dl: float = _wall_probe_left.global_position.distance_to(_wall_probe_left.get_collision_point())
			target_wl = clampf(1.0 - dl / WALL_PROBE_LENGTH_M, 0.0, 1.0)
	if is_instance_valid(_wall_probe_right) and _wall_probe_right.enabled:
		if _wall_probe_right.is_colliding():
			var dr: float = _wall_probe_right.global_position.distance_to(_wall_probe_right.get_collision_point())
			target_wr = clampf(1.0 - dr / WALL_PROBE_LENGTH_M, 0.0, 1.0)
	_wall_prox_l = lerpf(_wall_prox_l, target_wl, clampf(delta * 10.0, 0.0, 1.0))
	_wall_prox_r = lerpf(_wall_prox_r, target_wr, clampf(delta * 10.0, 0.0, 1.0))

	# Suspension bump, threshold crossing, and hard steering creak foley triggers
	_bump_cooldown = maxf(0.0, _bump_cooldown - delta)
	_steer_creak_cooldown = maxf(0.0, _steer_creak_cooldown - delta)
	var cur_x: float = global_position.x
	var crossed_kpp: bool = _has_prev_x_pos and (
		(_prev_x_pos < ExteriorCompound3D.WALL_X_WEST and cur_x >= ExteriorCompound3D.WALL_X_WEST)
		or (_prev_x_pos > ExteriorCompound3D.WALL_X_WEST and cur_x <= ExteriorCompound3D.WALL_X_WEST)
	)
	var surf_changed: bool = _prev_surface != _current_surface and speed_kmh > 6.0
	var susp_spike: bool = speed_kmh > 4.0 and (_max_susp_comp_vel > 0.75 or _max_susp_comp > SUSP_MAX_TRAVEL * 0.80)
	if (_bump_cooldown <= 0.0) and (crossed_kpp or surf_changed or susp_spike) and _audio_rig != null and (_is_driven or _qa_override_active):
		var b_int: float = clampf(speed_kmh / 42.0, 0.45, 1.0) if (crossed_kpp or surf_changed) else clampf(_max_susp_comp_vel / 1.4, 0.40, 1.0)
		_audio_rig.play_suspension_bump(b_int, true)
		_bump_cooldown = 0.42
	_prev_surface = _current_surface
	_prev_x_pos = cur_x
	_has_prev_x_pos = true

	var steer_rate_cur: float = (_steer_norm - _prev_steer_norm) / maxf(delta, 0.001)
	_prev_steer_norm = _steer_norm
	if _steer_creak_cooldown <= 0.0 and absf(steer_rate_cur) > 1.8 and absf(_steer_norm) > 0.42 and _audio_rig != null and (_is_driven or _qa_override_active):
		_audio_rig.play_steering_creak(clampf(absf(_steer_norm), 0.45, 1.0))
		_steer_creak_cooldown = 0.55

	# Head sway inertia & speed/boost FOV in cockpit
	var local_accel: Vector3 = (local_vel - _prev_local_vel) / maxf(delta, 0.001)
	_prev_local_vel = local_vel
	var target_sway: Vector3 = Vector3(
		clampf(-local_accel.x * 0.0034, -0.050, 0.050),
		clampf(-local_accel.y * 0.0022, -0.035, 0.035),
		clampf(-local_accel.z * 0.0040, -0.055, 0.055)
	)
	_head_sway = _head_sway.lerp(target_sway, clampf(delta * 10.0, 0.0, 1.0))
	if _head_rig != null:
		_head_rig.position = COCKPIT_EYE_LOCAL + _head_sway
	if _cockpit_cam != null and _is_driven:
		var base_fov: float = lerpf(COCKPIT_BASE_FOV, COCKPIT_FAST_FOV, clampf(speed_kmh / 105.0, 0.0, 1.0))
		var target_fov: float = lerpf(base_fov, COCKPIT_BOOST_FOV, _boost_intensity)
		_cockpit_cam.fov = lerpf(_cockpit_cam.fov, target_fov, clampf(delta * 6.5, 0.0, 1.0))

	_boost_flicker_acc += delta * 26.0
	_update_visual_cockpit(delta)
	_update_rear_view_mirror(false)

	if _audio_rig != null:
		var dry_crank_now: bool = _cranking and _fuel_liters <= 0.001
		var ac_tel: Dictionary = {
			"throttle_load": _throttle_load,
			"overrun": _overrun_intensity,
			"clutch_dip": clutch_dip,
			"brake_cur": _brake_cur,
			"handbrake_on": _handbrake_cur,
			"steer_norm": _steer_norm,
			"wall_prox_l": _wall_prox_l,
			"wall_prox_r": _wall_prox_r,
			"door_open": _door_fl_open or _door_fr_open,
			"is_driven": _is_driven,
			"ignition_on": _ignition_on,
		}
		_audio_rig.update_audio(
			delta, _rpm, drive_pedal, _speed_mps,
			_engine_running, _cranking, _horn_active, _slip_intensity, _current_surface, dry_crank_now,
			_boost_intensity, _drift_intensity, ac_tel
		)


func _update_visual_cockpit(delta: float) -> void:
	# Wheels (vertical suspension travel + steering + per-wheel real spin/lock)
	_wheel_spin_rad = fposmod(_wheel_spin_rad + (_speed_mps * delta) / WHEEL_RADIUS, TAU)
	var max_steer_rad: float = lerpf(deg_to_rad(28.0), deg_to_rad(13.5), clampf((absf(_speed_mps) * 3.6) / 95.0, 0.0, 1.0))
	var vis_steer_rad: float = (_steer_norm * max_steer_rad) if freeze else _effective_steer_rad
	for wi: int in range(mini(_wheel_pivots.size(), 4)):
		if not freeze:
			_wheel_spin_angles[wi] = fposmod(_wheel_spin_angles[wi] + _wheel_omega[wi] * delta, TAU)
		else:
			_wheel_spin_angles[wi] = _wheel_spin_rad
		var wp: Node3D = _wheel_pivots[wi]
		if is_instance_valid(wp):
			var spring_len: float = SUSP_REST_LEN - _wheel_comp[wi]
			wp.position.y = clampf(WHEEL_BASE_Y - spring_len, 0.20, 0.365)
			if wi < 2:
				wp.rotation.y = vis_steer_rad
		var ws: Node3D = _wheel_spins[wi]
		if is_instance_valid(ws):
			ws.rotation.x = -_wheel_spin_angles[wi]

	# Steering wheel (reflects real counter-steer alignment!)
	if is_instance_valid(_steering_wheel):
		var steer_frac: float = clampf(vis_steer_rad / maxf(max_steer_rad, 0.01), -1.0, 1.0)
		_steering_wheel.rotation.z = steer_frac * deg_to_rad(360.0)

	# Analog 2106 gauge needles (135° at zero -> -135° at max)
	var speed_kmh: float = absf(_speed_mps) * 3.6
	if is_instance_valid(_speedo_needle):
		var s_frac: float = clampf(speed_kmh / 160.0, 0.0, 1.0)
		_speedo_needle.rotation_degrees.z = lerpf(135.0, -135.0, s_frac)
	if is_instance_valid(_tach_needle):
		var r_frac: float = clampf(_rpm / 7000.0, 0.0, 1.0)
		_tach_needle.rotation_degrees.z = lerpf(135.0, -135.0, r_frac)
	if is_instance_valid(_fuel_needle):
		var f_frac: float = _fuel_level if _ignition_on else 0.0
		_fuel_needle.rotation_degrees.z = lerpf(135.0, -135.0, f_frac)
	if is_instance_valid(_temp_needle):
		var t_frac: float = clampf((_coolant_temp_c - 40.0) / 90.0, 0.0, 1.0) if _ignition_on else 0.0
		_temp_needle.rotation_degrees.z = lerpf(135.0, -135.0, t_frac)
	if is_instance_valid(_boost_needle):
		var b_frac: float = _boost_charge if _ignition_on else 0.0
		_boost_needle.rotation_degrees.z = lerpf(135.0, -135.0, b_frac)

	# Shifter, handbrake, ignition key, gear plate
	if is_instance_valid(_shifter_pivot):
		var target_pitch: float = 0.0
		if _gear == -1:
			target_pitch = 16.0
		elif _gear == 1 or _gear == 3:
			target_pitch = -14.0
		elif _gear == 2 or _gear == 4:
			target_pitch = 14.0
		_shifter_pivot.rotation_degrees.x = lerpf(_shifter_pivot.rotation_degrees.x, target_pitch, clampf(delta * 14.0, 0.0, 1.0))

	if is_instance_valid(_handbrake_pivot):
		var hb_deg: float = 28.0 if _handbrake_cur else 2.0
		_handbrake_pivot.rotation_degrees.x = lerpf(_handbrake_pivot.rotation_degrees.x, hb_deg, clampf(delta * 14.0, 0.0, 1.0))

	if is_instance_valid(_ignition_key_pivot):
		var key_deg: float = -45.0 if (_ignition_on or _cranking) else 0.0
		_ignition_key_pivot.rotation_degrees.z = lerpf(_ignition_key_pivot.rotation_degrees.z, key_deg, clampf(delta * 16.0, 0.0, 1.0))

	if is_instance_valid(_gear_label):
		if _park_brake_latched:
			_gear_label.text = "PARK"
		elif _gear == -1:
			_gear_label.text = "REV"
		elif _gear == 0:
			_gear_label.text = "NEUT"
		else:
			_gear_label.text = "D%d" % _gear

	# Indicator jewels
	if _jewel_ign_mat != null:
		_jewel_ign_mat.emission_energy_multiplier = 1.6 if (_ignition_on and not _engine_running) else 0.05
	if _jewel_brake_mat != null:
		_jewel_brake_mat.emission_energy_multiplier = 1.7 if _handbrake_cur else 0.05
	if _jewel_low_fuel_mat != null:
		var low_fuel_on: bool = _ignition_on and (_fuel_liters < FUEL_CAPACITY_L * 0.15)
		_jewel_low_fuel_mat.emission_energy_multiplier = 2.1 if low_fuel_on else 0.04
	if _jewel_boost_mat != null:
		if _boost_active:
			_jewel_boost_mat.emission = Color("#ff9e18")
			_jewel_boost_mat.emission_energy_multiplier = 2.5
		elif _boost_locked_out:
			_jewel_boost_mat.emission = Color("#ff2a2a")
			_jewel_boost_mat.emission_energy_multiplier = 0.8 + 0.6 * sin(_boost_flicker_acc * 0.5)
		elif _ignition_on:
			_jewel_boost_mat.emission = Color("#ff9e18")
			_jewel_boost_mat.emission_energy_multiplier = 0.55 * _boost_charge
		else:
			_jewel_boost_mat.emission_energy_multiplier = 0.04

	# Tail, brake & reverse lights
	var lights_on: bool = _headlight_mode > 0
	if _headlight_flicker_timer > 0.0:
		_headlight_flicker_timer = maxf(0.0, _headlight_flicker_timer - delta)
		var f_prog: float = 1.0 - (_headlight_flicker_timer / maxf(_headlight_flicker_dur, 0.01))
		if f_prog < 0.18:
			_headlight_flicker_mult = 0.0
		elif f_prog < 0.30:
			_headlight_flicker_mult = 1.15
		elif f_prog < 0.52:
			_headlight_flicker_mult = 0.04
		elif f_prog < 0.68:
			_headlight_flicker_mult = 0.85
		elif f_prog < 0.84:
			_headlight_flicker_mult = 0.08
		else:
			_headlight_flicker_mult = lerpf(0.25, 1.0, clampf((f_prog - 0.84) / 0.16, 0.0, 1.0))
		if _headlight_flicker_timer <= 0.0:
			_headlight_flicker_mult = 1.0
			_apply_headlight_state()
		elif lights_on:
			var is_high_f: bool = _headlight_mode == 2
			var base_e: float = 38.0 if is_high_f else 22.0
			var base_v: float = 3.35 if is_high_f else 2.25
			var base_lens: float = 2.45 if is_high_f else 1.65
			for sp_f: SpotLight3D in _headlight_spots:
				if is_instance_valid(sp_f):
					sp_f.visible = _headlight_flicker_mult > 0.03
					sp_f.light_energy = base_e * _headlight_flicker_mult
					sp_f.light_volumetric_fog_energy = base_v * _headlight_flicker_mult
			if _headlight_lens_mat != null:
				_headlight_lens_mat.emission_energy_multiplier = maxf(0.05, base_lens * _headlight_flicker_mult)

	if _cam_jolt_timer > 0.0 and is_instance_valid(_cockpit_cam):
		_cam_jolt_timer = maxf(0.0, _cam_jolt_timer - delta)
		var j_env: float = clampf(_cam_jolt_timer / maxf(_cam_jolt_dur, 0.01), 0.0, 1.0)
		var j_w: float = j_env * j_env * _cam_jolt_strength
		var j_phase: float = (1.0 - j_env) * 44.0
		_cockpit_cam.rotation.x = _head_pitch_rad + sin(j_phase * 1.35) * 0.055 * j_w
		_cockpit_cam.rotation.z = cos(j_phase * 1.85) * 0.048 * j_w
		if _cam_jolt_timer <= 0.0:
			_cam_jolt_strength = 0.0
			_cockpit_cam.rotation.x = _head_pitch_rad
			_cockpit_cam.rotation.z = 0.0

	var braking_vis: bool = (_brake_cur > 0.08 and _speed_mps > 0.6) or _handbrake_cur
	var reversing_vis: bool = _gear == -1 and _engine_running
	if _taillight_lens_mat != null:
		_taillight_lens_mat.emission_energy_multiplier = 1.45 if lights_on else 0.08
	if _brakelight_lens_mat != null:
		_brakelight_lens_mat.emission_energy_multiplier = 2.20 if braking_vis else (0.95 if lights_on else 0.08)
	if _reverselight_lens_mat != null:
		_reverselight_lens_mat.emission_energy_multiplier = 1.85 if reversing_vis else 0.04
	if is_instance_valid(_taillight_omni):
		_taillight_omni.visible = lights_on or braking_vis
		_taillight_omni.light_energy = 1.65 if braking_vis else (0.85 if lights_on else 0.0)

	# Exhaust puff + Forsazh Boost Flame + Rear Tire Drift/Slip Smoke/Snow Spray
	var can_emit_vfx: bool = not Engine.is_editor_hint() and DisplayServer.get_name() != "headless"
	if is_instance_valid(_exhaust_particles):
		_exhaust_particles.emitting = _engine_running and can_emit_vfx
	if is_instance_valid(_boost_flame_particles):
		_boost_flame_particles.emitting = _boost_active and _engine_running and can_emit_vfx
	if is_instance_valid(_boost_tail_light):
		var flame_on: bool = _boost_active and _engine_running
		_boost_tail_light.visible = flame_on
		_boost_tail_light.light_energy = (2.4 + 0.8 * sin(_boost_flicker_acc)) if flame_on else 0.0

	var slip_visual_drive: float = maxf(_rear_slip_intensity, _drift_intensity * 0.90)
	var emit_tire_slip: bool = can_emit_vfx and not freeze and (_rear_slip_intensity > 0.14 or (absf(_drift_angle_deg) > 8.0 and speed_kmh > 10.0)) and (_wheel_grounded[2] or _wheel_grounded[3]) and (speed_kmh > 6.5 or _rear_slip_intensity > 0.32)
	for s_idx: int in range(_tire_slip_particles.size()):
		var tsp: GPUParticles3D = _tire_slip_particles[s_idx]
		var w_idx: int = 2 + s_idx
		if is_instance_valid(tsp):
			tsp.emitting = emit_tire_slip and _wheel_grounded[w_idx]
			tsp.amount_ratio = clampf(0.45 + slip_visual_drive * 0.55, 0.45, 1.0)
		if s_idx < _tire_slip_mats.size() and _tire_slip_mats[s_idx] != null:
			var surf_w: int = _wheel_surface[w_idx]
			var slip_alpha: float = clampf(0.56 + slip_visual_drive * 0.36, 0.56, 0.92)
			if surf_w == 0:
				_tire_slip_mats[s_idx].albedo_color = Color(0.86, 0.88, 0.92, slip_alpha)
				_tire_slip_mats[s_idx].emission = Color(0.36, 0.38, 0.42)
				_tire_slip_mats[s_idx].emission_energy_multiplier = 0.42
			elif surf_w == 1:
				_tire_slip_mats[s_idx].albedo_color = Color(0.76, 0.65, 0.50, slip_alpha)
				_tire_slip_mats[s_idx].emission = Color(0.42, 0.34, 0.22)
				_tire_slip_mats[s_idx].emission_energy_multiplier = 0.44
			else:
				_tire_slip_mats[s_idx].albedo_color = Color(0.94, 0.97, 1.00, slip_alpha)
				_tire_slip_mats[s_idx].emission = Color(0.46, 0.52, 0.62)
				_tire_slip_mats[s_idx].emission_energy_multiplier = 0.56

	# Windshield Wipers (sinusoidal sweep -76° <-> -10° across glass)
	if _wipers_on:
		_wiper_phase += delta * 3.4
	elif _wiper_phase > 0.001:
		var cycle_pos: float = fposmod(_wiper_phase, TAU)
		if cycle_pos > 0.08:
			_wiper_phase += delta * 4.2
			if fposmod(_wiper_phase, TAU) < cycle_pos:
				_wiper_phase = 0.0
		else:
			_wiper_phase = 0.0
	var sweep: float = 0.5 - 0.5 * cos(_wiper_phase)
	var wiper_deg: float = lerpf(-76.0, -8.0, sweep)
	for wp_node: Node3D in _wiper_pivots:
		if is_instance_valid(wp_node):
			wp_node.rotation_degrees.z = wiper_deg
	if is_instance_valid(_wiper_stalk_pivot):
		_wiper_stalk_pivot.rotation_degrees.y = lerpf(
			_wiper_stalk_pivot.rotation_degrees.y,
			-14.0 if _wipers_on else 0.0,
			clampf(delta * 14.0, 0.0, 1.0)
		)


func _update_rear_view_mirror(force_now: bool) -> void:
	if not is_instance_valid(_mirror_viewport) or not is_instance_valid(_mirror_camera) or not is_instance_valid(_mirror_cam_mount):
		return
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	if not _is_driven and not _qa_mirror_force and not force_now:
		if _mirror_viewport.render_target_update_mode != SubViewport.UPDATE_DISABLED:
			_mirror_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	_mirror_camera.global_transform = _mirror_cam_mount.global_transform
	if force_now:
		_mirror_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		return
	_mirror_frame_acc += 1
	if (_mirror_frame_acc % 3) == 0:
		_mirror_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


func _find_safe_exit_position() -> Vector3:
	var world: World3D = get_world_3d()
	var candidates: Array[Vector3] = [
		Vector3(-1.45, 0.30, 0.08),
		Vector3(-1.45, 0.30, 1.05),
		Vector3(1.45, 0.30, 0.08),
		Vector3(0.0, 0.30, 2.85),
		Vector3(0.0, 1.75, 0.0),
	]
	if world == null:
		return global_transform * candidates[0]

	var space_state: PhysicsDirectSpaceState3D = world.direct_space_state
	var center_origin: Vector3 = global_position + Vector3(0.0, 0.85, 0.0)
	for c_local: Vector3 in candidates:
		var cand_world: Vector3 = global_transform * c_local
		var q_side: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(center_origin, cand_world, 1)
		q_side.exclude = [get_rid()]
		var h_side: Dictionary = space_state.intersect_ray(q_side)
		if not h_side.is_empty():
			continue
		var q_down: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			cand_world + Vector3(0.0, 1.1, 0.0),
			cand_world + Vector3(0.0, -3.5, 0.0),
			1
		)
		q_down.exclude = [get_rid()]
		var h_down: Dictionary = space_state.intersect_ray(q_down)
		if not h_down.is_empty():
			var hp: Vector3 = h_down["position"] as Vector3
			return hp + Vector3(0.0, 0.04, 0.0)
	return global_position + Vector3(0.0, 1.75, 0.0)
