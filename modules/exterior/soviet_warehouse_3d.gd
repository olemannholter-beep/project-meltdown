class_name SovietWarehouse3D
extends Node3D

## 1984 Soviet Supply & Vehicle Maintenance Depot ("СКЛАД ОМТС №4") for Sector 84.
## Features:
##   - 142-part Blender 5.3 precast & corrugated-steel warehouse w/ open 4.8m drive-in bay & loading dock
##   - Authentic 2K CC0 PBR & Sector 84 weathered shaders:
##       * Dedicated exterior plowed hangar apron (2K hangar_concrete_floor) + interior oiled slab (2K garage_floor)
##       * 2K factory_brick plinth, corridor_painted_concrete peeling olive dado, and industrial_concrete_grime precast walls
##       * 2K weathered_brown_planks supply crates & workbench + 2K corrugated_iron_02 roofing
##       * weathered_industrial_metal yellow hoist & soviet_machinery_enamel olive/red racks, trolley, oil drums & curbs
##   - Exterior cold moonlight rim, yard sodium flood + bay threshold flood, pulsing crimson beacon, loading dock lantern,
##     cold ground mist banks, crimson "ПОЖАРНЫЙ ЩИТ" fire board, interior service-bay volumetric cone + dust motes,
##     West-facing mechanic workbench gooseneck task lamp + dressed tool pegboard, directed rack aisle spots + 8 oil decals
##   - Analytical Jolt BoxShape3D proxies (trimesh=0) and zero-leak _exit_tree() cleanup.

const PATH_WAREHOUSE_GLB: String = "res://assets/models/exterior/soviet_omts_warehouse_shell.glb"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const PATH_WALL_GRIME_SHADER: String = "res://modules/turbine_hall/shaders/industrial_concrete_grime.gdshader"
const PATH_PAINTED_WALL_SHADER: String = "res://modules/turbine_hall/shaders/corridor_painted_concrete.gdshader"
const PATH_FLOOR_SHADER: String = "res://modules/turbine_hall/shaders/corridor_concrete_floor.gdshader"
const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_METAL_WEAR_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_BEAM_CONE_SHADER: String = "res://modules/exterior/shaders/searchlight_beam_cone.gdshader"
const PATH_DUST_MOTE_SHADER: String = "res://modules/turbine_hall/shaders/dust_mote_soft.gdshader"
const PATH_STEAM_SHADER: String = "res://modules/turbine_hall/shaders/steam_plume_soft.gdshader"

const PATH_BRICK_DIFF: String = "res://assets/materials/polyhaven/factory_brick/factory_brick_diff_2k.png"
const PATH_BRICK_NOR: String = "res://assets/materials/polyhaven/factory_brick/factory_brick_nor_gl_2k.png"
const PATH_BRICK_ARM: String = "res://assets/materials/polyhaven/factory_brick/factory_brick_arm_2k.png"

const PATH_PEEL_DIFF: String = "res://assets/materials/polyhaven/peeling_painted_wall/peeling_painted_wall_diff_2k.png"
const PATH_PEEL_NOR: String = "res://assets/materials/polyhaven/peeling_painted_wall/peeling_painted_wall_nor_gl_2k.png"
const PATH_PEEL_ARM: String = "res://assets/materials/polyhaven/peeling_painted_wall/peeling_painted_wall_arm_2k.png"

const PATH_HANGAR_DIFF: String = "res://assets/materials/polyhaven/hangar_concrete_floor/hangar_concrete_floor_diff_2k.png"
const PATH_HANGAR_NOR: String = "res://assets/materials/polyhaven/hangar_concrete_floor/hangar_concrete_floor_nor_gl_2k.png"
const PATH_HANGAR_ARM: String = "res://assets/materials/polyhaven/hangar_concrete_floor/hangar_concrete_floor_arm_2k.png"

const PATH_PRECAST_DIFF: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_diff_2k.png"
const PATH_PRECAST_NOR: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_nor_gl_2k.png"
const PATH_PRECAST_ARM: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_arm_2k.png"

const PATH_GARAGE_DIFF: String = "res://assets/materials/polyhaven/garage_floor/garage_floor_diff_2k.png"
const PATH_GARAGE_NOR: String = "res://assets/materials/polyhaven/garage_floor/garage_floor_nor_gl_2k.png"
const PATH_GARAGE_ARM: String = "res://assets/materials/polyhaven/garage_floor/garage_floor_arm_2k.png"

const PATH_CORR_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_CORR_NOR: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_CORR_ARM: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_arm_2k.png"

const PATH_PLANKS_DIFF: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_diff_2k.png"
const PATH_PLANKS_NOR: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_nor_gl_2k.png"
const PATH_PLANKS_ARM: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_arm_2k.png"

const PATH_GREEN_METAL_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_METAL_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_METAL_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"

const PATH_PAINTED_METAL_DIFF: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_diff_2k.png"
const PATH_PAINTED_METAL_NOR: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_nor_gl_2k.png"
const PATH_PAINTED_METAL_ARM: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_arm_2k.png"

const PATH_RUST03_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_diff_2k.png"
const PATH_RUST03_NOR: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_nor_gl_2k.png"
const PATH_RUST03_ARM: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_arm_2k.png"

var _shared_mats: Dictionary = {}
var _static_body: StaticBody3D = null
var _proxy_count: int = 0
var _facility_lights: Array[Dictionary] = []

var _owned_mats: Array[Material] = []
var _owned_shaders: Array[ShaderMaterial] = []
var _owned_textures: Array[Texture2D] = []
var _all_decals: Array[Decal] = []
var _dust_particles: Array[GPUParticles3D] = []
var _mist_particles: Array[GPUParticles3D] = []
var _mist_shader: ShaderMaterial = null

var _cone_mats: Array[ShaderMaterial] = []
var _cone_meshes: Array[MeshInstance3D] = []
var _bay_beacon_lt: OmniLight3D = null
var _bay_beacon_mat: StandardMaterial3D = null
var _flicker_aisle_lt: Light3D = null
var _flicker_aisle_base: float = 16.0

var _anim_time: float = 0.0
var _eng_font: Font = null
var _cyr_font: SystemFont = null


func setup_and_build(shared_mats: Dictionary) -> void:
	_shared_mats = shared_mats.duplicate()
	_rebuild_warehouse()


func _exit_tree() -> void:
	for gp: GPUParticles3D in _dust_particles:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.process_material = null
			gp.draw_pass_1 = null
	_dust_particles.clear()

	for mp: GPUParticles3D in _mist_particles:
		if is_instance_valid(mp):
			mp.emitting = false
			mp.process_material = null
			mp.draw_pass_1 = null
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
	_owned_mats.clear()
	_owned_textures.clear()
	_facility_lights.clear()
	_shared_mats.clear()
	_bay_beacon_lt = null
	_bay_beacon_mat = null
	_flicker_aisle_lt = null
	_static_body = null
	_eng_font = null
	_cyr_font = null


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_service_bay_world_pos() -> Vector3:
	return global_transform * Vector3(-6.0, 0.04, -0.5)


func get_workbench_item_spawn_pos() -> Vector3:
	return global_transform * Vector3(3.15, 1.00, 3.80)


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
		var w1: float = 0.5 + 0.5 * sin(_anim_time * 3.1 + sin(_anim_time * 7.9) * 0.7)
		var sag: float = 0.25 if sin(_anim_time * 2.2 + cos(_anim_time * 5.1)) > 0.90 else 1.0
		flicker = clampf(lerpf(0.56, 1.0, w1) * sag, 0.20, 1.0)
	if is_instance_valid(_flicker_aisle_lt):
		_flicker_aisle_lt.light_energy = _flicker_aisle_base * mw_scale * flicker

	for c_mat: ShaderMaterial in _cone_mats:
		if c_mat != null:
			c_mat.set_shader_parameter("beam_intensity", 0.050 * mw_scale)
	for cm: MeshInstance3D in _cone_meshes:
		if is_instance_valid(cm):
			cm.visible = mw_scale > 0.10

	var b_pulse: float = 0.94 if GameState.qa_smoke_mode else (0.30 + 0.70 * (0.5 + 0.5 * sin(_anim_time * 4.6)))
	if is_instance_valid(_bay_beacon_lt):
		_bay_beacon_lt.light_energy = 5.8 * b_pulse
	if _bay_beacon_mat != null:
		_bay_beacon_mat.emission_energy_multiplier = 3.2 * b_pulse


func _rebuild_warehouse() -> void:
	_facility_lights.clear()
	_cone_mats.clear()
	_cone_meshes.clear()
	_all_decals.clear()
	_dust_particles.clear()
	_mist_particles.clear()
	_mist_shader = null
	_proxy_count = 0

	var mat_curb: Material = _shared_mats.get("curb") as Material
	var mat_conc: Material = _shared_mats.get("concrete_dark") as Material
	if mat_conc == null:
		mat_conc = _make_std("WHConcDark", Color("#323532"), 0.0, 0.90)
	if mat_curb == null:
		mat_curb = _make_std("WHCurbFallback", Color("#4a4c49"), 0.0, 0.88)

	_static_body = StaticBody3D.new()
	_static_body.name = "OMTS4StaticBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	# 1. Paved Plowed Hangar Concrete Yard Apron (exterior) + Dedicated Indoor Oiled Concrete Garage Slab (ZERO snow inside!)
	var mat_yard_concrete: StandardMaterial3D = _make_textured_std(
		"OMTSYardConcreteFloor", Color("#585c5e"), 0.0, 0.78,
		PATH_HANGAR_DIFF, PATH_HANGAR_NOR, PATH_HANGAR_ARM, Vector3(0.28, 0.28, 0.28), 1.25
	)
	_add_box(self, "OMTSYardAndFloorSlab", Vector3(46.0, 0.035, 34.0), Vector3(0.0, 0.012, 6.0), mat_yard_concrete)
	_add_box_proxy("OMTSYardAndFloorProxy", Vector3(46.0, 0.24, 34.0), Vector3(0.0, -0.105, 6.0))
	for side_x: float in [-23.05, 23.05]:
		_add_box(self, "OMTSYardCurb_%d" % abs(int(side_x)), Vector3(0.30, 0.16, 34.2), Vector3(side_x, 0.08, 6.0), mat_curb)
	_add_box(self, "OMTSNorthCurb", Vector3(46.2, 0.16, 0.30), Vector3(0.0, 0.08, -11.05), mat_curb)

	var mat_interior_floor: Material = _make_interior_garage_floor_mat()
	_add_box(self, "OMTSInteriorConcreteFloor", Vector3(23.50, 0.038, 15.50), Vector3(0.0, 0.022, 0.0), mat_interior_floor)

	# 2. 142-Part Blender 5.3 Warehouse Shell & Interior Service Bay / Racks (full 2K PBR + weathered shaders)
	var slot_map: Dictionary = _build_glb_slot_map(mat_conc)
	if ResourceLoader.exists(PATH_WAREHOUSE_GLB):
		var ps_w: PackedScene = load(PATH_WAREHOUSE_GLB) as PackedScene
		if ps_w != null:
			var inst_w: Node3D = ps_w.instantiate() as Node3D
			if inst_w != null:
				inst_w.name = "OMTSWarehouseShellGLB"
				add_child(inst_w)
				_apply_slot_materials(inst_w, slot_map)

	# 3. Analytical Jolt BoxShape3D Proxies (exact match to open 4.8m drive-in bay & 1.5m door!)
	_add_box_proxy("WHNorthWallProxy", Vector3(24.20, 6.50, 0.56), Vector3(0.0, 3.25, -7.80))
	_add_box_proxy("WHWestWallProxy", Vector3(0.56, 6.50, 16.00), Vector3(-11.80, 3.25, 0.0))
	_add_box_proxy("WHEastWallProxy", Vector3(0.56, 6.50, 16.00), Vector3(11.80, 3.25, 0.0))
	_add_box_proxy("WHSouthPierWProxy", Vector3(3.60, 6.50, 0.56), Vector3(-10.20, 3.25, 7.80))
	_add_box_proxy("WHSouthBayLintelProxy", Vector3(4.80, 2.30, 0.56), Vector3(-6.00, 5.35, 7.80))
	_add_box_proxy("WHSouthCenterWallProxy", Vector3(8.85, 6.50, 0.56), Vector3(0.825, 3.25, 7.80))
	_add_box_proxy("WHSouthDoorLintelProxy", Vector3(1.50, 4.10, 0.56), Vector3(6.00, 4.45, 7.80))
	_add_box_proxy("WHSouthPierEProxy", Vector3(5.25, 6.50, 0.56), Vector3(9.375, 3.25, 7.80))
	_add_box_proxy("WHRoofSlabProxy", Vector3(24.90, 0.75, 16.60), Vector3(0.0, 7.10, 0.0))
	_add_box_proxy("WHLoadingDockProxy", Vector3(5.40, 0.42, 2.40), Vector3(6.80, 0.21, 9.20))
	_add_box_proxy("WHLoadingStepsProxy", Vector3(1.80, 0.28, 1.15), Vector3(6.00, 0.14, 10.95))
	_add_box_proxy("WHHoistColWProxy", Vector3(0.32, 5.50, 0.32), Vector3(-10.80, 2.75, -0.80))
	_add_box_proxy("WHHoistColEProxy", Vector3(0.32, 5.50, 0.32), Vector3(-1.20, 2.75, -0.80))
	_add_box_proxy("WHRackAProxy", Vector3(3.90, 3.45, 1.25), Vector3(2.60, 1.725, -4.60))
	_add_box_proxy("WHRackBProxy", Vector3(3.90, 3.45, 1.25), Vector3(7.60, 1.725, -4.60))
	_add_box_proxy("WHRackCProxy", Vector3(3.90, 3.45, 1.25), Vector3(7.60, 1.725, -0.40))
	_add_box_proxy("WHWorkBenchProxy", Vector3(0.96, 1.00, 2.65), Vector3(3.20, 0.50, 3.80))
	_add_box_proxy("WHToolTrolleyProxy", Vector3(0.68, 0.92, 1.00), Vector3(-3.25, 0.46, -2.40))
	_add_box_proxy("WHMidDrumsProxy", Vector3(0.70, 0.95, 0.70), Vector3(-1.65, 0.475, -5.80))
	_add_box_proxy("WHDockCargoProxy", Vector3(1.50, 1.40, 1.30), Vector3(8.15, 1.12, 9.15))
	_add_box_proxy("WHExtFireBoardProxy", Vector3(1.25, 1.10, 0.14), Vector3(-10.20, 1.98, 8.10))
	_add_box_proxy("WHDrumClusterWProxy", Vector3(1.50, 0.95, 1.50), Vector3(-10.00, 0.475, -5.45))
	_add_box_proxy("WHDrumClusterEProxy", Vector3(1.50, 0.95, 1.50), Vector3(9.90, 0.475, 4.80))

	# 4. Flush Exterior & Interior Soviet Signage + Exterior Fire Safety Board ("ПОЖАРНЫЙ ЩИТ")
	_add_box(self, "WHMainSignBacking", Vector3(9.40, 0.92, 0.08), Vector3(0.0, 5.75, 8.26), _make_std("WHSignPad", Color("#141816"), 0.18, 0.68))
	_add_flush_sign(self, "WHMainFasciaSign", Vector3(0.0, 5.75, 8.32), Vector3.ZERO, 9.00, 0.82, "OMTS DEPOT No. 4  -  SECTOR 84", "СКЛАД ОМТС №4 • МАТЕРИАЛЬНОЕ СНАБЖЕНИЕ", Color("#ffb000"))
	_add_flush_sign(self, "WHServiceBaySign", Vector3(-6.00, 5.45, 8.28), Vector3.ZERO, 4.20, 0.52, "SERVICE BAY  -  TRANSPORT", "РЕМОНТНАЯ ЯМА • ВЪЕЗД 5 КМ/Ч", Color("#e6dec3"))

	_add_box(self, "WHExtFireBoardBack", Vector3(1.20, 0.96, 0.08), Vector3(-10.20, 1.98, 8.10), slot_map.get("alarm_red") as Material)
	_add_box(self, "WHExtFireBoardPlaquePad", Vector3(1.06, 0.46, 0.03), Vector3(-10.20, 1.98, 8.145), slot_map.get("plaque_pad") as Material)
	_add_flush_sign(self, "WHExtFireBoardSign", Vector3(-10.20, 1.98, 8.17), Vector3.ZERO, 1.00, 0.42, "FIRE BOARD - NO. 4", "ПОЖАРНЫЙ ЩИТ • ОГНЕОПАСНО", Color("#ff4a36"))

	_add_box(self, "WHIntSafetyBackPlate", Vector3(2.80, 0.72, 0.06), Vector3(2.80, 4.35, -7.45), slot_map.get("plaque_pad") as Material)
	_add_flush_sign(self, "WHIntSafetySign", Vector3(2.80, 4.35, -7.40), Vector3.ZERO, 2.65, 0.66, "NO SMOKING - FLAMMABLE", "КУРИТЬ ВОСПРЕЩАЕТСЯ • ОГНЕОПАСНО", Color("#ff4a36"))

	_add_box(self, "WHBaySafetyBackPlate", Vector3(0.06, 0.72, 2.80), Vector3(-11.45, 3.25, -0.60), slot_map.get("plaque_pad") as Material)
	_add_flush_sign(self, "WHBaySafetySign", Vector3(-11.40, 3.25, -0.60), Vector3(0.0, 90.0, 0.0), 2.65, 0.66, "SERVICE BAY - CHOCK WHEELS", "РЕМОНТНАЯ ЯМА • ПРОТИВООТКАТНЫЕ УПОРЫ", Color("#ffb000"))

	# 5. Lived-In Mechanic Workbench Gooseneck Task Lamp & Tool Pegboard Dressing + Oil Decals + Lighting + Dust/Mist
	_build_workbench_task_dressing(slot_map)
	_build_warehouse_oil_decals()
	_build_warehouse_lighting_and_atmosphere(slot_map)
	_build_warehouse_mist_banks()
	_build_workshop_dust_motes()


func _build_workbench_task_dressing(slot_map: Dictionary) -> void:
	# Rotated Workbench is at (3.20, 0.92, 3.80) w/ BenchToolBoard at (3.65, 1.54, 3.80) facing West (-X) into service bay
	var mat_steel: Material = slot_map.get("forged_steel") as Material
	var mat_chrome: Material = slot_map.get("chrome_steel") as Material
	var mat_olive: Material = slot_map.get("enamel_olive") as Material
	var mat_red: Material = slot_map.get("alarm_red") as Material
	var mat_rubber: Material = slot_map.get("rubber_black") as Material
	var mat_bulb: Material = _make_emissive("WHTaskLampBulb", Color("#ffe0a6"), Color("#ffaa48"), 2.8)

	# 3 Hung Wrenches / Prybar Silhouettes + Spare V-Belt Ring + Clipboard mounted cleanly onto West ToolBoard face (X=3.60)
	for wi: int in range(3):
		var wz: float = 2.95 + float(wi) * 0.35
		var wh: float = 0.42 - float(wi) * 0.07
		_add_box(self, "PegToolBar_%d" % wi, Vector3(0.024, wh, 0.042), Vector3(3.60, 1.66, wz), mat_chrome)
		_add_box(self, "PegToolJawTop_%d" % wi, Vector3(0.024, 0.055, 0.082), Vector3(3.60, 1.66 + wh * 0.5, wz), mat_chrome)
		_add_box(self, "PegToolJawBot_%d" % wi, Vector3(0.024, 0.055, 0.082), Vector3(3.60, 1.66 - wh * 0.5, wz), mat_chrome)
		_add_box(self, "PegToolHook_%d" % wi, Vector3(0.045, 0.03, 0.08), Vector3(3.595, 1.66 + wh * 0.5 + 0.035, wz), mat_steel)

	var belt_t: TorusMesh = TorusMesh.new()
	belt_t.inner_radius = 0.13
	belt_t.outer_radius = 0.17
	belt_t.rings = 16
	belt_t.ring_segments = 10
	var belt_mi: MeshInstance3D = MeshInstance3D.new()
	belt_mi.name = "PegSpareFanBelt"
	belt_mi.mesh = belt_t
	belt_mi.material_override = mat_rubber
	belt_mi.position = Vector3(3.595, 1.62, 4.45)
	belt_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	add_child(belt_mi)

	_add_box(self, "PegManifestBoard", Vector3(0.022, 0.46, 0.36), Vector3(3.605, 1.54, 4.02), slot_map.get("wood_crate") as Material)
	_add_box(self, "PegManifestClipboard", Vector3(0.018, 0.40, 0.30), Vector3(3.592, 1.53, 4.02), _make_std("WHPaperSheet", Color("#8e8468"), 0.0, 0.94))
	_add_box(self, "BenchRagCloth", Vector3(0.28, 0.02, 0.34), Vector3(3.22, 0.985, 4.55), mat_red, Vector3(0.0, 18.0, 0.0))

	# Gooseneck Task Lamp cantilevered West (-X) over Workbench from Top of BenchToolBoard
	_add_box(self, "BenchLampBase", Vector3(0.14, 0.08, 0.14), Vector3(3.63, 2.13, 3.80), mat_steel)
	_add_box(self, "BenchLampStemVert", Vector3(0.04, 0.28, 0.04), Vector3(3.63, 2.27, 3.80), mat_steel)
	_add_box(self, "BenchLampArmFwd", Vector3(0.48, 0.04, 0.04), Vector3(3.39, 2.38, 3.80), mat_steel)
	_add_box(self, "BenchLampShade", Vector3(0.30, 0.11, 0.24), Vector3(3.16, 2.31, 3.80), mat_olive, Vector3(0.0, 0.0, 14.0))
	_add_box(self, "BenchLampLens", Vector3(0.22, 0.05, 0.18), Vector3(3.16, 2.26, 3.80), mat_bulb, Vector3(0.0, 0.0, 14.0))


func _build_warehouse_oil_decals() -> void:
	var oil_tex: ImageTexture = _make_radial_oil_decal_texture()
	_owned_textures.append(oil_tex)
	var decals: Array[Array] = [
		["PitOilStain_Center", Vector3(-6.00, 0.048, -0.60), Vector3(3.6, 0.5, 5.2), 4.0, 0.80],
		["BayThresholdTrack", Vector3(-6.00, 0.048, 5.60), Vector3(3.2, 0.5, 3.8), -3.0, 0.68],
		["HoistColOilSpot", Vector3(-1.35, 0.048, -0.80), Vector3(1.8, 0.5, 1.8), 28.0, 0.65],
		["DrumClusterW_Leak", Vector3(-10.00, 0.048, -5.20), Vector3(3.0, 0.5, 3.0), -18.0, 0.82],
		["DrumClusterE_Leak", Vector3(9.80, 0.048, 4.75), Vector3(2.8, 0.5, 2.8), 32.0, 0.78],
		["WorkbenchOilDrip", Vector3(2.45, 0.048, 3.80), Vector3(1.8, 0.5, 2.6), 9.0, 0.64],
		["TrolleyFloorTrack", Vector3(-3.25, 0.048, -2.40), Vector3(2.0, 0.5, 2.2), -14.0, 0.58],
		["MidDrumOilRing", Vector3(-1.65, 0.048, -5.80), Vector3(2.2, 0.5, 2.2), 22.0, 0.76],
	]
	for ds: Array in decals:
		var d: Decal = Decal.new()
		d.name = str(ds[0])
		d.position = ds[1] as Vector3
		d.size = ds[2] as Vector3
		d.rotation_degrees = Vector3(0.0, float(ds[3]), 0.0)
		d.texture_albedo = oil_tex
		d.albedo_mix = float(ds[4])
		d.normal_fade = 0.45
		d.upper_fade = 0.16
		d.lower_fade = 0.16
		d.distance_fade_enabled = true
		d.distance_fade_begin = 64.0
		d.distance_fade_length = 16.0
		add_child(d)
		_all_decals.append(d)


func _build_warehouse_lighting_and_atmosphere(slot_map: Dictionary) -> void:
	var cone_sh: Shader = load(PATH_BEAM_CONE_SHADER) as Shader if ResourceLoader.exists(PATH_BEAM_CONE_SHADER) else null
	var mat_steel: Material = slot_map.get("forged_steel") as Material

	# 1. Exterior Moonlight Rim + Yard Floodlight + Bay Threshold Spot + Volumetric Cone + Crimson Beacon + Dock Lantern
	var moon_rim: SpotLight3D = SpotLight3D.new()
	moon_rim.name = "WHExtMoonlightRim"
	moon_rim.light_color = Color("#7aa6d4")
	moon_rim.light_energy = 12.0
	moon_rim.spot_range = 42.0
	moon_rim.spot_angle = 74.0
	moon_rim.spot_attenuation = 1.15
	moon_rim.shadow_enabled = false
	moon_rim.distance_fade_enabled = true
	moon_rim.distance_fade_begin = 260.0
	moon_rim.distance_fade_length = 60.0
	add_child(moon_rim)
	moon_rim.look_at_from_position(Vector3(24.0, 9.5, 16.0), Vector3(0.0, 4.2, 4.0), Vector3.UP)

	var yard_spot: SpotLight3D = SpotLight3D.new()
	yard_spot.name = "WHYardFloodSpot"
	yard_spot.light_color = Color("#ffbf70")
	yard_spot.light_energy = 18.0
	yard_spot.spot_range = 38.0
	yard_spot.spot_angle = 74.0
	yard_spot.spot_attenuation = 1.20
	yard_spot.shadow_enabled = true
	yard_spot.shadow_bias = 0.06
	yard_spot.distance_fade_enabled = true
	yard_spot.distance_fade_begin = 180.0
	yard_spot.distance_fade_shadow = 68.0
	yard_spot.distance_fade_length = 40.0
	add_child(yard_spot)
	yard_spot.look_at_from_position(Vector3(0.0, 6.35, 9.40), Vector3(-3.0, 0.5, 13.5), Vector3.UP)
	_facility_lights.append({"light": yard_spot, "base": 18.0})

	var threshold_spot: SpotLight3D = SpotLight3D.new()
	threshold_spot.name = "WHBayThresholdSpot"
	threshold_spot.light_color = Color("#ffc478")
	threshold_spot.light_energy = 12.0
	threshold_spot.spot_range = 16.0
	threshold_spot.spot_angle = 66.0
	threshold_spot.spot_attenuation = 1.25
	threshold_spot.shadow_enabled = false
	threshold_spot.distance_fade_enabled = true
	threshold_spot.distance_fade_begin = 210.0
	threshold_spot.distance_fade_length = 45.0
	add_child(threshold_spot)
	threshold_spot.look_at_from_position(Vector3(-6.00, 6.18, 8.70), Vector3(-6.00, 0.35, 6.20), Vector3.UP)
	_facility_lights.append({"light": threshold_spot, "base": 12.0})

	if cone_sh != null:
		var ext_cone_mat: ShaderMaterial = _make_beam_cone_shader(cone_sh, 1.4, 0.050)
		var ext_cone_mesh: ArrayMesh = ExteriorCompound3D._build_beam_frustum_mesh(0.24, 4.6, 8.2, 18)
		var ec_mi: MeshInstance3D = MeshInstance3D.new()
		ec_mi.name = "WHYardFloodCone"
		ec_mi.mesh = ext_cone_mesh
		ec_mi.material_override = ext_cone_mat
		ec_mi.transform = yard_spot.transform
		ec_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ec_mi)
		_cone_meshes.append(ec_mi)

	var fascia_wash: OmniLight3D = OmniLight3D.new()
	fascia_wash.name = "WHFasciaWashLight"
	fascia_wash.position = Vector3(-1.50, 6.20, 10.60)
	fascia_wash.light_color = Color("#ffd192")
	fascia_wash.light_energy = 5.4
	fascia_wash.omni_range = 18.0
	fascia_wash.shadow_enabled = false
	fascia_wash.distance_fade_enabled = true
	fascia_wash.distance_fade_begin = 210.0
	fascia_wash.distance_fade_length = 45.0
	add_child(fascia_wash)
	_facility_lights.append({"light": fascia_wash, "base": 5.4})

	# Crimson Bay-Clearance Beacon mounted over open 4.8m Vehicle Bay Header (-6.0, 4.46, 8.20)
	_bay_beacon_mat = _make_emissive("WHBayBeaconLens", Color("#ff4636"), Color("#ff2a2a"), 3.2)
	_add_box(self, "WHBayBeaconBracket", Vector3(0.20, 0.14, 0.30), Vector3(-6.00, 4.44, 8.18), mat_steel)
	var bb_cyl: CylinderMesh = CylinderMesh.new()
	bb_cyl.top_radius = 0.08
	bb_cyl.bottom_radius = 0.09
	bb_cyl.height = 0.20
	bb_cyl.radial_segments = 14
	var bb_mi: MeshInstance3D = MeshInstance3D.new()
	bb_mi.name = "WHBayBeaconDome"
	bb_mi.mesh = bb_cyl
	bb_mi.material_override = _bay_beacon_mat
	bb_mi.position = Vector3(-6.00, 4.60, 8.26)
	add_child(bb_mi)

	_bay_beacon_lt = OmniLight3D.new()
	_bay_beacon_lt.name = "WHBayClearanceBeacon"
	_bay_beacon_lt.position = Vector3(-6.00, 4.74, 8.34)
	_bay_beacon_lt.light_color = Color("#ff2a2a")
	_bay_beacon_lt.light_energy = 5.8
	_bay_beacon_lt.omni_range = 9.5
	_bay_beacon_lt.omni_attenuation = 1.45
	_bay_beacon_lt.shadow_enabled = false
	_bay_beacon_lt.distance_fade_enabled = true
	_bay_beacon_lt.distance_fade_begin = 210.0
	_bay_beacon_lt.distance_fade_length = 45.0
	add_child(_bay_beacon_lt)

	# Loading Dock Caged Bulkhead Lantern over Personnel Doorway (6.0, 2.72, 8.65)
	var dock_lt: OmniLight3D = OmniLight3D.new()
	dock_lt.name = "WHLoadingDockLantern"
	dock_lt.position = Vector3(6.20, 2.74, 8.85)
	dock_lt.light_color = Color("#ff9c42")
	dock_lt.light_energy = 5.2
	dock_lt.omni_range = 10.5
	dock_lt.shadow_enabled = false
	dock_lt.distance_fade_enabled = true
	dock_lt.distance_fade_begin = 210.0
	dock_lt.distance_fade_length = 45.0
	add_child(dock_lt)
	_facility_lights.append({"light": dock_lt, "base": 5.2})

	# 2. Interior Chiaroscuro Pools: Service Bay Hero Pool + Workbench Spot/Fill + Directed Rack Pools + Cold Clerestory Rim
	var bay_spot: SpotLight3D = SpotLight3D.new()
	bay_spot.name = "WHServiceBaySpot"
	bay_spot.position = Vector3(-6.00, 5.72, -0.50)
	bay_spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	bay_spot.light_color = Color("#ffcb82")
	bay_spot.light_energy = 24.0
	bay_spot.spot_range = 19.0
	bay_spot.spot_angle = 68.0
	bay_spot.spot_attenuation = 1.15
	bay_spot.shadow_enabled = false
	bay_spot.distance_fade_enabled = true
	bay_spot.distance_fade_begin = 180.0
	bay_spot.distance_fade_length = 45.0
	add_child(bay_spot)
	_facility_lights.append({"light": bay_spot, "base": 24.0})

	var wb_spot: SpotLight3D = SpotLight3D.new()
	wb_spot.name = "WHWorkbenchTaskSpot"
	wb_spot.light_color = Color("#ffaa48")
	wb_spot.light_energy = 18.0
	wb_spot.spot_range = 8.5
	wb_spot.spot_angle = 72.0
	wb_spot.spot_attenuation = 1.18
	wb_spot.shadow_enabled = false
	wb_spot.distance_fade_enabled = true
	wb_spot.distance_fade_begin = 160.0
	wb_spot.distance_fade_length = 40.0
	add_child(wb_spot)
	wb_spot.look_at_from_position(Vector3(3.14, 2.22, 3.80), Vector3(3.36, 0.92, 3.80), Vector3.UP)
	_facility_lights.append({"light": wb_spot, "base": 18.0})

	var wb_fill: OmniLight3D = OmniLight3D.new()
	wb_fill.name = "WHWorkbenchFill"
	wb_fill.position = Vector3(2.85, 1.85, 3.80)
	wb_fill.light_color = Color("#ffb866")
	wb_fill.light_energy = 4.2
	wb_fill.omni_range = 7.5
	wb_fill.omni_attenuation = 1.35
	wb_fill.shadow_enabled = false
	wb_fill.distance_fade_enabled = true
	wb_fill.distance_fade_begin = 160.0
	wb_fill.distance_fade_length = 40.0
	add_child(wb_fill)
	_facility_lights.append({"light": wb_fill, "base": 4.2})

	var int_cone_mesh: ArrayMesh = ExteriorCompound3D._build_beam_frustum_mesh(0.28, 3.85, 5.40, 18)
	var bay_cone_mat: ShaderMaterial = null
	if cone_sh != null:
		bay_cone_mat = _make_beam_cone_shader(cone_sh, 4.1, 0.052)
		var bay_c: MeshInstance3D = MeshInstance3D.new()
		bay_c.name = "WHServiceBayCone"
		bay_c.mesh = int_cone_mesh
		bay_c.material_override = bay_cone_mat
		bay_c.position = Vector3(-6.00, 5.72, -0.50)
		bay_c.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		bay_c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(bay_c)
		_cone_meshes.append(bay_c)

	var rack_spots: Array[Array] = [
		["WHAisleSpotFront", Vector3(2.60, 5.55, -2.50), Vector3(3.20, 1.20, -4.40), 22.0, false],
		["WHAisleSpotRear", Vector3(7.60, 5.55, -1.80), Vector3(7.20, 0.95, -1.20), 19.0, true],
	]
	for rs_item: Array in rack_spots:
		var r_name: String = str(rs_item[0])
		var r_pos: Vector3 = rs_item[1] as Vector3
		var r_tgt: Vector3 = rs_item[2] as Vector3
		var r_energy: float = float(rs_item[3])
		var is_flk: bool = bool(rs_item[4])

		var r_spot: SpotLight3D = SpotLight3D.new()
		r_spot.name = r_name
		r_spot.light_color = Color("#ffcf8e")
		r_spot.light_energy = r_energy
		r_spot.spot_range = 15.5
		r_spot.spot_angle = 68.0
		r_spot.spot_attenuation = 1.15
		r_spot.shadow_enabled = false
		r_spot.distance_fade_enabled = true
		r_spot.distance_fade_begin = 180.0
		r_spot.distance_fade_length = 45.0
		add_child(r_spot)
		r_spot.look_at_from_position(r_pos, r_tgt, Vector3.UP)

		var fx_glow: OmniLight3D = OmniLight3D.new()
		fx_glow.name = r_name + "_FixtureGlow"
		fx_glow.position = r_pos - Vector3(0.0, 0.35, 0.0)
		fx_glow.light_color = Color("#ffd59c")
		fx_glow.light_energy = 4.6
		fx_glow.omni_range = 10.5
		fx_glow.omni_attenuation = 1.25
		fx_glow.shadow_enabled = false
		fx_glow.distance_fade_enabled = true
		fx_glow.distance_fade_begin = 180.0
		fx_glow.distance_fade_length = 45.0
		add_child(fx_glow)
		_facility_lights.append({"light": fx_glow, "base": 4.6})

		if is_flk:
			_flicker_aisle_lt = r_spot
			_flicker_aisle_base = r_energy
		else:
			_facility_lights.append({"light": r_spot, "base": r_energy})
			if bay_cone_mat != null:
				var ac_mi: MeshInstance3D = MeshInstance3D.new()
				ac_mi.name = r_name + "_Cone"
				ac_mi.mesh = int_cone_mesh
				ac_mi.material_override = bay_cone_mat
				ac_mi.position = r_pos
				ac_mi.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
				ac_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(ac_mi)
				_cone_meshes.append(ac_mi)

	var clerestory_rim: SpotLight3D = SpotLight3D.new()
	clerestory_rim.name = "WHClerestoryRimSpot"
	clerestory_rim.light_color = Color("#78a8dc")
	clerestory_rim.light_energy = 9.0
	clerestory_rim.spot_range = 22.0
	clerestory_rim.spot_angle = 68.0
	clerestory_rim.spot_attenuation = 1.15
	clerestory_rim.shadow_enabled = false
	clerestory_rim.distance_fade_enabled = true
	clerestory_rim.distance_fade_begin = 180.0
	clerestory_rim.distance_fade_length = 45.0
	add_child(clerestory_rim)
	clerestory_rim.look_at_from_position(Vector3(3.0, 5.2, -7.2), Vector3(-2.0, 2.4, 2.0), Vector3.UP)


func _build_warehouse_mist_banks() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var st_sh: Shader = load(PATH_STEAM_SHADER) as Shader if ResourceLoader.exists(PATH_STEAM_SHADER) else null
	var b_tex: Texture2D = Sector84Volumetrics.load_steam_billow_tex() if st_sh != null else null
	if st_sh == null or b_tex == null:
		return

	_mist_shader = ShaderMaterial.new()
	_mist_shader.shader = st_sh
	_mist_shader.set_shader_parameter("billow_tex", b_tex)
	_mist_shader.set_shader_parameter("steam_color_core", Color("#86a2be"))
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
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.72, 1.0])
	grad.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.42), Color(1, 1, 1, 0.0)])
	var ramp: GradientTexture1D = GradientTexture1D.new()
	ramp.gradient = grad

	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(3.8, 2.4)
	quad.material = _mist_shader

	for mp_item: Array in [
		["WHMistYardWest", Vector3(-12.5, 0.85, 12.2)],
		["WHMistDockEast", Vector3(11.5, 0.85, 12.8)],
	]:
		var gp: GPUParticles3D = GPUParticles3D.new()
		gp.name = str(mp_item[0])
		gp.position = mp_item[1] as Vector3
		gp.amount = 18
		gp.lifetime = 8.5
		gp.preprocess = 5.0
		gp.visibility_aabb = AABB(Vector3(-9.0, -1.5, -9.0), Vector3(18.0, 4.5, 18.0))

		var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(6.8, 0.45, 5.2)
		pm.direction = Vector3(1.0, 0.04, 0.2)
		pm.spread = 38.0
		pm.initial_velocity_min = 0.28
		pm.initial_velocity_max = 0.65
		pm.gravity = Vector3.ZERO
		pm.scale_min = 1.6
		pm.scale_max = 2.8
		pm.color_ramp = ramp
		gp.process_material = pm
		gp.draw_pass_1 = quad
		add_child(gp)
		_mist_particles.append(gp)


func _build_workshop_dust_motes() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var dust_sh: Shader = load(PATH_DUST_MOTE_SHADER) as Shader if ResourceLoader.exists(PATH_DUST_MOTE_SHADER) else null
	if dust_sh == null:
		return

	var dm_mat: ShaderMaterial = ShaderMaterial.new()
	dm_mat.shader = dust_sh
	dm_mat.set_shader_parameter("brightness", 0.36)
	_owned_shaders.append(dm_mat)
	_owned_mats.append(dm_mat)

	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	grad.colors = PackedColorArray([Color(1.0, 0.84, 0.56, 0.0), Color(1.0, 0.84, 0.56, 0.65), Color(1.0, 0.84, 0.56, 0.55), Color(1.0, 0.84, 0.56, 0.0)])
	var ramp: GradientTexture1D = GradientTexture1D.new()
	ramp.gradient = grad

	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.055, 0.055)
	quad.material = dm_mat

	var gp: GPUParticles3D = GPUParticles3D.new()
	gp.name = "WHServiceBayDustMotes"
	gp.position = Vector3(-6.00, 3.10, -0.50)
	gp.amount = 42
	gp.lifetime = 7.5
	gp.preprocess = 5.0
	gp.visibility_aabb = AABB(Vector3(-4.5, -2.5, -5.5), Vector3(9.0, 5.0, 11.0))

	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(3.6, 2.1, 4.4)
	pm.direction = Vector3(0.25, 0.15, 0.10)
	pm.spread = 45.0
	pm.initial_velocity_min = 0.06
	pm.initial_velocity_max = 0.18
	pm.gravity = Vector3(0.0, -0.008, 0.0)
	pm.scale_min = 0.7
	pm.scale_max = 1.45
	pm.color_ramp = ramp
	gp.process_material = pm
	gp.draw_pass_1 = quad
	add_child(gp)
	_dust_particles.append(gp)


func _make_beam_cone_shader(sh: Shader, seed_val: float, intensity: float = 0.050) -> ShaderMaterial:
	var cm: ShaderMaterial = ShaderMaterial.new()
	cm.shader = sh
	cm.set_shader_parameter("beam_color", Color("#f2a246"))
	cm.set_shader_parameter("beam_core_color", Color("#ffd594"))
	cm.set_shader_parameter("beam_intensity", intensity)
	cm.set_shader_parameter("edge_falloff", 2.35)
	cm.set_shader_parameter("entry_fade_end", 0.08)
	cm.set_shader_parameter("length_falloff", 1.55)
	cm.set_shader_parameter("depth_fade_distance", 1.2)
	cm.set_shader_parameter("near_fade_start", 0.6)
	cm.set_shader_parameter("near_fade_end", 2.0)
	cm.set_shader_parameter("haze_drift_speed", 0.04)
	cm.set_shader_parameter("beam_seed", seed_val)
	_owned_shaders.append(cm)
	_owned_mats.append(cm)
	return cm


func _make_interior_garage_floor_mat() -> Material:
	var sh: Shader = load(PATH_FLOOR_SHADER) as Shader if ResourceLoader.exists(PATH_FLOOR_SHADER) else null
	if sh == null:
		return _make_std("WHGarageFloorFallback", Color("#3a3c3a"), 0.0, 0.78)
	var sm: ShaderMaterial = ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("tile_size_m", 3.2)
	sm.set_shader_parameter("concrete_tint", Color(0.28, 0.29, 0.28, 1.0))
	sm.set_shader_parameter("desaturate_amount", 0.58)
	sm.set_shader_parameter("slab_joint_size_m", 2.0)
	sm.set_shader_parameter("slab_joint_strength", 0.78)
	sm.set_shader_parameter("dry_roughness", 0.72)
	sm.set_shader_parameter("dry_normal_scale", 1.05)
	sm.set_shader_parameter("puddle_coverage", 0.0)
	sm.set_shader_parameter("oil_sheen_strength", 0.18)
	sm.set_shader_parameter("corridor_half_width", 1400.0)
	sm.set_shader_parameter("luma_reference", 0.28)
	for pair: Array in [
		[PATH_GARAGE_DIFF, "albedo_tex"],
		[PATH_GARAGE_NOR, "normal_tex"],
		[PATH_GARAGE_ARM, "arm_tex"],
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


func _build_glb_slot_map(mat_conc: Material) -> Dictionary:
	var wall_sh: Shader = load(PATH_WALL_GRIME_SHADER) as Shader if ResourceLoader.exists(PATH_WALL_GRIME_SHADER) else null
	var painted_wall_sh: Shader = load(PATH_PAINTED_WALL_SHADER) as Shader if ResourceLoader.exists(PATH_PAINTED_WALL_SHADER) else null
	var enamel_sh: Shader = load(PATH_ENAMEL_SHADER) as Shader if ResourceLoader.exists(PATH_ENAMEL_SHADER) else null
	var metal_wear_sh: Shader = load(PATH_METAL_WEAR_SHADER) as Shader if ResourceLoader.exists(PATH_METAL_WEAR_SHADER) else null

	var mat_precast_walls: Material
	if wall_sh != null:
		var wg: ShaderMaterial = ShaderMaterial.new()
		wg.shader = wall_sh
		wg.set_shader_parameter("concrete_tint", Color(0.32, 0.34, 0.32, 1.0))
		wg.set_shader_parameter("desaturate_amount", 0.72)
		wg.set_shader_parameter("uv_scale", 0.34)
		wg.set_shader_parameter("normal_strength", 1.45)
		wg.set_shader_parameter("dry_roughness", 0.86)
		wg.set_shader_parameter("base_grime_strength", 0.0)
		wg.set_shader_parameter("streak_strength", 0.82)
		wg.set_shader_parameter("sill_y", 9.40)
		wg.set_shader_parameter("ceiling_y", 11.40)
		wg.set_shader_parameter("luma_reference", 0.38)
		wg.set_shader_parameter("soot_max_mix", 0.54)
		wg.set_shader_parameter("tie_hole_strength", 0.72)
		for pair: Array in [
			[PATH_PRECAST_DIFF, "albedo_tex"],
			[PATH_PRECAST_NOR, "normal_tex"],
			[PATH_PRECAST_ARM, "arm_tex"],
		]:
			var tp: String = str(pair[0])
			if ResourceLoader.exists(tp):
				var tx: Texture2D = load(tp) as Texture2D
				if tx != null:
					wg.set_shader_parameter(str(pair[1]), tx)
					_owned_textures.append(tx)
		_owned_shaders.append(wg)
		_owned_mats.append(wg)
		mat_precast_walls = wg
	else:
		mat_precast_walls = _make_std("WHPrecastWalls", Color("#5a5f5a"), 0.0, 0.90)

	var mat_dado_olive: Material
	if painted_wall_sh != null:
		var dg: ShaderMaterial = ShaderMaterial.new()
		dg.shader = painted_wall_sh
		dg.set_shader_parameter("paint_color", Color("#2f4234"))
		dg.set_shader_parameter("under_plaster_color", Color("#4a4d4a"))
		dg.set_shader_parameter("uv_scale", 0.72)
		dg.set_shader_parameter("normal_strength", 1.30)
		dg.set_shader_parameter("base_roughness", 0.46)
		dg.set_shader_parameter("peel_amount", 0.62)
		dg.set_shader_parameter("scuff_strength", 0.0)
		dg.set_shader_parameter("damp_strength", 0.0)
		dg.set_shader_parameter("streak_strength", 0.45)
		dg.set_shader_parameter("tex_peel_blend", 0.72)
		for pair: Array in [
			[PATH_PEEL_DIFF, "albedo_tex"],
			[PATH_PEEL_NOR, "normal_tex"],
			[PATH_PEEL_ARM, "arm_tex"],
		]:
			var tp: String = str(pair[0])
			if ResourceLoader.exists(tp):
				var tx: Texture2D = load(tp) as Texture2D
				if tx != null:
					dg.set_shader_parameter(str(pair[1]), tx)
					_owned_textures.append(tx)
		_owned_shaders.append(dg)
		_owned_mats.append(dg)
		mat_dado_olive = dg
	else:
		mat_dado_olive = _make_std("WHDadoOliveFallback", Color("#2f4234"), 0.0, 0.56)

	var mat_brick: StandardMaterial3D = _make_textured_std(
		"WHBrickPlinth2K", Color("#b49682"), 0.0, 0.90,
		PATH_BRICK_DIFF, PATH_BRICK_NOR, PATH_BRICK_ARM, Vector3(0.45, 0.45, 0.45), 1.30
	)
	var mat_corr: StandardMaterial3D = _make_textured_std(
		"WHCladRoof2K", Color("#545e5a"), 0.52, 0.60,
		PATH_CORR_DIFF, PATH_CORR_NOR, PATH_CORR_ARM, Vector3(0.45, 0.45, 0.45), 1.25
	)
	var mat_planks: StandardMaterial3D = _make_textured_std(
		"WHWeatheredPlanks2K", Color("#a89070"), 0.0, 0.84,
		PATH_PLANKS_DIFF, PATH_PLANKS_NOR, PATH_PLANKS_ARM, Vector3(0.85, 0.85, 0.85), 1.30
	)
	var mat_rust: StandardMaterial3D = _make_textured_std(
		"WHRustMetal2K", Color("#6e4d3a"), 0.45, 0.78,
		PATH_RUST03_DIFF, PATH_RUST03_NOR, PATH_RUST03_ARM, Vector3(0.65, 0.65, 0.65), 1.30
	)

	var mat_olive: Material = _make_weathered_enamel(
		enamel_sh, Color("#263a2c"),
		PATH_GREEN_METAL_DIFF, PATH_GREEN_METAL_NOR, PATH_GREEN_METAL_ARM,
		0.36, 0.28, 0.56, 4.45, 8.40, 1.05, 0.22, 0.48
	)
	var mat_red: Material = _make_weathered_enamel(
		enamel_sh, Color("#96241b"),
		PATH_PAINTED_METAL_DIFF, PATH_PAINTED_METAL_NOR, PATH_PAINTED_METAL_ARM,
		0.38, 0.26, 0.52, 4.45, 10.20, 1.05, 0.20, 0.46
	)

	var mat_yellow: Material
	if metal_wear_sh != null:
		var yw: ShaderMaterial = ShaderMaterial.new()
		yw.shader = metal_wear_sh
		yw.set_shader_parameter("wear_mode", 0)
		yw.set_shader_parameter("base_color", Color("#c88e18"))
		yw.set_shader_parameter("secondary_color", Color("#3a2014"))
		yw.set_shader_parameter("uv_scale", 0.85)
		yw.set_shader_parameter("normal_strength", 1.25)
		yw.set_shader_parameter("base_roughness", 0.48)
		yw.set_shader_parameter("base_metallic", 0.22)
		yw.set_shader_parameter("wear_amount", 0.58)
		yw.set_shader_parameter("kickplate_y_max", 10.60)
		for pair: Array in [
			[PATH_PAINTED_METAL_DIFF, "albedo_tex"],
			[PATH_PAINTED_METAL_NOR, "normal_tex"],
			[PATH_PAINTED_METAL_ARM, "arm_tex"],
		]:
			var tp: String = str(pair[0])
			if ResourceLoader.exists(tp):
				var tx: Texture2D = load(tp) as Texture2D
				if tx != null:
					yw.set_shader_parameter(str(pair[1]), tx)
					_owned_textures.append(tx)
		_owned_shaders.append(yw)
		_owned_mats.append(yw)
		mat_yellow = yw
	else:
		mat_yellow = _make_weathered_enamel(
			enamel_sh, Color("#d4941a"),
			PATH_PAINTED_METAL_DIFF, PATH_PAINTED_METAL_NOR, PATH_PAINTED_METAL_ARM,
			0.36, 0.24, 0.48, 4.45, 10.20, 1.15, 0.16, 0.48
		)

	return {
		"forged_steel": _shared_mats.get("forged_steel", _make_std("WHSteel", Color("#2a2f32"), 0.84, 0.44)),
		"rusted_iron": mat_rust,
		"concrete_dark": mat_conc,
		"precast_concrete": mat_precast_walls,
		"brick_ochre": mat_brick,
		"dado_olive": mat_dado_olive,
		"corrugated_cladding": mat_corr,
		"enamel_olive": mat_olive,
		"alarm_red": mat_red,
		"hazard_yellow": mat_yellow,
		"brass": _shared_mats.get("brass", _make_std("WHBrass", Color("#b88e3a"), 0.86, 0.32)),
		"chrome_steel": _make_std("WHChrome", Color("#bdc4ca"), 0.92, 0.22),
		"rubber_black": _make_std("WHRubber", Color("#141517"), 0.02, 0.86),
		"wood_crate": mat_planks,
		"glass_window": _make_glass("WHGlass", Color(0.32, 0.42, 0.46, 0.42)),
		"plaque_pad": _shared_mats.get("plaque_pad", _make_std("WHPlaque", Color("#141816"), 0.18, 0.68)),
		"lamp_lens": _make_emissive("WHLens", Color("#fce7b8"), Color("#ffcf78"), 0.90),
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
	rgh: float
) -> Material:
	if sh == null:
		return _make_std("WHEnamelFallback", col, met, rgh)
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
	sm.set_shader_parameter("soot_strength", 0.50)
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
			var a: float = clampf(1.0 - SovietGasStation3D.smoothstep_f(0.28, lobe, r), 0.0, 1.0)
			img.set_pixel(px, py, Color(0.030, 0.033, 0.028, a * 0.86))
	return ImageTexture.create_from_image(img)


func _apply_slot_materials(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				var mname: String = smat.resource_name.to_lower() if smat != null else mi.name.to_lower()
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
