class_name TurbineHallAudioRig3D
extends Node3D

## Layered Spatial 3D Industrial Audio Architecture for Sector 84 Basement Facility.
## Anchors 48 kHz 16-bit mono WAV beds via AudioStreamPlayer3D (Inverse-Square Distance):
##   - Deep 50Hz K-500 sub-bass turbine roar & 3000 RPM bearing whine linked to MW load
##   - Pressurized high-frequency steam valve hiss anchored to all 3 relief vent stacks
##   - Reactor Hall (-18.0m HALL_Z_SHIFT) coolant drone, cavernous room tone, pool water & dosimeters
##   - Approach & North Connecting Hallway 50Hz fluorescent hums
##   - Runtime Sector 84 audio bus hierarchy (Master Limiter, TurbineHallReverb, ReactorHallReverb,
##     ReactorMachinery, PoolAcoustics, CorridorReverb, Footsteps)

const BUS_TURBINE_HALL: StringName = &"TurbineHallReverb"
const BUS_REACTOR_HALL: StringName = &"ReactorHallReverb"
const BUS_REACTOR_MACHINERY: StringName = &"ReactorMachinery"
const BUS_POOL_ACOUSTICS: StringName = &"PoolAcoustics"
const BUS_CORRIDOR_REVERB: StringName = &"CorridorReverb"
const BUS_FOOTSTEPS: StringName = &"Footsteps"

const PATH_K500_ROAR: String = "res://assets/audio/turbine_hall/k500_turbine_roar_50hz_loop.wav"
const PATH_K500_WHINE: String = "res://assets/audio/turbine_hall/k500_bearing_whine_loop.wav"
const PATH_STEAM_HISS: String = "res://assets/audio/turbine_hall/steam_relief_hiss_loop.wav"
const PATH_CORRIDOR_HUM: String = "res://assets/audio/reactor_hall/corridor_fluorescent_hum_50hz_loop.wav"
const PATH_CORE_DRONE: String = "res://assets/audio/reactor_hall/rbmk_core_coolant_drone_loop.wav"
const PATH_REACTOR_ROOM_TONE: String = "res://assets/audio/reactor_hall/reactor_hall_room_tone_loop.wav"
const PATH_POOL_AMBIENT_WATER: String = "res://assets/audio/reactor_hall/pool_ambient_water_loop.wav"
const PATH_GEIGER_IDLE: String = "res://assets/audio/reactor_hall/dosimeter_geiger_idle_loop.wav"

var _k500_roar_player: AudioStreamPlayer3D = null
var _k500_whine_player: AudioStreamPlayer3D = null
var _core_coolant_player: AudioStreamPlayer3D = null
var _aux_hum_players: Array[AudioStreamPlayer3D] = []
var _steam_hiss_players: Array[AudioStreamPlayer3D] = []
var _extended_players: Array[AudioStreamPlayer3D] = []
var _k500_ref: K500MainTurbine3D = null
var _steam_rig_ref: SteamPlumeRig3D = null
var _emitter_count: int = 0


func _ready() -> void:
	ensure_hall_reverb_bus()


func _exit_tree() -> void:
	_stop_and_clear_emitters()
	_k500_ref = null
	_steam_rig_ref = null


func _stop_and_clear_emitters() -> void:
	for p: AudioStreamPlayer3D in [_k500_roar_player, _k500_whine_player, _core_coolant_player]:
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
	_stop_and_clear_extended_emitters(false)
	_aux_hum_players.clear()
	_steam_hiss_players.clear()
	_k500_roar_player = null
	_k500_whine_player = null
	_core_coolant_player = null


func _stop_and_clear_extended_emitters(free_markers: bool) -> void:
	for p: AudioStreamPlayer3D in _extended_players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
			if free_markers:
				var parent_node: Node = p.get_parent()
				if is_instance_valid(parent_node) and parent_node != self:
					remove_child(parent_node)
					parent_node.queue_free()
					_emitter_count = maxi(0, _emitter_count - 1)
	_extended_players.clear()
	_core_coolant_player = null


func _load_loop_wav(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var stream: AudioStream = load(path) as AudioStream
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream


func setup_hall_audio(k500: K500MainTurbine3D, steam_plume_positions: Array[Vector3], steam_rig: SteamPlumeRig3D = null) -> void:
	_k500_ref = k500
	_steam_rig_ref = steam_rig
	_stop_and_clear_emitters()
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	_emitter_count = 0
	ensure_hall_reverb_bus()

	var roar_stream: AudioStream = _load_loop_wav(PATH_K500_ROAR)
	var whine_stream: AudioStream = _load_loop_wav(PATH_K500_WHINE)
	var hiss_stream: AudioStream = _load_loop_wav(PATH_STEAM_HISS)

	# 1. Deep 50Hz K-500 Sub-Bass Turbine Roar anchored at K-500 LP/HP center
	_k500_roar_player = _spawn_loop_emitter(
		"K500SubBassRoarAnchor",
		Vector3(0.0, 2.8, 1.5),
		roar_stream,
		-3.5,
		4.8,
		42.0,
		1.0,
		BUS_TURBINE_HALL
	)

	# 2. K-500 Metallic 3000 RPM Bearing Whine anchored at Stator/Bearing Pedestal (pitch-linked to MW load!)
	_k500_whine_player = _spawn_loop_emitter(
		"K500BearingWhineAnchor",
		Vector3(0.0, 2.9, 6.8),
		whine_stream,
		-10.5,
		3.6,
		34.0,
		1.0,
		BUS_TURBINE_HALL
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
			float(spec[2]),
			BUS_TURBINE_HALL
		)
		if p != null:
			_aux_hum_players.append(p)

	# 4. Pressurized High-Frequency Steam Relief Valve Hiss anchored at all 3 relief vent stacks
	for idx: int in range(steam_plume_positions.size()):
		var hp: AudioStreamPlayer3D = _spawn_loop_emitter(
			"SteamReliefHissAnchor_%d" % idx,
			steam_plume_positions[idx],
			hiss_stream,
			-6.5,
			2.8,
			26.0,
			0.96 + float(idx) * 0.05,
			BUS_TURBINE_HALL
		)
		if hp != null:
			_steam_hiss_players.append(hp)


func setup_extended_facility_audio() -> void:
	ensure_hall_reverb_bus()
	_stop_and_clear_extended_emitters(true)

	var reactor_center_z: float = -54.5 + RBMKRefuelState.HALL_Z_SHIFT
	var specs: Array[Array] = [
		[
			"RBMKCoreCoolantDroneAnchor",
			Vector3(0.0, -0.5, reactor_center_z),
			PATH_CORE_DRONE,
			-5.5,
			6.0,
			36.0,
			1.0,
			BUS_REACTOR_HALL,
		],
		[
			"ReactorHallRoomToneAnchor",
			Vector3(0.0, 5.5, reactor_center_z),
			PATH_REACTOR_ROOM_TONE,
			-9.0,
			10.0,
			44.0,
			1.0,
			BUS_REACTOR_HALL,
		],
		[
			"SpentPoolAmbientWaterAnchor",
			RBMKRefuelState.POOL_DROP_WORLD + Vector3(0.0, -0.2, 0.0),
			PATH_POOL_AMBIENT_WATER,
			-9.5,
			4.2,
			22.0,
			1.0,
			BUS_POOL_ACOUSTICS,
		],
		[
			"OpenChannelGeigerAnchor",
			RBMKRefuelState.CHANNEL_24_41_WORLD + Vector3(0.0, 0.35, 0.0),
			PATH_GEIGER_IDLE,
			-13.0,
			2.0,
			10.0,
			1.0,
			BUS_REACTOR_HALL,
		],
		[
			"SpentPoolGeigerAnchor",
			RBMKRefuelState.POOL_DROP_WORLD + Vector3(0.6, 0.2, 0.0),
			PATH_GEIGER_IDLE,
			-13.5,
			2.2,
			11.0,
			0.94,
			BUS_REACTOR_HALL,
		],
		[
			"CorridorFluorescentHumAnchor",
			Vector3(0.0, 3.3, 38.0),
			PATH_CORRIDOR_HUM,
			-12.0,
			2.2,
			16.0,
			1.0,
			BUS_CORRIDOR_REVERB,
		],
		[
			"NorthCorridorFluorescentHumAnchor",
			Vector3(0.0, 3.3, -38.0),
			PATH_CORRIDOR_HUM,
			-12.0,
			2.2,
			16.0,
			0.98,
			BUS_CORRIDOR_REVERB,
		],
	]
	for spec: Array in specs:
		var anchor_name: String = str(spec[0])
		var stream: AudioStream = _load_loop_wav(str(spec[2]))
		var ep: AudioStreamPlayer3D = _spawn_loop_emitter(
			anchor_name,
			spec[1] as Vector3,
			stream,
			float(spec[3]),
			float(spec[4]),
			float(spec[5]),
			float(spec[6]),
			spec[7] as StringName
		)
		if ep != null:
			_extended_players.append(ep)
			if anchor_name == "RBMKCoreCoolantDroneAnchor":
				_core_coolant_player = ep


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
	if is_instance_valid(_core_coolant_player):
		var cooling_norm: float = clampf(GameState.cooling_mw / Sector84Types.MAX_RAIL_MW, 0.0, 1.0)
		var drone_drive: float = clampf(cooling_norm * 0.60 + temp_norm * 0.40, 0.0, 1.0)
		var target_drone_pitch: float = lerpf(0.92, 1.12, drone_drive)
		var target_drone_db: float = lerpf(-7.0, -3.5, drone_drive)
		_core_coolant_player.pitch_scale = lerpf(_core_coolant_player.pitch_scale, target_drone_pitch, step)
		_core_coolant_player.volume_db = lerpf(_core_coolant_player.volume_db, target_drone_db, step)

	for idx: int in range(_steam_hiss_players.size()):
		var hp: AudioStreamPlayer3D = _steam_hiss_players[idx]
		if not is_instance_valid(hp):
			continue
		var vent_env: float = _steam_rig_ref.get_plume_vent_intensity(idx) if is_instance_valid(_steam_rig_ref) else 1.0
		var active_db: float = lerpf(-7.5, -2.5, temp_norm)
		var target_hiss_db: float = lerpf(-28.0, active_db, vent_env)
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


static func resolve_footstep_bus(world_pos: Vector3) -> StringName:
	if world_pos.z < -47.0:
		return BUS_REACTOR_HALL
	if -26.0 < world_pos.z and world_pos.z < 25.0:
		return BUS_TURBINE_HALL
	return BUS_CORRIDOR_REVERB


static func ensure_hall_reverb_bus() -> void:
	if Engine.is_editor_hint():
		return

	_ensure_master_limiter()
	_ensure_reverb_bus(BUS_TURBINE_HALL, &"Master", 0.64, 0.48, 0.72, 0.88, 0.24)
	_ensure_reverb_bus(BUS_REACTOR_HALL, &"Master", 0.78, 0.36, 0.82, 0.86, 0.30)
	_ensure_bus(BUS_REACTOR_MACHINERY, BUS_REACTOR_HALL)

	var pool_created: bool = AudioServer.get_bus_index(BUS_POOL_ACOUSTICS) == -1
	var pool_idx: int = _ensure_bus(BUS_POOL_ACOUSTICS, BUS_REACTOR_HALL)
	if pool_created or AudioServer.get_bus_effect_count(pool_idx) == 0:
		var eq: AudioEffectEQ6 = AudioEffectEQ6.new()
		eq.set_band_gain_db(0, 1.5)
		eq.set_band_gain_db(1, 2.5)
		eq.set_band_gain_db(2, 1.8)
		eq.set_band_gain_db(3, 0.0)
		eq.set_band_gain_db(4, -0.5)
		eq.set_band_gain_db(5, -1.5)
		AudioServer.add_bus_effect(pool_idx, eq)
		var comp: AudioEffectCompressor = AudioEffectCompressor.new()
		comp.threshold = -14.0
		comp.ratio = 2.4
		comp.gain = 1.0
		comp.attack_us = 15000.0
		comp.release_ms = 240.0
		comp.mix = 0.85
		AudioServer.add_bus_effect(pool_idx, comp)

	_ensure_reverb_bus(BUS_CORRIDOR_REVERB, &"Master", 0.34, 0.56, 0.50, 0.90, 0.18)
	_ensure_bus(BUS_FOOTSTEPS, &"Master")


static func _ensure_master_limiter() -> void:
	for i: int in range(AudioServer.get_bus_effect_count(0)):
		if AudioServer.get_bus_effect(0, i) is AudioEffectLimiter:
			return
	var lim: AudioEffectLimiter = AudioEffectLimiter.new()
	lim.ceiling_db = -0.5
	AudioServer.add_bus_effect(0, lim)


static func _ensure_bus(bus_name: StringName, send_bus: StringName) -> int:
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		bus_idx = AudioServer.bus_count
		AudioServer.add_bus(bus_idx)
		AudioServer.set_bus_name(bus_idx, bus_name)
		var send_target: StringName = send_bus if AudioServer.get_bus_index(send_bus) != -1 else &"Master"
		AudioServer.set_bus_send(bus_idx, send_target)
	return bus_idx


static func _ensure_reverb_bus(
	bus_name: StringName,
	send_bus: StringName,
	room_size: float,
	damping: float,
	spread: float,
	dry: float,
	wet: float
) -> int:
	var created: bool = AudioServer.get_bus_index(bus_name) == -1
	var bus_idx: int = _ensure_bus(bus_name, send_bus)
	if created or AudioServer.get_bus_effect_count(bus_idx) == 0:
		var rev: AudioEffectReverb = AudioEffectReverb.new()
		rev.room_size = room_size
		rev.damping = damping
		rev.spread = spread
		rev.dry = dry
		rev.wet = wet
		AudioServer.add_bus_effect(bus_idx, rev)
	return bus_idx


func _spawn_loop_emitter(
	anchor_name: String,
	pos: Vector3,
	audio_stream: AudioStream,
	vol_db: float,
	unit_sz: float,
	max_dist: float,
	pitch: float,
	bus_name: StringName = BUS_TURBINE_HALL
) -> AudioStreamPlayer3D:
	if audio_stream == null:
		return null
	var marker: Marker3D = Marker3D.new()
	marker.name = anchor_name
	marker.position = pos
	add_child(marker)

	var resolved_bus: StringName = bus_name if AudioServer.get_bus_index(bus_name) != -1 else (
		BUS_TURBINE_HALL if AudioServer.get_bus_index(BUS_TURBINE_HALL) != -1 else &"Master"
	)
	var player: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	player.name = "%s_Player" % anchor_name
	player.stream = audio_stream
	player.bus = resolved_bus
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
