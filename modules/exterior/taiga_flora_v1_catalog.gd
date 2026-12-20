class_name TaigaFloraV1Catalog
extends RefCounted

## Reusable Sector 84 Siberian Taiga Flora v1 Catalog (Godot 4.7 Forward+ / Jolt Physics 3D).
## - Loads and caches extracted GLB Mesh surfaces ONCE per species/LOD (zero per-chunk PackedScene.instantiate()).
## - Spawns 64m x 64m spatial MultiMeshInstance3D chunks with 3-tier visibility_range + VISIBILITY_RANGE_FADE_SELF
##   (LOD0 0–165m, LOD1 120–360m, LOD2 260–1450m) and selective cast_shadow = ON on near-road LOD0 trunks only.
## - Exposes a shared analytical CylinderShape3D trunk collider factory (0 runtime trimeshes).
## - 100% static GDScript typing and zero-leak dispose() cleanup.

const CHUNK_SIZE_M: float = 64.0

# Canonical species IDs (all 10 Sector 84 Taiga Ecosystem assets, including a/b variants = 13 spawnable IDs)
const SPECIES_SPRUCE_OLDGROWTH_18M: String = "taiga_spruce_oldgrowth_18m"
const SPECIES_SPRUCE_MEDIUM_12M: String = "taiga_spruce_medium_12m"
const SPECIES_PINE_WINDSCOURED_15M: String = "taiga_pine_windscoured_15m"
const SPECIES_BIRCH_WINTER_13M: String = "taiga_birch_winter_13m"
const SPECIES_SPRUCE_SAPLING_4M: String = "taiga_spruce_sapling_4m"
const SPECIES_DEAD_SNAG_11M: String = "taiga_dead_snag_11m"
const SPECIES_FALLEN_NURSELOG_8M: String = "taiga_fallen_nurselog_8m"
const SPECIES_ROADSIDE_BRUSH_A: String = "taiga_roadside_brush_cluster_a"
const SPECIES_ROADSIDE_BRUSH_B: String = "taiga_roadside_brush_cluster_b"
const SPECIES_GRANITE_BOULDER_A: String = "taiga_granite_boulder_a"
const SPECIES_GRANITE_BOULDER_B: String = "taiga_granite_boulder_b"
const SPECIES_CUT_STUMP_A: String = "taiga_cut_stump_a"
const SPECIES_CUT_STUMP_B: String = "taiga_cut_stump_b"
const SPECIES_PROP_SNOW_BOULDER: String = "prop_taiga_snow_boulder"
const SPECIES_PROP_FALLEN_LOG: String = "prop_taiga_fallen_log"
const SPECIES_PROP_WINTER_BRUSH: String = "prop_taiga_winter_brush"
const SPECIES_PROP_SAPLING_CLUSTER: String = "prop_taiga_sapling_cluster"

const MODEL_DIR: String = "res://assets/models/taiga_flora_v1"

const ATLAS_ALBEDO_PATH: String = "res://assets/models/taiga_flora_v1/taiga_master_atlas_albedo.png"
const ATLAS_NORMAL_PATH: String = "res://assets/models/taiga_flora_v1/taiga_master_atlas_nor_gl.png"
const ATLAS_ARM_PATH: String = "res://assets/models/taiga_flora_v1/taiga_master_atlas_arm.png"

const IMP_ALBEDO_PATH: String = "res://assets/models/taiga_flora_v1/taiga_impostor_atlas_albedo.png"
const IMP_NORMAL_PATH: String = "res://assets/models/taiga_flora_v1/taiga_impostor_atlas_nor_gl.png"
const IMP_ARM_PATH: String = "res://assets/models/taiga_flora_v1/taiga_impostor_atlas_arm.png"

const PINE_BARK_DIFF_PATH: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_diff_2k.png"
const PINE_BARK_NRM_PATH: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_nor_gl_2k.png"
const PINE_BARK_ARM_PATH: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_arm_2k.png"

const BIRCH_BARK_DIFF_PATH: String = "res://assets/materials/polyhaven/japanese_sycamore/japanese_sycamore_diff_2k.png"
const BIRCH_BARK_NRM_PATH: String = "res://assets/materials/polyhaven/japanese_sycamore/japanese_sycamore_nor_gl_2k.png"
const BIRCH_BARK_ARM_PATH: String = "res://assets/materials/polyhaven/japanese_sycamore/japanese_sycamore_arm_2k.png"

const GRANITE_DIFF_PATH: String = "res://assets/materials/polyhaven/tiger_rock/tiger_rock_diff_2k.png"
const GRANITE_NRM_PATH: String = "res://assets/materials/polyhaven/tiger_rock/tiger_rock_nor_gl_2k.png"
const GRANITE_ARM_PATH: String = "res://assets/materials/polyhaven/tiger_rock/tiger_rock_arm_2k.png"

const SNOW_DIFF_PATH: String = "res://assets/materials/polyhaven/snow_02/snow_02_diff_2k.png"
const SNOW_NRM_PATH: String = "res://assets/materials/polyhaven/snow_02/snow_02_nor_gl_2k.png"
const SNOW_ARM_PATH: String = "res://assets/materials/polyhaven/snow_02/snow_02_arm_2k.png"

const SHADER_FOLIAGE_PATH: String = "res://modules/exterior/shaders/taiga_wind_foliage.gdshader"
const SHADER_BARK_PATH: String = "res://modules/exterior/shaders/taiga_bark_height.gdshader"
const SHADER_IMPOSTOR_PATH: String = "res://modules/exterior/shaders/taiga_impostor.gdshader"


class CachedLODPack:
	extends RefCounted
	var bark_mesh: ArrayMesh = null
	var bark_mat: ShaderMaterial = null
	var foliage_mesh: ArrayMesh = null
	var foliage_mat: ShaderMaterial = null
	var combined_mesh: ArrayMesh = null
	var impostor_mesh: ArrayMesh = null
	var impostor_mat: ShaderMaterial = null
	var tri_count: int = 0


var _materials: Dictionary = {}
var _lod_cache: Dictionary = {}
var _trunk_shapes: Dictionary = {}
var _boulder_shapes: Dictionary = {}
var _nurselog_shape: BoxShape3D = null
var _snow_amount: float = 0.65
var _initialized: bool = false


static func get_all_species_ids() -> PackedStringArray:
	return PackedStringArray([
		SPECIES_SPRUCE_OLDGROWTH_18M,
		SPECIES_SPRUCE_MEDIUM_12M,
		SPECIES_PINE_WINDSCOURED_15M,
		SPECIES_BIRCH_WINTER_13M,
		SPECIES_SPRUCE_SAPLING_4M,
		SPECIES_DEAD_SNAG_11M,
		SPECIES_FALLEN_NURSELOG_8M,
		SPECIES_ROADSIDE_BRUSH_A,
		SPECIES_ROADSIDE_BRUSH_B,
		SPECIES_GRANITE_BOULDER_A,
		SPECIES_GRANITE_BOULDER_B,
		SPECIES_CUT_STUMP_A,
		SPECIES_CUT_STUMP_B,
		SPECIES_PROP_SNOW_BOULDER,
		SPECIES_PROP_FALLEN_LOG,
		SPECIES_PROP_WINTER_BRUSH,
		SPECIES_PROP_SAPLING_CLUSTER,
	])


static func get_impostor_species_ids() -> PackedStringArray:
	return PackedStringArray([
		SPECIES_SPRUCE_OLDGROWTH_18M,
		SPECIES_SPRUCE_MEDIUM_12M,
		SPECIES_PINE_WINDSCOURED_15M,
		SPECIES_BIRCH_WINTER_13M,
		SPECIES_DEAD_SNAG_11M,
	])


static func get_species_spec(species_id: String) -> Dictionary:
	match species_id:
		SPECIES_SPRUCE_OLDGROWTH_18M:
			return {"has_lod1": true, "has_lod2": true, "bark_key": "bark_pine", "trunk_radius": 0.30, "trunk_height": 14.0, "lod0_end": 112.0, "lod1_end": 270.0, "lod2_end": 1450.0}
		SPECIES_SPRUCE_MEDIUM_12M:
			return {"has_lod1": true, "has_lod2": true, "bark_key": "bark_pine", "trunk_radius": 0.21, "trunk_height": 10.0, "lod0_end": 106.0, "lod1_end": 255.0, "lod2_end": 1450.0}
		SPECIES_PINE_WINDSCOURED_15M:
			return {"has_lod1": true, "has_lod2": true, "bark_key": "bark_scots_pine", "trunk_radius": 0.25, "trunk_height": 12.0, "lod0_end": 110.0, "lod1_end": 265.0, "lod2_end": 1450.0}
		SPECIES_BIRCH_WINTER_13M:
			return {"has_lod1": true, "has_lod2": true, "bark_key": "bark_birch", "trunk_radius": 0.17, "trunk_height": 10.5, "lod0_end": 108.0, "lod1_end": 255.0, "lod2_end": 1450.0}
		SPECIES_SPRUCE_SAPLING_4M:
			return {"has_lod1": true, "has_lod2": false, "bark_key": "bark_pine", "trunk_radius": 0.10, "trunk_height": 3.4, "lod0_end": 80.0, "lod1_end": 180.0, "lod2_end": 0.0}
		SPECIES_DEAD_SNAG_11M:
			return {"has_lod1": true, "has_lod2": true, "bark_key": "bark_deadwood", "trunk_radius": 0.22, "trunk_height": 9.5, "lod0_end": 106.0, "lod1_end": 250.0, "lod2_end": 1450.0}
		SPECIES_FALLEN_NURSELOG_8M:
			return {"has_lod1": false, "has_lod2": false, "bark_key": "bark_log", "trunk_radius": 0.0, "trunk_height": 0.0, "lod0_end": 175.0, "lod1_end": 0.0, "lod2_end": 0.0}
		SPECIES_ROADSIDE_BRUSH_A, SPECIES_ROADSIDE_BRUSH_B:
			return {"has_lod1": false, "has_lod2": false, "bark_key": "bark_deadwood", "trunk_radius": 0.0, "trunk_height": 0.0, "lod0_end": 95.0, "lod1_end": 0.0, "lod2_end": 0.0}
		SPECIES_GRANITE_BOULDER_A, SPECIES_GRANITE_BOULDER_B:
			return {"has_lod1": false, "has_lod2": false, "bark_key": "rock_granite", "trunk_radius": 0.0, "trunk_height": 0.0, "lod0_end": 290.0, "lod1_end": 0.0, "lod2_end": 0.0}
		SPECIES_CUT_STUMP_A, SPECIES_CUT_STUMP_B:
			return {"has_lod1": false, "has_lod2": false, "bark_key": "bark_stump", "trunk_radius": 0.36, "trunk_height": 0.95, "lod0_end": 165.0, "lod1_end": 0.0, "lod2_end": 0.0}
		SPECIES_PROP_SNOW_BOULDER:
			return {"has_lod1": false, "has_lod2": false, "direct_glb": true, "bark_key": "rock_granite", "trunk_radius": 0.0, "trunk_height": 0.0, "lod0_end": 78.0, "lod1_end": 0.0, "lod2_end": 0.0}
		SPECIES_PROP_FALLEN_LOG:
			return {"has_lod1": false, "has_lod2": false, "direct_glb": true, "bark_key": "bark_log", "trunk_radius": 0.0, "trunk_height": 0.0, "lod0_end": 78.0, "lod1_end": 0.0, "lod2_end": 0.0}
		SPECIES_PROP_WINTER_BRUSH:
			return {"has_lod1": false, "has_lod2": false, "direct_glb": true, "bark_key": "bark_twig", "foliage_key": "foliage_brush", "trunk_radius": 0.0, "trunk_height": 0.0, "lod0_end": 78.0, "lod1_end": 0.0, "lod2_end": 0.0}
		SPECIES_PROP_SAPLING_CLUSTER:
			return {"has_lod1": false, "has_lod2": false, "direct_glb": true, "bark_key": "bark_pine", "foliage_key": "foliage", "trunk_radius": 0.0, "trunk_height": 0.0, "lod0_end": 78.0, "lod1_end": 0.0, "lod2_end": 0.0}
	return {"has_lod1": false, "has_lod2": false, "bark_key": "bark_pine", "trunk_radius": 0.20, "trunk_height": 8.0, "lod0_end": 180.0, "lod1_end": 0.0, "lod2_end": 0.0}


func ensure_initialized() -> void:
	if _initialized:
		return
	_build_shared_materials()
	_initialized = true


func dispose() -> void:
	for k: Variant in _materials.keys():
		var mat: ShaderMaterial = _materials[k] as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("albedo_tex", null)
			mat.set_shader_parameter("normal_tex", null)
			mat.set_shader_parameter("arm_tex", null)
	_lod_cache.clear()
	_materials.clear()
	_trunk_shapes.clear()
	_boulder_shapes.clear()
	_nurselog_shape = null
	_initialized = false


func _build_shared_materials() -> void:
	var fol_sh: Shader = load(SHADER_FOLIAGE_PATH) as Shader
	var bark_sh: Shader = load(SHADER_BARK_PATH) as Shader
	var imp_sh: Shader = load(SHADER_IMPOSTOR_PATH) as Shader

	var pine_diff: Texture2D = load(PINE_BARK_DIFF_PATH) as Texture2D
	var pine_nrm: Texture2D = load(PINE_BARK_NRM_PATH) as Texture2D
	var pine_arm: Texture2D = load(PINE_BARK_ARM_PATH) as Texture2D

	var birch_diff: Texture2D = load(BIRCH_BARK_DIFF_PATH) as Texture2D
	var birch_nrm: Texture2D = load(BIRCH_BARK_NRM_PATH) as Texture2D
	var birch_arm: Texture2D = load(BIRCH_BARK_ARM_PATH) as Texture2D

	var rock_diff: Texture2D = load(GRANITE_DIFF_PATH) as Texture2D
	var rock_nrm: Texture2D = load(GRANITE_NRM_PATH) as Texture2D
	var rock_arm: Texture2D = load(GRANITE_ARM_PATH) as Texture2D

	# 1. Shared foliage material (all species share single 2048x2048 Master Botanical Atlas)
	var m_fol: ShaderMaterial = ShaderMaterial.new()
	m_fol.shader = fol_sh
	m_fol.set_shader_parameter("albedo_tex", load(ATLAS_ALBEDO_PATH) as Texture2D)
	m_fol.set_shader_parameter("normal_tex", load(ATLAS_NORMAL_PATH) as Texture2D)
	m_fol.set_shader_parameter("arm_tex", load(ATLAS_ARM_PATH) as Texture2D)
	m_fol.set_shader_parameter("alpha_scissor", 0.42)
	m_fol.set_shader_parameter("distance_alpha_compensation", 0.16)
	m_fol.set_shader_parameter("wind_dir", Vector2(-0.93, 0.37).normalized())
	m_fol.set_shader_parameter("wind_gust_strength", 1.0)
	m_fol.set_shader_parameter("gust_travel_speed", 0.52)
	m_fol.set_shader_parameter("wind_speed", 1.15)
	m_fol.set_shader_parameter("trunk_sway_amp", 0.58)
	m_fol.set_shader_parameter("branch_flutter_amp", 0.20)
	m_fol.set_shader_parameter("backlight_strength", 0.78)
	m_fol.set_shader_parameter("frost_sparkle", 0.14)
	m_fol.set_shader_parameter("snow_amount", _snow_amount)
	_materials["foliage"] = m_fol

	# 1b. Frosted winter brush / dead rust-brown sedge foliage synced to exact same wind phase with higher frequency/stiffness
	var m_fol_br: ShaderMaterial = m_fol.duplicate() as ShaderMaterial
	m_fol_br.set_shader_parameter("foliage_tint", Color(1.12, 0.92, 0.76, 1.0))
	m_fol_br.set_shader_parameter("wind_speed", 1.15 * 1.45)
	m_fol_br.set_shader_parameter("trunk_sway_amp", 0.24)
	m_fol_br.set_shader_parameter("branch_flutter_amp", 0.27)
	m_fol_br.set_shader_parameter("backlight_strength", 0.62)
	m_fol_br.set_shader_parameter("frost_sparkle", 0.18)
	_materials["foliage_brush"] = m_fol_br

	# 2. Shared multi-species LOD2 impostor material (single 2048x2048 impostor atlas)
	var m_imp: ShaderMaterial = ShaderMaterial.new()
	m_imp.shader = imp_sh
	m_imp.set_shader_parameter("albedo_tex", load(IMP_ALBEDO_PATH) as Texture2D)
	m_imp.set_shader_parameter("normal_tex", load(IMP_NORMAL_PATH) as Texture2D)
	m_imp.set_shader_parameter("arm_tex", load(IMP_ARM_PATH) as Texture2D)
	m_imp.set_shader_parameter("alpha_scissor", 0.38)
	m_imp.set_shader_parameter("distance_alpha_compensation", 0.14)
	m_imp.set_shader_parameter("wind_dir", Vector2(-0.93, 0.37).normalized())
	m_imp.set_shader_parameter("wind_gust_strength", 1.0)
	m_imp.set_shader_parameter("gust_travel_speed", 0.52)
	m_imp.set_shader_parameter("wind_speed", 1.15)
	m_imp.set_shader_parameter("trunk_sway_amp", 0.58)
	m_imp.set_shader_parameter("branch_flutter_amp", 0.045)
	m_imp.set_shader_parameter("backlight_strength", 0.38)
	m_imp.set_shader_parameter("albedo_gain", 1.0)
	m_imp.set_shader_parameter("snow_amount", _snow_amount)
	_materials["impostor"] = m_imp

	# 3. Spruce / standard boreal pine bark
	var m_pine: ShaderMaterial = _make_bark_mat(bark_sh, pine_diff, pine_nrm, pine_arm)
	m_pine.set_shader_parameter("albedo_tint", Color(0.84, 0.80, 0.76, 1.0))
	m_pine.set_shader_parameter("collar_height", 1.15)
	m_pine.set_shader_parameter("collar_strength", 0.66)
	m_pine.set_shader_parameter("base_snow_collar_height", 0.74)
	m_pine.set_shader_parameter("base_snow_collar_strength", 0.96)
	_materials["bark_pine"] = m_pine

	# 4. Scots Pine bark (dark fissured lower trunk -> flaky cinnamon/reddish upper crown above 5.0m)
	var m_scots: ShaderMaterial = _make_bark_mat(bark_sh, pine_diff, pine_nrm, pine_arm)
	m_scots.set_shader_parameter("albedo_tint", Color(0.82, 0.76, 0.70, 1.0))
	m_scots.set_shader_parameter("collar_height", 1.15)
	m_scots.set_shader_parameter("collar_strength", 0.64)
	m_scots.set_shader_parameter("base_snow_collar_height", 0.74)
	m_scots.set_shader_parameter("base_snow_collar_strength", 0.96)
	m_scots.set_shader_parameter("upper_bark_start_y", 5.0)
	m_scots.set_shader_parameter("upper_bark_end_y", 9.2)
	m_scots.set_shader_parameter("upper_bark_strength", 0.78)
	m_scots.set_shader_parameter("upper_bark_tint", Color(0.56, 0.28, 0.14, 1.0))
	_materials["bark_scots_pine"] = m_scots

	# 5. Winter Silver Birch bark (Poly Haven 2K japanese_sycamore pale peeling bark + dark base collar)
	var m_birch: ShaderMaterial = _make_bark_mat(bark_sh, birch_diff, birch_nrm, birch_arm)
	m_birch.set_shader_parameter("albedo_tint", Color(1.06, 1.05, 1.02, 1.0))
	m_birch.set_shader_parameter("collar_height", 1.15)
	m_birch.set_shader_parameter("collar_strength", 0.76)
	m_birch.set_shader_parameter("collar_tint", Color(0.10, 0.095, 0.09, 1.0))
	m_birch.set_shader_parameter("base_snow_collar_height", 0.74)
	m_birch.set_shader_parameter("base_snow_collar_strength", 0.96)
	m_birch.set_shader_parameter("normal_strength", 1.10)
	_materials["bark_birch"] = m_birch

	# 6. Lightning-shattered dead snag bleached silver-grey deadwood (stiffer dry timber)
	var m_dead: ShaderMaterial = _make_bark_mat(bark_sh, pine_diff, pine_nrm, pine_arm)
	m_dead.set_shader_parameter("albedo_tint", Color(0.76, 0.76, 0.75, 1.0))
	m_dead.set_shader_parameter("deadwood_bleach", 0.76)
	m_dead.set_shader_parameter("deadwood_color", Color(0.42, 0.44, 0.47, 1.0))
	m_dead.set_shader_parameter("collar_height", 1.15)
	m_dead.set_shader_parameter("collar_strength", 0.58)
	m_dead.set_shader_parameter("base_snow_collar_height", 0.74)
	m_dead.set_shader_parameter("base_snow_collar_strength", 0.96)
	m_dead.set_shader_parameter("trunk_sway_amp", 0.32)
	m_dead.set_shader_parameter("branch_flutter_amp", 0.08)
	_materials["bark_deadwood"] = m_dead

	# 6b. Understory winter brush woody twigs (higher stiffness/frequency, exact same wind_dir/gust phase!)
	var m_twig: ShaderMaterial = _make_bark_mat(bark_sh, pine_diff, pine_nrm, pine_arm)
	m_twig.set_shader_parameter("albedo_tint", Color(0.74, 0.62, 0.54, 1.0))
	m_twig.set_shader_parameter("deadwood_bleach", 0.46)
	m_twig.set_shader_parameter("deadwood_color", Color(0.38, 0.34, 0.31, 1.0))
	m_twig.set_shader_parameter("collar_height", 0.32)
	m_twig.set_shader_parameter("collar_strength", 0.48)
	m_twig.set_shader_parameter("base_snow_collar_height", 0.24)
	m_twig.set_shader_parameter("base_snow_collar_strength", 0.78)
	m_twig.set_shader_parameter("wind_speed", 1.15 * 1.45)
	m_twig.set_shader_parameter("trunk_sway_amp", 0.24)
	m_twig.set_shader_parameter("branch_flutter_amp", 0.27)
	_materials["bark_twig"] = m_twig

	# 7. Fallen windthrow nurse log (static ground prop, zero wind sway)
	var m_log: ShaderMaterial = _make_bark_mat(bark_sh, pine_diff, pine_nrm, pine_arm)
	m_log.set_shader_parameter("albedo_tint", Color(0.76, 0.72, 0.66, 1.0))
	m_log.set_shader_parameter("deadwood_bleach", 0.24)
	m_log.set_shader_parameter("collar_height", 0.25)
	m_log.set_shader_parameter("collar_strength", 0.48)
	m_log.set_shader_parameter("base_snow_collar_height", 0.28)
	m_log.set_shader_parameter("base_snow_collar_strength", 0.72)
	m_log.set_shader_parameter("snow_slope_min", 0.45)
	m_log.set_shader_parameter("snow_slope_max", 0.80)
	m_log.set_shader_parameter("snow_low_boost", 0.45)
	m_log.set_shader_parameter("trunk_sway_amp", 0.0)
	m_log.set_shader_parameter("branch_flutter_amp", 0.0)
	_materials["bark_log"] = m_log

	# 8. Cut logging stump (Poly Haven pine_bark, generous snow cap, zero wind sway)
	var m_stump: ShaderMaterial = _make_bark_mat(bark_sh, pine_diff, pine_nrm, pine_arm)
	m_stump.set_shader_parameter("albedo_tint", Color(0.86, 0.79, 0.70, 1.0))
	m_stump.set_shader_parameter("collar_height", 0.45)
	m_stump.set_shader_parameter("collar_strength", 0.58)
	m_stump.set_shader_parameter("base_snow_collar_height", 0.36)
	m_stump.set_shader_parameter("base_snow_collar_strength", 0.78)
	m_stump.set_shader_parameter("snow_slope_min", 0.52)
	m_stump.set_shader_parameter("snow_slope_max", 0.84)
	m_stump.set_shader_parameter("snow_low_boost", 0.45)
	m_stump.set_shader_parameter("trunk_sway_amp", 0.0)
	m_stump.set_shader_parameter("branch_flutter_amp", 0.0)
	_materials["bark_stump"] = m_stump

	# 9. Sculpted Siberian granite boulder (Poly Haven 2K tiger_rock cooled toward sub-Arctic grey granite, zero wind sway)
	var m_rock: ShaderMaterial = _make_bark_mat(bark_sh, rock_diff, rock_nrm, rock_arm)
	m_rock.set_shader_parameter("albedo_tint", Color(0.62, 0.68, 0.76, 1.0))
	m_rock.set_shader_parameter("deadwood_bleach", 0.36)
	m_rock.set_shader_parameter("deadwood_color", Color(0.36, 0.40, 0.46, 1.0))
	m_rock.set_shader_parameter("normal_strength", 1.38)
	m_rock.set_shader_parameter("collar_height", 0.30)
	m_rock.set_shader_parameter("collar_strength", 0.42)
	m_rock.set_shader_parameter("collar_tint", Color(0.10, 0.115, 0.13, 1.0))
	m_rock.set_shader_parameter("base_snow_collar_height", 0.28)
	m_rock.set_shader_parameter("base_snow_collar_strength", 0.72)
	m_rock.set_shader_parameter("snow_slope_min", 0.50)
	m_rock.set_shader_parameter("snow_slope_max", 0.82)
	m_rock.set_shader_parameter("snow_low_boost", 0.42)
	m_rock.set_shader_parameter("trunk_sway_amp", 0.0)
	m_rock.set_shader_parameter("branch_flutter_amp", 0.0)
	_materials["rock_granite"] = m_rock

	# 10. Sculpted snow cap / snow drift cradle material for boulders & fallen logs (Poly Haven 2K snow_02, static)
	var snow_diff: Texture2D = load(SNOW_DIFF_PATH) as Texture2D
	var snow_nrm: Texture2D = load(SNOW_NRM_PATH) as Texture2D
	var snow_arm: Texture2D = load(SNOW_ARM_PATH) as Texture2D
	var m_snow: ShaderMaterial = _make_bark_mat(bark_sh, snow_diff, snow_nrm, snow_arm)
	m_snow.set_shader_parameter("albedo_tint", Color(0.84, 0.90, 0.96, 1.0))
	m_snow.set_shader_parameter("normal_strength", 0.78)
	m_snow.set_shader_parameter("collar_height", 0.0)
	m_snow.set_shader_parameter("collar_strength", 0.0)
	m_snow.set_shader_parameter("base_snow_collar_height", 1.2)
	m_snow.set_shader_parameter("base_snow_collar_strength", 0.95)
	m_snow.set_shader_parameter("base_ao_strength", 0.12)
	m_snow.set_shader_parameter("snow_slope_min", 0.0)
	m_snow.set_shader_parameter("snow_slope_max", 0.10)
	m_snow.set_shader_parameter("snow_low_boost", 0.50)
	m_snow.set_shader_parameter("snow_dust_color", Color(0.79, 0.85, 0.93, 1.0))
	m_snow.set_shader_parameter("trunk_sway_amp", 0.0)
	m_snow.set_shader_parameter("branch_flutter_amp", 0.0)
	_materials["snow_cap"] = m_snow


func _make_bark_mat(sh: Shader, diff: Texture2D, nrm: Texture2D, arm: Texture2D) -> ShaderMaterial:
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("albedo_tex", diff)
	m.set_shader_parameter("normal_tex", nrm)
	m.set_shader_parameter("arm_tex", arm)
	m.set_shader_parameter("snow_amount", _snow_amount)
	m.set_shader_parameter("wind_dir", Vector2(-0.93, 0.37).normalized())
	m.set_shader_parameter("wind_gust_strength", 1.0)
	m.set_shader_parameter("gust_travel_speed", 0.52)
	m.set_shader_parameter("wind_speed", 1.15)
	m.set_shader_parameter("trunk_sway_amp", 0.58)
	m.set_shader_parameter("branch_flutter_amp", 0.20)
	return m


func get_material(key: String) -> ShaderMaterial:
	ensure_initialized()
	return _materials.get(key, null) as ShaderMaterial


func set_snow_amount(amount: float) -> void:
	ensure_initialized()
	_snow_amount = clampf(amount, 0.0, 1.0)
	for key: Variant in _materials.keys():
		var mat: ShaderMaterial = _materials[key] as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("snow_amount", _snow_amount)


func set_wind_state(wind_dir: Vector2, gust_strength: float) -> void:
	ensure_initialized()
	var wd_norm: Vector2 = wind_dir.normalized() if wind_dir.length_squared() > 0.0001 else Vector2(-0.93, 0.37).normalized()
	for key: Variant in _materials.keys():
		var kstr: String = str(key)
		if kstr == "bark_log" or kstr == "bark_stump" or kstr == "rock_granite" or kstr == "snow_cap":
			continue
		var mat: ShaderMaterial = _materials[key] as ShaderMaterial
		if mat == null:
			continue
		mat.set_shader_parameter("wind_dir", wd_norm)
		var g_val: float = gust_strength * (0.55 if kstr == "bark_deadwood" else (0.90 if (kstr == "bark_twig" or kstr == "foliage_brush") else 1.0))
		mat.set_shader_parameter("wind_gust_strength", g_val)


func set_wind_params(wind_speed: float, trunk_sway_amp: float, branch_flutter_amp: float) -> void:
	ensure_initialized()
	for key: Variant in _materials.keys():
		var kstr: String = str(key)
		if kstr == "bark_log" or kstr == "bark_stump" or kstr == "rock_granite" or kstr == "snow_cap":
			continue
		var mat: ShaderMaterial = _materials[key] as ShaderMaterial
		if mat == null:
			continue
		if kstr == "bark_twig" or kstr == "foliage_brush":
			mat.set_shader_parameter("wind_speed", wind_speed * 1.45)
			mat.set_shader_parameter("trunk_sway_amp", trunk_sway_amp * 0.42)
			mat.set_shader_parameter("branch_flutter_amp", branch_flutter_amp * 1.35)
		elif kstr == "bark_deadwood":
			mat.set_shader_parameter("wind_speed", wind_speed)
			mat.set_shader_parameter("trunk_sway_amp", trunk_sway_amp * 0.55)
			mat.set_shader_parameter("branch_flutter_amp", branch_flutter_amp * 0.40)
		elif kstr == "impostor":
			mat.set_shader_parameter("wind_speed", wind_speed)
			mat.set_shader_parameter("trunk_sway_amp", trunk_sway_amp)
			mat.set_shader_parameter("branch_flutter_amp", branch_flutter_amp * 0.22)
		else:
			mat.set_shader_parameter("wind_speed", wind_speed)
			mat.set_shader_parameter("trunk_sway_amp", trunk_sway_amp)
			mat.set_shader_parameter("branch_flutter_amp", branch_flutter_amp)


func set_brush_contact_state(
	pos_amp_0: Vector4,
	dir_rad_0: Vector4,
	pos_amp_1: Vector4,
	dir_rad_1: Vector4
) -> void:
	ensure_initialized()
	for kstr: String in ["foliage", "foliage_brush", "bark_pine", "bark_deadwood", "bark_twig"]:
		var mat: ShaderMaterial = _materials.get(kstr, null) as ShaderMaterial
		if mat == null:
			continue
		mat.set_shader_parameter("brush_contact_0", pos_amp_0)
		mat.set_shader_parameter("brush_contact_dir_0", dir_rad_0)
		mat.set_shader_parameter("brush_contact_1", pos_amp_1)
		mat.set_shader_parameter("brush_contact_dir_1", dir_rad_1)


func get_lod_pack(species_id: String, lod_level: int) -> CachedLODPack:
	ensure_initialized()
	var cache_key: String = "%s_lod%d" % [species_id, lod_level]
	if _lod_cache.has(cache_key):
		return _lod_cache[cache_key] as CachedLODPack

	var spec: Dictionary = get_species_spec(species_id)
	if lod_level == 1 and not bool(spec["has_lod1"]):
		return null
	if lod_level == 2 and not bool(spec["has_lod2"]):
		return null

	var glb_path: String = ("%s/%s.glb" % [MODEL_DIR, species_id]) if bool(spec.get("direct_glb", false)) else ("%s/%s_lod%d.glb" % [MODEL_DIR, species_id, lod_level])
	var packed: PackedScene = load(glb_path) as PackedScene
	if packed == null:
		push_error("[TaigaFloraV1Catalog] Missing GLB asset: %s" % glb_path)
		return null

	var pack: CachedLODPack = CachedLODPack.new()
	var bark_mat: ShaderMaterial = _materials[str(spec["bark_key"])] as ShaderMaterial
	var fol_key: String = str(spec.get("foliage_key", "foliage"))
	var fol_mat: ShaderMaterial = _materials.get(fol_key, _materials["foliage"]) as ShaderMaterial
	var snow_mat: ShaderMaterial = _materials.get("snow_cap", bark_mat) as ShaderMaterial
	var twig_mat: ShaderMaterial = _materials.get("bark_twig", bark_mat) as ShaderMaterial
	var imp_mat: ShaderMaterial = _materials["impostor"] as ShaderMaterial

	var temp_root: Node = packed.instantiate()
	var stack: Array[Node] = [temp_root]
	var combined: ArrayMesh = ArrayMesh.new()
	var total_tris: int = 0

	while not stack.is_empty():
		var cur: Node = stack.pop_back() as Node
		for child: Node in cur.get_children():
			stack.append(child)
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			if mi.mesh == null:
				continue
			var lower_name: String = mi.name.to_lower()
			var is_imp: bool = (lod_level == 2) or lower_name.contains("impostor")
			var is_fol: bool = (not is_imp) and lower_name.contains("foliage")
			var is_snow: bool = (not is_imp) and (lower_name.contains("snowcap") or lower_name.contains("snowdrift"))
			var is_twig: bool = (not is_imp) and (not is_fol) and lower_name.contains("twig")
			var target_mat: ShaderMaterial = imp_mat if is_imp else (fol_mat if is_fol else (snow_mat if is_snow else (twig_mat if is_twig else bark_mat)))

			var extracted: ArrayMesh = ArrayMesh.new()
			for surf_i: int in range(mi.mesh.get_surface_count()):
				var arrays: Array = mi.mesh.surface_get_arrays(surf_i)
				var prim_type: Mesh.PrimitiveType = mi.mesh.surface_get_primitive_type(surf_i)
				extracted.add_surface_from_arrays(prim_type, arrays)
				extracted.surface_set_material(extracted.get_surface_count() - 1, target_mat)

				combined.add_surface_from_arrays(prim_type, arrays)
				combined.surface_set_material(combined.get_surface_count() - 1, target_mat)

				var idx_var: Variant = arrays[Mesh.ARRAY_INDEX]
				if idx_var is PackedInt32Array:
					total_tris += (idx_var as PackedInt32Array).size() / 3
				elif arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array:
					total_tris += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3

			if is_imp:
				pack.impostor_mesh = extracted
				pack.impostor_mat = imp_mat
			elif is_fol:
				pack.foliage_mesh = extracted
				pack.foliage_mat = fol_mat
			else:
				pack.bark_mesh = extracted
				pack.bark_mat = bark_mat

	# Synchronous free immediately -> zero orphan nodes!
	temp_root.free()

	pack.combined_mesh = combined
	pack.tri_count = total_tris
	_lod_cache[cache_key] = pack
	return pack


func spawn_hero_instance(species_id: String, lod_level: int, cast_shadows: bool = true) -> Node3D:
	## Spawns a single lightweight MeshInstance3D tree/prop directly from cached GLB ArrayMesh surfaces.
	var pack: CachedLODPack = get_lod_pack(species_id, lod_level)
	var holder: Node3D = Node3D.new()
	holder.name = "%s_LOD%d" % [species_id, lod_level]
	if pack == null:
		return holder

	if lod_level == 2 and pack.impostor_mesh != null:
		var mi_imp: MeshInstance3D = MeshInstance3D.new()
		mi_imp.name = "Impostor"
		mi_imp.mesh = pack.impostor_mesh
		mi_imp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(mi_imp)
	else:
		if pack.bark_mesh != null:
			var mi_b: MeshInstance3D = MeshInstance3D.new()
			mi_b.name = "Bark"
			mi_b.mesh = pack.bark_mesh
			mi_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(mi_b)
		if pack.foliage_mesh != null:
			var mi_f: MeshInstance3D = MeshInstance3D.new()
			mi_f.name = "Foliage"
			mi_f.mesh = pack.foliage_mesh
			mi_f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			holder.add_child(mi_f)
	return holder


func spawn_chunked_forest(
	parent: Node3D,
	placements: Array[Dictionary],
	near_road_trunk_shadows: bool = true,
) -> Dictionary:
	## Buckets placements into elevation-anchored spatial MultiMeshInstance3D chunks with watertight
	## 3-tier visibility_range + VISIBILITY_RANGE_FADE_SELF (zero chunk-center LOD blind spots):
	##   - LOD0 & LOD1 canopy share identical 64m chunk origins (0.0m center offset -> seamless 22m dither)
	##   - LOD0 & LOD1 saplings/ground share identical 128m chunk origins (0.0m center offset)
	##   - LOD2 impostors use 128m parent chunks (max 45.25m center offset vs 66m LOD1->LOD2 overlap -> zero gaps)
	## Each placement dict: { "species": String, "transform": Transform3D, "near_road": bool (optional) }
	ensure_initialized()

	var macro_chunk_m: float = CHUNK_SIZE_M * 2.0

	var buckets_lod0: Dictionary = {}
	var buckets_lod2: Dictionary = {}
	var y_sums_0: Dictionary = {}
	var y_cnts_0: Dictionary = {}
	var y_sums_2: Dictionary = {}
	var y_cnts_2: Dictionary = {}

	for entry: Dictionary in placements:
		var species_id: String = str(entry["species"])
		var xf: Transform3D = entry["transform"] as Transform3D
		var is_near: bool = bool(entry.get("near_road", false))
		var spec: Dictionary = get_species_spec(species_id)

		# LOD0 & LOD1 share exact same chunk grid & origin: 64m for hero canopy + saplings, 128m for ground/understory (low DC!)
		var is_canopy: bool = bool(spec["has_lod2"])
		var use_fine_chunk: bool = bool(spec["has_lod1"])
		var c0_size: float = CHUNK_SIZE_M if use_fine_chunk else macro_chunk_m
		var cx0: int = int(floor(xf.origin.x / c0_size))
		var cz0: int = int(floor(xf.origin.z / c0_size))
		var c0_prefix: String = "Chunk" if use_fine_chunk else "ChunkG"
		var c0_id: String = "%s_%d_%d" % [c0_prefix, cx0, cz0]
		y_sums_0[c0_id] = float(y_sums_0.get(c0_id, 0.0)) + xf.origin.y
		y_cnts_0[c0_id] = int(y_cnts_0.get(c0_id, 0)) + 1
		var k0: String = "%s_%d_%d_%s" % [c0_prefix, cx0, cz0, species_id]
		if not buckets_lod0.has(k0):
			buckets_lod0[k0] = {
				"cx": cx0,
				"cz": cz0,
				"chunk_size": c0_size,
				"chunk_id": c0_id,
				"species": species_id,
				"near_xforms": [] as Array[Transform3D],
				"far_xforms": [] as Array[Transform3D],
				"all_xforms": [] as Array[Transform3D],
			}
		var b0: Dictionary = buckets_lod0[k0] as Dictionary
		(b0["all_xforms"] as Array[Transform3D]).append(xf)
		# Selective real-time trunk shadow casting ON for mature canopy trees near road ONLY
		if is_near and near_road_trunk_shadows and is_canopy:
			(b0["near_xforms"] as Array[Transform3D]).append(xf)
		else:
			(b0["far_xforms"] as Array[Transform3D]).append(xf)

		# LOD2 impostor bucket (128m parent of 2x2 64m LOD1 chunks -> max 45.25m offset < 66m overlap!)
		if is_canopy:
			var cx2: int = int(floor(xf.origin.x / macro_chunk_m))
			var cz2: int = int(floor(xf.origin.z / macro_chunk_m))
			var c2_id: String = "ChunkL2_%d_%d" % [cx2, cz2]
			y_sums_2[c2_id] = float(y_sums_2.get(c2_id, 0.0)) + xf.origin.y
			y_cnts_2[c2_id] = int(y_cnts_2.get(c2_id, 0)) + 1
			var k2: String = "%d_%d_%s" % [cx2, cz2, species_id]
			if not buckets_lod2.has(k2):
				buckets_lod2[k2] = {"cx": cx2, "cz": cz2, "species": species_id, "all_xforms": [] as Array[Transform3D]}
			(buckets_lod2[k2]["all_xforms"] as Array[Transform3D]).append(xf)

	var forest_root: Node3D = Node3D.new()
	forest_root.name = "TaigaChunkedForestRoot"
	parent.add_child(forest_root)

	var chunk_nodes: Dictionary = {}
	var multimesh_count: int = 0
	var total_instances: int = 0

	# --- Spawn co-located LOD0 & LOD1 (exact same chunk_origin -> 0.0m LOD0<->LOD1 center offset!) ---
	for b_key: Variant in buckets_lod0.keys():
		var b: Dictionary = buckets_lod0[b_key] as Dictionary
		var cx: int = int(b["cx"])
		var cz: int = int(b["cz"])
		var c_sz: float = float(b["chunk_size"])
		var chunk_id: String = str(b["chunk_id"])
		var species_id: String = str(b["species"])
		var all_xforms: Array[Transform3D] = b["all_xforms"] as Array[Transform3D]
		var near_xforms: Array[Transform3D] = b["near_xforms"] as Array[Transform3D]
		var far_xforms: Array[Transform3D] = b["far_xforms"] as Array[Transform3D]
		total_instances += all_xforms.size()

		var mean_y: float = float(y_sums_0.get(chunk_id, 0.0)) / maxf(float(int(y_cnts_0.get(chunk_id, 1))), 1.0)
		var chunk_origin: Vector3 = Vector3((float(cx) + 0.5) * c_sz, mean_y, (float(cz) + 0.5) * c_sz)
		var chunk_node: Node3D = chunk_nodes.get(chunk_id, null) as Node3D
		if chunk_node == null:
			chunk_node = Node3D.new()
			chunk_node.name = chunk_id
			chunk_node.position = chunk_origin
			forest_root.add_child(chunk_node)
			chunk_nodes[chunk_id] = chunk_node

		var spec: Dictionary = get_species_spec(species_id)
		var has_lod1: bool = bool(spec["has_lod1"])
		var has_lod2: bool = bool(spec["has_lod2"])
		var lod0_end: float = float(spec["lod0_end"])

		var pack0: CachedLODPack = get_lod_pack(species_id, 0)
		if pack0 != null:
			var lod0_margin: float = 36.0 if has_lod1 else (16.0 if lod0_end <= 80.0 else 45.0)
			if not near_xforms.is_empty() and pack0.bark_mesh != null:
				_add_chunk_mm(
					chunk_node, "%s_LOD0_NearBark" % species_id, pack0.bark_mesh,
					near_xforms, chunk_origin, 0.0, 0.0, lod0_end, lod0_margin, true
				)
				multimesh_count += 1
				if not far_xforms.is_empty():
					_add_chunk_mm(
						chunk_node, "%s_LOD0_FarBark" % species_id, pack0.bark_mesh,
						far_xforms, chunk_origin, 0.0, 0.0, lod0_end, lod0_margin, false
					)
					multimesh_count += 1
				if pack0.foliage_mesh != null:
					_add_chunk_mm(
						chunk_node, "%s_LOD0_AllFol" % species_id, pack0.foliage_mesh,
						all_xforms, chunk_origin, 0.0, 0.0, lod0_end, lod0_margin, false
					)
					multimesh_count += 1
			elif pack0.combined_mesh != null:
				_add_chunk_mm(
					chunk_node, "%s_LOD0" % species_id, pack0.combined_mesh,
					all_xforms, chunk_origin, 0.0, 0.0, lod0_end, lod0_margin, false
				)
				multimesh_count += 1

		if has_lod1:
			var pack1: CachedLODPack = get_lod_pack(species_id, 1)
			if pack1 != null and pack1.combined_mesh != null:
				var lod1_end: float = float(spec["lod1_end"])
				var lod1_begin: float = maxf(0.0, lod0_end - 36.0)
				var lod1_end_margin: float = 48.0 if has_lod2 else 45.0
				_add_chunk_mm(
					chunk_node, "%s_LOD1" % species_id, pack1.combined_mesh,
					all_xforms, chunk_origin, lod1_begin, 36.0, lod1_end, lod1_end_margin, false
				)
				multimesh_count += 1

	# --- Spawn LOD2 Crossed-Card Impostors (128m macro chunks, guaranteed >= 20m overlap margin past 45.25m offset) ---
	var chunk_nodes_l2: Dictionary = {}
	for b2_key: Variant in buckets_lod2.keys():
		var b2: Dictionary = buckets_lod2[b2_key] as Dictionary
		var cx2: int = int(b2["cx"])
		var cz2: int = int(b2["cz"])
		var sp2: String = str(b2["species"])
		var xfs2: Array[Transform3D] = b2["all_xforms"] as Array[Transform3D]
		var pack2: CachedLODPack = get_lod_pack(sp2, 2)
		if pack2 == null or pack2.impostor_mesh == null:
			continue

		var c2_id: String = "ChunkL2_%d_%d" % [cx2, cz2]
		var mean_y2: float = float(y_sums_2.get(c2_id, 0.0)) / maxf(float(int(y_cnts_2.get(c2_id, 1))), 1.0)
		var orig2: Vector3 = Vector3((float(cx2) + 0.5) * macro_chunk_m, mean_y2, (float(cz2) + 0.5) * macro_chunk_m)
		var node2: Node3D = chunk_nodes_l2.get(c2_id, null) as Node3D
		if node2 == null:
			node2 = Node3D.new()
			node2.name = c2_id
			node2.position = orig2
			forest_root.add_child(node2)
			chunk_nodes_l2[c2_id] = node2

		var spec2: Dictionary = get_species_spec(sp2)
		var lod1_end2: float = float(spec2["lod1_end"])
		var lod2_end2: float = float(spec2["lod2_end"])
		var lod2_begin: float = maxf(0.0, lod1_end2 - 90.0)
		_add_chunk_mm(
			node2, "%s_LOD2" % sp2, pack2.impostor_mesh,
			xfs2, orig2, lod2_begin, 48.0, lod2_end2, 90.0, false
		)
		multimesh_count += 1

	return {
		"root": forest_root,
		"chunks": chunk_nodes.size(),
		"multimeshes": multimesh_count,
		"instances": total_instances,
	}


func _add_chunk_mm(
	parent: Node3D,
	mm_name: String,
	mesh: Mesh,
	world_xforms: Array[Transform3D],
	chunk_origin: Vector3,
	vis_begin: float,
	vis_begin_margin: float,
	vis_end: float,
	vis_end_margin: float,
	cast_shadow: bool,
) -> MultiMeshInstance3D:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = world_xforms.size()

	for i: int in range(world_xforms.size()):
		var xf: Transform3D = world_xforms[i]
		var local_xf: Transform3D = Transform3D(xf.basis, xf.origin - chunk_origin)
		mm.set_instance_transform(i, local_xf)

	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.extra_cull_margin = 2.0
	mmi.visibility_range_begin = vis_begin
	mmi.visibility_range_begin_margin = vis_begin_margin
	mmi.visibility_range_end = vis_end
	mmi.visibility_range_end_margin = vis_end_margin
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	parent.add_child(mmi)
	return mmi


func get_shared_trunk_shape(species_id: String) -> CylinderShape3D:
	## Shared analytical CylinderShape3D trunk collider factory (0 runtime trimeshes!).
	if _trunk_shapes.has(species_id):
		return _trunk_shapes[species_id] as CylinderShape3D
	var spec: Dictionary = get_species_spec(species_id)
	var radius: float = float(spec["trunk_radius"])
	var height: float = float(spec["trunk_height"])
	if radius <= 0.001 or height <= 0.001:
		return null
	var cyl: CylinderShape3D = CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	_trunk_shapes[species_id] = cyl
	return cyl


func get_shared_boulder_shape(species_id: String) -> SphereShape3D:
	if _boulder_shapes.has(species_id):
		return _boulder_shapes[species_id] as SphereShape3D
	var sph: SphereShape3D = SphereShape3D.new()
	sph.radius = 1.15 if species_id == SPECIES_GRANITE_BOULDER_A else 0.92
	_boulder_shapes[species_id] = sph
	return sph


func get_shared_nurselog_shape() -> BoxShape3D:
	if _nurselog_shape == null:
		_nurselog_shape = BoxShape3D.new()
		_nurselog_shape.size = Vector3(8.0, 0.72, 0.78)
	return _nurselog_shape


func spawn_analytical_colliders(
	parent: Node3D,
	placements: Array[Dictionary],
	collision_layer: int = 1,
	target_body: StaticBody3D = null,
) -> StaticBody3D:
	## Populates target_body (or a new StaticBody3D under parent) with cached analytical
	## CylinderShape3D / SphereShape3D / BoxShape3D shapes (0 runtime trimeshes).
	var body: StaticBody3D = target_body
	if body == null:
		body = StaticBody3D.new()
		body.name = "TaigaAnalyticalColliders"
		body.collision_layer = collision_layer
		body.collision_mask = 0
		parent.add_child(body)

	var count: int = 0
	for entry: Dictionary in placements:
		var species_id: String = str(entry["species"])
		var xf: Transform3D = entry["transform"] as Transform3D
		var scale_avg: float = (xf.basis.x.length() + xf.basis.z.length()) * 0.5

		if species_id == SPECIES_GRANITE_BOULDER_A or species_id == SPECIES_GRANITE_BOULDER_B:
			var sph: SphereShape3D = get_shared_boulder_shape(species_id)
			var cs: CollisionShape3D = CollisionShape3D.new()
			cs.shape = sph
			cs.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale_avg), xf.origin + Vector3(0.0, 0.55 * scale_avg, 0.0))
			body.add_child(cs)
			count += 1
		elif species_id == SPECIES_FALLEN_NURSELOG_8M:
			var box: BoxShape3D = get_shared_nurselog_shape()
			var cs_log: CollisionShape3D = CollisionShape3D.new()
			cs_log.shape = box
			var center_local: Vector3 = Vector3(2.9, 0.34, 0.0)
			var ortho_log: Basis = xf.basis.orthonormalized()
			var log_scale: Vector3 = Vector3(xf.basis.x.length(), xf.basis.y.length(), xf.basis.z.length())
			cs_log.transform = Transform3D(ortho_log.scaled_local(log_scale), xf * center_local)
			body.add_child(cs_log)
			count += 1
		else:
			var cyl: CylinderShape3D = get_shared_trunk_shape(species_id)
			if cyl == null:
				continue
			var cs_tr: CollisionShape3D = CollisionShape3D.new()
			cs_tr.shape = cyl
			var h_scale: float = xf.basis.y.length()
			var ortho: Basis = xf.basis.orthonormalized()
			var cyl_basis: Basis = ortho.scaled_local(Vector3(scale_avg, h_scale, scale_avg))
			cs_tr.transform = Transform3D(cyl_basis, xf.origin + ortho.y * (cyl.height * 0.5 * h_scale))
			body.add_child(cs_tr)
			count += 1

	body.set_meta("collider_count", count)
	return body


static func estimate_flora_atlas_vram_mb() -> Dictionary:
	## Measures ACTUAL GPU compressed texture VRAM (including mipmaps) directly from imported
	## CompressedTexture2D images (`Image.get_data_size()`) for the shared flora botanical & impostor atlases.
	var entries: Array[Dictionary] = [
		{"name": "taiga_master_atlas_albedo", "path": ATLAS_ALBEDO_PATH},
		{"name": "taiga_master_atlas_nor_gl", "path": ATLAS_NORMAL_PATH},
		{"name": "taiga_master_atlas_arm", "path": ATLAS_ARM_PATH},
		{"name": "taiga_impostor_atlas_albedo", "path": IMP_ALBEDO_PATH},
		{"name": "taiga_impostor_atlas_nor_gl", "path": IMP_NORMAL_PATH},
		{"name": "taiga_impostor_atlas_arm", "path": IMP_ARM_PATH},
	]
	var total_bytes: int = 0
	var breakdown: Dictionary = {}
	for e: Dictionary in entries:
		var tex: Texture2D = load(str(e["path"])) as Texture2D
		if tex == null:
			continue
		var w: int = tex.get_width()
		var h: int = tex.get_height()
		var img: Image = tex.get_image()
		var data_bytes: int = img.get_data_size() if img != null else int(float(w) * float(h) * (4.0 / 3.0))
		var fmt_id: int = int(img.get_format()) if img != null else -1
		var mb: float = float(data_bytes) / (1024.0 * 1024.0)
		breakdown[str(e["name"])] = {"w": w, "h": h, "fmt": fmt_id, "mb": snappedf(mb, 0.01)}
		total_bytes += data_bytes
	return {
		"total_flora_atlas_vram_mb": snappedf(float(total_bytes) / (1024.0 * 1024.0), 0.01),
		"breakdown": breakdown,
	}
