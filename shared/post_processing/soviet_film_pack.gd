@tool
class_name SovietFilmPostPack
extends RefCounted

## Shared 1984 Soviet Film Post-Processing Pack for Sector 84 (Godot 4.7 Forward+).
## Provides reusable constructors & constants for:
##   - AgX + 1984 Sovcolor/Svema 3D LUT (`sovcolor_84_lut.png`, deep obsidian chiaroscuro toe)
##   - Fixed-exposure `CameraAttributesPractical` (`auto_exposure_enabled = false`, RMB-zoom DoF only)
##   - `SovietFilmCompositorEffect` lookup & creation helpers

const PATH_LUT_TEX: String = "res://shared/post_processing/sovcolor_84_lut.png"
const PATH_GLOW_MAP: String = "res://shared/post_processing/visor_lens_dirt_glow_map.png"
const PATH_COMPOSITOR_TRES: String = "res://shared/post_processing/soviet_film_compositor.tres"
const PATH_CAMERA_ATTRS_TRES: String = "res://shared/post_processing/soviet_camera_attributes.tres"

# Fixed exposure (auto_exposure_enabled = false) so subterranean Sector 84 darkness is NEVER
# lifted or washed out by eye adaptation; CameraAttributesPractical drives RMB-zoom DoF only.
const EXPOSURE_SENSITIVITY_BASE: float = 100.0
const DEFAULT_ZOOM_DOF_AMOUNT: float = 0.05
const DEFAULT_ZOOM_DOF_TRANSITION: float = 2.20


static func create_camera_attributes(dof_enabled: bool = false, dof_amount: float = 0.0) -> CameraAttributesPractical:
	var attrs: CameraAttributesPractical = CameraAttributesPractical.new()
	attrs.exposure_sensitivity = EXPOSURE_SENSITIVITY_BASE
	attrs.exposure_multiplier = 1.0
	attrs.auto_exposure_enabled = false
	attrs.dof_blur_far_enabled = dof_enabled
	attrs.dof_blur_far_distance = 10.0
	attrs.dof_blur_far_transition = DEFAULT_ZOOM_DOF_TRANSITION
	attrs.dof_blur_near_enabled = false
	attrs.dof_blur_amount = clampf(dof_amount, 0.0, 0.15)
	return attrs


static func create_compositor() -> Compositor:
	var comp: Compositor = Compositor.new()
	var fx: SovietFilmCompositorEffect = SovietFilmCompositorEffect.new()
	var arr: Array[CompositorEffect] = [fx]
	comp.compositor_effects = arr
	return comp


static func get_film_effect(world_env: WorldEnvironment) -> SovietFilmCompositorEffect:
	if world_env == null or world_env.compositor == null:
		return null
	for fx: CompositorEffect in world_env.compositor.compositor_effects:
		if fx is SovietFilmCompositorEffect:
			return fx as SovietFilmCompositorEffect
	return null


static func build_sovcolor_84_lut(lut_size: int = 32) -> ImageTexture3D:
	## Procedurally builds the 1984 Sovcolor / Svema 3D Color Grading LUT:
	##   - Deep obsidian shadow toe (zero milky grey-teal lift; crisp chiaroscuro S-curve)
	##   - Neutral weathered Soviet olive midtones
	##   - Warm amber/crimson highlight roll-off for sodium bulbs, red beacons & CRT phosphors
	var slices: Array[Image] = []
	var denom: float = float(maxi(lut_size - 1, 1))
	for bz: int in range(lut_size):
		var img: Image = Image.create(lut_size, lut_size, false, Image.FORMAT_RGB8)
		var b_in: float = float(bz) / denom
		for gy: int in range(lut_size):
			var g_in: float = float(gy) / denom
			for rx: int in range(lut_size):
				var r_in: float = float(rx) / denom
				var graded: Color = _grade_sovcolor_84(r_in, g_in, b_in)
				img.set_pixel(rx, gy, graded)
		slices.append(img)
	var tex3d: ImageTexture3D = ImageTexture3D.new()
	tex3d.create(Image.FORMAT_RGB8, lut_size, lut_size, lut_size, false, slices)
	return tex3d


static func bake_sovcolor_84_lut_png(out_path: String = PATH_LUT_TEX, lut_size: int = 32) -> Error:
	## Bakes the 32x32x32 Sovcolor LUT as a horizontal 1024x32 RGB8 strip matching Godot's 3d_texture importer.
	var strip: Image = Image.create(lut_size * lut_size, lut_size, false, Image.FORMAT_RGB8)
	var denom: float = float(maxi(lut_size - 1, 1))
	for bz: int in range(lut_size):
		var b_in: float = float(bz) / denom
		var x_off: int = bz * lut_size
		for gy: int in range(lut_size):
			var g_in: float = float(gy) / denom
			for rx: int in range(lut_size):
				var r_in: float = float(rx) / denom
				strip.set_pixel(x_off + rx, gy, _grade_sovcolor_84(r_in, g_in, b_in))
	return strip.save_png(out_path)


static func _grade_sovcolor_84(r: float, g: float, b: float) -> Color:
	var luma: float = r * 0.2126 + g * 0.7152 + b * 0.0722

	# 1. Neutral midtone pass (let WorldEnvironment adjustment_contrast=1.22 + brightness=0.90 do contrast ONCE; zero double-crush & zero milky lift!)
	var cr: float = clampf(r, 0.0, 1.0)
	var cg: float = clampf(g, 0.0, 1.0)
	var cb: float = clampf(b, 0.0, 1.0)

	# 2. Subtle cold slate-blue deep shadow undertone with clean roll-off into #050709 (black stays pure 0.0!)
	var shadow_band: float = smoothstep(0.015, 0.08, luma) * (1.0 - smoothstep(0.10, 0.34, luma))
	cr -= shadow_band * 0.005
	cb += shadow_band * 0.006

	# 3. Neutral weathered Soviet olive midtones (restrained -2% excess saturation)
	var mid_w: float = smoothstep(0.14, 0.44, luma) * (1.0 - smoothstep(0.58, 0.88, luma))
	var sat_mul: float = 1.0 - 0.020 * mid_w
	var m_luma: float = cr * 0.2126 + cg * 0.7152 + cb * 0.0722
	cr = lerpf(m_luma, cr, sat_mul)
	cg = lerpf(m_luma, cg, sat_mul)
	cb = lerpf(m_luma, cb, sat_mul)

	# 4. Warm Svema amber/crimson highlight roll-off (sodium pools, red beacons & glowing dials pop!)
	var hi_w: float = smoothstep(0.45, 0.96, luma)
	cr += hi_w * 0.024
	cg += hi_w * 0.004
	cb -= hi_w * 0.022

	return Color(clampf(cr, 0.0, 1.0), clampf(cg, 0.0, 1.0), clampf(cb, 0.0, 1.0), 1.0)
