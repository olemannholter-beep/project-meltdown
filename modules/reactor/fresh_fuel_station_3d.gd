class_name FreshFuelStation3D
extends Node3D

## Phase 4 Fresh Fuel Loading Station ("Узел загрузки свежих ТВС") in ReactorHall3D.
## Replaces the minimal floor pad at RBMKRefuelState.FRESH_WELL_WORLD (-4.25, 0.0, -64.00 local)
## while preserving exact active pickup well alignment for RZM-488 and --qa-refuel-sequence.
##
## Components:
##   1. 4-Slot Vertical Fresh Fuel Carousel Magazine (beveled stainless funnels, green/amber Bakelite lamps,
##      initialized with 1 starter fresh rod in Slot 0 -> stock 1/4).
##   2. Forklift Pallet Receiving Cradle (Y=0..0.42m, open +X East apron entry for SovietForklift3D).
##   3. Bolted Steel Tool Shadow Board ("ЛОМ") + 3D Forged Octagonal Soviet Crowbar viewmodel & crate lid pry.
##   4. Hoist Lever Control Pedestal (3 pointer-dragged physical spaker levers + Clamp push-button, ZERO 2D HUD).
##   5. FreshFuelJibHoist3D (true multi-body Jolt HingeJoint3D + 6DOF trolley/pendulum + gravity rod upending).

signal stock_changed(available_count: int, capacity: int)
signal crowbar_equipped_changed(equipped: bool)
signal crate_pried_open(crate: FuelPalletBox3D)

const PATH_STATION_GLB: String = "res://assets/models/reactor/fresh_fuel_loading_station.glb"
const PATH_CROWBAR_GLB: String = "res://assets/models/reactor/soviet_crowbar_prybar.glb"
const PATH_FUEL_GLB: String = "res://assets/models/reactor/rbmk_spent_fuel_assembly.glb"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const PATH_ENAMEL_SHADER: String = "res://shared/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_SHADER: String = "res://shared/shaders/weathered_industrial_metal.gdshader"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_PLATE_DIFF: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_diff_2k.png"
const PATH_PLATE_NOR: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_nor_gl_2k.png"
const PATH_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_arm_2k.png"
const PATH_WOOD_DIFF: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_diff_2k.png"
const PATH_WOOD_NOR: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_nor_gl_2k.png"
const PATH_WOOD_ARM: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_arm_2k.png"
const PATH_RUST_COARSE_DIFF: String = "res://assets/materials/polyhaven/rust_coarse_01/rust_coarse_01_diff_1k.png"
const PATH_RUST_COARSE_NOR: String = "res://assets/materials/polyhaven/rust_coarse_01/rust_coarse_01_nor_gl_1k.png"
const PATH_RUST_COARSE_ARM: String = "res://assets/materials/polyhaven/rust_coarse_01/rust_coarse_01_arm_1k.png"

const PATHS_PRY_CREAK: Array[String] = [
	"res://assets/audio/reactor/crowbar_wood_pry_creak_v1.wav",
	"res://assets/audio/reactor/crowbar_wood_pry_creak_v2.wav",
]
const PATHS_NAIL_SNAP: Array[String] = [
	"res://assets/audio/reactor/crowbar_nail_snap_v1.wav",
	"res://assets/audio/reactor/crowbar_nail_snap_v2.wav",
]
const PATHS_LID_CLATTER: Array[String] = [
	"res://assets/audio/reactor/wood_lid_clatter_v1.wav",
	"res://assets/audio/reactor/wood_lid_clatter_v2.wav",
]
const PATHS_FUNNEL_THUD: Array[String] = [
	"res://assets/audio/reactor/fresh_funnel_seat_thud_v1.wav",
	"res://assets/audio/reactor/fresh_funnel_seat_thud_v2.wav",
]
const PATHS_LAMP_RELAY: Array[String] = [
	"res://assets/audio/reactor/fresh_lamp_relay_v1.wav",
	"res://assets/audio/reactor/fresh_lamp_relay_v2.wav",
]
const PATHS_LEVER_DETENT: Array[String] = [
	"res://assets/audio/reactor/booth_lever_detent_v01.wav",
	"res://assets/audio/reactor/booth_lever_detent_v02.wav",
]

const MAGAZINE_LOCAL_POS: Vector3 = Vector3(-0.35, 0.0, -0.35)
const CRADLE_LOCAL_POS: Vector3 = Vector3(3.10, 0.0, -4.60)
const BOARD_LOCAL_POS: Vector3 = Vector3(-2.05, 0.0, -1.50)
const BOARD_LOCAL_ROT_DEG: Vector3 = Vector3(0.0, -18.0, 0.0)
const PEDESTAL_LOCAL_POS: Vector3 = Vector3(1.80, 0.0, -9.40)
const PEDESTAL_LOCAL_ROT_DEG: Vector3 = Vector3(0.0, 82.0, 0.0)
const JIB_LOCAL_POS: Vector3 = Vector3(-1.20, 0.0, -4.40)
const JIB_LOCAL_ROT_DEG: Vector3 = Vector3(0.0, -32.0, 0.0)
const CROWBAR_ITEM_ID: String = "soviet_crowbar_lom"

const TURRET_SLOT_OFFSETS: Array[Vector3] = [
	Vector3(0.35, 0.0, 0.35),    # Slot 0 -> Station (0, 0, 0) = exact FRESH_WELL_WORLD!
	Vector3(-0.35, 0.0, 0.35),   # Slot 1
	Vector3(-0.35, 0.0, -0.35),  # Slot 2
	Vector3(0.35, 0.0, -0.35),   # Slot 3
]
const ROD_SEATED_HEAD_LOCAL_Y: float = 0.96
const CAPACITY: int = 4
const INTERACT_RANGE_M: float = 4.6
const PRY_DURATION_SEC: float = 0.85

const VIEWMODEL_CROWBAR_POS: Vector3 = Vector3(0.28, -0.22, -0.58)
const VIEWMODEL_CROWBAR_ROT_DEG: Vector3 = Vector3(68.0, 14.0, -18.0)
const VIEWMODEL_CROWBAR_SCALE: Vector3 = Vector3(0.55, 0.55, 0.55)

var _rod_slots: Array[bool] = [true, false, false, false]
var _turret_step: int = 0
var _external_active_rod_managed: bool = false

var _mag_root: Node3D = null
var _turret_node: Node3D = null
var _cradle_root: Node3D = null
var _board_root: Node3D = null
var _pedestal_root: Node3D = null
var _jib_hoist: FreshFuelJibHoist3D = null
var _crowbar_node: Node3D = null
var _crowbar_orig_parent: Node3D = null
var _crowbar_rack_local_xf: Transform3D = Transform3D.IDENTITY

var _lever_pivots: Dictionary = {}       # "boom" / "trolley" / "winch" -> Node3D
var _lever_bodies: Dictionary = {}       # "boom" / "trolley" / "winch" -> StaticBody3D
var _lever_values: Dictionary = {"boom": 0.0, "trolley": 0.0, "winch": 0.0}
var _lever_tweens: Dictionary = {}
var _clamp_btn_pivot: Node3D = null
var _clamp_btn_body: StaticBody3D = null
var _clamp_btn_tween: Tween = null
var _turret_tween: Tween = null
var _crowbar_tween: Tween = null

var _lamp_meshes: Array[MeshInstance3D] = []
var _seated_slot_rods: Array[Node3D] = []
var _pedestal_lamp_mesh: MeshInstance3D = null

var _crowbar_body: StaticBody3D = null
var _crowbar_col: CollisionShape3D = null
var _board_body: StaticBody3D = null
var _static_body: StaticBody3D = null

var _crowbar_equipped: bool = false
var _crowbar_in_rack: bool = true
var _cached_inv: PlayerInventoryController3D = null
var _green_zone_decal: Decal = null
var _green_zone_tex: ImageTexture = null
var _viewmodel_pivot: Node3D = null
var _viewmodel_cam: Camera3D = null
var _active_drag_lever: String = ""
var _lever_drag_accum: float = 0.0
var _prying_active: bool = false
var _pry_target_crate: FuelPalletBox3D = null
var _pry_progress: float = 0.0
var _pry_creak_played: bool = false

var _station_spot: SpotLight3D = null
var _facility_lights: Array[Dictionary] = []
var _mats_cache: Dictionary = {}
var _proxy_count: int = 0
var _elapsed: float = 0.0

var _mag_audio: AudioStreamPlayer3D = null
var _ped_audio: AudioStreamPlayer3D = null
var _pry_audio: AudioStreamPlayer3D = null
var _pry_creak_streams: Array[AudioStream] = []
var _nail_snap_streams: Array[AudioStream] = []
var _lid_clatter_streams: Array[AudioStream] = []
var _funnel_thud_streams: Array[AudioStream] = []
var _lamp_relay_streams: Array[AudioStream] = []
var _detent_streams: Array[AudioStream] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	if not is_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		add_to_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES)

	_init_pbr_materials()
	_build_station_cad_and_proxies()
	_build_jib_hoist()
	_build_crowbar()
	_build_station_lighting()
	_setup_audio()
	_sync_magazine_visuals(true)


func _exit_tree() -> void:
	_kill_all_tweens()
	_detach_crowbar_viewmodel()

	for asp: AudioStreamPlayer3D in [_mag_audio, _ped_audio, _pry_audio]:
		if is_instance_valid(asp):
			asp.stop()
			asp.stream = null
	_mag_audio = null
	_ped_audio = null
	_pry_audio = null
	_pry_creak_streams.clear()
	_nail_snap_streams.clear()
	_lid_clatter_streams.clear()
	_funnel_thud_streams.clear()
	_lamp_relay_streams.clear()
	_detent_streams.clear()

	for k: Variant in _mats_cache.keys():
		var mv: Variant = _mats_cache[k]
		if mv is StandardMaterial3D:
			var sm: StandardMaterial3D = mv as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
		elif mv is ShaderMaterial:
			var sh: ShaderMaterial = mv as ShaderMaterial
			sh.set_shader_parameter("albedo_tex", null)
			sh.set_shader_parameter("normal_tex", null)
			sh.set_shader_parameter("arm_tex", null)
			sh.set_shader_parameter("rust_albedo_tex", null)
	_mats_cache.clear()

	_lever_pivots.clear()
	_lever_bodies.clear()
	_lamp_meshes.clear()
	_seated_slot_rods.clear()
	_facility_lights.clear()
	_station_spot = null
	_pedestal_lamp_mesh = null
	_clamp_btn_pivot = null
	_clamp_btn_body = null
	_crowbar_body = null
	_crowbar_col = null
	_board_body = null
	_static_body = null
	_crowbar_node = null
	_crowbar_orig_parent = null
	_viewmodel_cam = null
	_pry_target_crate = null
	_jib_hoist = null
	_mag_root = null
	_turret_node = null
	_cradle_root = null
	_board_root = null
	_pedestal_root = null
	_cached_inv = null
	if is_instance_valid(_green_zone_decal):
		_green_zone_decal.texture_albedo = null
	_green_zone_decal = null
	_green_zone_tex = null


func _kill_all_tweens() -> void:
	for tw_v: Variant in _lever_tweens.values():
		var tw: Tween = tw_v as Tween
		if tw != null and tw.is_valid():
			tw.kill()
	_lever_tweens.clear()
	for tw_single: Tween in [_clamp_btn_tween, _turret_tween, _crowbar_tween]:
		if tw_single != null and tw_single.is_valid():
			tw_single.kill()
	_clamp_btn_tween = null
	_turret_tween = null
	_crowbar_tween = null


func is_dragging() -> bool:
	return not _active_drag_lever.is_empty() or _prying_active


func cancel_drag() -> void:
	if not _active_drag_lever.is_empty():
		_release_hoist_lever(_active_drag_lever)
		_active_drag_lever = ""
	_prying_active = false
	_pry_target_crate = null
	_pry_progress = 0.0
	_pry_creak_played = false


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_jib_hoist() -> FreshFuelJibHoist3D:
	return _jib_hoist


func get_available_rod_count() -> int:
	var c: int = 0
	for b: bool in _rod_slots:
		if b:
			c += 1
	return c


func get_capacity() -> int:
	return CAPACITY


func has_available_rod() -> bool:
	return get_available_rod_count() > 0


func get_active_pickup_world_pos() -> Vector3:
	return global_position if is_inside_tree() else position


func set_external_active_rod_managed(managed: bool) -> void:
	if _external_active_rod_managed == managed:
		return
	_external_active_rod_managed = managed
	_sync_magazine_visuals(true)


func get_slot_world_pos(slot_idx: int) -> Vector3:
	if slot_idx < 0 or slot_idx >= CAPACITY:
		return get_active_pickup_world_pos()
	var local_off: Vector3 = _get_turret_slot_offset_after_rotation(slot_idx)
	var pos_station: Vector3 = MAGAZINE_LOCAL_POS + local_off + Vector3(0.0, ROD_SEATED_HEAD_LOCAL_Y, 0.0)
	return to_global(pos_station) if is_inside_tree() else (position + pos_station)


func find_nearest_open_slot(world_pos: Vector3, max_radius_m: float = 0.28) -> int:
	var best_idx: int = -1
	var best_d: float = max_radius_m
	for i: int in range(CAPACITY):
		if _rod_slots[i]:
			continue
		var sp: Vector3 = get_slot_world_pos(i)
		var d: float = Vector2(world_pos.x - sp.x, world_pos.z - sp.z).length()
		if d <= best_d:
			best_d = d
			best_idx = i
	return best_idx


func find_first_open_slot() -> int:
	for i: int in range(CAPACITY):
		if not _rod_slots[i]:
			return i
	return -1


func get_cradle_world_center() -> Vector3:
	return to_global(CRADLE_LOCAL_POS) if is_inside_tree() else (position + CRADLE_LOCAL_POS)


func is_crate_docked_in_cradle(crate: FuelPalletBox3D) -> bool:
	if not is_instance_valid(crate):
		return false
	var c_pos: Vector3 = get_cradle_world_center()
	var d_xz: float = Vector2(crate.global_position.x - c_pos.x, crate.global_position.z - c_pos.z).length()
	return d_xz <= 1.10 and crate.global_position.y <= 0.22


func get_docked_crate() -> FuelPalletBox3D:
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	for node: Node in tree.get_nodes_in_group("fuel_pallet_boxes"):
		if node is FuelPalletBox3D:
			var crate: FuelPalletBox3D = node as FuelPalletBox3D
			if is_crate_docked_in_cradle(crate):
				return crate
	return null


func _sync_global_fresh_stock_telemetry() -> void:
	if Engine.is_editor_hint():
		return
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("set_fresh_fuel_stock"):
		gs.call("set_fresh_fuel_stock", get_available_rod_count(), CAPACITY)


func consume_fresh_rod() -> bool:
	var active_idx: int = _get_active_slot_index()
	if _rod_slots[active_idx]:
		_rod_slots[active_idx] = false
		_auto_rotate_to_stocked_slot()
		_sync_magazine_visuals(false)
		_sync_global_fresh_stock_telemetry()
		stock_changed.emit(get_available_rod_count(), CAPACITY)
		return true

	for i: int in range(CAPACITY):
		if _rod_slots[i]:
			_rod_slots[i] = false
			_turret_step = i % CAPACITY
			_auto_rotate_to_stocked_slot()
			_sync_magazine_visuals(false)
			_sync_global_fresh_stock_telemetry()
			stock_changed.emit(get_available_rod_count(), CAPACITY)
			return true
	return false


func qa_reset_starter_stock() -> void:
	_rod_slots = [true, false, false, false]
	_turret_step = 0
	if _turret_tween != null and _turret_tween.is_valid():
		_turret_tween.kill()
	if is_instance_valid(_turret_node):
		_turret_node.rotation.y = 0.0
	_sync_magazine_visuals(true)
	_sync_global_fresh_stock_telemetry()
	stock_changed.emit(get_available_rod_count(), CAPACITY)


func insert_fresh_rod_into_slot(slot_idx: int, rod_body: RigidBody3D = null) -> bool:
	if slot_idx < 0 or slot_idx >= CAPACITY or _rod_slots[slot_idx]:
		return false
	_rod_slots[slot_idx] = true
	if is_instance_valid(rod_body):
		var p: Node = rod_body.get_parent()
		if p != null:
			p.remove_child(rod_body)
		rod_body.queue_free()

	_auto_rotate_to_stocked_slot()
	_sync_magazine_visuals(false)
	_play_one_shot(_mag_audio, _funnel_thud_streams, -3.0)
	_play_one_shot(_mag_audio, _lamp_relay_streams, -5.0)
	_sync_global_fresh_stock_telemetry()
	stock_changed.emit(get_available_rod_count(), CAPACITY)
	return true


func _get_active_slot_index() -> int:
	# Slot i rotates around +Y by _turret_step * +90 deg; slot at (+0.35, +0.35) is active!
	return posmod(_turret_step, CAPACITY)


func _get_turret_slot_offset_after_rotation(slot_idx: int) -> Vector3:
	var base_off: Vector3 = TURRET_SLOT_OFFSETS[slot_idx]
	var ang: float = float(_turret_step) * PI * 0.5
	return base_off.rotated(Vector3.UP, ang)


func _auto_rotate_to_stocked_slot() -> void:
	var active_idx: int = _get_active_slot_index()
	if _rod_slots[active_idx]:
		return
	for i: int in range(CAPACITY):
		if _rod_slots[i]:
			_turret_step = i % CAPACITY
			_animate_turret_to_step()
			return


func _animate_turret_to_step() -> void:
	if not is_instance_valid(_turret_node):
		return
	var target_y: float = float(_turret_step) * PI * 0.5
	if _turret_tween != null and _turret_tween.is_valid():
		_turret_tween.kill()
	if not is_inside_tree():
		_turret_node.rotation.y = target_y
		return
	_turret_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	_turret_tween.tween_property(_turret_node, "rotation:y", target_y, 0.55)


func _init_pbr_materials() -> void:
	_mats_cache.clear()
	var sh_enamel: Shader = load(PATH_ENAMEL_SHADER) as Shader if ResourceLoader.exists(PATH_ENAMEL_SHADER) else null
	var sh_weath: Shader = load(PATH_WEATHERED_SHADER) as Shader if ResourceLoader.exists(PATH_WEATHERED_SHADER) else null
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D if ResourceLoader.exists(PATH_GREEN_DIFF) else null
	var green_nor: Texture2D = load(PATH_GREEN_NOR) as Texture2D if ResourceLoader.exists(PATH_GREEN_NOR) else null
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D if ResourceLoader.exists(PATH_GREEN_ARM) else null
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D if ResourceLoader.exists(PATH_RUSTY_DIFF) else null
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR) as Texture2D if ResourceLoader.exists(PATH_RUSTY_NOR) else null
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D if ResourceLoader.exists(PATH_RUSTY_ARM) else null
	var plate_diff: Texture2D = load(PATH_PLATE_DIFF) as Texture2D if ResourceLoader.exists(PATH_PLATE_DIFF) else null
	var plate_nor: Texture2D = load(PATH_PLATE_NOR) as Texture2D if ResourceLoader.exists(PATH_PLATE_NOR) else null
	var plate_arm: Texture2D = load(PATH_PLATE_ARM) as Texture2D if ResourceLoader.exists(PATH_PLATE_ARM) else null
	var wood_diff: Texture2D = load(PATH_WOOD_DIFF) as Texture2D if ResourceLoader.exists(PATH_WOOD_DIFF) else null
	var wood_nor: Texture2D = load(PATH_WOOD_NOR) as Texture2D if ResourceLoader.exists(PATH_WOOD_NOR) else null
	var wood_arm: Texture2D = load(PATH_WOOD_ARM) as Texture2D if ResourceLoader.exists(PATH_WOOD_ARM) else null
	var rc_diff: Texture2D = load(PATH_RUST_COARSE_DIFF) as Texture2D if ResourceLoader.exists(PATH_RUST_COARSE_DIFF) else null
	var rc_nor: Texture2D = load(PATH_RUST_COARSE_NOR) as Texture2D if ResourceLoader.exists(PATH_RUST_COARSE_NOR) else null
	var rc_arm: Texture2D = load(PATH_RUST_COARSE_ARM) as Texture2D if ResourceLoader.exists(PATH_RUST_COARSE_ARM) else null

	if sh_enamel != null and green_diff != null:
		var olive: ShaderMaterial = ShaderMaterial.new()
		olive.shader = sh_enamel
		olive.set_shader_parameter("enamel_color", Color("#23332b"))
		olive.set_shader_parameter("base_roughness", 0.46)
		olive.set_shader_parameter("base_metallic", 0.22)
		olive.set_shader_parameter("rust_patch_amount", 0.50)
		olive.set_shader_parameter("chip_amount", 0.58)
		olive.set_shader_parameter("oil_strength", 0.65)
		olive.set_shader_parameter("uv_scale", 0.85)
		olive.set_shader_parameter("albedo_tex", green_diff)
		olive.set_shader_parameter("normal_tex", green_nor)
		olive.set_shader_parameter("arm_tex", green_arm)
		olive.set_shader_parameter("rust_albedo_tex", rusty_diff)
		_mats_cache["olive"] = olive

		var accent: ShaderMaterial = olive.duplicate() as ShaderMaterial
		accent.set_shader_parameter("enamel_color", Color("#364940"))
		_mats_cache["accent"] = accent

	if sh_weath != null and rusty_diff != null:
		var dark_st: ShaderMaterial = ShaderMaterial.new()
		dark_st.shader = sh_weath
		dark_st.set_shader_parameter("wear_mode", 3)
		dark_st.set_shader_parameter("base_color", Color("#24292e"))
		dark_st.set_shader_parameter("secondary_color", Color("#522414"))
		dark_st.set_shader_parameter("uv_scale", 1.15)
		dark_st.set_shader_parameter("normal_strength", 1.35)
		dark_st.set_shader_parameter("base_roughness", 0.48)
		dark_st.set_shader_parameter("base_metallic", 0.80)
		dark_st.set_shader_parameter("wear_amount", 0.72)
		dark_st.set_shader_parameter("albedo_tex", rusty_diff)
		dark_st.set_shader_parameter("normal_tex", rusty_nor)
		dark_st.set_shader_parameter("arm_tex", rusty_arm)
		_mats_cache["dark_steel"] = dark_st

		var cast_iron: ShaderMaterial = dark_st.duplicate() as ShaderMaterial
		cast_iron.set_shader_parameter("base_color", Color("#181b1e"))
		cast_iron.set_shader_parameter("base_roughness", 0.56)
		_mats_cache["cast_iron"] = cast_iron

		var yel: ShaderMaterial = ShaderMaterial.new()
		yel.shader = sh_weath
		yel.set_shader_parameter("wear_mode", 0)
		yel.set_shader_parameter("base_color", Color("#e59d14"))
		yel.set_shader_parameter("secondary_color", Color("#381e12"))
		yel.set_shader_parameter("uv_scale", 1.05)
		yel.set_shader_parameter("normal_strength", 0.90)
		yel.set_shader_parameter("base_roughness", 0.46)
		yel.set_shader_parameter("base_metallic", 0.14)
		yel.set_shader_parameter("wear_amount", 0.32)
		yel.set_shader_parameter("kickplate_y_max", -1.0)
		yel.set_shader_parameter("albedo_tex", plate_diff if plate_diff != null else rusty_diff)
		yel.set_shader_parameter("normal_tex", plate_nor if plate_nor != null else rusty_nor)
		yel.set_shader_parameter("arm_tex", plate_arm if plate_arm != null else rusty_arm)
		_mats_cache["yellow"] = yel

	# Brushed Stainless Funnel Collars (Poly Haven metal_plate 2K)
	var stainless: StandardMaterial3D = StandardMaterial3D.new()
	stainless.albedo_color = Color("#bbc5cb")
	if plate_diff != null:
		stainless.albedo_texture = plate_diff
	if plate_nor != null:
		stainless.normal_enabled = true
		stainless.normal_texture = plate_nor
		stainless.normal_scale = 0.48
	if plate_arm != null:
		stainless.ao_enabled = true
		stainless.ao_texture = plate_arm
		stainless.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		stainless.roughness_texture = plate_arm
		stainless.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	stainless.metallic = 0.92
	stainless.roughness = 0.24
	_mats_cache["stainless"] = stainless

	# Weathered Timber Shadow Board (Poly Haven weathered_brown_planks 2K)
	var wood_mat: StandardMaterial3D = StandardMaterial3D.new()
	wood_mat.albedo_color = Color("#9b7c5c")
	if wood_diff != null:
		wood_mat.albedo_texture = wood_diff
	if wood_nor != null:
		wood_mat.normal_enabled = true
		wood_mat.normal_texture = wood_nor
		wood_mat.normal_scale = 1.0
	if wood_arm != null:
		wood_mat.ao_enabled = true
		wood_mat.ao_texture = wood_arm
		wood_mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		wood_mat.roughness_texture = wood_arm
		wood_mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	wood_mat.roughness = 0.85
	_mats_cache["wood"] = wood_mat

	# Forged Red-Oxide Crowbar (Poly Haven rust_coarse_01 1K)
	var red_oxide: StandardMaterial3D = StandardMaterial3D.new()
	red_oxide.albedo_color = Color("#9e3322")
	if rc_diff != null:
		red_oxide.albedo_texture = rc_diff
	if rc_nor != null:
		red_oxide.normal_enabled = true
		red_oxide.normal_texture = rc_nor
		red_oxide.normal_scale = 0.95
	if rc_arm != null:
		red_oxide.ao_enabled = true
		red_oxide.ao_texture = rc_arm
		red_oxide.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		red_oxide.roughness_texture = rc_arm
		red_oxide.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	red_oxide.metallic = 0.35
	red_oxide.roughness = 0.56
	_mats_cache["red_oxide"] = red_oxide

	var alarm_red: StandardMaterial3D = StandardMaterial3D.new()
	alarm_red.albedo_color = Color("#c8221a")
	alarm_red.metallic = 0.16
	alarm_red.roughness = 0.36
	_mats_cache["alarm_red"] = alarm_red

	var brass: StandardMaterial3D = StandardMaterial3D.new()
	brass.albedo_color = Color("#a88332")
	brass.metallic = 0.88
	brass.roughness = 0.30
	_mats_cache["brass"] = brass

	var bakelite: StandardMaterial3D = StandardMaterial3D.new()
	bakelite.albedo_color = Color("#141414")
	bakelite.roughness = 0.28
	_mats_cache["bakelite"] = bakelite

	var rubber: StandardMaterial3D = StandardMaterial3D.new()
	rubber.albedo_color = Color("#151617")
	rubber.roughness = 0.86
	_mats_cache["rubber"] = rubber

	var plaque: StandardMaterial3D = StandardMaterial3D.new()
	plaque.albedo_color = Color("#131615")
	plaque.metallic = 0.55
	plaque.roughness = 0.50
	_mats_cache["plaque"] = plaque

	var lamp_green: StandardMaterial3D = StandardMaterial3D.new()
	lamp_green.albedo_color = Color("#189c3a")
	lamp_green.roughness = 0.20
	lamp_green.emission_enabled = true
	lamp_green.emission = Color("#33ff66")
	lamp_green.emission_energy_multiplier = 2.0
	_mats_cache["lamp_green"] = lamp_green

	var lamp_amber: StandardMaterial3D = StandardMaterial3D.new()
	lamp_amber.albedo_color = Color("#a86a0c")
	lamp_amber.roughness = 0.22
	lamp_amber.emission_enabled = true
	lamp_amber.emission = Color("#ffb000")
	lamp_amber.emission_energy_multiplier = 1.6
	_mats_cache["lamp_amber"] = lamp_amber

	var zirc: StandardMaterial3D = stainless.duplicate() as StandardMaterial3D
	zirc.albedo_color = Color("#9eb2bf")
	zirc.metallic = 0.86
	zirc.roughness = 0.26
	_mats_cache["zirconium"] = zirc


func _apply_pbr_overrides_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				if sm != null:
					var mn: String = sm.resource_name.to_lower()
					mi.set_surface_override_material(si, _resolve_station_mat(mn))
	for ch: Node in node.get_children():
		_apply_pbr_overrides_recursive(ch)


func _resolve_station_mat(mn: String) -> Material:
	if mn.contains("olive"):
		return _mats_cache.get("olive", _mats_cache.get("dark_steel")) as Material
	if mn.contains("accent"):
		return _mats_cache.get("accent", _mats_cache.get("olive")) as Material
	if mn.contains("yellow"):
		return _mats_cache.get("yellow") as Material
	if mn.contains("cast_iron") or mn.contains("iron"):
		return _mats_cache.get("cast_iron") as Material
	if mn.contains("stainless"):
		return _mats_cache.get("stainless") as Material
	if mn.contains("timber") or mn.contains("wood"):
		return _mats_cache.get("wood") as Material
	if mn.contains("red_oxide"):
		return _mats_cache.get("red_oxide") as Material
	if mn.contains("alarm_red"):
		return _mats_cache.get("alarm_red") as Material
	if mn.contains("brass"):
		return _mats_cache.get("brass") as Material
	if mn.contains("bakelite"):
		return _mats_cache.get("bakelite") as Material
	if mn.contains("rubber"):
		return _mats_cache.get("rubber") as Material
	if mn.contains("plaque"):
		return _mats_cache.get("plaque") as Material
	if mn.contains("lamp_green"):
		return _mats_cache.get("lamp_green") as Material
	if mn.contains("lamp_amber"):
		return _mats_cache.get("lamp_amber") as Material
	return _mats_cache.get("dark_steel") as Material


func _build_station_cad_and_proxies() -> void:
	_proxy_count = 0
	_lamp_meshes.clear()
	_seated_slot_rods.clear()
	_lever_pivots.clear()
	_lever_bodies.clear()

	var packed: PackedScene = load(PATH_STATION_GLB) as PackedScene if ResourceLoader.exists(PATH_STATION_GLB) else null
	var cad_inst: Node3D = packed.instantiate() as Node3D if packed != null else Node3D.new()
	_apply_pbr_overrides_recursive(cad_inst)

	var kremlin_font: Font = load(PATH_KREMLIN_FONT) as Font if ResourceLoader.exists(PATH_KREMLIN_FONT) else null

	_static_body = StaticBody3D.new()
	_static_body.name = "FreshFuelStationStaticBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 1
	add_child(_static_body)

	# 1. 4-Slot Vertical Fresh Fuel Carousel Magazine (Slot 0 sits at exact (0,0,0)!)
	_mag_root = cad_inst.find_child("MagazineCabinet", true, false) as Node3D
	if _mag_root == null:
		_mag_root = Node3D.new()
		_mag_root.name = "MagazineCabinet"
	_reparent_local(_mag_root, self, MAGAZINE_LOCAL_POS)
	_turret_node = _mag_root.find_child("CarouselTurret", true, false) as Node3D

	for li: int in range(CAPACITY):
		var dome: MeshInstance3D = _mag_root.find_child("LampDome_%d" % li, true, false) as MeshInstance3D
		_lamp_meshes.append(dome)
		_seated_slot_rods.append(null)

	# Grounded Cyrillic stencil plaques flush on East & South faces of Magazine
	_add_grounded_label(_mag_root, "MagPlaqueE", Vector3(0.706, 0.75, 0.0), Vector3(0.0, 90.0, 0.0), "УЗЕЛ ЗАГРУЗКИ\nСВЕЖИХ ТВС", Color("#ffb000"), kremlin_font, 0.0014)
	_add_grounded_label(_mag_root, "MagPlaqueS", Vector3(0.0, 0.75, 0.706), Vector3.ZERO, "УЗЕЛ ЗАГРУЗКИ\nСВЕЖИХ ТВС", Color("#ffb000"), kremlin_font, 0.0014)

	# Analytical Jolt proxy for Magazine: smooth 0.66m cylinder so player capsule glides around (-4.0, Z) without snagging,
	# plus dedicated layer-(1<<5) FunnelRimSlats for physical fuel rod sleeve guidance.
	_add_cyl_proxy(_static_body, "MagCabinetBodyProxy", 0.66, 0.86, MAGAZINE_LOCAL_POS + Vector3(0.0, 0.43, 0.0))
	var funnel_body: StaticBody3D = StaticBody3D.new()
	funnel_body.name = "FunnelRimStaticBody"
	funnel_body.collision_layer = 1 << 5
	funnel_body.collision_mask = 0
	add_child(funnel_body)
	for s_off: Vector3 in TURRET_SLOT_OFFSETS:
		for si: int in range(8):
			var a: float = TAU * float(si) / 8.0
			var rim_pos: Vector3 = MAGAZINE_LOCAL_POS + s_off + Vector3(cos(a) * 0.175, 0.90, sin(a) * 0.175)
			_add_box_proxy(funnel_body, "FunnelRimSlat_%d_%d" % [int(s_off.x * 100.0 + s_off.z * 10.0), si], Vector3(0.08, 0.11, 0.032), rim_pos, Vector3(24.0, rad_to_deg(-a) + 90.0, 0.0))

	# 2. Flush Painted Green Forklift Loading Zone (replaces raised steel cradle rails/grate)
	_cradle_root = null
	_build_green_loading_zone(kremlin_font)

	# Wooden-lid stowage zone pad beside Receiving Cradle (clear of East +X forklift lane)
	var lid_zone_pos: Vector3 = CRADLE_LOCAL_POS + Vector3(0.0, 0.002, 4.10)
	var lz_border: MeshInstance3D = MeshInstance3D.new()
	lz_border.name = "LidStowageZoneBorder"
	var lzm: BoxMesh = BoxMesh.new()
	lzm.size = Vector3(1.36, 0.004, 3.92)
	lz_border.mesh = lzm
	lz_border.material_override = _mats_cache.get("yellow") as Material
	lz_border.position = lid_zone_pos
	lz_border.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lz_border)
	var lz_inner: MeshInstance3D = MeshInstance3D.new()
	lz_inner.name = "LidStowageZoneDeck"
	var lzi: BoxMesh = BoxMesh.new()
	lzi.size = Vector3(1.22, 0.005, 3.78)
	lz_inner.mesh = lzi
	lz_inner.material_override = _mats_cache.get("cast_iron") as Material
	lz_inner.position = lid_zone_pos + Vector3(0.0, 0.001, 0.0)
	lz_inner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lz_inner)
	_add_grounded_label(self, "LidStowageZoneLabel", lid_zone_pos + Vector3(0.0, 0.006, 0.0), Vector3(-90.0, 90.0, 0.0), "ЗОНА КРЫШЕК  •  ТВС", Color("#ffb000"), kremlin_font, 0.0016)

	# 3. Bolted Steel Tool Shadow Board ("ЛОМ")
	_board_root = cad_inst.find_child("ToolShadowBoard", true, false) as Node3D
	if _board_root == null:
		_board_root = Node3D.new()
		_board_root.name = "ToolShadowBoard"
	_reparent_local(_board_root, self, BOARD_LOCAL_POS)
	_board_root.rotation_degrees = BOARD_LOCAL_ROT_DEG

	_add_grounded_label(_board_root, "BoardTitleLabel", Vector3(0.084, 1.74, 0.0), Vector3(0.0, 90.0, 0.0), "ЛОМ", Color("#ffb000"), kremlin_font, 0.0020)
	_add_box_proxy(_static_body, "ToolShadowBoardProxy", Vector3(0.42, 1.92, 1.66), BOARD_LOCAL_POS + Vector3(0.0, 0.96, 0.0), BOARD_LOCAL_ROT_DEG)

	_board_body = StaticBody3D.new()
	_board_body.name = "ShadowBoardInteractBody"
	_board_body.collision_layer = 1 << 1
	_board_body.collision_mask = 0
	_board_root.add_child(_board_body)
	_add_box_proxy(_board_body, "ShadowBoardInteractBox", Vector3(0.24, 1.15, 1.55), Vector3(0.08, 1.38, 0.0))

	# 4. Hoist Lever Control Pedestal + 3 Pointer-Dragged Spaker Levers + Physical Clamp Button
	_pedestal_root = cad_inst.find_child("HoistControlPedestal", true, false) as Node3D
	if _pedestal_root == null:
		_pedestal_root = Node3D.new()
		_pedestal_root.name = "HoistControlPedestal"
	_reparent_local(_pedestal_root, self, PEDESTAL_LOCAL_POS)
	_pedestal_root.rotation_degrees = PEDESTAL_LOCAL_ROT_DEG

	_add_grounded_label(_pedestal_root, "PedestalFrontPlaque", Vector3(0.180, 0.86, 0.0), Vector3(0.0, 90.0, 0.0), "ПУЛЬТ ТАЛЬ-КРАНА", Color("#e6dec3"), kremlin_font, 0.0013)
	# Stop column proxy below slanted deck (Y <= 1.05m) so ClampButtonInteract & lever bases stay 100% unoccluded!
	_add_box_proxy(_static_body, "HoistControlPedestalColumnProxy", Vector3(0.44, 0.96, 0.64), PEDESTAL_LOCAL_POS + Vector3(0.0, 0.48, 0.0), PEDESTAL_LOCAL_ROT_DEG)
	_add_box_proxy(_static_body, "HoistControlPedestalHeadProxy", Vector3(0.40, 0.14, 0.62), PEDESTAL_LOCAL_POS + (Basis(Vector3.UP, deg_to_rad(PEDESTAL_LOCAL_ROT_DEG.y)) * Vector3(0.02, 0.97, 0.0)), Vector3(0.0, PEDESTAL_LOCAL_ROT_DEG.y, -19.5))

	_pedestal_lamp_mesh = _pedestal_root.find_child("PedestalReadyLampDome", true, false) as MeshInstance3D

	var lever_defs: Array[Array] = [
		["boom", "LeverBoomPivot", "ПОВОРОТ"],
		["trolley", "LeverTrolleyPivot", "ТЕЛЕЖКА"],
		["winch", "LeverWinchPivot", "ЛЕБЁДКА"],
	]
	for ld: Array in lever_defs:
		var lid: String = str(ld[0])
		var node_n: String = str(ld[1])
		var lbl_txt: String = str(ld[2])
		var piv: Node3D = _pedestal_root.find_child(node_n, true, false) as Node3D
		if piv != null:
			_lever_pivots[lid] = piv
			var lbody: StaticBody3D = StaticBody3D.new()
			lbody.name = "LeverInteract_%s" % lid
			lbody.collision_layer = 1 << 1
			lbody.collision_mask = 0
			piv.add_child(lbody)
			_add_box_proxy(lbody, "LeverKnobProxy", Vector3(0.11, 0.24, 0.11), Vector3(0.0, 0.14, 0.0))
			_lever_bodies[lid] = lbody
			_add_grounded_label(_pedestal_root, "LeverLbl_%s" % lid, Vector3(0.17, 1.102, piv.position.z), Vector3(-70.5, 90.0, 0.0), lbl_txt, Color("#e6dec3"), kremlin_font, 0.00055)

	_clamp_btn_pivot = _pedestal_root.find_child("ClampButtonPivot", true, false) as Node3D
	if _clamp_btn_pivot != null:
		_clamp_btn_body = StaticBody3D.new()
		_clamp_btn_body.name = "ClampButtonInteract"
		_clamp_btn_body.collision_layer = 1 << 1
		_clamp_btn_body.collision_mask = 0
		_clamp_btn_pivot.add_child(_clamp_btn_body)
		_add_cyl_proxy(_clamp_btn_body, "ClampBtnProxy", 0.042, 0.048, Vector3(0.0, 0.018, 0.0))

	# Grounded armored floor power conduit connecting Control Pedestal to Jib Crane Pillar (West of loading zone)
	var cond_a: Vector3 = PEDESTAL_LOCAL_POS + Vector3(-0.20, 0.024, 0.25)
	var cond_b: Vector3 = JIB_LOCAL_POS + Vector3(0.25, 0.024, -0.25)
	var cond_mid: Vector3 = (cond_a + cond_b) * 0.5
	var cond_len: float = cond_a.distance_to(cond_b)
	var cond_mi: MeshInstance3D = MeshInstance3D.new()
	cond_mi.name = "ControlToJibFloorConduit"
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.022
	cm.bottom_radius = 0.022
	cm.height = cond_len
	cm.radial_segments = 12
	cond_mi.mesh = cm
	cond_mi.material_override = _mats_cache.get("cast_iron") as Material
	cond_mi.position = cond_mid
	cond_mi.look_at_from_position(cond_mid, cond_b, Vector3.UP)
	cond_mi.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	add_child(cond_mi)

	if is_instance_valid(cad_inst):
		cad_inst.queue_free()


func _build_jib_hoist() -> void:
	_jib_hoist = FreshFuelJibHoist3D.new()
	_jib_hoist.name = "FreshFuelJibHoist3D"
	_jib_hoist.position = JIB_LOCAL_POS
	_jib_hoist.rotation_degrees = JIB_LOCAL_ROT_DEG
	_jib_hoist.setup(self)
	add_child(_jib_hoist)


func _build_crowbar() -> void:
	var packed: PackedScene = load(PATH_CROWBAR_GLB) as PackedScene if ResourceLoader.exists(PATH_CROWBAR_GLB) else null
	if packed != null:
		_crowbar_node = packed.instantiate() as Node3D
	else:
		_crowbar_node = Node3D.new()
	_crowbar_node.name = "SovietCrowbarPrybar3D"
	_apply_pbr_overrides_recursive(_crowbar_node)

	# Mount horizontally on ToolShadowBoard J-hooks (hook tips at x=0.115, y=1.41, z=+/-0.28)
	_crowbar_orig_parent = _board_root if is_instance_valid(_board_root) else self
	_crowbar_rack_local_xf = Transform3D(Basis(Vector3.UP, 0.0) * Basis(Vector3.FORWARD, deg_to_rad(90.0)), Vector3(0.118, 1.415, 0.0))
	_crowbar_orig_parent.add_child(_crowbar_node)
	_crowbar_node.transform = _crowbar_rack_local_xf

	_crowbar_body = StaticBody3D.new()
	_crowbar_body.name = "CrowbarInteractBody"
	_crowbar_body.collision_layer = 1 << 1
	_crowbar_body.collision_mask = 0
	_crowbar_node.add_child(_crowbar_body)
	_crowbar_col = _add_box_proxy(_crowbar_body, "CrowbarInteractProxy", Vector3(0.14, 0.18, 0.92), Vector3(0.0, 0.04, 0.0))


func _build_station_lighting() -> void:
	_facility_lights.clear()
	_station_spot = SpotLight3D.new()
	_station_spot.name = "FreshFuelStationWorkSpot"
	_station_spot.position = Vector3(1.15, 5.45, -2.10)
	_station_spot.look_at_from_position(_station_spot.position, Vector3(0.90, 0.65, -2.55), Vector3.UP)
	_station_spot.light_color = Color("#d8f0dc")
	_station_spot.light_energy = 68.0
	_station_spot.spot_range = 14.5
	_station_spot.spot_angle = 56.0
	_station_spot.spot_attenuation = 1.25
	_station_spot.light_specular = 1.55
	_station_spot.light_volumetric_fog_energy = 0.65
	_station_spot.shadow_enabled = false
	_station_spot.distance_fade_enabled = false
	add_child(_station_spot)
	_facility_lights.append({"light": _station_spot, "base": 68.0})

	var jib_fill: SpotLight3D = SpotLight3D.new()
	jib_fill.name = "FreshFuelJibBoomFill"
	jib_fill.position = Vector3(2.85, 6.20, -1.60)
	jib_fill.look_at_from_position(jib_fill.position, Vector3(0.60, 1.40, -2.60), Vector3.UP)
	jib_fill.light_color = Color("#ffae4a")
	jib_fill.light_energy = 52.0
	jib_fill.spot_range = 14.0
	jib_fill.spot_angle = 58.0
	jib_fill.spot_attenuation = 1.30
	jib_fill.light_specular = 1.65
	jib_fill.shadow_enabled = false
	jib_fill.light_volumetric_fog_energy = 0.0
	jib_fill.distance_fade_enabled = false
	add_child(jib_fill)
	_facility_lights.append({"light": jib_fill, "base": 52.0})

	var ped_spot: SpotLight3D = SpotLight3D.new()
	ped_spot.name = "FreshFuelPedestalWorkSpot"
	ped_spot.position = PEDESTAL_LOCAL_POS + Vector3(0.15, 3.60, -0.45)
	ped_spot.look_at_from_position(ped_spot.position, PEDESTAL_LOCAL_POS + Vector3(0.0, 1.05, 0.0), Vector3.UP)
	ped_spot.light_color = Color("#ffbe6b")
	ped_spot.light_energy = 26.0
	ped_spot.spot_range = 7.5
	ped_spot.spot_angle = 44.0
	ped_spot.spot_attenuation = 1.40
	ped_spot.light_specular = 1.25
	ped_spot.shadow_enabled = false
	ped_spot.light_volumetric_fog_energy = 0.0
	ped_spot.distance_fade_enabled = false
	add_child(ped_spot)
	_facility_lights.append({"light": ped_spot, "base": 26.0})


func _setup_audio() -> void:
	var bus_name: StringName = &"ReactorHallReverb" if AudioServer.get_bus_index(&"ReactorHallReverb") != -1 else &"Master"
	_mag_audio = _make_spatial_player(self, "FreshMagAudio3D", MAGAZINE_LOCAL_POS + Vector3(0.0, 0.92, 0.0), -4.0, 2.0, 18.0, bus_name)
	_ped_audio = _make_spatial_player(self, "HoistPedestalAudio3D", PEDESTAL_LOCAL_POS + Vector3(0.0, 1.08, 0.0), -5.0, 1.8, 16.0, bus_name)
	_pry_audio = _make_spatial_player(self, "CrowbarPryAudio3D", CRADLE_LOCAL_POS + Vector3(0.0, 0.65, 0.0), -3.5, 2.2, 20.0, bus_name)

	_pry_creak_streams = _load_streams(PATHS_PRY_CREAK)
	_nail_snap_streams = _load_streams(PATHS_NAIL_SNAP)
	_lid_clatter_streams = _load_streams(PATHS_LID_CLATTER)
	_funnel_thud_streams = _load_streams(PATHS_FUNNEL_THUD)
	_lamp_relay_streams = _load_streams(PATHS_LAMP_RELAY)
	_detent_streams = _load_streams(PATHS_LEVER_DETENT)


func _make_spatial_player(p_parent: Node3D, p_name: String, pos: Vector3, vol_db: float, u_sz: float, m_dist: float, bus_name: StringName) -> AudioStreamPlayer3D:
	var p: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	p.name = p_name
	p.position = pos
	p.volume_db = vol_db
	p.unit_size = u_sz
	p.max_distance = m_dist
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	p.bus = bus_name
	p_parent.add_child(p)
	return p


func _load_streams(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		if ResourceLoader.exists(p):
			var st: AudioStream = load(p) as AudioStream
			if st != null:
				out.append(st)
	return out


func _play_one_shot(player: AudioStreamPlayer3D, streams: Array[AudioStream], vol_db: float = -4.0) -> void:
	if Engine.is_editor_hint() or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if streams.is_empty() or not is_instance_valid(player) or not player.is_inside_tree():
		return
	player.stream = streams[_rng.randi_range(0, streams.size() - 1)]
	player.volume_db = vol_db
	player.pitch_scale = _rng.randf_range(0.94, 1.06)
	player.play()


func _sync_magazine_visuals(immediate: bool) -> void:
	var lamp_green: Material = _mats_cache.get("lamp_green") as Material
	var lamp_amber: Material = _mats_cache.get("lamp_amber") as Material
	var active_idx: int = _get_active_slot_index()

	for i: int in range(CAPACITY):
		var stocked: bool = _rod_slots[i]
		if i < _lamp_meshes.size() and is_instance_valid(_lamp_meshes[i]):
			_lamp_meshes[i].material_override = lamp_green if stocked else lamp_amber

		var show_local_rod: bool = stocked and (not _external_active_rod_managed or i != active_idx)
		if show_local_rod:
			if i >= _seated_slot_rods.size() or not is_instance_valid(_seated_slot_rods[i]):
				var rod_vis: Node3D = _spawn_seated_rod_stub(i)
				if i < _seated_slot_rods.size():
					_seated_slot_rods[i] = rod_vis
		else:
			if i < _seated_slot_rods.size() and is_instance_valid(_seated_slot_rods[i]):
				var existing: Node3D = _seated_slot_rods[i]
				if existing.get_parent() != null:
					existing.get_parent().remove_child(existing)
				existing.queue_free()
				_seated_slot_rods[i] = null

	if immediate and is_instance_valid(_turret_node):
		_turret_node.rotation.y = float(_turret_step) * PI * 0.5


func _spawn_seated_rod_stub(slot_idx: int) -> Node3D:
	var mount_parent: Node3D = _turret_node if is_instance_valid(_turret_node) else _mag_root
	var rod_node: Node3D = null
	if ResourceLoader.exists(PATH_FUEL_GLB):
		var packed: PackedScene = load(PATH_FUEL_GLB) as PackedScene
		if packed != null:
			rod_node = packed.instantiate() as Node3D
	if rod_node == null:
		rod_node = Node3D.new()
	rod_node.name = "MagazineSeatedRod_%d" % slot_idx
	_apply_seated_rod_materials(rod_node)

	# Positioned inside the turret funnel collar so mushroom pintle sits flush at Y = 0.96m (0.075m above turret base Y = 0.885!)
	var off: Vector3 = TURRET_SLOT_OFFSETS[slot_idx]
	rod_node.position = Vector3(off.x, 0.075, off.z)
	mount_parent.add_child(rod_node)
	return rod_node


func _apply_seated_rod_materials(node: Node) -> void:
	var mat_st: Material = _mats_cache.get("stainless") as Material
	var mat_dk: Material = _mats_cache.get("dark_steel") as Material
	var mat_zr: Material = _mats_cache.get("zirconium") as Material
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				var mn: String = sm.resource_name.to_lower() if sm != null else ""
				if mn.contains("cherenkov") or mn.contains("fuel"):
					mi.set_surface_override_material(si, mat_zr)
				elif mn.contains("dark"):
					mi.set_surface_override_material(si, mat_dk)
				else:
					mi.set_surface_override_material(si, mat_st)
	for ch: Node in node.get_children():
		_apply_seated_rod_materials(ch)


func _clear_owner_recursive(node: Node) -> void:
	node.owner = null
	for ch: Node in node.get_children():
		_clear_owner_recursive(ch)


func _reparent_local(child_node: Node3D, new_parent: Node3D, local_pos: Vector3) -> void:
	if child_node == null or new_parent == null:
		return
	if child_node.get_parent() != null:
		child_node.get_parent().remove_child(child_node)
	_clear_owner_recursive(child_node)
	new_parent.add_child(child_node)
	child_node.position = local_pos
	child_node.rotation = Vector3.ZERO
	child_node.scale = Vector3.ONE


func _add_box_proxy(body: Node3D, p_name: String, sz: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> CollisionShape3D:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = pos
	cs.rotation_degrees = rot_deg
	body.add_child(cs)
	_proxy_count += 1
	return cs


func _add_cyl_proxy(body: Node3D, p_name: String, rad: float, h: float, pos: Vector3) -> CollisionShape3D:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var csh: CylinderShape3D = CylinderShape3D.new()
	csh.radius = rad
	csh.height = h
	cs.shape = csh
	cs.position = pos
	body.add_child(cs)
	_proxy_count += 1
	return cs


func _add_grounded_label(p_parent: Node3D, l_name: String, pos: Vector3, rot_deg: Vector3, txt: String, col: Color, font_res: Font, px_sz: float) -> void:
	var lbl: Label3D = Label3D.new()
	lbl.name = l_name
	lbl.text = txt
	if font_res != null:
		lbl.font = font_res
	lbl.font_size = 44
	lbl.pixel_size = px_sz
	lbl.shaded = true
	lbl.modulate = col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#0c0d0c")
	lbl.position = pos
	lbl.rotation_degrees = rot_deg
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p_parent.add_child(lbl)


func _build_green_loading_zone(kremlin_font: Font) -> void:
	var w: int = 512
	var h: int = 1024
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))

	var col_border: Color = Color("#2eb85c")
	var col_inner_line: Color = Color("#46e078")
	var col_fill: Color = Color("#1b6e37")
	var col_dark: Color = Color("#0c2b17")

	for py: int in range(h):
		for px: int in range(w):
			var edge_x: int = mini(px, w - 1 - px)
			var edge_y: int = mini(py, h - 1 - py)
			var edge_d: int = mini(edge_x, edge_y)
			# Deterministic weathered concrete paint chip/scuff mask
			var grit: float = fposmod(sin(float(px) * 12.9898 + float(py) * 78.233) * 43758.5453, 1.0)
			var wear: float = 0.84 + 0.16 * grit
			if grit < 0.045:
				wear *= 0.45

			var c: Color = Color(0.0, 0.0, 0.0, 0.0)
			if edge_d >= 6 and edge_d < 28:
				c = col_border
				c.a = 0.90 * wear
			elif edge_d >= 28 and edge_d < 34:
				c = col_dark
				c.a = 0.55 * wear
			elif edge_d >= 46 and edge_d < 54:
				var dash_coord: int = py if edge_x < edge_y else px
				if (dash_coord / 36) % 2 == 0:
					c = col_inner_line
					c.a = 0.72 * wear
			elif edge_d >= 54:
				# Subtle diagonal hatch near outer margin, soft translucent bay wash inside
				var stripe_val: int = (px + py) % 64
				var near_margin: bool = edge_d < 96
				if near_margin and stripe_val < 20:
					c = col_border
					c.a = 0.34 * wear
				else:
					c = col_fill
					c.a = 0.22 * wear

			# East (+X) forklift entry chevrons pointing West (-X) into the bay
			if px >= 370 and px <= 465:
				for cy: int in [260, 512, 764]:
					var dy: int = absi(py - cy)
					if dy <= 52:
						var tip_x: int = 382 + dy
						if px >= tip_x and px <= tip_x + 22:
							c = col_inner_line
							c.a = 0.86 * wear

			if c.a > 0.005:
				img.set_pixel(px, py, c)

	img.generate_mipmaps()
	_green_zone_tex = ImageTexture.create_from_image(img)

	_green_zone_decal = Decal.new()
	_green_zone_decal.name = "GreenLoadingZoneDecal"
	_green_zone_decal.position = CRADLE_LOCAL_POS + Vector3(0.0, 0.02, 0.0)
	_green_zone_decal.size = Vector3(2.05, 0.45, 4.65)
	_green_zone_decal.texture_albedo = _green_zone_tex
	_green_zone_decal.albedo_mix = 0.90
	_green_zone_decal.upper_fade = 0.08
	_green_zone_decal.lower_fade = 0.08
	_green_zone_decal.normal_fade = 0.50
	_green_zone_decal.cull_mask = 1
	_green_zone_decal.distance_fade_enabled = true
	_green_zone_decal.distance_fade_begin = 38.0
	_green_zone_decal.distance_fade_length = 12.0
	add_child(_green_zone_decal)

	_add_grounded_label(
		self,
		"GreenLoadingZoneLabel",
		CRADLE_LOCAL_POS + Vector3(-0.36, 0.006, 0.0),
		Vector3(-90.0, 90.0, 0.0),
		"ЗОНА ВЫГРУЗКИ ТВС",
		Color(0.49, 1.0, 0.62, 0.88),
		kremlin_font,
		0.0018
	)


func _find_inventory_controller() -> PlayerInventoryController3D:
	if is_instance_valid(_cached_inv):
		return _cached_inv
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	var root_search: Node = tree.current_scene if tree.current_scene != null else tree.root
	if root_search != null:
		_cached_inv = root_search.find_child("PlayerInventoryController3D", true, false) as PlayerInventoryController3D
	return _cached_inv


func _reset_inv_crowbar_pry_pose() -> void:
	var inv: PlayerInventoryController3D = _find_inventory_controller()
	if inv == null:
		return
	var piv: Node3D = inv.get_viewmodel_pivot()
	if is_instance_valid(piv) and piv.get_child_count() > 0:
		var ch: Node3D = piv.get_child(0) as Node3D
		if is_instance_valid(ch):
			ch.position = Vector3.ZERO
			ch.rotation_degrees = Vector3.ZERO


# ==============================================================================
# CROWBAR & HOIST CONTROL INTERACTIONS (100% Physical 3D Raycast & Pointer Drag)
# ==============================================================================
func is_crowbar_equipped() -> bool:
	var inv: PlayerInventoryController3D = _find_inventory_controller()
	if inv != null:
		var held: InventoryItemData = inv.get_active_held_item()
		return held != null and held.id == CROWBAR_ITEM_ID
	return _crowbar_equipped


func qa_equip_crowbar() -> void:
	_equip_crowbar()


func qa_rack_crowbar() -> void:
	_rack_crowbar(false)


func qa_pry_crate_with_crowbar(crate: FuelPalletBox3D) -> RigidBody3D:
	if not is_instance_valid(crate) or crate.box_state != FuelPalletBox3D.BoxState.SEALED_FULL:
		return null
	if not is_crowbar_equipped():
		_equip_crowbar()
	# Toss pried wooden lid cleanly South (+Z) onto LidStowageZone ("ЗОНА КРЫШЕК"), keeping the East (+X) forklift lane clear!
	var lid_rb: RigidBody3D = crate.pry_lid_with_crowbar(Vector3(0.0, 0.90, 1.0))
	if is_instance_valid(lid_rb):
		lid_rb.apply_central_impulse(Vector3(0.0, 20.0, 95.0))
	_play_one_shot(_pry_audio, _nail_snap_streams, -2.5)
	_play_one_shot(_pry_audio, _lid_clatter_streams, -3.5)
	crate_pried_open.emit(crate)
	return lid_rb


func _equip_crowbar() -> void:
	var inv: PlayerInventoryController3D = _find_inventory_controller()
	if inv != null:
		if not inv.has_item(CROWBAR_ITEM_ID):
			var c_item: InventoryItemData = InventoryItemRegistry.get_item(CROWBAR_ITEM_ID)
			if c_item == null or inv.try_pickup_item(c_item, 1) > 0:
				return
		if inv.belt_container != null:
			var b_idx: int = inv.belt_container.find_first_slot_with_item(CROWBAR_ITEM_ID)
			if b_idx >= 0:
				inv.select_belt_slot(b_idx)
		_crowbar_in_rack = false
		if is_instance_valid(_crowbar_node):
			_crowbar_node.visible = false
		if is_instance_valid(_crowbar_col):
			_crowbar_col.disabled = true
		_play_one_shot(_ped_audio, _detent_streams, -6.0)
		crowbar_equipped_changed.emit(true)
		return

	if _crowbar_equipped:
		return
	_crowbar_equipped = true
	_crowbar_in_rack = false
	if is_instance_valid(_crowbar_col):
		_crowbar_col.disabled = true
	var cam: Camera3D = _get_active_camera()
	if cam != null:
		_attach_crowbar_viewmodel(cam)
	_play_one_shot(_ped_audio, _detent_streams, -6.0)
	crowbar_equipped_changed.emit(true)


func _rack_crowbar(animate: bool = true) -> void:
	var inv: PlayerInventoryController3D = _find_inventory_controller()
	if inv != null:
		inv.remove_one_item_by_id(CROWBAR_ITEM_ID)
		_crowbar_equipped = false
		_crowbar_in_rack = true
		if is_instance_valid(_crowbar_node) and is_instance_valid(_crowbar_orig_parent):
			if _crowbar_node.get_parent() != _crowbar_orig_parent:
				if _crowbar_node.get_parent() != null:
					_crowbar_node.get_parent().remove_child(_crowbar_node)
				_crowbar_orig_parent.add_child(_crowbar_node)
			_crowbar_node.scale = Vector3.ONE
			_crowbar_node.transform = _crowbar_rack_local_xf
			_crowbar_node.visible = true
		if is_instance_valid(_crowbar_col):
			_crowbar_col.disabled = false
		_play_one_shot(_ped_audio, _detent_streams, -5.0)
		crowbar_equipped_changed.emit(false)
		return

	_detach_crowbar_viewmodel()
	_crowbar_equipped = false
	_crowbar_in_rack = true
	if is_instance_valid(_crowbar_node) and is_instance_valid(_crowbar_orig_parent):
		if _crowbar_node.get_parent() != _crowbar_orig_parent:
			if _crowbar_node.get_parent() != null:
				_crowbar_node.get_parent().remove_child(_crowbar_node)
			_crowbar_orig_parent.add_child(_crowbar_node)
		_crowbar_node.scale = Vector3.ONE
		if animate and is_inside_tree():
			if _crowbar_tween != null and _crowbar_tween.is_valid():
				_crowbar_tween.kill()
			_crowbar_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_crowbar_tween.tween_property(_crowbar_node, "transform", _crowbar_rack_local_xf, 0.22)
		else:
			_crowbar_node.transform = _crowbar_rack_local_xf
	if is_instance_valid(_crowbar_col):
		_crowbar_col.disabled = false
	_play_one_shot(_ped_audio, _detent_streams, -5.0)
	crowbar_equipped_changed.emit(false)


func _drop_crowbar_to_floor() -> void:
	_detach_crowbar_viewmodel()
	_crowbar_equipped = false
	_crowbar_in_rack = false
	if is_instance_valid(_crowbar_node):
		if _crowbar_node.get_parent() != self:
			if _crowbar_node.get_parent() != null:
				_crowbar_node.get_parent().remove_child(_crowbar_node)
			add_child(_crowbar_node)
		_crowbar_node.scale = Vector3.ONE
		var drop_p: Vector3 = BOARD_LOCAL_POS + Vector3(0.65, 0.035, 0.0)
		var cam: Camera3D = _get_active_camera()
		if cam != null and cam.is_inside_tree():
			var fwd: Vector3 = -cam.global_transform.basis.z
			fwd.y = 0.0
			if fwd.length_squared() > 0.01:
				var world_drop: Vector3 = cam.global_position + fwd.normalized() * 0.95
				world_drop.y = 0.035
				drop_p = to_local(world_drop)
		_crowbar_node.transform = Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.FORWARD, PI * 0.5), drop_p)
	if is_instance_valid(_crowbar_col):
		_crowbar_col.disabled = false
	crowbar_equipped_changed.emit(false)


func _attach_crowbar_viewmodel(cam: Camera3D) -> void:
	_detach_crowbar_viewmodel()
	if not is_instance_valid(cam) or not is_instance_valid(_crowbar_node):
		return
	_viewmodel_cam = cam
	_viewmodel_pivot = Node3D.new()
	_viewmodel_pivot.name = "CrowbarViewmodelPivot"
	cam.add_child(_viewmodel_pivot)
	if _crowbar_node.get_parent() != null:
		_crowbar_node.get_parent().remove_child(_crowbar_node)
	_viewmodel_pivot.add_child(_crowbar_node)
	_crowbar_node.position = VIEWMODEL_CROWBAR_POS
	_crowbar_node.rotation_degrees = VIEWMODEL_CROWBAR_ROT_DEG
	_crowbar_node.scale = VIEWMODEL_CROWBAR_SCALE


func _detach_crowbar_viewmodel() -> void:
	if is_instance_valid(_crowbar_node) and is_instance_valid(_viewmodel_pivot) and _crowbar_node.get_parent() == _viewmodel_pivot:
		_viewmodel_pivot.remove_child(_crowbar_node)
		add_child(_crowbar_node)
	if is_instance_valid(_viewmodel_pivot):
		if _viewmodel_pivot.get_parent() != null:
			_viewmodel_pivot.get_parent().remove_child(_viewmodel_pivot)
		_viewmodel_pivot.queue_free()
	_viewmodel_pivot = null
	_viewmodel_cam = null


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_elapsed += delta

	var inv: PlayerInventoryController3D = _find_inventory_controller()
	if inv != null:
		if _prying_active and is_instance_valid(_pry_target_crate) and is_crowbar_equipped():
			_pry_progress = minf(_pry_progress + delta / PRY_DURATION_SEC, 1.0)
			var lever_pitch: float = sin(_pry_progress * PI * 1.5) * 0.28 - _pry_progress * 0.35
			var vm_piv: Node3D = inv.get_viewmodel_pivot()
			if is_instance_valid(vm_piv) and vm_piv.get_child_count() > 0:
				var vm_child: Node3D = vm_piv.get_child(0) as Node3D
				if is_instance_valid(vm_child):
					vm_child.position = Vector3(-0.08 * _pry_progress, -0.04 * sin(_pry_progress * PI), -0.14 * _pry_progress)
					vm_child.rotation_degrees = Vector3(rad_to_deg(lever_pitch), 0.0, 0.0)
			if not _pry_creak_played and _pry_progress >= 0.15:
				_pry_creak_played = true
				_play_one_shot(_pry_audio, _pry_creak_streams, -3.0)
			if _pry_progress >= 1.0:
				var crate_done: FuelPalletBox3D = _pry_target_crate
				_prying_active = false
				_pry_target_crate = null
				_pry_progress = 0.0
				_pry_creak_played = false
				_reset_inv_crowbar_pry_pose()
				qa_pry_crate_with_crowbar(crate_done)
		else:
			if _prying_active:
				_prying_active = false
				_pry_target_crate = null
				_pry_progress = 0.0
				_pry_creak_played = false
			_reset_inv_crowbar_pry_pose()
		return

	if _crowbar_equipped and is_instance_valid(_crowbar_node):
		var cam: Camera3D = _get_active_camera()
		if cam != null and cam != _viewmodel_cam:
			_attach_crowbar_viewmodel(cam)
		if is_instance_valid(_viewmodel_pivot):
			if _prying_active and is_instance_valid(_pry_target_crate):
				_pry_progress = minf(_pry_progress + delta / PRY_DURATION_SEC, 1.0)
				var lever_pitch2: float = sin(_pry_progress * PI * 1.5) * 0.28 - _pry_progress * 0.35
				_crowbar_node.position = VIEWMODEL_CROWBAR_POS + Vector3(-0.08 * _pry_progress, -0.04 * sin(_pry_progress * PI), -0.14 * _pry_progress)
				_crowbar_node.rotation_degrees = VIEWMODEL_CROWBAR_ROT_DEG + Vector3(rad_to_deg(lever_pitch2), 0.0, 0.0)
				if not _pry_creak_played and _pry_progress >= 0.15:
					_pry_creak_played = true
					_play_one_shot(_pry_audio, _pry_creak_streams, -3.0)
				if _pry_progress >= 1.0:
					var crate_done2: FuelPalletBox3D = _pry_target_crate
					_prying_active = false
					_pry_target_crate = null
					_pry_progress = 0.0
					_pry_creak_played = false
					qa_pry_crate_with_crowbar(crate_done2)
			else:
				_crowbar_node.position = VIEWMODEL_CROWBAR_POS + Vector3(0.0, sin(_elapsed * 2.4) * 0.004, 0.0)
				_crowbar_node.rotation_degrees = VIEWMODEL_CROWBAR_ROT_DEG


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return

	if event.is_action_pressed("drop_item") and _crowbar_equipped and _find_inventory_controller() == null:
		_drop_crowbar_to_floor()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("interact"):
		var ray_pos: Vector2 = _get_pointer_screen_pos()
		var hit_col: Object = _raycast_station(ray_pos)
		if _try_handle_press(hit_col, false):
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("primary_action"):
		var ray_pos: Vector2 = _get_pointer_screen_pos()
		var hit_col: Object = _raycast_station(ray_pos)
		if _try_handle_press(hit_col, true):
			get_viewport().set_input_as_handled()
			return
	elif event.is_action_released("primary_action"):
		var was_active: bool = is_dragging()
		cancel_drag()
		_reset_inv_crowbar_pry_pose()
		if was_active:
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if not _active_drag_lever.is_empty():
			_update_hoist_lever_drag(mm.relative.y)
			get_viewport().set_input_as_handled()


func _update_hoist_lever_drag(rel_y: float) -> void:
	_lever_drag_accum = clampf(_lever_drag_accum - rel_y * 0.012, -1.0, 1.0)
	_set_lever_value(_active_drag_lever, _lever_drag_accum)


func apply_gamepad_drag_delta(delta_px: Vector2) -> void:
	if not _active_drag_lever.is_empty():
		_update_hoist_lever_drag(delta_px.y)


func _try_handle_press(col: Object, is_lmb_drag: bool) -> bool:
	if col == null:
		return false

	# 1. Equip / Rack 3D Crowbar
	if col == _crowbar_body and _crowbar_in_rack:
		_equip_crowbar()
		return true
	if col == _board_body:
		if is_crowbar_equipped() and not _crowbar_in_rack:
			_rack_crowbar(true)
			return true
		if _crowbar_in_rack:
			_equip_crowbar()
			return true

	# 2. Pry SEALED_FULL FuelPalletBox3D with equipped Crowbar!
	if is_crowbar_equipped() and col is FuelPalletBox3D:
		var crate: FuelPalletBox3D = col as FuelPalletBox3D
		if crate.box_state == FuelPalletBox3D.BoxState.SEALED_FULL:
			if is_lmb_drag:
				_prying_active = true
				_pry_target_crate = crate
				_pry_progress = 0.0
				_pry_creak_played = false
			else:
				qa_pry_crate_with_crowbar(crate)
			return true

	# 3. Pointer-Dragged Hoist Spaker Levers (Boom Swivel, Trolley In/Out, Winch Up/Down)
	if is_lmb_drag:
		for lid: String in _lever_bodies.keys():
			if col == _lever_bodies[lid]:
				_active_drag_lever = lid
				_lever_drag_accum = float(_lever_values.get(lid, 0.0))
				_play_one_shot(_ped_audio, _detent_streams, -7.0)
				return true

	# 4. Physical Grapple Clamp Toggle Button
	if col == _clamp_btn_body and is_instance_valid(_jib_hoist):
		_animate_clamp_button()
		_jib_hoist.toggle_grapple_clamp()
		return true

	return false


func _set_lever_value(lid: String, val: float) -> void:
	var clamped: float = clampf(val, -1.0, 1.0)
	_lever_values[lid] = clamped
	var piv: Node3D = _lever_pivots.get(lid) as Node3D
	if is_instance_valid(piv):
		piv.rotation.z = -clamped * deg_to_rad(30.0)
	if is_instance_valid(_jib_hoist):
		match lid:
			"boom":
				_jib_hoist.set_boom_command(clamped)
			"trolley":
				_jib_hoist.set_trolley_command(clamped)
			"winch":
				_jib_hoist.set_winch_command(clamped)


func _release_hoist_lever(lid: String) -> void:
	_lever_values[lid] = 0.0
	if is_instance_valid(_jib_hoist):
		match lid:
			"boom":
				_jib_hoist.set_boom_command(0.0)
			"trolley":
				_jib_hoist.set_trolley_command(0.0)
			"winch":
				_jib_hoist.set_winch_command(0.0)
	var piv: Node3D = _lever_pivots.get(lid) as Node3D
	if is_instance_valid(piv) and is_inside_tree():
		var old_tw: Tween = _lever_tweens.get(lid) as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
		var tw: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(piv, "rotation:z", 0.0, 0.18)
		_lever_tweens[lid] = tw
	_play_one_shot(_ped_audio, _detent_streams, -6.5)


func _animate_clamp_button() -> void:
	if not is_instance_valid(_clamp_btn_pivot) or not is_inside_tree():
		return
	if _clamp_btn_tween != null and _clamp_btn_tween.is_valid():
		_clamp_btn_tween.kill()
	var base_y: float = 1.115
	_clamp_btn_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_clamp_btn_tween.tween_property(_clamp_btn_pivot, "position:y", base_y - 0.016, 0.07)
	_clamp_btn_tween.tween_property(_clamp_btn_pivot, "position:y", base_y, 0.12)


func _get_active_camera() -> Camera3D:
	var vp: Viewport = get_viewport()
	return vp.get_camera_3d() if vp != null else null


func _get_pointer_screen_pos() -> Vector2:
	var vp: Viewport = get_viewport()
	if vp == null:
		return Vector2.ZERO
	return InputRouter.get_aim_screen_pos(vp)


func _raycast_station(screen_pos: Vector2) -> Object:
	var cam: Camera3D = _get_active_camera()
	var world: World3D = get_world_3d()
	if cam == null or world == null:
		return null
	var origin: Vector3 = cam.project_ray_origin(screen_pos)
	var dir: Vector3 = cam.project_ray_normal(screen_pos)
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, origin + dir * INTERACT_RANGE_M, (1 << 0) | (1 << 1))
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.get("collider", null)


func get_collision_proxy_count() -> int:
	var c: int = _proxy_count
	if is_instance_valid(_jib_hoist):
		c += _jib_hoist.get_collision_proxy_count()
	return c


func qa_get_interact_targets() -> Dictionary:
	return {
		"boom": _lever_bodies.get("boom", null),
		"trolley": _lever_bodies.get("trolley", null),
		"winch": _lever_bodies.get("winch", null),
		"clamp": _clamp_btn_body,
		"crowbar": _crowbar_body,
		"board": _board_body,
	}


func qa_drive_lever_drag(lid: String, val: float) -> void:
	if not _lever_bodies.has(lid):
		return
	if is_zero_approx(val):
		_release_hoist_lever(lid)
		_active_drag_lever = ""
	else:
		_active_drag_lever = lid
		_lever_drag_accum = clampf(val, -1.0, 1.0)
		_set_lever_value(lid, _lever_drag_accum)
