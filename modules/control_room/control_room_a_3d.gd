@tool
class_name ControlRoomA3D
extends Node3D

## Floor 2 Control Room A ("БЩУ-4", Y = +10.00 m) off Sector84Elevator3D & Sector84Stairwell3D.
## Huge 29.0m x 20.8m x 6.40m Brutalist Concrete Control Cathedral with:
##   - Security Entry Vestibule (X = -1.60..+2.20, Z = -42.50..-37.50) aligned 1:1 to Elevator & Stairwell
##   - Poly Haven 2K interior_tiles floor, brushed_concrete_04 brutalist walls/arches, wooden_panels,
##     painted_concrete_02 dado, box_profile_metal_sheet acoustic baffles & bshu_tired_enamel metal
##   - 10 Monumental 6.40m Ribbed Concrete Arch Pilasters + Overhead 2-Ton Yellow Maintenance Gantry Crane
##   - Recessed Subfloor Cable & Drainage Trenches with MultiMesh open steel bar-grating
##   - Walkable Elevated East & South Observation Mezzanine (+3.45m -> Y=13.45m) w/ 2 steel staircases
##   - Preserved Working 8-Monitor Live 3D CCTV Surveillance Wall (North Wall Z = -51.35)
##   - Clean Reserved Architectural Floor Bays (Bay 01 Control Arc, Bay 02 Mimic Wall, Bay 03 Inspector Desk)
##     with subfloor conduit stub-up manifolds — explicitly NO control panels built yet
##   - Lived-in South Shift Briefing & Break Lounge (oak table, samovar, tufted sofa, plants, wall telemetry)
##   - 100% Static GDScript typing, analytical Jolt proxies (trimesh=0), zero-leak _exit_tree()

const FLOOR_Y: float = 10.00
const VEST_X_MIN: float = -1.60
const VEST_X_MAX: float = 2.20
const VEST_Z_MIN: float = -42.50
const VEST_Z_MAX: float = -37.50
const VEST_HEIGHT: float = 3.40

const PORTAL_Z_MIN: float = -40.62
const PORTAL_Z_MAX: float = -39.38
const PORTAL_Z_CENTER: float = -40.00
const PORTAL_WIDTH: float = 1.24
const PORTAL_HEIGHT: float = 2.38

const HALL_X_MIN: float = -30.60
const HALL_X_MAX: float = -1.60
const HALL_Z_MIN: float = -52.00
const HALL_Z_MAX: float = -31.20
const HALL_HEIGHT: float = 6.40
const MEZZ_Y_OFFSET: float = 3.45
const MEZZ_WIDTH: float = 2.20

const PATH_ARCH_RIB_GLB: String = "res://assets/models/control_room/bshu_monumental_arch_rib.glb"
const PATH_GANTRY_CRANE_GLB: String = "res://assets/models/control_room/bshu_gantry_crane_and_hoist.glb"
const PATH_BRIEFING_TABLE_GLB: String = "res://assets/models/control_room/bshu_shift_briefing_table.glb"
const PATH_LOUNGE_SOFA_GLB: String = "res://assets/models/control_room/bshu_soviet_lounge_sofa.glb"
const PATH_FIDDLE_PLANTER_GLB: String = "res://assets/models/control_room/bshu_organic_fiddle_fig_planter.glb"
const PATH_TELEMETRY_BOARD_GLB: String = "res://assets/models/control_room/bshu_wall_telemetry_clock_board.glb"
const PATH_CONDUIT_STUB_GLB: String = "res://assets/models/control_room/bshu_reserved_bay_conduit_stub.glb"

const PATH_CCTV_BAY_GLB: String = "res://assets/models/control_room/bshu_cctv_monitor_bay.glb"
const PATH_CHART_CABINET_GLB: String = "res://assets/models/control_room/bshu_chart_recorder_cabinet.glb"
const PATH_LAMP_BAFFLE_GLB: String = "res://assets/models/control_room/bshu_overhead_lamp_baffle.glb"
const PATH_ARCHWAY_FRAME_GLB: String = "res://assets/models/control_room/bshu_armored_archway_frame.glb"
const PATH_OVERHEAD_TRAY_GLB: String = "res://assets/models/control_room/bshu_overhead_cable_tray.glb"
const PATH_FLOOR_DUCT_GLB: String = "res://assets/models/control_room/bshu_floor_cable_duct_plate.glb"

const PATH_DRAPED_CHAIR_GLB: String = "res://assets/models/server_room/komrad_draped_operator_jacket_chair.glb"
const PATH_SERVICE_CART_GLB: String = "res://assets/models/server_room/komrad_oscilloscope_service_cart.glb"
const PATH_CABLE_PILE_GLB: String = "res://assets/models/server_room/komrad_organic_cable_bundle_pile.glb"
const PATH_FERN_GLB: String = "res://assets/models/server_room/komrad_organic_potted_fern.glb"
const PATH_RUBBER_PLANT_GLB: String = "res://assets/models/server_room/komrad_organic_rubber_plant.glb"

const PATH_RADIATOR_GLB: String = "res://assets/models/lobby/lobby_wall_radiator.glb"
const PATH_COAT_RACK_GLB: String = "res://assets/models/lobby/lobby_coat_rack_stand.glb"
const PATH_TRASH_BIN_GLB: String = "res://assets/models/lobby/lobby_pedestal_trash_bin.glb"

const PATH_CLOCK_GLB: String = "res://assets/models/shared/soviet_analog_wall_clock.glb"
const PATH_LSP_LAMP_GLB: String = "res://assets/models/shared/soviet_lsp_fluorescent_lamp.glb"
const PATH_CAGE_LAMP_GLB: String = "res://assets/models/shared/soviet_bulkhead_cage_lamp.glb"
const PATH_DP6_CABINET_GLB: String = "res://assets/models/shared/soviet_dp6_dosimeter_cabinet.glb"
const PATH_TASH_PHONE_GLB: String = "res://assets/models/shared/soviet_tash1319_wall_phone.glb"
const PATH_APTECHKA_GLB: String = "res://assets/models/shared/soviet_first_aid_aptechka.glb"
const PATH_MAINT_BOARD_GLB: String = "res://assets/models/shared/soviet_maintenance_schedule_board.glb"
const PATH_RAD_BOARD_GLB: String = "res://assets/models/shared/soviet_radiation_safety_board.glb"
const PATH_FIRE_STATION_GLB: String = "res://assets/models/shared/soviet_fire_station_kit.glb"
const PATH_PK4_HYDRANT_GLB: String = "res://assets/models/shared/soviet_fire_hydrant_pk4.glb"
const PATH_SHO4_BREAKER_GLB: String = "res://assets/models/shared/soviet_breaker_cabinet_sho4.glb"

const PATH_CCTV_SHADER: String = "res://modules/control_room/cctv_crt_monitor.gdshader"
const PATH_TIRED_ENAMEL_SHADER: String = "res://modules/control_room/bshu_tired_enamel.gdshader"
const PATH_TILED_FLOOR_SHADER: String = "res://modules/control_room/shaders/bshu_tiled_control_floor.gdshader"
const PATH_BRUTALIST_WALL_SHADER: String = "res://modules/control_room/shaders/bshu_brutalist_concrete_wall.gdshader"
const PATH_LEAF_SHADER: String = "res://modules/lobby/shaders/lobby_botanical_leaf.gdshader"

# Poly Haven 1K/2K CC0 PBR maps (strictly nor_gl + arm ORM)
const PATH_TILES_DIFF: String = "res://assets/materials/polyhaven/interior_tiles/interior_tiles_diff_2k.png"
const PATH_TILES_NOR: String = "res://assets/materials/polyhaven/interior_tiles/interior_tiles_nor_gl_2k.png"
const PATH_TILES_ARM: String = "res://assets/materials/polyhaven/interior_tiles/interior_tiles_arm_2k.png"

const PATH_BRUSHED_CONC_DIFF: String = "res://assets/materials/polyhaven/brushed_concrete_04/brushed_concrete_04_diff_2k.png"
const PATH_BRUSHED_CONC_NOR: String = "res://assets/materials/polyhaven/brushed_concrete_04/brushed_concrete_04_nor_gl_2k.png"
const PATH_BRUSHED_CONC_ARM: String = "res://assets/materials/polyhaven/brushed_concrete_04/brushed_concrete_04_arm_2k.png"

const PATH_WOOD_PANELS_DIFF: String = "res://assets/materials/polyhaven/wooden_panels/wooden_panels_diff_1k.png"
const PATH_WOOD_PANELS_NOR: String = "res://assets/materials/polyhaven/wooden_panels/wooden_panels_nor_gl_1k.png"
const PATH_WOOD_PANELS_ARM: String = "res://assets/materials/polyhaven/wooden_panels/wooden_panels_arm_1k.png"

const PATH_DADO_DIFF: String = "res://assets/materials/polyhaven/painted_concrete_02/painted_concrete_02_diff_2k.png"
const PATH_DADO_NOR: String = "res://assets/materials/polyhaven/painted_concrete_02/painted_concrete_02_nor_gl_2k.png"
const PATH_DADO_ARM: String = "res://assets/materials/polyhaven/painted_concrete_02/painted_concrete_02_arm_2k.png"

const PATH_BOX_METAL_DIFF: String = "res://assets/materials/polyhaven/box_profile_metal_sheet/box_profile_metal_sheet_diff_1k.png"
const PATH_BOX_METAL_NOR: String = "res://assets/materials/polyhaven/box_profile_metal_sheet/box_profile_metal_sheet_nor_gl_1k.png"
const PATH_BOX_METAL_ARM: String = "res://assets/materials/polyhaven/box_profile_metal_sheet/box_profile_metal_sheet_arm_1k.png"

const PATH_GRID_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_grid/rusty_metal_grid_diff_1k.png"
const PATH_GRID_NOR: String = "res://assets/materials/polyhaven/rusty_metal_grid/rusty_metal_grid_nor_gl_1k.png"
const PATH_GRID_ARM: String = "res://assets/materials/polyhaven/rusty_metal_grid/rusty_metal_grid_arm_1k.png"

const PATH_METAL_PLATE_DIFF: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_diff_2k.png"
const PATH_METAL_PLATE_NOR: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_nor_gl_2k.png"
const PATH_METAL_PLATE_ARM: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_arm_2k.png"

const PATH_METAL02_NOR: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_METAL02_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"

const PATH_WALNUT_DIFF: String = "res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_diff_2k.png"
const PATH_WALNUT_NOR: String = "res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_nor_gl_2k.png"
const PATH_WALNUT_ARM: String = "res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_arm_2k.png"

const PATH_LEATHER_DIFF: String = "res://assets/materials/polyhaven/brown_leather/brown_leather_diff_1k.png"
const PATH_LEATHER_NOR: String = "res://assets/materials/polyhaven/brown_leather/brown_leather_nor_gl_1k.png"
const PATH_LEATHER_ARM: String = "res://assets/materials/polyhaven/brown_leather/brown_leather_arm_1k.png"

const PATH_TERRAZZO_DIFF: String = "res://assets/materials/polyhaven/terrazzo_tiles/terrazzo_tiles_diff_2k.png"
const PATH_TERRAZZO_NOR: String = "res://assets/materials/polyhaven/terrazzo_tiles/terrazzo_tiles_nor_gl_2k.png"
const PATH_TERRAZZO_ARM: String = "res://assets/materials/polyhaven/terrazzo_tiles/terrazzo_tiles_arm_2k.png"

const PATH_WOOL_DIFF: String = "res://assets/materials/polyhaven/poly_wool_herringbone/poly_wool_herringbone_diff_1k.png"
const PATH_WOOL_NOR: String = "res://assets/materials/polyhaven/poly_wool_herringbone/poly_wool_herringbone_nor_gl_1k.png"
const PATH_WOOL_ARM: String = "res://assets/materials/polyhaven/poly_wool_herringbone/poly_wool_herringbone_arm_1k.png"

const PATH_SOIL_DIFF: String = "res://assets/materials/polyhaven/park_dirt/park_dirt_diff_1k.png"
const PATH_SOIL_NOR: String = "res://assets/materials/polyhaven/park_dirt/park_dirt_nor_gl_1k.png"
const PATH_SOIL_ARM: String = "res://assets/materials/polyhaven/park_dirt/park_dirt_arm_1k.png"

const PATH_PLASTER_DIFF: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_diff_2k.png"
const PATH_PLASTER_NOR: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_nor_gl_2k.png"
const PATH_PLASTER_ARM: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_arm_2k.png"

const PATH_CORR_STRIPE_MAT: String = "res://modules/turbine_hall/materials/corridor_stripe_ochre.tres"
const PATH_GLASS_MAT: String = "res://modules/turbine_hall/materials/door_armored_glass.tres"

const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_DUST_MOTE_SHADER: String = "res://modules/turbine_hall/shaders/dust_mote_soft.gdshader"
const PATH_AUDIO_HUM: String = "res://assets/audio/reactor/server_rack_hum_loop.wav"
const PATH_AUDIO_RELAY: String = "res://assets/audio/reactor/mainframe_drone_loop.wav"
const PATH_AUDIO_BALLAST: String = "res://assets/audio/reactor_hall/corridor_fluorescent_hum_50hz_loop.wav"
const PATH_AUDIO_SUBFLOOR: String = "res://assets/audio/turbine_hall/k500_turbine_roar_50hz_loop.wav"
const PATH_AUDIO_GEIGER: String = "res://assets/audio/reactor_hall/dosimeter_geiger_idle_loop.wav"

var _mat_floor: Material
var _mat_wall: Material
var _mat_wall_uv: Material
var _mat_ceiling: Material
var _mat_rib: Material
var _mat_rib_cad: Material
var _mat_dado: Material
var _mat_stripe: Material
var _mat_acoustic_wall: Material
var _mat_grate: Material
var _mat_wood_panels: Material
var _mat_wood_walnut: Material
var _mat_vinyl_brown: Material
var _mat_terrazzo: Material
var _mat_wool_cloth: Material
var _mat_soil: Material
var _mat_plant_foliage: Material

var _mat_cast_iron: Material
var _mat_forged_steel: Material
var _mat_olive: Material
var _mat_bakelite: Material
var _mat_brass: Material
var _mat_stainless: Material
var _mat_plaque: Material
var _mat_chevron: Material
var _mat_glass: Material

var _mat_copper: StandardMaterial3D
var _mat_ceramic: StandardMaterial3D
var _mat_cable: StandardMaterial3D
var _mat_alarm_red: StandardMaterial3D
var _mat_aged_paper: StandardMaterial3D
var _mat_trench_bed: StandardMaterial3D
var _mat_rubber_ramp: StandardMaterial3D
var _mat_led_green: StandardMaterial3D
var _mat_led_amber: StandardMaterial3D
var _mat_led_red: StandardMaterial3D
var _mat_cable_trace_green: StandardMaterial3D
var _mat_cable_trace_amber: StandardMaterial3D
var _mat_lamp_bulb: StandardMaterial3D
var _mat_plaque_pad: StandardMaterial3D
var _mat_clear_bay_glass: StandardMaterial3D
var _mat_safety_chart: StandardMaterial3D

var _eng_font: Font
var _cyr_font: SystemFont

var _cctv_entries: Array[Dictionary] = []
var _cctv_materials: Array[ShaderMaterial] = []
var _cctv_shader: Shader
var _cctv_prime_idx: int = 0
var _cctv_rr_idx: int = 0
var _cctv_rr_acc: float = 0.0
var _last_sent_capture_zones: PackedStringArray = PackedStringArray()
var _facility_scene_root: Node = null

var _owned_materials: Array[Material] = []
var _owned_enamel_mats: Array[ShaderMaterial] = []
var _owned_textures: Array[Texture2D] = []
var _owned_fog_mats: Array[ShaderMaterial] = []
var _vfx_emitters: Array[GPUParticles3D] = []
var _all_decals: Array[Decal] = []
var _decal_textures: Array[Texture2D] = []
var _control_occluders: Array[OccluderInstance3D] = []
var _dust_material: ShaderMaterial
var _facility_lights: Array[Dictionary] = []
var _flicker_light: Light3D
var _flicker_base_energy: float = 0.0
var _klaxon_rotor: Node3D
var _klaxon_spots: Array[SpotLight3D] = []
var _klaxon_core_omni: OmniLight3D
var _audio_players: Array[AudioStreamPlayer3D] = []
var _proxy_count: int = 0
var _static_body: StaticBody3D
var _anim_time: float = 0.0


func _ready() -> void:
	_rebuild_control_room()


func _exit_tree() -> void:
	for ap: AudioStreamPlayer3D in _audio_players:
		if is_instance_valid(ap):
			ap.stop()
			ap.stream = null
	_audio_players.clear()

	for ce: Dictionary in _cctv_entries:
		var vp: SubViewport = ce.get("vp") as SubViewport
		if is_instance_valid(vp):
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for sm: ShaderMaterial in _cctv_materials:
		if sm != null:
			sm.set_shader_parameter("cctv_tex", null)
	_cctv_materials.clear()
	_cctv_entries.clear()

	for gp: GPUParticles3D in _vfx_emitters:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.process_material = null
			gp.draw_pass_1 = null
	_vfx_emitters.clear()
	_dust_material = null

	for fm: ShaderMaterial in _owned_fog_mats:
		if fm != null:
			fm.set_shader_parameter("noise_tex", null)
	_owned_fog_mats.clear()

	for d: Decal in _all_decals:
		if is_instance_valid(d):
			d.texture_albedo = null
			d.texture_orm = null
			d.texture_normal = null
	_all_decals.clear()
	_decal_textures.clear()

	for occ: OccluderInstance3D in _control_occluders:
		if is_instance_valid(occ):
			occ.occluder = null
	_control_occluders.clear()

	_flicker_light = null
	_klaxon_rotor = null
	_klaxon_spots.clear()
	_klaxon_core_omni = null
	_facility_lights.clear()

	for om: Material in _owned_materials:
		if om is StandardMaterial3D:
			var sm3: StandardMaterial3D = om as StandardMaterial3D
			sm3.albedo_texture = null
			sm3.normal_texture = null
			sm3.roughness_texture = null
			sm3.ao_texture = null
		elif om is ShaderMaterial:
			var shm: ShaderMaterial = om as ShaderMaterial
			shm.set_shader_parameter("albedo_tex", null)
			shm.set_shader_parameter("normal_tex", null)
			shm.set_shader_parameter("arm_tex", null)
	_owned_materials.clear()

	for em: ShaderMaterial in _owned_enamel_mats:
		if em != null:
			em.set_shader_parameter("albedo_tex", null)
			em.set_shader_parameter("normal_tex", null)
			em.set_shader_parameter("arm_tex", null)
	_owned_enamel_mats.clear()
	_owned_textures.clear()

	if is_instance_valid(_facility_scene_root) and _facility_scene_root.has_method("set_cctv_capture_zones"):
		_facility_scene_root.call("set_cctv_capture_zones", PackedStringArray())
	_last_sent_capture_zones = PackedStringArray()
	_facility_scene_root = null
	Sector84MeshBatcher.cleanup_batches(self)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	if not is_visible_in_tree():
		return
	_anim_time += delta

	for ce: Dictionary in _cctv_entries:
		var sm: ShaderMaterial = ce.get("mat") as ShaderMaterial
		if sm != null:
			sm.set_shader_parameter("time_sec", _anim_time)

	var active_cam: Camera3D = get_viewport().get_camera_3d()
	var on_floor2: bool = active_cam != null and active_cam.global_position.y >= 8.0 and active_cam.global_position.y <= 16.8

	var capture_zones: PackedStringArray = PackedStringArray()
	if _cctv_prime_idx < _cctv_entries.size():
		var p_entry: Dictionary = _cctv_entries[_cctv_prime_idx]
		var pvp: SubViewport = p_entry.get("vp") as SubViewport
		if is_instance_valid(pvp):
			pvp.render_target_update_mode = SubViewport.UPDATE_ONCE
			capture_zones = p_entry.get("zones", PackedStringArray()) as PackedStringArray
		_cctv_prime_idx += 1
	elif on_floor2 and not _cctv_entries.is_empty():
		_cctv_rr_acc += delta
		if _cctv_rr_acc >= 0.25:
			_cctv_rr_acc = 0.0
			var r_entry: Dictionary = _cctv_entries[_cctv_rr_idx % _cctv_entries.size()]
			var rvp: SubViewport = r_entry.get("vp") as SubViewport
			var rosd: _CCTVOSDOverlay = r_entry.get("osd") as _CCTVOSDOverlay
			if is_instance_valid(rosd):
				rosd.set_sim_time(_anim_time)
			if is_instance_valid(rvp):
				rvp.render_target_update_mode = SubViewport.UPDATE_ONCE
				capture_zones = r_entry.get("zones", PackedStringArray()) as PackedStringArray
			_cctv_rr_idx = (_cctv_rr_idx + 1) % _cctv_entries.size()

	var fac_root: Node = _resolve_facility_scene_root()
	if is_instance_valid(fac_root) and capture_zones != _last_sent_capture_zones:
		_last_sent_capture_zones = capture_zones
		fac_root.call("set_cctv_capture_zones", capture_zones)

	if on_floor2:
		var fac_mw: float = GameState.facility_mw if is_instance_valid(GameState) else 30.0
		var fac_scale: float = 0.0 if fac_mw <= 0.5 else clampf(fac_mw / 30.0, 0.25, 1.0)
		for fl_item: Dictionary in _facility_lights:
			var lnode: Light3D = fl_item.get("light") as Light3D
			var base_e: float = float(fl_item.get("base", 1.0))
			if not is_instance_valid(lnode):
				continue
			if lnode == _flicker_light:
				if fac_mw <= 0.5:
					lnode.light_energy = 0.0
				else:
					var cycle: float = fmod(_anim_time, 7.2)
					var dip: float = 0.46 if (cycle > 5.8 and cycle < 6.08) else (0.72 if (cycle > 6.18 and cycle < 6.32) else 1.0)
					var ripple: float = 0.90 + 0.10 * sin(_anim_time * 31.0) * cos(_anim_time * 13.7)
					lnode.light_energy = base_e * fac_scale * dip * ripple
			else:
				lnode.light_energy = base_e * fac_scale

		if is_instance_valid(_klaxon_rotor):
			var alert_on: bool = false
			if is_instance_valid(GameState):
				alert_on = GameState.is_redline() or GameState.get_alert_level() >= Sector84Types.AlertLevel.REDLINE
			_klaxon_rotor.rotate_y(delta * (5.0 if alert_on else 0.45))
			var sp_e: float = 18.0 if alert_on else 0.0
			for ksp: SpotLight3D in _klaxon_spots:
				if is_instance_valid(ksp):
					ksp.visible = alert_on
					ksp.light_energy = sp_e
			if is_instance_valid(_klaxon_core_omni):
				_klaxon_core_omni.light_energy = (3.4 + 2.6 * sin(_anim_time * 6.5)) if alert_on else (0.95 + 0.35 * sin(_anim_time * 1.8))


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_cctv_count() -> int:
	return _cctv_entries.size()


func get_klaxon_spots() -> Array[SpotLight3D]:
	return _klaxon_spots


func _resolve_facility_scene_root() -> Node:
	if is_instance_valid(_facility_scene_root):
		return _facility_scene_root
	var cur: Node = get_parent()
	for _hop: int in range(6):
		if cur == null:
			break
		if cur.has_method("set_cctv_capture_zones"):
			_facility_scene_root = cur
			return _facility_scene_root
		cur = cur.get_parent()
	return null


func _rebuild_control_room() -> void:
	for ch: Node in get_children():
		ch.queue_free()

	_cctv_entries.clear()
	_cctv_materials.clear()
	_cctv_prime_idx = 0
	for om: Material in _owned_materials:
		if om is StandardMaterial3D:
			var sm3: StandardMaterial3D = om as StandardMaterial3D
			sm3.albedo_texture = null
			sm3.normal_texture = null
			sm3.roughness_texture = null
			sm3.ao_texture = null
		elif om is ShaderMaterial:
			var shm: ShaderMaterial = om as ShaderMaterial
			shm.set_shader_parameter("albedo_tex", null)
			shm.set_shader_parameter("normal_tex", null)
			shm.set_shader_parameter("arm_tex", null)
	_owned_materials.clear()
	for em: ShaderMaterial in _owned_enamel_mats:
		if em != null:
			em.set_shader_parameter("albedo_tex", null)
			em.set_shader_parameter("normal_tex", null)
			em.set_shader_parameter("arm_tex", null)
	_owned_enamel_mats.clear()
	_owned_textures.clear()
	if is_instance_valid(_facility_scene_root) and _facility_scene_root.has_method("set_cctv_capture_zones"):
		_facility_scene_root.call("set_cctv_capture_zones", PackedStringArray())
	_last_sent_capture_zones = PackedStringArray()
	_facility_scene_root = null
	for fm: ShaderMaterial in _owned_fog_mats:
		if fm != null:
			fm.set_shader_parameter("noise_tex", null)
	_owned_fog_mats.clear()
	for gp: GPUParticles3D in _vfx_emitters:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.process_material = null
			gp.draw_pass_1 = null
	_vfx_emitters.clear()
	_dust_material = null
	for d: Decal in _all_decals:
		if is_instance_valid(d):
			d.texture_albedo = null
			d.texture_orm = null
			d.texture_normal = null
	_all_decals.clear()
	_decal_textures.clear()
	for occ: OccluderInstance3D in _control_occluders:
		if is_instance_valid(occ):
			occ.occluder = null
	_control_occluders.clear()
	_flicker_light = null
	_klaxon_rotor = null
	_klaxon_spots.clear()
	_klaxon_core_omni = null
	_facility_lights.clear()
	_audio_players.clear()
	_proxy_count = 0

	_init_materials()

	_static_body = StaticBody3D.new()
	_static_body.name = "ControlRoomCollisionBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	_build_vestibule_and_shell()
	_build_recessed_trenches_and_reserved_bays()
	_build_architectural_arches_and_crane()
	_build_observation_mezzanine_and_stairs()
	_build_cctv_surveillance_wall()
	_build_organic_briefing_and_dressing()
	_build_control_occluders()
	_build_lighting_and_probe()
	_build_volumetrics_and_dust()
	_build_atmosphere_decals()
	_build_spatial_audio()

	var batch_excl: Array[Node] = []
	if is_instance_valid(_klaxon_rotor):
		batch_excl.append(_klaxon_rotor)
	Sector84MeshBatcher.batch_static_primitives(self, batch_excl, 20.0)
	Sector84MeshBatcher.batch_static_array_meshes(self, batch_excl, 20.0)


func _init_materials() -> void:
	_mat_olive = _make_tired_enamel_mat(
		"BShUTiredOlive",
		PATH_METAL_PLATE_DIFF,
		PATH_METAL_PLATE_NOR,
		PATH_METAL_PLATE_ARM,
		Color(0.155, 0.210, 0.178, 1.0),
		0.48,
		0.22,
		0.22,
		0.22,
		0.36
	)
	_mat_forged_steel = _make_tired_enamel_mat(
		"BShUTiredGunmetal",
		PATH_METAL_PLATE_DIFF,
		PATH_METAL02_NOR,
		PATH_METAL02_ARM,
		Color(0.205, 0.224, 0.230, 1.0),
		0.44,
		0.62,
		0.20,
		0.18,
		0.36
	)
	_mat_cast_iron = _make_tired_enamel_mat(
		"BShUTiredCharcoalIron",
		PATH_METAL_PLATE_DIFF,
		PATH_METAL02_NOR,
		PATH_METAL02_ARM,
		Color(0.112, 0.122, 0.125, 1.0),
		0.52,
		0.52,
		0.24,
		0.18,
		0.40
	)

	_mat_floor = _make_tiled_floor_mat()
	_mat_wall = _make_brutalist_wall_mat()
	_mat_wall_uv = _mat_wall
	_mat_ceiling = _make_pbr_mat("BShUCeilingConcrete", PATH_BRUSHED_CONC_DIFF, PATH_BRUSHED_CONC_NOR, PATH_BRUSHED_CONC_ARM, Color("#565c56"), Vector3(0.24, 0.24, 0.24), 0.88, 0.02, 0.55, true, true)
	_mat_rib = _make_pbr_mat("BShUArchRibConcrete", PATH_BRUSHED_CONC_DIFF, PATH_BRUSHED_CONC_NOR, PATH_BRUSHED_CONC_ARM, Color("#464d47"), Vector3(0.32, 0.32, 0.32), 0.84, 0.03, 0.65, true, true)
	_mat_rib_cad = _make_pbr_mat("BShUArchRibCAD", PATH_BRUSHED_CONC_DIFF, PATH_BRUSHED_CONC_NOR, PATH_BRUSHED_CONC_ARM, Color("#464d47"), Vector3(0.55, 0.55, 0.55), 0.84, 0.03, 0.65, false, false)
	_mat_dado = _make_pbr_mat("BShUDadoSage", PATH_DADO_DIFF, PATH_DADO_NOR, PATH_DADO_ARM, Color("#7fa38c"), Vector3(0.45, 0.45, 0.45), 0.72, 0.03, 0.55, true, true)
	_mat_acoustic_wall = _make_pbr_mat("BShUAcousticBaffle", PATH_BOX_METAL_DIFF, PATH_BOX_METAL_NOR, PATH_BOX_METAL_ARM, Color("#3a4842"), Vector3(0.55, 0.55, 0.55), 0.68, 0.32, 0.55, false, false)
	_mat_grate = _make_pbr_mat("BShUTrenchGrate", PATH_GRID_DIFF, PATH_GRID_NOR, PATH_GRID_ARM, Color("#4e565a"), Vector3(1.80, 1.80, 1.80), 0.46, 0.84, 0.72, false, false)
	_mat_wood_panels = _make_pbr_mat("BShUWoodPanels", PATH_WOOD_PANELS_DIFF, PATH_WOOD_PANELS_NOR, PATH_WOOD_PANELS_ARM, Color("#856342"), Vector3(0.85, 0.85, 0.85), 0.54, 0.02, 0.68, false, false)
	_mat_wood_walnut = _make_pbr_mat("BShUWalnut", PATH_WALNUT_DIFF, PATH_WALNUT_NOR, PATH_WALNUT_ARM, Color("#734a2d"), Vector3(1.10, 1.10, 1.10), 0.44, 0.03, 0.52, false, false)
	_mat_vinyl_brown = _make_pbr_mat("BShULoungeLeather", PATH_LEATHER_DIFF, PATH_LEATHER_NOR, PATH_LEATHER_ARM, Color("#5a3826"), Vector3(1.80, 1.80, 1.80), 0.56, 0.02, 0.64, false, false)
	_mat_terrazzo = _make_pbr_mat("BShUTerrazzo", PATH_TERRAZZO_DIFF, PATH_TERRAZZO_NOR, PATH_TERRAZZO_ARM, Color("#a69d8b"), Vector3(1.20, 1.20, 1.20), 0.46, 0.02, 0.52, false, false)
	_mat_wool_cloth = _make_pbr_mat("BShUWoolBlanket", PATH_WOOL_DIFF, PATH_WOOL_NOR, PATH_WOOL_ARM, Color("#7c2824"), Vector3(2.20, 2.20, 2.20), 0.88, 0.0, 0.62, false, false)
	_mat_soil = _make_pbr_mat("BShUPlanterSoil", PATH_SOIL_DIFF, PATH_SOIL_NOR, PATH_SOIL_ARM, Color("#56402e"), Vector3(1.60, 1.60, 1.60), 0.94, 0.0, 0.70, false, false)

	if ResourceLoader.exists(PATH_LEAF_SHADER):
		var lsh: Shader = load(PATH_LEAF_SHADER) as Shader
		var lmat: ShaderMaterial = ShaderMaterial.new()
		lmat.shader = lsh
		_owned_materials.append(lmat)
		_mat_plant_foliage = lmat
	else:
		_mat_plant_foliage = _make_std_mat("BShUFoliage", Color("#2a4d2c"), 0.02, 0.38)

	_mat_stripe = _load_mat(PATH_CORR_STRIPE_MAT, Color("#9e7830"))

	var chev_tex: ImageTexture = _make_tired_chevron_tex()
	_owned_textures.append(chev_tex)
	var chev_m: StandardMaterial3D = _make_std_mat("BShUTiredChevron", Color(1.0, 1.0, 1.0, 1.0), 0.14, 0.56)
	chev_m.albedo_texture = chev_tex
	if ResourceLoader.exists(PATH_METAL_PLATE_NOR):
		chev_m.normal_enabled = true
		chev_m.normal_scale = 0.22
		chev_m.normal_texture = load(PATH_METAL_PLATE_NOR) as Texture2D
	chev_m.uv1_triplanar = true
	chev_m.uv1_scale = Vector3(1.15, 1.15, 1.15)
	_mat_chevron = chev_m

	_mat_bakelite = _make_clean_trim_mat("BShUBakelite", Color(0.082, 0.082, 0.086, 1.0), 0.06, 0.34, 0.18, Vector3(2.2, 2.2, 2.2), false)
	_mat_brass = _make_clean_trim_mat("BShUBrassAged", Color(0.58, 0.45, 0.19, 1.0), 0.85, 0.38, 0.34, Vector3(1.6, 1.6, 1.6), false)
	_mat_stainless = _make_clean_trim_mat("BShUStainlessBrushed", Color(0.48, 0.51, 0.53, 1.0), 0.84, 0.34, 0.28, Vector3(1.6, 1.6, 1.6), false)
	_mat_plaque = _make_clean_trim_mat("BShUPlaqueMatte", Color(0.105, 0.125, 0.116, 1.0), 0.12, 0.88, 0.28, Vector3(1.6, 1.6, 1.6), true)
	_mat_glass = _load_mat(PATH_GLASS_MAT, Color("#60857a"))

	_mat_copper = _make_std_mat("BShUCopperBus", Color("#b85d2d"), 0.90, 0.28)
	_mat_ceramic = _make_std_mat("BShUCeramic", Color("#d8d0bc"), 0.05, 0.34)
	_mat_cable = _make_std_mat("BShUCableJacket", Color("#111315"), 0.08, 0.70)
	_mat_alarm_red = _make_std_mat("BShUAlarmRed", Color("#a21a16"), 0.20, 0.36)
	_mat_aged_paper = _make_std_mat("BShUAgedPaper", Color("#e6dec3"), 0.0, 0.86)
	_mat_trench_bed = _make_std_mat("BShUTrenchBed", Color("#111613"), 0.16, 0.68)
	_mat_rubber_ramp = _make_std_mat("BShUCableRamp", Color("#181b1a"), 0.06, 0.82)
	_mat_plaque_pad = _make_std_mat("BShUPlaquePad", Color("#141816"), 0.30, 0.62)

	_mat_led_green = StandardMaterial3D.new()
	_mat_led_green.albedo_color = Color("#26cc55")
	_mat_led_green.emission_enabled = true
	_mat_led_green.emission = Color("#33ff66")
	_mat_led_green.emission_energy_multiplier = 2.0
	_owned_materials.append(_mat_led_green)

	_mat_led_amber = StandardMaterial3D.new()
	_mat_led_amber.albedo_color = Color("#cc8814")
	_mat_led_amber.emission_enabled = true
	_mat_led_amber.emission = Color("#ffb000")
	_mat_led_amber.emission_energy_multiplier = 1.9
	_owned_materials.append(_mat_led_amber)

	_mat_led_red = StandardMaterial3D.new()
	_mat_led_red.albedo_color = Color("#cc1a1a")
	_mat_led_red.emission_enabled = true
	_mat_led_red.emission = Color("#ff2a2a")
	_mat_led_red.emission_energy_multiplier = 2.1
	_owned_materials.append(_mat_led_red)

	_mat_cable_trace_green = StandardMaterial3D.new()
	_mat_cable_trace_green.albedo_color = Color("#1e6e36")
	_mat_cable_trace_green.roughness = 0.65
	_mat_cable_trace_green.emission_enabled = true
	_mat_cable_trace_green.emission = Color("#33ff66")
	_mat_cable_trace_green.emission_energy_multiplier = 0.55
	_owned_materials.append(_mat_cable_trace_green)

	_mat_cable_trace_amber = StandardMaterial3D.new()
	_mat_cable_trace_amber.albedo_color = Color("#885814")
	_mat_cable_trace_amber.roughness = 0.65
	_mat_cable_trace_amber.emission_enabled = true
	_mat_cable_trace_amber.emission = Color("#ffb000")
	_mat_cable_trace_amber.emission_energy_multiplier = 0.52
	_owned_materials.append(_mat_cable_trace_amber)

	_mat_lamp_bulb = StandardMaterial3D.new()
	_mat_lamp_bulb.albedo_color = Color("#e2ebd4")
	_mat_lamp_bulb.emission_enabled = true
	_mat_lamp_bulb.emission = Color("#d8ecc4")
	_mat_lamp_bulb.emission_energy_multiplier = 2.2
	_owned_materials.append(_mat_lamp_bulb)

	_mat_clear_bay_glass = StandardMaterial3D.new()
	_mat_clear_bay_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_clear_bay_glass.albedo_color = Color(0.72, 0.90, 0.82, 0.20)
	_mat_clear_bay_glass.roughness = 0.08
	_mat_clear_bay_glass.metallic = 0.05
	_mat_clear_bay_glass.cull_mode = BaseMaterial3D.CULL_BACK
	_owned_materials.append(_mat_clear_bay_glass)

	_mat_safety_chart = StandardMaterial3D.new()
	_mat_safety_chart.resource_name = "BShUSafetyChart"
	_mat_safety_chart.albedo_texture = _make_safety_chart_texture()
	_mat_safety_chart.roughness = 0.72
	_mat_safety_chart.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_owned_materials.append(_mat_safety_chart)


func _make_tired_enamel_mat(
	m_name: String,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	paint_col: Color,
	rough: float,
	metal: float,
	edge_wear: float,
	dust_str: float,
	nrm_str: float
) -> Material:
	if not ResourceLoader.exists(PATH_TIRED_ENAMEL_SHADER):
		return _make_std_mat(m_name, paint_col, metal, rough)
	var sh: Shader = load(PATH_TIRED_ENAMEL_SHADER) as Shader
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.resource_name = m_name
	sm.shader = sh
	sm.set_shader_parameter("paint_color", paint_col)
	sm.set_shader_parameter("bare_steel_color", Color(0.42, 0.45, 0.47, 1.0))
	sm.set_shader_parameter("dust_color", Color(0.22, 0.23, 0.21, 1.0))
	sm.set_shader_parameter("uv_scale", 0.65)
	sm.set_shader_parameter("normal_strength", nrm_str)
	sm.set_shader_parameter("base_roughness", rough)
	sm.set_shader_parameter("base_metallic", metal)
	sm.set_shader_parameter("edge_wear", edge_wear)
	sm.set_shader_parameter("dust_strength", dust_str)
	if ResourceLoader.exists(p_diff):
		sm.set_shader_parameter("albedo_tex", load(p_diff) as Texture2D)
	if ResourceLoader.exists(p_nor):
		sm.set_shader_parameter("normal_tex", load(p_nor) as Texture2D)
	if ResourceLoader.exists(p_arm):
		sm.set_shader_parameter("arm_tex", load(p_arm) as Texture2D)
	_owned_enamel_mats.append(sm)
	return sm


func _make_tiled_floor_mat() -> Material:
	if ResourceLoader.exists(PATH_TILED_FLOOR_SHADER) and ResourceLoader.exists(PATH_TILES_DIFF):
		var sh: Shader = load(PATH_TILED_FLOOR_SHADER) as Shader
		var sm: ShaderMaterial = ShaderMaterial.new()
		sm.resource_name = "BShUPolyHavenTiledFloor"
		sm.shader = sh
		sm.set_shader_parameter("albedo_tex", load(PATH_TILES_DIFF) as Texture2D)
		if ResourceLoader.exists(PATH_TILES_NOR):
			sm.set_shader_parameter("normal_tex", load(PATH_TILES_NOR) as Texture2D)
		if ResourceLoader.exists(PATH_TILES_ARM):
			sm.set_shader_parameter("arm_tex", load(PATH_TILES_ARM) as Texture2D)
		_owned_materials.append(sm)
		return sm
	return _make_pbr_mat("BShUTiledFloorFallback", PATH_TILES_DIFF, PATH_TILES_NOR, PATH_TILES_ARM, Color("#3b4742"), Vector3(0.45, 0.45, 0.45), 0.60, 0.04, 0.72, true, true)


func _make_brutalist_wall_mat() -> Material:
	if ResourceLoader.exists(PATH_BRUTALIST_WALL_SHADER) and ResourceLoader.exists(PATH_BRUSHED_CONC_DIFF):
		var sh: Shader = load(PATH_BRUTALIST_WALL_SHADER) as Shader
		var sm: ShaderMaterial = ShaderMaterial.new()
		sm.resource_name = "BShUBrutalistWall"
		sm.shader = sh
		sm.set_shader_parameter("albedo_tex", load(PATH_BRUSHED_CONC_DIFF) as Texture2D)
		if ResourceLoader.exists(PATH_BRUSHED_CONC_NOR):
			sm.set_shader_parameter("normal_tex", load(PATH_BRUSHED_CONC_NOR) as Texture2D)
		if ResourceLoader.exists(PATH_BRUSHED_CONC_ARM):
			sm.set_shader_parameter("arm_tex", load(PATH_BRUSHED_CONC_ARM) as Texture2D)
		sm.set_shader_parameter("floor_y", FLOOR_Y)
		sm.set_shader_parameter("ceiling_h", HALL_HEIGHT)
		_owned_materials.append(sm)
		return sm
	return _make_pbr_mat("BShUWallFallback", PATH_PLASTER_DIFF, PATH_PLASTER_NOR, PATH_PLASTER_ARM, Color("#595e58"), Vector3(0.32, 0.32, 0.32), 0.84, 0.0, 0.55, true, true)


func _make_pbr_mat(
	m_name: String,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	tint: Color,
	tri_scale: Vector3,
	rough: float,
	metal: float,
	nrm_scale: float = 0.65,
	use_world_triplanar: bool = false,
	use_triplanar: bool = true
) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = metal
	m.uv1_triplanar = use_triplanar
	m.uv1_world_triplanar = use_world_triplanar if use_triplanar else false
	m.uv1_scale = tri_scale
	if not p_diff.is_empty() and ResourceLoader.exists(p_diff):
		m.albedo_texture = load(p_diff) as Texture2D
	if not p_nor.is_empty() and ResourceLoader.exists(p_nor):
		m.normal_enabled = true
		m.normal_scale = nrm_scale
		m.normal_texture = load(p_nor) as Texture2D
	if not p_arm.is_empty() and ResourceLoader.exists(p_arm):
		m.roughness_texture = load(p_arm) as Texture2D
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.ao_enabled = true
		m.ao_texture = load(p_arm) as Texture2D
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	_owned_materials.append(m)
	return m


func _make_clean_trim_mat(
	m_name: String,
	col: Color,
	metal: float,
	rough: float,
	nrm_scale: float,
	tri_scale: Vector3,
	disable_spec: bool
) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
	if disable_spec:
		m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.uv1_triplanar = true
	m.uv1_scale = tri_scale
	if ResourceLoader.exists(PATH_METAL_PLATE_NOR):
		m.normal_enabled = true
		m.normal_scale = nrm_scale
		m.normal_texture = load(PATH_METAL_PLATE_NOR) as Texture2D
	if ResourceLoader.exists(PATH_METAL_PLATE_ARM):
		m.roughness_texture = load(PATH_METAL_PLATE_ARM) as Texture2D
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.ao_enabled = true
		m.ao_texture = load(PATH_METAL_PLATE_ARM) as Texture2D
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	_owned_materials.append(m)
	return m


func _make_tired_chevron_tex() -> ImageTexture:
	var sz: int = 256
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var amber: Color = Color("#c89226")
	var dark: Color = Color("#1a1c1b")
	for py: int in range(sz):
		for px: int in range(sz):
			var u: float = float(px) / float(sz)
			var v: float = float(py) / float(sz)
			var diag: float = fposmod((u + v) * 3.0, 1.0)
			var base_c: Color = amber if diag < 0.50 else dark
			var edge_soft: float = 1.0 - 0.12 * exp(-pow((diag - 0.50) * 42.0, 2.0))
			var n: float = fposmod(sin(float(px) * 12.9898 + float(py) * 78.233) * 43758.5453, 1.0)
			var wear: float = 0.88 + 0.14 * n
			img.set_pixel(px, py, Color(base_c.r * wear * edge_soft, base_c.g * wear * edge_soft, base_c.b * wear * edge_soft, 1.0))
	return ImageTexture.create_from_image(img)


func _load_mat(path: String, fallback: Color) -> Material:
	if ResourceLoader.exists(path):
		var m: Material = load(path) as Material
		if m != null:
			return m
	return _make_std_mat(path.get_file(), fallback, 0.25, 0.65)


func _make_std_mat(m_name: String, col: Color, metal: float, rough: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
	_owned_materials.append(m)
	return m


func _build_vestibule_and_shell() -> void:
	var arch: Node3D = Node3D.new()
	arch.name = "ControlRoomArchitecture"
	add_child(arch)

	# 1. Security Entry Vestibule (X = -1.60..+2.20, Z = -42.50..-37.50, H = 3.40m)
	var v_wx: float = VEST_X_MAX - VEST_X_MIN
	var v_cx: float = (VEST_X_MIN + VEST_X_MAX) * 0.5
	var v_wz: float = VEST_Z_MAX - VEST_Z_MIN
	var v_cz: float = (VEST_Z_MIN + VEST_Z_MAX) * 0.5

	_add_world_uv_box(arch, "VestFloor", Vector3(v_wx + 0.02, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz), _mat_floor)
	_add_box_proxy("VestFloorProxy", Vector3(v_wx + 0.04, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz))
	_add_world_uv_box(arch, "VestCeiling", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz), _mat_ceiling)
	_add_box_proxy("VestCeilProxy", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz))

	_add_world_uv_box(arch, "VestWall_N", Vector3(v_wx + 0.08, VEST_HEIGHT, 0.18), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MIN - 0.09), _mat_wall_uv)
	_add_box_proxy("VestWallProxy_N", Vector3(v_wx + 0.08, VEST_HEIGHT, 0.18), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MIN - 0.09))
	_add_world_uv_box(arch, "VestDado_N", Vector3(v_wx - 0.06, 1.80, 0.03), Vector3(v_cx, FLOOR_Y + 0.902, VEST_Z_MIN + 0.015), _mat_dado)
	_add_box(arch, "VestStripe_N", Vector3(v_wx - 0.06, 0.09, 0.034), Vector3(v_cx, FLOOR_Y + 1.855, VEST_Z_MIN + 0.017), _mat_stripe)

	var sd_x0: float = 0.54
	var sd_x1: float = 1.86
	for sw_seg: Array in [["W", VEST_X_MIN - 0.04, sd_x0], ["E", sd_x1, VEST_X_MAX + 0.04]]:
		var stag: String = str(sw_seg[0])
		var sx0: float = float(sw_seg[1])
		var sx1: float = float(sw_seg[2])
		var sw_len: float = sx1 - sx0
		var sw_cx: float = (sx0 + sx1) * 0.5
		_add_world_uv_box(arch, "VestWall_S_%s" % stag, Vector3(sw_len, VEST_HEIGHT, 0.18), Vector3(sw_cx, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.09), _mat_wall_uv)
		_add_box_proxy("VestWallProxy_S_%s" % stag, Vector3(sw_len, VEST_HEIGHT, 0.18), Vector3(sw_cx, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.09))
		if sw_len > 0.20:
			var t_len: float = sw_len - 0.06
			var t_cx: float = sw_cx + (0.015 if stag == "W" else -0.015)
			_add_world_uv_box(arch, "VestDado_S_%s" % stag, Vector3(t_len, 1.80, 0.03), Vector3(t_cx, FLOOR_Y + 0.902, VEST_Z_MAX - 0.015), _mat_dado)
			_add_box(arch, "VestStripe_S_%s" % stag, Vector3(t_len, 0.09, 0.034), Vector3(t_cx, FLOOR_Y + 1.855, VEST_Z_MAX - 0.017), _mat_stripe)
	var s_lintel_h: float = VEST_HEIGHT - PORTAL_HEIGHT
	_add_world_uv_box(arch, "VestWall_S_Lintel", Vector3(sd_x1 - sd_x0, s_lintel_h, 0.18), Vector3((sd_x0 + sd_x1) * 0.5, FLOOR_Y + PORTAL_HEIGHT + s_lintel_h * 0.5, VEST_Z_MAX + 0.09), _mat_wall_uv)
	_add_box_proxy("VestWallProxy_S_Lintel", Vector3(sd_x1 - sd_x0, s_lintel_h, 0.18), Vector3((sd_x0 + sd_x1) * 0.5, FLOOR_Y + PORTAL_HEIGHT + s_lintel_h * 0.5, VEST_Z_MAX + 0.09))

	for es: Array in [["N", VEST_Z_MIN, PORTAL_Z_MIN - 0.07], ["S", PORTAL_Z_MAX + 0.07, VEST_Z_MAX]]:
		var etag: String = str(es[0])
		var ez0: float = float(es[1])
		var ez1: float = float(es[2])
		var elen: float = ez1 - ez0
		var ecz: float = (ez0 + ez1) * 0.5
		_add_world_uv_box(arch, "VestEast_%s" % etag, Vector3(0.44, VEST_HEIGHT, elen), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, ecz), _mat_wall_uv)
		_add_box_proxy("VestEastProxy_%s" % etag, Vector3(0.44, VEST_HEIGHT, elen), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, ecz))
		var tz0: float = VEST_Z_MIN + 0.02 if etag == "N" else PORTAL_Z_MAX + 0.15
		var tz1: float = PORTAL_Z_MIN - 0.15 if etag == "N" else VEST_Z_MAX - 0.02
		var tlen: float = tz1 - tz0
		var tcz: float = (tz0 + tz1) * 0.5
		_add_world_uv_box(arch, "VestEastDado_%s" % etag, Vector3(0.03, 1.80, tlen), Vector3(VEST_X_MAX - 0.015, FLOOR_Y + 0.902, tcz), _mat_dado)
		_add_box(arch, "VestEastStripe_%s" % etag, Vector3(0.034, 0.09, tlen), Vector3(VEST_X_MAX - 0.017, FLOOR_Y + 1.855, tcz), _mat_stripe)

	var lintel_h: float = VEST_HEIGHT - (PORTAL_HEIGHT + 0.07)
	_add_world_uv_box(arch, "VestEastLintel", Vector3(0.44, lintel_h, PORTAL_WIDTH + 0.14), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + (PORTAL_HEIGHT + 0.07) + lintel_h * 0.5, PORTAL_Z_CENTER), _mat_wall_uv)
	_add_box_proxy("VestEastLintelProxy", Vector3(0.44, lintel_h, PORTAL_WIDTH + 0.14), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + (PORTAL_HEIGHT + 0.07) + lintel_h * 0.5, PORTAL_Z_CENTER))

	_spawn_shared_prop(arch, "VestDP6Cabinet", PATH_DP6_CABINET_GLB, Vector3(0.65, FLOOR_Y + 1.48, VEST_Z_MIN + 0.02), Vector3.ZERO)
	_spawn_shared_prop(arch, "VestTashPhone", PATH_TASH_PHONE_GLB, Vector3(1.55, FLOOR_Y + 1.48, VEST_Z_MIN + 0.02), Vector3.ZERO)
	_spawn_shared_prop(arch, "VestAptechka", PATH_APTECHKA_GLB, Vector3(-0.65, FLOOR_Y + 1.52, VEST_Z_MAX - 0.02), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(arch, "VestAnalogClock", PATH_CLOCK_GLB, Vector3(-0.05, FLOOR_Y + 2.35, VEST_Z_MAX - 0.02), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(arch, "VestLspLamp", PATH_LSP_LAMP_GLB, Vector3(0.35, FLOOR_Y + VEST_HEIGHT - 0.02, PORTAL_Z_CENTER), Vector3(0.0, 90.0, 0.0))

	# 2. Monumental East Partition Wall at X = -1.60 with 3.00m x 3.20m Armored Archway
	var h_wx: float = HALL_X_MAX - HALL_X_MIN  # 29.00m
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5  # -16.10m
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN  # 20.80m
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5  # -41.60m
	var arch_z0: float = -41.50
	var arch_z1: float = -38.50
	var arch_h: float = 2.85
	var pwall_x: float = HALL_X_MAX

	for seg: Array in [["N", HALL_Z_MIN, arch_z0], ["S", arch_z1, HALL_Z_MAX]]:
		var stag: String = str(seg[0])
		var z0: float = float(seg[1])
		var z1: float = float(seg[2])
		var len_z: float = z1 - z0
		var cz: float = (z0 + z1) * 0.5
		_add_world_uv_box(arch, "PartWall_%s" % stag, Vector3(0.36, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz), _mat_wall)
		_add_box_proxy("PartProxy_%s" % stag, Vector3(0.36, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz))
		_add_world_uv_box(arch, "PartDadoW_%s" % stag, Vector3(0.03, 1.80, len_z - 0.06), Vector3(pwall_x - 0.195, FLOOR_Y + 0.902, cz), _mat_dado)
		_add_box(arch, "PartStripeW_%s" % stag, Vector3(0.034, 0.09, len_z - 0.06), Vector3(pwall_x - 0.197, FLOOR_Y + 1.855, cz), _mat_stripe)

	var p_lintel_h: float = HALL_HEIGHT - arch_h
	_add_world_uv_box(arch, "PartHeader", Vector3(0.36, p_lintel_h, arch_z1 - arch_z0), Vector3(pwall_x, FLOOR_Y + arch_h + p_lintel_h * 0.5, PORTAL_Z_CENTER), _mat_wall)
	_add_box_proxy("PartHeaderProxy", Vector3(0.36, p_lintel_h, arch_z1 - arch_z0), Vector3(pwall_x, FLOOR_Y + arch_h + p_lintel_h * 0.5, PORTAL_Z_CENTER))

	var arch_scene: PackedScene = load(PATH_ARCHWAY_FRAME_GLB) as PackedScene
	if arch_scene != null:
		var arch_inst: Node3D = arch_scene.instantiate() as Node3D
		arch_inst.name = "ArmoredArchwayFrame"
		arch_inst.position = Vector3(pwall_x, FLOOR_Y, PORTAL_Z_CENTER)
		arch_inst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		arch.add_child(arch_inst)
		_apply_cad_material_slots(arch_inst, _build_slot_map())
		_add_box_proxy("ArchJambNProxy", Vector3(0.60, 3.30, 0.28), Vector3(pwall_x, FLOOR_Y + 1.65, PORTAL_Z_CENTER - 1.62))
		_add_box_proxy("ArchJambSProxy", Vector3(0.60, 3.30, 0.28), Vector3(pwall_x, FLOOR_Y + 1.65, PORTAL_Z_CENTER + 1.62))

	_add_plaque(arch, "ArchSignEast", Vector3(pwall_x + 0.31, FLOOR_Y + 3.12, PORTAL_Z_CENTER), Vector3(0.0, 90.0, 0.0), 2.25, 0.32, "CONTROL ROOM A - BShU-4", "БЛОЧНЫЙ ЩИТ УПРАВЛЕНИЯ - ОТМ. +10.000", Color("#ffb000"), true)
	_add_plaque(arch, "ArchSignWest", Vector3(pwall_x - 0.20, FLOOR_Y + 3.55, PORTAL_Z_CENTER), Vector3(0.0, -90.0, 0.0), 2.10, 0.30, "SECTOR 84 - EXIT TO ELEVATOR", "ВЫХОД К ЛИФТУ - ОТМ. +10.000", Color("#ffb000"), true)

	# 3. Monumental 29.0m x 20.8m x 6.40m Control Cathedral Ceiling & Perimeter Walls
	_add_world_uv_box(arch, "HallCeilingSlab", Vector3(h_wx + 0.80, 0.26, h_wz + 0.80), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.13, h_cz), _mat_ceiling)
	_add_box_proxy("HallCeilProxy", Vector3(h_wx + 0.80, 0.26, h_wz + 0.80), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.13, h_cz))

	_add_world_uv_box(arch, "HallWallWest", Vector3(0.36, HALL_HEIGHT, h_wz + 0.60), Vector3(HALL_X_MIN - 0.18, FLOOR_Y + HALL_HEIGHT * 0.5, h_cz), _mat_wall)
	_add_box_proxy("HallWestProxy", Vector3(0.36, HALL_HEIGHT, h_wz + 0.60), Vector3(HALL_X_MIN - 0.18, FLOOR_Y + HALL_HEIGHT * 0.5, h_cz))
	_add_world_uv_box(arch, "HallDadoWest", Vector3(0.03, 1.80, h_wz - 0.12), Vector3(HALL_X_MIN + 0.015, FLOOR_Y + 0.902, h_cz), _mat_dado)
	_add_box(arch, "HallStripeWest", Vector3(0.034, 0.09, h_wz - 0.12), Vector3(HALL_X_MIN + 0.017, FLOOR_Y + 1.855, h_cz), _mat_stripe)

	for nz: Array in [["North", HALL_Z_MIN, 1.0], ["South", HALL_Z_MAX, -1.0]]:
		var ntag: String = str(nz[0])
		var pz: float = float(nz[1])
		var ins: float = float(nz[2])
		_add_world_uv_box(arch, "HallWall_%s" % ntag, Vector3(h_wx + 0.60, HALL_HEIGHT, 0.36), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, pz - ins * 0.18), _mat_wall)
		_add_box_proxy("HallWallProxy_%s" % ntag, Vector3(h_wx + 0.60, HALL_HEIGHT, 0.36), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, pz - ins * 0.18))
		_add_world_uv_box(arch, "HallDado_%s" % ntag, Vector3(h_wx - 0.12, 1.80, 0.03), Vector3(h_cx, FLOOR_Y + 0.902, pz + ins * 0.015), _mat_dado)
		_add_box(arch, "HallStripe_%s" % ntag, Vector3(h_wx - 0.12, 0.09, 0.034), Vector3(h_cx, FLOOR_Y + 1.855, pz + ins * 0.017), _mat_stripe)


func _build_recessed_trenches_and_reserved_bays() -> void:
	var tr: Node3D = Node3D.new()
	tr.name = "ControlFloorTrenchesAndReservedBays"
	add_child(tr)

	# 4 Floor Slab Quadrants around real cut Subfloor Cable Trenches:
	#   E-W Trench centered at Z = -40.00 (Z = -40.48..-39.52)
	#   N-S Trench centered at X = -17.50 (X = -17.98..-17.02)
	var tw_half: float = 0.48
	var tx_center: float = -17.50
	var tz_center: float = -40.00

	var w_len: float = (tx_center - tw_half) - HALL_X_MIN  # 12.62m
	var e_len: float = HALL_X_MAX - (tx_center + tw_half)  # 15.42m
	var cx_w: float = (HALL_X_MIN + (tx_center - tw_half)) * 0.5
	var cx_e: float = ((tx_center + tw_half) + HALL_X_MAX) * 0.5

	var n_len: float = (tz_center - tw_half) - HALL_Z_MIN  # 11.52m
	var s_len: float = HALL_Z_MAX - (tz_center + tw_half)  # 8.32m
	var cz_n: float = (HALL_Z_MIN + (tz_center - tw_half)) * 0.5
	var cz_s: float = ((tz_center + tw_half) + HALL_Z_MAX) * 0.5

	for qs: Array in [["NW", cx_w, w_len, cz_n, n_len], ["SW", cx_w, w_len, cz_s, s_len], ["NE", cx_e, e_len, cz_n, n_len], ["SE", cx_e, e_len, cz_s, s_len]]:
		_add_world_uv_box(tr, "FloorQuad_%s" % str(qs[0]), Vector3(float(qs[2]), 0.42, float(qs[4])), Vector3(float(qs[1]), FLOOR_Y - 0.21, float(qs[3])), _mat_floor)

	var h_wx: float = HALL_X_MAX - HALL_X_MIN
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5
	_add_box(tr, "TrenchSubFloorBed", Vector3(h_wx, 0.16, h_wz), Vector3(h_cx, FLOOR_Y - 0.48, h_cz), _mat_trench_bed)
	_add_box_proxy("HallFloorWalkProxy", Vector3(h_wx, 0.42, h_wz), Vector3(h_cx, FLOOR_Y - 0.21, h_cz))

	# E-W Subfloor Cable Trench (X = -30.20..-1.65, Z = -40.00)
	for gz_off: float in [-tw_half + 0.025, tw_half - 0.025]:
		_add_box(tr, "TrenchEWCurb_%d" % int(gz_off * 100.0), Vector3(28.55, 0.04, 0.045), Vector3(-15.925, FLOOR_Y - 0.015, tz_center + gz_off), _mat_cast_iron)
	for ci: int in range(6):
		var cz_p: float = tz_center - 0.30 + float(ci) * 0.12
		var cmat: Material = _mat_copper if ci % 3 == 1 else (_mat_cable_trace_amber if ci == 3 else _mat_cable)
		_add_cyl(tr, "EWTrenchCable_%d" % ci, 0.028 if ci != 3 else 0.014, 28.40, Vector3(-15.90, FLOOR_Y - 0.20 - (0.04 if ci == 3 else 0.0), cz_p), cmat, Vector3(0.0, 0.0, 90.0), 10)

	# N-S Subfloor Cable Trench (X = -17.50, Z = -51.60..-31.60)
	for gx_off: float in [-tw_half + 0.025, tw_half - 0.025]:
		_add_box(tr, "TrenchNSCurb_%d" % int(gx_off * 100.0), Vector3(0.045, 0.04, 20.00), Vector3(tx_center + gx_off, FLOOR_Y - 0.015, h_cz), _mat_cast_iron)
	for ci2: int in range(6):
		var cx_p: float = tx_center - 0.30 + float(ci2) * 0.12
		var cmat2: Material = _mat_copper if ci2 % 3 == 0 else (_mat_cable_trace_green if ci2 == 2 else _mat_cable)
		_add_cyl(tr, "NSTrenchCable_%d" % ci2, 0.028 if ci2 != 2 else 0.014, 19.80, Vector3(cx_p, FLOOR_Y - 0.28 - (0.04 if ci2 == 2 else 0.0), h_cz), cmat2, Vector3(90.0, 0.0, 0.0), 10)

	# MultiMesh Open Steel Bar-Grating covering both trenches cleanly (0.19m bar pitch for 4K >= 60 FPS)
	var grate_xf: Array[Transform3D] = []
	for rail_z_off: float in [-0.30, 0.0, 0.30]:
		grate_xf.append(_xf_box(Vector3(-15.925, FLOOR_Y - 0.010, tz_center + rail_z_off), Vector3(28.50, 0.014, 0.018)))
	var xi: float = -30.10
	while xi <= -1.70:
		grate_xf.append(_xf_box(Vector3(xi, FLOOR_Y - 0.011, tz_center), Vector3(0.028, 0.022, 0.88)))
		xi += 0.19
	for rail_x_off: float in [-0.30, 0.0, 0.30]:
		grate_xf.append(_xf_box(Vector3(tx_center + rail_x_off, FLOOR_Y - 0.010, -46.04), Vector3(0.018, 0.014, 11.10)))
		grate_xf.append(_xf_box(Vector3(tx_center + rail_x_off, FLOOR_Y - 0.010, -35.56), Vector3(0.018, 0.014, 7.90)))
	var zi: float = -51.55
	while zi <= -31.65:
		if absf(zi - tz_center) >= 0.52:
			grate_xf.append(_xf_box(Vector3(tx_center, FLOOR_Y - 0.011, zi), Vector3(0.88, 0.022, 0.028)))
		zi += 0.19
	_spawn_mm_boxes(tr, "TrenchOpenGratesMM", grate_xf, _mat_forged_steel)

	# Clean Reserved Architectural Floor Bays (NO Control Panels Built Yet!)
	var duct_scene: PackedScene = load(PATH_FLOOR_DUCT_GLB) as PackedScene
	var stub_scene: PackedScene = load(PATH_CONDUIT_STUB_GLB) as PackedScene
	var slots: Dictionary = _build_slot_map()

	# Bay 01: Reserved Main RBMK-1000 Control Arc Bay (X = -19.80..-12.00, Z = -43.80..-36.60)
	_build_reserved_bay_outline(tr, "ReservedBay01_ControlArc", Vector3(-15.90, FLOOR_Y, -40.20), Vector2(7.80, 7.20))
	if duct_scene != null:
		var duct_specs: Array[Dictionary] = [
			{"name": "Bay01_Duct_NBranch", "pos": Vector3(-15.50, FLOOR_Y, -41.60), "ry": 90.0},
			{"name": "Bay01_Duct_SBranch", "pos": Vector3(-15.50, FLOOR_Y, -38.40), "ry": 90.0},
			{"name": "Bay01_Duct_E_N", "pos": Vector3(-14.35, FLOOR_Y, -43.05), "ry": 0.0},
			{"name": "Bay01_Duct_E_S", "pos": Vector3(-14.35, FLOOR_Y, -36.95), "ry": 0.0},
		]
		for ds: Dictionary in duct_specs:
			var dinst: Node3D = duct_scene.instantiate() as Node3D
			dinst.name = str(ds["name"])
			dinst.position = ds["pos"] as Vector3
			dinst.rotation_degrees = Vector3(0.0, float(ds["ry"]), 0.0)
			tr.add_child(dinst)
			_apply_cad_material_slots(dinst, slots)
			_disable_all_shadows(dinst)

	# Bay 02: Reserved West Mimic Mosaic Wall Bay (X = -30.50..-28.40, Z = -45.60..-34.40)
	_build_reserved_bay_outline(tr, "ReservedBay02_MimicWall", Vector3(-29.45, FLOOR_Y, -40.00), Vector2(2.10, 11.20))
	_add_plaque(
		tr,
		"WestReservedMimicPlaque",
		Vector3(HALL_X_MIN + 0.055, FLOOR_Y + 3.45, -40.00),
		Vector3(0.0, 90.0, 0.0),
		4.80,
		0.56,
		"RESERVED BAY 02 - RBMK-1000 MIMIC WALL",
		"РЕЗЕРВНАЯ НИША №2 - МНЕМОСХЕМА АКТИВНОЙ ЗОНЫ",
		Color("#ffb000"),
		true
	)

	# Bay 03: Reserved Senior Inspector & Terminal Bay (SE Quadrant X = -9.60..-5.80, Z = -37.60..-34.20)
	_build_reserved_bay_outline(tr, "ReservedBay03_Inspector", Vector3(-7.70, FLOOR_Y, -35.90), Vector2(3.80, 3.40))
	_add_plaque(
		tr,
		"InspectorCornerReservedPlaque",
		Vector3(HALL_X_MAX - 0.21, FLOOR_Y + 2.15, -36.00),
		Vector3(0.0, -90.0, 0.0),
		1.55,
		0.24,
		"RESERVED BAY 03 - INSPECTOR DESK",
		"ПОСТ ИНСПЕКТОРА ОЛЕГА - ОТДЕЛ КГБ",
		Color("#ffb000"),
		false
	)

	# Conduit Stub-Up Pedestals on solid concrete flanking trenches at the edges of the Reserved Bays
	if stub_scene != null:
		var stub_specs: Array[Dictionary] = [
			{"name": "Bay01_ConduitStub_WN", "pos": Vector3(-19.20, FLOOR_Y, -41.35), "ry": 90.0, "label": "BAY 01 - MAIN ARC N"},
			{"name": "Bay01_ConduitStub_WS", "pos": Vector3(-19.20, FLOOR_Y, -38.65), "ry": 90.0, "label": "BAY 01 - MAIN ARC S"},
			{"name": "Bay01_ConduitStub_N", "pos": Vector3(-15.50, FLOOR_Y, -43.05), "ry": 0.0, "label": "BAY 01 - TURBINE WING"},
			{"name": "Bay01_ConduitStub_S", "pos": Vector3(-15.50, FLOOR_Y, -36.95), "ry": 180.0, "label": "BAY 01 - TERMINAL WING"},
			{"name": "Bay02_ConduitStub_N", "pos": Vector3(-29.75, FLOOR_Y, -43.60), "ry": 90.0, "label": "BAY 02 - MIMIC BUS N"},
			{"name": "Bay02_ConduitStub_S", "pos": Vector3(-29.75, FLOOR_Y, -36.40), "ry": 90.0, "label": "BAY 02 - MIMIC BUS S"},
			{"name": "Bay03_ConduitStub", "pos": Vector3(-7.70, FLOOR_Y, -34.55), "ry": 180.0, "label": "BAY 03 - PRAVDA FEED"},
		]
		for si: int in range(stub_specs.size()):
			var ss: Dictionary = stub_specs[si]
			var spos: Vector3 = ss["pos"] as Vector3
			var sry: float = float(ss["ry"])
			var sinst: Node3D = stub_scene.instantiate() as Node3D
			sinst.name = str(ss["name"])
			sinst.position = spos
			sinst.rotation_degrees = Vector3(0.0, sry, 0.0)
			tr.add_child(sinst)
			_apply_cad_material_slots(sinst, slots)
			_disable_all_shadows(sinst)
			_add_box_proxy("ConduitStubProxy_%d" % si, Vector3(0.98, 0.65, 0.62), spos + Vector3(0.0, 0.325, 0.0), Vector3(0.0, sry, 0.0))
			_add_plaque(sinst, "StubPlaque", Vector3(0.0, 0.46, 0.072), Vector3.ZERO, 0.42, 0.10, str(ss["label"]), "", Color("#ffb000"), true, true)


func _build_reserved_bay_outline(parent: Node3D, b_name: String, center: Vector3, size_xz: Vector2) -> void:
	var root: Node3D = Node3D.new()
	root.name = b_name
	root.position = center
	parent.add_child(root)
	var hw: float = size_xz.x * 0.5
	var hd: float = size_xz.y * 0.5
	var corner_len: float = 0.85
	var bar_w: float = 0.09
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_add_box(root, "CornerX_%d_%d" % [int(sx), int(sz)], Vector3(corner_len, 0.008, bar_w), Vector3(sx * (hw - corner_len * 0.5), 0.004, sz * hd), _mat_chevron)
			_add_box(root, "CornerZ_%d_%d" % [int(sx), int(sz)], Vector3(bar_w, 0.008, corner_len), Vector3(sx * hw, 0.004, sz * (hd - corner_len * 0.5)), _mat_chevron)


func _build_architectural_arches_and_crane() -> void:
	var st_root: Node3D = Node3D.new()
	st_root.name = "MonumentalArchesAndCrane"
	add_child(st_root)

	var slots: Dictionary = _build_slot_map()
	slots["brushed_concrete"] = _mat_rib_cad
	var h_wx: float = HALL_X_MAX - HALL_X_MIN
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5

	# 1. 10 Monumental 6.40m Concrete Arch Pilasters (5 N-S rib bays) + Transverse Ceiling Beams
	var rib_scene: PackedScene = load(PATH_ARCH_RIB_GLB) as PackedScene
	var rib_xs: Array[float] = [-27.20, -22.20, -17.20, -12.20, -7.20]
	for ri: int in range(rib_xs.size()):
		var rx: float = rib_xs[ri]
		if rib_scene != null:
			for side_info: Array in [["N", HALL_Z_MIN, 0.0], ["S", HALL_Z_MAX, 180.0]]:
				var rinst: Node3D = rib_scene.instantiate() as Node3D
				rinst.name = "ArchRib_%s_%d" % [str(side_info[0]), ri]
				rinst.position = Vector3(rx, FLOOR_Y, float(side_info[1]))
				rinst.rotation_degrees = Vector3(0.0, float(side_info[2]), 0.0)
				st_root.add_child(rinst)
				_apply_cad_material_slots(rinst, slots)
				var z_in: float = 0.34 if str(side_info[0]) == "N" else -0.34
				_add_box_proxy("ArchRibProxy_%s_%d" % [str(side_info[0]), ri], Vector3(0.96, 4.60, 0.72), Vector3(rx, FLOOR_Y + 2.30, float(side_info[1]) + z_in))

		# Transverse concrete arch beam spanning full 20.8m width overhead (Y = 15.80..16.40m)
		_add_world_uv_box(st_root, "CeilingTransverseBeam_%d" % ri, Vector3(0.68, 0.62, h_wz), Vector3(rx, FLOOR_Y + HALL_HEIGHT - 0.31, h_cz), _mat_rib)

	# 4 West Wall Brutalist Pilasters framing Reserved Mimic Bay
	for wzi: int in range(4):
		var wz: float = [-50.00, -45.90, -34.10, -32.60][wzi]
		if rib_scene != null:
			var winst: Node3D = rib_scene.instantiate() as Node3D
			winst.name = "WestArchRib_%d" % wzi
			winst.position = Vector3(HALL_X_MIN, FLOOR_Y, wz)
			winst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
			st_root.add_child(winst)
			_apply_cad_material_slots(winst, slots)
			_add_box_proxy("WestArchProxy_%d" % wzi, Vector3(0.72, 4.60, 0.96), Vector3(HALL_X_MIN + 0.34, FLOOR_Y + 2.30, wz))

	# Longitudinal concrete ceiling beams & upper acoustic metal wall panels (Y = 13.8..16.2m)
	for lz: float in [-47.20, -41.60, -36.00]:
		_add_world_uv_box(st_root, "CeilingLongBeam_%d" % int(-lz * 10.0), Vector3(h_wx, 0.44, 0.48), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.22, lz), _mat_rib)
	for bi: int in range(4):
		var bx: float = (rib_xs[bi] + rib_xs[bi + 1]) * 0.5
		_add_world_uv_box(st_root, "AcousticBayN_%d" % bi, Vector3(4.10, 2.30, 0.06), Vector3(bx, FLOOR_Y + 4.95, HALL_Z_MIN + 0.03), _mat_acoustic_wall)
		_add_world_uv_box(st_root, "AcousticBayS_%d" % bi, Vector3(4.10, 2.30, 0.06), Vector3(bx, FLOOR_Y + 4.95, HALL_Z_MAX - 0.03), _mat_acoustic_wall)
	_add_world_uv_box(st_root, "AcousticBayW_Center", Vector3(0.06, 2.30, 10.60), Vector3(HALL_X_MIN + 0.03, FLOOR_Y + 4.95, -40.00), _mat_acoustic_wall)

	# 2. Crane Runway I-Beams (Y = 15.26m, Z = -47.05 & -36.15) & 2-Ton Yellow Bridge Crane
	for cz_rail: float in [-47.05, -36.15]:
		_add_box(st_root, "CraneRunwayBeam_%d" % int(-cz_rail * 10.0), Vector3(24.80, 0.32, 0.24), Vector3(-16.20, FLOOR_Y + 5.26, cz_rail), _mat_cast_iron)
		_add_box(st_root, "CraneRunwayCap_%d" % int(-cz_rail * 10.0), Vector3(24.80, 0.05, 0.14), Vector3(-16.20, FLOOR_Y + 5.44, cz_rail), _mat_forged_steel)
	var crane_scene: PackedScene = load(PATH_GANTRY_CRANE_GLB) as PackedScene
	if crane_scene != null:
		var crane: Node3D = crane_scene.instantiate() as Node3D
		crane.name = "BShUMaintenanceGantryCrane"
		crane.position = Vector3(-15.60, FLOOR_Y + 5.56, -41.60)
		st_root.add_child(crane)
		_apply_cad_material_slots(crane, slots)
		_add_plaque(crane, "CranePlaqueE", Vector3(0.58, -0.18, 0.0), Vector3(0.0, 90.0, 0.0), 1.30, 0.24, "CRANE 2.0 T - BShU-4", "МОСТОВОЙ КРАН 2 Т", Color("#ffb000"), true, true)

	# 3. Architectural Dado Stiles, Skirting, GOST Pipe Runs & Overhead Cable Trays (MultiMesh batched)
	var iron_xf: Array[Transform3D] = []
	var steel_xf: Array[Transform3D] = []
	var copper_xf: Array[Transform3D] = []
	var red_xf: Array[Transform3D] = []
	for nz: Array in [[HALL_Z_MIN, 1.0], [HALL_Z_MAX, -1.0]]:
		var pz: float = float(nz[0])
		var ins: float = float(nz[1])
		iron_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + 0.09, pz + ins * 0.036), Vector3(h_wx - 0.08, 0.18, 0.036)))
		steel_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + 1.80, pz + ins * 0.036), Vector3(h_wx - 0.08, 0.055, 0.042)))
	for py_info: Array in [[FLOOR_Y + 2.48, "red"], [FLOOR_Y + 2.64, "steel"], [FLOOR_Y + 2.80, "copper"]]:
		var py: float = float(py_info[0])
		var pk: String = str(py_info[1])
		var target_arr: Array[Transform3D] = red_xf if pk == "red" else (copper_xf if pk == "copper" else steel_xf)
		target_arr.append(_xf_box(Vector3(h_cx, py, HALL_Z_MIN + 0.08), Vector3(h_wx - 0.4, 0.06, 0.06)))
		target_arr.append(_xf_box(Vector3(h_cx, py, HALL_Z_MAX - 0.08), Vector3(h_wx - 0.4, 0.06, 0.06)))
		target_arr.append(_xf_box(Vector3(HALL_X_MIN + 0.08, py, h_cz), Vector3(0.06, 0.06, h_wz - 0.4)))
	_spawn_mm_boxes(st_root, "ArchMillworkIronMM", iron_xf, _mat_cast_iron)
	_spawn_mm_boxes(st_root, "ArchMillworkSteelMM", steel_xf, _mat_forged_steel)
	_spawn_mm_boxes(st_root, "ArchMillworkCopperMM", copper_xf, _mat_copper)
	_spawn_mm_boxes(st_root, "ArchMillworkRedPipeMM", red_xf, _mat_alarm_red)

	var tray_scene: PackedScene = load(PATH_OVERHEAD_TRAY_GLB) as PackedScene
	if tray_scene != null:
		var tray_specs: Array[Dictionary] = [
			{"name": "OverheadTray_W1", "pos": Vector3(-29.75, FLOOR_Y + HALL_HEIGHT, -42.50), "ry": 90.0},
			{"name": "OverheadTray_W2", "pos": Vector3(-29.75, FLOOR_Y + HALL_HEIGHT, -37.50), "ry": 90.0},
			{"name": "OverheadTray_N1", "pos": Vector3(-18.20, FLOOR_Y + HALL_HEIGHT, -50.80), "ry": 0.0},
			{"name": "OverheadTray_N2", "pos": Vector3(-14.20, FLOOR_Y + HALL_HEIGHT, -50.80), "ry": 0.0},
		]
		for ts: Dictionary in tray_specs:
			var tinst: Node3D = tray_scene.instantiate() as Node3D
			tinst.name = str(ts["name"])
			tinst.position = ts["pos"] as Vector3
			tinst.rotation_degrees = Vector3(0.0, float(ts["ry"]), 0.0)
			st_root.add_child(tinst)
			_apply_cad_material_slots(tinst, slots)
			_disable_all_shadows(tinst)


func _build_observation_mezzanine_and_stairs() -> void:
	var mez: Node3D = Node3D.new()
	mez.name = "ObservationMezzanineAndStairs"
	add_child(mez)

	# Elevated Observation Mezzanine (+3.45m -> Y = 13.45m, clears 2.85m East Archway & leaves 2.95m headroom!)
	# L-Shaped: East Overlook Gallery (X = -4.20..-1.80, Z = -51.60..-31.40) + South Observation Gallery (X = -27.20..-4.20, Z = -33.40..-31.40)
	var by: float = FLOOR_Y + MEZZ_Y_OFFSET  # 13.45m
	var bw: float = MEZZ_WIDTH               # 2.20m
	var grate_xf: Array[Transform3D] = []

	# 1. East Overlook Gallery Deck (X = -4.00..-1.80, Z = -51.60..-31.40)
	var e_cx: float = -2.90
	var e_len: float = 20.20
	var e_cz: float = -41.50
	_add_box_proxy("MezzEastProxy", Vector3(bw, 0.14, e_len), Vector3(e_cx, by - 0.07, e_cz))
	_add_box(mez, "MezzEastBeam", Vector3(0.16, 0.22, e_len), Vector3(-4.00 + 0.08, by - 0.18, e_cz), _mat_cast_iron)
	_add_box(mez, "MezzEastToeKick", Vector3(0.03, 0.09, 14.80), Vector3(-4.00 + 0.04, by + 0.045, -40.80), _mat_chevron)
	for rx_e: float in [-3.84, -3.26, -2.54, -1.96]:
		grate_xf.append(_xf_box(Vector3(rx_e, by - 0.055, e_cz), Vector3(0.038, 0.045, e_len)))
	var ez_b: float = -51.45
	while ez_b <= -31.55:
		grate_xf.append(_xf_box(Vector3(e_cx, by - 0.018, ez_b), Vector3(bw - 0.08, 0.036, 0.044)))
		ez_b += 0.24

	# 2. South Observation Mezzanine Deck (X = -26.80..-4.00, Z = -33.40..-31.40)
	var s_wx: float = 22.80
	var s_cx: float = -15.40
	var s_cz: float = -32.40
	_add_box_proxy("MezzSouthProxy", Vector3(s_wx, 0.14, bw), Vector3(s_cx, by - 0.07, s_cz))
	_add_box(mez, "MezzSouthBeam", Vector3(s_wx, 0.22, 0.16), Vector3(s_cx, by - 0.18, -33.40 + 0.08), _mat_cast_iron)
	_add_box(mez, "MezzSouthToeKick", Vector3(20.60, 0.09, 0.03), Vector3(-14.30, by + 0.045, -33.40 + 0.04), _mat_chevron)
	for rz_s: float in [-33.24, -32.68, -32.12, -31.56]:
		grate_xf.append(_xf_box(Vector3(s_cx, by - 0.055, rz_s), Vector3(s_wx, 0.045, 0.038)))
	var sx_b: float = -26.65
	while sx_b <= -4.15:
		grate_xf.append(_xf_box(Vector3(sx_b, by - 0.018, s_cz), Vector3(0.044, 0.036, bw - 0.08)))
		sx_b += 0.24

	_spawn_mm_boxes(mez, "MezzanineOpenGrateMM", grate_xf, _mat_forged_steel)

	# Support steel stanchions & cantilever brackets beneath East & South Mezzanines
	for mz_p: float in [-49.20, -44.20, -37.20, -33.40]:
		_add_box(mez, "MezzEastPost_%d" % int(-mz_p * 10.0), Vector3(0.16, MEZZ_Y_OFFSET, 0.16), Vector3(-3.92, FLOOR_Y + MEZZ_Y_OFFSET * 0.5, mz_p), _mat_cast_iron)
		_add_box_proxy("MezzEastPostProxy_%d" % int(-mz_p * 10.0), Vector3(0.22, MEZZ_Y_OFFSET, 0.22), Vector3(-3.92, FLOOR_Y + MEZZ_Y_OFFSET * 0.5, mz_p))
	for mx_p: float in [-25.00, -19.80, -14.60, -9.40]:
		_add_box(mez, "MezzSouthBracket_%d" % int(-mx_p * 10.0), Vector3(0.14, 0.18, 2.05), Vector3(mx_p, by - 0.34, -32.42), _mat_forged_steel)

	# MultiMesh-batched Safety Handrails & Industrial Steel Staircases (low draw-call budget for 4K >= 60 FPS!)
	var rail_iron_xf: Array[Transform3D] = []
	var rail_chev_xf: Array[Transform3D] = []
	var stair_tread_xf: Array[Transform3D] = []

	_append_railing_run_mm(rail_iron_xf, rail_chev_xf, Vector3(-3.96, by, -48.20), Vector3(-3.96, by, -33.40), 8)
	_add_box_proxy("MezzRailProxy_East", Vector3(0.10, 1.05, 14.80), Vector3(-3.96, by + 0.52, -40.80))
	_append_railing_run_mm(rail_iron_xf, rail_chev_xf, Vector3(-3.96, by, -51.60), Vector3(-3.96, by, -49.70), 2)
	_add_box_proxy("MezzRailProxy_EastNorthTip", Vector3(0.10, 1.05, 1.90), Vector3(-3.96, by + 0.52, -50.65))
	_append_railing_run_mm(rail_iron_xf, rail_chev_xf, Vector3(-24.60, by, -33.36), Vector3(-3.96, by, -33.36), 10)
	_add_box_proxy("MezzRailProxy_South", Vector3(20.64, 1.05, 0.10), Vector3(-14.28, by + 0.52, -33.36))
	_append_railing_run_mm(rail_iron_xf, rail_chev_xf, Vector3(-26.76, by, -33.36), Vector3(-26.76, by, -31.40), 2)
	_add_box_proxy("MezzRailProxy_SouthWestCap", Vector3(0.10, 1.05, 1.96), Vector3(-26.76, by + 0.52, -32.38))

	# 3. 2 Walkable Industrial Steel Staircases:
	#    NE Stair: climbs West->East along Z = -49.00 from X = -9.60 (floor) up to X = -4.00 (East Mezzanine)
	#    SW Stair: climbs East->West along Z = -34.15 from X = -19.80 (floor) up to X = -25.40 (South Mezzanine)
	var stair_specs: Array[Dictionary] = [
		{"tag": "NE", "x_bot": -9.60, "x_top": -4.00, "z_c": -49.00, "n_dir": 1.0},
		{"tag": "SW", "x_bot": -19.80, "x_top": -25.40, "z_c": -34.15, "n_dir": -1.0},
	]
	for sp: Dictionary in stair_specs:
		var tag: String = str(sp["tag"])
		var x_bot: float = float(sp["x_bot"])
		var x_top: float = float(sp["x_top"])
		var sz_c: float = float(sp["z_c"])
		var n_dir: float = float(sp["n_dir"])
		var run_len: float = absf(x_top - x_bot)
		var diag_len: float = sqrt(run_len * run_len + MEZZ_Y_OFFSET * MEZZ_Y_OFFSET)
		var slope_deg: float = rad_to_deg(atan2(MEZZ_Y_OFFSET, run_len))
		var tilt_z: float = slope_deg if x_top > x_bot else -slope_deg

		for z_s: float in [sz_c - 0.66, sz_c + 0.66]:
			rail_iron_xf.append(_xf_beam_between(Vector3(x_bot, FLOOR_Y - 0.08, z_s), Vector3(x_top, by - 0.08, z_s), 0.24, 0.08))

		var step_cnt: int = 16
		for si: int in range(step_cnt):
			var frac: float = (float(si) + 0.5) / float(step_cnt)
			var sx: float = lerpf(x_bot, x_top, frac)
			var sy: float = FLOOR_Y + frac * MEZZ_Y_OFFSET - 0.04
			stair_tread_xf.append(_xf_box(Vector3(sx, sy, sz_c), Vector3(0.36, 0.05, 1.24)))

		_add_box_proxy("StairWalkRampProxy_%s" % tag, Vector3(diag_len + 0.30, 0.16, 1.26), Vector3((x_bot + x_top) * 0.5, FLOOR_Y + MEZZ_Y_OFFSET * 0.5 - 0.08, sz_c), Vector3(0.0, 0.0, tilt_z))
		var x_mid_st: float = (x_bot + x_top) * 0.5
		var y_mid_st: float = FLOOR_Y + MEZZ_Y_OFFSET * 0.5 + 0.64
		var x_dir_st: float = 1.0 if x_top > x_bot else -1.0
		var z_rail_out: float = sz_c + n_dir * 0.66
		_append_railing_run_mm(rail_iron_xf, rail_chev_xf, Vector3(x_bot, FLOOR_Y, z_rail_out), Vector3(x_top, by, z_rail_out), 5)
		_add_box_proxy("StairRailProxy_%s_Out" % tag, Vector3(diag_len + 0.32, 1.36, 0.14), Vector3(x_mid_st, y_mid_st, sz_c + n_dir * 0.68), Vector3(0.0, 0.0, tilt_z))
		_add_box_proxy("StairRailEndBot_%s_Out" % tag, Vector3(0.14, 1.36, 0.14), Vector3(x_bot, FLOOR_Y + 0.68, sz_c + n_dir * 0.68))
		_add_box_proxy("StairRailEndTop_%s_Out" % tag, Vector3(0.14, 1.36, 0.14), Vector3(x_top, by + 0.68, sz_c + n_dir * 0.68))

		var z_rail_in: float = sz_c - n_dir * 0.66
		var in_x_top: float = -24.60 if tag == "SW" else x_top
		var in_frac: float = absf(in_x_top - x_bot) / maxf(run_len, 0.01)
		var in_y_top: float = lerpf(FLOOR_Y, by, in_frac)
		var in_run: float = absf(in_x_top - x_bot)
		var in_diag: float = sqrt(in_run * in_run + (in_y_top - FLOOR_Y) * (in_y_top - FLOOR_Y))
		_append_railing_run_mm(rail_iron_xf, rail_chev_xf, Vector3(x_bot, FLOOR_Y, z_rail_in), Vector3(in_x_top, in_y_top, z_rail_in), 5)
		_add_box_proxy("StairRailProxy_%s_In" % tag, Vector3(in_diag + 0.28, 1.36, 0.14), Vector3((x_bot + in_x_top) * 0.5, (FLOOR_Y + in_y_top) * 0.5 + 0.64, sz_c - n_dir * 0.68), Vector3(0.0, 0.0, tilt_z))
		_add_box_proxy("StairRailEndBot_%s_In" % tag, Vector3(0.14, 1.36, 0.14), Vector3(x_bot + x_dir_st * 0.02, FLOOR_Y + 0.68, sz_c - n_dir * 0.68))
		_add_box_proxy("StairRailEndTop_%s_In" % tag, Vector3(0.14, 1.36, 0.14), Vector3(in_x_top, in_y_top + 0.68, sz_c - n_dir * 0.68))

	_spawn_mm_boxes(mez, "MezzAndStairIronMM", rail_iron_xf, _mat_cast_iron)
	_spawn_mm_boxes(mez, "MezzAndStairChevronMM", rail_chev_xf, _mat_chevron)
	_spawn_mm_boxes(mez, "MezzStairTreadsMM", stair_tread_xf, _mat_grate)

	# Upper South Mezzanine Wall Telemetry Board overlooking the hall (cleanly between ArchRib_S_2 and S_3)
	_add_plaque(mez, "MezzObservationPlaque", Vector3(-14.70, by + 2.15, HALL_Z_MAX - 0.22), Vector3(0.0, 180.0, 0.0), 3.60, 0.44, "SHIFT SUPERVISOR OBSERVATION GALLERY", "ГАЛЕРЕЯ НАБЛЮДЕНИЯ НАЧАЛЬНИКА СМЕНЫ - БЩУ-4", Color("#ffb000"), true)


func _xf_beam_between(p0: Vector3, p1: Vector3, height_y: float, thick_z: float) -> Transform3D:
	var seg_vec: Vector3 = p1 - p0
	var full_len: float = seg_vec.length()
	if full_len < 0.01:
		return Transform3D.IDENTITY
	var x_ax: Vector3 = seg_vec / full_len
	var z_ax: Vector3 = x_ax.cross(Vector3.UP)
	if z_ax.length_squared() < 0.0001:
		z_ax = Vector3.FORWARD
	else:
		z_ax = z_ax.normalized()
	var y_ax: Vector3 = z_ax.cross(x_ax).normalized()
	var b: Basis = Basis(x_ax, y_ax, z_ax).scaled_local(Vector3(full_len, height_y, thick_z))
	return Transform3D(b, (p0 + p1) * 0.5)


func _append_railing_run_mm(iron_xf: Array[Transform3D], chev_xf: Array[Transform3D], p0: Vector3, p1: Vector3, post_count: int) -> void:
	if p0.distance_to(p1) < 0.1:
		return
	iron_xf.append(_xf_beam_between(p0 + Vector3(0.0, 0.54, 0.0), p1 + Vector3(0.0, 0.54, 0.0), 0.038, 0.038))
	chev_xf.append(_xf_beam_between(p0 + Vector3(0.0, 1.02, 0.0), p1 + Vector3(0.0, 1.02, 0.0), 0.038, 0.038))
	for pi: int in range(post_count + 1):
		var t: float = float(pi) / float(maxi(1, post_count))
		var pp: Vector3 = p0.lerp(p1, t)
		iron_xf.append(_xf_box(pp + Vector3(0.0, 0.525, 0.0), Vector3(0.044, 1.05, 0.044)))


func _build_cctv_surveillance_wall() -> void:
	var cctv_root: Node3D = Node3D.new()
	cctv_root.name = "CCTVSurveillanceWall"
	add_child(cctv_root)

	if _cctv_shader == null and ResourceLoader.exists(PATH_CCTV_SHADER):
		_cctv_shader = load(PATH_CCTV_SHADER) as Shader

	var bay_scene: PackedScene = load(PATH_CCTV_BAY_GLB) as PackedScene
	var ksp_scene: PackedScene = load(PATH_CHART_CABINET_GLB) as PackedScene
	var slots: Dictionary = _build_slot_map()

	# Preserved 8 Live Sector 84 World Cameras mounted across 4 side-by-side CCTV Monitor Bays on North Wall (Z = -51.35)
	var cam_feeds: Array[Dictionary] = [
		{"id": "CAM-01", "name": "TURBINE HALL K-500", "bay": 0, "tier": "upper", "pos": Vector3(5.40, 4.85, 19.20), "target": Vector3(0.45, 2.35, 3.20), "fov": 64.0, "zones": PackedStringArray(["turbine"])},
		{"id": "CAM-02", "name": "TURBINE GALLERY - HV", "bay": 1, "tier": "upper", "pos": Vector3(6.80, 4.10, 21.00), "target": Vector3(9.40, 1.85, 11.20), "fov": 66.0, "zones": PackedStringArray(["turbine"])},
		{"id": "CAM-03", "name": "REACTOR HALL ELENA", "bay": 2, "tier": "upper", "pos": Vector3(6.20, 4.40, -57.80), "target": Vector3(-0.40, 1.85, -72.80), "fov": 68.0, "zones": PackedStringArray(["reactor"])},
		{"id": "CAM-04", "name": "SPENT FUEL POOL", "bay": 3, "tier": "upper", "pos": Vector3(3.20, 4.80, -62.20), "target": Vector3(9.55, 1.15, -72.50), "fov": 64.0, "zones": PackedStringArray(["reactor"])},
		{"id": "CAM-05", "name": "NORTH CORRIDOR B1", "bay": 0, "tier": "lower", "pos": Vector3(1.15, 2.72, -31.80), "target": Vector3(0.0, 1.45, -49.50), "fov": 68.0, "zones": PackedStringArray(["north", "reactor"])},
		{"id": "CAM-06", "name": "ELEVATOR BAY B1", "bay": 1, "tier": "lower", "pos": Vector3(-1.35, 2.70, -37.00), "target": Vector3(2.20, 1.50, -40.00), "fov": 66.0, "zones": PackedStringArray(["north"])},
		{"id": "CAM-07", "name": "SOUTH CORRIDOR B1", "bay": 2, "tier": "lower", "pos": Vector3(1.15, 2.72, 31.40), "target": Vector3(0.0, 1.45, 48.00), "fov": 68.0, "zones": PackedStringArray(["approach", "workshop"])},
		{"id": "CAM-08", "name": "WORKSHOP B1", "bay": 3, "tier": "lower", "pos": Vector3(-0.75, 2.75, 51.80), "target": Vector3(3.60, 1.25, 55.60), "fov": 68.0, "zones": PackedStringArray(["workshop"])},
	]

	var bay_xs: Array[float] = [-18.75, -17.00, -15.25, -13.50]
	var wall_z: float = -51.35
	var bay_nodes: Array[Node3D] = []

	if bay_scene != null:
		for bi: int in range(bay_xs.size()):
			var bx: float = bay_xs[bi]
			var inst: Node3D = bay_scene.instantiate() as Node3D
			inst.name = "CCTVMonitorBay_%d" % bi
			inst.position = Vector3(bx, FLOOR_Y, wall_z)
			cctv_root.add_child(inst)
			_apply_cad_material_slots(inst, slots)
			_disable_all_shadows(inst)
			bay_nodes.append(inst)
			_add_box_proxy("CCTVBayProxy_%d" % bi, Vector3(1.70, 3.00, 0.86), Vector3(bx, FLOOR_Y + 1.50, wall_z))
			_add_plaque(inst, "CCTVBayHeaderPlaque_%d" % bi, Vector3(0.0, 2.74, 0.422), Vector3.ZERO, 1.22, 0.19, "BAY 0%d - CAMERA BANK" % (bi + 1), "СЕКЦИЯ ВИДЕОНАБЛЮДЕНИЯ №%d" % (bi + 1), Color("#ffb000"), false, true)

	if ksp_scene != null:
		for fi: int in range(2):
			var kx: float = -20.35 if fi == 0 else -11.90
			var kinst: Node3D = ksp_scene.instantiate() as Node3D
			kinst.name = "NorthChartCabinet_%d" % fi
			kinst.position = Vector3(kx, FLOOR_Y, wall_z)
			cctv_root.add_child(kinst)
			var k_slots: Dictionary = _build_slot_map()
			k_slots["glass_window"] = _mat_clear_bay_glass
			_apply_cad_material_slots(kinst, k_slots)
			_disable_all_shadows(kinst)
			_add_box_proxy("NorthKSPProxy_%d" % fi, Vector3(1.06, 2.70, 0.80), Vector3(kx, FLOOR_Y + 1.35, wall_z))

	_add_plaque(
		cctv_root,
		"CCTVWallHeaderPlaque",
		Vector3(-16.125, FLOOR_Y + 3.28, wall_z + 0.38),
		Vector3.ZERO,
		6.40,
		0.40,
		"SECTOR 84 CCTV SURVEILLANCE WALL",
		"ПОСТ ТЕЛЕНАБЛЮДЕНИЯ БЩУ-4 - КАМЕРЫ КТП-01 - КТП-08",
		Color("#33ff66"),
		true,
		false
	)

	for ci: int in range(cam_feeds.size()):
		var cf: Dictionary = cam_feeds[ci]
		var bi: int = int(cf["bay"])
		if bi >= bay_nodes.size():
			continue
		var bay: Node3D = bay_nodes[bi]
		var is_upper: bool = str(cf["tier"]) == "upper"
		var mon_y: float = 2.22 if is_upper else 1.38
		var mon_z: float = 0.30
		var tilt_deg: float = 8.0 if is_upper else 3.0

		var vp: SubViewport = SubViewport.new()
		vp.name = "CCTVViewport_%02d" % (ci + 1)
		vp.size = Vector2i(256, 160)
		vp.disable_3d = false
		vp.own_world_3d = false
		vp.transparent_bg = false
		vp.msaa_3d = Viewport.MSAA_DISABLED
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(vp)

		var cam: Camera3D = Camera3D.new()
		cam.name = "CCTVCamera3D_%02d" % (ci + 1)
		cam.fov = float(cf["fov"])
		cam.near = 0.15
		cam.far = 95.0
		cam.current = true
		vp.add_child(cam)
		cam.look_at_from_position(cf["pos"] as Vector3, cf["target"] as Vector3, Vector3.UP)

		var osd: _CCTVOSDOverlay = _CCTVOSDOverlay.new(_get_eng_font(), str(cf["id"]), str(cf["name"]), ci)
		osd.name = "CCTVOsd_%02d" % (ci + 1)
		osd.size = Vector2(256.0, 160.0)
		vp.add_child(osd)

		var smat: ShaderMaterial = ShaderMaterial.new()
		if _cctv_shader != null:
			smat.shader = _cctv_shader
		smat.set_shader_parameter("cctv_tex", vp.get_texture())
		smat.set_shader_parameter("phosphor_tint", Vector3(0.55, 0.96, 0.68) if ci % 2 == 0 else Vector3(0.72, 0.94, 0.78))
		smat.set_shader_parameter("agc_gain", 2.15)
		smat.set_shader_parameter("emission_boost", 1.48)
		smat.set_shader_parameter("cam_seed", float(ci) * 1.37)
		_cctv_materials.append(smat)
		_cctv_entries.append({"vp": vp, "cam": cam, "osd": osd, "mat": smat, "zones": cf["zones"]})

		var holder: Node3D = Node3D.new()
		holder.name = "CCTVScreenMount_%02d" % (ci + 1)
		holder.position = Vector3(0.0, mon_y, mon_z)
		holder.rotation_degrees = Vector3(tilt_deg, 0.0, 0.0)
		bay.add_child(holder)

		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(0.94, 0.53)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "CCTVScreenQuad_%02d" % (ci + 1)
		mi.mesh = qm
		mi.position = Vector3(0.0, 0.0, 0.015)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.material_override = smat
		holder.add_child(mi)

		_add_plaque(bay, "CCTVLabel_%s" % str(cf["id"]), Vector3(0.0, mon_y - 0.395, 0.408), Vector3.ZERO, 0.33, 0.072, str(cf["id"]), str(cf["name"]), Color("#ffb000"), false, true)


func _build_organic_briefing_and_dressing() -> void:
	var props: Node3D = Node3D.new()
	props.name = "ControlRoomOrganicAndLivedInProps"
	add_child(props)

	var slots: Dictionary = _build_slot_map()
	var k_slots: Dictionary = _build_slot_map()
	k_slots["glass_window"] = _mat_clear_bay_glass

	# 1. South Shift Briefing & Tea Lounge Zone (under South Mezzanine, X = -18.80..-11.60, Z = -34.20..-31.50)
	_add_box(props, "LoungeWoodWallPanel_S", Vector3(8.40, 1.85, 0.05), Vector3(-15.00, FLOOR_Y + 0.925, HALL_Z_MAX - 0.03), _mat_wood_panels)

	var brief_scene: PackedScene = load(PATH_BRIEFING_TABLE_GLB) as PackedScene
	if brief_scene != null:
		var bt: Node3D = brief_scene.instantiate() as Node3D
		bt.name = "ShiftBriefingTable"
		bt.position = Vector3(-14.60, FLOOR_Y, -34.25)
		bt.rotation_degrees = Vector3(0.0, 0.0, 0.0)
		props.add_child(bt)
		_apply_cad_material_slots(bt, slots)
		_disable_all_shadows(bt)
		_add_box_proxy("ShiftBriefingTableProxy", Vector3(2.62, 0.84, 1.18), Vector3(-14.60, FLOOR_Y + 0.42, -34.25))

	var sofa_scene: PackedScene = load(PATH_LOUNGE_SOFA_GLB) as PackedScene
	if sofa_scene != null:
		var sf: Node3D = sofa_scene.instantiate() as Node3D
		sf.name = "ShiftLoungeSofa"
		sf.position = Vector3(-14.60, FLOOR_Y, -32.15)
		sf.rotation_degrees = Vector3(0.0, 0.0, 0.0)
		props.add_child(sf)
		_apply_cad_material_slots(sf, slots)
		_disable_all_shadows(sf)
		_add_box_proxy("ShiftLoungeSofaProxy", Vector3(2.26, 0.88, 0.90), Vector3(-14.60, FLOOR_Y + 0.44, -32.15))

	var chair_scene: PackedScene = load(PATH_DRAPED_CHAIR_GLB) as PackedScene
	if chair_scene != null:
		for ci: int in range(3):
			var c_specs: Array[Dictionary] = [
				{"pos": Vector3(-15.30, FLOOR_Y, -35.25), "ry": 168.0},
				{"pos": Vector3(-13.85, FLOOR_Y, -35.20), "ry": -162.0},
				{"pos": Vector3(-16.55, FLOOR_Y, -34.20), "ry": 82.0},
			]
			var cs: Dictionary = c_specs[ci]
			var ch: Node3D = chair_scene.instantiate() as Node3D
			ch.name = "BriefingDrapedChair_%d" % ci
			ch.position = cs["pos"] as Vector3
			ch.rotation_degrees = Vector3(0.0, float(cs["ry"]), 0.0)
			props.add_child(ch)
			_apply_cad_material_slots(ch, slots)
			_disable_all_shadows(ch)
			_add_cyl_proxy("BriefingChairProxy_%d" % ci, 0.34, 1.05, (cs["pos"] as Vector3) + Vector3(0.0, 0.525, 0.0))

	# 2. Architectural Wall Telemetry, Master Moscow Clock & Shift Roster Boards (flanking East Wall Archway)
	var board_scene: PackedScene = load(PATH_TELEMETRY_BOARD_GLB) as PackedScene
	if board_scene != null:
		for bi: int in range(2):
			var bz: float = -45.60 if bi == 0 else -35.40
			var binst: Node3D = board_scene.instantiate() as Node3D
			binst.name = "WallTelemetryBoard_%d" % bi
			binst.position = Vector3(HALL_X_MAX - 0.18, FLOOR_Y + 1.82, bz)
			binst.rotation_degrees = Vector3(0.0, -90.0, 0.0)
			props.add_child(binst)
			_apply_cad_material_slots(binst, slots)
			_disable_all_shadows(binst)
			_add_plaque(binst, "TelemetryHeader", Vector3(0.0, 0.56, 0.112), Vector3.ZERO, 2.15, 0.18, "MOSCOW TIME - SHIFT ROSTER BShU-4" if bi == 0 else "SECTOR 84 RADIATION - SHIFT LOG", "ГРАФИК СМЕН БЩУ-4", Color("#ffb000"), true, true)

	# 3. Organic Potted Fiddle-Leaf Figs, Ferns & Rubber Plants (6 lush plants breaking industrial geometry!)
	var fig_scene: PackedScene = load(PATH_FIDDLE_PLANTER_GLB) as PackedScene
	var fern_scene: PackedScene = load(PATH_FERN_GLB) as PackedScene
	var rubber_scene: PackedScene = load(PATH_RUBBER_PLANT_GLB) as PackedScene
	var plant_specs: Array[Dictionary] = [
		{"name": "FiddleFig_ArchN", "scene": fig_scene, "pos": Vector3(-2.60, FLOOR_Y, -42.55), "ry": -135.0},
		{"name": "FiddleFig_ArchS", "scene": fig_scene, "pos": Vector3(-2.60, FLOOR_Y, -37.45), "ry": 135.0},
		{"name": "FiddleFig_LoungeW", "scene": fig_scene, "pos": Vector3(-18.20, FLOOR_Y, -32.10), "ry": 22.0},
		{"name": "FiddleFig_LoungeE", "scene": fig_scene, "pos": Vector3(-11.20, FLOOR_Y, -32.10), "ry": -28.0},
		{"name": "PottedFern_WestN", "scene": fern_scene, "pos": Vector3(-29.20, FLOOR_Y, -46.90), "ry": 32.0},
		{"name": "RubberPlant_WestS", "scene": rubber_scene, "pos": Vector3(-29.20, FLOOR_Y, -33.10), "ry": -36.0},
	]
	for pi: int in range(plant_specs.size()):
		var ps_d: Dictionary = plant_specs[pi]
		var p_sc: PackedScene = ps_d["scene"] as PackedScene
		if p_sc == null:
			p_sc = fig_scene
		if p_sc == null:
			continue
		var ppos: Vector3 = ps_d["pos"] as Vector3
		var pinst: Node3D = p_sc.instantiate() as Node3D
		pinst.name = str(ps_d["name"])
		pinst.position = ppos
		pinst.rotation_degrees = Vector3(0.0, float(ps_d["ry"]), 0.0)
		props.add_child(pinst)
		_apply_cad_material_slots(pinst, slots)
		_disable_all_shadows(pinst)
		_add_cyl_proxy("ControlPlantProxy_%d" % pi, 0.38, 1.65, ppos + Vector3(0.0, 0.825, 0.0))

	# 4. Flanking Relay Cabinets, Service Cart, Cable Octopus Hubs, Coat Tree, Radiators & Wall Safety Gear
	var ksp_scene: PackedScene = load(PATH_CHART_CABINET_GLB) as PackedScene
	if ksp_scene != null:
		for si: int in range(2):
			var kx: float = -25.60 + float(si) * 2.10
			var kinst: Node3D = ksp_scene.instantiate() as Node3D
			kinst.name = "NorthWestRelayCabinet_%d" % si
			kinst.position = Vector3(kx, FLOOR_Y, HALL_Z_MIN + 0.55)
			props.add_child(kinst)
			_apply_cad_material_slots(kinst, k_slots)
			_disable_all_shadows(kinst)
			_add_box_proxy("NWKspProxy_%d" % si, Vector3(1.06, 2.70, 0.80), Vector3(kx, FLOOR_Y + 1.35, HALL_Z_MIN + 0.55))

	var cart_scene: PackedScene = load(PATH_SERVICE_CART_GLB) as PackedScene
	if cart_scene != null:
		var cart: Node3D = cart_scene.instantiate() as Node3D
		cart.name = "MaintenanceOscilloscopeCart"
		cart.position = Vector3(-24.80, FLOOR_Y, -46.80)
		cart.rotation_degrees = Vector3(0.0, 34.0, 0.0)
		props.add_child(cart)
		_apply_cad_material_slots(cart, slots)
		_disable_all_shadows(cart)
		_add_box_proxy("ServiceCartProxy", Vector3(1.12, 1.22, 0.60), Vector3(-24.80, FLOOR_Y + 0.61, -46.80), Vector3(0.0, 34.0, 0.0))

	var pile_scene: PackedScene = load(PATH_CABLE_PILE_GLB) as PackedScene
	if pile_scene != null:
		for cpi: int in range(2):
			var cpos: Vector3 = Vector3(-28.40, FLOOR_Y, -49.50) if cpi == 0 else Vector3(-6.20, FLOOR_Y, -50.20)
			var cinst: Node3D = pile_scene.instantiate() as Node3D
			cinst.name = "ControlCableHub_%d" % cpi
			cinst.position = cpos
			cinst.rotation_degrees = Vector3(0.0, float(cpi) * 55.0, 0.0)
			props.add_child(cinst)
			_apply_cad_material_slots(cinst, slots)
			_disable_all_shadows(cinst)
			_add_cyl_proxy("CableHubProxy_%d" % cpi, 0.56, 2.40, cpos + Vector3(0.0, 1.20, 0.0))

	_spawn_shared_prop(props, "CoatRackLounge", PATH_COAT_RACK_GLB, Vector3(-10.20, FLOOR_Y, -32.20), Vector3(0.0, -42.0, 0.0))
	_add_cyl_proxy("CoatRackProxy", 0.34, 1.85, Vector3(-10.20, FLOOR_Y + 0.925, -32.20))
	_spawn_shared_prop(props, "TrashBinLounge", PATH_TRASH_BIN_GLB, Vector3(-17.30, FLOOR_Y, -32.10), Vector3.ZERO)
	_spawn_shared_prop(props, "TrashBinArch", PATH_TRASH_BIN_GLB, Vector3(-2.35, FLOOR_Y, -43.55), Vector3.ZERO)

	_spawn_shared_prop(props, "WallRadiator_SW", PATH_RADIATOR_GLB, Vector3(-19.80, FLOOR_Y + 0.14, HALL_Z_MAX - 0.04), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(props, "WallRadiator_SE", PATH_RADIATOR_GLB, Vector3(-8.80, FLOOR_Y + 0.14, HALL_Z_MAX - 0.04), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(props, "WallRadiator_NW", PATH_RADIATOR_GLB, Vector3(-28.60, FLOOR_Y + 0.14, HALL_Z_MIN + 0.04), Vector3.ZERO)

	# Shared 1984 Soviet Wall Safety, Breaker & Intercom Fixtures
	_spawn_shared_prop(props, "SouthWallBreakerSHO4", PATH_SHO4_BREAKER_GLB, Vector3(-5.80, FLOOR_Y + 1.58, HALL_Z_MAX - 0.04), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(props, "SouthWallFireKit", PATH_FIRE_STATION_GLB, Vector3(-3.80, FLOOR_Y + 0.90, HALL_Z_MAX - 0.04), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(props, "NorthWallHydrantPK4", PATH_PK4_HYDRANT_GLB, Vector3(-5.80, FLOOR_Y + 1.42, HALL_Z_MIN + 0.04), Vector3.ZERO)
	_spawn_shared_prop(props, "NorthWallFireKit", PATH_FIRE_STATION_GLB, Vector3(-8.20, FLOOR_Y + 0.90, HALL_Z_MIN + 0.04), Vector3.ZERO)
	_spawn_shared_prop(props, "WestRadSafetyBoard", PATH_RAD_BOARD_GLB, Vector3(HALL_X_MIN + 0.04, FLOOR_Y + 1.92, -47.80), Vector3(0.0, 90.0, 0.0))
	_spawn_shared_prop(props, "WestMaintScheduleBoard", PATH_MAINT_BOARD_GLB, Vector3(HALL_X_MIN + 0.04, FLOOR_Y + 1.92, -32.20), Vector3(0.0, 90.0, 0.0))
	_spawn_shared_prop(props, "EastWallClock", PATH_CLOCK_GLB, Vector3(HALL_X_MAX - 0.20, FLOOR_Y + 3.05, -40.00), Vector3(0.0, -90.0, 0.0))
	_spawn_shared_prop(props, "WestWallIntercom", PATH_TASH_PHONE_GLB, Vector3(HALL_X_MIN + 0.04, FLOOR_Y + 1.48, -35.10), Vector3(0.0, 90.0, 0.0))
	_spawn_shared_prop(props, "WestWallAptechka", PATH_APTECHKA_GLB, Vector3(HALL_X_MIN + 0.04, FLOOR_Y + 1.48, -44.90), Vector3(0.0, 90.0, 0.0))

	# Bolted Rubber Floor Cable-Protector Ramps linking Control Bay to North CCTV & South Briefing Zone
	_add_cable_ramp(props, "FloorCableRamp_N", Vector3(-13.80, FLOOR_Y, -46.80), 0.0)
	_add_cable_ramp(props, "FloorCableRamp_W", Vector3(-24.80, FLOOR_Y, -41.60), 90.0)
	_add_cable_ramp(props, "FloorCableRamp_E", Vector3(-9.20, FLOOR_Y, -37.20), 45.0)

	# Overhead Louvered Fluorescent Lamp Baffles across the 6.40m Cathedral Ceiling
	var baffle_scene: PackedScene = load(PATH_LAMP_BAFFLE_GLB) as PackedScene
	if baffle_scene != null:
		for lx: float in [-24.60, -17.20, -9.80]:
			for lz: float in [-46.20, -37.00]:
				var binst: Node3D = baffle_scene.instantiate() as Node3D
				binst.name = "LampBaffle_%d_%d" % [int(-lx * 10.0), int(-lz * 10.0)]
				binst.position = Vector3(lx, FLOOR_Y + HALL_HEIGHT - 0.01, lz)
				binst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
				props.add_child(binst)
				_apply_cad_material_slots(binst, slots)
				_disable_all_shadows(binst)


func _add_cable_ramp(parent: Node3D, r_name: String, pos: Vector3, yaw_deg: float) -> void:
	var r_root: Node3D = Node3D.new()
	r_root.name = r_name
	r_root.position = pos
	r_root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(r_root)
	_add_box(r_root, "RampBody", Vector3(1.80, 0.042, 0.42), Vector3(0.0, 0.021, 0.0), _mat_rubber_ramp)
	_add_box(r_root, "RampYellowLid", Vector3(1.76, 0.018, 0.22), Vector3(0.0, 0.046, 0.0), _mat_chevron)
	_add_cyl(r_root, "RampInnerCable", 0.024, 2.20, Vector3(0.0, 0.022, 0.0), _mat_cable, Vector3(0.0, 0.0, 90.0), 10)
	for bx: float in [-0.76, 0.0, 0.76]:
		for bz: float in [-0.17, 0.17]:
			_add_cyl(r_root, "RampBolt_%d_%d" % [int(bx * 100.0), int(bz * 100.0)], 0.012, 0.020, Vector3(bx, 0.048, bz), _mat_brass, Vector3.ZERO, 6)


func _build_control_occluders() -> void:
	var occ_root: Node3D = Node3D.new()
	occ_root.name = "ControlRoomOccluders"
	add_child(occ_root)

	var h_wx: float = HALL_X_MAX - HALL_X_MIN
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5

	var occ_specs: Array[Array] = [
		["Occ_Ctrl_Floor", Vector3(h_wx + 0.60, 0.24, h_wz + 0.60), Vector3(h_cx, FLOOR_Y - 0.54, h_cz)],
		["Occ_Ctrl_Ceil", Vector3(h_wx + 0.60, 0.24, h_wz + 0.60), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.16, h_cz)],
		["Occ_Ctrl_West", Vector3(0.32, HALL_HEIGHT + 0.40, h_wz + 0.40), Vector3(HALL_X_MIN - 0.18, FLOOR_Y + HALL_HEIGHT * 0.5, h_cz)],
		["Occ_Ctrl_North", Vector3(h_wx + 0.40, HALL_HEIGHT + 0.40, 0.32), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MIN - 0.18)],
		["Occ_Ctrl_South", Vector3(h_wx + 0.40, HALL_HEIGHT + 0.40, 0.32), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MAX + 0.18)],
		["Occ_Ctrl_East_N", Vector3(0.32, HALL_HEIGHT + 0.40, (-41.50 - HALL_Z_MIN)), Vector3(HALL_X_MAX, FLOOR_Y + HALL_HEIGHT * 0.5, (HALL_Z_MIN - 41.50) * 0.5)],
		["Occ_Ctrl_East_S", Vector3(0.32, HALL_HEIGHT + 0.40, (HALL_Z_MAX - (-38.50))), Vector3(HALL_X_MAX, FLOOR_Y + HALL_HEIGHT * 0.5, (-38.50 + HALL_Z_MAX) * 0.5)],
		["Occ_Ctrl_East_Hdr", Vector3(0.32, HALL_HEIGHT - 2.85, 3.00), Vector3(HALL_X_MAX, FLOOR_Y + 2.85 + (HALL_HEIGHT - 2.85) * 0.5, PORTAL_Z_CENTER)],
		["Occ_Vest_North", Vector3(VEST_X_MAX - VEST_X_MIN, VEST_HEIGHT + 0.20, 0.24), Vector3((VEST_X_MIN + VEST_X_MAX) * 0.5, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MIN - 0.10)],
		["Occ_Vest_South_W", Vector3(0.54 - VEST_X_MIN, VEST_HEIGHT + 0.20, 0.24), Vector3((VEST_X_MIN + 0.54) * 0.5, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.10)],
		["Occ_Vest_South_E", Vector3(VEST_X_MAX - 1.86, VEST_HEIGHT + 0.20, 0.24), Vector3((1.86 + VEST_X_MAX) * 0.5, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.10)],
		["Occ_Vest_East_N", Vector3(0.44, VEST_HEIGHT + 0.20, (PORTAL_Z_MIN - 0.07) - VEST_Z_MIN), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, (VEST_Z_MIN + PORTAL_Z_MIN - 0.07) * 0.5)],
		["Occ_Vest_East_S", Vector3(0.44, VEST_HEIGHT + 0.20, VEST_Z_MAX - (PORTAL_Z_MAX + 0.07)), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, (PORTAL_Z_MAX + 0.07 + VEST_Z_MAX) * 0.5)],
		["Occ_Vest_East_Lintel", Vector3(0.44, VEST_HEIGHT - (PORTAL_HEIGHT + 0.07), PORTAL_WIDTH + 0.14), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + (PORTAL_HEIGHT + 0.07) + (VEST_HEIGHT - (PORTAL_HEIGHT + 0.07)) * 0.5, PORTAL_Z_CENTER)],
		["Occ_Vest_Floor", Vector3(VEST_X_MAX - VEST_X_MIN, 0.20, VEST_Z_MAX - VEST_Z_MIN), Vector3((VEST_X_MIN + VEST_X_MAX) * 0.5, FLOOR_Y - 0.10, PORTAL_Z_CENTER)],
		["Occ_Vest_Ceil", Vector3(VEST_X_MAX - VEST_X_MIN, 0.20, VEST_Z_MAX - VEST_Z_MIN), Vector3((VEST_X_MIN + VEST_X_MAX) * 0.5, FLOOR_Y + VEST_HEIGHT + 0.10, PORTAL_Z_CENTER)],
	]
	for sp: Array in occ_specs:
		var oi: OccluderInstance3D = OccluderInstance3D.new()
		oi.name = str(sp[0])
		var bo: BoxOccluder3D = BoxOccluder3D.new()
		bo.size = sp[1] as Vector3
		oi.occluder = bo
		oi.position = sp[2] as Vector3
		occ_root.add_child(oi)
		_control_occluders.append(oi)


func _build_lighting_and_probe() -> void:
	var lroot: Node3D = Node3D.new()
	lroot.name = "ControlRoomLightingAndProbe"
	add_child(lroot)

	# 1. Dedicated Interior ReflectionProbe bounding Vestibule + 29m x 20.8m x 6.4m Hall
	var probe: ReflectionProbe = ReflectionProbe.new()
	probe.name = "ControlRoomReflectionProbe"
	probe.position = Vector3(-14.20, FLOOR_Y + 3.20, -41.60)
	probe.size = Vector3(33.5, 7.2, 22.0)
	probe.interior = true
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.intensity = 1.15
	probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	probe.ambient_color = Color("#0c1814")
	probe.ambient_color_energy = 0.34
	lroot.add_child(probe)

	# 2. Single Hero Shadow-Casting High-Bay Key SpotLight3D (sweeping Reserved Control Arc & Gantry Crane!)
	var hero_spot: SpotLight3D = SpotLight3D.new()
	hero_spot.name = "ControlHallHeroKeySpot"
	hero_spot.position = Vector3(-9.50, FLOOR_Y + 6.00, -40.00)
	hero_spot.look_at_from_position(hero_spot.position, Vector3(-17.50, FLOOR_Y + 0.80, -40.00), Vector3.UP)
	hero_spot.light_color = Color("#86bed6")
	hero_spot.light_energy = 38.0
	hero_spot.spot_range = 20.0
	hero_spot.spot_angle = 62.0
	hero_spot.spot_attenuation = 1.25
	hero_spot.light_volumetric_fog_energy = 0.85
	hero_spot.shadow_enabled = true
	hero_spot.distance_fade_enabled = false
	lroot.add_child(hero_spot)
	_facility_lights.append({"light": hero_spot, "base": 38.0})

	# 3. Directional Emerald Phosphor Bounce SpotLight3Ds off 8-Monitor CCTV Wall (replaces heavy LTC AreaLight3D for 4K >= 60 FPS!)
	for c_off: float in [-1.85, 1.85]:
		var cctv_spot: SpotLight3D = SpotLight3D.new()
		cctv_spot.name = "CCTVWallPhosphorSpot_%s" % ("W" if c_off < 0.0 else "E")
		cctv_spot.position = Vector3(-16.125 + c_off, FLOOR_Y + 2.05, -50.65)
		cctv_spot.look_at_from_position(cctv_spot.position, Vector3(-16.125 + c_off * 0.85, FLOOR_Y + 0.15, -45.20), Vector3.UP)
		cctv_spot.light_color = Color("#44ff82")
		cctv_spot.light_energy = 14.5
		cctv_spot.spot_range = 10.5
		cctv_spot.spot_angle = 72.0
		cctv_spot.spot_attenuation = 1.40
		cctv_spot.light_volumetric_fog_energy = 0.22
		cctv_spot.shadow_enabled = false
		lroot.add_child(cctv_spot)
		_facility_lights.append({"light": cctv_spot, "base": 14.5})

	var vest_spot: SpotLight3D = SpotLight3D.new()
	vest_spot.name = "VestibuleLspSpot"
	vest_spot.position = Vector3(0.35, FLOOR_Y + VEST_HEIGHT - 0.14, PORTAL_Z_CENTER)
	vest_spot.look_at_from_position(vest_spot.position, Vector3(0.35, FLOOR_Y, PORTAL_Z_CENTER), Vector3.FORWARD)
	vest_spot.light_color = Color("#ffd598")
	vest_spot.light_energy = 10.5
	vest_spot.spot_range = 6.2
	vest_spot.spot_angle = 72.0
	vest_spot.spot_attenuation = 1.38
	vest_spot.light_volumetric_fog_energy = 0.12
	vest_spot.shadow_enabled = false
	lroot.add_child(vest_spot)
	_facility_lights.append({"light": vest_spot, "base": 10.5})

	# 4. Warm Tungsten/Sodium Work Task Pools (Reserved Control Bays, West Mimic Bay, Briefing Table)
	var warm_spots: Array[Dictionary] = [
		{"name": "ReservedArcWarmSpot_C", "pos": Vector3(-15.80, FLOOR_Y + 5.80, -40.00), "tgt": Vector3(-15.80, FLOOR_Y, -40.00), "e": 28.0, "r": 11.0, "ang": 48.0, "vf": 0.30},
		{"name": "ReservedInspectorSpot", "pos": Vector3(-7.70, FLOOR_Y + 5.60, -35.90), "tgt": Vector3(-7.70, FLOOR_Y, -35.90), "e": 22.0, "r": 9.5, "ang": 44.0, "vf": 0.0},
		{"name": "ShiftBriefingTableSpot", "pos": Vector3(-14.60, FLOOR_Y + 3.15, -34.25), "tgt": Vector3(-14.60, FLOOR_Y + 0.75, -34.25), "e": 18.5, "r": 7.0, "ang": 60.0, "vf": 0.0},
		{"name": "WestMimicAlcoveSpot", "pos": Vector3(-24.80, FLOOR_Y + 5.30, -40.00), "tgt": Vector3(-30.10, FLOOR_Y + 1.50, -40.00), "e": 34.0, "r": 13.5, "ang": 76.0, "vf": 0.25},
	]
	for ws: Dictionary in warm_spots:
		var wsp: SpotLight3D = SpotLight3D.new()
		wsp.name = str(ws["name"])
		wsp.position = ws["pos"] as Vector3
		wsp.look_at_from_position(wsp.position, ws["tgt"] as Vector3, Vector3.FORWARD)
		wsp.light_color = Color("#ffa446")
		var be: float = float(ws["e"])
		wsp.light_energy = be
		wsp.spot_range = float(ws["r"])
		wsp.spot_angle = float(ws["ang"])
		wsp.spot_attenuation = 1.45
		wsp.light_volumetric_fog_energy = float(ws["vf"])
		wsp.shadow_enabled = false
		lroot.add_child(wsp)
		_facility_lights.append({"light": wsp, "base": be})

	# 4b. Overhead Baffle Down-Pools (cold mercury-blue & sage architectural wash, zero shadows/fog -> 4K >= 60 FPS!)
	for blx: float in [-24.60, -9.80]:
		for blz: float in [-46.20, -37.00]:
			var bsp: SpotLight3D = SpotLight3D.new()
			bsp.name = "HallBaffleDown_%d_%d" % [int(-blx * 10.0), int(-blz * 10.0)]
			bsp.position = Vector3(blx, FLOOR_Y + HALL_HEIGHT - 0.30, blz)
			bsp.look_at_from_position(bsp.position, Vector3(blx, FLOOR_Y, blz), Vector3.RIGHT)
			bsp.light_color = Color("#86c4d6")
			bsp.light_energy = 24.0
			bsp.spot_range = 11.2
			bsp.spot_angle = 78.0
			bsp.spot_attenuation = 1.28
			bsp.light_volumetric_fog_energy = 0.0
			bsp.shadow_enabled = false
			lroot.add_child(bsp)
			_facility_lights.append({"light": bsp, "base": 24.0})

	# 5. Controlled Cold Mercury-Blue & Architectural Vault Fills (brownout-linked)
	var fill_specs: Array[Dictionary] = [
		{"name": "VestibuleLight", "pos": Vector3(0.30, FLOOR_Y + 2.95, PORTAL_Z_CENTER), "col": Color("#e8b670"), "e": 7.0, "r": 7.5, "vf": 0.05},
		{"name": "HallVaultFill_NW", "pos": Vector3(-25.80, FLOOR_Y + 4.40, -47.20), "col": Color("#82bfd8"), "e": 13.5, "r": 14.5, "vf": 0.0},
		{"name": "HallVaultFill_SW", "pos": Vector3(-25.80, FLOOR_Y + 4.40, -34.20), "col": Color("#7eb8d0"), "e": 13.0, "r": 14.5, "vf": 0.0},
		{"name": "HallVaultFill_NE", "pos": Vector3(-8.40, FLOOR_Y + 5.10, -46.80), "col": Color("#86c4c6"), "e": 11.2, "r": 13.5, "vf": 0.0},
		{"name": "HallVaultFill_SE", "pos": Vector3(-7.60, FLOOR_Y + 4.85, -35.80), "col": Color("#ebb576"), "e": 9.8, "r": 11.8, "vf": 0.0},
		{"name": "MezzanineWalkFill", "pos": Vector3(-13.50, FLOOR_Y + 5.55, -32.60), "col": Color("#8ecae0"), "e": 10.6, "r": 12.8, "vf": 0.0},
	]
	for fs: Dictionary in fill_specs:
		var om: OmniLight3D = OmniLight3D.new()
		om.name = str(fs["name"])
		om.position = fs["pos"] as Vector3
		om.light_color = fs["col"] as Color
		var base_e: float = float(fs["e"])
		om.light_energy = base_e
		om.omni_range = float(fs["r"])
		om.omni_attenuation = 1.42
		om.light_volumetric_fog_energy = float(fs["vf"])
		om.shadow_enabled = false
		lroot.add_child(om)
		_facility_lights.append({"light": om, "base": base_e})
		if om.name == "HallVaultFill_SW":
			_flicker_light = om
			_flicker_base_energy = base_e

	# Wall & Mezzanine Bulkhead Cage Sconces
	var sconce_specs: Array[Dictionary] = [
		{"pos": Vector3(-2.90, FLOOR_Y + 5.85, -49.50), "rot": Vector3(0.0, 0.0, 0.0)},
		{"pos": Vector3(-2.90, FLOOR_Y + 5.85, -33.60), "rot": Vector3(0.0, 180.0, 0.0)},
		{"pos": Vector3(-22.00, FLOOR_Y + 5.65, HALL_Z_MAX - 0.06), "rot": Vector3(0.0, 180.0, 0.0)},
		{"pos": Vector3(-10.00, FLOOR_Y + 5.65, HALL_Z_MAX - 0.06), "rot": Vector3(0.0, 180.0, 0.0)},
		{"pos": Vector3(HALL_X_MIN + 0.06, FLOOR_Y + 3.05, -43.80), "rot": Vector3(0.0, 90.0, 0.0)},
		{"pos": Vector3(HALL_X_MIN + 0.06, FLOOR_Y + 3.05, -36.20), "rot": Vector3(0.0, 90.0, 0.0)},
	]
	for si: int in range(sconce_specs.size()):
		var sd: Dictionary = sconce_specs[si]
		_spawn_cage_lamp(lroot, "HallWallSconce_%d" % si, sd["pos"] as Vector3, sd["rot"] as Vector3, Vector3(1.15, 1.15, 1.15), _mat_lamp_bulb)

	var arch_red: OmniLight3D = OmniLight3D.new()
	arch_red.name = "ArchwayCrimsonPilot"
	arch_red.position = Vector3(HALL_X_MAX - 0.24, FLOOR_Y + 3.05, PORTAL_Z_CENTER)
	arch_red.light_color = Color("#ff2a2a")
	arch_red.light_energy = 1.8
	arch_red.omni_range = 3.6
	arch_red.omni_attenuation = 1.6
	arch_red.light_volumetric_fog_energy = 0.35
	arch_red.shadow_enabled = false
	lroot.add_child(arch_red)

	# 6. Physical Ceiling Emergency Klaxon Rotor Unit (#ff2a2a redline / meltdown sweep)
	var klaxon_mount: Node3D = Node3D.new()
	klaxon_mount.name = "ControlRoomKlaxonUnit"
	klaxon_mount.position = Vector3(-15.80, FLOOR_Y + HALL_HEIGHT - 0.04, -40.00)
	lroot.add_child(klaxon_mount)

	var k_base_mesh: CylinderMesh = CylinderMesh.new()
	k_base_mesh.top_radius = 0.15
	k_base_mesh.bottom_radius = 0.17
	k_base_mesh.height = 0.08
	k_base_mesh.radial_segments = 16
	var k_base: MeshInstance3D = MeshInstance3D.new()
	k_base.name = "KlaxonBase"
	k_base.mesh = k_base_mesh
	k_base.material_override = _mat_cast_iron
	k_base.position = Vector3(0.0, -0.04, 0.0)
	klaxon_mount.add_child(k_base)

	var k_cage_mesh: CylinderMesh = CylinderMesh.new()
	k_cage_mesh.top_radius = 0.12
	k_cage_mesh.bottom_radius = 0.12
	k_cage_mesh.height = 0.03
	k_cage_mesh.radial_segments = 16
	var k_cage: MeshInstance3D = MeshInstance3D.new()
	k_cage.name = "KlaxonBrassCollar"
	k_cage.mesh = k_cage_mesh
	k_cage.material_override = _mat_brass
	k_cage.position = Vector3(0.0, -0.09, 0.0)
	klaxon_mount.add_child(k_cage)

	var k_dome_mesh: SphereMesh = SphereMesh.new()
	k_dome_mesh.radius = 0.10
	k_dome_mesh.height = 0.20
	k_dome_mesh.radial_segments = 16
	k_dome_mesh.rings = 10
	var k_dome: MeshInstance3D = MeshInstance3D.new()
	k_dome.name = "KlaxonRedDome"
	k_dome.mesh = k_dome_mesh
	k_dome.material_override = _mat_led_red
	k_dome.position = Vector3(0.0, -0.15, 0.0)
	klaxon_mount.add_child(k_dome)

	_klaxon_rotor = Node3D.new()
	_klaxon_rotor.name = "KlaxonRotor"
	_klaxon_rotor.position = Vector3(0.0, -0.16, 0.0)
	klaxon_mount.add_child(_klaxon_rotor)

	for dir_x: float in [-1.0, 1.0]:
		var ksp: SpotLight3D = SpotLight3D.new()
		ksp.name = "KlaxonSweepSpot_%s" % ("E" if dir_x > 0.0 else "W")
		ksp.position = Vector3(dir_x * 0.12, 0.0, 0.0)
		ksp.look_at_from_position(ksp.position, Vector3(dir_x * 5.0, -1.65, 0.0), Vector3.UP)
		ksp.light_color = Color("#ff2a2a")
		ksp.light_energy = 0.0
		ksp.spot_range = 16.0
		ksp.spot_angle = 46.0
		ksp.spot_attenuation = 1.40
		ksp.light_volumetric_fog_energy = 0.85
		ksp.shadow_enabled = false
		ksp.visible = false
		_klaxon_rotor.add_child(ksp)
		_klaxon_spots.append(ksp)

	_klaxon_core_omni = OmniLight3D.new()
	_klaxon_core_omni.name = "KlaxonStandbyOmni"
	_klaxon_core_omni.position = Vector3(0.0, -0.16, 0.0)
	_klaxon_core_omni.light_color = Color("#ff2a2a")
	_klaxon_core_omni.light_energy = 0.95
	_klaxon_core_omni.omni_range = 5.5
	_klaxon_core_omni.omni_attenuation = 1.65
	_klaxon_core_omni.light_volumetric_fog_energy = 0.35
	_klaxon_core_omni.shadow_enabled = false
	klaxon_mount.add_child(_klaxon_core_omni)

	var amber_bulb: StandardMaterial3D = _make_std_mat("ArchBeaconAmber", Color("#c87c18"), 0.1, 0.15)
	amber_bulb.emission_enabled = true
	amber_bulb.emission = Color("#ffb000")
	amber_bulb.emission_energy_multiplier = 2.4
	for bz: float in [-41.35, -38.65]:
		_spawn_cage_lamp(lroot, "ArchWarningBeacon_%d" % int(-bz * 10.0), Vector3(HALL_X_MAX + 0.14, FLOOR_Y + 3.00, bz), Vector3(0.0, 90.0, 0.0), Vector3(0.95, 0.95, 0.95), amber_bulb)


func _build_volumetrics_and_dust() -> void:
	var vroot: Node3D = Node3D.new()
	vroot.name = "ControlRoomVolumetricsAndDust"
	add_child(vroot)

	var arc_fog: FogVolume = FogVolume.new()
	arc_fog.name = "ControlHallHazeVolume"
	arc_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	arc_fog.size = Vector3(11.5, 4.4, 9.5)
	arc_fog.position = Vector3(-16.00, FLOOR_Y + 3.00, -40.50)
	var arc_fog_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
		Color("#8ab4a6"),
		0.014,
		Vector3(0.22, 0.18, 0.22),
		Vector3(0.42, 0.36, 0.42),
		Vector3(0.014, 0.026, -0.010),
		Vector3(-0.018, 0.038, 0.014),
		Vector3(0.28, 0.24, 0.28),
		0.14,
		0.50,
		1.15,
		0.80,
		0.20,
		1.50
	)
	arc_fog.material = arc_fog_mat
	vroot.add_child(arc_fog)
	_owned_fog_mats.append(arc_fog_mat)

	var cctv_fog: FogVolume = FogVolume.new()
	cctv_fog.name = "CCTVWallPhosphorHaze"
	cctv_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	cctv_fog.size = Vector3(8.50, 3.60, 4.20)
	cctv_fog.position = Vector3(-16.125, FLOOR_Y + 2.20, -49.50)
	var cctv_fog_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
		Color("#5ad88c"),
		0.015,
		Vector3(0.24, 0.20, 0.24),
		Vector3(0.46, 0.38, 0.46),
		Vector3(-0.012, 0.024, 0.010),
		Vector3(0.016, 0.036, -0.012),
		Vector3(0.28, 0.26, 0.30),
		0.14,
		0.48,
		1.15,
		0.80,
		0.20,
		1.50
	)
	cctv_fog.material = cctv_fog_mat
	vroot.add_child(cctv_fog)
	_owned_fog_mats.append(cctv_fog_mat)

	if ResourceLoader.exists(PATH_DUST_MOTE_SHADER):
		var dsh: Shader = load(PATH_DUST_MOTE_SHADER) as Shader
		_dust_material = ShaderMaterial.new()
		_dust_material.shader = dsh
		_dust_material.set_shader_parameter("brightness", 0.30)

		var dquad: QuadMesh = QuadMesh.new()
		dquad.size = Vector2(1.0, 1.0)
		dquad.material = _dust_material

		var dust_specs: Array[Dictionary] = [
			{"name": "ControlHallWarmDust", "pos": Vector3(-16.00, FLOOR_Y + 2.80, -40.00), "ext": Vector3(6.80, 2.10, 5.20), "cnt": 48, "col": Color("#ffc97a"), "grav": Vector3(0.008, 0.014, -0.006), "smin": 0.018, "smax": 0.038},
			{"name": "CCTVWallEmeraldDust", "pos": Vector3(-16.12, FLOOR_Y + 2.10, -49.50), "ext": Vector3(3.40, 1.30, 1.50), "cnt": 32, "col": Color("#6affaa"), "grav": Vector3(-0.006, 0.012, 0.005), "smin": 0.016, "smax": 0.032},
		]
		for ds: Dictionary in dust_specs:
			var gp: GPUParticles3D = GPUParticles3D.new()
			gp.name = str(ds["name"])
			gp.position = ds["pos"] as Vector3
			gp.amount = int(ds["cnt"])
			gp.lifetime = 7.5
			gp.preprocess = 6.0
			gp.fixed_fps = 30
			var ex: Vector3 = ds["ext"] as Vector3
			gp.visibility_aabb = AABB(-ex - Vector3.ONE, ex * 2.0 + Vector3(2.0, 2.0, 2.0))
			gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			gp.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
			gp.draw_pass_1 = dquad

			var col: Color = ds["col"] as Color
			var grad: Gradient = Gradient.new()
			grad.offsets = PackedFloat32Array([0.0, 0.18, 0.78, 1.0])
			grad.colors = PackedColorArray([Color(col.r, col.g, col.b, 0.0), Color(col.r, col.g, col.b, 0.85), Color(col.r, col.g, col.b, 0.75), Color(col.r, col.g, col.b, 0.0)])
			var ramp: GradientTexture1D = GradientTexture1D.new()
			ramp.gradient = grad

			var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
			pm.emission_box_extents = ex
			pm.direction = Vector3(0.0, 1.0, 0.0)
			pm.spread = 180.0
			pm.initial_velocity_min = 0.01
			pm.initial_velocity_max = 0.04
			pm.gravity = ds["grav"] as Vector3
			pm.turbulence_enabled = true
			pm.turbulence_noise_strength = 0.12
			pm.turbulence_noise_scale = 2.0
			pm.scale_min = float(ds["smin"])
			pm.scale_max = float(ds["smax"])
			pm.color_ramp = ramp
			gp.process_material = pm
			vroot.add_child(gp)
			_vfx_emitters.append(gp)


func _build_atmosphere_decals() -> void:
	var droot: Node3D = Node3D.new()
	droot.name = "ControlRoomWeatheringDecals"
	add_child(droot)

	var scuff_tex: ImageTexture = _make_scuff_ring_texture()
	var tide_tex: ImageTexture = _make_damp_tide_texture()
	var grime_tex: ImageTexture = _make_floor_grime_texture()
	var st_bshu_tex: ImageTexture = _make_stencil_text_tex("БЩУ-4", "#cf9c28")
	var st_zone_tex: ImageTexture = _make_stencil_text_tex("ЗОНА УПРАВЛЕНИЯ", "#b88922")
	var st_res_tex: ImageTexture = _make_stencil_text_tex("РЕЗЕРВ", "#cf9c28")
	_decal_textures.append_array([scuff_tex, tide_tex, grime_tex, st_bshu_tex, st_zone_tex, st_res_tex])

	for ci: int in range(3):
		var cpos: Vector3 = [Vector3(-15.30, FLOOR_Y + 0.04, -35.25), Vector3(-13.85, FLOOR_Y + 0.04, -35.20), Vector3(-16.55, FLOOR_Y + 0.04, -34.20)][ci]
		_spawn_decal(droot, "ChairScuffDecal_%d" % ci, cpos, Vector3(1.30, 0.22, 1.30), Vector3.ZERO, scuff_tex, 0.72)

	var wall_tides: Array[Dictionary] = [
		{"name": "WallTide_N", "pos": Vector3(-16.10, FLOOR_Y + 0.14, HALL_Z_MIN + 0.02), "sz": Vector3(27.0, 0.28, 0.30), "rot": Vector3(90.0, 0.0, 0.0)},
		{"name": "WallTide_S", "pos": Vector3(-16.10, FLOOR_Y + 0.14, HALL_Z_MAX - 0.02), "sz": Vector3(27.0, 0.28, 0.30), "rot": Vector3(90.0, 180.0, 0.0)},
		{"name": "WallTide_W", "pos": Vector3(HALL_X_MIN + 0.02, FLOOR_Y + 0.14, -41.60), "sz": Vector3(19.5, 0.28, 0.30), "rot": Vector3(90.0, 90.0, 0.0)},
	]
	for wt: Dictionary in wall_tides:
		_spawn_decal(droot, str(wt["name"]), wt["pos"] as Vector3, wt["sz"] as Vector3, wt["rot"] as Vector3, tide_tex, 0.44)

	_spawn_decal(droot, "TrenchGrime_EW", Vector3(-15.90, FLOOR_Y + 0.04, -40.00), Vector3(27.50, 0.20, 1.35), Vector3.ZERO, grime_tex, 0.42)
	_spawn_decal(droot, "TrenchGrime_NS", Vector3(-17.50, FLOOR_Y + 0.04, -41.60), Vector3(1.35, 0.20, 19.00), Vector3.ZERO, grime_tex, 0.42)

	_spawn_decal(droot, "FloorStencil_BShU4", Vector3(-5.80, FLOOR_Y + 0.04, -38.30), Vector3(2.20, 0.22, 0.74), Vector3(0.0, 90.0, 0.0), st_bshu_tex, 0.86)
	_spawn_decal(droot, "FloorStencil_Zone", Vector3(-10.20, FLOOR_Y + 0.04, -41.70), Vector3(3.10, 0.22, 0.56), Vector3(0.0, 90.0, 0.0), st_zone_tex, 0.82)
	_spawn_decal(droot, "FloorStencil_Reserved", Vector3(-15.50, FLOOR_Y + 0.04, -45.10), Vector3(2.80, 0.22, 0.72), Vector3(0.0, 0.0, 0.0), st_res_tex, 0.86)


func _spawn_decal(parent: Node3D, d_name: String, pos: Vector3, sz: Vector3, rot_deg: Vector3, tex: Texture2D, mix: float) -> void:
	var d: Decal = Decal.new()
	d.name = d_name
	d.position = pos
	d.size = sz
	d.rotation_degrees = rot_deg
	d.texture_albedo = tex
	d.albedo_mix = mix
	d.normal_fade = 0.45
	d.upper_fade = 0.16
	d.lower_fade = 0.16
	d.cull_mask = 1
	d.distance_fade_enabled = true
	d.distance_fade_begin = 48.0
	d.distance_fade_length = 12.0
	parent.add_child(d)
	_all_decals.append(d)


func _make_scuff_ring_texture() -> ImageTexture:
	var s: int = 128
	var img: Image = Image.create(s, s, false, Image.FORMAT_RGBA8)
	for py: int in range(s):
		for px: int in range(s):
			var u: float = (float(px) / float(s - 1)) * 2.0 - 1.0
			var v: float = (float(py) / float(s - 1)) * 2.0 - 1.0
			var r: float = sqrt(u * u + v * v)
			var ang: float = atan2(v, u)
			var ring: float = exp(-pow((r - 0.58) / 0.18, 2.0)) * 0.75 + exp(-pow((r - 0.34) / 0.22, 2.0)) * 0.35
			var n: float = fposmod(sin(ang * 7.0 + r * 19.0) * 4375.5, 1.0)
			var a: float = clampf(ring * (0.55 + 0.45 * n) * (1.0 - smoothstep(0.75, 0.98, r)), 0.0, 0.62)
			img.set_pixel(px, py, Color(0.05, 0.055, 0.05, a))
	return ImageTexture.create_from_image(img)


func _make_damp_tide_texture() -> ImageTexture:
	var w: int = 256
	var h: int = 128
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for py: int in range(h):
		var vy: float = float(py) / float(h - 1)
		for px: int in range(w):
			var ux: float = float(px) / float(w - 1)
			var wave: float = 0.16 * sin(ux * TAU * 4.0) + 0.08 * cos(ux * TAU * 9.0 + 1.3)
			var edge: float = smoothstep(0.22 + wave, 0.96, vy)
			img.set_pixel(px, py, Color(0.045, 0.052, 0.045, clampf(edge * 0.68, 0.0, 0.72)))
	return ImageTexture.create_from_image(img)


func _make_floor_grime_texture() -> ImageTexture:
	var w: int = 256
	var h: int = 128
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for py: int in range(h):
		var v: float = float(py) / float(h - 1)
		for px: int in range(w):
			var u: float = float(px) / float(w - 1)
			var env_x: float = smoothstep(0.0, 0.14, u) * (1.0 - smoothstep(0.86, 1.0, u))
			var env_y: float = smoothstep(0.0, 0.20, v) * (1.0 - smoothstep(0.80, 1.0, v))
			var blotch: float = 0.5 + 0.5 * sin(u * 29.0 + sin(v * 11.0)) * cos(v * 17.0)
			img.set_pixel(px, py, Color(0.04, 0.045, 0.04, clampf(env_x * env_y * (0.28 + 0.45 * blotch), 0.0, 0.60)))
	return ImageTexture.create_from_image(img)


func _make_stencil_text_tex(text_str: String, hex_col: String) -> ImageTexture:
	var glyphs: Dictionary = {
		"А": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
		"Б": ["11111", "10000", "10000", "11110", "10001", "10001", "11110"],
		"В": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
		"Е": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
		"З": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
		"И": ["10001", "10001", "10011", "10101", "11001", "10001", "10001"],
		"Л": ["00111", "01001", "01001", "01001", "01001", "01001", "10001"],
		"Н": ["10001", "10001", "10001", "11111", "10001", "10001", "10001"],
		"О": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
		"П": ["11111", "10001", "10001", "10001", "10001", "10001", "10001"],
		"Р": ["11110", "10001", "10001", "11110", "10000", "10000", "10000"],
		"У": ["10001", "10001", "10001", "01111", "00001", "00001", "11110"],
		"Щ": ["10101", "10101", "10101", "10101", "10101", "11111", "00001"],
		"Я": ["01111", "10001", "10001", "01111", "00101", "01001", "10001"],
		"4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
		"-": ["00000", "00000", "00000", "11111", "00000", "00000", "00000"],
		" ": ["00000", "00000", "00000", "00000", "00000", "00000", "00000"],
	}
	var cw: int = text_str.length()
	var w: int = clampi(cw * 22 + 24, 128, 384)
	var h: int = 64
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var pc: Color = Color(hex_col)
	var start_x: int = int((w - (cw * 18 - 4)) * 0.5)
	for ci: int in range(cw):
		var ch_s: String = text_str.substr(ci, 1)
		if not glyphs.has(ch_s):
			continue
		var rows: Array = glyphs[ch_s] as Array
		for gy: int in range(7):
			var row_s: String = str(rows[gy])
			for gx: int in range(5):
				if row_s.substr(gx, 1) != "1":
					continue
				for sy: int in range(5):
					for sx: int in range(3):
						var px: int = start_x + ci * 18 + gx * 3 + sx
						var py: int = 14 + gy * 5 + sy
						if px >= 0 and px < w and py >= 0 and py < h:
							var chip: float = fposmod(sin(float(px) * 19.3 + float(py) * 41.7) * 931.7, 1.0)
							if chip > 0.14:
								img.set_pixel(px, py, Color(pc.r, pc.g, pc.b, clampf(0.58 + 0.34 * chip, 0.0, 0.88)))
	return ImageTexture.create_from_image(img)


func _make_safety_chart_texture() -> ImageTexture:
	var w: int = 256
	var h: int = 192
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var paper: Color = Color("#d9cfa8")
	var border: Color = Color("#222824")
	var red_hdr: Color = Color("#8f1c16")
	var warn_yel: Color = Color("#d19a1c")
	img.fill(paper)
	for y: int in range(h):
		for x: int in range(w):
			if x < 6 or x >= w - 6 or y < 6 or y >= h - 6:
				img.set_pixel(x, y, border)
			elif y >= 10 and y < 38 and x >= 10 and x < w - 10:
				img.set_pixel(x, y, red_hdr)
			elif y >= 48 and y < 142 and x >= 16 and x < 110:
				var dx: float = float(x) - 63.0
				var dy: float = float(y) - 95.0
				var r2: float = dx * dx + dy * dy
				if r2 < 1444.0:
					var ang: float = atan2(dy, dx)
					var sector: int = posmod(int(floor((ang + PI) / (PI / 3.0))), 2)
					if r2 < 64.0 or (r2 > 144.0 and r2 < 1156.0 and sector == 0):
						img.set_pixel(x, y, border)
					else:
						img.set_pixel(x, y, warn_yel)
			elif x >= 122 and x < w - 16 and y >= 50 and y < 168:
				if (y - 50) % 14 < 4:
					img.set_pixel(x, y, border)
			elif y >= 152 and y < 176 and x >= 16 and x < 110:
				img.set_pixel(x, y, red_hdr if y < 162 else border)
	return ImageTexture.create_from_image(img)


func _build_spatial_audio() -> void:
	if Engine.is_editor_hint():
		return
	if DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	var aud_specs: Array[Dictionary] = [
		{"name": "BShUHallVentHum", "path": PATH_AUDIO_HUM, "pos": Vector3(-16.00, FLOOR_Y + 3.2, -41.60), "db": -16.0, "dist": 24.0, "pitch": 0.94},
		{"name": "CCTVWallRelayBuzz", "path": PATH_AUDIO_RELAY, "pos": Vector3(-16.12, FLOOR_Y + 1.8, -50.60), "db": -18.0, "dist": 14.0, "pitch": 1.12},
		{"name": "BShUFluorescentBallastBuzz", "path": PATH_AUDIO_BALLAST, "pos": Vector3(-9.80, FLOOR_Y + 5.2, -37.00), "db": -21.0, "dist": 16.0, "pitch": 0.98},
		{"name": "SubfloorTurbineRumble", "path": PATH_AUDIO_SUBFLOOR, "pos": Vector3(-15.80, FLOOR_Y + 0.2, -40.00), "db": -24.0, "dist": 20.0, "pitch": 0.68},
		{"name": "ControlRoomDosimeterTick", "path": PATH_AUDIO_GEIGER, "pos": Vector3(-24.80, FLOOR_Y + 1.3, -46.80), "db": -25.0, "dist": 9.0, "pitch": 1.00},
	]
	for sp: Dictionary in aud_specs:
		var p: String = str(sp.get("path_fix", sp["path"]))
		if not ResourceLoader.exists(p):
			continue
		var stream: AudioStream = load(p) as AudioStream
		if stream == null:
			continue
		var ap: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		ap.name = str(sp["name"])
		ap.stream = stream
		ap.position = sp["pos"] as Vector3
		ap.volume_db = float(sp["db"])
		ap.max_distance = float(sp["dist"])
		ap.pitch_scale = float(sp["pitch"])
		ap.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		ap.autoplay = true
		add_child(ap)
		_audio_players.append(ap)


func _build_slot_map() -> Dictionary:
	return {
		"cast_iron": _mat_cast_iron,
		"forged_steel": _mat_forged_steel,
		"chrome_bezel": _mat_stainless,
		"brass": _mat_brass,
		"copper_bus": _mat_copper,
		"ceramic_white": _mat_ceramic,
		"enamel_olive": _mat_olive,
		"bakelite": _mat_bakelite,
		"cable_jacket": _mat_cable,
		"hazard_yellow": _mat_chevron,
		"alarm_red": _mat_alarm_red,
		"glass_window": _mat_glass,
		"led_green": _mat_led_green,
		"led_amber": _mat_led_amber,
		"led_red": _mat_led_red,
		"lamp_bulb": _mat_lamp_bulb,
		"plaque_pad": _mat_plaque_pad,
		"aged_paper": _mat_aged_paper,
		"safety_chart": _mat_safety_chart,
		"wood_walnut": _mat_wood_walnut,
		"wooden_panels": _mat_wood_panels,
		"vinyl_brown": _mat_vinyl_brown,
		"terrazzo_stone": _mat_terrazzo,
		"wool_cloth": _mat_wool_cloth,
		"soil_dirt": _mat_soil,
		"plant_foliage": _mat_plant_foliage,
		"brushed_concrete": _mat_rib_cad,
	}


func _spawn_shared_prop(parent: Node3D, p_name: String, path: String, pos: Vector3, rot_deg: Vector3) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var ps: PackedScene = load(path) as PackedScene
	if ps == null:
		return null
	var inst: Node3D = ps.instantiate() as Node3D
	inst.name = p_name
	inst.position = pos
	inst.rotation_degrees = rot_deg
	parent.add_child(inst)
	_apply_cad_material_slots(inst, {
		"cast_iron": _mat_cast_iron,
		"forged_steel": _mat_forged_steel,
		"dark_steel": _mat_forged_steel,
		"chrome": _mat_stainless,
		"brass": _mat_brass,
		"enamel_olive": _mat_olive,
		"enamel_cabinet": _mat_olive,
		"enamel_grey": _mat_forged_steel,
		"bakelite": _mat_bakelite,
		"alarm_red": _mat_alarm_red,
		"leather": _mat_vinyl_brown,
		"glass": _mat_glass,
		"glass_window": _mat_clear_bay_glass,
		"porcelain_white": _mat_ceramic,
		"safety_chart": _mat_safety_chart,
		"diffuser": _mat_lamp_bulb,
		"phosphor": _mat_led_green,
		"wood": _mat_wood_walnut,
		"coat_wool": _mat_wool_cloth,
		"fur_ushanka": _mat_vinyl_brown,
		"copper_pipe": _mat_copper,
	})
	return inst


func _spawn_cage_lamp(parent: Node3D, l_name: String, pos: Vector3, rot_deg: Vector3, sc: Vector3, bulb_mat: Material) -> void:
	if not ResourceLoader.exists(PATH_CAGE_LAMP_GLB):
		return
	var ps: PackedScene = load(PATH_CAGE_LAMP_GLB) as PackedScene
	if ps == null:
		return
	var inst: Node3D = ps.instantiate() as Node3D
	inst.name = l_name
	inst.position = pos
	inst.rotation_degrees = rot_deg
	inst.scale = sc
	parent.add_child(inst)
	_apply_cad_material_slots(inst, {
		"cast_iron": _mat_cast_iron,
		"forged_steel": _mat_forged_steel,
		"brass": _mat_brass,
		"glass": bulb_mat,
	})
	_disable_shadow_on_slot(inst, "glass")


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
		var hit: bool = mi.name.to_lower().contains(slot_substr)
		if not hit and mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				if smat != null and smat.resource_name.to_lower().contains(slot_substr):
					hit = true
					break
		if hit:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_shadow_on_slot(ch, slot_substr)


func _disable_all_shadows(node: Node) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_all_shadows(ch)


func _spawn_mm_boxes(parent: Node3D, m_name: String, xforms: Array[Transform3D], mat: Material, cast_shadow_on: bool = false) -> void:
	if xforms.is_empty():
		return
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = m_name
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow_on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var bm: BoxMesh = BoxMesh.new()
	bm.size = Vector3.ONE
	mm.mesh = bm
	mm.instance_count = xforms.size()
	for i: int in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	parent.add_child(mmi)


func _xf_box(center: Vector3, sz: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> Transform3D:
	var b: Basis = Basis.from_euler(Vector3(deg_to_rad(rot_deg.x), deg_to_rad(rot_deg.y), deg_to_rad(rot_deg.z)))
	return Transform3D(b.scaled_local(sz), center)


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
	is_small: bool = false
) -> void:
	var root: Node3D = Node3D.new()
	root.name = p_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	var f_mi: MeshInstance3D = _add_box(root, "PlaqueBevelFrame", Vector3(pw + 0.032, ph + 0.032, 0.012), Vector3.ZERO, _mat_forged_steel)
	f_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var b_mi: MeshInstance3D = _add_box(root, "BackingPlate", Vector3(pw, ph, 0.015), Vector3(0.0, 0.0, 0.001), _mat_plaque)
	b_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var r_mesh: CylinderMesh = CylinderMesh.new()
	r_mesh.radial_segments = 6
	r_mesh.rings = 1
	r_mesh.top_radius = 0.008
	r_mesh.bottom_radius = 0.008
	r_mesh.height = 0.008
	var rx: float = pw * 0.5 - 0.018
	var ry: float = ph * 0.5 - 0.018
	for ri: int in range(4):
		var sx: float = -rx if (ri % 2 == 0) else rx
		var sy: float = ry if (ri < 2) else -ry
		var riv: MeshInstance3D = MeshInstance3D.new()
		riv.name = "PlaqueRivet_%d" % ri
		riv.mesh = r_mesh
		riv.material_override = _mat_brass
		riv.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		riv.position = Vector3(sx, sy, 0.009)
		riv.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		root.add_child(riv)

	var t_lbl: Label3D = Label3D.new()
	t_lbl.name = "PlaqueTitle"
	t_lbl.text = title_txt
	t_lbl.font = _get_eng_font() if use_kremlin else _get_cyr_font()
	t_lbl.font_size = 24 if is_small else 32
	var max_w_t: float = (pw * 0.88) / maxf(float(title_txt.length()) * (16.0 if is_small else 22.0), 1.0)
	var h_scale_t: float = ph * (0.016 if sub_txt.is_empty() else 0.011)
	t_lbl.pixel_size = clampf(minf(h_scale_t, max_w_t), 0.00055, 0.0042)
	t_lbl.modulate = title_col
	t_lbl.outline_size = 0
	t_lbl.position = Vector3(0.0, ph * 0.16 if not sub_txt.is_empty() else 0.0, 0.010)
	root.add_child(t_lbl)

	if not sub_txt.is_empty():
		var s_lbl: Label3D = Label3D.new()
		s_lbl.name = "PlaqueSub"
		s_lbl.text = sub_txt
		s_lbl.font = _get_cyr_font()
		s_lbl.font_size = 18 if is_small else 24
		var max_w_s: float = (pw * 0.88) / maxf(float(sub_txt.length()) * (12.0 if is_small else 16.0), 1.0)
		s_lbl.pixel_size = clampf(minf(ph * 0.0085, max_w_s), 0.00045, 0.0028)
		s_lbl.modulate = Color("#e6dec3")
		s_lbl.outline_size = 0
		s_lbl.position = Vector3(0.0, -ph * 0.22, 0.010)
		root.add_child(s_lbl)


func _add_world_uv_box(parent: Node3D, m_name: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_box(parent: Node3D, m_name: String, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_cyl(parent: Node3D, m_name: String, radius: float, height: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 16) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = segs
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_box_proxy(p_name: String, size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = pos
	cs.rotation_degrees = rot_deg
	_static_body.add_child(cs)
	_proxy_count += 1


func _add_cyl_proxy(p_name: String, radius: float, height: float, pos: Vector3) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var cy: CylinderShape3D = CylinderShape3D.new()
	cy.radius = radius
	cy.height = height
	cs.shape = cy
	cs.position = pos
	_static_body.add_child(cs)
	_proxy_count += 1


func _get_eng_font() -> Font:
	if _eng_font == null and ResourceLoader.exists(PATH_KREMLIN_FONT):
		_eng_font = load(PATH_KREMLIN_FONT) as Font
	if _eng_font == null:
		return _get_cyr_font()
	return _eng_font


func _get_cyr_font() -> SystemFont:
	if _cyr_font == null:
		_cyr_font = SystemFont.new()
		_cyr_font.font_names = PackedStringArray(["Consolas", "Courier New", "Liberation Mono", "DejaVu Sans Mono"])
	return _cyr_font


class _CCTVOSDOverlay extends Control:
	var _font: Font
	var _cam_id: String = "CAM-01"
	var _cam_name: String = ""
	var _seed_idx: int = 0
	var _sim_t: float = 0.0

	func _init(f: Font = null, cid: String = "CAM-01", cname: String = "", idx: int = 0) -> void:
		_font = f
		_cam_id = cid
		_cam_name = cname
		_seed_idx = idx
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_sim_time(t: float) -> void:
		_sim_t = t
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var f: Font = _font if _font != null else ThemeDB.fallback_font
		var osd_green: Color = Color(0.05, 0.96, 0.20, 1.0)
		var rec_red: Color = Color(0.98, 0.08, 0.08, 1.0)

		var pad: float = 16.0
		var bl: float = 14.0
		draw_line(Vector2(pad, pad), Vector2(pad + bl, pad), osd_green, 1.5)
		draw_line(Vector2(pad, pad), Vector2(pad, pad + bl), osd_green, 1.5)
		draw_line(Vector2(w - pad, pad), Vector2(w - pad - bl, pad), osd_green, 1.5)
		draw_line(Vector2(w - pad, pad), Vector2(w - pad, pad + bl), osd_green, 1.5)
		draw_line(Vector2(pad, h - pad), Vector2(pad + bl, h - pad), osd_green, 1.5)
		draw_line(Vector2(pad, h - pad), Vector2(pad, h - pad - bl), osd_green, 1.5)
		draw_line(Vector2(w - pad, h - pad), Vector2(w - pad - bl, h - pad), osd_green, 1.5)
		draw_line(Vector2(w - pad, h - pad), Vector2(w - pad, h - pad - bl), osd_green, 1.5)

		draw_string(f, Vector2(22.0, 29.0), "%s - %s" % [_cam_id, _cam_name], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, osd_green)
		var sec_tot: int = 23 + int(floor(_sim_t)) + _seed_idx * 7
		var mm: int = 23 + (sec_tot / 60)
		var ss: int = sec_tot % 60
		draw_string(f, Vector2(22.0, h - 21.0), "1984-04-26  01:%02d:%02d  CH%02d" % [mm, ss, _seed_idx + 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 10, osd_green)

		if (int(floor(_sim_t * 2.0)) + _seed_idx) % 2 == 0:
			draw_circle(Vector2(w - 58.0, 25.0), 4.0, rec_red)
			draw_string(f, Vector2(w - 50.0, 29.0), "REC", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, rec_red)
