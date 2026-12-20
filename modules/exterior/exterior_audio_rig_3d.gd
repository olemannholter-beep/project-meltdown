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

# Phase 4 + Taiga Immersion Layered Spatial Audio (48 kHz 16-bit mono WAVs)
const PATH_TAIGA_PINE_WIND_LOOP: String = "res://assets/audio/exterior/taiga_pine_wind_swell_loop.wav"
const PATH_TAIGA_CREAK_V1: String = "res://assets/audio/exterior/taiga_frozen_timber_creak_v1.wav"
const PATH_TAIGA_CREAK_V2: String = "res://assets/audio/exterior/taiga_frozen_timber_creak_v2.wav"
const PATH_TAIGA_FROST_CRACK_V1: String = "res://assets/audio/exterior/taiga_frost_crack_v1.wav"
const PATH_TAIGA_FROST_CRACK_V2: String = "res://assets/audio/exterior/taiga_frost_crack_v2.wav"
const PATH_TAIGA_NIGHT_OWL: String = "res://assets/audio/exterior/taiga_night_owl_call.wav"
const PATH_TAIGA_NIGHT_CROW: String = "res://assets/audio/exterior/taiga_night_crow_call.wav"
const PATH_TAIGA_WOLF_HOWL_V1: String = "res://assets/audio/exterior/taiga_distant_wolf_howl_v1.wav"
const PATH_TAIGA_WOLF_HOWL_V2: String = "res://assets/audio/exterior/taiga_distant_wolf_howl_v2.wav"
const PATH_TAIGA_CROW_FLUSH_V1: String = "res://assets/audio/exterior/taiga_crows_burst_flush_v1.wav"
const PATH_TAIGA_CROW_FLUSH_V2: String = "res://assets/audio/exterior/taiga_crows_burst_flush_v2.wav"
const PATH_TAIGA_WIRE_SING_LOOP: String = "res://assets/audio/exterior/taiga_telegraph_wire_sing_loop.wav"
const PATH_TAIGA_PLANT_50HZ_LOOP: String = "res://assets/audio/exterior/taiga_plant_50hz_rumble_loop.wav"
const PATH_TAIGA_BALLAST_BUZZ_LOOP: String = "res://assets/audio/exterior/taiga_sodium_ballast_buzz_loop.wav"
const PATH_TAIGA_WATCHER_RED_BANG: String = "res://assets/audio/exterior/taiga_watcher_red_bang.wav"

var _can_audio: bool = false
var _wind_player: AudioStreamPlayer = null
var _pine_wind_player: AudioStreamPlayer = null
var _plant_50hz_player: AudioStreamPlayer = null
var _switchyard_players: Array[AudioStreamPlayer3D] = []
var _tower_players: Array[AudioStreamPlayer3D] = []
var _truck_player: AudioStreamPlayer3D = null
var _corona_player: AudioStreamPlayer3D = null
var _timber_creak_players: Array[AudioStreamPlayer3D] = []
var _frost_crack_players: Array[AudioStreamPlayer3D] = []
var _night_bird_players: Array[AudioStreamPlayer3D] = []
var _wolf_howl_players: Array[AudioStreamPlayer3D] = []
var _wire_sing_players: Array[AudioStreamPlayer3D] = []
var _ballast_buzz_players: Array[AudioStreamPlayer3D] = []
var _crow_flush_player: AudioStreamPlayer3D = null
var _watcher_red_bang_player: AudioStreamPlayer = null
var _post_scare_silence_timer: float = 0.0
var _red_bang_play_count: int = 0
var _creak_streams: Array[AudioStream] = []
var _frost_crack_streams: Array[AudioStream] = []
var _bird_streams: Array[AudioStream] = []
var _wolf_streams: Array[AudioStream] = []
var _crow_flush_streams: Array[AudioStream] = []
var _crackle_timer: float = 0.0
var _creak_timer: float = 3.5
var _frost_crack_timer: float = 11.5
var _bird_timer: float = 9.0
var _wolf_timer: float = 24.0
var _gust_time: float = 0.0
var _last_env_blend: float = 0.0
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
	for bg: AudioStreamPlayer in [_wind_player, _pine_wind_player, _plant_50hz_player, _watcher_red_bang_player]:
		if bg != null:
			bg.stop()
			bg.stream = null
	_wind_player = null
	_pine_wind_player = null
	_plant_50hz_player = null
	_watcher_red_bang_player = null

	for pool: Array in [
		_switchyard_players, _tower_players, _timber_creak_players,
		_frost_crack_players, _night_bird_players, _wolf_howl_players,
		_wire_sing_players, _ballast_buzz_players
	]:
		for asp_v: Variant in pool:
			var asp: AudioStreamPlayer3D = asp_v as AudioStreamPlayer3D
			if asp != null:
				asp.stop()
				asp.stream = null
		pool.clear()

	for single: AudioStreamPlayer3D in [_truck_player, _corona_player, _crow_flush_player]:
		if single != null:
			single.stop()
			single.stream = null
	_truck_player = null
	_corona_player = null
	_crow_flush_player = null
	_creak_streams.clear()
	_frost_crack_streams.clear()
	_bird_streams.clear()
	_wolf_streams.clear()
	_crow_flush_streams.clear()


func configure_forest_anchors(wire_midpoints: Array[Vector3], lamp_states: Array[Dictionary]) -> void:
	## Anchors singing telegraph wires and flickering sodium ballast buzzers onto real ForestApproachRoad3D geometry.
	for wp: AudioStreamPlayer3D in _wire_sing_players:
		if is_instance_valid(wp):
			wp.stop()
			wp.stream = null
			wp.queue_free()
	_wire_sing_players.clear()

	for bp: AudioStreamPlayer3D in _ballast_buzz_players:
		if is_instance_valid(bp):
			bp.stop()
			bp.stream = null
			bp.queue_free()
	_ballast_buzz_players.clear()

	for wi: int in range(wire_midpoints.size()):
		var w_asp: AudioStreamPlayer3D = _make_3d_emitter(
			"TaigaWireSing_%d" % wi,
			wire_midpoints[wi],
			PATH_TAIGA_WIRE_SING_LOOP,
			58.0,
			-22.0,
			11.0
		)
		_wire_sing_players.append(w_asp)

	var b_idx: int = 0
	for lp: Dictionary in lamp_states:
		if bool(lp.get("is_fail", false)) or bool(lp.get("is_aging", false)):
			var lpos: Vector3 = lp.get("world_pos", Vector3.ZERO) as Vector3
			var b_asp: AudioStreamPlayer3D = _make_3d_emitter(
				"TaigaSodiumBallastBuzz_%d" % b_idx,
				lpos,
				PATH_TAIGA_BALLAST_BUZZ_LOOP,
				36.0,
				-18.0,
				7.5
			)
			b_asp.set_meta("is_fail", bool(lp.get("is_fail", false)))
			_ballast_buzz_players.append(b_asp)
			b_idx += 1


func trigger_crow_flush(launch_pos: Vector3) -> void:
	if not _can_audio or _crow_flush_player == null or _crow_flush_streams.is_empty():
		return
	var blend_db: float = lerpf(-38.0, 0.0, clampf(_last_env_blend, 0.0, 1.0))
	_crow_flush_player.global_position = launch_pos
	_crow_flush_player.stream = _crow_flush_streams[_rng.randi_range(0, _crow_flush_streams.size() - 1)]
	_crow_flush_player.volume_db = -8.5 + blend_db
	_crow_flush_player.pitch_scale = _rng.randf_range(0.92, 1.08)
	_crow_flush_player.play()


func trigger_watcher_red_bang() -> void:
	_red_bang_play_count += 1
	_post_scare_silence_timer = 2.4
	if not _can_audio or _watcher_red_bang_player == null or _watcher_red_bang_player.stream == null:
		return
	_watcher_red_bang_player.volume_db = -1.0
	_watcher_red_bang_player.pitch_scale = 1.0
	_watcher_red_bang_player.play()


func get_red_bang_play_count() -> int:
	return _red_bang_play_count


func is_watcher_red_bang_playing() -> bool:
	return _watcher_red_bang_player != null and _watcher_red_bang_player.playing


func update_audio(
	env_blend: float,
	facility_mw: float,
	_is_alert: bool,
	delta: float,
	cam_pos: Vector3 = Vector3(-60.0, 6.0, -40.0),
	external_gust_swell: float = -1.0,
	lamp_states: Array[Dictionary] = []
) -> void:
	_last_env_blend = env_blend
	if not _can_audio:
		return
	var outdoor_factor: float = clampf(env_blend, 0.0, 1.0)
	if outdoor_factor < 0.03:
		_set_all_muted(true)
		return
	_set_all_muted(false)

	_gust_time += delta
	var scare_duck_db: float = 0.0
	if _post_scare_silence_timer > 0.0:
		_post_scare_silence_timer = maxf(0.0, _post_scare_silence_timer - delta)
		scare_duck_db = lerpf(0.0, -14.0, clampf(_post_scare_silence_timer / 2.4, 0.0, 1.0))
	var blend_db: float = lerpf(-38.0, 0.0, outdoor_factor) + scare_duck_db
	var gust_swell: float = clampf(external_gust_swell, 0.0, 1.0) if external_gust_swell >= 0.0 else (0.5 + 0.5 * sin(_gust_time * 0.42 + sin(_gust_time * 0.17) * 1.4))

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
		var pine_gain: float = woods_depth * (0.58 + 0.42 * gust_swell)
		if pine_gain > 0.04 and _pine_wind_player.stream != null:
			_pine_wind_player.volume_db = lerpf(-28.0, -7.5, pine_gain) + blend_db
			_pine_wind_player.pitch_scale = lerpf(0.90, 1.08, gust_swell)
			if not _pine_wind_player.playing:
				_pine_wind_player.play()
		elif _pine_wind_player.playing:
			_pine_wind_player.stop()

	# Distant low-frequency 50 Hz Sector 84 plant/transformer rumble growing steadily louder approaching KPP-1!
	var mw_ratio: float = clampf(facility_mw / 45.0, 0.25, 1.35)
	if _plant_50hz_player != null and _plant_50hz_player.stream != null:
		var dist_kpp: float = Vector2(cam_pos.x - (-175.0), cam_pos.z - (-40.0)).length()
		var kpp_prox: float = clampf(1.0 - (dist_kpp / 780.0), 0.0, 1.0)
		var rumble_gain: float = pow(kpp_prox, 1.45) * clampf(mw_ratio, 0.25, 1.15)
		if rumble_gain > 0.02:
			_plant_50hz_player.volume_db = lerpf(-34.0, -10.5, rumble_gain) + blend_db
			_plant_50hz_player.pitch_scale = lerpf(0.95, 1.03, clampf(mw_ratio, 0.0, 1.0))
			if not _plant_50hz_player.playing:
				_plant_50hz_player.play()
		elif _plant_50hz_player.playing:
			_plant_50hz_player.stop()

	# Singing/humming overhead telegraph wires modulated by wind gusts & proximity
	for w_asp: AudioStreamPlayer3D in _wire_sing_players:
		if not is_instance_valid(w_asp) or w_asp.stream == null:
			continue
		var near_w: bool = w_asp.global_position.distance_squared_to(cam_pos) <= 68.0 * 68.0
		if near_w and gust_swell > 0.12:
			w_asp.volume_db = lerpf(-28.0, -14.0, gust_swell) + blend_db
			w_asp.pitch_scale = lerpf(0.92, 1.14, gust_swell)
			if not w_asp.playing:
				w_asp.play()
		elif w_asp.playing:
			w_asp.stop()

	# Older wooden-pole sodium lamp ballast buzz/sputter synced to facility_mw dips & flicker sag
	for b_asp: AudioStreamPlayer3D in _ballast_buzz_players:
		if not is_instance_valid(b_asp) or b_asp.stream == null:
			continue
		var near_b: bool = facility_mw > 1.5 and b_asp.global_position.distance_squared_to(cam_pos) <= 44.0 * 44.0
		var sag_amt: float = 0.35 if bool(b_asp.get_meta("is_fail", false)) else 0.05
		if not lamp_states.is_empty():
			for lp: Dictionary in lamp_states:
				var lpos: Vector3 = lp.get("world_pos", Vector3.ZERO) as Vector3
				if lpos.distance_squared_to(b_asp.global_position) < 2.0:
					sag_amt = maxf(sag_amt, float(lp.get("flicker_sag", 0.0)))
					break
		if near_b:
			b_asp.volume_db = lerpf(-24.0, -10.0, clampf(sag_amt, 0.0, 1.0)) + blend_db
			b_asp.pitch_scale = lerpf(0.96, 1.06, clampf(sag_amt, 0.0, 1.0))
			if not b_asp.playing:
				b_asp.play()
		elif b_asp.playing:
			b_asp.stop()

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

	# Periodic 3D spatial frozen timber creaks accelerated gently during brisk wind gusts
	if woods_depth > 0.12 and not _timber_creak_players.is_empty() and not _creak_streams.is_empty():
		_creak_timer -= delta * lerpf(0.75, 1.25, gust_swell)
		if _creak_timer <= 0.0:
			_creak_timer = _rng.randf_range(11.0, 22.0)
			var best_cp: AudioStreamPlayer3D = _pick_nearby_spatial(_timber_creak_players, cam_pos, 70.0)
			if best_cp != null and not best_cp.playing:
				best_cp.stream = _creak_streams[_rng.randi_range(0, _creak_streams.size() - 1)]
				best_cp.pitch_scale = _rng.randf_range(0.86, 1.06)
				best_cp.volume_db = lerpf(-23.0, -17.5, gust_swell) + blend_db
				best_cp.play()

	# Occasional sharp sub-zero winter frost-cracks snapping in frozen tree trunks
	if woods_depth > 0.15 and not _frost_crack_players.is_empty() and not _frost_crack_streams.is_empty():
		_frost_crack_timer -= delta
		if _frost_crack_timer <= 0.0:
			_frost_crack_timer = _rng.randf_range(13.5, 27.0)
			var fc_pick: AudioStreamPlayer3D = _pick_nearby_spatial(_frost_crack_players, cam_pos, 175.0)
			if fc_pick != null and not fc_pick.playing:
				fc_pick.stream = _frost_crack_streams[_rng.randi_range(0, _frost_crack_streams.size() - 1)]
				fc_pick.pitch_scale = _rng.randf_range(0.92, 1.12)
				fc_pick.volume_db = -13.0 + blend_db
				fc_pick.play()

	# Sparse distant 3D spatial Siberian eagle-owl / crow calls across deep valley ridges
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

	# Rare far-off Siberian wolf howl echoing across the moonlit valley ridges
	if woods_depth > 0.25 and not _wolf_howl_players.is_empty() and not _wolf_streams.is_empty():
		_wolf_timer -= delta
		if _wolf_timer <= 0.0:
			_wolf_timer = _rng.randf_range(34.0, 62.0)
			var wf_pick: AudioStreamPlayer3D = _pick_nearby_spatial(_wolf_howl_players, cam_pos, 720.0)
			if wf_pick != null and not wf_pick.playing:
				wf_pick.stream = _wolf_streams[_rng.randi_range(0, _wolf_streams.size() - 1)]
				wf_pick.pitch_scale = _rng.randf_range(0.92, 1.05)
				wf_pick.volume_db = -9.5 + blend_db
				wf_pick.play()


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
	for bg: AudioStreamPlayer in [_wind_player, _pine_wind_player, _plant_50hz_player, _watcher_red_bang_player]:
		if bg != null:
			n += 1
	n += _switchyard_players.size() + _tower_players.size()
	n += _timber_creak_players.size() + _frost_crack_players.size()
	n += _night_bird_players.size() + _wolf_howl_players.size()
	n += _wire_sing_players.size() + _ballast_buzz_players.size()
	for s: AudioStreamPlayer3D in [_truck_player, _corona_player, _crow_flush_player]:
		if s != null:
			n += 1
	return n


func _set_all_muted(mute_on: bool) -> void:
	for bg: AudioStreamPlayer in [_wind_player, _pine_wind_player, _plant_50hz_player]:
		if bg != null and mute_on and bg.playing:
			bg.stop()
	if _watcher_red_bang_player != null and mute_on and _watcher_red_bang_player.playing:
		_watcher_red_bang_player.stop()
	for pool: Array in [
		_switchyard_players, _tower_players, _timber_creak_players,
		_frost_crack_players, _night_bird_players, _wolf_howl_players,
		_wire_sing_players, _ballast_buzz_players
	]:
		for asp_v: Variant in pool:
			var asp: AudioStreamPlayer3D = asp_v as AudioStreamPlayer3D
			if asp != null and mute_on and asp.playing:
				asp.stop()
	for single: AudioStreamPlayer3D in [_truck_player, _corona_player, _crow_flush_player]:
		if single != null and mute_on and single.playing:
			single.stop()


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

	_plant_50hz_player = AudioStreamPlayer.new()
	_plant_50hz_player.name = "Sector84Plant50HzRumbleBed"
	_plant_50hz_player.volume_db = -40.0
	if _can_audio and ResourceLoader.exists(PATH_TAIGA_PLANT_50HZ_LOOP):
		_plant_50hz_player.stream = load(PATH_TAIGA_PLANT_50HZ_LOOP) as AudioStream
	add_child(_plant_50hz_player)

	_watcher_red_bang_player = AudioStreamPlayer.new()
	_watcher_red_bang_player.name = "TaigaWatcherRedBangPlayer"
	_watcher_red_bang_player.volume_db = -1.0
	if _can_audio and ResourceLoader.exists(PATH_TAIGA_WATCHER_RED_BANG):
		_watcher_red_bang_player.stream = load(PATH_TAIGA_WATCHER_RED_BANG) as AudioStream
	add_child(_watcher_red_bang_player)

	if _can_audio:
		for cp_path: String in [PATH_TAIGA_CREAK_V1, PATH_TAIGA_CREAK_V2]:
			if ResourceLoader.exists(cp_path):
				var st_c: AudioStream = load(cp_path) as AudioStream
				if st_c != null:
					_creak_streams.append(st_c)
		for fc_path: String in [PATH_TAIGA_FROST_CRACK_V1, PATH_TAIGA_FROST_CRACK_V2]:
			if ResourceLoader.exists(fc_path):
				var st_f: AudioStream = load(fc_path) as AudioStream
				if st_f != null:
					_frost_crack_streams.append(st_f)
		for bp_path: String in [PATH_TAIGA_NIGHT_OWL, PATH_TAIGA_NIGHT_CROW]:
			if ResourceLoader.exists(bp_path):
				var st_b: AudioStream = load(bp_path) as AudioStream
				if st_b != null:
					_bird_streams.append(st_b)
		for wf_path: String in [PATH_TAIGA_WOLF_HOWL_V1, PATH_TAIGA_WOLF_HOWL_V2]:
			if ResourceLoader.exists(wf_path):
				var st_w: AudioStream = load(wf_path) as AudioStream
				if st_w != null:
					_wolf_streams.append(st_w)
		for cf_path: String in [PATH_TAIGA_CROW_FLUSH_V1, PATH_TAIGA_CROW_FLUSH_V2]:
			if ResourceLoader.exists(cf_path):
				var st_cf: AudioStream = load(cf_path) as AudioStream
				if st_cf != null:
					_crow_flush_streams.append(st_cf)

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
			75.0,
			-20.0,
			9.0
		)
		_timber_creak_players.append(c_asp)

	# 6 Sub-Zero Sharp Winter Frost-Crack 3D Spatial Emitters inside deep timber stands
	var frost_spots: Array[Vector3] = [
		Vector3(-395.0, 8.5, -96.0),
		Vector3(-585.0, 8.5, -6.0),
		Vector3(-730.0, 8.5, -54.0),
		Vector3(-960.0, 9.0, -118.0),
		Vector3(-1260.0, 9.0, -142.0),
		Vector3(-890.0, 9.0, 195.0),
	]
	for fi: int in range(frost_spots.size()):
		var f_asp: AudioStreamPlayer3D = _make_3d_emitter(
			"TaigaFrostCrack_%d" % fi,
			frost_spots[fi],
			"",
			155.0,
			-13.0,
			16.0
		)
		_frost_crack_players.append(f_asp)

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

	# 4 Far-Off Valley Ridge Siberian Wolf Howl 3D Spatial Emitters
	var wolf_spots: Array[Vector3] = [
		Vector3(-620.0, 28.0, 265.0),
		Vector3(-880.0, 32.0, -340.0),
		Vector3(-1240.0, 34.0, 310.0),
		Vector3(-1510.0, 32.0, -280.0),
	]
	for wi: int in range(wolf_spots.size()):
		var wf_asp: AudioStreamPlayer3D = _make_3d_emitter(
			"TaigaDistantWolfHowl_%d" % wi,
			wolf_spots[wi],
			"",
			760.0,
			-9.5,
			95.0
		)
		_wolf_howl_players.append(wf_asp)

	# Startled Crow/Raven Burst Flush Emitter (repositioned dynamically to launching pine crown!)
	_crow_flush_player = _make_3d_emitter(
		"TaigaCrowFlushBurst",
		Vector3(-620.0, 14.0, -25.0),
		"",
		125.0,
		-3.0,
		22.0
	)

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
