class_name OutdoorIdleEasterEgg
extends Node

## Outdoor 2-minute AFK video easter egg.
## Triggers `res://assets/video/real_midnight_snack.ogv` when the operator stands
## completely still outside on foot for 120 seconds without any keyboard, mouse,
## or gamepad input. Re-arms only after new input or movement so it does not loop
## endlessly on an unattended machine.

const IDLE_TRIGGER_SEC: float = 120.0
const VIDEO_PATH: String = "res://assets/video/real_midnight_snack.ogv"
const DEFAULT_VIDEO_ASPECT: float = 720.0 / 1280.0
const POS_EPSILON_SQ: float = 0.0001
const VEL_EPSILON: float = 0.05
const JOY_AXIS_DEADZONE: float = 0.15
const MAX_PLAYBACK_SEC: float = 10.0

var _player: TurbineHallPlayerController = null
var _exterior_check: Callable = Callable()
var _can_audio: bool = false

var _overlay_layer: CanvasLayer = null
var _backdrop: ColorRect = null
var _aspect_container: AspectRatioContainer = null
var _video_player: VideoStreamPlayer = null
var _video_stream: VideoStream = null

var _trigger_threshold_sec: float = IDLE_TRIGGER_SEC
var _idle_sec: float = 0.0
var _play_elapsed: float = 0.0
var _last_player_pos: Vector3 = Vector3.ZERO
var _has_last_pos: bool = false
var _is_playing: bool = false
var _needs_activity_to_rearm: bool = false
var _prev_controls_enabled: bool = true
var _qa_override_enabled: bool = false
var _aspect_updated: bool = false


func setup(player: TurbineHallPlayerController, exterior_check: Callable) -> void:
	_player = player
	_exterior_check = exterior_check
	if is_instance_valid(_player):
		_last_player_pos = _player.global_position
		_has_last_pos = true


func _ready() -> void:
	_can_audio = (
		not Engine.is_editor_hint()
		and DisplayServer.get_name() != "headless"
		and AudioServer.get_driver_name() != "Dummy"
	)
	if Engine.is_editor_hint():
		return

	_overlay_layer = CanvasLayer.new()
	_overlay_layer.name = "OutdoorIdleEasterEggLayer"
	_overlay_layer.layer = 95
	_overlay_layer.visible = false
	add_child(_overlay_layer)

	_backdrop = ColorRect.new()
	_backdrop.name = "MidnightSnackBackdrop"
	_backdrop.color = Color(0.0, 0.0, 0.0, 1.0)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_layer.add_child(_backdrop)

	_aspect_container = AspectRatioContainer.new()
	_aspect_container.name = "MidnightSnackAspect"
	_aspect_container.ratio = DEFAULT_VIDEO_ASPECT
	_aspect_container.stretch_mode = AspectRatioContainer.STRETCH_FIT
	_aspect_container.alignment_horizontal = AspectRatioContainer.ALIGNMENT_CENTER
	_aspect_container.alignment_vertical = AspectRatioContainer.ALIGNMENT_CENTER
	_aspect_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aspect_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_layer.add_child(_aspect_container)

	_video_player = VideoStreamPlayer.new()
	_video_player.name = "MidnightSnackVideoPlayer"
	_video_player.expand = true
	_video_player.loop = false
	_video_player.autoplay = false
	_video_player.bus = &"Master"
	_video_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_video_player.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_video_player.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_video_player.finished.connect(_on_video_finished)
	_aspect_container.add_child(_video_player)


func _exit_tree() -> void:
	if is_instance_valid(_video_player):
		if _video_player.finished.is_connected(_on_video_finished):
			_video_player.finished.disconnect(_on_video_finished)
		_video_player.stop()
		_video_player.stream = null
	_video_stream = null
	_video_player = null
	_aspect_container = null
	_backdrop = null
	if is_instance_valid(_overlay_layer):
		if _overlay_layer.get_parent() != null:
			_overlay_layer.get_parent().remove_child(_overlay_layer)
		_overlay_layer.queue_free()
	_overlay_layer = null
	_player = null
	_exterior_check = Callable()
	_is_playing = false
	_idle_sec = 0.0
	_play_elapsed = 0.0
	_has_last_pos = false
	_needs_activity_to_rearm = false


func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return

	if _is_playing:
		var is_esc: bool = event.is_action_pressed("toggle_mouse")
		if not is_esc and event is InputEventKey:
			var ek: InputEventKey = event as InputEventKey
			if ek.pressed and not ek.echo and ek.physical_keycode == KEY_ESCAPE:
				is_esc = true
		if is_esc:
			# Do not consume ESC so cursor release remains responsive.
			_stop_playback()
		return

	var has_activity: bool = false
	if event is InputEventKey:
		has_activity = true
	elif event is InputEventMouseButton:
		has_activity = true
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if mm.relative.length_squared() > 0.0001:
			has_activity = true
	elif event is InputEventJoypadButton:
		has_activity = true
	elif event is InputEventJoypadMotion:
		var jm: InputEventJoypadMotion = event as InputEventJoypadMotion
		if absf(jm.axis_value) > JOY_AXIS_DEADZONE:
			has_activity = true

	if has_activity:
		_idle_sec = 0.0
		_needs_activity_to_rearm = false


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	if _is_playing:
		_play_elapsed += delta
		if not _aspect_updated and is_instance_valid(_video_player) and is_instance_valid(_aspect_container):
			var vtex: Texture2D = _video_player.get_video_texture()
			if vtex != null:
				var tex_size: Vector2 = vtex.get_size()
				if tex_size.x > 0.0 and tex_size.y > 0.0:
					_aspect_container.ratio = tex_size.x / tex_size.y
					_aspect_updated = true
		if _play_elapsed > MAX_PLAYBACK_SEC or (
			is_instance_valid(_video_player)
			and not _video_player.is_playing()
			and _play_elapsed > 0.30
		):
			_stop_playback()
		return

	if GameState.qa_smoke_mode and not _qa_override_enabled:
		_idle_sec = 0.0
		return

	if not is_instance_valid(_player):
		_idle_sec = 0.0
		return

	var cur_pos: Vector3 = _player.global_position
	if not _has_last_pos:
		_last_player_pos = cur_pos
		_has_last_pos = true
	elif cur_pos.distance_squared_to(_last_player_pos) > POS_EPSILON_SQ:
		_last_player_pos = cur_pos
		_idle_sec = 0.0
		_needs_activity_to_rearm = false
		return

	var standing_still_outside: bool = (
		not _player.is_in_vehicle()
		and not _player.is_fly_mode()
		and _player.is_controls_enabled()
		and not _player.is_satchel_open()
		and _player.is_on_floor()
		and _player.velocity.length() < VEL_EPSILON
		and not Input.is_anything_pressed()
		and _exterior_check.is_valid()
		and bool(_exterior_check.call(cur_pos))
	)
	if not standing_still_outside:
		_idle_sec = 0.0
		return

	if _needs_activity_to_rearm:
		return

	_idle_sec += delta
	if _idle_sec >= _trigger_threshold_sec:
		_start_playback()


func _load_video_stream() -> VideoStream:
	var stream: VideoStream = null
	if ResourceLoader.exists(VIDEO_PATH):
		stream = load(VIDEO_PATH) as VideoStream
	if stream == null:
		var theora: VideoStreamTheora = VideoStreamTheora.new()
		theora.file = VIDEO_PATH
		stream = theora
	return stream


func _start_playback() -> void:
	if _is_playing or not is_instance_valid(_video_player) or not is_instance_valid(_overlay_layer):
		return

	_video_stream = _load_video_stream()
	if _video_stream == null:
		push_warning("[OutdoorIdleEasterEgg] Failed to load video stream: %s" % VIDEO_PATH)
		_idle_sec = 0.0
		_needs_activity_to_rearm = true
		return

	_prev_controls_enabled = _player.is_controls_enabled() if is_instance_valid(_player) else true
	if is_instance_valid(_player):
		_player.set_controls_enabled(false)

	_aspect_updated = false
	if is_instance_valid(_aspect_container):
		_aspect_container.ratio = DEFAULT_VIDEO_ASPECT
	if is_instance_valid(_backdrop):
		_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP

	_video_player.stream = _video_stream
	_video_player.volume_db = 0.0 if _can_audio else -80.0
	_overlay_layer.visible = true
	_video_player.play()

	_is_playing = true
	_play_elapsed = 0.0
	_idle_sec = 0.0


func _stop_playback() -> void:
	if not _is_playing:
		return

	_is_playing = false
	_play_elapsed = 0.0
	_idle_sec = 0.0
	_needs_activity_to_rearm = true
	_aspect_updated = false

	if is_instance_valid(_video_player):
		_video_player.stop()
		_video_player.stream = null
	_video_stream = null

	if is_instance_valid(_backdrop):
		_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if is_instance_valid(_overlay_layer):
		_overlay_layer.visible = false

	if is_instance_valid(_player) and _prev_controls_enabled:
		_player.set_controls_enabled(true)


func _on_video_finished() -> void:
	_stop_playback()


func qa_configure_test(enabled: bool, threshold_sec: float = IDLE_TRIGGER_SEC) -> void:
	_qa_override_enabled = enabled
	_trigger_threshold_sec = maxf(threshold_sec, 0.05)
	_idle_sec = 0.0
	_needs_activity_to_rearm = false
	if is_instance_valid(_player):
		_last_player_pos = _player.global_position
		_has_last_pos = true


func qa_stop_and_reset() -> void:
	if _is_playing:
		_stop_playback()
	_idle_sec = 0.0
	_needs_activity_to_rearm = false
	_qa_override_enabled = false
	_trigger_threshold_sec = IDLE_TRIGGER_SEC


func qa_get_state() -> Dictionary:
	var tex_size: Vector2i = Vector2i.ZERO
	var vp_playing: bool = false
	if is_instance_valid(_video_player):
		vp_playing = _video_player.is_playing()
		var vtex: Texture2D = _video_player.get_video_texture()
		if vtex != null:
			var sz: Vector2 = vtex.get_size()
			tex_size = Vector2i(int(round(sz.x)), int(round(sz.y)))
	return {
		"idle_sec": _idle_sec,
		"is_playing": _is_playing,
		"video_player_playing": vp_playing,
		"play_elapsed": _play_elapsed,
		"needs_rearm": _needs_activity_to_rearm,
		"video_tex_size": tex_size,
		"overlay_visible": is_instance_valid(_overlay_layer) and _overlay_layer.visible,
	}
