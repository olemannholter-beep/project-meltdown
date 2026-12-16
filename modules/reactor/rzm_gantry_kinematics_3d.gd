class_name RZMGantryKinematics3D
extends Node3D

## Physical gantry bridge, trolley, telescoping biological-shield snout, revolving cask drum,
## 0-70 BAR pressure equalization + steam vent, optical bore camera, turret warning beacon,
## and moving analytical Jolt CylinderShape3D proxy for RZM-488.

signal gantry_motion_changed(bridge_vel: float, trolley_vel: float, hoist_vel: float)
signal snout_clamped_changed(clamped: bool)
signal pressure_equalizing_changed(active: bool)
signal drum_index_clanked()
signal crane_brake_engaged(intensity: float, world_pos: Vector3)
signal op_cycle_event(event_id: String, world_pos: Vector3)

enum OpCycle {
	NONE,
	LOAD_FRESH,
	EXTRACT_SPENT,
	INDEX_AND_INSERT_FRESH,
	DROP_POOL,
}

const CRANE_RAIL_Y: float = 10.60
const DEFAULT_ORIGIN_Z: float = -56.50 + RBMKRefuelState.HALL_Z_SHIFT
const WORLD_X_MIN: float = -15.50
const WORLD_X_MAX: float = 16.50
const WORLD_Z_MIN: float = -119.50 + RBMKRefuelState.HALL_Z_SHIFT
const WORLD_Z_MAX: float = -42.50 + RBMKRefuelState.HALL_Z_SHIFT
const BOOTH_Z_MIN: float = -63.50 + RBMKRefuelState.HALL_Z_SHIFT
const BOOTH_Z_MAX: float = -48.00 + RBMKRefuelState.HALL_Z_SHIFT
const BOOTH_CLEAR_X_MIN: float = -7.50

const BRIDGE_MAX_SPEED: float = 1.90
const BRIDGE_ACCEL: float = 2.60
const BRIDGE_BRAKE: float = 4.40

const TROLLEY_MAX_SPEED: float = 1.70
const TROLLEY_ACCEL: float = 3.00
const TROLLEY_BRAKE: float = 4.80

const SNOUT_STROKE_M: float = 2.12
const SNOUT_SPEED: float = 0.85

const HOIST_SPEED_DEFAULT: float = 0.55
const HOIST_SPEED_FRESH: float = 0.72
const HOIST_SPEED_EXTRACT: float = 0.65
const HOIST_SPEED_INSERT: float = 0.62
const HOIST_SPEED_POOL: float = 0.42

const TARGET_SEAL_BAR: float = 70.0
const PRESSURE_RAMP_BAR_PER_SEC: float = 38.9
const PRESSURE_VENT_DURATION_SEC: float = 0.55
const DRUM_INDEX_DURATION_SEC: float = 0.85

var _state: RBMKRefuelState = null
var _rzm_root: Node3D = null
var _hall_root: Node3D = null
var _bridge_assembly: Node3D = null
var _trolley_assembly: Node3D = null
var _cask_drum_assembly: Node3D = null
var _snout_assembly: Node3D = null
var _snout_hoist_mount: Marker3D = null
var _bore_camera: Camera3D = null
var _drum_indicator_node: Node3D = null

var _vent_steam_particles: GPUParticles3D = null
var _vent_steam_process_mat: ParticleProcessMaterial = null
var _vent_steam_quad: QuadMesh = null
var _vent_steam_mat: StandardMaterial3D = null
var _vent_steam_tex: ImageTexture = null

var _turret_beacon_light: OmniLight3D = null
var _turret_beacon_globe: MeshInstance3D = null
var _turret_beacon_mat: StandardMaterial3D = null
var _turret_beacon_cage_mat: StandardMaterial3D = null
var _turret_beacon_root: Node3D = null

var _moving_proxy_body: AnimatableBody3D = null
var _moving_proxy_shape: CollisionShape3D = null

var _origin_world: Vector3 = Vector3(0.0, CRANE_RAIL_Y, DEFAULT_ORIGIN_Z)
var _cmd_z: float = 0.0
var _cmd_x: float = 0.0
var _target_seal: float = 0.0
var _target_hoist: float = 0.0

var _vel_z: float = 0.0
var _vel_x: float = 0.0
var _vel_hoist: float = 0.0
var _vel_seal: float = 0.0
var _current_x: float = 0.0
var _current_z: float = DEFAULT_ORIGIN_Z
var _current_seal: float = 0.0
var _current_hoist: float = 0.0
var _seal_pressure_bar: float = 0.0
var _pressure_eq_active: bool = false
var _venting_to_unclamp: bool = false

var _was_clamped: bool = false
var _was_stowed: bool = true
var _drive_active: bool = false
var _peak_drive_speed: float = 0.0
var _bumper_x_latched: bool = false
var _bumper_z_latched: bool = false
var _prev_eq_complete: bool = false
var _blocked_fault_latched: bool = false
var _beacon_phase: float = 0.0
var _fault_flash_timer: float = 0.0

var _op_cycle: OpCycle = OpCycle.NONE
var _op_subphase: int = 0
var _drum_index_timer: float = 0.0
var _drum_angle_deg: float = 0.0
var _drum_ratchet_step: int = 0


func _exit_tree() -> void:
	if is_instance_valid(_vent_steam_particles):
		_vent_steam_particles.emitting = false
		_vent_steam_particles.process_material = null
		_vent_steam_particles.draw_pass_1 = null
		_vent_steam_particles.queue_free()
	_vent_steam_particles = null
	if _vent_steam_quad != null:
		_vent_steam_quad.material = null
	_vent_steam_quad = null
	_vent_steam_process_mat = null
	if _vent_steam_mat != null:
		_vent_steam_mat.albedo_texture = null
	_vent_steam_mat = null
	_vent_steam_tex = null

	if is_instance_valid(_drum_indicator_node):
		_drum_indicator_node.queue_free()
	_drum_indicator_node = null

	if is_instance_valid(_moving_proxy_body):
		_moving_proxy_body.queue_free()
	_moving_proxy_body = null
	_moving_proxy_shape = null

	if is_instance_valid(_turret_beacon_root):
		_turret_beacon_root.queue_free()
	_turret_beacon_root = null
	_turret_beacon_light = null
	if is_instance_valid(_turret_beacon_globe):
		_turret_beacon_globe.material_override = null
		_turret_beacon_globe.mesh = null
	_turret_beacon_globe = null
	_turret_beacon_mat = null
	_turret_beacon_cage_mat = null

	if is_instance_valid(_bore_camera):
		_bore_camera.current = false
		_bore_camera.queue_free()
	_bore_camera = null
	if is_instance_valid(_snout_hoist_mount):
		_snout_hoist_mount.queue_free()
	_snout_hoist_mount = null

	_disconnect_state()
	_state = null
	_rzm_root = null
	_hall_root = null
	_bridge_assembly = null
	_trolley_assembly = null
	_cask_drum_assembly = null
	_snout_assembly = null


func _disconnect_state() -> void:
	if _state == null:
		return
	if _state.interlock_fault.is_connected(_on_interlock_fault):
		_state.interlock_fault.disconnect(_on_interlock_fault)
	if _state.cycle_reset.is_connected(_on_cycle_reset):
		_state.cycle_reset.disconnect(_on_cycle_reset)
	if _state.state_reset.is_connected(_on_state_reset):
		_state.state_reset.disconnect(_on_state_reset)


func _on_cycle_reset(_channel_id: String) -> void:
	_op_cycle = OpCycle.NONE
	_op_subphase = 0
	_drum_index_timer = 0.0
	_drum_angle_deg = 0.0
	_drum_ratchet_step = 0
	_venting_to_unclamp = false
	_prev_eq_complete = false
	_set_eq_active(false)
	_apply_transforms()


func _on_state_reset() -> void:
	_on_cycle_reset("")


func setup(p_state: RBMKRefuelState, p_rzm_root: Node3D, p_hall_root: Node3D = null) -> void:
	_disconnect_state()
	_state = p_state
	_rzm_root = p_rzm_root
	_hall_root = p_hall_root if p_hall_root != null else (p_rzm_root.get_parent() as Node3D if p_rzm_root != null else null)

	if _state != null:
		_state.interlock_fault.connect(_on_interlock_fault)
		_state.cycle_reset.connect(_on_cycle_reset)
		_state.state_reset.connect(_on_state_reset)

	if _rzm_root != null:
		_origin_world = _rzm_root.global_position if _rzm_root.is_inside_tree() else (_rzm_root.position + Vector3(0.0, 0.0, RBMKRefuelState.HALL_Z_SHIFT))
		_bridge_assembly = _rzm_root.find_child("RZM_BridgeAssembly", true, false) as Node3D
		_trolley_assembly = _rzm_root.find_child("RZM_TrolleyAssembly", true, false) as Node3D
		_cask_drum_assembly = _rzm_root.find_child("RZM_CaskDrumAssembly", true, false) as Node3D
		_snout_assembly = _rzm_root.find_child("RZM_SnoutSkirtAssembly", true, false) as Node3D

	if _state != null:
		var clamped_init: Vector2 = _clamp_booth_safe_xz(_state.crane_world_x, _state.crane_world_z, _state.crane_world_x, _state.crane_world_z)
		_current_x = clamped_init.x
		_current_z = clamped_init.y
		_current_seal = clampf(_state.snout_seal, 0.0, 1.0)
		_current_hoist = clampf(_state.hoist_norm, 0.0, 1.0)
		_seal_pressure_bar = clampf(_state.seal_pressure_bar, 0.0, 80.0)
	else:
		_current_x = 0.0
		_current_z = _origin_world.z
		_current_seal = 0.0
		_current_hoist = 0.0
		_seal_pressure_bar = 0.0

	_target_seal = _current_seal
	_target_hoist = _current_hoist
	_was_clamped = _current_seal >= 0.95
	_was_stowed = _current_seal <= 0.02
	_vel_x = 0.0
	_vel_z = 0.0
	_vel_hoist = 0.0
	_vel_seal = 0.0
	_drive_active = false
	_peak_drive_speed = 0.0
	_bumper_x_latched = false
	_bumper_z_latched = false
	_prev_eq_complete = _seal_pressure_bar >= TARGET_SEAL_BAR - 0.1
	_pressure_eq_active = false
	_venting_to_unclamp = false
	_op_cycle = OpCycle.NONE
	_op_subphase = 0
	_drum_index_timer = 0.0
	_drum_angle_deg = 0.0
	_drum_ratchet_step = 0

	_reparent_legacy_hall_attachments()
	_disable_legacy_static_rzm_proxy()
	_build_snout_hoist_mount_and_camera()
	if _cask_drum_assembly == null:
		_build_revolving_drum_indicator()
	_build_snout_vent_steam()
	_build_turret_warning_beacon()
	_build_moving_analytical_proxy()
	if _trolley_assembly != null:
		_set_visual_layer_recursive(_trolley_assembly, 2)
	if _cask_drum_assembly != null:
		_set_visual_layer_recursive(_cask_drum_assembly, 2)
	if _snout_assembly != null:
		_set_visual_layer_recursive(_snout_assembly, 2)
	_apply_transforms()


func _set_visual_layer_recursive(node: Node, layer_mask: int) -> void:
	if node is VisualInstance3D:
		(node as VisualInstance3D).layers = layer_mask
	for ch: Node in node.get_children():
		_set_visual_layer_recursive(ch, layer_mask)


func _reparent_legacy_hall_attachments() -> void:
	if _rzm_root == null or _snout_assembly == null:
		return
	var spot: Node3D = _rzm_root.get_node_or_null("RZMTargetingSpotLight") as Node3D
	if spot != null and spot.get_parent() != _snout_assembly:
		spot.reparent(_snout_assembly, false)
		spot.position = Vector3(0.0, -8.40, 0.0)
	var lbl_s: Node3D = _rzm_root.get_node_or_null("RZMSkirtLabel_S") as Node3D
	if lbl_s != null and lbl_s.get_parent() != _snout_assembly:
		lbl_s.reparent(_snout_assembly, false)
		lbl_s.position = Vector3(0.0, -7.82, 1.24)
	var lbl_e: Node3D = _rzm_root.get_node_or_null("RZMSkirtLabel_E") as Node3D
	if lbl_e != null and lbl_e.get_parent() != _snout_assembly:
		lbl_e.reparent(_snout_assembly, false)
		lbl_e.position = Vector3(1.24, -7.82, 0.0)
	var lbl_w: Node3D = _rzm_root.get_node_or_null("RZMSkirtLabel_W") as Node3D
	if lbl_w != null and lbl_w.get_parent() != _snout_assembly:
		lbl_w.reparent(_snout_assembly, false)
		lbl_w.position = Vector3(-1.24, -7.82, 0.0)
	var span_s: Node3D = _rzm_root.get_node_or_null("RZMBridgeSpanPlaque_S") as Node3D
	if span_s != null and _bridge_assembly != null and span_s.get_parent() != _bridge_assembly:
		span_s.reparent(_bridge_assembly, false)
	var span_n: Node3D = _rzm_root.get_node_or_null("RZMBridgeSpanPlaque_N") as Node3D
	if span_n != null and _bridge_assembly != null and span_n.get_parent() != _bridge_assembly:
		span_n.reparent(_bridge_assembly, false)


func _disable_legacy_static_rzm_proxy() -> void:
	if _hall_root == null:
		return
	var legacy_proxy: CollisionShape3D = _hall_root.find_child("RZMLowerShieldProxy", true, false) as CollisionShape3D
	if legacy_proxy != null:
		legacy_proxy.disabled = true


func _build_snout_hoist_mount_and_camera() -> void:
	if is_instance_valid(_snout_hoist_mount):
		_snout_hoist_mount.queue_free()
	if is_instance_valid(_bore_camera):
		_bore_camera.queue_free()

	var mount_parent: Node3D = _trolley_assembly if _trolley_assembly != null else _rzm_root
	if mount_parent != null:
		_snout_hoist_mount = Marker3D.new()
		_snout_hoist_mount.name = "snout_mount"
		_snout_hoist_mount.position = Vector3(0.0, -8.55, 0.0)
		mount_parent.add_child(_snout_hoist_mount)

	var cam_parent: Node3D = _trolley_assembly if _trolley_assembly != null else mount_parent
	if cam_parent != null:
		_bore_camera = Camera3D.new()
		_bore_camera.name = "RZMOpticalBoreCamera"
		_bore_camera.fov = 56.0
		_bore_camera.near = 0.25
		_bore_camera.far = 20.0
		_bore_camera.current = false
		# High overhead trolley view (Y_world = 6.20m): -Z=down (-Y_world), +Y=East (+X_world Fwd), +X=South (+Z_world Right)
		_bore_camera.position = Vector3(0.0, -4.40, 0.0)
		_bore_camera.transform.basis = Basis(Vector3(0.0, 0.0, 1.0), Vector3(1.0, 0.0, 0.0), Vector3(0.0, 1.0, 0.0))
		cam_parent.add_child(_bore_camera)


func _build_revolving_drum_indicator() -> void:
	if is_instance_valid(_drum_indicator_node):
		_drum_indicator_node.queue_free()
	var drum_parent: Node3D = _trolley_assembly if _trolley_assembly != null else _rzm_root
	if drum_parent == null:
		return

	_drum_indicator_node = Node3D.new()
	_drum_indicator_node.name = "RZMRevolvingDrumIndicator"
	_drum_indicator_node.position = Vector3(0.0, 2.55, 0.0)
	drum_parent.add_child(_drum_indicator_node)

	var collar_mat: StandardMaterial3D = StandardMaterial3D.new()
	collar_mat.albedo_color = Color("#b87c12")
	collar_mat.metallic = 0.45
	collar_mat.roughness = 0.42

	var ring_mi: MeshInstance3D = MeshInstance3D.new()
	ring_mi.name = "DrumCollar"
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.72
	cm.bottom_radius = 0.72
	cm.height = 0.24
	cm.radial_segments = 24
	ring_mi.mesh = cm
	ring_mi.material_override = collar_mat
	_drum_indicator_node.add_child(ring_mi)

	for side_s: float in [-1.0, 1.0]:
		var lug_mi: MeshInstance3D = MeshInstance3D.new()
		lug_mi.name = "DrumIndexLug_%d" % int(side_s)
		var bm: BoxMesh = BoxMesh.new()
		bm.size = Vector3(0.16, 0.34, 0.22)
		lug_mi.mesh = bm
		lug_mi.position = Vector3(0.0, 0.0, side_s * 0.73)
		lug_mi.material_override = collar_mat
		_drum_indicator_node.add_child(lug_mi)


func _build_snout_vent_steam() -> void:
	if is_instance_valid(_vent_steam_particles):
		_vent_steam_particles.queue_free()
	var vent_parent: Node3D = _snout_assembly if _snout_assembly != null else _trolley_assembly
	if vent_parent == null:
		return

	var img: Image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for py: int in range(32):
		for px: int in range(32):
			var d: float = Vector2(float(px) - 15.5, float(py) - 15.5).length() / 15.5
			var a: float = clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(px, py, Color(1.0, 1.0, 1.0, a * a))
	_vent_steam_tex = ImageTexture.create_from_image(img)

	_vent_steam_mat = StandardMaterial3D.new()
	_vent_steam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_vent_steam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_vent_steam_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_vent_steam_mat.vertex_color_use_as_albedo = true
	_vent_steam_mat.albedo_texture = _vent_steam_tex
	_vent_steam_mat.albedo_color = Color(0.95, 0.98, 1.0, 0.65)
	_vent_steam_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED

	_vent_steam_quad = QuadMesh.new()
	_vent_steam_quad.size = Vector2(0.32, 0.32)
	_vent_steam_quad.material = _vent_steam_mat

	_vent_steam_process_mat = ParticleProcessMaterial.new()
	_vent_steam_process_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	_vent_steam_process_mat.emission_ring_radius = 0.72
	_vent_steam_process_mat.emission_ring_inner_radius = 0.48
	_vent_steam_process_mat.emission_ring_height = 0.12
	_vent_steam_process_mat.emission_ring_axis = Vector3.UP
	_vent_steam_process_mat.direction = Vector3(0.0, 0.35, 0.0)
	_vent_steam_process_mat.spread = 80.0
	_vent_steam_process_mat.initial_velocity_min = 1.6
	_vent_steam_process_mat.initial_velocity_max = 3.2
	_vent_steam_process_mat.gravity = Vector3(0.0, 0.9, 0.0)
	_vent_steam_process_mat.damping_min = 1.4
	_vent_steam_process_mat.damping_max = 2.4
	_vent_steam_process_mat.scale_min = 0.85
	_vent_steam_process_mat.scale_max = 1.95
	_vent_steam_process_mat.color = Color(0.96, 0.99, 1.0, 0.78)

	_vent_steam_particles = GPUParticles3D.new()
	_vent_steam_particles.name = "SnoutVentSteam"
	_vent_steam_particles.position = Vector3(0.0, -8.12, 0.0)
	_vent_steam_particles.amount = 36
	_vent_steam_particles.lifetime = 0.65
	_vent_steam_particles.one_shot = true
	_vent_steam_particles.explosiveness = 0.85
	_vent_steam_particles.emitting = false
	_vent_steam_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_vent_steam_particles.process_material = _vent_steam_process_mat
	_vent_steam_particles.draw_pass_1 = _vent_steam_quad
	vent_parent.add_child(_vent_steam_particles)


func _build_turret_warning_beacon() -> void:
	if is_instance_valid(_turret_beacon_root):
		_turret_beacon_root.queue_free()
	var turret_parent: Node3D = _trolley_assembly if _trolley_assembly != null else _rzm_root
	if turret_parent == null:
		return

	_turret_beacon_root = Node3D.new()
	_turret_beacon_root.name = "RZMTurretBeaconRoot"
	_turret_beacon_root.position = Vector3(0.0, 6.32, 0.0)
	turret_parent.add_child(_turret_beacon_root)

	_turret_beacon_cage_mat = StandardMaterial3D.new()
	_turret_beacon_cage_mat.albedo_color = Color("#1b1f1e")
	_turret_beacon_cage_mat.metallic = 0.80
	_turret_beacon_cage_mat.roughness = 0.45

	var base_mi: MeshInstance3D = MeshInstance3D.new()
	base_mi.name = "BeaconBase"
	var base_cm: CylinderMesh = CylinderMesh.new()
	base_cm.top_radius = 0.11
	base_cm.bottom_radius = 0.13
	base_cm.height = 0.09
	base_cm.radial_segments = 16
	base_mi.mesh = base_cm
	base_mi.material_override = _turret_beacon_cage_mat
	base_mi.position = Vector3(0.0, -0.06, 0.0)
	_turret_beacon_root.add_child(base_mi)

	_turret_beacon_mat = StandardMaterial3D.new()
	_turret_beacon_mat.albedo_color = Color("#ff2a2a")
	_turret_beacon_mat.roughness = 0.20
	_turret_beacon_mat.emission_enabled = true
	_turret_beacon_mat.emission = Color("#ff2a2a")
	_turret_beacon_mat.emission_energy_multiplier = 0.45

	_turret_beacon_globe = MeshInstance3D.new()
	_turret_beacon_globe.name = "RZMTurretBeaconGlobe"
	var gm: SphereMesh = SphereMesh.new()
	gm.radius = 0.095
	gm.height = 0.19
	gm.radial_segments = 16
	gm.rings = 10
	_turret_beacon_globe.mesh = gm
	_turret_beacon_globe.material_override = _turret_beacon_mat
	_turret_beacon_globe.position = Vector3(0.0, 0.06, 0.0)
	_turret_beacon_root.add_child(_turret_beacon_globe)

	_turret_beacon_light = OmniLight3D.new()
	_turret_beacon_light.name = "RZMTurretBeacon"
	_turret_beacon_light.position = Vector3(0.0, 0.12, 0.0)
	_turret_beacon_light.light_color = Color("#ff2a2a")
	_turret_beacon_light.light_energy = 0.25
	_turret_beacon_light.omni_range = 8.0
	_turret_beacon_light.omni_attenuation = 1.85
	_turret_beacon_light.shadow_enabled = false
	_turret_beacon_light.light_volumetric_fog_energy = 0.0
	_turret_beacon_root.add_child(_turret_beacon_light)


func _build_moving_analytical_proxy() -> void:
	if is_instance_valid(_moving_proxy_body):
		_moving_proxy_body.queue_free()
	var proxy_parent: Node3D = _hall_root if _hall_root != null else self
	_moving_proxy_body = AnimatableBody3D.new()
	_moving_proxy_body.name = "RZMMovingShieldProxy"
	_moving_proxy_body.collision_layer = 1
	_moving_proxy_body.collision_mask = 0
	_moving_proxy_body.sync_to_physics = false
	proxy_parent.add_child(_moving_proxy_body)

	_moving_proxy_shape = CollisionShape3D.new()
	_moving_proxy_shape.name = "ShieldCylinderProxyShape"
	var cyl: CylinderShape3D = CylinderShape3D.new()
	cyl.radius = 1.22
	cyl.height = 6.80
	_moving_proxy_shape.shape = cyl
	_moving_proxy_body.add_child(_moving_proxy_shape)


func set_drive_commands(z_cmd: float, x_cmd: float) -> void:
	_cmd_z = clampf(z_cmd, -1.0, 1.0)
	_cmd_x = clampf(x_cmd, -1.0, 1.0)
	if absf(_cmd_z) < 0.02 and absf(_cmd_x) < 0.02:
		_blocked_fault_latched = false


func set_snout_command(target_seal: float) -> void:
	var clamped: float = clampf(target_seal, 0.0, 1.0)
	if clamped < 0.5 and _current_seal >= 0.95 and _seal_pressure_bar > 0.5:
		request_unclamp_and_raise()
		return
	_venting_to_unclamp = false
	_target_seal = clamped


func request_unclamp_and_raise() -> bool:
	if _state != null and not _state.can_unclamp_snout():
		return false
	if _current_seal >= 0.95 and _seal_pressure_bar > 0.5:
		if not _venting_to_unclamp:
			_venting_to_unclamp = true
			_set_eq_active(false)
			if is_instance_valid(_vent_steam_particles):
				_vent_steam_particles.restart()
				_vent_steam_particles.emitting = true
			op_cycle_event.emit("pressure_vent_blast", Vector3(_current_x, 0.50, _current_z))
	else:
		_venting_to_unclamp = false
		_target_seal = 0.0
	return true


func set_hoist_command(target_hoist: float) -> void:
	_op_cycle = OpCycle.NONE
	_op_subphase = 0
	_drum_index_timer = 0.0
	if _state != null:
		if _state.grapple_extracting:
			_state.set_grapple_extracting(false)
		if _state.drum_indexing:
			_state.set_drum_indexing(false)
	_target_hoist = clampf(target_hoist, 0.0, 1.0)


func start_fresh_load_cycle() -> bool:
	if _state != null and not _state.can_load_fresh_rod():
		return false
	_op_cycle = OpCycle.LOAD_FRESH
	_op_subphase = 1
	_target_hoist = 1.0
	if _state != null:
		_state.set_grapple_extracting(true)
	return true


func start_spent_extract_cycle() -> bool:
	if _state != null and not _state.can_extract_spent_rod():
		return false
	_op_cycle = OpCycle.EXTRACT_SPENT
	_op_subphase = 1
	_target_hoist = 1.0
	if _state != null:
		_state.set_grapple_extracting(true)
	return true


func start_core_extract_cycle() -> bool:
	return start_spent_extract_cycle()


func start_fresh_insert_cycle() -> bool:
	if _state != null and not _state.can_insert_fresh_rod():
		return false
	_op_cycle = OpCycle.INDEX_AND_INSERT_FRESH
	_op_subphase = 0
	_drum_index_timer = DRUM_INDEX_DURATION_SEC
	_drum_ratchet_step = 0
	if _state != null:
		_state.set_drum_indexing(true)
	drum_index_clanked.emit()
	op_cycle_event.emit("drum_index_start", Vector3(_current_x, _origin_world.y + 3.92, _current_z))
	return true


func start_pool_drop_cycle() -> bool:
	if _state != null and not _state.can_drop_in_pool():
		return false
	_op_cycle = OpCycle.DROP_POOL
	_op_subphase = 1
	_target_hoist = 1.0
	if _state != null:
		_state.set_grapple_extracting(true)
	op_cycle_event.emit("pool_drop_start", Vector3(_current_x, RBMKSpentFuelRig3D.CASK_STOWED_WORLD_Y, _current_z))
	return true


func _clamp_booth_safe_xz(wx: float, wz: float, prev_x: float, prev_z: float) -> Vector2:
	var sx: float = clampf(wx, WORLD_X_MIN, WORLD_X_MAX)
	var sz: float = clampf(wz, WORLD_Z_MIN, WORLD_Z_MAX)
	if sz > BOOTH_Z_MIN and sz < BOOTH_Z_MAX and sx < BOOTH_CLEAR_X_MIN:
		if prev_z <= BOOTH_Z_MIN:
			sz = BOOTH_Z_MIN
		elif prev_z >= BOOTH_Z_MAX:
			sz = BOOTH_Z_MAX
		elif prev_x >= BOOTH_CLEAR_X_MIN:
			sx = BOOTH_CLEAR_X_MIN
		else:
			sx = BOOTH_CLEAR_X_MIN
	return Vector2(sx, sz)


func set_world_pose_immediate(world_x: float, world_z: float, seal: float, hoist: float) -> void:
	var safe_xz: Vector2 = _clamp_booth_safe_xz(world_x, world_z, world_x, world_z)
	_current_x = safe_xz.x
	_current_z = safe_xz.y
	_current_seal = clampf(seal, 0.0, 1.0)
	_current_hoist = clampf(hoist, 0.0, 1.0)
	_target_seal = _current_seal
	_target_hoist = _current_hoist
	_vel_x = 0.0
	_vel_z = 0.0
	_vel_hoist = 0.0
	_vel_seal = 0.0
	_drive_active = false
	_peak_drive_speed = 0.0
	_was_stowed = _current_seal <= 0.02
	_bumper_x_latched = false
	_bumper_z_latched = false
	_op_cycle = OpCycle.NONE
	_op_subphase = 0
	_drum_index_timer = 0.0
	_drum_ratchet_step = 0
	_drum_angle_deg = 180.0 if (_state != null and _state.fresh_rod_inserted) else 0.0
	_venting_to_unclamp = false
	_set_eq_active(false)

	var keep_eq: bool = _current_seal >= 0.95 and _state != null and _state.pressure_equalized
	_seal_pressure_bar = TARGET_SEAL_BAR if keep_eq else 0.0
	_prev_eq_complete = _seal_pressure_bar >= TARGET_SEAL_BAR - 0.1

	if _state != null:
		_state.set_grapple_extracting(false)
		_state.set_drum_indexing(false)
		_state.set_crane_world_pos(_current_x, _current_z)
		_state.set_snout_seal(_current_seal)
		_state.set_hoist_norm(_current_hoist)
		_state.set_seal_pressure_bar(_seal_pressure_bar)
	_apply_transforms()
	_check_clamp_transition(false)


func get_bridge_assembly() -> Node3D:
	return _bridge_assembly


func get_trolley_assembly() -> Node3D:
	return _trolley_assembly


func get_cask_drum_assembly() -> Node3D:
	return _cask_drum_assembly


func get_drum_angle_deg() -> float:
	return _drum_angle_deg


func get_snout_skirt_assembly() -> Node3D:
	return _snout_assembly


func get_snout_mount() -> Node3D:
	return _snout_hoist_mount


func get_optical_bore_camera() -> Camera3D:
	return _bore_camera


func get_bridge_velocity() -> float:
	return _vel_z


func get_trolley_velocity() -> float:
	return _vel_x


func get_hoist_velocity() -> float:
	return _vel_hoist


func get_snout_velocity() -> float:
	return _vel_seal


func get_seal_pressure_bar() -> float:
	return _seal_pressure_bar


func is_moving() -> bool:
	return absf(_vel_x) > 0.03 or absf(_vel_z) > 0.03 or absf(_vel_hoist) > 0.02


func get_turret_beacon_world_pos() -> Vector3:
	if is_instance_valid(_turret_beacon_root):
		return _turret_beacon_root.global_position
	return Vector3(_current_x, _origin_world.y + 4.38, _current_z)


func _on_interlock_fault(_reason: String) -> void:
	_fault_flash_timer = 1.6


func _set_eq_active(active: bool) -> void:
	if _pressure_eq_active != active:
		_pressure_eq_active = active
		pressure_equalizing_changed.emit(_pressure_eq_active)


func _get_active_hoist_speed() -> float:
	match _op_cycle:
		OpCycle.LOAD_FRESH:
			return HOIST_SPEED_FRESH
		OpCycle.EXTRACT_SPENT:
			return HOIST_SPEED_EXTRACT
		OpCycle.INDEX_AND_INSERT_FRESH:
			return HOIST_SPEED_INSERT
		OpCycle.DROP_POOL:
			return HOIST_SPEED_POOL
		_:
			return HOIST_SPEED_DEFAULT


func _physics_process(delta: float) -> void:
	if _rzm_root == null:
		return

	var can_move: bool = true
	if _state != null:
		can_move = _state.can_move_crane()
	elif _current_seal > 0.05:
		can_move = false

	var wants_drive: bool = absf(_cmd_z) >= 0.02 or absf(_cmd_x) >= 0.02
	if not can_move and wants_drive:
		if not _blocked_fault_latched and _state != null:
			_blocked_fault_latched = true
			if _current_seal > 0.05:
				_state.emit_interlock_fault("DRIVE BLOCKED: UNSEAL SNOUT FIRST")
			else:
				_state.emit_interlock_fault("DRIVE BLOCKED: RAISE HOIST FIRST")
		_vel_z = move_toward(_vel_z, 0.0, BRIDGE_BRAKE * 2.0 * delta)
		_vel_x = move_toward(_vel_x, 0.0, TROLLEY_BRAKE * 2.0 * delta)
	elif can_move:
		var target_vz: float = _cmd_z * BRIDGE_MAX_SPEED if absf(_cmd_z) >= 0.02 else 0.0
		var target_vx: float = _cmd_x * TROLLEY_MAX_SPEED if absf(_cmd_x) >= 0.02 else 0.0
		var az: float = BRIDGE_ACCEL if absf(target_vz) > absf(_vel_z) else BRIDGE_BRAKE
		var ax: float = TROLLEY_ACCEL if absf(target_vx) > absf(_vel_x) else TROLLEY_BRAKE
		_vel_z = move_toward(_vel_z, target_vz, az * delta)
		_vel_x = move_toward(_vel_x, target_vx, ax * delta)
	else:
		_vel_z = move_toward(_vel_z, 0.0, BRIDGE_BRAKE * delta)
		_vel_x = move_toward(_vel_x, 0.0, TROLLEY_BRAKE * delta)

	var raw_z: float = _current_z + _vel_z * delta
	var raw_x: float = _current_x + _vel_x * delta
	var safe_xz: Vector2 = _clamp_booth_safe_xz(raw_x, raw_z, _current_x, _current_z)
	var next_x: float = safe_xz.x
	var next_z: float = safe_xz.y
	if not is_equal_approx(next_z, raw_z):
		if (next_z < raw_z and _vel_z > 0.0) or (next_z > raw_z and _vel_z < 0.0):
			if absf(_vel_z) >= 0.25 and not _bumper_z_latched:
				_bumper_z_latched = true
				op_cycle_event.emit("crane_rail_bumper", Vector3(_current_x, _origin_world.y, next_z))
			_vel_z = 0.0
	elif next_z > WORLD_Z_MIN + 0.05 and next_z < WORLD_Z_MAX - 0.05:
		_bumper_z_latched = false
	_current_z = next_z

	if not is_equal_approx(next_x, raw_x):
		if (next_x < raw_x and _vel_x > 0.0) or (next_x > raw_x and _vel_x < 0.0):
			if absf(_vel_x) >= 0.25 and not _bumper_x_latched:
				_bumper_x_latched = true
				op_cycle_event.emit("crane_rail_bumper", Vector3(next_x, _origin_world.y, _current_z))
			_vel_x = 0.0
	elif next_x > WORLD_X_MIN + 0.05 and next_x < WORLD_X_MAX - 0.05:
		_bumper_x_latched = false
	_current_x = next_x

	var cur_planar_speed: float = Vector2(_vel_x, _vel_z).length()
	if wants_drive and can_move and cur_planar_speed > 0.06:
		if not _drive_active:
			_drive_active = true
			op_cycle_event.emit("crane_drive_start", Vector3(_current_x, _origin_world.y, _current_z))
		_peak_drive_speed = maxf(_peak_drive_speed, cur_planar_speed)
	elif _drive_active:
		if (not wants_drive or not can_move) and cur_planar_speed <= 0.22:
			_drive_active = false
			if _peak_drive_speed >= 0.25:
				var brake_int: float = clampf(_peak_drive_speed / BRIDGE_MAX_SPEED, 0.22, 1.0)
				crane_brake_engaged.emit(brake_int, Vector3(_current_x, _origin_world.y, _current_z))
			_peak_drive_speed = 0.0
		else:
			_peak_drive_speed = maxf(_peak_drive_speed, cur_planar_speed)

	# Vent 70 -> 0 BAR before retracting snout; otherwise ramp 0 -> 70 BAR once sealed on CH 24-41
	if _venting_to_unclamp:
		var vent_rate: float = TARGET_SEAL_BAR / PRESSURE_VENT_DURATION_SEC
		_seal_pressure_bar = move_toward(_seal_pressure_bar, 0.0, vent_rate * delta)
		_set_eq_active(false)
		if _seal_pressure_bar < TARGET_SEAL_BAR - 1.0:
			_prev_eq_complete = false
		if _seal_pressure_bar <= 0.1:
			_seal_pressure_bar = 0.0
			_venting_to_unclamp = false
			_target_seal = 0.0

	var effective_target_seal: float = _target_seal
	if _state != null:
		if effective_target_seal > 0.05 and _current_seal <= 0.05 and not _state.can_clamp_snout():
			effective_target_seal = 0.0
			_target_seal = 0.0
		elif effective_target_seal < 0.95 and _current_seal >= 0.95 and not _state.can_unclamp_snout():
			effective_target_seal = 1.0
			_target_seal = 1.0
	var prev_seal: float = _current_seal
	_current_seal = move_toward(_current_seal, effective_target_seal, SNOUT_SPEED * delta)
	_vel_seal = (_current_seal - prev_seal) / maxf(delta, 0.0001)
	if prev_seal <= 0.02 and _current_seal > 0.02:
		_was_stowed = false
		op_cycle_event.emit("snout_travel_start_down", Vector3(_current_x, 1.8, _current_z))
	elif prev_seal >= 0.95 and _current_seal < 0.95:
		op_cycle_event.emit("snout_travel_start_up", Vector3(_current_x, 0.6, _current_z))
	if _current_seal <= 0.01 and not _was_stowed:
		_was_stowed = true
		op_cycle_event.emit("snout_stowed_stop", Vector3(_current_x, 2.2, _current_z))

	if _current_seal >= 0.95 and not _venting_to_unclamp:
		if _seal_pressure_bar < TARGET_SEAL_BAR - 0.05:
			_set_eq_active(true)
			_seal_pressure_bar = move_toward(_seal_pressure_bar, TARGET_SEAL_BAR, PRESSURE_RAMP_BAR_PER_SEC * delta)
		if _seal_pressure_bar >= TARGET_SEAL_BAR - 0.05:
			_seal_pressure_bar = TARGET_SEAL_BAR
			_set_eq_active(false)
			if not _prev_eq_complete:
				_prev_eq_complete = true
				op_cycle_event.emit("pressure_eq_complete", Vector3(_current_x, 1.1, _current_z))
		elif _seal_pressure_bar < TARGET_SEAL_BAR - 1.0:
			_prev_eq_complete = false
	elif _current_seal < 0.95:
		_seal_pressure_bar = 0.0
		_prev_eq_complete = false
		_set_eq_active(false)

	# Option 2 Revolving-Cask Operation State Machine
	if _op_cycle == OpCycle.INDEX_AND_INSERT_FRESH and _op_subphase == 0:
		_drum_index_timer = maxf(0.0, _drum_index_timer - delta)
		var idx_frac: float = 1.0 - (_drum_index_timer / DRUM_INDEX_DURATION_SEC)
		_drum_angle_deg = idx_frac * 180.0
		var r_step: int = int(floorf(idx_frac * 4.0))
		if r_step > _drum_ratchet_step and r_step < 4:
			_drum_ratchet_step = r_step
			drum_index_clanked.emit()
		if _drum_index_timer <= 0.0:
			_drum_angle_deg = 180.0
			_op_subphase = 1
			_target_hoist = 1.0
			if _state != null:
				_state.set_drum_indexing(false)
				_state.set_grapple_extracting(true)
			drum_index_clanked.emit()
			op_cycle_event.emit("drum_index_lock", Vector3(_current_x, _origin_world.y + 3.92, _current_z))

	var effective_target_hoist: float = _target_hoist
	if _op_cycle == OpCycle.NONE and _state != null and effective_target_hoist > _current_hoist:
		var allow_lower: bool = _state.can_lower_hoist_to_core() or _state.can_lower_hoist_to_pool() or _state.can_load_fresh_rod()
		if not allow_lower:
			effective_target_hoist = _current_hoist

	var prev_hoist: float = _current_hoist
	var h_speed: float = _get_active_hoist_speed()
	_current_hoist = move_toward(_current_hoist, effective_target_hoist, h_speed * delta)
	_vel_hoist = (_current_hoist - prev_hoist) / maxf(delta, 0.0001)

	_advance_op_cycle()

	if _state != null:
		_state.set_crane_world_pos(_current_x, _current_z)
		if not is_equal_approx(_state.snout_seal, _current_seal):
			_state.set_snout_seal(_current_seal)
		if not is_equal_approx(_state.seal_pressure_bar, _seal_pressure_bar):
			_state.set_seal_pressure_bar(_seal_pressure_bar)
		if not is_equal_approx(_state.hoist_norm, _current_hoist):
			_state.set_hoist_norm(_current_hoist)

	_apply_transforms()
	_check_clamp_transition(true)
	_update_turret_beacon(delta)
	gantry_motion_changed.emit(_vel_z, _vel_x, _vel_hoist)


func _advance_op_cycle() -> void:
	match _op_cycle:
		OpCycle.LOAD_FRESH:
			if _op_subphase == 1 and _current_hoist >= 0.96:
				_op_subphase = 2
				_target_hoist = 0.0
				op_cycle_event.emit("fresh_grapple_latch", Vector3(_current_x, RBMKSpentFuelRig3D.FRESH_WELL_GRAPPLE_WORLD_Y, _current_z))
			elif _op_subphase == 2 and _current_hoist <= 0.03:
				_op_cycle = OpCycle.NONE
				_op_subphase = 0
				if _state != null:
					_state.set_fresh_rod_in_cask(true)
					_state.set_grapple_extracting(false)
				op_cycle_event.emit("fresh_cask_seated", Vector3(_current_x, RBMKSpentFuelRig3D.CASK_STOWED_WORLD_Y, _current_z))
		OpCycle.EXTRACT_SPENT:
			if _op_subphase == 1 and _current_hoist >= 0.96:
				_op_subphase = 2
				_target_hoist = 0.0
				op_cycle_event.emit("spent_grapple_latch", Vector3(_current_x, RBMKSpentFuelRig3D.CORE_GRAPPLE_WORLD_Y, _current_z))
			elif _op_subphase == 2 and _current_hoist <= 0.03:
				_op_cycle = OpCycle.NONE
				_op_subphase = 0
				if _state != null:
					_state.set_rod_in_cask(true)
					_state.set_grapple_extracting(false)
				op_cycle_event.emit("spent_extracted_cask", Vector3(_current_x, RBMKSpentFuelRig3D.CASK_STOWED_WORLD_Y, _current_z))
		OpCycle.INDEX_AND_INSERT_FRESH:
			if _op_subphase == 1 and _current_hoist >= 0.92:
				if _state != null:
					_state.set_fresh_rod_inserted(true)
				_op_subphase = 2
				_target_hoist = 0.0
				op_cycle_event.emit("fresh_rod_seated", Vector3(_current_x, RBMKSpentFuelRig3D.CORE_GRAPPLE_WORLD_Y, _current_z))
			elif _op_subphase == 2 and _current_hoist <= 0.03:
				_op_cycle = OpCycle.NONE
				_op_subphase = 0
				if _state != null:
					_state.set_grapple_extracting(false)
		OpCycle.DROP_POOL:
			if _op_subphase == 1 and _current_hoist >= 0.94:
				if _state != null:
					_state.set_rod_submerged(true)
				_op_subphase = 2
				_target_hoist = 0.0
				op_cycle_event.emit("pool_rod_released", Vector3(_current_x, RBMKSpentFuelRig3D.POOL_GRAPPLE_WORLD_Y, _current_z))
			elif _op_subphase == 2 and _current_hoist <= 0.03:
				_op_cycle = OpCycle.NONE
				_op_subphase = 0
				if _state != null:
					_state.set_grapple_extracting(false)


func _apply_transforms() -> void:
	var local_z: float = _current_z - _origin_world.z
	var local_x: float = _current_x - _origin_world.x
	if is_instance_valid(_bridge_assembly):
		_bridge_assembly.position.z = local_z
	if is_instance_valid(_trolley_assembly):
		_trolley_assembly.position.x = local_x
		if _trolley_assembly.get_parent() != _bridge_assembly:
			_trolley_assembly.position.z = local_z
	if is_instance_valid(_snout_assembly):
		_snout_assembly.position.y = -SNOUT_STROKE_M * _current_seal
	if is_instance_valid(_cask_drum_assembly):
		_cask_drum_assembly.rotation_degrees.x = _drum_angle_deg
	if is_instance_valid(_drum_indicator_node):
		_drum_indicator_node.rotation_degrees.y = _drum_angle_deg

	if is_instance_valid(_moving_proxy_body):
		var proxy_center_y: float = _origin_world.y - 5.05 - (SNOUT_STROKE_M * _current_seal)
		_moving_proxy_body.global_position = Vector3(_current_x, proxy_center_y, _current_z)


func _check_clamp_transition(emit_op_event: bool = true) -> void:
	var clamped_now: bool = _current_seal >= 0.95
	if clamped_now != _was_clamped:
		_was_clamped = clamped_now
		snout_clamped_changed.emit(clamped_now)
		if emit_op_event:
			var ev: String = "snout_clamped_slam" if clamped_now else "snout_unclamped_lift"
			op_cycle_event.emit(ev, Vector3(_current_x, 0.35 if clamped_now else 0.55, _current_z))


func _update_turret_beacon(delta: float) -> void:
	if _fault_flash_timer > 0.0:
		_fault_flash_timer = maxf(0.0, _fault_flash_timer - delta)
	var rad_pulse: float = _state.radiation_pulse_level if _state != null else 0.0
	var active_alert: bool = is_moving() or rad_pulse > 0.05 or _fault_flash_timer > 0.0 or _pressure_eq_active
	if active_alert:
		_beacon_phase += delta * (10.5 if rad_pulse > 0.2 or _fault_flash_timer > 0.0 else 6.0)
	var pulse: float = 0.5 + 0.5 * sin(_beacon_phase)
	var glow_val: float = 0.40
	var light_val: float = 0.18
	if active_alert:
		var boost: float = 1.0 + rad_pulse * 1.4 + (0.8 if _fault_flash_timer > 0.0 else 0.0)
		glow_val = lerpf(0.65, 4.2, pulse) * boost
		light_val = lerpf(0.6, 5.2, pulse) * boost
	if _turret_beacon_mat != null:
		_turret_beacon_mat.emission_energy_multiplier = glow_val
	if is_instance_valid(_turret_beacon_light):
		_turret_beacon_light.light_energy = light_val
