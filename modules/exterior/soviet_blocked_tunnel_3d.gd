class_name SovietBlockedTunnel3D
extends Node3D

## Blocked 1978/1984 Soviet Mountain Road Tunnel ("ТОННЕЛЬ №4") on the Western Highway Border.
## Instantiates the 575-part Blender 5.3 sculpted granite cliff + deep vaulted bore + rockslide +
## emergency roadblock GLB, applies world-space triplanar 2K Poly Haven CC0 rock shaders, mounts
## crisp parody roadblock signage, flickering dangling sodium bore light, subtle draft mist, and
## analytical Jolt BoxShape3D collision proxies (trimesh=0) + zero-leak _exit_tree() cleanup.

const TUNNEL_CENTER: Vector3 = Vector3(-1640.0, 4.40, -112.0)
const PATH_TUNNEL_GLB: String = "res://assets/models/exterior/soviet_blocked_tunnel_portal.glb"
const PATH_CLIFF_SHADER: String = "res://modules/exterior/shaders/tunnel_cliff_rock.gdshader"
const PATH_BURLAP_SHADER: String = "res://modules/exterior/shaders/weathered_burlap_sandbag.gdshader"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_NOISE_TEX: String = "res://modules/turbine_hall/materials/wet_floor_puddle_noise_512.png"

const PATH_CLIFF_DIFF: String = "res://assets/materials/polyhaven/cliff_side/cliff_side_diff_2k.png"
const PATH_CLIFF_NOR: String = "res://assets/materials/polyhaven/cliff_side/cliff_side_nor_gl_2k.png"
const PATH_CLIFF_ARM: String = "res://assets/materials/polyhaven/cliff_side/cliff_side_arm_2k.png"

const PATH_BOULDER_DIFF: String = "res://assets/materials/polyhaven/rock_boulder_cracked/rock_boulder_cracked_diff_2k.png"
const PATH_BOULDER_NOR: String = "res://assets/materials/polyhaven/rock_boulder_cracked/rock_boulder_cracked_nor_gl_2k.png"
const PATH_BOULDER_ARM: String = "res://assets/materials/polyhaven/rock_boulder_cracked/rock_boulder_cracked_arm_2k.png"

const PATH_SNOW2_DIFF: String = "res://assets/materials/polyhaven/snow_02/snow_02_diff_2k.png"
const PATH_SNOW2_NOR: String = "res://assets/materials/polyhaven/snow_02/snow_02_nor_gl_2k.png"
const PATH_SNOW2_ARM: String = "res://assets/materials/polyhaven/snow_02/snow_02_arm_2k.png"

const PATH_HESSIAN_DIFF: String = "res://assets/materials/polyhaven/hessian_230/hessian_230_diff_1k.png"
const PATH_HESSIAN_NOR: String = "res://assets/materials/polyhaven/hessian_230/hessian_230_nor_gl_1k.png"
const PATH_HESSIAN_ARM: String = "res://assets/materials/polyhaven/hessian_230/hessian_230_arm_1k.png"

const PATH_PLANKS_DIFF: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_diff_2k.png"
const PATH_PLANKS_NOR: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_nor_gl_2k.png"
const PATH_PLANKS_ARM: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_arm_2k.png"

const PATH_GREEN_RUST_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_RUST_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_RUST_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"

const PATH_RUST_PAINT_DIFF: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_diff_2k.png"
const PATH_RUST_PAINT_NOR: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_nor_gl_2k.png"
const PATH_RUST_PAINT_ARM: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_arm_2k.png"

const PATH_RUST3_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_diff_2k.png"
const PATH_RUST3_NOR: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_nor_gl_2k.png"
const PATH_RUST3_ARM: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_arm_2k.png"

const PATH_CONC08_DIFF: String = "res://assets/materials/polyhaven/concrete_wall_008/concrete_wall_008_diff_2k.png"
const PATH_CONC08_NOR: String = "res://assets/materials/polyhaven/concrete_wall_008/concrete_wall_008_nor_gl_2k.png"
const PATH_CONC08_ARM: String = "res://assets/materials/polyhaven/concrete_wall_008/concrete_wall_008_arm_2k.png"

const PATH_PRECAST_DIFF: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_diff_2k.png"
const PATH_PRECAST_NOR: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_nor_gl_2k.png"
const PATH_PRECAST_ARM: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_arm_2k.png"

const PATH_DIRTY_CONC_DIFF: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_diff_2k.png"
const PATH_DIRTY_CONC_NOR: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_nor_gl_2k.png"
const PATH_DIRTY_CONC_ARM: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_arm_2k.png"

const PATH_METAL2_DIFF: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_diff_2k.png"
const PATH_METAL2_NOR: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_METAL2_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"

const PATH_BARK_DIFF: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_diff_2k.png"
const PATH_BARK_NOR: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_nor_gl_2k.png"
const PATH_BARK_ARM: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_arm_2k.png"

var _shared_mats: Dictionary = {}
var _static_body: StaticBody3D = null
var _proxy_count: int = 0
var _facility_lights: Array[Dictionary] = []
var _hazard_beacons: Array[OmniLight3D] = []
var _dangling_bore_light: OmniLight3D = null
var _beacon_bulb_mat: StandardMaterial3D = null
var _flicker_bulb_mat: StandardMaterial3D = null
var _mist_particles: GPUParticles3D = null
var _mist_mat: StandardMaterial3D = null
var _owned_mats: Array[Material] = []
var _owned_shader_mats: Array[ShaderMaterial] = []
var _owned_textures: Array[Texture2D] = []
var _eng_font: Font = null
var _cyr_font: SystemFont = null
var _anim_time: float = 0.0


func setup_and_build(shared_mats: Dictionary) -> void:
	_shared_mats = shared_mats.duplicate()
	_rebuild_tunnel()


func _exit_tree() -> void:
	_facility_lights.clear()
	_hazard_beacons.clear()
	_dangling_bore_light = null
	_shared_mats.clear()
	if is_instance_valid(_mist_particles):
		_mist_particles.emitting = false
		_mist_particles.process_material = null
		_mist_particles.draw_pass_1 = null
	_mist_particles = null
	if _mist_mat != null:
		_mist_mat.albedo_texture = null
	_mist_mat = null
	for m: Material in _owned_mats:
		if m is StandardMaterial3D:
			var sm: StandardMaterial3D = m as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
			sm.metallic_texture = null
	for shm: ShaderMaterial in _owned_shader_mats:
		if shm != null:
			shm.set_shader_parameter("rock_albedo_tex", null)
			shm.set_shader_parameter("rock_normal_tex", null)
			shm.set_shader_parameter("rock_arm_tex", null)
			shm.set_shader_parameter("burlap_albedo_tex", null)
			shm.set_shader_parameter("burlap_normal_tex", null)
			shm.set_shader_parameter("burlap_arm_tex", null)
			shm.set_shader_parameter("snow_albedo_tex", null)
			shm.set_shader_parameter("snow_normal_tex", null)
			shm.set_shader_parameter("snow_arm_tex", null)
			shm.set_shader_parameter("noise_tex", null)
	_owned_shader_mats.clear()
	_owned_mats.clear()
	_owned_textures.clear()
	_beacon_bulb_mat = null
	_flicker_bulb_mat = null
	_static_body = null
	_eng_font = null
	_cyr_font = null


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_collision_proxy_count() -> int:
	return _proxy_count


func update_runtime(facility_mw: float, delta: float) -> void:
	_anim_time += delta
	var mw_scale: float = 1.0
	if facility_mw <= 0.5:
		mw_scale = 0.04
	elif facility_mw < 25.0:
		mw_scale = lerpf(0.28, 1.0, facility_mw / 25.0)
	for entry: Dictionary in _facility_lights:
		var lt: Light3D = entry.get("light") as Light3D
		var base_e: float = float(entry.get("base", 1.0))
		if is_instance_valid(lt):
			lt.light_energy = base_e * mw_scale

	# Realistic dying 1984 sodium ballast flicker on dangling interior bore lamp (deterministic in QA)
	var flk: float = 0.94
	if not GameState.qa_smoke_mode:
		var wave_a: float = sin(_anim_time * 13.7) * sin(_anim_time * 31.3)
		var stutter: float = 0.25 if wave_a > 0.68 else (0.58 if wave_a < -0.52 else 1.0)
		flk = (0.78 + 0.22 * sin(_anim_time * 6.4)) * stutter
	if is_instance_valid(_dangling_bore_light):
		_dangling_bore_light.light_energy = 10.5 * flk * mw_scale
	if _flicker_bulb_mat != null:
		_flicker_bulb_mat.emission_energy_multiplier = 3.2 * flk * mw_scale

	var pulse: float = 0.92 if GameState.qa_smoke_mode else (0.30 + 0.70 * (0.5 + 0.5 * sin(_anim_time * 4.8)))
	for bi: int in range(_hazard_beacons.size()):
		var b_lt: OmniLight3D = _hazard_beacons[bi]
		if is_instance_valid(b_lt):
			var phase_p: float = pulse if (bi % 2 == 0 or GameState.qa_smoke_mode) else (1.25 - pulse)
			b_lt.light_energy = 5.4 * clampf(phase_p, 0.15, 1.0)
	if _beacon_bulb_mat != null:
		_beacon_bulb_mat.emission_energy_multiplier = 2.6 * pulse


func _rebuild_tunnel() -> void:
	_facility_lights.clear()
	_hazard_beacons.clear()
	_dangling_bore_light = null
	_proxy_count = 0

	var mat_conc: Material = _shared_mats.get("concrete_dark") as Material
	if mat_conc == null:
		mat_conc = _make_std("TunnelConcDark", Color("#2a2c2b"), 0.0, 0.92)
	var mat_precast: Material = _shared_mats.get("precast_concrete") as Material
	if mat_precast == null:
		mat_precast = _make_std("TunnelPrecast", Color("#464947"), 0.0, 0.88)

	_static_body = StaticBody3D.new()
	_static_body.name = "BlockedTunnelStaticBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	# 1. Instantiate 575-Part Blender 5.3 Mountain Cliff Massif, Vaulted Bore, Rockslide & Roadblock
	var slot_map: Dictionary = _build_slot_map(mat_conc, mat_precast)
	if ResourceLoader.exists(PATH_TUNNEL_GLB):
		var ps: PackedScene = load(PATH_TUNNEL_GLB) as PackedScene
		if ps != null:
			var inst: Node3D = ps.instantiate() as Node3D
			if inst != null:
				inst.name = "SovietBlockedTunnelGLB"
				add_child(inst)
				_apply_slot_materials(inst, slot_map)

	# 2. Analytical Jolt BoxShape3D Proxies (trimesh=0, cleanly clear of Lada at -1614.2 & Player at -1609.2)
	for sz_s: float in [-1.0, 1.0]:
		var t_tag: String = "N" if sz_s < 0.0 else "S"
		_add_box_proxy("TunnelPierProxy_%s" % t_tag, Vector3(3.40, 9.60, 3.10), Vector3(5.40, 4.80, sz_s * 6.95))
		_add_box_proxy("TunnelWingProxy_%s" % t_tag, Vector3(7.40, 7.60, 1.80), Vector3(5.10, 3.80, sz_s * 10.60), Vector3(0.0, sz_s * -18.0, 0.0))
		_add_box_proxy("CliffFlankWallProxy_%s" % t_tag, Vector3(22.0, 16.0, 14.0), Vector3(2.00, 7.00, sz_s * 14.80))
	_add_box_proxy("TunnelHeaderProxy", Vector3(3.20, 4.20, 17.40), Vector3(5.40, 9.20, 0.0))
	# Rockslide & Concrete Jersey Barrier Row (cleanly stops vehicle/player without snagging)
	_add_box_proxy("TunnelRockslideProxy", Vector3(8.80, 6.40, 11.80), Vector3(5.20, 3.20, 0.0))
	_add_box_proxy("TunnelBarricadeProxy", Vector3(2.20, 1.45, 10.20), Vector3(11.45, 0.725, 0.0))
	# Parody Billboard Stand Proxy (tilted -18 deg at X=12.6, Z=-4.3)
	_add_box_proxy("ParodyBillboardProxy", Vector3(0.95, 4.10, 4.86), Vector3(12.60, 2.05, -4.30), Vector3(0.0, -18.0, 0.0))
	# South Floodlight Lattice Mast Proxy (X=13.8, Z=7.2)
	_add_box_proxy("FloodlightMastProxy", Vector3(0.95, 7.60, 0.95), Vector3(13.80, 3.80, 7.20))

	# 3. Crisp Flush Stenciled & Parody Signage
	# A) Portal Overhead Frieze Plaque (X=6.62, Y=8.48, Z=0.0 facing +X East -> rot_y = 90 deg)
	_add_flush_sign(
		self,
		"TunnelPortalFriezeSign",
		Vector3(6.62, 8.48, 0.0),
		Vector3(0.0, 90.0, 0.0),
		7.05,
		0.88,
		"TUNNEL No. 4  -  1978",
		"ТОННЕЛЬ №4  •  СЕКТОР 84  •  МИНАТОМЭНЕРГО",
		Color("#ffb000"),
		true
	)

	# B) Hero Illuminated Parody Roadblock Billboard (exact alignment with CAD board at X=12.6, Z=-4.3, yaw=-18 deg)
	var bmount: Node3D = Node3D.new()
	bmount.name = "ParodyBillboardMount"
	bmount.position = Vector3(12.60, 0.0, -4.30)
	bmount.rotation_degrees = Vector3(0.0, -18.0, 0.0)
	add_child(bmount)

	_add_flush_sign(
		bmount,
		"ParodyBoardHeader",
		Vector3(0.125, 3.68, 0.0),
		Vector3(0.0, 90.0, 0.0),
		4.54,
		0.30,
		"ROAD CLOSED  -  PLAN FULFILLED",
		"",
		Color("#e6dec3"),
		true
	)
	_add_flush_sign(
		bmount,
		"ParodyBoardManifesto",
		Vector3(0.105, 2.58, 0.0),
		Vector3(0.0, 90.0, 0.0),
		4.46,
		1.96,
		"ТОННЕЛЬ №4 ЗАКРЫТ — ПЛАНОВЫЙ РЕМОНТ",
		"REASON: MOUNTAIN DECIDED TO INSPECT ROAD.\nSTATUS: 100% SCHEDULED GEOLOGICAL EXERCISE.\nDETOUR: RETURN TO SHIFT. DO NOT LEAVE SECTOR 84.\nREOPENING: NEXT FIVE-YEAR PLAN (APPROX. 1991)",
		Color("#ffb000"),
		false
	)

	# C) Center-North Jersey Barrier Stencil (matching BarrierStencilPlate at X=11.38, Y=0.66, Z=-1.35, yaw=-3 deg)
	var jmount: Node3D = Node3D.new()
	jmount.name = "JerseyStencilMount"
	jmount.position = Vector3(11.38, 0.66, -1.35)
	jmount.rotation_degrees = Vector3(0.0, -3.0, 0.0)
	add_child(jmount)
	_add_flush_sign(
		jmount,
		"JerseyBarrierSign",
		Vector3(0.048, 0.0, 0.0),
		Vector3(0.0, 90.0, 0.0),
		1.82,
		0.42,
		"NO EXIT  -  SHIFT ACTIVE",
		"ВЫЕЗДА НЕТ  •  СМЕНА НЕ ОКОНЧЕНА",
		Color("#ffb000"),
		true
	)

	# 4. Dedicated Distance-Faded Night Chiaroscuro Lighting
	var board_lt: OmniLight3D = OmniLight3D.new()
	board_lt.name = "ParodyBillboardLampWash"
	board_lt.position = bmount.position + (Basis.from_euler(Vector3(0.0, deg_to_rad(-18.0), 0.0)) * Vector3(1.45, 3.65, 0.0))
	board_lt.light_color = Color("#ffcf86")
	board_lt.light_energy = 7.2
	board_lt.omni_range = 10.5
	board_lt.omni_attenuation = 1.20
	board_lt.shadow_enabled = false
	board_lt.distance_fade_enabled = true
	board_lt.distance_fade_begin = 260.0
	board_lt.distance_fade_length = 55.0
	add_child(board_lt)
	_facility_lights.append({"light": board_lt, "base": 7.2})

	# Warm sodium projector beam originating straight from South floodlight truss mast head (13.45, 7.62, 6.95)
	var arch_lt: SpotLight3D = SpotLight3D.new()
	arch_lt.name = "TunnelPortalArchFlood"
	arch_lt.light_color = Color("#ffb668")
	arch_lt.light_energy = 32.0
	arch_lt.spot_range = 38.0
	arch_lt.spot_angle = 68.0
	arch_lt.spot_attenuation = 1.12
	arch_lt.shadow_enabled = false
	arch_lt.distance_fade_enabled = true
	arch_lt.distance_fade_begin = 260.0
	arch_lt.distance_fade_length = 60.0
	add_child(arch_lt)
	arch_lt.look_at_from_position(Vector3(13.45, 7.62, 6.95), Vector3(5.5, 3.4, -0.4), Vector3.UP)
	_facility_lights.append({"light": arch_lt, "base": 32.0})

	var frieze_lt: OmniLight3D = OmniLight3D.new()
	frieze_lt.name = "TunnelPortalFriezeWash"
	frieze_lt.position = Vector3(8.8, 9.1, 0.0)
	frieze_lt.light_color = Color("#ffd38c")
	frieze_lt.light_energy = 11.5
	frieze_lt.omni_range = 16.0
	frieze_lt.omni_attenuation = 1.12
	frieze_lt.shadow_enabled = false
	frieze_lt.distance_fade_enabled = true
	frieze_lt.distance_fade_begin = 260.0
	frieze_lt.distance_fade_length = 55.0
	add_child(frieze_lt)
	_facility_lights.append({"light": frieze_lt, "base": 11.5})

	# Flickering dangling front bore sodium lamp + deeper vault glow silhouetting collapse debris
	_dangling_bore_light = OmniLight3D.new()
	_dangling_bore_light.name = "TunnelDanglingBoreLamp"
	_dangling_bore_light.position = Vector3(3.80, 5.45, -0.35)
	_dangling_bore_light.light_color = Color("#ff9632")
	_dangling_bore_light.light_energy = 10.5
	_dangling_bore_light.omni_range = 14.5
	_dangling_bore_light.omni_attenuation = 1.18
	_dangling_bore_light.shadow_enabled = false
	_dangling_bore_light.distance_fade_enabled = true
	_dangling_bore_light.distance_fade_begin = 230.0
	_dangling_bore_light.distance_fade_length = 50.0
	add_child(_dangling_bore_light)

	var bore_lt: OmniLight3D = OmniLight3D.new()
	bore_lt.name = "TunnelInteriorSodiumGlow"
	bore_lt.position = Vector3(-0.8, 5.1, 0.2)
	bore_lt.light_color = Color("#ff8a28")
	bore_lt.light_energy = 7.2
	bore_lt.omni_range = 16.5
	bore_lt.shadow_enabled = false
	bore_lt.distance_fade_enabled = true
	bore_lt.distance_fade_begin = 220.0
	bore_lt.distance_fade_length = 50.0
	add_child(bore_lt)
	_facility_lights.append({"light": bore_lt, "base": 7.2})

	for bi: int in range(2):
		var bx: float = 12.25 if bi == 0 else 12.35
		var bz: float = -0.45 if bi == 0 else 2.65
		var hb: OmniLight3D = OmniLight3D.new()
		hb.name = "RoadblockHazardBeacon_%d" % bi
		hb.position = Vector3(bx, 1.44, bz)
		hb.light_color = Color("#ff8a14")
		hb.light_energy = 5.4
		hb.omni_range = 9.5
		hb.omni_attenuation = 1.45
		hb.shadow_enabled = false
		hb.distance_fade_enabled = true
		hb.distance_fade_begin = 240.0
		hb.distance_fade_length = 50.0
		add_child(hb)
		_hazard_beacons.append(hb)

	# 5. Subtle Cold Subterranean Tunnel Draft Mist (shaded soft wisps drifting out of fractured crown)
	if DisplayServer.get_name() != "headless" and not Engine.is_editor_hint():
		_build_tunnel_draft_mist()


func _build_tunnel_draft_mist() -> void:
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(0.75, 0.84, 0.94, 0.34))
	grad.set_color(1, Color(0.75, 0.84, 0.94, 0.0))
	var rtex: GradientTexture2D = GradientTexture2D.new()
	rtex.width = 64
	rtex.height = 64
	rtex.fill = GradientTexture2D.FILL_RADIAL
	rtex.fill_from = Vector2(0.5, 0.5)
	rtex.fill_to = Vector2(0.5, 0.0)
	rtex.gradient = grad
	_owned_textures.append(rtex)

	_mist_mat = StandardMaterial3D.new()
	_mist_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mist_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_mist_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	_mist_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_mist_mat.albedo_color = Color(0.68, 0.78, 0.88, 0.14)
	_mist_mat.albedo_texture = rtex
	_owned_mats.append(_mist_mat)

	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(4.2, 3.2)
	qm.material = _mist_mat

	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(1.6, 1.3, 3.4)
	pm.direction = Vector3(1.0, -0.08, 0.0)
	pm.spread = 22.0
	pm.initial_velocity_min = 0.55
	pm.initial_velocity_max = 1.15
	pm.gravity = Vector3(0.0, 0.04, 0.0)
	pm.scale_min = 0.85
	pm.scale_max = 1.45
	_owned_mats.append(pm)

	_mist_particles = GPUParticles3D.new()
	_mist_particles.name = "TunnelSubterraneanDraftMist"
	_mist_particles.position = Vector3(5.6, 4.4, 0.0)
	_mist_particles.amount = 16
	_mist_particles.lifetime = 4.6
	_mist_particles.preprocess = 2.0
	_mist_particles.visibility_aabb = AABB(Vector3(-4.0, -4.0, -8.0), Vector3(16.0, 9.0, 16.0))
	_mist_particles.process_material = pm
	_mist_particles.draw_pass_1 = qm
	add_child(_mist_particles)


func _build_cliff_triplanar_shader_mat(
	diff_path: String,
	nor_path: String,
	arm_path: String,
	rock_tile_m: float,
	snow_coverage: float,
	rock_tint: Color
) -> Material:
	if not ResourceLoader.exists(PATH_CLIFF_SHADER):
		return _make_textured_std("TunnelRockFallback", rock_tint, 0.02, 0.92, diff_path, nor_path, arm_path, Vector3(0.28, 0.28, 0.28))
	var sh: Shader = load(PATH_CLIFF_SHADER) as Shader
	if sh == null:
		return _make_textured_std("TunnelRockFallback2", rock_tint, 0.02, 0.92, diff_path, nor_path, arm_path, Vector3(0.28, 0.28, 0.28))
	var shm: ShaderMaterial = ShaderMaterial.new()
	shm.shader = sh
	for pair: Array in [
		[diff_path, "rock_albedo_tex"],
		[nor_path, "rock_normal_tex"],
		[arm_path, "rock_arm_tex"],
		[PATH_SNOW2_DIFF, "snow_albedo_tex"],
		[PATH_SNOW2_NOR, "snow_normal_tex"],
		[PATH_SNOW2_ARM, "snow_arm_tex"],
		[PATH_NOISE_TEX, "noise_tex"],
	]:
		var tp: String = str(pair[0])
		var sparam: String = str(pair[1])
		if ResourceLoader.exists(tp):
			var t: Texture2D = load(tp) as Texture2D
			if t != null:
				shm.set_shader_parameter(sparam, t)
				_owned_textures.append(t)
	shm.set_shader_parameter("rock_tile_m", rock_tile_m)
	shm.set_shader_parameter("snow_tile_m", 8.5)
	shm.set_shader_parameter("snow_coverage", snow_coverage)
	shm.set_shader_parameter("rock_tint", rock_tint)
	shm.set_shader_parameter("snow_tint", Color(0.82, 0.89, 0.98, 1.0))
	_owned_shader_mats.append(shm)
	return shm


func _build_burlap_sandbag_shader_mat() -> Material:
	if not ResourceLoader.exists(PATH_BURLAP_SHADER):
		return _make_textured_std(
			"TunnelBurlapSandbagFallback", Color("#554f40"), 0.0, 0.96,
			PATH_HESSIAN_DIFF, PATH_HESSIAN_NOR, PATH_HESSIAN_ARM, Vector3(3.2, 3.2, 3.2)
		)
	var sh: Shader = load(PATH_BURLAP_SHADER) as Shader
	if sh == null:
		return _make_textured_std(
			"TunnelBurlapSandbagFallback2", Color("#554f40"), 0.0, 0.96,
			PATH_HESSIAN_DIFF, PATH_HESSIAN_NOR, PATH_HESSIAN_ARM, Vector3(3.2, 3.2, 3.2)
		)
	var shm: ShaderMaterial = ShaderMaterial.new()
	shm.shader = sh
	for pair: Array in [
		[PATH_HESSIAN_DIFF, "burlap_albedo_tex"],
		[PATH_HESSIAN_NOR, "burlap_normal_tex"],
		[PATH_HESSIAN_ARM, "burlap_arm_tex"],
		[PATH_SNOW2_DIFF, "snow_albedo_tex"],
		[PATH_NOISE_TEX, "noise_tex"],
	]:
		var tp: String = str(pair[0])
		var sparam: String = str(pair[1])
		if ResourceLoader.exists(tp):
			var t: Texture2D = load(tp) as Texture2D
			if t != null:
				shm.set_shader_parameter(sparam, t)
				_owned_textures.append(t)
	shm.set_shader_parameter("cloth_tile_m", 0.34)
	shm.set_shader_parameter("grade_y", TUNNEL_CENTER.y)
	shm.set_shader_parameter("base_tint", Color(0.36, 0.33, 0.26, 1.0))
	shm.set_shader_parameter("wet_slush_tint", Color(0.14, 0.13, 0.10, 1.0))
	shm.set_shader_parameter("frost_tint", Color(0.76, 0.84, 0.94, 1.0))
	_owned_shader_mats.append(shm)
	return shm


func _build_slot_map(_mat_conc_shared: Material, _mat_precast_shared: Material) -> Dictionary:
	var mat_cliff: Material = _build_cliff_triplanar_shader_mat(
		PATH_CLIFF_DIFF, PATH_CLIFF_NOR, PATH_CLIFF_ARM,
		7.2, 0.42, Color(0.36, 0.40, 0.46, 1.0)
	)
	var mat_rock: Material = _build_cliff_triplanar_shader_mat(
		PATH_BOULDER_DIFF, PATH_BOULDER_NOR, PATH_BOULDER_ARM,
		3.6, 0.0, Color(0.32, 0.36, 0.42, 1.0)
	)
	var mat_snow: StandardMaterial3D = _make_textured_std(
		"TunnelSnowCap", Color("#a9bfd4"), 0.0, 0.84,
		PATH_SNOW2_DIFF, PATH_SNOW2_NOR, PATH_SNOW2_ARM, Vector3(0.26, 0.26, 0.26)
	)
	var mat_conc_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelConcDarkPBR", Color("#646866"), 0.0, 0.96,
		PATH_DIRTY_CONC_DIFF, PATH_DIRTY_CONC_NOR, PATH_DIRTY_CONC_ARM, Vector3(0.35, 0.35, 0.35)
	)
	var mat_precast_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelPrecastPBR", Color("#8a8d89"), 0.0, 0.94,
		PATH_PRECAST_DIFF, PATH_PRECAST_NOR, PATH_PRECAST_ARM, Vector3(0.32, 0.32, 0.32)
	)
	var mat_jersey_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelJerseyPBR", Color("#7c7b75"), 0.0, 0.96,
		PATH_CONC08_DIFF, PATH_CONC08_NOR, PATH_CONC08_ARM, Vector3(0.60, 0.60, 0.60)
	)
	var mat_burlap_pbr: Material = _build_burlap_sandbag_shader_mat()
	var mat_twine_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelBurlapTwinePBR", Color("#3b3124"), 0.05, 0.94,
		PATH_HESSIAN_DIFF, PATH_HESSIAN_NOR, PATH_HESSIAN_ARM, Vector3(4.5, 4.5, 4.5)
	)
	var mat_wood_red_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelSawhorseRedPBR", Color("#a83028"), 0.0, 0.94,
		PATH_PLANKS_DIFF, PATH_PLANKS_NOR, PATH_PLANKS_ARM, Vector3(0.95, 0.95, 0.95)
	)
	var mat_wood_white_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelSawhorseWhitePBR", Color("#d2cbbd"), 0.0, 0.92,
		PATH_PLANKS_DIFF, PATH_PLANKS_NOR, PATH_PLANKS_ARM, Vector3(0.95, 0.95, 0.95)
	)
	var mat_drum_olive_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelDrumOlivePBR", Color("#7d9482"), 0.36, 0.96,
		PATH_GREEN_RUST_DIFF, PATH_GREEN_RUST_NOR, PATH_GREEN_RUST_ARM, Vector3(1.45, 1.45, 1.45)
	)
	mat_drum_olive_pbr.normal_scale = 1.45
	var mat_drum_rust_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelDrumRustPBR", Color("#ad6c52"), 0.36, 0.96,
		PATH_RUST_PAINT_DIFF, PATH_RUST_PAINT_NOR, PATH_RUST_PAINT_ARM, Vector3(1.45, 1.45, 1.45)
	)
	mat_drum_rust_pbr.normal_scale = 1.45
	var mat_steel_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelForgedSteelPBR", Color("#586066"), 0.82, 0.68,
		PATH_METAL2_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM, Vector3(0.75, 0.75, 0.75)
	)
	var mat_guardrail_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelGuardrailPBR", Color("#8a9096"), 0.76, 0.64,
		PATH_METAL2_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM, Vector3(0.65, 0.65, 0.65)
	)
	var mat_rust_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelRustIronPBR", Color("#8e6c5a"), 0.66, 0.95,
		PATH_RUST3_DIFF, PATH_RUST3_NOR, PATH_RUST3_ARM, Vector3(0.80, 0.80, 0.80)
	)
	var mat_cast_iron_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelCastIronPBR", Color("#3a3e40"), 0.72, 0.78,
		PATH_METAL2_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM, Vector3(0.85, 0.85, 0.85)
	)
	var mat_olive_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelEnamelOlivePBR", Color("#6a8474"), 0.35, 0.82,
		PATH_GREEN_RUST_DIFF, PATH_GREEN_RUST_NOR, PATH_GREEN_RUST_ARM, Vector3(0.85, 0.85, 0.85)
	)
	var mat_yellow_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelHazardYellowPBR", Color("#d29420"), 0.18, 0.74,
		PATH_RUST_PAINT_DIFF, PATH_RUST_PAINT_NOR, PATH_RUST_PAINT_ARM, Vector3(0.85, 0.85, 0.85)
	)
	var mat_red_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelAlarmRedPBR", Color("#a22820"), 0.22, 0.74,
		PATH_RUST_PAINT_DIFF, PATH_RUST_PAINT_NOR, PATH_RUST_PAINT_ARM, Vector3(0.85, 0.85, 0.85)
	)
	var mat_brass_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelBrassPBR", Color("#b88e3a"), 0.86, 0.52,
		PATH_METAL2_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM, Vector3(1.20, 1.20, 1.20)
	)
	var mat_white_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelPorcelainPBR", Color("#d2d0c4"), 0.04, 0.62,
		PATH_CONC08_DIFF, PATH_CONC08_NOR, PATH_CONC08_ARM, Vector3(1.10, 1.10, 1.10)
	)
	var mat_plaque_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelPlaquePadPBR", Color("#1b211e"), 0.18, 0.86,
		PATH_METAL2_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM, Vector3(0.95, 0.95, 0.95)
	)
	var mat_bark_pbr: StandardMaterial3D = _make_textured_std(
		"TunnelPineBarkPBR", Color("#7a7066"), 0.0, 0.98,
		PATH_BARK_DIFF, PATH_BARK_NOR, PATH_BARK_ARM, Vector3(0.90, 0.90, 0.90)
	)
	_beacon_bulb_mat = _make_emissive("TunnelHazardLens", Color("#ffae32"), Color("#ff7e12"), 2.4)
	_flicker_bulb_mat = _make_emissive("TunnelBoreFlickerLens", Color("#ffbe48"), Color("#ff8a18"), 3.2)
	return {
		"concrete_dark": mat_conc_pbr,
		"precast_concrete": mat_precast_pbr,
		"jersey_concrete": mat_jersey_pbr,
		"forged_steel": mat_steel_pbr,
		"guardrail_galv": mat_guardrail_pbr,
		"rusted_iron": mat_rust_pbr,
		"cast_iron": mat_cast_iron_pbr,
		"enamel_olive": mat_olive_pbr,
		"burlap_sandbag": mat_burlap_pbr,
		"burlap_twine": mat_twine_pbr,
		"wood_barricade_red": mat_wood_red_pbr,
		"wood_barricade_white": mat_wood_white_pbr,
		"drum_olive_rust": mat_drum_olive_pbr,
		"drum_rust_red": mat_drum_rust_pbr,
		"pine_bark_snag": mat_bark_pbr,
		"hazard_yellow": mat_yellow_pbr,
		"alarm_red": mat_red_pbr,
		"brass": mat_brass_pbr,
		"porcelain_white": mat_white_pbr,
		"plaque_pad": mat_plaque_pbr,
		"cliff_rock": mat_cliff,
		"granite_rock": mat_rock,
		"snow_cap": mat_snow,
		"lamp_lens_flicker": _flicker_bulb_mat,
		"lamp_lens": _beacon_bulb_mat,
	}


func _apply_slot_materials(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				var mname: String = smat.resource_name.to_lower() if smat != null else mi.name.to_lower()
				var matched: bool = false
				for key_var: Variant in slot_map.keys():
					var key: String = str(key_var).to_lower()
					if mname == key:
						mi.set_surface_override_material(si, slot_map[key_var] as Material)
						matched = true
						break
				if not matched:
					for key_var: Variant in slot_map.keys():
						var key: String = str(key_var).to_lower()
						if mname.contains(key):
							mi.set_surface_override_material(si, slot_map[key_var] as Material)
							break
	for ch: Node in node.get_children():
		_apply_slot_materials(ch, slot_map)


func _add_box_proxy(p_name: String, size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = pos
	cs.rotation_degrees = rot_deg
	_static_body.add_child(cs)
	_proxy_count += 1


func _add_flush_sign(
	parent: Node3D,
	s_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	pw: float,
	ph: float,
	title_txt: String,
	sub_txt: String,
	col: Color,
	use_kremlin: bool
) -> void:
	var root: Node3D = Node3D.new()
	root.name = s_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	var t_lines: PackedStringArray = title_txt.split("\n")
	var max_t_len: int = 1
	for tl: String in t_lines:
		max_t_len = maxi(max_t_len, tl.length())

	var lbl: Label3D = Label3D.new()
	lbl.name = "Title"
	lbl.text = title_txt
	lbl.font = _get_eng_font() if use_kremlin else _get_cyr_font()
	lbl.font_size = 40
	var t_px: float = 25.0 if use_kremlin else 20.0
	var fit_t_w: float = (pw * 0.90) / maxf(float(max_t_len) * t_px, 1.0)
	var fit_t_h: float = (ph * (0.28 if not sub_txt.is_empty() else 0.72)) / maxf(float(t_lines.size()) * 42.0, 1.0)
	lbl.pixel_size = clampf(minf(fit_t_w, fit_t_h), 0.0005, 0.014)
	lbl.modulate = col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#080a09")
	lbl.shaded = true
	lbl.position = Vector3(0.0, ph * 0.31 if not sub_txt.is_empty() else 0.0, 0.0)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var s_lines: PackedStringArray = sub_txt.split("\n")
		var max_s_len: int = 1
		for sl: String in s_lines:
			max_s_len = maxi(max_s_len, sl.length())
		var sub: Label3D = Label3D.new()
		sub.name = "Sub"
		sub.text = sub_txt
		sub.font = _get_cyr_font()
		sub.font_size = 28
		sub.line_spacing = 8.0
		var fit_s_w: float = (pw * 0.92) / maxf(float(max_s_len) * 16.5, 1.0)
		var fit_s_h: float = (ph * 0.58) / maxf(float(s_lines.size()) * 36.0, 1.0)
		sub.pixel_size = clampf(minf(fit_s_w, fit_s_h), 0.0005, 0.010)
		sub.modulate = Color("#e6dec3")
		sub.outline_size = 2
		sub.outline_modulate = Color("#080a09")
		sub.shaded = true
		sub.position = Vector3(0.0, -ph * 0.12, 0.0)
		root.add_child(sub)


func _get_eng_font() -> Font:
	if _eng_font == null and ResourceLoader.exists(PATH_KREMLIN_FONT):
		_eng_font = load(PATH_KREMLIN_FONT) as Font
	if _eng_font == null:
		return _get_cyr_font()
	return _eng_font


func _get_cyr_font() -> SystemFont:
	if _cyr_font == null:
		_cyr_font = SystemFont.new()
		_cyr_font.font_names = PackedStringArray(["DejaVu Sans Mono", "Consolas", "Liberation Mono", "Arial"])
	return _cyr_font


func _make_std(m_name: String, col: Color, met: float, rgh: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.resource_name = m_name
	mat.albedo_color = col
	mat.metallic = met
	mat.roughness = rgh
	_owned_mats.append(mat)
	return mat


func _make_textured_std(
	m_name: String,
	col: Color,
	met: float,
	rgh: float,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	tri_scale: Vector3
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = _make_std(m_name, col, met, rgh)
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = false
	mat.uv1_scale = tri_scale
	if ResourceLoader.exists(p_diff):
		var td: Texture2D = load(p_diff) as Texture2D
		mat.albedo_texture = td
		_owned_textures.append(td)
	if ResourceLoader.exists(p_nor):
		var tn: Texture2D = load(p_nor) as Texture2D
		mat.normal_enabled = true
		mat.normal_scale = 1.15
		mat.normal_texture = tn
		_owned_textures.append(tn)
	if ResourceLoader.exists(p_arm):
		var ta: Texture2D = load(p_arm) as Texture2D
		mat.ao_enabled = true
		mat.ao_texture = ta
		mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.roughness_texture = ta
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		if met > 0.05:
			mat.metallic_texture = ta
			mat.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		_owned_textures.append(ta)
	return mat


func _make_emissive(m_name: String, col: Color, em: Color, en: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = _make_std(m_name, col, 0.05, 0.22)
	mat.emission_enabled = true
	mat.emission = em
	mat.emission_energy_multiplier = en
	return mat
