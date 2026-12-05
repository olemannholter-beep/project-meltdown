@tool
class_name ElenaChannelSocket3D
extends Node3D

## Interactive RBMK-1000 "Schema E" (Elena) Fuel Channel Socket & Movable Shield Plug Assembly.
## Models the recessed high-pressure ball-seal housing ("Запорная головка ТК"),
## zirconium-niobium standpipe bore, locking dogs, flush coordinate plaque,
## movable individual shield cap with bayonet twist/lift animation, analytical Jolt proxy,
## and vertical Cherenkov radiation VFX when OPEN.

enum ChannelState {
	LOCKED,
	UNLOCKED,
	OPEN,
}

const CAP_SHADER_UNIFORM_FUEL_CODE: float = 0.2
const PATH_STEAM_SHADER: String = "res://modules/turbine_hall/shaders/steam_plume_soft.gdshader"
const COLLAR_TOP_Y: float = -0.004
const SLEEVE_TOP_Y: float = -0.006
const SLEEVE_BOT_Y: float = -0.520
const BORE_BOT_Y: float = -0.550

var channel_id: String = ""
var grid_coord: Vector2i = Vector2i.ZERO
var state: ChannelState = ChannelState.LOCKED

var _cap_pivot: Node3D = null
var _cap_mesh_inst: MeshInstance3D = null
var _cap_mat: ShaderMaterial = null
var _cherenkov_spot: SpotLight3D = null
var _cherenkov_omni: OmniLight3D = null
var _cherenkov_particles: GPUParticles3D = null
var _cherenkov_core_mesh: MeshInstance3D = null
var _cherenkov_mat: StandardMaterial3D = null
var _particle_mat: StandardMaterial3D = null
var _particle_tex: ImageTexture = null
var _interact_body: StaticBody3D = null
var _active_tween: Tween = null
var _stowed_cap_transform: Transform3D = Transform3D.IDENTITY
var _use_stowed_transform: bool = false

var _rattle_tween: Tween = null
var _particle_process_mat: ParticleProcessMaterial = null
var _particle_quad_mesh: QuadMesh = null
var _vapor_particles: GPUParticles3D = null
var _vapor_process_mat: ParticleProcessMaterial = null
var _vapor_quad_mesh: QuadMesh = null
var _vapor_mat: ShaderMaterial = null
var _vapor_shimmer_enabled: bool = false
var _seam_steam_particles: GPUParticles3D = null
var _seam_steam_process_mat: ParticleProcessMaterial = null
var _seam_steam_quad_mesh: QuadMesh = null
var _seam_steam_mat: ShaderMaterial = null
var _hover_overlay_mat: StandardMaterial3D = null
var _hover_highlighted: bool = false
var _bayonet_rotation_deg: float = 0.0
var _cherenkov_extinguished: bool = false
var _owned_materials: Array[Material] = []
var _owned_mesh_insts: Array[MeshInstance3D] = []
var _owned_mmi_insts: Array[MultiMeshInstance3D] = []


func _exit_tree() -> void:
	_cleanup_resources()


func _cleanup_resources() -> void:
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
	_active_tween = null

	if _rattle_tween != null and _rattle_tween.is_valid():
		_rattle_tween.kill()
	_rattle_tween = null

	if is_instance_valid(_cherenkov_particles):
		_cherenkov_particles.emitting = false
		_cherenkov_particles.process_material = null
		_cherenkov_particles.draw_pass_1 = null
	_cherenkov_particles = null

	if is_instance_valid(_vapor_particles):
		_vapor_particles.emitting = false
		_vapor_particles.process_material = null
		_vapor_particles.draw_pass_1 = null
	_vapor_particles = null

	if is_instance_valid(_seam_steam_particles):
		_seam_steam_particles.emitting = false
		_seam_steam_particles.process_material = null
		_seam_steam_particles.draw_pass_1 = null
	_seam_steam_particles = null

	if _particle_quad_mesh != null:
		_particle_quad_mesh.material = null
	_particle_quad_mesh = null
	_particle_process_mat = null

	if _vapor_quad_mesh != null:
		_vapor_quad_mesh.material = null
	_vapor_quad_mesh = null
	_vapor_process_mat = null

	if _seam_steam_quad_mesh != null:
		_seam_steam_quad_mesh.material = null
	_seam_steam_quad_mesh = null
	_seam_steam_process_mat = null

	_vapor_mat = null
	_seam_steam_mat = null

	_hover_overlay_mat = null
	_hover_highlighted = false
	_cherenkov_extinguished = false

	if _particle_mat != null:
		_particle_mat.albedo_texture = null
		_particle_mat.emission_texture = null
	_particle_mat = null
	_particle_tex = null

	for mi: MeshInstance3D in _owned_mesh_insts:
		if is_instance_valid(mi):
			mi.material_override = null
			mi.material_overlay = null
			mi.mesh = null
	_owned_mesh_insts.clear()

	for mmi: MultiMeshInstance3D in _owned_mmi_insts:
		if is_instance_valid(mmi):
			mmi.material_override = null
			mmi.multimesh = null
	_owned_mmi_insts.clear()

	_owned_materials.clear()
	_cap_mat = null
	_cherenkov_mat = null
	_cap_mesh_inst = null
	_cherenkov_core_mesh = null
	_cherenkov_spot = null
	_cherenkov_omni = null
	_interact_body = null
	_cap_pivot = null


func setup(
	p_channel_id: String,
	p_grid_coord: Vector2i,
	cap_mesh: Mesh,
	cap_shader: Shader,
	base_cap_mat: ShaderMaterial,
	mats: Dictionary,
	cyrillic_font: Font,
	initially_open: bool,
	stowed_cap_local_xf: Transform3D = Transform3D.IDENTITY,
	use_stowed_xf: bool = false
) -> void:
	_cleanup_resources()
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()

	channel_id = p_channel_id
	grid_coord = p_grid_coord
	_stowed_cap_transform = stowed_cap_local_xf
	_use_stowed_transform = use_stowed_xf

	var mat_dark_steel: Material = _resolve_mat(
		mats,
		["dark_steel", "mat_dark_steel"],
		Color("#1c2024"),
		0.85,
		0.42
	)
	var mat_cast_iron: Material = _resolve_mat(
		mats,
		["cast_iron", "mat_cast_iron"],
		Color("#16181b"),
		0.82,
		0.52
	)
	var mat_stainless: Material = _resolve_mat(
		mats,
		["stainless", "stainless_steel", "mat_stainless_steel"],
		Color("#8d969c"),
		0.90,
		0.28
	)
	var mat_plaque: Material = _resolve_mat(
		mats,
		["plaque", "mat_plaque"],
		Color("#1a1f1c"),
		0.35,
		0.72
	)

	_build_ball_seal_housing(
		p_channel_id,
		mat_dark_steel,
		mat_cast_iron,
		mat_stainless,
		mat_plaque,
		cyrillic_font
	)
	_build_cherenkov_vfx()
	_build_shield_cap_assembly(cap_mesh, cap_shader, base_cap_mat, cyrillic_font)

	var init_state: ChannelState = ChannelState.OPEN if initially_open else ChannelState.LOCKED
	set_channel_state(init_state, false)


func _resolve_mat(
	mats: Dictionary,
	keys: Array[String],
	fallback_color: Color,
	metallic: float,
	roughness: float
) -> Material:
	for k: String in keys:
		if mats.has(k):
			var candidate: Variant = mats.get(k)
			if candidate is Material:
				return candidate as Material
	var fb: StandardMaterial3D = StandardMaterial3D.new()
	fb.albedo_color = fallback_color
	fb.metallic = metallic
	fb.roughness = roughness
	_owned_materials.append(fb)
	return fb


func _build_ball_seal_housing(
	p_channel_id: String,
	mat_dark_steel: Material,
	mat_cast_iron: Material,
	mat_stainless: Material,
	mat_plaque: Material,
	cyrillic_font: Font
) -> void:
	var housing: Node3D = Node3D.new()
	housing.name = "BallSealHousing"
	add_child(housing)

	# 1. Dark square steel sleeve (0.244m x 0.244m outer walls framing a truly hollow pit down to Y = -0.52m)
	# Strictly Y <= 0.008m (top at Y = -0.006m) for zero z-fighting when closed!
	var sleeve_h: float = SLEEVE_TOP_Y - SLEEVE_BOT_Y
	var sleeve_mid_y: float = (SLEEVE_TOP_Y + SLEEVE_BOT_Y) * 0.5
	var wall_t: float = 0.018
	var outer_w: float = 0.244
	var inner_span: float = outer_w - 2.0 * wall_t  # 0.208m
	var wall_offset: float = (outer_w - wall_t) * 0.5  # 0.113m

	_add_box_part(housing, "SleeveWall_North", Vector3(outer_w, sleeve_h, wall_t), Vector3(0.0, sleeve_mid_y, -wall_offset), mat_dark_steel)
	_add_box_part(housing, "SleeveWall_South", Vector3(outer_w, sleeve_h, wall_t), Vector3(0.0, sleeve_mid_y, wall_offset), mat_dark_steel)
	_add_box_part(housing, "SleeveWall_West", Vector3(wall_t, sleeve_h, inner_span), Vector3(-wall_offset, sleeve_mid_y, 0.0), mat_dark_steel)
	_add_box_part(housing, "SleeveWall_East", Vector3(wall_t, sleeve_h, inner_span), Vector3(wall_offset, sleeve_mid_y, 0.0), mat_dark_steel)

	# Recessed square floor deck around the central r=0.044m pressure tube bore at Y = -0.515m
	var floor_ring_mi: MeshInstance3D = MeshInstance3D.new()
	floor_ring_mi.name = "SleeveBottomFloorRing"
	floor_ring_mi.mesh = _build_square_bore_floor_mesh(inner_span * 0.5, 0.044, SLEEVE_BOT_Y, 0.012)
	floor_ring_mi.material_override = mat_cast_iron
	housing.add_child(floor_ring_mi)
	_owned_mesh_insts.append(floor_ring_mi)

	# 2. Cylindrical machined stainless-steel ball-seal collar (r = 0.088m, 32 segs, top at Y = -0.004m)
	var collar_mi: MeshInstance3D = MeshInstance3D.new()
	collar_mi.name = "BallSealCollar"
	collar_mi.mesh = _build_ball_seal_collar_mesh()
	collar_mi.material_override = mat_stainless
	housing.add_child(collar_mi)
	_owned_mesh_insts.append(collar_mi)

	# 3. 4 radial forged steel locking dogs ("запорные кулачки") at 90 degrees + 8 hex collar bolts
	for di: int in range(4):
		var ang: float = float(di) * PI * 0.5
		var dog_r: float = 0.062
		var dog_pos: Vector3 = Vector3(cos(ang) * dog_r, -0.009, sin(ang) * dog_r)
		var dog_mi: MeshInstance3D = _add_box_part(
			housing,
			"LockingDog_%d" % di,
			Vector3(0.024, 0.010, 0.016),
			dog_pos,
			mat_cast_iron
		)
		dog_mi.rotation = Vector3(0.0, -ang, 0.0)

	var bolt_mesh: CylinderMesh = CylinderMesh.new()
	bolt_mesh.top_radius = 0.0055
	bolt_mesh.bottom_radius = 0.0055
	bolt_mesh.height = 0.008
	bolt_mesh.radial_segments = 6

	var bolt_mm: MultiMesh = MultiMesh.new()
	bolt_mm.transform_format = MultiMesh.TRANSFORM_3D
	bolt_mm.mesh = bolt_mesh
	bolt_mm.instance_count = 8
	for bi: int in range(8):
		var b_ang: float = float(bi) * (TAU / 8.0) + (PI / 8.0)
		var b_pos: Vector3 = Vector3(cos(b_ang) * 0.077, -0.003, sin(b_ang) * 0.077)
		bolt_mm.set_instance_transform(bi, Transform3D(Basis.IDENTITY, b_pos))

	var bolt_mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	bolt_mmi.name = "CollarHexBoltsMM"
	bolt_mmi.multimesh = bolt_mm
	bolt_mmi.material_override = mat_stainless
	housing.add_child(bolt_mmi)
	_owned_mmi_insts.append(bolt_mmi)

	# 4. Flush X-Y coordinate collar plaque on the South inner lip (Z = +0.095m, Y <= 0.004m)
	var plaque_root: Node3D = Node3D.new()
	plaque_root.name = "CoordCollarPlaque"
	plaque_root.position = Vector3(0.0, -0.004, 0.096)
	plaque_root.rotation_degrees = Vector3(-78.0, 0.0, 0.0)
	housing.add_child(plaque_root)

	_add_box_part(plaque_root, "PlaqueBacking", Vector3(0.088, 0.024, 0.004), Vector3(0.0, 0.0, 0.0), mat_plaque)

	var coord_lbl: Label3D = Label3D.new()
	coord_lbl.name = "ChannelIdLabel"
	coord_lbl.text = p_channel_id
	if cyrillic_font != null:
		coord_lbl.font = cyrillic_font
	coord_lbl.font_size = 24
	coord_lbl.pixel_size = 0.0014
	coord_lbl.shaded = true
	coord_lbl.modulate = Color("#ffb000")
	coord_lbl.outline_size = 2
	coord_lbl.outline_modulate = Color("#0c0d0c")
	coord_lbl.position = Vector3(0.0, 0.0, 0.0026)
	plaque_root.add_child(coord_lbl)

	# 5. Deep Zirconium-Niobium pressure tube bore (r_outer = 0.044m, r_inner = 0.036m down to Y = -0.55m)
	var tube_mi: MeshInstance3D = MeshInstance3D.new()
	tube_mi.name = "ZirconiumPressureTube"
	tube_mi.mesh = _build_hollow_tube_mesh(0.036, 0.044, -0.012, BORE_BOT_Y, 32)
	tube_mi.material_override = mat_stainless
	housing.add_child(tube_mi)
	_owned_mesh_insts.append(tube_mi)

	# Internal Cherenkov #3b7cff emissive core liner & bottom glow disc (hidden when not OPEN)
	_cherenkov_mat = StandardMaterial3D.new()
	_cherenkov_mat.albedo_color = Color("#1b4ca8")
	_cherenkov_mat.roughness = 0.20
	_cherenkov_mat.emission_enabled = true
	_cherenkov_mat.emission = Color("#3b7cff")
	_cherenkov_mat.emission_energy_multiplier = 2.6
	_owned_materials.append(_cherenkov_mat)

	_cherenkov_core_mesh = MeshInstance3D.new()
	_cherenkov_core_mesh.name = "CherenkovBoreCoreRing"
	_cherenkov_core_mesh.mesh = _build_cherenkov_core_mesh(0.0345, -0.22, BORE_BOT_Y + 0.01, 32)
	_cherenkov_core_mesh.material_override = _cherenkov_mat
	_cherenkov_core_mesh.visible = false
	housing.add_child(_cherenkov_core_mesh)
	_owned_mesh_insts.append(_cherenkov_core_mesh)


func _build_cherenkov_vfx() -> void:
	_cherenkov_spot = SpotLight3D.new()
	_cherenkov_spot.name = "CherenkovBoreBeamSpot"
	_cherenkov_spot.position = Vector3(0.0, -0.18, 0.0)
	_cherenkov_spot.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_cherenkov_spot.light_color = Color("#3b7cff")
	_cherenkov_spot.light_energy = 42.0
	_cherenkov_spot.spot_range = 10.5
	_cherenkov_spot.spot_angle = 20.0
	_cherenkov_spot.spot_attenuation = 1.35
	_cherenkov_spot.light_volumetric_fog_energy = 5.8
	_cherenkov_spot.shadow_enabled = false
	_cherenkov_spot.visible = false
	add_child(_cherenkov_spot)

	_cherenkov_omni = OmniLight3D.new()
	_cherenkov_omni.name = "CherenkovRimGlowOmni"
	_cherenkov_omni.position = Vector3(0.0, 0.14, 0.0)
	_cherenkov_omni.light_color = Color("#3b7cff")
	_cherenkov_omni.light_energy = 1.4
	_cherenkov_omni.omni_range = 2.4
	_cherenkov_omni.omni_attenuation = 1.8
	_cherenkov_omni.shadow_enabled = false
	_cherenkov_omni.light_volumetric_fog_energy = 1.2
	_cherenkov_omni.visible = false
	add_child(_cherenkov_omni)

	_particle_tex = _create_soft_radial_texture(32)
	_particle_mat = StandardMaterial3D.new()
	_particle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_particle_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_particle_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_particle_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_particle_mat.vertex_color_use_as_albedo = true
	_particle_mat.albedo_texture = _particle_tex
	_particle_mat.albedo_color = Color("#6ba3ff")
	_particle_mat.emission_enabled = true
	_particle_mat.emission = Color("#3b7cff")
	_particle_mat.emission_energy_multiplier = 2.2
	_owned_materials.append(_particle_mat)

	_particle_quad_mesh = QuadMesh.new()
	_particle_quad_mesh.size = Vector2(0.032, 0.032)
	_particle_quad_mesh.material = _particle_mat

	var shimmer_grad: Gradient = Gradient.new()
	shimmer_grad.offsets = PackedFloat32Array([0.0, 0.14, 0.72, 1.0])
	shimmer_grad.colors = PackedColorArray([
		Color(0.32, 0.62, 1.0, 0.0),
		Color(0.36, 0.68, 1.0, 0.82),
		Color(0.24, 0.52, 1.0, 0.45),
		Color(0.18, 0.40, 0.95, 0.0),
	])
	var shimmer_grad_tex: GradientTexture1D = GradientTexture1D.new()
	shimmer_grad_tex.gradient = shimmer_grad

	_particle_process_mat = ParticleProcessMaterial.new()
	_particle_process_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	_particle_process_mat.emission_ring_axis = Vector3(0.0, 1.0, 0.0)
	_particle_process_mat.emission_ring_height = 0.08
	_particle_process_mat.emission_ring_radius = 0.048
	_particle_process_mat.emission_ring_inner_radius = 0.0
	_particle_process_mat.direction = Vector3(0.0, 1.0, 0.0)
	_particle_process_mat.spread = 5.0
	_particle_process_mat.initial_velocity_min = 0.65
	_particle_process_mat.initial_velocity_max = 1.15
	_particle_process_mat.gravity = Vector3(0.0, 0.02, 0.0)
	_particle_process_mat.damping_min = 0.12
	_particle_process_mat.damping_max = 0.24
	_particle_process_mat.scale_min = 0.55
	_particle_process_mat.scale_max = 1.25
	_particle_process_mat.color_ramp = shimmer_grad_tex

	_cherenkov_particles = GPUParticles3D.new()
	_cherenkov_particles.name = "CherenkovIonizedShimmer"
	_cherenkov_particles.position = Vector3(0.0, 0.06, 0.0)
	_cherenkov_particles.amount = 42
	_cherenkov_particles.lifetime = 2.8
	_cherenkov_particles.visibility_aabb = AABB(Vector3(-0.35, -0.20, -0.35), Vector3(0.70, 3.20, 0.70))
	_cherenkov_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cherenkov_particles.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
	_cherenkov_particles.process_material = _particle_process_mat
	_cherenkov_particles.draw_pass_1 = _particle_quad_mesh
	_cherenkov_particles.emitting = false
	_cherenkov_particles.visible = false
	add_child(_cherenkov_particles)

	var steam_sh: Shader = load(PATH_STEAM_SHADER) as Shader
	var billow_tex: Texture2D = Sector84Volumetrics.load_steam_billow_tex()

	_vapor_mat = ShaderMaterial.new()
	_vapor_mat.shader = steam_sh
	if billow_tex != null:
		_vapor_mat.set_shader_parameter("billow_tex", billow_tex)
	_vapor_mat.set_shader_parameter("steam_color_core", Color("#cce2ff"))
	_vapor_mat.set_shader_parameter("steam_color_edge", Color("#76a4e8"))
	_vapor_mat.set_shader_parameter("ambient_floor_color", Color("#090d11"))
	_vapor_mat.set_shader_parameter("light_response", 2.10)
	_vapor_mat.set_shader_parameter("wrap_amount", 0.90)
	_vapor_mat.set_shader_parameter("forward_scatter_strength", 1.35)
	_vapor_mat.set_shader_parameter("density_multiplier", 0.36)
	_vapor_mat.set_shader_parameter("max_alpha", 0.30)
	_vapor_mat.set_shader_parameter("depth_fade_distance", 0.40)
	_vapor_mat.set_shader_parameter("near_fade_start", 0.22)
	_vapor_mat.set_shader_parameter("near_fade_end", 0.90)
	_vapor_mat.set_shader_parameter("tex_scale", 0.88)
	_vapor_mat.set_shader_parameter("erosion_strength", 0.94)
	_owned_materials.append(_vapor_mat)

	_vapor_quad_mesh = QuadMesh.new()
	_vapor_quad_mesh.size = Vector2(0.24, 0.24)
	_vapor_quad_mesh.material = _vapor_mat

	var vapor_scale_curve: Curve = Curve.new()
	vapor_scale_curve.min_value = 0.0
	vapor_scale_curve.max_value = 2.6
	vapor_scale_curve.add_point(Vector2(0.0, 0.32))
	vapor_scale_curve.add_point(Vector2(0.45, 1.25))
	vapor_scale_curve.add_point(Vector2(1.0, 2.35))
	var vapor_scale_tex: CurveTexture = CurveTexture.new()
	vapor_scale_tex.curve = vapor_scale_curve

	var ch_damp_curve: Curve = Curve.new()
	ch_damp_curve.min_value = 0.0
	ch_damp_curve.max_value = 1.0
	ch_damp_curve.add_point(Vector2(0.0, 1.0))
	ch_damp_curve.add_point(Vector2(0.28, 0.0))
	ch_damp_curve.add_point(Vector2(1.0, 0.0))
	var ch_damp_tex: CurveTexture = CurveTexture.new()
	ch_damp_tex.curve = ch_damp_curve

	var vapor_grad: Gradient = Gradient.new()
	vapor_grad.offsets = PackedFloat32Array([0.0, 0.14, 0.56, 1.0])
	vapor_grad.colors = PackedColorArray([
		Color(0.68, 0.86, 1.0, 0.0),
		Color(0.72, 0.88, 1.0, 0.68),
		Color(0.55, 0.78, 1.0, 0.36),
		Color(0.42, 0.68, 1.0, 0.0),
	])
	var vapor_grad_tex: GradientTexture1D = GradientTexture1D.new()
	vapor_grad_tex.gradient = vapor_grad

	_vapor_process_mat = ParticleProcessMaterial.new()
	_vapor_process_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	_vapor_process_mat.emission_ring_axis = Vector3(0.0, 1.0, 0.0)
	_vapor_process_mat.emission_ring_height = 0.06
	_vapor_process_mat.emission_ring_radius = 0.072
	_vapor_process_mat.emission_ring_inner_radius = 0.012
	_vapor_process_mat.direction = Vector3(0.0, 1.0, 0.0)
	_vapor_process_mat.spread = 11.0
	_vapor_process_mat.initial_velocity_min = 0.36
	_vapor_process_mat.initial_velocity_max = 0.68
	_vapor_process_mat.gravity = Vector3(0.0, 0.06, 0.0)
	_vapor_process_mat.damping_min = 0.22
	_vapor_process_mat.damping_max = 0.38
	_vapor_process_mat.damping_curve = ch_damp_tex
	_vapor_process_mat.anim_offset_min = 0.0
	_vapor_process_mat.anim_offset_max = 1.0
	_vapor_process_mat.anim_speed_min = 0.0
	_vapor_process_mat.anim_speed_max = 0.0
	_vapor_process_mat.angular_velocity_min = 0.0
	_vapor_process_mat.angular_velocity_max = 0.0
	_vapor_process_mat.turbulence_enabled = true
	_vapor_process_mat.turbulence_noise_strength = 0.28
	_vapor_process_mat.turbulence_noise_scale = 2.4
	_vapor_process_mat.turbulence_influence_min = 0.05
	_vapor_process_mat.turbulence_influence_max = 0.16
	_vapor_process_mat.scale_min = 0.78
	_vapor_process_mat.scale_max = 1.25
	_vapor_process_mat.scale_curve = vapor_scale_tex
	_vapor_process_mat.color_ramp = vapor_grad_tex

	_vapor_particles = GPUParticles3D.new()
	_vapor_particles.name = "IonizedVaporShimmer"
	_vapor_particles.position = Vector3(0.0, 0.04, 0.0)
	_vapor_particles.amount = 28
	_vapor_particles.lifetime = 3.8
	_vapor_particles.fixed_fps = 60
	_vapor_particles.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	_vapor_particles.visibility_aabb = AABB(Vector3(-0.85, -0.20, -0.85), Vector3(1.70, 3.40, 1.70))
	_vapor_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_vapor_particles.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
	_vapor_particles.process_material = _vapor_process_mat
	_vapor_particles.draw_pass_1 = _vapor_quad_mesh
	_vapor_particles.emitting = false
	_vapor_particles.visible = false
	add_child(_vapor_particles)

	_seam_steam_mat = ShaderMaterial.new()
	_seam_steam_mat.shader = steam_sh
	if billow_tex != null:
		_seam_steam_mat.set_shader_parameter("billow_tex", billow_tex)
	_seam_steam_mat.set_shader_parameter("steam_color_core", Color("#e2ecf4"))
	_seam_steam_mat.set_shader_parameter("steam_color_edge", Color("#7c90a0"))
	_seam_steam_mat.set_shader_parameter("ambient_floor_color", Color("#090d11"))
	_seam_steam_mat.set_shader_parameter("light_response", 1.95)
	_seam_steam_mat.set_shader_parameter("wrap_amount", 0.88)
	_seam_steam_mat.set_shader_parameter("forward_scatter_strength", 1.25)
	_seam_steam_mat.set_shader_parameter("density_multiplier", 0.38)
	_seam_steam_mat.set_shader_parameter("max_alpha", 0.34)
	_seam_steam_mat.set_shader_parameter("depth_fade_distance", 0.35)
	_seam_steam_mat.set_shader_parameter("near_fade_start", 0.22)
	_seam_steam_mat.set_shader_parameter("near_fade_end", 0.85)
	_seam_steam_mat.set_shader_parameter("tex_scale", 0.90)
	_seam_steam_mat.set_shader_parameter("erosion_strength", 0.95)
	_owned_materials.append(_seam_steam_mat)

	_seam_steam_quad_mesh = QuadMesh.new()
	_seam_steam_quad_mesh.size = Vector2(0.24, 0.24)
	_seam_steam_quad_mesh.material = _seam_steam_mat

	var seam_scale_curve: Curve = Curve.new()
	seam_scale_curve.min_value = 0.0
	seam_scale_curve.max_value = 2.8
	seam_scale_curve.add_point(Vector2(0.0, 0.28))
	seam_scale_curve.add_point(Vector2(0.40, 1.15))
	seam_scale_curve.add_point(Vector2(1.0, 2.45))
	var seam_scale_tex: CurveTexture = CurveTexture.new()
	seam_scale_tex.curve = seam_scale_curve

	var seam_grad: Gradient = Gradient.new()
	seam_grad.offsets = PackedFloat32Array([0.0, 0.12, 0.55, 1.0])
	seam_grad.colors = PackedColorArray([
		Color(0.92, 0.96, 1.0, 0.0),
		Color(0.92, 0.96, 1.0, 0.72),
		Color(0.84, 0.90, 0.96, 0.38),
		Color(0.76, 0.84, 0.90, 0.0),
	])
	var seam_grad_tex: GradientTexture1D = GradientTexture1D.new()
	seam_grad_tex.gradient = seam_grad

	_seam_steam_process_mat = ParticleProcessMaterial.new()
	_seam_steam_process_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	_seam_steam_process_mat.emission_ring_axis = Vector3(0.0, 1.0, 0.0)
	_seam_steam_process_mat.emission_ring_height = 0.02
	_seam_steam_process_mat.emission_ring_radius = 0.118
	_seam_steam_process_mat.emission_ring_inner_radius = 0.095
	_seam_steam_process_mat.direction = Vector3(0.0, 1.0, 0.0)
	_seam_steam_process_mat.spread = 14.0
	_seam_steam_process_mat.initial_velocity_min = 0.36
	_seam_steam_process_mat.initial_velocity_max = 0.64
	_seam_steam_process_mat.gravity = Vector3(0.0, 0.055, 0.0)
	_seam_steam_process_mat.damping_min = 0.20
	_seam_steam_process_mat.damping_max = 0.34
	_seam_steam_process_mat.damping_curve = ch_damp_tex
	_seam_steam_process_mat.anim_offset_min = 0.0
	_seam_steam_process_mat.anim_offset_max = 1.0
	_seam_steam_process_mat.anim_speed_min = 0.0
	_seam_steam_process_mat.anim_speed_max = 0.0
	_seam_steam_process_mat.angular_velocity_min = 0.0
	_seam_steam_process_mat.angular_velocity_max = 0.0
	_seam_steam_process_mat.turbulence_enabled = true
	_seam_steam_process_mat.turbulence_noise_strength = 0.26
	_seam_steam_process_mat.turbulence_noise_scale = 2.6
	_seam_steam_process_mat.turbulence_influence_min = 0.05
	_seam_steam_process_mat.turbulence_influence_max = 0.16
	_seam_steam_process_mat.scale_min = 0.78
	_seam_steam_process_mat.scale_max = 1.25
	_seam_steam_process_mat.scale_curve = seam_scale_tex
	_seam_steam_process_mat.color_ramp = seam_grad_tex

	_seam_steam_particles = GPUParticles3D.new()
	_seam_steam_particles.name = "ChannelSeamSteam"
	_seam_steam_particles.position = Vector3(0.0, 0.014, 0.0)
	_seam_steam_particles.amount = 34
	_seam_steam_particles.lifetime = 3.8
	_seam_steam_particles.preprocess = 2.5
	_seam_steam_particles.fixed_fps = 60
	_seam_steam_particles.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	_seam_steam_particles.visibility_aabb = AABB(Vector3(-0.85, -0.05, -0.85), Vector3(1.70, 2.80, 1.70))
	_seam_steam_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_seam_steam_particles.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
	_seam_steam_particles.process_material = _seam_steam_process_mat
	_seam_steam_particles.draw_pass_1 = _seam_steam_quad_mesh
	_seam_steam_particles.emitting = false
	_seam_steam_particles.visible = false
	add_child(_seam_steam_particles)


func _build_shield_cap_assembly(
	cap_mesh: Mesh,
	cap_shader: Shader,
	base_cap_mat: ShaderMaterial,
	cyrillic_font: Font = null
) -> void:
	_cap_pivot = Node3D.new()
	_cap_pivot.name = "ShieldCapPivot"
	add_child(_cap_pivot)

	if base_cap_mat != null:
		_cap_mat = base_cap_mat.duplicate() as ShaderMaterial
	else:
		_cap_mat = ShaderMaterial.new()
		if cap_shader != null:
			_cap_mat.shader = cap_shader

	if _cap_mat != null:
		var id_hash: int = absi(channel_id.hash())
		var wear_seed: float = fposmod(float(id_hash % 10000) * 0.000137, 1.0)
		var chatter_phase: float = fposmod(float(absi(grid_coord.x * 73 + grid_coord.y * 139)) * 0.173, 1.0)
		_cap_mat.set_shader_parameter("use_instance_custom", false)
		_cap_mat.set_shader_parameter("single_category_code", CAP_SHADER_UNIFORM_FUEL_CODE)
		_cap_mat.set_shader_parameter("single_wear_seed", wear_seed)
		_cap_mat.set_shader_parameter("single_chatter_phase", chatter_phase)
		_cap_mat.set_shader_parameter("single_chatter_weight", 0.45)
		_owned_materials.append(_cap_mat)

	_cap_mesh_inst = MeshInstance3D.new()
	_cap_mesh_inst.name = "ShieldCapMesh"
	if cap_mesh != null:
		_cap_mesh_inst.mesh = cap_mesh
	else:
		var fallback_box: BoxMesh = BoxMesh.new()
		fallback_box.size = Vector3(0.246, 0.055, 0.246)
		_cap_mesh_inst.mesh = fallback_box
	_cap_mesh_inst.material_override = _cap_mat
	_cap_pivot.add_child(_cap_mesh_inst)
	_owned_mesh_insts.append(_cap_mesh_inst)

	_hover_overlay_mat = StandardMaterial3D.new()
	_hover_overlay_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_hover_overlay_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hover_overlay_mat.albedo_color = Color(1.0, 0.72, 0.18, 0.22)
	_hover_overlay_mat.emission_enabled = true
	_hover_overlay_mat.emission = Color("#ffb000")
	_hover_overlay_mat.emission_energy_multiplier = 0.85
	_owned_materials.append(_hover_overlay_mat)

	if channel_id == "24-41":
		var chalk_tick_mat: StandardMaterial3D = StandardMaterial3D.new()
		chalk_tick_mat.albedo_color = Color("#ff3b22")
		chalk_tick_mat.roughness = 0.92
		chalk_tick_mat.metallic = 0.0
		chalk_tick_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		chalk_tick_mat.emission_enabled = true
		chalk_tick_mat.emission = Color("#ff3b22")
		chalk_tick_mat.emission_energy_multiplier = 0.35
		_owned_materials.append(chalk_tick_mat)

		var tick_idx: int = 0
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				_add_box_part(
					_cap_pivot,
					"ChalkCornerTickH_%d" % tick_idx,
					Vector3(0.065, 0.003, 0.022),
					Vector3(sx * 0.0855, 0.015, sz * 0.107),
					chalk_tick_mat
				)
				_add_box_part(
					_cap_pivot,
					"ChalkCornerTickV_%d" % tick_idx,
					Vector3(0.022, 0.003, 0.065),
					Vector3(sx * 0.107, 0.015, sz * 0.0855),
					chalk_tick_mat
				)
				tick_idx += 1

		var chalk_lbl: Label3D = Label3D.new()
		chalk_lbl.name = "SpentTargetChalkStencil"
		chalk_lbl.text = "CH 24-41 • SPENT"
		if cyrillic_font != null:
			chalk_lbl.font = cyrillic_font
		chalk_lbl.font_size = 34
		chalk_lbl.pixel_size = 0.0014
		chalk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		chalk_lbl.width = 165.0
		chalk_lbl.shaded = true
		chalk_lbl.modulate = Color("#ff4d22")
		chalk_lbl.outline_size = 8
		chalk_lbl.outline_modulate = Color("#140907")
		chalk_lbl.position = Vector3(0.0, 0.017, 0.0)
		chalk_lbl.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		_cap_pivot.add_child(chalk_lbl)

	_interact_body = StaticBody3D.new()
	_interact_body.name = "ShieldCapInteractBody"
	_interact_body.collision_layer = 1 << 1
	_interact_body.collision_mask = 0
	_interact_body.set_meta("elena_channel_socket", self)
	_interact_body.set_meta("channel_id", channel_id)
	_cap_pivot.add_child(_interact_body)

	var col_shape: CollisionShape3D = CollisionShape3D.new()
	col_shape.name = "ShieldCapProxyBox"
	var box_shape: BoxShape3D = BoxShape3D.new()
	box_shape.size = Vector3(0.32, 0.16, 0.32)
	col_shape.shape = box_shape
	col_shape.position = Vector3(0.0, 0.06, 0.0)
	_interact_body.add_child(col_shape)


func set_channel_state(new_state: ChannelState, animate: bool = true) -> void:
	var prev_state: ChannelState = state
	state = new_state

	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
	_active_tween = null

	var target_xf: Transform3D = _get_target_cap_transform(new_state)

	if _cap_pivot != null:
		if animate and is_inside_tree():
			_active_tween = create_tween()
			if new_state == ChannelState.OPEN and prev_state != ChannelState.OPEN:
				var lift_rot: Vector3 = Vector3(0.0, PI * 0.5, 0.0)
				var lift_xf: Transform3D = Transform3D(Basis.from_euler(lift_rot), Vector3(0.0, 0.16, 0.0))
				_active_tween.tween_property(_cap_pivot, "transform", lift_xf, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				_active_tween.tween_property(_cap_pivot, "transform", target_xf, 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
			elif prev_state == ChannelState.OPEN and new_state != ChannelState.OPEN:
				var hover_rot: Vector3 = Vector3(0.0, PI * 0.5, 0.0)
				var hover_xf: Transform3D = Transform3D(Basis.from_euler(hover_rot), Vector3(0.0, 0.16, 0.0))
				_active_tween.tween_property(_cap_pivot, "transform", hover_xf, 0.44).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
				_active_tween.tween_property(_cap_pivot, "transform", target_xf, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			else:
				_active_tween.tween_property(_cap_pivot, "transform", target_xf, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			_cap_pivot.transform = target_xf

	var is_open: bool = (state == ChannelState.OPEN)
	if is_open:
		_bayonet_rotation_deg = 90.0
	elif state == ChannelState.LOCKED:
		_bayonet_rotation_deg = 0.0
	var show_cherenkov: bool = is_open and not _cherenkov_extinguished
	if _cherenkov_spot != null:
		_cherenkov_spot.visible = show_cherenkov
	if _cherenkov_omni != null:
		_cherenkov_omni.visible = show_cherenkov
	if _cherenkov_core_mesh != null:
		_cherenkov_core_mesh.visible = show_cherenkov
	if _cherenkov_particles != null:
		_cherenkov_particles.visible = show_cherenkov
		_cherenkov_particles.emitting = show_cherenkov
	set_vapor_shimmer_enabled(show_cherenkov)
	set_seam_steam_enabled(channel_id == "24-41" and not is_open and not _cherenkov_extinguished)


func _get_target_cap_transform(target_state: ChannelState) -> Transform3D:
	match target_state:
		ChannelState.LOCKED:
			return Transform3D.IDENTITY
		ChannelState.UNLOCKED:
			return Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.0, 0.024, 0.0))
		ChannelState.OPEN:
			if _use_stowed_transform:
				return _stowed_cap_transform
			return Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.28, 0.056, 0.22))
	return Transform3D.IDENTITY


func set_stowed_cap_transform(stowed_local_xf: Transform3D) -> void:
	_stowed_cap_transform = stowed_local_xf
	_use_stowed_transform = true
	if state == ChannelState.OPEN and _cap_pivot != null:
		if _active_tween != null and _active_tween.is_valid():
			_active_tween.kill()
			_active_tween = null
		_cap_pivot.transform = _stowed_cap_transform


func set_bayonet_rotation_deg(deg: float) -> void:
	_bayonet_rotation_deg = clampf(deg, 0.0, 90.0)
	if state == ChannelState.OPEN or _cap_pivot == null:
		return
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
		_active_tween = null
	var frac: float = _bayonet_rotation_deg / 90.0
	_cap_pivot.rotation_degrees = Vector3(0.0, _bayonet_rotation_deg, 0.0)
	_cap_pivot.position = Vector3(0.0, lerpf(0.0, 0.012, frac), 0.0)


func set_cherenkov_extinguished(extinguished: bool) -> void:
	_cherenkov_extinguished = extinguished
	var show_cherenkov: bool = (state == ChannelState.OPEN) and not _cherenkov_extinguished
	if _cherenkov_spot != null:
		_cherenkov_spot.visible = show_cherenkov
	if _cherenkov_omni != null:
		_cherenkov_omni.visible = show_cherenkov
	if _cherenkov_core_mesh != null:
		_cherenkov_core_mesh.visible = show_cherenkov
	if _cherenkov_particles != null:
		_cherenkov_particles.visible = show_cherenkov
		_cherenkov_particles.emitting = show_cherenkov
	set_vapor_shimmer_enabled(show_cherenkov)
	if extinguished:
		set_seam_steam_enabled(false)


func set_vapor_shimmer_enabled(enabled: bool) -> void:
	_vapor_shimmer_enabled = enabled
	if _vapor_particles != null:
		_vapor_particles.visible = enabled
		_vapor_particles.emitting = enabled


func set_seam_steam_enabled(enabled: bool) -> void:
	if _seam_steam_particles != null:
		_seam_steam_particles.visible = enabled
		_seam_steam_particles.emitting = enabled


func get_interact_body() -> StaticBody3D:
	return _interact_body


func set_cap_visible(is_visible: bool) -> void:
	if is_instance_valid(_cap_pivot):
		_cap_pivot.visible = is_visible


func get_cap_mesh_resource() -> Mesh:
	if is_instance_valid(_cap_mesh_inst):
		return _cap_mesh_inst.mesh
	return null


func get_cap_material() -> Material:
	return _cap_mat


func set_hover_highlight(active: bool) -> void:
	_hover_highlighted = active
	if _cap_mesh_inst != null:
		_cap_mesh_inst.material_overlay = _hover_overlay_mat if active else null


func get_proximity_radiation(probe_world_pos: Vector3) -> float:
	if state != ChannelState.OPEN:
		return 0.0
	var rad_pos: Vector3 = get_radiation_world_pos()
	var dist: float = rad_pos.distance_to(probe_world_pos)
	const PROXIMITY_RADIUS_M: float = 6.5
	if dist >= PROXIMITY_RADIUS_M:
		return 0.0
	var norm: float = 1.0 - (dist / PROXIMITY_RADIUS_M)
	return 0.92 * (norm * norm)


func rattle_cap(strength: float) -> void:
	if state == ChannelState.OPEN or _cap_mesh_inst == null or not is_inside_tree():
		return
	var amp: float = clampf(strength, 0.0, 1.5) * 0.005
	if amp <= 0.0001:
		return
	if _rattle_tween != null and _rattle_tween.is_valid():
		_rattle_tween.kill()
	var tilt: float = clampf(strength, 0.0, 1.5) * 1.4
	_rattle_tween = create_tween()
	_rattle_tween.tween_property(_cap_mesh_inst, "position", Vector3(0.0, amp, 0.0), 0.045).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_rattle_tween.parallel().tween_property(_cap_mesh_inst, "rotation_degrees", Vector3(tilt, 0.0, -tilt * 0.7), 0.045)
	_rattle_tween.tween_property(_cap_mesh_inst, "position", Vector3.ZERO, 0.065).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_rattle_tween.parallel().tween_property(_cap_mesh_inst, "rotation_degrees", Vector3.ZERO, 0.065)


func is_unsealed() -> bool:
	return state != ChannelState.LOCKED


func get_radiation_world_pos() -> Vector3:
	if is_inside_tree():
		return to_global(Vector3(0.0, 0.04, 0.0))
	return position + Vector3(0.0, 0.04, 0.0)


func _add_box_part(
	parent: Node3D,
	node_name: String,
	size: Vector3,
	pos: Vector3,
	mat: Material
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	_owned_mesh_insts.append(mi)
	return mi


func _build_ball_seal_collar_mesh() -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile: Array[Vector2] = [
		Vector2(0.088, -0.022),
		Vector2(0.088, -0.008),
		Vector2(0.084, COLLAR_TOP_Y),
		Vector2(0.064, COLLAR_TOP_Y),
		Vector2(0.060, -0.008),
		Vector2(0.046, -0.008),
		Vector2(0.046, -0.140),
	]
	_st_add_lathe(st, profile, 32, true)
	var bot_profile: Array[Vector2] = [
		Vector2(0.046, -0.140),
		Vector2(0.064, -0.140),
		Vector2(0.064, -0.022),
		Vector2(0.088, -0.022),
	]
	_st_add_lathe(st, bot_profile, 32, false)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_hollow_tube_mesh(r_in: float, r_out: float, y_top: float, y_bot: float, segs: int) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile: Array[Vector2] = [
		Vector2(r_out, y_bot),
		Vector2(r_out, y_top - 0.004),
		Vector2(r_out - 0.002, y_top),
		Vector2(r_in + 0.002, y_top),
		Vector2(r_in, y_top - 0.004),
		Vector2(r_in, y_bot),
	]
	_st_add_lathe(st, profile, segs, true)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_cherenkov_core_mesh(r_core: float, y_top: float, y_bot: float, segs: int) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile: Array[Vector2] = [
		Vector2(r_core, y_top),
		Vector2(r_core, y_bot),
		Vector2(0.002, y_bot),
	]
	_st_add_lathe(st, profile, segs, false)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_square_bore_floor_mesh(half_outer: float, r_bore: float, y_pos: float, thickness: float) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs: int = 24
	var y_top: float = y_pos + thickness * 0.5
	for i: int in range(segs):
		var a0: float = TAU * float(i) / float(segs)
		var a1: float = TAU * float(i + 1) / float(segs)
		var p_in0: Vector3 = Vector3(cos(a0) * r_bore, y_top, sin(a0) * r_bore)
		var p_in1: Vector3 = Vector3(cos(a1) * r_bore, y_top, sin(a1) * r_bore)
		var p_out0: Vector3 = _project_square_edge(a0, half_outer, y_top)
		var p_out1: Vector3 = _project_square_edge(a1, half_outer, y_top)
		_st_add_oriented_quad(st, p_in0, p_out0, p_out1, p_in1, Vector3.UP)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _project_square_edge(angle: float, half_w: float, y_val: float) -> Vector3:
	var dx: float = cos(angle)
	var dz: float = sin(angle)
	var scale_f: float = half_w / maxf(absf(dx), absf(dz))
	return Vector3(dx * scale_f, y_val, dz * scale_f)


func _st_add_lathe(st: SurfaceTool, profile: Array[Vector2], segs: int, outward: bool) -> void:
	for pi: int in range(profile.size() - 1):
		var r0: float = profile[pi].x
		var y0: float = profile[pi].y
		var r1: float = profile[pi + 1].x
		var y1: float = profile[pi + 1].y
		var is_flat: bool = absf(y1 - y0) < 0.0005
		for si: int in range(segs):
			var a0: float = TAU * float(si) / float(segs)
			var a1: float = TAU * float(si + 1) / float(segs)
			var am: float = (a0 + a1) * 0.5
			var p00: Vector3 = Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var p10: Vector3 = Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var p11: Vector3 = Vector3(cos(a1) * r1, y1, sin(a1) * r1)
			var p01: Vector3 = Vector3(cos(a0) * r1, y1, sin(a0) * r1)
			var ref_n: Vector3 = Vector3.ZERO
			if is_flat:
				var up_sign: float = (1.0 if r1 > r0 else -1.0) if outward else (-1.0 if r1 > r0 else 1.0)
				ref_n = Vector3(0.0, up_sign, 0.0)
			else:
				ref_n = Vector3(cos(am), 0.0, sin(am)) * (1.0 if outward else -1.0)
			_st_add_oriented_quad(st, p00, p10, p11, p01, ref_n)


func _st_add_oriented_quad(st: SurfaceTool, v0: Vector3, v1: Vector3, v2: Vector3, v3: Vector3, ref_n: Vector3) -> void:
	_st_add_oriented_tri(st, v0, v2, v1, ref_n)
	_st_add_oriented_tri(st, v0, v3, v2, ref_n)


func _st_add_oriented_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ref_n: Vector3) -> void:
	var n: Vector3 = (c - a).cross(b - a)
	if n.dot(ref_n) >= 0.0:
		st.set_uv(Vector2(a.x * 2.0, a.z * 2.0))
		st.add_vertex(a)
		st.set_uv(Vector2(b.x * 2.0, b.z * 2.0))
		st.add_vertex(b)
		st.set_uv(Vector2(c.x * 2.0, c.z * 2.0))
		st.add_vertex(c)
	else:
		st.set_uv(Vector2(a.x * 2.0, a.z * 2.0))
		st.add_vertex(a)
		st.set_uv(Vector2(c.x * 2.0, c.z * 2.0))
		st.add_vertex(c)
		st.set_uv(Vector2(b.x * 2.0, b.z * 2.0))
		st.add_vertex(b)


func _create_soft_radial_texture(tex_size: int) -> ImageTexture:
	var img: Image = Image.create(tex_size, tex_size, false, Image.FORMAT_RGBA8)
	var half: float = float(tex_size - 1) * 0.5
	for y: int in range(tex_size):
		for x: int in range(tex_size):
			var dx: float = (float(x) - half) / half
			var dy: float = (float(y) - half) / half
			var dist: float = sqrt(dx * dx + dy * dy)
			var alpha: float = pow(clampf(1.0 - dist, 0.0, 1.0), 2.2)
			img.set_pixel(x, y, Color(0.85, 0.94, 1.0, alpha))
	return ImageTexture.create_from_image(img)
