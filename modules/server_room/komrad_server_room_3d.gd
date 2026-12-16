@tool
class_name KomradServerRoom3D
extends Node3D

## Floor 3 (Y = +15.00m) K.O.M.R.A.D.-84 Soviet AI Mainframe Cathedral & Retro-Futuristic Techno-Nest.
## Replaces the compact 14m room with a monumental 30m x 26m x 8.4m Brutalist Computer Cathedral:
##   - Security Entry Vestibule aligned 1:1 with Sector84Elevator3D & Sector84Stairwell3D
##   - 30m x 26m x 8.4m Cathedral Mainframe Hall w/ Poly Haven 2K rubber_tiles, concrete_wall_008,
##     painted_concrete_02, box_profile_metal_sheet, rusty_metal_grid & brown_leather PBR
##   - Elevated Perimeter Steel Inspection Catwalk Balcony (Y = +19.35m) w/ 2 walkable steel staircases
##   - Real recessed subfloor cable trenches + circular Core moat covered by iron grates
##   - Monumental 7.60m K.O.M.R.A.D.-84 Octagonal Core Tower w/ spinning ferrite rotor & 4 giant Eye CRTs
##   - 16 orbiting EC-5017 Magnetic Tape Racks (32 animated spinning tape reels)
##   - 4 Manned Diagnostic Consoles + 2 EC-7012 Punch-Card Sorter Workstations w/ Draped Jacket Chairs
##   - West Cybernetics & Peaceful Atom Bronze Bust Monument flanked by Organic Potted Ferns
##   - 4 Freon Cryo-Chiller Units, 6 Floor Cable-Octopus Hubs, 10 Overhead Cable-Ladder Arches & 6 Gimbal CRT Rigs
##   - Tri-tone Forward+ Chiaroscuro lighting (native AreaLight3D CRT bounce, ReflectionProbe, FogVolumes, zero-leak audio)
##   - 100% analytical Jolt BoxShape3D / CylinderShape3D collision proxies (ZERO trimesh)

const FLOOR_Y: float = 15.00
const PORTAL_Z_MIN: float = -40.62
const PORTAL_Z_MAX: float = -39.38
const PORTAL_Z_CENTER: float = -40.00
const PORTAL_WIDTH: float = 1.24
const PORTAL_HEIGHT: float = 2.38

const VEST_X_MIN: float = -1.60
const VEST_X_MAX: float = 2.20
const VEST_Z_MIN: float = -42.50
const VEST_Z_MAX: float = -37.50
const VEST_HEIGHT: float = 3.60

const HALL_X_MIN: float = -31.60
const HALL_X_MAX: float = -1.60
const HALL_Z_MIN: float = -53.00
const HALL_Z_MAX: float = -27.00
const HALL_HEIGHT: float = 8.40
const BALCONY_Y_OFFSET: float = 4.35
const BALCONY_WIDTH: float = 2.00

const CORE_CENTER: Vector3 = Vector3(-16.60, FLOOR_Y, -40.00)

const PATH_CORE_GLB: String = "res://assets/models/server_room/komrad_mainframe_core_tower.glb"
const PATH_TAPE_RACK_GLB: String = "res://assets/models/server_room/komrad_tape_drive_rack.glb"
const PATH_CRT_CLUSTER_GLB: String = "res://assets/models/server_room/komrad_crt_terminal_cluster.glb"
const PATH_CABLE_ARCH_GLB: String = "res://assets/models/server_room/komrad_cable_nest_arch.glb"
const PATH_CRYO_CHILLER_GLB: String = "res://assets/models/server_room/komrad_cryo_chiller_unit.glb"
const PATH_SUSP_RIG_GLB: String = "res://assets/models/server_room/komrad_suspended_monitor_rig.glb"

const PATH_FERN_GLB: String = "res://assets/models/server_room/komrad_organic_potted_fern.glb"
const PATH_RUBBER_PLANT_GLB: String = "res://assets/models/server_room/komrad_organic_rubber_plant.glb"
const PATH_SERVICE_CART_GLB: String = "res://assets/models/server_room/komrad_oscilloscope_service_cart.glb"
const PATH_BUST_GLB: String = "res://assets/models/server_room/komrad_cybernetics_bust_pedestal.glb"
const PATH_DRAPED_CHAIR_GLB: String = "res://assets/models/server_room/komrad_draped_operator_jacket_chair.glb"
const PATH_PUNCH_SORTER_GLB: String = "res://assets/models/server_room/komrad_punchcard_sorter_station.glb"
const PATH_CABLE_PILE_GLB: String = "res://assets/models/server_room/komrad_organic_cable_bundle_pile.glb"

const PATH_LSP_LAMP_GLB: String = "res://assets/models/shared/soviet_lsp_fluorescent_lamp.glb"
const PATH_CAGE_LAMP_GLB: String = "res://assets/models/shared/soviet_bulkhead_cage_lamp.glb"
const PATH_TASH_PHONE_GLB: String = "res://assets/models/shared/soviet_tash1319_wall_phone.glb"
const PATH_PK4_HYDRANT_GLB: String = "res://assets/models/shared/soviet_fire_hydrant_pk4.glb"
const PATH_SHO4_BREAKER_GLB: String = "res://assets/models/shared/soviet_breaker_cabinet_sho4.glb"
const PATH_CLOCK_GLB: String = "res://assets/models/shared/soviet_analog_wall_clock.glb"
const PATH_FIRE_STATION_GLB: String = "res://assets/models/shared/soviet_fire_station_kit.glb"
const PATH_RAD_BOARD_GLB: String = "res://assets/models/shared/soviet_radiation_safety_board.glb"
const PATH_MAINT_BOARD_GLB: String = "res://assets/models/shared/soviet_maintenance_schedule_board.glb"
const PATH_APTECHKA_GLB: String = "res://assets/models/shared/soviet_first_aid_aptechka.glb"

# Poly Haven 1K/2K CC0 PBR maps (strictly nor_gl + arm ORM)
const PATH_RUBBER_DIFF: String = "res://assets/materials/polyhaven/rubber_tiles/rubber_tiles_diff_2k.png"
const PATH_RUBBER_NOR: String = "res://assets/materials/polyhaven/rubber_tiles/rubber_tiles_nor_gl_2k.png"
const PATH_RUBBER_ARM: String = "res://assets/materials/polyhaven/rubber_tiles/rubber_tiles_arm_2k.png"

const PATH_WALL_DIFF: String = "res://assets/materials/polyhaven/concrete_wall_008/concrete_wall_008_diff_2k.png"
const PATH_WALL_NOR: String = "res://assets/materials/polyhaven/concrete_wall_008/concrete_wall_008_nor_gl_2k.png"
const PATH_WALL_ARM: String = "res://assets/materials/polyhaven/concrete_wall_008/concrete_wall_008_arm_2k.png"

const PATH_DADO_DIFF: String = "res://assets/materials/polyhaven/painted_concrete_02/painted_concrete_02_diff_2k.png"
const PATH_DADO_NOR: String = "res://assets/materials/polyhaven/painted_concrete_02/painted_concrete_02_nor_gl_2k.png"
const PATH_DADO_ARM: String = "res://assets/materials/polyhaven/painted_concrete_02/painted_concrete_02_arm_2k.png"

const PATH_BOX_METAL_DIFF: String = "res://assets/materials/polyhaven/box_profile_metal_sheet/box_profile_metal_sheet_diff_1k.png"
const PATH_BOX_METAL_NOR: String = "res://assets/materials/polyhaven/box_profile_metal_sheet/box_profile_metal_sheet_nor_gl_1k.png"
const PATH_BOX_METAL_ARM: String = "res://assets/materials/polyhaven/box_profile_metal_sheet/box_profile_metal_sheet_arm_1k.png"

const PATH_GRID_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_grid/rusty_metal_grid_diff_1k.png"
const PATH_GRID_NOR: String = "res://assets/materials/polyhaven/rusty_metal_grid/rusty_metal_grid_nor_gl_1k.png"
const PATH_GRID_ARM: String = "res://assets/materials/polyhaven/rusty_metal_grid/rusty_metal_grid_arm_1k.png"

const PATH_LEATHER_DIFF: String = "res://assets/materials/polyhaven/brown_leather/brown_leather_diff_1k.png"
const PATH_LEATHER_NOR: String = "res://assets/materials/polyhaven/brown_leather/brown_leather_nor_gl_1k.png"
const PATH_LEATHER_ARM: String = "res://assets/materials/polyhaven/brown_leather/brown_leather_arm_1k.png"

const PATH_METAL02_NOR: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_METAL02_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"

const PATH_MARBLE_DIFF: String = "res://assets/materials/polyhaven/marble_01/marble_01_diff_2k.png"
const PATH_MARBLE_NOR: String = "res://assets/materials/polyhaven/marble_01/marble_01_nor_gl_2k.png"
const PATH_MARBLE_ARM: String = "res://assets/materials/polyhaven/marble_01/marble_01_arm_2k.png"

const PATH_SOIL_DIFF: String = "res://assets/materials/polyhaven/park_dirt/park_dirt_diff_1k.png"
const PATH_SOIL_NOR: String = "res://assets/materials/polyhaven/park_dirt/park_dirt_nor_gl_1k.png"
const PATH_SOIL_ARM: String = "res://assets/materials/polyhaven/park_dirt/park_dirt_arm_1k.png"

const PATH_FLOOR_SHADER: String = "res://modules/server_room/shaders/server_raised_tile_floor.gdshader"
const PATH_WALL_SHADER: String = "res://modules/server_room/shaders/server_brutalist_wall.gdshader"
const PATH_CABINET_SHADER: String = "res://modules/server_room/shaders/server_enamel_cabinet.gdshader"
const PATH_LEAF_SHADER: String = "res://modules/lobby/shaders/lobby_botanical_leaf.gdshader"

const PATH_CORR_STRIPE_MAT: String = "res://modules/turbine_hall/materials/corridor_stripe_ochre.tres"
const PATH_CAST_IRON_MAT: String = "res://modules/turbine_hall/materials/doorframe_cast_iron.tres"
const PATH_STEEL_TRIM_MAT: String = "res://modules/turbine_hall/materials/doorframe_gunmetal_trim.tres"
const PATH_BAKELITE_MAT: String = "res://modules/turbine_hall/materials/industrial_bakelite.tres"
const PATH_BRASS_MAT: String = "res://modules/turbine_hall/materials/industrial_brass_aged.tres"
const PATH_STAINLESS_MAT: String = "res://modules/turbine_hall/materials/industrial_stainless_brushed.tres"
const PATH_PLAQUE_MAT: String = "res://modules/turbine_hall/materials/industrial_enamel_plaque.tres"
const PATH_CHEVRON_MAT: String = "res://modules/turbine_hall/materials/door_hazard_chevron.tres"
const PATH_GLASS_MAT: String = "res://modules/turbine_hall/materials/door_armored_glass.tres"

const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_DUST_MOTE_SHADER: String = "res://modules/turbine_hall/shaders/dust_mote_soft.gdshader"
const PATH_AUDIO_HUM: String = "res://assets/audio/reactor_hall/corridor_fluorescent_hum_50hz_loop.wav"
const PATH_AUDIO_DRONE: String = "res://assets/audio/reactor_hall/rbmk_core_coolant_drone_loop.wav"
const PATH_AUDIO_CRYO_HISS: String = "res://assets/audio/turbine_hall/steam_relief_hiss_loop.wav"
const PATH_AUDIO_ROOM_TONE: String = "res://assets/audio/reactor_hall/reactor_hall_room_tone_loop.wav"
const PATH_AUDIO_TAPE_WHINE: String = "res://assets/audio/turbine_hall/k500_bearing_whine_loop.wav"

var _mat_floor: Material
var _mat_wall: Material
var _mat_wall_uv: Material
var _mat_ceiling: Material
var _mat_rib: Material
var _mat_dado: Material
var _mat_acoustic_wall: Material
var _mat_stripe: Material
var _mat_grate: Material
var _mat_cast_iron: Material
var _mat_cast_iron_cad: Material
var _mat_forged_steel: Material
var _mat_forged_steel_cad: Material
var _mat_olive_cad: Material
var _mat_bakelite: Material
var _mat_bakelite_cad: Material
var _mat_brass: Material
var _mat_brass_cad: Material
var _mat_stainless: Material
var _mat_stainless_cad: Material
var _mat_plaque: Material
var _mat_chevron: Material
var _mat_glass: Material
var _mat_vinyl_brown: Material
var _mat_marble: Material
var _mat_soil: Material
var _mat_plant_foliage: Material

var _mat_copper: StandardMaterial3D
var _mat_ceramic: StandardMaterial3D
var _mat_cable: StandardMaterial3D
var _mat_alarm_red: StandardMaterial3D
var _mat_aged_paper: StandardMaterial3D
var _mat_bronze_statue: StandardMaterial3D
var _mat_core_phosphor: StandardMaterial3D
var _mat_led_green: StandardMaterial3D
var _mat_led_amber: StandardMaterial3D
var _mat_lamp_bulb: StandardMaterial3D
var _mat_trench_bed: StandardMaterial3D
var _mat_rubber_ramp: StandardMaterial3D
var _mat_clear_bay_glass: StandardMaterial3D
var _mat_safety_chart: StandardMaterial3D

var _eng_font: Font
var _cyr_font: SystemFont

var _core_rotor: Node3D
var _tape_reels: Array[Dictionary] = []
var _rack_cable_tops: Array[Vector3] = []
var _crt_entries: Array[Dictionary] = []
var _crt_materials: Array[StandardMaterial3D] = []
var _owned_materials: Array[Material] = []
var _owned_textures: Array[Texture2D] = []
var _owned_fog_mats: Array[ShaderMaterial] = []
var _vfx_emitters: Array[GPUParticles3D] = []
var _all_decals: Array[Decal] = []
var _decal_textures: Array[Texture2D] = []
var _server_occluders: Array[OccluderInstance3D] = []
var _dust_material: ShaderMaterial = null
var _flicker_light: Light3D = null
var _flicker_base_energy: float = 0.0
var _core_pulse_omni: OmniLight3D = null
var _core_pulse_base_energy: float = 11.0
var _core_undergrate_omni: OmniLight3D = null
var _arch_crimson_omni: OmniLight3D = null
var _facility_lights: Array[Dictionary] = []
var _audio_players: Array[AudioStreamPlayer3D] = []

var _anim_time: float = 0.0
var _crt_redraw_acc: float = 0.0
var _proxy_count: int = 0
var _static_body: StaticBody3D


func _ready() -> void:
	_rebuild_server_room()


func _exit_tree() -> void:
	for ap: AudioStreamPlayer3D in _audio_players:
		if is_instance_valid(ap):
			ap.stop()
			ap.stream = null
	_audio_players.clear()

	for gp: GPUParticles3D in _vfx_emitters:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.process_material = null
			gp.draw_pass_1 = null
	_vfx_emitters.clear()

	for fm: ShaderMaterial in _owned_fog_mats:
		if fm != null:
			fm.set_shader_parameter("noise_tex", null)
	_owned_fog_mats.clear()

	for dc: Decal in _all_decals:
		if is_instance_valid(dc):
			dc.texture_albedo = null
			dc.texture_orm = null
			dc.texture_normal = null
	_all_decals.clear()
	_decal_textures.clear()
	for occ: OccluderInstance3D in _server_occluders:
		if is_instance_valid(occ):
			occ.occluder = null
	_server_occluders.clear()
	_dust_material = null
	_flicker_light = null
	_flicker_base_energy = 0.0
	_core_pulse_omni = null
	_core_undergrate_omni = null
	_arch_crimson_omni = null

	for entry: Dictionary in _crt_entries:
		var vp: SubViewport = entry.get("vp") as SubViewport
		if is_instance_valid(vp):
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for dm: StandardMaterial3D in _crt_materials:
		if dm != null:
			dm.albedo_texture = null
			dm.emission_texture = null
	_crt_materials.clear()
	_crt_entries.clear()
	_tape_reels.clear()
	_rack_cable_tops.clear()
	_facility_lights.clear()
	for om: Material in _owned_materials:
		if om is ShaderMaterial:
			var sm: ShaderMaterial = om as ShaderMaterial
			sm.set_shader_parameter("albedo_tex", null)
			sm.set_shader_parameter("normal_tex", null)
			sm.set_shader_parameter("arm_tex", null)
	_owned_materials.clear()
	_owned_textures.clear()
	Sector84MeshBatcher.cleanup_batches(self)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	if not is_visible_in_tree():
		return
	_anim_time += delta

	if is_instance_valid(_core_rotor):
		_core_rotor.rotate_y(delta * 0.42)

	for reel: Dictionary in _tape_reels:
		var nd: Node3D = reel.get("node") as Node3D
		if not is_instance_valid(nd):
			continue
		var phase: float = float(reel.get("phase", 0.0))
		var base_spd: float = float(reel.get("speed", 1.8))
		var burst: float = sin(_anim_time * 1.15 + phase)
		var spd: float = base_spd * (1.35 if burst > 0.25 else (-0.85 if burst < -0.55 else 0.20))
		nd.rotate_z(delta * spd)

	_crt_redraw_acc += delta
	if _crt_redraw_acc >= 0.30 or _anim_time < 0.25:
		var first_pass: bool = _anim_time < 0.25
		if _crt_redraw_acc >= 0.30:
			_crt_redraw_acc = 0.0
		for entry: Dictionary in _crt_entries:
			var ch_num: int = int(entry.get("ch", 0))
			if ch_num >= 4 and not first_pass:
				continue
			var drawer: _ServerCRTDrawer = entry.get("drawer") as _ServerCRTDrawer
			var vp: SubViewport = entry.get("vp") as SubViewport
			if is_instance_valid(drawer) and is_instance_valid(vp):
				drawer.set_sim_time(_anim_time)
				vp.render_target_update_mode = SubViewport.UPDATE_ONCE

	var active_cam: Camera3D = get_viewport().get_camera_3d()
	var on_floor3: bool = active_cam != null and active_cam.global_position.y >= 13.5
	if on_floor3:
		var redline: bool = false
		var fac_mw: float = 33.3
		if is_instance_valid(GameState):
			redline = GameState.is_redline() or GameState.get_alert_level() >= Sector84Types.AlertLevel.REDLINE
			fac_mw = GameState.facility_mw
		var core_col: Color = Color("#ff2a2a") if redline else Color("#33ff66")
		var pulse_spd: float = 4.2 if redline else 1.45

		if is_instance_valid(_core_pulse_omni):
			_core_pulse_omni.light_color = core_col
			_core_pulse_omni.light_energy = _core_pulse_base_energy * (0.88 + 0.14 * sin(_anim_time * pulse_spd))
		if is_instance_valid(_core_undergrate_omni):
			_core_undergrate_omni.light_color = core_col
			_core_undergrate_omni.light_energy = 5.4 * (0.90 + 0.12 * sin(_anim_time * pulse_spd + 0.6))
		if is_instance_valid(_arch_crimson_omni):
			_arch_crimson_omni.light_energy = 2.6 * (0.84 + 0.16 * sin(_anim_time * (5.4 if redline else 2.1)))
		if is_instance_valid(_flicker_light):
			if fac_mw <= 0.5:
				_flicker_light.light_energy = 0.0
			else:
				var mw_factor: float = clampf(fac_mw / 33.3, 0.15, 1.0)
				var cycle: float = fmod(_anim_time, 6.8)
				var dip: float = 0.42 if (cycle > 5.4 and cycle < 5.65) else (0.70 if (cycle > 5.75 and cycle < 5.90) else 1.0)
				var ripple: float = 0.92 + 0.08 * sin(_anim_time * 29.0) * cos(_anim_time * 11.3)
				_flicker_light.light_energy = _flicker_base_energy * mw_factor * dip * ripple


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func _rebuild_server_room() -> void:
	for ap: AudioStreamPlayer3D in _audio_players:
		if is_instance_valid(ap):
			ap.stop()
			ap.stream = null
	for gp: GPUParticles3D in _vfx_emitters:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.process_material = null
			gp.draw_pass_1 = null
	for fm: ShaderMaterial in _owned_fog_mats:
		if fm != null:
			fm.set_shader_parameter("noise_tex", null)
	for dc: Decal in _all_decals:
		if is_instance_valid(dc):
			dc.texture_albedo = null
			dc.texture_orm = null
			dc.texture_normal = null
	for occ: OccluderInstance3D in _server_occluders:
		if is_instance_valid(occ):
			occ.occluder = null

	for ch: Node in get_children():
		ch.queue_free()

	_tape_reels.clear()
	_rack_cable_tops.clear()
	_crt_entries.clear()
	_crt_materials.clear()
	_owned_materials.clear()
	_owned_textures.clear()
	_owned_fog_mats.clear()
	_vfx_emitters.clear()
	_all_decals.clear()
	_decal_textures.clear()
	_server_occluders.clear()
	_dust_material = null
	_flicker_light = null
	_flicker_base_energy = 0.0
	_core_pulse_omni = null
	_core_undergrate_omni = null
	_arch_crimson_omni = null
	_facility_lights.clear()
	_audio_players.clear()
	_proxy_count = 0
	_core_rotor = null

	_init_materials()

	_static_body = StaticBody3D.new()
	_static_body.name = "ServerRoomCollisionBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	_build_crt_channels()
	_build_vestibule_and_shell()
	_build_architectural_millwork_and_dressing()
	_build_catwalk_balcony_and_stairs()
	_build_recessed_cable_trenches()
	_build_core_mainframe()
	_build_tape_rack_rings()
	_build_diagnostic_consoles()
	_build_cryo_chillers()
	_build_organic_and_livedin_zones()
	_build_techno_nest_canopy()
	_build_server_occluders()
	_build_lighting_and_probe()
	_build_volumetrics_and_dust()
	_build_atmosphere_decals()
	_build_spatial_audio()

	var batch_excl: Array[Node] = []
	if is_instance_valid(_core_rotor):
		batch_excl.append(_core_rotor)
	for reel: Dictionary in _tape_reels:
		var r_nd: Node = reel.get("node") as Node
		if is_instance_valid(r_nd):
			batch_excl.append(r_nd)
	Sector84MeshBatcher.batch_static_primitives(self, batch_excl, 20.0)
	Sector84MeshBatcher.batch_static_array_meshes(self, batch_excl, 20.0)


func _init_materials() -> void:
	_mat_stripe = _load_mat(PATH_CORR_STRIPE_MAT, Color("#8c5e18"))
	_mat_cast_iron = _load_mat(PATH_CAST_IRON_MAT, Color("#181b1c"))
	_mat_forged_steel = _load_mat(PATH_STEEL_TRIM_MAT, Color("#3a4042"))
	_mat_bakelite = _load_mat(PATH_BAKELITE_MAT, Color("#141414"))
	_mat_brass = _load_mat(PATH_BRASS_MAT, Color("#8a6a2a"))
	_mat_stainless = _load_mat(PATH_STAINLESS_MAT, Color("#9ba3a6"))
	_mat_plaque = _load_mat(PATH_PLAQUE_MAT, Color("#151b18"))
	_mat_chevron = _load_mat(PATH_CHEVRON_MAT, Color("#ffb000"))
	_mat_glass = _load_mat(PATH_GLASS_MAT, Color("#60857a"))

	# 1. Poly Haven Raised Anti-Static Rubber-Tile Floor Shader (2K rubber_tiles)
	if ResourceLoader.exists(PATH_FLOOR_SHADER) and ResourceLoader.exists(PATH_RUBBER_DIFF):
		var fsh: Shader = load(PATH_FLOOR_SHADER) as Shader
		var fmat: ShaderMaterial = ShaderMaterial.new()
		fmat.shader = fsh
		fmat.set_shader_parameter("albedo_tex", load(PATH_RUBBER_DIFF) as Texture2D)
		if ResourceLoader.exists(PATH_RUBBER_NOR):
			fmat.set_shader_parameter("normal_tex", load(PATH_RUBBER_NOR) as Texture2D)
		if ResourceLoader.exists(PATH_RUBBER_ARM):
			fmat.set_shader_parameter("arm_tex", load(PATH_RUBBER_ARM) as Texture2D)
		fmat.set_shader_parameter("core_center_xz", Vector2(CORE_CENTER.x, CORE_CENTER.z))
		_owned_materials.append(fmat)
		_mat_floor = fmat
	else:
		_mat_floor = _make_pbr_mat("ServerFloorFallback", PATH_RUBBER_DIFF, PATH_RUBBER_NOR, PATH_RUBBER_ARM, Color("#242927"), Vector3(0.85, 0.85, 0.85), 0.65, 0.08, true, true)

	# 2. Poly Haven Brutalist Cast-Concrete Wall Shader (2K concrete_wall_008)
	if ResourceLoader.exists(PATH_WALL_SHADER) and ResourceLoader.exists(PATH_WALL_DIFF):
		var wsh: Shader = load(PATH_WALL_SHADER) as Shader
		var wmat: ShaderMaterial = ShaderMaterial.new()
		wmat.shader = wsh
		wmat.set_shader_parameter("albedo_tex", load(PATH_WALL_DIFF) as Texture2D)
		if ResourceLoader.exists(PATH_WALL_NOR):
			wmat.set_shader_parameter("normal_tex", load(PATH_WALL_NOR) as Texture2D)
		if ResourceLoader.exists(PATH_WALL_ARM):
			wmat.set_shader_parameter("arm_tex", load(PATH_WALL_ARM) as Texture2D)
		wmat.set_shader_parameter("floor_y", FLOOR_Y)
		wmat.set_shader_parameter("ceiling_h", HALL_HEIGHT)
		_owned_materials.append(wmat)
		_mat_wall = wmat
		_mat_wall_uv = wmat
	else:
		_mat_wall = _make_pbr_mat("ServerWallFallback", PATH_WALL_DIFF, PATH_WALL_NOR, PATH_WALL_ARM, Color("#3a403c"), Vector3(0.28, 0.28, 0.28), 0.86, 0.02, true, true)
		_mat_wall_uv = _mat_wall

	_mat_ceiling = _make_pbr_mat("ServerCeilingConcrete", PATH_WALL_DIFF, PATH_WALL_NOR, PATH_WALL_ARM, Color("#2a312e"), Vector3(0.24, 0.24, 0.24), 0.90, 0.02, true, true)
	_mat_rib = _make_pbr_mat("ServerConcreteRib", PATH_WALL_DIFF, PATH_WALL_NOR, PATH_WALL_ARM, Color("#353e39"), Vector3(0.35, 0.35, 0.35), 0.84, 0.04, true, true)
	_mat_dado = _make_pbr_mat("ServerPaintedDado", PATH_DADO_DIFF, PATH_DADO_NOR, PATH_DADO_ARM, Color("#5a7d6a"), Vector3(0.45, 0.45, 0.45), 0.76, 0.03, false, false)
	_mat_acoustic_wall = _make_pbr_mat("ServerAcousticPanel", PATH_BOX_METAL_DIFF, PATH_BOX_METAL_NOR, PATH_BOX_METAL_ARM, Color("#3a4842"), Vector3(0.55, 0.55, 0.55), 0.48, 0.62, false, false)
	_mat_grate = _make_pbr_mat("ServerTrenchGrate", PATH_GRID_DIFF, PATH_GRID_NOR, PATH_GRID_ARM, Color("#4a5357"), Vector3(1.80, 1.80, 1.80), 0.46, 0.84, false, false)

	# 3. Poly Haven CAD Metal & Organic Materials for Blender 5.3 GLBs
	_mat_cast_iron_cad = _make_pbr_mat("ServerCastIronCAD", "", PATH_METAL02_NOR, PATH_METAL02_ARM, Color("#1a1e20"), Vector3(0.8, 0.8, 0.8), 0.52, 0.80, false, false)
	_mat_forged_steel_cad = _make_pbr_mat("ServerForgedSteelCAD", "", PATH_METAL02_NOR, PATH_METAL02_ARM, Color("#3e4548"), Vector3(0.8, 0.8, 0.8), 0.38, 0.86, false, false)
	_mat_brass_cad = _make_pbr_mat("ServerBrassCAD", "", PATH_METAL02_NOR, PATH_METAL02_ARM, Color("#9c782c"), Vector3(0.9, 0.9, 0.9), 0.34, 0.88, false, false)
	_mat_stainless_cad = _make_pbr_mat("ServerStainlessCAD", "", PATH_METAL02_NOR, PATH_METAL02_ARM, Color("#aeb6b8"), Vector3(0.9, 0.9, 0.9), 0.24, 0.92, false, false)
	_mat_bakelite_cad = _make_pbr_mat("ServerBakeliteCAD", "", PATH_METAL02_NOR, PATH_METAL02_ARM, Color("#141414"), Vector3(1.1, 1.1, 1.1), 0.32, 0.06, false, false, false)

	if ResourceLoader.exists(PATH_CABINET_SHADER) and ResourceLoader.exists(PATH_METAL02_NOR):
		var csh: Shader = load(PATH_CABINET_SHADER) as Shader
		var omat: ShaderMaterial = ShaderMaterial.new()
		omat.shader = csh
		omat.set_shader_parameter("normal_tex", load(PATH_METAL02_NOR) as Texture2D)
		if ResourceLoader.exists(PATH_METAL02_ARM):
			omat.set_shader_parameter("arm_tex", load(PATH_METAL02_ARM) as Texture2D)
		omat.set_shader_parameter("floor_y", FLOOR_Y)
		_owned_materials.append(omat)
		_mat_olive_cad = omat
	else:
		_mat_olive_cad = _make_pbr_mat("ServerOliveCabinetCAD", "", PATH_METAL02_NOR, PATH_METAL02_ARM, Color("#24352c"), Vector3(0.8, 0.8, 0.8), 0.48, 0.26, false, false)

	_mat_vinyl_brown = _make_pbr_mat("ServerOperatorLeather", PATH_LEATHER_DIFF, PATH_LEATHER_NOR, PATH_LEATHER_ARM, Color("#563626"), Vector3(1.8, 1.8, 1.8), 0.62, 0.02, false, false)
	_mat_marble = _make_pbr_mat("ServerMarblePlinth", PATH_MARBLE_DIFF, PATH_MARBLE_NOR, PATH_MARBLE_ARM, Color("#4c524d"), Vector3(0.6, 0.6, 0.6), 0.42, 0.03, false, false)
	_mat_soil = _make_pbr_mat("ServerFernSoil", PATH_SOIL_DIFF, PATH_SOIL_NOR, PATH_SOIL_ARM, Color("#543d2c"), Vector3(1.6, 1.6, 1.6), 0.95, 0.0, false, false)

	if ResourceLoader.exists(PATH_LEAF_SHADER):
		var lsh: Shader = load(PATH_LEAF_SHADER) as Shader
		var lmat: ShaderMaterial = ShaderMaterial.new()
		lmat.shader = lsh
		_owned_materials.append(lmat)
		_mat_plant_foliage = lmat
	else:
		_mat_plant_foliage = _make_std_mat("ServerFernFoliage", Color("#2a4d2c"), 0.02, 0.38)

	_mat_copper = _make_std_mat("CopperBus", Color("#b85d2d"), 0.90, 0.28)
	_mat_ceramic = _make_std_mat("CeramicWhite", Color("#cfc7b4"), 0.05, 0.36)
	_mat_cable = _make_std_mat("CableJacket", Color("#111315"), 0.08, 0.70)
	_mat_alarm_red = _make_std_mat("AlarmRed", Color("#9c1816"), 0.20, 0.38)
	_mat_aged_paper = _make_std_mat("AgedTractorPaper", Color("#e6dec3"), 0.0, 0.86)
	_mat_bronze_statue = _make_pbr_mat("CyberneticsBronze", "", PATH_METAL02_NOR, PATH_METAL02_ARM, Color("#805f2d"), Vector3(1.1, 1.1, 1.1), 0.34, 0.84, false, false)
	_mat_trench_bed = _make_std_mat("TrenchBed", Color("#111714"), 0.16, 0.68)
	_mat_rubber_ramp = _make_std_mat("CableRampRubber", Color("#181b1a"), 0.06, 0.82)

	_mat_core_phosphor = StandardMaterial3D.new()
	_mat_core_phosphor.albedo_color = Color("#24b855")
	_mat_core_phosphor.emission_enabled = true
	_mat_core_phosphor.emission = Color("#33ff66")
	_mat_core_phosphor.emission_energy_multiplier = 2.6
	_mat_core_phosphor.roughness = 0.22
	_owned_materials.append(_mat_core_phosphor)

	_mat_led_green = StandardMaterial3D.new()
	_mat_led_green.albedo_color = Color("#26cc55")
	_mat_led_green.emission_enabled = true
	_mat_led_green.emission = Color("#33ff66")
	_mat_led_green.emission_energy_multiplier = 2.2
	_owned_materials.append(_mat_led_green)

	_mat_led_amber = StandardMaterial3D.new()
	_mat_led_amber.albedo_color = Color("#cc8814")
	_mat_led_amber.emission_enabled = true
	_mat_led_amber.emission = Color("#ffb000")
	_mat_led_amber.emission_energy_multiplier = 2.0
	_owned_materials.append(_mat_led_amber)

	_mat_lamp_bulb = StandardMaterial3D.new()
	_mat_lamp_bulb.albedo_color = Color("#dfe8d2")
	_mat_lamp_bulb.emission_enabled = true
	_mat_lamp_bulb.emission = Color("#cfe8c0")
	_mat_lamp_bulb.emission_energy_multiplier = 2.4
	_owned_materials.append(_mat_lamp_bulb)

	_mat_clear_bay_glass = StandardMaterial3D.new()
	_mat_clear_bay_glass.resource_name = "TapeBayClearGlass"
	_mat_clear_bay_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_clear_bay_glass.albedo_color = Color(0.72, 0.90, 0.82, 0.16)
	_mat_clear_bay_glass.roughness = 0.08
	_mat_clear_bay_glass.metallic = 0.05
	_mat_clear_bay_glass.cull_mode = BaseMaterial3D.CULL_BACK
	_owned_materials.append(_mat_clear_bay_glass)

	_mat_safety_chart = StandardMaterial3D.new()
	_mat_safety_chart.resource_name = "SovietSafetyChart"
	_mat_safety_chart.albedo_texture = _make_safety_chart_texture()
	_mat_safety_chart.roughness = 0.72
	_mat_safety_chart.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_owned_materials.append(_mat_safety_chart)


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
	if not p_diff.is_empty() and ResourceLoader.exists(p_diff):
		m.albedo_texture = load(p_diff) as Texture2D
	if use_normal_and_ao and not p_nor.is_empty() and ResourceLoader.exists(p_nor):
		m.normal_enabled = true
		m.normal_scale = 0.85
		m.normal_texture = load(p_nor) as Texture2D
	if not p_arm.is_empty() and ResourceLoader.exists(p_arm):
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


func _build_crt_channels() -> void:
	var specs: Array[Dictionary] = [
		{"ch": 0, "w": 512, "h": 320, "tint": Color("#33ff66"), "energy": 1.45},
		{"ch": 1, "w": 320, "h": 200, "tint": Color("#33ff66"), "energy": 1.35},
		{"ch": 2, "w": 320, "h": 200, "tint": Color("#ffb000"), "energy": 1.30},
		{"ch": 3, "w": 320, "h": 200, "tint": Color("#33ff66"), "energy": 1.35},
		{"ch": 4, "w": 256, "h": 360, "tint": Color("#f2e4c4"), "energy": 0.62},
		{"ch": 5, "w": 256, "h": 360, "tint": Color("#d8f2dc"), "energy": 0.62},
		{"ch": 6, "w": 256, "h": 360, "tint": Color("#f2e4c4"), "energy": 0.62},
		{"ch": 7, "w": 256, "h": 360, "tint": Color("#f2e4c4"), "energy": 0.62},
	]
	for sp: Dictionary in specs:
		var ch_idx: int = int(sp["ch"])
		var vp: SubViewport = SubViewport.new()
		vp.name = "KomradCRTVP_%d" % ch_idx
		vp.size = Vector2i(int(sp["w"]), int(sp["h"]))
		vp.transparent_bg = false
		vp.disable_3d = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(vp)

		var drawer: _ServerCRTDrawer = _ServerCRTDrawer.new(_get_eng_font(), _get_cyr_font(), ch_idx)
		drawer.name = "CRTDrawer_%d" % ch_idx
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
		_crt_entries.append({"ch": ch_idx, "vp": vp, "drawer": drawer, "mat": mat})


func _build_vestibule_and_shell() -> void:
	var arch: Node3D = Node3D.new()
	arch.name = "ServerRoomArchitecture"
	add_child(arch)

	# 1. Security Entry Vestibule (X = -1.60..+2.20, Z = -42.50..-37.50, H = 3.60m)
	var v_wx: float = VEST_X_MAX - VEST_X_MIN  # 3.80m
	var v_cx: float = (VEST_X_MIN + VEST_X_MAX) * 0.5  # 0.30m
	var v_wz: float = VEST_Z_MAX - VEST_Z_MIN  # 5.00m
	var v_cz: float = (VEST_Z_MIN + VEST_Z_MAX) * 0.5  # -40.00m

	_add_world_uv_box(arch, "VestibuleFloorSlab", Vector3(v_wx + 0.02, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz), _mat_floor)
	_add_box_proxy("VestibuleFloorProxy", Vector3(v_wx + 0.04, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz))
	_add_world_uv_box(arch, "VestibuleCeilingSlab", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz), _mat_ceiling)
	_add_box_proxy("VestibuleCeilProxy", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz))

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

	# Vestibule props (leaving Z=-41.20..-38.80 100% clear for QAElevatorTest!)
	_spawn_shared_prop(arch, "VestSho4Breaker", PATH_SHO4_BREAKER_GLB, Vector3(0.75, FLOOR_Y, VEST_Z_MIN + 0.02), Vector3.ZERO)
	_spawn_shared_prop(arch, "VestTashPhone", PATH_TASH_PHONE_GLB, Vector3(1.55, FLOOR_Y + 1.48, VEST_Z_MIN + 0.02), Vector3.ZERO)
	_spawn_shared_prop(arch, "VestPk4Hydrant", PATH_PK4_HYDRANT_GLB, Vector3(-0.65, FLOOR_Y, VEST_Z_MAX - 0.02), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(arch, "VestAnalogClock", PATH_CLOCK_GLB, Vector3(-0.05, FLOOR_Y + 2.45, VEST_Z_MAX - 0.02), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(arch, "VestLspLamp", PATH_LSP_LAMP_GLB, Vector3(0.35, FLOOR_Y + VEST_HEIGHT - 0.02, PORTAL_Z_CENTER), Vector3(0.0, 90.0, 0.0))

	# 2. Monumental Security Partition Wall at X = -1.60 with wide 4.20m x 3.40m Armored Archway
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN  # 26.0m
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5  # -40.0m
	var arch_z0: float = -42.10
	var arch_z1: float = -37.90
	var arch_h: float = 3.40
	var pwall_x: float = HALL_X_MAX  # -1.60

	for seg: Array in [["N", HALL_Z_MIN, arch_z0], ["S", arch_z1, HALL_Z_MAX]]:
		var stag: String = str(seg[0])
		var z0: float = float(seg[1])
		var z1: float = float(seg[2])
		var len_z: float = z1 - z0
		var cz: float = (z0 + z1) * 0.5
		_add_world_uv_box(arch, "PartitionWall_%s" % stag, Vector3(0.36, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz), _mat_wall)
		_add_box_proxy("PartitionProxy_%s" % stag, Vector3(0.36, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz))
		_add_world_uv_box(arch, "PartitionDado_%s" % stag, Vector3(0.03, 1.80, len_z - 0.04), Vector3(pwall_x - 0.195, FLOOR_Y + 0.902, cz), _mat_dado)
		_add_box(arch, "PartitionStripe_%s" % stag, Vector3(0.034, 0.09, len_z - 0.04), Vector3(pwall_x - 0.197, FLOOR_Y + 1.855, cz), _mat_stripe)

	var p_lintel_h: float = HALL_HEIGHT - arch_h
	_add_world_uv_box(arch, "PartitionHeader", Vector3(0.36, p_lintel_h, arch_z1 - arch_z0), Vector3(pwall_x, FLOOR_Y + arch_h + p_lintel_h * 0.5, PORTAL_Z_CENTER), _mat_wall)
	_add_box_proxy("PartitionHeaderProxy", Vector3(0.36, p_lintel_h, arch_z1 - arch_z0), Vector3(pwall_x, FLOOR_Y + arch_h + p_lintel_h * 0.5, PORTAL_Z_CENTER))

	_add_box(arch, "ArchSteelJambN", Vector3(0.46, arch_h, 0.18), Vector3(pwall_x, FLOOR_Y + arch_h * 0.5, arch_z0 + 0.07), _mat_cast_iron)
	_add_box(arch, "ArchSteelJambS", Vector3(0.46, arch_h, 0.18), Vector3(pwall_x, FLOOR_Y + arch_h * 0.5, arch_z1 - 0.07), _mat_cast_iron)
	_add_box(arch, "ArchSteelHeader", Vector3(0.50, 0.28, 4.44), Vector3(pwall_x, FLOOR_Y + arch_h + 0.08, PORTAL_Z_CENTER), _mat_cast_iron)
	_add_box(arch, "ArchHazardBrowE", Vector3(0.04, 0.10, 4.22), Vector3(pwall_x + 0.25, FLOOR_Y + arch_h - 0.01, PORTAL_Z_CENTER), _mat_chevron)
	_add_box(arch, "ArchHazardBrowW", Vector3(0.04, 0.10, 4.22), Vector3(pwall_x - 0.25, FLOOR_Y + arch_h - 0.01, PORTAL_Z_CENTER), _mat_chevron)
	_add_plaque(arch, "ArchEntrancePlaqueE", Vector3(pwall_x + 0.26, FLOOR_Y + 3.24, PORTAL_Z_CENTER), Vector3(0.0, 90.0, 0.0), 2.55, 0.36, "K.O.M.R.A.D.-84 - MAINFRAME CATHEDRAL", "ЗАЛ ЭВМ «КОМРАД-84»  •  ДОПУСК УРОВНЯ 3", Color("#33ff66"), true)
	_add_plaque(arch, "ArchEntrancePlaqueW", Vector3(pwall_x - 0.26, FLOOR_Y + 3.44, PORTAL_Z_CENTER), Vector3(0.0, -90.0, 0.0), 2.20, 0.32, "SECTOR 84 - ELEVATOR EXIT", "ВЫХОД К ЛИФТУ  •  ОТМ. +15.000", Color("#ffb000"), true)

	# 3. Huge 30m x 26m x 8.4m Cathedral Mainframe Hall Perimeter
	var h_wx: float = HALL_X_MAX - HALL_X_MIN  # 30.0m
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5  # -16.60m

	_add_world_uv_box(arch, "HallCeilingSlab", Vector3(h_wx + 0.80, 0.28, h_wz + 0.80), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.14, h_cz), _mat_ceiling)
	_add_box_proxy("HallCeilProxy", Vector3(h_wx + 0.80, 0.28, h_wz + 0.80), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.14, h_cz))

	# 7 Coffered Structural Concrete Ribs along X & Z
	for rx_i: int in range(7):
		var rx: float = HALL_X_MIN + 2.50 + float(rx_i) * 4.16
		_add_world_uv_box(arch, "HallCeilRib_%d" % rx_i, Vector3(0.42, 0.56, h_wz), Vector3(rx, FLOOR_Y + HALL_HEIGHT - 0.28, h_cz), _mat_rib)
	for rz_i: int in range(7):
		var rz: float = HALL_Z_MIN + 2.20 + float(rz_i) * 3.60
		_add_world_uv_box(arch, "HallCrossRib_%d" % rz_i, Vector3(h_wx, 0.42, 0.38), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.21, rz), _mat_rib)

	# Perimeter West, North, South brutalist walls + dado + stripe + acoustic box-profile baffles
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

	# Monumental concrete pilasters + Jolt proxies + recessed box-profile metal acoustic wall bays (between pilasters)
	for rx_p: int in range(6):
		var px: float = HALL_X_MIN + 2.50 + float(rx_p) * 5.00
		_add_world_uv_box(arch, "PilasterN_%d" % rx_p, Vector3(0.56, HALL_HEIGHT, 0.38), Vector3(px, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MIN + 0.19), _mat_rib)
		_add_box_proxy("PilasterNProxy_%d" % rx_p, Vector3(0.56, HALL_HEIGHT, 0.38), Vector3(px, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MIN + 0.19))
		_add_world_uv_box(arch, "PilasterS_%d" % rx_p, Vector3(0.56, HALL_HEIGHT, 0.38), Vector3(px, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MAX - 0.19), _mat_rib)
		_add_box_proxy("PilasterSProxy_%d" % rx_p, Vector3(0.56, HALL_HEIGHT, 0.38), Vector3(px, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MAX - 0.19))
		if rx_p < 5:
			var bay_cx: float = px + 2.50
			_add_world_uv_box(arch, "AcousticBayN_%d" % rx_p, Vector3(4.10, 3.60, 0.06), Vector3(bay_cx, FLOOR_Y + 6.20, HALL_Z_MIN + 0.03), _mat_acoustic_wall)
			_add_world_uv_box(arch, "AcousticBayS_%d" % rx_p, Vector3(4.10, 3.60, 0.06), Vector3(bay_cx, FLOOR_Y + 6.20, HALL_Z_MAX - 0.03), _mat_acoustic_wall)

	var west_pilaster_zs: Array[float] = [-50.50, -43.80, -36.20, -29.50]
	for rz_p: int in range(west_pilaster_zs.size()):
		var pz2: float = west_pilaster_zs[rz_p]
		_add_world_uv_box(arch, "PilasterW_%d" % rz_p, Vector3(0.38, HALL_HEIGHT, 0.56), Vector3(HALL_X_MIN + 0.19, FLOOR_Y + HALL_HEIGHT * 0.5, pz2), _mat_rib)
		_add_box_proxy("PilasterWProxy_%d" % rz_p, Vector3(0.38, HALL_HEIGHT, 0.56), Vector3(HALL_X_MIN + 0.19, FLOOR_Y + HALL_HEIGHT * 0.5, pz2))
	var west_bay_specs: Array[Array] = [[-47.15, 5.40], [-40.00, 6.20], [-32.85, 5.40]]
	for wbi: int in range(west_bay_specs.size()):
		var bay_cz: float = float(west_bay_specs[wbi][0])
		var bay_len: float = float(west_bay_specs[wbi][1])
		_add_world_uv_box(arch, "AcousticBayW_%d" % wbi, Vector3(0.06, 3.60, bay_len), Vector3(HALL_X_MIN + 0.03, FLOOR_Y + 6.20, bay_cz), _mat_acoustic_wall)

	# Monumental West Propaganda Frieze above Bust Monument + North/South clocks & fire stations
	_add_plaque(arch, "WestMainPlaque", Vector3(HALL_X_MIN + 0.055, FLOOR_Y + 3.45, -40.00), Vector3(0.0, 90.0, 0.0), 4.80, 0.64, "GLORY TO K.O.M.R.A.D.-84 - MELTDOWN IS PROPAGANDA", "ЦЕНТРАЛЬНАЯ ВЫЧИСЛИТЕЛЬНАЯ СИСТЕМА  •  СЛАВА КИБЕРНЕТИКЕ И МИРНОМУ АТОМУ", Color("#33ff66"), true)
	_spawn_shared_prop(arch, "HallClockNorth", PATH_CLOCK_GLB, Vector3(-16.60, FLOOR_Y + 6.60, HALL_Z_MIN + 0.04), Vector3.ZERO)
	_spawn_shared_prop(arch, "HallClockSouth", PATH_CLOCK_GLB, Vector3(-16.60, FLOOR_Y + 6.60, HALL_Z_MAX - 0.04), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(arch, "HallFireStation_NE", PATH_FIRE_STATION_GLB, Vector3(HALL_X_MAX - 0.22, FLOOR_Y, -44.20), Vector3(0.0, -90.0, 0.0))
	_spawn_shared_prop(arch, "HallFireStation_SE", PATH_FIRE_STATION_GLB, Vector3(HALL_X_MAX - 0.22, FLOOR_Y, -35.80), Vector3(0.0, -90.0, 0.0))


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


func _build_architectural_millwork_and_dressing() -> void:
	var mw: Node3D = Node3D.new()
	mw.name = "ServerArchitecturalMillwork"
	add_child(mw)

	var iron_xf: Array[Transform3D] = []
	var steel_xf: Array[Transform3D] = []
	var brass_xf: Array[Transform3D] = []
	var copper_xf: Array[Transform3D] = []
	var red_xf: Array[Transform3D] = []

	var h_wx: float = HALL_X_MAX - HALL_X_MIN
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5

	# 1. Cast-Iron Floor Skirting, Dado Top Trim & Framed Wainscot Panel Stiles (Lobby-level perimeter finish!)
	for nz: Array in [[HALL_Z_MIN, 1.0], [HALL_Z_MAX, -1.0]]:
		var pz: float = float(nz[0])
		var ins: float = float(nz[1])
		iron_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + 0.09, pz + ins * 0.036), Vector3(h_wx - 0.08, 0.18, 0.036)))
		steel_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + 1.80, pz + ins * 0.036), Vector3(h_wx - 0.08, 0.055, 0.042)))
		for si: int in range(12):
			var sx: float = HALL_X_MIN + 1.25 + float(si) * 2.50
			steel_xf.append(_xf_box(Vector3(sx, FLOOR_Y + 0.94, pz + ins * 0.032), Vector3(0.08, 1.56, 0.028)))

	for wd: Array in [[HALL_Z_MIN + 0.06, -40.52], [-39.48, HALL_Z_MAX - 0.06]]:
		var dz0: float = float(wd[0])
		var dz1: float = float(wd[1])
		var dlen: float = dz1 - dz0
		var dcz: float = (dz0 + dz1) * 0.5
		iron_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.036, FLOOR_Y + 0.09, dcz), Vector3(0.036, 0.18, dlen)))
		steel_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.036, FLOOR_Y + 1.80, dcz), Vector3(0.042, 0.055, dlen)))
		for wi: int in range(4):
			var wz: float = lerpf(dz0 + 1.1, dz1 - 1.1, float(wi) / 3.0)
			steel_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.032, FLOOR_Y + 0.94, wz), Vector3(0.028, 1.56, 0.08)))

	for pd: Array in [[HALL_Z_MIN + 0.06, -42.14], [-37.86, HALL_Z_MAX - 0.06]]:
		var pz0: float = float(pd[0])
		var pz1: float = float(pd[1])
		var plen: float = pz1 - pz0
		var pcz: float = (pz0 + pz1) * 0.5
		iron_xf.append(_xf_box(Vector3(HALL_X_MAX - 0.215, FLOOR_Y + 0.09, pcz), Vector3(0.036, 0.18, plen)))
		steel_xf.append(_xf_box(Vector3(HALL_X_MAX - 0.215, FLOOR_Y + 1.80, pcz), Vector3(0.042, 0.055, plen)))

	# 2. Pilaster Steel Plinth Collars, Mid-Belts & Ceiling Haunch Capitals
	for rx_p: int in range(6):
		var px: float = HALL_X_MIN + 2.50 + float(rx_p) * 5.00
		for nz: Array in [[HALL_Z_MIN, 1.0], [HALL_Z_MAX, -1.0]]:
			var pz: float = float(nz[0])
			var ins: float = float(nz[1])
			iron_xf.append(_xf_box(Vector3(px, FLOOR_Y + 0.18, pz + ins * 0.20), Vector3(0.64, 0.36, 0.44)))
			steel_xf.append(_xf_box(Vector3(px, FLOOR_Y + 1.86, pz + ins * 0.20), Vector3(0.64, 0.10, 0.44)))
			steel_xf.append(_xf_box(Vector3(px, FLOOR_Y + HALL_HEIGHT - 0.28, pz + ins * 0.22), Vector3(0.68, 0.24, 0.46)))
			brass_xf.append(_xf_box(Vector3(px, FLOOR_Y + HALL_HEIGHT - 0.42, pz + ins * 0.20), Vector3(0.62, 0.035, 0.42)))

	for pz2: float in [-50.50, -43.80, -36.20, -29.50]:
		iron_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.20, FLOOR_Y + 0.18, pz2), Vector3(0.44, 0.36, 0.64)))
		steel_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.20, FLOOR_Y + 1.86, pz2), Vector3(0.44, 0.10, 0.64)))
		steel_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.22, FLOOR_Y + HALL_HEIGHT - 0.28, pz2), Vector3(0.46, 0.24, 0.68)))
		brass_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.20, FLOOR_Y + HALL_HEIGHT - 0.42, pz2), Vector3(0.42, 0.035, 0.62)))

	# 3. Horizontal GOST Industrial Wall Pipe Bundles + Bolted Clamp Saddles along Perimeter (Y = FLOOR_Y + 2.85m)
	var pipe_specs: Array[Array] = [
		[FLOOR_Y + 2.78, "red"],
		[FLOOR_Y + 2.94, "steel"],
		[FLOOR_Y + 3.10, "copper"],
	]
	for ps: Array in pipe_specs:
		var py: float = float(ps[0])
		var pkind: String = str(ps[1])
		var arr: Array[Transform3D] = red_xf if pkind == "red" else (copper_xf if pkind == "copper" else steel_xf)
		arr.append(_xf_box(Vector3(h_cx, py, HALL_Z_MIN + 0.08), Vector3(h_wx - 0.4, 0.065, 0.065)))
		arr.append(_xf_box(Vector3(h_cx, py, HALL_Z_MAX - 0.08), Vector3(h_wx - 0.4, 0.065, 0.065)))
		arr.append(_xf_box(Vector3(HALL_X_MIN + 0.08, py, h_cz), Vector3(0.065, 0.065, h_wz - 0.4)))
	for ci: int in range(12):
		var cx_p: float = HALL_X_MIN + 1.60 + float(ci) * 2.50
		iron_xf.append(_xf_box(Vector3(cx_p, FLOOR_Y + 2.94, HALL_Z_MIN + 0.06), Vector3(0.06, 0.44, 0.12)))
		iron_xf.append(_xf_box(Vector3(cx_p, FLOOR_Y + 2.94, HALL_Z_MAX - 0.06), Vector3(0.06, 0.44, 0.12)))

	# 4. Ceiling Coffer HVAC Louvers & Perimeter Cornice
	steel_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.10, HALL_Z_MIN + 0.10), Vector3(h_wx, 0.18, 0.18)))
	steel_xf.append(_xf_box(Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.10, HALL_Z_MAX - 0.10), Vector3(h_wx, 0.18, 0.18)))
	steel_xf.append(_xf_box(Vector3(HALL_X_MIN + 0.10, FLOOR_Y + HALL_HEIGHT - 0.10, h_cz), Vector3(0.18, 0.18, h_wz)))
	for vx: float in [-25.00, -16.60, -8.20]:
		for vz: float in [-48.20, -31.80]:
			steel_xf.append(_xf_box(Vector3(vx, FLOOR_Y + HALL_HEIGHT - 0.02, vz), Vector3(1.10, 0.04, 0.56)))
			for lv: int in range(5):
				brass_xf.append(_xf_box(Vector3(vx, FLOOR_Y + HALL_HEIGHT - 0.045, vz - 0.18 + float(lv) * 0.09), Vector3(1.00, 0.014, 0.024)))

	_spawn_mm_boxes(mw, "MillworkCastIronMM", iron_xf, _mat_cast_iron)
	_spawn_mm_boxes(mw, "MillworkForgedSteelMM", steel_xf, _mat_forged_steel)
	_spawn_mm_boxes(mw, "MillworkBrassMM", brass_xf, _mat_brass)
	_spawn_mm_boxes(mw, "MillworkCopperMM", copper_xf, _mat_copper)
	_spawn_mm_boxes(mw, "MillworkRedPipeMM", red_xf, _mat_alarm_red)

	# 5. 4 Framed 1984 Constructivist Cybernetics Propaganda Posters + Picture Lights (North & South Wall Bays)
	var poster_specs: Array[Dictionary] = [
		{"name": "ServerPoster_NW", "pos": Vector3(-24.10, FLOOR_Y + 2.38, HALL_Z_MIN + 0.04), "ry": 0.0, "ch": 4, "tag": "AGIT-PROSP. 84-C1", "sub": "РАСПЛАВЛЕНИЕ — ЭТО ПРОПАГАНДА"},
		{"name": "ServerPoster_NE", "pos": Vector3(-9.10, FLOOR_Y + 2.38, HALL_Z_MIN + 0.04), "ry": 0.0, "ch": 5, "tag": "AGIT-PROSP. 84-C2", "sub": "ЭВМ КОМРАД-84 ДУМАЕТ ЗА ВАС"},
		{"name": "ServerPoster_SW", "pos": Vector3(-24.10, FLOOR_Y + 2.38, HALL_Z_MAX - 0.04), "ry": 180.0, "ch": 6, "tag": "AGIT-PROSP. 84-C3", "sub": "ПЯТИЛЕТКУ ЗА ОДНУ СМЕНУ"},
		{"name": "ServerPoster_SE", "pos": Vector3(-9.10, FLOOR_Y + 2.38, HALL_Z_MAX - 0.04), "ry": 180.0, "ch": 7, "tag": "AGIT-PROSP. 84-C4", "sub": "БЕРЕГИТЕ ПЕРФОКАРТЫ ОТ ВЛАГИ"},
	]
	for ps: Dictionary in poster_specs:
		_spawn_framed_poster(mw, ps)

	# 6. Wall-Mounted Soviet Control/Safety Hardware (SHO-4 Breakers, TASH Phones, Boards, Aptechka)
	_spawn_shared_prop(mw, "HallBreakerSHO4_N", PATH_SHO4_BREAKER_GLB, Vector3(-19.10, FLOOR_Y, HALL_Z_MIN + 0.02), Vector3.ZERO)
	_spawn_shared_prop(mw, "HallBreakerSHO4_S", PATH_SHO4_BREAKER_GLB, Vector3(-19.10, FLOOR_Y, HALL_Z_MAX - 0.02), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(mw, "HallWallPhone_N", PATH_TASH_PHONE_GLB, Vector3(-6.60, FLOOR_Y + 1.48, HALL_Z_MIN + 0.03), Vector3.ZERO)
	_spawn_shared_prop(mw, "HallMaintBoard_S", PATH_MAINT_BOARD_GLB, Vector3(-6.60, FLOOR_Y + 1.98, HALL_Z_MAX - 0.03), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(mw, "HallRadBoard_W", PATH_RAD_BOARD_GLB, Vector3(HALL_X_MIN + 0.03, FLOOR_Y + 1.92, -45.40), Vector3(0.0, 90.0, 0.0))
	_spawn_shared_prop(mw, "HallAptechka_W", PATH_APTECHKA_GLB, Vector3(HALL_X_MIN + 0.03, FLOOR_Y + 1.28, -33.20), Vector3(0.0, 90.0, 0.0))


func _spawn_framed_poster(parent: Node3D, ps: Dictionary) -> void:
	var root: Node3D = Node3D.new()
	root.name = str(ps["name"])
	root.position = ps["pos"] as Vector3
	root.rotation_degrees = Vector3(0.0, float(ps["ry"]), 0.0)
	parent.add_child(root)

	var pw: float = 1.04
	var ph: float = 1.44
	_add_box(root, "PosterOuterFrame", Vector3(pw + 0.12, ph + 0.12, 0.045), Vector3(0.0, 0.0, 0.022), _mat_cast_iron)
	_add_box(root, "PosterBrassMatte", Vector3(pw + 0.05, ph + 0.05, 0.048), Vector3(0.0, 0.0, 0.026), _mat_brass)
	_add_box(root, "PosterHoodBar", Vector3(0.56, 0.05, 0.18), Vector3(0.0, ph * 0.5 + 0.10, 0.11), _mat_brass)
	_add_box(root, "PosterHoodBulb", Vector3(0.46, 0.02, 0.04), Vector3(0.0, ph * 0.5 + 0.08, 0.16), _mat_lamp_bulb)

	var pqm: QuadMesh = QuadMesh.new()
	pqm.size = Vector2(pw, ph)
	var pqmi: MeshInstance3D = MeshInstance3D.new()
	pqmi.name = "PosterArtQuad"
	pqmi.mesh = pqm
	pqmi.position = Vector3(0.0, 0.0, 0.052)
	pqmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ch_i: int = int(ps["ch"])
	if ch_i >= 0 and ch_i < _crt_materials.size():
		pqmi.material_override = _crt_materials[ch_i]
	root.add_child(pqmi)

	_add_plaque(root, "PosterCaption", Vector3(0.0, -ph * 0.5 - 0.12, 0.03), Vector3.ZERO, 0.72, 0.09, str(ps["tag"]), str(ps["sub"]), Color("#ffb000"), true, true)


func _build_catwalk_balcony_and_stairs() -> void:
	var cat: Node3D = Node3D.new()
	cat.name = "CatwalkBalconyAndStairs"
	add_child(cat)

	var by: float = FLOOR_Y + BALCONY_Y_OFFSET  # 19.35m
	var bw: float = BALCONY_WIDTH               # 2.00m
	var h_wx: float = HALL_X_MAX - HALL_X_MIN   # 30.0m
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5  # -16.60m

	# 1. Elevated Steel Inspection Balcony Decks (North, South, West) + Open Steel Bar-Grating + Toe-Kicks + Proxies
	var balc_bars_xf: Array[Transform3D] = []
	var balc_trim_xf: Array[Transform3D] = []

	# North Balcony: Z = -53.00..-51.00, X = -31.60..-1.60
	_add_box_proxy("BalconyProxy_N", Vector3(h_wx, 0.14, bw), Vector3(h_cx, by - 0.07, HALL_Z_MIN + bw * 0.5))
	_add_box(cat, "BalconyBeam_N", Vector3(h_wx, 0.22, 0.16), Vector3(h_cx, by - 0.18, HALL_Z_MIN + bw - 0.08), _mat_cast_iron)
	_add_box(cat, "BalconyToeKick_N", Vector3(26.25, 0.09, 0.03), Vector3(-16.475, by + 0.045, HALL_Z_MIN + bw - 0.04), _mat_chevron)
	for n_rail_z: float in [HALL_Z_MIN + 0.14, HALL_Z_MIN + 0.68, HALL_Z_MIN + 1.24, HALL_Z_MIN + 1.80]:
		balc_bars_xf.append(_xf_box(Vector3(h_cx, by - 0.055, n_rail_z), Vector3(h_wx, 0.045, 0.036)))
	var bx_bar: float = HALL_X_MIN + 0.12
	while bx_bar <= HALL_X_MAX - 0.12:
		balc_bars_xf.append(_xf_box(Vector3(bx_bar, by - 0.018, HALL_Z_MIN + bw * 0.5), Vector3(0.032, 0.034, bw - 0.08)))
		bx_bar += 0.15

	# South Balcony: Z = -29.00..-27.00, X = -31.60..-1.60
	_add_box_proxy("BalconyProxy_S", Vector3(h_wx, 0.14, bw), Vector3(h_cx, by - 0.07, HALL_Z_MAX - bw * 0.5))
	_add_box(cat, "BalconyBeam_S", Vector3(h_wx, 0.22, 0.16), Vector3(h_cx, by - 0.18, HALL_Z_MAX - bw + 0.08), _mat_cast_iron)
	_add_box(cat, "BalconyToeKick_S", Vector3(26.25, 0.09, 0.03), Vector3(-16.475, by + 0.045, HALL_Z_MAX - bw + 0.04), _mat_chevron)
	for s_rail_z: float in [HALL_Z_MAX - 0.14, HALL_Z_MAX - 0.68, HALL_Z_MAX - 1.24, HALL_Z_MAX - 1.80]:
		balc_bars_xf.append(_xf_box(Vector3(h_cx, by - 0.055, s_rail_z), Vector3(h_wx, 0.045, 0.036)))
	bx_bar = HALL_X_MIN + 0.12
	while bx_bar <= HALL_X_MAX - 0.12:
		balc_bars_xf.append(_xf_box(Vector3(bx_bar, by - 0.018, HALL_Z_MAX - bw * 0.5), Vector3(0.032, 0.034, bw - 0.08)))
		bx_bar += 0.15

	# West Balcony: X = -31.60..-29.60, Z = -51.00..-29.00
	var wb_len: float = (HALL_Z_MAX - bw) - (HALL_Z_MIN + bw)
	_add_box_proxy("BalconyProxy_W", Vector3(bw, 0.14, wb_len), Vector3(HALL_X_MIN + bw * 0.5, by - 0.07, -40.00))
	_add_box(cat, "BalconyBeam_W", Vector3(0.16, 0.22, wb_len), Vector3(HALL_X_MIN + bw - 0.08, by - 0.18, -40.00), _mat_cast_iron)
	_add_box(cat, "BalconyToeKick_W", Vector3(0.03, 0.09, wb_len), Vector3(HALL_X_MIN + bw - 0.04, by + 0.045, -40.00), _mat_chevron)
	for w_rail_x: float in [HALL_X_MIN + 0.14, HALL_X_MIN + 0.68, HALL_X_MIN + 1.24, HALL_X_MIN + 1.80]:
		balc_bars_xf.append(_xf_box(Vector3(w_rail_x, by - 0.055, -40.00), Vector3(0.036, 0.045, wb_len)))
	var bz_bar: float = HALL_Z_MIN + bw + 0.12
	while bz_bar <= HALL_Z_MAX - bw - 0.12:
		balc_bars_xf.append(_xf_box(Vector3(HALL_X_MIN + bw * 0.5, by - 0.018, bz_bar), Vector3(bw - 0.08, 0.034, 0.032)))
		bz_bar += 0.15

	_spawn_mm_boxes(cat, "BalconyOpenGrateMM", balc_bars_xf, _mat_forged_steel)
	if not balc_trim_xf.is_empty():
		_spawn_mm_boxes(cat, "BalconyTrimMM", balc_trim_xf, _mat_cast_iron)

	# Cantilever Steel Support Brackets underneath Balcony
	for bx_i: int in range(11):
		var bx: float = HALL_X_MIN + 2.50 + float(bx_i) * 2.75
		_add_box(cat, "BalcBracketN_%d" % bx_i, Vector3(0.14, 0.16, 2.05), Vector3(bx, by - 0.34, HALL_Z_MIN + 1.02), _mat_forged_steel)
		_add_box(cat, "BalcBracketS_%d" % bx_i, Vector3(0.14, 0.16, 2.05), Vector3(bx, by - 0.34, HALL_Z_MAX - 1.02), _mat_forged_steel)
	for bz_i: int in range(9):
		var bz: float = HALL_Z_MIN + 3.40 + float(bz_i) * 2.40
		_add_box(cat, "BalcBracketW_%d" % bz_i, Vector3(2.05, 0.16, 0.14), Vector3(HALL_X_MIN + 1.02, by - 0.34, bz), _mat_forged_steel)

	# Balcony Safety Handrails (open at East stair landing portals X = -3.30..-1.60)
	_add_railing_run(cat, "BalconyRail_N", Vector3(-29.60, by, HALL_Z_MIN + bw - 0.04), Vector3(-3.35, by, HALL_Z_MIN + bw - 0.04), 12)
	_add_box_proxy("BalconyRailProxy_N", Vector3(26.25, 1.05, 0.10), Vector3(-16.475, by + 0.52, HALL_Z_MIN + bw - 0.04))
	_add_railing_run(cat, "BalconyRail_S", Vector3(-29.60, by, HALL_Z_MAX - bw + 0.04), Vector3(-3.35, by, HALL_Z_MAX - bw + 0.04), 12)
	_add_box_proxy("BalconyRailProxy_S", Vector3(26.25, 1.05, 0.10), Vector3(-16.475, by + 0.52, HALL_Z_MAX - bw + 0.04))
	_add_railing_run(cat, "BalconyRail_W", Vector3(HALL_X_MIN + bw - 0.04, by, HALL_Z_MIN + bw - 0.04), Vector3(HALL_X_MIN + bw - 0.04, by, HALL_Z_MAX - bw + 0.04), 10)
	_add_box_proxy("BalconyRailProxy_W", Vector3(0.10, 1.05, wb_len + 0.08), Vector3(HALL_X_MIN + bw - 0.04, by + 0.52, -40.00))

	# 2. Twin Walkable Industrial Steel Staircases (NE at Z=-50.25, SE at Z=-29.75)
	for st_info: Array in [["NE", -50.25, 1.0], ["SE", -29.75, -1.0]]:
		var st_tag: String = str(st_info[0])
		var sz_c: float = float(st_info[1])
		var n_dir: float = float(st_info[2])
		var x_bot: float = -9.50
		var x_top: float = -3.30
		var run_len: float = x_top - x_bot  # 6.20m
		var diag_len: float = sqrt(run_len * run_len + BALCONY_Y_OFFSET * BALCONY_Y_OFFSET)
		var slope_deg: float = rad_to_deg(atan2(BALCONY_Y_OFFSET, run_len))

		# Full-width landing bridge joining stair top (sz_c +/- 0.72) seamlessly to main balcony deck
		var bridge_z_center: float = sz_c - n_dir * 0.05
		_add_world_uv_box(cat, "StairTopBridge_%s" % st_tag, Vector3(1.66, 0.14, 1.56), Vector3(-2.50, by - 0.07, bridge_z_center), _mat_grate)
		_add_box_proxy("StairTopBridgeProxy_%s" % st_tag, Vector3(1.66, 0.14, 1.56), Vector3(-2.50, by - 0.07, bridge_z_center))
		_add_box(cat, "StairBridgePost_%s" % st_tag, Vector3(0.14, BALCONY_Y_OFFSET, 0.14), Vector3(-3.26, FLOOR_Y + BALCONY_Y_OFFSET * 0.5, sz_c + n_dir * 0.68), _mat_cast_iron)
		_add_railing_run(cat, "StairBridgeOuterRail_%s" % st_tag, Vector3(-3.30, by, sz_c + n_dir * 0.66), Vector3(-1.72, by, sz_c + n_dir * 0.66), 2)
		_add_box_proxy("StairBridgeOuterRailProxy_%s" % st_tag, Vector3(1.58, 1.05, 0.10), Vector3(-2.51, by + 0.52, sz_c + n_dir * 0.66))

		# Twin Steel Stringers
		for z_s: float in [sz_c - 0.66, sz_c + 0.66]:
			_add_box(
				cat,
				"StairStringer_%s_%d" % [st_tag, int(-z_s * 10.0)],
				Vector3(diag_len, 0.24, 0.08),
				Vector3((x_bot + x_top) * 0.5, FLOOR_Y + BALCONY_Y_OFFSET * 0.5 - 0.08, z_s),
				_mat_cast_iron,
				Vector3(0.0, 0.0, slope_deg),
			)

		# 18 Individual Steel Grate Treads
		var step_cnt: int = 18
		for si: int in range(step_cnt):
			var frac: float = (float(si) + 0.5) / float(step_cnt)
			var sx: float = lerpf(x_bot, x_top, frac)
			var sy: float = FLOOR_Y + frac * BALCONY_Y_OFFSET - 0.04
			_add_box(cat, "StairTread_%s_%d" % [st_tag, si], Vector3(0.36, 0.05, 1.24), Vector3(sx, sy, sz_c), _mat_grate)

		# Smooth angled Jolt analytical ramp proxy (zero stair snagging!) + handrail proxies
		_add_box_proxy(
			"StairWalkRampProxy_%s" % st_tag,
			Vector3(diag_len + 0.30, 0.16, 1.26),
			Vector3((x_bot + x_top) * 0.5, FLOOR_Y + BALCONY_Y_OFFSET * 0.5 - 0.08, sz_c),
			Vector3(0.0, 0.0, slope_deg),
		)
		_add_railing_run(cat, "StairRailIn_%s" % st_tag, Vector3(x_bot, FLOOR_Y, sz_c + n_dir * 0.66), Vector3(x_top, by, sz_c + n_dir * 0.66), 6)
		_add_railing_run(cat, "StairRailOut_%s" % st_tag, Vector3(x_bot, FLOOR_Y, sz_c - n_dir * 0.66), Vector3(x_top, by, sz_c - n_dir * 0.66), 6)
		var rail_mid_x: float = (x_bot + x_top) * 0.5
		var rail_mid_y: float = FLOOR_Y + BALCONY_Y_OFFSET * 0.5 + 0.64
		for side_cfg: Array in [
			["In", sz_c + n_dir * 0.68],
			["Out", sz_c - n_dir * 0.68],
		]:
			var r_side: String = str(side_cfg[0])
			var rz: float = float(side_cfg[1])
			_add_box_proxy("StairRail%sProxy_%s" % [r_side, st_tag], Vector3(diag_len + 0.28, 1.36, 0.14), Vector3(rail_mid_x, rail_mid_y, rz), Vector3(0.0, 0.0, slope_deg))
			_add_box_proxy("StairRail%sEndBot_%s" % [r_side, st_tag], Vector3(0.14, 1.36, 0.14), Vector3(x_bot, FLOOR_Y + 0.68, rz))
			_add_box_proxy("StairRail%sEndTop_%s" % [r_side, st_tag], Vector3(0.14, 1.36, 0.14), Vector3(x_top, by + 0.68, rz))

	# 3. Overhead 1-Ton Yellow Monorail Maintenance Hoist Crane Beam (Y = FLOOR_Y + 7.50m)
	_add_box(cat, "MonorailCraneIBeam", Vector3(h_wx - 2.0, 0.36, 0.24), Vector3(h_cx, FLOOR_Y + 7.50, -40.00), _mat_chevron)
	_add_box(cat, "MonorailTrolleyBody", Vector3(0.86, 0.32, 0.54), Vector3(CORE_CENTER.x + 3.20, FLOOR_Y + 7.22, -40.00), _mat_cast_iron)
	_add_cyl(cat, "MonorailChainHook", 0.036, 1.35, Vector3(CORE_CENTER.x + 3.20, FLOOR_Y + 6.45, -40.00), _mat_forged_steel, Vector3.ZERO, 12)


func _add_railing_run(parent: Node3D, r_name: String, p0: Vector3, p1: Vector3, post_count: int) -> void:
	var seg_vec: Vector3 = p1 - p0
	var flat_len: float = Vector2(seg_vec.x, seg_vec.z).length()
	var full_len: float = seg_vec.length()
	if full_len < 0.1:
		return
	var mid: Vector3 = (p0 + p1) * 0.5
	var yaw_deg: float = rad_to_deg(atan2(seg_vec.z, -seg_vec.x))
	var pitch_deg: float = rad_to_deg(atan2(seg_vec.y, maxf(flat_len, 0.01)))
	for h_off: float in [0.54, 1.02]:
		var rmat: Material = _mat_chevron if h_off > 0.9 else _mat_cast_iron
		_add_box(
			parent,
			"%s_Bar_%d" % [r_name, int(h_off * 100.0)],
			Vector3(full_len, 0.038, 0.038),
			mid + Vector3(0.0, h_off, 0.0),
			rmat,
			Vector3(0.0, yaw_deg, -pitch_deg),
		)
	for pi: int in range(post_count + 1):
		var t: float = float(pi) / float(maxi(1, post_count))
		var pp: Vector3 = p0.lerp(p1, t)
		_add_cyl(parent, "%s_Post_%d" % [r_name, pi], 0.024, 1.05, pp + Vector3(0.0, 0.525, 0.0), _mat_cast_iron, Vector3.ZERO, 8)


func _build_recessed_cable_trenches() -> void:
	var tr: Node3D = Node3D.new()
	tr.name = "FloorAndRecessedCableTrenches"
	add_child(tr)

	var tw_half: float = 0.48  # 0.96m wide trench
	var w_x: float = (CORE_CENTER.x - tw_half) - HALL_X_MIN  # 14.52m
	var e_x: float = HALL_X_MAX - (CORE_CENTER.x + tw_half)  # 14.52m
	var cx_w: float = (HALL_X_MIN + (CORE_CENTER.x - tw_half)) * 0.5  # -24.34m
	var cx_e: float = ((CORE_CENTER.x + tw_half) + HALL_X_MAX) * 0.5  # -8.86m

	var n_z: float = (CORE_CENTER.z - tw_half) - HALL_Z_MIN  # 12.52m
	var s_z: float = HALL_Z_MAX - (CORE_CENTER.z + tw_half)  # 12.52m
	var cz_n: float = (HALL_Z_MIN + (CORE_CENTER.z - tw_half)) * 0.5  # -46.74m
	var cz_s: float = ((CORE_CENTER.z + tw_half) + HALL_Z_MAX) * 0.5  # -33.26m

	var quad_specs: Array[Array] = [
		["NW", cx_w, w_x, cz_n, n_z],
		["SW", cx_w, w_x, cz_s, s_z],
		["NE", cx_e, e_x, cz_n, n_z],
		["SE", cx_e, e_x, cz_s, s_z],
	]
	for qs: Array in quad_specs:
		_add_world_uv_box(tr, "FloorQuad_%s" % str(qs[0]), Vector3(float(qs[2]), 0.44, float(qs[4])), Vector3(float(qs[1]), FLOOR_Y - 0.22, float(qs[3])), _mat_floor)

	# Continuous trench bed below + continuous analytical walking floor proxy at Y=15.00m
	_add_box(tr, "TrenchSubFloorBed", Vector3(30.0, 0.20, 26.0), Vector3(-16.60, FLOOR_Y - 0.52, -40.00), _mat_trench_bed)
	_add_box_proxy("HallFloorWalkProxy", Vector3(30.0, 0.44, 26.0), Vector3(-16.60, FLOOR_Y - 0.22, -40.00))

	# East-West Trench (Z = -40.00, X = -31.20..-1.60) + Real Open Steel Bar-Grating (MultiMeshInstance3D)
	for gz_off: float in [-tw_half + 0.025, tw_half - 0.025]:
		_add_box(tr, "TrenchEWCurb_%d" % int(gz_off * 100.0), Vector3(29.60, 0.04, 0.04), Vector3(-16.40, FLOOR_Y - 0.015, -40.00 + gz_off), _mat_cast_iron)
	for ci: int in range(6):
		var cz_pipe: float = -40.00 - 0.30 + float(ci) * 0.12
		var cmat: Material = _mat_copper if ci % 3 == 1 else (_mat_core_phosphor if ci == 3 else _mat_cable)
		_add_cyl(tr, "EWTrenchCable_%d" % ci, 0.028 if ci != 3 else 0.015, 29.50, Vector3(-16.375, FLOOR_Y - 0.20 - (0.03 if ci == 3 else 0.0), cz_pipe), cmat, Vector3(0.0, 0.0, 90.0), 10)

	# North-South Trench (X = -16.60, Z = -52.60..-27.40)
	for gx_off: float in [-tw_half + 0.025, tw_half - 0.025]:
		_add_box(tr, "TrenchNSCurb_%d" % int(gx_off * 100.0), Vector3(0.04, 0.04, 25.20), Vector3(-16.60 + gx_off, FLOOR_Y - 0.015, -40.00), _mat_cast_iron)
	for ci2: int in range(6):
		var cx_pipe: float = -16.60 - 0.30 + float(ci2) * 0.12
		var cmat2: Material = _mat_copper if ci2 % 3 == 0 else (_mat_core_phosphor if ci2 == 2 else _mat_cable)
		_add_cyl(tr, "NSTrenchCable_%d" % ci2, 0.028 if ci2 != 2 else 0.015, 25.00, Vector3(cx_pipe, FLOOR_Y - 0.27 - (0.03 if ci2 == 2 else 0.0), -40.00), cmat2, Vector3(90.0, 0.0, 0.0), 10)

	var grate_xf: Array[Transform3D] = []
	for rail_z_off: float in [-0.30, 0.0, 0.30]:
		grate_xf.append(_xf_box(Vector3(-24.80, FLOOR_Y - 0.010, -40.00 + rail_z_off), Vector3(12.60, 0.014, 0.016)))
		grate_xf.append(_xf_box(Vector3(-8.00, FLOOR_Y - 0.010, -40.00 + rail_z_off), Vector3(12.60, 0.014, 0.016)))
	var xi: float = -31.05
	while xi <= -1.66:
		if absf(xi - CORE_CENTER.x) >= 2.38:
			grate_xf.append(_xf_box(Vector3(xi, FLOOR_Y - 0.011, -40.00), Vector3(0.022, 0.022, 0.88)))
		xi += 0.12
	for rail_x_off: float in [-0.30, 0.0, 0.30]:
		grate_xf.append(_xf_box(Vector3(-16.60 + rail_x_off, FLOOR_Y - 0.010, -47.40), Vector3(0.016, 0.014, 10.20)))
		grate_xf.append(_xf_box(Vector3(-16.60 + rail_x_off, FLOOR_Y - 0.010, -32.60), Vector3(0.016, 0.014, 10.20)))
	var zi: float = -52.55
	while zi <= -27.45:
		if absf(zi - CORE_CENTER.z) >= 2.38:
			grate_xf.append(_xf_box(Vector3(-16.60, FLOOR_Y - 0.011, zi), Vector3(0.88, 0.022, 0.022)))
		zi += 0.12
	_spawn_mm_boxes(tr, "TrenchOpenGratesMM", grate_xf, _mat_forged_steel)


func _build_core_mainframe() -> void:
	var core_root: Node3D = Node3D.new()
	core_root.name = "KomradMainframeCore"
	core_root.position = CORE_CENTER
	add_child(core_root)

	var scene: PackedScene = load(PATH_CORE_GLB) as PackedScene
	if scene != null:
		var inst: Node3D = scene.instantiate() as Node3D
		inst.name = "CoreTowerCAD"
		core_root.add_child(inst)
		_apply_cad_material_slots(inst, _build_server_slot_map())
		_disable_shadow_on_slot(inst, "glass")
		_core_rotor = inst.find_child("CoreRotorPivot", true, false) as Node3D
		if _core_rotor != null:
			_disable_shadows_recursive(_core_rotor)

	# Analytical Jolt Cylinder Proxy around Core Tower (r=2.36m, Y=0..8.4m)
	_add_cyl_proxy("MainframeCoreProxy", 2.36, 8.40, CORE_CENTER + Vector3(0.0, 4.20, 0.0))

	# Mount 4 Giant Live Channel-0 K.O.M.R.A.D.-84 Neural Eye CRT Quads + native Godot 4.7 AreaLight3D bounces!
	var ch0_mat: StandardMaterial3D = _crt_materials[0] if _crt_materials.size() > 0 else null
	for bi: int in range(4):
		var yaw: float = float(bi) * 90.0
		var bay_piv: Node3D = Node3D.new()
		bay_piv.name = "CoreCRTScreenBay_%d" % bi
		bay_piv.rotation_degrees = Vector3(0.0, yaw, 0.0)
		core_root.add_child(bay_piv)

		var crt_mount: Node3D = Node3D.new()
		crt_mount.name = "CoreCRTMount_%d" % bi
		crt_mount.position = Vector3(0.0, 3.65, 1.66)
		crt_mount.rotation_degrees = Vector3(8.0, 0.0, 0.0)
		bay_piv.add_child(crt_mount)

		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(1.22, 0.76)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "CoreCRTScreenQuad_%d" % bi
		mi.mesh = qm
		mi.position = Vector3(0.0, 0.0, 0.010)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if ch0_mat != null:
			mi.material_override = ch0_mat
		crt_mount.add_child(mi)

		# Directional green CRT bounce SpotLight3D (replaces heavy LTC AreaLight3D for 4K >= 60 FPS!)
		var al: SpotLight3D = SpotLight3D.new()
		al.name = "CoreCRTAreaLight_%d" % bi
		al.position = Vector3(0.0, 0.0, 0.14)
		al.rotation_degrees = Vector3(-10.0, 180.0, 0.0)
		al.spot_range = 5.4
		al.spot_angle = 74.0
		al.spot_attenuation = 1.35
		al.light_color = Color("#33ff66")
		al.light_energy = 11.5
		al.light_specular = 1.25
		al.light_volumetric_fog_energy = 0.0
		al.shadow_enabled = false
		crt_mount.add_child(al)

		_add_plaque(bay_piv, "CoreBayLabel_%d" % bi, Vector3(0.0, 4.30, 1.58), Vector3.ZERO, 0.74, 0.13, "K.O.M.R.A.D.-84", "МОЗГОВОЙ ЦЕНТР • К%d" % (bi + 1), Color("#33ff66"), true, false)

	var pit_glow: OmniLight3D = OmniLight3D.new()
	pit_glow.name = "CoreUnderGrateEmeraldGlow"
	pit_glow.position = CORE_CENTER + Vector3(0.0, 0.90, 0.0)
	pit_glow.light_color = Color("#33ff66")
	pit_glow.light_energy = 5.2
	pit_glow.omni_range = 6.8
	pit_glow.omni_attenuation = 1.40
	pit_glow.light_volumetric_fog_energy = 0.75
	pit_glow.shadow_enabled = false
	add_child(pit_glow)
	_core_undergrate_omni = pit_glow


func _build_tape_rack_rings() -> void:
	var racks_root: Node3D = Node3D.new()
	racks_root.name = "TapeDriveRackRings"
	add_child(racks_root)

	var scene: PackedScene = load(PATH_TAPE_RACK_GLB) as PackedScene
	if scene == null:
		return
	var rack_slots: Dictionary = _build_server_slot_map()
	rack_slots["glass_window"] = _mat_clear_bay_glass

	# 16 Soviet EC-5017 Magnetic Tape Racks forming two sweeping wings around radius 8.55m
	# Leaving East-West ceremonial aisle (Z=-42.1..-37.9) & North-South trench clear!
	var angles_deg: Array[float] = [
		-164.0, -146.0, -128.0, -110.0, 110.0, 128.0, 146.0, 164.0,
		-70.0, -52.0, -34.0, -16.0, 16.0, 34.0, 52.0, 70.0,
	]
	var radius_m: float = 8.55
	for ri: int in range(angles_deg.size()):
		var a_rad: float = deg_to_rad(angles_deg[ri])
		var r_x: float = CORE_CENTER.x + sin(a_rad) * radius_m
		var r_z: float = CORE_CENTER.z + cos(a_rad) * radius_m
		var rack_pos: Vector3 = Vector3(r_x, FLOOR_Y, r_z)

		var inst: Node3D = scene.instantiate() as Node3D
		inst.name = "TapeDriveRack_%02d" % ri
		inst.position = rack_pos
		var to_core: Vector3 = CORE_CENTER - rack_pos
		to_core.y = 0.0
		inst.rotation.y = atan2(to_core.x, to_core.z)
		racks_root.add_child(inst)
		_apply_cad_material_slots(inst, rack_slots)
		_disable_shadow_on_slot(inst, "glass")
		_rack_cable_tops.append(rack_pos + Vector3(0.0, 2.66, 0.0))

		_add_box_proxy("TapeRackProxy_%02d" % ri, Vector3(1.08, 2.60, 0.92), rack_pos + Vector3(0.0, 1.30, 0.0), Vector3(0.0, rad_to_deg(inst.rotation.y), 0.0))

		var rl: Node3D = inst.find_child("TapeReelL", true, false) as Node3D
		var rr: Node3D = inst.find_child("TapeReelR", true, false) as Node3D
		if rl != null:
			_disable_shadows_recursive(rl)
			_tape_reels.append({"node": rl, "phase": float(ri) * 0.73, "speed": 2.4 + float(ri % 3) * 0.6})
		if rr != null:
			_disable_shadows_recursive(rr)
			_tape_reels.append({"node": rr, "phase": float(ri) * 0.73 + 1.4, "speed": -2.2 - float(ri % 2) * 0.7})

		_add_plaque(inst, "RackIDPlaque", Vector3(0.0, 2.48, 0.472), Vector3.ZERO, 0.66, 0.088, "ЕС-5017 №%02d" % (ri + 1), "НАКОПИТЕЛЬ НА МЛ", Color("#ffb000"), false, false)


func _build_diagnostic_consoles() -> void:
	var cons_root: Node3D = Node3D.new()
	cons_root.name = "DiagnosticConsoles"
	add_child(cons_root)

	var scene: PackedScene = load(PATH_CRT_CLUSTER_GLB) as PackedScene
	if scene == null:
		return
	var chair_scene: PackedScene = load(PATH_DRAPED_CHAIR_GLB) as PackedScene if ResourceLoader.exists(PATH_DRAPED_CHAIR_GLB) else null
	var slots: Dictionary = _build_server_slot_map()

	# 4 Manned 3-Screen Diagnostic Console Clusters overlooking the Core (r = ~5.8m)
	var specs: Array[Dictionary] = [
		{"pos": Vector3(-12.20, FLOOR_Y, -43.80), "aim": CORE_CENTER, "label": "TERMINAL A • I/O MATRIX"},
		{"pos": Vector3(-12.20, FLOOR_Y, -36.20), "aim": CORE_CENTER, "label": "TERMINAL B • KGB TELEMETRY"},
		{"pos": Vector3(-21.00, FLOOR_Y, -43.80), "aim": CORE_CENTER, "label": "TERMINAL C • CRYO CONTROL"},
		{"pos": Vector3(-21.00, FLOOR_Y, -36.20), "aim": CORE_CENTER, "label": "TERMINAL D • CYBER-DEFENSE"},
	]
	for idx: int in range(specs.size()):
		var sp: Dictionary = specs[idx]
		var cpos: Vector3 = sp["pos"] as Vector3
		var aim: Vector3 = sp["aim"] as Vector3
		var inst: Node3D = scene.instantiate() as Node3D
		inst.name = "CRTTerminalCluster_%d" % idx
		inst.position = cpos
		var dir_v: Vector3 = aim - cpos
		dir_v.y = 0.0
		inst.rotation.y = atan2(dir_v.x, dir_v.z)
		cons_root.add_child(inst)
		_apply_cad_material_slots(inst, slots)
		_add_box_proxy("ConsoleDeskProxy_%d" % idx, Vector3(1.74, 1.68, 1.02), cpos + Vector3(0.0, 0.84, 0.0), Vector3(0.0, rad_to_deg(inst.rotation.y), 0.0))

		_mount_console_crts(inst)

		var back_dir: Vector3 = -dir_v.normalized()
		if chair_scene != null:
			var ch_pos: Vector3 = cpos + back_dir * 0.98
			var ch_inst: Node3D = chair_scene.instantiate() as Node3D
			ch_inst.name = "ConsoleDrapedChair_%d" % idx
			ch_inst.position = ch_pos
			ch_inst.rotation_degrees = Vector3(0.0, rad_to_deg(inst.rotation.y) + (16.0 if idx % 2 == 0 else -14.0), 0.0)
			cons_root.add_child(ch_inst)
			_apply_cad_material_slots(ch_inst, slots)
			_disable_all_shadows(ch_inst)
			_add_cyl_proxy("ConsoleChairProxy_%d" % idx, 0.34, 1.05, ch_pos + Vector3(0.0, 0.525, 0.0))

		# Tight warm sodium/amber desk work pool contrasting against green & cryo-blue cathedral!
		var task_spot: SpotLight3D = SpotLight3D.new()
		task_spot.name = "ConsoleTaskSodium_%d" % idx
		task_spot.position = cpos + Vector3(0.0, 3.10, 0.0) + back_dir * 0.35
		task_spot.look_at_from_position(task_spot.position, cpos + Vector3(0.0, 0.90, 0.0), Vector3.UP)
		task_spot.light_color = Color("#ff9e3b")
		task_spot.light_energy = 18.0
		task_spot.spot_range = 5.2
		task_spot.spot_angle = 40.0
		task_spot.spot_attenuation = 1.65
		task_spot.light_volumetric_fog_energy = 0.20
		task_spot.shadow_enabled = false
		add_child(task_spot)
		_facility_lights.append({"light": task_spot, "base": 18.0})


func _mount_console_crts(parent_desk: Node3D) -> void:
	var specs: Array[Dictionary] = [
		{"name": "CenterScreen", "pos": Vector3(0.0, 1.50, -0.02), "yaw": 0.0, "w": 0.50, "h": 0.32, "ch": 1},
		{"name": "LeftScreen", "pos": Vector3(-0.58, 1.48, 0.09), "yaw": 24.0, "w": 0.40, "h": 0.28, "ch": 2},
		{"name": "RightScreen", "pos": Vector3(0.58, 1.48, 0.09), "yaw": -24.0, "w": 0.40, "h": 0.28, "ch": 3},
	]
	for sp: Dictionary in specs:
		var holder: Node3D = Node3D.new()
		holder.name = str(sp["name"]) + "_Mount"
		holder.position = sp["pos"] as Vector3
		var b_y: Basis = Basis(Vector3.UP, deg_to_rad(float(sp["yaw"])))
		var b_x: Basis = Basis(Vector3.RIGHT, deg_to_rad(-6.0))
		holder.transform = Transform3D(b_y * b_x, holder.position)
		parent_desk.add_child(holder)

		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(float(sp["w"]), float(sp["h"]))
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = str(sp["name"])
		mi.mesh = qm
		mi.position = Vector3(0.0, 0.0, 0.010)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ch_i: int = int(sp["ch"])
		if ch_i < _crt_materials.size():
			mi.material_override = _crt_materials[ch_i]
		holder.add_child(mi)


func _build_cryo_chillers() -> void:
	var cryo_root: Node3D = Node3D.new()
	cryo_root.name = "CryoChillerUnits"
	add_child(cryo_root)

	var scene: PackedScene = load(PATH_CRYO_CHILLER_GLB) as PackedScene
	if scene == null:
		return
	var slots: Dictionary = _build_server_slot_map()

	# 4 Heavy Twin-Vessel Freon Cryo-Chiller Units in outer corners (clear of staircases & balcony!)
	var chiller_specs: Array[Dictionary] = [
		{"pos": Vector3(-5.20, FLOOR_Y, -46.80), "rot_y": -135.0},
		{"pos": Vector3(-5.20, FLOOR_Y, -33.20), "rot_y": -45.0},
		{"pos": Vector3(-27.00, FLOOR_Y, -48.20), "rot_y": 135.0},
		{"pos": Vector3(-27.00, FLOOR_Y, -31.80), "rot_y": 45.0},
	]
	for ci: int in range(chiller_specs.size()):
		var sp: Dictionary = chiller_specs[ci]
		var pos: Vector3 = sp["pos"] as Vector3
		var ry: float = float(sp["rot_y"])
		var inst: Node3D = scene.instantiate() as Node3D
		inst.name = "CryoChiller_%d" % ci
		inst.position = pos
		inst.rotation_degrees = Vector3(0.0, ry, 0.0)
		cryo_root.add_child(inst)
		_apply_cad_material_slots(inst, slots)
		_disable_shadow_on_slot(inst, "glass")
		_add_box_proxy("CryoChillerProxy_%d" % ci, Vector3(2.20, 2.90, 1.28), pos + Vector3(0.0, 1.45, 0.0), Vector3(0.0, ry, 0.0))

		var cryo_fill: OmniLight3D = OmniLight3D.new()
		cryo_fill.name = "CryoChillerFill_%d" % ci
		cryo_fill.position = pos.lerp(CORE_CENTER, 0.28) + Vector3(0.0, 1.95, 0.0)
		cryo_fill.light_color = Color("#74cef5")
		cryo_fill.light_energy = 12.2
		cryo_fill.omni_range = 6.6
		cryo_fill.omni_attenuation = 1.40
		cryo_fill.light_volumetric_fog_energy = 0.25
		cryo_fill.shadow_enabled = false
		cryo_root.add_child(cryo_fill)
		_facility_lights.append({"light": cryo_fill, "base": 11.5})

		# Insulated overhead coolant header rising straight to ceiling pipe rack, then cleanly toward Core Crown
		var pipe_start: Vector3 = pos + Vector3(0.0, 2.94, 0.0)
		var pipe_top: Vector3 = pos + Vector3(0.0, HALL_HEIGHT - 0.55, 0.0)
		var pipe_end: Vector3 = CORE_CENTER + Vector3(0.0, 6.45, 0.0)
		_add_catenary_cable(cryo_root, "CryoRiser_%d" % ci, pipe_start, pipe_top, 0.0, 0.074, _mat_olive_cad if ci % 2 == 1 else _mat_alarm_red)
		_add_catenary_cable(cryo_root, "CryoOverheadLink_%d" % ci, pipe_top, pipe_end, -0.45, 0.070, _mat_olive_cad if ci % 2 == 1 else _mat_alarm_red)


func _build_organic_and_livedin_zones() -> void:
	var org: Node3D = Node3D.new()
	org.name = "OrganicAndLivedInZones"
	add_child(org)

	var slots: Dictionary = _build_server_slot_map()

	# 1. West Ceremonial Apse Monument: Bronze "Spirit of Cybernetics & Peaceful Atom" Bust
	var bust_scene: PackedScene = load(PATH_BUST_GLB) as PackedScene if ResourceLoader.exists(PATH_BUST_GLB) else null
	if bust_scene != null:
		var bpos: Vector3 = Vector3(-29.35, FLOOR_Y, PORTAL_Z_CENTER)
		var binst: Node3D = bust_scene.instantiate() as Node3D
		binst.name = "CyberneticsMonumentBust"
		binst.position = bpos
		binst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		org.add_child(binst)
		_apply_cad_material_slots(binst, slots)
		_add_box_proxy("CyberBustProxy", Vector3(0.92, 2.58, 0.92), bpos + Vector3(0.0, 1.29, 0.0))
		_add_plaque(binst, "BustPedestalPlaque", Vector3(0.0, 0.92, 0.268), Vector3.ZERO, 0.44, 0.18, "K.O.M.R.A.D.-84", "ДУХ КИБЕРНЕТИКИ", Color("#ffb000"), true, true)

		var bust_spot: SpotLight3D = SpotLight3D.new()
		bust_spot.name = "CyberBustHeroSpot"
		bust_spot.position = bpos + Vector3(3.15, 3.85, 0.0)
		bust_spot.look_at_from_position(bust_spot.position, bpos + Vector3(-0.35, 1.90, 0.0), Vector3.UP)
		bust_spot.light_color = Color("#ffc682")
		bust_spot.light_energy = 28.0
		bust_spot.spot_range = 9.8
		bust_spot.spot_angle = 64.0
		bust_spot.spot_attenuation = 1.35
		bust_spot.light_volumetric_fog_energy = 0.65
		bust_spot.shadow_enabled = false
		org.add_child(bust_spot)
		_facility_lights.append({"light": bust_spot, "base": 28.0})

		var apse_fill: OmniLight3D = OmniLight3D.new()
		apse_fill.name = "WestApseCeremonialFill"
		apse_fill.position = Vector3(-27.60, FLOOR_Y + 3.15, PORTAL_Z_CENTER)
		apse_fill.light_color = Color("#cbe8be")
		apse_fill.light_energy = 9.2
		apse_fill.omni_range = 10.6
		apse_fill.omni_attenuation = 1.35
		apse_fill.light_volumetric_fog_energy = 0.18
		apse_fill.shadow_enabled = false
		org.add_child(apse_fill)
		_facility_lights.append({"light": apse_fill, "base": 9.2})

	# 2. Alternating Organic Potted Ferns & Tall Soviet Rubber Plants (breaks clone repetition!)
	var fern_scene: PackedScene = load(PATH_FERN_GLB) as PackedScene if ResourceLoader.exists(PATH_FERN_GLB) else null
	var rubber_scene: PackedScene = load(PATH_RUBBER_PLANT_GLB) as PackedScene if ResourceLoader.exists(PATH_RUBBER_PLANT_GLB) else null
	var plant_specs: Array[Dictionary] = [
		{"name": "PottedFern_WestN", "scene": fern_scene, "pos": Vector3(-28.60, FLOOR_Y, -42.40), "ry": 24.0},
		{"name": "PottedFern_WestS", "scene": fern_scene, "pos": Vector3(-28.60, FLOOR_Y, -37.60), "ry": -24.0},
		{"name": "OrganicRubberPlant_EastN", "scene": rubber_scene, "pos": Vector3(-2.60, FLOOR_Y, -43.55), "ry": -125.0},
		{"name": "OrganicRubberPlant_EastS", "scene": rubber_scene, "pos": Vector3(-2.60, FLOOR_Y, -36.45), "ry": 125.0},
		{"name": "OrganicRubberPlant_NW", "scene": rubber_scene, "pos": Vector3(-29.20, FLOOR_Y, -44.90), "ry": 42.0},
		{"name": "OrganicRubberPlant_SW", "scene": rubber_scene, "pos": Vector3(-29.20, FLOOR_Y, -35.10), "ry": -38.0},
	]
	for fi: int in range(plant_specs.size()):
		var fs: Dictionary = plant_specs[fi]
		var p_sc: PackedScene = fs["scene"] as PackedScene
		if p_sc == null:
			p_sc = fern_scene
		if p_sc == null:
			continue
		var fpos: Vector3 = fs["pos"] as Vector3
		var finst: Node3D = p_sc.instantiate() as Node3D
		finst.name = str(fs["name"])
		finst.position = fpos
		finst.rotation_degrees = Vector3(0.0, float(fs["ry"]), 0.0)
		org.add_child(finst)
		_apply_cad_material_slots(finst, slots)
		_disable_all_shadows(finst)
		_add_cyl_proxy("OrganicPlantProxy_%d" % fi, 0.36, 1.35, fpos + Vector3(0.0, 0.675, 0.0))

	# 2b. 2 Lived-In Night-Shift Rolling Oscilloscope Diagnostic Service Carts
	var cart_scene: PackedScene = load(PATH_SERVICE_CART_GLB) as PackedScene if ResourceLoader.exists(PATH_SERVICE_CART_GLB) else null
	if cart_scene != null:
		var cart_specs: Array[Dictionary] = [
			{"name": "ServiceCart_NE", "pos": Vector3(-7.60, FLOOR_Y, -44.60), "ry": -34.0},
			{"name": "ServiceCart_SW", "pos": Vector3(-24.80, FLOOR_Y, -35.20), "ry": 148.0},
		]
		for ci_c: int in range(cart_specs.size()):
			var cs_d: Dictionary = cart_specs[ci_c]
			var cpos: Vector3 = cs_d["pos"] as Vector3
			var cry: float = float(cs_d["ry"])
			var cinst: Node3D = cart_scene.instantiate() as Node3D
			cinst.name = str(cs_d["name"])
			cinst.position = cpos
			cinst.rotation_degrees = Vector3(0.0, cry, 0.0)
			org.add_child(cinst)
			_apply_cad_material_slots(cinst, slots)
			_disable_all_shadows(cinst)
			_add_box_proxy("ServiceCartProxy_%d" % ci_c, Vector3(1.12, 1.22, 0.60), cpos + Vector3(0.0, 0.61, 0.0), Vector3(0.0, cry, 0.0))

	# 3. 2 EC-7012 Punch-Card Sorter Workstations w/ Curled Paper Cascades & Draped-Jacket Chairs
	var sorter_scene: PackedScene = load(PATH_PUNCH_SORTER_GLB) as PackedScene if ResourceLoader.exists(PATH_PUNCH_SORTER_GLB) else null
	var chair_scene: PackedScene = load(PATH_DRAPED_CHAIR_GLB) as PackedScene if ResourceLoader.exists(PATH_DRAPED_CHAIR_GLB) else null
	if sorter_scene != null:
		var sorter_specs: Array[Dictionary] = [
			{"name": "PunchSorter_N", "pos": Vector3(-13.80, FLOOR_Y, -49.20), "ry": 0.0, "chair_off": Vector3(0.20, 0.0, 1.05)},
			{"name": "PunchSorter_S", "pos": Vector3(-13.80, FLOOR_Y, -30.80), "ry": 180.0, "chair_off": Vector3(-0.20, 0.0, -1.05)},
		]
		for si: int in range(sorter_specs.size()):
			var ss: Dictionary = sorter_specs[si]
			var spos: Vector3 = ss["pos"] as Vector3
			var sry: float = float(ss["ry"])
			var sinst: Node3D = sorter_scene.instantiate() as Node3D
			sinst.name = str(ss["name"])
			sinst.position = spos
			sinst.rotation_degrees = Vector3(0.0, sry, 0.0)
			org.add_child(sinst)
			_apply_cad_material_slots(sinst, slots)
			_add_box_proxy("PunchSorterProxy_%d" % si, Vector3(1.70, 1.54, 0.94), spos + Vector3(0.0, 0.77, 0.0), Vector3(0.0, sry, 0.0))

			if chair_scene != null:
				var cpos: Vector3 = spos + (ss["chair_off"] as Vector3)
				var cinst: Node3D = chair_scene.instantiate() as Node3D
				cinst.name = "SorterChair_%d" % si
				cinst.position = cpos
				cinst.rotation_degrees = Vector3(0.0, sry + (165.0 if si == 0 else -15.0), 0.0)
				org.add_child(cinst)
				_apply_cad_material_slots(cinst, slots)
				_disable_all_shadows(cinst)
				_add_cyl_proxy("SorterChairProxy_%d" % si, 0.34, 1.05, cpos + Vector3(0.0, 0.525, 0.0))

			var s_spot: SpotLight3D = SpotLight3D.new()
			s_spot.name = "SorterTaskSodium_%d" % si
			s_spot.position = spos + Vector3(0.0, 3.25, 0.45 if si == 0 else -0.45)
			s_spot.look_at_from_position(s_spot.position, spos + Vector3(0.0, 0.90, 0.0), Vector3.UP)
			s_spot.light_color = Color("#ffaa52")
			s_spot.light_energy = 8.8
			s_spot.spot_range = 5.0
			s_spot.spot_angle = 46.0
			s_spot.spot_attenuation = 1.60
			s_spot.light_volumetric_fog_energy = 0.0
			s_spot.shadow_enabled = false
			org.add_child(s_spot)
			_facility_lights.append({"light": s_spot, "base": 8.8})

	# 4. 4 Organic Floor Cable-Octopus Junction Hubs tucked cleanly into perimeter chiller/stair bays
	var pile_scene: PackedScene = load(PATH_CABLE_PILE_GLB) as PackedScene if ResourceLoader.exists(PATH_CABLE_PILE_GLB) else null
	if pile_scene != null:
		var pile_positions: Array[Vector3] = [
			Vector3(-27.80, FLOOR_Y, -48.60),
			Vector3(-27.80, FLOOR_Y, -31.40),
			Vector3(-5.40, FLOOR_Y, -48.60),
			Vector3(-5.40, FLOOR_Y, -31.40),
		]
		for pi: int in range(pile_positions.size()):
			var ppos: Vector3 = pile_positions[pi]
			var pinst: Node3D = pile_scene.instantiate() as Node3D
			pinst.name = "OrganicCableHub_%d" % pi
			pinst.position = ppos
			pinst.rotation_degrees = Vector3(0.0, float(pi) * 47.0, 0.0)
			org.add_child(pinst)
			_apply_cad_material_slots(pinst, slots)
			_disable_all_shadows(pinst)
			_add_cyl_proxy("CableHubProxy_%d" % pi, 0.56, 2.40, ppos + Vector3(0.0, 1.20, 0.0))


func _build_techno_nest_canopy() -> void:
	var nest: Node3D = Node3D.new()
	nest.name = "TechnoNestCanopyAndRigs"
	add_child(nest)

	var slots: Dictionary = _build_server_slot_map()

	# 1. 10 Overhead Cable-Ladder Arches across Y = FLOOR_Y + HALL_HEIGHT (23.40m) ceiling
	var arch_scene: PackedScene = load(PATH_CABLE_ARCH_GLB) as PackedScene
	if arch_scene != null:
		var arch_configs: Array[Dictionary] = [
			{"pos": Vector3(-22.40, FLOOR_Y + HALL_HEIGHT, -40.00), "rot_y": 90.0},
			{"pos": Vector3(-10.80, FLOOR_Y + HALL_HEIGHT, -40.00), "rot_y": 90.0},
			{"pos": Vector3(-16.60, FLOOR_Y + HALL_HEIGHT, -46.00), "rot_y": 0.0},
			{"pos": Vector3(-16.60, FLOOR_Y + HALL_HEIGHT, -34.00), "rot_y": 0.0},
			{"pos": Vector3(-21.20, FLOOR_Y + HALL_HEIGHT, -44.60), "rot_y": 45.0},
			{"pos": Vector3(-21.20, FLOOR_Y + HALL_HEIGHT, -35.40), "rot_y": -45.0},
			{"pos": Vector3(-12.00, FLOOR_Y + HALL_HEIGHT, -44.60), "rot_y": -45.0},
			{"pos": Vector3(-12.00, FLOOR_Y + HALL_HEIGHT, -35.40), "rot_y": 45.0},
			{"pos": Vector3(-26.40, FLOOR_Y + HALL_HEIGHT, -40.00), "rot_y": 90.0},
			{"pos": Vector3(-6.40, FLOOR_Y + HALL_HEIGHT, -40.00), "rot_y": 90.0},
		]
		for ai: int in range(arch_configs.size()):
			var ac: Dictionary = arch_configs[ai]
			var inst: Node3D = arch_scene.instantiate() as Node3D
			inst.name = "CableNestArch_%d" % ai
			inst.position = ac["pos"] as Vector3
			inst.rotation_degrees = Vector3(0.0, float(ac["rot_y"]), 0.0)
			nest.add_child(inst)
			_apply_cad_material_slots(inst, slots)

	# 2. 6 Ceiling-Hung 3-Screen CRT Monitor Gimbals orbiting the upper Core Cathedral nave!
	var rig_scene: PackedScene = load(PATH_SUSP_RIG_GLB) as PackedScene
	if rig_scene != null:
		for rgi: int in range(6):
			var r_ang: float = deg_to_rad(30.0 + float(rgi) * 60.0)
			var rpos: Vector3 = Vector3(CORE_CENTER.x + sin(r_ang) * 4.70, FLOOR_Y + HALL_HEIGHT, CORE_CENTER.z + cos(r_ang) * 4.70)
			var rinst: Node3D = rig_scene.instantiate() as Node3D
			rinst.name = "SuspendedMonitorRig_%d" % rgi
			rinst.position = rpos
			var dir_c: Vector3 = CORE_CENTER - rpos
			dir_c.y = 0.0
			rinst.rotation.y = atan2(-dir_c.x, -dir_c.z)
			nest.add_child(rinst)
			_apply_cad_material_slots(rinst, slots)
			_mount_suspended_rig_crts(rinst)

	# 3. 24 Radial Umbilicals + 16 Direct Rack Trunks + 8 Floor-Sweeping Snakes (SurfaceTool)
	var st_cables: SurfaceTool = SurfaceTool.new()
	st_cables.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_copper: SurfaceTool = SurfaceTool.new()
	st_copper.begin(Mesh.PRIMITIVE_TRIANGLES)

	for ci: int in range(24):
		var ang: float = TAU * float(ci) / 24.0
		var r_end: float = 8.40 if ci % 2 == 0 else 10.60
		var p_start: Vector3 = CORE_CENTER + Vector3(sin(ang) * 1.75, 6.25, cos(ang) * 1.75)
		var y_end: float = FLOOR_Y + (4.55 if ci % 2 == 0 else 7.65)
		var p_end: Vector3 = CORE_CENTER + Vector3(sin(ang) * r_end, y_end - FLOOR_Y, cos(ang) * r_end)
		var sag_m: float = 0.95 + float(ci % 3) * 0.35
		var rad_m: float = 0.044 if ci % 2 == 0 else 0.028
		var target_st: SurfaceTool = st_copper if ci % 5 == 2 else st_cables
		_append_catenary_to_st(target_st, p_start, p_end, sag_m, rad_m)

	for rki: int in range(_rack_cable_tops.size()):
		var r_top: Vector3 = _rack_cable_tops[rki]
		var to_c: Vector3 = CORE_CENTER - r_top
		to_c.y = 0.0
		var c_dir: Vector3 = to_c.normalized()
		var c_end: Vector3 = CORE_CENTER - c_dir * 1.78 + Vector3(0.0, 5.90, 0.0)
		_append_catenary_to_st(st_cables if rki % 3 != 1 else st_copper, r_top, c_end, 0.55, 0.036)

	# 4. Bolted Yellow/Black Rubber Floor Cable-Protector Ramps linking Console/Hub runs cleanly
	var ramp_specs: Array[Array] = [
		[Vector3(-11.40, FLOOR_Y, -45.30), 45.0],
		[Vector3(-11.40, FLOOR_Y, -34.70), -45.0],
		[Vector3(-21.60, FLOOR_Y, -45.30), -45.0],
		[Vector3(-21.60, FLOOR_Y, -34.70), 45.0],
	]
	for ri_r: int in range(ramp_specs.size()):
		_add_cable_ramp(nest, "FloorCableRamp_%d" % ri_r, ramp_specs[ri_r][0] as Vector3, float(ramp_specs[ri_r][1]))

	st_cables.generate_normals()
	var cable_mi: MeshInstance3D = MeshInstance3D.new()
	cable_mi.name = "TechnoNestUmbilicalWeb"
	cable_mi.mesh = st_cables.commit()
	cable_mi.material_override = _mat_cable
	nest.add_child(cable_mi)

	st_copper.generate_normals()
	var cup_mi: MeshInstance3D = MeshInstance3D.new()
	cup_mi.name = "TechnoNestCopperRuns"
	cup_mi.mesh = st_copper.commit()
	cup_mi.material_override = _mat_copper
	nest.add_child(cup_mi)


func _add_cable_ramp(parent: Node3D, r_name: String, pos: Vector3, yaw_deg: float) -> void:
	var r_root: Node3D = Node3D.new()
	r_root.name = r_name
	r_root.position = pos
	r_root.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(r_root)
	_add_box(r_root, "RampBody", Vector3(1.80, 0.042, 0.42), Vector3(0.0, 0.021, 0.0), _mat_rubber_ramp)
	_add_box(r_root, "RampYellowLid", Vector3(1.76, 0.018, 0.22), Vector3(0.0, 0.046, 0.0), _mat_chevron)
	_add_cyl(r_root, "RampInnerCable", 0.024, 2.25, Vector3(0.0, 0.022, 0.0), _mat_cable, Vector3(0.0, 0.0, 90.0), 10)
	for bx: float in [-0.76, 0.0, 0.76]:
		for bz: float in [-0.17, 0.17]:
			_add_cyl(r_root, "RampBolt_%d_%d" % [int(bx * 100.0), int(bz * 100.0)], 0.012, 0.020, Vector3(bx, 0.048, bz), _mat_brass, Vector3.ZERO, 6)


func _mount_suspended_rig_crts(rig_inst: Node3D) -> void:
	var arm_specs: Array[Dictionary] = [
		{"yaw": -28.0, "x": -0.62, "z": 0.06, "ch": 2},
		{"yaw": 0.0, "x": 0.0, "z": 0.15, "ch": 1},
		{"yaw": 28.0, "x": 0.62, "z": 0.06, "ch": 3},
	]
	for i: int in range(arm_specs.size()):
		var sp: Dictionary = arm_specs[i]
		var arm_node: Node3D = Node3D.new()
		arm_node.name = "SuspCRTArm_%d" % i
		arm_node.position = Vector3(0.0, -1.78, 0.0)
		arm_node.rotation_degrees = Vector3(0.0, float(sp["yaw"]), 0.0)
		rig_inst.add_child(arm_node)

		var crt_node: Node3D = Node3D.new()
		crt_node.name = "SuspCRTNode_%d" % i
		crt_node.position = Vector3(float(sp["x"]), -0.40, float(sp["z"]))
		crt_node.rotation_degrees = Vector3(16.0, 0.0, 0.0)
		arm_node.add_child(crt_node)

		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(0.52, 0.34)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "SuspCRTScreenQuad_%d" % i
		mi.mesh = qm
		mi.position = Vector3(0.0, 0.0, 0.010)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ch_i: int = int(sp["ch"])
		if ch_i < _crt_materials.size():
			mi.material_override = _crt_materials[ch_i]
		crt_node.add_child(mi)


func _build_server_occluders() -> void:
	var occ_root: Node3D = Node3D.new()
	occ_root.name = "ServerRoomOccluders"
	add_child(occ_root)

	var h_wx: float = HALL_X_MAX - HALL_X_MIN
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5

	var occ_specs: Array[Array] = [
		["Occ_Srv_Floor", Vector3(h_wx + 0.60, 0.24, h_wz + 0.60), Vector3(h_cx, FLOOR_Y - 0.56, h_cz)],
		["Occ_Srv_Ceil", Vector3(h_wx + 0.60, 0.24, h_wz + 0.60), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.16, h_cz)],
		["Occ_Srv_West", Vector3(0.32, HALL_HEIGHT + 0.40, h_wz + 0.40), Vector3(HALL_X_MIN - 0.18, FLOOR_Y + HALL_HEIGHT * 0.5, h_cz)],
		["Occ_Srv_North", Vector3(h_wx + 0.40, HALL_HEIGHT + 0.40, 0.32), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MIN - 0.18)],
		["Occ_Srv_South", Vector3(h_wx + 0.40, HALL_HEIGHT + 0.40, 0.32), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MAX + 0.18)],
		["Occ_Srv_EastN", Vector3(0.32, HALL_HEIGHT + 0.40, 10.90), Vector3(HALL_X_MAX, FLOOR_Y + HALL_HEIGHT * 0.5, -47.55)],
		["Occ_Srv_EastS", Vector3(0.32, HALL_HEIGHT + 0.40, 10.90), Vector3(HALL_X_MAX, FLOOR_Y + HALL_HEIGHT * 0.5, -32.45)],
		["Occ_Srv_EastHeader", Vector3(0.32, 5.00, 4.40), Vector3(HALL_X_MAX, FLOOR_Y + 5.90, PORTAL_Z_CENTER)],
	]
	for sp: Array in occ_specs:
		var oi: OccluderInstance3D = OccluderInstance3D.new()
		oi.name = str(sp[0])
		var bo: BoxOccluder3D = BoxOccluder3D.new()
		bo.size = sp[1] as Vector3
		oi.occluder = bo
		oi.position = sp[2] as Vector3
		occ_root.add_child(oi)
		_server_occluders.append(oi)


func _build_lighting_and_probe() -> void:
	var lroot: Node3D = Node3D.new()
	lroot.name = "ServerRoomLightingAndProbe"
	add_child(lroot)

	# 1. Dedicated Interior ReflectionProbe covering full 30m x 26m x 8.4m Cathedral + Vestibule
	var probe: ReflectionProbe = ReflectionProbe.new()
	probe.name = "ServerRoomReflectionProbe"
	probe.position = Vector3(-14.60, FLOOR_Y + 4.20, -40.00)
	probe.size = Vector3(35.0, 9.4, 27.6)
	probe.interior = true
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.intensity = 1.25
	probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	probe.ambient_color = Color("#142b23")
	probe.ambient_color_energy = 0.44
	lroot.add_child(probe)

	# 2. Primary Hero Cold Mercury Ceiling Key SpotLight3D (only 1 shadow-caster for 4K 60+ FPS!)
	var core_key: SpotLight3D = SpotLight3D.new()
	core_key.name = "CoreCathedralMercuryKey"
	core_key.position = CORE_CENTER + Vector3(3.20, 7.80, 0.0)
	core_key.look_at_from_position(core_key.position, CORE_CENTER + Vector3(0.0, 2.20, 0.0), Vector3.UP)
	core_key.light_color = Color("#7cb8d6")
	core_key.light_energy = 42.0
	core_key.spot_range = 16.5
	core_key.spot_angle = 56.0
	core_key.spot_attenuation = 1.25
	core_key.light_volumetric_fog_energy = 0.90
	core_key.shadow_enabled = true
	core_key.distance_fade_enabled = false
	lroot.add_child(core_key)
	_facility_lights.append({"light": core_key, "base": 42.0})

	# 2b. Living Mainframe Emerald Breathing Heart (exempt from brownouts!)
	var core_pulse: OmniLight3D = OmniLight3D.new()
	core_pulse.name = "CoreEmeraldPulseOmni"
	core_pulse.position = CORE_CENTER + Vector3(0.0, 3.65, 0.0)
	core_pulse.light_color = Color("#33ff66")
	core_pulse.light_energy = _core_pulse_base_energy
	core_pulse.omni_range = 9.2
	core_pulse.omni_attenuation = 1.40
	core_pulse.light_volumetric_fog_energy = 0.70
	core_pulse.shadow_enabled = false
	lroot.add_child(core_pulse)
	_core_pulse_omni = core_pulse

	# 3. Vestibule Warm Tungsten Pool (framing the dramatic reveal into the huge emerald/blue cathedral!)
	var vest_light: OmniLight3D = OmniLight3D.new()
	vest_light.name = "VestibuleLight"
	vest_light.position = Vector3(0.30, FLOOR_Y + 3.10, PORTAL_Z_CENTER)
	vest_light.light_color = Color("#eab976")
	vest_light.light_energy = 7.2
	vest_light.omni_range = 7.4
	vest_light.omni_attenuation = 1.40
	vest_light.light_volumetric_fog_energy = 0.12
	vest_light.shadow_enabled = false
	lroot.add_child(vest_light)
	_facility_lights.append({"light": vest_light, "base": 7.2})

	var vest_spot: SpotLight3D = SpotLight3D.new()
	vest_spot.name = "VestibuleLspSpot"
	vest_spot.position = Vector3(0.35, FLOOR_Y + VEST_HEIGHT - 0.14, PORTAL_Z_CENTER)
	vest_spot.look_at_from_position(vest_spot.position, Vector3(0.35, FLOOR_Y, PORTAL_Z_CENTER), Vector3.FORWARD)
	vest_spot.light_color = Color("#ffd598")
	vest_spot.light_energy = 10.5
	vest_spot.spot_range = 6.2
	vest_spot.spot_angle = 68.0
	vest_spot.spot_attenuation = 1.40
	vest_spot.light_volumetric_fog_energy = 0.20
	vest_spot.shadow_enabled = false
	lroot.add_child(vest_spot)
	_facility_lights.append({"light": vest_spot, "base": 10.5})

	# 4. Sculpted Mercury-Blue Architectural Vault & Stair/Balcony Fills (lean Forward+ budget for 4K >= 60 FPS!)
	var vault_fills: Array[Dictionary] = [
		{"pos": Vector3(-23.20, FLOOR_Y + 7.15, -40.00), "col": Color("#74b2d6"), "e": 10.4, "r": 17.5},
		{"pos": Vector3(-9.80, FLOOR_Y + 7.15, -40.00), "col": Color("#6ec2a8"), "e": 9.8, "r": 17.0},
		{"pos": Vector3(-6.20, FLOOR_Y + 5.60, -49.20), "col": Color("#ffbe76"), "e": 6.8, "r": 10.5},
		{"pos": Vector3(-6.20, FLOOR_Y + 5.60, -30.80), "col": Color("#ffbe76"), "e": 6.8, "r": 10.5},
	]
	for fi: int in range(vault_fills.size()):
		var vd: Dictionary = vault_fills[fi]
		var fill: OmniLight3D = OmniLight3D.new()
		fill.name = "CathedralVaultFill_%d" % fi
		fill.position = vd["pos"] as Vector3
		fill.light_color = vd["col"] as Color
		var base_e: float = float(vd["e"])
		fill.light_energy = base_e
		fill.omni_range = float(vd["r"])
		fill.omni_attenuation = 1.42
		fill.light_volumetric_fog_energy = 0.0
		fill.shadow_enabled = false
		lroot.add_child(fill)
		_facility_lights.append({"light": fill, "base": base_e})
		if fi == 1:
			_flicker_light = fill
			_flicker_base_energy = base_e

	# 5. Architectural Ceiling Caged LSP Fluorescent Fixtures (6 physical GLBs + 4 crisp down-pools)
	for lx: float in [-26.00, -16.60, -7.20]:
		for lz: float in [-47.20, -32.80]:
			_spawn_shared_prop(lroot, "CathedralLSP_%d_%d" % [int(-lx * 10.0), int(-lz * 10.0)], PATH_LSP_LAMP_GLB, Vector3(lx, FLOOR_Y + HALL_HEIGHT - 0.02, lz), Vector3(0.0, 90.0, 0.0))
	for dlx: float in [-24.40, -8.80]:
		for dlz: float in [-46.40, -33.60]:
			var lsp_down: SpotLight3D = SpotLight3D.new()
			lsp_down.name = "CathedralLSPDown_%d_%d" % [int(-dlx * 10.0), int(-dlz * 10.0)]
			lsp_down.position = Vector3(dlx, FLOOR_Y + HALL_HEIGHT - 0.26, dlz)
			lsp_down.look_at_from_position(lsp_down.position, Vector3(dlx, FLOOR_Y, dlz), Vector3.RIGHT)
			lsp_down.light_color = Color("#86ccb8")
			lsp_down.light_energy = 26.0
			lsp_down.spot_range = 12.2
			lsp_down.spot_angle = 74.0
			lsp_down.spot_attenuation = 1.28
			lsp_down.light_volumetric_fog_energy = 0.0
			lsp_down.shadow_enabled = false
			lroot.add_child(lsp_down)
			_facility_lights.append({"light": lsp_down, "base": 26.0})

	# 5b. Balcony & Staircase Perimeter Wall Bulkhead Cage Sconces (8 physical glowing cages + 2 corner balcony fills)
	var sconce_specs: Array[Dictionary] = [
		{"pos": Vector3(-26.60, FLOOR_Y + 6.45, HALL_Z_MIN + 0.06), "rot": Vector3(0.0, 0.0, 0.0)},
		{"pos": Vector3(-11.60, FLOOR_Y + 6.45, HALL_Z_MIN + 0.06), "rot": Vector3(0.0, 0.0, 0.0)},
		{"pos": Vector3(-26.60, FLOOR_Y + 6.45, HALL_Z_MAX - 0.06), "rot": Vector3(0.0, 180.0, 0.0)},
		{"pos": Vector3(-11.60, FLOOR_Y + 6.45, HALL_Z_MAX - 0.06), "rot": Vector3(0.0, 180.0, 0.0)},
		{"pos": Vector3(HALL_X_MIN + 0.06, FLOOR_Y + 6.45, -47.15), "rot": Vector3(0.0, 90.0, 0.0)},
		{"pos": Vector3(HALL_X_MIN + 0.06, FLOOR_Y + 6.45, -32.85), "rot": Vector3(0.0, 90.0, 0.0)},
		{"pos": Vector3(-8.80, FLOOR_Y + 3.00, HALL_Z_MIN + 0.06), "rot": Vector3(0.0, 0.0, 0.0)},
		{"pos": Vector3(-8.80, FLOOR_Y + 3.00, HALL_Z_MAX - 0.06), "rot": Vector3(0.0, 180.0, 0.0)},
	]
	for si_s: int in range(sconce_specs.size()):
		var sc_d: Dictionary = sconce_specs[si_s]
		_spawn_cage_lamp(lroot, "CathedralWallSconce_%d" % si_s, sc_d["pos"] as Vector3, sc_d["rot"] as Vector3, Vector3(1.15, 1.15, 1.15), _mat_lamp_bulb)
	for wz_s: float in [-48.20, -31.80]:
		var w_om: OmniLight3D = OmniLight3D.new()
		w_om.name = "WestBalconySconceFill_%d" % int(-wz_s * 10.0)
		w_om.position = Vector3(-29.80, FLOOR_Y + 6.35, wz_s)
		w_om.light_color = Color("#88c8b6")
		w_om.light_energy = 5.6
		w_om.omni_range = 9.5
		w_om.omni_attenuation = 1.40
		w_om.light_volumetric_fog_energy = 0.0
		w_om.shadow_enabled = false
		lroot.add_child(w_om)
		_facility_lights.append({"light": w_om, "base": 5.6})

	var red_bulb_mat: StandardMaterial3D = _make_std_mat("ArchBeaconRed", Color("#a81c18"), 0.1, 0.15)
	red_bulb_mat.emission_enabled = true
	red_bulb_mat.emission = Color("#ff2a2a")
	red_bulb_mat.emission_energy_multiplier = 2.6
	for bz: float in [-41.90, -38.10]:
		_spawn_cage_lamp(lroot, "ArchWarningBeacon_%d" % int(-bz * 10.0), Vector3(HALL_X_MAX + 0.15, FLOOR_Y + 3.55, bz), Vector3(0.0, 90.0, 0.0), Vector3(1.0, 1.0, 1.0), red_bulb_mat)

	var arch_red: OmniLight3D = OmniLight3D.new()
	arch_red.name = "ArchClearanceCrimsonOmni"
	arch_red.position = Vector3(HALL_X_MAX - 0.18, FLOOR_Y + 3.55, PORTAL_Z_CENTER)
	arch_red.light_color = Color("#ff2a2a")
	arch_red.light_energy = 2.6
	arch_red.omni_range = 4.5
	arch_red.omni_attenuation = 1.60
	arch_red.light_volumetric_fog_energy = 0.45
	arch_red.shadow_enabled = false
	lroot.add_child(arch_red)
	_arch_crimson_omni = arch_red


func _build_volumetrics_and_dust() -> void:
	var vroot: Node3D = Node3D.new()
	vroot.name = "ServerRoomVolumetricsAndDust"
	add_child(vroot)

	# Localized Forward+ FogVolumes (Central Core Emerald Haze + 4 Corner Cryo Mists)
	var fog_specs: Array[Dictionary] = [
		{
			"name": "MainframeCoreEmeraldHaze",
			"pos": CORE_CENTER + Vector3(0.0, 3.60, 0.0),
			"size": Vector3(11.50, 7.20, 11.50),
			"col": Color("#3ee07e"),
			"dens": 0.015,
			"drift1": Vector3(0.008, 0.012, -0.006),
			"drift2": Vector3(-0.010, 0.018, 0.008),
		},
		{
			"name": "CryoChillerMist_NE",
			"pos": Vector3(-5.80, FLOOR_Y + 1.10, -46.20),
			"size": Vector3(4.60, 2.20, 4.60),
			"col": Color("#80c6e8"),
			"dens": 0.025,
			"drift1": Vector3(-0.014, -0.006, 0.008),
			"drift2": Vector3(0.009, -0.010, -0.006),
		},
		{
			"name": "CryoChillerMist_SE",
			"pos": Vector3(-5.80, FLOOR_Y + 1.10, -33.80),
			"size": Vector3(4.60, 2.20, 4.60),
			"col": Color("#80c6e8"),
			"dens": 0.025,
			"drift1": Vector3(-0.014, -0.006, -0.008),
			"drift2": Vector3(0.009, -0.010, 0.006),
		},
		{
			"name": "CryoChillerMist_NW",
			"pos": Vector3(-26.40, FLOOR_Y + 1.10, -47.40),
			"size": Vector3(4.60, 2.20, 4.60),
			"col": Color("#80c6e8"),
			"dens": 0.025,
			"drift1": Vector3(0.014, -0.006, 0.008),
			"drift2": Vector3(-0.009, -0.010, -0.006),
		},
		{
			"name": "CryoChillerMist_SW",
			"pos": Vector3(-26.40, FLOOR_Y + 1.10, -32.60),
			"size": Vector3(4.60, 2.20, 4.60),
			"col": Color("#80c6e8"),
			"dens": 0.025,
			"drift1": Vector3(0.014, -0.006, -0.008),
			"drift2": Vector3(-0.009, -0.010, 0.006),
		},
	]
	for fs: Dictionary in fog_specs:
		var fv: FogVolume = FogVolume.new()
		fv.name = str(fs["name"])
		fv.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
		fv.size = fs["size"] as Vector3
		fv.position = fs["pos"] as Vector3
		var fmat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
			fs["col"] as Color,
			float(fs["dens"]),
			Vector3(0.24, 0.22, 0.24),
			Vector3(0.46, 0.40, 0.46),
			fs["drift1"] as Vector3,
			fs["drift2"] as Vector3,
			Vector3(0.30, 0.28, 0.30),
			0.14,
			0.45,
			1.15,
			0.80,
			0.22,
			1.55
		)
		fv.material = fmat
		vroot.add_child(fv)
		_owned_fog_mats.append(fmat)

	if ResourceLoader.exists(PATH_DUST_MOTE_SHADER):
		var dsh: Shader = load(PATH_DUST_MOTE_SHADER) as Shader
		_dust_material = ShaderMaterial.new()
		_dust_material.shader = dsh
		_dust_material.set_shader_parameter("brightness", 0.34)

		var dquad: QuadMesh = QuadMesh.new()
		dquad.size = Vector2(1.0, 1.0)
		dquad.material = _dust_material

		var dust_specs: Array[Dictionary] = [
			{
				"name": "CoreIonizedEmeraldDust",
				"pos": CORE_CENTER + Vector3(0.0, 3.40, 0.0),
				"ext": Vector3(6.20, 2.60, 6.20),
				"cnt": 64,
				"col": Color("#5cff99"),
				"grav": Vector3(0.0, 0.018, 0.0),
				"smin": 0.018,
				"smax": 0.040,
			},
			{
				"name": "CryoChillerVaporMotes",
				"pos": Vector3(-16.60, FLOOR_Y + 1.40, -40.00),
				"ext": Vector3(11.00, 1.15, 9.50),
				"cnt": 48,
				"col": Color("#98d8f8"),
				"grav": Vector3(-0.012, -0.014, 0.0),
				"smin": 0.016,
				"smax": 0.036,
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
	droot.name = "ServerRoomWeatheringDecals"
	add_child(droot)

	var scuff_tex: ImageTexture = _make_scuff_ring_texture()
	var tide_tex: ImageTexture = _make_damp_tide_texture()
	var grime_tex: ImageTexture = _make_floor_grime_texture()
	var cryo_ring_tex: ImageTexture = _make_cryo_condensation_texture()
	var st_komrad_tex: ImageTexture = _make_stencil_text_tex("ЭВМ КОМРАД-84", "#d49a2a")
	var st_access_tex: ImageTexture = _make_stencil_text_tex("ДОПУСК 3", "#b8362a")
	_decal_textures.append_array([scuff_tex, tide_tex, grime_tex, cryo_ring_tex, st_komrad_tex, st_access_tex])

	_spawn_decal(droot, "CryoCondensationRing_NE", Vector3(-5.20, FLOOR_Y + 0.04, -46.80), Vector3(3.20, 0.22, 3.00), Vector3.ZERO, cryo_ring_tex, 0.72)
	_spawn_decal(droot, "CryoCondensationRing_SE", Vector3(-5.20, FLOOR_Y + 0.04, -33.20), Vector3(3.20, 0.22, 3.00), Vector3.ZERO, cryo_ring_tex, 0.72)
	_spawn_decal(droot, "CryoCondensationRing_NW", Vector3(-27.00, FLOOR_Y + 0.04, -48.20), Vector3(3.20, 0.22, 3.00), Vector3.ZERO, cryo_ring_tex, 0.72)
	_spawn_decal(droot, "CryoCondensationRing_SW", Vector3(-27.00, FLOOR_Y + 0.04, -31.80), Vector3(3.20, 0.22, 3.00), Vector3.ZERO, cryo_ring_tex, 0.72)

	_spawn_decal(droot, "TrenchSeepage_East", Vector3(-8.20, FLOOR_Y + 0.04, -40.00), Vector3(7.40, 0.20, 1.45), Vector3.ZERO, grime_tex, 0.58)
	_spawn_decal(droot, "TrenchSeepage_West", Vector3(-24.20, FLOOR_Y + 0.04, -40.00), Vector3(7.40, 0.20, 1.45), Vector3.ZERO, grime_tex, 0.58)
	_spawn_decal(droot, "TrenchSeepage_North", Vector3(-16.60, FLOOR_Y + 0.04, -47.20), Vector3(1.45, 0.20, 7.00), Vector3.ZERO, grime_tex, 0.54)
	_spawn_decal(droot, "TrenchSeepage_South", Vector3(-16.60, FLOOR_Y + 0.04, -32.80), Vector3(1.45, 0.20, 7.00), Vector3.ZERO, grime_tex, 0.54)

	var chair_spots: Array[Vector3] = [
		Vector3(-11.40, FLOOR_Y + 0.04, -44.60),
		Vector3(-11.40, FLOOR_Y + 0.04, -35.40),
		Vector3(-21.80, FLOOR_Y + 0.04, -44.60),
		Vector3(-21.80, FLOOR_Y + 0.04, -35.40),
	]
	for ci: int in range(chair_spots.size()):
		_spawn_decal(droot, "ConsoleChairScuff_%d" % ci, chair_spots[ci], Vector3(1.36, 0.22, 1.36), Vector3.ZERO, scuff_tex, 0.70)

	var wall_tides: Array[Dictionary] = [
		{"name": "WallTide_N", "pos": Vector3(-16.60, FLOOR_Y + 0.14, HALL_Z_MIN + 0.02), "sz": Vector3(28.0, 0.28, 0.30), "rot": Vector3(90.0, 0.0, 0.0)},
		{"name": "WallTide_S", "pos": Vector3(-16.60, FLOOR_Y + 0.14, HALL_Z_MAX - 0.02), "sz": Vector3(28.0, 0.28, 0.30), "rot": Vector3(90.0, 180.0, 0.0)},
		{"name": "WallTide_W", "pos": Vector3(HALL_X_MIN + 0.02, FLOOR_Y + 0.14, -40.00), "sz": Vector3(24.0, 0.28, 0.30), "rot": Vector3(90.0, 90.0, 0.0)},
	]
	for wt: Dictionary in wall_tides:
		_spawn_decal(droot, str(wt["name"]), wt["pos"] as Vector3, wt["sz"] as Vector3, wt["rot"] as Vector3, tide_tex, 0.72)

	_spawn_decal(droot, "FloorStencil_Access3", Vector3(-0.15, FLOOR_Y + 0.04, -40.00), Vector3(1.85, 0.22, 0.62), Vector3(0.0, 90.0, 0.0), st_access_tex, 0.82)
	_spawn_decal(droot, "FloorStencil_Komrad84", Vector3(-5.20, FLOOR_Y + 0.04, -40.00), Vector3(2.95, 0.22, 0.66), Vector3(0.0, 90.0, 0.0), st_komrad_tex, 0.82)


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


func _make_cryo_condensation_texture() -> ImageTexture:
	var s: int = 128
	var img: Image = Image.create(s, s, false, Image.FORMAT_RGBA8)
	for py: int in range(s):
		for px: int in range(s):
			var u: float = (float(px) / float(s - 1)) * 2.0 - 1.0
			var v: float = (float(py) / float(s - 1)) * 2.0 - 1.0
			var r: float = sqrt(u * u + v * v)
			var ang: float = atan2(v, u)
			var w: float = 0.08 * sin(ang * 5.0 + 0.8) + 0.04 * cos(ang * 9.0)
			var rr: float = r + w
			var rim: float = exp(-pow((rr - 0.68) / 0.16, 2.0)) * 0.72
			var pool: float = (1.0 - smoothstep(0.45, 0.88, rr)) * 0.42
			var a: float = clampf((rim + pool) * (1.0 - smoothstep(0.84, 1.0, rr)), 0.0, 0.68)
			img.set_pixel(px, py, Color(0.03, 0.06, 0.075, a))
	return ImageTexture.create_from_image(img)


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
			img.set_pixel(px, py, Color(0.045, 0.05, 0.045, a))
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
			img.set_pixel(px, py, Color(0.04, 0.05, 0.045, clampf(edge * 0.68, 0.0, 0.72)))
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
			img.set_pixel(px, py, Color(0.038, 0.044, 0.040, clampf(env_x * env_y * (0.28 + 0.45 * blotch), 0.0, 0.60)))
	return ImageTexture.create_from_image(img)


func _make_stencil_text_tex(text_str: String, hex_col: String) -> ImageTexture:
	var glyphs: Dictionary = {
		"А": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
		"В": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
		"Д": ["00110", "01010", "01010", "01010", "01010", "11111", "10001"],
		"К": ["10001", "10010", "10100", "11000", "10100", "10010", "10001"],
		"М": ["10001", "11011", "10101", "10001", "10001", "10001", "10001"],
		"О": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
		"П": ["11111", "10001", "10001", "10001", "10001", "10001", "10001"],
		"Р": ["11110", "10001", "10001", "11110", "10000", "10000", "10000"],
		"С": ["01111", "10000", "10000", "10000", "10000", "10000", "01111"],
		"У": ["10001", "10001", "10001", "01111", "00001", "00001", "11110"],
		"Э": ["01110", "10001", "00001", "01111", "00001", "10001", "01110"],
		"3": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
		"4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
		"8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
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


func _build_spatial_audio() -> void:
	if Engine.is_editor_hint():
		return
	if DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	var aud_specs: Array[Dictionary] = [
		{"name": "MainframeCoreDrone", "path": PATH_AUDIO_DRONE, "pos": CORE_CENTER + Vector3(0.0, 3.2, 0.0), "db": -14.0, "dist": 24.0, "pitch": 1.16},
		{"name": "ServerRackHum_E", "path": PATH_AUDIO_HUM, "pos": Vector3(-9.0, FLOOR_Y + 2.0, -40.0), "db": -18.0, "dist": 16.0, "pitch": 1.04},
		{"name": "ServerRackHum_W", "path": PATH_AUDIO_HUM, "pos": Vector3(-24.0, FLOOR_Y + 2.0, -40.0), "db": -18.0, "dist": 16.0, "pitch": 0.96},
		{"name": "CryoChillerHiss_NE", "path": PATH_AUDIO_CRYO_HISS, "pos": Vector3(-5.20, FLOOR_Y + 1.60, -46.80), "db": -22.0, "dist": 10.5, "pitch": 0.72},
		{"name": "CryoChillerHiss_SW", "path": PATH_AUDIO_CRYO_HISS, "pos": Vector3(-27.00, FLOOR_Y + 1.60, -31.80), "db": -22.0, "dist": 10.5, "pitch": 0.68},
		{"name": "ServerCathedralRoomTone", "path": PATH_AUDIO_ROOM_TONE, "pos": CORE_CENTER + Vector3(0.0, 5.20, 0.0), "db": -19.0, "dist": 28.0, "pitch": 0.88},
		{"name": "TapeDriveBankWhine", "path": PATH_AUDIO_TAPE_WHINE, "pos": Vector3(-16.60, FLOOR_Y + 2.00, -48.00), "db": -25.0, "dist": 15.0, "pitch": 1.38},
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


func _build_server_slot_map() -> Dictionary:
	return {
		"cast_iron": _mat_cast_iron_cad,
		"forged_steel": _mat_forged_steel_cad,
		"chrome_bezel": _mat_stainless_cad,
		"brass": _mat_brass_cad,
		"copper_bus": _mat_copper,
		"ceramic_white": _mat_ceramic,
		"enamel_olive": _mat_olive_cad,
		"bakelite": _mat_bakelite_cad,
		"cable_jacket": _mat_cable,
		"hazard_yellow": _mat_chevron,
		"alarm_red": _mat_alarm_red,
		"glass_window": _mat_clear_bay_glass,
		"porcelain_white": _mat_ceramic,
		"safety_chart": _mat_safety_chart,
		"core_phosphor": _mat_core_phosphor,
		"led_green": _mat_led_green,
		"led_amber": _mat_led_amber,
		"aged_paper": _mat_aged_paper,
		"vinyl_brown": _mat_vinyl_brown,
		"plant_foliage": _mat_plant_foliage,
		"soil_dirt": _mat_soil,
		"bronze_statue": _mat_bronze_statue,
		"marble_plinth": _mat_marble,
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
		"enamel_olive": _mat_olive_cad,
		"enamel_cabinet": _mat_olive_cad,
		"enamel_grey": _mat_forged_steel_cad,
		"bakelite": _mat_bakelite_cad,
		"alarm_red": _mat_alarm_red,
		"leather": _mat_vinyl_brown,
		"glass": _mat_clear_bay_glass,
		"glass_window": _mat_clear_bay_glass,
		"porcelain_white": _mat_ceramic,
		"safety_chart": _mat_safety_chart,
		"diffuser": _mat_lamp_bulb,
		"phosphor": _mat_led_green,
	})
	return inst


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
		"cast_iron": _mat_cast_iron_cad,
		"forged_steel": _mat_forged_steel_cad,
		"brass": _mat_brass_cad,
		"glass": bulb_mat,
	})
	_disable_shadow_on_slot(inst, "glass")


func _add_catenary_cable(parent: Node3D, c_name: String, p0: Vector3, p1: Vector3, sag: float, rad: float, mat: Material) -> void:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_catenary_to_st(st, p0, p1, sag, rad)
	st.generate_normals()
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = c_name
	mi.mesh = st.commit()
	mi.material_override = mat
	parent.add_child(mi)


func _append_catenary_to_st(st: SurfaceTool, p0: Vector3, p1: Vector3, sag: float, rad: float) -> void:
	var segs: int = 10
	var sides: int = 8
	var pts: Array[Vector3] = []
	for i: int in range(segs + 1):
		var t: float = float(i) / float(segs)
		var pt: Vector3 = p0.lerp(p1, t)
		pt.y -= sag * 4.0 * t * (1.0 - t)
		pts.append(pt)

	var rings: Array[Array] = []
	var prev_n: Vector3 = Vector3.UP
	var prev_t: Vector3 = Vector3.FORWARD
	for i: int in range(pts.size()):
		var p: Vector3 = pts[i]
		var t_vec: Vector3
		if i == 0:
			t_vec = (pts[1] - p).normalized()
		elif i == pts.size() - 1:
			t_vec = (p - pts[i - 1]).normalized()
		else:
			t_vec = (pts[i + 1] - pts[i - 1]).normalized()
		if t_vec.length_squared() < 1e-6:
			t_vec = Vector3.UP
		var n_vec: Vector3
		if i == 0:
			var ref: Vector3 = Vector3.UP if absf(t_vec.y) < 0.90 else Vector3.RIGHT
			n_vec = t_vec.cross(ref).normalized()
		else:
			var rot_q: Quaternion = Quaternion(prev_t, t_vec)
			n_vec = (rot_q * prev_n - t_vec * (rot_q * prev_n).dot(t_vec)).normalized()
			if n_vec.length_squared() < 1e-6:
				n_vec = t_vec.cross(Vector3.UP if absf(t_vec.y) < 0.90 else Vector3.RIGHT).normalized()
		var b_vec: Vector3 = t_vec.cross(n_vec).normalized()
		prev_t = t_vec
		prev_n = n_vec

		var ring: Array[Vector3] = []
		for si: int in range(sides):
			var ang: float = TAU * float(si) / float(sides)
			ring.append(p + (n_vec * cos(ang) + b_vec * sin(ang)) * rad)
		rings.append(ring)

	for i: int in range(rings.size() - 1):
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		for si: int in range(sides):
			var nsi: int = (si + 1) % sides
			var a: Vector3 = r0[si] as Vector3
			var b: Vector3 = r1[si] as Vector3
			var c: Vector3 = r1[nsi] as Vector3
			var d: Vector3 = r0[nsi] as Vector3
			st.set_uv(Vector2(float(si) / float(sides), float(i) * 0.2))
			st.add_vertex(a)
			st.set_uv(Vector2(float(si) / float(sides), float(i + 1) * 0.2))
			st.add_vertex(b)
			st.set_uv(Vector2(float(nsi) / float(sides), float(i + 1) * 0.2))
			st.add_vertex(c)
			st.set_uv(Vector2(float(si) / float(sides), float(i) * 0.2))
			st.add_vertex(a)
			st.set_uv(Vector2(float(nsi) / float(sides), float(i + 1) * 0.2))
			st.add_vertex(c)
			st.set_uv(Vector2(float(nsi) / float(sides), float(i) * 0.2))
			st.add_vertex(d)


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


func _disable_shadows_recursive(node: Node) -> void:
	if node == null:
		return
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_shadows_recursive(ch)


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

	_add_box(root, "PlaqueBrassFrame", Vector3(pw + 0.028, ph + 0.028, 0.012), Vector3.ZERO, _mat_brass)
	_add_box(root, "BackingPlate", Vector3(pw, ph, 0.015), Vector3(0.0, 0.0, 0.001), _mat_plaque)

	var t_lbl: Label3D = Label3D.new()
	t_lbl.name = "PlaqueTitle"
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
		s_lbl.name = "PlaqueSub"
		s_lbl.text = sub_txt
		s_lbl.font = _get_cyr_font()
		s_lbl.font_size = 18 if is_small else 24
		var max_w_s: float = (pw * 0.90) / maxf(float(sub_txt.length()) * (11.5 if is_small else 15.0), 1.0)
		s_lbl.pixel_size = clampf(minf(ph * 0.0075, max_w_s), 0.00036, 0.0020)
		s_lbl.modulate = Color("#e6dec3")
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
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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


func _add_cyl(parent: Node3D, m_name: String, rad: float, h: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 12) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = rad
	cm.bottom_radius = rad
	cm.height = h
	cm.radial_segments = segs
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


func _add_cyl_proxy(p_name: String, rad: float, h: float, pos: Vector3) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var csh: CylinderShape3D = CylinderShape3D.new()
	csh.radius = rad
	csh.height = h
	cs.shape = csh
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


class _ServerCRTDrawer extends Control:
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
		if _channel >= 4:
			_draw_server_poster(w, h, f, cf, _channel)
			return
		var bg: Color = Color("#05120a") if _channel != 2 else Color("#140d04")
		var fg: Color = Color("#33ff66") if _channel != 2 else Color("#ffb000")
		var dim: Color = Color(fg.r * 0.42, fg.g * 0.42, fg.b * 0.42, 1.0)
		var warn: Color = Color("#ff2a2a")

		draw_rect(Rect2(0.0, 0.0, w, h), bg, true)
		var y_sc: float = 0.0
		while y_sc < h:
			draw_line(Vector2(0.0, y_sc), Vector2(w, y_sc), Color(0.0, 0.0, 0.0, 0.28), 1.0)
			y_sc += 4.0

		draw_rect(Rect2(6.0, 6.0, w - 12.0, h - 12.0), dim, false, 2.0)

		var pulse_i: int = int(floor(_sim_t * 3.0))

		if _channel == 0:
			draw_rect(Rect2(12.0, 12.0, w - 24.0, 34.0), Color("#0b2414"), true)
			draw_string(f, Vector2(22.0, 35.0), "K.O.M.R.A.D.-84 // NEURAL MAINFRAME CORE", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, fg)
			var cx: float = w * 0.5
			var cy: float = h * 0.50
			var eye_r: float = 64.0 + 4.0 * sin(_sim_t * 2.5)
			draw_arc(Vector2(cx, cy), eye_r, 0.0, TAU, 32, fg, 2.5)
			draw_arc(Vector2(cx, cy), eye_r * 0.62, 0.0, TAU, 24, dim, 2.0)
			var pupil_x: float = cx + sin(_sim_t * 1.3) * 14.0
			draw_circle(Vector2(pupil_x, cy), 14.0, fg)
			draw_circle(Vector2(pupil_x, cy), 5.0, bg)
			for wi: int in range(18):
				var wx: float = 28.0 + float(wi) * ((w - 56.0) / 17.0)
				var wh: float = 16.0 + 18.0 * absf(sin(_sim_t * 4.2 + float(wi) * 0.7))
				draw_rect(Rect2(wx, h - 76.0 - wh, 14.0, wh), fg if wi % 4 != 2 else dim, true)
			draw_string(f, Vector2(22.0, h - 20.0), "MELTDOWN IS PROPAGANDA  //  CYBER-DEFENSE: OPTIMAL", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, fg if pulse_i % 2 == 0 else Color("#e6dec3"))
		elif _channel == 1:
			draw_string(f, Vector2(14.0, 30.0), "EC-5017 MEMORY MATRIX  //  BANK A-P", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, fg)
			for row: int in range(6):
				var py: float = 44.0 + float(row) * 24.0
				var hx: int = (pulse_i * 7919 + row * 104729) % 65535
				draw_string(f, Vector2(16.0, py + 12.0), "0x%04X  %04X %04X %04X  OK" % [0x8400 + row * 16, hx, (hx * 3) % 65535, (hx * 5) % 65535], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, fg if row != pulse_i % 6 else Color("#e6dec3"))
		elif _channel == 2:
			draw_string(f, Vector2(14.0, 30.0), "TAPE I/O & FREON CRYO TELEMETRY", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, fg)
			var bars: Array[String] = ["CORE TEMP", "FREON LOOP", "BUS VOLTAGE", "TAPE BUFFER"]
			for bi: int in range(bars.size()):
				var by: float = 52.0 + float(bi) * 32.0
				var fill_frac: float = 0.55 + 0.30 * absf(sin(_sim_t * 1.4 + float(bi)))
				draw_string(f, Vector2(16.0, by + 12.0), bars[bi], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, fg)
				draw_rect(Rect2(130.0, by, 165.0, 14.0), dim, false, 1.5)
				draw_rect(Rect2(132.0, by + 2.0, 161.0 * fill_frac, 10.0), fg if bi != 0 else warn, true)
		else:
			draw_string(f, Vector2(14.0, 30.0), "KGB-84 IDEOLOGICAL AUDIT LOG", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, fg)
			var lines: Array[String] = [
				"> LEVEL 3 ACCESS: VERIFIED",
				"> OLEG DESK QUOTA: NOMINAL",
				"> CIA PACKETS DROPPED: 84",
				"> COOLING OVERRIDE: ARMED",
				"> STATE: SOVIET PERFECTION",
			]
			for li: int in range(lines.size()):
				draw_string(f, Vector2(16.0, 58.0 + float(li) * 26.0), lines[li], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, fg if li < 4 else Color("#ffb000"))

	func _draw_server_poster(w: float, h: float, f: Font, cf: Font, ch: int) -> void:
		var cream: Color = Color("#dfd3b0")
		var red: Color = Color("#b31e19")
		var dark: Color = Color("#141715")
		var gold: Color = Color("#d99d2b")
		var phos: Color = Color("#26b850")
		draw_rect(Rect2(0.0, 0.0, w, h), cream, true)
		draw_rect(Rect2(8.0, 8.0, w - 16.0, h - 16.0), dark, false, 4.0)
		draw_rect(Rect2(14.0, 14.0, w - 28.0, h - 28.0), red, false, 2.0)
		if ch == 4:
			draw_rect(Rect2(18.0, 18.0, w - 36.0, 62.0), red, true)
			draw_string(f, Vector2(26.0, 44.0), "MELTDOWN IS", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, cream)
			draw_string(f, Vector2(26.0, 68.0), "PROPAGANDA!", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, gold)
			var ctr: Vector2 = Vector2(w * 0.5, 196.0)
			for ri: int in range(8):
				var a0: float = -PI + float(ri) * 0.39
				draw_polygon(PackedVector2Array([ctr, ctr + Vector2(cos(a0), sin(a0)) * 105.0, ctr + Vector2(cos(a0 + 0.18), sin(a0 + 0.18)) * 105.0]), PackedColorArray([red if ri % 2 == 0 else gold]))
			draw_circle(ctr, 52.0, dark)
			draw_circle(ctr, 42.0, cream)
			draw_circle(ctr, 24.0, phos)
			draw_rect(Rect2(18.0, 282.0, w - 36.0, 60.0), dark, true)
			draw_string(cf, Vector2(24.0, 306.0), "РАСПЛАВЛЕНИЕ — ЛОЖЬ!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, gold)
			draw_string(cf, Vector2(24.0, 328.0), "THE MAINFRAME NEVER FAILS.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
		elif ch == 5:
			draw_rect(Rect2(18.0, 18.0, w - 36.0, 62.0), dark, true)
			draw_string(f, Vector2(24.0, 44.0), "K.O.M.R.A.D.-84", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, phos)
			draw_string(f, Vector2(24.0, 70.0), "THINKS FOR YOU!", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, gold)
			draw_rect(Rect2(24.0, 96.0, w - 48.0, 168.0), Color("#0b1f12"), true)
			draw_rect(Rect2(34.0, 106.0, w - 68.0, 148.0), phos, false, 3.0)
			draw_circle(Vector2(w * 0.5, 174.0), 46.0, red)
			draw_circle(Vector2(w * 0.5, 174.0), 26.0, Color("#0b1f12"))
			draw_circle(Vector2(w * 0.5, 174.0), 11.0, phos)
			draw_rect(Rect2(18.0, 282.0, w - 36.0, 60.0), red, true)
			draw_string(cf, Vector2(24.0, 306.0), "ВЕРЬТЕ ЭВМ КОМРАД-84!", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, gold)
			draw_string(cf, Vector2(24.0, 328.0), "QUESTIONING LOGIC = SABOTAGE.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
		elif ch == 6:
			draw_rect(Rect2(18.0, 18.0, w - 36.0, 62.0), red, true)
			draw_string(f, Vector2(24.0, 44.0), "FIVE-YEAR PLAN", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, cream)
			draw_string(f, Vector2(24.0, 70.0), "IN ONE SHIFT!", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, gold)
			draw_polygon(PackedVector2Array([Vector2(30.0, 270.0), Vector2(128.0, 102.0), Vector2(226.0, 270.0)]), PackedColorArray([gold]))
			draw_rect(Rect2(88.0, 168.0, 80.0, 102.0), dark, true)
			draw_circle(Vector2(128.0, 144.0), 22.0, dark)
			draw_rect(Rect2(18.0, 282.0, w - 36.0, 60.0), dark, true)
			draw_string(cf, Vector2(24.0, 306.0), "ПЯТИЛЕТКУ В ОДНУ СМЕНУ!", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, gold)
			draw_string(cf, Vector2(24.0, 328.0), "SLEEPING AT CONSOLE = TREASON.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
		else:
			draw_rect(Rect2(18.0, 18.0, w - 36.0, 62.0), dark, true)
			draw_string(f, Vector2(24.0, 44.0), "KEEP PUNCHCARDS", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, gold)
			draw_string(f, Vector2(24.0, 70.0), "CLEAN & LOYAL!", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, cream)
			draw_rect(Rect2(44.0, 106.0, w - 88.0, 152.0), cream, true)
			draw_rect(Rect2(44.0, 106.0, w - 88.0, 152.0), dark, false, 3.0)
			for row_i: int in range(5):
				for col_i: int in range(6):
					if (row_i + col_i) % 2 == 0:
						draw_rect(Rect2(60.0 + float(col_i) * 22.0, 126.0 + float(row_i) * 24.0, 14.0, 12.0), dark if row_i != 2 else red, true)
			draw_rect(Rect2(18.0, 282.0, w - 36.0, 60.0), dark, true)
			draw_string(cf, Vector2(24.0, 306.0), "ЕС-5017 • ТОЧНОСТЬ И БДИТЕЛЬНОСТЬ", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, gold)
			draw_string(cf, Vector2(24.0, 328.0), "REPORT BENT CARDS TO KGB.", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, cream)
