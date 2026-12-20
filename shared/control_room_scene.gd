class_name ControlRoomScene
extends Node3D

@onready var desk_tungsten_light: SpotLight3D = $DeskTungstenLight
@onready var klaxon_alarm_light: OmniLight3D = $KlaxonAlarmLight
@onready var operator_camera: Camera3D = $OperatorCamera

var _klaxon_active: bool = false
var _klaxon_phase: float = 0.0
var _qa_frame_count: int = 0
var _qa_capture_done: bool = false


func _ready() -> void:
	SignalBus.facility_flicker_changed.connect(_on_facility_flicker_changed)
	SignalBus.power_distribution_changed.connect(_on_power_distribution_changed)
	SignalBus.core_temp_changed.connect(_on_core_temp_changed)
	_apply_facility_lighting(clampf(GameState.facility_mw / 30.0, 0.0, 1.5))
	_update_klaxon_state()


func _exit_tree() -> void:
	if SignalBus.facility_flicker_changed.is_connected(_on_facility_flicker_changed):
		SignalBus.facility_flicker_changed.disconnect(_on_facility_flicker_changed)
	if SignalBus.power_distribution_changed.is_connected(_on_power_distribution_changed):
		SignalBus.power_distribution_changed.disconnect(_on_power_distribution_changed)
	if SignalBus.core_temp_changed.is_connected(_on_core_temp_changed):
		SignalBus.core_temp_changed.disconnect(_on_core_temp_changed)


func _process(delta: float) -> void:
	if _klaxon_active and klaxon_alarm_light != null:
		_klaxon_phase += delta * 6.0
		klaxon_alarm_light.light_energy = 1.5 + 1.5 * sin(_klaxon_phase)

	if GameState.qa_smoke_mode and not _qa_capture_done:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		_qa_frame_count += 1
		if _qa_frame_count >= 10:
			_qa_capture_done = true
			_capture_qa_smoke_and_quit()


func _capture_qa_smoke_and_quit() -> void:
	var shots_dir: String = ProjectSettings.globalize_path("res://.qa_shots")
	DirAccess.make_dir_recursive_absolute(shots_dir)
	var out_path: String = "res://.qa_shots/qa_smoke_control_room.png"
	var abs_out: String = ProjectSettings.globalize_path(out_path)

	var vp_tex: ViewportTexture = get_viewport().get_texture()
	if vp_tex != null:
		var img: Image = vp_tex.get_image()
		if img != null and not img.is_empty():
			var save_err: Error = img.save_png(abs_out)
			print(
				"[QA-SMOKE] captured=", out_path,
				" err=", save_err,
				" size=", img.get_width(), "x", img.get_height(),
				" fps=", Engine.get_frames_per_second(),
				" mouse_visible=", Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE
			)
		else:
			push_error("[QA-SMOKE] Viewport image was empty.")
	else:
		push_error("[QA-SMOKE] ViewportTexture unavailable.")

	get_tree().quit(0)


func _on_facility_flicker_changed(intensity: float) -> void:
	_apply_facility_lighting(intensity)


func _on_power_distribution_changed(
	_cooling_mw: float,
	_defense_mw: float,
	_facility_mw: float,
	_total_mw: float,
	_is_redline: bool
) -> void:
	_update_klaxon_state()


func _on_core_temp_changed(_core_temp: float, _alert_level: Sector84Types.AlertLevel) -> void:
	_update_klaxon_state()


func _apply_facility_lighting(intensity: float) -> void:
	if desk_tungsten_light == null:
		return
	desk_tungsten_light.light_energy = 2.4 * maxf(0.0, intensity)


func _update_klaxon_state() -> void:
	if klaxon_alarm_light == null:
		return
	var alert: Sector84Types.AlertLevel = GameState.get_alert_level()
	_klaxon_active = (
		alert == Sector84Types.AlertLevel.REDLINE
		or alert == Sector84Types.AlertLevel.MELTDOWN
	)
	if not _klaxon_active:
		klaxon_alarm_light.light_energy = 0.0
