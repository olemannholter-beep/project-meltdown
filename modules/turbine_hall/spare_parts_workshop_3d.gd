@tool
class_name SparePartsWorkshop3D
extends Node3D

## Sector 84 L-Shaped Spare Parts & Maintenance Workshop (МАСТЕРСКАЯ И СКЛАД ЗИП)
## Directly South of ГЕРМОДВЕРЬ • ЮГ-84 (Z = +50.75), branching LEFT (East +X) into a storage alcove:
##   - Leg 1 (Entry & Workbench Bay): X = -2.40 .. +2.40, Z = 50.75 .. 57.55, H = 3.65m
##   - Leg 2 (East L-Wing Storage Alcove): X = +2.40 .. +7.80, Z = 52.75 .. 57.55, H = 3.65m
## Features:
##   - Heavy Soviet Workbench (ВЕРСТАК) w/ cast-iron vise (ТИСКИ), articulated gooseneck lamp, blueprints & parts bins
##   - Wall-mounted perforated steel Tool Pegboard (ИНСТРУМЕНТАЛЬНЫЙ ЩИТ) stocked with 1984 hand tools
##   - Burnt-Fuse Steel Scrap Bin (ОТРАБОТАННЫЕ ПК-6) & heavy steel parts cabinet (ШКАФ ЗИП)
##   - Dedicated ПК-6 6kV Porcelain Fuse Storage Rack (8 numbered cradle slots + glazed porcelain HV fuses)
##   - 3-tier heavy warehouse shelving (spare handwheels, flanges, bearing shells), 200L oil drums & spare ОП-5 rack
##   - Tri-tone Chiaroscuro lighting wired to GameState.facility_mw + crimson doorway emergency lamp
##   - 100% analytical Jolt BoxShape3D proxies (trimesh=0), MultiMesh hex bolts, & Forward+ distance-faded decals

const Z_ENTRY: float = 50.75
const LEG1_X_MIN: float = -2.40
const LEG1_X_MAX: float = 2.40
const ROOM_Z_MAX: float = 57.55
const LEG2_X_MAX: float = 7.80
const LEG2_Z_MIN: float = 52.75
const ROOM_H: float = 3.65

const PATH_CORR_FLOOR_MAT: String = "res://modules/turbine_hall/materials/corridor_floor_wet.tres"
const PATH_CORR_UPPER_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_upper.tres"
const PATH_CORR_CEILING_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_ceiling.tres"
const PATH_CORR_RIB_MAT: String = "res://modules/turbine_hall/materials/corridor_concrete_rib.tres"
const PATH_CORR_DADO_MAT: String = "res://modules/turbine_hall/materials/corridor_dado_green.tres"
const PATH_CORR_STRIPE_MAT: String = "res://modules/turbine_hall/materials/corridor_stripe_ochre.tres"
const PATH_DOOR_OLIVE_MAT: String = "res://modules/turbine_hall/materials/blast_door_armor_olive.tres"
const PATH_DOOR_SLATE_MAT: String = "res://modules/turbine_hall/materials/blast_door_armor_slate.tres"
const PATH_DOOR_FRAME_MAT: String = "res://modules/turbine_hall/materials/doorframe_cast_iron.tres"
const PATH_DOOR_GUNMETAL_MAT: String = "res://modules/turbine_hall/materials/doorframe_gunmetal_trim.tres"
const PATH_DOOR_CRIMSON_MAT: String = "res://modules/turbine_hall/materials/door_hardware_crimson.tres"
const PATH_DOOR_CHEVRON_MAT: String = "res://modules/turbine_hall/materials/door_hazard_chevron.tres"
const PATH_CORR_DUCT_MAT: String = "res://modules/turbine_hall/materials/corridor_galvanized_duct.tres"
const PATH_CORR_GRATE_MAT: String = "res://modules/turbine_hall/materials/corridor_metal_grate.tres"
const PATH_CORR_GOST_BLUE_MAT: String = "res://modules/turbine_hall/materials/corridor_pipe_gost_blue.tres"
const PATH_IND_RUBBER_MAT: String = "res://modules/turbine_hall/materials/industrial_rubber_gasket.tres"
const PATH_IND_BRASS_MAT: String = "res://modules/turbine_hall/materials/industrial_brass_aged.tres"
const PATH_IND_PLAQUE_MAT: String = "res://modules/turbine_hall/materials/industrial_enamel_plaque.tres"
const PATH_IND_CREAM_MAT: String = "res://modules/turbine_hall/materials/industrial_enamel_cream.tres"
const PATH_IND_BAKELITE_MAT: String = "res://modules/turbine_hall/materials/industrial_bakelite.tres"
const PATH_IND_STAINLESS_MAT: String = "res://modules/turbine_hall/materials/industrial_stainless_brushed.tres"

const PATH_CONC_NOR_GL: String = "res://assets/materials/polyhaven/concrete_wall_007/concrete_wall_007_nor_gl_2k.png"
const PATH_CONC_ARM: String = "res://assets/materials/polyhaven/concrete_wall_007/concrete_wall_007_arm_2k.png"
const PATH_WOOD_DIFF: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_diff_2k.png"
const PATH_WOOD_NOR_GL: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_nor_gl_2k.png"
const PATH_WOOD_ARM: String = "res://assets/materials/polyhaven/concrete_layers_02/concrete_layers_02_arm_2k.png"

const PATH_TASH_PHONE_GLB: String = "res://assets/models/shared/soviet_tash1319_wall_phone.glb"
const PATH_FIRST_AID_GLB: String = "res://assets/models/shared/soviet_first_aid_aptechka.glb"
const PATH_BREAKER_SHO4_GLB: String = "res://assets/models/shared/soviet_breaker_cabinet_sho4.glb"
const PATH_CAGE_LAMP_GLB: String = "res://assets/models/shared/soviet_bulkhead_cage_lamp.glb"
const PATH_LEAD_CRATES_GLB: String = "res://assets/models/shared/soviet_lead_sample_crates.glb"
const PATH_WORKBENCH_GLB: String = "res://assets/models/shared/soviet_workbench_verstak.glb"
const PATH_PEGBOARD_GLB: String = "res://assets/models/shared/soviet_tool_pegboard_shchit.glb"
const PATH_FUSE_RACK_GLB: String = "res://assets/models/shared/soviet_pk6_fuse_rack.glb"
const PATH_FUSE_STD_GLB: String = "res://assets/models/shared/soviet_pk6_fuse_standard.glb"
const PATH_FUSE_K500_GLB: String = "res://assets/models/shared/soviet_pk6_fuse_k500.glb"
const PATH_SCRAP_BIN_GLB: String = "res://assets/models/shared/soviet_burnt_fuse_scrap_bin.glb"
const PATH_VALVE_SHELVING_GLB: String = "res://assets/models/shared/soviet_spare_valve_shelving.glb"
const PATH_OIL_DRUM_PALLET_GLB: String = "res://assets/models/shared/soviet_oil_drum_pallet.glb"
const PATH_OP5_RACK_GLB: String = "res://assets/models/shared/soviet_op5_cylinder_rack.glb"
const PATH_ZIP_CABINET_GLB: String = "res://assets/models/shared/soviet_zip_parts_cabinet.glb"
const PATH_SCHEDULE_BOARD_GLB: String = "res://assets/models/shared/soviet_maintenance_schedule_board.glb"
const PATH_LSP_LAMP_GLB: String = "res://assets/models/shared/soviet_lsp_fluorescent_lamp.glb"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

var _mat_wet_floor: Material
var _mat_concrete_wall: Material
var _mat_concrete_ceiling: Material
var _mat_concrete_plinth: Material
var _mat_dado_green: Material
var _mat_wall_stripe: Material
var _mat_olive_door: Material
var _mat_armor_door: Material
var _mat_door_frame: Material
var _mat_dark_steel: Material
var _mat_cast_iron: Material
var _mat_galvanized: Material
var _mat_metal_grate: Material
var _mat_gost_blue: Material
var _mat_rubber: Material
var _mat_brass: Material
var _mat_plaque: Material
var _mat_aid_cabinet: Material
var _mat_bakelite: Material
var _mat_stainless: Material
var _mat_alarm_red: Material
var _mat_hazard_yellow: Material
var _mat_wood_bench: StandardMaterial3D
var _mat_copper: StandardMaterial3D
var _mat_porcelain: StandardMaterial3D
var _mat_porcelain_blown: StandardMaterial3D
var _mat_blueprint: StandardMaterial3D
var _mat_pegboard_backing: StandardMaterial3D
var _mat_warm_bulb: StandardMaterial3D

var _collision_body: StaticBody3D
var _proxy_count: int = 0
var _bolt_count: int = 0
var _decal_count: int = 0
var _bolt_xf: Array[Transform3D] = []
var _brass_bolt_xf: Array[Transform3D] = []
var _facility_lights: Array[Dictionary] = []
var _fuse_slot_anchors: Array[Node3D] = []
var _fuse_slots: Array[Dictionary] = []
var _fuse_slot_tweens: Dictionary = {}
var _scrap_bin_root: Node3D = null
var _scrap_fuses: Array[Node3D] = []
var _procedural_textures: Array[ImageTexture] = []
var _procedural_mats: Array[StandardMaterial3D] = []
var _all_decals: Array[Decal] = []
var _cyrillic_font: SystemFont
var _kremlin_font: Font


func _exit_tree() -> void:
	for tw_k: Variant in _fuse_slot_tweens.keys():
		var tw: Tween = _fuse_slot_tweens[tw_k] as Tween
		if tw != null and tw.is_valid():
			tw.kill()
	_fuse_slot_tweens.clear()
	for d: Decal in _all_decals:
		if is_instance_valid(d):
			d.texture_albedo = null
			d.texture_orm = null
			d.texture_normal = null
	_all_decals.clear()
	for pm: StandardMaterial3D in _procedural_mats:
		if pm != null:
			pm.albedo_texture = null
			pm.emission_texture = null
			pm.normal_texture = null
			pm.ao_texture = null
			pm.roughness_texture = null
	_procedural_mats.clear()
	_procedural_textures.clear()
	_facility_lights.clear()
	_fuse_slot_anchors.clear()
	_fuse_slots.clear()
	_scrap_fuses.clear()
	_scrap_bin_root = null
	_mat_wood_bench = null
	_mat_copper = null
	_mat_porcelain = null
	_mat_porcelain_blown = null
	_mat_blueprint = null
	_mat_pegboard_backing = null
	_mat_warm_bulb = null
	Sector84MeshBatcher.cleanup_batches(self)


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()

	_proxy_count = 0
	_bolt_count = 0
	_decal_count = 0
	_bolt_xf.clear()
	_brass_bolt_xf.clear()
	_facility_lights.clear()
	_fuse_slot_anchors.clear()
	_fuse_slots.clear()
	_fuse_slot_tweens.clear()
	_scrap_fuses.clear()
	_scrap_bin_root = null
	_all_decals.clear()
	_procedural_mats.clear()
	_procedural_textures.clear()

	_init_materials()
	_setup_collision_root()
	_build_l_shaped_shell()
	_build_pilasters_and_ceiling_ribs()
	_build_overhead_utilities()
	_build_workbench_and_pegboard()
	_build_fuse_storage_rack()
	_build_heavy_storage_wing()
	_build_wall_fixtures()
	_build_lighting_fixtures()
	_build_workshop_decals()
	_flush_batched_hex_bolts()

	var batch_excl: Array[Node] = []
	var fuse_rack: Node = get_node_or_null("PK6FuseStorageRack")
	if is_instance_valid(fuse_rack):
		batch_excl.append(fuse_rack)
	Sector84MeshBatcher.batch_static_primitives(self, batch_excl, 16.0)
	Sector84MeshBatcher.apply_micro_hardware_cull_range(self, 28.0)


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_bolt_instance_count() -> int:
	return _bolt_count


func get_decal_count() -> int:
	return _decal_count


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_fuse_slot_anchors() -> Array[Node3D]:
	return _fuse_slot_anchors


func get_fuse_count() -> int:
	var count: int = 0
	for slot: Dictionary in _fuse_slots:
		if bool(slot.get("occupied", false)):
			count += 1
	return count


func get_slot_info(slot_idx: int) -> Dictionary:
	if slot_idx < 0 or slot_idx >= _fuse_slots.size():
		return {}
	return _fuse_slots[slot_idx]


func take_fuse_from_slot(slot_idx: int) -> String:
	if slot_idx < 0 or slot_idx >= _fuse_slots.size():
		return ""
	var slot: Dictionary = _fuse_slots[slot_idx]
	if not bool(slot.get("occupied", false)):
		return ""
	slot["occupied"] = false
	var fnode: Node3D = slot.get("fuse_node") as Node3D
	if is_instance_valid(fnode):
		fnode.visible = false
	return str(slot.get("kind", "standard"))


func return_fuse_to_slot(slot_idx: int, kind: String) -> bool:
	if slot_idx < 0 or slot_idx >= _fuse_slots.size():
		return false
	var slot: Dictionary = _fuse_slots[slot_idx]
	if bool(slot.get("occupied", false)):
		return false
	if str(slot.get("kind", "")) != kind:
		return false
	slot["occupied"] = true
	var fnode: Node3D = slot.get("fuse_node") as Node3D
	if is_instance_valid(fnode):
		if _fuse_slot_tweens.has(slot_idx):
			var old_tw: Tween = _fuse_slot_tweens[slot_idx] as Tween
			if old_tw != null and old_tw.is_valid():
				old_tw.kill()
		fnode.visible = true
		fnode.position.y = 0.08
		var tw: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(fnode, "position:y", 0.0, 0.16)
		_fuse_slot_tweens[slot_idx] = tw
	return true


func restock_all_fuses() -> void:
	for idx: int in range(_fuse_slots.size()):
		var slot: Dictionary = _fuse_slots[idx]
		slot["occupied"] = true
		var fnode: Node3D = slot.get("fuse_node") as Node3D
		if is_instance_valid(fnode):
			fnode.visible = true
			fnode.position = Vector3.ZERO


func deposit_burnt_fuse(kind: String) -> void:
	if _scrap_bin_root == null:
		return
	if _scrap_fuses.size() >= 6:
		var oldest: Node3D = _scrap_fuses.pop_front() as Node3D
		if is_instance_valid(oldest):
			oldest.queue_free()
	var idx: int = _scrap_fuses.size()
	var is_big: bool = (kind == "big_k500")
	var burnt: Node3D = _spawn_pk6_porcelain_fuse(_scrap_bin_root, "BurntScrapFuse_%d" % idx, is_big, true)
	burnt.position = Vector3(-0.08 + float(idx % 3) * 0.08, 0.14 + float(idx / 3) * 0.07, -0.05 + float(idx % 2) * 0.10)
	burnt.rotation_degrees = Vector3(84.0, float(idx) * 37.0, 14.0)
	burnt.scale = Vector3(0.85, 0.85, 0.85)
	_scrap_fuses.append(burnt)


func _get_cyrillic_font() -> Font:
	if _cyrillic_font == null:
		_cyrillic_font = SystemFont.new()
		_cyrillic_font.font_names = PackedStringArray(["Bahnschrift", "Arial", "Segoe UI", "DejaVu Sans"])
		_cyrillic_font.font_weight = 700
	return _cyrillic_font


func _get_kremlin_font() -> Font:
	if _kremlin_font == null:
		_kremlin_font = load(PATH_KREMLIN_FONT) as Font
	return _kremlin_font


func _make_triplanar_pbr(
	hex_col: String,
	rough: float,
	metal: float,
	nor_tex: Texture2D,
	arm_tex: Texture2D = null,
	diff_tex: Texture2D = null,
	tri_scale: float = 1.6,
	nrm_scale: float = 1.0
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(hex_col)
	mat.roughness = rough
	mat.metallic = metal
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(tri_scale, tri_scale, tri_scale)
	if diff_tex != null:
		mat.albedo_texture = diff_tex
	if nor_tex != null:
		mat.normal_enabled = true
		mat.normal_texture = nor_tex
		mat.normal_scale = nrm_scale
	if arm_tex != null:
		mat.ao_enabled = true
		mat.ao_texture = arm_tex
		mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.roughness_texture = arm_tex
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	_procedural_mats.append(mat)
	return mat


func _make_clearcoat_glass_mat(albedo_col: Color, emit_col: Color = Color.BLACK, emit_energy: float = 0.0, rough: float = 0.14) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = albedo_col
	mat.roughness = rough
	mat.metallic = 0.05
	mat.clearcoat_enabled = true
	mat.clearcoat = 0.85
	mat.clearcoat_roughness = 0.12
	if albedo_col.a < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emit_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emit_col
		mat.emission_energy_multiplier = emit_energy
	_procedural_mats.append(mat)
	return mat


func _init_materials() -> void:
	_mat_wet_floor = load(PATH_CORR_FLOOR_MAT) as Material
	_mat_concrete_wall = load(PATH_CORR_UPPER_MAT) as Material
	_mat_concrete_ceiling = load(PATH_CORR_CEILING_MAT) as Material
	_mat_concrete_plinth = load(PATH_CORR_RIB_MAT) as Material
	_mat_dado_green = load(PATH_CORR_DADO_MAT) as Material
	_mat_wall_stripe = load(PATH_CORR_STRIPE_MAT) as Material
	_mat_olive_door = load(PATH_DOOR_OLIVE_MAT) as Material
	_mat_armor_door = load(PATH_DOOR_SLATE_MAT) as Material
	_mat_door_frame = load(PATH_DOOR_FRAME_MAT) as Material
	_mat_cast_iron = _mat_door_frame
	_mat_dark_steel = load(PATH_DOOR_GUNMETAL_MAT) as Material
	_mat_galvanized = load(PATH_CORR_DUCT_MAT) as Material
	_mat_metal_grate = load(PATH_CORR_GRATE_MAT) as Material
	_mat_gost_blue = load(PATH_CORR_GOST_BLUE_MAT) as Material
	_mat_rubber = load(PATH_IND_RUBBER_MAT) as Material
	_mat_brass = load(PATH_IND_BRASS_MAT) as Material
	_mat_plaque = load(PATH_IND_PLAQUE_MAT) as Material
	_mat_aid_cabinet = load(PATH_IND_CREAM_MAT) as Material
	_mat_bakelite = load(PATH_IND_BAKELITE_MAT) as Material
	_mat_stainless = load(PATH_IND_STAINLESS_MAT) as Material
	_mat_alarm_red = load(PATH_DOOR_CRIMSON_MAT) as Material
	_mat_hazard_yellow = load(PATH_DOOR_CHEVRON_MAT) as Material

	var conc_nor: Texture2D = load(PATH_CONC_NOR_GL) as Texture2D
	var conc_arm: Texture2D = load(PATH_CONC_ARM) as Texture2D
	var wood_diff: Texture2D = load(PATH_WOOD_DIFF) as Texture2D
	var wood_nor: Texture2D = load(PATH_WOOD_NOR_GL) as Texture2D
	var wood_arm: Texture2D = load(PATH_WOOD_ARM) as Texture2D

	_mat_wood_bench = _make_triplanar_pbr("#483728", 0.78, 0.02, wood_nor, wood_arm, wood_diff, 1.5, 0.90)

	_mat_copper = StandardMaterial3D.new()
	_mat_copper.albedo_color = Color("#b86b3a")
	_mat_copper.roughness = 0.28
	_mat_copper.metallic = 0.92
	_procedural_mats.append(_mat_copper)

	_mat_porcelain = StandardMaterial3D.new()
	_mat_porcelain.albedo_color = Color("#ede9de")
	_mat_porcelain.roughness = 0.16
	_mat_porcelain.metallic = 0.04
	_mat_porcelain.clearcoat_enabled = true
	_mat_porcelain.clearcoat = 0.85
	_mat_porcelain.clearcoat_roughness = 0.12
	_procedural_mats.append(_mat_porcelain)

	_mat_porcelain_blown = StandardMaterial3D.new()
	_mat_porcelain_blown.albedo_color = Color("#1c1916")
	_mat_porcelain_blown.roughness = 0.92
	_mat_porcelain_blown.metallic = 0.08
	_procedural_mats.append(_mat_porcelain_blown)

	_mat_blueprint = StandardMaterial3D.new()
	_mat_blueprint.albedo_texture = _make_blueprint_texture()
	_mat_blueprint.roughness = 0.86
	_mat_blueprint.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_procedural_mats.append(_mat_blueprint)

	_mat_pegboard_backing = StandardMaterial3D.new()
	_mat_pegboard_backing.albedo_texture = _make_pegboard_texture()
	_mat_pegboard_backing.normal_enabled = true
	_mat_pegboard_backing.normal_texture = conc_nor
	_mat_pegboard_backing.normal_scale = 0.45
	_mat_pegboard_backing.roughness = 0.62
	_mat_pegboard_backing.metallic = 0.55
	_procedural_mats.append(_mat_pegboard_backing)

	_mat_warm_bulb = StandardMaterial3D.new()
	_mat_warm_bulb.albedo_color = Color("#ffcf8f")
	_mat_warm_bulb.roughness = 0.28
	_mat_warm_bulb.emission_enabled = true
	_mat_warm_bulb.emission = Color("#ff9e3b")
	_mat_warm_bulb.emission_energy_multiplier = 1.65
	_procedural_mats.append(_mat_warm_bulb)


func _setup_collision_root() -> void:
	_collision_body = StaticBody3D.new()
	_collision_body.name = "SparePartsWorkshopCollisionProxies"
	_collision_body.collision_layer = 1
	_collision_body.collision_mask = 0
	add_child(_collision_body)


func _add_box_proxy(proxy_name: String, size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, surface_tag: String = "") -> CollisionShape3D:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = proxy_name
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position = pos
	cs.rotation_degrees = rot_deg
	if not surface_tag.is_empty():
		cs.set_meta("footstep_surface", surface_tag)
	_collision_body.add_child(cs)
	_proxy_count += 1
	return cs


func _add_box_occluder(parent: Node3D, occ_name: String, box_size: Vector3, pos: Vector3) -> void:
	var occ: OccluderInstance3D = OccluderInstance3D.new()
	occ.name = occ_name
	var shape: BoxOccluder3D = BoxOccluder3D.new()
	shape.size = box_size
	occ.occluder = shape
	occ.position = pos
	parent.add_child(occ)


func _apply_light_distance_fade(light: Light3D, begin_m: float, length_m: float, shadow_m: float = -1.0) -> void:
	light.distance_fade_enabled = true
	light.distance_fade_begin = begin_m
	light.distance_fade_length = length_m
	if shadow_m > 0.0:
		light.distance_fade_shadow = shadow_m


func _add_mesh_box(
	parent: Node3D,
	node_name: String,
	size: Vector3,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_mesh_cyl(
	parent: Node3D,
	node_name: String,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	segs: int = 16
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_mesh_sphere(
	parent: Node3D,
	node_name: String,
	radius: float,
	pos: Vector3,
	mat: Material,
	segs: int = 12
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = segs
	sm.rings = segs / 2
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_floor_slab(parent: Node3D, slab_name: String, x0: float, x1: float, z0: float, z1: float) -> void:
	var w: float = x1 - x0
	var d: float = z1 - z0
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = slab_name
	var pm: PlaneMesh = PlaneMesh.new()
	pm.size = Vector2(w, d)
	pm.subdivide_width = maxi(1, int(round(w / 1.5)))
	pm.subdivide_depth = maxi(1, int(round(d / 1.5)))
	mi.mesh = pm
	mi.material_override = _mat_wet_floor
	mi.position = Vector3((x0 + x1) * 0.5, 0.0, (z0 + z1) * 0.5)
	parent.add_child(mi)


func _to_self_transform(parent: Node3D, local_pos: Vector3, rot_deg: Vector3) -> Transform3D:
	var to_self: Transform3D = Transform3D.IDENTITY
	var cur: Node = parent
	while cur != null and cur != self:
		if cur is Node3D:
			to_self = (cur as Node3D).transform * to_self
		cur = cur.get_parent()
	return to_self * Transform3D(
		Basis.from_euler(Vector3(deg_to_rad(rot_deg.x), deg_to_rad(rot_deg.y), deg_to_rad(rot_deg.z))),
		local_pos
	)


func _add_plaque_with_text(
	parent: Node3D,
	p_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	plate_w: float,
	plate_h: float,
	title_txt: String,
	sub_txt: String = "",
	title_col: Color = Color("#ffb000"),
	use_kremlin: bool = false
) -> void:
	var root: Node3D = Node3D.new()
	root.name = p_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	_add_mesh_box(root, "BackingFrame", Vector3(plate_w + 0.032, plate_h + 0.032, 0.015), Vector3(0.0, 0.0, 0.0075), _mat_door_frame)
	_add_mesh_box(root, "EtchedFace", Vector3(plate_w, plate_h, 0.010), Vector3(0.0, 0.0, 0.016), _mat_plaque)

	var root_in_self: Transform3D = _to_self_transform(parent, pos, rot_deg)
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var local_b: Vector3 = Vector3(sx * (plate_w * 0.5 - 0.018), sy * (plate_h * 0.5 - 0.018), 0.024)
			_brass_bolt_xf.append(root_in_self * Transform3D(rot_x90, local_b))

	var lbl: Label3D = Label3D.new()
	lbl.name = "TitleLabel"
	lbl.text = title_txt
	lbl.font = _get_kremlin_font() if use_kremlin else _get_cyrillic_font()
	lbl.font_size = 38
	lbl.pixel_size = clampf(plate_h * 0.0108, 0.00062, 0.00142)
	lbl.modulate = title_col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#0c0d0c")
	lbl.shaded = true
	lbl.position = Vector3(0.0, plate_h * 0.16 if not sub_txt.is_empty() else 0.0, 0.026)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var sub: Label3D = Label3D.new()
		sub.name = "SubLabel"
		sub.text = sub_txt
		sub.font = _get_cyrillic_font()
		sub.font_size = 28
		sub.pixel_size = clampf(plate_h * 0.0080, 0.00052, 0.00108)
		sub.modulate = Color("#e6dec3")
		sub.outline_size = 2
		sub.outline_modulate = Color("#0c0d0c")
		sub.shaded = true
		sub.position = Vector3(0.0, -plate_h * 0.22, 0.026)
		root.add_child(sub)


func _add_wall_segment(
	parent: Node3D,
	seg_name: String,
	p0: Vector3,
	p1: Vector3,
	inward_normal: Vector3,
	add_proxy: bool = true,
	add_occluder: bool = true
) -> void:
	## Builds a concrete wall segment with Soviet sea-green dado, steel cap molding, ochre stripe, and baseboard.
	var span: Vector3 = p1 - p0
	var length_m: float = Vector2(span.x, span.z).length()
	if length_m < 0.05:
		return
	var mid: Vector3 = (p0 + p1) * 0.5
	var yaw_rad: float = atan2(inward_normal.x, inward_normal.z)
	var wall_root: Node3D = Node3D.new()
	wall_root.name = seg_name
	wall_root.position = Vector3(mid.x, 0.0, mid.z)
	wall_root.rotation.y = yaw_rad
	parent.add_child(wall_root)

	# Wall core extends 0.50m behind the interior face (z = -0.25)
	_add_mesh_box(wall_root, "ConcreteCore", Vector3(length_m, ROOM_H + 0.4, 0.50), Vector3(0.0, (ROOM_H + 0.4) * 0.5, -0.25), _mat_concrete_wall)
	_add_mesh_box(wall_root, "DadoGreen", Vector3(length_m, 1.62, 0.032), Vector3(0.0, 0.81, 0.016), _mat_dado_green)
	_add_mesh_box(wall_root, "DadoCap", Vector3(length_m, 0.045, 0.052), Vector3(0.0, 1.635, 0.026), _mat_door_frame)
	_add_mesh_box(wall_root, "WallStripe", Vector3(length_m, 0.095, 0.038), Vector3(0.0, 1.705, 0.019), _mat_wall_stripe)
	_add_mesh_box(wall_root, "BaseSkirt", Vector3(length_m, 0.15, 0.070), Vector3(0.0, 0.075, 0.035), _mat_concrete_plinth)

	if add_proxy:
		var proxy_pos: Vector3 = Vector3(mid.x - inward_normal.x * 0.25, ROOM_H * 0.5, mid.z - inward_normal.z * 0.25)
		_add_box_proxy("%sProxy" % seg_name, Vector3(length_m + 0.2, ROOM_H, 0.50), proxy_pos, Vector3(0.0, rad_to_deg(yaw_rad), 0.0))
	if add_occluder:
		_add_box_occluder(wall_root, "%sOcc" % seg_name, Vector3(length_m - 0.10, ROOM_H - 0.12, 0.26), Vector3(0.0, ROOM_H * 0.5, -0.25))


func _build_l_shaped_shell() -> void:
	var shell: Node3D = Node3D.new()
	shell.name = "WorkshopShell"
	add_child(shell)

	# Floors (Leg 1 + Leg 2) and continuous analytical Jolt floor proxies
	_add_floor_slab(shell, "WorkshopFloor_Leg1", LEG1_X_MIN, LEG1_X_MAX, Z_ENTRY, ROOM_Z_MAX)
	_add_floor_slab(shell, "WorkshopFloor_Leg2", LEG1_X_MAX, LEG2_X_MAX, LEG2_Z_MIN, ROOM_Z_MAX)
	_add_box_proxy("WorkshopFloorProxy_Leg1", Vector3(LEG1_X_MAX - LEG1_X_MIN + 0.4, 0.40, ROOM_Z_MAX - Z_ENTRY + 0.4), Vector3(0.0, -0.20, (Z_ENTRY + ROOM_Z_MAX) * 0.5))
	_add_box_proxy("WorkshopFloorProxy_Leg2", Vector3(LEG2_X_MAX - LEG1_X_MAX + 0.4, 0.40, ROOM_Z_MAX - LEG2_Z_MIN + 0.4), Vector3((LEG1_X_MAX + LEG2_X_MAX) * 0.5, -0.20, (LEG2_Z_MIN + ROOM_Z_MAX) * 0.5))

	# Recessed steel floor expansion joints
	for jz: float in [53.40, 55.60]:
		_add_mesh_box(shell, "FloorJoint_Z_%d" % int(jz * 10.0), Vector3(LEG2_X_MAX - LEG1_X_MIN - 0.14, 0.006, 0.028), Vector3((LEG1_X_MIN + LEG2_X_MAX) * 0.5, 0.002, jz), _mat_cast_iron)
	for jx: float in [0.0, 2.40, 5.10]:
		var z0_j: float = Z_ENTRY if jx < 2.39 else LEG2_Z_MIN
		_add_mesh_box(shell, "FloorJoint_X_%d" % int(jx * 10.0), Vector3(0.028, 0.006, ROOM_Z_MAX - z0_j - 0.14), Vector3(jx, 0.002, (z0_j + ROOM_Z_MAX) * 0.5), _mat_cast_iron)

	# Ceilings (Leg 1 + Leg 2) + proxies
	_add_mesh_box(shell, "WorkshopCeiling_Leg1", Vector3((LEG1_X_MAX - LEG1_X_MIN) + 1.0, 0.40, (ROOM_Z_MAX - Z_ENTRY) + 0.8), Vector3(0.0, ROOM_H + 0.20, (Z_ENTRY + ROOM_Z_MAX) * 0.5), _mat_concrete_ceiling)
	_add_mesh_box(shell, "WorkshopCeiling_Leg2", Vector3((LEG2_X_MAX - LEG1_X_MAX) + 0.8, 0.40, (ROOM_Z_MAX - LEG2_Z_MIN) + 0.8), Vector3((LEG1_X_MAX + LEG2_X_MAX) * 0.5, ROOM_H + 0.20, (LEG2_Z_MIN + ROOM_Z_MAX) * 0.5), _mat_concrete_ceiling)
	_add_box_proxy("WorkshopCeilingProxy_Leg1", Vector3(LEG1_X_MAX - LEG1_X_MIN + 0.6, 0.40, ROOM_Z_MAX - Z_ENTRY + 0.4), Vector3(0.0, ROOM_H + 0.20, (Z_ENTRY + ROOM_Z_MAX) * 0.5))
	_add_box_proxy("WorkshopCeilingProxy_Leg2", Vector3(LEG2_X_MAX - LEG1_X_MAX + 0.6, 0.40, ROOM_Z_MAX - LEG2_Z_MIN + 0.4), Vector3((LEG1_X_MAX + LEG2_X_MAX) * 0.5, ROOM_H + 0.20, (LEG2_Z_MIN + ROOM_Z_MAX) * 0.5))

	# Exterior L-shaped walls
	_add_wall_segment(shell, "WorkshopWall_West", Vector3(LEG1_X_MIN, 0.0, Z_ENTRY - 0.25), Vector3(LEG1_X_MIN, 0.0, ROOM_Z_MAX + 0.25), Vector3.RIGHT)
	_add_wall_segment(shell, "WorkshopWall_South", Vector3(LEG1_X_MIN - 0.25, 0.0, ROOM_Z_MAX), Vector3(LEG2_X_MAX + 0.25, 0.0, ROOM_Z_MAX), Vector3.FORWARD)
	_add_wall_segment(shell, "WorkshopWall_EastStub", Vector3(LEG1_X_MAX, 0.0, Z_ENTRY - 0.25), Vector3(LEG1_X_MAX, 0.0, LEG2_Z_MIN + 0.20), Vector3.LEFT)
	_add_wall_segment(shell, "WorkshopWall_Leg2North", Vector3(LEG1_X_MAX - 0.20, 0.0, LEG2_Z_MIN), Vector3(LEG2_X_MAX + 0.25, 0.0, LEG2_Z_MIN), Vector3.BACK)
	_add_wall_segment(shell, "WorkshopWall_Leg2East", Vector3(LEG2_X_MAX, 0.0, LEG2_Z_MIN - 0.25), Vector3(LEG2_X_MAX, 0.0, ROOM_Z_MAX + 0.25), Vector3.LEFT)

	# North Bulkhead Wall flanking doorway (dado/cap/stripe/trim on Z = 50.75 facing +Z into workshop)
	# Note: ApproachHallway3D provides the shared 0.50m concrete core & proxy at Z = 50.25..50.75, X = -2.60..+2.60.
	for sx_d: float in [-1.0, 1.0]:
		var dtag: String = "W" if sx_d < 0.0 else "E"
		var x0_w: float = -2.40 if sx_d < 0.0 else 0.72
		var x1_w: float = -0.72 if sx_d < 0.0 else 2.40
		var w_seg: float = x1_w - x0_w
		var xm: float = (x0_w + x1_w) * 0.5
		_add_mesh_box(shell, "WorkshopNorthDado_%s" % dtag, Vector3(w_seg, 1.62, 0.032), Vector3(xm, 0.81, Z_ENTRY + 0.016), _mat_dado_green)
		_add_mesh_box(shell, "WorkshopNorthCap_%s" % dtag, Vector3(w_seg, 0.045, 0.052), Vector3(xm, 1.635, Z_ENTRY + 0.026), _mat_door_frame)
		_add_mesh_box(shell, "WorkshopNorthStripe_%s" % dtag, Vector3(w_seg, 0.095, 0.038), Vector3(xm, 1.705, Z_ENTRY + 0.019), _mat_wall_stripe)
		_add_mesh_box(shell, "WorkshopNorthSkirt_%s" % dtag, Vector3(w_seg, 0.15, 0.070), Vector3(xm, 0.075, Z_ENTRY + 0.035), _mat_concrete_plinth)
		# Steel doorway trim jambs on workshop side
		_add_mesh_box(shell, "WorkshopDoorTrim_%s" % dtag, Vector3(0.14, 2.48, 0.12), Vector3(sx_d * 0.79, 1.24, Z_ENTRY + 0.06), _mat_door_frame)
	_add_mesh_box(shell, "WorkshopDoorTrim_Top", Vector3(1.72, 0.16, 0.14), Vector3(0.0, 2.42, Z_ENTRY + 0.07), _mat_door_frame)
	_add_mesh_box(shell, "WorkshopDoorThresholdLip", Vector3(1.56, 0.016, 0.055), Vector3(0.0, 0.008, Z_ENTRY + 0.05), _mat_hazard_yellow)

	# Plaques framing the interior doorway & L-wing archway
	_add_plaque_with_text(shell, "WorkshopDoorInteriorPlaque", Vector3(0.0, 2.72, Z_ENTRY + 0.02), Vector3.ZERO, 1.48, 0.24, "WORKSHOP  •  SPAREPARTS", "МАСТЕРСКАЯ И СКЛАД ЗИП  •  ОТМ. +12.5", Color("#ffb000"), true)
	_add_plaque_with_text(shell, "LWingArchPlaque", Vector3(LEG1_X_MAX - 0.02, 2.95, 55.15), Vector3(0.0, -90.0, 0.0), 1.05, 0.20, "СКЛАД ЗИП  6 кВ →", "ПРЕДОХРАНИТЕЛИ • АРМАТУРА", Color("#ffb000"), false)


func _build_pilasters_and_ceiling_ribs() -> void:
	var ribs: Node3D = Node3D.new()
	ribs.name = "WorkshopConcreteRibs"
	add_child(ribs)

	var rot_z90: Basis = Basis(Vector3.FORWARD, PI * 0.5)
	var rot_x90: Basis = Basis(Vector3.RIGHT, PI * 0.5)

	# Leg 1 transverse ceiling beams & West/East pilasters
	for bz: float in [52.80, 55.15, 57.38]:
		_add_mesh_box(ribs, "Leg1CeilRib_%d" % int(bz * 10.0), Vector3(4.76, 0.26, 0.28), Vector3(0.0, ROOM_H - 0.13, bz), _mat_concrete_plinth)
		_add_mesh_box(ribs, "Leg1CeilFlange_%d" % int(bz * 10.0), Vector3(4.72, 0.032, 0.32), Vector3(0.0, ROOM_H - 0.27, bz), _mat_door_frame)
		_add_mesh_box(ribs, "Leg1Pilaster_W_%d" % int(bz * 10.0), Vector3(0.18, ROOM_H, 0.30), Vector3(LEG1_X_MIN + 0.09, ROOM_H * 0.5, bz), _mat_concrete_plinth)
		_add_mesh_box(ribs, "Leg1PilasterHazard_W_%d" % int(bz * 10.0), Vector3(0.195, 0.42, 0.32), Vector3(LEG1_X_MIN + 0.095, 0.35, bz), _mat_hazard_yellow)
		_add_mesh_box(ribs, "Leg1Haunch_W_%d" % int(bz * 10.0), Vector3(0.065, 0.44, 0.18), Vector3(LEG1_X_MIN + 0.29, ROOM_H - 0.39, bz), _mat_door_frame, Vector3(0.0, 0.0, -42.0))
		_bolt_xf.append(Transform3D(rot_z90, Vector3(LEG1_X_MIN + 0.20, ROOM_H - 0.56, bz)))

	# Hero L-corner pilaster & bolted steel hazard armor at X = +2.40, Z = 52.75
	_add_mesh_box(ribs, "LCornerPilaster", Vector3(0.28, ROOM_H, 0.28), Vector3(LEG1_X_MAX - 0.06, ROOM_H * 0.5, LEG2_Z_MIN - 0.06), _mat_concrete_plinth)
	_add_mesh_box(ribs, "LCornerArmorW", Vector3(0.035, ROOM_H, 0.22), Vector3(LEG1_X_MAX - 0.21, ROOM_H * 0.5, LEG2_Z_MIN - 0.08), _mat_door_frame)
	_add_mesh_box(ribs, "LCornerArmorS", Vector3(0.22, ROOM_H, 0.035), Vector3(LEG1_X_MAX - 0.08, ROOM_H * 0.5, LEG2_Z_MIN + 0.09), _mat_door_frame)
	_add_mesh_box(ribs, "LCornerHazardW", Vector3(0.046, 0.92, 0.23), Vector3(LEG1_X_MAX - 0.215, 0.54, LEG2_Z_MIN - 0.08), _mat_hazard_yellow)
	_add_mesh_box(ribs, "LCornerHazardS", Vector3(0.23, 0.92, 0.046), Vector3(LEG1_X_MAX - 0.08, 0.54, LEG2_Z_MIN + 0.095), _mat_hazard_yellow)
	for lby: float in [0.24, 0.62, 1.00, 1.65, 2.40, 3.10]:
		_bolt_xf.append(Transform3D(rot_x90, Vector3(LEG1_X_MAX - 0.08, lby, LEG2_Z_MIN + 0.115)))

	# Leg 2 transverse ceiling beams & pilasters along X = 3.85, 5.85, 7.68
	for bx: float in [3.85, 5.85, 7.68]:
		_add_mesh_box(ribs, "Leg2CeilRib_%d" % int(bx * 10.0), Vector3(0.28, 0.26, 4.76), Vector3(bx, ROOM_H - 0.13, (LEG2_Z_MIN + ROOM_Z_MAX) * 0.5), _mat_concrete_plinth)
		_add_mesh_box(ribs, "Leg2CeilFlange_%d" % int(bx * 10.0), Vector3(0.32, 0.032, 4.72), Vector3(bx, ROOM_H - 0.27, (LEG2_Z_MIN + ROOM_Z_MAX) * 0.5), _mat_door_frame)
		for sz_p: Array in [["N", LEG2_Z_MIN + 0.09, -1.0], ["S", ROOM_Z_MAX - 0.09, 1.0]]:
			var ptag: String = str(sz_p[0])
			var pz: float = float(sz_p[1])
			var psign: float = float(sz_p[2])
			_add_mesh_box(ribs, "Leg2Pilaster_%s_%d" % [ptag, int(bx * 10.0)], Vector3(0.30, ROOM_H, 0.18), Vector3(bx, ROOM_H * 0.5, pz), _mat_concrete_plinth)
			_add_mesh_box(ribs, "Leg2PilasterHaz_%s_%d" % [ptag, int(bx * 10.0)], Vector3(0.32, 0.42, 0.195), Vector3(bx, 0.35, pz - psign * 0.005), _mat_hazard_yellow)
			_add_mesh_box(ribs, "Leg2Haunch_%s_%d" % [ptag, int(bx * 10.0)], Vector3(0.18, 0.44, 0.065), Vector3(bx, ROOM_H - 0.39, pz - psign * 0.20), _mat_door_frame, Vector3(-psign * 42.0, 0.0, 0.0))
			_bolt_xf.append(Transform3D(rot_x90, Vector3(bx, ROOM_H - 0.56, pz - psign * 0.11)))


func _build_overhead_utilities() -> void:
	var util: Node3D = Node3D.new()
	util.name = "WorkshopOverheadUtilities"
	add_child(util)

	var leg1_len: float = ROOM_Z_MAX - Z_ENTRY - 0.12
	var leg1_cz: float = (Z_ENTRY + ROOM_Z_MAX) * 0.5
	# Galvanized HVAC trunk continuing from corridor (X = -0.74, Y = 3.41) into workshop South wall
	_add_mesh_box(util, "WorkshopHVACTrunk_Leg1", Vector3(0.50, 0.24, leg1_len), Vector3(-0.74, ROOM_H - 0.24, leg1_cz), _mat_galvanized)
	_add_mesh_box(util, "HVACNorthWallCollar", Vector3(0.58, 0.32, 0.08), Vector3(-0.74, ROOM_H - 0.24, Z_ENTRY + 0.04), _mat_door_frame)
	_add_mesh_box(util, "HVACSouthWallCollar", Vector3(0.58, 0.32, 0.08), Vector3(-0.74, ROOM_H - 0.24, ROOM_Z_MAX - 0.04), _mat_door_frame)
	# Branch duct turning East into Leg 2 storage alcove
	var leg2_len: float = LEG2_X_MAX - (-0.74) - 0.10
	var leg2_cx: float = (-0.74 + LEG2_X_MAX) * 0.5
	_add_mesh_box(util, "WorkshopHVACBranch_Leg2", Vector3(leg2_len, 0.22, 0.38), Vector3(leg2_cx, ROOM_H - 0.24, 54.05), _mat_galvanized)
	_add_mesh_box(util, "HVACEastEndCollar", Vector3(0.08, 0.30, 0.46), Vector3(LEG2_X_MAX - 0.04, ROOM_H - 0.24, 54.05), _mat_door_frame)

	# West wall utility pipes (GOST blue condensate + yellow air line)
	_add_mesh_cyl(util, "WorkshopWaterPipe", 0.056, leg1_len, Vector3(LEG1_X_MIN + 0.16, 3.06, leg1_cz), _mat_gost_blue, Vector3(90.0, 0.0, 0.0), 14)
	_add_mesh_cyl(util, "WorkshopAirPipe", 0.044, leg1_len, Vector3(LEG1_X_MIN + 0.16, 2.90, leg1_cz), _mat_wall_stripe, Vector3(90.0, 0.0, 0.0), 12)
	for pz: float in [51.80, 54.10, 56.40]:
		_add_mesh_box(util, "WestPipeClamp_%d" % int(pz * 10.0), Vector3(0.28, 0.045, 0.06), Vector3(LEG1_X_MIN + 0.14, 2.84, pz), _mat_door_frame)

	# Overhead perforated cable tray running South then turning East into Leg 2
	_add_mesh_box(util, "CableTrayLeg1", Vector3(0.34, 0.022, leg1_len), Vector3(1.80, 2.94, leg1_cz), _mat_metal_grate)
	_add_mesh_cyl(util, "TrayCableA", 0.022, leg1_len, Vector3(1.74, 2.974, leg1_cz), _mat_rubber, Vector3(90.0, 0.0, 0.0), 8)
	_add_mesh_cyl(util, "TrayCableB", 0.020, leg1_len, Vector3(1.86, 2.974, leg1_cz), _mat_rubber, Vector3(90.0, 0.0, 0.0), 8)
	var tray2_len: float = LEG2_X_MAX - 1.80 - 0.08
	_add_mesh_box(util, "CableTrayLeg2", Vector3(tray2_len, 0.022, 0.34), Vector3(1.80 + tray2_len * 0.5, 2.94, 55.60), _mat_metal_grate)
	_add_mesh_cyl(util, "Tray2CableA", 0.022, tray2_len, Vector3(1.80 + tray2_len * 0.5, 2.974, 55.54), _mat_rubber, Vector3(0.0, 0.0, 90.0), 8)
	_add_mesh_cyl(util, "Tray2CableB", 0.020, tray2_len, Vector3(1.80 + tray2_len * 0.5, 2.974, 55.66), _mat_rubber, Vector3(0.0, 0.0, 90.0), 8)


func _build_workbench_and_pegboard() -> void:
	# 1. Hero 130-Part Blender 5.3 CAD Soviet Heavy Workbench (ВЕРСТАК) + Vise + Lamp + Tabletop Props
	var wb: Node3D = Node3D.new()
	wb.name = "SovietWorkbench"
	wb.position = Vector3(-0.10, 0.0, 56.78)
	add_child(wb)

	var wb_scene: PackedScene = load(PATH_WORKBENCH_GLB) as PackedScene
	if wb_scene != null:
		var wb_inst: Node3D = wb_scene.instantiate() as Node3D
		wb_inst.name = "SovietWorkbenchVerstakGLB"
		wb_inst.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		wb.add_child(wb_inst)
		_apply_cad_material_slots(wb_inst, {
			"olive_enamel": _mat_olive_door,
			"armor_slate": _mat_armor_door,
			"cast_iron": _mat_cast_iron,
			"dark_steel": _mat_door_frame,
			"wood_bench": _mat_wood_bench,
			"brass": _mat_brass,
			"copper": _mat_copper,
			"stainless": _mat_stainless,
			"alarm_red": _mat_alarm_red,
			"galvanized": _mat_galvanized,
			"blueprint": _mat_blueprint,
			"lamp_bulb": _mat_warm_bulb,
		})
	_add_plaque_with_text(wb, "WorkbenchPlaque", Vector3(0.28, 0.75, -0.386), Vector3(0.0, 180.0, 0.0), 0.72, 0.12, "ВЕРСТАК  №1  •  СЕКТОР 84", "ТЕХНИЧЕСКОЕ ОБСЛУЖИВАНИЕ", Color("#ffb000"), false)

	# Anti-fatigue ribbed rubber floor mat in front of workbench + analytical proxy
	var mat_node: MeshInstance3D = _add_mesh_box(self, "WorkbenchRubberMat", Vector3(2.10, 0.014, 0.76), Vector3(-0.10, 0.007, 55.90), _mat_rubber)
	mat_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_box_proxy("WorkbenchRubberMatProxy", Vector3(2.10, 0.016, 0.76), Vector3(-0.10, 0.008, 55.90), Vector3.ZERO, "RUBBER_MAT")
	_add_box_proxy("SovietWorkbenchProxy", Vector3(2.48, 0.92, 0.90), Vector3(-0.10, 0.46, 56.78))

	# 2. 98-Part Blender 5.3 CAD Perforated Steel Tool Pegboard (ИНСТРУМЕНТАЛЬНЫЙ ЩИТ) above workbench
	var pb: Node3D = Node3D.new()
	pb.name = "ToolPegboard"
	pb.position = Vector3(-0.10, 1.82, ROOM_Z_MAX - 0.03)
	add_child(pb)
	var pb_scene: PackedScene = load(PATH_PEGBOARD_GLB) as PackedScene
	if pb_scene != null:
		var pb_inst: Node3D = pb_scene.instantiate() as Node3D
		pb_inst.name = "SovietToolPegboardGLB"
		pb_inst.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		pb.add_child(pb_inst)
		_apply_cad_material_slots(pb_inst, {
			"dark_steel": _mat_door_frame,
			"pegboard_backing": _mat_pegboard_backing,
			"cast_iron": _mat_cast_iron,
			"stainless": _mat_stainless,
			"alarm_red": _mat_alarm_red,
			"wood_bench": _mat_wood_bench,
			"bakelite": _mat_bakelite,
			"brass": _mat_brass,
		})
	_add_plaque_with_text(pb, "PegboardPlaque", Vector3(0.0, 0.56, -0.01), Vector3(0.0, 180.0, 0.0), 0.94, 0.14, "ИНСТРУМЕНТ СМЕНЫ", "ВЕРНУТЬ НА МЕСТО ПОСЛЕ РАБОТ", Color("#ffb000"), false)

	# 3. 92-Part Blender 5.3 CAD Burnt-Fuse Steel Scrap Bin (ОТРАБОТАННЫЕ ПК-6) directly East of workbench
	var bin: Node3D = Node3D.new()
	bin.name = "BurntFuseScrapBin"
	bin.position = Vector3(1.54, 0.0, 56.85)
	add_child(bin)
	_scrap_bin_root = bin
	var bin_scene: PackedScene = load(PATH_SCRAP_BIN_GLB) as PackedScene
	if bin_scene != null:
		var bin_inst: Node3D = bin_scene.instantiate() as Node3D
		bin_inst.name = "SovietBurntFuseScrapBinGLB"
		bin_inst.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		bin.add_child(bin_inst)
		_apply_cad_material_slots(bin_inst, {
			"armor_slate": _mat_armor_door,
			"cast_iron": _mat_cast_iron,
			"dark_steel": _mat_door_frame,
			"hazard_yellow": _mat_hazard_yellow,
			"brass": _mat_brass,
		})
	_add_plaque_with_text(bin, "ScrapBinPlaque", Vector3(0.0, 0.44, -0.238), Vector3(0.0, 180.0, 0.0), 0.38, 0.11, "БРАК  •  ПК-6", "УТИЛИЗАЦИЯ", Color("#ffb000"), false)
	_add_box_proxy("BurntFuseScrapBinProxy", Vector3(0.48, 0.68, 0.48), Vector3(1.54, 0.34, 56.85))

	var scrap_body: StaticBody3D = StaticBody3D.new()
	scrap_body.name = "ScrapBinInteractBody"
	scrap_body.collision_layer = 1 << 1
	scrap_body.collision_mask = 0
	scrap_body.set_meta("workshop_scrap_bin", true)
	bin.add_child(scrap_body)
	var scrap_cs: CollisionShape3D = CollisionShape3D.new()
	scrap_cs.name = "ScrapBinInteractShape"
	var scrap_box: BoxShape3D = BoxShape3D.new()
	scrap_box.size = Vector3(0.54, 0.76, 0.54)
	scrap_cs.shape = scrap_box
	scrap_cs.position = Vector3(0.0, 0.38, 0.0)
	scrap_body.add_child(scrap_cs)
	_proxy_count += 1


func _spawn_pk6_porcelain_fuse(parent: Node3D, fuse_name: String, is_big: bool = false, is_blown: bool = false) -> Node3D:
	## Instantiates a 83/91-Part Blender 5.3 CAD 1984 Soviet ПК-6 6kV Porcelain HV Fuse (Standard or BIG K-500).
	var fuse: Node3D = Node3D.new()
	fuse.name = fuse_name
	parent.add_child(fuse)

	var r: float = 0.048 if is_big else 0.028
	var barrel_mat: Material = _mat_porcelain_blown if is_blown else _mat_porcelain
	var fuse_path: String = PATH_FUSE_K500_GLB if is_big else PATH_FUSE_STD_GLB
	var fuse_scene: PackedScene = load(fuse_path) as PackedScene
	if fuse_scene != null:
		var finst: Node3D = fuse_scene.instantiate() as Node3D
		finst.name = "PK6FuseCAD_GLB"
		fuse.add_child(finst)
		_apply_cad_material_slots(finst, {
			"porcelain_body": barrel_mat,
			"brass_ferrule": _mat_brass,
			"copper_blade": _mat_copper,
			"band_red": _mat_alarm_red,
			"band_accent": _mat_hazard_yellow if is_big else _mat_bakelite,
			"cast_iron": _mat_cast_iron,
		})

	var lbl: Label3D = Label3D.new()
	lbl.name = "FuseRatingStamp"
	lbl.text = "ПК-6 К-500\n250 А" if is_big else "ПК-6  6кВ\n40 А"
	lbl.font = _get_cyrillic_font()
	lbl.font_size = 24 if is_big else 20
	lbl.pixel_size = 0.00058 if is_big else 0.00052
	lbl.modulate = Color("#e6dec3") if is_blown else Color("#141414")
	lbl.shaded = true
	lbl.position = Vector3(0.0, 0.020, r + (0.008 if is_big else 0.006))
	fuse.add_child(lbl)
	return fuse


func _build_fuse_storage_rack() -> void:
	# Hero 107-Part Blender 5.3 CAD ПК-6 6kV Porcelain Fuse Storage Rack on North Wall of East L-Wing (X = +5.10, Z = 53.20)
	var rack: Node3D = Node3D.new()
	rack.name = "PK6FuseStorageRack"
	rack.position = Vector3(5.10, 0.0, 53.20)
	add_child(rack)

	var rack_scene: PackedScene = load(PATH_FUSE_RACK_GLB) as PackedScene
	if rack_scene != null:
		var rack_inst: Node3D = rack_scene.instantiate() as Node3D
		rack_inst.name = "SovietPK6FuseRackGLB"
		rack.add_child(rack_inst)
		_apply_cad_material_slots(rack_inst, {
			"olive_enamel": _mat_olive_door,
			"armor_slate": _mat_armor_door,
			"dark_steel": _mat_door_frame,
			"cast_iron": _mat_cast_iron,
			"hazard_yellow": _mat_hazard_yellow,
			"wood_bench": _mat_wood_bench,
			"brass": _mat_brass,
			"stainless": _mat_stainless,
		})

	_add_plaque_with_text(rack, "FuseRackHeaderPlaque", Vector3(0.0, 1.92, 0.320), Vector3.ZERO, 1.62, 0.22, "HV FUSES  •  PK-6  6KV", "СТАНДАРТНЫЕ (ПК-6) И ГЛАВНЫЕ (К-500)", Color("#ffb000"), true)

	# Top Tray (Y = 1.44): 4 Standard ПК-6 Spare Fuses (ПТН-1 / ПТН-2 / ТГ-СН / РЗМ-488)
	# Bot Tray (Y = 1.00): 3 BIG ПК-6-К500 Main Turbine Spare Fuses
	var tray_specs: Array[Array] = [
		[1.44, "standard", [-0.72, -0.24, 0.24, 0.72], ["01", "02", "03", "04"], "ПК-6  •  ПТН / ТГ-СН / РЗМ"],
		[1.00, "big_k500", [-0.60, 0.00, 0.60], ["К1", "К2", "К3"], "К-500  •  ГЛАВНАЯ ТУРБИНА"],
	]
	var slot_idx: int = 0
	for tspec: Array in tray_specs:
		var ty: float = float(tspec[0])
		var kind: String = str(tspec[1])
		var is_big: bool = (kind == "big_k500")
		var x_list: Array = tspec[2] as Array
		var tags: Array = tspec[3] as Array
		var tray_title: String = str(tspec[4])

		var tray: Node3D = Node3D.new()
		tray.name = "FuseTray_%d" % int(ty * 100.0)
		tray.position = Vector3(0.0, ty, 0.02)
		tray.rotation_degrees = Vector3(24.0, 0.0, 0.0)
		rack.add_child(tray)
		_add_plaque_with_text(tray, "TrayClassPlaque", Vector3(-0.62, 0.046, 0.233), Vector3.ZERO, 0.72, 0.052, tray_title, "", Sector84Types.COLOR_HAZARD_YELLOW if is_big else Sector84Types.COLOR_TRACTOR_PAPER, false)

		for fi: int in range(x_list.size()):
			var fx: float = float(x_list[fi])
			var tag_plate: Node3D = Node3D.new()
			tag_plate.name = "SlotTag_%d" % slot_idx
			tag_plate.position = Vector3(fx, 0.048, 0.236)
			tray.add_child(tag_plate)
			_add_mesh_box(tag_plate, "TagFace", Vector3(0.11, 0.044, 0.008), Vector3.ZERO, _mat_plaque)
			var tlbl: Label3D = Label3D.new()
			tlbl.name = "TagNum"
			tlbl.text = str(tags[fi])
			tlbl.font = _get_cyrillic_font()
			tlbl.font_size = 24
			tlbl.pixel_size = 0.00085
			tlbl.modulate = Color("#ffb000")
			tlbl.shaded = true
			tlbl.position = Vector3(0.0, 0.0, 0.007)
			tag_plate.add_child(tlbl)

			var anchor: Node3D = Node3D.new()
			anchor.name = "FuseSlot_%d" % slot_idx
			anchor.position = Vector3(fx, 0.102 if is_big else 0.086, 0.0)
			anchor.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			tray.add_child(anchor)
			var fmesh: Node3D = _spawn_pk6_porcelain_fuse(anchor, "PK6FuseMesh_%d" % slot_idx, is_big, false)
			_fuse_slot_anchors.append(anchor)

			# Layer-2 StaticBody3D interact collider on each rack slot
			var slot_body: StaticBody3D = StaticBody3D.new()
			slot_body.name = "WorkshopFuseSlotBody_%d" % slot_idx
			slot_body.collision_layer = 1 << 1
			slot_body.collision_mask = 0
			slot_body.set_meta("workshop_fuse_slot_idx", slot_idx)
			slot_body.set_meta("workshop_fuse_kind", kind)
			tray.add_child(slot_body)
			var slot_cs: CollisionShape3D = CollisionShape3D.new()
			slot_cs.name = "WorkshopFuseSlotShape_%d" % slot_idx
			var slot_box: BoxShape3D = BoxShape3D.new()
			slot_box.size = Vector3(0.22 if is_big else 0.18, 0.16, 0.42)
			slot_cs.shape = slot_box
			slot_cs.position = Vector3(fx, 0.10, 0.0)
			slot_body.add_child(slot_cs)
			_proxy_count += 1

			_fuse_slots.append({
				"idx": slot_idx,
				"kind": kind,
				"occupied": true,
				"anchor": anchor,
				"fuse_node": fmesh,
				"body": slot_body,
			})
			slot_idx += 1

	# Hollow 5-piece analytical rack frame so front fuse tray openings remain unobstructed for Layer-2 raycasting
	_add_box_proxy("PK6FuseRackBaseProxy", Vector3(2.24, 0.72, 0.66), Vector3(5.10, 0.36, 53.20))
	_add_box_proxy("PK6FuseRackBackProxy", Vector3(2.24, 1.38, 0.08), Vector3(5.10, 1.39, 52.92))
	_add_box_proxy("PK6FuseRackPostLProxy", Vector3(0.10, 1.38, 0.66), Vector3(4.02, 1.39, 53.20))
	_add_box_proxy("PK6FuseRackPostRProxy", Vector3(0.10, 1.38, 0.66), Vector3(6.18, 1.39, 53.20))
	_add_box_proxy("PK6FuseRackTopProxy", Vector3(2.24, 0.24, 0.68), Vector3(5.10, 1.98, 53.20))


func _build_heavy_storage_wing() -> void:
	# 1. Heavy 3-Tier Warehouse Shelving along East L-Wing South Wall (118-part Blender 5.3 CAD at X = +4.65, Z = 57.05)
	var shelf: Node3D = Node3D.new()
	shelf.name = "SpareValveShelving"
	shelf.position = Vector3(4.65, 0.0, 57.05)
	add_child(shelf)

	var shelf_scene: PackedScene = load(PATH_VALVE_SHELVING_GLB) as PackedScene
	if shelf_scene != null:
		var s_inst: Node3D = shelf_scene.instantiate() as Node3D
		s_inst.name = "SpareValveShelvingGLB"
		shelf.add_child(s_inst)
		_apply_cad_material_slots(s_inst, {
			"armor_slate": _mat_armor_door,
			"olive_enamel": _mat_olive_door,
			"cast_iron": _mat_cast_iron,
			"dark_steel": _mat_dark_steel,
			"alarm_red": _mat_alarm_red,
			"brass": _mat_brass,
			"wood_bench": _mat_wood_bench,
		})
	_add_plaque_with_text(shelf, "ShelvingPlaque", Vector3(0.0, 1.84, -0.332), Vector3(0.0, 180.0, 0.0), 1.10, 0.16, "СКЛАД АРМАТУРЫ", "ЗАДВИЖКИ • ФЛАНЦЫ • ПОДШИПНИКИ", Color("#e6dec3"), false)
	_add_box_proxy("SpareValveShelvingProxy", Vector3(2.60, 2.06, 0.70), Vector3(4.65, 1.03, 57.05))

	# Instanced Lead Sample & Spare Crates next to shelving (X = +6.55, Z = 56.95)
	var crates: Node3D = Node3D.new()
	crates.name = "WorkshopLeadCrates"
	crates.position = Vector3(6.55, 0.0, 56.95)
	add_child(crates)
	var crates_scene: PackedScene = load(PATH_LEAD_CRATES_GLB) as PackedScene
	if crates_scene != null:
		var c_inst: Node3D = crates_scene.instantiate() as Node3D
		c_inst.name = "WorkshopLeadCratesGLB"
		c_inst.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		crates.add_child(c_inst)
		_apply_cad_material_slots(c_inst, {
			"wood_crate": _mat_wood_bench,
			"dark_steel": _mat_door_frame,
			"enamel_grey": _mat_armor_door,
			"hazard_yellow": _mat_hazard_yellow,
			"cast_iron": _mat_cast_iron,
			"brass": _mat_brass,
		})
	_add_box_proxy("WorkshopCratesProxy", Vector3(0.86, 0.88, 0.58), Vector3(6.55, 0.44, 56.95))

	# 2. Slatted Timber Pallet w/ 200L Turbine Oil Drums (140-part Blender 5.3 CAD along East End Wall X = +7.26, Z = 54.45)
	var pallet: Node3D = Node3D.new()
	pallet.name = "TurbineOilDrumPallet"
	pallet.position = Vector3(7.26, 0.0, 54.45)
	add_child(pallet)
	var pallet_scene: PackedScene = load(PATH_OIL_DRUM_PALLET_GLB) as PackedScene
	if pallet_scene != null:
		var p_inst: Node3D = pallet_scene.instantiate() as Node3D
		p_inst.name = "TurbineOilDrumPalletGLB"
		pallet.add_child(p_inst)
		_apply_cad_material_slots(p_inst, {
			"wood_bench": _mat_wood_bench,
			"drum_olive": _mat_olive_door,
			"drum_blue": _mat_gost_blue,
			"cast_iron": _mat_cast_iron,
			"brass": _mat_brass,
			"stainless": _mat_stainless,
		})
	_add_box_proxy("OilDrumPalletProxy", Vector3(0.88, 1.02, 1.60), Vector3(7.26, 0.51, 54.45))

	# 3. Spare ОП-5 CO2 Cylinder Storage Rack (87-part Blender 5.3 CAD East End South Corner X = +7.42, Z = 55.85)
	var op5: Node3D = Node3D.new()
	op5.name = "SpareOP5CylinderRack"
	op5.position = Vector3(7.42, 0.0, 55.85)
	add_child(op5)
	var op5_scene: PackedScene = load(PATH_OP5_RACK_GLB) as PackedScene
	if op5_scene != null:
		var o_inst: Node3D = op5_scene.instantiate() as Node3D
		o_inst.name = "SpareOP5CylinderRackGLB"
		op5.add_child(o_inst)
		_apply_cad_material_slots(o_inst, {
			"dark_steel": _mat_dark_steel,
			"cast_iron": _mat_cast_iron,
			"hazard_yellow": _mat_hazard_yellow,
			"alarm_red": _mat_alarm_red,
			"brass": _mat_brass,
			"stainless": _mat_stainless,
			"bakelite": _mat_bakelite,
			"rubber": _mat_rubber,
		})
	_add_box_proxy("SpareOP5RackProxy", Vector3(0.46, 0.85, 0.96), Vector3(7.42, 0.425, 55.85))


func _build_wall_fixtures() -> void:
	var props: Node3D = Node3D.new()
	props.name = "WorkshopWallFixtures"
	add_child(props)

	# 1. Steel Spare Parts Drawer Cabinet (87-part Blender 5.3 CAD "ШКАФ ЗИП" on West Wall X = -2.08, Z = 53.15)
	var cab: Node3D = Node3D.new()
	cab.name = "WorkshopPartsCabinet"
	cab.position = Vector3(LEG1_X_MIN + 0.30, 0.0, 53.15)
	add_child(cab)
	var cab_scene: PackedScene = load(PATH_ZIP_CABINET_GLB) as PackedScene
	if cab_scene != null:
		var z_inst: Node3D = cab_scene.instantiate() as Node3D
		z_inst.name = "WorkshopPartsCabinetGLB"
		cab.add_child(z_inst)
		_apply_cad_material_slots(z_inst, {
			"armor_slate": _mat_armor_door,
			"olive_enamel": _mat_olive_door,
			"dark_steel": _mat_dark_steel,
			"cast_iron": _mat_cast_iron,
			"brass": _mat_brass,
			"stainless": _mat_stainless,
			"bakelite": _mat_bakelite,
		})
	_add_plaque_with_text(cab, "CabPlaque", Vector3(0.308, 1.52, 0.0), Vector3(0.0, 90.0, 0.0), 0.56, 0.13, "ШКАФ ЗИП  №02", "ПРОКЛАДКИ • КРЕПЁЖ", Color("#ffb000"), false)
	_add_box_proxy("WorkshopPartsCabinetProxy", Vector3(0.60, 1.76, 1.08), Vector3(LEG1_X_MIN + 0.30, 0.88, 53.15))

	# 2. ТАШ-1319 Wall Telephone near doorway (West Wall X = -2.368, Z = 51.65)
	var ph: Node3D = Node3D.new()
	ph.name = "WorkshopWallPhone"
	ph.position = Vector3(LEG1_X_MIN + 0.032, 1.44, 51.65)
	props.add_child(ph)
	var phone_scene: PackedScene = load(PATH_TASH_PHONE_GLB) as PackedScene
	if phone_scene != null:
		var ph_inst: Node3D = phone_scene.instantiate() as Node3D
		ph_inst.name = "WorkshopTashPhoneGLB"
		ph_inst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		ph.add_child(ph_inst)
		_apply_cad_material_slots(ph_inst, {
			"cast_iron": _mat_door_frame,
			"bakelite": _mat_bakelite,
			"brass": _mat_brass,
			"chrome": _mat_stainless,
			"rubber_cord": _mat_rubber,
			"enamel_cream": _mat_aid_cabinet,
			"enamel_mug": _mat_gost_blue,
			"wood_pencil": _mat_wood_bench,
			"paper_logbook": _mat_blueprint,
		})
	_add_plaque_with_text(props, "WorkshopPhonePlaque", Vector3(LEG1_X_MIN + 0.004, 1.94, 51.65), Vector3(0.0, 90.0, 0.0), 0.44, 0.11, "МАСТЕРСКАЯ", "ВНУТР. СВЯЗЬ  №07", Color("#ffb000"), false)

	# 3. Framed B1 Maintenance Schedule Wall Board (96-part Blender 5.3 CAD "ГРАФИК ППР" flush on West Wall Z = 54.45)
	var board: Node3D = Node3D.new()
	board.name = "MaintenanceScheduleBoard"
	board.position = Vector3(LEG1_X_MIN + 0.053, 1.56, 54.45)
	board.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	props.add_child(board)
	var board_scene: PackedScene = load(PATH_SCHEDULE_BOARD_GLB) as PackedScene
	if board_scene != null:
		var b_inst: Node3D = board_scene.instantiate() as Node3D
		b_inst.name = "MaintenanceScheduleBoardGLB"
		board.add_child(b_inst)
		var mat_paper: StandardMaterial3D = StandardMaterial3D.new()
		mat_paper.albedo_color = Color("#dcd3b8")
		mat_paper.roughness = 0.86
		mat_paper.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		_procedural_mats.append(mat_paper)
		_apply_cad_material_slots(b_inst, {
			"dark_steel": _mat_dark_steel,
			"cast_iron": _mat_cast_iron,
			"olive_enamel": _mat_olive_door,
			"brass": _mat_brass,
			"stainless": _mat_stainless,
			"blueprint": _mat_blueprint,
			"paper_white": mat_paper,
			"alarm_red": _mat_alarm_red,
			"hazard_yellow": _mat_hazard_yellow,
			"wood_bench": _mat_wood_bench,
		})
	_add_plaque_with_text(board, "BoardTitlePlaque", Vector3(0.0, 0.48, 0.025), Vector3.ZERO, 0.72, 0.12, "ГРАФИК ППР  •  СЕКТОР 84", "НОЧНАЯ СМЕНА", Color("#ffb000"), false)

	# 4. First-Aid Box (АПТЕЧКА) on West Wall (X = -2.368, Z = 55.65)
	var fa: Node3D = Node3D.new()
	fa.name = "WorkshopFirstAidBox"
	fa.position = Vector3(LEG1_X_MIN + 0.032, 1.28, 55.65)
	props.add_child(fa)
	var cad_glass_mat: StandardMaterial3D = _make_clearcoat_glass_mat(Color(0.74, 0.84, 0.80, 0.24))
	var fa_scene: PackedScene = load(PATH_FIRST_AID_GLB) as PackedScene
	if fa_scene != null:
		var fa_inst: Node3D = fa_scene.instantiate() as Node3D
		fa_inst.name = "WorkshopFirstAidGLB"
		fa_inst.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		fa.add_child(fa_inst)
		_apply_cad_material_slots(fa_inst, {
			"enamel_cream": _mat_aid_cabinet,
			"alarm_red": _mat_alarm_red,
			"chrome": _mat_stainless,
			"cast_iron": _mat_door_frame,
			"glass_window": cad_glass_mat,
			"interior_dark": _mat_bakelite,
		})

	# 5. Workshop Breaker Panel (ЩО-4) on East Stub Wall (X = +2.368, Z = 51.65)
	var bp: Node3D = Node3D.new()
	bp.name = "WorkshopBreakerPanel"
	bp.position = Vector3(LEG1_X_MAX - 0.032, 1.44, 51.65)
	props.add_child(bp)
	var cad_jgrn: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#1e9c44"), Color("#24cc55"), 1.15, 1.0)
	var cad_jamb: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#b87c14"), Color("#ffb000"), 1.10, 1.0)
	var breaker_scene: PackedScene = load(PATH_BREAKER_SHO4_GLB) as PackedScene
	if breaker_scene != null:
		var bp_inst: Node3D = breaker_scene.instantiate() as Node3D
		bp_inst.name = "WorkshopBreakerShO4GLB"
		bp_inst.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		bp.add_child(bp_inst)
		_apply_cad_material_slots(bp_inst, {
			"enamel_cabinet": _mat_olive_door,
			"cast_iron": _mat_door_frame,
			"chrome_bezel": _mat_stainless,
			"brass": _mat_brass,
			"bakelite": _mat_bakelite,
			"hazard_yellow": _mat_hazard_yellow,
			"meter_dial": _mat_blueprint,
			"glass_window": cad_glass_mat,
			"jewel_green": cad_jgrn,
			"jewel_amber": cad_jamb,
		})
	_add_plaque_with_text(props, "WorkshopBreakerPlaque", Vector3(LEG1_X_MAX - 0.004, 2.04, 51.65), Vector3(0.0, -90.0, 0.0), 0.44, 0.11, "ЩО-4  •  МАСТЕРСКАЯ", "ОСВЕЩЕНИЕ  220 В", Color("#ffb000"), false)
	_add_box_proxy("WorkshopBreakerProxy", Vector3(0.32, 0.88, 0.66), Vector3(LEG1_X_MAX - 0.16, 1.44, 51.65))


func _disable_shadows_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_disable_shadows_recursive(ch)


func _spawn_lsp_fixture(parent: Node3D, node_name: String, pos: Vector3, yaw_deg: float, light_hex: String, spot_energy: float, bounce_energy: float) -> void:
	var unit: Node3D = Node3D.new()
	unit.name = node_name
	unit.position = pos
	unit.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	parent.add_child(unit)

	var tube_mat: StandardMaterial3D = StandardMaterial3D.new()
	tube_mat.albedo_color = Color("#d8e4dc")
	tube_mat.roughness = 0.28
	tube_mat.emission_enabled = true
	tube_mat.emission = Color(light_hex)
	tube_mat.emission_energy_multiplier = 1.40
	_procedural_mats.append(tube_mat)

	var lsp_scene: PackedScene = load(PATH_LSP_LAMP_GLB) as PackedScene
	if lsp_scene != null:
		var lsp_inst: Node3D = lsp_scene.instantiate() as Node3D
		lsp_inst.name = "SovietLSP2x40GLB"
		unit.add_child(lsp_inst)
		_apply_cad_material_slots(lsp_inst, {
			"cast_iron": _mat_cast_iron,
			"enamel_olive": _mat_olive_door,
			"forged_steel": _mat_door_frame,
			"brass": _mat_brass,
			"bakelite": _mat_bakelite,
			"porcelain_white": _mat_porcelain,
			"fluorescent_tube": tube_mat,
		})
		_disable_shadows_recursive(lsp_inst)

	var comp_energy: float = spot_energy * 1.15
	var louver_gobo: Texture2D = Sector84Volumetrics.load_louver_fluorescent_gobo()
	var spot: SpotLight3D = SpotLight3D.new()
	spot.name = "CeilingSpot"
	spot.position = Vector3(0.0, -0.10, 0.0)
	spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	spot.light_color = Color(light_hex)
	spot.light_energy = comp_energy
	spot.spot_range = 10.5
	spot.spot_angle = 82.0
	spot.spot_attenuation = 1.45
	spot.light_specular = 1.10
	spot.light_volumetric_fog_energy = 0.70
	if louver_gobo != null:
		spot.light_projector = louver_gobo
	spot.shadow_enabled = false
	_apply_light_distance_fade(spot, 28.0, 8.0)
	unit.add_child(spot)

	var bounce: OmniLight3D = OmniLight3D.new()
	bounce.name = "CeilingFill"
	bounce.position = Vector3(0.0, -0.55, 0.0)
	bounce.light_color = Color(light_hex)
	bounce.light_energy = bounce_energy
	bounce.omni_range = 6.8
	bounce.omni_attenuation = 1.55
	bounce.shadow_enabled = false
	bounce.light_volumetric_fog_energy = 0.0
	_apply_light_distance_fade(bounce, 26.0, 8.0)
	unit.add_child(bounce)

	_facility_lights.append({"light": spot, "base": comp_energy, "mat": tube_mat, "base_em": 1.40})
	_facility_lights.append({"light": bounce, "base": bounce_energy})


func _build_lighting_fixtures() -> void:
	var lights_root: Node3D = Node3D.new()
	lights_root.name = "WorkshopLighting"
	add_child(lights_root)

	# 1. Warm Tungsten Workbench SpotLight3D (aimed cleanly down from lampshade onto benchtop & vise!)
	var desk_ies_gobo: Texture2D = Sector84Volumetrics.load_desk_lamp_ies_gobo()
	var wb_spot: SpotLight3D = SpotLight3D.new()
	wb_spot.name = "WorkbenchTungstenSpot"
	wb_spot.look_at_from_position(Vector3(-0.87, 1.41, 56.83), Vector3(0.05, 0.88, 56.66), Vector3.UP)
	wb_spot.light_color = Color("#ff9e3b")
	wb_spot.light_energy = 20.0
	wb_spot.spot_range = 3.8
	wb_spot.spot_angle = 62.0
	wb_spot.spot_attenuation = 1.55
	wb_spot.light_specular = 1.25
	wb_spot.light_volumetric_fog_energy = 0.85
	if desk_ies_gobo != null:
		wb_spot.light_projector = desk_ies_gobo
	wb_spot.shadow_enabled = true
	wb_spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	wb_spot.shadow_bias = 0.04
	wb_spot.light_size = 0.09
	wb_spot.shadow_blur = 1.45
	_apply_light_distance_fade(wb_spot, 30.0, 8.0, 26.0)
	lights_root.add_child(wb_spot)

	var wb_bounce: OmniLight3D = OmniLight3D.new()
	wb_bounce.name = "WorkbenchWarmBounce"
	wb_bounce.position = Vector3(-0.10, 1.58, 56.05)
	wb_bounce.light_color = Color("#f0a458")
	wb_bounce.light_energy = 1.85
	wb_bounce.omni_range = 6.2
	wb_bounce.omni_attenuation = 1.55
	wb_bounce.shadow_enabled = false
	wb_bounce.light_volumetric_fog_energy = 0.0
	_apply_light_distance_fade(wb_bounce, 28.0, 8.0)
	lights_root.add_child(wb_bounce)

	_facility_lights.append({"light": wb_spot, "base": 20.0, "mat": _mat_warm_bulb, "base_em": 1.65})
	_facility_lights.append({"light": wb_bounce, "base": 1.85})

	# 2. Dedicated Warm Task SpotLight3D illuminating the ПК-6 Porcelain Fuse Storage Rack
	var rack_spot: SpotLight3D = SpotLight3D.new()
	rack_spot.name = "FuseRackTaskSpot"
	rack_spot.look_at_from_position(Vector3(5.10, 2.48, 54.65), Vector3(5.10, 1.22, 53.20), Vector3.UP)
	rack_spot.light_color = Color("#ffb65c")
	rack_spot.light_energy = 16.2
	rack_spot.spot_range = 5.2
	rack_spot.spot_angle = 64.0
	rack_spot.spot_attenuation = 1.45
	rack_spot.light_specular = 1.15
	rack_spot.light_volumetric_fog_energy = 0.75
	if desk_ies_gobo != null:
		rack_spot.light_projector = desk_ies_gobo
	rack_spot.shadow_enabled = true
	rack_spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	rack_spot.shadow_bias = 0.03
	rack_spot.light_size = 0.14
	rack_spot.shadow_blur = 1.40
	_apply_light_distance_fade(rack_spot, 28.0, 8.0, 24.0)
	lights_root.add_child(rack_spot)
	_facility_lights.append({"light": rack_spot, "base": 16.2})

	# 2B. Warm Industrial Storage Fill Spot covering East L-Wing Valve Shelving, Oil Drum Pallet & OP-5 Rack
	var storage_spot: SpotLight3D = SpotLight3D.new()
	storage_spot.name = "StorageWingTaskSpot"
	storage_spot.look_at_from_position(Vector3(5.25, 2.85, 54.45), Vector3(5.85, 1.00, 56.45), Vector3.UP)
	storage_spot.light_color = Color("#f0b878")
	storage_spot.light_energy = 20.0
	storage_spot.spot_range = 7.5
	storage_spot.spot_angle = 78.0
	storage_spot.spot_attenuation = 1.35
	storage_spot.light_specular = 1.05
	storage_spot.light_volumetric_fog_energy = 0.25
	storage_spot.shadow_enabled = false
	_apply_light_distance_fade(storage_spot, 28.0, 8.0)
	lights_root.add_child(storage_spot)
	_facility_lights.append({"light": storage_spot, "base": 20.0})

	# 3. Cool Industrial Caged Ceiling Fluorescents (Leg 1 Entry clear of HVAC branch + Leg 2 East Storage Alcove centered between beams)
	_spawn_lsp_fixture(lights_root, "WorkshopLSP_Leg1", Vector3(0.75, ROOM_H - 0.16, 53.40), 90.0, "#a8c8b6", 24.0, 1.55)
	_spawn_lsp_fixture(lights_root, "WorkshopLSP_Leg2", Vector3(4.85, ROOM_H - 0.16, 55.15), 90.0, "#8eb2c4", 26.0, 1.75)

	# 4. Crimson Caged Emergency Bulkhead Lamp inside above ГЕРМОДВЕРЬ • ЮГ-84 (stays active in blackouts!)
	var em_root: Node3D = Node3D.new()
	em_root.name = "WorkshopEmergencyDoorBeacon"
	em_root.position = Vector3(0.0, 3.05, Z_ENTRY + 0.02)
	lights_root.add_child(em_root)
	var em_globe: StandardMaterial3D = _make_clearcoat_glass_mat(Color("#c41c18"), Color("#ff2a2a"), 1.65, 0.92)
	var lamp_scene: PackedScene = load(PATH_CAGE_LAMP_GLB) as PackedScene
	if lamp_scene != null:
		var lamp_inst: Node3D = lamp_scene.instantiate() as Node3D
		lamp_inst.name = "EmergencyCageLampGLB"
		em_root.add_child(lamp_inst)
		_apply_cad_material_slots(lamp_inst, {
			"cast_iron": _mat_door_frame,
			"brass": _mat_brass,
			"glass_globe": em_globe,
		})
	var em_light: OmniLight3D = OmniLight3D.new()
	em_light.name = "WorkshopEmergencyRedLight"
	em_light.position = Vector3(0.0, -0.08, 0.30)
	em_light.light_color = Sector84Types.COLOR_ALARM_RED
	em_light.light_energy = 2.45
	em_light.omni_range = 6.5
	em_light.omni_attenuation = 1.75
	em_light.shadow_enabled = false
	em_light.light_volumetric_fog_energy = 0.75
	_apply_light_distance_fade(em_light, 28.0, 8.0)
	em_root.add_child(em_light)


func _build_workshop_decals() -> void:
	var decals_root: Node3D = Node3D.new()
	decals_root.name = "WorkshopDecals"
	add_child(decals_root)

	var grime_alb: ImageTexture = _make_blob_decal_texture(Color("#0c0e0c"), 0.58)
	var damp_alb: ImageTexture = _make_blob_decal_texture(Color("#121819"), 0.48)
	var rust_alb: ImageTexture = _make_streak_decal_texture(Color("#431d0f"), 0.90)

	# Oil seepage & boot traffic patches anchored to doorway, oil drums, workbench & L-wing turn
	_spawn_decal(decals_root, "ThresholdGrime_WorkshopIn", Vector3(0.0, 0.02, Z_ENTRY + 0.55), Vector3(1.30, 0.14, 0.85), Vector3.ZERO, grime_alb, 0.62)
	_spawn_decal(decals_root, "OilSeep_Drums", Vector3(6.85, 0.02, 54.45), Vector3(1.25, 0.14, 1.85), Vector3(0.0, 18.0, 0.0), grime_alb, 0.72)
	_spawn_decal(decals_root, "TrafficWear_Workbench", Vector3(-0.10, 0.02, 55.30), Vector3(1.60, 0.14, 0.90), Vector3.ZERO, damp_alb, 0.50)
	_spawn_decal(decals_root, "TrafficWear_FuseRack", Vector3(5.10, 0.02, 53.85), Vector3(1.80, 0.14, 0.85), Vector3.ZERO, damp_alb, 0.48)
	_spawn_decal(decals_root, "RustStreak_WestWall", Vector3(LEG1_X_MIN + 0.025, 2.20, 52.80), Vector3(0.54, 0.28, 1.55), Vector3(90.0, 90.0, 0.0), rust_alb, 0.88)
	_spawn_decal(decals_root, "RustStreak_EastWall", Vector3(LEG2_X_MAX - 0.025, 2.20, 54.45), Vector3(0.54, 0.28, 1.55), Vector3(90.0, -90.0, 0.0), rust_alb, 0.88)


func _spawn_decal(
	parent: Node3D,
	d_name: String,
	pos: Vector3,
	sz: Vector3,
	rot_deg: Vector3,
	tex: Texture2D,
	mix_val: float
) -> void:
	var d: Decal = Decal.new()
	d.name = d_name
	d.position = pos
	d.size = sz
	d.rotation_degrees = rot_deg
	d.texture_albedo = tex
	d.albedo_mix = mix_val
	d.normal_fade = 0.45
	d.distance_fade_enabled = true
	d.distance_fade_begin = 26.0
	d.distance_fade_length = 8.0
	parent.add_child(d)
	_all_decals.append(d)
	_decal_count += 1


func _flush_batched_hex_bolts() -> void:
	for entry: Array in [
		["WorkshopIronBoltsMM", _bolt_xf, _mat_cast_iron],
		["WorkshopBrassBoltsMM", _brass_bolt_xf, _mat_brass],
	]:
		var xfs: Array[Transform3D] = entry[1] as Array[Transform3D]
		if xfs.is_empty():
			continue
		var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
		mmi.name = str(entry[0])
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var cm: CylinderMesh = CylinderMesh.new()
		cm.top_radius = 0.015
		cm.bottom_radius = 0.015
		cm.height = 0.022
		cm.radial_segments = 6
		mm.mesh = cm
		mm.instance_count = xfs.size()
		for i: int in range(xfs.size()):
			mm.set_instance_transform(i, xfs[i])
		mmi.multimesh = mm
		mmi.material_override = entry[2] as Material
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)
		_bolt_count += xfs.size()


func _apply_cad_material_slots(root_node: Node, slot_map: Dictionary) -> void:
	for ch: Node in root_node.get_children():
		if ch is MeshInstance3D:
			var mi: MeshInstance3D = ch as MeshInstance3D
			if mi.mesh != null:
				for si: int in range(mi.mesh.get_surface_count()):
					var surf_mat: Material = mi.mesh.surface_get_material(si)
					if surf_mat != null and slot_map.has(surf_mat.resource_name):
						mi.set_surface_override_material(si, slot_map[surf_mat.resource_name] as Material)
		_apply_cad_material_slots(ch, slot_map)


func _make_blueprint_texture() -> ImageTexture:
	var w: int = 512
	var h: int = 384
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var bg: Color = Color("#1b3552")
	var line_col: Color = Color("#c8def2")
	var grid_col: Color = Color("#27496d")
	img.fill(bg)
	for y: int in range(h):
		for x: int in range(w):
			if x < 12 or x >= w - 12 or y < 12 or y >= h - 12:
				img.set_pixel(x, y, line_col)
			elif (x % 32 == 0) or (y % 32 == 0):
				img.set_pixel(x, y, grid_col)
	# Schematic circle & blocks
	var cx: float = 210.0
	var cy: float = 192.0
	for a_i: int in range(180):
		var ang: float = TAU * float(a_i) / 180.0
		var px: int = int(round(cx + cos(ang) * 96.0))
		var py: int = int(round(cy + sin(ang) * 96.0))
		if px >= 16 and px < w - 16 and py >= 16 and py < h - 16:
			img.set_pixel(px, py, line_col)
			img.set_pixel(px + 1, py, line_col)
	for x: int in range(330, 476):
		for y: int in range(60, 140):
			if x == 330 or x == 475 or y == 60 or y == 139 or y == 100:
				img.set_pixel(x, y, line_col)
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _make_pegboard_texture() -> ImageTexture:
	var w: int = 256
	var h: int = 128
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var base: Color = Color("#29342d")
	var hole: Color = Color("#0c100e")
	img.fill(base)
	for y: int in range(8, h - 4, 12):
		for x: int in range(8, w - 4, 12):
			for oy: int in range(-1, 2):
				for ox: int in range(-1, 2):
					img.set_pixel(x + ox, y + oy, hole)
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _make_blob_decal_texture(tint: Color, max_alpha: float) -> ImageTexture:
	var sz: int = 192
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y: int in range(sz):
		var dy: float = (float(y) / float(sz - 1)) * 2.0 - 1.0
		for x: int in range(sz):
			var dx: float = (float(x) / float(sz - 1)) * 2.0 - 1.0
			var r: float = sqrt(dx * dx + dy * dy)
			var ang: float = atan2(dy, dx)
			var lobe: float = 0.5 + 0.5 * sin(ang * 3.0 + 1.2) * cos(ang * 5.0 - 0.7)
			var grit: float = 0.5 + 0.5 * sin(dx * 42.0 - dy * 36.0)
			var base_mask: float = 1.0 - smoothstep(0.22, 0.90, r - (lobe * 0.16 + grit * 0.08))
			var a: float = clampf(base_mask * (0.65 + 0.35 * grit) * max_alpha, 0.0, max_alpha)
			img.set_pixel(x, y, Color(tint.r, tint.g, tint.b, a))
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _make_streak_decal_texture(tint: Color, max_alpha: float) -> ImageTexture:
	var w: int = 128
	var h: int = 256
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var ux: float = float(x) / float(w - 1)
			var cx: float = absf(ux - 0.5) * 2.0
			var riv: float = 0.5 + 0.5 * sin(ux * 18.0 + sin(vy * 7.0) * 1.6)
			var hmask: float = 1.0 - smoothstep(0.20 * (1.0 - vy * 0.58), 0.70 * (1.0 - vy * 0.40), cx)
			var vmask: float = smoothstep(0.0, 0.10, vy) * (1.0 - smoothstep(0.35, 0.98, vy))
			var a: float = clampf(hmask * vmask * (0.62 + 0.38 * riv) * max_alpha, 0.0, max_alpha)
			img.set_pixel(x, y, Color(tint.r, tint.g, tint.b, a))
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex
