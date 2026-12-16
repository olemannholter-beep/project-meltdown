@tool
class_name ExteriorCompound3D
extends Node3D

## Sector 84 Colossal RBMK-1000 Exterior Compound & 5.5m PO-2 Barbed-Wire Perimeter Fortress (Milestone 1).
## Aligns seamlessly with Floor 1 Lobby West Main Entrance (X = -14.52, Y = +5.00, Z = -40.00):
##   - Walkable 160m x 220m West Approach Courtyard & N/S Service Roads at grade Y = +4.40m
##   - Z = -40.0 West Highway Corridor extending straight West through the Siberian taiga pine forest
##   - 5.5m PO-2 diamond-relief precast concrete wall w/ angled Y-brackets, barbed & concertina razor wire
##   - 4 Concrete Corner Guard Watchtowers w/ sweeping cold-white searchlights & crimson aviation beacons
##   - Monumental RBMK-1000 Plant Exterior: Admin/Lobby Tower, 50m Reactor Block 4, 135m red/white VT-2
##     Vent Stack w/ steel truss crown, and Ribbed Turbine Hall Exterior (zero B1/F1-F3 interior overlap)
##   - Siberian Taiga Pine Forest, distant 330kV pylons & glowing Atomgrad-84 panel-block skyline
##   - 100% Static GDScript typing, analytical Jolt BoxShape3D proxies (trimesh=0), zero-leak _exit_tree()

const GRADE_Y: float = 4.40
const LOBBY_FLOOR_Y: float = 5.00
const ROAD_Z_CENTER: float = -40.00

enum SurfaceType {
	ASPHALT = 0,
	GRAVEL = 1,
	SNOW = 2,
}

const PATH_LADA_SCENE: String = "res://modules/vehicles/Lada2106Vehicle3D.tscn"

const WALL_X_WEST: float = -175.80
const WALL_X_EAST: float = 125.00
const WALL_Z_NORTH: float = -150.00
const WALL_Z_SOUTH: float = 70.00
const WALL_SEG_LEN: float = 4.00
const KPP_GAP_Z_MIN: float = -48.00
const KPP_GAP_Z_MAX: float = -32.00

const PATH_PO2_WALL_GLB: String = "res://assets/models/exterior/po2_concrete_wall_segment.glb"
const PATH_PO2_CORNER_GLB: String = "res://assets/models/exterior/po2_concrete_wall_corner.glb"
const PATH_WATCHTOWER_GLB: String = "res://assets/models/exterior/soviet_guard_watchtower.glb"
const PATH_VT2_CROWN_GLB: String = "res://assets/models/exterior/vt2_vent_stack_crown.glb"
const PATH_FACADE_BAY_GLB: String = "res://assets/models/exterior/rbmk_brutalist_facade_bay.glb"
const PATH_ABK4_FACADE_GLB: String = "res://assets/models/exterior/abk4_admin_tower_facade.glb"
const PATH_CATWALK_DUCT_GLB: String = "res://assets/models/exterior/rbmk_exterior_catwalk_duct.glb"
const PATH_ROOFTOP_SUPER_GLB: String = "res://assets/models/exterior/rbmk_rooftop_superstructure.glb"
const PATH_MEDALLION_GLB: String = "res://assets/models/exterior/rbmk_soviet_monumental_medallion.glb"
const PATH_SERVICE_ANNEX_GLB: String = "res://assets/models/exterior/rbmk_ground_service_annex.glb"
const PATH_STELE_GLB: String = "res://assets/models/exterior/peaceful_atom_stele.glb"
const PATH_BILLBOARD_GLB: String = "res://assets/models/exterior/soviet_dosimetry_billboard.glb"
const PATH_ZIL131_GLB: String = "res://assets/models/exterior/soviet_zil131_shift_truck.glb"
const PATH_FLOOD_MAST_GLB: String = "res://assets/models/exterior/exterior_floodlight_mast.glb"
const PATH_PIPE_BRIDGE_GLB: String = "res://assets/models/exterior/exterior_steam_pipe_bridge.glb"
const PATH_COOLING_TOWER_GLB: String = "res://assets/models/exterior/rbmk_cooling_tower_90m.glb"
const PATH_TRANSFORMER_330_GLB: String = "res://assets/models/exterior/hv_stepup_transformer_330kv.glb"
const PATH_GANTRY_330_GLB: String = "res://assets/models/exterior/hv_portal_gantry_330kv.glb"
const PATH_BREAKER_330_GLB: String = "res://assets/models/exterior/hv_breaker_isolator_330kv.glb"
const PATH_FONT_VT323: String = "res://assets/fonts/VT323-Regular.ttf"
const PATH_FONT_COURIER: String = "res://assets/fonts/CourierPrime-Bold.ttf"

const PATH_GROUND_SHADER: String = "res://modules/exterior/shaders/exterior_ground_snow_asphalt.gdshader"
const PATH_PAVED_ROAD_SHADER: String = "res://modules/exterior/shaders/exterior_paved_asphalt_road.gdshader"
const PATH_CONCRETE_SHADER: String = "res://modules/exterior/shaders/exterior_precast_concrete.gdshader"
const PATH_MONOLITH_SHADER: String = "res://modules/exterior/shaders/rbmk_monolith_facade.gdshader"
const PATH_WINDOW_SHADER: String = "res://modules/exterior/shaders/rbmk_industrial_window.gdshader"
const PATH_MOSAIC_SHADER: String = "res://modules/exterior/shaders/soviet_mosaic_mural.gdshader"
const PATH_BEAM_CONE_SHADER: String = "res://modules/exterior/shaders/searchlight_beam_cone.gdshader"
const PATH_BANNER_WIND_SHADER: String = "res://modules/exterior/shaders/abk4_velvet_banner_wind.gdshader"
const PATH_NOISE_TEX: String = "res://modules/turbine_hall/materials/wet_floor_puddle_noise_512.png"

const PATH_SNOW2_DIFF: String = "res://assets/materials/polyhaven/snow_02/snow_02_diff_2k.png"
const PATH_SNOW2_NOR: String = "res://assets/materials/polyhaven/snow_02/snow_02_nor_gl_2k.png"
const PATH_SNOW2_ARM: String = "res://assets/materials/polyhaven/snow_02/snow_02_arm_2k.png"

const PATH_DIRTY_DIFF: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_diff_2k.png"
const PATH_DIRTY_NOR: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_nor_gl_2k.png"
const PATH_DIRTY_ARM: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_arm_2k.png"

const PATH_GROUND_DIFF: String = "res://assets/materials/polyhaven/concrete_floor_worn_001/concrete_floor_worn_001_diff_2k.png"
const PATH_GROUND_NOR: String = "res://assets/materials/polyhaven/concrete_floor_worn_001/concrete_floor_worn_001_nor_gl_2k.png"
const PATH_GROUND_ARM: String = "res://assets/materials/polyhaven/concrete_floor_worn_001/concrete_floor_worn_001_arm_2k.png"

const PATH_PRECAST_DIFF: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_diff_2k.png"
const PATH_PRECAST_NOR: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_nor_gl_2k.png"
const PATH_PRECAST_ARM: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_arm_2k.png"

const PATH_CORR_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_CORR_NOR: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_CORR_ARM: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_arm_2k.png"

const PATH_ASPHALT_DIFF: String = "res://assets/materials/polyhaven/asphalt_02/asphalt_02_diff_2k.png"
const PATH_ASPHALT_NOR: String = "res://assets/materials/polyhaven/asphalt_02/asphalt_02_nor_gl_2k.png"
const PATH_ASPHALT_ARM: String = "res://assets/materials/polyhaven/asphalt_02/asphalt_02_arm_2k.png"

const PATH_MARBLE_DIFF: String = "res://assets/materials/polyhaven/marble_01/marble_01_diff_2k.png"
const PATH_MARBLE_NOR: String = "res://assets/materials/polyhaven/marble_01/marble_01_nor_gl_2k.png"
const PATH_MARBLE_ARM: String = "res://assets/materials/polyhaven/marble_01/marble_01_arm_2k.png"

const PATH_BOARD_CONC_DIFF: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_diff_2k.png"
const PATH_BOARD_CONC_NOR: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_nor_gl_2k.png"
const PATH_BOARD_CONC_ARM: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_arm_2k.png"

const PATH_SNOW3_DIFF: String = "res://assets/materials/polyhaven/snow_03/snow_03_diff_2k.png"
const PATH_SNOW3_NOR: String = "res://assets/materials/polyhaven/snow_03/snow_03_nor_gl_2k.png"
const PATH_SNOW3_ARM: String = "res://assets/materials/polyhaven/snow_03/snow_03_arm_2k.png"

const PATH_RUST3_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_diff_2k.png"
const PATH_RUST3_NOR: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_nor_gl_2k.png"
const PATH_RUST3_ARM: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_arm_2k.png"

const PATH_GREEN_RUST_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_RUST_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_RUST_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"

const PATH_METAL2_DIFF: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_diff_2k.png"
const PATH_METAL2_NOR: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_METAL2_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"

const PATH_VELVET_DIFF: String = "res://assets/materials/polyhaven/velour_velvet/velour_velvet_diff_1k.png"
const PATH_VELVET_NOR: String = "res://assets/materials/polyhaven/velour_velvet/velour_velvet_nor_gl_1k.png"
const PATH_VELVET_ARM: String = "res://assets/materials/polyhaven/velour_velvet/velour_velvet_arm_1k.png"

const PATH_BARK_DIFF: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_diff_2k.png"
const PATH_BARK_NOR: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_nor_gl_2k.png"
const PATH_BARK_ARM: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_arm_2k.png"

const PATH_BOUGH_DIFF: String = "res://assets/materials/polyhaven/hessian_230/hessian_230_diff_1k.png"
const PATH_BOUGH_NOR: String = "res://assets/materials/polyhaven/hessian_230/hessian_230_nor_gl_1k.png"
const PATH_BOUGH_ARM: String = "res://assets/materials/polyhaven/hessian_230/hessian_230_arm_1k.png"

const PATH_STEEL_TRIM_MAT: String = "res://modules/turbine_hall/materials/doorframe_gunmetal_trim.tres"
const PATH_CAST_IRON_MAT: String = "res://modules/turbine_hall/materials/doorframe_cast_iron.tres"
const PATH_BRASS_MAT: String = "res://modules/turbine_hall/materials/industrial_brass_aged.tres"
const PATH_PLAQUE_MAT: String = "res://modules/turbine_hall/materials/industrial_enamel_plaque.tres"
const PATH_CHEVRON_MAT: String = "res://modules/turbine_hall/materials/door_hazard_chevron.tres"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

var _mat_ground: ShaderMaterial
var _mat_precast: ShaderMaterial
var _mat_concrete_dark: ShaderMaterial
var _mat_monolith: ShaderMaterial
var _mat_monolith_dark: ShaderMaterial
var _mat_ind_window: ShaderMaterial
var _mat_mosaic: ShaderMaterial
var _mat_cladding: StandardMaterial3D
var _mat_foil_duct: StandardMaterial3D
var _mat_porcelain: StandardMaterial3D
var _mat_enamel_olive: StandardMaterial3D
var _mat_curb: StandardMaterial3D
var _mat_asphalt_road: ShaderMaterial
var _mat_forged_steel: Material
var _mat_cast_iron: Material
var _mat_rusted_iron: StandardMaterial3D
var _mat_barbed_wire: StandardMaterial3D
var _mat_brass: Material
var _mat_plaque: Material
var _mat_chevron: Material
var _mat_stack_white: StandardMaterial3D
var _mat_stack_red: StandardMaterial3D
var _mat_window_amber: StandardMaterial3D
var _mat_clerestory_cyan: StandardMaterial3D
var _mat_sodium_bulb: StandardMaterial3D
var _mat_beacon_red: StandardMaterial3D
var _mat_lamp_lens: StandardMaterial3D
var _mat_searchlight_beam: ShaderMaterial
var _mat_sodium_cone: ShaderMaterial
var _mat_headlight_cone: ShaderMaterial
var _mat_glass_window: StandardMaterial3D
var _mat_atomgrad_block: StandardMaterial3D
var _mat_atomgrad_win: StandardMaterial3D
var _mat_sign_crimson: StandardMaterial3D
var _mat_banner_cloth: StandardMaterial3D
var _mat_granite_dark: StandardMaterial3D
var _mat_board_concrete: StandardMaterial3D
var _mat_snow_drift: StandardMaterial3D
var _mat_pine_bark: StandardMaterial3D
var _mat_evergreen_bough: StandardMaterial3D

var _owned_materials: Array[Material] = []
var _owned_shaders: Array[ShaderMaterial] = []
var _owned_textures: Array[Texture2D] = []
var _all_decals: Array[Decal] = []
var _facility_lights: Array[Dictionary] = []
var _beacon_lights: Array[Dictionary] = []
var _searchlight_pivots: Array[Dictionary] = []
var _searchlight_beam_meshes: Array[MeshInstance3D] = []
var _yard_cone_meshes: Array[MeshInstance3D] = []
var _truck_cone_meshes: Array[MeshInstance3D] = []

var _static_body: StaticBody3D = null
var _indoor_overlap_proxies: Array[CollisionShape3D] = []
var _proxy_count: int = 0
var _anim_time: float = 0.0
var _eng_font: Font = null
var _cyr_font: SystemFont = null

var _kpp_gatehouse: KPPGatehouse3D = null
var _dos_viewport: SubViewport = null
var _dos_drawer: Control = null
var _dos_screen_mat: StandardMaterial3D = null
var _dos_strobe_lights: Array[OmniLight3D] = []
var _mat_dos_strobe: StandardMaterial3D = null
var _truck_exhaust: GPUParticles3D = null
var _dos_tick_acc: float = 0.0
var _dos_glitch_phase: int = 0
var _last_is_redline: bool = false
var _last_effective_alarm: bool = false
var _last_facility_mw: float = 40.0

var _vfx_rig: ExteriorVFXRig3D = null
var _audio_rig: ExteriorAudioRig3D = null
var _forest_road: ForestApproachRoad3D = null
var _gas_station: SovietGasStation3D = null
var _warehouse: SovietWarehouse3D = null
var _mountain_ring: SiberianMountainRing3D = null
var _blocked_tunnel: SovietBlockedTunnel3D = null
var _forest_easter_egg: SovietForestEasterEgg3D = null
var _lada_vehicle: Lada2106Vehicle3D = null
var _mat_basin_water: StandardMaterial3D = null
var _flora_catalog: TaigaFloraV1Catalog = null
var _indoor_vista_active: bool = false
var _indoor_culled_nodes: Array[Node3D] = []
var _indoor_culled_shadow_lights: Array[Light3D] = []
var _banner_viewports: Array[SubViewport] = []
var _banner_wind_mats: Array[ShaderMaterial] = []


func _ready() -> void:
	_rebuild_exterior()


func _exit_tree() -> void:
	for sm: ShaderMaterial in _owned_shaders:
		if sm != null:
			sm.set_shader_parameter("albedo_tex", null)
			sm.set_shader_parameter("normal_tex", null)
			sm.set_shader_parameter("arm_tex", null)
			sm.set_shader_parameter("snow_albedo_tex", null)
			sm.set_shader_parameter("snow_normal_tex", null)
			sm.set_shader_parameter("snow_arm_tex", null)
			sm.set_shader_parameter("dirty_albedo_tex", null)
			sm.set_shader_parameter("dirty_normal_tex", null)
			sm.set_shader_parameter("dirty_arm_tex", null)
			sm.set_shader_parameter("mosaic_tex", null)
			sm.set_shader_parameter("noise_tex", null)
			sm.set_shader_parameter("velvet_albedo_tex", null)
			sm.set_shader_parameter("velvet_normal_tex", null)
			sm.set_shader_parameter("velvet_arm_tex", null)
			sm.set_shader_parameter("emblem_tex", null)
	_owned_shaders.clear()
	_banner_wind_mats.clear()
	_banner_viewports.clear()
	for d: Decal in _all_decals:
		if is_instance_valid(d):
			d.texture_albedo = null
			d.texture_orm = null
			d.texture_normal = null
	_all_decals.clear()
	_owned_textures.clear()
	_owned_materials.clear()
	_indoor_culled_nodes.clear()
	_indoor_culled_shadow_lights.clear()
	_indoor_overlap_proxies.clear()
	_banner_wind_mats.clear()
	_banner_viewports.clear()
	_indoor_vista_active = false
	_facility_lights.clear()
	_beacon_lights.clear()
	_searchlight_pivots.clear()
	for bm: MeshInstance3D in _searchlight_beam_meshes:
		if is_instance_valid(bm):
			bm.material_override = null
			bm.mesh = null
	_searchlight_beam_meshes.clear()
	for ym: MeshInstance3D in _yard_cone_meshes:
		if is_instance_valid(ym):
			ym.material_override = null
			ym.mesh = null
	_yard_cone_meshes.clear()
	for tm: MeshInstance3D in _truck_cone_meshes:
		if is_instance_valid(tm):
			tm.material_override = null
			tm.mesh = null
	_truck_cone_meshes.clear()
	_dos_strobe_lights.clear()
	_static_body = null
	_indoor_overlap_proxies.clear()
	_kpp_gatehouse = null
	_eng_font = null
	_cyr_font = null
	if _dos_screen_mat != null:
		_dos_screen_mat.albedo_texture = null
		_dos_screen_mat.emission_texture = null
	_dos_screen_mat = null
	_dos_viewport = null
	_dos_drawer = null
	_mat_dos_strobe = null
	if _truck_exhaust != null:
		_truck_exhaust.emitting = false
		_truck_exhaust.process_material = null
		_truck_exhaust.draw_pass_1 = null
	_truck_exhaust = null
	_vfx_rig = null
	_audio_rig = null
	_forest_road = null
	_gas_station = null
	_warehouse = null
	_mountain_ring = null
	_blocked_tunnel = null
	_forest_easter_egg = null
	_lada_vehicle = null
	_indoor_culled_nodes.clear()
	_indoor_culled_shadow_lights.clear()
	_indoor_overlap_proxies.clear()
	_banner_wind_mats.clear()
	_banner_viewports.clear()
	_indoor_vista_active = false
	if _flora_catalog != null:
		_flora_catalog.dispose()
		_flora_catalog = null
	_mat_basin_water = null
	_mat_ground = null
	_mat_precast = null
	_mat_concrete_dark = null
	_mat_monolith = null
	_mat_monolith_dark = null
	_mat_ind_window = null
	_mat_mosaic = null
	_mat_foil_duct = _clear_pbr_std(_mat_foil_duct)
	_mat_porcelain = null
	_mat_enamel_olive = _clear_pbr_std(_mat_enamel_olive)
	_mat_cladding = _clear_pbr_std(_mat_cladding)
	_mat_curb = _clear_pbr_std(_mat_curb)
	_mat_asphalt_road = null
	_mat_forged_steel = null
	_mat_cast_iron = null
	_mat_rusted_iron = _clear_pbr_std(_mat_rusted_iron)
	_mat_barbed_wire = null
	_mat_brass = null
	_mat_plaque = null
	_mat_chevron = null
	_mat_stack_white = null
	_mat_stack_red = null
	_mat_window_amber = null
	_mat_clerestory_cyan = null
	_mat_sodium_bulb = null
	_mat_beacon_red = null
	_mat_lamp_lens = null
	_mat_searchlight_beam = null
	_mat_sodium_cone = null
	_mat_headlight_cone = null
	_mat_glass_window = null
	_mat_atomgrad_block = null
	_mat_atomgrad_win = null
	_mat_sign_crimson = null
	_mat_banner_cloth = _clear_pbr_std(_mat_banner_cloth)
	_mat_granite_dark = _clear_pbr_std(_mat_granite_dark)
	_mat_board_concrete = _clear_pbr_std(_mat_board_concrete)
	_mat_snow_drift = _clear_pbr_std(_mat_snow_drift)
	_mat_pine_bark = _clear_pbr_std(_mat_pine_bark)
	_mat_evergreen_bough = _clear_pbr_std(_mat_evergreen_bough)
	for bsub_name: String in ["GroundAndApproachTerrace", "PerimeterFortressWall", "RBMK1000PlantExterior"]:
		Sector84MeshBatcher.cleanup_batches(get_node_or_null(bsub_name))


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	if not visible:
		return
	_anim_time += delta
	for sp: Dictionary in _searchlight_pivots:
		var piv: Node3D = sp.get("node") as Node3D
		if is_instance_valid(piv):
			var base_yaw: float = float(sp["base_yaw"])
			var phase: float = float(sp["phase"])
			var sweep: float = sin(_anim_time * 0.42 + phase) * 28.0
			piv.rotation_degrees.y = base_yaw + sweep

	_dos_tick_acc += delta
	if _dos_tick_acc >= 0.45:
		_dos_tick_acc = 0.0
		_dos_glitch_phase = (_dos_glitch_phase + 1) % 4
		_refresh_dosimetry_billboard()


func get_kpp_gatehouse() -> KPPGatehouse3D:
	return _kpp_gatehouse


func get_vfx_rig() -> ExteriorVFXRig3D:
	return _vfx_rig


func get_audio_rig() -> ExteriorAudioRig3D:
	return _audio_rig


func get_forest_road() -> ForestApproachRoad3D:
	return _forest_road


func get_gas_station() -> SovietGasStation3D:
	return _gas_station


func get_warehouse() -> SovietWarehouse3D:
	return _warehouse


func get_mountain_ring() -> SiberianMountainRing3D:
	return _mountain_ring


func get_blocked_tunnel() -> SovietBlockedTunnel3D:
	return _blocked_tunnel


func get_forest_easter_egg() -> SovietForestEasterEgg3D:
	return _forest_easter_egg


func get_lada_vehicle() -> Lada2106Vehicle3D:
	return _lada_vehicle


func get_surface_type_at(world_pos: Vector3) -> int:
	if (
		(world_pos.x >= -201.0 and world_pos.x <= -20.0 and world_pos.z >= -45.5 and world_pos.z <= -34.5)
		or (world_pos.x >= -35.8 and world_pos.x <= -24.2 and world_pos.z >= -139.0 and world_pos.z <= -44.0)
		or (world_pos.x >= -42.0 and world_pos.x <= -21.0 and world_pos.z >= -52.0 and world_pos.z <= -28.0)
		or (world_pos.x >= -400.0 and world_pos.x <= -356.0 and world_pos.z >= -25.0 and world_pos.z <= 5.0)
		or (world_pos.x >= -708.0 and world_pos.x <= -662.0 and world_pos.z >= -169.0 and world_pos.z <= -135.0)
	):
		return SurfaceType.ASPHALT
	if (
		(world_pos.x >= -150.0 and world_pos.x <= -82.0 and world_pos.z >= -133.0 and world_pos.z <= -83.0)
		or (absf(world_pos.x - ForestApproachRoad3D.SOUTH_POI_CENTER.x) <= 20.0 and absf(world_pos.z - ForestApproachRoad3D.SOUTH_POI_CENTER.z) <= 16.0)
		or (absf(world_pos.x - ForestApproachRoad3D.NORTH_POI_CENTER.x) <= 20.0 and absf(world_pos.z - ForestApproachRoad3D.NORTH_POI_CENTER.z) <= 16.0)
		or Vector2(world_pos.x, world_pos.z).distance_to(Vector2(ForestApproachRoad3D.TURNAROUND_CENTER.x, ForestApproachRoad3D.TURNAROUND_CENTER.z)) <= 16.0
	):
		return SurfaceType.GRAVEL
	if is_instance_valid(_forest_road) and _forest_road.get_distance_to_road(Vector2(world_pos.x, world_pos.z)) <= 6.2:
		return SurfaceType.GRAVEL
	return SurfaceType.SNOW


func update_exterior_runtime(cam_pos: Vector3, env_blend: float, facility_mw: float, is_redline: bool, delta: float) -> void:
	var alarm_test: bool = is_instance_valid(_kpp_gatehouse) and _kpp_gatehouse.is_alarm_test_active()
	var is_alert: bool = is_redline or alarm_test
	if is_instance_valid(_audio_rig):
		_audio_rig.update_audio(env_blend, facility_mw, is_alert, delta, cam_pos)
	if not visible and env_blend <= 0.001:
		return
	if is_instance_valid(_vfx_rig):
		_vfx_rig.update_vfx(cam_pos, env_blend, is_alert, facility_mw, delta)
	if _indoor_vista_active:
		return
	if is_instance_valid(_forest_road):
		_forest_road.update_runtime(facility_mw, is_alert, delta)
	if is_instance_valid(_gas_station):
		_gas_station.update_runtime(facility_mw, delta)
	if is_instance_valid(_warehouse):
		_warehouse.update_runtime(facility_mw, delta)
	if is_instance_valid(_blocked_tunnel):
		_blocked_tunnel.update_runtime(facility_mw, delta)
	if is_instance_valid(_forest_easter_egg):
		_forest_easter_egg.update_runtime(delta)


func update_power_and_alarm(facility_mw: float, is_redline: bool, _delta: float) -> void:
	_last_facility_mw = facility_mw
	_last_is_redline = is_redline
	var floods_on: bool = true
	var alarm_test: bool = false
	if is_instance_valid(_kpp_gatehouse):
		floods_on = _kpp_gatehouse.are_floodlights_enabled()
		alarm_test = _kpp_gatehouse.is_alarm_test_active()
		_kpp_gatehouse.update_facility_status(facility_mw, is_redline or alarm_test)

	var effective_alarm: bool = is_redline or alarm_test
	if effective_alarm != _last_effective_alarm:
		_last_effective_alarm = effective_alarm
		_refresh_dosimetry_billboard()
	var scale: float = 1.0
	if facility_mw <= 0.5:
		scale = 0.03
	elif facility_mw < 25.0:
		var brown: float = 1.0 - (facility_mw / 25.0)
		var wave: float = 0.5 + 0.5 * sin(_anim_time * 31.0) * cos(_anim_time * 16.0)
		scale = lerpf(1.0, 0.22 + 0.78 * wave, brown)

	var yard_scale: float = scale if floods_on else (0.04 if facility_mw > 0.5 else 0.01)
	for fl: Dictionary in _facility_lights:
		var lt: Light3D = fl.get("light") as Light3D
		if is_instance_valid(lt):
			var uses_breaker: bool = bool(fl.get("yard_breaker", false))
			lt.light_energy = float(fl["base"]) * (yard_scale if uses_breaker else scale)
	if _mat_searchlight_beam != null:
		_mat_searchlight_beam.set_shader_parameter("beam_intensity", 0.22 * scale)
	for bm: MeshInstance3D in _searchlight_beam_meshes:
		if is_instance_valid(bm):
			bm.visible = scale > 0.08
	if _mat_sodium_cone != null:
		_mat_sodium_cone.set_shader_parameter("beam_intensity", 0.044 * yard_scale)
	for ym: MeshInstance3D in _yard_cone_meshes:
		if is_instance_valid(ym):
			ym.visible = yard_scale > 0.08
	if _mat_headlight_cone != null:
		_mat_headlight_cone.set_shader_parameter("beam_intensity", 0.115)
	if _mat_sodium_bulb != null:
		_mat_sodium_bulb.emission_energy_multiplier = 2.6 * yard_scale
	if _mat_window_amber != null:
		_mat_window_amber.emission_energy_multiplier = 1.25 * maxf(scale, 0.08)
	if _mat_sign_crimson != null:
		_mat_sign_crimson.emission_energy_multiplier = 1.85 * maxf(scale, 0.05)
	if _mat_ind_window != null:
		_mat_ind_window.set_shader_parameter("power_scale", maxf(scale, 0.06))

	var pulse: float = 0.5 + 0.5 * sin(_anim_time * (6.4 if effective_alarm else 2.2))
	var alarm_mult: float = (1.85 if effective_alarm else 0.95) * (0.35 + 0.65 * pulse)
	for bl: Dictionary in _beacon_lights:
		var b_lt: OmniLight3D = bl.get("light") as OmniLight3D
		if is_instance_valid(b_lt):
			b_lt.light_energy = float(bl["base"]) * alarm_mult
	if _mat_beacon_red != null:
		_mat_beacon_red.emission_energy_multiplier = 4.2 * alarm_mult

	var dos_strobe_e: float = 4.6 * (0.35 + 0.65 * absf(sin(_anim_time * 7.5))) if effective_alarm else 0.20
	for d_lt: OmniLight3D in _dos_strobe_lights:
		if is_instance_valid(d_lt):
			d_lt.light_energy = dos_strobe_e
	if _mat_dos_strobe != null:
		_mat_dos_strobe.emission_energy_multiplier = 4.8 if effective_alarm else 0.35


func get_collision_proxy_count() -> int:
	var c: int = _proxy_count
	if is_instance_valid(_forest_road):
		c += _forest_road.get_collision_proxy_count()
	if is_instance_valid(_gas_station):
		c += _gas_station.get_collision_proxy_count()
	if is_instance_valid(_warehouse):
		c += _warehouse.get_collision_proxy_count()
	if is_instance_valid(_mountain_ring):
		c += _mountain_ring.get_collision_proxy_count()
	if is_instance_valid(_blocked_tunnel):
		c += _blocked_tunnel.get_collision_proxy_count()
	if is_instance_valid(_forest_easter_egg):
		c += _forest_easter_egg.get_collision_proxy_count()
	return c


func _rebuild_exterior() -> void:
	for ch: Node in get_children():
		ch.queue_free()
	for sm: ShaderMaterial in _owned_shaders:
		if sm != null:
			sm.set_shader_parameter("albedo_tex", null)
			sm.set_shader_parameter("normal_tex", null)
			sm.set_shader_parameter("arm_tex", null)
			sm.set_shader_parameter("snow_albedo_tex", null)
			sm.set_shader_parameter("snow_normal_tex", null)
			sm.set_shader_parameter("snow_arm_tex", null)
			sm.set_shader_parameter("dirty_albedo_tex", null)
			sm.set_shader_parameter("dirty_normal_tex", null)
			sm.set_shader_parameter("dirty_arm_tex", null)
			sm.set_shader_parameter("mosaic_tex", null)
			sm.set_shader_parameter("noise_tex", null)
			sm.set_shader_parameter("velvet_albedo_tex", null)
			sm.set_shader_parameter("velvet_normal_tex", null)
			sm.set_shader_parameter("velvet_arm_tex", null)
			sm.set_shader_parameter("emblem_tex", null)
	_owned_shaders.clear()
	_banner_wind_mats.clear()
	_banner_viewports.clear()
	_owned_materials.clear()
	_owned_textures.clear()
	_all_decals.clear()
	_facility_lights.clear()
	_beacon_lights.clear()
	_searchlight_pivots.clear()
	_searchlight_beam_meshes.clear()
	_yard_cone_meshes.clear()
	_truck_cone_meshes.clear()
	_proxy_count = 0

	_vfx_rig = null
	_audio_rig = null
	_forest_road = null
	_gas_station = null
	_warehouse = null
	_mountain_ring = null
	_blocked_tunnel = null
	_forest_easter_egg = null
	_lada_vehicle = null
	_indoor_culled_nodes.clear()
	_indoor_culled_shadow_lights.clear()
	_indoor_overlap_proxies.clear()
	_banner_wind_mats.clear()
	_banner_viewports.clear()
	_indoor_vista_active = false
	if _flora_catalog != null:
		_flora_catalog.dispose()
		_flora_catalog = null

	_init_materials()

	_static_body = StaticBody3D.new()
	_static_body.name = "ExteriorCollisionBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	_build_ground_and_lobby_terrace()
	_build_perimeter_wall_and_watchtowers()
	_build_plant_megastructure()
	_build_courtyard_sodium_lighting()
	_build_courtyard_landmarks_m2()
	_build_cooling_towers_and_switchyard_m3()
	_apply_compound_far_distance_culling()

	var outer_shared: Dictionary = {
		"forged_steel": _mat_forged_steel,
		"rusted_iron": _mat_rusted_iron,
		"concrete_dark": _mat_concrete_dark,
		"precast_concrete": _mat_precast,
		"corrugated_cladding": _mat_cladding,
		"cast_iron": _mat_cast_iron,
		"enamel_olive": _mat_enamel_olive,
		"brass": _mat_brass,
		"glass_window": _mat_glass_window,
		"plaque_pad": _mat_plaque,
		"hazard_yellow": _mat_chevron,
		"alarm_red": _mat_stack_red,
		"porcelain_white": _mat_porcelain,
		"lamp_lens": _mat_sodium_bulb,
		"asphalt_road": _mat_asphalt_road,
		"curb": _mat_curb,
	}
	_forest_road = ForestApproachRoad3D.new()
	_forest_road.name = "ForestApproachRoad3D"
	add_child(_forest_road)
	_forest_road.setup_and_build(outer_shared)
	for fr_lt: Dictionary in _forest_road.get_facility_lights():
		_facility_lights.append(fr_lt)

	_gas_station = SovietGasStation3D.new()
	_gas_station.name = "SovietGasStation3D"
	_gas_station.position = ForestApproachRoad3D.AZS_CENTER
	add_child(_gas_station)
	_gas_station.setup_and_build(outer_shared)
	for gs_lt: Dictionary in _gas_station.get_facility_lights():
		_facility_lights.append(gs_lt)

	_warehouse = SovietWarehouse3D.new()
	_warehouse.name = "SovietWarehouse3D"
	_warehouse.position = ForestApproachRoad3D.WH_CENTER
	add_child(_warehouse)
	_warehouse.setup_and_build(outer_shared)
	for wh_lt: Dictionary in _warehouse.get_facility_lights():
		_facility_lights.append(wh_lt)

	_mountain_ring = SiberianMountainRing3D.new()
	_mountain_ring.name = "SiberianMountainRing3D"
	add_child(_mountain_ring)
	_mountain_ring.setup_and_build()

	_blocked_tunnel = SovietBlockedTunnel3D.new()
	_blocked_tunnel.name = "SovietBlockedTunnel3D"
	_blocked_tunnel.position = SovietBlockedTunnel3D.TUNNEL_CENTER
	add_child(_blocked_tunnel)
	_blocked_tunnel.setup_and_build(outer_shared)
	for bt_lt: Dictionary in _blocked_tunnel.get_facility_lights():
		_facility_lights.append(bt_lt)

	_forest_easter_egg = SovietForestEasterEgg3D.new()
	_forest_easter_egg.name = "SovietForestEasterEgg3D"
	_forest_easter_egg.position = ForestApproachRoad3D.EASTER_EGG_CENTER
	_forest_easter_egg.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	add_child(_forest_easter_egg)
	_forest_easter_egg.setup_and_build(outer_shared)

	_build_taiga_forest_and_horizon()

	_vfx_rig = ExteriorVFXRig3D.new()
	_vfx_rig.name = "ExteriorVFXRig3D"
	add_child(_vfx_rig)

	_audio_rig = ExteriorAudioRig3D.new()
	_audio_rig.name = "ExteriorAudioRig3D"
	add_child(_audio_rig)

	if ResourceLoader.exists(PATH_LADA_SCENE):
		var lada_sc: PackedScene = load(PATH_LADA_SCENE) as PackedScene
		if lada_sc != null:
			var lada_node: Lada2106Vehicle3D = lada_sc.instantiate() as Lada2106Vehicle3D
			if lada_node != null:
				lada_node.name = "Lada2106Vehicle3D"
				add_child(lada_node)
				var lada_xf: Transform3D = Transform3D(
					Basis.from_euler(Vector3(0.0, deg_to_rad(-88.0), 0.0)),
					Vector3(-1614.2, GRADE_Y + 0.08, -110.4)
				)
				lada_node.set_spawn_transform(lada_xf)
				_lada_vehicle = lada_node

	# Only cull exterior subtrees that are 100% invisible behind opaque Lobby walls or 400m+ behind dense taiga forest.
	# Keep RBMK1000PlantExterior, CoolingTowersAndSwitchyardM3, CourtyardLandmarksM2, PerimeterFortressWall,
	# ForestApproachRoad3D, TaigaForestAndAtomgradHorizon, SiberianMountainRing3D, YardSlab_North/South,
	# OuterGround_N/S, and front courtyard shadow-casting lights ACTIVE so stepping through the Lobby glass doors
	# has ZERO visible model, switchyard, ground, or shadow pop-in!
	for culled_name: String in [
		"SovietGasStation3D",
		"SovietWarehouse3D",
		"SovietBlockedTunnel3D",
		"SovietForestEasterEgg3D",
	]:
		var cnode: Node3D = get_node_or_null(culled_name) as Node3D
		if is_instance_valid(cnode):
			_indoor_culled_nodes.append(cnode)
	var gnd_root: Node = get_node_or_null("GroundAndApproachTerrace")
	if gnd_root != null:
		for gch: Node in gnd_root.get_children():
			var gn: String = gch.name
			if (
				gn == "YardSlab_East"
				or gn == "OuterGround_E"
				or gn.begins_with("NorthService")
			) and gch is Node3D:
				_indoor_culled_nodes.append(gch as Node3D)
	for fl_item: Dictionary in _facility_lights:
		var fl_lt: Light3D = fl_item.get("light") as Light3D
		if is_instance_valid(fl_lt) and fl_lt.shadow_enabled:
			# Keep front courtyard & canopy shadows visible through Lobby glass (zero threshold shadow pop!)
			if fl_lt.name == "LobbyCanopyHeroSpot" or fl_lt.name == "SodiumFloodSpot_0" or fl_lt.name == "SodiumFloodSpot_1":
				continue
			_indoor_culled_shadow_lights.append(fl_lt)

	# Lossless static primitive batching on permanent compound architecture subtrees
	var ext_batch_excl: Array[Node] = []
	for icn: Node3D in _indoor_culled_nodes:
		if is_instance_valid(icn):
			ext_batch_excl.append(icn)
	for sp_d: Dictionary in _searchlight_pivots:
		var sp_nd: Node = sp_d.get("pivot") as Node
		if is_instance_valid(sp_nd):
			ext_batch_excl.append(sp_nd)
	for bsub_name: String in ["GroundAndApproachTerrace", "PerimeterFortressWall", "RBMK1000PlantExterior"]:
		var bsub: Node3D = get_node_or_null(bsub_name) as Node3D
		if is_instance_valid(bsub):
			Sector84MeshBatcher.batch_static_primitives(bsub, ext_batch_excl, 64.0)


func set_indoor_vista_mode(indoor_vista: bool) -> void:
	if _indoor_vista_active == indoor_vista:
		return
	_indoor_vista_active = indoor_vista
	var want_far_vis: bool = not indoor_vista
	for cnode: Node3D in _indoor_culled_nodes:
		if is_instance_valid(cnode) and cnode.visible != want_far_vis:
			cnode.visible = want_far_vis
	for sl_lt: Light3D in _indoor_culled_shadow_lights:
		if is_instance_valid(sl_lt) and sl_lt.shadow_enabled != want_far_vis:
			sl_lt.shadow_enabled = want_far_vis


func _init_materials() -> void:
	_mat_forged_steel = _load_mat(PATH_STEEL_TRIM_MAT, Color("#292e30"))
	_mat_cast_iron = _load_mat(PATH_CAST_IRON_MAT, Color("#191b1c"))
	_mat_brass = _load_mat(PATH_BRASS_MAT, Color("#9a762d"))
	_mat_plaque = _load_mat(PATH_PLAQUE_MAT, Color("#181e1a"))
	_mat_chevron = _load_mat(PATH_CHEVRON_MAT, Color("#c98a1e"))

	var noise_tex: Texture2D = load(PATH_NOISE_TEX) as Texture2D if ResourceLoader.exists(PATH_NOISE_TEX) else null
	if noise_tex != null:
		_owned_textures.append(noise_tex)

	_mat_ground = _make_shader_mat(
		PATH_GROUND_SHADER,
		PATH_GROUND_DIFF,
		PATH_GROUND_NOR,
		PATH_GROUND_ARM,
		noise_tex,
		{
			"tile_size_m": 7.5,
			"asphalt_tint": Color(0.11, 0.12, 0.13, 1.0),
			"snow_tint": Color(0.68, 0.74, 0.82, 1.0),
			"snow_coverage": 0.46,
			"road_wetness": 0.65,
			"normal_strength": 0.72,
		}
	)
	if ResourceLoader.exists(PATH_SNOW2_DIFF):
		var s2d: Texture2D = load(PATH_SNOW2_DIFF) as Texture2D
		_mat_ground.set_shader_parameter("snow_albedo_tex", s2d)
		_owned_textures.append(s2d)
	if ResourceLoader.exists(PATH_SNOW2_NOR):
		var s2n: Texture2D = load(PATH_SNOW2_NOR) as Texture2D
		_mat_ground.set_shader_parameter("snow_normal_tex", s2n)
		_owned_textures.append(s2n)
	if ResourceLoader.exists(PATH_SNOW2_ARM):
		var s2a: Texture2D = load(PATH_SNOW2_ARM) as Texture2D
		_mat_ground.set_shader_parameter("snow_arm_tex", s2a)
		_owned_textures.append(s2a)
	_mat_precast = _make_shader_mat(
		PATH_CONCRETE_SHADER,
		PATH_PRECAST_DIFF,
		PATH_PRECAST_NOR,
		PATH_PRECAST_ARM,
		noise_tex,
		{
			"tile_size_m": 4.4,
			"concrete_tint": Color(0.42, 0.44, 0.43, 1.0),
			"snow_tint": Color(0.70, 0.76, 0.84, 1.0),
			"snow_ledge_amount": 0.68,
			"soot_streak_amount": 0.52,
			"normal_strength": 0.68,
		}
	)
	_mat_concrete_dark = _make_shader_mat(
		PATH_CONCRETE_SHADER,
		PATH_PRECAST_DIFF,
		PATH_PRECAST_NOR,
		PATH_PRECAST_ARM,
		noise_tex,
		{
			"tile_size_m": 4.0,
			"concrete_tint": Color(0.26, 0.28, 0.28, 1.0),
			"snow_tint": Color(0.68, 0.74, 0.82, 1.0),
			"snow_ledge_amount": 0.72,
			"soot_streak_amount": 0.62,
			"normal_strength": 0.72,
		}
	)
	_mat_monolith = _make_shader_mat(
		PATH_MONOLITH_SHADER,
		PATH_PRECAST_DIFF,
		PATH_PRECAST_NOR,
		PATH_PRECAST_ARM,
		noise_tex,
		{
			"tile_size_m": 4.6,
			"concrete_tint": Color(0.50, 0.52, 0.50, 1.0),
			"snow_tint": Color(0.70, 0.76, 0.84, 1.0),
			"soot_streak_amount": 0.74,
			"snow_ledge_amount": 0.74,
			"normal_strength": 0.88,
		}
	)
	_mat_monolith_dark = _make_shader_mat(
		PATH_MONOLITH_SHADER,
		PATH_PRECAST_DIFF,
		PATH_PRECAST_NOR,
		PATH_PRECAST_ARM,
		noise_tex,
		{
			"tile_size_m": 4.2,
			"concrete_tint": Color(0.30, 0.32, 0.32, 1.0),
			"snow_tint": Color(0.68, 0.74, 0.82, 1.0),
			"soot_streak_amount": 0.80,
			"snow_ledge_amount": 0.78,
			"normal_strength": 0.68,
		}
	)
	for m_mono: ShaderMaterial in [_mat_monolith, _mat_monolith_dark]:
		if ResourceLoader.exists(PATH_DIRTY_DIFF):
			var d_a: Texture2D = load(PATH_DIRTY_DIFF) as Texture2D
			m_mono.set_shader_parameter("dirty_albedo_tex", d_a)
			_owned_textures.append(d_a)
		if ResourceLoader.exists(PATH_DIRTY_NOR):
			var d_n: Texture2D = load(PATH_DIRTY_NOR) as Texture2D
			m_mono.set_shader_parameter("dirty_normal_tex", d_n)
			_owned_textures.append(d_n)
		if ResourceLoader.exists(PATH_DIRTY_ARM):
			var d_r: Texture2D = load(PATH_DIRTY_ARM) as Texture2D
			m_mono.set_shader_parameter("dirty_arm_tex", d_r)
			_owned_textures.append(d_r)

	_mat_ind_window = ShaderMaterial.new()
	if ResourceLoader.exists(PATH_WINDOW_SHADER):
		_mat_ind_window.shader = load(PATH_WINDOW_SHADER) as Shader
	if noise_tex != null:
		_mat_ind_window.set_shader_parameter("noise_tex", noise_tex)
	_mat_ind_window.set_shader_parameter("power_scale", 1.0)
	_owned_shaders.append(_mat_ind_window)
	_owned_materials.append(_mat_ind_window)

	var mosaic_tex: ImageTexture = _make_soviet_mosaic_texture()
	_owned_textures.append(mosaic_tex)
	_mat_mosaic = ShaderMaterial.new()
	if ResourceLoader.exists(PATH_MOSAIC_SHADER):
		_mat_mosaic.shader = load(PATH_MOSAIC_SHADER) as Shader
	_mat_mosaic.set_shader_parameter("mosaic_tex", mosaic_tex)
	if ResourceLoader.exists(PATH_PRECAST_NOR):
		var mn: Texture2D = load(PATH_PRECAST_NOR) as Texture2D
		_mat_mosaic.set_shader_parameter("normal_tex", mn)
		_owned_textures.append(mn)
	if noise_tex != null:
		_mat_mosaic.set_shader_parameter("noise_tex", noise_tex)
	_mat_mosaic.set_shader_parameter("grout_scale", 92.0)
	_owned_shaders.append(_mat_mosaic)
	_owned_materials.append(_mat_mosaic)

	_mat_foil_duct = _make_pbr_std("ExteriorFoilDuct", PATH_METAL2_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM, Color("#8d9498"), Vector3(0.45, 0.45, 0.45), 0.40, 0.78)
	_mat_porcelain = _make_std("ExteriorPorcelainBushing", Color("#c8c2b4"), 0.05, 0.24)
	_mat_enamel_olive = _make_pbr_std("ExteriorEnamelOlive", PATH_GREEN_RUST_DIFF, PATH_GREEN_RUST_NOR, PATH_GREEN_RUST_ARM, Color("#405649"), Vector3(0.55, 0.55, 0.55), 0.56, 0.22)
	_mat_granite_dark = _make_pbr_std("ExteriorUralGraniteDark", PATH_MARBLE_DIFF, PATH_MARBLE_NOR, PATH_MARBLE_ARM, Color("#201f20"), Vector3(0.32, 0.32, 0.32), 0.50, 0.06)
	_mat_board_concrete = _make_pbr_std("ExteriorBoardConcrete", PATH_BOARD_CONC_DIFF, PATH_BOARD_CONC_NOR, PATH_BOARD_CONC_ARM, Color("#626662"), Vector3(0.28, 0.28, 0.28), 0.88, 0.02)
	_mat_snow_drift = _make_pbr_std("ExteriorSnowDrift", PATH_SNOW3_DIFF, PATH_SNOW3_NOR, PATH_SNOW3_ARM, Color("#c2d0de"), Vector3(0.45, 0.45, 0.45), 0.78, 0.02)
	_mat_pine_bark = _make_pbr_std("ExteriorPineBark", PATH_BARK_DIFF, PATH_BARK_NOR, PATH_BARK_ARM, Color("#604939"), Vector3(0.85, 0.85, 0.85), 0.90, 0.0)
	_mat_evergreen_bough = _make_pbr_std("ExteriorEvergreenBough", PATH_BOUGH_DIFF, PATH_BOUGH_NOR, PATH_BOUGH_ARM, Color("#1b3022"), Vector3(1.60, 1.60, 1.60), 0.95, 0.0)
	_mat_evergreen_bough.metallic_specular = 0.12

	_mat_cladding = _make_pbr_std(
		"ExteriorCorrugatedCladding",
		PATH_CORR_DIFF,
		PATH_CORR_NOR,
		PATH_CORR_ARM,
		Color("#32413a"),
		Vector3(0.30, 0.30, 0.30),
		0.62,
		0.45
	)
	_mat_curb = _make_pbr_std(
		"ExteriorCurbConcrete",
		PATH_PRECAST_DIFF,
		PATH_PRECAST_NOR,
		PATH_PRECAST_ARM,
		Color("#595e5f"),
		Vector3(0.42, 0.42, 0.42),
		0.04,
		0.86
	)
	_mat_asphalt_road = _make_shader_mat(
		PATH_PAVED_ROAD_SHADER,
		PATH_ASPHALT_DIFF,
		PATH_ASPHALT_NOR,
		PATH_ASPHALT_ARM,
		noise_tex,
		{
			"tile_macro_m": 5.4,
			"tile_micro_m": 1.85,
			"asphalt_tint": Color(0.30, 0.31, 0.33, 1.0),
			"snow_tint": Color(0.68, 0.75, 0.83, 1.0),
			"normal_strength": 1.05,
			"puddle_wetness": 0.72,
		}
	)
	if ResourceLoader.exists(PATH_SNOW2_DIFF):
		var a_s2d: Texture2D = load(PATH_SNOW2_DIFF) as Texture2D
		_mat_asphalt_road.set_shader_parameter("snow_albedo_tex", a_s2d)
		_owned_textures.append(a_s2d)
	if ResourceLoader.exists(PATH_SNOW2_NOR):
		var a_s2n: Texture2D = load(PATH_SNOW2_NOR) as Texture2D
		_mat_asphalt_road.set_shader_parameter("snow_normal_tex", a_s2n)
		_owned_textures.append(a_s2n)
	if ResourceLoader.exists(PATH_SNOW2_ARM):
		var a_s2a: Texture2D = load(PATH_SNOW2_ARM) as Texture2D
		_mat_asphalt_road.set_shader_parameter("snow_arm_tex", a_s2a)
		_owned_textures.append(a_s2a)
	_mat_rusted_iron = _make_pbr_std("ExteriorRustedIron", PATH_RUST3_DIFF, PATH_RUST3_NOR, PATH_RUST3_ARM, Color("#6d4d3e"), Vector3(0.65, 0.65, 0.65), 0.72, 0.60)
	_mat_barbed_wire = _make_std("ExteriorBarbedWire", Color("#596066"), 0.85, 0.40)
	_mat_stack_white = _make_std("VT2StackWhite", Color("#aba89e"), 0.04, 0.82)
	_mat_stack_red = _make_std("VT2StackRed", Color("#9c2520"), 0.06, 0.72)

	_mat_window_amber = _make_emissive_std("ExteriorWindowAmber", Color("#c28436"), Color("#f29c3a"), 0.72)
	_mat_clerestory_cyan = _make_emissive_std("ExteriorReactorClerestory", Color("#456f8c"), Color("#568eb3"), 0.55)
	_mat_sodium_bulb = _make_emissive_std("ExteriorSodiumLamp", Color("#ffbc62"), Color("#ff9e3b"), 2.6)
	_mat_beacon_red = _make_emissive_std("ExteriorBeaconRed", Color("#ff2a2a"), Color("#ff2a2a"), 4.2)
	_mat_lamp_lens = _make_emissive_std("ExteriorSearchlightLens", Color("#dceeff"), Color("#d2e9ff"), 2.4)
	_mat_sign_crimson = _make_emissive_std("ExteriorRooftopSign", Color("#b8201c"), Color("#ff3026"), 1.85)
	_mat_banner_cloth = _make_pbr_std("ExteriorBannerCrimsonCloth", PATH_VELVET_DIFF, PATH_VELVET_NOR, PATH_VELVET_ARM, Color("#881815"), Vector3(0.75, 0.75, 0.75), 0.88, 0.02)

	var beam_sh: Shader = load(PATH_BEAM_CONE_SHADER) as Shader if ResourceLoader.exists(PATH_BEAM_CONE_SHADER) else null
	_mat_searchlight_beam = ShaderMaterial.new()
	if beam_sh != null:
		_mat_searchlight_beam.shader = beam_sh
		_mat_searchlight_beam.set_shader_parameter("beam_color", Color("#b8dcff"))
		_mat_searchlight_beam.set_shader_parameter("beam_core_color", Color("#eef6ff"))
		_mat_searchlight_beam.set_shader_parameter("beam_intensity", 0.22)
		_mat_searchlight_beam.set_shader_parameter("edge_falloff", 1.65)
		_mat_searchlight_beam.set_shader_parameter("entry_fade_end", 0.04)
		_mat_searchlight_beam.set_shader_parameter("length_falloff", 1.15)
		_mat_searchlight_beam.set_shader_parameter("depth_fade_distance", 2.8)
		_mat_searchlight_beam.set_shader_parameter("near_fade_start", 1.2)
		_mat_searchlight_beam.set_shader_parameter("near_fade_end", 4.5)
		_mat_searchlight_beam.set_shader_parameter("haze_drift_speed", 0.065)
	_owned_shaders.append(_mat_searchlight_beam)
	_owned_materials.append(_mat_searchlight_beam)

	_mat_sodium_cone = ShaderMaterial.new()
	if beam_sh != null:
		_mat_sodium_cone.shader = beam_sh
		_mat_sodium_cone.set_shader_parameter("beam_color", Color("#ff9e3b"))
		_mat_sodium_cone.set_shader_parameter("beam_core_color", Color("#ffd296"))
		_mat_sodium_cone.set_shader_parameter("beam_intensity", 0.044)
		_mat_sodium_cone.set_shader_parameter("edge_falloff", 2.35)
		_mat_sodium_cone.set_shader_parameter("entry_fade_end", 0.08)
		_mat_sodium_cone.set_shader_parameter("length_falloff", 1.55)
		_mat_sodium_cone.set_shader_parameter("depth_fade_distance", 2.0)
		_mat_sodium_cone.set_shader_parameter("near_fade_start", 1.0)
		_mat_sodium_cone.set_shader_parameter("near_fade_end", 3.8)
		_mat_sodium_cone.set_shader_parameter("haze_drift_speed", 0.045)
		_mat_sodium_cone.set_shader_parameter("beam_seed", 3.7)
	_owned_shaders.append(_mat_sodium_cone)
	_owned_materials.append(_mat_sodium_cone)

	_mat_headlight_cone = ShaderMaterial.new()
	if beam_sh != null:
		_mat_headlight_cone.shader = beam_sh
		_mat_headlight_cone.set_shader_parameter("beam_color", Color("#ffd58a"))
		_mat_headlight_cone.set_shader_parameter("beam_core_color", Color("#fff1cc"))
		_mat_headlight_cone.set_shader_parameter("beam_intensity", 0.115)
		_mat_headlight_cone.set_shader_parameter("edge_falloff", 1.65)
		_mat_headlight_cone.set_shader_parameter("entry_fade_end", 0.03)
		_mat_headlight_cone.set_shader_parameter("length_falloff", 1.35)
		_mat_headlight_cone.set_shader_parameter("depth_fade_distance", 1.5)
		_mat_headlight_cone.set_shader_parameter("near_fade_start", 0.8)
		_mat_headlight_cone.set_shader_parameter("near_fade_end", 2.6)
		_mat_headlight_cone.set_shader_parameter("haze_drift_speed", 0.05)
		_mat_headlight_cone.set_shader_parameter("beam_seed", 7.1)
	_owned_shaders.append(_mat_headlight_cone)
	_owned_materials.append(_mat_headlight_cone)

	_mat_glass_window = StandardMaterial3D.new()
	_mat_glass_window.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_glass_window.albedo_color = Color(0.54, 0.68, 0.78, 0.35)
	_mat_glass_window.roughness = 0.14
	_mat_glass_window.metallic = 0.12
	_owned_materials.append(_mat_glass_window)

	_mat_atomgrad_block = _make_std("AtomgradConcreteBlock", Color("#151c26"), 0.02, 0.88)
	_mat_atomgrad_win = _make_emissive_std("AtomgradWarmWindow", Color("#ffba5c"), Color("#ffa840"), 1.35)


func _make_shader_mat(
	shader_path: String,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	noise_tex: Texture2D,
	params: Dictionary
) -> ShaderMaterial:
	var sm: ShaderMaterial = ShaderMaterial.new()
	if ResourceLoader.exists(shader_path):
		sm.shader = load(shader_path) as Shader
	if ResourceLoader.exists(p_diff):
		var td: Texture2D = load(p_diff) as Texture2D
		sm.set_shader_parameter("albedo_tex", td)
		_owned_textures.append(td)
	if ResourceLoader.exists(p_nor):
		var tn: Texture2D = load(p_nor) as Texture2D
		sm.set_shader_parameter("normal_tex", tn)
		_owned_textures.append(tn)
	if ResourceLoader.exists(p_arm):
		var ta: Texture2D = load(p_arm) as Texture2D
		sm.set_shader_parameter("arm_tex", ta)
		_owned_textures.append(ta)
	if noise_tex != null:
		sm.set_shader_parameter("noise_tex", noise_tex)
	for k: String in params.keys():
		sm.set_shader_parameter(k, params[k])
	_owned_shaders.append(sm)
	_owned_materials.append(sm)
	return sm


static func _clear_pbr_std(mat: StandardMaterial3D) -> StandardMaterial3D:
	if mat != null:
		mat.albedo_texture = null
		mat.normal_texture = null
		mat.ao_texture = null
		mat.roughness_texture = null
	return null


func _make_pbr_std(
	m_name: String,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	tint: Color,
	tri_scale: Vector3,
	rough: float,
	metal: float
) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = metal
	m.uv1_triplanar = true
	m.uv1_scale = tri_scale
	if ResourceLoader.exists(p_diff):
		m.albedo_texture = load(p_diff) as Texture2D
	if ResourceLoader.exists(p_nor):
		m.normal_enabled = true
		m.normal_scale = 0.80
		m.normal_texture = load(p_nor) as Texture2D
	if ResourceLoader.exists(p_arm):
		m.ao_enabled = true
		m.ao_texture = load(p_arm) as Texture2D
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.roughness_texture = load(p_arm) as Texture2D
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	_owned_materials.append(m)
	return m


func _load_mat(path: String, fallback: Color) -> Material:
	if ResourceLoader.exists(path):
		var m: Material = load(path) as Material
		if m != null:
			return m
	return _make_std(path.get_file(), fallback, 0.25, 0.65)


func _make_std(m_name: String, col: Color, metal: float, rough: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
	_owned_materials.append(m)
	return m


func _make_emissive_std(m_name: String, alb: Color, em: Color, energy: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = alb
	m.emission_enabled = true
	m.emission = em
	m.emission_energy_multiplier = energy
	_owned_materials.append(m)
	return m


func _build_ground_and_lobby_terrace() -> void:
	var g_root: Node3D = Node3D.new()
	g_root.name = "GroundAndApproachTerrace"
	add_child(g_root)

	# 4 Non-Overlapping Yard Slabs (top Y = +4.40m) keeping B1 Turbine Hall (Y=0..14) & Reactor Hall (Y=0..18.5) clear!
	var slabs: Array[Array] = [
		["YardSlab_West", -182.0, -15.6, -156.0, 76.0, true],
		["YardSlab_East", 15.0, 132.0, -156.0, 76.0, true],
		["YardSlab_North", -15.6, 15.0, -156.0, -96.0, true],
		["YardSlab_South", -15.6, 15.0, 32.0, 76.0, true],
	]
	for sl: Array in slabs:
		var sname: String = str(sl[0])
		var x0: float = float(sl[1])
		var x1: float = float(sl[2])
		var z0: float = float(sl[3])
		var z1: float = float(sl[4])
		var walk_proxy: bool = bool(sl[5])
		var sx: float = x1 - x0
		var sz: float = z1 - z0
		var cx: float = (x0 + x1) * 0.5
		var cz: float = (z0 + z1) * 0.5
		_add_box(g_root, sname, Vector3(sx, 0.24, sz), Vector3(cx, GRADE_Y - 0.12, cz), _mat_ground)
		if walk_proxy:
			var slab_proxy: CollisionShape3D = _add_box_proxy("%s_Proxy" % sname, Vector3(sx, 0.40, sz), Vector3(cx, GRADE_Y - 0.20, cz))
			if sname == "YardSlab_East" and slab_proxy != null:
				_indoor_overlap_proxies.append(slab_proxy)

	# Outer Winter Horizon Terrain (extended wide under 2.06km x 1.50km valley & 360 mountain base)
	var outer_slabs: Array[Array] = [
		["OuterGround_W", -2400.0, -176.0, -2400.0, 2400.0],
		["OuterGround_E", 125.0, 2400.0, -2400.0, 2400.0],
		["OuterGround_N", -176.0, 125.0, -2400.0, -150.0],
		["OuterGround_S", -176.0, 125.0, 70.0, 2400.0],
	]
	for osl: Array in outer_slabs:
		var slab_name: String = str(osl[0])
		var sx: float = float(osl[2]) - float(osl[1])
		var sz: float = float(osl[4]) - float(osl[3])
		var cx: float = (float(osl[1]) + float(osl[2])) * 0.5
		var cz: float = (float(osl[3]) + float(osl[4])) * 0.5
		var slab_y: float = GRADE_Y - 0.165 if slab_name == "OuterGround_W" else GRADE_Y - 0.15
		_add_box(g_root, slab_name, Vector3(sx, 0.24, sz), Vector3(cx, slab_y, cz), _mat_ground)

	# Analytical ground floor proxies for N/S/E compound exterior taiga belt
	_add_box_proxy("OuterGroundEastProxy", Vector3(240.0, 0.36, 1520.0), Vector3(245.0, GRADE_Y - 0.21, -110.0))
	_add_box_proxy("OuterGroundNorthProxy", Vector3(320.0, 0.36, 720.0), Vector3(-25.0, GRADE_Y - 0.21, -510.0))
	_add_box_proxy("OuterGroundSouthProxy", Vector3(320.0, 0.36, 560.0), Vector3(-25.0, GRADE_Y - 0.21, 350.0))

	# Straight West Highway Corridor along Z = -40.0 (connects Lobby Plaza -> KPP-1 -> ForestApproachRoad3D at X = -200.0)
	_add_box(g_root, "WestApproachHighway", Vector3(178.0, 0.03, 10.0), Vector3(-111.0, GRADE_Y + 0.008, ROAD_Z_CENTER), _mat_asphalt_road)
	_add_box_proxy("WestApproachHighwayProxy", Vector3(178.0, 0.10, 10.2), Vector3(-111.0, GRADE_Y - 0.04, ROAD_Z_CENTER))
	for side_z: float in [ROAD_Z_CENTER - 5.15, ROAD_Z_CENTER + 5.15]:
		_add_box(g_root, "RoadCurb_%d" % int(side_z), Vector3(178.0, 0.16, 0.28), Vector3(-111.0, GRADE_Y + 0.08, side_z), _mat_curb)

	# Paved North Service Road running under Twin Steam Pipe Bridges along X = -30.0 (Z = -45.0..-138.0)
	_add_box(g_root, "NorthServiceRoadAsphalt", Vector3(10.5, 0.03, 93.0), Vector3(-30.0, GRADE_Y + 0.006, -91.5), _mat_asphalt_road)
	for side_x: float in [-35.35, -24.65]:
		_add_box(g_root, "NorthServiceCurb_%d" % abs(int(side_x)), Vector3(0.28, 0.16, 93.0), Vector3(side_x, GRADE_Y + 0.08, -91.5), _mat_curb)

	# Lobby Entry Terrace, 3-Step Staircase, Fluted Canopy Columns & Sculpted Planters (visuals via abk4_admin_tower_facade.glb)
	# Preserve ALL exact analytical Jolt collision proxies + LobbyCanopyHeroSpot contract!
	_add_box_proxy("LobbyTerraceDeckProxy", Vector3(5.20, 0.62, 8.40), Vector3(-17.60, LOBBY_FLOOR_Y - 0.31, ROAD_Z_CENTER))
	for si: int in range(3):
		var step_x: float = -20.41 - float(si) * 0.42
		var step_top_y: float = LOBBY_FLOOR_Y - float(si + 1) * 0.15
		var step_h: float = step_top_y - GRADE_Y + 0.04
		_add_box_proxy("LobbyStepProxy_%d" % si, Vector3(0.46, step_h, 7.20), Vector3(step_x, step_top_y - step_h * 0.5, ROAD_Z_CENTER))

	# Terrace Cheek Walls & Outer Planter Urn Analytical Jolt Proxies (preserving 7.20m clear doorway/stair aisle)
	for cz_side: Array in [["N", -44.05], ["S", -35.95]]:
		var ctag: String = str(cz_side[0])
		var cz: float = float(cz_side[1])
		_add_box_proxy("TerraceCheekProxy_%s" % ctag, Vector3(6.38, 0.92, 0.32), Vector3(-18.29, LOBBY_FLOOR_Y + 0.20, cz))
		_add_cyl_proxy("TerracePlanterUrnProxy_%s" % ctag, 0.62, 1.45, Vector3(-21.91, GRADE_Y + 0.725, cz))

		var ped_lt: OmniLight3D = OmniLight3D.new()
		ped_lt.name = "CanopyPedestalLanternLight_%s" % ctag
		ped_lt.position = Vector3(-20.56, LOBBY_FLOOR_Y + 1.66, cz)
		ped_lt.light_color = Color("#ffae48")
		ped_lt.light_energy = 2.8
		ped_lt.omni_range = 9.5
		ped_lt.omni_attenuation = 1.45
		ped_lt.shadow_enabled = false
		ped_lt.distance_fade_enabled = true
		ped_lt.distance_fade_begin = 120.0
		ped_lt.distance_fade_length = 28.0
		g_root.add_child(ped_lt)
		_facility_lights.append({"light": ped_lt, "base": 2.8})

	for py_z: float in [-43.35, -36.65]:
		_add_box_proxy("CanopyColProxy_%d" % int(py_z), Vector3(0.62, 3.80, 0.62), Vector3(-19.75, LOBBY_FLOOR_Y + 1.90, py_z))
	_add_plaque(g_root, "LobbyCanopyFasciaSign", Vector3(-21.52, LOBBY_FLOOR_Y + 3.92, ROAD_Z_CENTER), Vector3(0.0, -90.0, 0.0), 6.20, 0.46, "MINATOM-84  •  NUCLEAR PLANT NO. 4", "АЭС №4  •  ВХОД В СЕКТОР 84", Color("#ffb000"), true)
	_add_plaque(g_root, "LobbyPortalLintelPlaque", Vector3(-16.04, 8.00, ROAD_Z_CENTER), Vector3(0.0, -90.0, 0.0), 3.10, 0.42, "SECTOR 84  •  MAIN LOBBY", "АБК-4  •  ГЛАВНЫЙ ВХОД", Color("#e6dec3"), true)

	var canopy_spot: SpotLight3D = SpotLight3D.new()
	canopy_spot.name = "LobbyCanopyHeroSpot"
	canopy_spot.position = Vector3(-18.20, LOBBY_FLOOR_Y + 3.45, ROAD_Z_CENTER)
	canopy_spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	canopy_spot.light_color = Color("#ff9e3b")
	canopy_spot.light_energy = 14.0
	canopy_spot.spot_range = 18.0
	canopy_spot.spot_angle = 66.0
	canopy_spot.spot_attenuation = 1.25
	canopy_spot.light_volumetric_fog_energy = 1.6
	canopy_spot.shadow_enabled = true
	canopy_spot.distance_fade_enabled = true
	canopy_spot.distance_fade_begin = 135.0
	canopy_spot.distance_fade_shadow = 75.0
	canopy_spot.distance_fade_length = 30.0
	g_root.add_child(canopy_spot)
	_facility_lights.append({"light": canopy_spot, "base": 14.0})


func _build_perimeter_wall_and_watchtowers() -> void:
	var p_root: Node3D = Node3D.new()
	p_root.name = "PerimeterFortressWall"
	add_child(p_root)

	# Extract sub-meshes from po2_concrete_wall_segment.glb so we batch 200+ wall segments in ~5 draw calls!
	var wall_transforms: Array[Transform3D] = []

	# West wall: North of KPP-1 gap (<-50.5) and South of KPP-1 gap (>-29.5), plus wing abutments closing up to KPP-1 piers
	var wz: float = WALL_Z_NORTH + 2.0
	while wz <= WALL_Z_SOUTH - 2.0 + 0.01:
		if wz < KPP_GAP_Z_MIN - 2.5 or wz > KPP_GAP_Z_MAX + 2.5:
			wall_transforms.append(Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(-90.0), 0.0)), Vector3(WALL_X_WEST, GRADE_Y, wz)))
		wz += WALL_SEG_LEN
	for wz_wing: float in [-49.05, -30.95]:
		_add_box(p_root, "WestWallKPPWing_%d" % abs(int(wz_wing)), Vector3(0.44, 5.50, 2.05), Vector3(WALL_X_WEST, GRADE_Y + 2.75, wz_wing), _mat_precast)

	# East wall: -148 .. +68
	var ez: float = WALL_Z_NORTH + 2.0
	while ez <= WALL_Z_SOUTH - 2.0 + 0.01:
		wall_transforms.append(Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0)), Vector3(WALL_X_EAST, GRADE_Y, ez)))
		ez += WALL_SEG_LEN

	# North & South walls: -173.8 .. +123.0
	var wx: float = WALL_X_WEST + 2.0
	while wx <= WALL_X_EAST - 2.0 + 0.01:
		wall_transforms.append(Transform3D(Basis.IDENTITY, Vector3(wx, GRADE_Y, WALL_Z_NORTH)))
		wall_transforms.append(Transform3D(Basis.from_euler(Vector3(0.0, PI, 0.0)), Vector3(wx, GRADE_Y, WALL_Z_SOUTH)))
		wx += WALL_SEG_LEN

	_spawn_batched_glb_multimesh(p_root, "PO2WallBatch", PATH_PO2_WALL_GLB, wall_transforms, {
		"concrete_wall": _mat_precast,
		"concrete_dark": _mat_concrete_dark,
		"forged_steel": _mat_forged_steel,
		"rusted_iron": _mat_rusted_iron,
		"barbed_wire": _mat_barbed_wire,
	})

	# Analytical Jolt Colliders for all 4 walls (including Milestone 1 temporary KPP-1 portal gate blocker)
	_add_box_proxy("WallProxy_West_N", Vector3(0.75, 6.90, KPP_GAP_Z_MIN - WALL_Z_NORTH), Vector3(WALL_X_WEST, GRADE_Y + 3.45, (WALL_Z_NORTH + KPP_GAP_Z_MIN) * 0.5))
	_add_box_proxy("WallProxy_West_S", Vector3(0.75, 6.90, WALL_Z_SOUTH - KPP_GAP_Z_MAX), Vector3(WALL_X_WEST, GRADE_Y + 3.45, (KPP_GAP_Z_MAX + WALL_Z_SOUTH) * 0.5))
	_add_box_proxy("WallProxy_East", Vector3(0.75, 6.90, WALL_Z_SOUTH - WALL_Z_NORTH), Vector3(WALL_X_EAST, GRADE_Y + 3.45, (WALL_Z_NORTH + WALL_Z_SOUTH) * 0.5))
	_add_box_proxy("WallProxy_North", Vector3(WALL_X_EAST - WALL_X_WEST, 6.90, 0.75), Vector3((WALL_X_WEST + WALL_X_EAST) * 0.5, GRADE_Y + 3.45, WALL_Z_NORTH))
	_add_box_proxy("WallProxy_South", Vector3(WALL_X_EAST - WALL_X_WEST, 6.90, 0.75), Vector3((WALL_X_WEST + WALL_X_EAST) * 0.5, GRADE_Y + 3.45, WALL_Z_SOUTH))

	# Interactive Walkable KPP-1 Gatehouse, Boom Barrier & Lobby Terrace Yard Breaker Station (Milestone 2)
	_kpp_gatehouse = KPPGatehouse3D.new()
	_kpp_gatehouse.name = "KPP1_Gatehouse"
	_kpp_gatehouse.position = Vector3(WALL_X_WEST, GRADE_Y, ROAD_Z_CENTER)
	p_root.add_child(_kpp_gatehouse)
	_kpp_gatehouse.apply_exterior_materials({
		"concrete_wall": _mat_precast,
		"concrete_dark": _mat_concrete_dark,
		"forged_steel": _mat_forged_steel,
		"rusted_iron": _mat_rusted_iron,
		"enamel_olive": _mat_enamel_olive,
		"hazard_yellow": _mat_chevron,
		"alarm_red": _mat_stack_red,
		"brass": _mat_brass,
		"plaque_pad": _mat_plaque,
		"glass_window": _mat_glass_window,
		"lamp_lens": _mat_sodium_bulb,
		"beacon_red": _mat_beacon_red,
	})

	# 4 PO-2 Corner Bastion Piers
	var corner_scene: PackedScene = load(PATH_PO2_CORNER_GLB) as PackedScene if ResourceLoader.exists(PATH_PO2_CORNER_GLB) else null
	if corner_scene != null:
		var corners: Array[Vector3] = [
			Vector3(WALL_X_WEST, GRADE_Y, WALL_Z_NORTH),
			Vector3(WALL_X_WEST, GRADE_Y, WALL_Z_SOUTH),
			Vector3(WALL_X_EAST, GRADE_Y, WALL_Z_NORTH),
			Vector3(WALL_X_EAST, GRADE_Y, WALL_Z_SOUTH),
		]
		for ci: int in range(corners.size()):
			var cinst: Node3D = corner_scene.instantiate() as Node3D
			cinst.name = "PO2CornerPier_%d" % ci
			cinst.position = corners[ci]
			p_root.add_child(cinst)
			_apply_slot_materials(cinst, {
				"concrete_wall": _mat_precast,
				"concrete_dark": _mat_concrete_dark,
				"forged_steel": _mat_forged_steel,
				"rusted_iron": _mat_rusted_iron,
				"barbed_wire": _mat_barbed_wire,
				"beacon_red": _mat_beacon_red,
			})

	# 4 Concrete Guard Watchtowers w/ Sweeping Searchlights & Crimson Beacons
	var tower_scene: PackedScene = load(PATH_WATCHTOWER_GLB) as PackedScene if ResourceLoader.exists(PATH_WATCHTOWER_GLB) else null
	if tower_scene != null:
		var tower_specs: Array[Dictionary] = [
			{"name": "Watchtower_NW", "pos": Vector3(WALL_X_WEST + 5.0, GRADE_Y, WALL_Z_NORTH + 5.0), "yaw": 42.0, "shadow": true, "phase": 0.0},
			{"name": "Watchtower_SW", "pos": Vector3(WALL_X_WEST + 5.0, GRADE_Y, WALL_Z_SOUTH - 5.0), "yaw": 135.0, "shadow": true, "phase": 1.8},
			{"name": "Watchtower_NE", "pos": Vector3(WALL_X_EAST - 5.0, GRADE_Y, WALL_Z_NORTH + 5.0), "yaw": -45.0, "shadow": false, "phase": 3.1},
			{"name": "Watchtower_SE", "pos": Vector3(WALL_X_EAST - 5.0, GRADE_Y, WALL_Z_SOUTH - 5.0), "yaw": -135.0, "shadow": false, "phase": 4.4},
		]
		var cone_mesh: ArrayMesh = _build_beam_frustum_mesh(0.34, 12.0, 92.0, 24)

		for ts: Dictionary in tower_specs:
			var tpos: Vector3 = ts["pos"] as Vector3
			var tyaw: float = float(ts["yaw"])
			var tinst: Node3D = tower_scene.instantiate() as Node3D
			tinst.name = str(ts["name"])
			tinst.position = tpos
			tinst.rotation_degrees = Vector3(0.0, tyaw, 0.0)
			p_root.add_child(tinst)
			_apply_slot_materials(tinst, {
				"concrete_wall": _mat_precast,
				"concrete_dark": _mat_concrete_dark,
				"forged_steel": _mat_forged_steel,
				"rusted_iron": _mat_rusted_iron,
				"enamel_olive": _mat_cladding,
				"hazard_yellow": _mat_chevron,
				"plaque_pad": _mat_plaque,
				"glass_window": _mat_glass_window,
				"lamp_lens": _mat_lamp_lens,
				"beacon_red": _mat_beacon_red,
			})
			_add_box_proxy("%s_Proxy" % str(ts["name"]), Vector3(4.20, 12.0, 4.20), tpos + Vector3(0.0, 6.0, 0.0))

			# Searchlight Sweeping Pivot at Watchtower roof
			var sl_piv: Node3D = Node3D.new()
			sl_piv.name = "%s_SearchlightPivot" % str(ts["name"])
			sl_piv.position = Vector3(0.0, 12.25, 0.72)
			tinst.add_child(sl_piv)
			var sl_spot: SpotLight3D = SpotLight3D.new()
			sl_spot.name = "SearchlightSpot"
			sl_spot.light_color = Color("#c8e2ff")
			sl_spot.light_energy = 32.0
			sl_spot.light_volumetric_fog_energy = 3.6
			sl_spot.spot_range = 115.0
			sl_spot.spot_angle = 20.0
			sl_spot.spot_attenuation = 0.90
			sl_spot.shadow_enabled = bool(ts["shadow"])
			sl_spot.rotation_degrees = Vector3(-16.0, 180.0, 0.0)
			sl_piv.add_child(sl_spot)
			_facility_lights.append({"light": sl_spot, "base": 32.0})
			var sl_beam: MeshInstance3D = MeshInstance3D.new()
			sl_beam.name = "SearchlightBeamCone"
			sl_beam.mesh = cone_mesh
			sl_beam.material_override = _mat_searchlight_beam
			sl_beam.rotation_degrees = Vector3(-16.0, 180.0, 0.0)
			sl_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			sl_piv.add_child(sl_beam)
			_searchlight_beam_meshes.append(sl_beam)
			_searchlight_pivots.append({"node": sl_piv, "base_yaw": 0.0, "phase": float(ts["phase"])})

			var b_lt: OmniLight3D = OmniLight3D.new()
			b_lt.name = "%s_BeaconLight" % str(ts["name"])
			b_lt.position = Vector3(0.0, 14.55, -0.55)
			b_lt.light_color = Color("#ff2a2a")
			b_lt.light_energy = 4.2
			b_lt.omni_range = 18.0
			tinst.add_child(b_lt)
			_beacon_lights.append({"light": b_lt, "base": 4.2})

			var cab_lt: OmniLight3D = OmniLight3D.new()
			cab_lt.name = "%s_CabinLamp" % str(ts["name"])
			cab_lt.position = Vector3(0.0, 10.65, 0.0)
			cab_lt.light_color = Color("#ff9e3b")
			cab_lt.light_energy = 3.2
			cab_lt.omni_range = 8.5
			cab_lt.shadow_enabled = false
			tinst.add_child(cab_lt)
			_facility_lights.append({"light": cab_lt, "base": 3.2})

	# Distance-faded Stenciled Cyrillic Warning Decals along West/North/South Interior Wall Face
	var warn_tex: ImageTexture = _make_warning_decal_texture()
	_owned_textures.append(warn_tex)
	for di: int in range(7):
		var dz: float = -132.0 + float(di) * 32.0
		if absf(dz - ROAD_Z_CENTER) < 12.0:
			continue
		_spawn_decal(p_root, "WestWallWarnDecal_%d" % di, Vector3(WALL_X_WEST + 0.30, GRADE_Y + 2.25, dz), Vector3(0.32, 1.35, 3.40), Vector3(0.0, 90.0, 0.0), warn_tex, 0.85)


func _build_plant_megastructure() -> void:
	var m_root: Node3D = Node3D.new()
	m_root.name = "RBMK1000PlantExterior"
	add_child(m_root)

	var facade_slot_map: Dictionary = {
		"board_concrete": _mat_board_concrete,
		"precast_dark": _mat_monolith_dark,
		"granite_dark": _mat_granite_dark,
		"concrete_wall": _mat_monolith,
		"concrete_dark": _mat_monolith_dark,
		"forged_steel": _mat_forged_steel,
		"rusted_iron": _mat_rusted_iron,
		"foil_duct": _mat_foil_duct,
		"enamel_olive": _mat_enamel_olive,
		"industrial_window": _mat_ind_window,
		"hazard_yellow": _mat_chevron,
		"alarm_red": _mat_stack_red,
		"velvet_crimson": _mat_banner_cloth,
		"snow_drift": _mat_snow_drift,
		"pine_bark": _mat_pine_bark,
		"evergreen_bough": _mat_evergreen_bough,
		"neon_red": _mat_beacon_red,
		"brass": _mat_brass,
		"plaque_pad": _mat_plaque,
		"porcelain_white": _mat_porcelain,
		"lamp_lens": _mat_sodium_bulb,
	}

	# 1. Admin & Lobby Operations Tower (ABK-4 Sculpted Architectural Overhaul, zero overlapping boxes/flags)
	# Keep Lobby West portal opening (Z = -41.25..-38.75, Y = 5.00..7.52) 100% unobstructed; N/S/E enclosures seal light cleanly.
	_add_box(m_root, "AdminWestWall_N", Vector3(0.32, 18.20, 5.95), Vector3(-15.08, GRADE_Y + 9.10, -44.225), _mat_monolith)
	_add_box(m_root, "AdminWestWall_S", Vector3(0.32, 18.20, 5.95), Vector3(-15.08, GRADE_Y + 9.10, -35.775), _mat_monolith)
	_add_box(m_root, "AdminWestWall_Upper", Vector3(0.32, 15.10, 2.50), Vector3(-15.08, 7.50 + 7.55, ROAD_Z_CENTER), _mat_monolith)
	_add_box(m_root, "AdminNorthWall", Vector3(25.10, 18.20, 0.34), Vector3(-2.85, GRADE_Y + 9.10, -47.25), _mat_monolith)
	_add_box(m_root, "AdminSouthWall", Vector3(25.10, 18.20, 0.34), Vector3(-2.85, GRADE_Y + 9.10, -31.85), _mat_monolith)
	_add_box(m_root, "AdminEastWall", Vector3(0.34, 18.20, 15.74), Vector3(9.65, GRADE_Y + 9.10, -39.55), _mat_monolith)
	_add_box(m_root, "AdminRoofSlab", Vector3(26.10, 0.90, 16.50), Vector3(-2.85, 22.40, -39.55), _mat_monolith_dark)

	var abk4_scene: PackedScene = load(PATH_ABK4_FACADE_GLB) as PackedScene if ResourceLoader.exists(PATH_ABK4_FACADE_GLB) else null
	if abk4_scene != null:
		var abk4_inst: Node3D = abk4_scene.instantiate() as Node3D
		abk4_inst.name = "ABK4AdminTowerFacade"
		abk4_inst.position = Vector3(-15.26, GRADE_Y, ROAD_Z_CENTER)
		abk4_inst.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		m_root.add_child(abk4_inst)
		_apply_slot_materials(abk4_inst, facade_slot_map)

	# Wind-animated crimson velvet banners pinned at ABK-4 top brass scroll rods (Z=+0.58m -> X=-15.84m, Y=17.70m)
	_spawn_animated_abk4_banner(m_root, "AnimatedBanner_Admin_N", Vector3(-15.84, 17.70, -43.06), "GLORY TO", "СЛАВА КПСС!", 0.7)
	_spawn_animated_abk4_banner(m_root, "AnimatedBanner_Admin_S", Vector3(-15.84, 17.70, -36.94), "PEACEFUL", "МИРНЫЙ АТОМ!", 3.4)

	# Keep remaining Turbine Hall facade banners + rooftop propaganda sign framed cleanly inside ABK-4 open crown
	_add_vertical_propaganda_banner(m_root, "Banner_Turbine_S", Vector3(-13.78, 10.60, 4.20), "THE PLAN", "ПЛАН — ЗАКОН!")
	_add_vertical_propaganda_banner(m_root, "Banner_Turbine_N", Vector3(-13.78, 10.60, -4.20), "SECTOR 84", "СЕКТОР №84!")
	_add_plaque(m_root, "RooftopPropagandaSign", Vector3(-15.46, 28.44, ROAD_Z_CENTER), Vector3(0.0, -90.0, 0.0), 12.60, 2.45, "PEOPLE'S NUCLEAR PLANT NO. 4", "АЭС №4 • СЕКТОР 84 • РАСПЛАВЛЕНИЕ — ПРОПАГАНДА!", Color("#ffd25a"), true)

	var med_scene: PackedScene = load(PATH_MEDALLION_GLB) as PackedScene if ResourceLoader.exists(PATH_MEDALLION_GLB) else null

	# 2. Colossal 50m Reactor Block 4 Monolith (X = -15.0..+15.0, Z = -50.0..-96.0, Y = 4.40..54.40m)
	# Core structural masonry strictly outside ReactorHall3D (-13.0..+13.0, Z=-54..-92, Y=0..18.5)
	_add_box(m_root, "ReactorBlock_WestWall", Vector3(1.20, 34.00, 46.00), Vector3(-14.40, GRADE_Y + 17.00, -73.00), _mat_monolith)
	_add_box(m_root, "ReactorBlock_EastWall", Vector3(1.20, 34.00, 46.00), Vector3(14.40, GRADE_Y + 17.00, -73.00), _mat_monolith)
	_add_box(m_root, "ReactorBlock_NorthWall", Vector3(30.00, 34.00, 1.40), Vector3(0.0, GRADE_Y + 17.00, -95.30), _mat_monolith)
	_add_box(m_root, "ReactorBlock_SouthWall", Vector3(30.00, 34.00, 1.40), Vector3(0.0, GRADE_Y + 17.00, -50.70), _mat_monolith)
	_add_box(m_root, "ReactorBlock_LowerRoof", Vector3(31.40, 2.20, 47.40), Vector3(0.0, 38.40, -73.00), _mat_monolith_dark)
	_add_box(m_root, "ReactorBlock_UpperCentralHall", Vector3(22.00, 16.00, 36.00), Vector3(0.0, 46.40, -73.00), _mat_monolith)
	_add_box(m_root, "ReactorBlock_UpperRoofCap", Vector3(23.40, 1.60, 37.40), Vector3(0.0, 54.60, -73.00), _mat_monolith_dark)
	_indoor_overlap_proxies.append(_add_box_proxy("ReactorBlock_WestProxy", Vector3(1.60, 34.00, 46.40), Vector3(-14.40, GRADE_Y + 17.00, -73.00)))
	_indoor_overlap_proxies.append(_add_box_proxy("ReactorBlock_NorthProxy", Vector3(30.40, 34.00, 1.80), Vector3(0.0, GRADE_Y + 17.00, -95.30)))

	# MultiMesh-Batched 102-Part Brutalist Facade Bays wrapping Reactor Block 4 & Turbine Hall!
	var bay_transforms: Array[Transform3D] = []
	var basis_west: Basis = Basis.from_euler(Vector3(0.0, deg_to_rad(-90.0), 0.0))
	var basis_east: Basis = Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0))
	var basis_north: Basis = Basis.from_euler(Vector3(0.0, PI, 0.0))
	var basis_south: Basis = Basis.IDENTITY

	# Reactor Block 4 West Lower Tier (9 bays) & Upper Tier (flanking Mosaic bays 0..2 and 6..8) + North Wall (6 bays)
	for r_i: int in range(9):
		var bz: float = -54.60 - float(r_i) * 4.60
		bay_transforms.append(Transform3D(basis_west, Vector3(-15.02, GRADE_Y, bz)))
		if r_i < 3 or r_i > 5:
			bay_transforms.append(Transform3D(basis_west, Vector3(-15.02, GRADE_Y + 16.00, bz)))
		bay_transforms.append(Transform3D(basis_east, Vector3(15.02, GRADE_Y, bz)))
		bay_transforms.append(Transform3D(basis_east, Vector3(15.02, GRADE_Y + 16.00, bz)))
	for rn_i: int in range(6):
		var bx: float = -11.50 + float(rn_i) * 4.60
		bay_transforms.append(Transform3D(basis_north, Vector3(bx, GRADE_Y, -95.95)))
		bay_transforms.append(Transform3D(basis_north, Vector3(bx, GRADE_Y + 16.00, -95.95)))

	# Reactor Upper Central Hall Bays (Y = 38.4..54.4m, 7 bays along West & East)
	var upper_basis_w: Basis = basis_west.scaled(Vector3(1.0, 0.96, 0.90))
	var upper_basis_e: Basis = basis_east.scaled(Vector3(1.0, 0.96, 0.90))
	for ur_i: int in range(7):
		var ubz: float = -59.20 - float(ur_i) * 4.60
		if ur_i != 3:
			bay_transforms.append(Transform3D(upper_basis_w, Vector3(-11.02, 38.50, ubz)))
		bay_transforms.append(Transform3D(upper_basis_e, Vector3(11.02, 38.50, ubz)))

	# Turbine Hall West Facade (12 bays, Y=4.4..16.4) & South Facade (5 bays)
	var turb_basis_w: Basis = basis_west.scaled(Vector3(1.0, 0.75, 0.92))
	var turb_basis_e: Basis = basis_east.scaled(Vector3(1.0, 0.75, 0.92))
	var turb_basis_s: Basis = basis_south.scaled(Vector3(1.0, 0.75, 0.92))
	for tb_i: int in range(13):
		var tbz: float = -27.20 + float(tb_i) * 4.60
		bay_transforms.append(Transform3D(turb_basis_w, Vector3(-12.98, GRADE_Y, tbz)))
		bay_transforms.append(Transform3D(turb_basis_e, Vector3(12.98, GRADE_Y, tbz)))
	for ts_i: int in range(5):
		var tsx: float = -9.20 + float(ts_i) * 4.60
		bay_transforms.append(Transform3D(turb_basis_s, Vector3(tsx, GRADE_Y, 31.85)))

	_spawn_batched_glb_multimesh(m_root, "RBMKFacadeBaysBatch", PATH_FACADE_BAY_GLB, bay_transforms, facade_slot_map)

	# Monumental Soviet Constructivist Smalt-Tile Mosaic Mural on Reactor Block 4 West (Z=-73.0, Y=22..30m)
	_add_box(m_root, "MosaicFrameBack", Vector3(0.68, 8.80, 14.40), Vector3(-15.32, 27.60, -73.00), _mat_monolith_dark)
	_add_box(m_root, "MosaicBrowHood", Vector3(1.35, 0.65, 14.80), Vector3(-15.65, 32.15, -73.00), _mat_monolith_dark)
	_add_box(m_root, "MosaicSillLedge", Vector3(1.15, 0.45, 14.80), Vector3(-15.55, 23.15, -73.00), _mat_monolith_dark)
	var mos_qm: QuadMesh = QuadMesh.new()
	mos_qm.size = Vector2(13.60, 7.60)
	var mos_mi: MeshInstance3D = MeshInstance3D.new()
	mos_mi.name = "SovietPeacefulAtomMosaic"
	mos_mi.mesh = mos_qm
	mos_mi.material_override = _mat_mosaic
	mos_mi.position = Vector3(-15.72, 27.60, -73.00)
	mos_mi.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	m_root.add_child(mos_mi)
	_add_plaque(m_root, "ReactorBlock4Sign", Vector3(-15.78, 35.10, -73.00), Vector3(0.0, -90.0, 0.0), 11.20, 2.25, "UNIT 4  •  RBMK-1000", "ЭНЕРГОБЛОК №4  •  1000 МВт  •  СССР 1984", Color("#ffb000"), true)

	if med_scene != null:
		var upper_med: Node3D = med_scene.instantiate() as Node3D
		upper_med.name = "ReactorUpperCentralMedallion"
		upper_med.position = Vector3(-11.15, 43.20, -73.00)
		upper_med.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		upper_med.scale = Vector3(1.45, 1.45, 1.45)
		m_root.add_child(upper_med)
		_apply_slot_materials(upper_med, facade_slot_map)

	# Exterior Industrial Catwalk & Insulated Steam Duct Galleries
	var cat_scene: PackedScene = load(PATH_CATWALK_DUCT_GLB) as PackedScene if ResourceLoader.exists(PATH_CATWALK_DUCT_GLB) else null
	if cat_scene != null:
		var cat_specs: Array[Dictionary] = [
			{"name": "ReactorCatwalk_S", "pos": Vector3(-15.05, 17.80, -59.50), "rot": Vector3(0.0, -90.0, 0.0)},
			{"name": "ReactorCatwalk_N", "pos": Vector3(-15.05, 17.80, -86.50), "rot": Vector3(0.0, -90.0, 0.0)},
			{"name": "ReactorCatwalk_High", "pos": Vector3(-11.05, 36.20, -73.00), "rot": Vector3(0.0, -90.0, 0.0)},
			{"name": "TurbineCatwalk_N", "pos": Vector3(-13.02, 9.60, -14.00), "rot": Vector3(0.0, -90.0, 0.0)},
			{"name": "TurbineCatwalk_S", "pos": Vector3(-13.02, 9.60, 14.00), "rot": Vector3(0.0, -90.0, 0.0)},
		]
		for cs_d: Dictionary in cat_specs:
			var cinst: Node3D = cat_scene.instantiate() as Node3D
			cinst.name = str(cs_d["name"])
			cinst.position = cs_d["pos"] as Vector3
			cinst.rotation_degrees = cs_d["rot"] as Vector3
			m_root.add_child(cinst)
			_apply_slot_materials(cinst, facade_slot_map)

	# Ground-Level Armored Service Annexes & 6kV Outdoor Transformer Skids
	var annex_scene: PackedScene = load(PATH_SERVICE_ANNEX_GLB) as PackedScene if ResourceLoader.exists(PATH_SERVICE_ANNEX_GLB) else null
	if annex_scene != null:
		var annex_specs: Array[Dictionary] = [
			{"name": "ReactorServiceAnnex_S", "pos": Vector3(-15.05, GRADE_Y, -59.50)},
			{"name": "ReactorServiceAnnex_N", "pos": Vector3(-15.05, GRADE_Y, -86.50)},
			{"name": "TurbineServiceAnnex_N", "pos": Vector3(-13.02, GRADE_Y, -18.50)},
			{"name": "TurbineServiceAnnex_S", "pos": Vector3(-13.02, GRADE_Y, 16.50)},
		]
		for ax_d: Dictionary in annex_specs:
			var apos: Vector3 = ax_d["pos"] as Vector3
			var ainst: Node3D = annex_scene.instantiate() as Node3D
			ainst.name = str(ax_d["name"])
			ainst.position = apos
			ainst.rotation_degrees = Vector3(0.0, -90.0, 0.0)
			m_root.add_child(ainst)
			_apply_slot_materials(ainst, facade_slot_map)
			_add_box_proxy("%s_Proxy" % str(ax_d["name"]), Vector3(3.80, 4.60, 7.00), apos + Vector3(-1.90, 2.30, 0.0))

	# 3. Turbine Hall Structural Shell Core (backing behind facade bays, clear of interior B1)
	_add_box(m_root, "TurbineExt_WestWall", Vector3(0.65, 12.10, 62.00), Vector3(-12.68, GRADE_Y + 6.05, 1.00), _mat_cladding)
	_add_box(m_root, "TurbineExt_EastWall", Vector3(0.65, 12.10, 62.00), Vector3(12.68, GRADE_Y + 6.05, 1.00), _mat_cladding)
	_add_box(m_root, "TurbineExt_SouthWall", Vector3(26.00, 12.10, 0.70), Vector3(0.0, GRADE_Y + 6.05, 31.65), _mat_monolith)
	_add_box(m_root, "TurbineExt_Roof", Vector3(26.60, 1.20, 62.80), Vector3(0.0, 16.00, 1.00), _mat_monolith_dark)
	_add_box_proxy("TurbineExt_WestProxy", Vector3(1.10, 12.10, 62.20), Vector3(-12.85, GRADE_Y + 6.05, 1.00))
	_add_box_proxy("TurbineExt_SouthProxy", Vector3(26.20, 12.10, 1.10), Vector3(0.0, GRADE_Y + 6.05, 31.65))
	for vs_z: float in [8.4, 0.0, -19.2]:
		_add_cyl(m_root, "TurbineRoofVent_%d" % int(vs_z), 0.65, 4.80, Vector3(2.20, 18.90, vs_z), _mat_forged_steel, 16)
		_add_box(m_root, "TurbineVentBase_%d" % int(vs_z), Vector3(2.20, 1.40, 2.20), Vector3(2.20, 17.20, vs_z), _mat_monolith_dark)

	# 4. Chernobyl-Style Trussed 135m Red-and-White VT-2 Vent Stack (Base Y=54.4m -> Top Y=189.4m!)
	var stack_base_y: float = 54.40
	var stack_courses: int = 12
	var course_h: float = 11.25
	_add_cyl(m_root, "VT2ConcretePedestal", 8.40, 4.20, Vector3(0.0, stack_base_y + 1.80, -73.00), _mat_monolith_dark, 24)
	for dx_d: float in [-5.8, 5.8]:
		_add_box(m_root, "VT2IntakeDuct_%d" % int(dx_d), Vector3(3.40, 3.80, 16.00), Vector3(dx_d, stack_base_y + 2.20, -73.00), _mat_foil_duct)
	for ci: int in range(stack_courses):
		var t0: float = float(ci) / float(stack_courses)
		var t1: float = float(ci + 1) / float(stack_courses)
		var r_bot: float = lerpf(6.30, 4.05, t0)
		var r_top: float = lerpf(6.30, 4.05, t1)
		var cm: CylinderMesh = CylinderMesh.new()
		cm.bottom_radius = r_bot
		cm.top_radius = r_top
		cm.height = course_h + 0.08
		cm.radial_segments = 32
		cm.rings = 1
		var cmi: MeshInstance3D = MeshInstance3D.new()
		cmi.name = "VT2StackCourse_%d" % ci
		cmi.mesh = cm
		cmi.material_override = _mat_stack_red if (ci >= 4 and ci % 2 == 0) else _mat_stack_white
		cmi.position = Vector3(0.0, stack_base_y + (float(ci) + 0.5) * course_h, -73.00)
		m_root.add_child(cmi)

	# External Structural Steel Lattice Truss Skeleton around VT-2 Shaft (batched in MultiMeshInstance3D!)
	var leg_xf: Array[Transform3D] = []
	var ring_xf: Array[Transform3D] = []
	var stack_center: Vector3 = Vector3(0.0, stack_base_y, -73.00)
	for ri_tr: int in range(9):
		var ry: float = 10.0 + float(ri_tr) * 11.25
		var rr: float = lerpf(6.45, 4.75, ry / 110.0)
		for si: int in range(8):
			var a0: float = TAU * float(si) / 8.0
			var a1: float = TAU * float((si + 1) % 8) / 8.0
			var p0: Vector3 = stack_center + Vector3(cos(a0) * rr, ry, sin(a0) * rr)
			var p1: Vector3 = stack_center + Vector3(cos(a1) * rr, ry, sin(a1) * rr)
			var mid: Vector3 = (p0 + p1) * 0.5
			var dir: Vector3 = (p1 - p0).normalized()
			var seg_len: float = p0.distance_to(p1)
			var b_ring: Basis = Basis(dir, Vector3.UP, dir.cross(Vector3.UP).normalized()).scaled(Vector3(seg_len, 1.0, 1.0))
			ring_xf.append(Transform3D(b_ring, mid))
	for si: int in range(8):
		var a_l: float = TAU * float(si) / 8.0
		var bot_p: Vector3 = stack_center + Vector3(cos(a_l) * 6.55, 2.0, sin(a_l) * 6.55)
		var top_p: Vector3 = stack_center + Vector3(cos(a_l) * 4.70, 108.0, sin(a_l) * 4.70)
		var mid_l: Vector3 = (bot_p + top_p) * 0.5
		var up_dir: Vector3 = (top_p - bot_p).normalized()
		var right_v: Vector3 = up_dir.cross(Vector3.FORWARD).normalized()
		if right_v.length_squared() < 0.01:
			right_v = Vector3.RIGHT
		var fwd_v: Vector3 = right_v.cross(up_dir).normalized()
		var b_leg: Basis = Basis(right_v, up_dir, fwd_v).scaled(Vector3(1.0, bot_p.distance_to(top_p), 1.0))
		leg_xf.append(Transform3D(b_leg, mid_l))

	var unit_leg_m: BoxMesh = BoxMesh.new()
	unit_leg_m.size = Vector3(0.30, 1.0, 0.30)
	_spawn_multimesh_transforms(m_root, "VT2TrussLegs", unit_leg_m, _mat_forged_steel, leg_xf, Vector3.ZERO, true)
	var unit_ring_m: BoxMesh = BoxMesh.new()
	unit_ring_m.size = Vector3(1.0, 0.24, 0.24)
	_spawn_multimesh_transforms(m_root, "VT2TrussCollars", unit_ring_m, _mat_rusted_iron, ring_xf, Vector3.ZERO, true)

	var vt2_crown_scene: PackedScene = load(PATH_VT2_CROWN_GLB) as PackedScene if ResourceLoader.exists(PATH_VT2_CROWN_GLB) else null
	if vt2_crown_scene != null:
		var crown_inst: Node3D = vt2_crown_scene.instantiate() as Node3D
		crown_inst.name = "VT2VentStackCrown"
		crown_inst.position = Vector3(0.0, stack_base_y + 107.0, -73.00)
		m_root.add_child(crown_inst)
		_apply_slot_materials(crown_inst, {
			"forged_steel": _mat_forged_steel,
			"rusted_iron": _mat_rusted_iron,
			"barbed_wire": _mat_barbed_wire,
			"alarm_red": _mat_stack_red,
			"beacon_red": _mat_beacon_red,
		})
	for b_h: float in [132.0, 186.5]:
		var stk_b: OmniLight3D = OmniLight3D.new()
		stk_b.name = "VT2AviationBeacon_%d" % int(b_h)
		stk_b.position = Vector3(0.0, b_h, -73.00)
		stk_b.light_color = Color("#ff2a2a")
		stk_b.light_energy = 9.5
		stk_b.omni_range = 38.0
		m_root.add_child(stk_b)
		_beacon_lights.append({"light": stk_b, "base": 9.5})

	# 5. Architectural Uplighting Washing Reactor Block 4 Mosaic, Lobby Propaganda & VT-2 Stack
	var arch_spots: Array[Dictionary] = [
		{"name": "MosaicUplight_S", "pos": Vector3(-24.5, 16.5, -67.0), "target": Vector3(-15.7, 27.6, -72.0), "col": Color("#ff9e3b"), "e": 55.0, "range": 38.0, "ang": 48.0},
		{"name": "MosaicUplight_N", "pos": Vector3(-24.5, 16.5, -79.0), "target": Vector3(-15.7, 27.6, -74.0), "col": Color("#ff9e3b"), "e": 55.0, "range": 38.0, "ang": 48.0},
		{"name": "ReactorLowerWash", "pos": Vector3(-26.0, 5.2, -73.0), "target": Vector3(-15.2, 16.0, -73.0), "col": Color("#7cb2db"), "e": 42.0, "range": 40.0, "ang": 62.0},
		{"name": "AdminPropagandaWash", "pos": Vector3(-26.5, 8.8, -40.0), "target": Vector3(-15.5, 18.5, -40.0), "col": Color("#ffab4c"), "e": 46.0, "range": 38.0, "ang": 60.0},
		{"name": "AdminMedallionWash", "pos": Vector3(-23.0, 11.2, -40.0), "target": Vector3(-15.5, 15.2, -40.0), "col": Color("#ffb866"), "e": 32.0, "range": 26.0, "ang": 48.0},
		{"name": "AdminSteelRim_N", "pos": Vector3(-22.5, 6.2, -45.5), "target": Vector3(-15.6, 17.5, -42.5), "col": Color("#7cb2db"), "e": 24.0, "range": 32.0, "ang": 56.0},
		{"name": "AdminSteelRim_S", "pos": Vector3(-22.5, 6.2, -34.5), "target": Vector3(-15.6, 17.5, -37.5), "col": Color("#7cb2db"), "e": 24.0, "range": 32.0, "ang": 56.0},
		{"name": "TurbineFacadeWash", "pos": Vector3(-24.0, 5.4, 2.0), "target": Vector3(-13.2, 11.5, 2.0), "col": Color("#ff9e3b"), "e": 38.0, "range": 42.0, "ang": 68.0},
		{"name": "VT2StackBaseWash", "pos": Vector3(-16.0, 56.0, -68.0), "target": Vector3(0.0, 96.0, -73.0), "col": Color("#ffb562"), "e": 95.0, "range": 95.0, "ang": 52.0},
	]
	for asp: Dictionary in arch_spots:
		var sp: SpotLight3D = SpotLight3D.new()
		sp.name = str(asp["name"])
		sp.light_color = asp["col"] as Color
		sp.light_energy = float(asp["e"])
		sp.spot_range = float(asp["range"])
		sp.spot_angle = float(asp["ang"])
		sp.spot_attenuation = 0.85
		sp.shadow_enabled = false
		if str(asp["name"]) != "VT2StackBaseWash":
			sp.distance_fade_enabled = true
			sp.distance_fade_begin = 240.0
			sp.distance_fade_length = 45.0
		m_root.add_child(sp)
		sp.look_at_from_position(asp["pos"] as Vector3, asp["target"] as Vector3, Vector3.UP)
		_facility_lights.append({"light": sp, "base": float(asp["e"])})

	# 6. Inner East Security Fence dividing Walkable West Zone from East Cooling/Switchyard Zone (X = +18.5m)
	for fz_i: int in range(28):
		var fz: float = WALL_Z_NORTH + 4.0 + float(fz_i) * 8.0
		_add_box(m_root, "InnerEastFencePost_%d" % fz_i, Vector3(0.14, 3.40, 0.14), Vector3(18.50, GRADE_Y + 1.70, fz), _mat_forged_steel)
	_add_box(m_root, "InnerEastFenceRailTop", Vector3(0.08, 0.08, 218.0), Vector3(18.50, GRADE_Y + 3.10, -40.0), _mat_rusted_iron)
	_add_box(m_root, "InnerEastFenceRailMid", Vector3(0.08, 0.08, 218.0), Vector3(18.50, GRADE_Y + 1.55, -40.0), _mat_rusted_iron)


func _spawn_animated_abk4_banner(
	parent: Node3D,
	b_name: String,
	top_rod_pos: Vector3,
	top_en: String,
	main_cyr: String,
	seed: float
) -> void:
	var b_root: Node3D = Node3D.new()
	b_root.name = b_name
	b_root.position = top_rod_pos
	b_root.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	parent.add_child(b_root)

	var vp: SubViewport = SubViewport.new()
	vp.name = b_name + "_ArtworkVP"
	vp.size = Vector2i(512, 1536)
	vp.disable_3d = true
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	b_root.add_child(vp)
	_banner_viewports.append(vp)

	var drawer: _ABK4BannerArtworkDrawer = _ABK4BannerArtworkDrawer.new(_get_cyr_font(), top_en, main_cyr)
	drawer.name = b_name + "_ArtworkDrawer"
	vp.add_child(drawer)

	var sh: Shader = load(PATH_BANNER_WIND_SHADER) as Shader if ResourceLoader.exists(PATH_BANNER_WIND_SHADER) else null
	var mat: ShaderMaterial = ShaderMaterial.new()
	if sh != null:
		mat.shader = sh
	if ResourceLoader.exists(PATH_VELVET_DIFF):
		var vd: Texture2D = load(PATH_VELVET_DIFF) as Texture2D
		mat.set_shader_parameter("velvet_albedo_tex", vd)
		_owned_textures.append(vd)
	if ResourceLoader.exists(PATH_VELVET_NOR):
		var vn: Texture2D = load(PATH_VELVET_NOR) as Texture2D
		mat.set_shader_parameter("velvet_normal_tex", vn)
		_owned_textures.append(vn)
	if ResourceLoader.exists(PATH_VELVET_ARM):
		var va: Texture2D = load(PATH_VELVET_ARM) as Texture2D
		mat.set_shader_parameter("velvet_arm_tex", va)
		_owned_textures.append(va)
	mat.set_shader_parameter("emblem_tex", vp.get_texture())
	mat.set_shader_parameter("velvet_tint", Color(0.56, 0.08, 0.07, 1.0))
	mat.set_shader_parameter("banner_seed", seed)
	mat.set_shader_parameter("wind_strength", 1.0)
	mat.set_shader_parameter("wind_speed", 1.0)
	mat.set_shader_parameter("banner_width_m", 1.34)
	mat.set_shader_parameter("banner_height_m", 5.20)
	_owned_shaders.append(mat)
	_owned_materials.append(mat)
	_banner_wind_mats.append(mat)

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = b_name + "_ClothMesh"
	mi.mesh = _build_swallowtail_banner_mesh(1.34, 5.20, 0.56, 24, 44)
	mi.material_override = mat
	mi.extra_cull_margin = 0.80
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	b_root.add_child(mi)


static func _build_swallowtail_banner_mesh(
	width: float,
	height: float,
	notch_depth: float,
	nx: int,
	ny: int
) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var verts: Array[Vector3] = []
	var uvs: Array[Vector2] = []
	var cols: int = nx + 1
	for iy: int in range(ny + 1):
		var v: float = float(iy) / float(ny)
		for ix: int in range(cols):
			var u: float = float(ix) / float(nx)
			var lx: float = (u - 0.5) * width
			var notch_lift: float = (1.0 - absf(2.0 * u - 1.0)) * notch_depth
			var y_bot: float = -height + notch_lift
			var ly: float = lerpf(0.0, y_bot, v)
			verts.append(Vector3(lx, ly, 0.0))
			uvs.append(Vector2(u, v))

	for iy: int in range(ny):
		for ix: int in range(nx):
			var i00: int = iy * cols + ix
			var i10: int = i00 + 1
			var i01: int = i00 + cols
			var i11: int = i01 + 1
			# CCW winding facing +Z
			st.set_normal(Vector3(0.0, 0.0, 1.0))
			st.set_tangent(Plane(1.0, 0.0, 0.0, 1.0))
			st.set_uv(uvs[i00]); st.add_vertex(verts[i00])
			st.set_uv(uvs[i10]); st.add_vertex(verts[i10])
			st.set_uv(uvs[i11]); st.add_vertex(verts[i11])

			st.set_uv(uvs[i00]); st.add_vertex(verts[i00])
			st.set_uv(uvs[i11]); st.add_vertex(verts[i11])
			st.set_uv(uvs[i01]); st.add_vertex(verts[i01])
	return st.commit()


class _ABK4BannerArtworkDrawer extends Control:
	var _font: Font = null
	var _top_en: String = ""
	var _main_cyr: String = ""

	func _init(p_font: Font, p_top_en: String, p_main_cyr: String) -> void:
		_font = p_font
		_top_en = p_top_en
		_main_cyr = p_main_cyr
		size = Vector2(512.0, 1536.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var gold: Color = Color("#f4c552")
		var gold_dim: Color = Color("#c89834")
		var shadow_col: Color = Color(0.18, 0.03, 0.02, 0.85)
		var w: float = size.x
		var h: float = size.y

		# Top brass binding header & double side border stripes
		draw_rect(Rect2(0.0, 14.0, w, 24.0), gold)
		draw_rect(Rect2(18.0, 18.0, 10.0, h - 70.0), gold)
		draw_rect(Rect2(w - 28.0, 18.0, 10.0, h - 70.0), gold)
		draw_rect(Rect2(36.0, 42.0, 3.0, h - 102.0), gold_dim)
		draw_rect(Rect2(w - 39.0, 42.0, 3.0, h - 102.0), gold_dim)

		# Bottom chevron swallowtail gold hem (v = 0.964..1.0 maps right along V-cut edge!)
		draw_rect(Rect2(0.0, h - 54.0, w, 54.0), gold)
		draw_rect(Rect2(36.0, h - 68.0, w - 72.0, 5.0), gold_dim)

		# Centered Soviet 5-pointed gold star above slogan
		var cx: float = w * 0.5
		var sy: float = 470.0
		var star_pts: PackedVector2Array = PackedVector2Array()
		for i: int in range(10):
			var ang: float = -PI * 0.5 + float(i) * (TAU / 10.0)
			var rad: float = 64.0 if (i % 2 == 0) else 26.0
			star_pts.append(Vector2(cx + cos(ang) * rad, sy + sin(ang) * rad))
		draw_colored_polygon(star_pts, gold)
		draw_arc(Vector2(cx, sy), 76.0, 0.0, TAU, 32, gold_dim, 4.0)

		# Rule bars framing central propaganda typography
		draw_rect(Rect2(64.0, 585.0, w - 128.0, 6.0), gold)
		draw_rect(Rect2(64.0, 865.0, w - 128.0, 6.0), gold)

		# Decorative diamond crest on lower tail panel
		for dy: float in [245.0, 1095.0]:
			var d_pts: PackedVector2Array = PackedVector2Array([
				Vector2(cx, dy - 42.0),
				Vector2(cx + 34.0, dy),
				Vector2(cx, dy + 42.0),
				Vector2(cx - 34.0, dy),
			])
			draw_colored_polygon(d_pts, gold_dim)

		if _font == null:
			return
		var text_w: float = w - 96.0
		draw_string(_font, Vector2(51.0, 693.0), _top_en, HORIZONTAL_ALIGNMENT_CENTER, text_w, 46, shadow_col)
		draw_string(_font, Vector2(48.0, 690.0), _top_en, HORIZONTAL_ALIGNMENT_CENTER, text_w, 46, gold)
		draw_string(_font, Vector2(51.0, 793.0), _main_cyr, HORIZONTAL_ALIGNMENT_CENTER, text_w, 54, shadow_col)
		draw_string(_font, Vector2(48.0, 790.0), _main_cyr, HORIZONTAL_ALIGNMENT_CENTER, text_w, 54, gold)


func _add_vertical_propaganda_banner(parent: Node3D, b_name: String, pos: Vector3, top_en: String, main_cyr: String) -> void:
	var broot: Node3D = Node3D.new()
	broot.name = b_name
	broot.position = pos
	broot.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	parent.add_child(broot)

	_add_box(broot, "StandoffTop", Vector3(1.30, 0.10, 0.36), Vector3(0.0, 2.58, -0.14), _mat_forged_steel, Vector3.ZERO, false)
	_add_box(broot, "StandoffBot", Vector3(1.30, 0.10, 0.36), Vector3(0.0, -2.58, -0.14), _mat_forged_steel, Vector3.ZERO, false)
	_add_box(broot, "GoldBorderTop", Vector3(1.24, 0.12, 0.08), Vector3(0.0, 2.52, 0.02), _mat_brass, Vector3.ZERO, false)
	_add_box(broot, "GoldBorderBot", Vector3(1.24, 0.12, 0.08), Vector3(0.0, -2.52, 0.02), _mat_brass, Vector3.ZERO, false)
	_add_box(broot, "CrimsonCloth", Vector3(1.12, 4.92, 0.06), Vector3(0.0, 0.0, 0.01), _mat_banner_cloth, Vector3.ZERO, false)
	for py_star: float in [1.95, -1.95]:
		_add_box(broot, "GoldStarDiamond_%d" % int(py_star * 10.0), Vector3(0.32, 0.32, 0.08), Vector3(0.0, py_star, 0.03), _mat_brass, Vector3(0.0, 0.0, 45.0), false)

	var l_main: Label3D = Label3D.new()
	l_main.name = "BacklitBannerCyr"
	l_main.text = "%s\n%s" % [top_en, main_cyr]
	l_main.font = _get_cyr_font()
	l_main.font_size = 38
	l_main.pixel_size = 0.0044
	l_main.modulate = Color("#ffd56b")
	l_main.outline_size = 4
	l_main.outline_modulate = Color("#240807")
	l_main.position = Vector3(0.0, 0.0, 0.060)
	broot.add_child(l_main)


func _make_soviet_mosaic_texture() -> ImageTexture:
	var w: int = 512
	var h: int = 256
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var cx: float = float(w) * 0.5
	var cy: float = float(h) * 0.50

	var col_navy: Color = Color("#12263d")
	var col_cobalt: Color = Color("#1e466e")
	var col_crimson: Color = Color("#a8221b")
	var col_orange: Color = Color("#d16821")
	var col_gold: Color = Color("#e3ae38")
	var col_cream: Color = Color("#dfd3b0")

	for py: int in range(h):
		var dy: float = (float(py) - cy) / (float(h) * 0.5)
		for px: int in range(w):
			var dx: float = (float(px) - cx) / (float(w) * 0.5)
			var r: float = sqrt(dx * dx * 2.4 + dy * dy)
			var ang: float = atan2(dy, dx)

			# Constructivist radial sunburst rays + sky bands + energy wave base
			var ray_idx: int = int(floor((ang + PI) / (TAU / 18.0)))
			var bg: Color = col_navy if (py < h / 2) else col_cobalt
			if (ray_idx % 2 == 0) and r < 1.35:
				bg = col_crimson if (ray_idx % 4 == 0) else col_orange
			if absf(dy) > 0.72:
				bg = col_crimson if (int(absf(dx) * 8.0) % 2 == 0) else col_gold

			# Three tilted golden Peaceful Atom orbital rings
			var on_orbit: bool = false
			for rot_a: float in [0.0, 1.047, -1.047]:
				var ox: float = dx * cos(rot_a) - dy * sin(rot_a)
				var oy: float = dx * sin(rot_a) + dy * cos(rot_a)
				var ell: float = sqrt((ox * 1.45) * (ox * 1.45) + (oy * 3.6) * (oy * 3.6))
				if absf(ell - 0.88) < 0.045:
					on_orbit = true
			if on_orbit:
				bg = col_gold

			# Golden Constructivist lightning zigzags flanking the atom
			if absf(dx) > 0.42 and absf(dx) < 0.88:
				var wave_y: float = sin(absf(dx) * 18.0) * 0.22
				if absf(dy - wave_y) < 0.045 or absf(dy + wave_y) < 0.045:
					bg = col_cream

			# Central bright 5-pointed Soviet crimson & gold star
			var star_r: float = sqrt((dx * 2.0) * (dx * 2.0) + dy * dy)
			var star_ang: float = atan2(dy, dx * 2.0)
			var star_lobe: float = 0.22 + 0.14 * cos(star_ang * 5.0 - PI * 0.5)
			if star_r < star_lobe:
				bg = col_crimson
				if star_r > star_lobe - 0.035:
					bg = col_gold
			if star_r < 0.075:
				bg = col_gold

			# Outer cream & crimson mosaic border frame
			if px < 10 or px >= w - 10 or py < 10 or py >= h - 10:
				bg = col_crimson
			if px < 5 or px >= w - 5 or py < 5 or py >= h - 5:
				bg = col_gold

			img.set_pixel(px, py, bg)
	return ImageTexture.create_from_image(img)


func _build_courtyard_sodium_lighting() -> void:
	var l_root: Node3D = Node3D.new()
	l_root.name = "CourtyardSodiumFloodlights"
	add_child(l_root)

	var pole_specs: Array[Dictionary] = [
		{"pos": Vector3(-34.0, GRADE_Y, -46.8), "yaw": 180.0, "shadow": true},
		{"pos": Vector3(-34.0, GRADE_Y, -33.2), "yaw": 0.0, "shadow": true},
		{"pos": Vector3(-72.0, GRADE_Y, -46.8), "yaw": 180.0, "shadow": false},
		{"pos": Vector3(-72.0, GRADE_Y, -33.2), "yaw": 0.0, "shadow": false},
		{"pos": Vector3(-118.0, GRADE_Y, -46.8), "yaw": 180.0, "shadow": false},
		{"pos": Vector3(-118.0, GRADE_Y, -33.2), "yaw": 0.0, "shadow": false},
		{"pos": Vector3(-162.0, GRADE_Y, -46.8), "yaw": 180.0, "shadow": false},
		{"pos": Vector3(-162.0, GRADE_Y, -33.2), "yaw": 0.0, "shadow": false},
		{"pos": Vector3(-22.5, GRADE_Y, -82.0), "yaw": -90.0, "shadow": false},
		{"pos": Vector3(-24.0, GRADE_Y, 6.0), "yaw": -90.0, "shadow": false},
		{"pos": Vector3(38.0, GRADE_Y, -64.0), "yaw": -125.0, "shadow": false},
		{"pos": Vector3(38.0, GRADE_Y, -10.0), "yaw": -65.0, "shadow": false},
	]

	var sodium_cone_mesh: ArrayMesh = _build_beam_frustum_mesh(0.55, 6.8, 12.2, 20)
	var mast_transforms: Array[Transform3D] = []
	for pi: int in range(pole_specs.size()):
		var ps: Dictionary = pole_specs[pi]
		var ppos: Vector3 = ps["pos"] as Vector3
		var pyaw: float = float(ps["yaw"])
		var xf: Transform3D = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(pyaw), 0.0)), ppos)
		mast_transforms.append(xf)

		var spot: SpotLight3D = SpotLight3D.new()
		spot.name = "SodiumFloodSpot_%d" % pi
		spot.position = ppos + xf.basis * Vector3(0.0, 12.85, -1.05)
		spot.rotation_degrees = Vector3(-72.0, pyaw, 0.0)
		spot.light_color = Color("#ff9e3b")
		spot.light_energy = 32.0
		spot.light_volumetric_fog_energy = 2.2
		spot.spot_range = 44.0
		spot.spot_angle = 66.0
		spot.spot_attenuation = 1.10
		spot.shadow_enabled = bool(ps["shadow"])
		spot.distance_fade_enabled = true
		spot.distance_fade_begin = 215.0
		spot.distance_fade_shadow = 140.0
		spot.distance_fade_length = 38.0
		l_root.add_child(spot)
		_facility_lights.append({"light": spot, "base": 32.0, "yard_breaker": true})

		var sc_mi: MeshInstance3D = MeshInstance3D.new()
		sc_mi.name = "SodiumFloodCone_%d" % pi
		sc_mi.mesh = sodium_cone_mesh
		sc_mi.material_override = _mat_sodium_cone
		sc_mi.position = spot.position
		sc_mi.rotation_degrees = spot.rotation_degrees
		sc_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l_root.add_child(sc_mi)
		_yard_cone_meshes.append(sc_mi)

		_add_box_proxy("YardPoleProxy_%d" % pi, Vector3(1.25, 13.5, 1.25), ppos + Vector3(0.0, 6.75, 0.0))

	_spawn_chunked_glb_multimesh(
		l_root,
		"CourtyardFloodlightMasts",
		PATH_FLOOD_MAST_GLB,
		mast_transforms,
		{
			"concrete_dark": _mat_concrete_dark,
			"forged_steel": _mat_forged_steel,
			"rusted_iron": _mat_rusted_iron,
			"brass": _mat_brass,
			"lamp_lens": _mat_sodium_bulb,
		},
		380.0
	)


func _build_courtyard_landmarks_m2() -> void:
	var m2_root: Node3D = Node3D.new()
	m2_root.name = "CourtyardLandmarksM2"
	add_child(m2_root)

	var slot_map: Dictionary = {
		"concrete_wall": _mat_precast,
		"concrete_dark": _mat_concrete_dark,
		"forged_steel": _mat_forged_steel,
		"rusted_iron": _mat_rusted_iron,
		"foil_duct": _mat_foil_duct,
		"enamel_olive": _mat_enamel_olive,
		"hazard_yellow": _mat_chevron,
		"alarm_red": _mat_stack_red,
		"brass": _mat_brass,
		"plaque_pad": _mat_plaque,
		"lamp_lens": _mat_sodium_bulb,
		"beacon_red": _mat_beacon_red,
	}

	# 1. Monumental Peaceful Atom Stele on North Plaza Island (-48.0, GRADE_Y, -53.0)
	var stele_pos: Vector3 = Vector3(-48.0, GRADE_Y, -53.0)
	if ResourceLoader.exists(PATH_STELE_GLB):
		var st_sc: PackedScene = load(PATH_STELE_GLB) as PackedScene
		if st_sc != null:
			var st_inst: Node3D = st_sc.instantiate() as Node3D
			st_inst.name = "PeacefulAtomStele"
			st_inst.position = stele_pos
			st_inst.rotation_degrees = Vector3(0.0, 125.0, 0.0)
			m2_root.add_child(st_inst)
			_apply_slot_materials(st_inst, slot_map)

			_add_plaque(
				st_inst, "SteleMonumentPlaque",
				Vector3(-1.14, 2.15, 0.0), Vector3(0.0, -90.0, 0.0),
				1.56, 1.04,
				"MIRNYJ ATOM\nSECTOR 84",
				"МИРНЫЙ АТОМ — НА СЛУЖБУ КОММУНИЗМУ!\nАЭС №4 ИМ. В.И. ЛЕНИНА • 1984",
				Color("#ffb000"), true
			)

			for ux: float in [-2.8, 2.8]:
				var u_spot: SpotLight3D = SpotLight3D.new()
				u_spot.name = "SteleUplight_%d" % int(ux)
				u_spot.position = Vector3(-2.6, 1.15, ux * 0.65)
				u_spot.rotation_degrees = Vector3(48.0, -90.0, 0.0)
				u_spot.light_color = Color("#ffb86c")
				u_spot.light_energy = 14.0
				u_spot.spot_range = 16.0
				u_spot.spot_angle = 52.0
				u_spot.shadow_enabled = false
				st_inst.add_child(u_spot)
				_facility_lights.append({"light": u_spot, "base": 14.0, "yard_breaker": true})

	_add_box_proxy("StelePlinthProxy", Vector3(6.20, 1.40, 6.20), stele_pos + Vector3(0.0, 0.70, 0.0))
	_add_box_proxy("StelePylonProxy", Vector3(2.40, 9.50, 4.20), stele_pos + Vector3(0.0, 4.75, 0.0), Vector3(0.0, 125.0, 0.0))

	# 2. Live Electronic Radiation Dosimetry Billboard on South Plaza Island (-48.0, GRADE_Y, -27.0)
	var bill_pos: Vector3 = Vector3(-48.0, GRADE_Y, -27.0)
	if ResourceLoader.exists(PATH_BILLBOARD_GLB):
		var bb_sc: PackedScene = load(PATH_BILLBOARD_GLB) as PackedScene
		if bb_sc != null:
			var bb_inst: Node3D = bb_sc.instantiate() as Node3D
			bb_inst.name = "SovietDosimetryBillboard"
			bb_inst.position = bill_pos
			bb_inst.rotation_degrees = Vector3(0.0, -130.0, 0.0)
			m2_root.add_child(bb_inst)
			_apply_slot_materials(bb_inst, slot_map)

			_add_plaque(
				bb_inst, "BillboardHeaderPlaque",
				Vector3(-0.32, 6.26, 0.0), Vector3(0.0, -90.0, 0.0),
				4.80, 0.50,
				"RADIATION MONITOR  //  PLANT NO. 4",
				"РАДИАЦИОННЫЙ ФОН В НОРМЕ — СЛАВА ТРУДУ!",
				Color("#ffb000"), true
			)

			_dos_viewport = SubViewport.new()
			_dos_viewport.name = "DosimetryBillboardViewport"
			_dos_viewport.size = Vector2i(512, 256)
			_dos_viewport.disable_3d = true
			_dos_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
			_dos_viewport.transparent_bg = false
			bb_inst.add_child(_dos_viewport)

			var vfont: Font = load(PATH_FONT_VT323) as Font if ResourceLoader.exists(PATH_FONT_VT323) else _get_cyr_font()
			var cfont: Font = load(PATH_FONT_COURIER) as Font if ResourceLoader.exists(PATH_FONT_COURIER) else _get_cyr_font()
			_dos_drawer = _DosimetryBillboardDrawer.new(vfont, cfont)
			_dos_drawer.name = "DosimetryBillboardDrawer"
			_dos_viewport.add_child(_dos_drawer)

			_dos_screen_mat = StandardMaterial3D.new()
			_dos_screen_mat.resource_name = "DosimetryBillboardScreenMat"
			_dos_screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_dos_screen_mat.albedo_color = Color.WHITE
			_dos_screen_mat.albedo_texture = _dos_viewport.get_texture()
			_dos_screen_mat.emission_enabled = true
			_dos_screen_mat.emission = Color.WHITE
			_dos_screen_mat.emission_texture = _dos_viewport.get_texture()
			_dos_screen_mat.emission_energy_multiplier = 1.25
			_dos_screen_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			_owned_materials.append(_dos_screen_mat)

			var bq: QuadMesh = QuadMesh.new()
			bq.size = Vector2(4.56, 2.16)
			var bq_mi: MeshInstance3D = MeshInstance3D.new()
			bq_mi.name = "DosimetryScreenQuad"
			bq_mi.mesh = bq
			bq_mi.material_override = _dos_screen_mat
			bq_mi.position = Vector3(-0.04, 4.55, 0.0)
			bq_mi.rotation_degrees = Vector3(0.0, -90.0, 0.0)
			bb_inst.add_child(bq_mi)

			# Top Twin Caged Crimson Strobe Lights
			_mat_dos_strobe = _make_emissive_std("BillboardStrobeMat", Color("#ff2a2a"), Color("#ff2a2a"), 0.35)
			var stm: SphereMesh = SphereMesh.new()
			stm.radius = 0.115
			stm.height = 0.19
			for sz_s: float in [-2.35, 2.35]:
				var smi: MeshInstance3D = MeshInstance3D.new()
				smi.name = "BillboardStrobeOrb_%d" % int(sz_s * 10.0)
				smi.mesh = stm
				smi.material_override = _mat_dos_strobe
				smi.position = Vector3(0.0, 6.98, sz_s)
				bb_inst.add_child(smi)

				var olt: OmniLight3D = OmniLight3D.new()
				olt.name = "BillboardStrobeLight_%d" % int(sz_s * 10.0)
				olt.position = Vector3(-0.18, 7.05, sz_s)
				olt.light_color = Color("#ff2a2a")
				olt.light_energy = 0.25
				olt.omni_range = 20.0
				olt.shadow_enabled = false
				bb_inst.add_child(olt)
				_dos_strobe_lights.append(olt)

			var scr_wash: SpotLight3D = SpotLight3D.new()
			scr_wash.name = "BillboardHoodWashSpot"
			scr_wash.position = Vector3(-0.90, 5.82, 0.0)
			scr_wash.rotation_degrees = Vector3(-56.0, 90.0, 0.0)
			scr_wash.light_color = Color("#ffcf87")
			scr_wash.light_energy = 10.0
			scr_wash.spot_range = 10.0
			scr_wash.spot_angle = 65.0
			scr_wash.shadow_enabled = false
			bb_inst.add_child(scr_wash)
			_facility_lights.append({"light": scr_wash, "base": 10.0, "yard_breaker": true})

			_refresh_dosimetry_billboard()

	_add_box_proxy("BillboardPierProxy_L", Vector3(1.50, 6.80, 1.40), bill_pos + Vector3(-1.55, 3.40, 1.80))
	_add_box_proxy("BillboardPierProxy_R", Vector3(1.50, 6.80, 1.40), bill_pos + Vector3(1.55, 3.40, -1.80))

	# 3. Parked Idling 1984 ZIL-131 6x6 Shift Truck (-68.0, GRADE_Y, -22.5)
	var truck_pos: Vector3 = Vector3(-68.0, GRADE_Y, -22.5)
	if ResourceLoader.exists(PATH_ZIL131_GLB):
		var tr_sc: PackedScene = load(PATH_ZIL131_GLB) as PackedScene
		if tr_sc != null:
			var tr_inst: Node3D = tr_sc.instantiate() as Node3D
			tr_inst.name = "ZIL131ShiftTruck"
			tr_inst.position = truck_pos
			tr_inst.rotation_degrees = Vector3(0.0, 22.0, 0.0)
			m2_root.add_child(tr_inst)
			_apply_slot_materials(tr_inst, {
				"forged_steel": _mat_forged_steel,
				"rusted_iron": _mat_rusted_iron,
				"brass": _mat_brass,
				"hazard_yellow": _mat_chevron,
				"glass_window": _mat_glass_window,
				"lamp_lens": _mat_lamp_lens,
				"beacon_red": _mat_beacon_red,
			})

			var hl_cone_mesh: ArrayMesh = _build_beam_frustum_mesh(0.16, 2.5, 16.5, 18)
			for hz: float in [-0.88, 0.88]:
				var hl: SpotLight3D = SpotLight3D.new()
				hl.name = "TruckHeadlight_%d" % int(hz * 100.0)
				hl.position = Vector3(3.32, 1.26, hz)
				hl.rotation_degrees = Vector3(-6.0, -90.0, 0.0)
				hl.light_color = Color("#ffd58a")
				hl.light_energy = 18.0
				hl.light_volumetric_fog_energy = 2.2
				hl.spot_range = 36.0
				hl.spot_angle = 38.0
				hl.spot_attenuation = 1.15
				hl.shadow_enabled = false
				tr_inst.add_child(hl)
				var hlc: MeshInstance3D = MeshInstance3D.new()
				hlc.name = "TruckHeadlightCone_%d" % int(hz * 100.0)
				hlc.mesh = hl_cone_mesh
				hlc.material_override = _mat_headlight_cone
				hlc.position = hl.position
				hlc.rotation_degrees = hl.rotation_degrees
				hlc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				tr_inst.add_child(hlc)
				_truck_cone_meshes.append(hlc)

			var tail_glow: OmniLight3D = OmniLight3D.new()
			tail_glow.name = "TruckTailGlow"
			tail_glow.position = Vector3(-3.45, 0.85, 0.0)
			tail_glow.light_color = Color("#ff2a2a")
			tail_glow.light_energy = 1.4
			tail_glow.omni_range = 4.5
			tail_glow.shadow_enabled = false
			tr_inst.add_child(tail_glow)

			# Subtle idling diesel exhaust plume (GPUParticles3D)
			if DisplayServer.get_name() != "headless":
				_truck_exhaust = GPUParticles3D.new()
				_truck_exhaust.name = "TruckExhaustMist"
				_truck_exhaust.position = Vector3(-1.42, 0.48, -1.04)
				_truck_exhaust.amount = 20
				_truck_exhaust.lifetime = 2.2
				_truck_exhaust.explosiveness = 0.0
				var pmat: ParticleProcessMaterial = ParticleProcessMaterial.new()
				pmat.direction = Vector3(-0.7, 0.5, -0.5)
				pmat.spread = 22.0
				pmat.initial_velocity_min = 0.6
				pmat.initial_velocity_max = 1.2
				pmat.gravity = Vector3(0.0, 0.55, 0.0)
				pmat.scale_min = 0.28
				pmat.scale_max = 0.72
				pmat.color = Color(0.56, 0.60, 0.64, 0.24)
				_truck_exhaust.process_material = pmat
				var ex_mesh: SphereMesh = SphereMesh.new()
				ex_mesh.radius = 0.25
				ex_mesh.height = 0.50
				var ex_mat: StandardMaterial3D = StandardMaterial3D.new()
				ex_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				ex_mat.albedo_color = Color(0.62, 0.66, 0.70, 0.22)
				ex_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				ex_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
				ex_mesh.material = ex_mat
				_owned_materials.append(ex_mat)
				_truck_exhaust.draw_pass_1 = ex_mesh
				tr_inst.add_child(_truck_exhaust)

	_add_box_proxy("ZIL131TruckProxy", Vector3(7.00, 2.85, 2.45), truck_pos + Vector3(0.0, 1.42, 0.0), Vector3(0.0, 22.0, 0.0))

	var truck_apron_spot: SpotLight3D = SpotLight3D.new()
	truck_apron_spot.name = "TruckApronOverheadFill"
	truck_apron_spot.light_color = Color("#ffcf87")
	truck_apron_spot.light_energy = 24.0
	truck_apron_spot.spot_range = 24.0
	truck_apron_spot.spot_angle = 52.0
	truck_apron_spot.spot_attenuation = 1.15
	truck_apron_spot.shadow_enabled = false
	m2_root.add_child(truck_apron_spot)
	truck_apron_spot.look_at_from_position(Vector3(-62.0, GRADE_Y + 9.0, -26.0), truck_pos + Vector3(0.0, 1.4, 0.0), Vector3.UP)
	_facility_lights.append({"light": truck_apron_spot, "base": 24.0, "yard_breaker": true})

	# 4. Twin Overhead Insulated Steam Pipe Bridges across North Service Road (-30.0, -68.0) and (-30.0, -90.0)
	if ResourceLoader.exists(PATH_PIPE_BRIDGE_GLB):
		var br_sc: PackedScene = load(PATH_PIPE_BRIDGE_GLB) as PackedScene
		if br_sc != null:
			for bi: int in range(2):
				var bz: float = -68.0 if bi == 0 else -90.0
				var br_pos: Vector3 = Vector3(-30.0, GRADE_Y, bz)
				var br_inst: Node3D = br_sc.instantiate() as Node3D
				br_inst.name = "SteamPipeBridge_%d" % bi
				br_inst.position = br_pos
				m2_root.add_child(br_inst)
				_apply_slot_materials(br_inst, slot_map)
				var br_spot: SpotLight3D = SpotLight3D.new()
				br_spot.name = "SteamBridgeDownlight_%d" % bi
				br_spot.position = br_pos + Vector3(0.0, 5.85, 0.0)
				br_spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
				br_spot.light_color = Color("#ff9e3b")
				br_spot.light_energy = 14.0
				br_spot.light_volumetric_fog_energy = 1.8
				br_spot.spot_range = 22.0
				br_spot.spot_angle = 72.0
				br_spot.spot_attenuation = 1.15
				br_spot.shadow_enabled = false
				m2_root.add_child(br_spot)
				_facility_lights.append({"light": br_spot, "base": 14.0, "yard_breaker": true})
				_add_box_proxy("SteamBridgePierW_%d" % bi, Vector3(1.60, 6.20, 2.45), br_pos + Vector3(-8.60, 3.10, 0.0))
				_add_box_proxy("SteamBridgePierE_%d" % bi, Vector3(1.60, 6.20, 2.45), br_pos + Vector3(8.60, 3.10, 0.0))
				_add_box_proxy("SteamBridgeSpan_%d" % bi, Vector3(19.60, 2.40, 2.45), br_pos + Vector3(0.0, 6.80, 0.0))


func _refresh_dosimetry_billboard() -> void:
	if _dos_drawer != null and _dos_drawer.has_method("update_state"):
		var alarm_test: bool = is_instance_valid(_kpp_gatehouse) and _kpp_gatehouse.is_alarm_test_active()
		var is_alert: bool = _last_is_redline or alarm_test
		_dos_drawer.call("update_state", is_alert, _dos_glitch_phase, _last_facility_mw)
		if is_instance_valid(_dos_viewport) and visible:
			_dos_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


class _DosimetryBillboardDrawer extends Control:
	var _vfont: Font = null
	var _cfont: Font = null
	var _is_alert: bool = false
	var _phase: int = 0
	var _mw: float = 40.0

	func _init(p_vfont: Font, p_cfont: Font) -> void:
		_vfont = p_vfont
		_cfont = p_cfont
		size = Vector2(512.0, 256.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func update_state(is_alert: bool, phase: int, mw: float) -> void:
		_is_alert = is_alert
		_phase = phase
		_mw = mw
		queue_redraw()

	func _draw() -> void:
		var sz: Vector2 = size
		var flip: bool = (_phase % 2) == 0
		var bg_col: Color = Color("#180404") if (_is_alert and flip) else Color("#051409")
		var border_col: Color = Color("#ff2a2a") if _is_alert else Color("#1d6e35")
		draw_rect(Rect2(Vector2.ZERO, sz), bg_col)
		draw_rect(Rect2(Vector2(6.0, 6.0), sz - Vector2(12.0, 12.0)), border_col, false, 3.0)
		for sy: int in range(8, int(sz.y) - 8, 4):
			draw_line(Vector2(8.0, float(sy)), Vector2(sz.x - 8.0, float(sy)), Color(0.0, 0.0, 0.0, 0.24), 1.0)
		if _vfont == null or _cfont == null:
			return
		var w: float = sz.x - 24.0
		if _is_alert:
			draw_string(_cfont, Vector2(12.0, 38.0), "[!] MINATOM-84 // SENSOR FAULT [!]", HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color("#ff2a2a") if flip else Color("#ffb000"))
			draw_string(_vfont, Vector2(12.0, 128.0), "3.6 R/h" if flip else ">3.6 R/h!", HORIZONTAL_ALIGNMENT_CENTER, w, 78, Color("#ff2a2a") if flip else Color("#ffb000"))
			draw_string(_vfont, Vector2(12.0, 182.0), "NOT GREAT, NOT TERRIBLE" if flip else "MELTDOWN IS PROPAGANDA!", HORIZONTAL_ALIGNMENT_CENTER, w, 28, Color("#ffb000"))
			draw_line(Vector2(20.0, 204.0), Vector2(sz.x - 20.0, 204.0), Color("#ff2a2a"), 2.0)
			draw_string(_cfont, Vector2(12.0, 232.0), "EVACUATION DENIED // %.0f MW" % _mw, HORIZONTAL_ALIGNMENT_CENTER, w, 14, Color("#e6dec3"))
		else:
			var dot: String = "." if flip else " "
			draw_string(_cfont, Vector2(12.0, 38.0), "MINATOM-84 // SECTOR 84 DOSIMETRY", HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color("#ffb000"))
			draw_string(_vfont, Vector2(12.0, 128.0), "0.14 uSv/h%s" % dot, HORIZONTAL_ALIGNMENT_CENTER, w, 68, Color("#33ff66"))
			draw_string(_vfont, Vector2(12.0, 182.0), "[NORMAL] FIVE-YEAR PLAN ON SCHEDULE", HORIZONTAL_ALIGNMENT_CENTER, w, 24, Color("#33ff66"))
			draw_line(Vector2(20.0, 204.0), Vector2(sz.x - 20.0, 204.0), Color("#1d6e35"), 2.0)
			draw_string(_cfont, Vector2(12.0, 232.0), "SAFE FOR COMMUNISM // LOAD: %.0f MW" % _mw, HORIZONTAL_ALIGNMENT_CENTER, w, 14, Color("#e6dec3"))


func _build_cooling_towers_and_switchyard_m3() -> void:
	var m3_root: Node3D = Node3D.new()
	m3_root.name = "CoolingTowersAndSwitchyardM3"
	add_child(m3_root)

	_mat_basin_water = _make_std("CoolingBasinWater", Color("#0a1920"), 0.35, 0.14)
	var m3_slots: Dictionary = {
		"concrete_wall": _mat_monolith,
		"concrete_dark": _mat_monolith_dark,
		"forged_steel": _mat_forged_steel,
		"rusted_iron": _mat_rusted_iron,
		"foil_duct": _mat_foil_duct,
		"enamel_olive": _mat_enamel_olive,
		"porcelain_white": _mat_porcelain,
		"hazard_yellow": _mat_chevron,
		"alarm_red": _mat_stack_red,
		"boom_white": _mat_stack_white,
		"brass": _mat_brass,
		"plaque_pad": _mat_plaque,
		"basin_water": _mat_basin_water,
		"beacon_red": _mat_beacon_red,
	}

	# 1. Twin 90 m Hyperbolic RBMK Cooling Towers on East Yard (76, 4.4, -102) & (76, 4.4, -22)
	if ResourceLoader.exists(PATH_COOLING_TOWER_GLB):
		var ct_sc: PackedScene = load(PATH_COOLING_TOWER_GLB) as PackedScene
		if ct_sc != null:
			for ti: int in range(2):
				var tpos: Vector3 = Vector3(76.0, GRADE_Y, -102.0 if ti == 0 else -22.0)
				var tinst: Node3D = ct_sc.instantiate() as Node3D
				tinst.name = "CoolingTower90m_%d" % (ti + 1)
				tinst.position = tpos
				m3_root.add_child(tinst)
				_apply_slot_materials(tinst, m3_slots)

				_add_plaque(
					tinst, "TowerWestPlaque_%d" % (ti + 1),
					Vector3(-30.22, 1.40, 0.0), Vector3(0.0, -90.0, 0.0),
					2.28, 1.12,
					"COOLING TOWER NO. %d  •  UNIT 4" % (ti + 1),
					"ГРАДИРНЯ №%d  •  ОХЛАЖДЕНИЕ РЕАКТОРА РБМК-1000" % (ti + 1),
					Color("#ffb000"), true
				)

				# Warm basin glow shining between V-strut legs + wide moonlit silhouette fill
				var basin_lt: OmniLight3D = OmniLight3D.new()
				basin_lt.name = "TowerBasinMistLight_%d" % (ti + 1)
				basin_lt.position = Vector3(0.0, 5.20, 0.0)
				basin_lt.light_color = Color("#ff9e3b")
				basin_lt.light_energy = 26.0
				basin_lt.omni_range = 48.0
				basin_lt.light_volumetric_fog_energy = 1.8
				basin_lt.shadow_enabled = false
				tinst.add_child(basin_lt)
				_facility_lights.append({"light": basin_lt, "base": 26.0})

				var shell_fill: SpotLight3D = SpotLight3D.new()
				shell_fill.name = "TowerShellFill_%d" % (ti + 1)
				shell_fill.light_color = Color("#7ca8cf")
				shell_fill.light_energy = 52.0
				shell_fill.light_volumetric_fog_energy = 0.25
				shell_fill.spot_range = 88.0
				shell_fill.spot_angle = 72.0
				shell_fill.spot_attenuation = 0.85
				shell_fill.shadow_enabled = false
				m3_root.add_child(shell_fill)
				shell_fill.look_at_from_position(Vector3(36.0, 18.0, tpos.z + 18.0), tpos + Vector3(-14.0, 14.0, 0.0), Vector3.UP)
				_facility_lights.append({"light": shell_fill, "base": 52.0})

				# Upward moonlit/sodium plume backlight inside upper throat (lights rising GPUParticles3D steam!)
				var plume_spot: SpotLight3D = SpotLight3D.new()
				plume_spot.name = "TowerPlumeBacklight_%d" % (ti + 1)
				plume_spot.position = Vector3(0.0, 82.0, 0.0)
				plume_spot.rotation_degrees = Vector3(90.0, 0.0, 0.0)
				plume_spot.light_color = Color("#b8d4f0")
				plume_spot.light_energy = 32.0
				plume_spot.spot_range = 105.0
				plume_spot.spot_angle = 74.0
				plume_spot.shadow_enabled = false
				tinst.add_child(plume_spot)
				_facility_lights.append({"light": plume_spot, "base": 32.0})

				# 4 Top Crimson Aviation Obstruction Beacons (wired to redline klaxon!)
				for bi: int in range(4):
					var bang: float = float(bi) * PI * 0.5
					var blt: OmniLight3D = OmniLight3D.new()
					blt.name = "TowerCrownBeacon_%d_%d" % [ti + 1, bi]
					blt.position = Vector3(cos(bang) * 18.4, 92.0, sin(bang) * 18.4)
					blt.light_color = Color("#ff2a2a")
					blt.light_energy = 6.5
					blt.omni_range = 28.0
					blt.shadow_enabled = false
					tinst.add_child(blt)
					_beacon_lights.append({"light": blt, "base": 6.5})

				_add_cyl_proxy("CoolingTowerProxy_%d" % (ti + 1), 28.5, 90.0, tpos + Vector3(0.0, 45.0, 0.0))

	# 2. Walkable 330 kV Outdoor Switchyard (ORU-330 kV) centered at (-116.0, GRADE_Y, -108.0)
	var sy_center: Vector3 = Vector3(-116.0, GRADE_Y, -108.0)
	var mat_gravel: StandardMaterial3D = _make_std("SwitchyardGravelMat", Color("#17191a"), 0.06, 0.94)
	_add_box(m3_root, "SwitchyardGravelPad", Vector3(66.0, 0.14, 48.0), sy_center + Vector3(0.0, 0.05, 0.0), mat_gravel)
	_add_box_proxy("SwitchyardPadProxy", Vector3(66.0, 0.24, 48.0), sy_center)

	# Switchyard Security Perimeter Fence (leaving 8.0m open East walkable gate at X=-83, Z=-108)
	var fence_posts: Array[Transform3D] = []
	var x_min_f: float = -149.0
	var x_max_f: float = -83.0
	var z_min_f: float = -132.0
	var z_max_f: float = -84.0
	for fx_i: int in range(12):
		var fx_p: float = lerpf(x_min_f, x_max_f, float(fx_i) / 11.0)
		fence_posts.append(Transform3D(Basis.IDENTITY, Vector3(fx_p, GRADE_Y + 1.30, z_min_f)))
		fence_posts.append(Transform3D(Basis.IDENTITY, Vector3(fx_p, GRADE_Y + 1.30, z_max_f)))
	for fz_i: int in range(9):
		var fz_p: float = lerpf(z_min_f, z_max_f, float(fz_i) / 8.0)
		fence_posts.append(Transform3D(Basis.IDENTITY, Vector3(x_min_f, GRADE_Y + 1.30, fz_p)))
		if absf(fz_p - (-108.0)) > 4.2:
			fence_posts.append(Transform3D(Basis.IDENTITY, Vector3(x_max_f, GRADE_Y + 1.30, fz_p)))
	var post_m: BoxMesh = BoxMesh.new()
	post_m.size = Vector3(0.14, 2.60, 0.14)
	_spawn_multimesh_transforms(m3_root, "SwitchyardFencePosts", post_m, _mat_forged_steel, fence_posts, Vector3.ZERO, false)

	_add_box(m3_root, "FenceRailN_Top", Vector3(66.0, 0.08, 0.08), Vector3(-116.0, GRADE_Y + 2.35, z_min_f), _mat_forged_steel, Vector3.ZERO, false)
	_add_box(m3_root, "FenceRailN_Mid", Vector3(66.0, 0.08, 0.08), Vector3(-116.0, GRADE_Y + 1.25, z_min_f), _mat_forged_steel, Vector3.ZERO, false)
	_add_box(m3_root, "FenceRailS_Top", Vector3(66.0, 0.08, 0.08), Vector3(-116.0, GRADE_Y + 2.35, z_max_f), _mat_forged_steel, Vector3.ZERO, false)
	_add_box(m3_root, "FenceRailS_Mid", Vector3(66.0, 0.08, 0.08), Vector3(-116.0, GRADE_Y + 1.25, z_max_f), _mat_forged_steel, Vector3.ZERO, false)
	_add_box(m3_root, "FenceRailW_Top", Vector3(0.08, 0.08, 48.0), Vector3(x_min_f, GRADE_Y + 2.35, -108.0), _mat_forged_steel, Vector3.ZERO, false)
	_add_box(m3_root, "FenceRailW_Mid", Vector3(0.08, 0.08, 48.0), Vector3(x_min_f, GRADE_Y + 1.25, -108.0), _mat_forged_steel, Vector3.ZERO, false)
	for ez_seg: Array in [[-122.0, 20.0], [-94.0, 20.0]]:
		_add_box(m3_root, "FenceRailE_Top_%d" % abs(int(float(ez_seg[0]))), Vector3(0.08, 0.08, float(ez_seg[1])), Vector3(x_max_f, GRADE_Y + 2.35, float(ez_seg[0])), _mat_forged_steel, Vector3.ZERO, false)
	_add_box_proxy("FenceProxy_N", Vector3(66.0, 2.6, 0.4), Vector3(-116.0, GRADE_Y + 1.3, z_min_f))
	_add_box_proxy("FenceProxy_S", Vector3(66.0, 2.6, 0.4), Vector3(-116.0, GRADE_Y + 1.3, z_max_f))
	_add_box_proxy("FenceProxy_W", Vector3(0.4, 2.6, 48.0), Vector3(x_min_f, GRADE_Y + 1.3, -108.0))
	_add_box_proxy("FenceProxy_EN", Vector3(0.4, 2.6, 20.0), Vector3(x_max_f, GRADE_Y + 1.3, -122.0))
	_add_box_proxy("FenceProxy_ES", Vector3(0.4, 2.6, 20.0), Vector3(x_max_f, GRADE_Y + 1.3, -94.0))

	# Switchyard East Gate Arch & Riveted 330 kV Warning Sign
	_add_box(m3_root, "SwitchyardGatePostN", Vector3(0.32, 4.40, 0.32), Vector3(x_max_f, GRADE_Y + 2.20, -112.15), _mat_forged_steel)
	_add_box(m3_root, "SwitchyardGatePostS", Vector3(0.32, 4.40, 0.32), Vector3(x_max_f, GRADE_Y + 2.20, -103.85), _mat_forged_steel)
	_add_box(m3_root, "SwitchyardGateHeader", Vector3(0.36, 0.42, 8.80), Vector3(x_max_f, GRADE_Y + 4.35, -108.0), _mat_forged_steel)
	_add_plaque(
		m3_root, "SwitchyardGatePlaqueE",
		Vector3(x_max_f + 0.22, GRADE_Y + 4.35, -108.0), Vector3(0.0, 90.0, 0.0),
		5.40, 0.86,
		"ORU-330 KV  •  HIGH VOLTAGE SWITCHYARD",
		"ОРУ-330 кВ  •  СТОЙ! ОПАСНО ДЛЯ ЖИЗНИ 330 000 В",
		Color("#ffb000"), true
	)

	# 3x 330 kV Step-Up Transformers + Fire Blast Baffle Walls (-96.0, GRADE_Y, -120/-108/-96)
	if ResourceLoader.exists(PATH_TRANSFORMER_330_GLB):
		var tx_sc: PackedScene = load(PATH_TRANSFORMER_330_GLB) as PackedScene
		if tx_sc != null:
			for xi: int in range(3):
				var tz: float = -120.0 + float(xi) * 12.0
				var tx_pos: Vector3 = Vector3(-96.0, GRADE_Y, tz)
				var tx_inst: Node3D = tx_sc.instantiate() as Node3D
				tx_inst.name = "HVTransformer330kV_%d" % (xi + 1)
				tx_inst.position = tx_pos
				m3_root.add_child(tx_inst)
				_apply_slot_materials(tx_inst, m3_slots)
				_add_box_proxy("TransformerProxy_%d" % (xi + 1), Vector3(5.60, 7.60, 7.20), tx_pos + Vector3(0.0, 3.80, 0.0))
	for bz_w: float in [-114.0, -102.0]:
		_add_box(m3_root, "FireBlastBaffle_%d" % abs(int(bz_w)), Vector3(6.80, 6.40, 0.46), Vector3(-96.0, GRADE_Y + 3.20, bz_w), _mat_monolith_dark)
		_add_box_proxy("FireBlastBaffleProxy_%d" % abs(int(bz_w)), Vector3(6.80, 6.40, 0.46), Vector3(-96.0, GRADE_Y + 3.20, bz_w))

	# 4x MultiMesh-Batched 18m Lattice 330 kV Portal Gantries (X = -108, -122, -136, -146)
	var gantry_xs: Array[float] = [-108.0, -122.0, -136.0, -146.0]
	var gantry_xfs: Array[Transform3D] = []
	for gx: float in gantry_xs:
		gantry_xfs.append(Transform3D(Basis.IDENTITY, Vector3(gx, GRADE_Y, -108.0)))
		for sz_t: float in [-8.80, 8.80]:
			_add_box_proxy("GantryPierProxy_%d_%d" % [abs(int(gx)), abs(int(sz_t))], Vector3(2.40, 15.8, 1.80), Vector3(gx, GRADE_Y + 7.90, -108.0 + sz_t))
	_spawn_batched_glb_multimesh(m3_root, "HVPortalGantries", PATH_GANTRY_330_GLB, gantry_xfs, m3_slots)

	# 6x MultiMesh-Batched 330 kV Air-Blast Breaker Stations (X = -115, -129 x Z = -120, -108, -96)
	var breaker_xfs: Array[Transform3D] = []
	for bx_b: float in [-115.0, -129.0]:
		for bz_b: float in [-120.0, -108.0, -96.0]:
			var bpos: Vector3 = Vector3(bx_b, GRADE_Y, bz_b)
			breaker_xfs.append(Transform3D(Basis.IDENTITY, bpos))
			_add_box_proxy("BreakerStandProxy_%d_%d" % [abs(int(bx_b)), abs(int(bz_b))], Vector3(3.20, 5.40, 6.80), bpos + Vector3(0.0, 2.70, 0.0))
	_spawn_batched_glb_multimesh(m3_root, "HVBreakers330kV", PATH_BREAKER_330_GLB, breaker_xfs, m3_slots)

	# 330 kV Overhead Aluminum Busbar & Takeoff Feeders (linked to exterior Pylon #0 at X=-205, Z=-108!)
	var bus_xfs: Array[Transform3D] = []
	# Lower breaker busbar runs (X = -97.6..-146.0 at Y = GRADE_Y + 4.92 = 9.32m across 3 bay rows)
	var span_low_len: float = 48.5
	var span_low_mid_x: float = (-97.6 + -146.0) * 0.5
	var r_rot: Basis = Basis(Vector3.FORWARD, PI * 0.5)
	for bz_row: float in [-120.0, -108.0, -96.0]:
		for dp: float in [-2.30, 0.0, 2.30]:
			bus_xfs.append(Transform3D(r_rot.scaled(Vector3(1.0, span_low_len, 1.0)), Vector3(span_low_mid_x, GRADE_Y + 4.92, bz_row + dp)))

	# Upper overhead gantry suspension lines (X = -108.0..-146.0 at Y = GRADE_Y + 11.65 = 16.05m)
	var span_up_len: float = 38.0
	var span_up_mid_x: float = (-108.0 + -146.0) * 0.5
	for dp_u: float in [-5.60, 0.0, 5.60]:
		bus_xfs.append(Transform3D(r_rot.scaled(Vector3(1.0, span_up_len, 1.0)), Vector3(span_up_mid_x, GRADE_Y + 11.65, -108.0 + dp_u)))
		# Span from West Takeoff Portal (-146, 16.05) -> First Exterior 330kV Transmission Pylon (-205, 23.9) over the PO-2 wall!
		var p_from: Vector3 = Vector3(-146.0, GRADE_Y + 11.65, -108.0 + dp_u)
		var p_to: Vector3 = Vector3(-205.0, GRADE_Y + 19.50, -108.0 + dp_u * 1.15)
		var d_vec: Vector3 = p_to - p_from
		var d_dir: Vector3 = d_vec.normalized()
		var q_rot: Quaternion = Quaternion(Vector3.UP, d_dir)
		bus_xfs.append(Transform3D(Basis(q_rot).scaled(Vector3(1.0, d_vec.length(), 1.0)), (p_from + p_to) * 0.5))

	var wire_mesh: CylinderMesh = CylinderMesh.new()
	wire_mesh.top_radius = 0.042
	wire_mesh.bottom_radius = 0.042
	wire_mesh.height = 1.0
	wire_mesh.radial_segments = 8
	wire_mesh.rings = 1
	_spawn_multimesh_transforms(m3_root, "HV330kVBusConductors", wire_mesh, _mat_foil_duct, bus_xfs, Vector3.ZERO, false)

	# 4 Switchyard Sodium Floodlights lighting bushings, radiators, and lattice gantries (yard_breaker wired)
	for sy_sp: Array in [
		[Vector3(-84.5, GRADE_Y + 9.5, -85.5), Vector3(-110.0, GRADE_Y + 3.0, -106.0)],
		[Vector3(-84.5, GRADE_Y + 9.5, -130.5), Vector3(-110.0, GRADE_Y + 3.0, -110.0)],
		[Vector3(-147.5, GRADE_Y + 9.5, -85.5), Vector3(-122.0, GRADE_Y + 3.0, -106.0)],
		[Vector3(-147.5, GRADE_Y + 9.5, -130.5), Vector3(-122.0, GRADE_Y + 3.0, -110.0)],
	]:
		var s_lt: SpotLight3D = SpotLight3D.new()
		s_lt.name = "SwitchyardFloodSpot"
		s_lt.light_color = Color("#ff9e3b")
		s_lt.light_energy = 34.0
		s_lt.spot_range = 62.0
		s_lt.spot_angle = 68.0
		s_lt.spot_attenuation = 1.05
		s_lt.shadow_enabled = false
		s_lt.distance_fade_enabled = true
		s_lt.distance_fade_begin = 215.0
		s_lt.distance_fade_length = 40.0
		m3_root.add_child(s_lt)
		s_lt.look_at_from_position(sy_sp[0] as Vector3, sy_sp[1] as Vector3, Vector3.UP)
		_facility_lights.append({"light": s_lt, "base": 34.0, "yard_breaker": true})


func _build_taiga_forest_and_horizon() -> void:
	var h_root: Node3D = Node3D.new()
	h_root.name = "TaigaForestAndAtomgradHorizon"
	add_child(h_root)

	# 1. Batched Siberian Taiga v1 Ecosystem outside the concrete wall (East/North/South perimeter & foothills)
	# Reuse _forest_road's shared TaigaFloraV1Catalog when available to avoid duplicate GLB/ShaderMaterial instantiation!
	var shared_cat: TaigaFloraV1Catalog = _forest_road.get_flora_catalog() if is_instance_valid(_forest_road) else null
	var active_cat: TaigaFloraV1Catalog = shared_cat
	if active_cat == null:
		if _flora_catalog != null:
			_flora_catalog.dispose()
		_flora_catalog = TaigaFloraV1Catalog.new()
		_flora_catalog.ensure_initialized()
		_flora_catalog.set_snow_amount(0.68)
		active_cat = _flora_catalog
	elif _flora_catalog != null and _flora_catalog != shared_cat:
		_flora_catalog.dispose()
		_flora_catalog = null

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 19840426

	var placements: Array[Dictionary] = []
	var pick_species: Callable = func(m_sd_v: float, r_gen: RandomNumberGenerator) -> String:
		var roll: float = r_gen.randf()
		if roll < 0.05:
			return TaigaFloraV1Catalog.SPECIES_DEAD_SNAG_11M
		if roll < 0.16 and m_sd_v < -8.0:
			return TaigaFloraV1Catalog.SPECIES_BIRCH_WINTER_13M
		if roll < (0.46 if m_sd_v > -15.0 else 0.34):
			return TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M
		return TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M if r_gen.randf() < 0.52 else TaigaFloraV1Catalog.SPECIES_SPRUCE_MEDIUM_12M

	for _ti: int in range(2100):
		var tx: float = rng.randf_range(-210.0, 380.0)
		var tz: float = rng.randf_range(-880.0, 665.0)
		# Keep inside compound completely clear
		if tx >= WALL_X_WEST - 5.5 and tx <= WALL_X_EAST + 6.0 and tz >= WALL_Z_NORTH - 5.5 and tz <= WALL_Z_SOUTH + 5.5:
			continue
		# Skip ForestApproachRoad3D's expanded outer map domain (owned cleanly by _forest_road)
		if tx < WALL_X_WEST - 8.0 and tz > -880.0 and tz < 660.0:
			continue
		if is_instance_valid(_forest_road) and _forest_road.get_distance_to_road(Vector2(tx, tz)) < 14.0:
			continue
		# Keep East rear clear of pine overlap too near wall
		if tx > WALL_X_EAST and tx < WALL_X_EAST + 18.0 and tz >= WALL_Z_NORTH - 8.0 and tz <= WALL_Z_SOUTH + 8.0:
			continue
		var m_sd: float = SiberianMountainRing3D.signed_valley_dist(tx, tz)
		if m_sd > 92.0:
			continue
		var ty: float = GRADE_Y
		if m_sd > 0.0:
			ty = SiberianMountainRing3D.sample_mountain_y(tx, tz)
			if ty > GRADE_Y + 42.0:
				continue
		var grove_n: float = ForestApproachRoad3D._fbm2d(tx * 0.011, tz * 0.011)
		if rng.randf() > clampf(grove_n * 1.15 + 0.18, 0.20, 1.0):
			continue
		var alt_sc: float = lerpf(1.08, 0.74, clampf((ty - GRADE_Y) / 42.0, 0.0, 1.0))
		var sc: float = rng.randf_range(0.84, 1.36) * alt_sc
		var yaw: float = rng.randf_range(0.0, TAU)
		var xf: Transform3D = Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.02, 0.02), yaw, rng.randf_range(-0.02, 0.02))).scaled(Vector3(sc, sc * rng.randf_range(0.94, 1.24), sc)), Vector3(tx, ty - 0.22, tz))
		placements.append({"species": pick_species.call(m_sd, rng), "transform": xf, "near_road": false})
		if m_sd < 0.0 and rng.randf() < 0.26:
			var sap_x: float = tx + rng.randf_range(-3.5, 3.5)
			var sap_z: float = tz + rng.randf_range(-3.5, 3.5)
			var sap_in_wall: bool = sap_x >= WALL_X_WEST - 5.5 and sap_x <= WALL_X_EAST + 6.0 and sap_z >= WALL_Z_NORTH - 5.5 and sap_z <= WALL_Z_SOUTH + 5.5
			var sap_on_road: bool = (sap_x < WALL_X_WEST and absf(sap_z + 40.0) < 12.0) or (is_instance_valid(_forest_road) and _forest_road.get_distance_to_road(Vector2(sap_x, sap_z)) < 12.0)
			if not sap_in_wall and not sap_on_road:
				var ssc: float = rng.randf_range(0.75, 1.25)
				var sxf: Transform3D = Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(ssc, ssc, ssc)), Vector3(sap_x, ty - 0.08, sap_z))
				placements.append({"species": TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M, "transform": sxf, "near_road": false})

	# Dense East/North/South Perimeter Belt climbing mountain foothills around Plant
	var es_spawned: int = 0
	for _esi: int in range(3200):
		if es_spawned >= 850:
			break
		var ex: float = rng.randf_range(-190.0, 425.0)
		var ez: float = rng.randf_range(-910.0, 695.0)
		if ex >= WALL_X_WEST - 6.0 and ex <= WALL_X_EAST + 12.0 and ez >= WALL_Z_NORTH - 8.0 and ez <= WALL_Z_SOUTH + 8.0:
			continue
		if ex < WALL_X_WEST and absf(ez + 40.0) < 14.0:
			continue
		if is_instance_valid(_forest_road) and _forest_road.get_distance_to_road(Vector2(ex, ez)) < 14.0:
			continue
		var e_sd: float = SiberianMountainRing3D.signed_valley_dist(ex, ez)
		if e_sd < -65.0 or e_sd > 96.0:
			continue
		var ey: float = SiberianMountainRing3D.sample_mountain_y(ex, ez) if e_sd > 0.0 else GRADE_Y
		if ey > GRADE_Y + 44.0:
			continue
		var e_alt_sc: float = lerpf(1.12, 0.72, clampf((ey - GRADE_Y) / 44.0, 0.0, 1.0))
		var esc: float = rng.randf_range(0.90, 1.42) * e_alt_sc
		var exf: Transform3D = Transform3D(Basis.from_euler(Vector3(0.0, rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3(esc, esc * rng.randf_range(0.98, 1.26), esc)), Vector3(ex, ey - 0.24, ez))
		placements.append({"species": pick_species.call(e_sd, rng), "transform": exf, "near_road": false})
		es_spawned += 1

	active_cat.spawn_chunked_forest(h_root, placements, false)

	# 2. Distant 330kV Steel Transmission Pylons marching West-Northwest over the forest
	var pylon_transforms: Array[Transform3D] = []
	for py_i: int in range(9):
		var px: float = -205.0 - float(py_i) * 34.0
		var pz: float = -108.0 - float(py_i) * 5.0
		pylon_transforms.append(Transform3D(Basis.IDENTITY, Vector3(px, GRADE_Y, pz)))
	var pylon_mast: BoxMesh = BoxMesh.new()
	pylon_mast.size = Vector3(1.85, 28.0, 1.85)
	_spawn_multimesh_transforms(h_root, "DistantPylonMasts", pylon_mast, _mat_forged_steel, pylon_transforms, Vector3(0.0, 14.0, 0.0), false)
	var pylon_arm_a: BoxMesh = BoxMesh.new()
	pylon_arm_a.size = Vector3(2.2, 0.85, 14.0)
	_spawn_multimesh_transforms(h_root, "DistantPylonArmsTop", pylon_arm_a, _mat_forged_steel, pylon_transforms, Vector3(0.0, 24.5, 0.0), false)
	var pylon_arm_b: BoxMesh = BoxMesh.new()
	pylon_arm_b.size = Vector3(2.2, 0.85, 18.0)
	_spawn_multimesh_transforms(h_root, "DistantPylonArmsBot", pylon_arm_b, _mat_forged_steel, pylon_transforms, Vector3(0.0, 19.5, 0.0), false)

	# 3. Distant "Atomgrad-84" Workers' Town Panel-Block Skyline flanking outer northern & southern forest rim
	var block_specs: Array[Array] = [
		[-520.0, -565.0, 32.0, 28.0, 14.0],
		[-555.0, -535.0, 38.0, 34.0, 14.0],
		[-485.0, -525.0, 29.0, 26.0, 14.0],
		[-535.0, 465.0, 34.0, 30.0, 14.0],
		[-498.0, 495.0, 28.0, 24.0, 14.0],
		[-560.0, 520.0, 40.0, 32.0, 14.0],
	]
	for bi: int in range(block_specs.size()):
		var bs: Array = block_specs[bi]
		var bx: float = float(bs[0])
		var bz: float = float(bs[1])
		var bh: float = float(bs[2])
		var bw: float = float(bs[3])
		var bd: float = float(bs[4])
		_add_box(h_root, "AtomgradBlock_%d" % bi, Vector3(bd, bh, bw), Vector3(bx, GRADE_Y + bh * 0.5, bz), _mat_atomgrad_block, Vector3.ZERO, false)
		for wi: int in range(5):
			var wy: float = GRADE_Y + 6.0 + rng.randf_range(0.0, bh - 10.0)
			var wz: float = bz + rng.randf_range(-bw * 0.36, bw * 0.36)
			_add_box(h_root, "AtomgradWin_%d_%d" % [bi, wi], Vector3(0.25, 1.35, 2.20), Vector3(bx + bd * 0.5 + 0.14, wy, wz), _mat_atomgrad_win, Vector3.ZERO, false)


func _spawn_chunked_glb_multimesh(
	parent: Node3D,
	batch_name: String,
	glb_path: String,
	transforms: Array[Transform3D],
	slot_map: Dictionary,
	vis_range_end: float = 0.0
) -> void:
	if transforms.is_empty():
		return
	var buckets: Dictionary = {}
	for xf: Transform3D in transforms:
		var cx: int = int(floor(xf.origin.x / 128.0))
		var cz: int = int(floor(xf.origin.z / 128.0))
		var key: String = "%d_%d" % [cx, cz]
		if not buckets.has(key):
			var empty_arr: Array[Transform3D] = []
			buckets[key] = empty_arr
		var bucket: Array[Transform3D] = buckets[key] as Array[Transform3D]
		bucket.append(xf)
	for key_v: Variant in buckets.keys():
		var k_str: String = str(key_v).replace("-", "m")
		var cell_xfs: Array[Transform3D] = buckets[key_v] as Array[Transform3D]
		_spawn_batched_glb_multimesh(parent, "%s_%s" % [batch_name, k_str], glb_path, cell_xfs, slot_map, false, vis_range_end)


func _spawn_batched_glb_multimesh(
	parent: Node3D,
	batch_name: String,
	glb_path: String,
	transforms: Array[Transform3D],
	slot_map: Dictionary,
	cast_shadow_on: bool = true,
	vis_range_end: float = 0.0
) -> void:
	if transforms.is_empty() or not ResourceLoader.exists(glb_path):
		return
	var ps: PackedScene = load(glb_path) as PackedScene
	if ps == null:
		return
	var tmp: Node3D = ps.instantiate() as Node3D
	if tmp == null:
		return
	var centroid: Vector3 = Vector3.ZERO
	for xf_c: Transform3D in transforms:
		centroid += xf_c.origin
	centroid /= float(transforms.size())
	var mesh_entries: Array[Dictionary] = []
	_collect_glb_mesh_entries(tmp, Transform3D.IDENTITY, mesh_entries)
	for ei: int in range(mesh_entries.size()):
		var entry: Dictionary = mesh_entries[ei]
		var mesh_res: Mesh = entry["mesh"] as Mesh
		var rel_xf: Transform3D = entry["xf"] as Transform3D
		var mat_name: String = str(entry["mat_name"]).to_lower()
		var mat_ovr: Material = null
		for k_var: Variant in slot_map.keys():
			var ks: String = str(k_var).to_lower()
			if mat_name == ks or mat_name.contains(ks):
				mat_ovr = slot_map[k_var] as Material
				break
		if mat_ovr == null:
			mat_ovr = entry["orig_mat"] as Material
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.name = "%s_%d" % [batch_name, ei]
		mmi.position = centroid
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow_on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if vis_range_end > 0.0:
			mmi.visibility_range_end = maxf(vis_range_end, 360.0)
			mmi.visibility_range_end_margin = 45.0
			mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh_res
		mm.instance_count = transforms.size()
		for ti: int in range(transforms.size()):
			var local_t: Transform3D = transforms[ti] * rel_xf
			local_t.origin -= centroid
			mm.set_instance_transform(ti, local_t)
		mmi.multimesh = mm
		if mat_ovr != null:
			mmi.material_override = mat_ovr
		parent.add_child(mmi)
	tmp.free()


func _collect_glb_mesh_entries(node: Node, acc_xf: Transform3D, out: Array[Dictionary]) -> void:
	var cur_xf: Transform3D = acc_xf
	if node is Node3D:
		cur_xf = acc_xf * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var orig_m: Material = mi.mesh.surface_get_material(0) if mi.mesh.get_surface_count() > 0 else null
			var mname: String = orig_m.resource_name if orig_m != null else mi.name
			out.append({"mesh": mi.mesh, "xf": cur_xf, "mat_name": mname, "orig_mat": orig_m})
	for ch: Node in node.get_children():
		_collect_glb_mesh_entries(ch, cur_xf, out)


func _spawn_multimesh_transforms(
	parent: Node3D,
	m_name: String,
	mesh_res: Mesh,
	mat: Material,
	transforms: Array[Transform3D],
	local_offset: Vector3,
	cast_shadow_on: bool
) -> void:
	if transforms.is_empty():
		return
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = m_name
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow_on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh_res
	mm.instance_count = transforms.size()
	var off_xf: Transform3D = Transform3D(Basis.IDENTITY, local_offset)
	for i: int in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i] * off_xf)
	mmi.multimesh = mm
	mmi.material_override = mat
	parent.add_child(mmi)


func _apply_compound_far_distance_culling() -> void:
	## Reclaims native 4K FPS headroom for distant outer-valley cameras (380-550m) using smooth
	## fog-dissolved VISIBILITY_RANGE_FADE_SELF (zero hard popping!) while preserving monumental landmarks!
	var m2_node: Node = get_node_or_null("CourtyardLandmarksM2")
	if m2_node != null:
		_set_subtree_vis_range(m2_node, 380.0, 310.0)
	var fl_node: Node = get_node_or_null("CourtyardSodiumFloodlights")
	if fl_node != null:
		_set_subtree_vis_range(fl_node, 380.0, 310.0)
	if is_instance_valid(_kpp_gatehouse):
		_set_subtree_vis_range(_kpp_gatehouse, 380.0, 310.0)
	var m3_node: Node = get_node_or_null("CoolingTowersAndSwitchyardM3")
	if m3_node != null:
		for ch: Node in m3_node.get_children():
			var cname: String = ch.name
			# Keep monumental 90m cooling towers & their skyline lights visible across the entire valley!
			if cname.begins_with("CoolingTower90m") or cname.begins_with("TowerShellFill"):
				continue
			_set_subtree_vis_range(ch, 380.0, 300.0)


func _set_subtree_vis_range(root: Node, mesh_end_m: float, light_fade_m: float) -> void:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		for child: Node in cur.get_children():
			stack.append(child)
		if cur is GeometryInstance3D:
			var gi: GeometryInstance3D = cur as GeometryInstance3D
			if gi.visibility_range_end <= 0.0 or gi.visibility_range_end > mesh_end_m:
				gi.visibility_range_end = mesh_end_m
				gi.visibility_range_end_margin = 45.0
				gi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		elif cur is Light3D:
			var lt: Light3D = cur as Light3D
			if not lt.distance_fade_enabled or lt.distance_fade_begin > light_fade_m:
				lt.distance_fade_enabled = true
				lt.distance_fade_begin = light_fade_m
				lt.distance_fade_length = 55.0


func _apply_slot_materials(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				var sname: String = smat.resource_name.to_lower() if smat != null else mi.name.to_lower()
				for k_var: Variant in slot_map.keys():
					var ks: String = str(k_var).to_lower()
					if sname == ks or sname.contains(ks):
						mi.set_surface_override_material(si, slot_map[k_var] as Material)
						break
	for ch: Node in node.get_children():
		_apply_slot_materials(ch, slot_map)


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
	d.distance_fade_enabled = true
	d.distance_fade_begin = 64.0
	d.distance_fade_length = 18.0
	parent.add_child(d)
	_all_decals.append(d)


func _make_warning_decal_texture() -> ImageTexture:
	var w: int = 256
	var h: int = 96
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for py: int in range(h):
		for px: int in range(w):
			var in_border: bool = py < 12 or py >= h - 12
			if in_border:
				var stripe: bool = ((px + py) / 16) % 2 == 0
				img.set_pixel(px, py, Color("#c98a1e") if stripe else Color("#141414"))
			else:
				var band: bool = (py > 28 and py < 46) or (py > 54 and py < 68)
				var dash: bool = ((px / 12) % 3) != 0 and px > 18 and px < w - 18
				if band and dash:
					img.set_pixel(px, py, Color(0.75, 0.16, 0.14, 0.78))
				else:
					img.set_pixel(px, py, Color(0.10, 0.11, 0.10, 0.35))
	return ImageTexture.create_from_image(img)


func _add_plaque(
	parent: Node3D,
	p_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	pw: float,
	ph: float,
	title_txt: String,
	sub_txt: String,
	title_col: Color,
	use_kremlin: bool
) -> void:
	var root: Node3D = Node3D.new()
	root.name = p_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	_add_box(root, "PlaqueFrame", Vector3(pw + 0.12, ph + 0.12, 0.06), Vector3.ZERO, _mat_brass, Vector3.ZERO, false)
	_add_box(root, "PlaqueBack", Vector3(pw, ph, 0.08), Vector3(0.0, 0.0, 0.015), _mat_plaque, Vector3.ZERO, false)

	var t_lines_arr: PackedStringArray = title_txt.split("\n")
	var t_lines: int = maxi(1, t_lines_arr.size())
	var max_t_len: int = 1
	for tl: String in t_lines_arr:
		max_t_len = maxi(max_t_len, tl.length())
	var char_px_t: float = 25.0 if use_kremlin else 20.0
	var fit_t_w: float = (pw * 0.86) / maxf(float(max_t_len) * char_px_t, 1.0)
	var fit_t_h: float = (ph * (0.46 if not sub_txt.is_empty() else 0.72)) / maxf(float(t_lines) * 44.0, 1.0)

	var t_lbl: Label3D = Label3D.new()
	t_lbl.name = "BacklitPlaqueTitle"
	t_lbl.text = title_txt
	t_lbl.font = _get_eng_font() if use_kremlin else _get_cyr_font()
	t_lbl.font_size = 36
	t_lbl.pixel_size = clampf(minf(ph * 0.0085, minf(fit_t_w, fit_t_h)), 0.0008, 0.014)
	t_lbl.line_spacing = 4.0
	t_lbl.modulate = title_col
	t_lbl.outline_size = 0
	t_lbl.position = Vector3(0.0, ph * 0.16 if not sub_txt.is_empty() else 0.0, 0.065)
	root.add_child(t_lbl)

	if not sub_txt.is_empty():
		var s_lines_arr: PackedStringArray = sub_txt.split("\n")
		var s_lines: int = maxi(1, s_lines_arr.size())
		var max_s_len: int = 1
		for sl: String in s_lines_arr:
			max_s_len = maxi(max_s_len, sl.length())
		var fit_s_w: float = (pw * 0.88) / maxf(float(max_s_len) * 16.5, 1.0)
		var fit_s_h: float = (ph * 0.40) / maxf(float(s_lines) * 32.0, 1.0)

		var s_lbl: Label3D = Label3D.new()
		s_lbl.name = "BacklitPlaqueSub"
		s_lbl.text = sub_txt
		s_lbl.font = _get_cyr_font()
		s_lbl.font_size = 26
		s_lbl.pixel_size = clampf(minf(ph * 0.0068, minf(fit_s_w, fit_s_h)), 0.0007, 0.010)
		s_lbl.line_spacing = 4.0
		s_lbl.modulate = Color("#e6dec3")
		s_lbl.outline_size = 0
		s_lbl.position = Vector3(0.0, -ph * 0.22, 0.065)
		root.add_child(s_lbl)


func _add_box(
	parent: Node3D,
	m_name: String,
	size: Vector3,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	cast_shadow_on: bool = true
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow_on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _add_cyl(
	parent: Node3D,
	m_name: String,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	segs: int = 16
) -> MeshInstance3D:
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
	parent.add_child(mi)
	return mi


func set_indoor_building_proxies_enabled(enabled: bool) -> void:
	for cs: CollisionShape3D in _indoor_overlap_proxies:
		if is_instance_valid(cs):
			cs.disabled = not enabled


func _add_box_proxy(p_name: String, size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> CollisionShape3D:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = pos
	cs.rotation_degrees = rot_deg
	_static_body.add_child(cs)
	_proxy_count += 1
	return cs


func _add_cyl_proxy(p_name: String, radius: float, height: float, pos: Vector3) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var cys: CylinderShape3D = CylinderShape3D.new()
	cys.radius = radius
	cys.height = height
	cs.shape = cys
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


static func _build_beam_frustum_mesh(r0: float, r1: float, length: float, segs: int = 24) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step_ang: float = TAU / float(segs)
	var slope: float = (r1 - r0) / maxf(length, 0.001)
	for i: int in range(segs):
		var a0: float = float(i) * step_ang
		var a1: float = float(i + 1) * step_ang
		var u0: float = float(i) / float(segs)
		var u1: float = float(i + 1) / float(segs)
		var c0: float = cos(a0)
		var s0: float = sin(a0)
		var c1: float = cos(a1)
		var s1: float = sin(a1)
		var p00: Vector3 = Vector3(c0 * r0, s0 * r0, 0.0)
		var p10: Vector3 = Vector3(c1 * r0, s1 * r0, 0.0)
		var p11: Vector3 = Vector3(c1 * r1, s1 * r1, -length)
		var p01: Vector3 = Vector3(c0 * r1, s0 * r1, -length)
		var n0: Vector3 = Vector3(c0, s0, slope).normalized()
		var n1: Vector3 = Vector3(c1, s1, slope).normalized()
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
