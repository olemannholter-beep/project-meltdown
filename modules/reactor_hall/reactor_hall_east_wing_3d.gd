@tool
class_name ReactorHallEastWing3D
extends Node3D

## Monumental East L-Wing Extension (94.0m x 44.0m x 28.0m = 4,136 m^2) for ReactorHall3D.
## Floor stays 100% empty & open for future equipment; all rich industrial CAD density
## sits overhead / under-roof (Pratt trusses, purlins, wind X-bracing, corrugated soffit,
## crane girders, suspended catwalk, GOST pipe mains, HVAC ducts, high-bay sodium pendants)
## using Poly Haven API CC0 PBR textures, MultiMesh batching, analytical BoxShape3D proxies,
## and zero shadow-casting lights to sustain >= 60.0 FPS at native 4K.

const EAST_WING_X0: float = 21.00
const EAST_WING_X1: float = 115.00
const EAST_WING_Z_SOUTH: float = -82.00
const EAST_WING_Z_NORTH: float = -126.00
const EAST_WING_HEIGHT: float = 28.00
const EAST_WING_LEN_X: float = EAST_WING_X1 - EAST_WING_X0  # 94.0m
const EAST_WING_WIDTH_Z: float = EAST_WING_Z_SOUTH - EAST_WING_Z_NORTH  # 44.0m
const EW_MID_X: float = (EAST_WING_X0 + EAST_WING_X1) * 0.5  # 68.0m
const EW_MID_Z: float = (EAST_WING_Z_SOUTH + EAST_WING_Z_NORTH) * 0.5  # -104.0m

const EW_BAYS: int = 14
const EW_CRANE_Y_LOWER: float = 10.60
const EW_CRANE_Y_UPPER: float = 20.40
const EW_TRUSS_BOT_Y: float = 24.45
const EW_TRUSS_TOP_Y: float = 27.35

const PATH_WEATHERED_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_DUST_MOTE_SHADER: String = "res://modules/turbine_hall/shaders/dust_mote_soft.gdshader"

const PATH_CORR_IRON_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_CORR_IRON_NOR: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_CORR_IRON_ARM: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_arm_2k.png"

const PATH_GRATE_DIFF: String = "res://assets/materials/polyhaven/metal_grate_rusty/metal_grate_rusty_diff_2k.png"
const PATH_GRATE_NOR: String = "res://assets/materials/polyhaven/metal_grate_rusty/metal_grate_rusty_nor_gl_2k.png"
const PATH_GRATE_ARM: String = "res://assets/materials/polyhaven/metal_grate_rusty/metal_grate_rusty_arm_2k.png"

const PATH_BOX_SHEET_DIFF: String = "res://assets/materials/polyhaven/box_profile_metal_sheet/box_profile_metal_sheet_diff_1k.png"
const PATH_BOX_SHEET_NOR: String = "res://assets/materials/polyhaven/box_profile_metal_sheet/box_profile_metal_sheet_nor_gl_1k.png"
const PATH_BOX_SHEET_ARM: String = "res://assets/materials/polyhaven/box_profile_metal_sheet/box_profile_metal_sheet_arm_1k.png"

const PATH_PLATE02_DIFF: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_diff_2k.png"
const PATH_PLATE02_NOR: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_PLATE02_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"

const PATH_PILASTER_COL_GLB: String = "res://assets/models/reactor_hall/reactor_cathedral_pilaster_column.glb"
const PATH_LOUVER_BAY_GLB: String = "res://assets/models/turbine_hall/th_wall_acoustic_louver_bay.glb"

var _mat_roof_corrugated: Material = null
var _mat_catwalk_grate: Material = null
var _mat_truss_steel: Material = null
var _mat_hvac_duct: Material = null
var _mat_pendant_bulb: StandardMaterial3D = null
var _reflection_probe: ReflectionProbe = null
var _owned_vfx_mats: Array[Material] = []
var _vfx_emitters: Array[GPUParticles3D] = []


func _exit_tree() -> void:
	for gp: GPUParticles3D in _vfx_emitters:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.process_material = null
			gp.draw_pass_1 = null
	_vfx_emitters.clear()
	_owned_vfx_mats.clear()
	_mat_roof_corrugated = null
	_mat_catwalk_grate = null
	_mat_truss_steel = null
	_mat_hvac_duct = null
	_mat_pendant_bulb = null
	_reflection_probe = null
	Sector84MeshBatcher.cleanup_batches(self)


func get_reflection_probe() -> ReflectionProbe:
	return _reflection_probe


func get_pendant_bulb_material() -> StandardMaterial3D:
	return _mat_pendant_bulb


func get_wing_bounds() -> AABB:
	return AABB(
		Vector3(EAST_WING_X0, 0.0, EAST_WING_Z_NORTH),
		Vector3(EAST_WING_LEN_X, EAST_WING_HEIGHT, EAST_WING_WIDTH_Z)
	)


func build_east_wing(
	hall: ReactorHall3D,
	mats: Dictionary,
	facility_lights: Array[Dictionary],
	beacon_lights: Array[OmniLight3D]
) -> void:
	for existing: Node in get_children():
		existing.queue_free()

	_init_polyhaven_roof_materials(hall)
	_build_empty_floor(hall, mats)
	_build_perimeter_shell_and_clerestory(hall, mats)
	_build_junction_portal_framing(hall, mats)
	_build_roof_trusses_purlins_and_bracing(hall, mats)
	_build_overhead_crane_girders_and_catwalk(hall, mats)
	_build_overhead_pipes_trays_and_hvac(hall, mats)
	_build_pendant_highbay_luminaires(hall, mats)
	_build_lighting_probe_and_dust(hall, mats, facility_lights, beacon_lights)
	var ew_excl: Array[Node] = []
	for gp_e: GPUParticles3D in _vfx_emitters:
		if is_instance_valid(gp_e):
			ew_excl.append(gp_e)
	Sector84MeshBatcher.batch_static_primitives(self, ew_excl, 32.0)
	Sector84MeshBatcher.batch_static_array_meshes(self, ew_excl, 32.0)


func _init_polyhaven_roof_materials(hall: ReactorHall3D) -> void:
	var weathered_shader: Shader = load(PATH_WEATHERED_SHADER) as Shader

	_mat_roof_corrugated = hall._make_ph_triplanar_mat(
		PATH_CORR_IRON_DIFF,
		PATH_CORR_IRON_NOR,
		PATH_CORR_IRON_ARM,
		Color("#3e4644"),
		Vector3(0.32, 0.32, 0.32),
		0.72,
		0.58,
		1.05,
		true
	)

	_mat_catwalk_grate = hall._make_ph_triplanar_mat(
		PATH_GRATE_DIFF,
		PATH_GRATE_NOR,
		PATH_GRATE_ARM,
		Color("#555b58"),
		Vector3(0.85, 0.85, 0.85),
		0.68,
		0.75,
		1.10,
		true
	)

	_mat_hvac_duct = hall._make_ph_triplanar_mat(
		PATH_BOX_SHEET_DIFF,
		PATH_BOX_SHEET_NOR,
		PATH_BOX_SHEET_ARM,
		Color("#4a5550"),
		Vector3(0.42, 0.42, 0.42),
		0.62,
		0.68,
		0.95,
		true
	)

	var p2_diff: Texture2D = load(PATH_PLATE02_DIFF) as Texture2D
	var p2_nor: Texture2D = load(PATH_PLATE02_NOR) as Texture2D
	var p2_arm: Texture2D = load(PATH_PLATE02_ARM) as Texture2D
	if weathered_shader != null and p2_diff != null and p2_nor != null and p2_arm != null:
		_mat_truss_steel = hall._make_weathered_mat(
			weathered_shader,
			3,
			"#2f3735",
			"#562615",
			0.75,
			1.55,
			0.48,
			0.74,
			0.74,
			p2_diff,
			p2_nor,
			p2_arm
		)
	else:
		_mat_truss_steel = hall._make_ph_triplanar_mat(
			PATH_PLATE02_DIFF,
			PATH_PLATE02_NOR,
			PATH_PLATE02_ARM,
			Color("#2f3735"),
			Vector3(0.38, 0.38, 0.38),
			0.64,
			0.74,
			0.95,
			true
		)

	_mat_pendant_bulb = StandardMaterial3D.new()
	_mat_pendant_bulb.albedo_color = Color("#ffd594")
	_mat_pendant_bulb.roughness = 0.24
	_mat_pendant_bulb.emission_enabled = true
	_mat_pendant_bulb.emission = Color("#ffb648")
	_mat_pendant_bulb.emission_energy_multiplier = 3.2


func _build_empty_floor(hall: ReactorHall3D, mats: Dictionary) -> void:
	var floor_root: Node3D = Node3D.new()
	floor_root.name = "EastWingEmptyFloor"
	add_child(floor_root)

	var mat_floor: Material = mats.get("wet_floor") as Material
	# 4 x 2 battle-worn concrete slab tiles cleanly abutting X = +21.00 (zero floor props!)
	var x_splits: Array[float] = [21.00, 44.50, 68.00, 91.50, 115.00]
	var z_splits: Array[float] = [-126.00, -104.00, -82.00]
	for xi: int in range(x_splits.size() - 1):
		for zi: int in range(z_splits.size() - 1):
			hall._add_floor_slab_rect(
				floor_root,
				"EastWingFloor_%d_%d" % [xi, zi],
				x_splits[xi],
				x_splits[xi + 1],
				z_splits[zi],
				z_splits[zi + 1],
				mat_floor
			)

	hall._add_box_proxy(
		"EastWingFloorProxy",
		Vector3(EAST_WING_LEN_X, 0.40, EAST_WING_WIDTH_Z),
		Vector3(EW_MID_X, -0.20, EW_MID_Z)
	)


func _build_perimeter_shell_and_clerestory(hall: ReactorHall3D, mats: Dictionary) -> void:
	var shell: Node3D = Node3D.new()
	shell.name = "EastWingArchitecturalShell"
	add_child(shell)

	var mat_wall: Material = mats.get("cathedral_wall") as Material
	var mat_dado: Material = mats.get("cathedral_dado") as Material
	var mat_stripe: Material = mats.get("airlock_stripe") as Material
	var mat_plinth: Material = mats.get("concrete_plinth") as Material
	var mat_glass: Material = mats.get("wire_glass") as Material
	var mat_steel: Material = mats.get("dark_steel") as Material

	# South Wall (Z = -36.0) & North Wall (Z = -80.0), split around High Clerestory (Y = 12.80..17.40)
	for side_cfg: Array in [
		["South", EAST_WING_Z_SOUTH + 0.30, EAST_WING_Z_SOUTH - 0.02, EAST_WING_Z_SOUTH - 0.025, EAST_WING_Z_SOUTH + 0.18, 1.0],
		["North", EAST_WING_Z_NORTH - 0.30, EAST_WING_Z_NORTH + 0.02, EAST_WING_Z_NORTH + 0.025, EAST_WING_Z_NORTH - 0.18, -1.0],
	]:
		var wtag: String = str(side_cfg[0])
		var wall_z: float = float(side_cfg[1])
		var dado_z: float = float(side_cfg[2])
		var stripe_z: float = float(side_cfg[3])
		var trim_z: float = float(side_cfg[4])

		hall._add_mesh_box(shell, "EastWing%sLowerWall" % wtag, Vector3(EAST_WING_LEN_X + 0.60, 12.80, 0.60), Vector3(EW_MID_X + 0.30, 6.40, wall_z), mat_wall)
		hall._add_mesh_box(shell, "EastWing%sUpperWall" % wtag, Vector3(EAST_WING_LEN_X + 0.60, EAST_WING_HEIGHT - 17.40, 0.60), Vector3(EW_MID_X + 0.30, 17.40 + (EAST_WING_HEIGHT - 17.40) * 0.5, wall_z), mat_wall)
		hall._add_mesh_box(shell, "EastWing%sDado" % wtag, Vector3(EAST_WING_LEN_X, 2.40, 0.04), Vector3(EW_MID_X, 1.20, dado_z), mat_dado)
		hall._add_mesh_box(shell, "EastWing%sStripe" % wtag, Vector3(EAST_WING_LEN_X, 0.12, 0.05), Vector3(EW_MID_X, 2.44, stripe_z), mat_stripe)
		hall._add_mesh_box(shell, "EastWing%sClerestorySill" % wtag, Vector3(EAST_WING_LEN_X, 0.24, 0.85), Vector3(EW_MID_X, 12.80, trim_z), mat_plinth)
		hall._add_mesh_box(shell, "EastWing%sClerestoryHead" % wtag, Vector3(EAST_WING_LEN_X, 0.26, 0.85), Vector3(EW_MID_X, 17.40, trim_z), mat_plinth)

		hall._add_box_proxy("EastWing%sWallProxy" % wtag, Vector3(EAST_WING_LEN_X + 0.60, EAST_WING_HEIGHT, 0.60), Vector3(EW_MID_X + 0.30, EAST_WING_HEIGHT * 0.5, wall_z))
		hall._add_box_occluder(shell, "EastWing%sWallOcc" % wtag, Vector3(EAST_WING_LEN_X, 12.60, 0.42), Vector3(EW_MID_X, 6.30, wall_z))

	# Far-East Gable Wall (X = +115.0) split around High East Clerestory Strip (Y = 12.80..17.40)
	var fe_x: float = EAST_WING_X1 + 0.30
	hall._add_mesh_box(shell, "EastWingFarEastLowerWall", Vector3(0.60, 12.80, EAST_WING_WIDTH_Z + 1.20), Vector3(fe_x, 6.40, EW_MID_Z), mat_wall)
	hall._add_mesh_box(shell, "EastWingFarEastUpperWall", Vector3(0.60, EAST_WING_HEIGHT - 17.40, EAST_WING_WIDTH_Z + 1.20), Vector3(fe_x, 17.40 + (EAST_WING_HEIGHT - 17.40) * 0.5, EW_MID_Z), mat_wall)
	hall._add_mesh_box(shell, "EastWingFarEastDado", Vector3(0.04, 2.40, EAST_WING_WIDTH_Z), Vector3(EAST_WING_X1 - 0.02, 1.20, EW_MID_Z), mat_dado)
	hall._add_mesh_box(shell, "EastWingFarEastStripe", Vector3(0.05, 0.12, EAST_WING_WIDTH_Z), Vector3(EAST_WING_X1 - 0.025, 2.44, EW_MID_Z), mat_stripe)
	hall._add_mesh_box(shell, "EastWingFarEastClerestorySill", Vector3(0.85, 0.24, EAST_WING_WIDTH_Z), Vector3(EAST_WING_X1 + 0.18, 12.80, EW_MID_Z), mat_plinth)
	hall._add_mesh_box(shell, "EastWingFarEastClerestoryHead", Vector3(0.85, 0.26, EAST_WING_WIDTH_Z), Vector3(EAST_WING_X1 + 0.18, 17.40, EW_MID_Z), mat_plinth)
	hall._add_box_proxy("EastWingFarEastWallProxy", Vector3(0.60, EAST_WING_HEIGHT, EAST_WING_WIDTH_Z + 0.80), Vector3(fe_x, EAST_WING_HEIGHT * 0.5, EW_MID_Z))
	hall._add_box_occluder(shell, "EastWingFarEastWallOcc", Vector3(0.42, 12.60, EAST_WING_WIDTH_Z), Vector3(fe_x, 6.30, EW_MID_Z))

	# Structural Roof Deck + Weathered Corrugated Steel Roof Soffit Deck
	hall._add_mesh_box(shell, "EastWingRoofDeck", Vector3(EAST_WING_LEN_X + 1.20, 0.55, EAST_WING_WIDTH_Z + 1.20), Vector3(EW_MID_X, EAST_WING_HEIGHT + 0.25, EW_MID_Z), mat_wall)
	var soffit_mi: MeshInstance3D = hall._add_mesh_box(shell, "EastWingCorrugatedSoffitDeck", Vector3(EAST_WING_LEN_X - 0.20, 0.16, EAST_WING_WIDTH_Z - 0.20), Vector3(EW_MID_X, EAST_WING_HEIGHT - 0.12, EW_MID_Z), _mat_roof_corrugated)
	soffit_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hall._add_box_proxy("EastWingRoofProxy", Vector3(EAST_WING_LEN_X + 0.60, 0.55, EAST_WING_WIDTH_Z + 0.60), Vector3(EW_MID_X, EAST_WING_HEIGHT + 0.25, EW_MID_Z))
	hall._add_box_occluder(shell, "EastWingRoofOcc", Vector3(EAST_WING_LEN_X + 0.40, 0.35, EAST_WING_WIDTH_Z + 0.40), Vector3(EW_MID_X, EAST_WING_HEIGHT + 0.25, EW_MID_Z))

	# 28m Monumental Pilasters (N/S + Far-East) + Clerestory Glass, Lightwells & Mullions + High Acoustic Louver Bays
	var ew_step: float = EAST_WING_LEN_X / float(EW_BAYS)
	var pilaster_xfs: Array[Transform3D] = []
	var ns_glass_xfs: Array[Transform3D] = []
	var ns_lightwell_xfs: Array[Transform3D] = []
	var ns_mull_v: Array[Transform3D] = []
	var ns_mull_h: Array[Transform3D] = []
	var louver_xfs: Array[Transform3D] = []

	for bi: int in range(1, EW_BAYS + 1):
		var px: float = EAST_WING_X0 + float(bi) * ew_step
		# South wall pilaster facing North (-PI*0.5? Check: pilaster faces +X at rot_y=0, so facing -Z (North) = rot_y = +PI*0.5, facing +Z (South) = rot_y = -PI*0.5)
		pilaster_xfs.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(px, 0.0, EAST_WING_Z_SOUTH - 0.10)))
		pilaster_xfs.append(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(px, 0.0, EAST_WING_Z_NORTH + 0.10)))
		if bi < EW_BAYS:
			hall._add_box_proxy("EWColProxy_S_%d" % bi, Vector3(1.24, EAST_WING_HEIGHT, 1.50), Vector3(px, EAST_WING_HEIGHT * 0.5, EAST_WING_Z_SOUTH - 0.55))
			hall._add_box_proxy("EWColProxy_N_%d" % bi, Vector3(1.24, EAST_WING_HEIGHT, 1.50), Vector3(px, EAST_WING_HEIGHT * 0.5, EAST_WING_Z_NORTH + 0.55))

		# Clerestory bay (between bi-1 and bi)
		var bay_cx: float = px - ew_step * 0.5
		var win_w: float = ew_step - 1.35
		var win_h: float = 4.30
		var win_cy: float = 15.10
		for z_cfg: Array in [
			[1.0, EAST_WING_Z_SOUTH + 0.42, EAST_WING_Z_SOUTH + 1.35],
			[-1.0, EAST_WING_Z_NORTH - 0.42, EAST_WING_Z_NORTH - 1.35],
		]:
			var s_sign: float = float(z_cfg[0])
			var wz: float = float(z_cfg[1])
			var lwz: float = float(z_cfg[2])
			ns_glass_xfs.append(Transform3D(Basis.IDENTITY, Vector3(bay_cx, win_cy, wz)))
			ns_lightwell_xfs.append(Transform3D(Basis.IDENTITY, Vector3(bay_cx, win_cy, lwz)))
			for vi: int in range(5):
				var vx: float = bay_cx - win_w * 0.40 + float(vi) * (win_w * 0.20)
				ns_mull_v.append(Transform3D(Basis.IDENTITY, Vector3(vx, win_cy, wz - s_sign * 0.08)))
			for hi: int in range(3):
				var hy: float = win_cy - win_h * 0.28 + float(hi) * (win_h * 0.28)
				ns_mull_h.append(Transform3D(Basis.IDENTITY, Vector3(bay_cx, hy, wz - s_sign * 0.08)))

		# High acoustic louver bays mounted at Y = 6.20m (keeps lower walls & floor completely clean!)
		if bi % 2 == 1 and bi < EW_BAYS:
			louver_xfs.append(Transform3D(Basis(Vector3.UP, PI), Vector3(bay_cx, 6.20, EAST_WING_Z_SOUTH - 0.04)))
			louver_xfs.append(Transform3D(Basis.IDENTITY, Vector3(bay_cx, 6.20, EAST_WING_Z_NORTH + 0.04)))

	# 5 Intermediate Pilasters + 6 Clerestory Bays along Far-East Wall (X = +115.0)
	var fe_bays: int = 6
	var fe_step: float = EAST_WING_WIDTH_Z / float(fe_bays)
	var fe_glass_xfs: Array[Transform3D] = []
	var fe_lightwell_xfs: Array[Transform3D] = []
	var fe_mull_v: Array[Transform3D] = []
	var fe_mull_h: Array[Transform3D] = []
	for fi: int in range(fe_bays):
		var cz: float = EAST_WING_Z_SOUTH - float(fi) * fe_step
		if fi > 0:
			pilaster_xfs.append(Transform3D(Basis(Vector3.UP, PI), Vector3(EAST_WING_X1 - 0.10, 0.0, cz)))
			hall._add_box_proxy("EWColProxy_FE_%d" % fi, Vector3(1.50, EAST_WING_HEIGHT, 1.24), Vector3(EAST_WING_X1 - 0.55, EAST_WING_HEIGHT * 0.5, cz))
		var fbay_cz: float = cz - fe_step * 0.5
		var fwin_w: float = fe_step - 1.35
		fe_glass_xfs.append(Transform3D(Basis.IDENTITY, Vector3(EAST_WING_X1 + 0.42, 15.10, fbay_cz)))
		fe_lightwell_xfs.append(Transform3D(Basis.IDENTITY, Vector3(EAST_WING_X1 + 1.35, 15.10, fbay_cz)))
		for vi: int in range(5):
			var vz: float = fbay_cz - fwin_w * 0.40 + float(vi) * (fwin_w * 0.20)
			fe_mull_v.append(Transform3D(Basis.IDENTITY, Vector3(EAST_WING_X1 + 0.34, 15.10, vz)))
		for hi: int in range(3):
			var hy: float = 15.10 - 4.30 * 0.28 + float(hi) * (4.30 * 0.28)
			fe_mull_h.append(Transform3D(Basis.IDENTITY, Vector3(EAST_WING_X1 + 0.34, hy, fbay_cz)))
		if fi % 2 == 0:
			louver_xfs.append(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(EAST_WING_X1 - 0.04, 6.20, fbay_cz)))

	if ResourceLoader.exists(PATH_PILASTER_COL_GLB):
		hall._spawn_glb_multimesh_group(shell, "EastWingPilastersMM", PATH_PILASTER_COL_GLB, pilaster_xfs, false)
	if ResourceLoader.exists(PATH_LOUVER_BAY_GLB):
		hall._spawn_glb_multimesh_group(shell, "EastWingHighLouversMM", PATH_LOUVER_BAY_GLB, louver_xfs, false, 110.0)

	hall._spawn_mm_boxes(shell, "EW_NS_ClerestoryGlassMM", Vector3(ew_step - 1.35, 4.30, 0.08), ns_glass_xfs, mat_glass, false)
	hall._spawn_mm_boxes(shell, "EW_NS_ClerestoryWellMM", Vector3(ew_step - 0.90, 5.10, 0.20), ns_lightwell_xfs, mat_wall, false)
	hall._spawn_mm_boxes(shell, "EW_NS_MullV_MM", Vector3(0.065, 4.28, 0.09), ns_mull_v, mat_steel, false)
	hall._spawn_mm_boxes(shell, "EW_NS_MullH_MM", Vector3(ew_step - 1.35, 0.065, 0.09), ns_mull_h, mat_steel, false)

	hall._spawn_mm_boxes(shell, "EW_FE_ClerestoryGlassMM", Vector3(0.08, 4.30, fe_step - 1.35), fe_glass_xfs, mat_glass, false)
	hall._spawn_mm_boxes(shell, "EW_FE_ClerestoryWellMM", Vector3(0.20, 5.10, fe_step - 0.90), fe_lightwell_xfs, mat_wall, false)
	hall._spawn_mm_boxes(shell, "EW_FE_MullV_MM", Vector3(0.09, 4.28, 0.065), fe_mull_v, mat_steel, false)
	hall._spawn_mm_boxes(shell, "EW_FE_MullH_MM", Vector3(0.09, 0.065, fe_step - 1.35), fe_mull_h, mat_steel, false)


func _build_junction_portal_framing(hall: ReactorHall3D, mats: Dictionary) -> void:
	var portal: Node3D = Node3D.new()
	portal.name = "EastWingJunctionPortalFraming"
	add_child(portal)

	var mat_steel: Material = _mat_truss_steel if _mat_truss_steel != null else (mats.get("dark_steel") as Material)
	var mat_iron: Material = mats.get("cast_iron") as Material
	var mat_chevron: Material = mats.get("door_chevron") as Material

	# Riveted box-portal jamb columns framing monumental 36.0m cathedral opening (Z = -86.0..-122.0)
	for jp_cfg: Array in [
		["MainOpen_SouthJamb", -86.00, 1.0],
		["MainOpen_NorthJamb", -122.00, -1.0],
	]:
		var j_name: String = str(jp_cfg[0])
		var jz: float = float(jp_cfg[1])
		var sgn: float = float(jp_cfg[2])
		hall._add_mesh_box(portal, "%s_BoxCol" % j_name, Vector3(0.84, 24.45, 0.56), Vector3(EAST_WING_X0 + 0.16, 12.225, jz), mat_steel)
		hall._add_mesh_box(portal, "%s_Plinth" % j_name, Vector3(1.12, 0.42, 0.88), Vector3(EAST_WING_X0 + 0.16, 0.21, jz), mat_iron)
		hall._add_mesh_box(portal, "%s_HazardBand" % j_name, Vector3(0.86, 1.35, 0.58), Vector3(EAST_WING_X0 + 0.16, 1.15, jz), mat_chevron)
		# Overhead diagonal steel knee-brace tying portal jamb cleanly into Y=24.45m transfer girder
		hall._add_mesh_box(portal, "%s_KneeBrace" % j_name, Vector3(0.46, 0.26, 3.10), Vector3(EAST_WING_X0 + 0.16, 23.35, jz - sgn * 1.10), mat_steel, Vector3(sgn * 45.0, 0.0, 0.0))

	# Structural transfer header girder above MainOpen (-86.0..-122.0)
	for hdr_cfg: Array in [
		["MainOpen", -86.00, -122.00],
	]:
		var htag: String = str(hdr_cfg[0])
		var z0: float = float(hdr_cfg[1])
		var z1: float = float(hdr_cfg[2])
		var hlen: float = absf(z0 - z1)
		var hcz: float = (z0 + z1) * 0.5
		hall._add_mesh_box(portal, "%s_TransferBeam" % htag, Vector3(0.92, 0.72, hlen), Vector3(EAST_WING_X0 + 0.16, EW_TRUSS_BOT_Y - 0.15, hcz), mat_steel)
		# Tension hanger rods tying existing East RZM (10.6m) & Upper 250T (20.4m) crane girders to the 24.45m transfer beam!
		var n_hangers: int = 6
		for hi: int in range(1, n_hangers + 1):
			var hz: float = lerpf(z0, z1, float(hi) / float(n_hangers + 1))
			if hi == 3 or hi == 4:
				# Skip center-sign hanger overlap; sign girder already anchors cleanly at Y = 12.60m
				continue
			hall._add_mesh_cyl(portal, "%s_CraneHanger_%d" % [htag, hi], 0.075, 13.85, Vector3(EAST_WING_X0 - 0.12, 17.52, hz), mat_steel, Vector3.ZERO, 8)
			hall._add_mesh_box(portal, "%s_CraneTieGusset_%d" % [htag, hi], Vector3(1.85, 0.32, 0.36), Vector3(EAST_WING_X0 - 0.75, 20.02, hz), mat_steel)
			hall._add_mesh_box(portal, "%s_LowerTieGusset_%d" % [htag, hi], Vector3(2.15, 0.28, 0.34), Vector3(EAST_WING_X0 - 0.90, 10.33, hz), mat_steel)

	# Steel suspension rods supporting GrandJunctionSignBackingGirder cleanly from the 24.45m transfer beam at its left/right ends
	for srod_z: float in [-99.50, -108.50]:
		hall._add_mesh_cyl(portal, "GrandJunctionSignRod_%d" % int(-srod_z), 0.055, 11.20, Vector3(EAST_WING_X0 + 0.16, 18.85, srod_z), mat_steel, Vector3.ZERO, 8)

	# Heavy Steel Header Bridge Sign Beam across Grand L-Junction Opening at Y = 12.60m (clears RZM crane girder sightline!)
	hall._add_mesh_box(portal, "GrandJunctionSignBackingGirder", Vector3(0.42, 1.35, 9.20), Vector3(EAST_WING_X0 + 0.16, 12.60, -104.00), mat_steel)
	hall._add_plaque(
		portal,
		"GrandJunctionWestSign",
		Vector3(EAST_WING_X0 - 0.06, 12.60, -104.00),
		Vector3(0.0, -90.0, 0.0),
		8.20,
		1.15,
		"ВОСТОЧНЫЙ ЗАЛ • СЕКТОР 84",
		"РЕЗЕРВНЫЙ ПРОЛЁТ • 4136 М² • ТЕХНИЧЕСКАЯ ЗОНА",
		Color("#ffb000"),
		false,
		false
	)
	hall._add_plaque(
		portal,
		"GrandJunctionEastSign",
		Vector3(EAST_WING_X0 + 0.38, 12.60, -104.00),
		Vector3(0.0, 90.0, 0.0),
		8.20,
		1.15,
		"РЕАКТОРНЫЙ ЗАЛ • БЛОК №4",
		"СХЕМА «Е» • ТВС ХРАНИЛИЩЕ И ЖД ПОРТАЛ",
		Color("#ffb000"),
		false,
		false
	)


func _build_roof_trusses_purlins_and_bracing(hall: ReactorHall3D, mats: Dictionary) -> void:
	var roof_grp: Node3D = Node3D.new()
	roof_grp.name = "EastWingRoofRaftersAndBracing"
	add_child(roof_grp)

	var mat_steel: Material = _mat_truss_steel if _mat_truss_steel != null else (mats.get("dark_steel") as Material)
	var mat_iron: Material = mats.get("cast_iron") as Material

	var ew_step: float = EAST_WING_LEN_X / float(EW_BAYS)
	var span_z: float = EAST_WING_WIDTH_Z - 0.80  # 43.20m
	var panel_w: float = (span_z - 2.40) / 10.0  # 4.08m
	var truss_h: float = EW_TRUSS_TOP_Y - EW_TRUSS_BOT_Y  # 2.90m
	var slope: float = atan2(truss_h, panel_w)
	var diag_len: float = sqrt(truss_h * truss_h + panel_w * panel_w)

	var bot_xfs: Array[Transform3D] = []
	var top_xfs: Array[Transform3D] = []
	var post_xfs: Array[Transform3D] = []
	var diag_xfs: Array[Transform3D] = []
	var gusset_xfs: Array[Transform3D] = []
	var purlin_xfs: Array[Transform3D] = []
	var wind_x_xfs: Array[Transform3D] = []

	for bi: int in range(EW_BAYS + 1):
		var tx: float = EAST_WING_X0 + float(bi) * ew_step
		bot_xfs.append(Transform3D(Basis.IDENTITY, Vector3(tx, EW_TRUSS_BOT_Y, EW_MID_Z)))
		top_xfs.append(Transform3D(Basis.IDENTITY, Vector3(tx, EW_TRUSS_TOP_Y, EW_MID_Z)))
		for pi: int in range(11):
			var pz: float = (EW_MID_Z - (span_z - 2.40) * 0.5) + float(pi) * panel_w
			post_xfs.append(Transform3D(Basis.IDENTITY, Vector3(tx, (EW_TRUSS_BOT_Y + EW_TRUSS_TOP_Y) * 0.5, pz)))
			gusset_xfs.append(Transform3D(Basis.IDENTITY, Vector3(tx, EW_TRUSS_BOT_Y + 0.14, pz)))
			if pi < 10:
				var rx: float = slope if pz > EW_MID_Z else -slope
				diag_xfs.append(Transform3D(Basis(Vector3.RIGHT, rx), Vector3(tx, (EW_TRUSS_BOT_Y + EW_TRUSS_TOP_Y) * 0.5, pz + panel_w * 0.5)))

	# 7 Continuous Longitudinal E-W Purlin Beams (Y = 27.58m) + Diagonal Wind X-Bracing between Alternating Trusses
	var purlin_zs: Array[float] = [-86.5, -92.3, -98.1, -104.0, -109.9, -115.7, -121.5]
	for pz_b: float in purlin_zs:
		purlin_xfs.append(Transform3D(Basis.IDENTITY, Vector3(EW_MID_X, EW_TRUSS_TOP_Y + 0.24, pz_b)))

	var xb_span_z: float = 5.80
	var xb_diag_len: float = sqrt(ew_step * ew_step + xb_span_z * xb_span_z)
	var xb_ang: float = atan2(ew_step, xb_span_z)
	for bi: int in range(EW_BAYS):
		if bi % 2 == 0:
			var bx_mid: float = EAST_WING_X0 + (float(bi) + 0.5) * ew_step
			for z_idx: int in range(purlin_zs.size() - 1):
				var bz_mid: float = (purlin_zs[z_idx] + purlin_zs[z_idx + 1]) * 0.5
				wind_x_xfs.append(Transform3D(Basis(Vector3.UP, xb_ang), Vector3(bx_mid, EW_TRUSS_TOP_Y + 0.08, bz_mid)))
				wind_x_xfs.append(Transform3D(Basis(Vector3.UP, -xb_ang), Vector3(bx_mid, EW_TRUSS_TOP_Y + 0.08, bz_mid)))

	hall._spawn_mm_boxes(roof_grp, "EW_TrussBotChordsMM", Vector3(0.38, 0.30, span_z), bot_xfs, mat_steel, false)
	hall._spawn_mm_boxes(roof_grp, "EW_TrussTopChordsMM", Vector3(0.40, 0.32, span_z), top_xfs, mat_steel, false)
	hall._spawn_mm_boxes(roof_grp, "EW_TrussPostsMM", Vector3(0.22, 2.86, 0.18), post_xfs, mat_steel, false)
	hall._spawn_mm_boxes(roof_grp, "EW_TrussDiagsMM", Vector3(0.18, 0.18, diag_len), diag_xfs, mat_steel, false)
	hall._spawn_mm_boxes(roof_grp, "EW_TrussGussetsMM", Vector3(0.46, 0.38, 0.52), gusset_xfs, mat_iron, false)
	hall._spawn_mm_boxes(roof_grp, "EW_RoofPurlinsMM", Vector3(EAST_WING_LEN_X - 0.60, 0.24, 0.22), purlin_xfs, mat_steel, false)
	hall._spawn_mm_boxes(roof_grp, "EW_RoofWindXBracingMM", Vector3(0.14, 0.12, xb_diag_len), wind_x_xfs, mat_steel, false)


func _build_overhead_crane_girders_and_catwalk(hall: ReactorHall3D, mats: Dictionary) -> void:
	var cw_grp: Node3D = Node3D.new()
	cw_grp.name = "EastWingCraneRunwaysAndCatwalk"
	add_child(cw_grp)

	var mat_steel: Material = _mat_truss_steel if _mat_truss_steel != null else (mats.get("dark_steel") as Material)
	var mat_olive: Material = mats.get("olive_steel") as Material
	var mat_iron: Material = mats.get("cast_iron") as Material
	var mat_chevron: Material = mats.get("door_chevron") as Material

	var girder_len: float = EAST_WING_LEN_X - 1.20
	var rib_xfs: Array[Transform3D] = []
	var splice_xfs: Array[Transform3D] = []

	# Dual Crane Runway Girders along South (Z = -37.80) and North (Z = -78.20) Walls
	for z_cfg: Array in [
		["S", EAST_WING_Z_SOUTH - 1.80, -1.0],
		["N", EAST_WING_Z_NORTH + 1.80, 1.0],
	]:
		var ztag: String = str(z_cfg[0])
		var rz: float = float(z_cfg[1])
		var in_sign: float = float(z_cfg[2])

		# Lower Crane Runway (Rail Top 10.60m)
		hall._add_mesh_box(cw_grp, "EW_LowerBotFlange_%s" % ztag, Vector3(girder_len, 0.09, 0.56), Vector3(EW_MID_X, 10.12, rz), mat_steel)
		hall._add_mesh_box(cw_grp, "EW_LowerWeb_%s" % ztag, Vector3(girder_len, 0.36, 0.13), Vector3(EW_MID_X, 10.33, rz), mat_olive)
		hall._add_mesh_box(cw_grp, "EW_LowerTopFlange_%s" % ztag, Vector3(girder_len, 0.09, 0.56), Vector3(EW_MID_X, 10.52, rz), mat_steel)
		hall._add_mesh_box(cw_grp, "EW_LowerRail_%s" % ztag, Vector3(girder_len, 0.09, 0.13), Vector3(EW_MID_X, 10.58, rz), mat_iron)
		hall._add_mesh_box(cw_grp, "EW_LowerCaution_%s" % ztag, Vector3(girder_len - 0.4, 0.08, 0.02), Vector3(EW_MID_X, 10.12, rz + in_sign * 0.285), mat_chevron)

		# Upper Heavy Crane Runway (Rail Top 20.40m)
		hall._add_mesh_box(cw_grp, "EW_UpperBotFlange_%s" % ztag, Vector3(girder_len, 0.09, 0.54), Vector3(EW_MID_X, 19.72, rz), mat_steel)
		hall._add_mesh_box(cw_grp, "EW_UpperWeb_%s" % ztag, Vector3(girder_len, 0.52, 0.14), Vector3(EW_MID_X, 20.02, rz), mat_olive)
		hall._add_mesh_box(cw_grp, "EW_UpperTopFlange_%s" % ztag, Vector3(girder_len, 0.09, 0.54), Vector3(EW_MID_X, 20.32, rz), mat_steel)
		hall._add_mesh_box(cw_grp, "EW_UpperRail_%s" % ztag, Vector3(girder_len, 0.09, 0.13), Vector3(EW_MID_X, 20.38, rz), mat_iron)

		for ri: int in range(38):
			var rx_rib: float = lerpf(EAST_WING_X0 + 1.5, EAST_WING_X1 - 1.5, float(ri) / 37.0)
			rib_xfs.append(Transform3D(Basis.IDENTITY, Vector3(rx_rib, 10.33, rz + in_sign * 0.16)))
			rib_xfs.append(Transform3D(Basis.IDENTITY, Vector3(rx_rib, 20.02, rz + in_sign * 0.16)))
		for si: int in range(1, EW_BAYS):
			var sx_sp: float = EAST_WING_X0 + float(si) * (EAST_WING_LEN_X / float(EW_BAYS))
			splice_xfs.append(Transform3D(Basis.IDENTITY, Vector3(sx_sp, 10.33, rz + in_sign * 0.08)))

	hall._spawn_mm_boxes(cw_grp, "EW_GirderRibsMM", Vector3(0.045, 0.34, 0.18), rib_xfs, mat_steel, false)
	hall._spawn_mm_boxes(cw_grp, "EW_GirderSplicePlatesMM", Vector3(0.56, 0.30, 0.035), splice_xfs, mat_iron, false)

	# Suspended Overhead Steel Maintenance Catwalk (Y = 21.75m, along Z = -58.0, X = 23..113m)
	var cw_len: float = EAST_WING_LEN_X - 4.00
	var cw_y: float = 21.75
	var cw_w: float = 1.80
	var deck_mi: MeshInstance3D = hall._add_mesh_box(cw_grp, "EW_CatwalkDeckGrate", Vector3(cw_len, 0.06, cw_w), Vector3(EW_MID_X, cw_y, EW_MID_Z), _mat_catwalk_grate)
	deck_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side_z: float in [-0.90, 0.90]:
		hall._add_mesh_box(cw_grp, "EW_CatwalkStringer_%d" % int(side_z * 10.0), Vector3(cw_len, 0.22, 0.10), Vector3(EW_MID_X, cw_y - 0.04, EW_MID_Z + side_z), mat_steel)
		hall._add_mesh_box(cw_grp, "EW_CatwalkRailTop_%d" % int(side_z * 10.0), Vector3(cw_len, 0.045, 0.045), Vector3(EW_MID_X, cw_y + 1.05, EW_MID_Z + side_z), mat_steel)
		hall._add_mesh_box(cw_grp, "EW_CatwalkRailMid_%d" % int(side_z * 10.0), Vector3(cw_len, 0.036, 0.036), Vector3(EW_MID_X, cw_y + 0.55, EW_MID_Z + side_z), mat_steel)

	var st_xfs: Array[Transform3D] = []
	var rod_xfs: Array[Transform3D] = []
	var ew_step: float = EAST_WING_LEN_X / float(EW_BAYS)
	for bi: int in range(1, EW_BAYS):
		var sx: float = EAST_WING_X0 + float(bi) * ew_step
		for side_z: float in [-0.90, 0.90]:
			st_xfs.append(Transform3D(Basis.IDENTITY, Vector3(sx, cw_y + 0.54, EW_MID_Z + side_z)))
			# Steel suspension hanger rod rising from catwalk edge cleanly up into Y = 24.45m truss chord
			rod_xfs.append(Transform3D(Basis.IDENTITY, Vector3(sx, (cw_y + EW_TRUSS_BOT_Y) * 0.5, EW_MID_Z + side_z)))
	hall._spawn_mm_boxes(cw_grp, "EW_CatwalkStanchionsMM", Vector3(0.055, 1.10, 0.055), st_xfs, mat_steel, false)
	hall._spawn_mm_cyls(cw_grp, "EW_CatwalkHangerRodsMM", 0.028, EW_TRUSS_BOT_Y - cw_y + 0.10, rod_xfs, mat_steel, 8, false)


func _build_overhead_pipes_trays_and_hvac(hall: ReactorHall3D, mats: Dictionary) -> void:
	var util: Node3D = Node3D.new()
	util.name = "EastWingOverheadPipesAndHVAC"
	add_child(util)

	var mat_galv: Material = mats.get("galvanized") as Material
	var mat_red: Material = mats.get("alarm_red") as Material
	var mat_blue: Material = mats.get("gost_blue") as Material
	var mat_yel: Material = mats.get("hazard_yellow") as Material
	var mat_steel: Material = _mat_truss_steel if _mat_truss_steel != null else (mats.get("dark_steel") as Material)
	var mat_rubber: Material = mats.get("rubber") as Material

	var span_len: float = EAST_WING_LEN_X - 3.00  # 91.0m
	var rot_z90: Vector3 = Vector3(0.0, 0.0, 90.0)
	var band_rot: Basis = Basis(Vector3.BACK, PI * 0.5)
	var ew_step: float = EAST_WING_LEN_X / float(EW_BAYS)

	# 1. Twin Parallel Overhead GOST-Banded Pipe Mains & Cable Trays (Z = -94.50 & -113.50, Y = 22.8..24.1m)
	var red_xfs: Array[Transform3D] = []
	var blue_xfs: Array[Transform3D] = []
	var yel_xfs: Array[Transform3D] = []
	var trapeze_bar_xfs: Array[Transform3D] = []
	var trapeze_rod_xfs: Array[Transform3D] = []

	for sp_z: float in [-94.50, -113.50]:
		var s_tag: String = "S" if sp_z > EW_MID_Z else "N"
		var pipes_cfg: Array[Array] = [
			["%s_PipeRed" % s_tag, sp_z - 0.52, red_xfs],
			["%s_PipeBlue" % s_tag, sp_z, blue_xfs],
			["%s_PipeYellow" % s_tag, sp_z + 0.52, yel_xfs],
		]
		for pc: Array in pipes_cfg:
			var p_z: float = float(pc[1])
			var p_mi: MeshInstance3D = hall._add_mesh_cyl(util, str(pc[0]), 0.14, span_len, Vector3(EW_MID_X, 23.05, p_z), mat_galv, rot_z90, 12)
			p_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var arr: Array[Transform3D] = pc[2] as Array[Transform3D]
			for bi: int in range(1, EW_BAYS, 2):
				var bx: float = EAST_WING_X0 + float(bi) * ew_step
				arr.append(Transform3D(band_rot, Vector3(bx, 23.05, p_z)))

		# Perforated Cable Tray + 3 Heavy Braided Cables right above each pipe rack (Y = 23.68m)
		var tray_mi: MeshInstance3D = hall._add_mesh_box(util, "%s_OverheadCableTray" % s_tag, Vector3(span_len, 0.045, 0.85), Vector3(EW_MID_X, 23.62, sp_z), _mat_catwalk_grate)
		tray_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for ci: int in range(3):
			var cz_c: float = sp_z - 0.24 + float(ci) * 0.24
			var c_mi: MeshInstance3D = hall._add_mesh_cyl(util, "%s_TrayCable_%d" % [s_tag, ci], 0.032, span_len, Vector3(EW_MID_X, 23.67, cz_c), mat_rubber, rot_z90, 8)
			c_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		for bi: int in range(1, EW_BAYS):
			var hx: float = EAST_WING_X0 + float(bi) * ew_step
			trapeze_bar_xfs.append(Transform3D(Basis.IDENTITY, Vector3(hx, 22.84, sp_z)))
			trapeze_bar_xfs.append(Transform3D(Basis.IDENTITY, Vector3(hx, 23.56, sp_z)))
			for side_hz: float in [-0.78, 0.78]:
				trapeze_rod_xfs.append(Transform3D(Basis.IDENTITY, Vector3(hx, 23.62, sp_z + side_hz)))

	hall._spawn_mm_cyls(util, "EW_GostBandsRedMM", 0.148, 0.95, red_xfs, mat_red, 12, false)
	hall._spawn_mm_cyls(util, "EW_GostBandsBlueMM", 0.148, 0.95, blue_xfs, mat_blue, 12, false)
	hall._spawn_mm_cyls(util, "EW_GostBandsYellowMM", 0.148, 0.95, yel_xfs, mat_yel, 12, false)
	hall._spawn_mm_boxes(util, "EW_PipeTrapezeBarsMM", Vector3(0.08, 0.08, 1.72), trapeze_bar_xfs, mat_steel, false)
	hall._spawn_mm_cyls(util, "EW_PipeTrapezeRodsMM", 0.025, 1.70, trapeze_rod_xfs, mat_steel, 8, false)

	# 2. Twin Overhead Galvanized HVAC Exhaust Trunk Ducts (Z = -88.20 & -119.80, Y = 23.25m)
	var flange_xfs: Array[Transform3D] = []
	var diffuser_xfs: Array[Transform3D] = []
	var hvac_strap_xfs: Array[Transform3D] = []
	for hz_cfg: Array in [
		["S", -88.20],
		["N", -119.80],
	]:
		var dtag: String = str(hz_cfg[0])
		var dz: float = float(hz_cfg[1])
		var d_mi: MeshInstance3D = hall._add_mesh_box(util, "EW_HVAC_Trunk_%s" % dtag, Vector3(span_len, 0.92, 1.24), Vector3(EW_MID_X, 23.22, dz), _mat_hvac_duct)
		d_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for bi: int in range(1, EW_BAYS):
			var fx: float = EAST_WING_X0 + float(bi) * ew_step
			flange_xfs.append(Transform3D(Basis.IDENTITY, Vector3(fx, 23.22, dz)))
			for side_dz: float in [-0.66, 0.66]:
				hvac_strap_xfs.append(Transform3D(Basis.IDENTITY, Vector3(fx, 23.62, dz + side_dz)))
			if bi % 2 == 1:
				diffuser_xfs.append(Transform3D(Basis.IDENTITY, Vector3(fx + ew_step * 0.5, 22.72, dz)))

	hall._spawn_mm_boxes(util, "EW_HVACFlangeCollarsMM", Vector3(0.10, 1.04, 1.36), flange_xfs, mat_steel, false)
	hall._spawn_mm_boxes(util, "EW_HVACDiffusersMM", Vector3(1.10, 0.14, 0.96), diffuser_xfs, _mat_catwalk_grate, false)
	hall._spawn_mm_boxes(util, "EW_HVACStrapsMM", Vector3(0.08, 1.72, 0.05), hvac_strap_xfs, mat_steel, false)


func _build_pendant_highbay_luminaires(hall: ReactorHall3D, mats: Dictionary) -> void:
	var lum: Node3D = Node3D.new()
	lum.name = "EastWingHighBayPendantLuminaires"
	add_child(lum)

	var mat_steel: Material = _mat_truss_steel if _mat_truss_steel != null else (mats.get("dark_steel") as Material)
	var mat_olive: Material = mats.get("olive_steel") as Material

	var flange_xfs: Array[Transform3D] = []
	var drop_xfs: Array[Transform3D] = []
	var cap_xfs: Array[Transform3D] = []
	var dome_xfs: Array[Transform3D] = []
	var rim_xfs: Array[Transform3D] = []
	var bulb_xfs: Array[Transform3D] = []

	var row_zs: Array[float] = [-91.40, -104.00, -116.60]
	var n_cols: int = 10
	for ci: int in range(n_cols):
		var lx: float = lerpf(EAST_WING_X0 + 6.50, EAST_WING_X1 - 6.50, float(ci) / float(n_cols - 1))
		for rz: float in row_zs:
			var lamp_y: float = 23.15
			flange_xfs.append(Transform3D(Basis.IDENTITY, Vector3(lx, EW_TRUSS_BOT_Y - 0.16, rz)))
			drop_xfs.append(Transform3D(Basis.IDENTITY, Vector3(lx, (lamp_y + 0.36 + EW_TRUSS_BOT_Y - 0.16) * 0.5, rz)))
			cap_xfs.append(Transform3D(Basis.IDENTITY, Vector3(lx, lamp_y + 0.30, rz)))
			dome_xfs.append(Transform3D(Basis.IDENTITY, Vector3(lx, lamp_y + 0.08, rz)))
			rim_xfs.append(Transform3D(Basis.IDENTITY, Vector3(lx, lamp_y - 0.11, rz)))
			bulb_xfs.append(Transform3D(Basis.IDENTITY, Vector3(lx, lamp_y - 0.15, rz)))

	hall._spawn_mm_cyls(lum, "EW_PendantFlangesMM", 0.14, 0.06, flange_xfs, mat_steel, 12, false)
	hall._spawn_mm_cyls(lum, "EW_PendantDropsMM", 0.032, 0.92, drop_xfs, mat_steel, 8, false)
	hall._spawn_mm_cyls(lum, "EW_PendantBallastCapsMM", 0.16, 0.24, cap_xfs, mat_steel, 12, false)

	# Flared frustum industrial reflector bell mesh (MultiMeshInstance3D)
	var bell_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	bell_mmi.name = "EW_PendantReflectorBellsMM"
	var bell_mm: MultiMesh = MultiMesh.new()
	bell_mm.transform_format = MultiMesh.TRANSFORM_3D
	var bell_cm: CylinderMesh = CylinderMesh.new()
	bell_cm.top_radius = 0.18
	bell_cm.bottom_radius = 0.54
	bell_cm.height = 0.36
	bell_cm.radial_segments = 16
	bell_mm.mesh = bell_cm
	bell_mm.instance_count = dome_xfs.size()
	for i: int in range(dome_xfs.size()):
		bell_mm.set_instance_transform(i, dome_xfs[i])
	bell_mmi.multimesh = bell_mm
	bell_mmi.material_override = mat_olive
	bell_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lum.add_child(bell_mmi)

	hall._spawn_mm_cyls(lum, "EW_PendantRimGuardsMM", 0.555, 0.045, rim_xfs, mat_steel, 16, false)
	hall._spawn_mm_cyls(lum, "EW_PendantSodiumBulbsMM", 0.19, 0.22, bulb_xfs, _mat_pendant_bulb, 12, false)


func _build_lighting_probe_and_dust(
	hall: ReactorHall3D,
	mats: Dictionary,
	facility_lights: Array[Dictionary],
	beacon_lights: Array[OmniLight3D]
) -> void:
	var lr: Node3D = Node3D.new()
	lr.name = "EastWingChiaroscuroLights"
	add_child(lr)

	var mat_steel: Material = _mat_truss_steel if _mat_truss_steel != null else (mats.get("dark_steel") as Material)
	var mat_beacon: Material = mats.get("beacon_red") as Material

	# Dedicated ReflectionProbe spanning East L-Wing (wired dynamically during blackouts)
	var rp: ReflectionProbe = ReflectionProbe.new()
	rp.name = "EastWingReflectionProbe"
	rp.position = Vector3(EW_MID_X, 12.0, EW_MID_Z)
	rp.size = Vector3(EAST_WING_LEN_X + 2.0, 30.0, EAST_WING_WIDTH_Z + 2.0)
	rp.interior = true
	rp.update_mode = ReflectionProbe.UPDATE_ONCE
	rp.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	rp.ambient_color = Color("#18201e")
	rp.ambient_color_energy = 0.30
	rp.intensity = 0.72
	lr.add_child(rp)
	_reflection_probe = rp

	# 1. Warm High-Bay Sodium-Amber (#ff9836) Pools (strictly shadowless -> 0 shadow overhead, tuned fade for >=60 FPS 4K!)
	var sodium_specs: Array[Array] = [
		["EW_SodiumJunction_28", Vector3(28.5, 22.6, -104.0), Vector3(28.5, 0.0, -104.0), 172.0, 36.0, 66.0, 0.40, 74.0],
		["EW_SodiumPool_44_M", Vector3(44.0, 22.6, -104.0), Vector3(44.0, 0.0, -104.0), 178.0, 38.0, 68.0, 0.0, 74.0],
		["EW_SodiumPool_62_M", Vector3(62.0, 22.6, -104.0), Vector3(62.0, 0.0, -104.0), 178.0, 38.0, 68.0, 0.40, 76.0],
		["EW_SodiumPool_80_M", Vector3(80.0, 22.6, -104.0), Vector3(80.0, 0.0, -104.0), 178.0, 38.0, 68.0, 0.0, 80.0],
		["EW_SodiumPool_98_S", Vector3(98.0, 22.6, -93.0), Vector3(98.0, 0.0, -93.0), 152.0, 35.0, 62.0, 0.0, 92.0],
		["EW_SodiumPool_98_N", Vector3(98.0, 22.6, -115.0), Vector3(98.0, 0.0, -115.0), 152.0, 35.0, 62.0, 0.0, 92.0],
		["EW_SodiumFarEastGable", Vector3(101.0, 19.5, -104.0), Vector3(114.8, 7.5, -104.0), 145.0, 28.0, 58.0, 0.0, 96.0],
		["EW_JunctionSignSpot_W", Vector3(16.8, 13.6, -104.0), Vector3(20.9, 12.60, -104.0), 24.0, 7.5, 46.0, 0.0, 42.0],
		["EW_JunctionSignSpot_E", Vector3(25.2, 13.6, -104.0), Vector3(21.4, 12.60, -104.0), 24.0, 7.5, 46.0, 0.0, 42.0],
	]
	for sp: Array in sodium_specs:
		var lt: SpotLight3D = SpotLight3D.new()
		lt.name = str(sp[0])
		var pos_v: Vector3 = sp[1] as Vector3
		var tgt_v: Vector3 = sp[2] as Vector3
		var dir_v: Vector3 = (tgt_v - pos_v).normalized()
		if absf(dir_v.dot(Vector3.UP)) > 0.99:
			lt.position = pos_v
			lt.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		else:
			lt.look_at_from_position(pos_v, tgt_v, Vector3.UP)
		lt.light_color = Color("#ff9836")
		lt.light_energy = float(sp[3])
		lt.spot_range = float(sp[4])
		lt.spot_angle = float(sp[5])
		lt.spot_attenuation = 1.32
		lt.light_specular = 0.0 if lt.name.begins_with("EW_JunctionSign") else 1.15
		lt.light_volumetric_fog_energy = float(sp[6])
		lt.shadow_enabled = false
		hall._apply_light_distance_fade(lt, float(sp[7]), 16.0)
		lr.add_child(lt)
		facility_lights.append({"light": lt, "base": float(sp[3])})

	# 2. Cold Steel-Blue (#6f9ec4 / #7aa8cf) Clerestory Moonlight Rims & Pratt Roof Truss Uplights
	var cold_specs: Array[Array] = [
		["EW_ColdTrussRim_38_N", Vector3(38.0, 15.2, EAST_WING_Z_NORTH + 1.8), Vector3(48.0, 25.5, -100.0), "#7aa8cf", 178.0, 46.0, 66.0, 74.0],
		["EW_ColdTrussRim_68_S", Vector3(68.0, 15.2, EAST_WING_Z_SOUTH - 1.8), Vector3(62.0, 25.5, -108.0), "#6f9ec4", 184.0, 46.0, 66.0, 78.0],
		["EW_ColdTrussRim_94_N", Vector3(94.0, 15.2, EAST_WING_Z_NORTH + 1.8), Vector3(84.0, 25.5, -100.0), "#7aa8cf", 178.0, 46.0, 66.0, 92.0],
		["EW_ColdFloorMoonWash_58", Vector3(58.0, 15.2, EAST_WING_Z_NORTH + 1.4), Vector3(62.0, 0.8, -100.0), "#6f9ec4", 136.0, 40.0, 62.0, 78.0],
		["EW_ColdFarEastMoonWash", Vector3(EAST_WING_X1 - 1.4, 15.2, EW_MID_Z), Vector3(84.0, 23.0, EW_MID_Z), "#7aa8cf", 172.0, 44.0, 62.0, 96.0],
	]
	for cs: Array in cold_specs:
		var cl: SpotLight3D = SpotLight3D.new()
		cl.name = str(cs[0])
		cl.look_at_from_position(cs[1] as Vector3, cs[2] as Vector3, Vector3.UP)
		cl.light_color = Color(str(cs[3]))
		cl.light_energy = float(cs[4])
		cl.spot_range = float(cs[5])
		cl.spot_angle = float(cs[6])
		cl.spot_attenuation = 1.25
		cl.light_specular = 0.30
		cl.light_volumetric_fog_energy = 0.0
		cl.shadow_enabled = false
		hall._apply_light_distance_fade(cl, float(cs[7]), 16.0)
		lr.add_child(cl)

	# 3. Surgical Crimson (#ff2a2a) Caged Portal & Far-East Beacons
	for b_cfg: Array in [
		["EW_JunctionBeacon", Vector3(EAST_WING_X0 - 0.16, 13.34, -104.00)],
		["EW_FarEastBeacon", Vector3(EAST_WING_X1 - 0.38, 11.40, EW_MID_Z)],
	]:
		var bname: String = str(b_cfg[0])
		var bp: Vector3 = b_cfg[1] as Vector3
		hall._add_mesh_cyl(lr, "%s_Base" % bname, 0.105, 0.055, bp + Vector3(0.0, 0.095, 0.0), mat_steel, Vector3.ZERO, 12)
		hall._add_mesh_cyl(lr, "%s_Globe" % bname, 0.072, 0.15, bp, mat_beacon, Vector3.ZERO, 12)
		hall._add_mesh_cyl(lr, "%s_Cap" % bname, 0.088, 0.028, bp - Vector3(0.0, 0.085, 0.0), mat_steel, Vector3.ZERO, 12)
		var bl: OmniLight3D = OmniLight3D.new()
		bl.name = "%s_Light" % bname
		bl.position = bp
		bl.light_color = Sector84Types.COLOR_ALARM_RED
		bl.light_energy = 2.6
		bl.omni_range = 5.2
		bl.omni_attenuation = 2.0
		bl.light_volumetric_fog_energy = 0.45
		bl.shadow_enabled = false
		hall._apply_light_distance_fade(bl, 52.0, 12.0)
		lr.add_child(bl)
		beacon_lights.append(bl)

	# 4. Subtle High-Bay Cathedral Dust Motes (under roof rafters & clerestory zone)
	var dust_sh: Shader = load(PATH_DUST_MOTE_SHADER) as Shader
	if dust_sh != null:
		var dust: GPUParticles3D = GPUParticles3D.new()
		dust.name = "EastWingRoofDustMotes"
		dust.position = Vector3(EW_MID_X, 14.0, EW_MID_Z)
		dust.amount = 64
		dust.lifetime = 9.0
		dust.preprocess = 6.0
		dust.fixed_fps = 30
		dust.visibility_aabb = AABB(Vector3(-46.0, -12.0, -21.0), Vector3(92.0, 24.0, 42.0))
		dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dust.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER

		var grad: Gradient = Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.20, 0.80, 1.0])
		grad.colors = PackedColorArray([
			Color(0.62, 0.78, 0.92, 0.0),
			Color(0.66, 0.80, 0.92, 0.78),
			Color(0.84, 0.72, 0.56, 0.65),
			Color(0.50, 0.66, 0.80, 0.0),
		])
		var grad_tex: GradientTexture1D = GradientTexture1D.new()
		grad_tex.gradient = grad

		var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(42.0, 9.0, 18.0)
		pm.direction = Vector3(0.14, -0.05, 0.02)
		pm.spread = 38.0
		pm.initial_velocity_min = 0.02
		pm.initial_velocity_max = 0.06
		pm.gravity = Vector3(0.02, -0.006, 0.0)
		pm.turbulence_enabled = true
		pm.turbulence_noise_strength = 0.14
		pm.turbulence_noise_scale = 2.2
		pm.angle_min = 0.0
		pm.angle_max = 360.0
		pm.scale_min = 0.026
		pm.scale_max = 0.052
		pm.color_ramp = grad_tex
		dust.process_material = pm

		var mat_dust: ShaderMaterial = ShaderMaterial.new()
		mat_dust.shader = dust_sh
		mat_dust.set_shader_parameter("brightness", 0.34)
		_owned_vfx_mats.append(mat_dust)

		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(1.0, 1.0)
		qm.material = mat_dust
		dust.draw_pass_1 = qm
		lr.add_child(dust)
		_vfx_emitters.append(dust)
