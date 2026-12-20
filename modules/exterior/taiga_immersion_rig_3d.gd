@tool
class_name TaigaImmersionRig3D
extends Node3D

## Sector 84 Siberian Taiga Forest Immersion Rig (Godot 4.7 Forward+ / Jolt Physics 3D).
## Strictly restricted to the Siberian Taiga forest corridor (X < -215; zero props/trees in outer courtyard!).
## Implements:
##   1. Physical Wind Companions: high pine bough snow-shedding puffs during gust peaks (crisp winter night, NO storm)
##   2. Startled Roadside Crow/Raven Flock Burst (visual flapping flock + audio hook on Lada horn / hard rev)
##   3. Tactile Snow & Brush Interaction:
##        - Persistent snowbank boot-prints (MultiMesh ring buffer, 320 stamps)
##        - Persistent Lada snowy-shoulder tire ruts (MultiMesh ring buffer, 960 stamps) + rear snow powder plumes
##        - Young sapling / brush contact reaction (GPU damped spring bend + snow shake puff + 3D pine-needle rustle)
##   4. Lived-In 1984 Soviet Taiga Micro-Storytelling (100% Poly Haven PBR + Sculpted Blender 5.3 CAD):
##        - 6 pine-clamped ПОСТ ДОЗИМЕТРИИ monitoring posts w/ wind-synced spinning anemometers, blinking amber LED & Geiger audio
##        - 5 frozen roadside drainage culverts w/ hanging icicles & Jolt analytical proxies
##        - 18 gnarled-roots-gripping-boulders & 58 fallen snow-crusted pine branches (MultiMesh batched)
##        - 8 leaning weathered rusted Soviet forest boundary posts (ОХОТА ЗАПРЕЩЕНА / ЗАПРЕТНАЯ ЗОНА)
##        - 5 wolf & elk animal track trails crossing snowbanks and gravel road shoulders into treeline

const PATH_DOSIMETRY_BOX_GLB: String = "res://assets/models/exterior/taiga_dosimetry_post_box.glb"
const PATH_ANEMOMETER_ROTOR_GLB: String = "res://assets/models/exterior/taiga_dosimetry_anemometer_rotor.glb"
const PATH_FROZEN_CULVERT_GLB: String = "res://assets/models/exterior/taiga_frozen_culvert.glb"
const PATH_GNARLED_ROOTS_GLB: String = "res://assets/models/exterior/taiga_gnarled_roots_boulder.glb"
const PATH_FALLEN_BRANCH_GLB: String = "res://assets/models/exterior/taiga_fallen_snow_branch.glb"
const PATH_BOUNDARY_POST_GLB: String = "res://assets/models/exterior/taiga_forest_boundary_post.glb"

const PATH_TRACK_SHADER: String = "res://modules/exterior/shaders/taiga_snow_track_imprint.gdshader"
const PATH_STEAM_SHADER: String = "res://shared/shaders/steam_plume_soft.gdshader"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const PATH_SNOW2_DIFF: String = "res://assets/materials/polyhaven/snow_02/snow_02_diff_2k.png"
const PATH_SNOW2_NOR: String = "res://assets/materials/polyhaven/snow_02/snow_02_nor_gl_2k.png"
const PATH_SNOW2_ARM: String = "res://assets/materials/polyhaven/snow_02/snow_02_arm_2k.png"

const PATH_SNOW3_DIFF: String = "res://assets/materials/polyhaven/snow_03/snow_03_diff_2k.png"
const PATH_SNOW3_NOR: String = "res://assets/materials/polyhaven/snow_03/snow_03_nor_gl_2k.png"
const PATH_SNOW3_ARM: String = "res://assets/materials/polyhaven/snow_03/snow_03_arm_2k.png"

const PATH_BARK_DIFF: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_diff_2k.png"
const PATH_BARK_NOR: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_nor_gl_2k.png"
const PATH_BARK_ARM: String = "res://assets/materials/polyhaven/pine_bark/pine_bark_arm_2k.png"

const PATH_ROCK_DIFF: String = "res://assets/materials/polyhaven/rock_boulder_cracked/rock_boulder_cracked_diff_2k.png"
const PATH_ROCK_NOR: String = "res://assets/materials/polyhaven/rock_boulder_cracked/rock_boulder_cracked_nor_gl_2k.png"
const PATH_ROCK_ARM: String = "res://assets/materials/polyhaven/rock_boulder_cracked/rock_boulder_cracked_arm_2k.png"

const PATH_CONC_DIFF: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_diff_2k.png"
const PATH_CONC_NOR: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_nor_gl_2k.png"
const PATH_CONC_ARM: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_arm_2k.png"

const PATH_CORR_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_CORR_NOR: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_CORR_ARM: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_arm_2k.png"

const PATH_RUST_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_diff_2k.png"
const PATH_RUST_NOR: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_nor_gl_2k.png"
const PATH_RUST_ARM: String = "res://assets/materials/polyhaven/rusty_metal_03/rusty_metal_03_arm_2k.png"

const PATH_GREEN_METAL_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_METAL_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_METAL_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"

const PATH_STEEL_DIFF: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_diff_2k.png"
const PATH_STEEL_NOR: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_STEEL_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"

const PATH_DEADWOOD_DIFF: String = "res://assets/materials/polyhaven/wood_planks_dirt/wood_planks_dirt_diff_2k.png"
const PATH_DEADWOOD_NOR: String = "res://assets/materials/polyhaven/wood_planks_dirt/wood_planks_dirt_nor_gl_2k.png"
const PATH_DEADWOOD_ARM: String = "res://assets/materials/polyhaven/wood_planks_dirt/wood_planks_dirt_arm_2k.png"

const PATH_GEIGER_LOOP: String = "res://assets/audio/exterior/taiga_dosimetry_geiger_loop.wav"
const PATH_BRUSH_RUSTLE_1: String = "res://assets/audio/exterior/taiga_brush_rustle_v1.wav"
const PATH_BRUSH_RUSTLE_2: String = "res://assets/audio/exterior/taiga_brush_rustle_v2.wav"
const PATH_BOUGH_SHED_SFX: String = "res://assets/audio/exterior/taiga_bough_snow_shed_v1.wav"

const MAX_FOOTPRINTS: int = 320
const MAX_TIRE_RUTS: int = 960
const SNOW_SHED_POOL_SIZE: int = 4
const BRUSH_PUFF_POOL_SIZE: int = 3

var _road_ref: ForestApproachRoad3D = null
var _static_body: StaticBody3D = null
var _can_audio: bool = false
var _proxy_count: int = 0

var _owned_materials: Array[Material] = []
var _owned_shaders: Array[ShaderMaterial] = []
var _owned_textures: Array[Texture2D] = []
var _eng_font: Font = null
var _cyr_font: SystemFont = null

# Cached materials
var _mat_enamel_olive: StandardMaterial3D = null
var _mat_rusted_iron: StandardMaterial3D = null
var _mat_forged_steel: StandardMaterial3D = null
var _mat_brass: StandardMaterial3D = null
var _mat_bakelite: StandardMaterial3D = null
var _mat_plaque_pad: StandardMaterial3D = null
var _mat_hazard_yellow: StandardMaterial3D = null
var _mat_alarm_red: StandardMaterial3D = null
var _mat_glass_dial: StandardMaterial3D = null
var _mat_concrete_wall: StandardMaterial3D = null
var _mat_concrete_dark: StandardMaterial3D = null
var _mat_corrugated_pipe: StandardMaterial3D = null
var _mat_frozen_ice: StandardMaterial3D = null
var _mat_snow_cap: StandardMaterial3D = null
var _mat_granite_rock: StandardMaterial3D = null
var _mat_pine_bark: StandardMaterial3D = null
var _mat_dead_wood: StandardMaterial3D = null

# Pillar 4: Dosimetry posts (spinning anemometers + blinking amber LEDs + spatial Geiger audio)
var _dosimetry_posts: Array[Dictionary] = []
var _dosimetry_geiger_players: Array[AudioStreamPlayer3D] = []
var _dosimetry_positions: Array[Vector3] = []
var _culvert_positions: Array[Vector3] = []
var _gnarled_root_positions: Array[Vector3] = []

# Pillar 1: High bough snow shedding pool
var _crown_positions: Array[Vector3] = []
var _trunk_records_ref: Array[Dictionary] = []
var _snow_shed_pool: Array[GPUParticles3D] = []
var _snow_shed_cursor: int = 0
var _snow_shed_cooldown: float = 1.2
var _snow_shed_sfx: AudioStreamPlayer3D = null
var _snow_flake_mat: ShaderMaterial = null
var _snow_flake_tex: ImageTexture = null

# Pillar 2: GPU MultiMesh Winter Corvid Flocks & 3-Tier Forest Watchers Eye Rig
var _corvid_flocks: TaigaCorvidFlocks3D = null
var _forest_watchers: TaigaForestWatchers3D = null
var _crow_flush_cooldown: float = 0.0
var _last_wind_dir: Vector2 = Vector2(-0.93, 0.37).normalized()
var _last_gust_strength: float = 1.0

# Pillar 3: Persistent Snow Footprints, Persistent Lada Tire Ruts & Rear Snow Powder Plumes
var _footprint_mmi: MultiMeshInstance3D = null
var _footprint_mm: MultiMesh = null
var _footprint_cursor: int = 0
var _footprint_count: int = 0

var _tire_rut_mmi: MultiMeshInstance3D = null
var _tire_rut_mm: MultiMesh = null
var _tire_rut_cursor: int = 0
var _tire_rut_count: int = 0
var _last_wheel_rut_pos: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var _wheel_rut_has_prev: Array[bool] = [false, false, false, false]
var _lada_powder_plumes: Array[GPUParticles3D] = []
var _lada_powder_mat: ShaderMaterial = null
var _lada_powder_tex: ImageTexture = null

# Pillar 3: Young sapling / brush contact reaction
var _brush_points: Array[Dictionary] = []
var _brush_slots: Array[Dictionary] = []
var _brush_puff_pool: Array[GPUParticles3D] = []
var _brush_puff_cursor: int = 0
var _brush_sfx_player: AudioStreamPlayer3D = null
var _brush_sfx_streams: Array[AudioStream] = []

var _anim_time: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup_and_build(
	road: ForestApproachRoad3D,
	shared_mats: Dictionary,
	roadside_trunks: Array[Dictionary],
	roadside_crowns: Array[Vector3],
	roadside_brushes: Array[Dictionary]
) -> void:
	_cleanup_resources()
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_road_ref = road
	_rng.seed = 1984084
	_can_audio = (
		not Engine.is_editor_hint()
		and DisplayServer.get_name() != "headless"
		and AudioServer.get_driver_name() != "Dummy"
	)
	_proxy_count = 0

	_crown_positions = roadside_crowns.duplicate()
	_trunk_records_ref = roadside_trunks.duplicate()
	_brush_points.clear()
	for bp: Dictionary in roadside_brushes:
		_brush_points.append({
			"pos": bp["pos"] as Vector3,
			"rad": float(bp.get("rad", 1.85)),
			"height": float(bp.get("height", 3.6)),
			"cooldown": 0.0,
		})

	_brush_slots = [
		{"pos": Vector3.ZERO, "dir": Vector2(1.0, 0.0), "rad": 2.8, "max_h": 5.2, "timer": 99.0, "strength": 0.0},
		{"pos": Vector3.ZERO, "dir": Vector2(1.0, 0.0), "rad": 2.8, "max_h": 5.2, "timer": 99.0, "strength": 0.0},
	]

	_static_body = StaticBody3D.new()
	_static_body.name = "TaigaImmersionProxies"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	_init_pbr_materials(shared_mats)
	_build_dosimetry_posts(roadside_trunks)
	_build_frozen_culverts()
	_build_forest_floor_micro_details()
	_build_boundary_posts()
	_build_wildlife_animal_tracks()
	_build_persistent_snow_track_pools()
	_build_wind_and_brush_vfx_pools()

	_corvid_flocks = TaigaCorvidFlocks3D.new()
	_corvid_flocks.name = "TaigaCorvidFlocks3D"
	add_child(_corvid_flocks)
	_corvid_flocks.setup_and_build(road, self, _crown_positions)

	_forest_watchers = TaigaForestWatchers3D.new()
	_forest_watchers.name = "TaigaForestWatchers3D"
	add_child(_forest_watchers)
	_forest_watchers.setup_and_build(road, self, _corvid_flocks, _trunk_records_ref, _crown_positions, _brush_points)


func _exit_tree() -> void:
	_cleanup_resources()


func _cleanup_resources() -> void:
	for gp_a: AudioStreamPlayer3D in _dosimetry_geiger_players:
		if is_instance_valid(gp_a):
			gp_a.stop()
			gp_a.stream = null
	_dosimetry_geiger_players.clear()

	for sfx: AudioStreamPlayer3D in [_snow_shed_sfx, _brush_sfx_player]:
		if is_instance_valid(sfx):
			sfx.stop()
			sfx.stream = null
	_snow_shed_sfx = null
	_brush_sfx_player = null
	_brush_sfx_streams.clear()

	for gp_list: Array in [_snow_shed_pool, _brush_puff_pool, _lada_powder_plumes]:
		for gp_v: Variant in gp_list:
			var gp: GPUParticles3D = gp_v as GPUParticles3D
			if is_instance_valid(gp):
				gp.emitting = false
				if gp.process_material is ParticleProcessMaterial:
					var pm_c: ParticleProcessMaterial = gp.process_material as ParticleProcessMaterial
					pm_c.color_ramp = null
				if gp.draw_pass_1 is QuadMesh:
					(gp.draw_pass_1 as QuadMesh).material = null
				gp.process_material = null
				gp.draw_pass_1 = null
	_snow_shed_pool.clear()
	_brush_puff_pool.clear()
	_lada_powder_plumes.clear()

	if is_instance_valid(_footprint_mmi):
		_footprint_mmi.material_override = null
		_footprint_mmi.multimesh = null
	if is_instance_valid(_tire_rut_mmi):
		_tire_rut_mmi.material_override = null
		_tire_rut_mmi.multimesh = null
	var wtracks: Node = get_node_or_null("TaigaWildlifeTracks")
	if wtracks != null:
		for ch_w: Node in wtracks.get_children():
			if ch_w is MultiMeshInstance3D:
				(ch_w as MultiMeshInstance3D).material_override = null
				(ch_w as MultiMeshInstance3D).multimesh = null
	if _snow_flake_mat != null:
		_snow_flake_mat.set_shader_parameter("billow_tex", null)
	if _lada_powder_mat != null:
		_lada_powder_mat.set_shader_parameter("billow_tex", null)

	for sm: ShaderMaterial in _owned_shaders:
		if sm != null:
			sm.set_shader_parameter("snow_albedo_tex", null)
			sm.set_shader_parameter("snow_normal_tex", null)
			sm.set_shader_parameter("snow_arm_tex", null)
			sm.set_shader_parameter("track_mask_tex", null)
			sm.set_shader_parameter("track_normal_tex", null)
			sm.set_shader_parameter("billow_tex", null)
	_owned_shaders.clear()

	for om: Material in _owned_materials:
		if om is StandardMaterial3D:
			var s: StandardMaterial3D = om as StandardMaterial3D
			s.albedo_texture = null
			s.normal_texture = null
			s.ao_texture = null
			s.roughness_texture = null
			s.emission_texture = null
	_owned_materials.clear()
	_owned_textures.clear()

	_dosimetry_posts.clear()
	_dosimetry_positions.clear()
	_culvert_positions.clear()
	_gnarled_root_positions.clear()
	_crown_positions.clear()
	_trunk_records_ref.clear()
	_brush_points.clear()
	_brush_slots.clear()
	_corvid_flocks = null
	_forest_watchers = null
	_footprint_mmi = null
	_footprint_mm = null
	_tire_rut_mmi = null
	_tire_rut_mm = null
	_snow_flake_mat = null
	_snow_flake_tex = null
	_lada_powder_mat = null
	_lada_powder_tex = null
	_mat_enamel_olive = null
	_mat_rusted_iron = null
	_mat_forged_steel = null
	_mat_brass = null
	_mat_bakelite = null
	_mat_plaque_pad = null
	_mat_hazard_yellow = null
	_mat_alarm_red = null
	_mat_glass_dial = null
	_mat_concrete_wall = null
	_mat_concrete_dark = null
	_mat_corrugated_pipe = null
	_mat_frozen_ice = null
	_mat_snow_cap = null
	_mat_granite_rock = null
	_mat_pine_bark = null
	_mat_dead_wood = null
	_static_body = null
	_road_ref = null
	_eng_font = null
	_cyr_font = null


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_dosimetry_positions() -> Array[Vector3]:
	return _dosimetry_positions


func get_culvert_positions() -> Array[Vector3]:
	return _culvert_positions


func get_gnarled_root_positions() -> Array[Vector3]:
	return _gnarled_root_positions


func is_crow_flock_active() -> bool:
	return is_instance_valid(_corvid_flocks) and _corvid_flocks.is_any_roost_active()


func get_corvid_flocks() -> TaigaCorvidFlocks3D:
	return _corvid_flocks


func get_forest_watchers() -> TaigaForestWatchers3D:
	return _forest_watchers


func fire_bough_snow_shed_at(crown_pos: Vector3) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	_fire_bough_snow_shed(crown_pos, _last_wind_dir, maxf(_last_gust_strength, 1.0))


func play_quiet_brush_rustle_at(pos: Vector3) -> void:
	_play_brush_rustle_at(pos, 0.42)


func get_stats() -> Dictionary:
	return {
		"dosimetry_posts": _dosimetry_posts.size(),
		"crowns_tracked": _crown_positions.size(),
		"brushes_tracked": _brush_points.size(),
		"footprints_stamped": _footprint_count,
		"tire_ruts_stamped": _tire_rut_count,
		"proxies": _proxy_count,
	}


func update_runtime(
	cam_pos: Vector3,
	env_blend: float,
	wind_dir: Vector2,
	gust_strength: float,
	gust_swell: float,
	delta: float,
	flora_catalog: TaigaFloraV1Catalog = null,
	is_alert: bool = false,
	cam_fwd: Vector3 = Vector3.RIGHT,
	lada: Lada2106Vehicle3D = null,
	player: TurbineHallPlayerController = null,
	exterior: ExteriorCompound3D = null
) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	_anim_time += delta
	_last_wind_dir = wind_dir
	_last_gust_strength = gust_strength
	var outdoor_on: bool = env_blend >= 0.15

	# 1. Spin dosimetry wind anemometers in sync with gusts + blink faint amber LED + gate spatial Geiger clicks
	var spin_rad_s: float = lerpf(2.8, 12.6, clampf((gust_strength - 0.5) / 1.0, 0.0, 1.0))
	for dp: Dictionary in _dosimetry_posts:
		var rotor: Node3D = dp.get("rotor") as Node3D
		var phase: float = float(dp.get("phase", 0.0))
		if is_instance_valid(rotor):
			var local_gust: float = 0.85 + 0.30 * sin(_anim_time * 1.9 + phase)
			rotor.rotate_y(spin_rad_s * local_gust * delta)
		var led_mat: StandardMaterial3D = dp.get("led_mat") as StandardMaterial3D
		var led_lt: OmniLight3D = dp.get("led_light") as OmniLight3D
		var blink_cycle: float = fposmod(_anim_time * 0.85 + phase, 2.4)
		var blink_on: bool = blink_cycle < 0.24
		if led_mat != null:
			led_mat.emission_energy_multiplier = 3.2 if blink_on else 0.14
		if is_instance_valid(led_lt):
			led_lt.light_energy = 1.45 if (blink_on and outdoor_on) else 0.0

	if _can_audio:
		var blend_db: float = lerpf(-38.0, 0.0, clampf(env_blend, 0.0, 1.0))
		for gp_a: AudioStreamPlayer3D in _dosimetry_geiger_players:
			if not is_instance_valid(gp_a):
				continue
			var near_post: bool = outdoor_on and gp_a.global_position.distance_squared_to(cam_pos) < 34.0 * 34.0
			if near_post:
				gp_a.volume_db = -14.5 + blend_db
				if not gp_a.playing and gp_a.stream != null:
					gp_a.play()
			elif gp_a.playing:
				gp_a.stop()

	# 2. High pine bough snow-shedding puffs during gust peaks (crisp winter night, never blizzard)
	_snow_shed_cooldown = maxf(0.0, _snow_shed_cooldown - delta)
	if outdoor_on and cam_pos.x < -215.0 and gust_swell >= 0.66 and _snow_shed_cooldown <= 0.0 and not _crown_positions.is_empty():
		var picked: Vector3 = _pick_nearby_crown(cam_pos, 14.0, 68.0)
		if picked != Vector3.ZERO:
			_fire_bough_snow_shed(picked, wind_dir, gust_strength)
			_snow_shed_cooldown = _rng.randf_range(2.1, 4.4)

	# 3. Update GPU MultiMesh Winter Corvid Flocks & 3-Tier Forest Watchers Eye Rig
	_crow_flush_cooldown = maxf(0.0, _crow_flush_cooldown - delta)
	if is_instance_valid(_corvid_flocks):
		_corvid_flocks.update_runtime(cam_pos, env_blend, is_alert, delta, lada, exterior)
	if is_instance_valid(_forest_watchers):
		_forest_watchers.update_runtime(cam_pos, cam_fwd, env_blend, delta, lada, player, exterior)

	# 4. Decay brush contact cooldowns unconditionally + damped-spring shader uniforms
	for bp_cd: Dictionary in _brush_points:
		var c_rem: float = float(bp_cd["cooldown"])
		if c_rem > 0.0:
			bp_cd["cooldown"] = maxf(0.0, c_rem - delta)
	_step_brush_spring_slots(delta, flora_catalog)


func stamp_snow_footprint(world_pos: Vector3, yaw_rad: float, is_left_foot: bool) -> void:
	if DisplayServer.get_name() == "headless" or _footprint_mm == null or _road_ref == null:
		return
	# Restrict to Taiga snowbanks / exterior snow (never inside facility interiors)
	if world_pos.x > -180.0:
		return
	var right_v: Vector3 = Vector3(cos(yaw_rad), 0.0, -sin(yaw_rad))
	var lat_off: float = -0.145 if is_left_foot else 0.145
	var p_xz: Vector2 = Vector2(world_pos.x + right_v.x * lat_off, world_pos.z + right_v.z * lat_off)
	var fwd_v: Vector3 = Vector3(-sin(yaw_rad), 0.0, -cos(yaw_rad))
	# Sample center, toe, and heel terrain height so convex snowbank crests never clip through the boot print!
	var ty_c: float = _road_ref.sample_terrain_y(p_xz.x, p_xz.y)
	var ty_f: float = _road_ref.sample_terrain_y(p_xz.x + fwd_v.x * 0.19, p_xz.y + fwd_v.z * 0.19)
	var ty_b: float = _road_ref.sample_terrain_y(p_xz.x - fwd_v.x * 0.19, p_xz.y - fwd_v.z * 0.19)
	var ty_top: float = maxf(ty_c, maxf(ty_f, ty_b))
	var surf_n: Vector3 = _sample_terrain_normal(p_xz.x, p_xz.y)
	var b: Basis = _basis_aligned_to_normal(surf_n, fwd_v)
	# Never use negative-determinant scale on MultiMesh; mirror left foot in shader via INSTANCE_CUSTOM.x!
	var origin_p: Vector3 = Vector3(p_xz.x, ty_top, p_xz.y) + surf_n * 0.044
	var xf: Transform3D = Transform3D(b, origin_p)
	_footprint_mm.set_instance_transform(_footprint_cursor, xf)
	_footprint_mm.set_instance_custom_data(_footprint_cursor, Color(1.0 if is_left_foot else 0.0, 0.0, 0.0, 0.0))
	_footprint_cursor = (_footprint_cursor + 1) % MAX_FOOTPRINTS
	_footprint_count = mini(_footprint_count + 1, MAX_FOOTPRINTS)


func update_lada_snow_interaction(lada: Lada2106Vehicle3D, exterior: ExteriorCompound3D, delta: float) -> void:
	if DisplayServer.get_name() == "headless" or not is_instance_valid(lada) or _road_ref == null:
		return
	var snap: Dictionary = lada.get_snow_interaction_snapshot()
	var lada_pos: Vector3 = snap.get("pos", Vector3.ZERO) as Vector3
	var speed_mps: float = float(snap.get("speed_mps", 0.0))
	var slip: float = float(snap.get("slip", 0.0))
	var grounded: Array = snap.get("grounded", []) as Array
	var contacts: Array = snap.get("contacts", []) as Array
	var surfaces: Array = snap.get("surfaces", []) as Array
	var wheel_fwd: Vector3 = (snap.get("fwd", Vector3.FORWARD) as Vector3).normalized()

	var rear_snow_active: Array[bool] = [false, false]
	var rear_snow_pos: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]

	if lada_pos.x < -195.0 and grounded.size() == 4 and contacts.size() == 4 and surfaces.size() == 4:
		for wi: int in range(4):
			if not bool(grounded[wi]):
				_wheel_rut_has_prev[wi] = false
				continue
			var cp: Vector3 = contacts[wi] as Vector3
			var surf: int = int(surfaces[wi])
			var d_rd: float = _road_ref.get_distance_to_road(Vector2(cp.x, cp.z))
			var on_snow_shoulder: bool = (surf == ExteriorCompound3D.SurfaceType.SNOW) or (d_rd >= 3.35)
			if not on_snow_shoulder:
				_wheel_rut_has_prev[wi] = false
				continue
			if wi >= 2 and speed_mps > 1.6:
				rear_snow_active[wi - 2] = true
				rear_snow_pos[wi - 2] = cp
			if _tire_rut_mm != null:
				if not _wheel_rut_has_prev[wi]:
					_last_wheel_rut_pos[wi] = cp
					_wheel_rut_has_prev[wi] = true
				elif cp.distance_to(_last_wheel_rut_pos[wi]) >= 0.56:
					var seg_dir: Vector3 = cp - _last_wheel_rut_pos[wi]
					seg_dir.y = 0.0
					if seg_dir.length_squared() > 0.01:
						seg_dir = seg_dir.normalized()
					else:
						seg_dir = wheel_fwd
					var mid: Vector3 = (cp + _last_wheel_rut_pos[wi]) * 0.5
					_stamp_tire_rut(mid, seg_dir)
					_last_wheel_rut_pos[wi] = cp

	# Update rear-wheel cold snow powder plumes
	for ri: int in range(mini(_lada_powder_plumes.size(), 2)):
		var gp: GPUParticles3D = _lada_powder_plumes[ri]
		if not is_instance_valid(gp):
			continue
		var want_emit: bool = rear_snow_active[ri] and speed_mps > 1.8
		gp.visible = want_emit or gp.emitting
		gp.emitting = want_emit
		if want_emit:
			gp.global_position = rear_snow_pos[ri] + Vector3(0.0, 0.14, 0.0)
			var pm: ParticleProcessMaterial = gp.process_material as ParticleProcessMaterial
			if pm != null:
				var spray_dir: Vector3 = (-wheel_fwd * 0.85 + Vector3(0.0, 0.48, 0.0)).normalized()
				pm.direction = spray_dir
				var v_kick: float = clampf(speed_mps * 0.42 + slip * 2.8, 1.4, 6.8)
				pm.initial_velocity_min = v_kick * 0.65
				pm.initial_velocity_max = v_kick * 1.15

	# Check sapling/brush contact for moving Lada
	if lada_pos.x < -215.0 and speed_mps > 0.65:
		var vel_v: Vector3 = snap.get("vel", Vector3.ZERO) as Vector3
		var cat: TaigaFloraV1Catalog = _road_ref.get_flora_catalog() if is_instance_valid(_road_ref) else null
		update_brush_contact(lada_pos, vel_v, 2.55, delta, cat)

	# Check startled roadside crow/raven flush on Lada horn honk or hard engine rev (neutral rev peaks ~2980 RPM)!
	var horn_on: bool = bool(snap.get("horn", false))
	var rpm: float = float(snap.get("rpm", 0.0))
	var thr: float = float(snap.get("throttle", 0.0))
	var boost_on: bool = bool(snap.get("boost", false))
	var loud_rev: bool = (rpm >= 2600.0 and thr >= 0.72) or boost_on
	if lada_pos.x < -235.0 and (horn_on or loud_rev) and _crow_flush_cooldown <= 0.0 and not is_crow_flock_active():
		trigger_crow_flush_near(lada_pos, exterior)


func update_brush_contact(
	mover_pos: Vector3,
	mover_vel: Vector3,
	contact_radius_extra: float,
	_delta: float,
	flora_catalog: TaigaFloraV1Catalog
) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	if mover_pos.x > -210.0 or _brush_points.is_empty():
		return
	var speed_xz: float = Vector2(mover_vel.x, mover_vel.z).length()
	if speed_xz < 0.35:
		return

	var mx: float = mover_pos.x
	var mz: float = mover_pos.z
	for bp: Dictionary in _brush_points:
		if float(bp["cooldown"]) > 0.0:
			continue
		var p: Vector3 = bp["pos"] as Vector3
		var dx: float = p.x - mx
		var dz: float = p.z - mz
		var r_hit: float = float(bp["rad"]) + contact_radius_extra
		if dx * dx + dz * dz <= r_hit * r_hit:
			bp["cooldown"] = 2.4
			var push_dir: Vector2 = Vector2(dx, dz)
			if push_dir.length_squared() < 0.01:
				push_dir = Vector2(mover_vel.x, mover_vel.z)
			push_dir = push_dir.normalized() if push_dir.length_squared() > 0.001 else Vector2(1.0, 0.0)
			var impact_str: float = clampf(speed_xz / 5.5, 0.45, 1.35)
			_activate_brush_spring_slot(p, push_dir, impact_str, float(bp["height"]))
			_fire_brush_snow_puff(p + Vector3(0.0, clampf(float(bp["height"]) * 0.45, 0.65, 1.85), 0.0), push_dir)
			_play_brush_rustle_at(p + Vector3(0.0, 1.0, 0.0), impact_str)
			if flora_catalog != null:
				_push_brush_uniforms(flora_catalog)
			break


func trigger_crow_flush_near(origin_pos: Vector3, exterior: ExteriorCompound3D = null) -> Vector3:
	_crow_flush_cooldown = 16.0
	if is_instance_valid(_corvid_flocks):
		return _corvid_flocks.trigger_crow_flush_near(origin_pos, exterior)
	var launch_pos: Vector3 = _pick_nearby_crown(origin_pos, 9.0, 52.0)
	if launch_pos == Vector3.ZERO:
		launch_pos = origin_pos + Vector3(-14.0, 10.5, -9.0)
	if is_instance_valid(exterior):
		var arig: ExteriorAudioRig3D = exterior.get_audio_rig()
		if is_instance_valid(arig):
			arig.trigger_crow_flush(launch_pos)
	return launch_pos


func qa_trigger_immersion_preview(target_pos: Vector3, wind_dir: Vector2, flora_catalog: TaigaFloraV1Catalog = null) -> void:
	## Deterministic QA helper to showcase snow-shed puffs, footsteps, tire ruts, and brush spring bend in static/loop shots.
	if DisplayServer.get_name() == "headless":
		return
	var crown_p: Vector3 = _pick_nearby_crown(target_pos, 4.0, 46.0)
	if crown_p != Vector3.ZERO:
		_fire_bough_snow_shed(crown_p, wind_dir, 1.35)
	# Stamp a crisp sample trail of boot footprints & tire ruts on the roadside snowbank near target_pos
	for fi: int in range(8):
		var fp: Vector3 = target_pos + Vector3(float(fi) * 0.72 - 2.4, 0.0, 0.45 * sin(float(fi) * 0.5))
		stamp_snow_footprint(fp, -PI * 0.45, (fi % 2) == 0)
	for ti: int in range(14):
		var tp_l: Vector3 = target_pos + Vector3(float(ti) * 0.62 - 4.0, 0.0, -0.78)
		var tp_r: Vector3 = target_pos + Vector3(float(ti) * 0.62 - 4.0, 0.0, 0.78)
		_stamp_tire_rut(tp_l, Vector3(1.0, 0.0, 0.0))
		_stamp_tire_rut(tp_r, Vector3(1.0, 0.0, 0.0))
	if flora_catalog != null and not _brush_points.is_empty():
		var best_bp: Dictionary = {}
		var best_d2: float = 1.0e12
		for bp: Dictionary in _brush_points:
			var p: Vector3 = bp["pos"] as Vector3
			var d2: float = p.distance_squared_to(target_pos)
			if d2 < best_d2:
				best_d2 = d2
				best_bp = bp
		if not best_bp.is_empty() and best_d2 < 40.0 * 40.0:
			var bp_pos: Vector3 = best_bp["pos"] as Vector3
			_activate_brush_spring_slot(bp_pos, Vector2(0.0, 1.0), 1.15, float(best_bp["height"]))
			_fire_brush_snow_puff(bp_pos + Vector3(0.0, 1.1, 0.0), Vector2(0.0, 1.0))
			_push_brush_uniforms(flora_catalog)


func _stamp_tire_rut(world_pos: Vector3, forward_dir: Vector3) -> void:
	if _tire_rut_mm == null or _road_ref == null:
		return
	var fd: Vector3 = Vector3(forward_dir.x, 0.0, forward_dir.z)
	fd = fd.normalized() if fd.length_squared() > 0.001 else Vector3(1.0, 0.0, 0.0)
	var ty_c: float = _road_ref.sample_terrain_y(world_pos.x, world_pos.z)
	var ty_f: float = _road_ref.sample_terrain_y(world_pos.x + fd.x * 0.32, world_pos.z + fd.z * 0.32)
	var ty_b: float = _road_ref.sample_terrain_y(world_pos.x - fd.x * 0.32, world_pos.z - fd.z * 0.32)
	var ty_top: float = maxf(ty_c, maxf(ty_f, ty_b))
	var surf_n: Vector3 = _sample_terrain_normal(world_pos.x, world_pos.z)
	var b: Basis = _basis_aligned_to_normal(surf_n, fd)
	var origin_p: Vector3 = Vector3(world_pos.x, ty_top, world_pos.z) + surf_n * 0.036
	var xf: Transform3D = Transform3D(b, origin_p)
	_tire_rut_mm.set_instance_transform(_tire_rut_cursor, xf)
	_tire_rut_cursor = (_tire_rut_cursor + 1) % MAX_TIRE_RUTS
	_tire_rut_count = mini(_tire_rut_count + 1, MAX_TIRE_RUTS)


func _activate_brush_spring_slot(pos: Vector3, push_dir: Vector2, strength: float, height: float) -> void:
	# Reuse oldest slot
	var idx: int = 0
	if float(_brush_slots[1]["timer"]) > float(_brush_slots[0]["timer"]):
		idx = 1
	_brush_slots[idx] = {
		"pos": pos,
		"dir": push_dir,
		"rad": 2.9,
		"max_h": maxf(height + 2.4, 6.8),
		"timer": 0.0,
		"strength": strength,
	}


func _step_brush_spring_slots(delta: float, flora_catalog: TaigaFloraV1Catalog) -> void:
	var any_active: bool = false
	for si: int in range(_brush_slots.size()):
		var t: float = float(_brush_slots[si]["timer"])
		if t < 2.2:
			_brush_slots[si]["timer"] = t + delta
			any_active = true
	if flora_catalog != null and any_active:
		_push_brush_uniforms(flora_catalog)


func _push_brush_uniforms(flora_catalog: TaigaFloraV1Catalog) -> void:
	var p_arr: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO]
	var d_arr: Array[Vector4] = [Vector4(1.0, 2.8, 0.0, 5.2), Vector4(1.0, 2.8, 0.0, 5.2)]
	for si: int in range(2):
		var slot: Dictionary = _brush_slots[si]
		var t: float = float(slot["timer"])
		if t < 2.1:
			var s_pos: Vector3 = slot["pos"] as Vector3
			var s_dir: Vector2 = slot["dir"] as Vector2
			var st: float = float(slot["strength"])
			# Crisp initial bend away, then damped springy rebound oscillation!
			var spring_amp: float = st * exp(-t * 2.55) * cos(t * 7.8)
			p_arr[si] = Vector4(s_pos.x, s_pos.y, s_pos.z, spring_amp)
			d_arr[si] = Vector4(s_dir.x, float(slot["rad"]), s_dir.y, float(slot["max_h"]))
	flora_catalog.set_brush_contact_state(p_arr[0], d_arr[0], p_arr[1], d_arr[1])


func _pick_nearby_crown(ref_pos: Vector3, min_d: float, max_d: float) -> Vector3:
	var cands: Array[Vector3] = []
	var min2: float = min_d * min_d
	var max2: float = max_d * max_d
	for cp: Vector3 in _crown_positions:
		var dx: float = cp.x - ref_pos.x
		var dz: float = cp.z - ref_pos.z
		var d2: float = dx * dx + dz * dz
		if d2 >= min2 and d2 <= max2:
			cands.append(cp)
	if cands.is_empty():
		return Vector3.ZERO
	return cands[_rng.randi_range(0, cands.size() - 1)]


func _fire_bough_snow_shed(crown_pos: Vector3, wind_dir: Vector2, gust_strength: float) -> void:
	if _snow_shed_pool.is_empty():
		return
	var gp: GPUParticles3D = _snow_shed_pool[_snow_shed_cursor]
	_snow_shed_cursor = (_snow_shed_cursor + 1) % _snow_shed_pool.size()
	if not is_instance_valid(gp):
		return
	gp.global_position = crown_pos
	var pm: ParticleProcessMaterial = gp.process_material as ParticleProcessMaterial
	if pm != null:
		var wd: Vector2 = wind_dir.normalized() if wind_dir.length_squared() > 0.001 else Vector2(-0.93, 0.37)
		pm.direction = Vector3(wd.x * 0.72, -0.58, wd.y * 0.72).normalized()
		pm.gravity = Vector3(wd.x * 1.15 * gust_strength, -1.65, wd.y * 1.15 * gust_strength)
	gp.restart()
	gp.emitting = true
	if _can_audio and is_instance_valid(_snow_shed_sfx) and _snow_shed_sfx.stream != null:
		_snow_shed_sfx.global_position = crown_pos
		_snow_shed_sfx.pitch_scale = _rng.randf_range(0.90, 1.12)
		_snow_shed_sfx.play()


func _fire_brush_snow_puff(pos: Vector3, push_dir: Vector2) -> void:
	if _brush_puff_pool.is_empty():
		return
	var gp: GPUParticles3D = _brush_puff_pool[_brush_puff_cursor]
	_brush_puff_cursor = (_brush_puff_cursor + 1) % _brush_puff_pool.size()
	if not is_instance_valid(gp):
		return
	gp.global_position = pos
	var pm: ParticleProcessMaterial = gp.process_material as ParticleProcessMaterial
	if pm != null:
		pm.direction = Vector3(push_dir.x * 0.75, 0.52, push_dir.y * 0.75).normalized()
	gp.restart()
	gp.emitting = true


func _play_brush_rustle_at(pos: Vector3, impact_str: float) -> void:
	if not _can_audio or not is_instance_valid(_brush_sfx_player) or _brush_sfx_streams.is_empty():
		return
	_brush_sfx_player.global_position = pos
	_brush_sfx_player.stream = _brush_sfx_streams[_rng.randi_range(0, _brush_sfx_streams.size() - 1)]
	_brush_sfx_player.volume_db = lerpf(-11.0, -5.0, clampf(impact_str, 0.0, 1.0))
	_brush_sfx_player.pitch_scale = _rng.randf_range(0.90, 1.14)
	_brush_sfx_player.play()


func _init_pbr_materials(shared_mats: Dictionary) -> void:
	# 100% Poly Haven CC0 PBR materials (nor_gl + arm ORM — zero bare solid-color _make_std!)
	_mat_enamel_olive = _make_pbr_std("TaigaEnamelOlivePBR", PATH_GREEN_METAL_DIFF, PATH_GREEN_METAL_NOR, PATH_GREEN_METAL_ARM, Color("#566c5c"), Vector3(1.5, 1.5, 1.5), 0.25, 0.62, 1.05)
	_mat_rusted_iron = _make_pbr_std("TaigaRustedIronPBR", PATH_RUST_DIFF, PATH_RUST_NOR, PATH_RUST_ARM, Color("#784c36"), Vector3(1.4, 1.4, 1.4), 0.56, 0.72, 1.05)
	_mat_forged_steel = _make_pbr_std("TaigaForgedSteelPBR", PATH_STEEL_DIFF, PATH_STEEL_NOR, PATH_STEEL_ARM, Color("#4c5358"), Vector3(1.6, 1.6, 1.6), 0.76, 0.44, 0.90)
	_mat_brass = _make_pbr_std("TaigaAgedBrassPBR", PATH_STEEL_DIFF, PATH_STEEL_NOR, PATH_STEEL_ARM, Color("#a8823c"), Vector3(2.0, 2.0, 2.0), 0.84, 0.36, 0.75)
	_mat_bakelite = _make_pbr_std("TaigaBakelitePBR", PATH_STEEL_DIFF, PATH_STEEL_NOR, PATH_STEEL_ARM, Color("#1b1d1e"), Vector3(2.0, 2.0, 2.0), 0.14, 0.42, 0.50)
	_mat_plaque_pad = _make_pbr_std("TaigaPlaquePadPBR", PATH_GREEN_METAL_DIFF, PATH_GREEN_METAL_NOR, PATH_GREEN_METAL_ARM, Color("#121714"), Vector3(1.4, 1.4, 1.4), 0.06, 0.94, 0.70)
	_mat_plaque_pad.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_mat_plaque_pad.metallic_specular = 0.0
	_mat_hazard_yellow = _make_pbr_std("TaigaHazardYellowPBR", PATH_RUST_DIFF, PATH_RUST_NOR, PATH_RUST_ARM, Color("#d4931d"), Vector3(1.5, 1.5, 1.5), 0.12, 0.54, 0.70)
	_mat_alarm_red = _make_pbr_std("TaigaAlarmRedPBR", PATH_RUST_DIFF, PATH_RUST_NOR, PATH_RUST_ARM, Color("#a62620"), Vector3(1.5, 1.5, 1.5), 0.14, 0.52, 0.72)
	_mat_glass_dial = _make_pbr_std("TaigaDosimeterDialPBR", PATH_STEEL_DIFF, PATH_STEEL_NOR, PATH_STEEL_ARM, Color("#cfd8c6"), Vector3(1.0, 1.0, 1.0), 0.05, 0.16, 0.25)
	_mat_glass_dial.emission_enabled = true
	_mat_glass_dial.emission = Color("#39583e")
	_mat_glass_dial.emission_energy_multiplier = 0.28

	_mat_concrete_wall = _make_pbr_std("TaigaCulvertConcPBR", PATH_CONC_DIFF, PATH_CONC_NOR, PATH_CONC_ARM, Color("#444d52"), Vector3(1.5, 1.5, 1.5), 0.04, 0.92, 1.65)
	_mat_concrete_dark = _make_pbr_std("TaigaCulvertDarkConcPBR", PATH_CONC_DIFF, PATH_CONC_NOR, PATH_CONC_ARM, Color("#1b2227"), Vector3(1.6, 1.6, 1.6), 0.05, 0.94, 1.68)
	_mat_corrugated_pipe = _make_pbr_std("TaigaCorrugPipePBR", PATH_CORR_DIFF, PATH_CORR_NOR, PATH_CORR_ARM, Color("#62696c"), Vector3(1.6, 1.6, 1.6), 0.68, 0.58, 1.10)

	_mat_frozen_ice = _make_pbr_std("TaigaFrozenIciclePBR", PATH_SNOW2_DIFF, PATH_SNOW2_NOR, PATH_SNOW2_ARM, Color("#cde6fa"), Vector3(2.2, 2.2, 2.2), 0.06, 0.08, 0.90)
	_mat_frozen_ice.metallic_specular = 1.0
	_mat_frozen_ice.clearcoat_enabled = true
	_mat_frozen_ice.clearcoat = 0.96
	_mat_frozen_ice.clearcoat_roughness = 0.04

	_mat_snow_cap = _make_pbr_std("TaigaMicroSnowCapPBR", PATH_SNOW2_DIFF, PATH_SNOW2_NOR, PATH_SNOW2_ARM, Color("#a9bfd4"), Vector3(1.3, 1.3, 1.3), 0.0, 0.80, 1.10)
	_mat_granite_rock = _make_pbr_std("TaigaGraniteRootRockPBR", PATH_ROCK_DIFF, PATH_ROCK_NOR, PATH_ROCK_ARM, Color("#4f5f70"), Vector3(1.4, 1.4, 1.4), 0.06, 0.88, 1.70)
	_mat_pine_bark = _make_pbr_std("TaigaPineRootBarkPBR", PATH_BARK_DIFF, PATH_BARK_NOR, PATH_BARK_ARM, Color("#7c6858"), Vector3(1.3, 1.3, 1.3), 0.0, 0.92, 1.25)
	_mat_dead_wood = _make_pbr_std("TaigaSplinterWoodPBR", PATH_DEADWOOD_DIFF, PATH_DEADWOOD_NOR, PATH_DEADWOOD_ARM, Color("#6f665a"), Vector3(1.4, 1.4, 1.4), 0.0, 0.90, 1.12)

	# Keep shared_mats referenced cleanly if needed
	var _unused: int = shared_mats.size()


func _build_dosimetry_posts(roadside_trunks: Array[Dictionary]) -> void:
	## Places 6 weathered Soviet 'ПОСТ ДОЗИМЕТРИИ' monitoring boxes clamped flush to real roadside pine trunks!
	if not ResourceLoader.exists(PATH_DOSIMETRY_BOX_GLB) or _road_ref == null:
		return
	var box_ps: PackedScene = load(PATH_DOSIMETRY_BOX_GLB) as PackedScene
	var rot_ps: PackedScene = load(PATH_ANEMOMETER_ROTOR_GLB) as PackedScene if ResourceLoader.exists(PATH_ANEMOMETER_ROTOR_GLB) else null
	if box_ps == null:
		return

	var d_root: Node3D = Node3D.new()
	d_root.name = "TaigaDosimetryPosts"
	add_child(d_root)

	var geiger_st: AudioStream = load(PATH_GEIGER_LOOP) as AudioStream if (_can_audio and ResourceLoader.exists(PATH_GEIGER_LOOP)) else null

	# Target road distances along the Taiga corridor (spread across bends, shelter & approach)
	var target_dists: Array[float] = [68.0, 178.0, 286.0, 392.0, 488.0, 565.0]
	var used_trunks: Array[Vector2] = []

	for pi: int in range(target_dists.size()):
		var samp: Dictionary = _road_ref.sample_main_road_frame(target_dists[pi])
		var road_p: Vector3 = samp["pos"] as Vector3
		var road_r: Vector3 = samp["right"] as Vector3

		# Pick nearest real roadside trunk within 6.2..13.5m of road — strongly prefer bare-trunk Scots Pine (clean lower bole, zero drooping spruce boughs!)
		var best_trunk: Dictionary = {}
		var best_score: float = 1.0e12
		for tr: Dictionary in roadside_trunks:
			var tpos: Vector3 = tr["pos"] as Vector3
			var txz: Vector2 = Vector2(tpos.x, tpos.z)
			var too_close: bool = false
			for ut: Vector2 in used_trunks:
				if txz.distance_to(ut) < 22.0:
					too_close = true
					break
			if too_close:
				continue
			var d_target: float = txz.distance_to(Vector2(road_p.x, road_p.z))
			var d_road: float = float(tr.get("d_road", 10.0))
			if d_target < 48.0 and d_road >= 6.0 and d_road <= 13.5:
				var sp_name: String = str(tr.get("species", ""))
				var pine_bonus: float = -34.0 if sp_name == TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M else 0.0
				var score: float = d_target + absf(d_road - 7.4) * 2.0 + pine_bonus
				if score < best_score:
					best_score = score
					best_trunk = tr

		var mount_origin: Vector3 = Vector3.ZERO
		var face_dir: Vector3 = Vector3(0.0, 0.0, 1.0)
		var trunk_rad: float = 0.24
		if not best_trunk.is_empty():
			var tp: Vector3 = best_trunk["pos"] as Vector3
			trunk_rad = float(best_trunk.get("radius", 0.25))
			used_trunks.append(Vector2(tp.x, tp.z))
			var to_rd: Vector3 = road_p - tp
			to_rd.y = 0.0
			face_dir = to_rd.normalized() if to_rd.length_squared() > 0.01 else (-road_r)
			var ty: float = _road_ref.sample_terrain_y(tp.x, tp.z)
			mount_origin = Vector3(tp.x + face_dir.x * (trunk_rad * 0.96), ty + 1.38, tp.z + face_dir.z * (trunk_rad * 0.96))
		else:
			# Fallback timber stake mount on South shoulder if no trunk fell within window
			var fp: Vector3 = road_p + road_r * 6.9
			var fy: float = _road_ref.sample_terrain_y(fp.x, fp.z)
			face_dir = (-road_r).normalized()
			mount_origin = Vector3(fp.x, fy + 1.56, fp.z)

		var yaw_rad: float = atan2(face_dir.x, face_dir.z)
		var post_root: Node3D = Node3D.new()
		post_root.name = "DosimetryPost_%d" % (pi + 1)
		post_root.position = mount_origin
		post_root.rotation = Vector3(0.0, yaw_rad, 0.0)
		d_root.add_child(post_root)

		var led_mat: StandardMaterial3D = _make_pbr_std("DosimetryLed_%d" % pi, PATH_STEEL_DIFF, PATH_STEEL_NOR, PATH_STEEL_ARM, Color("#ffae32"), Vector3(1.0, 1.0, 1.0), 0.08, 0.18, 0.20)
		led_mat.emission_enabled = true
		led_mat.emission = Color("#ff9c22")
		led_mat.emission_energy_multiplier = 2.8

		var box_inst: Node3D = box_ps.instantiate() as Node3D
		box_inst.name = "BoxCAD"
		post_root.add_child(box_inst)
		var slot_map: Dictionary = {
			"enamel_olive": _mat_enamel_olive,
			"rusted_iron": _mat_rusted_iron,
			"forged_steel": _mat_forged_steel,
			"brass": _mat_brass,
			"bakelite": _mat_bakelite,
			"plaque_pad": _mat_plaque_pad,
			"hazard_yellow": _mat_hazard_yellow,
			"alarm_red": _mat_alarm_red,
			"led_amber": led_mat,
			"glass_dial": _mat_glass_dial,
			"snow_cap": _mat_snow_cap,
		}
		_apply_slot_materials(box_inst, slot_map)

		# Flush engraved nameplate text mounted cleanly onto NameplateBacking (zero floating text!)
		_add_flush_label(post_root, "PostNameplateLabel", Vector3(0.0, -0.175, 0.313), Vector3.ZERO, 0.32, 0.08, "ПД-84/%d" % (pi + 1), "ПОСТ ДОЗИМЕТРИИ", Color("#ffb000"))

		# Articulated spinning 3-cup anemometer rotor mounted at local mast top (0.0, 0.72, 0.17)
		var rotor_piv: Node3D = Node3D.new()
		rotor_piv.name = "AnemometerRotorPivot"
		rotor_piv.position = Vector3(0.0, 0.72, 0.17)
		post_root.add_child(rotor_piv)
		if rot_ps != null:
			var rot_inst: Node3D = rot_ps.instantiate() as Node3D
			rot_inst.name = "AnemometerRotorCAD"
			rotor_piv.add_child(rot_inst)
			_apply_slot_materials(rot_inst, slot_map)

		# Faint blinking amber LED OmniLight3D (zero shadows, tight distance fade for 4K 60 FPS)
		var led_lt: OmniLight3D = OmniLight3D.new()
		led_lt.name = "DosimetryAmberLEDLight"
		led_lt.position = Vector3(0.115, 0.115, 0.42)
		led_lt.light_color = Color("#ff9c24")
		led_lt.light_energy = 1.4
		led_lt.omni_range = 3.6
		led_lt.omni_attenuation = 1.8
		led_lt.shadow_enabled = false
		led_lt.distance_fade_enabled = true
		led_lt.distance_fade_begin = 115.0
		led_lt.distance_fade_length = 25.0
		post_root.add_child(led_lt)

		# Quiet 3D spatial Geiger counter audio emitter
		if _can_audio and geiger_st != null:
			var ga: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
			ga.name = "DosimetryGeigerAudio_%d" % pi
			ga.position = Vector3(0.0, 0.0, 0.30)
			ga.stream = geiger_st
			ga.max_distance = 19.0
			ga.unit_size = 3.2
			ga.volume_db = -14.5
			ga.pitch_scale = _rng.randf_range(0.92, 1.08)
			post_root.add_child(ga)
			_dosimetry_geiger_players.append(ga)

		_dosimetry_posts.append({
			"root": post_root,
			"rotor": rotor_piv,
			"led_mat": led_mat,
			"led_light": led_lt,
			"phase": float(pi) * 0.73,
		})
		_dosimetry_positions.append(mount_origin)


func _build_frozen_culverts() -> void:
	if not ResourceLoader.exists(PATH_FROZEN_CULVERT_GLB) or _road_ref == null:
		return
	var cul_ps: PackedScene = load(PATH_FROZEN_CULVERT_GLB) as PackedScene
	if cul_ps == null:
		return
	var c_root: Node3D = Node3D.new()
	c_root.name = "TaigaFrozenCulverts"
	add_child(c_root)

	var cul_slots: Dictionary = {
		"bakelite": _mat_bakelite,
		"concrete_wall": _mat_concrete_wall,
		"concrete_dark": _mat_concrete_dark,
		"corrugated_pipe": _mat_corrugated_pipe,
		"forged_steel": _mat_forged_steel,
		"rusted_iron": _mat_rusted_iron,
		"frozen_ice": _mat_frozen_ice,
		"granite_rock": _mat_granite_rock,
		"snow_cap": _mat_snow_cap,
	}

	# 5 drainage dips along the main Taiga approach road shoulders (mouth facing road ditch, guaranteed trunk-clear!)
	var culvert_specs: Array[Array] = [
		[118.0, 1.0],
		[228.0, -1.0],
		[354.0, 1.0],
		[448.0, -1.0],
		[522.0, 1.0],
	]
	for ci: int in range(culvert_specs.size()):
		var dist_base: float = float(culvert_specs[ci][0])
		var side_s: float = float(culvert_specs[ci][1])
		var chosen_p: Vector3 = Vector3.ZERO
		var chosen_dir: Vector3 = Vector3.FORWARD
		for d_try: float in [0.0, 4.5, -4.5, 9.0, -9.0, 13.5]:
			var samp: Dictionary = _road_ref.sample_main_road_frame(dist_base + d_try)
			var sp: Vector3 = samp["pos"] as Vector3
			var sr: Vector3 = samp["right"] as Vector3
			var sf: Vector3 = samp["fwd"] as Vector3
			var cand_p: Vector3 = sp + sr * (side_s * 5.75)
			var clear_trunks: bool = true
			for tr: Dictionary in _trunk_records_ref:
				var tp: Vector3 = tr["pos"] as Vector3
				if Vector2(cand_p.x - tp.x, cand_p.z - tp.z).length() < 2.85:
					clear_trunks = false
					break
			if clear_trunks:
				chosen_p = cand_p
				# Face culvert mouth (+Z) out of the snowbank toward the roadside ditch & angled slightly toward oncoming headlights!
				chosen_dir = ((-sr * side_s) * 0.88 - sf * 0.48).normalized()
				break
		if chosen_p == Vector3.ZERO:
			var fallback_s: Dictionary = _road_ref.sample_main_road_frame(dist_base)
			chosen_p = (fallback_s["pos"] as Vector3) + (fallback_s["right"] as Vector3) * (side_s * 5.75)
			chosen_dir = (-(fallback_s["right"] as Vector3) * side_s).normalized()

		var ty: float = _road_ref.sample_terrain_y(chosen_p.x, chosen_p.z)
		var yaw_rad: float = atan2(chosen_dir.x, chosen_dir.z)

		var inst: Node3D = cul_ps.instantiate() as Node3D
		inst.name = "TaigaFrozenCulvert_%d" % ci
		inst.position = Vector3(chosen_p.x, minf(ty, ForestApproachRoad3D.GRADE_Y + 0.08) - 0.14, chosen_p.z)
		inst.rotation = Vector3(0.0, yaw_rad, 0.0)
		c_root.add_child(inst)
		_apply_slot_materials(inst, cul_slots)
		_set_subtree_vis_range(inst, 190.0)
		_add_box_proxy("CulvertProxy_%d" % ci, Vector3(2.05, 1.15, 1.65), inst.position + Vector3(0.0, 0.45, 0.0), Vector3(0.0, rad_to_deg(yaw_rad), 0.0))
		_culvert_positions.append(inst.position)


func _build_forest_floor_micro_details() -> void:
	## MultiMesh-batched organic gnarled-roots-gripping-boulders (18) + fallen snow-crusted branches (58)
	if _road_ref == null:
		return
	var m_root: Node3D = Node3D.new()
	m_root.name = "TaigaForestFloorMicroDetails"
	add_child(m_root)

	var root_slots: Dictionary = {
		"granite_rock": _mat_granite_rock,
		"pine_bark": _mat_pine_bark,
		"dead_wood": _mat_dead_wood,
		"snow_cap": _mat_snow_cap,
	}

	# 1. 18 Gnarled Roots Gripping Granite Boulders along bends & treeline clearings (strictly trunk- & brush-clear!)
	var root_xfs: Array[Transform3D] = []
	var boulder_shape: SphereShape3D = SphereShape3D.new()
	boulder_shape.radius = 0.92
	for ri: int in range(18):
		var d_base: float = 34.0 + float(ri) * 30.5 + _rng.randf_range(-6.0, 6.0)
		var side: float = 1.0 if (ri % 2 == 0) else -1.0
		var off_base: float = _rng.randf_range(7.2, 13.8)
		var sc: float = _rng.randf_range(0.84, 1.24)
		var yaw_r: float = _rng.randf_range(0.0, TAU)
		var cand: Vector3 = Vector3.ZERO
		var found_clear: bool = false
		for try_i: int in range(7):
			var d_try: float = d_base + float(try_i) * (2.6 if (try_i % 2 == 0) else -2.6)
			var off_try: float = clampf(off_base + float(try_i % 3 - 1) * 1.65, 6.8, 15.2)
			var samp: Dictionary = _road_ref.sample_main_road_frame(d_try)
			var sp: Vector3 = samp["pos"] as Vector3
			var sr: Vector3 = samp["right"] as Vector3
			var p_try: Vector3 = sp + sr * (side * off_try)
			if p_try.x > -245.0:
				continue
			if _road_ref.get_distance_to_road(Vector2(p_try.x, p_try.z)) < 6.5:
				continue
			var clear_tr: bool = true
			for tr: Dictionary in _trunk_records_ref:
				var tp: Vector3 = tr["pos"] as Vector3
				var tr_rad: float = float(tr.get("radius", 0.28))
				if Vector2(p_try.x - tp.x, p_try.z - tp.z).length() < (tr_rad + 2.35 * sc):
					clear_tr = false
					break
			if not clear_tr:
				continue
			var clear_br: bool = true
			for bp: Dictionary in _brush_points:
				var bpos: Vector3 = bp["pos"] as Vector3
				if Vector2(p_try.x - bpos.x, p_try.z - bpos.z).length() < 2.25:
					clear_br = false
					break
			if clear_br:
				cand = p_try
				found_clear = true
				break
		if not found_clear:
			continue
		var ty: float = _road_ref.sample_terrain_y(cand.x, cand.z)
		var slope_n: Vector3 = _sample_terrain_normal(cand.x, cand.z)
		var gentle_up: Vector3 = Vector3.UP.lerp(slope_n, 0.55).normalized()
		var b: Basis = _basis_aligned_to_normal(gentle_up, Vector3(cos(yaw_r), 0.0, sin(yaw_r))).scaled_local(Vector3(sc, sc, sc))
		var pos_f: Vector3 = Vector3(cand.x, ty - 0.14, cand.z)
		root_xfs.append(Transform3D(b, pos_f))
		_gnarled_root_positions.append(pos_f)
		var cs: CollisionShape3D = CollisionShape3D.new()
		cs.name = "GnarledRootBoulderProxy_%d" % ri
		cs.shape = boulder_shape
		cs.position = pos_f + Vector3(0.0, 0.52 * sc, 0.0)
		_static_body.add_child(cs)
		_proxy_count += 1

	_spawn_batched_glb_multimesh(m_root, "GnarledRootsBoulders_MM", PATH_GNARLED_ROOTS_GLB, root_xfs, root_slots, 165.0)

	# 2. 58 Fallen Snow-Crusted Pine Branches scattered naturally along snowbank edges & forest floor (trunk-clear!)
	var branch_xfs: Array[Transform3D] = []
	var br_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	br_rng.seed = 1984847
	# Hero foreground crooked pine bough on the mist-corridor snowbank crest (immersion_04 / loop_02)
	var hero_b_xz: Vector2 = Vector2(-425.8, -89.4)
	if _road_ref.get_distance_to_road(hero_b_xz) >= 4.7:
		var hero_ty: float = _road_ref.sample_terrain_y(hero_b_xz.x, hero_b_xz.y)
		var hero_nrm: Vector3 = _sample_terrain_normal(hero_b_xz.x, hero_b_xz.y)
		var hero_bb: Basis = _basis_aligned_to_normal(hero_nrm, Vector3(0.84, 0.0, 0.54)).scaled_local(Vector3(1.12, 1.12, 1.12))
		branch_xfs.append(Transform3D(hero_bb, Vector3(hero_b_xz.x, hero_ty - 0.04, hero_b_xz.y)))
	for bi: int in range(58):
		var d_b: float = 18.0 + float(bi) * 9.8 + br_rng.randf_range(-3.5, 3.5)
		var samp_b: Dictionary = _road_ref.sample_main_road_frame(d_b)
		var sp_b: Vector3 = samp_b["pos"] as Vector3
		var sr_b: Vector3 = samp_b["right"] as Vector3
		var side_b: float = -1.0 if (bi % 2 == 0) else 1.0
		var off_b: float = br_rng.randf_range(5.2, 13.2)
		var cand_b: Vector3 = sp_b + sr_b * (side_b * off_b)
		if cand_b.x > -235.0:
			continue
		if _road_ref.get_distance_to_road(Vector2(cand_b.x, cand_b.z)) < 4.9:
			continue
		if Vector2(cand_b.x - hero_b_xz.x, cand_b.z - hero_b_xz.y).length() < 3.5:
			continue
		var branch_clear: bool = true
		for tr_b: Dictionary in _trunk_records_ref:
			var tp_b: Vector3 = tr_b["pos"] as Vector3
			if Vector2(cand_b.x - tp_b.x, cand_b.z - tp_b.z).length() < 1.25:
				branch_clear = false
				break
		if not branch_clear:
			continue
		var ty_b: float = _road_ref.sample_terrain_y(cand_b.x, cand_b.z)
		var sc_b: float = br_rng.randf_range(0.72, 1.28)
		var b_nrm: Vector3 = _sample_terrain_normal(cand_b.x, cand_b.z)
		var yaw_b: float = br_rng.randf_range(0.0, TAU)
		var bb: Basis = _basis_aligned_to_normal(b_nrm, Vector3(cos(yaw_b), 0.0, sin(yaw_b))).scaled_local(Vector3(sc_b, sc_b, sc_b))
		branch_xfs.append(Transform3D(bb, Vector3(cand_b.x, ty_b - 0.04, cand_b.z)))

	_spawn_batched_glb_multimesh(m_root, "FallenSnowBranches_MM", PATH_FALLEN_BRANCH_GLB, branch_xfs, root_slots, 135.0)


func _build_boundary_posts() -> void:
	## 8 Half-Buried Weathered Rusted Soviet Forest Boundary Posts ('ОХОТА ЗАПРЕЩЕНА' / 'ЗАПРЕТНАЯ ЗОНА')
	if not ResourceLoader.exists(PATH_BOUNDARY_POST_GLB) or _road_ref == null:
		return
	var post_ps: PackedScene = load(PATH_BOUNDARY_POST_GLB) as PackedScene
	if post_ps == null:
		return

	var b_root: Node3D = Node3D.new()
	b_root.name = "TaigaForestBoundaryPosts"
	add_child(b_root)

	var post_slots: Dictionary = {
		"concrete_wall": _mat_concrete_wall,
		"rusted_iron": _mat_rusted_iron,
		"forged_steel": _mat_forged_steel,
		"brass": _mat_brass,
		"plaque_pad": _mat_plaque_pad,
		"alarm_red": _mat_alarm_red,
		"hazard_yellow": _mat_hazard_yellow,
		"snow_cap": _mat_snow_cap,
	}

	var post_specs: Array[Array] = [
		[48.0,  -1.0, 5.4, "RESTRICTED ZONE", "ЗАПРЕТНАЯ ЗОНА\nВХОД ВОСПРЕЩЁН"],
		[136.0,  1.0, 5.5, "NO HUNTING",      "ОХОТА ЗАПРЕЩЕНА\nЛЕСХОЗ СЕКТОР 84"],
		[214.0, -1.0, 5.6, "NO TRESPASSING",  "ЗАПРЕТНАЯ ЗОНА\nАЭС №4 • МИНЭНЕРГО"],
		[298.0,  1.0, 5.4, "NO HUNTING",      "ОХОТА ЗАПРЕЩЕНА\nОХРАНЯЕМЫЙ ЛЕС"],
		[378.0, -1.0, 5.5, "RESTRICTED ZONE", "ЗАПРЕТНАЯ ЗОНА\nПРОХОД ЗАКРЫТ"],
		[462.0,  1.0, 5.6, "NO HUNTING",      "ОХОТА ЗАПРЕЩЕНА\nЗОНА ОТЧУЖДЕНИЯ"],
		[518.0, -1.0, 5.8, "KPP-1 PERIMETER", "ЗАПРЕТНАЯ ЗОНА\nПРОВЕРКА ПРОПУСКОВ"],
		[578.0,  1.0, 6.2, "SECURITY BORDER", "ОХОТА ЗАПРЕЩЕНА\nПЕРИМЕТР АЭС №4"],
	]

	for bi: int in range(post_specs.size()):
		var dist_m: float = float(post_specs[bi][0])
		var side_s: float = float(post_specs[bi][1])
		var off_m: float = float(post_specs[bi][2])
		var samp: Dictionary = _road_ref.sample_main_road_frame(dist_m)
		var sp: Vector3 = samp["pos"] as Vector3
		var sr: Vector3 = samp["right"] as Vector3
		var sf: Vector3 = samp["fwd"] as Vector3
		var p_raw: Vector3 = sp + sr * (side_s * off_m)
		if p_raw.x > -222.0 or _road_ref.get_distance_to_road(Vector2(p_raw.x, p_raw.z)) < 4.7:
			continue
		var ty: float = _road_ref.sample_terrain_y(p_raw.x, p_raw.z)
		# Angle plate toward approaching traffic & road edge with weathered frost-heaved lean!
		var face_v: Vector3 = ((-sr * side_s) * 0.72 - sf * 0.68).normalized()
		var yaw_r: float = atan2(face_v.x, face_v.z)
		var tilt_x: float = deg_to_rad(_rng.randf_range(-9.5, 8.5))
		var tilt_z: float = deg_to_rad(_rng.randf_range(-11.0, 11.0))

		var holder: Node3D = Node3D.new()
		holder.name = "TaigaBoundaryPost_%d" % bi
		holder.position = Vector3(p_raw.x, ty - 0.12, p_raw.z)
		holder.rotation = Vector3(tilt_x, yaw_r, tilt_z)
		b_root.add_child(holder)

		var inst: Node3D = post_ps.instantiate() as Node3D
		inst.name = "BoundaryPostCAD"
		holder.add_child(inst)
		_apply_slot_materials(inst, post_slots)
		_set_subtree_vis_range(inst, 185.0)

		_add_flush_label(
			holder, "BoundaryPlateLabel",
			Vector3(0.0, 1.07, 0.069), Vector3.ZERO,
			0.76, 0.40, str(post_specs[bi][3]), str(post_specs[bi][4]), Color("#ffb000")
		)
		_add_box_proxy("BoundaryPostProxy_%d" % bi, Vector3(0.26, 1.35, 0.26), holder.position + Vector3(0.0, 0.65, 0.0), Vector3(0.0, rad_to_deg(yaw_r), 0.0))


func _build_wildlife_animal_tracks() -> void:
	## 5 authentic wolf & elk animal track trails crossing snowbanks & gravel road edges into the deep treeline!
	if DisplayServer.get_name() == "headless" or _road_ref == null:
		return
	var w_root: Node3D = Node3D.new()
	w_root.name = "TaigaWildlifeTracks"
	add_child(w_root)

	var wolf_mat: ShaderMaterial = _make_track_shader_mat(_make_wolf_track_textures(), Color(0.28, 0.37, 0.49), 0.90)
	var elk_mat: ShaderMaterial = _make_track_shader_mat(_make_elk_track_textures(), Color(0.26, 0.34, 0.46), 0.92)

	var w_quad: PlaneMesh = PlaneMesh.new()
	w_quad.size = Vector2(0.22, 0.26)
	var e_quad: PlaneMesh = PlaneMesh.new()
	e_quad.size = Vector2(0.26, 0.34)

	# 3 wolf diagonal-trot trails & 2 heavy elk cloven-hoof crossings along deep forest bends
	# Chunked per trail (~16-24m span each) so every MultiMeshInstance3D has a tight local AABB & clean visibility_range fade!
	var trails: Array[Array] = [
		[84.0,  "wolf", 24, 0.68, 0.24],
		[210.0, "elk",  20, 0.92, 0.32],
		[312.0, "wolf", 26, 0.66, -0.20],
		[426.0, "elk",  22, 0.96, 0.26],
		[506.0, "wolf", 24, 0.70, -0.28],
	]
	for ti: int in range(trails.size()):
		var tr: Array = trails[ti]
		var d_m: float = float(tr[0])
		var kind: String = str(tr[1])
		var steps: int = int(tr[2])
		var stride: float = float(tr[3])
		var skew: float = float(tr[4])
		var samp: Dictionary = _road_ref.sample_main_road_frame(d_m)
		var sp: Vector3 = samp["pos"] as Vector3
		var sr: Vector3 = samp["right"] as Vector3
		var sf: Vector3 = samp["fwd"] as Vector3
		var cross_dir: Vector3 = (sr + sf * skew).normalized()
		var lat_dir: Vector3 = Vector3(-cross_dir.z, 0.0, cross_dir.x)

		var trail_xfs: Array[Transform3D] = []
		for si: int in range(steps):
			var s_off: float = (float(si) - float(steps) * 0.5) * stride
			var meander: float = sin(float(si) * 0.42 + d_m) * 0.45
			var gait_lat: float = (0.11 if kind == "wolf" else 0.22) * (1.0 if (si % 2 == 0) else -1.0)
			var p: Vector3 = sp + cross_dir * s_off + lat_dir * (meander + gait_lat)
			var d_rd: float = _road_ref.get_distance_to_road(Vector2(p.x, p.z))
			# Crisp in snowbanks and snow-dusted center crown / edges; fade naturally in hard frozen ruts
			if d_rd > 0.75 and d_rd < 2.55 and (si % 2 == 0):
				continue
			var ty: float = _road_ref.sample_terrain_y(p.x, p.z)
			var ground_y: float = maxf(ty, ForestApproachRoad3D.GRADE_Y + 0.025) if d_rd < 4.2 else ty
			var nrm: Vector3 = _sample_terrain_normal(p.x, p.z) if d_rd >= 4.2 else Vector3.UP
			var b: Basis = _basis_aligned_to_normal(nrm, cross_dir)
			var sc: float = _rng.randf_range(0.92, 1.08)
			var xf: Transform3D = Transform3D(b.scaled_local(Vector3(sc, 1.0, sc)), Vector3(p.x, ground_y + 0.022, p.z))
			trail_xfs.append(xf)

		if not trail_xfs.is_empty():
			if kind == "wolf":
				_spawn_simple_mm(w_root, "WolfTracksTrail_%d_MM" % ti, w_quad, wolf_mat, trail_xfs, 120.0)
			else:
				_spawn_simple_mm(w_root, "ElkTracksTrail_%d_MM" % ti, e_quad, elk_mat, trail_xfs, 130.0)


func _build_persistent_snow_track_pools() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var hidden_xf: Transform3D = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.0001), Vector3(0.0, -500.0, 0.0))

	# 1. Persistent Boot Footprints MultiMesh Ring Buffer (use_custom_data=true mirrors left foot without negative det!)
	var boot_mat: ShaderMaterial = _make_track_shader_mat(_make_boot_print_textures(), Color(0.24, 0.33, 0.46), 0.95)
	var boot_quad: PlaneMesh = PlaneMesh.new()
	boot_quad.size = Vector2(0.26, 0.44)
	_footprint_mm = MultiMesh.new()
	_footprint_mm.transform_format = MultiMesh.TRANSFORM_3D
	_footprint_mm.use_custom_data = true
	_footprint_mm.mesh = boot_quad
	_footprint_mm.instance_count = MAX_FOOTPRINTS
	for i: int in range(MAX_FOOTPRINTS):
		_footprint_mm.set_instance_transform(i, hidden_xf)
		_footprint_mm.set_instance_custom_data(i, Color(0.0, 0.0, 0.0, 0.0))
	_footprint_mmi = MultiMeshInstance3D.new()
	_footprint_mmi.name = "PersistentSnowFootprints_MM"
	_footprint_mmi.multimesh = _footprint_mm
	_footprint_mmi.material_override = boot_mat
	_footprint_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_footprint_mmi.extra_cull_margin = 1200.0
	add_child(_footprint_mmi)

	# 2. Persistent Lada Snowy-Shoulder Tire Ruts MultiMesh Ring Buffer
	var rut_mat: ShaderMaterial = _make_track_shader_mat(_make_tire_rut_textures(), Color(0.24, 0.32, 0.44), 0.94)
	var rut_quad: PlaneMesh = PlaneMesh.new()
	rut_quad.size = Vector2(0.32, 0.72)
	_tire_rut_mm = MultiMesh.new()
	_tire_rut_mm.transform_format = MultiMesh.TRANSFORM_3D
	_tire_rut_mm.mesh = rut_quad
	_tire_rut_mm.instance_count = MAX_TIRE_RUTS
	for j: int in range(MAX_TIRE_RUTS):
		_tire_rut_mm.set_instance_transform(j, hidden_xf)
	_tire_rut_mmi = MultiMeshInstance3D.new()
	_tire_rut_mmi.name = "PersistentLadaTireRuts_MM"
	_tire_rut_mmi.multimesh = _tire_rut_mm
	_tire_rut_mmi.material_override = rut_mat
	_tire_rut_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tire_rut_mmi.extra_cull_margin = 1200.0
	add_child(_tire_rut_mmi)

	# 3. Rear-Wheel Cold Snow Powder Plumes (2 wispy soft-billow GPUParticles3D, zero harsh dots!)
	var sh_p: Shader = load(PATH_STEAM_SHADER) as Shader if ResourceLoader.exists(PATH_STEAM_SHADER) else null
	var btex_p: Texture2D = Sector84Volumetrics.load_steam_billow_tex() if sh_p != null else null
	_lada_powder_mat = ShaderMaterial.new()
	if sh_p != null:
		_lada_powder_mat.shader = sh_p
		if btex_p != null:
			_lada_powder_mat.set_shader_parameter("billow_tex", btex_p)
		_lada_powder_mat.set_shader_parameter("steam_color_core", Color("#d6e6f6"))
		_lada_powder_mat.set_shader_parameter("steam_color_edge", Color("#6d89a8"))
		_lada_powder_mat.set_shader_parameter("ambient_floor_color", Color("#283b52"))
		_lada_powder_mat.set_shader_parameter("density_multiplier", 0.52)
		_lada_powder_mat.set_shader_parameter("max_alpha", 0.34)
		_lada_powder_mat.set_shader_parameter("depth_fade_distance", 0.65)
		_lada_powder_mat.set_shader_parameter("near_fade_start", 0.35)
		_lada_powder_mat.set_shader_parameter("near_fade_end", 1.25)
		_lada_powder_mat.set_shader_parameter("radial_softness", 2.5)
	_owned_shaders.append(_lada_powder_mat)
	_owned_materials.append(_lada_powder_mat)

	var p_grad: Gradient = Gradient.new()
	p_grad.offsets = PackedFloat32Array([0.0, 0.16, 0.72, 1.0])
	p_grad.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.88), Color(1, 1, 1, 0.46), Color(1, 1, 1, 0.0)])
	var p_ramp: GradientTexture1D = GradientTexture1D.new()
	p_ramp.gradient = p_grad

	var p_quad: QuadMesh = QuadMesh.new()
	p_quad.size = Vector2(0.75, 0.75)
	p_quad.material = _lada_powder_mat

	for ri: int in range(2):
		var gp: GPUParticles3D = GPUParticles3D.new()
		gp.name = "LadaSnowPowderPlume_%d" % ri
		gp.amount = 36
		gp.lifetime = 1.05
		gp.local_coords = false
		gp.emitting = false
		gp.visible = false
		gp.visibility_aabb = AABB(Vector3(-12.0, -4.0, -12.0), Vector3(24.0, 10.0, 24.0))
		var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		pm.emission_sphere_radius = 0.22
		pm.direction = Vector3(0.0, 0.45, 1.0)
		pm.spread = 28.0
		pm.initial_velocity_min = 2.0
		pm.initial_velocity_max = 4.2
		pm.gravity = Vector3(0.0, -1.8, 0.0)
		pm.damping_min = 1.2
		pm.damping_max = 2.4
		pm.scale_min = 0.55
		pm.scale_max = 1.65
		pm.color_ramp = p_ramp
		gp.process_material = pm
		gp.draw_pass_1 = p_quad
		add_child(gp)
		_lada_powder_plumes.append(gp)


func _build_wind_and_brush_vfx_pools() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var sh_s: Shader = load(PATH_STEAM_SHADER) as Shader if ResourceLoader.exists(PATH_STEAM_SHADER) else null
	var btex_s: Texture2D = Sector84Volumetrics.load_steam_billow_tex() if sh_s != null else null
	_snow_flake_mat = ShaderMaterial.new()
	if sh_s != null:
		_snow_flake_mat.shader = sh_s
		if btex_s != null:
			_snow_flake_mat.set_shader_parameter("billow_tex", btex_s)
		_snow_flake_mat.set_shader_parameter("steam_color_core", Color("#d4e4f4"))
		_snow_flake_mat.set_shader_parameter("steam_color_edge", Color("#6a86a6"))
		_snow_flake_mat.set_shader_parameter("ambient_floor_color", Color("#26384e"))
		_snow_flake_mat.set_shader_parameter("density_multiplier", 0.48)
		_snow_flake_mat.set_shader_parameter("max_alpha", 0.30)
		_snow_flake_mat.set_shader_parameter("depth_fade_distance", 0.55)
		_snow_flake_mat.set_shader_parameter("near_fade_start", 0.35)
		_snow_flake_mat.set_shader_parameter("near_fade_end", 1.15)
		_snow_flake_mat.set_shader_parameter("radial_softness", 2.5)
	_owned_shaders.append(_snow_flake_mat)
	_owned_materials.append(_snow_flake_mat)

	var shed_grad: Gradient = Gradient.new()
	shed_grad.offsets = PackedFloat32Array([0.0, 0.16, 0.72, 1.0])
	shed_grad.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.88), Color(1, 1, 1, 0.44), Color(1, 1, 1, 0.0)])
	var shed_ramp: GradientTexture1D = GradientTexture1D.new()
	shed_ramp.gradient = shed_grad

	var shed_quad: QuadMesh = QuadMesh.new()
	shed_quad.size = Vector2(0.85, 0.85)
	shed_quad.material = _snow_flake_mat

	# 4 Pooled High-Bough Snow Shedding Powder Puffs (wispy frost mist, zero polka-dots!)
	for si: int in range(SNOW_SHED_POOL_SIZE):
		var gp: GPUParticles3D = GPUParticles3D.new()
		gp.name = "BoughSnowShedPuff_%d" % si
		gp.amount = 22
		gp.lifetime = 3.2
		gp.one_shot = true
		gp.explosiveness = 0.48
		gp.local_coords = false
		gp.emitting = false
		gp.visibility_aabb = AABB(Vector3(-12.0, -14.0, -12.0), Vector3(24.0, 18.0, 24.0))
		var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(1.4, 0.45, 1.4)
		pm.direction = Vector3(-0.75, -0.55, 0.30)
		pm.spread = 32.0
		pm.initial_velocity_min = 0.7
		pm.initial_velocity_max = 2.0
		pm.gravity = Vector3(-0.95, -1.35, 0.38)
		pm.turbulence_enabled = true
		pm.turbulence_noise_strength = 0.95
		pm.scale_min = 0.65
		pm.scale_max = 1.85
		pm.color_ramp = shed_ramp
		pm.anim_offset_min = 0.0
		pm.anim_offset_max = 1.0
		gp.process_material = pm
		gp.draw_pass_1 = shed_quad
		add_child(gp)
		_snow_shed_pool.append(gp)

	# 3 Pooled Sapling / Brush Contact Snow Shake-Off Powder Puffs
	var brush_quad: QuadMesh = QuadMesh.new()
	brush_quad.size = Vector2(0.58, 0.58)
	brush_quad.material = _snow_flake_mat
	for bi: int in range(BRUSH_PUFF_POOL_SIZE):
		var bgp: GPUParticles3D = GPUParticles3D.new()
		bgp.name = "BrushSnowShakePuff_%d" % bi
		bgp.amount = 14
		bgp.lifetime = 1.55
		bgp.one_shot = true
		bgp.explosiveness = 0.72
		bgp.local_coords = false
		bgp.emitting = false
		bgp.visibility_aabb = AABB(Vector3(-5.0, -3.0, -5.0), Vector3(10.0, 7.0, 10.0))
		var bpm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		bpm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		bpm.emission_sphere_radius = 0.48
		bpm.direction = Vector3(0.0, 0.58, 0.6)
		bpm.spread = 46.0
		bpm.initial_velocity_min = 0.75
		bpm.initial_velocity_max = 1.85
		bpm.gravity = Vector3(0.0, -1.65, 0.0)
		bpm.damping_min = 1.1
		bpm.damping_max = 2.2
		bpm.scale_min = 0.60
		bpm.scale_max = 1.65
		bpm.color_ramp = shed_ramp
		bpm.anim_offset_min = 0.0
		bpm.anim_offset_max = 1.0
		bgp.process_material = bpm
		bgp.draw_pass_1 = brush_quad
		add_child(bgp)
		_brush_puff_pool.append(bgp)

	if _can_audio:
		if ResourceLoader.exists(PATH_BOUGH_SHED_SFX):
			_snow_shed_sfx = AudioStreamPlayer3D.new()
			_snow_shed_sfx.name = "BoughSnowShedSFX"
			_snow_shed_sfx.stream = load(PATH_BOUGH_SHED_SFX) as AudioStream
			_snow_shed_sfx.max_distance = 58.0
			_snow_shed_sfx.unit_size = 10.0
			_snow_shed_sfx.volume_db = -9.5
			add_child(_snow_shed_sfx)

		for br_p: String in [PATH_BRUSH_RUSTLE_1, PATH_BRUSH_RUSTLE_2]:
			if ResourceLoader.exists(br_p):
				var st_br: AudioStream = load(br_p) as AudioStream
				if st_br != null:
					_brush_sfx_streams.append(st_br)
		_brush_sfx_player = AudioStreamPlayer3D.new()
		_brush_sfx_player.name = "BrushContactRustleSFX"
		_brush_sfx_player.max_distance = 28.0
		_brush_sfx_player.unit_size = 4.5
		_brush_sfx_player.volume_db = -7.0
		add_child(_brush_sfx_player)


func _make_track_shader_mat(pair: Dictionary, recessed_col: Color, opacity: float) -> ShaderMaterial:
	var sm: ShaderMaterial = ShaderMaterial.new()
	if ResourceLoader.exists(PATH_TRACK_SHADER):
		sm.shader = load(PATH_TRACK_SHADER) as Shader
	for spec: Array in [["snow_albedo_tex", PATH_SNOW3_DIFF], ["snow_normal_tex", PATH_SNOW3_NOR], ["snow_arm_tex", PATH_SNOW3_ARM]]:
		var p: String = str(spec[1])
		if ResourceLoader.exists(p):
			var tex: Texture2D = load(p) as Texture2D
			sm.set_shader_parameter(str(spec[0]), tex)
			_owned_textures.append(tex)
	var mask_t: ImageTexture = pair["mask"] as ImageTexture
	var norm_t: ImageTexture = pair["normal"] as ImageTexture
	sm.set_shader_parameter("track_mask_tex", mask_t)
	sm.set_shader_parameter("track_normal_tex", norm_t)
	sm.set_shader_parameter("recessed_tint", recessed_col)
	sm.set_shader_parameter("opacity_scale", opacity)
	_owned_textures.append(mask_t)
	_owned_textures.append(norm_t)
	_owned_shaders.append(sm)
	_owned_materials.append(sm)
	return sm


func _make_boot_print_textures() -> Dictionary:
	return _bake_imprint_pair(64, func(u: float, v: float) -> float:
		var x: float = (u - 0.5) * 2.0
		var y: float = (v - 0.5) * 2.0
		# Sole forefoot oval + heel oval + subtle lug tread bars
		var fore: float = 1.0 - smoothstep_f(0.45, 0.72, Vector2(x / 0.62, (y + 0.30) / 0.56).length())
		var heel: float = 1.0 - smoothstep_f(0.42, 0.70, Vector2(x / 0.54, (y - 0.48) / 0.36).length())
		var bridge: float = 1.0 - smoothstep_f(0.32, 0.58, Vector2(x / 0.42, (y - 0.08) / 0.26).length())
		var shape: float = clampf(maxf(maxf(fore, heel), bridge * 0.75), 0.0, 1.0)
		var lugs: float = 0.80 + 0.20 * sin(v * 34.0)
		return shape * lugs
	)


func _make_tire_rut_textures() -> Dictionary:
	return _bake_imprint_pair(64, func(u: float, v: float) -> float:
		var x: float = absf(u - 0.5) * 2.0
		var y: float = absf(v - 0.5) * 2.0
		var env_x: float = 1.0 - smoothstep_f(0.58, 0.94, x)
		var env_y: float = 1.0 - smoothstep_f(0.74, 0.99, y)
		# Soviet VAZ-2106 winter chevron tread ribs
		var chev: float = 0.72 + 0.28 * sin((v * 5.0 + absf(u - 0.5) * 2.4) * TAU)
		var groove: float = 0.82 if absf(u - 0.5) < 0.07 else 1.0
		return env_x * env_y * chev * groove
	)


func _make_wolf_track_textures() -> Dictionary:
	return _bake_imprint_pair(64, func(u: float, v: float) -> float:
		var x: float = (u - 0.5) * 2.0
		var y: float = (v - 0.5) * 2.0
		var pad: float = 1.0 - smoothstep_f(0.20, 0.44, Vector2(x / 0.68, (y - 0.24) / 0.58).length())
		var t1: float = 1.0 - smoothstep_f(0.14, 0.30, Vector2((x + 0.44) / 0.52, (y + 0.14) / 0.62).length())
		var t2: float = 1.0 - smoothstep_f(0.14, 0.30, Vector2((x + 0.16) / 0.50, (y + 0.46) / 0.62).length())
		var t3: float = 1.0 - smoothstep_f(0.14, 0.30, Vector2((x - 0.16) / 0.50, (y + 0.46) / 0.62).length())
		var t4: float = 1.0 - smoothstep_f(0.14, 0.30, Vector2((x - 0.44) / 0.52, (y + 0.14) / 0.62).length())
		return clampf(maxf(pad, maxf(maxf(t1, t2), maxf(t3, t4))), 0.0, 1.0)
	)


func _make_elk_track_textures() -> Dictionary:
	return _bake_imprint_pair(64, func(u: float, v: float) -> float:
		var x: float = (u - 0.5) * 2.0
		var y: float = (v - 0.5) * 2.0
		# Twin cloven hoof lobes + subtle trailing dewclaws
		var hl: float = 1.0 - smoothstep_f(0.24, 0.48, Vector2((x + 0.34) / 0.54, (y + 0.06) / 1.15).length())
		var hr: float = 1.0 - smoothstep_f(0.24, 0.48, Vector2((x - 0.34) / 0.54, (y + 0.06) / 1.15).length())
		var dl: float = (1.0 - smoothstep_f(0.12, 0.24, Vector2((x + 0.28) / 0.45, (y - 0.64) / 0.45).length())) * 0.72
		var dr: float = (1.0 - smoothstep_f(0.12, 0.24, Vector2((x - 0.28) / 0.45, (y - 0.64) / 0.45).length())) * 0.72
		return clampf(maxf(maxf(hl, hr), maxf(dl, dr)), 0.0, 1.0)
	)


func _bake_imprint_pair(sz: int, depth_fn: Callable) -> Dictionary:
	var depths: PackedFloat32Array = PackedFloat32Array()
	depths.resize(sz * sz)
	for py: int in range(sz):
		var v: float = (float(py) + 0.5) / float(sz)
		for px: int in range(sz):
			var u: float = (float(px) + 0.5) / float(sz)
			depths[py * sz + px] = clampf(float(depth_fn.call(u, v)), 0.0, 1.0)

	var mask_img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var norm_img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for py: int in range(sz):
		for px: int in range(sz):
			var d: float = depths[py * sz + px]
			var dl: float = depths[py * sz + maxi(px - 1, 0)]
			var dr: float = depths[py * sz + mini(px + 1, sz - 1)]
			var du: float = depths[maxi(py - 1, 0) * sz + px]
			var dd: float = depths[mini(py + 1, sz - 1) * sz + px]
			var gx: float = (dr - dl) * 2.8
			var gy: float = (dd - du) * 2.8
			var rim: float = clampf(sqrt(gx * gx + gy * gy) * (1.0 - d) * 1.4, 0.0, 1.0)
			var alpha: float = clampf(maxf(d * 1.15, rim * 0.65), 0.0, 1.0)
			mask_img.set_pixel(px, py, Color(d, rim, 0.0, alpha))
			var n: Vector3 = Vector3(gx, -gy, 1.0).normalized()
			norm_img.set_pixel(px, py, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5, 1.0))

	return {
		"mask": ImageTexture.create_from_image(mask_img),
		"normal": ImageTexture.create_from_image(norm_img),
	}


func _make_soft_puff_texture(sz: int, tint: Color) -> ImageTexture:
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half: float = float(sz) * 0.5
	for py: int in range(sz):
		for px: int in range(sz):
			var dx: float = (float(px) + 0.5 - half) / half
			var dy: float = (float(py) + 0.5 - half) / half
			var r: float = sqrt(dx * dx + dy * dy)
			var a: float = clampf(1.0 - smoothstep_f(0.12, 0.96, r), 0.0, 1.0)
			img.set_pixel(px, py, Color(tint.r, tint.g, tint.b, a * a))
	return ImageTexture.create_from_image(img)


func _sample_terrain_normal(x: float, z: float) -> Vector3:
	if _road_ref == null:
		return Vector3.UP
	var eps: float = 0.45
	var h_l: float = _road_ref.sample_terrain_y(x - eps, z)
	var h_r: float = _road_ref.sample_terrain_y(x + eps, z)
	var h_d: float = _road_ref.sample_terrain_y(x, z - eps)
	var h_u: float = _road_ref.sample_terrain_y(x, z + eps)
	return Vector3(h_l - h_r, 2.0 * eps, h_d - h_u).normalized()


static func _basis_aligned_to_normal(up_n: Vector3, fwd_hint: Vector3) -> Basis:
	var y_ax: Vector3 = up_n.normalized()
	var z_ax: Vector3 = (-fwd_hint).slide(y_ax)
	if z_ax.length_squared() < 0.0001:
		z_ax = Vector3(0.0, 0.0, 1.0).slide(y_ax)
	z_ax = z_ax.normalized()
	var x_ax: Vector3 = y_ax.cross(z_ax).normalized()
	z_ax = x_ax.cross(y_ax).normalized()
	return Basis(x_ax, y_ax, z_ax)


func _spawn_simple_mm(parent: Node3D, mm_name: String, mesh: Mesh, mat: Material, xfs: Array[Transform3D], vis_end: float) -> void:
	if xfs.is_empty():
		return
	var centroid: Vector3 = Vector3.ZERO
	for xf: Transform3D in xfs:
		centroid += xf.origin
	centroid /= float(xfs.size())
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	mmi.position = centroid
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i: int in range(xfs.size()):
		var lt: Transform3D = xfs[i]
		lt.origin -= centroid
		mm.set_instance_transform(i, lt)
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if vis_end > 0.0:
		mmi.visibility_range_end = vis_end
		mmi.visibility_range_end_margin = 25.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	parent.add_child(mmi)


func _spawn_batched_glb_multimesh(
	parent: Node3D,
	batch_name: String,
	glb_path: String,
	transforms: Array[Transform3D],
	slot_map: Dictionary,
	vis_range_end: float
) -> void:
	if transforms.is_empty() or not ResourceLoader.exists(glb_path):
		return
	var ps: PackedScene = load(glb_path) as PackedScene
	if ps == null:
		return
	var tmp: Node3D = ps.instantiate() as Node3D
	if tmp == null:
		return
	var entries: Array[Dictionary] = []
	_collect_glb_mesh_entries(tmp, Transform3D.IDENTITY, entries)

	var chunk_buckets: Dictionary = {}
	for xf: Transform3D in transforms:
		var cx: int = int(floor(xf.origin.x / 128.0))
		var cz: int = int(floor(xf.origin.z / 128.0))
		var ckey: String = "%d_%d" % [cx, cz]
		if not chunk_buckets.has(ckey):
			var arr: Array[Transform3D] = []
			chunk_buckets[ckey] = arr
		(chunk_buckets[ckey] as Array[Transform3D]).append(xf)

	for ck_v: Variant in chunk_buckets.keys():
		var ctag: String = str(ck_v).replace("-", "m")
		var cell_xfs: Array[Transform3D] = chunk_buckets[ck_v] as Array[Transform3D]
		var centroid: Vector3 = Vector3.ZERO
		for cxf: Transform3D in cell_xfs:
			centroid += cxf.origin
		centroid /= float(cell_xfs.size())
		for ei: int in range(entries.size()):
			var e: Dictionary = entries[ei]
			var mesh_r: Mesh = e["mesh"] as Mesh
			var rel_xf: Transform3D = e["xf"] as Transform3D
			var mat_name: String = str(e["mat_name"]).to_lower()
			var mat_ovr: Material = null
			for kv: Variant in slot_map.keys():
				var ks: String = str(kv).to_lower()
				if mat_name == ks or mat_name.contains(ks):
					mat_ovr = slot_map[kv] as Material
					break
			if mat_ovr == null:
				mat_ovr = e["orig_mat"] as Material
			var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
			mmi.name = "%s_%s_%d" % [batch_name, ctag, ei]
			mmi.position = centroid
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if vis_range_end > 0.0:
				mmi.visibility_range_end = vis_range_end
				mmi.visibility_range_end_margin = 30.0
				mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			var mm: MultiMesh = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh_r
			mm.instance_count = cell_xfs.size()
			for ti: int in range(cell_xfs.size()):
				var lt: Transform3D = cell_xfs[ti] * rel_xf
				lt.origin -= centroid
				mm.set_instance_transform(ti, lt)
			mmi.multimesh = mm
			if mat_ovr != null:
				mmi.material_override = mat_ovr
			parent.add_child(mmi)
	tmp.free()


func _collect_glb_mesh_entries(node: Node, acc_xf: Transform3D, out: Array[Dictionary]) -> void:
	var cur_xf: Transform3D = acc_xf
	if node is Node3D:
		cur_xf = acc_xf * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var orig_m: Material = mi.mesh.surface_get_material(0) if mi.mesh.get_surface_count() > 0 else null
			var mname: String = orig_m.resource_name if orig_m != null else mi.name
			out.append({"mesh": mi.mesh, "xf": cur_xf, "mat_name": mname, "orig_mat": orig_m})
	for ch: Node in node.get_children():
		_collect_glb_mesh_entries(ch, cur_xf, out)


func _apply_slot_materials(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				var sname: String = smat.resource_name.to_lower() if smat != null else mi.name.to_lower()
				for kv: Variant in slot_map.keys():
					var ks: String = str(kv).to_lower()
					if sname == ks or sname.contains(ks):
						mi.set_surface_override_material(si, slot_map[kv] as Material)
						break
	for ch: Node in node.get_children():
		_apply_slot_materials(ch, slot_map)


func _set_subtree_vis_range(root: Node, end_m: float) -> void:
	if root is GeometryInstance3D:
		var gi: GeometryInstance3D = root as GeometryInstance3D
		gi.visibility_range_end = end_m
		gi.visibility_range_end_margin = 28.0
		gi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	for ch: Node in root.get_children():
		_set_subtree_vis_range(ch, end_m)


func _add_flush_label(
	parent: Node3D,
	s_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	pw: float,
	ph: float,
	title_txt: String,
	sub_txt: String,
	col: Color
) -> void:
	var root: Node3D = Node3D.new()
	root.name = s_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	var title_has_cyr: bool = false
	for ci_t: int in range(title_txt.length()):
		if title_txt.unicode_at(ci_t) > 127:
			title_has_cyr = true
			break
	var lbl: Label3D = Label3D.new()
	lbl.name = "TitleLabel"
	lbl.text = title_txt
	lbl.font = _get_cyr_font() if title_has_cyr else _get_eng_font()
	lbl.font_size = 36
	lbl.pixel_size = clampf((pw * 0.86) / maxf(float(title_txt.length()) * 22.0, 1.0), 0.0005, ph * 0.0090)
	lbl.modulate = col
	lbl.outline_size = 4
	lbl.outline_modulate = Color("#050706")
	lbl.shaded = true
	lbl.position = Vector3(0.0, ph * 0.22, 0.002)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var s_lines: PackedStringArray = sub_txt.split("\n")
		var max_s_len: int = 1
		for sl: String in s_lines:
			max_s_len = maxi(max_s_len, sl.length())
		var sub: Label3D = Label3D.new()
		sub.name = "SubLabel"
		sub.text = sub_txt
		sub.font = _get_cyr_font()
		sub.font_size = 26
		var fit_w: float = (pw * 0.88) / maxf(float(max_s_len) * 16.0, 1.0)
		var fit_h: float = (ph * 0.48) / maxf(float(s_lines.size()) * 32.0, 1.0)
		sub.pixel_size = clampf(minf(fit_w, fit_h), 0.0004, 0.0065)
		sub.modulate = Color("#f0e8d0")
		sub.outline_size = 4
		sub.outline_modulate = Color("#050706")
		sub.shaded = true
		sub.position = Vector3(0.0, -ph * 0.16, 0.002)
		root.add_child(sub)


func _add_box_proxy(p_name: String, sz: Vector3, pos: Vector3, rot_deg: Vector3) -> void:
	if _static_body == null:
		return
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = pos
	cs.rotation_degrees = rot_deg
	_static_body.add_child(cs)
	_proxy_count += 1


func _make_pbr_std(
	m_name: String,
	diff_p: String,
	nor_p: String,
	arm_p: String,
	tint: Color,
	uv_sc: Vector3,
	met: float,
	rgh: float,
	nor_scale: float = 1.0
) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = tint
	m.metallic = met
	m.roughness = rgh
	m.uv1_scale = uv_sc
	if not diff_p.is_empty() and ResourceLoader.exists(diff_p):
		var td: Texture2D = load(diff_p) as Texture2D
		if td != null:
			m.albedo_texture = td
			_owned_textures.append(td)
	if not nor_p.is_empty() and ResourceLoader.exists(nor_p):
		var tn: Texture2D = load(nor_p) as Texture2D
		if tn != null:
			m.normal_enabled = true
			m.normal_texture = tn
			m.normal_scale = nor_scale
			_owned_textures.append(tn)
	if not arm_p.is_empty() and ResourceLoader.exists(arm_p):
		var ta: Texture2D = load(arm_p) as Texture2D
		if ta != null:
			m.ao_enabled = true
			m.ao_texture = ta
			m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			m.roughness_texture = ta
			m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
			_owned_textures.append(ta)
	_owned_materials.append(m)
	return m


func _get_eng_font() -> Font:
	if _eng_font == null and ResourceLoader.exists(PATH_KREMLIN_FONT):
		_eng_font = load(PATH_KREMLIN_FONT) as Font
	if _eng_font == null:
		return _get_cyr_font()
	return _eng_font


func _get_cyr_font() -> SystemFont:
	if _cyr_font == null:
		_cyr_font = SystemFont.new()
		_cyr_font.font_names = PackedStringArray(["Consolas", "Courier New", "Liberation Mono", "DejaVu Sans Mono"])
	return _cyr_font


static func smoothstep_f(edge0: float, edge1: float, x: float) -> float:
	var t: float = clampf((x - edge0) / maxf(edge1 - edge0, 0.0001), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)
