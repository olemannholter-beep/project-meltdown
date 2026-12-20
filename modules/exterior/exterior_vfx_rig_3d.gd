@tool
class_name ExteriorVFXRig3D
extends Node3D

## Sector 84 Exterior Forward+ VFX Rig (Milestone 3):
##   1. Twin Colossal Backlit Cooling Tower Steam Columns (reusing steam_plume_soft.gdshader + Sector84Volumetrics)
##   2. Basin V-Strut Mist Rings at Tower Bases
##   3. Camera-Following Winter Snow Flurries (hidden/paused whenever inside facility interiors)
##   4. 330 kV Switchyard Intermittent Corona Discharge Sparks + Blue Arc Flicker

const PATH_STEAM_SHADER: String = "res://shared/shaders/steam_plume_soft.gdshader"

const TOWER_CENTERS: Array[Vector3] = [
	Vector3(76.0, 4.40, -102.0),
	Vector3(76.0, 4.40, -22.0),
]

const CORONA_POSITIONS: Array[Vector3] = [
	Vector3(-115.0, 9.65, -108.0),
	Vector3(-129.0, 9.65, -108.0),
]

var _tower_plumes: Array[GPUParticles3D] = []
var _basin_mists: Array[GPUParticles3D] = []
var _snow_particles: GPUParticles3D = null
var _ground_spindrift: GPUParticles3D = null
var _bough_snow_dust: GPUParticles3D = null
var _corona_sparks: Array[GPUParticles3D] = []
var _corona_light: OmniLight3D = null

var _plume_shader_mat: ShaderMaterial = null
var _basin_shader_mat: ShaderMaterial = null
var _spindrift_shader_mat: ShaderMaterial = null
var _bough_dust_shader_mat: ShaderMaterial = null
var _snow_mat: StandardMaterial3D = null
var _corona_mat: StandardMaterial3D = null
var _snow_tex: ImageTexture = null
var _spark_tex: ImageTexture = null

var _owned_materials: Array[Material] = []
var _corona_acc: float = 0.0
var _corona_flash: float = 0.0


func _ready() -> void:
	_rebuild_vfx()


func _cleanup_gpu_particle_node(gp: GPUParticles3D) -> void:
	if not is_instance_valid(gp):
		return
	gp.emitting = false
	if gp.process_material is ParticleProcessMaterial:
		var pm_c: ParticleProcessMaterial = gp.process_material as ParticleProcessMaterial
		pm_c.color_ramp = null
		pm_c.scale_curve = null
	if gp.draw_pass_1 is QuadMesh:
		(gp.draw_pass_1 as QuadMesh).material = null
	gp.process_material = null
	gp.draw_pass_1 = null


func _exit_tree() -> void:
	for gp: GPUParticles3D in _tower_plumes:
		_cleanup_gpu_particle_node(gp)
	_tower_plumes.clear()

	for gp_b: GPUParticles3D in _basin_mists:
		_cleanup_gpu_particle_node(gp_b)
	_basin_mists.clear()

	_cleanup_gpu_particle_node(_snow_particles)
	_snow_particles = null

	_cleanup_gpu_particle_node(_ground_spindrift)
	_ground_spindrift = null

	_cleanup_gpu_particle_node(_bough_snow_dust)
	_bough_snow_dust = null

	for gp_c: GPUParticles3D in _corona_sparks:
		_cleanup_gpu_particle_node(gp_c)
	_corona_sparks.clear()

	for sm: ShaderMaterial in [_plume_shader_mat, _basin_shader_mat, _spindrift_shader_mat, _bough_dust_shader_mat]:
		if sm != null:
			sm.set_shader_parameter("billow_tex", null)
	_plume_shader_mat = null
	_basin_shader_mat = null
	_spindrift_shader_mat = null
	_bough_dust_shader_mat = null

	if _snow_mat != null:
		_snow_mat.albedo_texture = null
	if _corona_mat != null:
		_corona_mat.albedo_texture = null
	_snow_mat = null
	_corona_mat = null
	_snow_tex = null
	_spark_tex = null
	_corona_light = null
	_owned_materials.clear()


func update_vfx(
	cam_pos: Vector3,
	env_blend: float,
	is_alert: bool,
	facility_mw: float,
	delta: float,
	wind_dir: Vector2 = Vector2(-0.93, 0.37),
	gust_strength: float = 1.0,
	ground_y: float = 4.40
) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	var is_outdoor: bool = env_blend >= 0.25
	var show_low_weather: bool = is_outdoor and cam_pos.y < 24.0
	var wd_n: Vector2 = wind_dir.normalized() if wind_dir.length_squared() > 0.0001 else Vector2(-0.93, 0.37).normalized()
	var g_cl: float = clampf(gust_strength, 0.45, 1.85)
	if is_instance_valid(_snow_particles):
		_snow_particles.visible = show_low_weather
		_snow_particles.emitting = show_low_weather
		if show_low_weather:
			_snow_particles.global_position = cam_pos + Vector3(0.0, 7.5, 0.0)
	if is_instance_valid(_ground_spindrift):
		_ground_spindrift.visible = show_low_weather
		_ground_spindrift.emitting = show_low_weather
		if show_low_weather:
			# Thin dry snow wisps skimming 0.15m..1.10m above local ground aligned to tree wind vector
			_ground_spindrift.global_position = Vector3(cam_pos.x, ground_y + 0.58, cam_pos.z)
			if _ground_spindrift.process_material is ParticleProcessMaterial:
				var sdpm_rt: ParticleProcessMaterial = _ground_spindrift.process_material as ParticleProcessMaterial
				sdpm_rt.direction = Vector3(wd_n.x, 0.03, wd_n.y)
				sdpm_rt.initial_velocity_min = 1.6 * g_cl
				sdpm_rt.initial_velocity_max = 3.2 * g_cl
				sdpm_rt.gravity = Vector3(wd_n.x * 0.28 * g_cl, -0.02, wd_n.y * 0.28 * g_cl)
	if is_instance_valid(_bough_snow_dust):
		var show_bough_dust: bool = show_low_weather and cam_pos.x < -200.0
		_bough_snow_dust.visible = show_bough_dust
		_bough_snow_dust.emitting = show_bough_dust
		if show_bough_dust:
			_bough_snow_dust.global_position = Vector3(cam_pos.x, ground_y + 9.5, cam_pos.z)
			if _bough_snow_dust.process_material is ParticleProcessMaterial:
				var bdpm_rt: ParticleProcessMaterial = _bough_snow_dust.process_material as ParticleProcessMaterial
				bdpm_rt.direction = Vector3(wd_n.x * 0.65, -0.45, wd_n.y * 0.65)
				bdpm_rt.gravity = Vector3(wd_n.x * 0.45 * g_cl, -0.58, wd_n.y * 0.45 * g_cl)

	var grid_on: bool = facility_mw > 5.0
	_corona_acc += delta
	if grid_on and _corona_acc > 1.85:
		_corona_acc = 0.0
		_corona_flash = 1.0
	else:
		_corona_flash = maxf(0.0, _corona_flash - delta * 4.5)

	if _corona_light != null:
		_corona_light.light_energy = _corona_flash * 12.0 if (is_outdoor and grid_on) else 0.0
	for gp_c: GPUParticles3D in _corona_sparks:
		if is_instance_valid(gp_c):
			gp_c.emitting = is_outdoor and grid_on

	if _plume_shader_mat != null:
		var alert_core: Color = Color("#ffe0db") if is_alert else Color("#dce9f6")
		var alert_edge: Color = Color("#9b6f78") if is_alert else Color("#71879e")
		_plume_shader_mat.set_shader_parameter("steam_color_core", alert_core)
		_plume_shader_mat.set_shader_parameter("steam_color_edge", alert_edge)


func get_active_emitter_count() -> int:
	return _tower_plumes.size() + _basin_mists.size() + _corona_sparks.size() + (1 if _snow_particles != null else 0) + (1 if _ground_spindrift != null else 0) + (1 if _bough_snow_dust != null else 0)


func _rebuild_vfx() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	_tower_plumes.clear()
	_basin_mists.clear()
	_corona_sparks.clear()
	_owned_materials.clear()
	_snow_particles = null
	_ground_spindrift = null
	_bough_snow_dust = null
	_plume_shader_mat = null
	_basin_shader_mat = null
	_spindrift_shader_mat = null
	_bough_dust_shader_mat = null

	# Skip GPU particle construction in headless lint/import passes
	if DisplayServer.get_name() == "headless":
		return

	var sh: Shader = load(PATH_STEAM_SHADER) as Shader if ResourceLoader.exists(PATH_STEAM_SHADER) else null
	var billow_tex: Texture2D = Sector84Volumetrics.load_steam_billow_tex() if sh != null else null

	# 1. Twin Colossal Cooling Tower Backlit Steam Columns (Y=91.5m crown, 65+m tall)
	if sh != null:
		_plume_shader_mat = ShaderMaterial.new()
		_plume_shader_mat.shader = sh
		if billow_tex != null:
			_plume_shader_mat.set_shader_parameter("billow_tex", billow_tex)
		_plume_shader_mat.set_shader_parameter("steam_color_core", Color("#dce9f6"))
		_plume_shader_mat.set_shader_parameter("steam_color_edge", Color("#71879e"))
		_plume_shader_mat.set_shader_parameter("ambient_floor_color", Color("#2a3b4e"))
		_plume_shader_mat.set_shader_parameter("light_response", 1.95)
		_plume_shader_mat.set_shader_parameter("wrap_amount", 0.90)
		_plume_shader_mat.set_shader_parameter("forward_scatter_strength", 1.25)
		_plume_shader_mat.set_shader_parameter("density_multiplier", 0.68)
		_plume_shader_mat.set_shader_parameter("max_alpha", 0.56)
		_plume_shader_mat.set_shader_parameter("depth_fade_distance", 2.8)
		_plume_shader_mat.set_shader_parameter("near_fade_start", 3.5)
		_plume_shader_mat.set_shader_parameter("near_fade_end", 12.0)
		_plume_shader_mat.set_shader_parameter("tex_scale", 0.72)
		_plume_shader_mat.set_shader_parameter("erosion_strength", 0.85)
		_plume_shader_mat.set_shader_parameter("radial_softness", 2.6)

		var plume_alpha_grad: Gradient = Gradient.new()
		plume_alpha_grad.offsets = PackedFloat32Array([0.0, 0.14, 0.68, 1.0])
		plume_alpha_grad.colors = PackedColorArray([
			Color(1, 1, 1, 0.0),
			Color(1, 1, 1, 0.92),
			Color(1, 1, 1, 0.58),
			Color(1, 1, 1, 0.0),
		])
		var plume_ramp: GradientTexture1D = GradientTexture1D.new()
		plume_ramp.gradient = plume_alpha_grad

		var plume_scale_curve: Curve = Curve.new()
		plume_scale_curve.add_point(Vector2(0.0, 0.42))
		plume_scale_curve.add_point(Vector2(0.35, 0.78))
		plume_scale_curve.add_point(Vector2(1.0, 1.35))
		var plume_scale_tex: CurveTexture = CurveTexture.new()
		plume_scale_tex.curve = plume_scale_curve

		var plume_quad: QuadMesh = QuadMesh.new()
		plume_quad.size = Vector2(1.0, 1.0)
		plume_quad.material = _plume_shader_mat

		for ti: int in range(TOWER_CENTERS.size()):
			var tc: Vector3 = TOWER_CENTERS[ti]
			var gp: GPUParticles3D = GPUParticles3D.new()
			gp.name = "CoolingTowerSteamPlume_%d" % ti
			gp.position = tc + Vector3(0.0, 86.5, 0.0)
			gp.amount = 42
			gp.lifetime = 15.0
			gp.preprocess = 15.0
			gp.visibility_aabb = AABB(Vector3(-65.0, -10.0, -65.0), Vector3(130.0, 125.0, 130.0))

			var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
			pm.emission_ring_axis = Vector3(0.0, 1.0, 0.0)
			pm.emission_ring_radius = 13.5
			pm.emission_ring_inner_radius = 4.0
			pm.emission_ring_height = 2.0
			pm.direction = Vector3(-0.22, 1.0, 0.12)
			pm.spread = 14.0
			pm.initial_velocity_min = 3.2
			pm.initial_velocity_max = 5.4
			pm.gravity = Vector3(-0.32, 0.24, 0.15)
			pm.damping_min = 0.08
			pm.damping_max = 0.18
			pm.scale_min = 32.0
			pm.scale_max = 48.0
			pm.scale_curve = plume_scale_tex
			pm.color_ramp = plume_ramp
			pm.anim_offset_min = 0.0
			pm.anim_offset_max = 1.0

			gp.process_material = pm
			gp.draw_pass_1 = plume_quad
			add_child(gp)
			_tower_plumes.append(gp)

		# 2. Low-Altitude Warm Basin Mist drifting through the V-Struts
		_basin_shader_mat = ShaderMaterial.new()
		_basin_shader_mat.shader = sh
		if billow_tex != null:
			_basin_shader_mat.set_shader_parameter("billow_tex", billow_tex)
		_basin_shader_mat.set_shader_parameter("steam_color_core", Color("#d8c8b0"))
		_basin_shader_mat.set_shader_parameter("steam_color_edge", Color("#58687a"))
		_basin_shader_mat.set_shader_parameter("ambient_floor_color", Color("#1b2632"))
		_basin_shader_mat.set_shader_parameter("density_multiplier", 0.42)
		_basin_shader_mat.set_shader_parameter("max_alpha", 0.36)
		_basin_shader_mat.set_shader_parameter("near_fade_start", 1.5)
		_basin_shader_mat.set_shader_parameter("near_fade_end", 5.5)

		var basin_quad: QuadMesh = QuadMesh.new()
		basin_quad.size = Vector2(1.0, 1.0)
		basin_quad.material = _basin_shader_mat

		for ti_b: int in range(TOWER_CENTERS.size()):
			var tc_b: Vector3 = TOWER_CENTERS[ti_b]
			var bgp: GPUParticles3D = GPUParticles3D.new()
			bgp.name = "CoolingBasinMist_%d" % ti_b
			bgp.position = tc_b + Vector3(0.0, 2.4, 0.0)
			bgp.amount = 24
			bgp.lifetime = 6.5
			bgp.preprocess = 6.5
			bgp.visibility_aabb = AABB(Vector3(-36.0, -4.0, -36.0), Vector3(72.0, 22.0, 72.0))

			var bpm: ParticleProcessMaterial = ParticleProcessMaterial.new()
			bpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
			bpm.emission_ring_axis = Vector3(0.0, 1.0, 0.0)
			bpm.emission_ring_radius = 24.5
			bpm.emission_ring_inner_radius = 12.0
			bpm.emission_ring_height = 1.6
			bpm.direction = Vector3(-0.35, 0.45, 0.15)
			bpm.spread = 38.0
			bpm.initial_velocity_min = 0.8
			bpm.initial_velocity_max = 1.8
			bpm.gravity = Vector3(-0.18, 0.16, 0.08)
			bpm.scale_min = 7.5
			bpm.scale_max = 14.0
			bpm.color_ramp = plume_ramp
			bpm.anim_offset_min = 0.0
			bpm.anim_offset_max = 1.0

			bgp.process_material = bpm
			bgp.draw_pass_1 = basin_quad
			add_child(bgp)
			_basin_mists.append(bgp)

	# 3. Camera-Following Wind-Driven Winter Snow Flurries (muted soft ice-blue flakes, zero harsh white pixel stars)
	_snow_tex = _make_radial_dot_texture(32, Color(0.68, 0.78, 0.90, 1.0))
	_snow_mat = StandardMaterial3D.new()
	_snow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_snow_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_snow_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_snow_mat.albedo_color = Color("#7e98b4")
	_snow_mat.albedo_texture = _snow_tex
	_snow_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_owned_materials.append(_snow_mat)

	var snow_alpha_grad: Gradient = Gradient.new()
	snow_alpha_grad.offsets = PackedFloat32Array([0.0, 0.18, 0.78, 1.0])
	snow_alpha_grad.colors = PackedColorArray([
		Color(0.68, 0.78, 0.90, 0.0),
		Color(0.68, 0.78, 0.90, 0.38),
		Color(0.68, 0.78, 0.90, 0.28),
		Color(0.68, 0.78, 0.90, 0.0),
	])
	var snow_ramp: GradientTexture1D = GradientTexture1D.new()
	snow_ramp.gradient = snow_alpha_grad

	var snow_quad: QuadMesh = QuadMesh.new()
	snow_quad.size = Vector2(0.036, 0.068)
	snow_quad.material = _snow_mat

	_snow_particles = GPUParticles3D.new()
	_snow_particles.name = "WinterSnowFlurries"
	_snow_particles.amount = 520
	_snow_particles.lifetime = 5.4
	_snow_particles.preprocess = 4.5
	_snow_particles.local_coords = false
	_snow_particles.visibility_aabb = AABB(Vector3(-46.0, -20.0, -46.0), Vector3(92.0, 40.0, 92.0))

	var spm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	spm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	spm.emission_box_extents = Vector3(22.0, 6.5, 22.0)
	spm.direction = Vector3(-0.75, -1.0, 0.30)
	spm.spread = 22.0
	spm.initial_velocity_min = 3.2
	spm.initial_velocity_max = 5.8
	spm.gravity = Vector3(-0.65, -1.15, 0.25)
	spm.turbulence_enabled = true
	spm.turbulence_noise_strength = 1.6
	spm.scale_min = 0.55
	spm.scale_max = 1.35
	spm.color_ramp = snow_ramp
	_snow_particles.process_material = spm
	_snow_particles.draw_pass_1 = snow_quad
	_snow_particles.visible = false
	_snow_particles.emitting = false
	add_child(_snow_particles)

	# 3b. Camera-Following Wind-Aligned Ground Spindrift Wisps (0.15m-1.10m above snow; faint in shadows, bright in beams)
	if sh != null and billow_tex != null:
		_spindrift_shader_mat = ShaderMaterial.new()
		_spindrift_shader_mat.shader = sh
		_spindrift_shader_mat.set_shader_parameter("billow_tex", billow_tex)
		_spindrift_shader_mat.set_shader_parameter("steam_color_core", Color("#b8cee2"))
		_spindrift_shader_mat.set_shader_parameter("steam_color_edge", Color("#516880"))
		_spindrift_shader_mat.set_shader_parameter("ambient_floor_color", Color("#090f17"))
		_spindrift_shader_mat.set_shader_parameter("light_response", 1.75)
		_spindrift_shader_mat.set_shader_parameter("forward_scatter_strength", 1.15)
		_spindrift_shader_mat.set_shader_parameter("density_multiplier", 0.22)
		_spindrift_shader_mat.set_shader_parameter("max_alpha", 0.11)
		_spindrift_shader_mat.set_shader_parameter("near_fade_start", 3.2)
		_spindrift_shader_mat.set_shader_parameter("near_fade_end", 7.5)
		_spindrift_shader_mat.set_shader_parameter("tex_scale", 0.72)
		_spindrift_shader_mat.set_shader_parameter("erosion_strength", 0.92)

		var sd_grad: Gradient = Gradient.new()
		sd_grad.offsets = PackedFloat32Array([0.0, 0.22, 0.70, 1.0])
		sd_grad.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.48), Color(1, 1, 1, 0)])
		var sd_ramp: GradientTexture1D = GradientTexture1D.new()
		sd_ramp.gradient = sd_grad

		var sd_quad: QuadMesh = QuadMesh.new()
		sd_quad.size = Vector2(1.35, 0.34)
		sd_quad.material = _spindrift_shader_mat

		_ground_spindrift = GPUParticles3D.new()
		_ground_spindrift.name = "WinterGroundSpindrift"
		_ground_spindrift.amount = 22
		_ground_spindrift.lifetime = 5.4
		_ground_spindrift.preprocess = 4.5
		_ground_spindrift.local_coords = false
		_ground_spindrift.visibility_aabb = AABB(Vector3(-38.0, -4.0, -38.0), Vector3(76.0, 12.0, 76.0))

		var sdpm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		sdpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		sdpm.emission_box_extents = Vector3(18.0, 0.42, 18.0)
		sdpm.direction = Vector3(-0.93, 0.03, 0.37)
		sdpm.spread = 14.0
		sdpm.initial_velocity_min = 1.6
		sdpm.initial_velocity_max = 3.2
		sdpm.gravity = Vector3(-0.26, -0.02, 0.10)
		sdpm.scale_min = 1.0
		sdpm.scale_max = 2.1
		sdpm.color_ramp = sd_ramp
		sdpm.anim_offset_min = 0.0
		sdpm.anim_offset_max = 1.0
		_ground_spindrift.process_material = sdpm
		_ground_spindrift.draw_pass_1 = sd_quad
		_ground_spindrift.visible = false
		_ground_spindrift.emitting = false
		add_child(_ground_spindrift)

		# 3c. Rare Wind-Shaken Upper Bough Snow Dust Drifting Down Through Headlights/Lamps
		_bough_dust_shader_mat = ShaderMaterial.new()
		_bough_dust_shader_mat.shader = sh
		_bough_dust_shader_mat.set_shader_parameter("billow_tex", billow_tex)
		_bough_dust_shader_mat.set_shader_parameter("steam_color_core", Color("#bed3e6"))
		_bough_dust_shader_mat.set_shader_parameter("steam_color_edge", Color("#566e85"))
		_bough_dust_shader_mat.set_shader_parameter("ambient_floor_color", Color("#070d14"))
		_bough_dust_shader_mat.set_shader_parameter("light_response", 1.55)
		_bough_dust_shader_mat.set_shader_parameter("forward_scatter_strength", 0.90)
		_bough_dust_shader_mat.set_shader_parameter("density_multiplier", 0.18)
		_bough_dust_shader_mat.set_shader_parameter("max_alpha", 0.10)
		_bough_dust_shader_mat.set_shader_parameter("near_fade_start", 3.8)
		_bough_dust_shader_mat.set_shader_parameter("near_fade_end", 8.5)
		_bough_dust_shader_mat.set_shader_parameter("tex_scale", 0.85)
		_bough_dust_shader_mat.set_shader_parameter("erosion_strength", 0.94)

		var bd_quad: QuadMesh = QuadMesh.new()
		bd_quad.size = Vector2(0.55, 0.72)
		bd_quad.material = _bough_dust_shader_mat

		_bough_snow_dust = GPUParticles3D.new()
		_bough_snow_dust.name = "TaigaBoughSnowDust"
		_bough_snow_dust.amount = 14
		_bough_snow_dust.lifetime = 4.8
		_bough_snow_dust.preprocess = 3.8
		_bough_snow_dust.local_coords = false
		_bough_snow_dust.visibility_aabb = AABB(Vector3(-32.0, -14.0, -32.0), Vector3(64.0, 22.0, 64.0))

		var bdpm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		bdpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		bdpm.emission_box_extents = Vector3(18.0, 3.0, 18.0)
		bdpm.direction = Vector3(-0.62, -0.45, 0.24)
		bdpm.spread = 22.0
		bdpm.initial_velocity_min = 0.65
		bdpm.initial_velocity_max = 1.45
		bdpm.gravity = Vector3(-0.42, -0.58, 0.16)
		bdpm.turbulence_enabled = true
		bdpm.turbulence_noise_strength = 0.75
		bdpm.scale_min = 0.75
		bdpm.scale_max = 1.55
		bdpm.color_ramp = sd_ramp
		bdpm.anim_offset_min = 0.0
		bdpm.anim_offset_max = 1.0
		_bough_snow_dust.process_material = bdpm
		_bough_snow_dust.draw_pass_1 = bd_quad
		_bough_snow_dust.visible = false
		_bough_snow_dust.emitting = false
		add_child(_bough_snow_dust)

	# 4. 330kV Switchyard Intermittent Corona Arc Sparks
	_spark_tex = _make_radial_dot_texture(24, Color(0.75, 0.92, 1.0, 1.0))
	_corona_mat = StandardMaterial3D.new()
	_corona_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_corona_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_corona_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_corona_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_corona_mat.albedo_color = Color("#8cd8ff")
	_corona_mat.albedo_texture = _spark_tex
	_corona_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_owned_materials.append(_corona_mat)

	var spark_quad: QuadMesh = QuadMesh.new()
	spark_quad.size = Vector2(0.18, 0.18)
	spark_quad.material = _corona_mat

	for ci: int in range(CORONA_POSITIONS.size()):
		var cpos: Vector3 = CORONA_POSITIONS[ci]
		var cgp: GPUParticles3D = GPUParticles3D.new()
		cgp.name = "SwitchyardCoronaSparks_%d" % ci
		cgp.position = cpos
		cgp.amount = 16
		cgp.lifetime = 0.55
		cgp.explosiveness = 0.65
		cgp.visibility_aabb = AABB(Vector3(-8.0, -4.0, -14.0), Vector3(16.0, 8.0, 28.0))
		var cpm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		cpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		cpm.emission_box_extents = Vector3(1.5, 0.4, 9.5)
		cpm.direction = Vector3(0.0, 1.0, 0.0)
		cpm.spread = 80.0
		cpm.initial_velocity_min = 1.2
		cpm.initial_velocity_max = 3.6
		cpm.gravity = Vector3(0.0, -4.5, 0.0)
		cpm.scale_min = 0.5
		cpm.scale_max = 1.3
		cgp.process_material = cpm
		cgp.draw_pass_1 = spark_quad
		add_child(cgp)
		_corona_sparks.append(cgp)

	_corona_light = OmniLight3D.new()
	_corona_light.name = "SwitchyardCoronaFlickerLight"
	_corona_light.position = Vector3(-122.0, 11.2, -108.0)
	_corona_light.light_color = Color("#8cd8ff")
	_corona_light.light_energy = 0.0
	_corona_light.omni_range = 32.0
	_corona_light.shadow_enabled = false
	add_child(_corona_light)


func _make_radial_dot_texture(sz: int, tint: Color) -> ImageTexture:
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half: float = float(sz) * 0.5
	for py: int in range(sz):
		for px: int in range(sz):
			var dx: float = (float(px) + 0.5 - half) / half
			var dy: float = (float(py) + 0.5 - half) / half
			var r: float = sqrt(dx * dx + dy * dy)
			var a: float = clampf(1.0 - smoothstep_f(0.15, 0.95, r), 0.0, 1.0)
			img.set_pixel(px, py, Color(tint.r, tint.g, tint.b, a * a))
	return ImageTexture.create_from_image(img)


func smoothstep_f(edge0: float, edge1: float, x: float) -> float:
	var t: float = clampf((x - edge0) / maxf(edge1 - edge0, 0.0001), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)
