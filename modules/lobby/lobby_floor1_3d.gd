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

const PATH_CHAIR_GLB: String = "res://assets/models/reactor_hall/soviet_operator_swivel_chair.glb"
const PATH_CLOCK_GLB: String = "res://assets/models/shared/soviet_analog_wall_clock.glb"
const PATH_TASH_PHONE_GLB: String = "res://assets/models/shared/soviet_tash1319_wall_phone.glb"
const PATH_APTECHKA_GLB: String = "res://assets/models/shared/soviet_first_aid_aptechka.glb"
const PATH_RAD_BOARD_GLB: String = "res://assets/models/shared/soviet_radiation_safety_board.glb"
const PATH_MAINT_BOARD_GLB: String = "res://assets/models/shared/soviet_maintenance_schedule_board.glb"
const PATH_FIRE_STATION_GLB: String = "res://assets/models/shared/soviet_fire_station_kit.glb"
const PATH_SHO4_BREAKER_GLB: String = "res://assets/models/shared/soviet_breaker_cabinet_sho4.glb"

# Poly Haven 2K CC0 PBR textures (strictly nor_gl + arm)
const PATH_TERRAZZO_DIFF: String = "res://assets/materials/polyhaven/dashed_anti_skid_tiles/dashed_anti_skid_tiles_diff_2k.png"
const PATH_TERRAZZO_NOR: String = "res://assets/materials/polyhaven/dashed_anti_skid_tiles/dashed_anti_skid_tiles_nor_gl_2k.png"
const PATH_TERRAZZO_ARM: String = "res://assets/materials/polyhaven/dashed_anti_skid_tiles/dashed_anti_skid_tiles_arm_2k.png"

const PATH_PLASTER_DIFF: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_diff_2k.png"
const PATH_PLASTER_NOR: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_nor_gl_2k.png"
const PATH_PLASTER_ARM: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_arm_2k.png"

const PATH_WALNUT_DIFF: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_diff_2k.png"
const PATH_WALNUT_NOR: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_nor_gl_2k.png"
const PATH_WALNUT_ARM: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_arm_2k.png"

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
var _mat_plaster: StandardMaterial3D
var _mat_walnut: StandardMaterial3D
var _mat_column: StandardMaterial3D
var _mat_carpet: StandardMaterial3D
var _mat_clear_glass: StandardMaterial3D
var _mat_glass_block: StandardMaterial3D
var _mat_opal_lamp: StandardMaterial3D
var _mat_vinyl_burgundy: StandardMaterial3D
var _mat_enamel_cream: StandardMaterial3D
var _mat_plant_foliage: StandardMaterial3D
var _mat_green_shade: StandardMaterial3D
var _mat_aged_paper: StandardMaterial3D
var _mat_alarm_red: StandardMaterial3D
var _mat_plaque_pad: StandardMaterial3D
var _mat_led_green: StandardMaterial3D
var _mat_led_amber: StandardMaterial3D
var _mat_led_red: StandardMaterial3D

var _mat_cast_iron: Material
var _mat_forged_steel: Material
var _mat_bakelite: Material
var _mat_brass: Material
var _mat_stainless: Material
var _mat_plaque: Material
var _mat_ceiling: Material
var _mat_rib: Material

var _eng_font: Font
var _cyr_font: SystemFont

var _crt_entries: Array[Dictionary] = []
var _crt_materials: Array[StandardMaterial3D] = []
var _owned_materials: Array[Material] = []
var _owned_fog_mats: Array[ShaderMaterial] = []
var _vfx_emitters: Array[GPUParticles3D] = []
var _all_decals: Array[Decal] = []
var _decal_textures: Array[Texture2D] = []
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
var _west_door_tween: Tween = null
var _west_door_dragging: bool = false
var _west_door_drag_screen_dir: Vector2 = Vector2(-1.0, 0.0)
var _west_door_sfx_player: AudioStreamPlayer3D = null
var _west_door_unlatch_sfx: AudioStream = null
var _west_door_slam_sfx: AudioStream = null


func _ready() -> void:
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
	_flicker_light = null
	_facility_lights.clear()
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


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	_anim_time += delta

	var cam: Camera3D = get_viewport().get_camera_3d()
	var on_floor1: bool = cam != null and cam.global_position.y >= 3.2 and cam.global_position.y <= 9.6
	if on_floor1 or _anim_time < 1.2:
		_crt_refresh_acc += delta
		if _crt_refresh_acc >= 0.55 or _anim_time < 0.25:
			if _crt_refresh_acc >= 0.55:
				_crt_refresh_acc = 0.0
			for entry: Dictionary in _crt_entries:
				var ch_num: int = int(entry.get("ch", 0))
				if ch_num != 0 and _anim_time >= 1.2:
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
	_flicker_light = null
	_facility_lights.clear()
	_audio_players.clear()
	_proxy_count = 0
	if _west_door_tween != null and _west_door_tween.is_valid():
		_west_door_tween.kill()
	_west_door_tween = null
	_west_door_dragging = false
	_west_door_open_frac = 0.0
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
	_build_security_booth_and_turnstiles()
	_build_west_portal_and_lounge()
	_build_soviet_propaganda_dressing()
	_build_lighting_and_probe()
	_build_volumetrics_and_dust()
	_build_atmosphere_decals()
	_build_spatial_audio()


func _init_materials() -> void:
	_mat_cast_iron = _load_mat(PATH_CAST_IRON_MAT, Color("#191b1c"))
	_mat_forged_steel = _load_mat(PATH_STEEL_TRIM_MAT, Color("#3a4042"))
	_mat_bakelite = _load_mat(PATH_BAKELITE_MAT, Color("#141414"))
	_mat_brass = _load_mat(PATH_BRASS_MAT, Color("#9a762d"))
	_mat_stainless = _load_mat(PATH_STAINLESS_MAT, Color("#aeb5b8"))
	_mat_plaque = _load_mat(PATH_PLAQUE_MAT, Color("#181e1a"))
	_mat_ceiling = _load_mat(PATH_CEIL_MAT, Color("#7d7e74"))
	_mat_rib = _load_mat(PATH_RIB_MAT, Color("#666860"))

	# Poly Haven 2K PBR Institutional Materials ("Clean men litt sliten Retro Sovjetisk stil")
	_mat_terrazzo = _make_pbr_mat(
		"LobbyTerrazzoFloor",
		PATH_TERRAZZO_DIFF,
		PATH_TERRAZZO_NOR,
		PATH_TERRAZZO_ARM,
		Color("#b8b2a2"),
		Vector3(0.45, 0.45, 0.45),
		0.48,
		0.05
	)
	_mat_plaster = _make_pbr_mat(
		"LobbyPlasterWall",
		PATH_PLASTER_DIFF,
		PATH_PLASTER_NOR,
		PATH_PLASTER_ARM,
		Color("#bcb8a4"),
		Vector3(0.32, 0.32, 0.32),
		0.78,
		0.0
	)
	_mat_walnut = _make_pbr_mat(
		"LobbyWalnutDado",
		PATH_WALNUT_DIFF,
		PATH_WALNUT_NOR,
		PATH_WALNUT_ARM,
		Color("#543827"),
		Vector3(0.42, 0.42, 0.42),
		0.44,
		0.03
	)
	_mat_column = _make_pbr_mat(
		"LobbyConcreteColumn",
		PATH_COL_DIFF,
		PATH_COL_NOR,
		PATH_COL_ARM,
		Color("#92968e"),
		Vector3(0.35, 0.35, 0.35),
		0.68,
		0.02
	)

	_mat_carpet = _make_std_mat("CeremonialBurgundyCarpet", Color("#5c1d1b"), 0.0, 0.90)
	_mat_vinyl_burgundy = _make_std_mat("VintageBurgundyVinyl", Color("#642522"), 0.02, 0.44)
	_mat_enamel_cream = _make_std_mat("SovietCreamEnamel", Color("#c2bba6"), 0.08, 0.44)
	_mat_plant_foliage = _make_std_mat("LobbyFoliage", Color("#2d4c31"), 0.02, 0.56)
	_mat_green_shade = _make_std_mat("BankerGreenShade", Color("#1b5232"), 0.10, 0.26)
	_mat_aged_paper = _make_std_mat("PravdaPaper", Color("#e6dec3"), 0.0, 0.86)
	_mat_alarm_red = _make_std_mat("SovietCrimsonEmblem", Color("#a21b18"), 0.16, 0.36)
	_mat_plaque_pad = _make_std_mat("LobbyPlaquePad", Color("#171c19"), 0.32, 0.58)

	_mat_clear_glass = StandardMaterial3D.new()
	_mat_clear_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_clear_glass.albedo_color = Color(0.84, 0.93, 0.89, 0.16)
	_mat_clear_glass.roughness = 0.06
	_mat_clear_glass.metallic = 0.05
	_mat_clear_glass.cull_mode = BaseMaterial3D.CULL_BACK
	_owned_materials.append(_mat_clear_glass)

	_mat_glass_block = StandardMaterial3D.new()
	_mat_glass_block.albedo_color = Color("#94b5ca")
	_mat_glass_block.roughness = 0.22
	_mat_glass_block.metallic = 0.04
	_mat_glass_block.emission_enabled = true
	_mat_glass_block.emission = Color("#8cb8d6")
	_mat_glass_block.emission_energy_multiplier = 1.35
	_owned_materials.append(_mat_glass_block)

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
		m.normal_scale = 0.85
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

	_add_box(arch, "VestFloor", Vector3(v_wx + 0.02, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz), _mat_terrazzo)
	_add_box_proxy("VestFloorProxy", Vector3(v_wx + 0.04, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz))
	_add_box(arch, "VestCeiling", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz), _mat_ceiling)
	_add_box_proxy("VestCeilProxy", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz))

	for side_z: Array in [["N", VEST_Z_MIN, 1.0]]:
		var tag: String = str(side_z[0])
		var pz: float = float(side_z[1])
		var ins: float = float(side_z[2])
		_add_box(arch, "VestWall_%s" % tag, Vector3(v_wx + 0.08, VEST_HEIGHT, 0.18), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT * 0.5, pz - ins * 0.09), _mat_plaster)
		_add_box_proxy("VestWallProxy_%s" % tag, Vector3(v_wx + 0.08, VEST_HEIGHT, 0.18), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT * 0.5, pz - ins * 0.09))
		_add_box(arch, "VestWalnut_%s" % tag, Vector3(v_wx - 0.06, 1.45, 0.03), Vector3(v_cx, FLOOR_Y + 0.726, pz + ins * 0.015), _mat_walnut)
		_add_box(arch, "VestBrassRail_%s" % tag, Vector3(v_wx - 0.06, 0.055, 0.042), Vector3(v_cx, FLOOR_Y + 1.47, pz + ins * 0.020), _mat_brass)

	# Vestibule South wall split cleanly for Stairwell Alcove doorway (X = 0.54..1.86, Y = FLOOR_Y..FLOOR_Y + 2.38)
	var sd_x0: float = 0.54
	var sd_x1: float = 1.86
	for sw_seg: Array in [["W", VEST_X_MIN - 0.04, sd_x0], ["E", sd_x1, VEST_X_MAX + 0.04]]:
		var stag: String = str(sw_seg[0])
		var sx0: float = float(sw_seg[1])
		var sx1: float = float(sw_seg[2])
		var sw_len: float = sx1 - sx0
		var sw_cx: float = (sx0 + sx1) * 0.5
		_add_box(arch, "VestWall_S_%s" % stag, Vector3(sw_len, VEST_HEIGHT, 0.18), Vector3(sw_cx, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.09), _mat_plaster)
		_add_box_proxy("VestWallProxy_S_%s" % stag, Vector3(sw_len, VEST_HEIGHT, 0.18), Vector3(sw_cx, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.09))
		if sw_len > 0.20:
			var t_len: float = sw_len - 0.06
			var t_cx: float = sw_cx + (0.015 if stag == "W" else -0.015)
			_add_box(arch, "VestWalnut_S_%s" % stag, Vector3(t_len, 1.45, 0.03), Vector3(t_cx, FLOOR_Y + 0.726, VEST_Z_MAX - 0.015), _mat_walnut)
			_add_box(arch, "VestBrassRail_S_%s" % stag, Vector3(t_len, 0.055, 0.042), Vector3(t_cx, FLOOR_Y + 1.47, VEST_Z_MAX - 0.020), _mat_brass)
	var s_lintel_h: float = VEST_HEIGHT - PORTAL_HEIGHT
	_add_box(arch, "VestWall_S_Lintel", Vector3(sd_x1 - sd_x0, s_lintel_h, 0.18), Vector3((sd_x0 + sd_x1) * 0.5, FLOOR_Y + PORTAL_HEIGHT + s_lintel_h * 0.5, VEST_Z_MAX + 0.09), _mat_plaster)
	_add_box_proxy("VestWallProxy_S_Lintel", Vector3(sd_x1 - sd_x0, s_lintel_h, 0.18), Vector3((sd_x0 + sd_x1) * 0.5, FLOOR_Y + PORTAL_HEIGHT + s_lintel_h * 0.5, VEST_Z_MAX + 0.09))

	for es: Array in [["N", VEST_Z_MIN, PORTAL_Z_MIN - 0.07], ["S", PORTAL_Z_MAX + 0.07, VEST_Z_MAX]]:
		var etag: String = str(es[0])
		var ez0: float = float(es[1])
		var ez1: float = float(es[2])
		var elen: float = ez1 - ez0
		var ecz: float = (ez0 + ez1) * 0.5
		_add_box(arch, "VestEast_%s" % etag, Vector3(0.44, VEST_HEIGHT, elen), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, ecz), _mat_plaster)
		_add_box_proxy("VestEastProxy_%s" % etag, Vector3(0.44, VEST_HEIGHT, elen), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, ecz))
		var tz0: float = VEST_Z_MIN + 0.02 if etag == "N" else PORTAL_Z_MAX + 0.15
		var tz1: float = PORTAL_Z_MIN - 0.15 if etag == "N" else VEST_Z_MAX - 0.02
		var tlen: float = tz1 - tz0
		var tcz: float = (tz0 + tz1) * 0.5
		_add_box(arch, "VestEastWalnut_%s" % etag, Vector3(0.03, 1.45, tlen), Vector3(VEST_X_MAX - 0.015, FLOOR_Y + 0.726, tcz), _mat_walnut)
		_add_box(arch, "VestEastBrass_%s" % etag, Vector3(0.042, 0.055, tlen), Vector3(VEST_X_MAX - 0.020, FLOOR_Y + 1.47, tcz), _mat_brass)

	var lintel_h: float = VEST_HEIGHT - (PORTAL_HEIGHT + 0.07)
	_add_box(arch, "VestEastLintel", Vector3(0.44, lintel_h, PORTAL_WIDTH + 0.14), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + (PORTAL_HEIGHT + 0.07) + lintel_h * 0.5, PORTAL_Z_CENTER), _mat_plaster)
	_add_box_proxy("VestEastLintelProxy", Vector3(0.44, lintel_h, PORTAL_WIDTH + 0.14), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + (PORTAL_HEIGHT + 0.07) + lintel_h * 0.5, PORTAL_Z_CENTER))

	# Vestibule props & MINATOM Directory cleanly mounted along North/South walls (outside Z=-41.2..-38.8!)
	_add_plaque(arch, "VestDirectoryPlaque", Vector3(0.30, FLOOR_Y + 1.88, VEST_Z_MIN + 0.04), Vector3.ZERO, 1.65, 0.52, "MINATOM-84 DIRECTORY", "B1 REACTOR (100% FINE)  |  F1 LOBBY  |  F2 BShU-4  |  F3 K.O.M.R.A.D.-84 (OBEY)", Color("#ffb000"), true, false)
	_spawn_shared_prop(arch, "VestTashPhone", PATH_TASH_PHONE_GLB, Vector3(1.55, FLOOR_Y + 1.52, VEST_Z_MIN + 0.03), Vector3.ZERO)
	_spawn_shared_prop(arch, "VestAptechka", PATH_APTECHKA_GLB, Vector3(-1.25, FLOOR_Y + 1.52, VEST_Z_MAX - 0.03), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(arch, "VestClock", PATH_CLOCK_GLB, Vector3(0.05, FLOOR_Y + 2.35, VEST_Z_MAX - 0.03), Vector3(0.0, 180.0, 0.0))

	var chand_scene: PackedScene = load(PATH_CHANDELIER_GLB) as PackedScene
	if chand_scene != null:
		var v_chand: Node3D = chand_scene.instantiate() as Node3D
		v_chand.name = "VestibuleChandelier"
		v_chand.position = Vector3(0.30, FLOOR_Y + VEST_HEIGHT, PORTAL_Z_CENTER)
		v_chand.scale = Vector3(0.62, 0.62, 0.62)
		arch.add_child(v_chand)
		_apply_cad_material_slots(v_chand, _build_slot_map())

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
		_add_box(arch, "PartWall_%s" % stag, Vector3(0.32, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz), _mat_plaster)
		_add_box_proxy("PartProxy_%s" % stag, Vector3(0.32, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz))
		_add_box(arch, "PartWalnutW_%s" % stag, Vector3(0.03, 1.45, len_z - 0.04), Vector3(pwall_x - 0.175, FLOOR_Y + 0.726, cz), _mat_walnut)
		_add_box(arch, "PartBrassW_%s" % stag, Vector3(0.042, 0.055, len_z - 0.04), Vector3(pwall_x - 0.180, FLOOR_Y + 1.47, cz), _mat_brass)

	var p_lintel_h: float = HALL_HEIGHT - arch_h
	_add_box(arch, "PartHeader", Vector3(0.32, p_lintel_h, arch_z1 - arch_z0), Vector3(pwall_x, FLOOR_Y + arch_h + p_lintel_h * 0.5, PORTAL_Z_CENTER), _mat_plaster)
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
	_add_box(arch, "LobbyFloor", Vector3(h_wx + 0.40, 0.24, h_wz + 0.40), Vector3(h_cx, FLOOR_Y - 0.12, h_cz), _mat_terrazzo)
	_add_box_proxy("LobbyFloorProxy", Vector3(h_wx + 0.40, 0.24, h_wz + 0.40), Vector3(h_cx, FLOOR_Y - 0.12, h_cz))
	_add_box(arch, "LobbyCeiling", Vector3(h_wx + 0.40, 0.18, h_wz + 0.40), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.09, h_cz), _mat_ceiling)
	_add_box_proxy("LobbyCeilProxy", Vector3(h_wx + 0.40, 0.18, h_wz + 0.40), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.09, h_cz))

	# Ceremonial Brass-Trimmed Burgundy Carpet Runner (West Entrance -> Turnstiles -> Elevator)
	_add_box(arch, "BurgundyCarpetRunner", Vector3(16.20, 0.012, 1.85), Vector3(-6.05, FLOOR_Y + 0.006, PORTAL_Z_CENTER), _mat_carpet)
	_add_box(arch, "CarpetBrassBorderN", Vector3(16.20, 0.014, 0.045), Vector3(-6.05, FLOOR_Y + 0.007, PORTAL_Z_CENTER - 0.945), _mat_brass)
	_add_box(arch, "CarpetBrassBorderS", Vector3(16.20, 0.014, 0.045), Vector3(-6.05, FLOOR_Y + 0.007, PORTAL_Z_CENTER + 0.945), _mat_brass)

	for rx_i: int in range(5):
		var rx: float = HALL_X_MIN + 1.32 + float(rx_i) * 2.64
		_add_box(arch, "LobbyCeilBeamX_%d" % rx_i, Vector3(0.28, 0.26, h_wz), Vector3(rx, FLOOR_Y + HALL_HEIGHT - 0.13, h_cz), _mat_rib)
	for rz_i: int in range(5):
		var rz: float = HALL_Z_MIN + 1.36 + float(rz_i) * 2.72
		_add_box(arch, "LobbyCeilBeamZ_%d" % rz_i, Vector3(h_wx, 0.20, 0.24), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.10, rz), _mat_rib)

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
		_add_box(arch, "LobbyWallWest_%s" % wtag, Vector3(0.28, HALL_HEIGHT, wlen), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + HALL_HEIGHT * 0.5, wcz), _mat_plaster)
		_add_box_proxy("LobbyWestProxy_%s" % wtag, Vector3(0.28, HALL_HEIGHT, wlen), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + HALL_HEIGHT * 0.5, wcz))
	for wd_seg: Array in [["N", HALL_Z_MIN + 0.04, w_open_z0 - 0.04], ["S", w_open_z1 + 0.04, HALL_Z_MAX - 0.04]]:
		var dtag: String = str(wd_seg[0])
		var dz0: float = float(wd_seg[1])
		var dz1: float = float(wd_seg[2])
		var dlen: float = dz1 - dz0
		var dcz: float = (dz0 + dz1) * 0.5
		_add_box(arch, "LobbyWalnutWest_%s" % dtag, Vector3(0.03, 1.45, dlen), Vector3(HALL_X_MIN + 0.015, FLOOR_Y + 0.726, dcz), _mat_walnut)
		_add_box(arch, "LobbyBrassWest_%s" % dtag, Vector3(0.042, 0.055, dlen), Vector3(HALL_X_MIN + 0.020, FLOOR_Y + 1.47, dcz), _mat_brass)
	var w_lintel_h: float = HALL_HEIGHT - w_open_h
	_add_box(arch, "LobbyWallWest_Lintel", Vector3(0.28, w_lintel_h, w_open_z1 - w_open_z0), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + w_open_h + w_lintel_h * 0.5, PORTAL_Z_CENTER), _mat_plaster)
	_add_box_proxy("LobbyWestProxy_Lintel", Vector3(0.28, w_lintel_h, w_open_z1 - w_open_z0), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + w_open_h + w_lintel_h * 0.5, PORTAL_Z_CENTER))
	# Deep travertine/cast-iron reveal lining through the West exterior wall thickness (X = -15.42..-14.68)
	_add_box(arch, "LobbyWestReveal_N", Vector3(0.76, w_open_h, 0.08), Vector3(-15.04, FLOOR_Y + w_open_h * 0.5, w_open_z0 + 0.04), _mat_terrazzo)
	_add_box(arch, "LobbyWestReveal_S", Vector3(0.76, w_open_h, 0.08), Vector3(-15.04, FLOOR_Y + w_open_h * 0.5, w_open_z1 - 0.04), _mat_terrazzo)
	_add_box(arch, "LobbyWestReveal_Top", Vector3(0.76, 0.08, w_open_z1 - w_open_z0), Vector3(-15.04, FLOOR_Y + w_open_h - 0.04, PORTAL_Z_CENTER), _mat_terrazzo)
	_add_box(arch, "LobbyWestReveal_Sill", Vector3(0.92, 0.06, 2.52), Vector3(-14.98, FLOOR_Y - 0.02, PORTAL_Z_CENTER), _mat_cast_iron)

	for nz: Array in [["North", HALL_Z_MIN, 1.0], ["South", HALL_Z_MAX, -1.0]]:
		var ntag: String = str(nz[0])
		var pz: float = float(nz[1])
		var ins: float = float(nz[2])
		_add_box(arch, "LobbyWall_%s" % ntag, Vector3(h_wx + 0.32, HALL_HEIGHT, 0.28), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, pz - ins * 0.14), _mat_plaster)
		_add_box_proxy("LobbyWallProxy_%s" % ntag, Vector3(h_wx + 0.32, HALL_HEIGHT, 0.28), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, pz - ins * 0.14))
		_add_box(arch, "LobbyWalnut_%s" % ntag, Vector3(h_wx - 0.08, 1.45, 0.03), Vector3(h_cx, FLOOR_Y + 0.726, pz + ins * 0.015), _mat_walnut)
		_add_box(arch, "LobbyBrass_%s" % ntag, Vector3(h_wx - 0.08, 0.055, 0.042), Vector3(h_cx, FLOOR_Y + 1.47, pz + ins * 0.020), _mat_brass)

	# 4 Fluted Institutional Lobby Columns w/ Walnut Wainscot, Brass Belt & Opal Sconces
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
		_add_box_proxy("LobbyColumnProxy_%d" % ci, Vector3(0.66, HALL_HEIGHT, 0.66), Vector3(cp.x, FLOOR_Y + HALL_HEIGHT * 0.5, cp.y))

	# 6 Suspended Modernist Brass & Opal-Glass Chandeliers
	if chand_scene != null:
		for lx: float in [-11.40, -7.80, -4.20]:
			for lz: float in [-43.00, -37.00]:
				var cinst: Node3D = chand_scene.instantiate() as Node3D
				cinst.name = "LobbyChandelier_%d_%d" % [int(-lx * 10.0), int(-lz * 10.0)]
				cinst.position = Vector3(lx, FLOOR_Y + HALL_HEIGHT, lz)
				arch.add_child(cinst)
				_apply_cad_material_slots(cinst, _build_slot_map())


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
		_disable_shadow_on_slot(binst, "glass")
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
		_add_plaque(binst, "BoothCanopySign", Vector3(0.0, 2.41, 1.095), Vector3.ZERO, 1.56, 0.20, "PROPUSK  •  SECURITY DESK", "ПРОПУСКНОЙ ПУНКТ СЕКТОРА 84", Color("#ffb000"), true, false)
		_spawn_shared_prop(sec, "BoothGuardChair", PATH_CHAIR_GLB, Vector3(-7.80, FLOOR_Y, -45.45), Vector3(0.0, 18.0, 0.0))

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
			_disable_shadow_on_slot(rinst, "glass")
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
		_disable_shadow_on_slot(pinst, "glass")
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
			_disable_shadow_on_slot(linst, "glass")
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
		Vector3(-14.20, FLOOR_Y + 3.84, PORTAL_Z_CENTER),
		Vector3(0.0, 90.0, 0.0),
		4.30,
		0.34,
		"NUCLEAR PLANT NO. 4  •  MINATOM-84",
		"АТОМНАЯ ЭЛЕКТРОСТАНЦИЯ №4  •  СЕКТОР 84",
		Color("#ffb000"),
		true,
		false
	)

	# West flank Soviet information boards
	_add_plaque(decor, "WestVisitorNoticePlaque", Vector3(-14.74, FLOOR_Y + 2.02, -44.60), Vector3(0.0, 90.0, 0.0), 1.32, 0.72, "PROPUK PASS REGULATIONS", "ФОТОСЪЁМКА, ПАНИКА И ДОЗИМЕТРЫ ЗАПРЕЩЕНЫ • СЛАВА ПЛАНУ", Color("#ffb000"), true, false)
	_spawn_shared_prop(decor, "WestMaintBoard", PATH_MAINT_BOARD_GLB, Vector3(-14.72, FLOOR_Y + 1.98, -35.40), Vector3(0.0, 90.0, 0.0))

	# 2. South Waiting Lounge (2 Bench Sets + DOSKA POCHETA Honor Board centered at Z = -33.32)
	var bench_scene: PackedScene = load(PATH_BENCH_SET_GLB) as PackedScene
	if bench_scene != null:
		for bi: int in range(2):
			var bx: float = -11.40 if bi == 0 else -4.80
			var bpos: Vector3 = Vector3(bx, FLOOR_Y, -34.05)
			var inst: Node3D = bench_scene.instantiate() as Node3D
			inst.name = "WaitingBenchSet_%d" % bi
			inst.position = bpos
			inst.rotation_degrees = Vector3(0.0, 180.0, 0.0)
			decor.add_child(inst)
			_apply_cad_material_slots(inst, slots)
			_add_box_proxy("BenchSetProxy_%d" % bi, Vector3(2.84, 0.88, 0.72), bpos + Vector3(0.0, 0.44, 0.0))

	var honor_scene: PackedScene = load(PATH_HONOR_BOARD_GLB) as PackedScene
	if honor_scene != null:
		var hpos: Vector3 = Vector3(-8.10, FLOOR_Y + 1.05, -33.32)
		var hinst: Node3D = honor_scene.instantiate() as Node3D
		hinst.name = "HonorBoardDisplay"
		hinst.position = hpos
		hinst.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		decor.add_child(hinst)
		_apply_cad_material_slots(hinst, slots)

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

	# 3. Clean North Wall Utility Accents & Freestanding MINATOM Info Stands + Ash Urns
	_spawn_shared_prop(decor, "NorthWallClock", PATH_CLOCK_GLB, Vector3(-3.60, FLOOR_Y + 2.75, HALL_Z_MIN + 0.06), Vector3.ZERO)
	_spawn_shared_prop(decor, "NorthWallFireKit", PATH_FIRE_STATION_GLB, Vector3(-3.60, FLOOR_Y + 0.90, HALL_Z_MIN + 0.12), Vector3.ZERO)
	_spawn_shared_prop(decor, "NorthWallIntercom", PATH_TASH_PHONE_GLB, Vector3(-12.60, FLOOR_Y + 1.52, HALL_Z_MIN + 0.06), Vector3.ZERO)
	_spawn_shared_prop(decor, "NorthBreakerSHO4", PATH_SHO4_BREAKER_GLB, Vector3(-13.60, FLOOR_Y, HALL_Z_MIN + 0.16), Vector3.ZERO)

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
			_add_box_proxy("InfoStandProxy_%d" % si, Vector3(1.20, 1.92, 0.52), ipos + Vector3(0.0, 0.96, 0.0), Vector3(0.0, iry, 0.0))
			_add_plaque(iinst, "InfoStandNoticePlaque_%d" % si, Vector3(-0.10, 1.48, 0.068), Vector3.ZERO, 0.78, 0.40, str(sp["title"]), str(sp["sub"]), Color("#ffb000"), true, true)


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
			{"name": "PosterFrame_Vest_Camera", "pos": Vector3(-0.62, FLOOR_Y + 2.24, VEST_Z_MAX - 0.02), "rot": Vector3(0.0, 180.0, 0.0), "sc": 0.84, "ch": 6, "tag": "KGB NOTICE 84-E", "sub": "УЛЫБАЙТЕСЬ — ВАС СНИМАЕТ КГБ"},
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

	# 2. Monumental South Wall Crimson Propaganda Slogan Banner above BOARD OF HONOR
	var banner_root: Node3D = Node3D.new()
	banner_root.name = "SouthGrandSloganBanner"
	banner_root.position = Vector3(-8.10, FLOOR_Y + 3.34, HALL_Z_MAX - 0.04)
	banner_root.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	prop_root.add_child(banner_root)

	_add_box(banner_root, "SloganBrassBorder", Vector3(4.58, 0.52, 0.036), Vector3.ZERO, _mat_brass)
	_add_box(banner_root, "SloganCrimsonCloth", Vector3(4.46, 0.42, 0.044), Vector3(0.0, 0.0, 0.004), _mat_alarm_red)
	for sbx: float in [-2.08, -1.04, 0.0, 1.04, 2.08]:
		for sby: float in [-0.23, 0.23]:
			_add_box(banner_root, "SloganStud_%d_%d" % [int(sbx * 100.0), int(sby * 100.0)], Vector3(0.026, 0.026, 0.018), Vector3(sbx, sby, 0.022), _mat_brass)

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
			_add_box_proxy("BannerStandProxy_%d" % fi, Vector3(0.90, 3.10, 0.56), fpos + Vector3(0.0, 1.55, 0.0), Vector3(0.0, fry, 0.0))
			_add_plaque(finst, "BannerPedestalPlate", Vector3(0.0, 0.285, 0.188), Vector3.ZERO, 0.26, 0.075, "MINATOM-84", "ЗНАМЯ ТРУДА", Color("#ffb000"), true, true)

	# 4. Wall-Mounted "DAYS WITHOUT MELTDOWN" Mechanical Flip-Digit Board + Taped 9999 Correction
	var inc_scene: PackedScene = load(PATH_INCIDENT_BOARD_GLB) as PackedScene
	if inc_scene != null:
		var inc: Node3D = inc_scene.instantiate() as Node3D
		inc.name = "DaysWithoutMeltdownBoard"
		inc.position = Vector3(-5.05, FLOOR_Y + 2.28, HALL_Z_MIN + 0.02)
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
	probe.ambient_color = Color("#120f0b")
	probe.ambient_color_energy = 0.16
	lroot.add_child(probe)

	# 2. Primary Hero Shadow-Casting Overhead SpotLight3D illuminating Turnstiles & Burgundy Carpet
	var hero_spot: SpotLight3D = SpotLight3D.new()
	hero_spot.name = "LobbyHeroChandelierSpot"
	hero_spot.position = Vector3(-6.20, FLOOR_Y + 3.65, -40.00)
	hero_spot.look_at_from_position(hero_spot.position, Vector3(-8.40, FLOOR_Y + 0.40, -40.80), Vector3.UP)
	hero_spot.light_color = Color("#ffca82")
	hero_spot.light_energy = 26.0
	hero_spot.spot_range = 14.0
	hero_spot.spot_angle = 58.0
	hero_spot.spot_attenuation = 1.35
	hero_spot.light_volumetric_fog_energy = 0.85
	hero_spot.shadow_enabled = true
	hero_spot.distance_fade_enabled = false
	lroot.add_child(hero_spot)
	_facility_lights.append({"light": hero_spot, "base": 26.0})

	# 3. Cold Siberian Winter Twilight AreaLight3D + Volumetric Shaft through West Frosted Entrance (exempt from brownout!)
	var portal_daylight: AreaLight3D = AreaLight3D.new()
	portal_daylight.name = "MainEntranceTwilightAreaLight"
	portal_daylight.position = Vector3(-14.15, FLOOR_Y + 1.85, PORTAL_Z_CENTER)
	portal_daylight.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	portal_daylight.area_size = Vector2(3.80, 2.70)
	portal_daylight.light_color = Color("#6baee6")
	portal_daylight.light_energy = 24.0
	portal_daylight.area_normalize_energy = true
	portal_daylight.area_range = 10.5
	portal_daylight.area_attenuation = 1.35
	portal_daylight.light_volumetric_fog_energy = 0.90
	portal_daylight.shadow_enabled = false
	lroot.add_child(portal_daylight)

	var winter_shaft: SpotLight3D = SpotLight3D.new()
	winter_shaft.name = "WestPortalWinterShaft"
	winter_shaft.position = Vector3(-14.20, FLOOR_Y + 2.65, PORTAL_Z_CENTER)
	winter_shaft.look_at_from_position(winter_shaft.position, Vector3(-10.20, FLOOR_Y + 0.10, PORTAL_Z_CENTER), Vector3.UP)
	winter_shaft.light_color = Color("#7bb8e8")
	winter_shaft.light_energy = 14.0
	winter_shaft.spot_range = 8.5
	winter_shaft.spot_angle = 48.0
	winter_shaft.spot_attenuation = 1.40
	winter_shaft.light_volumetric_fog_energy = 0.85
	winter_shaft.shadow_enabled = false
	lroot.add_child(winter_shaft)

	# 4. Sculpted Warm Chandelier Pools (lower West pools so winter twilight owns the portal!) + Focal Accents
	var omni_specs: Array[Dictionary] = [
		{"name": "VestibuleWarmPool", "pos": Vector3(0.30, FLOOR_Y + 2.65, PORTAL_Z_CENTER), "col": Color("#ffc67c"), "e": 5.8, "r": 6.6, "vf": 0.14},
		{"name": "ChandPool_NW", "pos": Vector3(-11.40, FLOOR_Y + 3.25, -43.00), "col": Color("#ffbe70"), "e": 5.4, "r": 7.4, "vf": 0.12},
		{"name": "ChandPool_NC", "pos": Vector3(-7.80, FLOOR_Y + 3.25, -43.00), "col": Color("#ffc478"), "e": 6.8, "r": 8.0, "vf": 0.14},
		{"name": "ChandPool_NE", "pos": Vector3(-4.20, FLOOR_Y + 3.25, -43.00), "col": Color("#ffc274"), "e": 6.2, "r": 7.8, "vf": 0.12},
		{"name": "ChandPool_SW", "pos": Vector3(-11.40, FLOOR_Y + 3.25, -37.00), "col": Color("#ffbe70"), "e": 5.4, "r": 7.4, "vf": 0.12},
		{"name": "ChandPool_SC", "pos": Vector3(-7.80, FLOOR_Y + 3.25, -37.00), "col": Color("#ffc478"), "e": 6.8, "r": 8.0, "vf": 0.14},
		{"name": "ChandPool_SE", "pos": Vector3(-4.20, FLOOR_Y + 3.25, -37.00), "col": Color("#ffc274"), "e": 6.2, "r": 7.8, "vf": 0.12},
		{"name": "SecurityBoothInteriorLamp", "pos": Vector3(-7.60, FLOOR_Y + 1.85, -45.00), "col": Color("#ffae4d"), "e": 11.5, "r": 5.2, "vf": 0.35},
		{"name": "HonorBoardWash", "pos": Vector3(-8.10, FLOOR_Y + 2.45, -34.25), "col": Color("#ffc46e"), "e": 9.0, "r": 5.8, "vf": 0.25},
		{"name": "IncidentBoardRedGlow", "pos": Vector3(-5.05, FLOOR_Y + 2.58, HALL_Z_MIN + 0.28), "col": Color("#ff3b30"), "e": 1.4, "r": 2.8, "vf": 0.25},
		{"name": "ArchwayWarmAccent", "pos": Vector3(-1.95, FLOOR_Y + 3.05, PORTAL_Z_CENTER), "col": Color("#ffb048"), "e": 2.2, "r": 3.8, "vf": 0.20},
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
	west_fog.size = Vector3(4.60, 3.20, 6.20)
	west_fog.position = Vector3(-12.60, FLOOR_Y + 1.65, PORTAL_Z_CENTER)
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

	var foyer_fog: FogVolume = FogVolume.new()
	foyer_fog.name = "GrandFoyerChandelierHaze"
	foyer_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	foyer_fog.size = Vector3(8.20, 2.80, 8.60)
	foyer_fog.position = Vector3(-7.40, FLOOR_Y + 2.45, PORTAL_Z_CENTER)
	var foyer_fog_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
		Color("#d6b588"),
		0.012,
		Vector3(0.20, 0.18, 0.20),
		Vector3(0.38, 0.34, 0.38),
		Vector3(0.010, 0.024, -0.008),
		Vector3(-0.012, 0.032, 0.010),
		Vector3(0.30, 0.26, 0.30),
		0.16,
		0.52,
		1.15,
		0.80,
		0.20,
		1.45
	)
	foyer_fog.material = foyer_fog_mat
	vroot.add_child(foyer_fog)
	_owned_fog_mats.append(foyer_fog_mat)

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
	d.distance_fade_begin = 26.0
	d.distance_fade_length = 8.0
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
		"cast_iron": _mat_cast_iron,
		"forged_steel": _mat_forged_steel,
		"chrome_bezel": _mat_stainless,
		"brass": _mat_brass,
		"wood_walnut": _mat_walnut,
		"enamel_cream": _mat_enamel_cream,
		"terrazzo_stone": _mat_terrazzo,
		"vinyl_burgundy": _mat_vinyl_burgundy,
		"bakelite": _mat_bakelite,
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
		"enamel_olive": _mat_enamel_cream,
		"enamel_cabinet": _mat_enamel_cream,
		"enamel_grey": _mat_forged_steel,
		"bakelite": _mat_bakelite,
		"alarm_red": _mat_alarm_red,
		"leather": _mat_vinyl_burgundy,
		"glass": _mat_clear_glass,
		"diffuser": _mat_opal_lamp,
		"phosphor": _mat_led_green,
	})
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
	is_small: bool = false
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
	for ri: int in range(4):
		var sx: float = -rx if (ri % 2 == 0) else rx
		var sy: float = ry if (ri < 2) else -ry
		var riv: MeshInstance3D = MeshInstance3D.new()
		riv.name = "PlaqueRivet_%d" % ri
		riv.mesh = r_mesh
		riv.material_override = _mat_brass
		riv.position = Vector3(sx, sy, 0.009)
		riv.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		root.add_child(riv)

	var t_lbl: Label3D = Label3D.new()
	t_lbl.name = "PlaqueTitle"
	t_lbl.text = title_txt
	t_lbl.font = _get_eng_font() if use_kremlin else _get_cyr_font()
	t_lbl.font_size = 24 if is_small else 32
	t_lbl.pixel_size = clampf(ph * 0.010, 0.00042, 0.0018)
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
		s_lbl.pixel_size = clampf(ph * 0.0075, 0.00036, 0.00125)
		s_lbl.modulate = Color("#e6dec3")
		s_lbl.outline_size = 0
		s_lbl.position = Vector3(0.0, -ph * 0.22, 0.010)
		root.add_child(s_lbl)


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
	var open_deg: float = lerpf(0.0, WEST_DOOR_MAX_DEG, _west_door_open_frac)
	if is_instance_valid(_west_door_north_pivot):
		_west_door_north_pivot.rotation_degrees.y = -90.0 - open_deg
	if is_instance_valid(_west_door_south_pivot):
		_west_door_south_pivot.rotation_degrees.y = 90.0 + open_deg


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
	var target_frac: float = (WEST_DOOR_DEFAULT_DEG / WEST_DOOR_MAX_DEG) if opening else 0.0
	_west_door_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if opening else Tween.EASE_IN)
	_west_door_tween.tween_method(_set_west_door_frac_tween, _west_door_open_frac, target_frac, 0.72)
	if opening:
		_play_west_door_sfx(_west_door_unlatch_sfx, -2.5, 1.08)
	else:
		_west_door_tween.tween_callback(_play_west_door_sfx.bind(_west_door_slam_sfx, -4.0, 1.15))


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
	var open_world_dir: Vector3 = Vector3(-1.0, 0.0, 0.0)
	var cam_right: Vector3 = cam.global_transform.basis.x
	var cam_fwd: Vector3 = -cam.global_transform.basis.z
	var dir2d: Vector2 = Vector2(open_world_dir.dot(cam_right), -open_world_dir.dot(cam_fwd))
	if dir2d.length_squared() < 0.0001:
		return Vector2(-1.0, 0.0)
	return dir2d.normalized()


func _begin_west_door_drag() -> void:
	if _west_door_tween != null and _west_door_tween.is_valid():
		_west_door_tween.kill()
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
