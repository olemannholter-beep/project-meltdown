@tool
class_name TurbineHallMicroVFX3D
extends Node3D

## Micro-VFX rig for Sector 84's Turbine Hall:
##   - 3 slow overhead flange condensate drip GPUParticles3D emitters + subtle puddle splash ripples
##   - 3 ultra-lean spotlight-caught dust mote volumes (58 + 24 + 24 = 106 particles total <= 110)
##     positioned strictly inside active clerestory (#5b84c4), tripod (#ffd27d), and high-bay (#ff9d3b)
##     light cones using analytic radial Gaussian billboard shading (zero FBM loops).

const PATH_DUST_MOTE_SHADER: String = "res://modules/turbine_hall/shaders/dust_mote_soft.gdshader"
const PATH_STEAM_SHADER: String = "res://modules/turbine_hall/shaders/steam_plume_soft.gdshader"

const DRIP_1_POS: Vector3 = Vector3(10.18, 6.30, 19.95)
const SPLASH_1_POS: Vector3 = Vector3(10.18, 0.012, 19.95)
const DRIP_2_POS: Vector3 = Vector3(4.95, 6.40, -3.60)
const SPLASH_2_POS: Vector3 = Vector3(4.95, 0.012, -3.60)
const DRIP_3_POS: Vector3 = Vector3(6.15, 6.25, 11.40)
const SPLASH_3_POS: Vector3 = Vector3(6.15, 0.012, 11.40)
const DRIP_4_POS: Vector3 = Vector3(1.85, 6.20, 20.15)
const SPLASH_4_POS: Vector3 = Vector3(1.85, 0.012, 20.15)

const CLERESTORY_MOTE_POS: Vector3 = Vector3(6.8, 6.4, 5.2)
const CLERESTORY_MOTE_EXTENTS: Vector3 = Vector3(4.4, 2.7, 12.2)
const CLERESTORY_MOTE_AMOUNT: int = 58

const TRIPOD_MOTE_POS: Vector3 = Vector3(1.38, 2.48, 7.25)
const TRIPOD_MOTE_EXTENTS: Vector3 = Vector3(1.35, 0.85, 1.85)
const TRIPOD_MOTE_AMOUNT: int = 24

const HIGHBAY_MOTE_POS: Vector3 = Vector3(4.80, 7.20, 12.00)
const HIGHBAY_MOTE_EXTENTS: Vector3 = Vector3(1.75, 2.10, 1.75)
const HIGHBAY_MOTE_AMOUNT: int = 24

var _emitters: Array[GPUParticles3D] = []
var _dust_emitters: Array[GPUParticles3D] = []
var _dust_material: ShaderMaterial
var _sump_mist_material: ShaderMaterial
var _drip_material: StandardMaterial3D
var _splash_material: StandardMaterial3D


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()
	_emitters.clear()
	_dust_emitters.clear()

	_build_materials()
	_spawn_condensate_drips()
	_spawn_dust_mote_volumes()
	_spawn_sump_grate_mist()


func _exit_tree() -> void:
	for gp: GPUParticles3D in _emitters:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.process_material = null
			gp.draw_pass_1 = null
	_emitters.clear()
	_dust_emitters.clear()
	_dust_material = null
	_sump_mist_material = null
	if _drip_material != null:
		_drip_material.albedo_texture = null
	if _splash_material != null:
		_splash_material.albedo_texture = null
	_drip_material = null
	_splash_material = null


func get_vfx_emitter_count() -> int:
	return _emitters.size()


func get_dust_mote_count() -> int:
	var total: int = 0
	for gp: GPUParticles3D in _dust_emitters:
		if is_instance_valid(gp):
			total += gp.amount
	return total


func _build_materials() -> void:
	var dust_shader: Shader = load(PATH_DUST_MOTE_SHADER) as Shader
	_dust_material = ShaderMaterial.new()
	_dust_material.shader = dust_shader
	_dust_material.set_shader_parameter("brightness", 0.34)

	_drip_material = StandardMaterial3D.new()
	_drip_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_drip_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_drip_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_drip_material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	_drip_material.roughness = 0.08
	_drip_material.vertex_color_use_as_albedo = true
	_drip_material.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	_drip_material.billboard_keep_scale = true
	_drip_material.albedo_color = Color(0.76, 0.86, 0.92, 0.62)
	_drip_material.albedo_texture = _make_soft_droplet_texture()

	_splash_material = StandardMaterial3D.new()
	_splash_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_splash_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_splash_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_splash_material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	_splash_material.roughness = 0.06
	_splash_material.vertex_color_use_as_albedo = true
	_splash_material.albedo_color = Color(0.66, 0.78, 0.86, 0.30)
	_splash_material.albedo_texture = _make_concentric_ripple_texture()

	var steam_sh: Shader = load(PATH_STEAM_SHADER) as Shader
	var billow_tex: Texture2D = Sector84Volumetrics.load_steam_billow_tex()
	_sump_mist_material = ShaderMaterial.new()
	_sump_mist_material.shader = steam_sh
	if billow_tex != null:
		_sump_mist_material.set_shader_parameter("billow_tex", billow_tex)
	_sump_mist_material.set_shader_parameter("steam_color_core", Color("#b8ccd6"))
	_sump_mist_material.set_shader_parameter("steam_color_edge", Color("#5e7480"))
	_sump_mist_material.set_shader_parameter("ambient_floor_color", Color("#090d11"))
	_sump_mist_material.set_shader_parameter("light_response", 1.75)
	_sump_mist_material.set_shader_parameter("wrap_amount", 0.90)
	_sump_mist_material.set_shader_parameter("forward_scatter_strength", 1.05)
	_sump_mist_material.set_shader_parameter("density_multiplier", 0.24)
	_sump_mist_material.set_shader_parameter("max_alpha", 0.22)
	_sump_mist_material.set_shader_parameter("depth_fade_distance", 0.65)
	_sump_mist_material.set_shader_parameter("tex_scale", 0.80)
	_sump_mist_material.set_shader_parameter("erosion_strength", 0.94)


func _spawn_condensate_drips() -> void:
	var drip_quad: QuadMesh = QuadMesh.new()
	drip_quad.size = Vector2(0.024, 0.14)
	drip_quad.material = _drip_material

	var splash_quad: QuadMesh = QuadMesh.new()
	splash_quad.orientation = QuadMesh.FACE_Y
	splash_quad.size = Vector2(0.22, 0.22)
	splash_quad.material = _splash_material

	var drip_ramp: GradientTexture1D = _make_alpha_ramp(
		Color(0.84, 0.92, 0.98, 1.0),
		PackedFloat32Array([0.0, 0.08, 0.88, 1.0]),
		PackedFloat32Array([0.0, 0.76, 0.68, 0.0])
	)
	var splash_ramp: GradientTexture1D = _make_alpha_ramp(
		Color(0.76, 0.86, 0.94, 1.0),
		PackedFloat32Array([0.0, 0.14, 0.55, 1.0]),
		PackedFloat32Array([0.0, 0.36, 0.18, 0.0])
	)

	var splash_curve: Curve = Curve.new()
	splash_curve.min_value = 0.0
	splash_curve.max_value = 1.25
	splash_curve.add_point(Vector2(0.0, 0.12))
	splash_curve.add_point(Vector2(0.5, 0.74))
	splash_curve.add_point(Vector2(1.0, 1.15))
	var splash_scale_tex: CurveTexture = CurveTexture.new()
	splash_scale_tex.curve = splash_curve

	# Slow weeping condensate drops (lifetime calibrated so y = y0 - 0.5*9.8*t^2 terminates cleanly at Y=0.02!)
	var drip_specs: Array[Array] = [
		["CondensateDrip_East800mm", DRIP_1_POS, 1.13, 2, "CondensateSplash_East800mm", SPLASH_1_POS, 2],
		["CondensateDrip_K500Crossover", DRIP_2_POS, 1.14, 2, "CondensateSplash_K500Crossover", SPLASH_2_POS, 2],
		["CondensateDrip_ForeEastAisle", DRIP_3_POS, 1.12, 2, "CondensateSplash_ForeEastAisle", SPLASH_3_POS, 2],
		["CondensateDrip_EntryPuddle", DRIP_4_POS, 1.11, 2, "CondensateSplash_EntryPuddle", SPLASH_4_POS, 2],
	]

	for spec: Array in drip_specs:
		var drip_name: String = str(spec[0])
		var drip_pos: Vector3 = spec[1] as Vector3
		var lifetime: float = float(spec[2])
		var drip_amount: int = int(spec[3])
		var splash_name: String = str(spec[4])
		var splash_pos: Vector3 = spec[5] as Vector3
		var splash_amount: int = int(spec[6])

		var drip_gp: GPUParticles3D = GPUParticles3D.new()
		drip_gp.name = drip_name
		drip_gp.position = drip_pos
		drip_gp.amount = drip_amount
		drip_gp.lifetime = lifetime
		drip_gp.preprocess = lifetime
		drip_gp.randomness = 0.15
		drip_gp.fixed_fps = 60
		drip_gp.visibility_aabb = AABB(Vector3(-0.6, -6.9, -0.6), Vector3(1.2, 7.3, 1.2))
		drip_gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drip_gp.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
		drip_gp.draw_pass_1 = drip_quad

		var drip_pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		drip_pm.particle_flag_align_y = true
		drip_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		drip_pm.emission_sphere_radius = 0.015
		drip_pm.direction = Vector3(0.0, -1.0, 0.0)
		drip_pm.spread = 2.0
		drip_pm.initial_velocity_min = 0.05
		drip_pm.initial_velocity_max = 0.15
		drip_pm.gravity = Vector3(0.0, -9.8, 0.0)
		drip_pm.scale_min = 0.90
		drip_pm.scale_max = 1.15
		drip_pm.color_ramp = drip_ramp

		drip_gp.process_material = drip_pm
		add_child(drip_gp)
		_emitters.append(drip_gp)

		var splash_gp: GPUParticles3D = GPUParticles3D.new()
		splash_gp.name = splash_name
		splash_gp.position = splash_pos
		splash_gp.amount = splash_amount
		splash_gp.lifetime = lifetime
		splash_gp.preprocess = lifetime * 0.5
		splash_gp.randomness = 0.18
		splash_gp.fixed_fps = 30
		splash_gp.visibility_aabb = AABB(Vector3(-0.5, -0.2, -0.5), Vector3(1.0, 0.6, 1.0))
		splash_gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		splash_gp.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
		splash_gp.draw_pass_1 = splash_quad

		var splash_pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		splash_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_POINT
		splash_pm.direction = Vector3(0.0, 1.0, 0.0)
		splash_pm.spread = 0.0
		splash_pm.initial_velocity_min = 0.0
		splash_pm.initial_velocity_max = 0.0
		splash_pm.gravity = Vector3.ZERO
		splash_pm.scale_min = 0.85
		splash_pm.scale_max = 1.15
		splash_pm.scale_curve = splash_scale_tex
		splash_pm.color_ramp = splash_ramp

		splash_gp.process_material = splash_pm
		add_child(splash_gp)
		_emitters.append(splash_gp)


func _spawn_dust_mote_volumes() -> void:
	var dust_quad: QuadMesh = QuadMesh.new()
	dust_quad.size = Vector2(1.0, 1.0)
	dust_quad.material = _dust_material

	var clerestory_ramp: GradientTexture1D = _make_alpha_ramp(
		Color("#5b84c4"),
		PackedFloat32Array([0.0, 0.16, 0.78, 1.0]),
		PackedFloat32Array([0.0, 0.85, 0.75, 0.0])
	)
	var tripod_ramp: GradientTexture1D = _make_alpha_ramp(
		Color("#ffd27d"),
		PackedFloat32Array([0.0, 0.18, 0.78, 1.0]),
		PackedFloat32Array([0.0, 0.88, 0.76, 0.0])
	)
	var highbay_ramp: GradientTexture1D = _make_alpha_ramp(
		Color("#ff9d3b"),
		PackedFloat32Array([0.0, 0.18, 0.78, 1.0]),
		PackedFloat32Array([0.0, 0.84, 0.72, 0.0])
	)

	var clerestory_gp: GPUParticles3D = _create_dust_emitter(
		"ClerestoryDustMotes",
		CLERESTORY_MOTE_POS,
		CLERESTORY_MOTE_EXTENTS,
		CLERESTORY_MOTE_AMOUNT,
		8.0,
		7.5,
		Vector3(-0.04, 0.03, 0.01),
		0.18,
		0.028,
		0.055,
		clerestory_ramp,
		dust_quad,
		AABB(Vector3(-6.0, -4.5, -14.0), Vector3(12.0, 9.0, 28.0))
	)
	add_child(clerestory_gp)
	_emitters.append(clerestory_gp)
	_dust_emitters.append(clerestory_gp)

	var tripod_gp: GPUParticles3D = _create_dust_emitter(
		"TripodLampDustMotes",
		TRIPOD_MOTE_POS,
		TRIPOD_MOTE_EXTENTS,
		TRIPOD_MOTE_AMOUNT,
		6.5,
		6.0,
		Vector3(0.01, 0.025, -0.01),
		0.14,
		0.022,
		0.045,
		tripod_ramp,
		dust_quad,
		AABB(Vector3(-2.5, -1.8, -3.0), Vector3(5.0, 3.6, 6.0))
	)
	add_child(tripod_gp)
	_emitters.append(tripod_gp)
	_dust_emitters.append(tripod_gp)

	var highbay_gp: GPUParticles3D = _create_dust_emitter(
		"HighBayConeDustMotes",
		HIGHBAY_MOTE_POS,
		HIGHBAY_MOTE_EXTENTS,
		HIGHBAY_MOTE_AMOUNT,
		7.0,
		6.5,
		Vector3(0.0, 0.02, 0.0),
		0.15,
		0.024,
		0.048,
		highbay_ramp,
		dust_quad,
		AABB(Vector3(-3.0, -3.5, -3.0), Vector3(6.0, 7.0, 6.0))
	)
	add_child(highbay_gp)
	_emitters.append(highbay_gp)
	_dust_emitters.append(highbay_gp)


func _spawn_sump_grate_mist() -> void:
	# Faint low-lying warm/cool sump vapor creeping softly up through the recessed floor drain grates!
	var mist_quad: QuadMesh = QuadMesh.new()
	mist_quad.size = Vector2(1.0, 1.0)
	mist_quad.material = _sump_mist_material

	var mist_scale_curve: Curve = Curve.new()
	mist_scale_curve.min_value = 0.0
	mist_scale_curve.max_value = 2.0
	mist_scale_curve.add_point(Vector2(0.0, 0.35))
	mist_scale_curve.add_point(Vector2(0.45, 1.05))
	mist_scale_curve.add_point(Vector2(1.0, 1.65))
	var mist_scale_tex: CurveTexture = CurveTexture.new()
	mist_scale_tex.curve = mist_scale_curve

	var mist_damp_curve: Curve = Curve.new()
	mist_damp_curve.min_value = 0.0
	mist_damp_curve.max_value = 1.0
	mist_damp_curve.add_point(Vector2(0.0, 1.0))
	mist_damp_curve.add_point(Vector2(0.28, 0.0))
	mist_damp_curve.add_point(Vector2(1.0, 0.0))
	var mist_damp_tex: CurveTexture = CurveTexture.new()
	mist_damp_tex.curve = mist_damp_curve

	var mist_ramp: GradientTexture1D = _make_alpha_ramp(
		Color(0.84, 0.91, 0.95, 1.0),
		PackedFloat32Array([0.0, 0.18, 0.60, 1.0]),
		PackedFloat32Array([0.0, 0.42, 0.24, 0.0])
	)

	var grate_specs: Array[Array] = [
		["SumpGrateMist_EastAisle", Vector3(5.80, -0.05, 11.40), Vector3(0.18, 0.04, 3.20), 10],
		["SumpGrateMist_WestAisle", Vector3(-5.80, -0.05, 4.50), Vector3(0.18, 0.04, 3.20), 8],
	]

	for spec: Array in grate_specs:
		var m_name: String = str(spec[0])
		var m_pos: Vector3 = spec[1] as Vector3
		var m_ext: Vector3 = spec[2] as Vector3
		var m_amt: int = int(spec[3])

		var gp: GPUParticles3D = GPUParticles3D.new()
		gp.name = m_name
		gp.position = m_pos
		gp.amount = m_amt
		gp.lifetime = 4.6
		gp.preprocess = 4.2
		gp.fixed_fps = 60
		gp.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
		gp.visibility_aabb = AABB(Vector3(-4.0, -0.4, -4.5), Vector3(8.0, 2.8, 9.0))
		gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gp.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
		gp.draw_pass_1 = mist_quad

		var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = m_ext
		pm.direction = Vector3(0.0, 1.0, 0.0)
		pm.spread = 28.0
		pm.initial_velocity_min = 0.14
		pm.initial_velocity_max = 0.30
		pm.damping_min = 0.28
		pm.damping_max = 0.44
		pm.damping_curve = mist_damp_tex
		pm.gravity = Vector3(-0.025, 0.035, -0.02)
		pm.anim_offset_min = 0.0
		pm.anim_offset_max = 1.0
		pm.anim_speed_min = 0.0
		pm.anim_speed_max = 0.0
		pm.angular_velocity_min = 0.0
		pm.angular_velocity_max = 0.0
		pm.turbulence_enabled = true
		pm.turbulence_noise_strength = 0.28
		pm.turbulence_noise_scale = 2.6
		pm.turbulence_influence_min = 0.08
		pm.turbulence_influence_max = 0.22
		pm.scale_min = 0.65
		pm.scale_max = 1.05
		pm.scale_curve = mist_scale_tex
		pm.color_ramp = mist_ramp

		gp.process_material = pm
		add_child(gp)
		_emitters.append(gp)


func _create_dust_emitter(
	emitter_name: String,
	pos: Vector3,
	extents: Vector3,
	mote_amount: int,
	lifetime: float,
	preprocess: float,
	gravity: Vector3,
	turb_strength: float,
	scale_min: float,
	scale_max: float,
	color_ramp: GradientTexture1D,
	quad_mesh: QuadMesh,
	vis_aabb: AABB
) -> GPUParticles3D:
	var gp: GPUParticles3D = GPUParticles3D.new()
	gp.name = emitter_name
	gp.position = pos
	gp.amount = mote_amount
	gp.lifetime = lifetime
	gp.preprocess = preprocess
	gp.fixed_fps = 30
	gp.visibility_aabb = vis_aabb
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gp.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
	gp.draw_pass_1 = quad_mesh

	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = extents
	pm.direction = Vector3(0.0, 1.0, 0.0)
	pm.spread = 180.0
	pm.initial_velocity_min = 0.01
	pm.initial_velocity_max = 0.05
	pm.gravity = gravity
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = turb_strength
	pm.turbulence_noise_scale = 2.2
	pm.turbulence_noise_speed_random = 0.30
	pm.turbulence_influence_min = 0.12
	pm.turbulence_influence_max = 0.42
	pm.angle_min = 0.0
	pm.angle_max = 360.0
	pm.scale_min = scale_min
	pm.scale_max = scale_max
	pm.color_ramp = color_ramp
	gp.process_material = pm

	return gp


func _make_alpha_ramp(base_color: Color, offsets: PackedFloat32Array, alphas: PackedFloat32Array) -> GradientTexture1D:
	var grad: Gradient = Gradient.new()
	var colors: PackedColorArray = PackedColorArray()
	for i: int in range(alphas.size()):
		colors.append(Color(base_color.r, base_color.g, base_color.b, alphas[i]))
	grad.offsets = offsets
	grad.colors = colors
	var tex: GradientTexture1D = GradientTexture1D.new()
	tex.gradient = grad
	return tex


func _make_soft_droplet_texture() -> GradientTexture2D:
	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.38, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(0.92, 0.97, 1.0, 0.68),
		Color(0.85, 0.94, 1.0, 0.0),
	])
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 32
	tex.height = 32
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.gradient = grad
	return tex


func _make_concentric_ripple_texture() -> GradientTexture2D:
	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.42, 0.68, 0.95])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.06),
		Color(1.0, 1.0, 1.0, 0.22),
		Color(1.0, 1.0, 1.0, 0.85),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 48
	tex.height = 48
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.gradient = grad
	return tex
