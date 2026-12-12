@tool
class_name Lada2106AudioRig3D
extends Node3D

## Spatial 3D Procedural Audio Rig for the 1984 VAZ-2106 "Zhiguli" Lada.
## Uses two AudioStreamGenerator players (engine bay + cabin/tire FX) strictly
## gated against editor hints, headless mode, and Dummy audio drivers for zero leaks.

const SAMPLE_RATE: float = 22050.0
const ENGINE_BUFFER_SEC: float = 0.10
const FX_BUFFER_SEC: float = 0.08

var _engine_player: AudioStreamPlayer3D = null
var _engine_stream: AudioStreamGenerator = null
var _engine_playback: AudioStreamGeneratorPlayback = null

var _fx_player: AudioStreamPlayer3D = null
var _fx_stream: AudioStreamGenerator = null
var _fx_playback: AudioStreamGeneratorPlayback = null

var _audio_active: bool = false
var _phase_engine: float = 0.0
var _phase_crank: float = 0.0
var _phase_horn_a: float = 0.0
var _phase_horn_b: float = 0.0
var _skid_lp: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _cur_rpm: float = 850.0
var _cur_throttle: float = 0.0
var _cur_speed_mps: float = 0.0
var _engine_running: bool = false
var _cranking: bool = false
var _horn_active: bool = false
var _slip_intensity: float = 0.0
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


func _exit_tree() -> void:
	_audio_active = false
	_engine_playback = null
	_fx_playback = null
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
	surface_type: int
) -> void:
	_cur_rpm = clampf(rpm, 0.0, 7200.0)
	_cur_throttle = clampf(throttle, 0.0, 1.0)
	_cur_speed_mps = absf(speed_mps)
	_engine_running = engine_running
	_cranking = cranking
	_horn_active = horn_active
	_slip_intensity = clampf(slip_intensity, 0.0, 1.0)
	_surface_type = surface_type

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
	var rasp_amt: float = lerpf(0.18, 0.52, _cur_throttle) * lerpf(0.55, 1.0, rpm_norm)

	for i: int in range(frames):
		if _engine_gain <= 0.001:
			_engine_playback.push_frame(Vector2.ZERO)
			continue

		_phase_engine = fposmod(_phase_engine + d_phase, 1.0)
		var w1: float = sin(_phase_engine * TAU)
		var w_sub: float = sin(_phase_engine * PI) * 0.42
		var w2: float = sin(_phase_engine * TAU * 2.0) * (0.48 + rasp_amt * 0.35)
		var w3: float = sin(_phase_engine * TAU * 3.0) * (0.22 + rasp_amt * 0.30)
		var w4: float = sin(_phase_engine * TAU * 4.0) * 0.12
		var valvetrain: float = _rng.randf_range(-0.04, 0.04) * (0.4 + rpm_norm)
		var raw: float = (w1 + w_sub + w2 + w3 + w4 + valvetrain) * (0.28 + 0.18 * _cur_throttle + 0.14 * rpm_norm)
		var sample: float = tanh(raw * (1.25 + rasp_amt)) * 0.42

		if _cranking and not _engine_running:
			_phase_crank = fposmod(_phase_crank + d_crank, 1.0)
			var crank_pulse: float = 0.45 + 0.55 * maxf(0.0, sin(_phase_crank * TAU))
			var starter_whine: float = sin(_phase_engine * TAU * 9.5) * 0.14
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
	var lp_alpha: float = 0.46 if _surface_type == 0 else (0.24 if _surface_type == 1 else 0.14)
	var roll_noise_gain: float = clampf(_cur_speed_mps / 32.0, 0.0, 1.0) * (0.04 if _surface_type == 0 else (0.09 if _surface_type == 1 else 0.11))
	var skid_gain: float = _slip_intensity * (0.26 if _surface_type == 0 else 0.18)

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
				chirp = sin(_phase_horn_a * TAU * 2.4) * skid_gain * 0.16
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
