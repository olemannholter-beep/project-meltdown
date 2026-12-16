@tool
class_name Sector84Stairwell3D
extends Node3D

## Sector 84 4-Floor Soviet Industrial Switchback Stairwell (B1 -> F1 -> F2 -> F3)
## aligned alongside Sector84Elevator3D on the East side of the facility:
##   - B1 (Y =  0.00m): North Connecting Hallway Bay 2 East Portal (Z = -37.10..-35.66)
##   - F1 (Y =  5.00m): Floor 1 Lobby Vestibule South Alcove
##   - F2 (Y = 10.00m): Floor 2 Control Room A (BShU-4) Vestibule South Alcove
##   - F3 (Y = 15.00m): Floor 3 K.O.M.R.A.D.-84 Server Room Vestibule South Alcove
##     * F3 Door is LOCKED by default and equipped with a 93-part СКД-84 Clearance Card Reader
##       ready for the future clearance card item (GameState.has_komrad_clearance_card).

const STAIR_X_MIN: float = 2.76
const STAIR_X_MAX: float = 9.06
const LANDING_WEST_X_MAX: float = 4.16
const LANDING_EAST_X_MIN: float = 7.76
const FLIGHT_RUN_X: float = 3.60
const FLIGHT_RISE_Y: float = 2.50
const STEP_COUNT: int = 12

const STAIR_Z_MIN: float = -38.18
const STAIR_Z_MAX: float = -34.58
const STAIR_Z_CENTER: float = -36.38
const FLIGHT_A_Z_MIN: float = -36.18
const FLIGHT_A_Z_MAX: float = -34.58
const FLIGHT_A_Z_CENTER: float = -35.38
const WELL_Z_MIN: float = -36.58
const WELL_Z_MAX: float = -36.18
const FLIGHT_B_Z_MIN: float = -38.18
const FLIGHT_B_Z_MAX: float = -36.58
const FLIGHT_B_Z_CENTER: float = -37.38
const FLIGHT_WIDTH: float = 1.60

const TOWER_Y_BOT: float = -0.24
const TOWER_Y_TOP: float = 18.80

const DOOR_WORLD_X: float = 2.66
const DOOR_PORTAL_Z_CENTER: float = -36.38
const DOOR_PORTAL_W: float = 1.44
const DOOR_PORTAL_H: float = 2.38
const DOOR_MAX_DEG: float = 96.0
const DOOR_DEFAULT_DEG: float = 92.0
const DOOR_DRAG_PIXELS: float = 220.0
const INTERACT_RANGE_M: float = 3.8

const ALCOVE_X_MIN: float = 0.44
const ALCOVE_X_MAX: float = 2.20
const ALCOVE_Z_MIN: float = -37.32
const ALCOVE_Z_MAX: float = -35.30
const ALCOVE_HEIGHT: float = 3.10
const VEST_DOOR_X_MIN: float = 0.54
const VEST_DOOR_X_MAX: float = 1.86

const CARD_READER_POS: Vector3 = Vector3(2.78, 16.34, -37.54)

const FLOOR_DEFS: Array[Dictionary] = [
	{"index": 0, "code": "B1", "y": 0.00, "elev": "+0.000", "label": "SUB FLOOR  •  CORRIDOR"},
	{"index": 1, "code": "F1", "y": 5.00, "elev": "+5.000", "label": "FLOOR 1  •  LOBBY"},
	{"index": 2, "code": "F2", "y": 10.00, "elev": "+10.000", "label": "FLOOR 2  •  CONTROL ROOM A"},
	{"index": 3, "code": "F3", "y": 15.00, "elev": "+15.000", "label": "FLOOR 3  •  K.O.M.R.A.D.-84"},
]

const MAT_DIR: String = "res://modules/turbine_hall/materials/"
const PATH_DOOR_FRAME_GLB: String = "res://assets/models/shared/soviet_stairwell_fire_door_frame.glb"
const PATH_DOOR_LEAF_GLB: String = "res://assets/models/shared/soviet_south_security_door_leaf.glb"
const PATH_CARD_READER_GLB: String = "res://assets/models/shared/soviet_clearance_card_reader.glb"
const PATH_CAGE_LAMP_GLB: String = "res://assets/models/shared/soviet_bulkhead_cage_lamp.glb"
const PATH_BEACON_GLB: String = "res://assets/models/shared/soviet_caged_crimson_beacon.glb"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const PATH_WEATHERED_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_GODRAY_SHADER: String = "res://modules/turbine_hall/shaders/clerestory_godray_shaft.gdshader"
const PATH_STEAM_SHADER: String = "res://modules/turbine_hall/shaders/steam_plume_soft.gdshader"
const PATH_STAIR_ROOM_TONE_SFX: String = "res://assets/audio/reactor_hall/reactor_hall_room_tone_loop.wav"
const PATH_STAIR_HUM_SFX: String = "res://assets/audio/reactor_hall/corridor_fluorescent_hum_50hz_loop.wav"
const PATH_PLATE_DIFF: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_diff_2k.png"
const PATH_PLATE_NOR: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_nor_gl_2k.png"
const PATH_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"

const PATH_DOOR_WHEEL_SFX: Array[String] = [
	"res://assets/audio/doors/blast_wheel_spin_v01.wav",
	"res://assets/audio/doors/blast_wheel_spin_v02.wav",
]
const PATH_DOOR_UNLATCH_SFX: Array[String] = [
	"res://assets/audio/doors/blast_bolt_unlatch_v01.wav",
	"res://assets/audio/doors/blast_bolt_unlatch_v02.wav",
]
const PATH_DOOR_SEAL_HISS_SFX: Array[String] = [
	"res://assets/audio/doors/blast_seal_hiss_v01.wav",
	"res://assets/audio/doors/blast_seal_hiss_v02.wav",
]
const PATH_DOOR_HINGE_LOOP_SFX: String = "res://assets/audio/doors/blast_hinge_creak_loop.wav"
const PATH_DOOR_SLAM_SFX: Array[String] = [
	"res://assets/audio/doors/blast_door_slam_v01.wav",
	"res://assets/audio/doors/blast_door_slam_v02.wav",
]
const PATH_DOOR_STOP_SFX: Array[String] = [
	"res://assets/audio/doors/blast_door_stop_v01.wav",
	"res://assets/audio/doors/blast_door_stop_v02.wav",
]
const PATH_DOOR_BLOCKED_SFX: Array[String] = [
	"res://assets/audio/doors/blast_door_blocked_v01.wav",
	"res://assets/audio/doors/blast_door_blocked_v02.wav",
]
const PATH_SFX_DENIED: String = "res://assets/audio/reactor/elevator_denied_buzz_v01.wav"
const PATH_SFX_GRANTED: String = "res://assets/audio/reactor/elevator_arrival_chime_v01.wav"

var _mat_wall_concrete: Material
var _mat_ceiling_concrete: Material
var _mat_rib_concrete: Material
var _mat_floor_wet: Material
var _mat_dado_green: Material
var _mat_stripe_ochre: Material
var _mat_armor_door: Material
var _mat_olive_door: Material
var _mat_door_trim: Material
var _mat_cast_iron: Material
var _mat_tread_plate: Material
var _mat_grate: Material
var _mat_gost_blue: Material
var _mat_alarm_red: Material
var _mat_hazard_yellow: Material
var _mat_brass: Material
var _mat_stainless: Material
var _mat_bakelite: Material
var _mat_rubber: Material
var _mat_plaque: Material
var _mat_galvanized: Material
var _mat_wire_glass: StandardMaterial3D
var _mat_lamp_bulb: StandardMaterial3D
var _mat_mercury_bulb: StandardMaterial3D
var _mat_failing_lamp_bulb: StandardMaterial3D

var _failing_light: OmniLight3D
var _failing_base_energy: float = 4.8
var _ballast_time: float = 0.0
var _shaft_godray_mat: ShaderMaterial
var _shaft_godray_mesh: MeshInstance3D
var _stair_decals: Array[Decal] = []
var _owned_textures: Array[Texture2D] = []
var _dust_particles: GPUParticles3D
var _steam_wisp_particles: GPUParticles3D
var _dust_mat: StandardMaterial3D
var _steam_wisp_mat: ShaderMaterial
var _room_tone_player: AudioStreamPlayer3D
var _ballast_hum_player: AudioStreamPlayer3D

var _reader_red_mat: StandardMaterial3D
var _reader_green_mat: StandardMaterial3D
var _reader_screen_mat: StandardMaterial3D
var _reader_screen_mesh: MeshInstance3D
var _reader_vp: SubViewport
var _reader_drawer: _CardReaderCRTDrawer
var _reader_body: StaticBody3D
var _reader_flash_timer: float = 0.0
var _reader_flash_mode: String = ""

var _f3_pilot_mat: StandardMaterial3D
var _f3_pilot_light: OmniLight3D
var _f3_lock_plaque_lbl: Label3D
var _f3_lock_plaque_sub: Label3D

var _static_body: StaticBody3D
var _proxy_count: int = 0
var _bolt_count: int = 0
var _iron_bolts: Array[Transform3D] = []
var _brass_bolts: Array[Transform3D] = []
var _facility_lights: Array[Dictionary] = []

var _doors: Array[Dictionary] = []
var _dragging_door_idx: int = -1
var _drag_screen_dir: Vector2 = Vector2.LEFT
var _drag_seal_armed: bool = true

var _door_wheel_streams: Array[AudioStream] = []
var _door_unlatch_streams: Array[AudioStream] = []
var _door_seal_streams: Array[AudioStream] = []
var _door_hinge_stream: AudioStream = null
var _door_slam_streams: Array[AudioStream] = []
var _door_stop_streams: Array[AudioStream] = []
var _door_blocked_streams: Array[AudioStream] = []
var _sfx_denied: AudioStream = null
var _sfx_granted: AudioStream = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _eng_font: SystemFont
var _kremlin_font: Font


class _CardReaderCRTDrawer extends Control:
	var _font: Font = null
	var _unlocked: bool = false
	var _flash_mode: String = ""

	func _init(p_font: Font) -> void:
		_font = p_font
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func update_state(unlocked: bool, flash_mode: String) -> void:
		_unlocked = unlocked
		_flash_mode = flash_mode
		queue_redraw()

	func _draw() -> void:
		var sz: Vector2 = size
		var is_denied: bool = (_flash_mode == "DENIED")
		var bg: Color = Color("#1b0606") if (not _unlocked or is_denied) else Color("#05160a")
		var border: Color = Color("#8f1e1a") if (not _unlocked or is_denied) else Color("#248a42")
		draw_rect(Rect2(Vector2.ZERO, sz), bg)
		draw_rect(Rect2(Vector2(3, 3), sz - Vector2(6, 6)), border, false, 2.0)
		for sy: int in range(6, int(sz.y) - 6, 4):
			draw_line(Vector2(4, float(sy)), Vector2(sz.x - 4, float(sy)), Color(0.0, 0.0, 0.0, 0.25), 1.0)

		if _font == null:
			return

		if is_denied:
			draw_string(_font, Vector2(12, 46), "ACCESS DENIED", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#ff3b30"))
			draw_string(_font, Vector2(12, 84), "CLEARANCE CARD REQ.", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#ffb000"))
		elif _unlocked:
			draw_string(_font, Vector2(12, 46), "ACCESS GRANTED", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("#33ff66"))
			draw_string(_font, Vector2(12, 84), "K.O.M.R.A.D. UNLOCKED", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#b9f7c9"))
		else:
			draw_string(_font, Vector2(12, 46), "LOCKED  •  LVL 3", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("#ff4c3b"))
			draw_string(_font, Vector2(12, 84), "INSERT CLEARANCE CARD", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#ffb000"))


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()

	_proxy_count = 0
	_bolt_count = 0
	_iron_bolts.clear()
	_brass_bolts.clear()
	_facility_lights.clear()
	_stair_decals.clear()
	_owned_textures.clear()
	_failing_light = null
	_shaft_godray_mesh = null
	_dust_particles = null
	_steam_wisp_particles = null
	_doors.clear()
	_dragging_door_idx = -1
	_reader_flash_timer = 0.0
	_reader_flash_mode = ""

	if not is_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		add_to_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES)

	_init_materials()
	_setup_static_body()
	_build_tower_shell()
	_build_flights_and_landings()
	_build_upper_alcoves()
	_build_stairwell_doors()
	_build_f3_card_reader()
	_build_signage_and_lights()
	_build_stairwell_atmosphere()
	_flush_bolts()

	var batch_excl: Array[Node] = []
	for d_entry: Dictionary in _doors:
		for k: String in ["root", "pivot", "wheel"]:
			var nd: Node = d_entry.get(k) as Node
			if is_instance_valid(nd):
				batch_excl.append(nd)
	var cr_node: Node = get_node_or_null("ClearanceCardReaderRoot")
	if is_instance_valid(cr_node):
		batch_excl.append(cr_node)
	var beacon_node: Node = get_node_or_null("F3LockPilotBeacon")
	if is_instance_valid(beacon_node):
		batch_excl.append(beacon_node)
	if is_instance_valid(_shaft_godray_mesh):
		batch_excl.append(_shaft_godray_mesh)
	if is_instance_valid(_dust_particles):
		batch_excl.append(_dust_particles)
	if is_instance_valid(_steam_wisp_particles):
		batch_excl.append(_steam_wisp_particles)
	Sector84MeshBatcher.batch_static_primitives(self, batch_excl, 16.0)
	Sector84MeshBatcher.batch_static_array_meshes(self, batch_excl, 16.0)
	Sector84MeshBatcher.apply_micro_hardware_cull_range(self, 55.0)

	if not Engine.is_editor_hint():
		_setup_audio()
		if not SignalBus.komrad_server_door_lock_changed.is_connected(_on_server_lock_changed):
			SignalBus.komrad_server_door_lock_changed.connect(_on_server_lock_changed)
	_refresh_f3_lock_visuals()


func _exit_tree() -> void:
	if not Engine.is_editor_hint() and SignalBus.komrad_server_door_lock_changed.is_connected(_on_server_lock_changed):
		SignalBus.komrad_server_door_lock_changed.disconnect(_on_server_lock_changed)

	for d_entry: Dictionary in _doors:
		_kill_door_tweens(d_entry)
		var sp: AudioStreamPlayer3D = d_entry.get("sfx_player") as AudioStreamPlayer3D
		if is_instance_valid(sp):
			sp.stop()
			sp.stream = null
		var hp: AudioStreamPlayer3D = d_entry.get("hinge_player") as AudioStreamPlayer3D
		if is_instance_valid(hp):
			hp.stop()
			hp.stream = null
		d_entry["sfx_player"] = null
		d_entry["hinge_player"] = null
	_doors.clear()
	_dragging_door_idx = -1

	_door_wheel_streams.clear()
	_door_unlatch_streams.clear()
	_door_seal_streams.clear()
	_door_hinge_stream = null
	_door_slam_streams.clear()
	_door_stop_streams.clear()
	_door_blocked_streams.clear()
	_sfx_denied = null
	_sfx_granted = null

	if is_instance_valid(_reader_screen_mesh):
		_reader_screen_mesh.material_override = null
		_reader_screen_mesh.mesh = null
	_reader_screen_mesh = null
	if _reader_screen_mat != null:
		_reader_screen_mat.albedo_texture = null
		_reader_screen_mat.emission_texture = null
	_reader_screen_mat = null
	_reader_drawer = null
	_reader_vp = null
	_reader_body = null
	_reader_red_mat = null
	_reader_green_mat = null
	_f3_pilot_mat = null
	_f3_pilot_light = null
	_f3_lock_plaque_lbl = null
	_f3_lock_plaque_sub = null

	_facility_lights.clear()
	_iron_bolts.clear()
	_brass_bolts.clear()
	_static_body = null
	_mat_wire_glass = null
	_mat_lamp_bulb = null
	_mat_mercury_bulb = null
	_mat_failing_lamp_bulb = null
	_failing_light = null
	if is_instance_valid(_room_tone_player):
		_room_tone_player.stop()
		_room_tone_player.stream = null
	_room_tone_player = null
	if is_instance_valid(_ballast_hum_player):
		_ballast_hum_player.stop()
		_ballast_hum_player.stream = null
	_ballast_hum_player = null
	if is_instance_valid(_shaft_godray_mesh):
		_shaft_godray_mesh.material_override = null
		_shaft_godray_mesh.mesh = null
	_shaft_godray_mesh = null
	_shaft_godray_mat = null
	for gp: GPUParticles3D in [_dust_particles, _steam_wisp_particles]:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.process_material = null
			gp.draw_pass_1 = null
	_dust_particles = null
	_steam_wisp_particles = null
	if _dust_mat != null:
		_dust_mat.albedo_texture = null
	_dust_mat = null
	if _steam_wisp_mat != null:
		_steam_wisp_mat.set_shader_parameter("billow_tex", null)
	_steam_wisp_mat = null
	for dc: Decal in _stair_decals:
		if is_instance_valid(dc):
			dc.texture_albedo = null
	_stair_decals.clear()
	_owned_textures.clear()
	Sector84MeshBatcher.cleanup_batches(self)


func is_dragging() -> bool:
	return _dragging_door_idx >= 0


func cancel_drag() -> void:
	if _dragging_door_idx >= 0:
		_end_door_drag()


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_bolt_instance_count() -> int:
	return _bolt_count


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func is_door_locked(idx: int) -> bool:
	return idx == 3 and not GameState.komrad_server_door_unlocked


func get_door_open_frac(idx: int) -> float:
	if idx < 0 or idx >= _doors.size():
		return 0.0
	var pivot: Node3D = _doors[idx].get("pivot") as Node3D
	if is_instance_valid(pivot):
		return clampf(absf(pivot.rotation_degrees.y) / DOOR_MAX_DEG, 0.0, 1.0)
	return float(_doors[idx].get("open_frac", 0.0))


func set_door_open_immediate(idx: int, open_frac: float) -> void:
	if idx < 0 or idx >= _doors.size():
		return
	var entry: Dictionary = _doors[idx]
	_kill_door_tweens(entry)
	var frac: float = clampf(open_frac, 0.0, 1.0)
	if is_door_locked(idx):
		frac = 0.0
	var deg: float = lerpf(0.0, DOOR_MAX_DEG, frac)
	entry["swing_sign"] = 1.0
	entry["wants_solid"] = false
	_set_door_leaf_solid(entry, true)
	var pivot: Node3D = entry.get("pivot") as Node3D
	var wheel: Node3D = entry.get("wheel") as Node3D
	if is_instance_valid(pivot):
		pivot.rotation_degrees.y = deg
	if is_instance_valid(wheel):
		wheel.rotation_degrees.z = 210.0 * clampf(frac / 0.14, 0.0, 1.0) if frac > 0.01 else 0.0
	entry["open_frac"] = frac
	entry["prev_rot_deg"] = deg
	entry["ang_vel_smoothed"] = 0.0
	entry["auto_armed"] = false
	entry["passed_through"] = false
	entry["auto_timer"] = 0.0
	var hp: AudioStreamPlayer3D = entry.get("hinge_player") as AudioStreamPlayer3D
	if is_instance_valid(hp):
		hp.volume_db = -60.0
		if hp.playing:
			hp.stop()


func toggle_door(idx: int) -> bool:
	if idx < 0 or idx >= _doors.size():
		return false
	if is_door_locked(idx):
		_trigger_locked_door_feedback(idx)
		return false
	var entry: Dictionary = _doors[idx]
	_kill_door_tweens(entry)
	var cur_frac: float = get_door_open_frac(idx)
	var want_open: bool = cur_frac < 0.35
	if not want_open and _is_player_blocking_door_close(idx):
		_play_door_sfx_pool(idx, _door_blocked_streams, -4.0, 0.95)
		return false
	if want_open and cur_frac < 0.08:
		entry["swing_sign"] = 1.0
	var target_frac: float = (DOOR_DEFAULT_DEG / DOOR_MAX_DEG) if want_open else 0.0
	_tween_door_to(idx, target_frac, false)
	return true


func interact_card_reader() -> bool:
	if GameState.komrad_server_door_unlocked:
		_play_reader_sfx(_sfx_granted, -7.0, 1.04)
		_refresh_f3_lock_visuals()
		return true
	if GameState.has_komrad_clearance_card:
		GameState.set_komrad_server_door_unlocked(true)
		_play_reader_sfx(_sfx_granted, -6.0, 1.0)
		_play_door_sfx_pool(3, _door_unlatch_streams, -3.5, 1.05)
		_reader_flash_timer = 0.0
		_reader_flash_mode = ""
		_refresh_f3_lock_visuals()
		return true
	_play_reader_sfx(_sfx_denied, -6.5, 1.0)
	_reader_flash_timer = 2.4
	_reader_flash_mode = "DENIED"
	_refresh_f3_lock_visuals()
	return false


func get_card_reader_body() -> StaticBody3D:
	return _reader_body


func _on_server_lock_changed(_unlocked: bool) -> void:
	_refresh_f3_lock_visuals()


func _init_materials() -> void:
	_mat_wall_concrete = load(MAT_DIR + "corridor_concrete_upper.tres") as Material
	_mat_ceiling_concrete = load(MAT_DIR + "corridor_concrete_ceiling.tres") as Material
	_mat_rib_concrete = load(MAT_DIR + "corridor_concrete_rib.tres") as Material
	_mat_floor_wet = load(MAT_DIR + "corridor_floor_wet.tres") as Material
	_mat_dado_green = load(MAT_DIR + "corridor_dado_green.tres") as Material
	_mat_stripe_ochre = load(MAT_DIR + "corridor_stripe_ochre.tres") as Material
	_mat_armor_door = load(MAT_DIR + "blast_door_armor_slate.tres") as Material
	_mat_olive_door = load(MAT_DIR + "blast_door_armor_olive.tres") as Material
	_mat_door_trim = load(MAT_DIR + "doorframe_gunmetal_trim.tres") as Material
	_mat_cast_iron = load(MAT_DIR + "doorframe_cast_iron.tres") as Material
	_mat_grate = load(MAT_DIR + "corridor_metal_grate.tres") as Material
	_mat_gost_blue = load(MAT_DIR + "corridor_pipe_gost_blue.tres") as Material
	_mat_alarm_red = load(MAT_DIR + "door_hardware_crimson.tres") as Material
	_mat_hazard_yellow = load(MAT_DIR + "door_hazard_chevron.tres") as Material
	_mat_brass = load(MAT_DIR + "industrial_brass_aged.tres") as Material
	_mat_stainless = load(MAT_DIR + "industrial_stainless_brushed.tres") as Material
	_mat_bakelite = load(MAT_DIR + "industrial_bakelite.tres") as Material
	_mat_rubber = load(MAT_DIR + "industrial_rubber_gasket.tres") as Material
	_mat_plaque = load(MAT_DIR + "industrial_enamel_plaque.tres") as Material
	_mat_galvanized = load(MAT_DIR + "corridor_galvanized_duct.tres") as Material

	var weathered_sh: Shader = load(PATH_WEATHERED_SHADER) as Shader
	var p_diff: Texture2D = load(PATH_PLATE_DIFF) as Texture2D
	var p_nor: Texture2D = load(PATH_PLATE_NOR) as Texture2D
	var p_arm: Texture2D = load(PATH_PLATE_ARM) as Texture2D
	if weathered_sh != null:
		var mt: ShaderMaterial = ShaderMaterial.new()
		mt.shader = weathered_sh
		mt.set_shader_parameter("wear_mode", 1)
		mt.set_shader_parameter("base_color", Color("#262b29"))
		mt.set_shader_parameter("secondary_color", Color("#2c170d"))
		mt.set_shader_parameter("uv_scale", 1.35)
		mt.set_shader_parameter("triplanar_sharpness", 8.0)
		mt.set_shader_parameter("normal_strength", 1.35)
		mt.set_shader_parameter("base_roughness", 0.64)
		mt.set_shader_parameter("base_metallic", 0.58)
		mt.set_shader_parameter("wear_amount", 0.55)
		mt.set_shader_parameter("albedo_tex", p_diff)
		mt.set_shader_parameter("normal_tex", p_nor)
		mt.set_shader_parameter("arm_tex", p_arm)
		_mat_tread_plate = mt
	else:
		_mat_tread_plate = _mat_cast_iron

	_mat_wire_glass = StandardMaterial3D.new()
	_mat_wire_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_wire_glass.albedo_color = Color(0.68, 0.78, 0.74, 0.24)
	_mat_wire_glass.roughness = 0.10
	_mat_wire_glass.metallic = 0.08
	_mat_wire_glass.clearcoat_enabled = true
	_mat_wire_glass.clearcoat = 0.85

	_mat_lamp_bulb = StandardMaterial3D.new()
	_mat_lamp_bulb.albedo_color = Color("#f4c994")
	_mat_lamp_bulb.roughness = 0.28
	_mat_lamp_bulb.emission_enabled = true
	_mat_lamp_bulb.emission = Color("#eda962")
	_mat_lamp_bulb.emission_energy_multiplier = 1.55

	_mat_mercury_bulb = StandardMaterial3D.new()
	_mat_mercury_bulb.albedo_color = Color("#c9ebd9")
	_mat_mercury_bulb.roughness = 0.26
	_mat_mercury_bulb.emission_enabled = true
	_mat_mercury_bulb.emission = Color("#8cbba5")
	_mat_mercury_bulb.emission_energy_multiplier = 1.45

	_mat_failing_lamp_bulb = StandardMaterial3D.new()
	_mat_failing_lamp_bulb.albedo_color = Color("#b8dac8")
	_mat_failing_lamp_bulb.roughness = 0.30
	_mat_failing_lamp_bulb.emission_enabled = true
	_mat_failing_lamp_bulb.emission = Color("#7da893")
	_mat_failing_lamp_bulb.emission_energy_multiplier = 1.15

	_reader_red_mat = _make_jewel_mat(Color("#ff2a2a"), 2.1)
	_reader_green_mat = _make_jewel_mat(Color("#1b2a1e"), 0.06)
	_f3_pilot_mat = _make_jewel_mat(Color("#ff2a2a"), 2.2)


func _make_jewel_mat(col: Color, energy: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = col * 0.55
	m.roughness = 0.20
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	return m


func _get_eng_font() -> Font:
	if _eng_font == null:
		_eng_font = SystemFont.new()
		_eng_font.font_names = PackedStringArray(["Bahnschrift", "Consolas", "Arial", "DejaVu Sans"])
		_eng_font.font_weight = 700
	return _eng_font


func _get_kremlin_font() -> Font:
	if _kremlin_font == null:
		_kremlin_font = load(PATH_KREMLIN_FONT) as Font
	return _kremlin_font if _kremlin_font != null else _get_eng_font()


func _setup_static_body() -> void:
	_static_body = StaticBody3D.new()
	_static_body.name = "StairwellStaticProxies"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)


func _add_proxy(p_name: String, sz: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, footstep_meta: String = "") -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var box: BoxShape3D = BoxShape3D.new()
	box.size = sz
	cs.shape = box
	cs.position = pos
	cs.rotation_degrees = rot_deg
	if not footstep_meta.is_empty():
		cs.set_meta("footstep_surface", footstep_meta)
	_static_body.add_child(cs)
	_proxy_count += 1


func _add_box(parent: Node3D, m_name: String, sz: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_cyl(parent: Node3D, m_name: String, r: float, h: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 12) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _apply_cad_slots(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				var sname: String = smat.resource_name.to_lower() if smat != null else mi.name.to_lower()
				for key_var: Variant in slot_map.keys():
					var key: String = str(key_var).to_lower()
					if sname == key or sname.contains(key):
						mi.set_surface_override_material(si, slot_map[key_var] as Material)
						break
	for ch: Node in node.get_children():
		_apply_cad_slots(ch, slot_map)


func _disable_shadows_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_shadows_recursive(ch)


func _to_self_xf(parent: Node3D, pos: Vector3, rot_deg: Vector3) -> Transform3D:
	var to_self: Transform3D = Transform3D.IDENTITY
	var cur: Node = parent
	while cur != null and cur != self:
		if cur is Node3D:
			to_self = (cur as Node3D).transform * to_self
		cur = cur.get_parent()
	return to_self * Transform3D(
		Basis.from_euler(Vector3(deg_to_rad(rot_deg.x), deg_to_rad(rot_deg.y), deg_to_rad(rot_deg.z))),
		pos
	)


func _add_plaque(
	parent: Node3D,
	p_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	pw: float,
	ph: float,
	title_txt: String,
	sub_txt: String,
	title_col: Color = Color("#ffb000"),
	use_kremlin: bool = false,
	batch_bolts: bool = true
) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = p_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	_add_box(root, "BackingFrame", Vector3(pw + 0.024, ph + 0.024, 0.014), Vector3(0.0, 0.0, 0.007), _mat_cast_iron)
	_add_box(root, "EtchedFace", Vector3(pw, ph, 0.008), Vector3(0.0, 0.0, 0.017), _mat_plaque)

	if batch_bolts:
		var xf: Transform3D = _to_self_xf(parent, pos, rot_deg)
		var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
		for sx: float in [-1.0, 1.0]:
			for sy: float in [-1.0, 1.0]:
				_brass_bolts.append(xf * Transform3D(rot_x90, Vector3(sx * (pw * 0.5 - 0.014), sy * (ph * 0.5 - 0.014), 0.022)))

	var lbl: Label3D = Label3D.new()
	lbl.name = "TitleLabel"
	lbl.text = title_txt
	lbl.font = _get_kremlin_font() if use_kremlin else _get_eng_font()
	lbl.font_size = 40
	var fit_ps: float = (pw * 0.88) / maxf(float(title_txt.length()) * 23.0, 1.0)
	lbl.pixel_size = clampf(minf(ph * 0.0096, fit_ps), 0.00042, 0.0032)
	lbl.modulate = title_col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#080a09")
	lbl.shaded = true
	lbl.position = Vector3(0.0, ph * 0.18 if not sub_txt.is_empty() else 0.0, 0.025)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var sub: Label3D = Label3D.new()
		sub.name = "SubLabel"
		sub.text = sub_txt
		sub.font = _get_eng_font()
		sub.font_size = 28
		var sfit: float = (pw * 0.88) / maxf(float(sub_txt.length()) * 16.5, 1.0)
		sub.pixel_size = clampf(minf(ph * 0.0074, sfit), 0.00036, 0.0022)
		sub.modulate = Color("#e6dec3")
		sub.outline_size = 2
		sub.outline_modulate = Color("#080a09")
		sub.shaded = true
		sub.position = Vector3(0.0, -ph * 0.21, 0.025)
		root.add_child(sub)

	return root


func _build_tower_shell() -> void:
	var shell: Node3D = Node3D.new()
	shell.name = "StairwellTowerShell"
	add_child(shell)

	var w_x: float = STAIR_X_MAX - STAIR_X_MIN  # 6.30m
	var cx: float = (STAIR_X_MIN + STAIR_X_MAX) * 0.5  # 5.91m
	var w_z: float = STAIR_Z_MAX - STAIR_Z_MIN  # 3.60m
	var cz: float = STAIR_Z_CENTER  # -36.38m
	var h_tower: float = TOWER_Y_TOP - TOWER_Y_BOT  # 19.04m
	var cy: float = (TOWER_Y_BOT + TOWER_Y_TOP) * 0.5  # 9.28m

	# Ground slab at B1 (Y = 0.00) & Top Roof Cap (Y = 18.80)
	_add_box(shell, "TowerB1Floor", Vector3(w_x + 0.40, 0.24, w_z + 0.36), Vector3(cx, -0.12, cz), _mat_floor_wet)
	_add_proxy("TowerB1FloorProxy", Vector3(w_x + 0.40, 0.24, w_z + 0.36), Vector3(cx, -0.12, cz), Vector3.ZERO, "concrete_dry")
	_add_box(shell, "TowerRoofCap", Vector3(w_x + 0.40, 0.26, w_z + 0.36), Vector3(cx, TOWER_Y_TOP + 0.13, cz), _mat_ceiling_concrete)
	_add_proxy("TowerRoofProxy", Vector3(w_x + 0.40, 0.26, w_z + 0.36), Vector3(cx, TOWER_Y_TOP + 0.13, cz))

	# North, South & East perimeter concrete walls
	_add_box(shell, "TowerWallNorth", Vector3(w_x + 0.30, h_tower, 0.18), Vector3(cx + 0.05, cy, STAIR_Z_MIN - 0.09), _mat_wall_concrete)
	_add_proxy("TowerNorthProxy", Vector3(w_x + 0.30, h_tower, 0.18), Vector3(cx + 0.05, cy, STAIR_Z_MIN - 0.09))
	_add_box(shell, "TowerWallSouth", Vector3(w_x + 0.30, h_tower, 0.18), Vector3(cx + 0.05, cy, STAIR_Z_MAX + 0.09), _mat_wall_concrete)
	_add_proxy("TowerSouthProxy", Vector3(w_x + 0.30, h_tower, 0.18), Vector3(cx + 0.05, cy, STAIR_Z_MAX + 0.09))
	_add_box(shell, "TowerWallEast", Vector3(0.20, h_tower, w_z + 0.36), Vector3(STAIR_X_MAX + 0.10, cy, cz), _mat_wall_concrete)
	_add_proxy("TowerEastProxy", Vector3(0.20, h_tower, w_z + 0.36), Vector3(STAIR_X_MAX + 0.10, cy, cz))

	# West wall (X = 2.66..2.76 on stairwell side, and X = 2.20..2.66 on upper floors around doorways)
	var portal_z0: float = DOOR_PORTAL_Z_CENTER - DOOR_PORTAL_W * 0.5  # -37.10
	var portal_z1: float = DOOR_PORTAL_Z_CENTER + DOOR_PORTAL_W * 0.5  # -35.66
	var cutout_z0: float = portal_z0 - 0.06
	var cutout_z1: float = portal_z1 + 0.06
	var cutout_h: float = DOOR_PORTAL_H + 0.06

	var west_bands: Array[Array] = [
		[cutout_h, 5.00],
		[5.00 + cutout_h, 10.00],
		[10.00 + cutout_h, 15.00],
		[15.00 + cutout_h, TOWER_Y_TOP],
	]
	for bi: int in range(west_bands.size()):
		var y0: float = float(west_bands[bi][0])
		var y1: float = float(west_bands[bi][1])
		var bh: float = y1 - y0
		var bcy: float = (y0 + y1) * 0.5
		_add_box(shell, "TowerWestBand_%d" % bi, Vector3(0.10, bh, w_z), Vector3(2.71, bcy, cz), _mat_rib_concrete)
		_add_proxy("TowerWestBandProxy_%d" % bi, Vector3(0.10, bh, w_z), Vector3(2.71, bcy, cz))

	for fi: int in range(FLOOR_DEFS.size()):
		var fy: float = float(FLOOR_DEFS[fi]["y"])
		for seg: Array in [["N", STAIR_Z_MIN, cutout_z0], ["S", cutout_z1, STAIR_Z_MAX]]:
			var stag: String = str(seg[0])
			var z0: float = float(seg[1])
			var z1: float = float(seg[2])
			var slen: float = z1 - z0
			var scz: float = (z0 + z1) * 0.5
			_add_box(shell, "TowerWestCheek_%d_%s" % [fi, stag], Vector3(0.10, cutout_h, slen), Vector3(2.71, fy + cutout_h * 0.5, scz), _mat_rib_concrete)
			_add_proxy("TowerWestCheekProxy_%d_%s" % [fi, stag], Vector3(0.10, cutout_h, slen), Vector3(2.71, fy + cutout_h * 0.5, scz))

	# West concrete dado & ochre stripe on landing bays + East/North/South dado bands per floor
	for fi: int in range(FLOOR_DEFS.size()):
		var fy: float = float(FLOOR_DEFS[fi]["y"])
		_add_box(shell, "NorthDado_%d" % fi, Vector3(w_x - 0.08, 1.45, 0.03), Vector3(cx, fy + 0.728, STAIR_Z_MIN + 0.015), _mat_dado_green)
		_add_box(shell, "NorthStripe_%d" % fi, Vector3(w_x - 0.08, 0.08, 0.034), Vector3(cx, fy + 1.495, STAIR_Z_MIN + 0.017), _mat_stripe_ochre)
		_add_box(shell, "SouthDado_%d" % fi, Vector3(w_x - 0.08, 1.45, 0.03), Vector3(cx, fy + 0.728, STAIR_Z_MAX - 0.015), _mat_dado_green)
		_add_box(shell, "SouthStripe_%d" % fi, Vector3(w_x - 0.08, 0.08, 0.034), Vector3(cx, fy + 1.495, STAIR_Z_MAX - 0.017), _mat_stripe_ochre)
		# West landing dado flanks (N of door for card reader, S of door)
		var wn_z0: float = STAIR_Z_MIN + 0.036
		var wn_z1: float = portal_z0 - 0.21
		var n_len: float = wn_z1 - wn_z0
		if n_len > 0.1:
			var n_cz: float = (wn_z0 + wn_z1) * 0.5
			_add_box(shell, "WestDadoN_%d" % fi, Vector3(0.024, 1.45, n_len), Vector3(STAIR_X_MIN + 0.012, fy + 0.728, n_cz), _mat_dado_green)
			_add_box(shell, "WestStripeN_%d" % fi, Vector3(0.028, 0.08, n_len), Vector3(STAIR_X_MIN + 0.014, fy + 1.495, n_cz), _mat_stripe_ochre)
		var ws_z0: float = portal_z1 + 0.21
		var ws_z1: float = STAIR_Z_MAX - 0.036
		var s_len: float = ws_z1 - ws_z0
		if s_len > 0.1:
			var s_cz: float = (ws_z0 + ws_z1) * 0.5
			_add_box(shell, "WestDadoS_%d" % fi, Vector3(0.024, 1.45, s_len), Vector3(STAIR_X_MIN + 0.012, fy + 0.728, s_cz), _mat_dado_green)
			_add_box(shell, "WestStripeS_%d" % fi, Vector3(0.028, 0.08, s_len), Vector3(STAIR_X_MIN + 0.014, fy + 1.495, s_cz), _mat_stripe_ochre)

	# Vertical GOST Industrial Process Risers in East corner (X = 8.90, Z = -34.76 & -34.96)
	var rot_z0: Basis = Basis.IDENTITY
	_add_cyl(shell, "StairSteamRiser", 0.075, h_tower - 0.4, Vector3(8.90, cy, -34.74), _mat_galvanized, Vector3.ZERO, 16)
	_add_cyl(shell, "StairWaterRiser", 0.052, h_tower - 0.4, Vector3(8.90, cy, -34.96), _mat_gost_blue, Vector3.ZERO, 14)
	for py_i: int in range(6):
		var py: float = 1.2 + float(py_i) * 3.0
		_add_cyl(shell, "RiserRedBand_%d" % py_i, 0.082, 0.14, Vector3(8.90, py, -34.74), _mat_alarm_red, Vector3.ZERO, 16)
		_add_box(shell, "RiserBracket_%d" % py_i, Vector3(0.28, 0.06, 0.44), Vector3(8.94, py - 0.35, -34.85), _mat_cast_iron)
		_iron_bolts.append(Transform3D(rot_z0, Vector3(8.84, py - 0.31, -34.85)))


func _build_flights_and_landings() -> void:
	var flights: Node3D = Node3D.new()
	flights.name = "StairFlightsAndLandings"
	add_child(flights)

	var west_w: float = LANDING_WEST_X_MAX - STAIR_X_MIN  # 1.40m
	var west_cx: float = (STAIR_X_MIN + LANDING_WEST_X_MAX) * 0.5  # 3.46m
	var east_w: float = STAIR_X_MAX - LANDING_EAST_X_MIN  # 1.30m
	var east_cx: float = (LANDING_EAST_X_MIN + STAIR_X_MAX) * 0.5  # 8.41m
	var full_z_w: float = STAIR_Z_MAX - STAIR_Z_MIN  # 3.60m

	# Upper West Main Landings at F1 (5m), F2 (10m), F3 (15m)
	for fi: int in range(1, FLOOR_DEFS.size()):
		var fy: float = float(FLOOR_DEFS[fi]["y"])
		_add_box(flights, "WestLandingSlab_%d" % fi, Vector3(west_w - 0.06, 0.16, full_z_w), Vector3(STAIR_X_MIN + (west_w - 0.06) * 0.5, fy - 0.08, STAIR_Z_CENTER), _mat_rib_concrete)
		_add_box(flights, "WestLandingEdgeTrim_%d" % fi, Vector3(0.06, 0.168, full_z_w - 0.006), Vector3(LANDING_WEST_X_MAX - 0.03, fy - 0.084, STAIR_Z_CENTER), _mat_cast_iron)
		_add_box(flights, "WestLandingHazard_%d" % fi, Vector3(0.05, 0.010, FLIGHT_WIDTH - 0.16), Vector3(LANDING_WEST_X_MAX - 0.032, fy + 0.006, FLIGHT_B_Z_CENTER), _mat_hazard_yellow)
		_add_proxy("WestLandingProxy_%d" % fi, Vector3(west_w, 0.16, full_z_w), Vector3(west_cx, fy - 0.08, STAIR_Z_CENTER), Vector3.ZERO, "concrete_dry")

		# Guardrail across the 0.40m center well at X = 4.16
		_add_guardrail_span(flights, "WestWellGuard_%d" % fi, Vector3(LANDING_WEST_X_MAX - 0.04, fy, WELL_Z_MIN), Vector3(LANDING_WEST_X_MAX - 0.04, fy, WELL_Z_MAX), true)

	# F3 South Open Edge Safety Guardrail (no flight above F3, X = 4.16, Z = -36.18..-34.58)
	var f3_y: float = float(FLOOR_DEFS[3]["y"])
	_add_guardrail_span(flights, "F3SouthOpenEdgeGuard", Vector3(LANDING_WEST_X_MAX - 0.04, f3_y, FLIGHT_A_Z_MIN), Vector3(LANDING_WEST_X_MAX - 0.04, f3_y, FLIGHT_A_Z_MAX), true)

	# 3 Levels (B1->F1, F1->F2, F2->F3): Flight A + East Mid-Landing + Flight B
	for li: int in range(3):
		var y0: float = float(li) * 5.00
		var y_mid: float = y0 + FLIGHT_RISE_Y
		var y1: float = y0 + 5.00

		# East Mid-Landing at Y = y_mid (X = 7.76..9.06)
		_add_box(flights, "EastMidLandingSlab_%d" % li, Vector3(east_w - 0.06, 0.16, full_z_w), Vector3(STAIR_X_MAX - (east_w - 0.06) * 0.5, y_mid - 0.08, STAIR_Z_CENTER), _mat_rib_concrete)
		_add_box(flights, "EastMidEdgeTrim_%d" % li, Vector3(0.06, 0.168, full_z_w - 0.006), Vector3(LANDING_EAST_X_MIN + 0.03, y_mid - 0.084, STAIR_Z_CENTER), _mat_cast_iron)
		_add_box(flights, "EastMidDado_%d" % li, Vector3(0.03, 1.45, full_z_w - 0.08), Vector3(STAIR_X_MAX - 0.015, y_mid + 0.728, STAIR_Z_CENTER), _mat_dado_green)
		_add_box(flights, "EastMidStripe_%d" % li, Vector3(0.034, 0.08, full_z_w - 0.08), Vector3(STAIR_X_MAX - 0.017, y_mid + 1.495, STAIR_Z_CENTER), _mat_stripe_ochre)
		_add_proxy("EastMidLandingProxy_%d" % li, Vector3(east_w, 0.16, full_z_w), Vector3(east_cx, y_mid - 0.08, STAIR_Z_CENTER), Vector3.ZERO, "concrete_dry")
		_add_guardrail_span(flights, "EastWellGuard_%d" % li, Vector3(LANDING_EAST_X_MIN + 0.04, y_mid, WELL_Z_MIN), Vector3(LANDING_EAST_X_MIN + 0.04, y_mid, WELL_Z_MAX), true)

		# Support columns under first East Mid-Landing (Y = 0..2.34)
		if li == 0:
			for cz_c: float in [-38.00, -34.76]:
				_add_box(flights, "MidSupportCol_%d" % int(-cz_c * 100.0), Vector3(0.16, y_mid - 0.16, 0.16), Vector3(LANDING_EAST_X_MIN + 0.12, (y_mid - 0.16) * 0.5, cz_c), _mat_cast_iron)
				_add_box(flights, "MidSupportPad_%d" % int(-cz_c * 100.0), Vector3(0.28, 0.04, 0.28), Vector3(LANDING_EAST_X_MIN + 0.12, 0.02, cz_c), _mat_cast_iron)
				_add_proxy("MidSupportProxy_%d" % int(-cz_c * 100.0), Vector3(0.20, y_mid - 0.16, 0.20), Vector3(LANDING_EAST_X_MIN + 0.12, (y_mid - 0.16) * 0.5, cz_c))

		# Flight A (South: ascends East X: 4.16 -> 7.76, Y: y0 -> y_mid, Z = -35.38)
		_build_single_flight(flights, "FlightA_%d" % li, true, y0, y_mid)

		# Flight B (North: ascends West X: 7.76 -> 4.16, Y: y_mid -> y1, Z = -37.38)
		_build_single_flight(flights, "FlightB_%d" % li, false, y_mid, y1)


func _build_single_flight(parent: Node3D, tag: String, go_east: bool, y_bot: float, y_top: float) -> void:
	var f_root: Node3D = Node3D.new()
	f_root.name = tag
	parent.add_child(f_root)

	var z_c: float = FLIGHT_A_Z_CENTER if go_east else FLIGHT_B_Z_CENTER
	var z_in: float = FLIGHT_A_Z_MIN + 0.04 if go_east else FLIGHT_B_Z_MAX - 0.04
	var z_out: float = FLIGHT_A_Z_MAX - 0.070 if go_east else FLIGHT_B_Z_MIN + 0.070
	var step_zc: float = (z_in + z_out) * 0.5
	var clear_z: float = absf(z_out - z_in) - 0.055
	var x_bot: float = LANDING_WEST_X_MAX if go_east else LANDING_EAST_X_MIN
	var x_top: float = LANDING_EAST_X_MIN if go_east else LANDING_WEST_X_MAX
	var dir_x: float = 1.0 if go_east else -1.0

	var step_run: float = FLIGHT_RUN_X / float(STEP_COUNT)  # 0.30m
	var step_rise: float = (y_top - y_bot) / float(STEP_COUNT)  # 0.2083m
	var slope_len: float = sqrt(FLIGHT_RUN_X * FLIGHT_RUN_X + (y_top - y_bot) * (y_top - y_bot))
	var slope_angle: float = atan2(y_top - y_bot, FLIGHT_RUN_X)
	var rot_z_deg: float = rad_to_deg(slope_angle) if go_east else -rad_to_deg(slope_angle)

	# Concrete stair soffit carriage + twin cast-iron C-channel stringers
	var mid_x: float = (x_bot + x_top) * 0.5
	var mid_y: float = (y_bot + y_top) * 0.5
	_add_box(f_root, "SoffitCarriage", Vector3(slope_len - 0.04, 0.14, clear_z - 0.012), Vector3(mid_x, mid_y - 0.22, step_zc), _mat_rib_concrete, Vector3(0.0, 0.0, rot_z_deg))
	for sz: float in [z_in, z_out]:
		_add_box(f_root, "Stringer_%d" % int(-sz * 100.0), Vector3(slope_len + 0.02, 0.22, 0.055), Vector3(mid_x, mid_y - 0.06, sz), _mat_cast_iron, Vector3(0.0, 0.0, rot_z_deg))

	# 12 Ribbed steel-nosed industrial treads (strictly non-overlapping in X, Y, Z)
	var tread_h: float = 0.026
	var body_h: float = step_rise - tread_h
	for si: int in range(STEP_COUNT):
		var sx: float = x_bot + dir_x * ((float(si) + 0.5) * step_run)
		var sy: float = y_bot + (float(si) + 1.0) * step_rise
		_add_box(f_root, "StepBody_%02d" % si, Vector3(step_run, body_h, clear_z - 0.008), Vector3(sx, sy - tread_h - body_h * 0.5, step_zc), _mat_rib_concrete)
		_add_box(f_root, "StepTread_%02d" % si, Vector3(step_run + 0.012, tread_h, clear_z - 0.004), Vector3(sx - dir_x * 0.006, sy - tread_h * 0.5, step_zc), _mat_tread_plate)
		var nos_x: float = x_bot + dir_x * (float(si) * step_run + 0.008)
		_add_box(f_root, "StepNose_%02d" % si, Vector3(0.032, 0.010, clear_z - 0.016), Vector3(nos_x, sy + 0.005, step_zc), _mat_hazard_yellow)

	# Inner well steel safety handrail + balusters (Z = -36.14 or -36.62) + outer wall handrail
	var rail_h: float = 0.96
	_add_box(f_root, "InnerTopRail", Vector3(slope_len + 0.08, 0.036, 0.042), Vector3(mid_x, mid_y + rail_h, z_in), _mat_hazard_yellow, Vector3(0.0, 0.0, rot_z_deg))
	_add_box(f_root, "InnerMidRail", Vector3(slope_len + 0.08, 0.024, 0.030), Vector3(mid_x, mid_y + 0.50, z_in), _mat_door_trim, Vector3(0.0, 0.0, rot_z_deg))
	_add_box(f_root, "InnerKickGuard", Vector3(slope_len + 0.04, 0.11, 0.018), Vector3(mid_x, mid_y + 0.06, z_in), _mat_cast_iron, Vector3(0.0, 0.0, rot_z_deg))
	_add_box(f_root, "WallHandrail", Vector3(slope_len, 0.030, 0.034), Vector3(mid_x, mid_y + 0.92, z_out), _mat_door_trim, Vector3(0.0, 0.0, rot_z_deg))

	for pi: int in range(5):
		var t: float = float(pi) / 4.0
		var px: float = lerpf(x_bot + dir_x * 0.08, x_top - dir_x * 0.08, t)
		var py: float = lerpf(y_bot, y_top, t)
		_add_cyl(f_root, "Baluster_%d" % pi, 0.018, rail_h, Vector3(px, py + rail_h * 0.5, z_in), _mat_cast_iron, Vector3.ZERO, 10)
		_iron_bolts.append(Transform3D(Basis.IDENTITY, Vector3(px, py + 0.02, z_in)))
		_add_box(f_root, "WallRailBracket_%d" % pi, Vector3(0.032, 0.032, 0.095), Vector3(px, py + 0.92, z_out + (0.044 if go_east else -0.044)), _mat_cast_iron)

	# Smooth continuous analytical Jolt ramp proxy (top surface strictly aligned from (x_bot, y_bot) to (x_top, y_top))
	var ramp_thick: float = 0.22
	var alpha: float = slope_angle if go_east else -slope_angle
	var ramp_normal: Vector3 = Vector3(-sin(alpha), cos(alpha), 0.0)
	var ramp_bot: Vector3 = Vector3(x_bot, y_bot, z_c)
	var ramp_top: Vector3 = Vector3(x_top, y_top, z_c)
	var ramp_center: Vector3 = (ramp_bot + ramp_top) * 0.5 - ramp_normal * (ramp_thick * 0.5)
	_add_proxy("StairRampProxy_%s" % tag, Vector3(slope_len + 0.10, ramp_thick, FLIGHT_WIDTH), ramp_center, Vector3(0.0, 0.0, rot_z_deg))

	# Inner well guardrail proxy + vertical end-post corner seals (kept strictly inside [x_bot..x_top] so East/West landings stay clear!)
	_add_proxy("StairGuardProxy_%s" % tag, Vector3(slope_len - 0.16, 1.18, 0.14), Vector3(mid_x, mid_y + 0.56, z_in), Vector3(0.0, 0.0, rot_z_deg))
	_add_proxy("StairGuardEndBotProxy_%s" % tag, Vector3(0.14, 1.32, 0.14), Vector3(x_bot + dir_x * 0.04, y_bot + 0.66, z_in))
	_add_proxy("StairGuardEndTopProxy_%s" % tag, Vector3(0.14, 1.32, 0.14), Vector3(x_top - dir_x * 0.04, y_top + 0.66, z_in))


func _add_guardrail_span(parent: Node3D, g_name: String, p0: Vector3, p1: Vector3, add_col: bool) -> void:
	var seg: Vector3 = p1 - p0
	var slen: float = seg.length()
	if slen < 0.05:
		return
	var mid: Vector3 = (p0 + p1) * 0.5
	var yaw_deg: float = rad_to_deg(atan2(-seg.z, seg.x))
	var rail_h: float = 1.04
	_add_box(parent, "%s_Top" % g_name, Vector3(slen + 0.04, 0.040, 0.044), mid + Vector3(0.0, rail_h, 0.0), _mat_hazard_yellow, Vector3(0.0, yaw_deg, 0.0))
	_add_box(parent, "%s_Mid" % g_name, Vector3(slen + 0.04, 0.026, 0.032), mid + Vector3(0.0, 0.52, 0.0), _mat_door_trim, Vector3(0.0, yaw_deg, 0.0))
	_add_box(parent, "%s_Kick" % g_name, Vector3(slen + 0.04, 0.12, 0.022), mid + Vector3(0.0, 0.06, 0.0), _mat_cast_iron, Vector3(0.0, yaw_deg, 0.0))
	var posts: int = maxi(2, int(ceilf(slen / 0.85)) + 1)
	for pi: int in range(posts):
		var pp: Vector3 = p0.lerp(p1, float(pi) / float(posts - 1))
		_add_cyl(parent, "%s_Post_%d" % [g_name, pi], 0.020, rail_h + 0.04, pp + Vector3(0.0, rail_h * 0.5, 0.0), _mat_cast_iron, Vector3.ZERO, 10)
	if add_col:
		_add_proxy("%s_Proxy" % g_name, Vector3(slen + 0.10, 1.38, 0.14), mid + Vector3(0.0, 0.69, 0.0), Vector3(0.0, yaw_deg, 0.0))


func _build_upper_alcoves() -> void:
	var alc_root: Node3D = Node3D.new()
	alc_root.name = "UpperFloorStairAlcoves"
	add_child(alc_root)

	var a_wx: float = ALCOVE_X_MAX - ALCOVE_X_MIN  # 1.76m
	var a_cx: float = (ALCOVE_X_MIN + ALCOVE_X_MAX) * 0.5  # 1.32m
	var a_wz: float = ALCOVE_Z_MAX - ALCOVE_Z_MIN  # 2.02m
	var a_cz: float = (ALCOVE_Z_MIN + ALCOVE_Z_MAX) * 0.5  # -36.31m
	var portal_z0: float = DOOR_PORTAL_Z_CENTER - DOOR_PORTAL_W * 0.5  # -37.10
	var portal_z1: float = DOOR_PORTAL_Z_CENTER + DOOR_PORTAL_W * 0.5  # -35.66
	var cutout_z0: float = portal_z0 - 0.06
	var cutout_z1: float = portal_z1 + 0.06
	var cutout_h: float = DOOR_PORTAL_H + 0.06

	for fi: int in range(1, FLOOR_DEFS.size()):
		var fy: float = float(FLOOR_DEFS[fi]["y"])
		var alc: Node3D = Node3D.new()
		alc.name = "Alcove_F%d" % fi
		alc_root.add_child(alc)

		# Floor slab bridging from Vestibule South (Z = -37.44) through alcove & door throat to X = 2.76
		_add_box(alc, "AlcoveFloor", Vector3(2.36, 0.18, a_wz + 0.18), Vector3(1.58, fy - 0.09, a_cz - 0.04), _mat_floor_wet)
		_add_proxy("AlcoveFloorProxy_%d" % fi, Vector3(2.36, 0.18, a_wz + 0.18), Vector3(1.58, fy - 0.09, a_cz - 0.04), Vector3.ZERO, "concrete_dry")

		# Ceiling slab
		_add_box(alc, "AlcoveCeiling", Vector3(2.40, 0.18, a_wz + 0.24), Vector3(1.58, fy + ALCOVE_HEIGHT + 0.09, a_cz), _mat_ceiling_concrete)
		_add_proxy("AlcoveCeilProxy_%d" % fi, Vector3(2.40, 0.18, a_wz + 0.24), Vector3(1.58, fy + ALCOVE_HEIGHT + 0.09, a_cz))

		# West & South alcove walls
		_add_box(alc, "AlcoveWallW", Vector3(0.18, ALCOVE_HEIGHT, a_wz + 0.24), Vector3(ALCOVE_X_MIN - 0.09, fy + ALCOVE_HEIGHT * 0.5, a_cz), _mat_wall_concrete)
		_add_proxy("AlcoveWestProxy_%d" % fi, Vector3(0.18, ALCOVE_HEIGHT, a_wz + 0.24), Vector3(ALCOVE_X_MIN - 0.09, fy + ALCOVE_HEIGHT * 0.5, a_cz))
		_add_box(alc, "AlcoveDadoW", Vector3(0.028, 1.45, a_wz - 0.08), Vector3(ALCOVE_X_MIN + 0.014, fy + 0.728, a_cz + 0.01), _mat_dado_green)
		_add_box(alc, "AlcoveStripeW", Vector3(0.032, 0.08, a_wz - 0.08), Vector3(ALCOVE_X_MIN + 0.016, fy + 1.495, a_cz + 0.01), _mat_stripe_ochre)

		_add_box(alc, "AlcoveWallS", Vector3(a_wx + 0.64, ALCOVE_HEIGHT, 0.18), Vector3(a_cx + 0.22, fy + ALCOVE_HEIGHT * 0.5, ALCOVE_Z_MAX + 0.09), _mat_wall_concrete)
		_add_proxy("AlcoveSouthProxy_%d" % fi, Vector3(a_wx + 0.64, ALCOVE_HEIGHT, 0.18), Vector3(a_cx + 0.22, fy + ALCOVE_HEIGHT * 0.5, ALCOVE_Z_MAX + 0.09))
		var s_x0: float = ALCOVE_X_MIN + 0.034
		var s_x1: float = ALCOVE_X_MAX - 0.006
		var s_wx: float = s_x1 - s_x0
		var s_cx: float = (s_x0 + s_x1) * 0.5
		_add_box(alc, "AlcoveDadoS", Vector3(s_wx, 1.45, 0.028), Vector3(s_cx, fy + 0.728, ALCOVE_Z_MAX - 0.014), _mat_dado_green)
		_add_box(alc, "AlcoveStripeS", Vector3(s_wx, 0.08, 0.032), Vector3(s_cx, fy + 1.495, ALCOVE_Z_MAX - 0.016), _mat_stripe_ochre)

		# East concrete wall (X = 2.20..2.66 -> 0.46m thick, flush with stairwell wall X = 2.66..2.76) split around door portal
		for seg: Array in [["N", ALCOVE_Z_MIN, cutout_z0], ["S", cutout_z1, ALCOVE_Z_MAX]]:
			var stag: String = str(seg[0])
			var z0: float = float(seg[1])
			var z1: float = float(seg[2])
			var slen: float = z1 - z0
			var scz: float = (z0 + z1) * 0.5
			_add_box(alc, "AlcoveEastWall_%s" % stag, Vector3(0.46, ALCOVE_HEIGHT, slen), Vector3(2.43, fy + ALCOVE_HEIGHT * 0.5, scz), _mat_wall_concrete)
			_add_proxy("AlcoveEastProxy_%d_%s" % [fi, stag], Vector3(0.46, ALCOVE_HEIGHT, slen), Vector3(2.43, fy + ALCOVE_HEIGHT * 0.5, scz))
		var e_lintel_h: float = ALCOVE_HEIGHT - cutout_h
		var e_lintel_w: float = cutout_z1 - cutout_z0
		_add_box(alc, "AlcoveEastLintel", Vector3(0.46, e_lintel_h, e_lintel_w), Vector3(2.43, fy + cutout_h + e_lintel_h * 0.5, DOOR_PORTAL_Z_CENTER), _mat_wall_concrete)
		_add_proxy("AlcoveEastLintelProxy_%d" % fi, Vector3(0.46, e_lintel_h, e_lintel_w), Vector3(2.43, fy + cutout_h + e_lintel_h * 0.5, DOOR_PORTAL_Z_CENTER))

		# North-side Vestibule Portal steel trim framing opening X = 0.54..1.86 at Z = -37.32
		var vcx: float = (VEST_DOOR_X_MIN + VEST_DOOR_X_MAX) * 0.5  # 1.20m
		var vw: float = VEST_DOOR_X_MAX - VEST_DOOR_X_MIN  # 1.32m
		_add_box(alc, "VestPortalTrimL", Vector3(0.08, DOOR_PORTAL_H - 0.012, 0.252), Vector3(VEST_DOOR_X_MIN - 0.025, fy + (DOOR_PORTAL_H - 0.012) * 0.5, ALCOVE_Z_MIN - 0.09), _mat_cast_iron)
		_add_box(alc, "VestPortalTrimR", Vector3(0.08, DOOR_PORTAL_H - 0.012, 0.252), Vector3(VEST_DOOR_X_MAX + 0.025, fy + (DOOR_PORTAL_H - 0.012) * 0.5, ALCOVE_Z_MIN - 0.09), _mat_cast_iron)
		_add_box(alc, "VestPortalTrimT", Vector3(vw + 0.16, 0.10, 0.264), Vector3(vcx, fy + DOOR_PORTAL_H + 0.035, ALCOVE_Z_MIN - 0.09), _mat_cast_iron)
		_add_box(alc, "VestPortalThresh", Vector3(vw + 0.08, 0.016, 0.24), Vector3(vcx, fy + 0.008, ALCOVE_Z_MIN - 0.09), _mat_tread_plate)

		# Plaques on Vestibule side above alcove doorway & inside alcove above stairwell door
		var stair_lbl: String = "STAIRWELL  •  ЛЕСТНИЦА"
		var stair_sub: String = "B1  •  F1  •  F2  •  F3 (SERVER)"
		_add_plaque(alc, "VestStairSign", Vector3(vcx, fy + 2.66, -37.54), Vector3(0.0, 180.0, 0.0), 1.18, 0.22, stair_lbl, stair_sub, Color("#ffb000"), true)
		_add_plaque(alc, "AlcoveDoorSign", Vector3(2.16, fy + 2.74, DOOR_PORTAL_Z_CENTER), Vector3(0.0, -90.0, 0.0), 1.26, 0.22, "EXIT TO STAIRWELL", "FLOOR %d  •  OTM. %s" % [fi, str(FLOOR_DEFS[fi]["elev"])], Color("#ffb000"), false)

		# Alcove ceiling cage lamp + OmniLight3D
		_spawn_cage_lamp(alc, "AlcoveCageLamp", Vector3(a_cx, fy + ALCOVE_HEIGHT + 0.004, a_cz), Vector3(90.0, 0.0, 0.0), Vector3(1.25, 1.25, 1.25))
		var al: OmniLight3D = OmniLight3D.new()
		al.name = "AlcoveLight_F%d" % fi
		al.position = Vector3(a_cx, fy + ALCOVE_HEIGHT - 0.28, a_cz)
		al.light_color = Color("#eda962")
		al.light_energy = 5.2
		al.omni_range = 7.0
		al.omni_attenuation = 1.35
		al.shadow_enabled = false
		al.light_volumetric_fog_energy = 0.0
		al.distance_fade_enabled = false
		alc.add_child(al)
		_facility_lights.append({"light": al, "base": 5.2})


func _build_stairwell_doors() -> void:
	var doors_root: Node3D = Node3D.new()
	doors_root.name = "StairwellFireDoors"
	add_child(doors_root)

	var frame_scene: PackedScene = load(PATH_DOOR_FRAME_GLB) as PackedScene
	var leaf_scene: PackedScene = load(PATH_DOOR_LEAF_GLB) as PackedScene
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)

	for fi: int in range(FLOOR_DEFS.size()):
		var fdef: Dictionary = FLOOR_DEFS[fi]
		var fy: float = float(fdef["y"])
		var door_root: Node3D = Node3D.new()
		door_root.name = "StairwellDoor_%d" % fi
		door_root.position = Vector3(DOOR_WORLD_X, fy, DOOR_PORTAL_Z_CENTER)
		door_root.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		doors_root.add_child(door_root)

		if frame_scene != null:
			var f_cad: Node3D = frame_scene.instantiate() as Node3D
			f_cad.name = "StairDoorFrameCAD_%d" % fi
			door_root.add_child(f_cad)
			_apply_cad_slots(f_cad, {
				"forged_steel": _mat_door_trim,
				"cast_iron": _mat_cast_iron,
				"rubber_black": _mat_rubber,
				"tread_plate": _mat_tread_plate,
				"hazard_yellow": _mat_hazard_yellow,
				"brass": _mat_brass,
			})

		var pivot: Node3D = Node3D.new()
		pivot.name = "StairDoorPivot_%d" % fi
		pivot.position = Vector3(-0.73, 0.0, -0.17)
		door_root.add_child(pivot)

		var hinge_off: Vector3 = Vector3(0.73, 0.0, 0.17)
		var wheel_pivot: Node3D = null
		if leaf_scene != null:
			var l_cad: Node3D = leaf_scene.instantiate() as Node3D
			l_cad.name = "StairDoorLeafCAD_%d" % fi
			pivot.add_child(l_cad)
			_apply_cad_slots(l_cad, {
				"armor_door": _mat_armor_door,
				"enamel_olive": _mat_olive_door,
				"cast_iron": _mat_cast_iron,
				"tread_plate": _mat_tread_plate,
				"forged_steel": _mat_door_trim,
				"brass": _mat_brass,
				"glass_window": _mat_wire_glass,
			})
			_disable_shadows_recursive(l_cad)
			wheel_pivot = l_cad.find_child("SouthDoorWheelPivot", true, false) as Node3D

		if wheel_pivot == null:
			wheel_pivot = Node3D.new()
			wheel_pivot.name = "WheelFallback_%d" % fi
			wheel_pivot.position = Vector3(0.0, 0.90, -0.075) + hinge_off
			pivot.add_child(wheel_pivot)

		# Door leaf plaques (both faces) + leaf-local brass bolts
		var title_e: String = "K.O.M.R.A.D.-84 SERVER" if fi == 3 else "STAIRWELL  •  %s" % str(fdef["code"])
		var sub_e: String = "LOCKED  •  CLEARANCE CARD REQ." if fi == 3 else str(fdef["label"])
		var col_e: Color = Color("#ff4c3b") if fi == 3 else Color("#e6dec3")
		var pq_e: Node3D = _add_plaque(pivot, "LeafPlaqueStair", Vector3(0.0, 2.12, -0.002) + hinge_off, Vector3.ZERO, 0.94, 0.18, title_e, sub_e, col_e, false, false)
		if fi == 3:
			_f3_lock_plaque_lbl = pq_e.get_node_or_null("TitleLabel") as Label3D
			_f3_lock_plaque_sub = pq_e.get_node_or_null("SubLabel") as Label3D
		_add_plaque(pivot, "LeafPlaqueWest", Vector3(0.0, 2.12, -0.148) + hinge_off, Vector3(0.0, 180.0, 0.0), 0.94, 0.18, "STAIRWELL  •  ЛЕСТНИЦА" if fi < 3 else "SERVER VESTIBULE", "B1 - F3  •  SECTOR 84", Color("#e6dec3"), false, false)

		var leaf_bolts: Array[Transform3D] = []
		for sx_r: float in [-1.0, 1.0]:
			for sy_r: float in [-1.0, 1.0]:
				leaf_bolts.append(Transform3D(rot_x90, Vector3(0.0, 2.12, -0.002) + hinge_off + Vector3(sx_r * 0.452, sy_r * 0.072, 0.022)))
				leaf_bolts.append(Transform3D(rot_x90, Vector3(0.0, 2.12, -0.148) + hinge_off + Vector3(sx_r * 0.452, sy_r * 0.072, -0.022)))
		_spawn_local_bolts(pivot, "LeafBoltsMM_%d" % fi, leaf_bolts, _mat_brass)

		var body: AnimatableBody3D = AnimatableBody3D.new()
		body.name = "StairDoorBody_%d" % fi
		body.sync_to_physics = false
		body.collision_layer = (1 << 0) | (1 << 1)
		body.collision_mask = 0
		body.set_meta("stair_door_idx", fi)
		pivot.add_child(body)
		var cs: CollisionShape3D = CollisionShape3D.new()
		var box: BoxShape3D = BoxShape3D.new()
		box.size = Vector3(1.44, 2.34, 0.18)
		cs.shape = box
		cs.position = Vector3(0.0, 1.17, -0.075) + hinge_off
		body.add_child(cs)
		_proxy_count += 1

		var wheel_body: StaticBody3D = StaticBody3D.new()
		wheel_body.name = "StairDoorWheelBody_%d" % fi
		wheel_body.collision_layer = 1 << 1
		wheel_body.collision_mask = 0
		wheel_body.set_meta("stair_door_idx", fi)
		wheel_pivot.add_child(wheel_body)
		var wcs: CollisionShape3D = CollisionShape3D.new()
		var wcyl: CylinderShape3D = CylinderShape3D.new()
		wcyl.radius = 0.24
		wcyl.height = 0.42
		wcs.shape = wcyl
		wcs.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		wheel_body.add_child(wcs)
		_proxy_count += 1

		_doors.append({
			"idx": fi,
			"y": fy,
			"root": door_root,
			"pivot": pivot,
			"wheel": wheel_pivot,
			"collider": body,
			"wheel_collider": wheel_body,
			"open_frac": 0.0,
			"swing_sign": 1.0,
			"wants_solid": false,
			"prev_rot_deg": 0.0,
			"ang_vel_smoothed": 0.0,
			"auto_armed": false,
			"entry_side": 0,
			"passed_through": false,
			"auto_timer": 0.0,
			"tween": null,
			"wheel_tween": null,
			"sfx_player": null,
			"hinge_player": null,
		})

	# F3 Lock Status Caged Beacon above the F3 stairwell door (inside stairwell facing +X)
	var beacon_scene: PackedScene = load(PATH_BEACON_GLB) as PackedScene
	var f3_beacon: Node3D = Node3D.new()
	f3_beacon.name = "F3LockPilotBeacon"
	f3_beacon.position = Vector3(2.80, 15.00 + 2.66, DOOR_PORTAL_Z_CENTER)
	f3_beacon.rotation_degrees = Vector3(0.0, 0.0, -90.0)
	f3_beacon.scale = Vector3(0.42, 0.42, 0.42)
	add_child(f3_beacon)
	if beacon_scene != null:
		var bi: Node3D = beacon_scene.instantiate() as Node3D
		bi.name = "F3PilotBeaconCAD"
		f3_beacon.add_child(bi)
		_apply_cad_slots(bi, {
			"cast_iron": _mat_cast_iron,
			"forged_steel": _mat_door_trim,
			"brass": _mat_brass,
			"bakelite": _mat_bakelite,
			"fresnel_glass": _f3_pilot_mat,
			"beacon_core": _f3_pilot_mat,
		})
	_f3_pilot_light = OmniLight3D.new()
	_f3_pilot_light.name = "F3PilotOmni"
	_f3_pilot_light.position = Vector3(3.08, 15.00 + 2.66, DOOR_PORTAL_Z_CENTER)
	_f3_pilot_light.light_color = Color("#ff2a2a")
	_f3_pilot_light.light_energy = 5.2
	_f3_pilot_light.omni_range = 7.2
	_f3_pilot_light.omni_attenuation = 1.45
	_f3_pilot_light.shadow_enabled = false
	_f3_pilot_light.light_volumetric_fog_energy = 0.85
	_f3_pilot_light.distance_fade_enabled = false
	add_child(_f3_pilot_light)


func _build_f3_card_reader() -> void:
	var cr_root: Node3D = Node3D.new()
	cr_root.name = "ClearanceCardReaderRoot"
	cr_root.position = CARD_READER_POS
	cr_root.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	add_child(cr_root)

	var cr_scene: PackedScene = load(PATH_CARD_READER_GLB) as PackedScene
	if cr_scene != null:
		var cr_cad: Node3D = cr_scene.instantiate() as Node3D
		cr_cad.name = "ClearanceCardReaderCAD"
		cr_root.add_child(cr_cad)
		_apply_cad_slots(cr_cad, {
			"cast_iron": _mat_cast_iron,
			"forged_steel": _mat_door_trim,
			"chrome_bezel": _mat_stainless,
			"brass": _mat_brass,
			"enamel_olive": _mat_olive_door,
			"bakelite": _mat_bakelite,
			"rubber_black": _mat_rubber,
			"galvanized_steel": _mat_galvanized,
			"jewel_red": _reader_red_mat,
			"jewel_green": _reader_green_mat,
		})

	# Recessed Nearest-Filtered SubViewport Mini Status Display inside ScreenFrame cavity
	_reader_vp = SubViewport.new()
	_reader_vp.name = "CardReaderCRTViewport"
	_reader_vp.size = Vector2i(256, 128)
	_reader_vp.transparent_bg = false
	_reader_vp.disable_3d = true
	_reader_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	cr_root.add_child(_reader_vp)

	_reader_drawer = _CardReaderCRTDrawer.new(_get_eng_font())
	_reader_drawer.name = "CardReaderCRTDrawer"
	_reader_vp.add_child(_reader_drawer)

	_reader_screen_mat = StandardMaterial3D.new()
	_reader_screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_reader_screen_mat.albedo_texture = _reader_vp.get_texture()
	_reader_screen_mat.albedo_color = Color.WHITE
	_reader_screen_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_reader_screen_mat.emission_enabled = true
	_reader_screen_mat.emission_texture = _reader_vp.get_texture()
	_reader_screen_mat.emission = Color.WHITE
	_reader_screen_mat.emission_energy_multiplier = 1.25

	_reader_screen_mesh = MeshInstance3D.new()
	_reader_screen_mesh.name = "CardReaderCRTScreen"
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.152, 0.072)
	_reader_screen_mesh.mesh = qm
	_reader_screen_mesh.material_override = _reader_screen_mat
	_reader_screen_mesh.position = Vector3(0.0, 0.092, 0.122)
	_reader_screen_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cr_root.add_child(_reader_screen_mesh)

	# Flush Label3D on ReaderPlaquePad (offset cleanly left of brass card slot guide)
	var r_lbl: Label3D = Label3D.new()
	r_lbl.name = "ReaderPlaqueLabel"
	r_lbl.text = "СКД-84  •  LVL 3"
	r_lbl.font = _get_eng_font()
	r_lbl.font_size = 24
	r_lbl.pixel_size = 0.00046
	r_lbl.modulate = Color("#ffb000")
	r_lbl.outline_size = 2
	r_lbl.outline_modulate = Color("#080a09")
	r_lbl.shaded = true
	r_lbl.position = Vector3(-0.018, 0.028, 0.125)
	cr_root.add_child(r_lbl)

	# Layer-2 Interactable Proxy for Card Reader
	_reader_body = StaticBody3D.new()
	_reader_body.name = "CardReaderInteractBody"
	_reader_body.collision_layer = (1 << 0) | (1 << 1)
	_reader_body.collision_mask = 0
	_reader_body.set_meta("stair_card_reader", true)
	cr_root.add_child(_reader_body)
	var rcs: CollisionShape3D = CollisionShape3D.new()
	var rbox: BoxShape3D = BoxShape3D.new()
	rbox.size = Vector3(0.32, 0.46, 0.16)
	rcs.shape = rbox
	rcs.position = Vector3(0.0, 0.0, 0.08)
	_reader_body.add_child(rcs)
	_proxy_count += 1

	# Above-reader etched instruction plaque mounted cleanly above conduit top on stairwell wall
	_add_plaque(
		self,
		"CardReaderInstructionPlaque",
		Vector3(2.77, 15.00 + 2.34, -37.54),
		Vector3(0.0, 90.0, 0.0),
		0.46,
		0.14,
		"CLEARANCE READER",
		"SWIPE LEVEL 3 CARD",
		Color("#ff4c3b"),
		false
	)


func _build_signage_and_lights() -> void:
	var sign_root: Node3D = Node3D.new()
	sign_root.name = "StairwellSignageAndLights"
	add_child(sign_root)

	# Floor elevation plaques on East wall facing West landings & tri-tone stairwell cage lighting
	for fi: int in range(FLOOR_DEFS.size()):
		var fdef: Dictionary = FLOOR_DEFS[fi]
		var fy: float = float(fdef["y"])
		var code: String = str(fdef["code"])
		var sub_txt: String = str(fdef["label"])
		var col: Color = Color("#ff4c3b") if fi == 3 else Color("#ffb000")
		_add_plaque(sign_root, "StairFloorPlaque_N_%d" % fi, Vector3(3.46, fy + 2.02, STAIR_Z_MIN + 0.02), Vector3.ZERO, 1.15, 0.24, "%s  •  OTM. %s" % [code, str(fdef["elev"])], sub_txt, col, true)

		# West Landing Ceiling Cage Lamp + OmniLight3D (warm sodium B1 -> tungsten F1/F2 -> dim F3 crimson climax)
		_spawn_cage_lamp(sign_root, "StairWestLamp_%d" % fi, Vector3(3.46, fy + 3.25, STAIR_Z_CENTER), Vector3(90.0, 0.0, 0.0), Vector3(1.25, 1.25, 1.25))
		var wl: OmniLight3D = OmniLight3D.new()
		wl.name = "StairWestLight_%d" % fi
		wl.position = Vector3(3.52, fy + 2.96, STAIR_Z_CENTER)
		var west_col: Color = Color("#ea913d") if fi == 0 else (Color("#d8925a") if fi == 3 else Color("#f0a458"))
		var west_e: float = 5.2 if fi == 0 else (2.6 if fi == 3 else 4.8)
		var west_vol: float = 0.42 if fi == 0 else (0.30 if fi == 3 else 0.34)
		wl.light_color = west_col
		wl.light_energy = west_e
		wl.omni_range = 7.4 if fi == 3 else 8.4
		wl.omni_attenuation = 1.32
		wl.shadow_enabled = false
		wl.light_volumetric_fog_energy = west_vol
		wl.distance_fade_enabled = false
		sign_root.add_child(wl)
		_facility_lights.append({"light": wl, "base": west_e})

		# East Mid-Landing Wall Cage Lamp + Sickly Soviet Mercury-Fluorescent Contrast (F1->F2 failing ballast)
		if fi < 3:
			var ym: float = fy + FLIGHT_RISE_Y
			var is_failing: bool = (fi == 1)
			var bulb_mat: Material = _mat_failing_lamp_bulb if is_failing else _mat_mercury_bulb
			_spawn_cage_lamp(sign_root, "StairEastLamp_%d" % fi, Vector3(STAIR_X_MAX - 0.01, ym + 2.25, STAIR_Z_CENTER), Vector3(0.0, -90.0, 0.0), Vector3(1.25, 1.25, 1.25), bulb_mat)
			var el: OmniLight3D = OmniLight3D.new()
			el.name = "StairEastLight_%d" % fi
			el.position = Vector3(STAIR_X_MAX - 0.34, ym + 2.20, STAIR_Z_CENTER)
			el.light_color = Color("#8cbba5")
			el.light_energy = 4.8
			el.omni_range = 8.0
			el.omni_attenuation = 1.32
			el.shadow_enabled = false
			el.light_volumetric_fog_energy = 0.36
			el.distance_fade_enabled = false
			sign_root.add_child(el)
			if is_failing:
				_failing_light = el
				_failing_base_energy = 4.8
			else:
				_facility_lights.append({"light": el, "base": 4.8})
			_add_plaque(sign_root, "MidLandingPlaque_%d" % fi, Vector3(STAIR_X_MAX - 0.02, ym + 1.65, STAIR_Z_CENTER), Vector3(0.0, -90.0, 0.0), 1.10, 0.22, "F%d ↑  |  ↓ %s" % [fi + 1, code], "SECTOR 84 STAIRWELL", Color("#ffb000"), false)

	# Subterranean cold damp sump rim fill beneath the B1->F1 flight
	var b1_sump: OmniLight3D = OmniLight3D.new()
	b1_sump.name = "StairB1SumpFill"
	b1_sump.position = Vector3(5.40, 0.95, -35.40)
	b1_sump.light_color = Color("#4f7da3")
	b1_sump.light_energy = 2.0
	b1_sump.omni_range = 6.8
	b1_sump.omni_attenuation = 1.60
	b1_sump.light_volumetric_fog_energy = 0.32
	b1_sump.shadow_enabled = false
	sign_root.add_child(b1_sump)
	_facility_lights.append({"light": b1_sump, "base": 2.0})


func _spawn_cage_lamp(parent: Node3D, l_name: String, pos: Vector3, rot_deg: Vector3, sc: Vector3, bulb_mat: Material = null) -> void:
	var lamp_scene: PackedScene = load(PATH_CAGE_LAMP_GLB) as PackedScene
	if lamp_scene == null:
		return
	var inst: Node3D = lamp_scene.instantiate() as Node3D
	inst.name = l_name
	inst.position = pos
	inst.rotation_degrees = rot_deg
	inst.scale = sc
	parent.add_child(inst)
	var active_bulb: Material = bulb_mat if bulb_mat != null else _mat_lamp_bulb
	_apply_cad_slots(inst, {
		"cast_iron": _mat_cast_iron,
		"chrome": _mat_stainless,
		"brass": _mat_brass,
		"glass_globe": active_bulb,
	})
	_disable_shadows_recursive(inst)


func _build_stairwell_atmosphere() -> void:
	var atmo_root: Node3D = Node3D.new()
	atmo_root.name = "StairwellAtmosphereRoot"
	add_child(atmo_root)

	# 1. Overhead Ventilation Skylight Louver Grate + Cold Overcast Downward Shadow Shaft (Y = 18.74)
	var louver_pos: Vector3 = Vector3(5.91, TOWER_Y_TOP - 0.06, STAIR_Z_CENTER)
	_add_box(atmo_root, "VentShaftFrame_N", Vector3(1.42, 0.12, 0.08), louver_pos + Vector3(0.0, 0.0, -0.50), _mat_cast_iron)
	_add_box(atmo_root, "VentShaftFrame_S", Vector3(1.42, 0.12, 0.08), louver_pos + Vector3(0.0, 0.0, 0.50), _mat_cast_iron)
	_add_box(atmo_root, "VentShaftFrame_W", Vector3(0.08, 0.12, 0.96), louver_pos + Vector3(-0.67, 0.0, 0.0), _mat_cast_iron)
	_add_box(atmo_root, "VentShaftFrame_E", Vector3(0.08, 0.12, 0.96), louver_pos + Vector3(0.67, 0.0, 0.0), _mat_cast_iron)
	for sl_i: int in range(5):
		var slat_z: float = -0.34 + float(sl_i) * 0.17
		_add_box(atmo_root, "VentShaftLouver_%d" % sl_i, Vector3(1.24, 0.024, 0.11), louver_pos + Vector3(0.0, -0.01, slat_z), _mat_cast_iron, Vector3(24.0, 0.0, 0.0))

	var skylight_glow: StandardMaterial3D = StandardMaterial3D.new()
	skylight_glow.albedo_color = Color("#4a6b88")
	skylight_glow.emission_enabled = true
	skylight_glow.emission = Color("#74a4cc")
	skylight_glow.emission_energy_multiplier = 1.45
	skylight_glow.roughness = 0.25
	var sky_diff: MeshInstance3D = _add_box(atmo_root, "VentShaftDiffuser", Vector3(1.26, 0.02, 0.92), louver_pos + Vector3(0.0, 0.045, 0.0), skylight_glow)
	sky_diff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var top_spot: SpotLight3D = SpotLight3D.new()
	top_spot.name = "StairTopVentSpot"
	top_spot.position = Vector3(5.91, TOWER_Y_TOP - 0.18, STAIR_Z_CENTER)
	top_spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	top_spot.light_color = Color("#74a4cc")
	top_spot.light_energy = 16.5
	top_spot.spot_range = 24.0
	top_spot.spot_angle = 36.0
	top_spot.spot_attenuation = 1.05
	top_spot.light_volumetric_fog_energy = 1.35
	top_spot.shadow_enabled = true
	top_spot.shadow_bias = 0.04
	atmo_root.add_child(top_spot)

	var gr_sh: Shader = load(PATH_GODRAY_SHADER) as Shader if ResourceLoader.exists(PATH_GODRAY_SHADER) else null
	if gr_sh != null:
		_shaft_godray_mat = ShaderMaterial.new()
		_shaft_godray_mat.shader = gr_sh
		_shaft_godray_mat.set_shader_parameter("ray_color", Color("#6f9ec4"))
		_shaft_godray_mat.set_shader_parameter("ray_core_color", Color("#a8cce8"))
		_shaft_godray_mat.set_shader_parameter("ray_intensity", 0.030)
		_shaft_godray_mat.set_shader_parameter("edge_falloff", 2.25)
		_shaft_godray_mat.set_shader_parameter("entry_fade_end", 0.16)
		_shaft_godray_mat.set_shader_parameter("length_falloff", 1.35)
		_shaft_godray_mat.set_shader_parameter("depth_fade_distance", 1.8)
		_shaft_godray_mat.set_shader_parameter("near_fade_start", 0.7)
		_shaft_godray_mat.set_shader_parameter("near_fade_end", 2.4)
		_shaft_godray_mat.set_shader_parameter("mullion_count", 5.0)
		_shaft_godray_mat.set_shader_parameter("mullion_contrast", 0.58)
		_shaft_godray_mat.set_shader_parameter("shaft_seed", 4.2)

		_shaft_godray_mesh = MeshInstance3D.new()
		_shaft_godray_mesh.name = "StairwellShaftGodray"
		_shaft_godray_mesh.mesh = _build_shaft_frustum_mesh(0.62, 0.46, 2.25, 1.55, 14.5, 24)
		_shaft_godray_mesh.material_override = _shaft_godray_mat
		_shaft_godray_mesh.position = Vector3(5.91, TOWER_Y_TOP - 0.14, STAIR_Z_CENTER)
		_shaft_godray_mesh.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		_shaft_godray_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		atmo_root.add_child(_shaft_godray_mesh)

	# 2. Weathered Concrete Water-Drip Streak & Capillary Tide Decals along Shaft Walls & B1 Base
	var drip_tex: ImageTexture = _make_stair_streak_decal_tex(64, 128, true)
	var tide_tex: ImageTexture = _make_stair_streak_decal_tex(128, 64, false)
	_owned_textures.append(drip_tex)
	_owned_textures.append(tide_tex)

	var drip_spots: Array[Dictionary] = [
		{"pos": Vector3(4.65, 2.95, STAIR_Z_MIN + 0.04), "sz": Vector3(1.6, 2.4, 0.35), "rot": Vector3(0.0, 0.0, 0.0)},
		{"pos": Vector3(6.85, 5.25, STAIR_Z_MAX - 0.04), "sz": Vector3(1.9, 2.6, 0.35), "rot": Vector3(0.0, 180.0, 0.0)},
		{"pos": Vector3(5.20, 8.20, STAIR_Z_MIN + 0.04), "sz": Vector3(1.7, 2.5, 0.35), "rot": Vector3(0.0, 0.0, 0.0)},
		{"pos": Vector3(6.50, 12.60, STAIR_Z_MAX - 0.04), "sz": Vector3(1.8, 2.4, 0.35), "rot": Vector3(0.0, 180.0, 0.0)},
		{"pos": Vector3(8.92, 6.50, -34.86), "sz": Vector3(0.35, 3.2, 1.15), "rot": Vector3(0.0, -90.0, 0.0)},
	]
	for di: int in range(drip_spots.size()):
		var ds: Dictionary = drip_spots[di]
		_spawn_stair_decal(atmo_root, "StairDripDecal_%d" % di, ds["pos"] as Vector3, ds["sz"] as Vector3, ds["rot"] as Vector3, drip_tex, 0.72)

	for ti: int in range(3):
		var tx: float = 3.80 + float(ti) * 2.15
		_spawn_stair_decal(atmo_root, "StairB1TideDecal_%d" % ti, Vector3(tx, 0.04, STAIR_Z_MIN + 0.28), Vector3(1.90, 0.42, 0.75), Vector3(-90.0, 0.0, 0.0), tide_tex, 0.78)

	# 3. Drifting Shaft Dust Motes & Steam Riser Condensation Wisp (gated off headless!)
	if DisplayServer.get_name() != "headless":
		var dust_tex: ImageTexture = _make_soft_radial_tex(24, Color(0.75, 0.84, 0.94, 1.0))
		_owned_textures.append(dust_tex)
		_dust_mat = StandardMaterial3D.new()
		_dust_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_dust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_dust_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		_dust_mat.albedo_color = Color(0.76, 0.85, 0.94, 0.24)
		_dust_mat.albedo_texture = dust_tex
		_dust_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED

		var dust_quad: QuadMesh = QuadMesh.new()
		dust_quad.size = Vector2(0.028, 0.028)
		dust_quad.material = _dust_mat

		_dust_particles = GPUParticles3D.new()
		_dust_particles.name = "StairwellShaftDustMotes"
		_dust_particles.position = Vector3(5.91, 9.40, STAIR_Z_CENTER)
		_dust_particles.amount = 95
		_dust_particles.lifetime = 11.0
		_dust_particles.preprocess = 8.0
		_dust_particles.visibility_aabb = AABB(Vector3(-3.4, -9.8, -2.0), Vector3(6.8, 19.6, 4.0))

		var dpm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		dpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		dpm.emission_box_extents = Vector3(2.4, 8.6, 1.35)
		dpm.direction = Vector3(0.08, -0.35, 0.05)
		dpm.spread = 45.0
		dpm.initial_velocity_min = 0.06
		dpm.initial_velocity_max = 0.16
		dpm.gravity = Vector3(0.0, -0.015, 0.0)
		dpm.turbulence_enabled = true
		dpm.turbulence_noise_strength = 0.25
		dpm.scale_min = 0.6
		dpm.scale_max = 1.4
		_dust_particles.process_material = dpm
		_dust_particles.draw_pass_1 = dust_quad
		atmo_root.add_child(_dust_particles)

		var st_sh: Shader = load(PATH_STEAM_SHADER) as Shader if ResourceLoader.exists(PATH_STEAM_SHADER) else null
		var b_tex: Texture2D = Sector84Volumetrics.load_steam_billow_tex() if st_sh != null else null
		if st_sh != null and b_tex != null:
			_steam_wisp_mat = ShaderMaterial.new()
			_steam_wisp_mat.shader = st_sh
			_steam_wisp_mat.set_shader_parameter("billow_tex", b_tex)
			_steam_wisp_mat.set_shader_parameter("steam_color_core", Color("#cbd7df"))
			_steam_wisp_mat.set_shader_parameter("steam_color_edge", Color("#566670"))
			_steam_wisp_mat.set_shader_parameter("ambient_floor_color", Color("#222b30"))
			_steam_wisp_mat.set_shader_parameter("density_multiplier", 0.34)
			_steam_wisp_mat.set_shader_parameter("max_alpha", 0.22)
			_steam_wisp_mat.set_shader_parameter("near_fade_start", 0.6)
			_steam_wisp_mat.set_shader_parameter("near_fade_end", 1.9)

			var wgrad: Gradient = Gradient.new()
			wgrad.offsets = PackedFloat32Array([0.0, 0.22, 0.72, 1.0])
			wgrad.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
			var wramp: GradientTexture1D = GradientTexture1D.new()
			wramp.gradient = wgrad

			var wquad: QuadMesh = QuadMesh.new()
			wquad.size = Vector2(0.85, 0.85)
			wquad.material = _steam_wisp_mat

			_steam_wisp_particles = GPUParticles3D.new()
			_steam_wisp_particles.name = "StairwellRiserSteamWisp"
			_steam_wisp_particles.position = Vector3(8.76, 2.35, -34.78)
			_steam_wisp_particles.amount = 14
			_steam_wisp_particles.lifetime = 3.8
			_steam_wisp_particles.preprocess = 3.5
			_steam_wisp_particles.visibility_aabb = AABB(Vector3(-1.5, -0.5, -1.5), Vector3(3.0, 3.6, 3.0))

			var wpm: ParticleProcessMaterial = ParticleProcessMaterial.new()
			wpm.direction = Vector3(-0.35, 1.0, -0.15)
			wpm.spread = 22.0
			wpm.initial_velocity_min = 0.28
			wpm.initial_velocity_max = 0.55
			wpm.gravity = Vector3(-0.08, 0.22, 0.0)
			wpm.scale_min = 0.55
			wpm.scale_max = 1.25
			wpm.color_ramp = wramp
			wpm.anim_offset_min = 0.0
			wpm.anim_offset_max = 1.0
			_steam_wisp_particles.process_material = wpm
			_steam_wisp_particles.draw_pass_1 = wquad
			atmo_root.add_child(_steam_wisp_particles)


func _spawn_stair_decal(parent: Node3D, d_name: String, pos: Vector3, sz: Vector3, rot_deg: Vector3, tex: Texture2D, mod_a: float) -> void:
	var dc: Decal = Decal.new()
	dc.name = d_name
	dc.position = pos
	dc.size = sz
	dc.rotation_degrees = rot_deg
	dc.texture_albedo = tex
	dc.modulate = Color(1.0, 1.0, 1.0, mod_a)
	dc.distance_fade_enabled = true
	dc.distance_fade_begin = 48.0
	dc.distance_fade_length = 12.0
	parent.add_child(dc)
	_stair_decals.append(dc)


func _make_stair_streak_decal_tex(w: int, h: int, is_vertical_drip: bool) -> ImageTexture:
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 8401 if is_vertical_drip else 8402
	for py: int in range(h):
		var v: float = float(py) / float(maxi(h - 1, 1))
		for px: int in range(w):
			var u: float = float(px) / float(maxi(w - 1, 1))
			var edge_x: float = sin(u * PI)
			var alpha: float = 0.0
			if is_vertical_drip:
				var col_wave: float = pow(maxf(0.0, sin(u * PI * 7.0 + sin(u * 19.0) * 0.6)), 2.2)
				var vert_env: float = pow(1.0 - v, 1.35) * smoothstep(0.0, 0.10, v)
				alpha = col_wave * vert_env * edge_x * (0.34 + 0.14 * sin(u * 41.0 + v * 9.0))
			else:
				var blotch: float = 0.5 + 0.5 * sin(u * 14.0 + cos(v * 9.0) * 1.4)
				var vert_band: float = sin(v * PI) * pow(1.0 - v, 0.7)
				alpha = blotch * vert_band * edge_x * 0.36
			var shade: Color = Color(0.11, 0.09, 0.07, clampf(alpha, 0.0, 0.55)) if is_vertical_drip else Color(0.06, 0.08, 0.07, clampf(alpha, 0.0, 0.50))
			img.set_pixel(px, py, shade)
	return ImageTexture.create_from_image(img)


func _make_soft_radial_tex(sz: int, tint: Color) -> ImageTexture:
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half: float = float(sz) * 0.5
	for py: int in range(sz):
		for px: int in range(sz):
			var dx: float = (float(px) + 0.5 - half) / half
			var dy: float = (float(py) + 0.5 - half) / half
			var r: float = sqrt(dx * dx + dy * dy)
			var a: float = clampf(1.0 - smoothstep(0.10, 0.96, r), 0.0, 1.0)
			img.set_pixel(px, py, Color(tint.r, tint.g, tint.b, a * a))
	return ImageTexture.create_from_image(img)


static func _build_shaft_frustum_mesh(rx0: float, ry0: float, rx1: float, ry1: float, length: float, segs: int = 24) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step_ang: float = TAU / float(segs)
	for i: int in range(segs):
		var a0: float = float(i) * step_ang
		var a1: float = float(i + 1) * step_ang
		var u0: float = float(i) / float(segs)
		var u1: float = float(i + 1) / float(segs)
		var c0: float = cos(a0)
		var s0: float = sin(a0)
		var c1: float = cos(a1)
		var s1: float = sin(a1)
		var p00: Vector3 = Vector3(c0 * rx0, s0 * ry0, 0.0)
		var p10: Vector3 = Vector3(c1 * rx0, s1 * ry0, 0.0)
		var p11: Vector3 = Vector3(c1 * rx1, s1 * ry1, -length)
		var p01: Vector3 = Vector3(c0 * rx1, s0 * ry1, -length)
		var slope_x: float = (rx1 - rx0) / maxf(length, 0.001)
		var slope_y: float = (ry1 - ry0) / maxf(length, 0.001)
		var rx_mid: float = maxf((rx0 + rx1) * 0.5, 0.01)
		var ry_mid: float = maxf((ry0 + ry1) * 0.5, 0.01)
		var n0: Vector3 = Vector3(c0 / rx_mid, s0 / ry_mid, (c0 * c0 * slope_x / rx_mid) + (s0 * s0 * slope_y / ry_mid)).normalized()
		var n1: Vector3 = Vector3(c1 / rx_mid, s1 / ry_mid, (c1 * c1 * slope_x / rx_mid) + (s1 * s1 * slope_y / ry_mid)).normalized()
		var ref_n: Vector3 = (n0 + n1).normalized()
		if (p10 - p00).cross(p11 - p00).dot(ref_n) > 0.0:
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)
			st.set_normal(n1); st.set_uv(Vector2(u1, 0.0)); st.add_vertex(p10)
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n0); st.set_uv(Vector2(u0, 1.0)); st.add_vertex(p01)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)
		else:
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n1); st.set_uv(Vector2(u1, 0.0)); st.add_vertex(p10)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)
			st.set_normal(n0); st.set_uv(Vector2(u0, 1.0)); st.add_vertex(p01)
	return st.commit()


func _spawn_local_bolts(parent: Node3D, m_name: String, xfs: Array[Transform3D], mat: Material) -> void:
	if xfs.is_empty():
		return
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = m_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.011
	cm.bottom_radius = 0.011
	cm.height = 0.016
	cm.radial_segments = 6
	mm.mesh = cm
	mm.instance_count = xfs.size()
	for i: int in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	_bolt_count += xfs.size()


func _flush_bolts() -> void:
	if not _iron_bolts.is_empty():
		_spawn_local_bolts(self, "StairwellIronBoltsMM", _iron_bolts, _mat_cast_iron)
	if not _brass_bolts.is_empty():
		_spawn_local_bolts(self, "StairwellBrassBoltsMM", _brass_bolts, _mat_brass)


func _refresh_f3_lock_visuals() -> void:
	var unlocked: bool = GameState.komrad_server_door_unlocked
	var denied: bool = (_reader_flash_mode == "DENIED" and _reader_flash_timer > 0.0)

	if _reader_red_mat != null:
		var red_on: bool = (not unlocked) or denied
		_reader_red_mat.albedo_color = Color("#8f1c18") if red_on else Color("#281212")
		_reader_red_mat.emission = Color("#ff2a2a")
		_reader_red_mat.emission_energy_multiplier = 3.2 if denied else (2.1 if red_on else 0.05)

	if _reader_green_mat != null:
		var grn_on: bool = unlocked and not denied
		_reader_green_mat.albedo_color = Color("#1d7a36") if grn_on else Color("#162218")
		_reader_green_mat.emission = Color("#33ff66")
		_reader_green_mat.emission_energy_multiplier = 2.2 if grn_on else 0.05

	if _f3_pilot_mat != null:
		_f3_pilot_mat.albedo_color = Color("#1d7a36") if unlocked else Color("#8f1c18")
		_f3_pilot_mat.emission = Color("#33ff66") if unlocked else Color("#ff2a2a")
		_f3_pilot_mat.emission_energy_multiplier = 1.8 if unlocked else 2.2

	if is_instance_valid(_f3_pilot_light):
		_f3_pilot_light.light_color = Color("#33ff66") if unlocked else Color("#ff2a2a")
		_f3_pilot_light.light_energy = 2.8 if unlocked else 5.2

	if is_instance_valid(_f3_lock_plaque_lbl):
		_f3_lock_plaque_lbl.modulate = Color("#33ff66") if unlocked else Color("#ff4c3b")
	if is_instance_valid(_f3_lock_plaque_sub):
		_f3_lock_plaque_sub.text = "UNLOCKED  •  CLEARANCE GRANTED" if unlocked else "LOCKED  •  CLEARANCE CARD REQ."

	if is_instance_valid(_reader_drawer):
		_reader_drawer.update_state(unlocked, _reader_flash_mode if _reader_flash_timer > 0.0 else "")
	if is_instance_valid(_reader_vp):
		_reader_vp.render_target_update_mode = SubViewport.UPDATE_ONCE


func _setup_audio() -> void:
	_rng.randomize()
	TurbineHallAudioRig3D.ensure_hall_reverb_bus()
	var bus_name: StringName = TurbineHallAudioRig3D.BUS_CORRIDOR_REVERB if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_CORRIDOR_REVERB) != -1 else &"Master"
	_door_wheel_streams = _load_variants(PATH_DOOR_WHEEL_SFX)
	_door_unlatch_streams = _load_variants(PATH_DOOR_UNLATCH_SFX)
	_door_seal_streams = _load_variants(PATH_DOOR_SEAL_HISS_SFX)
	_door_slam_streams = _load_variants(PATH_DOOR_SLAM_SFX)
	_door_stop_streams = _load_variants(PATH_DOOR_STOP_SFX)
	_door_blocked_streams = _load_variants(PATH_DOOR_BLOCKED_SFX)
	if ResourceLoader.exists(PATH_DOOR_HINGE_LOOP_SFX):
		var hs: AudioStream = load(PATH_DOOR_HINGE_LOOP_SFX) as AudioStream
		if hs is AudioStreamWAV:
			(hs as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		_door_hinge_stream = hs
	if ResourceLoader.exists(PATH_SFX_DENIED):
		_sfx_denied = load(PATH_SFX_DENIED) as AudioStream
	if ResourceLoader.exists(PATH_SFX_GRANTED):
		_sfx_granted = load(PATH_SFX_GRANTED) as AudioStream

	var playback_ok: bool = TurbineHallAudioRig3D.is_audio_playback_supported()

	# Cavernous vertical stairwell shaft room-tone & 50 Hz failing ballast hum (gated off headless/Dummy!)
	if playback_ok:
		if ResourceLoader.exists(PATH_STAIR_ROOM_TONE_SFX):
			var rts: AudioStream = load(PATH_STAIR_ROOM_TONE_SFX) as AudioStream
			if rts is AudioStreamWAV:
				(rts as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
			if rts != null:
				_room_tone_player = AudioStreamPlayer3D.new()
				_room_tone_player.name = "StairwellShaftRoomTone"
				_room_tone_player.position = Vector3(5.91, 8.50, STAIR_Z_CENTER)
				_room_tone_player.stream = rts
				_room_tone_player.bus = bus_name
				_room_tone_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
				_room_tone_player.unit_size = 6.5
				_room_tone_player.max_distance = 22.0
				_room_tone_player.volume_db = -19.0
				add_child(_room_tone_player)
				_room_tone_player.play()
		if ResourceLoader.exists(PATH_STAIR_HUM_SFX):
			var bhs: AudioStream = load(PATH_STAIR_HUM_SFX) as AudioStream
			if bhs is AudioStreamWAV:
				(bhs as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
			if bhs != null:
				_ballast_hum_player = AudioStreamPlayer3D.new()
				_ballast_hum_player.name = "StairwellBallastHum"
				_ballast_hum_player.position = Vector3(8.41, 9.45, STAIR_Z_CENTER)
				_ballast_hum_player.stream = bhs
				_ballast_hum_player.bus = bus_name
				_ballast_hum_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
				_ballast_hum_player.unit_size = 2.4
				_ballast_hum_player.max_distance = 12.0
				_ballast_hum_player.volume_db = -24.0
				add_child(_ballast_hum_player)
				_ballast_hum_player.play()
	for d_entry: Dictionary in _doors:
		var d_root: Node3D = d_entry.get("root") as Node3D
		if not is_instance_valid(d_root):
			continue
		var poly: AudioStreamPolyphonic = AudioStreamPolyphonic.new()
		poly.polyphony = 6
		var sp: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		sp.name = "StairDoorPolySFX"
		sp.position = Vector3(0.0, 1.35, -0.08)
		sp.stream = poly
		sp.bus = bus_name
		sp.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
		sp.unit_size = 2.6
		sp.max_distance = 18.0
		d_root.add_child(sp)
		if playback_ok:
			sp.play()
		d_entry["sfx_player"] = sp

		var hp: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		hp.name = "StairDoorHingeLoop"
		hp.position = Vector3(-0.73, 1.25, -0.17)
		hp.stream = _door_hinge_stream
		hp.bus = bus_name
		hp.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
		hp.unit_size = 2.2
		hp.max_distance = 16.0
		hp.volume_db = -60.0
		d_root.add_child(hp)
		d_entry["hinge_player"] = hp


func _load_variants(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		if ResourceLoader.exists(p):
			var s: AudioStream = load(p) as AudioStream
			if s != null:
				out.append(s)
	return out


func _play_door_sfx_pool(idx: int, pool: Array[AudioStream], vol_db: float, pitch: float) -> void:
	if Engine.is_editor_hint() or pool.is_empty() or idx < 0 or idx >= _doors.size():
		return
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var sp: AudioStreamPlayer3D = _doors[idx].get("sfx_player") as AudioStreamPlayer3D
	if not is_instance_valid(sp):
		return
	if not sp.playing:
		sp.play()
	var pb: AudioStreamPlaybackPolyphonic = sp.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(pool[_rng.randi_range(0, pool.size() - 1)], 0.0, vol_db, pitch)


func _play_reader_sfx(stream: AudioStream, vol_db: float, pitch: float) -> void:
	if Engine.is_editor_hint() or stream == null or _doors.size() <= 3:
		return
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var sp: AudioStreamPlayer3D = _doors[3].get("sfx_player") as AudioStreamPlayer3D
	if not is_instance_valid(sp):
		return
	if not sp.playing:
		sp.play()
	var pb: AudioStreamPlaybackPolyphonic = sp.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(stream, 0.0, vol_db, pitch)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	_ballast_time += delta
	if is_instance_valid(_failing_light):
		var mw_scale: float = clampf(GameState.facility_mw / 40.0, 0.03, 1.15)
		var ballast_factor: float = 0.80
		if not GameState.qa_smoke_mode:
			var wave: float = 0.5 + 0.5 * sin(_ballast_time * 3.1 + sin(_ballast_time * 7.3) * 0.6)
			var sag: float = 0.36 if sin(_ballast_time * 1.9 + cos(_ballast_time * 4.7)) > 0.90 else 1.0
			ballast_factor = clampf(lerpf(0.62, 1.0, wave) * sag, 0.32, 1.0)
		_failing_light.light_energy = _failing_base_energy * mw_scale * ballast_factor
		if _mat_failing_lamp_bulb != null:
			_mat_failing_lamp_bulb.emission_energy_multiplier = 1.35 * mw_scale * ballast_factor

	if _reader_flash_timer > 0.0:
		_reader_flash_timer = maxf(0.0, _reader_flash_timer - delta)
		if _reader_flash_timer <= 0.0:
			_reader_flash_mode = ""
			_refresh_f3_lock_visuals()

	if GameState.qa_smoke_mode:
		return

	var playback_ok: bool = TurbineHallAudioRig3D.is_audio_playback_supported()
	var op: CharacterBody3D = _find_operator_player()

	for idx: int in range(_doors.size()):
		var entry: Dictionary = _doors[idx]
		if bool(entry.get("wants_solid", false)) and _dragging_door_idx != idx:
			_request_restore_door_solid(entry)
		var pivot: Node3D = entry.get("pivot") as Node3D
		if not is_instance_valid(pivot):
			continue
		var cur_deg: float = pivot.rotation_degrees.y
		var prev_deg: float = float(entry.get("prev_rot_deg", 0.0))
		entry["prev_rot_deg"] = cur_deg
		var inst_vel: float = absf(cur_deg - prev_deg) / maxf(delta, 0.0001)
		var vel_sm: float = lerpf(float(entry.get("ang_vel_smoothed", 0.0)), inst_vel, clampf(delta * 14.0, 0.0, 1.0))
		entry["ang_vel_smoothed"] = vel_sm
		var hp: AudioStreamPlayer3D = entry.get("hinge_player") as AudioStreamPlayer3D
		if is_instance_valid(hp):
			if vel_sm > 5.0 and _dragging_door_idx != idx:
				hp.volume_db = lerpf(-24.0, -9.0, clampf(vel_sm / 120.0, 0.0, 1.0))
				if playback_ok and _door_hinge_stream != null and not hp.playing:
					hp.play()
			else:
				hp.volume_db = move_toward(hp.volume_db, -60.0, delta * 120.0)
				if hp.volume_db <= -59.5 and hp.playing:
					hp.stop()

		# Auto-close logic after player walks through & clears doorway
		if bool(entry.get("auto_armed", false)) and _dragging_door_idx != idx and op != null:
			var fy: float = float(entry.get("y", 0.0))
			if absf(op.global_position.y - fy) > 1.9 or absf(op.global_position.x - DOOR_WORLD_X) >= 1.90:
				if not _is_player_blocking_door_close(idx):
					var atimer: float = float(entry.get("auto_timer", 0.0)) + delta
					entry["auto_timer"] = atimer
					if atimer >= 1.8:
						entry["auto_armed"] = false
						_tween_door_to(idx, 0.0, true)
			else:
				entry["auto_timer"] = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return

	if event.is_action_pressed("interact"):
		var ray_pos: Vector2 = get_viewport().get_visible_rect().size * 0.5
		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			ray_pos = get_viewport().get_mouse_position()
		var hit_obj: Object = _raycast_target(ray_pos)
		if hit_obj != null:
			if hit_obj.has_meta("stair_card_reader"):
				interact_card_reader()
				get_viewport().set_input_as_handled()
				return
			if hit_obj.has_meta("stair_door_idx"):
				toggle_door(int(hit_obj.get_meta("stair_door_idx")))
				get_viewport().set_input_as_handled()
				return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var sp: Vector2 = mb.position
				if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
					sp = get_viewport().get_visible_rect().size * 0.5
				var hit_obj: Object = _raycast_target(sp)
				if hit_obj != null:
					if hit_obj.has_meta("stair_card_reader"):
						interact_card_reader()
						get_viewport().set_input_as_handled()
						return
					if hit_obj.has_meta("stair_door_idx"):
						_begin_door_drag(int(hit_obj.get_meta("stair_door_idx")))
						get_viewport().set_input_as_handled()
						return
			elif _dragging_door_idx >= 0:
				_end_door_drag()
				get_viewport().set_input_as_handled()
				return
	elif event is InputEventMouseMotion and _dragging_door_idx >= 0:
		_update_door_drag((event as InputEventMouseMotion).relative)
		get_viewport().set_input_as_handled()


func _raycast_target(screen_pos: Vector2) -> Object:
	var vp: Viewport = get_viewport()
	if vp == null:
		return null
	var cam: Camera3D = vp.get_camera_3d()
	if cam == null:
		return null
	var world: World3D = get_world_3d()
	if world == null:
		return null
	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * INTERACT_RANGE_M
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	var op: CharacterBody3D = _find_operator_player()
	if op != null:
		query.exclude = [op.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	var col: Object = hit.get("collider")
	if col != null and (col.has_meta("stair_door_idx") or col.has_meta("stair_card_reader")):
		return col
	return null


func _find_operator_player() -> CharacterBody3D:
	var p: Node = get_parent()
	if p != null:
		return p.get_node_or_null("OperatorPlayer") as CharacterBody3D
	return null


func _is_player_blocking_door_close(idx: int) -> bool:
	var op: CharacterBody3D = _find_operator_player()
	if op == null or idx < 0 or idx >= _doors.size():
		return false
	var fy: float = float(_doors[idx].get("y", 0.0))
	var p: Vector3 = op.global_position
	if absf(p.y - fy) > 1.8:
		return false
	return absf(p.x - 2.52) < 0.72 and absf(p.z - DOOR_PORTAL_Z_CENTER) < 0.88


func _is_player_overlapping_leaf(col_body: CollisionObject3D, op: CharacterBody3D) -> bool:
	if col_body == null or not is_instance_valid(col_body) or op == null:
		return false
	var cs: CollisionShape3D = null
	for ch: Node in col_body.get_children():
		if ch is CollisionShape3D:
			cs = ch as CollisionShape3D
			break
	if cs == null or not (cs.shape is BoxShape3D):
		return false
	var half_ext: Vector3 = (cs.shape as BoxShape3D).size * 0.5 + Vector3(0.42, 0.25, 0.42)
	var local_p: Vector3 = cs.global_transform.affine_inverse() * (op.global_position + Vector3(0.0, 0.90, 0.0))
	return absf(local_p.x) <= half_ext.x and absf(local_p.y) <= half_ext.y and absf(local_p.z) <= half_ext.z


func _set_door_leaf_solid(entry: Dictionary, solid: bool) -> void:
	var body: CollisionObject3D = entry.get("collider") as CollisionObject3D
	if body != null and is_instance_valid(body):
		body.collision_layer = ((1 << 0) | (1 << 1)) if solid else (1 << 1)


func _request_restore_door_solid(entry: Dictionary) -> void:
	var op: CharacterBody3D = _find_operator_player()
	var col_b: CollisionObject3D = entry.get("collider") as CollisionObject3D
	if _is_player_overlapping_leaf(col_b, op):
		entry["wants_solid"] = true
		_set_door_leaf_solid(entry, false)
	else:
		entry["wants_solid"] = false
		_set_door_leaf_solid(entry, true)


func _compute_door_open_screen_dir(idx: int) -> Vector2:
	var cam: Camera3D = get_viewport().get_camera_3d()
	var pivot: Node3D = _doors[idx].get("pivot") as Node3D if idx >= 0 and idx < _doors.size() else null
	if cam == null or pivot == null:
		return Vector2.LEFT
	var swing_sign: float = float(_doors[idx].get("swing_sign", 1.0))
	var open_world_dir: Vector3 = (-pivot.global_transform.basis.z * swing_sign).normalized()
	var right_dot: float = open_world_dir.dot(cam.global_transform.basis.x)
	var push_dot: float = open_world_dir.dot(-cam.global_transform.basis.z)
	var d2: Vector2 = Vector2(right_dot, -push_dot)
	return d2.normalized() if d2.length_squared() > 0.0001 else Vector2.LEFT


func _begin_door_drag(idx: int) -> void:
	if idx < 0 or idx >= _doors.size():
		return
	if is_door_locked(idx):
		_trigger_locked_door_feedback(idx)
		return
	var entry: Dictionary = _doors[idx]
	_kill_door_tweens(entry)
	if float(entry.get("open_frac", 0.0)) < 0.08:
		entry["swing_sign"] = 1.0
	entry["wants_solid"] = false
	_set_door_leaf_solid(entry, false)
	_dragging_door_idx = idx
	_drag_seal_armed = float(entry.get("open_frac", 0.0)) <= 0.06
	_drag_screen_dir = _compute_door_open_screen_dir(idx)
	_play_door_sfx_pool(idx, _door_unlatch_streams, -4.0, 0.96)


func _update_door_drag(relative: Vector2) -> void:
	var idx: int = _dragging_door_idx
	if idx < 0 or idx >= _doors.size():
		return
	var entry: Dictionary = _doors[idx]
	_drag_screen_dir = _drag_screen_dir.lerp(_compute_door_open_screen_dir(idx), 0.25).normalized()
	var delta_frac: float = relative.dot(_drag_screen_dir) / DOOR_DRAG_PIXELS
	var cur_frac: float = float(entry.get("open_frac", 0.0))
	var min_frac: float = 0.56 if (_is_player_blocking_door_close(idx) and cur_frac >= 0.52) else 0.0
	var next_frac: float = clampf(cur_frac + delta_frac, min_frac, 1.0)
	entry["open_frac"] = next_frac
	if _drag_seal_armed and cur_frac <= 0.06 and next_frac > 0.06:
		_drag_seal_armed = false
		_play_door_sfx_pool(idx, _door_wheel_streams, -3.5, 1.02)
		_play_door_sfx_pool(idx, _door_seal_streams, -4.5, 1.0)
	elif next_frac <= 0.02:
		_drag_seal_armed = true
	var swing_sign: float = float(entry.get("swing_sign", 1.0))
	var pivot: Node3D = entry.get("pivot") as Node3D
	var wheel: Node3D = entry.get("wheel") as Node3D
	if is_instance_valid(pivot):
		pivot.rotation_degrees.y = lerpf(0.0, DOOR_MAX_DEG, next_frac) * swing_sign
	if is_instance_valid(wheel):
		wheel.rotation_degrees.z = lerpf(0.0, 210.0, clampf(next_frac / 0.14, 0.0, 1.0))


func _end_door_drag() -> void:
	var idx: int = _dragging_door_idx
	_dragging_door_idx = -1
	if idx < 0 or idx >= _doors.size():
		return
	var entry: Dictionary = _doors[idx]
	var cur_frac: float = float(entry.get("open_frac", 0.0))
	var target_frac: float = cur_frac
	if cur_frac < 0.18:
		target_frac = 0.0
	elif cur_frac > 0.88:
		target_frac = DOOR_DEFAULT_DEG / DOOR_MAX_DEG
	_tween_door_to(idx, target_frac, false)


func _tween_door_to(idx: int, target_frac: float, is_auto: bool) -> void:
	if idx < 0 or idx >= _doors.size():
		return
	var entry: Dictionary = _doors[idx]
	_kill_door_tweens(entry)
	var prev_frac: float = get_door_open_frac(idx)
	if prev_frac < 0.08 and target_frac > 0.08:
		entry["swing_sign"] = 1.0
	var swing_sign: float = float(entry.get("swing_sign", 1.0))
	entry["wants_solid"] = false
	_set_door_leaf_solid(entry, false)
	entry["open_frac"] = target_frac
	var pivot: Node3D = entry.get("pivot") as Node3D
	var wheel: Node3D = entry.get("wheel") as Node3D
	var dur: float = 0.44 if is_auto else 0.30
	if is_instance_valid(pivot):
		var tw: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(pivot, "rotation_degrees:y", lerpf(0.0, DOOR_MAX_DEG, target_frac) * swing_sign, dur)
		if target_frac <= 0.01:
			entry["auto_armed"] = false
			tw.tween_callback(_play_door_sfx_pool.bind(idx, _door_slam_streams, -1.0, 0.96))
			tw.tween_callback(_play_door_sfx_pool.bind(idx, _door_unlatch_streams, -3.0, 0.90))
			tw.tween_callback(_on_stair_door_motion_done.bind(idx))
		else:
			entry["auto_armed"] = true
			entry["auto_timer"] = 0.0
			if prev_frac <= 0.06:
				_play_door_sfx_pool(idx, _door_wheel_streams, -3.5, 1.0)
				_play_door_sfx_pool(idx, _door_seal_streams, -4.5, 1.0)
			if absf(target_frac - prev_frac) > 0.04:
				tw.tween_callback(_play_door_sfx_pool.bind(idx, _door_stop_streams, -3.5, 0.98))
			tw.tween_callback(_on_stair_door_motion_done.bind(idx))
		entry["tween"] = tw
	else:
		_request_restore_door_solid(entry)
	if is_instance_valid(wheel):
		var wtw: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		wtw.tween_property(wheel, "rotation_degrees:z", 0.0 if target_frac <= 0.01 else 210.0, 0.24)
		entry["wheel_tween"] = wtw


func _on_stair_door_motion_done(idx: int) -> void:
	if idx >= 0 and idx < _doors.size():
		_request_restore_door_solid(_doors[idx])


func _trigger_locked_door_feedback(idx: int) -> void:
	if idx < 0 or idx >= _doors.size():
		return
	var entry: Dictionary = _doors[idx]
	_kill_door_tweens(entry)
	var wheel: Node3D = entry.get("wheel") as Node3D
	if is_instance_valid(wheel):
		var wtw: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		wtw.tween_property(wheel, "rotation_degrees:z", 12.0, 0.06)
		wtw.tween_property(wheel, "rotation_degrees:z", -6.0, 0.06)
		wtw.tween_property(wheel, "rotation_degrees:z", 0.0, 0.08)
		entry["wheel_tween"] = wtw
	_play_door_sfx_pool(idx, _door_blocked_streams, -3.5, 0.96)
	_play_reader_sfx(_sfx_denied, -7.0, 1.0)
	_reader_flash_timer = 2.4
	_reader_flash_mode = "DENIED"
	_refresh_f3_lock_visuals()


func _kill_door_tweens(entry: Dictionary) -> void:
	var tw: Tween = entry.get("tween") as Tween
	if tw != null and tw.is_valid():
		tw.kill()
	entry["tween"] = null
	var wtw: Tween = entry.get("wheel_tween") as Tween
	if wtw != null and wtw.is_valid():
		wtw.kill()
	entry["wheel_tween"] = null
