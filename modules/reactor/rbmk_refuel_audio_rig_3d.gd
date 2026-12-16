class_name RBMKRefuelAudioRig3D
extends Node3D

## Spatialized 3D Industrial Foley & Radiation Telemetry Rig for RBMK-1000 Refueling.
## Uses bone-dry 48 kHz 16-bit mono Freesound CC0 WAVs anchored to physical 3D moving
## crane, snout, channel bore, booth console, floor tools, dolly wheels, 3-layer boiling
## spent-fuel pool, and camera-tracked Poisson Geiger-Muller emitters.

const BUS_REACTOR_HALL: StringName = &"ReactorHallReverb"
const BUS_REACTOR_MACHINERY: StringName = &"ReactorMachinery"
const BUS_POOL_ACOUSTICS: StringName = &"PoolAcoustics"

const PATH_BRIDGE_RUMBLE: String = "res://assets/audio/reactor/rzm_gantry_heavy_rumble_loop.wav"
const PATH_TROLLEY_MOTOR: String = "res://assets/audio/reactor/rzm_trolley_motor_loop.wav"
const PATH_WINCH_GROAN: String = "res://assets/audio/reactor/rzm_winch_groan_loop.wav"
const PATH_SNOUT_DRIVE: String = "res://assets/audio/reactor/rzm_snout_drive_loop.wav"
const PATH_ROD_CHANNEL_SLIDE: String = "res://assets/audio/reactor/rod_channel_slide_loop.wav"
const PATH_PRESSURE_EQ_PUMP: String = "res://assets/audio/reactor/pressure_eq_pump_loop.wav"
const PATH_SNOUT_HISS: String = "res://assets/audio/reactor/snout_70bar_seal_hiss.wav"
const PATH_DOLLY_WHEELS_ROLL: String = "res://assets/audio/reactor/dolly_wheels_roll_loop.wav"
const PATH_POOL_BOILING_WATER: String = "res://assets/audio/reactor/pool_boiling_water_loop.wav"
const PATH_POOL_UNDERWATER_BUBBLES: String = "res://assets/audio/reactor/pool_underwater_bubbles_loop.wav"
const PATH_POOL_STEAM_BOIL: String = "res://assets/audio/reactor/pool_steam_boil_loop.wav"

const PATHS_CONTACTOR: Array[String] = [
	"res://assets/audio/reactor/rzm_contactor_clack_v01.wav",
	"res://assets/audio/reactor/rzm_contactor_clack_v02.wav",
	"res://assets/audio/reactor/rzm_contactor_clack_v03.wav",
]
const PATHS_BRAKE_CLUNK: Array[String] = [
	"res://assets/audio/reactor/rzm_brake_clunk_v1.wav",
	"res://assets/audio/reactor/rzm_brake_clunk_v2.wav",
]
const PATHS_CLAMP_LOCK_BOLTS: Array[String] = [
	"res://assets/audio/reactor/rzm_clamp_lock_bolts_v1.wav",
	"res://assets/audio/reactor/rzm_clamp_lock_bolts_v2.wav",
]
const PATHS_RAIL_BUMPER: Array[String] = [
	"res://assets/audio/reactor/rzm_rail_bumper_v1.wav",
	"res://assets/audio/reactor/rzm_rail_bumper_v2.wav",
]
const PATHS_ALIGN_LOCK_BEEP: Array[String] = [
	"res://assets/audio/reactor/rzm_align_lock_beep_v1.wav",
	"res://assets/audio/reactor/rzm_align_lock_beep_v2.wav",
]
const PATHS_PRESSURE_EQ_READY: Array[String] = [
	"res://assets/audio/reactor/rzm_pressure_eq_ready_v1.wav",
	"res://assets/audio/reactor/rzm_pressure_eq_ready_v2.wav",
]
const PATHS_GEIGER: Array[String] = [
	"res://assets/audio/reactor/geiger_click_v01.wav",
	"res://assets/audio/reactor/geiger_click_v02.wav",
	"res://assets/audio/reactor/geiger_click_v03.wav",
	"res://assets/audio/reactor/geiger_click_v04.wav",
]
const PATHS_POOL_PLUNGE: Array[String] = [
	"res://assets/audio/reactor/pool_quench_plunge_v01.wav",
	"res://assets/audio/reactor/pool_quench_plunge_v02.wav",
]
const PATHS_ROD_GRAPPLE_LATCH: Array[String] = [
	"res://assets/audio/reactor/rod_grapple_latch_v01.wav",
	"res://assets/audio/reactor/rod_grapple_latch_v02.wav",
]
const PATHS_ROD_SEAT_THUMP: Array[String] = [
	"res://assets/audio/reactor/rod_seat_thump_v01.wav",
	"res://assets/audio/reactor/rod_seat_thump_v02.wav",
]
const PATHS_DRUM_REVOLVE_GRIND: Array[String] = [
	"res://assets/audio/reactor/drum_revolve_grind_v1.wav",
	"res://assets/audio/reactor/drum_revolve_grind_v2.wav",
]
const PATHS_SNOUT_CLAMP_SLAM: Array[String] = [
	"res://assets/audio/reactor/snout_hydraulic_clamp_v1.wav",
	"res://assets/audio/reactor/snout_hydraulic_clamp_v2.wav",
	"res://assets/audio/reactor/snout_clamp_slam_v01.wav",
	"res://assets/audio/reactor/snout_clamp_slam_v02.wav",
]
const PATHS_PRESSURE_VENT_BLAST: Array[String] = [
	"res://assets/audio/reactor/pressure_vent_blast_v01.wav",
	"res://assets/audio/reactor/pressure_vent_blast_v02.wav",
]
const PATHS_BOOTH_BUTTON: Array[String] = [
	"res://assets/audio/reactor/booth_button_press_v01.wav",
	"res://assets/audio/reactor/booth_button_press_v02.wav",
	"res://assets/audio/reactor/booth_button_press_v03.wav",
]
const PATHS_BOOTH_LEVER: Array[String] = [
	"res://assets/audio/reactor/spaker_lever_detent_v1.wav",
	"res://assets/audio/reactor/spaker_lever_detent_v2.wav",
	"res://assets/audio/reactor/spaker_lever_detent_v3.wav",
]
const PATHS_BOOTH_BUZZ: Array[String] = [
	"res://assets/audio/reactor/booth_interlock_buzz_v01.wav",
	"res://assets/audio/reactor/booth_interlock_buzz_v02.wav",
]
const PATHS_WRENCH_PICKUP: Array[String] = [
	"res://assets/audio/reactor/wrench_metal_pickup_v01.wav",
	"res://assets/audio/reactor/wrench_metal_pickup_v02.wav",
]
const PATHS_WRENCH_RATCHET: Array[String] = [
	"res://assets/audio/reactor/wrench_bayonet_ratchet_v01.wav",
	"res://assets/audio/reactor/wrench_bayonet_ratchet_v02.wav",
	"res://assets/audio/reactor/wrench_bayonet_ratchet_v03.wav",
]
const PATHS_PLUG_LIFT: Array[String] = [
	"res://assets/audio/reactor/plug_iron_lift_v01.wav",
	"res://assets/audio/reactor/plug_iron_lift_v02.wav",
]

const BOOTH_CONSOLE_WORLD: Vector3 = Vector3(-10.35, 5.55, -54.5 + RBMKRefuelState.HALL_Z_SHIFT)
const CRANE_MOTION_SPEED_THRESHOLD: float = 0.04
const DOLLY_MOTION_SPEED_THRESHOLD: float = 0.04
const POOL_SURFACE_ENTRY_HOIST: float = 0.56

var _state: RBMKRefuelState = null
var _gantry: Node3D = null
var _pool_root: Node3D = null
var _floor_prep: Node3D = null
var _spent_fuel_rig: RBMKSpentFuelRig3D = null
var _operator_player: CharacterBody3D = null

var _bridge_marker: Marker3D = null
var _bridge_player: AudioStreamPlayer3D = null
var _trolley_marker: Marker3D = null
var _trolley_player: AudioStreamPlayer3D = null
var _winch_marker: Marker3D = null
var _winch_player: AudioStreamPlayer3D = null
var _snout_drive_marker: Marker3D = null
var _snout_drive_player: AudioStreamPlayer3D = null
var _rod_slide_marker: Marker3D = null
var _rod_slide_player: AudioStreamPlayer3D = null
var _eq_marker: Marker3D = null
var _eq_player: AudioStreamPlayer3D = null
var _contactor_marker: Marker3D = null
var _contactor_player: AudioStreamPlayer3D = null
var _contactor_poly: AudioStreamPolyphonic = null
var _booth_marker: Marker3D = null
var _booth_player: AudioStreamPlayer3D = null
var _booth_poly: AudioStreamPolyphonic = null
var _snout_marker: Marker3D = null
var _snout_player: AudioStreamPlayer3D = null
var _snout_poly: AudioStreamPolyphonic = null
var _op_event_marker: Marker3D = null
var _op_event_player: AudioStreamPlayer3D = null
var _op_event_poly: AudioStreamPolyphonic = null
var _floor_tool_marker: Marker3D = null
var _floor_tool_player: AudioStreamPlayer3D = null
var _floor_tool_poly: AudioStreamPolyphonic = null
var _dolly_wheels_marker: Marker3D = null
var _dolly_wheels_player: AudioStreamPlayer3D = null
var _pool_marker: Marker3D = null
var _pool_player: AudioStreamPlayer3D = null
var _pool_poly: AudioStreamPolyphonic = null
var _pool_boiling_marker: Marker3D = null
var _pool_boiling_player: AudioStreamPlayer3D = null
var _pool_bubbles_marker: Marker3D = null
var _pool_bubbles_player: AudioStreamPlayer3D = null
var _pool_steam_marker: Marker3D = null
var _pool_steam_player: AudioStreamPlayer3D = null
var _geiger_marker: Marker3D = null
var _geiger_player: AudioStreamPlayer3D = null
var _geiger_poly: AudioStreamPolyphonic = null

var _stream_bridge_rumble: AudioStream = null
var _stream_trolley_motor: AudioStream = null
var _stream_winch_groan: AudioStream = null
var _stream_snout_drive: AudioStream = null
var _stream_rod_channel_slide: AudioStream = null
var _stream_eq_pump: AudioStream = null
var _stream_snout_hiss: AudioStream = null
var _stream_dolly_wheels_roll: AudioStream = null
var _stream_pool_boiling_water: AudioStream = null
var _stream_pool_underwater_bubbles: AudioStream = null
var _stream_pool_steam_boil: AudioStream = null

var _contactor_variants: Array[AudioStream] = []
var _brake_clunk_variants: Array[AudioStream] = []
var _clamp_lock_bolts_variants: Array[AudioStream] = []
var _rail_bumper_variants: Array[AudioStream] = []
var _align_lock_beep_variants: Array[AudioStream] = []
var _pressure_eq_ready_variants: Array[AudioStream] = []
var _geiger_variants: Array[AudioStream] = []
var _pool_plunge_variants: Array[AudioStream] = []
var _rod_grapple_variants: Array[AudioStream] = []
var _rod_seat_variants: Array[AudioStream] = []
var _drum_grind_variants: Array[AudioStream] = []
var _snout_slam_variants: Array[AudioStream] = []
var _pressure_vent_variants: Array[AudioStream] = []
var _booth_button_variants: Array[AudioStream] = []
var _booth_lever_variants: Array[AudioStream] = []
var _booth_buzz_variants: Array[AudioStream] = []
var _wrench_pickup_variants: Array[AudioStream] = []
var _wrench_ratchet_variants: Array[AudioStream] = []
var _plug_lift_variants: Array[AudioStream] = []

var _prev_crane_pos: Vector2 = Vector2.ZERO
var _prev_dolly_pos: Vector3 = Vector3.ZERO
var _prev_hoist_norm: float = 0.0
var _prev_snout_seal: float = 0.0
var _prev_snout_seal_proc: float = 0.0
var _prev_seal_pressure_bar: float = 0.0
var _prev_plug_reinstalled: bool = false
var _prev_plug_relocked: bool = false
var _crane_moving: bool = false
var _snout_hiss_armed_clamp: bool = true
var _snout_hiss_armed_unclamp: bool = false
var _vent_hiss_armed: bool = false
var _pressure_equalizing_active: bool = false
var _pool_plunge_fired: bool = false
var _floor_plug_sfx_guard_timer: float = 0.0
var _bridge_speed_raw: float = 0.0
var _trolley_speed_raw: float = 0.0
var _hoist_speed_raw: float = 0.0
var _has_gantry_motion_signal: bool = false
var _crane_speed_smoothed: float = 0.0
var _bridge_speed_smoothed: float = 0.0
var _trolley_speed_smoothed: float = 0.0
var _hoist_speed_smoothed: float = 0.0
var _snout_vel_smoothed: float = 0.0
var _snout_drive_fade: float = 0.0
var _dolly_speed_smoothed: float = 0.0
var _rod_slide_fade: float = 0.0
var _pending_clamp_bolts_timer: float = -1.0
var _pending_clamp_bolts_pos: Vector3 = Vector3.ZERO
var _prev_target_aligned: bool = false
var _prev_target_kind: String = "core"
var _anim_clock: float = 0.0
var _last_variant_idx: Dictionary = {}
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
	_operator_player = null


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
		if _state.plug_carried_changed.is_connected(_on_plug_carried_changed):
			_state.plug_carried_changed.disconnect(_on_plug_carried_changed)
	if is_instance_valid(_gantry):
		if _gantry.has_signal("gantry_motion_changed") and _gantry.is_connected("gantry_motion_changed", _on_gantry_motion_changed):
			_gantry.disconnect("gantry_motion_changed", _on_gantry_motion_changed)
		if _gantry.has_signal("crane_brake_engaged") and _gantry.is_connected("crane_brake_engaged", _on_crane_brake_engaged):
			_gantry.disconnect("crane_brake_engaged", _on_crane_brake_engaged)
		if _gantry.has_signal("pressure_equalizing_changed") and _gantry.is_connected("pressure_equalizing_changed", _on_pressure_equalizing_changed):
			_gantry.disconnect("pressure_equalizing_changed", _on_pressure_equalizing_changed)
		if _gantry.has_signal("drum_index_clanked") and _gantry.is_connected("drum_index_clanked", _on_drum_index_clanked):
			_gantry.disconnect("drum_index_clanked", _on_drum_index_clanked)
		if _gantry.has_signal("op_cycle_event") and _gantry.is_connected("op_cycle_event", _on_op_cycle_event):
			_gantry.disconnect("op_cycle_event", _on_op_cycle_event)
	if is_instance_valid(_floor_prep):
		if _floor_prep.has_signal("wrench_equipped") and _floor_prep.is_connected("wrench_equipped", _on_wrench_equipped):
			_floor_prep.disconnect("wrench_equipped", _on_wrench_equipped)
		if _floor_prep.has_signal("wrench_slotted") and _floor_prep.is_connected("wrench_slotted", _on_wrench_slotted):
			_floor_prep.disconnect("wrench_slotted", _on_wrench_slotted)
		if _floor_prep.has_signal("bayonet_detent_clicked") and _floor_prep.is_connected("bayonet_detent_clicked", _on_bayonet_detent_clicked):
			_floor_prep.disconnect("bayonet_detent_clicked", _on_bayonet_detent_clicked)
		if _floor_prep.has_signal("plug_unlocked") and _floor_prep.is_connected("plug_unlocked", _on_plug_unlocked):
			_floor_prep.disconnect("plug_unlocked", _on_plug_unlocked)
		if _floor_prep.has_signal("plug_hoisted_to_dolly") and _floor_prep.is_connected("plug_hoisted_to_dolly", _on_plug_hoisted_to_dolly):
			_floor_prep.disconnect("plug_hoisted_to_dolly", _on_plug_hoisted_to_dolly)
		if _floor_prep.has_signal("floor_tool_clanked") and _floor_prep.is_connected("floor_tool_clanked", _on_floor_tool_clank):
			_floor_prep.disconnect("floor_tool_clanked", _on_floor_tool_clank)


func _stop_and_clear_audio() -> void:
	var players: Array[AudioStreamPlayer3D] = [
		_bridge_player,
		_trolley_player,
		_winch_player,
		_snout_drive_player,
		_rod_slide_player,
		_eq_player,
		_contactor_player,
		_booth_player,
		_snout_player,
		_op_event_player,
		_floor_tool_player,
		_dolly_wheels_player,
		_pool_player,
		_pool_boiling_player,
		_pool_bubbles_player,
		_pool_steam_player,
		_geiger_player,
	]
	for p: AudioStreamPlayer3D in players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null

	_bridge_player = null
	_trolley_player = null
	_winch_player = null
	_snout_drive_player = null
	_rod_slide_player = null
	_eq_player = null
	_contactor_player = null
	_booth_player = null
	_snout_player = null
	_op_event_player = null
	_floor_tool_player = null
	_dolly_wheels_player = null
	_pool_player = null
	_pool_boiling_player = null
	_pool_bubbles_player = null
	_pool_steam_player = null
	_geiger_player = null

	_bridge_marker = null
	_trolley_marker = null
	_winch_marker = null
	_snout_drive_marker = null
	_rod_slide_marker = null
	_eq_marker = null
	_contactor_marker = null
	_booth_marker = null
	_snout_marker = null
	_op_event_marker = null
	_floor_tool_marker = null
	_dolly_wheels_marker = null
	_pool_marker = null
	_pool_boiling_marker = null
	_pool_bubbles_marker = null
	_pool_steam_marker = null
	_geiger_marker = null

	_contactor_poly = null
	_booth_poly = null
	_snout_poly = null
	_op_event_poly = null
	_floor_tool_poly = null
	_pool_poly = null
	_geiger_poly = null

	_stream_bridge_rumble = null
	_stream_trolley_motor = null
	_stream_winch_groan = null
	_stream_snout_drive = null
	_stream_rod_channel_slide = null
	_stream_eq_pump = null
	_stream_snout_hiss = null
	_stream_dolly_wheels_roll = null
	_stream_pool_boiling_water = null
	_stream_pool_underwater_bubbles = null
	_stream_pool_steam_boil = null

	_contactor_variants.clear()
	_brake_clunk_variants.clear()
	_clamp_lock_bolts_variants.clear()
	_rail_bumper_variants.clear()
	_align_lock_beep_variants.clear()
	_pressure_eq_ready_variants.clear()
	_geiger_variants.clear()
	_pool_plunge_variants.clear()
	_rod_grapple_variants.clear()
	_rod_seat_variants.clear()
	_drum_grind_variants.clear()
	_snout_slam_variants.clear()
	_pressure_vent_variants.clear()
	_booth_button_variants.clear()
	_booth_lever_variants.clear()
	_booth_buzz_variants.clear()
	_wrench_pickup_variants.clear()
	_wrench_ratchet_variants.clear()
	_plug_lift_variants.clear()
	_last_variant_idx.clear()

	_operator_player = null
	_pressure_equalizing_active = false
	_pool_plunge_fired = false
	_floor_plug_sfx_guard_timer = 0.0
	_rod_slide_fade = 0.0
	_snout_drive_fade = 0.0
	_bridge_speed_raw = 0.0
	_trolley_speed_raw = 0.0
	_hoist_speed_raw = 0.0
	_has_gantry_motion_signal = false
	_bridge_speed_smoothed = 0.0
	_trolley_speed_smoothed = 0.0
	_crane_speed_smoothed = 0.0
	_hoist_speed_smoothed = 0.0
	_snout_vel_smoothed = 0.0
	_pending_clamp_bolts_timer = -1.0
	_crane_moving = false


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
		_prev_snout_seal_proc = _state.snout_seal
		_prev_seal_pressure_bar = _state.seal_pressure_bar
		_prev_plug_reinstalled = _state.plug_reinstalled
		_prev_plug_relocked = _state.plug_relocked
		_snout_hiss_armed_clamp = _state.snout_seal < 0.25
		_snout_hiss_armed_unclamp = _state.snout_seal > 0.75
		_vent_hiss_armed = _state.seal_pressure_bar >= 60.0
		_pool_plunge_fired = _state.rod_submerged
		_prev_target_kind = _state.get_active_target_kind()
		_prev_target_aligned = _is_current_target_aligned(_state)
		_state.stage_changed.connect(_on_stage_changed)
		_state.crane_pose_changed.connect(_on_crane_pose_changed)
		_state.seal_pressure_changed.connect(_on_seal_pressure_changed)
		_state.interlock_fault.connect(_on_interlock_fault)
		_state.rod_submerged_completed.connect(_on_rod_submerged_completed)
		_state.plug_carried_changed.connect(_on_plug_carried_changed)

	if is_instance_valid(_gantry):
		if _gantry.has_signal("gantry_motion_changed") and not _gantry.is_connected("gantry_motion_changed", _on_gantry_motion_changed):
			_gantry.connect("gantry_motion_changed", _on_gantry_motion_changed)
		if _gantry.has_signal("crane_brake_engaged") and not _gantry.is_connected("crane_brake_engaged", _on_crane_brake_engaged):
			_gantry.connect("crane_brake_engaged", _on_crane_brake_engaged)
		if _gantry.has_signal("pressure_equalizing_changed") and not _gantry.is_connected("pressure_equalizing_changed", _on_pressure_equalizing_changed):
			_gantry.connect("pressure_equalizing_changed", _on_pressure_equalizing_changed)
		if _gantry.has_signal("drum_index_clanked") and not _gantry.is_connected("drum_index_clanked", _on_drum_index_clanked):
			_gantry.connect("drum_index_clanked", _on_drum_index_clanked)
		if _gantry.has_signal("op_cycle_event") and not _gantry.is_connected("op_cycle_event", _on_op_cycle_event):
			_gantry.connect("op_cycle_event", _on_op_cycle_event)

	if is_instance_valid(_floor_prep):
		connect_floor_prep(_floor_prep)

	_prev_dolly_pos = _get_dolly_world_pos()
	_update_geiger_marker_pos()


func connect_floor_prep(p_floor_prep: Node3D) -> void:
	_floor_prep = p_floor_prep
	if not is_instance_valid(_floor_prep):
		return
	if _floor_prep.has_signal("wrench_equipped") and not _floor_prep.is_connected("wrench_equipped", _on_wrench_equipped):
		_floor_prep.connect("wrench_equipped", _on_wrench_equipped)
	if _floor_prep.has_signal("wrench_slotted") and not _floor_prep.is_connected("wrench_slotted", _on_wrench_slotted):
		_floor_prep.connect("wrench_slotted", _on_wrench_slotted)
	if _floor_prep.has_signal("bayonet_detent_clicked") and not _floor_prep.is_connected("bayonet_detent_clicked", _on_bayonet_detent_clicked):
		_floor_prep.connect("bayonet_detent_clicked", _on_bayonet_detent_clicked)
	if _floor_prep.has_signal("plug_unlocked") and not _floor_prep.is_connected("plug_unlocked", _on_plug_unlocked):
		_floor_prep.connect("plug_unlocked", _on_plug_unlocked)
	if _floor_prep.has_signal("plug_hoisted_to_dolly") and not _floor_prep.is_connected("plug_hoisted_to_dolly", _on_plug_hoisted_to_dolly):
		_floor_prep.connect("plug_hoisted_to_dolly", _on_plug_hoisted_to_dolly)
	if _floor_prep.has_signal("floor_tool_clanked") and not _floor_prep.is_connected("floor_tool_clanked", _on_floor_tool_clank):
		_floor_prep.connect("floor_tool_clanked", _on_floor_tool_clank)
	_prev_dolly_pos = _get_dolly_world_pos()


func _load_audio_streams() -> void:
	_stream_bridge_rumble = _load_loop_wav(PATH_BRIDGE_RUMBLE)
	_stream_trolley_motor = _load_loop_wav(PATH_TROLLEY_MOTOR)
	_stream_winch_groan = _load_loop_wav(PATH_WINCH_GROAN)
	_stream_snout_drive = _load_loop_wav(PATH_SNOUT_DRIVE)
	_stream_rod_channel_slide = _load_loop_wav(PATH_ROD_CHANNEL_SLIDE)
	_stream_eq_pump = _load_loop_wav(PATH_PRESSURE_EQ_PUMP)
	_stream_snout_hiss = _load_oneshot_wav(PATH_SNOUT_HISS)
	_stream_dolly_wheels_roll = _load_loop_wav(PATH_DOLLY_WHEELS_ROLL)
	_stream_pool_boiling_water = _load_loop_wav(PATH_POOL_BOILING_WATER)
	_stream_pool_underwater_bubbles = _load_loop_wav(PATH_POOL_UNDERWATER_BUBBLES)
	_stream_pool_steam_boil = _load_loop_wav(PATH_POOL_STEAM_BOIL)

	_contactor_variants = _load_variant_list(PATHS_CONTACTOR)
	_brake_clunk_variants = _load_variant_list(PATHS_BRAKE_CLUNK)
	_clamp_lock_bolts_variants = _load_variant_list(PATHS_CLAMP_LOCK_BOLTS)
	_rail_bumper_variants = _load_variant_list(PATHS_RAIL_BUMPER)
	_align_lock_beep_variants = _load_variant_list(PATHS_ALIGN_LOCK_BEEP)
	_pressure_eq_ready_variants = _load_variant_list(PATHS_PRESSURE_EQ_READY)
	_geiger_variants = _load_variant_list(PATHS_GEIGER)
	_pool_plunge_variants = _load_variant_list(PATHS_POOL_PLUNGE)
	_rod_grapple_variants = _load_variant_list(PATHS_ROD_GRAPPLE_LATCH)
	_rod_seat_variants = _load_variant_list(PATHS_ROD_SEAT_THUMP)
	_drum_grind_variants = _load_variant_list(PATHS_DRUM_REVOLVE_GRIND)
	_snout_slam_variants = _load_variant_list(PATHS_SNOUT_CLAMP_SLAM)
	_pressure_vent_variants = _load_variant_list(PATHS_PRESSURE_VENT_BLAST)
	_booth_button_variants = _load_variant_list(PATHS_BOOTH_BUTTON)
	_booth_lever_variants = _load_variant_list(PATHS_BOOTH_LEVER)
	_booth_buzz_variants = _load_variant_list(PATHS_BOOTH_BUZZ)
	_wrench_pickup_variants = _load_variant_list(PATHS_WRENCH_PICKUP)
	_wrench_ratchet_variants = _load_variant_list(PATHS_WRENCH_RATCHET)
	_plug_lift_variants = _load_variant_list(PATHS_PLUG_LIFT)


func _load_oneshot_wav(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as AudioStream


func _load_loop_wav(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var stream: AudioStream = load(path) as AudioStream
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream


func _load_variant_list(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		var s: AudioStream = _load_oneshot_wav(p)
		if s != null:
			out.append(s)
	return out


func _resolve_bus(preferred: StringName = BUS_REACTOR_MACHINERY) -> StringName:
	if AudioServer.get_bus_index(preferred) != -1:
		return preferred
	if AudioServer.get_bus_index(BUS_REACTOR_HALL) != -1:
		return BUS_REACTOR_HALL
	if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL) != -1:
		return TurbineHallAudioRig3D.BUS_TURBINE_HALL
	return &"Master"


func _to_rig_local(world_pos: Vector3) -> Vector3:
	if is_inside_tree():
		return to_local(world_pos)
	return world_pos - Vector3(0.0, 0.0, RBMKRefuelState.HALL_Z_SHIFT)


func _create_spatial_player(
	anchor_name: String,
	pos: Vector3,
	stream: AudioStream,
	vol_db: float,
	unit_size: float,
	max_dist: float,
	preferred_bus: StringName = BUS_REACTOR_MACHINERY
) -> Array:
	var marker: Marker3D = Marker3D.new()
	marker.name = anchor_name
	marker.position = _to_rig_local(pos)
	add_child(marker)

	var player: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	player.name = "%s_Player" % anchor_name
	player.stream = stream
	player.bus = _resolve_bus(preferred_bus)
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	player.unit_size = unit_size
	player.max_distance = max_dist
	player.volume_db = vol_db
	player.autoplay = false
	marker.add_child(player)
	return [marker, player]


func _build_spatial_emitters() -> void:
	var init_x: float = _state.crane_world_x if _state != null else 0.0
	var init_z: float = _state.crane_world_z if _state != null else (-56.50 + RBMKRefuelState.HALL_Z_SHIFT)
	var playback_ok: bool = TurbineHallAudioRig3D.is_audio_playback_supported()

	var b_pair: Array = _create_spatial_player(
		"RZMBridgeRumbleAnchor",
		Vector3(init_x, 9.8, init_z),
		_stream_bridge_rumble,
		-60.0,
		11.5,
		52.0,
		BUS_REACTOR_MACHINERY
	)
	_bridge_marker = b_pair[0] as Marker3D
	_bridge_player = b_pair[1] as AudioStreamPlayer3D
	if playback_ok and _stream_bridge_rumble != null:
		_bridge_player.play()

	var tm_pair: Array = _create_spatial_player(
		"RZMTrolleyMotorAnchor",
		Vector3(init_x, 10.2, init_z),
		_stream_trolley_motor,
		-60.0,
		10.5,
		48.0,
		BUS_REACTOR_MACHINERY
	)
	_trolley_marker = tm_pair[0] as Marker3D
	_trolley_player = tm_pair[1] as AudioStreamPlayer3D
	if playback_ok and _stream_trolley_motor != null:
		_trolley_player.play()

	var w_pair: Array = _create_spatial_player(
		"RZMWinchGroanAnchor",
		Vector3(init_x, 11.8, init_z),
		_stream_winch_groan,
		-60.0,
		10.5,
		48.0,
		BUS_REACTOR_MACHINERY
	)
	_winch_marker = w_pair[0] as Marker3D
	_winch_player = w_pair[1] as AudioStreamPlayer3D
	if playback_ok and _stream_winch_groan != null:
		_winch_player.play()

	var sd_pair: Array = _create_spatial_player(
		"RZMSnoutDriveAnchor",
		Vector3(init_x, 3.0, init_z),
		_stream_snout_drive,
		-60.0,
		10.0,
		46.0,
		BUS_REACTOR_MACHINERY
	)
	_snout_drive_marker = sd_pair[0] as Marker3D
	_snout_drive_player = sd_pair[1] as AudioStreamPlayer3D
	if playback_ok and _stream_snout_drive != null:
		_snout_drive_player.play()

	var rs_pair: Array = _create_spatial_player(
		"RodChannelSlideAnchor",
		Vector3(init_x, 2.2, init_z),
		_stream_rod_channel_slide,
		-60.0,
		9.5,
		44.0,
		BUS_REACTOR_MACHINERY
	)
	_rod_slide_marker = rs_pair[0] as Marker3D
	_rod_slide_player = rs_pair[1] as AudioStreamPlayer3D
	if playback_ok and _stream_rod_channel_slide != null:
		_rod_slide_player.play()

	var eq_pair: Array = _create_spatial_player(
		"RZMEqualizationPumpAnchor",
		Vector3(init_x, 2.2, init_z),
		_stream_eq_pump,
		-60.0,
		10.0,
		46.0,
		BUS_REACTOR_MACHINERY
	)
	_eq_marker = eq_pair[0] as Marker3D
	_eq_player = eq_pair[1] as AudioStreamPlayer3D
	if playback_ok and _stream_eq_pump != null:
		_eq_player.play()

	_contactor_poly = AudioStreamPolyphonic.new()
	_contactor_poly.polyphony = 8
	var c_pair: Array = _create_spatial_player(
		"RZMContactorRelayAnchor",
		Vector3(-10.8, 5.4, -54.5 + RBMKRefuelState.HALL_Z_SHIFT),
		_contactor_poly,
		-1.5,
		4.2,
		32.0,
		BUS_REACTOR_MACHINERY
	)
	_contactor_marker = c_pair[0] as Marker3D
	_contactor_player = c_pair[1] as AudioStreamPlayer3D
	if playback_ok:
		_contactor_player.play()

	_booth_poly = AudioStreamPolyphonic.new()
	_booth_poly.polyphony = 8
	var bc_pair: Array = _create_spatial_player(
		"RZMBoothConsoleAnchor",
		BOOTH_CONSOLE_WORLD,
		_booth_poly,
		0.0,
		2.4,
		18.0,
		BUS_REACTOR_MACHINERY
	)
	_booth_marker = bc_pair[0] as Marker3D
	_booth_player = bc_pair[1] as AudioStreamPlayer3D
	if playback_ok:
		_booth_player.play()

	_snout_poly = AudioStreamPolyphonic.new()
	_snout_poly.polyphony = 8
	var s_pair: Array = _create_spatial_player(
		"RZMSnoutPneumaticAnchor",
		Vector3(init_x, 1.2, init_z),
		_snout_poly,
		0.0,
		11.0,
		50.0,
		BUS_REACTOR_MACHINERY
	)
	_snout_marker = s_pair[0] as Marker3D
	_snout_player = s_pair[1] as AudioStreamPlayer3D
	if playback_ok:
		_snout_player.play()

	_op_event_poly = AudioStreamPolyphonic.new()
	_op_event_poly.polyphony = 10
	var op_pair: Array = _create_spatial_player(
		"RZMOpEventAnchor",
		Vector3(init_x, 5.75, init_z),
		_op_event_poly,
		0.0,
		11.0,
		50.0,
		BUS_REACTOR_MACHINERY
	)
	_op_event_marker = op_pair[0] as Marker3D
	_op_event_player = op_pair[1] as AudioStreamPlayer3D
	if playback_ok:
		_op_event_player.play()

	_floor_tool_poly = AudioStreamPolyphonic.new()
	_floor_tool_poly.polyphony = 8
	var ft_pair: Array = _create_spatial_player(
		"ElenaFloorToolAnchor",
		_get_floor_tool_world_pos(),
		_floor_tool_poly,
		0.0,
		3.0,
		22.0,
		BUS_REACTOR_MACHINERY
	)
	_floor_tool_marker = ft_pair[0] as Marker3D
	_floor_tool_player = ft_pair[1] as AudioStreamPlayer3D
	if playback_ok:
		_floor_tool_player.play()

	var dw_pair: Array = _create_spatial_player(
		"DollyWheelsRollAnchor",
		_get_dolly_world_pos(),
		_stream_dolly_wheels_roll,
		-60.0,
		2.6,
		18.0,
		BUS_REACTOR_MACHINERY
	)
	_dolly_wheels_marker = dw_pair[0] as Marker3D
	_dolly_wheels_player = dw_pair[1] as AudioStreamPlayer3D
	if playback_ok and _stream_dolly_wheels_roll != null:
		_dolly_wheels_player.play()

	var drop_pos: Vector3 = RBMKRefuelState.POOL_DROP_WORLD + Vector3(0.0, -0.35, 0.0)
	_pool_poly = AudioStreamPolyphonic.new()
	_pool_poly.polyphony = 4
	var p_pair: Array = _create_spatial_player(
		"PoolImmersionAnchor",
		drop_pos,
		_pool_poly,
		1.0,
		8.0,
		45.0,
		BUS_POOL_ACOUSTICS
	)
	_pool_marker = p_pair[0] as Marker3D
	_pool_player = p_pair[1] as AudioStreamPlayer3D
	if playback_ok:
		_pool_player.play()

	var pb_pair: Array = _create_spatial_player(
		"PoolBoilingWaterAnchor",
		RBMKRefuelState.POOL_DROP_WORLD + Vector3(0.0, -0.42, 0.0),
		_stream_pool_boiling_water,
		-60.0,
		7.5,
		44.0,
		BUS_POOL_ACOUSTICS
	)
	_pool_boiling_marker = pb_pair[0] as Marker3D
	_pool_boiling_player = pb_pair[1] as AudioStreamPlayer3D
	if playback_ok and _stream_pool_boiling_water != null:
		_pool_boiling_player.play()

	var pub_pair: Array = _create_spatial_player(
		"PoolUnderwaterBubblesAnchor",
		RBMKRefuelState.POOL_DROP_WORLD + Vector3(0.0, -1.55, 0.0),
		_stream_pool_underwater_bubbles,
		-60.0,
		6.5,
		38.0,
		BUS_POOL_ACOUSTICS
	)
	_pool_bubbles_marker = pub_pair[0] as Marker3D
	_pool_bubbles_player = pub_pair[1] as AudioStreamPlayer3D
	if playback_ok and _stream_pool_underwater_bubbles != null:
		_pool_bubbles_player.play()

	var psm_pair: Array = _create_spatial_player(
		"PoolSteamQuenchAnchor",
		RBMKRefuelState.POOL_DROP_WORLD + Vector3(0.0, -0.10, 0.0),
		_stream_pool_steam_boil,
		-60.0,
		6.0,
		36.0,
		BUS_POOL_ACOUSTICS
	)
	_pool_steam_marker = psm_pair[0] as Marker3D
	_pool_steam_player = psm_pair[1] as AudioStreamPlayer3D
	if playback_ok and _stream_pool_steam_boil != null:
		_pool_steam_player.play()

	_geiger_poly = AudioStreamPolyphonic.new()
	_geiger_poly.polyphony = 16
	var g_pair: Array = _create_spatial_player(
		"RefuelGeigerAnchor",
		RBMKRefuelState.CHANNEL_24_41_WORLD + Vector3(0.0, 1.2, 0.0),
		_geiger_poly,
		-6.5,
		2.5,
		18.0,
		BUS_REACTOR_HALL
	)
	_geiger_marker = g_pair[0] as Marker3D
	_geiger_player = g_pair[1] as AudioStreamPlayer3D
	if playback_ok:
		_geiger_player.play()


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _state == null or delta <= 0.0:
		return

	_anim_clock += delta
	if _floor_plug_sfx_guard_timer > 0.0:
		_floor_plug_sfx_guard_timer = maxf(0.0, _floor_plug_sfx_guard_timer - delta)

	if _pending_clamp_bolts_timer >= 0.0:
		_pending_clamp_bolts_timer -= delta
		if _pending_clamp_bolts_timer <= 0.0:
			_pending_clamp_bolts_timer = -1.0
			_play_snout_poly(&"clamp_bolts", _clamp_lock_bolts_variants, 1.0, 0.95, _pending_clamp_bolts_pos)

	_check_state_transitions()
	_check_pool_surface_plunge()

	var cur_crane_pos: Vector2 = Vector2(_state.crane_world_x, _state.crane_world_z)
	var crane_step_dist: float = cur_crane_pos.distance_to(_prev_crane_pos)
	var pos_trolley_spd: float = 0.0 if crane_step_dist > 1.25 else (absf(cur_crane_pos.x - _prev_crane_pos.x) / delta)
	var pos_bridge_spd: float = 0.0 if crane_step_dist > 1.25 else (absf(cur_crane_pos.y - _prev_crane_pos.y) / delta)
	var hoist_speed: float = maxf(absf(_hoist_speed_raw) if _has_gantry_motion_signal else 0.0, absf(_state.hoist_norm - _prev_hoist_norm) / delta)
	var raw_snout_vel: float = _gantry.get_snout_velocity() if is_instance_valid(_gantry) and _gantry.has_method("get_snout_velocity") else ((_state.snout_seal - _prev_snout_seal_proc) / delta)
	var raw_bridge_spd: float = absf(_bridge_speed_raw) if _has_gantry_motion_signal else pos_bridge_spd
	var raw_trolley_spd: float = absf(_trolley_speed_raw) if _has_gantry_motion_signal else pos_trolley_spd
	_prev_crane_pos = cur_crane_pos
	_prev_hoist_norm = _state.hoist_norm
	_prev_snout_seal_proc = _state.snout_seal

	var cur_dolly_pos: Vector3 = _get_dolly_world_pos()
	var dolly_dist: float = cur_dolly_pos.distance_to(_prev_dolly_pos)
	var dolly_speed: float = 0.0 if dolly_dist > 1.25 else (dolly_dist / delta)
	_prev_dolly_pos = cur_dolly_pos

	var smooth_step: float = clampf(delta * 9.0, 0.0, 1.0)
	_bridge_speed_smoothed = lerpf(_bridge_speed_smoothed, raw_bridge_spd, smooth_step)
	_trolley_speed_smoothed = lerpf(_trolley_speed_smoothed, raw_trolley_spd, smooth_step)
	_crane_speed_smoothed = maxf(_bridge_speed_smoothed, _trolley_speed_smoothed)
	_hoist_speed_smoothed = lerpf(_hoist_speed_smoothed, hoist_speed, smooth_step)
	_snout_vel_smoothed = lerpf(_snout_vel_smoothed, raw_snout_vel, clampf(delta * 10.0, 0.0, 1.0))
	_dolly_speed_smoothed = lerpf(_dolly_speed_smoothed, dolly_speed, clampf(delta * 10.0, 0.0, 1.0))

	var is_moving_now: bool = _crane_speed_smoothed > CRANE_MOTION_SPEED_THRESHOLD
	if is_moving_now != _crane_moving:
		_crane_moving = is_moving_now
		_play_contactor_clack(-4.0 if _crane_moving else -5.5, 1.02 if _crane_moving else 0.88)

	var cur_kind: String = _state.get_active_target_kind()
	var cur_aligned: bool = _is_current_target_aligned(_state)
	if _crane_moving and cur_kind == _prev_target_kind and cur_aligned and not _prev_target_aligned:
		_play_booth_poly(&"align_beep", _align_lock_beep_variants, -2.0, _rng.randf_range(0.98, 1.02))
	_prev_target_kind = cur_kind
	_prev_target_aligned = cur_aligned

	if is_instance_valid(_bridge_marker):
		_bridge_marker.position = _to_rig_local(Vector3(_state.crane_world_x, 9.8, _state.crane_world_z))
	if is_instance_valid(_trolley_marker):
		_trolley_marker.position = _to_rig_local(Vector3(_state.crane_world_x, 10.2, _state.crane_world_z))
	if is_instance_valid(_winch_marker):
		_winch_marker.position = _to_rig_local(Vector3(_state.crane_world_x, 11.8, _state.crane_world_z))
	if is_instance_valid(_snout_drive_marker):
		_snout_drive_marker.position = _to_rig_local(Vector3(_state.crane_world_x, lerpf(3.0, 0.7, _state.snout_seal), _state.crane_world_z))
	if is_instance_valid(_rod_slide_marker):
		_rod_slide_marker.position = _to_rig_local(Vector3(_state.crane_world_x, lerpf(4.2, 0.35, _state.hoist_norm), _state.crane_world_z))
	if is_instance_valid(_eq_marker):
		_eq_marker.position = _to_rig_local(Vector3(_state.crane_world_x, 2.2, _state.crane_world_z))
	if is_instance_valid(_snout_marker):
		_snout_marker.position = _to_rig_local(Vector3(_state.crane_world_x, lerpf(1.9, 0.35, _state.snout_seal), _state.crane_world_z))
	if is_instance_valid(_dolly_wheels_marker):
		_dolly_wheels_marker.position = _to_rig_local(cur_dolly_pos + Vector3(0.0, 0.12, 0.0))
	if is_instance_valid(_floor_tool_marker):
		_floor_tool_marker.position = _to_rig_local(_get_floor_tool_world_pos())

	_update_loop_dynamics(delta)
	var listener_pos: Vector3 = _update_geiger_marker_pos()

	if TurbineHallAudioRig3D.is_audio_playback_supported():
		_update_poisson_geiger(delta, listener_pos)


func _update_loop_dynamics(delta: float) -> void:
	var bridge_norm: float = clampf(_bridge_speed_smoothed / 1.90, 0.0, 1.0)
	if is_instance_valid(_bridge_player):
		var target_db: float = -60.0 if bridge_norm < 0.015 else lerpf(-8.0, 2.0, pow(bridge_norm, 0.65))
		_bridge_player.volume_db = target_db
		_bridge_player.pitch_scale = lerpf(0.86, 1.14, bridge_norm)

	var trolley_norm: float = clampf(_trolley_speed_smoothed / 1.70, 0.0, 1.0)
	if is_instance_valid(_trolley_player):
		var target_t_db: float = -60.0 if trolley_norm < 0.015 else lerpf(-9.0, 1.0, pow(trolley_norm, 0.65))
		_trolley_player.volume_db = target_t_db
		_trolley_player.pitch_scale = lerpf(0.88, 1.18, trolley_norm)

	if is_instance_valid(_snout_drive_player):
		var snout_spd: float = absf(_snout_vel_smoothed)
		var snout_moving: bool = snout_spd > 0.02
		var target_sd: float = 1.0 if snout_moving else 0.0
		_snout_drive_fade = move_toward(_snout_drive_fade, target_sd, delta * (8.0 if snout_moving else 6.0))
		if _snout_drive_fade > 0.01:
			var snout_norm: float = clampf(snout_spd / 0.85, 0.0, 1.0)
			var sd_gain: float = clampf(_snout_drive_fade * clampf(0.40 + snout_norm * 0.60, 0.0, 1.0), 0.0, 1.0)
			_snout_drive_player.volume_db = lerpf(-9.0, 1.0, sd_gain)
			_snout_drive_player.pitch_scale = 0.86 if _snout_vel_smoothed >= 0.0 else 1.06
		else:
			_snout_drive_player.volume_db = -60.0

	var hoist_norm_spd: float = clampf(_hoist_speed_smoothed / 0.45, 0.0, 1.0)
	var has_rod_load: bool = _state != null and (_state.grapple_extracting or _state.rod_in_cask or _state.fresh_rod_in_cask)
	if is_instance_valid(_winch_player):
		var load_bias: float = 0.14 if has_rod_load else 0.0
		var target_w_db: float = -60.0 if hoist_norm_spd < 0.02 else lerpf(-10.5, 0.5, clampf(hoist_norm_spd + load_bias, 0.0, 1.0))
		_winch_player.volume_db = target_w_db
		_winch_player.pitch_scale = lerpf(0.84, 1.24, clampf(hoist_norm_spd + load_bias * 0.5, 0.0, 1.0))

	if is_instance_valid(_rod_slide_player):
		var in_bore_site: bool = _state != null and not _state.drum_indexing and (
			_state.is_aligned_to_fresh_well() or _state.is_aligned_to_core() or _state.is_aligned_to_pool()
		)
		var rod_moving_vert: bool = hoist_norm_spd > 0.02 and in_bore_site
		var target_slide: float = 1.0 if rod_moving_vert else 0.0
		_rod_slide_fade = move_toward(_rod_slide_fade, target_slide, delta * (6.5 if rod_moving_vert else 4.5))
		if _rod_slide_fade > 0.01:
			var slide_gain: float = clampf(_rod_slide_fade * clampf(0.45 + hoist_norm_spd * 0.55, 0.0, 1.0), 0.0, 1.0)
			_rod_slide_player.volume_db = lerpf(-24.0, -1.0, slide_gain)
			_rod_slide_player.pitch_scale = lerpf(0.88, 1.14, clampf(hoist_norm_spd, 0.0, 1.0))
		else:
			_rod_slide_player.volume_db = -60.0

	if is_instance_valid(_eq_player):
		if _pressure_equalizing_active and _state != null:
			var bar_frac: float = clampf(_state.seal_pressure_bar / RBMKRefuelState.TARGET_EQUALIZED_BAR, 0.0, 1.0)
			_eq_player.volume_db = lerpf(-6.5, 1.5, bar_frac)
			_eq_player.pitch_scale = lerpf(0.80, 1.42, bar_frac)
		else:
			_eq_player.volume_db = -60.0

	if is_instance_valid(_dolly_wheels_player):
		if _dolly_speed_smoothed > DOLLY_MOTION_SPEED_THRESHOLD:
			var dolly_norm: float = clampf(_dolly_speed_smoothed / 3.2, 0.0, 1.0)
			var plug_load_db: float = 1.5 if (_state != null and _state.plug_on_dolly) else 0.0
			var plug_load_pitch: float = -0.06 if (_state != null and _state.plug_on_dolly) else 0.0
			_dolly_wheels_player.volume_db = lerpf(-22.0, -5.0, dolly_norm) + plug_load_db
			_dolly_wheels_player.pitch_scale = clampf(lerpf(0.82, 1.18, dolly_norm) + plug_load_pitch, 0.72, 1.25)
		else:
			_dolly_wheels_player.volume_db = -60.0

	_update_pool_boil_players()


func _update_pool_boil_players() -> void:
	var boil_t: float = _spent_fuel_rig.get_pool_boil_elapsed() if is_instance_valid(_spent_fuel_rig) else _anim_clock
	var cooling_down_or_done: bool = is_instance_valid(_spent_fuel_rig) and _spent_fuel_rig.get_pool_boil_elapsed() >= RBMKSpentFuelRig3D.POOL_ACTIVE_BOIL_SEC
	var entry_ramp: float = 0.0
	if (
		not cooling_down_or_done
		and _state != null
		and not _state.rod_submerged
		and _state.stage == RBMKRefuelState.Stage.POOL_TRANSIT
		and _state.is_aligned_to_pool()
		and _state.hoist_norm >= 0.54
	):
		entry_ramp = clampf((_state.hoist_norm - 0.54) / 0.36, 0.0, 1.0)

	var rig_boil: float = _spent_fuel_rig.get_pool_boil_intensity() if is_instance_valid(_spent_fuel_rig) else 0.0
	var active_boil: float = maxf(entry_ramp, rig_boil)
	var breath: float = 0.03 * sin(boil_t * 0.85) * cos(boil_t * 0.43)
	var fade_gate: float = clampf(active_boil / 0.02, 0.0, 1.0)

	if is_instance_valid(_pool_boiling_player):
		if active_boil > 0.001:
			var target_db: float = lerpf(-30.0, -1.5, active_boil) + breath * 8.0 * active_boil
			_pool_boiling_player.volume_db = lerpf(-60.0, target_db, fade_gate)
			_pool_boiling_player.pitch_scale = lerpf(0.86, 1.08, active_boil) + breath
		else:
			_pool_boiling_player.volume_db = -60.0

	if is_instance_valid(_pool_bubbles_player):
		if active_boil > 0.001:
			var target_bub_db: float = lerpf(-32.0, -3.5, active_boil)
			_pool_bubbles_player.volume_db = lerpf(-60.0, target_bub_db, fade_gate)
			_pool_bubbles_player.pitch_scale = lerpf(0.82, 1.05, active_boil) + breath * 0.8
		else:
			_pool_bubbles_player.volume_db = -60.0

	if is_instance_valid(_pool_steam_player):
		if active_boil > 0.001:
			var target_stm_db: float = lerpf(-34.0, -5.5, active_boil)
			_pool_steam_player.volume_db = lerpf(-60.0, target_stm_db, fade_gate)
			_pool_steam_player.pitch_scale = lerpf(0.88, 1.12, active_boil) + breath * 0.9
		else:
			_pool_steam_player.volume_db = -60.0


func _update_geiger_marker_pos() -> Vector3:
	var listener_pos: Vector3 = RBMKRefuelState.CHANNEL_24_41_WORLD + Vector3(0.0, 1.6, 0.0)
	var vp: Viewport = get_viewport()
	if vp != null:
		var cam: Camera3D = vp.get_camera_3d()
		if cam != null:
			listener_pos = cam.global_position

	if is_instance_valid(_geiger_marker):
		_geiger_marker.position = _to_rig_local(listener_pos)
	return listener_pos


func _update_poisson_geiger(delta: float, listener_pos: Vector3) -> void:
	if _state == null or _geiger_variants.is_empty() or not is_instance_valid(_geiger_player):
		return

	var clicks_per_sec: float = 0.0

	# 1. Open active core bore radiation proximity (extinguishes once fresh rod is seated)
	if _state.plug_removed and _state.snout_seal < 0.85 and not _state.fresh_rod_inserted and not _state.rod_submerged:
		var d_core: float = listener_pos.distance_to(_state.get_active_channel_world())
		if d_core < 7.5:
			var core_norm: float = 1.0 - (d_core / 7.5)
			clicks_per_sec += 18.0 * (core_norm * core_norm)

	# 2. Submerged rod in Spent Fuel Pool proximity (remains active near [P] Pool)
	var has_pool_rods: bool = _state.rod_submerged or (is_instance_valid(_spent_fuel_rig) and _spent_fuel_rig.get_submerged_pool_rod_count() > 0)
	if has_pool_rods:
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
		var clip: AudioStream = _pick_variant(&"geiger", _geiger_variants)
		if clip != null:
			pb.play_stream(clip, 0.0, _rng.randf_range(-4.0, 0.0), _rng.randf_range(0.94, 1.08))


func _check_pool_surface_plunge() -> void:
	if _state == null:
		return
	if _state.stage == RBMKRefuelState.Stage.PLUG_LOCKED and not _state.rod_submerged:
		_pool_plunge_fired = false
		return
	if _state.stage == RBMKRefuelState.Stage.POOL_TRANSIT and _state.is_aligned_to_pool():
		if _state.hoist_norm >= POOL_SURFACE_ENTRY_HOIST and not _pool_plunge_fired:
			_pool_plunge_fired = true
			_play_pool_quench_plunge()


func _check_state_transitions() -> void:
	if _state == null:
		return
	if _state.plug_reinstalled and not _prev_plug_reinstalled:
		_prev_plug_reinstalled = true
		_floor_plug_sfx_guard_timer = 0.08
		_play_floor_tool_sfx(&"plug_lift", _plug_lift_variants, -1.0, 0.80, _get_channel_world_pos())
	elif not _state.plug_reinstalled:
		_prev_plug_reinstalled = false

	if _state.plug_relocked and not _prev_plug_relocked:
		_prev_plug_relocked = true
		_floor_plug_sfx_guard_timer = 0.08
		_play_floor_tool_sfx(&"wrench_ratchet", _wrench_ratchet_variants, -1.5, 0.82, _get_channel_world_pos())
	elif not _state.plug_relocked:
		_prev_plug_relocked = false


func _on_stage_changed(_new_stage: RBMKRefuelState.Stage) -> void:
	_check_state_transitions()
	_check_pool_surface_plunge()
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
	_check_pool_surface_plunge()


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
	_play_contactor_clack(-2.0, 0.78)
	var drum_pos: Vector3 = Vector3(_state.crane_world_x, 14.52, _state.crane_world_z) if _state != null else Vector3(0.0, 14.52, -74.5)
	_play_op_event_sfx(&"drum_grind", _drum_grind_variants, -2.5, _rng.randf_range(0.92, 1.08), drum_pos)


func _on_op_cycle_event(event_id: String, world_pos: Vector3) -> void:
	match event_id:
		"crane_drive_start":
			_play_contactor_clack(-1.5, 1.04)
		"crane_rail_bumper":
			_play_op_event_sfx(&"rail_bumper", _rail_bumper_variants, 0.5, 0.92, world_pos)
			_trigger_player_rumble(0.65, world_pos, 0.22)
		"snout_travel_start_down":
			_play_contactor_clack(-2.0, 0.92)
			_play_snout_hiss(0.88, -1.5)
		"snout_travel_start_up":
			_play_snout_hiss(1.02, -2.0)
		"snout_stowed_stop":
			_play_snout_poly(&"rail_bumper", _rail_bumper_variants, -2.5, 1.18, world_pos)
			_play_contactor_clack(-3.0, 1.08)
		"fresh_grapple_latch":
			_play_op_event_sfx(&"rod_grapple", _rod_grapple_variants, -2.0, 1.04, world_pos)
		"fresh_cask_seated":
			_play_op_event_sfx(&"rod_seat", _rod_seat_variants, -1.5, 1.02, world_pos)
		"snout_clamped_slam":
			_play_snout_poly(&"snout_slam", _snout_slam_variants, 1.5, 0.92, world_pos)
			_pending_clamp_bolts_pos = world_pos
			_pending_clamp_bolts_timer = 0.11
			_play_snout_hiss(1.05, -1.5)
			_trigger_player_rumble(0.85, world_pos, 0.28)
		"snout_unclamped_lift":
			_play_snout_poly(&"clamp_bolts", _clamp_lock_bolts_variants, -0.5, 1.14, world_pos)
			_play_snout_poly(&"snout_slam", _snout_slam_variants, -1.5, 1.10, world_pos)
			_play_snout_hiss(0.94, -1.5)
			_trigger_player_rumble(0.45, world_pos, 0.18)
		"pressure_eq_complete":
			_play_booth_poly(&"eq_ready", _pressure_eq_ready_variants, -1.5, 1.0)
			_play_snout_poly(&"clamp_bolts", _clamp_lock_bolts_variants, -2.5, 1.20, world_pos)
		"pressure_vent_blast":
			_play_snout_poly(&"pressure_vent", _pressure_vent_variants, 2.0, 1.0, world_pos)
			_trigger_player_rumble(0.55, world_pos, 0.24)
		"spent_grapple_latch":
			_play_op_event_sfx(&"rod_grapple", _rod_grapple_variants, -1.5, 0.96, world_pos)
		"spent_extracted_cask":
			_play_op_event_sfx(&"rod_seat", _rod_seat_variants, -1.0, 0.92, world_pos)
		"drum_index_start":
			_play_op_event_sfx(&"drum_grind", _drum_grind_variants, -1.5, 0.98, world_pos)
		"drum_index_lock":
			_play_op_event_sfx(&"drum_grind", _drum_grind_variants, -2.5, 0.76, world_pos)
			_play_op_event_sfx(&"rod_seat", _rod_seat_variants, -0.5, 0.80, world_pos)
			_play_contactor_clack(-1.8, 0.68)
		"fresh_rod_seated":
			_play_op_event_sfx(&"rod_seat", _rod_seat_variants, -1.5, 0.98, world_pos)
		"pool_drop_start":
			_play_op_event_sfx(&"rod_grapple", _rod_grapple_variants, -3.0, 1.06, world_pos)
		"pool_rod_released":
			_play_op_event_sfx(&"rod_grapple", _rod_grapple_variants, -2.0, 0.92, world_pos)
			_play_op_event_sfx(&"rod_seat", _rod_seat_variants, -2.5, 0.86, world_pos)


func _on_gantry_motion_changed(bridge_vel: float, trolley_vel: float, hoist_vel: float) -> void:
	_has_gantry_motion_signal = true
	_bridge_speed_raw = absf(bridge_vel)
	_trolley_speed_raw = absf(trolley_vel)
	_hoist_speed_raw = absf(hoist_vel)


func _on_crane_brake_engaged(intensity: float, world_pos: Vector3) -> void:
	var clamped_int: float = clampf(intensity, 0.22, 1.0)
	_play_op_event_sfx(&"brake_clunk", _brake_clunk_variants, lerpf(-4.5, 1.0, clamped_int), _rng.randf_range(0.95, 1.05), world_pos)
	_play_contactor_clack(-2.5, 0.86)
	_trigger_player_rumble(clamped_int * 0.45, world_pos, 0.18)


func _is_current_target_aligned(st: RBMKRefuelState) -> bool:
	if st == null:
		return false
	match st.get_active_target_kind():
		"fresh":
			return st.is_aligned_to_fresh_well()
		"pool":
			return st.is_aligned_to_pool()
		_:
			return st.is_aligned_to_core()


func _trigger_player_rumble(intensity: float, world_pos: Vector3, duration_sec: float = 0.24) -> void:
	if Engine.is_editor_hint():
		return
	var tree: SceneTree = get_tree()
	var gs: Node = tree.root.get_node_or_null("GameState") if tree != null and tree.root != null else null
	if gs != null and bool(gs.get("qa_smoke_mode")):
		return
	if not is_instance_valid(_operator_player):
		if tree != null and tree.root != null:
			_operator_player = tree.root.find_child("OperatorPlayer", true, false) as CharacterBody3D
	if not is_instance_valid(_operator_player):
		return
	var dist: float = _operator_player.global_position.distance_to(world_pos)
	var atten: float = clampf(1.0 - dist / 28.0, 0.0, 1.0)
	var eff: float = intensity * atten
	if eff > 0.02 and _operator_player.has_method("apply_mechanical_rumble"):
		_operator_player.call("apply_mechanical_rumble", eff, duration_sec)


func _on_interlock_fault(_reason: String) -> void:
	_play_contactor_clack(-2.0, 0.82)
	_play_booth_interlock_buzz()


func _on_wrench_equipped() -> void:
	_play_floor_tool_sfx(&"wrench_pickup", _wrench_pickup_variants, -2.5, 1.04, _get_floor_tool_world_pos())


func _on_wrench_slotted() -> void:
	_play_floor_tool_sfx(&"wrench_pickup", _wrench_pickup_variants, -2.0, 0.86, _get_channel_world_pos())


func _on_bayonet_detent_clicked(deg: float) -> void:
	var pitch: float = lerpf(0.88, 1.16, clampf(deg / 90.0, 0.0, 1.0))
	_play_floor_tool_sfx(&"wrench_ratchet", _wrench_ratchet_variants, -2.2, pitch, _get_channel_world_pos())


func _on_plug_unlocked() -> void:
	_play_floor_tool_sfx(&"wrench_ratchet", _wrench_ratchet_variants, -1.5, 1.12, _get_channel_world_pos())


func _on_plug_carried_changed(carried: bool) -> void:
	if carried:
		_floor_plug_sfx_guard_timer = 0.08
		_play_floor_tool_sfx(&"plug_lift", _plug_lift_variants, -1.5, 1.02, _get_floor_tool_world_pos())


func _on_plug_hoisted_to_dolly() -> void:
	_floor_plug_sfx_guard_timer = 0.08
	_play_floor_tool_sfx(&"plug_lift", _plug_lift_variants, -1.0, 0.84, _get_dolly_world_pos())


func _on_floor_tool_clank() -> void:
	if _floor_plug_sfx_guard_timer > 0.0:
		return
	_play_floor_tool_sfx(&"wrench_pickup", _wrench_pickup_variants, -3.0, 0.92, _get_floor_tool_world_pos())


func _on_rod_submerged_completed(_channel_id: String) -> void:
	if not _pool_plunge_fired:
		_pool_plunge_fired = true
		_play_pool_quench_plunge()


func play_booth_button_press(btn_id: String) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if btn_id.contains("FAULT") or btn_id.contains("BLOCK"):
		_play_booth_interlock_buzz()
		_play_contactor_clack(-2.2, 0.80)
		return
	var vol_db: float = -3.0
	var pitch: float = 1.0
	if btn_id == "clamp_seal" or btn_id == "unclamp_raise" or btn_id == "seal":
		vol_db = -2.0
		pitch = 0.88
	elif btn_id in ["load_fresh", "extract_spent", "insert_fresh", "drop_pool", "hoist_up", "hoist_down"]:
		vol_db = -2.4
		pitch = 0.94
	else:
		pitch = _rng.randf_range(0.96, 1.06)
	_play_booth_poly(&"booth_btn", _booth_button_variants, vol_db, pitch)
	_play_contactor_clack(vol_db - 2.0, pitch)


func play_booth_button_release(btn_id: String) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if btn_id.contains("FAULT") or btn_id.contains("BLOCK"):
		return
	_play_booth_poly(&"booth_btn_rel", _booth_button_variants, -7.0, _rng.randf_range(1.14, 1.20))
	if btn_id in ["forward", "backward", "left", "right"]:
		_play_contactor_clack(-6.0, 0.84)


func play_booth_lever_detent(lever_id: String) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if lever_id.contains("FAULT") or lever_id.contains("BLOCK"):
		return
	var pitch: float = 0.94 if (lever_id == "clamp_seal" or lever_id == "unclamp_raise") else _rng.randf_range(0.95, 1.08)
	_play_booth_poly(&"booth_lever", _booth_lever_variants, -6.5, pitch)


func _play_booth_interlock_buzz() -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	_play_booth_poly(&"booth_buzz", _booth_buzz_variants, -1.5, _rng.randf_range(0.96, 1.04))


func _play_pool_quench_plunge() -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if _pool_plunge_variants.is_empty() or not is_instance_valid(_pool_player):
		return
	if not _pool_player.playing:
		_pool_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _pool_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		var clip: AudioStream = _pick_variant(&"pool_plunge", _pool_plunge_variants)
		if clip != null:
			pb.play_stream(clip, 0.0, 0.0, _rng.randf_range(0.94, 1.04))


func _play_snout_hiss(pitch: float, vol_db: float = -2.0) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if _stream_snout_hiss == null or not is_instance_valid(_snout_player):
		return
	if not _snout_player.playing:
		_snout_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _snout_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(_stream_snout_hiss, 0.0, vol_db, pitch)


func _play_snout_poly(tag: StringName, variants: Array[AudioStream], vol_db: float, pitch: float, world_pos: Vector3) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if variants.is_empty() or not is_instance_valid(_snout_player):
		return
	if is_instance_valid(_snout_marker):
		_snout_marker.position = _to_rig_local(world_pos)
	if not _snout_player.playing:
		_snout_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _snout_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		var clip: AudioStream = _pick_variant(tag, variants)
		if clip != null:
			pb.play_stream(clip, 0.0, vol_db, pitch)


func _play_op_event_sfx(tag: StringName, variants: Array[AudioStream], vol_db: float, pitch: float, world_pos: Vector3) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if variants.is_empty() or not is_instance_valid(_op_event_player):
		return
	if is_instance_valid(_op_event_marker):
		_op_event_marker.position = _to_rig_local(world_pos)
	if not _op_event_player.playing:
		_op_event_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _op_event_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		var clip: AudioStream = _pick_variant(tag, variants)
		if clip != null:
			pb.play_stream(clip, 0.0, vol_db, pitch)


func _play_floor_tool_sfx(tag: StringName, variants: Array[AudioStream], vol_db: float, pitch: float, world_pos: Vector3) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if variants.is_empty() or not is_instance_valid(_floor_tool_player):
		return
	if is_instance_valid(_floor_tool_marker):
		_floor_tool_marker.position = _to_rig_local(world_pos)
	if not _floor_tool_player.playing:
		_floor_tool_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _floor_tool_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		var clip: AudioStream = _pick_variant(tag, variants)
		if clip != null:
			pb.play_stream(clip, 0.0, vol_db, pitch)


func _play_booth_poly(tag: StringName, variants: Array[AudioStream], vol_db: float, pitch: float) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if variants.is_empty() or not is_instance_valid(_booth_player):
		return
	if not _booth_player.playing:
		_booth_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _booth_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		var clip: AudioStream = _pick_variant(tag, variants)
		if clip != null:
			pb.play_stream(clip, 0.0, vol_db, pitch)


func _play_contactor_clack(vol_db: float, pitch: float) -> void:
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if _contactor_variants.is_empty() or not is_instance_valid(_contactor_player):
		return
	if not _contactor_player.playing:
		_contactor_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _contactor_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		var clip: AudioStream = _pick_variant(&"contactor", _contactor_variants)
		if clip != null:
			pb.play_stream(clip, 0.0, vol_db, pitch)


func _pick_variant(tag: StringName, variants: Array[AudioStream]) -> AudioStream:
	if variants.is_empty():
		return null
	if variants.size() == 1:
		return variants[0]
	var prev_idx: int = int(_last_variant_idx.get(tag, -1))
	var idx: int = _rng.randi_range(0, variants.size() - 1)
	if idx == prev_idx:
		idx = (idx + 1 + _rng.randi_range(0, variants.size() - 2)) % variants.size()
	_last_variant_idx[tag] = idx
	return variants[idx]


func _get_dolly_world_pos() -> Vector3:
	if is_instance_valid(_floor_prep):
		if _floor_prep.has_method("get_dolly_world_position"):
			return _floor_prep.call("get_dolly_world_position") as Vector3
		if _floor_prep.has_method("get_dolly_node"):
			var dn: Node3D = _floor_prep.call("get_dolly_node") as Node3D
			if is_instance_valid(dn):
				return dn.global_position if dn.is_inside_tree() else dn.position
	return _get_channel_world_pos() + Vector3(1.52, -0.25, -0.78)


func _get_floor_tool_world_pos() -> Vector3:
	if is_instance_valid(_floor_prep) and _floor_prep.has_method("get_active_tool_world_position"):
		return _floor_prep.call("get_active_tool_world_position") as Vector3
	return _get_channel_world_pos()


func _get_channel_world_pos() -> Vector3:
	if _state != null:
		return _state.get_active_channel_world() + Vector3(0.0, 0.25, 0.0)
	return RBMKRefuelState.CHANNEL_24_41_WORLD + Vector3(0.0, 0.25, 0.0)
