class_name RBMKRefuelingLoop3D
extends Node3D

## Master Orchestrator for the Sector 84 RBMK-1000 Schema E ("Elena") Refueling Loop.
## Instantiates and wires together:
##   - RBMKRefuelState (7-stage FSM + invariants)
##   - ElenaFloorPrep3D (T-bar wrench + bayonet unlock + wheeled shield-plug dolly)
##   - RZMGantryKinematics3D (RZM-488 bridge/trolley/snout + optical bore camera + analytical proxy)
##   - RZMBoothConsole3D (4 pointer-dragged spaker levers + Nearest-filtered optical bore CRT)
##   - RBMKSpentFuelRig3D (18-rod TVS fuel assembly + extraction radiation pulse + pool immersion VFX)
##   - RBMKRefuelAudioRig3D (spatialized 48 kHz mono foley + Poisson Geiger clicks)
##   - QARefuelSequenceRunner (auto-mounted when --qa-refuel-sequence is passed on CLI)

const HERO_CHANNEL_ID: String = RBMKRefuelState.CHANNEL_ID_HERO
const RAD_SOURCE_EXPOSED_CORE: String = "rbmk_refuel_exposed_24_41"
const RAD_SOURCE_EXTRACTION_PULSE: String = "rbmk_refuel_extraction_pulse"

var _reactor_hall: ReactorHall3D = null
var _state: RBMKRefuelState = null
var _floor_prep: ElenaFloorPrep3D = null
var _gantry: RZMGantryKinematics3D = null
var _booth_console: RZMBoothConsole3D = null
var _spent_fuel_rig: RBMKSpentFuelRig3D = null
var _audio_rig: RBMKRefuelAudioRig3D = null
var _qa_runner: QARefuelSequenceRunner = null

var _core_grapple_latched: bool = false
var _fresh_station: Node3D = null
var _fresh_consumed_for_cycle: bool = false


func _exit_tree() -> void:
	_disconnect_fresh_station_signals()
	_disconnect_gantry_signals()
	_disconnect_state_signals()
	_disconnect_console_signals()
	_clear_hall_radiation_sources()
	_qa_runner = null
	_audio_rig = null
	_spent_fuel_rig = null
	_booth_console = null
	_gantry = null
	_floor_prep = null
	_state = null
	_fresh_station = null
	_fresh_consumed_for_cycle = false
	_reactor_hall = null


func _disconnect_console_signals() -> void:
	if is_instance_valid(_booth_console):
		if _booth_console.button_pressed_clanked.is_connected(_on_booth_button_clanked):
			_booth_console.button_pressed_clanked.disconnect(_on_booth_button_clanked)
		if _booth_console.button_released_clanked.is_connected(_on_booth_button_released):
			_booth_console.button_released_clanked.disconnect(_on_booth_button_released)
		if _booth_console.lever_detent_clanked.is_connected(_on_booth_lever_detent_clanked):
			_booth_console.lever_detent_clanked.disconnect(_on_booth_lever_detent_clanked)


func _disconnect_state_signals() -> void:
	if _state == null:
		return
	if _state.stage_changed.is_connected(_on_stage_changed):
		_state.stage_changed.disconnect(_on_stage_changed)
	if _state.plug_removed_changed.is_connected(_on_plug_removed_changed):
		_state.plug_removed_changed.disconnect(_on_plug_removed_changed)
	if _state.crane_pose_changed.is_connected(_on_crane_pose_changed):
		_state.crane_pose_changed.disconnect(_on_crane_pose_changed)
	if _state.radiation_pulse_changed.is_connected(_on_radiation_pulse_changed):
		_state.radiation_pulse_changed.disconnect(_on_radiation_pulse_changed)
	if _state.rod_submerged_completed.is_connected(_on_rod_submerged_completed):
		_state.rod_submerged_completed.disconnect(_on_rod_submerged_completed)
	if _state.active_channel_changed.is_connected(_on_active_channel_changed):
		_state.active_channel_changed.disconnect(_on_active_channel_changed)
	if _state.cycle_reset.is_connected(_on_cycle_reset):
		_state.cycle_reset.disconnect(_on_cycle_reset)
	if _state.state_reset.is_connected(_on_state_reset):
		_state.state_reset.disconnect(_on_state_reset)


func _clear_hall_radiation_sources() -> void:
	if is_instance_valid(_reactor_hall):
		_reactor_hall.clear_dynamic_radiation_source(RAD_SOURCE_EXPOSED_CORE)
		_reactor_hall.clear_dynamic_radiation_source(RAD_SOURCE_EXTRACTION_PULSE)


func _disconnect_fresh_station_signals() -> void:
	if is_instance_valid(_fresh_station) and _fresh_station.has_signal("stock_changed"):
		var cb: Callable = Callable(self, "_on_fresh_station_stock_changed")
		if _fresh_station.is_connected("stock_changed", cb):
			_fresh_station.disconnect("stock_changed", cb)


func _disconnect_gantry_signals() -> void:
	if is_instance_valid(_gantry) and _gantry.op_cycle_event.is_connected(_on_gantry_op_cycle_event):
		_gantry.op_cycle_event.disconnect(_on_gantry_op_cycle_event)


func _on_gantry_op_cycle_event(event_id: String, _world_pos: Vector3) -> void:
	if event_id == "fresh_cask_seated" and not _fresh_consumed_for_cycle:
		_fresh_consumed_for_cycle = true
		if is_instance_valid(_fresh_station) and _fresh_station.has_method("consume_fresh_rod"):
			_fresh_station.call("consume_fresh_rod")


func _on_fresh_station_stock_changed(available_count: int, capacity: int) -> void:
	if _state != null:
		_state.set_fresh_well_stock(available_count, capacity)
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_fresh_fuel_stock"):
		gs.call("set_fresh_fuel_stock", available_count, capacity)


func setup(p_reactor_hall: ReactorHall3D) -> void:
	_disconnect_fresh_station_signals()
	_disconnect_gantry_signals()
	_disconnect_state_signals()
	_disconnect_console_signals()
	_clear_hall_radiation_sources()
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	if is_instance_valid(_booth_console) and _booth_console.get_parent() != self:
		var b_parent: Node = _booth_console.get_parent()
		if b_parent != null:
			b_parent.remove_child(_booth_console)
		_booth_console.queue_free()

	_reactor_hall = p_reactor_hall
	_core_grapple_latched = false
	_fresh_consumed_for_cycle = false

	_state = RBMKRefuelState.new()
	_state.reset_state()
	_state.stage_changed.connect(_on_stage_changed)
	_state.plug_removed_changed.connect(_on_plug_removed_changed)
	_state.crane_pose_changed.connect(_on_crane_pose_changed)
	_state.radiation_pulse_changed.connect(_on_radiation_pulse_changed)
	_state.rod_submerged_completed.connect(_on_rod_submerged_completed)
	_state.active_channel_changed.connect(_on_active_channel_changed)
	_state.cycle_reset.connect(_on_cycle_reset)
	_state.state_reset.connect(_on_state_reset)

	var channel_24_41: ElenaChannelSocket3D = _reactor_hall.get_hero_channel(HERO_CHANNEL_ID) if _reactor_hall != null else null
	var dolly_node: Node3D = _reactor_hall.get_dolly_node() if _reactor_hall != null else null
	var wrench_node: Node3D = _reactor_hall.get_wrench_node() if _reactor_hall != null else null
	var elena_root: Node3D = _reactor_hall.get_elena_root() if _reactor_hall != null else null
	var booth_root: Node3D = _reactor_hall.get_booth_root() if _reactor_hall != null else null
	var rzm_root: Node3D = _reactor_hall.get_rzm_root() if _reactor_hall != null else null
	var pool_root: Node3D = _reactor_hall.get_pool_root() if _reactor_hall != null else null
	var fresh_well_root: Node3D = _reactor_hall.get_fresh_well_root() if _reactor_hall != null else null
	_fresh_station = fresh_well_root
	if _fresh_station != null and _fresh_station.has_method("set_external_active_rod_managed"):
		_fresh_station.call("set_external_active_rod_managed", true)
	if _fresh_station != null and _fresh_station.has_method("get_available_rod_count") and _fresh_station.has_method("get_capacity"):
		_state.set_fresh_well_stock(int(_fresh_station.call("get_available_rod_count")), int(_fresh_station.call("get_capacity")))
	elif _fresh_station != null and _fresh_station.has_method("has_available_rod"):
		_state.set_fresh_well_has_stock(bool(_fresh_station.call("has_available_rod")))
	if _fresh_station != null and _fresh_station.has_signal("stock_changed"):
		var cb_stock: Callable = Callable(self, "_on_fresh_station_stock_changed")
		if not _fresh_station.is_connected("stock_changed", cb_stock):
			_fresh_station.connect("stock_changed", cb_stock)
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		if gs.has_method("reset_refuel_telemetry"):
			gs.call("reset_refuel_telemetry")
		if gs.has_method("set_fresh_fuel_stock"):
			gs.call("set_fresh_fuel_stock", _state.fresh_well_stock_count, _state.fresh_well_capacity)
	var wrench_rack_xf: Transform3D = _reactor_hall.get_wrench_rack_world_transform() if _reactor_hall != null else Transform3D.IDENTITY
	var dolly_bay_xf: Transform3D = _reactor_hall.get_dolly_bay_world_transform() if _reactor_hall != null else Transform3D.IDENTITY
	var rack_body: StaticBody3D = _reactor_hall.get_wrench_rack_body() if _reactor_hall != null else null

	_floor_prep = ElenaFloorPrep3D.new()
	_floor_prep.name = "ElenaFloorPrep3D"
	add_child(_floor_prep)
	_floor_prep.setup(_state, channel_24_41, dolly_node, wrench_node, elena_root, wrench_rack_xf, dolly_bay_xf, rack_body)

	_gantry = RZMGantryKinematics3D.new()
	_gantry.name = "RZMGantryKinematics3D"
	add_child(_gantry)
	_gantry.setup(_state, rzm_root, _reactor_hall)
	if not _gantry.op_cycle_event.is_connected(_on_gantry_op_cycle_event):
		_gantry.op_cycle_event.connect(_on_gantry_op_cycle_event)

	_booth_console = RZMBoothConsole3D.new()
	_booth_console.name = "RZMBoothConsole3D"
	var console_parent: Node3D = booth_root if booth_root != null else self
	console_parent.add_child(_booth_console)
	_booth_console.setup(_state, _gantry, booth_root, {})
	if not _booth_console.button_pressed_clanked.is_connected(_on_booth_button_clanked):
		_booth_console.button_pressed_clanked.connect(_on_booth_button_clanked)
	if not _booth_console.button_released_clanked.is_connected(_on_booth_button_released):
		_booth_console.button_released_clanked.connect(_on_booth_button_released)
	if not _booth_console.lever_detent_clanked.is_connected(_on_booth_lever_detent_clanked):
		_booth_console.lever_detent_clanked.connect(_on_booth_lever_detent_clanked)

	_spent_fuel_rig = RBMKSpentFuelRig3D.new()
	_spent_fuel_rig.name = "RBMKSpentFuelRig3D"
	add_child(_spent_fuel_rig)
	_spent_fuel_rig.setup(_state, _gantry, pool_root, {}, fresh_well_root)

	_audio_rig = RBMKRefuelAudioRig3D.new()
	_audio_rig.name = "RBMKRefuelAudioRig3D"
	add_child(_audio_rig)
	_audio_rig.setup(_state, _gantry, pool_root, _floor_prep, _spent_fuel_rig)

	_sync_channel_cherenkov_state()
	_sync_dynamic_radiation_sources()

	if not Engine.is_editor_hint() and _has_qa_refuel_flag():
		_qa_runner = QARefuelSequenceRunner.new()
		_qa_runner.name = "QARefuelSequenceRunner"
		add_child(_qa_runner)
		_qa_runner.setup(self, _reactor_hall)


func _has_qa_refuel_flag() -> bool:
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	var sys_args: PackedStringArray = OS.get_cmdline_args()
	return user_args.has("--qa-refuel-sequence") or sys_args.has("--qa-refuel-sequence")


func _on_stage_changed(_new_stage: RBMKRefuelState.Stage) -> void:
	_evaluate_fsm_latches()
	_sync_channel_cherenkov_state()
	_sync_dynamic_radiation_sources()


func _on_plug_removed_changed(_removed: bool) -> void:
	_sync_channel_cherenkov_state()
	_sync_dynamic_radiation_sources()


func _on_crane_pose_changed(_wx: float, _wz: float, _seal: float, _hoist: float) -> void:
	_evaluate_fsm_latches()
	_sync_channel_cherenkov_state()
	_sync_dynamic_radiation_sources()


func _on_booth_button_clanked(btn_id: String) -> void:
	if not is_instance_valid(_audio_rig) or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	_audio_rig.play_booth_button_press(btn_id)


func _on_booth_button_released(btn_id: String) -> void:
	if not is_instance_valid(_audio_rig) or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	_audio_rig.play_booth_button_release(btn_id)


func _on_booth_lever_detent_clanked(lever_id: String) -> void:
	if not is_instance_valid(_audio_rig) or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	_audio_rig.play_booth_lever_detent(lever_id)


func _on_radiation_pulse_changed(_level: float, _pos: Vector3) -> void:
	_sync_channel_cherenkov_state()
	_sync_dynamic_radiation_sources()


func _on_rod_submerged_completed(channel_id: String) -> void:
	_core_grapple_latched = false
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("record_channel_refueled"):
		gs.call("record_channel_refueled", channel_id)
	_sync_channel_cherenkov_state()
	_sync_dynamic_radiation_sources()


func _on_active_channel_changed(channel_id: String) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.set("active_refuel_channel_id", channel_id)
	_sync_channel_cherenkov_state()
	_sync_dynamic_radiation_sources()


func _on_cycle_reset(_channel_id: String) -> void:
	_core_grapple_latched = false
	_fresh_consumed_for_cycle = false
	_sync_channel_cherenkov_state()
	_sync_dynamic_radiation_sources()


func _on_state_reset() -> void:
	_core_grapple_latched = false
	_fresh_consumed_for_cycle = false
	if is_instance_valid(_fresh_station) and _fresh_station.has_method("qa_reset_starter_stock"):
		_fresh_station.call("qa_reset_starter_stock")
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		if gs.has_method("reset_refuel_telemetry"):
			gs.call("reset_refuel_telemetry")
		if _state != null and gs.has_method("set_fresh_fuel_stock"):
			gs.call("set_fresh_fuel_stock", _state.fresh_well_stock_count, _state.fresh_well_capacity)
	_sync_channel_cherenkov_state()
	_sync_dynamic_radiation_sources()


func _evaluate_fsm_latches() -> void:
	if _state == null:
		return
	if _state.stage == RBMKRefuelState.Stage.CORE_READY_EXTRACT:
		if _state.hoist_norm >= 0.70:
			_core_grapple_latched = true
		if _core_grapple_latched and _state.hoist_norm <= 0.05 and not _state.rod_in_cask:
			_state.set_rod_in_cask(true)
	elif _state.rod_in_cask:
		_core_grapple_latched = false
	if not _state.fresh_rod_in_cask and not _state.fresh_rod_inserted and _state.stage == RBMKRefuelState.Stage.PLUG_LOCKED:
		_fresh_consumed_for_cycle = false


func _sync_channel_cherenkov_state() -> void:
	if not is_instance_valid(_reactor_hall) or _state == null:
		return
	for ch_id: String in RBMKRefuelState.HERO_CHANNEL_ORDER:
		var ch_sock: ElenaChannelSocket3D = _reactor_hall.get_hero_channel(ch_id)
		if ch_sock != null and ch_sock.has_method("set_cherenkov_extinguished"):
			var is_refueled: bool = str(_state.channel_status_map.get(ch_id, "DEPLETED")) == "REFUELED"
			var extinguished: bool = is_refueled or (ch_id == _state.active_channel_id and (_state.fresh_rod_inserted or _state.rod_submerged))
			ch_sock.set_cherenkov_extinguished(extinguished)


func _sync_dynamic_radiation_sources() -> void:
	if not is_instance_valid(_reactor_hall) or _state == null:
		return
	var bore_exposed: bool = (_state.plug_carried or _state.plug_removed) and not _state.fresh_rod_inserted and _state.snout_seal < 0.95 and not _state.rod_submerged
	if bore_exposed:
		_reactor_hall.register_dynamic_radiation_source(
			RAD_SOURCE_EXPOSED_CORE,
			_state.get_active_channel_world(),
			0.92
		)
	else:
		_reactor_hall.clear_dynamic_radiation_source(RAD_SOURCE_EXPOSED_CORE)

	if _state.radiation_pulse_level > 0.02:
		_reactor_hall.register_dynamic_radiation_source(
			RAD_SOURCE_EXTRACTION_PULSE,
			_state.radiation_pulse_pos,
			_state.radiation_pulse_level
		)
	else:
		_reactor_hall.clear_dynamic_radiation_source(RAD_SOURCE_EXTRACTION_PULSE)


func get_state() -> RBMKRefuelState:
	return _state


func get_floor_prep() -> ElenaFloorPrep3D:
	return _floor_prep


func get_gantry() -> RZMGantryKinematics3D:
	return _gantry


func get_booth_console() -> RZMBoothConsole3D:
	return _booth_console


func get_spent_fuel_rig() -> RBMKSpentFuelRig3D:
	return _spent_fuel_rig


func get_audio_rig() -> RBMKRefuelAudioRig3D:
	return _audio_rig


func get_reactor_hall() -> ReactorHall3D:
	return _reactor_hall
