@tool
class_name Lada2106AudioRig3D
extends Node3D

## Spatial 3D Acoustic & Cabin Immersion Rig for the 1984 VAZ-2106 "Zhiguli" Lada.
## Combines mastered 48 kHz 16-bit mono Freesound CC0 recordings with pre-synthesized
## 48 kHz inline-4 combustion, timing-chain whirr, overrun burble, and cabin foley
## routed through a dedicated two-bus Soviet cabin architecture:
##   - Lada_Firewall: dynamic LPF (1600 -> 2500 Hz) + 135 Hz floorpan resonance + limiter
##   - Lada_Cabin_Interior: dry, crisp cockpit mechanicals, heater blower & brake squeak
##   - Lada_WallSlapback: stereo early-reflection exhaust slapback beside walls/canopies
## Strictly gated against Engine.is_editor_hint(), headless mode, and Dummy drivers.

const SoundSynth: GDScript = preload("res://modules/vehicles/lada_2106_sound_synth.gd")
const BUS_FIREWALL: StringName = &"Lada_Firewall"
const BUS_CABIN: StringName = &"Lada_Cabin_Interior"
const BUS_SLAPBACK: StringName = &"Lada_WallSlapback"

const PATH_ENGINE_IDLE: String = "res://assets/audio/vehicles/lada_engine_idle_loop.wav"
const PATH_ENGINE_REV: String = "res://assets/audio/vehicles/lada_engine_rev_loop.wav"
const PATH_STARTER_CRANK: String = "res://assets/audio/vehicles/lada_starter_crank_loop.wav"
const PATH_DRY_CRANK: String = "res://assets/audio/vehicles/dry_starter_crank_v01.wav"
const PATH_HORN: String = "res://assets/audio/vehicles/lada_horn_loop.wav"
const PATH_ROLL_ASPHALT: String = "res://assets/audio/vehicles/lada_tire_roll_asphalt_loop.wav"
const PATH_ROLL_GRAVEL: String = "res://assets/audio/vehicles/lada_tire_roll_gravel_loop.wav"
const PATH_ROLL_SNOW: String = "res://assets/audio/vehicles/lada_tire_roll_snow_loop.wav"
const PATH_TIRE_SKID: String = "res://assets/audio/vehicles/lada_tire_skid_asphalt_loop.wav"
const PATH_BOOST_LOOP: String = "res://assets/audio/vehicles/lada_boost_loop.wav"
const PATH_BOOST_IGNITE: String = "res://assets/audio/vehicles/lada_boost_ignite.wav"
const PATH_STRAP_LATCH: String = "res://assets/audio/vehicles/trunk_strap_latch_v01.wav"
const PATH_CAP_CLINK_1: String = "res://assets/audio/vehicles/fuel_cap_clink_v01.wav"
const PATH_CAP_CLINK_2: String = "res://assets/audio/vehicles/fuel_cap_clink_v02.wav"

const PATHS_DOOR_CLUNK: Array[String] = [
	"res://assets/audio/vehicles/lada_door_clunk_v01.wav",
	"res://assets/audio/vehicles/lada_door_clunk_v02.wav",
]
const PATHS_SWITCH_CLICK: Array[String] = [
	"res://assets/audio/vehicles/lada_switch_click_v01.wav",
	"res://assets/audio/vehicles/lada_switch_click_v02.wav",
]
const PATHS_GEAR_SHIFT: Array[String] = [
	"res://assets/audio/vehicles/lada_gear_shift_v01.wav",
	"res://assets/audio/vehicles/lada_gear_shift_v02.wav",
]

var _audio_active: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

# Dynamic bus effect references
var _firewall_bus_idx: int = -1
var _cabin_bus_idx: int = -1
var _slapback_bus_idx: int = -1
var _firewall_lpf: AudioEffectLowPassFilter = null
var _current_lpf_hz: float = 1600.0

# Legacy 9 CC0 loop players (preserved names & WAV streams, routed to Lada_Firewall)
var _idle_player: AudioStreamPlayer3D = null
var _rev_player: AudioStreamPlayer3D = null
var _crank_player: AudioStreamPlayer3D = null
var _boost_player: AudioStreamPlayer3D = null
var _horn_player: AudioStreamPlayer3D = null
var _roll_asphalt_player: AudioStreamPlayer3D = null
var _roll_gravel_player: AudioStreamPlayer3D = null
var _roll_snow_player: AudioStreamPlayer3D = null
var _skid_player: AudioStreamPlayer3D = null

# New combustion, overrun, winter tire & slapback emitters
var _combustion_player: AudioStreamPlayer3D = null
var _timing_chain_player: AudioStreamPlayer3D = null
var _overrun_player: AudioStreamPlayer3D = null
var _snow_scrub_player: AudioStreamPlayer3D = null
var _grit_poly_player: AudioStreamPlayer3D = null
var _grit_poly: AudioStreamPolyphonic = null
var _heater_player: AudioStreamPlayer3D = null
var _brake_squeak_player: AudioStreamPlayer3D = null
var _slapback_player: AudioStreamPlayer3D = null

# Cabin polyphonic & one-shot players
var _cabin_sfx_player: AudioStreamPlayer3D = null
var _cabin_poly: AudioStreamPolyphonic = null
var _oneshot_player: AudioStreamPlayer3D = null

# Loaded CC0 & synthesized streams
var _dry_crank_stream: AudioStream = null
var _strap_latch_stream: AudioStream = null
var _boost_ignite_stream: AudioStream = null
var _cap_clink_streams: Array[AudioStream] = []
var _door_clunk_streams: Array[AudioStream] = []
var _switch_click_streams: Array[AudioStream] = []
var _gear_shift_streams: Array[AudioStream] = []
var _shifter_clack_stream: AudioStream = null
var _steer_creak_stream: AudioStream = null
var _susp_bump_stream: AudioStream = null
var _dash_rattle_stream: AudioStream = null
var _grit_tick_streams: Array[AudioStream] = []

var _last_dry_crank_ms: int = 0

# Telemetry & diagnostic counters
var _shift_count: int = 0
var _bump_count: int = 0
var _grit_tick_count: int = 0
var _creak_count: int = 0
var _brake_squeak_events: int = 0
var _brake_squeak_was_on: bool = false
var _last_wall_l: float = 0.0
var _last_wall_r: float = 0.0
var _last_slapback_db: float = -60.0
var _last_overrun: float = 0.0
var _last_throttle_load: float = 0.0
var _last_clutch_dip: float = 0.0
var _last_surface: int = 0
var _max_peak_master_db: float = -120.0
var _max_peak_firewall_db: float = -120.0
var _max_peak_cabin_db: float = -120.0
var _max_peak_slapback_db: float = -120.0


static func can_play_audio() -> bool:
	if Engine.is_editor_hint():
		return false
	if DisplayServer.get_name() == "headless":
		return false
	if AudioServer.get_driver_name() == "Dummy":
		return false
	return true


func _ensure_bus(bus_name: StringName, send_bus: StringName) -> int:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		idx = AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, bus_name)
		var send_target: StringName = send_bus if AudioServer.get_bus_index(send_bus) != -1 else &"Master"
		AudioServer.set_bus_send(idx, send_target)
	return idx


func _ensure_lada_buses() -> void:
	var ext_bus: StringName = &"ExteriorOutdoor" if AudioServer.get_bus_index(&"ExteriorOutdoor") != -1 else &"Master"

	# 1. Lada_Firewall: dynamic LPF + warm ~135 Hz stamped-steel floorpan EQ + safety limiter
	_firewall_bus_idx = _ensure_bus(BUS_FIREWALL, ext_bus)
	AudioServer.set_bus_volume_db(_firewall_bus_idx, -2.5)
	_firewall_lpf = null
	var has_fw_eq: bool = false
	var has_fw_lim: bool = false
	for ei: int in range(AudioServer.get_bus_effect_count(_firewall_bus_idx)):
		var fx: AudioEffect = AudioServer.get_bus_effect(_firewall_bus_idx, ei)
		if fx is AudioEffectLowPassFilter:
			_firewall_lpf = fx as AudioEffectLowPassFilter
		elif fx is AudioEffectEQ10:
			has_fw_eq = true
		elif fx is AudioEffectLimiter:
			has_fw_lim = true
	if _firewall_lpf == null:
		_firewall_lpf = AudioEffectLowPassFilter.new()
		_firewall_lpf.cutoff_hz = 1600.0
		_firewall_lpf.resonance = 0.58
		_firewall_lpf.db = AudioEffectFilter.FILTER_12DB
		AudioServer.add_bus_effect(_firewall_bus_idx, _firewall_lpf)
	if not has_fw_eq:
		var eq10: AudioEffectEQ10 = AudioEffectEQ10.new()
		# Bands: 0=31, 1=62, 2=125, 3=250, 4=500, 5=1k, 6=2k, 7=4k, 8=8k, 9=16k
		eq10.set_band_gain_db(1, 0.8)
		eq10.set_band_gain_db(2, 2.2) # ~135 Hz warm stamped-steel floorpan resonance
		eq10.set_band_gain_db(3, 1.0)
		eq10.set_band_gain_db(6, -1.2)
		eq10.set_band_gain_db(7, -2.5)
		eq10.set_band_gain_db(8, -4.5)
		eq10.set_band_gain_db(9, -5.5)
		AudioServer.add_bus_effect(_firewall_bus_idx, eq10)
	if not has_fw_lim:
		var fw_lim: AudioEffectLimiter = AudioEffectLimiter.new()
		fw_lim.ceiling_db = -1.0
		AudioServer.add_bus_effect(_firewall_bus_idx, fw_lim)

	# 2. Lada_Cabin_Interior: dry, crisp cockpit details routed straight to Master (zero LPF!)
	_cabin_bus_idx = _ensure_bus(BUS_CABIN, &"Master")
	var has_cab_lim: bool = false
	for ei: int in range(AudioServer.get_bus_effect_count(_cabin_bus_idx)):
		if AudioServer.get_bus_effect(_cabin_bus_idx, ei) is AudioEffectLimiter:
			has_cab_lim = true
			break
	if not has_cab_lim:
		var cab_lim: AudioEffectLimiter = AudioEffectLimiter.new()
		cab_lim.ceiling_db = -1.0
		AudioServer.add_bus_effect(_cabin_bus_idx, cab_lim)

	# 3. Lada_WallSlapback: stereo early-reflection exhaust bounce near KPP canopy / brick walls
	_slapback_bus_idx = _ensure_bus(BUS_SLAPBACK, ext_bus)
	var has_slap_delay: bool = false
	var has_slap_lpf: bool = false
	var has_slap_lim: bool = false
	for ei: int in range(AudioServer.get_bus_effect_count(_slapback_bus_idx)):
		var fx_s: AudioEffect = AudioServer.get_bus_effect(_slapback_bus_idx, ei)
		if fx_s is AudioEffectDelay:
			has_slap_delay = true
		elif fx_s is AudioEffectLowPassFilter:
			has_slap_lpf = true
		elif fx_s is AudioEffectLimiter:
			has_slap_lim = true
	if not has_slap_delay:
		var dly: AudioEffectDelay = AudioEffectDelay.new()
		dly.dry = 0.0
		dly.tap1_active = true
		dly.tap1_delay_ms = 18.0
		dly.tap1_level_db = -2.5
		dly.tap1_pan = -0.35
		dly.tap2_active = true
		dly.tap2_delay_ms = 34.0
		dly.tap2_level_db = -7.0
		dly.tap2_pan = 0.35
		dly.feedback_active = false
		AudioServer.add_bus_effect(_slapback_bus_idx, dly)
	if not has_slap_lpf:
		var s_lpf: AudioEffectLowPassFilter = AudioEffectLowPassFilter.new()
		s_lpf.cutoff_hz = 2400.0
		s_lpf.resonance = 0.45
		AudioServer.add_bus_effect(_slapback_bus_idx, s_lpf)
	if not has_slap_lim:
		var s_lim: AudioEffectLimiter = AudioEffectLimiter.new()
		s_lim.ceiling_db = -1.5
		AudioServer.add_bus_effect(_slapback_bus_idx, s_lim)


func _ready() -> void:
	_rng.randomize()
	if not can_play_audio():
		return

	_audio_active = true
	_ensure_lada_buses()

	# Legacy 9 CC0 looping emitters — names & WAV streams preserved, routed to Lada_Firewall
	_idle_player = _make_player("LadaEngineIdle3D", Vector3(0.0, 0.55, -1.45), -60.0, 4.5, 55.0, BUS_FIREWALL)
	_idle_player.stream = _load_wav(PATH_ENGINE_IDLE, true)

	_rev_player = _make_player("LadaEngineRev3D", Vector3(0.0, 0.55, -1.45), -60.0, 5.2, 65.0, BUS_FIREWALL)
	_rev_player.stream = _load_wav(PATH_ENGINE_REV, true)

	_crank_player = _make_player("LadaStarterCrank3D", Vector3(0.0, 0.55, -1.45), -60.0, 4.0, 38.0, BUS_FIREWALL)
	_crank_player.stream = _load_wav(PATH_STARTER_CRANK, true)

	_boost_player = _make_player("LadaBoostExhaust3D", Vector3(-0.38, 0.28, 1.95), -60.0, 5.0, 62.0, BUS_FIREWALL)
	_boost_player.stream = _load_wav(PATH_BOOST_LOOP, true)

	_horn_player = _make_player("LadaHorn3D", Vector3(0.0, 0.62, -1.85), -60.0, 6.0, 80.0, BUS_FIREWALL)
	_horn_player.stream = _load_wav(PATH_HORN, true)

	_roll_asphalt_player = _make_player("LadaRollAsphalt3D", Vector3(0.0, 0.24, 0.0), -60.0, 3.8, 42.0, BUS_FIREWALL)
	_roll_asphalt_player.stream = _load_wav(PATH_ROLL_ASPHALT, true)

	_roll_gravel_player = _make_player("LadaRollGravel3D", Vector3(0.0, 0.24, 0.0), -60.0, 4.0, 45.0, BUS_FIREWALL)
	_roll_gravel_player.stream = _load_wav(PATH_ROLL_GRAVEL, true)

	_roll_snow_player = _make_player("LadaRollSnow3D", Vector3(0.0, 0.24, 0.0), -60.0, 4.0, 42.0, BUS_FIREWALL)
	_roll_snow_player.stream = _load_wav(PATH_ROLL_SNOW, true)

	_skid_player = _make_player("LadaTireSkid3D", Vector3(0.0, 0.24, 0.55), -60.0, 4.6, 52.0, BUS_FIREWALL)
	_skid_player.stream = _load_wav(PATH_TIRE_SKID, true)

	# New pre-synthesized inline-4 combustion, valve-train, overrun burble & snow scrub on Lada_Firewall
	_combustion_player = _make_player("LadaCombustionPulse3D", Vector3(0.0, 0.52, -1.35), -60.0, 4.8, 55.0, BUS_FIREWALL)
	_combustion_player.stream = SoundSynth.make_combustion_pulse_loop()

	_timing_chain_player = _make_player("LadaTimingChain3D", Vector3(0.0, 0.60, -1.25), -60.0, 3.6, 32.0, BUS_FIREWALL)
	_timing_chain_player.stream = SoundSynth.make_timing_chain_whirr_loop()

	_overrun_player = _make_player("LadaOverrunBurble3D", Vector3(-0.38, 0.28, 1.95), -60.0, 4.8, 56.0, BUS_FIREWALL)
	_overrun_player.stream = SoundSynth.make_overrun_burble_loop()

	_snow_scrub_player = _make_player("LadaSnowScrub3D", Vector3(0.0, 0.26, 0.20), -60.0, 3.8, 36.0, BUS_FIREWALL)
	_snow_scrub_player.stream = SoundSynth.make_snow_scrub_loop()

	_grit_poly = AudioStreamPolyphonic.new()
	_grit_poly.polyphony = 8
	_grit_poly_player = _make_player("LadaFenderGritPoly3D", Vector3(0.0, 0.34, -0.85), -5.0, 3.4, 24.0, BUS_FIREWALL)
	_grit_poly_player.stream = _grit_poly
	_grit_poly_player.play()

	# Dry, crisp cockpit acoustics on Lada_Cabin_Interior (zero LPF!)
	_cabin_poly = AudioStreamPolyphonic.new()
	_cabin_poly.polyphony = 12
	_cabin_sfx_player = _make_player("LadaCabinPolySFX3D", Vector3(0.0, 0.72, -0.25), -1.5, 3.5, 28.0, BUS_CABIN)
	_cabin_sfx_player.stream = _cabin_poly
	_cabin_sfx_player.play()

	_heater_player = _make_player("LadaHeaterBlower3D", Vector3(0.05, 0.72, -0.78), -60.0, 2.2, 10.0, BUS_CABIN)
	_heater_player.stream = SoundSynth.make_heater_blower_loop()

	_brake_squeak_player = _make_player("LadaBrakeSqueak3D", Vector3(0.0, 0.30, -1.15), -60.0, 3.2, 22.0, BUS_CABIN)
	_brake_squeak_player.stream = SoundSynth.make_cold_brake_squeak_loop()

	# Early wall reflection slapback emitter on Lada_WallSlapback
	_slapback_player = _make_player("LadaWallSlapback3D", Vector3(0.0, 0.65, 1.35), -60.0, 5.5, 65.0, BUS_SLAPBACK)
	_slapback_player.stream = _load_wav(PATH_ENGINE_REV, true)

	_oneshot_player = _make_player("LadaFuelOneShot3D", Vector3(0.4, 0.72, 1.44), -5.0, 3.2, 28.0, BUS_CABIN)

	# Load CC0 one-shots & pre-synthesize foley one-shots
	_dry_crank_stream = _load_wav(PATH_DRY_CRANK, false)
	_strap_latch_stream = _load_wav(PATH_STRAP_LATCH, false)
	_boost_ignite_stream = _load_wav(PATH_BOOST_IGNITE, false)
	_cap_clink_streams = _load_list([PATH_CAP_CLINK_1, PATH_CAP_CLINK_2])
	_door_clunk_streams = _load_list(PATHS_DOOR_CLUNK)
	_switch_click_streams = _load_list(PATHS_SWITCH_CLICK)
	_gear_shift_streams = _load_list(PATHS_GEAR_SHIFT)

	_shifter_clack_stream = SoundSynth.make_shifter_gate_clack()
	_steer_creak_stream = SoundSynth.make_vinyl_steer_creak()
	_susp_bump_stream = SoundSynth.make_suspension_bump_thump()
	_dash_rattle_stream = SoundSynth.make_dash_keychain_rattle()
	_grit_tick_streams = [
		SoundSynth.make_fender_grit_tick(0),
		SoundSynth.make_fender_grit_tick(1),
		SoundSynth.make_fender_grit_tick(2),
	]


func _exit_tree() -> void:
	_audio_active = false
	for p: AudioStreamPlayer3D in [
		_idle_player,
		_rev_player,
		_crank_player,
		_boost_player,
		_horn_player,
		_roll_asphalt_player,
		_roll_gravel_player,
		_roll_snow_player,
		_skid_player,
		_combustion_player,
		_timing_chain_player,
		_overrun_player,
		_snow_scrub_player,
		_grit_poly_player,
		_heater_player,
		_brake_squeak_player,
		_slapback_player,
		_cabin_sfx_player,
		_oneshot_player,
	]:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	_idle_player = null
	_rev_player = null
	_crank_player = null
	_boost_player = null
	_horn_player = null
	_roll_asphalt_player = null
	_roll_gravel_player = null
	_roll_snow_player = null
	_skid_player = null
	_combustion_player = null
	_timing_chain_player = null
	_overrun_player = null
	_snow_scrub_player = null
	_grit_poly_player = null
	_grit_poly = null
	_heater_player = null
	_brake_squeak_player = null
	_slapback_player = null
	_cabin_sfx_player = null
	_cabin_poly = null
	_oneshot_player = null
	_firewall_lpf = null
	_dry_crank_stream = null
	_strap_latch_stream = null
	_boost_ignite_stream = null
	_shifter_clack_stream = null
	_steer_creak_stream = null
	_susp_bump_stream = null
	_dash_rattle_stream = null
	_cap_clink_streams.clear()
	_door_clunk_streams.clear()
	_switch_click_streams.clear()
	_gear_shift_streams.clear()
	_grit_tick_streams.clear()


func _make_player(
	p_name: String,
	pos: Vector3,
	vol_db: float,
	u_sz: float,
	m_dist: float,
	bus_name: StringName
) -> AudioStreamPlayer3D:
	var p: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	p.name = p_name
	p.position = pos
	p.volume_db = vol_db
	p.max_db = 0.0 # Prevent close-range +3 dB proximity overdrive inside unit_size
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
		var wav: AudioStreamWAV = st as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		if wav.loop_end <= wav.loop_begin:
			wav.loop_begin = 0
			wav.loop_end = maxi(1, int(round(wav.get_length() * float(wav.mix_rate))) - 1)
	return st


func _load_list(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		var st: AudioStream = _load_wav(p, false)
		if st != null:
			out.append(st)
	return out


func _drive_loop_player(
	player: AudioStreamPlayer3D,
	active: bool,
	target_db: float,
	target_pitch: float,
	ramp_rate_db: float,
	delta: float,
	pitch_min: float = 0.45,
	pitch_max: float = 2.65
) -> void:
	if not is_instance_valid(player) or player.stream == null:
		return
	if active:
		if not player.playing:
			player.volume_db = -54.0
			player.play()
		player.volume_db = move_toward(player.volume_db, target_db, delta * ramp_rate_db)
		player.pitch_scale = clampf(target_pitch, pitch_min, pitch_max)
	else:
		player.volume_db = move_toward(player.volume_db, -60.0, delta * (ramp_rate_db * 1.45))
		if player.volume_db <= -58.0 and player.playing:
			player.stop()


func _play_cabin_poly(st: AudioStream, vol_db: float, pitch: float) -> void:
	if not _audio_active or st == null or not is_instance_valid(_cabin_sfx_player) or not _cabin_sfx_player.is_inside_tree():
		return
	if not _cabin_sfx_player.playing:
		_cabin_sfx_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _cabin_sfx_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(st, 0.0, vol_db, pitch)


func _play_grit_poly(st: AudioStream, vol_db: float, pitch: float) -> void:
	if not _audio_active or st == null or not is_instance_valid(_grit_poly_player) or not _grit_poly_player.is_inside_tree():
		return
	if not _grit_poly_player.playing:
		_grit_poly_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _grit_poly_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(st, 0.0, vol_db, pitch)


func _play_oneshot(st: AudioStream, local_pos: Vector3, vol_db: float, pitch: float) -> void:
	if not _audio_active or st == null or not is_instance_valid(_oneshot_player) or not _oneshot_player.is_inside_tree():
		return
	_oneshot_player.position = local_pos
	_oneshot_player.stream = st
	_oneshot_player.volume_db = vol_db
	_oneshot_player.pitch_scale = pitch
	_oneshot_player.play()


func _sample_bus_peaks() -> void:
	_max_peak_master_db = maxf(_max_peak_master_db, AudioServer.get_bus_peak_volume_left_db(0, 0))
	_max_peak_master_db = maxf(_max_peak_master_db, AudioServer.get_bus_peak_volume_right_db(0, 0))
	if _firewall_bus_idx != -1:
		_max_peak_firewall_db = maxf(_max_peak_firewall_db, AudioServer.get_bus_peak_volume_left_db(_firewall_bus_idx, 0))
		_max_peak_firewall_db = maxf(_max_peak_firewall_db, AudioServer.get_bus_peak_volume_right_db(_firewall_bus_idx, 0))
	if _cabin_bus_idx != -1:
		_max_peak_cabin_db = maxf(_max_peak_cabin_db, AudioServer.get_bus_peak_volume_left_db(_cabin_bus_idx, 0))
		_max_peak_cabin_db = maxf(_max_peak_cabin_db, AudioServer.get_bus_peak_volume_right_db(_cabin_bus_idx, 0))
	if _slapback_bus_idx != -1:
		_max_peak_slapback_db = maxf(_max_peak_slapback_db, AudioServer.get_bus_peak_volume_left_db(_slapback_bus_idx, 0))
		_max_peak_slapback_db = maxf(_max_peak_slapback_db, AudioServer.get_bus_peak_volume_right_db(_slapback_bus_idx, 0))


func reset_peak_meters() -> void:
	_max_peak_master_db = -120.0
	_max_peak_firewall_db = -120.0
	_max_peak_cabin_db = -120.0
	_max_peak_slapback_db = -120.0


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
	drift_intensity: float = 0.0,
	telemetry: Dictionary = {}
) -> void:
	if cranking and dry_crank and _audio_active:
		var now_ms: int = Time.get_ticks_msec()
		if now_ms - _last_dry_crank_ms > 1550:
			_last_dry_crank_ms = now_ms
			_play_oneshot(_dry_crank_stream, Vector3(0.0, 0.55, -1.45), -4.5, _rng.randf_range(0.95, 1.05))

	if not _audio_active:
		return

	var rpm_clamped: float = clampf(rpm, 0.0, 7200.0)
	var rpm_norm: float = clampf((rpm_clamped - 820.0) / 4800.0, 0.0, 1.0)
	var thr_clamped: float = clampf(throttle, 0.0, 1.0)
	var throttle_load: float = clampf(float(telemetry.get("throttle_load", thr_clamped)), 0.0, 1.0)
	var overrun: float = clampf(float(telemetry.get("overrun", 0.0)), 0.0, 1.0)
	var clutch_dip: float = clampf(float(telemetry.get("clutch_dip", 0.0)), 0.0, 1.0)
	var brake_cur: float = clampf(float(telemetry.get("brake_cur", 0.0)), 0.0, 1.0)
	var handbrake_on: bool = bool(telemetry.get("handbrake_on", false))
	var steer_norm: float = clampf(float(telemetry.get("steer_norm", 0.0)), -1.0, 1.0)
	var wall_l: float = clampf(float(telemetry.get("wall_prox_l", 0.0)), 0.0, 1.0)
	var wall_r: float = clampf(float(telemetry.get("wall_prox_r", 0.0)), 0.0, 1.0)
	var door_open: bool = bool(telemetry.get("door_open", false))
	var is_driven: bool = bool(telemetry.get("is_driven", true))
	var ignition_on: bool = bool(telemetry.get("ignition_on", engine_running))

	var speed_abs_mps: float = absf(speed_mps)
	var speed_kmh: float = speed_abs_mps * 3.6
	var spd_norm: float = clampf(speed_abs_mps / 22.0, 0.0, 1.0)
	var boost_clamped: float = clampf(boost_intensity, 0.0, 1.0)
	var combined_slip: float = clampf(maxf(slip_intensity, drift_intensity * 0.85), 0.0, 1.0)
	var effective_load: float = throttle_load * (1.0 - clutch_dip * 0.85)

	_last_wall_l = wall_l
	_last_wall_r = wall_r
	_last_overrun = overrun
	_last_throttle_load = effective_load
	_last_clutch_dip = clutch_dip
	_last_surface = surface_type

	# 1. Dynamic Lada_Firewall LPF cutoff (1,600 Hz cruising -> 2,500 Hz full throttle; +500 Hz open door / outside)
	var base_lpf: float = lerpf(1600.0, 2500.0, clampf(effective_load * 0.78 + boost_clamped * 0.35 + rpm_norm * 0.14, 0.0, 1.0))
	if door_open or not is_driven:
		base_lpf += 500.0
	_current_lpf_hz = lerpf(_current_lpf_hz, base_lpf, clampf(delta * 8.5, 0.0, 1.0))
	if _firewall_lpf != null:
		_firewall_lpf.cutoff_hz = _current_lpf_hz

	# 2. Core Engine & Throttle-Load vs. Overrun Split (clean headroom, zero limiter slamming)
	var idle_active: bool = engine_running
	var idle_db: float = lerpf(-14.0, -22.0, clampf(rpm_norm * 0.75 + effective_load * 0.35, 0.0, 1.0))
	var idle_pitch: float = clampf(rpm_clamped / 880.0, 0.84, 1.38)
	_drive_loop_player(_idle_player, idle_active, idle_db, idle_pitch, 58.0, delta, 0.75, 1.55)

	var rev_drive: float = clampf(rpm_norm * 0.48 + effective_load * 0.56, 0.0, 1.0)
	rev_drive *= (1.0 - overrun * 0.58) * (1.0 - clutch_dip * 0.55)
	var rev_active: bool = engine_running and (rpm_norm > 0.04 or effective_load > 0.04)
	var rev_db: float = lerpf(-24.0, -10.5, rev_drive)
	var rev_pitch: float = lerpf(0.68, 1.62, clampf(rpm_norm * 0.88 + effective_load * 0.12, 0.0, 1.0))
	_drive_loop_player(_rev_player, rev_active, rev_db, rev_pitch, 62.0, delta, 0.62, 1.85)

	# Warm 4-cyl 2nd-order low-end chest body (< 240 Hz, synthesized at 2,000 RPM = 66.67 Hz)
	var comb_drive: float = clampf(effective_load * 0.76 + rpm_norm * 0.24, 0.0, 1.0) * (1.0 - overrun * 0.68) * (1.0 - clutch_dip * 0.68)
	var comb_db: float = lerpf(-26.0, -14.5, comb_drive)
	var comb_pitch: float = clampf(rpm_clamped / 2000.0, 0.42, 3.0)
	_drive_loop_player(_combustion_player, engine_running, comb_db, comb_pitch, 64.0, delta, 0.40, 3.10)

	# Subtle band-passed mechanical timing-chain texture (950-2,000 Hz, zero sine buzz)
	var chain_drive: float = clampf(rpm_norm * 0.65 + effective_load * 0.42, 0.0, 1.0) * (1.0 - clutch_dip * 0.35)
	var chain_db: float = lerpf(-34.0, -22.0, chain_drive)
	var chain_pitch: float = lerpf(0.76, 1.68, rpm_norm)
	_drive_loop_player(_timing_chain_player, engine_running and rpm_clamped > 950.0, chain_db, chain_pitch, 54.0, delta, 0.65, 1.85)

	# Off-throttle hollow engine-braking hum + soft carbureted exhaust overrun burble
	var overrun_active: bool = engine_running and overrun > 0.06
	var overrun_db: float = lerpf(-28.0, -13.0, overrun)
	var overrun_pitch: float = lerpf(0.78, 1.38, rpm_norm)
	_drive_loop_player(_overrun_player, overrun_active, overrun_db, overrun_pitch, 68.0, delta, 0.65, 1.55)

	var wet_crank: bool = cranking and not engine_running and not dry_crank
	_drive_loop_player(_crank_player, wet_crank, -4.0, 1.0, 160.0, delta)

	var boost_on: bool = engine_running and boost_clamped > 0.04
	var boost_db: float = lerpf(-18.0, -7.0, boost_clamped)
	var boost_pitch: float = lerpf(0.90, 1.28, maxf(boost_clamped, rpm_norm * 0.6))
	_drive_loop_player(_boost_player, boost_on, boost_db, boost_pitch, 85.0, delta)

	_drive_loop_player(_horn_player, horn_active, -5.0, 1.0, 260.0, delta)

	# 3. Surface-Reactive Winter Tires (0=Compound Asphalt, 1=Taiga Snow-Packed Road, 2=Deep Snow)
	var roll_gain: float = clampf(spd_norm * 1.15 + combined_slip * 0.35, 0.0, 1.0)
	var asphalt_on: bool = roll_gain > 0.03 and surface_type == 0
	var taiga_road_on: bool = roll_gain > 0.03 and surface_type == 1
	var deep_snow_on: bool = roll_gain > 0.03 and surface_type == 2

	_drive_loop_player(
		_roll_asphalt_player,
		asphalt_on,
		lerpf(-26.0, -12.5, roll_gain),
		lerpf(0.82, 1.26, spd_norm),
		52.0,
		delta
	)
	_drive_loop_player(
		_roll_gravel_player,
		taiga_road_on,
		lerpf(-26.0, -13.5, clampf(spd_norm + combined_slip * 0.45, 0.0, 1.0)),
		lerpf(0.84, 1.26, clampf(spd_norm + combined_slip * 0.20, 0.0, 1.0)),
		54.0,
		delta
	)
	_drive_loop_player(
		_roll_snow_player,
		taiga_road_on or deep_snow_on,
		lerpf(-24.0, -10.5 if deep_snow_on else -11.0, clampf(spd_norm + combined_slip * 0.48, 0.0, 1.0)),
		lerpf(0.85, 1.22, clampf(spd_norm + combined_slip * 0.22, 0.0, 1.0)),
		54.0,
		delta
	)

	# Lateral packed-snow scrub on hard turns or slide across snow/winter road
	var corner_scrub: float = clampf(maxf(combined_slip, (absf(steer_norm) - 0.22) * 1.25 * clampf(spd_norm * 1.6, 0.0, 1.0)), 0.0, 1.0)
	var scrub_on: bool = (surface_type == 1 or surface_type == 2) and speed_abs_mps > 2.0 and corner_scrub > 0.10
	_drive_loop_player(
		_snow_scrub_player,
		scrub_on,
		lerpf(-28.0, -14.5, corner_scrub),
		lerpf(0.88, 1.24, corner_scrub * 0.6 + spd_norm * 0.4),
		64.0,
		delta
	)

	# Occasional muted underbody frozen-grit taps on Taiga winter road (zero static crackle!)
	if surface_type == 1 and speed_abs_mps > 2.5 and not _grit_tick_streams.is_empty():
		var grit_rate: float = lerpf(0.5, 3.2, spd_norm) * (1.0 + combined_slip * 0.45)
		if _rng.randf() < grit_rate * delta:
			var g_st: AudioStream = _grit_tick_streams[_rng.randi_range(0, _grit_tick_streams.size() - 1)]
			_play_grit_poly(g_st, lerpf(-22.0, -15.0, spd_norm), _rng.randf_range(0.86, 1.18))
			_grit_tick_count += 1

	var skid_on: bool = surface_type == 0 and combined_slip > 0.10 and speed_abs_mps > 2.2
	_drive_loop_player(
		_skid_player,
		skid_on,
		lerpf(-24.0, -11.0, combined_slip),
		lerpf(0.92, 1.18, clampf(combined_slip * 0.7 + spd_norm * 0.3, 0.0, 1.0)),
		76.0,
		delta
	)

	# 4. Dry Cockpit Details on Lada_Cabin_Interior (heater blower + cold drum-brake squeak)
	var heater_on: bool = ignition_on and is_driven
	_drive_loop_player(_heater_player, heater_on, -28.0, 1.0, 28.0, delta)

	var braking_low: bool = (brake_cur > 0.08 or handbrake_on) and speed_kmh >= 0.25 and speed_kmh <= 4.2
	if braking_low and not _brake_squeak_was_on:
		_brake_squeak_events += 1
	_brake_squeak_was_on = braking_low
	var squeak_gain: float = clampf(1.0 - absf(speed_kmh - 2.0) / 2.2, 0.0, 1.0)
	_drive_loop_player(
		_brake_squeak_player,
		braking_low,
		lerpf(-29.0, -18.0, squeak_gain),
		lerpf(0.94, 1.06, clampf(speed_kmh / 4.2, 0.0, 1.0)),
		95.0,
		delta
	)

	# 5. Wall Reflection Slapback beside KPP-1 checkpoint canopy / brick buildings
	var wall_max: float = maxf(wall_l, wall_r)
	var slap_on: bool = engine_running and wall_max > 0.06
	var slap_target_db: float = lerpf(-30.0, -14.5, clampf(wall_max * (0.45 + rpm_norm * 0.55 + effective_load * 0.35), 0.0, 1.0))
	if is_instance_valid(_slapback_player):
		_slapback_player.position = Vector3((wall_r - wall_l) * 2.2, 0.65, 1.35)
	_drive_loop_player(_slapback_player, slap_on, slap_target_db, rev_pitch, 72.0, delta, 0.62, 1.85)
	_last_slapback_db = _slapback_player.volume_db if is_instance_valid(_slapback_player) else -60.0

	_sample_bus_peaks()


func get_acoustic_telemetry() -> Dictionary:
	return {
		"audio_active": _audio_active,
		"bus_firewall_idx": _firewall_bus_idx,
		"bus_cabin_idx": _cabin_bus_idx,
		"bus_slapback_idx": _slapback_bus_idx,
		"lpf_hz": _current_lpf_hz,
		"shift_count": _shift_count,
		"bump_count": _bump_count,
		"grit_tick_count": _grit_tick_count,
		"creak_count": _creak_count,
		"brake_squeak_events": _brake_squeak_events,
		"wall_prox_l": _last_wall_l,
		"wall_prox_r": _last_wall_r,
		"slapback_db": _last_slapback_db,
		"overrun": _last_overrun,
		"throttle_load": _last_throttle_load,
		"clutch_dip": _last_clutch_dip,
		"surface": _last_surface,
		"overrun_playing": is_instance_valid(_overrun_player) and _overrun_player.playing,
		"heater_playing": is_instance_valid(_heater_player) and _heater_player.playing,
		"brake_squeak_playing": is_instance_valid(_brake_squeak_player) and _brake_squeak_player.playing,
		"snow_scrub_playing": is_instance_valid(_snow_scrub_player) and _snow_scrub_player.playing,
		"slapback_playing": is_instance_valid(_slapback_player) and _slapback_player.playing,
		"peak_master_db": _max_peak_master_db,
		"peak_firewall_db": _max_peak_firewall_db,
		"peak_cabin_db": _max_peak_cabin_db,
		"peak_slapback_db": _max_peak_slapback_db,
	}


func play_door_clunk() -> void:
	if not _audio_active or _door_clunk_streams.is_empty():
		return
	var st: AudioStream = _door_clunk_streams[_rng.randi_range(0, _door_clunk_streams.size() - 1)]
	_play_cabin_poly(st, -3.5, _rng.randf_range(0.94, 1.06))


func play_switch_click() -> void:
	if not _audio_active or _switch_click_streams.is_empty():
		return
	var st: AudioStream = _switch_click_streams[_rng.randi_range(0, _switch_click_streams.size() - 1)]
	_play_cabin_poly(st, -5.0, _rng.randf_range(0.95, 1.06))


func play_gear_shift() -> void:
	_shift_count += 1
	if not _audio_active:
		return
	if not _gear_shift_streams.is_empty():
		var st: AudioStream = _gear_shift_streams[_rng.randi_range(0, _gear_shift_streams.size() - 1)]
		_play_cabin_poly(st, -5.0, _rng.randf_range(0.94, 1.06))
	if _shifter_clack_stream != null:
		_play_cabin_poly(_shifter_clack_stream, -4.0, _rng.randf_range(0.95, 1.06))


func play_steering_creak(intensity: float = 0.8) -> void:
	_creak_count += 1
	if not _audio_active or _steer_creak_stream == null:
		return
	var vol_db: float = lerpf(-16.0, -7.5, clampf(intensity, 0.0, 1.0))
	_play_cabin_poly(_steer_creak_stream, vol_db, _rng.randf_range(0.90, 1.12))


func play_suspension_bump(intensity: float = 0.8, with_rattle: bool = true) -> void:
	_bump_count += 1
	if not _audio_active:
		return
	var g: float = clampf(intensity, 0.15, 1.0)
	if _susp_bump_stream != null:
		_play_cabin_poly(_susp_bump_stream, lerpf(-12.0, -2.5, g), _rng.randf_range(0.90, 1.08))
	if with_rattle and _dash_rattle_stream != null:
		_play_cabin_poly(_dash_rattle_stream, lerpf(-18.0, -8.0, g), _rng.randf_range(0.94, 1.10))


func play_boost_ignite() -> void:
	if not _audio_active:
		return
	_play_cabin_poly(_boost_ignite_stream, -4.0, _rng.randf_range(0.95, 1.06))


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
