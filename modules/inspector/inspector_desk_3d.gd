class_name InspectorDesk3D
extends Node3D

var last_directive_id: String = ""
var lamp_intensity: float = 1.0


func _ready() -> void:
	SignalBus.directive_printed.connect(_on_directive_printed)
	SignalBus.facility_flicker_changed.connect(_on_facility_flicker_changed)


func _exit_tree() -> void:
	if SignalBus.directive_printed.is_connected(_on_directive_printed):
		SignalBus.directive_printed.disconnect(_on_directive_printed)
	if SignalBus.facility_flicker_changed.is_connected(_on_facility_flicker_changed):
		SignalBus.facility_flicker_changed.disconnect(_on_facility_flicker_changed)


func _on_directive_printed(directive: Sector84Types.DirectiveData) -> void:
	if directive != null:
		last_directive_id = directive.id


func _on_facility_flicker_changed(intensity: float) -> void:
	lamp_intensity = intensity
