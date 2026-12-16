class_name RBMKSpentFuelRig3D
extends Node3D

## Dynamic 3D rigging controller for both RBMK-1000 18-rod TVS Fuel Assemblies:
##   - _fresh_assembly: Bright un-irradiated U-235 assembly (zero Cherenkov glow)
##     staged in [F] Fresh Fuel Well -> hoisted into Cask Slot B -> indexed & lowered
##     into Channel 24-41 after spent rod extraction.
##   - _fuel_assembly: Irradiated spent assembly (heat-darkened stainless + #2b6eff
##     Cherenkov glow) extracted from CH 24-41 into Slot A (with hall radiation pulse
##     + turret beacon flash), then lowered into [P] Spent Fuel Pool rack with a
##     deep #2b6eff Cherenkov light surge, specular underwater boiling bubbles,
##     surface boil agitation/froth, and volumetric rising quench steam that boils
##     vigorously for 5 minutes (300s) before gradually slowing down and fading out
##     over 60 seconds (300..360s).

const PATH_FUEL_GLB: String = "res://assets/models/reactor/rbmk_spent_fuel_assembly.glb"
const PATH_STEAM_SHADER: String = "res://modules/turbine_hall/shaders/steam_plume_soft.gdshader"
const PATH_BUBBLE_SHADER: String = "res://modules/reactor_hall/shaders/pool_boil_bubble.gdshader"

const FRESH_WELL_GRAPPLE_WORLD_Y: float = 0.96
const CORE_GRAPPLE_WORLD_Y: float = 0.02
const CASK_STOWED_WORLD_Y: float = 5.75
const POOL_GRAPPLE_WORLD_Y: float = 0.25
const POOL_WATER_SURFACE_Y: float = -0.45
const RADIATION_PULSE_PEAK: float = 0.85
const RADIATION_PULSE_DECAY_SEC: float = 1.65

const POOL_ENTRY_SURGE_SEC: float = 5.0
const POOL_ACTIVE_BOIL_SEC: float = 300.0
const POOL_COOLDOWN_FADEOUT_SEC: float = 60.0
const POOL_TOTAL_THERMAL_SEC: float = POOL_ACTIVE_BOIL_SEC + POOL_COOLDOWN_FADEOUT_SEC
const POOL_DRAIN_GRACE_SEC: float = 9.0
const CHERENKOV_PEAK_ENERGY: float = 26.0
const CHERENKOV_COOLED_ENERGY: float = 14.0
const POOL_FOG_PEAK_DENSITY: float = 0.082
const POOL_RACK_BAYS: Array[Vector3] = [
	Vector3(9.55, POOL_GRAPPLE_WORLD_Y, -54.50 + RBMKRefuelState.HALL_Z_SHIFT),
	Vector3(9.55, POOL_GRAPPLE_WORLD_Y, -55.35 + RBMKRefuelState.HALL_Z_SHIFT),
	Vector3(10.35, POOL_GRAPPLE_WORLD_Y, -54.50 + RBMKRefuelState.HALL_Z_SHIFT),
	Vector3(10.35, POOL_GRAPPLE_WORLD_Y, -55.35 + RBMKRefuelState.HALL_Z_SHIFT),
]

var _state: RBMKRefuelState = null
var _gantry: Node3D = null
var _snout_mount: Node3D = null
var _pool_root: Node3D = null
var _fresh_well_root: Node3D = null
var _mats: Dictionary = {}

var _fuel_assembly: Node3D = null
var _fresh_assembly: Node3D = null
var _turret_beacon_light: OmniLight3D = null
var _turret_beacon_base_energy: float = 1.8

var _pulse_active: bool = false
var _pulse_triggered_for_cycle: bool = false
var _rod_latched_in_core: bool = false
var _fresh_latched_in_well: bool = false
var _pulse_elapsed: float = 0.0
var _immersion_vfx_ignited: bool = false
var _parked_in_pool: bool = false
var _submerged_pool_rods: Dictionary = {}  # channel_id -> Node3D
var _submerged_order: Array[String] = []
var _last_ignited_channel_id: String = ""

var _boil_active: bool = false
var _boil_elapsed_sec: float = 0.0
var _boil_intensity: float = 0.0

var _cherenkov_surge_light: OmniLight3D = null
var _surge_tween: Tween = null
var _pool_water_mat: ShaderMaterial = null
var _pool_haze_fog_mat: Material = null
var _pool_haze_fog_vol: FogVolume = null

var _bubble_particles: GPUParticles3D = null
var _bubble_process_mat: ParticleProcessMaterial = null
var _bubble_quad_mesh: QuadMesh = null
var _bubble_mat: ShaderMaterial = null

var _froth_particles: GPUParticles3D = null
var _froth_process_mat: ParticleProcessMaterial = null
var _froth_quad_mesh: QuadMesh = null
var _froth_mat: StandardMaterial3D = null
var _froth_tex: GradientTexture2D = null

var _steam_particles: GPUParticles3D = null
var _steam_process_mat: ParticleProcessMaterial = null
var _steam_quad_mesh: QuadMesh = null
var _steam_mat: ShaderMaterial = null

var _owned_materials: Array[Material] = []


func _exit_tree() -> void:
	_disconnect_state_signals()
	_cleanup_resources()


func _disconnect_state_signals() -> void:
	if _state == null:
		return
	if _state.stage_changed.is_connected(_on_stage_changed):
		_state.stage_changed.disconnect(_on_stage_changed)
	if _state.crane_pose_changed.is_connected(_on_crane_pose_changed):
		_state.crane_pose_changed.disconnect(_on_crane_pose_changed)
	if _state.cask_slots_changed.is_connected(_on_cask_slots_changed):
		_state.cask_slots_changed.disconnect(_on_cask_slots_changed)
	if _state.rod_submerged_completed.is_connected(_on_rod_submerged_completed):
		_state.rod_submerged_completed.disconnect(_on_rod_submerged_completed)
	if _state.cycle_reset.is_connected(_on_cycle_reset):
		_state.cycle_reset.disconnect(_on_cycle_reset)
	if _state.state_reset.is_connected(_on_state_reset):
		_state.state_reset.disconnect(_on_state_reset)


func _cleanup_resources() -> void:
	if _surge_tween != null and _surge_tween.is_valid():
		_surge_tween.kill()
	_surge_tween = null

	if _pool_water_mat != null:
		_pool_water_mat.set_shader_parameter("boil_intensity", 0.0)
	_pool_water_mat = null

	if _pool_haze_fog_mat != null:
		_set_pool_fog_density(0.0)
	_pool_haze_fog_mat = null
	_pool_haze_fog_vol = null

	if is_instance_valid(_bubble_particles):
		_bubble_particles.emitting = false
		_bubble_particles.process_material = null
		_bubble_particles.draw_pass_1 = null
	_bubble_particles = null

	if is_instance_valid(_froth_particles):
		_froth_particles.emitting = false
		_froth_particles.process_material = null
		_froth_particles.draw_pass_1 = null
	_froth_particles = null

	if is_instance_valid(_steam_particles):
		_steam_particles.emitting = false
		_steam_particles.process_material = null
		_steam_particles.draw_pass_1 = null
	_steam_particles = null

	if _bubble_quad_mesh != null:
		_bubble_quad_mesh.material = null
	_bubble_quad_mesh = null
	_bubble_process_mat = null
	_bubble_mat = null

	if _froth_quad_mesh != null:
		_froth_quad_mesh.material = null
	_froth_quad_mesh = null
	_froth_process_mat = null
	if _froth_mat != null:
		_froth_mat.albedo_texture = null
	_froth_mat = null
	_froth_tex = null

	if _steam_quad_mesh != null:
		_steam_quad_mesh.material = null
	_steam_quad_mesh = null
	_steam_process_mat = null
	_steam_mat = null

	_boil_active = false
	_boil_elapsed_sec = 0.0
	_boil_intensity = 0.0

	_owned_materials.clear()
	_clear_submerged_pool_rods()
	_last_ignited_channel_id = ""
	_cherenkov_surge_light = null
	_fuel_assembly = null
	_fresh_assembly = null
	_turret_beacon_light = null
	_snout_mount = null
	_gantry = null
	_pool_root = null
	_fresh_well_root = null
	_state = null
	_mats.clear()


func setup(
	p_state: RBMKRefuelState,
	p_gantry: Node3D,
	p_pool_root: Node3D,
	p_mats: Dictionary,
	p_fresh_well_root: Node3D = null
) -> void:
	_disconnect_state_signals()
	_cleanup_resources()

	_state = p_state
	_gantry = p_gantry
	_pool_root = p_pool_root
	_mats = p_mats.duplicate()
	_fresh_well_root = p_fresh_well_root

	_pulse_active = false
	_pulse_triggered_for_cycle = false
	_rod_latched_in_core = false
	_fresh_latched_in_well = false
	_pulse_elapsed = 0.0
	_immersion_vfx_ignited = false
	_parked_in_pool = false
	_boil_active = false
	_boil_elapsed_sec = 0.0
	_boil_intensity = 0.0

	_snout_mount = _resolve_snout_mount(_gantry)
	_turret_beacon_light = _resolve_turret_beacon_light(_gantry)
	if _turret_beacon_light != null:
		_turret_beacon_base_energy = _turret_beacon_light.light_energy

	_resolve_pool_surface_bindings()
	_spawn_fuel_assemblies()
	_build_pool_immersion_vfx()

	if _state != null:
		_state.stage_changed.connect(_on_stage_changed)
		_state.crane_pose_changed.connect(_on_crane_pose_changed)
		_state.cask_slots_changed.connect(_on_cask_slots_changed)
		_state.rod_submerged_completed.connect(_on_rod_submerged_completed)
		_state.cycle_reset.connect(_on_cycle_reset)
		_state.state_reset.connect(_on_state_reset)
		_sync_fuel_pose_from_state()


func get_submerged_pool_rod_count() -> int:
	return _submerged_pool_rods.size()


func get_submerged_pool_rods() -> Dictionary:
	return _submerged_pool_rods.duplicate()


func get_submerged_pool_rod_world_pos(channel_id: String) -> Vector3:
	if _submerged_pool_rods.has(channel_id):
		var nd: Node3D = _submerged_pool_rods[channel_id] as Node3D
		if is_instance_valid(nd):
			return nd.global_position if nd.is_inside_tree() else nd.position
	return Vector3.ZERO


func get_next_pool_rack_world_pos(channel_id: String) -> Vector3:
	var existing: Vector3 = get_submerged_pool_rod_world_pos(channel_id)
	if existing != Vector3.ZERO:
		return existing
	var rack_idx: int = _submerged_order.size() % POOL_RACK_BAYS.size()
	return POOL_RACK_BAYS[rack_idx]


func _clear_submerged_pool_rods() -> void:
	for k: Variant in _submerged_pool_rods.keys():
		var nd: Node3D = _submerged_pool_rods[k] as Node3D
		if is_instance_valid(nd):
			if nd.get_parent() != null:
				nd.get_parent().remove_child(nd)
			nd.queue_free()
	_submerged_pool_rods.clear()
	_submerged_order.clear()


func get_pool_boil_elapsed() -> float:
	return _boil_elapsed_sec


func get_pool_boil_intensity() -> float:
	return _boil_intensity


func is_pool_boil_active() -> bool:
	return _boil_active


func is_pool_steam_emitting() -> bool:
	return is_instance_valid(_steam_particles) and _steam_particles.emitting


func is_pool_bubbles_emitting() -> bool:
	return is_instance_valid(_bubble_particles) and _bubble_particles.emitting


func qa_set_pool_boil_elapsed(elapsed_sec: float) -> void:
	if not _immersion_vfx_ignited:
		_ignite_pool_immersion(false)
	_boil_elapsed_sec = maxf(elapsed_sec, 0.0)
	_boil_active = _boil_elapsed_sec < (POOL_TOTAL_THERMAL_SEC + POOL_DRAIN_GRACE_SEC)
	_update_pool_boil_vfx()


func _resolve_pool_surface_bindings() -> void:
	_pool_water_mat = null
	_pool_haze_fog_mat = null
	if _pool_root == null:
		return
	var water_mi: MeshInstance3D = _pool_root.get_node_or_null("PoolWaterSurface") as MeshInstance3D
	if water_mi != null and water_mi.material_override is ShaderMaterial:
		_pool_water_mat = water_mi.material_override as ShaderMaterial
		var drop_world: Vector3 = RBMKRefuelState.POOL_DROP_WORLD
		_pool_water_mat.set_shader_parameter("boil_center_xz", Vector2(drop_world.x, drop_world.z))
		_pool_water_mat.set_shader_parameter("boil_intensity", 0.0)
	var fog_vol: FogVolume = _pool_root.get_node_or_null("PoolThermalHazeVolume") as FogVolume
	if fog_vol != null and (fog_vol.material is ShaderMaterial or fog_vol.material is FogMaterial):
		_pool_haze_fog_vol = fog_vol
		_pool_haze_fog_mat = fog_vol.material
		_set_pool_fog_density(0.0)


func _set_pool_fog_density(dens: float) -> void:
	if is_instance_valid(_pool_haze_fog_vol):
		_pool_haze_fog_vol.visible = dens > 0.0005
	if _pool_haze_fog_mat is ShaderMaterial:
		(_pool_haze_fog_mat as ShaderMaterial).set_shader_parameter("base_density", dens)
	elif _pool_haze_fog_mat is FogMaterial:
		(_pool_haze_fog_mat as FogMaterial).density = dens


func _resolve_snout_mount(gantry_node: Node3D) -> Node3D:
	if gantry_node == null:
		return null
	if gantry_node.has_method("get_snout_mount"):
		var res: Variant = gantry_node.call("get_snout_mount")
		if res is Node3D:
			return res as Node3D
	for candidate_name: String in ["snout_mount", "SnoutMount", "RZM_SnoutSkirtAssembly"]:
		var found: Node = gantry_node.find_child(candidate_name, true, false)
		if found is Node3D:
			return found as Node3D
	return gantry_node


func _resolve_turret_beacon_light(gantry_node: Node3D) -> OmniLight3D:
	if gantry_node == null:
		return null
	var beacon_node: Node = gantry_node.find_child("RZMTurretBeacon", true, false)
	if beacon_node is OmniLight3D:
		return beacon_node as OmniLight3D
	if beacon_node != null:
		for ch: Node in beacon_node.get_children():
			if ch is OmniLight3D:
				return ch as OmniLight3D
	return null


func _spawn_fuel_assemblies() -> void:
	var packed: PackedScene = load(PATH_FUEL_GLB) as PackedScene
	var mount_parent: Node3D = _snout_mount if _snout_mount != null else self

	if packed != null:
		_fuel_assembly = packed.instantiate() as Node3D
		_fuel_assembly.name = "RBMKSpentFuelAssembly_24_41"
	else:
		push_error("[RBMKSpentFuelRig3D] Failed to load %s" % PATH_FUEL_GLB)
		_fuel_assembly = Node3D.new()
		_fuel_assembly.name = "RBMKSpentFuelAssembly_24_41"

	_apply_spent_fuel_materials(_fuel_assembly)
	mount_parent.add_child(_fuel_assembly)
	_fuel_assembly.visible = false

	if packed != null:
		_fresh_assembly = packed.instantiate() as Node3D
		_fresh_assembly.name = "RBMKFreshFuelAssembly_24_41"
	else:
		_fresh_assembly = Node3D.new()
		_fresh_assembly.name = "RBMKFreshFuelAssembly_24_41"

	_apply_fresh_fuel_materials(_fresh_assembly)
	mount_parent.add_child(_fresh_assembly)
	_fresh_assembly.visible = true


func _apply_spent_fuel_materials(root_node: Node) -> void:
	var mat_stainless: Material = _pick_mat(
		["spent_stainless", "stainless_dark"],
		Color("#687075"),
		0.85,
		0.42,
		Color.BLACK,
		0.0
	)
	var mat_dark_steel: Material = _pick_mat(
		["dark_steel", "mat_dark_steel"],
		Color("#181c20"),
		0.85,
		0.46,
		Color.BLACK,
		0.0
	)
	var mat_cherenkov: Material = _pick_mat(
		["cherenkov_fuel", "mat_cherenkov_fuel"],
		Color("#1f4566"),
		0.56,
		0.30,
		Color("#2b6eff"),
		2.3
	)
	_apply_mat_recursive(root_node, mat_stainless, mat_dark_steel, mat_cherenkov)


func _apply_fresh_fuel_materials(root_node: Node) -> void:
	var mat_fresh_stainless: Material = _pick_mat(
		["fresh_stainless", "stainless", "stainless_steel", "mat_stainless_steel"],
		Color("#c4cdd2"),
		0.92,
		0.22,
		Color.BLACK,
		0.0
	)
	var mat_fresh_dark: Material = _pick_mat(
		["fresh_dark_steel"],
		Color("#2e353b"),
		0.88,
		0.34,
		Color.BLACK,
		0.0
	)
	var mat_fresh_zirc: Material = _pick_mat(
		["fresh_zirconium"],
		Color("#92a3b0"),
		0.84,
		0.28,
		Color.BLACK,
		0.0
	)
	_apply_mat_recursive(root_node, mat_fresh_stainless, mat_fresh_dark, mat_fresh_zirc)


func _apply_mat_recursive(
	node: Node,
	mat_stainless: Material,
	mat_dark_steel: Material,
	mat_fuel_pins: Material
) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				var mn: String = sm.resource_name.to_lower() if sm != null else ""
				if mn.contains("cherenkov") or mn.contains("fuel"):
					mi.set_surface_override_material(si, mat_fuel_pins)
				elif mn.contains("dark"):
					mi.set_surface_override_material(si, mat_dark_steel)
				else:
					mi.set_surface_override_material(si, mat_stainless)
	for child: Node in node.get_children():
		_apply_mat_recursive(child, mat_stainless, mat_dark_steel, mat_fuel_pins)


func _pick_mat(
	keys: Array[String],
	albedo: Color,
	metallic: float,
	roughness: float,
	emission_col: Color,
	emission_energy: float
) -> Material:
	for k: String in keys:
		if _mats.has(k):
			var candidate: Variant = _mats.get(k)
			if candidate is Material:
				return candidate as Material
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.metallic = metallic
	mat.roughness = roughness
	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission_col
		mat.emission_energy_multiplier = emission_energy
	_owned_materials.append(mat)
	return mat


func _build_pool_immersion_vfx() -> void:
	var pool_anchor_parent: Node3D = _pool_root if _pool_root != null else self
	var drop_world: Vector3 = RBMKRefuelState.POOL_DROP_WORLD

	_cherenkov_surge_light = OmniLight3D.new()
	_cherenkov_surge_light.name = "PoolCherenkovSurgeOmni"
	_cherenkov_surge_light.light_color = Color("#2b6eff")
	_cherenkov_surge_light.light_energy = 0.0
	_cherenkov_surge_light.omni_range = 10.5
	_cherenkov_surge_light.omni_attenuation = 1.35
	_cherenkov_surge_light.shadow_enabled = false
	_cherenkov_surge_light.light_volumetric_fog_energy = 3.8
	_cherenkov_surge_light.visible = false
	pool_anchor_parent.add_child(_cherenkov_surge_light)
	_set_node_world_pos(_cherenkov_surge_light, Vector3(drop_world.x, -1.65, drop_world.z))

	# 1. Specular Hollow-Center Underwater Boiling & Radiolysis Bubbles (clipped cleanly at water Y = -0.45m!)
	var bubble_sh: Shader = load(PATH_BUBBLE_SHADER) as Shader
	_bubble_mat = ShaderMaterial.new()
	_bubble_mat.shader = bubble_sh
	_bubble_mat.render_priority = 0
	_bubble_mat.set_shader_parameter("bubble_rim_color", Color("#64b4ff"))
	_bubble_mat.set_shader_parameter("bubble_glint_color", Color("#e6f6ff"))
	_bubble_mat.set_shader_parameter("water_surface_y", POOL_WATER_SURFACE_Y)
	_bubble_mat.set_shader_parameter("bubble_opacity", 0.88)
	_bubble_mat.set_shader_parameter("wobble_amplitude", 0.05)
	_owned_materials.append(_bubble_mat)

	_bubble_quad_mesh = QuadMesh.new()
	_bubble_quad_mesh.size = Vector2(0.072, 0.072)
	_bubble_quad_mesh.material = _bubble_mat

	var bubble_scale_curve: Curve = Curve.new()
	bubble_scale_curve.min_value = 0.0
	bubble_scale_curve.max_value = 1.4
	bubble_scale_curve.add_point(Vector2(0.0, 0.42))
	bubble_scale_curve.add_point(Vector2(0.45, 0.96))
	bubble_scale_curve.add_point(Vector2(0.92, 1.25))
	bubble_scale_curve.add_point(Vector2(1.0, 0.0))
	var bubble_scale_tex: CurveTexture = CurveTexture.new()
	bubble_scale_tex.curve = bubble_scale_curve

	var bubble_grad: Gradient = Gradient.new()
	bubble_grad.offsets = PackedFloat32Array([0.0, 0.10, 0.82, 1.0])
	bubble_grad.colors = PackedColorArray([
		Color(0.68, 0.88, 1.0, 0.0),
		Color(0.78, 0.94, 1.0, 0.95),
		Color(0.86, 0.96, 1.0, 0.88),
		Color(0.92, 0.98, 1.0, 0.0),
	])
	var bubble_grad_tex: GradientTexture1D = GradientTexture1D.new()
	bubble_grad_tex.gradient = bubble_grad

	_bubble_process_mat = ParticleProcessMaterial.new()
	_bubble_process_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	_bubble_process_mat.emission_ring_axis = Vector3(0.0, 1.0, 0.0)
	_bubble_process_mat.emission_ring_height = 1.45
	_bubble_process_mat.emission_ring_radius = 0.25
	_bubble_process_mat.emission_ring_inner_radius = 0.04
	_bubble_process_mat.direction = Vector3(0.0, 1.0, 0.0)
	_bubble_process_mat.spread = 11.0
	_bubble_process_mat.initial_velocity_min = 0.85
	_bubble_process_mat.initial_velocity_max = 1.65
	_bubble_process_mat.gravity = Vector3(0.0, 0.28, 0.0)
	_bubble_process_mat.damping_min = 0.0
	_bubble_process_mat.damping_max = 0.0
	_bubble_process_mat.anim_offset_min = 0.0
	_bubble_process_mat.anim_offset_max = 1.0
	_bubble_process_mat.anim_speed_min = 0.0
	_bubble_process_mat.anim_speed_max = 0.0
	_bubble_process_mat.turbulence_enabled = true
	_bubble_process_mat.turbulence_noise_strength = 0.30
	_bubble_process_mat.turbulence_noise_scale = 3.0
	_bubble_process_mat.turbulence_influence_min = 0.05
	_bubble_process_mat.turbulence_influence_max = 0.16
	_bubble_process_mat.scale_min = 0.42
	_bubble_process_mat.scale_max = 1.25
	_bubble_process_mat.scale_curve = bubble_scale_tex
	_bubble_process_mat.color_ramp = bubble_grad_tex

	_bubble_particles = GPUParticles3D.new()
	_bubble_particles.name = "PoolUnderwaterBubbles"
	_bubble_particles.amount = 230
	_bubble_particles.lifetime = 1.95
	_bubble_particles.fixed_fps = 60
	_bubble_particles.visibility_aabb = AABB(Vector3(-1.6, -1.6, -1.6), Vector3(3.2, 3.6, 3.2))
	_bubble_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bubble_particles.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
	_bubble_particles.process_material = _bubble_process_mat
	_bubble_particles.draw_pass_1 = _bubble_quad_mesh
	_bubble_particles.emitting = false
	_bubble_particles.visible = false
	pool_anchor_parent.add_child(_bubble_particles)
	_set_node_world_pos(_bubble_particles, Vector3(drop_world.x, -1.75, drop_world.z))

	# 2. Breaking Surface Boil Foam Rings directly on water surface (Y = -0.442m, sorted ABOVE water!)
	_froth_tex = _make_boil_ring_texture()
	_froth_mat = StandardMaterial3D.new()
	_froth_mat.render_priority = 2
	_froth_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_froth_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_froth_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_froth_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_froth_mat.vertex_color_use_as_albedo = true
	_froth_mat.albedo_color = Color(0.76, 0.92, 1.0, 0.74)
	_froth_mat.albedo_texture = _froth_tex
	_froth_mat.emission_enabled = true
	_froth_mat.emission = Color("#4aa4ff")
	_froth_mat.emission_energy_multiplier = 0.55
	_owned_materials.append(_froth_mat)

	_froth_quad_mesh = QuadMesh.new()
	_froth_quad_mesh.orientation = QuadMesh.FACE_Y
	_froth_quad_mesh.size = Vector2(0.46, 0.46)
	_froth_quad_mesh.material = _froth_mat

	var froth_scale_curve: Curve = Curve.new()
	froth_scale_curve.min_value = 0.0
	froth_scale_curve.max_value = 1.85
	froth_scale_curve.add_point(Vector2(0.0, 0.16))
	froth_scale_curve.add_point(Vector2(0.42, 0.94))
	froth_scale_curve.add_point(Vector2(1.0, 1.72))
	var froth_scale_tex: CurveTexture = CurveTexture.new()
	froth_scale_tex.curve = froth_scale_curve

	var froth_grad: Gradient = Gradient.new()
	froth_grad.offsets = PackedFloat32Array([0.0, 0.14, 0.58, 1.0])
	froth_grad.colors = PackedColorArray([
		Color(0.76, 0.92, 1.0, 0.0),
		Color(0.84, 0.96, 1.0, 0.72),
		Color(0.66, 0.86, 0.98, 0.34),
		Color(0.55, 0.78, 0.94, 0.0),
	])
	var froth_grad_tex: GradientTexture1D = GradientTexture1D.new()
	froth_grad_tex.gradient = froth_grad

	_froth_process_mat = ParticleProcessMaterial.new()
	_froth_process_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	_froth_process_mat.emission_ring_axis = Vector3(0.0, 1.0, 0.0)
	_froth_process_mat.emission_ring_height = 0.01
	_froth_process_mat.emission_ring_radius = 0.64
	_froth_process_mat.emission_ring_inner_radius = 0.02
	_froth_process_mat.direction = Vector3(0.0, 1.0, 0.0)
	_froth_process_mat.spread = 0.0
	_froth_process_mat.initial_velocity_min = 0.0
	_froth_process_mat.initial_velocity_max = 0.0
	_froth_process_mat.gravity = Vector3.ZERO
	_froth_process_mat.scale_min = 0.65
	_froth_process_mat.scale_max = 1.40
	_froth_process_mat.scale_curve = froth_scale_tex
	_froth_process_mat.color_ramp = froth_grad_tex

	_froth_particles = GPUParticles3D.new()
	_froth_particles.name = "PoolSurfaceBoilFroth"
	_froth_particles.amount = 72
	_froth_particles.lifetime = 1.15
	_froth_particles.fixed_fps = 30
	_froth_particles.visibility_aabb = AABB(Vector3(-1.6, -0.2, -1.6), Vector3(3.2, 0.6, 3.2))
	_froth_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_froth_particles.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
	_froth_particles.process_material = _froth_process_mat
	_froth_particles.draw_pass_1 = _froth_quad_mesh
	_froth_particles.emitting = false
	_froth_particles.visible = false
	pool_anchor_parent.add_child(_froth_particles)
	_set_node_world_pos(_froth_particles, Vector3(drop_world.x, POOL_WATER_SURFACE_Y + 0.008, drop_world.z))

	# 3. Real Forward+ light() Thermal Quench Steam rising from boiling pool surface (sorted ABOVE froth!)
	var steam_sh: Shader = load(PATH_STEAM_SHADER) as Shader
	var billow_tex: Texture2D = Sector84Volumetrics.load_steam_billow_tex()
	_steam_mat = ShaderMaterial.new()
	_steam_mat.shader = steam_sh
	_steam_mat.render_priority = 3
	if billow_tex != null:
		_steam_mat.set_shader_parameter("billow_tex", billow_tex)
	_steam_mat.set_shader_parameter("steam_color_core", Color("#c8e2f6"))
	_steam_mat.set_shader_parameter("steam_color_edge", Color("#5a8cc4"))
	_steam_mat.set_shader_parameter("ambient_floor_color", Color("#090d11"))
	_steam_mat.set_shader_parameter("light_response", 0.72)
	_steam_mat.set_shader_parameter("wrap_amount", 0.92)
	_steam_mat.set_shader_parameter("forward_scatter_strength", 0.95)
	_steam_mat.set_shader_parameter("density_multiplier", 0.44)
	_steam_mat.set_shader_parameter("max_alpha", 0.34)
	_steam_mat.set_shader_parameter("depth_fade_distance", 0.85)
	_steam_mat.set_shader_parameter("near_fade_start", 0.45)
	_steam_mat.set_shader_parameter("near_fade_end", 1.70)
	_steam_mat.set_shader_parameter("tex_scale", 0.76)
	_steam_mat.set_shader_parameter("erosion_strength", 0.92)
	_steam_mat.set_shader_parameter("radial_softness", 2.65)
	_owned_materials.append(_steam_mat)

	_steam_quad_mesh = QuadMesh.new()
	_steam_quad_mesh.size = Vector2(1.0, 1.0)
	_steam_quad_mesh.material = _steam_mat

	var steam_scale_curve: Curve = Curve.new()
	steam_scale_curve.min_value = 0.0
	steam_scale_curve.max_value = 3.8
	steam_scale_curve.add_point(Vector2(0.0, 0.48))
	steam_scale_curve.add_point(Vector2(0.20, 1.38))
	steam_scale_curve.add_point(Vector2(0.58, 2.45))
	steam_scale_curve.add_point(Vector2(1.0, 3.45))
	var steam_scale_tex: CurveTexture = CurveTexture.new()
	steam_scale_tex.curve = steam_scale_curve

	# Aerodynamic damping curve: decelerates initial quench updraft smoothly -> 0.0 so wisps NEVER freeze!
	var steam_damp_curve: Curve = Curve.new()
	steam_damp_curve.min_value = 0.0
	steam_damp_curve.max_value = 1.0
	steam_damp_curve.add_point(Vector2(0.0, 1.0))
	steam_damp_curve.add_point(Vector2(0.24, 0.0))
	steam_damp_curve.add_point(Vector2(1.0, 0.0))
	var steam_damp_tex: CurveTexture = CurveTexture.new()
	steam_damp_tex.curve = steam_damp_curve

	var steam_grad: Gradient = Gradient.new()
	steam_grad.offsets = PackedFloat32Array([0.0, 0.05, 0.32, 0.70, 1.0])
	steam_grad.colors = PackedColorArray([
		Color(0.88, 0.96, 1.0, 0.0),
		Color(0.94, 0.98, 1.0, 0.88),
		Color(0.86, 0.94, 0.99, 0.66),
		Color(0.76, 0.86, 0.94, 0.30),
		Color(0.66, 0.78, 0.88, 0.0),
	])
	var steam_grad_tex: GradientTexture1D = GradientTexture1D.new()
	steam_grad_tex.gradient = steam_grad

	_steam_process_mat = ParticleProcessMaterial.new()
	_steam_process_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	_steam_process_mat.emission_ring_axis = Vector3(0.0, 1.0, 0.0)
	_steam_process_mat.emission_ring_height = 0.14
	_steam_process_mat.emission_ring_radius = 0.52
	_steam_process_mat.emission_ring_inner_radius = 0.04
	_steam_process_mat.direction = Vector3(0.0, 1.0, 0.0)
	_steam_process_mat.spread = 9.0
	_steam_process_mat.initial_velocity_min = 1.05
	_steam_process_mat.initial_velocity_max = 1.70
	_steam_process_mat.gravity = Vector3(-0.025, 0.095, 0.015)
	_steam_process_mat.damping_min = 1.05
	_steam_process_mat.damping_max = 1.45
	_steam_process_mat.damping_curve = steam_damp_tex
	_steam_process_mat.anim_offset_min = 0.0
	_steam_process_mat.anim_offset_max = 1.0
	_steam_process_mat.anim_speed_min = 0.0
	_steam_process_mat.anim_speed_max = 0.0
	_steam_process_mat.angular_velocity_min = 0.0
	_steam_process_mat.angular_velocity_max = 0.0
	_steam_process_mat.turbulence_enabled = true
	_steam_process_mat.turbulence_noise_strength = 0.28
	_steam_process_mat.turbulence_noise_scale = 2.6
	_steam_process_mat.turbulence_noise_speed_random = 0.15
	_steam_process_mat.turbulence_influence_min = 0.03
	_steam_process_mat.turbulence_influence_max = 0.11
	_steam_process_mat.scale_min = 0.82
	_steam_process_mat.scale_max = 1.28
	_steam_process_mat.scale_curve = steam_scale_tex
	_steam_process_mat.color_ramp = steam_grad_tex

	_steam_particles = GPUParticles3D.new()
	_steam_particles.name = "PoolSurfaceQuenchSteam"
	_steam_particles.amount = 165
	_steam_particles.lifetime = 8.4
	_steam_particles.fixed_fps = 60
	_steam_particles.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	_steam_particles.visibility_aabb = AABB(Vector3(-4.5, -0.5, -4.5), Vector3(9.0, 9.5, 9.0))
	_steam_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_steam_particles.layers = Sector84Volumetrics.PARTICLE_VISUAL_LAYER
	_steam_particles.process_material = _steam_process_mat
	_steam_particles.draw_pass_1 = _steam_quad_mesh
	_steam_particles.emitting = false
	_steam_particles.visible = false
	pool_anchor_parent.add_child(_steam_particles)
	_set_node_world_pos(_steam_particles, Vector3(drop_world.x, POOL_WATER_SURFACE_Y + 0.03, drop_world.z))


func _set_node_world_pos(node: Node3D, world_pos: Vector3) -> void:
	if node == null:
		return
	var p3d: Node3D = node.get_parent() as Node3D
	if p3d != null and p3d.is_inside_tree():
		node.position = p3d.to_local(world_pos)
	else:
		node.position = world_pos


func _place_assembly_at_world_pos(assembly: Node3D, desired_world: Vector3) -> void:
	if not is_instance_valid(assembly):
		return
	var mount_parent: Node3D = assembly.get_parent() as Node3D
	if mount_parent != null and mount_parent.is_inside_tree():
		if _snout_mount != null and _snout_mount.is_inside_tree() and mount_parent == _snout_mount:
			var offset_xz: Vector3 = desired_world - Vector3(_snout_mount.global_position.x, 0.0, _snout_mount.global_position.z)
			assembly.position = Vector3(offset_xz.x, desired_world.y - _snout_mount.global_position.y, offset_xz.z)
		else:
			assembly.position = mount_parent.to_local(desired_world)
	else:
		assembly.position = desired_world


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _state == null:
		return

	if _pulse_active:
		_pulse_elapsed += delta
		var t_norm: float = clampf(_pulse_elapsed / RADIATION_PULSE_DECAY_SEC, 0.0, 1.0)
		var pulse_lvl: float = RADIATION_PULSE_PEAK * pow(1.0 - t_norm, 1.6)
		var pulse_pos: Vector3 = Vector3(_state.crane_world_x, 1.65, _state.crane_world_z)
		_state.set_radiation_pulse(pulse_lvl, pulse_pos)

		if is_instance_valid(_turret_beacon_light):
			var strobe: float = 0.5 + 0.5 * sin(_pulse_elapsed * 22.0)
			_turret_beacon_light.light_energy = _turret_beacon_base_energy + (16.5 * (1.0 - t_norm) * (0.4 + 0.6 * strobe))

		if t_norm >= 1.0:
			_pulse_active = false
			_state.set_radiation_pulse(0.0, pulse_pos)
			if is_instance_valid(_turret_beacon_light):
				_turret_beacon_light.light_energy = _turret_beacon_base_energy

	if _boil_active and delta > 0.0:
		_boil_elapsed_sec += delta
		_update_pool_boil_vfx()

	_sync_fuel_pose_from_state()


func _update_pool_boil_vfx() -> void:
	var raw_intensity: float = 0.0
	var emitting_now: bool = false
	var speed_mult: float = 1.0
	var entry_surge: float = 1.0

	if _boil_elapsed_sec < POOL_ACTIVE_BOIL_SEC:
		# 5-minute vigorous thermal boil with initial 5s plunge surge + subtle convective breathing
		emitting_now = true
		if _boil_elapsed_sec < POOL_ENTRY_SURGE_SEC:
			entry_surge = 1.0 + 0.30 * (1.0 - clampf(_boil_elapsed_sec / POOL_ENTRY_SURGE_SEC, 0.0, 1.0))
		var breathing: float = 1.0 + 0.06 * sin(_boil_elapsed_sec * 0.85) * cos(_boil_elapsed_sec * 0.43)
		raw_intensity = 1.0
		speed_mult = clampf(entry_surge * breathing, 0.90, 1.32)
	elif _boil_elapsed_sec < POOL_TOTAL_THERMAL_SEC:
		# 60-second gradual slowdown & fade-out (smooth cubic Hermite ease 1.0 -> 0.0)
		var fade_t: float = clampf((_boil_elapsed_sec - POOL_ACTIVE_BOIL_SEC) / POOL_COOLDOWN_FADEOUT_SEC, 0.0, 1.0)
		var rem: float = 1.0 - fade_t
		raw_intensity = rem * rem * (3.0 - 2.0 * rem)
		emitting_now = raw_intensity > 0.015
		speed_mult = lerpf(0.36, 1.0, raw_intensity)
	else:
		raw_intensity = 0.0
		emitting_now = false
		speed_mult = 0.36

	_boil_intensity = raw_intensity
	var keep_visible: bool = _boil_elapsed_sec < (POOL_TOTAL_THERMAL_SEC + POOL_DRAIN_GRACE_SEC)
	if not keep_visible:
		_boil_active = false

	var ratio: float = clampf(raw_intensity, 0.0, 1.0)
	if is_instance_valid(_bubble_particles):
		_bubble_particles.visible = keep_visible
		_bubble_particles.emitting = emitting_now
		_bubble_particles.amount_ratio = ratio
		_bubble_particles.speed_scale = speed_mult
	if _bubble_mat != null:
		_bubble_mat.set_shader_parameter("bubble_opacity", 0.88 * clampf(raw_intensity * 1.15, 0.0, 1.0))

	if is_instance_valid(_froth_particles):
		_froth_particles.visible = keep_visible
		_froth_particles.emitting = emitting_now
		_froth_particles.amount_ratio = ratio
		_froth_particles.speed_scale = speed_mult

	if is_instance_valid(_steam_particles):
		_steam_particles.visible = keep_visible
		_steam_particles.emitting = emitting_now
		_steam_particles.amount_ratio = ratio
		_steam_particles.speed_scale = speed_mult
	if _steam_mat != null:
		var steam_dens: float = 0.44 * entry_surge * pow(ratio, 0.85)
		_steam_mat.set_shader_parameter("density_multiplier", clampf(steam_dens, 0.0, 0.58))

	if _pool_water_mat != null:
		_pool_water_mat.set_shader_parameter("boil_intensity", clampf(raw_intensity * entry_surge, 0.0, 1.32))

	if _pool_haze_fog_mat != null:
		_set_pool_fog_density(POOL_FOG_PEAK_DENSITY * ratio)

	if is_instance_valid(_cherenkov_surge_light):
		if _boil_elapsed_sec >= POOL_ACTIVE_BOIL_SEC:
			if _surge_tween != null and _surge_tween.is_valid():
				_surge_tween.kill()
				_surge_tween = null
			_cherenkov_surge_light.light_energy = lerpf(CHERENKOV_COOLED_ENERGY, CHERENKOV_PEAK_ENERGY, ratio)
		elif _surge_tween == null or not _surge_tween.is_valid():
			_cherenkov_surge_light.light_energy = CHERENKOV_PEAK_ENERGY


func _reset_pool_immersion_vfx() -> void:
	_immersion_vfx_ignited = false
	_boil_active = false
	_boil_elapsed_sec = 0.0
	_boil_intensity = 0.0
	if _surge_tween != null and _surge_tween.is_valid():
		_surge_tween.kill()
	_surge_tween = null
	if is_instance_valid(_cherenkov_surge_light):
		_cherenkov_surge_light.light_energy = 0.0
		_cherenkov_surge_light.visible = false
	for gp: GPUParticles3D in [_bubble_particles, _froth_particles, _steam_particles]:
		if is_instance_valid(gp):
			gp.emitting = false
			gp.visible = false
			gp.amount_ratio = 1.0
			gp.speed_scale = 1.0
	if _pool_water_mat != null:
		_pool_water_mat.set_shader_parameter("boil_intensity", 0.0)
	if _pool_haze_fog_mat != null:
		_set_pool_fog_density(0.0)


func _on_stage_changed(new_stage: RBMKRefuelState.Stage) -> void:
	if new_stage == RBMKRefuelState.Stage.PLUG_LOCKED and not _state.rod_submerged:
		_pulse_active = false
		_pulse_triggered_for_cycle = false
		_rod_latched_in_core = false
		_fresh_latched_in_well = false
		_parked_in_pool = false
		if _submerged_pool_rods.is_empty():
			_reset_pool_immersion_vfx()
	_sync_fuel_pose_from_state()


func _on_cycle_reset(_channel_id: String) -> void:
	_pulse_active = false
	_pulse_triggered_for_cycle = false
	_rod_latched_in_core = false
	_fresh_latched_in_well = false
	_parked_in_pool = false
	_sync_fuel_pose_from_state()


func _on_state_reset() -> void:
	_pulse_active = false
	_pulse_triggered_for_cycle = false
	_rod_latched_in_core = false
	_fresh_latched_in_well = false
	_parked_in_pool = false
	_last_ignited_channel_id = ""
	_clear_submerged_pool_rods()
	_reset_pool_immersion_vfx()
	_sync_fuel_pose_from_state()


func _on_crane_pose_changed(_wx: float, _wz: float, _seal: float, _hoist: float) -> void:
	_sync_fuel_pose_from_state()


func _on_cask_slots_changed(_spent_loaded: bool, _fresh_loaded: bool) -> void:
	_sync_fuel_pose_from_state()


func _on_rod_submerged_completed(_channel_id: String) -> void:
	_ignite_pool_immersion(true, true)


func _sync_fuel_pose_from_state() -> void:
	if _state == null:
		return
	_sync_fresh_assembly_pose()
	_sync_spent_assembly_pose()


func _sync_fresh_assembly_pose() -> void:
	if not is_instance_valid(_fresh_assembly) or _state == null:
		return

	if _state.fresh_rod_inserted:
		_fresh_assembly.visible = false
		return

	var fresh_well_pos: Vector3 = _fresh_well_root.global_position if (_fresh_well_root != null and _fresh_well_root.is_inside_tree()) else RBMKRefuelState.FRESH_WELL_WORLD
	var fresh_show: bool = true
	var desired_world: Vector3 = Vector3(fresh_well_pos.x, FRESH_WELL_GRAPPLE_WORLD_Y, fresh_well_pos.z)

	if _state.fresh_rod_in_cask:
		if _state.stage == RBMKRefuelState.Stage.SPENT_EXTRACTED and _state.rod_in_cask:
			var insert_y: float = lerpf(CASK_STOWED_WORLD_Y, CORE_GRAPPLE_WORLD_Y, _state.hoist_norm)
			desired_world = Vector3(_state.crane_world_x, insert_y, _state.crane_world_z)
		else:
			desired_world = Vector3(_state.crane_world_x + 0.10, CASK_STOWED_WORLD_Y, _state.crane_world_z)
	else:
		# Staged upright inside [F] Fresh Fuel Well until hoisted into Slot B
		if _state.stage == RBMKRefuelState.Stage.FLOOR_READY and _state.grapple_extracting:
			if _state.hoist_norm >= 0.85:
				_fresh_latched_in_well = true
			if _fresh_latched_in_well:
				var lift_y: float = lerpf(CASK_STOWED_WORLD_Y, FRESH_WELL_GRAPPLE_WORLD_Y, _state.hoist_norm)
				desired_world = Vector3(_state.crane_world_x, lift_y, _state.crane_world_z)
		else:
			_fresh_latched_in_well = false
			if _fresh_well_root != null and _fresh_well_root.has_method("has_available_rod"):
				fresh_show = bool(_fresh_well_root.call("has_available_rod"))

	_fresh_assembly.visible = fresh_show
	_place_assembly_at_world_pos(_fresh_assembly, desired_world)


func _sync_spent_assembly_pose() -> void:
	if not is_instance_valid(_fuel_assembly) or _state == null:
		return

	if _state.rod_submerged or _state.stage in [
		RBMKRefuelState.Stage.CLOSEUP_REINSTALL_PLUG,
		RBMKRefuelState.Stage.CLOSEUP_RELOCK_PLUG,
		RBMKRefuelState.Stage.CLOSEUP_STOW_WRENCH,
		RBMKRefuelState.Stage.REFUEL_CYCLE_COMPLETE,
	]:
		_park_assembly_in_pool()
		_ignite_pool_immersion(false)
		return

	var target_world_y: float = CORE_GRAPPLE_WORLD_Y
	var should_show: bool = false

	match _state.stage:
		RBMKRefuelState.Stage.PLUG_LOCKED, RBMKRefuelState.Stage.FLOOR_READY, RBMKRefuelState.Stage.FRESH_LOADED, RBMKRefuelState.Stage.CORE_SEALED_EQUALIZING:
			should_show = false
			_rod_latched_in_core = false
			target_world_y = CORE_GRAPPLE_WORLD_Y
		RBMKRefuelState.Stage.CORE_READY_EXTRACT:
			if _state.hoist_norm >= 0.70:
				_rod_latched_in_core = true
			if _rod_latched_in_core:
				should_show = true
				target_world_y = lerpf(CASK_STOWED_WORLD_Y, CORE_GRAPPLE_WORLD_Y, _state.hoist_norm)
				if not _pulse_triggered_for_cycle and _state.hoist_norm < 0.85:
					_trigger_radiation_pulse()
			else:
				should_show = false
		RBMKRefuelState.Stage.SPENT_EXTRACTED, RBMKRefuelState.Stage.FRESH_INSERTED:
			should_show = true
			target_world_y = CASK_STOWED_WORLD_Y
			if not _pulse_triggered_for_cycle:
				_trigger_radiation_pulse()
		RBMKRefuelState.Stage.POOL_TRANSIT:
			should_show = true
			var drop_hoist: float = _state.hoist_norm if _state.is_aligned_to_pool() else 0.0
			target_world_y = lerpf(CASK_STOWED_WORLD_Y, POOL_GRAPPLE_WORLD_Y, drop_hoist)
			if _state.is_aligned_to_pool() and drop_hoist >= 0.68:
				_ignite_pool_immersion(true, _last_ignited_channel_id != _state.active_channel_id)
			if _state.is_aligned_to_pool() and drop_hoist >= 0.94:
				_state.set_rod_submerged(true)
				_park_assembly_in_pool()
				return

	_fuel_assembly.visible = should_show
	if not _parked_in_pool:
		var slot_x_off: float = -0.10 if (_state.stage == RBMKRefuelState.Stage.SPENT_EXTRACTED and _state.fresh_rod_in_cask) else 0.0
		var desired_world: Vector3 = Vector3(_state.crane_world_x + slot_x_off, target_world_y, _state.crane_world_z)
		_place_assembly_at_world_pos(_fuel_assembly, desired_world)


func _trigger_radiation_pulse() -> void:
	if _state == null:
		return
	_pulse_triggered_for_cycle = true
	_pulse_active = true
	_pulse_elapsed = 0.0
	var pulse_pos: Vector3 = Vector3(_state.crane_world_x, 1.65, _state.crane_world_z)
	_state.set_radiation_pulse(RADIATION_PULSE_PEAK, pulse_pos)


func _spawn_parked_pool_rod(channel_id: String, rack_world_pos: Vector3) -> Node3D:
	var pool_anchor_parent: Node3D = _pool_root if _pool_root != null else self
	var packed: PackedScene = load(PATH_FUEL_GLB) as PackedScene
	var rod_nd: Node3D = packed.instantiate() as Node3D if packed != null else Node3D.new()
	rod_nd.name = "RBMKSubmergedPoolRod_%s" % channel_id.replace("-", "_")
	_apply_spent_fuel_materials(rod_nd)
	pool_anchor_parent.add_child(rod_nd)
	_set_node_world_pos(rod_nd, rack_world_pos)
	rod_nd.visible = true
	return rod_nd


func _park_assembly_in_pool() -> void:
	var ch_id: String = _state.active_channel_id if _state != null else RBMKRefuelState.CHANNEL_ID_HERO
	if not _submerged_pool_rods.has(ch_id):
		var rack_idx: int = _submerged_order.size() % POOL_RACK_BAYS.size()
		var rack_pos: Vector3 = POOL_RACK_BAYS[rack_idx]
		var parked_rod: Node3D = _spawn_parked_pool_rod(ch_id, rack_pos)
		_submerged_pool_rods[ch_id] = parked_rod
		_submerged_order.append(ch_id)

	if is_instance_valid(_fuel_assembly):
		_fuel_assembly.visible = false
	_parked_in_pool = true

	if _state != null and _state.radiation_pulse_level > 0.0:
		_pulse_active = false
		_state.set_radiation_pulse(0.0, RBMKRefuelState.POOL_DROP_WORLD)
		if is_instance_valid(_turret_beacon_light):
			_turret_beacon_light.light_energy = _turret_beacon_base_energy


func _ignite_pool_immersion(animate_surge: bool, force_reignite: bool = false) -> void:
	var ch_id: String = _state.active_channel_id if _state != null else RBMKRefuelState.CHANNEL_ID_HERO
	if _immersion_vfx_ignited and not (force_reignite and (_boil_elapsed_sec > 15.0 or _last_ignited_channel_id != ch_id)):
		return
	_last_ignited_channel_id = ch_id
	_immersion_vfx_ignited = true
	_boil_active = true
	_boil_elapsed_sec = 0.0
	_boil_intensity = 1.0

	if _pool_water_mat == null or _pool_haze_fog_mat == null:
		_resolve_pool_surface_bindings()

	var drop_world: Vector3 = get_next_pool_rack_world_pos(ch_id)
	if drop_world == Vector3.ZERO:
		drop_world = RBMKRefuelState.POOL_DROP_WORLD
	if _pool_water_mat != null:
		_pool_water_mat.set_shader_parameter("boil_center_xz", Vector2(drop_world.x, drop_world.z))
	if is_instance_valid(_cherenkov_surge_light):
		_set_node_world_pos(_cherenkov_surge_light, Vector3(drop_world.x, -1.65, drop_world.z))
		_cherenkov_surge_light.visible = true
		if animate_surge and is_inside_tree():
			if _surge_tween != null and _surge_tween.is_valid():
				_surge_tween.kill()
			_cherenkov_surge_light.light_energy = 2.0
			_surge_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_surge_tween.tween_property(_cherenkov_surge_light, "light_energy", CHERENKOV_PEAK_ENERGY, 0.55)
		else:
			_cherenkov_surge_light.light_energy = CHERENKOV_PEAK_ENERGY

	if is_instance_valid(_bubble_particles):
		_set_node_world_pos(_bubble_particles, Vector3(drop_world.x, -1.75, drop_world.z))
	if is_instance_valid(_froth_particles):
		_set_node_world_pos(_froth_particles, Vector3(drop_world.x, POOL_WATER_SURFACE_Y + 0.008, drop_world.z))
	if is_instance_valid(_steam_particles):
		_set_node_world_pos(_steam_particles, Vector3(drop_world.x, POOL_WATER_SURFACE_Y + 0.03, drop_world.z))

	_update_pool_boil_vfx()


func _make_boil_ring_texture() -> GradientTexture2D:
	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.38, 0.68, 0.84, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.04),
		Color(1.0, 1.0, 1.0, 0.16),
		Color(1.0, 1.0, 1.0, 0.88),
		Color(0.86, 0.94, 1.0, 0.42),
		Color(0.80, 0.92, 1.0, 0.0),
	])
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 48
	tex.height = 48
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.gradient = grad
	return tex
