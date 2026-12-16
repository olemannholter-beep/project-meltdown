@tool
class_name Lada2106AudioRig3D
extends Node3D

## Spatial 3D Procedural Audio Rig for the 1984 VAZ-2106 "Zhiguli" Lada.
## Uses two AudioStreamGenerator players (engine bay + cabin/tire FX) strictly
## gated against editor hints, headless mode, and Dummy audio drivers for zero leaks.

const SAMPLE_RATE: float = 22050.0
const ENGINE_BUFFER_SEC: float = 0.10
const FX_BUFFER_SEC: float = 0.08
const PATH_DRY_CRANK: String = "res://assets/audio/vehicles/dry_starter_crank_v01.wav"
const PATH_STRAP_LATCH: String = "res://assets/audio/vehicles/trunk_strap_latch_v01.wav"
const PATH_CAP_CLINK_1: String = "res://assets/audio/vehicles/fuel_cap_clink_v01.wav"
const PATH_CAP_CLINK_2: String = "res://assets/audio/vehicles/fuel_cap_clink_v02.wav"

var _engine_player: AudioStreamPlayer3D = null
var _engine_stream: AudioStreamGenerator = null
var _engine_playback: AudioStreamGeneratorPlayback = null

var _fx_player: AudioStreamPlayer3D = null
var _fx_stream: AudioStreamGenerator = null
var _fx_playback: AudioStreamGeneratorPlayback = null
var _oneshot_player: AudioStreamPlayer3D = null
var _dry_crank_stream: AudioStream = null
var _strap_latch_stream: AudioStream = null
var _cap_clink_streams: Array[AudioStream] = []
var _last_dry_crank_ms: int = 0

var _audio_active: bool = false
var _phase_engine: float = 0.0
var _phase_crank: float = 0.0
var _phase_horn_a: float = 0.0
var _phase_horn_b: float = 0.0
var _phase_chirp_a: float = 0.0
var _phase_chirp_b: float = 0.0
var _skid_lp: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _cur_rpm: float = 850.0
var _cur_throttle: float = 0.0
var _cur_speed_mps: float = 0.0
var _engine_running: bool = false
var _cranking: bool = false
var _dry_crank: bool = false
var _horn_active: bool = false
var _slip_intensity: float = 0.0
var _drift_intensity: float = 0.0
var _boost_intensity: float = 0.0
var _phase_boost: float = 0.0
var _surface_type: int = 0
var _engine_gain: float = 0.0

var _click_env: float = 0.0
var _click_freq: float = 240.0
var _click_phase: float = 0.0
var _clunk_env: float = 0.0
var _clunk_freq: float = 95.0
var _clunk_phase: float = 0.0


static func can_play_audio() -> bool:
	if Engine.is_editor_hint():
		return false
	if DisplayServer.get_name() == "headless":
		return false
	if AudioServer.get_driver_name() == "Dummy":
		return false
	return true


func _ready() -> void:
	_rng.randomize()
	if not can_play_audio():
		return

	_audio_active = true

	_engine_stream = AudioStreamGenerator.new()
	_engine_stream.mix_rate = SAMPLE_RATE
	_engine_stream.buffer_length = ENGINE_BUFFER_SEC

	_engine_player = AudioStreamPlayer3D.new()
	_engine_player.name = "LadaEngineAudio3D"
	_engine_player.position = Vector3(0.0, 0.55, -1.45)
	_engine_player.stream = _engine_stream
	_engine_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_engine_player.unit_size = 5.5
	_engine_player.max_distance = 65.0
	_engine_player.volume_db = -6.0
	add_child(_engine_player)
	_engine_player.play()
	_engine_playback = _engine_player.get_stream_playback() as AudioStreamGeneratorPlayback

	_fx_stream = AudioStreamGenerator.new()
	_fx_stream.mix_rate = SAMPLE_RATE
	_fx_stream.buffer_length = FX_BUFFER_SEC

	_fx_player = AudioStreamPlayer3D.new()
	_fx_player.name = "LadaFxAudio3D"
	_fx_player.position = Vector3(0.0, 0.65, -0.30)
	_fx_player.stream = _fx_stream
	_fx_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_fx_player.unit_size = 4.0
	_fx_player.max_distance = 45.0
	_fx_player.volume_db = -5.0
	add_child(_fx_player)
	_fx_player.play()
	_fx_playback = _fx_player.get_stream_playback() as AudioStreamGeneratorPlayback

	_oneshot_player = AudioStreamPlayer3D.new()
	_oneshot_player.name = "LadaFuelOneShot3D"
	_oneshot_player.position = Vector3(0.4, 0.72, 1.44)
	_oneshot_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_oneshot_player.unit_size = 3.2
	_oneshot_player.max_distance = 28.0
	_oneshot_player.volume_db = -5.0
	add_child(_oneshot_player)

	if ResourceLoader.exists(PATH_DRY_CRANK):
		_dry_crank_stream = load(PATH_DRY_CRANK) as AudioStream
	if ResourceLoader.exists(PATH_STRAP_LATCH):
		_strap_latch_stream = load(PATH_STRAP_LATCH) as AudioStream
	for cp: String in [PATH_CAP_CLINK_1, PATH_CAP_CLINK_2]:
		if ResourceLoader.exists(cp):
			var cs: AudioStream = load(cp) as AudioStream
			if cs != null:
				_cap_clink_streams.append(cs)


func _exit_tree() -> void:
	_audio_active = false
	_engine_playback = null
	_fx_playback = null
	if is_instance_valid(_oneshot_player):
		_oneshot_player.stop()
		_oneshot_player.stream = null
	_oneshot_player = null
	_dry_crank_stream = null
	_strap_latch_stream = null
	_cap_clink_streams.clear()
	if is_instance_valid(_engine_player):
		_engine_player.stop()
		_engine_player.stream = null
	_engine_player = null
	_engine_stream = null
	if is_instance_valid(_fx_player):
		_fx_player.stop()
		_fx_player.stream = null
	_fx_player = null
	_fx_stream = null


func update_audio(
	delta: float,
	rpm: float,
	throttle: float,
	speed_mps: float,
	engine_running: bool,
	cranking: bool,
	horn_active: bool,
	slip_intensity: float,
	surface_type: int,
	dry_crank: bool = false,
	boost_intensity: float = 0.0,
	drift_intensity: float = 0.0
) -> void:
	_cur_rpm = clampf(rpm, 0.0, 7200.0)
	_cur_throttle = clampf(throttle, 0.0, 1.0)
	_cur_speed_mps = absf(speed_mps)
	_engine_running = engine_running
	_cranking = cranking
	_dry_crank = dry_crank
	_horn_active = horn_active
	_slip_intensity = clampf(slip_intensity, 0.0, 1.0)
	_drift_intensity = clampf(drift_intensity, 0.0, 1.0)
	_boost_intensity = clampf(boost_intensity, 0.0, 1.0)
	_surface_type = surface_type

	if _cranking and _dry_crank and _audio_active:
		var now_ms: int = Time.get_ticks_msec()
		if now_ms - _last_dry_crank_ms > 1550:
			_last_dry_crank_ms = now_ms
			_play_oneshot(_dry_crank_stream, Vector3(0.0, 0.55, -1.45), -4.5, _rng.randf_range(0.95, 1.05))

	var target_gain: float = 1.0 if (_engine_running or _cranking) else 0.0
	_engine_gain = move_toward(_engine_gain, target_gain, delta * 6.5)

	if not _audio_active:
		return
	_fill_engine_buffer()
	_fill_fx_buffer()


func play_door_clunk() -> void:
	if not _audio_active:
		return
	_clunk_env = 1.0
	_clunk_freq = 88.0
	_clunk_phase = 0.0


func play_switch_click() -> void:
	if not _audio_active:
		return
	_click_env = 0.85
	_click_freq = 620.0
	_click_phase = 0.0


func play_gear_shift() -> void:
	if not _audio_active:
		return
	_clunk_env = 0.72
	_clunk_freq = 135.0
	_clunk_phase = 0.0
	_click_env = 0.55
	_click_freq = 390.0
	_click_phase = 0.0


func play_boost_ignite() -> void:
	if not _audio_active:
		return
	_clunk_env = 0.95
	_clunk_freq = 68.0
	_clunk_phase = 0.0
	_click_env = 0.65
	_click_freq = 510.0
	_click_phase = 0.0


func play_fuel_cap_clink() -> void:
	if not _audio_active:
		return
	if not _cap_clink_streams.is_empty():
		var st: AudioStream = _cap_clink_streams[_rng.randi_range(0, _cap_clink_streams.size() - 1)]
		_play_oneshot(st, Vector3(0.80, 0.76, 1.44), -5.0, _rng.randf_range(0.94, 1.08))
	else:
		play_switch_click()


func play_trunk_strap_latch() -> void:
	if not _audio_active:
		return
	if _strap_latch_stream != null:
		_play_oneshot(_strap_latch_stream, Vector3(-0.32, 0.55, 1.50), -4.5, _rng.randf_range(0.95, 1.06))
	else:
		play_door_clunk()


func play_dry_crank_burst() -> void:
	if not _audio_active:
		return
	_play_oneshot(_dry_crank_stream, Vector3(0.0, 0.55, -1.45), -4.0, _rng.randf_range(0.95, 1.04))


func _play_oneshot(st: AudioStream, local_pos: Vector3, vol_db: float, pitch: float) -> void:
	if not _audio_active or st == null or not is_instance_valid(_oneshot_player) or not _oneshot_player.is_inside_tree():
		return
	_oneshot_player.position = local_pos
	_oneshot_player.stream = st
	_oneshot_player.volume_db = vol_db
	_oneshot_player.pitch_scale = pitch
	_oneshot_player.play()


func _fill_engine_buffer() -> void:
	if _engine_playback == null:
		if is_instance_valid(_engine_player) and _engine_player.playing:
			_engine_playback = _engine_player.get_stream_playback() as AudioStreamGeneratorPlayback
		if _engine_playback == null:
			return

	var frames: int = _engine_playback.get_frames_available()
	if frames <= 0:
		return

	var eff_rpm: float = _cur_rpm if _engine_running else (280.0 if _cranking else 0.0)
	var fire_hz: float = maxf((eff_rpm / 60.0) * 2.0, 8.0)
	var d_phase: float = fire_hz / SAMPLE_RATE
	var d_crank: float = 6.2 / SAMPLE_RATE
	var rpm_norm: float = clampf((eff_rpm - 800.0) / 5200.0, 0.0, 1.0)
	var rasp_amt: float = lerpf(0.18, 0.52, _cur_throttle) * lerpf(0.55, 1.0, rpm_norm) + _boost_intensity * 0.28
	var boost_whine_hz: float = lerpf(620.0, 1480.0, rpm_norm)
	var d_boost: float = boost_whine_hz / SAMPLE_RATE

	for i: int in range(frames):
		if _engine_gain <= 0.001:
			_engine_playback.push_frame(Vector2.ZERO)
			continue

		_phase_engine = fposmod(_phase_engine + d_phase, 1.0)
		_phase_boost = fposmod(_phase_boost + d_boost, 1.0)
		var w1: float = sin(_phase_engine * TAU)
		var w_sub: float = sin(_phase_engine * PI) * 0.42
		var w2: float = sin(_phase_engine * TAU * 2.0) * (0.48 + rasp_amt * 0.35)
		var w3: float = sin(_phase_engine * TAU * 3.0) * (0.22 + rasp_amt * 0.30)
		var w4: float = sin(_phase_engine * TAU * 4.0) * 0.12
		var valvetrain: float = _rng.randf_range(-0.04, 0.04) * (0.4 + rpm_norm)
		var raw: float = (w1 + w_sub + w2 + w3 + w4 + valvetrain) * (0.28 + 0.18 * _cur_throttle + 0.14 * rpm_norm + 0.16 * _boost_intensity)
		var sample: float = tanh(raw * (1.25 + rasp_amt)) * 0.42
		if _boost_intensity > 0.01 and _engine_running:
			var turbine_whine: float = sin(_phase_boost * TAU) * 0.075 * _boost_intensity
			var exhaust_hiss: float = _rng.randf_range(-0.06, 0.06) * _boost_intensity
			sample += turbine_whine + exhaust_hiss

		if _cranking and not _engine_running:
			_phase_crank = fposmod(_phase_crank + d_crank, 1.0)
			var crank_pulse: float = 0.45 + 0.55 * maxf(0.0, sin(_phase_crank * TAU))
			var starter_whine: float = sin(_phase_engine * TAU * 9.5) * 0.14
			if _dry_crank:
				# Dry sputter: weak hollow compression without combustion catch
				sample = (w_sub * 0.28 + starter_whine * 1.15) * crank_pulse * 0.65
			else:
				sample = (sample * 0.7 + starter_whine) * crank_pulse

		sample *= _engine_gain
		_engine_playback.push_frame(Vector2(sample, sample))


func _fill_fx_buffer() -> void:
	if _fx_playback == null:
		if is_instance_valid(_fx_player) and _fx_player.playing:
			_fx_playback = _fx_player.get_stream_playback() as AudioStreamGeneratorPlayback
		if _fx_playback == null:
			return

	var frames: int = _fx_playback.get_frames_available()
	if frames <= 0:
		return

	var dt_sample: float = 1.0 / SAMPLE_RATE
	var d_horn_a: float = 395.0 * dt_sample
	var d_horn_b: float = 495.0 * dt_sample
	var lp_alpha: float = 0.46 if _surface_type == 0 else (0.24 if _surface_type == 1 else 0.16)
	var roll_noise_gain: float = clampf(_cur_speed_mps / 32.0, 0.0, 1.0) * (0.04 if _surface_type == 0 else (0.09 if _surface_type == 1 else 0.11))
	var combined_slip: float = maxf(_slip_intensity, _drift_intensity * 0.85)
	var skid_gain: float = combined_slip * (0.30 if _surface_type == 0 else (0.24 if _surface_type == 1 else 0.22))

	for i: int in range(frames):
		var out_s: float = 0.0

		if _horn_active:
			_phase_horn_a = fposmod(_phase_horn_a + d_horn_a, 1.0)
			_phase_horn_b = fposmod(_phase_horn_b + d_horn_b, 1.0)
			var ha: float = tanh(sin(_phase_horn_a * TAU) * 2.8)
			var hb: float = tanh(sin(_phase_horn_b * TAU) * 2.8)
			out_s += (ha + hb) * 0.18

		var white: float = _rng.randf_range(-1.0, 1.0)
		_skid_lp = lerpf(_skid_lp, white, lp_alpha)
		if skid_gain > 0.004 or roll_noise_gain > 0.002:
			var chirp: float = 0.0
			if _surface_type == 0 and skid_gain > 0.04:
				var chirp_f1: float = 710.0 + _cur_speed_mps * 7.5 + _skid_lp * 68.0
				var chirp_f2: float = 1020.0 + combined_slip * 125.0 + _skid_lp * 82.0
				_phase_chirp_a = fposmod(_phase_chirp_a + chirp_f1 * dt_sample, 1.0)
				_phase_chirp_b = fposmod(_phase_chirp_b + chirp_f2 * dt_sample, 1.0)
				chirp = (sin(_phase_chirp_a * TAU) * 0.62 + sin(_phase_chirp_b * TAU) * 0.38) * skid_gain * 0.22
			out_s += _skid_lp * (skid_gain + roll_noise_gain) + chirp

		if _click_env > 0.002:
			_click_phase = fposmod(_click_phase + _click_freq * dt_sample, 1.0)
			out_s += sin(_click_phase * TAU) * _click_env * 0.25
			_click_env *= 0.992

		if _clunk_env > 0.002:
			_clunk_phase = fposmod(_clunk_phase + _clunk_freq * dt_sample, 1.0)
			var thud: float = sin(_clunk_phase * TAU) + _rng.randf_range(-0.25, 0.25)
			out_s += thud * _clunk_env * 0.34
			_clunk_env *= 0.9965

		out_s = clampf(out_s, -0.85, 0.85)
		_fx_playback.push_frame(Vector2(out_s, out_s))
