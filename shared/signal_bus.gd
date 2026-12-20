extends Node

signal power_distribution_changed(
	cooling_mw: float,
	defense_mw: float,
	facility_mw: float,
	total_mw: float,
	is_redline: bool
)
signal shift_clutch_changed(engaged: bool)
signal core_temp_changed(core_temp: float, alert_level: Sector84Types.AlertLevel)
signal az5_triggered()
signal station_focus_changed(station: Sector84Types.StationFocus)
signal komrad_message_emitted(channel: String, message: String, severity: int)
signal directive_printed(directive: Sector84Types.DirectiveData)
signal directive_stamped(
	directive_id: String,
	verdict: Sector84Types.StampVerdict,
	was_correct: bool
)
signal facility_flicker_changed(intensity: float)
signal qa_smoke_mode_changed(enabled: bool)
signal security_clearance_changed(level: int)
signal elevator_floor_changed(floor_index: int, floor_name: String)
signal hv_breaker_changed(isolated: bool)
signal fuse_state_changed(circuit_id: String, state: Sector84Types.FuseState)
signal komrad_server_door_lock_changed(unlocked: bool)
signal inventory_active_item_changed(item_id: String, is_heavy: bool)
signal inventory_satchel_toggled(is_open: bool)
signal world_item_broken(old_item_id: String, broken_item_id: String, world_pos: Vector3)
signal fresh_fuel_stock_changed(count: int, capacity: int)
signal channel_refueled(channel_id: String, completed_count: int)
signal vehicle_fuel_changed(vehicle_id: String, liters: float, capacity: float)
signal jerrycan_fuel_changed(liters: float, capacity: float)
signal gas_pump_dispense_changed(pump_id: int, active: bool, session_liters: float)
signal input_device_changed(is_gamepad: bool)
