class_name SovietGasStation3D
extends Node3D

## 1984 Soviet Gas Station ("АЗС №84") for Sector 84's Outer Taiga District.
## Features:
##   - 132-part Blender 5.3 canopy, brick pay-kiosk & twin 25,000L RGS-25 cisterns + twin 93-part NARA-27 pumps
##   - Authentic 2K CC0 PBR & Sector 84 weathered shaders: factory_brick masonry, soviet_machinery_enamel
##     chipped oil/rust metal, 2K rusty_metal_03 cistern steel, corrugated_iron_02 deck, dirty_concrete curbs
##   - Volumetric canopy sodium cones (1 aging ballast flicker), pulsing crimson cistern catwalk beacon,
##     cold steel-blue moonlight cistern rim, pay-kiosk interior desk glow, 6 distance-faded fuel/oil decals,
##     cold ground mist particles, and grounded "ПЕСОК" fire safety post w/ analytical Jolt proxies (trimesh=0)
##   - Preserves drivable lanes, Layer-2 FuelPumpTrigger_0..1 hooks, and zero-leak _exit_tree() cleanup.

const PATH_CANOPY_KIOSK_GLB: String = "res://assets/models/exterior/soviet_azs84_canopy_and_kiosk.glb"
const PATH_PUMP_GLB: String = "res://assets/models/exterior/soviet_fuel_pump_nara27.glb"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_VT323_FONT: String = "res://assets/fonts/VT323-Regular.ttf"
const PATH_PUMP_MOTOR_LOOP: String = "res://assets/audio/exterior/nara27_pump_motor_loop.wav"
const PATH_METER_BELL_DING: String = "res://assets/audio/exterior/nara27_meter_bell_ding.wav"

const PUMP_RATE_GRID_LPS: float = 4.0
const PUMP_RATE_TRICKLE_LPS: float = 1.2
const TRAY_LOCAL_OFFSETS: Array[Vector3] = [
	Vector3(-3.48, 0.18, 0.0),
	Vector3(3.48, 0.18, 0.0),
]

const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_BEAM_CONE_SHADER: String = "res://modules/exterior/shaders/searchlight_beam_cone.gdshader"
const PATH_STEAM_SHADER: String = "res://modules/turbine_hall/shaders/steam_plume_soft.gdshader"

const PATH_BRICK_DIFF: String = "res://assets/materials/polyhaven/factory_brick/factory_brick_diff_2k.png"
const PATH_BRICK_NOR: String = "res://assets/materials/polyhaven/factory_brick/factory_brick_nor_gl_2k.png"
const PATH_BRICK_ARM: String = "res://assets/materials/polyhaven/factory_brick/factory_brick_arm_2k.png"

const PATH_GREEN_METAL_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_METAL_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_METAL_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"

const PATH_PAINTED_METAL_DIFF: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_diff_2k.png"
const PATH_PAINTED_METAL_NOR: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_nor_gl_2k.png"
const PATH_PAINTED_METAL_ARM: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_arm_2k.png"

const PATH_RUST03_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_diff_2k.png"
const PATH_RUST03_NOR: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_nor_gl_2k.png"
const PATH_RUST03_ARM: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_arm_2k.png"

const PATH_CORR_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_CORR_NOR: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_CORR_ARM: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_arm_2k.png"

const PATH_DIRTY_CONC_DIFF: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_diff_2k.png"
const PATH_DIRTY_CONC_NOR: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_nor_gl_2k.png"
const PATH_DIRTY_CONC_ARM: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_arm_2k.png"

const PATH_WORN_CONC_NOR: String = "res://assets/materials/polyhaven/concrete_floor_worn_001/concrete_floor_worn_001_nor_gl_2k.png"
const PATH_WORN_CONC_ARM: String = "res://assets/materials/polyhaven/concrete_floor_worn_001/concrete_floor_worn_001_arm_2k.png"

const PUMP_LOCAL_OFFSETS: Array[Vector3] = [
	Vector3(-4.50, 0.18, 0.0),
	Vector3(4.50, 0.18, 0.0),
]

var _shared_mats: Dictionary = {}
var _static_body: StaticBody3D = null
var _proxy_count: int = 0
var _facility_lights: Array[Dictionary] = []
var _pump_triggers: Array[StaticBody3D] = []
var _tray_triggers: Array[StaticBody3D] = []
var _tray_anchors: Array[Marker3D] = []
var _tray_items: Array[Dictionary] = [{}, {}]
var _tray_visuals: Array[Dictionary] = [{}, {}]

var _pump_nodes: Array[Node3D] = []
var _pump_meter_vps: Array[SubViewport] = []
var _pump_meter_draws: Array[_Nara27MeterDrawControl] = []
var _pump_session_liters: Array[float] = [0.0, 0.0]
var _pump_active_timers: Array[float] = [0.0, 0.0]
var _pump_was_active: Array[bool] = [false, false]
var _pump_motor_players: Array[AudioStreamPlayer3D] = []
var _pump_bell_players: Array[AudioStreamPlayer3D] = []
var _pump_bell_stream: AudioStream = null
var _pump_motor_stream: AudioStream = null

var _owned_mats: Array[Material] = []
var _owned_shaders: Array[ShaderMaterial] = []
var _owned_textures: Array[Texture2D] = []
var _all_decals: Array[Decal] = []
var _mist_particles: Array[GPUParticles3D] = []
var _mist_shader: ShaderMaterial = null

var _cone_mats: Array[ShaderMaterial] = []
var _cone_meshes: Array[MeshInstance3D] = []
var _flicker_light: OmniLight3D = null
var _flicker_base_energy: float = 3.8
var _flicker_cone_mat: ShaderMaterial = null
var _flicker_cone_mesh: MeshInstance3D = null
var _cistern_beacon: OmniLight3D = null
var _cistern_beacon_mat: StandardMaterial3D = null

var _anim_time: float = 0.0
var _eng_font: Font = null
var _cyr_font: SystemFont = null


func setup_and_build(shared_mats: Dictionary) -> void:
	_shared_mats = shared_mats.duplicate()
	_rebuild_station()


func _exit_tree() -> void:
	for gp: GPUParticles3D in _mist_particles:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.process_material = null
			gp.draw_pass_1 = null
	_mist_particles.clear()
	if _mist_shader != null:
		_mist_shader.set_shader_parameter("billow_tex", null)
	_mist_shader = null

	for sm: ShaderMaterial in _owned_shaders:
		if sm != null:
			sm.set_shader_parameter("albedo_tex", null)
			sm.set_shader_parameter("normal_tex", null)
			sm.set_shader_parameter("arm_tex", null)
			sm.set_shader_parameter("rust_albedo_tex", null)
			sm.set_shader_parameter("billow_tex", null)
	_owned_shaders.clear()
	_cone_mats.clear()

	for cm: MeshInstance3D in _cone_meshes:
		if is_instance_valid(cm):
			cm.material_override = null
			cm.mesh = null
	_cone_meshes.clear()

	for d: Decal in _all_decals:
		if is_instance_valid(d):
			d.texture_albedo = null
			d.texture_orm = null
			d.texture_normal = null
	_all_decals.clear()

	for m: Material in _owned_mats:
		if m is StandardMaterial3D:
			var stm: StandardMaterial3D = m as StandardMaterial3D
			stm.albedo_texture = null
			stm.normal_texture = null
			stm.ao_texture = null
			stm.roughness_texture = null
			stm.emission_texture = null
	_owned_mats.clear()
	_owned_textures.clear()
	_facility_lights.clear()
	_pump_triggers.clear()
	_tray_triggers.clear()
	_tray_anchors.clear()
	for tvis: Dictionary in _tray_visuals:
		InventoryItemVisuals.cleanup_visual_dict(tvis)
	_tray_visuals = [{}, {}]
	_tray_items = [{}, {}]
	for vp: SubViewport in _pump_meter_vps:
		if is_instance_valid(vp):
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_pump_meter_vps.clear()
	_pump_meter_draws.clear()
	_pump_nodes.clear()
	for ap: AudioStreamPlayer3D in _pump_motor_players:
		if is_instance_valid(ap):
			ap.stop()
			ap.stream = null
	_pump_motor_players.clear()
	for bp: AudioStreamPlayer3D in _pump_bell_players:
		if is_instance_valid(bp):
			bp.stop()
			bp.stream = null
	_pump_bell_players.clear()
	_pump_bell_stream = null
	_pump_motor_stream = null
	_shared_mats.clear()
	_flicker_light = null
	_flicker_cone_mat = null
	_flicker_cone_mesh = null
	_cistern_beacon = null
	_cistern_beacon_mat = null
	_static_body = null
	_eng_font = null
	_cyr_font = null


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_pump_positions() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for lp: Vector3 in PUMP_LOCAL_OFFSETS:
		out.append(global_transform * lp)
	return out


func get_jerrycan_spawn_positions() -> Array[Vector3]:
	return [
		global_transform * Vector3(0.0, 0.18, 0.0),
		global_transform * Vector3(-2.60, 0.18, 0.0),
	]


func update_runtime(facility_mw: float, delta: float = 0.0) -> void:
	_anim_time += delta
	var mw_scale: float = 1.0
	if facility_mw <= 0.5:
		mw_scale = 0.04
	elif facility_mw < 25.0:
		mw_scale = lerpf(0.28, 1.0, facility_mw / 25.0)
	for entry: Dictionary in _facility_lights:
		var lt: Light3D = entry.get("light") as Light3D
		var base_e: float = float(entry.get("base", 1.0))
		if is_instance_valid(lt):
			lt.light_energy = base_e * mw_scale

	var flicker: float = 0.88
	if not GameState.qa_smoke_mode:
		var w1: float = 0.5 + 0.5 * sin(_anim_time * 3.7 + sin(_anim_time * 9.4) * 0.65)
		var sag: float = 0.24 if sin(_anim_time * 2.5 + cos(_anim_time * 6.1)) > 0.90 else 1.0
		flicker = clampf(lerpf(0.58, 1.0, w1) * sag, 0.18, 1.0)
	if is_instance_valid(_flicker_light):
		_flicker_light.light_energy = _flicker_base_energy * mw_scale * flicker
	if _flicker_cone_mat != null:
		_flicker_cone_mat.set_shader_parameter("beam_intensity", 0.044 * mw_scale * flicker)
	if is_instance_valid(_flicker_cone_mesh):
		_flicker_cone_mesh.visible = (mw_scale * flicker) > 0.12

	for c_mat: ShaderMaterial in _cone_mats:
		if c_mat != null:
			c_mat.set_shader_parameter("beam_intensity", 0.044 * mw_scale)
	for cm: MeshInstance3D in _cone_meshes:
		if is_instance_valid(cm):
			cm.visible = mw_scale > 0.10

	var b_pulse: float = 0.94 if GameState.qa_smoke_mode else (0.28 + 0.72 * (0.5 + 0.5 * sin(_anim_time * 4.4)))
	if is_instance_valid(_cistern_beacon):
		_cistern_beacon.light_energy = 6.8 * b_pulse
	if _cistern_beacon_mat != null:
		_cistern_beacon_mat.emission_energy_multiplier = 3.2 * b_pulse

	var is_trickle: bool = facility_mw <= 0.5
	for pi: int in range(2):
		if _pump_active_timers[pi] > 0.0:
			_pump_active_timers[pi] = maxf(0.0, _pump_active_timers[pi] - delta)
		var active_now: bool = _pump_active_timers[pi] > 0.0
		if active_now != _pump_was_active[pi]:
			_pump_was_active[pi] = active_now
			SignalBus.gas_pump_dispense_changed.emit(pi, active_now, _pump_session_liters[pi])
		_refresh_pump_meter(pi, active_now, is_trickle)
		if pi < _pump_motor_players.size() and is_instance_valid(_pump_motor_players[pi]):
			var mp: AudioStreamPlayer3D = _pump_motor_players[pi]
			if active_now and not is_trickle:
				if not mp.playing and mp.stream != null:
					mp.play()
			else:
				if mp.playing:
					mp.stop()


func get_pump_rate_lps() -> float:
	return PUMP_RATE_GRID_LPS if GameState.facility_mw > 0.5 else PUMP_RATE_TRICKLE_LPS


func get_pump_world_position(pump_id: int) -> Vector3:
	var idx: int = clampi(pump_id, 0, PUMP_LOCAL_OFFSETS.size() - 1)
	return global_transform * PUMP_LOCAL_OFFSETS[idx]


func get_tray_world_position(tray_idx: int) -> Vector3:
	var idx: int = clampi(tray_idx, 0, TRAY_LOCAL_OFFSETS.size() - 1)
	return global_transform * (TRAY_LOCAL_OFFSETS[idx] + Vector3(0.0, 0.22, 0.0))


func get_pump_session_liters(pump_id: int) -> float:
	if pump_id < 0 or pump_id >= _pump_session_liters.size():
		return 0.0
	return _pump_session_liters[pump_id]


func dispense_fuel(pump_id: int, delta_sec: float, target_room_l: float) -> float:
	if pump_id < 0 or pump_id >= 2 or delta_sec <= 0.0 or target_room_l <= 0.0001:
		return 0.0
	var rate: float = get_pump_rate_lps()
	var poured: float = minf(rate * delta_sec, target_room_l)
	if poured <= 0.0:
		return 0.0

	var prev_liters: float = _pump_session_liters[pump_id]
	var new_liters: float = prev_liters + poured
	_pump_session_liters[pump_id] = new_liters
	_pump_active_timers[pump_id] = 0.16
	var was_active: bool = _pump_was_active[pump_id]
	_pump_was_active[pump_id] = true

	var is_trickle: bool = GameState.facility_mw <= 0.5
	_refresh_pump_meter(pump_id, true, is_trickle)
	if not was_active:
		SignalBus.gas_pump_dispense_changed.emit(pump_id, true, new_liters)

	if int(floor(new_liters)) > int(floor(prev_liters)):
		_play_pump_bell(pump_id)

	return poured


func place_jerrycan_on_tray(tray_idx: int, item_data: InventoryItemData, item_state: Dictionary) -> bool:
	if tray_idx < 0 or tray_idx >= 2 or item_data == null:
		return false
	if not _tray_items[tray_idx].is_empty():
		return false
	_tray_items[tray_idx] = {
		"item": item_data,
		"state": item_state.duplicate(true),
	}
	_refresh_tray_visual(tray_idx)
	return true


func get_tray_jerrycan(tray_idx: int) -> Dictionary:
	if tray_idx < 0 or tray_idx >= 2:
		return {}
	return _tray_items[tray_idx]


func set_tray_jerrycan_liters(tray_idx: int, liters: float) -> void:
	if tray_idx < 0 or tray_idx >= 2:
		return
	var entry: Dictionary = _tray_items[tray_idx]
	if entry.is_empty():
		return
	var st: Dictionary = entry.get("state", {}) as Dictionary
	var clamped: float = clampf(liters, 0.0, GameState.JERRYCAN_FUEL_CAPACITY_L)
	st["fuel_liters"] = clamped
	entry["state"] = st
	_tray_items[tray_idx] = entry
	InventoryItemVisuals.update_jerrycan_visual_fuel(_tray_visuals[tray_idx], clamped)
	SignalBus.jerrycan_fuel_changed.emit(clamped, GameState.JERRYCAN_FUEL_CAPACITY_L)


func take_jerrycan_from_tray(tray_idx: int) -> Dictionary:
	if tray_idx < 0 or tray_idx >= 2:
		return {}
	var entry: Dictionary = _tray_items[tray_idx]
	if entry.is_empty():
		return {}
	var out: Dictionary = {
		"item": entry.get("item"),
		"state": (entry.get("state", {}) as Dictionary).duplicate(true),
	}
	_tray_items[tray_idx] = {}
	_refresh_tray_visual(tray_idx)
	return out


func find_nearby_lada(pump_id: int, max_dist_m: float = 3.6) -> Lada2106Vehicle3D:
	if not is_inside_tree():
		return null
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	var pump_pos: Vector3 = get_pump_world_position(pump_id)
	var best_lada: Lada2106Vehicle3D = null
	var best_d: float = max_dist_m
	for node: Node in tree.get_nodes_in_group("lada_vehicle_3d"):
		var lada: Lada2106Vehicle3D = node as Lada2106Vehicle3D
		if lada == null or not is_instance_valid(lada):
			continue
		var d_center: float = pump_pos.distance_to(lada.global_position)
		var d_cap: float = pump_pos.distance_to(lada.get_fuel_cap_world_position())
		var d_min: float = minf(d_center, d_cap)
		if d_min <= best_d:
			best_d = d_min
			best_lada = lada
	return best_lada


func _rebuild_station() -> void:
	_facility_lights.clear()
	_pump_triggers.clear()
	_tray_triggers.clear()
	_tray_anchors.clear()
	_pump_nodes.clear()
	_pump_meter_vps.clear()
	_pump_meter_draws.clear()
	_pump_motor_players.clear()
	_pump_bell_players.clear()
	_cone_mats.clear()
	_cone_meshes.clear()
	_all_decals.clear()
	_mist_particles.clear()
	_proxy_count = 0

	var mat_asphalt: Material = _shared_mats.get("asphalt_road") as Material
	var mat_curb: Material = _shared_mats.get("curb") as Material
	var mat_conc: Material = _shared_mats.get("concrete_dark") as Material
	if mat_conc == null:
		mat_conc = _make_std("AZSConcDark", Color("#323532"), 0.0, 0.90)
	if mat_asphalt == null:
		mat_asphalt = mat_conc
	if mat_curb == null:
		mat_curb = _make_std("AZSCurbFallback", Color("#4a4c49"), 0.0, 0.88)

	_static_body = StaticBody3D.new()
	_static_body.name = "AZS84StaticBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	# 1. Paved Asphalt Forecourt Apron (44m x 30m, East/West drive-through lanes open & flush!)
	_add_box(self, "AZSForecourtApron", Vector3(44.0, 0.035, 30.0), Vector3(0.0, 0.012, 0.0), mat_asphalt)
	_add_box_proxy("AZSForecourtFloorProxy", Vector3(44.0, 0.24, 30.0), Vector3(0.0, -0.105, 0.0))
	_add_box(self, "AZSSouthCurb", Vector3(44.2, 0.16, 0.30), Vector3(0.0, 0.08, 15.05), mat_curb)
	_add_box(self, "AZSNorthCurb", Vector3(44.2, 0.16, 0.30), Vector3(0.0, 0.08, -15.05), mat_curb)

	# Weathered, muted amber drive-through lane markings w/ 2K concrete normal breakup (never flat neon paint)
	var mat_line: StandardMaterial3D = _make_std("AZSLanePaint", Color("#9e7322"), 0.02, 0.86)
	mat_line.uv1_triplanar = true
	mat_line.uv1_scale = Vector3(0.45, 0.45, 0.45)
	if ResourceLoader.exists(PATH_WORN_CONC_NOR):
		var lnor: Texture2D = load(PATH_WORN_CONC_NOR) as Texture2D
		mat_line.normal_enabled = true
		mat_line.normal_texture = lnor
		mat_line.normal_scale = 0.85
		_owned_textures.append(lnor)
	if ResourceLoader.exists(PATH_WORN_CONC_ARM):
		var larm: Texture2D = load(PATH_WORN_CONC_ARM) as Texture2D
		mat_line.roughness_texture = larm
		mat_line.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		_owned_textures.append(larm)
	for lz: float in [-3.40, 3.40]:
		_add_box(self, "AZSLaneStripe_%d" % int(lz * 10.0), Vector3(24.0, 0.012, 0.14), Vector3(0.0, 0.032, lz), mat_line)

	# 2. 132-Part Blender 5.3 Canopy, Brick Pay-Kiosk & Twin 25,000L RGS-25 Cisterns
	var slot_map: Dictionary = _build_glb_slot_map(mat_conc)
	if ResourceLoader.exists(PATH_CANOPY_KIOSK_GLB):
		var ps_c: PackedScene = load(PATH_CANOPY_KIOSK_GLB) as PackedScene
		if ps_c != null:
			var inst_c: Node3D = ps_c.instantiate() as Node3D
			if inst_c != null:
				inst_c.name = "AZS84CanopyAndKioskGLB"
				add_child(inst_c)
				_apply_slot_materials(inst_c, slot_map)

	# 3. Twin 93-Part NARA-27 Mechanical Fuel Pumps on Central Island
	if ResourceLoader.exists(PATH_PUMP_GLB):
		var ps_p: PackedScene = load(PATH_PUMP_GLB) as PackedScene
		if ps_p != null:
			for pi: int in range(PUMP_LOCAL_OFFSETS.size()):
				var p_inst: Node3D = ps_p.instantiate() as Node3D
				if p_inst != null:
					p_inst.name = "FuelPumpNara27_%d" % pi
					p_inst.position = PUMP_LOCAL_OFFSETS[pi]
					add_child(p_inst)
					_apply_slot_materials(p_inst, slot_map)
					_pump_nodes.append(p_inst)

	# 4. Grounded Soviet Fire Safety Post ("ПОЖАРНЫЙ ЩИТ / ПЕСОК") beside Kiosk West Corner (-4.80, 0.02, 9.40)
	_build_fire_safety_post(slot_map)

	# 5. Analytical Jolt BoxShape3D Proxies (both drive-through lanes clear for Lada & central island top clear for trays/jerrycans!)
	for sx: float in [-7.20, 7.20]:
		for sz: float in [-4.20, 4.20]:
			_add_box_proxy("CanopyColProxy_%d_%d" % [int(sx), int(sz)], Vector3(0.76, 4.50, 0.76), Vector3(sx, 2.25, sz))
	_add_box_proxy("CanopyRoofProxy", Vector3(18.82, 1.12, 10.82), Vector3(0.0, 5.10, 0.0))
	_add_box_proxy("CentralFuelIslandDeckProxy", Vector3(12.20, 0.18, 1.24), Vector3(0.0, 0.09, 0.0))
	for pi_p: int in range(PUMP_LOCAL_OFFSETS.size()):
		_add_box_proxy("FuelPumpBodyProxy_%d" % pi_p, Vector3(0.96, 1.86, 0.62), PUMP_LOCAL_OFFSETS[pi_p] + Vector3(0.0, 0.93, 0.0))
	_add_box_proxy("OperatorKioskProxy", Vector3(6.72, 3.60, 4.52), Vector3(0.0, 1.80, 11.50))
	_add_box_proxy("TwinFuelCisternsProxy", Vector3(7.60, 4.10, 7.60), Vector3(16.00, 2.05, 10.50))
	_add_box_proxy("PriceTotemProxy", Vector3(1.15, 3.10, 0.36), Vector3(4.65, 1.55, 9.60))
	_add_box_proxy("FireSandBoxProxy", Vector3(1.30, 1.20, 0.85), Vector3(-4.80, 0.60, 9.40))

	# 6. Layer-2 Pump Trigger Boxes & Grounded Refill Trays for Refueling Interaction
	for ti: int in range(PUMP_LOCAL_OFFSETS.size()):
		var sb: StaticBody3D = StaticBody3D.new()
		sb.name = "FuelPumpTrigger_%d" % ti
		sb.collision_layer = 2
		sb.collision_mask = 0
		sb.position = PUMP_LOCAL_OFFSETS[ti] + Vector3(0.0, 0.92, 0.0)
		sb.set_meta("fuel_pump_id", ti)
		sb.set_meta("fuel_grade", "AI-76")
		sb.set_meta("gas_station", self)
		add_child(sb)
		var tcs: CollisionShape3D = CollisionShape3D.new()
		var tbs: BoxShape3D = BoxShape3D.new()
		tbs.size = Vector3(1.18, 1.92, 0.86)
		tcs.shape = tbs
		sb.add_child(tcs)
		_pump_triggers.append(sb)
		_proxy_count += 1

	_build_pump_refill_trays(slot_map)
	_build_nara27_live_meters()
	_setup_pump_audio()

	# 7. Signage for canopy, kiosk, cisterns, price totem & NARA-27 pumps is baked flush into the GLBs.

	# 8. Atmospheric Forecourt Oil/Fuel Spill Decals, Volumetric Sodium Cones, Cistern Rim & Cold Mist
	_build_forecourt_oil_decals()
	_build_station_lighting_and_atmosphere(slot_map)
	_build_forecourt_mist_banks()


func _build_fire_safety_post(slot_map: Dictionary) -> void:
	var post: Node3D = Node3D.new()
	post.name = "AZSFireSafetyPost"
	post.position = Vector3(-4.80, 0.02, 9.40)
	add_child(post)

	var mat_red: Material = slot_map.get("alarm_red") as Material
	var mat_steel: Material = slot_map.get("forged_steel") as Material
	var mat_brass: Material = slot_map.get("brass") as Material
	var mat_plaque: Material = slot_map.get("plaque_pad") as Material

	_add_box(post, "SandBoxBody", Vector3(1.15, 0.68, 0.70), Vector3(0.0, 0.34, 0.0), mat_red)
	_add_box(post, "SandBoxLid", Vector3(1.20, 0.07, 0.76), Vector3(0.0, 0.72, 0.0), mat_red, Vector3(8.0, 0.0, 0.0))
	_add_box(post, "SandBoxSkidL", Vector3(0.10, 0.06, 0.68), Vector3(-0.48, 0.03, 0.0), mat_steel)
	_add_box(post, "SandBoxSkidR", Vector3(0.10, 0.06, 0.68), Vector3(0.48, 0.03, 0.0), mat_steel)
	_add_box(post, "FireSignBacking", Vector3(0.92, 0.28, 0.04), Vector3(0.0, 0.42, -0.36), mat_plaque)
	_add_flush_sign(post, "FirePostPlaque", Vector3(0.0, 0.42, -0.39), Vector3(0.0, 180.0, 0.0), 0.86, 0.25, "FIRE POST - SAND", "ПЕСОК • ОГНЕОПАСНО", Color("#ffb000"))

	for ex_x: float in [-0.24, 0.24]:
		var cyl_m: CylinderMesh = CylinderMesh.new()
		cyl_m.top_radius = 0.085
		cyl_m.bottom_radius = 0.085
		cyl_m.height = 0.56
		cyl_m.radial_segments = 14
		var c_mi: MeshInstance3D = MeshInstance3D.new()
		c_mi.name = "OU5Extinguisher_%d" % int(ex_x * 100.0)
		c_mi.mesh = cyl_m
		c_mi.material_override = mat_red
		c_mi.position = Vector3(ex_x, 0.98, 0.14)
		post.add_child(c_mi)

		var noz_m: CylinderMesh = CylinderMesh.new()
		noz_m.top_radius = 0.032
		noz_m.bottom_radius = 0.045
		noz_m.height = 0.12
		noz_m.radial_segments = 10
		var n_mi: MeshInstance3D = MeshInstance3D.new()
		n_mi.name = "OU5Valve_%d" % int(ex_x * 100.0)
		n_mi.mesh = noz_m
		n_mi.material_override = mat_brass
		n_mi.position = Vector3(ex_x, 1.30, 0.14)
		post.add_child(n_mi)


func _build_forecourt_oil_decals() -> void:
	var stain_tex: ImageTexture = _make_radial_oil_decal_texture()
	_owned_textures.append(stain_tex)
	var stains: Array[Array] = [
		["PumpSpillN_0", Vector3(-4.50, 0.03, -1.65), Vector3(2.8, 0.5, 2.4), 14.0, 0.72],
		["PumpSpillS_0", Vector3(-4.50, 0.03, 1.85), Vector3(3.1, 0.5, 2.5), -22.0, 0.76],
		["PumpSpillN_1", Vector3(4.50, 0.03, -1.70), Vector3(2.6, 0.5, 2.2), 38.0, 0.68],
		["PumpSpillS_1", Vector3(4.50, 0.03, 1.75), Vector3(2.9, 0.5, 2.3), -9.0, 0.74],
		["CisternManifoldSeep", Vector3(15.80, 0.03, 6.90), Vector3(4.6, 0.5, 3.2), 6.0, 0.80],
		["ForecourtRutStain", Vector3(-11.20, 0.03, -2.40), Vector3(4.2, 0.5, 2.0), 4.0, 0.62],
	]
	for st: Array in stains:
		var d: Decal = Decal.new()
		d.name = str(st[0])
		d.position = st[1] as Vector3
		d.size = st[2] as Vector3
		d.rotation_degrees = Vector3(0.0, float(st[3]), 0.0)
		d.texture_albedo = stain_tex
		d.albedo_mix = float(st[4])
		d.normal_fade = 0.45
		d.upper_fade = 0.15
		d.lower_fade = 0.15
		d.distance_fade_enabled = true
		d.distance_fade_begin = 68.0
		d.distance_fade_length = 18.0
		add_child(d)
		_all_decals.append(d)


func _build_station_lighting_and_atmosphere(slot_map: Dictionary) -> void:
	# Canopy Fascia Sign Wash Lights (North/South + West road approach wash)
	for fz_s: float in [-7.20, 7.20]:
		var sign_lt: OmniLight3D = OmniLight3D.new()
		sign_lt.name = "AZSFasciaWash_%d" % int(fz_s * 10.0)
		sign_lt.position = Vector3(0.0, 5.30, fz_s)
		sign_lt.light_color = Color("#ffcf8a")
		sign_lt.light_energy = 4.6
		sign_lt.omni_range = 12.5
		sign_lt.shadow_enabled = false
		sign_lt.distance_fade_enabled = true
		sign_lt.distance_fade_begin = 210.0
		sign_lt.distance_fade_length = 45.0
		add_child(sign_lt)
		_facility_lights.append({"light": sign_lt, "base": 4.6})

	var west_wash: OmniLight3D = OmniLight3D.new()
	west_wash.name = "AZSFasciaWashWest"
	west_wash.position = Vector3(-11.40, 5.25, 0.0)
	west_wash.light_color = Color("#ffd598")
	west_wash.light_energy = 3.6
	west_wash.omni_range = 11.5
	west_wash.shadow_enabled = false
	west_wash.distance_fade_enabled = true
	west_wash.distance_fade_begin = 210.0
	west_wash.distance_fade_length = 45.0
	add_child(west_wash)
	_facility_lights.append({"light": west_wash, "base": 3.6})

	# Hero Canopy Overhead Shadow-Casting Sodium Pool
	var hero_spot: SpotLight3D = SpotLight3D.new()
	hero_spot.name = "AZSCanopyHeroSpot"
	hero_spot.position = Vector3(0.0, 4.32, 0.0)
	hero_spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	hero_spot.light_color = Color("#ffbf70")
	hero_spot.light_energy = 12.2
	hero_spot.spot_range = 24.0
	hero_spot.spot_angle = 68.0
	hero_spot.spot_attenuation = 1.22
	hero_spot.shadow_enabled = true
	hero_spot.shadow_bias = 0.06
	hero_spot.distance_fade_enabled = true
	hero_spot.distance_fade_begin = 180.0
	hero_spot.distance_fade_shadow = 68.0
	hero_spot.distance_fade_length = 40.0
	add_child(hero_spot)
	_facility_lights.append({"light": hero_spot, "base": 12.2})

	# 4 Volumetric Sodium Cones under Canopy Luminaires (X = +/-5.4, Z = +/-1.95; NW corner ballast flickers!)
	var cone_sh: Shader = load(PATH_BEAM_CONE_SHADER) as Shader if ResourceLoader.exists(PATH_BEAM_CONE_SHADER) else null
	var cone_mesh: ArrayMesh = ExteriorCompound3D._build_beam_frustum_mesh(0.28, 3.25, 4.32, 18)
	var steady_cone_mat: ShaderMaterial = null
	if cone_sh != null:
		steady_cone_mat = _make_beam_cone_shader(cone_sh, 2.2)
		_cone_mats.append(steady_cone_mat)
		_flicker_cone_mat = _make_beam_cone_shader(cone_sh, 5.7)

	for lx: float in [-5.40, 5.40]:
		for lz: float in [-1.95, 1.95]:
			var is_flicker: bool = lx < 0.0 and lz < 0.0
			var fill: OmniLight3D = OmniLight3D.new()
			fill.name = "AZSCanopyFill_%d_%d" % [int(lx * 10.0), int(lz * 10.0)]
			fill.position = Vector3(lx, 4.22, lz)
			fill.light_color = Color("#ffcf8a")
			fill.light_energy = 3.6 if is_flicker else 2.2
			fill.omni_range = 12.5
			fill.shadow_enabled = false
			fill.distance_fade_enabled = true
			fill.distance_fade_begin = 220.0
			fill.distance_fade_length = 45.0
			add_child(fill)
			if is_flicker:
				_flicker_light = fill
				_flicker_base_energy = 3.6
			else:
				_facility_lights.append({"light": fill, "base": 2.2})

			if cone_sh != null:
				var cmi: MeshInstance3D = MeshInstance3D.new()
				cmi.name = "AZSCanopyCone_%d_%d" % [int(lx * 10.0), int(lz * 10.0)]
				cmi.mesh = cone_mesh
				cmi.material_override = _flicker_cone_mat if is_flicker else steady_cone_mat
				cmi.position = Vector3(lx, 4.35, lz)
				cmi.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
				cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(cmi)
				if is_flicker:
					_flicker_cone_mesh = cmi
				else:
					_cone_meshes.append(cmi)

	# Pay-Kiosk Warm Interior Glow & Side Doorway Bulkhead Lamp
	var kiosk_lt: OmniLight3D = OmniLight3D.new()
	kiosk_lt.name = "AZSKioskWindowGlow"
	kiosk_lt.position = Vector3(0.0, 2.25, 8.85)
	kiosk_lt.light_color = Color("#ffb668")
	kiosk_lt.light_energy = 3.6
	kiosk_lt.omni_range = 11.0
	kiosk_lt.shadow_enabled = false
	kiosk_lt.distance_fade_enabled = true
	kiosk_lt.distance_fade_begin = 210.0
	kiosk_lt.distance_fade_length = 45.0
	add_child(kiosk_lt)
	_facility_lights.append({"light": kiosk_lt, "base": 3.6})

	var kiosk_door_lt: OmniLight3D = OmniLight3D.new()
	kiosk_door_lt.name = "AZSKioskSideBulkhead"
	kiosk_door_lt.position = Vector3(-3.85, 2.55, 11.40)
	kiosk_door_lt.light_color = Color("#ff9c42")
	kiosk_door_lt.light_energy = 3.4
	kiosk_door_lt.omni_range = 8.5
	kiosk_door_lt.shadow_enabled = false
	kiosk_door_lt.distance_fade_enabled = true
	kiosk_door_lt.distance_fade_begin = 210.0
	kiosk_door_lt.distance_fade_length = 45.0
	add_child(kiosk_door_lt)
	_facility_lights.append({"light": kiosk_door_lt, "base": 3.4})

	# Twin RGS-25 Cistern Yard Sodium Flood + Cold Moonlight Rim + Catwalk Crimson Beacon
	var tank_lt: SpotLight3D = SpotLight3D.new()
	tank_lt.name = "AZSCisternYardFlood"
	tank_lt.light_color = Color("#ffbe72")
	tank_lt.light_energy = 26.0
	tank_lt.spot_range = 25.0
	tank_lt.spot_angle = 62.0
	tank_lt.spot_attenuation = 1.15
	tank_lt.shadow_enabled = false
	tank_lt.distance_fade_enabled = true
	tank_lt.distance_fade_begin = 220.0
	tank_lt.distance_fade_length = 45.0
	add_child(tank_lt)
	tank_lt.look_at_from_position(Vector3(10.80, 5.20, 4.60), Vector3(16.20, 1.85, 10.60), Vector3.UP)
	_facility_lights.append({"light": tank_lt, "base": 26.0})

	var tank_rim: SpotLight3D = SpotLight3D.new()
	tank_rim.name = "AZSCisternMoonRim"
	tank_rim.light_color = Color("#7ba6d4")
	tank_rim.light_energy = 15.0
	tank_rim.spot_range = 26.0
	tank_rim.spot_angle = 58.0
	tank_rim.spot_attenuation = 1.15
	tank_rim.shadow_enabled = false
	tank_rim.distance_fade_enabled = true
	tank_rim.distance_fade_begin = 220.0
	tank_rim.distance_fade_length = 45.0
	add_child(tank_rim)
	tank_rim.look_at_from_position(Vector3(23.50, 6.40, 16.50), Vector3(15.50, 2.20, 9.80), Vector3.UP)
	_facility_lights.append({"light": tank_rim, "base": 15.0})

	# Physical Catwalk Crimson Hazard Beacon atop RGS-25 Tanks
	var mat_steel: Material = slot_map.get("forged_steel") as Material
	_cistern_beacon_mat = _make_emissive("AZSCisternBeaconRed", Color("#ff4636"), Color("#ff2a2a"), 3.2)
	_add_box(self, "CisternBeaconBase", Vector3(0.22, 0.14, 0.22), Vector3(16.00, 3.92, 7.65), mat_steel)
	var b_cyl: CylinderMesh = CylinderMesh.new()
	b_cyl.top_radius = 0.085
	b_cyl.bottom_radius = 0.095
	b_cyl.height = 0.22
	b_cyl.radial_segments = 14
	var b_mi: MeshInstance3D = MeshInstance3D.new()
	b_mi.name = "CisternBeaconDome"
	b_mi.mesh = b_cyl
	b_mi.material_override = _cistern_beacon_mat
	b_mi.position = Vector3(16.00, 4.10, 7.65)
	add_child(b_mi)

	_cistern_beacon = OmniLight3D.new()
	_cistern_beacon.name = "AZSCisternHazardBeacon"
	_cistern_beacon.position = Vector3(16.00, 4.24, 7.65)
	_cistern_beacon.light_color = Color("#ff2a2a")
	_cistern_beacon.light_energy = 6.8
	_cistern_beacon.omni_range = 12.0
	_cistern_beacon.omni_attenuation = 1.45
	_cistern_beacon.shadow_enabled = false
	_cistern_beacon.distance_fade_enabled = true
	_cistern_beacon.distance_fade_begin = 220.0
	_cistern_beacon.distance_fade_length = 45.0
	add_child(_cistern_beacon)


func _build_forecourt_mist_banks() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var st_sh: Shader = load(PATH_STEAM_SHADER) as Shader if ResourceLoader.exists(PATH_STEAM_SHADER) else null
	var b_tex: Texture2D = Sector84Volumetrics.load_steam_billow_tex() if st_sh != null else null
	if st_sh == null or b_tex == null:
		return

	_mist_shader = ShaderMaterial.new()
	_mist_shader.shader = st_sh
	_mist_shader.set_shader_parameter("billow_tex", b_tex)
	_mist_shader.set_shader_parameter("steam_color_core", Color("#8aa6c2"))
	_mist_shader.set_shader_parameter("steam_color_edge", Color("#3a4d62"))
	_mist_shader.set_shader_parameter("ambient_floor_color", Color("#172330"))
	_mist_shader.set_shader_parameter("density_multiplier", 0.24)
	_mist_shader.set_shader_parameter("max_alpha", 0.14)
	_mist_shader.set_shader_parameter("near_fade_start", 2.0)
	_mist_shader.set_shader_parameter("near_fade_end", 6.5)
	_mist_shader.set_shader_parameter("tex_scale", 0.65)
	_owned_shaders.append(_mist_shader)
	_owned_mats.append(_mist_shader)

	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.24, 0.72, 1.0])
	grad.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.75), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0)])
	var ramp: GradientTexture1D = GradientTexture1D.new()
	ramp.gradient = grad

	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(1.0, 1.0)
	quad.material = _mist_shader

	for m_pos: Array in [
		["AZSMistCisterns", Vector3(13.5, 0.95, 11.2)],
		["AZSMistForecourt", Vector3(-11.0, 0.90, -8.5)],
	]:
		var gp: GPUParticles3D = GPUParticles3D.new()
		gp.name = str(m_pos[0])
		gp.position = m_pos[1] as Vector3
		gp.amount = 8
		gp.lifetime = 9.0
		gp.preprocess = 6.0
		gp.visibility_aabb = AABB(Vector3(-12.0, -2.0, -12.0), Vector3(24.0, 8.0, 24.0))
		var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(6.5, 0.45, 5.5)
		pm.direction = Vector3(0.7, 0.04, 0.2)
		pm.spread = 25.0
		pm.initial_velocity_min = 0.25
		pm.initial_velocity_max = 0.65
		pm.gravity = Vector3(0.0, 0.01, 0.0)
		pm.scale_min = 6.5
		pm.scale_max = 9.5
		pm.color_ramp = ramp
		pm.anim_offset_min = 0.0
		pm.anim_offset_max = 1.0
		gp.process_material = pm
		gp.draw_pass_1 = quad
		add_child(gp)
		_mist_particles.append(gp)


func _make_beam_cone_shader(sh: Shader, seed_val: float) -> ShaderMaterial:
	var cm: ShaderMaterial = ShaderMaterial.new()
	cm.shader = sh
	cm.set_shader_parameter("beam_color", Color("#f2a246"))
	cm.set_shader_parameter("beam_core_color", Color("#ffd594"))
	cm.set_shader_parameter("beam_intensity", 0.044)
	cm.set_shader_parameter("edge_falloff", 2.35)
	cm.set_shader_parameter("entry_fade_end", 0.08)
	cm.set_shader_parameter("length_falloff", 1.55)
	cm.set_shader_parameter("depth_fade_distance", 1.2)
	cm.set_shader_parameter("near_fade_start", 0.6)
	cm.set_shader_parameter("near_fade_end", 2.0)
	cm.set_shader_parameter("haze_drift_speed", 0.045)
	cm.set_shader_parameter("beam_seed", seed_val)
	_owned_shaders.append(cm)
	_owned_mats.append(cm)
	return cm


func _build_glb_slot_map(mat_conc: Material) -> Dictionary:
	var enamel_sh: Shader = load(PATH_ENAMEL_SHADER) as Shader if ResourceLoader.exists(PATH_ENAMEL_SHADER) else null

	var mat_brick: StandardMaterial3D = _make_textured_std(
		"AZSBrick2K", Color("#c4a692"), 0.0, 0.90,
		PATH_BRICK_DIFF, PATH_BRICK_NOR, PATH_BRICK_ARM, Vector3(0.45, 0.45, 0.45), 1.25
	)
	var mat_cistern_rust: StandardMaterial3D = _make_textured_std(
		"AZSRustCistern2K", Color("#7e5a46"), 0.42, 0.78,
		PATH_RUST03_DIFF, PATH_RUST03_NOR, PATH_RUST03_ARM, Vector3(0.38, 0.38, 0.38), 1.35
	)
	var mat_cistern_steel: StandardMaterial3D = _make_textured_std(
		"AZSCisternSteel2K", Color("#b4bac0"), 0.50, 0.58,
		PATH_RUST03_DIFF, PATH_RUST03_NOR, PATH_RUST03_ARM, Vector3(0.42, 0.42, 0.42), 1.05
	)
	var mat_corr: StandardMaterial3D = _make_textured_std(
		"AZSClad2K", Color("#56605c"), 0.52, 0.58,
		PATH_CORR_DIFF, PATH_CORR_NOR, PATH_CORR_ARM, Vector3(0.48, 0.48, 0.48), 1.20
	)
	var mat_precast: StandardMaterial3D = _make_textured_std(
		"AZSPrecast2K", Color("#686c68"), 0.0, 0.90,
		PATH_DIRTY_CONC_DIFF, PATH_DIRTY_CONC_NOR, PATH_DIRTY_CONC_ARM, Vector3(0.45, 0.45, 0.45), 1.15
	)

	var mat_cream: Material = _make_weathered_enamel(
		enamel_sh, Color("#dbd2b8"),
		PATH_PAINTED_METAL_DIFF, PATH_PAINTED_METAL_NOR, PATH_PAINTED_METAL_ARM,
		0.14, 0.10, 0.05, 0.0, 5.65, 1.05, 0.08, 0.46, 0.14
	)
	var mat_red: Material = _make_weathered_enamel(
		enamel_sh, Color("#9c281e"),
		PATH_PAINTED_METAL_DIFF, PATH_PAINTED_METAL_NOR, PATH_PAINTED_METAL_ARM,
		0.16, 0.12, 0.08, 0.0, 5.65, 1.00, 0.14, 0.48, 0.18
	)
	var mat_teal: Material = _make_weathered_enamel(
		enamel_sh, Color("#2f504b"),
		PATH_GREEN_METAL_DIFF, PATH_GREEN_METAL_NOR, PATH_GREEN_METAL_ARM,
		0.18, 0.12, 0.08, 0.0, 5.65, 0.90, 0.16, 0.50, 0.18
	)
	var mat_yellow_pipe: Material = _make_weathered_enamel(
		enamel_sh, Color("#d49222"),
		PATH_PAINTED_METAL_DIFF, PATH_PAINTED_METAL_NOR, PATH_PAINTED_METAL_ARM,
		0.12, 0.10, 0.06, 0.0, 5.65, 1.00, 0.18, 0.44, 0.16
	)
	var mat_olive: Material = _make_weathered_enamel(
		enamel_sh, Color("#24362a"),
		PATH_GREEN_METAL_DIFF, PATH_GREEN_METAL_NOR, PATH_GREEN_METAL_ARM,
		0.34, 0.28, 0.56, 4.45, 9.80, 0.95, 0.22, 0.48, 0.45
	)
	var mat_striped: StandardMaterial3D = _make_hazard_stripe_mat()

	return {
		"forged_steel": _shared_mats.get("forged_steel", _make_std("AZSSteel", Color("#2a2f32"), 0.84, 0.44)),
		"rusted_iron": mat_cistern_rust,
		"cistern_steel": mat_cistern_steel,
		"concrete_dark": mat_conc,
		"precast_concrete": mat_precast,
		"corrugated_cladding": mat_corr,
		"teal_enamel": mat_teal,
		"enamel_olive": mat_olive,
		"cream_enamel": mat_cream,
		"alarm_red": mat_red,
		"hazard_striped": mat_striped,
		"hazard_yellow": mat_yellow_pipe,
		"brass": _shared_mats.get("brass", _make_std("AZSBrass", Color("#b88e3a"), 0.86, 0.32)),
		"chrome_steel": _make_std("AZSChrome", Color("#bdc4ca"), 0.92, 0.22),
		"rubber_black": _make_std("AZSRubber", Color("#141517"), 0.02, 0.86),
		"brick_ochre": mat_brick,
		"glass_window": _make_glass("AZSGlass", Color(0.76, 0.84, 0.86, 0.12)),
		"plaque_pad": _shared_mats.get("plaque_pad", _make_std("AZSPlaque", Color("#141816"), 0.18, 0.68)),
		"lamp_lens": _make_emissive("AZSLens", Color("#fce7b8"), Color("#ffcf78"), 0.90),
		"dial_cream": _make_emissive("AZSDial", Color("#ddd5bc"), Color("#f2e4ba"), 0.30),
	}


func _make_weathered_enamel(
	sh: Shader,
	col: Color,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	chip: float,
	rust_patch: float,
	oil_str: float,
	oil_min: float,
	oil_max: float,
	uv_sc: float,
	met: float,
	rgh: float,
	soot_str: float = 0.45
) -> Material:
	if sh == null:
		return _make_std("AZSEnamelFallback", col, met, rgh)
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("enamel_color", col)
	sm.set_shader_parameter("base_metallic", met)
	sm.set_shader_parameter("base_roughness", rgh)
	sm.set_shader_parameter("uv_scale", uv_sc)
	sm.set_shader_parameter("chip_amount", chip)
	sm.set_shader_parameter("rust_patch_amount", rust_patch)
	sm.set_shader_parameter("oil_strength", oil_str)
	sm.set_shader_parameter("oil_height_min", oil_min)
	sm.set_shader_parameter("oil_height_max", oil_max)
	sm.set_shader_parameter("soot_strength", soot_str)
	sm.set_shader_parameter("normal_strength", 1.75)
	for pair: Array in [
		[p_diff, "albedo_tex"],
		[p_nor, "normal_tex"],
		[p_arm, "arm_tex"],
		[PATH_RUST03_DIFF, "rust_albedo_tex"],
	]:
		var tp: String = str(pair[0])
		if ResourceLoader.exists(tp):
			var tx: Texture2D = load(tp) as Texture2D
			if tx != null:
				sm.set_shader_parameter(str(pair[1]), tx)
				_owned_textures.append(tx)
	_owned_shaders.append(sm)
	_owned_mats.append(sm)
	return sm


func _make_textured_std(
	m_name: String,
	col: Color,
	met: float,
	rgh: float,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	tri_scale: Vector3,
	norm_scale: float
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = _make_std(m_name, col, met, rgh)
	mat.uv1_triplanar = true
	mat.uv1_scale = tri_scale
	if ResourceLoader.exists(p_diff):
		var td: Texture2D = load(p_diff) as Texture2D
		mat.albedo_texture = td
		_owned_textures.append(td)
	if ResourceLoader.exists(p_nor):
		var tn: Texture2D = load(p_nor) as Texture2D
		mat.normal_enabled = true
		mat.normal_scale = norm_scale
		mat.normal_texture = tn
		_owned_textures.append(tn)
	if ResourceLoader.exists(p_arm):
		var ta: Texture2D = load(p_arm) as Texture2D
		mat.ao_enabled = true
		mat.ao_texture = ta
		mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.roughness_texture = ta
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		_owned_textures.append(ta)
	return mat


func _make_hazard_stripe_mat() -> StandardMaterial3D:
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var col_y: Color = Color("#c88a1c")
	var col_b: Color = Color("#161718")
	for py: int in range(sz):
		for px: int in range(sz):
			var band: int = int(floor(float(px + py) / 32.0)) % 2
			img.set_pixel(px, py, col_y if band == 0 else col_b)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_owned_textures.append(tex)
	var mat: StandardMaterial3D = _make_std("AZSHazardStriped", Color.WHITE, 0.20, 0.48)
	mat.albedo_texture = tex
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return mat


func _make_radial_oil_decal_texture() -> ImageTexture:
	var sz: int = 96
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half: float = float(sz - 1) * 0.5
	for py: int in range(sz):
		for px: int in range(sz):
			var dx: float = (float(px) - half) / half
			var dy: float = (float(py) - half) / half
			var r: float = sqrt(dx * dx + dy * dy)
			var ang: float = atan2(dy, dx)
			var lobe: float = 0.78 + 0.14 * sin(ang * 3.0 + 0.7) + 0.08 * cos(ang * 5.0 - 1.1)
			var a: float = clampf(1.0 - smoothstep_f(0.28, lobe, r), 0.0, 1.0)
			img.set_pixel(px, py, Color(0.032, 0.035, 0.030, a * 0.85))
	return ImageTexture.create_from_image(img)


static func smoothstep_f(e0: float, e1: float, x: float) -> float:
	var t: float = clampf((x - e0) / maxf(e1 - e0, 0.0001), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _apply_slot_materials(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				var mname: String = smat.resource_name.to_lower() if smat != null else mi.name.to_lower()
				if mname.begins_with("baked_"):
					continue
				for key_var: Variant in slot_map.keys():
					var key: String = str(key_var).to_lower()
					if mname == key or mname.contains(key):
						mi.set_surface_override_material(si, slot_map[key_var] as Material)
						break
	for ch: Node in node.get_children():
		_apply_slot_materials(ch, slot_map)


func _add_box(parent: Node3D, m_name: String, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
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


func _add_flush_sign(parent: Node3D, s_name: String, pos: Vector3, rot_deg: Vector3, pw: float, ph: float, title_txt: String, sub_txt: String, col: Color) -> void:
	var root: Node3D = Node3D.new()
	root.name = s_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	var lbl: Label3D = Label3D.new()
	lbl.name = "Title"
	lbl.text = title_txt
	lbl.font = _get_eng_font()
	lbl.font_size = 38
	lbl.pixel_size = clampf((pw * 0.86) / maxf(float(title_txt.length()) * 26.0, 1.0), 0.0004, ph * 0.0085)
	lbl.modulate = col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#080a09")
	lbl.shaded = true
	lbl.position = Vector3(0.0, ph * 0.20 if not sub_txt.is_empty() else 0.0, 0.0)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var sub: Label3D = Label3D.new()
		sub.name = "Sub"
		sub.text = sub_txt
		sub.font = _get_cyr_font()
		sub.font_size = 26
		sub.pixel_size = clampf((pw * 0.86) / maxf(float(sub_txt.length()) * 16.0, 1.0), 0.00035, ph * 0.0068)
		sub.modulate = Color("#e6dec3")
		sub.outline_size = 2
		sub.outline_modulate = Color("#080a09")
		sub.shaded = true
		sub.position = Vector3(0.0, -ph * 0.18, 0.0)
		root.add_child(sub)


func _get_eng_font() -> Font:
	if _eng_font == null and ResourceLoader.exists(PATH_KREMLIN_FONT):
		_eng_font = load(PATH_KREMLIN_FONT) as Font
	return _eng_font


func _get_cyr_font() -> SystemFont:
	if _cyr_font == null:
		_cyr_font = SystemFont.new()
		_cyr_font.font_names = PackedStringArray(["DejaVu Sans Mono", "Consolas", "Arial", "Liberation Sans"])
	return _cyr_font


func _make_std(m_name: String, col: Color, met: float, rgh: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.resource_name = m_name
	mat.albedo_color = col
	mat.metallic = met
	mat.roughness = rgh
	_owned_mats.append(mat)
	return mat


func _make_emissive(m_name: String, col: Color, em: Color, en: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = _make_std(m_name, col, 0.05, 0.20)
	mat.emission_enabled = true
	mat.emission = em
	mat.emission_energy_multiplier = en
	return mat


func _make_glass(m_name: String, col: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = _make_std(m_name, col, 0.08, 0.14)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


func _build_pump_refill_trays(slot_map: Dictionary) -> void:
	var mat_steel: Material = slot_map.get("forged_steel") as Material
	var mat_hazard: Material = slot_map.get("hazard_striped") as Material
	var mat_plaque: Material = slot_map.get("plaque_pad") as Material

	for pi: int in range(TRAY_LOCAL_OFFSETS.size()):
		var tray_pos: Vector3 = TRAY_LOCAL_OFFSETS[pi]
		var tray_root: Node3D = Node3D.new()
		tray_root.name = "AZSPumpRefillTrayRoot_%d" % pi
		tray_root.position = tray_pos
		add_child(tray_root)

		# Grounded steel drip tray & perimeter curb lip
		_add_box(tray_root, "TrayPanBase", Vector3(0.38, 0.016, 0.46), Vector3(0.0, 0.008, 0.0), mat_steel)
		_add_box(tray_root, "TrayLipN", Vector3(0.39, 0.044, 0.022), Vector3(0.0, 0.022, -0.22), mat_hazard)
		_add_box(tray_root, "TrayLipS", Vector3(0.39, 0.044, 0.022), Vector3(0.0, 0.022, 0.22), mat_hazard)
		_add_box(tray_root, "TrayLipW", Vector3(0.022, 0.044, 0.44), Vector3(-0.184, 0.022, 0.0), mat_steel)
		_add_box(tray_root, "TrayLipE", Vector3(0.022, 0.044, 0.44), Vector3(0.184, 0.022, 0.0), mat_steel)
		for sz: float in [-1.0, 1.0]:
			_add_box(tray_root, "TraySignBacking_%d" % int(sz), Vector3(0.30, 0.038, 0.012), Vector3(0.0, 0.022, sz * 0.236), mat_plaque)
			_add_flush_sign(tray_root, "TrayPlaque_%d" % int(sz), Vector3(0.0, 0.022, sz * 0.244), Vector3(0.0, 180.0 if sz < 0.0 else 0.0, 0.0), 0.28, 0.034, "ЛОТОК", "", Color("#ffb000"))

		var anchor: Marker3D = Marker3D.new()
		anchor.name = "TrayItemAnchor_%d" % pi
		anchor.position = Vector3(0.0, 0.23, 0.0)
		tray_root.add_child(anchor)
		_tray_anchors.append(anchor)

		var sb: StaticBody3D = StaticBody3D.new()
		sb.name = "PumpRefillTray_%d" % pi
		sb.collision_layer = 2
		sb.collision_mask = 0
		sb.position = tray_pos + Vector3(0.0, 0.22, 0.0)
		sb.set_meta("azs_pump_tray_idx", pi)
		sb.set_meta("gas_station", self)
		add_child(sb)
		var tcs: CollisionShape3D = CollisionShape3D.new()
		var tbs: BoxShape3D = BoxShape3D.new()
		tbs.size = Vector3(0.42, 0.46, 0.50)
		tcs.shape = tbs
		sb.add_child(tcs)
		_tray_triggers.append(sb)
		_proxy_count += 1


func _refresh_tray_visual(tray_idx: int) -> void:
	if tray_idx < 0 or tray_idx >= _tray_visuals.size():
		return
	InventoryItemVisuals.cleanup_visual_dict(_tray_visuals[tray_idx])
	_tray_visuals[tray_idx] = {}
	if tray_idx >= _tray_anchors.size():
		return
	var anchor: Marker3D = _tray_anchors[tray_idx]
	if not is_instance_valid(anchor):
		return
	var entry: Dictionary = _tray_items[tray_idx]
	if entry.is_empty():
		return
	var item_d: InventoryItemData = entry.get("item") as InventoryItemData
	var st: Dictionary = entry.get("state", {}) as Dictionary
	if item_d == null:
		return
	var built: Dictionary = InventoryItemVisuals.build_item_visual(item_d, false)
	var vroot: Node3D = built.get("root") as Node3D
	if vroot != null:
		vroot.scale = item_d.world_scale
		vroot.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		anchor.add_child(vroot)
	if item_d.id == "soviet_jerrycan_20l":
		InventoryItemVisuals.update_jerrycan_visual_fuel(built, float(st.get("fuel_liters", 0.0)))
	_tray_visuals[tray_idx] = built


func _build_nara27_live_meters() -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	var vt_font: Font = load(PATH_VT323_FONT) as Font if ResourceLoader.exists(PATH_VT323_FONT) else _get_cyr_font()
	var is_trickle: bool = GameState.facility_mw <= 0.5

	for pi: int in range(PUMP_LOCAL_OFFSETS.size()):
		var vp: SubViewport = SubViewport.new()
		vp.name = "Nara27MeterVP_%d" % pi
		vp.size = Vector2i(256, 176)
		vp.transparent_bg = false
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		add_child(vp)
		_pump_meter_vps.append(vp)

		var ctrl: _Nara27MeterDrawControl = _Nara27MeterDrawControl.new()
		ctrl.setup(vt_font, _get_cyr_font())
		ctrl.set_state(_pump_session_liters[pi], false, is_trickle)
		ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
		vp.add_child(ctrl)
		_pump_meter_draws.append(ctrl)

		var vtex: ViewportTexture = vp.get_texture()
		var m_mat: StandardMaterial3D = StandardMaterial3D.new()
		m_mat.resource_name = "Nara27LiveMeterMat_%d" % pi
		m_mat.albedo_texture = vtex
		m_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m_mat.roughness = 0.36
		m_mat.emission_enabled = true
		m_mat.emission_texture = vtex
		m_mat.emission_energy_multiplier = 0.28
		_owned_mats.append(m_mat)

		var pump_parent: Node3D = _pump_nodes[pi] if pi < _pump_nodes.size() and is_instance_valid(_pump_nodes[pi]) else self
		var base_off: Vector3 = Vector3.ZERO if pump_parent != self else PUMP_LOCAL_OFFSETS[pi]

		for sz: float in [-1.0, 1.0]:
			var qm: QuadMesh = QuadMesh.new()
			qm.size = Vector2(0.45, 0.31)
			var qmi: MeshInstance3D = MeshInstance3D.new()
			qmi.name = "Nara27LiveMeterFace_%d_%d" % [pi, int(sz)]
			qmi.mesh = qm
			qmi.material_override = m_mat
			qmi.position = base_off + Vector3(0.0, 1.27, sz * 0.214)
			qmi.rotation_degrees = Vector3(0.0, 180.0 if sz < 0.0 else 0.0, 0.0)
			qmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pump_parent.add_child(qmi)


func _refresh_pump_meter(pump_id: int, active_now: bool, is_trickle: bool) -> void:
	if pump_id < 0 or pump_id >= _pump_meter_draws.size():
		return
	var ctrl: _Nara27MeterDrawControl = _pump_meter_draws[pump_id]
	var changed: bool = is_instance_valid(ctrl) and ctrl.set_state(_pump_session_liters[pump_id], active_now, is_trickle)
	if changed and pump_id < _pump_meter_vps.size() and is_instance_valid(_pump_meter_vps[pump_id]):
		_pump_meter_vps[pump_id].render_target_update_mode = SubViewport.UPDATE_ONCE


func _setup_pump_audio() -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	if ResourceLoader.exists(PATH_PUMP_MOTOR_LOOP):
		_pump_motor_stream = load(PATH_PUMP_MOTOR_LOOP) as AudioStream
		if _pump_motor_stream is AudioStreamWAV:
			(_pump_motor_stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	if ResourceLoader.exists(PATH_METER_BELL_DING):
		_pump_bell_stream = load(PATH_METER_BELL_DING) as AudioStream

	for pi: int in range(PUMP_LOCAL_OFFSETS.size()):
		var mp: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		mp.name = "Nara27PumpMotorAudio_%d" % pi
		mp.position = PUMP_LOCAL_OFFSETS[pi] + Vector3(0.0, 0.65, 0.0)
		mp.stream = _pump_motor_stream
		mp.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
		mp.unit_size = 2.8
		mp.max_distance = 22.0
		mp.volume_db = -7.0
		add_child(mp)
		_pump_motor_players.append(mp)

		var bp: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		bp.name = "Nara27MeterBellAudio_%d" % pi
		bp.position = PUMP_LOCAL_OFFSETS[pi] + Vector3(0.0, 1.27, 0.0)
		bp.stream = _pump_bell_stream
		bp.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
		bp.unit_size = 3.2
		bp.max_distance = 24.0
		bp.volume_db = -5.5
		add_child(bp)
		_pump_bell_players.append(bp)


func _play_pump_bell(pump_id: int) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	if pump_id < 0 or pump_id >= _pump_bell_players.size():
		return
	var bp: AudioStreamPlayer3D = _pump_bell_players[pump_id]
	if is_instance_valid(bp) and _pump_bell_stream != null and bp.is_inside_tree():
		bp.stream = _pump_bell_stream
		bp.play()


class _Nara27MeterDrawControl extends Control:
	var _font_mono: Font = null
	var _font_cyr: Font = null
	var _liters: float = 0.0
	var _active: bool = false
	var _trickle: bool = false
	var _last_key: String = ""

	func setup(mono_f: Font, cyr_f: Font) -> void:
		_font_mono = mono_f
		_font_cyr = cyr_f

	func set_state(liters: float, active: bool, trickle: bool) -> bool:
		var k: String = "%.1f|%s|%s" % [liters, str(active), str(trickle)]
		if k == _last_key:
			return false
		_last_key = k
		_liters = liters
		_active = active
		_trickle = trickle
		queue_redraw()
		return true

	func _draw() -> void:
		draw_rect(Rect2(0.0, 0.0, 256.0, 176.0), Color("#c6beaa"))
		draw_rect(Rect2(6.0, 6.0, 244.0, 164.0), Color("#dbd4be"))
		draw_rect(Rect2(10.0, 10.0, 236.0, 2.0), Color("#1e201e"))
		draw_rect(Rect2(10.0, 164.0, 236.0, 2.0), Color("#1e201e"))

		# Top Liter Drum Window (000.0 Л)
		draw_rect(Rect2(24.0, 18.0, 208.0, 44.0), Color("#121412"))
		var tenths_total: int = int(round(_liters * 10.0))
		var d0: int = (tenths_total / 1000) % 10
		var d1: int = (tenths_total / 100) % 10
		var d2: int = (tenths_total / 10) % 10
		var d3: int = tenths_total % 10
		var digits: Array[int] = [d0, d1, d2, d3]
		for di: int in range(4):
			var rx: float = 34.0 + float(di) * 44.0 + (10.0 if di == 3 else 0.0)
			var is_tenth: bool = (di == 3)
			draw_rect(Rect2(rx, 22.0, 36.0, 36.0), Color("#e6dec3") if is_tenth else Color("#1c201e"))
			if _font_mono != null:
				var col_d: Color = Color("#141414") if is_tenth else Color("#e6dec3")
				draw_string(_font_mono, Vector2(rx, 50.0), str(digits[di]), HORIZONTAL_ALIGNMENT_CENTER, 36.0, 34, col_d)
		draw_circle(Vector2(170.0, 52.0), 3.0, Color("#e6dec3"))

		if _font_cyr != null:
			draw_string(_font_cyr, Vector2(12.0, 78.0), "ЛИТРЫ  •  АИ-76 / ДТ", HORIZONTAL_ALIGNMENT_CENTER, 232.0, 13, Color("#181a18"))

		# Bottom Rubles Window (0.30 RUB/L)
		draw_rect(Rect2(44.0, 86.0, 168.0, 34.0), Color("#121412"))
		var rub_str: String = "%05.2f" % (_liters * 0.30)
		if _font_mono != null:
			draw_string(_font_mono, Vector2(48.0, 111.0), rub_str, HORIZONTAL_ALIGNMENT_LEFT, 100.0, 26, Color("#e6dec3"))
		if _font_cyr != null:
			draw_string(_font_cyr, Vector2(142.0, 109.0), "РУБ", HORIZONTAL_ALIGNMENT_LEFT, 64.0, 18, Color("#ffb000"))

		# Status Banner
		var st_col: Color = Color("#223828") if _active else Color("#282824")
		var txt_col: Color = Color("#33ff66") if (_active and not _trickle) else (Color("#ffb000") if _trickle else Color("#e6dec3"))
		var st_txt: String = "НАСОС ВКЛ (4.0 Л/С)" if (_active and not _trickle) else ("САМОТЁК 0МВ (1.2 Л/С)" if _trickle else "ОЖИДАНИЕ • 0.30 РУБ/Л")
		draw_rect(Rect2(16.0, 130.0, 224.0, 26.0), st_col)
		if _font_cyr != null:
			draw_string(_font_cyr, Vector2(16.0, 148.0), st_txt, HORIZONTAL_ALIGNMENT_CENTER, 224.0, 13, txt_col)
