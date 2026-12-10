@tool
class_name ReactorHall3D
extends Node3D

## Sector 84 RBMK-1000 Biological-Shield Radiation Airlock & Central Reactor Hall ("Центральный зал").
## Spans Z = -30.0 (flush against Turbine Hall North portal) to Z = -74.0.
## Features:
##   - Biological-Shield Radiation Airlock (Z = -30.0..-36.0) w/ twin open blast doors & РЗБ-04 portal
##   - 26m x 38m x 18.5m Cathedral Hall w/ ribbed crane corbels, roof trusses & West clerestory windows
##   - Hero Multi-Tile Upper Biological Shield "Schema E" ("Elena", ~1,810 color-coded beveled caps)
##     plus 1 active-maintenance open zirconium standpipe channel, lifted cap & hazard stanchions
##   - Real 3.6m-deep Recessed East Spent Fuel Cooling Pool w/ submerged fuel racks & Cherenkov glow
##   - Instanced 172-part Blender 5.3 CAD RZM-488 Refueling Machine (rzm_refueling_machine.glb)
##   - Elevated West RZM Observation Booth, ТК-6 Transport Cask Flatcar, Decon Cart & Fire Board
##   - 100% analytical Jolt BoxShape3D / CylinderShape3D proxies (trimesh=0) & Chiaroscuro lights

const Z_AIRLOCK_S: float = -30.00
const Z_AIRLOCK_N: float = -36.00
const Z_HALL_NORTH: float = -74.00
const AIRLOCK_HALF_W: float = 2.20
const AIRLOCK_H: float = 3.60
const ELEV_PORTAL_Z_MIN: float = -34.86
const ELEV_PORTAL_Z_MAX: float = -33.62
const ELEV_PORTAL_H: float = 2.38

const HALL_HALF_W: float = 13.00
const HALL_HEIGHT: float = 18.50
const CRANE_RAIL_Y: float = 10.60
const CRANE_RAIL_X: float = 11.65

const ELENA_CENTER: Vector3 = Vector3(0.0, 0.0, -54.50)
const ELENA_OUTER_R: float = 7.45
const ELENA_CUT_R: float = 7.25
const ELENA_GRID_R: float = ElenaLatticeBuilder.ELENA_GRID_R
const CAP_PITCH: float = ElenaLatticeBuilder.CAP_PITCH

const POOL_X0: float = 8.50
const POOL_X1: float = 11.90
const POOL_Z0: float = -62.00
const POOL_Z1: float = -47.00
const POOL_DEPTH: float = 3.60

const PATH_RZM_GLB: String = "res://assets/models/reactor_hall/rzm_refueling_machine.glb"
const PATH_CAP_SHADER: String = "res://modules/reactor_hall/shaders/elena_pjatak_mosaic.gdshader"
const PATH_CAP_MAT: String = "res://modules/reactor_hall/materials/elena_pjatak_mosaic.tres"
const PATH_TOOLS_GLB: String = "res://assets/models/reactor_hall/elena_service_tools.glb"
const PATH_WATER_SHADER: String = "res://modules/reactor_hall/shaders/cherenkov_pool_water.gdshader"
const PATH_WET_FLOOR_MAT: String = "res://modules/turbine_hall/wet_turbine_floor.tres"
const PATH_CONCRETE_WALL_MAT: String = "res://modules/turbine_hall/industrial_concrete_wall.tres"
const PATH_CONCRETE_PLINTH_MAT: String = "res://modules/turbine_hall/industrial_concrete_plinth.tres"
const PATH_DARK_STEEL_MAT: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02.tres"
const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_METAL_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_DIRTY_WIRE_GLASS_SHADER: String = "res://modules/turbine_hall/shaders/dirty_wire_glass.gdshader"
const PATH_DUST_MOTE_SHADER: String = "res://modules/turbine_hall/shaders/dust_mote_soft.gdshader"
const PATH_GODRAY_SHADER: String = "res://modules/turbine_hall/shaders/clerestory_godray_shaft.gdshader"

const PATH_PLATE_DIFF: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_diff_2k.png"
const PATH_PLATE_NOR_GL: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_nor_gl_2k.png"
const PATH_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_arm_2k.png"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR_GL: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_FOIL_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_FOIL_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_FOIL_ROUGH: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_DOOR_WHEEL_SPIN: Array[String] = [
	"res://assets/audio/doors/blast_wheel_spin_v01.wav",
	"res://assets/audio/doors/blast_wheel_spin_v02.wav",
]
const PATH_DOOR_BOLT_UNLATCH: Array[String] = [
	"res://assets/audio/doors/blast_bolt_unlatch_v01.wav",
	"res://assets/audio/doors/blast_bolt_unlatch_v02.wav",
]
const PATH_DOOR_SEAL_HISS: Array[String] = [
	"res://assets/audio/doors/blast_seal_hiss_v01.wav",
	"res://assets/audio/doors/blast_seal_hiss_v02.wav",
]
const PATH_DOOR_HINGE_LOOP: String = "res://assets/audio/doors/blast_hinge_creak_loop.wav"
const PATH_DOOR_SLAM: Array[String] = [
	"res://assets/audio/doors/blast_door_slam_v01.wav",
	"res://assets/audio/doors/blast_door_slam_v02.wav",
]
const PATH_DOOR_STOP: Array[String] = [
	"res://assets/audio/doors/blast_door_stop_v01.wav",
	"res://assets/audio/doors/blast_door_stop_v02.wav",
]
const PATH_DOOR_BLOCKED: Array[String] = [
	"res://assets/audio/doors/blast_door_blocked_v01.wav",
	"res://assets/audio/doors/blast_door_blocked_v02.wav",
]
const PATH_REFUELING_LOOP_SCRIPT: String = "res://modules/reactor/rbmk_refueling_loop_3d.gd"
const STAGING_BAY_WORLD: Vector3 = Vector3(-6.20, 0.0, -47.00)
const AIRLOCK_DOOR_MAX_DEG: float = 82.0
const AIRLOCK_DOOR_DRAG_PIXELS: float = 240.0
const AIRLOCK_INTERACT_RANGE_M: float = 4.4

@export var use_external_north_hallway: bool = false

const MAT_DIR: String = "res://modules/turbine_hall/materials/"

var _mat_wet_floor: Material
var _mat_concrete_wall: Material
var _mat_concrete_plinth: Material
var _mat_olive_steel: Material
var _mat_blast_door_armor: Material
var _mat_door_trim_metal: Material
var _mat_doorframe_iron: Material
var _mat_door_crimson: Material
var _mat_door_chevron: Material
var _mat_airlock_wall: Material
var _mat_airlock_ceiling: Material
var _mat_airlock_rib: Material
var _mat_airlock_dado: Material
var _mat_airlock_stripe: Material
var _mat_airlock_floor: Material
var _mat_airlock_grate: Material
var _mat_airlock_duct: Material
var _mat_tread_plate: Material
var _mat_dark_steel: Material
var _mat_cast_iron: Material
var _mat_stainless: Material
var _mat_galvanized: Material
var _mat_hazard_yellow: Material
var _mat_alarm_red: Material
var _mat_gost_blue: Material
var _mat_cap_shader: ShaderMaterial
var _mat_pool_water: ShaderMaterial
var _mat_cherenkov_fuel: StandardMaterial3D
var _mat_rubber: Material
var _mat_brass: Material
var _mat_plaque: Material
var _mat_wire_glass: Material
var _mat_cab_glass: StandardMaterial3D
var _mat_viewport_glass: Material
var _mat_sump_water: StandardMaterial3D
var _mat_bakelite: Material
var _mat_beacon_red: StandardMaterial3D
var _mat_lamp_bulb: StandardMaterial3D
var _mat_lamp_mercury: StandardMaterial3D
var _mat_drop_light_bulb: StandardMaterial3D
var _mat_pool_liner: StandardMaterial3D
var _mat_copper: StandardMaterial3D
var _mat_lead_brick: StandardMaterial3D
var _mat_reagent_jug: StandardMaterial3D
var _mat_paper_white: StandardMaterial3D
var _mat_phosphor_glow: StandardMaterial3D
var _mat_amber_glow: StandardMaterial3D

var _collision_body: StaticBody3D
var _proxy_count: int = 0
var _bolt_count: int = 0
var _dynamic_bolt_count: int = 0
var _cap_count: int = 0
var _bolt_xf: Array[Transform3D] = []
var _brass_bolt_xf: Array[Transform3D] = []
var _facility_lights: Array[Dictionary] = []
var _beacon_lights: Array[OmniLight3D] = []
var _procedural_textures: Array[ImageTexture] = []
var _owned_quad_mats: Array[StandardMaterial3D] = []
var _owned_vfx_mats: Array[Material] = []
var _vfx_emitters: Array[GPUParticles3D] = []
var _airlock_decals: Array[Decal] = []
var _cyrillic_font: SystemFont
var _kremlin_font: Font
var _decals_node: ReactorHallDecals3D
var _hero_channels: Array[ElenaChannelSocket3D] = []
var _elena_root: Node3D = null
var _staging_bay_root: Node3D = null
var _fresh_well_root: Node3D = null
var _wrench_rack_body: StaticBody3D = null
var _dolly_node: Node3D = null
var _wrench_node: Node3D = null
var _wrench_rack_world_xf: Transform3D = Transform3D.IDENTITY
var _dolly_bay_world_xf: Transform3D = Transform3D.IDENTITY
var _booth_root: Node3D = null
var _rzm_root: Node3D = null
var _pool_root: Node3D = null
var _refueling_loop: Node3D = null
var _dynamic_radiation_sources: Dictionary = {}
var _extra_radiation_sources: Array[Vector3] = []

var _airlock_doors: Array[Dictionary] = []
var _dragging_door_idx: int = -1
var _dragging_leaf_sign: float = 1.0
var _dragging_screen_dir: Vector2 = Vector2(-1.0, 0.0)
var _drag_moved: bool = false
var _door_wheel_streams: Array[AudioStream] = []
var _door_bolt_streams: Array[AudioStream] = []
var _door_seal_streams: Array[AudioStream] = []
var _door_hinge_stream: AudioStream = null
var _door_slam_streams: Array[AudioStream] = []
var _door_stop_streams: Array[AudioStream] = []
var _door_blocked_streams: Array[AudioStream] = []
var _door_rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _exit_tree() -> void:
	for entry: Dictionary in _airlock_doors:
		_kill_airlock_door_tweens(entry)
		var sp: AudioStreamPlayer3D = entry.get("sfx_player") as AudioStreamPlayer3D
		if is_instance_valid(sp):
			sp.stop()
			sp.stream = null
		var hp: AudioStreamPlayer3D = entry.get("hinge_player") as AudioStreamPlayer3D
		if is_instance_valid(hp):
			hp.stop()
			hp.stream = null
		entry["sfx_player"] = null
		entry["sfx_poly"] = null
		entry["hinge_player"] = null
	_airlock_doors.clear()
	_dragging_door_idx = -1
	_door_wheel_streams.clear()
	_door_bolt_streams.clear()
	_door_seal_streams.clear()
	_door_hinge_stream = null
	_door_slam_streams.clear()
	_door_stop_streams.clear()
	_door_blocked_streams.clear()
	for d: Decal in _airlock_decals:
		if is_instance_valid(d):
			d.texture_albedo = null
			d.texture_orm = null
			d.texture_normal = null
	_airlock_decals.clear()
	for gp: GPUParticles3D in _vfx_emitters:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.process_material = null
			gp.draw_pass_1 = null
	_vfx_emitters.clear()
	for qm: StandardMaterial3D in _owned_quad_mats:
		if qm != null:
			qm.albedo_texture = null
			qm.emission_texture = null
	_owned_quad_mats.clear()
	_owned_vfx_mats.clear()
	_procedural_textures.clear()
	_facility_lights.clear()
	_beacon_lights.clear()
	_hero_channels.clear()
	_dynamic_radiation_sources.clear()
	_extra_radiation_sources.clear()
	_elena_root = null
	_staging_bay_root = null
	_fresh_well_root = null
	_wrench_rack_body = null
	_dolly_node = null
	_wrench_node = null
	_wrench_rack_world_xf = Transform3D.IDENTITY
	_dolly_bay_world_xf = Transform3D.IDENTITY
	_booth_root = null
	_rzm_root = null
	_pool_root = null
	_refueling_loop = null
	_decals_node = null
	_collision_body = null
	_cap_shader_clear()
	_mat_olive_steel = null
	_mat_blast_door_armor = null
	_mat_door_trim_metal = null
	_mat_doorframe_iron = null
	_mat_door_crimson = null
	_mat_door_chevron = null
	_mat_airlock_wall = null
	_mat_airlock_ceiling = null
	_mat_airlock_rib = null
	_mat_airlock_dado = null
	_mat_airlock_stripe = null
	_mat_airlock_floor = null
	_mat_airlock_grate = null
	_mat_airlock_duct = null
	_mat_tread_plate = null
	_mat_dark_steel = null
	_mat_cast_iron = null
	_mat_galvanized = null
	_mat_hazard_yellow = null
	_mat_alarm_red = null
	_mat_gost_blue = null
	_mat_wire_glass = null
	_mat_cab_glass = null
	_mat_viewport_glass = null
	_mat_sump_water = null
	_mat_lamp_mercury = null
	_mat_stainless = null
	_mat_brass = null
	_mat_rubber = null
	_mat_plaque = null
	_mat_bakelite = null
	_mat_lead_brick = null
	_mat_reagent_jug = null


func _cap_shader_clear() -> void:
	_mat_cap_shader = null
	_mat_pool_water = null


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()

	_proxy_count = 0
	_bolt_count = 0
	_dynamic_bolt_count = 0
	_cap_count = 0
	_bolt_xf.clear()
	_brass_bolt_xf.clear()
	_facility_lights.clear()
	_beacon_lights.clear()
	_procedural_textures.clear()
	_owned_quad_mats.clear()
	_owned_vfx_mats.clear()
	_vfx_emitters.clear()
	_airlock_decals.clear()
	_airlock_doors.clear()
	_hero_channels.clear()
	_dynamic_radiation_sources.clear()
	_extra_radiation_sources.clear()
	_elena_root = null
	_staging_bay_root = null
	_fresh_well_root = null
	_wrench_rack_body = null
	_dolly_node = null
	_wrench_node = null
	_wrench_rack_world_xf = Transform3D.IDENTITY
	_dolly_bay_world_xf = Transform3D.IDENTITY
	_booth_root = null
	_rzm_root = null
	_pool_root = null
	_refueling_loop = null
	_decals_node = null
	_dragging_door_idx = -1

	if not is_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		add_to_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES)

	_init_materials()
	_setup_collision_root()
	if not use_external_north_hallway:
		_build_radiation_airlock()
	_build_reactor_hall_shell_and_trusses()
	_build_west_operator_observation_booth()
	_build_north_signboard_and_vent_ducts()
	_build_refueling_staging_bay()
	_build_fresh_fuel_prep_well()
	_build_elena_multi_tile_reactor_lid()
	_build_spent_fuel_cooling_pool()
	_instance_rzm_refueling_machine()
	_build_tk6_cask_flatcar_and_props()
	_build_atmospheric_dust_motes()
	_build_reactor_hall_lighting_rig()

	_decals_node = ReactorHallDecals3D.new()
	_decals_node.name = "ReactorHallDecals3D"
	add_child(_decals_node)

	_flush_batched_hex_bolts()

	if not Engine.is_editor_hint() and ResourceLoader.exists(PATH_REFUELING_LOOP_SCRIPT):
		var loop_script: GDScript = ResourceLoader.load(PATH_REFUELING_LOOP_SCRIPT) as GDScript
		if loop_script != null:
			var loop_inst: Node3D = loop_script.new() as Node3D
			if loop_inst != null:
				loop_inst.name = "RBMKRefuelingLoop3D"
				add_child(loop_inst)
				if loop_inst.has_method("setup"):
					loop_inst.call("setup", self)
				_refueling_loop = loop_inst


func set_redline_chatter(strength: float) -> void:
	var clamped: float = clampf(strength, 0.0, 1.0)
	if _mat_cap_shader != null:
		_mat_cap_shader.set_shader_parameter("redline_chatter", clamped)
	for ch: ElenaChannelSocket3D in _hero_channels:
		if is_instance_valid(ch):
			ch.rattle_cap(clamped)


func get_open_channel_radiation_sources() -> Array[Vector3]:
	var sources: Array[Vector3] = []
	for ch: ElenaChannelSocket3D in _hero_channels:
		if is_instance_valid(ch) and ch.is_unsealed():
			sources.append(ch.get_radiation_world_pos())
	for key: Variant in _dynamic_radiation_sources.keys():
		var entry: Dictionary = _dynamic_radiation_sources[key] as Dictionary
		if float(entry.get("level", 1.0)) > 0.0:
			sources.append(entry.get("pos", Vector3.ZERO) as Vector3)
	for extra_pos: Vector3 in _extra_radiation_sources:
		sources.append(extra_pos)
	return sources


func register_dynamic_radiation_source(source_id: String, world_pos: Vector3, level: float = 1.0) -> void:
	if source_id.is_empty():
		return
	if level <= 0.0:
		_dynamic_radiation_sources.erase(source_id)
		return
	_dynamic_radiation_sources[source_id] = {
		"pos": world_pos,
		"level": clampf(level, 0.0, 2.0),
	}


func clear_dynamic_radiation_source(source_id: String) -> void:
	_dynamic_radiation_sources.erase(source_id)


func set_extra_radiation_sources(sources: Array[Vector3]) -> void:
	_extra_radiation_sources = sources.duplicate()


func get_hero_channel(channel_id: String) -> ElenaChannelSocket3D:
	for ch: ElenaChannelSocket3D in _hero_channels:
		if is_instance_valid(ch) and ch.channel_id == channel_id:
			return ch
	return null


func get_dolly_node() -> Node3D:
	return _dolly_node


func get_wrench_node() -> Node3D:
	return _wrench_node


func get_elena_root() -> Node3D:
	return _elena_root


func get_staging_bay_root() -> Node3D:
	return _staging_bay_root


func get_fresh_well_root() -> Node3D:
	return _fresh_well_root


func get_wrench_rack_body() -> StaticBody3D:
	return _wrench_rack_body


func get_wrench_rack_world_transform() -> Transform3D:
	if is_inside_tree():
		return global_transform * _wrench_rack_world_xf
	return transform * _wrench_rack_world_xf


func get_dolly_bay_world_transform() -> Transform3D:
	if is_inside_tree():
		return global_transform * _dolly_bay_world_xf
	return transform * _dolly_bay_world_xf


func get_booth_root() -> Node3D:
	return _booth_root


func get_rzm_root() -> Node3D:
	return _rzm_root


func get_pool_root() -> Node3D:
	return _pool_root


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_bolt_instance_count() -> int:
	return _bolt_count


func get_channel_cap_count() -> int:
	return _cap_count


func qa_set_pool_boil_preview(active: bool) -> void:
	if _refueling_loop == null or not _refueling_loop.has_method("get_spent_fuel_rig"):
		return
	var rig_var: Variant = _refueling_loop.call("get_spent_fuel_rig")
	if rig_var is RBMKSpentFuelRig3D:
		var rig: RBMKSpentFuelRig3D = rig_var as RBMKSpentFuelRig3D
		if active:
			rig.qa_set_pool_boil_elapsed(6.0)
		else:
			rig.qa_set_pool_boil_elapsed(400.0)


func get_decal_count() -> int:
	return _decals_node.get_decal_count() if is_instance_valid(_decals_node) else 0


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_beacon_lights() -> Array[OmniLight3D]:
	return _beacon_lights


func is_dragging() -> bool:
	return _dragging_door_idx >= 0


func cancel_drag() -> void:
	if _dragging_door_idx >= 0:
		_end_airlock_door_drag()


func _find_operator_player() -> CharacterBody3D:
	var parent_node: Node = get_parent()
	if parent_node != null:
		var op: CharacterBody3D = parent_node.get_node_or_null("OperatorPlayer") as CharacterBody3D
		if op != null:
			return op
	return null


func _is_player_blocking_airlock_door_close(idx: int) -> bool:
	if idx < 0 or idx >= _airlock_doors.size():
		return false
	var op: CharacterBody3D = _find_operator_player()
	if op == null:
		return false
	var door_z: float = float(_airlock_doors[idx].get("door_z", -30.40))
	var p: Vector3 = op.global_position
	return absf(p.x) < 1.85 and p.z > (door_z - 0.85) and p.z < (door_z + 0.65) and p.y < 3.0


func _kill_airlock_door_tweens(entry: Dictionary) -> void:
	for key_t: String in ["tween", "tween_r", "wheel_tween", "wheel_tween_r", "sfx_tween"]:
		var tw: Tween = entry.get(key_t) as Tween
		if tw != null and tw.is_valid():
			tw.kill()
		entry[key_t] = null


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _airlock_doors.is_empty() or delta <= 0.0:
		return
	var playback_ok: bool = TurbineHallAudioRig3D.is_audio_playback_supported()
	var smooth_step: float = clampf(delta * 12.0, 0.0, 1.0)
	for entry: Dictionary in _airlock_doors:
		var pivot_l: Node3D = entry.get("pivot") as Node3D
		var hp: AudioStreamPlayer3D = entry.get("hinge_player") as AudioStreamPlayer3D
		if not is_instance_valid(pivot_l):
			continue
		var cur_deg: float = pivot_l.rotation_degrees.y
		var prev_deg: float = float(entry.get("prev_rot_deg", cur_deg))
		entry["prev_rot_deg"] = cur_deg
		var inst_vel: float = absf(cur_deg - prev_deg) / delta
		var smoothed_vel: float = lerpf(float(entry.get("ang_vel_smoothed", 0.0)), inst_vel, smooth_step)
		entry["ang_vel_smoothed"] = smoothed_vel

		if not is_instance_valid(hp):
			continue
		if smoothed_vel > 4.0:
			var speed_norm: float = clampf((smoothed_vel - 4.0) / 140.0, 0.0, 1.0)
			hp.volume_db = lerpf(-34.0, -5.5, speed_norm)
			hp.pitch_scale = lerpf(0.85, 1.16, speed_norm)
			if playback_ok and hp.stream != null and not hp.playing:
				hp.play()
		else:
			hp.volume_db = move_toward(hp.volume_db, -60.0, delta * 90.0)
			if hp.volume_db <= -59.5 and hp.playing:
				hp.stop()


func set_airlock_door_open_immediate(idx: int, open_frac: float) -> void:
	if idx < 0 or idx >= _airlock_doors.size():
		return
	var entry: Dictionary = _airlock_doors[idx]
	_kill_airlock_door_tweens(entry)
	var frac: float = clampf(open_frac, 0.0, 1.0)
	entry["open_frac"] = frac
	var deg: float = lerpf(0.0, AIRLOCK_DOOR_MAX_DEG, frac)
	entry["prev_rot_deg"] = deg
	entry["ang_vel_smoothed"] = 0.0
	var wheel_deg: float = lerpf(0.0, 180.0, clampf(frac / 0.16, 0.0, 1.0))
	var pivot_l: Node3D = entry.get("pivot") as Node3D
	var pivot_r: Node3D = entry.get("pivot_r") as Node3D
	var wheel_l: Node3D = entry.get("wheel") as Node3D
	var wheel_r: Node3D = entry.get("wheel_r") as Node3D
	if pivot_l != null:
		pivot_l.rotation_degrees.y = deg
	if pivot_r != null:
		pivot_r.rotation_degrees.y = -deg
	if wheel_l != null:
		wheel_l.rotation_degrees.z = wheel_deg
	if wheel_r != null:
		wheel_r.rotation_degrees.z = -wheel_deg
	var hp: AudioStreamPlayer3D = entry.get("hinge_player") as AudioStreamPlayer3D
	if is_instance_valid(hp):
		hp.volume_db = -60.0
		if hp.playing:
			hp.stop()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode or _airlock_doors.is_empty():
		return

	if event.is_action_pressed("interact"):
		var ray_pos: Vector2 = get_viewport().get_visible_rect().size * 0.5
		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			ray_pos = get_viewport().get_mouse_position()
		var hit_info: Vector2i = _raycast_airlock_door_info(ray_pos, AIRLOCK_INTERACT_RANGE_M)
		if hit_info.x >= 0:
			_toggle_airlock_door(hit_info.x)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var screen_pos: Vector2 = mb.position
				if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
					screen_pos = get_viewport().get_visible_rect().size * 0.5
				var hit_info: Vector2i = _raycast_airlock_door_info(screen_pos, AIRLOCK_INTERACT_RANGE_M)
				if hit_info.x >= 0:
					_begin_airlock_door_drag(hit_info.x, float(hit_info.y))
					get_viewport().set_input_as_handled()
					return
			elif _dragging_door_idx >= 0:
				_end_airlock_door_drag()
				get_viewport().set_input_as_handled()
				return
	elif event is InputEventMouseMotion and _dragging_door_idx >= 0:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_airlock_door_drag(mm.relative)
		get_viewport().set_input_as_handled()


func _raycast_airlock_door_info(screen_pos: Vector2, max_dist: float) -> Vector2i:
	# Returns Vector2i(door_idx, leaf_sign) where leaf_sign = +1 for left leaf, -1 for right leaf (-1 if miss)
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return Vector2i(-1, 1)
	var world: World3D = get_world_3d()
	if world == null:
		return Vector2i(-1, 1)
	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * max_dist
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	var op: CharacterBody3D = _find_operator_player()
	if op != null:
		query.exclude = [op.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return Vector2i(-1, 1)
	var col: Object = hit.get("collider")
	for i: int in range(_airlock_doors.size()):
		var entry: Dictionary = _airlock_doors[i]
		if entry.get("collider") == col or entry.get("wheel_collider") == col:
			return Vector2i(i, 1)
		if entry.get("collider_r") == col or entry.get("wheel_collider_r") == col:
			return Vector2i(i, -1)
	return Vector2i(-1, 1)


func _compute_airlock_door_screen_dir(idx: int, leaf_sign: float = 1.0) -> Vector2:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or idx < 0 or idx >= _airlock_doors.size():
		return Vector2(-1.0, 0.0)
	var pivot: Node3D = (_airlock_doors[idx].get("pivot") if leaf_sign > 0.0 else _airlock_doors[idx].get("pivot_r")) as Node3D
	if pivot == null:
		return Vector2(-1.0, 0.0)
	# Both leaves swing into -Z when opening (left leaf +Y rotation, right leaf -Y rotation => both open toward -pivot.basis.z!)
	var open_world_dir: Vector3 = (-pivot.global_transform.basis.z).normalized()
	var cam_right: Vector3 = cam.global_transform.basis.x
	var cam_fwd: Vector3 = -cam.global_transform.basis.z
	var dir2d: Vector2 = Vector2(open_world_dir.dot(cam_right), -open_world_dir.dot(cam_fwd))
	if dir2d.length_squared() < 0.0001:
		return Vector2(-1.0, 0.0)
	return dir2d.normalized()


func _begin_airlock_door_drag(idx: int, leaf_sign: float = 1.0) -> void:
	var entry: Dictionary = _airlock_doors[idx]
	_kill_airlock_door_tweens(entry)
	_dragging_door_idx = idx
	_dragging_leaf_sign = leaf_sign
	_drag_moved = false
	_dragging_screen_dir = _compute_airlock_door_screen_dir(idx, leaf_sign)
	var cur_frac: float = float(entry.get("open_frac", 0.0))
	entry["drag_hiss_armed"] = cur_frac < 0.06
	_play_airlock_variant(idx, _door_bolt_streams, -3.5, 0.94)
	if cur_frac < 0.12:
		_play_airlock_variant(idx, _door_wheel_streams, -5.5, 0.92)


func _update_airlock_door_drag(relative: Vector2) -> void:
	if _dragging_door_idx < 0 or _dragging_door_idx >= _airlock_doors.size():
		return
	var live_dir: Vector2 = _compute_airlock_door_screen_dir(_dragging_door_idx, _dragging_leaf_sign)
	_dragging_screen_dir = _dragging_screen_dir.lerp(live_dir, 0.25).normalized()
	var entry: Dictionary = _airlock_doors[_dragging_door_idx]
	var cur_frac: float = float(entry["open_frac"])
	var min_frac: float = 0.56 if (_is_player_blocking_airlock_door_close(_dragging_door_idx) and cur_frac >= 0.52) else 0.0
	var frac: float = clampf(cur_frac + relative.dot(_dragging_screen_dir) / AIRLOCK_DOOR_DRAG_PIXELS, min_frac, 1.0)
	if absf(frac - cur_frac) > 0.004:
		_drag_moved = true
	entry["open_frac"] = frac
	if bool(entry.get("drag_hiss_armed", false)) and frac >= 0.06:
		entry["drag_hiss_armed"] = false
		_play_airlock_variant(_dragging_door_idx, _door_seal_streams, -3.0, 1.0)
	elif frac <= 0.03:
		entry["drag_hiss_armed"] = true
	var deg: float = lerpf(0.0, AIRLOCK_DOOR_MAX_DEG, frac)
	var wheel_deg: float = lerpf(0.0, 180.0, clampf(frac / 0.16, 0.0, 1.0))
	var pivot_l: Node3D = entry.get("pivot") as Node3D
	var pivot_r: Node3D = entry.get("pivot_r") as Node3D
	var wheel_l: Node3D = entry.get("wheel") as Node3D
	var wheel_r: Node3D = entry.get("wheel_r") as Node3D
	if pivot_l != null:
		pivot_l.rotation_degrees.y = deg
	if pivot_r != null:
		pivot_r.rotation_degrees.y = -deg
	if wheel_l != null:
		wheel_l.rotation_degrees.z = wheel_deg
	if wheel_r != null:
		wheel_r.rotation_degrees.z = -wheel_deg


func _end_airlock_door_drag() -> void:
	if _dragging_door_idx < 0 or _dragging_door_idx >= _airlock_doors.size():
		_dragging_door_idx = -1
		return
	var idx: int = _dragging_door_idx
	_dragging_door_idx = -1
	var entry: Dictionary = _airlock_doors[idx]
	var frac: float = float(entry["open_frac"])
	if frac < 0.18 and not _is_player_blocking_airlock_door_close(idx):
		frac = 0.0
	entry["open_frac"] = frac
	var deg: float = lerpf(0.0, AIRLOCK_DOOR_MAX_DEG, frac)
	var wheel_deg: float = 0.0 if frac <= 0.01 else 180.0
	var pivot_l: Node3D = entry.get("pivot") as Node3D
	var pivot_r: Node3D = entry.get("pivot_r") as Node3D
	var wheel_l: Node3D = entry.get("wheel") as Node3D
	var wheel_r: Node3D = entry.get("wheel_r") as Node3D
	if pivot_l != null:
		var tw: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(pivot_l, "rotation_degrees:y", deg, 0.25)
		if frac <= 0.01:
			tw.tween_callback(_on_airlock_door_snap_shut.bind(idx))
		elif _drag_moved:
			tw.tween_callback(_play_airlock_variant.bind(idx, _door_stop_streams, -5.5, 0.96))
		entry["tween"] = tw
	if pivot_r != null:
		var tw_r: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw_r.tween_property(pivot_r, "rotation_degrees:y", -deg, 0.25)
		entry["tween_r"] = tw_r
	if wheel_l != null:
		var wtw: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		wtw.tween_property(wheel_l, "rotation_degrees:z", wheel_deg, 0.22)
		entry["wheel_tween"] = wtw
	if wheel_r != null:
		var wtw_r: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		wtw_r.tween_property(wheel_r, "rotation_degrees:z", -wheel_deg, 0.22)
		entry["wheel_tween_r"] = wtw_r


func _on_airlock_door_snap_shut(idx: int) -> void:
	_play_airlock_variant(idx, _door_slam_streams, 0.0, 0.94)
	_play_airlock_variant(idx, _door_bolt_streams, -2.5, 0.88)


func _toggle_airlock_door(idx: int) -> void:
	if idx < 0 or idx >= _airlock_doors.size():
		return
	var entry: Dictionary = _airlock_doors[idx]
	_kill_airlock_door_tweens(entry)
	var opening: bool = float(entry["open_frac"]) < 0.35
	var pivot_l: Node3D = entry.get("pivot") as Node3D
	var pivot_r: Node3D = entry.get("pivot_r") as Node3D
	var wheel_l: Node3D = entry.get("wheel") as Node3D
	var wheel_r: Node3D = entry.get("wheel_r") as Node3D

	if not opening and _is_player_blocking_airlock_door_close(idx):
		_play_airlock_variant(idx, _door_blocked_streams, -1.5, 0.95)
		if pivot_l != null:
			var cur_d: float = pivot_l.rotation_degrees.y
			var b_d: float = maxf(cur_d - 4.5, 42.0)
			var tw_b: Tween = create_tween()
			tw_b.tween_property(pivot_l, "rotation_degrees:y", b_d, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tw_b.tween_property(pivot_l, "rotation_degrees:y", cur_d, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			entry["tween"] = tw_b
		if pivot_r != null:
			var cur_dr: float = pivot_r.rotation_degrees.y
			var b_dr: float = minf(cur_dr + 4.5, -42.0)
			var tw_br: Tween = create_tween()
			tw_br.tween_property(pivot_r, "rotation_degrees:y", b_dr, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tw_br.tween_property(pivot_r, "rotation_degrees:y", cur_dr, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			entry["tween_r"] = tw_br
		return

	var target_frac: float = (80.0 / AIRLOCK_DOOR_MAX_DEG) if opening else 0.0
	var target_deg: float = lerpf(0.0, AIRLOCK_DOOR_MAX_DEG, target_frac)
	entry["open_frac"] = target_frac
	if opening:
		_play_airlock_variant(idx, _door_wheel_streams, -2.5, 1.0)
		var stw: Tween = create_tween()
		stw.tween_interval(0.11)
		stw.tween_callback(_play_airlock_variant.bind(idx, _door_bolt_streams, -2.0, 1.02))
		stw.tween_interval(0.07)
		stw.tween_callback(_play_airlock_variant.bind(idx, _door_seal_streams, -3.0, 1.0))
		entry["sfx_tween"] = stw
	if pivot_l != null:
		var ntw: Tween = create_tween()
		if opening:
			if wheel_l != null:
				ntw.tween_property(wheel_l, "rotation_degrees:z", 180.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			ntw.tween_property(pivot_l, "rotation_degrees:y", target_deg, 0.56).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			ntw.tween_callback(_play_airlock_variant.bind(idx, _door_stop_streams, -3.0, 0.96))
		else:
			ntw.tween_property(pivot_l, "rotation_degrees:y", 0.0, 0.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
			ntw.tween_callback(_play_airlock_variant.bind(idx, _door_slam_streams, 0.0, 0.94))
			if wheel_l != null:
				ntw.tween_callback(_play_airlock_variant.bind(idx, _door_wheel_streams, -3.0, 0.92))
				ntw.tween_property(wheel_l, "rotation_degrees:z", 0.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				ntw.tween_callback(_play_airlock_variant.bind(idx, _door_bolt_streams, -2.0, 0.86))
		entry["tween"] = ntw
	if pivot_r != null:
		var ntw_r: Tween = create_tween()
		if opening:
			if wheel_r != null:
				ntw_r.tween_property(wheel_r, "rotation_degrees:z", -180.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			ntw_r.tween_property(pivot_r, "rotation_degrees:y", -target_deg, 0.56).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			ntw_r.tween_property(pivot_r, "rotation_degrees:y", 0.0, 0.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
			if wheel_r != null:
				ntw_r.tween_property(wheel_r, "rotation_degrees:z", 0.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		entry["tween_r"] = ntw_r


func _resolve_airlock_bus() -> StringName:
	if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_REACTOR_HALL) != -1:
		return TurbineHallAudioRig3D.BUS_REACTOR_HALL
	if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL) != -1:
		return TurbineHallAudioRig3D.BUS_TURBINE_HALL
	return &"Master"


func _load_airlock_variants(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		if ResourceLoader.exists(p):
			var s: AudioStream = load(p) as AudioStream
			if s != null:
				out.append(s)
	return out


func _load_airlock_loop(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var s: AudioStream = load(path) as AudioStream
	if s is AudioStreamWAV:
		(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	return s


func _play_airlock_variant(idx: int, variants: Array[AudioStream], vol_db: float, pitch_scale: float) -> void:
	if Engine.is_editor_hint() or variants.is_empty() or idx < 0 or idx >= _airlock_doors.size():
		return
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var sp: AudioStreamPlayer3D = _airlock_doors[idx].get("sfx_player") as AudioStreamPlayer3D
	if not is_instance_valid(sp):
		return
	if not sp.playing:
		sp.play()
	var pb: AudioStreamPlaybackPolyphonic = sp.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		var clip: AudioStream = variants[_door_rng.randi_range(0, variants.size() - 1)]
		if clip != null:
			pb.play_stream(clip, 0.0, vol_db, pitch_scale * _door_rng.randf_range(0.97, 1.03))


func _get_cyrillic_font() -> Font:
	if _cyrillic_font == null:
		_cyrillic_font = SystemFont.new()
		_cyrillic_font.font_names = PackedStringArray(["Bahnschrift", "Arial", "Segoe UI", "DejaVu Sans"])
		_cyrillic_font.font_weight = 700
	return _cyrillic_font


func _get_kremlin_font() -> Font:
	if _kremlin_font == null:
		_kremlin_font = load(PATH_KREMLIN_FONT) as Font
	return _kremlin_font


func _make_enamel_mat(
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
	oil_str: float = 0.72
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
	mat.set_shader_parameter("oil_roughness", 0.10)
	mat.set_shader_parameter("soot_strength", 0.60)
	mat.set_shader_parameter("rust_patch_amount", rust_patch)
	mat.set_shader_parameter("uv_scale", 0.95)
	mat.set_shader_parameter("triplanar_sharpness", 8.0)
	mat.set_shader_parameter("diffuse_variation", 0.58)
	mat.set_shader_parameter("chip_amount", chip)
	mat.set_shader_parameter("oil_strength", oil_str)
	mat.set_shader_parameter("oil_height_min", 0.0)
	mat.set_shader_parameter("oil_height_max", 12.0)
	mat.set_shader_parameter("normal_strength", 2.0)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	mat.set_shader_parameter("rust_albedo_tex", rust_diff_tex)
	return mat


func _make_weathered_mat(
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
	arm_tex: Texture2D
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
	mat.set_shader_parameter("kickplate_y_max", 0.45)
	mat.set_shader_parameter("soot_period_m", 6.0)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	return mat


func _init_materials() -> void:
	_mat_wet_floor = load(PATH_WET_FLOOR_MAT) as Material
	_mat_concrete_wall = load(PATH_CONCRETE_WALL_MAT) as Material
	_mat_concrete_plinth = load(PATH_CONCRETE_PLINTH_MAT) as Material

	var enamel_shader: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var weathered_shader: Shader = load(PATH_WEATHERED_METAL_SHADER) as Shader
	var cap_shader: Shader = load(PATH_CAP_SHADER) as Shader
	var water_shader: Shader = load(PATH_WATER_SHADER) as Shader
	var wire_shader: Shader = load(PATH_DIRTY_WIRE_GLASS_SHADER) as Shader

	var plate_diff: Texture2D = load(PATH_PLATE_DIFF) as Texture2D
	var plate_nor: Texture2D = load(PATH_PLATE_NOR_GL) as Texture2D
	var plate_arm: Texture2D = load(PATH_PLATE_ARM) as Texture2D
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D
	var green_nor: Texture2D = load(PATH_GREEN_NOR_GL) as Texture2D
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR_GL) as Texture2D
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D
	var base_dark: StandardMaterial3D = load(PATH_DARK_STEEL_MAT) as StandardMaterial3D

	_mat_olive_steel = _make_enamel_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#31443a", 0.44, 0.26, 0.72, 0.64, 0.72)
	_mat_blast_door_armor = load(MAT_DIR + "blast_door_armor_olive.tres") as Material
	_mat_door_trim_metal = load(MAT_DIR + "doorframe_gunmetal_trim.tres") as Material
	_mat_doorframe_iron = load(MAT_DIR + "doorframe_cast_iron.tres") as Material
	_mat_door_crimson = load(MAT_DIR + "door_hardware_crimson.tres") as Material
	_mat_door_chevron = load(MAT_DIR + "door_hazard_chevron.tres") as Material
	_mat_airlock_wall = load(MAT_DIR + "corridor_concrete_upper.tres") as Material
	_mat_airlock_ceiling = load(MAT_DIR + "corridor_concrete_ceiling.tres") as Material
	_mat_airlock_rib = load(MAT_DIR + "corridor_concrete_rib.tres") as Material
	_mat_airlock_dado = load(MAT_DIR + "corridor_dado_green.tres") as Material
	_mat_airlock_stripe = load(MAT_DIR + "corridor_stripe_ochre.tres") as Material
	_mat_airlock_floor = load(MAT_DIR + "corridor_floor_wet.tres") as Material
	_mat_airlock_grate = load(MAT_DIR + "corridor_metal_grate.tres") as Material
	_mat_airlock_duct = load(MAT_DIR + "corridor_galvanized_duct.tres") as Material
	_mat_tread_plate = _make_weathered_mat(weathered_shader, 1, "#262b29", "#2c170d", 1.35, 1.35, 0.64, 0.58, 0.52, plate_diff, plate_nor, plate_arm)
	_mat_alarm_red = _make_enamel_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#6b1d17", 0.46, 0.22, 0.72, 0.58, 0.68)
	_mat_gost_blue = load(MAT_DIR + "corridor_pipe_gost_blue.tres") as Material
	_mat_dark_steel = _make_weathered_mat(weathered_shader, 3, "#23282d", "#4d2212", 0.95, 1.65, 0.50, 0.82, 0.78, rusty_diff, rusty_nor, rusty_arm)
	_mat_cast_iron = _make_weathered_mat(weathered_shader, 3, "#2e3338", "#5a2815", 1.05, 1.85, 0.55, 0.76, 0.82, rusty_diff, rusty_nor, rusty_arm)
	_mat_galvanized = _mat_airlock_duct
	_mat_hazard_yellow = _make_weathered_mat(weathered_shader, 0, "#7d5a1c", "#341b12", 0.85, 1.25, 0.68, 0.14, 0.84, green_diff, green_nor, green_arm)

	_mat_stainless = load(MAT_DIR + "industrial_stainless_brushed.tres") as Material
	if _mat_stainless == null:
		var st_fb: StandardMaterial3D = base_dark.duplicate() as StandardMaterial3D
		st_fb.uv1_triplanar = true
		st_fb.uv1_world_triplanar = true
		st_fb.albedo_texture = null
		st_fb.albedo_color = Color("#747e84")
		st_fb.metallic = 0.86
		st_fb.roughness = 0.32
		st_fb.normal_enabled = true
		st_fb.normal_texture = plate_nor
		_mat_stainless = st_fb

	var cap_mat_res: ShaderMaterial = load(PATH_CAP_MAT) as ShaderMaterial
	if cap_mat_res != null:
		_mat_cap_shader = cap_mat_res.duplicate() as ShaderMaterial
	else:
		_mat_cap_shader = ShaderMaterial.new()
		_mat_cap_shader.shader = cap_shader
		_mat_cap_shader.set_shader_parameter("normal_tex", rusty_nor)
		_mat_cap_shader.set_shader_parameter("arm_tex", rusty_arm)
		_mat_cap_shader.set_shader_parameter("normal_scale", 0.35)

	_mat_pool_water = ShaderMaterial.new()
	_mat_pool_water.shader = water_shader
	_mat_pool_water.render_priority = 1

	_mat_cherenkov_fuel = StandardMaterial3D.new()
	_mat_cherenkov_fuel.albedo_color = Color("#1e6ca8")
	_mat_cherenkov_fuel.metallic = 0.35
	_mat_cherenkov_fuel.roughness = 0.25
	_mat_cherenkov_fuel.emission_enabled = true
	_mat_cherenkov_fuel.emission = Color("#2084cc")
	_mat_cherenkov_fuel.emission_energy_multiplier = 1.65

	_mat_pool_liner = StandardMaterial3D.new()
	_mat_pool_liner.albedo_color = Color("#243036")
	_mat_pool_liner.metallic = 0.78
	_mat_pool_liner.roughness = 0.34
	_mat_pool_liner.normal_enabled = true
	_mat_pool_liner.normal_texture = plate_nor

	_mat_rubber = load(MAT_DIR + "industrial_rubber_gasket.tres") as Material
	_mat_brass = load(MAT_DIR + "industrial_brass_aged.tres") as Material
	_mat_plaque = load(MAT_DIR + "industrial_enamel_plaque.tres") as Material

	var wg_mat: ShaderMaterial = ShaderMaterial.new()
	wg_mat.shader = wire_shader
	_mat_wire_glass = wg_mat

	_mat_cab_glass = StandardMaterial3D.new()
	_mat_cab_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_cab_glass.albedo_color = Color(0.14, 0.22, 0.19, 0.22)
	_mat_cab_glass.roughness = 0.12
	_mat_cab_glass.metallic = 0.10

	_mat_viewport_glass = load(MAT_DIR + "door_armored_glass.tres") as Material

	_mat_sump_water = StandardMaterial3D.new()
	_mat_sump_water.albedo_color = Color("#0d1d1f")
	_mat_sump_water.roughness = 0.03
	_mat_sump_water.metallic = 0.26
	_mat_sump_water.metallic_specular = 0.95
	_mat_sump_water.clearcoat_enabled = true
	_mat_sump_water.clearcoat = 1.0
	_mat_sump_water.clearcoat_roughness = 0.04

	_mat_bakelite = load(MAT_DIR + "industrial_bakelite.tres") as Material

	_mat_beacon_red = StandardMaterial3D.new()
	_mat_beacon_red.albedo_color = Color("#ff2a2a")
	_mat_beacon_red.roughness = 0.18
	_mat_beacon_red.emission_enabled = true
	_mat_beacon_red.emission = Color("#ff2a2a")
	_mat_beacon_red.emission_energy_multiplier = 4.4

	_mat_lamp_bulb = StandardMaterial3D.new()
	_mat_lamp_bulb.albedo_color = Color("#f4c994")
	_mat_lamp_bulb.roughness = 0.30
	_mat_lamp_bulb.emission_enabled = true
	_mat_lamp_bulb.emission = Color("#eda962")
	_mat_lamp_bulb.emission_energy_multiplier = 1.55

	_mat_lamp_mercury = StandardMaterial3D.new()
	_mat_lamp_mercury.albedo_color = Color("#f4c994")
	_mat_lamp_mercury.roughness = 0.30
	_mat_lamp_mercury.emission_enabled = true
	_mat_lamp_mercury.emission = Color("#eda962")
	_mat_lamp_mercury.emission_energy_multiplier = 1.55

	_mat_drop_light_bulb = StandardMaterial3D.new()
	_mat_drop_light_bulb.albedo_color = Color("#ffcf86")
	_mat_drop_light_bulb.emission_enabled = true
	_mat_drop_light_bulb.emission = Color("#ffb84c")
	_mat_drop_light_bulb.emission_energy_multiplier = 3.2

	_mat_copper = StandardMaterial3D.new()
	_mat_copper.albedo_color = Color("#925632")
	_mat_copper.metallic = 0.85
	_mat_copper.roughness = 0.36

	_mat_lead_brick = StandardMaterial3D.new()
	_mat_lead_brick.albedo_color = Color("#4a525c")
	_mat_lead_brick.metallic = 0.52
	_mat_lead_brick.roughness = 0.68
	_mat_lead_brick.normal_enabled = true
	_mat_lead_brick.normal_texture = rusty_nor

	_mat_reagent_jug = StandardMaterial3D.new()
	_mat_reagent_jug.albedo_color = Color("#8f8362")
	_mat_reagent_jug.roughness = 0.52
	_mat_reagent_jug.metallic = 0.04
	_mat_reagent_jug.roughness_texture = rusty_arm
	_mat_reagent_jug.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	_mat_reagent_jug.normal_enabled = true
	_mat_reagent_jug.normal_texture = rusty_nor
	_mat_reagent_jug.normal_scale = 0.42
	_mat_reagent_jug.uv1_triplanar = true
	_mat_reagent_jug.uv1_scale = Vector3(1.8, 1.8, 1.8)

	_mat_paper_white = StandardMaterial3D.new()
	_mat_paper_white.albedo_color = Color("#dfd3b4")
	_mat_paper_white.roughness = 0.90

	_mat_phosphor_glow = StandardMaterial3D.new()
	_mat_phosphor_glow.albedo_color = Color("#33ff66")
	_mat_phosphor_glow.roughness = 0.25
	_mat_phosphor_glow.emission_enabled = true
	_mat_phosphor_glow.emission = Color("#33ff66")
	_mat_phosphor_glow.emission_energy_multiplier = 2.6

	_mat_amber_glow = StandardMaterial3D.new()
	_mat_amber_glow.albedo_color = Color("#ffb000")
	_mat_amber_glow.roughness = 0.25
	_mat_amber_glow.emission_enabled = true
	_mat_amber_glow.emission = Color("#ffb000")
	_mat_amber_glow.emission_energy_multiplier = 2.4


func _setup_collision_root() -> void:
	_collision_body = StaticBody3D.new()
	_collision_body.name = "ReactorHallCollisionProxies"
	_collision_body.collision_layer = 1
	_collision_body.collision_mask = 0
	add_child(_collision_body)


func _add_box_proxy(proxy_name: String, size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = proxy_name
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position = pos
	cs.rotation_degrees = rot_deg
	_collision_body.add_child(cs)
	_proxy_count += 1


func _add_cyl_proxy(proxy_name: String, radius: float, height: float, pos: Vector3) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = proxy_name
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	cs.shape = shape
	cs.position = pos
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
	segs: int = 20
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_floor_slab_rect(
	parent: Node3D,
	slab_name: String,
	x0: float,
	x1: float,
	z0: float,
	z1: float,
	mat_override: Material = null
) -> void:
	var w: float = x1 - x0
	var d: float = z1 - z0
	if w <= 0.01 or d <= 0.01:
		return
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = slab_name
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(w, d)
	pm.subdivide_width = maxi(1, int(round(w / 2.0)))
	pm.subdivide_depth = maxi(1, int(round(d / 2.0)))
	mi.mesh = pm
	mi.material_override = mat_override if mat_override != null else _mat_wet_floor
	mi.position = Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5)
	parent.add_child(mi)


func _spawn_mm_boxes(parent: Node3D, mm_name: String, box_size: Vector3, xfs: Array[Transform3D], mat: Material, cast_shadows: bool = true) -> void:
	if xfs.is_empty():
		return
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm: BoxMesh = BoxMesh.new()
	bm.size = box_size
	mm.mesh = bm
	mm.instance_count = xfs.size()
	for i: int in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)


func _spawn_mm_cyls(parent: Node3D, mm_name: String, r: float, h: float, xfs: Array[Transform3D], mat: Material, segs: int = 8, cast_shadows: bool = true) -> void:
	if xfs.is_empty():
		return
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = segs
	mm.mesh = cm
	mm.instance_count = xfs.size()
	for i: int in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)


func _add_box_occluder(parent: Node3D, occ_name: String, box_size: Vector3, pos: Vector3) -> OccluderInstance3D:
	var occ: OccluderInstance3D = OccluderInstance3D.new()
	occ.name = occ_name
	var shape: BoxOccluder3D = BoxOccluder3D.new()
	shape.size = box_size
	occ.occluder = shape
	occ.position = pos
	parent.add_child(occ)
	return occ


func _apply_light_distance_fade(light: Light3D, begin_m: float, length_m: float, shadow_m: float = -1.0) -> void:
	light.distance_fade_enabled = true
	light.distance_fade_begin = begin_m
	light.distance_fade_length = length_m
	if shadow_m > 0.0:
		light.distance_fade_shadow = shadow_m


func _st_add_oriented_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ref_n: Vector3) -> void:
	var n: Vector3 = (c - a).cross(b - a)
	if n.dot(ref_n) >= 0.0:
		st.set_uv(Vector2(a.x * 0.25, a.z * 0.25))
		st.add_vertex(a)
		st.set_uv(Vector2(b.x * 0.25, b.z * 0.25))
		st.add_vertex(b)
		st.set_uv(Vector2(c.x * 0.25, c.z * 0.25))
		st.add_vertex(c)
	else:
		st.set_uv(Vector2(a.x * 0.25, a.z * 0.25))
		st.add_vertex(a)
		st.set_uv(Vector2(c.x * 0.25, c.z * 0.25))
		st.add_vertex(c)
		st.set_uv(Vector2(b.x * 0.25, b.z * 0.25))
		st.add_vertex(b)


func _st_add_oriented_quad(st: SurfaceTool, v0: Vector3, v1: Vector3, v2: Vector3, v3: Vector3, ref_n: Vector3) -> void:
	_st_add_oriented_tri(st, v0, v2, v1, ref_n)
	_st_add_oriented_tri(st, v0, v3, v2, ref_n)


func _st_add_lathe(st: SurfaceTool, profile: Array[Vector2], segs: int, outward: bool) -> void:
	for pi: int in range(profile.size() - 1):
		var r0: float = profile[pi].x
		var y0: float = profile[pi].y
		var r1: float = profile[pi + 1].x
		var y1: float = profile[pi + 1].y
		var is_flat: bool = absf(y1 - y0) < 0.0005
		for si: int in range(segs):
			var a0: float = TAU * float(si) / float(segs)
			var a1: float = TAU * float(si + 1) / float(segs)
			var am: float = (a0 + a1) * 0.5
			var p00: Vector3 = Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var p10: Vector3 = Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var p11: Vector3 = Vector3(cos(a1) * r1, y1, sin(a1) * r1)
			var p01: Vector3 = Vector3(cos(a0) * r1, y1, sin(a0) * r1)
			var ref_n: Vector3 = Vector3(0.0, (1.0 if r1 > r0 else -1.0) if outward else (-1.0 if r1 > r0 else 1.0), 0.0) if is_flat else (Vector3(cos(am), 0.0, sin(am)) * (1.0 if outward else -1.0))
			_st_add_oriented_quad(st, p00, p10, p11, p01, ref_n)


func _build_chamfered_panel_mesh(size: Vector3, bevel: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var b: float = clampf(bevel, 0.004, minf(minf(hx, hy), hz) * 0.48)
	var bx: float = hx - b
	var by: float = hy - b
	var bz: float = hz - b

	# 4 rings along Z: back face (-hz), back shoulder (-bz), front shoulder (+bz), front face (+hz)
	var fb: Array[Vector3] = [Vector3(-bx, -by, -hz), Vector3(bx, -by, -hz), Vector3(bx, by, -hz), Vector3(-bx, by, -hz)]
	var sb: Array[Vector3] = [Vector3(-hx, -hy, -bz), Vector3(hx, -hy, -bz), Vector3(hx, hy, -bz), Vector3(-hx, hy, -bz)]
	var sf: Array[Vector3] = [Vector3(-hx, -hy, bz), Vector3(hx, -hy, bz), Vector3(hx, hy, bz), Vector3(-hx, hy, bz)]
	var ff: Array[Vector3] = [Vector3(-bx, -by, hz), Vector3(bx, -by, hz), Vector3(bx, by, hz), Vector3(-bx, by, hz)]

	# Front (+Z) and Back (-Z) flat faces
	_st_add_oriented_quad(st, ff[0], ff[1], ff[2], ff[3], Vector3.BACK)
	_st_add_oriented_quad(st, fb[1], fb[0], fb[3], fb[2], Vector3.FORWARD)

	var side_n: Array[Vector3] = [Vector3.DOWN, Vector3.RIGHT, Vector3.UP, Vector3.LEFT]
	for i: int in range(4):
		var ni: int = (i + 1) % 4
		var sn: Vector3 = side_n[i]
		# Perimeter band between -bz and +bz
		_st_add_oriented_quad(st, sb[i], sb[ni], sf[ni], sf[i], sn)
		# Front 45-deg chamfer
		_st_add_oriented_quad(st, sf[i], sf[ni], ff[ni], ff[i], (sn + Vector3.BACK).normalized())
		# Back 45-deg chamfer
		_st_add_oriented_quad(st, fb[i], fb[ni], sb[ni], sb[i], (sn + Vector3.FORWARD).normalized())

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _add_chamfered_panel(
	parent: Node3D,
	node_name: String,
	size: Vector3,
	pos: Vector3,
	mat: Material,
	bevel: float = 0.018,
	rot_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = _build_chamfered_panel_mesh(size, bevel)
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _build_beveled_sill_mesh(w: float, h: float, d: float, slope_d: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw: float = w * 0.5
	var hd: float = d * 0.5
	var td: float = maxf(hd - slope_d, 0.04)

	var b0: Vector3 = Vector3(-hw, 0.0, hd)
	var b1: Vector3 = Vector3(hw, 0.0, hd)
	var b2: Vector3 = Vector3(hw, 0.0, -hd)
	var b3: Vector3 = Vector3(-hw, 0.0, -hd)
	var t0: Vector3 = Vector3(-hw, h, td)
	var t1: Vector3 = Vector3(hw, h, td)
	var t2: Vector3 = Vector3(hw, h, -td)
	var t3: Vector3 = Vector3(-hw, h, -td)

	_st_add_oriented_quad(st, t0, t1, t2, t3, Vector3.UP)
	_st_add_oriented_quad(st, b0, b1, t1, t0, Vector3(0.0, slope_d, h).normalized())
	_st_add_oriented_quad(st, b2, b3, t3, t2, Vector3(0.0, slope_d, -h).normalized())
	_st_add_oriented_quad(st, b1, b2, t2, t1, Vector3.RIGHT)
	_st_add_oriented_quad(st, b3, b0, t0, t3, Vector3.LEFT)

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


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
	add_static_bolts: bool = true
) -> void:
	var root: Node3D = Node3D.new()
	root.name = p_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	_add_mesh_box(root, "BackingFrame", Vector3(pw + 0.04, ph + 0.04, 0.016), Vector3(0.0, 0.0, 0.008), _mat_dark_steel)
	_add_mesh_box(root, "EtchedFace", Vector3(pw, ph, 0.012), Vector3(0.0, 0.0, 0.018), _mat_plaque)

	if add_static_bolts:
		var to_self: Transform3D = Transform3D.IDENTITY
		var cur: Node = parent
		while cur != null and cur != self:
			if cur is Node3D:
				to_self = (cur as Node3D).transform * to_self
			cur = cur.get_parent()
		var root_xf: Transform3D = to_self * Transform3D(
			Basis.from_euler(Vector3(deg_to_rad(rot_deg.x), deg_to_rad(rot_deg.y), deg_to_rad(rot_deg.z))),
			pos
		)
		var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
		for sx: float in [-1.0, 1.0]:
			for sy: float in [-1.0, 1.0]:
				_brass_bolt_xf.append(root_xf * Transform3D(rot_x90, Vector3(sx * (pw * 0.5 - 0.02), sy * (ph * 0.5 - 0.02), 0.026)))

	var lbl: Label3D = Label3D.new()
	lbl.name = "TitleLabel"
	lbl.text = title_txt
	lbl.font = _get_kremlin_font() if use_kremlin else _get_cyrillic_font()
	lbl.font_size = 44
	var title_fit_ps: float = (pw * 0.88) / maxf(float(title_txt.length()) * 27.5, 1.0)
	lbl.pixel_size = clampf(minf(ph * 0.0096, title_fit_ps), 0.00055, 0.0095)
	lbl.modulate = title_col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#0c0d0c")
	lbl.shaded = true
	lbl.position = Vector3(0.0, ph * 0.16 if not sub_txt.is_empty() else 0.0, 0.028)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var sub: Label3D = Label3D.new()
		sub.name = "SubLabel"
		sub.text = sub_txt
		sub.font = _get_cyrillic_font()
		sub.font_size = 30
		var longest_sub: int = 1
		for line_s: String in sub_txt.split("\n"):
			longest_sub = maxi(longest_sub, line_s.length())
		var sub_fit_ps: float = (pw * 0.88) / maxf(float(longest_sub) * 18.5, 1.0)
		sub.pixel_size = clampf(minf(ph * 0.0070, sub_fit_ps), 0.00045, 0.0068)
		sub.modulate = Color("#e6dec3")
		sub.outline_size = 2
		sub.outline_modulate = Color("#0c0d0c")
		sub.shaded = true
		sub.position = Vector3(0.0, -ph * 0.22, 0.028)
		root.add_child(sub)


# ==============================================================================
# 1. NORTH BIOLOGICAL-SHIELD RADIATION AIRLOCK (Z = -30.0..-36.0)
# ==============================================================================
func _build_radiation_airlock() -> void:
	var al: Node3D = Node3D.new()
	al.name = "NorthRadiationAirlock"
	add_child(al)

	var al_len: float = Z_AIRLOCK_S - Z_AIRLOCK_N  # 6.0m
	var al_cz: float = (Z_AIRLOCK_S + Z_AIRLOCK_N) * 0.5  # -33.0

	# Floor slabs cleanly split around mid-airlock decon drain grate (Z = -33.24..-32.76)
	_add_floor_slab_rect(al, "AirlockFloor_S", -AIRLOCK_HALF_W, AIRLOCK_HALF_W, -32.76, Z_AIRLOCK_S, _mat_airlock_floor)
	_add_floor_slab_rect(al, "AirlockFloor_N", -AIRLOCK_HALF_W, AIRLOCK_HALF_W, Z_AIRLOCK_N, -33.24, _mat_airlock_floor)
	_add_box_proxy("AirlockFloorProxy", Vector3(AIRLOCK_HALF_W * 2.0, 0.40, al_len + 0.6), Vector3(0.0, -0.20, al_cz))

	# Recessed 0.30m-deep decontamination drain sump trench w/ glinting sump water & submerged rusted drain pipe
	_add_mesh_box(al, "AirlockDrainFloor", Vector3(4.36, 0.06, 0.52), Vector3(0.0, -0.30, al_cz), _mat_doorframe_iron)
	_add_mesh_box(al, "AirlockDrainWallS", Vector3(4.36, 0.30, 0.04), Vector3(0.0, -0.15, -32.75), _mat_doorframe_iron)
	_add_mesh_box(al, "AirlockDrainWallN", Vector3(4.36, 0.30, 0.04), Vector3(0.0, -0.15, -33.25), _mat_doorframe_iron)
	var sump_mi: MeshInstance3D = MeshInstance3D.new()
	sump_mi.name = "AirlockDrainSumpWater"
	var spm: PlaneMesh = PlaneMesh.new()
	spm.size = Vector2(4.28, 0.46)
	sump_mi.mesh = spm
	sump_mi.material_override = _mat_sump_water
	sump_mi.position = Vector3(0.0, -0.16, al_cz)
	al.add_child(sump_mi)
	_add_mesh_cyl(al, "AirlockSumpPipeMain", 0.064, 4.24, Vector3(0.0, -0.135, al_cz - 0.06), _mat_doorframe_iron, Vector3(0.0, 0.0, 90.0), 14)
	_add_mesh_cyl(al, "AirlockSumpPipeAux", 0.032, 4.24, Vector3(0.0, -0.145, al_cz + 0.11), _mat_brass, Vector3(0.0, 0.0, 90.0), 10)
	_add_mesh_box(al, "AirlockDrainCurbS", Vector3(4.34, 0.022, 0.055), Vector3(0.0, 0.008, -32.75), _mat_doorframe_iron)
	_add_mesh_box(al, "AirlockDrainCurbN", Vector3(4.34, 0.022, 0.055), Vector3(0.0, 0.008, -33.25), _mat_doorframe_iron)
	for run_z: float in [-32.89, -33.11]:
		_add_mesh_box(al, "AirlockDrainRunner_%d" % int(-run_z * 100.0), Vector3(4.26, 0.016, 0.020), Vector3(0.0, 0.004, run_z), _mat_airlock_grate)

	_add_mesh_box(al, "AirlockCeiling", Vector3(AIRLOCK_HALF_W * 2.0 + 1.0, 0.45, al_len), Vector3(0.0, AIRLOCK_H + 0.225, al_cz), _mat_airlock_ceiling)
	_add_box_proxy("AirlockCeilingProxy", Vector3(AIRLOCK_HALF_W * 2.0 + 0.6, 0.45, al_len), Vector3(0.0, AIRLOCK_H + 0.225, al_cz))

	for side_sign: float in [-1.0, 1.0]:
		var tag: String = "W" if side_sign < 0.0 else "E"
		if side_sign < 0.0:
			_add_mesh_box(al, "AirlockWall_%s" % tag, Vector3(0.55, AIRLOCK_H, al_len), Vector3(side_sign * (AIRLOCK_HALF_W + 0.275), AIRLOCK_H * 0.5, al_cz), _mat_airlock_wall)
			# Heavy concrete floor baseboard kick-curb + weathered matte sea-green dado + dark-steel dado cap rail + dusty ochre stripe
			_add_mesh_box(al, "AirlockBaseboard_%s" % tag, Vector3(0.09, 0.14, al_len), Vector3(side_sign * (AIRLOCK_HALF_W - 0.045), 0.07, al_cz), _mat_airlock_rib)
			_add_mesh_box(al, "AirlockDado_%s" % tag, Vector3(0.04, 1.84, al_len), Vector3(side_sign * (AIRLOCK_HALF_W - 0.02), 1.06, al_cz), _mat_airlock_dado)
			_add_mesh_box(al, "AirlockDadoCapRail_%s" % tag, Vector3(0.068, 0.048, al_len), Vector3(side_sign * (AIRLOCK_HALF_W - 0.034), 1.98, al_cz), _mat_doorframe_iron)
			_add_mesh_box(al, "AirlockStripe_%s" % tag, Vector3(0.048, 0.095, al_len), Vector3(side_sign * (AIRLOCK_HALF_W - 0.024), 2.055, al_cz), _mat_airlock_stripe)
			_add_box_proxy("AirlockWallProxy_%s" % tag, Vector3(0.55, AIRLOCK_H, al_len), Vector3(side_sign * (AIRLOCK_HALF_W + 0.275), AIRLOCK_H * 0.5, al_cz))
			_add_box_occluder(al, "AirlockWallOcc_%s" % tag, Vector3(0.32, AIRLOCK_H - 0.12, al_len - 0.16), Vector3(side_sign * (AIRLOCK_HALF_W + 0.275), AIRLOCK_H * 0.5, al_cz))
		else:
			# East Airlock wall split cleanly around Elevator Portal (Z = -34.86..-33.62, Y = 0.0..2.38)
			var seg_defs: Array[Array] = [
				["S", ELEV_PORTAL_Z_MAX, Z_AIRLOCK_S],
				["N", Z_AIRLOCK_N, ELEV_PORTAL_Z_MIN],
			]
			for sdef: Array in seg_defs:
				var stag: String = str(sdef[0])
				var sz0: float = float(sdef[1])
				var sz1: float = float(sdef[2])
				var slen: float = sz1 - sz0
				var scz: float = (sz0 + sz1) * 0.5
				_add_mesh_box(al, "AirlockWall_E_%s" % stag, Vector3(0.55, AIRLOCK_H, slen), Vector3(AIRLOCK_HALF_W + 0.275, AIRLOCK_H * 0.5, scz), _mat_airlock_wall)
				_add_mesh_box(al, "AirlockBaseboard_E_%s" % stag, Vector3(0.09, 0.14, slen), Vector3(AIRLOCK_HALF_W - 0.045, 0.07, scz), _mat_airlock_rib)
				_add_mesh_box(al, "AirlockDado_E_%s" % stag, Vector3(0.04, 1.84, slen), Vector3(AIRLOCK_HALF_W - 0.02, 1.06, scz), _mat_airlock_dado)
				_add_mesh_box(al, "AirlockDadoCapRail_E_%s" % stag, Vector3(0.068, 0.048, slen), Vector3(AIRLOCK_HALF_W - 0.034, 1.98, scz), _mat_doorframe_iron)
				_add_mesh_box(al, "AirlockStripe_E_%s" % stag, Vector3(0.048, 0.095, slen), Vector3(AIRLOCK_HALF_W - 0.024, 2.055, scz), _mat_airlock_stripe)
				_add_box_proxy("AirlockWallProxy_E_%s" % stag, Vector3(0.55, AIRLOCK_H, slen), Vector3(AIRLOCK_HALF_W + 0.275, AIRLOCK_H * 0.5, scz))
				_add_box_occluder(al, "AirlockWallOcc_E_%s" % stag, Vector3(0.32, AIRLOCK_H - 0.12, slen - 0.12), Vector3(AIRLOCK_HALF_W + 0.275, AIRLOCK_H * 0.5, scz))
			var el_w: float = ELEV_PORTAL_Z_MAX - ELEV_PORTAL_Z_MIN
			var el_cz: float = (ELEV_PORTAL_Z_MIN + ELEV_PORTAL_Z_MAX) * 0.5
			var el_lh: float = AIRLOCK_H - ELEV_PORTAL_H
			var el_lcy: float = ELEV_PORTAL_H + el_lh * 0.5
			_add_mesh_box(al, "AirlockWall_E_ElevLintel", Vector3(0.55, el_lh, el_w), Vector3(AIRLOCK_HALF_W + 0.275, el_lcy, el_cz), _mat_airlock_wall)
			_add_box_proxy("AirlockWallProxy_E_ElevLintel", Vector3(0.55, el_lh, el_w), Vector3(AIRLOCK_HALF_W + 0.275, el_lcy, el_cz))
			_add_box_occluder(al, "AirlockWallOcc_E_ElevLintel", Vector3(0.32, el_lh - 0.12, el_w - 0.08), Vector3(AIRLOCK_HALF_W + 0.275, el_lcy, el_cz))

	# Recessed Ceiling Structural Ribs, Bolted Bottom Flanges, Corner Haunches & Matching Slim Wall Pilasters
	# Symmetric 4-rib layout frames 3 clean bays centered at Z=-31.80, -33.00 (decon), -34.20 (interlock/alarm), zero banner or prop occlusion!
	var rot_z90: Basis = Basis(Vector3.FORWARD, PI * 0.5)
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	var rib_zs: Array[float] = [-31.25, -32.35, -33.65, -34.75]
	for r_idx: int in range(rib_zs.size()):
		var rz: float = rib_zs[r_idx]
		_add_mesh_box(al, "AirlockCeilRib_%d" % r_idx, Vector3(AIRLOCK_HALF_W * 2.0 + 0.04, 0.22, 0.22), Vector3(0.0, AIRLOCK_H - 0.11, rz), _mat_airlock_rib)
		_add_mesh_box(al, "AirlockCeilRibFlange_%d" % r_idx, Vector3(AIRLOCK_HALF_W * 2.0 - 0.10, 0.034, 0.26), Vector3(0.0, AIRLOCK_H - 0.228, rz), _mat_doorframe_iron)
		for side_sign: float in [-1.0, 1.0]:
			var tag: String = "W" if side_sign < 0.0 else "E"
			# Slim architectural wall pilaster (omit East pilasters 2 & 3 to leave elevator portal jambs unobstructed)
			if not (side_sign > 0.0 and (r_idx == 2 or r_idx == 3)):
				_add_mesh_box(al, "AirlockPilaster_%s_%d" % [tag, r_idx], Vector3(0.14, AIRLOCK_H - 0.16, 0.22), Vector3(side_sign * (AIRLOCK_HALF_W - 0.07), (AIRLOCK_H - 0.16) * 0.5, rz), _mat_airlock_rib)
				_add_mesh_box(al, "AirlockPilasterBase_%s_%d" % [tag, r_idx], Vector3(0.18, 0.28, 0.26), Vector3(side_sign * (AIRLOCK_HALF_W - 0.09), 0.14, rz), _mat_doorframe_iron)
			# 45-degree structural ceiling-to-wall haunch knee bracket
			_add_mesh_box(al, "AirlockHaunch_%s_%d" % [tag, r_idx], Vector3(0.32, 0.13, 0.20), Vector3(side_sign * (AIRLOCK_HALF_W - 0.17), AIRLOCK_H - 0.30, rz), _mat_doorframe_iron, Vector3(0.0, 0.0, side_sign * 42.0))
			_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(side_sign * (AIRLOCK_HALF_W - 0.42), AIRLOCK_H - 0.255, rz)))

	# Overhead West Galvanized Exhaust Vent Duct w/ Bolted Flanges & Louver Intake Grilles
	_add_mesh_box(al, "AirlockWestVentDuct", Vector3(0.46, 0.30, al_len - 0.90), Vector3(-1.68, 3.22, al_cz), _mat_airlock_duct)
	for vz: float in [-31.40, -33.00, -34.60]:
		_add_mesh_box(al, "AirlockVentFlange_%d" % int(-vz * 10.0), Vector3(0.52, 0.36, 0.05), Vector3(-1.68, 3.22, vz), _mat_doorframe_iron)
		_add_mesh_cyl(al, "AirlockVentHanger_%d" % int(-vz * 10.0), 0.012, 0.26, Vector3(-1.46, 3.47, vz), _mat_doorframe_iron, Vector3.ZERO, 8)
	for gz: float in [-32.20, -33.80]:
		_add_mesh_box(al, "AirlockVentGrilleFrame_%d" % int(-gz * 10.0), Vector3(0.03, 0.20, 0.44), Vector3(-1.44, 3.22, gz), _mat_doorframe_iron)
		for li: int in range(5):
			_add_mesh_box(al, "AirlockVentGrilleSlat_%d_%d" % [int(-gz * 10.0), li], Vector3(0.025, 0.018, 0.40), Vector3(-1.43, 3.15 + float(li) * 0.035, gz), _mat_airlock_duct, Vector3(0.0, 0.0, -25.0))

	# Overhead East Perforated Cable Tray + 3 Bundled Armored Power Cables & Wall Brackets
	_add_mesh_box(al, "AirlockEastCableTrayFloor", Vector3(0.42, 0.026, al_len - 0.90), Vector3(1.68, 3.18, al_cz), _mat_airlock_grate)
	_add_mesh_box(al, "AirlockEastCableTrayLipIn", Vector3(0.024, 0.075, al_len - 0.90), Vector3(1.48, 3.21, al_cz), _mat_doorframe_iron)
	_add_mesh_box(al, "AirlockEastCableTrayLipOut", Vector3(0.024, 0.075, al_len - 0.90), Vector3(1.88, 3.21, al_cz), _mat_doorframe_iron)
	for ci: int in range(3):
		var cx_c: float = 1.56 + float(ci) * 0.11
		var cmat: Material = _mat_rubber if ci != 1 else _mat_door_crimson
		_add_mesh_cyl(al, "AirlockTrayCable_%d" % ci, 0.024, al_len - 0.95, Vector3(cx_c, 3.215, al_cz), cmat, Vector3(90.0, 0.0, 0.0), 10)
	for tz: float in [-31.40, -33.00, -34.60]:
		_add_mesh_box(al, "AirlockTrayBracket_%d" % int(-tz * 10.0), Vector3(0.56, 0.04, 0.06), Vector3(1.84, 3.15, tz), _mat_doorframe_iron)
		_add_mesh_cyl(al, "AirlockTrayRod_%d" % int(-tz * 10.0), 0.012, 0.42, Vector3(1.50, 3.39, tz), _mat_doorframe_iron, Vector3.ZERO, 8)

	# Mid-tunnel drain grate slats
	var grate_xf: Array[Transform3D] = []
	var gx: float = -2.08
	while gx <= 2.08:
		grate_xf.append(Transform3D(Basis.IDENTITY, Vector3(gx, 0.010, al_cz)))
		gx += 0.12
	_spawn_mm_boxes(al, "AirlockDrainGratesMM", Vector3(0.024, 0.016, 0.44), grate_xf, _mat_airlock_grate, false)

	# Overhead Personnel Decontamination Shower Pipe Manifold (GOST Blue Feed + 3 Brass Shower Roses + Isolation Valve + Pull-Rod)
	_add_mesh_cyl(al, "DeconManifoldHeaderZ", 0.032, 2.10, Vector3(0.0, 3.30, al_cz), _mat_galvanized, Vector3(90.0, 0.0, 0.0), 14)
	_add_mesh_cyl(al, "DeconManifoldBandN", 0.036, 0.24, Vector3(0.0, 3.30, al_cz - 0.44), _mat_gost_blue, Vector3(90.0, 0.0, 0.0), 14)
	_add_mesh_cyl(al, "DeconManifoldBandS", 0.036, 0.24, Vector3(0.0, 3.30, al_cz + 0.44), _mat_gost_blue, Vector3(90.0, 0.0, 0.0), 14)
	_add_mesh_cyl(al, "DeconSupplyCrossPipe", 0.028, 2.22, Vector3(1.08, 3.30, al_cz), _mat_galvanized, Vector3(0.0, 0.0, 90.0), 14)
	_add_mesh_cyl(al, "DeconSupplyWallDrop", 0.028, 1.38, Vector3(2.12, 2.62, al_cz), _mat_galvanized, Vector3.ZERO, 14)
	_add_mesh_cyl(al, "DeconSupplyDropBand", 0.033, 0.26, Vector3(2.12, 2.62, al_cz), _mat_gost_blue, Vector3.ZERO, 14)
	# Brass gate valve & red handwheel on East decon supply pipe + emergency pull-rod triangle handle
	_add_mesh_cyl(al, "DeconValveBody", 0.052, 0.11, Vector3(2.12, 2.22, al_cz), _mat_brass, Vector3.ZERO, 14)
	_add_mesh_cyl(al, "DeconValveStem", 0.015, 0.11, Vector3(2.04, 2.22, al_cz), _mat_brass, Vector3(0.0, 0.0, 90.0), 10)
	_add_mesh_torus(al, "DeconValveWheel", 0.068, 0.088, Vector3(1.98, 2.22, al_cz), _mat_alarm_red, Vector3(0.0, 0.0, 90.0), 18, 8)
	_add_mesh_cyl(al, "DeconPullRod", 0.008, 0.92, Vector3(1.94, 2.78, al_cz + 0.18), _mat_stainless, Vector3.ZERO, 8)
	_add_mesh_box(al, "DeconPullHandle", Vector3(0.024, 0.10, 0.12), Vector3(1.94, 2.30, al_cz + 0.18), _mat_hazard_yellow)
	for nz: float in [-32.22, -33.00, -33.78]:
		var ntag: int = int(-nz * 100.0)
		_add_mesh_cyl(al, "DeconTeeCollar_%d" % ntag, 0.044, 0.09, Vector3(0.0, 3.30, nz), _mat_cast_iron, Vector3(90.0, 0.0, 0.0), 12)
		_add_mesh_cyl(al, "DeconDropPipe_%d" % ntag, 0.020, 0.22, Vector3(0.0, 3.19, nz), _mat_galvanized, Vector3.ZERO, 12)
		_add_mesh_cyl(al, "DeconShowerNeck_%d" % ntag, 0.042, 0.05, Vector3(0.0, 3.09, nz), _mat_brass, Vector3.ZERO, 16)
		_add_mesh_cyl(al, "DeconShowerBell_%d" % ntag, 0.115, 0.055, Vector3(0.0, 3.04, nz), _mat_brass, Vector3.ZERO, 20)
		_add_mesh_cyl(al, "DeconShowerFace_%d" % ntag, 0.098, 0.012, Vector3(0.0, 3.01, nz), _mat_dark_steel, Vector3.ZERO, 16)

	# Horizontal Armored Wall Conduit Runs & Junction Boxes along East & West Airlock Walls
	for side_sign: float in [-1.0, 1.0]:
		var tag: String = "W" if side_sign < 0.0 else "E"
		var wx: float = side_sign * (AIRLOCK_HALF_W - 0.04)
		var c_heights: Array[float] = [2.46, 2.60]
		if side_sign > 0.0:
			c_heights = [2.84, 2.96]
		var jb_y: float = 2.53 if side_sign < 0.0 else 2.90
		for cy_c: float in c_heights:
			_add_mesh_cyl(al, "AirlockWallConduit_%s_%d" % [tag, int(cy_c * 100.0)], 0.016, al_len - 0.85, Vector3(wx, cy_c, al_cz), _mat_galvanized, Vector3(90.0, 0.0, 0.0), 10)
		for jz: float in [-31.40, -34.60]:
			_add_mesh_box(al, "AirlockWallJBox_%s_%d" % [tag, int(-jz * 10.0)], Vector3(0.08, 0.18, 0.16), Vector3(side_sign * (AIRLOCK_HALF_W - 0.04), jb_y, jz), _mat_cast_iron)
			_bolt_xf.append(Transform3D(rot_z90, Vector3(side_sign * (AIRLOCK_HALF_W - 0.085), jb_y, jz)))

	# West Wall Mounted Radiation Interlock & Airlock Control Panel ("ШЛЮЗ-84 • БЛОКИРОВКА") centered in clear North bay Z = -34.20 (between pilasters at -33.65 & -34.75!)
	var ctrl_dial_a: ImageTexture = _make_dp_dial_texture(0.28, 0.72)
	var ctrl_dial_b: ImageTexture = _make_dp_dial_texture(0.64, 0.78)
	var ctrl: Node3D = Node3D.new()
	ctrl.name = "AirlockInterlockControlCabinet"
	ctrl.position = Vector3(-AIRLOCK_HALF_W + 0.02, 1.48, -34.20)
	ctrl.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	al.add_child(ctrl)
	_add_chamfered_panel(ctrl, "CabinetBody", Vector3(0.68, 0.92, 0.18), Vector3(0.0, 0.0, 0.09), _mat_olive_steel, 0.018)
	_add_mesh_box(ctrl, "CabinetVisor", Vector3(0.72, 0.045, 0.24), Vector3(0.0, 0.47, 0.12), _mat_doorframe_iron)
	_add_mesh_box(ctrl, "CabinetRecessFace", Vector3(0.58, 0.74, 0.024), Vector3(0.0, -0.02, 0.182), _mat_doorframe_iron)
	# Twin backlit phosphor pressure/radiation gauges
	for gi: int in range(2):
		var gx_d: float = -0.14 if gi == 0 else 0.14
		var dtex: ImageTexture = ctrl_dial_a if gi == 0 else ctrl_dial_b
		_add_mesh_box(ctrl, "GaugeBezel_%d" % gi, Vector3(0.21, 0.20, 0.028), Vector3(gx_d, 0.16, 0.195), _mat_doorframe_iron)
		_add_textured_quad(ctrl, "GaugeFace_%d" % gi, Vector2(0.16, 0.15), Vector3(gx_d, 0.16, 0.212), Vector3.ZERO, dtex, Color("#33ff66"), 1.50)
	# Three glowing interlock jewel lamps + Bakelite toggle switches & rotary selector
	var jmats: Array[Material] = [_mat_beacon_red, _mat_amber_glow, _mat_phosphor_glow]
	for ji: int in range(3):
		var jx: float = -0.16 + float(ji) * 0.16
		_add_mesh_cyl(ctrl, "StatusBezel_%d" % ji, 0.024, 0.024, Vector3(jx, -0.04, 0.196), _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
		_add_mesh_cyl(ctrl, "StatusJewel_%d" % ji, 0.017, 0.028, Vector3(jx, -0.04, 0.204), jmats[ji], Vector3(90.0, 0.0, 0.0), 12)
	for ti: int in range(2):
		var tx: float = -0.14 + float(ti) * 0.28
		_add_mesh_cyl(ctrl, "ToggleBase_%d" % ti, 0.022, 0.02, Vector3(tx, -0.22, 0.196), _mat_doorframe_iron, Vector3(90.0, 0.0, 0.0), 10)
		_add_mesh_cyl(ctrl, "ToggleShaft_%d" % ti, 0.008, 0.075, Vector3(tx, -0.20, 0.228), _mat_stainless, Vector3(58.0, 0.0, 0.0), 8)
		_add_mesh_cyl(ctrl, "ToggleKnob_%d" % ti, 0.015, 0.022, Vector3(tx, -0.18, 0.256), _mat_door_crimson if ti == 0 else _mat_bakelite, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_cyl(ctrl, "RotarySelector", 0.030, 0.035, Vector3(0.0, -0.22, 0.204), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 12)
	_add_plaque(ctrl, "InterlockCabinetPlaque", Vector3(0.0, 0.35, 0.184), Vector3.ZERO, 0.54, 0.11, "ШЛЮЗ-84  •  БЛОКИРОВКА", "ДАВЛЕНИЕ И ГАММА-ФОН", Color("#e0a626"), false)
	# Twin steel conduits running up from cabinet into wall conduit trunk
	for cx_c: float in [-0.16, 0.16]:
		_add_mesh_cyl(ctrl, "CabConduitUp_%d" % int(cx_c * 100.0), 0.018, 0.62, Vector3(cx_c, 0.77, 0.07), _mat_airlock_duct, Vector3.ZERO, 10)
		_add_mesh_cyl(ctrl, "CabConduitDown_%d" % int(cx_c * 100.0), 0.018, 1.02, Vector3(cx_c, -0.97, 0.07), _mat_airlock_duct, Vector3.ZERO, 10)

	# Relocated Emergency Manual Radiation Alarm Pull Box ("ТРЕВОГА") + Dosimetry Procedure Plaque to Reactor Hall South wall (clear of East elevator portal!)
	var alarm_box: Node3D = Node3D.new()
	alarm_box.name = "AirlockEastAlarmStation"
	alarm_box.position = Vector3(3.10, 1.46, Z_AIRLOCK_N - 0.03)
	alarm_box.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	al.add_child(alarm_box)
	_add_mesh_box(alarm_box, "AlarmBackBoard", Vector3(0.72, 0.88, 0.028), Vector3(0.0, 0.08, 0.014), _mat_doorframe_iron)
	_add_chamfered_panel(alarm_box, "AlarmPullHousing", Vector3(0.22, 0.30, 0.10), Vector3(-0.20, -0.04, 0.068), _mat_door_crimson, 0.012)
	_add_mesh_box(alarm_box, "AlarmGlassPane", Vector3(0.13, 0.13, 0.018), Vector3(-0.20, -0.04, 0.120), _mat_viewport_glass)
	_add_mesh_cyl(alarm_box, "AlarmStatusJewel", 0.015, 0.022, Vector3(-0.20, 0.08, 0.122), _mat_beacon_red, Vector3(90.0, 0.0, 0.0), 10)
	_add_plaque(alarm_box, "AlarmPullSign", Vector3(-0.20, 0.25, 0.028), Vector3.ZERO, 0.24, 0.095, "ТРЕВОГА", "ВЫЗОВ", Color("#ff4c3b"), false)
	# Right side: cleanly separated Soviet Decon Instruction Plate + Bakelite Intercom Handset
	_add_plaque(alarm_box, "DeconRulesSign", Vector3(0.16, 0.20, 0.028), Vector3.ZERO, 0.34, 0.20, "ДЕЗАКТИВАЦИЯ", "1. КОНТРОЛЬ РЗБ-04\n2. ДУШ 30 СЕК", Color("#e6dec3"), false)
	_add_mesh_box(alarm_box, "AirlockIntercomBox", Vector3(0.21, 0.24, 0.085), Vector3(0.16, -0.14, 0.066), _mat_bakelite)
	_add_mesh_cyl(alarm_box, "AirlockIntercomGrid", 0.052, 0.020, Vector3(0.16, -0.09, 0.112), _mat_stainless, Vector3(90.0, 0.0, 0.0), 14)
	_add_mesh_cyl(alarm_box, "AirlockIntercomLamp", 0.013, 0.020, Vector3(0.20, -0.20, 0.112), _mat_amber_glow, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_cyl(alarm_box, "AlarmConduitUp", 0.016, 0.68, Vector3(-0.20, 0.78, 0.045), _mat_airlock_duct, Vector3.ZERO, 10)
	_add_mesh_cyl(alarm_box, "IntercomConduitUp", 0.016, 0.68, Vector3(0.16, 0.78, 0.045), _mat_airlock_duct, Vector3.ZERO, 10)

	# Twin Upgraded РЗБ-04 Airlock Radiation Pillars (X = ±1.76, leaving wide 3.16m center walkthrough!)
	var rzb_dial_tex: ImageTexture = _make_dp_dial_texture(0.36, 0.72)
	for side_sign: float in [-1.0, 1.0]:
		var tag: String = "W" if side_sign < 0.0 else "E"
		var rzb_x: float = side_sign * 1.76
		var rzb: Node3D = Node3D.new()
		rzb.name = "AirlockRZB_%s" % tag
		rzb.position = Vector3(rzb_x, 0.0, al_cz)
		al.add_child(rzb)

		_add_mesh_box(rzb, "AnchorBasePlate", Vector3(0.42, 0.032, 0.50), Vector3(0.0, 0.016, 0.0), _mat_doorframe_iron)
		for bx: float in [-0.17, 0.17]:
			for bz: float in [-0.21, 0.21]:
				_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(rzb_x + bx, 0.040, al_cz + bz)))
		_add_mesh_box(rzb, "BaseSkirt", Vector3(0.34, 0.14, 0.42), Vector3(0.0, 0.10, 0.0), _mat_doorframe_iron)
		_add_mesh_box(rzb, "MainBody", Vector3(0.28, 2.02, 0.36), Vector3(0.0, 1.18, 0.0), _mat_blast_door_armor)
		_add_mesh_box(rzb, "TopHood", Vector3(0.32, 0.18, 0.40), Vector3(0.0, 2.28, 0.0), _mat_doorframe_iron)
		for cx_s: float in [-1.0, 1.0]:
			for cz_s: float in [-1.0, 1.0]:
				_add_mesh_box(rzb, "CornerGuard_%d_%d" % [int(cx_s), int(cz_s)], Vector3(0.032, 1.98, 0.032), Vector3(cx_s * 0.138, 1.18, cz_s * 0.178), _mat_door_chevron)

		for fz_s: float in [-1.0, 1.0]:
			for li: int in range(7):
				var ly: float = 0.74 + float(li) * 0.085
				_add_mesh_box(rzb, "Louver_%d_%d" % [int(fz_s), li], Vector3(0.20, 0.022, 0.020), Vector3(0.0, ly, fz_s * 0.182), _mat_doorframe_iron, Vector3(fz_s * -24.0, 0.0, 0.0))

		var in_dir: float = -side_sign
		var in_rot_y: float = -90.0 if side_sign > 0.0 else 90.0
		_add_mesh_box(rzb, "MeterFrame", Vector3(0.032, 0.24, 0.24), Vector3(in_dir * 0.145, 1.70, 0.0), _mat_doorframe_iron)
		_add_textured_quad(rzb, "MeterFace", Vector2(0.16, 0.16), Vector3(in_dir * 0.164, 1.70, 0.0), Vector3(0.0, in_rot_y, 0.0), rzb_dial_tex, Color("#33ff66"), 1.35)
		_add_mesh_cyl(rzb, "GreenReadyJewel", 0.016, 0.024, Vector3(in_dir * 0.15, 1.90, -0.06), _mat_phosphor_glow, Vector3(0.0, 0.0, 90.0), 12)
		_add_mesh_cyl(rzb, "RedAlarmJewel", 0.016, 0.024, Vector3(in_dir * 0.15, 1.90, 0.06), _mat_beacon_red, Vector3(0.0, 0.0, 90.0), 12)
		_add_mesh_box(rzb, "HandProbePocket", Vector3(0.05, 0.22, 0.24), Vector3(in_dir * 0.132, 1.20, 0.0), _mat_bakelite)
		_add_mesh_box(rzb, "HandProbeGrid", Vector3(0.016, 0.16, 0.18), Vector3(in_dir * 0.158, 1.20, 0.0), _mat_brass)
		_add_plaque(rzb, "RZBPlate", Vector3(in_dir * 0.142, 2.06, 0.0), Vector3(0.0, in_rot_y, 0.0), 0.28, 0.09, "РЗБ-04", "КОНТРОЛЬ", Color("#e0a626"), false)

		_add_mesh_box(rzb, "TopJBox", Vector3(0.16, 0.12, 0.16), Vector3(0.0, 2.43, 0.0), _mat_doorframe_iron)
		_add_mesh_cyl(rzb, "TopConduit", 0.022, 1.12, Vector3(0.0, 3.00, 0.0), _mat_airlock_duct, Vector3.ZERO, 10)
		_add_box_proxy("AirlockRZBProxy_%s" % tag, Vector3(0.36, 2.38, 0.42), Vector3(rzb_x, 1.19, al_cz))

	# Physical 3D Caged Industrial Ceiling Bulkhead Luminaires (ALL 3 unified dim warm tungsten #eda962!)
	_add_airlock_caged_lamp(al, "AirlockBulkheadLamp_S", Vector3(0.0, AIRLOCK_H - 0.05, -31.80), _mat_lamp_bulb)
	_add_airlock_caged_lamp(al, "AirlockBulkheadLamp_Mid", Vector3(0.0, AIRLOCK_H - 0.05, -33.00), _mat_lamp_bulb)
	_add_airlock_caged_lamp(al, "AirlockBulkheadLamp_N", Vector3(0.0, AIRLOCK_H - 0.05, -34.20), _mat_lamp_bulb)

	# Hero Reinforced Blast Doorframes + Synchronized Twin-Leaf Interlocking Radiation Blast Doors ("ГЕРМОЗАТВОР ЦЗ")
	# Left leaf hinged at X=-1.55 (+1.56m wide) + Right leaf hinged at X=+1.55 (-1.56m wide) seal FULL 3.10m portal when closed!
	for d_idx: int in range(2):
		var door_z: float = -30.40 if d_idx == 0 else -35.62
		var open_deg: float = 80.0 if d_idx == 0 else 82.0
		_build_airlock_blast_doorframe(al, d_idx, door_z)
		var built_leaves: Array[Dictionary] = []
		for leaf_i: int in range(2):
			built_leaves.append(_build_airlock_blast_door_leaf(al, d_idx, leaf_i, door_z, open_deg))

		_airlock_doors.append({
			"door_z": door_z,
			"pivot": built_leaves[0]["pivot"],
			"wheel": built_leaves[0]["wheel"],
			"collider": built_leaves[0]["collider"],
			"wheel_collider": built_leaves[0]["wheel_collider"],
			"pivot_r": built_leaves[1]["pivot"],
			"wheel_r": built_leaves[1]["wheel"],
			"collider_r": built_leaves[1]["collider"],
			"wheel_collider_r": built_leaves[1]["wheel_collider"],
			"open_frac": clampf(open_deg / AIRLOCK_DOOR_MAX_DEG, 0.0, 1.0),
			"prev_rot_deg": open_deg,
			"ang_vel_smoothed": 0.0,
			"drag_hiss_armed": open_deg < 5.0,
			"tween": null,
			"tween_r": null,
			"wheel_tween": null,
			"wheel_tween_r": null,
			"sfx_tween": null,
			"sfx_player": null,
			"sfx_poly": null,
			"hinge_player": null,
		})

	if not Engine.is_editor_hint():
		_door_rng.randomize()
		TurbineHallAudioRig3D.ensure_hall_reverb_bus()
		_door_wheel_streams = _load_airlock_variants(PATH_DOOR_WHEEL_SPIN)
		_door_bolt_streams = _load_airlock_variants(PATH_DOOR_BOLT_UNLATCH)
		_door_seal_streams = _load_airlock_variants(PATH_DOOR_SEAL_HISS)
		_door_hinge_stream = _load_airlock_loop(PATH_DOOR_HINGE_LOOP)
		_door_slam_streams = _load_airlock_variants(PATH_DOOR_SLAM)
		_door_stop_streams = _load_airlock_variants(PATH_DOOR_STOP)
		_door_blocked_streams = _load_airlock_variants(PATH_DOOR_BLOCKED)

		var playback_ok: bool = TurbineHallAudioRig3D.is_audio_playback_supported()
		var bus_name: StringName = _resolve_airlock_bus()
		for d_i: int in range(_airlock_doors.size()):
			var d_entry: Dictionary = _airlock_doors[d_i]
			var dz: float = float(d_entry.get("door_z", -30.40))
			var poly: AudioStreamPolyphonic = AudioStreamPolyphonic.new()
			poly.polyphony = 8
			var sp: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
			sp.name = "AirlockBlastDoorPolySFX_%d" % d_i
			sp.position = Vector3(0.0, 1.45, dz)
			sp.stream = poly
			sp.bus = bus_name
			sp.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
			sp.unit_size = 3.2
			sp.max_distance = 24.0
			sp.volume_db = 0.0
			al.add_child(sp)
			if playback_ok:
				sp.play()

			var hp: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
			hp.name = "AirlockBlastDoorHingeLoop_%d" % d_i
			hp.position = Vector3(0.0, 1.45, dz)
			hp.stream = _door_hinge_stream
			hp.bus = bus_name
			hp.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
			hp.unit_size = 3.2
			hp.max_distance = 24.0
			hp.volume_db = -60.0
			hp.pitch_scale = 0.90
			al.add_child(hp)

			d_entry["sfx_poly"] = poly
			d_entry["sfx_player"] = sp
			d_entry["hinge_player"] = hp

	# Subtle Analytical Gaussian Dust Motes Drifting Gently Inside the Spawn Airlock (zero square quads, zero Texture RIDs!)
	var dust_sh: Shader = load("res://modules/turbine_hall/shaders/dust_mote_soft.gdshader") as Shader
	if dust_sh != null:
		var mist: GPUParticles3D = GPUParticles3D.new()
		mist.name = "AirlockAtmosphericMist"
		mist.position = Vector3(0.0, 1.60, al_cz)
		mist.amount = 24
		mist.lifetime = 7.5
		mist.visibility_aabb = AABB(Vector3(-2.2, -1.6, -3.0), Vector3(4.4, 3.2, 6.0))
		var mpm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		mpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		mpm.emission_box_extents = Vector3(1.35, 1.05, 1.95)
		mpm.direction = Vector3(0.0, -0.05, 0.02)
		mpm.spread = 38.0
		mpm.initial_velocity_min = 0.02
		mpm.initial_velocity_max = 0.07
		mpm.gravity = Vector3(0.0, -0.004, 0.0)
		mpm.scale_min = 0.65
		mpm.scale_max = 1.15
		mpm.color = Color(0.94, 0.78, 0.56, 0.36)
		mist.process_material = mpm
		var mat_mist: ShaderMaterial = ShaderMaterial.new()
		mat_mist.shader = dust_sh
		mat_mist.set_shader_parameter("brightness", 0.28)
		var mqm: QuadMesh = QuadMesh.new()
		mqm.size = Vector2(0.022, 0.022)
		mqm.material = mat_mist
		mist.draw_pass_1 = mqm
		al.add_child(mist)
		_vfx_emitters.append(mist)

	# Forward+ Damp, Hazard Threshold & Oil Seepage Decals Inside North Airlock
	_build_airlock_decals(al)

	# Hero Portal Plaques mounted flush on Stepped Steel Lintel Headers (100% clear of ceiling ribs, zero wall embedding!)
	_add_plaque(al, "TurbineToReactorBanner", Vector3(0.0, 3.48, -29.92), Vector3.ZERO, 2.40, 0.34, "CENTRAL HALL  •  RBMK-1000", "ЦЕНТРАЛЬНЫЙ ЗАЛ  •  ЗОНА СТРОГОГО РЕЖИМА", Color("#e0a626"), true)
	for bx_br: float in [-0.92, 0.92]:
		_add_mesh_box(al, "BannerMountPost_%d" % int(bx_br * 100.0), Vector3(0.06, 0.16, 0.06), Vector3(bx_br, 3.29, -29.93), _mat_doorframe_iron)
	# Inside airlock facing +Z (flush on North header face at Y = 3.14 -> 100% visible below ceiling ribs from spawn at Z = -33.0!)
	_add_plaque(al, "AirlockNorthPortalBanner", Vector3(0.0, 3.14, -35.152), Vector3.ZERO, 2.10, 0.24, "SCHEMA E  •  UNIT 4", "СХЕМА «Е»  •  БЛОК №4", Color("#e0a626"), true)
	# Inside airlock facing -Z (flush on South header face at Y = 3.14 -> 100% visible when walking South toward Turbine Hall!)
	_add_plaque(al, "AirlockSouthReturnBanner", Vector3(0.0, 3.14, -30.835), Vector3(0.0, 180.0, 0.0), 2.06, 0.24, "TURBINE HALL  •  SECTOR 84", "МАШИННЫЙ ЗАЛ  •  СЕКТОР 84", Color("#e0a626"), true)
	# Reactor Hall side facing -Z above North Airlock exit
	_add_plaque(al, "ReactorSideAirlockBanner", Vector3(0.0, 3.46, -36.08), Vector3(0.0, 180.0, 0.0), 2.28, 0.30, "RADIATION AIRLOCK  •  04", "САНШЛЮЗ  •  ДЕЗАКТИВАЦИЯ", Color("#e0a626"), true)
	_bolt_xf.append(Transform3D(rot_x90, Vector3(-1.02, 3.14, -35.14)))
	_bolt_xf.append(Transform3D(rot_x90, Vector3(1.02, 3.14, -35.14)))


func _add_airlock_caged_lamp(parent: Node3D, l_name: String, pos: Vector3, bulb_mat: Material) -> void:
	var lamp: Node3D = Node3D.new()
	lamp.name = l_name
	lamp.position = pos
	parent.add_child(lamp)
	_add_mesh_box(lamp, "MountPlate", Vector3(0.32, 0.035, 0.56), Vector3(0.0, 0.02, 0.0), _mat_cast_iron)
	_add_chamfered_panel(lamp, "LampHousing", Vector3(0.24, 0.07, 0.48), Vector3(0.0, -0.025, 0.0), _mat_dark_steel, 0.015)
	var bulb: MeshInstance3D = _add_mesh_box(lamp, "FrostedDiffuser", Vector3(0.16, 0.055, 0.38), Vector3(0.0, -0.072, 0.0), bulb_mat)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Cast-iron wire protective cage bars around diffuser
	for cz: float in [-0.16, -0.055, 0.055, 0.16]:
		var rib: MeshInstance3D = _add_mesh_box(lamp, "CageRib_%d" % int(cz * 100.0), Vector3(0.20, 0.012, 0.012), Vector3(0.0, -0.106, cz), _mat_cast_iron)
		rib.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for cx: float in [-0.085, 0.0, 0.085]:
		var bar: MeshInstance3D = _add_mesh_box(lamp, "CageBar_%d" % int(cx * 100.0), Vector3(0.012, 0.012, 0.42), Vector3(cx, -0.106, 0.0), _mat_cast_iron)
		bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _add_airlock_interlock_box(parent: Node3D, box_name: String, pos: Vector3, rot_deg: Vector3) -> void:
	var ib: Node3D = Node3D.new()
	ib.name = box_name
	ib.position = pos
	ib.rotation_degrees = rot_deg
	parent.add_child(ib)
	_add_chamfered_panel(ib, "InterlockHousing", Vector3(0.22, 0.34, 0.095), Vector3(0.0, 0.0, 0.048), _mat_cast_iron, 0.012)
	_add_mesh_box(ib, "InterlockHood", Vector3(0.24, 0.024, 0.13), Vector3(0.0, 0.17, 0.065), _mat_dark_steel)
	_add_mesh_box(ib, "FacePlate", Vector3(0.17, 0.27, 0.014), Vector3(0.0, 0.0, 0.098), _mat_plaque)
	var jewel_specs: Array[Array] = [
		["Red", 0.082, _mat_beacon_red],
		["Amber", 0.022, _mat_amber_glow],
		["Green", -0.038, _mat_phosphor_glow],
	]
	for js: Array in jewel_specs:
		var jy: float = float(js[1])
		_add_mesh_cyl(ib, "Bezel_%s" % str(js[0]), 0.020, 0.018, Vector3(-0.035, jy, 0.104), _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
		_add_mesh_cyl(ib, "Jewel_%s" % str(js[0]), 0.014, 0.022, Vector3(-0.035, jy, 0.110), js[2] as Material, Vector3(90.0, 0.0, 0.0), 12)
	# Rotary interlock key switch + armored conduit drop into lintel header
	_add_mesh_cyl(ib, "KeySwitchBezel", 0.022, 0.018, Vector3(0.042, 0.022, 0.105), _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
	_add_mesh_box(ib, "KeySwitchWing", Vector3(0.036, 0.012, 0.024), Vector3(0.042, 0.022, 0.118), _mat_bakelite, Vector3(0.0, 0.0, 32.0))
	_add_plaque(ib, "InterlockTag", Vector3(0.0, -0.105, 0.096), Vector3.ZERO, 0.16, 0.055, "БЛОКИРОВКА", "", Color("#e0a626"), false, false)
	_add_mesh_cyl(ib, "ArmoredConduitUp", 0.014, 1.38, Vector3(0.0, 0.86, 0.036), _mat_galvanized, Vector3.ZERO, 10)
	_add_mesh_box(ib, "ConduitClampMid", Vector3(0.052, 0.028, 0.046), Vector3(0.0, 0.72, 0.036), _mat_dark_steel)
	_add_mesh_box(ib, "ConduitClampTop", Vector3(0.052, 0.028, 0.046), Vector3(0.0, 1.24, 0.036), _mat_dark_steel)


func _build_airlock_blast_doorframe(al: Node3D, d_idx: int, door_z: float) -> void:
	var frame: Node3D = Node3D.new()
	frame.name = "RadiationBlastDoorframe_%d" % d_idx
	al.add_child(frame)

	var throat_z_front: float = -29.96 if d_idx == 0 else -35.24  # +Z face
	var throat_z_back: float = -30.74 if d_idx == 0 else -36.06   # -Z face
	var throat_depth: float = throat_z_front - throat_z_back
	var throat_cz: float = (throat_z_front + throat_z_back) * 0.5
	var portal_hw: float = 1.55
	var seal_top_y: float = 2.872  # Matches 2.86m door leaf + top gasket -> ZERO black gap!
	var lintel_h: float = 0.38     # Spans Y = 2.872 .. 3.252
	var lintel_cy: float = seal_top_y + lintel_h * 0.5
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)

	# 1. Deep Stepped Chamfered Steel Jambs + Base Boot Armor + Inner Stop-Rebate & Dark Rubber Compression Seals
	for sx: float in [-1.0, 1.0]:
		var stag: String = "L" if sx < 0.0 else "R"
		var inner_x: float = sx * portal_hw
		# Main structural steel jamb lining full concrete wall throat
		_add_mesh_box(frame, "JambCore_%s" % stag, Vector3(0.18, seal_top_y + lintel_h, throat_depth), Vector3(sx * (portal_hw + 0.09), (seal_top_y + lintel_h) * 0.5, throat_cz), _mat_doorframe_iron)
		# Inner stepped door-stop rebate bar on +Z stop side + dark compression rubber perimeter gasket
		_add_mesh_box(frame, "JambStopBar_%s" % stag, Vector3(0.048, seal_top_y, 0.068), Vector3(sx * (portal_hw - 0.018), seal_top_y * 0.5, door_z + 0.132), _mat_doorframe_iron)
		_add_mesh_box(frame, "JambRubberSeal_%s" % stag, Vector3(0.028, seal_top_y, 0.026), Vector3(sx * (portal_hw - 0.014), seal_top_y * 0.5, door_z + 0.096), _mat_rubber)
		# Front (+Z) & Rear (-Z) heavy chamfered outer flange trim casings + base boot armor plates
		for fz: float in [throat_z_front + 0.032, throat_z_back - 0.032]:
			var ftag: String = "F" if fz > throat_cz else "B"
			var fsign: float = 1.0 if fz > throat_cz else -1.0
			_add_chamfered_panel(frame, "JambFlange_%s_%s" % [stag, ftag], Vector3(0.28, seal_top_y + lintel_h, 0.072), Vector3(sx * (portal_hw + 0.14), (seal_top_y + lintel_h) * 0.5, fz), _mat_doorframe_iron, 0.018)
			_add_chamfered_panel(frame, "JambBaseBoot_%s_%s" % [stag, ftag], Vector3(0.32, 0.42, 0.096), Vector3(sx * (portal_hw + 0.15), 0.21, fz + fsign * 0.012), _mat_doorframe_iron, 0.016)
			# Riveted 45-deg upper corner gusset bracket connecting jamb flange to lintel header
			_add_chamfered_panel(frame, "CornerGusset_%s_%s" % [stag, ftag], Vector3(0.36, 0.36, 0.056), Vector3(sx * (portal_hw + 0.13), seal_top_y + 0.18, fz + fsign * 0.028), _mat_doorframe_iron, 0.014)
			# Vertical hex-bolt row along outer jamb flange
			var by: float = 0.28
			while by <= 3.06:
				_bolt_xf.append(Transform3D(rot_x90, Vector3(sx * (portal_hw + 0.17), by, fz + fsign * 0.042)))
				by += 0.30
			# Corner gusset brass anchor bolts
			for gbx: float in [-0.11, 0.11]:
				for gby: float in [-0.11, 0.11]:
					_brass_bolt_xf.append(Transform3D(rot_x90, Vector3(sx * (portal_hw + 0.13) + gbx, seal_top_y + 0.18 + gby, fz + fsign * 0.062)))
		# Inner jamb bolt pockets
		for py: float in [0.44, 1.43, 2.42]:
			_add_mesh_box(frame, "JambHingeAnchor_%s_%d" % [stag, int(py * 10.0)], Vector3(0.06, 0.34, 0.14), Vector3(inner_x + sx * 0.01, py, door_z + 0.05), _mat_doorframe_iron)

	# 2. Heavy Reinforced Blast-Shield Transom & Lintel Header (Y = 2.872 .. 3.252 -> COMPLETELY seals upper void!)
	var lintel_w: float = (portal_hw + 0.28) * 2.0
	_add_mesh_box(frame, "LintelCoreBlock", Vector3(portal_hw * 2.0 + 0.36, lintel_h, throat_depth), Vector3(0.0, lintel_cy, throat_cz), _mat_doorframe_iron)
	# Upper door-stop rebate + dark rubber header compression gasket at Y = 2.872
	_add_mesh_box(frame, "LintelStopBar", Vector3(portal_hw * 2.0 + 0.04, 0.064, 0.072), Vector3(0.0, seal_top_y + 0.028, door_z + 0.132), _mat_doorframe_iron)
	_add_mesh_box(frame, "LintelRubberSeal", Vector3(portal_hw * 2.0 + 0.02, 0.028, 0.032), Vector3(0.0, seal_top_y - 0.004, door_z + 0.096), _mat_rubber)
	# Front (+Z) & Rear (-Z) chamfered blast-shield header faces, stiffener ribs, maintenance plate & weathered 45° hazard chevron brow
	for fz: float in [throat_z_front + 0.036, throat_z_back - 0.036]:
		var ftag: String = "F" if fz > throat_cz else "B"
		var fsign: float = 1.0 if fz > throat_cz else -1.0
		_add_chamfered_panel(frame, "LintelFace_%s" % ftag, Vector3(lintel_w, lintel_h + 0.04, 0.084), Vector3(0.0, lintel_cy, fz), _mat_doorframe_iron, 0.020)
		_add_mesh_box(frame, "LintelBrowTrim_%s" % ftag, Vector3(portal_hw * 2.0 + 0.08, 0.085, 0.034), Vector3(0.0, seal_top_y + 0.052, fz + fsign * 0.040), _mat_door_chevron)
		# Recessed central hydraulic mechanism access plate + vertical stiffener ribs
		_add_chamfered_panel(frame, "LintelAccessCover_%s" % ftag, Vector3(1.12, 0.22, 0.044), Vector3(0.0, lintel_cy + 0.03, fz + fsign * 0.032), _mat_doorframe_iron, 0.012)
		for rx: float in [-1.18, -0.78, 0.78, 1.18]:
			_add_mesh_box(frame, "LintelStiffRib_%s_%d" % [ftag, int(rx * 100.0)], Vector3(0.055, lintel_h - 0.08, 0.044), Vector3(rx, lintel_cy + 0.02, fz + fsign * 0.032), _mat_doorframe_iron)
		# Horizontal hex-bolt row across header flange
		var bx: float = -1.62
		while bx <= 1.62:
			_bolt_xf.append(Transform3D(rot_x90, Vector3(bx, seal_top_y + lintel_h - 0.045, fz + fsign * 0.046)))
			bx += 0.27

	# 3. Raised Beveled Walkable Steel Threshold Sill (Y = 0.0..0.026) w/ Anti-Slip Tread Ribs & Center Shoot-Bolt Keeper
	var sill_mi: MeshInstance3D = MeshInstance3D.new()
	sill_mi.name = "ThresholdBeveledSill"
	sill_mi.mesh = _build_beveled_sill_mesh(portal_hw * 2.0 + 0.14, 0.024, throat_depth + 0.12, 0.11)
	sill_mi.material_override = _mat_tread_plate
	sill_mi.position = Vector3(0.0, 0.0, throat_cz)
	frame.add_child(sill_mi)
	var tread_xf: Array[Transform3D] = []
	for tz_off: float in [-0.14, -0.07, 0.07, 0.14]:
		tread_xf.append(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.026, throat_cz + tz_off)))
	_spawn_mm_boxes(frame, "ThresholdTreadRibsMM", Vector3(portal_hw * 2.0 - 0.08, 0.005, 0.018), tread_xf, _mat_cast_iron, false)
	_add_mesh_box(frame, "ThresholdRubberStrip", Vector3(portal_hw * 2.0 + 0.02, 0.010, 0.036), Vector3(0.0, 0.025, door_z + 0.092), _mat_rubber)
	_add_mesh_box(frame, "ThresholdShootBoltKeeper", Vector3(0.14, 0.012, 0.12), Vector3(0.0, 0.026, door_z), _mat_brass)

	# 4. Illuminated Airlock Interlock Status Boxes ("БЛОКИРОВКА") w/ Armored Conduits
	_add_airlock_interlock_box(frame, "InterlockBox_Front", Vector3(portal_hw + 0.18, 1.46, throat_z_front + 0.068), Vector3.ZERO)
	_add_airlock_interlock_box(frame, "InterlockBox_Back", Vector3(-(portal_hw + 0.18), 1.46, throat_z_back - 0.068), Vector3(0.0, 180.0, 0.0))

	# 5. Twin Overhead Pneumatic / Hydraulic Door-Closer Shock Damper Cylinders on Swing Side (-Z, Y = 2.96, clear of 2.86m leaf!)
	for sx: float in [-1.0, 1.0]:
		var dtag: String = "L" if sx < 0.0 else "R"
		var dm_z: float = throat_z_back - 0.11
		_add_mesh_box(frame, "DamperMountBracket_%s" % dtag, Vector3(0.16, 0.14, 0.08), Vector3(sx * 1.04, 2.98, dm_z + 0.04), _mat_cast_iron)
		_add_mesh_cyl(frame, "DamperCylinderBody_%s" % dtag, 0.044, 0.44, Vector3(sx * 1.18, 2.98, dm_z - 0.02), _mat_olive_steel, Vector3(0.0, 0.0, 90.0), 16)
		_add_mesh_cyl(frame, "DamperCapIn_%s" % dtag, 0.048, 0.04, Vector3(sx * 0.96, 2.98, dm_z - 0.02), _mat_brass, Vector3(0.0, 0.0, 90.0), 14)
		_add_mesh_cyl(frame, "DamperCapOut_%s" % dtag, 0.048, 0.04, Vector3(sx * 1.40, 2.98, dm_z - 0.02), _mat_brass, Vector3(0.0, 0.0, 90.0), 14)
		_add_mesh_cyl(frame, "DamperPistonRod_%s" % dtag, 0.016, 0.34, Vector3(sx * 1.54, 2.96, dm_z - 0.05), _mat_stainless, Vector3(0.0, sx * 18.0, 90.0), 10)
		_add_mesh_box(frame, "DamperLinkArm_%s" % dtag, Vector3(0.036, 0.032, 0.18), Vector3(sx * 1.62, 2.93, dm_z + 0.03), _mat_dark_steel, Vector3(0.0, sx * -22.0, 0.0))


func _build_airlock_blast_door_leaf(
	al: Node3D,
	d_idx: int,
	leaf_i: int,
	door_z: float,
	open_deg: float
) -> Dictionary:
	var is_left: bool = leaf_i == 0
	var dir_x: float = 1.0 if is_left else -1.0
	var leaf_w: float = 1.56
	var leaf_half: float = leaf_w * 0.5
	var cx: float = dir_x * leaf_half

	var door_root: Node3D = Node3D.new()
	door_root.name = ("RadiationBlastDoor_%d" % d_idx) if is_left else ("RadiationBlastDoor_%d_Right" % d_idx)
	door_root.position = Vector3(-1.55 if is_left else 1.55, 0.0, door_z)
	door_root.rotation_degrees = Vector3(0.0, open_deg if is_left else -open_deg, 0.0)
	al.add_child(door_root)

	# Local rotating hex-bolt collections (parented to door_root so EVERY bolt rotates cleanly with the door!)
	var leaf_iron_bolts: Array[Transform3D] = []
	var leaf_brass_bolts: Array[Transform3D] = []
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)

	# 1. Core Armor Plate + Perimeter Compression Rubber Gasket
	_add_mesh_box(door_root, "DoorLeaf", Vector3(leaf_w, 2.86, 0.135), Vector3(cx, 1.43, 0.0), _mat_blast_door_armor)
	_add_mesh_box(door_root, "DoorGasketTop", Vector3(leaf_w + 0.02, 0.026, 0.165), Vector3(cx, 2.862, 0.0), _mat_rubber)
	_add_mesh_box(door_root, "DoorGasketBot", Vector3(leaf_w + 0.02, 0.030, 0.165), Vector3(cx, 0.015, 0.0), _mat_rubber)
	_add_mesh_box(door_root, "DoorGasketOuter", Vector3(0.038, 2.86, 0.175), Vector3(dir_x * leaf_w, 1.43, 0.0), _mat_rubber)

	# 2. Thick Overlapping Central Astragal Seal Flange (Left on +Z, Right on -Z -> airtight interlocking seal!)
	var astragal_z: float = 0.088 if is_left else -0.088
	_add_chamfered_panel(door_root, "CentralAstragalStrip", Vector3(0.095, 2.84, 0.040), Vector3(dir_x * (leaf_w - 0.012), 1.43, astragal_z), _mat_door_trim_metal, 0.010)
	_add_mesh_box(door_root, "CentralAstragalBulb", Vector3(0.026, 2.82, 0.022), Vector3(dir_x * (leaf_w + 0.026), 1.43, astragal_z * 0.65), _mat_rubber)

	# 3. Deeply Recessed 3-Bay Coffered Beveled Armor Frames, Diamond-Plate Kickplates, Viewport & Gearbox on BOTH +Z & -Z Faces!
	for sz: float in [1.0, -1.0]:
		var ftag: String = "F" if sz > 0.0 else "B"
		var fz_frame: float = sz * 0.082
		var fz_rib: float = sz * 0.078
		var fz_bolt: float = sz * 0.104

		# Heavy Chamfered Perimeter Stiles (Jamb edge & Meeting center edge — object-space gunmetal trim, zero texture swim!)
		_add_chamfered_panel(door_root, "ArmorStileJamb_%s" % ftag, Vector3(0.145, 2.84, 0.036), Vector3(dir_x * 0.074, 1.43, fz_frame), _mat_door_trim_metal, 0.010)
		_add_chamfered_panel(door_root, "ArmorStileMeet_%s" % ftag, Vector3(0.145, 2.84, 0.036), Vector3(dir_x * (leaf_w - 0.074), 1.43, fz_frame), _mat_door_trim_metal, 0.010)
		# 4 Heavy Chamfered Horizontal Armor Rails creating 3 deeply recessed coffered armor panels
		_add_chamfered_panel(door_root, "ArmorRailTop_%s" % ftag, Vector3(leaf_w - 0.24, 0.135, 0.036), Vector3(cx, 2.78, fz_frame), _mat_door_trim_metal, 0.010)
		_add_chamfered_panel(door_root, "ArmorRailUpper_%s" % ftag, Vector3(leaf_w - 0.24, 0.105, 0.036), Vector3(cx, 1.92, fz_frame), _mat_door_trim_metal, 0.010)
		_add_chamfered_panel(door_root, "ArmorRailKick_%s" % ftag, Vector3(leaf_w - 0.24, 0.095, 0.036), Vector3(cx, 0.58, fz_frame), _mat_door_trim_metal, 0.010)
		_add_chamfered_panel(door_root, "ArmorRailBot_%s" % ftag, Vector3(leaf_w - 0.24, 0.075, 0.036), Vector3(cx, 0.055, fz_frame), _mat_door_trim_metal, 0.008)

		# Recessed Inner Coffer Molding Strips & Vertical Armor Stiffener Ribs
		_add_mesh_box(door_root, "CofferCenterRibMid_%s" % ftag, Vector3(0.056, 1.24, 0.022), Vector3(dir_x * 0.42, 1.25, fz_rib), _mat_door_trim_metal)
		_add_mesh_box(door_root, "CofferSubRibUpper_%s" % ftag, Vector3(leaf_w - 0.30, 0.036, 0.020), Vector3(cx, 2.66, fz_rib), _mat_door_trim_metal)
		# Bolted corner gusset plates inside mid coffer
		for gx_p: float in [0.22, leaf_w - 0.22]:
			for gy_p: float in [0.70, 1.80]:
				_add_mesh_box(door_root, "CofferGusset_%s_%d_%d" % [ftag, int(gx_p * 100.0), int(gy_p * 100.0)], Vector3(0.11, 0.11, 0.022), Vector3(dir_x * gx_p, gy_p, fz_rib), _mat_door_trim_metal)

		# Heavy Bolted Diamond-Plate Steel Kickplate (Y = 0.09 .. 0.53)
		_add_chamfered_panel(door_root, "DiamondKickplate_%s" % ftag, Vector3(leaf_w - 0.30, 0.44, 0.024), Vector3(cx, 0.31, sz * 0.078), _mat_tread_plate, 0.006)
		for kbx: float in [0.22, 0.56, 0.96, 1.32]:
			leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(dir_x * kbx, 0.49, sz * 0.094)))
			leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(dir_x * kbx, 0.13, sz * 0.094)))

		# Perimeter Hex-Bolt Rows along both vertical armor stiles
		for by_s: float in [0.22, 0.64, 1.06, 1.48, 1.90, 2.32, 2.74]:
			leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(dir_x * 0.074, by_s, fz_bolt)))
			leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(dir_x * (leaf_w - 0.074), by_s, fz_bolt)))

		# Eye-Level Heavy Bolted Armored Peephole / Radiation Viewport (Y = 1.62, X = dir_x * 0.78)
		var vp_x: float = dir_x * 0.78
		var vp_y: float = 1.62
		_add_mesh_cyl(door_root, "ViewportOuterCollar_%s" % ftag, 0.175, 0.042, Vector3(vp_x, vp_y, sz * 0.088), _mat_door_trim_metal, Vector3(90.0, 0.0, 0.0), 24)
		_add_mesh_cyl(door_root, "ViewportBrassBezel_%s" % ftag, 0.132, 0.048, Vector3(vp_x, vp_y, sz * 0.091), _mat_brass, Vector3(90.0, 0.0, 0.0), 24)
		_add_mesh_cyl(door_root, "ViewportLeadedGlass_%s" % ftag, 0.114, 0.014, Vector3(vp_x, vp_y, sz * 0.112), _mat_viewport_glass, Vector3(90.0, 0.0, 0.0), 24)
		# Protective armored cross-bar grille over radiation glass
		_add_mesh_box(door_root, "ViewportGuardH_%s" % ftag, Vector3(0.23, 0.016, 0.014), Vector3(vp_x, vp_y, sz * 0.125), _mat_door_trim_metal)
		_add_mesh_box(door_root, "ViewportGuardV_%s" % ftag, Vector3(0.016, 0.23, 0.014), Vector3(vp_x, vp_y, sz * 0.125), _mat_door_trim_metal)
		for bi: int in range(8):
			var ba: float = TAU * float(bi) / 8.0 + PI * 0.125
			leaf_brass_bolts.append(Transform3D(rot_x90, Vector3(vp_x + cos(ba) * 0.154, vp_y + sin(ba) * 0.154, sz * 0.114)))

		# Central Gearbox Transmission Housing & Machined Dogging Linkage Rods (behind handwheel at X = dir_x * 1.16, Y = 1.18)
		var gb_x: float = dir_x * 1.16
		var gb_y: float = 1.18
		_add_mesh_cyl(door_root, "GearboxFlange_%s" % ftag, 0.155, 0.026, Vector3(gb_x, gb_y, sz * 0.080), _mat_door_trim_metal, Vector3(90.0, 0.0, 0.0), 8)
		_add_mesh_cyl(door_root, "GearboxHousing_%s" % ftag, 0.118, 0.056, Vector3(gb_x, gb_y, sz * 0.095), _mat_door_trim_metal, Vector3(90.0, 0.0, 0.0), 16)
		for gbi: int in range(6):
			var ga: float = TAU * float(gbi) / 6.0
			leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(gb_x + cos(ga) * 0.132, gb_y + sin(ga) * 0.132, sz * 0.098)))
		# Vertical steel dogging push-rods running from gearbox to upper & lower edge dog clamps + guide collars
		_add_mesh_cyl(door_root, "DogLinkRodUp_%s" % ftag, 0.015, 1.34, Vector3(gb_x, 1.85, sz * 0.096), _mat_stainless, Vector3.ZERO, 10)
		_add_mesh_cyl(door_root, "DogLinkRodDown_%s" % ftag, 0.015, 0.86, Vector3(gb_x, 0.75, sz * 0.096), _mat_stainless, Vector3.ZERO, 10)
		for gy_guide: float in [0.46, 0.96, 1.88, 2.48]:
			_add_mesh_box(door_root, "DogRodGuide_%s_%d" % [ftag, int(gy_guide * 100.0)], Vector3(0.068, 0.044, 0.042), Vector3(gb_x, gy_guide, sz * 0.094), _mat_brass)
			# Horizontal linkage bar reaching out to meeting-edge dog clamp
			var span_c: float = (leaf_w - 0.08) - 1.16
			_add_mesh_cyl(door_root, "DogCrossLink_%s_%d" % [ftag, int(gy_guide * 100.0)], 0.012, span_c, Vector3(dir_x * (1.16 + span_c * 0.5), gy_guide, sz * 0.098), _mat_door_trim_metal, Vector3(0.0, 0.0, 90.0), 8)

		# Flush Riveted Cyrillic Plaque centered cleanly below HingeStrapF_24 & left of DogLinkRodUp (Y = 2.18, X = dir_x * 0.65 -> ZERO clipping!)
		var pq_x: float = dir_x * 0.65
		var pq_rot: Vector3 = Vector3.ZERO if sz > 0.0 else Vector3(0.0, 180.0, 0.0)
		_add_plaque(door_root, "BlastDoorPlaque_%s" % ftag, Vector3(pq_x, 2.18, sz * 0.072), pq_rot, 0.78, 0.20, "ГЕРМОЗАТВОР ЦЗ", "ДЗ-4М  •  СЕКТОР 84", Color("#d89c28"), false, false)
		for psx: float in [-1.0, 1.0]:
			for psy: float in [-1.0, 1.0]:
				leaf_brass_bolts.append(Transform3D(rot_x90, Vector3(pq_x + psx * 0.37, 2.18 + psy * 0.08, sz * 0.098)))

	# 4. Heavy 3-Tier Bolted Strap Hinges (Machined Barrel + Brass Thrust Caps + Grease Nipples + Bolted Tapered Straps)
	for hy: float in [0.44, 1.43, 2.42]:
		var htag: int = int(hy * 10.0)
		_add_mesh_cyl(door_root, "BarrelHinge_%d" % htag, 0.048, 0.30, Vector3(dir_x * 0.018, hy, 0.095), _mat_door_trim_metal, Vector3.ZERO, 20)
		_add_mesh_cyl(door_root, "HingeCapTop_%d" % htag, 0.052, 0.026, Vector3(dir_x * 0.018, hy + 0.16, 0.095), _mat_brass, Vector3.ZERO, 16)
		_add_mesh_cyl(door_root, "HingeCapBot_%d" % htag, 0.052, 0.026, Vector3(dir_x * 0.018, hy - 0.16, 0.095), _mat_brass, Vector3.ZERO, 16)
		_add_mesh_cyl(door_root, "HingeGreaseNipple_%d" % htag, 0.010, 0.028, Vector3(dir_x * 0.018, hy, 0.152), _mat_brass, Vector3(90.0, 0.0, 0.0), 8)
		# Bolted tapered strap hinge leaf on front (+Z) and counter-strap on back (-Z)
		_add_chamfered_panel(door_root, "HingeStrapF_%d" % htag, Vector3(0.46, 0.125, 0.032), Vector3(dir_x * 0.24, hy, 0.104), _mat_door_trim_metal, 0.008)
		_add_chamfered_panel(door_root, "HingeStrapB_%d" % htag, Vector3(0.32, 0.110, 0.028), Vector3(dir_x * 0.17, hy, -0.098), _mat_door_trim_metal, 0.008)
		for sbx: float in [0.14, 0.28, 0.41]:
			leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(dir_x * sbx, hy, 0.124)))
		for sbx_b: float in [0.14, 0.26]:
			leaf_iron_bolts.append(Transform3D(rot_x90, Vector3(dir_x * sbx_b, hy, -0.116)))

	# 5. Four Heavy Wedge Dogging Clamp Housings along Meeting Center Edge
	for cy: float in [0.46, 0.96, 1.88, 2.48]:
		var ctag: int = int(cy * 100.0)
		_add_chamfered_panel(door_root, "DogClamp_%d" % ctag, Vector3(0.16, 0.072, 0.255), Vector3(dir_x * (leaf_w - 0.08), cy, 0.0), _mat_door_trim_metal, 0.008)
		_add_mesh_cyl(door_root, "DogCamPin_%d" % ctag, 0.022, 0.28, Vector3(dir_x * (leaf_w - 0.055), cy, 0.0), _mat_brass, Vector3(90.0, 0.0, 0.0), 12)

	# 6. Articulated Spoked Crimson Locking Handwheels on BOTH +Z & -Z Faces (connected to gearbox transmission!)
	var wheel_pivot: Node3D = Node3D.new()
	wheel_pivot.name = ("BlastDoorWheelPivot_%d" % d_idx) if is_left else ("BlastDoorWheelPivot_%d_R" % d_idx)
	wheel_pivot.position = Vector3(dir_x * 1.16, 1.18, 0.0)
	wheel_pivot.rotation_degrees.z = 180.0 if is_left else -180.0
	door_root.add_child(wheel_pivot)
	for side_z: float in [1.0, -1.0]:
		var wz: float = side_z * 0.178
		_add_mesh_cyl(wheel_pivot, "WheelShaft_%d" % int(side_z), 0.044, 0.135, Vector3(0.0, 0.0, side_z * 0.125), _mat_brass, Vector3(90.0, 0.0, 0.0), 16)
		_add_mesh_cyl(wheel_pivot, "WheelCenterNut_%d" % int(side_z), 0.032, 0.034, Vector3(0.0, 0.0, wz + side_z * 0.018), _mat_door_trim_metal, Vector3(90.0, 0.0, 0.0), 6)
		_add_mesh_torus(wheel_pivot, "WheelRim_%d" % int(side_z), 0.210, 0.246, Vector3(0.0, 0.0, wz), _mat_door_crimson, Vector3(90.0, 0.0, 0.0), 28, 12)
		for si: int in range(3):
			_add_mesh_cyl(wheel_pivot, "WheelSpoke_%d_%d" % [int(side_z), si], 0.015, 0.44, Vector3(0.0, 0.0, wz), _mat_door_crimson, Vector3(0.0, 0.0, float(si) * 60.0), 10)
		_add_mesh_cyl(wheel_pivot, "WheelCrankKnob_%d" % int(side_z), 0.018, 0.082, Vector3(0.185, 0.125, wz + side_z * 0.038), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 12)

	# Flush per-leaf rotating hex-bolts into 2 local MultiMeshInstance3Ds (zero floating bolts!)
	_spawn_mm_cyls(door_root, "DoorLeafIronBoltsMM", 0.016, 0.022, leaf_iron_bolts, _mat_door_trim_metal, 6, false)
	_spawn_mm_cyls(door_root, "DoorLeafBrassBoltsMM", 0.014, 0.020, leaf_brass_bolts, _mat_brass, 6, false)
	_bolt_count += leaf_iron_bolts.size() + leaf_brass_bolts.size()

	# 7. Preserved Parented AnimatableBody3D Proxy (Layer 1 World + Layer 2 3D Interactables)
	var door_body: AnimatableBody3D = AnimatableBody3D.new()
	door_body.name = ("RadiationDoorBody_%d" % d_idx) if is_left else ("RadiationDoorBody_%d_R" % d_idx)
	door_body.sync_to_physics = false
	door_body.collision_layer = (1 << 0) | (1 << 1)
	door_body.collision_mask = 0
	door_root.add_child(door_body)
	var door_cs: CollisionShape3D = CollisionShape3D.new()
	door_cs.name = ("RadiationDoorProxy_%d" % d_idx) if is_left else ("RadiationDoorProxy_%d_R" % d_idx)
	var door_box: BoxShape3D = BoxShape3D.new()
	door_box.size = Vector3(leaf_w + 0.04, 2.86, 0.22)
	door_cs.shape = door_box
	door_cs.position = Vector3(cx, 1.43, 0.0)
	door_body.add_child(door_cs)
	_proxy_count += 1

	# 8. Preserved Dedicated Layer-2-only Interact Cylinder Spanning BOTH Protruding Handwheels
	var wheel_body: StaticBody3D = StaticBody3D.new()
	wheel_body.name = ("RadiationDoorWheelInteract_%d" % d_idx) if is_left else ("RadiationDoorWheelInteract_%d_R" % d_idx)
	wheel_body.collision_layer = (1 << 1)
	wheel_body.collision_mask = 0
	wheel_pivot.add_child(wheel_body)
	var wheel_cs: CollisionShape3D = CollisionShape3D.new()
	wheel_cs.name = "WheelInteractProxy"
	var wheel_cyl: CylinderShape3D = CylinderShape3D.new()
	wheel_cyl.radius = 0.26
	wheel_cyl.height = 0.44
	wheel_cs.shape = wheel_cyl
	wheel_cs.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	wheel_body.add_child(wheel_cs)
	_proxy_count += 1

	return {
		"pivot": door_root,
		"wheel": wheel_pivot,
		"collider": door_body,
		"wheel_collider": wheel_body,
	}


static func _airlock_decal_hash2(ix: int, iy: int) -> float:
	var n: float = sin(float(ix) * 127.1 + float(iy) * 311.7) * 43758.5453
	return n - floorf(n)


static func _airlock_decal_vnoise(x: float, y: float) -> float:
	var ix: int = int(floorf(x))
	var iy: int = int(floorf(y))
	var fx: float = x - float(ix)
	var fy: float = y - float(iy)
	var ux: float = fx * fx * (3.0 - 2.0 * fx)
	var uy: float = fy * fy * (3.0 - 2.0 * fy)
	var a: float = _airlock_decal_hash2(ix, iy)
	var b: float = _airlock_decal_hash2(ix + 1, iy)
	var c: float = _airlock_decal_hash2(ix, iy + 1)
	var d: float = _airlock_decal_hash2(ix + 1, iy + 1)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uy)


static func _airlock_decal_fbm2(x: float, y: float) -> float:
	var s: float = 0.0
	var amp: float = 0.52
	var freq: float = 1.0
	for _i: int in range(4):
		s += amp * _airlock_decal_vnoise(x * freq, y * freq)
		freq *= 2.08
		amp *= 0.48
	return s


func _build_airlock_decals(al: Node3D) -> void:
	# 1. Chipped yellow/black hazard threshold chevron texture (512x128 + mipmaps, worn boot-traffic center)
	var cw: int = 512
	var ch: int = 128
	var c_alb: Image = Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	var c_orm: Image = Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	var y_col: Color = Color("#b88418")
	var d_col: Color = Color("#131413")
	for y: int in range(ch):
		var vy: float = float(y) / float(ch - 1)
		for x: int in range(cw):
			var ux: float = float(x) / float(cw - 1)
			var grit: float = _airlock_decal_fbm2(ux * 34.0 + 1.3, vy * 12.0 + 4.1)
			var macro: float = _airlock_decal_fbm2(ux * 7.5 + 2.2, vy * 3.5 - 0.8)
			var is_y: bool = fposmod(ux * 10.0 + vy * 1.15, 1.0) < 0.50
			var traffic: float = 1.0 - smoothstep(0.08, 0.42, absf(ux - 0.5))
			var col: Color = (y_col if is_y else d_col) * lerpf(0.66, 1.02, macro * 0.55 + grit * 0.45)
			col = col.lerp(Color("#1e1b17"), traffic * grit * 0.42)
			var fade: float = smoothstep(0.03, 0.16, vy) * (1.0 - smoothstep(0.84, 0.97, vy))
			var chip_thresh: float = lerpf(0.22, 0.44, traffic)
			var wear: float = smoothstep(chip_thresh, chip_thresh + 0.28, macro * 0.62 + grit * 0.38)
			var a: float = clampf(fade * wear * 0.86, 0.0, 0.88)
			c_alb.set_pixel(x, y, Color(col.r, col.g, col.b, a))
			c_orm.set_pixel(x, y, Color(0.90, 0.72 if is_y else 0.82, 0.02, a))
	c_alb.generate_mipmaps()
	c_orm.generate_mipmaps()
	var chev_alb: ImageTexture = ImageTexture.create_from_image(c_alb)
	var chev_orm: ImageTexture = ImageTexture.create_from_image(c_orm)
	_procedural_textures.append(chev_alb)
	_procedural_textures.append(chev_orm)

	# 2. Damp water/oil seepage ring decal for decon trench & door hinges (organic fbm + gritty edge speckle)
	var osz: int = 256
	var o_alb: Image = Image.create(osz, osz, false, Image.FORMAT_RGBA8)
	var o_orm: Image = Image.create(osz, osz, false, Image.FORMAT_RGBA8)
	for y: int in range(osz):
		var dy: float = (float(y) / float(osz - 1)) * 2.0 - 1.0
		for x: int in range(osz):
			var dx: float = (float(x) / float(osz - 1)) * 2.0 - 1.0
			var r: float = sqrt(dx * dx + dy * dy)
			var lobe: float = _airlock_decal_fbm2(dx * 3.4 + 4.1, dy * 3.4 - 2.6)
			var speck: float = _airlock_decal_fbm2(dx * 14.0 - 1.7, dy * 14.0 + 3.2)
			var edge_r: float = r - (lobe - 0.45) * 0.34 - (speck - 0.5) * 0.14
			var a: float = clampf((1.0 - smoothstep(0.22, 0.84, edge_r)) * lerpf(0.76, 1.0, speck) * 0.82, 0.0, 0.84)
			var col: Color = Color("#090d0c").lerp(Color("#1c1d18"), smoothstep(0.18, 0.82, r))
			col = col.lerp(Color("#271911"), smoothstep(0.55, 0.86, speck) * 0.35)
			o_alb.set_pixel(x, y, Color(col.r, col.g, col.b, a))
			o_orm.set_pixel(x, y, Color(0.74, lerpf(0.14, 0.56, smoothstep(0.15, 0.85, edge_r)), 0.04, a))
	o_alb.generate_mipmaps()
	o_orm.generate_mipmaps()
	var damp_alb: ImageTexture = ImageTexture.create_from_image(o_alb)
	var damp_orm: ImageTexture = ImageTexture.create_from_image(o_orm)
	_procedural_textures.append(damp_alb)
	_procedural_textures.append(damp_orm)

	# 3. Gritty threshold boot-grime & hinge-pivot grease floor decal (256x256 + mipmaps, matte scuffed soot/mud)
	var g_alb: Image = Image.create(osz, osz, false, Image.FORMAT_RGBA8)
	var g_orm: Image = Image.create(osz, osz, false, Image.FORMAT_RGBA8)
	for y: int in range(osz):
		var dy: float = (float(y) / float(osz - 1)) * 2.0 - 1.0
		for x: int in range(osz):
			var dx: float = (float(x) / float(osz - 1)) * 2.0 - 1.0
			var r: float = sqrt(dx * dx * 0.88 + dy * dy * 1.12)
			var macro: float = _airlock_decal_fbm2(dx * 3.8 + 7.2, dy * 4.6 + 1.9)
			var scuff: float = _airlock_decal_fbm2(dx * 16.0 - 3.4, dy * 7.5 + 5.1)
			var fine: float = _airlock_decal_vnoise(dx * 36.0 + 2.1, dy * 36.0 - 4.7)
			var mask_r: float = r - (macro - 0.46) * 0.40 - (scuff - 0.5) * 0.16
			var base_a: float = (1.0 - smoothstep(0.16, 0.82, mask_r)) * lerpf(0.55, 1.08, scuff * 0.65 + fine * 0.35)
			var a: float = clampf(base_a * 0.78, 0.0, 0.80)
			var col: Color = Color("#13110e").lerp(Color("#2a2016"), smoothstep(0.30, 0.78, scuff))
			col = col.lerp(Color("#361d11"), smoothstep(0.62, 0.90, macro) * 0.36)
			g_alb.set_pixel(x, y, Color(col.r, col.g, col.b, a))
			var rough: float = clampf(lerpf(0.54, 0.88, smoothstep(0.22, 0.82, scuff * 0.6 + r * 0.4)), 0.48, 0.92)
			g_orm.set_pixel(x, y, Color(0.76, rough, 0.03, a))
	g_alb.generate_mipmaps()
	g_orm.generate_mipmaps()
	var grime_alb: ImageTexture = ImageTexture.create_from_image(g_alb)
	var grime_orm: ImageTexture = ImageTexture.create_from_image(g_orm)
	_procedural_textures.append(grime_alb)
	_procedural_textures.append(grime_orm)

	# 4. Vertical wall rust-water & condensation runoff streak texture (192x384 + mipmaps, multi-rivulet iron-tannin)
	var rw: int = 192
	var rh: int = 384
	var r_alb: Image = Image.create(rw, rh, false, Image.FORMAT_RGBA8)
	var r_orm: Image = Image.create(rw, rh, false, Image.FORMAT_RGBA8)
	for y: int in range(rh):
		var vy: float = float(y) / float(rh - 1)
		for x: int in range(rw):
			var ux: float = float(x) / float(rw - 1)
			var wander: float = (_airlock_decal_fbm2(ux * 3.5 + 1.1, vy * 4.5 + 0.7) - 0.5) * 0.14
			var riv_main: float = 1.0 - smoothstep(0.06, lerpf(0.28, 0.10, vy), absf(ux - 0.50 + wander))
			var riv_l: float = 1.0 - smoothstep(0.03, lerpf(0.18, 0.06, vy), absf(ux - 0.27 - wander * 0.7))
			var riv_r: float = 1.0 - smoothstep(0.03, lerpf(0.16, 0.05, vy), absf(ux - 0.72 + wander * 0.8))
			var head_bloom: float = (1.0 - smoothstep(0.12, 0.46, absf(ux - 0.50))) * (1.0 - smoothstep(0.05, 0.30, vy))
			var streaks: float = maxf(riv_main, maxf(riv_l * 0.82 * (1.0 - smoothstep(0.42, 0.86, vy)), riv_r * 0.78 * (1.0 - smoothstep(0.35, 0.78, vy))))
			streaks = maxf(streaks, head_bloom * 0.72)
			var grain: float = _airlock_decal_fbm2(ux * 18.0 + 3.2, vy * 14.0 - 1.9)
			var v_env: float = smoothstep(0.0, 0.07, vy) * (1.0 - smoothstep(0.52, 0.98, vy))
			var a: float = clampf(streaks * v_env * lerpf(0.58, 1.12, grain) * 0.84, 0.0, 0.84)
			var col: Color = Color("#3e1c0e").lerp(Color("#1d110a"), smoothstep(0.12, 0.85, vy))
			col = col.lerp(Color("#141210"), smoothstep(0.55, 0.92, grain) * 0.42)
			r_alb.set_pixel(x, y, Color(col.r, col.g, col.b, a))
			var r_rough: float = lerpf(0.46, 0.86, smoothstep(0.20, 0.85, grain * 0.55 + (1.0 - streaks) * 0.45))
			r_orm.set_pixel(x, y, Color(0.78, r_rough, 0.02, a))
	r_alb.generate_mipmaps()
	r_orm.generate_mipmaps()
	var rust_alb: ImageTexture = ImageTexture.create_from_image(r_alb)
	var rust_orm: ImageTexture = ImageTexture.create_from_image(r_orm)
	_procedural_textures.append(rust_alb)
	_procedural_textures.append(rust_orm)

	# Threshold hazard chevrons flanking both blast doors & mid-airlock decon drain trench
	for cz: float in [-31.02, -32.60, -33.40, -34.98]:
		var d: Decal = Decal.new()
		d.name = "AirlockHazardChevron_%d" % int(-cz * 100.0)
		d.position = Vector3(0.0, 0.04, cz)
		d.size = Vector3(3.15, 0.22, 0.22)
		d.texture_albedo = chev_alb
		d.texture_orm = chev_orm
		d.albedo_mix = 0.86
		d.distance_fade_enabled = true
		d.distance_fade_begin = 22.0
		d.distance_fade_length = 8.0
		al.add_child(d)
		_airlock_decals.append(d)

	# Damp water/grease pools near decon grate & South/North door hinges
	for dp: Array in [
		["AirlockDamp_DeconS", Vector3(0.22, 0.03, -32.38), 1.45, 18.0],
		["AirlockDamp_DeconN", Vector3(-0.28, 0.03, -33.62), 1.38, 112.0],
		["AirlockOil_HingeSW", Vector3(-1.42, 0.03, -30.52), 0.72, 35.0],
		["AirlockOil_HingeSE", Vector3(1.42, 0.03, -30.52), 0.72, 205.0],
	]:
		var d2: Decal = Decal.new()
		d2.name = str(dp[0])
		d2.position = dp[1] as Vector3
		var ds: float = float(dp[2])
		d2.size = Vector3(ds, 0.16, ds)
		d2.rotation_degrees = Vector3(0.0, float(dp[3]), 0.0)
		d2.texture_albedo = damp_alb
		d2.texture_orm = damp_orm
		d2.albedo_mix = 0.82
		d2.distance_fade_enabled = true
		d2.distance_fade_begin = 22.0
		d2.distance_fade_length = 8.0
		al.add_child(d2)
		_airlock_decals.append(d2)

	# Hinge-pivot & threshold boot-grime floor decals flanking both South & North blast-door jambs
	for gp: Array in [
		["AirlockGrime_JambSW", Vector3(-1.15, 0.03, -30.95), Vector3(0.92, 0.16, 0.78), 14.0, 0.68],
		["AirlockGrime_JambSE", Vector3(1.15, 0.03, -30.95), Vector3(0.88, 0.16, 0.76), 192.0, 0.66],
		["AirlockGrime_JambNW", Vector3(-1.15, 0.03, -35.05), Vector3(0.94, 0.16, 0.80), 166.0, 0.70],
		["AirlockGrime_JambNE", Vector3(1.15, 0.03, -35.05), Vector3(0.90, 0.16, 0.76), 342.0, 0.68],
	]:
		var dg: Decal = Decal.new()
		dg.name = str(gp[0])
		dg.position = gp[1] as Vector3
		dg.size = gp[2] as Vector3
		dg.rotation_degrees = Vector3(0.0, float(gp[3]), 0.0)
		dg.texture_albedo = grime_alb
		dg.texture_orm = grime_orm
		dg.albedo_mix = float(gp[4])
		dg.distance_fade_enabled = true
		dg.distance_fade_begin = 22.0
		dg.distance_fade_length = 8.0
		al.add_child(dg)
		_airlock_decals.append(dg)

	# Wall rust-water & condensation runoff streaks on East & West Airlock walls beneath conduits, decon drop & wall cabinets
	for wp: Array in [
		["AirlockRustWall_W3180", Vector3(-2.18, 1.95, -31.80), Vector3(0.56, 0.20, 1.06), Vector3(90.0, 90.0, 0.0), 0.78],
		["AirlockRustWall_E3180", Vector3(2.18, 1.96, -31.80), Vector3(0.52, 0.20, 1.04), Vector3(90.0, -90.0, 0.0), 0.76],
		["AirlockRustWall_W3300", Vector3(-2.18, 1.94, -33.00), Vector3(0.58, 0.20, 1.10), Vector3(90.0, 90.0, 0.0), 0.80],
		["AirlockRustWall_E3300", Vector3(2.18, 1.96, -33.00), Vector3(0.62, 0.20, 1.12), Vector3(90.0, -90.0, 0.0), 0.82],
		["AirlockRustWall_W3420", Vector3(-2.18, 1.98, -34.20), Vector3(0.54, 0.16, 1.02), Vector3(90.0, 90.0, 0.0), 0.74],
	]:
		var dr: Decal = Decal.new()
		dr.name = str(wp[0])
		dr.position = wp[1] as Vector3
		dr.size = wp[2] as Vector3
		dr.rotation_degrees = wp[3] as Vector3
		dr.texture_albedo = rust_alb
		dr.texture_orm = rust_orm
		dr.albedo_mix = float(wp[4])
		dr.normal_fade = 0.45
		dr.distance_fade_enabled = true
		dr.distance_fade_begin = 22.0
		dr.distance_fade_length = 8.0
		al.add_child(dr)
		_airlock_decals.append(dr)


# ==============================================================================
# 2. CATHEDRAL REACTOR HALL SHELL, RIBBED COLUMNS, ROOF TRUSSES & CLERESTORY
# ==============================================================================
func _build_reactor_hall_shell_and_trusses() -> void:
	var arch: Node3D = Node3D.new()
	arch.name = "ReactorHallShell"
	add_child(arch)

	var hall_len: float = Z_AIRLOCK_N - Z_HALL_NORTH  # 38.0m
	var mid_z: float = (Z_AIRLOCK_N + Z_HALL_NORTH) * 0.5  # -55.0

	# 1. Floor Slabs cleanly split around Circular Elena Pit (r=7.25 at (0, -54.5)) & East Pool (X=8.5..11.9, Z=-62.5..-46.5)
	_add_floor_slab_rect(arch, "HallFloor_SouthBand", -HALL_HALF_W, HALL_HALF_W, -47.00, Z_AIRLOCK_N)
	_add_floor_slab_rect(arch, "HallFloor_NorthBand", -HALL_HALF_W, HALL_HALF_W, Z_HALL_NORTH, -62.00)
	_add_floor_slab_rect(arch, "HallFloor_WestMiddle", -HALL_HALF_W, -7.50, -62.00, -47.00)
	_add_floor_slab_rect(arch, "HallFloor_PoolStripW_Mid", 7.50, POOL_X0, -62.00, -47.00)
	_add_floor_slab_rect(arch, "HallFloor_PoolStripE_Mid", POOL_X1, HALL_HALF_W, -62.00, -47.00)
	_build_elena_annular_floor_surround(arch)

	# Continuous Analytical Jolt Floor Proxies (solid over Elena lid, omitting open Pool basin!)
	_add_box_proxy("ReactorFloorMainWestProxy", Vector3(HALL_HALF_W + POOL_X0, 0.40, hall_len), Vector3((-HALL_HALF_W + POOL_X0) * 0.5, -0.20, mid_z))
	_add_box_proxy("ReactorFloorPoolSouthProxy", Vector3(HALL_HALF_W - POOL_X0, 0.40, Z_AIRLOCK_N - POOL_Z1), Vector3((POOL_X0 + HALL_HALF_W) * 0.5, -0.20, (POOL_Z1 + Z_AIRLOCK_N) * 0.5))
	_add_box_proxy("ReactorFloorPoolNorthProxy", Vector3(HALL_HALF_W - POOL_X0, 0.40, POOL_Z0 - Z_HALL_NORTH), Vector3((POOL_X0 + HALL_HALF_W) * 0.5, -0.20, (Z_HALL_NORTH + POOL_Z0) * 0.5))
	_add_box_proxy("ReactorFloorPoolEastRimProxy", Vector3(HALL_HALF_W - POOL_X1, 0.40, POOL_Z1 - POOL_Z0), Vector3((POOL_X1 + HALL_HALF_W) * 0.5, -0.20, (POOL_Z0 + POOL_Z1) * 0.5))

	# 2. South Wall (Z = -36.0) cleanly framed around Airlock Portal (X = -1.70..+1.70, Y = 0.0..3.15)
	var s_portal_hw: float = 1.70
	var s_portal_h: float = 3.15
	var s_side_w: float = (HALL_HALF_W + 0.60) - s_portal_hw
	_add_mesh_box(arch, "ReactorSouthWall_L", Vector3(s_side_w, HALL_HEIGHT, 0.70), Vector3(-s_portal_hw - s_side_w * 0.5, HALL_HEIGHT * 0.5, Z_AIRLOCK_N + 0.35), _mat_concrete_wall)
	_add_mesh_box(arch, "ReactorSouthWall_R", Vector3(s_side_w, HALL_HEIGHT, 0.70), Vector3(s_portal_hw + s_side_w * 0.5, HALL_HEIGHT * 0.5, Z_AIRLOCK_N + 0.35), _mat_concrete_wall)
	_add_mesh_box(arch, "ReactorSouthWall_Lintel", Vector3(s_portal_hw * 2.0 + 0.2, HALL_HEIGHT - s_portal_h, 0.70), Vector3(0.0, s_portal_h + (HALL_HEIGHT - s_portal_h) * 0.5, Z_AIRLOCK_N + 0.35), _mat_concrete_wall)
	var dado_sw: float = HALL_HALF_W - s_portal_hw
	_add_mesh_box(arch, "ReactorSouthDado_L", Vector3(dado_sw, 2.20, 0.04), Vector3(-s_portal_hw - dado_sw * 0.5, 1.10, Z_AIRLOCK_N - 0.02), _mat_airlock_dado)
	_add_mesh_box(arch, "ReactorSouthDado_R", Vector3(dado_sw, 2.20, 0.04), Vector3(s_portal_hw + dado_sw * 0.5, 1.10, Z_AIRLOCK_N - 0.02), _mat_airlock_dado)
	_add_mesh_box(arch, "ReactorSouthStripe_L", Vector3(dado_sw, 0.12, 0.05), Vector3(-s_portal_hw - dado_sw * 0.5, 2.24, Z_AIRLOCK_N - 0.025), _mat_airlock_stripe)
	_add_mesh_box(arch, "ReactorSouthStripe_R", Vector3(dado_sw, 0.12, 0.05), Vector3(s_portal_hw + dado_sw * 0.5, 2.24, Z_AIRLOCK_N - 0.025), _mat_airlock_stripe)
	_add_box_proxy("ReactorSouthWallLProxy", Vector3(s_side_w, HALL_HEIGHT, 0.70), Vector3(-s_portal_hw - s_side_w * 0.5, HALL_HEIGHT * 0.5, Z_AIRLOCK_N + 0.35))
	_add_box_proxy("ReactorSouthWallRProxy", Vector3(s_side_w, HALL_HEIGHT, 0.70), Vector3(s_portal_hw + s_side_w * 0.5, HALL_HEIGHT * 0.5, Z_AIRLOCK_N + 0.35))
	_add_box_proxy("ReactorSouthLintelProxy", Vector3(s_portal_hw * 2.0 + 0.2, HALL_HEIGHT - s_portal_h, 0.70), Vector3(0.0, s_portal_h + (HALL_HEIGHT - s_portal_h) * 0.5, Z_AIRLOCK_N + 0.35))
	_add_box_occluder(arch, "ReactorSouthWallOcc_L", Vector3(s_side_w - 0.16, HALL_HEIGHT - 0.12, 0.42), Vector3(-s_portal_hw - 0.08 - (s_side_w - 0.16) * 0.5, HALL_HEIGHT * 0.5, Z_AIRLOCK_N + 0.35))
	_add_box_occluder(arch, "ReactorSouthWallOcc_R", Vector3(s_side_w - 0.16, HALL_HEIGHT - 0.12, 0.42), Vector3(s_portal_hw + 0.08 + (s_side_w - 0.16) * 0.5, HALL_HEIGHT * 0.5, Z_AIRLOCK_N + 0.35))
	_add_box_occluder(arch, "ReactorSouthWallOcc_Lintel", Vector3(s_portal_hw * 2.0 + 0.40, HALL_HEIGHT - s_portal_h - 0.14, 0.42), Vector3(0.0, (s_portal_h + 0.08) + (HALL_HEIGHT - s_portal_h - 0.14) * 0.5, Z_AIRLOCK_N + 0.35))

	# 3. North Wall (Z = -74.0) & East Wall (X = +13.0) & West Wall w/ High-Bay Clerestory Windows (X = -13.0)
	_add_mesh_box(arch, "ReactorNorthWall", Vector3(HALL_HALF_W * 2.0 + 1.2, HALL_HEIGHT, 0.70), Vector3(0.0, HALL_HEIGHT * 0.5, Z_HALL_NORTH - 0.35), _mat_concrete_wall)
	_add_mesh_box(arch, "ReactorNorthDado", Vector3(HALL_HALF_W * 2.0, 2.20, 0.04), Vector3(0.0, 1.10, Z_HALL_NORTH + 0.02), _mat_airlock_dado)
	_add_mesh_box(arch, "ReactorNorthStripe", Vector3(HALL_HALF_W * 2.0, 0.12, 0.05), Vector3(0.0, 2.24, Z_HALL_NORTH + 0.025), _mat_airlock_stripe)
	_add_box_proxy("ReactorNorthWallProxy", Vector3(HALL_HALF_W * 2.0, HALL_HEIGHT, 0.70), Vector3(0.0, HALL_HEIGHT * 0.5, Z_HALL_NORTH - 0.35))

	_add_mesh_box(arch, "ReactorEastWall", Vector3(0.60, HALL_HEIGHT, hall_len), Vector3(HALL_HALF_W + 0.30, HALL_HEIGHT * 0.5, mid_z), _mat_concrete_wall)
	_add_mesh_box(arch, "ReactorEastDado", Vector3(0.04, 2.20, hall_len), Vector3(HALL_HALF_W - 0.02, 1.10, mid_z), _mat_airlock_dado)
	_add_mesh_box(arch, "ReactorEastStripe", Vector3(0.05, 0.12, hall_len), Vector3(HALL_HALF_W - 0.025, 2.24, mid_z), _mat_airlock_stripe)
	_add_box_proxy("ReactorEastWallProxy", Vector3(0.60, HALL_HEIGHT, hall_len), Vector3(HALL_HALF_W + 0.30, HALL_HEIGHT * 0.5, mid_z))

	# West Wall split below/above Clerestory Windows (Y = 10.8..15.2)
	_add_mesh_box(arch, "ReactorWestLowerWall", Vector3(0.60, 10.80, hall_len), Vector3(-HALL_HALF_W - 0.30, 5.40, mid_z), _mat_concrete_wall)
	_add_mesh_box(arch, "ReactorWestUpperWall", Vector3(0.60, 3.30, hall_len), Vector3(-HALL_HALF_W - 0.30, 16.85, mid_z), _mat_concrete_wall)
	_add_mesh_box(arch, "ReactorWestDado", Vector3(0.04, 2.20, hall_len), Vector3(-HALL_HALF_W + 0.02, 1.10, mid_z), _mat_airlock_dado)
	_add_mesh_box(arch, "ReactorWestStripe", Vector3(0.05, 0.12, hall_len), Vector3(-HALL_HALF_W + 0.025, 2.24, mid_z), _mat_airlock_stripe)
	_add_mesh_box(arch, "ReactorWestClerestorySill", Vector3(0.85, 0.24, hall_len), Vector3(-HALL_HALF_W - 0.18, 10.80, mid_z), _mat_concrete_plinth)
	_add_mesh_box(arch, "ReactorWestClerestoryHead", Vector3(0.85, 0.26, hall_len), Vector3(-HALL_HALF_W - 0.18, 15.20, mid_z), _mat_concrete_plinth)
	_add_box_proxy("ReactorWestWallProxy", Vector3(0.60, HALL_HEIGHT, hall_len), Vector3(-HALL_HALF_W - 0.30, HALL_HEIGHT * 0.5, mid_z))

	# Roof Slab
	_add_mesh_box(arch, "ReactorRoofDeck", Vector3(HALL_HALF_W * 2.0 + 1.2, 0.55, hall_len + 1.0), Vector3(0.0, HALL_HEIGHT + 0.25, mid_z), _mat_concrete_wall)
	_add_box_proxy("ReactorRoofProxy", Vector3(HALL_HALF_W * 2.0, 0.55, hall_len), Vector3(0.0, HALL_HEIGHT + 0.25, mid_z))

	# 4. 7 Pairs of Ribbed Columns, RZM Crane Corbels (Y=10.0), Runway Girders, Roof Trusses & West Clerestory Bays
	const R_BAYS: int = 6
	var r_step: float = hall_len / float(R_BAYS)
	var mull_v: Array[Transform3D] = []
	var mull_h: Array[Transform3D] = []
	var post_xf: Array[Transform3D] = []
	var diag_xf: Array[Transform3D] = []
	var pil_armor_xf: Array[Transform3D] = []
	var pil_riser_xf: Array[Transform3D] = []
	var pil_clamp_xf: Array[Transform3D] = []

	for b_idx: int in range(R_BAYS + 1):
		var cz: float = Z_AIRLOCK_N - float(b_idx) * r_step
		for side_sign: float in [-1.0, 1.0]:
			var tag: String = "W" if side_sign < 0.0 else "E"
			var cx: float = side_sign * (HALL_HALF_W - 0.42)
			var face_x: float = cx - side_sign * 0.56
			# Dark weathered concrete pilaster plinth + chamfered concrete cap + steel coping trim
			_add_mesh_box(arch, "RColPlinth_%s_%d" % [tag, b_idx], Vector3(1.12, 1.44, 1.18), Vector3(cx, 0.72, cz), _mat_airlock_rib)
			_add_mesh_box(arch, "RColPlinthCap_%s_%d" % [tag, b_idx], Vector3(1.04, 0.09, 1.10), Vector3(cx, 1.485, cz), _mat_concrete_wall)
			_add_mesh_box(arch, "RColPlinthTrim_%s_%d" % [tag, b_idx], Vector3(1.15, 0.04, 1.21), Vector3(cx, 1.43, cz), _mat_dark_steel)
			# Weathered hazard chevron guard plate at floor level on hall-facing side
			_add_mesh_box(arch, "RColHazardBand_%s_%d" % [tag, b_idx], Vector3(0.024, 0.34, 1.08), Vector3(face_x - side_sign * 0.012, 0.24, cz), _mat_door_chevron)
			# Bolted dark-steel corner-angle armor guards on both hall-facing plinth corners
			for z_corner: float in [-0.57, 0.57]:
				pil_armor_xf.append(Transform3D(Basis.IDENTITY, Vector3(face_x - side_sign * 0.01, 0.72, cz + z_corner)))
				for by_c: float in [0.18, 0.72, 1.26]:
					_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(face_x - side_sign * 0.025, by_c, cz + z_corner * 0.90)))
			# Vertical steel conduit/cable-tray risers with bolted U-clamps on interior pilasters
			if b_idx in [1, 2, 4, 5]:
				var rx_conduit: float = face_x - side_sign * 0.06
				var rz_conduit: float = cz + 0.30
				pil_riser_xf.append(Transform3D(Basis.IDENTITY, Vector3(rx_conduit, 5.45, rz_conduit)))
				pil_riser_xf.append(Transform3D(Basis.IDENTITY, Vector3(rx_conduit, 5.45, rz_conduit - 0.11)))
				for cy_clamp: float in [1.90, 3.60, 5.30, 7.00, 8.70]:
					pil_clamp_xf.append(Transform3D(Basis.IDENTITY, Vector3(rx_conduit + side_sign * 0.02, cy_clamp, rz_conduit - 0.055)))

			if b_idx == 3 and side_sign < 0.0:
				# Split W_3 around WestOperatorObservationBooth (Y = 4.30..7.98) so booth interior & CRT are unobstructed
				var lower_h: float = 4.30 - 1.53
				_add_mesh_box(arch, "RColShaft_W_3_Lower", Vector3(0.88, lower_h, 0.88), Vector3(cx, 1.53 + lower_h * 0.5, cz), _mat_concrete_wall)
				var upper_h: float = HALL_HEIGHT - 7.98
				_add_mesh_box(arch, "RColShaft_W_3_Upper", Vector3(0.88, upper_h, 0.88), Vector3(cx, 7.98 + upper_h * 0.5, cz), _mat_concrete_wall)
			else:
				_add_mesh_box(arch, "RColShaft_%s_%d" % [tag, b_idx], Vector3(0.88, HALL_HEIGHT - 1.53, 0.88), Vector3(cx, 1.53 + (HALL_HEIGHT - 1.53) * 0.5, cz), _mat_concrete_wall)
			# RZM Crane Corbel Bracket (Y=9.4..10.06) + Stiffener Collar + Bearing Pad
			_add_mesh_box(arch, "RColCorbel_%s_%d" % [tag, b_idx], Vector3(1.25, 0.64, 0.78), Vector3(cx - side_sign * 0.72, 9.72, cz), _mat_airlock_rib)
			_add_mesh_box(arch, "RColCorbelGusset_%s_%d" % [tag, b_idx], Vector3(1.18, 0.16, 0.84), Vector3(cx - side_sign * 0.68, 9.36, cz), _mat_dark_steel)
			_add_mesh_box(arch, "RColBearPad_%s_%d" % [tag, b_idx], Vector3(0.74, 0.08, 0.86), Vector3(side_sign * CRANE_RAIL_X, 10.08, cz), _mat_dark_steel)
			if b_idx > 0 and b_idx < R_BAYS:
				if b_idx == 3 and side_sign < 0.0:
					_add_box_proxy("RColProxy_W_3_Lower", Vector3(1.12, 4.30, 1.18), Vector3(cx, 2.15, cz))
					var upper_ph: float = HALL_HEIGHT - 7.98
					_add_box_proxy("RColProxy_W_3_Upper", Vector3(1.12, upper_ph, 1.18), Vector3(cx, 7.98 + upper_ph * 0.5, cz))
				else:
					_add_box_proxy("RColProxy_%s_%d" % [tag, b_idx], Vector3(1.12, HALL_HEIGHT, 1.18), Vector3(cx, HALL_HEIGHT * 0.5, cz))

		if b_idx < R_BAYS:
			var bay_cz: float = cz - r_step * 0.5
			var win_w: float = r_step - 1.15
			var win_h: float = 4.10
			var win_cy: float = 13.00
			var win_x: float = -HALL_HALF_W - 0.42
			var g_mi: MeshInstance3D = _add_mesh_box(arch, "WestClerestoryGlass_%d" % b_idx, Vector3(0.08, win_h, win_w), Vector3(win_x, win_cy, bay_cz), _mat_wire_glass)
			g_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			# Exterior dark steel light-well back wall behind West window
			var w_back: MeshInstance3D = _add_mesh_box(arch, "WestLightWellBack_%d" % b_idx, Vector3(0.20, 4.9, win_w + 0.4), Vector3(-HALL_HALF_W - 1.35, win_cy, bay_cz), _mat_concrete_wall)
			w_back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for vi: int in range(5):
				var vz: float = bay_cz - win_w * 0.40 + float(vi) * (win_w * 0.20)
				mull_v.append(Transform3D(Basis.IDENTITY, Vector3(win_x + 0.08, win_cy, vz)))
			for hi: int in range(3):
				var hy: float = win_cy - win_h * 0.28 + float(hi) * (win_h * 0.28)
				mull_h.append(Transform3D(Basis.IDENTITY, Vector3(win_x + 0.08, hy, bay_cz)))

		# Open-web steel Pratt Roof Trusses (Y = 16.2..18.0)
		_add_mesh_box(arch, "RTrussBot_%d" % b_idx, Vector3(25.2, 0.24, 0.30), Vector3(0.0, 16.25, cz), _mat_dark_steel)
		_add_mesh_box(arch, "RTrussTop_%d" % b_idx, Vector3(25.2, 0.26, 0.32), Vector3(0.0, 18.05, cz), _mat_dark_steel)
		var panel_w: float = 23.2 / 8.0
		for pi: int in range(9):
			var px: float = -11.6 + float(pi) * panel_w
			post_xf.append(Transform3D(Basis.IDENTITY, Vector3(px, 17.15, cz)))
			if pi < 8:
				var slope: float = atan2(1.80, panel_w)
				var rz: float = slope if px < 0.0 else -slope
				diag_xf.append(Transform3D(Basis(Vector3.BACK, rz), Vector3(px + panel_w * 0.5, 17.15, cz)))

	_spawn_mm_boxes(arch, "PilasterCornerArmorMM", Vector3(0.08, 1.44, 0.08), pil_armor_xf, _mat_dark_steel)
	_spawn_mm_cyls(arch, "PilasterConduitRisersMM", 0.026, 7.90, pil_riser_xf, _mat_galvanized, 8)
	_spawn_mm_boxes(arch, "PilasterConduitClampsMM", Vector3(0.07, 0.045, 0.24), pil_clamp_xf, _mat_cast_iron)
	_spawn_mm_boxes(arch, "WestClerestoryMullV_MM", Vector3(0.09, 4.08, 0.065), mull_v, _mat_dark_steel)
	_spawn_mm_boxes(arch, "WestClerestoryMullH_MM", Vector3(0.09, 0.065, r_step - 1.15), mull_h, _mat_dark_steel)
	_spawn_mm_boxes(arch, "RTrussPostsMM", Vector3(0.16, 1.72, 0.20), post_xf, _mat_dark_steel)
	_spawn_mm_boxes(arch, "RTrussDiagsMM", Vector3(3.38, 0.14, 0.16), diag_xf, _mat_dark_steel)

	# Heavy Crane Runway I-Beam Girders at X = ±11.65, Rail Top = 10.60 (with stiffener ribs, splice plates, caution stripe, kick-plates & festoon loops)
	var girder_rib_xf: Array[Transform3D] = []
	var girder_splice_xf: Array[Transform3D] = []
	var festoon_trolley_xf: Array[Transform3D] = []
	for side_sign: float in [-1.0, 1.0]:
		var rx: float = side_sign * CRANE_RAIL_X
		var in_sign: float = -side_sign
		var tag: String = "W" if side_sign < 0.0 else "E"
		_add_mesh_box(arch, "RZMBotFlange_%s" % tag, Vector3(0.52, 0.08, hall_len - 0.6), Vector3(rx, 10.14, mid_z), _mat_dark_steel)
		_add_mesh_box(arch, "RZMWeb_%s" % tag, Vector3(0.12, 0.32, hall_len - 0.6), Vector3(rx, 10.33, mid_z), _mat_olive_steel)
		_add_mesh_box(arch, "RZMTopFlange_%s" % tag, Vector3(0.52, 0.08, hall_len - 0.6), Vector3(rx, 10.52, mid_z), _mat_dark_steel)
		_add_mesh_box(arch, "RZMRunwayRail_%s" % tag, Vector3(0.12, 0.09, hall_len - 0.6), Vector3(rx, 10.58, mid_z), _mat_cast_iron)
		# Faded yellow/black caution stripe along inner bottom flange & catwalk kick-plate on top edge
		_add_mesh_box(arch, "RZMCautionStripe_%s" % tag, Vector3(0.02, 0.075, hall_len - 0.8), Vector3(rx + in_sign * 0.265, 10.14, mid_z), _mat_door_chevron)
		_add_mesh_box(arch, "RZMCatwalkKickPlate_%s" % tag, Vector3(0.03, 0.14, hall_len - 0.8), Vector3(rx + in_sign * 0.245, 10.63, mid_z), _mat_dark_steel)
		# Vertical steel web stiffener ribs every ~1.85m along both inner & outer web faces
		for rib_i: int in range(20):
			var rz_rib: float = lerpf(Z_HALL_NORTH + 0.8, Z_AIRLOCK_N - 0.8, float(rib_i) / 19.0)
			girder_rib_xf.append(Transform3D(Basis.IDENTITY, Vector3(rx + in_sign * 0.15, 10.33, rz_rib)))
			girder_rib_xf.append(Transform3D(Basis.IDENTITY, Vector3(rx - in_sign * 0.15, 10.33, rz_rib)))
		# Bolted splice plates at bay joints with hex rivets
		for sp_i: int in range(1, R_BAYS):
			var sp_z: float = Z_AIRLOCK_N - float(sp_i) * r_step
			var sp_x: float = rx + in_sign * 0.08
			girder_splice_xf.append(Transform3D(Basis.IDENTITY, Vector3(sp_x, 10.33, sp_z)))
			for by_s: float in [10.24, 10.42]:
				for bz_s: float in [-0.20, -0.07, 0.07, 0.20]:
					_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(sp_x + in_sign * 0.025, by_s, sp_z + bz_s)))

	_spawn_mm_boxes(arch, "RZMGirderStiffenerRibsMM", Vector3(0.18, 0.30, 0.045), girder_rib_xf, _mat_dark_steel)
	_spawn_mm_boxes(arch, "RZMGirderSplicePlatesMM", Vector3(0.035, 0.28, 0.54), girder_splice_xf, _mat_cast_iron)

	# Festoon power cable track & draped catenary cable loops under West crane girder
	var fest_x: float = -CRANE_RAIL_X + 0.22
	_add_mesh_box(arch, "RZMFestoonTrackW", Vector3(0.05, 0.05, hall_len - 2.4), Vector3(fest_x, 10.04, mid_z), _mat_cast_iron)
	for fl_i: int in range(9):
		var z0_f: float = lerpf(Z_HALL_NORTH + 2.0, Z_AIRLOCK_N - 2.0, float(fl_i) / 9.0)
		var z1_f: float = lerpf(Z_HALL_NORTH + 2.0, Z_AIRLOCK_N - 2.0, float(fl_i + 1) / 9.0)
		var zm_f: float = (z0_f + z1_f) * 0.5
		festoon_trolley_xf.append(Transform3D(Basis.IDENTITY, Vector3(fest_x, 9.99, z0_f)))
		var loop_pts: Array[Vector3] = [
			Vector3(fest_x, 9.96, z0_f),
			Vector3(fest_x, 9.52, lerpf(z0_f, zm_f, 0.55)),
			Vector3(fest_x, 9.34, zm_f),
			Vector3(fest_x, 9.52, lerpf(zm_f, z1_f, 0.45)),
			Vector3(fest_x, 9.96, z1_f),
		]
		var f_mi: MeshInstance3D = MeshInstance3D.new()
		f_mi.name = "RZMFestoonLoop_%d" % fl_i
		f_mi.mesh = _build_swept_tube_mesh(loop_pts, 0.022, 6, false)
		f_mi.material_override = _mat_rubber
		f_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arch.add_child(f_mi)
	_spawn_mm_boxes(arch, "RZMFestoonTrolleysMM", Vector3(0.08, 0.09, 0.10), festoon_trolley_xf, _mat_dark_steel, false)


func _build_elena_annular_floor_surround(parent: Node3D) -> void:
	# Exact SurfaceTool annular floor plate bridging [-7.50..+7.50] x [-62.00..-47.00] to circular pit r = 7.25!
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs: int = 64
	var half_s: float = 7.50
	for i: int in range(segs):
		var a0: float = TAU * float(i) / float(segs)
		var a1: float = TAU * float(i + 1) / float(segs)
		var p_in0: Vector3 = ELENA_CENTER + Vector3(cos(a0) * ELENA_CUT_R, 0.0, sin(a0) * ELENA_CUT_R)
		var p_in1: Vector3 = ELENA_CENTER + Vector3(cos(a1) * ELENA_CUT_R, 0.0, sin(a1) * ELENA_CUT_R)
		var p_out0: Vector3 = ELENA_CENTER + _project_to_square(cos(a0), sin(a0), half_s)
		var p_out1: Vector3 = ELENA_CENTER + _project_to_square(cos(a1), sin(a1), half_s)
		_st_add_oriented_quad(st, p_in0, p_out0, p_out1, p_in1, Vector3.UP)
	st.generate_normals()
	st.generate_tangents()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "ElenaAnnularFloorSurround"
	mi.mesh = st.commit()
	mi.material_override = _mat_wet_floor
	parent.add_child(mi)


func _project_to_square(cx: float, sz: float, half_s: float) -> Vector3:
	var scale_f: float = half_s / maxf(absf(cx), absf(sz))
	return Vector3(cx * scale_f, 0.0, sz * scale_f)


# ==============================================================================
# 3. WEST ELEVATED RZM OPERATOR OBSERVATION BOOTH ("ОПЕРАТОРСКАЯ РЗМ")
# ==============================================================================
func _build_west_operator_observation_booth() -> void:
	var booth: Node3D = Node3D.new()
	booth.name = "WestOperatorObservationBooth"
	booth.position = Vector3(-11.40, 4.60, -54.50)
	add_child(booth)
	_booth_root = booth
	var bp: Vector3 = booth.position

	# Concrete cantilevered deck + Heavy Riveted Webbed Steel I-Beam / Gusseted Truss Cantilever Brackets
	_add_mesh_box(booth, "BoothFloorSlab", Vector3(3.20, 0.34, 8.20), Vector3(0.0, -0.17, 0.0), _mat_airlock_rib)
	_add_mesh_box(booth, "BoothFloorEdgeFascia", Vector3(0.08, 0.36, 8.24), Vector3(1.60, -0.17, 0.0), _mat_dark_steel)
	var k_stiff_xf: Array[Transform3D] = []
	for kz: float in [-3.4, 0.0, 3.4]:
		var ktag: String = str(int(kz * 10.0))
		# Heavy bolted wall anchor plate + hex-bolt ring
		_add_mesh_box(booth, "BoothKneeAnchor_%s" % ktag, Vector3(0.10, 2.05, 0.64), Vector3(-1.54, -1.16, kz), _mat_cast_iron)
		for by_k: float in [-2.02, -1.52, -1.02, -0.52, -0.24]:
			for bz_k: float in [-0.24, 0.24]:
				_bolt_xf.append(Transform3D(Basis.IDENTITY, bp + Vector3(-1.48, by_k, kz + bz_k)))
		# Top horizontal steel flange beam under floor slab
		_add_mesh_box(booth, "BoothKneeTopFlange_%s" % ktag, Vector3(2.96, 0.09, 0.42), Vector3(-0.08, -0.37, kz), _mat_dark_steel)
		# Diagonal lower compression I-beam flange (from X=-1.50, Y=-2.05 up to X=+1.35, Y=-0.42)
		_add_mesh_box(booth, "BoothKneeBotFlange_%s" % ktag, Vector3(3.26, 0.11, 0.42), Vector3(-0.08, -1.24, kz), _mat_dark_steel, Vector3(0.0, 0.0, 29.8))
		# Recessed steel web plate between top & diagonal flanges
		_add_mesh_box(booth, "BoothKneeWebUpper_%s" % ktag, Vector3(2.40, 0.66, 0.10), Vector3(-0.32, -0.74, kz), _mat_olive_steel)
		_add_mesh_box(booth, "BoothKneeWebLower_%s" % ktag, Vector3(1.25, 0.72, 0.10), Vector3(-0.88, -1.36, kz), _mat_olive_steel)
		# Bolted front end-cap plate + rivets
		_add_mesh_box(booth, "BoothKneeEndCap_%s" % ktag, Vector3(0.08, 0.26, 0.44), Vector3(1.38, -0.44, kz), _mat_cast_iron)
		for bz_e: float in [-0.15, 0.15]:
			_bolt_xf.append(Transform3D(Basis.IDENTITY, bp + Vector3(1.43, -0.44, kz + bz_e)))
		# 3 vertical/diagonal web stiffener ribs on both sides of each cantilever web
		for sx_k: float in [-1.05, -0.35, 0.35]:
			var st_h: float = lerpf(1.42, 0.42, (sx_k + 1.05) / 1.40)
			var st_y: float = -0.40 - st_h * 0.5
			for sz_side: float in [-0.13, 0.13]:
				k_stiff_xf.append(Transform3D(Basis.IDENTITY, Vector3(sx_k, st_y, kz + sz_side)))
	_spawn_mm_boxes(booth, "BoothKneeStiffenersMM", Vector3(0.06, 0.68, 0.14), k_stiff_xf, _mat_dark_steel)

	# Roof deck + chamfered steel cornice drip-edge
	_add_mesh_box(booth, "BoothRoofDeck", Vector3(3.40, 0.28, 8.40), Vector3(0.05, 3.25, 0.0), _mat_airlock_rib)
	_add_mesh_box(booth, "BoothRoofCorniceE", Vector3(0.14, 0.18, 8.48), Vector3(1.76, 3.30, 0.0), _mat_dark_steel)
	_add_mesh_box(booth, "BoothRoofDripLipE", Vector3(0.16, 0.045, 8.52), Vector3(1.82, 3.39, 0.0), _mat_cast_iron, Vector3(0.0, 0.0, -14.0))
	_add_mesh_box(booth, "BoothRoofCorniceN", Vector3(3.52, 0.18, 0.12), Vector3(0.06, 3.30, -4.22), _mat_dark_steel)
	_add_mesh_box(booth, "BoothRoofCorniceS", Vector3(3.52, 0.18, 0.12), Vector3(0.06, 3.30, 4.22), _mat_dark_steel)

	# Roof-mounted Soviet HVAC unit + galvanized exhaust duct + louvered intake + bolted PA horn + crimson exterior beacon + conduits
	_add_mesh_box(booth, "BoothRoofHvacBase", Vector3(1.32, 0.08, 1.88), Vector3(-0.32, 3.43, -1.75), _mat_cast_iron)
	_add_mesh_box(booth, "BoothRoofHvacBody", Vector3(1.18, 0.72, 1.72), Vector3(-0.32, 3.83, -1.75), _mat_olive_steel)
	_add_mesh_box(booth, "BoothRoofHvacCap", Vector3(1.26, 0.06, 1.80), Vector3(-0.32, 4.21, -1.75), _mat_dark_steel)
	for lv_i: int in range(6):
		_add_mesh_box(booth, "BoothHvacLouver_%d" % lv_i, Vector3(0.04, 0.045, 1.38), Vector3(0.28, 3.58 + float(lv_i) * 0.095, -1.75), _mat_galvanized, Vector3(0.0, 0.0, -28.0))
	_add_mesh_box(booth, "BoothRoofExhaustDuct", Vector3(0.84, 0.36, 0.42), Vector3(-1.26, 3.78, -1.75), _mat_galvanized)
	_add_mesh_box(booth, "BoothRoofDuctFlange", Vector3(0.06, 0.44, 0.50), Vector3(-0.92, 3.78, -1.75), _mat_dark_steel)
	# Bolted PA loudspeaker horn aimed East over Elena
	_add_mesh_cyl(booth, "BoothPaMast", 0.028, 0.48, Vector3(1.15, 3.63, 2.35), _mat_dark_steel, Vector3.ZERO, 10)
	_add_mesh_box(booth, "BoothPaBase", Vector3(0.18, 0.04, 0.18), Vector3(1.15, 3.41, 2.35), _mat_cast_iron)
	_add_mesh_cyl(booth, "BoothPaDriver", 0.065, 0.16, Vector3(1.22, 3.84, 2.35), _mat_olive_steel, Vector3(0.0, 0.0, 78.0), 12)
	_add_mesh_cyl(booth, "BoothPaBell", 0.145, 0.24, Vector3(1.40, 3.80, 2.35), _mat_galvanized, Vector3(0.0, 0.0, 78.0), 14)
	# Crimson exterior warning beacon on SE roof corner
	_add_mesh_cyl(booth, "BoothRoofBeaconBase", 0.09, 0.08, Vector3(1.36, 3.43, 3.55), _mat_cast_iron, Vector3.ZERO, 12)
	_add_mesh_cyl(booth, "BoothRoofBeaconLens", 0.068, 0.16, Vector3(1.36, 3.55, 3.55), _mat_beacon_red, Vector3.ZERO, 12)
	_add_mesh_cyl(booth, "BoothRoofBeaconCap", 0.075, 0.03, Vector3(1.36, 3.64, 3.55), _mat_dark_steel, Vector3.ZERO, 12)
	# Roof steel conduits with U-clamps
	_add_mesh_cyl(booth, "BoothRoofConduitMain", 0.022, 5.40, Vector3(0.95, 3.42, 0.85), _mat_galvanized, Vector3(90.0, 0.0, 0.0), 8)
	_add_mesh_cyl(booth, "BoothRoofConduitBranch", 0.020, 1.35, Vector3(0.28, 3.42, -1.75), _mat_galvanized, Vector3(0.0, 0.0, 90.0), 8)
	for rc_z: float in [-1.40, 0.0, 1.40, 2.80]:
		_add_mesh_box(booth, "BoothRoofClamp_%d" % int(rc_z * 10.0), Vector3(0.09, 0.04, 0.05), Vector3(0.95, 3.42, rc_z), _mat_cast_iron)

	# East lower wall cladding with seamed/riveted steel fascia ribs + trim rails
	_add_mesh_box(booth, "BoothLowerWallE", Vector3(0.24, 0.82, 8.00), Vector3(1.42, 0.41, 0.0), _mat_olive_steel)
	_add_mesh_box(booth, "BoothLowerWallTopRail", Vector3(0.30, 0.06, 8.06), Vector3(1.44, 0.82, 0.0), _mat_dark_steel)
	_add_mesh_box(booth, "BoothLowerWallBotRail", Vector3(0.30, 0.06, 8.06), Vector3(1.44, 0.03, 0.0), _mat_dark_steel)
	var fascia_rib_xf: Array[Transform3D] = []
	for fr_i: int in range(9):
		var fr_z: float = lerpf(-3.80, 3.80, float(fr_i) / 8.0)
		fascia_rib_xf.append(Transform3D(Basis.IDENTITY, Vector3(1.555, 0.41, fr_z)))
		_bolt_xf.append(Transform3D(Basis.IDENTITY, bp + Vector3(1.575, 0.74, fr_z)))
		_bolt_xf.append(Transform3D(Basis.IDENTITY, bp + Vector3(1.575, 0.10, fr_z)))
	_spawn_mm_boxes(booth, "BoothEastFasciaRibsMM", Vector3(0.035, 0.76, 0.055), fascia_rib_xf, _mat_dark_steel)
	_add_mesh_box(booth, "BoothSideWallN", Vector3(3.00, 3.10, 0.24), Vector3(0.0, 1.55, -3.98), _mat_concrete_wall)

	# South Wall (Z = -50.52) split cleanly around walkable 1.15m doorway (X = -11.90..-10.75)
	_add_mesh_box(booth, "BoothSideWallS_W", Vector3(1.00, 3.10, 0.24), Vector3(-1.00, 1.55, 3.98), _mat_concrete_wall)
	_add_mesh_box(booth, "BoothSideWallS_E", Vector3(0.89, 3.10, 0.24), Vector3(1.095, 1.55, 3.98), _mat_concrete_wall)
	_add_mesh_box(booth, "BoothSideWallS_Lintel", Vector3(1.15, 0.85, 0.24), Vector3(0.075, 2.675, 3.98), _mat_concrete_wall)
	# Recessed bolted steel bulkhead doorframe + weatherstrip seal + flange bolts (1.15m clear path!)
	_add_mesh_box(booth, "BoothDoorJambW", Vector3(0.06, 2.26, 0.30), Vector3(-0.495, 1.13, 3.98), _mat_doorframe_iron)
	_add_mesh_box(booth, "BoothDoorJambE", Vector3(0.06, 2.26, 0.30), Vector3(0.645, 1.13, 3.98), _mat_doorframe_iron)
	_add_mesh_box(booth, "BoothDoorHeader", Vector3(1.22, 0.07, 0.30), Vector3(0.075, 2.255, 3.98), _mat_doorframe_iron)
	_add_mesh_box(booth, "BoothDoorCasingW", Vector3(0.09, 2.34, 0.03), Vector3(-0.54, 1.17, 4.115), _mat_dark_steel)
	_add_mesh_box(booth, "BoothDoorCasingE", Vector3(0.09, 2.34, 0.03), Vector3(0.69, 1.17, 4.115), _mat_dark_steel)
	_add_mesh_box(booth, "BoothDoorCasingTop", Vector3(1.32, 0.09, 0.03), Vector3(0.075, 2.31, 4.115), _mat_dark_steel)
	_add_mesh_box(booth, "BoothDoorWeatherstripW", Vector3(0.015, 2.22, 0.04), Vector3(-0.462, 1.11, 3.94), _mat_rubber)
	_add_mesh_box(booth, "BoothDoorWeatherstripE", Vector3(0.015, 2.22, 0.04), Vector3(0.612, 1.11, 3.94), _mat_rubber)
	for db_y: float in [0.28, 0.88, 1.48, 2.08]:
		_bolt_xf.append(Transform3D(Basis.IDENTITY, bp + Vector3(-0.54, db_y, 4.135)))
		_bolt_xf.append(Transform3D(Basis.IDENTITY, bp + Vector3(0.69, db_y, 4.135)))
	_add_mesh_box(booth, "BoothDoorThreshold", Vector3(1.14, 0.014, 0.32), Vector3(0.075, 0.007, 3.98), _mat_tread_plate)
	# Open steel door leaf latched inward beside East wall segment + heavy hinge barrels + door-closer arm + kickplate
	_add_mesh_box(booth, "BoothDoorLeafOpen", Vector3(0.96, 2.18, 0.055), Vector3(0.60, 1.10, 3.36), _mat_olive_steel, Vector3(0.0, 88.0, 0.0))
	_add_mesh_box(booth, "BoothDoorLeafKickPlate", Vector3(0.92, 0.34, 0.068), Vector3(0.60, 0.20, 3.36), _mat_dark_steel, Vector3(0.0, 88.0, 0.0))
	_add_mesh_box(booth, "BoothDoorLeafRib", Vector3(0.92, 0.05, 0.072), Vector3(0.60, 1.24, 3.36), _mat_dark_steel, Vector3(0.0, 88.0, 0.0))
	for hy_b: float in [0.32, 1.12, 1.92]:
		_add_mesh_cyl(booth, "BoothDoorHingeBarrel_%d" % int(hy_b * 10.0), 0.024, 0.14, Vector3(0.62, hy_b, 3.84), _mat_cast_iron, Vector3.ZERO, 10)
	_add_mesh_box(booth, "BoothDoorCloserBody", Vector3(0.24, 0.06, 0.07), Vector3(0.46, 2.22, 3.82), _mat_cast_iron)
	_add_mesh_box(booth, "BoothDoorCloserArm", Vector3(0.028, 0.028, 0.42), Vector3(0.54, 2.20, 3.62), _mat_dark_steel, Vector3(0.0, -14.0, 0.0))
	_add_mesh_box(booth, "BoothDoorHandleOpen", Vector3(0.08, 0.03, 0.14), Vector3(0.55, 1.06, 2.98), _mat_brass)
	_add_plaque(booth, "BoothDoorPlaque", Vector3(0.075, 2.58, 4.115), Vector3.ZERO, 0.96, 0.22, "ОПЕРАТОРСКАЯ РЗМ", "ВХОД ПО ДОПУСКУ • БЛОК 4", Color("#ffb000"), false)

	# Bolted observation window frame facing East onto Elena: sloped glass + perimeter bolted frame + rubber gasket + sun/rain brow + bolt-studded mullions
	var win: MeshInstance3D = _add_mesh_box(booth, "BoothObservationGlass", Vector3(0.06, 2.42, 7.60), Vector3(1.52, 1.96, 0.0), _mat_cab_glass, Vector3(0.0, 0.0, -8.0))
	win.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_mesh_box(booth, "BoothWinHeaderBar", Vector3(0.18, 0.14, 7.82), Vector3(1.69, 3.10, 0.0), _mat_doorframe_iron)
	_add_mesh_box(booth, "BoothWinSillApron", Vector3(0.22, 0.10, 7.82), Vector3(1.36, 0.84, 0.0), _mat_doorframe_iron)
	_add_mesh_box(booth, "BoothWinGasketTop", Vector3(0.10, 0.04, 7.64), Vector3(1.67, 3.03, 0.0), _mat_rubber)
	_add_mesh_box(booth, "BoothWinGasketBot", Vector3(0.10, 0.04, 7.64), Vector3(1.37, 0.89, 0.0), _mat_rubber)
	# Angled exterior sun/rain-drip brow above sloped glass
	_add_mesh_box(booth, "BoothWinSunBrow", Vector3(0.38, 0.055, 7.96), Vector3(1.88, 3.16, 0.0), _mat_dark_steel, Vector3(0.0, 0.0, -22.0))
	for mz: float in [-3.8, -1.9, 0.0, 1.9, 3.8]:
		_add_mesh_box(booth, "BoothWindowMullion_%d" % int(mz * 10.0), Vector3(0.16, 2.48, 0.13), Vector3(1.52, 1.96, mz), _mat_dark_steel, Vector3(0.0, 0.0, -8.0))
		_add_mesh_box(booth, "BoothWindowMullionCap_%d" % int(mz * 10.0), Vector3(0.04, 2.44, 0.09), Vector3(1.60, 1.96, mz), _mat_cast_iron, Vector3(0.0, 0.0, -8.0))
		for bm_i: int in range(5):
			var mf: float = float(bm_i) / 4.0
			var bmy: float = lerpf(1.02, 2.90, mf)
			var bmx: float = lerpf(1.48, 1.75, mf)
			_bolt_xf.append(Transform3D(Basis.IDENTITY, bp + Vector3(bmx, bmy, mz)))

	# Overhead booth bulkhead luminaire + caged diffuser grille
	_add_mesh_box(booth, "BoothLampHousing", Vector3(0.30, 0.08, 1.28), Vector3(0.25, 3.06, 0.0), _mat_dark_steel)
	_add_mesh_box(booth, "BoothLampDiffuser", Vector3(0.20, 0.03, 1.15), Vector3(0.25, 3.01, 0.0), _mat_lamp_bulb)
	for cg_x: float in [-0.08, 0.0, 0.08]:
		_add_mesh_box(booth, "BoothLampCageLong_%d" % int(cg_x * 100.0), Vector3(0.012, 0.014, 1.22), Vector3(0.25 + cg_x, 2.985, 0.0), _mat_cast_iron)
	for cg_i: int in range(7):
		var cg_z: float = lerpf(-0.56, 0.56, float(cg_i) / 6.0)
		_add_mesh_box(booth, "BoothLampCageCross_%d" % cg_i, Vector3(0.24, 0.014, 0.012), Vector3(0.25, 2.985, cg_z), _mat_cast_iron)

	# Rear wall illuminated Core Status Mimic Board (dimmed ~75% so it never blows out the booth glare)
	var crt_tex: ImageTexture = _make_crt_elena_texture()
	_add_mesh_box(booth, "WallMimicChassis", Vector3(0.14, 1.25, 3.40), Vector3(-1.42, 1.92, 0.0), _mat_olive_steel)
	_add_mesh_box(booth, "WallMimicFrame", Vector3(0.04, 1.08, 3.20), Vector3(-1.34, 1.92, 0.0), _mat_dark_steel)
	_add_textured_quad(booth, "WallMimicCoreDisplay", Vector2(1.40, 0.96), Vector3(-1.31, 1.92, -0.78), Vector3(0.0, 90.0, 0.0), crt_tex, Color("#33ff66"), 0.42)
	_add_textured_quad(booth, "WallMimicTelemetryDisplay", Vector2(1.40, 0.96), Vector3(-1.31, 1.92, 0.78), Vector3(0.0, 90.0, 0.0), crt_tex, Color("#ffb000"), 0.34)

	# Booth Interior: Sloped 1984 Soviet RZM Control Console Desk along East window sill (X = +0.76..+1.30, Z = -3.10..+2.10)
	_add_mesh_box(booth, "RzmConsolePedestalN", Vector3(0.54, 0.76, 0.72), Vector3(1.02, 0.38, -2.55), _mat_olive_steel)
	_add_mesh_box(booth, "RzmConsolePedestalS", Vector3(0.54, 0.76, 0.72), Vector3(1.02, 0.38, 1.55), _mat_olive_steel)
	_add_mesh_box(booth, "RzmConsoleKickBase", Vector3(0.50, 0.08, 5.10), Vector3(1.04, 0.04, -0.50), _mat_dark_steel)
	_add_mesh_box(booth, "RzmConsoleBody", Vector3(0.56, 0.24, 5.18), Vector3(1.02, 0.76, -0.50), _mat_olive_steel)
	_add_mesh_box(booth, "RzmConsoleSlopedDeck", Vector3(0.52, 0.055, 5.12), Vector3(1.01, 0.92, -0.50), _mat_bakelite, Vector3(0.0, 0.0, 22.0))
	_add_mesh_box(booth, "RzmConsoleUpperTurret", Vector3(0.24, 0.22, 4.96), Vector3(1.18, 1.04, -0.50), _mat_dark_steel)
	# 4 Recessed analog dial faces along upper turret facing West into booth
	var console_dial_tex: ImageTexture = _make_dp_dial_texture(0.54, 0.78)
	for di: int in range(4):
		var dz_c: float = lerpf(-2.10, 1.10, float(di) / 3.0)
		var dial_col: Color = Color("#33ff66") if di < 3 else Color("#ffb000")
		_add_mesh_box(booth, "RzmConsoleDialBezel_%d" % di, Vector3(0.03, 0.16, 0.18), Vector3(1.055, 1.04, dz_c), _mat_cast_iron)
		_add_textured_quad(booth, "RzmConsoleDialFace_%d" % di, Vector2(0.14, 0.12), Vector3(1.036, 1.04, dz_c), Vector3(0.0, -90.0, 0.0), console_dial_tex, dial_col, 0.65)
	# Illuminated indicator button arrays on sloped Bakelite desk
	var btn_mats: Array[Material] = [_mat_phosphor_glow, _mat_amber_glow, _mat_phosphor_glow, _mat_beacon_red, _mat_amber_glow, _mat_phosphor_glow]
	for bi: int in range(12):
		var bz_c: float = lerpf(-2.40, 1.40, float(bi) / 11.0)
		_add_mesh_box(booth, "RzmConsoleIndBtn_%d" % bi, Vector3(0.032, 0.022, 0.042), Vector3(0.95, 0.935, bz_c), btn_mats[bi % btn_mats.size()], Vector3(0.0, 0.0, 22.0))
	# Dual steel crane joystick levers with Bakelite ball grips in rubber boots
	for jz: float in [-0.88, -0.44]:
		var jtag: String = "N" if jz < -0.66 else "S"
		_add_mesh_cyl(booth, "RzmJoystickBoot_%s" % jtag, 0.042, 0.05, Vector3(0.89, 0.905, jz), _mat_rubber, Vector3.ZERO, 10)
		_add_mesh_cyl(booth, "RzmJoystickShaft_%s" % jtag, 0.011, 0.22, Vector3(0.87, 1.01, jz), _mat_stainless, Vector3(0.0, 0.0, 12.0), 8)
		_add_mesh_cyl(booth, "RzmJoystickGrip_%s" % jtag, 0.026, 0.052, Vector3(0.85, 1.12, jz), _mat_bakelite, Vector3(0.0, 0.0, 12.0), 10)
	# Coiled Bakelite desk intercom handset at South end of console
	_add_mesh_box(booth, "RzmDeskPhoneBase", Vector3(0.16, 0.07, 0.22), Vector3(0.92, 0.91, 1.48), _mat_bakelite)
	_add_mesh_cyl(booth, "RzmDeskPhoneHandset", 0.022, 0.22, Vector3(0.92, 0.97, 1.48), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 10)
	# Weathered steel swivel operator chair (positioned clear of walkable South doorway corridor!)
	var chair_pos: Vector3 = Vector3(0.16, 0.0, -0.65)
	_add_mesh_cyl(booth, "RzmChairColumn", 0.032, 0.44, chair_pos + Vector3(0.0, 0.26, 0.0), _mat_cast_iron, Vector3.ZERO, 10)
	for sp_i: int in range(5):
		var ang_deg: float = float(sp_i) * 72.0
		var ang_rad: float = deg_to_rad(ang_deg)
		_add_mesh_box(booth, "RzmChairLeg_%d" % sp_i, Vector3(0.28, 0.035, 0.045), chair_pos + Vector3(cos(ang_rad) * 0.14, 0.04, sin(ang_rad) * 0.14), _mat_dark_steel, Vector3(0.0, -ang_deg, 0.0))
	_add_mesh_cyl(booth, "RzmChairSeat", 0.23, 0.065, chair_pos + Vector3(0.0, 0.50, 0.0), _mat_rubber, Vector3.ZERO, 14)
	_add_mesh_box(booth, "RzmChairBackPost", Vector3(0.04, 0.42, 0.06), chair_pos + Vector3(-0.22, 0.68, 0.0), _mat_dark_steel)
	_add_mesh_box(booth, "RzmChairBackrest", Vector3(0.055, 0.26, 0.38), chair_pos + Vector3(-0.20, 0.84, 0.0), _mat_rubber)

	_add_plaque(booth, "BoothSignPlaque", Vector3(1.58, 0.46, 0.0), Vector3(0.0, 90.0, 0.0), 2.40, 0.34, "ОПЕРАТОРСКАЯ РЗМ-488", "УЧАСТОК ПЕРЕГРУЗКИ • БЛОК № 4", Color("#cfc7b0"), false)

	# Hollow Analytical Jolt Proxies (trimesh=0, floor slab Y_top=4.60, open 1.15m South doorway!)
	_add_box_proxy("BoothFloorProxy", Vector3(3.20, 0.34, 8.20), Vector3(-11.40, 4.43, -54.50))
	_add_box_proxy("BoothRoofProxy", Vector3(3.40, 0.28, 8.40), Vector3(-11.35, 7.85, -54.50))
	_add_box_proxy("BoothWallNProxy", Vector3(3.00, 3.10, 0.24), Vector3(-11.40, 6.15, -58.48))
	_add_box_proxy("BoothWallEProxy", Vector3(0.32, 3.10, 8.00), Vector3(-9.94, 6.15, -54.50))
	_add_box_proxy("BoothWallSWProxy", Vector3(1.00, 3.10, 0.24), Vector3(-12.40, 6.15, -50.52))
	_add_box_proxy("BoothWallSEProxy", Vector3(0.89, 3.10, 0.24), Vector3(-10.305, 6.15, -50.52))
	_add_box_proxy("BoothWallSLintelProxy", Vector3(1.15, 0.85, 0.24), Vector3(-11.325, 7.275, -50.52))

	var booth_light: OmniLight3D = OmniLight3D.new()
	booth_light.name = "BoothInteriorTungstenLight"
	booth_light.position = Vector3(0.25, 2.45, 0.0)
	booth_light.light_color = Color("#ff9e3b")
	booth_light.light_energy = 3.4
	booth_light.omni_range = 8.5
	booth_light.shadow_enabled = false
	booth_light.light_volumetric_fog_energy = 0.0
	_apply_light_distance_fade(booth_light, 40.0, 10.0)
	booth.add_child(booth_light)
	_facility_lights.append({"light": booth_light, "base": 3.4})

	_build_west_booth_industrial_staircase()


func _build_west_booth_industrial_staircase() -> void:
	var stair: Node3D = Node3D.new()
	stair.name = "WestBoothIndustrialStaircase"
	add_child(stair)

	# Flight runs along West wall from (Z = -41.50, Y = 0.0) up to (Z = -49.50, Y = 4.60), slope ~29.9°
	var z_bot: float = -41.50
	var z_top: float = -49.50
	var y_top: float = 4.60
	var x_w: float = -12.00
	var x_e: float = -10.85
	var x_mid: float = (x_w + x_e) * 0.5  # -11.425
	var flight_w: float = x_e - x_w  # 1.15m

	var str_bot: Vector3 = Vector3(0.0, 0.06, z_bot)
	var str_top: Vector3 = Vector3(0.0, y_top + 0.04, z_top)
	var str_vec: Vector3 = str_top - str_bot
	var str_len: float = str_vec.length()
	var str_pitch_rad: float = atan2(str_vec.y, -str_vec.z)
	var str_pitch_deg: float = rad_to_deg(str_pitch_rad)

	# Twin Steel C-Channel Stringers (with outer flange lips, stiffener gussets, toe-boards & pipe handrails w/ T-joint collars)
	var rail_h: float = 1.02
	var rail_vec: Vector3 = Vector3(0.0, y_top, z_top - z_bot)
	var rail_len: float = rail_vec.length()
	var rail_rot_deg: float = rad_to_deg(atan2(rail_vec.z, rail_vec.y))
	var collar_xf: Array[Transform3D] = []
	var post_base_xf: Array[Transform3D] = []

	for side_x: float in [x_w, x_e]:
		var stag: String = "W" if side_x < x_mid else "E"
		var out_sign: float = -1.0 if side_x < x_mid else 1.0
		var s_cy: float = (str_bot.y + str_top.y) * 0.5
		var s_cz: float = (str_bot.z + str_top.z) * 0.5
		_add_mesh_box(
			stair,
			"StairStringer_%s" % stag,
			Vector3(0.065, 0.24, str_len),
			Vector3(side_x, s_cy, s_cz),
			_mat_dark_steel,
			Vector3(str_pitch_deg, 0.0, 0.0)
		)
		# C-channel outer upper & lower flange lips
		_add_mesh_box(
			stair,
			"StairStringerFlangeTop_%s" % stag,
			Vector3(0.075, 0.032, str_len),
			Vector3(side_x + out_sign * 0.042, s_cy + 0.105, s_cz),
			_mat_cast_iron,
			Vector3(str_pitch_deg, 0.0, 0.0)
		)
		_add_mesh_box(
			stair,
			"StairStringerFlangeBot_%s" % stag,
			Vector3(0.075, 0.032, str_len),
			Vector3(side_x + out_sign * 0.042, s_cy - 0.105, s_cz),
			_mat_cast_iron,
			Vector3(str_pitch_deg, 0.0, 0.0)
		)
		# Continuous yellow/black steel kick-plate (toe-board) along sloped stair side
		_add_mesh_box(
			stair,
			"StairKickPlate_%s" % stag,
			Vector3(0.018, 0.12, str_len - 0.12),
			Vector3(side_x - out_sign * 0.034, s_cy + 0.18, s_cz),
			_mat_door_chevron,
			Vector3(str_pitch_deg, 0.0, 0.0)
		)
		_add_mesh_box(stair, "StairBasePlate_%s" % stag, Vector3(0.20, 0.028, 0.24), Vector3(side_x, 0.014, z_bot + 0.04), _mat_cast_iron)
		for bx_off: float in [-0.065, 0.065]:
			for bz_off: float in [-0.07, 0.07]:
				_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(side_x + bx_off, 0.034, z_bot + 0.04 + bz_off)))

		# Sloped industrial pipe top handrail & olive mid knee-rail
		_add_mesh_cyl(
			stair,
			"StairTopRail_%s" % stag,
			0.022,
			rail_len,
			Vector3(side_x, y_top * 0.5 + rail_h, (z_bot + z_top) * 0.5),
			_mat_hazard_yellow,
			Vector3(rail_rot_deg, 0.0, 0.0),
			10
		)
		_add_mesh_cyl(
			stair,
			"StairMidRail_%s" % stag,
			0.016,
			rail_len,
			Vector3(side_x, y_top * 0.5 + 0.54, (z_bot + z_top) * 0.5),
			_mat_olive_steel,
			Vector3(rail_rot_deg, 0.0, 0.0),
			10
		)
		for pi: int in range(6):
			var pf: float = float(pi) / 5.0
			var py_base: float = lerpf(0.0, y_top, pf)
			var pz_post: float = lerpf(z_bot, z_top, pf)
			_add_mesh_cyl(stair, "StairPost_%s_%d" % [stag, pi], 0.020, rail_h + 0.06, Vector3(side_x, py_base + rail_h * 0.5, pz_post), _mat_dark_steel, Vector3.ZERO, 10)
			# Cast-iron T-joint sleeve collars at top-rail & mid-rail junctions + bolted stringer shoe plate
			collar_xf.append(Transform3D(Basis.IDENTITY, Vector3(side_x, py_base + rail_h, pz_post)))
			collar_xf.append(Transform3D(Basis.IDENTITY, Vector3(side_x, py_base + 0.54, pz_post)))
			post_base_xf.append(Transform3D(Basis.IDENTITY, Vector3(side_x, py_base + 0.04, pz_post)))

	# 22 Diamond-Plate Treads + Hazard-Yellow Safety Nosings + Ribbed Tread Support Angles
	const NUM_TREADS: int = 22
	var tread_ang_xf: Array[Transform3D] = []
	for ti: int in range(NUM_TREADS):
		var tf: float = float(ti + 1) / float(NUM_TREADS + 1)
		var ty: float = lerpf(0.0, y_top, tf)
		var tz: float = lerpf(z_bot, z_top, tf)
		_add_mesh_box(stair, "StairTread_%02d" % ti, Vector3(flight_w - 0.06, 0.042, 0.34), Vector3(x_mid, ty - 0.021, tz), _mat_tread_plate)
		_add_mesh_box(stair, "StairNosing_%02d" % ti, Vector3(flight_w - 0.08, 0.012, 0.036), Vector3(x_mid, ty + 0.002, tz + 0.155), _mat_hazard_yellow)
		tread_ang_xf.append(Transform3D(Basis.IDENTITY, Vector3(x_w + 0.055, ty - 0.055, tz)))
		tread_ang_xf.append(Transform3D(Basis.IDENTITY, Vector3(x_e - 0.055, ty - 0.055, tz)))
	_spawn_mm_boxes(stair, "StairTreadSupportAnglesMM", Vector3(0.045, 0.055, 0.28), tread_ang_xf, _mat_cast_iron, false)

	# Mid-span support stanchion columns + gussets & West wall anchor brackets
	for side_x: float in [x_w, x_e]:
		var stag: String = "W" if side_x < x_mid else "E"
		var mid_h: float = y_top * 0.5 - 0.05
		var mid_z: float = (z_bot + z_top) * 0.5
		_add_mesh_box(stair, "MidSupportCol_%s" % stag, Vector3(0.12, mid_h, 0.12), Vector3(side_x, mid_h * 0.5, mid_z), _mat_dark_steel)
		_add_mesh_box(stair, "MidSupportGusset_%s" % stag, Vector3(0.04, 0.28, 0.34), Vector3(side_x, mid_h - 0.12, mid_z), _mat_olive_steel)
		_add_mesh_box(stair, "MidSupportPad_%s" % stag, Vector3(0.24, 0.03, 0.24), Vector3(side_x, 0.015, mid_z), _mat_cast_iron)
		for bx_s: float in [-0.08, 0.08]:
			for bz_s: float in [-0.08, 0.08]:
				_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(side_x + bx_s, 0.036, mid_z + bz_s)))
	for bz_w: float in [-44.20, -46.40]:
		var bf: float = clampf((bz_w - z_bot) / (z_top - z_bot), 0.0, 1.0)
		var by_w: float = lerpf(0.0, y_top, bf) - 0.12
		_add_mesh_box(stair, "WestWallAnchorBracket_%d" % int(-bz_w * 10.0), Vector3(0.68, 0.16, 0.14), Vector3(-12.34, by_w, bz_w), _mat_olive_steel)

	# Upper Landing Platform (Z = -50.48 .. -49.50, X = -12.60 .. -10.75, Y_top = 4.60)
	var land_x0: float = -12.60
	var land_x1: float = -10.75
	var land_z0: float = -50.48
	var land_z1: float = -49.50
	var land_cx: float = (land_x0 + land_x1) * 0.5  # -11.675
	var land_cz: float = (land_z0 + land_z1) * 0.5  # -49.99
	var land_w: float = land_x1 - land_x0  # 1.85m
	var land_d: float = land_z1 - land_z0  # 0.98m
	_add_mesh_box(stair, "LandingSteelDeck", Vector3(land_w, 0.06, land_d), Vector3(land_cx, y_top - 0.03, land_cz), _mat_tread_plate)
	_add_mesh_box(stair, "LandingApronFrame", Vector3(land_w + 0.04, 0.18, land_d + 0.02), Vector3(land_cx, y_top - 0.14, land_cz), _mat_dark_steel)
	_add_mesh_box(stair, "LandingWestAnchorBeam", Vector3(0.45, 0.18, land_d), Vector3(-12.78, y_top - 0.14, land_cz), _mat_olive_steel)
	for lx: float in [-12.52, -10.82]:
		var ltag: String = "W" if lx < -11.5 else "E"
		_add_mesh_box(stair, "LandingSupportCol_%s" % ltag, Vector3(0.14, y_top - 0.18, 0.14), Vector3(lx, (y_top - 0.18) * 0.5, land_z1 - 0.06), _mat_dark_steel)
		_add_mesh_box(stair, "LandingSupportPad_%s" % ltag, Vector3(0.28, 0.035, 0.28), Vector3(lx, 0.0175, land_z1 - 0.06), _mat_cast_iron)
		for bx_s: float in [-0.09, 0.09]:
			for bz_s: float in [-0.09, 0.09]:
				_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(lx + bx_s, 0.042, land_z1 - 0.06 + bz_s)))

	# Landing perimeter handrails + continuous yellow/black toe-boards + T-joint collars + bolted baseplates
	_add_mesh_cyl(stair, "LandingEastTopRail", 0.022, land_d, Vector3(land_x1 - 0.05, y_top + rail_h, land_cz), _mat_hazard_yellow, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_cyl(stair, "LandingEastMidRail", 0.016, land_d, Vector3(land_x1 - 0.05, y_top + 0.54, land_cz), _mat_olive_steel, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_box(stair, "LandingEastKickPlate", Vector3(0.02, 0.14, land_d), Vector3(land_x1 - 0.04, y_top + 0.07, land_cz), _mat_door_chevron)
	_add_mesh_cyl(stair, "LandingEastCornerPost", 0.020, rail_h + 0.06, Vector3(land_x1 - 0.05, y_top + rail_h * 0.5, land_z0 + 0.06), _mat_dark_steel, Vector3.ZERO, 10)
	collar_xf.append(Transform3D(Basis.IDENTITY, Vector3(land_x1 - 0.05, y_top + rail_h, land_z0 + 0.06)))
	collar_xf.append(Transform3D(Basis.IDENTITY, Vector3(land_x1 - 0.05, y_top + 0.54, land_z0 + 0.06)))
	post_base_xf.append(Transform3D(Basis.IDENTITY, Vector3(land_x1 - 0.05, y_top + 0.015, land_z0 + 0.06)))
	_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(land_x1 - 0.05, y_top + 0.032, land_z0 + 0.06)))

	_add_mesh_cyl(stair, "LandingNWTopRail", 0.022, 0.62, Vector3(-12.30, y_top + rail_h, land_z1 - 0.04), _mat_hazard_yellow, Vector3(0.0, 0.0, 90.0), 10)
	_add_mesh_cyl(stair, "LandingNWMidRail", 0.016, 0.62, Vector3(-12.30, y_top + 0.54, land_z1 - 0.04), _mat_olive_steel, Vector3(0.0, 0.0, 90.0), 10)
	_add_mesh_box(stair, "LandingNWKickPlate", Vector3(0.62, 0.14, 0.02), Vector3(-12.30, y_top + 0.07, land_z1 - 0.03), _mat_door_chevron)
	_add_mesh_cyl(stair, "LandingNWPost", 0.020, rail_h + 0.06, Vector3(-12.56, y_top + rail_h * 0.5, land_z1 - 0.04), _mat_dark_steel, Vector3.ZERO, 10)
	collar_xf.append(Transform3D(Basis.IDENTITY, Vector3(-12.56, y_top + rail_h, land_z1 - 0.04)))
	collar_xf.append(Transform3D(Basis.IDENTITY, Vector3(-12.56, y_top + 0.54, land_z1 - 0.04)))
	post_base_xf.append(Transform3D(Basis.IDENTITY, Vector3(-12.56, y_top + 0.015, land_z1 - 0.04)))
	_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(-12.56, y_top + 0.032, land_z1 - 0.04)))

	_spawn_mm_cyls(stair, "StairRailCollarsMM", 0.030, 0.065, collar_xf, _mat_cast_iron, 10, false)
	_spawn_mm_boxes(stair, "StairPostBasePlatesMM", Vector3(0.09, 0.025, 0.09), post_base_xf, _mat_cast_iron, false)

	# Continuous Analytical Jolt Ramp + Landing Proxies (trimesh=0, slope ~29.9 deg!)
	var ramp_thick: float = 0.20
	var ramp_bot: Vector3 = Vector3(x_mid, 0.0, z_bot + 0.08)
	var ramp_top: Vector3 = Vector3(x_mid, y_top, z_top)
	var ramp_vec: Vector3 = ramp_top - ramp_bot
	var ramp_pitch: float = atan2(ramp_vec.y, -ramp_vec.z)
	var ramp_normal: Vector3 = Vector3(0.0, cos(ramp_pitch), sin(ramp_pitch))
	var ramp_center: Vector3 = (ramp_bot + ramp_top) * 0.5 - ramp_normal * (ramp_thick * 0.5)
	_add_box_proxy("BoothStairRampProxy", Vector3(flight_w, ramp_thick, ramp_vec.length() + 0.16), ramp_center, Vector3(rad_to_deg(ramp_pitch), 0.0, 0.0))
	_add_box_proxy("BoothStairLandingProxy", Vector3(land_w, 0.24, land_d + 0.08), Vector3(land_cx, y_top - 0.12, land_cz))

	# Handrail & underside support analytical proxies
	var guard_mid_y: float = y_top * 0.5 + 0.55
	var guard_mid_z: float = (z_bot + z_top) * 0.5
	_add_box_proxy("BoothStairGuardProxy_W", Vector3(0.08, 1.12, rail_len + 0.20), Vector3(x_w - 0.02, guard_mid_y, guard_mid_z), Vector3(str_pitch_deg, 0.0, 0.0))
	_add_box_proxy("BoothStairGuardProxy_E", Vector3(0.08, 1.12, rail_len + 0.20), Vector3(x_e + 0.02, guard_mid_y, guard_mid_z), Vector3(str_pitch_deg, 0.0, 0.0))
	_add_box_proxy("BoothLandingGuardProxy_E", Vector3(0.10, 1.12, land_d + 0.08), Vector3(land_x1 - 0.03, y_top + 0.56, land_cz))
	_add_box_proxy("BoothLandingGuardProxy_NW", Vector3(0.64, 1.12, 0.10), Vector3(-12.30, y_top + 0.56, land_z1 - 0.04))
	_add_box_proxy("BoothStairSupportColProxy_E", Vector3(0.16, y_top * 0.5, 0.16), Vector3(x_e, y_top * 0.25, (z_bot + z_top) * 0.5))
	_add_box_proxy("BoothLandingColProxy_E", Vector3(0.18, y_top - 0.18, 0.18), Vector3(-10.82, (y_top - 0.18) * 0.5, land_z1 - 0.06))


# ==============================================================================
# 4. MONUMENTAL NORTH WALL SIGNBOARD & GALVANIZED VENTILATION EXHAUST DUCTS
# ==============================================================================
func _build_north_signboard_and_vent_ducts() -> void:
	var nwall: Node3D = Node3D.new()
	nwall.name = "NorthReactorSignAndVents"
	add_child(nwall)

	# Weathered Bolted Soviet Cyrillic Steel Wall Sign ("ЦЕНТРАЛЬНЫЙ ЗАЛ • ЭНЕРГОБЛОК № 4")
	var sign_w: float = 9.40
	var sign_h: float = 1.45
	var sign_root: Node3D = Node3D.new()
	sign_root.name = "NorthReactorCyrillicSign"
	sign_root.position = Vector3(0.0, 8.20, Z_HALL_NORTH + 0.14)
	nwall.add_child(sign_root)

	for bx: float in [-4.20, -1.40, 1.40, 4.20]:
		_add_mesh_box(sign_root, "SignMountBracket_%d" % int(bx * 10.0), Vector3(0.16, 1.60, 0.16), Vector3(bx, 0.0, -0.05), _mat_dark_steel)
	_add_mesh_box(sign_root, "SignAngleFrame", Vector3(sign_w + 0.18, sign_h + 0.18, 0.06), Vector3(0.0, 0.0, 0.02), _mat_dark_steel)
	_add_mesh_box(sign_root, "SignEnamelPlate", Vector3(sign_w, sign_h, 0.03), Vector3(0.0, 0.0, 0.055), _mat_olive_steel)
	for cx_s: float in [-1.0, 1.0]:
		for cy_s: float in [-1.0, 1.0]:
			_add_mesh_box(sign_root, "SignGusset_%d_%d" % [int(cx_s), int(cy_s)], Vector3(0.28, 0.28, 0.045), Vector3(cx_s * (sign_w * 0.5 - 0.10), cy_s * (sign_h * 0.5 - 0.10), 0.058), _mat_dark_steel)

	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	for bi: int in range(8):
		var bx_p: float = lerpf(-sign_w * 0.47, sign_w * 0.47, float(bi) / 7.0)
		for by_s: float in [-1.0, 1.0]:
			_bolt_xf.append(Transform3D(rot_x90, sign_root.position + Vector3(bx_p, by_s * (sign_h * 0.44), 0.08)))

	var lbl_title: Label3D = Label3D.new()
	lbl_title.name = "CyrillicTitleLabel"
	lbl_title.text = "ЦЕНТРАЛЬНЫЙ ЗАЛ • ЭНЕРГОБЛОК № 4"
	lbl_title.font = _get_cyrillic_font()
	lbl_title.font_size = 56
	lbl_title.pixel_size = 0.0086
	lbl_title.modulate = Color("#cfc7b0")
	lbl_title.outline_size = 3
	lbl_title.outline_modulate = Color("#121513")
	lbl_title.shaded = true
	lbl_title.position = Vector3(0.0, 0.22, 0.078)
	sign_root.add_child(lbl_title)

	var lbl_sub: Label3D = Label3D.new()
	lbl_sub.name = "CyrillicSubLabel"
	lbl_sub.text = "МИНАТОМЭНЕРГО СССР • РБМК-1000 • СХЕМА «Е»"
	lbl_sub.font = _get_cyrillic_font()
	lbl_sub.font_size = 34
	lbl_sub.pixel_size = 0.0064
	lbl_sub.modulate = Color("#b8b29c")
	lbl_sub.outline_size = 2
	lbl_sub.outline_modulate = Color("#121513")
	lbl_sub.shaded = true
	lbl_sub.position = Vector3(0.0, -0.32, 0.078)
	sign_root.add_child(lbl_sub)

	# Twin Galvanized Steel Ventilation Exhaust Ducts flanking North Wall (X = ±8.5, Y = 5.0..15.5)
	for side_sign: float in [-1.0, 1.0]:
		var tag: String = "W" if side_sign < 0.0 else "E"
		var vx: float = side_sign * 8.40
		_add_mesh_box(nwall, "VentDuctShaft_%s" % tag, Vector3(1.55, 11.20, 1.05), Vector3(vx, 9.60, Z_HALL_NORTH + 0.55), _mat_galvanized)
		for ry: float in [4.6, 6.8, 9.0, 11.2, 13.4]:
			_add_mesh_box(nwall, "VentDuctFlange_%s_%d" % [tag, int(ry)], Vector3(1.68, 0.10, 1.16), Vector3(vx, ry, Z_HALL_NORTH + 0.55), _mat_dark_steel)


# ==============================================================================
# 5. HERO MULTI-TILE "SCHEMA E" ("ELENA") BIOLOGICAL SHIELD (~2,049 CAPS)
# ==============================================================================
func _build_elena_curb_ring_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile: Array[Vector2] = [
		Vector2(6.35, -0.05),
		Vector2(6.35, 0.014),
		Vector2(7.24, 0.014),
		Vector2(7.32, 0.055),
		Vector2(7.48, 0.055),
		Vector2(7.56, 0.005),
		Vector2(7.56, -0.02),
	]
	_st_add_lathe(st, profile, 48, true)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _find_child_node_recursive(root_node: Node, target_name: String) -> Node:
	if root_node.name == target_name:
		return root_node
	for ch: Node in root_node.get_children():
		var found: Node = _find_child_node_recursive(ch, target_name)
		if found != null:
			return found
	return null


func _build_elena_multi_tile_reactor_lid() -> void:
	var elena: Node3D = Node3D.new()
	elena.name = "ElenaBiologicalShield"
	elena.position = ELENA_CENTER
	add_child(elena)
	_elena_root = elena

	# 1. Dark recessed sub-deck beneath 4mm expansion seams between ~2,049 cast-steel channel caps
	_add_mesh_cyl(elena, "SubDeckBase", 6.55, 0.06, Vector3(0.0, -0.048, 0.0), _mat_cast_iron, Vector3.ZERO, 48)

	# 2. Machined outer chamfered circular steel biological-shield curb ring (r = 6.35..7.56m)
	var curb_mi: MeshInstance3D = MeshInstance3D.new()
	curb_mi.name = "ElenaOuterShieldCurbRing"
	curb_mi.mesh = _build_elena_curb_ring_mesh()
	curb_mi.material_override = _mat_dark_steel
	elena.add_child(curb_mi)

	# 36 Heavy Steel Anchor Bolts around Elena outer shield ring
	for bi: int in range(36):
		var a: float = TAU * float(bi) / 36.0
		var b_pos: Vector3 = ELENA_CENTER + Vector3(cos(a) * 6.82, 0.025, sin(a) * 6.82)
		_bolt_xf.append(Transform3D(Basis.IDENTITY, b_pos))

	# Flush Coordinate Index Bar along South edge of Elena shield curb
	_add_plaque(elena, "ElenaCoordSouth", Vector3(0.0, 0.06, 7.38), Vector3(-82.0, 0.0, 0.0), 3.60, 0.24, "СХЕМА «Е» • РЯДЫ 01 — 48", "ТЕХНОЛОГИЧЕСКИЕ КАНАЛЫ РБМК-1000", Color("#ffb000"), false)

	# 3. Single MultiMeshInstance3D of ~2,049 Machined Cast-Steel RBMK Caps (0.246m @ 0.250m pitch -> 4mm seams!)
	var cap_mesh: Mesh = ElenaLatticeBuilder.load_cap_mesh()
	var build_res: Dictionary = ElenaLatticeBuilder.build_static_multimesh(cap_mesh, _mat_cap_shader)
	var mmi: MultiMeshInstance3D = build_res.get("mmi") as MultiMeshInstance3D
	if mmi != null:
		elena.add_child(mmi)

	var hero_specs: Array[Dictionary] = ElenaLatticeBuilder.get_hero_channel_specs()
	_cap_count = int(build_res.get("count", 0)) + hero_specs.size()

	# Single flat analytical Jolt CylinderShape3D walking surface across Elena (Y_top = +0.010m, trimesh=0!)
	_add_cyl_proxy("ElenaLidWalkProxy", ELENA_OUTER_R, 0.04, ELENA_CENTER + Vector3(0.0, -0.010, 0.0))

	# 4. Stage Physical Elena Floor Tools in the Perimeter Refueling Staging Bay
	_wrench_rack_world_xf = Transform3D(Basis.IDENTITY, STAGING_BAY_WORLD + Vector3(-0.75, 0.22, 0.08))
	_dolly_bay_world_xf = Transform3D(Basis(Vector3.UP, deg_to_rad(26.0)), STAGING_BAY_WORLD + Vector3(0.65, 0.010, 0.05))
	var open_local: Vector3 = Vector3(9.0 * CAP_PITCH, 0.0, 15.0 * CAP_PITCH)
	var dolly_clear_local: Vector3 = open_local + Vector3(1.52, 0.010, -0.78)
	var stowed_cap_elena_xf: Transform3D = Transform3D(_dolly_bay_world_xf.basis, dolly_clear_local) * Transform3D(Basis.IDENTITY, Vector3(0.050, 0.300, 0.0))

	var tools_packed: PackedScene = load(PATH_TOOLS_GLB) as PackedScene
	if tools_packed != null:
		var tools_inst: Node3D = tools_packed.instantiate() as Node3D
		tools_inst.name = "ElenaServiceToolsGLB"
		elena.add_child(tools_inst)
		_apply_pbr_overrides_recursive(tools_inst)

		var dolly_node: Node3D = _find_child_node_recursive(tools_inst, "ShieldPlugDolly") as Node3D
		if dolly_node != null:
			dolly_node.transform = Transform3D(_dolly_bay_world_xf.basis, _dolly_bay_world_xf.origin - ELENA_CENTER)
			_dolly_node = dolly_node
			_add_plaque(dolly_node, "DollySpecPlaque", Vector3(0.0, 0.168, 0.238), Vector3.ZERO, 0.21, 0.056, "SHIELD DOLLY", "INV. NO. 84-TK", Color("#e6dec3"), false, false)

		var wrench_node: Node3D = _find_child_node_recursive(tools_inst, "TBarBayonetWrench") as Node3D
		if wrench_node != null:
			# Upright inside the A-Frame Tool Rack at waist height (Y = 0.22..1.62m), T-handle horizontal & prominent
			wrench_node.transform = Transform3D(_wrench_rack_world_xf.basis, _wrench_rack_world_xf.origin - ELENA_CENTER)
			_wrench_node = wrench_node
	else:
		push_error("[ReactorHall3D] Failed to load %s" % PATH_TOOLS_GLB)

	# 5. Instantiate 4 Interactive Hero Fuel Channel Sockets (24-41 OPEN w/ Cherenkov bore; 22-41, 24-39, 20-37 LOCKED)
	var cap_shader: Shader = load(PATH_CAP_SHADER) as Shader
	var socket_mats: Dictionary = {
		"dark_steel": _mat_dark_steel,
		"cast_iron": _mat_cast_iron,
		"stainless": _mat_stainless,
		"plaque": _mat_plaque,
	}
	var cyr_font: Font = _get_cyrillic_font()
	for spec: Dictionary in hero_specs:
		var ch_id: String = String(spec["id"])
		var gx: int = int(spec["gx"])
		var gz: int = int(spec["gz"])
		var is_open: bool = bool(spec["initially_open"])
		if ch_id == "24-41":
			is_open = false
		var ch_local: Vector3 = Vector3(float(gx) * CAP_PITCH, 0.0, float(gz) * CAP_PITCH)

		var sock: ElenaChannelSocket3D = ElenaChannelSocket3D.new()
		sock.name = "HeroChannel_%s" % ch_id.replace("-", "_")
		sock.position = ch_local
		elena.add_child(sock)

		var stowed_rel_xf: Transform3D = Transform3D.IDENTITY
		var use_stowed: bool = false
		if is_open or ch_id == "24-41":
			stowed_rel_xf = Transform3D(stowed_cap_elena_xf.basis, stowed_cap_elena_xf.origin - ch_local)
			use_stowed = true

		sock.setup(
			ch_id,
			Vector2i(gx, gz),
			cap_mesh,
			cap_shader,
			_mat_cap_shader,
			socket_mats,
			cyr_font,
			is_open,
			stowed_rel_xf,
			use_stowed
		)
		_hero_channels.append(sock)


func _build_refueling_staging_bay() -> void:
	var bay: Node3D = Node3D.new()
	bay.name = "RefuelingStagingBay"
	bay.position = STAGING_BAY_WORLD
	add_child(bay)
	_staging_bay_root = bay

	# 1. Marked yellow/black hazard-striped concrete/steel floor pad (2.80m x 1.80m at Y = 0.004m)
	var pad_w: float = 2.80
	var pad_d: float = 1.80
	_add_mesh_box(bay, "StagingBaySteelPad", Vector3(pad_w, 0.008, pad_d), Vector3(0.0, 0.004, 0.0), _mat_tread_plate)

	# Alternating hazard-yellow & cast-iron border chevron bars along all 4 edges
	var seg_len_x: float = pad_w / 14.0
	for ix: int in range(14):
		var sx: float = -pad_w * 0.5 + (float(ix) + 0.5) * seg_len_x
		var smat: Material = _mat_hazard_yellow if ix % 2 == 0 else _mat_cast_iron
		_add_mesh_box(bay, "PadStripeN_%d" % ix, Vector3(seg_len_x - 0.006, 0.004, 0.085), Vector3(sx, 0.010, -pad_d * 0.5 + 0.045), smat)
		_add_mesh_box(bay, "PadStripeS_%d" % ix, Vector3(seg_len_x - 0.006, 0.004, 0.085), Vector3(sx, 0.010, pad_d * 0.5 - 0.045), smat)
	var seg_len_z: float = (pad_d - 0.18) / 8.0
	for iz: int in range(8):
		var sz: float = -(pad_d - 0.18) * 0.5 + (float(iz) + 0.5) * seg_len_z
		var smat: Material = _mat_hazard_yellow if iz % 2 == 0 else _mat_cast_iron
		_add_mesh_box(bay, "PadStripeW_%d" % iz, Vector3(0.085, 0.004, seg_len_z - 0.006), Vector3(-pad_w * 0.5 + 0.045, 0.010, sz), smat)
		_add_mesh_box(bay, "PadStripeE_%d" % iz, Vector3(0.085, 0.004, seg_len_z - 0.006), Vector3(pad_w * 0.5 - 0.045, 0.010, sz), smat)

	for cx_s: float in [-1.0, 1.0]:
		for cz_s: float in [-1.0, 1.0]:
			var px: float = cx_s * (pad_w * 0.5 - 0.07)
			var pz: float = cz_s * (pad_d * 0.5 - 0.07)
			_add_mesh_box(bay, "PadCornerPlate_%d_%d" % [int(cx_s), int(cz_s)], Vector3(0.14, 0.012, 0.14), Vector3(px, 0.008, pz), _mat_cast_iron)
			_bolt_xf.append(Transform3D(Basis.IDENTITY, STAGING_BAY_WORLD + Vector3(px, 0.018, pz)))

	# 2. Bolted English Metal Signboard ("REFUELING STAGING BAY", shaded matte cream on dark steel)
	for sx: float in [-0.72, 0.72]:
		var stag: String = "W" if sx < 0.0 else "E"
		_add_mesh_box(bay, "SignPostFlange_%s" % stag, Vector3(0.15, 0.024, 0.15), Vector3(sx, 0.020, -0.82), _mat_cast_iron)
		_add_mesh_box(bay, "SignPost_%s" % stag, Vector3(0.055, 1.72, 0.055), Vector3(sx, 0.87, -0.82), _mat_dark_steel)
		for bx_o: float in [-0.045, 0.045]:
			_bolt_xf.append(Transform3D(Basis.IDENTITY, STAGING_BAY_WORLD + Vector3(sx + bx_o, 0.036, -0.82)))
	_add_mesh_box(bay, "SignCrossChannel", Vector3(1.50, 0.055, 0.045), Vector3(0.0, 1.44, -0.80), _mat_dark_steel)
	_add_plaque(bay, "StagingBaySignboard", Vector3(0.0, 1.56, -0.78), Vector3.ZERO, 1.64, 0.36, "REFUELING STAGING BAY", "ELENA TOOLS  •  CH 24-41 PREP", Color("#e6dec3"), false, true)

	# 3. Heavy Bolted Vertical Steel A-Frame Tool Rack (Y = 0.0..1.55m at bay_local (-0.75, 0.0, 0.0))
	var rack: Node3D = Node3D.new()
	rack.name = "WrenchAFrameRack"
	rack.position = Vector3(-0.75, 0.0, 0.0)
	bay.add_child(rack)

	for rx: float in [-0.22, 0.22]:
		var rtag: String = "L" if rx < 0.0 else "R"
		_add_mesh_box(rack, "RackBaseSkid_%s" % rtag, Vector3(0.08, 0.042, 0.56), Vector3(rx, 0.029, 0.0), _mat_cast_iron)
		for rz_b: float in [-0.21, 0.21]:
			_bolt_xf.append(Transform3D(Basis.IDENTITY, STAGING_BAY_WORLD + Vector3(-0.75 + rx, 0.056, rz_b)))
		_add_mesh_box(rack, "RackLegRear_%s" % rtag, Vector3(0.052, 1.46, 0.052), Vector3(rx * 0.86, 0.76, -0.105), _mat_olive_steel, Vector3(-6.8, 0.0, 0.0))
		_add_mesh_box(rack, "RackLegFront_%s" % rtag, Vector3(0.052, 1.46, 0.052), Vector3(rx * 0.86, 0.76, 0.075), _mat_olive_steel, Vector3(6.6, 0.0, 0.0))

	_add_mesh_box(rack, "RackHeaderBeam", Vector3(0.46, 0.10, 0.075), Vector3(0.0, 1.50, -0.015), _mat_dark_steel)
	_add_mesh_box(rack, "RackBaseCross", Vector3(0.46, 0.055, 0.09), Vector3(0.0, 0.16, 0.02), _mat_dark_steel)
	_add_mesh_box(rack, "RackTipArm", Vector3(0.11, 0.036, 0.14), Vector3(0.0, 0.185, 0.05), _mat_dark_steel)
	_add_mesh_cyl(rack, "RackTipCup", 0.046, 0.042, Vector3(0.0, 0.205, 0.08), _mat_cast_iron, Vector3.ZERO, 16)

	# Waist-height (Y = 0.90m) and upper (Y = 1.28m) open-front U-cradle hooks holding upright wrench at Z = +0.08
	for cy: float in [0.90, 1.28]:
		var ctag: String = "Waist" if cy < 1.10 else "Upper"
		_add_mesh_box(rack, "RackCradleCross_%s" % ctag, Vector3(0.44, 0.052, 0.06), Vector3(0.0, cy, 0.0), _mat_dark_steel)
		_add_mesh_box(rack, "RackCradleBack_%s" % ctag, Vector3(0.088, 0.052, 0.042), Vector3(0.0, cy, 0.036), _mat_hazard_yellow)
		for px_s: float in [-0.034, 0.034]:
			var ptag: String = "L" if px_s < 0.0 else "R"
			_add_mesh_box(rack, "RackCradleProng_%s_%s" % [ctag, ptag], Vector3(0.018, 0.044, 0.095), Vector3(px_s, cy, 0.082), _mat_hazard_yellow)

	# Layer-2 analytical interaction hitbox so player can click empty rack to stow T-Bar Wrench
	_wrench_rack_body = StaticBody3D.new()
	_wrench_rack_body.name = "WrenchRackInteractBody"
	_wrench_rack_body.collision_layer = 1 << 1
	_wrench_rack_body.collision_mask = 0
	rack.add_child(_wrench_rack_body)
	var rack_col: CollisionShape3D = CollisionShape3D.new()
	rack_col.name = "WrenchRackProxyBox"
	var rack_box: BoxShape3D = BoxShape3D.new()
	rack_box.size = Vector3(0.70, 1.60, 0.55)
	rack_col.shape = rack_box
	rack_col.position = Vector3(0.0, 0.80, 0.05)
	_wrench_rack_body.add_child(rack_col)

	# 4. Dedicated Warm Non-Shadow Work Spotlight Illuminating Staging Bay Tools & Signboard
	var bay_spot: SpotLight3D = SpotLight3D.new()
	bay_spot.name = "StagingBayWorkSpot"
	bay_spot.position = STAGING_BAY_WORLD + Vector3(0.40, 5.20, 2.20)
	bay_spot.look_at_from_position(bay_spot.position, STAGING_BAY_WORLD + Vector3(0.0, 0.70, 0.0), Vector3.UP)
	bay_spot.light_color = Color("#ff9e3b")
	bay_spot.light_energy = 58.0
	bay_spot.spot_range = 10.0
	bay_spot.spot_angle = 48.0
	bay_spot.spot_attenuation = 1.35
	bay_spot.light_specular = 1.45
	bay_spot.light_volumetric_fog_energy = 0.8
	bay_spot.shadow_enabled = false
	_apply_light_distance_fade(bay_spot, 40.0, 10.0)
	bay.add_child(bay_spot)
	_facility_lights.append({"light": bay_spot, "base": 58.0})


func _build_fresh_fuel_prep_well() -> void:
	const WELL_WORLD: Vector3 = Vector3(-4.25, 0.0, -64.00)
	var well: Node3D = Node3D.new()
	well.name = "FreshFuelPrepWell"
	well.position = WELL_WORLD
	add_child(well)
	_fresh_well_root = well

	# 1. Bolted Steel Hazard Deck Pad (1.80m x 1.80m)
	var pad_w: float = 1.80
	_add_mesh_box(well, "FreshWellSteelPad", Vector3(pad_w, 0.008, pad_w), Vector3(0.0, 0.004, 0.0), _mat_tread_plate)
	var seg_len: float = pad_w / 10.0
	for ix: int in range(10):
		var sx: float = -pad_w * 0.5 + (float(ix) + 0.5) * seg_len
		var smat: Material = _mat_hazard_yellow if ix % 2 == 0 else _mat_cast_iron
		_add_mesh_box(well, "FreshStripeN_%d" % ix, Vector3(seg_len - 0.006, 0.004, 0.08), Vector3(sx, 0.010, -pad_w * 0.5 + 0.042), smat)
		_add_mesh_box(well, "FreshStripeS_%d" % ix, Vector3(seg_len - 0.006, 0.004, 0.08), Vector3(sx, 0.010, pad_w * 0.5 - 0.042), smat)
		_add_mesh_box(well, "FreshStripeW_%d" % ix, Vector3(0.08, 0.004, seg_len - 0.006), Vector3(-pad_w * 0.5 + 0.042, 0.010, sx), smat)
		_add_mesh_box(well, "FreshStripeE_%d" % ix, Vector3(0.08, 0.004, seg_len - 0.006), Vector3(pad_w * 0.5 - 0.042, 0.010, sx), smat)

	# 2. Recessed Circular Stainless Steel Loading Well Collar (r = 0.24m, 32 segs + hex bolts)
	_add_mesh_cyl(well, "FreshWellFlangeRing", 0.34, 0.022, Vector3(0.0, 0.014, 0.0), _mat_dark_steel, Vector3.ZERO, 32)
	_add_mesh_cyl(well, "FreshWellStainlessCollar", 0.24, 0.036, Vector3(0.0, 0.024, 0.0), _mat_stainless, Vector3.ZERO, 32)
	_add_mesh_cyl(well, "FreshWellBorePit", 0.145, 0.038, Vector3(0.0, 0.025, 0.0), _mat_cast_iron, Vector3.ZERO, 24)
	_add_mesh_cyl(well, "FreshWellGreenStatusRing", 0.265, 0.008, Vector3(0.0, 0.026, 0.0), _mat_phosphor_glow, Vector3.ZERO, 24)
	for bi: int in range(12):
		var a: float = TAU * float(bi) / 12.0
		_bolt_xf.append(Transform3D(Basis.IDENTITY, WELL_WORLD + Vector3(cos(a) * 0.295, 0.028, sin(a) * 0.295)))

	# 3. 3 Standby Fresh Un-irradiated Zirconium Rod Caps Around Carousel Perimeter
	for si: int in range(3):
		var sa: float = deg_to_rad(-35.0 + float(si) * 65.0)
		var sp: Vector3 = Vector3(cos(sa) * 0.52, 0.0, sin(sa) * 0.52)
		_add_mesh_cyl(well, "StandbyFreshSocket_%d" % si, 0.085, 0.032, Vector3(sp.x, 0.018, sp.z), _mat_dark_steel, Vector3.ZERO, 16)
		_add_mesh_cyl(well, "StandbyFreshCap_%d" % si, 0.062, 0.095, Vector3(sp.x, 0.065, sp.z), _mat_stainless, Vector3.ZERO, 16)
		_add_mesh_cyl(well, "StandbyFreshPintle_%d" % si, 0.024, 0.045, Vector3(sp.x, 0.125, sp.z), _mat_brass, Vector3.ZERO, 12)

	# 4. Bolted Signboard Facing Booth / Core + Analytical Floor Flange Collider
	for px_o: float in [-0.62, 0.62]:
		var ptag: String = "W" if px_o < 0.0 else "E"
		_add_mesh_box(well, "FreshSignPost_%s" % ptag, Vector3(0.052, 1.56, 0.052), Vector3(px_o, 0.78, -0.78), _mat_dark_steel)
	_add_plaque(well, "FreshWellSignboard", Vector3(0.0, 1.38, -0.73), Vector3(0.0, -25.0, 0.0), 1.48, 0.34, "FRESH FUEL WELL [F]", "СВЕЖИЕ ТВС • ЗАГРУЗКА", Color("#33ff66"), false, true)
	_add_cyl_proxy("FreshWellCollarProxy", 0.34, 0.04, WELL_WORLD + Vector3(0.0, 0.02, 0.0))

	# 5. Crisp Overhead Work Spotlight Illuminating Fresh Fuel Well for both Booth Eye & Bore Cam
	var well_spot: SpotLight3D = SpotLight3D.new()
	well_spot.name = "FreshWellWorkSpot"
	well_spot.position = WELL_WORLD + Vector3(0.45, 5.40, 1.85)
	well_spot.look_at_from_position(well_spot.position, WELL_WORLD + Vector3(0.0, 0.10, 0.0), Vector3.UP)
	well_spot.light_color = Color("#b8f5cf")
	well_spot.light_energy = 52.0
	well_spot.spot_range = 10.5
	well_spot.spot_angle = 44.0
	well_spot.spot_attenuation = 1.30
	well_spot.light_specular = 1.40
	well_spot.light_volumetric_fog_energy = 0.6
	well_spot.shadow_enabled = false
	_apply_light_distance_fade(well_spot, 40.0, 10.0)
	well.add_child(well_spot)
	_facility_lights.append({"light": well_spot, "base": 52.0})


# ==============================================================================
# 6. REAL RECESSED EAST SPENT FUEL COOLING POOL ("БАССЕЙН ВЫДЕРЖКИ")
# ==============================================================================
func _build_spent_fuel_cooling_pool() -> void:
	var pool: Node3D = Node3D.new()
	pool.name = "SpentFuelCoolingPool"
	add_child(pool)
	_pool_root = pool

	var pw: float = POOL_X1 - POOL_X0  # 3.4m
	var pl: float = POOL_Z1 - POOL_Z0  # 15.0m
	var px: float = (POOL_X0 + POOL_X1) * 0.5  # 10.2m
	var pz: float = (POOL_Z0 + POOL_Z1) * 0.5  # -54.5m

	# 1. 3.6m-deep Welded Stainless-Steel Lined Basin Walls & Bottom + Seam Ribs + Waterline Mineral Band + Skimmer Weirs + Ladder
	_add_mesh_box(pool, "PoolBottom", Vector3(pw + 0.2, 0.25, pl + 0.2), Vector3(px, -POOL_DEPTH - 0.125, pz), _mat_pool_liner)
	_add_mesh_box(pool, "PoolWallW", Vector3(0.14, POOL_DEPTH, pl), Vector3(POOL_X0 - 0.07, -POOL_DEPTH * 0.5, pz), _mat_pool_liner)
	_add_mesh_box(pool, "PoolWallE", Vector3(0.14, POOL_DEPTH, pl), Vector3(POOL_X1 + 0.07, -POOL_DEPTH * 0.5, pz), _mat_pool_liner)
	_add_mesh_box(pool, "PoolWallS", Vector3(pw + 0.2, POOL_DEPTH, 0.14), Vector3(px, -POOL_DEPTH * 0.5, POOL_Z1 + 0.07), _mat_pool_liner)
	_add_mesh_box(pool, "PoolWallN", Vector3(pw + 0.2, POOL_DEPTH, 0.14), Vector3(px, -POOL_DEPTH * 0.5, POOL_Z0 - 0.07), _mat_pool_liner)

	# Dark damp mineral waterline band around Y = -0.45 on all 4 interior walls
	_add_mesh_box(pool, "PoolWaterlineBandW", Vector3(0.016, 0.22, pl - 0.02), Vector3(POOL_X0 + 0.008, -0.45, pz), _mat_dark_steel)
	_add_mesh_box(pool, "PoolWaterlineBandE", Vector3(0.016, 0.22, pl - 0.02), Vector3(POOL_X1 - 0.008, -0.45, pz), _mat_dark_steel)
	_add_mesh_box(pool, "PoolWaterlineBandS", Vector3(pw - 0.02, 0.22, 0.016), Vector3(px, -0.45, POOL_Z1 - 0.008), _mat_dark_steel)
	_add_mesh_box(pool, "PoolWaterlineBandN", Vector3(pw - 0.02, 0.22, 0.016), Vector3(px, -0.45, POOL_Z0 + 0.008), _mat_dark_steel)

	# Vertical & horizontal welded stainless-steel plate seam ribs along interior basin walls (batched MM)
	var v_seam_xf: Array[Transform3D] = []
	for si: int in range(1, 10):
		var sz_s: float = lerpf(POOL_Z0, POOL_Z1, float(si) / 10.0)
		v_seam_xf.append(Transform3D(Basis.IDENTITY, Vector3(POOL_X0 + 0.012, -POOL_DEPTH * 0.5, sz_s)))
		v_seam_xf.append(Transform3D(Basis.IDENTITY, Vector3(POOL_X1 - 0.012, -POOL_DEPTH * 0.5, sz_s)))
	for si_x: int in range(1, 3):
		var sx_s: float = lerpf(POOL_X0, POOL_X1, float(si_x) / 3.0)
		v_seam_xf.append(Transform3D(Basis.IDENTITY, Vector3(sx_s, -POOL_DEPTH * 0.5, POOL_Z0 + 0.012)))
		v_seam_xf.append(Transform3D(Basis.IDENTITY, Vector3(sx_s, -POOL_DEPTH * 0.5, POOL_Z1 - 0.012)))
	_spawn_mm_boxes(pool, "PoolLinerVerticalSeamsMM", Vector3(0.022, POOL_DEPTH - 0.08, 0.028), v_seam_xf, _mat_stainless, false)

	for hy_s: float in [-1.20, -2.40]:
		_add_mesh_box(pool, "PoolLinerHSeamW_%d" % int(-hy_s * 10.0), Vector3(0.022, 0.028, pl - 0.04), Vector3(POOL_X0 + 0.011, hy_s, pz), _mat_stainless)
		_add_mesh_box(pool, "PoolLinerHSeamE_%d" % int(-hy_s * 10.0), Vector3(0.022, 0.028, pl - 0.04), Vector3(POOL_X1 - 0.011, hy_s, pz), _mat_stainless)
		_add_mesh_box(pool, "PoolLinerHSeamS_%d" % int(-hy_s * 10.0), Vector3(pw - 0.04, 0.028, 0.022), Vector3(px, hy_s, POOL_Z1 - 0.011), _mat_stainless)
		_add_mesh_box(pool, "PoolLinerHSeamN_%d" % int(-hy_s * 10.0), Vector3(pw - 0.04, 0.028, 0.022), Vector3(px, hy_s, POOL_Z0 + 0.011), _mat_stainless)

	# Recessed overflow skimmer weir grates along East & West basin walls near waterline
	for sk_z: float in [pz - 4.2, pz + 1.4]:
		for sk_side: float in [-1.0, 1.0]:
			var sk_x: float = (POOL_X0 + 0.015) if sk_side < 0.0 else (POOL_X1 - 0.015)
			var sk_tag: String = "W" if sk_side < 0.0 else "E"
			_add_mesh_box(pool, "PoolSkimmerBox_%s_%d" % [sk_tag, int(-sk_z)], Vector3(0.035, 0.24, 0.72), Vector3(sk_x, -0.44, sk_z), _mat_cast_iron)
			for bar_i: int in range(5):
				var bz_sk: float = lerpf(sk_z - 0.28, sk_z + 0.28, float(bar_i) / 4.0)
				_add_mesh_box(pool, "PoolSkimmerBar_%s_%d_%d" % [sk_tag, int(-sk_z), bar_i], Vector3(0.042, 0.20, 0.018), Vector3(sk_x, -0.44, bz_sk), _mat_stainless)

	# Submerged stainless-steel maintenance ladder bolted down South interior basin wall
	var lad_x: float = px - 0.85
	var lad_z: float = POOL_Z1 - 0.10
	for lx_off: float in [-0.20, 0.20]:
		var ltag: String = "L" if lx_off < 0.0 else "R"
		_add_mesh_cyl(pool, "PoolLadderRail_%s" % ltag, 0.018, 3.55, Vector3(lad_x + lx_off, -1.68, lad_z), _mat_stainless, Vector3.ZERO, 10)
		for sy_l: float in [-0.25, -1.45, -2.65]:
			_add_mesh_box(pool, "PoolLadderStandoff_%s_%d" % [ltag, int(-sy_l * 10.0)], Vector3(0.04, 0.04, 0.12), Vector3(lad_x + lx_off, sy_l, POOL_Z1 - 0.05), _mat_cast_iron)
	var lad_rungs: Array[Transform3D] = []
	for ri_l: int in range(11):
		var ry_l: float = lerpf(-0.20, -3.20, float(ri_l) / 10.0)
		lad_rungs.append(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(lad_x, ry_l, lad_z)))
	_spawn_mm_cyls(pool, "PoolLadderRungsMM", 0.014, 0.40, lad_rungs, _mat_stainless, 8, false)

	# 2. Authentic Submerged RBMK Spent-Fuel Storage Racks (БВ): Lattice Suspension Beams + Dense Hex Stainless Canisters + Deep Cherenkov Cores
	# Submerged stainless-steel lattice suspension beams at Y = -1.25m
	for beam_x: float in [POOL_X0 + 0.30, px, POOL_X1 - 0.30]:
		_add_mesh_box(pool, "PoolLatticeLongBeam_%d" % int(beam_x * 10.0), Vector3(0.10, 0.14, pl - 0.24), Vector3(beam_x, -1.25, pz), _mat_stainless)
	var cross_beam_xf: Array[Transform3D] = []
	for cb_i: int in range(12):
		var cb_z: float = lerpf(POOL_Z0 + 0.55, POOL_Z1 - 0.55, float(cb_i) / 11.0)
		cross_beam_xf.append(Transform3D(Basis.IDENTITY, Vector3(px, -1.25, cb_z)))
	_spawn_mm_boxes(pool, "PoolLatticeCrossBeamsMM", Vector3(pw - 0.16, 0.10, 0.08), cross_beam_xf, _mat_stainless, false)

	# Dense submerged rows of stainless hexagonal RBMK fuel-storage canisters (Y = -3.45..-1.35m) + deep recessed Cherenkov cores (ZERO floating caps!)
	var canister_xfs: Array[Transform3D] = []
	var collar_can_xfs: Array[Transform3D] = []
	var fuel_core_xfs: Array[Transform3D] = []
	for ix: int in range(7):
		var fx: float = lerpf(POOL_X0 + 0.44, POOL_X1 - 0.44, float(ix) / 6.0)
		for iz: int in range(20):
			var fz: float = lerpf(POOL_Z0 + 0.72, POOL_Z1 - 0.72, float(iz) / 19.0)
			canister_xfs.append(Transform3D(Basis.IDENTITY, Vector3(fx, -2.40, fz)))
			collar_can_xfs.append(Transform3D(Basis.IDENTITY, Vector3(fx, -1.36, fz)))
			if (ix + iz * 2) % 3 != 0:
				# Deep submerged Cherenkov glow seated INSIDE/BELOW canister tops (Y = -3.30..-2.05m) so blue light radiates upward from depth!
				fuel_core_xfs.append(Transform3D(Basis.IDENTITY, Vector3(fx, -2.68, fz)))

	_spawn_mm_cyls(pool, "SubmergedFuelCanistersMM", 0.095, 2.10, canister_xfs, _mat_stainless, 6, false)
	_spawn_mm_cyls(pool, "SubmergedCanisterCollarsMM", 0.108, 0.06, collar_can_xfs, _mat_dark_steel, 6, false)
	_spawn_mm_cyls(pool, "SubmergedCherenkovAssembliesMM", 0.058, 1.25, fuel_core_xfs, _mat_cherenkov_fuel, 8, false)

	# 3 Non-shadow underwater #1484e8 Cherenkov OmniLight3Ds illuminating basin from deep underwater
	for cz_off: float in [-4.8, 0.0, 4.8]:
		var cl: OmniLight3D = OmniLight3D.new()
		cl.name = "CherenkovUnderwaterLight_%d" % int(cz_off * 10.0)
		cl.position = Vector3(px, -1.85, pz + cz_off)
		cl.light_color = Color("#1484e8")
		cl.light_energy = 12.5
		cl.omni_range = 8.0
		cl.omni_attenuation = 1.50
		cl.shadow_enabled = false
		cl.light_volumetric_fog_energy = 0.0
		_apply_light_distance_fade(cl, 40.0, 10.0)
		pool.add_child(cl)

	# 3. Translucent Rippling Pool Water Surface at EXACT Y = -0.45m (24x64 mesh for DEPTH_TEXTURE refraction)
	var water_mi: MeshInstance3D = MeshInstance3D.new()
	water_mi.name = "PoolWaterSurface"
	var wpm: PlaneMesh = PlaneMesh.new()
	wpm.size = Vector2(pw - 0.04, pl - 0.04)
	wpm.subdivide_width = 24
	wpm.subdivide_depth = 64
	water_mi.mesh = wpm
	water_mi.material_override = _mat_pool_water
	water_mi.position = Vector3(px, -0.45, pz)
	water_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool.add_child(water_mi)

	# 3B. Localized 3D-Noise Pool Thermal Haze FogVolume (base_density=0 when idle; billows upward during 5-min rod boil!)
	var pool_fog: FogVolume = FogVolume.new()
	pool_fog.name = "PoolThermalHazeVolume"
	pool_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	pool_fog.size = Vector3(4.2, 4.4, 5.6)
	pool_fog.position = Vector3(9.55, 1.50, -54.50)
	var pool_fog_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
		Color("#7db4e8"),
		0.0,
		Vector3(0.18, 0.16, 0.18),
		Vector3(0.38, 0.34, 0.38),
		Vector3(0.048, 0.240, -0.032),
		Vector3(-0.062, 0.340, 0.044),
		Vector3(0.28, 0.18, 0.28),
		0.10,
		0.50,
		1.40,
		0.80,
		0.14,
		2.05
	)
	pool_fog_mat.set_shader_parameter("noise_low", 0.26)
	pool_fog_mat.set_shader_parameter("noise_high", 0.80)
	pool_fog.material = pool_fog_mat
	pool.add_child(pool_fog)
	_owned_vfx_mats.append(pool_fog_mat)

	# 4. Yellow/Black Pool Curb + Bolted Stainless Coping Rim Flanges + Safety Railings w/ Baseplates, T-Collars & Toe-Boards
	_add_mesh_box(pool, "PoolCurbW", Vector3(0.22, 0.14, pl + 0.36), Vector3(POOL_X0 - 0.11, 0.07, pz), _mat_hazard_yellow)
	_add_mesh_box(pool, "PoolCurbE", Vector3(0.22, 0.14, pl + 0.36), Vector3(POOL_X1 + 0.11, 0.07, pz), _mat_hazard_yellow)
	_add_mesh_box(pool, "PoolCurbS", Vector3(pw + 0.36, 0.14, 0.22), Vector3(px, 0.07, POOL_Z1 + 0.11), _mat_hazard_yellow)
	_add_mesh_box(pool, "PoolCurbN", Vector3(pw + 0.36, 0.14, 0.22), Vector3(px, 0.07, POOL_Z0 - 0.11), _mat_hazard_yellow)
	# Bolted stainless coping rim flange plates flush atop pool curb edges
	_add_mesh_box(pool, "PoolCopingRimW", Vector3(0.10, 0.022, pl + 0.24), Vector3(POOL_X0 - 0.03, 0.145, pz), _mat_stainless)
	_add_mesh_box(pool, "PoolCopingRimE", Vector3(0.10, 0.022, pl + 0.24), Vector3(POOL_X1 + 0.03, 0.145, pz), _mat_stainless)
	_add_mesh_box(pool, "PoolCopingRimS", Vector3(pw + 0.24, 0.022, 0.10), Vector3(px, 0.145, POOL_Z1 + 0.03), _mat_stainless)
	_add_mesh_box(pool, "PoolCopingRimN", Vector3(pw + 0.24, 0.022, 0.10), Vector3(px, 0.145, POOL_Z0 - 0.03), _mat_stainless)
	for cb_i: int in range(10):
		var cb_z: float = lerpf(POOL_Z0 + 0.5, POOL_Z1 - 0.5, float(cb_i) / 9.0)
		_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(POOL_X0 - 0.03, 0.162, cb_z)))
		_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(POOL_X1 + 0.03, 0.162, cb_z)))

	# Break West pool railing cleanly at Gantry Service Bridge entry (bridge_z = -50.10, opening Z = -50.68..-49.52) with twin bolted gate posts!
	var bridge_z: float = pz + 4.40  # -50.10 (keeps POOL_DROP_WORLD at -54.50 open water!)
	var gate_z_n: float = bridge_z - 0.58  # -50.68
	var gate_z_s: float = bridge_z + 0.58  # -49.52
	var rail_x_w: float = POOL_X0 - 0.11
	var seg_n_len: float = gate_z_n - (POOL_Z0 - 0.11)
	var seg_n_cz: float = ((POOL_Z0 - 0.11) + gate_z_n) * 0.5
	var seg_s_len: float = (POOL_Z1 + 0.11) - gate_z_s
	var seg_s_cz: float = (gate_z_s + (POOL_Z1 + 0.11)) * 0.5

	_add_mesh_cyl(pool, "PoolRailTopW_N", 0.024, seg_n_len, Vector3(rail_x_w, 1.08, seg_n_cz), _mat_stainless, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_cyl(pool, "PoolRailMidW_N", 0.018, seg_n_len, Vector3(rail_x_w, 0.62, seg_n_cz), _mat_stainless, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_box(pool, "PoolToeBoardW_N", Vector3(0.022, 0.13, seg_n_len), Vector3(rail_x_w, 0.21, seg_n_cz), _mat_dark_steel)
	_add_box_proxy("PoolRailProxyW_N", Vector3(0.16, 1.25, seg_n_len), Vector3(rail_x_w, 0.625, seg_n_cz))

	_add_mesh_cyl(pool, "PoolRailTopW_S", 0.024, seg_s_len, Vector3(rail_x_w, 1.08, seg_s_cz), _mat_stainless, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_cyl(pool, "PoolRailMidW_S", 0.018, seg_s_len, Vector3(rail_x_w, 0.62, seg_s_cz), _mat_stainless, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_box(pool, "PoolToeBoardW_S", Vector3(0.022, 0.13, seg_s_len), Vector3(rail_x_w, 0.21, seg_s_cz), _mat_dark_steel)
	_add_box_proxy("PoolRailProxyW_S", Vector3(0.16, 1.25, seg_s_len), Vector3(rail_x_w, 0.625, seg_s_cz))

	for edge_z: float in [POOL_Z1 + 0.11, POOL_Z0 - 0.11]:
		var etag: String = "S" if edge_z > pz else "N"
		_add_mesh_cyl(pool, "PoolRailTop_%s" % etag, 0.024, pw + 0.22, Vector3(px, 1.08, edge_z), _mat_stainless, Vector3(0.0, 0.0, 90.0), 10)
		_add_mesh_cyl(pool, "PoolRailMid_%s" % etag, 0.018, pw + 0.22, Vector3(px, 0.62, edge_z), _mat_stainless, Vector3(0.0, 0.0, 90.0), 10)
		_add_mesh_box(pool, "PoolToeBoard_%s" % etag, Vector3(pw + 0.22, 0.13, 0.022), Vector3(px, 0.21, edge_z), _mat_dark_steel)
		_add_box_proxy("PoolRailProxy_%s" % etag, Vector3(pw + 0.22, 1.25, 0.16), Vector3(px, 0.625, edge_z))

	var rail_posts: Array[Transform3D] = []
	var rail_bases: Array[Transform3D] = []
	var rail_collars: Array[Transform3D] = []
	var post_coords: Array[Vector3] = []
	# North West-rail posts up to North bridge gate post
	for p_n: int in range(7):
		var pz_p: float = lerpf(POOL_Z0 - 0.11, gate_z_n, float(p_n) / 6.0)
		post_coords.append(Vector3(rail_x_w, 0.0, pz_p))
	# South bridge gate post + South West-rail posts
	post_coords.append(Vector3(rail_x_w, 0.0, gate_z_s))
	post_coords.append(Vector3(rail_x_w, 0.0, lerpf(gate_z_s, POOL_Z1 + 0.11, 0.5)))
	post_coords.append(Vector3(rail_x_w, 0.0, POOL_Z1 + 0.11))
	# South & North curb center & East corner posts
	post_coords.append(Vector3(px, 0.0, POOL_Z1 + 0.11))
	post_coords.append(Vector3(POOL_X1 + 0.11, 0.0, POOL_Z1 + 0.11))
	post_coords.append(Vector3(px, 0.0, POOL_Z0 - 0.11))
	post_coords.append(Vector3(POOL_X1 + 0.11, 0.0, POOL_Z0 - 0.11))
	for pc: Vector3 in post_coords:
		rail_posts.append(Transform3D(Basis.IDENTITY, Vector3(pc.x, 0.61, pc.z)))
		rail_bases.append(Transform3D(Basis.IDENTITY, Vector3(pc.x, 0.155, pc.z)))
		rail_collars.append(Transform3D(Basis.IDENTITY, Vector3(pc.x, 1.08, pc.z)))
		rail_collars.append(Transform3D(Basis.IDENTITY, Vector3(pc.x, 0.62, pc.z)))
		_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(pc.x - 0.04, 0.172, pc.z)))
		_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(pc.x + 0.04, 0.172, pc.z)))
	_spawn_mm_cyls(pool, "PoolRailPostsMM", 0.024, 0.98, rail_posts, _mat_stainless, 10)
	_spawn_mm_boxes(pool, "PoolRailBasePlatesMM", Vector3(0.11, 0.024, 0.11), rail_bases, _mat_cast_iron, false)
	_spawn_mm_cyls(pool, "PoolRailCollarsMM", 0.032, 0.06, rail_collars, _mat_cast_iron, 10, false)
	# Heavy twin bolted gate-post caps flanking bridge entry
	for gz_p: float in [gate_z_n, gate_z_s]:
		var gtag: String = "N" if gz_p < bridge_z else "S"
		_add_mesh_cyl(pool, "PoolGatePostCap_%s" % gtag, 0.036, 0.06, Vector3(rail_x_w, 1.12, gz_p), _mat_hazard_yellow, Vector3.ZERO, 10)

	# 5. Railed Steel Fuel-Handling Gantry Service Bridge (offset South to Z = -50.10 so POOL_DROP_WORLD (9.55, 0, -54.50) is open water!)
	# Bolted pool-edge steel guide rails along West & East pool curbs
	var gr_x_w: float = POOL_X0 - 0.18
	var gr_x_e: float = POOL_X1 + 0.18
	_add_mesh_box(pool, "PoolGantryGuideRailW", Vector3(0.055, 0.055, pl + 0.24), Vector3(gr_x_w, 0.168, pz), _mat_cast_iron)
	_add_mesh_box(pool, "PoolGantryGuideRailE", Vector3(0.055, 0.055, pl + 0.24), Vector3(gr_x_e, 0.168, pz), _mat_cast_iron)

	# Wheeled rail bogie carriages on West & East ends of the bridge
	for bx_bogie: float in [gr_x_w, gr_x_e]:
		var btag: String = "W" if bx_bogie < px else "E"
		_add_mesh_box(pool, "BridgeBogieFrame_%s" % btag, Vector3(0.20, 0.16, 1.48), Vector3(bx_bogie, 0.29, bridge_z), _mat_olive_steel)
		for wz_off: float in [-0.52, 0.52]:
			var wtag: String = "N" if wz_off < 0.0 else "S"
			_add_mesh_cyl(pool, "BridgeBogieWheel_%s_%s" % [btag, wtag], 0.085, 0.07, Vector3(bx_bogie, 0.245, bridge_z + wz_off), _mat_cast_iron, Vector3(0.0, 0.0, 90.0), 12)
			_add_mesh_box(pool, "BridgeBogieBumper_%s_%s" % [btag, wtag], Vector3(0.14, 0.09, 0.08), Vector3(bx_bogie, 0.28, bridge_z + wz_off * 1.44), _mat_door_chevron)

	# Twin side C-channel I-beams spanning pool + cross-braces + slatted perforated walkway grating bars
	var br_span: float = (gr_x_e - gr_x_w) + 0.24
	for bz_beam: float in [bridge_z - 0.56, bridge_z + 0.56]:
		var bside: String = "N" if bz_beam < bridge_z else "S"
		_add_mesh_box(pool, "BridgeSideBeamWeb_%s" % bside, Vector3(br_span, 0.22, 0.045), Vector3(px, 0.26, bz_beam), _mat_dark_steel)
		_add_mesh_box(pool, "BridgeSideBeamTop_%s" % bside, Vector3(br_span, 0.032, 0.12), Vector3(px, 0.36, bz_beam), _mat_cast_iron)
		_add_mesh_box(pool, "BridgeSideBeamBot_%s" % bside, Vector3(br_span, 0.032, 0.12), Vector3(px, 0.16, bz_beam), _mat_cast_iron)
		# Bridge side handrails + mid-rails + toe-boards + 3 vertical posts per side
		_add_mesh_cyl(pool, "BridgeTopRail_%s" % bside, 0.022, br_span - 0.16, Vector3(px, 1.32, bz_beam), _mat_hazard_yellow, Vector3(0.0, 0.0, 90.0), 10)
		_add_mesh_cyl(pool, "BridgeMidRail_%s" % bside, 0.016, br_span - 0.16, Vector3(px, 0.84, bz_beam), _mat_olive_steel, Vector3(0.0, 0.0, 90.0), 10)
		_add_mesh_box(pool, "BridgeToeBoard_%s" % bside, Vector3(br_span - 0.16, 0.12, 0.02), Vector3(px, 0.43, bz_beam), _mat_door_chevron)
		for bp_i: int in range(4):
			var bpx: float = lerpf(gr_x_w + 0.06, gr_x_e - 0.06, float(bp_i) / 3.0)
			_add_mesh_cyl(pool, "BridgePost_%s_%d" % [bside, bp_i], 0.020, 0.98, Vector3(bpx, 0.84, bz_beam), _mat_dark_steel, Vector3.ZERO, 8)

	# Slatted perforated walkway grating bars (allows glimpsing blue Cherenkov water underneath!)
	var grate_bar_xf: Array[Transform3D] = []
	for gi: int in range(34):
		var gx: float = lerpf(POOL_X0 - 0.10, POOL_X1 + 0.10, float(gi) / 33.0)
		grate_bar_xf.append(Transform3D(Basis.IDENTITY, Vector3(gx, 0.345, bridge_z)))
	_spawn_mm_boxes(pool, "BridgeGratingBarsMM", Vector3(0.048, 0.028, 1.04), grate_bar_xf, _mat_tread_plate, false)
	for cross_z: float in [-0.30, 0.0, 0.30]:
		_add_mesh_box(pool, "BridgeSubStringer_%d" % int((cross_z + 1.0) * 10.0), Vector3(br_span - 0.24, 0.06, 0.045), Vector3(px, 0.29, bridge_z + cross_z), _mat_dark_steel)

	# Hand-crank winch drum + sheave frame mounted on SE edge of service bridge
	var wx_winch: float = POOL_X1 - 0.42
	var wz_winch: float = bridge_z + 0.42
	_add_mesh_box(pool, "BridgeWinchFrameW", Vector3(0.05, 0.56, 0.26), Vector3(wx_winch - 0.20, 0.64, wz_winch), _mat_dark_steel)
	_add_mesh_box(pool, "BridgeWinchFrameE", Vector3(0.05, 0.56, 0.26), Vector3(wx_winch + 0.20, 0.64, wz_winch), _mat_dark_steel)
	_add_mesh_cyl(pool, "BridgeWinchDrum", 0.11, 0.34, Vector3(wx_winch, 0.78, wz_winch), _mat_cast_iron, Vector3(0.0, 0.0, 90.0), 14)
	_add_mesh_cyl(pool, "BridgeWinchCableWrap", 0.118, 0.24, Vector3(wx_winch, 0.78, wz_winch), _mat_stainless, Vector3(0.0, 0.0, 90.0), 14)
	_add_mesh_cyl(pool, "BridgeWinchCrankShaft", 0.018, 0.16, Vector3(wx_winch + 0.28, 0.78, wz_winch), _mat_stainless, Vector3(0.0, 0.0, 90.0), 8)
	_add_mesh_box(pool, "BridgeWinchCrankArm", Vector3(0.025, 0.22, 0.04), Vector3(wx_winch + 0.35, 0.87, wz_winch), _mat_brass)
	_add_mesh_cyl(pool, "BridgeWinchHandle", 0.018, 0.11, Vector3(wx_winch + 0.40, 0.96, wz_winch), _mat_bakelite, Vector3(0.0, 0.0, 90.0), 8)
	_add_mesh_cyl(pool, "BridgeWinchSheave", 0.075, 0.04, Vector3(wx_winch, 0.52, wz_winch - 0.16), _mat_cast_iron, Vector3(0.0, 0.0, 90.0), 12)

	# Analytical Jolt proxies for walkable gantry bridge deck & side guard rails (prevent falling into pool!)
	_add_box_proxy("PoolBridgeDeckProxy", Vector3(br_span, 0.20, 1.16), Vector3(px, 0.25, bridge_z))
	_add_box_proxy("PoolBridgeRailProxy_N", Vector3(br_span, 1.10, 0.12), Vector3(px, 0.88, bridge_z - 0.56))
	_add_box_proxy("PoolBridgeRailProxy_S", Vector3(br_span, 1.10, 0.12), Vector3(px, 0.88, bridge_z + 0.56))
	_add_box_proxy("PoolBridgeEndProxy_E", Vector3(0.14, 1.10, 1.20), Vector3(gr_x_e + 0.06, 0.88, bridge_z))

	var ped: Node3D = Node3D.new()
	ped.name = "PoolDosimeterPedestal"
	ped.position = Vector3(POOL_X0 - 0.42, 0.0, POOL_Z1 - 0.90)
	ped.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	pool.add_child(ped)
	_add_mesh_box(ped, "PedBaseFlange", Vector3(0.40, 0.036, 0.40), Vector3(0.0, 0.018, 0.0), _mat_cast_iron)
	for bx_s: float in [-0.14, 0.14]:
		for bz_s: float in [-0.14, 0.14]:
			_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(POOL_X0 - 0.42 + bx_s, 0.044, POOL_Z1 - 0.90 + bz_s)))
	_add_mesh_cyl(ped, "PedColumn", 0.048, 1.06, Vector3(0.0, 0.55, 0.0), _mat_dark_steel, Vector3.ZERO, 16)
	_add_mesh_cyl(ped, "PedCollar", 0.068, 0.045, Vector3(0.0, 0.18, 0.0), _mat_cast_iron, Vector3.ZERO, 16)
	_add_mesh_cyl(ped, "PedHeadCollar", 0.064, 0.05, Vector3(0.0, 1.08, 0.0), _mat_cast_iron, Vector3.ZERO, 16)
	# Steel conduit from head down into concrete floor beside base
	var ped_cond: Array[Vector3] = [
		Vector3(0.09, 1.12, -0.05),
		Vector3(0.14, 1.06, -0.08),
		Vector3(0.14, 0.04, -0.08),
		Vector3(0.14, 0.0, -0.08),
	]
	var ped_cmi: MeshInstance3D = MeshInstance3D.new()
	ped_cmi.name = "PedConduit"
	ped_cmi.mesh = _build_swept_tube_mesh(ped_cond, 0.014, 8, false)
	ped_cmi.material_override = _mat_galvanized
	ped.add_child(ped_cmi)
	# Instrument Cabinet + Angled Phosphor Dial + Jewel Lamps + Flush Plaque
	_add_mesh_box(ped, "PedInstrumentHead", Vector3(0.86, 0.46, 0.24), Vector3(0.0, 1.32, 0.02), _mat_olive_steel)
	_add_mesh_box(ped, "PedHoodOverhang", Vector3(0.90, 0.04, 0.30), Vector3(0.0, 1.56, 0.04), _mat_dark_steel)
	var pool_dial_tex: ImageTexture = _make_dp_dial_texture(0.42, 0.72)
	_add_mesh_box(ped, "PoolDialFrame", Vector3(0.22, 0.20, 0.03), Vector3(-0.24, 1.37, 0.14), _mat_dark_steel)
	_add_textured_quad(ped, "PoolDialFace", Vector2(0.16, 0.14), Vector3(-0.24, 1.37, 0.158), Vector3.ZERO, pool_dial_tex, Color("#33ff66"), 1.45)
	_add_mesh_cyl(ped, "PoolRotaryKnob", 0.024, 0.03, Vector3(0.02, 1.37, 0.15), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 12)
	_add_mesh_cyl(ped, "PoolJewelG", 0.015, 0.025, Vector3(0.16, 1.41, 0.15), _mat_phosphor_glow, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_cyl(ped, "PoolJewelA", 0.015, 0.025, Vector3(0.24, 1.41, 0.15), _mat_amber_glow, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_cyl(ped, "PoolJewelR", 0.015, 0.025, Vector3(0.32, 1.41, 0.15), _mat_beacon_red, Vector3(90.0, 0.0, 0.0), 10)
	_add_plaque(ped, "PoolDosimeterSign", Vector3(0.11, 1.18, 0.14), Vector3.ZERO, 0.56, 0.15, "БАССЕЙН ВЫДЕРЖКИ", "ОЯТ  •  УРОВЕНЬ 15.8 м", Color("#33ff66"), false)
	_add_box_proxy("PoolDosimeterProxy", Vector3(0.34, 1.60, 0.92), Vector3(POOL_X0 - 0.42, 0.80, POOL_Z1 - 0.90))


# ==============================================================================
# 7. INSTANCE HERO BLENDER 5.3 CAD RZM-488 REFUELING MACHINE
# ==============================================================================
func _instance_rzm_refueling_machine() -> void:
	var rzm_root: Node3D = Node3D.new()
	rzm_root.name = "HeroRZM488RefuelingMachine"
	rzm_root.position = Vector3(0.0, CRANE_RAIL_Y, -56.50)
	add_child(rzm_root)
	_rzm_root = rzm_root

	var packed: PackedScene = load(PATH_RZM_GLB) as PackedScene
	if packed != null:
		var inst: Node3D = packed.instantiate() as Node3D
		inst.name = "RZM488_GLB"
		rzm_root.add_child(inst)
		_apply_pbr_overrides_recursive(inst)
	else:
		push_error("[ReactorHall3D] Failed to load %s" % PATH_RZM_GLB)

	# Flush Label3D on the RZM shield skirt backing plaques (at local TX=-1.80, Z_blender=-7.68 -> Godot Y=2.92 -> -7.68+10.60!)
	# In GLB space relative to rzm_root (origin at Y=10.60): shield skirt center Y = -7.68, X = -1.80, radius ~ 1.10!
	_add_plaque(rzm_root, "RZMSkirtLabel_S", Vector3(-1.80, -7.68, 1.12), Vector3.ZERO, 1.24, 0.32, "RZM-488", "РЗМ-488  •  БЛОК 4", Color("#ffb000"), true, false)
	_add_plaque(rzm_root, "RZMSkirtLabel_E", Vector3(-0.68, -7.68, 0.0), Vector3(0.0, 90.0, 0.0), 1.24, 0.32, "RZM-488", "РЗМ-488  •  БЛОК 4", Color("#ffb000"), true, false)
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	for plaque_name: String in ["RZMSkirtLabel_S", "RZMSkirtLabel_E"]:
		var plaque_node: Node3D = rzm_root.get_node_or_null(plaque_name) as Node3D
		if plaque_node != null:
			var p_bolts: Array[Transform3D] = []
			for sx: float in [-1.0, 1.0]:
				for sy: float in [-1.0, 1.0]:
					p_bolts.append(Transform3D(rot_x90, Vector3(sx * (1.24 * 0.5 - 0.02), sy * (0.32 * 0.5 - 0.02), 0.026)))
			_spawn_mm_cyls(plaque_node, "PlaqueBrassBoltsMM", 0.018, 0.026, p_bolts, _mat_brass, 6, false)
			_dynamic_bolt_count += p_bolts.size()

	# Batched flange bolts parented directly onto the moving RZM_TrolleyAssembly tower rings
	var trolley_node: Node3D = _find_child_node_recursive(rzm_root, "RZM_TrolleyAssembly") as Node3D
	var rzm_bolt_xf: Array[Transform3D] = []
	for ry: float in [-6.10, -4.95, -3.80, -2.65, -1.50, -0.35, 0.80, 1.70]:
		for bi: int in range(12):
			var a: float = TAU * float(bi) / 12.0
			rzm_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(cos(a) * 0.61, ry + 0.06, sin(a) * 0.61)))
	_spawn_mm_cyls(trolley_node if trolley_node != null else rzm_root, "RZMFlangeBoltsMM", 0.022, 0.028, rzm_bolt_xf, _mat_cast_iron, 6, false)
	_dynamic_bolt_count += rzm_bolt_xf.size()

	# Analytical Jolt collision proxy around lower hovering biological shield skirt so player walks around it!
	_add_cyl_proxy("RZMLowerShieldProxy", 1.24, 7.60, Vector3(-1.80, 5.80, -56.50))

	# 1 Shadow-Casting Amber Targeting SpotLight3D beneath the RZM skirt illuminating beveled channel caps!
	var rzm_spot: SpotLight3D = SpotLight3D.new()
	rzm_spot.name = "RZMTargetingSpotLight"
	rzm_spot.position = Vector3(-1.80, -8.35, 0.0)
	rzm_spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	rzm_spot.light_color = Color("#ff9836")
	rzm_spot.light_energy = 60.0
	rzm_spot.spot_range = 11.5
	rzm_spot.spot_angle = 48.0
	rzm_spot.spot_attenuation = 1.50
	rzm_spot.light_specular = 1.55
	rzm_spot.light_volumetric_fog_energy = 2.0
	rzm_spot.shadow_enabled = true
	rzm_spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	rzm_spot.shadow_bias = 0.04
	_apply_light_distance_fade(rzm_spot, 40.0, 10.0, 36.0)
	rzm_root.add_child(rzm_spot)
	_facility_lights.append({"light": rzm_spot, "base": 60.0})


func _apply_pbr_overrides_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				if sm != null:
					var mn: String = sm.resource_name.to_lower()
					mi.set_surface_override_material(si, _resolve_pbr_slot(mn))
	for child: Node in node.get_children():
		_apply_pbr_overrides_recursive(child)


func _resolve_pbr_slot(mn: String) -> Material:
	if mn.contains("rzm_yellow") or mn.contains("yellow"):
		return _mat_hazard_yellow
	if mn.contains("soviet_olive") or mn.contains("olive"):
		return _mat_olive_steel
	if mn.contains("stainless"):
		return _mat_stainless
	if mn.contains("cast_iron"):
		return _mat_cast_iron
	if mn.contains("alarm_red"):
		return _mat_alarm_red
	if mn.contains("rubber"):
		return _mat_rubber
	if mn.contains("plaque"):
		return _mat_plaque
	if mn.contains("cab_glass"):
		return _mat_cab_glass
	return _mat_dark_steel


# ==============================================================================
# 8. NIGHT-SHIFT PROPS: ТК-6 CASK FLATCAR, DECON CART, FIRE BOARD & INTERCOM
# ==============================================================================
func _build_tk6_cask_flatcar_and_props() -> void:
	var props: Node3D = Node3D.new()
	props.name = "ReactorHallProps"
	add_child(props)

	# 1. Floor Steel Transport Rail Tracks + Parked ТК-6 Spent Fuel Lead Cask on Heavy Flatcar (X = -9.50, Z = -64.50)
	for rx: float in [-10.25, -8.75]:
		_add_mesh_box(props, "CaskRail_%d" % int(-rx * 10.0), Vector3(0.08, 0.06, 16.0), Vector3(rx, 0.03, -64.0), _mat_cast_iron)

	var cask: Node3D = Node3D.new()
	cask.name = "TK6_TransportCaskFlatcar"
	cask.position = Vector3(-9.50, 0.06, -64.50)
	props.add_child(cask)

	_add_mesh_box(cask, "FlatcarDeck", Vector3(2.55, 0.24, 4.40), Vector3(0.0, 0.42, 0.0), _mat_dark_steel)
	_add_mesh_box(cask, "FlatcarSkirtW", Vector3(0.10, 0.30, 4.46), Vector3(-1.26, 0.38, 0.0), _mat_cast_iron)
	_add_mesh_box(cask, "FlatcarSkirtE", Vector3(0.10, 0.30, 4.46), Vector3(1.26, 0.38, 0.0), _mat_cast_iron)
	for cz_end: float in [-2.26, 2.26]:
		_add_mesh_box(cask, "EndBufferBeam_%d" % int(cz_end), Vector3(2.58, 0.28, 0.14), Vector3(0.0, 0.40, cz_end), _mat_cast_iron)
		for cx_b: float in [-0.72, 0.72]:
			_add_mesh_cyl(cask, "BufferStem_%d_%d" % [int(cz_end), int(cx_b * 10.0)], 0.06, 0.18, Vector3(cx_b, 0.40, cz_end + sign(cz_end) * 0.14), _mat_dark_steel, Vector3(90.0, 0.0, 0.0), 12)
			_add_mesh_cyl(cask, "BufferHead_%d_%d" % [int(cz_end), int(cx_b * 10.0)], 0.14, 0.04, Vector3(cx_b, 0.40, cz_end + sign(cz_end) * 0.24), _mat_cast_iron, Vector3(90.0, 0.0, 0.0), 16)
		_add_mesh_box(cask, "CouplerPocket_%d" % int(cz_end), Vector3(0.24, 0.18, 0.22), Vector3(0.0, 0.34, cz_end + sign(cz_end) * 0.16), _mat_dark_steel)
	for wz: float in [-1.55, 1.55]:
		_add_mesh_cyl(cask, "FlatcarAxle_%d" % int(wz * 10.0), 0.065, 1.85, Vector3(0.0, 0.22, wz), _mat_cast_iron, Vector3(0.0, 0.0, 90.0), 12)
		for wx: float in [-0.75, 0.75]:
			_add_mesh_cyl(cask, "FlatcarWheel_%d_%d" % [int(wx * 10), int(wz * 10)], 0.22, 0.14, Vector3(wx, 0.22, wz), _mat_cast_iron, Vector3(0.0, 0.0, 90.0), 18)
			_add_mesh_box(cask, "JournalBox_%d_%d" % [int(wx * 10), int(wz * 10)], Vector3(0.16, 0.18, 0.22), Vector3(wx + sign(wx) * 0.28, 0.24, wz), _mat_dark_steel)
			_add_mesh_box(cask, "WheelChock_%d_%d" % [int(wx * 10), int(wz * 10)], Vector3(0.16, 0.09, 0.14), Vector3(wx, 0.045, wz + sign(wz) * 0.24), _mat_hazard_yellow)
	_add_mesh_box(cask, "CaskSaddle", Vector3(2.15, 0.18, 2.15), Vector3(0.0, 0.62, 0.0), _mat_olive_steel)

	# 40-seg Heavy Vertical Finned Lead Transport Cask Body + Tie-Down Rods & Brass Valve Box
	_add_mesh_cyl(cask, "CaskVesselBody", 0.98, 3.25, Vector3(0.0, 2.32, 0.0), _mat_olive_steel, Vector3.ZERO, 40)
	_add_mesh_cyl(cask, "CaskTopDomeLid", 1.04, 0.26, Vector3(0.0, 4.02, 0.0), _mat_cast_iron, Vector3.ZERO, 36)
	_add_mesh_cyl(cask, "CaskTrunnionAxis", 0.14, 2.50, Vector3(0.0, 3.15, 0.0), _mat_brass, Vector3(0.0, 0.0, 90.0), 16)
	for fi: int in range(12):
		var fy: float = 1.02 + float(fi) * 0.24
		_add_mesh_cyl(cask, "CaskCoolingFin_%d" % fi, 1.08, 0.045, Vector3(0.0, fy, 0.0), _mat_dark_steel, Vector3.ZERO, 36)
	# 4 Diagonal Steel Tie-Down Turnbuckle Rods anchoring Cask Trunnion Collars to Deck Corners
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var rod_pts: Array[Vector3] = [
				Vector3(sx * 1.12, 0.56, sz * 1.85),
				Vector3(sx * 1.15, 3.15, sz * 0.08),
			]
			var rod_mi: MeshInstance3D = MeshInstance3D.new()
			rod_mi.name = "CaskTieRod_%d_%d" % [int(sx), int(sz)]
			rod_mi.mesh = _build_swept_tube_mesh(rod_pts, 0.022, 8, true)
			rod_mi.material_override = _mat_dark_steel
			cask.add_child(rod_mi)
			_add_mesh_cyl(cask, "TieTurnbuckle_%d_%d" % [int(sx), int(sz)], 0.04, 0.26, Vector3(sx * 1.135, 1.85, sz * 0.96), _mat_brass, Vector3(sz * -34.0, 0.0, 0.0), 10)
	# Brass Cask Pressure Valve & Drain Manifold Box on East Side
	_add_mesh_box(cask, "CaskValveManifoldBox", Vector3(0.24, 0.38, 0.36), Vector3(1.02, 1.32, 0.72), _mat_dark_steel)
	_add_mesh_cyl(cask, "CaskSampleValveWheel", 0.08, 0.02, Vector3(1.18, 1.38, 0.72), _mat_alarm_red, Vector3(0.0, 0.0, 90.0), 14)
	_add_mesh_cyl(cask, "CaskValveStem", 0.02, 0.14, Vector3(1.12, 1.38, 0.72), _mat_brass, Vector3(0.0, 0.0, 90.0), 10)
	for bi: int in range(16):
		var ba: float = TAU * float(bi) / 16.0
		_brass_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(-9.50 + cos(ba) * 0.94, 4.24, -64.50 + sin(ba) * 0.94)))
	_add_plaque(cask, "TK6_Plaque", Vector3(1.01, 2.45, 0.0), Vector3(0.0, 90.0, 0.0), 0.92, 0.34, "ТК-6  •  РАДИАЦИЯ", "ТРАНСПОРТНЫЙ КОНТЕЙНЕР", Color("#ffb000"), false)
	_add_box_proxy("TK6_CaskProxy", Vector3(2.65, 4.30, 4.65), Vector3(-9.50, 2.15, -64.50))

	# 2. High-Detail Yellow Mobile Decontamination & ДП-5В Instrument Cart (X = +5.80, Z = -43.50)
	var cart: Node3D = Node3D.new()
	cart.name = "MobileDeconCart"
	cart.position = Vector3(5.80, 0.0, -43.50)
	cart.rotation_degrees = Vector3(0.0, -28.0, 0.0)
	props.add_child(cart)
	# Lipped upper & lower olive steel trays + weathered cast-iron lips & legs
	for ty_pair: Array in [["Top", 0.84], ["Bot", 0.24]]:
		var ttag: String = str(ty_pair[0])
		var ty: float = float(ty_pair[1])
		_add_mesh_box(cart, "Cart%sPan" % ttag, Vector3(0.66, 0.032, 1.04), Vector3(0.0, ty, 0.0), _mat_blast_door_armor)
		_add_mesh_box(cart, "Cart%sLipN" % ttag, Vector3(0.68, 0.055, 0.024), Vector3(0.0, ty + 0.024, -0.52), _mat_doorframe_iron)
		_add_mesh_box(cart, "Cart%sLipS" % ttag, Vector3(0.68, 0.055, 0.024), Vector3(0.0, ty + 0.024, 0.52), _mat_doorframe_iron)
		_add_mesh_box(cart, "Cart%sLipW" % ttag, Vector3(0.024, 0.055, 1.04), Vector3(-0.33, ty + 0.024, 0.0), _mat_doorframe_iron)
		_add_mesh_box(cart, "Cart%sLipE" % ttag, Vector3(0.024, 0.055, 1.04), Vector3(0.33, ty + 0.024, 0.0), _mat_doorframe_iron)
	# Swivel casters & tubular corner legs
	for lx: float in [-0.29, 0.29]:
		for lz: float in [-0.47, 0.47]:
			_add_mesh_cyl(cart, "CartLeg_%d_%d" % [int(lx * 100), int(lz * 100)], 0.018, 0.78, Vector3(lx, 0.51, lz), _mat_doorframe_iron, Vector3.ZERO, 10)
			_add_mesh_box(cart, "CasterFork_%d_%d" % [int(lx * 100), int(lz * 100)], Vector3(0.055, 0.075, 0.065), Vector3(lx, 0.10, lz), _mat_doorframe_iron)
			_add_mesh_cyl(cart, "CartWheel_%d_%d" % [int(lx * 100), int(lz * 100)], 0.06, 0.038, Vector3(lx, 0.06, lz), _mat_rubber, Vector3(0.0, 0.0, 90.0), 14)
			_add_mesh_cyl(cart, "WheelHub_%d_%d" % [int(lx * 100), int(lz * 100)], 0.024, 0.052, Vector3(lx, 0.06, lz), _mat_stainless, Vector3(0.0, 0.0, 90.0), 10)
	# Swept steel push handle at South end (z = +0.52..+0.64)
	var handle_pts: Array[Vector3] = [
		Vector3(-0.29, 0.87, 0.48),
		Vector3(-0.29, 0.99, 0.59),
		Vector3(0.29, 0.99, 0.59),
		Vector3(0.29, 0.87, 0.48),
	]
	var handle_mi: MeshInstance3D = MeshInstance3D.new()
	handle_mi.name = "CartPushHandle"
	handle_mi.mesh = _build_swept_tube_mesh(handle_pts, 0.016, 8, true)
	handle_mi.material_override = _mat_dark_steel
	cart.add_child(handle_mi)
	_add_mesh_cyl(cart, "CartGripSleeve", 0.022, 0.42, Vector3(0.0, 0.99, 0.59), _mat_bakelite, Vector3(0.0, 0.0, 90.0), 12)
	# Pressurized Decon Sprayer Tank ("СФ-2") + brass T-pump + pressure gauge + coiled hose & wand
	_add_mesh_cyl(cart, "DeconTankBody", 0.138, 0.54, Vector3(-0.04, 1.13, -0.22), _mat_olive_steel, Vector3.ZERO, 22)
	_add_mesh_cyl(cart, "DeconTankCollar", 0.146, 0.03, Vector3(-0.04, 1.40, -0.22), _mat_dark_steel, Vector3.ZERO, 22)
	_add_mesh_cyl(cart, "DeconPumpShaft", 0.016, 0.16, Vector3(-0.04, 1.48, -0.22), _mat_brass, Vector3.ZERO, 12)
	_add_mesh_cyl(cart, "DeconPumpTHandle", 0.014, 0.18, Vector3(-0.04, 1.56, -0.22), _mat_bakelite, Vector3(0.0, 0.0, 90.0), 10)
	_add_mesh_cyl(cart, "DeconTankManometer", 0.036, 0.024, Vector3(0.09, 1.38, -0.14), _mat_brass, Vector3(90.0, 0.0, 0.0), 14)
	_add_mesh_cyl(cart, "DeconTankBelt", 0.142, 0.025, Vector3(-0.04, 1.02, -0.22), _mat_hazard_yellow, Vector3.ZERO, 22)
	var hose_pts: Array[Vector3] = [
		Vector3(0.09, 1.32, -0.22),
		Vector3(0.20, 1.18, -0.20),
		Vector3(0.22, 0.92, -0.12),
		Vector3(0.18, 0.88, 0.04),
		Vector3(0.24, 0.92, 0.16),
	]
	var hose_mi: MeshInstance3D = MeshInstance3D.new()
	hose_mi.name = "DeconSprayerHose"
	hose_mi.mesh = _build_swept_tube_mesh(hose_pts, 0.010, 6, false)
	hose_mi.material_override = _mat_rubber
	cart.add_child(hose_mi)
	_add_mesh_cyl(cart, "DeconSprayWand", 0.008, 0.42, Vector3(0.24, 0.92, 0.24), _mat_brass, Vector3(72.0, 0.0, 0.0), 8)
	# ДП-5В Radiometer Instrument Case + glowing dial + probe wand + Clipboard on front top tray
	var dp_dial: ImageTexture = _make_dp_dial_texture(0.28, 0.72)
	_add_mesh_box(cart, "DP5V_Case", Vector3(0.26, 0.14, 0.22), Vector3(-0.08, 0.93, 0.24), _mat_olive_steel)
	_add_textured_quad(cart, "DP5V_Dial", Vector2(0.11, 0.09), Vector3(-0.08, 1.005, 0.22), Vector3(-90.0, 0.0, 0.0), dp_dial, Color("#33ff66"), 1.25)
	_add_mesh_cyl(cart, "DP5V_Knob", 0.022, 0.02, Vector3(0.0, 1.006, 0.30), _mat_bakelite, Vector3.ZERO, 12)
	_add_mesh_cyl(cart, "DP5V_Probe", 0.018, 0.24, Vector3(0.11, 0.88, 0.32), _mat_stainless, Vector3(90.0, 18.0, 0.0), 10)
	_add_mesh_box(cart, "ShiftClipboard", Vector3(0.22, 0.012, 0.30), Vector3(0.16, 0.865, 0.04), _mat_bakelite, Vector3(0.0, 14.0, 0.0))
	_add_mesh_box(cart, "ShiftLogPaper", Vector3(0.19, 0.006, 0.26), Vector3(0.16, 0.873, 0.04), _mat_paper_white, Vector3(0.0, 14.0, 0.0))
	# Lower tray cargo: 4 Lead Shielding Bricks + 2 Decon Reagent Jugs
	for bi_x: float in [-0.14, 0.08]:
		for bi_y: float in [0.0, 0.062]:
			_add_mesh_box(cart, "LeadBrick_%d_%d" % [int(bi_x * 100), int(bi_y * 1000)], Vector3(0.18, 0.056, 0.10), Vector3(bi_x, 0.285 + bi_y, -0.22), _mat_lead_brick)
	for jx: float in [-0.12, 0.12]:
		_add_mesh_cyl(cart, "ReagentJug_%d" % int(jx * 100), 0.085, 0.34, Vector3(jx, 0.425, 0.20), _mat_reagent_jug, Vector3.ZERO, 16)
		_add_mesh_cyl(cart, "ReagentCap_%d" % int(jx * 100), 0.028, 0.036, Vector3(jx, 0.61, 0.20), _mat_alarm_red, Vector3.ZERO, 12)
	_add_box_proxy("DeconCartProxy", Vector3(0.76, 1.55, 1.24), Vector3(5.80, 0.775, -43.50), Vector3(0.0, -28.0, 0.0))

	# 3. Hero Blender 5.3 CAD SovietFireStation3D ("ПОЖАРНЫЙ ЩИТ") centered in East Wall Bay 0 at X = +12.94, Z = -39.17
	var fire_st: SovietFireStation3D = SovietFireStation3D.new()
	fire_st.name = "ReactorFireStationBoard"
	fire_st.position = Vector3(HALL_HALF_W - 0.06, 1.94, -39.17)
	fire_st.rotation_degrees = Vector3.ZERO
	props.add_child(fire_st)
	_add_box_proxy("ReactorFireBoardProxy", Vector3(0.38, 1.60, 1.44), Vector3(HALL_HALF_W - 0.19, 1.65, -39.17))
	# Practical wall sconce bulkhead luminaire & downward sodium accent spotlight over Fire Station & Decon Bay
	_add_mesh_box(props, "FireWallSconceHood", Vector3(0.24, 0.09, 0.34), Vector3(HALL_HALF_W - 0.14, 3.04, -39.17), _mat_dark_steel)
	_add_mesh_box(props, "FireWallSconceLens", Vector3(0.16, 0.04, 0.26), Vector3(HALL_HALF_W - 0.14, 2.98, -39.17), _mat_lamp_bulb)
	var fs_spot: SpotLight3D = SpotLight3D.new()
	fs_spot.name = "ReactorFireStationSpot"
	fs_spot.position = Vector3(HALL_HALF_W - 1.55, 2.95, -39.17)
	fs_spot.look_at_from_position(fs_spot.position, Vector3(HALL_HALF_W - 0.12, 1.75, -39.17), Vector3.UP)
	fs_spot.light_color = Color("#ff9836")
	fs_spot.light_energy = 18.0
	fs_spot.spot_range = 7.2
	fs_spot.spot_angle = 44.0
	fs_spot.spot_attenuation = 1.75
	fs_spot.shadow_enabled = false
	fs_spot.light_volumetric_fog_energy = 0.0
	_apply_light_distance_fade(fs_spot, 40.0, 10.0)
	props.add_child(fs_spot)
	_facility_lights.append({"light": fs_spot, "base": 18.0})

	# 4. Expanded Airlock Exit Comms, ДП-64 Dosimeter & Analog Wall Clock Station (X = -4.20, Z = -36.04)
	var ic: Node3D = Node3D.new()
	ic.name = "ReactorWallIntercom"
	ic.position = Vector3(-4.20, 0.0, Z_AIRLOCK_N - 0.03)
	ic.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	props.add_child(ic)
	_add_mesh_box(ic, "WallPanelBoard", Vector3(0.96, 1.18, 0.032), Vector3(0.0, 1.62, 0.016), _mat_dark_steel)
	# Left: Bakelite Intercom + Cradle + Handset + Coiled Cord
	_add_mesh_box(ic, "IntercomBox", Vector3(0.28, 0.38, 0.11), Vector3(-0.23, 1.46, 0.085), _mat_bakelite)
	_add_mesh_cyl(ic, "IntercomSpeaker", 0.072, 0.022, Vector3(-0.23, 1.54, 0.145), _mat_stainless, Vector3(90.0, 0.0, 0.0), 16)
	_add_mesh_cyl(ic, "IntercomCallButton", 0.016, 0.024, Vector3(-0.27, 1.35, 0.145), _mat_brass, Vector3(90.0, 0.0, 0.0), 12)
	_add_mesh_cyl(ic, "IntercomCallLamp", 0.014, 0.022, Vector3(-0.19, 1.35, 0.145), _mat_amber_glow, Vector3(90.0, 0.0, 0.0), 12)
	_add_mesh_box(ic, "HandsetCradle", Vector3(0.055, 0.16, 0.06), Vector3(-0.40, 1.48, 0.09), _mat_cast_iron)
	_add_mesh_cyl(ic, "HandsetGrip", 0.018, 0.18, Vector3(-0.40, 1.48, 0.125), _mat_bakelite, Vector3.ZERO, 10)
	_add_mesh_cyl(ic, "HandsetEar", 0.032, 0.04, Vector3(-0.40, 1.57, 0.105), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 12)
	_add_mesh_cyl(ic, "HandsetMouth", 0.030, 0.04, Vector3(-0.40, 1.39, 0.105), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 12)
	var ic_cord: Array[Vector3] = [
		Vector3(-0.40, 1.37, 0.105),
		Vector3(-0.37, 1.22, 0.12),
		Vector3(-0.30, 1.24, 0.11),
		Vector3(-0.25, 1.30, 0.10),
	]
	var ic_cmi: MeshInstance3D = MeshInstance3D.new()
	ic_cmi.name = "IntercomCoiledCord"
	ic_cmi.mesh = _build_swept_tube_mesh(ic_cord, 0.005, 6, false)
	ic_cmi.material_override = _mat_rubber
	ic.add_child(ic_cmi)
	_add_plaque(ic, "ReactorIntercomPlaque", Vector3(-0.23, 1.74, 0.034), Vector3.ZERO, 0.38, 0.11, "ДИСПЕТЧЕР ЦЗ", "", Color("#ffb000"), false)
	# Right: ДП-64 Wall Dosimeter Unit + Glowing Dial + Toggles
	var wall_dp_tex: ImageTexture = _make_dp_dial_texture(0.32, 0.72)
	_add_mesh_box(ic, "WallDP64Box", Vector3(0.30, 0.36, 0.12), Vector3(0.22, 1.46, 0.09), _mat_olive_steel)
	_add_textured_quad(ic, "WallDP64Dial", Vector2(0.16, 0.14), Vector3(0.22, 1.52, 0.154), Vector3.ZERO, wall_dp_tex, Color("#33ff66"), 1.35)
	_add_mesh_cyl(ic, "WallDP64Knob", 0.020, 0.025, Vector3(0.16, 1.36, 0.155), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 10)
	_add_mesh_cyl(ic, "WallDP64Lamp", 0.015, 0.022, Vector3(0.28, 1.36, 0.155), _mat_phosphor_glow, Vector3(90.0, 0.0, 0.0), 10)
	_add_plaque(ic, "WallDP64Plaque", Vector3(0.22, 1.74, 0.034), Vector3.ZERO, 0.34, 0.11, "ДП-64  •  ФОН", "", Color("#33ff66"), false)
	# Overhead Circular Soviet Analog Wall Clock + Twin Steel Conduits
	var clk_tex: ImageTexture = _make_clock_dial_texture()
	_add_mesh_cyl(ic, "WallClockRim", 0.165, 0.065, Vector3(0.0, 2.02, 0.062), _mat_cast_iron, Vector3(90.0, 0.0, 0.0), 24)
	_add_textured_quad(ic, "WallClockDial", Vector2(0.28, 0.28), Vector3(0.0, 2.02, 0.098), Vector3.ZERO, clk_tex, Color("#dcd3b6"), 0.25)
	for cx_c: float in [-0.23, 0.22]:
		_add_mesh_cyl(ic, "WallCommsConduit_%d" % int(cx_c * 100.0), 0.016, 1.42, Vector3(cx_c, 2.92, 0.038), _mat_galvanized, Vector3.ZERO, 10)


# ==============================================================================
# 9. SUBTLE SHADED CLERESTORY DUST MOTES & CHIAROSCURO LIGHTING RIG
# ==============================================================================
func _build_atmospheric_dust_motes() -> void:
	# Soft Gaussian floating dust motes strictly inside the West Clerestory light shafts (zero square quads!)
	var dust_sh: Shader = load(PATH_DUST_MOTE_SHADER) as Shader
	if dust_sh == null:
		return

	var dust: GPUParticles3D = GPUParticles3D.new()
	dust.name = "ClerestoryDustMotes"
	dust.position = Vector3(-4.2, 8.2, -52.0)
	dust.amount = 64
	dust.lifetime = 8.5
	dust.preprocess = 6.5
	dust.fixed_fps = 30
	dust.visibility_aabb = AABB(Vector3(-8.5, -6.5, -12.0), Vector3(17.0, 13.0, 24.0))
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER

	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.18, 0.78, 1.0])
	grad.colors = PackedColorArray([
		Color(0.55, 0.74, 0.90, 0.0),
		Color(0.58, 0.78, 0.94, 0.85),
		Color(0.52, 0.72, 0.88, 0.72),
		Color(0.46, 0.66, 0.84, 0.0),
	])
	var grad_tex: GradientTexture1D = GradientTexture1D.new()
	grad_tex.gradient = grad

	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(5.8, 3.6, 8.2)
	pm.direction = Vector3(0.18, -0.06, 0.04)
	pm.spread = 42.0
	pm.initial_velocity_min = 0.02
	pm.initial_velocity_max = 0.07
	pm.gravity = Vector3(0.03, -0.008, 0.0)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.16
	pm.turbulence_noise_scale = 2.4
	pm.turbulence_influence_min = 0.10
	pm.turbulence_influence_max = 0.34
	pm.angle_min = 0.0
	pm.angle_max = 360.0
	pm.scale_min = 0.024
	pm.scale_max = 0.048
	pm.color_ramp = grad_tex
	dust.process_material = pm

	var mat_dust: ShaderMaterial = ShaderMaterial.new()
	mat_dust.shader = dust_sh
	mat_dust.set_shader_parameter("brightness", 0.36)
	_owned_vfx_mats.append(mat_dust)

	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	qm.material = mat_dust
	dust.draw_pass_1 = qm
	add_child(dust)
	_vfx_emitters.append(dust)


func _build_reactor_hall_lighting_rig() -> void:
	var lr: Node3D = Node3D.new()
	lr.name = "ReactorHallChiaroscuroLights"
	add_child(lr)

	# 1. Upgraded West Clerestory Shadow-Sliced Mullion-Gobo Volumetric Shafts (Bays 1, 2, 3 -> Z = -45.50, -51.83, -58.17)
	# Real gobo-projected shadow-sliced 3D-noise FogVolumes take lead while additive mesh cones drop ~75%!
	var godray_sh: Shader = load(PATH_GODRAY_SHADER) as Shader
	var gobo_tex: Texture2D = Sector84Volumetrics.load_clerestory_gobo()
	var shared_rh_shaft: ArrayMesh = _build_godray_frustum_mesh(2.25, 1.70, 4.45, 3.25, 22.5, 28)
	var west_shaft_specs: Array[Array] = [
		["WestClerestoryGodRaySpot_1", Vector3(-12.55, 13.10, -45.50), Vector3(1.40, 1.80, -47.40), 96.0, 32.0, 5.6, false, 0.026],
		["WestClerestoryGodRaySpot", Vector3(-12.55, 13.10, -51.83), Vector3(1.60, 0.90, -54.40), 175.0, 35.0, 6.8, true, 0.032],
		["WestClerestoryGodRaySpot_3", Vector3(-12.55, 13.10, -58.17), Vector3(3.40, 1.40, -56.60), 104.0, 32.0, 5.8, false, 0.028],
	]
	for ws_idx: int in range(west_shaft_specs.size()):
		var wsp: Array = west_shaft_specs[ws_idx]
		var w_origin: Vector3 = wsp[1] as Vector3
		var w_target: Vector3 = wsp[2] as Vector3

		var w_ray: SpotLight3D = SpotLight3D.new()
		w_ray.name = str(wsp[0])
		w_ray.look_at_from_position(w_origin, w_target, Vector3.UP)
		w_ray.light_color = Color("#72a4cc")
		w_ray.light_energy = float(wsp[3])
		w_ray.spot_range = 36.0
		w_ray.spot_angle = float(wsp[4])
		w_ray.spot_attenuation = 1.45
		w_ray.light_specular = 1.35
		w_ray.light_volumetric_fog_energy = float(wsp[5])
		if gobo_tex != null:
			w_ray.light_projector = gobo_tex
		w_ray.shadow_enabled = bool(wsp[6])
		if w_ray.shadow_enabled:
			w_ray.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
		w_ray.shadow_bias = 0.05
		_apply_light_distance_fade(w_ray, 48.0, 12.0, 44.0 if bool(wsp[6]) else -1.0)
		lr.add_child(w_ray)

		# 3D-noise counter-drifting shaft FogVolume with smooth UVW edge/ellipsoid falloff (zero seams!)
		var w_dir: Vector3 = (w_target - w_origin).normalized()
		var w_fog: FogVolume = FogVolume.new()
		w_fog.name = "WestClerestoryShaftHaze_%d" % ws_idx
		w_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
		w_fog.size = Vector3(6.0, 4.6, 18.0)
		var w_fog_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
			Color("#6f9ec4"),
			0.017,
			Vector3(0.10, 0.10, 0.10),
			Vector3(0.22, 0.20, 0.22),
			Vector3(0.030, 0.062, -0.022),
			Vector3(-0.040, 0.092, 0.034),
			Vector3(0.28, 0.24, 0.24),
			0.16,
			0.62,
			1.15,
			0.84,
			0.22,
			1.62
		)
		w_fog_mat.set_shader_parameter("noise_low", 0.24)
		w_fog_mat.set_shader_parameter("noise_high", 0.80)
		w_fog.material = w_fog_mat
		w_fog.look_at_from_position(w_origin + w_dir * 11.2, w_origin + w_dir * 20.5, Vector3.UP)
		lr.add_child(w_fog)
		_owned_vfx_mats.append(w_fog_mat)

		# Sculpted smooth elliptical crepuscular godray mesh matching West window mullions
		if godray_sh != null:
			var w_mat: ShaderMaterial = ShaderMaterial.new()
			w_mat.shader = godray_sh
			w_mat.set_shader_parameter("ray_color", Color("#6b9ec8"))
			w_mat.set_shader_parameter("ray_core_color", Color("#a8cce6"))
			w_mat.set_shader_parameter("ray_intensity", float(wsp[7]))
			w_mat.set_shader_parameter("edge_falloff", 2.15)
			w_mat.set_shader_parameter("entry_fade_end", 0.22)
			w_mat.set_shader_parameter("length_falloff", 1.28)
			w_mat.set_shader_parameter("depth_fade_distance", 2.10)
			w_mat.set_shader_parameter("near_fade_start", 1.30)
			w_mat.set_shader_parameter("near_fade_end", 4.50)
			w_mat.set_shader_parameter("mullion_count", 5.0)
			w_mat.set_shader_parameter("mullion_contrast", 0.64)
			w_mat.set_shader_parameter("haze_drift_speed", 0.030)
			w_mat.set_shader_parameter("shaft_seed", float(ws_idx) * 4.3 + 2.5)
			_owned_vfx_mats.append(w_mat)

			var w_mi: MeshInstance3D = MeshInstance3D.new()
			w_mi.name = "WestClerestoryCrepuscularShaft_%d" % ws_idx
			w_mi.mesh = shared_rh_shaft
			w_mi.material_override = w_mat
			w_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			w_mi.look_at_from_position(w_origin - Vector3(0.35, 0.10, 0.0), w_target, Vector3.UP)
			lr.add_child(w_mi)

	# 2. Warm High-Pressure Sodium (#ff9836) Shadow-Casting Hero Pool over Elena Multi-Tile Floor
	var elena_hero_spot: SpotLight3D = SpotLight3D.new()
	elena_hero_spot.name = "ElenaHighBayHeroSpot"
	elena_hero_spot.position = Vector3(2.20, 15.80, -52.50)
	elena_hero_spot.look_at_from_position(elena_hero_spot.position, Vector3(0.40, 0.0, -53.80), Vector3.UP)
	elena_hero_spot.light_color = Color("#ff9836")
	elena_hero_spot.light_energy = 200.0
	elena_hero_spot.spot_range = 27.0
	elena_hero_spot.spot_angle = 48.0
	elena_hero_spot.spot_attenuation = 1.35
	elena_hero_spot.light_specular = 1.55
	elena_hero_spot.light_volumetric_fog_energy = 2.4
	var highbay_gobo: Texture2D = Sector84Volumetrics.load_highbay_cage_gobo()
	if highbay_gobo != null:
		elena_hero_spot.light_projector = highbay_gobo
	elena_hero_spot.shadow_enabled = true
	elena_hero_spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	elena_hero_spot.shadow_bias = 0.05
	elena_hero_spot.light_size = 0.30
	elena_hero_spot.shadow_blur = 1.45
	_apply_light_distance_fade(elena_hero_spot, 48.0, 12.0, 44.0)
	lr.add_child(elena_hero_spot)
	_facility_lights.append({"light": elena_hero_spot, "base": 200.0})

	# 3. Secondary High-Bay Sodium, Dim Warm Airlock Chiaroscuro & Non-Shadow Architectural Fills (60 FPS native 4K)
	var fill_specs: Array[Array] = [
		["AirlockSouthSodiumSpot", Vector3(0.0, 3.42, -31.80), Vector3(0.0, 0.2, -31.25), "#eda962", 17.5, 6.2, 52.0, 2.2],
		["AirlockMidSodiumSpot", Vector3(0.0, 3.42, -33.00), Vector3(0.0, 0.0, -33.00), "#eda962", 21.0, 6.5, 54.0, 2.4],
		["AirlockNorthSodiumSpot", Vector3(0.0, 3.42, -33.95), Vector3(0.0, 1.45, -35.40), "#eda962", 24.5, 6.8, 62.0, 2.2],
		["ReactorPortalBannerSpot", Vector3(0.0, 4.45, -27.2), Vector3(0.0, 2.15, -30.20), "#eda962", 18.0, 8.2, 50.0, 1.2],
		["AirlockDoorColdRimSpot", Vector3(-2.45, 2.75, -27.6), Vector3(0.25, 1.45, -30.25), "#6f9ec4", 8.5, 7.0, 44.0, 0.0],
		["ReactorEntrySodiumSpot", Vector3(0.0, 14.5, -40.5), Vector3(0.0, 0.0, -40.5), "#ff9836", 115.0, 28.0, 58.0, 2.2],
		["NorthCaskSodiumSpot", Vector3(-6.2, 13.5, -60.5), Vector3(-9.5, 1.8, -64.5), "#ff9836", 135.0, 24.0, 48.0, 2.2],
		["NorthBannerHeroSpot", Vector3(0.0, 11.4, -63.5), Vector3(0.0, 8.2, -73.85), "#d8c2a0", 58.0, 23.0, 52.0, 0.0],
		["MoonlightTrussRimSpot", Vector3(-11.2, 8.8, -42.0), Vector3(2.0, 15.6, -58.0), "#6f9ec4", 105.0, 36.0, 62.0, 0.0],
		["WestClerestoryUpperWash", Vector3(-11.8, 13.2, -53.0), Vector3(11.6, 9.8, -55.5), "#7aa8cf", 95.0, 42.0, 62.0, 0.0],
		["WestBoothStairSodiumSpot", Vector3(-6.8, 11.2, -46.5), Vector3(-11.4, 2.8, -47.5), "#ff9e3b", 85.0, 22.0, 54.0, 1.2],
		["EastPoolApronSodiumSpot", Vector3(7.2, 13.5, -53.5), Vector3(10.2, 0.2, -54.5), "#ff9e3b", 95.0, 24.0, 52.0, 1.4],
	]
	for sp: Array in fill_specs:
		var sname: String = str(sp[0])
		if use_external_north_hallway and (sname.begins_with("Airlock") or sname == "ReactorPortalBannerSpot"):
			continue
		var s: SpotLight3D = SpotLight3D.new()
		s.name = sname
		var pos_v: Vector3 = sp[1] as Vector3
		var tgt_v: Vector3 = sp[2] as Vector3
		var dir_v: Vector3 = (tgt_v - pos_v).normalized()
		if absf(dir_v.dot(Vector3.UP)) > 0.99:
			s.position = pos_v
			s.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		else:
			s.look_at_from_position(pos_v, tgt_v, Vector3.UP)
		var col_hex: String = str(sp[3])
		s.light_color = Color(col_hex)
		s.light_energy = float(sp[4])
		s.spot_range = float(sp[5])
		s.spot_angle = float(sp[6])
		if sname.begins_with("Airlock") and sname.ends_with("SodiumSpot"):
			s.spot_attenuation = 1.85
		elif sname in ["WestClerestoryUpperWash", "WestBoothStairSodiumSpot", "EastPoolApronSodiumSpot"]:
			s.spot_attenuation = 1.35
		else:
			s.spot_attenuation = 1.65
		s.light_specular = 1.55
		s.light_volumetric_fog_energy = float(sp[7])
		s.shadow_enabled = false
		if sname.begins_with("Airlock") or sname == "ReactorPortalBannerSpot":
			_apply_light_distance_fade(s, 32.0, 10.0)
		else:
			_apply_light_distance_fade(s, 48.0, 12.0)
		lr.add_child(s)
		if col_hex != "#6f9ec4" and col_hex != "#7aa8cf":
			_facility_lights.append({"light": s, "base": float(sp[4])})

	# 3B. Dual Godot 4.7 Rectangular AreaLight3D High-Bay Overhead Fill Panels (zero shadows, zero fog -> 60 FPS!)
	var cold_cathedral_area: AreaLight3D = AreaLight3D.new()
	cold_cathedral_area.name = "HighBayCathedralColdAreaFill"
	cold_cathedral_area.position = Vector3(0.0, 16.0, -55.0)
	cold_cathedral_area.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	cold_cathedral_area.light_color = Color("#9bb3c4")
	cold_cathedral_area.area_size = Vector2(12.0, 24.0)
	cold_cathedral_area.light_energy = 2.2
	cold_cathedral_area.area_range = 22.0
	cold_cathedral_area.area_attenuation = 1.35
	cold_cathedral_area.area_normalize_energy = true
	cold_cathedral_area.light_volumetric_fog_energy = 0.0
	cold_cathedral_area.light_cull_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	cold_cathedral_area.shadow_enabled = false
	_apply_light_distance_fade(cold_cathedral_area, 48.0, 12.0)
	lr.add_child(cold_cathedral_area)

	var warm_deck_area: AreaLight3D = AreaLight3D.new()
	warm_deck_area.name = "HighBayWorkDeckWarmAreaFill"
	warm_deck_area.position = Vector3(0.0, 12.2, -54.5)
	warm_deck_area.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	warm_deck_area.light_color = Color("#f0b878")
	warm_deck_area.area_size = Vector2(10.0, 14.0)
	warm_deck_area.light_energy = 2.0
	warm_deck_area.area_range = 18.0
	warm_deck_area.area_attenuation = 1.35
	warm_deck_area.area_normalize_energy = true
	warm_deck_area.light_volumetric_fog_energy = 0.0
	warm_deck_area.light_cull_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	warm_deck_area.shadow_enabled = false
	_apply_light_distance_fade(warm_deck_area, 48.0, 12.0)
	lr.add_child(warm_deck_area)
	_facility_lights.append({"light": warm_deck_area, "base": 2.0})

	# 4. Surgical Crimson (#ff2a2a) Caged Radiation Interlock Beacons (Airlock & North Wall)
	for b_cfg: Array in [
		["AirlockBeacon_S", Vector3(0.0, 3.24, -30.86)],
		["AirlockBeacon_N", Vector3(0.0, 3.36, -36.18)],
		["NorthReactorBeacon", Vector3(0.0, 9.55, Z_HALL_NORTH + 0.35)],
	]:
		var bname: String = str(b_cfg[0])
		var bp: Vector3 = b_cfg[1] as Vector3
		var is_airlock_b: bool = bname.begins_with("AirlockBeacon")
		if use_external_north_hallway and is_airlock_b:
			continue
		_add_mesh_cyl(lr, "%s_MountBase" % bname, 0.105, 0.055, bp + Vector3(0.0, 0.095, 0.0), _mat_doorframe_iron, Vector3.ZERO, 14)
		_add_mesh_cyl(lr, "%s_Globe" % bname, 0.072, 0.15, bp, _mat_beacon_red, Vector3.ZERO, 14)
		_add_mesh_cyl(lr, "%s_Cap" % bname, 0.088, 0.028, bp - Vector3(0.0, 0.085, 0.0), _mat_doorframe_iron, Vector3.ZERO, 14)
		for wi: int in range(4):
			var wa: float = TAU * float(wi) / 4.0 + PI * 0.25
			_add_mesh_cyl(lr, "%s_Cage_%d" % [bname, wi], 0.006, 0.17, bp + Vector3(cos(wa) * 0.084, 0.0, sin(wa) * 0.084), _mat_doorframe_iron, Vector3.ZERO, 6)
		var bl: OmniLight3D = OmniLight3D.new()
		bl.name = "%s_Light" % bname
		bl.position = bp
		bl.light_color = Sector84Types.COLOR_ALARM_RED
		bl.light_energy = 1.85 if is_airlock_b else 3.2
		bl.omni_range = 4.2 if is_airlock_b else 5.4
		bl.omni_attenuation = 2.1 if is_airlock_b else 2.0
		bl.shadow_enabled = false
		bl.light_volumetric_fog_energy = 0.85
		if is_airlock_b:
			_apply_light_distance_fade(bl, 32.0, 10.0)
		else:
			_apply_light_distance_fade(bl, 48.0, 12.0)
		lr.add_child(bl)
		_beacon_lights.append(bl)


static func _build_godray_frustum_mesh(
	rx0: float,
	ry0: float,
	rx1: float,
	ry1: float,
	length: float,
	segs: int = 24
) -> ArrayMesh:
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

		var cross_test: Vector3 = (p10 - p00).cross(p11 - p00)
		if cross_test.dot(ref_n) > 0.0:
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


func _flush_batched_hex_bolts() -> void:
	_spawn_mm_cyls(self, "ReactorIronHexBoltsMM", 0.022, 0.028, _bolt_xf, _mat_cast_iron, 6, false)
	_spawn_mm_cyls(self, "ReactorBrassHexBoltsMM", 0.018, 0.026, _brass_bolt_xf, _mat_brass, 6, false)
	_bolt_count = _bolt_xf.size() + _brass_bolt_xf.size() + _dynamic_bolt_count


func _add_mesh_torus(
	parent: Node3D,
	node_name: String,
	inner_r: float,
	outer_r: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	rings: int = 24,
	ring_segs: int = 10
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = inner_r
	tm.outer_radius = outer_r
	tm.rings = rings
	tm.ring_segments = ring_segs
	mi.mesh = tm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_textured_quad(
	parent: Node3D,
	q_name: String,
	sz: Vector2,
	pos: Vector3,
	rot_deg: Vector3,
	tex: ImageTexture,
	emit_col: Color,
	emit_energy: float
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = q_name
	var qm: QuadMesh = QuadMesh.new()
	qm.size = sz
	mi.mesh = qm
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_texture = tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.roughness = 0.30
	m.emission_enabled = true
	m.emission_texture = tex
	m.emission = emit_col
	m.emission_energy_multiplier = emit_energy
	mi.material_override = m
	_owned_quad_mats.append(m)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _build_swept_tube_mesh(pts: Array[Vector3], radius: float, sides: int = 8, closed_end: bool = false) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if pts.size() < 2:
		return st.commit()

	var rings: Array[Array] = []
	var prev_n: Vector3 = Vector3.ZERO
	var total_len: float = 0.0
	var cum_len: Array[float] = [0.0]
	for idx: int in range(1, pts.size()):
		total_len += pts[idx].distance_to(pts[idx - 1])
		cum_len.append(total_len)
	if total_len < 0.0001:
		total_len = 1.0

	for i: int in range(pts.size()):
		var t: Vector3
		if i == 0:
			t = (pts[1] - pts[0]).normalized()
		elif i == pts.size() - 1:
			t = (pts[i] - pts[i - 1]).normalized()
		else:
			var t_sum: Vector3 = (pts[i] - pts[i - 1]).normalized() + (pts[i + 1] - pts[i]).normalized()
			t = t_sum.normalized() if t_sum.length_squared() > 0.0001 else (pts[i + 1] - pts[i]).normalized()
		if t.length_squared() < 0.0001:
			t = Vector3.UP

		var n: Vector3
		if prev_n.length_squared() < 0.0001:
			var up_ref: Vector3 = Vector3.UP if absf(t.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
			n = t.cross(up_ref).normalized()
		else:
			n = prev_n - t * prev_n.dot(t)
			if n.length_squared() < 0.0001:
				var up_ref: Vector3 = Vector3.UP if absf(t.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
				n = t.cross(up_ref).normalized()
			else:
				n = n.normalized()
		prev_n = n
		var b: Vector3 = t.cross(n).normalized()

		var ring: Array[Vector3] = []
		for s: int in range(sides):
			var ang: float = TAU * float(s) / float(sides)
			ring.append(pts[i] + (n * cos(ang) + b * sin(ang)) * radius)
		rings.append(ring)

	for i: int in range(rings.size() - 1):
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		var v0: float = cum_len[i] / total_len
		var v1: float = cum_len[i + 1] / total_len
		for s: int in range(sides):
			var sn: int = (s + 1) % sides
			var u0: float = float(s) / float(sides)
			var u1: float = float(s + 1) / float(sides)
			var p00: Vector3 = r0[s] as Vector3
			var p01: Vector3 = r0[sn] as Vector3
			var p10: Vector3 = r1[s] as Vector3
			var p11: Vector3 = r1[sn] as Vector3

			st.set_uv(Vector2(u0, v0))
			st.add_vertex(p00)
			st.set_uv(Vector2(u1, v0))
			st.add_vertex(p01)
			st.set_uv(Vector2(u1, v1))
			st.add_vertex(p11)

			st.set_uv(Vector2(u0, v0))
			st.add_vertex(p00)
			st.set_uv(Vector2(u1, v1))
			st.add_vertex(p11)
			st.set_uv(Vector2(u0, v1))
			st.add_vertex(p10)

	if closed_end and rings.size() >= 2:
		var c0: Vector3 = pts[0]
		var first_r: Array = rings[0]
		for s: int in range(sides):
			var sn: int = (s + 1) % sides
			st.set_uv(Vector2(0.5, 0.5))
			st.add_vertex(c0)
			st.set_uv(Vector2(0.0, 0.0))
			st.add_vertex(first_r[sn] as Vector3)
			st.set_uv(Vector2(1.0, 0.0))
			st.add_vertex(first_r[s] as Vector3)

		var c1: Vector3 = pts[pts.size() - 1]
		var last_r: Array = rings[rings.size() - 1]
		for s: int in range(sides):
			var sn: int = (s + 1) % sides
			st.set_uv(Vector2(0.5, 0.5))
			st.add_vertex(c1)
			st.set_uv(Vector2(1.0, 0.0))
			st.add_vertex(last_r[s] as Vector3)
			st.set_uv(Vector2(0.0, 0.0))
			st.add_vertex(last_r[sn] as Vector3)

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _make_dp_dial_texture(needle_norm: float, red_zone_from: float = 0.72) -> ImageTexture:
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color("#09190e"))
	var cx: float = float(sz) * 0.5
	var cy: float = float(sz) * 0.62

	# Outer curved arc + hazard band
	for deg_i: int in range(-62, 63, 1):
		var a: float = deg_to_rad(float(deg_i) - 90.0)
		var norm_t: float = float(deg_i + 62) / 124.0
		var col: Color = Color("#ff3a2a") if norm_t >= red_zone_from else Color("#33ff66")
		for r: int in range(38, 43):
			var px: int = clampi(int(round(cx + cos(a) * float(r))), 0, sz - 1)
			var py: int = clampi(int(round(cy + sin(a) * float(r))), 0, sz - 1)
			img.set_pixel(px, py, col)

	# Radial ticks
	for ti: int in range(9):
		var ft: float = float(ti) / 8.0
		var a: float = deg_to_rad(lerpf(-60.0, 60.0, ft) - 90.0)
		var col: Color = Color("#ff4030") if ft >= red_zone_from else Color("#b8f5c4")
		for r: int in range(28, 39):
			var px: int = clampi(int(round(cx + cos(a) * float(r))), 0, sz - 1)
			var py: int = clampi(int(round(cy + sin(a) * float(r))), 0, sz - 1)
			img.set_pixel(px, py, col)

	# Needle
	var na: float = deg_to_rad(lerpf(-58.0, 58.0, clampf(needle_norm, 0.0, 1.0)) - 90.0)
	for r: int in range(4, 37):
		var px: int = clampi(int(round(cx + cos(na) * float(r))), 0, sz - 1)
		var py: int = clampi(int(round(cy + sin(na) * float(r))), 0, sz - 1)
		img.set_pixel(px, py, Color("#ffb000"))
		img.set_pixel(clampi(px + 1, 0, sz - 1), py, Color("#ffb000"))

	# Pivot dot & phosphor frame
	for dy: int in range(-4, 5):
		for dx: int in range(-4, 5):
			if dx * dx + dy * dy <= 16:
				img.set_pixel(clampi(int(cx) + dx, 0, sz - 1), clampi(int(cy) + dy, 0, sz - 1), Color("#ffb000"))
	for y: int in range(sz):
		for x: int in range(sz):
			if x < 4 or x >= sz - 4 or y < 4 or y >= sz - 4:
				img.set_pixel(x, y, Color("#15341f"))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _make_clock_dial_texture() -> ImageTexture:
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color("#dcd3b6"))
	var cx: float = float(sz) * 0.5
	var cy: float = float(sz) * 0.5
	for y: int in range(sz):
		for x: int in range(sz):
			var d: float = Vector2(float(x) - cx, float(y) - cy).length()
			if d > 59.0:
				img.set_pixel(x, y, Color("#1d211e"))
			elif d > 55.0:
				img.set_pixel(x, y, Color("#3a352c"))
	for hi: int in range(12):
		var a: float = TAU * float(hi) / 12.0 - PI * 0.5
		for r: int in range(44, 53):
			var px: int = clampi(int(round(cx + cos(a) * float(r))), 0, sz - 1)
			var py: int = clampi(int(round(cy + sin(a) * float(r))), 0, sz - 1)
			img.set_pixel(px, py, Color("#141414"))
			img.set_pixel(clampi(px + 1, 0, sz - 1), py, Color("#141414"))
	# 01:24 AM shift hands
	for r: int in range(0, 29):
		var ah: float = deg_to_rad(42.0 - 90.0)
		img.set_pixel(clampi(int(round(cx + cos(ah) * float(r))), 0, sz - 1), clampi(int(round(cy + sin(ah) * float(r))), 0, sz - 1), Color("#141414"))
	for r: int in range(0, 44):
		var am: float = deg_to_rad(144.0 - 90.0)
		img.set_pixel(clampi(int(round(cx + cos(am) * float(r))), 0, sz - 1), clampi(int(round(cy + sin(am) * float(r))), 0, sz - 1), Color("#141414"))
	for r: int in range(0, 46):
		var asec: float = deg_to_rad(235.0 - 90.0)
		img.set_pixel(clampi(int(round(cx + cos(asec) * float(r))), 0, sz - 1), clampi(int(round(cy + sin(asec) * float(r))), 0, sz - 1), Color("#a8241d"))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _make_crt_elena_texture() -> ImageTexture:
	var w: int = 128
	var h: int = 96
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y: int in range(h):
		var scan: float = 0.85 if (y % 2) == 0 else 1.0
		for x: int in range(w):
			img.set_pixel(x, y, Color(0.02 * scan, 0.08 * scan, 0.04 * scan, 1.0))
	# Phosphor core circle + channel grid + RZM crosshair
	var cx: float = float(w) * 0.42
	var cy: float = float(h) * 0.52
	for gy: int in range(-5, 6):
		for gx: int in range(-5, 6):
			if gx * gx + gy * gy <= 28:
				var px: int = int(cx) + gx * 5
				var py: int = int(cy) + gy * 5
				var c: Color = Color("#ffb000") if (gx == 1 and gy == -1) else Color("#33ff66")
				for dy: int in range(-1, 2):
					for dx: int in range(-1, 2):
						img.set_pixel(clampi(px + dx, 0, w - 1), clampi(py + dy, 0, h - 1), c)
	# Right-hand telemetry bar graph
	for bi: int in range(5):
		var bx: int = 88
		var by: int = 16 + bi * 14
		var bar_w: int = 24 - bi * 3
		for dx: int in range(bar_w):
			for dy: int in range(6):
				var bc: Color = Color("#ff2a2a") if bi == 2 else Color("#33ff66")
				img.set_pixel(clampi(bx + dx, 0, w - 1), clampi(by + dy, 0, h - 1), bc)
	# Border frame
	for x: int in range(w):
		img.set_pixel(x, 4, Color("#33ff66"))
		img.set_pixel(x, h - 5, Color("#33ff66"))
	for y: int in range(4, h - 4):
		img.set_pixel(4, y, Color("#33ff66"))
		img.set_pixel(w - 5, y, Color("#33ff66"))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex
