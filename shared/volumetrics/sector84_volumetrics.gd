@tool
class_name Sector84Volumetrics
extends RefCounted

## Shared Forward+ Volumetric Fog, Window-Mullion Gobo & Steam Asset Helper for Sector 84.
## Centralizes paths, visual layer masks (keeping particles out of shadow-caster passes while
## preserving full Forward+ light() illumination), and 3D-noise FogVolume ShaderMaterial builders.

const PATH_FOG_SHADER: String = "res://shared/volumetrics/sector84_volumetric_fog.gdshader"
const PATH_FOG_NOISE_3D: String = "res://shared/volumetrics/fog_noise_3d_64.png"
const PATH_CLERESTORY_GOBO: String = "res://shared/volumetrics/soviet_clerestory_mullion_gobo_128.png"
const PATH_STEAM_BILLOW_TEX: String = "res://shared/volumetrics/steam_billow_erosion_256.png"
const PATH_LOUVER_GOBO: String = "res://shared/volumetrics/soviet_louver_fluorescent_gobo_256.png"
const PATH_HIGHBAY_GOBO: String = "res://shared/volumetrics/soviet_highbay_cage_gobo_256.png"
const PATH_DESK_IES_GOBO: String = "res://shared/volumetrics/soviet_desk_lamp_ies_256.png"

# Visual Layer 2 (bit 1) dedicated to steam/vapor/dust particles.
# Shadow-casting lights set shadow_caster_mask = NON_PARTICLE_SHADOW_CASTER_MASK (excludes Layer 2)
# while keeping light_cull_mask inclusive of Layer 2 so particles still receive real Forward+ light()!
const PARTICLE_VISUAL_LAYER: int = 1 << 1
const NON_PARTICLE_SHADOW_CASTER_MASK: int = 0x000FFFFD


static func load_fog_noise_3d() -> Texture3D:
	return load(PATH_FOG_NOISE_3D) as Texture3D


static func load_clerestory_gobo() -> Texture2D:
	return load(PATH_CLERESTORY_GOBO) as Texture2D


static func load_steam_billow_tex() -> Texture2D:
	return load(PATH_STEAM_BILLOW_TEX) as Texture2D


static func load_louver_fluorescent_gobo() -> Texture2D:
	return load(PATH_LOUVER_GOBO) as Texture2D


static func load_highbay_cage_gobo() -> Texture2D:
	return load(PATH_HIGHBAY_GOBO) as Texture2D


static func load_desk_lamp_ies_gobo() -> Texture2D:
	return load(PATH_DESK_IES_GOBO) as Texture2D


static func create_fog_shader_material(
	albedo: Color,
	base_density: float,
	noise_scale_a: Vector3,
	noise_scale_b: Vector3,
	drift_a: Vector3,
	drift_b: Vector3,
	edge_fade_xyz: Vector3,
	height_fade_bottom: float = 0.14,
	height_fade_top_start: float = 0.45,
	height_falloff_pow: float = 1.25,
	ellipsoid_mask: float = 0.0,
	base_fill: float = 0.28,
	noise_peak: float = 1.52,
	emission: Color = Color(0.0, 0.0, 0.0, 1.0)
) -> ShaderMaterial:
	var sh: Shader = load(PATH_FOG_SHADER) as Shader
	var noise_tex: Texture3D = load_fog_noise_3d()
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = sh
	if noise_tex != null:
		mat.set_shader_parameter("noise_tex", noise_tex)
	mat.set_shader_parameter("fog_albedo", albedo)
	mat.set_shader_parameter("fog_emission", emission)
	mat.set_shader_parameter("base_density", base_density)
	mat.set_shader_parameter("noise_scale_a", noise_scale_a)
	mat.set_shader_parameter("noise_scale_b", noise_scale_b)
	mat.set_shader_parameter("drift_a", drift_a)
	mat.set_shader_parameter("drift_b", drift_b)
	mat.set_shader_parameter("octave_blend", 0.42)
	mat.set_shader_parameter("noise_low", 0.20)
	mat.set_shader_parameter("noise_high", 0.84)
	mat.set_shader_parameter("base_fill", base_fill)
	mat.set_shader_parameter("noise_peak", noise_peak)
	mat.set_shader_parameter("edge_fade_xyz", edge_fade_xyz)
	mat.set_shader_parameter("height_fade_bottom", height_fade_bottom)
	mat.set_shader_parameter("height_fade_top_start", height_fade_top_start)
	mat.set_shader_parameter("height_falloff_pow", height_falloff_pow)
	mat.set_shader_parameter("ellipsoid_mask", ellipsoid_mask)
	return mat
