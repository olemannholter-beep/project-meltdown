class_name TrailerDirector3D
extends Node

## Deterministic 30 FPS Cinematic Trailer Camera & Scene Choreographer for Sector 84 (V4).
## 10-Shot sequence:
##   1. Siberian Taiga Forest — High Overhead Tracking Shot of Lada VAZ-2106 Driving Eastbound
##   2. Taiga Firebreak Exit — Lada Entering Floodlit KPP-1 & RBMK-1000 Plant Reveal
##   3. Outside Compound — Sweeping Aerial Drone across Courtyard, Stele, KPP-1 & Cooling Towers
##   4. Floor 1 Lobby — Ceremonial Interior Glide
##   5. Turbine Hall — K-500 & Aux Turbines Aerial Drone
##   6. North Hallway — Floor-to-Corridor Rise w/ Brownout Dip
##   7. Control Room A — Operator Desk & Console Sweep
##   8. Reactor Hall — Elena 2,053-Cap Prowl & Cherenkov Pool Reveal
##   9. K.O.M.R.A.D.-84 Mainframe — Push-In
##  10. Turbine Hall — Redline Blackout Climax & Live Footage Title Reveal

const FPS: int = 30
const DEFAULT_WARMUP_FRAMES: int = 24
const OUTPUT_TIMELINE_PATH: String = "res://.qa_shots/trailer_build/timeline.json"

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


func setup(scene_node: TurbineHallScene) -> void:
	_scene = scene_node
	_cam = scene_node.entry_camera if scene_node != null else null
	_configure_shots()
	if _shots.size() > 0:
		_begin_shot(0)


func _exit_tree() -> void:
	_scene = null
	_cam = null
	_shots.clear()
	_timeline_entries.clear()


static func smoothstep_range(edge0: float, edge1: float, x: float) -> float:
	if is_equal_approx(edge0, edge1):
		return 0.0 if x < edge0 else 1.0
	var t: float = clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func _configure_shots() -> void:
	_shots = [
		{
			"id": "shot1_taiga_lada_overhead",
			"duration_sec": 6.8,
			"warmup_frames": 36,
			"forced_floor": 1,
			"zones": PackedStringArray([]),
		},
		{
			"id": "shot2_forest_exit_plant_reveal",
			"duration_sec": 5.8,
			"warmup_frames": 24,
			"forced_floor": 1,
			"zones": PackedStringArray([]),
		},
		{
			"id": "shot3_compound_aerial_sweep",
			"duration_sec": 6.2,
			"warmup_frames": 24,
			"forced_floor": 1,
			"zones": PackedStringArray([]),
		},
		{
			"id": "shot4_lobby_glide",
			"duration_sec": 4.8,
			"warmup_frames": 30,
			"forced_floor": 1,
			"zones": PackedStringArray([]),
		},
		{
			"id": "shot5_turbine_drone",
			"duration_sec": 5.2,
			"warmup_frames": 24,
			"forced_floor": 0,
			"zones": PackedStringArray(["turbine", "approach"]),
		},
		{
			"id": "shot6_hallway_rise",
			"duration_sec": 6.2,
			"warmup_frames": 24,
			"forced_floor": 0,
			"zones": PackedStringArray(["north", "reactor", "turbine"]),
		},
		{
			"id": "shot7_control_room_pan",
			"duration_sec": 4.8,
			"warmup_frames": 30,
			"forced_floor": 2,
			"zones": PackedStringArray(["turbine", "reactor", "north", "approach"]),
		},
		{
			"id": "shot8_reactor_elena_prowl",
			"duration_sec": 5.6,
			"warmup_frames": 24,
			"forced_floor": 0,
			"zones": PackedStringArray(["reactor", "north"]),
		},
		{
			"id": "shot9_komrad_push",
			"duration_sec": 4.8,
			"warmup_frames": 30,
			"forced_floor": 3,
			"zones": PackedStringArray([]),
		},
		{
			"id": "shot10_redline_climax",
			"duration_sec": 8.8,
			"warmup_frames": 24,
			"forced_floor": 0,
			"zones": PackedStringArray(["turbine", "approach"]),
		},
	]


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
		"shot1_taiga_lada_overhead":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(1, 1.0)
			_set_kpp_state(true, true, false)
		"shot2_forest_exit_plant_reveal":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(1, 1.0)
			_set_kpp_state(true, true, false)
		"shot3_compound_aerial_sweep":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(1, 1.0)
			_set_kpp_state(true, true, false)
		"shot4_lobby_glide":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			GameState.set_security_clearance_level(3)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(1, 1.0)
		"shot5_turbine_drone":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			_scene.set_trailer_rotor_deg(3, 165.0)
			if _scene.north_hallway != null:
				_scene.north_hallway.set_airlock_door_open_immediate(0, 80.0 / 82.0)
				_scene.north_hallway.set_airlock_door_open_immediate(1, 1.0)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(0, 0.0)
		"shot6_hallway_rise":
			_set_game_power_and_temp(40.0, 30.0, 26.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			if _scene.north_hallway != null:
				_scene.north_hallway.set_airlock_door_open_immediate(0, 0.98)
				_scene.north_hallway.set_airlock_door_open_immediate(1, 1.0)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(0, 0.35)
		"shot7_control_room_pan":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			GameState.set_security_clearance_level(3)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(2, 1.0)
		"shot8_reactor_elena_prowl":
			_set_game_power_and_temp(40.0, 30.0, 26.0, 1040.0)
			_scene.set_trailer_radiation(0.06)
			if _scene.north_hallway != null:
				_scene.north_hallway.set_airlock_door_open_immediate(0, 0.98)
				_scene.north_hallway.set_airlock_door_open_immediate(1, 1.0)
			if _scene.reactor_hall != null and _scene.reactor_hall.has_method("qa_set_pool_boil_preview"):
				_scene.reactor_hall.call("qa_set_pool_boil_preview", true)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(0, 0.0)
		"shot9_komrad_push":
			_set_game_power_and_temp(40.0, 30.0, 30.0, Sector84Types.NOMINAL_TEMP_C)
			_scene.set_trailer_radiation(0.0)
			GameState.set_security_clearance_level(3)
			if _scene.elevator != null:
				_scene.elevator.qa_set_floor_immediate(3, 1.0)
		"shot10_redline_climax":
			_set_game_power_and_temp(60.0, 60.0, 14.0, 1080.0)
			_scene.set_trailer_radiation(0.15)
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


func _pose_lada_on_forest_curve(dist_frac: float, speed_mps: float, headlight_mode: int) -> Dictionary:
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

	var d0: float = clampf(dist_frac, 0.0, 0.99) * total_len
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
	lada.qa_set_visual_pose(world_pos, yaw_deg, speed_mps, steer_norm, 2850.0, 3, headlight_mode, true, false, 0.0, false, false, false, false)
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
	var fov: float = 65.0

	match shot_id:
		"shot1_taiga_lada_overhead":
			var d_frac: float = lerpf(0.36, 0.54, u)
			var l_info: Dictionary = _pose_lada_on_forest_curve(d_frac, 17.0, 2)
			var lpos: Vector3 = l_info["pos"] as Vector3
			var lfwd: Vector3 = l_info["fwd"] as Vector3
			pos = lpos + Vector3(lerpf(-14.0, -8.0, u), lerpf(35.0, 26.0, u), lerpf(18.0, 13.0, u))
			target = lpos + lfwd * lerpf(8.0, 11.0, u) + Vector3(0.0, 0.6, 0.0)
			fov = lerpf(54.0, 50.0, u)
		"shot2_forest_exit_plant_reveal":
			var d_frac2: float = lerpf(0.80, 0.98, u)
			var l_info2: Dictionary = _pose_lada_on_forest_curve(d_frac2, 18.5, 2)
			var lpos2: Vector3 = l_info2["pos"] as Vector3
			var lfwd2: Vector3 = l_info2["fwd"] as Vector3
			pos = lpos2 - lfwd2 * lerpf(16.0, 11.5, u) + Vector3(0.0, lerpf(5.2, 6.8, u), lerpf(-7.0, 7.5, u))
			var road_aim: Vector3 = lpos2 + lfwd2 * 24.0 + Vector3(0.0, 4.0, 0.0)
			target = road_aim.lerp(Vector3(-85.0, 22.0, -44.0), smoothstep_range(0.15, 0.95, u))
			fov = lerpf(60.0, 66.0, u)
		"shot3_compound_aerial_sweep":
			if _scene.exterior_compound != null:
				var lada_c: Lada2106Vehicle3D = _scene.exterior_compound.get_lada_vehicle()
				if lada_c != null:
					var cx: float = lerpf(-168.0, -52.0, u)
					lada_c.qa_set_visual_pose(Vector3(cx, 4.42, -38.4), -90.0, 18.7, 0.0, 3100.0, 3, 2, true, false, 0.0, false, false, false, false)
			pos = Vector3(-162.0, 34.0, -76.0).lerp(Vector3(-62.0, 20.0, -14.0), u)
			target = Vector3(-55.0, 12.0, -42.0).lerp(Vector3(18.0, 30.0, -64.0), u)
			fov = lerpf(64.0, 60.0, u)
		"shot4_lobby_glide":
			pos = Vector3(-1.80, 6.75, -39.40).lerp(Vector3(-7.40, 6.55, -39.80), u)
			target = Vector3(-13.80, 6.70, -40.50).lerp(Vector3(-12.50, 6.45, -42.20), u)
			fov = lerpf(66.0, 58.0, u)
		"shot5_turbine_drone":
			pos = Vector3(-6.40, 5.60, 18.20).lerp(Vector3(-0.90, 3.85, 9.80), u)
			target = Vector3(0.40, 2.50, 4.50).lerp(Vector3(2.20, 3.40, -8.50), u)
			fov = lerpf(64.0, 57.0, u)
		"shot6_hallway_rise":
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
		"shot7_control_room_pan":
			pos = Vector3(-3.40, 12.55, -34.80).lerp(Vector3(-6.40, 11.85, -41.40), u)
			target = Vector3(-13.20, 11.50, -39.20).lerp(Vector3(-8.00, 11.80, -46.20), u)
			fov = lerpf(66.0, 58.0, u)
		"shot8_reactor_elena_prowl":
			pos = Vector3(-5.80, 1.35, -64.40).lerp(Vector3(3.20, 3.85, -63.20), u)
			target = Vector3(1.60, 0.55, -73.00).lerp(Vector3(-0.30, 5.40, -75.80), u)
			fov = lerpf(58.0, 68.0, u)
			_scene.set_trailer_radiation(lerpf(0.06, 0.46, smoothstep_range(0.25, 1.0, u)))
		"shot9_komrad_push":
			pos = Vector3(1.80, 16.55, -40.00).lerp(Vector3(-5.20, 16.95, -38.90), u)
			target = Vector3(-8.60, 17.35, -40.00).lerp(Vector3(-8.60, 17.75, -40.00), u)
			fov = lerpf(72.0, 52.0, u)
		"shot10_redline_climax":
			pos = Vector3(5.45, 1.50, 19.60).lerp(Vector3(4.35, 2.65, 7.20), u)
			target = Vector3(0.40, 2.35, 2.50).lerp(Vector3(0.80, 3.60, -10.50), u)
			fov = lerpf(66.0, 56.0, u)
			var blackout_u: float = smoothstep_range(0.02, 0.35, u)
			GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, lerpf(14.0, 0.0, blackout_u), true)
			var rad_val: float = 0.15
			if u <= 0.36:
				rad_val = lerpf(0.15, 0.55, smoothstep_range(0.0, 0.36, u))
			else:
				rad_val = lerpf(0.55, 0.16, smoothstep_range(0.38, 0.60, u))
			_scene.set_trailer_radiation(rad_val)

	_cam.fov = fov
	_cam.look_at_from_position(pos, target, Vector3.UP)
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

	var abs_path: String = ProjectSettings.globalize_path(OUTPUT_TIMELINE_PATH)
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
