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
##   - R resets operator to the South bulkhead doorway overlooking the K-500 main turbine
##   - Stride-synced spatial heavy echoed concrete footsteps + landing thud (footstep_concrete_v01..04.wav)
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
const STRIDE_DISTANCE_M: float = 1.75

const BASE_FOV: float = 72.0
const SPRINT_FOV: float = 78.0
const ZOOM_FOV: float = 40.0
const ZOOM_DOF_RAY_MAX_DIST: float = 32.0
const ZOOM_DOF_FALLBACK_DIST: float = 2.5
const ZOOM_DOF_TARGET_MARGIN: float = 0.35
const ZOOM_DOF_MIN_DIST: float = 0.55
const ZOOM_DOF_MAX_DIST: float = 22.0
const ZOOM_DOF_FADE_IN_SEC: float = 0.24
const ZOOM_DOF_FADE_OUT_SEC: float = 0.20

const SPAWN_POS: Vector3 = Vector3(0.0, 0.02, -33.00)
const SPAWN_LOOK_TARGET: Vector3 = Vector3(0.0, 1.75, -55.0)
const BOOKMARK_HALLWAY_POS: Vector3 = Vector3(0.0, 0.02, 47.60)
const BOOKMARK_HALLWAY_LOOK: Vector3 = Vector3(0.0, 1.75, 24.0)
const BOOKMARK_TURBINE_POS: Vector3 = Vector3(0.05, 0.02, 26.28)
const BOOKMARK_TURBINE_LOOK: Vector3 = Vector3(1.10, 2.55, 4.0)
const BOOKMARK_REACTOR_POS: Vector3 = Vector3(0.0, 0.02, -37.20)
const BOOKMARK_REACTOR_LOOK: Vector3 = Vector3(-0.6, 2.20, -55.0)

const PATH_FOOTSTEPS: Array[String] = [
	"res://assets/audio/turbine_hall/footstep_concrete_v01.wav",
	"res://assets/audio/turbine_hall/footstep_concrete_v02.wav",
	"res://assets/audio/turbine_hall/footstep_concrete_v03.wav",
	"res://assets/audio/turbine_hall/footstep_concrete_v04.wav",
]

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
var _footstep_streams: Array[AudioStream] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _controls_enabled: bool = true
var _rmb_looking: bool = false
var _crouch_toggled: bool = false
var _is_crouching: bool = false
var _fly_mode: bool = false
var _zooming: bool = false
var _flashlight_on: bool = false

var _pitch_rad: float = 0.0
var _bob_phase: float = 0.0
var _stride_accum: float = 0.0
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _was_on_floor: bool = true
var _last_fall_speed: float = 0.0
var _landing_dip: float = 0.0
var _current_eye_height: float = STAND_EYE_HEIGHT
var _current_capsule_height: float = STAND_CAPSULE_HEIGHT
var _current_roll_rad: float = 0.0
var _current_fov: float = BASE_FOV


func _ready() -> void:
	_rng.randomize()
	collision_layer = 1
	collision_mask = 1
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 0.25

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

	var listener: AudioListener3D = AudioListener3D.new()
	listener.name = "OperatorAudioListener"
	listener.current = true
	_camera.add_child(listener)

	_flashlight_pivot = Node3D.new()
	_flashlight_pivot.name = "FlashlightPivot"
	_flashlight_pivot.position = Vector3(0.16, -0.14, -0.10)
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
	_footstep_streams.clear()
	_flashlight = null
	_flashlight_pivot = null
	_camera = null
	_head_pivot = null
	_collider = null
	_capsule = null


func get_camera() -> Camera3D:
	return _camera


func get_camera_attributes() -> CameraAttributesPractical:
	return _camera_attributes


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
	_flashlight_on = not _flashlight_on
	if _flashlight != null:
		_flashlight.visible = _flashlight_on


func set_fly_mode(enabled: bool) -> void:
	if _fly_mode == enabled:
		return
	_fly_mode = enabled
	velocity = Vector3.ZERO
	if _fly_mode:
		_crouch_toggled = false
		_is_crouching = false
		collision_mask = 0
	else:
		collision_mask = 1
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
		_was_on_floor = false


func set_crouch_toggled(enabled: bool) -> void:
	_crouch_toggled = enabled


func reset_to_doorway() -> void:
	_warp_to_bookmark(SPAWN_POS, SPAWN_LOOK_TARGET)


func _warp_to_bookmark(target_pos: Vector3, look_target: Vector3) -> void:
	set_fly_mode(false)
	_crouch_toggled = false
	_is_crouching = false
	_current_capsule_height = STAND_CAPSULE_HEIGHT
	_current_eye_height = STAND_EYE_HEIGHT
	_landing_dip = 0.0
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
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	query.exclude = [get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	var collider_obj: CollisionObject3D = hit.get("collider") as CollisionObject3D
	if collider_obj == null:
		return false
	return (collider_obj.collision_layer & (1 << 1)) != 0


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
	if not _controls_enabled or GameState.qa_smoke_mode:
		return
	# Sync mouse/drag state immediately on ESC (toggle_mouse) before GameState consumes the event!
	if event.is_action_pressed("toggle_mouse"):
		_rmb_looking = false
		_set_zooming(false)
		_cancel_all_3d_drags()


func _unhandled_input(event: InputEvent) -> void:
	if not _controls_enabled or GameState.qa_smoke_mode:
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
				KEY_F:
					toggle_flashlight()
					get_viewport().set_input_as_handled()
					return
				KEY_C:
					if not _fly_mode:
						set_crouch_toggled(not _crouch_toggled)
						get_viewport().set_input_as_handled()
					return
				KEY_V:
					set_fly_mode(not _fly_mode)
					get_viewport().set_input_as_handled()
					return
				KEY_SPACE:
					if not _fly_mode:
						_jump_buffer_timer = JUMP_BUFFER_TIME
						get_viewport().set_input_as_handled()
					return
				KEY_R:
					reset_to_doorway()
					get_viewport().set_input_as_handled()
					return
				KEY_1:
					_warp_to_bookmark(BOOKMARK_HALLWAY_POS, BOOKMARK_HALLWAY_LOOK)
					get_viewport().set_input_as_handled()
					return
				KEY_2:
					_warp_to_bookmark(BOOKMARK_TURBINE_POS, BOOKMARK_TURBINE_LOOK)
					get_viewport().set_input_as_handled()
					return
				KEY_3:
					_warp_to_bookmark(BOOKMARK_REACTOR_POS, BOOKMARK_REACTOR_LOOK)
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
	if not _controls_enabled or GameState.qa_smoke_mode:
		return

	var move_vec: Vector2 = Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		move_vec.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		move_vec.y += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		move_vec.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		move_vec.x += 1.0
	if move_vec.length_squared() > 0.001:
		move_vec = move_vec.normalized()

	var is_sprinting: bool = Input.is_physical_key_pressed(KEY_SHIFT)
	var zoom_held: bool = _zooming or Input.is_physical_key_pressed(KEY_Z)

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
	var on_floor_now: bool = is_on_floor()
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

	var post_floor: bool = is_on_floor()
	if post_floor and not _was_on_floor:
		_landing_dip = clampf(_last_fall_speed * 0.018, 0.0, 0.14)
		if _last_fall_speed > 2.2:
			_play_concrete_footstep()
		_last_fall_speed = 0.0
	_was_on_floor = post_floor

	# Subtle walk figure-8 head-bob + stride-triggered heavy echoed concrete footsteps
	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
	if post_floor and horiz_speed > 0.35:
		var step_dist: float = horiz_speed * delta
		_bob_phase += step_dist * 3.4
		_stride_accum += step_dist
		if _stride_accum >= STRIDE_DISTANCE_M:
			_stride_accum -= STRIDE_DISTANCE_M
			_play_concrete_footstep()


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

	if _head_pivot != null:
		var target_pos: Vector3 = Vector3(bob_x, _current_eye_height + bob_y - _landing_dip, 0.0)
		_head_pivot.position = _head_pivot.position.lerp(target_pos, clampf(delta * 16.0, 0.0, 1.0))

	if _camera != null:
		var target_roll: float = -move_vec.x * deg_to_rad(STRAFE_ROLL_DEG) * (0.35 if zoom_held else 1.0)
		_current_roll_rad = lerpf(_current_roll_rad, target_roll, clampf(delta * 10.0, 0.0, 1.0))
		_camera.rotation.z = _current_roll_rad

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

	if _flashlight_pivot != null:
		_flashlight_pivot.rotation.x = lerpf(_flashlight_pivot.rotation.x, 0.0, clampf(delta * 10.0, 0.0, 1.0))
		_flashlight_pivot.rotation.y = lerpf(_flashlight_pivot.rotation.y, 0.0, clampf(delta * 10.0, 0.0, 1.0))


func _setup_footstep_audio() -> void:
	_footstep_streams.clear()
	for p: String in PATH_FOOTSTEPS:
		var s: AudioStream = load(p) as AudioStream
		if s != null:
			_footstep_streams.append(s)

	_footstep_poly = AudioStreamPolyphonic.new()
	_footstep_poly.polyphony = 6

	TurbineHallAudioRig3D.ensure_hall_reverb_bus()
	_footstep_player = AudioStreamPlayer3D.new()
	_footstep_player.name = "ConcreteFootstepsPlayer"
	_footstep_player.position = Vector3(0.0, 0.12, 0.0)
	_footstep_player.stream = _footstep_poly
	_footstep_player.bus = (
		TurbineHallAudioRig3D.BUS_TURBINE_HALL
		if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL) != -1
		else &"Master"
	)
	_footstep_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_footstep_player.unit_size = 2.0
	_footstep_player.max_distance = 14.0
	_footstep_player.volume_db = -3.0
	add_child(_footstep_player)
	if TurbineHallAudioRig3D.is_audio_playback_supported():
		_footstep_player.play()


func _play_concrete_footstep() -> void:
	if _footstep_streams.is_empty() or _footstep_player == null or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var bus_idx: int = AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL)
	if bus_idx != -1:
		_footstep_player.bus = TurbineHallAudioRig3D.BUS_TURBINE_HALL
	if not _footstep_player.playing:
		_footstep_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _footstep_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		var clip: AudioStream = _footstep_streams[_rng.randi_range(0, _footstep_streams.size() - 1)]
		pb.play_stream(clip, 0.0, _rng.randf_range(-4.5, -2.0), _rng.randf_range(0.92, 1.08))
