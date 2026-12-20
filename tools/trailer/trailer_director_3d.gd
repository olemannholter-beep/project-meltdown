class_name TrailerDirector3D
extends Node

## Deterministic 30 FPS Cinematic Trailer Camera & Scene Choreographer for Sector 84 (V6).
## 11-Shot sequence (~61.20s after pure fadeblack transitions):
##   1. Siberian Taiga Forest — High Overhead Tracking Shot of Lada VAZ-2106 Driving Eastbound
##   2. Lada 2106 Dashboard POV — Wipers, Live Mirror & Tier 3 Red-Eyed Watcher Through Windshield
##   3. Siberian Taiga Clearing — Left-to-Right Pine-Trunk 3D Title Drop w/ Lada Drive-Past
##   4. Outside Compound — Sweeping Aerial Drone across KPP-1, ABK-4, Banners & Cooling Towers
##   5. Floor 1 Lobby — Overhauled Ceremonial Interior Carpet Glide
##   6. Soviet Stairwell — Vertical Crane Drop Down Center Well (F1 -> B1)
##   7. North Hallway — Signature Floor-to-Corridor Rise w/ Brownout Dip (CENTERPIECE)
##   8. Floor 2 Control Room A — Tight Macro-Glide Across Live 8-Monitor CCTV Wall
##   9. Reactor Hall — Boiling Blue Cherenkov Pool -> Elena Caps & RZM-488 Gantry Reveal
##  10. Floor 3 K.O.M.R.A.D.-84 Server Cathedral — Clean Under-Cable Push into CRT Core Eye
##  11. Turbine Hall — 6kV HV Switchgear Arc-Flash Short-Out -> Crimson Blackout & Title Card

const FPS: int = 30
const DEFAULT_WARMUP_FRAMES: int = 24
const OUTPUT_TIMELINE_PATH: String = "res://.qa_shots/trailer_build/timeline.json"
const OUTPUT_OVERRIDE_TIMELINE_PATH: String = "res://.qa_shots/trailer_build/timeline_override.json"

var _single_shot_filter: String = ""

var _scene: TurbineHallScene = null
var _cam: Camera3D = null
var _shots: Array[Dictionary] = []
var _shot_idx: int = -1
var _shot_frame: int = 0
var _total_frame: int = 0
var _in_warmup: bool = true
var _current_warmup_frames: int = DEFAULT_WARMUP_FRAMES
var _timeline_entries: Array[Dictionary] = []
var _active_start_frame: int = 0
var _warmup_start_frame: int = 0
var _finished: bool = false
var _flora_catalog: TaigaFloraV1Catalog = null
var _title_rig_root: Node3D = null
var _trailer_watcher_root: Node3D = null
var _trailer_watcher_mats: Array[ShaderMaterial] = []
var _watcher_tree_root: Node3D = null
var _watcher_tree_pos: Vector3 = Vector3.ZERO
var _watcher_tree_fwd: Vector3 = Vector3.RIGHT
var _watcher_tree_right: Vector3 = Vector3(0.0, 0.0, 1.0)

var _watcher_world_pos: Vector3 = Vector3.ZERO
var _corvids_flushed: bool = false


func setup(scene_node: TurbineHallScene) -> void:
	_scene = scene_node
	_cam = scene_node.entry_camera if scene_node != null else null
	_configure_shots()
	_build_opening_tree_title_rig()
	_build_trailer_watcher_rig()
	_reset_watchers_cleanly(true)
	if _shots.size() > 0:
		_begin_shot(0)


func _exit_tree() -> void:
	_reset_watchers_cleanly(false)
	_cleanup_title_rig()
	_scene = null
	_cam = null
	_shots.clear()
	_timeline_entries.clear()


func _cleanup_title_rig() -> void:
	if _title_rig_root != null and is_instance_valid(_title_rig_root):
		_title_rig_root.queue_free()
	_title_rig_root = null
	if _trailer_watcher_root != null and is_instance_valid(_trailer_watcher_root):
		_trailer_watcher_root.queue_free()
	_trailer_watcher_root = null
	_trailer_watcher_mats.clear()
	if _watcher_tree_root != null and is_instance_valid(_watcher_tree_root):
		_watcher_tree_root.queue_free()
	_watcher_tree_root = null
	if _flora_catalog != null:
		_flora_catalog.dispose()
		_flora_catalog = null


func _build_trailer_watcher_rig() -> void:
	if _scene == null:
		return
	if _trailer_watcher_root != null and is_instance_valid(_trailer_watcher_root):
		_trailer_watcher_root.queue_free()
	if _watcher_tree_root != null and is_instance_valid(_watcher_tree_root):
		_watcher_tree_root.queue_free()
	_trailer_watcher_mats.clear()

	# Real dark Scots pine trunk on the left snowy shoulder anchoring the peeking Watcher
	_watcher_tree_root = Node3D.new()
	_watcher_tree_root.name = "TrailerWatcherPineTree"
	_watcher_tree_root.visible = false
	_watcher_tree_root.scale = Vector3(1.25, 1.15, 1.25)
	_watcher_tree_root.rotation_degrees = Vector3(0.0, 14.0, 0.0)
	_scene.add_child(_watcher_tree_root)

	if _flora_catalog != null:
		var pack: TaigaFloraV1Catalog.CachedLODPack = _flora_catalog.get_lod_pack(
			TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M,
			0
		)
		if pack != null:
			if pack.bark_mesh != null:
				var bark_mi: MeshInstance3D = MeshInstance3D.new()
				bark_mi.name = "PineBark"
				bark_mi.mesh = pack.bark_mesh
				bark_mi.material_override = pack.bark_mat
				bark_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				_watcher_tree_root.add_child(bark_mi)
			if pack.foliage_mesh != null:
				var foliage_mi: MeshInstance3D = MeshInstance3D.new()
				foliage_mi.name = "PineFoliage"
				foliage_mi.mesh = pack.foliage_mesh
				foliage_mi.material_override = pack.foliage_mat
				_watcher_tree_root.add_child(foliage_mi)

	# Subtle Tier 2 pale bone-white human-proportioned eyes (0.17m spacing, eye_scale 1.45)
	_trailer_watcher_root = Node3D.new()
	_trailer_watcher_root.name = "TrailerEerieWatcherRig"
	_trailer_watcher_root.visible = false
	_scene.add_child(_trailer_watcher_root)

	var eye_sh: Shader = load("res://modules/exterior/shaders/taiga_watcher_eyes.gdshader") as Shader
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(0.095, 0.095)

	var offsets_x: Array[float] = [-0.095, 0.095]
	var eye_names: Array[String] = ["EyeL", "EyeR"]
	for ei: int in range(2):
		var mat: ShaderMaterial = ShaderMaterial.new()
		if eye_sh != null:
			mat.shader = eye_sh
		mat.set_shader_parameter("core_color", Color("#e6f2d8"))
		mat.set_shader_parameter("halo_color", Color("#768e78"))
		mat.set_shader_parameter("eye_scale", 2.05)
		mat.set_shader_parameter("blink_scale_y", 1.0)
		mat.set_shader_parameter("intensity", 0.0)
		mat.set_shader_parameter("flare_boost", 1.0)
		_trailer_watcher_mats.append(mat)

		var eye_mi: MeshInstance3D = MeshInstance3D.new()
		eye_mi.name = eye_names[ei]
		eye_mi.mesh = quad
		eye_mi.material_override = mat
		eye_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		eye_mi.position = Vector3(offsets_x[ei], 0.0, 0.0)
		_trailer_watcher_root.add_child(eye_mi)


func _set_trailer_watcher_eye_params(intensity: float, flare_boost: float) -> void:
	for mat: ShaderMaterial in _trailer_watcher_mats:
		if mat != null:
			mat.set_shader_parameter("intensity", intensity)
			mat.set_shader_parameter("flare_boost", flare_boost)


func _get_watchers() -> TaigaForestWatchers3D:
	if _scene == null or _scene.exterior_compound == null:
		return null
	var imm: TaigaImmersionRig3D = _scene.exterior_compound.get_taiga_immersion_rig()
	if imm == null:
		return null
	return imm.get_forest_watchers()


func _reset_watchers_cleanly(freeze_spawning: bool) -> void:
	var watchers: TaigaForestWatchers3D = _get_watchers()
	if watchers != null and is_instance_valid(watchers):
		watchers.qa_clear_all()
		watchers.qa_set_freeze_spawning(freeze_spawning)
	_set_trailer_watcher_eye_params(0.0, 1.0)
	_corvids_flushed = false


func _setup_shot2_watcher_and_tree() -> void:
	var fallback_tree: Vector3 = Vector3(-425.0, 4.30, -82.0)
	if _scene == null or _scene.exterior_compound == null:
		_watcher_tree_pos = fallback_tree
		_watcher_tree_fwd = Vector3.RIGHT
		_watcher_tree_right = Vector3(0.0, 0.0, 1.0)
		_watcher_world_pos = fallback_tree + Vector3(0.0, 1.78, 0.44)
		return
	var fr: ForestApproachRoad3D = _scene.exterior_compound.get_forest_road()
	if fr == null:
		return
	var curve: Curve3D = fr.get_road_curve()
	var total_len: float = fr.get_total_length()
	if curve == null or total_len <= 10.0:
		return

	var d0: float = clampf(0.635 * total_len, 0.0, total_len - 4.0)
	var p_ahead: Vector3 = curve.sample_baked(d0)
	var p_next: Vector3 = curve.sample_baked(clampf(d0 + 3.0, 0.5, total_len))
	var fwd_ahead: Vector3 = p_next - p_ahead
	fwd_ahead.y = 0.0
	if fwd_ahead.length_squared() < 0.0001:
		fwd_ahead = Vector3.RIGHT
	fwd_ahead = fwd_ahead.normalized()
	var right_ahead: Vector3 = fwd_ahead.cross(Vector3.UP).normalized()

	var w_xz: Vector3 = p_ahead - right_ahead * 4.5
	var ground_y: float = fr.sample_terrain_y(w_xz.x, w_xz.z)
	_watcher_tree_pos = Vector3(w_xz.x, ground_y - 0.12, w_xz.z)
	_watcher_tree_fwd = fwd_ahead
	_watcher_tree_right = right_ahead
	_watcher_world_pos = (
		Vector3(_watcher_tree_pos.x, ground_y + 1.66, _watcher_tree_pos.z)
		+ right_ahead * 0.42
		- fwd_ahead * 0.14
	)
	if _watcher_tree_root != null and is_instance_valid(_watcher_tree_root):
		_watcher_tree_root.global_position = _watcher_tree_pos


func _build_opening_tree_title_rig() -> void:
	if _scene == null:
		return
	_cleanup_title_rig()

	_title_rig_root = Node3D.new()
	_title_rig_root.name = "TrailerOpeningTreeTitleRig"
	_scene.add_child(_title_rig_root)

	_flora_catalog = TaigaFloraV1Catalog.new()
	_flora_catalog.ensure_initialized()
	_flora_catalog.set_wind_params(0.75, 0.14, 0.10)

	var pack: TaigaFloraV1Catalog.CachedLODPack = _flora_catalog.get_lod_pack(
		TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M,
		0
	)
	if pack != null:
		var tree_root: Node3D = Node3D.new()
		tree_root.name = "ForegroundScotsPine"
		tree_root.position = Vector3(-281.0, 4.32, -46.20)
		tree_root.scale = Vector3(1.55, 1.35, 1.55)
		tree_root.rotation_degrees = Vector3(0.0, 22.0, 0.0)
		_title_rig_root.add_child(tree_root)

		if pack.bark_mesh != null:
			var bark_mi: MeshInstance3D = MeshInstance3D.new()
			bark_mi.name = "PineBark"
			bark_mi.mesh = pack.bark_mesh
			bark_mi.material_override = pack.bark_mat
			bark_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			tree_root.add_child(bark_mi)

		if pack.foliage_mesh != null:
			var foliage_mi: MeshInstance3D = MeshInstance3D.new()
			foliage_mi.name = "PineFoliage"
			foliage_mi.mesh = pack.foliage_mesh
			foliage_mi.material_override = pack.foliage_mat
			tree_root.add_child(foliage_mi)

	var rim_light: OmniLight3D = OmniLight3D.new()
	rim_light.name = "PineBarkMoonRim"
	rim_light.position = Vector3(-281.55, 7.20, -45.10)
	rim_light.light_color = Color(0.68, 0.80, 0.96, 1.0)
	rim_light.light_energy = 1.6
	rim_light.omni_range = 5.5
	rim_light.shadow_enabled = false
	_title_rig_root.add_child(rim_light)

	var title_root: Node3D = Node3D.new()
	title_root.name = "Title3DAssembly"
	title_root.position = Vector3(-275.80, 7.45, -42.15)
	title_root.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	_title_rig_root.add_child(title_root)

	var kremlin_font: Font = load("res://assets/fonts/kremlin.ttf") as Font

	var main_lbl: Label3D = Label3D.new()
	main_lbl.name = "MainTitleLabel3D"
	main_lbl.text = "MELTDOWN IS PROPAGANDA"
	if kremlin_font != null:
		main_lbl.font = kremlin_font
	main_lbl.font_size = 96
	main_lbl.pixel_size = 0.0050
	main_lbl.modulate = Color("#e6dec3")
	main_lbl.outline_size = 14
	main_lbl.outline_modulate = Color(0.02, 0.02, 0.02, 0.94)
	main_lbl.shaded = false
	main_lbl.no_depth_test = false
	main_lbl.double_sided = false
	main_lbl.position = Vector3(0.0, 0.08, 0.0)
	main_lbl.set_meta("_signage_physicalized", true)
	title_root.add_child(main_lbl)

	var bar_mi: MeshInstance3D = MeshInstance3D.new()
	bar_mi.name = "CrimsonAccentBar"
	var bar_mesh: BoxMesh = BoxMesh.new()
	bar_mesh.size = Vector3(3.00, 0.024, 0.01)
	bar_mi.mesh = bar_mesh
	var bar_mat: StandardMaterial3D = StandardMaterial3D.new()
	bar_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bar_mat.albedo_color = Color("#ff2a2a")
	bar_mi.material_override = bar_mat
	bar_mi.position = Vector3(0.0, -0.28, 0.0)
	title_root.add_child(bar_mi)

	var sub_lbl: Label3D = Label3D.new()
	sub_lbl.name = "SubtitleLabel3D"
	sub_lbl.text = "A SOVIET NIGHT SHIFT SIMULATOR"
	if kremlin_font != null:
		sub_lbl.font = kremlin_font
	sub_lbl.font_size = 44
	sub_lbl.pixel_size = 0.0040
	sub_lbl.modulate = Color("#ff2a2a")
	sub_lbl.outline_size = 10
	sub_lbl.outline_modulate = Color(0.02, 0.02, 0.02, 0.92)
	sub_lbl.shaded = false
	sub_lbl.no_depth_test = false
	sub_lbl.double_sided = false
	sub_lbl.position = Vector3(0.0, -0.52, 0.0)
	sub_lbl.set_meta("_signage_physicalized", true)
	title_root.add_child(sub_lbl)


static func smoothstep_range(edge0: float, edge1: float, x: float) -> float:
	if is_equal_approx(edge0, edge1):
		return 0.0 if x < edge0 else 1.0
	var t: float = clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _configure_shots() -> void:
	_shots = [
		{
			"id": "shot1_taiga_lada_drive",
			"duration_sec": 5.60,
			"warmup_frames": 36,
			"forced_floor": 1,
			"zones": PackedStringArray([]),
		},
		{
			"id": "shot2_lada_dashboard_watcher",
			"duration_sec": 6.60,
			"warmup_frames": 24,
			"forced_floor": 1,
			"zones": PackedStringArray([]),
		},
		{
			"id": "shot3_tree_title_reveal",
			"duration_sec": 7.60,
			"warmup_frames": 24,
			"forced_floor": 1,
			"zones": PackedStringArray([]),
		},
		{
			"id": "shot4_compound_aerial_sweep",
			"duration_sec": 5.60,
			"warmup_frames": 24,
			"forced_floor": 1,
			"zones": PackedStringArray([]),
		},
		{
			"id": "shot5_lobby_glide",
			"duration_sec": 4.80,
			"warmup_frames": 30,
			"forced_floor": 1,
			"zones": PackedStringArray([]),
		},
		{
			"id": "shot6_stairwell_drop",
			"duration_sec": 4.50,
			"warmup_frames": 24,
			"forced_floor": 0,
			"zones": PackedStringArray(["north"]),
		},
		{
			"id": "shot7_hallway_rise",
			"duration_sec": 6.80,
			"warmup_frames": 24,
			"forced_floor": 0,
			"zones": PackedStringArray(["north", "reactor", "turbine"]),
		},
		{
			"id": "shot8_control_room_cctv",
			"duration_sec": 5.50,
			"warmup_frames": 30,
			"forced_floor": 2,
			"zones": PackedStringArray(["turbine", "reactor", "north", "approach"]),
		},
		{
			"id": "shot9_reactor_cherenkov_rzm",
			"duration_sec": 6.20,
			"warmup_frames": 24,
			"forced_floor": 0,
			"zones": PackedStringArray(["reactor", "north"]),
		},
		{
			"id": "shot10_komrad_eye_push",
			"duration_sec": 5.60,
			"warmup_frames": 30,
			"forced_floor": 3,
			"zones": PackedStringArray([]),
		},
		{
			"id": "shot11_switchgear_blackout_climax",
			"duration_sec": 10.60,
			"warmup_frames": 24,
			"forced_floor": 0,
			"zones": PackedStringArray(["turbine", "approach"]),
		},
	]
	_single_shot_filter = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--trailer-shot="):
			_single_shot_filter = arg.substr("--trailer-shot=".length()).strip_edges()
	if not _single_shot_filter.is_empty():
		var filtered: Array[Dictionary] = []
		for spec: Dictionary in _shots:
			if str(spec["id"]) == _single_shot_filter:
				filtered.append(spec)
		if filtered.size() > 0:
			_shots = filtered
			print("[TRAILER] Single-shot capture filter active: ", _single_shot_filter)


func _begin_shot(idx: int) -> void:
	_shot_idx = idx
	_shot_frame = 0
	_in_warmup = true
	_warmup_start_frame = _total_frame
	var spec: Dictionary = _shots[idx]
	_current_warmup_frames = int(spec.get("warmup_frames", DEFAULT_WARMUP_FRAMES))
	_apply_shot_environment(str(spec["id"]), spec)
	_apply_shot_pose(str(spec["id"]), 0.0)


func _apply_shot_environment(shot_id: String, spec: Dictionary) -> void:
	if _scene == null:
		return
	var forced_floor: int = int(spec.get("forced_floor", 0))
	var zones: PackedStringArray = spec.get("zones", PackedStringArray()) as PackedStringArray
	_scene.set_trailer_zone_override(true, forced_floor, zones)

	var is_exterior_shot: bool = (
		shot_id == "shot1_taiga_lada_drive"
		or shot_id == "shot2_lada_dashboard_watcher"
		or shot_id == "shot3_tree_title_reveal"
		or shot_id == "shot4_compound_aerial_sweep"
	)
	if _cam != null:
		_cam.far = 2400.0 if is_exterior_shot else 220.0
	if _title_rig_root != null and is_instance_valid(_title_rig_root):
		_title_rig_root.visible = (shot_id == "shot3_tree_title_reveal")
	if _trailer_watcher_root != null and is_instance_valid(_trailer_watcher_root):
		_trailer_watcher_root.visible = (shot_id == "shot2_lada_dashboard_watcher")
	if _watcher_tree_root != null and is_instance_valid(_watcher_tree_root):
		_watcher_tree_root.visible = (shot_id == "shot2_lada_dashboard_watcher")

	_reset_watchers_cleanly(true)

	if _scene.hall_shell != null:
		_scene.hall_shell.set_bulkhead_door_open_immediate(0.915)
	if _scene.approach_hallway != null:
		_scene.approach_hallway.set_south_door_open_immediate(0.0)
	if _scene.hv_switchgear != null:
		_scene.hv_switchgear.set_door_open_immediate(0.0)
		_scene.hv_switchgear.set_arc_showcase_mode(false)
	if _scene.reactor_hall != null and _scene.reactor_hall.has_method("qa_set_pool_boil_preview"):
		_scene.reactor_hall.call("qa_set_pool_boil_preview", false)

	match shot_id:
		"shot1_taiga_lada_drive":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(1, 1.0)
			_set_kpp_state(true, true, false)
		"shot2_lada_dashboard_watcher":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(1, 1.0)
			_set_kpp_state(true, true, false)
			_setup_shot2_watcher_and_tree()
		"shot3_tree_title_reveal":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(1, 1.0)
			_set_kpp_state(true, true, false)
		"shot4_compound_aerial_sweep":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(1, 1.0)
			_set_kpp_state(true, true, false)
		"shot5_lobby_glide":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			GameState.set_security_clearance_level(3)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(1, 1.0)
		"shot6_stairwell_drop":
			_set_game_power_and_temp(40.0, 30.0, 26.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(0, 0.0)
		"shot7_hallway_rise":
			_set_game_power_and_temp(40.0, 30.0, 26.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			if _scene.north_hallway != null:
				_scene.north_hallway.set_airlock_door_open_immediate(0, 0.98)
				_scene.north_hallway.set_airlock_door_open_immediate(1, 1.0)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(0, 0.35)
		"shot8_control_room_cctv":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			GameState.set_security_clearance_level(3)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(2, 1.0)
		"shot9_reactor_cherenkov_rzm":
			_set_game_power_and_temp(40.0, 30.0, 26.0, 1120.0)
			_scene.set_trailer_radiation(0.06)
			if _scene.north_hallway != null:
				_scene.north_hallway.set_airlock_door_open_immediate(0, 0.98)
				_scene.north_hallway.set_airlock_door_open_immediate(1, 1.0)
			if _scene.reactor_hall != null and _scene.reactor_hall.has_method("qa_set_pool_boil_preview"):
				_scene.reactor_hall.call("qa_set_pool_boil_preview", true)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(0, 0.0)
		"shot10_komrad_eye_push":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			GameState.set_security_clearance_level(3)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(3, 1.0)
		"shot11_switchgear_blackout_climax":
			_set_game_power_and_temp(60.0, 60.0, 18.0, 1100.0)
			_scene.set_trailer_radiation(0.12)
			_scene.set_trailer_rotor_deg(3, 185.0)
			if _scene.hv_switchgear != null:
				_scene.hv_switchgear.set_door_open_immediate(0.65)
				_scene.hv_switchgear.set_arc_showcase_mode(true)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(0, 0.0)


func _set_kpp_state(boom_open: bool, floodlights: bool, alarm_test: bool) -> void:
	if _scene == null or _scene.exterior_compound == null:
		return
	var kpp: KPPGatehouse3D = _scene.exterior_compound.get_kpp_gatehouse()
	if kpp != null:
		kpp.set_boom_open_immediate(boom_open)
		kpp.set_floodlights_enabled(floodlights, false)
		kpp.set_alarm_test(alarm_test, false)


func _pose_lada_on_forest_curve(
	dist_frac: float,
	speed_mps: float,
	headlight_mode: int,
	wipers_on: bool = false,
	mirror_preview: bool = false,
	wiper_phase_override: float = -1.0
) -> Dictionary:
	var fallback: Dictionary = {"pos": Vector3(-515.0, 4.42, -52.0), "fwd": Vector3.RIGHT, "yaw_deg": -90.0}
	if _scene == null or _scene.exterior_compound == null:
		return fallback
	var fr: ForestApproachRoad3D = _scene.exterior_compound.get_forest_road()
	var lada: Lada2106Vehicle3D = _scene.exterior_compound.get_lada_vehicle()
	if fr == null or lada == null:
		return fallback
	var curve: Curve3D = fr.get_road_curve()
	var total_len: float = fr.get_total_length()
	if curve == null or total_len <= 10.0:
		return fallback

	var d0: float = clampf(dist_frac, 0.0, 0.995) * total_len
	d0 = clampf(d0, 0.0, total_len - 3.5)
	var p0: Vector3 = curve.sample_baked(d0)
	var p1: Vector3 = curve.sample_baked(clampf(d0 + 3.0, 0.5, total_len))
	var p2: Vector3 = curve.sample_baked(clampf(d0 + 10.0, 1.0, total_len))

	var fwd: Vector3 = p1 - p0
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		fwd = Vector3.RIGHT
	fwd = fwd.normalized()

	var fwd2: Vector3 = p2 - p1
	fwd2.y = 0.0
	if fwd2.length_squared() < 0.0001:
		fwd2 = fwd
	fwd2 = fwd2.normalized()

	var yaw_deg: float = rad_to_deg(atan2(-fwd.x, -fwd.z))
	var steer_norm: float = clampf(fwd.cross(fwd2).y * 3.2, -0.45, 0.45)
	var world_pos: Vector3 = Vector3(p0.x, 4.42, p0.z)
	lada.qa_set_visual_pose(
		world_pos,
		yaw_deg,
		speed_mps,
		steer_norm,
		2850.0,
		3,
		headlight_mode,
		true,
		false,
		0.0,
		false,
		false,
		wipers_on,
		mirror_preview,
		wiper_phase_override
	)
	return {"pos": world_pos, "fwd": fwd, "yaw_deg": yaw_deg}


func _set_game_power_and_temp(cooling: float, defense: float, facility: float, temp_c: float) -> void:
	var allow_rl: bool = (cooling + defense + facility) > Sector84Types.SAFE_MW_LIMIT
	GameState.set_rail_mw(Sector84Types.PowerRail.COOLING, cooling, allow_rl)
	GameState.set_rail_mw(Sector84Types.PowerRail.DEFENSE, defense, allow_rl)
	GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, facility, allow_rl)
	GameState.set_core_temp(temp_c)


func _apply_shot_pose(shot_id: String, u: float) -> void:
	if _cam == null or _scene == null:
		return
	var pos: Vector3 = Vector3.ZERO
	var target: Vector3 = Vector3.FORWARD
	var up_vec: Vector3 = Vector3.UP
	var fov: float = 65.0

	match shot_id:
		"shot1_taiga_lada_drive":
			var d_frac: float = lerpf(0.36, 0.54, u)
			var l_info: Dictionary = _pose_lada_on_forest_curve(d_frac, 17.0, 2)
			var lpos: Vector3 = l_info["pos"] as Vector3
			var lfwd: Vector3 = l_info["fwd"] as Vector3
			pos = lpos + Vector3(lerpf(-14.0, -8.0, u), lerpf(35.0, 26.0, u), lerpf(18.0, 13.0, u))
			target = lpos + lfwd * lerpf(8.0, 11.0, u) + Vector3(0.0, 0.6, 0.0)
			fov = lerpf(54.0, 50.0, u)
		"shot2_lada_dashboard_watcher":
			var d_dash: float = lerpf(0.56, 0.665, u)
			var l_dash: Dictionary = _pose_lada_on_forest_curve(
				d_dash,
				10.5,
				2,
				true,
				true,
				u * TAU * 3.0
			)
			var lfwd_d: Vector3 = l_dash["fwd"] as Vector3
			var lada_pos: Vector3 = l_dash["pos"] as Vector3
			var lada_d: Lada2106Vehicle3D = _scene.exterior_compound.get_lada_vehicle() if _scene.exterior_compound != null else null
			var eye_world: Vector3 = lada_pos + Vector3(0.0, 1.19, 0.0)
			if lada_d != null:
				eye_world = lada_d.global_transform * (Lada2106Vehicle3D.COCKPIT_EYE_LOCAL + Vector3(0.0, -0.04, 0.08))
			var right_d: Vector3 = lfwd_d.cross(Vector3.UP).normalized()
			var fwd_target: Vector3 = eye_world + lfwd_d * 28.0 + right_d * 1.4 + Vector3(0.0, -0.25, 0.0)
			var peek_u: float = smoothstep_range(0.24, 0.52, u) * (1.0 - smoothstep_range(0.58, 0.85, u))
			var crow_lift_u: float = smoothstep_range(0.54, 0.94, u)
			pos = eye_world
			target = fwd_target.lerp(_watcher_world_pos, peek_u * 0.42) + Vector3(0.0, 0.85 * crow_lift_u, 0.0)
			fov = lerpf(68.0, 64.0, smoothstep_range(0.45, 1.0, u))

			# Physical slide-behind-bark Watcher retreat as headlights sweep the pine trunk
			var slip_u: float = smoothstep_range(0.46, 0.56, u)
			var cur_eye_pos: Vector3 = (
				_watcher_world_pos
				- _watcher_tree_right * (0.58 * slip_u)
				+ _watcher_tree_fwd * (0.24 * slip_u)
			)
			if _trailer_watcher_root != null and is_instance_valid(_trailer_watcher_root):
				_trailer_watcher_root.global_position = cur_eye_pos
				var to_cam_xz: Vector3 = eye_world - cur_eye_pos
				to_cam_xz.y = 0.0
				if to_cam_xz.length_squared() > 0.001:
					_trailer_watcher_root.global_transform = Transform3D(
						Basis.looking_at(-to_cam_xz.normalized(), Vector3.UP),
						cur_eye_pos
					)

			if u < 0.14:
				_set_trailer_watcher_eye_params(lerpf(0.0, 0.72, u / 0.14), 1.0)
			elif u < 0.46:
				_set_trailer_watcher_eye_params(lerpf(0.72, 1.15, (u - 0.14) / 0.32), 1.0)
			elif u < 0.58:
				_set_trailer_watcher_eye_params(lerpf(1.15, 0.0, (u - 0.46) / 0.12), 1.0)
			else:
				_set_trailer_watcher_eye_params(0.0, 1.0)

			# Burst 16-bird low-swoop winter crow roost flock right through windshield at u=0.48
			if not _in_warmup and not _corvids_flushed and u >= 0.48:
				_corvids_flushed = true
				if _scene.exterior_compound != null:
					var imm: TaigaImmersionRig3D = _scene.exterior_compound.get_taiga_immersion_rig()
					if imm != null:
						var corvids: TaigaCorvidFlocks3D = imm.get_corvid_flocks()
						if corvids != null:
							var crown_pos: Vector3 = _watcher_tree_pos + Vector3(0.0, 2.5, 0.0) + _watcher_tree_fwd * 12.0
							corvids.qa_trigger_flush_at(crown_pos, lada_pos, lfwd_d, _scene.exterior_compound, true)
		"shot3_tree_title_reveal":
			_pose_lada_on_forest_curve(lerpf(0.850, 0.995, u), 14.5, 2)
			pos = Vector3(-282.05, 7.15, -46.78).lerp(Vector3(-282.05, 7.25, -41.90), u)
			target = Vector3(-274.0, 7.25, -48.90).lerp(Vector3(-274.0, 7.50, -42.15), u)
			fov = 48.0
		"shot4_compound_aerial_sweep":
			if _scene.exterior_compound != null:
				var lada_c: Lada2106Vehicle3D = _scene.exterior_compound.get_lada_vehicle()
				if lada_c != null:
					var cx: float = lerpf(-168.0, -52.0, u)
					lada_c.qa_set_visual_pose(Vector3(cx, 4.42, -38.4), -90.0, 18.7, 0.0, 3100.0, 3, 2, true, false, 0.0, false, false, false, false)
			pos = Vector3(-162.0, 34.0, -76.0).lerp(Vector3(-62.0, 20.0, -14.0), u)
			target = Vector3(-55.0, 12.0, -42.0).lerp(Vector3(18.0, 30.0, -64.0), u)
			fov = lerpf(64.0, 60.0, u)
		"shot5_lobby_glide":
			pos = Vector3(-1.80, 6.75, -39.40).lerp(Vector3(-7.40, 6.55, -39.80), u)
			target = Vector3(-13.80, 6.70, -40.50).lerp(Vector3(-12.50, 6.45, -42.20), u)
			fov = lerpf(66.0, 58.0, u)
		"shot6_stairwell_drop":
			var angle: float = lerpf(0.0, 0.55, u)
			pos = Vector3(5.88 + sin(angle) * 0.14, lerpf(13.80, 3.40, u), -36.38 + cos(angle) * 0.06)
			target = Vector3(5.88 - sin(angle) * 0.45, lerpf(2.20, 0.10, u), -36.38 - 0.18)
			up_vec = Vector3(-sin(angle), 0.0, -cos(angle)).normalized()
			fov = lerpf(70.0, 58.0, u)
		"shot7_hallway_rise":
			var rise_u: float = 0.35 * u + 0.65 * smoothstep_range(0.0, 1.0, u)
			var tilt_y_u: float = 0.25 * u + 0.75 * smoothstep_range(0.05, 0.95, u)
			var tilt_z_u: float = 0.30 * u + 0.70 * smoothstep_range(0.02, 0.96, u)
			pos = Vector3(
				0.0,
				lerpf(0.36, 1.68, rise_u),
				lerpf(-31.10, -39.80, u)
			)
			target = Vector3(
				0.0,
				lerpf(-0.05, 1.62, tilt_y_u),
				lerpf(-31.95, -58.00, tilt_z_u)
			)
			fov = lerpf(56.0, 68.0, u)
			if u >= 0.50 and u <= 0.82:
				var dip_t: float = sin(((u - 0.50) / 0.32) * PI)
				GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, lerpf(26.0, 13.0, dip_t), false)
			else:
				GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, 22.0 if u > 0.82 else 26.0, false)
		"shot8_control_room_cctv":
			pos = Vector3(-18.50, 11.96, -48.20).lerp(Vector3(-13.75, 11.76, -47.95), u)
			target = Vector3(-17.15, 11.84, -51.35).lerp(Vector3(-15.10, 11.82, -51.35), u)
			fov = lerpf(54.0, 48.0, u)
		"shot9_reactor_cherenkov_rzm":
			pos = Vector3(6.10, 2.20, -66.80).lerp(Vector3(2.40, 3.45, -63.80), u)
			target = Vector3(9.55, 0.45, -72.50).lerp(Vector3(-0.30, 5.30, -74.00), smoothstep_range(0.08, 0.96, u))
			fov = lerpf(56.0, 66.0, u)
			_scene.set_trailer_radiation(lerpf(0.06, 0.48, smoothstep_range(0.25, 1.0, u)))
		"shot10_komrad_eye_push":
			pos = Vector3(-9.20, 16.70, -40.80).lerp(Vector3(-13.20, 17.65, -39.65), u)
			target = Vector3(-16.60, 18.10, -40.00).lerp(Vector3(-16.60, 18.55, -40.00), u)
			fov = lerpf(64.0, 46.0, u)
		"shot11_switchgear_blackout_climax":
			var pull_u: float = smoothstep_range(0.14, 0.85, u)
			var pan_u: float = smoothstep_range(0.18, 0.72, u)
			pos = Vector3(8.55, 1.74, 18.95).lerp(Vector3(4.50, 2.55, 9.80), pull_u)
			target = Vector3(11.96, 1.65, 16.55).lerp(Vector3(0.80, 3.30, -8.50), pan_u)
			fov = lerpf(54.0, 62.0, u)
			var blackout_u: float = smoothstep_range(0.10, 0.36, u)
			GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, lerpf(18.0, 0.0, blackout_u), true)
			var rad_val: float = 0.12
			if u <= 0.36:
				rad_val = lerpf(0.12, 0.55, smoothstep_range(0.0, 0.36, u))
			else:
				rad_val = lerpf(0.55, 0.16, smoothstep_range(0.38, 0.62, u))
			_scene.set_trailer_radiation(rad_val)

	_cam.fov = fov
	_cam.look_at_from_position(pos, target, up_vec)
	_cam.current = true


func _process(_delta: float) -> void:
	if _finished or _shot_idx < 0 or _shot_idx >= _shots.size():
		return

	var spec: Dictionary = _shots[_shot_idx]
	var shot_id: String = str(spec["id"])
	var active_frames: int = int(round(float(spec["duration_sec"]) * float(FPS)))

	if _in_warmup:
		_apply_shot_pose(shot_id, 0.0)
		_shot_frame += 1
		_total_frame += 1
		if _shot_frame >= _current_warmup_frames:
			_in_warmup = false
			_shot_frame = 0
			_active_start_frame = _total_frame
		return

	var u: float = float(_shot_frame) / float(maxi(active_frames - 1, 1))
	_apply_shot_pose(shot_id, u)
	_shot_frame += 1
	_total_frame += 1

	if _shot_frame >= active_frames:
		_timeline_entries.append({
			"id": shot_id,
			"warmup_start_frame": _warmup_start_frame,
			"active_start_frame": _active_start_frame,
			"active_end_frame": _total_frame,
			"active_frames": active_frames,
			"duration_sec": float(active_frames) / float(FPS),
		})
		var next_idx: int = _shot_idx + 1
		if next_idx < _shots.size():
			_begin_shot(next_idx)
		else:
			_finish_capture()


func _finish_capture() -> void:
	_finished = true
	_reset_watchers_cleanly(false)
	_cleanup_title_rig()
	if _scene != null:
		_scene.set_trailer_radiation(0.0)
		_scene.set_trailer_zone_override(false, 0, PackedStringArray())
		if _scene.reactor_hall != null and _scene.reactor_hall.has_method("qa_set_pool_boil_preview"):
			_scene.reactor_hall.call("qa_set_pool_boil_preview", false)
		if _scene.hv_switchgear != null:
			_scene.hv_switchgear.set_arc_showcase_mode(false)
			_scene.hv_switchgear.set_door_open_immediate(0.0)
		if _scene.exterior_compound != null:
			var lada_end: Lada2106Vehicle3D = _scene.exterior_compound.get_lada_vehicle()
			if lada_end != null:
				lada_end.qa_set_visual_pose(Vector3(-28.50, 4.42, -37.20), 90.0, 0.0, 0.0, 880.0, 0, 1, true, true)
	_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)

	var out_rel: String = OUTPUT_TIMELINE_PATH if _single_shot_filter.is_empty() else OUTPUT_OVERRIDE_TIMELINE_PATH
	var abs_path: String = ProjectSettings.globalize_path(out_rel)
	DirAccess.make_dir_recursive_absolute(abs_path.get_base_dir())
	var payload: Dictionary = {
		"fps": FPS,
		"total_frames": _total_frame,
		"shots": _timeline_entries,
	}
	var f: FileAccess = FileAccess.open(abs_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload, "\t"))
		f.close()
		print("[TRAILER] Wrote timeline manifest: ", abs_path, " total_frames=", _total_frame)
	else:
		push_error("[TRAILER] Failed to write timeline manifest: %s" % abs_path)

	call_deferred("_quit_cleanly")


func _quit_cleanly() -> void:
	await get_tree().process_frame
	get_tree().quit(0)
