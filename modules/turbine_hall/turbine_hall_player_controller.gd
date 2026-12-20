class_name TurbineHallPlayerController
extends CharacterBody3D

## Complete First-Person Exploration & Inspection Controller for Sector 84 Basement Turbine Hall.
## Features:
##   - Analytical Jolt CapsuleShape3D collider (walks cleanly up Turbine Island stairs & over cable ramps!)
##   - WASD / Arrow walk, Shift sprint, Space jump (coyote time + jump buffer), Ctrl/C crouch w/ headroom raycast
##   - Tab or Left-Click captures mouse for full 360° FPS look; ESC releases cursor cleanly (MOUSE_MODE_VISIBLE)
##   - Hold Right-Mouse OR Z for smooth inspection zoom (72° -> 40° FOV) with zoom-scaled sensitivity
##   - F toggles handheld operator flashlight (off by default — preserves Chiaroscuro lighting & QA shots!)
##   - V toggles Inspection Fly Mode (3D look-aligned flight to inspect catwalks, 125T crane hook & trusses)
##   - R resets operator to the Collapsed Tunnel No. 4 turnaround apron facing the parked Lada 2106
##   - Stride-synced spatial 6-surface footsteps, acoustic zone routing & fall-scaled landing impacts
##   - Yields cleanly to --qa-smoke auto-camera tour & 3D door/spaker pointer-dragging (never traps OS cursor!)

const WALK_SPEED: float = 4.2
const SPRINT_SPEED: float = 7.0
const CROUCH_SPEED: float = 2.1
const FLY_SPEED: float = 6.5
const FLY_FAST_SPEED: float = 13.0
const ACCEL_RATE: float = 12.0
const DECEL_RATE: float = 14.0
const AIR_ACCEL_RATE: float = 4.2
const GRAVITY: float = 18.0
const JUMP_VELOCITY: float = 5.4
const COYOTE_TIME: float = 0.10
const JUMP_BUFFER_TIME: float = 0.10

const MOUSE_SENSITIVITY: float = 0.0022
const PITCH_LIMIT_DEG: float = 85.0
const STRAFE_ROLL_DEG: float = 1.1

const STAND_EYE_HEIGHT: float = 1.66
const CROUCH_EYE_HEIGHT: float = 1.02
const STAND_CAPSULE_HEIGHT: float = 1.72
const CROUCH_CAPSULE_HEIGHT: float = 1.08
const CAPSULE_RADIUS: float = 0.34
const STRIDE_CROUCH_M: float = 1.30
const STRIDE_WALK_M: float = 1.72
const STRIDE_SPRINT_M: float = 2.05

const BASE_FOV: float = 72.0
const SPRINT_FOV: float = 78.0
const ZOOM_FOV: float = 40.0
const INTERACT_POINTER_RANGE_M: float = 4.2
const INTERACT_POINTER_HALO_RANGE_M: float = 3.8
const ZOOM_DOF_RAY_MAX_DIST: float = 32.0
const ZOOM_DOF_FALLBACK_DIST: float = 2.5
const ZOOM_DOF_TARGET_MARGIN: float = 0.35
const ZOOM_DOF_MIN_DIST: float = 0.55
const ZOOM_DOF_MAX_DIST: float = 22.0
const ZOOM_DOF_FADE_IN_SEC: float = 0.24
const ZOOM_DOF_FADE_OUT_SEC: float = 0.20

const SPAWN_POS: Vector3 = Vector3(-1609.2, 4.44, -114.4)
const SPAWN_LOOK_TARGET: Vector3 = Vector3(-1620.5, 5.65, -111.2)
const BOOKMARK_HALLWAY_POS: Vector3 = Vector3(0.0, 0.02, 47.60)
const BOOKMARK_HALLWAY_LOOK: Vector3 = Vector3(0.0, 1.75, 24.0)
const BOOKMARK_TURBINE_POS: Vector3 = Vector3(0.05, 0.02, 26.28)
const BOOKMARK_TURBINE_LOOK: Vector3 = Vector3(1.10, 2.55, 4.0)
const BOOKMARK_REACTOR_POS: Vector3 = Vector3(0.0, 0.02, -55.20)
const BOOKMARK_REACTOR_LOOK: Vector3 = Vector3(-0.6, 2.20, -73.0)

const SURFACE_FOOTSTEP_PATHS: Dictionary = {
	FootstepSurfaceDetector.SurfaceType.CONCRETE_DRY: [
		"res://assets/audio/footsteps/concrete_dry_v01.wav",
		"res://assets/audio/footsteps/concrete_dry_v02.wav",
		"res://assets/audio/footsteps/concrete_dry_v03.wav",
		"res://assets/audio/footsteps/concrete_dry_v04.wav",
		"res://assets/audio/footsteps/concrete_dry_v05.wav",
	],
	FootstepSurfaceDetector.SurfaceType.CONCRETE_WET: [
		"res://assets/audio/footsteps/concrete_wet_v01.wav",
		"res://assets/audio/footsteps/concrete_wet_v02.wav",
		"res://assets/audio/footsteps/concrete_wet_v03.wav",
		"res://assets/audio/footsteps/concrete_wet_v04.wav",
		"res://assets/audio/footsteps/concrete_wet_v05.wav",
	],
	FootstepSurfaceDetector.SurfaceType.METAL_GRATE: [
		"res://assets/audio/footsteps/metal_grate_v01.wav",
		"res://assets/audio/footsteps/metal_grate_v02.wav",
		"res://assets/audio/footsteps/metal_grate_v03.wav",
		"res://assets/audio/footsteps/metal_grate_v04.wav",
		"res://assets/audio/footsteps/metal_grate_v05.wav",
	],
	FootstepSurfaceDetector.SurfaceType.CAST_IRON_ELENA: [
		"res://assets/audio/footsteps/cast_iron_elena_v01.wav",
		"res://assets/audio/footsteps/cast_iron_elena_v02.wav",
		"res://assets/audio/footsteps/cast_iron_elena_v03.wav",
		"res://assets/audio/footsteps/cast_iron_elena_v04.wav",
		"res://assets/audio/footsteps/cast_iron_elena_v05.wav",
	],
	FootstepSurfaceDetector.SurfaceType.RUBBER_MAT: [
		"res://assets/audio/footsteps/rubber_mat_v01.wav",
		"res://assets/audio/footsteps/rubber_mat_v02.wav",
		"res://assets/audio/footsteps/rubber_mat_v03.wav",
		"res://assets/audio/footsteps/rubber_mat_v04.wav",
	],
	FootstepSurfaceDetector.SurfaceType.EXTERIOR_GRAVEL: [
		"res://assets/audio/footsteps/gravel_crunch_v01.wav",
		"res://assets/audio/footsteps/gravel_crunch_v02.wav",
		"res://assets/audio/footsteps/gravel_crunch_v03.wav",
		"res://assets/audio/footsteps/gravel_crunch_v04.wav",
		"res://assets/audio/footsteps/gravel_crunch_v05.wav",
	],
	FootstepSurfaceDetector.SurfaceType.EXTERIOR_SNOW: [
		"res://assets/audio/footsteps/snow_crunch_v01.wav",
		"res://assets/audio/footsteps/snow_crunch_v02.wav",
		"res://assets/audio/footsteps/snow_crunch_v03.wav",
		"res://assets/audio/footsteps/snow_crunch_v04.wav",
		"res://assets/audio/footsteps/snow_crunch_v05.wav",
	],
}

const LANDING_FOOTSTEP_PATHS: Dictionary = {
	&"concrete": [
		"res://assets/audio/footsteps/land_concrete_v01.wav",
		"res://assets/audio/footsteps/land_concrete_v02.wav",
	],
	&"metal": [
		"res://assets/audio/footsteps/land_metal_v01.wav",
		"res://assets/audio/footsteps/land_metal_v02.wav",
	],
	&"wet": [
		"res://assets/audio/footsteps/land_wet_v01.wav",
		"res://assets/audio/footsteps/land_wet_v02.wav",
	],
	&"snow": [
		"res://assets/audio/footsteps/land_snow_v01.wav",
		"res://assets/audio/footsteps/land_snow_v02.wav",
	],
}

var _collider: CollisionShape3D = null
var _capsule: CapsuleShape3D = null
var _head_pivot: Node3D = null
var _camera: Camera3D = null
var _camera_attributes: CameraAttributesPractical = null
var _dof_tween: Tween = null
var _dof_focus_distance: float = ZOOM_DOF_FALLBACK_DIST
var _qa_dof_preview_active: bool = false
var _flashlight_pivot: Node3D = null
var _flashlight: SpotLight3D = null

var _footstep_player: AudioStreamPlayer3D = null
var _footstep_poly: AudioStreamPolyphonic = null
var _surface_streams: Dictionary = {}
var _landing_streams: Dictionary = {}
var _last_variant_idx: Dictionary = {}
var _current_surface: FootstepSurfaceDetector.SurfaceType = FootstepSurfaceDetector.SurfaceType.CONCRETE_DRY
var _pending_scuff_timer: float = -1.0
var _pending_scuff_vol_offset_db: float = -5.5
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _controls_enabled: bool = true
var _rmb_looking: bool = false
var _crouch_toggled: bool = false
var _is_crouching: bool = false
var _fly_mode: bool = false
var _zooming: bool = false
var _flashlight_on: bool = false
var _flashlight_allowed: bool = true
var _satchel_open: bool = false

var _pitch_rad: float = 0.0
var _bob_phase: float = 0.0
var _stride_accum: float = 0.0
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _was_on_floor: bool = true
var _last_fall_speed: float = 0.0
var _landing_dip: float = 0.0
var _elevator_ride_grace_frames: int = 0
var _rumble_strength: float = 0.0
var _rumble_timer: float = 0.0
var _rumble_duration: float = 0.24
var _rumble_phase: float = 0.0
var _scare_jolt_timer: float = 0.0
var _scare_jolt_dur: float = 0.42
var _scare_jolt_strength: float = 0.0
var _flash_flicker_timer: float = 0.0
var _flash_flicker_dur: float = 0.50
var _current_eye_height: float = STAND_EYE_HEIGHT
var _current_capsule_height: float = STAND_CAPSULE_HEIGHT
var _current_roll_rad: float = 0.0
var _current_fov: float = BASE_FOV
var _in_vehicle: bool = false
var _gamepad_sprint_toggled: bool = false
var _gamepad_zoom_held: bool = false
var _audio_listener: AudioListener3D = null
var _pointer_layer: CanvasLayer = null
var _pointer_overlay: _InteractionPointerOverlay = null
var _pointer_alpha: float = 0.0
var _pointer_focus: float = 0.0
var _qa_pointer_preview: bool = false
var _exterior_compound: ExteriorCompound3D = null
var _left_foot_next: bool = true
var _cold_breath_vfx: GPUParticles3D = null
var _cold_breath_mat: ShaderMaterial = null
var _cold_breath_timer: float = 1.6
var _qa_force_breath: bool = false


func _ready() -> void:
	_rng.randomize()
	collision_layer = 1
	collision_mask = 1
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 0.25
	platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING

	_capsule = CapsuleShape3D.new()
	_capsule.radius = CAPSULE_RADIUS
	_capsule.height = STAND_CAPSULE_HEIGHT

	_collider = CollisionShape3D.new()
	_collider.name = "OperatorCapsuleCollider"
	_collider.shape = _capsule
	_collider.position = Vector3(0.0, STAND_CAPSULE_HEIGHT * 0.5, 0.0)
	add_child(_collider)

	_head_pivot = Node3D.new()
	_head_pivot.name = "HeadPivot"
	_head_pivot.position = Vector3(0.0, STAND_EYE_HEIGHT, 0.0)
	add_child(_head_pivot)

	_camera = Camera3D.new()
	_camera.name = "FirstPersonCamera"
	_camera.fov = BASE_FOV
	_camera.near = 0.08
	_camera.far = 180.0
	_camera_attributes = SovietFilmPostPack.create_camera_attributes(false, 0.0)
	_camera.attributes = _camera_attributes
	_head_pivot.add_child(_camera)

	_audio_listener = AudioListener3D.new()
	_audio_listener.name = "OperatorAudioListener"
	_audio_listener.current = true
	_camera.add_child(_audio_listener)

	_flashlight_pivot = Node3D.new()
	_flashlight_pivot.name = "FlashlightPivot"
	_flashlight_pivot.position = Vector3(0.22, -0.18, -0.54)
	_head_pivot.add_child(_flashlight_pivot)

	_flashlight = SpotLight3D.new()
	_flashlight.name = "OperatorFlashlight"
	_flashlight.visible = false
	_flashlight.light_color = Color("#ffe4b5")
	_flashlight.light_energy = 14.0
	_flashlight.spot_range = 24.0
	_flashlight.spot_angle = 34.0
	_flashlight.spot_attenuation = 1.45
	_flashlight.light_specular = 1.25
	_flashlight.light_volumetric_fog_energy = 0.90
	_flashlight.shadow_enabled = true
	_flashlight.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	_flashlight.shadow_bias = 0.04
	_flashlight_pivot.add_child(_flashlight)

	_setup_footstep_audio()
	_setup_cold_breath_vfx()
	if not Engine.is_editor_hint():
		_pointer_layer = CanvasLayer.new()
		_pointer_layer.name = "InteractionPointerLayer"
		_pointer_layer.layer = 50
		_pointer_layer.visible = false
		add_child(_pointer_layer)

		_pointer_overlay = _InteractionPointerOverlay.new()
		_pointer_overlay.name = "InteractionPointerOverlay"
		_pointer_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_pointer_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		_pointer_layer.add_child(_pointer_overlay)


func _exit_tree() -> void:
	if _dof_tween != null and _dof_tween.is_valid():
		_dof_tween.kill()
	_dof_tween = null
	if is_instance_valid(_camera):
		_camera.attributes = null
	_camera_attributes = null
	if is_instance_valid(_footstep_player):
		_footstep_player.stop()
		_footstep_player.stream = null
	_footstep_player = null
	_footstep_poly = null
	_surface_streams.clear()
	_landing_streams.clear()
	_last_variant_idx.clear()
	_pending_scuff_timer = -1.0
	_elevator_ride_grace_frames = 0
	_rumble_strength = 0.0
	_rumble_timer = 0.0
	_rumble_duration = 0.24
	_rumble_phase = 0.0
	if is_instance_valid(_pointer_overlay):
		if _pointer_overlay.get_parent() != null:
			_pointer_overlay.get_parent().remove_child(_pointer_overlay)
		_pointer_overlay.queue_free()
	_pointer_overlay = null
	if is_instance_valid(_pointer_layer):
		if _pointer_layer.get_parent() != null:
			_pointer_layer.get_parent().remove_child(_pointer_layer)
		_pointer_layer.queue_free()
	_pointer_layer = null
	_pointer_alpha = 0.0
	_pointer_focus = 0.0
	_qa_pointer_preview = false
	if is_instance_valid(_cold_breath_vfx):
		_cold_breath_vfx.emitting = false
		if _cold_breath_vfx.process_material is ParticleProcessMaterial:
			(_cold_breath_vfx.process_material as ParticleProcessMaterial).color_ramp = null
		if _cold_breath_vfx.draw_pass_1 is QuadMesh:
			(_cold_breath_vfx.draw_pass_1 as QuadMesh).material = null
		_cold_breath_vfx.process_material = null
		_cold_breath_vfx.draw_pass_1 = null
	_cold_breath_vfx = null
	if _cold_breath_mat != null:
		_cold_breath_mat.set_shader_parameter("billow_tex", null)
	_cold_breath_mat = null
	_exterior_compound = null
	_flashlight = null
	_flashlight_pivot = null
	_audio_listener = null
	_camera = null
	_head_pivot = null
	_collider = null
	_capsule = null


func get_camera() -> Camera3D:
	return _camera


func set_exterior_compound(ext: ExteriorCompound3D) -> void:
	_exterior_compound = ext


func qa_trigger_cold_breath_puff() -> void:
	_qa_force_breath = true
	if is_instance_valid(_cold_breath_vfx):
		_cold_breath_vfx.visible = true
		_cold_breath_vfx.restart()
		_cold_breath_vfx.emitting = true


func qa_clear_cold_breath_override() -> void:
	_qa_force_breath = false
	if is_instance_valid(_cold_breath_vfx):
		_cold_breath_vfx.emitting = false
		_cold_breath_vfx.visible = false


func is_cold_breath_visible() -> bool:
	return is_instance_valid(_cold_breath_vfx) and _cold_breath_vfx.visible


func get_camera_attributes() -> CameraAttributesPractical:
	return _camera_attributes


func get_flashlight_beam_info() -> Dictionary:
	var active: bool = _flashlight_on and is_instance_valid(_flashlight) and _flashlight.visible
	var origin: Vector3 = _flashlight.global_position if is_instance_valid(_flashlight) else global_position + Vector3(0.0, 1.5, 0.0)
	var dir: Vector3 = (-_flashlight.global_transform.basis.z).normalized() if is_instance_valid(_flashlight) else Vector3.FORWARD
	return {
		"active": active,
		"origin": origin,
		"dir": dir,
		"range": 24.0,
		"half_angle_rad": deg_to_rad(34.0),
	}


func trigger_camera_jolt(strength: float = 1.0, duration: float = 0.42) -> void:
	_scare_jolt_dur = maxf(0.10, duration)
	_scare_jolt_timer = _scare_jolt_dur
	_scare_jolt_strength = clampf(strength, 0.1, 2.0)


func trigger_flashlight_flicker(duration: float = 0.50) -> void:
	_flash_flicker_dur = maxf(0.15, duration)
	_flash_flicker_timer = _flash_flicker_dur


func set_zoom_dof_preview(enabled: bool, focus_dist: float = 1.6) -> void:
	## Deterministic QA helper for --qa-smoke RMB inspection DoF capture (strictly OFF when disabled).
	_qa_dof_preview_active = enabled
	if _dof_tween != null and _dof_tween.is_valid():
		_dof_tween.kill()
	_dof_tween = null
	if _camera_attributes == null:
		return
	if enabled:
		_dof_focus_distance = clampf(focus_dist, 0.35, 30.0)
		_camera_attributes.dof_blur_far_enabled = true
		_camera_attributes.dof_blur_far_distance = _dof_focus_distance
		_camera_attributes.dof_blur_far_transition = SovietFilmPostPack.DEFAULT_ZOOM_DOF_TRANSITION
		_camera_attributes.dof_blur_amount = SovietFilmPostPack.DEFAULT_ZOOM_DOF_AMOUNT
	else:
		_camera_attributes.dof_blur_far_enabled = false
		_camera_attributes.dof_blur_amount = 0.0


func _set_zooming(active: bool) -> void:
	if _zooming == active:
		return
	_zooming = active
	if _qa_dof_preview_active or _camera_attributes == null:
		return
	if _dof_tween != null and _dof_tween.is_valid():
		_dof_tween.kill()
	_dof_tween = null
	if _zooming:
		_dof_focus_distance = _raycast_zoom_focus_distance()
		_camera_attributes.dof_blur_far_enabled = true
		_camera_attributes.dof_blur_far_transition = SovietFilmPostPack.DEFAULT_ZOOM_DOF_TRANSITION
		_camera_attributes.dof_blur_far_distance = _dof_focus_distance
		_dof_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_dof_tween.tween_property(_camera_attributes, "dof_blur_amount", SovietFilmPostPack.DEFAULT_ZOOM_DOF_AMOUNT, ZOOM_DOF_FADE_IN_SEC)
	else:
		_dof_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_dof_tween.tween_property(_camera_attributes, "dof_blur_amount", 0.0, ZOOM_DOF_FADE_OUT_SEC)
		_dof_tween.tween_callback(_disable_far_dof_if_idle)


func _disable_far_dof_if_idle() -> void:
	if not _zooming and not _qa_dof_preview_active and _camera_attributes != null:
		_camera_attributes.dof_blur_far_enabled = false
		_camera_attributes.dof_blur_amount = 0.0


func _raycast_zoom_focus_distance() -> float:
	if _camera == null:
		return ZOOM_DOF_FALLBACK_DIST
	var world: World3D = get_world_3d()
	if world == null:
		return ZOOM_DOF_FALLBACK_DIST
	var ray_from: Vector3 = _camera.global_position
	var ray_dir: Vector3 = -_camera.global_transform.basis.z
	var ray_to: Vector3 = ray_from + ray_dir * ZOOM_DOF_RAY_MAX_DIST
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	query.exclude = [get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return ZOOM_DOF_FALLBACK_DIST
	var hit_pos: Vector3 = hit.get("position", ray_to) as Vector3
	return clampf(ray_from.distance_to(hit_pos) + ZOOM_DOF_TARGET_MARGIN, ZOOM_DOF_MIN_DIST, ZOOM_DOF_MAX_DIST)


func is_crouching() -> bool:
	return _is_crouching


func is_fly_mode() -> bool:
	return _fly_mode


func is_flashlight_on() -> bool:
	return _flashlight_on


func is_zooming() -> bool:
	return _zooming


func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	if not enabled:
		_rmb_looking = false
		_set_zooming(false)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif not GameState.qa_smoke_mode and DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func is_controls_enabled() -> bool:
	return _controls_enabled


func is_in_vehicle() -> bool:
	return _in_vehicle


func set_vehicle_mode(seated: bool) -> void:
	_in_vehicle = seated
	_gamepad_sprint_toggled = false
	_gamepad_zoom_held = false
	InputRouter.set_vehicle_mode(seated)
	if seated:
		_controls_enabled = false
		_rmb_looking = false
		_set_zooming(false)
		_cancel_all_3d_drags()
		visible = false
		velocity = Vector3.ZERO
		collision_layer = 0
		collision_mask = 0
		if _flashlight_on:
			_flashlight_on = false
			if _flashlight != null:
				_flashlight.visible = false
		if is_instance_valid(_pointer_layer):
			_pointer_layer.visible = false
		if is_instance_valid(_cold_breath_vfx):
			_cold_breath_vfx.emitting = false
			_cold_breath_vfx.visible = false
	else:
		visible = true
		collision_layer = 1
		collision_mask = 1
		_controls_enabled = true
		if _camera != null:
			_camera.current = true
		if _audio_listener != null:
			_audio_listener.current = true
		if not GameState.qa_smoke_mode and DisplayServer.get_name() != "headless":
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func qa_set_pointer_preview(enabled: bool, alpha: float = 1.0, focused: bool = true) -> void:
	_qa_pointer_preview = enabled
	if enabled:
		_pointer_alpha = clampf(alpha, 0.0, 1.0)
		_pointer_focus = 1.0 if focused else 0.0
		if is_instance_valid(_pointer_layer):
			_pointer_layer.visible = _pointer_alpha > 0.005
		if is_instance_valid(_pointer_overlay):
			_pointer_overlay.set_state(_pointer_alpha, _pointer_focus)
	else:
		_pointer_alpha = 0.0
		_pointer_focus = 0.0
		if is_instance_valid(_pointer_layer):
			_pointer_layer.visible = false
		if is_instance_valid(_cold_breath_vfx):
			_cold_breath_vfx.emitting = false
			_cold_breath_vfx.visible = false
		if is_instance_valid(_pointer_overlay):
			_pointer_overlay.set_state(0.0, 0.0)


func activate_as_current_camera() -> void:
	if _camera != null:
		_camera.current = true


func orient_toward(world_target: Vector3) -> void:
	var eye_pos: Vector3 = global_position + Vector3(0.0, _current_eye_height, 0.0)
	var to_target: Vector3 = (world_target - eye_pos).normalized()
	var yaw: float = atan2(-to_target.x, -to_target.z)
	rotation.y = yaw
	var limit_rad: float = deg_to_rad(PITCH_LIMIT_DEG)
	_pitch_rad = clampf(asin(clampf(to_target.y, -0.99, 0.99)), -limit_rad, limit_rad)
	if _head_pivot != null:
		_head_pivot.rotation.x = _pitch_rad


func toggle_flashlight() -> void:
	if not _flashlight_allowed:
		_flashlight_on = false
		if _flashlight != null:
			_flashlight.visible = false
		return
	_flashlight_on = not _flashlight_on
	if _flashlight != null:
		_flashlight.visible = _flashlight_on


func set_flashlight_allowed(allowed: bool) -> void:
	_flashlight_allowed = allowed
	if not _flashlight_allowed and _flashlight_on:
		_flashlight_on = false
		if _flashlight != null:
			_flashlight.visible = false


func set_satchel_open_mode(open_on: bool) -> void:
	_satchel_open = open_on
	_rmb_looking = false
	_set_zooming(false)
	_cancel_all_3d_drags()
	if _satchel_open:
		_controls_enabled = false
		velocity = Vector3.ZERO
		if _camera_attributes != null and not _qa_dof_preview_active:
			_camera_attributes.dof_blur_far_enabled = true
			_camera_attributes.dof_blur_far_distance = 0.85
			_camera_attributes.dof_blur_far_transition = 0.85
			_camera_attributes.dof_blur_amount = 0.075
		if not GameState.qa_smoke_mode and DisplayServer.get_name() != "headless":
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		if is_instance_valid(_pointer_layer):
			_pointer_layer.visible = false
		if is_instance_valid(_cold_breath_vfx):
			_cold_breath_vfx.emitting = false
			_cold_breath_vfx.visible = false
	else:
		if _camera_attributes != null and not _qa_dof_preview_active and not _zooming:
			_camera_attributes.dof_blur_far_enabled = false
			_camera_attributes.dof_blur_amount = 0.0
		if not _in_vehicle:
			_controls_enabled = true
			if not GameState.qa_smoke_mode and DisplayServer.get_name() != "headless":
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func is_satchel_open() -> bool:
	return _satchel_open


func set_fly_mode(enabled: bool) -> void:
	if _fly_mode == enabled:
		return
	_fly_mode = enabled
	velocity = Vector3.ZERO
	if _fly_mode:
		_crouch_toggled = false
		_is_crouching = false
		_pending_scuff_timer = -1.0
		collision_mask = 0
		if is_instance_valid(_cold_breath_vfx):
			_cold_breath_vfx.emitting = false
			_cold_breath_vfx.visible = false
	else:
		collision_mask = 1
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		_was_on_floor = false


func set_crouch_toggled(enabled: bool) -> void:
	_crouch_toggled = enabled


func notify_elevator_ride_frame() -> void:
	_elevator_ride_grace_frames = 2
	_last_fall_speed = 0.0
	_landing_dip = 0.0


func apply_mechanical_rumble(intensity: float, duration_sec: float = 0.24) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return
	var clamped_i: float = clampf(intensity, 0.0, 1.0)
	if clamped_i <= 0.01:
		return
	_rumble_strength = maxf(_rumble_strength, clamped_i)
	_rumble_duration = maxf(duration_sec, 0.08)
	_rumble_timer = maxf(_rumble_timer, _rumble_duration)
	InputRouter.rumble(clamped_i * 0.45, clamped_i * 0.75, _rumble_duration)


func reset_to_doorway() -> void:
	_warp_to_bookmark(SPAWN_POS, SPAWN_LOOK_TARGET)


func _warp_to_bookmark(target_pos: Vector3, look_target: Vector3) -> void:
	set_fly_mode(false)
	_crouch_toggled = false
	_is_crouching = false
	_pending_scuff_timer = -1.0
	_current_capsule_height = STAND_CAPSULE_HEIGHT
	_current_eye_height = STAND_EYE_HEIGHT
	_landing_dip = 0.0
	_elevator_ride_grace_frames = 0
	_rumble_strength = 0.0
	_rumble_timer = 0.0
	_rumble_duration = 0.24
	_rumble_phase = 0.0
	if _capsule != null:
		_capsule.height = STAND_CAPSULE_HEIGHT
	if _collider != null:
		_collider.position.y = STAND_CAPSULE_HEIGHT * 0.5
	if _head_pivot != null:
		_head_pivot.position = Vector3(0.0, STAND_EYE_HEIGHT, 0.0)
	velocity = Vector3.ZERO
	global_position = target_pos
	orient_toward(look_target)


func _any_3d_interactable_dragging() -> bool:
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	for node: Node in tree.get_nodes_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		if node.has_method("is_dragging") and bool(node.call("is_dragging")):
			return true
	return false


func _cancel_all_3d_drags() -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	for node: Node in tree.get_nodes_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		if node.has_method("cancel_drag"):
			node.call("cancel_drag")


func _raycast_hits_3d_interactable(screen_pos: Vector2) -> bool:
	if _camera == null:
		return false
	var world: World3D = get_world_3d()
	if world == null:
		return false
	var ray_from: Vector3 = _camera.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + _camera.project_ray_normal(screen_pos) * 6.5
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1) | (1 << 5))
	query.exclude = [get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	var collider_obj: CollisionObject3D = hit.get("collider") as CollisionObject3D
	if collider_obj == null:
		return false
	return (collider_obj.collision_layer & ((1 << 1) | (1 << 5))) != 0


func _has_standing_headroom() -> bool:
	var world: World3D = get_world_3d()
	if world == null:
		return true
	var from_pos: Vector3 = global_position + Vector3(0.0, CROUCH_CAPSULE_HEIGHT - 0.05, 0.0)
	var to_pos: Vector3 = global_position + Vector3(0.0, STAND_CAPSULE_HEIGHT + 0.04, 0.0)
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from_pos, to_pos, 1)
	query.exclude = [get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	return hit.is_empty()


func _input(event: InputEvent) -> void:
	if _in_vehicle or not _controls_enabled or GameState.qa_smoke_mode:
		return
	# Sync mouse/drag state immediately on ESC (toggle_mouse) before GameState consumes the event!
	if event.is_action_pressed("toggle_mouse"):
		_rmb_looking = false
		_gamepad_zoom_held = false
		_set_zooming(false)
		_cancel_all_3d_drags()


func _unhandled_input(event: InputEvent) -> void:
	if _in_vehicle or not _controls_enabled or GameState.qa_smoke_mode:
		return

	if event.is_action_pressed("flashlight"):
		toggle_flashlight()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("crouch"):
		if not _fly_mode:
			set_crouch_toggled(not _crouch_toggled)
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("jump"):
		if not _fly_mode:
			_jump_buffer_timer = JUMP_BUFFER_TIME
			get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton and event.is_action_pressed("sprint"):
		_gamepad_sprint_toggled = not _gamepad_sprint_toggled
		get_viewport().set_input_as_handled()
		return
	if event is InputEventAction:
		if event.is_action_pressed("secondary_action"):
			_gamepad_zoom_held = true
			_set_zooming(true)
			get_viewport().set_input_as_handled()
			return
		elif event.is_action_released("secondary_action"):
			_gamepad_zoom_held = false
			_set_zooming(false)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed and not ek.echo:
			match ek.physical_keycode:
				KEY_TAB:
					_rmb_looking = false
					_set_zooming(false)
					if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
						Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
					else:
						Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
					get_viewport().set_input_as_handled()
					return
				KEY_V:
					set_fly_mode(not _fly_mode)
					get_viewport().set_input_as_handled()
					return
				KEY_R:
					reset_to_doorway()
					get_viewport().set_input_as_handled()
					return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE and not _any_3d_interactable_dragging():
				if not _raycast_hits_3d_interactable(mb.position):
					Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
					get_viewport().set_input_as_handled()
					return
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and not _rmb_looking:
				_set_zooming(mb.pressed)
				get_viewport().set_input_as_handled()
				return
			_rmb_looking = mb.pressed
			if _rmb_looking:
				_cancel_all_3d_drags()
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			else:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseMotion:
		# If cursor was released (e.g., via ESC), clear stale look/zoom flags immediately!
		if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
			_rmb_looking = false
			_set_zooming(false)
			return
		# Yield mouse motion to active 3D door/spaker pointer-drag interactions!
		if _any_3d_interactable_dragging():
			return
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var zoom_scale: float = clampf(_current_fov / BASE_FOV, 0.35, 1.15)
		var sens: float = MOUSE_SENSITIVITY * zoom_scale
		rotate_y(-mm.relative.x * sens)
		var limit_rad: float = deg_to_rad(PITCH_LIMIT_DEG)
		_pitch_rad = clampf(_pitch_rad - mm.relative.y * sens, -limit_rad, limit_rad)
		if _head_pivot != null:
			_head_pivot.rotation.x = _pitch_rad
		if _flashlight_pivot != null:
			_flashlight_pivot.rotation.y = clampf(_flashlight_pivot.rotation.y - mm.relative.x * 0.0012, -0.10, 0.10)
			_flashlight_pivot.rotation.x = clampf(_flashlight_pivot.rotation.x - mm.relative.y * 0.0012, -0.08, 0.08)
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if _in_vehicle or not _controls_enabled or GameState.qa_smoke_mode:
		if (_in_vehicle or _fly_mode) and not _qa_force_breath and is_instance_valid(_cold_breath_vfx):
			_cold_breath_vfx.emitting = false
			_cold_breath_vfx.visible = false
		return

	var move_vec: Vector2 = InputRouter.get_move_vector()
	if _gamepad_sprint_toggled and (move_vec.length() < 0.15 or _is_crouching):
		_gamepad_sprint_toggled = false

	var is_sprinting: bool = Input.is_action_pressed(&"sprint") or _gamepad_sprint_toggled
	var zoom_held: bool = _zooming or _gamepad_zoom_held or Input.is_physical_key_pressed(KEY_Z)

	if InputRouter.is_gamepad_mode() and not _any_3d_interactable_dragging():
		var zoom_scale: float = clampf(_current_fov / BASE_FOV, 0.35, 1.15)
		var look_rad: Vector2 = InputRouter.get_look_delta_rad(delta, zoom_scale)
		if look_rad.length_squared() > 0.0000001:
			rotate_y(-look_rad.x)
			var limit_rad: float = deg_to_rad(PITCH_LIMIT_DEG)
			_pitch_rad = clampf(_pitch_rad - look_rad.y, -limit_rad, limit_rad)
			if _head_pivot != null:
				_head_pivot.rotation.x = _pitch_rad
			if _flashlight_pivot != null:
				_flashlight_pivot.rotation.y = clampf(_flashlight_pivot.rotation.y - look_rad.x * 0.25, -0.10, 0.10)
				_flashlight_pivot.rotation.x = clampf(_flashlight_pivot.rotation.x - look_rad.y * 0.25, -0.08, 0.08)

	if _fly_mode:
		_process_fly_movement(delta, move_vec, is_sprinting)
	else:
		_process_walk_movement(delta, move_vec, is_sprinting)

	_update_camera_and_flashlight_polish(delta, move_vec, is_sprinting, zoom_held)


func _process_fly_movement(delta: float, move_vec: Vector2, is_sprinting: bool) -> void:
	var cam_basis: Basis = _camera.global_transform.basis if _camera != null else transform.basis
	var wish_dir: Vector3 = (cam_basis * Vector3(move_vec.x, 0.0, move_vec.y))
	if Input.is_physical_key_pressed(KEY_SPACE):
		wish_dir.y += 1.0
	if Input.is_physical_key_pressed(KEY_CTRL) or Input.is_physical_key_pressed(KEY_C):
		wish_dir.y -= 1.0
	if wish_dir.length_squared() > 0.001:
		wish_dir = wish_dir.normalized()

	var target_vel: Vector3 = wish_dir * (FLY_FAST_SPEED if is_sprinting else FLY_SPEED)
	velocity = velocity.lerp(target_vel, clampf(delta * ACCEL_RATE, 0.0, 1.0))
	global_position += velocity * delta


func _process_walk_movement(delta: float, move_vec: Vector2, is_sprinting: bool) -> void:
	var want_crouch: bool = _crouch_toggled or Input.is_physical_key_pressed(KEY_CTRL)
	if want_crouch:
		_is_crouching = true
	elif _is_crouching and _has_standing_headroom():
		_is_crouching = false

	var target_cap_h: float = CROUCH_CAPSULE_HEIGHT if _is_crouching else STAND_CAPSULE_HEIGHT
	var target_eye_h: float = CROUCH_EYE_HEIGHT if _is_crouching else STAND_EYE_HEIGHT
	var crouch_blend: float = clampf(delta * 11.0, 0.0, 1.0)
	_current_capsule_height = lerpf(_current_capsule_height, target_cap_h, crouch_blend)
	_current_eye_height = lerpf(_current_eye_height, target_eye_h, crouch_blend)
	if _capsule != null:
		_capsule.height = _current_capsule_height
	if _collider != null:
		_collider.position.y = _current_capsule_height * 0.5

	var wish_dir: Vector3 = Vector3.ZERO
	if move_vec.length_squared() > 0.001:
		wish_dir = (transform.basis * Vector3(move_vec.x, 0.0, move_vec.y)).normalized()

	var target_speed: float = WALK_SPEED
	if _is_crouching:
		target_speed = CROUCH_SPEED
	elif is_sprinting and move_vec.y <= 0.1:
		target_speed = SPRINT_SPEED

	var target_vel: Vector3 = wish_dir * target_speed
	var riding_elev: bool = _elevator_ride_grace_frames > 0
	if riding_elev:
		_elevator_ride_grace_frames -= 1
	var on_floor_now: bool = is_on_floor() or (riding_elev and velocity.y <= 0.15)
	var accel: float = AIR_ACCEL_RATE
	if on_floor_now:
		accel = ACCEL_RATE if wish_dir.length_squared() > 0.001 else DECEL_RATE
	var blend: float = clampf(delta * accel, 0.0, 1.0)
	velocity.x = lerpf(velocity.x, target_vel.x, blend)
	velocity.z = lerpf(velocity.z, target_vel.z, blend)

	if on_floor_now:
		_coyote_timer = COYOTE_TIME
		if velocity.y < 0.0:
			velocity.y = -0.5
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
		velocity.y -= GRAVITY * delta
		_last_fall_speed = maxf(_last_fall_speed, -velocity.y)

	_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)
	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		_last_fall_speed = 0.0

	move_and_slide()

	for sci: int in range(get_slide_collision_count()):
		var scol: KinematicCollision3D = get_slide_collision(sci)
		if scol == null:
			continue
		var scollider: Object = scol.get_collider()
		if scollider is RigidBody3D and (scollider as Node).is_in_group(&"sector84_physics_props"):
			var rb: RigidBody3D = scollider as RigidBody3D
			var push_dir: Vector3 = -scol.get_normal()
			push_dir.y = 0.0
			if push_dir.length_squared() > 0.001:
				push_dir = push_dir.normalized()
				var push_mag: float = clampf(Vector2(velocity.x, velocity.z).length() * 1.35, 1.1, 4.8)
				var offset: Vector3 = scol.get_position() - rb.global_position
				rb.apply_impulse(push_dir * push_mag, Vector3(offset.x, clampf(offset.y, -0.25, 0.28), offset.z))

	var post_floor: bool = is_on_floor()
	if riding_elev and velocity.y <= 0.15:
		post_floor = true
		_last_fall_speed = 0.0
		_landing_dip = 0.0
	elif post_floor and not _was_on_floor:
		_landing_dip = clampf(_last_fall_speed * 0.018, 0.0, 0.14)
		if _last_fall_speed > 2.2:
			_play_landing_footstep(_last_fall_speed)
		_last_fall_speed = 0.0
	_was_on_floor = post_floor

	if _pending_scuff_timer > 0.0:
		_pending_scuff_timer -= delta
		if _pending_scuff_timer <= 0.0:
			_pending_scuff_timer = -1.0
			if post_floor and not _fly_mode:
				_play_surface_footstep(false, _pending_scuff_vol_offset_db)

	# Subtle walk figure-8 head-bob + stride-triggered surface-aware footsteps
	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
	if post_floor and horiz_speed > 0.35:
		var is_sprint_stride: bool = is_sprinting and not _is_crouching and move_vec.y <= 0.1
		var stride_m: float = STRIDE_CROUCH_M if _is_crouching else (STRIDE_SPRINT_M if is_sprint_stride else STRIDE_WALK_M)
		var step_dist: float = horiz_speed * delta
		_bob_phase += step_dist * 3.4
		_stride_accum += step_dist
		if _stride_accum >= stride_m:
			_stride_accum = fposmod(_stride_accum, stride_m)
			_play_surface_footstep(is_sprint_stride)
		if is_instance_valid(_exterior_compound) and global_position.x < -200.0:
			_exterior_compound.notify_player_brush_motion(global_position, velocity, delta)

	_update_cold_breath_vfx(delta, horiz_speed, is_sprinting)


func _update_camera_and_flashlight_polish(
	delta: float,
	move_vec: Vector2,
	is_sprinting: bool,
	zoom_held: bool
) -> void:
	_landing_dip = lerpf(_landing_dip, 0.0, clampf(delta * 12.0, 0.0, 1.0))

	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
	var bob_y: float = 0.0
	var bob_x: float = 0.0
	if not _fly_mode and is_on_floor() and horiz_speed > 0.35:
		var bob_amp: float = 0.020 if _is_crouching else (0.042 if is_sprinting else 0.030)
		bob_y = sin(_bob_phase) * bob_amp
		bob_x = cos(_bob_phase * 0.5) * bob_amp * 0.45

	var rumble_off: Vector3 = Vector3.ZERO
	if _rumble_timer > 0.0:
		_rumble_timer = maxf(0.0, _rumble_timer - delta)
		_rumble_phase += delta * 48.0
		var env: float = clampf(_rumble_timer / maxf(_rumble_duration, 0.01), 0.0, 1.0)
		var amp: float = _rumble_strength * env * env * 0.010
		rumble_off = Vector3(sin(_rumble_phase * 1.13) * amp * 0.55, cos(_rumble_phase * 1.71) * amp, 0.0)
		if _rumble_timer <= 0.0:
			_rumble_strength = 0.0

	if _head_pivot != null:
		var target_pos: Vector3 = Vector3(bob_x, _current_eye_height + bob_y - _landing_dip, 0.0) + rumble_off
		_head_pivot.position = _head_pivot.position.lerp(target_pos, clampf(delta * 16.0, 0.0, 1.0))

	if _camera != null:
		var target_roll: float = -move_vec.x * deg_to_rad(STRAFE_ROLL_DEG) * (0.35 if zoom_held else 1.0)
		_current_roll_rad = lerpf(_current_roll_rad, target_roll, clampf(delta * 10.0, 0.0, 1.0))
		var jolt_roll: float = 0.0
		var jolt_pitch: float = 0.0
		if _scare_jolt_timer > 0.0:
			_scare_jolt_timer = maxf(0.0, _scare_jolt_timer - delta)
			var sj_env: float = clampf(_scare_jolt_timer / maxf(_scare_jolt_dur, 0.01), 0.0, 1.0)
			var sj_w: float = sj_env * sj_env * _scare_jolt_strength
			var sj_ph: float = (1.0 - sj_env) * 44.0
			jolt_pitch = sin(sj_ph * 1.35) * 0.055 * sj_w
			jolt_roll = cos(sj_ph * 1.85) * 0.048 * sj_w
			if _scare_jolt_timer <= 0.0:
				_scare_jolt_strength = 0.0
		_camera.rotation.z = _current_roll_rad + jolt_roll
		_camera.rotation.x = jolt_pitch

		var target_fov: float = BASE_FOV
		if zoom_held:
			target_fov = ZOOM_FOV
		elif is_sprinting and not _is_crouching and horiz_speed > WALK_SPEED + 0.6:
			target_fov = SPRINT_FOV
		_current_fov = lerpf(_current_fov, target_fov, clampf(delta * 11.0, 0.0, 1.0))
		_camera.fov = _current_fov

		# Continuously raycast-focus far DoF strictly while RMB _zooming is held (100% OFF during normal walking!)
		if _zooming and not _qa_dof_preview_active and _camera_attributes != null:
			var target_focus: float = _raycast_zoom_focus_distance()
			_dof_focus_distance = lerpf(_dof_focus_distance, target_focus, clampf(delta * 10.0, 0.0, 1.0))
			_camera_attributes.dof_blur_far_distance = _dof_focus_distance

	if _flash_flicker_timer > 0.0 and is_instance_valid(_flashlight):
		_flash_flicker_timer = maxf(0.0, _flash_flicker_timer - delta)
		var ff_prog: float = 1.0 - (_flash_flicker_timer / maxf(_flash_flicker_dur, 0.01))
		var ff_mult: float = 1.0
		if ff_prog < 0.20:
			ff_mult = 0.0
		elif ff_prog < 0.34:
			ff_mult = 1.1
		elif ff_prog < 0.56:
			ff_mult = 0.05
		elif ff_prog < 0.78:
			ff_mult = 0.75
		if _flash_flicker_timer <= 0.0:
			_flashlight.light_energy = 14.0
			_flashlight.visible = _flashlight_on
		elif _flashlight_on:
			_flashlight.visible = ff_mult > 0.03
			_flashlight.light_energy = 14.0 * ff_mult

	if _flashlight_pivot != null:
		_flashlight_pivot.rotation.x = lerpf(_flashlight_pivot.rotation.x, 0.0, clampf(delta * 10.0, 0.0, 1.0))
		_flashlight_pivot.rotation.y = lerpf(_flashlight_pivot.rotation.y, 0.0, clampf(delta * 10.0, 0.0, 1.0))


func _resolve_current_footstep_surface() -> FootstepSurfaceDetector.SurfaceType:
	if is_instance_valid(_exterior_compound) and global_position.x < -18.5 and global_position.y >= 3.80:
		var ext_surf: int = _exterior_compound.get_surface_type_at(global_position)
		if ext_surf == ExteriorCompound3D.SurfaceType.SNOW:
			return FootstepSurfaceDetector.SurfaceType.EXTERIOR_SNOW
		if ext_surf == ExteriorCompound3D.SurfaceType.GRAVEL:
			return FootstepSurfaceDetector.SurfaceType.EXTERIOR_GRAVEL
		return FootstepSurfaceDetector.SurfaceType.CONCRETE_DRY
	if is_inside_tree():
		var world: World3D = get_world_3d()
		if world != null:
			return FootstepSurfaceDetector.detect_surface(world, global_position, get_rid())
	return FootstepSurfaceDetector.SurfaceType.CONCRETE_DRY


func get_current_footstep_surface() -> String:
	_current_surface = _resolve_current_footstep_surface()
	return FootstepSurfaceDetector.surface_name(_current_surface)


func _setup_cold_breath_vfx() -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless" or _camera == null:
		return
	var sh_path: String = "res://shared/shaders/steam_plume_soft.gdshader"
	if not ResourceLoader.exists(sh_path):
		return
	var sh: Shader = load(sh_path) as Shader
	var btex: Texture2D = Sector84Volumetrics.load_steam_billow_tex()
	if sh == null:
		return
	_cold_breath_mat = ShaderMaterial.new()
	_cold_breath_mat.shader = sh
	if btex != null:
		_cold_breath_mat.set_shader_parameter("billow_tex", btex)
	_cold_breath_mat.set_shader_parameter("steam_color_core", Color("#d4e4f4"))
	_cold_breath_mat.set_shader_parameter("steam_color_edge", Color("#7b96b2"))
	_cold_breath_mat.set_shader_parameter("ambient_floor_color", Color("#34495e"))
	_cold_breath_mat.set_shader_parameter("density_multiplier", 0.36)
	_cold_breath_mat.set_shader_parameter("max_alpha", 0.22)
	_cold_breath_mat.set_shader_parameter("depth_fade_distance", 0.35)
	_cold_breath_mat.set_shader_parameter("near_fade_start", 0.14)
	_cold_breath_mat.set_shader_parameter("near_fade_end", 0.36)
	_cold_breath_mat.set_shader_parameter("radial_softness", 2.4)

	var b_grad: Gradient = Gradient.new()
	b_grad.offsets = PackedFloat32Array([0.0, 0.16, 0.65, 1.0])
	b_grad.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.42), Color(1, 1, 1, 0.0)])
	var b_ramp: GradientTexture1D = GradientTexture1D.new()
	b_ramp.gradient = b_grad

	var b_quad: QuadMesh = QuadMesh.new()
	b_quad.size = Vector2(0.18, 0.18)
	b_quad.material = _cold_breath_mat

	_cold_breath_vfx = GPUParticles3D.new()
	_cold_breath_vfx.name = "PlayerColdBreathVFX"
	_cold_breath_vfx.position = Vector3(0.06, -0.16, -0.44)
	_cold_breath_vfx.amount = 10
	_cold_breath_vfx.lifetime = 1.35
	_cold_breath_vfx.one_shot = true
	_cold_breath_vfx.explosiveness = 0.55
	_cold_breath_vfx.local_coords = false
	_cold_breath_vfx.emitting = false
	_cold_breath_vfx.visible = false
	_cold_breath_vfx.visibility_aabb = AABB(Vector3(-2.0, -1.5, -2.0), Vector3(4.0, 3.0, 4.0))

	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.03
	pm.direction = Vector3(0.06, 0.14, -1.0).normalized()
	pm.spread = 18.0
	pm.initial_velocity_min = 0.55
	pm.initial_velocity_max = 0.95
	pm.gravity = Vector3(-0.35, 0.22, 0.14)
	pm.damping_min = 0.85
	pm.damping_max = 1.45
	pm.scale_min = 0.65
	pm.scale_max = 1.65
	pm.color_ramp = b_ramp
	_cold_breath_vfx.process_material = pm
	_cold_breath_vfx.draw_pass_1 = b_quad
	_camera.add_child(_cold_breath_vfx)


func _update_cold_breath_vfx(delta: float, horiz_speed: float, is_sprinting: bool) -> void:
	if not is_instance_valid(_cold_breath_vfx):
		return
	var is_outdoor_foot: bool = (global_position.x < -18.5 and not _in_vehicle and not _fly_mode)
	if not is_outdoor_foot and not _qa_force_breath:
		_cold_breath_vfx.emitting = false
		_cold_breath_vfx.visible = false
		return
	_cold_breath_vfx.visible = true
	if _qa_force_breath:
		return
	var exhale_interval: float = 1.75 if (is_sprinting and horiz_speed > 4.5) else (2.65 if horiz_speed > 0.5 else 3.55)
	_cold_breath_timer -= delta
	if _cold_breath_timer <= 0.0:
		_cold_breath_timer = exhale_interval * _rng.randf_range(0.88, 1.15)
		var pm: ParticleProcessMaterial = _cold_breath_vfx.process_material as ParticleProcessMaterial
		if pm != null:
			var speed_boost: float = clampf(horiz_speed, 0.0, 5.5) * 0.48
			pm.initial_velocity_min = 0.55 + speed_boost
			pm.initial_velocity_max = 0.95 + speed_boost * 1.15
		_cold_breath_vfx.restart()
		_cold_breath_vfx.emitting = true


func _load_stream_list(paths: Array) -> Array[AudioStream]:
	var loaded: Array[AudioStream] = []
	for p_var: Variant in paths:
		var p: String = str(p_var)
		if ResourceLoader.exists(p):
			var s: AudioStream = load(p) as AudioStream
			if s != null:
				loaded.append(s)
	return loaded


func _setup_footstep_audio() -> void:
	_surface_streams.clear()
	_landing_streams.clear()
	_last_variant_idx.clear()

	for surface_key: Variant in SURFACE_FOOTSTEP_PATHS.keys():
		var raw_paths: Array = SURFACE_FOOTSTEP_PATHS[surface_key] as Array
		_surface_streams[surface_key] = _load_stream_list(raw_paths)

	# METAL_PLATE reuses cast-iron Elena streams with brighter pitch modulation
	var elena_streams: Array = _surface_streams.get(FootstepSurfaceDetector.SurfaceType.CAST_IRON_ELENA, []) as Array
	_surface_streams[FootstepSurfaceDetector.SurfaceType.METAL_PLATE] = elena_streams

	for land_key: Variant in LANDING_FOOTSTEP_PATHS.keys():
		var raw_land_paths: Array = LANDING_FOOTSTEP_PATHS[land_key] as Array
		_landing_streams[land_key] = _load_stream_list(raw_land_paths)

	_footstep_poly = AudioStreamPolyphonic.new()
	_footstep_poly.polyphony = 6

	TurbineHallAudioRig3D.ensure_hall_reverb_bus()
	_footstep_player = AudioStreamPlayer3D.new()
	_footstep_player.name = "SurfaceFootstepsPlayer"
	_footstep_player.position = Vector3(0.0, 0.12, 0.0)
	_footstep_player.stream = _footstep_poly
	_footstep_player.bus = _resolve_footstep_bus(global_position)
	_footstep_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_footstep_player.unit_size = 2.0
	_footstep_player.max_distance = 14.0
	_footstep_player.volume_db = -3.0
	add_child(_footstep_player)
	if TurbineHallAudioRig3D.is_audio_playback_supported():
		_footstep_player.play()


func _resolve_footstep_bus(world_pos: Vector3) -> StringName:
	var zone_bus: StringName = FootstepSurfaceDetector.detect_acoustic_zone(world_pos)
	if AudioServer.get_bus_index(zone_bus) != -1:
		return zone_bus
	if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL) != -1:
		return TurbineHallAudioRig3D.BUS_TURBINE_HALL
	return &"Master"


func _pick_non_repeating_stream(shuffle_key: Variant, streams: Array) -> AudioStream:
	if streams.is_empty():
		return null
	if streams.size() == 1:
		_last_variant_idx[shuffle_key] = 0
		return streams[0] as AudioStream
	var prev_idx: int = int(_last_variant_idx.get(shuffle_key, -1))
	var idx: int = _rng.randi_range(0, streams.size() - 1)
	if idx == prev_idx:
		idx = (idx + _rng.randi_range(1, streams.size() - 1)) % streams.size()
	_last_variant_idx[shuffle_key] = idx
	return streams[idx] as AudioStream


func _play_surface_footstep(is_sprinting_step: bool, vol_offset_db: float = 0.0) -> void:
	_current_surface = _resolve_current_footstep_surface()
	if _current_surface == FootstepSurfaceDetector.SurfaceType.EXTERIOR_SNOW and is_instance_valid(_exterior_compound):
		_exterior_compound.notify_player_snow_footprint(global_position, rotation.y, _left_foot_next)
		_left_foot_next = not _left_foot_next
	if _footstep_player == null or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return

	var streams: Array = _surface_streams.get(_current_surface, []) as Array
	if streams.is_empty():
		streams = _surface_streams.get(FootstepSurfaceDetector.SurfaceType.CONCRETE_DRY, []) as Array
	var clip: AudioStream = _pick_non_repeating_stream(int(_current_surface), streams)
	if clip == null:
		return

	var vol_db: float = _rng.randf_range(-3.5, -1.5)
	var pitch: float = _rng.randf_range(0.94, 1.06)
	if _current_surface == FootstepSurfaceDetector.SurfaceType.EXTERIOR_SNOW:
		vol_db -= 1.2
		pitch = _rng.randf_range(0.86, 0.98)
	elif _current_surface == FootstepSurfaceDetector.SurfaceType.EXTERIOR_GRAVEL:
		pitch = _rng.randf_range(0.94, 1.08)
	if _is_crouching:
		vol_db -= 8.0
		pitch = _rng.randf_range(0.88, 0.96)
	elif is_sprinting_step:
		vol_db += 2.0
		pitch = _rng.randf_range(1.00, 1.12)
	vol_db += vol_offset_db
	if _current_surface == FootstepSurfaceDetector.SurfaceType.METAL_PLATE:
		pitch *= 1.12

	_footstep_player.bus = _resolve_footstep_bus(global_position)
	if not _footstep_player.playing:
		_footstep_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _footstep_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(clip, 0.0, vol_db, pitch)


func _play_landing_footstep(fall_speed: float) -> void:
	_current_surface = _resolve_current_footstep_surface()
	if _current_surface == FootstepSurfaceDetector.SurfaceType.EXTERIOR_SNOW and is_instance_valid(_exterior_compound):
		_exterior_compound.notify_player_snow_footprint(global_position, rotation.y, true)
		_exterior_compound.notify_player_snow_footprint(global_position, rotation.y, false)
	if _footstep_player == null or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return

	var land_key: StringName = &"concrete"
	match _current_surface:
		FootstepSurfaceDetector.SurfaceType.CONCRETE_WET:
			land_key = &"wet"
		FootstepSurfaceDetector.SurfaceType.EXTERIOR_SNOW:
			land_key = &"snow"
		FootstepSurfaceDetector.SurfaceType.METAL_GRATE, FootstepSurfaceDetector.SurfaceType.CAST_IRON_ELENA, FootstepSurfaceDetector.SurfaceType.METAL_PLATE:
			land_key = &"metal"
		_:
			land_key = &"concrete"

	var land_streams: Array = _landing_streams.get(land_key, []) as Array
	var clip: AudioStream = _pick_non_repeating_stream(land_key, land_streams)
	if clip == null:
		_play_surface_footstep(false, 2.0)
		return

	var impact_norm: float = clampf((fall_speed - 2.2) / 9.0, 0.0, 1.0)
	var land_vol_db: float = lerpf(-5.0, 2.5, impact_norm)
	var land_pitch: float = lerpf(0.92, 1.08, impact_norm) * _rng.randf_range(0.97, 1.03)
	if _current_surface == FootstepSurfaceDetector.SurfaceType.METAL_PLATE:
		land_pitch *= 1.10
	elif _current_surface == FootstepSurfaceDetector.SurfaceType.RUBBER_MAT:
		land_vol_db -= 3.0
		land_pitch *= 0.92

	_footstep_player.bus = _resolve_footstep_bus(global_position)
	if not _footstep_player.playing:
		_footstep_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _footstep_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(clip, 0.0, land_vol_db, land_pitch)

	_pending_scuff_vol_offset_db = lerpf(-6.5, -3.5, impact_norm)
	_pending_scuff_timer = 0.085


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_update_interaction_pointer(delta)


func _update_interaction_pointer(delta: float) -> void:
	if not is_instance_valid(_pointer_layer) or not is_instance_valid(_pointer_overlay):
		return
	if _qa_pointer_preview:
		_pointer_layer.visible = (_pointer_alpha > 0.005)
		return

	var target_alpha: float = 0.0
	var target_focus: float = 0.0
	if _controls_enabled and not GameState.qa_smoke_mode and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and _camera != null:
		var vp_size: Vector2 = get_viewport().get_visible_rect().size
		var center: Vector2 = vp_size * 0.5
		if _raycast_hits_layer2_at(center, INTERACT_POINTER_RANGE_M):
			target_alpha = 1.0
			target_focus = 1.0
		elif _any_3d_interactable_dragging():
			target_alpha = 0.72
			target_focus = 1.0
		else:
			var halo_px: float = vp_size.y * 0.026
			var halo_offsets: Array[Vector2] = [
				Vector2(halo_px, 0.0),
				Vector2(-halo_px, 0.0),
				Vector2(0.0, halo_px),
				Vector2(0.0, -halo_px),
			]
			for off: Vector2 in halo_offsets:
				if _raycast_hits_layer2_at(center + off, INTERACT_POINTER_HALO_RANGE_M):
					target_alpha = 0.42
					target_focus = 0.0
					break

	var alpha_speed: float = 10.0 if target_alpha > _pointer_alpha else 6.5
	_pointer_alpha = lerpf(_pointer_alpha, target_alpha, clampf(delta * alpha_speed, 0.0, 1.0))
	_pointer_focus = lerpf(_pointer_focus, target_focus, clampf(delta * 12.0, 0.0, 1.0))
	if _pointer_alpha < 0.005 and target_alpha <= 0.0:
		_pointer_alpha = 0.0

	var show_pointer: bool = _pointer_alpha > 0.005
	_pointer_layer.visible = show_pointer
	if show_pointer:
		_pointer_overlay.set_state(_pointer_alpha, _pointer_focus)


func _raycast_hits_layer2_at(screen_pos: Vector2, max_dist: float) -> bool:
	if _camera == null:
		return false
	var world: World3D = get_world_3d()
	if world == null:
		return false
	var ray_from: Vector3 = _camera.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + _camera.project_ray_normal(screen_pos) * max_dist
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1) | (1 << 5))
	query.exclude = [get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	var collider_obj: CollisionObject3D = hit.get("collider") as CollisionObject3D
	if collider_obj == null:
		return false
	return (collider_obj.collision_layer & ((1 << 1) | (1 << 5))) != 0


class _InteractionPointerOverlay extends Control:
	var _alpha: float = 0.0
	var _focus: float = 0.0

	func set_state(a: float, f: float) -> void:
		if absf(a - _alpha) > 0.002 or absf(f - _focus) > 0.002:
			_alpha = a
			_focus = f
			queue_redraw()
		elif a > 0.005 and (_alpha <= 0.005):
			_alpha = a
			_focus = f
			queue_redraw()

	func _draw() -> void:
		if _alpha <= 0.005:
			return
		var center: Vector2 = size * 0.5
		var s: float = maxf(size.y / 2160.0, 0.5)
		var col_paper: Color = Color("#e6dec3")
		var col_amber: Color = Color("#ffb000")

		draw_circle(center, 5.6 * s, Color(0.06, 0.06, 0.06, 0.58 * _alpha))

		var dot_col: Color = col_paper.lerp(col_amber, _focus * 0.35)
		dot_col.a = _alpha
		draw_circle(center, 3.6 * s, dot_col)

		var ring_r: float = lerpf(22.0, 14.0, _focus) * s
		var ring_col: Color = col_paper.lerp(col_amber, _focus)
		ring_col.a = _alpha * lerpf(0.55, 0.92, _focus)
		draw_arc(center, ring_r, 0.0, TAU, 32, ring_col, 2.2 * s, true)
