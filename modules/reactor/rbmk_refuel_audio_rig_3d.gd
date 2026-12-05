class_name RBMKRefuelAudioRig3D
extends Node3D

## Spatialized 3D Industrial Foley & Radiation Telemetry Rig for RBMK-1000 Refueling.
## Uses 48 kHz 16-bit mono WAVs anchored to physical 3D moving crane, snout, booth
## contactor, equalization pump, revolving drum clanks, pool quench, and camera-tracked
## Poisson Geiger-Muller emitters.

const PATH_BRIDGE_RUMBLE: String = "res://assets/audio/reactor/rzm_bridge_rumble_loop.wav"
const PATH_CONTACTOR_V01: String = "res://assets/audio/reactor/rzm_contactor_clack_v01.wav"
const PATH_CONTACTOR_V02: String = "res://assets/audio/reactor/rzm_contactor_clack_v02.wav"
const PATH_SNOUT_HISS: String = "res://assets/audio/reactor/rzm_snout_pneumatic_hiss.wav"
const PATH_WINCH_GROAN: String = "res://assets/audio/reactor/rzm_winch_groan_loop.wav"
const PATH_GEIGER_V01: String = "res://assets/audio/reactor/geiger_click_v01.wav"
const PATH_GEIGER_V02: String = "res://assets/audio/reactor/geiger_click_v02.wav"
const PATH_GEIGER_V03: String = "res://assets/audio/reactor/geiger_click_v03.wav"
const PATH_POOL_IMMERSION: String = "res://assets/audio/reactor/pool_thermal_immersion_hiss.wav"
const PATH_POOL_BOIL_SIMMER: String = "res://assets/audio/turbine_hall/steam_relief_hiss_loop.wav"

const CRANE_MOTION_SPEED_THRESHOLD: float = 0.04

var _state: RBMKRefuelState = null
var _gantry: Node3D = null
var _pool_root: Node3D = null
var _floor_prep: Node3D = null
var _spent_fuel_rig: RBMKSpentFuelRig3D = null

var _bridge_marker: Marker3D = null
var _bridge_player: AudioStreamPlayer3D = null
var _winch_marker: Marker3D = null
var _winch_player: AudioStreamPlayer3D = null
var _eq_marker: Marker3D = null
var _eq_player: AudioStreamPlayer3D = null
var _contactor_marker: Marker3D = null
var _contactor_player: AudioStreamPlayer3D = null
var _contactor_poly: AudioStreamPolyphonic = null
var _snout_marker: Marker3D = null
var _snout_player: AudioStreamPlayer3D = null
var _pool_marker: Marker3D = null
var _pool_player: AudioStreamPlayer3D = null
var _pool_simmer_marker: Marker3D = null
var _pool_simmer_player: AudioStreamPlayer3D = null
var _geiger_marker: Marker3D = null
var _geiger_player: AudioStreamPlayer3D = null
var _geiger_poly: AudioStreamPolyphonic = null

var _stream_bridge_rumble: AudioStream = null
var _stream_winch_groan: AudioStream = null
var _stream_snout_hiss: AudioStream = null
var _stream_pool_immersion: AudioStream = null
var _stream_pool_boil_simmer: AudioStream = null
var _contactor_variants: Array[AudioStream] = []
var _geiger_variants: Array[AudioStream] = []

var _prev_crane_pos: Vector2 = Vector2.ZERO
var _prev_hoist_norm: float = 0.0
var _prev_snout_seal: float = 0.0
var _prev_seal_pressure_bar: float = 0.0
var _crane_moving: bool = false
var _snout_hiss_armed_clamp: bool = true
var _snout_hiss_armed_unclamp: bool = false
var _vent_hiss_armed: bool = false
var _pressure_equalizing_active: bool = false
var _drum_double_clack_timer: float = -1.0
var _crane_speed_smoothed: float = 0.0
var _hoist_speed_smoothed: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()


func _exit_tree() -> void:
	_disconnect_signals()
	_stop_and_clear_audio()
	_state = null
	_gantry = null
	_pool_root = null
	_floor_prep = null
	_spent_fuel_rig = null


func _disconnect_signals() -> void:
	if _state != null:
		if _state.stage_changed.is_connected(_on_stage_changed):
			_state.stage_changed.disconnect(_on_stage_changed)
		if _state.crane_pose_changed.is_connected(_on_crane_pose_changed):
			_state.crane_pose_changed.disconnect(_on_crane_pose_changed)
		if _state.seal_pressure_changed.is_connected(_on_seal_pressure_changed):
			_state.seal_pressure_changed.disconnect(_on_seal_pressure_changed)
		if _state.interlock_fault.is_connected(_on_interlock_fault):
			_state.interlock_fault.disconnect(_on_interlock_fault)
		if _state.rod_submerged_completed.is_connected(_on_rod_submerged_completed):
			_state.rod_submerged_completed.disconnect(_on_rod_submerged_completed)
	if is_instance_valid(_gantry):
		if _gantry.has_signal("pressure_equalizing_changed") and _gantry.is_connected("pressure_equalizing_changed", _on_pressure_equalizing_changed):
			_gantry.disconnect("pressure_equalizing_changed", _on_pressure_equalizing_changed)
		if _gantry.has_signal("drum_index_clanked") and _gantry.is_connected("drum_index_clanked", _on_drum_index_clanked):
			_gantry.disconnect("drum_index_clanked", _on_drum_index_clanked)
	if is_instance_valid(_floor_prep):
		if _floor_prep.has_signal("bayonet_detent_clicked") and _floor_prep.is_connected("bayonet_detent_clicked", _on_bayonet_detent_clicked):
			_floor_prep.disconnect("bayonet_detent_clicked", _on_bayonet_detent_clicked)
		if _floor_prep.has_signal("wrench_slotted") and _floor_prep.is_connected("wrench_slotted", _on_floor_tool_clack):
			_floor_prep.disconnect("wrench_slotted", _on_floor_tool_clack)
		if _floor_prep.has_signal("plug_unlocked") and _floor_prep.is_connected("plug_unlocked", _on_floor_tool_clack):
			_floor_prep.disconnect("plug_unlocked", _on_floor_tool_clack)


func _stop_and_clear_audio() -> void:
	var players: Array[AudioStreamPlayer3D] = [
		_bridge_player,
		_winch_player,
		_eq_player,
		_contactor_player,
		_snout_player,
		_pool_player,
		_pool_simmer_player,
		_geiger_player,
	]
	for p: AudioStreamPlayer3D in players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	_bridge_player = null
	_winch_player = null
	_eq_player = null
	_contactor_player = null
	_snout_player = null
	_pool_player = null
	_pool_simmer_player = null
	_geiger_player = null

	_bridge_marker = null
	_winch_marker = null
	_eq_marker = null
	_contactor_marker = null
	_snout_marker = null
	_pool_marker = null
	_pool_simmer_marker = null
	_geiger_marker = null

	_contactor_poly = null
	_geiger_poly = null
	_stream_bridge_rumble = null
	_stream_winch_groan = null
	_stream_snout_hiss = null
	_stream_pool_immersion = null
	_stream_pool_boil_simmer = null
	_contactor_variants.clear()
	_geiger_variants.clear()
	_pressure_equalizing_active = false
	_drum_double_clack_timer = -1.0


func setup(
	p_state: RBMKRefuelState,
	p_gantry: Node3D,
	p_pool_root: Node3D,
	p_floor_prep: Node3D = null,
	p_spent_fuel_rig: RBMKSpentFuelRig3D = null
) -> void:
	_disconnect_signals()
	_stop_and_clear_audio()
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	_state = p_state
	_gantry = p_gantry
	_pool_root = p_pool_root
	_floor_prep = p_floor_prep
	_spent_fuel_rig = p_spent_fuel_rig

	if not Engine.is_editor_hint():
		TurbineHallAudioRig3D.ensure_hall_reverb_bus()

	_load_audio_streams()
	_build_spatial_emitters()

	if _state != null:
		_prev_crane_pos = Vector2(_state.crane_world_x, _state.crane_world_z)
		_prev_hoist_norm = _state.hoist_norm
		_prev_snout_seal = _state.snout_seal
		_prev_seal_pressure_bar = _state.seal_pressure_bar
		_snout_hiss_armed_clamp = _state.snout_seal < 0.25
		_snout_hiss_armed_unclamp = _state.snout_seal > 0.75
		_vent_hiss_armed = _state.seal_pressure_bar >= 60.0
		_state.stage_changed.connect(_on_stage_changed)
		_state.crane_pose_changed.connect(_on_crane_pose_changed)
		_state.seal_pressure_changed.connect(_on_seal_pressure_changed)
		_state.interlock_fault.connect(_on_interlock_fault)
		_state.rod_submerged_completed.connect(_on_rod_submerged_completed)

	if is_instance_valid(_gantry):
		if _gantry.has_signal("pressure_equalizing_changed") and not _gantry.is_connected("pressure_equalizing_changed", _on_pressure_equalizing_changed):
			_gantry.connect("pressure_equalizing_changed", _on_pressure_equalizing_changed)
		if _gantry.has_signal("drum_index_clanked") and not _gantry.is_connected("drum_index_clanked", _on_drum_index_clanked):
			_gantry.connect("drum_index_clanked", _on_drum_index_clanked)

	if is_instance_valid(_floor_prep):
		connect_floor_prep(_floor_prep)


func connect_floor_prep(p_floor_prep: Node3D) -> void:
	_floor_prep = p_floor_prep
	if not is_instance_valid(_floor_prep):
		return
	if _floor_prep.has_signal("bayonet_detent_clicked") and not _floor_prep.is_connected("bayonet_detent_clicked", _on_bayonet_detent_clicked):
		_floor_prep.connect("bayonet_detent_clicked", _on_bayonet_detent_clicked)
	if _floor_prep.has_signal("wrench_slotted") and not _floor_prep.is_connected("wrench_slotted", _on_floor_tool_clack):
		_floor_prep.connect("wrench_slotted", _on_floor_tool_clack)
	if _floor_prep.has_signal("plug_unlocked") and not _floor_prep.is_connected("plug_unlocked", _on_floor_tool_clack):
		_floor_prep.connect("plug_unlocked", _on_floor_tool_clack)


func _load_audio_streams() -> void:
	_stream_bridge_rumble = _load_loop_wav(PATH_BRIDGE_RUMBLE)
	_stream_winch_groan = _load_loop_wav(PATH_WINCH_GROAN)
	_stream_snout_hiss = load(PATH_SNOUT_HISS) as AudioStream
	_stream_pool_immersion = load(PATH_POOL_IMMERSION) as AudioStream
	_stream_pool_boil_simmer = _load_loop_wav(PATH_POOL_BOIL_SIMMER)

	for p: String in [PATH_CONTACTOR_V01, PATH_CONTACTOR_V02]:
		var s: AudioStream = load(p) as AudioStream
		if s != null:
			_contactor_variants.append(s)

	for p: String in [PATH_GEIGER_V01, PATH_GEIGER_V02, PATH_GEIGER_V03]:
		var s: AudioStream = load(p) as AudioStream
		if s != null:
			_geiger_variants.append(s)


func _load_loop_wav(path: String) -> AudioStream:
	var stream: AudioStream = load(path) as AudioStream
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream


func _resolve_bus() -> StringName:
	if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL) != -1:
		return TurbineHallAudioRig3D.BUS_TURBINE_HALL
	return &"Master"


func _create_spatial_player(
	anchor_name: String,
	pos: Vector3,
	stream: AudioStream,
	vol_db: float,
	unit_size: float,
	max_dist: float
) -> Array:
	var marker: Marker3D = Marker3D.new()
	marker.name = anchor_name
	marker.position = pos
	add_child(marker)

	var player: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	player.name = "%s_Player" % anchor_name
	player.stream = stream
	player.bus = _resolve_bus()
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	player.unit_size = unit_size
	player.max_distance = max_dist
	player.volume_db = vol_db
	player.autoplay = false
	marker.add_child(player)
	return [marker, player]


func _build_spatial_emitters() -> void:
	var init_x: float = _state.crane_world_x if _state != null else 0.0
	var init_z: float = _state.crane_world_z if _state != null else -56.50

	var b_pair: Array = _create_spatial_player(
		"RZMBridgeRumbleAnchor",
		Vector3(init_x, 9.8, init_z),
		_stream_bridge_rumble,
		-60.0,
		4.5,
		34.0
	)
	_bridge_marker = b_pair[0] as Marker3D
	_bridge_player = b_pair[1] as AudioStreamPlayer3D
	if TurbineHallAudioRig3D.is_audio_playback_supported() and _stream_bridge_rumble != null:
		_bridge_player.play()

	var w_pair: Array = _create_spatial_player(
		"RZMWinchGroanAnchor",
		Vector3(init_x, 11.8, init_z),
		_stream_winch_groan,
		-60.0,
		4.0,
		30.0
	)
	_winch_marker = w_pair[0] as Marker3D
	_winch_player = w_pair[1] as AudioStreamPlayer3D
	if TurbineHallAudioRig3D.is_audio_playback_supported() and _stream_winch_groan != null:
		_winch_player.play()

	var eq_pair: Array = _create_spatial_player(
		"RZMEqualizationPumpAnchor",
		Vector3(init_x, 2.2, init_z),
		_stream_winch_groan,
		-60.0,
		3.6,
		26.0
	)
	_eq_marker = eq_pair[0] as Marker3D
	_eq_player = eq_pair[1] as AudioStreamPlayer3D
	if TurbineHallAudioRig3D.is_audio_playback_supported() and _stream_winch_groan != null:
		_eq_player.play()

	_contactor_poly = AudioStreamPolyphonic.new()
	_contactor_poly.polyphony = 8
	var c_pair: Array = _create_spatial_player(
		"RZMContactorRelayAnchor",
		Vector3(-10.8, 5.4, -54.5),
		_contactor_poly,
		-4.0,
		2.8,
		28.0
	)
	_contactor_marker = c_pair[0] as Marker3D
	_contactor_player = c_pair[1] as AudioStreamPlayer3D
	if TurbineHallAudioRig3D.is_audio_playback_supported():
		_contactor_player.play()

	var s_pair: Array = _create_spatial_player(
		"RZMSnoutPneumaticAnchor",
		Vector3(init_x, 1.2, init_z),
		_stream_snout_hiss,
		-3.5,
		3.2,
		24.0
	)
	_snout_marker = s_pair[0] as Marker3D
	_snout_player = s_pair[1] as AudioStreamPlayer3D

	var drop_pos: Vector3 = RBMKRefuelState.POOL_DROP_WORLD + Vector3(0.0, -0.35, 0.0)
	var p_pair: Array = _create_spatial_player(
		"PoolImmersionAnchor",
		drop_pos,
		_stream_pool_immersion,
		-2.0,
		4.2,
		28.0
	)
	_pool_marker = p_pair[0] as Marker3D
	_pool_player = p_pair[1] as AudioStreamPlayer3D

	var ps_pair: Array = _create_spatial_player(
		"PoolThermalBoilSimmerAnchor",
		drop_pos,
		_stream_pool_boil_simmer,
		-60.0,
		3.4,
		22.0
	)
	_pool_simmer_marker = ps_pair[0] as Marker3D
	_pool_simmer_player = ps_pair[1] as AudioStreamPlayer3D
	if _pool_simmer_player != null:
		_pool_simmer_player.pitch_scale = 0.56
	if TurbineHallAudioRig3D.is_audio_playback_supported() and _stream_pool_boil_simmer != null:
		_pool_simmer_player.play()

	_geiger_poly = AudioStreamPolyphonic.new()
	_geiger_poly.polyphony = 16
	var g_pair: Array = _create_spatial_player(
		"RefuelGeigerAnchor",
		RBMKRefuelState.CHANNEL_24_41_WORLD + Vector3(0.0, 1.2, 0.0),
		_geiger_poly,
		-6.5,
		2.5,
		18.0
	)
	_geiger_marker = g_pair[0] as Marker3D
	_geiger_player = g_pair[1] as AudioStreamPlayer3D
	if TurbineHallAudioRig3D.is_audio_playback_supported():
		_geiger_player.play()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _state == null or delta <= 0.0:
		return

	if _drum_double_clack_timer >= 0.0:
		_drum_double_clack_timer -= delta
		if _drum_double_clack_timer < 0.0:
			_drum_double_clack_timer = -1.0
			_play_contactor_clack(-1.8, 0.68)

	var cur_crane_pos: Vector2 = Vector2(_state.crane_world_x, _state.crane_world_z)
	var crane_speed: float = cur_crane_pos.distance_to(_prev_crane_pos) / delta
	var hoist_speed: float = absf(_state.hoist_norm - _prev_hoist_norm) / delta
	_prev_crane_pos = cur_crane_pos
	_prev_hoist_norm = _state.hoist_norm

	var smooth_step: float = clampf(delta * 9.0, 0.0, 1.0)
	_crane_speed_smoothed = lerpf(_crane_speed_smoothed, crane_speed, smooth_step)
	_hoist_speed_smoothed = lerpf(_hoist_speed_smoothed, hoist_speed, smooth_step)

	var is_moving_now: bool = _crane_speed_smoothed > CRANE_MOTION_SPEED_THRESHOLD
	if is_moving_now != _crane_moving:
		_crane_moving = is_moving_now
		_play_contactor_clack(-4.5 if _crane_moving else -7.0, 1.02 if _crane_moving else 0.88)

	if is_instance_valid(_bridge_marker):
		_bridge_marker.position = Vector3(_state.crane_world_x, 9.8, _state.crane_world_z)
	if is_instance_valid(_winch_marker):
		_winch_marker.position = Vector3(_state.crane_world_x, 11.8, _state.crane_world_z)
	if is_instance_valid(_eq_marker):
		_eq_marker.position = Vector3(_state.crane_world_x, 2.2, _state.crane_world_z)
	if is_instance_valid(_snout_marker):
		_snout_marker.position = Vector3(_state.crane_world_x, lerpf(1.9, 0.35, _state.snout_seal), _state.crane_world_z)

	if TurbineHallAudioRig3D.is_audio_playback_supported():
		_update_loop_dynamics()
		_update_poisson_geiger(delta)


func _update_loop_dynamics() -> void:
	var crane_norm: float = clampf(_crane_speed_smoothed / 1.8, 0.0, 1.0)
	if is_instance_valid(_bridge_player):
		var target_db: float = -60.0 if crane_norm < 0.02 else lerpf(-18.0, -3.5, crane_norm)
		_bridge_player.volume_db = target_db
		_bridge_player.pitch_scale = lerpf(0.86, 1.18, crane_norm)

	var hoist_norm_spd: float = clampf(_hoist_speed_smoothed / 0.45, 0.0, 1.0)
	if is_instance_valid(_winch_player):
		var load_bias: float = 0.12 if (_state != null and (_state.grapple_extracting or _state.rod_in_cask or _state.fresh_rod_in_cask)) else 0.0
		var target_w_db: float = -60.0 if hoist_norm_spd < 0.02 else lerpf(-16.0, -3.0, clampf(hoist_norm_spd + load_bias, 0.0, 1.0))
		_winch_player.volume_db = target_w_db
		_winch_player.pitch_scale = lerpf(0.84, 1.24, clampf(hoist_norm_spd + load_bias * 0.5, 0.0, 1.0))

	if is_instance_valid(_eq_player):
		if _pressure_equalizing_active and _state != null:
			var bar_frac: float = clampf(_state.seal_pressure_bar / RBMKRefuelState.TARGET_EQUALIZED_BAR, 0.0, 1.0)
			_eq_player.volume_db = lerpf(-11.0, -5.0, bar_frac)
			_eq_player.pitch_scale = lerpf(0.78, 1.44, bar_frac)
		else:
			_eq_player.volume_db = -60.0

	if is_instance_valid(_pool_simmer_player):
		var boil_int: float = _spent_fuel_rig.get_pool_boil_intensity() if is_instance_valid(_spent_fuel_rig) else 0.0
		if boil_int > 0.01:
			_pool_simmer_player.volume_db = lerpf(-34.0, -11.5, boil_int)
			_pool_simmer_player.pitch_scale = lerpf(0.46, 0.62, boil_int)
		else:
			_pool_simmer_player.volume_db = -60.0


func _update_poisson_geiger(delta: float) -> void:
	if _state == null or _geiger_variants.is_empty() or not is_instance_valid(_geiger_player):
		return

	var listener_pos: Vector3 = RBMKRefuelState.CHANNEL_24_41_WORLD + Vector3(0.0, 1.6, 0.0)
	var vp: Viewport = get_viewport()
	if vp != null:
		var cam: Camera3D = vp.get_camera_3d()
		if cam != null:
			listener_pos = cam.global_position

	if is_instance_valid(_geiger_marker):
		_geiger_marker.position = listener_pos

	var clicks_per_sec: float = 0.0

	# 1. Open 24-41 core bore radiation proximity (extinguishes once fresh rod is seated)
	if _state.plug_removed and _state.snout_seal < 0.85 and not _state.fresh_rod_inserted and not _state.rod_submerged:
		var d_core: float = listener_pos.distance_to(RBMKRefuelState.CHANNEL_24_41_WORLD)
		if d_core < 7.5:
			var core_norm: float = 1.0 - (d_core / 7.5)
			clicks_per_sec += 18.0 * (core_norm * core_norm)

	# 2. Submerged rod in Spent Fuel Pool proximity (remains active near [P] Pool)
	if _state.rod_submerged:
		var d_pool: float = listener_pos.distance_to(RBMKRefuelState.POOL_DROP_WORLD)
		if d_pool < 7.0:
			var pool_norm: float = 1.0 - (d_pool / 7.0)
			clicks_per_sec += 12.0 * (pool_norm * pool_norm)

	# 3. Extraction Hall Radiation Pulse spike
	if _state.radiation_pulse_level > 0.01:
		var d_pulse: float = listener_pos.distance_to(_state.radiation_pulse_pos)
		var pulse_prox: float = clampf(1.0 - (d_pulse / 18.0), 0.25, 1.0)
		clicks_per_sec += _state.radiation_pulse_level * 36.0 * pulse_prox

	if clicks_per_sec <= 0.05:
		return

	if not _geiger_player.playing:
		_geiger_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _geiger_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb == null:
		return

	var prob: float = clampf(clicks_per_sec * delta, 0.0, 0.95)
	if _rng.randf() < prob:
		var clip: AudioStream = _geiger_variants[_rng.randi_range(0, _geiger_variants.size() - 1)]
		pb.play_stream(clip, 0.0, _rng.randf_range(-4.0, 0.0), _rng.randf_range(0.94, 1.08))


func _on_stage_changed(_new_stage: RBMKRefuelState.Stage) -> void:
	_play_contactor_clack(-4.0, _rng.randf_range(0.94, 1.06))


func _on_crane_pose_changed(_wx: float, _wz: float, seal: float, _hoist: float) -> void:
	if seal > 0.15 and _snout_hiss_armed_clamp:
		_snout_hiss_armed_clamp = false
		_snout_hiss_armed_unclamp = true
		_play_snout_hiss(1.0)
	elif seal < 0.85 and _snout_hiss_armed_unclamp:
		_snout_hiss_armed_unclamp = false
		_snout_hiss_armed_clamp = true
		_play_snout_hiss(0.90)
	if seal <= 0.05:
		_snout_hiss_armed_clamp = true
	if seal >= 0.95:
		_snout_hiss_armed_unclamp = true
	_prev_snout_seal = seal


func _on_seal_pressure_changed(bar: float, _equalized: bool) -> void:
	if bar >= 60.0:
		_vent_hiss_armed = true
	elif _vent_hiss_armed and bar < _prev_seal_pressure_bar - 0.5 and _prev_seal_pressure_bar >= 60.0:
		_vent_hiss_armed = false
		_play_snout_hiss(1.18)
	_prev_seal_pressure_bar = bar


func _on_pressure_equalizing_changed(active: bool) -> void:
	_pressure_equalizing_active = active
	if active:
		_play_contactor_clack(-4.5, 0.96)
		_play_snout_hiss(0.76)
	else:
		_play_contactor_clack(-3.2, 1.12)


func _on_drum_index_clanked() -> void:
	_play_contactor_clack(-1.5, 0.74)
	_drum_double_clack_timer = 0.14


func _on_interlock_fault(_reason: String) -> void:
	_play_contactor_clack(-2.0, 0.82)


func _on_bayonet_detent_clicked(deg: float) -> void:
	var pitch: float = lerpf(0.90, 1.14, clampf(deg / 90.0, 0.0, 1.0))
	_play_contactor_clack(-5.0, pitch)


func _on_floor_tool_clack() -> void:
	_play_contactor_clack(-5.5, 0.96)


func _on_rod_submerged_completed(_channel_id: String) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if is_instance_valid(_pool_player) and _stream_pool_immersion != null:
		_pool_player.pitch_scale = 1.0
		_pool_player.play()


func _play_snout_hiss(pitch: float) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if is_instance_valid(_snout_player) and _stream_snout_hiss != null:
		_snout_player.pitch_scale = pitch
		_snout_player.play()


func _play_contactor_clack(vol_db: float, pitch: float) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if _contactor_variants.is_empty() or not is_instance_valid(_contactor_player):
		return
	if not _contactor_player.playing:
		_contactor_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _contactor_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		var clip: AudioStream = _contactor_variants[_rng.randi_range(0, _contactor_variants.size() - 1)]
		pb.play_stream(clip, 0.0, vol_db, pitch)
