@tool
class_name SteamPlumeRig3D
extends Node3D

## 3 Intermittent Pressurized GPUParticles3D Relief-Valve Steam Plumes (PTN-1, K-500 HP, TG-SN).
## Each stack pairs a tight high-velocity nozzle jet (2.1s lifetime) with an expanding soft
## rising-wisp cloud (11.2s lifetime). Staggered relief valves shoot energetic bursts every
## ~4–5s — strictly shorter than the 11.2s wisp dissipation tail — so a fresh jet always fires
## before the lingering upper haze from the previous burst has fully faded out.
## Uses immutable INSTANCE_CUSTOM.z per-particle seeds (zero view-depth sort strobing!).

const PATH_STEAM_SHADER: String = "res://modules/turbine_hall/shaders/steam_plume_soft.gdshader"
const JET_LIFETIME_SEC: float = 2.0
const WISP_LIFETIME_SEC: float = 11.5
const VENT_ATTACK_RATE: float = 8.5
const VENT_RELEASE_RATE: float = 2.2

var _stacks: Array[Dictionary] = []
var _plume_positions: Array[Vector3] = []
var _jet_material: ShaderMaterial = null
var _wisp_material: ShaderMaterial = null
var _shared_quad_jet: QuadMesh = null
var _shared_quad_wisp: QuadMesh = null


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()
	_stacks.clear()
	_plume_positions.clear()

	_build_steam_materials()
	_spawn_three_relief_plumes()


func _exit_tree() -> void:
	for st: Dictionary in _stacks:
		var jet_gp: GPUParticles3D = st.get("jet") as GPUParticles3D
		var wisp_gp: GPUParticles3D = st.get("wisps") as GPUParticles3D
		for gp: GPUParticles3D in [jet_gp, wisp_gp]:
			if is_instance_valid(gp):
				gp.emitting = false
				gp.process_material = null
				gp.draw_pass_1 = null
	_stacks.clear()
	_plume_positions.clear()
	if _shared_quad_jet != null:
		_shared_quad_jet.material = null
	if _shared_quad_wisp != null:
		_shared_quad_wisp.material = null
	_shared_quad_jet = null
	_shared_quad_wisp = null
	_jet_material = null
	_wisp_material = null


func get_plume_positions() -> Array[Vector3]:
	return _plume_positions


func get_plume_count() -> int:
	return _stacks.size()


func get_wisp_lifetime_sec() -> float:
	return WISP_LIFETIME_SEC


func get_plume_vent_intensity(idx: int) -> float:
	if idx < 0 or idx >= _stacks.size():
		return 0.0
	return float(_stacks[idx].get("vent_env", 0.0))


func is_plume_venting(idx: int) -> bool:
	if idx < 0 or idx >= _stacks.size():
		return false
	return bool(_stacks[idx].get("venting", false))


func get_stack_cycle_info(idx: int) -> Dictionary:
	if idx < 0 or idx >= _stacks.size():
		return {}
	var st: Dictionary = _stacks[idx]
	return {
		"name": str(st.get("name", "")),
		"venting": bool(st.get("venting", false)),
		"vent_env": float(st.get("vent_env", 0.0)),
		"burst_sec": float(st.get("burst_sec", 0.0)),
		"pause_sec": float(st.get("pause_sec", 0.0)),
		"phase": float(st.get("phase", 0.0)),
		"wisp_lifetime": WISP_LIFETIME_SEC,
	}


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or delta <= 0.0:
		return

	var temp_norm: float = clampf(
		(GameState.core_temp - Sector84Types.AMBIENT_TEMP_C) / (Sector84Types.MELTDOWN_TEMP_C - Sector84Types.AMBIENT_TEMP_C),
		0.0,
		1.0
	)
	var is_red: bool = GameState.is_redline()
	var cadence_scale: float = lerpf(1.0, 0.78, temp_norm) * (0.86 if is_red else 1.0)
	var jet_speed: float = lerpf(0.95, 1.32, temp_norm) * (1.14 if is_red else 1.0)
	var wisp_speed: float = lerpf(0.92, 1.18, temp_norm) * (1.08 if is_red else 1.0)

	for idx: int in range(_stacks.size()):
		var st: Dictionary = _stacks[idx]
		var burst_sec: float = float(st["burst_sec"])
		var pause_sec: float = clampf(float(st["pause_sec"]) * cadence_scale, 2.8, WISP_LIFETIME_SEC * 0.55)
		var total_cycle: float = burst_sec + pause_sec

		var phase: float = float(st["phase"]) + delta
		if phase >= total_cycle:
			phase = fposmod(phase, total_cycle)
			var cycle_n: int = int(st["cycle_idx"]) + 1
			st["cycle_idx"] = cycle_n
			# Deterministic subtle mechanical cadence jitter so valves never feel robotic
			var h1: float = sin(float(cycle_n * 19 + idx * 37) * 1.73)
			var h2: float = cos(float(cycle_n * 13 + idx * 53) * 2.11)
			st["burst_sec"] = clampf(float(st["base_burst"]) + h1 * 0.30, 1.85, 3.25)
			st["pause_sec"] = clampf(float(st["base_pause"]) + h2 * 0.55, 3.40, WISP_LIFETIME_SEC * 0.52)
			burst_sec = float(st["burst_sec"])

		st["phase"] = phase
		var venting_now: bool = phase < burst_sec
		st["venting"] = venting_now

		# Smooth mechanical valve envelope for synced spatial steam hiss audio
		var cur_env: float = float(st["vent_env"])
		var target_env: float = 1.0 if venting_now else 0.0
		var rate: float = VENT_ATTACK_RATE if venting_now else VENT_RELEASE_RATE
		cur_env = move_toward(cur_env, target_env, delta * rate)
		st["vent_env"] = cur_env

		var jet_gp: GPUParticles3D = st["jet"] as GPUParticles3D
		var wisp_gp: GPUParticles3D = st["wisps"] as GPUParticles3D
		if is_instance_valid(jet_gp):
			jet_gp.emitting = cur_env > 0.02
			jet_gp.amount_ratio = clampf(cur_env, 0.0, 1.0)
			jet_gp.speed_scale = jet_speed
		if is_instance_valid(wisp_gp):
			wisp_gp.emitting = cur_env > 0.04
			wisp_gp.amount_ratio = clampf(cur_env, 0.0, 1.0)
			wisp_gp.speed_scale = wisp_speed


func _build_steam_materials() -> void:
	var sh: Shader = load(PATH_STEAM_SHADER) as Shader
	var billow_tex: Texture2D = Sector84Volumetrics.load_steam_billow_tex()

	# Layer A: Tight energetic pressurized jet core right above the relief nozzle (real Forward+ light()!)
	_jet_material = ShaderMaterial.new()
	_jet_material.shader = sh
	if billow_tex != null:
		_jet_material.set_shader_parameter("billow_tex", billow_tex)
	_jet_material.set_shader_parameter("steam_color_core", Color("#eaf2f6"))
	_jet_material.set_shader_parameter("steam_color_edge", Color("#8ca2b0"))
	_jet_material.set_shader_parameter("ambient_floor_color", Color("#090d11"))
	_jet_material.set_shader_parameter("light_response", 1.85)
	_jet_material.set_shader_parameter("wrap_amount", 0.85)
	_jet_material.set_shader_parameter("forward_scatter_strength", 1.15)
	_jet_material.set_shader_parameter("density_multiplier", 0.64)
	_jet_material.set_shader_parameter("max_alpha", 0.50)
	_jet_material.set_shader_parameter("depth_fade_distance", 0.95)
	_jet_material.set_shader_parameter("near_fade_start", 0.45)
	_jet_material.set_shader_parameter("near_fade_end", 1.75)
	_jet_material.set_shader_parameter("tex_scale", 0.92)
	_jet_material.set_shader_parameter("erosion_strength", 0.62)
	_jet_material.set_shader_parameter("radial_softness", 3.6)

	# Layer B: Soft expanding buoyant wisps reacting live to clerestory gobos, crimson beacons, lamp #7 & brownouts
	_wisp_material = ShaderMaterial.new()
	_wisp_material.shader = sh
	if billow_tex != null:
		_wisp_material.set_shader_parameter("billow_tex", billow_tex)
	_wisp_material.set_shader_parameter("steam_color_core", Color("#dce8f0"))
	_wisp_material.set_shader_parameter("steam_color_edge", Color("#728896"))
	_wisp_material.set_shader_parameter("ambient_floor_color", Color("#090d11"))
	_wisp_material.set_shader_parameter("light_response", 2.05)
	_wisp_material.set_shader_parameter("wrap_amount", 0.90)
	_wisp_material.set_shader_parameter("forward_scatter_strength", 1.35)
	_wisp_material.set_shader_parameter("density_multiplier", 0.48)
	_wisp_material.set_shader_parameter("max_alpha", 0.38)
	_wisp_material.set_shader_parameter("depth_fade_distance", 1.45)
	_wisp_material.set_shader_parameter("near_fade_start", 0.65)
	_wisp_material.set_shader_parameter("near_fade_end", 2.30)
	_wisp_material.set_shader_parameter("tex_scale", 0.74)
	_wisp_material.set_shader_parameter("erosion_strength", 0.96)
	_wisp_material.set_shader_parameter("radial_softness", 2.75)


func _spawn_three_relief_plumes() -> void:
	# Exact world-space relief valve vent nozzle origins rising through the clerestory light shafts:
	# [name, nozzle_pos, base_burst_sec, base_pause_sec, initial_phase_sec, initial_preprocess_sec]
	# Staggered burst/pause phases: PTN-1 fresh burst, K-500 mid-burst, TG-SN finishing burst (0.3s before pause)
	var specs: Array[Array] = [
		["SteamPlume_PTN1_Relief", Vector3(8.62, 5.15, 6.85), 2.55, 4.35, 0.45, 5.2],
		["SteamPlume_K500_HPRelief", Vector3(2.26, 4.45, -3.60), 2.80, 4.60, 1.55, 6.4],
		["SteamPlume_TGSN_Relief", Vector3(1.12, 4.65, -20.75), 2.35, 4.50, 2.05, 5.6],
	]

	_shared_quad_jet = QuadMesh.new()
	_shared_quad_jet.size = Vector2(1.0, 1.0)
	_shared_quad_jet.material = _jet_material

	_shared_quad_wisp = QuadMesh.new()
	_shared_quad_wisp.size = Vector2(1.0, 1.0)
	_shared_quad_wisp.material = _wisp_material

	# Tight jet scale curve: cohesive crisp nozzle stream -> expands smoothly into wisp handoff
	var jet_scale_curve: Curve = Curve.new()
	jet_scale_curve.min_value = 0.0
	jet_scale_curve.max_value = 2.0
	jet_scale_curve.add_point(Vector2(0.0, 0.32))
	jet_scale_curve.add_point(Vector2(0.28, 0.82))
	jet_scale_curve.add_point(Vector2(0.68, 1.38))
	jet_scale_curve.add_point(Vector2(1.0, 1.80))
	var jet_scale_tex: CurveTexture = CurveTexture.new()
	jet_scale_tex.curve = jet_scale_curve

	# Aerodynamic jet damping curve: strong entrainment drag early -> 0.0 late so particles NEVER freeze!
	var jet_damp_curve: Curve = Curve.new()
	jet_damp_curve.min_value = 0.0
	jet_damp_curve.max_value = 1.0
	jet_damp_curve.add_point(Vector2(0.0, 1.0))
	jet_damp_curve.add_point(Vector2(0.35, 0.82))
	jet_damp_curve.add_point(Vector2(0.70, 0.22))
	jet_damp_curve.add_point(Vector2(1.0, 0.0))
	var jet_damp_tex: CurveTexture = CurveTexture.new()
	jet_damp_tex.curve = jet_damp_curve

	# Soft rising wisp scale curve: seamless handoff from jet -> broad curling lingering haze
	var wisp_scale_curve: Curve = Curve.new()
	wisp_scale_curve.min_value = 0.0
	wisp_scale_curve.max_value = 4.2
	wisp_scale_curve.add_point(Vector2(0.0, 0.44))
	wisp_scale_curve.add_point(Vector2(0.16, 1.22))
	wisp_scale_curve.add_point(Vector2(0.48, 2.24))
	wisp_scale_curve.add_point(Vector2(0.80, 3.00))
	wisp_scale_curve.add_point(Vector2(1.0, 3.45))
	var wisp_scale_tex: CurveTexture = CurveTexture.new()
	wisp_scale_tex.curve = wisp_scale_curve

	# Aerodynamic wisp damping curve: decelerates nozzle launch cleanly in first ~24% of life,
	# then drops to 0.0 so buoyant upward drift & curl NEVER stall motionless in mid-air!
	var wisp_damp_curve: Curve = Curve.new()
	wisp_damp_curve.min_value = 0.0
	wisp_damp_curve.max_value = 1.0
	wisp_damp_curve.add_point(Vector2(0.0, 1.0))
	wisp_damp_curve.add_point(Vector2(0.14, 0.72))
	wisp_damp_curve.add_point(Vector2(0.24, 0.0))
	wisp_damp_curve.add_point(Vector2(1.0, 0.0))
	var wisp_damp_tex: CurveTexture = CurveTexture.new()
	wisp_damp_tex.curve = wisp_damp_curve

	var jet_grad: Gradient = Gradient.new()
	jet_grad.offsets = PackedFloat32Array([0.0, 0.07, 0.42, 0.80, 1.0])
	jet_grad.colors = PackedColorArray([
		Color(0.96, 0.99, 1.0, 0.0),
		Color(0.96, 0.98, 1.0, 0.90),
		Color(0.90, 0.95, 0.98, 0.66),
		Color(0.80, 0.88, 0.93, 0.24),
		Color(0.72, 0.80, 0.86, 0.0),
	])
	var jet_grad_tex: GradientTexture1D = GradientTexture1D.new()
	jet_grad_tex.gradient = jet_grad

	var wisp_grad: Gradient = Gradient.new()
	wisp_grad.offsets = PackedFloat32Array([0.0, 0.06, 0.26, 0.60, 0.86, 1.0])
	wisp_grad.colors = PackedColorArray([
		Color(0.92, 0.96, 0.99, 0.0),
		Color(0.92, 0.96, 0.99, 0.68),
		Color(0.86, 0.92, 0.96, 0.56),
		Color(0.78, 0.86, 0.91, 0.34),
		Color(0.70, 0.79, 0.85, 0.12),
		Color(0.65, 0.74, 0.80, 0.0),
	])
	var wisp_grad_tex: GradientTexture1D = GradientTexture1D.new()
	wisp_grad_tex.gradient = wisp_grad

	for spec: Array in specs:
		var pname: String = str(spec[0])
		var pos: Vector3 = spec[1] as Vector3
		var base_burst: float = float(spec[2])
		var base_pause: float = float(spec[3])
		var init_phase: float = float(spec[4])
		var init_pre: float = float(spec[5])
		var init_venting: bool = init_phase < base_burst

		# 1. Tight Energetic Nozzle Jet (high emission density -> continuous pressurized plume, zero beads!)
		var jet_gp: GPUParticles3D = GPUParticles3D.new()
		jet_gp.name = "%s_Jet" % pname
		jet_gp.position = pos
		jet_gp.amount = 64
		jet_gp.lifetime = JET_LIFETIME_SEC
		jet_gp.preprocess = 1.4 if init_venting else 0.0
		jet_gp.emitting = init_venting
		jet_gp.amount_ratio = 1.0 if init_venting else 0.0
		jet_gp.fixed_fps = 60
		jet_gp.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
		jet_gp.visibility_aabb = AABB(Vector3(-3.5, -0.5, -3.5), Vector3(7.0, 10.0, 7.0))
		jet_gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		jet_gp.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
		jet_gp.draw_pass_1 = _shared_quad_jet

		var jet_pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		jet_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		jet_pm.emission_sphere_radius = 0.06
		jet_pm.direction = Vector3(0.0, 1.0, 0.0)
		jet_pm.spread = 4.6
		jet_pm.initial_velocity_min = 8.2
		jet_pm.initial_velocity_max = 10.8
		jet_pm.damping_min = 3.6
		jet_pm.damping_max = 4.6
		jet_pm.damping_curve = jet_damp_tex
		jet_pm.gravity = Vector3(-0.12, 0.35, -0.04)
		# Immutable per-particle seed via INSTANCE_CUSTOM.z (zero rotation strobing!)
		jet_pm.anim_offset_min = 0.0
		jet_pm.anim_offset_max = 1.0
		jet_pm.anim_speed_min = 0.0
		jet_pm.anim_speed_max = 0.0
		jet_pm.angular_velocity_min = 0.0
		jet_pm.angular_velocity_max = 0.0
		jet_pm.turbulence_enabled = true
		jet_pm.turbulence_noise_strength = 0.40
		jet_pm.turbulence_noise_scale = 2.4
		jet_pm.turbulence_noise_speed_random = 0.20
		jet_pm.turbulence_influence_min = 0.03
		jet_pm.turbulence_influence_max = 0.10
		jet_pm.scale_min = 0.85
		jet_pm.scale_max = 1.18
		jet_pm.scale_curve = jet_scale_tex
		jet_pm.color_ramp = jet_grad_tex
		jet_gp.process_material = jet_pm
		add_child(jet_gp)

		# 2. Expanding Soft Rising Wisps & Lingering Haze (11.5s continuous buoyant drift & slow fade-out!)
		var wisp_gp: GPUParticles3D = GPUParticles3D.new()
		wisp_gp.name = "%s_Wisps" % pname
		wisp_gp.position = pos + Vector3(0.0, 0.25, 0.0)
		wisp_gp.amount = 84
		wisp_gp.lifetime = WISP_LIFETIME_SEC
		wisp_gp.preprocess = init_pre
		wisp_gp.emitting = init_venting
		wisp_gp.amount_ratio = 1.0 if init_venting else 0.0
		wisp_gp.fixed_fps = 60
		wisp_gp.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
		wisp_gp.visibility_aabb = AABB(Vector3(-8.5, -0.5, -8.5), Vector3(17.0, 15.5, 17.0))
		wisp_gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wisp_gp.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
		wisp_gp.draw_pass_1 = _shared_quad_wisp

		var wisp_pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		wisp_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		wisp_pm.emission_sphere_radius = 0.11
		wisp_pm.direction = Vector3(0.0, 1.0, 0.0)
		wisp_pm.spread = 9.0
		wisp_pm.initial_velocity_min = 3.8
		wisp_pm.initial_velocity_max = 5.0
		wisp_pm.damping_min = 2.4
		wisp_pm.damping_max = 3.1
		wisp_pm.damping_curve = wisp_damp_tex
		wisp_pm.gravity = Vector3(-0.045, 0.045, -0.015)
		wisp_pm.anim_offset_min = 0.0
		wisp_pm.anim_offset_max = 1.0
		wisp_pm.anim_speed_min = 0.0
		wisp_pm.anim_speed_max = 0.0
		wisp_pm.angular_velocity_min = 0.0
		wisp_pm.angular_velocity_max = 0.0
		wisp_pm.turbulence_enabled = true
		wisp_pm.turbulence_noise_strength = 0.46
		wisp_pm.turbulence_noise_scale = 3.0
		wisp_pm.turbulence_noise_speed_random = 0.18
		wisp_pm.turbulence_influence_min = 0.04
		wisp_pm.turbulence_influence_max = 0.15
		wisp_pm.scale_min = 0.85
		wisp_pm.scale_max = 1.25
		wisp_pm.scale_curve = wisp_scale_tex
		wisp_pm.color_ramp = wisp_grad_tex
		wisp_gp.process_material = wisp_pm
		add_child(wisp_gp)

		_stacks.append({
			"name": pname,
			"jet": jet_gp,
			"wisps": wisp_gp,
			"base_burst": base_burst,
			"base_pause": base_pause,
			"burst_sec": base_burst,
			"pause_sec": base_pause,
			"phase": init_phase,
			"cycle_idx": 0,
			"venting": init_venting,
			"vent_env": 1.0 if init_venting else 0.0,
		})
		_plume_positions.append(pos)
