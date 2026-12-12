@tool
class_name Sector84Elevator3D
extends Node3D

## Sector 84 1984 Soviet Industrial Service Elevator embedded into the East wall of Bay 3 of the
## North Connecting Hallway (Z = -40.62..-39.38) between Turbine Hall and Reactor Hall.
## Serves 4 floors:
##   0 (Y = 0.00m):  Reactor/Turbine Hall — Sub Floor Level (North Connecting Hallway)
##   1 (Y = 5.00m):  Floor 1 — Lobby (simple empty test room)
##   2 (Y = 10.00m): Floor 2 — Control Room A (simple empty test room)
##   3 (Y = 15.00m): Floor 3 — Server Room (Clearance Level 3 Needed, simple empty test room)

enum ElevState {
	IDLE_OPEN,
	CLOSING_DOORS,
	MOVING,
	OPENING_DOORS,
}

const PORTAL_Z_MIN: float = -40.62
const PORTAL_Z_MAX: float = -39.38
const PORTAL_Z_CENTER: float = -40.00
const PORTAL_WIDTH: float = 1.24
const PORTAL_HEIGHT: float = 2.38

const SHAFT_X_MIN: float = 2.76
const SHAFT_X_MAX: float = 5.26
const SHAFT_Z_MIN: float = -40.78
const SHAFT_Z_MAX: float = -38.64
const SHAFT_Y_BOT: float = -1.20
const SHAFT_Y_TOP: float = 20.40

const CAB_X_MIN: float = 2.94
const CAB_X_MAX: float = 5.14
const CAB_Z_MIN: float = -40.68
const CAB_Z_MAX: float = -38.74
const CAB_HEIGHT: float = 2.58

const ROOM_X_MIN: float = -4.20
const ROOM_X_MAX: float = 2.20
const ROOM_Z_MIN: float = -42.50
const ROOM_Z_MAX: float = -37.50
const ROOM_HEIGHT: float = 3.40

const DOOR_SLIDE_LEAD_M: float = 1.22
const DOOR_SLIDE_FOLLOW_M: float = 0.61
const DOOR_DURATION_SEC: float = 0.68
const CAB_MAX_SPEED_MPS: float = 2.40
const CAB_ACCEL_MPS2: float = 3.00
const CAB_JERK_MPS3: float = 12.0
const INTERACT_RANGE_M: float = 4.20

const MAT_DIR: String = "res://modules/turbine_hall/materials/"
const PATH_CAGE_LAMP_GLB: String = "res://assets/models/shared/soviet_bulkhead_cage_lamp.glb"
const PATH_ELEV_LANDING_PORTAL_GLB: String = "res://assets/models/shared/soviet_elevator_landing_portal.glb"
const PATH_ELEV_DOOR_LEAF_GLB: String = "res://assets/models/shared/soviet_elevator_sliding_door_leaf.glb"
const PATH_ELEV_CAB_INTERIOR_GLB: String = "res://assets/models/shared/soviet_elevator_cab_interior.glb"
const PATH_ELEV_CAB_CONSOLE_GLB: String = "res://assets/models/shared/soviet_elevator_cab_console.glb"
const PATH_SERVER_ROOM_SCENE: String = "res://modules/server_room/KomradServerRoom3D.tscn"
const PATH_CONTROL_ROOM_SCENE: String = "res://modules/control_room/ControlRoomA3D.tscn"
const PATH_LOBBY_SCENE: String = "res://modules/lobby/LobbyFloor13D.tscn"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_PLATE_DIFF: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_diff_2k.png"
const PATH_PLATE_NOR: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_nor_gl_2k.png"
const PATH_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_arm_2k.png"
const PATH_PLATE02_DIFF: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_diff_2k.png"
const PATH_PLATE02_NOR: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_PLATE02_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"

const PATH_SFX_BUTTON_1: String = "res://assets/audio/reactor/rzm_contactor_clack_v01.wav"
const PATH_SFX_BUTTON_2: String = "res://assets/audio/reactor/rzm_contactor_clack_v02.wav"
const PATH_SFX_MOTOR_LOOP: String = "res://assets/audio/reactor/rzm_winch_groan_loop.wav"
const PATH_SFX_LATCH: String = "res://assets/audio/turbine_hall/hv_knife_clank_v01.wav"
const PATH_SFX_CHIME: String = "res://assets/audio/reactor/elevator_arrival_chime_v01.wav"
const PATH_SFX_DENIED: String = "res://assets/audio/reactor/elevator_denied_buzz_v01.wav"
const PATH_SFX_DOOR_SLIDE_LOOP: String = "res://assets/audio/doors/elevator_door_slide_loop.wav"
const PATH_SFX_DOOR_OPEN_LATCH: Array[String] = [
	"res://assets/audio/doors/elevator_door_open_latch_v01.wav",
	"res://assets/audio/doors/elevator_door_open_latch_v02.wav",
]
const PATH_SFX_DOOR_CLOSE_CLUNK: Array[String] = [
	"res://assets/audio/doors/elevator_door_close_clunk_v01.wav",
	"res://assets/audio/doors/elevator_door_close_clunk_v02.wav",
]

const FLOOR_DEFS: Array[Dictionary] = [
	{
		"index": 0,
		"code": "B1",
		"y": 0.00,
		"short": "SUB FLOOR",
		"title": "REACTOR/TURBINE HALL",
		"sub": "SUB FLOOR LEVEL",
		"full_name": "Reactor/Turbine Hall Sub Floor Level",
		"req_clearance": 1,
		"build_room": false,
	},
	{
		"index": 1,
		"code": "F1",
		"y": 5.00,
		"short": "FLOOR 1",
		"title": "FLOOR 1  -  LOBBY",
		"sub": "MINATOM-84 LOBBY",
		"full_name": "Floor 1 Lobby",
		"req_clearance": 1,
		"build_room": true,
	},
	{
		"index": 2,
		"code": "F2",
		"y": 10.00,
		"short": "FLOOR 2",
		"title": "FLOOR 2  -  CONTROL ROOM A",
		"sub": "БЩУ-4 CONTROL",
		"full_name": "Floor 2 Control Room A",
		"req_clearance": 1,
		"build_room": true,
	},
	{
		"index": 3,
		"code": "F3",
		"y": 15.00,
		"short": "FLOOR 3",
		"title": "FLOOR 3  -  SERVER ROOM",
		"sub": "CLEARANCE LEVEL 3 NEEDED",
		"full_name": "Floor 3 Server Room",
		"req_clearance": 3,
		"build_room": true,
	},
]

var _mat_wall_concrete: Material
var _mat_ceiling_concrete: Material
var _mat_rib_concrete: Material
var _mat_floor_wet: Material
var _mat_dado_green: Material
var _mat_stripe_ochre: Material
var _mat_door_armor: Material
var _mat_door_trim: Material
var _mat_cast_iron: Material
var _mat_dark_steel: Material
var _mat_tread_plate: Material
var _mat_brass: Material
var _mat_stainless: Material
var _mat_bakelite: Material
var _mat_rubber: Material
var _mat_plaque: Material
var _mat_chevron: Material
var _mat_glass: Material
var _mat_cab_armor: Material
var _mat_cab_trim: Material
var _mat_cab_iron: Material
var _mat_cab_floor: StandardMaterial3D
var _mat_cab_console_face: StandardMaterial3D
var _mat_cab_vision_glass: StandardMaterial3D
var _mat_alarm_red: Material
var _mat_lamp_bulb: StandardMaterial3D
var _mat_jewel_green: StandardMaterial3D
var _mat_jewel_amber: StandardMaterial3D
var _mat_jewel_red: StandardMaterial3D
var _mat_jewel_off: StandardMaterial3D

var _static_body: StaticBody3D = null
var _proxy_count: int = 0
var _iron_bolts: Array[Transform3D] = []
var _brass_bolts: Array[Transform3D] = []
var _cab_iron_bolts: Array[Transform3D] = []
var _cab_brass_bolts: Array[Transform3D] = []
var _bolt_count: int = 0

var _cab_body: StaticBody3D = null
var _cab_doors: Dictionary = {}
var _hoist_cables: Array[MeshInstance3D] = []
var _landing_doors: Array[Dictionary] = []
var _landing_floor_labels: Array[Label3D] = []
var _landing_up_mats: Array[StandardMaterial3D] = []
var _landing_down_mats: Array[StandardMaterial3D] = []
var _facility_lights: Array[Dictionary] = []
var _floor_landings: Dictionary = {}  # int floor_idx -> Node3D
var _loaded_floor_idx: int = 0
var _loaded_floor_node: Node3D = null
var _active_floor_lights: Array[Dictionary] = []
var _floor_occluders: Array[OccluderInstance3D] = []
var _base_proxy_count: int = 0
var _loaded_floor_proxy_count: int = 0

var _controls: Dictionary = {}  # ctrl_id -> Dictionary
var _control_order: Array[String] = []
var _hovered_ctrl_id: String = ""
var _key_pivot: Node3D = null
var _key_tween: Tween = null
var _key_jewel_mat: StandardMaterial3D = null

var _crt_vp: SubViewport = null
var _crt_drawer: _ElevatorCRTDrawer = null
var _crt_mat: StandardMaterial3D = null
var _crt_mesh: MeshInstance3D = null
var _crt_dirty: bool = true

var _state: ElevState = ElevState.IDLE_OPEN
var _current_floor: int = 0
var _target_floor: int = 0
var _cab_y: float = 0.0
var _cab_vel_y: float = 0.0
var _cab_accel_y: float = 0.0
var _doors_open_frac: float = 1.0
var _door_tween: Tween = null
var _denied_flash_timer: float = 0.0
var _denied_floor: int = -1
var _status_banner: String = "DOORS OPEN - SELECT FLOOR"

var _sfx_poly_player: AudioStreamPlayer3D = null
var _sfx_poly: AudioStreamPolyphonic = null
var _sfx_motor_player: AudioStreamPlayer3D = null
var _sfx_door_slide_player: AudioStreamPlayer3D = null
var _motor_fade_tween: Tween = null
var _sfx_streams: Dictionary = {}
var _stream_door_slide: AudioStream = null
var _door_open_latch_variants: Array[AudioStream] = []
var _door_close_clunk_variants: Array[AudioStream] = []
var _prev_doors_open_frac: float = 1.0
var _door_slide_vel_smoothed: float = 0.0
var _door_slide_dir: float = 0.0
var _sfx_rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _eng_font: SystemFont = null
var _kremlin_font: Font = null


class _ElevatorCRTDrawer extends Control:
	var _font: Font = null
	var _floor_code: String = "B1"
	var _floor_title: String = "REACTOR/TURBINE HALL"
	var _status_line: String = "DOORS OPEN"
	var _direction: int = 0
	var _clearance: int = 1
	var _denied: bool = false

	func _init(p_font: Font) -> void:
		_font = p_font
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func update_display(
		floor_code: String,
		floor_title: String,
		status_line: String,
		direction: int,
		clearance: int,
		denied: bool
	) -> void:
		_floor_code = floor_code
		_floor_title = floor_title
		_status_line = status_line
		_direction = direction
		_clearance = clearance
		_denied = denied
		queue_redraw()

	func _draw() -> void:
		var sz: Vector2 = size
		draw_rect(Rect2(Vector2.ZERO, sz), Color("#051409"))
		draw_rect(Rect2(Vector2(4, 4), sz - Vector2(8, 8)), Color("#1d6e35"), false, 2.0)
		for sy: int in range(6, int(sz.y) - 6, 4):
			draw_line(Vector2(6, float(sy)), Vector2(sz.x - 6, float(sy)), Color(0.0, 0.0, 0.0, 0.22), 1.0)

		if _font == null:
			return

		var phos: Color = Color("#ff3b2f") if _denied else Color("#33ff66")
		var amber: Color = Color("#ffb000")
		var arrow_str: String = "▲" if _direction > 0 else ("▼" if _direction < 0 else "●")
		draw_string(_font, Vector2(18, 56), "%s %s" % [arrow_str, _floor_code], HORIZONTAL_ALIGNMENT_LEFT, -1, 44, phos)
		draw_string(
			_font,
			Vector2(18, 42),
			"CLEARANCE LVL %d" % _clearance,
			HORIZONTAL_ALIGNMENT_RIGHT,
			sz.x - 36.0,
			22,
			Color("#33ff66") if _clearance >= 3 else amber
		)
		draw_string(_font, Vector2(18, 96), _floor_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#b9f7c9"))
		draw_string(_font, Vector2(18, 134), _status_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, phos if _denied else amber)


func _ready() -> void:
	_unload_upper_floor()
	for existing: Node in get_children():
		existing.queue_free()

	_proxy_count = 0
	_base_proxy_count = 0
	_loaded_floor_proxy_count = 0
	_bolt_count = 0
	_iron_bolts.clear()
	_brass_bolts.clear()
	_cab_iron_bolts.clear()
	_cab_brass_bolts.clear()
	_landing_doors.clear()
	_landing_floor_labels.clear()
	_landing_up_mats.clear()
	_landing_down_mats.clear()
	_facility_lights.clear()
	_floor_landings.clear()
	_active_floor_lights.clear()
	_floor_occluders.clear()
	_controls.clear()
	_control_order.clear()
	_hovered_ctrl_id = ""
	_cab_doors.clear()
	_hoist_cables.clear()
	_state = ElevState.IDLE_OPEN
	_current_floor = 0
	_target_floor = 0
	_cab_y = 0.0
	_cab_vel_y = 0.0
	_cab_accel_y = 0.0
	_doors_open_frac = 1.0
	_denied_flash_timer = 0.0
	_denied_floor = -1

	process_physics_priority = -20

	if not is_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		add_to_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES)

	_init_materials()
	_setup_static_body()
	_build_shaft_and_mechanics()
	_build_landings_and_test_rooms()
	_build_moving_cab()
	_flush_static_bolts()
	_base_proxy_count = _proxy_count
	_apply_cab_and_door_transforms()
	_update_indicators()

	if not Engine.is_editor_hint():
		_setup_audio()
		if not SignalBus.security_clearance_changed.is_connected(_on_clearance_changed):
			SignalBus.security_clearance_changed.connect(_on_clearance_changed)


func _exit_tree() -> void:
	_unload_upper_floor()
	_floor_landings.clear()
	if not Engine.is_editor_hint() and SignalBus.security_clearance_changed.is_connected(_on_clearance_changed):
		SignalBus.security_clearance_changed.disconnect(_on_clearance_changed)
	if _door_tween != null and _door_tween.is_valid():
		_door_tween.kill()
	_door_tween = null
	if _key_tween != null and _key_tween.is_valid():
		_key_tween.kill()
	_key_tween = null
	if _motor_fade_tween != null and _motor_fade_tween.is_valid():
		_motor_fade_tween.kill()
	_motor_fade_tween = null
	for cid: String in _controls.keys():
		var entry: Dictionary = _controls[cid] as Dictionary
		var tw: Tween = entry.get("tween") as Tween
		if tw != null and tw.is_valid():
			tw.kill()
	_controls.clear()
	_control_order.clear()
	_hovered_ctrl_id = ""

	if is_instance_valid(_crt_mesh):
		_crt_mesh.material_override = null
		_crt_mesh.mesh = null
	_crt_mesh = null
	if _crt_mat != null:
		_crt_mat.albedo_texture = null
		_crt_mat.emission_texture = null
	_crt_mat = null
	_crt_drawer = null
	_crt_vp = null

	if is_instance_valid(_sfx_poly_player):
		_sfx_poly_player.stop()
		_sfx_poly_player.stream = null
	_sfx_poly_player = null
	_sfx_poly = null
	if is_instance_valid(_sfx_motor_player):
		_sfx_motor_player.stop()
		_sfx_motor_player.stream = null
	_sfx_motor_player = null
	if is_instance_valid(_sfx_door_slide_player):
		_sfx_door_slide_player.stop()
		_sfx_door_slide_player.stream = null
	_sfx_door_slide_player = null
	_stream_door_slide = null
	_door_open_latch_variants.clear()
	_door_close_clunk_variants.clear()
	_sfx_streams.clear()

	_landing_doors.clear()
	_landing_floor_labels.clear()
	_landing_up_mats.clear()
	_landing_down_mats.clear()
	_facility_lights.clear()
	_cab_doors.clear()
	_hoist_cables.clear()
	_cab_body = null
	_static_body = null
	_key_pivot = null
	_key_jewel_mat = null
	_iron_bolts.clear()
	_brass_bolts.clear()
	_cab_iron_bolts.clear()
	_cab_brass_bolts.clear()
	_mat_wall_concrete = null
	_mat_ceiling_concrete = null
	_mat_rib_concrete = null
	_mat_floor_wet = null
	_mat_dado_green = null
	_mat_stripe_ochre = null
	_mat_door_armor = null
	_mat_door_trim = null
	_mat_cast_iron = null
	_mat_dark_steel = null
	_mat_tread_plate = null
	_mat_brass = null
	_mat_stainless = null
	_mat_bakelite = null
	_mat_rubber = null
	_mat_plaque = null
	_mat_chevron = null
	_mat_glass = null
	_mat_cab_armor = null
	_mat_cab_trim = null
	_mat_cab_iron = null
	if _mat_cab_floor != null:
		_mat_cab_floor.albedo_texture = null
		_mat_cab_floor.normal_texture = null
		_mat_cab_floor.ao_texture = null
		_mat_cab_floor.roughness_texture = null
	_mat_cab_floor = null
	if _mat_cab_console_face != null:
		_mat_cab_console_face.albedo_texture = null
		_mat_cab_console_face.normal_texture = null
		_mat_cab_console_face.ao_texture = null
		_mat_cab_console_face.roughness_texture = null
	_mat_cab_console_face = null
	_mat_cab_vision_glass = null
	_mat_alarm_red = null
	_mat_lamp_bulb = null
	_mat_jewel_green = null
	_mat_jewel_amber = null
	_mat_jewel_red = null
	_mat_jewel_off = null


func is_dragging() -> bool:
	return false


func cancel_drag() -> void:
	pass


func get_current_floor() -> int:
	return _current_floor


func get_state_name() -> String:
	match _state:
		ElevState.IDLE_OPEN:
			return "IDLE_OPEN"
		ElevState.CLOSING_DOORS:
			return "CLOSING_DOORS"
		ElevState.MOVING:
			return "MOVING"
		ElevState.OPENING_DOORS:
			return "OPENING_DOORS"
	return "UNKNOWN"


func is_doors_open() -> bool:
	return _doors_open_frac > 0.90 and _state == ElevState.IDLE_OPEN


func get_collision_proxy_count() -> int:
	return _base_proxy_count + _loaded_floor_proxy_count


func get_bolt_instance_count() -> int:
	return _bolt_count


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_loaded_upper_floor() -> int:
	return _loaded_floor_idx


func get_loaded_upper_floor_node() -> Node3D:
	return _loaded_floor_node


func get_target_floor() -> int:
	return _target_floor


func apply_facility_power_scale(sodium_scale: float) -> void:
	for entry: Dictionary in _active_floor_lights:
		var light_node: Light3D = entry.get("light") as Light3D
		if is_instance_valid(light_node):
			light_node.light_energy = float(entry.get("base", 1.0)) * sodium_scale
		if entry.has("mat"):
			var f_mat: StandardMaterial3D = entry.get("mat") as StandardMaterial3D
			if f_mat != null:
				f_mat.emission_energy_multiplier = float(entry.get("base_em", 2.4)) * sodium_scale


func ensure_floor_loaded(floor_idx: int) -> void:
	var idx: int = clampi(floor_idx, 0, FLOOR_DEFS.size() - 1)
	if idx == _loaded_floor_idx:
		return

	_unload_upper_floor()
	if idx <= 0:
		return

	var landing: Node3D = _floor_landings.get(idx) as Node3D
	if not is_instance_valid(landing):
		return

	var floor_scene_path: String = ""
	var floor_node_name: String = ""
	if idx == 1:
		floor_scene_path = PATH_LOBBY_SCENE
		floor_node_name = "LobbyFloor13D"
	elif idx == 2:
		floor_scene_path = PATH_CONTROL_ROOM_SCENE
		floor_node_name = "ControlRoomA3D"
	elif idx == 3:
		floor_scene_path = PATH_SERVER_ROOM_SCENE
		floor_node_name = "KomradServerRoom3D"

	if floor_scene_path.is_empty() or not ResourceLoader.exists(floor_scene_path):
		return
	var floor_ps: PackedScene = load(floor_scene_path) as PackedScene
	if floor_ps == null:
		return
	var floor_inst: Node3D = floor_ps.instantiate() as Node3D
	if floor_inst == null:
		return

	floor_inst.name = floor_node_name
	landing.add_child(floor_inst)
	_loaded_floor_node = floor_inst
	_loaded_floor_idx = idx

	if floor_inst.has_method("get_collision_proxy_count"):
		_loaded_floor_proxy_count = int(floor_inst.call("get_collision_proxy_count"))
	if floor_inst.has_method("get_facility_lights"):
		var floor_lights: Array = floor_inst.call("get_facility_lights") as Array
		for l_item: Variant in floor_lights:
			if l_item is Dictionary:
				_active_floor_lights.append(l_item as Dictionary)

	_attach_floor_occluders(floor_inst, idx)

	var par: Node = get_parent()
	if par != null and par.has_method("physicalize_subtree_signage"):
		par.call("physicalize_subtree_signage", floor_inst)


func _unload_upper_floor() -> void:
	for occ: OccluderInstance3D in _floor_occluders:
		if is_instance_valid(occ):
			occ.occluder = null
	_floor_occluders.clear()
	_active_floor_lights.clear()
	_loaded_floor_proxy_count = 0
	if is_instance_valid(_loaded_floor_node):
		var old_floor: Node3D = _loaded_floor_node
		_loaded_floor_node = null
		var par: Node = old_floor.get_parent()
		if par != null:
			par.remove_child(old_floor)
		old_floor.queue_free()
	_loaded_floor_node = null
	_loaded_floor_idx = 0


func _attach_floor_occluders(floor_inst: Node3D, idx: int) -> void:
	var fy: float = float(FLOOR_DEFS[idx]["y"])
	var occ_root: Node3D = Node3D.new()
	occ_root.name = "FloorOccluderSlabs_%d" % idx
	floor_inst.add_child(occ_root)

	# Horizontal floor slab occluder (sits 6-14cm below walking surface so subfloor trenches remain unclipped)
	var floor_y_off: float = -0.26 if idx == 3 else -0.14
	var slab_occ: OccluderInstance3D = OccluderInstance3D.new()
	slab_occ.name = "FloorSlabOccluder_%d" % idx
	var slab_box: BoxOccluder3D = BoxOccluder3D.new()
	slab_box.size = Vector3(17.6, 0.14, 14.0)
	slab_occ.occluder = slab_box
	slab_occ.position = Vector3(-6.40, fy + floor_y_off, -40.00)
	occ_root.add_child(slab_occ)
	_floor_occluders.append(slab_occ)

	# Upper ceiling slab occluder
	var ceil_h: float = 4.20 if idx == 2 else (5.40 if idx == 3 else 4.10)
	var ceil_occ: OccluderInstance3D = OccluderInstance3D.new()
	ceil_occ.name = "CeilSlabOccluder_%d" % idx
	var ceil_box: BoxOccluder3D = BoxOccluder3D.new()
	ceil_box.size = Vector3(17.6, 0.14, 14.0)
	ceil_occ.occluder = ceil_box
	ceil_occ.position = Vector3(-6.40, fy + ceil_h + 0.12, -40.00)
	occ_root.add_child(ceil_occ)
	_floor_occluders.append(ceil_occ)


func get_control_targets() -> Dictionary:
	var out: Dictionary = {}
	for cid: String in _control_order:
		if _controls.has(cid):
			out[cid] = (_controls[cid] as Dictionary).get("body")
	return out


func press_control(ctrl_id: String) -> bool:
	if not _controls.has(ctrl_id):
		return false
	_activate_control(ctrl_id)
	return true


func qa_set_floor_immediate(floor_idx: int, doors_open_frac: float = 1.0) -> void:
	var idx: int = clampi(floor_idx, 0, FLOOR_DEFS.size() - 1)
	ensure_floor_loaded(idx)
	if _door_tween != null and _door_tween.is_valid():
		_door_tween.kill()
	_door_tween = null
	_current_floor = idx
	_target_floor = idx
	_cab_y = float(FLOOR_DEFS[idx]["y"])
	_cab_vel_y = 0.0
	_cab_accel_y = 0.0
	_doors_open_frac = clampf(doors_open_frac, 0.0, 1.0)
	_prev_doors_open_frac = _doors_open_frac
	_door_slide_vel_smoothed = 0.0
	if is_instance_valid(_sfx_door_slide_player):
		_sfx_door_slide_player.volume_db = -60.0
		if _sfx_door_slide_player.playing:
			_sfx_door_slide_player.stop()
	_state = ElevState.IDLE_OPEN if _doors_open_frac > 0.5 else ElevState.CLOSING_DOORS
	_denied_flash_timer = 0.0
	_denied_floor = -1
	_status_banner = "DOORS OPEN - SELECT FLOOR" if _doors_open_frac > 0.5 else "DOORS CLOSED"
	_apply_cab_and_door_transforms()
	_update_indicators()


func _init_materials() -> void:
	_mat_wall_concrete = load(MAT_DIR + "corridor_concrete_upper.tres") as Material
	_mat_ceiling_concrete = load(MAT_DIR + "corridor_concrete_ceiling.tres") as Material
	_mat_rib_concrete = load(MAT_DIR + "corridor_concrete_rib.tres") as Material
	_mat_floor_wet = load(MAT_DIR + "corridor_floor_wet.tres") as Material
	_mat_dado_green = load(MAT_DIR + "corridor_dado_green.tres") as Material
	_mat_stripe_ochre = load(MAT_DIR + "corridor_stripe_ochre.tres") as Material
	_mat_door_armor = load(MAT_DIR + "blast_door_armor_olive.tres") as Material
	_mat_door_trim = load(MAT_DIR + "doorframe_gunmetal_trim.tres") as Material
	_mat_cast_iron = load(MAT_DIR + "doorframe_cast_iron.tres") as Material
	_mat_brass = load(MAT_DIR + "industrial_brass_aged.tres") as Material
	_mat_stainless = load(MAT_DIR + "industrial_stainless_brushed.tres") as Material
	_mat_bakelite = load(MAT_DIR + "industrial_bakelite.tres") as Material
	_mat_rubber = load(MAT_DIR + "industrial_rubber_gasket.tres") as Material
	_mat_plaque = load(MAT_DIR + "industrial_enamel_plaque.tres") as Material
	_mat_chevron = load(MAT_DIR + "door_hazard_chevron.tres") as Material
	_mat_glass = load(MAT_DIR + "door_armored_glass.tres") as Material

	var weathered_sh: Shader = load(PATH_WEATHERED_SHADER) as Shader
	var enamel_sh: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var p_diff: Texture2D = load(PATH_PLATE_DIFF) as Texture2D
	var p_nor: Texture2D = load(PATH_PLATE_NOR) as Texture2D
	var p_arm: Texture2D = load(PATH_PLATE_ARM) as Texture2D
	var g_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D
	var g_nor: Texture2D = load(PATH_GREEN_NOR) as Texture2D
	var g_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D
	var r_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var r_nor: Texture2D = load(PATH_RUSTY_NOR) as Texture2D
	var r_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D

	if weathered_sh != null:
		_mat_tread_plate = _make_weathered(weathered_sh, 1, "#262b29", "#2c170d", 1.35, 0.64, 0.58, p_diff, p_nor, p_arm)
		_mat_dark_steel = _make_weathered(weathered_sh, 3, "#23282d", "#4d2212", 1.0, 0.50, 0.82, r_diff, r_nor, r_arm)
	else:
		_mat_tread_plate = _mat_cast_iron
		_mat_dark_steel = _mat_cast_iron

	if enamel_sh != null:
		var m_red: ShaderMaterial = ShaderMaterial.new()
		m_red.shader = enamel_sh
		m_red.set_shader_parameter("enamel_color", Color("#6b1d17"))
		m_red.set_shader_parameter("base_roughness", 0.46)
		m_red.set_shader_parameter("base_metallic", 0.22)
		m_red.set_shader_parameter("albedo_tex", g_diff)
		m_red.set_shader_parameter("normal_tex", g_nor)
		m_red.set_shader_parameter("arm_tex", g_arm)
		m_red.set_shader_parameter("rust_albedo_tex", r_diff)
		_mat_alarm_red = m_red
	else:
		_mat_alarm_red = _mat_door_armor

	_mat_lamp_bulb = StandardMaterial3D.new()
	_mat_lamp_bulb.albedo_color = Color("#f4c994")
	_mat_lamp_bulb.roughness = 0.30
	_mat_lamp_bulb.emission_enabled = true
	_mat_lamp_bulb.emission = Color("#eda962")
	_mat_lamp_bulb.emission_energy_multiplier = 1.60

	# Dedicated object-space materials for moving cab walls, doors & console (ZERO world-space texture swimming!)
	if _mat_door_armor is ShaderMaterial:
		var m_ca: ShaderMaterial = (_mat_door_armor as ShaderMaterial).duplicate() as ShaderMaterial
		m_ca.set_shader_parameter("use_world_space", 0.0)
		_mat_cab_armor = m_ca
	else:
		_mat_cab_armor = _mat_door_armor
	if _mat_door_trim is ShaderMaterial:
		var m_ct: ShaderMaterial = (_mat_door_trim as ShaderMaterial).duplicate() as ShaderMaterial
		m_ct.set_shader_parameter("use_world_space", 0.0)
		_mat_cab_trim = m_ct
	else:
		_mat_cab_trim = _mat_door_trim
	if _mat_cast_iron is ShaderMaterial:
		var m_ci: ShaderMaterial = (_mat_cast_iron as ShaderMaterial).duplicate() as ShaderMaterial
		m_ci.set_shader_parameter("use_world_space", 0.0)
		_mat_cab_iron = m_ci
	else:
		_mat_cab_iron = _mat_cast_iron

	# Clean object-space diamond-plate steel cab floor (replaces blotchy oil tread floor)
	var p2_diff: Texture2D = load(PATH_PLATE02_DIFF) as Texture2D
	var p2_nor: Texture2D = load(PATH_PLATE02_NOR) as Texture2D
	var p2_arm: Texture2D = load(PATH_PLATE02_ARM) as Texture2D
	_mat_cab_floor = StandardMaterial3D.new()
	_mat_cab_floor.albedo_color = Color("#414845")
	_mat_cab_floor.metallic = 0.68
	_mat_cab_floor.roughness = 0.50
	_mat_cab_floor.uv1_scale = Vector3(2.4, 2.4, 1.0)
	if p2_diff != null:
		_mat_cab_floor.albedo_texture = p2_diff
	elif p_diff != null:
		_mat_cab_floor.albedo_texture = p_diff
	if p2_nor != null:
		_mat_cab_floor.normal_enabled = true
		_mat_cab_floor.normal_texture = p2_nor
		_mat_cab_floor.normal_scale = 0.85
	elif p_nor != null:
		_mat_cab_floor.normal_enabled = true
		_mat_cab_floor.normal_texture = p_nor
	if p2_arm != null:
		_mat_cab_floor.ao_enabled = true
		_mat_cab_floor.ao_texture = p2_arm
		_mat_cab_floor.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		_mat_cab_floor.roughness_texture = p2_arm
		_mat_cab_floor.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN

	# Clean object-space steel console recess face
	_mat_cab_console_face = StandardMaterial3D.new()
	_mat_cab_console_face.albedo_color = Color("#242a2e")
	_mat_cab_console_face.metallic = 0.72
	_mat_cab_console_face.roughness = 0.44
	_mat_cab_console_face.uv1_scale = Vector3(1.6, 1.6, 1.0)
	if p_diff != null:
		_mat_cab_console_face.albedo_texture = p_diff
	if p_nor != null:
		_mat_cab_console_face.normal_enabled = true
		_mat_cab_console_face.normal_texture = p_nor
		_mat_cab_console_face.normal_scale = 0.7
	if p_arm != null:
		_mat_cab_console_face.roughness_texture = p_arm
		_mat_cab_console_face.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN

	# True semi-transparent tinted armored vision slit glass
	_mat_cab_vision_glass = StandardMaterial3D.new()
	_mat_cab_vision_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_cab_vision_glass.albedo_color = Color(0.16, 0.25, 0.22, 0.26)
	_mat_cab_vision_glass.roughness = 0.08
	_mat_cab_vision_glass.metallic = 0.14
	_mat_cab_vision_glass.metallic_specular = 0.85
	_mat_cab_vision_glass.cull_mode = BaseMaterial3D.CULL_DISABLED

	_mat_jewel_green = _make_jewel_mat(Color("#33ff66"), 2.2)
	_mat_jewel_amber = _make_jewel_mat(Color("#ffb000"), 1.6)
	_mat_jewel_red = _make_jewel_mat(Color("#ff2a2a"), 2.4)
	_mat_jewel_off = _make_jewel_mat(Color("#1f2822"), 0.08)


func _make_jewel_mat(col: Color, energy: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = col * 0.55
	m.roughness = 0.22
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	return m


func _make_weathered(
	sh: Shader,
	mode: int,
	base_hex: String,
	sec_hex: String,
	uv_s: float,
	rough: float,
	metal: float,
	diff_t: Texture2D,
	nor_t: Texture2D,
	arm_t: Texture2D
) -> ShaderMaterial:
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("wear_mode", mode)
	m.set_shader_parameter("base_color", Color(base_hex))
	m.set_shader_parameter("secondary_color", Color(sec_hex))
	m.set_shader_parameter("uv_scale", uv_s)
	m.set_shader_parameter("triplanar_sharpness", 8.0)
	m.set_shader_parameter("normal_strength", 1.35)
	m.set_shader_parameter("base_roughness", rough)
	m.set_shader_parameter("base_metallic", metal)
	m.set_shader_parameter("wear_amount", 0.55)
	m.set_shader_parameter("albedo_tex", diff_t)
	m.set_shader_parameter("normal_tex", nor_t)
	m.set_shader_parameter("arm_tex", arm_t)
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
	_static_body.name = "ElevatorStaticProxies"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)


func _add_static_box_proxy(p_name: String, sz: Vector3, pos: Vector3) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var box: BoxShape3D = BoxShape3D.new()
	box.size = sz
	cs.shape = box
	cs.position = pos
	_static_body.add_child(cs)
	_proxy_count += 1


func _add_body_box_proxy(body: CollisionObject3D, p_name: String, sz: Vector3, pos: Vector3) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var box: BoxShape3D = BoxShape3D.new()
	box.size = sz
	cs.shape = box
	cs.position = pos
	body.add_child(cs)
	_proxy_count += 1


func _apply_cad_material_slots(node: Node, slot_map: Dictionary) -> void:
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
		_apply_cad_material_slots(ch, slot_map)


func _disable_shadow_on_slot(node: Node, slot_substr: String) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.name.to_lower().contains(slot_substr):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_shadow_on_slot(ch, slot_substr)


func _spawn_bulkhead_cage_lamp(
	parent: Node3D,
	l_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	sc: Vector3,
	iron_mat: Material,
	globe_mat: Material
) -> Node3D:
	var lamp_scene: PackedScene = load(PATH_CAGE_LAMP_GLB) as PackedScene
	if lamp_scene == null:
		return null
	var inst: Node3D = lamp_scene.instantiate() as Node3D
	inst.name = l_name
	inst.position = pos
	inst.rotation_degrees = rot_deg
	inst.scale = sc
	parent.add_child(inst)
	_apply_cad_material_slots(inst, {
		"cast_iron": iron_mat,
		"chrome": _mat_stainless,
		"brass": _mat_brass,
		"glass_globe": globe_mat,
	})
	_disable_shadow_on_slot(inst, "glass_globe")
	return inst


func _add_mesh_box(
	parent: Node3D,
	m_name: String,
	sz: Vector3,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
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


func _add_mesh_cyl(
	parent: Node3D,
	m_name: String,
	r: float,
	h: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	segs: int = 20
) -> MeshInstance3D:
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


func _build_chamfered_mesh(size: Vector3, bevel: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var b: float = clampf(bevel, 0.003, minf(minf(hx, hy), hz) * 0.45)
	var bx: float = hx - b
	var by: float = hy - b
	var bz: float = hz - b

	var fb: Array[Vector3] = [Vector3(-bx, -by, -hz), Vector3(bx, -by, -hz), Vector3(bx, by, -hz), Vector3(-bx, by, -hz)]
	var sb: Array[Vector3] = [Vector3(-hx, -hy, -bz), Vector3(hx, -hy, -bz), Vector3(hx, hy, -bz), Vector3(-hx, hy, -bz)]
	var sf: Array[Vector3] = [Vector3(-hx, -hy, bz), Vector3(hx, -hy, bz), Vector3(hx, hy, bz), Vector3(-hx, hy, bz)]
	var ff: Array[Vector3] = [Vector3(-bx, -by, hz), Vector3(bx, -by, hz), Vector3(bx, by, hz), Vector3(-bx, by, hz)]

	_st_quad(st, ff[0], ff[1], ff[2], ff[3], Vector3.BACK)
	_st_quad(st, fb[1], fb[0], fb[3], fb[2], Vector3.FORWARD)
	var side_n: Array[Vector3] = [Vector3.DOWN, Vector3.RIGHT, Vector3.UP, Vector3.LEFT]
	for i: int in range(4):
		var ni: int = (i + 1) % 4
		var sn: Vector3 = side_n[i]
		_st_quad(st, sb[i], sb[ni], sf[ni], sf[i], sn)
		_st_quad(st, sf[i], sf[ni], ff[ni], ff[i], (sn + Vector3.BACK).normalized())
		_st_quad(st, fb[i], fb[ni], sb[ni], sb[i], (sn + Vector3.FORWARD).normalized())
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _st_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ref_n: Vector3) -> void:
	_st_tri(st, a, c, b, ref_n)
	_st_tri(st, a, d, c, ref_n)


func _st_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ref_n: Vector3) -> void:
	if (c - a).cross(b - a).dot(ref_n) >= 0.0:
		st.set_uv(Vector2(a.x * 0.5, a.y * 0.5)); st.add_vertex(a)
		st.set_uv(Vector2(b.x * 0.5, b.y * 0.5)); st.add_vertex(b)
		st.set_uv(Vector2(c.x * 0.5, c.y * 0.5)); st.add_vertex(c)
	else:
		st.set_uv(Vector2(a.x * 0.5, a.y * 0.5)); st.add_vertex(a)
		st.set_uv(Vector2(c.x * 0.5, c.y * 0.5)); st.add_vertex(c)
		st.set_uv(Vector2(b.x * 0.5, b.y * 0.5)); st.add_vertex(b)


func _add_chamfered_panel(
	parent: Node3D,
	m_name: String,
	sz: Vector3,
	pos: Vector3,
	mat: Material,
	bevel: float = 0.012,
	rot_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	mi.mesh = _build_chamfered_mesh(sz, bevel)
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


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
	is_cab_bolt: bool = false
) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = p_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	_add_mesh_box(root, "BackingFrame", Vector3(pw + 0.024, ph + 0.024, 0.014), Vector3(0.0, 0.0, 0.007), _mat_cab_iron if is_cab_bolt else _mat_dark_steel)
	_add_mesh_box(root, "EtchedFace", Vector3(pw, ph, 0.010), Vector3(0.0, 0.0, 0.016), _mat_plaque)

	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	var stop_node: Node = _cab_body if is_cab_bolt else self
	var to_target: Transform3D = Transform3D.IDENTITY
	var cur: Node = parent
	while cur != null and cur != stop_node:
		if cur is Node3D:
			to_target = (cur as Node3D).transform * to_target
		cur = cur.get_parent()
	var xf: Transform3D = to_target * Transform3D(
		Basis.from_euler(Vector3(deg_to_rad(rot_deg.x), deg_to_rad(rot_deg.y), deg_to_rad(rot_deg.z))),
		pos
	)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var b_xf: Transform3D = xf * Transform3D(rot_x90, Vector3(sx * (pw * 0.5 - 0.014), sy * (ph * 0.5 - 0.014), 0.022))
			if is_cab_bolt:
				_cab_brass_bolts.append(b_xf)
			else:
				_brass_bolts.append(b_xf)

	var lbl: Label3D = Label3D.new()
	lbl.name = "TitleLabel"
	lbl.text = title_txt
	lbl.font = _get_kremlin_font() if use_kremlin else _get_eng_font()
	lbl.font_size = 42
	var fit_ps: float = (pw * 0.88) / maxf(float(title_txt.length()) * 24.5, 1.0)
	lbl.pixel_size = clampf(minf(ph * 0.0092, fit_ps), 0.00042, 0.0072)
	lbl.modulate = title_col
	lbl.outline_size = 3
	lbl.outline_modulate = Color("#080a09")
	lbl.shaded = true
	lbl.position = Vector3(0.0, ph * 0.19 if not sub_txt.is_empty() else 0.0, 0.024)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var sub: Label3D = Label3D.new()
		sub.name = "SubLabel"
		sub.text = sub_txt
		sub.font = _get_eng_font()
		sub.font_size = 30
		var sub_fit: float = (pw * 0.88) / maxf(float(sub_txt.length()) * 17.5, 1.0)
		sub.pixel_size = clampf(minf(ph * 0.0072, sub_fit), 0.00036, 0.0052)
		sub.modulate = Color("#e6dec3")
		sub.outline_size = 3
		sub.outline_modulate = Color("#080a09")
		sub.shaded = true
		sub.position = Vector3(0.0, -ph * 0.21, 0.024)
		root.add_child(sub)

	return root


func _build_shaft_and_mechanics() -> void:
	var shaft: Node3D = Node3D.new()
	shaft.name = "ElevatorShaft"
	add_child(shaft)

	var shaft_h: float = SHAFT_Y_TOP - SHAFT_Y_BOT
	var shaft_cy: float = (SHAFT_Y_TOP + SHAFT_Y_BOT) * 0.5
	var shaft_w_x: float = SHAFT_X_MAX - SHAFT_X_MIN
	var shaft_cx: float = (SHAFT_X_MIN + SHAFT_X_MAX) * 0.5
	var shaft_w_z: float = SHAFT_Z_MAX - SHAFT_Z_MIN
	var shaft_cz: float = (SHAFT_Z_MIN + SHAFT_Z_MAX) * 0.5

	# Pit floor & Overhead machine deck
	_add_mesh_box(shaft, "ShaftPitFloor", Vector3(shaft_w_x + 0.36, 0.24, shaft_w_z + 0.36), Vector3(shaft_cx + 0.09, SHAFT_Y_BOT - 0.12, shaft_cz), _mat_rib_concrete)
	_add_static_box_proxy("ShaftPitProxy", Vector3(shaft_w_x + 0.36, 0.24, shaft_w_z + 0.36), Vector3(shaft_cx + 0.09, SHAFT_Y_BOT - 0.12, shaft_cz))
	_add_mesh_box(shaft, "ShaftRoofCap", Vector3(shaft_w_x + 0.36, 0.28, shaft_w_z + 0.36), Vector3(shaft_cx + 0.09, SHAFT_Y_TOP + 0.14, shaft_cz), _mat_rib_concrete)
	_add_static_box_proxy("ShaftRoofProxy", Vector3(shaft_w_x + 0.36, 0.28, shaft_w_z + 0.36), Vector3(shaft_cx + 0.09, SHAFT_Y_TOP + 0.14, shaft_cz))

	# Pit helical spring buffers (derived from shaft center Z)
	for bz: float in [shaft_cz - 0.40, shaft_cz + 0.40]:
		_add_mesh_cyl(shaft, "PitBufferBase_%d" % int(-bz * 100.0), 0.14, 0.12, Vector3(4.02, SHAFT_Y_BOT + 0.06, bz), _mat_cast_iron, Vector3.ZERO, 16)
		_add_mesh_cyl(shaft, "PitBufferCoil_%d" % int(-bz * 100.0), 0.095, 0.66, Vector3(4.02, SHAFT_Y_BOT + 0.45, bz), _mat_alarm_red, Vector3.ZERO, 16)
		_add_mesh_cyl(shaft, "PitBufferCap_%d" % int(-bz * 100.0), 0.12, 0.06, Vector3(4.02, SHAFT_Y_BOT + 0.80, bz), _mat_rubber, Vector3.ZERO, 16)

	# North, South & East concrete shaft walls
	_add_mesh_box(shaft, "ShaftWallNorth", Vector3(shaft_w_x + 0.18, shaft_h, 0.18), Vector3(shaft_cx + 0.09, shaft_cy, SHAFT_Z_MIN - 0.09), _mat_wall_concrete)
	_add_static_box_proxy("ShaftNorthProxy", Vector3(shaft_w_x + 0.18, shaft_h, 0.18), Vector3(shaft_cx + 0.09, shaft_cy, SHAFT_Z_MIN - 0.09))
	_add_mesh_box(shaft, "ShaftWallSouth", Vector3(shaft_w_x + 0.18, shaft_h, 0.18), Vector3(shaft_cx + 0.09, shaft_cy, SHAFT_Z_MAX + 0.09), _mat_wall_concrete)
	_add_static_box_proxy("ShaftSouthProxy", Vector3(shaft_w_x + 0.18, shaft_h, 0.18), Vector3(shaft_cx + 0.09, shaft_cy, SHAFT_Z_MAX + 0.09))
	_add_mesh_box(shaft, "ShaftWallEast", Vector3(0.18, shaft_h, shaft_w_z + 0.36), Vector3(SHAFT_X_MAX + 0.09, shaft_cy, shaft_cz), _mat_wall_concrete)
	_add_static_box_proxy("ShaftEastProxy", Vector3(0.18, shaft_h, shaft_w_z + 0.36), Vector3(SHAFT_X_MAX + 0.09, shaft_cy, shaft_cz))

	# West shaft infill walls strictly at X = 2.66..2.76 (0.10m thick, centered at 2.71 -> 2cm clear of 2.64m hallway/room outer walls!)
	var west_bands: Array[Array] = [
		[SHAFT_Y_BOT, 0.00],
		[PORTAL_HEIGHT, 5.00],
		[5.00 + PORTAL_HEIGHT, 10.00],
		[10.00 + PORTAL_HEIGHT, 15.00],
		[15.00 + PORTAL_HEIGHT, SHAFT_Y_TOP],
	]
	for bi: int in range(west_bands.size()):
		var y0: float = float(west_bands[bi][0])
		var y1: float = float(west_bands[bi][1])
		var bh: float = y1 - y0
		var bcy: float = (y0 + y1) * 0.5
		_add_mesh_box(shaft, "ShaftWestSpan_%d" % bi, Vector3(0.10, bh, shaft_w_z), Vector3(SHAFT_X_MIN - 0.05, bcy, shaft_cz), _mat_rib_concrete)
		_add_static_box_proxy("ShaftWestSpanProxy_%d" % bi, Vector3(0.10, bh, shaft_w_z), Vector3(SHAFT_X_MIN - 0.05, bcy, shaft_cz))

	# West shaft cheek walls flanking doorway cleanly between fy and fy + PORTAL_HEIGHT
	var pocket_z_len: float = SHAFT_Z_MAX - PORTAL_Z_MAX
	var pocket_cz: float = (PORTAL_Z_MAX + SHAFT_Z_MAX) * 0.5
	for fi: int in range(FLOOR_DEFS.size()):
		var fy: float = float(FLOOR_DEFS[fi]["y"])
		_add_mesh_box(shaft, "ShaftWestPocket_%d" % fi, Vector3(0.10, PORTAL_HEIGHT, pocket_z_len), Vector3(SHAFT_X_MIN - 0.05, fy + PORTAL_HEIGHT * 0.5, pocket_cz), _mat_rib_concrete)
		_add_static_box_proxy("ShaftWestPocketProxy_%d" % fi, Vector3(0.10, PORTAL_HEIGHT, pocket_z_len), Vector3(SHAFT_X_MIN - 0.05, fy + PORTAL_HEIGHT * 0.5, pocket_cz))
		var n_cheek_len: float = PORTAL_Z_MIN - SHAFT_Z_MIN
		var n_cheek_cz: float = (SHAFT_Z_MIN + PORTAL_Z_MIN) * 0.5
		_add_mesh_box(shaft, "ShaftWestNorthCheek_%d" % fi, Vector3(0.10, PORTAL_HEIGHT, n_cheek_len), Vector3(SHAFT_X_MIN - 0.05, fy + PORTAL_HEIGHT * 0.5, n_cheek_cz), _mat_rib_concrete)
		_add_static_box_proxy("ShaftWestNorthCheekProxy_%d" % fi, Vector3(0.10, PORTAL_HEIGHT, n_cheek_len), Vector3(SHAFT_X_MIN - 0.05, fy + PORTAL_HEIGHT * 0.5, n_cheek_cz))

	# T-section steel guide rails, wall brackets, hoist cables & overhead traction sheave
	for rz: float in [CAB_Z_MIN - 0.04, CAB_Z_MAX + 0.04]:
		var rtag: String = "N" if rz < PORTAL_Z_CENTER else "S"
		_add_mesh_box(shaft, "GuideRailSpine_%s" % rtag, Vector3(0.09, shaft_h, 0.036), Vector3(4.04, shaft_cy, rz), _mat_stainless)
		_add_mesh_box(shaft, "GuideRailWeb_%s" % rtag, Vector3(0.024, shaft_h, 0.055), Vector3(4.04, shaft_cy, rz - (0.03 if rz < PORTAL_Z_CENTER else -0.03)), _mat_cast_iron)
		for wy: float in [1.2, 3.6, 6.2, 8.8, 11.4, 14.0, 16.6, 19.2]:
			_add_mesh_box(shaft, "GuideBracket_%s_%d" % [rtag, int(wy * 10.0)], Vector3(0.28, 0.075, 0.08), Vector3(4.04, wy, rz + (-0.04 if rz < PORTAL_Z_CENTER else 0.04)), _mat_cast_iron)

	# Hoist cables run strictly above the cab roof hitch to the overhead traction sheave
	for ci: int in range(3):
		var cz_c: float = shaft_cz - 0.14 + float(ci) * 0.14
		var hc: MeshInstance3D = _add_mesh_cyl(shaft, "HoistCable_%d" % ci, 0.011, 1.0, Vector3(4.04, 10.0, cz_c), _mat_dark_steel, Vector3.ZERO, 8)
		_hoist_cables.append(hc)

	_add_mesh_box(shaft, "TractionBeamA", Vector3(2.40, 0.22, 0.18), Vector3(4.04, SHAFT_Y_TOP - 0.28, shaft_cz - 0.33), _mat_cast_iron)
	_add_mesh_box(shaft, "TractionBeamB", Vector3(2.40, 0.22, 0.18), Vector3(4.04, SHAFT_Y_TOP - 0.28, shaft_cz + 0.33), _mat_cast_iron)
	_add_mesh_cyl(shaft, "TractionSheave", 0.44, 0.26, Vector3(4.04, SHAFT_Y_TOP - 0.52, shaft_cz), _mat_door_armor, Vector3(90.0, 0.0, 0.0), 32)
	_add_mesh_cyl(shaft, "TractionAxle", 0.065, 0.72, Vector3(4.04, SHAFT_Y_TOP - 0.52, shaft_cz), _mat_stainless, Vector3(90.0, 0.0, 0.0), 16)


func _build_landings_and_test_rooms() -> void:
	for fi: int in range(FLOOR_DEFS.size()):
		var fdef: Dictionary = FLOOR_DEFS[fi]
		var fy: float = float(fdef["y"])
		var landing: Node3D = Node3D.new()
		landing.name = "Landing_Floor_%d" % fi
		add_child(landing)
		_floor_landings[fi] = landing

		# Walkable landing threshold proxy at Y = fy (zero floor-slab Z-fighting!)
		_add_static_box_proxy("ThresholdProxy_%d" % fi, Vector3(0.72, 0.18, PORTAL_WIDTH + 0.08), Vector3(2.56, fy - 0.09, PORTAL_Z_CENTER))

		# 84-Part Beveled CAD Landing Portal (threshold sill, guide tracks, steel throat, front architrave, Ind housing & Call box)
		var portal_scene: PackedScene = load(PATH_ELEV_LANDING_PORTAL_GLB) as PackedScene
		if portal_scene != null:
			var portal_cad: Node3D = portal_scene.instantiate() as Node3D
			portal_cad.name = "ElevatorLandingPortalCAD_%d" % fi
			portal_cad.position = Vector3(2.43, fy, PORTAL_Z_CENTER)
			landing.add_child(portal_cad)
			_apply_cad_material_slots(portal_cad, {
				"tread_plate": _mat_cab_floor,
				"cast_iron": _mat_cast_iron,
				"forged_steel": _mat_door_trim,
				"hazard_yellow": _mat_chevron,
				"brass": _mat_brass,
				"bakelite": _mat_bakelite,
			})

		# Overhead Landing Floor Transceiver Indicator (X = 2.12, Y = fy + 2.57, Z = PORTAL_Z_CENTER, facing -X)
		var ind_root: Node3D = Node3D.new()
		ind_root.name = "LandingIndicator"
		ind_root.position = Vector3(2.12, fy + 2.57, PORTAL_Z_CENTER)
		ind_root.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		landing.add_child(ind_root)
		_add_mesh_box(ind_root, "IndWindow", Vector3(0.46, 0.12, 0.006), Vector3(0.0, 0.0, 0.032), _mat_plaque)

		var floor_lbl: Label3D = Label3D.new()
		floor_lbl.name = "LandingFloorCode"
		floor_lbl.text = "B1"
		floor_lbl.font = _get_eng_font()
		floor_lbl.font_size = 40
		floor_lbl.pixel_size = 0.0018
		floor_lbl.modulate = Color("#33ff66")
		floor_lbl.outline_size = 3
		floor_lbl.outline_modulate = Color("#051008")
		floor_lbl.shaded = false
		floor_lbl.position = Vector3(0.0, 0.0, 0.039)
		ind_root.add_child(floor_lbl)
		_landing_floor_labels.append(floor_lbl)

		var up_mat: StandardMaterial3D = _make_jewel_mat(Color("#1f2822"), 0.05)
		var dn_mat: StandardMaterial3D = _make_jewel_mat(Color("#1f2822"), 0.05)
		_add_mesh_box(ind_root, "ArrowUpLamp", Vector3(0.045, 0.045, 0.008), Vector3(-0.16, 0.0, 0.036), up_mat, Vector3(0.0, 0.0, 45.0))
		_add_mesh_box(ind_root, "ArrowDownLamp", Vector3(0.045, 0.045, 0.008), Vector3(0.16, 0.0, 0.036), dn_mat, Vector3(0.0, 0.0, 45.0))
		_landing_up_mats.append(up_mat)
		_landing_down_mats.append(dn_mat)

		# Synchronized 2-Panel Telescoping Landing Door (X = 2.785 / 2.830)
		var door_pair: Dictionary = _build_sliding_door_pair(
			landing,
			"LandingDoors_%d" % fi,
			2.785,
			2.830,
			fy,
			true
		)
		_landing_doors.append(door_pair)

		# Flush Hall Call Station mounted onto CAD South-Jamb CallBox (X = 2.14, Y = fy + 1.24, Z = PORTAL_Z_MAX + 0.07, facing -X)
		var call_root: Node3D = Node3D.new()
		call_root.name = "HallCallStation_%d" % fi
		call_root.position = Vector3(2.14, fy + 1.24, PORTAL_Z_MAX + 0.07)
		call_root.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		landing.add_child(call_root)
		_add_plaque(call_root, "CallSign", Vector3(0.0, 0.078, 0.058), Vector3.ZERO, 0.088, 0.040, "CALL", str(fdef["code"]), Color("#ffb000"), false, false)
		_create_tactile_button(
			call_root,
			"call_%d" % fi,
			Vector3(0.0, -0.025, 0.063),
			Vector3(0.068, 0.068, 0.024),
			Color("#23332b"),
			Color("#33ff66"),
			"CALL",
			Color("#e6dec3"),
			18,
			Vector3(0.0, -0.088, 0.063)
		)

		# Upper floors (F1 Lobby, F2 Control Room A, F3 Server Room) stream on demand via ensure_floor_loaded()!


func _build_simple_test_room(floor_idx: int, fdef: Dictionary) -> void:
	var fy: float = float(fdef["y"])
	var room: Node3D = Node3D.new()
	room.name = "TestRoom_Floor_%d" % floor_idx
	add_child(room)

	var r_w_x: float = ROOM_X_MAX - ROOM_X_MIN  # 6.40m
	var r_cx: float = (ROOM_X_MIN + ROOM_X_MAX) * 0.5  # -1.00m
	var r_w_z: float = ROOM_Z_MAX - ROOM_Z_MIN  # 4.16m
	var r_cz: float = (ROOM_Z_MIN + ROOM_Z_MAX) * 0.5  # -33.00m

	# Floor slab (ends cleanly at ROOM_X_MAX = 2.20 -> ZERO overlap with ThresholdSill!) & Ceiling slab
	_add_mesh_box(room, "RoomFloor", Vector3(r_w_x + 0.18, 0.20, r_w_z + 0.36), Vector3(r_cx - 0.09, fy - 0.10, r_cz), _mat_floor_wet)
	_add_static_box_proxy("RoomFloorProxy_%d" % floor_idx, Vector3(r_w_x + 0.18, 0.20, r_w_z + 0.36), Vector3(r_cx - 0.09, fy - 0.10, r_cz))
	_add_mesh_box(room, "RoomCeiling", Vector3(r_w_x + 0.36, 0.20, r_w_z + 0.36), Vector3(r_cx, fy + ROOM_HEIGHT + 0.10, r_cz), _mat_ceiling_concrete)
	_add_static_box_proxy("RoomCeilingProxy_%d" % floor_idx, Vector3(r_w_x + 0.36, 0.20, r_w_z + 0.36), Vector3(r_cx, fy + ROOM_HEIGHT + 0.10, r_cz))

	# West, North, South perimeter concrete walls + non-overlapping sea-green dado + ochre stripe (inset from corners!)
	_add_mesh_box(room, "RoomWallWest", Vector3(0.18, ROOM_HEIGHT, r_w_z + 0.36), Vector3(ROOM_X_MIN - 0.09, fy + ROOM_HEIGHT * 0.5, r_cz), _mat_wall_concrete)
	_add_static_box_proxy("RoomWestProxy_%d" % floor_idx, Vector3(0.18, ROOM_HEIGHT, r_w_z + 0.36), Vector3(ROOM_X_MIN - 0.09, fy + ROOM_HEIGHT * 0.5, r_cz))
	_add_mesh_box(room, "RoomDadoWest", Vector3(0.03, 1.80, r_w_z - 0.04), Vector3(ROOM_X_MIN + 0.015, fy + 0.902, r_cz), _mat_dado_green)
	_add_mesh_box(room, "RoomStripeWest", Vector3(0.034, 0.09, r_w_z - 0.04), Vector3(ROOM_X_MIN + 0.017, fy + 1.855, r_cz), _mat_stripe_ochre)

	_add_mesh_box(room, "RoomWallNorth", Vector3(r_w_x + 0.36, ROOM_HEIGHT, 0.18), Vector3(r_cx, fy + ROOM_HEIGHT * 0.5, ROOM_Z_MIN - 0.09), _mat_wall_concrete)
	_add_static_box_proxy("RoomNorthProxy_%d" % floor_idx, Vector3(r_w_x + 0.36, ROOM_HEIGHT, 0.18), Vector3(r_cx, fy + ROOM_HEIGHT * 0.5, ROOM_Z_MIN - 0.09))
	_add_mesh_box(room, "RoomDadoNorth", Vector3(r_w_x - 0.08, 1.80, 0.03), Vector3(r_cx, fy + 0.902, ROOM_Z_MIN + 0.015), _mat_dado_green)
	_add_mesh_box(room, "RoomStripeNorth", Vector3(r_w_x - 0.08, 0.09, 0.034), Vector3(r_cx, fy + 1.855, ROOM_Z_MIN + 0.017), _mat_stripe_ochre)

	_add_mesh_box(room, "RoomWallSouth", Vector3(r_w_x + 0.36, ROOM_HEIGHT, 0.18), Vector3(r_cx, fy + ROOM_HEIGHT * 0.5, ROOM_Z_MAX + 0.09), _mat_wall_concrete)
	_add_static_box_proxy("RoomSouthProxy_%d" % floor_idx, Vector3(r_w_x + 0.36, ROOM_HEIGHT, 0.18), Vector3(r_cx, fy + ROOM_HEIGHT * 0.5, ROOM_Z_MAX + 0.09))
	_add_mesh_box(room, "RoomDadoSouth", Vector3(r_w_x - 0.08, 1.80, 0.03), Vector3(r_cx, fy + 0.902, ROOM_Z_MAX - 0.015), _mat_dado_green)
	_add_mesh_box(room, "RoomStripeSouth", Vector3(r_w_x - 0.08, 0.09, 0.034), Vector3(r_cx, fy + 1.855, ROOM_Z_MAX - 0.017), _mat_stripe_ochre)

	# East wall (X = 2.20..2.64 -> strictly 0.44m, recessed ±0.07 behind CAD ThroatJambs/Header!)
	var east_segs: Array[Array] = [
		["S", PORTAL_Z_MAX + 0.07, ROOM_Z_MAX],
		["N", ROOM_Z_MIN, PORTAL_Z_MIN - 0.07],
	]
	for es: Array in east_segs:
		var etag: String = str(es[0])
		var ez0: float = float(es[1])
		var ez1: float = float(es[2])
		var elen: float = ez1 - ez0
		var ecz: float = (ez0 + ez1) * 0.5
		_add_mesh_box(room, "RoomWallEast_%s" % etag, Vector3(0.44, ROOM_HEIGHT, elen), Vector3(ROOM_X_MAX + 0.22, fy + ROOM_HEIGHT * 0.5, ecz), _mat_wall_concrete)
		_add_static_box_proxy("RoomEastProxy_%d_%s" % [floor_idx, etag], Vector3(0.44, ROOM_HEIGHT, elen), Vector3(ROOM_X_MAX + 0.22, fy + ROOM_HEIGHT * 0.5, ecz))
		var tz0: float = PORTAL_Z_MAX + 0.15 if etag == "S" else ROOM_Z_MIN + 0.02
		var tz1: float = ROOM_Z_MAX - 0.02 if etag == "S" else PORTAL_Z_MIN - 0.15
		var tlen: float = tz1 - tz0
		var tcz: float = (tz0 + tz1) * 0.5
		_add_mesh_box(room, "RoomDadoEast_%s" % etag, Vector3(0.03, 1.80, tlen), Vector3(ROOM_X_MAX - 0.015, fy + 0.902, tcz), _mat_dado_green)
		_add_mesh_box(room, "RoomStripeEast_%s" % etag, Vector3(0.034, 0.09, tlen), Vector3(ROOM_X_MAX - 0.017, fy + 1.855, tcz), _mat_stripe_ochre)

	var lintel_h: float = ROOM_HEIGHT - (PORTAL_HEIGHT + 0.07)
	_add_mesh_box(room, "RoomWallEast_Lintel", Vector3(0.44, lintel_h, PORTAL_WIDTH + 0.14), Vector3(ROOM_X_MAX + 0.22, fy + (PORTAL_HEIGHT + 0.07) + lintel_h * 0.5, PORTAL_Z_CENTER), _mat_wall_concrete)
	_add_static_box_proxy("RoomEastLintelProxy_%d" % floor_idx, Vector3(0.44, lintel_h, PORTAL_WIDTH + 0.14), Vector3(ROOM_X_MAX + 0.22, fy + (PORTAL_HEIGHT + 0.07) + lintel_h * 0.5, PORTAL_Z_CENTER))

	# Single flush riveted floor-ID plaque on the West wall facing the elevator exit
	_add_plaque(
		room,
		"TestRoomSign",
		Vector3(ROOM_X_MIN + 0.04, fy + 1.78, r_cz),
		Vector3(0.0, 90.0, 0.0),
		1.70,
		0.40,
		str(fdef["title"]),
		"%s  •  SECTOR 84" % str(fdef["sub"]),
		Color("#ffb000"),
		true,
		false
	)

	# Single 90-part CAD НББ vapor-tight ceiling cage lamp + OmniLight3D
	_spawn_bulkhead_cage_lamp(room, "RoomCeilingCageLamp", Vector3(r_cx, fy + ROOM_HEIGHT + 0.004, r_cz), Vector3(90.0, 0.0, 0.0), Vector3(1.45, 1.45, 1.45), _mat_cast_iron, _mat_lamp_bulb)

	var rlight: OmniLight3D = OmniLight3D.new()
	rlight.name = "TestRoomLight_%d" % floor_idx
	rlight.position = Vector3(r_cx, fy + ROOM_HEIGHT - 0.32, r_cz)
	rlight.light_color = Color("#eda962")
	rlight.light_energy = 8.5
	rlight.omni_range = 12.0
	rlight.omni_attenuation = 1.15
	rlight.light_volumetric_fog_energy = 0.0
	rlight.shadow_enabled = false
	rlight.distance_fade_enabled = false
	room.add_child(rlight)
	_facility_lights.append({"light": rlight, "base": 8.5})


func _build_moving_cab() -> void:
	_cab_body = StaticBody3D.new()
	_cab_body.name = "ElevatorCabBody"
	_cab_body.collision_layer = 1
	_cab_body.collision_mask = 0
	add_child(_cab_body)

	var cab_w_x: float = CAB_X_MAX - CAB_X_MIN  # 2.20m
	var cab_cx: float = (CAB_X_MIN + CAB_X_MAX) * 0.5  # 4.04m
	var cab_w_z: float = CAB_Z_MAX - CAB_Z_MIN  # 1.94m
	var cab_cz: float = (CAB_Z_MIN + CAB_Z_MAX) * 0.5  # -33.95m

	# 99-Part Beveled CAD Cab Interior Shell + Object-Space Materials + All 7 Analytical Jolt Proxies
	var cab_scene: PackedScene = load(PATH_ELEV_CAB_INTERIOR_GLB) as PackedScene
	if cab_scene != null:
		var cab_cad: Node3D = cab_scene.instantiate() as Node3D
		cab_cad.name = "ElevatorCabInteriorCAD"
		cab_cad.position = Vector3(cab_cx, 0.0, cab_cz)
		_cab_body.add_child(cab_cad)
		_apply_cad_material_slots(cab_cad, {
			"tread_plate": _mat_cab_floor,
			"cast_iron": _mat_cab_iron,
			"forged_steel": _mat_cab_trim,
			"armor_door": _mat_cab_armor,
			"brass": _mat_brass,
			"chrome_bezel": _mat_stainless,
			"hazard_yellow": _mat_chevron,
		})

	_add_body_box_proxy(_cab_body, "CabFloorProxy", Vector3(cab_w_x, 0.18, cab_w_z), Vector3(cab_cx, -0.09, cab_cz))
	_add_body_box_proxy(_cab_body, "CabCeilingProxy", Vector3(cab_w_x, 0.16, cab_w_z), Vector3(cab_cx, CAB_HEIGHT + 0.08, cab_cz))

	var cab_h_in: float = CAB_HEIGHT - 0.008
	_add_body_box_proxy(_cab_body, "CabBackProxy", Vector3(0.08, cab_h_in, cab_w_z - 0.164), Vector3(CAB_X_MAX - 0.04, CAB_HEIGHT * 0.5, cab_cz))
	_add_body_box_proxy(_cab_body, "CabNorthProxy", Vector3(cab_w_x - 0.004, cab_h_in, 0.08), Vector3(cab_cx, CAB_HEIGHT * 0.5, CAB_Z_MIN + 0.04))
	_add_body_box_proxy(_cab_body, "CabSouthProxy", Vector3(cab_w_x - 0.004, cab_h_in, 0.08), Vector3(cab_cx, CAB_HEIGHT * 0.5, CAB_Z_MAX - 0.04))

	# Front West return wall (South of doorway) & Doorway header strictly clear of side walls
	var ret_len: float = (CAB_Z_MAX - 0.082) - PORTAL_Z_MAX
	var ret_cz: float = (PORTAL_Z_MAX + CAB_Z_MAX - 0.082) * 0.5
	_add_body_box_proxy(_cab_body, "CabFrontReturnProxy", Vector3(0.10, cab_h_in, ret_len), Vector3(CAB_X_MIN + 0.05, CAB_HEIGHT * 0.5, ret_cz))

	var hdr_h: float = CAB_HEIGHT - PORTAL_HEIGHT - 0.006
	var hdr_len: float = PORTAL_Z_MAX - (CAB_Z_MIN + 0.082)
	var hdr_cz: float = (CAB_Z_MIN + 0.082 + PORTAL_Z_MAX) * 0.5
	_add_body_box_proxy(_cab_body, "CabFrontHeaderProxy", Vector3(0.10, hdr_h, hdr_len), Vector3(CAB_X_MIN + 0.05, PORTAL_HEIGHT + hdr_h * 0.5, hdr_cz))

	# Cab ceiling 90-part CAD НББ cage light (object-space _mat_cab_iron) + OmniLight3D
	_spawn_bulkhead_cage_lamp(_cab_body, "CabCeilingCageLamp", Vector3(3.64, CAB_HEIGHT + 0.004, cab_cz), Vector3(90.0, 0.0, 0.0), Vector3(1.15, 1.15, 1.15), _mat_cab_iron, _mat_lamp_bulb)

	var cab_light: OmniLight3D = OmniLight3D.new()
	cab_light.name = "CabInteriorLight"
	cab_light.position = Vector3(3.72, CAB_HEIGHT - 0.28, cab_cz)
	cab_light.light_color = Color("#f0b46e")
	cab_light.light_energy = 6.5
	cab_light.omni_range = 7.5
	cab_light.omni_attenuation = 1.25
	cab_light.light_volumetric_fog_energy = 0.0
	cab_light.shadow_enabled = false
	_cab_body.add_child(cab_light)
	_facility_lights.append({"light": cab_light, "base": 6.5})

	# Back wall nameplate inside cab
	_add_plaque(
		_cab_body,
		"CabCapacityPlaque",
		Vector3(CAB_X_MAX - 0.084, 1.86, cab_cz),
		Vector3(0.0, -90.0, 0.0),
		0.76,
		0.20,
		"SECTOR 84  •  SERVICE LIFT",
		"MAX LOAD 1000 KG  •  MINATOM-84",
		Color("#ffb000"),
		true,
		true
	)

	# Synchronized 2-Panel Telescoping Inner Cab Doors (X = 2.905 / 2.950)
	_cab_doors = _build_sliding_door_pair(_cab_body, "CabDoors", 2.905, 2.950, 0.0, true)

	# Physical 3D Elevator Button Console mounted on South Cab Wall facing -Z (North)
	_build_cab_button_console()

	# Flush batched cab hex bolts onto _cab_body so they ride with the cab
	if not _cab_brass_bolts.is_empty():
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.name = "CabBrassBoltsMM"
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var cm: CylinderMesh = CylinderMesh.new()
		cm.top_radius = 0.011
		cm.bottom_radius = 0.011
		cm.height = 0.016
		cm.radial_segments = 6
		mm.mesh = cm
		mm.instance_count = _cab_brass_bolts.size()
		for i: int in range(_cab_brass_bolts.size()):
			mm.set_instance_transform(i, _cab_brass_bolts[i])
		mmi.multimesh = mm
		mmi.material_override = _mat_brass
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_cab_body.add_child(mmi)
		_bolt_count += _cab_brass_bolts.size()


func _build_cab_button_console() -> void:
	var console: Node3D = Node3D.new()
	console.name = "ElevatorCabConsole"
	console.position = Vector3(3.96, 1.32, CAB_Z_MAX - 0.085)
	console.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	_cab_body.add_child(console)

	# 92-Part Beveled CAD Cab Console (cabinet, conduits, hollow CRT shroud, intercom grilles, button guards, key housing)
	var con_scene: PackedScene = load(PATH_ELEV_CAB_CONSOLE_GLB) as PackedScene
	if con_scene != null:
		var con_cad: Node3D = con_scene.instantiate() as Node3D
		con_cad.name = "ElevatorCabConsoleCAD"
		console.add_child(con_cad)
		_apply_cad_material_slots(con_cad, {
			"cast_iron": _mat_cab_iron,
			"console_face": _mat_cab_console_face,
			"brass": _mat_brass,
			"chrome_bezel": _mat_stainless,
			"bakelite": _mat_bakelite,
			"forged_steel": _mat_cab_trim,
		})

	# Top header nameplate
	_add_plaque(console, "ConsoleHeaderPlaque", Vector3(0.0, 0.435, 0.116), Vector3.ZERO, 0.88, 0.082, "SECTOR 84  •  LIFT CONTROL", "", Color("#ffb000"), true, true)

	# Phosphor SubViewport CRT status display
	_crt_vp = SubViewport.new()
	_crt_vp.name = "ElevatorCRTViewport"
	_crt_vp.size = Vector2i(480, 160)
	_crt_vp.transparent_bg = false
	_crt_vp.disable_3d = true
	_crt_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	console.add_child(_crt_vp)

	_crt_drawer = _ElevatorCRTDrawer.new(_get_eng_font())
	_crt_drawer.name = "ElevatorCRTDrawer"
	_crt_vp.add_child(_crt_drawer)

	_crt_mat = StandardMaterial3D.new()
	_crt_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_crt_mat.albedo_texture = _crt_vp.get_texture()
	_crt_mat.albedo_color = Color.WHITE
	_crt_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_crt_mat.emission_enabled = true
	_crt_mat.emission_texture = _crt_vp.get_texture()
	_crt_mat.emission = Color.WHITE
	_crt_mat.emission_energy_multiplier = 1.25

	_crt_mesh = MeshInstance3D.new()
	_crt_mesh.name = "ElevatorCRTScreen"
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.60, 0.17)
	_crt_mesh.mesh = qm
	_crt_mesh.material_override = _crt_mat
	_crt_mesh.position = Vector3(0.0, 0.265, 0.136)
	_crt_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	console.add_child(_crt_mesh)

	# 4 Stacked Tactile Floor Buttons + Full-Row Layer-2 Hitboxes covering button AND engraved nameplate!
	var row_ys: Array[float] = [-0.265, -0.150, -0.035, 0.080]
	for fi: int in range(FLOOR_DEFS.size()):
		var fdef: Dictionary = FLOOR_DEFS[fi]
		var ry: float = row_ys[fi]
		var bid: String = "floor_%d" % fi
		_create_tactile_button(
			console,
			bid,
			Vector3(-0.37, ry, 0.128),
			Vector3(0.115, 0.072, 0.026),
			Color("#23332b"),
			Color("#33ff66"),
			str(fdef["code"]),
			Color("#e6dec3"),
			22,
			Vector3(-0.265, ry, 0.126),
			Vector3(0.92, 0.094, 0.11),
			Vector3(0.39, 0.0, 0.015)
		)
		_add_plaque(
			console,
			"FloorBtnPlate_%d" % fi,
			Vector3(0.135, ry, 0.116),
			Vector3.ZERO,
			0.66,
			0.086,
			str(fdef["title"]),
			str(fdef["sub"]),
			Color("#ff6644") if int(fdef["req_clearance"]) >= 3 else Color("#ffb000"),
			false,
			true
		)

	# Bottom Row: Door Open/Close button + Clearance Level 3 Key Switch
	_create_tactile_button(
		console,
		"door_toggle",
		Vector3(-0.26, -0.405, 0.128),
		Vector3(0.34, 0.074, 0.026),
		Color("#2a3731"),
		Color("#ffb000"),
		"DOORS OPEN / CLOSE",
		Color("#e6dec3"),
		18,
		Vector3(-0.04, -0.405, 0.126)
	)

	# Clearance Level 3 Brass Key Switch
	var key_base: Node3D = Node3D.new()
	key_base.name = "ClearanceKeyStation"
	key_base.position = Vector3(0.24, -0.405, 0.122)
	console.add_child(key_base)

	_key_pivot = Node3D.new()
	_key_pivot.name = "ClearanceKeyPivot"
	_key_pivot.position = Vector3(-0.12, 0.0, 0.016)
	key_base.add_child(_key_pivot)
	_add_mesh_box(_key_pivot, "KeyBlade", Vector3(0.010, 0.032, 0.022), Vector3(0.0, 0.0, 0.006), _mat_stainless)
	_add_mesh_box(_key_pivot, "KeyGrip", Vector3(0.014, 0.056, 0.032), Vector3(0.0, 0.0, 0.024), _mat_brass)

	_key_jewel_mat = _make_jewel_mat(Color("#ff2a2a"), 2.0)
	_add_mesh_cyl(key_base, "KeyJewelBezel", 0.016, 0.014, Vector3(-0.05, 0.0, 0.004), _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
	_add_mesh_cyl(key_base, "KeyJewel", 0.011, 0.018, Vector3(-0.05, 0.0, 0.010), _key_jewel_mat, Vector3(90.0, 0.0, 0.0), 12)
	_add_plaque(key_base, "KeyPlate", Vector3(0.11, 0.0, -0.006), Vector3.ZERO, 0.26, 0.072, "CLEARANCE KEY", "LEVEL 3 AUTH", Color("#ffb000"), false, true)

	var key_body: StaticBody3D = StaticBody3D.new()
	key_body.name = "BtnInteractBody_clearance_key"
	key_body.collision_layer = 1 << 1
	key_body.collision_mask = 0
	key_body.set_meta("elev_ctrl_id", "clearance_key")
	key_base.add_child(key_body)
	var key_cs: CollisionShape3D = CollisionShape3D.new()
	var key_box: BoxShape3D = BoxShape3D.new()
	key_box.size = Vector3(0.32, 0.10, 0.11)
	key_cs.shape = key_box
	key_cs.position = Vector3(0.0, 0.0, 0.02)
	key_body.add_child(key_cs)
	_controls["clearance_key"] = {
		"body": key_body,
		"pivot": _key_pivot,
		"base_pos": _key_pivot.position,
		"mat": null,
		"jewel_mat": _key_jewel_mat,
		"base_col": Color("#b58938"),
		"em_col": Color("#33ff66"),
		"tween": null,
	}
	_control_order.append("clearance_key")


func _create_tactile_button(
	parent: Node3D,
	ctrl_id: String,
	pos: Vector3,
	sz: Vector3,
	base_col: Color,
	em_col: Color,
	lbl_txt: String,
	lbl_col: Color,
	fsize: int,
	jewel_pos: Vector3,
	hitbox_size: Vector3 = Vector3.ZERO,
	hitbox_offset: Vector3 = Vector3.ZERO
) -> void:
	_add_mesh_box(parent, "Collar_%s" % ctrl_id, Vector3(sz.x + 0.016, sz.y + 0.016, 0.010), Vector3(pos.x, pos.y, pos.z - sz.z * 0.5), _mat_brass)

	var pivot: Node3D = Node3D.new()
	pivot.name = "BtnPivot_%s" % ctrl_id
	pivot.position = pos
	parent.add_child(pivot)

	var cap_mat: StandardMaterial3D = StandardMaterial3D.new()
	cap_mat.albedo_color = base_col
	cap_mat.roughness = 0.65
	cap_mat.metallic = 0.12
	cap_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	cap_mat.emission_enabled = true
	cap_mat.emission = em_col
	cap_mat.emission_energy_multiplier = 0.10

	var cap_mi: MeshInstance3D = MeshInstance3D.new()
	cap_mi.name = "CapMesh"
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	cap_mi.mesh = bm
	cap_mi.material_override = cap_mat
	pivot.add_child(cap_mi)

	var lbl: Label3D = Label3D.new()
	lbl.name = "CapLabel"
	lbl.text = lbl_txt
	lbl.font = _get_eng_font()
	lbl.font_size = fsize
	var fit_ps: float = (sz.x * 0.86) / maxf(float(lbl_txt.length()) * 11.5, 1.0)
	lbl.pixel_size = clampf(fit_ps, 0.00055, 0.00145)
	lbl.modulate = lbl_col
	lbl.outline_size = 3
	lbl.outline_modulate = Color("#080a09")
	lbl.shaded = true
	lbl.position = Vector3(0.0, 0.0, sz.z * 0.5 + 0.003)
	pivot.add_child(lbl)

	var body: StaticBody3D = StaticBody3D.new()
	body.name = "BtnInteractBody_%s" % ctrl_id
	body.collision_layer = 1 << 1
	body.collision_mask = 0
	body.set_meta("elev_ctrl_id", ctrl_id)
	pivot.add_child(body)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	if hitbox_size != Vector3.ZERO:
		box.size = hitbox_size
		cs.position = hitbox_offset
	else:
		box.size = Vector3(maxf(sz.x + 0.025, 0.10), maxf(sz.y + 0.025, 0.08), 0.10)
		cs.position = Vector3(0.0, 0.0, 0.02)
	cs.shape = box
	body.add_child(cs)

	var j_mat: StandardMaterial3D = _make_jewel_mat(Color("#1f2822"), 0.08)
	_add_mesh_cyl(parent, "JewelBezel_%s" % ctrl_id, 0.015, 0.012, jewel_pos, _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
	_add_mesh_cyl(parent, "JewelLamp_%s" % ctrl_id, 0.010, 0.018, jewel_pos + Vector3(0.0, 0.0, 0.006), j_mat, Vector3(90.0, 0.0, 0.0), 12)

	_controls[ctrl_id] = {
		"body": body,
		"pivot": pivot,
		"base_pos": pos,
		"mat": cap_mat,
		"jewel_mat": j_mat,
		"base_col": base_col,
		"em_col": em_col,
		"tween": null,
	}
	_control_order.append(ctrl_id)


func _build_sliding_door_pair(
	parent: Node3D,
	group_name: String,
	lead_x: float,
	follow_x: float,
	base_y: float,
	sync_physics: bool
) -> Dictionary:
	var root: Node3D = Node3D.new()
	root.name = group_name
	parent.add_child(root)

	var panel_w: float = 0.65
	var panel_h: float = PORTAL_HEIGHT - 0.02
	var cy: float = base_y + panel_h * 0.5 + 0.01
	var lead_closed_z: float = PORTAL_Z_MIN + panel_w * 0.5 - 0.01
	var follow_closed_z: float = PORTAL_Z_MAX - panel_w * 0.5 + 0.01

	var lead_body: AnimatableBody3D = AnimatableBody3D.new()
	lead_body.name = "DoorPanelLead"
	lead_body.collision_layer = 1
	lead_body.collision_mask = 0
	lead_body.sync_to_physics = sync_physics
	lead_body.position = Vector3(lead_x, cy, lead_closed_z)
	root.add_child(lead_body)
	_build_single_door_leaf(lead_body, panel_w, panel_h, true)

	var follow_body: AnimatableBody3D = AnimatableBody3D.new()
	follow_body.name = "DoorPanelFollow"
	follow_body.collision_layer = 1
	follow_body.collision_mask = 0
	follow_body.sync_to_physics = sync_physics
	follow_body.position = Vector3(follow_x, cy, follow_closed_z)
	root.add_child(follow_body)
	_build_single_door_leaf(follow_body, panel_w, panel_h, false)

	return {
		"lead": lead_body,
		"follow": follow_body,
		"lead_closed_z": lead_closed_z,
		"follow_closed_z": follow_closed_z,
	}


func _build_single_door_leaf(leaf_body: AnimatableBody3D, pw: float, ph: float, is_lead: bool) -> void:
	# 90-Part Beveled CAD Telescoping Sliding Door Leaf with hollow vision slit, recessed pull pockets & overhead rollers
	var leaf_scene: PackedScene = load(PATH_ELEV_DOOR_LEAF_GLB) as PackedScene
	if leaf_scene != null:
		var leaf_cad: Node3D = leaf_scene.instantiate() as Node3D
		leaf_cad.name = "ElevatorSlidingDoorLeafCAD"
		leaf_cad.rotation_degrees = Vector3(0.0, 0.0 if is_lead else 180.0, 0.0)
		leaf_body.add_child(leaf_cad)
		_apply_cad_material_slots(leaf_cad, {
			"tread_plate": _mat_cab_floor,
			"armor_door": _mat_cab_armor,
			"forged_steel": _mat_cab_trim,
			"brass": _mat_brass,
			"cast_iron": _mat_cab_iron,
			"glass_window": _mat_cab_vision_glass,
			"bakelite": _mat_bakelite,
			"rubber_black": _mat_rubber,
			"chrome_bezel": _mat_stainless,
		})
		_disable_shadow_on_slot(leaf_cad, "glass")

	_add_body_box_proxy(leaf_body, "DoorLeafProxy", Vector3(0.048, ph, pw), Vector3.ZERO)


func _flush_static_bolts() -> void:
	if not _iron_bolts.is_empty():
		var mmi_i: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi_i.name = "ElevatorIronBoltsMM"
		var mm_i: MultiMesh = MultiMesh.new()
		mm_i.transform_format = MultiMesh.TRANSFORM_3D
		var cm_i: CylinderMesh = CylinderMesh.new()
		cm_i.top_radius = 0.016
		cm_i.bottom_radius = 0.016
		cm_i.height = 0.022
		cm_i.radial_segments = 6
		mm_i.mesh = cm_i
		mm_i.instance_count = _iron_bolts.size()
		for i: int in range(_iron_bolts.size()):
			mm_i.set_instance_transform(i, _iron_bolts[i])
		mmi_i.multimesh = mm_i
		mmi_i.material_override = _mat_cast_iron
		mmi_i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi_i)
		_bolt_count += _iron_bolts.size()

	if not _brass_bolts.is_empty():
		var mmi_b: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi_b.name = "ElevatorBrassBoltsMM"
		var mm_b: MultiMesh = MultiMesh.new()
		mm_b.transform_format = MultiMesh.TRANSFORM_3D
		var cm_b: CylinderMesh = CylinderMesh.new()
		cm_b.top_radius = 0.012
		cm_b.bottom_radius = 0.012
		cm_b.height = 0.018
		cm_b.radial_segments = 6
		mm_b.mesh = cm_b
		mm_b.instance_count = _brass_bolts.size()
		for i: int in range(_brass_bolts.size()):
			mm_b.set_instance_transform(i, _brass_bolts[i])
		mmi_b.multimesh = mm_b
		mmi_b.material_override = _mat_brass
		mmi_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi_b)
		_bolt_count += _brass_bolts.size()


func _resolve_elevator_bus() -> StringName:
	if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_CORRIDOR_REVERB) != -1:
		return TurbineHallAudioRig3D.BUS_CORRIDOR_REVERB
	if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL) != -1:
		return TurbineHallAudioRig3D.BUS_TURBINE_HALL
	return &"Master"


func _load_elev_loop(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path) as AudioStream
	if s is AudioStreamWAV:
		(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	return s


func _load_elev_variants(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		if ResourceLoader.exists(p):
			var s: AudioStream = load(p) as AudioStream
			if s != null:
				out.append(s)
	return out


func _setup_audio() -> void:
	_sfx_rng.randomize()
	TurbineHallAudioRig3D.ensure_hall_reverb_bus()
	var bus_name: StringName = _resolve_elevator_bus()
	_sfx_streams = {
		"btn1": load(PATH_SFX_BUTTON_1) as AudioStream,
		"btn2": load(PATH_SFX_BUTTON_2) as AudioStream,
		"motor": _load_elev_loop(PATH_SFX_MOTOR_LOOP),
		"latch": load(PATH_SFX_LATCH) as AudioStream,
		"chime": load(PATH_SFX_CHIME) as AudioStream,
		"denied": load(PATH_SFX_DENIED) as AudioStream,
	}
	_stream_door_slide = _load_elev_loop(PATH_SFX_DOOR_SLIDE_LOOP)
	_door_open_latch_variants = _load_elev_variants(PATH_SFX_DOOR_OPEN_LATCH)
	_door_close_clunk_variants = _load_elev_variants(PATH_SFX_DOOR_CLOSE_CLUNK)
	_prev_doors_open_frac = _doors_open_frac
	_door_slide_vel_smoothed = 0.0

	_sfx_poly = AudioStreamPolyphonic.new()
	_sfx_poly.polyphony = 8
	_sfx_poly_player = AudioStreamPlayer3D.new()
	_sfx_poly_player.name = "ElevatorCabPolySFX"
	_sfx_poly_player.position = Vector3(3.96, 1.40, PORTAL_Z_CENTER)
	_sfx_poly_player.stream = _sfx_poly
	_sfx_poly_player.bus = bus_name
	_sfx_poly_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_sfx_poly_player.unit_size = 2.2
	_sfx_poly_player.max_distance = 18.0
	_sfx_poly_player.volume_db = 0.0
	_cab_body.add_child(_sfx_poly_player)
	if TurbineHallAudioRig3D.is_audio_playback_supported():
		_sfx_poly_player.play()

	_sfx_motor_player = AudioStreamPlayer3D.new()
	_sfx_motor_player.name = "ElevatorHoistMotorSFX"
	_sfx_motor_player.position = Vector3(4.04, 2.65, (CAB_Z_MIN + CAB_Z_MAX) * 0.5)
	_sfx_motor_player.stream = _sfx_streams.get("motor") as AudioStream
	_sfx_motor_player.bus = bus_name
	_sfx_motor_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_sfx_motor_player.unit_size = 2.0
	_sfx_motor_player.max_distance = 22.0
	_sfx_motor_player.volume_db = -36.0
	_sfx_motor_player.pitch_scale = 0.80
	_cab_body.add_child(_sfx_motor_player)

	_sfx_door_slide_player = AudioStreamPlayer3D.new()
	_sfx_door_slide_player.name = "ElevatorDoorSlideSFX"
	_sfx_door_slide_player.position = Vector3(3.05, 1.45, PORTAL_Z_CENTER)
	_sfx_door_slide_player.stream = _stream_door_slide
	_sfx_door_slide_player.bus = bus_name
	_sfx_door_slide_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_sfx_door_slide_player.unit_size = 2.6
	_sfx_door_slide_player.max_distance = 18.0
	_sfx_door_slide_player.volume_db = -60.0
	_sfx_door_slide_player.pitch_scale = 1.0
	_cab_body.add_child(_sfx_door_slide_player)


func _play_door_variant(variants: Array[AudioStream], vol_db: float, pitch: float = 1.0) -> void:
	if Engine.is_editor_hint() or variants.is_empty() or _sfx_poly_player == null or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var s: AudioStream = variants[_sfx_rng.randi_range(0, variants.size() - 1)]
	if s == null:
		return
	if not _sfx_poly_player.playing:
		_sfx_poly_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _sfx_poly_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(s, 0.0, vol_db, pitch * _sfx_rng.randf_range(0.97, 1.03))


func _play_sfx(key: String, vol_db: float = -7.0, pitch: float = 1.0) -> void:
	if Engine.is_editor_hint() or _sfx_poly_player == null or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var s: AudioStream = _sfx_streams.get(key) as AudioStream
	if s == null:
		return
	if not _sfx_poly_player.playing:
		_sfx_poly_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _sfx_poly_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(s, 0.0, vol_db, pitch)


func _set_motor_running(running: bool) -> void:
	if Engine.is_editor_hint() or _sfx_motor_player == null or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if _motor_fade_tween != null and _motor_fade_tween.is_valid():
		_motor_fade_tween.kill()
		_motor_fade_tween = null
	if running:
		if not _sfx_motor_player.playing:
			_sfx_motor_player.volume_db = -36.0
			_sfx_motor_player.play()
		_motor_fade_tween = create_tween()
		_motor_fade_tween.tween_property(_sfx_motor_player, "volume_db", -14.0, 0.35)
	elif _sfx_motor_player.playing:
		_motor_fade_tween = create_tween()
		_motor_fade_tween.tween_property(_sfx_motor_player, "volume_db", -40.0, 0.28)
		_motor_fade_tween.tween_callback(_sfx_motor_player.stop)


func _on_clearance_changed(_level: int) -> void:
	_update_indicators()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return

	if event.is_action_pressed("interact"):
		var ray_pos: Vector2 = get_viewport().get_visible_rect().size * 0.5
		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			ray_pos = get_viewport().get_mouse_position()
		var hit_id: String = _raycast_control_id(ray_pos)
		if not hit_id.is_empty():
			_activate_control(hit_id)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			var screen_pos: Vector2 = mb.position
			if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
				screen_pos = get_viewport().get_visible_rect().size * 0.5
			var hit_id: String = _raycast_control_id(screen_pos)
			if not hit_id.is_empty():
				_activate_control(hit_id)
				get_viewport().set_input_as_handled()


func _raycast_control_id(screen_pos: Vector2) -> String:
	var vp: Viewport = get_viewport()
	if vp == null:
		return ""
	var cam: Camera3D = vp.get_camera_3d()
	if cam == null:
		return ""
	var world: World3D = get_world_3d()
	if world == null:
		return ""
	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * INTERACT_RANGE_M
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	var op: CharacterBody3D = _find_operator_player()
	if op != null:
		query.exclude = [op.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return ""
	var col_obj: Object = hit.get("collider")
	if col_obj == null or not col_obj.has_meta("elev_ctrl_id"):
		return ""
	return str(col_obj.get_meta("elev_ctrl_id"))


func _find_operator_player() -> CharacterBody3D:
	var p: Node = get_parent()
	if p != null:
		var op: CharacterBody3D = p.get_node_or_null("OperatorPlayer") as CharacterBody3D
		if op != null:
			return op
	return null


func _is_player_blocking_doors() -> bool:
	var op: CharacterBody3D = _find_operator_player()
	if op == null:
		return false
	var p: Vector3 = op.global_position
	if absf(p.y - _cab_y) > 1.8:
		return false
	return p.x > 2.40 and p.x < 3.12 and p.z > (PORTAL_Z_MIN - 0.10) and p.z < (PORTAL_Z_MAX + 0.10)


func _is_player_inside_cab() -> bool:
	var op: CharacterBody3D = _find_operator_player()
	if op == null:
		return false
	var p: Vector3 = op.global_position
	return (
		p.x >= CAB_X_MIN - 0.05
		and p.x <= CAB_X_MAX
		and p.z >= CAB_Z_MIN
		and p.z <= CAB_Z_MAX
		and absf(p.y - _cab_y) < 1.8
	)


func _activate_control(ctrl_id: String) -> void:
	_animate_button_press(ctrl_id)

	if ctrl_id == "clearance_key":
		var next_lvl: int = 3 if GameState.security_clearance_level < 3 else 1
		GameState.set_security_clearance_level(next_lvl)
		_play_sfx("latch", -7.5, 1.05 if next_lvl >= 3 else 0.88)
		_status_banner = "CLEARANCE LVL 3 GRANTED" if next_lvl >= 3 else "CLEARANCE RESET TO LVL 1"
		_denied_flash_timer = 0.0
		_denied_floor = -1
		_update_indicators()
		return

	if ctrl_id == "door_toggle":
		_play_sfx("btn1", -7.5, 1.0)
		if _state == ElevState.IDLE_OPEN:
			if _doors_open_frac > 0.5:
				if _is_player_blocking_doors():
					_play_sfx("denied", -7.0, 0.95)
					_status_banner = "DOORWAY OBSTRUCTED"
					_update_indicators()
					return
				_begin_door_tween(0.0, func() -> void:
					_status_banner = "DOORS CLOSED"
					_update_indicators()
				)
			else:
				_begin_door_tween(1.0, func() -> void:
					_status_banner = "DOORS OPEN - SELECT FLOOR"
					_update_indicators()
				)
		elif _state == ElevState.CLOSING_DOORS:
			_begin_door_tween(1.0, func() -> void:
				_state = ElevState.IDLE_OPEN
				_status_banner = "DOORS OPEN"
				_update_indicators()
			)
		return

	var req_floor: int = -1
	if ctrl_id.begins_with("floor_"):
		req_floor = int(ctrl_id.trim_prefix("floor_"))
	elif ctrl_id.begins_with("call_"):
		req_floor = int(ctrl_id.trim_prefix("call_"))

	if req_floor < 0 or req_floor >= FLOOR_DEFS.size():
		return

	var req_clearance: int = int(FLOOR_DEFS[req_floor]["req_clearance"])
	if GameState.security_clearance_level < req_clearance:
		_play_sfx("denied", -6.5, 1.0)
		_denied_flash_timer = 2.2
		_denied_floor = req_floor
		_status_banner = "ACCESS DENIED: LVL 3 REQ"
		_update_indicators()
		return

	_play_sfx("btn2", -7.5, 1.0 + float(req_floor) * 0.05)
	_denied_flash_timer = 0.0
	_denied_floor = -1
	_command_go_to_floor(req_floor)


func _command_go_to_floor(floor_idx: int) -> void:
	_target_floor = clampi(floor_idx, 0, FLOOR_DEFS.size() - 1)
	if _target_floor == _current_floor and _state == ElevState.IDLE_OPEN:
		if _doors_open_frac < 0.95:
			_state = ElevState.OPENING_DOORS
			_status_banner = "OPENING DOORS"
			_begin_door_tween(1.0, _on_doors_finished_opening)
		else:
			_status_banner = "AT %s" % str(FLOOR_DEFS[_current_floor]["short"])
		_update_indicators()
		return

	if _state == ElevState.MOVING:
		ensure_floor_loaded(_target_floor)
		_status_banner = "REROUTING TO %s" % str(FLOOR_DEFS[_target_floor]["short"])
		_update_indicators()
		return

	if _doors_open_frac <= 0.02:
		ensure_floor_loaded(_target_floor)
		_state = ElevState.MOVING
		_cab_vel_y = 0.0
		_cab_accel_y = 0.0
		_set_motor_running(true)
		_status_banner = "IN TRANSIT TO %s" % str(FLOOR_DEFS[_target_floor]["short"])
		_update_indicators()
		return

	_state = ElevState.CLOSING_DOORS
	_status_banner = "CLOSING DOORS"
	_update_indicators()
	_begin_door_tween(0.0, _on_doors_finished_closing)


func _begin_door_tween(target_frac: float, on_done: Callable) -> void:
	if _door_tween != null and _door_tween.is_valid():
		_door_tween.kill()
	var dist_frac: float = absf(target_frac - _doors_open_frac)
	var dur: float = maxf(0.10, DOOR_DURATION_SEC * dist_frac)
	_play_door_variant(_door_open_latch_variants, -2.0, 1.02 if target_frac > 0.5 else 0.94)
	_door_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_door_tween.tween_method(_set_doors_open_frac, _doors_open_frac, target_frac, dur)
	_door_tween.tween_callback(_on_door_tween_complete.bind(target_frac, on_done))


func _on_door_tween_complete(target_frac: float, on_done: Callable) -> void:
	if target_frac <= 0.05:
		_play_door_variant(_door_close_clunk_variants, -1.0, 0.96)
	else:
		_play_door_variant(_door_open_latch_variants, -5.5, 0.86)
	if on_done.is_valid():
		on_done.call()


func _set_doors_open_frac(frac: float) -> void:
	_doors_open_frac = clampf(frac, 0.0, 1.0)
	_apply_cab_and_door_transforms()


func _on_doors_finished_closing() -> void:
	if _is_player_blocking_doors():
		_state = ElevState.OPENING_DOORS
		_play_sfx("denied", -7.0, 0.92)
		_status_banner = "DOORWAY OBSTRUCTED"
		_begin_door_tween(1.0, _on_doors_finished_opening)
		_update_indicators()
		return
	if _target_floor == _current_floor:
		_state = ElevState.IDLE_OPEN
		_status_banner = "DOORS CLOSED"
		_update_indicators()
		return
	ensure_floor_loaded(_target_floor)
	_state = ElevState.MOVING
	_cab_vel_y = 0.0
	_cab_accel_y = 0.0
	_set_motor_running(true)
	_status_banner = "IN TRANSIT TO %s" % str(FLOOR_DEFS[_target_floor]["short"])
	_update_indicators()


func _on_doors_finished_opening() -> void:
	_state = ElevState.IDLE_OPEN
	_status_banner = "ARRIVED: %s" % str(FLOOR_DEFS[_current_floor]["short"])
	_update_indicators()


func _animate_button_press(ctrl_id: String) -> void:
	if not _controls.has(ctrl_id):
		return
	var entry: Dictionary = _controls[ctrl_id] as Dictionary
	var pivot: Node3D = entry.get("pivot") as Node3D
	if pivot == null:
		return
	if ctrl_id == "clearance_key":
		if _key_tween != null and _key_tween.is_valid():
			_key_tween.kill()
		var target_deg: float = -90.0 if GameState.security_clearance_level >= 3 else 0.0
		_key_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_key_tween.tween_property(pivot, "rotation_degrees:z", target_deg, 0.22)
		return

	var tw: Tween = entry.get("tween") as Tween
	if tw != null and tw.is_valid():
		tw.kill()
	var base_pos: Vector3 = entry.get("base_pos") as Vector3
	var ntw: Tween = create_tween()
	ntw.tween_property(pivot, "position:z", base_pos.z - 0.011, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ntw.tween_property(pivot, "position:z", base_pos.z, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	entry["tween"] = ntw


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	if _denied_flash_timer > 0.0:
		_denied_flash_timer = maxf(0.0, _denied_flash_timer - delta)
		if _denied_flash_timer <= 0.0:
			_denied_floor = -1
			_status_banner = "DOORS OPEN - SELECT FLOOR" if _state == ElevState.IDLE_OPEN else _status_banner
			_update_indicators()

	if not GameState.qa_smoke_mode:
		var vp: Viewport = get_viewport()
		if vp != null:
			var sp: Vector2 = vp.get_mouse_position()
			if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
				sp = vp.get_visible_rect().size * 0.5
			var hid: String = _raycast_control_id(sp)
			if hid != _hovered_ctrl_id:
				_hovered_ctrl_id = hid
				_refresh_control_materials()


func _update_door_slide_audio(delta: float) -> void:
	if not is_instance_valid(_sfx_door_slide_player) or delta <= 0.0:
		return
	var d_frac: float = _doors_open_frac - _prev_doors_open_frac
	_prev_doors_open_frac = _doors_open_frac
	if absf(d_frac) > 0.0005:
		_door_slide_dir = signf(d_frac)
	var inst_vel: float = absf(d_frac) / delta
	_door_slide_vel_smoothed = lerpf(_door_slide_vel_smoothed, inst_vel, clampf(delta * 16.0, 0.0, 1.0))

	var playback_ok: bool = TurbineHallAudioRig3D.is_audio_playback_supported()
	if _door_slide_vel_smoothed > 0.08:
		var vel_norm: float = clampf(_door_slide_vel_smoothed / 1.8, 0.0, 1.0)
		_sfx_door_slide_player.volume_db = lerpf(-22.0, -6.5, vel_norm)
		var target_pitch: float = 1.04 if _door_slide_dir >= 0.0 else 0.94
		_sfx_door_slide_player.pitch_scale = lerpf(_sfx_door_slide_player.pitch_scale, target_pitch, clampf(delta * 12.0, 0.0, 1.0))
		if playback_ok and _stream_door_slide != null and not _sfx_door_slide_player.playing:
			_sfx_door_slide_player.play()
	else:
		_sfx_door_slide_player.volume_db = move_toward(_sfx_door_slide_player.volume_db, -60.0, delta * 120.0)
		if _sfx_door_slide_player.volume_db <= -59.5 and _sfx_door_slide_player.playing:
			_sfx_door_slide_player.stop()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	_update_door_slide_audio(delta)

	if _state == ElevState.CLOSING_DOORS and _is_player_blocking_doors():
		if _door_tween != null and _door_tween.is_valid():
			_door_tween.kill()
		_state = ElevState.OPENING_DOORS
		_play_sfx("denied", -7.0, 0.92)
		_status_banner = "DOORWAY OBSTRUCTED"
		_begin_door_tween(1.0, _on_doors_finished_opening)
		_update_indicators()
		return

	if _state != ElevState.MOVING:
		return

	var target_y: float = float(FLOOR_DEFS[_target_floor]["y"])
	var prev_cab_y: float = _cab_y
	var dy: float = target_y - _cab_y
	var dist: float = absf(dy)
	if dist <= 0.0015:
		var snap_step: float = target_y - prev_cab_y
		_cab_y = target_y
		_cab_vel_y = 0.0
		_cab_accel_y = 0.0
		_current_floor = _target_floor
		_apply_cab_and_door_transforms()
		_sync_riding_player(prev_cab_y, snap_step)
		_set_motor_running(false)
		_play_sfx("chime", -6.0, 1.0)
		_play_sfx("latch", -8.0, 0.90)
		SignalBus.elevator_floor_changed.emit(_current_floor, str(FLOOR_DEFS[_current_floor]["full_name"]))
		_state = ElevState.OPENING_DOORS
		_status_banner = "ARRIVED: %s" % str(FLOOR_DEFS[_current_floor]["short"])
		_begin_door_tween(1.0, _on_doors_finished_opening)
		_update_indicators()
		return

	var dir: float = signf(dy)
	var brake_accel: float = 2.05
	var brake_speed: float = sqrt(2.0 * brake_accel * dist)
	var desired_speed: float = minf(CAB_MAX_SPEED_MPS, maxf(0.035, brake_speed))
	var target_vel: float = dir * desired_speed
	var vel_err: float = target_vel - _cab_vel_y
	var desired_accel: float = clampf(vel_err * 10.0, -CAB_ACCEL_MPS2, CAB_ACCEL_MPS2)
	_cab_accel_y = move_toward(_cab_accel_y, desired_accel, CAB_JERK_MPS3 * delta)
	_cab_vel_y = clampf(_cab_vel_y + _cab_accel_y * delta, -CAB_MAX_SPEED_MPS, CAB_MAX_SPEED_MPS)
	if absf(_cab_vel_y) > 0.035 and signf(_cab_vel_y) == dir:
		var safe_max_speed: float = maxf(0.035, sqrt(2.0 * CAB_ACCEL_MPS2 * dist))
		if absf(_cab_vel_y) > safe_max_speed:
			_cab_vel_y = dir * safe_max_speed
	var step_y: float = _cab_vel_y * delta
	if (target_y - (_cab_y + step_y)) * dir < 0.0 or absf(step_y) > dist:
		step_y = dy

	_cab_y += step_y
	_apply_cab_and_door_transforms()
	_sync_riding_player(prev_cab_y, step_y)

	if is_instance_valid(_sfx_motor_player):
		var speed_norm: float = clampf(absf(_cab_vel_y) / CAB_MAX_SPEED_MPS, 0.0, 1.0)
		_sfx_motor_player.pitch_scale = lerpf(0.68, 0.96, speed_norm)

	var nearest_idx: int = clampi(int(round(_cab_y / 5.0)), 0, FLOOR_DEFS.size() - 1)
	if nearest_idx != _current_floor:
		_current_floor = nearest_idx
		_update_indicators()


func _sync_riding_player(prev_cab_y: float, step_y: float) -> void:
	if not _is_player_inside_cab():
		return
	var op: CharacterBody3D = _find_operator_player()
	if op == null:
		return
	if op.has_method("is_fly_mode") and bool(op.call("is_fly_mode")):
		return
	var was_grounded: bool = op.global_position.y <= prev_cab_y + 0.14 and op.velocity.y <= 0.15
	if was_grounded:
		op.global_position.y = _cab_y
		op.velocity.y = minf(op.velocity.y, -0.25)
		if op.has_method("notify_elevator_ride_frame"):
			op.call("notify_elevator_ride_frame")
	else:
		var new_y: float = op.global_position.y + step_y
		var max_headroom_y: float = _cab_y + CAB_HEIGHT - 1.76
		if new_y < _cab_y:
			new_y = _cab_y
			if op.velocity.y < 0.0:
				op.velocity.y = 0.0
		elif new_y > max_headroom_y:
			new_y = max_headroom_y
			if op.velocity.y > 0.0:
				op.velocity.y = 0.0
		op.global_position.y = new_y


func _apply_cab_and_door_transforms() -> void:
	if is_instance_valid(_cab_body):
		_cab_body.position.y = _cab_y
		_cab_body.force_update_transform()
		if _cab_body.is_inside_tree():
			PhysicsServer3D.body_set_state(_cab_body.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, _cab_body.global_transform)

	var cable_bot_y: float = _cab_y + CAB_HEIGHT + 0.16
	var cable_top_y: float = SHAFT_Y_TOP - 0.52
	var cable_len: float = maxf(0.1, cable_top_y - cable_bot_y)
	var cable_cy: float = (cable_bot_y + cable_top_y) * 0.5
	for hc: MeshInstance3D in _hoist_cables:
		if is_instance_valid(hc):
			hc.position.y = cable_cy
			hc.scale.y = cable_len

	_apply_door_pair_frac(_cab_doors, _doors_open_frac)

	for fi: int in range(_landing_doors.size()):
		var l_frac: float = 0.0
		if fi == _current_floor and absf(_cab_y - float(FLOOR_DEFS[fi]["y"])) < 0.04:
			l_frac = _doors_open_frac
		_apply_door_pair_frac(_landing_doors[fi], l_frac)


func _apply_door_pair_frac(pair: Dictionary, frac: float) -> void:
	if pair.is_empty():
		return
	var lead: Node3D = pair.get("lead") as Node3D
	var follow: Node3D = pair.get("follow") as Node3D
	var lead_z0: float = float(pair.get("lead_closed_z", 0.0))
	var follow_z0: float = float(pair.get("follow_closed_z", 0.0))
	if is_instance_valid(lead):
		lead.position.z = lead_z0 + DOOR_SLIDE_LEAD_M * frac
	if is_instance_valid(follow):
		follow.position.z = follow_z0 + DOOR_SLIDE_FOLLOW_M * frac


func _update_indicators() -> void:
	var dir_int: int = 0
	if _state == ElevState.MOVING:
		dir_int = 1 if _target_floor > _current_floor else -1

	var code_txt: String = str(FLOOR_DEFS[_current_floor]["code"])
	for i: int in range(_landing_floor_labels.size()):
		if is_instance_valid(_landing_floor_labels[i]):
			_landing_floor_labels[i].text = code_txt
		var um: StandardMaterial3D = _landing_up_mats[i] if i < _landing_up_mats.size() else null
		var dm: StandardMaterial3D = _landing_down_mats[i] if i < _landing_down_mats.size() else null
		if um != null:
			var up_on: bool = dir_int > 0
			um.emission = Color("#33ff66") if up_on else Color("#1f2822")
			um.emission_energy_multiplier = 2.0 if up_on else 0.05
		if dm != null:
			var dn_on: bool = dir_int < 0
			dm.emission = Color("#ffb000") if dn_on else Color("#1f2822")
			dm.emission_energy_multiplier = 2.0 if dn_on else 0.05

	if is_instance_valid(_crt_drawer):
		_crt_drawer.update_display(
			code_txt,
			str(FLOOR_DEFS[_current_floor]["title"]),
			_status_banner,
			dir_int,
			GameState.security_clearance_level,
			_denied_flash_timer > 0.0
		)
	if is_instance_valid(_crt_vp):
		_crt_vp.render_target_update_mode = SubViewport.UPDATE_ONCE

	if _key_jewel_mat != null:
		var has_c3: bool = GameState.security_clearance_level >= 3
		_key_jewel_mat.albedo_color = Color("#186a2f") if has_c3 else Color("#6a1818")
		_key_jewel_mat.emission = Color("#33ff66") if has_c3 else Color("#ff2a2a")
		_key_jewel_mat.emission_energy_multiplier = 2.2

	if is_instance_valid(_key_pivot) and (_key_tween == null or not _key_tween.is_valid()):
		_key_pivot.rotation_degrees.z = -90.0 if GameState.security_clearance_level >= 3 else 0.0

	_refresh_control_materials()


func _refresh_control_materials() -> void:
	for cid: String in _controls.keys():
		var entry: Dictionary = _controls[cid] as Dictionary
		var mat: StandardMaterial3D = entry.get("mat") as StandardMaterial3D
		var jmat: StandardMaterial3D = entry.get("jewel_mat") as StandardMaterial3D
		var hovered: bool = (cid == _hovered_ctrl_id)

		var floor_num: int = -1
		if cid.begins_with("floor_"):
			floor_num = int(cid.trim_prefix("floor_"))
		elif cid.begins_with("call_"):
			floor_num = int(cid.trim_prefix("call_"))

		var is_target: bool = (floor_num >= 0 and floor_num == _target_floor and _state != ElevState.IDLE_OPEN)
		var is_current: bool = (floor_num >= 0 and floor_num == _current_floor and _state == ElevState.IDLE_OPEN)
		var is_denied: bool = (floor_num >= 0 and floor_num == _denied_floor and _denied_flash_timer > 0.0)

		if mat != null:
			var em_mult: float = 0.10
			if is_denied:
				mat.emission = Color("#ff2a2a")
				em_mult = 1.40
			elif is_target:
				mat.emission = Color("#ffb000")
				em_mult = 0.72
			elif is_current:
				mat.emission = Color("#33ff66")
				em_mult = 0.48
			else:
				mat.emission = entry.get("em_col") as Color
				em_mult = 0.45 if hovered else 0.12
			mat.emission_energy_multiplier = em_mult

		if jmat != null and cid != "clearance_key":
			if is_denied:
				jmat.emission = Color("#ff2a2a")
				jmat.emission_energy_multiplier = 2.6
			elif is_target:
				jmat.emission = Color("#ffb000")
				jmat.emission_energy_multiplier = 2.2
			elif is_current:
				jmat.emission = Color("#33ff66")
				jmat.emission_energy_multiplier = 2.0
			elif cid == "door_toggle":
				jmat.emission = Color("#ffb000") if _doors_open_frac > 0.5 else Color("#33ff66")
				jmat.emission_energy_multiplier = 1.1
			else:
				jmat.emission = Color("#1f2822")
				jmat.emission_energy_multiplier = 0.08
