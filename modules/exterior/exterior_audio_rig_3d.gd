class_name ExteriorAudioRig3D
extends Node3D

## Sector 84 Outdoor Spatial Audio Rig (Milestone 3):
##   - Ambient Siberian Winter Wind bed (env_blend crossfade, completely silent indoors)
##   - Twin 330 kV Switchyard Transformer & Corona Hum spatial emitters + periodic HV crackles
##   - Twin 90 m Cooling Tower Waterfall/Updraft Roar spatial emitters
##   - Parked Idling 1984 ZIL-131 6x6 Diesel Engine spatial emitter
## Strictly gated against Editor / Headless / Dummy audio drivers + zero-leak _exit_tree().

const PATH_WIND_LOOP: String = "res://assets/audio/exterior/exterior_siberian_wind_loop.wav"
const PATH_SWITCHYARD_LOOP: String = "res://assets/audio/exterior/exterior_switchyard_330kv_hum_loop.wav"
const PATH_TOWER_LOOP: String = "res://assets/audio/exterior/exterior_cooling_tower_roar_loop.wav"
const PATH_TRUCK_LOOP: String = "res://assets/audio/exterior/exterior_zil131_diesel_idle_loop.wav"
const PATH_ARC_CRACKLE: String = "res://assets/audio/turbine_hall/hv_arc_crackle_v01.wav"

var _can_audio: bool = false
var _wind_player: AudioStreamPlayer = null
var _switchyard_players: Array[AudioStreamPlayer3D] = []
var _tower_players: Array[AudioStreamPlayer3D] = []
var _truck_player: AudioStreamPlayer3D = null
var _corona_player: AudioStreamPlayer3D = null
var _crackle_timer: float = 0.0


func _ready() -> void:
	_can_audio = (
		not Engine.is_editor_hint()
		and DisplayServer.get_name() != "headless"
		and AudioServer.get_driver_name() != "Dummy"
	)
	_build_audio_emitters()


func _exit_tree() -> void:
	if _wind_player != null:
		_wind_player.stop()
		_wind_player.stream = null
	_wind_player = null

	for asp: AudioStreamPlayer3D in _switchyard_players:
		if asp != null:
			asp.stop()
			asp.stream = null
	_switchyard_players.clear()

	for tp: AudioStreamPlayer3D in _tower_players:
		if tp != null:
			tp.stop()
			tp.stream = null
	_tower_players.clear()

	for single: AudioStreamPlayer3D in [_truck_player, _corona_player]:
		if single != null:
			single.stop()
			single.stream = null
	_truck_player = null
	_corona_player = null


func update_audio(env_blend: float, facility_mw: float, _is_alert: bool, delta: float) -> void:
	if not _can_audio:
		return
	var outdoor_factor: float = clampf(env_blend, 0.0, 1.0)
	if outdoor_factor < 0.03:
		_set_all_muted(true)
		return
	_set_all_muted(false)

	var blend_db: float = lerpf(-38.0, 0.0, outdoor_factor)
	if _wind_player != null:
		_wind_player.volume_db = -14.0 + blend_db
		if not _wind_player.playing and _wind_player.stream != null:
			_wind_player.play()

	var mw_ratio: float = clampf(facility_mw / 45.0, 0.25, 1.35)
	for asp: AudioStreamPlayer3D in _switchyard_players:
		if asp != null:
			asp.volume_db = -8.0 + blend_db + lerpf(-6.0, 2.0, clampf(mw_ratio, 0.0, 1.0))
			asp.pitch_scale = lerpf(0.92, 1.06, clampf(mw_ratio, 0.0, 1.0))
			if not asp.playing and asp.stream != null:
				asp.play()

	for tp: AudioStreamPlayer3D in _tower_players:
		if tp != null:
			tp.volume_db = -5.0 + blend_db
			if not tp.playing and tp.stream != null:
				tp.play()

	if _truck_player != null:
		_truck_player.volume_db = -10.0 + blend_db
		if not _truck_player.playing and _truck_player.stream != null:
			_truck_player.play()

	if facility_mw > 5.0 and _corona_player != null and _corona_player.stream != null:
		_crackle_timer += delta
		if _crackle_timer >= 2.8:
			_crackle_timer = 0.0
			_corona_player.volume_db = -11.0 + blend_db
			_corona_player.play()


func get_active_emitter_count() -> int:
	var n: int = 0
	if _wind_player != null:
		n += 1
	n += _switchyard_players.size() + _tower_players.size()
	if _truck_player != null:
		n += 1
	if _corona_player != null:
		n += 1
	return n


func _set_all_muted(mute_on: bool) -> void:
	if _wind_player != null and mute_on and _wind_player.playing:
		_wind_player.stop()
	for asp: AudioStreamPlayer3D in _switchyard_players:
		if asp != null and mute_on and asp.playing:
			asp.stop()
	for tp: AudioStreamPlayer3D in _tower_players:
		if tp != null and mute_on and tp.playing:
			tp.stop()
	if _truck_player != null and mute_on and _truck_player.playing:
		_truck_player.stop()


func _build_audio_emitters() -> void:
	_wind_player = AudioStreamPlayer.new()
	_wind_player.name = "OutdoorWindBed"
	_wind_player.volume_db = -40.0
	if _can_audio and ResourceLoader.exists(PATH_WIND_LOOP):
		_wind_player.stream = load(PATH_WIND_LOOP) as AudioStream
	add_child(_wind_player)

	for si: int in range(2):
		var sx: float = -96.0 if si == 0 else -126.0
		var sw: AudioStreamPlayer3D = _make_3d_emitter(
			"SwitchyardHum_%d" % si,
			Vector3(sx, 8.0, -108.0),
			PATH_SWITCHYARD_LOOP,
			92.0,
			-10.0
		)
		_switchyard_players.append(sw)

	for ti: int in range(2):
		var tz: float = -102.0 if ti == 0 else -22.0
		var tw: AudioStreamPlayer3D = _make_3d_emitter(
			"CoolingTowerRoar_%d" % ti,
			Vector3(76.0, 12.0, tz),
			PATH_TOWER_LOOP,
			175.0,
			-6.0
		)
		_tower_players.append(tw)

	_truck_player = _make_3d_emitter(
		"ZIL131IdleAudio",
		Vector3(-68.0, 5.5, -22.5),
		PATH_TRUCK_LOOP,
		38.0,
		-12.0
	)
	_corona_player = _make_3d_emitter(
		"SwitchyardCoronaBurst",
		Vector3(-122.0, 10.0, -108.0),
		PATH_ARC_CRACKLE,
		65.0,
		-12.0
	)


func _make_3d_emitter(p_name: String, pos: Vector3, path: String, max_dist: float, base_db: float) -> AudioStreamPlayer3D:
	var asp: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	asp.name = p_name
	asp.position = pos
	asp.max_distance = max_dist
	asp.unit_size = clampf(max_dist * 0.14, 3.0, 18.0)
	asp.volume_db = base_db
	if _can_audio and ResourceLoader.exists(path):
		asp.stream = load(path) as AudioStream
	add_child(asp)
	return asp
