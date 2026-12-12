@tool
class_name KomradServerRoom3D
extends Node3D

## Floor 3 (Y = +15.00m) K.O.M.R.A.D.-84 Soviet AI Mainframe & Retro-Futuristic Techno-Nest.
## Replaces the empty Floor 3 test room in Sector84Elevator3D with:
##   - Security Entry Vestibule aligned 1:1 with Elevator Portal (X = 2.20, Z = -40.62..-39.38)
##   - 14m x 14m x 5.4m Cathedral Mainframe Hall with real recessed subfloor cable trenches & iron grates
##   - Central 232-part K.O.M.R.A.D.-84 Octagonal Core Tower with spinning ferrite core & 4 live Eye CRTs
##   - 12 orbiting EC-5017 Magnetic Tape Racks (24 animated spinning tape reels + status LEDs)
##   - 3 Multi-Screen Diagnostic Consoles + 4 Ceiling-Hung 3-Monitor CRT Gimbals (live Nearest SubViewports)
##   - Dense overhead cable-ladder arches + draped umbilical cable web + 2 Freon Cryo-Chiller units
##   - Tri-tone Forward+ Chiaroscuro lighting (native AreaLight3D CRT bounce, ReflectionProbe, zero-leak audio)
##   - 100% analytical Jolt BoxShape3D / CylinderShape3D collision proxies (ZERO trimesh, Level 3 safe walkable entrance)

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
const VEST_HEIGHT: float = 3.40

const HALL_X_MIN: float = -15.60
const HALL_X_MAX: float = -1.60
const HALL_Z_MIN: float = -47.00
const HALL_Z_MAX: float = -33.00
const HALL_HEIGHT: float = 5.40

const CORE_CENTER: Vector3 = Vector3(-8.60, FLOOR_Y, -40.00)

const PATH_CORE_GLB: String = "res://assets/models/server_room/komrad_mainframe_core_tower.glb"
const PATH_TAPE_RACK_GLB: String = "res://assets/models/server_room/komrad_tape_drive_rack.glb"
const PATH_CRT_CLUSTER_GLB: String = "res://assets/models/server_room/komrad_crt_terminal_cluster.glb"
const PATH_CABLE_ARCH_GLB: String = "res://assets/models/server_room/komrad_cable_nest_arch.glb"
const PATH_CRYO_CHILLER_GLB: String = "res://assets/models/server_room/komrad_cryo_chiller_unit.glb"
const PATH_SUSP_RIG_GLB: String = "res://assets/models/server_room/komrad_suspended_monitor_rig.glb"

const PATH_LSP_LAMP_GLB: String = "res://assets/models/shared/soviet_lsp_fluorescent_lamp.glb"
const PATH_CAGE_LAMP_GLB: String = "res://assets/models/shared/soviet_bulkhead_cage_lamp.glb"
const PATH_TASH_PHONE_GLB: String = "res://assets/models/shared/soviet_tash1319_wall_phone.glb"
const PATH_PK4_HYDRANT_GLB: String = "res://assets/models/shared/soviet_fire_hydrant_pk4.glb"
const PATH_SHO4_BREAKER_GLB: String = "res://assets/models/shared/soviet_breaker_cabinet_sho4.glb"
const PATH_CLOCK_GLB: String = "res://assets/models/shared/soviet_analog_wall_clock.glb"
const PATH_CHAIR_GLB: String = "res://assets/models/reactor_hall/soviet_operator_swivel_chair.glb"

const PATH_CORR_FLOOR_MAT: String = "res://modules/turbine_hall/materials/corridor_floor_wet.tres"
const PATH_CORR_UPPER_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_upper.tres"
const PATH_CORR_CEIL_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_ceiling.tres"
const PATH_CORR_RIB_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_rib.tres"
const PATH_CORR_DADO_MAT: String = "res://modules/turbine_hall/materials/corridor_dado_green.tres"
const PATH_CORR_STRIPE_MAT: String = "res://modules/turbine_hall/materials/corridor_stripe_ochre.tres"
const PATH_GRATE_MAT: String = "res://modules/turbine_hall/materials/corridor_metal_grate.tres"
const PATH_CAST_IRON_MAT: String = "res://modules/turbine_hall/materials/doorframe_cast_iron.tres"
const PATH_STEEL_TRIM_MAT: String = "res://modules/turbine_hall/materials/doorframe_gunmetal_trim.tres"
const PATH_OLIVE_MAT: String = "res://modules/turbine_hall/materials/blast_door_armor_olive.tres"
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
var _mat_ceiling: Material
var _mat_rib: Material
var _mat_dado: Material
var _mat_stripe: Material
var _mat_grate: Material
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
var _mat_core_phosphor: StandardMaterial3D
var _mat_led_green: StandardMaterial3D
var _mat_led_amber: StandardMaterial3D
var _mat_lamp_bulb: StandardMaterial3D
var _mat_trench_bed: StandardMaterial3D
var _mat_clear_bay_glass: StandardMaterial3D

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
var _dust_material: ShaderMaterial = null
var _flicker_light: Light3D = null
var _flicker_base_energy: float = 0.0
var _core_pulse_omni: OmniLight3D = null
var _core_pulse_base_energy: float = 9.5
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
	_dust_material = null
	_flicker_light = null
	_flicker_base_energy = 0.0
	_core_pulse_omni = null
	_core_undergrate_omni = null
	_arch_crimson_omni = null

	for dm: StandardMaterial3D in _crt_materials:
		if dm != null:
			dm.albedo_texture = null
			dm.emission_texture = null
	_crt_materials.clear()
	_crt_entries.clear()
	_tape_reels.clear()
	_facility_lights.clear()
	_owned_materials.clear()
	_owned_textures.clear()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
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
	if _crt_redraw_acc >= 0.28:
		_crt_redraw_acc = 0.0
		for entry: Dictionary in _crt_entries:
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
			_core_undergrate_omni.light_energy = 4.6 * (0.90 + 0.12 * sin(_anim_time * pulse_spd + 0.6))
		if is_instance_valid(_arch_crimson_omni):
			_arch_crimson_omni.light_energy = 2.4 * (0.84 + 0.16 * sin(_anim_time * (5.4 if redline else 2.1)))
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
	_build_recessed_cable_trenches()
	_build_core_mainframe()
	_build_tape_rack_rings()
	_build_diagnostic_consoles()
	_build_cryo_chillers()
	_build_techno_nest_canopy()
	_build_lighting_and_probe()
	_build_volumetrics_and_dust()
	_build_atmosphere_decals()
	_build_spatial_audio()


func _init_materials() -> void:
	_mat_floor = _load_mat(PATH_CORR_FLOOR_MAT, Color("#262b28"))
	_mat_wall = _load_mat(PATH_CORR_UPPER_MAT, Color("#2e3330"))
	_mat_ceiling = _load_mat(PATH_CORR_CEIL_MAT, Color("#202422"))
	_mat_rib = _load_mat(PATH_CORR_RIB_MAT, Color("#242926"))
	_mat_dado = _load_mat(PATH_CORR_DADO_MAT, Color("#22342c"))
	_mat_stripe = _load_mat(PATH_CORR_STRIPE_MAT, Color("#8c5e18"))
	_mat_grate = _load_mat(PATH_GRATE_MAT, Color("#2a2d2f"))
	_mat_cast_iron = _load_mat(PATH_CAST_IRON_MAT, Color("#181b1c"))
	_mat_forged_steel = _load_mat(PATH_STEEL_TRIM_MAT, Color("#3a4042"))
	_mat_olive = _load_mat(PATH_OLIVE_MAT, Color("#24332b"))
	_mat_bakelite = _load_mat(PATH_BAKELITE_MAT, Color("#141414"))
	_mat_brass = _load_mat(PATH_BRASS_MAT, Color("#8a6a2a"))
	_mat_stainless = _load_mat(PATH_STAINLESS_MAT, Color("#9ba3a6"))
	_mat_plaque = _load_mat(PATH_PLAQUE_MAT, Color("#151b18"))
	_mat_chevron = _load_mat(PATH_CHEVRON_MAT, Color("#ffb000"))
	_mat_glass = _load_mat(PATH_GLASS_MAT, Color("#60857a"))

	_mat_copper = _make_std_mat("CopperBus", Color("#b85d2d"), 0.90, 0.28)
	_mat_ceramic = _make_std_mat("CeramicWhite", Color("#cfc7b4"), 0.05, 0.36)
	_mat_cable = _make_std_mat("CableJacket", Color("#111315"), 0.08, 0.70)
	_mat_alarm_red = _make_std_mat("AlarmRed", Color("#9c1816"), 0.20, 0.38)
	_mat_trench_bed = _make_std_mat("TrenchBed", Color("#0b0f0d"), 0.12, 0.85)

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
	# Channel 0: Core Monolith 512x320 K.O.M.R.A.D.-84 Neural Eye
	# Channel 1: Matrix Bus Hex Dump 320x200
	# Channel 2: Magnetic Tape & Freon Chiller Telemetry 320x200
	# Channel 3: KGB Ideological Surveillance Log 320x200
	var specs: Array[Dictionary] = [
		{"ch": 0, "w": 512, "h": 320, "tint": Color("#33ff66"), "energy": 1.45},
		{"ch": 1, "w": 320, "h": 200, "tint": Color("#33ff66"), "energy": 1.35},
		{"ch": 2, "w": 320, "h": 200, "tint": Color("#ffb000"), "energy": 1.30},
		{"ch": 3, "w": 320, "h": 200, "tint": Color("#33ff66"), "energy": 1.35},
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

		var drawer: _ServerCRTDrawer = _ServerCRTDrawer.new(_get_eng_font(), ch_idx)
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
		_crt_entries.append({"vp": vp, "drawer": drawer, "mat": mat})


func _build_vestibule_and_shell() -> void:
	var arch: Node3D = Node3D.new()
	arch.name = "ServerRoomArchitecture"
	add_child(arch)

	# 1. Security Entry Vestibule (X = -1.60..+2.20, Z = -42.50..-37.50, H = 3.40m)
	# Strictly aligned with Sector84Elevator3D Floor 3 threshold sill (X = 2.21..2.91, Z = -40.62..-39.38)
	var v_wx: float = VEST_X_MAX - VEST_X_MIN  # 3.80m
	var v_cx: float = (VEST_X_MIN + VEST_X_MAX) * 0.5  # 0.30m
	var v_wz: float = VEST_Z_MAX - VEST_Z_MIN  # 5.00m
	var v_cz: float = (VEST_Z_MIN + VEST_Z_MAX) * 0.5  # -40.00m

	_add_box(arch, "VestibuleFloorSlab", Vector3(v_wx + 0.02, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz), _mat_floor)
	_add_box_proxy("VestibuleFloorProxy", Vector3(v_wx + 0.04, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz))
	_add_box(arch, "VestibuleCeilingSlab", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz), _mat_ceiling)
	_add_box_proxy("VestibuleCeilProxy", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz))

	# Vestibule North & South walls (South wall split for Stairwell Alcove doorway X = 0.54..1.86)
	for side_z: Array in [["N", VEST_Z_MIN, 1.0]]:
		var tag: String = str(side_z[0])
		var pz: float = float(side_z[1])
		var in_s: float = float(side_z[2])
		_add_box(arch, "VestWall_%s" % tag, Vector3(v_wx + 0.08, VEST_HEIGHT, 0.18), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT * 0.5, pz - in_s * 0.09), _mat_wall)
		_add_box_proxy("VestWallProxy_%s" % tag, Vector3(v_wx + 0.08, VEST_HEIGHT, 0.18), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT * 0.5, pz - in_s * 0.09))
		_add_box(arch, "VestDado_%s" % tag, Vector3(v_wx - 0.06, 1.80, 0.03), Vector3(v_cx, FLOOR_Y + 0.902, pz + in_s * 0.015), _mat_dado)
		_add_box(arch, "VestStripe_%s" % tag, Vector3(v_wx - 0.06, 0.09, 0.034), Vector3(v_cx, FLOOR_Y + 1.855, pz + in_s * 0.017), _mat_stripe)

	var sd_x0: float = 0.54
	var sd_x1: float = 1.86
	for sw_seg: Array in [["W", VEST_X_MIN - 0.04, sd_x0], ["E", sd_x1, VEST_X_MAX + 0.04]]:
		var stag: String = str(sw_seg[0])
		var sx0: float = float(sw_seg[1])
		var sx1: float = float(sw_seg[2])
		var sw_len: float = sx1 - sx0
		var sw_cx: float = (sx0 + sx1) * 0.5
		_add_box(arch, "VestWall_S_%s" % stag, Vector3(sw_len, VEST_HEIGHT, 0.18), Vector3(sw_cx, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.09), _mat_wall)
		_add_box_proxy("VestWallProxy_S_%s" % stag, Vector3(sw_len, VEST_HEIGHT, 0.18), Vector3(sw_cx, FLOOR_Y + VEST_HEIGHT * 0.5, VEST_Z_MAX + 0.09))
		if sw_len > 0.20:
			var t_len: float = sw_len - 0.06
			var t_cx: float = sw_cx + (0.015 if stag == "W" else -0.015)
			_add_box(arch, "VestDado_S_%s" % stag, Vector3(t_len, 1.80, 0.03), Vector3(t_cx, FLOOR_Y + 0.902, VEST_Z_MAX - 0.015), _mat_dado)
			_add_box(arch, "VestStripe_S_%s" % stag, Vector3(t_len, 0.09, 0.034), Vector3(t_cx, FLOOR_Y + 1.855, VEST_Z_MAX - 0.017), _mat_stripe)
	var s_lintel_h: float = VEST_HEIGHT - PORTAL_HEIGHT
	_add_box(arch, "VestWall_S_Lintel", Vector3(sd_x1 - sd_x0, s_lintel_h, 0.18), Vector3((sd_x0 + sd_x1) * 0.5, FLOOR_Y + PORTAL_HEIGHT + s_lintel_h * 0.5, VEST_Z_MAX + 0.09), _mat_wall)
	_add_box_proxy("VestWallProxy_S_Lintel", Vector3(sd_x1 - sd_x0, s_lintel_h, 0.18), Vector3((sd_x0 + sd_x1) * 0.5, FLOOR_Y + PORTAL_HEIGHT + s_lintel_h * 0.5, VEST_Z_MAX + 0.09))

	# Vestibule East Wall framing elevator portal (X = 2.20..2.64)
	for es: Array in [["N", VEST_Z_MIN, PORTAL_Z_MIN - 0.07], ["S", PORTAL_Z_MAX + 0.07, VEST_Z_MAX]]:
		var etag: String = str(es[0])
		var ez0: float = float(es[1])
		var ez1: float = float(es[2])
		var elen: float = ez1 - ez0
		var ecz: float = (ez0 + ez1) * 0.5
		_add_box(arch, "VestEast_%s" % etag, Vector3(0.44, VEST_HEIGHT, elen), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, ecz), _mat_wall)
		_add_box_proxy("VestEastProxy_%s" % etag, Vector3(0.44, VEST_HEIGHT, elen), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + VEST_HEIGHT * 0.5, ecz))
		var tz0: float = VEST_Z_MIN + 0.02 if etag == "N" else PORTAL_Z_MAX + 0.15
		var tz1: float = PORTAL_Z_MIN - 0.15 if etag == "N" else VEST_Z_MAX - 0.02
		var tlen: float = tz1 - tz0
		var tcz: float = (tz0 + tz1) * 0.5
		_add_box(arch, "VestEastDado_%s" % etag, Vector3(0.03, 1.80, tlen), Vector3(VEST_X_MAX - 0.015, FLOOR_Y + 0.902, tcz), _mat_dado)
		_add_box(arch, "VestEastStripe_%s" % etag, Vector3(0.034, 0.09, tlen), Vector3(VEST_X_MAX - 0.017, FLOOR_Y + 1.855, tcz), _mat_stripe)

	var lintel_h: float = VEST_HEIGHT - (PORTAL_HEIGHT + 0.07)
	_add_box(arch, "VestEastLintel", Vector3(0.44, lintel_h, PORTAL_WIDTH + 0.14), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + (PORTAL_HEIGHT + 0.07) + lintel_h * 0.5, PORTAL_Z_CENTER), _mat_wall)
	_add_box_proxy("VestEastLintelProxy", Vector3(0.44, lintel_h, PORTAL_WIDTH + 0.14), Vector3(VEST_X_MAX + 0.22, FLOOR_Y + (PORTAL_HEIGHT + 0.07) + lintel_h * 0.5, PORTAL_Z_CENTER))

	# Vestibule props cleanly tucked against North/South walls (leaving Z=-41.20..-38.80 100% clear for QAElevatorTest!)
	_spawn_shared_prop(arch, "VestSho4Breaker", PATH_SHO4_BREAKER_GLB, Vector3(0.75, FLOOR_Y, VEST_Z_MIN + 0.02), Vector3(0.0, 0.0, 0.0))
	_spawn_shared_prop(arch, "VestTashPhone", PATH_TASH_PHONE_GLB, Vector3(1.55, FLOOR_Y + 1.48, VEST_Z_MIN + 0.02), Vector3(0.0, 0.0, 0.0))
	_spawn_shared_prop(arch, "VestPk4Hydrant", PATH_PK4_HYDRANT_GLB, Vector3(-0.65, FLOOR_Y, VEST_Z_MAX - 0.02), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(arch, "VestAnalogClock", PATH_CLOCK_GLB, Vector3(-0.05, FLOOR_Y + 2.35, VEST_Z_MAX - 0.02), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(arch, "VestLspLamp", PATH_LSP_LAMP_GLB, Vector3(0.35, FLOOR_Y + VEST_HEIGHT - 0.02, PORTAL_Z_CENTER), Vector3(0.0, 90.0, 0.0))

	# 2. Monumental Security Partition Wall at X = -1.60 with wide 3.00m x 2.90m Archway into Mainframe Cathedral
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN  # 14.0m
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5  # -40.0m
	var arch_z0: float = -41.50
	var arch_z1: float = -38.50
	var arch_h: float = 2.90
	var pwall_x: float = HALL_X_MAX  # -1.60

	for seg: Array in [["N", HALL_Z_MIN, arch_z0], ["S", arch_z1, HALL_Z_MAX]]:
		var stag: String = str(seg[0])
		var z0: float = float(seg[1])
		var z1: float = float(seg[2])
		var len_z: float = z1 - z0
		var cz: float = (z0 + z1) * 0.5
		_add_box(arch, "PartitionWall_%s" % stag, Vector3(0.32, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz), _mat_wall)
		_add_box_proxy("PartitionProxy_%s" % stag, Vector3(0.32, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz))
		_add_box(arch, "PartitionDado_%s" % stag, Vector3(0.03, 1.80, len_z - 0.04), Vector3(pwall_x - 0.175, FLOOR_Y + 0.902, cz), _mat_dado)
		_add_box(arch, "PartitionStripe_%s" % stag, Vector3(0.034, 0.09, len_z - 0.04), Vector3(pwall_x - 0.177, FLOOR_Y + 1.855, cz), _mat_stripe)

	var p_lintel_h: float = HALL_HEIGHT - arch_h
	_add_box(arch, "PartitionHeader", Vector3(0.32, p_lintel_h, arch_z1 - arch_z0), Vector3(pwall_x, FLOOR_Y + arch_h + p_lintel_h * 0.5, PORTAL_Z_CENTER), _mat_wall)
	_add_box_proxy("PartitionHeaderProxy", Vector3(0.32, p_lintel_h, arch_z1 - arch_z0), Vector3(pwall_x, FLOOR_Y + arch_h + p_lintel_h * 0.5, PORTAL_Z_CENTER))

	# Steel archway jambs + hazard threshold strip + dual Kremlin title plaques facing East & West
	_add_box(arch, "ArchSteelJambN", Vector3(0.42, arch_h, 0.16), Vector3(pwall_x, FLOOR_Y + arch_h * 0.5, arch_z0 + 0.06), _mat_cast_iron)
	_add_box(arch, "ArchSteelJambS", Vector3(0.42, arch_h, 0.16), Vector3(pwall_x, FLOOR_Y + arch_h * 0.5, arch_z1 - 0.06), _mat_cast_iron)
	_add_box(arch, "ArchSteelHeader", Vector3(0.46, 0.24, 3.24), Vector3(pwall_x, FLOOR_Y + arch_h + 0.08, PORTAL_Z_CENTER), _mat_cast_iron)
	_add_box(arch, "ArchHazardBrowE", Vector3(0.04, 0.09, 3.04), Vector3(pwall_x + 0.23, FLOOR_Y + arch_h - 0.01, PORTAL_Z_CENTER), _mat_chevron)
	_add_box(arch, "ArchHazardBrowW", Vector3(0.04, 0.09, 3.04), Vector3(pwall_x - 0.23, FLOOR_Y + arch_h - 0.01, PORTAL_Z_CENTER), _mat_chevron)
	_add_plaque(arch, "ArchEntrancePlaqueE", Vector3(pwall_x + 0.24, FLOOR_Y + 3.06, PORTAL_Z_CENTER), Vector3(0.0, 90.0, 0.0), 2.15, 0.34, "K.O.M.R.A.D.-84 MAINFRAME", "ЗАЛ ЭВМ «КОМРАД-84»  •  ДОПУСК УРОВНЯ 3", Color("#33ff66"), true)
	_add_plaque(arch, "ArchEntrancePlaqueW", Vector3(pwall_x - 0.24, FLOOR_Y + 3.22, PORTAL_Z_CENTER), Vector3(0.0, -90.0, 0.0), 1.85, 0.28, "SECTOR 84  •  EXIT", "ВЫХОД К ЛИФТУ  •  ОТМ. +15.000", Color("#ffb000"), true)

	# 3. Cathedral Mainframe Hall Perimeter (X = -15.60..-1.60, Z = -47.00..-33.00, H = 5.40m)
	var h_wx: float = HALL_X_MAX - HALL_X_MIN  # 14.0m
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5  # -8.60m

	# Ceiling slab + 5 coffered structural concrete ribs running along Z
	_add_box(arch, "HallCeilingSlab", Vector3(h_wx + 0.60, 0.24, h_wz + 0.60), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.12, h_cz), _mat_ceiling)
	_add_box_proxy("HallCeilProxy", Vector3(h_wx + 0.60, 0.24, h_wz + 0.60), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.12, h_cz))
	for rx_i: int in range(5):
		var rx: float = HALL_X_MIN + 1.40 + float(rx_i) * 2.80
		_add_box(arch, "HallCeilRib_%d" % rx_i, Vector3(0.32, 0.36, h_wz), Vector3(rx, FLOOR_Y + HALL_HEIGHT - 0.18, h_cz), _mat_rib)
	for rz_i: int in range(5):
		var rz: float = HALL_Z_MIN + 1.40 + float(rz_i) * 2.80
		_add_box(arch, "HallCrossRib_%d" % rz_i, Vector3(h_wx, 0.28, 0.28), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.14, rz), _mat_rib)

	# Perimeter West, North, South walls + structural pilasters + dado + stripe
	_add_box(arch, "HallWallWest", Vector3(0.28, HALL_HEIGHT, h_wz + 0.40), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + HALL_HEIGHT * 0.5, h_cz), _mat_wall)
	_add_box_proxy("HallWestProxy", Vector3(0.28, HALL_HEIGHT, h_wz + 0.40), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + HALL_HEIGHT * 0.5, h_cz))
	_add_box(arch, "HallDadoWest", Vector3(0.03, 1.80, h_wz - 0.10), Vector3(HALL_X_MIN + 0.015, FLOOR_Y + 0.902, h_cz), _mat_dado)
	_add_box(arch, "HallStripeWest", Vector3(0.034, 0.09, h_wz - 0.10), Vector3(HALL_X_MIN + 0.017, FLOOR_Y + 1.855, h_cz), _mat_stripe)

	for nz: Array in [["North", HALL_Z_MIN, 1.0], ["South", HALL_Z_MAX, -1.0]]:
		var ntag: String = str(nz[0])
		var pz: float = float(nz[1])
		var ins: float = float(nz[2])
		_add_box(arch, "HallWall_%s" % ntag, Vector3(h_wx + 0.40, HALL_HEIGHT, 0.28), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, pz - ins * 0.14), _mat_wall)
		_add_box_proxy("HallWallProxy_%s" % ntag, Vector3(h_wx + 0.40, HALL_HEIGHT, 0.28), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, pz - ins * 0.14))
		_add_box(arch, "HallDado_%s" % ntag, Vector3(h_wx - 0.10, 1.80, 0.03), Vector3(h_cx, FLOOR_Y + 0.902, pz + ins * 0.015), _mat_dado)
		_add_box(arch, "HallStripe_%s" % ntag, Vector3(h_wx - 0.10, 0.09, 0.034), Vector3(h_cx, FLOOR_Y + 1.855, pz + ins * 0.017), _mat_stripe)

	# Structural concrete pilasters around perimeter
	for rx_p: int in range(4):
		var px: float = HALL_X_MIN + 2.80 + float(rx_p) * 2.80
		_add_box(arch, "PilasterN_%d" % rx_p, Vector3(0.42, HALL_HEIGHT, 0.28), Vector3(px, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MIN + 0.14), _mat_rib)
		_add_box(arch, "PilasterS_%d" % rx_p, Vector3(0.42, HALL_HEIGHT, 0.28), Vector3(px, FLOOR_Y + HALL_HEIGHT * 0.5, HALL_Z_MAX - 0.14), _mat_rib)
	for rz_p: int in range(4):
		var pz2: float = HALL_Z_MIN + 2.80 + float(rz_p) * 2.80
		_add_box(arch, "PilasterW_%d" % rz_p, Vector3(0.28, HALL_HEIGHT, 0.42), Vector3(HALL_X_MIN + 0.14, FLOOR_Y + HALL_HEIGHT * 0.5, pz2), _mat_rib)

	# Perimeter wall plaques & analog clock & safety lamps
	_add_plaque(arch, "WestMainPlaque", Vector3(HALL_X_MIN + 0.04, FLOOR_Y + 3.65, -40.00), Vector3(0.0, 90.0, 0.0), 3.10, 0.46, "MINATOM-84  •  C.P.U. K.O.M.R.A.D.-84", "ЦЕНТРАЛЬНАЯ ВЫЧИСЛИТЕЛЬНАЯ СИСТЕМА  •  СЛАВА КИБЕРНЕТИКЕ", Color("#33ff66"), true)
	_spawn_shared_prop(arch, "HallClockNorth", PATH_CLOCK_GLB, Vector3(-8.60, FLOOR_Y + 3.85, HALL_Z_MIN + 0.03), Vector3(0.0, 0.0, 0.0))


func _build_recessed_cable_trenches() -> void:
	# Multi-quadrant floor slab geometry leaving genuine 0.84m wide x 0.34m deep recessed cable trenches
	# running East-West along Z=-40.00 and North-South along X=-8.60!
	var tr: Node3D = Node3D.new()
	tr.name = "FloorAndRecessedCableTrenches"
	add_child(tr)

	var tw_half: float = 0.42  # 0.84m wide trench
	var w_x: float = (-8.60 - tw_half) - HALL_X_MIN  # 6.58m
	var e_x: float = HALL_X_MAX - (-8.60 + tw_half)  # 6.58m
	var cx_w: float = (HALL_X_MIN + (-8.60 - tw_half)) * 0.5  # -12.31m
	var cx_e: float = ((-8.60 + tw_half) + HALL_X_MAX) * 0.5  # -4.89m

	var n_z: float = (-40.00 - tw_half) - HALL_Z_MIN  # 6.58m
	var s_z: float = HALL_Z_MAX - (-40.00 + tw_half)  # 6.58m
	var cz_n: float = (HALL_Z_MIN + (-40.00 - tw_half)) * 0.5  # -43.71m
	var cz_s: float = ((-40.00 + tw_half) + HALL_Z_MAX) * 0.5  # -36.29m

	# 4 Solid Corner Concrete Floor Quadrants (top at FLOOR_Y = 15.00m, depth 0.36m down to 14.64m)
	var quad_specs: Array[Array] = [
		["NW", cx_w, w_x, cz_n, n_z],
		["SW", cx_w, w_x, cz_s, s_z],
		["NE", cx_e, e_x, cz_n, n_z],
		["SE", cx_e, e_x, cz_s, s_z],
	]
	for qs: Array in quad_specs:
		_add_box(tr, "FloorQuad_%s" % str(qs[0]), Vector3(float(qs[2]), 0.36, float(qs[4])), Vector3(float(qs[1]), FLOOR_Y - 0.18, float(qs[3])), _mat_floor)

	# Solid trench subfloor slab below 14.64m + continuous analytical walkable floor proxy at Y=15.00m (zero physics dips!)
	_add_box(tr, "TrenchSubFloorBed", Vector3(14.0, 0.18, 14.0), Vector3(-8.60, FLOOR_Y - 0.43, -40.00), _mat_trench_bed)
	_add_box_proxy("HallFloorWalkProxy", Vector3(14.0, 0.36, 14.0), Vector3(-8.60, FLOOR_Y - 0.18, -40.00))

	# Trench steel curb angles + glowing phosphor under-glow rails + copper/black trunk cables + walkable iron grates
	var grate_rot_z: Vector3 = Vector3.ZERO
	# East-West Trench (Z = -40.00, X = -15.40..-1.60)
	for gz_off: float in [-tw_half + 0.025, tw_half - 0.025]:
		_add_box(tr, "TrenchEWCurb_%d" % int(gz_off * 100.0), Vector3(13.80, 0.04, 0.04), Vector3(-8.60, FLOOR_Y - 0.015, -40.00 + gz_off), _mat_cast_iron)
	for ci: int in range(6):
		var cz_pipe: float = -40.00 - 0.25 + float(ci) * 0.10
		var cmat: Material = _mat_copper if ci % 3 == 1 else (_mat_core_phosphor if ci == 3 else _mat_cable)
		_add_cyl(tr, "EWTrenchCable_%d" % ci, 0.026 if ci != 3 else 0.012, 13.60, Vector3(-8.60, FLOOR_Y - 0.18 - (0.04 if ci == 3 else 0.0), cz_pipe), cmat, Vector3(0.0, 0.0, 90.0), 10)
	var xi: float = -15.00
	var g_idx: int = 0
	while xi <= -2.00:
		_add_box(tr, "TrenchGrateEW_%d" % g_idx, Vector3(0.96, 0.022, 0.78), Vector3(xi, FLOOR_Y - 0.012, -40.00), _mat_grate, grate_rot_z)
		xi += 1.00
		g_idx += 1

	# North-South Trench (X = -8.60, Z = -46.80..-33.20)
	for gx_off: float in [-tw_half + 0.025, tw_half - 0.025]:
		_add_box(tr, "TrenchNSCurb_%d" % int(gx_off * 100.0), Vector3(0.04, 0.04, 13.60), Vector3(-8.60 + gx_off, FLOOR_Y - 0.015, -40.00), _mat_cast_iron)
	for ci2: int in range(6):
		var cx_pipe: float = -8.60 - 0.25 + float(ci2) * 0.10
		var cmat2: Material = _mat_copper if ci2 % 3 == 0 else (_mat_core_phosphor if ci2 == 2 else _mat_cable)
		_add_cyl(tr, "NSTrenchCable_%d" % ci2, 0.026 if ci2 != 2 else 0.012, 13.40, Vector3(cx_pipe, FLOOR_Y - 0.24 - (0.04 if ci2 == 2 else 0.0), -40.00), cmat2, Vector3(90.0, 0.0, 0.0), 10)
	var zi: float = -46.40
	var g2_idx: int = 0
	while zi <= -33.40:
		if absf(zi - (-40.00)) > 0.65:
			_add_box(tr, "TrenchGrateNS_%d" % g2_idx, Vector3(0.78, 0.022, 0.96), Vector3(-8.60, FLOOR_Y - 0.012, zi), _mat_grate)
		zi += 1.00
		g2_idx += 1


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

	# Analytical Jolt Cylinder Proxy around Core Tower (Y=0..5.40m relative)
	_add_cyl_proxy("MainframeCoreProxy", 1.66, 5.40, CORE_CENTER + Vector3(0.0, 2.70, 0.0))

	# Mount 4 live Channel-0 K.O.M.R.A.D.-84 Neural Eye CRT Quads + native Godot 4.7 AreaLight3D bounces!
	var ch0_mat: StandardMaterial3D = _crt_materials[0] if _crt_materials.size() > 0 else null
	for bi: int in range(4):
		var yaw: float = float(bi) * 90.0
		var bay_piv: Node3D = Node3D.new()
		bay_piv.name = "CoreCRTScreenBay_%d" % bi
		bay_piv.rotation_degrees = Vector3(0.0, yaw, 0.0)
		core_root.add_child(bay_piv)

		var crt_mount: Node3D = Node3D.new()
		crt_mount.name = "CoreCRTMount_%d" % bi
		crt_mount.position = Vector3(0.0, 2.94, 1.24)
		crt_mount.rotation_degrees = Vector3(8.0, 0.0, 0.0)
		bay_piv.add_child(crt_mount)

		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(0.90, 0.56)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "CoreCRTScreenQuad_%d" % bi
		mi.mesh = qm
		mi.position = Vector3(0.0, 0.0, 0.008)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if ch0_mat != null:
			mi.material_override = ch0_mat
		crt_mount.add_child(mi)

		# Native Godot 4.7 rectangular AreaLight3D projecting true green CRT bounce from each monitor face!
		var al: AreaLight3D = AreaLight3D.new()
		al.name = "CoreCRTAreaLight_%d" % bi
		al.position = Vector3(0.0, 0.0, 0.08)
		al.area_size = Vector2(0.86, 0.52)
		al.area_range = 6.0
		al.area_attenuation = 1.35
		al.area_normalize_energy = true
		al.light_color = Color("#33ff66")
		al.light_energy = 2.05
		al.light_specular = 1.25
		al.shadow_enabled = false
		crt_mount.add_child(al)

		# Flush engraved Cyrillic/Kremlin bay nameplate pad on CrownSubLabelPad
		_add_plaque(bay_piv, "CoreBayLabel_%d" % bi, Vector3(0.0, 3.46, 1.215), Vector3.ZERO, 0.56, 0.10, "K.O.M.R.A.D.-84", "МОЗГОВОЙ ЦЕНТР • К%d" % (bi + 1), Color("#33ff66"), true, false)

	# Emerald phosphor light inside the floor grate pit directly around the plinth
	var pit_glow: OmniLight3D = OmniLight3D.new()
	pit_glow.name = "CoreUnderGrateEmeraldGlow"
	pit_glow.position = CORE_CENTER + Vector3(0.0, 0.65, 0.0)
	pit_glow.light_color = Color("#33ff66")
	pit_glow.light_energy = 4.6
	pit_glow.omni_range = 6.8
	pit_glow.omni_attenuation = 1.45
	pit_glow.light_volumetric_fog_energy = 1.25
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

	# 10 Soviet EC-5017 Magnetic Tape Racks arranged in a dramatic outer horseshoe around radius 5.75m
	# Leaving the East entrance sightline (-4.0..+2.2, Z=-40), diagnostic consoles, and floor trenches unobstructed!
	var angles_deg: Array[float] = [
		-158.0, -134.0, -112.0, -68.0, -46.0, -22.0,
		22.0, 48.0, 132.0, 158.0,
	]
	var radius_m: float = 5.75
	for ri: int in range(angles_deg.size()):
		var a_rad: float = deg_to_rad(angles_deg[ri])
		var r_x: float = CORE_CENTER.x + sin(a_rad) * radius_m
		var r_z: float = CORE_CENTER.z + cos(a_rad) * radius_m
		var rack_pos: Vector3 = Vector3(r_x, FLOOR_Y, r_z)

		var inst: Node3D = scene.instantiate() as Node3D
		inst.name = "TapeDriveRack_%02d" % ri
		inst.position = rack_pos
		var to_core: Vector3 = (CORE_CENTER - rack_pos)
		to_core.y = 0.0
		inst.rotation.y = atan2(to_core.x, to_core.z)
		racks_root.add_child(inst)
		_apply_cad_material_slots(inst, rack_slots)
		_disable_shadow_on_slot(inst, "glass")
		_rack_cable_tops.append(rack_pos + Vector3(0.0, 2.44, 0.0))

		_add_box_proxy("TapeRackProxy_%02d" % ri, Vector3(0.98, 2.38, 0.86), rack_pos + Vector3(0.0, 1.19, 0.0), Vector3(0.0, rad_to_deg(inst.rotation.y), 0.0))

		var rl: Node3D = inst.find_child("TapeReelL", true, false) as Node3D
		var rr: Node3D = inst.find_child("TapeReelR", true, false) as Node3D
		if rl != null:
			_disable_shadows_recursive(rl)
			_tape_reels.append({"node": rl, "phase": float(ri) * 0.73, "speed": 2.4 + float(ri % 3) * 0.6})
		if rr != null:
			_disable_shadows_recursive(rr)
			_tape_reels.append({"node": rr, "phase": float(ri) * 0.73 + 1.4, "speed": -2.2 - float(ri % 2) * 0.7})

		# Flush rack designation plaque on UpperNameplatePad
		_add_plaque(inst, "RackIDPlaque", Vector3(0.0, 2.28, 0.438), Vector3.ZERO, 0.60, 0.08, "ЕС-5017 №%02d" % (ri + 1), "НАКОПИТЕЛЬ НА МЛ", Color("#ffb000"), false, false)


func _build_diagnostic_consoles() -> void:
	var cons_root: Node3D = Node3D.new()
	cons_root.name = "DiagnosticConsoles"
	add_child(cons_root)

	var scene: PackedScene = load(PATH_CRT_CLUSTER_GLB) as PackedScene
	if scene == null:
		return
	var slots: Dictionary = _build_server_slot_map()

	# 3 Operator Diagnostic Console Clusters overlooking the Core (clear of East entrance aisle & outer 5.75m racks)
	var specs: Array[Dictionary] = [
		{"pos": Vector3(-5.15, FLOOR_Y, -42.20), "aim": CORE_CENTER, "label": "TERMINAL A • I/O MATRIX"},
		{"pos": Vector3(-5.15, FLOOR_Y, -37.80), "aim": CORE_CENTER, "label": "TERMINAL B • KGB TELEMETRY"},
		{"pos": Vector3(-11.80, FLOOR_Y, -37.55), "aim": CORE_CENTER, "label": "TERMINAL C • CRYO CONTROL"},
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
		_add_box_proxy("ConsoleDeskProxy_%d" % idx, Vector3(1.62, 1.55, 0.96), cpos + Vector3(0.0, 0.775, 0.0), Vector3(0.0, rad_to_deg(inst.rotation.y), 0.0))

		# Populate Center, Left, and Right CRT shrouds with live Channels 1, 2, 3
		_mount_console_crts(inst)

		# Swivel operator chair behind desk + warm sodium task light + floor phone prop on Desk 0
		var back_dir: Vector3 = -dir_v.normalized()
		_spawn_shared_prop(cons_root, "ConsoleChair_%d" % idx, PATH_CHAIR_GLB, cpos + back_dir * 0.96, Vector3(0.0, rad_to_deg(inst.rotation.y) + (14.0 if idx % 2 == 0 else -12.0), 0.0))

		var task_spot: SpotLight3D = SpotLight3D.new()
		task_spot.name = "ConsoleTaskSodium_%d" % idx
		task_spot.position = cpos + Vector3(0.0, 2.75, 0.0) - dir_v.normalized() * 0.35
		task_spot.look_at_from_position(task_spot.position, cpos + Vector3(0.0, 0.95, 0.0), Vector3.UP)
		task_spot.light_color = Color("#ff9b38")
		task_spot.light_energy = 14.5
		task_spot.spot_range = 4.8
		task_spot.spot_angle = 38.0
		task_spot.spot_attenuation = 1.75
		task_spot.light_volumetric_fog_energy = 0.55
		task_spot.shadow_enabled = false
		add_child(task_spot)
		_facility_lights.append({"light": task_spot, "base": 14.5})


func _mount_console_crts(parent_desk: Node3D) -> void:
	# Matches build_crt_terminal_cluster exact shroud transforms
	var specs: Array[Dictionary] = [
		{"name": "CenterScreen", "pos": Vector3(0.0, 1.48, -0.02), "yaw": 0.0, "w": 0.46, "h": 0.30, "ch": 1},
		{"name": "LeftScreen", "pos": Vector3(-0.54, 1.46, 0.08), "yaw": 24.0, "w": 0.36, "h": 0.26, "ch": 2},
		{"name": "RightScreen", "pos": Vector3(0.54, 1.46, 0.08), "yaw": -24.0, "w": 0.36, "h": 0.26, "ch": 3},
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
		mi.position = Vector3(0.0, 0.0, 0.008)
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

	var chiller_specs: Array[Dictionary] = [
		{"pos": Vector3(-2.35, FLOOR_Y, -45.25), "rot_y": -90.0},
		{"pos": Vector3(-2.35, FLOOR_Y, -34.75), "rot_y": -90.0},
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
		_add_box_proxy("CryoChillerProxy_%d" % ci, Vector3(1.84, 2.42, 1.12), pos + Vector3(0.0, 1.21, 0.0), Vector3(0.0, ry, 0.0))

		var cryo_fill: OmniLight3D = OmniLight3D.new()
		cryo_fill.name = "CryoChillerFill_%d" % ci
		cryo_fill.position = pos + Vector3(-1.35, 2.25, 0.0)
		cryo_fill.light_color = Color("#6cc4ec")
		cryo_fill.light_energy = 6.8
		cryo_fill.omni_range = 5.6
		cryo_fill.omni_attenuation = 1.45
		cryo_fill.light_volumetric_fog_energy = 0.65
		cryo_fill.shadow_enabled = false
		cryo_root.add_child(cryo_fill)
		_facility_lights.append({"light": cryo_fill, "base": 6.8})

		# Connect insulated overhead coolant pipe from chiller top flange toward the Core plenum
		var pipe_start: Vector3 = pos + Vector3(0.0, 2.40, 0.0)
		var pipe_end: Vector3 = CORE_CENTER + Vector3(0.0, 4.45, 0.0)
		var mid: Vector3 = (pipe_start + pipe_end) * 0.5 + Vector3(0.0, 1.05, 0.0)
		_add_catenary_cable(cryo_root, "CryoCoolantLink_%d" % ci, pipe_start, pipe_end, -0.35, 0.068, _mat_olive if ci == 1 else _mat_alarm_red)
		var _unused_mid: Vector3 = mid


func _build_techno_nest_canopy() -> void:
	var nest: Node3D = Node3D.new()
	nest.name = "TechnoNestCanopyAndRigs"
	add_child(nest)

	var slots: Dictionary = _build_server_slot_map()

	# 1. 6 Overhead Cable-Nest Ladder Arches weaving across Y = 20.38m ceiling
	var arch_scene: PackedScene = load(PATH_CABLE_ARCH_GLB) as PackedScene
	if arch_scene != null:
		var arch_configs: Array[Dictionary] = [
			{"pos": Vector3(-11.80, FLOOR_Y + HALL_HEIGHT, -40.00), "rot_y": 90.0},
			{"pos": Vector3(-5.40, FLOOR_Y + HALL_HEIGHT, -40.00), "rot_y": 90.0},
			{"pos": Vector3(-8.60, FLOOR_Y + HALL_HEIGHT, -43.20), "rot_y": 0.0},
			{"pos": Vector3(-8.60, FLOOR_Y + HALL_HEIGHT, -36.80), "rot_y": 0.0},
			{"pos": Vector3(-11.20, FLOOR_Y + HALL_HEIGHT, -43.10), "rot_y": 45.0},
			{"pos": Vector3(-11.20, FLOOR_Y + HALL_HEIGHT, -36.90), "rot_y": -45.0},
		]
		for ai: int in range(arch_configs.size()):
			var ac: Dictionary = arch_configs[ai]
			var inst: Node3D = arch_scene.instantiate() as Node3D
			inst.name = "CableNestArch_%d" % ai
			inst.position = ac["pos"] as Vector3
			inst.rotation_degrees = Vector3(0.0, float(ac["rot_y"]), 0.0)
			nest.add_child(inst)
			_apply_cad_material_slots(inst, slots)

	# 2. 4 Ceiling-Hung 3-Screen CRT Monitor Gimbals orbiting the Core Crown (live SubViewports!)
	var rig_scene: PackedScene = load(PATH_SUSP_RIG_GLB) as PackedScene
	if rig_scene != null:
		var rig_positions: Array[Vector3] = [
			Vector3(-5.65, FLOOR_Y + HALL_HEIGHT, -42.65),
			Vector3(-5.65, FLOOR_Y + HALL_HEIGHT, -37.35),
			Vector3(-11.55, FLOOR_Y + HALL_HEIGHT, -42.65),
			Vector3(-11.55, FLOOR_Y + HALL_HEIGHT, -37.35),
		]
		for rgi: int in range(rig_positions.size()):
			var rpos: Vector3 = rig_positions[rgi]
			var rinst: Node3D = rig_scene.instantiate() as Node3D
			rinst.name = "SuspendedMonitorRig_%d" % rgi
			rinst.position = rpos
			var dir_c: Vector3 = CORE_CENTER - rpos
			dir_c.y = 0.0
			# Aim toward Core & slightly outward toward perimeter aisles so operator sees live CRTs from both sides
			rinst.rotation.y = atan2(-dir_c.x, -dir_c.z)
			nest.add_child(rinst)
			_apply_cad_material_slots(rinst, slots)
			_mount_suspended_rig_crts(rinst)

	# 3. 16 Swept Umbilical Catenary Cable Bundles bridging Core Crown -> Racks, Walls & Ceiling!
	var st_cables: SurfaceTool = SurfaceTool.new()
	st_cables.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_copper: SurfaceTool = SurfaceTool.new()
	st_copper.begin(Mesh.PRIMITIVE_TRIANGLES)

	for ci: int in range(16):
		var ang: float = TAU * float(ci) / 16.0
		var r_end: float = 5.05 if ci % 2 == 0 else 6.15
		var p_start: Vector3 = CORE_CENTER + Vector3(sin(ang) * 1.15, 4.35, cos(ang) * 1.15)
		var y_end: float = FLOOR_Y + (2.82 if ci % 2 == 0 else 4.95)
		var p_end: Vector3 = CORE_CENTER + Vector3(sin(ang) * r_end, y_end - FLOOR_Y, cos(ang) * r_end)
		var sag_m: float = 0.72 + float(ci % 3) * 0.24
		var rad_m: float = 0.036 if ci % 2 == 0 else 0.024
		var target_st: SurfaceTool = st_copper if ci % 5 == 2 else st_cables
		_append_catenary_to_st(target_st, p_start, p_end, sag_m, rad_m)

	# Plus direct overhead umbilical trunks bridging every EC-5017 Rack top flange cleanly into the Core Crown!
	for rki: int in range(_rack_cable_tops.size()):
		var r_top: Vector3 = _rack_cable_tops[rki]
		var to_c: Vector3 = CORE_CENTER - r_top
		to_c.y = 0.0
		var c_dir: Vector3 = to_c.normalized()
		var c_end: Vector3 = CORE_CENTER - c_dir * 1.18 + Vector3(0.0, 4.18, 0.0)
		_append_catenary_to_st(st_cables if rki % 3 != 1 else st_copper, r_top, c_end, 0.24, 0.032)

	# Plus 6 thick floor-sweeping umbilical snakes looping from Core plinth out across floor corners
	for fi: int in range(6):
		var fang: float = deg_to_rad(35.0 + float(fi) * 60.0)
		var f_start: Vector3 = CORE_CENTER + Vector3(sin(fang) * 1.55, 0.22, cos(fang) * 1.55)
		var f_end: Vector3 = CORE_CENTER + Vector3(sin(fang) * 4.55, 0.05, cos(fang) * 4.55)
		_append_catenary_to_st(st_cables, f_start, f_end, 0.14, 0.040)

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


func _mount_suspended_rig_crts(rig_inst: Node3D) -> void:
	# Matches build_suspended_monitor_rig exact arm_piv + crt_piv geometry
	var arm_specs: Array[Dictionary] = [
		{"yaw": -28.0, "x": -0.56, "z": 0.06, "ch": 2},
		{"yaw": 0.0, "x": 0.0, "z": 0.14, "ch": 1},
		{"yaw": 28.0, "x": 0.56, "z": 0.06, "ch": 3},
	]
	for i: int in range(arm_specs.size()):
		var sp: Dictionary = arm_specs[i]
		var arm_node: Node3D = Node3D.new()
		arm_node.name = "SuspCRTArm_%d" % i
		arm_node.position = Vector3(0.0, -1.18, 0.0)
		arm_node.rotation_degrees = Vector3(0.0, float(sp["yaw"]), 0.0)
		rig_inst.add_child(arm_node)

		var crt_node: Node3D = Node3D.new()
		crt_node.name = "SuspCRTNode_%d" % i
		crt_node.position = Vector3(float(sp["x"]), -0.36, float(sp["z"]))
		crt_node.rotation_degrees = Vector3(16.0, 0.0, 0.0)
		arm_node.add_child(crt_node)

		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(0.48, 0.32)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "SuspCRTScreenQuad_%d" % i
		mi.mesh = qm
		mi.position = Vector3(0.0, 0.0, 0.008)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ch_i: int = int(sp["ch"])
		if ch_i < _crt_materials.size():
			mi.material_override = _crt_materials[ch_i]
		crt_node.add_child(mi)


func _build_lighting_and_probe() -> void:
	var lroot: Node3D = Node3D.new()
	lroot.name = "ServerRoomLightingAndProbe"
	add_child(lroot)

	# 1. Dedicated ReflectionProbe bounding Vestibule + Cathedral Mainframe Room (tight chiaroscuro floor)
	var probe: ReflectionProbe = ReflectionProbe.new()
	probe.name = "ServerRoomReflectionProbe"
	probe.position = Vector3(-6.70, FLOOR_Y + 2.75, -40.00)
	probe.size = Vector3(19.0, 6.2, 15.0)
	probe.interior = true
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.intensity = 1.00
	probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	probe.ambient_color = Color("#07130d")
	probe.ambient_color_energy = 0.13
	lroot.add_child(probe)

	# 2. Primary Hero Cold Mercury Ceiling Key SpotLight3D (only 1 shadow-caster for 4K perf!)
	var core_key: SpotLight3D = SpotLight3D.new()
	core_key.name = "CoreCathedralMercuryKey"
	core_key.position = CORE_CENTER + Vector3(1.60, 5.15, 0.0)
	core_key.look_at_from_position(core_key.position, CORE_CENTER + Vector3(0.0, 1.40, 0.0), Vector3.UP)
	core_key.light_color = Color("#7cb8d6")
	core_key.light_energy = 28.0
	core_key.spot_range = 14.0
	core_key.spot_angle = 54.0
	core_key.spot_attenuation = 1.35
	core_key.light_volumetric_fog_energy = 1.05
	core_key.shadow_enabled = true
	core_key.distance_fade_enabled = false
	lroot.add_child(core_key)
	_facility_lights.append({"light": core_key, "base": 28.0})

	# 2b. Living Mainframe Emerald Breathing Heart (exempt from facility brownouts!)
	var core_pulse: OmniLight3D = OmniLight3D.new()
	core_pulse.name = "CoreEmeraldPulseOmni"
	core_pulse.position = CORE_CENTER + Vector3(0.0, 2.35, 0.0)
	core_pulse.light_color = Color("#33ff66")
	core_pulse.light_energy = _core_pulse_base_energy
	core_pulse.omni_range = 7.6
	core_pulse.omni_attenuation = 1.50
	core_pulse.light_volumetric_fog_energy = 0.85
	core_pulse.shadow_enabled = false
	lroot.add_child(core_pulse)
	_core_pulse_omni = core_pulse

	# 3. Vestibule Overhead Cage Fixture Illumination (tight warm contrast before cathedral reveal)
	var vest_light: OmniLight3D = OmniLight3D.new()
	vest_light.name = "VestibuleLight"
	vest_light.position = Vector3(0.30, FLOOR_Y + 3.00, PORTAL_Z_CENTER)
	vest_light.light_color = Color("#e8b670")
	vest_light.light_energy = 4.4
	vest_light.omni_range = 6.6
	vest_light.omni_attenuation = 1.50
	vest_light.light_volumetric_fog_energy = 0.10
	vest_light.shadow_enabled = false
	lroot.add_child(vest_light)
	_facility_lights.append({"light": vest_light, "base": 4.4})

	# 4. Dialed-Back Perimeter Mercury-Teal Fills for dramatic Tape Rack & Cable Arch silhouettes
	var corner_fills: Array[Vector3] = [
		Vector3(-13.40, FLOOR_Y + 3.80, -44.80),
		Vector3(-13.40, FLOOR_Y + 3.80, -35.20),
		Vector3(-3.80, FLOOR_Y + 4.10, -44.20),
		Vector3(-3.80, FLOOR_Y + 4.10, -35.80),
	]
	for fi: int in range(corner_fills.size()):
		var fill: OmniLight3D = OmniLight3D.new()
		fill.name = "CathedralMercuryFill_%d" % fi
		fill.position = corner_fills[fi]
		fill.light_color = Color("#74a8cc") if fi < 2 else Color("#6ebca0")
		fill.light_energy = 2.8
		fill.omni_range = 8.4
		fill.omni_attenuation = 1.55
		fill.light_volumetric_fog_energy = 0.0
		fill.shadow_enabled = false
		lroot.add_child(fill)
		_facility_lights.append({"light": fill, "base": 2.8})
		if fi == 3:
			_flicker_light = fill
			_flicker_base_energy = 2.8

	# 5. Architectural Ceiling Caged LSP Fluorescent Lamps + Bulkhead Warning Lamps
	for lx: float in [-11.80, -5.40]:
		for lz: float in [-43.60, -36.40]:
			_spawn_shared_prop(lroot, "CathedralLSP_%d_%d" % [int(-lx * 10.0), int(-lz * 10.0)], PATH_LSP_LAMP_GLB, Vector3(lx, FLOOR_Y + HALL_HEIGHT - 0.02, lz), Vector3(0.0, 90.0, 0.0))

	# Twin Crimson Bulkhead Beacons flanking Core Archway Header + surgical crimson rim Omni
	var red_bulb_mat: StandardMaterial3D = _make_std_mat("ArchBeaconRed", Color("#a81c18"), 0.1, 0.15)
	red_bulb_mat.emission_enabled = true
	red_bulb_mat.emission = Color("#ff2a2a")
	red_bulb_mat.emission_energy_multiplier = 2.6
	for bz: float in [-41.35, -38.65]:
		_spawn_cage_lamp(lroot, "ArchWarningBeacon_%d" % int(-bz * 10.0), Vector3(HALL_X_MAX + 0.14, FLOOR_Y + 3.06, bz), Vector3(0.0, 90.0, 0.0), Vector3(0.95, 0.95, 0.95), red_bulb_mat)

	var arch_red: OmniLight3D = OmniLight3D.new()
	arch_red.name = "ArchClearanceCrimsonOmni"
	arch_red.position = Vector3(HALL_X_MAX - 0.18, FLOOR_Y + 3.04, PORTAL_Z_CENTER)
	arch_red.light_color = Color("#ff2a2a")
	arch_red.light_energy = 2.4
	arch_red.omni_range = 3.8
	arch_red.omni_attenuation = 1.65
	arch_red.light_volumetric_fog_energy = 0.45
	arch_red.shadow_enabled = false
	lroot.add_child(arch_red)
	_arch_crimson_omni = arch_red


func _build_volumetrics_and_dust() -> void:
	var vroot: Node3D = Node3D.new()
	vroot.name = "ServerRoomVolumetricsAndDust"
	add_child(vroot)

	# 1. Three Localized Forward+ FogVolume Ellipsoids (Core Emerald Haze + Dual Cold Cryo-Chiller Mists)
	var fog_specs: Array[Dictionary] = [
		{
			"name": "MainframeCoreEmeraldHaze",
			"pos": CORE_CENTER + Vector3(0.0, 2.35, 0.0),
			"size": Vector3(6.80, 4.60, 6.80),
			"col": Color("#3ee07e"),
			"dens": 0.018,
			"drift1": Vector3(0.008, 0.012, -0.006),
			"drift2": Vector3(-0.010, 0.018, 0.008),
		},
		{
			"name": "CryoChillerMist_N",
			"pos": Vector3(-3.35, FLOOR_Y + 0.85, -44.85),
			"size": Vector3(3.80, 1.85, 3.80),
			"col": Color("#80c6e8"),
			"dens": 0.028,
			"drift1": Vector3(-0.014, -0.006, 0.008),
			"drift2": Vector3(0.009, -0.010, -0.006),
		},
		{
			"name": "CryoChillerMist_S",
			"pos": Vector3(-3.35, FLOOR_Y + 0.85, -35.15),
			"size": Vector3(3.80, 1.85, 3.80),
			"col": Color("#80c6e8"),
			"dens": 0.028,
			"drift1": Vector3(-0.014, -0.006, -0.008),
			"drift2": Vector3(0.009, -0.010, 0.006),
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

	# 2. Ultra-Lean Ionized Emerald & Cryogenic Vapor Dust Motes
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
				"pos": CORE_CENTER + Vector3(0.0, 2.50, 0.0),
				"ext": Vector3(2.90, 1.65, 2.90),
				"cnt": 42,
				"col": Color("#5cff99"),
				"grav": Vector3(0.0, 0.018, 0.0),
				"smin": 0.017,
				"smax": 0.036,
			},
			{
				"name": "CryoChillerVaporMotes",
				"pos": Vector3(-3.45, FLOOR_Y + 1.05, -40.00),
				"ext": Vector3(1.45, 0.85, 5.40),
				"cnt": 28,
				"col": Color("#98d8f8"),
				"grav": Vector3(-0.012, -0.014, 0.0),
				"smin": 0.016,
				"smax": 0.034,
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

	# 1. Cold Cryo-Condensation Damp Rings under both Cryo-Chiller Units
	_spawn_decal(droot, "CryoCondensationRing_N", Vector3(-2.55, FLOOR_Y + 0.04, -45.25), Vector3(2.90, 0.22, 2.70), Vector3.ZERO, cryo_ring_tex, 0.72)
	_spawn_decal(droot, "CryoCondensationRing_S", Vector3(-2.55, FLOOR_Y + 0.04, -34.75), Vector3(2.90, 0.22, 2.70), Vector3.ZERO, cryo_ring_tex, 0.72)

	# 2. Oil & Grime Seepage Strips flanking the Subfloor Cable Grate Trenches
	_spawn_decal(droot, "TrenchSeepage_Entry", Vector3(-5.20, FLOOR_Y + 0.04, -40.00), Vector3(4.20, 0.20, 1.35), Vector3.ZERO, grime_tex, 0.62)
	_spawn_decal(droot, "TrenchSeepage_West", Vector3(-12.20, FLOOR_Y + 0.04, -40.00), Vector3(4.80, 0.20, 1.35), Vector3.ZERO, grime_tex, 0.62)
	_spawn_decal(droot, "TrenchSeepage_North", Vector3(-8.60, FLOOR_Y + 0.04, -43.60), Vector3(1.35, 0.20, 4.60), Vector3.ZERO, grime_tex, 0.58)
	_spawn_decal(droot, "TrenchSeepage_South", Vector3(-8.60, FLOOR_Y + 0.04, -36.40), Vector3(1.35, 0.20, 4.60), Vector3.ZERO, grime_tex, 0.58)

	# 3. Operator Chair Caster Scuff Marks behind the 3 Diagnostic Consoles
	var chair_spots: Array[Vector3] = [
		Vector3(-3.95, FLOOR_Y + 0.04, -43.05),
		Vector3(-3.95, FLOOR_Y + 0.04, -36.95),
		Vector3(-12.95, FLOOR_Y + 0.04, -36.65),
	]
	for ci: int in range(chair_spots.size()):
		_spawn_decal(droot, "ConsoleChairScuff_%d" % ci, chair_spots[ci], Vector3(1.28, 0.22, 1.28), Vector3.ZERO, scuff_tex, 0.70)

	# 4. Damp Capillary Floor-Wall Tide Lines around Hall & Vestibule
	var wall_tides: Array[Dictionary] = [
		{"name": "WallTide_N", "pos": Vector3(-8.60, FLOOR_Y + 0.14, HALL_Z_MIN + 0.02), "sz": Vector3(13.2, 0.28, 0.30), "rot": Vector3(90.0, 0.0, 0.0)},
		{"name": "WallTide_S", "pos": Vector3(-8.60, FLOOR_Y + 0.14, HALL_Z_MAX - 0.02), "sz": Vector3(13.2, 0.28, 0.30), "rot": Vector3(90.0, 180.0, 0.0)},
		{"name": "WallTide_W", "pos": Vector3(HALL_X_MIN + 0.02, FLOOR_Y + 0.14, -40.00), "sz": Vector3(13.2, 0.28, 0.30), "rot": Vector3(90.0, 90.0, 0.0)},
		{"name": "WallTide_EN", "pos": Vector3(HALL_X_MAX - 0.18, FLOOR_Y + 0.14, -44.20), "sz": Vector3(5.0, 0.28, 0.30), "rot": Vector3(90.0, -90.0, 0.0)},
		{"name": "WallTide_ES", "pos": Vector3(HALL_X_MAX - 0.18, FLOOR_Y + 0.14, -35.80), "sz": Vector3(5.0, 0.28, 0.30), "rot": Vector3(90.0, -90.0, 0.0)},
		{"name": "WallTide_VestN", "pos": Vector3(0.30, FLOOR_Y + 0.14, VEST_Z_MIN + 0.02), "sz": Vector3(3.6, 0.28, 0.30), "rot": Vector3(90.0, 0.0, 0.0)},
		{"name": "WallTide_VestS", "pos": Vector3(-0.52, FLOOR_Y + 0.14, VEST_Z_MAX - 0.02), "sz": Vector3(2.0, 0.28, 0.30), "rot": Vector3(90.0, 180.0, 0.0)},
	]
	for wt: Dictionary in wall_tides:
		_spawn_decal(droot, str(wt["name"]), wt["pos"] as Vector3, wt["sz"] as Vector3, wt["rot"] as Vector3, tide_tex, 0.74)

	# 5. Weathered Soviet Floor Bay Stencils readable walking West from the Elevator
	_spawn_decal(droot, "FloorStencil_Access3", Vector3(-0.15, FLOOR_Y + 0.04, -40.00), Vector3(1.85, 0.22, 0.62), Vector3(0.0, 90.0, 0.0), st_access_tex, 0.82)
	_spawn_decal(droot, "FloorStencil_Komrad84", Vector3(-4.35, FLOOR_Y + 0.04, -40.00), Vector3(2.85, 0.22, 0.64), Vector3(0.0, 90.0, 0.0), st_komrad_tex, 0.82)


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
	d.distance_fade_begin = 18.0
	d.distance_fade_length = 6.0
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
		{"name": "MainframeCoreDrone", "path": PATH_AUDIO_DRONE, "pos": CORE_CENTER + Vector3(0.0, 2.2, 0.0), "db": -14.0, "dist": 16.0, "pitch": 1.18},
		{"name": "ServerRackHum", "path": PATH_AUDIO_HUM, "pos": Vector3(-5.0, FLOOR_Y + 1.8, -40.0), "db": -18.0, "dist": 12.0, "pitch": 1.04},
		{"name": "CryoChillerHiss_N", "path": PATH_AUDIO_CRYO_HISS, "pos": Vector3(-2.60, FLOOR_Y + 1.40, -45.25), "db": -23.0, "dist": 8.5, "pitch": 0.72},
		{"name": "CryoChillerHiss_S", "path": PATH_AUDIO_CRYO_HISS, "pos": Vector3(-2.60, FLOOR_Y + 1.40, -34.75), "db": -23.0, "dist": 8.5, "pitch": 0.68},
		{"name": "ServerCathedralRoomTone", "path": PATH_AUDIO_ROOM_TONE, "pos": CORE_CENTER + Vector3(0.0, 3.60, 0.0), "db": -19.0, "dist": 18.0, "pitch": 0.88},
		{"name": "TapeDriveBankWhine", "path": PATH_AUDIO_TAPE_WHINE, "pos": Vector3(-12.20, FLOOR_Y + 1.80, -40.00), "db": -26.0, "dist": 10.5, "pitch": 1.42},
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
		"core_phosphor": _mat_core_phosphor,
		"led_green": _mat_led_green,
		"led_amber": _mat_led_amber,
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
		"leather": _mat_bakelite,
		"glass": _mat_glass,
		"diffuser": _mat_lamp_bulb,
		"phosphor": _mat_led_green,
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

	_add_box(root, "BackingPlate", Vector3(pw, ph, 0.012), Vector3.ZERO, _mat_plaque)

	var t_lbl: Label3D = Label3D.new()
	t_lbl.name = "PlaqueTitle"
	t_lbl.text = title_txt
	t_lbl.font = _get_eng_font() if use_kremlin else _get_cyr_font()
	t_lbl.font_size = 24 if is_small else 32
	t_lbl.pixel_size = clampf(ph * 0.011, 0.0005, 0.0018)
	t_lbl.modulate = title_col
	t_lbl.outline_size = 0
	t_lbl.position = Vector3(0.0, ph * 0.16 if not sub_txt.is_empty() else 0.0, 0.008)
	root.add_child(t_lbl)

	if not sub_txt.is_empty():
		var s_lbl: Label3D = Label3D.new()
		s_lbl.name = "PlaqueSub"
		s_lbl.text = sub_txt
		s_lbl.font = _get_cyr_font()
		s_lbl.font_size = 18 if is_small else 24
		s_lbl.pixel_size = clampf(ph * 0.008, 0.0004, 0.0013)
		s_lbl.modulate = Color("#e6dec3")
		s_lbl.outline_size = 0
		s_lbl.position = Vector3(0.0, -ph * 0.22, 0.008)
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
	var _channel: int = 0
	var _sim_t: float = 0.0

	func _init(f: Font = null, ch: int = 0) -> void:
		_font = f
		_channel = ch
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_sim_time(t: float) -> void:
		_sim_t = t
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var bg: Color = Color("#05120a") if _channel != 2 else Color("#140d04")
		var fg: Color = Color("#33ff66") if _channel != 2 else Color("#ffb000")
		var dim: Color = Color(fg.r * 0.42, fg.g * 0.42, fg.b * 0.42, 1.0)
		var warn: Color = Color("#ff2a2a")

		draw_rect(Rect2(0.0, 0.0, w, h), bg, true)
		# Crisp 1984 phosphor scanlines
		var y_sc: float = 0.0
		while y_sc < h:
			draw_line(Vector2(0.0, y_sc), Vector2(w, y_sc), Color(0.0, 0.0, 0.0, 0.28), 1.0)
			y_sc += 4.0

		draw_rect(Rect2(6.0, 6.0, w - 12.0, h - 12.0), dim, false, 2.0)

		var f: Font = _font if _font != null else ThemeDB.fallback_font
		var pulse_i: int = int(floor(_sim_t * 3.0))

		if _channel == 0:
			# Hero K.O.M.R.A.D.-84 Central Neural Eye & Ideological Status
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
			draw_string(f, Vector2(14.0, 30.0), "EC-5017 MEMORY MATRIX  //  BANK A-H", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, fg)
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
