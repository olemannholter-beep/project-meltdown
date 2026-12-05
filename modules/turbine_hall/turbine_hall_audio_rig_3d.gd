class_name TurbineHallAudioRig3D
extends Node3D

## Layered Spatial 3D Industrial Audio Architecture for Sector 84 Basement Turbine Hall.
## Anchors 48 kHz 16-bit mono WAV beds via AudioStreamPlayer3D (Inverse-Square Distance):
##   - Deep 50Hz K-500 sub-bass turbine roar
##   - 3000 RPM metallic bearing whine dynamically pitch-linked to GameState total MW load
##   - Pressurized high-frequency steam valve hiss anchored to all 3 relief vent stacks
##   - Runtime TurbineHallReverb audio bus for cavernous subterranean concrete acoustics

const BUS_TURBINE_HALL: StringName = &"TurbineHallReverb"

const PATH_K500_ROAR: String = "res://assets/audio/turbine_hall/k500_turbine_roar_50hz_loop.wav"
const PATH_K500_WHINE: String = "res://assets/audio/turbine_hall/k500_bearing_whine_loop.wav"
const PATH_STEAM_HISS: String = "res://assets/audio/turbine_hall/steam_relief_hiss_loop.wav"
const PATH_CORRIDOR_HUM: String = "res://assets/audio/reactor_hall/corridor_fluorescent_hum_50hz.wav"
const PATH_CORE_DRONE: String = "res://assets/audio/reactor_hall/rbmk_core_coolant_drone_loop.wav"
const PATH_GEIGER_IDLE: String = "res://assets/audio/reactor_hall/dosimeter_geiger_idle_loop.wav"

var _k500_roar_player: AudioStreamPlayer3D
var _k500_whine_player: AudioStreamPlayer3D
var _aux_hum_players: Array[AudioStreamPlayer3D] = []
var _steam_hiss_players: Array[AudioStreamPlayer3D] = []
var _extended_players: Array[AudioStreamPlayer3D] = []
var _k500_ref: K500MainTurbine3D
var _steam_rig_ref: SteamPlumeRig3D = null
var _emitter_count: int = 0


func _ready() -> void:
	ensure_hall_reverb_bus()


func _exit_tree() -> void:
	_stop_and_clear_emitters()
	_k500_ref = null
	_steam_rig_ref = null


func _stop_and_clear_emitters() -> void:
	for p: AudioStreamPlayer3D in [_k500_roar_player, _k500_whine_player]:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	for p: AudioStreamPlayer3D in _aux_hum_players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	for p: AudioStreamPlayer3D in _steam_hiss_players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	for p: AudioStreamPlayer3D in _extended_players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	_aux_hum_players.clear()
	_steam_hiss_players.clear()
	_extended_players.clear()
	_k500_roar_player = null
	_k500_whine_player = null


func setup_hall_audio(k500: K500MainTurbine3D, steam_plume_positions: Array[Vector3], steam_rig: SteamPlumeRig3D = null) -> void:
	_k500_ref = k500
	_steam_rig_ref = steam_rig
	_stop_and_clear_emitters()
	for child: Node in get_children():
		child.queue_free()
	_emitter_count = 0
	ensure_hall_reverb_bus()

	var roar_stream: AudioStream = load(PATH_K500_ROAR) as AudioStream
	var whine_stream: AudioStream = load(PATH_K500_WHINE) as AudioStream
	var hiss_stream: AudioStream = load(PATH_STEAM_HISS) as AudioStream

	# 1. Deep 50Hz K-500 Sub-Bass Turbine Roar anchored at K-500 LP/HP center
	_k500_roar_player = _spawn_loop_emitter(
		"K500SubBassRoarAnchor",
		Vector3(0.0, 2.8, 1.5),
		roar_stream,
		-3.5,
		4.8,
		42.0,
		1.0
	)

	# 2. K-500 Metallic 3000 RPM Bearing Whine anchored at Stator/Bearing Pedestal (pitch-linked to MW load!)
	_k500_whine_player = _spawn_loop_emitter(
		"K500BearingWhineAnchor",
		Vector3(0.0, 2.9, 6.8),
		whine_stream,
		-10.5,
		3.6,
		34.0,
		1.0
	)

	# 3. Auxiliary Turbine Mechanical Hum Beds anchored at PTN-1, PTN-2, TG-SN
	var aux_anchors: Array[Array] = [
		["AuxPTN1HumAnchor", Vector3(7.9, 1.8, 8.4), 1.18],
		["AuxPTN2HumAnchor", Vector3(7.9, 1.8, -9.4), 1.14],
		["AuxTGSNHumAnchor", Vector3(0.0, 2.6, -19.2), 1.04],
	]
	for spec: Array in aux_anchors:
		var p: AudioStreamPlayer3D = _spawn_loop_emitter(
			str(spec[0]),
			spec[1] as Vector3,
			roar_stream,
			-11.5,
			2.6,
			22.0,
			float(spec[2])
		)
		if p != null:
			_aux_hum_players.append(p)

	# 4. Pressurized High-Frequency Steam Relief Valve Hiss anchored at all 3 relief vent stacks
	for idx: int in range(steam_plume_positions.size()):
		var hp: AudioStreamPlayer3D = _spawn_loop_emitter(
			"SteamReliefHissAnchor_%d" % idx,
			steam_plume_positions[idx],
			hiss_stream,
			-9.0,
			2.8,
			26.0,
			0.96 + float(idx) * 0.05
		)
		if hp != null:
			_steam_hiss_players.append(hp)


func setup_extended_facility_audio() -> void:
	ensure_hall_reverb_bus()
	var specs: Array[Array] = [
		["CorridorFluorescentHumAnchor", Vector3(0.0, 3.3, 38.0), PATH_CORRIDOR_HUM, -12.0, 2.2, 16.0, 1.0],
		["RBMKCoreCoolantDroneAnchor", Vector3(0.0, -0.5, -54.5), PATH_CORE_DRONE, -5.5, 4.5, 26.0, 1.0],
		["OpenChannelGeigerAnchor", Vector3(2.34, 0.35, -50.60), PATH_GEIGER_IDLE, -11.5, 2.0, 12.0, 1.0],
		["SpentPoolGeigerAnchor", Vector3(10.2, 0.2, -54.5), PATH_GEIGER_IDLE, -12.5, 2.2, 12.0, 0.94],
	]
	for spec: Array in specs:
		var stream: AudioStream = load(str(spec[2])) as AudioStream
		var ep: AudioStreamPlayer3D = _spawn_loop_emitter(
			str(spec[0]),
			spec[1] as Vector3,
			stream,
			float(spec[3]),
			float(spec[4]),
			float(spec[5]),
			float(spec[6])
		)
		if ep != null:
			_extended_players.append(ep)


func get_emitter_count() -> int:
	return _emitter_count


func get_active_emitter_count() -> int:
	var active: int = 0
	for p: AudioStreamPlayer3D in [_k500_roar_player, _k500_whine_player]:
		if is_instance_valid(p) and p.playing:
			active += 1
	for p: AudioStreamPlayer3D in _aux_hum_players:
		if is_instance_valid(p) and p.playing:
			active += 1
	for p: AudioStreamPlayer3D in _steam_hiss_players:
		if is_instance_valid(p) and p.playing:
			active += 1
	for p: AudioStreamPlayer3D in _extended_players:
		if is_instance_valid(p) and p.playing:
			active += 1
	return active


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	# Link K-500 turbine roar & metallic bearing whine pitch dynamically to GameState total MW load!
	var total_mw: float = GameState.get_total_mw()
	var load_norm: float = clampf(total_mw / Sector84Types.MAX_REDLINE_MW, 0.0, 1.0)
	var tripped: bool = _k500_ref != null and _k500_ref.is_trip_engaged()
	var target_roar_pitch: float = 0.52 if tripped else lerpf(0.88, 1.24, load_norm)
	var target_whine_pitch: float = 0.35 if tripped else lerpf(0.82, 1.42, load_norm)
	var step: float = clampf(delta * 2.2, 0.0, 1.0)

	if is_instance_valid(_k500_roar_player):
		_k500_roar_player.pitch_scale = lerpf(_k500_roar_player.pitch_scale, target_roar_pitch, step)
	if is_instance_valid(_k500_whine_player):
		_k500_whine_player.pitch_scale = lerpf(_k500_whine_player.pitch_scale, target_whine_pitch, step)
		var target_whine_db: float = -22.0 if tripped else lerpf(-12.5, -6.5, load_norm)
		_k500_whine_player.volume_db = lerpf(_k500_whine_player.volume_db, target_whine_db, step)

	var temp_norm: float = clampf(
		(GameState.core_temp - Sector84Types.AMBIENT_TEMP_C) / (Sector84Types.MELTDOWN_TEMP_C - Sector84Types.AMBIENT_TEMP_C),
		0.0,
		1.0
	)
	for idx: int in range(_steam_hiss_players.size()):
		var hp: AudioStreamPlayer3D = _steam_hiss_players[idx]
		if not is_instance_valid(hp):
			continue
		var vent_env: float = _steam_rig_ref.get_plume_vent_intensity(idx) if is_instance_valid(_steam_rig_ref) else 1.0
		var active_db: float = lerpf(-10.5, -5.0, temp_norm)
		var target_hiss_db: float = lerpf(-30.0, active_db, vent_env)
		var hiss_step: float = clampf(delta * 7.0, 0.0, 1.0)
		hp.volume_db = lerpf(hp.volume_db, target_hiss_db, hiss_step)
		var base_pitch: float = 0.96 + float(idx) * 0.05
		hp.pitch_scale = lerpf(hp.pitch_scale, base_pitch * lerpf(0.86, 1.12, vent_env), hiss_step)


static func is_audio_playback_supported() -> bool:
	if Engine.is_editor_hint():
		return false
	if DisplayServer.get_name() == "headless":
		return false
	var driver: String = AudioServer.get_driver_name()
	if driver.is_empty() or driver == "Dummy":
		return false
	return true


static func ensure_hall_reverb_bus() -> void:
	if Engine.is_editor_hint():
		return
	var bus_idx: int = AudioServer.get_bus_index(BUS_TURBINE_HALL)
	if bus_idx == -1:
		bus_idx = AudioServer.bus_count
		AudioServer.add_bus(bus_idx)
		AudioServer.set_bus_name(bus_idx, BUS_TURBINE_HALL)
		AudioServer.set_bus_send(bus_idx, &"Master")
		var rev: AudioEffectReverb = AudioEffectReverb.new()
		rev.room_size = 0.64
		rev.damping = 0.48
		rev.spread = 0.72
		rev.wet = 0.24
		rev.dry = 0.88
		AudioServer.add_bus_effect(bus_idx, rev)


func _spawn_loop_emitter(
	anchor_name: String,
	pos: Vector3,
	audio_stream: AudioStream,
	vol_db: float,
	unit_sz: float,
	max_dist: float,
	pitch: float
) -> AudioStreamPlayer3D:
	if audio_stream == null:
		return null
	var marker: Marker3D = Marker3D.new()
	marker.name = anchor_name
	marker.position = pos
	add_child(marker)

	var player: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	player.name = "%s_Player" % anchor_name
	player.stream = audio_stream
	player.bus = BUS_TURBINE_HALL if AudioServer.get_bus_index(BUS_TURBINE_HALL) != -1 else &"Master"
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	player.unit_size = unit_sz
	player.max_distance = max_dist
	player.volume_db = vol_db
	player.pitch_scale = pitch
	player.autoplay = false
	marker.add_child(player)
	if is_audio_playback_supported():
		player.play()
	_emitter_count += 1
	return player
