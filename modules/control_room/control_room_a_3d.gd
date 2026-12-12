@tool
class_name ControlRoomA3D
extends Node3D

## Floor 2 Control Room A ("БЩУ-4", Y = +10.00 m) off Sector84Elevator3D.
## Features:
##   - Security Entry Vestibule (X = -1.60..+2.20, Z = -42.50..-37.50) aligned to Floor 2 portal
##   - Monumental 8-Monitor Live 3D CCTV Surveillance Wall (North Wall Z = -46.15) streaming
##     real Sector 84 Camera3D feeds of Turbine Hall, Reactor Hall, Corridors, Elevator & Workshop
##   - Curved 3-Console RBMK-1000 Control Arc w/ interactive pointer-dragged spaker levers,
##     [SHIFT] clutch, rotary coolant valve wheel, hinged AZ-5 cover & scram mushroom
##   - 3 Monumental West Wall Mimic Boards (Core Channel Mosaic, K-500 Steam Bus, 6kV Power Rails)
##   - 100% Static GDScript, analytical Jolt proxies (trimesh=0), dynamic GameState.facility_mw lighting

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

const HALL_X_MIN: float = -14.80
const HALL_X_MAX: float = -1.60
const HALL_Z_MIN: float = -46.80
const HALL_Z_MAX: float = -33.20
const HALL_HEIGHT: float = 4.20

const INTERACT_LAYER_MASK: int = 1 << 1  # Layer 2 = ReactorControls
const RAY_DIST_M: float = 8.0

const PATH_CCTV_BAY_GLB: String = "res://assets/models/control_room/bshu_cctv_monitor_bay.glb"
const PATH_REACTOR_DESK_GLB: String = "res://assets/models/control_room/bshu_reactor_control_desk.glb"
const PATH_AUX_CONSOLE_GLB: String = "res://assets/models/control_room/bshu_aux_instrument_console.glb"
const PATH_MIMIC_PANEL_GLB: String = "res://assets/models/control_room/bshu_mimic_panel_section.glb"
const PATH_CHART_CABINET_GLB: String = "res://assets/models/control_room/bshu_chart_recorder_cabinet.glb"
const PATH_LAMP_BAFFLE_GLB: String = "res://assets/models/control_room/bshu_overhead_lamp_baffle.glb"
const PATH_ARCHWAY_FRAME_GLB: String = "res://assets/models/control_room/bshu_armored_archway_frame.glb"
const PATH_OVERHEAD_TRAY_GLB: String = "res://assets/models/control_room/bshu_overhead_cable_tray.glb"
const PATH_FLOOR_DUCT_GLB: String = "res://assets/models/control_room/bshu_floor_cable_duct_plate.glb"
const PATH_SUPERVISOR_DESK_GLB: String = "res://assets/models/control_room/bshu_shift_supervisor_station.glb"
const PATH_CCTV_SHADER: String = "res://modules/control_room/cctv_crt_monitor.gdshader"

const PATH_CHAIR_GLB: String = "res://assets/models/reactor_hall/soviet_operator_swivel_chair.glb"
const PATH_CLOCK_GLB: String = "res://assets/models/shared/soviet_analog_wall_clock.glb"
const PATH_LSP_LAMP_GLB: String = "res://assets/models/shared/soviet_lsp_fluorescent_lamp.glb"
const PATH_CAGE_LAMP_GLB: String = "res://assets/models/shared/soviet_bulkhead_cage_lamp.glb"
const PATH_DP6_CABINET_GLB: String = "res://assets/models/shared/soviet_dp6_dosimeter_cabinet.glb"
const PATH_TASH_PHONE_GLB: String = "res://assets/models/shared/soviet_tash1319_wall_phone.glb"
const PATH_APTECHKA_GLB: String = "res://assets/models/shared/soviet_first_aid_aptechka.glb"
const PATH_MAINT_BOARD_GLB: String = "res://assets/models/shared/soviet_maintenance_schedule_board.glb"
const PATH_FIRE_STATION_GLB: String = "res://assets/models/shared/soviet_fire_station_kit.glb"
const PATH_SHO4_BREAKER_GLB: String = "res://assets/models/shared/soviet_breaker_cabinet_sho4.glb"

const PATH_CORR_FLOOR_MAT: String = "res://modules/turbine_hall/materials/corridor_floor_wet.tres"
const PATH_CORR_UPPER_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_upper.tres"
const PATH_CORR_CEIL_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_ceiling.tres"
const PATH_CORR_RIB_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_rib.tres"
const PATH_CORR_DADO_MAT: String = "res://modules/turbine_hall/materials/corridor_dado_green.tres"
const PATH_CORR_STRIPE_MAT: String = "res://modules/turbine_hall/materials/corridor_stripe_ochre.tres"
const PATH_CAST_IRON_MAT: String = "res://modules/turbine_hall/materials/doorframe_cast_iron.tres"
const PATH_STEEL_TRIM_MAT: String = "res://modules/turbine_hall/materials/doorframe_gunmetal_trim.tres"
const PATH_OLIVE_MAT: String = "res://modules/turbine_hall/materials/blast_door_armor_olive.tres"
const PATH_BAKELITE_MAT: String = "res://modules/turbine_hall/materials/industrial_bakelite.tres"
const PATH_BRASS_MAT: String = "res://modules/turbine_hall/materials/industrial_brass_aged.tres"
const PATH_STAINLESS_MAT: String = "res://modules/turbine_hall/materials/industrial_stainless_brushed.tres"
const PATH_PLAQUE_MAT: String = "res://modules/turbine_hall/materials/industrial_enamel_plaque.tres"
const PATH_CHEVRON_MAT: String = "res://modules/turbine_hall/materials/door_hazard_chevron.tres"
const PATH_GLASS_MAT: String = "res://modules/turbine_hall/materials/door_armored_glass.tres"

const PATH_TIRED_ENAMEL_SHADER: String = "res://modules/control_room/bshu_tired_enamel.gdshader"
const PATH_CONTROL_FLOOR_SHADER: String = "res://modules/control_room/bshu_control_floor.gdshader"

const PATH_METAL_PLATE_DIFF: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_diff_2k.png"
const PATH_METAL_PLATE_NOR: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_nor_gl_2k.png"
const PATH_METAL_PLATE_ARM: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_arm_2k.png"
const PATH_METAL_PLATE02_DIFF: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_diff_2k.png"
const PATH_METAL_PLATE02_NOR: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_nor_gl_2k.png"
const PATH_METAL_PLATE02_ARM: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_arm_2k.png"
const PATH_PAINTED_CONC_DIFF: String = "res://assets/materials/polyhaven/painted_concrete/painted_concrete_diff_2k.png"
const PATH_PAINTED_CONC_NOR: String = "res://assets/materials/polyhaven/painted_concrete/painted_concrete_nor_gl_2k.png"
const PATH_PAINTED_CONC_ARM: String = "res://assets/materials/polyhaven/painted_concrete/painted_concrete_arm_2k.png"
const PATH_PLASTER_DIFF: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_diff_2k.png"
const PATH_PLASTER_NOR: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_nor_gl_2k.png"
const PATH_PLASTER_ARM: String = "res://assets/materials/polyhaven/plastered_wall_04/plastered_wall_04_arm_2k.png"
const PATH_PRECAST_DIFF: String = "res://assets/materials/polyhaven/concrete_wall_007/concrete_wall_007_diff_2k.png"
const PATH_PRECAST_NOR: String = "res://assets/materials/polyhaven/concrete_wall_007/concrete_wall_007_nor_gl_2k.png"
const PATH_PRECAST_ARM: String = "res://assets/materials/polyhaven/concrete_wall_007/concrete_wall_007_arm_2k.png"

const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_DUST_MOTE_SHADER: String = "res://modules/turbine_hall/shaders/dust_mote_soft.gdshader"
const PATH_AUDIO_HUM: String = "res://assets/audio/reactor/server_rack_hum_loop.wav"
const PATH_AUDIO_RELAY: String = "res://assets/audio/reactor/mainframe_drone_loop.wav"
const PATH_AUDIO_BALLAST: String = "res://assets/audio/reactor_hall/corridor_fluorescent_hum_50hz_loop.wav"
const PATH_AUDIO_SUBFLOOR: String = "res://assets/audio/turbine_hall/k500_turbine_roar_50hz_loop.wav"
const PATH_AUDIO_GEIGER: String = "res://assets/audio/reactor_hall/dosimeter_geiger_idle_loop.wav"

var _mat_floor: Material
var _mat_wall: Material
var _mat_ceiling: Material
var _mat_rib: Material
var _mat_dado: Material
var _mat_stripe: Material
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
var _mat_led_green: StandardMaterial3D
var _mat_led_amber: StandardMaterial3D
var _mat_led_red: StandardMaterial3D
var _mat_lamp_bulb: StandardMaterial3D
var _mat_plaque_pad: StandardMaterial3D
var _mat_clear_bay_glass: StandardMaterial3D

var _eng_font: Font
var _cyr_font: SystemFont

var _cctv_entries: Array[Dictionary] = []
var _cctv_materials: Array[ShaderMaterial] = []
var _cctv_shader: Shader
var _cctv_prime_idx: int = 0
var _cctv_rr_idx: int = 0
var _cctv_rr_acc: float = 0.0
var _cctv_osd_acc: float = 0.0
var _facility_scene_root: Node = null

var _crt_entries: Array[Dictionary] = []
var _crt_materials: Array[StandardMaterial3D] = []
var _crt_redraw_acc: float = 0.0

var _owned_materials: Array[Material] = []
var _owned_enamel_mats: Array[ShaderMaterial] = []
var _owned_textures: Array[Texture2D] = []
var _owned_fog_mats: Array[ShaderMaterial] = []
var _vfx_emitters: Array[GPUParticles3D] = []
var _all_decals: Array[Decal] = []
var _decal_textures: Array[Texture2D] = []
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

# Interactive Console State (Layer 2 Physical Raycast Controls)
var _interact_colliders: Dictionary = {}  # StaticBody3D -> Dictionary spec
var _shift_pivot: Node3D
var _lever_pivots: Array[Node3D] = []
var _coolant_wheel_pivot: Node3D
var _az5_cover_pivot: Node3D
var _az5_button_pivot: Node3D
var _az5_cover_open: bool = false
var _shift_engaged: bool = false
var _lever_norms: Array[float] = [0.40, 0.30, 0.30]
var _coolant_angle_deg: float = 0.0
var _active_drag_id: String = ""
var _drag_start_y: float = 0.0
var _drag_start_val: float = 0.0
var _active_tweens: Array[Tween] = []


func _ready() -> void:
	_rebuild_control_room()


func _exit_tree() -> void:
	for tw: Tween in _active_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_active_tweens.clear()

	for ap: AudioStreamPlayer3D in _audio_players:
		if is_instance_valid(ap):
			ap.stop()
			ap.stream = null
	_audio_players.clear()

	for sm: ShaderMaterial in _cctv_materials:
		if sm != null:
			sm.set_shader_parameter("cctv_tex", null)
	_cctv_materials.clear()
	_cctv_entries.clear()

	for dm: StandardMaterial3D in _crt_materials:
		if dm != null:
			dm.albedo_texture = null
			dm.emission_texture = null
	_crt_materials.clear()
	_crt_entries.clear()

	_interact_colliders.clear()
	_lever_pivots.clear()
	_shift_pivot = null
	_coolant_wheel_pivot = null
	_az5_cover_pivot = null
	_az5_button_pivot = null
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
	_facility_scene_root = null


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	_anim_time += delta

	# Keep mainframes/shader clock ticking smoothly for CRT scanline hum & noise
	for ce: Dictionary in _cctv_entries:
		var sm: ShaderMaterial = ce.get("mat") as ShaderMaterial
		if sm != null:
			sm.set_shader_parameter("time_sec", _anim_time)

	# Determine if active camera is on or near Floor 2 (Y in [8.0, 14.8])
	var active_cam: Camera3D = get_viewport().get_camera_3d()
	var on_floor2: bool = active_cam != null and active_cam.global_position.y >= 8.0 and active_cam.global_position.y <= 14.8

	# Startup prime: render each CCTV SubViewport once sequentially so every screen is immediately live!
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
	if is_instance_valid(fac_root):
		fac_root.call("set_cctv_capture_zones", capture_zones)

	# Refresh 2D schematic SubViewports (Mimic wall + wing CRTs) every 0.42s when visible on Floor 2
	if on_floor2 or _anim_time < 1.2:
		_crt_redraw_acc += delta
		if _crt_redraw_acc >= 0.42 or _anim_time < 0.25:
			if _crt_redraw_acc >= 0.42:
				_crt_redraw_acc = 0.0
			for entry: Dictionary in _crt_entries:
				var drawer: _BShUDisplayDrawer = entry.get("drawer") as _BShUDisplayDrawer
				var vp: SubViewport = entry.get("vp") as SubViewport
				if is_instance_valid(drawer) and is_instance_valid(vp):
					drawer.set_sim_time(_anim_time)
					vp.render_target_update_mode = SubViewport.UPDATE_ONCE

	# Dying fluorescent ballast micro-flicker & Sector 84 ceiling klaxon sweep
	if on_floor2:
		if is_instance_valid(_flicker_light):
			var fac_mw: float = GameState.facility_mw if is_instance_valid(GameState) else 30.0
			if fac_mw <= 0.5:
				_flicker_light.light_energy = 0.0
			else:
				var brown: float = clampf(fac_mw / 30.0, 0.25, 1.0)
				var cycle: float = fmod(_anim_time, 7.2)
				var dip: float = 0.46 if (cycle > 5.8 and cycle < 6.08) else (0.72 if (cycle > 6.18 and cycle < 6.32) else 1.0)
				var ripple: float = 0.90 + 0.10 * sin(_anim_time * 31.0) * cos(_anim_time * 13.7)
				_flicker_light.light_energy = _flicker_base_energy * brown * dip * ripple

		if is_instance_valid(_klaxon_rotor):
			var alert_on: bool = false
			if is_instance_valid(GameState):
				alert_on = GameState.is_redline() or GameState.get_alert_level() >= Sector84Types.AlertLevel.REDLINE
			_klaxon_rotor.rotate_y(delta * (5.0 if alert_on else 0.45))
			var sp_e: float = 16.0 if alert_on else 0.0
			for ksp: SpotLight3D in _klaxon_spots:
				if is_instance_valid(ksp):
					ksp.light_energy = sp_e
			if is_instance_valid(_klaxon_core_omni):
				_klaxon_core_omni.light_energy = (3.0 + 2.5 * sin(_anim_time * 6.5)) if alert_on else (0.85 + 0.35 * sin(_anim_time * 1.8))


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or cam.global_position.y < 8.0 or cam.global_position.y > 14.8:
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var hit_spec: Dictionary = _raycast_console(mb.position)
				if not hit_spec.is_empty():
					_handle_control_press(hit_spec, mb.position.y)
					get_viewport().set_input_as_handled()
			elif not mb.pressed and not _active_drag_id.is_empty():
				_end_control_drag()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and not _active_drag_id.is_empty():
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_control_drag(mm.position.y)
		get_viewport().set_input_as_handled()


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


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
	_crt_entries.clear()
	_crt_materials.clear()
	for om: Material in _owned_materials:
		if om is StandardMaterial3D:
			var sm3: StandardMaterial3D = om as StandardMaterial3D
			sm3.albedo_texture = null
			sm3.normal_texture = null
			sm3.roughness_texture = null
			sm3.ao_texture = null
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
	_flicker_light = null
	_klaxon_rotor = null
	_klaxon_spots.clear()
	_klaxon_core_omni = null
	_facility_lights.clear()
	_audio_players.clear()
	_interact_colliders.clear()
	_lever_pivots.clear()
	_proxy_count = 0

	_init_materials()

	_static_body = StaticBody3D.new()
	_static_body.name = "ControlRoomCollisionBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	_build_schematic_channels()
	_build_shell_and_vestibule()
	_build_cctv_surveillance_wall()
	_build_west_mimic_wall()
	_build_curved_control_consoles()
	_build_south_and_dressing_props()
	_build_lighting_and_probe()
	_build_volumetrics_and_dust()
	_build_atmosphere_decals()
	_build_spatial_audio()


func _init_materials() -> void:
	# Clean "Tired, Not Rusty" Control Room BShU-4 Material Suite
	# Preserves Basement B1 turbine_hall .tres files untouched while removing all basement rust & damp puddles here.
	_mat_olive = _make_tired_enamel_mat(
		"BShUTiredOlive",
		PATH_METAL_PLATE_DIFF,
		PATH_METAL_PLATE_NOR,
		PATH_METAL_PLATE_ARM,
		Color(0.148, 0.200, 0.170, 1.0),
		0.48,
		0.22,
		0.22,
		0.22,
		0.36
	)
	_mat_forged_steel = _make_tired_enamel_mat(
		"BShUTiredGunmetal",
		PATH_METAL_PLATE02_DIFF,
		PATH_METAL_PLATE02_NOR,
		PATH_METAL_PLATE02_ARM,
		Color(0.195, 0.212, 0.218, 1.0),
		0.46,
		0.56,
		0.20,
		0.18,
		0.34
	)
	_mat_cast_iron = _make_tired_enamel_mat(
		"BShUTiredCharcoalIron",
		PATH_METAL_PLATE02_DIFF,
		PATH_METAL_PLATE02_NOR,
		PATH_METAL_PLATE02_ARM,
		Color(0.105, 0.115, 0.118, 1.0),
		0.54,
		0.44,
		0.24,
		0.18,
		0.38
	)

	_mat_floor = _make_control_floor_mat()
	_mat_dado = _make_pbr_mat("BShUDadoSage", PATH_PLASTER_DIFF, PATH_PLASTER_NOR, PATH_PLASTER_ARM, Color("#4e6050"), Vector3(0.36, 0.36, 0.36), 0.56, 0.0, 0.42)
	_mat_stripe = _make_pbr_mat("BShUStripeOchre", PATH_PLASTER_DIFF, PATH_PLASTER_NOR, PATH_PLASTER_ARM, Color("#9e7830"), Vector3(0.45, 0.45, 0.45), 0.58, 0.0, 0.32)
	_mat_wall = _make_pbr_mat("BShUUpperPlaster", PATH_PLASTER_DIFF, PATH_PLASTER_NOR, PATH_PLASTER_ARM, Color("#6a6e64"), Vector3(0.34, 0.34, 0.34), 0.84, 0.0, 0.44)
	_mat_ceiling = _make_pbr_mat("BShUCeilingConcrete", PATH_PRECAST_DIFF, PATH_PRECAST_NOR, PATH_PRECAST_ARM, Color("#424844"), Vector3(0.28, 0.28, 0.28), 0.86, 0.0, 0.45)
	_mat_rib = _make_pbr_mat("BShUCeilingRib", PATH_PRECAST_DIFF, PATH_PRECAST_NOR, PATH_PRECAST_ARM, Color("#343a36"), Vector3(0.30, 0.30, 0.30), 0.82, 0.0, 0.45)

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

	_mat_bakelite = _make_clean_trim_mat("BShUBakelite", Color(0.082, 0.082, 0.086, 1.0), 0.06, 0.36, 0.18, Vector3(2.2, 2.2, 2.2), false)
	_mat_brass = _make_clean_trim_mat("BShUBrassAged", Color(0.56, 0.43, 0.19, 1.0), 0.82, 0.42, 0.34, Vector3(1.6, 1.6, 1.6), false)
	_mat_stainless = _make_clean_trim_mat("BShUStainlessBrushed", Color(0.45, 0.48, 0.50, 1.0), 0.82, 0.36, 0.28, Vector3(1.6, 1.6, 1.6), false)
	_mat_plaque = _make_clean_trim_mat("BShUPlaqueMatte", Color(0.105, 0.125, 0.116, 1.0), 0.12, 0.88, 0.28, Vector3(1.6, 1.6, 1.6), true)
	_mat_glass = _load_mat(PATH_GLASS_MAT, Color("#60857a"))

	_mat_copper = _make_std_mat("BShUCopperBus", Color("#b85d2d"), 0.90, 0.28)
	_mat_ceramic = _make_std_mat("BShUCeramic", Color("#d4ccb8"), 0.05, 0.36)
	_mat_cable = _make_std_mat("BShUCableJacket", Color("#111315"), 0.08, 0.70)
	_mat_alarm_red = _make_std_mat("BShUAlarmRed", Color("#a21a16"), 0.20, 0.36)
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


func _make_control_floor_mat() -> Material:
	if not ResourceLoader.exists(PATH_CONTROL_FLOOR_SHADER):
		return _load_mat(PATH_CORR_FLOOR_MAT, Color("#262b28"))
	var sh: Shader = load(PATH_CONTROL_FLOOR_SHADER) as Shader
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.resource_name = "BShUDryControlFloor"
	sm.shader = sh
	sm.set_shader_parameter("tile_size_m", 2.8)
	sm.set_shader_parameter("floor_tint", Color(0.175, 0.198, 0.190, 1.0))
	sm.set_shader_parameter("slab_joint_size_m", 1.50)
	sm.set_shader_parameter("slab_joint_strength", 0.62)
	sm.set_shader_parameter("dry_roughness", 0.62)
	sm.set_shader_parameter("normal_strength", 0.65)
	if ResourceLoader.exists(PATH_PAINTED_CONC_DIFF):
		sm.set_shader_parameter("albedo_tex", load(PATH_PAINTED_CONC_DIFF) as Texture2D)
	if ResourceLoader.exists(PATH_PAINTED_CONC_NOR):
		sm.set_shader_parameter("normal_tex", load(PATH_PAINTED_CONC_NOR) as Texture2D)
	if ResourceLoader.exists(PATH_PAINTED_CONC_ARM):
		sm.set_shader_parameter("arm_tex", load(PATH_PAINTED_CONC_ARM) as Texture2D)
	_owned_enamel_mats.append(sm)
	return sm


func _make_pbr_mat(
	m_name: String,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	tint: Color,
	tri_scale: Vector3,
	rough: float,
	metal: float,
	nrm_scale: float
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
		m.normal_scale = nrm_scale
		m.normal_texture = load(p_nor) as Texture2D
	if ResourceLoader.exists(p_arm):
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


func _build_schematic_channels() -> void:
	# 0: Center Core Mimic Mosaic (512x512)
	# 1: North Mimic Wing Steam / K-500 Generator Diagram (384x384)
	# 2: South Mimic Wing 6kV / Power Rail Distribution (384x384)
	# 3: Wing Console Telemetry CRT (320x200)
	# 4: Supervisor K.O.M.R.A.D.-84 Terminal CRT (320x200)
	# 5: CCTV Console Routing Status CRT (320x200)
	var specs: Array[Dictionary] = [
		{"ch": 0, "w": 512, "h": 512, "tint": Color("#33ff66"), "energy": 1.40},
		{"ch": 1, "w": 384, "h": 384, "tint": Color("#ffb000"), "energy": 1.35},
		{"ch": 2, "w": 384, "h": 384, "tint": Color("#33ff66"), "energy": 1.35},
		{"ch": 3, "w": 320, "h": 200, "tint": Color("#ffb000"), "energy": 1.30},
		{"ch": 4, "w": 320, "h": 200, "tint": Color("#33ff66"), "energy": 1.35},
		{"ch": 5, "w": 320, "h": 200, "tint": Color("#33ff66"), "energy": 1.35},
	]
	for sp: Dictionary in specs:
		var ch_i: int = int(sp["ch"])
		var vp: SubViewport = SubViewport.new()
		vp.name = "BShUDisplayVP_%d" % ch_i
		vp.size = Vector2i(int(sp["w"]), int(sp["h"]))
		vp.transparent_bg = false
		vp.disable_3d = true
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(vp)

		var drawer: _BShUDisplayDrawer = _BShUDisplayDrawer.new(_get_eng_font(), ch_i)
		drawer.name = "BShUDrawer_%d" % ch_i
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


func _build_shell_and_vestibule() -> void:
	var arch: Node3D = Node3D.new()
	arch.name = "ControlRoomArchitecture"
	add_child(arch)

	# 1. Security Vestibule (X = -1.60..+2.20, Z = -42.50..-37.50, H = 3.40m)
	var v_wx: float = VEST_X_MAX - VEST_X_MIN
	var v_cx: float = (VEST_X_MIN + VEST_X_MAX) * 0.5
	var v_wz: float = VEST_Z_MAX - VEST_Z_MIN
	var v_cz: float = (VEST_Z_MIN + VEST_Z_MAX) * 0.5

	_add_box(arch, "VestFloor", Vector3(v_wx + 0.02, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz), _mat_floor)
	_add_box_proxy("VestFloorProxy", Vector3(v_wx + 0.04, 0.20, v_wz + 0.24), Vector3(v_cx - 0.01, FLOOR_Y - 0.10, v_cz))
	_add_box(arch, "VestCeiling", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz), _mat_ceiling)
	_add_box_proxy("VestCeilProxy", Vector3(v_wx + 0.16, 0.20, v_wz + 0.24), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT + 0.10, v_cz))

	for side_z: Array in [["N", VEST_Z_MIN, 1.0]]:
		var tag: String = str(side_z[0])
		var pz: float = float(side_z[1])
		var in_s: float = float(side_z[2])
		_add_box(arch, "VestWall_%s" % tag, Vector3(v_wx + 0.08, VEST_HEIGHT, 0.18), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT * 0.5, pz - in_s * 0.09), _mat_wall)
		_add_box_proxy("VestWallProxy_%s" % tag, Vector3(v_wx + 0.08, VEST_HEIGHT, 0.18), Vector3(v_cx, FLOOR_Y + VEST_HEIGHT * 0.5, pz - in_s * 0.09))
		_add_box(arch, "VestDado_%s" % tag, Vector3(v_wx - 0.06, 1.80, 0.03), Vector3(v_cx, FLOOR_Y + 0.902, pz + in_s * 0.015), _mat_dado)
		_add_box(arch, "VestStripe_%s" % tag, Vector3(v_wx - 0.06, 0.09, 0.034), Vector3(v_cx, FLOOR_Y + 1.855, pz + in_s * 0.017), _mat_stripe)

	# Vestibule South wall split cleanly for Stairwell Alcove doorway (X = 0.54..1.86, Y = FLOOR_Y..FLOOR_Y + 2.38)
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

	# Vestibule wall props tucked cleanly outside Z = -41.20..-38.80
	_spawn_shared_prop(arch, "VestDP6Cabinet", PATH_DP6_CABINET_GLB, Vector3(0.65, FLOOR_Y + 1.48, VEST_Z_MIN + 0.02), Vector3.ZERO)
	_spawn_shared_prop(arch, "VestTashPhone", PATH_TASH_PHONE_GLB, Vector3(1.55, FLOOR_Y + 1.48, VEST_Z_MIN + 0.02), Vector3.ZERO)
	_spawn_shared_prop(arch, "VestAptechka", PATH_APTECHKA_GLB, Vector3(-0.65, FLOOR_Y + 1.52, VEST_Z_MAX - 0.02), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(arch, "VestAnalogClock", PATH_CLOCK_GLB, Vector3(-0.05, FLOOR_Y + 2.35, VEST_Z_MAX - 0.02), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(arch, "VestLspLamp", PATH_LSP_LAMP_GLB, Vector3(0.35, FLOOR_Y + VEST_HEIGHT - 0.02, PORTAL_Z_CENTER), Vector3(0.0, 90.0, 0.0))

	# 2. Armored Partition Wall at X = -1.60 with 3.00m x 2.85m Archway
	var h_wx: float = HALL_X_MAX - HALL_X_MIN  # 13.20m
	var h_cx: float = (HALL_X_MIN + HALL_X_MAX) * 0.5  # -8.20m
	var h_wz: float = HALL_Z_MAX - HALL_Z_MIN  # 13.60m
	var h_cz: float = (HALL_Z_MIN + HALL_Z_MAX) * 0.5  # -40.00m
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
		_add_box(arch, "PartWall_%s" % stag, Vector3(0.32, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz), _mat_wall)
		_add_box_proxy("PartProxy_%s" % stag, Vector3(0.32, HALL_HEIGHT, len_z), Vector3(pwall_x, FLOOR_Y + HALL_HEIGHT * 0.5, cz))
		_add_box(arch, "PartDadoW_%s" % stag, Vector3(0.03, 1.80, len_z - 0.04), Vector3(pwall_x - 0.175, FLOOR_Y + 0.902, cz), _mat_dado)
		_add_box(arch, "PartStripeW_%s" % stag, Vector3(0.034, 0.09, len_z - 0.04), Vector3(pwall_x - 0.177, FLOOR_Y + 1.855, cz), _mat_stripe)

	var p_lintel_h: float = HALL_HEIGHT - arch_h
	_add_box(arch, "PartHeader", Vector3(0.32, p_lintel_h, arch_z1 - arch_z0), Vector3(pwall_x, FLOOR_Y + arch_h + p_lintel_h * 0.5, PORTAL_Z_CENTER), _mat_wall)
	_add_box_proxy("PartHeaderProxy", Vector3(0.32, p_lintel_h, arch_z1 - arch_z0), Vector3(pwall_x, FLOOR_Y + arch_h + p_lintel_h * 0.5, PORTAL_Z_CENTER))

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
	_add_plaque(arch, "ArchSignEast", Vector3(pwall_x + 0.31, FLOOR_Y + 3.12, PORTAL_Z_CENTER), Vector3(0.0, 90.0, 0.0), 2.15, 0.32, "CONTROL ROOM A  •  BShU-4", "БЛОЧНЫЙ ЩИТ УПРАВЛЕНИЯ  •  ОТМ. +10.000", Color("#ffb000"), true)
	_add_plaque(arch, "ArchSignWest", Vector3(pwall_x - 0.175, FLOOR_Y + 3.60, PORTAL_Z_CENTER), Vector3(0.0, -90.0, 0.0), 1.95, 0.30, "SECTOR 84  •  EXIT TO ELEVATOR", "ВЫХОД К ЛИФТУ  •  ОТМ. +10.000", Color("#ffb000"), true)

	# 3. Main Control Hall Floor, Ceiling (top at Y=14.38m -> 26cm below Floor 3!) & Perimeter Walls
	_add_box(arch, "HallFloorSlab", Vector3(h_wx + 0.40, 0.24, h_wz + 0.40), Vector3(h_cx, FLOOR_Y - 0.12, h_cz), _mat_floor)
	_add_box_proxy("HallFloorProxy", Vector3(h_wx + 0.40, 0.24, h_wz + 0.40), Vector3(h_cx, FLOOR_Y - 0.12, h_cz))
	_add_box(arch, "HallCeilingSlab", Vector3(h_wx + 0.40, 0.18, h_wz + 0.40), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.09, h_cz), _mat_ceiling)
	_add_box_proxy("HallCeilProxy", Vector3(h_wx + 0.40, 0.18, h_wz + 0.40), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT + 0.09, h_cz))

	for rx_i: int in range(5):
		var rx: float = HALL_X_MIN + 1.32 + float(rx_i) * 2.64
		_add_box(arch, "CeilRibX_%d" % rx_i, Vector3(0.28, 0.28, h_wz), Vector3(rx, FLOOR_Y + HALL_HEIGHT - 0.14, h_cz), _mat_rib)
	for rz_i: int in range(5):
		var rz: float = HALL_Z_MIN + 1.36 + float(rz_i) * 2.72
		_add_box(arch, "CeilRibZ_%d" % rz_i, Vector3(h_wx, 0.22, 0.24), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT - 0.11, rz), _mat_rib)

	_add_box(arch, "HallWallWest", Vector3(0.28, HALL_HEIGHT, h_wz + 0.32), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + HALL_HEIGHT * 0.5, h_cz), _mat_wall)
	_add_box_proxy("HallWestProxy", Vector3(0.28, HALL_HEIGHT, h_wz + 0.32), Vector3(HALL_X_MIN - 0.14, FLOOR_Y + HALL_HEIGHT * 0.5, h_cz))
	_add_box(arch, "HallDadoWest", Vector3(0.03, 1.80, h_wz - 0.08), Vector3(HALL_X_MIN + 0.015, FLOOR_Y + 0.902, h_cz), _mat_dado)
	_add_box(arch, "HallStripeWest", Vector3(0.034, 0.09, h_wz - 0.08), Vector3(HALL_X_MIN + 0.017, FLOOR_Y + 1.855, h_cz), _mat_stripe)

	for nz: Array in [["North", HALL_Z_MIN, 1.0], ["South", HALL_Z_MAX, -1.0]]:
		var ntag: String = str(nz[0])
		var pz: float = float(nz[1])
		var ins: float = float(nz[2])
		_add_box(arch, "HallWall_%s" % ntag, Vector3(h_wx + 0.32, HALL_HEIGHT, 0.28), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, pz - ins * 0.14), _mat_wall)
		_add_box_proxy("HallWallProxy_%s" % ntag, Vector3(h_wx + 0.32, HALL_HEIGHT, 0.28), Vector3(h_cx, FLOOR_Y + HALL_HEIGHT * 0.5, pz - ins * 0.14))
		_add_box(arch, "HallDado_%s" % ntag, Vector3(h_wx - 0.08, 1.80, 0.03), Vector3(h_cx, FLOOR_Y + 0.902, pz + ins * 0.015), _mat_dado)
		_add_box(arch, "HallStripe_%s" % ntag, Vector3(h_wx - 0.08, 0.09, 0.034), Vector3(h_cx, FLOOR_Y + 1.855, pz + ins * 0.017), _mat_stripe)

	# Checkered steel floor cable duct plates bordering main control console zone
	var duct_scene: PackedScene = load(PATH_FLOOR_DUCT_GLB) as PackedScene
	if duct_scene != null:
		var duct_slots: Dictionary = _build_slot_map()
		var duct_specs: Array[Dictionary] = [
			{"name": "FloorCableDuct_N1", "pos": Vector3(-12.10, FLOOR_Y, -44.20), "ry": 0.0},
			{"name": "FloorCableDuct_N2", "pos": Vector3(-9.40, FLOOR_Y, -44.20), "ry": 0.0},
			{"name": "FloorCableDuct_S1", "pos": Vector3(-12.10, FLOOR_Y, -35.80), "ry": 0.0},
			{"name": "FloorCableDuct_S2", "pos": Vector3(-9.40, FLOOR_Y, -35.80), "ry": 0.0},
			{"name": "FloorCableDuct_E1", "pos": Vector3(-8.05, FLOOR_Y, -42.75), "ry": 90.0},
			{"name": "FloorCableDuct_E2", "pos": Vector3(-8.05, FLOOR_Y, -40.00), "ry": 90.0},
			{"name": "FloorCableDuct_E3", "pos": Vector3(-8.05, FLOOR_Y, -37.25), "ry": 90.0},
		]
		for ds: Dictionary in duct_specs:
			var dinst: Node3D = duct_scene.instantiate() as Node3D
			dinst.name = str(ds["name"])
			dinst.position = ds["pos"] as Vector3
			dinst.rotation_degrees = Vector3(0.0, float(ds["ry"]), 0.0)
			arch.add_child(dinst)
			_apply_cad_material_slots(dinst, duct_slots)


func _build_cctv_surveillance_wall() -> void:
	var cctv_root: Node3D = Node3D.new()
	cctv_root.name = "CCTVSurveillanceWall"
	add_child(cctv_root)

	if _cctv_shader == null and ResourceLoader.exists(PATH_CCTV_SHADER):
		_cctv_shader = load(PATH_CCTV_SHADER) as Shader

	var bay_scene: PackedScene = load(PATH_CCTV_BAY_GLB) as PackedScene
	var ksp_scene: PackedScene = load(PATH_CHART_CABINET_GLB) as PackedScene
	var slots: Dictionary = _build_slot_map()

	# 8 Live Sector 84 World Cameras mounted across 4 side-by-side CCTV Monitor Bays
	var cam_feeds: Array[Dictionary] = [
		{"id": "CAM-01", "name": "TURBINE HALL K-500", "bay": 0, "tier": "upper", "pos": Vector3(5.40, 4.85, 19.20), "target": Vector3(0.45, 2.35, 3.20), "fov": 64.0, "zones": PackedStringArray(["turbine"])},
		{"id": "CAM-02", "name": "TURBINE GALLERY / HV", "bay": 1, "tier": "upper", "pos": Vector3(6.80, 4.10, 21.00), "target": Vector3(9.40, 1.85, 11.20), "fov": 66.0, "zones": PackedStringArray(["turbine"])},
		{"id": "CAM-03", "name": "REACTOR HALL ELENA", "bay": 2, "tier": "upper", "pos": Vector3(6.20, 4.40, -57.80), "target": Vector3(-0.40, 1.85, -72.80), "fov": 68.0, "zones": PackedStringArray(["reactor"])},
		{"id": "CAM-04", "name": "SPENT FUEL POOL", "bay": 3, "tier": "upper", "pos": Vector3(3.20, 4.80, -62.20), "target": Vector3(9.55, 1.15, -72.50), "fov": 64.0, "zones": PackedStringArray(["reactor"])},
		{"id": "CAM-05", "name": "NORTH CORRIDOR B1", "bay": 0, "tier": "lower", "pos": Vector3(1.15, 2.72, -31.80), "target": Vector3(0.0, 1.45, -49.50), "fov": 68.0, "zones": PackedStringArray(["north", "reactor"])},
		{"id": "CAM-06", "name": "ELEVATOR BAY B1", "bay": 1, "tier": "lower", "pos": Vector3(-1.35, 2.70, -37.00), "target": Vector3(2.20, 1.50, -40.00), "fov": 66.0, "zones": PackedStringArray(["north"])},
		{"id": "CAM-07", "name": "SOUTH CORRIDOR B1", "bay": 2, "tier": "lower", "pos": Vector3(1.15, 2.72, 31.40), "target": Vector3(0.0, 1.45, 48.00), "fov": 68.0, "zones": PackedStringArray(["approach", "workshop"])},
		{"id": "CAM-08", "name": "SPARE PARTS WORKSHOP", "bay": 3, "tier": "lower", "pos": Vector3(-0.75, 2.75, 51.80), "target": Vector3(3.60, 1.25, 55.60), "fov": 68.0, "zones": PackedStringArray(["workshop"])},
	]

	var bay_xs: Array[float] = [-10.80, -9.05, -7.30, -5.55]
	var wall_z: float = -46.15
	var bay_nodes: Array[Node3D] = []

	if bay_scene != null:
		for bi: int in range(bay_xs.size()):
			var bx: float = bay_xs[bi]
			var inst: Node3D = bay_scene.instantiate() as Node3D
			inst.name = "CCTVMonitorBay_%d" % bi
			inst.position = Vector3(bx, FLOOR_Y, wall_z)
			cctv_root.add_child(inst)
			_apply_cad_material_slots(inst, slots)
			bay_nodes.append(inst)
			_add_box_proxy("CCTVBayProxy_%d" % bi, Vector3(1.70, 3.00, 0.86), Vector3(bx, FLOOR_Y + 1.50, wall_z))
			_add_plaque(
				inst,
				"CCTVBayHeaderPlaque_%d" % bi,
				Vector3(0.0, 2.74, 0.422),
				Vector3.ZERO,
				1.22,
				0.19,
				"BAY 0%d  •  CAMERA BANK" % (bi + 1),
				"СЕКЦИЯ ВИДЕОНАБЛЮДЕНИЯ №%d" % (bi + 1),
				Color("#ffb000"),
				false,
				true
			)

	# Flanking KSP-4 Chart Cabinets anchoring left/right ends of CCTV Wall
	if ksp_scene != null:
		for fi: int in range(2):
			var kx: float = -12.45 if fi == 0 else -3.90
			var kinst: Node3D = ksp_scene.instantiate() as Node3D
			kinst.name = "NorthChartCabinet_%d" % fi
			kinst.position = Vector3(kx, FLOOR_Y, wall_z)
			cctv_root.add_child(kinst)
			var k_slots: Dictionary = _build_slot_map()
			k_slots["glass_window"] = _mat_clear_bay_glass
			_apply_cad_material_slots(kinst, k_slots)
			_add_box_proxy("NorthKSPProxy_%d" % fi, Vector3(1.06, 2.70, 0.80), Vector3(kx, FLOOR_Y + 1.35, wall_z))

	# Grand Header Kremlin Plaque centered above the 4 CCTV bays
	_add_plaque(
		cctv_root,
		"CCTVWallHeaderPlaque",
		Vector3(-8.175, FLOOR_Y + 3.24, wall_z + 0.38),
		Vector3.ZERO,
		6.20,
		0.38,
		"SECTOR 84 CCTV SURVEILLANCE WALL",
		"ПОСТ ТЕЛЕНАБЛЮДЕНИЯ БЩУ-4  •  КАМЕРЫ КТП-01 — КТП-08",
		Color("#33ff66"),
		true,
		false
	)

	# Wire all 8 Live 3D SubViewport CCTV feeds onto Upper & Lower Monitor shrouds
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
		qm.size = Vector2(1.02, 0.58)
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "CCTVScreenQuad_%02d" % (ci + 1)
		mi.mesh = qm
		mi.position = Vector3(0.0, 0.0, 0.015)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.material_override = smat
		holder.add_child(mi)

		# Flush nameplate on control strip under monitor
		_add_plaque(
			bay,
			"CCTVLabel_%s" % str(cf["id"]),
			Vector3(0.0, mon_y - 0.395, 0.408),
			Vector3.ZERO,
			0.33,
			0.072,
			str(cf["id"]),
			str(cf["name"]),
			Color("#ffb000"),
			false,
			true
		)


func _build_west_mimic_wall() -> void:
	var mimic_root: Node3D = Node3D.new()
	mimic_root.name = "WestWallMimicBoard"
	add_child(mimic_root)

	var m_scene: PackedScene = load(PATH_MIMIC_PANEL_GLB) as PackedScene
	var k_scene: PackedScene = load(PATH_CHART_CABINET_GLB) as PackedScene
	var slots: Dictionary = _build_slot_map()
	var wall_x: float = -14.32

	# 3 Monumental Mimic Sections centered at Z = -41.95, -40.00, -38.05 facing East (+X)
	var specs: Array[Dictionary] = [
		{"z": -41.95, "ch": 1, "sz": 1.54, "title": "K-500 TURBINE STEAM", "sub": "ПАРОВОЙ КОНТУР ТГ-1"},
		{"z": -40.00, "ch": 0, "sz": 1.54, "title": "RBMK-1000 CORE MOSAIC", "sub": "СХЕМА РЕАКТОРА БЩУ-4"},
		{"z": -38.05, "ch": 2, "sz": 1.54, "title": "6kV POWER DISTRIBUTION", "sub": "ШИНЫ ОХЛАЖДЕНИЯ / ЗАЩИТЫ"},
	]
	if m_scene != null:
		for si: int in range(specs.size()):
			var sp: Dictionary = specs[si]
			var pz: float = float(sp["z"])
			var inst: Node3D = m_scene.instantiate() as Node3D
			inst.name = "MimicPanelSection_%d" % si
			inst.position = Vector3(wall_x, FLOOR_Y, pz)
			inst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
			mimic_root.add_child(inst)
			_apply_cad_material_slots(inst, slots)
			_add_box_proxy("MimicPanelProxy_%d" % si, Vector3(0.76, 3.20, 1.90), Vector3(wall_x, FLOOR_Y + 1.60, pz))

			var qm: QuadMesh = QuadMesh.new()
			qm.size = Vector2(float(sp["sz"]), float(sp["sz"]))
			var qmi: MeshInstance3D = MeshInstance3D.new()
			qmi.name = "MimicDisplayQuad_%d" % si
			qmi.mesh = qm
			qmi.position = Vector3(0.0, 1.82, 0.320)
			qmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var ch_i: int = int(sp["ch"])
			if ch_i < _crt_materials.size():
				qmi.material_override = _crt_materials[ch_i]
			inst.add_child(qmi)

			_add_plaque(
				inst,
				"MimicHeaderPlaque_%d" % si,
				Vector3(0.0, 2.71, 0.352),
				Vector3.ZERO,
				0.84,
				0.085,
				str(sp["title"]),
				str(sp["sub"]),
				Color("#ffb000"),
				false,
				true
			)

	# Flanking KSP-4 Cabinets at Z = -44.15 & Z = -35.85
	if k_scene != null:
		for ki: int in range(2):
			var kz: float = -44.15 if ki == 0 else -35.85
			var kinst: Node3D = k_scene.instantiate() as Node3D
			kinst.name = "WestChartCabinet_%d" % ki
			kinst.position = Vector3(wall_x, FLOOR_Y, kz)
			kinst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
			mimic_root.add_child(kinst)
			var k_slots: Dictionary = _build_slot_map()
			k_slots["glass_window"] = _mat_clear_bay_glass
			_apply_cad_material_slots(kinst, k_slots)
			_add_box_proxy("WestKSPProxy_%d" % ki, Vector3(0.80, 2.70, 1.06), Vector3(wall_x, FLOOR_Y + 1.35, kz))

	# Wide Architectural Header above Mimic Wall
	_add_plaque(
		mimic_root,
		"WestMimicHeaderMaster",
		Vector3(wall_x + 0.36, FLOOR_Y + 3.68, -40.00),
		Vector3(0.0, 90.0, 0.0),
		5.40,
		0.38,
		"MINATOM-84  •  RBMK-1000 MAIN MIMIC WALL",
		"МНЕМОСХЕМА АКТИВНОЙ ЗОНЫ  •  РЕАКТОР №4 (СЕКТОР 84)",
		Color("#33ff66"),
		true,
		false
	)


func _build_curved_control_consoles() -> void:
	var cons_root: Node3D = Node3D.new()
	cons_root.name = "CurvedControlConsoleArc"
	add_child(cons_root)
	var console_slots: Dictionary = _build_slot_map()
	console_slots["glass_window"] = _mat_clear_bay_glass

	# 1. Center Main Reactor Control Desk (-10.80, FLOOR_Y, -40.00, rot_y=90 -> operator stands on East looking West!)
	var desk_scene: PackedScene = load(PATH_REACTOR_DESK_GLB) as PackedScene
	if desk_scene != null:
		var desk: Node3D = desk_scene.instantiate() as Node3D
		desk.name = "MainReactorControlDesk"
		desk.position = Vector3(-10.80, FLOOR_Y, -40.00)
		desk.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		cons_root.add_child(desk)
		_apply_cad_material_slots(desk, console_slots)
		_disable_shadow_on_slot(desk, "glass")
		_add_box_proxy("MainReactorDeskProxy", Vector3(1.18, 1.38, 2.20), Vector3(-10.80, FLOOR_Y + 0.69, -40.00))
		_spawn_shared_prop(cons_root, "MainDeskChair", PATH_CHAIR_GLB, Vector3(-9.25, FLOOR_Y, -40.00), Vector3(0.0, -98.0, 0.0))

		_wire_main_desk_interactions(desk)

		# Crisp stamped control plates above levers & AZ-5
		_add_plaque(desk, "DeskHeaderPlaque", Vector3(0.0, 1.44, -0.10), Vector3(-14.0, 0.0, 0.0), 1.40, 0.12, "REACTOR POWER & PROTECTION", "УПРАВЛЕНИЕ МОЩНОСТЬЮ  •  АЗ-5", Color("#ffb000"), false, true)

	# 2. North-West Turbine Wing Console (-10.10, FLOOR_Y, -42.45, rot_y=58 deg)
	# 3. South-West Supervisor / K.O.M.R.A.D.-84 Terminal Console (-10.10, FLOOR_Y, -37.55, rot_y=122 deg)
	# 4. North CCTV Observation Desk (-8.15, FLOOR_Y, -43.65, rot_y=180 -> facing North at CCTV wall!)
	var aux_scene: PackedScene = load(PATH_AUX_CONSOLE_GLB) as PackedScene
	if aux_scene != null:
		var aux_specs: Array[Dictionary] = [
			{"name": "TurbineSyncWingConsole", "pos": Vector3(-10.10, FLOOR_Y, -42.45), "ry": 58.0, "ch": 3, "chair_off": Vector3(1.15, 0.0, 0.72), "chair_ry": -115.0},
			{"name": "SupervisorKomradConsole", "pos": Vector3(-10.10, FLOOR_Y, -37.55), "ry": 122.0, "ch": 4, "chair_off": Vector3(1.15, 0.0, -0.72), "chair_ry": -65.0},
			{"name": "CCTVObservationDesk", "pos": Vector3(-8.15, FLOOR_Y, -43.65), "ry": 180.0, "ch": 5, "chair_off": Vector3(0.0, 0.0, 1.05), "chair_ry": 170.0},
		]
		for ai: int in range(aux_specs.size()):
			var sp: Dictionary = aux_specs[ai]
			var cpos: Vector3 = sp["pos"] as Vector3
			var ry: float = float(sp["ry"])
			var inst: Node3D = aux_scene.instantiate() as Node3D
			inst.name = str(sp["name"])
			inst.position = cpos
			inst.rotation_degrees = Vector3(0.0, ry, 0.0)
			cons_root.add_child(inst)
			_apply_cad_material_slots(inst, console_slots)
			_disable_shadow_on_slot(inst, "glass")
			_add_box_proxy("AuxConsoleProxy_%d" % ai, Vector3(1.86, 1.32, 1.02), cpos + Vector3(0.0, 0.66, 0.0), Vector3(0.0, ry, 0.0))

			# Live SubViewport CRT mounted inside AuxCRT_Pivot (-0.34, 1.14, -0.08, rot_x=-8 deg)
			var crt_holder: Node3D = Node3D.new()
			crt_holder.name = "AuxCRTScreenMount"
			crt_holder.position = Vector3(-0.34, 1.14, -0.08)
			crt_holder.rotation_degrees = Vector3(-8.0, 0.0, 0.0)
			inst.add_child(crt_holder)
			var qm: QuadMesh = QuadMesh.new()
			qm.size = Vector2(0.46, 0.30)
			var mi: MeshInstance3D = MeshInstance3D.new()
			mi.name = "AuxCRTScreenQuad"
			mi.mesh = qm
			mi.position = Vector3(0.0, 0.0, 0.012)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var ch_i: int = int(sp["ch"])
			if ch_i < _crt_materials.size():
				mi.material_override = _crt_materials[ch_i]
			crt_holder.add_child(mi)

			var chair_pos: Vector3 = cpos + (sp["chair_off"] as Vector3)
			_spawn_shared_prop(cons_root, "AuxChair_%d" % ai, PATH_CHAIR_GLB, chair_pos, Vector3(0.0, float(sp["chair_ry"]), 0.0))


func _wire_main_desk_interactions(desk: Node3D) -> void:
	_shift_pivot = desk.find_child("ShiftClutchPivot", true, false) as Node3D
	_coolant_wheel_pivot = desk.find_child("CoolantWheelPivot", true, false) as Node3D
	_az5_cover_pivot = desk.find_child("AZ5CoverPivot", true, false) as Node3D
	_az5_button_pivot = desk.find_child("AZ5ButtonPivot", true, false) as Node3D

	if _shift_pivot != null:
		_attach_interact_hitbox(_shift_pivot, "shift_clutch", Vector3(0.14, 0.26, 0.14), Vector3(0.0, 0.13, 0.0), {"type": "clutch"})
		_shift_pivot.rotation_degrees.x = -22.0

	var rail_names: Array[String] = ["COOLING", "DEFENSE", "FACILITY"]
	for li: int in range(3):
		var lp: Node3D = desk.find_child("LeverPivot_%d" % li, true, false) as Node3D
		if lp != null:
			_lever_pivots.append(lp)
			_attach_interact_hitbox(lp, "lever_%d" % li, Vector3(0.12, 0.25, 0.14), Vector3(0.0, 0.12, 0.0), {"type": "lever", "index": li, "rail_name": rail_names[li]})
			lp.rotation_degrees.x = lerpf(-34.0, 34.0, _lever_norms[li])

	if _coolant_wheel_pivot != null:
		_attach_interact_hitbox(_coolant_wheel_pivot, "coolant_wheel", Vector3(0.28, 0.12, 0.28), Vector3(0.0, 0.03, 0.0), {"type": "wheel"})

	if _az5_cover_pivot != null:
		_attach_interact_hitbox(_az5_cover_pivot, "az5_cover", Vector3(0.20, 0.12, 0.20), Vector3(0.0, 0.04, 0.088), {"type": "az5_cover"})

	if _az5_button_pivot != null:
		_attach_interact_hitbox(_az5_button_pivot, "az5_button", Vector3(0.12, 0.08, 0.12), Vector3(0.0, 0.03, 0.0), {"type": "az5_button"})


func _attach_interact_hitbox(parent: Node3D, id_str: String, box_sz: Vector3, local_pos: Vector3, spec: Dictionary) -> void:
	var sb: StaticBody3D = StaticBody3D.new()
	sb.name = "Hitbox_%s" % id_str
	sb.collision_layer = INTERACT_LAYER_MASK
	sb.collision_mask = 0
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = box_sz
	cs.shape = bs
	cs.position = local_pos
	sb.add_child(cs)
	parent.add_child(sb)
	var entry: Dictionary = spec.duplicate()
	entry["id"] = id_str
	_interact_colliders[sb] = entry


func _raycast_console(screen_pos: Vector2) -> Dictionary:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return {}
	var query_pos: Vector2 = screen_pos
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		query_pos = get_viewport().get_visible_rect().size * 0.5
	var ray_from: Vector3 = cam.project_ray_origin(query_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(query_pos) * RAY_DIST_M
	var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, INTERACT_LAYER_MASK)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return {}
	var col: Object = hit.get("collider") as Object
	if col != null and _interact_colliders.has(col):
		return _interact_colliders[col] as Dictionary
	return {}


func _handle_control_press(spec: Dictionary, mouse_y: float) -> void:
	var ctype: String = str(spec.get("type", ""))
	if ctype == "lever":
		var li: int = int(spec.get("index", 0))
		_active_drag_id = "lever_%d" % li
		_drag_start_y = mouse_y
		_drag_start_val = _lever_norms[li]
	elif ctype == "clutch":
		_shift_engaged = not _shift_engaged
		if _shift_pivot != null:
			var tw: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(_shift_pivot, "rotation_degrees:x", 22.0 if _shift_engaged else -22.0, 0.18)
			_active_tweens.append(tw)
	elif ctype == "wheel":
		_active_drag_id = "wheel"
		_drag_start_y = mouse_y
		_drag_start_val = _coolant_angle_deg
	elif ctype == "az5_cover":
		_az5_cover_open = not _az5_cover_open
		if _az5_cover_pivot != null:
			var tw: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(_az5_cover_pivot, "rotation_degrees:x", -92.0 if _az5_cover_open else 12.0, 0.22)
			_active_tweens.append(tw)
	elif ctype == "az5_button" and _az5_button_pivot != null:
		if not _az5_cover_open:
			_az5_cover_open = true
			if _az5_cover_pivot != null:
				var tw_c: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw_c.tween_property(_az5_cover_pivot, "rotation_degrees:x", -92.0, 0.22)
				_active_tweens.append(tw_c)
			return
		var tw_b: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw_b.tween_property(_az5_button_pivot, "position:y", 0.902, 0.08)
		tw_b.tween_property(_az5_button_pivot, "position:y", 0.922, 0.14)
		_active_tweens.append(tw_b)


func _update_control_drag(mouse_y: float) -> void:
	if _active_drag_id.begins_with("lever_"):
		var li: int = int(_active_drag_id.trim_prefix("lever_"))
		var delta_n: float = (_drag_start_y - mouse_y) / 180.0
		var norm: float = clampf(_drag_start_val + delta_n, 0.0, 1.0)
		_lever_norms[li] = norm
		if li < _lever_pivots.size() and is_instance_valid(_lever_pivots[li]):
			_lever_pivots[li].rotation_degrees.x = lerpf(-34.0, 34.0, norm)
		if li == 2 and is_instance_valid(GameState):
			GameState.facility_mw = snappedf(norm * 60.0, 5.0)
	elif _active_drag_id == "wheel":
		var delta_deg: float = (_drag_start_y - mouse_y) * 1.4
		_coolant_angle_deg = _drag_start_val + delta_deg
		if is_instance_valid(_coolant_wheel_pivot):
			_coolant_wheel_pivot.rotation_degrees.y = _coolant_angle_deg


func _end_control_drag() -> void:
	if _active_drag_id.begins_with("lever_"):
		var li: int = int(_active_drag_id.trim_prefix("lever_"))
		var snapped_n: float = snappedf(_lever_norms[li], 0.05)
		_lever_norms[li] = snapped_n
		if li < _lever_pivots.size() and is_instance_valid(_lever_pivots[li]):
			var tw: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(_lever_pivots[li], "rotation_degrees:x", lerpf(-34.0, 34.0, snapped_n), 0.14)
			_active_tweens.append(tw)
	_active_drag_id = ""


func _build_south_and_dressing_props() -> void:
	var props: Node3D = Node3D.new()
	props.name = "ControlRoomDressingProps"
	add_child(props)

	var ksp_scene: PackedScene = load(PATH_CHART_CABINET_GLB) as PackedScene
	if ksp_scene != null:
		var k_slots: Dictionary = _build_slot_map()
		k_slots["glass_window"] = _mat_clear_bay_glass
		for si: int in range(3):
			var sx: float = -11.80 + float(si) * 2.00
			var inst: Node3D = ksp_scene.instantiate() as Node3D
			inst.name = "SouthRelayCabinet_%d" % si
			inst.position = Vector3(sx, FLOOR_Y, -33.75)
			inst.rotation_degrees = Vector3(0.0, 180.0, 0.0)
			props.add_child(inst)
			_apply_cad_material_slots(inst, k_slots)
			_add_box_proxy("SouthKSPProxy_%d" % si, Vector3(1.06, 2.70, 0.80), Vector3(sx, FLOOR_Y + 1.35, -33.75))

	# Shared 1984 Soviet wall instrumentation & Oleg SE corner bay placard
	_spawn_shared_prop(props, "SouthWallBreakerSHO4", PATH_SHO4_BREAKER_GLB, Vector3(-5.40, FLOOR_Y, HALL_Z_MAX - 0.05), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(props, "SouthWallFireKit", PATH_FIRE_STATION_GLB, Vector3(-3.30, FLOOR_Y + 0.90, HALL_Z_MAX - 0.05), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(props, "SouthScheduleBoard", PATH_MAINT_BOARD_GLB, Vector3(-13.60, FLOOR_Y + 1.95, HALL_Z_MAX - 0.05), Vector3(0.0, 180.0, 0.0))
	_spawn_shared_prop(props, "EastWallClock", PATH_CLOCK_GLB, Vector3(HALL_X_MAX - 0.18, FLOOR_Y + 2.85, -36.50), Vector3(0.0, -90.0, 0.0))
	_spawn_shared_prop(props, "EastWallIntercom", PATH_TASH_PHONE_GLB, Vector3(HALL_X_MAX - 0.18, FLOOR_Y + 1.48, -43.50), Vector3(0.0, -90.0, 0.0))

	_add_plaque(
		props,
		"InspectorCornerReservedPlaque",
		Vector3(HALL_X_MAX - 0.19, FLOOR_Y + 2.08, -36.20),
		Vector3(0.0, -90.0, 0.0),
		1.45,
		0.24,
		"SENIOR INSPECTOR DESK BAY",
		"ПОСТ ИНСПЕКТОРА ОЛЕГА  •  ОТДЕЛ КГБ",
		Color("#ffb000"),
		false,
		false
	)

	# 6 Overhead Louvered Fluorescent Lamp Baffles (3 x 2 grid anchored at Y=14.20m ceiling!)
	var baffle_scene: PackedScene = load(PATH_LAMP_BAFFLE_GLB) as PackedScene
	if baffle_scene != null:
		var baffle_slots: Dictionary = _build_slot_map()
		for lx: float in [-11.40, -7.80, -4.20]:
			for lz: float in [-43.00, -37.00]:
				var binst: Node3D = baffle_scene.instantiate() as Node3D
				binst.name = "LampBaffle_%d_%d" % [int(-lx * 10.0), int(-lz * 10.0)]
				binst.position = Vector3(lx, FLOOR_Y + HALL_HEIGHT - 0.01, lz)
				binst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
				props.add_child(binst)
				_apply_cad_material_slots(binst, baffle_slots)

	# 4 Overhead Suspended Armored Cable Trays linking CCTV Wall & West Mimic Panels
	var tray_scene: PackedScene = load(PATH_OVERHEAD_TRAY_GLB) as PackedScene
	if tray_scene != null:
		var tray_slots: Dictionary = _build_slot_map()
		var tray_specs: Array[Dictionary] = [
			{"name": "OverheadCableTray_N1", "pos": Vector3(-9.90, FLOOR_Y + HALL_HEIGHT, -45.75), "ry": 0.0},
			{"name": "OverheadCableTray_N2", "pos": Vector3(-6.45, FLOOR_Y + HALL_HEIGHT, -45.75), "ry": 0.0},
			{"name": "OverheadCableTray_W1", "pos": Vector3(-13.85, FLOOR_Y + HALL_HEIGHT, -41.75), "ry": 90.0},
			{"name": "OverheadCableTray_W2", "pos": Vector3(-13.85, FLOOR_Y + HALL_HEIGHT, -38.25), "ry": 90.0},
		]
		for ts: Dictionary in tray_specs:
			var tinst: Node3D = tray_scene.instantiate() as Node3D
			tinst.name = str(ts["name"])
			tinst.position = ts["pos"] as Vector3
			tinst.rotation_degrees = Vector3(0.0, float(ts["ry"]), 0.0)
			props.add_child(tinst)
			_apply_cad_material_slots(tinst, tray_slots)

	# Shift Supervisor Command Desk in SE Inspector Corner
	var sup_scene: PackedScene = load(PATH_SUPERVISOR_DESK_GLB) as PackedScene
	if sup_scene != null:
		var sup_slots: Dictionary = _build_slot_map()
		sup_slots["glass_window"] = _mat_clear_bay_glass
		var sup: Node3D = sup_scene.instantiate() as Node3D
		sup.name = "ShiftSupervisorStation"
		sup.position = Vector3(-4.85, FLOOR_Y, -36.25)
		sup.rotation_degrees = Vector3(0.0, -148.0, 0.0)
		props.add_child(sup)
		_apply_cad_material_slots(sup, sup_slots)
		_disable_shadow_on_slot(sup, "glass")
		_add_box_proxy("ShiftSupervisorDeskProxy", Vector3(1.86, 1.18, 0.84), Vector3(-4.85, FLOOR_Y + 0.59, -36.25), Vector3(0.0, -148.0, 0.0))
		_spawn_shared_prop(props, "ShiftSupervisorChair", PATH_CHAIR_GLB, Vector3(-5.55, FLOOR_Y, -37.25), Vector3(0.0, 32.0, 0.0))
		_add_box_proxy("ShiftSupervisorChairProxy", Vector3(0.68, 1.05, 0.68), Vector3(-5.55, FLOOR_Y + 0.525, -37.25))


func _build_lighting_and_probe() -> void:
	var lroot: Node3D = Node3D.new()
	lroot.name = "ControlRoomLightingAndProbe"
	add_child(lroot)

	# 1. Dedicated Interior ReflectionProbe bounding Vestibule + Control Room (low ambient for 1984 chiaroscuro!)
	var probe: ReflectionProbe = ReflectionProbe.new()
	probe.name = "ControlRoomReflectionProbe"
	probe.position = Vector3(-6.30, FLOOR_Y + 2.15, -40.00)
	probe.size = Vector3(18.0, 5.2, 14.8)
	probe.interior = true
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.intensity = 1.05
	probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	probe.ambient_color = Color("#08120e")
	probe.ambient_color_energy = 0.15
	lroot.add_child(probe)

	# 2. Primary Hero Shadow-Casting Overhead SpotLight3D illuminating Control Arc & Mimic Wall
	var hero_spot: SpotLight3D = SpotLight3D.new()
	hero_spot.name = "ControlArcHeroSpot"
	hero_spot.position = Vector3(-7.90, FLOOR_Y + 4.00, -40.00)
	hero_spot.look_at_from_position(hero_spot.position, Vector3(-11.40, FLOOR_Y + 0.85, -40.00), Vector3.UP)
	hero_spot.light_color = Color("#8abdd4")
	hero_spot.light_energy = 26.0
	hero_spot.spot_range = 13.5
	hero_spot.spot_angle = 58.0
	hero_spot.spot_attenuation = 1.35
	hero_spot.light_volumetric_fog_energy = 0.95
	hero_spot.shadow_enabled = true
	hero_spot.distance_fade_enabled = false
	lroot.add_child(hero_spot)
	_facility_lights.append({"light": hero_spot, "base": 26.0})

	# 3. Native Godot 4.7 AreaLight3D Emerald Phosphor Bounce off 8-Monitor CCTV Wall!
	var cctv_bounce: AreaLight3D = AreaLight3D.new()
	cctv_bounce.name = "CCTVWallPhosphorAreaLight"
	cctv_bounce.position = Vector3(-8.175, FLOOR_Y + 1.85, -45.45)
	cctv_bounce.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	cctv_bounce.area_size = Vector2(6.60, 1.35)
	cctv_bounce.light_color = Color("#44ff82")
	cctv_bounce.light_energy = 13.5
	cctv_bounce.area_normalize_energy = true
	cctv_bounce.area_range = 7.8
	cctv_bounce.area_attenuation = 1.50
	cctv_bounce.light_volumetric_fog_energy = 0.55
	cctv_bounce.shadow_enabled = false
	lroot.add_child(cctv_bounce)
	_facility_lights.append({"light": cctv_bounce, "base": 13.5})

	# 4. Native Godot 4.7 AreaLight3D Bounce off West Mimic Mosaic Wall
	var mimic_bounce: AreaLight3D = AreaLight3D.new()
	mimic_bounce.name = "MimicWallAreaLight"
	mimic_bounce.position = Vector3(-13.85, FLOOR_Y + 1.85, -40.00)
	mimic_bounce.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	mimic_bounce.area_size = Vector2(5.40, 1.65)
	mimic_bounce.light_color = Color("#5ce296")
	mimic_bounce.light_energy = 11.5
	mimic_bounce.area_normalize_energy = true
	mimic_bounce.area_range = 7.5
	mimic_bounce.area_attenuation = 1.50
	mimic_bounce.light_volumetric_fog_energy = 0.45
	mimic_bounce.shadow_enabled = false
	lroot.add_child(mimic_bounce)
	_facility_lights.append({"light": mimic_bounce, "base": 11.5})

	# 5. Tight Warm Tungsten/Sodium Work Task Spots over Console Arc, CCTV Desk & Supervisor Desk (brownout-linked!)
	var task_targets: Array[Vector3] = [
		Vector3(-10.80, FLOOR_Y + 0.90, -40.00),
		Vector3(-10.10, FLOOR_Y + 0.90, -42.45),
		Vector3(-10.10, FLOOR_Y + 0.90, -37.55),
		Vector3(-8.15, FLOOR_Y + 0.90, -43.65),
		Vector3(-4.85, FLOOR_Y + 0.85, -36.25),
	]
	for ti: int in range(task_targets.size()):
		var tpos: Vector3 = task_targets[ti]
		var tsp: SpotLight3D = SpotLight3D.new()
		tsp.name = "ConsoleWarmTask_%d" % ti
		tsp.position = Vector3(tpos.x, FLOOR_Y + 3.60, tpos.z)
		tsp.look_at_from_position(tsp.position, tpos, Vector3.FORWARD)
		tsp.light_color = Color("#ff9f3b")
		tsp.light_energy = 16.5
		tsp.spot_range = 6.2
		tsp.spot_angle = 40.0
		tsp.spot_attenuation = 1.55
		tsp.light_volumetric_fog_energy = 0.68
		tsp.shadow_enabled = false
		lroot.add_child(tsp)
		_facility_lights.append({"light": tsp, "base": 16.5})

	# 6. Controlled Low-Energy Ceiling Fills Preserving Deep Chiaroscuro Shadows + Dying Ballast Flicker
	var fill_specs: Array[Dictionary] = [
		{"name": "VestibuleLight", "pos": Vector3(0.30, FLOOR_Y + 2.95, PORTAL_Z_CENTER), "col": Color("#e8b670"), "e": 4.6, "r": 6.8, "vf": 0.08},
		{"name": "NorthCCTVFrontFill", "pos": Vector3(-8.15, FLOOR_Y + 3.45, -43.20), "col": Color("#75acc6"), "e": 4.2, "r": 8.0, "vf": 0.0},
		{"name": "SouthBayMercuryFill", "pos": Vector3(-7.60, FLOOR_Y + 3.55, -35.60), "col": Color("#709fb4"), "e": 3.8, "r": 8.5, "vf": 0.0},
		{"name": "EastAisleFill", "pos": Vector3(-3.80, FLOOR_Y + 3.55, -40.00), "col": Color("#72a6b2"), "e": 3.6, "r": 8.0, "vf": 0.0},
	]
	for fs: Dictionary in fill_specs:
		var om: OmniLight3D = OmniLight3D.new()
		om.name = str(fs["name"])
		om.position = fs["pos"] as Vector3
		om.light_color = fs["col"] as Color
		var base_e: float = float(fs["e"])
		om.light_energy = base_e
		om.omni_range = float(fs["r"])
		om.omni_attenuation = 1.45
		om.light_volumetric_fog_energy = float(fs["vf"])
		om.shadow_enabled = false
		lroot.add_child(om)
		_facility_lights.append({"light": om, "base": base_e})
		if om.name == "SouthBayMercuryFill":
			_flicker_light = om
			_flicker_base_energy = base_e

	# Surgical crimson pilot accent over armored portal
	var arch_red: OmniLight3D = OmniLight3D.new()
	arch_red.name = "ArchwayCrimsonPilot"
	arch_red.position = Vector3(HALL_X_MAX - 0.24, FLOOR_Y + 3.05, PORTAL_Z_CENTER)
	arch_red.light_color = Color("#ff2a2a")
	arch_red.light_energy = 1.6
	arch_red.omni_range = 3.2
	arch_red.omni_attenuation = 1.6
	arch_red.light_volumetric_fog_energy = 0.35
	arch_red.shadow_enabled = false
	lroot.add_child(arch_red)

	# 7. Physical Ceiling Emergency Klaxon Rotor Unit (#ff2a2a redline / meltdown sweep)
	var klaxon_mount: Node3D = Node3D.new()
	klaxon_mount.name = "ControlRoomKlaxonUnit"
	klaxon_mount.position = Vector3(-7.80, FLOOR_Y + HALL_HEIGHT - 0.04, -40.00)
	lroot.add_child(klaxon_mount)

	var k_base_mesh: CylinderMesh = CylinderMesh.new()
	k_base_mesh.top_radius = 0.14
	k_base_mesh.bottom_radius = 0.16
	k_base_mesh.height = 0.08
	k_base_mesh.radial_segments = 16
	var k_base: MeshInstance3D = MeshInstance3D.new()
	k_base.name = "KlaxonBase"
	k_base.mesh = k_base_mesh
	k_base.material_override = _mat_cast_iron
	k_base.position = Vector3(0.0, -0.04, 0.0)
	klaxon_mount.add_child(k_base)

	var k_cage_mesh: CylinderMesh = CylinderMesh.new()
	k_cage_mesh.top_radius = 0.115
	k_cage_mesh.bottom_radius = 0.115
	k_cage_mesh.height = 0.03
	k_cage_mesh.radial_segments = 16
	var k_cage: MeshInstance3D = MeshInstance3D.new()
	k_cage.name = "KlaxonBrassCollar"
	k_cage.mesh = k_cage_mesh
	k_cage.material_override = _mat_brass
	k_cage.position = Vector3(0.0, -0.09, 0.0)
	klaxon_mount.add_child(k_cage)

	var k_dome_mesh: SphereMesh = SphereMesh.new()
	k_dome_mesh.radius = 0.095
	k_dome_mesh.height = 0.19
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
		ksp.look_at_from_position(ksp.position, Vector3(dir_x * 4.0, -1.35, 0.0), Vector3.UP)
		ksp.light_color = Color("#ff2a2a")
		ksp.light_energy = 0.0
		ksp.spot_range = 11.0
		ksp.spot_angle = 44.0
		ksp.spot_attenuation = 1.40
		ksp.light_volumetric_fog_energy = 0.90
		ksp.shadow_enabled = false
		_klaxon_rotor.add_child(ksp)
		_klaxon_spots.append(ksp)

	_klaxon_core_omni = OmniLight3D.new()
	_klaxon_core_omni.name = "KlaxonStandbyOmni"
	_klaxon_core_omni.position = Vector3(0.0, -0.16, 0.0)
	_klaxon_core_omni.light_color = Color("#ff2a2a")
	_klaxon_core_omni.light_energy = 0.85
	_klaxon_core_omni.omni_range = 4.5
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

	# 1. Localized 3D-Noise FogVolumes (kept restrained so CCTV screens & dials stay razor sharp!)
	var arc_fog: FogVolume = FogVolume.new()
	arc_fog.name = "ControlArcHazeVolume"
	arc_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	arc_fog.size = Vector3(6.80, 3.40, 7.60)
	arc_fog.position = Vector3(-10.20, FLOOR_Y + 2.15, -40.00)
	var arc_fog_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
		Color("#8ab4a6"),
		0.018,
		Vector3(0.22, 0.18, 0.22),
		Vector3(0.42, 0.36, 0.42),
		Vector3(0.015, 0.032, -0.012),
		Vector3(-0.020, 0.048, 0.018),
		Vector3(0.30, 0.26, 0.30),
		0.14,
		0.52,
		1.15,
		0.80,
		0.22,
		1.55
	)
	arc_fog.material = arc_fog_mat
	vroot.add_child(arc_fog)
	_owned_fog_mats.append(arc_fog_mat)

	var cctv_fog: FogVolume = FogVolume.new()
	cctv_fog.name = "CCTVWallPhosphorHaze"
	cctv_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	cctv_fog.size = Vector3(7.40, 3.00, 3.20)
	cctv_fog.position = Vector3(-8.15, FLOOR_Y + 2.05, -44.60)
	var cctv_fog_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
		Color("#5ad88c"),
		0.016,
		Vector3(0.24, 0.20, 0.24),
		Vector3(0.46, 0.38, 0.46),
		Vector3(-0.014, 0.028, 0.010),
		Vector3(0.018, 0.042, -0.014),
		Vector3(0.28, 0.26, 0.32),
		0.14,
		0.50,
		1.15,
		0.80,
		0.20,
		1.50
	)
	cctv_fog.material = cctv_fog_mat
	vroot.add_child(cctv_fog)
	_owned_fog_mats.append(cctv_fog_mat)

	# 2. Ultra-Lean Spotlight Dust Motes inside Console Cones & CCTV Phosphor Bounce
	if ResourceLoader.exists(PATH_DUST_MOTE_SHADER):
		var dsh: Shader = load(PATH_DUST_MOTE_SHADER) as Shader
		_dust_material = ShaderMaterial.new()
		_dust_material.shader = dsh
		_dust_material.set_shader_parameter("brightness", 0.32)

		var dquad: QuadMesh = QuadMesh.new()
		dquad.size = Vector2(1.0, 1.0)
		dquad.material = _dust_material

		var dust_specs: Array[Dictionary] = [
			{
				"name": "ControlArcWarmDust",
				"pos": Vector3(-10.20, FLOOR_Y + 2.05, -40.00),
				"ext": Vector3(2.80, 1.25, 3.40),
				"cnt": 38,
				"col": Color("#ffc97a"),
				"grav": Vector3(0.008, 0.014, -0.006),
				"smin": 0.018,
				"smax": 0.036,
			},
			{
				"name": "CCTVWallEmeraldDust",
				"pos": Vector3(-8.15, FLOOR_Y + 1.95, -44.50),
				"ext": Vector3(3.10, 1.10, 1.20),
				"cnt": 26,
				"col": Color("#6affaa"),
				"grav": Vector3(-0.006, 0.012, 0.005),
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
	_decal_textures.append_array([scuff_tex, tide_tex, grime_tex, st_bshu_tex, st_zone_tex])

	# 1. Chair Caster Rubber Scuff Marks beneath all 5 rolling operator chairs
	var chair_spots: Array[Vector3] = [
		Vector3(-9.25, FLOOR_Y + 0.04, -40.00),
		Vector3(-8.95, FLOOR_Y + 0.04, -41.73),
		Vector3(-8.95, FLOOR_Y + 0.04, -38.27),
		Vector3(-8.15, FLOOR_Y + 0.04, -42.60),
		Vector3(-5.55, FLOOR_Y + 0.04, -37.25),
	]
	for ci: int in range(chair_spots.size()):
		_spawn_decal(droot, "ChairScuffDecal_%d" % ci, chair_spots[ci], Vector3(1.30, 0.22, 1.30), Vector3.ZERO, scuff_tex, 0.72)

	# 2. Damp Capillary Grime Tide Lines along floor-wall seams
	var wall_tides: Array[Dictionary] = [
		{"name": "WallTide_N", "pos": Vector3(-8.20, FLOOR_Y + 0.14, HALL_Z_MIN + 0.02), "sz": Vector3(13.0, 0.28, 0.30), "rot": Vector3(90.0, 0.0, 0.0)},
		{"name": "WallTide_S", "pos": Vector3(-8.20, FLOOR_Y + 0.14, HALL_Z_MAX - 0.02), "sz": Vector3(13.0, 0.28, 0.30), "rot": Vector3(90.0, 180.0, 0.0)},
		{"name": "WallTide_W", "pos": Vector3(HALL_X_MIN + 0.02, FLOOR_Y + 0.14, -40.00), "sz": Vector3(13.4, 0.28, 0.30), "rot": Vector3(90.0, 90.0, 0.0)},
		{"name": "WallTide_EN", "pos": Vector3(HALL_X_MAX - 0.18, FLOOR_Y + 0.14, -44.20), "sz": Vector3(5.0, 0.28, 0.30), "rot": Vector3(90.0, -90.0, 0.0)},
		{"name": "WallTide_ES", "pos": Vector3(HALL_X_MAX - 0.18, FLOOR_Y + 0.14, -35.80), "sz": Vector3(5.0, 0.28, 0.30), "rot": Vector3(90.0, -90.0, 0.0)},
		{"name": "WallTide_VestN", "pos": Vector3(0.30, FLOOR_Y + 0.14, VEST_Z_MIN + 0.02), "sz": Vector3(3.6, 0.28, 0.30), "rot": Vector3(90.0, 0.0, 0.0)},
		{"name": "WallTide_VestS", "pos": Vector3(-0.52, FLOOR_Y + 0.14, VEST_Z_MAX - 0.02), "sz": Vector3(2.0, 0.28, 0.30), "rot": Vector3(90.0, 180.0, 0.0)},
	]
	for wt: Dictionary in wall_tides:
		_spawn_decal(droot, str(wt["name"]), wt["pos"] as Vector3, wt["sz"] as Vector3, wt["rot"] as Vector3, tide_tex, 0.42)

	# 3. Cable Duct & Relay Cabinet Floor Seepage Grime Strips
	_spawn_decal(droot, "FloorDuctGrime_N", Vector3(-10.75, FLOOR_Y + 0.04, -44.20), Vector3(5.60, 0.20, 0.72), Vector3.ZERO, grime_tex, 0.42)
	_spawn_decal(droot, "FloorDuctGrime_S", Vector3(-10.75, FLOOR_Y + 0.04, -35.80), Vector3(5.60, 0.20, 0.72), Vector3.ZERO, grime_tex, 0.42)
	_spawn_decal(droot, "FloorDuctGrime_E", Vector3(-8.05, FLOOR_Y + 0.04, -40.00), Vector3(0.72, 0.20, 8.60), Vector3.ZERO, grime_tex, 0.42)
	_spawn_decal(droot, "RelayCabinetGrime_S", Vector3(-9.80, FLOOR_Y + 0.04, -33.95), Vector3(5.80, 0.20, 1.30), Vector3.ZERO, grime_tex, 0.38)

	# 4. Weathered Soviet Ochre Floor Bay Stencils facing East->West entry path
	_spawn_decal(droot, "FloorStencil_BShU4", Vector3(-5.60, FLOOR_Y + 0.04, -40.00), Vector3(2.20, 0.22, 0.74), Vector3(0.0, 90.0, 0.0), st_bshu_tex, 0.84)
	_spawn_decal(droot, "FloorStencil_Zone", Vector3(-8.55, FLOOR_Y + 0.04, -40.00), Vector3(3.10, 0.22, 0.56), Vector3(0.0, 90.0, 0.0), st_zone_tex, 0.80)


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


func _build_spatial_audio() -> void:
	if Engine.is_editor_hint():
		return
	if DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	var aud_specs: Array[Dictionary] = [
		{"name": "BShUConsoleHum", "path": PATH_AUDIO_HUM, "pos": Vector3(-10.50, FLOOR_Y + 1.2, -40.00), "db": -16.0, "dist": 14.0, "pitch": 0.96},
		{"name": "CCTVWallRelayBuzz", "path": PATH_AUDIO_RELAY, "pos": Vector3(-8.15, FLOOR_Y + 1.8, -45.60), "db": -18.0, "dist": 12.0, "pitch": 1.12},
		{"name": "BShUFluorescentBallastBuzz", "path": PATH_AUDIO_BALLAST, "pos": Vector3(-7.80, FLOOR_Y + 3.8, -37.00), "db": -21.0, "dist": 12.0, "pitch": 0.98},
		{"name": "SubfloorTurbineRumble", "path": PATH_AUDIO_SUBFLOOR, "pos": Vector3(-10.50, FLOOR_Y + 0.2, -40.00), "db": -24.0, "dist": 15.0, "pitch": 0.68},
		{"name": "ControlRoomDosimeterTick", "path": PATH_AUDIO_GEIGER, "pos": Vector3(-11.40, FLOOR_Y + 1.3, -42.45), "db": -25.0, "dist": 8.0, "pitch": 1.00},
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

	_add_box(root, "PlaqueBevelFrame", Vector3(pw + 0.032, ph + 0.032, 0.012), Vector3.ZERO, _mat_forged_steel)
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
	t_lbl.pixel_size = clampf(ph * 0.011, 0.00045, 0.0018)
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
		s_lbl.pixel_size = clampf(ph * 0.008, 0.00038, 0.0013)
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
		# Matched exactly by cctv_crt_monitor.gdshader OSD color-key!
		var osd_green: Color = Color(0.05, 0.96, 0.20, 1.0)
		var rec_red: Color = Color(0.98, 0.08, 0.08, 1.0)

		# Corner viewfinder brackets
		var pad: float = 8.0
		var bl: float = 16.0
		draw_line(Vector2(pad, pad), Vector2(pad + bl, pad), osd_green, 1.5)
		draw_line(Vector2(pad, pad), Vector2(pad, pad + bl), osd_green, 1.5)
		draw_line(Vector2(w - pad, pad), Vector2(w - pad - bl, pad), osd_green, 1.5)
		draw_line(Vector2(w - pad, pad), Vector2(w - pad, pad + bl), osd_green, 1.5)
		draw_line(Vector2(pad, h - pad), Vector2(pad + bl, h - pad), osd_green, 1.5)
		draw_line(Vector2(pad, h - pad), Vector2(pad, h - pad - bl), osd_green, 1.5)
		draw_line(Vector2(w - pad, h - pad), Vector2(w - pad - bl, h - pad), osd_green, 1.5)
		draw_line(Vector2(w - pad, h - pad), Vector2(w - pad, h - pad - bl), osd_green, 1.5)

		draw_string(f, Vector2(14.0, 22.0), "%s // %s" % [_cam_id, _cam_name], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, osd_green)
		var sec_tot: int = 23 + int(floor(_sim_t)) + _seed_idx * 7
		var mm: int = 23 + (sec_tot / 60)
		var ss: int = sec_tot % 60
		draw_string(f, Vector2(14.0, h - 13.0), "1984-04-26  01:%02d:%02d  CH%02d" % [mm, ss, _seed_idx + 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, osd_green)

		if (int(floor(_sim_t * 2.0)) + _seed_idx) % 2 == 0:
			draw_circle(Vector2(w - 44.0, 17.0), 4.2, rec_red)
			draw_string(f, Vector2(w - 36.0, 22.0), "REC", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, rec_red)


class _BShUDisplayDrawer extends Control:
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
		var is_amber: bool = _channel == 1 or _channel == 3
		var bg: Color = Color("#120c05") if is_amber else Color("#05120a")
		var fg: Color = Color("#ffb000") if is_amber else Color("#33ff66")
		var dim: Color = Color(fg.r * 0.38, fg.g * 0.38, fg.b * 0.38, 1.0)
		var warn: Color = Color("#ff2a2a")
		var f: Font = _font if _font != null else ThemeDB.fallback_font

		draw_rect(Rect2(0.0, 0.0, w, h), bg, true)
		var sy: float = 0.0
		while sy < h:
			draw_line(Vector2(0.0, sy), Vector2(w, sy), Color(0.0, 0.0, 0.0, 0.25), 1.0)
			sy += 4.0
		draw_rect(Rect2(6.0, 6.0, w - 12.0, h - 12.0), dim, false, 2.0)

		if _channel == 0:
			# Hero RBMK-1000 Core Fuel & Control Rod Channel Matrix (~200 backlit mosaic cells)
			draw_string(f, Vector2(20.0, 32.0), "RBMK-1000 ACTIVE ZONE  //  CH-24-41 NOMINAL", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, fg)
			var cx: float = w * 0.5
			var cy: float = h * 0.50
			draw_arc(Vector2(cx, cy), 178.0, 0.0, TAU, 48, dim, 2.5)
			var step_px: float = 19.0
			for gy: int in range(-8, 9):
				for gx: int in range(-8, 9):
					if gx * gx + gy * gy <= 72:
						var rx: float = cx + float(gx) * step_px - 6.0
						var ry: float = cy + float(gy) * step_px - 6.0
						var is_cr: bool = (abs(gx) % 3 == 0 and abs(gy) % 3 == 0)
						var is_hot: bool = (gx == 2 and gy == -1) or (gx == -3 and gy == 2)
						var c: Color = warn if is_hot else (Color("#ffb000") if is_cr else fg)
						draw_rect(Rect2(rx, ry, 12.0, 12.0), c, true)
			draw_string(f, Vector2(20.0, h - 22.0), "POWER: 1000 MW(t)  TEMP: 542 C  AZ-5 ARMED", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#e6dec3"))
		elif _channel == 1:
			# Turbine K-500 Steam & Condenser Loop Diagram
			draw_string(f, Vector2(18.0, 30.0), "TURBINE K-500  //  STEAM TELEMETRY", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, fg)
			var bars: Array[Array] = [
				["HP STEAM PRESS", 0.78, "6.4 MPa"],
				["K-500 ROTOR RPM", 0.92, "3000 RPM"],
				["CONDENSER VAC", 0.84, "94.2 kPa"],
				["OIL LUBRICATION", 0.70, "0.42 MPa"],
				["GEN BUS LOAD", 0.65, "485 MW"],
			]
			for bi: int in range(bars.size()):
				var y0: float = 70.0 + float(bi) * 58.0
				draw_string(f, Vector2(20.0, y0), str(bars[bi][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#e6dec3"))
				draw_rect(Rect2(20.0, y0 + 8.0, w - 40.0, 20.0), dim, false, 1.5)
				var frac: float = float(bars[bi][1]) + 0.03 * sin(_sim_t * 2.1 + float(bi))
				draw_rect(Rect2(23.0, y0 + 11.0, (w - 46.0) * frac, 14.0), fg, true)
				draw_string(f, Vector2(w - 110.0, y0), str(bars[bi][2]), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, fg)
		elif _channel == 2:
			# 6kV Electrical & GameState MW Rail Bus Diagram
			draw_string(f, Vector2(18.0, 30.0), "SECTOR 84 6kV RAILS  //  SHIFT BUS", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, fg)
			var c_mw: float = GameState.cooling_mw if is_instance_valid(GameState) else 40.0
			var d_mw: float = GameState.defense_mw if is_instance_valid(GameState) else 30.0
			var f_mw: float = GameState.facility_mw if is_instance_valid(GameState) else 30.0
			var rails: Array[Array] = [
				["COOLING RAIL MW", c_mw, Color("#33ff66")],
				["DEFENSE RAIL MW", d_mw, Color("#ffb000")],
				["FACILITY RAIL MW", f_mw, Color("#33ff66") if f_mw >= 15.0 else warn],
			]
			for ri: int in range(rails.size()):
				var ry0: float = 84.0 + float(ri) * 86.0
				var mv: float = float(rails[ri][1])
				draw_string(f, Vector2(20.0, ry0), "%s: %d MW" % [str(rails[ri][0]), int(mv)], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, rails[ri][2] as Color)
				draw_rect(Rect2(20.0, ry0 + 10.0, w - 40.0, 32.0), dim, false, 2.0)
				draw_rect(Rect2(24.0, ry0 + 14.0, (w - 48.0) * clampf(mv / 100.0, 0.04, 1.0), 24.0), rails[ri][2] as Color, true)
			draw_string(f, Vector2(20.0, h - 22.0), "ZERO-SUM LIMIT: 100 MW  //  GRID SYNC OK", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#e6dec3"))
		elif _channel == 3:
			draw_string(f, Vector2(14.0, 28.0), "TG-1 SYNCHROSCOPE", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, fg)
			draw_arc(Vector2(w * 0.5, h * 0.55), 48.0, 0.0, TAU, 28, fg, 2.0)
			var ang: float = _sim_t * 1.4
			draw_line(Vector2(w * 0.5, h * 0.55), Vector2(w * 0.5 + cos(ang) * 40.0, h * 0.55 + sin(ang) * 40.0), warn, 2.5)
			draw_string(f, Vector2(14.0, h - 16.0), "50.00 Hz  PHASE LOCK", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#e6dec3"))
		elif _channel == 4:
			draw_string(f, Vector2(14.0, 28.0), "K.O.M.R.A.D.-84 LINK", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, fg)
			draw_string(f, Vector2(14.0, 68.0), "> CORE STATUS: EXEMPLARY", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, fg)
			draw_string(f, Vector2(14.0, 96.0), "> RUMORS OF XENON: FALSE", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, fg)
			draw_string(f, Vector2(14.0, 124.0), "> MELTDOWN IS PROPAGANDA", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, warn if int(_sim_t * 2.0) % 2 == 0 else fg)
			draw_string(f, Vector2(14.0, h - 16.0), "MAINFRAME F3 UPLINK: ACTIVE", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#e6dec3"))
		else:
			draw_string(f, Vector2(14.0, 28.0), "CCTV MATRIX ROUTER", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, fg)
			for ci: int in range(4):
				var y_c: float = 56.0 + float(ci) * 28.0
				draw_string(f, Vector2(16.0, y_c), "CAM-%02d [ONLINE]   CAM-%02d [ONLINE]" % [ci + 1, ci + 5], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, fg)
			draw_string(f, Vector2(14.0, h - 16.0), "TAPE ARCHIVE: RECORDING", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#e6dec3"))
