extends SceneTree

## Headless Automated QA Suite for InputRouter & Controller Support (Godot 4.7).
## Run: godot --path . --headless --script res://shared/qa_controller_input_test.gd

var _failures: int = 0
var _device_events: Array[bool] = []


class _MockDraggable3D extends Node3D:
	var dragging: bool = false
	var accum_delta: Vector2 = Vector2.ZERO
	var call_count: int = 0

	func is_dragging() -> bool:
		return dragging

	func apply_gamepad_drag_delta(delta_px: Vector2) -> void:
		accum_delta += delta_px
		call_count += 1


func _assert_true(cond: bool, label: String) -> void:
	if cond:
		print("[PASS] %s" % label)
	else:
		_failures += 1
		printerr("[FAIL] %s" % label)


func _on_device_changed(is_gamepad: bool) -> void:
	_device_events.append(is_gamepad)


func _initialize() -> void:
	call_deferred("_run_all_tests")


func _run_all_tests() -> void:
	var ir: Node = root.get_node_or_null("InputRouter")
	var sb: Node = root.get_node_or_null("SignalBus")
	var gs: Node = root.get_node_or_null("GameState")
	_assert_true(ir != null, "InputRouter autoload present")
	_assert_true(sb != null, "SignalBus autoload present")
	_assert_true(gs != null, "GameState autoload present")
	if ir == null or sb == null or gs == null:
		quit(1)
		return

	sb.input_device_changed.connect(_on_device_changed)

	# 1. Verify InputMap actions & dual bindings
	var expected_actions: Array[StringName] = [
		&"move_forward", &"move_back", &"move_left", &"move_right",
		&"jump", &"crouch", &"sprint", &"flashlight", &"drop_item",
		&"toggle_satchel", &"belt_prev", &"belt_next", &"interact", &"toggle_mouse",
		&"satchel_up", &"satchel_down", &"satchel_left", &"satchel_right",
		&"satchel_select", &"satchel_quick_move", &"satchel_drop", &"satchel_cancel",
		&"vehicle_exit", &"vehicle_handbrake", &"vehicle_boost", &"vehicle_horn",
		&"vehicle_lights", &"vehicle_wipers", &"vehicle_beacon", &"vehicle_park_brake",
		&"vehicle_ignition", &"vehicle_camera", &"vehicle_peek",
		&"vehicle_dash_click", &"vehicle_hydraulics_mod", &"vehicle_recenter_view",
	]
	var missing_actions: int = 0
	for act: StringName in expected_actions:
		if not InputMap.has_action(act) or InputMap.action_get_events(act).is_empty():
			missing_actions += 1
			printerr("Missing/empty InputMap action: %s" % String(act))
	_assert_true(missing_actions == 0, "All 36 semantic InputMap actions registered with bindings")

	# 2. Radial deadzone & response curve
	var dz_zero: Vector2 = ir.process_stick_radial(Vector2(0.10, -0.08), 0.16, 0.95, 1.75)
	_assert_true(dz_zero == Vector2.ZERO, "Stick inside inner deadzone returns Vector2.ZERO")

	var dz_mid: Vector2 = ir.process_stick_radial(Vector2(0.555, 0.0), 0.16, 0.95, 1.75)
	_assert_true(dz_mid.x > 0.25 and dz_mid.x < 0.45, "Exponential curve softens mid-stick deflection (%.3f)" % dz_mid.x)

	var dz_sat: Vector2 = ir.process_stick_radial(Vector2(1.0, 0.0), 0.16, 0.95, 1.75)
	_assert_true(is_equal_approx(dz_sat.length(), 1.0), "Outer saturation clamps cleanly to 1.0")

	# 3. Trigger hysteresis & Reactor clutch sync
	ir.qa_reset_state()
	gs.set_station_focus(Sector84Types.StationFocus.OVERVIEW)
	var h1: Dictionary = ir.qa_process_trigger_hysteresis(0.30, 0.0, false)
	_assert_true(int(h1["rt_edge"]) == 0 and not bool(h1["rt_held"]), "Trigger below 0.42 does not press")

	var h2: Dictionary = ir.qa_process_trigger_hysteresis(0.45, 0.0, false)
	_assert_true(int(h2["rt_edge"]) == 1 and bool(h2["rt_held"]), "Trigger >= 0.42 fires single press edge")

	var h3: Dictionary = ir.qa_process_trigger_hysteresis(0.92, 0.0, false)
	_assert_true(int(h3["rt_edge"]) == 0 and bool(h3["rt_held"]), "Trigger held at 0.92 does NOT re-fire press")

	var h4: Dictionary = ir.qa_process_trigger_hysteresis(0.32, 0.0, false)
	_assert_true(int(h4["rt_edge"]) == 0 and bool(h4["rt_held"]), "Trigger in hysteresis band (0.32) remains held")

	var h5: Dictionary = ir.qa_process_trigger_hysteresis(0.20, 0.0, false)
	_assert_true(int(h5["rt_edge"]) == -1 and not bool(h5["rt_held"]), "Trigger <= 0.25 fires single release edge")

	# Reactor clutch on LT
	gs.set_station_focus(Sector84Types.StationFocus.REACTOR)
	ir.qa_process_trigger_hysteresis(0.0, 0.65, false)
	_assert_true(gs.shift_clutch_engaged, "LT engages GameState.shift_clutch_engaged at Reactor Console")
	ir.set_vehicle_mode(true)
	_assert_true(ir.is_vehicle_mode(), "is_vehicle_mode() reports true while driving")
	_assert_true(not gs.shift_clutch_engaged, "Entering vehicle mode releases clutch and trigger holds")
	var h_veh: Dictionary = ir.qa_process_trigger_hysteresis(0.90, 0.90, false)
	_assert_true(not bool(h_veh["rt_held"]) and not bool(h_veh["lt_held"]), "Vehicle mode suppresses on-foot trigger edges")
	ir.set_vehicle_mode(false)
	_assert_true(not ir.is_vehicle_mode(), "is_vehicle_mode() reports false after exit")
	gs.set_station_focus(Sector84Types.StationFocus.OVERVIEW)

	# 4. Device switching without device == 0 assumptions + ignoring InputEventAction & micro jitter
	ir.qa_reset_state()
	_device_events.clear()
	var jb: InputEventJoypadButton = InputEventJoypadButton.new()
	jb.device = 0
	jb.button_index = JOY_BUTTON_A
	jb.pressed = true
	ir._input(jb)
	_assert_true(ir.is_gamepad_mode() and _device_events.size() == 1 and _device_events[0] == true, "Joypad button device 0 switches to gamepad mode")

	var act_ev: InputEventAction = InputEventAction.new()
	act_ev.action = &"primary_action"
	act_ev.pressed = true
	ir._input(act_ev)
	_assert_true(ir.is_gamepad_mode() and _device_events.size() == 1, "Synthetic InputEventAction does not flip device mode")

	var mm_tiny: InputEventMouseMotion = InputEventMouseMotion.new()
	mm_tiny.relative = Vector2(1.0, 0.5)
	ir._input(mm_tiny)
	_assert_true(ir.is_gamepad_mode(), "Mouse micro-jitter < 2.5px does not flip out of gamepad mode")

	var mm_real: InputEventMouseMotion = InputEventMouseMotion.new()
	mm_real.relative = Vector2(12.0, 0.0)
	ir._input(mm_real)
	_assert_true(not ir.is_gamepad_mode() and _device_events.size() == 2 and _device_events[1] == false, "Intentional mouse motion switches back to KBM mode")

	# 5. Mock 3D interactable drag interface
	var mock_node: _MockDraggable3D = _MockDraggable3D.new()
	mock_node.add_to_group(ir.GROUP_3D_INTERACTABLES)
	root.add_child(mock_node)
	mock_node.dragging = true
	mock_node.apply_gamepad_drag_delta(Vector2(0.0, 24.0))
	_assert_true(mock_node.is_dragging() and mock_node.call_count == 1 and is_equal_approx(mock_node.accum_delta.y, 24.0), "Mock 3D interactable receives gamepad drag delta")
	root.remove_child(mock_node)
	mock_node.queue_free()

	# 6. Crowbar inventory item registration & visual check
	var crowbar_item: InventoryItemData = InventoryItemRegistry.get_item("soviet_crowbar_lom")
	_assert_true(crowbar_item != null and crowbar_item.id == "soviet_crowbar_lom", "soviet_crowbar_lom registered in InventoryItemRegistry")
	if crowbar_item != null:
		var vis: Dictionary = InventoryItemVisuals.build_item_visual(crowbar_item, false)
		var vroot: Node3D = vis.get("root") as Node3D
		var gm: Array = vis.get("glb_meshes", []) as Array
		_assert_true(vroot != null and not gm.is_empty(), "soviet_crowbar_lom builds 3D CAD visual with meshes (%d)" % gm.size())
		InventoryItemVisuals.cleanup_visual_dict(vis)
		var belt: InventoryContainer = InventoryContainer.new()
		belt.initialize_slots(4, false)
		var rem: int = belt.add_item_with_state(crowbar_item, 1)
		_assert_true(rem == 0 and belt.find_first_slot_with_item("soviet_crowbar_lom") == 0, "soviet_crowbar_lom fits in belt container")
		var removed: int = belt.remove_at(0, 1)
		_assert_true(removed == 1 and belt.is_slot_empty(0), "soviet_crowbar_lom removes cleanly from belt container")
		belt.free()

	if sb.input_device_changed.is_connected(_on_device_changed):
		sb.input_device_changed.disconnect(_on_device_changed)

	if _failures > 0:
		printerr("QA Controller Input Test FAILED with %d error(s)." % _failures)
		quit(1)
	else:
		print("ALL CONTROLLER INPUT QA TESTS PASSED (0 failures).")
		quit(0)
