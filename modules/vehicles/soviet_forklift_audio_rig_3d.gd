@tool
class_name SovietForkliftAudioRig3D
extends Node3D

## Layered Spatial 48 kHz Mono Audio Rig for the 1984 Balkancar DV 1792 Forklift.
## Anchors mastered Freesound CC0 WAVs via AudioStreamPlayer3D:
##   - 3-cylinder Soviet diesel idle/rev crossfade + ignition startup crank
##   - Hydraulic lift/tilt pump whine + mast roller-chain clinks
##   - Reverse safety beeper + industrial horn + lever clacks + fork/crate scrape/thud
## Strictly gated against Engine.is_editor_hint(), headless mode, and Dummy drivers.

const PATH_DIESEL_IDLE: String = "res://assets/audio/vehicles/forklift_diesel_idle_loop.wav"
const PATH_DIESEL_REV: String = "res://assets/audio/vehicles/forklift_diesel_rev_loop.wav"
const PATH_DIESEL_START: String = "res://assets/audio/vehicles/forklift_diesel_start.wav"
const PATH_DRY_CRANK: String = "res://assets/audio/vehicles/dry_starter_crank_v01.wav"
const PATH_FUEL_CAP_CLINK_1: String = "res://assets/audio/vehicles/fuel_cap_clink_v01.wav"
const PATH_FUEL_CAP_CLINK_2: String = "res://assets/audio/vehicles/fuel_cap_clink_v02.wav"
const PATH_HYD_PUMP: String = "res://assets/audio/vehicles/forklift_hydraulic_pump_loop.wav"
const PATH_REVERSE_BEEP: String = "res://assets/audio/vehicles/forklift_reverse_beep_loop.wav"
const PATH_HORN: String = "res://assets/audio/vehicles/forklift_horn.wav"

const PATHS_CHAIN_CLINK: Array[String] = [
	"res://assets/audio/vehicles/forklift_mast_chain_clink_v1.wav",
	"res://assets/audio/vehicles/forklift_mast_chain_clink_v2.wav",
]
const PATHS_LEVER_CLACK: Array[String] = [
	"res://assets/audio/vehicles/forklift_lever_clack_v1.wav",
	"res://assets/audio/vehicles/forklift_lever_clack_v2.wav",
]
const PATHS_CRATE_SCRAPE: Array[String] = [
	"res://assets/audio/vehicles/forklift_crate_scrape_v1.wav",
	"res://assets/audio/vehicles/forklift_crate_scrape_v2.wav",
]
const PATHS_CRATE_THUD: Array[String] = [
	"res://assets/audio/vehicles/forklift_crate_thud_v1.wav",
	"res://assets/audio/vehicles/forklift_crate_thud_v2.wav",
]

var _audio_ok: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _idle_player: AudioStreamPlayer3D = null
var _rev_player: AudioStreamPlayer3D = null
var _hyd_player: AudioStreamPlayer3D = null
var _rev_beep_player: AudioStreamPlayer3D = null
var _oneshot_player: AudioStreamPlayer3D = null
var _fork_sfx_player: AudioStreamPlayer3D = null

var _start_stream: AudioStream = null
var _dry_crank_stream: AudioStream = null
var _horn_stream: AudioStream = null
var _chain_streams: Array[AudioStream] = []
var _lever_streams: Array[AudioStream] = []
var _scrape_streams: Array[AudioStream] = []
var _thud_streams: Array[AudioStream] = []
var _cap_clink_streams: Array[AudioStream] = []

var _last_horn_ms: int = 0
var _last_fork_sfx_ms: int = 0
var _last_dry_crank_ms: int = 0


func _ready() -> void:
	_rng.randomize()
	_audio_ok = (not Engine.is_editor_hint()) and TurbineHallAudioRig3D.is_audio_playback_supported()
	if not _audio_ok:
		return

	var bus_name: StringName = &"ReactorHallReverb" if AudioServer.get_bus_index(&"ReactorHallReverb") != -1 else &"Master"

	_idle_player = _make_player("ForkliftDieselIdle3D", Vector3(0.0, 0.85, 0.45), -60.0, 3.0, 28.0, bus_name)
	_idle_player.stream = _load_wav(PATH_DIESEL_IDLE, true)

	_rev_player = _make_player("ForkliftDieselRev3D", Vector3(0.0, 0.85, 0.45), -60.0, 3.2, 30.0, bus_name)
	_rev_player.stream = _load_wav(PATH_DIESEL_REV, true)

	_hyd_player = _make_player("ForkliftHydPump3D", Vector3(0.0, 0.82, -0.75), -60.0, 2.2, 20.0, bus_name)
	_hyd_player.stream = _load_wav(PATH_HYD_PUMP, true)

	_rev_beep_player = _make_player("ForkliftReverseBeep3D", Vector3(0.0, 0.85, 1.30), -60.0, 2.8, 26.0, bus_name)
	_rev_beep_player.stream = _load_wav(PATH_REVERSE_BEEP, true)

	_oneshot_player = _make_player("ForkliftOneShot3D", Vector3(0.0, 1.15, -0.35), -5.0, 3.5, 32.0, bus_name)
	_fork_sfx_player = _make_player("ForkliftForkContact3D", Vector3(0.0, 0.45, -1.65), -5.0, 2.5, 22.0, bus_name)

	_start_stream = _load_wav(PATH_DIESEL_START, false)
	_dry_crank_stream = _load_wav(PATH_DRY_CRANK, false)
	_horn_stream = _load_wav(PATH_HORN, false)
	_chain_streams = _load_list(PATHS_CHAIN_CLINK)
	_lever_streams = _load_list(PATHS_LEVER_CLACK)
	_scrape_streams = _load_list(PATHS_CRATE_SCRAPE)
	_thud_streams = _load_list(PATHS_CRATE_THUD)
	_cap_clink_streams = _load_list([PATH_FUEL_CAP_CLINK_1, PATH_FUEL_CAP_CLINK_2])


func _exit_tree() -> void:
	_audio_ok = false
	for p: AudioStreamPlayer3D in [_idle_player, _rev_player, _hyd_player, _rev_beep_player, _oneshot_player, _fork_sfx_player]:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	_idle_player = null
	_rev_player = null
	_hyd_player = null
	_rev_beep_player = null
	_oneshot_player = null
	_fork_sfx_player = null
	_start_stream = null
	_dry_crank_stream = null
	_horn_stream = null
	_chain_streams.clear()
	_lever_streams.clear()
	_scrape_streams.clear()
	_thud_streams.clear()
	_cap_clink_streams.clear()


func _make_player(p_name: String, pos: Vector3, vol_db: float, u_sz: float, m_dist: float, bus_name: StringName) -> AudioStreamPlayer3D:
	var p: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	p.name = p_name
	p.position = pos
	p.volume_db = vol_db
	p.unit_size = u_sz
	p.max_distance = m_dist
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	p.bus = bus_name
	add_child(p)
	return p


func _load_wav(path: String, loop_on: bool) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var st: AudioStream = load(path) as AudioStream
	if loop_on and st is AudioStreamWAV:
		(st as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	return st


func _load_list(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		var st: AudioStream = _load_wav(p, false)
		if st != null:
			out.append(st)
	return out


func update_audio(
	delta: float,
	engine_running: bool,
	rpm_norm: float,
	throttle: float,
	hyd_active: bool,
	reversing: bool,
	horn_active: bool
) -> void:
	if not _audio_ok:
		return

	var load_norm: float = clampf(maxf(rpm_norm, maxf(throttle * 0.85, 0.55 if hyd_active else 0.0)), 0.0, 1.0)

	if is_instance_valid(_idle_player) and _idle_player.stream != null:
		if engine_running:
			if not _idle_player.playing:
				_idle_player.play()
			var target_idle_db: float = lerpf(-9.5, -18.0, load_norm)
			_idle_player.volume_db = move_toward(_idle_player.volume_db, target_idle_db, delta * 28.0)
			_idle_player.pitch_scale = lerpf(0.94, 1.18, load_norm)
		else:
			_idle_player.volume_db = move_toward(_idle_player.volume_db, -60.0, delta * 42.0)
			if _idle_player.volume_db <= -59.0 and _idle_player.playing:
				_idle_player.stop()

	if is_instance_valid(_rev_player) and _rev_player.stream != null:
		if engine_running and load_norm > 0.12:
			if not _rev_player.playing:
				_rev_player.play()
			var target_rev_db: float = lerpf(-26.0, -7.5, load_norm)
			_rev_player.volume_db = move_toward(_rev_player.volume_db, target_rev_db, delta * 28.0)
			_rev_player.pitch_scale = lerpf(0.86, 1.24, load_norm)
		else:
			_rev_player.volume_db = move_toward(_rev_player.volume_db, -60.0, delta * 42.0)
			if _rev_player.volume_db <= -59.0 and _rev_player.playing:
				_rev_player.stop()

	if is_instance_valid(_hyd_player) and _hyd_player.stream != null:
		if hyd_active and engine_running:
			if not _hyd_player.playing:
				_hyd_player.play()
			_hyd_player.volume_db = move_toward(_hyd_player.volume_db, -6.5, delta * 40.0)
			_hyd_player.pitch_scale = 1.04
		else:
			_hyd_player.volume_db = move_toward(_hyd_player.volume_db, -60.0, delta * 54.0)
			if _hyd_player.volume_db <= -59.0 and _hyd_player.playing:
				_hyd_player.stop()

	if is_instance_valid(_rev_beep_player) and _rev_beep_player.stream != null:
		if reversing and engine_running:
			if not _rev_beep_player.playing:
				_rev_beep_player.play()
			_rev_beep_player.volume_db = move_toward(_rev_beep_player.volume_db, -7.0, delta * 48.0)
		else:
			_rev_beep_player.volume_db = move_toward(_rev_beep_player.volume_db, -60.0, delta * 58.0)
			if _rev_beep_player.volume_db <= -59.0 and _rev_beep_player.playing:
				_rev_beep_player.stop()

	if horn_active:
		var now_ms: int = Time.get_ticks_msec()
		if now_ms - _last_horn_ms > 520:
			_last_horn_ms = now_ms
			_play_stream(_oneshot_player, _horn_stream, -2.5, 1.0)


func play_engine_start() -> void:
	_play_stream(_oneshot_player, _start_stream, -4.5, _rng.randf_range(0.96, 1.04))


func play_dry_crank() -> void:
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_dry_crank_ms < 1400:
		return
	_last_dry_crank_ms = now_ms
	_play_stream(_oneshot_player, _dry_crank_stream, -4.0, _rng.randf_range(0.84, 0.92))


func play_fuel_cap_clink() -> void:
	if not _cap_clink_streams.is_empty():
		_play_stream(_oneshot_player, _cap_clink_streams[_rng.randi_range(0, _cap_clink_streams.size() - 1)], -5.0, _rng.randf_range(0.94, 1.08))
	else:
		play_lever_clack()


func play_chain_clink() -> void:
	if not _chain_streams.is_empty():
		_play_stream(_fork_sfx_player, _chain_streams[_rng.randi_range(0, _chain_streams.size() - 1)], -6.5, _rng.randf_range(0.92, 1.08))


func play_lever_clack() -> void:
	if not _lever_streams.is_empty():
		_play_stream(_oneshot_player, _lever_streams[_rng.randi_range(0, _lever_streams.size() - 1)], -5.5, _rng.randf_range(0.94, 1.06))


func play_fork_crate_scrape() -> void:
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_fork_sfx_ms < 280 or _scrape_streams.is_empty():
		return
	_last_fork_sfx_ms = now_ms
	_play_stream(_fork_sfx_player, _scrape_streams[_rng.randi_range(0, _scrape_streams.size() - 1)], -6.0, _rng.randf_range(0.92, 1.08))


func play_fork_crate_thud() -> void:
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_fork_sfx_ms < 240 or _thud_streams.is_empty():
		return
	_last_fork_sfx_ms = now_ms
	_play_stream(_fork_sfx_player, _thud_streams[_rng.randi_range(0, _thud_streams.size() - 1)], -4.5, _rng.randf_range(0.90, 1.05))


func _play_stream(player: AudioStreamPlayer3D, st: AudioStream, vol_db: float, pitch: float) -> void:
	if not _audio_ok or st == null or not is_instance_valid(player) or not player.is_inside_tree():
		return
	player.stream = st
	player.volume_db = vol_db
	player.pitch_scale = pitch
	player.play()
