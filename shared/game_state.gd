extends Node

const LADA_FUEL_CAPACITY_L: float = 39.0
const FORKLIFT_FUEL_CAPACITY_L: float = 40.0
const JERRYCAN_FUEL_CAPACITY_L: float = 20.0

var core_temp: float = Sector84Types.NOMINAL_TEMP_C
var cooling_mw: float = 40.0
var defense_mw: float = 30.0
var facility_mw: float = 30.0
var shift_clutch_engaged: bool = false
var redline_unlocked: bool = false
var active_station: Sector84Types.StationFocus = Sector84Types.StationFocus.OVERVIEW
var qa_smoke_mode: bool = false
var shift_elapsed_sec: float = 0.0
var directives_processed: int = 0
var cia_sabotage_slips: int = 0
var az5_active: bool = false
var security_clearance_level: int = 1
var has_komrad_clearance_card: bool = false
var komrad_server_door_unlocked: bool = false
var hv_main_breaker_isolated: bool = false
var fresh_fuel_stock: int = 1
var fresh_fuel_capacity: int = 4
var refueled_channels: Array[String] = []
var active_refuel_channel_id: String = "24-41"
var lada_fuel_liters: float = 22.0
var forklift_fuel_liters: float = 26.0
var fuse_states: Dictionary = {
	"ptn1": Sector84Types.FuseState.INTACT,
	"ptn2": Sector84Types.FuseState.INTACT,
	"k500": Sector84Types.FuseState.INTACT,
	"tgsn": Sector84Types.FuseState.INTACT,
	"rzm_crane": Sector84Types.FuseState.INTACT,
}


func _ready() -> void:
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	var sys_args: PackedStringArray = OS.get_cmdline_args()
	if user_args.has("--qa-smoke") or sys_args.has("--qa-smoke"):
		qa_smoke_mode = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	SignalBus.qa_smoke_mode_changed.emit(qa_smoke_mode)
	_emit_power_state()
	_emit_temp_state()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fullscreen"):
		_toggle_fullscreen_mode()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("toggle_mouse"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("shift_clutch"):
		set_shift_clutch(true)
	elif event.is_action_released("shift_clutch"):
		set_shift_clutch(false)


func _toggle_fullscreen_mode() -> void:
	var current_mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	if current_mode == DisplayServer.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

	if qa_smoke_mode:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func get_total_mw() -> float:
	return cooling_mw + defense_mw + facility_mw


func is_redline() -> bool:
	return get_total_mw() > Sector84Types.SAFE_MW_LIMIT + 0.001


func get_alert_level() -> Sector84Types.AlertLevel:
	if core_temp >= Sector84Types.MELTDOWN_TEMP_C:
		return Sector84Types.AlertLevel.MELTDOWN
	if core_temp >= Sector84Types.REDLINE_TEMP_C or is_redline():
		return Sector84Types.AlertLevel.REDLINE
	if core_temp >= (Sector84Types.NOMINAL_TEMP_C + 120.0):
		return Sector84Types.AlertLevel.ELEVATED
	return Sector84Types.AlertLevel.NOMINAL


func get_rail_mw(rail: Sector84Types.PowerRail) -> float:
	match rail:
		Sector84Types.PowerRail.COOLING:
			return cooling_mw
		Sector84Types.PowerRail.DEFENSE:
			return defense_mw
		Sector84Types.PowerRail.FACILITY:
			return facility_mw
	return 0.0


func _set_rail_raw(rail: Sector84Types.PowerRail, value: float) -> void:
	var clamped: float = clampf(value, Sector84Types.MIN_RAIL_MW, Sector84Types.MAX_RAIL_MW)
	match rail:
		Sector84Types.PowerRail.COOLING:
			cooling_mw = clamped
		Sector84Types.PowerRail.DEFENSE:
			defense_mw = clamped
		Sector84Types.PowerRail.FACILITY:
			facility_mw = clamped


func _other_rails(rail: Sector84Types.PowerRail) -> Array[Sector84Types.PowerRail]:
	var out: Array[Sector84Types.PowerRail] = []
	for candidate: Sector84Types.PowerRail in [
		Sector84Types.PowerRail.COOLING,
		Sector84Types.PowerRail.DEFENSE,
		Sector84Types.PowerRail.FACILITY,
	]:
		if candidate != rail:
			out.append(candidate)
	return out


func set_shift_clutch(engaged: bool) -> void:
	if shift_clutch_engaged == engaged:
		return
	shift_clutch_engaged = engaged
	SignalBus.shift_clutch_changed.emit(shift_clutch_engaged)


func set_rail_mw(rail: Sector84Types.PowerRail, target_mw: float, allow_redline: bool = false) -> void:
	var clamped_target: float = clampf(target_mw, Sector84Types.MIN_RAIL_MW, Sector84Types.MAX_RAIL_MW)
	var others: Array[Sector84Types.PowerRail] = _other_rails(rail)
	var r0: Sector84Types.PowerRail = others[0]
	var r1: Sector84Types.PowerRail = others[1]
	var other_sum: float = get_rail_mw(r0) + get_rail_mw(r1)

	if not allow_redline:
		var remaining: float = maxf(0.0, Sector84Types.SAFE_MW_LIMIT - clamped_target)
		if other_sum > 0.001:
			var ratio0: float = get_rail_mw(r0) / other_sum
			var new0: float = clampf(remaining * ratio0, Sector84Types.MIN_RAIL_MW, Sector84Types.MAX_RAIL_MW)
			var new1: float = clampf(remaining - new0, Sector84Types.MIN_RAIL_MW, Sector84Types.MAX_RAIL_MW)
			_set_rail_raw(r0, new0)
			_set_rail_raw(r1, new1)
		else:
			var half: float = remaining * 0.5
			_set_rail_raw(r0, half)
			_set_rail_raw(r1, remaining - half)
		_set_rail_raw(rail, clamped_target)
	else:
		_set_rail_raw(rail, clamped_target)
		var total: float = get_total_mw()
		if total > Sector84Types.MAX_REDLINE_MW:
			var excess: float = total - Sector84Types.MAX_REDLINE_MW
			if other_sum > 0.001:
				var w0: float = get_rail_mw(r0) / other_sum
				_set_rail_raw(r0, get_rail_mw(r0) - excess * w0)
				_set_rail_raw(r1, get_rail_mw(r1) - excess * (1.0 - w0))

	_emit_power_state()


func shift_power(
	from_rail: Sector84Types.PowerRail,
	to_rail: Sector84Types.PowerRail,
	delta_mw: float
) -> void:
	if not shift_clutch_engaged or from_rail == to_rail or delta_mw <= 0.0:
		return

	var source_mw: float = get_rail_mw(from_rail)
	var dest_mw: float = get_rail_mw(to_rail)
	var max_take: float = minf(delta_mw, source_mw)
	var max_give: float = Sector84Types.MAX_RAIL_MW - dest_mw
	var transfer: float = minf(max_take, max_give)
	if transfer <= 0.0:
		return

	_set_rail_raw(from_rail, source_mw - transfer)
	_set_rail_raw(to_rail, dest_mw + transfer)
	_emit_power_state()


func set_core_temp(new_temp: float) -> void:
	core_temp = clampf(new_temp, Sector84Types.AMBIENT_TEMP_C, Sector84Types.MELTDOWN_TEMP_C)
	_emit_temp_state()


func trigger_az5() -> void:
	if az5_active:
		return
	az5_active = true
	SignalBus.az5_triggered.emit()


func set_station_focus(station: Sector84Types.StationFocus) -> void:
	if active_station == station:
		return
	active_station = station
	SignalBus.station_focus_changed.emit(active_station)


func set_security_clearance_level(new_level: int) -> void:
	var clamped: int = clampi(new_level, 1, 3)
	if security_clearance_level == clamped:
		return
	security_clearance_level = clamped
	SignalBus.security_clearance_changed.emit(security_clearance_level)


func set_hv_main_breaker_isolated(isolated: bool) -> void:
	if hv_main_breaker_isolated == isolated:
		return
	hv_main_breaker_isolated = isolated
	SignalBus.hv_breaker_changed.emit(hv_main_breaker_isolated)


func get_fuse_state(circuit_id: String) -> Sector84Types.FuseState:
	if fuse_states.has(circuit_id):
		return fuse_states[circuit_id] as Sector84Types.FuseState
	return Sector84Types.FuseState.INTACT


func set_fuse_state(circuit_id: String, new_state: Sector84Types.FuseState) -> void:
	if not fuse_states.has(circuit_id):
		return
	var cur: Sector84Types.FuseState = fuse_states[circuit_id] as Sector84Types.FuseState
	if cur == new_state:
		return
	fuse_states[circuit_id] = new_state
	SignalBus.fuse_state_changed.emit(circuit_id, new_state)


func is_circuit_powered(circuit_id: String) -> bool:
	return not hv_main_breaker_isolated and get_fuse_state(circuit_id) == Sector84Types.FuseState.INTACT


func get_powered_circuit_count() -> int:
	if hv_main_breaker_isolated:
		return 0
	var count: int = 0
	for cid: String in Sector84Types.FUSE_CIRCUITS:
		if get_fuse_state(cid) == Sector84Types.FuseState.INTACT:
			count += 1
	return count


func is_big_fuse_circuit(circuit_id: String) -> bool:
	return circuit_id == "k500"


func reset_all_fuses() -> void:
	for cid: String in Sector84Types.FUSE_CIRCUITS:
		set_fuse_state(cid, Sector84Types.FuseState.INTACT)


func set_has_komrad_clearance_card(has_card: bool) -> void:
	has_komrad_clearance_card = has_card


func set_komrad_server_door_unlocked(unlocked: bool) -> void:
	if komrad_server_door_unlocked == unlocked:
		return
	komrad_server_door_unlocked = unlocked
	SignalBus.komrad_server_door_lock_changed.emit(komrad_server_door_unlocked)


func _emit_power_state() -> void:
	var total: float = get_total_mw()
	var redline: bool = is_redline()
	SignalBus.power_distribution_changed.emit(
		cooling_mw,
		defense_mw,
		facility_mw,
		total,
		redline
	)
	var intensity: float = clampf(facility_mw / 30.0, 0.0, 1.5)
	SignalBus.facility_flicker_changed.emit(intensity)


func _emit_temp_state() -> void:
	SignalBus.core_temp_changed.emit(core_temp, get_alert_level())


func set_fresh_fuel_stock(count: int, capacity: int) -> void:
	var clamped_cap: int = maxi(capacity, 1)
	var clamped_cnt: int = clampi(count, 0, clamped_cap)
	if fresh_fuel_stock == clamped_cnt and fresh_fuel_capacity == clamped_cap:
		return
	fresh_fuel_stock = clamped_cnt
	fresh_fuel_capacity = clamped_cap
	SignalBus.fresh_fuel_stock_changed.emit(fresh_fuel_stock, fresh_fuel_capacity)


func record_channel_refueled(channel_id: String) -> void:
	if channel_id.is_empty():
		return
	if not refueled_channels.has(channel_id):
		refueled_channels.append(channel_id)
	SignalBus.channel_refueled.emit(channel_id, refueled_channels.size())


func get_refueled_channel_count() -> int:
	return refueled_channels.size()


func reset_refuel_telemetry() -> void:
	fresh_fuel_stock = 1
	fresh_fuel_capacity = 4
	refueled_channels.clear()
	active_refuel_channel_id = "24-41"
	SignalBus.fresh_fuel_stock_changed.emit(fresh_fuel_stock, fresh_fuel_capacity)


func set_vehicle_fuel(vehicle_id: String, liters: float, capacity: float = 40.0) -> void:
	var cap: float = maxf(capacity, 1.0)
	var clamped: float = clampf(liters, 0.0, cap)
	if vehicle_id == "lada_2106":
		var clamped_l: float = clampf(clamped, 0.0, LADA_FUEL_CAPACITY_L)
		if is_equal_approx(lada_fuel_liters, clamped_l):
			return
		lada_fuel_liters = clamped_l
		SignalBus.vehicle_fuel_changed.emit(vehicle_id, lada_fuel_liters, LADA_FUEL_CAPACITY_L)
	elif vehicle_id == "forklift_dv1792":
		var clamped_f: float = clampf(clamped, 0.0, FORKLIFT_FUEL_CAPACITY_L)
		if is_equal_approx(forklift_fuel_liters, clamped_f):
			return
		forklift_fuel_liters = clamped_f
		SignalBus.vehicle_fuel_changed.emit(vehicle_id, forklift_fuel_liters, FORKLIFT_FUEL_CAPACITY_L)
	else:
		SignalBus.vehicle_fuel_changed.emit(vehicle_id, clamped, cap)


func get_vehicle_fuel(vehicle_id: String) -> float:
	if vehicle_id == "lada_2106":
		return lada_fuel_liters
	if vehicle_id == "forklift_dv1792":
		return forklift_fuel_liters
	return 0.0
