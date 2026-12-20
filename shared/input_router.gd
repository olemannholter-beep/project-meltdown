extends Node

## Centralized KBM + Gamepad InputRouter Autoload (Godot 4.7 Forward+).
## Manages active device detection (without device == 0 assumptions),
## radial deadzone + response curves, debounced trigger-to-action hysteresis,
## centralized 3D interactable gamepad drag pumping, and safe haptics.

const GROUP_3D_INTERACTABLES: StringName = &"sector84_3d_interactables"

const STICK_INNER_DEADZONE: float = 0.16
const STICK_OUTER_SATURATION: float = 0.95
const LOOK_CURVE_EXPONENT: float = 1.75
const LOOK_YAW_DEG_PER_SEC: float = 165.0
const LOOK_PITCH_DEG_PER_SEC: float = 125.0
const GAMEPAD_DRAG_PX_PER_SEC: float = 540.0
const TRIGGER_PRESS_THRESHOLD: float = 0.42
const TRIGGER_RELEASE_THRESHOLD: float = 0.25
const MOUSE_SWITCH_MIN_PX: float = 2.5

var _gamepad_mode: bool = false
var _active_joypad_id: int = 0
var _vehicle_mode: bool = false
var _satchel_mode: bool = false
var _rt_digital_held: bool = false
var _lt_digital_held: bool = false
var _rumble_active: bool = false
var _joy_signal_connected: bool = false


func _ready() -> void:
	_register_input_map_actions()
	var pads: Array[int] = Input.get_connected_joypads()
	if not pads.is_empty():
		_active_joypad_id = pads[0]
	if not Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.connect(_on_joy_connection_changed)
		_joy_signal_connected = true


func _exit_tree() -> void:
	if _joy_signal_connected and Input.joy_connection_changed.is_connected(_on_joy_connection_changed):
		Input.joy_connection_changed.disconnect(_on_joy_connection_changed)
	_joy_signal_connected = false
	stop_rumble()


func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if connected:
		_active_joypad_id = device
	else:
		var pads: Array[int] = Input.get_connected_joypads()
		if not pads.is_empty():
			_active_joypad_id = pads[0]
		elif _gamepad_mode:
			_set_gamepad_mode(false)


func _input(event: InputEvent) -> void:
	if event is InputEventAction:
		return
	if event is InputEventJoypadButton:
		var jb: InputEventJoypadButton = event as InputEventJoypadButton
		if jb.pressed:
			_active_joypad_id = jb.device
			_set_gamepad_mode(true)
		return
	if event is InputEventJoypadMotion:
		var jm: InputEventJoypadMotion = event as InputEventJoypadMotion
		if absf(jm.axis_value) >= 0.25:
			_active_joypad_id = jm.device
			_set_gamepad_mode(true)
		return
	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed:
			_set_gamepad_mode(false)
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			_set_gamepad_mode(false)
		return
	if event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if mm.relative.length() >= MOUSE_SWITCH_MIN_PX:
			_set_gamepad_mode(false)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return

	var rt_val: float = get_trigger_right()
	var lt_val: float = get_trigger_left()
	_step_trigger_hysteresis(rt_val, lt_val, true)

	if _gamepad_mode and not _satchel_mode:
		var rs: Vector2 = get_right_stick_curved()
		if rs.length_squared() > 0.0001:
			var tree: SceneTree = get_tree()
			if tree != null:
				for node: Node in tree.get_nodes_in_group(GROUP_3D_INTERACTABLES):
					if node.has_method("is_dragging") and bool(node.call("is_dragging")) and node.has_method("apply_gamepad_drag_delta"):
						node.call("apply_gamepad_drag_delta", rs * GAMEPAD_DRAG_PX_PER_SEC * delta)
						break


func _step_trigger_hysteresis(rt_val: float, lt_val: float, emit_events: bool) -> Dictionary:
	var rt_edge: int = 0
	var lt_edge: int = 0

	if _vehicle_mode or _satchel_mode:
		if _rt_digital_held:
			_rt_digital_held = false
			rt_edge = -1
			if emit_events:
				_emit_action_edge(&"primary_action", false)
		if _lt_digital_held:
			_lt_digital_held = false
			lt_edge = -1
			if GameState.active_station == Sector84Types.StationFocus.REACTOR:
				GameState.set_shift_clutch(false)
			if emit_events:
				_emit_action_edge(&"secondary_action", false)
		return {"rt_edge": rt_edge, "lt_edge": lt_edge, "rt_held": _rt_digital_held, "lt_held": _lt_digital_held}

	if not _rt_digital_held and rt_val >= TRIGGER_PRESS_THRESHOLD:
		_rt_digital_held = true
		rt_edge = 1
		if emit_events:
			_emit_action_edge(&"primary_action", true)
	elif _rt_digital_held and rt_val <= TRIGGER_RELEASE_THRESHOLD:
		_rt_digital_held = false
		rt_edge = -1
		if emit_events:
			_emit_action_edge(&"primary_action", false)

	if not _lt_digital_held and lt_val >= TRIGGER_PRESS_THRESHOLD:
		_lt_digital_held = true
		lt_edge = 1
		if GameState.active_station == Sector84Types.StationFocus.REACTOR:
			GameState.set_shift_clutch(true)
		if emit_events:
			_emit_action_edge(&"secondary_action", true)
	elif _lt_digital_held and lt_val <= TRIGGER_RELEASE_THRESHOLD:
		_lt_digital_held = false
		lt_edge = -1
		if GameState.active_station == Sector84Types.StationFocus.REACTOR:
			GameState.set_shift_clutch(false)
		if emit_events:
			_emit_action_edge(&"secondary_action", false)

	return {"rt_edge": rt_edge, "lt_edge": lt_edge, "rt_held": _rt_digital_held, "lt_held": _lt_digital_held}


func qa_process_trigger_hysteresis(rt_val: float, lt_val: float, emit_events: bool = true) -> Dictionary:
	return _step_trigger_hysteresis(rt_val, lt_val, emit_events)


func qa_reset_state() -> void:
	_vehicle_mode = false
	_satchel_mode = false
	_rt_digital_held = false
	_lt_digital_held = false
	_gamepad_mode = false


func _emit_action_edge(action_name: StringName, pressed: bool) -> void:
	var ev: InputEventAction = InputEventAction.new()
	ev.action = action_name
	ev.pressed = pressed
	ev.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(ev)


func _set_gamepad_mode(enabled: bool) -> void:
	if _gamepad_mode == enabled:
		return
	_gamepad_mode = enabled
	SignalBus.input_device_changed.emit(_gamepad_mode)


func is_gamepad_mode() -> bool:
	return _gamepad_mode


func get_active_joypad_id() -> int:
	return _active_joypad_id


func is_vehicle_mode() -> bool:
	return _vehicle_mode


func set_vehicle_mode(active: bool) -> void:
	if _vehicle_mode == active:
		return
	_vehicle_mode = active
	if _vehicle_mode:
		_step_trigger_hysteresis(0.0, 0.0, true)


func set_satchel_mode(active: bool) -> void:
	if _satchel_mode == active:
		return
	_satchel_mode = active
	if _satchel_mode:
		_step_trigger_hysteresis(0.0, 0.0, true)


func process_stick_radial(
	raw: Vector2,
	inner_dz: float = STICK_INNER_DEADZONE,
	outer_sat: float = STICK_OUTER_SATURATION,
	curve_exp: float = 1.0
) -> Vector2:
	var mag: float = raw.length()
	if mag <= inner_dz or mag <= 0.0001:
		return Vector2.ZERO
	var span: float = maxf(outer_sat - inner_dz, 0.001)
	var norm: float = clampf((mag - inner_dz) / span, 0.0, 1.0)
	var curved: float = pow(norm, curve_exp) if not is_equal_approx(curve_exp, 1.0) else norm
	return (raw / mag) * curved


func get_move_vector() -> Vector2:
	if not _gamepad_mode:
		var kb_vec: Vector2 = Input.get_vector(
			&"move_left", &"move_right", &"move_forward", &"move_back"
		)
		if kb_vec.length_squared() > 0.001:
			return kb_vec.normalized()

	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		return Vector2.ZERO
	var raw_ls: Vector2 = Vector2(
		Input.get_joy_axis(_active_joypad_id, JOY_AXIS_LEFT_X),
		Input.get_joy_axis(_active_joypad_id, JOY_AXIS_LEFT_Y)
	)
	return process_stick_radial(raw_ls, STICK_INNER_DEADZONE, STICK_OUTER_SATURATION, 1.0)


func get_left_stick_x() -> float:
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		return 0.0
	var raw_ls: Vector2 = Vector2(
		Input.get_joy_axis(_active_joypad_id, JOY_AXIS_LEFT_X),
		Input.get_joy_axis(_active_joypad_id, JOY_AXIS_LEFT_Y)
	)
	return process_stick_radial(raw_ls, STICK_INNER_DEADZONE, STICK_OUTER_SATURATION, 1.15).x


func get_right_stick_curved() -> Vector2:
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		return Vector2.ZERO
	var raw_rs: Vector2 = Vector2(
		Input.get_joy_axis(_active_joypad_id, JOY_AXIS_RIGHT_X),
		Input.get_joy_axis(_active_joypad_id, JOY_AXIS_RIGHT_Y)
	)
	return process_stick_radial(raw_rs, STICK_INNER_DEADZONE, STICK_OUTER_SATURATION, LOOK_CURVE_EXPONENT)


func get_look_delta_rad(delta: float, fov_scale: float = 1.0) -> Vector2:
	var rs: Vector2 = get_right_stick_curved()
	if rs.length_squared() <= 0.00001:
		return Vector2.ZERO
	var yaw_rad: float = rs.x * deg_to_rad(LOOK_YAW_DEG_PER_SEC) * fov_scale * delta
	var pitch_rad: float = rs.y * deg_to_rad(LOOK_PITCH_DEG_PER_SEC) * fov_scale * delta
	return Vector2(yaw_rad, pitch_rad)


func get_trigger_right() -> float:
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		return 0.0
	return clampf(Input.get_joy_axis(_active_joypad_id, JOY_AXIS_TRIGGER_RIGHT), 0.0, 1.0)


func get_trigger_left() -> float:
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		return 0.0
	return clampf(Input.get_joy_axis(_active_joypad_id, JOY_AXIS_TRIGGER_LEFT), 0.0, 1.0)


func get_aim_screen_pos(vp: Viewport, event: InputEvent = null) -> Vector2:
	if vp == null:
		return Vector2.ZERO
	if _gamepad_mode or Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		return vp.get_visible_rect().size * 0.5
	if event is InputEventMouse:
		var me: InputEventMouse = event as InputEventMouse
		return me.position
	return vp.get_mouse_position()


func rumble(weak: float, strong: float, duration_sec: float = 0.12) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode or DisplayServer.get_name() == "headless":
		return
	if not _gamepad_mode:
		return
	var pads: Array[int] = Input.get_connected_joypads()
	if not pads.has(_active_joypad_id):
		return
	var w: float = clampf(weak, 0.0, 1.0)
	var s: float = clampf(strong, 0.0, 1.0)
	var dur: float = clampf(duration_sec, 0.02, 2.5)
	Input.start_joy_vibration(_active_joypad_id, w, s, dur)
	_rumble_active = true


func stop_rumble() -> void:
	if not _rumble_active:
		return
	_rumble_active = false
	if DisplayServer.get_name() == "headless":
		return
	for pad_id: int in Input.get_connected_joypads():
		Input.stop_joy_vibration(pad_id)


func _register_input_map_actions() -> void:
	# Movement (WASD + Arrows + Left Stick)
	_ensure_action(&"move_forward", 0.2)
	_add_key_if_missing(&"move_forward", KEY_W)
	_add_key_if_missing(&"move_forward", KEY_UP)
	_add_joy_axis_if_missing(&"move_forward", JOY_AXIS_LEFT_Y, -1.0)

	_ensure_action(&"move_back", 0.2)
	_add_key_if_missing(&"move_back", KEY_S)
	_add_key_if_missing(&"move_back", KEY_DOWN)
	_add_joy_axis_if_missing(&"move_back", JOY_AXIS_LEFT_Y, 1.0)

	_ensure_action(&"move_left", 0.2)
	_add_key_if_missing(&"move_left", KEY_A)
	_add_key_if_missing(&"move_left", KEY_LEFT)
	_add_joy_axis_if_missing(&"move_left", JOY_AXIS_LEFT_X, -1.0)

	_ensure_action(&"move_right", 0.2)
	_add_key_if_missing(&"move_right", KEY_D)
	_add_key_if_missing(&"move_right", KEY_RIGHT)
	_add_joy_axis_if_missing(&"move_right", JOY_AXIS_LEFT_X, 1.0)

	# On-foot & Inventory
	_ensure_action(&"jump", 0.2)
	_add_key_if_missing(&"jump", KEY_SPACE)
	_add_joy_button_if_missing(&"jump", JOY_BUTTON_A)

	_ensure_action(&"crouch", 0.2)
	_add_key_if_missing(&"crouch", KEY_C)
	_add_joy_button_if_missing(&"crouch", JOY_BUTTON_B)

	_ensure_action(&"sprint", 0.2)
	_add_key_if_missing(&"sprint", KEY_SHIFT)
	_add_joy_button_if_missing(&"sprint", JOY_BUTTON_LEFT_STICK)

	_ensure_action(&"flashlight", 0.2)
	_add_key_if_missing(&"flashlight", KEY_F)
	_add_joy_button_if_missing(&"flashlight", JOY_BUTTON_DPAD_UP)

	_ensure_action(&"drop_item", 0.2)
	_add_key_if_missing(&"drop_item", KEY_Q)
	_add_key_if_missing(&"drop_item", KEY_G)
	_add_joy_button_if_missing(&"drop_item", JOY_BUTTON_Y)

	_ensure_action(&"toggle_satchel", 0.2)
	_add_key_if_missing(&"toggle_satchel", KEY_I)
	_add_joy_button_if_missing(&"toggle_satchel", JOY_BUTTON_BACK)

	_ensure_action(&"belt_prev", 0.2)
	_add_joy_button_if_missing(&"belt_prev", JOY_BUTTON_LEFT_SHOULDER)

	_ensure_action(&"belt_next", 0.2)
	_add_joy_button_if_missing(&"belt_next", JOY_BUTTON_RIGHT_SHOULDER)

	# Append gamepad bindings to existing project.godot actions
	_ensure_action(&"interact", 0.2)
	_add_joy_button_if_missing(&"interact", JOY_BUTTON_X)

	_ensure_action(&"toggle_mouse", 0.2)
	_add_joy_button_if_missing(&"toggle_mouse", JOY_BUTTON_START)

	# 3D Soviet Satchel UI Navigation
	_ensure_action(&"satchel_up", 0.2)
	_add_joy_button_if_missing(&"satchel_up", JOY_BUTTON_DPAD_UP)

	_ensure_action(&"satchel_down", 0.2)
	_add_joy_button_if_missing(&"satchel_down", JOY_BUTTON_DPAD_DOWN)

	_ensure_action(&"satchel_left", 0.2)
	_add_joy_button_if_missing(&"satchel_left", JOY_BUTTON_DPAD_LEFT)

	_ensure_action(&"satchel_right", 0.2)
	_add_joy_button_if_missing(&"satchel_right", JOY_BUTTON_DPAD_RIGHT)

	_ensure_action(&"satchel_select", 0.2)
	_add_joy_button_if_missing(&"satchel_select", JOY_BUTTON_A)

	_ensure_action(&"satchel_quick_move", 0.2)
	_add_joy_button_if_missing(&"satchel_quick_move", JOY_BUTTON_X)

	_ensure_action(&"satchel_drop", 0.2)
	_add_joy_button_if_missing(&"satchel_drop", JOY_BUTTON_Y)

	_ensure_action(&"satchel_cancel", 0.2)
	_add_joy_button_if_missing(&"satchel_cancel", JOY_BUTTON_B)

	# Vehicles (Lada 2106 & Balkancar Forklift)
	_ensure_action(&"vehicle_exit", 0.2)
	_add_key_if_missing(&"vehicle_exit", KEY_E)
	_add_joy_button_if_missing(&"vehicle_exit", JOY_BUTTON_Y)

	_ensure_action(&"vehicle_handbrake", 0.2)
	_add_key_if_missing(&"vehicle_handbrake", KEY_SPACE)
	_add_joy_button_if_missing(&"vehicle_handbrake", JOY_BUTTON_B)

	_ensure_action(&"vehicle_boost", 0.2)
	_add_key_if_missing(&"vehicle_boost", KEY_SHIFT)
	_add_joy_button_if_missing(&"vehicle_boost", JOY_BUTTON_A)

	_ensure_action(&"vehicle_horn", 0.2)
	_add_key_if_missing(&"vehicle_horn", KEY_H)
	_add_joy_button_if_missing(&"vehicle_horn", JOY_BUTTON_LEFT_STICK)

	_ensure_action(&"vehicle_lights", 0.2)
	_add_key_if_missing(&"vehicle_lights", KEY_L)
	_add_joy_button_if_missing(&"vehicle_lights", JOY_BUTTON_DPAD_UP)

	_ensure_action(&"vehicle_wipers", 0.2)
	_add_key_if_missing(&"vehicle_wipers", KEY_K)
	_add_joy_button_if_missing(&"vehicle_wipers", JOY_BUTTON_DPAD_RIGHT)

	_ensure_action(&"vehicle_beacon", 0.2)
	_add_key_if_missing(&"vehicle_beacon", KEY_B)
	_add_joy_button_if_missing(&"vehicle_beacon", JOY_BUTTON_DPAD_RIGHT)

	_ensure_action(&"vehicle_park_brake", 0.2)
	_add_key_if_missing(&"vehicle_park_brake", KEY_P)
	_add_joy_button_if_missing(&"vehicle_park_brake", JOY_BUTTON_DPAD_DOWN)

	_ensure_action(&"vehicle_ignition", 0.2)
	_add_key_if_missing(&"vehicle_ignition", KEY_I)
	_add_joy_button_if_missing(&"vehicle_ignition", JOY_BUTTON_DPAD_LEFT)

	_ensure_action(&"vehicle_camera", 0.2)
	_add_key_if_missing(&"vehicle_camera", KEY_V)
	_add_joy_button_if_missing(&"vehicle_camera", JOY_BUTTON_DPAD_LEFT)

	_ensure_action(&"vehicle_peek", 0.2)
	_add_joy_button_if_missing(&"vehicle_peek", JOY_BUTTON_A)

	_ensure_action(&"vehicle_dash_click", 0.2)
	_add_joy_button_if_missing(&"vehicle_dash_click", JOY_BUTTON_LEFT_SHOULDER)

	_ensure_action(&"vehicle_hydraulics_mod", 0.2)
	_add_joy_button_if_missing(&"vehicle_hydraulics_mod", JOY_BUTTON_LEFT_SHOULDER)

	_ensure_action(&"vehicle_recenter_view", 0.2)
	_add_joy_button_if_missing(&"vehicle_recenter_view", JOY_BUTTON_RIGHT_STICK)


func _ensure_action(action_name: StringName, deadzone: float = 0.2) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, deadzone)


func _add_key_if_missing(action_name: StringName, keycode: Key) -> void:
	for existing: InputEvent in InputMap.action_get_events(action_name):
		if existing is InputEventKey:
			var ek: InputEventKey = existing as InputEventKey
			if ek.physical_keycode == keycode or ek.keycode == keycode:
				return
	var ev: InputEventKey = InputEventKey.new()
	ev.physical_keycode = keycode
	InputMap.action_add_event(action_name, ev)


func _add_joy_button_if_missing(action_name: StringName, button: JoyButton) -> void:
	for existing: InputEvent in InputMap.action_get_events(action_name):
		if existing is InputEventJoypadButton:
			var jb: InputEventJoypadButton = existing as InputEventJoypadButton
			if jb.button_index == button:
				return
	var ev: InputEventJoypadButton = InputEventJoypadButton.new()
	ev.button_index = button
	ev.device = -1
	InputMap.action_add_event(action_name, ev)


func _add_joy_axis_if_missing(action_name: StringName, axis: JoyAxis, axis_val: float) -> void:
	for existing: InputEvent in InputMap.action_get_events(action_name):
		if existing is InputEventJoypadMotion:
			var jm: InputEventJoypadMotion = existing as InputEventJoypadMotion
			if jm.axis == axis and signf(jm.axis_value) == signf(axis_val):
				return
	var ev: InputEventJoypadMotion = InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = axis_val
	ev.device = -1
	InputMap.action_add_event(action_name, ev)
