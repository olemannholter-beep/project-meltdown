@tool
class_name TurbineHallShell
extends Node3D

## Modular 56m (L) x 24m (W) x 14m (H) Subterranean Sector 84 RBMK-1000 Turbine Hall Shell.
## Uses Poly Haven 2K CC0 PBR materials, SurfaceTool + MultiMeshInstance3D batching,
## Blender 5.3 CAD hero GLBs (bulkhead_druckschott_84.glb & overhead_bridge_crane.glb),
## and 100% analytical Jolt BoxShape3D collision proxies (zero trimesh!).

const HALL_HALF_W: float = 12.0
const HALL_Z_SOUTH: float = 26.0
const HALL_Z_NORTH: float = -30.0
const HALL_LENGTH: float = 56.0
const HALL_HEIGHT: float = 14.0
const BAY_COUNT: int = 8
const BAY_STEP: float = 7.0
const CRANE_RAIL_Y: float = 8.60
const CATWALK_Y: float = 4.25

@export var use_external_approach_hallway: bool = false
@export var open_north_reactor_portal: bool = false

const PATH_BULKHEAD_GLB: String = "res://assets/models/turbine_hall/bulkhead_druckschott_84.glb"
const PATH_CRANE_GLB: String = "res://assets/models/turbine_hall/overhead_bridge_crane.glb"
const PATH_PILASTER_GLB: String = "res://assets/models/turbine_hall/th_monumental_arch_pilaster.glb"
const PATH_BUSDUCT_GLB: String = "res://assets/models/turbine_hall/th_overhead_busduct_unit.glb"
const PATH_LOUVER_BAY_GLB: String = "res://assets/models/turbine_hall/th_wall_acoustic_louver_bay.glb"
const PATH_WET_FLOOR_MAT: String = "res://modules/turbine_hall/wet_turbine_floor.tres"
const PATH_CONCRETE_WALL_MAT: String = "res://modules/turbine_hall/industrial_concrete_wall.tres"
const PATH_CONCRETE_PLINTH_MAT: String = "res://modules/turbine_hall/industrial_concrete_plinth.tres"
const PATH_OLIVE_STEEL_MAT: String = "res://assets/materials/polyhaven/metal_plate/metal_plate.tres"
const PATH_DARK_STEEL_MAT: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02.tres"
const PATH_FOIL_PIPE_MAT: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02.tres"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_DIRTY_WIRE_GLASS_SHADER: String = "res://modules/turbine_hall/shaders/dirty_wire_glass.gdshader"
const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_METAL_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_METAL_PLATE_DIFF: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_diff_2k.png"
const PATH_METAL_PLATE_NOR_GL: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_nor_gl_2k.png"
const PATH_METAL_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_arm_2k.png"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR_GL: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_FOIL_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_FOIL_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_FOIL_ROUGH: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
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
const BULKHEAD_DOOR_MAX_DEG: float = 82.0
const BULKHEAD_DOOR_DEFAULT_DEG: float = 75.0
const BULKHEAD_DOOR_DRAG_PIXELS: float = 280.0
const BULKHEAD_INTERACT_RANGE_M: float = 4.6

const MAT_DIR: String = "res://modules/turbine_hall/materials/"

var _mat_wet_floor: Material
var _mat_concrete_wall: Material
var _mat_concrete_plinth: Material
var _mat_concrete_pilaster_plinth: ShaderMaterial
var _mat_olive_steel: Material
var _mat_catwalk_rail_olive: StandardMaterial3D
var _mat_catwalk_rail_dark: StandardMaterial3D
var _mat_catwalk_rail_yellow: StandardMaterial3D
var _mat_tread_plate: Material
var _mat_dark_steel: Material
var _mat_cast_iron: Material
var _mat_doorframe_iron: Material
var _mat_blast_door_armor: Material
var _mat_door_chevron: Material
var _mat_portal_dado: Material
var _mat_portal_stripe: Material
var _mat_galvanized_duct: Material
var _mat_stainless: Material
var _mat_bakelite: Material
var _mat_foil_pipe: Material
var _mat_hazard_yellow: Material
var _mat_alarm_red: Material
var _mat_brass: Material
var _mat_rubber: Material
var _mat_plaque: Material
var _mat_frosted_glass: Material
var _mat_cab_glass: StandardMaterial3D
var _mat_beacon_red: StandardMaterial3D
var _mat_jewel_green: StandardMaterial3D
var _mat_jewel_amber: StandardMaterial3D
var _mat_lamp_emissive: StandardMaterial3D
var _mat_sump_dark: StandardMaterial3D
var _mat_rsp_aluminum_ext: StandardMaterial3D
var _mat_rsp_aluminum_int: StandardMaterial3D
var _mat_rsp_globe: StandardMaterial3D

var _collision_body: StaticBody3D
var _proxy_count: int = 0
var _beacon_positions: Array[Vector3] = []
var _stanchion_beacon_rotors: Array[Node3D] = []
var _catwalk_fluorescents: Array[Dictionary] = []
var _catwalk_overhead_sconces: Array[Dictionary] = []
var _clerestory_centers: Array[Vector3] = []
var _highbay_lamp_positions: Array[Vector3] = []
var _flickering_lamp_bulb: MeshInstance3D = null
var _facility_lights: Array[Dictionary] = []
var _cyrillic_font: SystemFont
var _procedural_textures: Array[ImageTexture] = []
var _owned_proc_mats: Array[StandardMaterial3D] = []

var _bulkhead_asm_node: Node3D = null
var _bulkhead_door_pivot: Node3D = null
var _bulkhead_wheel_pivot: Node3D = null
var _bulkhead_door_collider: AnimatableBody3D = null
var _bulkhead_wheel_interact_body: StaticBody3D = null
var _bulkhead_open_frac: float = 0.0
var _bulkhead_swing_sign: float = 1.0
var _bulkhead_wants_solid: bool = false
var _bulkhead_dragging: bool = false
var _bulkhead_drag_screen_dir: Vector2 = Vector2(-1.0, 0.0)
var _bulkhead_door_tween: Tween = null
var _bulkhead_wheel_tween: Tween = null
var _door_sfx_player: AudioStreamPlayer3D = null
var _door_sfx_poly: AudioStreamPolyphonic = null
var _door_hinge_player: AudioStreamPlayer3D = null
var _door_wheel_streams: Array[AudioStream] = []
var _door_unlatch_streams: Array[AudioStream] = []
var _door_seal_hiss_streams: Array[AudioStream] = []
var _door_hinge_loop_stream: AudioStream = null
var _door_slam_streams: Array[AudioStream] = []
var _door_stop_streams: Array[AudioStream] = []
var _door_blocked_streams: Array[AudioStream] = []
var _door_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _prev_bulkhead_deg: float = 0.0
var _drag_seal_hiss_armed: bool = true
var _bulkhead_auto_armed: bool = false
var _bulkhead_entry_side: int = 0
var _bulkhead_passed_through: bool = false
var _bulkhead_auto_timer: float = 0.0
var _bulkhead_auto_closing: bool = false


func _exit_tree() -> void:
	if _bulkhead_door_tween != null and _bulkhead_door_tween.is_valid():
		_bulkhead_door_tween.kill()
	_bulkhead_door_tween = null
	if _bulkhead_wheel_tween != null and _bulkhead_wheel_tween.is_valid():
		_bulkhead_wheel_tween.kill()
	_bulkhead_wheel_tween = null
	if is_instance_valid(_door_sfx_player):
		_door_sfx_player.stop()
		_door_sfx_player.stream = null
	_door_sfx_player = null
	_door_sfx_poly = null
	if is_instance_valid(_door_hinge_player):
		_door_hinge_player.stop()
		_door_hinge_player.stream = null
	_door_hinge_player = null
	_door_wheel_streams.clear()
	_door_unlatch_streams.clear()
	_door_seal_hiss_streams.clear()
	_door_hinge_loop_stream = null
	_door_slam_streams.clear()
	_door_stop_streams.clear()
	_door_blocked_streams.clear()
	_bulkhead_asm_node = null
	_bulkhead_door_pivot = null
	_bulkhead_wheel_pivot = null
	_bulkhead_door_collider = null
	_bulkhead_wheel_interact_body = null
	_bulkhead_auto_armed = false
	_bulkhead_entry_side = 0
	_bulkhead_passed_through = false
	_bulkhead_auto_timer = 0.0
	_bulkhead_auto_closing = false
	for pm: StandardMaterial3D in _owned_proc_mats:
		if pm != null:
			pm.albedo_texture = null
			pm.normal_texture = null
	_owned_proc_mats.clear()
	_procedural_textures.clear()
	_mat_doorframe_iron = null
	_mat_blast_door_armor = null
	_mat_door_chevron = null
	_mat_portal_dado = null
	_mat_portal_stripe = null
	_mat_galvanized_duct = null
	_mat_stainless = null
	_mat_bakelite = null
	_mat_brass = null
	_mat_rubber = null
	_mat_plaque = null
	_mat_jewel_green = null
	_mat_jewel_amber = null
	_mat_catwalk_rail_olive = null
	_mat_catwalk_rail_dark = null
	_mat_catwalk_rail_yellow = null
	_mat_concrete_pilaster_plinth = null
	_catwalk_overhead_sconces.clear()
	_facility_lights.clear()
	Sector84MeshBatcher.cleanup_batches(get_node_or_null("HeroPressureBulkhead84"))
	Sector84MeshBatcher.cleanup_batches(self)


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()
	_proxy_count = 0
	_beacon_positions.clear()
	_stanchion_beacon_rotors.clear()
	_catwalk_fluorescents.clear()
	_catwalk_overhead_sconces.clear()
	_clerestory_centers.clear()
	_highbay_lamp_positions.clear()
	_flickering_lamp_bulb = null
	_facility_lights.clear()
	_bulkhead_asm_node = null
	_bulkhead_door_pivot = null
	_bulkhead_wheel_pivot = null
	_bulkhead_door_collider = null
	_bulkhead_wheel_interact_body = null
	_bulkhead_auto_armed = false
	_bulkhead_entry_side = 0
	_bulkhead_passed_through = false
	_bulkhead_auto_timer = 0.0
	_bulkhead_auto_closing = false
	_owned_proc_mats.clear()
	_procedural_textures.clear()
	_mat_doorframe_iron = null
	_mat_blast_door_armor = null
	_mat_door_chevron = null
	_mat_portal_dado = null
	_mat_portal_stripe = null
	_mat_galvanized_duct = null
	_mat_stainless = null
	_mat_bakelite = null
	_mat_brass = null
	_mat_rubber = null
	_mat_plaque = null
	_mat_jewel_green = null
	_mat_jewel_amber = null
	_mat_catwalk_rail_olive = null
	_mat_catwalk_rail_dark = null
	_mat_catwalk_rail_yellow = null
	_mat_concrete_pilaster_plinth = null
	_catwalk_overhead_sconces.clear()
	_facility_lights.clear()
	Sector84MeshBatcher.cleanup_batches(get_node_or_null("HeroPressureBulkhead84"))
	Sector84MeshBatcher.cleanup_batches(self)
	_bulkhead_dragging = false
	_drag_seal_hiss_armed = true
	_bulkhead_open_frac = 0.0
	_prev_bulkhead_deg = 0.0
	_bulkhead_auto_armed = false
	_bulkhead_entry_side = 0
	_bulkhead_passed_through = false
	_bulkhead_auto_timer = 0.0
	_bulkhead_auto_closing = false
	_door_rng.randomize()

	if not is_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		add_to_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES)

	_init_materials()
	_setup_collision_root()
	_build_floor_and_drainage_grates()
	_build_walls_columns_and_clerestory()
	_build_crane_runway_and_roof_trusses()
	_build_overhead_steam_pipe_gallery()
	_build_turbine_foundation_island()
	_build_wraparound_catwalks()
	_build_entry_vestibule()
	_instance_hero_bulkhead_and_rivets()
	_instance_hero_bridge_crane()
	_build_highbay_lamp_fixtures()
	_build_catwalk_fluorescent_fixtures()
	_build_catwalk_overhead_sconces()

	var batch_excl: Array[Node] = []
	var bh_asm: Node = get_node_or_null("HeroPressureBulkhead84")
	if is_instance_valid(bh_asm):
		batch_excl.append(bh_asm)
	if is_instance_valid(_bulkhead_door_pivot):
		batch_excl.append(_bulkhead_door_pivot)
	if is_instance_valid(_bulkhead_wheel_pivot):
		batch_excl.append(_bulkhead_wheel_pivot)
	if is_instance_valid(_flickering_lamp_bulb):
		batch_excl.append(_flickering_lamp_bulb)
	for br: Node3D in _stanchion_beacon_rotors:
		if is_instance_valid(br):
			batch_excl.append(br)
	Sector84MeshBatcher.batch_static_primitives(self, batch_excl, 32.0)
	Sector84MeshBatcher.batch_static_array_meshes(self, batch_excl, 32.0)
	if is_instance_valid(bh_asm) and bh_asm is Node3D:
		var bh_excl: Array[Node] = []
		if is_instance_valid(_bulkhead_door_pivot):
			bh_excl.append(_bulkhead_door_pivot)
		if is_instance_valid(_bulkhead_wheel_pivot):
			bh_excl.append(_bulkhead_wheel_pivot)
		Sector84MeshBatcher.batch_static_primitives(bh_asm as Node3D, bh_excl, 0.0)
		Sector84MeshBatcher.batch_static_array_meshes(bh_asm as Node3D, bh_excl, 0.0)
	Sector84MeshBatcher.apply_micro_hardware_cull_range(self, 28.0)


func get_bulkhead_assembly_node() -> Node3D:
	if is_instance_valid(_bulkhead_asm_node):
		return _bulkhead_asm_node
	return get_node_or_null("HeroPressureBulkhead84") as Node3D


func is_dragging() -> bool:
	return _bulkhead_dragging


func cancel_drag() -> void:
	if _bulkhead_dragging:
		_end_bulkhead_door_drag()


func is_bulkhead_door_open() -> bool:
	return _bulkhead_open_frac > 0.25


func get_bulkhead_open_frac() -> float:
	if is_instance_valid(_bulkhead_door_pivot):
		return clampf(absf(_bulkhead_door_pivot.rotation_degrees.y) / BULKHEAD_DOOR_MAX_DEG, 0.0, 1.0)
	return _bulkhead_open_frac


func set_bulkhead_door_open_immediate(open_frac: float) -> void:
	if _bulkhead_door_tween != null and _bulkhead_door_tween.is_valid():
		_bulkhead_door_tween.kill()
	if _bulkhead_wheel_tween != null and _bulkhead_wheel_tween.is_valid():
		_bulkhead_wheel_tween.kill()
	_bulkhead_dragging = false
	_bulkhead_auto_armed = false
	_bulkhead_passed_through = false
	_bulkhead_auto_timer = 0.0
	_bulkhead_auto_closing = false
	_bulkhead_open_frac = clampf(open_frac, 0.0, 1.0)
	_bulkhead_swing_sign = 1.0
	_bulkhead_wants_solid = false
	_set_bulkhead_leaf_solid(true)
	_drag_seal_hiss_armed = _bulkhead_open_frac <= 0.02
	if _bulkhead_door_pivot != null:
		_bulkhead_door_pivot.rotation_degrees.y = lerpf(0.0, BULKHEAD_DOOR_MAX_DEG, _bulkhead_open_frac) * _bulkhead_swing_sign
		_prev_bulkhead_deg = _bulkhead_door_pivot.rotation_degrees.y
	if _bulkhead_wheel_pivot != null:
		var latch_t: float = clampf(_bulkhead_open_frac / 0.14, 0.0, 1.0)
		_bulkhead_wheel_pivot.rotation_degrees.z = lerpf(0.0, 210.0, latch_t)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _bulkhead_door_pivot == null or delta <= 0.0001:
		return
	var cur_deg: float = _bulkhead_door_pivot.rotation_degrees.y
	var ang_vel: float = absf(cur_deg - _prev_bulkhead_deg) / delta
	_prev_bulkhead_deg = cur_deg
	if _bulkhead_wants_solid and not _bulkhead_dragging:
		_request_restore_bulkhead_solid()
	_update_bulkhead_auto_close(delta)
	if not is_instance_valid(_door_hinge_player) or _door_hinge_player.stream == null:
		return
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var bus_idx: int = AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL)
	if bus_idx != -1:
		_door_hinge_player.bus = TurbineHallAudioRig3D.BUS_TURBINE_HALL
	if not _door_hinge_player.playing:
		_door_hinge_player.play()
	if ang_vel > 4.0:
		var vel_t: float = clampf((ang_vel - 4.0) / 140.0, 0.0, 1.0)
		var target_db: float = lerpf(-34.0, -5.5, vel_t)
		var target_pitch: float = lerpf(0.85, 1.16, vel_t)
		_door_hinge_player.volume_db = lerpf(_door_hinge_player.volume_db, target_db, clampf(delta * 14.0, 0.0, 1.0))
		_door_hinge_player.pitch_scale = lerpf(_door_hinge_player.pitch_scale, target_pitch, clampf(delta * 12.0, 0.0, 1.0))
	else:
		_door_hinge_player.volume_db = lerpf(_door_hinge_player.volume_db, -60.0, clampf(delta * 16.0, 0.0, 1.0))


func _find_operator_player() -> CharacterBody3D:
	var parent_node: Node = get_parent()
	if parent_node != null:
		var op: CharacterBody3D = parent_node.get_node_or_null("OperatorPlayer") as CharacterBody3D
		if op != null:
			return op
	return null


func _is_player_blocking_bulkhead_close() -> bool:
	var op: CharacterBody3D = _find_operator_player()
	if op == null:
		return false
	var p: Vector3 = op.global_position
	# Block closing whenever the operator capsule overlaps the closed leaf / jamb sweep zone
	return absf(p.x) < 1.38 and p.z > (HALL_Z_SOUTH - 1.05) and p.z < (HALL_Z_SOUTH + 1.05) and p.y < 2.85


func _compute_bulkhead_away_swing_sign() -> float:
	var op: CharacterBody3D = _find_operator_player()
	if op == null or _bulkhead_door_pivot == null or not is_instance_valid(_bulkhead_door_pivot):
		return 1.0
	var par: Node3D = _bulkhead_door_pivot.get_parent() as Node3D
	var par_xf: Transform3D = par.global_transform if par != null else Transform3D.IDENTITY
	var leaf_mid_local: Vector3 = Vector3(1.19, 0.0, 0.0)
	var pos_plus: Vector3 = par_xf * (_bulkhead_door_pivot.position + Basis(Vector3.UP, deg_to_rad(35.0)) * leaf_mid_local)
	var pos_minus: Vector3 = par_xf * (_bulkhead_door_pivot.position + Basis(Vector3.UP, deg_to_rad(-35.0)) * leaf_mid_local)
	var p_pos: Vector3 = op.global_position
	var d_plus: float = Vector2(pos_plus.x - p_pos.x, pos_plus.z - p_pos.z).length_squared()
	var d_minus: float = Vector2(pos_minus.x - p_pos.x, pos_minus.z - p_pos.z).length_squared()
	return 1.0 if d_plus >= d_minus else -1.0


func _is_player_overlapping_bulkhead_leaf(op: CharacterBody3D) -> bool:
	if _bulkhead_door_collider == null or not is_instance_valid(_bulkhead_door_collider) or op == null:
		return false
	var cs: CollisionShape3D = null
	for ch: Node in _bulkhead_door_collider.get_children():
		if ch is CollisionShape3D:
			cs = ch as CollisionShape3D
			break
	if cs == null or not (cs.shape is BoxShape3D):
		return false
	var half_ext: Vector3 = (cs.shape as BoxShape3D).size * 0.5 + Vector3(0.42, 0.25, 0.42)
	var local_p: Vector3 = cs.global_transform.affine_inverse() * (op.global_position + Vector3(0.0, 0.90, 0.0))
	return absf(local_p.x) <= half_ext.x and absf(local_p.y) <= half_ext.y and absf(local_p.z) <= half_ext.z


func _set_bulkhead_leaf_solid(solid: bool) -> void:
	if _bulkhead_door_collider != null and is_instance_valid(_bulkhead_door_collider):
		_bulkhead_door_collider.collision_layer = ((1 << 0) | (1 << 1)) if solid else (1 << 1)


func _request_restore_bulkhead_solid() -> void:
	var op: CharacterBody3D = _find_operator_player()
	if _is_player_overlapping_bulkhead_leaf(op):
		_bulkhead_wants_solid = true
		_set_bulkhead_leaf_solid(false)
	else:
		_bulkhead_wants_solid = false
		_set_bulkhead_leaf_solid(true)


func _is_bulkhead_interact_target(obj: Object) -> bool:
	if obj == null:
		return false
	return obj == _bulkhead_door_collider or obj == _bulkhead_wheel_interact_body


func toggle_bulkhead_door() -> void:
	if _bulkhead_door_pivot == null:
		return
	if _bulkhead_door_tween != null and _bulkhead_door_tween.is_valid():
		_bulkhead_door_tween.kill()
	if _bulkhead_wheel_tween != null and _bulkhead_wheel_tween.is_valid():
		_bulkhead_wheel_tween.kill()
	_bulkhead_dragging = false

	var opening: bool = _bulkhead_open_frac < 0.35 or _bulkhead_auto_closing
	if not opening and _is_player_blocking_bulkhead_close():
		# Operator is standing inside the doorway threshold — shudder leaf gently & play blocked thud instead of crushing!
		_play_door_sfx_pool(_door_blocked_streams, -1.0, _door_rng.randf_range(0.94, 1.04))
		var cur_deg: float = _bulkhead_door_pivot.rotation_degrees.y
		var bump_deg: float = move_toward(cur_deg, 0.0, 4.5)
		_bulkhead_door_tween = create_tween()
		_bulkhead_door_tween.tween_property(_bulkhead_door_pivot, "rotation_degrees:y", bump_deg, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_bulkhead_door_tween.tween_property(_bulkhead_door_pivot, "rotation_degrees:y", cur_deg, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		return

	if opening:
		_open_bulkhead_door()
	else:
		_start_bulkhead_blast_close(false)


func _open_bulkhead_door() -> void:
	if _bulkhead_door_pivot == null:
		return
	if _bulkhead_door_tween != null and _bulkhead_door_tween.is_valid():
		_bulkhead_door_tween.kill()
	if _bulkhead_wheel_tween != null and _bulkhead_wheel_tween.is_valid():
		_bulkhead_wheel_tween.kill()
	_bulkhead_auto_closing = false
	if _bulkhead_open_frac < 0.08:
		_bulkhead_swing_sign = _compute_bulkhead_away_swing_sign()
	_bulkhead_wants_solid = false
	_set_bulkhead_leaf_solid(false)
	var target_frac: float = BULKHEAD_DOOR_DEFAULT_DEG / BULKHEAD_DOOR_MAX_DEG
	var target_deg: float = lerpf(0.0, BULKHEAD_DOOR_MAX_DEG, target_frac) * _bulkhead_swing_sign
	_bulkhead_open_frac = target_frac
	_arm_bulkhead_auto_close()

	_bulkhead_door_tween = create_tween()
	_play_door_sfx_pool(_door_wheel_streams, -2.0, _door_rng.randf_range(0.96, 1.04))
	_play_door_sfx_pool(_door_unlatch_streams, -1.5, _door_rng.randf_range(0.95, 1.05))
	if _bulkhead_wheel_pivot != null:
		_bulkhead_door_tween.tween_property(_bulkhead_wheel_pivot, "rotation_degrees:z", 210.0, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_bulkhead_door_tween.parallel().tween_interval(0.10)
		_bulkhead_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_seal_hiss_streams, -4.0, 1.0))
	else:
		_play_door_sfx_pool(_door_seal_hiss_streams, -4.0, 1.0)
	_bulkhead_door_tween.tween_property(_bulkhead_door_pivot, "rotation_degrees:y", target_deg, 0.68).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_bulkhead_door_tween.tween_callback(_on_bulkhead_open_finish)


func _on_bulkhead_open_finish() -> void:
	_play_door_sfx_pool(_door_stop_streams, -2.5, 0.96)
	_request_restore_bulkhead_solid()


func _arm_bulkhead_auto_close() -> void:
	var op: CharacterBody3D = _find_operator_player()
	_bulkhead_entry_side = (1 if op.global_position.z >= HALL_Z_SOUTH else -1) if op != null else 1
	_bulkhead_passed_through = false
	_bulkhead_auto_timer = 0.0
	_bulkhead_auto_armed = true
	_bulkhead_auto_closing = false


func _start_bulkhead_blast_close(is_auto: bool) -> void:
	if _bulkhead_door_pivot == null:
		return
	if _bulkhead_door_tween != null and _bulkhead_door_tween.is_valid():
		_bulkhead_door_tween.kill()
	if _bulkhead_wheel_tween != null and _bulkhead_wheel_tween.is_valid():
		_bulkhead_wheel_tween.kill()
	_bulkhead_open_frac = 0.0
	_bulkhead_wants_solid = false
	_set_bulkhead_leaf_solid(false)
	_bulkhead_auto_armed = false
	_bulkhead_passed_through = false
	_bulkhead_auto_timer = 0.0
	_bulkhead_auto_closing = is_auto

	_play_door_sfx_pool(_door_seal_hiss_streams, -3.0, _door_rng.randf_range(0.92, 1.00))
	_bulkhead_door_tween = create_tween()
	_bulkhead_door_tween.tween_property(_bulkhead_door_pivot, "rotation_degrees:y", 0.0, 0.72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_bulkhead_door_tween.tween_callback(_on_bulkhead_blast_close_finish)
	if _bulkhead_wheel_pivot != null:
		_bulkhead_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_wheel_streams, -2.0, 0.92))
		_bulkhead_door_tween.tween_property(_bulkhead_wheel_pivot, "rotation_degrees:z", 0.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_bulkhead_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_unlatch_streams, -1.5, 0.90))
	else:
		_bulkhead_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_unlatch_streams, -1.5, 0.90))


func _on_bulkhead_blast_close_finish() -> void:
	_bulkhead_auto_closing = false
	_bulkhead_open_frac = 0.0
	_drag_seal_hiss_armed = true
	_play_door_sfx_pool(_door_slam_streams, 0.0, 0.96)
	_request_restore_bulkhead_solid()


func _update_bulkhead_auto_close(delta: float) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode or _bulkhead_dragging:
		return
	var op: CharacterBody3D = _find_operator_player()
	if op == null or _bulkhead_door_pivot == null:
		return
	if _bulkhead_auto_closing:
		if _is_player_blocking_bulkhead_close() and absf(_bulkhead_door_pivot.rotation_degrees.y) > 12.0:
			_play_door_sfx_pool(_door_blocked_streams, -1.0, _door_rng.randf_range(0.94, 1.04))
			_open_bulkhead_door()
		return
	if not _bulkhead_auto_armed:
		return
	if get_bulkhead_open_frac() <= 0.15:
		if _bulkhead_open_frac <= 0.15:
			_bulkhead_auto_armed = false
		return

	var cur_side: int = 1 if op.global_position.z >= HALL_Z_SOUTH else -1
	var dist_z: float = absf(op.global_position.z - HALL_Z_SOUTH)
	if cur_side != _bulkhead_entry_side and dist_z >= 0.45:
		_bulkhead_passed_through = true
	if _bulkhead_passed_through and dist_z >= 2.20 and not _is_player_blocking_bulkhead_close():
		_bulkhead_auto_timer += delta
		if _bulkhead_auto_timer >= 0.45:
			_start_bulkhead_blast_close(true)
	elif (not _bulkhead_passed_through) and dist_z >= 5.50 and not _is_player_blocking_bulkhead_close():
		_bulkhead_auto_timer += delta
		if _bulkhead_auto_timer >= 1.00:
			_start_bulkhead_blast_close(true)
	else:
		_bulkhead_auto_timer = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode or _bulkhead_door_collider == null:
		return

	if event.is_action_pressed("interact"):
		var ray_pos: Vector2 = get_viewport().get_visible_rect().size * 0.5
		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			ray_pos = get_viewport().get_mouse_position()
		if _is_bulkhead_interact_target(_raycast_bulkhead_door(ray_pos, BULKHEAD_INTERACT_RANGE_M)):
			toggle_bulkhead_door()
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var screen_pos: Vector2 = mb.position
				if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
					screen_pos = get_viewport().get_visible_rect().size * 0.5
				if _is_bulkhead_interact_target(_raycast_bulkhead_door(screen_pos, BULKHEAD_INTERACT_RANGE_M)):
					_begin_bulkhead_door_drag()
					get_viewport().set_input_as_handled()
					return
			elif _bulkhead_dragging:
				_end_bulkhead_door_drag()
				get_viewport().set_input_as_handled()
				return
	elif event is InputEventMouseMotion and _bulkhead_dragging:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_bulkhead_door_drag(mm.relative)
		get_viewport().set_input_as_handled()


func _raycast_bulkhead_door(screen_pos: Vector2, max_dist: float) -> Object:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return null
	var world: World3D = get_world_3d()
	if world == null:
		return null
	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * max_dist
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	var op: CharacterBody3D = _find_operator_player()
	if op != null:
		query.exclude = [op.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.get("collider")


func _compute_bulkhead_open_screen_dir() -> Vector2:
	# Analytical 3D camera-basis projection of the door handle's instantaneous opening tangent (-pivot.basis.z):
	# Guarantees intuitive push-up/pull-down/drag-side polarity from ALL 360° angles, standing OR crouching!
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or _bulkhead_door_pivot == null:
		return Vector2(-1.0, 0.0)
	var open_world_dir: Vector3 = (-_bulkhead_door_pivot.global_transform.basis.z * _bulkhead_swing_sign).normalized()
	var cam_right: Vector3 = cam.global_transform.basis.x
	var cam_fwd: Vector3 = -cam.global_transform.basis.z
	var right_dot: float = open_world_dir.dot(cam_right)
	var push_dot: float = open_world_dir.dot(cam_fwd)
	var dir2d: Vector2 = Vector2(right_dot, -push_dot)
	if dir2d.length_squared() < 0.0001:
		return Vector2(-1.0, 0.0)
	return dir2d.normalized()


func _begin_bulkhead_door_drag() -> void:
	if _bulkhead_door_tween != null and _bulkhead_door_tween.is_valid():
		_bulkhead_door_tween.kill()
	if _bulkhead_wheel_tween != null and _bulkhead_wheel_tween.is_valid():
		_bulkhead_wheel_tween.kill()
	if _bulkhead_open_frac < 0.08:
		_bulkhead_swing_sign = _compute_bulkhead_away_swing_sign()
	_bulkhead_wants_solid = false
	_set_bulkhead_leaf_solid(false)
	_bulkhead_dragging = true
	_drag_seal_hiss_armed = _bulkhead_open_frac <= 0.06
	_bulkhead_drag_screen_dir = _compute_bulkhead_open_screen_dir()
	_play_door_sfx_pool(_door_unlatch_streams, -4.0, _door_rng.randf_range(0.92, 1.02))


func _update_bulkhead_door_drag(relative: Vector2) -> void:
	var live_dir: Vector2 = _compute_bulkhead_open_screen_dir()
	_bulkhead_drag_screen_dir = _bulkhead_drag_screen_dir.lerp(live_dir, 0.25).normalized()
	var delta_frac: float = relative.dot(_bulkhead_drag_screen_dir) / BULKHEAD_DOOR_DRAG_PIXELS
	var min_frac: float = 0.56 if (_is_player_blocking_bulkhead_close() and _bulkhead_open_frac >= 0.52) else 0.0
	var prev_frac: float = _bulkhead_open_frac
	_bulkhead_open_frac = clampf(_bulkhead_open_frac + delta_frac, min_frac, 1.0)
	if _drag_seal_hiss_armed and prev_frac <= 0.06 and _bulkhead_open_frac > 0.06:
		_drag_seal_hiss_armed = false
		_play_door_sfx_pool(_door_wheel_streams, -3.5, 1.02)
		_play_door_sfx_pool(_door_seal_hiss_streams, -4.5, _door_rng.randf_range(0.96, 1.05))
	elif _bulkhead_open_frac <= 0.02:
		_drag_seal_hiss_armed = true
	if _bulkhead_door_pivot != null:
		_bulkhead_door_pivot.rotation_degrees.y = lerpf(0.0, BULKHEAD_DOOR_MAX_DEG, _bulkhead_open_frac) * _bulkhead_swing_sign
	if _bulkhead_wheel_pivot != null:
		var latch_t: float = clampf(_bulkhead_open_frac / 0.14, 0.0, 1.0)
		_bulkhead_wheel_pivot.rotation_degrees.z = lerpf(0.0, 210.0, latch_t)


func _end_bulkhead_door_drag() -> void:
	_bulkhead_dragging = false
	if _bulkhead_door_pivot == null:
		return
	var prev_frac: float = _bulkhead_open_frac
	var target_frac: float = _bulkhead_open_frac
	if _bulkhead_open_frac < 0.18:
		target_frac = 0.0
	elif _bulkhead_open_frac > 0.88:
		target_frac = BULKHEAD_DOOR_DEFAULT_DEG / BULKHEAD_DOOR_MAX_DEG
	_bulkhead_open_frac = target_frac
	var target_deg: float = lerpf(0.0, BULKHEAD_DOOR_MAX_DEG, target_frac) * _bulkhead_swing_sign
	_bulkhead_door_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_bulkhead_door_tween.tween_property(_bulkhead_door_pivot, "rotation_degrees:y", target_deg, 0.28)
	if target_frac <= 0.01:
		_bulkhead_auto_armed = false
		_bulkhead_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_slam_streams, 0.0, 0.96))
		_bulkhead_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_unlatch_streams, -2.0, 0.90))
		_bulkhead_door_tween.tween_callback(_request_restore_bulkhead_solid)
	else:
		_arm_bulkhead_auto_close()
		if absf(target_frac - prev_frac) > 0.04:
			_bulkhead_door_tween.tween_callback(_play_door_sfx_pool.bind(_door_stop_streams, -3.0, 0.98))
		_bulkhead_door_tween.tween_callback(_request_restore_bulkhead_solid)
	if _bulkhead_wheel_pivot != null:
		var wheel_target: float = 0.0 if target_frac <= 0.01 else 210.0
		_bulkhead_wheel_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_bulkhead_wheel_tween.tween_property(_bulkhead_wheel_pivot, "rotation_degrees:z", wheel_target, 0.24)


func _load_door_stream_pool(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		if not ResourceLoader.exists(p):
			continue
		var s: AudioStream = load(p) as AudioStream
		if s != null:
			out.append(s)
	return out


func _play_door_sfx_pool(pool: Array[AudioStream], vol_db: float, pitch_scale: float) -> void:
	if pool.is_empty():
		return
	var clip: AudioStream = pool[_door_rng.randi_range(0, pool.size() - 1)]
	_play_door_sfx(clip, vol_db, pitch_scale)


func _play_door_sfx(stream: AudioStream, vol_db: float, pitch_scale: float) -> void:
	if Engine.is_editor_hint() or stream == null or _door_sfx_player == null:
		return
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var bus_idx: int = AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL)
	if bus_idx != -1:
		_door_sfx_player.bus = TurbineHallAudioRig3D.BUS_TURBINE_HALL
	if not _door_sfx_player.playing:
		_door_sfx_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _door_sfx_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(stream, 0.0, vol_db, pitch_scale)


func _find_node_by_name_contains(root_node: Node, needle: String) -> Node3D:
	if root_node is Node3D and root_node.name.contains(needle):
		return root_node as Node3D
	for ch: Node in root_node.get_children():
		var found: Node3D = _find_node_by_name_contains(ch, needle)
		if found != null:
			return found
	return null


func _get_cyrillic_font() -> Font:
	if _cyrillic_font == null:
		_cyrillic_font = SystemFont.new()
		_cyrillic_font.font_names = PackedStringArray(["Bahnschrift", "Arial", "Segoe UI", "DejaVu Sans"])
		_cyrillic_font.font_weight = 700
	return _cyrillic_font


func get_beacon_positions() -> Array[Vector3]:
	return _beacon_positions


func get_stanchion_beacon_rotors() -> Array[Node3D]:
	return _stanchion_beacon_rotors


func get_catwalk_fluorescent_fixtures() -> Array[Dictionary]:
	return _catwalk_fluorescents


func get_catwalk_overhead_sconces() -> Array[Dictionary]:
	return _catwalk_overhead_sconces


func get_clerestory_centers() -> Array[Vector3]:
	return _clerestory_centers


func get_highbay_lamp_positions() -> Array[Vector3]:
	return _highbay_lamp_positions


func get_flickering_lamp_bulb() -> MeshInstance3D:
	return _flickering_lamp_bulb


func get_highbay_globe_material() -> StandardMaterial3D:
	return _mat_rsp_globe


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_collision_proxy_count() -> int:
	return _proxy_count


func _make_weathered_metal_mat(
	shader: Shader,
	mode: int,
	base_hex: String,
	sec_hex: String,
	uv_s: float,
	nrm_str: float,
	rough: float,
	metal: float,
	wear: float,
	diff_tex: Texture2D,
	nor_tex: Texture2D,
	arm_tex: Texture2D,
	kick_y_max: float = 4.48,
	soot_per: float = 7.0
) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("wear_mode", mode)
	mat.set_shader_parameter("base_color", Color(base_hex))
	mat.set_shader_parameter("secondary_color", Color(sec_hex))
	mat.set_shader_parameter("uv_scale", uv_s)
	mat.set_shader_parameter("triplanar_sharpness", 8.0)
	mat.set_shader_parameter("normal_strength", nrm_str)
	mat.set_shader_parameter("base_roughness", rough)
	mat.set_shader_parameter("base_metallic", metal)
	mat.set_shader_parameter("wear_amount", wear)
	mat.set_shader_parameter("kickplate_y_max", kick_y_max)
	mat.set_shader_parameter("soot_period_m", soot_per)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	return mat


func _make_enamel_shader_mat(
	shader: Shader,
	diff_tex: Texture2D,
	nor_tex: Texture2D,
	arm_tex: Texture2D,
	rust_diff_tex: Texture2D,
	enamel_hex: String,
	rough: float,
	metal: float,
	chip: float,
	rust_patch: float,
	oil_min: float,
	oil_max: float,
	oil_str: float = 0.84,
	soot_str: float = 0.65
) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("enamel_color", Color(enamel_hex))
	mat.set_shader_parameter("primer_color", Color("#68251a"))
	mat.set_shader_parameter("rust_oxide_color", Color("#7c381f"))
	mat.set_shader_parameter("steel_color", Color("#9aa2a8"))
	mat.set_shader_parameter("oil_color", Color("#080a09"))
	mat.set_shader_parameter("base_roughness", rough)
	mat.set_shader_parameter("base_metallic", metal)
	mat.set_shader_parameter("rust_roughness", 0.90)
	mat.set_shader_parameter("oil_roughness", 0.08)
	mat.set_shader_parameter("soot_strength", soot_str)
	mat.set_shader_parameter("rust_patch_amount", rust_patch)
	mat.set_shader_parameter("uv_scale", 0.95)
	mat.set_shader_parameter("triplanar_sharpness", 8.0)
	mat.set_shader_parameter("diffuse_variation", 0.58)
	mat.set_shader_parameter("chip_amount", chip)
	mat.set_shader_parameter("oil_strength", oil_str)
	mat.set_shader_parameter("oil_height_min", oil_min)
	mat.set_shader_parameter("oil_height_max", oil_max)
	mat.set_shader_parameter("normal_strength", 2.05)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	mat.set_shader_parameter("rust_albedo_tex", rust_diff_tex)
	return mat


func _init_materials() -> void:
	_mat_wet_floor = load(PATH_WET_FLOOR_MAT) as Material
	_mat_concrete_wall = load(PATH_CONCRETE_WALL_MAT) as Material
	_mat_concrete_plinth = load(PATH_CONCRETE_PLINTH_MAT) as Material
	if _mat_concrete_plinth is ShaderMaterial:
		var pil_mat: ShaderMaterial = (_mat_concrete_plinth as ShaderMaterial).duplicate() as ShaderMaterial
		pil_mat.set_shader_parameter("concrete_tint", Color(0.145, 0.155, 0.152, 1.0))
		pil_mat.set_shader_parameter("dry_roughness", 0.88)
		pil_mat.set_shader_parameter("oil_roughness", 0.58)
		pil_mat.set_shader_parameter("base_grime_strength", 0.74)
		pil_mat.set_shader_parameter("top_oil_strength", 0.0)
		pil_mat.set_shader_parameter("streak_strength", 0.65)
		pil_mat.set_shader_parameter("tie_hole_strength", 0.58)
		_mat_concrete_pilaster_plinth = pil_mat

	var enamel_shader: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var weathered_shader: Shader = load(PATH_WEATHERED_METAL_SHADER) as Shader
	var plate_diff: Texture2D = load(PATH_METAL_PLATE_DIFF) as Texture2D
	var plate_nor: Texture2D = load(PATH_METAL_PLATE_NOR_GL) as Texture2D
	var plate_arm: Texture2D = load(PATH_METAL_PLATE_ARM) as Texture2D
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D
	var green_nor: Texture2D = load(PATH_GREEN_NOR_GL) as Texture2D
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR_GL) as Texture2D
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D
	var foil_diff: Texture2D = load(PATH_FOIL_DIFF) as Texture2D
	var foil_nor: Texture2D = load(PATH_FOIL_NOR_GL) as Texture2D
	var foil_rough: Texture2D = load(PATH_FOIL_ROUGH) as Texture2D

	var base_dark: StandardMaterial3D = load(PATH_DARK_STEEL_MAT) as StandardMaterial3D

	# Peeling, rusted & oil-streaked Soviet olive for Bulkhead Door, Bridge Crane, Dado & Catwalk Rails
	_mat_olive_steel = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#31443a", 0.42, 0.28, 0.72, 0.68, 0.0, 11.5, 0.84, 0.65)

	# Matte anti-shimmer painted steel for thin overhead catwalk & stair railings (zero sub-pixel oil glints or normal sparkle!)
	_mat_catwalk_rail_olive = StandardMaterial3D.new()
	_mat_catwalk_rail_olive.albedo_color = Color("#31443a")
	_mat_catwalk_rail_olive.albedo_texture = green_diff
	_mat_catwalk_rail_olive.roughness = 0.90
	_mat_catwalk_rail_olive.metallic = 0.05
	_mat_catwalk_rail_olive.metallic_specular = 0.08
	_mat_catwalk_rail_olive.uv1_triplanar = true
	_mat_catwalk_rail_olive.uv1_world_triplanar = true
	_mat_catwalk_rail_olive.uv1_scale = Vector3(0.9, 0.9, 0.9)

	_mat_catwalk_rail_dark = StandardMaterial3D.new()
	_mat_catwalk_rail_dark.albedo_color = Color("#262b30")
	_mat_catwalk_rail_dark.albedo_texture = rusty_diff
	_mat_catwalk_rail_dark.roughness = 0.90
	_mat_catwalk_rail_dark.metallic = 0.08
	_mat_catwalk_rail_dark.metallic_specular = 0.08
	_mat_catwalk_rail_dark.uv1_triplanar = true
	_mat_catwalk_rail_dark.uv1_world_triplanar = true
	_mat_catwalk_rail_dark.uv1_scale = Vector3(0.9, 0.9, 0.9)

	_mat_catwalk_rail_yellow = StandardMaterial3D.new()
	_mat_catwalk_rail_yellow.albedo_color = Color("#805c1c")
	_mat_catwalk_rail_yellow.albedo_texture = green_diff
	_mat_catwalk_rail_yellow.roughness = 0.90
	_mat_catwalk_rail_yellow.metallic = 0.05
	_mat_catwalk_rail_yellow.metallic_specular = 0.08
	_mat_catwalk_rail_yellow.uv1_triplanar = true
	_mat_catwalk_rail_yellow.uv1_world_triplanar = true
	_mat_catwalk_rail_yellow.uv1_scale = Vector3(0.9, 0.9, 0.9)

	# Oily checkered diamond-plate steel for apron decks, stair treads & soleplates (darkened oiled gunmetal -> zero chrome glare!)
	_mat_tread_plate = _make_weathered_metal_mat(weathered_shader, 1, "#2a302e", "#3e2014", 1.15, 1.35, 0.56, 0.66, 0.80, plate_diff, plate_nor, plate_arm, 4.48, 7.0)

	# Pitted, rust-crusted & grease-caked cast iron & structural dark steel (wear_mode = 3)
	_mat_dark_steel = _make_weathered_metal_mat(weathered_shader, 3, "#23282d", "#4d2212", 0.85, 1.65, 0.52, 0.80, 0.82, rusty_diff, rusty_nor, rusty_arm, 4.48, 7.0)
	_mat_cast_iron = _make_weathered_metal_mat(weathered_shader, 3, "#2e3338", "#5a2815", 0.95, 1.85, 0.56, 0.76, 0.86, rusty_diff, rusty_nor, rusty_arm, 4.48, 7.0)

	_mat_foil_pipe = _make_weathered_metal_mat(weathered_shader, 2, "#7e8588", "#161718", 0.75, 1.30, 0.44, 0.76, 0.78, foil_diff, foil_nor, foil_rough, 4.48, 7.0)

	# Dirty oil-stained Soviet crane & safety ochre (#805c1c)
	_mat_hazard_yellow = _make_weathered_metal_mat(weathered_shader, 0, "#805c1c", "#341b12", 0.82, 1.25, 0.66, 0.14, 0.86, green_diff, green_nor, green_arm, 4.48, 7.0)

	# Weathered oxide-crimson enamel for bulkhead dog clamps, gate valve bonnets & pipe flanges
	_mat_alarm_red = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#6b1d17", 0.44, 0.24, 0.74, 0.62, 0.0, 11.5, 0.78, 0.60)

	_mat_doorframe_iron = load(MAT_DIR + "doorframe_cast_iron.tres") as Material
	_mat_blast_door_armor = load(MAT_DIR + "blast_door_armor_olive.tres") as Material
	_mat_door_chevron = load(MAT_DIR + "door_hazard_chevron.tres") as Material
	_mat_portal_dado = load(MAT_DIR + "corridor_dado_green.tres") as Material
	_mat_portal_stripe = load(MAT_DIR + "corridor_stripe_ochre.tres") as Material
	_mat_galvanized_duct = load(MAT_DIR + "corridor_galvanized_duct.tres") as Material
	_mat_stainless = load(MAT_DIR + "industrial_stainless_brushed.tres") as Material
	_mat_bakelite = load(MAT_DIR + "industrial_bakelite.tres") as Material
	_mat_brass = load(MAT_DIR + "industrial_brass_aged.tres") as Material
	_mat_rubber = load(MAT_DIR + "industrial_rubber_gasket.tres") as Material
	_mat_plaque = load(MAT_DIR + "industrial_enamel_plaque.tres") as Material

	_mat_jewel_green = StandardMaterial3D.new()
	_mat_jewel_green.albedo_color = Color("#33ff66")
	_mat_jewel_green.roughness = 0.22
	_mat_jewel_green.emission_enabled = true
	_mat_jewel_green.emission = Color("#33ff66")
	_mat_jewel_green.emission_energy_multiplier = 2.8

	_mat_jewel_amber = StandardMaterial3D.new()
	_mat_jewel_amber.albedo_color = Color("#ffb000")
	_mat_jewel_amber.roughness = 0.22
	_mat_jewel_amber.emission_enabled = true
	_mat_jewel_amber.emission = Color("#ffb000")
	_mat_jewel_amber.emission_energy_multiplier = 2.6

	var wire_glass_shader: Shader = load(PATH_DIRTY_WIRE_GLASS_SHADER) as Shader
	var wire_glass_mat: ShaderMaterial = ShaderMaterial.new()
	wire_glass_mat.shader = wire_glass_shader
	_mat_frosted_glass = wire_glass_mat

	_mat_cab_glass = StandardMaterial3D.new()
	_mat_cab_glass.albedo_color = Color("#1d2b28")
	_mat_cab_glass.roughness = 0.14
	_mat_cab_glass.metallic = 0.35
	_mat_cab_glass.emission_enabled = false

	_mat_beacon_red = StandardMaterial3D.new()
	_mat_beacon_red.albedo_color = Color("#ff2a2a")
	_mat_beacon_red.roughness = 0.18
	_mat_beacon_red.emission_enabled = true
	_mat_beacon_red.emission = Color("#ff2a2a")
	_mat_beacon_red.emission_energy_multiplier = 5.2

	_mat_lamp_emissive = StandardMaterial3D.new()
	_mat_lamp_emissive.albedo_color = Color("#f4c994")
	_mat_lamp_emissive.roughness = 0.28
	_mat_lamp_emissive.emission_enabled = true
	_mat_lamp_emissive.emission = Color("#eda962")
	_mat_lamp_emissive.emission_energy_multiplier = 1.65

	_mat_rsp_aluminum_ext = base_dark.duplicate() as StandardMaterial3D
	_mat_rsp_aluminum_ext.uv1_triplanar = true
	_mat_rsp_aluminum_ext.uv1_world_triplanar = false
	_mat_rsp_aluminum_ext.uv1_scale = Vector3(1.4, 1.4, 1.4)
	_mat_rsp_aluminum_ext.albedo_texture = null
	_mat_rsp_aluminum_ext.metallic_texture = null
	_mat_rsp_aluminum_ext.albedo_color = Color("#7a8286")
	_mat_rsp_aluminum_ext.metallic = 0.72
	_mat_rsp_aluminum_ext.roughness = 0.48

	_mat_rsp_aluminum_int = StandardMaterial3D.new()
	_mat_rsp_aluminum_int.albedo_color = Color("#cfd6da")
	_mat_rsp_aluminum_int.metallic = 0.90
	_mat_rsp_aluminum_int.roughness = 0.22

	_mat_rsp_globe = StandardMaterial3D.new()
	_mat_rsp_globe.albedo_color = Color("#ffcf91")
	_mat_rsp_globe.roughness = 0.34
	_mat_rsp_globe.metallic = 0.02
	_mat_rsp_globe.emission_enabled = true
	_mat_rsp_globe.emission = Color("#ffba66")
	_mat_rsp_globe.emission_energy_multiplier = 1.75

	_mat_sump_dark = StandardMaterial3D.new()
	_mat_sump_dark.albedo_color = Color("#0c0e0d")
	_mat_sump_dark.roughness = 0.12
	_mat_sump_dark.metallic = 0.15


func _setup_collision_root() -> void:
	_collision_body = StaticBody3D.new()
	_collision_body.name = "TurbineHallCollisionProxies"
	_collision_body.collision_layer = 1
	_collision_body.collision_mask = 0
	add_child(_collision_body)


func _add_box_proxy(
	proxy_name: String,
	size: Vector3,
	pos: Vector3,
	rot_y: float = 0.0,
	rot_x: float = 0.0
) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = proxy_name
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position = pos
	cs.rotation = Vector3(rot_x, rot_y, 0.0)
	_collision_body.add_child(cs)
	_proxy_count += 1


func _add_mesh_box(
	parent: Node3D,
	node_name: String,
	size: Vector3,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_mesh_cyl(
	parent: Node3D,
	node_name: String,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	radial_segments: int = 20
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = radial_segments
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _spawn_multimesh_boxes(
	parent: Node3D,
	mm_name: String,
	box_size: Vector3,
	transforms: Array[Transform3D],
	mat: Material,
	cast_shadows: bool = true
) -> MultiMeshInstance3D:
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm: BoxMesh = BoxMesh.new()
	bm.size = box_size
	mm.mesh = bm
	mm.instance_count = transforms.size()
	for i: int in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


func _spawn_multimesh_cyls(
	parent: Node3D,
	mm_name: String,
	radius: float,
	height: float,
	transforms: Array[Transform3D],
	mat: Material,
	radial_segments: int = 10,
	cast_shadows: bool = true
) -> MultiMeshInstance3D:
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = radial_segments
	mm.mesh = cm
	mm.instance_count = transforms.size()
	for i: int in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


func _spawn_multimesh_mesh(
	parent: Node3D,
	mm_name: String,
	mesh: Mesh,
	transforms: Array[Transform3D],
	mat: Material = null,
	cast_shadows: bool = false
) -> MultiMeshInstance3D:
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i: int in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	mmi.multimesh = mm
	if mat != null:
		mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


func _add_box_occluder(
	parent: Node3D,
	occ_name: String,
	box_size: Vector3,
	pos: Vector3
) -> OccluderInstance3D:
	var occ: OccluderInstance3D = OccluderInstance3D.new()
	occ.name = occ_name
	var shape: BoxOccluder3D = BoxOccluder3D.new()
	shape.size = box_size
	occ.occluder = shape
	occ.position = pos
	parent.add_child(occ)
	return occ


func _build_chamfered_plinth_mesh(width: float, height: float, length: float, bevel: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw: float = width * 0.5
	var hl: float = length * 0.5
	var b: float = clampf(bevel, 0.02, minf(hw, minf(height, hl)) * 0.4)

	# Bottom rectangle (y=0), Upper chamfer base (y=height-b), Top inset rectangle (y=height)
	var bot: Array[Vector3] = [
		Vector3(-hw, 0.0, hl),
		Vector3(hw, 0.0, hl),
		Vector3(hw, 0.0, -hl),
		Vector3(-hw, 0.0, -hl),
	]
	var mid: Array[Vector3] = [
		Vector3(-hw, height - b, hl),
		Vector3(hw, height - b, hl),
		Vector3(hw, height - b, -hl),
		Vector3(-hw, height - b, -hl),
	]
	var top: Array[Vector3] = [
		Vector3(-hw + b, height, hl - b),
		Vector3(hw - b, height, hl - b),
		Vector3(hw - b, height, -hl + b),
		Vector3(-hw + b, height, -hl + b),
	]

	for i: int in range(4):
		var ni: int = (i + 1) % 4
		_st_add_quad(st, bot[i], bot[ni], mid[ni], mid[i])
		_st_add_quad(st, mid[i], mid[ni], top[ni], top[i])

	# Top deck face (+Y)
	_st_add_quad(st, top[0], top[1], top[2], top[3])

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _st_add_quad(st: SurfaceTool, v0: Vector3, v1: Vector3, v2: Vector3, v3: Vector3) -> void:
	# Clockwise front-face winding for Godot PRIMITIVE_TRIANGLES (outward normals)
	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(v0)
	st.set_uv(Vector2(1.0, 1.0))
	st.add_vertex(v2)
	st.set_uv(Vector2(1.0, 0.0))
	st.add_vertex(v1)

	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(v0)
	st.set_uv(Vector2(0.0, 1.0))
	st.add_vertex(v3)
	st.set_uv(Vector2(1.0, 1.0))
	st.add_vertex(v2)


func _add_floor_slab_rect(parent: Node3D, slab_name: String, x0: float, x1: float, z0: float, z1: float) -> void:
	var w: float = x1 - x0
	var d: float = z1 - z0
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = slab_name
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(w, d)
	pm.subdivide_width = maxi(1, int(round(w / 1.5)))
	pm.subdivide_depth = maxi(1, int(round(d / 1.5)))
	mi.mesh = pm
	mi.material_override = _mat_wet_floor
	mi.position = Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5)
	parent.add_child(mi)


func _build_floor_and_drainage_grates() -> void:
	var floor_root: Node3D = Node3D.new()
	floor_root.name = "FloorAndDrainage"
	add_child(floor_root)

	# World-space wet concrete floor split cleanly around 3 REAL recessed drainage trenches + East Inspection Hatch pit (zero seams, zero overlap!)
	_add_floor_slab_rect(floor_root, "WetFloorSlab_WestOuter", -HALL_HALF_W, -6.09, HALL_Z_NORTH, HALL_Z_SOUTH)
	_add_floor_slab_rect(floor_root, "WetFloorSlab_EastOuter", 6.09, HALL_HALF_W, HALL_Z_NORTH, HALL_Z_SOUTH)
	_add_floor_slab_rect(floor_root, "WetFloorSlab_NorthCap", -6.09, 6.09, HALL_Z_NORTH, -24.5)
	_add_floor_slab_rect(floor_root, "WetFloorSlab_SouthApron", -6.09, 6.09, 22.68, HALL_Z_SOUTH)
	# CenterBay split around recessed HalfOpenInspectionHatch pit at X=[4.50..5.06], Z=[12.52..13.08]
	_add_floor_slab_rect(floor_root, "WetFloorSlab_CenterBay_W", -5.51, 4.50, -24.5, 22.12)
	_add_floor_slab_rect(floor_root, "WetFloorSlab_CenterBay_E", 5.06, 5.51, -24.5, 22.12)
	_add_floor_slab_rect(floor_root, "WetFloorSlab_CenterBay_HatchN", 4.50, 5.06, -24.5, 12.52)
	_add_floor_slab_rect(floor_root, "WetFloorSlab_CenterBay_HatchS", 4.50, 5.06, 13.08, 22.12)
	_add_floor_slab_rect(floor_root, "WetFloorSlab_WestBridge", -6.09, -5.51, 21.5, 22.68)
	_add_floor_slab_rect(floor_root, "WetFloorSlab_EastBridge", 5.51, 6.09, 21.5, 22.68)

	_add_box_proxy(
		"FloorSlabProxy",
		Vector3(HALL_HALF_W * 2.0, 0.4, HALL_LENGTH),
		Vector3(0.0, -0.2, (HALL_Z_SOUTH + HALL_Z_NORTH) * 0.5)
	)

	# Glinting oily dark sump water material for the recessed drainage channels (catches overhead sodium/blue/crimson highlights!)
	var mat_sump_water: StandardMaterial3D = StandardMaterial3D.new()
	mat_sump_water.albedo_color = Color("#102022")
	mat_sump_water.roughness = 0.025
	mat_sump_water.metallic = 0.28
	mat_sump_water.metallic_specular = 0.95
	mat_sump_water.clearcoat_enabled = true
	mat_sump_water.clearcoat = 1.0
	mat_sump_water.clearcoat_roughness = 0.03

	var mat_sump_pipe_wet: StandardMaterial3D = StandardMaterial3D.new()
	mat_sump_pipe_wet.albedo_color = Color("#4a382c")
	mat_sump_pipe_wet.metallic = 0.72
	mat_sump_pipe_wet.roughness = 0.24
	mat_sump_pipe_wet.clearcoat_enabled = true
	mat_sump_pipe_wet.clearcoat = 0.75
	mat_sump_pipe_wet.clearcoat_roughness = 0.14

	var mat_trench_wall: StandardMaterial3D = StandardMaterial3D.new()
	mat_trench_wall.albedo_color = Color("#161a19")
	mat_trench_wall.roughness = 0.54
	mat_trench_wall.metallic = 0.04

	# Recessed 0.38m-deep Concrete Drainage Trenches with Glinting Sump Water, Submerged Pipes & Cast-Iron Grating Bars
	var grate_bars_x: Array[Transform3D] = []
	var grate_frames: Array[Transform3D] = []
	var sump_collar_xf: Array[Transform3D] = []

	const TRENCH_DEPTH: float = 0.38
	const WATER_Y: float = -0.18
	const PIPE_Y: float = -0.135

	# Two longitudinal aisle drainage trenches (X = -5.8 and X = +5.8, Z = -24.5..+21.5)
	for side_x: float in [-5.8, 5.8]:
		var s_tag: int = int(side_x)
		# Real recessed concrete channel walls + bottom floor + end bulkheads
		_add_mesh_box(floor_root, "TrenchFloor_%d" % s_tag, Vector3(0.62, 0.06, 46.1), Vector3(side_x, -TRENCH_DEPTH, -1.5), mat_trench_wall)
		_add_mesh_box(floor_root, "TrenchWallL_%d" % s_tag, Vector3(0.04, TRENCH_DEPTH, 46.1), Vector3(side_x - 0.30, -TRENCH_DEPTH * 0.5, -1.5), mat_trench_wall)
		_add_mesh_box(floor_root, "TrenchWallR_%d" % s_tag, Vector3(0.04, TRENCH_DEPTH, 46.1), Vector3(side_x + 0.30, -TRENCH_DEPTH * 0.5, -1.5), mat_trench_wall)
		_add_mesh_box(floor_root, "TrenchWallN_%d" % s_tag, Vector3(0.62, TRENCH_DEPTH, 0.05), Vector3(side_x, -TRENCH_DEPTH * 0.5, -24.52), mat_trench_wall)
		_add_mesh_box(floor_root, "TrenchWallS_%d" % s_tag, Vector3(0.62, TRENCH_DEPTH, 0.05), Vector3(side_x, -TRENCH_DEPTH * 0.5, 21.52), mat_trench_wall)

		# Glinting dark sump water surface catching beacons & sodium reflections down in the trench
		var water_mi: MeshInstance3D = MeshInstance3D.new()
		water_mi.name = "TrenchSumpWater_%d" % s_tag
		var wpm: PlaneMesh = PlaneMesh.new()
		wpm.size = Vector2(0.56, 45.96)
		water_mi.mesh = wpm
		water_mi.material_override = mat_sump_water
		water_mi.position = Vector3(side_x, WATER_Y, -1.5)
		floor_root.add_child(water_mi)

		# Wet submerged rusted cast-iron sump drain pipe running beneath the grating bars (partially breaking sump water!)
		_add_mesh_cyl(floor_root, "TrenchSubmergedPipe_%d" % s_tag, 0.088, 45.8, Vector3(side_x + 0.08, PIPE_Y, -1.5), mat_sump_pipe_wet, Vector3(90.0, 0.0, 0.0), 14)
		_add_mesh_cyl(floor_root, "TrenchSubmergedAuxPipe_%d" % s_tag, 0.046, 45.8, Vector3(side_x - 0.14, PIPE_Y - 0.015, -1.5), _mat_brass, Vector3(90.0, 0.0, 0.0), 10)
		var cz_col: float = -22.5
		while cz_col <= 19.5:
			sump_collar_xf.append(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(side_x + 0.08, PIPE_Y, cz_col)))
			cz_col += 3.5

		# Steel channel curb rails left & right of trench flush at floor level
		_add_mesh_box(floor_root, "DrainCurbL_%d" % s_tag, Vector3(0.06, 0.022, 46.2), Vector3(side_x - 0.32, 0.008, -1.5), _mat_dark_steel)
		_add_mesh_box(floor_root, "DrainCurbR_%d" % s_tag, Vector3(0.06, 0.022, 46.2), Vector3(side_x + 0.32, 0.008, -1.5), _mat_dark_steel)
		# Longitudinal runner bars
		for run_off: float in [-0.15, 0.15]:
			_add_mesh_box(
				floor_root,
				"DrainRunner_%d_%d" % [s_tag, int(run_off * 100.0)],
				Vector3(0.020, 0.018, 46.0),
				Vector3(side_x + run_off, 0.004, -1.5),
				_mat_cast_iron
			)
		# Cross grating slats every 0.14m (batched in MultiMesh!)
		var z_cursor: float = -24.4
		while z_cursor <= 21.4:
			grate_bars_x.append(Transform3D(Basis.IDENTITY, Vector3(side_x, 0.009, z_cursor)))
			z_cursor += 0.14

	# Entry Cross-Trench Sump Grate inside doorway apron (Z = +22.4, X = -5.51..+5.51) — REAL 0.38m deep channel!
	_add_mesh_box(floor_root, "EntryTrenchFloor", Vector3(11.12, 0.06, 0.60), Vector3(0.0, -TRENCH_DEPTH, 22.4), mat_trench_wall)
	_add_mesh_box(floor_root, "EntryTrenchWallN", Vector3(11.12, TRENCH_DEPTH, 0.04), Vector3(0.0, -TRENCH_DEPTH * 0.5, 22.10), mat_trench_wall)
	_add_mesh_box(floor_root, "EntryTrenchWallS", Vector3(11.12, TRENCH_DEPTH, 0.04), Vector3(0.0, -TRENCH_DEPTH * 0.5, 22.70), mat_trench_wall)
	_add_mesh_box(floor_root, "EntryTrenchWallW", Vector3(0.05, TRENCH_DEPTH, 0.60), Vector3(-5.53, -TRENCH_DEPTH * 0.5, 22.4), mat_trench_wall)
	_add_mesh_box(floor_root, "EntryTrenchWallE", Vector3(0.05, TRENCH_DEPTH, 0.60), Vector3(5.53, -TRENCH_DEPTH * 0.5, 22.4), mat_trench_wall)

	var entry_water_mi: MeshInstance3D = MeshInstance3D.new()
	entry_water_mi.name = "EntryTrenchSumpWater"
	var ewpm: PlaneMesh = PlaneMesh.new()
	ewpm.size = Vector2(11.0, 0.54)
	entry_water_mi.mesh = ewpm
	entry_water_mi.material_override = mat_sump_water
	entry_water_mi.position = Vector3(0.0, WATER_Y, 22.4)
	floor_root.add_child(entry_water_mi)

	# Wet submerged cross-trench cast-iron sump discharge pipe visible right beneath the doorway grate in Shot 01!
	_add_mesh_cyl(floor_root, "EntryTrenchSubmergedPipe", 0.092, 10.95, Vector3(0.0, PIPE_Y, 22.34), mat_sump_pipe_wet, Vector3(0.0, 0.0, 90.0), 14)
	_add_mesh_cyl(floor_root, "EntryTrenchSubmergedAuxPipe", 0.046, 10.95, Vector3(0.0, PIPE_Y - 0.015, 22.52), _mat_brass, Vector3(0.0, 0.0, 90.0), 10)
	for ex_col: float in [-4.0, -1.6, 0.8, 3.2]:
		sump_collar_xf.append(Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(ex_col, PIPE_Y, 22.34)))

	_add_mesh_box(floor_root, "EntryDrainCurbN", Vector3(11.16, 0.024, 0.06), Vector3(0.0, 0.008, 22.09), _mat_dark_steel)
	_add_mesh_box(floor_root, "EntryDrainCurbS", Vector3(11.16, 0.024, 0.06), Vector3(0.0, 0.008, 22.71), _mat_dark_steel)
	for run_z: float in [22.26, 22.54]:
		_add_mesh_box(floor_root, "EntryDrainRunner_%d" % int(run_z * 100.0), Vector3(11.0, 0.018, 0.020), Vector3(0.0, 0.004, run_z), _mat_cast_iron)
	var x_cursor: float = -5.42
	while x_cursor <= 5.42:
		grate_frames.append(Transform3D(Basis.IDENTITY, Vector3(x_cursor, 0.009, 22.4)))
		x_cursor += 0.14

	_spawn_multimesh_boxes(floor_root, "AisleDrainGrateSlatsMM", Vector3(0.56, 0.016, 0.026), grate_bars_x, _mat_cast_iron, false)
	_spawn_multimesh_boxes(floor_root, "EntryDrainGrateSlatsMM", Vector3(0.026, 0.016, 0.54), grate_frames, _mat_cast_iron, false)
	_spawn_multimesh_cyls(floor_root, "SubmergedSumpPipeCollarsMM", 0.118, 0.09, sump_collar_xf, _mat_alarm_red, 12)


func _build_walls_columns_and_clerestory() -> void:
	var arch: Node3D = Node3D.new()
	arch.name = "ConcreteShellAndColumns"
	add_child(arch)

	var mid_z: float = (HALL_Z_SOUTH + HALL_Z_NORTH) * 0.5

	# West Wall (Left, X = -12.0): solid reinforced concrete + olive wainscot dado + yellow stripe
	_add_mesh_box(arch, "WestConcreteWall", Vector3(0.60, HALL_HEIGHT, HALL_LENGTH), Vector3(-HALL_HALF_W - 0.30, HALL_HEIGHT * 0.5, mid_z), _mat_concrete_wall)
	_add_mesh_box(arch, "WestOliveDado", Vector3(0.04, 2.15, HALL_LENGTH), Vector3(-HALL_HALF_W + 0.02, 1.075, mid_z), _mat_olive_steel)
	_add_mesh_box(arch, "WestHazardStripe", Vector3(0.05, 0.14, HALL_LENGTH), Vector3(-HALL_HALF_W + 0.025, 2.20, mid_z), _mat_hazard_yellow)
	_add_box_proxy("WestWallProxy", Vector3(0.60, HALL_HEIGHT, HALL_LENGTH), Vector3(-HALL_HALF_W - 0.30, HALL_HEIGHT * 0.5, mid_z))

	# East Wall (Right, X = +12.0): lower concrete wall (0..7.2m), upper spandrel (11.2..14.0m), recessed frosted clerestory windows (7.2..11.2m)!
	_add_mesh_box(arch, "EastLowerConcreteWall", Vector3(0.60, 7.20, HALL_LENGTH), Vector3(HALL_HALF_W + 0.30, 3.60, mid_z), _mat_concrete_wall)
	_add_mesh_box(arch, "EastUpperSpandrelWall", Vector3(0.60, 2.80, HALL_LENGTH), Vector3(HALL_HALF_W + 0.30, 12.60, mid_z), _mat_concrete_wall)
	_add_mesh_box(arch, "EastOliveDado", Vector3(0.04, 2.15, HALL_LENGTH), Vector3(HALL_HALF_W - 0.02, 1.075, mid_z), _mat_olive_steel)
	_add_mesh_box(arch, "EastHazardStripe", Vector3(0.05, 0.14, HALL_LENGTH), Vector3(HALL_HALF_W - 0.025, 2.20, mid_z), _mat_hazard_yellow)
	# Sloped concrete window sill & head lintel along full East clerestory band
	_add_mesh_box(arch, "EastClerestorySill", Vector3(0.85, 0.24, HALL_LENGTH), Vector3(HALL_HALF_W + 0.18, 7.18, mid_z), _mat_concrete_plinth)
	_add_mesh_box(arch, "EastClerestoryHead", Vector3(0.85, 0.26, HALL_LENGTH), Vector3(HALL_HALF_W + 0.18, 11.24, mid_z), _mat_concrete_plinth)
	_add_box_proxy("EastWallProxy", Vector3(0.60, HALL_HEIGHT, HALL_LENGTH), Vector3(HALL_HALF_W + 0.30, HALL_HEIGHT * 0.5, mid_z))

	# North Far End Wall (Z = -30.0) — solid OR framed 3.10m x 3.05m Radiation Airlock Portal!
	if open_north_reactor_portal:
		var n_portal_hw: float = 1.55
		var n_portal_h: float = 3.05
		var n_side_w: float = (HALL_HALF_W + 0.60) - n_portal_hw
		_add_mesh_box(arch, "NorthWall_Left", Vector3(n_side_w, HALL_HEIGHT, 0.70), Vector3(-n_portal_hw - n_side_w * 0.5, HALL_HEIGHT * 0.5, HALL_Z_NORTH - 0.35), _mat_concrete_wall)
		_add_mesh_box(arch, "NorthWall_Right", Vector3(n_side_w, HALL_HEIGHT, 0.70), Vector3(n_portal_hw + n_side_w * 0.5, HALL_HEIGHT * 0.5, HALL_Z_NORTH - 0.35), _mat_concrete_wall)
		_add_mesh_box(arch, "NorthWall_Lintel", Vector3(n_portal_hw * 2.0 + 0.16, HALL_HEIGHT - n_portal_h, 0.70), Vector3(0.0, n_portal_h + (HALL_HEIGHT - n_portal_h) * 0.5, HALL_Z_NORTH - 0.35), _mat_concrete_wall)
		var dado_n_w: float = HALL_HALF_W - n_portal_hw
		_add_mesh_box(arch, "NorthOliveDado_L", Vector3(dado_n_w, 2.15, 0.04), Vector3(-n_portal_hw - dado_n_w * 0.5, 1.075, HALL_Z_NORTH + 0.02), _mat_portal_dado)
		_add_mesh_box(arch, "NorthOliveDado_R", Vector3(dado_n_w, 2.15, 0.04), Vector3(n_portal_hw + dado_n_w * 0.5, 1.075, HALL_Z_NORTH + 0.02), _mat_portal_dado)
		_add_mesh_box(arch, "NorthDadoCapRail_L", Vector3(dado_n_w, 0.052, 0.068), Vector3(-n_portal_hw - dado_n_w * 0.5, 2.14, HALL_Z_NORTH + 0.034), _mat_doorframe_iron)
		_add_mesh_box(arch, "NorthDadoCapRail_R", Vector3(dado_n_w, 0.052, 0.068), Vector3(n_portal_hw + dado_n_w * 0.5, 2.14, HALL_Z_NORTH + 0.034), _mat_doorframe_iron)
		_add_mesh_box(arch, "NorthHazardStripe_L", Vector3(dado_n_w, 0.11, 0.05), Vector3(-n_portal_hw - dado_n_w * 0.5, 2.22, HALL_Z_NORTH + 0.025), _mat_portal_stripe)
		_add_mesh_box(arch, "NorthHazardStripe_R", Vector3(dado_n_w, 0.11, 0.05), Vector3(n_portal_hw + dado_n_w * 0.5, 2.22, HALL_Z_NORTH + 0.025), _mat_portal_stripe)
		# Outer Turbine-Hall portal buttress pilasters & twin overhead caged bulkhead sconces (clear of ReactorHall3D's RadiationBlastDoorframe_0!)
		for psx: float in [-1.0, 1.0]:
			var ptag: String = "L" if psx < 0.0 else "R"
			_add_mesh_box(arch, "NorthPortalOuterButtress_%s" % ptag, Vector3(0.22, 3.42, 0.12), Vector3(psx * 1.98, 1.71, HALL_Z_NORTH + 0.06), _mat_concrete_plinth)
			_add_mesh_box(arch, "NorthPortalBumperCurb_%s" % ptag, Vector3(0.28, 0.34, 0.18), Vector3(psx * 1.98, 0.17, HALL_Z_NORTH + 0.09), _mat_door_chevron)
			_add_mesh_box(arch, "NorthPortalSconceBox_%s" % ptag, Vector3(0.22, 0.14, 0.14), Vector3(psx * 1.54, 3.48, HALL_Z_NORTH + 0.07), _mat_doorframe_iron)
			var sc_bulb: MeshInstance3D = _add_mesh_box(arch, "NorthPortalSconceLens_%s" % ptag, Vector3(0.14, 0.07, 0.08), Vector3(psx * 1.54, 3.44, HALL_Z_NORTH + 0.14), _mat_lamp_emissive)
			sc_bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box_proxy("NorthWallLeftProxy", Vector3(n_side_w, HALL_HEIGHT, 0.70), Vector3(-n_portal_hw - n_side_w * 0.5, HALL_HEIGHT * 0.5, HALL_Z_NORTH - 0.35))
		_add_box_proxy("NorthWallRightProxy", Vector3(n_side_w, HALL_HEIGHT, 0.70), Vector3(n_portal_hw + n_side_w * 0.5, HALL_HEIGHT * 0.5, HALL_Z_NORTH - 0.35))
		_add_box_proxy("NorthWallLintelProxy", Vector3(n_portal_hw * 2.0 + 0.20, HALL_HEIGHT - n_portal_h, 0.70), Vector3(0.0, n_portal_h + (HALL_HEIGHT - n_portal_h) * 0.5, HALL_Z_NORTH - 0.35))
		_add_box_occluder(arch, "NorthWallOcc_Left", Vector3(n_side_w - 0.16, HALL_HEIGHT - 0.12, 0.42), Vector3(-n_portal_hw - 0.08 - (n_side_w - 0.16) * 0.5, HALL_HEIGHT * 0.5, HALL_Z_NORTH - 0.35))
		_add_box_occluder(arch, "NorthWallOcc_Right", Vector3(n_side_w - 0.16, HALL_HEIGHT - 0.12, 0.42), Vector3(n_portal_hw + 0.08 + (n_side_w - 0.16) * 0.5, HALL_HEIGHT * 0.5, HALL_Z_NORTH - 0.35))
		_add_box_occluder(arch, "NorthWallOcc_Lintel", Vector3(n_portal_hw * 2.0 + 0.40, HALL_HEIGHT - n_portal_h - 0.14, 0.42), Vector3(0.0, (n_portal_h + 0.08) + (HALL_HEIGHT - n_portal_h - 0.14) * 0.5, HALL_Z_NORTH - 0.35))
	else:
		_add_mesh_box(arch, "NorthEndConcreteWall", Vector3(HALL_HALF_W * 2.0 + 1.2, HALL_HEIGHT, 0.70), Vector3(0.0, HALL_HEIGHT * 0.5, HALL_Z_NORTH - 0.35), _mat_concrete_wall)
		_add_mesh_box(arch, "NorthOliveDado", Vector3(HALL_HALF_W * 2.0, 2.15, 0.04), Vector3(0.0, 1.075, HALL_Z_NORTH + 0.02), _mat_olive_steel)
		_add_mesh_box(arch, "NorthHazardStripe", Vector3(HALL_HALF_W * 2.0, 0.14, 0.05), Vector3(0.0, 2.20, HALL_Z_NORTH + 0.025), _mat_hazard_yellow)
		_add_box_proxy("NorthWallProxy", Vector3(HALL_HALF_W * 2.0, HALL_HEIGHT, 0.70), Vector3(0.0, HALL_HEIGHT * 0.5, HALL_Z_NORTH - 0.35))
		_add_box_occluder(arch, "NorthWallOcc_Solid", Vector3(HALL_HALF_W * 2.0 + 0.80, HALL_HEIGHT - 0.12, 0.42), Vector3(0.0, HALL_HEIGHT * 0.5, HALL_Z_NORTH - 0.35))

	# South Bulkhead Wall (Z = +26.0) cleanly framed around 2.08m x 2.56m open bulkhead portal!
	var left_w: float = HALL_HALF_W - 1.04
	_add_mesh_box(arch, "SouthWall_Left", Vector3(left_w, HALL_HEIGHT, 0.55), Vector3(-1.04 - left_w * 0.5, HALL_HEIGHT * 0.5, HALL_Z_SOUTH), _mat_concrete_wall)
	_add_mesh_box(arch, "SouthWall_Right", Vector3(left_w, HALL_HEIGHT, 0.55), Vector3(1.04 + left_w * 0.5, HALL_HEIGHT * 0.5, HALL_Z_SOUTH), _mat_concrete_wall)
	_add_mesh_box(arch, "SouthWall_Lintel", Vector3(2.20, HALL_HEIGHT - 2.56, 0.55), Vector3(0.0, 2.56 + (HALL_HEIGHT - 2.56) * 0.5, HALL_Z_SOUTH), _mat_concrete_wall)
	_add_mesh_box(arch, "SouthOliveDado_L", Vector3(left_w - 0.35, 2.15, 0.04), Vector3(-1.39 - (left_w - 0.35) * 0.5, 1.075, HALL_Z_SOUTH - 0.29), _mat_olive_steel)
	_add_mesh_box(arch, "SouthOliveDado_R", Vector3(left_w - 0.35, 2.15, 0.04), Vector3(1.39 + (left_w - 0.35) * 0.5, 1.075, HALL_Z_SOUTH - 0.29), _mat_olive_steel)
	_add_box_proxy("SouthWallLeftProxy", Vector3(left_w, HALL_HEIGHT, 0.55), Vector3(-1.04 - left_w * 0.5, HALL_HEIGHT * 0.5, HALL_Z_SOUTH))
	_add_box_proxy("SouthWallRightProxy", Vector3(left_w, HALL_HEIGHT, 0.55), Vector3(1.04 + left_w * 0.5, HALL_HEIGHT * 0.5, HALL_Z_SOUTH))
	_add_box_proxy("SouthWallLintelProxy", Vector3(2.20, HALL_HEIGHT - 2.56, 0.55), Vector3(0.0, 2.56 + (HALL_HEIGHT - 2.56) * 0.5, HALL_Z_SOUTH))
	_add_box_occluder(arch, "SouthWallOcc_Left", Vector3(left_w - 0.16, HALL_HEIGHT - 0.12, 0.34), Vector3(-1.12 - (left_w - 0.16) * 0.5, HALL_HEIGHT * 0.5, HALL_Z_SOUTH))
	_add_box_occluder(arch, "SouthWallOcc_Right", Vector3(left_w - 0.16, HALL_HEIGHT - 0.12, 0.34), Vector3(1.12 + (left_w - 0.16) * 0.5, HALL_HEIGHT * 0.5, HALL_Z_SOUTH))
	_add_box_occluder(arch, "SouthWallOcc_Lintel", Vector3(2.44, HALL_HEIGHT - 2.56 - 0.14, 0.34), Vector3(0.0, 2.64 + (HALL_HEIGHT - 2.56 - 0.14) * 0.5, HALL_Z_SOUTH))

	# Roof Concrete Deck Ceiling Slab (bottom at Y = 13.87)
	_add_mesh_box(arch, "RoofConcreteDeck", Vector3(HALL_HALF_W * 2.0 + 1.2, 0.50, HALL_LENGTH + 1.2), Vector3(0.0, HALL_HEIGHT + 0.12, mid_z), _mat_concrete_wall)
	_add_box_proxy("RoofDeckProxy", Vector3(HALL_HALF_W * 2.0, 0.50, HALL_LENGTH), Vector3(0.0, HALL_HEIGHT + 0.12, mid_z))

	# Heavy Monumental Blender 5.3 Architectural Arch Pilasters (18x batched MultiMesh) + Recessed Clerestory Mullions + Acoustic Wall Louver Bays (12x batched MultiMesh)
	var mullion_v_xf: Array[Transform3D] = []
	var mullion_h_xf: Array[Transform3D] = []
	var glass_xf: Array[Transform3D] = []
	var pilaster_packed: PackedScene = load(PATH_PILASTER_GLB) as PackedScene
	var louver_packed: PackedScene = load(PATH_LOUVER_BAY_GLB) as PackedScene
	var pilaster_xforms: Array[Transform3D] = []
	var louver_xforms: Array[Transform3D] = []

	for b_idx: int in range(BAY_COUNT + 1):
		var cz: float = HALL_Z_SOUTH - float(b_idx) * BAY_STEP
		for side_sign: float in [-1.0, 1.0]:
			var cx: float = side_sign * (HALL_HALF_W - 0.42)
			var tag: String = "W" if side_sign < 0.0 else "E"
			var pil_yaw: float = PI * 0.5 if side_sign < 0.0 else -PI * 0.5
			pilaster_xforms.append(Transform3D(Basis(Vector3.UP, pil_yaw), Vector3(side_sign * HALL_HALF_W, 0.0, cz)))

			if b_idx > 0 and b_idx < BAY_COUNT:
				_add_box_proxy("ColProxy_%s_%d" % [tag, b_idx], Vector3(1.12, HALL_HEIGHT, 1.18), Vector3(cx - side_sign * 0.05, HALL_HEIGHT * 0.5, cz))

		if b_idx < BAY_COUNT:
			var bay_cz: float = cz - BAY_STEP * 0.5
			if b_idx < 7:
				louver_xforms.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-HALL_HALF_W + 0.04, 0.0, bay_cz)))
			if b_idx >= 2 and b_idx <= 6:
				louver_xforms.append(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(HALL_HALF_W - 0.04, 0.0, bay_cz)))

		# Build Recessed High-Bay Frosted Clerestory Window in each of the 8 East-Wall bays
		if b_idx < BAY_COUNT:
			var bay_cz: float = cz - BAY_STEP * 0.5
			var win_w: float = BAY_STEP - 1.15
			var win_h: float = 3.76
			var win_cy: float = 9.20
			var win_x: float = HALL_HALF_W + 0.42  # Recessed 0.42m past inner wall face!

			# Frosted industrial wire-glass glazing pane (no shadow casting; batched into 1 MultiMeshInstance3D!)
			glass_xf.append(Transform3D(Basis.IDENTITY, Vector3(win_x, win_cy, bay_cz)))
			# Outer dark-steel window frame surrounds
			_add_mesh_box(arch, "ClerestoryFrameTop_%d" % b_idx, Vector3(0.28, 0.14, win_w + 0.16), Vector3(win_x - 0.10, win_cy + win_h * 0.5, bay_cz), _mat_dark_steel)
			_add_mesh_box(arch, "ClerestoryFrameBot_%d" % b_idx, Vector3(0.28, 0.14, win_w + 0.16), Vector3(win_x - 0.10, win_cy - win_h * 0.5, bay_cz), _mat_dark_steel)
			# Deep concrete reveal piers framing the bay
			_add_mesh_box(arch, "ClerestoryRevealN_%d" % b_idx, Vector3(0.64, win_h + 0.30, 0.24), Vector3(HALL_HALF_W + 0.18, win_cy, bay_cz - win_w * 0.5 - 0.10), _mat_concrete_wall)
			_add_mesh_box(arch, "ClerestoryRevealS_%d" % b_idx, Vector3(0.64, win_h + 0.30, 0.24), Vector3(HALL_HALF_W + 0.18, win_cy, bay_cz + win_w * 0.5 + 0.10), _mat_concrete_wall)

			# Recessed exterior concrete light-well baffles behind each East clerestory pane (X = 12.55..13.90)
			_add_mesh_box(arch, "ClerestoryLightWellCheekN_%d" % b_idx, Vector3(1.35, 4.90, 0.24), Vector3(13.225, 9.60, bay_cz - win_w * 0.5 - 0.12), _mat_concrete_wall)
			_add_mesh_box(arch, "ClerestoryLightWellCheekS_%d" % b_idx, Vector3(1.35, 4.90, 0.24), Vector3(13.225, 9.60, bay_cz + win_w * 0.5 + 0.12), _mat_concrete_wall)
			_add_mesh_box(arch, "ClerestoryLightWellSill_%d" % b_idx, Vector3(1.35, 0.26, win_w + 0.48), Vector3(13.225, 7.19, bay_cz), _mat_concrete_plinth)
			_add_mesh_box(arch, "ClerestoryLightWellHood_%d" % b_idx, Vector3(1.66, 0.24, win_w + 0.48), Vector3(13.225, 11.78, bay_cz), _mat_concrete_plinth, Vector3(0.0, 0.0, 36.5))
			_add_mesh_box(arch, "ClerestoryLightWellBaffleFin_%d" % b_idx, Vector3(0.95, 4.10, 0.22), Vector3(13.38, 9.35, bay_cz), _mat_concrete_plinth)
			_add_mesh_box(arch, "ClerestoryLightWellParapet_%d" % b_idx, Vector3(0.24, 1.05, win_w + 0.48), Vector3(13.78, 7.72, bay_cz), _mat_concrete_wall)
			var well_back_mi: MeshInstance3D = _add_mesh_box(arch, "ClerestoryLightWellOuterWall_%d" % b_idx, Vector3(0.20, 4.85, win_w + 0.48), Vector3(13.84, 9.68, bay_cz), _mat_concrete_wall)
			well_back_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

			# Industrial steel mullion grid (5 vertical + 3 horizontal per bay -> batched!)
			for vi: int in range(5):
				var vz: float = bay_cz - win_w * 0.40 + float(vi) * (win_w * 0.20)
				mullion_v_xf.append(Transform3D(Basis.IDENTITY, Vector3(win_x - 0.08, win_cy, vz)))
			for hi: int in range(3):
				var hy: float = win_cy - win_h * 0.28 + float(hi) * (win_h * 0.28)
				mullion_h_xf.append(Transform3D(Basis.IDENTITY, Vector3(win_x - 0.08, hy, bay_cz)))

			_clerestory_centers.append(Vector3(HALL_HALF_W - 0.35, win_cy, bay_cz))

	_spawn_glb_multimesh(arch, "MonumentalPilasters", pilaster_packed, pilaster_xforms, false)
	_spawn_glb_multimesh(arch, "AcousticLouverBays", louver_packed, louver_xforms, false)
	_spawn_multimesh_boxes(arch, "ClerestoryGlassMM", Vector3(0.08, 3.76, BAY_STEP - 1.15), glass_xf, _mat_frosted_glass, false)
	_spawn_multimesh_boxes(arch, "ClerestoryMullionsVertMM", Vector3(0.09, 3.74, 0.065), mullion_v_xf, _mat_dark_steel)
	_spawn_multimesh_boxes(arch, "ClerestoryMullionsHorizMM", Vector3(0.09, 0.065, BAY_STEP - 1.15), mullion_h_xf, _mat_dark_steel)


func _build_crane_runway_and_roof_trusses() -> void:
	var steel: Node3D = Node3D.new()
	steel.name = "CraneRunwayAndRoofTrusses"
	add_child(steel)

	var mid_z: float = (HALL_Z_SOUTH + HALL_Z_NORTH) * 0.5

	# Twin Heavy Steel I-Beam Crane Runway Girders (X = ±10.65, Rail Top at Y = 8.60 -> 0.22m clearance below roof trusses!)
	for side_sign: float in [-1.0, 1.0]:
		var rx: float = side_sign * 10.65
		var tag: String = "W" if side_sign < 0.0 else "E"
		# Bottom flange (Y = 8.10..8.16), Web (8.16..8.46), Top flange (8.46..8.52), Crane Rail (8.52..8.60)
		_add_mesh_box(steel, "RunwayBotFlange_%s" % tag, Vector3(0.46, 0.06, HALL_LENGTH - 0.6), Vector3(rx, 8.13, mid_z), _mat_dark_steel)
		_add_mesh_box(steel, "RunwayWeb_%s" % tag, Vector3(0.10, 0.30, HALL_LENGTH - 0.6), Vector3(rx, 8.31, mid_z), _mat_olive_steel)
		_add_mesh_box(steel, "RunwayTopFlange_%s" % tag, Vector3(0.46, 0.06, HALL_LENGTH - 0.6), Vector3(rx, 8.49, mid_z), _mat_dark_steel)
		_add_mesh_box(steel, "RunwaySteelRail_%s" % tag, Vector3(0.11, 0.08, HALL_LENGTH - 0.6), Vector3(rx, 8.56, mid_z), _mat_cast_iron)

	# 9 Open-Web Steel Pratt Roof Trusses (Y = 12.15..13.65, bottom chord clears crane top 11.82m by 0.22m!)
	var truss_posts_xf: Array[Transform3D] = []
	var truss_diags_xf: Array[Transform3D] = []
	var truss_gussets_xf: Array[Transform3D] = []

	for b_idx: int in range(BAY_COUNT + 1):
		var tz: float = HALL_Z_SOUTH - float(b_idx) * BAY_STEP
		# Bottom chord (Y = 12.15, bottom = 12.04) & Top chord (Y = 13.65)
		_add_mesh_box(steel, "TrussBotChord_%d" % b_idx, Vector3(23.4, 0.22, 0.28), Vector3(0.0, 12.15, tz), _mat_dark_steel)
		_add_mesh_box(steel, "TrussTopChord_%d" % b_idx, Vector3(23.4, 0.24, 0.30), Vector3(0.0, 13.65, tz), _mat_dark_steel)

		# 9 Vertical web struts + 8 diagonal Pratt braces per truss
		var panel_count: int = 8
		var panel_w: float = 21.6 / float(panel_count)
		for pi: int in range(panel_count + 1):
			var px: float = -10.8 + float(pi) * panel_w
			truss_posts_xf.append(Transform3D(Basis.IDENTITY, Vector3(px, 12.90, tz)))
			truss_gussets_xf.append(Transform3D(Basis.IDENTITY, Vector3(px, 12.26, tz)))
			truss_gussets_xf.append(Transform3D(Basis.IDENTITY, Vector3(px, 13.54, tz)))
			if pi < panel_count:
				var dx_mid: float = px + panel_w * 0.5
				var slope_angle: float = atan2(1.50, panel_w)
				var rot_z: float = slope_angle if px < 0.0 else -slope_angle
				var diag_basis: Basis = Basis(Vector3.BACK, rot_z)
				truss_diags_xf.append(Transform3D(diag_basis, Vector3(dx_mid, 12.90, tz)))

	_spawn_multimesh_boxes(steel, "TrussVertPostsMM", Vector3(0.14, 1.44, 0.18), truss_posts_xf, _mat_dark_steel)
	_spawn_multimesh_boxes(steel, "TrussDiagStrutsMM", Vector3(3.08, 0.12, 0.14), truss_diags_xf, _mat_dark_steel)
	_spawn_multimesh_boxes(steel, "TrussGussetPlatesMM", Vector3(0.42, 0.32, 0.26), truss_gussets_xf, _mat_cast_iron)

	# 7 Longitudinal Steel Roof Purlins spanning full 56m length
	for px: float in [-9.0, -6.0, -3.0, 0.0, 3.0, 6.0, 9.0]:
		_add_mesh_box(steel, "RoofPurlin_%d" % int(px), Vector3(0.16, 0.18, HALL_LENGTH), Vector3(px, 13.80, mid_z), _mat_dark_steel)

	# 4 Ceiling-Hung 6kV Phase-Isolated Bus-Duct & Blower Pods (X = +4.50, batched MultiMesh!)
	var busduct_packed: PackedScene = load(PATH_BUSDUCT_GLB) as PackedScene
	var busduct_xforms: Array[Transform3D] = []
	for bi: int in range(4):
		var b_z: float = 15.5 - float(bi) * 14.0
		busduct_xforms.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(4.50, 13.86, b_z)))
	_spawn_glb_multimesh(steel, "OverheadBusductUnits", busduct_packed, busduct_xforms, false)


func _build_overhead_steam_pipe_gallery() -> void:
	var pipes: Node3D = Node3D.new()
	pipes.name = "OverheadInsulatedSteamPipes"
	add_child(pipes)

	var mid_z: float = (HALL_Z_SOUTH + HALL_Z_NORTH) * 0.5
	var flange_xf: Array[Transform3D] = []
	var wall_bracket_xf: Array[Transform3D] = []
	var ceiling_rod_xf: Array[Transform3D] = []
	var ceiling_yoke_xf: Array[Transform3D] = []

	# 3 Massive Insulated Steam Mains wrapped in Poly Haven corrugated_iron_02 thermal foil:
	# [0] Mid-wall overhead header above West catwalk (Y=6.75 -> 2.11m clear headroom above 4.25m catwalk, below 7.42m crane corbels)
	# [1] Lower West return main tucked cleanly under West catwalk (Y=3.15 -> clear of floor & catwalk knee braces)
	# [2] High ceiling insulated steam main (X=-10.20, Y=13.08 -> inside open upper-left truss bay, hung by trapeze rods from roof deck!)
	var pipe_specs: Array[Array] = [
		[-10.50, 6.75, 0.32, "wall"],
		[-10.50, 3.15, 0.30, "wall"],
		[-10.20, 13.08, 0.30, "ceiling"],
	]
	for p_idx: int in range(pipe_specs.size()):
		var px: float = float(pipe_specs[p_idx][0])
		var py: float = float(pipe_specs[p_idx][1])
		var pr: float = float(pipe_specs[p_idx][2])
		var mount_kind: String = str(pipe_specs[p_idx][3])
		_add_mesh_cyl(
			pipes,
			"InsulatedSteamMain_%d" % p_idx,
			pr,
			HALL_LENGTH - 1.2,
			Vector3(px, py, mid_z),
			_mat_foil_pipe,
			Vector3(90.0, 0.0, 0.0),
			24
		)
		# Bolted thermal expansion crimson flanges & grounded steel brackets/hangers every 7.0m (mid-bay)
		for bi: int in range(BAY_COUNT):
			var fz: float = HALL_Z_SOUTH - 3.5 - float(bi) * BAY_STEP
			var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
			flange_xf.append(Transform3D(rot_x90.scaled_local(Vector3(pr + 0.06, 1.0, pr + 0.06)), Vector3(px, py, fz)))
			if mount_kind == "wall":
				# Anchored flush into West concrete wall (X = -12.00) out to pipe outer edge (px + 0.15)
				var wall_x: float = -HALL_HALF_W
				var span_w: float = (px + 0.15) - wall_x
				var bx_center: float = wall_x + span_w * 0.5
				wall_bracket_xf.append(Transform3D(Basis.IDENTITY.scaled(Vector3(span_w, 1.0, 1.0)), Vector3(bx_center, py - pr - 0.08, fz)))
			else:
				# Twin vertical steel trapeze hanger rods anchored into roof concrete deck (Y = 13.87)
				var rod_top: float = 13.90
				var rod_bot: float = py - pr - 0.08
				var rod_h: float = rod_top - rod_bot
				var rod_mid_y: float = (rod_top + rod_bot) * 0.5
				for side_off: float in [-0.38, 0.38]:
					ceiling_rod_xf.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, rod_h, 1.0)), Vector3(px + side_off, rod_mid_y, fz)))
				ceiling_yoke_xf.append(Transform3D(Basis.IDENTITY, Vector3(px, rod_bot, fz)))

	_spawn_multimesh_cyls(pipes, "SteamPipeFlangeCollarsMM", 1.0, 0.14, flange_xf, _mat_alarm_red, 20)
	_spawn_multimesh_boxes(pipes, "SteamPipeWallBracketsMM", Vector3(1.0, 0.16, 0.22), wall_bracket_xf, _mat_dark_steel)
	_spawn_multimesh_cyls(pipes, "SteamPipeTrapezeRodsMM", 0.024, 1.0, ceiling_rod_xf, _mat_dark_steel, 8)
	_spawn_multimesh_boxes(pipes, "SteamPipeTrapezeYokesMM", Vector3(0.88, 0.10, 0.16), ceiling_yoke_xf, _mat_cast_iron)


func _build_turbine_foundation_island() -> void:
	var island: Node3D = Node3D.new()
	island.name = "TurbineFoundationIsland"
	add_child(island)

	var isl_w: float = 7.60
	var isl_h: float = 1.35
	var isl_l: float = 39.0
	var isl_cz: float = -4.5  # Spans Z = -24.0 to Z = +15.0 (leaves 11m wet puddle entry apron!)

	# Chamfered vibration-isolated concrete turbine island built via SurfaceTool
	var main_mi: MeshInstance3D = MeshInstance3D.new()
	main_mi.name = "TurbineIslandConcreteMass"
	main_mi.mesh = _build_chamfered_plinth_mesh(isl_w, isl_h, isl_l, 0.16)
	main_mi.material_override = _mat_concrete_plinth
	main_mi.position = Vector3(0.0, 0.0, isl_cz)
	island.add_child(main_mi)

	_add_box_proxy("TurbineIslandProxy", Vector3(isl_w, isl_h, isl_l), Vector3(0.0, isl_h * 0.5, isl_cz))

	# Recessed steel vibration-isolation perimeter curb + hazard yellow safety bands
	_add_mesh_box(island, "IslandIsoCurb_S", Vector3(isl_w + 0.24, 0.09, 0.18), Vector3(0.0, 0.045, isl_cz + isl_l * 0.5 + 0.08), _mat_dark_steel)
	_add_mesh_box(island, "IslandIsoCurb_W", Vector3(0.18, 0.09, isl_l + 0.24), Vector3(-isl_w * 0.5 - 0.08, 0.045, isl_cz), _mat_dark_steel)
	_add_mesh_box(island, "IslandIsoCurb_E", Vector3(0.18, 0.09, isl_l + 0.24), Vector3(isl_w * 0.5 + 0.08, 0.045, isl_cz), _mat_dark_steel)

	# Heavy dark bolted steel L-angle curb armor along South, West, and East top edges
	var curb_top_y: float = isl_h + 0.010
	var curb_drop_y: float = isl_h - 0.104
	var south_z: float = isl_cz + isl_l * 0.5
	_add_mesh_box(island, "IslandCurbAngleTop_S", Vector3(isl_w + 0.04, 0.028, 0.24), Vector3(0.0, curb_top_y, south_z - 0.10), _mat_dark_steel)
	_add_mesh_box(island, "IslandCurbAngleTop_W", Vector3(0.24, 0.028, isl_l - 0.22), Vector3(-isl_w * 0.5 + 0.10, curb_top_y, isl_cz - 0.11), _mat_dark_steel)
	_add_mesh_box(island, "IslandCurbAngleTop_E", Vector3(0.24, 0.028, isl_l - 0.22), Vector3(isl_w * 0.5 - 0.10, curb_top_y, isl_cz - 0.11), _mat_dark_steel)

	_add_mesh_box(island, "IslandCurbAngleDrop_S", Vector3(isl_w + 0.04, 0.20, 0.035), Vector3(0.0, curb_drop_y, south_z + 0.0025), _mat_dark_steel)
	_add_mesh_box(island, "IslandCurbAngleDrop_W", Vector3(0.035, 0.20, isl_l - 0.015), Vector3(-isl_w * 0.5 - 0.0025, curb_drop_y, isl_cz - 0.0075), _mat_dark_steel)
	_add_mesh_box(island, "IslandCurbAngleDrop_E", Vector3(0.035, 0.20, isl_l - 0.015), Vector3(isl_w * 0.5 + 0.0025, curb_drop_y, isl_cz - 0.0075), _mat_dark_steel)

	var curb_bolt_xf: Array[Transform3D] = []
	var top_bolt_y: float = isl_h + 0.032
	var side_bolt_rot_z: Basis = Basis(Vector3.FORWARD, PI * 0.5)
	var side_bolt_rot_x: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	var s_bolt_cnt: int = 12
	for bi: int in range(s_bolt_cnt + 1):
		var bx: float = lerpf(-isl_w * 0.5 + 0.22, isl_w * 0.5 - 0.22, float(bi) / float(s_bolt_cnt))
		if absf(bx) < 1.08:
			continue
		curb_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(bx, top_bolt_y, south_z - 0.11)))
		curb_bolt_xf.append(Transform3D(side_bolt_rot_x, Vector3(bx, curb_drop_y, south_z + 0.022)))
	var we_bolt_cnt: int = 44
	for bi: int in range(we_bolt_cnt + 1):
		var bz: float = lerpf(isl_cz - isl_l * 0.5 + 0.45, south_z - 0.45, float(bi) / float(we_bolt_cnt))
		for side_sign: float in [-1.0, 1.0]:
			curb_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(side_sign * (isl_w * 0.5 - 0.11), top_bolt_y, bz)))
			curb_bolt_xf.append(Transform3D(side_bolt_rot_z, Vector3(side_sign * (isl_w * 0.5 + 0.022), curb_drop_y, bz)))
	_spawn_multimesh_cyls(island, "IslandCurbHexBoltsMM", 0.022, 0.028, curb_bolt_xf, _mat_cast_iron, 6, false)

	# Flush Recessed Condenser Exhaust Trench & Machined Soleplate Apron for Hero K-500-65/3000 Turbogenerator
	# Top of concrete island is Y = isl_h (1.35m); K500MainTurbine3D mounts flush at Y = 1.35m (Z = -13.65..+13.45).
	_add_mesh_box(island, "TurbineDeckSoleplateTrim", Vector3(4.30, 0.016, 26.20), Vector3(0.0, isl_h + 0.008, -0.55), _mat_tread_plate)
	# Recessed dark condenser exhaust pit slots directly beneath LP-1 (Z=+0.85) & LP-2 (Z=-9.65)
	_add_mesh_box(island, "CondenserPitSlot_LP1", Vector3(3.10, 0.020, 4.10), Vector3(0.0, isl_h + 0.011, 0.85), _mat_sump_dark)
	_add_mesh_box(island, "CondenserPitSlot_LP2", Vector3(3.10, 0.020, 4.10), Vector3(0.0, isl_h + 0.011, -9.65), _mat_sump_dark)

	# Aft Bay #2 Flush Machined Soleplate Apron & Condenser Exhaust Slot for Auxiliary House-Load Turbogenerator (ТГ-СН at Z = -19.20)
	_add_mesh_box(island, "AftTGSNSoleplateTrim", Vector3(2.85, 0.016, 6.20), Vector3(0.0, isl_h + 0.008, -19.20), _mat_tread_plate)
	_add_mesh_box(island, "AftTGSNCondenserSlot", Vector3(1.55, 0.020, 1.85), Vector3(0.0, isl_h + 0.011, -20.45), _mat_sump_dark)

	# Front Steel Access Steps climbing onto South face of Turbine Island (Z = +15.0..+16.86)
	# All posts grounded onto floor (Z=16.86) and flat concrete top deck (Z=14.70, inset past 0.16m chamfer!)
	var step_z0: float = isl_cz + isl_l * 0.5
	var stair_bot_z: float = step_z0 + 1.86
	var stair_top_z: float = step_z0 - 0.30
	for si: int in range(7):
		var frac: float = float(si + 1) / 7.0
		var sy: float = lerpf(0.0, isl_h - 0.04, frac)
		var sz: float = lerpf(stair_bot_z - 0.08, step_z0 + 0.02, frac)
		_add_mesh_box(island, "IslandStep_%d" % si, Vector3(1.85, 0.055, 0.28), Vector3(0.0, sy, sz), _mat_tread_plate)

	var str_bot: Vector3 = Vector3(0.0, 0.02, stair_bot_z)
	var str_top: Vector3 = Vector3(0.0, isl_h - 0.02, step_z0 - 0.06)
	var str_vec: Vector3 = str_top - str_bot
	var str_len: float = str_vec.length()
	var str_pitch_rad: float = atan2(str_vec.y, -str_vec.z)
	var str_pitch_deg: float = rad_to_deg(str_pitch_rad)

	var rail_bot_y: float = 1.04
	var rail_top_y: float = isl_h + 1.04
	var rail_vec: Vector3 = Vector3(0.0, rail_top_y - rail_bot_y, stair_top_z - stair_bot_z)
	var rail_len: float = rail_vec.length()
	var rail_rot_deg: float = rad_to_deg(atan2(rail_vec.z, rail_vec.y))

	for side_x: float in [-0.95, 0.95]:
		var s_tag: int = int(side_x * 10.0)
		_add_mesh_box(
			island,
			"IslandStairStringer_%d" % s_tag,
			Vector3(0.07, 0.16, str_len),
			Vector3(side_x, (str_bot.y + str_top.y) * 0.5, (str_bot.z + str_top.z) * 0.5),
			_mat_dark_steel,
			Vector3(str_pitch_deg, 0.0, 0.0)
		)
		# Grounded bottom post + steel anchor flange on floor (Y=0.0)
		_add_mesh_box(island, "IslandStairPostBotBase_%d" % s_tag, Vector3(0.14, 0.03, 0.14), Vector3(side_x, 0.015, stair_bot_z), _mat_cast_iron)
		_add_mesh_cyl(island, "IslandStairPostBot_%d" % s_tag, 0.032, 1.05, Vector3(side_x, 0.525, stair_bot_z), _mat_catwalk_rail_dark, Vector3.ZERO, 10)
		# Grounded top post + steel anchor flange firmly on flat concrete island deck (Z=14.70 < 14.84!)
		_add_mesh_box(island, "IslandStairPostTopBase_%d" % s_tag, Vector3(0.14, 0.03, 0.14), Vector3(side_x, isl_h + 0.015, stair_top_z), _mat_cast_iron)
		_add_mesh_cyl(island, "IslandStairPostTop_%d" % s_tag, 0.032, 1.05, Vector3(side_x, isl_h + 0.525, stair_top_z), _mat_catwalk_rail_dark, Vector3.ZERO, 10)
		# Exact point-to-point handrail connecting bottom and top post caps with zero overhang
		_add_mesh_cyl(
			island,
			"IslandStairRail_%d" % s_tag,
			0.032,
			rail_len,
			Vector3(side_x, (rail_bot_y + rail_top_y) * 0.5, (stair_bot_z + stair_top_z) * 0.5),
			_mat_catwalk_rail_yellow,
			Vector3(rail_rot_deg, 0.0, 0.0),
			10
		)
		# Analytical Jolt side stair rail guard proxy
		var guard_x: float = side_x + (0.03 if side_x > 0.0 else -0.03)
		_add_box_proxy(
			"IslandStairGuardProxy_%d" % s_tag,
			Vector3(0.14, 1.32, str_len + 0.40),
			Vector3(guard_x, (str_bot.y + str_top.y) * 0.5 + 0.62, (str_bot.z + str_top.z) * 0.5),
			0.0,
			str_pitch_rad
		)

	# Analytical Jolt sloped stair-ramp BoxShape3D proxy so CharacterBody3D climbs cleanly onto the Turbine Island!
	var ramp_thick: float = 0.18
	var ramp_bot: Vector3 = Vector3(0.0, 0.0, stair_bot_z + 0.14)
	var ramp_top: Vector3 = Vector3(0.0, isl_h + 0.01, step_z0 + 0.14)
	var ramp_vec: Vector3 = ramp_top - ramp_bot
	var ramp_pitch: float = atan2(ramp_vec.y, -ramp_vec.z)
	var ramp_normal: Vector3 = Vector3(0.0, cos(ramp_pitch), sin(ramp_pitch))
	var ramp_center: Vector3 = (ramp_bot + ramp_top) * 0.5 - ramp_normal * (ramp_thick * 0.5)
	_add_box_proxy("IslandStairRampProxy", Vector3(1.86, ramp_thick, ramp_vec.length() + 0.18), ramp_center, 0.0, ramp_pitch)

	# 4 Vertical Caged Red Turbine Safety Beacon Stanchions with Physical Rotating Parabolic Reflectors!
	var mat_beacon_glass: StandardMaterial3D = StandardMaterial3D.new()
	mat_beacon_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_beacon_glass.albedo_color = Color(1.0, 0.14, 0.14, 0.56)
	mat_beacon_glass.roughness = 0.14
	mat_beacon_glass.emission_enabled = true
	mat_beacon_glass.emission = Color("#ff2a2a")
	mat_beacon_glass.emission_energy_multiplier = 2.6

	var mat_chrome_refl: StandardMaterial3D = StandardMaterial3D.new()
	mat_chrome_refl.albedo_color = Color("#dce4e8")
	mat_chrome_refl.metallic = 0.96
	mat_chrome_refl.roughness = 0.10

	var beacon_coords: Array[Vector3] = [
		Vector3(-3.45, isl_h, 14.55),
		Vector3(3.45, isl_h, 14.55),
		Vector3(-3.48, isl_h, -3.50),
		Vector3(3.48, isl_h, -3.50),
	]
	for b_idx: int in range(beacon_coords.size()):
		var bp: Vector3 = beacon_coords[b_idx]
		_add_mesh_cyl(island, "BeaconBase_%d" % b_idx, 0.14, 0.08, bp + Vector3(0.0, 0.04, 0.0), _mat_cast_iron, Vector3.ZERO, 14)
		_add_mesh_cyl(island, "BeaconPost_%d" % b_idx, 0.042, 1.15, bp + Vector3(0.0, 0.62, 0.0), _mat_hazard_yellow, Vector3.ZERO, 12)
		_add_mesh_cyl(island, "BeaconHousing_%d" % b_idx, 0.11, 0.12, bp + Vector3(0.0, 1.22, 0.0), _mat_dark_steel, Vector3.ZERO, 16)

		# Physical rotating parabolic reflector scoop (+Z backing so opening faces -Z, 100% aligned with SpotLight3D sweep!)
		var rotor: Node3D = Node3D.new()
		rotor.name = "StanchionBeaconRotor_%d" % b_idx
		rotor.position = bp + Vector3(0.0, 1.38, 0.0)
		rotor.rotation_degrees = Vector3(0.0, float(b_idx) * 95.0, 0.0)
		island.add_child(rotor)
		_add_mesh_cyl(rotor, "BeaconCoreBulb", 0.042, 0.16, Vector3.ZERO, _mat_beacon_red, Vector3.ZERO, 12)
		_add_mesh_box(rotor, "BeaconParabolicScoop", Vector3(0.096, 0.16, 0.018), Vector3(0.0, 0.0, 0.044), mat_chrome_refl)
		_add_mesh_box(rotor, "BeaconParabolicWingL", Vector3(0.016, 0.16, 0.052), Vector3(-0.048, 0.0, 0.022), mat_chrome_refl, Vector3(0.0, 26.0, 0.0))
		_add_mesh_box(rotor, "BeaconParabolicWingR", Vector3(0.016, 0.16, 0.052), Vector3(0.048, 0.0, 0.022), mat_chrome_refl, Vector3(0.0, -26.0, 0.0))
		_disable_shadows_recursive(rotor)
		_stanchion_beacon_rotors.append(rotor)

		_add_mesh_cyl(island, "BeaconLens_%d" % b_idx, 0.098, 0.22, bp + Vector3(0.0, 1.38, 0.0), mat_beacon_glass, Vector3.ZERO, 16)
		var lens_mi: MeshInstance3D = island.get_node_or_null("BeaconLens_%d" % b_idx) as MeshInstance3D
		if lens_mi != null:
			lens_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# 4-bar steel protective wire guard around beacon dome
		for wi: int in range(4):
			var wa: float = TAU * float(wi) / 4.0 + PI * 0.25
			_add_mesh_cyl(island, "BeaconCage_%d_%d" % [b_idx, wi], 0.007, 0.24, bp + Vector3(cos(wa) * 0.106, 1.38, sin(wa) * 0.106), _mat_dark_steel, Vector3.ZERO, 6)
		_add_mesh_cyl(island, "BeaconCap_%d" % b_idx, 0.115, 0.04, bp + Vector3(0.0, 1.50, 0.0), _mat_dark_steel, Vector3.ZERO, 16)
		_beacon_positions.append(bp + Vector3(0.0, 1.42, 0.0))


func _build_wraparound_catwalks() -> void:
	var cw: Node3D = Node3D.new()
	cw.name = "WrapAroundCatwalks"
	add_child(cw)

	var mid_z: float = (HALL_Z_SOUTH + HALL_Z_NORTH) * 0.5
	var deck_w: float = 2.15
	var post_xf: Array[Transform3D] = []
	var slat_w_xf: Array[Transform3D] = []
	var slat_e_xf: Array[Transform3D] = []
	var knee_xf: Array[Transform3D] = []

	# West & East Mid-Level Catwalks (Y = 4.60m, full 54m length)
	for side_sign: float in [-1.0, 1.0]:
		var cx: float = side_sign * (HALL_HALF_W - deck_w * 0.5 - 0.15)
		var inner_x: float = cx - side_sign * (deck_w * 0.5 - 0.04)
		var tag: String = "W" if side_sign < 0.0 else "E"

		# Main I-beam stringers supporting perforated deck
		_add_mesh_box(cw, "CatwalkStringerIn_%s" % tag, Vector3(0.10, 0.22, HALL_LENGTH - 1.2), Vector3(inner_x, CATWALK_Y - 0.12, mid_z), _mat_dark_steel)
		_add_mesh_box(cw, "CatwalkStringerOut_%s" % tag, Vector3(0.10, 0.22, HALL_LENGTH - 1.2), Vector3(cx + side_sign * (deck_w * 0.5 - 0.06), CATWALK_Y - 0.12, mid_z), _mat_dark_steel)
		# Solid matte dark-steel underside soffit deck pan eliminating zebra Moire from floor views
		_add_mesh_box(cw, "CatwalkSoffit_%s" % tag, Vector3(deck_w - 0.16, 0.028, HALL_LENGTH - 4.6), Vector3(cx, CATWALK_Y - 0.032, mid_z), _mat_catwalk_rail_dark)
		# Continuous steel kickplate (0.16m tall) along open inner edge
		_add_mesh_box(cw, "CatwalkKickplate_%s" % tag, Vector3(0.035, 0.16, HALL_LENGTH - 5.0), Vector3(inner_x, CATWALK_Y + 0.09, mid_z), _mat_catwalk_rail_yellow)
		# Double horizontal tubular steel handrails (top & mid)
		_add_mesh_cyl(cw, "CatwalkTopRail_%s" % tag, 0.040, HALL_LENGTH - 5.0, Vector3(inner_x, CATWALK_Y + 1.08, mid_z), _mat_catwalk_rail_olive, Vector3(90.0, 0.0, 0.0), 10)
		_add_mesh_cyl(cw, "CatwalkMidRail_%s" % tag, 0.032, HALL_LENGTH - 5.0, Vector3(inner_x, CATWALK_Y + 0.58, mid_z), _mat_catwalk_rail_olive, Vector3(90.0, 0.0, 0.0), 10)

		_add_box_proxy("CatwalkDeckProxy_%s" % tag, Vector3(deck_w, 0.22, HALL_LENGTH - 1.2), Vector3(cx, CATWALK_Y - 0.10, mid_z))
		_add_box_proxy("CatwalkRailProxy_%s" % tag, Vector3(0.10, 1.15, HALL_LENGTH - 5.0), Vector3(inner_x, CATWALK_Y + 0.56, mid_z))

		# Tubular handrail stanchions every 2.0m
		var z_p: float = HALL_Z_NORTH + 2.5
		while z_p <= HALL_Z_SOUTH - 2.5:
			post_xf.append(Transform3D(Basis.IDENTITY, Vector3(inner_x, CATWALK_Y + 0.54, z_p)))
			z_p += 2.0

		# Perforated steel grating deck slats (batched MultiMesh!)
		var z_s: float = HALL_Z_NORTH + 2.4
		while z_s <= HALL_Z_SOUTH - 2.4:
			if side_sign < 0.0:
				slat_w_xf.append(Transform3D(Basis.IDENTITY, Vector3(cx, CATWALK_Y, z_s)))
			else:
				slat_e_xf.append(Transform3D(Basis.IDENTITY, Vector3(cx, CATWALK_Y, z_s)))
			z_s += 0.22

		# Diagonal structural knee-braces anchored to concrete columns every 7.0m (positioned above Y=3.62 to clear Pipe #1!)
		for bi: int in range(BAY_COUNT + 1):
			var kz: float = HALL_Z_SOUTH - float(bi) * BAY_STEP
			var tilt: float = 0.35 if side_sign < 0.0 else -0.35
			knee_xf.append(Transform3D(Basis(Vector3.BACK, tilt), Vector3(side_sign * 10.44, CATWALK_Y - 0.38, kz)))

	# Cross-Hall Catwalk Bridges at North Far End (Z = -28.5) AND South Mezzanine above Bulkhead (Z = +23.95, 0.515m clear of Standpipe!)
	var bridge_cfgs: Array[Array] = [
		["NorthBridge", -28.50, -27.55, 1.90, false],
		["SouthMezzanine", 23.95, 23.15, 1.70, true],
	]
	for end_cfg: Array in bridge_cfgs:
		var b_name: String = str(end_cfg[0])
		var bz: float = float(end_cfg[1])
		var rail_z: float = float(end_cfg[2])
		var b_depth: float = float(end_cfg[3])
		var has_rear_rail: bool = bool(end_cfg[4])
		var span_x: float = (HALL_HALF_W - deck_w) * 2.0 + 0.4
		_add_mesh_box(cw, "%s_Deck" % b_name, Vector3(span_x, 0.06, b_depth), Vector3(0.0, CATWALK_Y, bz), _mat_cast_iron)
		_add_mesh_box(cw, "%s_Stringer" % b_name, Vector3(span_x, 0.24, 0.12), Vector3(0.0, CATWALK_Y - 0.14, rail_z), _mat_dark_steel)
		_add_mesh_box(cw, "%s_Kickplate" % b_name, Vector3(span_x, 0.16, 0.035), Vector3(0.0, CATWALK_Y + 0.09, rail_z), _mat_catwalk_rail_yellow)
		_add_mesh_cyl(cw, "%s_TopRail" % b_name, 0.040, span_x, Vector3(0.0, CATWALK_Y + 1.08, rail_z), _mat_catwalk_rail_olive, Vector3(0.0, 0.0, 90.0), 10)
		_add_mesh_cyl(cw, "%s_MidRail" % b_name, 0.032, span_x, Vector3(0.0, CATWALK_Y + 0.58, rail_z), _mat_catwalk_rail_olive, Vector3(0.0, 0.0, 90.0), 10)
		_add_box_proxy("%s_Proxy" % b_name, Vector3(span_x, 0.24, b_depth), Vector3(0.0, CATWALK_Y - 0.10, bz))
		_add_box_proxy("%s_RailProxy" % b_name, Vector3(span_x, 1.15, 0.10), Vector3(0.0, CATWALK_Y + 0.56, rail_z))

		if has_rear_rail:
			var rear_z: float = bz + b_depth * 0.5 - 0.04
			_add_mesh_box(cw, "%s_RearKickplate" % b_name, Vector3(span_x, 0.16, 0.035), Vector3(0.0, CATWALK_Y + 0.09, rear_z), _mat_catwalk_rail_yellow)
			_add_mesh_cyl(cw, "%s_RearTopRail" % b_name, 0.040, span_x, Vector3(0.0, CATWALK_Y + 1.08, rear_z), _mat_catwalk_rail_olive, Vector3(0.0, 0.0, 90.0), 10)
			_add_box_proxy("%s_RearRailProxy" % b_name, Vector3(span_x, 1.15, 0.10), Vector3(0.0, CATWALK_Y + 0.56, rear_z))

		var x_p: float = -9.0
		while x_p <= 9.0:
			post_xf.append(Transform3D(Basis.IDENTITY, Vector3(x_p, CATWALK_Y + 0.54, rail_z)))
			if has_rear_rail:
				post_xf.append(Transform3D(Basis.IDENTITY, Vector3(x_p, CATWALK_Y + 0.54, bz + b_depth * 0.5 - 0.04)))
			x_p += 2.0

	_spawn_multimesh_cyls(cw, "CatwalkStanchionsMM", 0.034, 1.10, post_xf, _mat_catwalk_rail_dark, 8)
	_spawn_multimesh_boxes(cw, "CatwalkWestGrateSlatsMM", Vector3(deck_w - 0.14, 0.038, 0.11), slat_w_xf, _mat_catwalk_rail_dark)
	_spawn_multimesh_boxes(cw, "CatwalkEastGrateSlatsMM", Vector3(deck_w - 0.14, 0.038, 0.11), slat_e_xf, _mat_catwalk_rail_dark)
	_spawn_multimesh_boxes(cw, "CatwalkKneeBracesMM", Vector3(1.50, 0.12, 0.14), knee_xf, _mat_dark_steel)


func _build_entry_vestibule() -> void:
	if use_external_approach_hallway:
		return
	var vest: Node3D = Node3D.new()
	vest.name = "SouthEntryVestibule"
	add_child(vest)

	# Enclosed concrete entry corridor behind the bulkhead (Z = +26.25..+31.0) with airtight analytical Jolt proxies
	_add_mesh_box(vest, "VestibuleFloor", Vector3(7.4, 0.30, 5.2), Vector3(0.0, -0.15, 28.6), _mat_concrete_plinth)
	_add_mesh_box(vest, "VestibuleCeiling", Vector3(7.4, 0.35, 5.2), Vector3(0.0, 4.15, 28.6), _mat_concrete_wall)
	_add_mesh_box(vest, "VestibuleWallW", Vector3(0.45, 4.4, 5.2), Vector3(-3.6, 2.1, 28.6), _mat_concrete_wall)
	_add_mesh_box(vest, "VestibuleWallE", Vector3(0.45, 4.4, 5.2), Vector3(3.6, 2.1, 28.6), _mat_concrete_wall)
	_add_mesh_box(vest, "VestibuleRearWall", Vector3(7.6, 4.4, 0.45), Vector3(0.0, 2.1, 31.1), _mat_concrete_wall)
	_add_box_proxy("VestibuleFloorProxy", Vector3(7.4, 0.30, 5.2), Vector3(0.0, -0.15, 28.6))
	_add_box_proxy("VestibuleCeilingProxy", Vector3(7.4, 0.35, 5.2), Vector3(0.0, 4.15, 28.6))
	_add_box_proxy("VestibuleWallWProxy", Vector3(0.45, 4.4, 5.2), Vector3(-3.6, 2.1, 28.6))
	_add_box_proxy("VestibuleWallEProxy", Vector3(0.45, 4.4, 5.2), Vector3(3.6, 2.1, 28.6))
	_add_box_proxy("VestibuleRearWallProxy", Vector3(7.6, 4.4, 0.45), Vector3(0.0, 2.1, 31.1))


func _instance_hero_bulkhead_and_rivets() -> void:
	var bh_root: Node3D = Node3D.new()
	bh_root.name = "HeroPressureBulkhead84"
	bh_root.position = Vector3(0.0, 0.0, HALL_Z_SOUTH)
	add_child(bh_root)
	_bulkhead_asm_node = bh_root

	var packed: PackedScene = load(PATH_BULKHEAD_GLB) as PackedScene
	if packed != null:
		var inst: Node3D = packed.instantiate() as Node3D
		inst.name = "BulkheadDruckschottGLB"
		bh_root.add_child(inst)
		_apply_pbr_overrides_recursive(inst, true)
		_bulkhead_door_pivot = _find_node_by_name_contains(inst, "BlastDoor_HingePivot")
		_bulkhead_wheel_pivot = _find_node_by_name_contains(inst, "Door_WheelAssembly_Pivot")
		if _bulkhead_door_pivot != null:
			_bulkhead_door_collider = AnimatableBody3D.new()
			_bulkhead_door_collider.name = "BulkheadDoorLeafBody"
			_bulkhead_door_collider.sync_to_physics = false
			# Layer 1 (solid physical barrier when closed!) + Layer 2 (3D pointer-drag & E interact!)
			_bulkhead_door_collider.collision_layer = (1 << 0) | (1 << 1)
			_bulkhead_door_collider.collision_mask = 0
			_bulkhead_door_pivot.add_child(_bulkhead_door_collider)

			var door_cs: CollisionShape3D = CollisionShape3D.new()
			door_cs.name = "BulkheadDoorLeafProxy"
			var door_box: BoxShape3D = BoxShape3D.new()
			door_box.size = Vector3(2.24, 2.52, 0.24)
			door_cs.shape = door_box
			door_cs.position = Vector3(1.19, 1.38, 0.0)
			_bulkhead_door_collider.add_child(door_cs)
			_proxy_count += 1
			_add_box_occluder(_bulkhead_door_pivot, "BulkheadDoorLeafOccluder", Vector3(2.08, 2.40, 0.12), Vector3(1.19, 1.38, 0.0))

			# Dedicated Layer-2-only interact cylinder spanning BOTH protruding Hall & Vestibule spoked handwheels!
			if _bulkhead_wheel_pivot != null:
				_bulkhead_wheel_interact_body = StaticBody3D.new()
				_bulkhead_wheel_interact_body.name = "BulkheadDoorWheelInteractBody"
				_bulkhead_wheel_interact_body.collision_layer = (1 << 1)
				_bulkhead_wheel_interact_body.collision_mask = 0
				_bulkhead_wheel_pivot.add_child(_bulkhead_wheel_interact_body)
				var wheel_cs: CollisionShape3D = CollisionShape3D.new()
				wheel_cs.name = "BulkheadDoorWheelProxy"
				var wheel_cyl: CylinderShape3D = CylinderShape3D.new()
				wheel_cyl.radius = 0.35
				wheel_cyl.height = 0.52
				wheel_cs.shape = wheel_cyl
				wheel_cs.rotation_degrees = Vector3(90.0, 0.0, 0.0)
				_bulkhead_wheel_interact_body.add_child(wheel_cs)
				_proxy_count += 1

			set_bulkhead_door_open_immediate(0.0)
		else:
			push_warning("[TurbineHallShell] BlastDoor_HingePivot not found in %s" % PATH_BULKHEAD_GLB)
	else:
		push_error("[TurbineHallShell] Failed to load %s" % PATH_BULKHEAD_GLB)

	if not Engine.is_editor_hint():
		_door_wheel_streams = _load_door_stream_pool(PATH_DOOR_WHEEL_SFX)
		_door_unlatch_streams = _load_door_stream_pool(PATH_DOOR_UNLATCH_SFX)
		_door_seal_hiss_streams = _load_door_stream_pool(PATH_DOOR_SEAL_HISS_SFX)
		_door_slam_streams = _load_door_stream_pool(PATH_DOOR_SLAM_SFX)
		_door_stop_streams = _load_door_stream_pool(PATH_DOOR_STOP_SFX)
		_door_blocked_streams = _load_door_stream_pool(PATH_DOOR_BLOCKED_SFX)
		_door_hinge_loop_stream = null
		if ResourceLoader.exists(PATH_DOOR_HINGE_LOOP_SFX):
			var hinge_s: AudioStream = load(PATH_DOOR_HINGE_LOOP_SFX) as AudioStream
			if hinge_s is AudioStreamWAV:
				(hinge_s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
			_door_hinge_loop_stream = hinge_s

		_door_sfx_poly = AudioStreamPolyphonic.new()
		_door_sfx_poly.polyphony = 8
		TurbineHallAudioRig3D.ensure_hall_reverb_bus()
		var door_bus: StringName = (
			TurbineHallAudioRig3D.BUS_TURBINE_HALL
			if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL) != -1
			else &"Master"
		)
		_door_sfx_player = AudioStreamPlayer3D.new()
		_door_sfx_player.name = "BulkheadDoorPolySFX"
		_door_sfx_player.position = Vector3(0.0, 1.45, -0.15)
		_door_sfx_player.stream = _door_sfx_poly
		_door_sfx_player.bus = door_bus
		_door_sfx_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
		_door_sfx_player.unit_size = 3.4
		_door_sfx_player.max_distance = 26.0
		_door_sfx_player.volume_db = 0.0
		bh_root.add_child(_door_sfx_player)
		if TurbineHallAudioRig3D.is_audio_playback_supported():
			_door_sfx_player.play()

		_door_hinge_player = AudioStreamPlayer3D.new()
		_door_hinge_player.name = "BulkheadDoorHingeLoopSFX"
		_door_hinge_player.position = Vector3(0.0, 1.45, -0.15)
		_door_hinge_player.stream = _door_hinge_loop_stream
		_door_hinge_player.bus = door_bus
		_door_hinge_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
		_door_hinge_player.unit_size = 3.4
		_door_hinge_player.max_distance = 26.0
		_door_hinge_player.volume_db = -60.0
		_door_hinge_player.autoplay = false
		bh_root.add_child(_door_hinge_player)
		if TurbineHallAudioRig3D.is_audio_playback_supported() and _door_hinge_loop_stream != null:
			_door_hinge_player.play()

	# MultiMeshInstance3D Perimeter Rivet Rings around BOTH Hall (-Z) and Vestibule (+Z) Bulkhead Flanges
	var rivet_xf: Array[Transform3D] = []
	var ring_pts: Array[Vector2] = _sample_rounded_rect_perimeter(1.37, 1.50, 0.34, 56)
	var rot_z90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	for side_z: float in [-0.295, 0.295]:
		for pt: Vector2 in ring_pts:
			rivet_xf.append(Transform3D(rot_z90, Vector3(pt.x, 1.38 + pt.y, side_z)))
	_spawn_multimesh_cyls(bh_root, "BulkheadFrameRivetRingsMM", 0.018, 0.026, rivet_xf, _mat_brass, 8, false)

	# Flush Two-Tier Stamped Plaque Text (Kremlin Latin title + unified bold Cyrillic subtitle, 0.004m proud of GLB plaque!)
	var kremlin_font: Font = load(PATH_KREMLIN_FONT) as Font
	var cyrillic_font: Font = _get_cyrillic_font()
	for plaque_cfg: Array in [
		["BulkheadPlaqueHall", -0.334, Vector3(0.0, 180.0, 0.0)],
		["BulkheadPlaqueVest", 0.334, Vector3.ZERO],
	]:
		var p_name: String = str(plaque_cfg[0])
		var pz: float = float(plaque_cfg[1])
		var prot: Vector3 = plaque_cfg[2] as Vector3

		var lbl_top: Label3D = Label3D.new()
		lbl_top.name = p_name
		lbl_top.text = "DRUCKSCHOTT-84"
		lbl_top.font = kremlin_font
		lbl_top.font_size = 54
		lbl_top.pixel_size = 0.00145
		lbl_top.modulate = Color("#ffb000")
		lbl_top.outline_size = 4
		lbl_top.outline_modulate = Color("#141414")
		lbl_top.position = Vector3(0.0, 2.905, pz)
		lbl_top.rotation_degrees = prot
		bh_root.add_child(lbl_top)

		var lbl_sub: Label3D = Label3D.new()
		lbl_sub.name = "%s_Sub" % p_name
		lbl_sub.text = "ГЕРМОДВЕРЬ-84  •  СЕКТОР 84"
		lbl_sub.font = cyrillic_font
		lbl_sub.font_size = 38
		lbl_sub.pixel_size = 0.00125
		lbl_sub.modulate = Color("#e6dec3")
		lbl_sub.outline_size = 3
		lbl_sub.outline_modulate = Color("#141414")
		lbl_sub.position = Vector3(0.0, 2.805, pz)
		lbl_sub.rotation_degrees = prot
		bh_root.add_child(lbl_sub)

	_build_bulkhead_surround_hardware(bh_root)

	# Analytical Jolt BoxShape3D Collision Proxy for Adjacent Standpipe Valve (Blast Door uses dynamic parented proxy!)
	_add_box_proxy("StandpipeValveProxy", Vector3(0.65, 6.80, 0.72), Vector3(1.68, 3.40, HALL_Z_SOUTH - 0.54))


func _build_bulkhead_surround_hardware(bh_root: Node3D) -> void:
	var sur: Node3D = Node3D.new()
	sur.name = "DruckschottSurroundHardware"
	bh_root.add_child(sur)

	var anchor_bolts: Array[Transform3D] = []
	var brass_bolts: Array[Transform3D] = []
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)

	# 1. Outer Welded Steel Anchor Buttress Channels, Triangular Gusset Fins & Base Boots flanking BOTH sides (+Z Vestibule & -Z Turbine Hall)
	for side_z: float in [-1.0, 1.0]:
		var ztag: String = "Vest" if side_z > 0.0 else "Hall"
		var bz: float = side_z * 0.305
		for sx: float in [-1.0, 1.0]:
			var xtag: String = "W" if sx < 0.0 else "E"
			# Slimmer Z projection on Turbine Hall East side (-Z, +X) to stay 100% clear of adjacent standpipe valve at X=+1.68, Z=-0.54
			var slim_east_hall: bool = (side_z < 0.0 and sx > 0.0)
			var bx: float = sx * (1.50 if slim_east_hall else 1.56)
			var ch_d: float = 0.055 if slim_east_hall else 0.088
			_add_mesh_box(sur, "AnchorChannel_%s_%s" % [ztag, xtag], Vector3(0.14, 2.74, ch_d), Vector3(bx, 1.37, bz), _mat_doorframe_iron)
			_add_mesh_box(sur, "AnchorBaseBoot_%s_%s" % [ztag, xtag], Vector3(0.20, 0.34, ch_d + 0.032), Vector3(bx + sx * 0.02, 0.17, bz + side_z * 0.012), _mat_doorframe_iron)
			_add_mesh_box(sur, "AnchorChevronPatch_%s_%s" % [ztag, xtag], Vector3(0.12, 0.24, 0.018), Vector3(bx, 0.52, bz + side_z * (ch_d * 0.5 + 0.009)), _mat_door_chevron)
			# 5 Welded Horizontal Gusset Stiffener Fins tying the rounded bulkhead flange into the anchor channel
			for gy: float in [0.40, 0.94, 1.48, 2.02, 2.54]:
				_add_mesh_box(sur, "FlangeGusset_%s_%s_%d" % [ztag, xtag, int(gy * 100.0)], Vector3(0.18, 0.042, ch_d + 0.026), Vector3(bx - sx * 0.04, gy, bz + side_z * 0.008), _mat_doorframe_iron)
				anchor_bolts.append(Transform3D(rot_x90, Vector3(bx + sx * 0.02, gy + 0.14, bz + side_z * (ch_d * 0.5 + 0.012))))
			# Upper shoulder diagonal gusset bracket
			_add_mesh_box(sur, "UpperCornerGusset_%s_%s" % [ztag, xtag], Vector3(0.26, 0.22, ch_d + 0.016), Vector3(sx * 1.44, 2.80, bz), _mat_doorframe_iron)
			brass_bolts.append(Transform3D(rot_x90, Vector3(sx * 1.44, 2.86, bz + side_z * (ch_d * 0.5 + 0.016))))
			brass_bolts.append(Transform3D(rot_x90, Vector3(sx * 1.44, 2.74, bz + side_z * (ch_d * 0.5 + 0.016))))

	# 2. Reinforced Lintel Header Trim (Vestibule brow cleanly below BulkheadApproachBanner at Y=3.09; Full Blast Visor Hood on Turbine Hall -Z!)
	_add_mesh_box(sur, "VestLintelTrimBrow", Vector3(3.26, 0.065, 0.095), Vector3(0.0, 3.01, 0.315), _mat_doorframe_iron)
	_add_mesh_box(sur, "HallLintelBlastHood", Vector3(3.28, 0.22, 0.14), Vector3(0.0, 3.12, -0.335), _mat_doorframe_iron)
	_add_mesh_box(sur, "HallLintelChevronTrim", Vector3(2.86, 0.052, 0.026), Vector3(0.0, 3.025, -0.405), _mat_door_chevron)
	for hx: float in [-1.42, -0.96, -0.48, 0.0, 0.48, 0.96, 1.42]:
		anchor_bolts.append(Transform3D(rot_x90, Vector3(hx, 3.17, -0.412)))

	# 3. Stepped Beveled Walkable Anti-Slip Threshold Sill Ramps on BOTH +Z & -Z Approaches (height = 0.026m -> zero trip snag!)
	for side_z: float in [-1.0, 1.0]:
		var ztag: String = "Vest" if side_z > 0.0 else "Hall"
		_add_mesh_box(sur, "ThresholdApproachDeck_%s" % ztag, Vector3(2.56, 0.024, 0.24), Vector3(0.0, 0.012, side_z * 0.38), _mat_tread_plate)
		_add_mesh_box(sur, "ThresholdBevelRamp_%s" % ztag, Vector3(2.56, 0.016, 0.12), Vector3(0.0, 0.008, side_z * 0.53), _mat_doorframe_iron, Vector3(side_z * 7.5, 0.0, 0.0))
		_add_mesh_box(sur, "ThresholdBrassNosing_%s" % ztag, Vector3(2.52, 0.012, 0.028), Vector3(0.0, 0.026, side_z * 0.28), _mat_brass)
		for rx_rib: float in [0.34, 0.42]:
			_add_mesh_box(sur, "ThresholdTreadRib_%s_%d" % [ztag, int(rx_rib * 100.0)], Vector3(2.44, 0.005, 0.016), Vector3(0.0, 0.026, side_z * rx_rib), _mat_doorframe_iron)

	# 4. Illuminated Pressure-Interlock Status Panels ("БЛОКИРОВКА") w/ Armored Conduits on West Wall Flank (BOTH Vestibule & Turbine Hall!)
	for side_z: float in [-1.0, 1.0]:
		var ztag: String = "Vest" if side_z > 0.0 else "Hall"
		var ib: Node3D = Node3D.new()
		ib.name = "DruckschottInterlockBox_%s" % ztag
		ib.position = Vector3(-1.84, 1.48, side_z * 0.295)
		ib.rotation_degrees = Vector3(0.0, 0.0 if side_z > 0.0 else 180.0, 0.0)
		sur.add_child(ib)
		_add_mesh_box(ib, "BoxBody", Vector3(0.24, 0.36, 0.095), Vector3(0.0, 0.0, 0.048), _mat_doorframe_iron)
		_add_mesh_box(ib, "BoxVisor", Vector3(0.26, 0.024, 0.13), Vector3(0.0, 0.18, 0.065), _mat_doorframe_iron)
		_add_mesh_box(ib, "FacePlate", Vector3(0.18, 0.28, 0.014), Vector3(0.0, 0.0, 0.098), _mat_plaque)
		var j_specs: Array[Array] = [
			["Red", 0.088, _mat_beacon_red],
			["Amber", 0.024, _mat_jewel_amber],
			["Green", -0.040, _mat_jewel_green],
		]
		for js: Array in j_specs:
			var jy: float = float(js[1])
			_add_mesh_cyl(ib, "Bezel_%s" % str(js[0]), 0.020, 0.018, Vector3(-0.038, jy, 0.104), _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
			_add_mesh_cyl(ib, "Jewel_%s" % str(js[0]), 0.014, 0.022, Vector3(-0.038, jy, 0.110), js[2] as Material, Vector3(90.0, 0.0, 0.0), 12)
		_add_mesh_cyl(ib, "KeySwitchBezel", 0.022, 0.018, Vector3(0.044, 0.024, 0.105), _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
		_add_mesh_box(ib, "KeySwitchWing", Vector3(0.036, 0.012, 0.024), Vector3(0.044, 0.024, 0.118), _mat_bakelite, Vector3(0.0, 0.0, 32.0))
		# Flush Cyrillic tag mounted directly onto plaque face
		var ilbl: Label3D = Label3D.new()
		ilbl.name = "InterlockLabel"
		ilbl.text = "БЛОКИРОВКА"
		ilbl.font = _get_cyrillic_font()
		ilbl.font_size = 28
		ilbl.pixel_size = 0.00072
		ilbl.modulate = Color("#e0a626")
		ilbl.outline_size = 2
		ilbl.outline_modulate = Color("#0c0d0c")
		ilbl.shaded = true
		ilbl.position = Vector3(0.0, -0.105, 0.108)
		ib.add_child(ilbl)
		# Armored galvanized conduit + cast-iron junction box + pipe saddles running up to lintel level
		_add_mesh_cyl(ib, "ConduitUp", 0.015, 1.38, Vector3(0.0, 0.87, 0.036), _mat_galvanized_duct, Vector3.ZERO, 10)
		_add_mesh_box(ib, "TopJunctionBox", Vector3(0.11, 0.11, 0.075), Vector3(0.0, 1.54, 0.038), _mat_doorframe_iron)
		_add_mesh_cyl(ib, "ConduitHoriz", 0.015, 0.34, Vector3(0.20, 1.54, 0.036), _mat_galvanized_duct, Vector3(0.0, 0.0, 90.0), 10)
		_add_mesh_box(ib, "ConduitClampA", Vector3(0.052, 0.028, 0.046), Vector3(0.0, 0.66, 0.036), _mat_doorframe_iron)
		_add_mesh_box(ib, "ConduitClampB", Vector3(0.052, 0.028, 0.046), Vector3(0.0, 1.18, 0.036), _mat_doorframe_iron)

	# 5. Pneumatic / Hydraulic Door-Closer Shock Damper Cylinder on Turbine Hall Upper Lintel (-Z, Y = 2.66 -> safely clears 2.52m door leaf!)
	_add_mesh_box(sur, "HallDamperMount", Vector3(0.16, 0.14, 0.08), Vector3(-0.62, 2.66, -0.34), _mat_doorframe_iron)
	_add_mesh_cyl(sur, "HallDamperBody", 0.044, 0.48, Vector3(-0.82, 2.66, -0.39), _mat_blast_door_armor, Vector3(0.0, 0.0, 90.0), 16)
	_add_mesh_cyl(sur, "HallDamperCapE", 0.048, 0.04, Vector3(-0.58, 2.66, -0.39), _mat_brass, Vector3(0.0, 0.0, 90.0), 14)
	_add_mesh_cyl(sur, "HallDamperCapW", 0.048, 0.04, Vector3(-1.06, 2.66, -0.39), _mat_brass, Vector3(0.0, 0.0, 90.0), 14)
	_add_mesh_cyl(sur, "HallDamperRod", 0.016, 0.34, Vector3(-1.18, 2.64, -0.42), _mat_stainless, Vector3(0.0, -16.0, 90.0), 10)
	_add_mesh_box(sur, "HallDamperArm", Vector3(0.036, 0.032, 0.16), Vector3(-1.28, 2.62, -0.36), _mat_doorframe_iron, Vector3(0.0, 20.0, 0.0))

	# 6. Overhead Caged Crimson Interlock Beacon & Bulkhead Work Sconce on Turbine Hall Side (-Z) + Gentle Rim Light Readability
	var b_pos: Vector3 = Vector3(-0.98, 3.16, -0.44)
	_add_mesh_cyl(sur, "HallBeaconBase", 0.088, 0.045, b_pos + Vector3(0.0, 0.0, 0.04), _mat_doorframe_iron, Vector3(90.0, 0.0, 0.0), 14)
	_add_mesh_cyl(sur, "HallBeaconGlobe", 0.062, 0.12, b_pos - Vector3(0.0, 0.0, 0.02), _mat_beacon_red, Vector3(90.0, 0.0, 0.0), 14)
	for wi: int in range(4):
		var wa: float = TAU * float(wi) / 4.0 + PI * 0.25
		_add_mesh_cyl(sur, "HallBeaconCage_%d" % wi, 0.005, 0.13, b_pos + Vector3(cos(wa) * 0.072, sin(wa) * 0.072, -0.02), _mat_doorframe_iron, Vector3(90.0, 0.0, 0.0), 6)

	for sx_s: float in [0.98]:
		for sz_s: float in [-0.42, 0.36]:
			var stag: String = "Hall" if sz_s < 0.0 else "Vest"
			var sy: float = 3.16 if sz_s < 0.0 else 2.86
			var s_x: float = sx_s if sz_s < 0.0 else 1.44
			_add_mesh_box(sur, "BulkheadSconceBase_%s" % stag, Vector3(0.24, 0.14, 0.08), Vector3(s_x, sy, sz_s), _mat_doorframe_iron)
			var s_lens: MeshInstance3D = _add_mesh_box(sur, "BulkheadSconceLens_%s" % stag, Vector3(0.16, 0.075, 0.06), Vector3(s_x, sy, sz_s + sign(sz_s) * 0.045), _mat_lamp_emissive)
			s_lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Subtle non-shadow local warm rim grazing the Turbine Hall side (-Z) of DRUCKSCHOTT-84 so rivets, gussets & plaque read cleanly
	var bh_rim: SpotLight3D = SpotLight3D.new()
	bh_rim.name = "DruckschottHallSurroundRim"
	bh_rim.position = Vector3(0.55, 3.65, -2.35)
	bh_rim.look_at_from_position(bh_rim.position, Vector3(-0.25, 1.85, -0.32), Vector3.UP)
	bh_rim.light_color = Color("#eda962")
	bh_rim.light_energy = 12.5
	bh_rim.spot_range = 7.2
	bh_rim.spot_angle = 64.0
	bh_rim.spot_attenuation = 1.40
	bh_rim.shadow_enabled = false
	bh_rim.light_volumetric_fog_energy = 0.0
	bh_rim.distance_fade_enabled = false
	sur.add_child(bh_rim)
	_facility_lights.append({"node": bh_rim, "base": 12.5, "essential": false})

	_spawn_multimesh_cyls(sur, "DruckschottAnchorBoltsMM", 0.018, 0.024, anchor_bolts, _mat_doorframe_iron, 6, false)
	_spawn_multimesh_cyls(sur, "DruckschottBrassGussetBoltsMM", 0.015, 0.022, brass_bolts, _mat_brass, 6, false)


func _sample_rounded_rect_perimeter(half_w: float, half_h: float, radius: float, total_pts: int) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var corners: Array[Vector2] = []
	var r: float = minf(radius, minf(half_w, half_h) * 0.85)
	var cx: float = half_w - r
	var cz: float = half_h - r
	var arcs: Array[Array] = [
		[cx, cz, 0.0, PI * 0.5],
		[-cx, cz, PI * 0.5, PI],
		[-cx, -cz, PI, PI * 1.5],
		[cx, -cz, PI * 1.5, TAU],
	]
	for arc: Array in arcs:
		var ox: float = float(arc[0])
		var oz: float = float(arc[1])
		var a0: float = float(arc[2])
		var a1: float = float(arc[3])
		for i: int in range(6):
			var t: float = float(i) / 5.0
			var a: float = lerpf(a0, a1, t)
			corners.append(Vector2(ox + cos(a) * r, oz + sin(a) * r))

	# Resample evenly by arc length
	var seg_lens: Array[float] = []
	var total_len: float = 0.0
	var n: int = corners.size()
	for i: int in range(n):
		var d: float = corners[i].distance_to(corners[(i + 1) % n])
		seg_lens.append(d)
		total_len += d

	for k: int in range(total_pts):
		var target: float = total_len * float(k) / float(total_pts)
		var acc: float = 0.0
		for i: int in range(n):
			var sl: float = seg_lens[i]
			if acc + sl >= target or i == n - 1:
				var frac: float = clampf((target - acc) / maxf(sl, 0.0001), 0.0, 1.0)
				pts.append(corners[i].lerp(corners[(i + 1) % n], frac))
				break
			acc += sl
	return pts


func _instance_hero_bridge_crane() -> void:
	var crane_root: Node3D = Node3D.new()
	crane_root.name = "HeroOverheadBridgeCrane"
	# Positioned at Z = +4.0 so the yellow/olive bridge girders, trolley, cables, and heavy forged hook dominate upper-center!
	crane_root.position = Vector3(0.0, CRANE_RAIL_Y, 4.0)
	add_child(crane_root)

	var packed: PackedScene = load(PATH_CRANE_GLB) as PackedScene
	if packed != null:
		var inst: Node3D = packed.instantiate() as Node3D
		inst.name = "OverheadBridgeCraneGLB"
		crane_root.add_child(inst)
		_apply_pbr_overrides_recursive(inst)
		var stripped_count: int = _strip_legacy_crane_hook_recursive(
			inst,
			Transform3D.IDENTITY,
			AABB(Vector3(0.70, -5.55, -0.65), Vector3(1.60, 3.05, 1.30))
		)
		print("[TurbineHallShell] Crane legacy hook triangles stripped=", stripped_count)
	else:
		push_error("[TurbineHallShell] Failed to load %s" % PATH_CRANE_GLB)

	_build_hero_crane_hook_block(crane_root)


func _strip_legacy_crane_hook_recursive(node: Node, parent_xform: Transform3D, clip_box: AABB) -> int:
	var total_stripped: int = 0
	var cur_xform: Transform3D = parent_xform
	if node is Node3D:
		cur_xform = parent_xform * (node as Node3D).transform

	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		var is_cable_mesh: bool = mi.name.to_lower().contains("cable")
		if not is_cable_mesh and mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				if sm != null and sm.resource_name.to_lower().contains("cable"):
					is_cable_mesh = true
					break
		if is_cable_mesh:
			mi.visible = false
		elif mi.mesh != null:
			var new_mesh: ArrayMesh = ArrayMesh.new()
			var sc: int = mi.mesh.get_surface_count()
			var modified: bool = false
			for si: int in range(sc):
				var arrays: Array = mi.mesh.surface_get_arrays(si)
				if arrays.is_empty():
					continue
				var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
				var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
				var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
				var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] as PackedInt32Array if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				var st: SurfaceTool = SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				var has_n: bool = norms.size() == verts.size()
				var has_uv: bool = uvs.size() == verts.size()
				var tri_count: int = indices.size() / 3 if not indices.is_empty() else verts.size() / 3
				var kept_tris: int = 0
				for ti: int in range(tri_count):
					var i0: int = indices[ti * 3] if not indices.is_empty() else ti * 3
					var i1: int = indices[ti * 3 + 1] if not indices.is_empty() else ti * 3 + 1
					var i2: int = indices[ti * 3 + 2] if not indices.is_empty() else ti * 3 + 2
					var c_crane: Vector3 = cur_xform * ((verts[i0] + verts[i1] + verts[i2]) / 3.0)
					if clip_box.has_point(c_crane):
						modified = true
						total_stripped += 1
						continue
					kept_tris += 1
					for idx: int in [i0, i1, i2]:
						if has_n:
							st.set_normal(norms[idx])
						if has_uv:
							st.set_uv(uvs[idx])
						st.add_vertex(verts[idx])
				if kept_tris > 0:
					if has_n and has_uv:
						st.generate_tangents()
					var surf_mat: Material = mi.get_surface_override_material(si)
					if surf_mat == null:
						surf_mat = mi.mesh.surface_get_material(si)
					st.commit(new_mesh)
					if surf_mat != null and new_mesh.get_surface_count() > 0:
						new_mesh.surface_set_material(new_mesh.get_surface_count() - 1, surf_mat)
			if modified:
				if new_mesh.get_surface_count() > 0:
					mi.mesh = new_mesh
					for si: int in range(new_mesh.get_surface_count()):
						mi.set_surface_override_material(si, null)
				else:
					mi.visible = false
	for child: Node in node.get_children():
		total_stripped += _strip_legacy_crane_hook_recursive(child, cur_xform, clip_box)
	return total_stripped


func _make_crane_chevron_material() -> StandardMaterial3D:
	var w: int = 512
	var h: int = 512
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var yellow_c: Color = Color("#c8931a")
	var black_c: Color = Color("#161817")
	var rust_c: Color = Color("#3d1c10")
	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var ux: float = float(x) / float(w - 1)
			var n: float = fposmod(sin(float(x) * 14.3 + float(y) * 79.1) * 41231.7, 1.0)
			var macro_n: float = 0.5 + 0.5 * sin(ux * TAU * 3.0 + sin(vy * TAU * 4.0) * 1.1)
			var diag: float = fposmod((ux + vy) * 4.5, 1.0)
			var col: Color = yellow_c if diag < 0.50 else black_c
			col = col * lerpf(0.84, 1.06, macro_n * 0.65 + n * 0.35)
			var border_d: float = minf(minf(ux, 1.0 - ux), minf(vy, 1.0 - vy))
			if border_d < 0.045:
				col = col.lerp(rust_c, 0.52)
			elif n > 0.92 and border_d < 0.14:
				col = col.lerp(rust_c, 0.58)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.roughness = 0.56
	mat.metallic = 0.24
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_owned_proc_mats.append(mat)
	return mat


func _make_braided_cable_material() -> StandardMaterial3D:
	var w: int = 256
	var h: int = 512
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var steel_hi: Color = Color("#8f989e")
	var steel_lo: Color = Color("#1f2326")
	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var ux: float = float(x) / float(w - 1)
			var helix: float = 0.5 + 0.5 * sin((ux * 6.0 + vy * 24.0) * TAU)
			var micro: float = 0.5 + 0.5 * sin((ux * 18.0 - vy * 8.0) * TAU)
			var shade: float = pow(clampf(helix, 0.0, 1.0), 1.4) * 0.80 + micro * 0.20
			img.set_pixel(x, y, steel_lo.lerp(steel_hi, shade))
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.uv1_scale = Vector3(1.0, 18.0, 1.0)
	mat.metallic = 0.86
	mat.roughness = 0.34
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_owned_proc_mats.append(mat)
	return mat


func _build_grooved_pulley_mesh(outer_r: float, groove_r: float, width: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw: float = width * 0.5
	var profile: Array[Vector2] = [
		Vector2(0.075, -hw),
		Vector2(outer_r, -hw),
		Vector2(outer_r, -hw * 0.72),
		Vector2(groove_r, -hw * 0.34),
		Vector2(groove_r, hw * 0.34),
		Vector2(outer_r, hw * 0.72),
		Vector2(outer_r, hw),
		Vector2(0.075, hw),
	]
	_st_add_lathe_profile(st, profile, 24, true)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_forged_c_hook_mesh() -> ArrayMesh:
	# Tapered heavy forged steel 125-ton C-hook swept along a realistic 16-station spine!
	var spine: Array[Vector3] = [
		Vector3(0.0, 0.0, 0.0),
		Vector3(0.0, -0.18, 0.0),
		Vector3(0.04, -0.34, 0.0),
		Vector3(0.15, -0.48, 0.0),
		Vector3(0.24, -0.64, 0.0),
		Vector3(0.25, -0.82, 0.0),
		Vector3(0.18, -0.99, 0.0),
		Vector3(0.04, -1.10, 0.0),
		Vector3(-0.14, -1.12, 0.0),
		Vector3(-0.30, -1.03, 0.0),
		Vector3(-0.40, -0.86, 0.0),
		Vector3(-0.41, -0.67, 0.0),
		Vector3(-0.33, -0.52, 0.0),
		Vector3(-0.26, -0.45, 0.0),
	]
	var radii: Array[float] = [
		0.078, 0.076, 0.078, 0.084, 0.092, 0.104, 0.116,
		0.122, 0.114, 0.096, 0.078, 0.062, 0.046, 0.026,
	]
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides: int = 14
	var rings: Array[Array] = []
	for i: int in range(spine.size()):
		var tang: Vector3
		if i == 0:
			tang = (spine[1] - spine[0]).normalized()
		elif i == spine.size() - 1:
			tang = (spine[i] - spine[i - 1]).normalized()
		else:
			tang = (spine[i + 1] - spine[i - 1]).normalized()
		var side_z: Vector3 = Vector3.BACK
		var nrm_xy: Vector3 = tang.cross(side_z).normalized()
		var r: float = radii[i]
		var ring: Array[Vector3] = []
		for si: int in range(sides):
			var a: float = TAU * float(si) / float(sides)
			# Forged trapezoidal/oval hook cross-section (wider in-plane, slightly flattened laterally)
			var p: Vector3 = spine[i] + nrm_xy * (cos(a) * r) + side_z * (sin(a) * r * 0.78)
			ring.append(p)
		rings.append(ring)

	for i: int in range(spine.size() - 1):
		var ra: Array = rings[i]
		var rb: Array = rings[i + 1]
		var seg_mid: Vector3 = (spine[i] + spine[i + 1]) * 0.5
		for si: int in range(sides):
			var ns: int = (si + 1) % sides
			var v0: Vector3 = ra[si] as Vector3
			var v1: Vector3 = ra[ns] as Vector3
			var v2: Vector3 = rb[ns] as Vector3
			var v3: Vector3 = rb[si] as Vector3
			var ref_n: Vector3 = (((v0 + v1 + v2 + v3) * 0.25) - seg_mid).normalized()
			_st_add_oriented_quad(st, v0, v1, v2, v3, ref_n)

	# Cap the forged bill tip
	var last_ring: Array = rings[spine.size() - 1]
	var tip_c: Vector3 = spine[spine.size() - 1] + Vector3(0.02, 0.02, 0.0)
	var tip_n: Vector3 = (spine[spine.size() - 1] - spine[spine.size() - 2]).normalized()
	for si: int in range(sides):
		var ns: int = (si + 1) % sides
		_st_add_oriented_tri(st, last_ring[si] as Vector3, last_ring[ns] as Vector3, tip_c, tip_n)

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_hero_crane_hook_block(crane_root: Node3D) -> void:
	var hb: Node3D = Node3D.new()
	hb.name = "HeroCraneHookBlock125T"
	hb.position = Vector3(1.50, -3.28, 0.0)
	crane_root.add_child(hb)

	var mat_chevron: StandardMaterial3D = _make_crane_chevron_material()
	var mat_braided: StandardMaterial3D = _make_braided_cable_material()

	# 1. Diagonal Hazard-Striped Heavy Steel Lower Cheek Plates (Front +Z & Rear -Z) Leaving Upper Grooved Sheaves OPEN & VISIBLE!
	for sz: float in [-0.175, 0.175]:
		var s_tag: String = "F" if sz > 0.0 else "R"
		_add_mesh_box(hb, "CheekChevronPlate_%s" % s_tag, Vector3(1.04, 0.44, 0.042), Vector3(0.0, -0.18, sz), mat_chevron)
		# Bolted dark-steel perimeter rim stiffeners framing the lower hazard cheek plate
		_add_mesh_box(hb, "CheekFrameTop_%s" % s_tag, Vector3(1.08, 0.055, 0.068), Vector3(0.0, 0.04, sz), _mat_dark_steel)
		_add_mesh_box(hb, "CheekFrameBot_%s" % s_tag, Vector3(1.08, 0.060, 0.068), Vector3(0.0, -0.40, sz), _mat_dark_steel)
		_add_mesh_box(hb, "CheekFrameL_%s" % s_tag, Vector3(0.060, 0.46, 0.068), Vector3(-0.52, -0.18, sz), _mat_dark_steel)
		_add_mesh_box(hb, "CheekFrameR_%s" % s_tag, Vector3(0.060, 0.46, 0.068), Vector3(0.52, -0.18, sz), _mat_dark_steel)

	# Center structural web + open side fairlead bars (keeps BOTH grooved cast-iron hoist pulleys prominently visible!)
	_add_mesh_box(hb, "SheaveCenterDivider", Vector3(0.055, 0.56, 0.34), Vector3(0.0, -0.06, 0.0), _mat_cast_iron)
	for side_x: float in [-0.52, 0.52]:
		_add_mesh_box(hb, "SheaveLowerGuard_%d" % int(side_x * 100.0), Vector3(0.055, 0.44, 0.36), Vector3(side_x, -0.18, 0.0), _mat_dark_steel)
		# Open upper safety guard bar flanking the exposed grooved pulley rims
		_add_mesh_cyl(hb, "SheaveUpperRail_%d" % int(side_x * 100.0), 0.018, 0.34, Vector3(side_x, 0.24, 0.0), _mat_hazard_yellow, Vector3(90.0, 0.0, 0.0), 10)

	# Flush Stamped Capacity Plate ("125 Т") on BOTH +Z and -Z faces (zero floating Label3D!)
	for sz: float in [-0.204, 0.204]:
		var s_tag: String = "F" if sz > 0.0 else "R"
		_add_mesh_box(hb, "CapacityPlate_%s" % s_tag, Vector3(0.32, 0.14, 0.014), Vector3(0.0, -0.18, sz), _mat_plaque)
		var lbl: Label3D = Label3D.new()
		lbl.name = "CapacityLabel_%s" % s_tag
		lbl.text = "125 Т"
		lbl.font = _get_cyrillic_font()
		lbl.font_size = 44
		lbl.pixel_size = 0.00145
		lbl.modulate = Color("#efe2c2")
		lbl.outline_size = 3
		lbl.outline_modulate = Color("#121413")
		lbl.shaded = true
		lbl.position = Vector3(0.0, -0.18, sz + (0.011 if sz > 0.0 else -0.011))
		lbl.rotation_degrees = Vector3(0.0, 0.0 if sz > 0.0 else 180.0, 0.0)
		hb.add_child(lbl)

	# 2. Dual Grooved Cast-Iron Hoist Pulleys (Sheaves) Protruding Cleanly Above Cheek Plates + Axle Pins & Bearing Caps!
	var pulley_mesh: ArrayMesh = _build_grooved_pulley_mesh(0.255, 0.205, 0.125)
	for px: float in [-0.26, 0.26]:
		var p_mi: MeshInstance3D = MeshInstance3D.new()
		p_mi.name = "GroovedHoistPulley_%d" % int(px * 100.0)
		p_mi.mesh = pulley_mesh
		p_mi.material_override = _mat_cast_iron
		p_mi.position = Vector3(px, 0.12, 0.0)
		p_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		hb.add_child(p_mi)
		# Heavy machined axle pin & outer bolted bearing retainer caps mounted cleanly on cheek plate upper bosses
		_add_mesh_cyl(hb, "PulleyAxlePin_%d" % int(px * 100.0), 0.068, 0.48, Vector3(px, 0.12, 0.0), _mat_dark_steel, Vector3(90.0, 0.0, 0.0), 16)
		for cap_z: float in [-0.225, 0.225]:
			_add_mesh_cyl(hb, "BearingCap_%d_%d" % [int(px * 100.0), int(cap_z * 100.0)], 0.092, 0.036, Vector3(px, 0.12, cap_z), _mat_brass, Vector3(90.0, 0.0, 0.0), 6)

	# 3. 4 Braided Steel Hoist Cables Aligned EXACTLY Into the Dual Grooved Pulley Tangents (Z = 0.0, X = ±0.26 ± 0.205)!
	var cable_top_y: float = 5.72
	var cable_bot_y: float = 0.12
	var cable_h: float = cable_top_y - cable_bot_y
	var cable_mid_y: float = (cable_top_y + cable_bot_y) * 0.5
	var cable_xs: Array[float] = [-0.465, -0.055, 0.055, 0.465]
	for ci: int in range(cable_xs.size()):
		var cx: float = cable_xs[ci]
		_add_mesh_cyl(hb, "BraidedHoistCable_%d" % ci, 0.022, cable_h, Vector3(cx, cable_mid_y, 0.0), mat_braided, Vector3.ZERO, 12)
		# Cast-iron fairlead rope guide collar right above pulley throat
		_add_mesh_cyl(hb, "CableGuideCollar_%d" % ci, 0.038, 0.055, Vector3(cx, 0.36, 0.0), _mat_cast_iron, Vector3.ZERO, 10)

	# 4. Lower Forged Steel Swivel Crosshead Trunnion + Thrust Bearing + Heavy Forged Steel C-Hook + Crimson Safety Latch!
	# Swivel angled 32° so the unmistakable forged C-hook silhouette & crimson latch read boldly from Shots 02, 03 & 04!
	_add_mesh_box(hb, "HookCrossheadTrunnion", Vector3(0.46, 0.15, 0.30), Vector3(0.0, -0.45, 0.0), _mat_cast_iron)
	_add_mesh_cyl(hb, "HookThrustBearingCollar", 0.135, 0.11, Vector3(0.0, -0.57, 0.0), _mat_brass, Vector3.ZERO, 16)
	_add_mesh_cyl(hb, "HookShankNut", 0.105, 0.06, Vector3(0.0, -0.65, 0.0), _mat_dark_steel, Vector3.ZERO, 6)

	var hook_swivel: Node3D = Node3D.new()
	hook_swivel.name = "HookSwivelAssembly"
	hook_swivel.position = Vector3(0.0, -0.64, 0.0)
	hook_swivel.rotation_degrees = Vector3(0.0, 32.0, 0.0)
	hb.add_child(hook_swivel)

	var hook_mi: MeshInstance3D = MeshInstance3D.new()
	hook_mi.name = "ForgedSteelCHook125T"
	hook_mi.mesh = _build_forged_c_hook_mesh()
	hook_mi.material_override = _mat_dark_steel
	hook_swivel.add_child(hook_mi)

	# Spring-loaded Crimson Safety Latch bar closing the C-hook throat
	_add_mesh_cyl(hook_swivel, "SafetyLatchPivotBoss", 0.026, 0.11, Vector3(-0.04, -0.20, 0.0), _mat_brass, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_box(hook_swivel, "SafetyLatchBar", Vector3(0.32, 0.036, 0.068), Vector3(-0.16, -0.33, 0.0), _mat_alarm_red, Vector3(0.0, 0.0, 42.0))

	# 16 Batched Brass Hex Bolts clamping the front & rear cheek plates
	var hb_bolts: Array[Transform3D] = []
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	for sz: float in [-0.208, 0.208]:
		for bx: float in [-0.46, -0.18, 0.18, 0.46]:
			for by: float in [-0.36, 0.00]:
				hb_bolts.append(Transform3D(rot_x90, Vector3(bx, by, sz)))
	_spawn_multimesh_cyls(hb, "HookBlockCheekBoltsMM", 0.018, 0.032, hb_bolts, _mat_brass, 6, false)


func _build_highbay_lamp_fixtures() -> void:
	var lamps: Node3D = Node3D.new()
	lamps.name = "HighBayCagedLamps"
	add_child(lamps)

	var hardware_mesh: ArrayMesh = _build_rsp_hardware_mesh()
	var bell_mesh: ArrayMesh = _build_rsp_bell_reflector_mesh()
	bell_mesh.surface_set_material(0, _mat_rsp_aluminum_ext)
	bell_mesh.surface_set_material(1, _mat_rsp_aluminum_int)
	var globe_mesh: ArrayMesh = _build_rsp_globe_mesh()
	var cage_mesh: ArrayMesh = _build_rsp_wire_cage_mesh()

	var dead_globe_mat: StandardMaterial3D = StandardMaterial3D.new()
	dead_globe_mat.albedo_color = Color("#15181a")
	dead_globe_mat.emission_enabled = false
	dead_globe_mat.roughness = 0.90
	_owned_proc_mats.append(dead_globe_mat)

	# 10 Soviet РСП industrial bell reflectors suspended from 5 roof truss bottom chords (skips Z = 5.0 crane bay)
	var truss_z_rows: Array[float] = [19.0, 12.0, -2.0, -16.0, -23.0]
	var x_cols: Array[float] = [-4.8, 4.8]
	var fixture_idx: int = 0
	var all_xforms: Array[Transform3D] = []
	var lit_globe_xforms: Array[Transform3D] = []
	var dead_globe_xforms: Array[Transform3D] = []
	var dead_indices: Array[int] = [0, 3, 9]

	for lz: float in truss_z_rows:
		for lx: float in x_cols:
			var fpos: Vector3 = Vector3(lx, 12.04, lz)
			var fxf: Transform3D = Transform3D(Basis.IDENTITY, fpos)
			all_xforms.append(fxf)

			if fixture_idx == 7:
				var fixture: Node3D = Node3D.new()
				fixture.name = "RSPHighBay_%02d" % fixture_idx
				fixture.position = fpos
				lamps.add_child(fixture)

				var globe_mi: MeshInstance3D = MeshInstance3D.new()
				globe_mi.name = "FrostedGlobe"
				globe_mi.mesh = globe_mesh
				globe_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				globe_mi.material_override = _mat_rsp_globe.duplicate() as StandardMaterial3D
				_flickering_lamp_bulb = globe_mi
				fixture.add_child(globe_mi)
			elif fixture_idx in dead_indices:
				dead_globe_xforms.append(fxf)
			else:
				lit_globe_xforms.append(fxf)

			_highbay_lamp_positions.append(Vector3(lx, 12.04 - 1.28, lz))
			fixture_idx += 1

	_spawn_multimesh_mesh(lamps, "HighBayHardwareMM", hardware_mesh, all_xforms, _mat_cast_iron, false)
	_spawn_multimesh_mesh(lamps, "HighBayBellMM", bell_mesh, all_xforms, null, false)
	_spawn_multimesh_mesh(lamps, "HighBayCageMM", cage_mesh, all_xforms, _mat_dark_steel, false)
	if not lit_globe_xforms.is_empty():
		_spawn_multimesh_mesh(lamps, "HighBayLitGlobesMM", globe_mesh, lit_globe_xforms, _mat_rsp_globe, false)
	if not dead_globe_xforms.is_empty():
		_spawn_multimesh_mesh(lamps, "HighBayDeadGlobesMM", globe_mesh, dead_globe_xforms, dead_globe_mat, false)


func _build_catwalk_fluorescent_fixtures() -> void:
	# 3 Soviet Industrial Caged Mercury-Green Fluorescent Tube Fixtures (ЛСП-2х40) mounted beneath side catwalks!
	# Provides sickly mercury-green (#99bba8) color-temperature contrast against warm sodium-amber & surgical crimson.
	var fl_root: Node3D = Node3D.new()
	fl_root.name = "CatwalkCagedFluorescents"
	add_child(fl_root)

	# [world_pos, aim_offset, is_flickering]
	var specs: Array[Array] = [
		[Vector3(-9.92, CATWALK_Y - 0.24, 15.2), Vector3(3.2, -3.8, -0.5), false],
		[Vector3(-9.92, CATWALK_Y - 0.24, 3.5), Vector3(3.6, -3.8, -0.4), true],
		[Vector3(9.92, CATWALK_Y - 0.24, -4.5), Vector3(-3.2, -3.8, 0.2), true],
	]

	for fi: int in range(specs.size()):
		var fpos: Vector3 = specs[fi][0] as Vector3
		var aim_off: Vector3 = specs[fi][1] as Vector3
		var flickers: bool = bool(specs[fi][2])

		var unit: Node3D = Node3D.new()
		unit.name = "CatwalkFluorescentLSP_%d" % fi
		unit.position = fpos
		fl_root.add_child(unit)

		# Bolted steel reflector trough + twin cast-iron end caps (self-shadow OFF so light exits housing cleanly)
		var trough_mi: MeshInstance3D = _add_mesh_box(unit, "ReflectorTrough", Vector3(0.24, 0.055, 1.34), Vector3(0.0, 0.04, 0.0), _mat_olive_steel)
		trough_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for ez: float in [-0.67, 0.67]:
			var endcap_mi: MeshInstance3D = _add_mesh_box(unit, "EndCap_%d" % int(ez * 100.0), Vector3(0.26, 0.095, 0.045), Vector3(0.0, 0.015, ez), _mat_cast_iron)
			endcap_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		# Twin mercury-green frosted fluorescent glass tubes (individual Shader/StandardMaterial3D for live flicker!)
		var tube_mat: StandardMaterial3D = StandardMaterial3D.new()
		tube_mat.albedo_color = Color("#b2d8c2")
		tube_mat.roughness = 0.28
		tube_mat.emission_enabled = true
		tube_mat.emission = Color("#92c4a8")
		tube_mat.emission_energy_multiplier = 2.6

		var tube_meshes: Array[MeshInstance3D] = []
		for tx: float in [-0.048, 0.048]:
			var t_mi: MeshInstance3D = _add_mesh_cyl(unit, "FluorescentTube_%d" % int(tx * 1000.0), 0.019, 1.24, Vector3(tx, -0.015, 0.0), tube_mat, Vector3(90.0, 0.0, 0.0), 12)
			t_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			tube_meshes.append(t_mi)

		# Protective dark-steel wire guard ribs beneath the fluorescent tubes
		for rib_z: float in [-0.45, -0.15, 0.15, 0.45]:
			var rib_mi: MeshInstance3D = _add_mesh_box(unit, "GuardRib_%d" % int(rib_z * 100.0), Vector3(0.25, 0.012, 0.012), Vector3(0.0, -0.055, rib_z), _mat_dark_steel)
			rib_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for bar_x: float in [-0.10, 0.0, 0.10]:
			var bar_mi: MeshInstance3D = _add_mesh_box(unit, "GuardBar_%d" % int(bar_x * 100.0), Vector3(0.010, 0.010, 1.28), Vector3(bar_x, -0.055, 0.0), _mat_dark_steel)
			bar_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		_catwalk_fluorescents.append({
			"pos": fpos + Vector3(0.0, -0.08, 0.0),
			"target": fpos + aim_off,
			"flickers": flickers,
			"mat": tube_mat,
			"phase": float(fi) * 2.71,
		})


func _build_catwalk_sconce_gooseneck_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array[Vector3] = []
	var steps: int = 12
	for i: int in range(steps + 1):
		var t: float = float(i) / float(steps)
		var pz: float = lerpf(0.04, 0.38, t)
		var py: float = sin(t * PI) * 0.10 + t * 0.02
		pts.append(Vector3(0.0, py, pz))
	_st_add_swept_tube(st, pts, 0.016, 10, false)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_catwalk_sconce_shade_mesh() -> ArrayMesh:
	# Surface 0: Exterior olive enamel; Surface 1: Interior reflective spun aluminum
	var st_ext: SurfaceTool = SurfaceTool.new()
	st_ext.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ext_profile: Array[Vector2] = [
		Vector2(0.036, 0.0),
		Vector2(0.056, -0.020),
		Vector2(0.118, -0.068),
		Vector2(0.155, -0.105),
		Vector2(0.148, -0.110),
	]
	_st_add_lathe_profile(st_ext, ext_profile, 20, true)
	st_ext.generate_normals()
	st_ext.generate_tangents()
	var mesh: ArrayMesh = st_ext.commit()

	var st_int: SurfaceTool = SurfaceTool.new()
	st_int.begin(Mesh.PRIMITIVE_TRIANGLES)
	var int_profile: Array[Vector2] = [
		Vector2(0.032, -0.005),
		Vector2(0.052, -0.024),
		Vector2(0.112, -0.072),
		Vector2(0.148, -0.110),
	]
	_st_add_lathe_profile(st_int, int_profile, 20, false)
	st_int.generate_normals()
	st_int.generate_tangents()
	var int_mesh: ArrayMesh = st_int.commit()
	if int_mesh.get_surface_count() > 0:
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, int_mesh.surface_get_arrays(0))
	return mesh


func _build_catwalk_sconce_cage_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ri: int in range(4):
		var ang: float = TAU * float(ri) / 4.0 + PI * 0.25
		var ca: float = cos(ang)
		var sa: float = sin(ang)
		var rib_pts: Array[Vector3] = [
			Vector3(ca * 0.082, -0.068, sa * 0.082),
			Vector3(ca * 0.084, -0.145, sa * 0.084),
			Vector3(ca * 0.062, -0.198, sa * 0.062),
			Vector3(ca * 0.020, -0.222, sa * 0.020),
		]
		_st_add_swept_tube(st, rib_pts, 0.0045, 6, false)

	var ring_pts: Array[Vector3] = []
	for si: int in range(16):
		var ang: float = TAU * float(si) / 16.0
		ring_pts.append(Vector3(cos(ang) * 0.078, -0.172, sin(ang) * 0.078))
	_st_add_swept_tube(st, ring_pts, 0.0045, 6, true)

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_catwalk_overhead_sconces() -> void:
	var sconce_root: Node3D = Node3D.new()
	sconce_root.name = "CatwalkOverheadWarmSconces"
	add_child(sconce_root)

	var mat_bulb_lit: StandardMaterial3D = StandardMaterial3D.new()
	mat_bulb_lit.albedo_color = Color("#ffcf91")
	mat_bulb_lit.roughness = 0.30
	mat_bulb_lit.emission_enabled = true
	mat_bulb_lit.emission = Color("#ffba66")
	mat_bulb_lit.emission_energy_multiplier = 2.65
	_owned_proc_mats.append(mat_bulb_lit)

	var mat_bulb_dead: StandardMaterial3D = StandardMaterial3D.new()
	mat_bulb_dead.albedo_color = Color("#24201c")
	mat_bulb_dead.roughness = 0.58
	mat_bulb_dead.emission_enabled = false
	_owned_proc_mats.append(mat_bulb_dead)

	var gooseneck_mesh: ArrayMesh = _build_catwalk_sconce_gooseneck_mesh()
	var shade_mesh: ArrayMesh = _build_catwalk_sconce_shade_mesh()
	shade_mesh.surface_set_material(0, _mat_olive_steel)
	shade_mesh.surface_set_material(1, _mat_rsp_aluminum_int)
	var cage_mesh: ArrayMesh = _build_catwalk_sconce_cage_mesh()
	var bulb_mesh: CapsuleMesh = CapsuleMesh.new()
	bulb_mesh.radius = 0.060
	bulb_mesh.height = 0.165
	bulb_mesh.radial_segments = 14
	bulb_mesh.rings = 6

	var sconce_specs: Array[Array] = []
	# West wall (X = -12.00, rot_y = +90 so local +Z faces +X)
	for wz: float in [15.5, 8.5, 1.5, -5.5, -12.5, -19.5]:
		sconce_specs.append([Vector3(-HALL_HALF_W, 6.02, wz), 90.0, not is_equal_approx(wz, 1.5)])
	# East wall (X = +12.00, rot_y = -90 so local +Z faces -X)
	for ez: float in [15.5, 8.5, 1.5, -5.5, -12.5, -19.5]:
		sconce_specs.append([Vector3(HALL_HALF_W, 6.02, ez), -90.0, not is_equal_approx(ez, -5.5)])
	# North wall (Z = -30.00, rot_y = 0 so local +Z faces +Z, clear of North banner)
	for nx: float in [-7.0, 7.0]:
		sconce_specs.append([Vector3(nx, 6.02, HALL_Z_NORTH), 0.0, true])
	# South wall (Z = +25.725, rot_y = 180 so local +Z faces -Z, above South mezzanine)
	for sx: float in [-6.5, 6.5]:
		sconce_specs.append([Vector3(sx, 6.02, HALL_Z_SOUTH - 0.275), 180.0, true])

	var bolt_xf: Array[Transform3D] = []
	var bolt_rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	var arm_xf: Array[Transform3D] = []
	var head_xf: Array[Transform3D] = []
	var lit_bulb_xf: Array[Transform3D] = []
	var dead_bulb_xf: Array[Transform3D] = []
	var head_local_xf: Transform3D = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-18.0)), Vector3(0.0, 0.02, 0.38))
	var bulb_local_xf: Transform3D = Transform3D(Basis.IDENTITY, Vector3(0.0, -0.130, 0.0))

	for si: int in range(sconce_specs.size()):
		var spos: Vector3 = sconce_specs[si][0] as Vector3
		var rot_y: float = float(sconce_specs[si][1])
		var is_lit: bool = bool(sconce_specs[si][2])

		var unit: Node3D = Node3D.new()
		unit.name = "CatwalkWarmSconce_%02d" % si
		unit.position = spos
		unit.rotation_degrees = Vector3(0.0, rot_y, 0.0)
		sconce_root.add_child(unit)

		# Flush cast-iron backing plate + junction box + grounded vertical conduit down to catwalk level (Y = 4.35m)
		var bp: MeshInstance3D = _add_mesh_box(unit, "BackingPlate", Vector3(0.16, 0.22, 0.024), Vector3(0.0, 0.0, 0.012), _mat_cast_iron)
		bp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var jb: MeshInstance3D = _add_mesh_box(unit, "JunctionBox", Vector3(0.095, 0.095, 0.064), Vector3(0.0, 0.0, 0.044), _mat_cast_iron)
		jb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var wc: MeshInstance3D = _add_mesh_cyl(unit, "WallConduit", 0.014, 1.62, Vector3(0.0, -0.86, 0.024), _mat_galvanized_duct, Vector3.ZERO, 8)
		wc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cf: MeshInstance3D = _add_mesh_box(unit, "ConduitFlange", Vector3(0.075, 0.075, 0.036), Vector3(0.0, -1.67, 0.018), _mat_cast_iron)
		cf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cca: MeshInstance3D = _add_mesh_box(unit, "ConduitClampA", Vector3(0.052, 0.028, 0.036), Vector3(0.0, -0.55, 0.022), _mat_dark_steel)
		cca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ccb: MeshInstance3D = _add_mesh_box(unit, "ConduitClampB", Vector3(0.052, 0.028, 0.036), Vector3(0.0, -1.18, 0.022), _mat_dark_steel)
		ccb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		for bx: float in [-0.058, 0.058]:
			for by: float in [-0.088, 0.088]:
				var local_bolt_xf: Transform3D = Transform3D(bolt_rot_x90, Vector3(bx, by, 0.026))
				bolt_xf.append(unit.transform * local_bolt_xf)

		arm_xf.append(unit.transform)
		var world_head_xf: Transform3D = unit.transform * head_local_xf
		head_xf.append(world_head_xf)
		if is_lit:
			lit_bulb_xf.append(world_head_xf * bulb_local_xf)
		else:
			dead_bulb_xf.append(world_head_xf * bulb_local_xf)

		var head: Node3D = Node3D.new()
		head.name = "LampHead"
		head.transform = head_local_xf
		unit.add_child(head)

		var sock_mi: MeshInstance3D = _add_mesh_cyl(head, "SocketNeck", 0.032, 0.065, Vector3(0.0, 0.024, 0.0), _mat_cast_iron, Vector3.ZERO, 12)
		sock_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		var light_world_pos: Vector3 = unit.transform * Vector3(0.0, -0.18, 0.48)
		var target_world_pos: Vector3 = unit.transform * Vector3(0.0, -1.72, 1.50)
		_catwalk_overhead_sconces.append({
			"pos": light_world_pos,
			"target": target_world_pos,
			"lit": is_lit,
			"mat": mat_bulb_lit if is_lit else mat_bulb_dead,
		})

	_spawn_multimesh_mesh(sconce_root, "CatwalkSconceArmsMM", gooseneck_mesh, arm_xf, _mat_dark_steel, false)
	_spawn_multimesh_mesh(sconce_root, "CatwalkSconceShadesMM", shade_mesh, head_xf, null, false)
	_spawn_multimesh_mesh(sconce_root, "CatwalkSconceCagesMM", cage_mesh, head_xf, _mat_dark_steel, false)
	if not lit_bulb_xf.is_empty():
		_spawn_multimesh_mesh(sconce_root, "CatwalkSconceLitBulbsMM", bulb_mesh, lit_bulb_xf, mat_bulb_lit, false)
	if not dead_bulb_xf.is_empty():
		_spawn_multimesh_mesh(sconce_root, "CatwalkSconceDeadBulbsMM", bulb_mesh, dead_bulb_xf, mat_bulb_dead, false)
	_spawn_multimesh_cyls(sconce_root, "CatwalkSconceBoltsMM", 0.011, 0.018, bolt_xf, _mat_brass, 6, false)


func _st_add_oriented_tri(
	st: SurfaceTool,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	ref_normal: Vector3,
	uv_a: Vector2 = Vector2.ZERO,
	uv_b: Vector2 = Vector2.ONE,
	uv_c: Vector2 = Vector2(1.0, 0.0)
) -> void:
	var n: Vector3 = (c - a).cross(b - a)
	if n.dot(ref_normal) >= 0.0:
		st.set_uv(uv_a)
		st.add_vertex(a)
		st.set_uv(uv_b)
		st.add_vertex(b)
		st.set_uv(uv_c)
		st.add_vertex(c)
	else:
		st.set_uv(uv_a)
		st.add_vertex(a)
		st.set_uv(uv_c)
		st.add_vertex(c)
		st.set_uv(uv_b)
		st.add_vertex(b)


func _st_add_oriented_quad(
	st: SurfaceTool,
	v0: Vector3,
	v1: Vector3,
	v2: Vector3,
	v3: Vector3,
	ref_normal: Vector3,
	u0: float = 0.0,
	v_uv0: float = 0.0,
	u1: float = 1.0,
	v_uv1: float = 1.0
) -> void:
	_st_add_oriented_tri(st, v0, v2, v1, ref_normal, Vector2(u0, v_uv0), Vector2(u1, v_uv1), Vector2(u1, v_uv0))
	_st_add_oriented_tri(st, v0, v3, v2, ref_normal, Vector2(u0, v_uv0), Vector2(u0, v_uv1), Vector2(u1, v_uv1))


func _st_add_box(st: SurfaceTool, center: Vector3, size: Vector3) -> void:
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var c000: Vector3 = center + Vector3(-hx, -hy, -hz)
	var c100: Vector3 = center + Vector3(hx, -hy, -hz)
	var c110: Vector3 = center + Vector3(hx, hy, -hz)
	var c010: Vector3 = center + Vector3(-hx, hy, -hz)
	var c001: Vector3 = center + Vector3(-hx, -hy, hz)
	var c101: Vector3 = center + Vector3(hx, -hy, hz)
	var c111: Vector3 = center + Vector3(hx, hy, hz)
	var c011: Vector3 = center + Vector3(-hx, hy, hz)
	_st_add_oriented_quad(st, c001, c101, c111, c011, Vector3.BACK)
	_st_add_oriented_quad(st, c100, c000, c010, c110, Vector3.FORWARD)
	_st_add_oriented_quad(st, c101, c100, c110, c111, Vector3.RIGHT)
	_st_add_oriented_quad(st, c000, c001, c011, c010, Vector3.LEFT)
	_st_add_oriented_quad(st, c011, c111, c110, c010, Vector3.UP)
	_st_add_oriented_quad(st, c000, c100, c101, c001, Vector3.DOWN)


func _st_add_lathe_profile(
	st: SurfaceTool,
	profile: Array[Vector2],
	segments: int,
	outward: bool
) -> void:
	for pi: int in range(profile.size() - 1):
		var r0: float = profile[pi].x
		var y0: float = profile[pi].y
		var r1: float = profile[pi + 1].x
		var y1: float = profile[pi + 1].y
		var is_flat: bool = absf(y1 - y0) < 0.0005
		for si: int in range(segments):
			var a0: float = TAU * float(si) / float(segments)
			var a1: float = TAU * float(si + 1) / float(segments)
			var a_mid: float = (a0 + a1) * 0.5
			var p00: Vector3 = Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var p10: Vector3 = Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var p11: Vector3 = Vector3(cos(a1) * r1, y1, sin(a1) * r1)
			var p01: Vector3 = Vector3(cos(a0) * r1, y1, sin(a0) * r1)
			var ref_n: Vector3
			if is_flat:
				var flat_up: float = 1.0 if r1 > r0 else -1.0
				ref_n = Vector3(0.0, flat_up if outward else -flat_up, 0.0)
			else:
				var rad_n: Vector3 = Vector3(cos(a_mid), 0.0, sin(a_mid))
				ref_n = rad_n if outward else -rad_n
			var u0: float = float(si) / float(segments)
			var u1: float = float(si + 1) / float(segments)
			var v0_uv: float = float(pi) / float(profile.size() - 1)
			var v1_uv: float = float(pi + 1) / float(profile.size() - 1)
			_st_add_oriented_quad(st, p00, p10, p11, p01, ref_n, u0, v0_uv, u1, v1_uv)


func _st_add_swept_tube(
	st: SurfaceTool,
	pts: Array[Vector3],
	radius: float,
	sides: int,
	closed_loop: bool
) -> void:
	var count: int = pts.size()
	if count < 2:
		return
	var rings: Array[Array] = []
	for i: int in range(count):
		var tangent: Vector3
		if closed_loop:
			var prev_p: Vector3 = pts[(i - 1 + count) % count]
			var next_p: Vector3 = pts[(i + 1) % count]
			tangent = (next_p - prev_p).normalized()
		else:
			if i == 0:
				tangent = (pts[1] - pts[0]).normalized()
			elif i == count - 1:
				tangent = (pts[count - 1] - pts[count - 2]).normalized()
			else:
				tangent = (pts[i + 1] - pts[i - 1]).normalized()
		var up_ref: Vector3 = Vector3.UP if absf(tangent.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
		var binormal: Vector3 = tangent.cross(up_ref).normalized()
		var normal: Vector3 = binormal.cross(tangent).normalized()
		var ring: Array[Vector3] = []
		for si: int in range(sides):
			var ang: float = TAU * float(si) / float(sides)
			var offset: Vector3 = (normal * cos(ang) + binormal * sin(ang)) * radius
			ring.append(pts[i] + offset)
		rings.append(ring)

	var seg_limit: int = count if closed_loop else (count - 1)
	for i: int in range(seg_limit):
		var next_i: int = (i + 1) % count
		var r_a: Array = rings[i]
		var r_b: Array = rings[next_i]
		var seg_mid: Vector3 = (pts[i] + pts[next_i]) * 0.5
		for si: int in range(sides):
			var ns: int = (si + 1) % sides
			var v0: Vector3 = r_a[si] as Vector3
			var v1: Vector3 = r_a[ns] as Vector3
			var v2: Vector3 = r_b[ns] as Vector3
			var v3: Vector3 = r_b[si] as Vector3
			var ref_n: Vector3 = (((v0 + v1 + v2 + v3) * 0.25) - seg_mid).normalized()
			_st_add_oriented_quad(st, v0, v1, v2, v3, ref_n)


func _build_rsp_hardware_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Bolted truss hanger clamp straddling TrussBotChord (Y = 0.0..0.22 local, Z = 0.28 wide)
	_st_add_box(st, Vector3(0.0, -0.014, 0.0), Vector3(0.22, 0.028, 0.38))
	_st_add_box(st, Vector3(0.0, 0.236, 0.0), Vector3(0.22, 0.026, 0.36))
	_st_add_box(st, Vector3(0.0, 0.11, -0.165), Vector3(0.18, 0.24, 0.032))
	_st_add_box(st, Vector3(0.0, 0.11, 0.165), Vector3(0.18, 0.24, 0.032))
	for bx: float in [-0.075, 0.075]:
		for bz: float in [-0.155, 0.155]:
			_st_add_box(st, Vector3(bx, -0.036, bz), Vector3(0.028, 0.022, 0.028))
			_st_add_box(st, Vector3(bx, 0.258, bz), Vector3(0.028, 0.022, 0.028))

	# Steel conduit drop rod + top/bottom locknut couplers (Y = -0.03..-0.44)
	var conduit_profile: Array[Vector2] = [
		Vector2(0.048, -0.028),
		Vector2(0.048, -0.068),
		Vector2(0.022, -0.072),
		Vector2(0.022, -0.390),
		Vector2(0.048, -0.395),
		Vector2(0.048, -0.440),
	]
	_st_add_lathe_profile(st, conduit_profile, 12, true)

	# Ribbed cast-iron ballast drum + neck flange (Y = -0.44..-0.76)
	var drum_profile: Array[Vector2] = [
		Vector2(0.048, -0.440),
		Vector2(0.110, -0.460),
		Vector2(0.145, -0.500),
		Vector2(0.145, -0.700),
		Vector2(0.165, -0.715),
		Vector2(0.165, -0.755),
		Vector2(0.135, -0.755),
	]
	_st_add_lathe_profile(st, drum_profile, 16, true)

	# 8 Radial cooling fins around cast-iron ballast drum
	for fi: int in range(8):
		var ang: float = TAU * float(fi) / 8.0
		var fin_r: float = 0.150
		var fx: float = cos(ang) * fin_r
		var fz: float = sin(ang) * fin_r
		var ca: float = cos(ang)
		var sa: float = sin(ang)
		var half_t: float = 0.009
		var half_d: float = 0.022
		var dir_r: Vector3 = Vector3(ca, 0.0, sa)
		var dir_t: Vector3 = Vector3(-sa, 0.0, ca)
		var fin_c: Vector3 = Vector3(fx, -0.605, fz)
		var p_in_l: Vector3 = fin_c - dir_r * half_d - dir_t * half_t
		var p_out_l: Vector3 = fin_c + dir_r * half_d - dir_t * half_t
		var p_out_r: Vector3 = fin_c + dir_r * half_d + dir_t * half_t
		var p_in_r: Vector3 = fin_c - dir_r * half_d + dir_t * half_t
		var dy: Vector3 = Vector3(0.0, 0.095, 0.0)
		_st_add_oriented_quad(st, p_in_l - dy, p_out_l - dy, p_out_l + dy, p_in_l + dy, -dir_t)
		_st_add_oriented_quad(st, p_out_r - dy, p_in_r - dy, p_in_r + dy, p_out_r + dy, dir_t)
		_st_add_oriented_quad(st, p_out_l - dy, p_out_r - dy, p_out_r + dy, p_out_l + dy, dir_r)
		_st_add_oriented_quad(st, p_in_l + dy, p_out_l + dy, p_out_r + dy, p_in_r + dy, Vector3.UP)
		_st_add_oriented_quad(st, p_in_r - dy, p_out_r - dy, p_out_l - dy, p_in_l - dy, Vector3.DOWN)

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_rsp_bell_reflector_mesh() -> ArrayMesh:
	# Surface 0: Exterior matte weathered aluminum bell; Surface 1: Interior reflective spun aluminum cone
	var st_ext: SurfaceTool = SurfaceTool.new()
	st_ext.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ext_profile: Array[Vector2] = [
		Vector2(0.155, -0.750),
		Vector2(0.185, -0.785),
		Vector2(0.225, -0.835),
		Vector2(0.285, -0.920),
		Vector2(0.355, -1.020),
		Vector2(0.412, -1.115),
		Vector2(0.432, -1.158),
		Vector2(0.422, -1.175),
	]
	_st_add_lathe_profile(st_ext, ext_profile, 24, true)
	st_ext.generate_normals()
	st_ext.generate_tangents()
	var mesh: ArrayMesh = st_ext.commit()

	var st_int: SurfaceTool = SurfaceTool.new()
	st_int.begin(Mesh.PRIMITIVE_TRIANGLES)
	var int_profile: Array[Vector2] = [
		Vector2(0.145, -0.755),
		Vector2(0.175, -0.790),
		Vector2(0.214, -0.840),
		Vector2(0.274, -0.925),
		Vector2(0.344, -1.025),
		Vector2(0.400, -1.120),
		Vector2(0.415, -1.160),
		Vector2(0.422, -1.175),
	]
	_st_add_lathe_profile(st_int, int_profile, 24, false)
	st_int.generate_normals()
	st_int.generate_tangents()
	var int_mesh: ArrayMesh = st_int.commit()
	if int_mesh.get_surface_count() > 0:
		var arrays: Array = int_mesh.surface_get_arrays(0)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _build_rsp_globe_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var globe_profile: Array[Vector2] = [
		Vector2(0.068, -0.880),
		Vector2(0.105, -0.925),
		Vector2(0.138, -1.000),
		Vector2(0.144, -1.080),
		Vector2(0.126, -1.155),
		Vector2(0.088, -1.210),
		Vector2(0.038, -1.238),
		Vector2(0.002, -1.245),
	]
	_st_add_lathe_profile(st, globe_profile, 18, true)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_rsp_wire_cage_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# 6 Welded steel guard ribs curving under the bell rim and frosted globe
	for ri: int in range(6):
		var ang: float = TAU * float(ri) / 6.0
		var ca: float = cos(ang)
		var sa: float = sin(ang)
		var rib_pts: Array[Vector3] = [
			Vector3(ca * 0.418, -1.160, sa * 0.418),
			Vector3(ca * 0.390, -1.225, sa * 0.390),
			Vector3(ca * 0.325, -1.285, sa * 0.325),
			Vector3(ca * 0.220, -1.335, sa * 0.220),
			Vector3(ca * 0.082, -1.358, sa * 0.082),
		]
		_st_add_swept_tube(st, rib_pts, 0.0065, 6, false)

	# Mid guard ring, bottom guard ring, and center hub ring
	var ring_specs: Array[Array] = [
		[0.348, -1.265],
		[0.220, -1.335],
		[0.082, -1.358],
	]
	for spec: Array in ring_specs:
		var rr: float = float(spec[0])
		var ry: float = float(spec[1])
		var ring_pts: Array[Vector3] = []
		for si: int in range(18):
			var ang: float = TAU * float(si) / 18.0
			ring_pts.append(Vector3(cos(ang) * rr, ry, sin(ang) * rr))
		_st_add_swept_tube(st, ring_pts, 0.0065, 6, true)

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _apply_pbr_overrides_recursive(node: Node, is_bulkhead: bool = false) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var sc: int = mi.mesh.get_surface_count()
			for si: int in range(sc):
				var surf_mat: Material = mi.mesh.surface_get_material(si)
				if surf_mat != null:
					var mname: String = surf_mat.resource_name.to_lower()
					var override_mat: Material = _resolve_pbr_slot(mname, is_bulkhead)
					if override_mat != null:
						mi.set_surface_override_material(si, override_mat)
	for child: Node in node.get_children():
		_apply_pbr_overrides_recursive(child, is_bulkhead)


func _resolve_pbr_slot(mat_name: String, is_bulkhead: bool = false) -> Material:
	if mat_name.contains("concretewall"):
		return _mat_concrete_wall
	if mat_name.contains("concreteplinth"):
		return _mat_concrete_pilaster_plinth if _mat_concrete_pilaster_plinth != null else _mat_concrete_plinth
	if mat_name.contains("sovietolive") or mat_name.contains("soviet_olive"):
		return _mat_blast_door_armor if is_bulkhead else _mat_olive_steel
	if mat_name.contains("slatemachinery"):
		return _mat_catwalk_rail_dark
	if mat_name.contains("forgedsteel") or mat_name.contains("dark_steel"):
		return _mat_doorframe_iron if is_bulkhead else _mat_dark_steel
	if mat_name.contains("castiron") or mat_name.contains("cast_iron"):
		return _mat_doorframe_iron if is_bulkhead else _mat_cast_iron
	if mat_name.contains("galvanized"):
		return _mat_galvanized_duct
	if mat_name.contains("bakelite"):
		return _mat_bakelite
	if mat_name.contains("alarmred") or mat_name.contains("alarm_red"):
		return _mat_alarm_red
	if mat_name.contains("hazardyellow") or mat_name.contains("hazard_yellow") or mat_name.contains("crane_yellow"):
		return _mat_door_chevron if is_bulkhead else _mat_hazard_yellow
	if mat_name.contains("brass"):
		return _mat_brass
	if mat_name.contains("rubber"):
		return _mat_rubber
	if mat_name.contains("plaque"):
		return _mat_plaque
	if mat_name.contains("cable"):
		return _mat_foil_pipe
	if mat_name.contains("cab_glass"):
		return _mat_cab_glass
	if mat_name.contains("glass"):
		return _mat_frosted_glass
	if mat_name.contains("amberlens") or mat_name.contains("greenlens") or mat_name.contains("ceramic") or mat_name.contains("copper") or mat_name.contains("chrome"):
		return null
	return _mat_doorframe_iron if is_bulkhead else _mat_dark_steel


func _spawn_glb_multimesh(
	parent: Node3D,
	base_name: String,
	packed: PackedScene,
	xforms: Array[Transform3D],
	allow_shadows: bool = true
) -> void:
	if packed == null or xforms.is_empty():
		return
	var proto: Node3D = packed.instantiate() as Node3D
	if proto == null:
		return
	var entries: Array[Dictionary] = []
	var stack: Array[Array] = [[proto, Transform3D.IDENTITY]]
	while not stack.is_empty():
		var item: Array = stack.pop_back() as Array
		var cur: Node = item[0] as Node
		var xf_acc: Transform3D = item[1] as Transform3D
		var cur_xf: Transform3D = xf_acc * (cur as Node3D).transform if (cur is Node3D and cur != proto) else xf_acc
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			if mi.mesh != null and mi.mesh.get_surface_count() > 0:
				var surf_mat: Material = mi.get_surface_override_material(0)
				if surf_mat == null:
					surf_mat = mi.mesh.surface_get_material(0)
				var resolved: Material = surf_mat
				if surf_mat != null:
					var mname: String = surf_mat.resource_name.to_lower()
					var ov: Material = _resolve_pbr_slot(mname, false)
					if ov != null:
						resolved = ov
				var lname: String = mi.name.to_lower()
				var skip_shadow: bool = lname.contains("bolt") or lname.contains("lens") or lname.contains("rivet") or lname.contains("brass") or lname.contains("bakelite") or lname.contains("galvanized") or lname.contains("amber") or lname.contains("green") or lname.contains("hazard")
				entries.append({
					"name": mi.name,
					"mesh": mi.mesh,
					"mat": resolved,
					"local_xf": cur_xf,
					"is_small": lname.contains("bolt") or lname.contains("lens") or lname.contains("rivet") or lname.contains("brass") or lname.contains("bakelite"),
					"no_shadow": skip_shadow,
				})
		for ch: Node in cur.get_children():
			stack.append([ch, cur_xf])

	for ei: int in range(entries.size()):
		var ed: Dictionary = entries[ei]
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.name = "%s_%s_MM_%d" % [base_name, str(ed["name"]), ei]
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = ed["mesh"] as Mesh
		mm.instance_count = xforms.size()
		var lxf: Transform3D = ed["local_xf"] as Transform3D
		for xi: int in range(xforms.size()):
			mm.set_instance_transform(xi, xforms[xi] * lxf)
		mmi.multimesh = mm
		mmi.material_override = ed["mat"] as Material
		var is_small: bool = bool(ed["is_small"])
		var no_shadow: bool = bool(ed.get("no_shadow", is_small))
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if (allow_shadows and not no_shadow) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mmi)
	proto.free()


func _disable_shadows_recursive(node: Node) -> void:
	if node == null:
		return
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_shadows_recursive(ch)
