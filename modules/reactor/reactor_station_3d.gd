class_name ReactorStation3D
extends Node3D

var last_cooling_mw: float = 40.0
var last_defense_mw: float = 30.0
var last_facility_mw: float = 30.0
var clutch_engaged: bool = false


func _ready() -> void:
	SignalBus.power_distribution_changed.connect(_on_power_distribution_changed)
	SignalBus.shift_clutch_changed.connect(_on_shift_clutch_changed)


func _exit_tree() -> void:
	if SignalBus.power_distribution_changed.is_connected(_on_power_distribution_changed):
		SignalBus.power_distribution_changed.disconnect(_on_power_distribution_changed)
	if SignalBus.shift_clutch_changed.is_connected(_on_shift_clutch_changed):
		SignalBus.shift_clutch_changed.disconnect(_on_shift_clutch_changed)


func _on_power_distribution_changed(
	cooling_mw: float,
	defense_mw: float,
	facility_mw: float,
	_total_mw: float,
	_is_redline: bool
) -> void:
	last_cooling_mw = cooling_mw
	last_defense_mw = defense_mw
	last_facility_mw = facility_mw


func _on_shift_clutch_changed(engaged: bool) -> void:
	clutch_engaged = engaged
