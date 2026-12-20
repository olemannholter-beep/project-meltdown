class_name TerminalStation3D
extends Node3D

var last_channel: String = ""
var last_message: String = ""
var last_severity: int = 0


func _ready() -> void:
	SignalBus.komrad_message_emitted.connect(_on_komrad_message_emitted)


func _exit_tree() -> void:
	if SignalBus.komrad_message_emitted.is_connected(_on_komrad_message_emitted):
		SignalBus.komrad_message_emitted.disconnect(_on_komrad_message_emitted)


func _on_komrad_message_emitted(channel: String, message: String, severity: int) -> void:
	last_channel = channel
	last_message = message
	last_severity = severity
