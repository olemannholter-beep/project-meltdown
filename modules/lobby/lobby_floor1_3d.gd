@tool
class_name LobbyFloor13D
extends Node3D

## Floor 1 Retro-Soviet Security Lobby ("ВЕСТИБЮЛЬ И ПРОПУСКНОЙ ПУНКТ", Y = +5.00 m) off Sector84Elevator3D.
## Styled in clean, slightly weathered 1984 Soviet institutional MINATOM architecture:
##   - Poly Haven travertine-cream terrazzo floor, vintage cream plaster walls, walnut wainscoting & brass trim
##   - Security Entry Vestibule (X = -1.60..+2.20, Z = -42.50..-37.50) w/ MINATOM Floor Directory & clean elevator path
##   - Grand Foyer (X = -14.80..-1.60, Z = -46.80..-33.20) w/ burgundy ceremonial runner carpet
##   - Glass-fronted KGB/MINATOM Security Reception Booth w/ live Shift Roster CRT & banker desk lamp
##   - 3 Soviet PROPUK Mechanical Tripod Turnstiles flanking the ceremonial pass lane
##   - West Frosted Glass-Block Main Entrance Portal topped by brass Peace-Atom orbital crest
##   - South Waiting Lounge Benches w/ Pravda newspapers, terrazzo planters & illuminated ДОСКА ПОЧЁТА Honor Board
##   - 6 Modernist Brass & Opal-Glass Chandeliers + cold Siberian winter twilight AreaLight3D contrast
##   - 100% Static GDScript typing, analytical Jolt proxies (trimesh=0), dynamic GameState.facility_mw lights

const FLOOR_Y: float = 5.00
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

const HALL_X_MIN: float = -14.80
const HALL_X_MAX: float = -1.60
const HALL_Z_MIN: float = -46.80
const HALL_Z_MAX: float = -33.20
const HALL_HEIGHT: float = 4.10

const PATH_SEC_BOOTH_GLB: String = "res://assets/models/lobby/lobby_security_booth.glb"
const PATH_TURNSTILE_GLB: String = "res://assets/models/lobby/lobby_soviet_turnstile.glb"
const PATH_MAIN_PORTAL_GLB: String = "res://assets/models/lobby/lobby_main_entrance_portal.glb"
const PATH_MAIN_FRAME_GLB: String = "res://assets/models/lobby/lobby_main_entrance_frame.glb"
const PATH_MAIN_LEAF_GLB: String = "res://assets/models/lobby/lobby_main_entrance_door_leaf.glb"
const WEST_DOOR_MAX_DEG: float = 94.0
const WEST_DOOR_DEFAULT_DEG: float = 90.0
const WEST_DOOR_DRAG_PIXELS: float = 200.0
const WEST_DOOR_INTERACT_RANGE_M: float = 4.2
const PATH_DOOR_UNLATCH_SFX: String = "res://assets/audio/doors/blast_bolt_unlatch_v01.wav"
const PATH_DOOR_SLAM_SFX: String = "res://assets/audio/doors/blast_door_slam_v01.wav"
const PATH_BENCH_SET_GLB: String = "res://assets/models/lobby/lobby_waiting_bench_set.glb"
const PATH_HONOR_BOARD_GLB: String = "res://assets/models/lobby/lobby_honor_board_display.glb"
const PATH_CHANDELIER_GLB: String = "res://assets/models/lobby/lobby_soviet_chandelier.glb"
const PATH_ARCHWAY_FRAME_GLB: String = "res://assets/models/lobby/lobby_walnut_archway_frame.glb"
const PATH_COLUMN_GLB: String = "res://assets/models/lobby/lobby_architectural_column.glb"
const PATH_RAILING_GLB: String = "res://assets/models/lobby/lobby_checkpoint_railing.glb"
const PATH_INFO_STAND_GLB: String = "res://assets/models/lobby/lobby_minatom_info_stand.glb"
const PATH_POSTER_FRAME_GLB: String = "res://assets/models/lobby/lobby_propaganda_poster_frame.glb"
const PATH_BANNER_STAND_GLB: String = "res://assets/models/lobby/lobby_ceremonial_banner_stand.glb"
const PATH_INCIDENT_BOARD_GLB: String = "res://assets/models/lobby/lobby_incident_counter_display.glb"
const PATH_ORGANIC_PLANTER_GLB: String = "res://assets/models/lobby/lobby_organic_planter.glb"
const PATH_MONSTERA_PLANTER_GLB: String = "res://assets/models/lobby/lobby_monstera_planter.glb"
const PATH_COAT_RACK_GLB: String = "res://assets/models/lobby/lobby_coat_rack_stand.glb"
const PATH_STANCHION_GLB: String = "res://assets/models/lobby/lobby_velvet_stanchion.glb"
const PATH_RADIATOR_GLB: String = "res://assets/models/lobby/lobby_wall_radiator.glb"
const PATH_TRASH_BIN_GLB: String = "res://assets/models/lobby/lobby_pedestal_trash_bin.glb"
const PATH_WET_SIGN_GLB: String = "res://assets/models/lobby/lobby_wet_floor_sign.glb"
const PATH_COIR_MAT_GLB: String = "res://assets/models/lobby/lobby_coir_entrance_mat.glb"
const PATH_PAYPHONE_ALCOVE_GLB: String = "res://assets/models/lobby/lobby_payphone_alcove.glb"
const PATH_LOUNGE_ARMCHAIR_GLB: String = "res://assets/models/lobby/lobby_lounge_armchair.glb"

const PATH_CHAIR_GLB: String = "res://assets/models/reactor_hall/soviet_operator_swivel_chair.glb"
const PATH_CLOCK_GLB: String = "res://assets/models/shared/soviet_analog_wall_clock.glb"
const PATH_TASH_PHONE_GLB: String = "res://assets/models/shared/soviet_tash1319_wall_phone.glb"
const PATH_APTECHKA_GLB: String = "res://assets/models/shared/soviet_first_aid_aptechka.glb"
const PATH_RAD_BOARD_GLB: String = "res://assets/models/shared/soviet_radiation_safety_board.glb"
const PATH_MAINT_BOARD_GLB: String = "res://assets/models/shared/soviet_maintenance_schedule_board.glb"
const PATH_FIRE_STATION_GLB: String = "res://assets/models/shared/soviet_fire_station_kit.glb"
const PATH_SHO4_BREAKER_GLB: String = "res://assets/models/shared/soviet_breaker_cabinet_sho4.glb"

# Poly Haven 1K/2K CC0 PBR textures (strictly nor_gl + arm)
const PATH_TERRAZZO_DIFF: String = "res://assets/materials/polyhaven/terrazzo_tiles/terrazzo_tiles_diff_2k.png"
const PATH_TERRAZZO_NOR: String = "res://assets/materials/polyhaven/terrazzo_tiles/terrazzo_tiles_nor_gl_2k.png"
const PATH_TERRAZZO_ARM: String = "res://assets/materials/polyhaven/terrazzo_tiles/terrazzo_tiles_arm_2k.png"

const PATH_PLASTER_DIFF: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_diff_2k.png"
const PATH_PLASTER_NOR: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_nor_gl_2k.png"
const PATH_PLASTER_ARM: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_arm_2k.png"

const PATH_WALNUT_DIFF: String = "res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_diff_2k.png"
const PATH_WALNUT_NOR: String = "res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_nor_gl_2k.png"
const PATH_WALNUT_ARM: String = "res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_arm_2k.png"

const PATH_WOOD_WORN_DIFF: String = "res://assets/materials/polyhaven/wood_cabinet_worn_long/wood_cabinet_worn_long_diff_2k.png"
const PATH_WOOD_WORN_NOR: String = "res://assets/materials/polyhaven/wood_cabinet_worn_long/wood_cabinet_worn_long_nor_gl_2k.png"
const PATH_WOOD_WORN_ARM: String = "res://assets/materials/polyhaven/wood_cabinet_worn_long/wood_cabinet_worn_long_arm_2k.png"

const PATH_CARPET_DIFF: String = "res://assets/materials/polyhaven/dirty_carpet/dirty_carpet_diff_2k.png"
const PATH_CARPET_NOR: String = "res://assets/materials/polyhaven/dirty_carpet/dirty_carpet_nor_gl_2k.png"
const PATH_CARPET_ARM: String = "res://assets/materials/polyhaven/dirty_carpet/dirty_carpet_arm_2k.png"

const PATH_LEATHER_DIFF: String = "res://assets/materials/polyhaven/fabric_leather_02/fabric_leather_02_diff_1k.png"
const PATH_LEATHER_NOR: String = "res://assets/materials/polyhaven/fabric_leather_02/fabric_leather_02_nor_gl_1k.png"
const PATH_LEATHER_ARM: String = "res://assets/materials/polyhaven/fabric_leather_02/fabric_leather_02_arm_1k.png"

const PATH_VELVET_DIFF: String = "res://assets/materials/polyhaven/velour_velvet/velour_velvet_diff_1k.png"
const PATH_VELVET_NOR: String = "res://assets/materials/polyhaven/velour_velvet/velour_velvet_nor_gl_1k.png"
const PATH_VELVET_ARM: String = "res://assets/materials/polyhaven/velour_velvet/velour_velvet_arm_1k.png"

const PATH_SOIL_DIFF: String = "res://assets/materials/polyhaven/park_dirt/park_dirt_diff_1k.png"
const PATH_SOIL_NOR: String = "res://assets/materials/polyhaven/park_dirt/park_dirt_nor_gl_1k.png"
const PATH_SOIL_ARM: String = "res://assets/materials/polyhaven/park_dirt/park_dirt_arm_1k.png"

const PATH_MARBLE_DIFF: String = "res://assets/materials/polyhaven/marble_01/marble_01_diff_2k.png"
const PATH_MARBLE_NOR: String = "res://assets/materials/polyhaven/marble_01/marble_01_nor_gl_2k.png"
const PATH_MARBLE_ARM: String = "res://assets/materials/polyhaven/marble_01/marble_01_arm_2k.png"

const PATH_WOOL_DIFF: String = "res://assets/materials/polyhaven/poly_wool_herringbone/poly_wool_herringbone_diff_1k.png"
const PATH_WOOL_NOR: String = "res://assets/materials/polyhaven/poly_wool_herringbone/poly_wool_herringbone_nor_gl_1k.png"
const PATH_WOOL_ARM: String = "res://assets/materials/polyhaven/poly_wool_herringbone/poly_wool_herringbone_arm_1k.png"

const PATH_CARPET_SHADER: String = "res://modules/lobby/shaders/lobby_carpet_runner.gdshader"
const PATH_LEAF_SHADER: String = "res://modules/lobby/shaders/lobby_botanical_leaf.gdshader"
const PATH_GLASS_BLOCK_SHADER: String = "res://modules/lobby/shaders/lobby_glass_block.gdshader"

const PATH_COL_DIFF: String = "res://assets/materials/polyhaven/painted_concrete/painted_concrete_diff_2k.png"
const PATH_COL_NOR: String = "res://assets/materials/polyhaven/painted_concrete/painted_concrete_nor_gl_2k.png"
const PATH_COL_ARM: String = "res://assets/materials/polyhaven/painted_concrete/painted_concrete_arm_2k.png"

const PATH_CAST_IRON_MAT: String = "res://modules/turbine_hall/materials/doorframe_cast_iron.tres"
const PATH_STEEL_TRIM_MAT: String = "res://modules/turbine_hall/materials/doorframe_gunmetal_trim.tres"
const PATH_BAKELITE_MAT: String = "res://modules/turbine_hall/materials/industrial_bakelite.tres"
const PATH_BRASS_MAT: String = "res://modules/turbine_hall/materials/industrial_brass_aged.tres"
const PATH_STAINLESS_MAT: String = "res://modules/turbine_hall/materials/industrial_stainless_brushed.tres"
const PATH_PLAQUE_MAT: String = "res://modules/turbine_hall/materials/industrial_enamel_plaque.tres"
const PATH_CEIL_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_ceiling.tres"
const PATH_RIB_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_rib.tres"

const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_DUST_MOTE_SHADER: String = "res://modules/turbine_hall/shaders/dust_mote_soft.gdshader"
const PATH_AUDIO_HUM: String = "res://assets/audio/reactor/server_rack_hum_loop.wav"
const PATH_AUDIO_BOOTH_FLUOR: String = "res://assets/audio/reactor_hall/corridor_fluorescent_hum_50hz_loop.wav"
const PATH_AUDIO_SUBFLOOR_TONE: String = "res://assets/audio/reactor_hall/reactor_hall_room_tone_loop.wav"

var _mat_terrazzo: StandardMaterial3D
var _mat_terrazzo_uv: StandardMaterial3D
var _mat_marble: StandardMaterial3D
var _mat_marble_cad: StandardMaterial3D
var _mat_marble_dark: StandardMaterial3D
var _mat_plaster: StandardMaterial3D
var _mat_plaster_uv: StandardMaterial3D
var _mat_walnut: StandardMaterial3D
var _mat_walnut_uv: StandardMaterial3D
var _mat_walnut_cad: StandardMaterial3D
var _mat_wood_worn: StandardMaterial3D
var _mat_wood_worn_cad: StandardMaterial3D
var _mat_column: StandardMaterial3D
var _mat_carpet: Material
var _mat_clear_glass: StandardMaterial3D
var _mat_glass_block: Material
var _mat_opal_lamp: StandardMaterial3D
var _mat_vinyl_burgundy: StandardMaterial3D
var _mat_velvet_crimson: StandardMaterial3D
var _mat_soil: StandardMaterial3D
var _mat_enamel_cream: StandardMaterial3D
var _mat_plant_foliage: Material
var _mat_green_shade: StandardMaterial3D
var _mat_aged_paper: StandardMaterial3D
var _mat_alarm_red: StandardMaterial3D
var _mat_plaque_pad: StandardMaterial3D
var _mat_cork_board: StandardMaterial3D
var _mat_ceramic_white: StandardMaterial3D
var _mat_coat_wool: StandardMaterial3D
var _mat_fur_ushanka: StandardMaterial3D
var _mat_hazard_yellow: StandardMaterial3D
var _mat_copper_pipe: StandardMaterial3D
var _mat_coir_mat: StandardMaterial3D
var _mat_led_green: StandardMaterial3D
var _mat_led_amber: StandardMaterial3D
var _mat_led_red: StandardMaterial3D

var _mat_cast_iron: Material
var _mat_cast_iron_cad: StandardMaterial3D
var _mat_forged_steel: Material
var _mat_forged_steel_cad: StandardMaterial3D
var _mat_bakelite: Material
var _mat_bakelite_cad: StandardMaterial3D
var _mat_brass: Material
var _mat_brass_cad: StandardMaterial3D
var _mat_stainless: Material
var _mat_stainless_cad: StandardMaterial3D
var _mat_plaque: Material
var _mat_ceiling: Material
var _mat_ceiling_uv: Material
var _mat_rib: Material
var _mat_rib_uv: Material

var _eng_font: Font
var _cyr_font: SystemFont

var _crt_entries: Array[Dictionary] = []
var _crt_materials: Array[StandardMaterial3D] = []
var _owned_materials: Array[Material] = []
var _owned_fog_mats: Array[ShaderMaterial] = []
var _vfx_emitters: Array[GPUParticles3D] = []
var _all_decals: Array[Decal] = []
var _decal_textures: Array[Texture2D] = []
var _lobby_occluders: Array[OccluderInstance3D] = []
var _dust_material: ShaderMaterial
var _facility_lights: Array[Dictionary] = []
var _flicker_light: Light3D
var _flicker_base_energy: float = 0.0
var _audio_players: Array[AudioStreamPlayer3D] = []
var _proxy_count: int = 0
var _static_body: StaticBody3D
var _crt_refresh_acc: float = 0.0
var _anim_time: float = 0.0
var _west_door_north_pivot: Node3D = null
var _west_door_south_pivot: Node3D = null
var _west_door_north_collider: StaticBody3D = null
var _west_door_south_collider: StaticBody3D = null
var _west_door_open_frac: float = 0.0
var _west_door_swing_sign: float = 1.0
var _west_door_wants_solid: bool = false
var _west_door_tween: Tween = null
var _west_door_dragging: bool = false
var _west_door_drag_screen_dir: Vector2 = Vector2(-1.0, 0.0)
var _west_door_sfx_player: AudioStreamPlayer3D = null
var _west_door_unlatch_sfx: AudioStream = null
var _west_door_slam_sfx: AudioStream = null


func _ready() -> void:
	if not Engine.is_editor_hint():
		add_to_group(&"sector84_3d_interactables")
	_rebuild_lobby()


func _exit_tree() -> void:
	for ap: AudioStreamPlayer3D in _audio_players:
		if is_instance_valid(ap):
			ap.stop()
			ap.stream = null
	_audio_players.clear()

	for dm: StandardMaterial3D in _crt_materials:
		if dm != null:
			dm.albedo_texture = null
			dm.emission_texture = null
	_crt_materials.clear()
	_crt_entries.clear()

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
	for occ: OccluderInstance3D in _lobby_occluders:
		if is_instance_valid(occ):
			occ.occluder = null
	_lobby_occluders.clear()
	_flicker_light = null
	_facility_lights.clear()
	for om: Material in _owned_materials:
		if om is ShaderMaterial:
			var sm: ShaderMaterial = om as ShaderMaterial
			sm.set_shader_parameter("albedo_tex", null)
			sm.set_shader_parameter("normal_tex", null)
			sm.set_shader_parameter("arm_tex", null)
	_owned_materials.clear()
	if _west_door_tween != null and _west_door_tween.is_valid():
		_west_door_tween.kill()
	_west_door_tween = null
	_west_door_dragging = false
	if is_instance_valid(_west_door_sfx_player):
		_west_door_sfx_player.stop()
		_west_door_sfx_player.stream = null
	_west_door_sfx_player = null
	_west_door_unlatch_sfx = null
	_west_door_slam_sfx = null
	_west_door_north_pivot = null
	_west_door_south_pivot = null
	_west_door_north_collider = null
	_west_door_south_collider = null
	Sector84MeshBatcher.cleanup_batches(self)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	if not is_visible_in_tree():
		return
	_anim_time += delta
	if _west_door_wants_solid and not _west_door_dragging:
		_request_restore_west_door_solid()

	var cam: Camera3D = get_viewport().get_camera_3d()
	var on_floor1: bool = cam != null and cam.global_position.y >= 3.2 and cam.global_position.y <= 9.6
	if on_floor1 or _anim_time < 1.2:
		_crt_refresh_acc += delta
		if _crt_refresh_acc >= 0.55 or _anim_time < 0.25:
			if _crt_refresh_acc >= 0.55:
				_crt_refresh_acc = 0.0
			for entry: Dictionary in _crt_entries:
				var ch_num: int = int(entry.get("ch", 0))
				if (ch_num != 0 or GameState.qa_smoke_mode) and _anim_time >= 1.2:
					continue
				var drawer: _LobbyDisplayDrawer = entry.get("drawer") as _LobbyDisplayDrawer
				var vp: SubViewport = entry.get("vp") as SubViewport
				if is_instance_valid(drawer) and is_instance_valid(vp):
					drawer.set_sim_time(_anim_time)
					vp.render_target_update_mode = SubViewport.UPDATE_ONCE

	if on_floor1 and is_instance_valid(_flicker_light):
		var fac_mw: float = GameState.facility_mw if is_instance_valid(GameState) else 30.0
		if fac_mw <= 0.5:
			_flicker_light.light_energy = 0.0
		else:
			var brown: float = clampf(fac_mw / 30.0, 0.25, 1.0)
			var cycle: float = fmod(_anim_time, 9.2)
			var dip: float = 0.68 if (cycle > 7.4 and cycle < 7.72) else 1.0
			var ripple: float = 0.92 + 0.08 * sin(_anim_time * 24.0) * cos(_anim_time * 9.5)
			_flicker_light.light_energy = _flicker_base_energy * brown * dip * ripple


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func _rebuild_lobby() -> void:
	for ch: Node in get_children():
		ch.queue_free()

	_crt_entries.clear()
	_crt_materials.clear()
	_owned_materials.clear()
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
	for occ: OccluderInstance3D in _lobby_occluders:
		if is_instance_valid(occ):
			occ.occluder = null
	_lobby_occluders.clear()
	_flicker_light = null
	_facility_lights.clear()
	_audio_players.clear()
	_proxy_count = 0
	if _west_door_tween != null and _west_door_tween.is_valid():
		_west_door_tween.kill()
	_west_door_tween = null
	_west_door_dragging = false
	_west_door_open_frac = 0.0
	_west_door_swing_sign = 1.0
	_west_door_wants_solid = false
	_west_door_north_pivot = null
	_west_door_south_pivot = null
	_west_door_north_collider = null
	_west_door_south_collider = null
	_west_door_sfx_player = null
	if not is_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		add_to_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES)

	_init_materials()

	_static_body = StaticBody3D.new()
	_static_body.name = "LobbyCollisionBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	_build_display_channels()
	_build_shell_and_vestibule()
	_build_architectural_millwork_and_ceilings()
	_build_security_booth_and_turnstiles()
	_build_west_portal_and_lounge()
	_build_organic_lobby_props()
	_build_soviet_propaganda_dressing()
	_build_lobby_occluders()
	_build_lighting_and_probe()
	_build_volumetrics_and_dust()
	_build_atmosphere_decals()
	_build_spatial_audio()

	var batch_excl: Array[Node] = []
	for ex_n: Node in [_west_door_north_pivot, _west_door_south_pivot]:
		if is_instance_valid(ex_n):
			batch_excl.append(ex_n)
	Sector84MeshBatcher.batch_static_primitives(self, batch_excl, 16.0)
	Sector84MeshBatcher.batch_static_array_meshes(self, batch_excl, 16.0)


func _init_materials() -> void:
	_mat_cast_iron = _load_mat(PATH_CAST_IRON_MAT, Color("#191b1c"))
	_mat_forged_steel = _load_mat(PATH_STEEL_TRIM_MAT, Color("#3a4042"))
	_mat_bakelite = _load_mat(PATH_BAKELITE_MAT, Color("#141414"))
	_mat_brass = _load_mat(PATH_BRASS_MAT, Color("#9a762d"))
	var metal_nor: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
	var metal_arm: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"
	_mat_cast_iron_cad = _make_pbr_mat("LobbyCastIronCAD", "", metal_nor, metal_arm, Color("#1e2022"), Vector3(0.65, 0.65, 0.65), 0.56, 0.72, false, false)
	_mat_forged_steel_cad = _make_pbr_mat("LobbyForgedSteelCAD", "", metal_nor, metal_arm, Color("#3e4447"), Vector3(0.65, 0.65, 0.65), 0.42, 0.82, false, false)
	_mat_brass_cad = _make_pbr_mat("LobbyBrassCAD", "", metal_nor, metal_arm, Color("#9a762d"), Vector3(0.70, 0.70, 0.70), 0.40, 0.85, false, false)
	_mat_stainless_cad = _make_pbr_mat("LobbyStainlessCAD", "", metal_nor, metal_arm, Color("#aeb5b8"), Vector3(0.70, 0.70, 0.70), 0.36, 0.86, false, false)
	var bak_nor: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
	var bak_arm: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
	_mat_bakelite_cad = _make_pbr_mat("LobbyBakeliteCAD", "", bak_nor, bak_arm, Color("#141414"), Vector3(0.85, 0.85, 0.85), 0.34, 0.06, false, false, true)
	_mat_bakelite_cad.ao_enabled = false
	_mat_stainless = _load_mat(PATH_STAINLESS_MAT, Color("#aeb5b8"))
	_mat_plaque = _load_mat(PATH_PLAQUE_MAT, Color("#181e1a"))
	_mat_ceiling = _make_pbr_mat(
		"LobbyCofferedCeiling",
		PATH_PLASTER_DIFF,
		PATH_PLASTER_NOR,
		PATH_PLASTER_ARM,
		Color("#bcb7a4"),
		Vector3(0.36, 0.36, 0.36),
		0.88,
		0.0,
		true,
		true,
		false
	)
	_mat_ceiling_uv = _make_pbr_mat(
		"LobbyCofferedCeilingUV",
		PATH_PLASTER_DIFF,
		PATH_PLASTER_NOR,
		PATH_PLASTER_ARM,
		Color("#bcb7a4"),
		Vector3(0.36, 0.36, 0.36),
		0.88,
		0.0,
		false,
		false,
		false
	)
	_mat_rib = _make_pbr_mat(
		"LobbyCeilingBeamPlaster",
		PATH_PLASTER_DIFF,
		PATH_PLASTER_NOR,
		PATH_PLASTER_ARM,
		Color("#a5a08e"),
		Vector3(0.85, 0.85, 0.85),
		0.84,
		0.0,
		false,
		false,
		false
	)
	_mat_rib_uv = _make_pbr_mat(
		"LobbyCeilingBeamPlasterUV",
		PATH_PLASTER_DIFF,
		PATH_PLASTER_NOR,
		PATH_PLASTER_ARM,
		Color("#a5a08e"),
		Vector3(0.42, 0.42, 0.42),
		0.84,
		0.0,
		false,
		false,
		false
	)

	# Poly Haven 1K/2K PBR Institutional Materials (terrazzo_tiles, plastered_wall_04, oak_veneer_01, wood_cabinet, fabric, velour, park_dirt)
	_mat_terrazzo = _make_pbr_mat(
		"LobbyTerrazzoFloor",
		PATH_TERRAZZO_DIFF,
		PATH_TERRAZZO_NOR,
		PATH_TERRAZZO_ARM,
		Color("#d6cfc0"),
		Vector3(0.42, 0.42, 0.42),
		0.86,
		0.01,
		true
	)
	_mat_terrazzo_uv = _make_pbr_mat(
		"LobbyTerrazzoFloorUV",
		PATH_TERRAZZO_DIFF,
		PATH_TERRAZZO_NOR,
		PATH_TERRAZZO_ARM,
		Color("#d6cfc0"),
		Vector3(0.42, 0.42, 0.42),
		0.86,
		0.01,
		false,
		false
	)
	_mat_marble = _make_pbr_mat(
		"LobbyVeinedMarble",
		PATH_MARBLE_DIFF,
		PATH_MARBLE_NOR,
		PATH_MARBLE_ARM,
		Color("#ded8cb"),
		Vector3(0.48, 0.48, 0.48),
		0.48,
		0.02,
		true
	)
	_mat_marble_cad = _make_pbr_mat(
		"LobbyVeinedMarbleCAD",
		PATH_MARBLE_DIFF,
		PATH_MARBLE_NOR,
		PATH_MARBLE_ARM,
		Color("#ded8cb"),
		Vector3(0.24, 0.24, 0.24),
		0.48,
		0.02,
		false,
		false
	)
	_mat_marble_dark = _make_pbr_mat(
		"LobbyDarkMarbleInlay",
		PATH_MARBLE_DIFF,
		PATH_MARBLE_NOR,
		PATH_MARBLE_ARM,
		Color("#4a3a30"),
		Vector3(0.55, 0.55, 0.55),
		0.40,
		0.03,
		true
	)
	_mat_plaster = _make_pbr_mat(
		"LobbyPlasterWall",
		PATH_PLASTER_DIFF,
		PATH_PLASTER_NOR,
		PATH_PLASTER_ARM,
		Color("#c4bfa9"),
		Vector3(0.32, 0.32, 0.32),
		0.86,
		0.0,
		true
	)
	_mat_plaster_uv = _make_pbr_mat(
		"LobbyPlasterWallUV",
		PATH_PLASTER_DIFF,
		PATH_PLASTER_NOR,
		PATH_PLASTER_ARM,
		Color("#c4bfa9"),
		Vector3(0.32, 0.32, 0.32),
		0.86,
		0.0,
		false,
		false
	)
	_mat_walnut = _make_pbr_mat(
		"LobbyWalnutDado",
		PATH_WALNUT_DIFF,
		PATH_WALNUT_NOR,
		PATH_WALNUT_ARM,
		Color("#7c5335"),
		Vector3(0.55, 0.55, 0.55),
		0.65,
		0.02,
		true
	)
	_mat_walnut_uv = _make_pbr_mat(
		"LobbyWalnutDadoUV",
		PATH_WALNUT_DIFF,
		PATH_WALNUT_NOR,
		PATH_WALNUT_ARM,
		Color("#7c5335"),
		Vector3(0.55, 0.55, 0.55),
		0.65,
		0.02,
		false,
		false
	)
	_mat_walnut_cad = _make_pbr_mat(
		"LobbyWalnutDadoCAD",
		PATH_WALNUT_DIFF,
		PATH_WALNUT_NOR,
		PATH_WALNUT_ARM,
		Color("#7c5335"),
		Vector3(0.26, 0.26, 0.26),
		0.65,
		0.02,
		false,
		false
	)
	_mat_wood_worn = _make_pbr_mat(
		"LobbyWoodWorn",
		PATH_WOOD_WORN_DIFF,
		PATH_WOOD_WORN_NOR,
		PATH_WOOD_WORN_ARM,
		Color("#8d6443"),
		Vector3(0.75, 0.75, 0.75),
		0.72,
		0.02,
		true
	)
	_mat_wood_worn_cad = _make_pbr_mat(
		"LobbyWoodWornCAD",
		PATH_WOOD_WORN_DIFF,
		PATH_WOOD_WORN_NOR,
		PATH_WOOD_WORN_ARM,
		Color("#8d6443"),
		Vector3(0.34, 0.34, 0.34),
		0.72,
		0.02,
		false,
		false
	)
	_mat_column = _make_pbr_mat(
		"LobbyConcreteColumn",
		PATH_COL_DIFF,
		PATH_COL_NOR,
		PATH_COL_ARM,
		Color("#a8aa9f"),
		Vector3(0.35, 0.35, 0.35),
		0.76,
		0.02,
		true
	)

	if ResourceLoader.exists(PATH_CARPET_SHADER):
		var csh: Shader = load(PATH_CARPET_SHADER) as Shader
		var cmat: ShaderMaterial = ShaderMaterial.new()
		cmat.shader = csh
		if ResourceLoader.exists(PATH_CARPET_DIFF):
			cmat.set_shader_parameter("albedo_tex", load(PATH_CARPET_DIFF) as Texture2D)
		if ResourceLoader.exists(PATH_CARPET_NOR):
			cmat.set_shader_parameter("normal_tex", load(PATH_CARPET_NOR) as Texture2D)
		if ResourceLoader.exists(PATH_CARPET_ARM):
			cmat.set_shader_parameter("arm_tex", load(PATH_CARPET_ARM) as Texture2D)
		_owned_materials.append(cmat)
		_mat_carpet = cmat
	else:
		_mat_carpet = _make_pbr_mat("CeremonialBurgundyCarpet", PATH_CARPET_DIFF, PATH_CARPET_NOR, PATH_CARPET_ARM, Color("#6b201e"), Vector3(1.4, 1.4, 1.4), 0.92, 0.0, true)

	_mat_vinyl_burgundy = _make_pbr_mat("VintageBurgundyLeather", PATH_LEATHER_DIFF, PATH_LEATHER_NOR, PATH_LEATHER_ARM, Color("#802824"), Vector3(1.8, 1.8, 1.8), 0.74, 0.02, false)
	_mat_velvet_crimson = _make_pbr_mat("CeremonialVelourVelvet", PATH_VELVET_DIFF, PATH_VELVET_NOR, PATH_VELVET_ARM, Color("#9e1c1a"), Vector3(2.0, 2.0, 2.0), 0.92, 0.0, false)
	_mat_soil = _make_pbr_mat("LobbyPlanterSoil", PATH_SOIL_DIFF, PATH_SOIL_NOR, PATH_SOIL_ARM, Color("#56402e"), Vector3(1.6, 1.6, 1.6), 0.96, 0.0, false)

	_mat_enamel_cream = _make_std_mat("SovietCreamEnamel", Color("#c2bba6"), 0.08, 0.44)
	if ResourceLoader.exists(PATH_LEAF_SHADER):
		var lsh: Shader = load(PATH_LEAF_SHADER) as Shader
		var lmat: ShaderMaterial = ShaderMaterial.new()
		lmat.shader = lsh
		_owned_materials.append(lmat)
		_mat_plant_foliage = lmat
	else:
		_mat_plant_foliage = _make_std_mat("LobbyFoliage", Color("#2a4b2c"), 0.02, 0.36)
	_mat_green_shade = _make_std_mat("BankerGreenShade", Color("#165834"), 0.08, 0.22)
	_mat_aged_paper = _make_std_mat("PravdaPaper", Color("#e6dec3"), 0.0, 0.86)
	_mat_alarm_red = _make_std_mat("SovietCrimsonEmblem", Color("#a21b18"), 0.16, 0.36)
	_mat_plaque_pad = _make_std_mat("LobbyPlaquePad", Color("#171c19"), 0.32, 0.58)
	_mat_cork_board = _make_std_mat("BoothCorkBoard", Color("#8a643d"), 0.0, 0.90)
	_mat_ceramic_white = _make_std_mat("LobbyCeramicWhite", Color("#dfdacf"), 0.02, 0.24)
	_mat_coat_wool = _make_pbr_mat("SovietCoatWool", PATH_WOOL_DIFF, PATH_WOOL_NOR, PATH_WOOL_ARM, Color("#3a4234"), Vector3(2.4, 2.4, 2.4), 0.88, 0.0, false)
	_mat_fur_ushanka = _make_std_mat("UshankaFur", Color("#3b3834"), 0.0, 0.95)
	_mat_hazard_yellow = _make_std_mat("WetSignYellow", Color("#d99812"), 0.08, 0.42)
	_mat_copper_pipe = _make_std_mat("RadiatorCopperPipe", Color("#a65830"), 0.86, 0.34)
	_mat_coir_mat = _make_std_mat("EntranceCoirMat", Color("#332920"), 0.0, 0.94)

	_mat_clear_glass = StandardMaterial3D.new()
	_mat_clear_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_clear_glass.albedo_color = Color(0.84, 0.93, 0.89, 0.14)
	_mat_clear_glass.roughness = 0.06
	_mat_clear_glass.metallic = 0.04
	_mat_clear_glass.cull_mode = BaseMaterial3D.CULL_BACK
	_owned_materials.append(_mat_clear_glass)

	if ResourceLoader.exists(PATH_GLASS_BLOCK_SHADER):
		var gbsh: Shader = load(PATH_GLASS_BLOCK_SHADER) as Shader
		var gbmat: ShaderMaterial = ShaderMaterial.new()
		gbmat.shader = gbsh
		_owned_materials.append(gbmat)
		_mat_glass_block = gbmat
	else:
		var gbs: StandardMaterial3D = StandardMaterial3D.new()
		gbs.albedo_color = Color("#94b5ca")
		gbs.roughness = 0.22
		gbs.metallic = 0.04
		gbs.emission_enabled = true
		gbs.emission = Color("#8cb8d6")
		gbs.emission_energy_multiplier = 1.15
		_owned_materials.append(gbs)
		_mat_glass_block = gbs

	_mat_opal_lamp = StandardMaterial3D.new()
	_mat_opal_lamp.albedo_color = Color("#fff4dc")
	_mat_opal_lamp.roughness = 0.18
	_mat_opal_lamp.emission_enabled = true
	_mat_opal_lamp.emission = Color("#ffd490")
	_mat_opal_lamp.emission_energy_multiplier = 2.4
	_owned_materials.append(_mat_opal_lamp)

	_mat_led_green = _make_emissive_std("LobbyLedGreen", Color("#26cc55"), Color("#33ff66"), 2.0)
	_mat_led_amber = _make_emissive_std("LobbyLedAmber", Color("#cc8814"), Color("#ffb000"), 1.9)
	_mat_led_red = _make_emissive_std("LobbyLedRed", Color("#cc1a1a"), Color("#ff2a2a"), 2.0)


func _make_pbr_mat(
	m_name: String,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	tint: Color,
	tri_scale: Vector3,
	rough: float,
	metal: float,
	use_world_triplanar: bool = false,
	use_triplanar: bool = true,
	use_normal_and_ao: bool = true
) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = metal
	m.uv1_triplanar = use_triplanar
	m.uv1_world_triplanar = use_world_triplanar if use_triplanar else false
	m.uv1_scale = tri_scale
	if ResourceLoader.exists(p_diff):
		m.albedo_texture = load(p_diff) as Texture2D
	if use_normal_and_ao and ResourceLoader.exists(p_nor):
		m.normal_enabled = true
		m.normal_scale = 0.85
		m.normal_texture = load(p_nor) as Texture2D
	if ResourceLoader.exists(p_arm):
		if use_normal_and_ao:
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
	return _make_std_mat(path.get_file(), fallback, 0.25, 0.65)


func _make_std_mat(m_name: String, col: Color, metal: float, rough: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
	_owned_materials.append(m)
	return m


func _make_emissive_std(m_name: String, albedo: Color, em_col: Color, energy: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = albedo
	m.emission_enabled = true
	m.emission = em_col
	m.emission_energy_multiplier = energy
	_owned_materials.append(m)
	return m


func _build_display_channels() -> void:
	# 0: Guard Booth Shift Roster & KGB Checkpoint CRT (320x200)
	# 1: DOSKA POCHETA Board of Honor Illuminated Showcase (512x320)
	# 2..6: 5 Dark-Humor 1984 Soviet Constructivist Propaganda Posters (256x360)
	# 7: Mechanical Split-Flap "DAYS WITHOUT MELTDOWN" Counter w/ Taped 9999 Note (384x192)
	var specs: Array[Dictionary] = [
		{"ch": 0, "w": 320, "h": 200, "tint": Color("#33ff66"), "energy": 1.35},
		{"ch": 1, "w": 512, "h": 320, "tint": Color("#f5dfb0"), "energy": 1.05},
		{"ch": 2, "w": 256, "h": 360, "tint": Color("#f2e4c4"), "energy": 0.42},
		{"ch": 3, "w": 256, "h": 360, "tint": Color("#f2e4c4"), "energy": 0.42},
		{"ch": 4, "w": 256, "h": 360, "tint": Color("#e0f2dc"), "energy": 0.42},
		{"ch": 5, "w": 256, "h": 360, "tint": Color("#f2e4c4"), "energy": 0.42},
		{"ch": 6, "w": 256, "h": 360, "tint": Color("#f2e4c4"), "energy": 0.42},
		{"ch": 7, "w": 384, "h": 192, "tint": Color("#e6dec3"), "energy": 0.55},
	]
	for sp: Dictionary in specs:
		var ch_i: int = int(sp["ch"])
		var vp: SubViewport = SubViewport.new()
		vp.name = "LobbyDisplayVP_%d" % ch_i
		vp.size = Vector2i(int(sp["w"]), int(sp["h"]))
		vp.transparent_bg = false
		vp.disable_3d = true
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(vp)

		var drawer: _LobbyDisplayDrawer = _LobbyDisplayDrawer.new(_get_eng_font(), _get_cyr_font(), ch_i)
		drawer.name = "LobbyDrawer_%d" % ch_i
		drawer.size = Vector2(float(sp["w"]), float(sp["h"]))
		vp.add_child(drawer)

		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_texture = vp.get_texture()
		mat.albedo_color = Color.WHITE
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.emission_enabled = true
		mat.emission_texture = vp.get_texture()
		mat.emission = sp["tint"] as Color
		mat.emission_energy_multiplier = float(sp["energy"])
		_crt_materials.append(mat)
		_crt_entries.append({"ch": ch_i, "vp": vp, "drawer": drawer, "mat": mat})


func _build_shell_and_vestibule() -> void:
	var arch: Node3D = Node3D.new()
	arch.name = "LobbyArchitecture"
	add_child(arch)

	# 1. Security Elevator Vestibule (X = -1.60..+2.20, Z = -42.50..-37.50, H = 3.40m)
	# Keep Z = -41.20..-38.80 100% obstacle-free for QAElevatorTest!
	var v_wx: float = VEST_X_MAX - VEST_X_MIN
	var v_cx: float = (VEST_X_MIN + VEST_X_MAX) * 0.5
	var v_wz: float = VEST_Z_MAX - VEST_Z_MIN
	var v_cz: float = (VEST_Z_MIN + VEST_Z_MAX) * 0.5

	_add_world_uv_box(arch, "VestFloor", Vector3(v_wx + 0.02, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz), _mat_terrazzo_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_box_proxy("VestFloorProxy", Vector3(v_wx + 0.04, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz))
	_add_world_uv_box(arch, "VestCeiling", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz), _mat_ceiling_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_box_proxy("VestCeilProxy", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz))

	for side_z: Array in [["N", VEST_Z_MIN, 1.0]]:
		var tag: String = str(side_z[0])
		var pz: float = float(side_z[1])
		var ins: float = float(side_z[2])
		_add_world_uv_box(arch, "VestWall_%s" % tag, Vector3(v_wx + 0.08, VEST_HEIGHT, 0.18), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT * 0.5, pz - ins * 0.09), _mat_plaster_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box_proxy("VestWallProxy_%s" % tag, Vector3(v_wx + 0.08, VEST_HEIGHT, 0.18), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT * 0.5, pz - ins * 0.09))
		_add_world_uv_box(arch, "VestWalnut_%s" % tag, Vector3(v_wx - 0.06, 1.45, 0.03), Vector3(v_cx, FLOOR_Y + 0.726, pz + ins * 0.015), _mat_walnut_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box(arch, "VestBrassRail_%s" % tag, Vector3(v_wx - 0.06, 0.055, 0.042), Vector3(v_cx, FLOOR_Y + 1.47, pz + ins * 0.020), _mat_brass).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Vestibule South wall split cleanly for Stairwell Alcove doorway (X = 0.54..1.86, Y = FLOOR_Y..FLOOR_Y + 2.38)
	var sd_x0: float = 0.54
	var sd_x1: float = 1.86
	for sw_seg: Array in [["W", VEST_X_MIN - 0.04, sd_x0], ["E", sd_x1, VEST_X_MAX + 0.04]]:
		var stag: String = str(sw_seg[0])
		var sx0: float = float(sw_seg[1])
		var sx1: float = float(sw_seg[2])
		var sw_len: float = sx1 - sx0
		var sw_cx: float = (sx0 + sx1) * 0.5
		_add_world_uv_box(arch, "VestWall_S_%s" % stag, Vector3(sw_len, VEST_HEIGHT, 0.18), Vector3(sw_cx, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.09), _mat_plaster_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box_proxy("VestWallProxy_S_%s" % stag, Vector3(sw_len, VEST_HEIGHT, 0.18), Vector3(sw_cx, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.09))
		if sw_len > 0.20:
			var t_len: float = sw_len - 0.06
			var t_cx: float = sw_cx + (0.015 if stag == "W" else -0.015)
			_add_world_uv_box(arch, "VestWalnut_S_%s" % stag, Vector3(t_len, 1.45, 0.03), Vector3(t_cx, FLOOR_Y + 0.726, VEST_Z_MAX - 0.015), _mat_walnut_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_add_box(arch, "VestBrassRail_S_%s" % stag, Vector3(t_len, 0.055, 0.042), Vector3(t_cx, FLOOR_Y + 1.47, VEST_Z_MAX - 0.020), _mat_brass).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s_lintel_h: float = VEST_HEIGHT - PORTAL_HEIGHT
	_add_world_uv_box(arch, "VestWall_S_Lintel", Vector3(sd_x1 - sd_x0, s_lintel_h, 0.18), Vector3((sd_x0 + sd_x1) * 0.5, FLOOR_Y + PORTAL_HEIGHT + s_lintel_h * 0.5, VEST_Z_MAX + 0.09), _mat_plaster_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_box_proxy("VestWallProxy_S_Lintel", Vector3(sd_x1 - sd_x0, s_lintel_h, 0.18), Vector3((sd_x0 + sd_x1) * 0.5, FLOOR_Y + PORTAL_HEIGHT + s_lintel_h * 0.5, VEST_Z_MAX + 0.09))

	for es: Array in [["N", VEST_Z_MIN, PORTAL_Z_MIN - 0.07], ["S", PORTAL_Z_MAX + 0.07, VEST_Z_MAX]]:
		var etag: String = str(es[0])
		var ez0: float = float(es[1])
		var ez1: float = float(es[2])
		var elen: float = ez1 - ez0
		var ecz: float = (ez0 + ez1) * 0.5
		_add_world_uv_box(arch, "VestEast_%s" % etag, Vector3(0.44, VEST_HEIGHT, elen), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, ecz), _mat_plaster_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box_proxy("VestEastProxy_%s" % etag, Vector3(0.44, VEST_HEIGHT, elen), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, ecz))
		var tz0: float = VEST_Z_MIN + 0.02 if etag == "N" else PORTAL_Z_MAX + 0.15
		var tz1: float = PORTAL_Z_MIN - 0.15 if etag == "N" else VEST_Z_MAX - 0.02
		var tlen: float = tz1 - tz0
		var tcz: float = (tz0 + tz1) * 0.5
		_add_world_uv_box(arch, "VestEastWalnut_%s" % etag, Vector3(0.03, 1.45, tlen), Vector3(VEST_X_MAX - 0.015, FLOOR_Y + 0.726, tcz), _mat_walnut_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box(arch, "VestEastBrass_%s" % etag, Vector3(0.042, 0.055, tlen), Vector3(VEST_X_MAX - 0.020, FLOOR_Y + 1.47, tcz), _mat_brass).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var lintel_h: float = VEST_HEIGHT - (PORTAL_HEIGHT + 0.07)
	_add_world_uv_box(arch, "VestEastLintel", Vector3(0.44, lintel_h, PORTAL_WIDTH + 0.14), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + (PORTAL_HEIGHT + 0.07) + lintel_h * 0.5, PORTAL_Z_CENTER), _mat_plaster_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_box_proxy("VestEastLintelProxy", Vector3(0.44, lintel_h, PORTAL_WIDTH + 0.14), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + (PORTAL_HEIGHT + 0.07) + lintel_h * 0.5, PORTAL_Z_CENTER))

	# Vestibule props & MINATOM Directory cleanly mounted along North/South walls (outside Z=-41.2..-38.8!)
	_add_plaque(arch, "VestDirectoryPlaque", Vector3(0.30, FLOOR_Y + 1.94, VEST_Z_MIN + 0.04), Vector3.ZERO, 1.82, 0.56, "MINATOM-84 DIRECTORY", "B1 REACTOR (100% FINE)  |  F1 LOBBY  |  F2 BShU-4  |  F3 K.O.M.R.A.D.-84 (OBEY)", Color("#ffb000"), true, false)
	_spawn_shared_prop(arch, "VestTashPhone", PATH_TASH_PHONE_GLB, Vector3(1.55, FLOOR_Y + 1.52, VEST_Z_MIN + 0.03), Vector3.ZERO)
	_spawn_shared_prop(arch, "VestAptechka", PATH_APTECHKA_GLB, Vector3(-1.32, FLOOR_Y + 1.12, VEST_Z_MAX - 0.03), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(arch, "VestClock", PATH_CLOCK_GLB, Vector3(0.18, FLOOR_Y + 2.38, VEST_Z_MAX - 0.03), Vector3(0.0, 180.0, 0.0))

	var chand_scene: PackedScene = load(PATH_CHANDELIER_GLB) as PackedScene
	if chand_scene != null:
		var v_chand: Node3D = chand_scene.instantiate() as Node3D
		v_chand.name = "VestibuleChandelier"
		v_chand.position = Vector3(0.30, FLOOR_Y + VEST_HEIGHT, PORTAL_Z_CENTER)
		v_chand.scale = Vector3(0.62, 0.62, 0.62)
		arch.add_child(v_chand)
		_apply_cad_material_slots(v_chand, _build_slot_map())
		_disable_all_shadows(v_chand)

	# 2. Partition Wall at X = -1.60 w/ Wide 3.20m x 2.90m Walnut & Brass Archway
	var h_wx: float = HALL_X_MAX - HALL_X_MIN  # 13.20m
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5  # -8.20m
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN  # 13.60m
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5  # -40.00m
	var arch_z0: float = -41.60
	var arch_z1: float = -38.40
	var arch_h: float = 2.90
	var pwall_x: float = HALL_X_MAX

	for seg: Array in [["N", HALL_Z_MIN, arch_z0], ["S", arch_z1, HALL_Z_MAX]]:
		var stag: String = str(seg[0])
		var z0: float = float(seg[1])
		var z1: float = float(seg[2])
		var len_z: float = z1 - z0
		var cz: float = (z0 + z1) * 0.5
		_add_world_uv_box(arch, "PartWall_%s" % stag, Vector3(0.32, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz), _mat_plaster_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box_proxy("PartProxy_%s" % stag, Vector3(0.32, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz))
		_add_world_uv_box(arch, "PartWalnutW_%s" % stag, Vector3(0.03, 1.45, len_z - 0.04), Vector3(pwall_x - 0.175, FLOOR_Y + 0.726, cz), _mat_walnut_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box(arch, "PartBrassW_%s" % stag, Vector3(0.042, 0.055, len_z - 0.04), Vector3(pwall_x - 0.180, FLOOR_Y + 1.47, cz), _mat_brass).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var p_lintel_h: float = HALL_HEIGHT - arch_h
	_add_world_uv_box(arch, "PartHeader", Vector3(0.32, p_lintel_h, arch_z1 - arch_z0), Vector3(pwall_x, FLOOR_Y + arch_h + p_lintel_h * 0.5, PORTAL_Z_CENTER), _mat_plaster_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_box_proxy("PartHeaderProxy", Vector3(0.32, p_lintel_h, arch_z1 - arch_z0), Vector3(pwall_x, FLOOR_Y + arch_h + p_lintel_h * 0.5, PORTAL_Z_CENTER))

	var l_arch_scene: PackedScene = load(PATH_ARCHWAY_FRAME_GLB) as PackedScene
	if l_arch_scene != null:
		var arch_inst: Node3D = l_arch_scene.instantiate() as Node3D
		arch_inst.name = "WalnutArchwayFrame"
		arch_inst.position = Vector3(pwall_x, FLOOR_Y, PORTAL_Z_CENTER)
		arch_inst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		arch.add_child(arch_inst)
		_apply_cad_material_slots(arch_inst, _build_slot_map())
		_add_box_proxy("ArchJambNProxy", Vector3(0.56, 3.30, 0.24), Vector3(pwall_x, FLOOR_Y + 1.65, PORTAL_Z_CENTER - 1.66))
		_add_box_proxy("ArchJambSProxy", Vector3(0.56, 3.30, 0.24), Vector3(pwall_x, FLOOR_Y + 1.65, PORTAL_Z_CENTER + 1.66))
	_add_plaque(arch, "ArchSignEast", Vector3(pwall_x + 0.30, FLOOR_Y + 3.10, PORTAL_Z_CENTER), Vector3(0.0, 90.0, 0.0), 2.15, 0.32, "MINATOM-84  •  MAIN LOBBY", "ВЕСТИБЮЛЬ И ПРОПУСКНОЙ ПУНКТ  •  ОТМ. +5.000", Color("#ffb000"), true)
	_add_plaque(arch, "ArchSignWest", Vector3(pwall_x - 0.175, FLOOR_Y + 3.60, PORTAL_Z_CENTER), Vector3(0.0, -90.0, 0.0), 1.95, 0.30, "SECTOR 84  •  ELEVATOR HALL", "ЛИФТОВОЙ ХОЛЛ  •  ЭТАЖИ B1–F3", Color("#ffb000"), true)

	# 3. Main Lobby Shell (top slab at Y = 9.28m -> 60cm clear below Floor 2!)
	_add_world_uv_box(arch, "LobbyFloor", Vector3(h_wx + 0.40, 0.24, h_wz + 0.40), Vector3(h_cx, FLOOR_Y - 0.12, h_cz), _mat_terrazzo_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_box_proxy("LobbyFloorProxy", Vector3(h_wx + 0.40, 0.24, h_wz + 0.40), Vector3(h_cx, FLOOR_Y - 0.12, h_cz))
	_add_world_uv_box(arch, "LobbyCeiling", Vector3(h_wx + 0.40, 0.18, h_wz + 0.40), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.09, h_cz), _mat_ceiling_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_box_proxy("LobbyCeilProxy", Vector3(h_wx + 0.40, 0.18, h_wz + 0.40), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.09, h_cz))

	# Ceremonial Brass-Trimmed Woven Burgundy Carpet Runner (West Entrance -> Turnstiles -> Elevator)
	_build_beveled_carpet_runner(arch, -14.15, 2.05, 1.85)
	_add_box(arch, "CarpetBrassBorderN", Vector3(16.20, 0.014, 0.045), Vector3(-6.05, FLOOR_Y + 0.007, PORTAL_Z_CENTER - 0.945), _mat_brass)
	_add_box(arch, "CarpetBrassBorderS", Vector3(16.20, 0.014, 0.045), Vector3(-6.05, FLOOR_Y + 0.007, PORTAL_Z_CENTER + 0.945), _mat_brass)
	for tx_bar: float in [-14.15, -1.60, 1.98]:
		_add_box(arch, "CarpetThresholdRod_%d" % int(absf(tx_bar) * 10.0), Vector3(0.055, 0.018, 1.94), Vector3(tx_bar, FLOOR_Y + 0.009, PORTAL_Z_CENTER), _mat_brass)

	for rx_i: int in range(5):
		var rx: float = HALL_X_MIN + 1.32 + float(rx_i) * 2.64
		var bmx: MeshInstance3D = _add_world_uv_box(arch, "LobbyCeilBeamX_%d" % rx_i, Vector3(0.28, 0.26, h_wz), Vector3(rx, FLOOR_Y + HALL_HEIGHT - 0.13, h_cz), _mat_rib_uv)
		bmx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for rz_i: int in range(5):
		var rz: float = HALL_Z_MIN + 1.36 + float(rz_i) * 2.72
		var bmz: MeshInstance3D = _add_world_uv_box(arch, "LobbyCeilBeamZ_%d" % rz_i, Vector3(h_wx, 0.20, 0.24), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.10, rz), _mat_rib_uv)
		bmz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Perimeter walls w/ walnut dado + brass rail + cream plaster (West wall cut open at Z = -41.18..-38.82, Y = 5.00..7.48)
	var w_open_z0: float = -41.18
	var w_open_z1: float = -38.82
	var w_open_h: float = 2.48
	for ws_seg: Array in [["N", HALL_Z_MIN - 0.16, w_open_z0], ["S", w_open_z1, HALL_Z_MAX + 0.16]]:
		var wtag: String = str(ws_seg[0])
		var wz0: float = float(ws_seg[1])
		var wz1: float = float(ws_seg[2])
		var wlen: float = wz1 - wz0
		var wcz: float = (wz0 + wz1) * 0.5
		_add_world_uv_box(arch, "LobbyWallWest_%s" % wtag, Vector3(0.28, HALL_HEIGHT, wlen), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + HALL_HEIGHT * 0.5, wcz), _mat_plaster_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box_proxy("LobbyWestProxy_%s" % wtag, Vector3(0.28, HALL_HEIGHT, wlen), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + HALL_HEIGHT * 0.5, wcz))
	for wd_seg: Array in [["N", HALL_Z_MIN + 0.04, w_open_z0 - 0.04], ["S", w_open_z1 + 0.04, HALL_Z_MAX - 0.04]]:
		var dtag: String = str(wd_seg[0])
		var dz0: float = float(wd_seg[1])
		var dz1: float = float(wd_seg[2])
		var dlen: float = dz1 - dz0
		var dcz: float = (dz0 + dz1) * 0.5
		_add_world_uv_box(arch, "LobbyWalnutWest_%s" % dtag, Vector3(0.03, 1.45, dlen), Vector3(HALL_X_MIN + 0.015, FLOOR_Y + 0.726, dcz), _mat_walnut_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box(arch, "LobbyBrassWest_%s" % dtag, Vector3(0.042, 0.055, dlen), Vector3(HALL_X_MIN + 0.020, FLOOR_Y + 1.47, dcz), _mat_brass).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var w_lintel_h: float = HALL_HEIGHT - w_open_h
	_add_world_uv_box(arch, "LobbyWallWest_Lintel", Vector3(0.28, w_lintel_h, w_open_z1 - w_open_z0), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + w_open_h + w_lintel_h * 0.5, PORTAL_Z_CENTER), _mat_plaster_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_box_proxy("LobbyWestProxy_Lintel", Vector3(0.28, w_lintel_h, w_open_z1 - w_open_z0), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + w_open_h + w_lintel_h * 0.5, PORTAL_Z_CENTER))
	# Deep travertine/cast-iron reveal lining through the West exterior wall thickness (X = -15.42..-14.68)
	_add_world_uv_box(arch, "LobbyWestReveal_N", Vector3(0.76, w_open_h, 0.08), Vector3(-15.04, FLOOR_Y + w_open_h * 0.5, w_open_z0 + 0.04), _mat_terrazzo_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_world_uv_box(arch, "LobbyWestReveal_S", Vector3(0.76, w_open_h, 0.08), Vector3(-15.04, FLOOR_Y + w_open_h * 0.5, w_open_z1 - 0.04), _mat_terrazzo_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_world_uv_box(arch, "LobbyWestReveal_Top", Vector3(0.76, 0.08, w_open_z1 - w_open_z0), Vector3(-15.04, FLOOR_Y + w_open_h - 0.04, PORTAL_Z_CENTER), _mat_terrazzo_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_box(arch, "LobbyWestReveal_Sill", Vector3(0.92, 0.06, 2.52), Vector3(-14.98, FLOOR_Y - 0.02, PORTAL_Z_CENTER), _mat_cast_iron).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	for nz: Array in [["North", HALL_Z_MIN, 1.0], ["South", HALL_Z_MAX, -1.0]]:
		var ntag: String = str(nz[0])
		var pz: float = float(nz[1])
		var ins: float = float(nz[2])
		_add_world_uv_box(arch, "LobbyWall_%s" % ntag, Vector3(h_wx + 0.32, HALL_HEIGHT, 0.28), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, pz - ins * 0.14), _mat_plaster_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box_proxy("LobbyWallProxy_%s" % ntag, Vector3(h_wx + 0.32, HALL_HEIGHT, 0.28), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, pz - ins * 0.14))
		_add_world_uv_box(arch, "LobbyWalnut_%s" % ntag, Vector3(h_wx - 0.08, 1.45, 0.03), Vector3(h_cx, FLOOR_Y + 0.726, pz + ins * 0.015), _mat_walnut_uv).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_box(arch, "LobbyBrass_%s" % ntag, Vector3(h_wx - 0.08, 0.055, 0.042), Vector3(h_cx, FLOOR_Y + 1.47, pz + ins * 0.020), _mat_brass).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 4 Fluted Round Classical-Modernist Marble Columns w/ Walnut Drum, Brass Belt & Opal Sconces
	var col_positions: Array[Vector2] = [
		Vector2(-5.20, -43.20),
		Vector2(-5.20, -36.80),
		Vector2(-10.60, -43.20),
		Vector2(-10.60, -36.80),
	]
	var col_scene: PackedScene = load(PATH_COLUMN_GLB) as PackedScene
	var col_slots: Dictionary = _build_slot_map()
	for ci: int in range(col_positions.size()):
		var cp: Vector2 = col_positions[ci]
		if col_scene != null:
			var cinst_col: Node3D = col_scene.instantiate() as Node3D
			cinst_col.name = "LobbyArchColumn_%d" % ci
			cinst_col.position = Vector3(cp.x, FLOOR_Y, cp.y)
			arch.add_child(cinst_col)
			_apply_cad_material_slots(cinst_col, col_slots)
			_disable_all_shadows(cinst_col)
			var col_sh: MeshInstance3D = MeshInstance3D.new()
			col_sh.name = "ColumnShadowProxy_%d" % ci
			var col_sh_mesh: CylinderMesh = CylinderMesh.new()
			col_sh_mesh.radial_segments = 12
			col_sh_mesh.rings = 1
			col_sh_mesh.top_radius = 0.28
			col_sh_mesh.bottom_radius = 0.30
			col_sh_mesh.height = HALL_HEIGHT
			col_sh.mesh = col_sh_mesh
			col_sh.position = Vector3(0.0, HALL_HEIGHT * 0.5, 0.0)
			col_sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			cinst_col.add_child(col_sh)
		_add_cyl_proxy("LobbyColumnProxy_%d" % ci, 0.34, HALL_HEIGHT, Vector3(cp.x, FLOOR_Y + HALL_HEIGHT * 0.5, cp.y))

	# 6 Suspended Modernist Brass & Opal-Glass Chandeliers
	if chand_scene != null:
		for lx: float in [-11.40, -7.80, -4.20]:
			for lz: float in [-43.00, -37.00]:
				var cinst: Node3D = chand_scene.instantiate() as Node3D
				cinst.name = "LobbyChandelier_%d_%d" % [int(-lx * 10.0), int(-lz * 10.0)]
				cinst.position = Vector3(lx, FLOOR_Y + HALL_HEIGHT, lz)
				arch.add_child(cinst)
				_apply_cad_material_slots(cinst, _build_slot_map())
				_disable_all_shadows(cinst)


func _build_beveled_carpet_runner(parent: Node3D, x0: float, x1: float, width_z: float) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw: float = width_z * 0.5
	var bev: float = 0.035
	var h: float = 0.014
	var z_pts: Array[float] = [
		PORTAL_Z_CENTER - hw,
		PORTAL_Z_CENTER - hw + bev,
		PORTAL_Z_CENTER + hw - bev,
		PORTAL_Z_CENTER + hw,
	]
	var y_pts: Array[float] = [FLOOR_Y + 0.002, FLOOR_Y + h, FLOOR_Y + h, FLOOR_Y + 0.002]
	var nx_segs: int = 16
	for ix: int in range(nx_segs):
		var t0: float = float(ix) / float(nx_segs)
		var t1: float = float(ix + 1) / float(nx_segs)
		var xa: float = lerpf(x0, x1, t0)
		var xb: float = lerpf(x0, x1, t1)
		for iz: int in range(3):
			var za: float = z_pts[iz]
			var zb: float = z_pts[iz + 1]
			var ya: float = y_pts[iz]
			var yb: float = y_pts[iz + 1]
			var nrm: Vector3 = Vector3.UP
			if iz == 0:
				nrm = Vector3(0.0, 0.7, -0.7).normalized()
			elif iz == 2:
				nrm = Vector3(0.0, 0.7, 0.7).normalized()
			st.set_normal(nrm)
			st.set_uv(Vector2(t0 * 8.0, float(iz) / 3.0))
			st.add_vertex(Vector3(xa, ya, za))
			st.set_normal(nrm)
			st.set_uv(Vector2(t1 * 8.0, float(iz) / 3.0))
			st.add_vertex(Vector3(xb, ya, za))
			st.set_normal(nrm)
			st.set_uv(Vector2(t1 * 8.0, float(iz + 1) / 3.0))
			st.add_vertex(Vector3(xb, yb, zb))

			st.set_normal(nrm)
			st.set_uv(Vector2(t0 * 8.0, float(iz) / 3.0))
			st.add_vertex(Vector3(xa, ya, za))
			st.set_normal(nrm)
			st.set_uv(Vector2(t1 * 8.0, float(iz + 1) / 3.0))
			st.add_vertex(Vector3(xb, yb, zb))
			st.set_normal(nrm)
			st.set_uv(Vector2(t0 * 8.0, float(iz + 1) / 3.0))
			st.add_vertex(Vector3(xa, yb, zb))
	st.generate_tangents()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "BurgundyCarpetRunner"
	mi.mesh = st.commit()
	mi.material_override = _mat_carpet
	parent.add_child(mi)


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
	return Transform3D(b.scaled(sz), center)


func _build_architectural_millwork_and_ceilings() -> void:
	var mw: Node3D = Node3D.new()
	mw.name = "LobbyArchitecturalMillwork"
	add_child(mw)

	var walnut_xf: Array[Transform3D] = []
	var plaster_xf: Array[Transform3D] = []
	var brass_xf: Array[Transform3D] = []
	var steel_xf: Array[Transform3D] = []
	var marble_dark_xf: Array[Transform3D] = []
	var rib_xf: Array[Transform3D] = []

	var h_wx: float = HALL_X_MAX - HALL_X_MIN
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5

	# 1. Walnut Baseboard Skirting & Framed Wainscot Panel Stiles (breaks up flat brown dado!)
	for nz: Array in [[HALL_Z_MIN, 1.0], [HALL_Z_MAX, -1.0]]:
		var pz: float = float(nz[0])
		var ins: float = float(nz[1])
		walnut_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + 0.085, pz + ins * 0.036), Vector3(h_wx - 0.06, 0.17, 0.036)))
		walnut_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + 1.38, pz + ins * 0.034), Vector3(h_wx - 0.06, 0.09, 0.032)))
		for i: int in range(11):
			var sx: float = HALL_X_MIN + 0.45 + float(i) * 1.23
			walnut_xf.append(_xf_box(Vector3(sx, FLOOR_Y + 0.75, pz + ins * 0.034), Vector3(0.11, 1.22, 0.028)))

	for wd: Array in [[-46.76, -41.22], [-38.78, -33.24]]:
		var dz0: float = float(wd[0])
		var dz1: float = float(wd[1])
		var dlen: float = dz1 - dz0
		var dcz: float = (dz0 + dz1) * 0.5
		walnut_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.036, FLOOR_Y + 0.085, dcz), Vector3(0.036, 0.17, dlen)))
		walnut_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.034, FLOOR_Y + 1.38, dcz), Vector3(0.032, 0.09, dlen)))
		for si: int in range(5):
			var sz: float = lerpf(dz0 + 0.25, dz1 - 0.25, float(si) / 4.0)
			walnut_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.034, FLOOR_Y + 0.75, sz), Vector3(0.028, 1.22, 0.11)))

	for pd: Array in [[HALL_Z_MIN + 0.06, -41.66], [-38.34, HALL_Z_MAX - 0.06]]:
		var pz0: float = float(pd[0])
		var pz1: float = float(pd[1])
		var plen: float = pz1 - pz0
		var pcz: float = (pz0 + pz1) * 0.5
		walnut_xf.append(_xf_box(Vector3(HALL_X_MAX - 0.195, FLOOR_Y + 0.085, pcz), Vector3(0.036, 0.17, plen)))
		for pi: int in range(5):
			var pz_s: float = lerpf(pz0 + 0.22, pz1 - 0.22, float(pi) / 4.0)
			walnut_xf.append(_xf_box(Vector3(HALL_X_MAX - 0.194, FLOOR_Y + 0.75, pz_s), Vector3(0.028, 1.22, 0.11)))

	# 2. Structural Architectural Wall Pilasters aligned with ceiling ribs (breaks up long flat walls!)
	var pil_xs: Array[float] = [-12.16, -9.52, -6.88, -4.24]
	for px: float in pil_xs:
		for nz: Array in [[HALL_Z_MIN, 1.0], [HALL_Z_MAX, -1.0]]:
			var pz: float = float(nz[0])
			var ins: float = float(nz[1])
			walnut_xf.append(_xf_box(Vector3(px, FLOOR_Y + 0.74, pz + ins * 0.09), Vector3(0.36, 1.48, 0.18)))
			brass_xf.append(_xf_box(Vector3(px, FLOOR_Y + 0.16, pz + ins * 0.095), Vector3(0.40, 0.05, 0.19)))
			brass_xf.append(_xf_box(Vector3(px, FLOOR_Y + 1.48, pz + ins * 0.095), Vector3(0.40, 0.06, 0.19)))
			plaster_xf.append(_xf_box(Vector3(px, FLOOR_Y + 2.74, pz + ins * 0.085), Vector3(0.34, 2.48, 0.17)))
			rib_xf.append(_xf_box(Vector3(px, FLOOR_Y + HALL_HEIGHT - 0.14, pz + ins * 0.10), Vector3(0.42, 0.22, 0.20)))
			brass_xf.append(_xf_box(Vector3(px, FLOOR_Y + HALL_HEIGHT - 0.26, pz + ins * 0.095), Vector3(0.38, 0.035, 0.19)))

	for wz_p: float in [-44.08, -35.92]:
		walnut_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.09, FLOOR_Y + 0.74, wz_p), Vector3(0.18, 1.48, 0.36)))
		brass_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.095, FLOOR_Y + 0.16, wz_p), Vector3(0.19, 0.05, 0.40)))
		brass_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.095, FLOOR_Y + 1.48, wz_p), Vector3(0.19, 0.06, 0.40)))
		plaster_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.085, FLOOR_Y + 2.74, wz_p), Vector3(0.17, 2.48, 0.34)))
		rib_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.10, FLOOR_Y + HALL_HEIGHT - 0.14, wz_p), Vector3(0.20, 0.22, 0.42)))
		brass_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.095, FLOOR_Y + HALL_HEIGHT - 0.26, wz_p), Vector3(0.19, 0.035, 0.38)))

	# 3. Stepped Ceiling Perimeter Crown Molding & Recessed Ceiling Coffer Bays + HVAC Louvers
	rib_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.07, HALL_Z_MIN + 0.08), Vector3(h_wx, 0.14, 0.16)))
	rib_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.07, HALL_Z_MAX - 0.08), Vector3(h_wx, 0.14, 0.16)))
	rib_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.08, FLOOR_Y + HALL_HEIGHT - 0.07, h_cz), Vector3(0.16, 0.14, h_wz)))
	rib_xf.append(_xf_box(Vector3(HALL_X_MAX - 0.22, FLOOR_Y + HALL_HEIGHT - 0.07, h_cz), Vector3(0.16, 0.14, h_wz)))
	brass_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.15, HALL_Z_MIN + 0.05), Vector3(h_wx, 0.025, 0.08)))
	brass_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.15, HALL_Z_MAX - 0.05), Vector3(h_wx, 0.025, 0.08)))

	# Vestibule Crown Molding + Baseboard Skirting
	var v_wx: float = VEST_X_MAX - VEST_X_MIN
	var v_cx: float = (VEST_X_MIN + VEST_X_MAX) * 0.5
	var v_wz: float = VEST_Z_MAX - VEST_Z_MIN
	var v_cz: float = (VEST_Z_MIN + VEST_Z_MAX) * 0.5
	rib_xf.append(_xf_box(Vector3(v_cx, FLOOR_Y + VEST_HEIGHT - 0.06, VEST_Z_MIN + 0.06), Vector3(v_wx, 0.12, 0.12)))
	rib_xf.append(_xf_box(Vector3(v_cx, FLOOR_Y + VEST_HEIGHT - 0.06, VEST_Z_MAX - 0.06), Vector3(v_wx, 0.12, 0.12)))
	rib_xf.append(_xf_box(Vector3(VEST_X_MIN + 0.22, FLOOR_Y + VEST_HEIGHT - 0.06, v_cz), Vector3(0.12, 0.12, v_wz)))
	rib_xf.append(_xf_box(Vector3(VEST_X_MAX - 0.06, FLOOR_Y + VEST_HEIGHT - 0.06, v_cz), Vector3(0.12, 0.12, v_wz)))
	walnut_xf.append(_xf_box(Vector3(v_cx, FLOOR_Y + 0.085, VEST_Z_MIN + 0.036), Vector3(v_wx - 0.06, 0.17, 0.036)))

	# Recessed Coffer Molding Borders & Brass/Iron HVAC Vent Grilles in Ceiling Bays
	var bay_xs: Array[float] = [-12.16, -9.52, -6.88, -4.24]
	var bay_zs: Array[float] = [-44.08, -41.36, -38.64, -35.92]
	for bxi: int in range(bay_xs.size()):
		for bzi: int in range(bay_zs.size()):
			var bx: float = bay_xs[bxi]
			var bz: float = bay_zs[bzi]
			var cy: float = FLOOR_Y + HALL_HEIGHT - 0.045
			rib_xf.append(_xf_box(Vector3(bx, cy, bz - 0.96), Vector3(2.04, 0.09, 0.08)))
			rib_xf.append(_xf_box(Vector3(bx, cy, bz + 0.96), Vector3(2.04, 0.09, 0.08)))
			rib_xf.append(_xf_box(Vector3(bx - 0.98, cy, bz), Vector3(0.08, 0.09, 1.96)))
			rib_xf.append(_xf_box(Vector3(bx + 0.98, cy, bz), Vector3(0.08, 0.09, 1.96)))
			# Sprinkler rosette in every bay, forged-steel & brass HVAC louver grille in outer bays (never pitch-black iron!)
			brass_xf.append(_xf_box(Vector3(bx, FLOOR_Y + HALL_HEIGHT - 0.015, bz), Vector3(0.07, 0.03, 0.07)))
			if (bxi + bzi) % 2 == 0 and (bzi == 0 or bzi == 3):
				steel_xf.append(_xf_box(Vector3(bx, FLOOR_Y + HALL_HEIGHT - 0.016, bz + (0.45 if bzi == 0 else -0.45)), Vector3(0.76, 0.032, 0.42)))
				for li: int in range(5):
					brass_xf.append(_xf_box(Vector3(bx, FLOOR_Y + HALL_HEIGHT - 0.034, bz + (0.45 if bzi == 0 else -0.45) - 0.14 + float(li) * 0.07), Vector3(0.70, 0.012, 0.02)))

	# 4. Flush Inlaid Dark-Marble & Brass Terrazzo Perimeter Floor Border (breaks up uniform floor grid!)
	var fy_inlay: float = FLOOR_Y + 0.0025
	marble_dark_xf.append(_xf_box(Vector3(h_cx, fy_inlay, HALL_Z_MIN + 0.85), Vector3(h_wx - 1.50, 0.005, 0.22)))
	marble_dark_xf.append(_xf_box(Vector3(h_cx, fy_inlay, HALL_Z_MAX - 0.85), Vector3(h_wx - 1.50, 0.005, 0.22)))
	marble_dark_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.85, fy_inlay, -44.00), Vector3(0.22, 0.005, 4.40)))
	marble_dark_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.85, fy_inlay, -36.00), Vector3(0.22, 0.005, 4.40)))
	marble_dark_xf.append(_xf_box(Vector3(HALL_X_MAX - 0.85, fy_inlay, -44.00), Vector3(0.22, 0.005, 4.40)))
	marble_dark_xf.append(_xf_box(Vector3(HALL_X_MAX - 0.85, fy_inlay, -36.00), Vector3(0.22, 0.005, 4.40)))
	brass_xf.append(_xf_box(Vector3(h_cx, fy_inlay + 0.001, HALL_Z_MIN + 0.72), Vector3(h_wx - 1.24, 0.005, 0.032)))
	brass_xf.append(_xf_box(Vector3(h_cx, fy_inlay + 0.001, HALL_Z_MAX - 0.72), Vector3(h_wx - 1.24, 0.005, 0.032)))

	# 5. Stepped Ceiling Beam Haunch Brackets where cross-beams meet pilasters (adds organic architectural curve!)
	for px_h: float in pil_xs:
		for nz_h: Array in [[HALL_Z_MIN, 1.0], [HALL_Z_MAX, -1.0]]:
			var pz_h: float = float(nz_h[0])
			var ins_h: float = float(nz_h[1])
			rib_xf.append(_xf_box(Vector3(px_h, FLOOR_Y + HALL_HEIGHT - 0.30, pz_h + ins_h * 0.22), Vector3(0.28, 0.14, 0.28)))
			brass_xf.append(_xf_box(Vector3(px_h, FLOOR_Y + HALL_HEIGHT - 0.38, pz_h + ins_h * 0.20), Vector3(0.32, 0.025, 0.24)))

	_spawn_mm_boxes(mw, "MillworkWalnutMM", walnut_xf, _mat_walnut)
	_spawn_mm_boxes(mw, "MillworkPlasterMM", plaster_xf, _mat_plaster)
	_spawn_mm_boxes(mw, "MillworkBrassMM", brass_xf, _mat_brass)
	_spawn_mm_boxes(mw, "MillworkSteelMM", steel_xf, _mat_forged_steel)
	_spawn_mm_boxes(mw, "MillworkFloorInlayMM", marble_dark_xf, _mat_marble_dark)
	_spawn_mm_boxes(mw, "MillworkCeilRibMM", rib_xf, _mat_rib)


func _build_security_booth_and_turnstiles() -> void:
	var sec: Node3D = Node3D.new()
	sec.name = "SecurityCheckpointAndBooth"
	add_child(sec)
	var slots: Dictionary = _build_slot_map()

	# 1. Security Reception Booth at (-7.80, FLOOR_Y, -45.25), facing South (+Z)
	var booth_scene: PackedScene = load(PATH_SEC_BOOTH_GLB) as PackedScene
	if booth_scene != null:
		var bpos: Vector3 = Vector3(-7.80, FLOOR_Y, -45.25)
		var binst: Node3D = booth_scene.instantiate() as Node3D
		binst.name = "LobbySecurityBooth"
		binst.position = bpos
		sec.add_child(binst)
		_apply_cad_material_slots(binst, slots)
		_disable_all_shadows(binst)
		_add_box_proxy("SecBoothFrontProxy", Vector3(3.16, 2.55, 2.15), bpos + Vector3(0.0, 1.275, 0.0))

		# Live Shift Roster CRT mounted inside BoothCRT_Pivot (-0.78, 1.16, 0.14, rot_x=-6 deg)
		var crt_mount: Node3D = Node3D.new()
		crt_mount.name = "BoothCRTMount"
		crt_mount.position = Vector3(-0.78, 1.16, 0.14)
		crt_mount.rotation_degrees = Vector3(-6.0, 0.0, 0.0)
		binst.add_child(crt_mount)
		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(0.42, 0.28)
		var qmi: MeshInstance3D = MeshInstance3D.new()
		qmi.name = "BoothCRTScreenQuad"
		qmi.mesh = qm
		qmi.position = Vector3(0.0, 0.0, 0.012)
		qmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if _crt_materials.size() > 0:
			qmi.material_override = _crt_materials[0]
		crt_mount.add_child(qmi)

		# Canopy Kremlin Sign (Pass Card is sculpted inside lobby_security_booth.glb)
		_add_plaque(binst, "BoothCanopySign", Vector3(0.0, 2.39, 1.075), Vector3.ZERO, 1.56, 0.20, "PROPUSK  •  SECURITY DESK", "ПРОПУСКНОЙ ПУНКТ СЕКТОРА 84", Color("#ffb000"), true, false)
		var bchair: Node3D = _spawn_shared_prop(sec, "BoothGuardChair", PATH_CHAIR_GLB, Vector3(-7.62, FLOOR_Y, -45.32), Vector3(0.0, 148.0, 0.0))
		if bchair != null:
			_disable_all_shadows(bchair)

	# 2. 3 Soviet PROPUK Tripod Turnstiles (rot_y=90 so housings run East-West & arms span lanes)
	#    Z = -42.65, -41.55, -38.75 leaving crisp 1.65m ceremonial runner gap around Z = -40.00!
	var ts_scene: PackedScene = load(PATH_TURNSTILE_GLB) as PackedScene
	if ts_scene != null:
		var ts_zs: Array[float] = [-42.65, -41.55, -38.75]
		for ti: int in range(ts_zs.size()):
			var tp: Vector3 = Vector3(-7.80, FLOOR_Y, ts_zs[ti])
			var tinst: Node3D = ts_scene.instantiate() as Node3D
			tinst.name = "SovietTurnstile_%d" % ti
			tinst.position = tp
			tinst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
			sec.add_child(tinst)
			_apply_cad_material_slots(tinst, slots)
			_disable_all_shadows(tinst)
			var ts_sh: MeshInstance3D = MeshInstance3D.new()
			ts_sh.name = "TurnstileShadowProxy_%d" % ti
			var ts_bm: BoxMesh = BoxMesh.new()
			ts_bm.size = Vector3(0.34, 1.00, 1.32)
			ts_sh.mesh = ts_bm
			ts_sh.position = Vector3(0.0, 0.50, 0.0)
			ts_sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			tinst.add_child(ts_sh)
			_add_box_proxy("TurnstileProxy_%d" % ti, Vector3(1.40, 1.06, 0.40), tp + Vector3(0.0, 0.53, 0.0))

	# CAD Brass & Frosted-Glass Checkpoint Railings linking Booth to Turnstiles & Turnstiles to South Lounge
	var rail_scene: PackedScene = load(PATH_RAILING_GLB) as PackedScene
	if rail_scene != null:
		var rail_zs: Array[float] = [-43.50, -37.55]
		for ri: int in range(rail_zs.size()):
			var rp: Vector3 = Vector3(-7.80, FLOOR_Y, rail_zs[ri])
			var rinst: Node3D = rail_scene.instantiate() as Node3D
			rinst.name = "CheckpointRailing_%d" % ri
			rinst.position = rp
			rinst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
			sec.add_child(rinst)
			_apply_cad_material_slots(rinst, slots)
			_disable_all_shadows(rinst)
			_add_box_proxy("CheckpointRailingProxy_%d" % ri, Vector3(0.24, 0.98, 1.24), rp + Vector3(0.0, 0.49, 0.0))


func _build_west_portal_and_lounge() -> void:
	var decor: Node3D = Node3D.new()
	decor.name = "WestEntranceAndWaitingLounge"
	add_child(decor)
	var slots: Dictionary = _build_slot_map()

	# 1. Monumental West Main Entrance Open Frame + Outward-Swinging Double Doors (-14.52, FLOOR_Y, -40.00)
	var frame_path: String = PATH_MAIN_FRAME_GLB if ResourceLoader.exists(PATH_MAIN_FRAME_GLB) else PATH_MAIN_PORTAL_GLB
	var portal_scene: PackedScene = load(frame_path) as PackedScene
	if portal_scene != null:
		var pinst: Node3D = portal_scene.instantiate() as Node3D
		pinst.name = "WestMainEntranceFrame"
		pinst.position = Vector3(-14.52, FLOOR_Y, PORTAL_Z_CENTER)
		pinst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		decor.add_child(pinst)
		_apply_cad_material_slots(pinst, slots)
		_disable_all_shadows(pinst)
	_add_box_proxy("MainEntrancePierNProxy", Vector3(0.60, 3.70, 1.20), Vector3(-14.52, FLOOR_Y + 1.85, -41.73))
	_add_box_proxy("MainEntrancePierSProxy", Vector3(0.60, 3.70, 1.20), Vector3(-14.52, FLOOR_Y + 1.85, -38.27))
	_add_box_proxy("MainEntranceTransomProxy", Vector3(0.60, 1.32, 2.36), Vector3(-14.52, FLOOR_Y + 2.38 + 0.66, PORTAL_Z_CENTER))

	var leaf_scene: PackedScene = load(PATH_MAIN_LEAF_GLB) as PackedScene if ResourceLoader.exists(PATH_MAIN_LEAF_GLB) else null
	_west_door_north_pivot = Node3D.new()
	_west_door_north_pivot.name = "WestDoorNorthPivot"
	_west_door_north_pivot.position = Vector3(-14.70, FLOOR_Y, -41.11)
	decor.add_child(_west_door_north_pivot)

	_west_door_south_pivot = Node3D.new()
	_west_door_south_pivot.name = "WestDoorSouthPivot"
	_west_door_south_pivot.position = Vector3(-14.70, FLOOR_Y, -38.89)
	decor.add_child(_west_door_south_pivot)

	for pair: Array in [
		[_west_door_north_pivot, "North", true],
		[_west_door_south_pivot, "South", false],
	]:
		var piv: Node3D = pair[0] as Node3D
		var ptag: String = str(pair[1])
		var is_north: bool = bool(pair[2])
		if leaf_scene != null:
			var linst: Node3D = leaf_scene.instantiate() as Node3D
			linst.name = "WestDoorLeaf_%s" % ptag
			piv.add_child(linst)
			_apply_cad_material_slots(linst, slots)
			_disable_all_shadows(linst)
		var dbody: StaticBody3D = StaticBody3D.new()
		dbody.name = "WestDoorLeafBody_%s" % ptag
		dbody.collision_layer = (1 << 0) | (1 << 1)
		dbody.collision_mask = 0
		var dcs: CollisionShape3D = CollisionShape3D.new()
		dcs.name = "WestDoorLeafShape_%s" % ptag
		var dbs: BoxShape3D = BoxShape3D.new()
		dbs.size = Vector3(1.08, 2.34, 0.12)
		dcs.shape = dbs
		dcs.position = Vector3(0.54, 1.17, 0.0)
		dbody.add_child(dcs)
		piv.add_child(dbody)
		_proxy_count += 1
		if is_north:
			_west_door_north_collider = dbody
		else:
			_west_door_south_collider = dbody
	_apply_west_door_rotation()
	_setup_west_door_audio(decor)
	_add_plaque(
		decor,
		"WestPortalExteriorPlaque",
		Vector3(-15.54, FLOOR_Y + 3.05, PORTAL_Z_CENTER),
		Vector3(0.0, -90.0, 0.0),
		2.20,
		0.30,
		"SECTOR 84  •  MAIN LOBBY",
		"ВЕСТИБЮЛЬ  •  ПРОПУСКНОЙ ПУНКТ",
		Color("#ffb000"),
		true,
		false
	)

	_add_plaque(
		decor,
		"WestPortalGrandFrieze",
		Vector3(-14.20, FLOOR_Y + 3.805, PORTAL_Z_CENTER),
		Vector3(0.0, 90.0, 0.0),
		3.50,
		0.20,
		"NUCLEAR PLANT NO. 4  •  MINATOM-84",
		"АТОМНАЯ ЭЛЕКТРОСТАНЦИЯ №4  •  СЕКТОР 84",
		Color("#d89620"),
		true,
		false,
		true
	)

	# West flank Soviet information boards (cleanly centered inside outer West wall bays clear of Z=-44.08/-35.92 pilasters!)
	_add_plaque(decor, "WestVisitorNoticePlaque", Vector3(-14.74, FLOOR_Y + 1.98, -45.45), Vector3(0.0, 90.0, 0.0), 1.18, 0.56, "PROPUSK PASS REGULATIONS", "ФОТОСЪЁМКА И ДОЗИМЕТРЫ ЗАПРЕЩЕНЫ", Color("#d49222"), true, false, true)
	_spawn_shared_prop(decor, "WestMaintBoard", PATH_MAINT_BOARD_GLB, Vector3(-14.72, FLOOR_Y + 1.98, -34.65), Vector3(0.0, 90.0, 0.0))

	# 2. South Waiting Lounge (Asymmetric Organic Layout: 1 Waiting Bench Set West + Angled Lounge Armchair & Round Table East + DOSKA POCHETA)
	var bench_scene: PackedScene = load(PATH_BENCH_SET_GLB) as PackedScene
	if bench_scene != null:
		var bpos: Vector3 = Vector3(-11.45, FLOOR_Y, -34.05)
		var inst: Node3D = bench_scene.instantiate() as Node3D
		inst.name = "WaitingBenchSet_0"
		inst.position = bpos
		inst.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		decor.add_child(inst)
		_apply_cad_material_slots(inst, slots)
		_disable_all_shadows(inst)
		_add_box_proxy("BenchSetProxy_0", Vector3(2.84, 0.88, 0.72), bpos + Vector3(0.0, 0.44, 0.0))

	var arm_scene: PackedScene = load(PATH_LOUNGE_ARMCHAIR_GLB) as PackedScene if ResourceLoader.exists(PATH_LOUNGE_ARMCHAIR_GLB) else null
	if arm_scene != null:
		var apos: Vector3 = Vector3(-5.15, FLOOR_Y, -34.35)
		var ainst: Node3D = arm_scene.instantiate() as Node3D
		ainst.name = "WaitingLoungeArmchair"
		ainst.position = apos
		ainst.rotation_degrees = Vector3(0.0, 158.0, 0.0)
		decor.add_child(ainst)
		_apply_cad_material_slots(ainst, slots)
		_disable_all_shadows(ainst)
		_add_box_proxy("LoungeArmchairProxy", Vector3(0.68, 0.94, 0.68), apos + Vector3(0.0, 0.47, 0.0), Vector3(0.0, 158.0, 0.0))
		_add_cyl_proxy("LoungeRoundTableProxy", 0.28, 0.54, apos + Vector3(-0.57, 0.27, -0.23))

	var honor_scene: PackedScene = load(PATH_HONOR_BOARD_GLB) as PackedScene
	if honor_scene != null:
		var hpos: Vector3 = Vector3(-8.10, FLOOR_Y + 1.05, -33.32)
		var hinst: Node3D = honor_scene.instantiate() as Node3D
		hinst.name = "HonorBoardDisplay"
		hinst.position = hpos
		hinst.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		decor.add_child(hinst)
		_apply_cad_material_slots(hinst, slots)
		_disable_all_shadows(hinst)

		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(2.06, 1.16)
		var qmi: MeshInstance3D = MeshInstance3D.new()
		qmi.name = "HonorBoardScreenQuad"
		qmi.mesh = qm
		qmi.position = Vector3(0.0, 0.82, 0.068)
		qmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if _crt_materials.size() > 1:
			qmi.material_override = _crt_materials[1]
		hinst.add_child(qmi)

		_add_plaque(hinst, "HonorBoardTitlePlaque", Vector3(0.0, 0.08, 0.160), Vector3.ZERO, 0.66, 0.055, "BOARD OF HONOR", "ДОСКА ПОЧЁТА  •  СЕКТОР 84", Color("#ffb000"), false, true)

	# 3. Clean North Wall Utility Accents & Freestanding MINATOM Info Stands (wall-mounted SHO4 at Y+1.94 flush on wall!)
	_spawn_shared_prop(decor, "NorthWallClock", PATH_CLOCK_GLB, Vector3(-3.60, FLOOR_Y + 2.75, HALL_Z_MIN + 0.06), Vector3.ZERO)
	_spawn_shared_prop(decor, "NorthWallFireKit", PATH_FIRE_STATION_GLB, Vector3(-3.60, FLOOR_Y + 0.90, HALL_Z_MIN + 0.12), Vector3.ZERO)
	_spawn_shared_prop(decor, "NorthWallIntercom", PATH_TASH_PHONE_GLB, Vector3(-12.60, FLOOR_Y + 1.52, HALL_Z_MIN + 0.04), Vector3.ZERO)
	_spawn_shared_prop(decor, "NorthBreakerSHO4", PATH_SHO4_BREAKER_GLB, Vector3(-13.60, FLOOR_Y + 1.94, HALL_Z_MIN + 0.01), Vector3.ZERO)

	var stand_scene: PackedScene = load(PATH_INFO_STAND_GLB) as PackedScene
	if stand_scene != null:
		var stand_specs: Array[Dictionary] = [
			{
				"name": "LobbyInfoStand_NE",
				"pos": Vector3(-3.35, FLOOR_Y, -45.10),
				"ry": -28.0,
				"title": "SECTOR 84  •  SHIFT SCHEDULE",
				"sub": "СМЕННЫЙ ГРАФИК  •  БЩУ-4 / СЕРВЕРНАЯ",
			},
			{
				"name": "LobbyInfoStand_NW",
				"pos": Vector3(-12.75, FLOOR_Y, -44.95),
				"ry": 32.0,
				"title": "VISITOR CLEARANCE  •  MINATOM",
				"sub": "ПРАВИЛА ДОПУСКА  •  СЕКТОР 84",
			},
		]
		for si: int in range(stand_specs.size()):
			var sp: Dictionary = stand_specs[si]
			var ipos: Vector3 = sp["pos"] as Vector3
			var iry: float = float(sp["ry"])
			var iinst: Node3D = stand_scene.instantiate() as Node3D
			iinst.name = str(sp["name"])
			iinst.position = ipos
			iinst.rotation_degrees = Vector3(0.0, iry, 0.0)
			decor.add_child(iinst)
			_apply_cad_material_slots(iinst, slots)
			_disable_all_shadows(iinst)
			_add_box_proxy("InfoStandProxy_%d" % si, Vector3(1.20, 1.92, 0.52), ipos + Vector3(0.0, 0.96, 0.0), Vector3(0.0, iry, 0.0))
			_add_plaque(iinst, "InfoStandNoticePlaque_%d" % si, Vector3(-0.10, 1.48, 0.068), Vector3.ZERO, 0.78, 0.40, str(sp["title"]), str(sp["sub"]), Color("#ffb000"), true, true)


func _build_organic_lobby_props() -> void:
	var org: Node3D = Node3D.new()
	org.name = "OrganicAndLivedInProps"
	add_child(org)
	var slots: Dictionary = _build_slot_map()

	# 1. Alternating Organic Ficus & Fenestrated Monstera Plants (breaks cloned-prop repetition!)
	var plant_scene: PackedScene = load(PATH_ORGANIC_PLANTER_GLB) as PackedScene if ResourceLoader.exists(PATH_ORGANIC_PLANTER_GLB) else null
	var monstera_scene: PackedScene = load(PATH_MONSTERA_PLANTER_GLB) as PackedScene if ResourceLoader.exists(PATH_MONSTERA_PLANTER_GLB) else null
	var plant_specs: Array[Dictionary] = [
		{"name": "OrganicMonstera_WestN", "scene": monstera_scene, "pos": Vector3(-13.65, FLOOR_Y, -42.05), "ry": 28.0, "sc": 0.96},
		{"name": "OrganicFicus_WestS", "scene": plant_scene, "pos": Vector3(-13.65, FLOOR_Y, -37.95), "ry": -36.0, "sc": 1.02},
		{"name": "OrganicFicus_EastN", "scene": plant_scene, "pos": Vector3(-2.35, FLOOR_Y, -43.55), "ry": -118.0, "sc": 1.06},
		{"name": "OrganicMonstera_EastS", "scene": monstera_scene, "pos": Vector3(-2.35, FLOOR_Y, -36.45), "ry": 142.0, "sc": 0.98},
		{"name": "OrganicMonstera_LoungeSE", "scene": monstera_scene, "pos": Vector3(-3.75, FLOOR_Y, -34.25), "ry": -155.0, "sc": 0.94},
	]
	for pi: int in range(plant_specs.size()):
		var ps: Dictionary = plant_specs[pi]
		var p_sc: PackedScene = ps["scene"] as PackedScene
		if p_sc == null:
			p_sc = plant_scene
		if p_sc == null:
			continue
		var ppos: Vector3 = ps["pos"] as Vector3
		var pinst: Node3D = p_sc.instantiate() as Node3D
		pinst.name = str(ps["name"])
		pinst.position = ppos
		pinst.rotation_degrees = Vector3(0.0, float(ps["ry"]), 0.0)
		var sc: float = float(ps["sc"])
		pinst.scale = Vector3(sc, sc, sc)
		org.add_child(pinst)
		_apply_cad_material_slots(pinst, slots)
		_disable_all_shadows(pinst)
		_add_cyl_proxy("OrganicPlanterProxy_%d" % pi, 0.34, 1.35, ppos + Vector3(0.0, 0.675, 0.0))

	# 1b. Iconic 1984 Soviet Curved Acoustic Payphone Hood (Taksofon AMT-69) on North Wall NW Bay
	var pay_scene: PackedScene = load(PATH_PAYPHONE_ALCOVE_GLB) as PackedScene if ResourceLoader.exists(PATH_PAYPHONE_ALCOVE_GLB) else null
	if pay_scene != null:
		var p_alc: Node3D = pay_scene.instantiate() as Node3D
		p_alc.name = "NorthWallPayphoneAlcove"
		var pay_pos: Vector3 = Vector3(-10.85, FLOOR_Y + 1.94, HALL_Z_MIN + 0.01)
		p_alc.position = pay_pos
		org.add_child(p_alc)
		_apply_cad_material_slots(p_alc, slots)
		_disable_all_shadows(p_alc)
		_add_box_proxy("PayphoneAlcoveProxy", Vector3(0.60, 0.98, 0.44), pay_pos + Vector3(0.0, 0.0, 0.22))

	# 2. 2 Soviet Coat Rack & Umbrella Stands w/ Draped Winter Overcoats & Ushanka Hats
	var coat_scene: PackedScene = load(PATH_COAT_RACK_GLB) as PackedScene if ResourceLoader.exists(PATH_COAT_RACK_GLB) else null
	if coat_scene != null:
		var coat_specs: Array[Dictionary] = [
			{"name": "CoatRack_SW", "pos": Vector3(-13.85, FLOOR_Y, -33.78), "ry": 42.0},
			{"name": "CoatRack_Booth", "pos": Vector3(-5.65, FLOOR_Y, -45.35), "ry": -28.0},
		]
		for ci: int in range(coat_specs.size()):
			var cs_d: Dictionary = coat_specs[ci]
			var cpos: Vector3 = cs_d["pos"] as Vector3
			var cinst: Node3D = coat_scene.instantiate() as Node3D
			cinst.name = str(cs_d["name"])
			cinst.position = cpos
			cinst.rotation_degrees = Vector3(0.0, float(cs_d["ry"]), 0.0)
			org.add_child(cinst)
			_apply_cad_material_slots(cinst, slots)
			_disable_all_shadows(cinst)
			_add_cyl_proxy("CoatRackProxy_%d" % ci, 0.30, 1.88, cpos + Vector3(0.0, 0.94, 0.0))

	# 3. 2 Angled Catenary Velvet Stanchion Lines funneling organically toward active turnstile lane
	var stan_scene: PackedScene = load(PATH_STANCHION_GLB) as PackedScene if ResourceLoader.exists(PATH_STANCHION_GLB) else null
	if stan_scene != null:
		var stan_specs: Array[Dictionary] = [
			{"name": "VelvetStanchion_North", "pos": Vector3(-10.85, FLOOR_Y, -41.32), "ry": -8.0},
			{"name": "VelvetStanchion_South", "pos": Vector3(-10.85, FLOOR_Y, -38.68), "ry": 8.0},
		]
		for si: int in range(stan_specs.size()):
			var ss: Dictionary = stan_specs[si]
			var spos: Vector3 = ss["pos"] as Vector3
			var sinst: Node3D = stan_scene.instantiate() as Node3D
			sinst.name = str(ss["name"])
			sinst.position = spos
			sinst.rotation_degrees = Vector3(0.0, float(ss["ry"]), 0.0)
			org.add_child(sinst)
			_apply_cad_material_slots(sinst, slots)
			_disable_all_shadows(sinst)
			_add_box_proxy("VelvetStanchionProxy_%d" % si, Vector3(1.88, 0.96, 0.28), spos + Vector3(0.0, 0.48, 0.0), Vector3(0.0, float(ss["ry"]), 0.0))

	# 4. 5 Cast-Iron M-140 Soviet Wall Steam Radiators w/ Copper Risers & Spoked Valves
	var rad_scene: PackedScene = load(PATH_RADIATOR_GLB) as PackedScene if ResourceLoader.exists(PATH_RADIATOR_GLB) else null
	if rad_scene != null:
		var rad_specs: Array[Dictionary] = [
			{"name": "WallRadiator_NW", "pos": Vector3(-10.85, FLOOR_Y, HALL_Z_MIN + 0.02), "ry": 0.0},
			{"name": "WallRadiator_NE", "pos": Vector3(-5.28, FLOOR_Y, HALL_Z_MIN + 0.02), "ry": 0.0},
			{"name": "WallRadiator_SouthCenter", "pos": Vector3(-8.10, FLOOR_Y, HALL_Z_MAX - 0.02), "ry": 180.0},
			{"name": "WallRadiator_WestN", "pos": Vector3(HALL_X_MIN + 0.02, FLOOR_Y, -45.45), "ry": 90.0},
			{"name": "WallRadiator_WestS", "pos": Vector3(HALL_X_MIN + 0.02, FLOOR_Y, -34.65), "ry": 90.0},
		]
		for ri: int in range(rad_specs.size()):
			var rs: Dictionary = rad_specs[ri]
			var rpos: Vector3 = rs["pos"] as Vector3
			var rry: float = float(rs["ry"])
			var rinst: Node3D = rad_scene.instantiate() as Node3D
			rinst.name = str(rs["name"])
			rinst.position = rpos
			rinst.rotation_degrees = Vector3(0.0, rry, 0.0)
			org.add_child(rinst)
			_apply_cad_material_slots(rinst, slots)
			_disable_all_shadows(rinst)
			var proxy_sz: Vector3 = Vector3(1.24, 0.68, 0.20)
			var off_n: Vector3 = Vector3(0.0, 0.34, 0.10).rotated(Vector3.UP, deg_to_rad(rry))
			_add_box_proxy("WallRadiatorProxy_%d" % ri, proxy_sz, rpos + off_n, Vector3(0.0, rry, 0.0))

	# 5. 3 Turned Brass & Wood Pedestal Trash/Ash Bins
	var bin_scene: PackedScene = load(PATH_TRASH_BIN_GLB) as PackedScene if ResourceLoader.exists(PATH_TRASH_BIN_GLB) else null
	if bin_scene != null:
		var bin_specs: Array[Dictionary] = [
			{"name": "PedestalTrashBin_SW", "pos": Vector3(-13.35, FLOOR_Y, -34.05), "ry": 180.0},
			{"name": "PedestalTrashBin_SE", "pos": Vector3(-2.85, FLOOR_Y, -34.05), "ry": 180.0},
			{"name": "PedestalTrashBin_NW", "pos": Vector3(-13.85, FLOOR_Y, -45.65), "ry": 35.0},
		]
		for bi: int in range(bin_specs.size()):
			var bs: Dictionary = bin_specs[bi]
			var bpos: Vector3 = bs["pos"] as Vector3
			var binst: Node3D = bin_scene.instantiate() as Node3D
			binst.name = str(bs["name"])
			binst.position = bpos
			binst.rotation_degrees = Vector3(0.0, float(bs["ry"]), 0.0)
			org.add_child(binst)
			_apply_cad_material_slots(binst, slots)
			_disable_all_shadows(binst)
			_add_cyl_proxy("TrashBinProxy_%d" % bi, 0.20, 0.72, bpos + Vector3(0.0, 0.36, 0.0))

	# 6. Ribbed Coir Winter Slush Mat + Yellow Wet Floor A-Frame Sign inside West Entrance
	var mat_scene: PackedScene = load(PATH_COIR_MAT_GLB) as PackedScene if ResourceLoader.exists(PATH_COIR_MAT_GLB) else null
	if mat_scene != null:
		var minst: Node3D = mat_scene.instantiate() as Node3D
		minst.name = "WestEntranceCoirMat"
		minst.position = Vector3(-13.85, FLOOR_Y, PORTAL_Z_CENTER)
		org.add_child(minst)
		_apply_cad_material_slots(minst, slots)
		_disable_all_shadows(minst)

	var sign_scene: PackedScene = load(PATH_WET_SIGN_GLB) as PackedScene if ResourceLoader.exists(PATH_WET_SIGN_GLB) else null
	if sign_scene != null:
		var spos_w: Vector3 = Vector3(-12.90, FLOOR_Y, -38.68)
		var winst: Node3D = sign_scene.instantiate() as Node3D
		winst.name = "WestEntranceWetFloorSign"
		winst.position = spos_w
		winst.rotation_degrees = Vector3(0.0, 32.0, 0.0)
		org.add_child(winst)
		_apply_cad_material_slots(winst, slots)
		_disable_all_shadows(winst)
		_add_box_proxy("WetFloorSignProxy", Vector3(0.36, 0.66, 0.48), spos_w + Vector3(0.0, 0.33, 0.0), Vector3(0.0, 32.0, 0.0))
		for side_s: float in [-1.0, 1.0]:
			var wlbl: Label3D = Label3D.new()
			wlbl.name = "WetSignLabel_%d" % int(side_s)
			wlbl.text = "МОКРЫЙ ПОЛ\nWET FLOOR"
			wlbl.font = _get_cyr_font()
			wlbl.font_size = 24
			wlbl.pixel_size = 0.0018
			wlbl.modulate = Color("#ffb000")
			wlbl.outline_size = 0
			wlbl.position = Vector3(0.0, 0.31, side_s * 0.145)
			wlbl.rotation_degrees = Vector3(side_s * -18.0, 0.0 if side_s > 0.0 else 180.0, 0.0)
			winst.add_child(wlbl)


func _build_soviet_propaganda_dressing() -> void:
	var prop_root: Node3D = Node3D.new()
	prop_root.name = "SovietPropagandaDressing"
	add_child(prop_root)
	var slots: Dictionary = _build_slot_map()

	# 1. 5 Framed 1984 Constructivist Dark-Humor Propaganda Posters
	var poster_scene: PackedScene = load(PATH_POSTER_FRAME_GLB) as PackedScene
	if poster_scene != null:
		var poster_specs: Array[Dictionary] = [
			{"name": "PosterFrame_SW_Meltdown", "pos": Vector3(-11.40, FLOOR_Y + 2.38, HALL_Z_MAX - 0.02), "rot": Vector3(0.0, 180.0, 0.0), "sc": 1.0, "ch": 2, "tag": "AGIT-PROSP. NO. 84-A", "sub": "РАСПЛАВЛЕНИЕ — ЭТО ПРОПАГАНДА"},
			{"name": "PosterFrame_SE_Roentgen", "pos": Vector3(-4.80, FLOOR_Y + 2.38, HALL_Z_MAX - 0.02), "rot": Vector3(0.0, 180.0, 0.0), "sc": 1.0, "ch": 3, "tag": "AGIT-PROSP. NO. 84-B", "sub": "3.6 РЕНТГЕН — НОРМА СМЕНЫ"},
			{"name": "PosterFrame_E_South_Komrad", "pos": Vector3(HALL_X_MAX - 0.17, FLOOR_Y + 2.38, -35.60), "rot": Vector3(0.0, -90.0, 0.0), "sc": 1.0, "ch": 4, "tag": "AGIT-PROSP. NO. 84-C", "sub": "ДОВЕРЯЙТЕ ЭВМ КОМРАД-84"},
			{"name": "PosterFrame_E_North_Plan", "pos": Vector3(HALL_X_MAX - 0.17, FLOOR_Y + 2.38, -44.40), "rot": Vector3(0.0, -90.0, 0.0), "sc": 1.0, "ch": 5, "tag": "AGIT-PROSP. NO. 84-D", "sub": "ПЯТИЛЕТКУ ЗА ОДНУ СМЕНУ"},
			{"name": "PosterFrame_Vest_Camera", "pos": Vector3(-0.42, FLOOR_Y + 2.32, VEST_Z_MAX - 0.02), "rot": Vector3(0.0, 180.0, 0.0), "sc": 0.84, "ch": 6, "tag": "KGB NOTICE 84-E", "sub": "УЛЫБАЙТЕСЬ — ВАС СНИМАЕТ КГБ"},
		]
		for ps: Dictionary in poster_specs:
			var pinst: Node3D = poster_scene.instantiate() as Node3D
			pinst.name = str(ps["name"])
			pinst.position = ps["pos"] as Vector3
			pinst.rotation_degrees = ps["rot"] as Vector3
			var sc: float = float(ps["sc"])
			pinst.scale = Vector3(sc, sc, sc)
			prop_root.add_child(pinst)
			_apply_cad_material_slots(pinst, slots)
			_disable_all_shadows(pinst)
			_disable_shadow_on_slot(pinst, "glass")

			var pqm: QuadMesh = QuadMesh.new()
			pqm.size = Vector2(0.92, 1.30)
			var pqmi: MeshInstance3D = MeshInstance3D.new()
			pqmi.name = "PosterArtQuad"
			pqmi.mesh = pqm
			pqmi.position = Vector3(0.0, 0.0, 0.048)
			pqmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var ch_idx: int = int(ps["ch"])
			if ch_idx >= 0 and ch_idx < _crt_materials.size():
				pqmi.material_override = _crt_materials[ch_idx]
			pinst.add_child(pqmi)

			_add_plaque(pinst, "PosterBottomTag", Vector3(0.0, -0.72, 0.095), Vector3.ZERO, 0.64, 0.056, str(ps["tag"]), str(ps["sub"]), Color("#ffb000"), true, true)

	# 2. Monumental South Wall Crimson Propaganda Slogan Banner mounted cleanly proud of pilasters above BOARD OF HONOR
	var banner_root: Node3D = Node3D.new()
	banner_root.name = "SouthGrandSloganBanner"
	banner_root.position = Vector3(-8.10, FLOOR_Y + 3.34, HALL_Z_MAX - 0.195)
	banner_root.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	prop_root.add_child(banner_root)

	_add_box(banner_root, "SloganBrassBorder", Vector3(4.58, 0.52, 0.036), Vector3.ZERO, _mat_brass)
	for brx: float in [-1.42, 1.22]:
		_add_box(banner_root, "SloganMountBracket_%d" % int(absf(brx) * 100.0), Vector3(0.14, 0.42, 0.16), Vector3(brx, 0.0, -0.095), _mat_brass)
	_add_box(banner_root, "SloganCrimsonCloth", Vector3(4.46, 0.42, 0.044), Vector3(0.0, 0.0, 0.004), _mat_alarm_red)
	var stud_xf: Array[Transform3D] = []
	for sbx: float in [-2.08, -1.04, 0.0, 1.04, 2.08]:
		for sby: float in [-0.23, 0.23]:
			stud_xf.append(_xf_box(Vector3(sbx, sby, 0.022), Vector3(0.026, 0.026, 0.018)))
	_spawn_mm_boxes(banner_root, "SloganStudsMM", stud_xf, _mat_brass)

	var bt_lbl: Label3D = Label3D.new()
	bt_lbl.name = "SloganTitle"
	bt_lbl.text = "GLORY TO THE PEACEFUL ATOM!  •  MELTDOWN IS PROPAGANDA!"
	bt_lbl.font = _get_eng_font()
	bt_lbl.font_size = 34
	bt_lbl.pixel_size = 0.0038
	bt_lbl.modulate = Color("#ffd25a")
	bt_lbl.outline_size = 0
	bt_lbl.position = Vector3(0.0, 0.075, 0.032)
	banner_root.add_child(bt_lbl)

	var bs_lbl: Label3D = Label3D.new()
	bs_lbl.name = "SloganCyrSub"
	bs_lbl.text = "СЛАВА МИРНОМУ АТОМУ!  •  РАСПЛАВЛЕНИЕ — ЗАПАДНАЯ ПРОПАГАНДА!"
	bs_lbl.font = _get_cyr_font()
	bs_lbl.font_size = 24
	bs_lbl.pixel_size = 0.0030
	bs_lbl.modulate = Color("#f5e8c8")
	bs_lbl.outline_size = 0
	bs_lbl.position = Vector3(0.0, -0.095, 0.032)
	banner_root.add_child(bs_lbl)

	# 3. 4 Ceremonial Crimson Banner Standards flanking West Portal & East Elevator Archway (Z=-41.2..-38.8 stays open!)
	var flag_scene: PackedScene = load(PATH_BANNER_STAND_GLB) as PackedScene
	if flag_scene != null:
		var flag_specs: Array[Dictionary] = [
			{"name": "CeremonialBanner_WestN", "pos": Vector3(-14.28, FLOOR_Y, -42.88), "ry": 90.0},
			{"name": "CeremonialBanner_WestS", "pos": Vector3(-14.28, FLOOR_Y, -37.12), "ry": 90.0},
			{"name": "CeremonialBanner_EastN", "pos": Vector3(-2.18, FLOOR_Y, -42.42), "ry": -90.0},
			{"name": "CeremonialBanner_EastS", "pos": Vector3(-2.18, FLOOR_Y, -37.58), "ry": -90.0},
		]
		for fi: int in range(flag_specs.size()):
			var fs: Dictionary = flag_specs[fi]
			var fpos: Vector3 = fs["pos"] as Vector3
			var fry: float = float(fs["ry"])
			var finst: Node3D = flag_scene.instantiate() as Node3D
			finst.name = str(fs["name"])
			finst.position = fpos
			finst.rotation_degrees = Vector3(0.0, fry, 0.0)
			prop_root.add_child(finst)
			_apply_cad_material_slots(finst, slots)
			_disable_all_shadows(finst)
			_add_box_proxy("BannerStandProxy_%d" % fi, Vector3(0.90, 3.10, 0.56), fpos + Vector3(0.0, 1.55, 0.0), Vector3(0.0, fry, 0.0))
			_add_plaque(finst, "BannerPedestalPlate", Vector3(0.0, 0.285, 0.188), Vector3.ZERO, 0.26, 0.075, "MINATOM-84", "ЗНАМЯ ТРУДА", Color("#ffb000"), true, true)

	# 4. Wall-Mounted "DAYS WITHOUT MELTDOWN" Mechanical Flip-Digit Board + Taped 9999 Correction
	var inc_scene: PackedScene = load(PATH_INCIDENT_BOARD_GLB) as PackedScene
	if inc_scene != null:
		var inc: Node3D = inc_scene.instantiate() as Node3D
		inc.name = "DaysWithoutMeltdownBoard"
		inc.position = Vector3(-5.28, FLOOR_Y + 2.28, HALL_Z_MIN + 0.02)
		prop_root.add_child(inc)
		_apply_cad_material_slots(inc, slots)
		_disable_shadow_on_slot(inc, "glass")

		var iqm: QuadMesh = QuadMesh.new()
		iqm.size = Vector2(1.10, 0.54)
		var iqmi: MeshInstance3D = MeshInstance3D.new()
		iqmi.name = "IncidentCounterQuad"
		iqmi.mesh = iqm
		iqmi.position = Vector3(0.0, 0.0, 0.056)
		iqmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if _crt_materials.size() > 7:
			iqmi.material_override = _crt_materials[7]
		inc.add_child(iqmi)

		_add_plaque(inc, "IncidentResetLockPlaque", Vector3(-0.10, -0.355, 0.112), Vector3.ZERO, 0.66, 0.056, "KGB DEPT. 4 RESET LOCK", "СБРОС ТОЛЬКО ПО ПРИКАЗУ КГБ", Color("#ffb000"), true, true)


func _build_lobby_occluders() -> void:
	var occ_root: Node3D = Node3D.new()
	occ_root.name = "LobbyOccluders"
	add_child(occ_root)

	var h_wx: float = HALL_X_MAX - HALL_X_MIN
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5

	# Solid opaque Lobby + Vestibule shell occluders (leaves East Archway Z=-41.6..-38.4, Elevator Portal, Stairwell Portal & West Door Z=-41.18..-38.82 open!)
	var v_wx: float = VEST_X_MAX - VEST_X_MIN
	var v_cx: float = (VEST_X_MIN + VEST_X_MAX) * 0.5
	var v_wz: float = VEST_Z_MAX - VEST_Z_MIN
	var v_cz: float = (VEST_Z_MIN + VEST_Z_MAX) * 0.5
	var occ_specs: Array[Array] = [
		["Occ_Lobby_Floor", Vector3(h_wx + 0.40, 0.24, h_wz + 0.40), Vector3(h_cx, FLOOR_Y - 0.12, h_cz)],
		["Occ_Lobby_Ceil", Vector3(h_wx + 0.40, 0.20, h_wz + 0.40), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.10, h_cz)],
		["Occ_Lobby_North", Vector3(h_wx + 0.40, HALL_HEIGHT + 0.24, 0.26), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MIN - 0.14)],
		["Occ_Lobby_South", Vector3(h_wx + 0.40, HALL_HEIGHT + 0.24, 0.26), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MAX + 0.14)],
		["Occ_Lobby_EastN", Vector3(0.30, HALL_HEIGHT + 0.24, 5.40), Vector3(HALL_X_MAX, FLOOR_Y + HALL_HEIGHT * 0.5, -44.30)],
		["Occ_Lobby_EastS", Vector3(0.30, HALL_HEIGHT + 0.24, 5.40), Vector3(HALL_X_MAX, FLOOR_Y + HALL_HEIGHT * 0.5, -35.70)],
		["Occ_Lobby_EastHeader", Vector3(0.30, 1.40, 3.40), Vector3(HALL_X_MAX, FLOOR_Y + 3.60, PORTAL_Z_CENTER)],
		["Occ_Lobby_WestN", Vector3(0.28, HALL_HEIGHT + 0.24, 5.82), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + HALL_HEIGHT * 0.5, -44.09)],
		["Occ_Lobby_WestS", Vector3(0.28, HALL_HEIGHT + 0.24, 5.82), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + HALL_HEIGHT * 0.5, -35.91)],
		["Occ_Lobby_WestLintel", Vector3(0.28, 1.80, 2.50), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + 3.40, PORTAL_Z_CENTER)],
		["Occ_Vest_Floor", Vector3(v_wx + 0.24, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y - 0.10, v_cz)],
		["Occ_Vest_Ceil", Vector3(v_wx + 0.24, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz)],
		["Occ_Vest_North", Vector3(v_wx + 0.24, VEST_HEIGHT + 0.20, 0.20), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MIN - 0.09)],
		["Occ_Vest_SouthW", Vector3(2.26, VEST_HEIGHT + 0.20, 0.20), Vector3(-0.55, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.09)],
		["Occ_Vest_SouthE", Vector3(0.46, VEST_HEIGHT + 0.20, 0.20), Vector3(2.05, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.09)],
		["Occ_Vest_SouthLintel", Vector3(1.40, 1.16, 0.20), Vector3(1.20, FLOOR_Y + 2.94, VEST_Z_MAX + 0.09)],
		["Occ_Vest_EastN", Vector3(0.44, VEST_HEIGHT + 0.20, 1.92), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, -41.60)],
		["Occ_Vest_EastS", Vector3(0.44, VEST_HEIGHT + 0.20, 1.92), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, -38.40)],
		["Occ_Vest_EastLintel", Vector3(0.44, 1.10, 1.46), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + 2.96, PORTAL_Z_CENTER)],
	]
	for sp: Array in occ_specs:
		var oi: OccluderInstance3D = OccluderInstance3D.new()
		oi.name = str(sp[0])
		var bo: BoxOccluder3D = BoxOccluder3D.new()
		bo.size = sp[1] as Vector3
		oi.occluder = bo
		oi.position = sp[2] as Vector3
		occ_root.add_child(oi)
		_lobby_occluders.append(oi)


func _build_lighting_and_probe() -> void:
	var lroot: Node3D = Node3D.new()
	lroot.name = "LobbyLightingAndProbe"
	add_child(lroot)

	# 1. Dedicated Interior ReflectionProbe covering Vestibule + Grand Foyer (low ambient for chiaroscuro!)
	var probe: ReflectionProbe = ReflectionProbe.new()
	probe.name = "LobbyReflectionProbe"
	probe.position = Vector3(-6.30, FLOOR_Y + 2.05, -40.00)
	probe.size = Vector3(18.0, 4.9, 14.8)
	probe.interior = true
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.intensity = 1.05
	probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	probe.ambient_color = Color("#2e2318")
	probe.ambient_color_energy = 0.36
	lroot.add_child(probe)

	# 2. Primary Hero Shadow-Casting Overhead SpotLight3D illuminating Turnstiles & Burgundy Carpet
	var hero_spot: SpotLight3D = SpotLight3D.new()
	hero_spot.name = "LobbyHeroChandelierSpot"
	hero_spot.position = Vector3(-6.20, FLOOR_Y + 3.65, -40.00)
	hero_spot.look_at_from_position(hero_spot.position, Vector3(-8.40, FLOOR_Y + 0.40, -40.40), Vector3.UP)
	hero_spot.light_color = Color("#ffca82")
	hero_spot.light_energy = 26.0
	hero_spot.spot_range = 9.8
	hero_spot.spot_angle = 52.0
	hero_spot.spot_attenuation = 1.35
	hero_spot.spot_angle_attenuation = 2.2
	hero_spot.light_volumetric_fog_energy = 0.55
	hero_spot.shadow_enabled = true
	hero_spot.distance_fade_enabled = false
	lroot.add_child(hero_spot)
	_facility_lights.append({"light": hero_spot, "base": 26.0})

	# 3. Cold Siberian Winter Twilight AreaLight3D + Volumetric Shaft through West Frosted Entrance (exempt from brownout!)
	var portal_daylight: AreaLight3D = AreaLight3D.new()
	portal_daylight.name = "MainEntranceTwilightAreaLight"
	portal_daylight.position = Vector3(-14.22, FLOOR_Y + 1.85, PORTAL_Z_CENTER)
	portal_daylight.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	portal_daylight.area_size = Vector2(3.60, 2.60)
	portal_daylight.light_color = Color("#6baee6")
	portal_daylight.light_energy = 9.0
	portal_daylight.area_normalize_energy = true
	portal_daylight.area_range = 3.5
	portal_daylight.area_attenuation = 1.35
	portal_daylight.light_volumetric_fog_energy = 0.0
	portal_daylight.shadow_enabled = false
	lroot.add_child(portal_daylight)

	var winter_shaft: SpotLight3D = SpotLight3D.new()
	winter_shaft.name = "WestPortalWinterShaft"
	winter_shaft.position = Vector3(-14.20, FLOOR_Y + 2.65, PORTAL_Z_CENTER)
	winter_shaft.look_at_from_position(winter_shaft.position, Vector3(-10.20, FLOOR_Y + 0.10, PORTAL_Z_CENTER), Vector3.UP)
	winter_shaft.light_color = Color("#7bb8e8")
	winter_shaft.light_energy = 5.5
	winter_shaft.spot_range = 5.5
	winter_shaft.spot_angle = 44.0
	winter_shaft.spot_attenuation = 1.40
	winter_shaft.light_volumetric_fog_energy = 0.65
	winter_shaft.shadow_enabled = false
	lroot.add_child(winter_shaft)

	# 4. Sculpted Warm Chandelier Pools (balanced chiaroscuro + cozy Security Booth + Waiting Lounge + West Flank readability)
	var omni_specs: Array[Dictionary] = [
		{"name": "VestibuleWarmPool", "pos": Vector3(0.25, FLOOR_Y + 2.65, PORTAL_Z_CENTER), "col": Color("#ffc67c"), "e": 6.4, "r": 4.4, "vf": 0.0},
		{"name": "ChandPool_NW", "pos": Vector3(-12.05, FLOOR_Y + 3.35, -42.75), "col": Color("#ffbe70"), "e": 5.2, "r": 4.4, "vf": 0.0},
		{"name": "ChandPool_NC", "pos": Vector3(-7.80, FLOOR_Y + 3.35, -43.00), "col": Color("#ffc478"), "e": 4.8, "r": 3.4, "vf": 0.0},
		{"name": "ChandPool_NE", "pos": Vector3(-4.20, FLOOR_Y + 3.35, -43.00), "col": Color("#ffc274"), "e": 4.6, "r": 3.8, "vf": 0.0},
		{"name": "ChandPool_SW", "pos": Vector3(-12.05, FLOOR_Y + 3.35, -37.25), "col": Color("#ffbe70"), "e": 5.2, "r": 4.4, "vf": 0.0},
		{"name": "ChandPool_SC", "pos": Vector3(-7.80, FLOOR_Y + 3.35, -37.00), "col": Color("#ffc478"), "e": 4.8, "r": 3.4, "vf": 0.0},
		{"name": "ChandPool_SE", "pos": Vector3(-4.20, FLOOR_Y + 3.35, -37.00), "col": Color("#ffc274"), "e": 4.6, "r": 3.8, "vf": 0.0},
		{"name": "SecurityBoothInteriorLamp", "pos": Vector3(-7.80, FLOOR_Y + 1.98, -44.85), "col": Color("#ffab4c"), "e": 2.9, "r": 3.2, "vf": 0.0},
		{"name": "BoothBankerDeskLight", "pos": Vector3(-7.02, FLOOR_Y + 1.02, -44.81), "col": Color("#ffe29a"), "e": 2.4, "r": 1.6, "vf": 0.0},
		{"name": "HonorBoardWash", "pos": Vector3(-8.10, FLOOR_Y + 2.45, -34.25), "col": Color("#ffc46e"), "e": 7.0, "r": 4.1, "vf": 0.0},
		{"name": "LoungeWarmPool_W", "pos": Vector3(-11.45, FLOOR_Y + 2.55, -33.95), "col": Color("#ffbe70"), "e": 3.8, "r": 4.0, "vf": 0.0},
		{"name": "LoungeWarmPool_E", "pos": Vector3(-5.05, FLOOR_Y + 2.55, -33.95), "col": Color("#ffbe70"), "e": 3.8, "r": 4.0, "vf": 0.0},
		{"name": "IncidentBoardRedGlow", "pos": Vector3(-5.28, FLOOR_Y + 2.58, HALL_Z_MIN + 0.28), "col": Color("#ff3b30"), "e": 1.4, "r": 2.0, "vf": 0.0},
		{"name": "ArchwayWarmAccent", "pos": Vector3(-1.95, FLOOR_Y + 3.05, PORTAL_Z_CENTER), "col": Color("#ffb048"), "e": 2.8, "r": 4.5, "vf": 0.0},
	]
	for sp: Dictionary in omni_specs:
		var om: OmniLight3D = OmniLight3D.new()
		om.name = str(sp["name"])
		om.position = sp["pos"] as Vector3
		om.light_color = sp["col"] as Color
		var base_e: float = float(sp["e"])
		om.light_energy = base_e
		om.omni_range = float(sp["r"])
		om.omni_attenuation = 1.45
		om.light_volumetric_fog_energy = float(sp["vf"])
		om.shadow_enabled = false
		lroot.add_child(om)
		_facility_lights.append({"light": om, "base": base_e})
		if om.name == "VestibuleWarmPool":
			_flicker_light = om
			_flicker_base_energy = base_e


func _build_volumetrics_and_dust() -> void:
	var vroot: Node3D = Node3D.new()
	vroot.name = "LobbyVolumetricsAndDust"
	add_child(vroot)

	# 1. Cold Siberian Entry Draft Haze + Subtle Warm Chandelier Mist
	var west_fog: FogVolume = FogVolume.new()
	west_fog.name = "WestPortalColdDraftHaze"
	west_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	west_fog.size = Vector3(3.00, 2.80, 4.20)
	west_fog.position = Vector3(-13.35, FLOOR_Y + 1.55, PORTAL_Z_CENTER)
	var west_fog_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
		Color("#8abce0"),
		0.020,
		Vector3(0.22, 0.18, 0.22),
		Vector3(0.42, 0.36, 0.42),
		Vector3(0.018, 0.028, -0.010),
		Vector3(-0.016, 0.040, 0.014),
		Vector3(0.28, 0.26, 0.30),
		0.14,
		0.52,
		1.15,
		0.80,
		0.24,
		1.55
	)
	west_fog.material = west_fog_mat
	vroot.add_child(west_fog)
	_owned_fog_mats.append(west_fog_mat)

	# Note: single WestPortalColdDraftHaze FogVolume keeps Clustered VolumetricFog under 4K 60 FPS budget.

	# 2. Spotlight-Caught Cold & Golden Dust Motes
	if ResourceLoader.exists(PATH_DUST_MOTE_SHADER):
		var dsh: Shader = load(PATH_DUST_MOTE_SHADER) as Shader
		_dust_material = ShaderMaterial.new()
		_dust_material.shader = dsh
		_dust_material.set_shader_parameter("brightness", 0.28)

		var dquad: QuadMesh = QuadMesh.new()
		dquad.size = Vector2(1.0, 1.0)
		dquad.material = _dust_material

		var dust_specs: Array[Dictionary] = [
			{
				"name": "WestPortalColdDust",
				"pos": Vector3(-12.40, FLOOR_Y + 1.75, PORTAL_Z_CENTER),
				"ext": Vector3(1.80, 1.15, 2.30),
				"cnt": 28,
				"col": Color("#a8d4f5"),
				"grav": Vector3(0.016, 0.008, 0.0),
				"smin": 0.016,
				"smax": 0.034,
			},
			{
				"name": "FoyerChandelierDust",
				"pos": Vector3(-7.60, FLOOR_Y + 2.35, PORTAL_Z_CENTER),
				"ext": Vector3(3.40, 1.10, 3.20),
				"cnt": 34,
				"col": Color("#ffdc9e"),
				"grav": Vector3(0.005, 0.012, -0.004),
				"smin": 0.016,
				"smax": 0.032,
			},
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
			grad.colors = PackedColorArray([
				Color(col.r, col.g, col.b, 0.0),
				Color(col.r, col.g, col.b, 0.85),
				Color(col.r, col.g, col.b, 0.75),
				Color(col.r, col.g, col.b, 0.0),
			])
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
			pm.turbulence_noise_strength = 0.11
			pm.turbulence_noise_scale = 2.0
			pm.scale_min = float(ds["smin"])
			pm.scale_max = float(ds["smax"])
			pm.color_ramp = ramp
			gp.process_material = pm
			vroot.add_child(gp)
			_vfx_emitters.append(gp)


func _build_atmosphere_decals() -> void:
	var droot: Node3D = Node3D.new()
	droot.name = "LobbyWeatheringDecals"
	add_child(droot)

	var wear_tex: ImageTexture = _make_soft_patch_texture(0.11, 0.10, 0.085, 0.44)
	var slush_tex: ImageTexture = _make_soft_patch_texture(0.08, 0.09, 0.095, 0.56)
	var patina_tex: ImageTexture = _make_baseboard_patina_texture()
	_decal_textures.append_array([wear_tex, slush_tex, patina_tex])

	# 1. Winter Entry Slush / Damp Boot Track Inside Frosted Portal
	_spawn_decal(droot, "WestPortalWinterSlush", Vector3(-13.45, FLOOR_Y + 0.04, PORTAL_Z_CENTER), Vector3(2.40, 0.22, 2.20), Vector3.ZERO, slush_tex, 0.56)

	# 2. Terrazzo Foot-Traffic Scuff Lanes at Turnstiles, Waiting Benches & Elevator Vestibule
	for ti: int in range(3):
		var tz: float = [-42.10, -40.85, -39.40][ti]
		_spawn_decal(droot, "TurnstileWear_%d" % ti, Vector3(-7.80, FLOOR_Y + 0.04, tz), Vector3(2.20, 0.20, 0.72), Vector3.ZERO, wear_tex, 0.48)
	_spawn_decal(droot, "BenchWear_W", Vector3(-11.40, FLOOR_Y + 0.04, -34.70), Vector3(2.80, 0.20, 0.95), Vector3.ZERO, wear_tex, 0.46)
	_spawn_decal(droot, "BenchWear_E", Vector3(-4.80, FLOOR_Y + 0.04, -34.70), Vector3(2.80, 0.20, 0.95), Vector3.ZERO, wear_tex, 0.46)
	_spawn_decal(droot, "VestibuleEntryWear", Vector3(-0.30, FLOOR_Y + 0.04, PORTAL_Z_CENTER), Vector3(2.40, 0.20, 1.40), Vector3.ZERO, wear_tex, 0.42)

	# 3. Subtle Baseboard Floor-Wall Patina Strips ("clean men litt sliten")
	var wall_tides: Array[Dictionary] = [
		{"name": "BasePatina_N", "pos": Vector3(-8.20, FLOOR_Y + 0.13, HALL_Z_MIN + 0.02), "sz": Vector3(13.0, 0.26, 0.26), "rot": Vector3(90.0, 0.0, 0.0)},
		{"name": "BasePatina_S", "pos": Vector3(-8.20, FLOOR_Y + 0.13, HALL_Z_MAX - 0.02), "sz": Vector3(13.0, 0.26, 0.26), "rot": Vector3(90.0, 180.0, 0.0)},
		{"name": "BasePatina_W", "pos": Vector3(HALL_X_MIN + 0.02, FLOOR_Y + 0.13, -40.00), "sz": Vector3(13.4, 0.26, 0.26), "rot": Vector3(90.0, 90.0, 0.0)},
		{"name": "BasePatina_EN", "pos": Vector3(HALL_X_MAX - 0.18, FLOOR_Y + 0.13, -44.20), "sz": Vector3(5.0, 0.26, 0.26), "rot": Vector3(90.0, -90.0, 0.0)},
		{"name": "BasePatina_ES", "pos": Vector3(HALL_X_MAX - 0.18, FLOOR_Y + 0.13, -35.80), "sz": Vector3(5.0, 0.26, 0.26), "rot": Vector3(90.0, -90.0, 0.0)},
		{"name": "BasePatina_VestN", "pos": Vector3(0.30, FLOOR_Y + 0.13, VEST_Z_MIN + 0.02), "sz": Vector3(3.6, 0.26, 0.26), "rot": Vector3(90.0, 0.0, 0.0)},
		{"name": "BasePatina_VestS", "pos": Vector3(-0.52, FLOOR_Y + 0.13, VEST_Z_MAX - 0.02), "sz": Vector3(2.0, 0.26, 0.26), "rot": Vector3(90.0, 180.0, 0.0)},
	]
	for wt: Dictionary in wall_tides:
		_spawn_decal(droot, str(wt["name"]), wt["pos"] as Vector3, wt["sz"] as Vector3, wt["rot"] as Vector3, patina_tex, 0.50)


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
	d.distance_fade_begin = 48.0
	d.distance_fade_length = 12.0
	parent.add_child(d)
	_all_decals.append(d)


func _make_soft_patch_texture(r_c: float, g_c: float, b_c: float, peak_a: float) -> ImageTexture:
	var w: int = 128
	var h: int = 128
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for py: int in range(h):
		var v: float = (float(py) / float(h - 1)) * 2.0 - 1.0
		for px: int in range(w):
			var u: float = (float(px) / float(w - 1)) * 2.0 - 1.0
			var dist: float = sqrt(u * u + v * v)
			var n: float = 0.55 + 0.45 * sin(u * 13.0 + cos(v * 9.0)) * cos(v * 11.0)
			var a: float = clampf((1.0 - smoothstep(0.25, 0.98, dist)) * peak_a * n, 0.0, peak_a)
			img.set_pixel(px, py, Color(r_c, g_c, b_c, a))
	return ImageTexture.create_from_image(img)


func _make_baseboard_patina_texture() -> ImageTexture:
	var w: int = 256
	var h: int = 128
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for py: int in range(h):
		var vy: float = float(py) / float(h - 1)
		for px: int in range(w):
			var ux: float = float(px) / float(w - 1)
			var wave: float = 0.12 * sin(ux * TAU * 5.0) + 0.06 * cos(ux * TAU * 11.0 + 0.8)
			var edge: float = smoothstep(0.32 + wave, 0.96, vy)
			img.set_pixel(px, py, Color(0.08, 0.065, 0.055, clampf(edge * 0.48, 0.0, 0.52)))
	return ImageTexture.create_from_image(img)


func _build_spatial_audio() -> void:
	if Engine.is_editor_hint():
		return
	if DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	var aud_specs: Array[Dictionary] = [
		{"name": "LobbyBallastHum", "path": PATH_AUDIO_HUM, "pos": Vector3(-7.80, FLOOR_Y + 2.5, -42.00), "db": -21.0, "dist": 14.0, "pitch": 0.88},
		{"name": "GuardBoothFluorescentHum", "path": PATH_AUDIO_BOOTH_FLUOR, "pos": Vector3(-7.80, FLOOR_Y + 2.2, -45.00), "db": -23.0, "dist": 9.0, "pitch": 1.02},
		{"name": "SubfloorPlantRoomTone", "path": PATH_AUDIO_SUBFLOOR_TONE, "pos": Vector3(-8.00, FLOOR_Y + 0.3, -40.00), "db": -22.0, "dist": 16.0, "pitch": 0.85},
	]
	for sp: Dictionary in aud_specs:
		var p: String = str(sp["path"])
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
		"cast_iron": _mat_cast_iron_cad,
		"forged_steel": _mat_forged_steel_cad,
		"chrome_bezel": _mat_stainless_cad,
		"brass": _mat_brass_cad,
		"wood_walnut": _mat_walnut_cad,
		"wood_worn": _mat_wood_worn_cad,
		"enamel_cream": _mat_enamel_cream,
		"terrazzo_stone": _mat_marble_cad,
		"vinyl_burgundy": _mat_vinyl_burgundy,
		"velvet_crimson": _mat_velvet_crimson,
		"soil_dirt": _mat_soil,
		"bakelite": _mat_bakelite_cad,
		"alarm_red": _mat_alarm_red,
		"aged_paper": _mat_aged_paper,
		"plant_foliage": _mat_plant_foliage,
		"enamel_green_shade": _mat_green_shade,
		"glass_window": _mat_clear_glass,
		"glass_block_glow": _mat_glass_block,
		"lamp_bulb": _mat_opal_lamp,
		"led_green": _mat_led_green,
		"led_amber": _mat_led_amber,
		"led_red": _mat_led_red,
		"plaque_pad": _mat_plaque_pad,
		"cork_board": _mat_cork_board,
		"ceramic_white": _mat_ceramic_white,
		"coat_wool": _mat_coat_wool,
		"fur_ushanka": _mat_fur_ushanka,
		"hazard_yellow": _mat_hazard_yellow,
		"copper_pipe": _mat_copper_pipe,
		"coir_mat": _mat_coir_mat,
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
		"cast_iron": _mat_cast_iron_cad,
		"forged_steel": _mat_forged_steel_cad,
		"dark_steel": _mat_forged_steel_cad,
		"chrome": _mat_stainless_cad,
		"brass": _mat_brass_cad,
		"enamel_olive": _mat_enamel_cream,
		"enamel_cabinet": _mat_enamel_cream,
		"enamel_grey": _mat_forged_steel_cad,
		"bakelite": _mat_bakelite_cad,
		"alarm_red": _mat_alarm_red,
		"leather": _mat_vinyl_burgundy,
		"glass": _mat_clear_glass,
		"diffuser": _mat_opal_lamp,
		"phosphor": _mat_led_green,
	})
	_disable_all_shadows(inst)
	return inst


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


func _disable_all_shadows(node: Node) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_all_shadows(ch)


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
	is_small: bool = false,
	is_backlit: bool = false
) -> void:
	var root: Node3D = Node3D.new()
	root.name = p_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	_add_box(root, "PlaqueBevelFrame", Vector3(pw + 0.032, ph + 0.032, 0.012), Vector3.ZERO, _mat_brass)
	_add_box(root, "BackingPlate", Vector3(pw, ph, 0.015), Vector3(0.0, 0.0, 0.001), _mat_plaque)

	var r_mesh: CylinderMesh = CylinderMesh.new()
	r_mesh.radial_segments = 6
	r_mesh.rings = 1
	r_mesh.top_radius = 0.008
	r_mesh.bottom_radius = 0.008
	r_mesh.height = 0.008
	var rx: float = pw * 0.5 - 0.018
	var ry: float = ph * 0.5 - 0.018
	var riv_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	riv_mmi.name = "PlaqueRivetsMM"
	riv_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var riv_mm: MultiMesh = MultiMesh.new()
	riv_mm.transform_format = MultiMesh.TRANSFORM_3D
	riv_mm.mesh = r_mesh
	riv_mm.instance_count = 4
	var riv_basis: Basis = Basis(Vector3.RIGHT, deg_to_rad(90.0))
	for ri: int in range(4):
		var sx: float = -rx if (ri % 2 == 0) else rx
		var sy: float = ry if (ri < 2) else -ry
		riv_mm.set_instance_transform(ri, Transform3D(riv_basis, Vector3(sx, sy, 0.009)))
	riv_mmi.multimesh = riv_mm
	riv_mmi.material_override = _mat_brass
	root.add_child(riv_mmi)

	var t_lbl: Label3D = Label3D.new()
	t_lbl.name = "BacklitPlaqueTitle" if is_backlit else "PlaqueTitle"
	t_lbl.text = title_txt
	t_lbl.font = _get_eng_font() if use_kremlin else _get_cyr_font()
	t_lbl.font_size = 24 if is_small else 32
	var max_w_t: float = (pw * 0.88) / maxf(float(title_txt.length()) * (16.0 if is_small else 21.0), 1.0)
	t_lbl.pixel_size = clampf(minf(ph * 0.010, max_w_t), 0.00042, 0.0028)
	t_lbl.modulate = title_col
	t_lbl.outline_size = 0
	t_lbl.position = Vector3(0.0, ph * 0.16 if not sub_txt.is_empty() else 0.0, 0.010)
	root.add_child(t_lbl)

	if not sub_txt.is_empty():
		var s_lbl: Label3D = Label3D.new()
		s_lbl.name = "BacklitPlaqueSub" if is_backlit else "PlaqueSub"
		s_lbl.text = sub_txt
		s_lbl.font = _get_cyr_font()
		s_lbl.font_size = 18 if is_small else 24
		var max_w_s: float = (pw * 0.90) / maxf(float(sub_txt.length()) * (11.5 if is_small else 15.0), 1.0)
		s_lbl.pixel_size = clampf(minf(ph * 0.0075, max_w_s), 0.00036, 0.0020)
		s_lbl.modulate = Color("#cfc6aa") if is_backlit else Color("#e6dec3")
		s_lbl.outline_size = 0
		s_lbl.position = Vector3(0.0, -ph * 0.22, 0.010)
		root.add_child(s_lbl)


func _add_world_uv_box(parent: Node3D, m_name: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var faces: Array[Array] = [
		[Vector3(0.0, 1.0, 0.0), Vector3(-hx, hy, -hz), Vector3(hx, hy, -hz), Vector3(hx, hy, hz), Vector3(-hx, hy, hz), "xz"],
		[Vector3(0.0, -1.0, 0.0), Vector3(-hx, -hy, hz), Vector3(hx, -hy, hz), Vector3(hx, -hy, -hz), Vector3(-hx, -hy, -hz), "xz"],
		[Vector3(0.0, 0.0, 1.0), Vector3(-hx, hy, hz), Vector3(hx, hy, hz), Vector3(hx, -hy, hz), Vector3(-hx, -hy, hz), "xy"],
		[Vector3(0.0, 0.0, -1.0), Vector3(hx, hy, -hz), Vector3(-hx, hy, -hz), Vector3(-hx, -hy, -hz), Vector3(hx, -hy, -hz), "xy"],
		[Vector3(1.0, 0.0, 0.0), Vector3(hx, hy, hz), Vector3(hx, hy, -hz), Vector3(hx, -hy, -hz), Vector3(hx, -hy, hz), "zy"],
		[Vector3(-1.0, 0.0, 0.0), Vector3(-hx, hy, -hz), Vector3(-hx, hy, hz), Vector3(-hx, -hy, hz), Vector3(-hx, -hy, -hz), "zy"],
	]
	for fc: Array in faces:
		var nrm: Vector3 = fc[0] as Vector3
		var mode: String = str(fc[5])
		var quad: Array[Vector3] = [fc[1] as Vector3, fc[2] as Vector3, fc[3] as Vector3, fc[4] as Vector3]
		var uvs: Array[Vector2] = []
		for vtx: Vector3 in quad:
			var wp: Vector3 = pos + vtx
			if mode == "xz":
				uvs.append(Vector2(wp.x, wp.z))
			elif mode == "xy":
				uvs.append(Vector2(wp.x, -wp.y))
			else:
				uvs.append(Vector2(wp.z, -wp.y))
		for idx: int in [0, 1, 2, 0, 2, 3]:
			st.set_normal(nrm)
			st.set_uv(uvs[idx])
			st.add_vertex(quad[idx])
	st.generate_tangents()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	mi.mesh = st.commit()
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
	var cyl: CylinderShape3D = CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	cs.shape = cyl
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


func get_west_door_open_frac() -> float:
	return _west_door_open_frac


func set_west_doors_open_immediate(frac: float) -> void:
	if _west_door_tween != null and _west_door_tween.is_valid():
		_west_door_tween.kill()
	_west_door_tween = null
	_west_door_dragging = false
	_west_door_open_frac = clampf(frac, 0.0, 1.0)
	_apply_west_door_rotation()


func is_dragging() -> bool:
	return _west_door_dragging


func cancel_drag() -> void:
	if _west_door_dragging:
		_end_west_door_drag()


func _apply_west_door_rotation() -> void:
	var open_deg: float = lerpf(0.0, WEST_DOOR_MAX_DEG, _west_door_open_frac) * _west_door_swing_sign
	if is_instance_valid(_west_door_north_pivot):
		_west_door_north_pivot.rotation_degrees.y = -90.0 - open_deg
	if is_instance_valid(_west_door_south_pivot):
		_west_door_south_pivot.rotation_degrees.y = 90.0 + open_deg


func _compute_west_door_away_swing_sign() -> float:
	var op: CharacterBody3D = _find_operator_player()
	if op == null or not is_instance_valid(_west_door_north_pivot):
		return 1.0
	var par: Node3D = _west_door_north_pivot.get_parent() as Node3D
	var par_xf: Transform3D = par.global_transform if par != null else Transform3D.IDENTITY
	var leaf_mid_local: Vector3 = Vector3(0.54, 0.0, 0.0)
	var pos_out: Vector3 = par_xf * (_west_door_north_pivot.position + Basis(Vector3.UP, deg_to_rad(-125.0)) * leaf_mid_local)
	var pos_in: Vector3 = par_xf * (_west_door_north_pivot.position + Basis(Vector3.UP, deg_to_rad(-55.0)) * leaf_mid_local)
	var p_pos: Vector3 = op.global_position
	var d_out: float = Vector2(pos_out.x - p_pos.x, pos_out.z - p_pos.z).length_squared()
	var d_in: float = Vector2(pos_in.x - p_pos.x, pos_in.z - p_pos.z).length_squared()
	return 1.0 if d_out >= d_in else -1.0


func _is_player_overlapping_west_leaf(col_body: CollisionObject3D, op: CharacterBody3D) -> bool:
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


func _set_west_door_leaf_solid(solid: bool) -> void:
	var target_layer: int = ((1 << 0) | (1 << 1)) if solid else (1 << 1)
	for body: CollisionObject3D in [_west_door_north_collider, _west_door_south_collider]:
		if body != null and is_instance_valid(body):
			body.collision_layer = target_layer


func _request_restore_west_door_solid() -> void:
	var op: CharacterBody3D = _find_operator_player()
	if _is_player_overlapping_west_leaf(_west_door_north_collider, op) or _is_player_overlapping_west_leaf(_west_door_south_collider, op):
		_west_door_wants_solid = true
		_set_west_door_leaf_solid(false)
	else:
		_west_door_wants_solid = false
		_set_west_door_leaf_solid(true)


func _setup_west_door_audio(parent: Node3D) -> void:
	if Engine.is_editor_hint():
		return
	if DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	if ResourceLoader.exists(PATH_DOOR_UNLATCH_SFX):
		_west_door_unlatch_sfx = load(PATH_DOOR_UNLATCH_SFX) as AudioStream
	if ResourceLoader.exists(PATH_DOOR_SLAM_SFX):
		_west_door_slam_sfx = load(PATH_DOOR_SLAM_SFX) as AudioStream
	_west_door_sfx_player = AudioStreamPlayer3D.new()
	_west_door_sfx_player.name = "WestDoorSFXPlayer"
	_west_door_sfx_player.position = Vector3(-14.70, FLOOR_Y + 1.25, PORTAL_Z_CENTER)
	_west_door_sfx_player.max_distance = 18.0
	_west_door_sfx_player.volume_db = -3.0
	_west_door_sfx_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	parent.add_child(_west_door_sfx_player)


func _play_west_door_sfx(stream: AudioStream, vol_db: float = -3.0, pitch: float = 1.0) -> void:
	if Engine.is_editor_hint() or stream == null or not is_instance_valid(_west_door_sfx_player):
		return
	if not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	_west_door_sfx_player.stream = stream
	_west_door_sfx_player.volume_db = vol_db
	_west_door_sfx_player.pitch_scale = pitch
	_west_door_sfx_player.play()


func _find_operator_player() -> CharacterBody3D:
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	var root: Node = tree.current_scene
	if root == null:
		return null
	return root.get_node_or_null("OperatorPlayer") as CharacterBody3D


func _is_west_door_target(obj: Object) -> bool:
	if obj == null:
		return false
	return obj == _west_door_north_collider or obj == _west_door_south_collider


func _is_player_blocking_west_doors() -> bool:
	var op: CharacterBody3D = _find_operator_player()
	if op == null:
		return false
	var p: Vector3 = op.global_position
	return p.y >= FLOOR_Y - 0.5 and p.y <= FLOOR_Y + 2.8 and absf(p.x - (-14.70)) <= 0.65 and absf(p.z - PORTAL_Z_CENTER) <= 1.25


func toggle_west_doors() -> void:
	if not is_instance_valid(_west_door_north_pivot) or not is_instance_valid(_west_door_south_pivot):
		return
	if _west_door_tween != null and _west_door_tween.is_valid():
		_west_door_tween.kill()
	_west_door_dragging = false
	var opening: bool = _west_door_open_frac < 0.35
	if not opening and _is_player_blocking_west_doors():
		return
	if opening and _west_door_open_frac < 0.08:
		_west_door_swing_sign = _compute_west_door_away_swing_sign()
	_west_door_wants_solid = false
	_set_west_door_leaf_solid(false)
	var target_frac: float = (WEST_DOOR_DEFAULT_DEG / WEST_DOOR_MAX_DEG) if opening else 0.0
	_west_door_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if opening else Tween.EASE_IN)
	_west_door_tween.tween_method(_set_west_door_frac_tween, _west_door_open_frac, target_frac, 0.72)
	if opening:
		_play_west_door_sfx(_west_door_unlatch_sfx, -2.5, 1.08)
	else:
		_west_door_tween.tween_callback(_play_west_door_sfx.bind(_west_door_slam_sfx, -4.0, 1.15))
	_west_door_tween.tween_callback(_request_restore_west_door_solid)


func _set_west_door_frac_tween(frac: float) -> void:
	_west_door_open_frac = clampf(frac, 0.0, 1.0)
	_apply_west_door_rotation()


func _raycast_west_door(screen_pos: Vector2, max_dist: float) -> Object:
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
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * max_dist
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	var op: CharacterBody3D = _find_operator_player()
	if op != null:
		query.exclude = [op.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.get("collider")


func _compute_west_door_screen_dir() -> Vector2:
	var vp: Viewport = get_viewport()
	if vp == null:
		return Vector2(-1.0, 0.0)
	var cam: Camera3D = vp.get_camera_3d()
	if cam == null:
		return Vector2(-1.0, 0.0)
	var open_world_dir: Vector3 = Vector3(-_west_door_swing_sign, 0.0, 0.0)
	var cam_right: Vector3 = cam.global_transform.basis.x
	var cam_fwd: Vector3 = -cam.global_transform.basis.z
	var dir2d: Vector2 = Vector2(open_world_dir.dot(cam_right), -open_world_dir.dot(cam_fwd))
	if dir2d.length_squared() < 0.0001:
		return Vector2(-1.0, 0.0)
	return dir2d.normalized()


func _begin_west_door_drag() -> void:
	if _west_door_tween != null and _west_door_tween.is_valid():
		_west_door_tween.kill()
	if _west_door_open_frac < 0.08:
		_west_door_swing_sign = _compute_west_door_away_swing_sign()
	_west_door_wants_solid = false
	_set_west_door_leaf_solid(false)
	_west_door_dragging = true
	_west_door_drag_screen_dir = _compute_west_door_screen_dir()
	_play_west_door_sfx(_west_door_unlatch_sfx, -4.5, 1.10)


func _update_west_door_drag(relative: Vector2) -> void:
	var live_dir: Vector2 = _compute_west_door_screen_dir()
	_west_door_drag_screen_dir = _west_door_drag_screen_dir.lerp(live_dir, 0.25).normalized()
	var delta_frac: float = relative.dot(_west_door_drag_screen_dir) / WEST_DOOR_DRAG_PIXELS
	var min_frac: float = 0.55 if (_is_player_blocking_west_doors() and _west_door_open_frac >= 0.52) else 0.0
	_west_door_open_frac = clampf(_west_door_open_frac + delta_frac, min_frac, 1.0)
	_apply_west_door_rotation()


func _end_west_door_drag() -> void:
	_west_door_dragging = false
	var target_frac: float = _west_door_open_frac
	if _west_door_open_frac < 0.16:
		target_frac = 0.0
	elif _west_door_open_frac > 0.88:
		target_frac = WEST_DOOR_DEFAULT_DEG / WEST_DOOR_MAX_DEG
	_west_door_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_west_door_tween.tween_method(_set_west_door_frac_tween, _west_door_open_frac, target_frac, 0.26)
	if target_frac <= 0.01:
		_west_door_tween.tween_callback(_play_west_door_sfx.bind(_west_door_slam_sfx, -4.5, 1.15))
	_west_door_tween.tween_callback(_request_restore_west_door_solid)


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return
	if not is_instance_valid(_west_door_north_collider):
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return

	if event.is_action_pressed("interact"):
		var ray_pos: Vector2 = vp.get_visible_rect().size * 0.5
		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			ray_pos = vp.get_mouse_position()
		if _is_west_door_target(_raycast_west_door(ray_pos, WEST_DOOR_INTERACT_RANGE_M)):
			toggle_west_doors()
			vp.set_input_as_handled()
			return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var screen_pos: Vector2 = mb.position
				if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
					screen_pos = vp.get_visible_rect().size * 0.5
				if _is_west_door_target(_raycast_west_door(screen_pos, WEST_DOOR_INTERACT_RANGE_M)):
					_begin_west_door_drag()
					vp.set_input_as_handled()
					return
			elif _west_door_dragging:
				_end_west_door_drag()
				vp.set_input_as_handled()
				return
	elif event is InputEventMouseMotion and _west_door_dragging:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_west_door_drag(mm.relative)
		vp.set_input_as_handled()


class _LobbyDisplayDrawer extends Control:
	var _font: Font
	var _cyr_font: Font
	var _channel: int = 0
	var _sim_t: float = 0.0

	func _init(f: Font = null, cf: Font = null, ch: int = 0) -> void:
		_font = f
		_cyr_font = cf
		_channel = ch
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_sim_time(t: float) -> void:
		_sim_t = t
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var f: Font = _font if _font != null else ThemeDB.fallback_font
		var cf: Font = _cyr_font if _cyr_font != null else f

		if _channel == 0:
			# Guard Booth Shift Roster & KGB Dark-Humor Ticker CRT (320x200)
			var bg: Color = Color("#06140c")
			var fg: Color = Color("#33ff66")
			var amb: Color = Color("#ffb000")
			draw_rect(Rect2(0.0, 0.0, w, h), bg, true)
			draw_rect(Rect2(5.0, 5.0, w - 10.0, h - 10.0), Color("#1b4d2e"), false, 2.0)
			draw_string(f, Vector2(14.0, 26.0), "KGB CHECKPOINT  //  SECTOR 84", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, fg)
			draw_string(f, Vector2(14.0, 54.0), "NIGHT SHIFT: 00:00 - 08:00", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#e6dec3"))
			draw_string(f, Vector2(14.0, 78.0), "OPERATOR: KRISTIANOV  [LVL 2]", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, fg)
			draw_string(f, Vector2(14.0, 102.0), "INSPECTOR: OLEG       [LVL 3]", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, amb)
			draw_string(f, Vector2(14.0, 128.0), "DOSIMETER CAP: 3.6 R/HR (OPTIMAL)", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, amb)
			draw_string(f, Vector2(14.0, 152.0), "GLOWING BOOTS = HIGH MORALE", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, fg)
			draw_string(f, Vector2(14.0, h - 14.0), "MELTDOWN IS PROPAGANDA", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ff2a2a") if int(_sim_t * 2.0) % 2 == 0 else fg)
		elif _channel == 1:
			# Institutional Soviet Velvet & Gold Board of Honor (DOSKA POCHETA, 512x320)
			draw_rect(Rect2(0.0, 0.0, w, h), Color("#461614"), true)
			draw_rect(Rect2(10.0, 10.0, w - 20.0, h - 20.0), Color("#d4a43e"), false, 3.0)
			draw_rect(Rect2(16.0, 16.0, w - 32.0, 44.0), Color("#631d19"), true)
			draw_string(f, Vector2(36.0, 46.0), "BOARD OF HONOR  //  SECTOR 84 STAKHANOVITES", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#f2d06b"))

			var cards: Array[Array] = [
				["CHIEF ENGINEER", "KOMRAD KRISTIANOV", "IGNORED 14 ALARMS", "#33ff66"],
				["SENIOR INSPECTOR", "KOMRAD OLEG", "99.9% FORGERIES BURNED", "#ffb000"],
				["AI MAINFRAME", "K.O.M.R.A.D.-84", "ZERO FAULTS (SELF-AUDIT)", "#e6dec3"],
			]
			for ci: int in range(cards.size()):
				var cx: float = 28.0 + float(ci) * 156.0
				draw_rect(Rect2(cx, 78.0, 144.0, 180.0), Color("#2c1110"), true)
				draw_rect(Rect2(cx, 78.0, 144.0, 180.0), Color("#b88a32"), false, 2.0)
				draw_rect(Rect2(cx + 22.0, 92.0, 100.0, 74.0), Color("#d8cfa8"), true)
				draw_circle(Vector2(cx + 72.0, 122.0), 16.0, Color("#40352c"))
				draw_rect(Rect2(cx + 50.0, 142.0, 44.0, 22.0), Color("#40352c"), true)
				draw_string(f, Vector2(cx + 10.0, 188.0), str(cards[ci][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#e6dec3"))
				draw_string(f, Vector2(cx + 10.0, 212.0), str(cards[ci][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#f2d06b"))
				draw_string(f, Vector2(cx + 8.0, 238.0), str(cards[ci][2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(str(cards[ci][3])))

			draw_rect(Rect2(24.0, h - 46.0, w - 48.0, 28.0), Color("#260c0b"), true)
			draw_string(f, Vector2(36.0, h - 26.0), "DAYS WITHOUT MELTDOWN: 9999* (*RESET LOCKED BY KGB)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#e6dec3"))
		elif _channel >= 2 and _channel <= 6:
			_draw_propaganda_poster(w, h, f, cf, _channel)
		else:
			_draw_incident_counter(w, h, f, cf)

	func _draw_propaganda_poster(w: float, h: float, f: Font, cf: Font, ch: int) -> void:
		var cream: Color = Color("#dfd3b0")
		var red: Color = Color("#b31e19")
		var dark: Color = Color("#181614")
		var gold: Color = Color("#d99d2b")
		var phos: Color = Color("#26b850")

		draw_rect(Rect2(0.0, 0.0, w, h), cream, true)
		draw_rect(Rect2(8.0, 8.0, w - 16.0, h - 16.0), dark, false, 4.0)
		draw_rect(Rect2(14.0, 14.0, w - 28.0, h - 28.0), red, false, 2.0)

		if ch == 2:
			# Poster 1: "MELTDOWN IS PROPAGANDA!" Constructivist Sunburst & RBMK Core
			draw_rect(Rect2(18.0, 18.0, w - 36.0, 62.0), red, true)
			draw_string(f, Vector2(26.0, 44.0), "MELTDOWN IS", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, cream)
			draw_string(f, Vector2(26.0, 68.0), "PROPAGANDA!", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, gold)
			var ctr: Vector2 = Vector2(w * 0.5, 196.0)
			for ri: int in range(8):
				var a0: float = -PI + float(ri) * 0.39
				var pts: PackedVector2Array = PackedVector2Array([
					ctr,
					ctr + Vector2(cos(a0), sin(a0)) * 105.0,
					ctr + Vector2(cos(a0 + 0.18), sin(a0 + 0.18)) * 105.0,
				])
				draw_polygon(pts, PackedColorArray([red if ri % 2 == 0 else gold]))
			draw_circle(ctr, 52.0, dark)
			draw_circle(ctr, 42.0, cream)
			for gx: int in range(-2, 3):
				for gy: int in range(-2, 3):
					draw_rect(Rect2(ctr.x + float(gx) * 12.0 - 4.0, ctr.y + float(gy) * 12.0 - 4.0, 8.0, 8.0), phos if (gx + gy) % 2 == 0 else red, true)
			draw_rect(Rect2(18.0, 282.0, w - 36.0, 60.0), dark, true)
			draw_string(cf, Vector2(26.0, 304.0), "РАСПЛАВЛЕНИЕ — ПРОПАГАНДА!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, gold)
			draw_string(cf, Vector2(26.0, 322.0), "EXCESS CORE HEAT IS", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
			draw_string(cf, Vector2(26.0, 336.0), "ENTHUSIASTIC FISSION!", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
		elif ch == 3:
			# Poster 2: "3.6 ROENTGEN: OPTIMAL!" Constructivist Analog Geiger Dial
			draw_rect(Rect2(18.0, 18.0, w - 36.0, 66.0), dark, true)
			draw_string(f, Vector2(26.0, 46.0), "3.6 ROENTGEN:", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, gold)
			draw_string(f, Vector2(26.0, 72.0), "NOT GREAT, OPTIMAL!", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, cream)
			draw_polygon(PackedVector2Array([Vector2(18.0, 92.0), Vector2(w - 18.0, 150.0), Vector2(w - 18.0, 270.0), Vector2(18.0, 212.0)]), PackedColorArray([red]))
			var dctr: Vector2 = Vector2(w * 0.5, 196.0)
			draw_circle(dctr, 64.0, dark)
			draw_circle(dctr, 54.0, cream)
			draw_arc(dctr, 42.0, -PI * 0.85, -PI * 0.15, 20, dark, 4.0)
			draw_arc(dctr, 42.0, -PI * 0.35, -PI * 0.15, 10, red, 6.0)
			draw_line(dctr, dctr + Vector2(cos(-PI * 0.16), sin(-PI * 0.16)) * 46.0, red, 4.0)
			draw_circle(dctr, 8.0, gold)
			draw_string(f, Vector2(dctr.x - 18.0, dctr.y + 30.0), "3.6 R", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, dark)
			draw_rect(Rect2(18.0, 282.0, w - 36.0, 60.0), dark, true)
			draw_string(cf, Vector2(24.0, 304.0), "ШКАЛА 3.6 — ПОЛНАЯ НОРМА!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, gold)
			draw_string(cf, Vector2(24.0, 322.0), "HIGHER NUMBERS ARE CIA", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
			draw_string(cf, Vector2(24.0, 336.0), "OPTICAL HALLUCINATIONS.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
		elif ch == 4:
			# Poster 3: "TRUST K.O.M.R.A.D.-84!" Phosphor CRT All-Seeing Eye
			draw_rect(Rect2(18.0, 18.0, w - 36.0, 62.0), dark, true)
			draw_string(f, Vector2(26.0, 44.0), "TRUST MAINFRAME", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, phos)
			draw_string(f, Vector2(26.0, 70.0), "K.O.M.R.A.D.-84!", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, gold)
			draw_rect(Rect2(24.0, 96.0, w - 48.0, 168.0), Color("#0b1f12"), true)
			draw_rect(Rect2(34.0, 106.0, w - 68.0, 148.0), phos, false, 3.0)
			draw_circle(Vector2(w * 0.5, 172.0), 46.0, red)
			draw_circle(Vector2(w * 0.5, 172.0), 26.0, Color("#0b1f12"))
			draw_circle(Vector2(w * 0.5, 172.0), 11.0, phos)
			draw_string(f, Vector2(46.0, 244.0), "FLOOR 3 OBSERVES ALL", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, gold)
			draw_rect(Rect2(18.0, 282.0, w - 36.0, 60.0), red, true)
			draw_string(cf, Vector2(24.0, 304.0), "ВЕРЬТЕ ЭВМ КОМРАД-84!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, gold)
			draw_string(cf, Vector2(24.0, 322.0), "BLUE CHERENKOV GLOW IS", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
			draw_string(cf, Vector2(24.0, 336.0), "CAPITALIST DISINFORMATION.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
		elif ch == 5:
			# Poster 4: "ONE SHIFT! ZERO EXITS!" Constructivist Worker Silhouette
			draw_rect(Rect2(18.0, 18.0, w - 36.0, 64.0), red, true)
			draw_string(f, Vector2(26.0, 46.0), "FULFILL THE PLAN", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, cream)
			draw_string(f, Vector2(26.0, 72.0), "IN ONE NIGHT SHIFT!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, gold)
			draw_polygon(PackedVector2Array([Vector2(30.0, 272.0), Vector2(128.0, 104.0), Vector2(226.0, 272.0)]), PackedColorArray([gold]))
			draw_rect(Rect2(88.0, 170.0, 80.0, 102.0), dark, true)
			draw_circle(Vector2(128.0, 146.0), 24.0, dark)
			draw_rect(Rect2(162.0, 116.0, 16.0, 140.0), red, true)
			draw_rect(Rect2(160.0, 112.0, 20.0, 18.0), phos, true)
			draw_rect(Rect2(18.0, 282.0, w - 36.0, 60.0), dark, true)
			draw_string(cf, Vector2(24.0, 304.0), "АЗ-5 ТОЛЬКО ПО ФОРМЕ 84-Б!", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, gold)
			draw_string(cf, Vector2(24.0, 322.0), "SLEEPING AT THE CONSOLE IS", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
			draw_string(cf, Vector2(24.0, 336.0), "TREASON AGAINST THE KILOWATT.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
		else:
			# Poster 5: "SMILE! KGB CAMERA #06" Security Vestibule Reminder
			draw_rect(Rect2(18.0, 18.0, w - 36.0, 64.0), dark, true)
			draw_string(f, Vector2(26.0, 44.0), "CITIZEN! PRESENT", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, cream)
			draw_string(f, Vector2(26.0, 72.0), "YOUR PROPUSK PASS!", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ff3b30"))
			draw_circle(Vector2(w * 0.5, 186.0), 70.0, red)
			draw_circle(Vector2(w * 0.5, 186.0), 54.0, cream)
			draw_rect(Rect2(58.0, 166.0, w - 116.0, 40.0), dark, true)
			draw_string(f, Vector2(70.0, 194.0), "[APPROVED?]", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, gold)
			draw_rect(Rect2(18.0, 282.0, w - 36.0, 60.0), dark, true)
			draw_string(cf, Vector2(24.0, 304.0), "КГБ БДИТ • ПРЕДЪЯВИТЕ ПРОПУСК", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, gold)
			draw_string(cf, Vector2(24.0, 322.0), "UNREPORTED RADIATION SICKNESS", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
			draw_string(cf, Vector2(24.0, 336.0), "DEDUCTED FROM CANTEEN PAY.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)

	func _draw_incident_counter(w: float, h: float, f: Font, cf: Font) -> void:
		draw_rect(Rect2(0.0, 0.0, w, h), Color("#151916"), true)
		draw_rect(Rect2(8.0, 8.0, w - 16.0, h - 16.0), Color("#8c6b26"), false, 2.0)
		draw_rect(Rect2(14.0, 14.0, w - 28.0, 34.0), Color("#731614"), true)
		draw_string(f, Vector2(28.0, 38.0), "DAYS WITHOUT NUCLEAR INCIDENT", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#f2d06b"))

		for di: int in range(4):
			var dx: float = 44.0 + float(di) * 76.0
			draw_rect(Rect2(dx, 60.0, 64.0, 78.0), Color("#0b0c0b"), true)
			draw_rect(Rect2(dx, 60.0, 64.0, 78.0), Color("#4f544f"), false, 2.0)
			draw_line(Vector2(dx + 2.0, 99.0), Vector2(dx + 62.0, 99.0), Color("#232623"), 2.0)
			draw_string(f, Vector2(dx + 18.0, 114.0), "0", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color("#e6dec3"))

		# Hand-taped tilted aged paper note slapped over the 0 0 0 0 flip digits!
		draw_set_transform(Vector2(140.0, 82.0), -0.09, Vector2.ONE)
		draw_rect(Rect2(0.0, 0.0, 198.0, 58.0), Color("#e6dec3"), true)
		draw_rect(Rect2(0.0, 0.0, 198.0, 58.0), Color("#63573f"), false, 2.0)
		draw_rect(Rect2(-12.0, -6.0, 34.0, 14.0), Color("#b31e19"), true)
		draw_rect(Rect2(174.0, 48.0, 34.0, 14.0), Color("#b31e19"), true)
		draw_string(f, Vector2(12.0, 26.0), "9 9 9 9  DAYS!", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#b31e19"))
		draw_string(cf, Vector2(12.0, 48.0), "[VERIFIED - NOTHING BURNING]", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#141414"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		draw_rect(Rect2(14.0, h - 38.0, w - 28.0, 26.0), Color("#0f1210"), true)
		draw_string(cf, Vector2(24.0, h - 20.0), "MINATOM OFFICIAL RECORD: THERE IS NO GRAPHITE ON THE ROOF", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("#33ff66"))
