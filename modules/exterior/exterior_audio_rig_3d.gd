class_name ExteriorAudioRig3D
extends Node3D

## Sector 84 Outdoor Spatial Audio Rig (Milestone 3 + Taiga Phase 4):
##   - Ambient Siberian Winter Wind bed (env_blend crossfade, completely silent indoors)
##   - Dynamic Taiga Pine-Needle Wind Gust Swell loop (modulated smoothly by depth into woods vs. compound)
##   - Periodic 3D Spatial Frozen Timber Creaks anchored in roadside pine groves
##   - Sparse Distant 3D Spatial Siberian Night Owl & Crow/Raven Calls in the deep valley
##   - Twin 330 kV Switchyard Transformer & Corona Hum spatial emitters + periodic HV crackles
##   - Twin 90 m Cooling Tower Waterfall/Updraft Roar spatial emitters
##   - Parked Idling 1984 ZIL-131 6x6 Diesel Engine spatial emitter
## Strictly gated against Editor / Headless / Dummy audio drivers + zero-leak _exit_tree().

const PATH_WIND_LOOP: String = "res://assets/audio/exterior/exterior_siberian_wind_loop.wav"
const PATH_SWITCHYARD_LOOP: String = "res://assets/audio/exterior/exterior_switchyard_330kv_hum_loop.wav"
const PATH_TOWER_LOOP: String = "res://assets/audio/exterior/exterior_cooling_tower_roar_loop.wav"
const PATH_TRUCK_LOOP: String = "res://assets/audio/exterior/exterior_zil131_diesel_idle_loop.wav"
const PATH_ARC_CRACKLE: String = "res://assets/audio/turbine_hall/hv_arc_crackle_v01.wav"

# Phase 4 Layered Taiga Spatial Audio (48 kHz 16-bit mono WAVs via meltdown-foley MCP)
const PATH_TAIGA_PINE_WIND_LOOP: String = "res://assets/audio/exterior/taiga_pine_wind_swell_loop.wav"
const PATH_TAIGA_CREAK_V1: String = "res://assets/audio/exterior/taiga_frozen_timber_creak_v1.wav"
const PATH_TAIGA_CREAK_V2: String = "res://assets/audio/exterior/taiga_frozen_timber_creak_v2.wav"
const PATH_TAIGA_NIGHT_OWL: String = "res://assets/audio/exterior/taiga_night_owl_call.wav"
const PATH_TAIGA_NIGHT_CROW: String = "res://assets/audio/exterior/taiga_night_crow_call.wav"

var _can_audio: bool = false
var _wind_player: AudioStreamPlayer = null
var _pine_wind_player: AudioStreamPlayer = null
var _switchyard_players: Array[AudioStreamPlayer3D] = []
var _tower_players: Array[AudioStreamPlayer3D] = []
var _truck_player: AudioStreamPlayer3D = null
var _corona_player: AudioStreamPlayer3D = null
var _timber_creak_players: Array[AudioStreamPlayer3D] = []
var _night_bird_players: Array[AudioStreamPlayer3D] = []
var _creak_streams: Array[AudioStream] = []
var _bird_streams: Array[AudioStream] = []
var _crackle_timer: float = 0.0
var _creak_timer: float = 3.5
var _bird_timer: float = 9.0
var _gust_time: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 198484
	_can_audio = (
		not Engine.is_editor_hint()
		and DisplayServer.get_name() != "headless"
		and AudioServer.get_driver_name() != "Dummy"
	)
	_build_audio_emitters()


func _exit_tree() -> void:
	for bg: AudioStreamPlayer in [_wind_player, _pine_wind_player]:
		if bg != null:
			bg.stop()
			bg.stream = null
	_wind_player = null
	_pine_wind_player = null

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

	for cp: AudioStreamPlayer3D in _timber_creak_players:
		if cp != null:
			cp.stop()
			cp.stream = null
	_timber_creak_players.clear()

	for bp: AudioStreamPlayer3D in _night_bird_players:
		if bp != null:
			bp.stop()
			bp.stream = null
	_night_bird_players.clear()

	for single: AudioStreamPlayer3D in [_truck_player, _corona_player]:
		if single != null:
			single.stop()
			single.stream = null
	_truck_player = null
	_corona_player = null
	_creak_streams.clear()
	_bird_streams.clear()


func update_audio(
	env_blend: float,
	facility_mw: float,
	_is_alert: bool,
	delta: float,
	cam_pos: Vector3 = Vector3(-60.0, 6.0, -40.0)
) -> void:
	if not _can_audio:
		return
	var outdoor_factor: float = clampf(env_blend, 0.0, 1.0)
	if outdoor_factor < 0.03:
		_set_all_muted(true)
		return
	_set_all_muted(false)

	_gust_time += delta
	var blend_db: float = lerpf(-38.0, 0.0, outdoor_factor)

	# Woods depth: 0.0 inside open concrete compound (X > -185), ramps smoothly to 1.0 deep in Siberian taiga
	var woods_depth: float = clampf((-185.0 - cam_pos.x) / 220.0, 0.0, 1.0)
	if absf(cam_pos.z + 40.0) > 135.0:
		woods_depth = maxf(woods_depth, clampf((absf(cam_pos.z + 40.0) - 135.0) / 140.0, 0.0, 1.0))

	if _wind_player != null:
		# Open compound wind slightly softens as pine canopy wind takes over deep in the woods
		_wind_player.volume_db = lerpf(-14.0, -19.5, woods_depth) + blend_db
		if not _wind_player.playing and _wind_player.stream != null:
			_wind_player.play()

	if _pine_wind_player != null:
		var gust_swell: float = 0.5 + 0.5 * sin(_gust_time * 0.42 + sin(_gust_time * 0.17) * 1.4)
		var pine_gain: float = woods_depth * (0.58 + 0.42 * gust_swell)
		if pine_gain > 0.04 and _pine_wind_player.stream != null:
			_pine_wind_player.volume_db = lerpf(-28.0, -7.5, pine_gain) + blend_db
			_pine_wind_player.pitch_scale = lerpf(0.90, 1.08, gust_swell)
			if not _pine_wind_player.playing:
				_pine_wind_player.play()
		elif _pine_wind_player.playing:
			_pine_wind_player.stop()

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

	# Periodic 3D spatial frozen timber creaks inside roadside pine groves
	if woods_depth > 0.12 and not _timber_creak_players.is_empty() and not _creak_streams.is_empty():
		_creak_timer -= delta
		if _creak_timer <= 0.0:
			_creak_timer = _rng.randf_range(5.5, 11.5)
			var best_cp: AudioStreamPlayer3D = _pick_nearby_spatial(_timber_creak_players, cam_pos, 125.0)
			if best_cp != null and not best_cp.playing:
				best_cp.stream = _creak_streams[_rng.randi_range(0, _creak_streams.size() - 1)]
				best_cp.pitch_scale = _rng.randf_range(0.86, 1.08)
				best_cp.volume_db = -5.5 + blend_db
				best_cp.play()

	# Sparse distant 3D spatial Siberian night owl / crow calls across deep valley ridges
	if woods_depth > 0.18 and not _night_bird_players.is_empty() and not _bird_streams.is_empty():
		_bird_timer -= delta
		if _bird_timer <= 0.0:
			_bird_timer = _rng.randf_range(14.0, 26.0)
			var bp_pick: AudioStreamPlayer3D = _pick_nearby_spatial(_night_bird_players, cam_pos, 500.0)
			if bp_pick != null and not bp_pick.playing:
				bp_pick.stream = _bird_streams[_rng.randi_range(0, _bird_streams.size() - 1)]
				bp_pick.pitch_scale = _rng.randf_range(0.90, 1.06)
				bp_pick.volume_db = -6.0 + blend_db
				bp_pick.play()


func _pick_nearby_spatial(players: Array[AudioStreamPlayer3D], cam_pos: Vector3, max_r: float) -> AudioStreamPlayer3D:
	var cands: Array[AudioStreamPlayer3D] = []
	var max_r2: float = max_r * max_r
	for p: AudioStreamPlayer3D in players:
		if p != null and p.global_position.distance_squared_to(cam_pos) <= max_r2:
			cands.append(p)
	if cands.is_empty():
		return null
	return cands[_rng.randi_range(0, cands.size() - 1)]


func get_active_emitter_count() -> int:
	var n: int = 0
	if _wind_player != null:
		n += 1
	if _pine_wind_player != null:
		n += 1
	n += _switchyard_players.size() + _tower_players.size()
	n += _timber_creak_players.size() + _night_bird_players.size()
	if _truck_player != null:
		n += 1
	if _corona_player != null:
		n += 1
	return n


func _set_all_muted(mute_on: bool) -> void:
	for bg: AudioStreamPlayer in [_wind_player, _pine_wind_player]:
		if bg != null and mute_on and bg.playing:
			bg.stop()
	for asp: AudioStreamPlayer3D in _switchyard_players:
		if asp != null and mute_on and asp.playing:
			asp.stop()
	for tp: AudioStreamPlayer3D in _tower_players:
		if tp != null and mute_on and tp.playing:
			tp.stop()
	for cp: AudioStreamPlayer3D in _timber_creak_players:
		if cp != null and mute_on and cp.playing:
			cp.stop()
	for bp: AudioStreamPlayer3D in _night_bird_players:
		if bp != null and mute_on and bp.playing:
			bp.stop()
	if _truck_player != null and mute_on and _truck_player.playing:
		_truck_player.stop()
	if _corona_player != null and mute_on and _corona_player.playing:
		_corona_player.stop()


func _build_audio_emitters() -> void:
	_wind_player = AudioStreamPlayer.new()
	_wind_player.name = "OutdoorWindBed"
	_wind_player.volume_db = -40.0
	if _can_audio and ResourceLoader.exists(PATH_WIND_LOOP):
		_wind_player.stream = load(PATH_WIND_LOOP) as AudioStream
	add_child(_wind_player)

	_pine_wind_player = AudioStreamPlayer.new()
	_pine_wind_player.name = "TaigaPineWindSwellBed"
	_pine_wind_player.volume_db = -40.0
	if _can_audio and ResourceLoader.exists(PATH_TAIGA_PINE_WIND_LOOP):
		_pine_wind_player.stream = load(PATH_TAIGA_PINE_WIND_LOOP) as AudioStream
	add_child(_pine_wind_player)

	if _can_audio:
		for cp_path: String in [PATH_TAIGA_CREAK_V1, PATH_TAIGA_CREAK_V2]:
			if ResourceLoader.exists(cp_path):
				var st_c: AudioStream = load(cp_path) as AudioStream
				if st_c != null:
					_creak_streams.append(st_c)
		for bp_path: String in [PATH_TAIGA_NIGHT_OWL, PATH_TAIGA_NIGHT_CROW]:
			if ResourceLoader.exists(bp_path):
				var st_b: AudioStream = load(bp_path) as AudioStream
				if st_b != null:
					_bird_streams.append(st_b)

	# 8 Roadside Pine Grove Frozen Timber Creak 3D Spatial Emitters spanning main road, west highway & POI loops
	var creak_spots: Array[Vector3] = [
		Vector3(-420.0, 9.5, -78.0),
		Vector3(-545.0, 9.5, -42.0),
		Vector3(-680.0, 9.5, -24.0),
		Vector3(-805.0, 9.5, -58.0),
		Vector3(-1140.0, 9.5, -126.0),
		Vector3(-1480.0, 9.5, -108.0),
		Vector3(-1020.0, 9.5, 255.0),
		Vector3(-1030.0, 9.5, -355.0),
	]
	for ci: int in range(creak_spots.size()):
		var c_asp: AudioStreamPlayer3D = _make_3d_emitter(
			"TaigaFrozenTimberCreak_%d" % ci,
			creak_spots[ci],
			"",
			135.0,
			-6.0,
			24.0
		)
		_timber_creak_players.append(c_asp)

	# 5 Deep Valley Siberian Night Owl / Crow 3D Spatial Emitters across N/S/W ridges
	var bird_spots: Array[Vector3] = [
		Vector3(-540.0, 22.0, 85.0),
		Vector3(-740.0, 22.0, -145.0),
		Vector3(-960.0, 24.0, 175.0),
		Vector3(-1180.0, 24.0, -255.0),
		Vector3(-1450.0, 22.0, 45.0),
	]
	for bi: int in range(bird_spots.size()):
		var b_asp: AudioStreamPlayer3D = _make_3d_emitter(
			"TaigaNightBirdCall_%d" % bi,
			bird_spots[bi],
			"",
			540.0,
			-6.0,
			62.0
		)
		_night_bird_players.append(b_asp)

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


func _make_3d_emitter(p_name: String, pos: Vector3, path: String, max_dist: float, base_db: float, unit_sz_override: float = -1.0) -> AudioStreamPlayer3D:
	var asp: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	asp.name = p_name
	asp.position = pos
	asp.max_distance = max_dist
	asp.unit_size = unit_sz_override if unit_sz_override > 0.0 else clampf(max_dist * 0.14, 3.0, 18.0)
	asp.volume_db = base_db
	if _can_audio and not path.is_empty() and ResourceLoader.exists(path):
		asp.stream = load(path) as AudioStream
	add_child(asp)
	return asp
