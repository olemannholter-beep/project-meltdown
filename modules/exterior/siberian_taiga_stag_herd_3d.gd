@tool
class_name SiberianTaigaStagHerd3D
extends Node3D

## Autonomous Siberian Maral Stag Herd for Sector 84 Taiga Woods:
##   - Spawns 6 rigged/animated Siberian stags (Idle_Alert, Idle_Graze, Look_Startled, Walk, Trot)
##   - Steers organically inside territory bounds with spatial pine-trunk obstacle avoidance,
##     road/apron setback, terrain pitch conformance, proximity startle->trot flee, and 260m anim LOD
##   - 100% static GDScript typing, analytical Jolt CapsuleShape3D proxies (trimesh=0), zero-leak _exit_tree()

const PATH_STAG_GLB: String = "res://assets/models/exterior/siberian_taiga_stag.glb"
const PATH_SFX_RUSTLE: String = "res://assets/audio/exterior/taiga_brush_rustle_v1.wav"
const PATH_SFX_SNOW_SHED: String = "res://assets/audio/exterior/taiga_bough_snow_shed_v1.wav"
const PATH_SFX_LAND_1: String = "res://assets/audio/footsteps/land_snow_v01.wav"
const PATH_SFX_LAND_2: String = "res://assets/audio/footsteps/land_snow_v02.wav"
const PATH_SFX_GRAVEL: Array[String] = [
	"res://assets/audio/footsteps/gravel_crunch_v01.wav",
	"res://assets/audio/footsteps/gravel_crunch_v02.wav",
	"res://assets/audio/footsteps/gravel_crunch_v03.wav",
]
const PATH_SFX_SNOW: Array[String] = [
	"res://assets/audio/footsteps/snow_crunch_v01.wav",
	"res://assets/audio/footsteps/snow_crunch_v02.wav",
	"res://assets/audio/footsteps/snow_crunch_v03.wav",
]

const BUS_STOP_CROSS_DIST_M: float = 336.5
const TRUNK_CELL_SIZE: float = 10.0
const ANIM_LOD_DIST: float = 260.0
const STARTLE_DIST: float = 16.5
const WALK_SPEED: float = 1.55
const TROT_SPEED: float = 4.20
const MIN_ROAD_CLEARANCE: float = 7.5
const MIN_TRUNK_CLEARANCE: float = 2.9
const CABIN_POS_XZ: Vector2 = Vector2(-1576.0, -198.0)
const EASTER_EGG_POS_XZ: Vector2 = Vector2(-1185.0, 340.0)

enum StagState {
	IDLE_ALERT,
	IDLE_GRAZE,
	WALK,
	STARTLED,
	TROT,
	CROSSING_WAIT,
	CROSSING_ACTIVE,
}

var _road: Node3D = null
var _trunk_grid: Dictionary = {}
var _stags: Array[Dictionary] = []
var _shared_capsule: CapsuleShape3D = null
var _proxy_count: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _qa_camera_calm: bool = false
var _tracked_vehicle: Node3D = null
var _last_cam_pos: Vector3 = Vector3.ZERO
var _has_last_cam_pos: bool = false
var _extra_anims_built: bool = false

# Bus-stop one-shot crossing encounter state
var _bus_crosser_idx: int = -1
var _bus_stop_crossing_triggered: bool = false
var _bus_stop_crossing_completed: bool = false
var _bus_cross_phase: int = -1
var _bus_cross_phase_t: float = 0.0
var _bus_cross_frame_pos: Vector3 = Vector3.ZERO
var _bus_cross_frame_fwd: Vector3 = Vector3.RIGHT
var _bus_cross_frame_right: Vector3 = Vector3(0.0, 0.0, 1.0)
var _bus_cross_pts: Array[Vector3] = []
var _bus_cross_peak_rel_y: float = 0.0
var _bus_cross_step_accum: float = 0.0
var _bus_cross_step_idx: int = 0
var _bus_cross_audio: AudioStreamPlayer3D = null
var _bus_cross_audio_2: AudioStreamPlayer3D = null
var _sfx_rustle: AudioStream = null
var _sfx_snow_shed: AudioStream = null
var _sfx_land_1: AudioStream = null
var _sfx_land_2: AudioStream = null
var _sfx_gravel: Array[AudioStream] = []
var _sfx_snow: Array[AudioStream] = []


func _ready() -> void:
	set_process(not Engine.is_editor_hint())


func _exit_tree() -> void:
	set_process(false)
	for entry: Dictionary in _stags:
		var anim: AnimationPlayer = entry.get("anim_player", null) as AnimationPlayer
		if is_instance_valid(anim):
			anim.stop()
			anim.active = false
	if is_instance_valid(_bus_cross_audio):
		_bus_cross_audio.stop()
		_bus_cross_audio.stream = null
	if is_instance_valid(_bus_cross_audio_2):
		_bus_cross_audio_2.stop()
		_bus_cross_audio_2.stream = null
	_bus_cross_audio = null
	_bus_cross_audio_2 = null
	_sfx_rustle = null
	_sfx_snow_shed = null
	_sfx_land_1 = null
	_sfx_land_2 = null
	_sfx_gravel.clear()
	_sfx_snow.clear()
	_stags.clear()
	_trunk_grid.clear()
	_bus_cross_pts.clear()
	_shared_capsule = null
	_road = null
	_tracked_vehicle = null
	_bus_crosser_idx = -1
	_proxy_count = 0


func set_qa_camera_calm(enabled: bool) -> void:
	_qa_camera_calm = enabled


func set_tracked_vehicle(v: Node3D) -> void:
	_tracked_vehicle = v


func is_bus_stop_crossing_triggered() -> bool:
	return _bus_stop_crossing_triggered


func get_bus_stop_crossing_phase() -> int:
	return _bus_cross_phase


func qa_reset_bus_stop_crossing() -> void:
	if _bus_crosser_idx < 0 or _bus_crosser_idx >= _stags.size() or _bus_cross_pts.size() < 6:
		return
	var entry: Dictionary = _stags[_bus_crosser_idx]
	var root: Node3D = entry.get("root", null) as Node3D
	var body: AnimatableBody3D = entry.get("body_proxy", null) as AnimatableBody3D
	_bus_stop_crossing_triggered = false
	_bus_stop_crossing_completed = false
	_bus_cross_phase = -1
	_bus_cross_phase_t = 0.0
	_bus_cross_peak_rel_y = 0.0
	_bus_cross_step_accum = 0.0
	_bus_cross_step_idx = 0
	var p0: Vector3 = _bus_cross_pts[0]
	var p2: Vector3 = _bus_cross_pts[2]
	var dir_xz: Vector2 = Vector2(p2.x - p0.x, p2.z - p0.z).normalized()
	var yaw_rad: float = atan2(-dir_xz.x, -dir_xz.y)
	entry["state"] = StagState.CROSSING_WAIT
	entry["yaw"] = yaw_rad
	entry["pitch"] = 0.0
	entry["home"] = Vector2(p0.x, p0.z)
	if is_instance_valid(root):
		root.position = p0
		root.rotation = Vector3(0.0, yaw_rad, 0.0)
	if is_instance_valid(body):
		body.collision_layer = 1
	_apply_state_clip(entry, true)


func qa_get_bus_stop_crosser_info() -> Dictionary:
	if _bus_crosser_idx < 0 or _bus_crosser_idx >= _stags.size():
		return {}
	var entry: Dictionary = _stags[_bus_crosser_idx]
	var root: Node3D = entry.get("root", null) as Node3D
	var pos: Vector3 = root.global_position if is_instance_valid(root) else Vector3.ZERO
	var gy: float = _sample_ground_y(pos.x, pos.z)
	var lat_from_road: float = (pos - _bus_cross_frame_pos).dot(_bus_cross_frame_right)
	return {
		"triggered": _bus_stop_crossing_triggered,
		"completed": _bus_stop_crossing_completed,
		"phase": _bus_cross_phase,
		"state": int(entry.get("state", -1)),
		"clip": str(entry.get("current_clip", "")),
		"pos": pos,
		"ground_y": gy,
		"rel_y": pos.y - gy,
		"peak_rel_y": _bus_cross_peak_rel_y,
		"lat_from_road": lat_from_road,
		"pts": _bus_cross_pts.duplicate(),
		"frame_pos": _bus_cross_frame_pos,
		"frame_fwd": _bus_cross_frame_fwd,
		"frame_right": _bus_cross_frame_right,
	}


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_stag_count() -> int:
	return _stags.size()


func get_qa_shot_targets() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry: Dictionary in _stags:
		var root: Node3D = entry.get("root", null) as Node3D
		if not is_instance_valid(root):
			continue
		var fwd: Vector3 = -root.global_transform.basis.z
		fwd.y = 0.0
		if fwd.length_squared() < 1e-5:
			fwd = Vector3.FORWARD
		else:
			fwd = fwd.normalized()
		var st_int: int = int(entry.get("state", StagState.IDLE_ALERT))
		out.append({
			"id": str(entry.get("id", "")),
			"pos": root.global_position,
			"forward": fwd,
			"state": st_int,
			"anim": str(entry.get("current_clip", "Idle_Alert")),
			"cam_clear": find_clear_camera_pos(str(entry.get("id", "")), 6.4, 1.65),
			"cam_close": find_clear_camera_pos(str(entry.get("id", "")), 4.1, 1.45),
		})
	return out


func find_clear_camera_pos(stag_id: String, desired_dist: float, elev_y: float) -> Vector3:
	for entry: Dictionary in _stags:
		if str(entry.get("id", "")) != stag_id:
			continue
		var root: Node3D = entry.get("root", null) as Node3D
		if not is_instance_valid(root):
			break
		var base: Vector3 = root.global_position
		var fwd: Vector3 = -root.global_transform.basis.z
		fwd.y = 0.0
		fwd = fwd.normalized() if fwd.length_squared() > 1e-5 else Vector3.FORWARD
		var base_yaw: float = atan2(fwd.x, fwd.z)
		var best_pos: Vector3 = base + Vector3(fwd.x, 0.0, fwd.z) * desired_dist + Vector3(0.0, elev_y, 0.0)
		var best_score: float = -1.0
		# Prefer front-3/4 azimuths (~±38°), sampling 12 directions to avoid trunk occlusion
		var angle_offsets: Array[float] = [
			deg_to_rad(38.0), deg_to_rad(-38.0),
			deg_to_rad(62.0), deg_to_rad(-62.0),
			deg_to_rad(18.0), deg_to_rad(-18.0),
			deg_to_rad(88.0), deg_to_rad(-88.0),
			deg_to_rad(120.0), deg_to_rad(-120.0),
			deg_to_rad(150.0), deg_to_rad(-150.0),
		]
		for off_a: float in angle_offsets:
			var ang: float = base_yaw + off_a
			var dir_xz: Vector2 = Vector2(sin(ang), cos(ang))
			var cand_xz: Vector2 = Vector2(base.x, base.z) + dir_xz * desired_dist
			var min_ray_d: float = 999.0
			for step_i: int in range(1, 7):
				var frac: float = float(step_i) / 6.0
				var sample_xz: Vector2 = Vector2(base.x, base.z) + dir_xz * (desired_dist * frac)
				min_ray_d = minf(min_ray_d, _nearest_trunk_dist(sample_xz))
			# Slight preference boost for earlier hero 3/4 angles once clear (> 2.4m)
			var score: float = minf(min_ray_d, 5.0)
			if absf(off_a) < deg_to_rad(70.0) and min_ray_d >= 2.2:
				score += 1.5
			if score > best_score:
				best_score = score
				var gy: float = _sample_ground_y(cand_xz.x, cand_xz.y)
				best_pos = Vector3(cand_xz.x, maxf(base.y, gy) + elev_y, cand_xz.y)
		return best_pos
	return Vector3.ZERO


func setup_and_build(road: Node3D, trunk_positions_xz: Array[Vector2]) -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_stags.clear()
	_trunk_grid.clear()
	_proxy_count = 0
	_road = road
	_rng.seed = 19840704

	if not ResourceLoader.exists(PATH_STAG_GLB):
		push_warning("SiberianTaigaStagHerd3D: missing GLB at %s" % PATH_STAG_GLB)
		return

	var stag_scene: PackedScene = load(PATH_STAG_GLB) as PackedScene
	if stag_scene == null:
		return

	for t_xz: Vector2 in trunk_positions_xz:
		_insert_trunk(t_xz)

	_shared_capsule = CapsuleShape3D.new()
	_shared_capsule.radius = 0.48
	_shared_capsule.height = 1.85

	var territory_specs: Array[Dictionary] = [
		{
			"id": "Stag_MainBendSouth",
			"home": Vector2(-636.0, 22.0),
			"radius": 26.0,
			"state": StagState.WALK,
			"yaw_deg": 135.0,
			"scale": 1.02,
		},
		{
			"id": "Stag_BusShelterNorth",
			"home": Vector2(-504.0, -90.0),
			"radius": 24.0,
			"state": StagState.IDLE_ALERT,
			"yaw_deg": -28.0,
			"scale": 0.96,
		},
		{
			"id": "Stag_SouthClearingEdge",
			"home": Vector2(-824.0, 235.0),
			"radius": 28.0,
			"state": StagState.IDLE_GRAZE,
			"yaw_deg": -145.0,
			"scale": 1.05,
		},
		{
			"id": "Stag_NorthRidgeGlade",
			"home": Vector2(-1016.0, -340.0),
			"radius": 28.0,
			"state": StagState.WALK,
			"yaw_deg": -125.0,
			"scale": 0.98,
		},
		{
			"id": "Stag_WestHighwayPines",
			"home": Vector2(-1186.0, -86.0),
			"radius": 30.0,
			"state": StagState.IDLE_GRAZE,
			"yaw_deg": 165.0,
			"scale": 1.04,
		},
		{
			"id": "Stag_CabinWoodsWatcher",
			"home": Vector2(-1564.0, -182.0),
			"radius": 24.0,
			"state": StagState.IDLE_ALERT,
			"yaw_deg": -140.0,
			"scale": 0.94,
		},
	]

	var configured_loop: bool = false
	for spec: Dictionary in territory_specs:
		var sid: String = str(spec["id"])
		var home_xz: Vector2 = spec["home"] as Vector2
		var roam_r: float = float(spec["radius"])
		var spawn_xz: Vector2 = _find_clear_ground_point(home_xz, 0.0, 12.0, MIN_ROAD_CLEARANCE, MIN_TRUNK_CLEARANCE)
		var spawn_y: float = _sample_ground_y(spawn_xz.x, spawn_xz.y)

		var stag_root: Node3D = Node3D.new()
		stag_root.name = sid
		stag_root.position = Vector3(spawn_xz.x, spawn_y, spawn_xz.y)
		var yaw_rad: float = deg_to_rad(float(spec["yaw_deg"]))
		stag_root.rotation = Vector3(0.0, yaw_rad, 0.0)
		var sc: float = float(spec["scale"])
		stag_root.scale = Vector3(sc, sc, sc)
		add_child(stag_root)

		var model_inst: Node3D = stag_scene.instantiate() as Node3D
		if model_inst == null:
			continue
		model_inst.name = "Model"
		# GLB exported with -Y snout -> glTF +Z; rotate PI so Godot local -Z matches snout forward
		model_inst.rotation.y = PI
		stag_root.add_child(model_inst)

		var anim_player: AnimationPlayer = _find_animation_player(model_inst)
		if anim_player != null:
			if not configured_loop:
				_configure_loop_modes(anim_player)
				_ensure_leap_and_gallop_animations(anim_player, model_inst)
				configured_loop = true
			anim_player.active = not Engine.is_editor_hint()

		# Analytical Jolt body proxy (horizontal capsule aligned with torso, zero trimesh)
		var body: AnimatableBody3D = AnimatableBody3D.new()
		body.name = "BodyProxy"
		body.sync_to_physics = false
		body.collision_layer = 1
		body.collision_mask = 0
		stag_root.add_child(body)

		var cshape: CollisionShape3D = CollisionShape3D.new()
		cshape.shape = _shared_capsule
		cshape.position = Vector3(0.0, 1.05, 0.0)
		cshape.rotation = Vector3(deg_to_rad(90.0), 0.0, 0.0)
		body.add_child(cshape)
		_proxy_count += 1

		var init_state: int = int(spec["state"])
		var target_xz: Vector2 = _pick_roam_target(home_xz, roam_r, spawn_xz)
		var entry: Dictionary = {
			"id": sid,
			"root": stag_root,
			"anim_player": anim_player,
			"body_proxy": body,
			"home": home_xz,
			"radius": roam_r,
			"state": init_state,
			"timer": _rng.randf_range(3.5, 9.0),
			"target_xz": target_xz,
			"yaw": yaw_rad,
			"pitch": 0.0,
			"current_clip": "",
		}
		_stags.append(entry)
		_apply_state_clip(entry, true)

		# Offset starting clip phase cleanly so stags never walk or breathe in lockstep
		if anim_player != null and anim_player.is_playing():
			var clip_len: float = anim_player.current_animation_length
			if clip_len > 0.1:
				var phase_t: float = _rng.randf_range(0.15, 0.85) * clip_len
				anim_player.seek(phase_t, true)

	_build_bus_stop_crossing_stag(stag_scene)
	set_process(not Engine.is_editor_hint())


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _stags.is_empty():
		return
	var dt: float = minf(delta, 0.05)
	if dt <= 0.0:
		return

	var cam: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
	var has_cam: bool = cam != null and is_instance_valid(cam)
	var cam_pos: Vector3 = cam.global_position if has_cam else Vector3.ZERO
	var cam_vel_xz: Vector2 = Vector2.ZERO
	if has_cam and _has_last_cam_pos:
		cam_vel_xz = Vector2(cam_pos.x - _last_cam_pos.x, cam_pos.z - _last_cam_pos.z) / dt
	_last_cam_pos = cam_pos
	_has_last_cam_pos = has_cam

	for i: int in range(_stags.size()):
		var entry: Dictionary = _stags[i]
		var root: Node3D = entry.get("root", null) as Node3D
		var anim: AnimationPlayer = entry.get("anim_player", null) as AnimationPlayer
		if not is_instance_valid(root):
			continue

		var state: int = int(entry["state"])
		var pos: Vector3 = root.global_position
		var dist_cam: float = pos.distance_to(cam_pos) if has_cam else 0.0
		var is_crossing: bool = (state == StagState.CROSSING_WAIT or state == StagState.CROSSING_ACTIVE)
		if not is_crossing:
			if has_cam and dist_cam > ANIM_LOD_DIST:
				if is_instance_valid(anim) and anim.active:
					anim.active = false
				continue
			if is_instance_valid(anim) and not anim.active:
				anim.active = true
		else:
			if is_instance_valid(anim) and not anim.active:
				anim.active = true

		# Startle trigger when live operator/vehicle approaches closely (disabled in QA camera capture & crossing script)
		if has_cam and not _qa_camera_calm and not is_crossing and dist_cam < STARTLE_DIST and state != StagState.STARTLED and state != StagState.TROT:
			entry["state"] = StagState.STARTLED
			entry["timer"] = 1.25
			_apply_state_clip(entry, false)
			state = StagState.STARTLED

		entry["timer"] = float(entry["timer"]) - dt
		var t_rem: float = float(entry["timer"])

		match state:
			StagState.CROSSING_WAIT:
				_update_ground_orientation(entry, dt)
				_check_bus_stop_crossing_trigger(entry, cam_pos, cam_vel_xz, has_cam)

			StagState.CROSSING_ACTIVE:
				_advance_bus_stop_crossing(entry, dt)

			StagState.IDLE_ALERT:
				_update_ground_orientation(entry, dt)
				if t_rem <= 0.0:
					if _rng.randf() < 0.58:
						entry["state"] = StagState.WALK
						entry["timer"] = _rng.randf_range(7.0, 14.0)
						entry["target_xz"] = _pick_roam_target(entry["home"] as Vector2, float(entry["radius"]), Vector2(pos.x, pos.z))
					else:
						entry["state"] = StagState.IDLE_GRAZE
						entry["timer"] = _rng.randf_range(6.0, 11.0)
					_apply_state_clip(entry, false)

			StagState.IDLE_GRAZE:
				_update_ground_orientation(entry, dt)
				if t_rem <= 0.0:
					if _rng.randf() < 0.55:
						entry["state"] = StagState.IDLE_ALERT
						entry["timer"] = _rng.randf_range(3.5, 6.5)
					else:
						entry["state"] = StagState.WALK
						entry["timer"] = _rng.randf_range(7.0, 13.0)
						entry["target_xz"] = _pick_roam_target(entry["home"] as Vector2, float(entry["radius"]), Vector2(pos.x, pos.z))
					_apply_state_clip(entry, false)

			StagState.WALK:
				if _qa_camera_calm:
					_update_ground_orientation(entry, dt)
				else:
					_steer_locomotion(entry, i, WALK_SPEED, 1.9, dt)
				var pos_xz: Vector2 = Vector2(root.position.x, root.position.z)
				var tgt_xz: Vector2 = entry["target_xz"] as Vector2
				if t_rem <= 0.0 or pos_xz.distance_to(tgt_xz) < 2.2:
					if _rng.randf() < 0.50:
						entry["state"] = StagState.IDLE_GRAZE
						entry["timer"] = _rng.randf_range(5.5, 10.0)
					else:
						entry["state"] = StagState.IDLE_ALERT
						entry["timer"] = _rng.randf_range(3.5, 7.0)
					_apply_state_clip(entry, false)

			StagState.STARTLED:
				if has_cam:
					var look_dir: Vector2 = Vector2(cam_pos.x - pos.x, cam_pos.z - pos.z)
					if look_dir.length_squared() > 0.01:
						var target_yaw: float = atan2(-look_dir.x, -look_dir.y)
						entry["yaw"] = lerp_angle(float(entry["yaw"]), target_yaw, minf(1.0, dt * 4.5))
				_update_ground_orientation(entry, dt)
				if t_rem <= 0.0:
					var away_dir: Vector2 = Vector2(pos.x - cam_pos.x, pos.z - cam_pos.z)
					away_dir = away_dir.normalized() if away_dir.length_squared() > 0.01 else Vector2(1.0, 0.0)
					entry["target_xz"] = _pick_flee_target(entry["home"] as Vector2, float(entry["radius"]), Vector2(pos.x, pos.z), away_dir)
					entry["state"] = StagState.TROT
					entry["timer"] = _rng.randf_range(4.2, 6.2)
					_apply_state_clip(entry, false)

			StagState.TROT:
				_steer_locomotion(entry, i, TROT_SPEED, 3.6, dt)
				var pos_xz_t: Vector2 = Vector2(root.position.x, root.position.z)
				var tgt_xz_t: Vector2 = entry["target_xz"] as Vector2
				if t_rem <= 0.0 or pos_xz_t.distance_to(tgt_xz_t) < 2.6:
					entry["state"] = StagState.IDLE_ALERT
					entry["timer"] = _rng.randf_range(4.0, 7.0)
					_apply_state_clip(entry, false)


func _steer_locomotion(entry: Dictionary, self_idx: int, speed: float, turn_rate: float, dt: float) -> void:
	var root: Node3D = entry["root"] as Node3D
	var cur_xz: Vector2 = Vector2(root.position.x, root.position.z)
	var tgt_xz: Vector2 = entry["target_xz"] as Vector2
	var desired: Vector2 = tgt_xz - cur_xz
	if desired.length_squared() < 0.01:
		desired = Vector2(-sin(float(entry["yaw"])), -cos(float(entry["yaw"])))
	else:
		desired = desired.normalized()

	# Repulsion from nearby pine trunks, road margins, cabin, and sibling stags
	var avoid: Vector2 = _compute_trunk_repulsion(cur_xz, 3.4)
	var road_d: float = _sample_drivable_dist(cur_xz)
	if road_d < MIN_ROAD_CLEARANCE + 1.8:
		var home_dir: Vector2 = ((entry["home"] as Vector2) - cur_xz)
		if home_dir.length_squared() > 0.01:
			avoid += home_dir.normalized() * 1.4
	for j: int in range(_stags.size()):
		if j == self_idx:
			continue
		var other_root: Node3D = _stags[j].get("root", null) as Node3D
		if is_instance_valid(other_root):
			var d_vec: Vector2 = cur_xz - Vector2(other_root.position.x, other_root.position.z)
			var dist: float = d_vec.length()
			if dist > 0.05 and dist < 4.5:
				avoid += d_vec.normalized() * ((4.5 - dist) / 4.5) * 1.8

	var steer: Vector2 = (desired + avoid).normalized()
	var target_yaw: float = atan2(-steer.x, -steer.y)
	entry["yaw"] = lerp_angle(float(entry["yaw"]), target_yaw, minf(1.0, dt * turn_rate))

	var fwd_xz: Vector2 = Vector2(-sin(float(entry["yaw"])), -cos(float(entry["yaw"])))
	var next_xz: Vector2 = cur_xz + fwd_xz * (speed * dt)
	if _nearest_trunk_dist(next_xz) < 1.35:
		next_xz = cur_xz
		entry["target_xz"] = _pick_roam_target(entry["home"] as Vector2, float(entry["radius"]), cur_xz)

	var gy: float = _sample_ground_y(next_xz.x, next_xz.y)
	root.position = Vector3(next_xz.x, gy, next_xz.y)
	_update_ground_orientation(entry, dt)


func _update_ground_orientation(entry: Dictionary, dt: float) -> void:
	var root: Node3D = entry["root"] as Node3D
	var yaw: float = float(entry["yaw"])
	var fwd_xz: Vector2 = Vector2(-sin(yaw), -cos(yaw))
	var px: float = root.position.x
	var pz: float = root.position.z
	var hf: float = _sample_ground_y(px + fwd_xz.x * 0.75, pz + fwd_xz.y * 0.75)
	var hb: float = _sample_ground_y(px - fwd_xz.x * 0.75, pz - fwd_xz.y * 0.75)
	var target_pitch: float = clampf(atan2(hf - hb, 1.50), -0.18, 0.18)
	entry["pitch"] = lerpf(float(entry["pitch"]), target_pitch, minf(1.0, dt * 6.0))
	root.rotation = Vector3(float(entry["pitch"]), yaw, 0.0)


func _apply_state_clip(entry: Dictionary, immediate: bool) -> void:
	var anim: AnimationPlayer = entry.get("anim_player", null) as AnimationPlayer
	if not is_instance_valid(anim):
		return
	var state: int = int(entry["state"])
	var clip: String = "Idle_Alert"
	var speed_scale: float = 1.0
	var blend: float = 0.0 if immediate else 0.35
	match state:
		StagState.IDLE_ALERT, StagState.CROSSING_WAIT:
			clip = "Idle_Alert"
		StagState.IDLE_GRAZE:
			clip = "Idle_Graze"
			blend = 0.0 if immediate else 0.45
		StagState.WALK:
			clip = "Walk"
			speed_scale = 1.05
		StagState.STARTLED:
			clip = "Look_Startled"
			blend = 0.0 if immediate else 0.18
		StagState.TROT:
			clip = "Trot"
			speed_scale = 1.15
			blend = 0.0 if immediate else 0.22
		StagState.CROSSING_ACTIVE:
			clip = "Gallop"
			speed_scale = 1.15
			blend = 0.0 if immediate else 0.14

	_play_named_clip(entry, clip, blend, speed_scale)


func _play_named_clip(entry: Dictionary, clip: String, blend: float, speed_scale: float, force_restart: bool = false) -> void:
	var anim: AnimationPlayer = entry.get("anim_player", null) as AnimationPlayer
	if not is_instance_valid(anim):
		return
	if not force_restart and str(entry.get("current_clip", "")) == clip and anim.is_playing():
		return
	if anim.has_animation(clip):
		entry["current_clip"] = clip
		anim.play(clip, blend, speed_scale)
		if force_restart:
			anim.seek(0.0, true)


func _configure_loop_modes(anim_player: AnimationPlayer) -> void:
	for a_name: String in ["Idle_Alert", "Idle_Graze", "Look_Startled", "Walk", "Trot"]:
		if anim_player.has_animation(a_name):
			var a_res: Animation = anim_player.get_animation(a_name)
			if a_res != null:
				a_res.loop_mode = Animation.LOOP_LINEAR


func _ensure_leap_and_gallop_animations(anim_player: AnimationPlayer, model_inst: Node3D) -> void:
	if _extra_anims_built:
		return
	var lib: AnimationLibrary = anim_player.get_animation_library("")
	if lib == null:
		return
	if lib.has_animation("Leap") and lib.has_animation("Gallop"):
		_extra_anims_built = true
		return
	if not anim_player.has_animation("Trot"):
		return
	var trot_anim: Animation = anim_player.get_animation("Trot")
	if trot_anim == null or trot_anim.get_track_count() == 0:
		return
	var first_path: String = String(trot_anim.track_get_path(0))
	var skel_prefix: String = first_path.get_slice(":", 0)
	var skel: Skeleton3D = _find_skeleton(model_inst)
	if skel == null:
		return

	# Determine which local Pelvis axis corresponds to vertical world motion by sampling Trot
	var pelvis_idx: int = skel.find_bone("Pelvis")
	var pelvis_rest_pos: Vector3 = skel.get_bone_rest(pelvis_idx).origin if pelvis_idx >= 0 else Vector3.ZERO
	var pelvis_up_axis: Vector3 = Vector3(0.0, 0.0, 1.0)
	if pelvis_idx >= 0:
		var pelvis_track_str: String = skel_prefix + ":Pelvis"
		for ti: int in range(trot_anim.get_track_count()):
			if trot_anim.track_get_type(ti) == Animation.TYPE_POSITION_3D and String(trot_anim.track_get_path(ti)) == pelvis_track_str:
				var best_d: Vector3 = Vector3.ZERO
				for ki: int in range(trot_anim.track_get_key_count(ti)):
					var dv: Vector3 = (trot_anim.track_get_key_value(ti, ki) as Vector3) - pelvis_rest_pos
					if dv.length_squared() > best_d.length_squared():
						best_d = dv
				if best_d.length_squared() > 1.0e-5:
					var ax: Vector3 = best_d.normalized()
					# Match sign so +up raises Pelvis in Godot world +Y
					var parent_idx: int = skel.get_bone_parent(pelvis_idx)
					var parent_b: Basis = Basis.IDENTITY
					if parent_idx >= 0:
						parent_b = skel.get_bone_global_rest(parent_idx).basis
					var world_ax: Vector3 = (model_inst.transform.basis * parent_b * ax).normalized()
					if world_ax.y < 0.0:
						ax = -ax
					pelvis_up_axis = ax
				break

	if not lib.has_animation("Leap"):
		var leap_anim: Animation = _build_leap_animation(skel, skel_prefix, pelvis_up_axis)
		lib.add_animation("Leap", leap_anim)
	if not lib.has_animation("Gallop"):
		var gallop_anim: Animation = _build_gallop_animation(skel, skel_prefix, pelvis_up_axis)
		lib.add_animation("Gallop", gallop_anim)
	_extra_anims_built = true


func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for ch: Node in node.get_children():
		var res: Skeleton3D = _find_skeleton(ch)
		if res != null:
			return res
	return null


func _add_rot_keys(
	anim: Animation,
	skel: Skeleton3D,
	skel_prefix: String,
	bone_name: String,
	times: Array[float],
	eulers_deg: Array[Vector3]
) -> void:
	var b_idx: int = skel.find_bone(bone_name)
	if b_idx < 0:
		return
	var rest_q: Quaternion = skel.get_bone_rest(b_idx).basis.get_rotation_quaternion()
	var trk: int = anim.add_track(Animation.TYPE_ROTATION_3D)
	anim.track_set_path(trk, NodePath("%s:%s" % [skel_prefix, bone_name]))
	anim.track_set_interpolation_type(trk, Animation.INTERPOLATION_CUBIC)
	for ki: int in range(mini(times.size(), eulers_deg.size())):
		var e: Vector3 = eulers_deg[ki]
		var dq: Quaternion = Quaternion.from_euler(Vector3(deg_to_rad(e.x), deg_to_rad(e.y), deg_to_rad(e.z)))
		anim.rotation_track_insert_key(trk, times[ki], rest_q * dq)


func _build_leap_animation(skel: Skeleton3D, skel_prefix: String, pelvis_up_axis: Vector3) -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 0.80
	anim.loop_mode = Animation.LOOP_NONE
	# Key moments: crouch/gather (0.00, 0.14), spring/launch (0.28), apex tuck (0.46), descend/reach (0.64), landing absorb (0.80)
	var ts: Array[float] = [0.00, 0.14, 0.28, 0.46, 0.64, 0.80]

	var p_idx: int = skel.find_bone("Pelvis")
	if p_idx >= 0:
		var rest_o: Vector3 = skel.get_bone_rest(p_idx).origin
		var ptrk: int = anim.add_track(Animation.TYPE_POSITION_3D)
		anim.track_set_path(ptrk, NodePath("%s:Pelvis" % skel_prefix))
		anim.track_set_interpolation_type(ptrk, Animation.INTERPOLATION_CUBIC)
		var p_offs: Array[float] = [-0.04, -0.10, 0.08, 0.12, 0.02, -0.05]
		for ki: int in range(ts.size()):
			anim.position_track_insert_key(ptrk, ts[ki], rest_o + pelvis_up_axis * p_offs[ki])

	_add_rot_keys(anim, skel, skel_prefix, "Pelvis", ts, [
		Vector3(6.0, 0.0, 0.0), Vector3(12.0, 0.0, 0.0), Vector3(-16.0, 0.0, 0.0),
		Vector3(-4.0, 0.0, 0.0), Vector3(12.0, 0.0, 0.0), Vector3(10.0, 0.0, 0.0),
	])
	_add_rot_keys(anim, skel, skel_prefix, "Spine_01", ts, [
		Vector3(6.0, 0.0, 0.0), Vector3(10.0, 0.0, 0.0), Vector3(-10.0, 0.0, 0.0),
		Vector3(-2.0, 0.0, 0.0), Vector3(6.0, 0.0, 0.0), Vector3(5.0, 0.0, 0.0),
	])
	_add_rot_keys(anim, skel, skel_prefix, "Spine_02", ts, [
		Vector3(4.0, 0.0, 0.0), Vector3(8.0, 0.0, 0.0), Vector3(-8.0, 0.0, 0.0),
		Vector3(-3.0, 0.0, 0.0), Vector3(5.0, 0.0, 0.0), Vector3(4.0, 0.0, 0.0),
	])
	_add_rot_keys(anim, skel, skel_prefix, "Chest", ts, [
		Vector3(4.0, 0.0, 0.0), Vector3(6.0, 0.0, 0.0), Vector3(-12.0, 0.0, 0.0),
		Vector3(-6.0, 0.0, 0.0), Vector3(6.0, 0.0, 0.0), Vector3(5.0, 0.0, 0.0),
	])
	_add_rot_keys(anim, skel, skel_prefix, "Neck_01", ts, [
		Vector3(10.0, 0.0, 0.0), Vector3(16.0, 0.0, 0.0), Vector3(-10.0, 0.0, 0.0),
		Vector3(-4.0, 0.0, 0.0), Vector3(8.0, 0.0, 0.0), Vector3(10.0, 0.0, 0.0),
	])
	_add_rot_keys(anim, skel, skel_prefix, "Neck_02", ts, [
		Vector3(4.0, 0.0, 0.0), Vector3(6.0, 0.0, 0.0), Vector3(-6.0, 0.0, 0.0),
		Vector3(-4.0, 0.0, 0.0), Vector3(4.0, 0.0, 0.0), Vector3(4.0, 0.0, 0.0),
	])
	_add_rot_keys(anim, skel, skel_prefix, "Head", ts, [
		Vector3(-8.0, 0.0, 0.0), Vector3(-10.0, 0.0, 0.0), Vector3(-4.0, 0.0, 0.0),
		Vector3(2.0, 0.0, 0.0), Vector3(-4.0, 0.0, 0.0), Vector3(-8.0, 0.0, 0.0),
	])
	_add_rot_keys(anim, skel, skel_prefix, "Ear_L", ts, [
		Vector3(-12.0, 0.0, -14.0), Vector3(-16.0, 0.0, -18.0), Vector3(-14.0, 0.0, -16.0),
		Vector3(-12.0, 0.0, -14.0), Vector3(-10.0, 0.0, -12.0), Vector3(-8.0, 0.0, -10.0),
	])
	_add_rot_keys(anim, skel, skel_prefix, "Ear_R", ts, [
		Vector3(-12.0, 0.0, 14.0), Vector3(-16.0, 0.0, 18.0), Vector3(-14.0, 0.0, 16.0),
		Vector3(-12.0, 0.0, 14.0), Vector3(-10.0, 0.0, 12.0), Vector3(-8.0, 0.0, 10.0),
	])
	_add_rot_keys(anim, skel, skel_prefix, "Tail_01", ts, [
		Vector3(-24.0, 0.0, 0.0), Vector3(-34.0, 0.0, 0.0), Vector3(-40.0, 0.0, 0.0),
		Vector3(-36.0, 0.0, 0.0), Vector3(-28.0, 0.0, 0.0), Vector3(-22.0, 0.0, 0.0),
	])
	_add_rot_keys(anim, skel, skel_prefix, "Tail_02", ts, [
		Vector3(-14.0, 0.0, 0.0), Vector3(-18.0, 0.0, 0.0), Vector3(-22.0, 0.0, 0.0),
		Vector3(-18.0, 0.0, 0.0), Vector3(-14.0, 0.0, 0.0), Vector3(-12.0, 0.0, 0.0),
	])

	# Slight natural lead offset between Left and Right legs for organic cervid bound
	for side_pair: Array in [["L", -3.0], ["R", 3.0]]:
		var side: String = str(side_pair[0])
		var loff: float = float(side_pair[1])
		_add_rot_keys(anim, skel, skel_prefix, "UpperArm_%s" % side, ts, [
			Vector3(10.0 + loff, 0.0, 0.0), Vector3(-18.0 + loff, 0.0, 0.0), Vector3(-30.0 + loff, 0.0, 0.0),
			Vector3(-34.0 + loff, 0.0, 0.0), Vector3(-36.0 + loff * 0.6, 0.0, 0.0), Vector3(-18.0 + loff * 0.5, 0.0, 0.0),
		])
		_add_rot_keys(anim, skel, skel_prefix, "Forearm_%s" % side, ts, [
			Vector3(14.0, 0.0, 0.0), Vector3(32.0, 0.0, 0.0), Vector3(40.0, 0.0, 0.0),
			Vector3(34.0, 0.0, 0.0), Vector3(-8.0, 0.0, 0.0), Vector3(-4.0, 0.0, 0.0),
		])
		_add_rot_keys(anim, skel, skel_prefix, "FrontCannon_%s" % side, ts, [
			Vector3(24.0, 0.0, 0.0), Vector3(56.0, 0.0, 0.0), Vector3(72.0, 0.0, 0.0),
			Vector3(64.0, 0.0, 0.0), Vector3(6.0, 0.0, 0.0), Vector3(12.0, 0.0, 0.0),
		])
		_add_rot_keys(anim, skel, skel_prefix, "FrontHoof_%s" % side, ts, [
			Vector3(-18.0, 0.0, 0.0), Vector3(-24.0, 0.0, 0.0), Vector3(-28.0, 0.0, 0.0),
			Vector3(-22.0, 0.0, 0.0), Vector3(12.0, 0.0, 0.0), Vector3(4.0, 0.0, 0.0),
		])
		_add_rot_keys(anim, skel, skel_prefix, "Thigh_%s" % side, ts, [
			Vector3(-22.0 - loff * 0.5, 0.0, 0.0), Vector3(-28.0, 0.0, 0.0), Vector3(26.0, 0.0, 0.0),
			Vector3(38.0 + loff, 0.0, 0.0), Vector3(14.0 + loff, 0.0, 0.0), Vector3(-16.0, 0.0, 0.0),
		])
		_add_rot_keys(anim, skel, skel_prefix, "Gaskin_%s" % side, ts, [
			Vector3(16.0, 0.0, 0.0), Vector3(20.0, 0.0, 0.0), Vector3(20.0, 0.0, 0.0),
			Vector3(24.0, 0.0, 0.0), Vector3(14.0, 0.0, 0.0), Vector3(10.0, 0.0, 0.0),
		])
		_add_rot_keys(anim, skel, skel_prefix, "HindCannon_%s" % side, ts, [
			Vector3(-24.0, 0.0, 0.0), Vector3(-34.0, 0.0, 0.0), Vector3(-8.0, 0.0, 0.0),
			Vector3(-14.0, 0.0, 0.0), Vector3(-26.0, 0.0, 0.0), Vector3(-28.0, 0.0, 0.0),
		])
		_add_rot_keys(anim, skel, skel_prefix, "HindHoof_%s" % side, ts, [
			Vector3(12.0, 0.0, 0.0), Vector3(14.0, 0.0, 0.0), Vector3(-8.0, 0.0, 0.0),
			Vector3(-14.0, 0.0, 0.0), Vector3(8.0, 0.0, 0.0), Vector3(12.0, 0.0, 0.0),
		])

	return anim


func _build_gallop_animation(skel: Skeleton3D, skel_prefix: String, pelvis_up_axis: Vector3) -> Animation:
	var anim: Animation = Animation.new()
	anim.length = 0.62
	anim.loop_mode = Animation.LOOP_LINEAR
	var steps: int = 8
	var ts: Array[float] = []
	for si: int in range(steps + 1):
		ts.append(anim.length * float(si) / float(steps))

	var pelvis_rots: Array[Vector3] = []
	var sp1_rots: Array[Vector3] = []
	var sp2_rots: Array[Vector3] = []
	var chest_rots: Array[Vector3] = []
	var neck1_rots: Array[Vector3] = []
	var neck2_rots: Array[Vector3] = []
	var head_rots: Array[Vector3] = []
	var ear_l_rots: Array[Vector3] = []
	var ear_r_rots: Array[Vector3] = []
	var tail1_rots: Array[Vector3] = []
	var tail2_rots: Array[Vector3] = []
	var pelvis_pos: Array[Vector3] = []

	var p_idx: int = skel.find_bone("Pelvis")
	var rest_o: Vector3 = skel.get_bone_rest(p_idx).origin if p_idx >= 0 else Vector3.ZERO

	var fore_ua: Dictionary = {"L": [] as Array[Vector3], "R": [] as Array[Vector3]}
	var fore_fa: Dictionary = {"L": [] as Array[Vector3], "R": [] as Array[Vector3]}
	var fore_cn: Dictionary = {"L": [] as Array[Vector3], "R": [] as Array[Vector3]}
	var fore_hf: Dictionary = {"L": [] as Array[Vector3], "R": [] as Array[Vector3]}
	var hind_th: Dictionary = {"L": [] as Array[Vector3], "R": [] as Array[Vector3]}
	var hind_gk: Dictionary = {"L": [] as Array[Vector3], "R": [] as Array[Vector3]}
	var hind_cn: Dictionary = {"L": [] as Array[Vector3], "R": [] as Array[Vector3]}
	var hind_hf: Dictionary = {"L": [] as Array[Vector3], "R": [] as Array[Vector3]}

	for si: int in range(steps + 1):
		var u: float = float(si) / float(steps)
		var th: float = TAU * u
		var flex: float = sin(th)
		var bob: float = -cos(th)
		pelvis_pos.append(rest_o + pelvis_up_axis * (0.068 * bob))
		pelvis_rots.append(Vector3(7.5 * flex, 1.5 * cos(th), 1.5 * sin(th)))
		sp1_rots.append(Vector3(6.5 * flex, 0.0, 0.0))
		sp2_rots.append(Vector3(7.0 * flex, 0.0, 0.0))
		chest_rots.append(Vector3(6.0 * flex - 1.5, 0.0, 0.0))
		neck1_rots.append(Vector3(8.0 + 7.5 * cos(th), 0.0, 0.0))
		neck2_rots.append(Vector3(4.0 - 5.5 * cos(th), 0.0, 0.0))
		head_rots.append(Vector3(-8.0 - 4.0 * cos(th), 0.0, 0.0))
		ear_l_rots.append(Vector3(-12.0 + 3.0 * flex, 0.0, -14.0))
		ear_r_rots.append(Vector3(-12.0 + 3.0 * flex, 0.0, 14.0))
		tail1_rots.append(Vector3(-28.0 + 9.0 * flex, 0.0, 4.0 * sin(th)))
		tail2_rots.append(Vector3(-14.0 + 7.0 * flex, 0.0, 4.0 * sin(th)))

		# Paired rotary gallop lead phases (front pair together with 0.14 lead, hind pair offset ~0.52)
		for side_cfg: Array in [
			["L", fposmod(u + 0.00, 1.0), fposmod(u + 0.50, 1.0)],
			["R", fposmod(u + 0.14, 1.0), fposmod(u + 0.64, 1.0)],
		]:
			var s_key: String = str(side_cfg[0])
			var pf: float = float(side_cfg[1])
			var ph: float = float(side_cfg[2])
			var f_ang: float = TAU * pf
			var f_sw: float = -sin(f_ang)
			var f_lf: float = maxf(0.0, sin(f_ang))
			var ua_x: float = 1.48 * (-16.0 * f_sw - 7.0 * f_lf)
			var fa_x: float = 1.35 * (-8.5 * f_sw) + 1.45 * (24.0 * f_lf)
			var fc_x: float = 1.50 * (40.0 * pow(f_lf, 0.85))
			var fh_x: float = -0.35 * (ua_x + fa_x + fc_x)
			(fore_ua[s_key] as Array[Vector3]).append(Vector3(ua_x, 0.0, 0.0))
			(fore_fa[s_key] as Array[Vector3]).append(Vector3(fa_x, 0.0, 0.0))
			(fore_cn[s_key] as Array[Vector3]).append(Vector3(fc_x, 0.0, 0.0))
			(fore_hf[s_key] as Array[Vector3]).append(Vector3(fh_x, 0.0, 0.0))

			var h_ang: float = TAU * ph
			var h_sw: float = -sin(h_ang)
			var h_lf: float = maxf(0.0, sin(h_ang))
			var th_x: float = 1.50 * (-15.0 * h_sw - 5.5 * h_lf)
			var gk_x: float = 1.40 * (-7.5 * h_sw) + 1.35 * (18.0 * h_lf)
			var hc_x: float = -1.45 * (30.0 * pow(h_lf, 0.85))
			var hh_x: float = -0.35 * (th_x + gk_x + hc_x)
			(hind_th[s_key] as Array[Vector3]).append(Vector3(th_x, 0.0, 0.0))
			(hind_gk[s_key] as Array[Vector3]).append(Vector3(gk_x, 0.0, 0.0))
			(hind_cn[s_key] as Array[Vector3]).append(Vector3(hc_x, 0.0, 0.0))
			(hind_hf[s_key] as Array[Vector3]).append(Vector3(hh_x, 0.0, 0.0))

	if p_idx >= 0:
		var ptrk: int = anim.add_track(Animation.TYPE_POSITION_3D)
		anim.track_set_path(ptrk, NodePath("%s:Pelvis" % skel_prefix))
		anim.track_set_interpolation_type(ptrk, Animation.INTERPOLATION_CUBIC)
		for ki: int in range(ts.size()):
			anim.position_track_insert_key(ptrk, ts[ki], pelvis_pos[ki])

	_add_rot_keys(anim, skel, skel_prefix, "Pelvis", ts, pelvis_rots)
	_add_rot_keys(anim, skel, skel_prefix, "Spine_01", ts, sp1_rots)
	_add_rot_keys(anim, skel, skel_prefix, "Spine_02", ts, sp2_rots)
	_add_rot_keys(anim, skel, skel_prefix, "Chest", ts, chest_rots)
	_add_rot_keys(anim, skel, skel_prefix, "Neck_01", ts, neck1_rots)
	_add_rot_keys(anim, skel, skel_prefix, "Neck_02", ts, neck2_rots)
	_add_rot_keys(anim, skel, skel_prefix, "Head", ts, head_rots)
	_add_rot_keys(anim, skel, skel_prefix, "Ear_L", ts, ear_l_rots)
	_add_rot_keys(anim, skel, skel_prefix, "Ear_R", ts, ear_r_rots)
	_add_rot_keys(anim, skel, skel_prefix, "Tail_01", ts, tail1_rots)
	_add_rot_keys(anim, skel, skel_prefix, "Tail_02", ts, tail2_rots)
	for s_key: String in ["L", "R"]:
		_add_rot_keys(anim, skel, skel_prefix, "UpperArm_%s" % s_key, ts, fore_ua[s_key] as Array[Vector3])
		_add_rot_keys(anim, skel, skel_prefix, "Forearm_%s" % s_key, ts, fore_fa[s_key] as Array[Vector3])
		_add_rot_keys(anim, skel, skel_prefix, "FrontCannon_%s" % s_key, ts, fore_cn[s_key] as Array[Vector3])
		_add_rot_keys(anim, skel, skel_prefix, "FrontHoof_%s" % s_key, ts, fore_hf[s_key] as Array[Vector3])
		_add_rot_keys(anim, skel, skel_prefix, "Thigh_%s" % s_key, ts, hind_th[s_key] as Array[Vector3])
		_add_rot_keys(anim, skel, skel_prefix, "Gaskin_%s" % s_key, ts, hind_gk[s_key] as Array[Vector3])
		_add_rot_keys(anim, skel, skel_prefix, "HindCannon_%s" % s_key, ts, hind_cn[s_key] as Array[Vector3])
		_add_rot_keys(anim, skel, skel_prefix, "HindHoof_%s" % s_key, ts, hind_hf[s_key] as Array[Vector3])

	return anim


func _load_crossing_audio() -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	if _sfx_rustle == null and ResourceLoader.exists(PATH_SFX_RUSTLE):
		_sfx_rustle = load(PATH_SFX_RUSTLE) as AudioStream
	if _sfx_snow_shed == null and ResourceLoader.exists(PATH_SFX_SNOW_SHED):
		_sfx_snow_shed = load(PATH_SFX_SNOW_SHED) as AudioStream
	if _sfx_land_1 == null and ResourceLoader.exists(PATH_SFX_LAND_1):
		_sfx_land_1 = load(PATH_SFX_LAND_1) as AudioStream
	if _sfx_land_2 == null and ResourceLoader.exists(PATH_SFX_LAND_2):
		_sfx_land_2 = load(PATH_SFX_LAND_2) as AudioStream
	if _sfx_gravel.is_empty():
		for gp: String in PATH_SFX_GRAVEL:
			if ResourceLoader.exists(gp):
				var gs: AudioStream = load(gp) as AudioStream
				if gs != null:
					_sfx_gravel.append(gs)
	if _sfx_snow.is_empty():
		for sp: String in PATH_SFX_SNOW:
			if ResourceLoader.exists(sp):
				var ss: AudioStream = load(sp) as AudioStream
				if ss != null:
					_sfx_snow.append(ss)


func _play_crossing_sfx(stream: AudioStream, vol_db: float = -4.0, pitch_scale: float = 1.0, secondary: bool = false) -> void:
	if stream == null or Engine.is_editor_hint():
		return
	if DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	var ap: AudioStreamPlayer3D = _bus_cross_audio_2 if secondary else _bus_cross_audio
	if not is_instance_valid(ap):
		return
	ap.stream = stream
	ap.volume_db = vol_db
	ap.pitch_scale = pitch_scale
	ap.play()


func _build_bus_stop_crossing_stag(stag_scene: PackedScene) -> void:
	if not is_instance_valid(_road) or not _road.has_method("sample_main_road_frame"):
		return
	var frame: Dictionary = _road.call("sample_main_road_frame", BUS_STOP_CROSS_DIST_M) as Dictionary
	if frame.is_empty():
		return
	var c_pos: Vector3 = frame["pos"] as Vector3
	var c_fwd: Vector3 = (frame["fwd"] as Vector3)
	c_fwd.y = 0.0
	c_fwd = c_fwd.normalized()
	var c_right: Vector3 = (frame["right"] as Vector3)
	c_right.y = 0.0
	c_right = c_right.normalized()

	_bus_cross_frame_pos = c_pos
	_bus_cross_frame_fwd = c_fwd
	_bus_cross_frame_right = c_right

	var raw_pts: Array[Vector3] = [
		c_pos - c_right * 12.5 - c_fwd * 3.5,  # p0: North pine brush (driver's left)
		c_pos - c_right * 7.8 - c_fwd * 1.5,   # p1: Left snowbank crest takeoff
		c_pos - c_right * 1.5 + c_fwd * 1.0,   # p2: Road landing spot after first leap
		c_pos + c_right * 4.8 + c_fwd * 3.5,   # p3: Far shoulder takeoff east of shelter
		c_pos + c_right * 11.2 + c_fwd * 6.0,  # p4: South snowbank landing
		c_pos + c_right * 26.0 + c_fwd * 11.0, # p5: Deep South pines escape
	]
	_bus_cross_pts.clear()
	for pi: int in range(raw_pts.size()):
		var pt: Vector3 = raw_pts[pi]
		var pxz: Vector2 = Vector2(pt.x, pt.z)
		if (pi == 0 or pi == 5) and _nearest_trunk_dist(pxz) < 2.2:
			var best_xz: Vector2 = pxz
			var best_d: float = _nearest_trunk_dist(pxz)
			for ring_r: float in [2.0, 3.8, 5.5]:
				for ang_i: int in range(8):
					var ang: float = TAU * float(ang_i) / 8.0
					var cand: Vector2 = pxz + Vector2(cos(ang), sin(ang)) * ring_r
					var td: float = _nearest_trunk_dist(cand)
					if td > best_d and _sample_drivable_dist(cand) >= (MIN_ROAD_CLEARANCE if pi == 5 else 6.0):
						best_d = td
						best_xz = cand
			pt = Vector3(best_xz.x, pt.y, best_xz.y)
		pt.y = _sample_ground_y(pt.x, pt.z)
		_bus_cross_pts.append(pt)

	var p0: Vector3 = _bus_cross_pts[0]
	var p2: Vector3 = _bus_cross_pts[2]
	var dir_xz: Vector2 = Vector2(p2.x - p0.x, p2.z - p0.z).normalized()
	var yaw_rad: float = atan2(-dir_xz.x, -dir_xz.y)

	var stag_root: Node3D = Node3D.new()
	stag_root.name = "Stag_BusStopCrosser"
	stag_root.position = p0
	stag_root.rotation = Vector3(0.0, yaw_rad, 0.0)
	stag_root.scale = Vector3(1.06, 1.06, 1.06)
	add_child(stag_root)

	var model_inst: Node3D = stag_scene.instantiate() as Node3D
	if model_inst == null:
		stag_root.queue_free()
		return
	model_inst.name = "Model"
	model_inst.rotation.y = PI
	stag_root.add_child(model_inst)

	var anim_player: AnimationPlayer = _find_animation_player(model_inst)
	if anim_player != null:
		_ensure_leap_and_gallop_animations(anim_player, model_inst)
		anim_player.active = not Engine.is_editor_hint()

	var body: AnimatableBody3D = AnimatableBody3D.new()
	body.name = "BodyProxy"
	body.sync_to_physics = false
	body.collision_layer = 1
	body.collision_mask = 0
	stag_root.add_child(body)

	var cshape: CollisionShape3D = CollisionShape3D.new()
	cshape.shape = _shared_capsule
	cshape.position = Vector3(0.0, 1.05, 0.0)
	cshape.rotation = Vector3(deg_to_rad(90.0), 0.0, 0.0)
	body.add_child(cshape)
	_proxy_count += 1

	_bus_cross_audio = AudioStreamPlayer3D.new()
	_bus_cross_audio.name = "CrossingAudio3D"
	_bus_cross_audio.unit_size = 9.5
	_bus_cross_audio.max_distance = 68.0
	_bus_cross_audio.bus = &"Master"
	stag_root.add_child(_bus_cross_audio)

	_bus_cross_audio_2 = AudioStreamPlayer3D.new()
	_bus_cross_audio_2.name = "CrossingAudioLayer3D"
	_bus_cross_audio_2.unit_size = 9.5
	_bus_cross_audio_2.max_distance = 68.0
	_bus_cross_audio_2.bus = &"Master"
	stag_root.add_child(_bus_cross_audio_2)
	_load_crossing_audio()

	_bus_stop_crossing_triggered = false
	_bus_stop_crossing_completed = false
	_bus_cross_phase = -1
	_bus_cross_phase_t = 0.0
	_bus_cross_peak_rel_y = 0.0

	var entry: Dictionary = {
		"id": "Stag_BusStopCrosser",
		"root": stag_root,
		"anim_player": anim_player,
		"body_proxy": body,
		"home": Vector2(p0.x, p0.z),
		"radius": 22.0,
		"state": StagState.CROSSING_WAIT,
		"timer": 99.0,
		"target_xz": Vector2(_bus_cross_pts[5].x, _bus_cross_pts[5].z),
		"yaw": yaw_rad,
		"pitch": 0.0,
		"current_clip": "",
	}
	_bus_crosser_idx = _stags.size()
	_stags.append(entry)
	_apply_state_clip(entry, true)


func _check_bus_stop_crossing_trigger(entry: Dictionary, cam_pos: Vector3, cam_vel_xz: Vector2, has_cam: bool) -> void:
	if _bus_stop_crossing_triggered or _qa_camera_calm or _bus_cross_pts.size() < 6:
		return

	var probe_pos: Vector3 = Vector3.ZERO
	var vel_xz: Vector2 = Vector2.ZERO
	var min_speed: float = 1.8
	var active_probe: bool = false

	if is_instance_valid(_tracked_vehicle):
		var v_driven: bool = false
		if _tracked_vehicle.has_method("is_driven"):
			v_driven = bool(_tracked_vehicle.call("is_driven"))
		var qa_ovr: Variant = _tracked_vehicle.get("_qa_override_active")
		if qa_ovr is bool and bool(qa_ovr):
			v_driven = true
		if v_driven:
			probe_pos = _tracked_vehicle.global_position
			var lv_v: Variant = _tracked_vehicle.get("linear_velocity")
			if lv_v is Vector3:
				var lv: Vector3 = lv_v as Vector3
				vel_xz = Vector2(lv.x, lv.z)
			active_probe = true

	if not active_probe and has_cam and cam_vel_xz.length() >= 4.0:
		probe_pos = cam_pos
		vel_xz = cam_vel_xz
		min_speed = 4.0
		active_probe = true

	if not active_probe:
		return

	var rel: Vector3 = probe_pos - _bus_cross_frame_pos
	var lat: float = rel.dot(_bus_cross_frame_right)
	if absf(lat) >= 14.0:
		return
	var speed: float = vel_xz.length()
	if speed < min_speed:
		return

	var to_cross_xz: Vector2 = Vector2(_bus_cross_frame_pos.x - probe_pos.x, _bus_cross_frame_pos.z - probe_pos.z)
	var dist_xz: float = to_cross_xz.length()
	if dist_xz < 10.0:
		return
	var closing_speed: float = to_cross_xz.normalized().dot(vel_xz)
	if closing_speed < min_speed * 0.75:
		return

	var trigger_dist: float = clampf(closing_speed * 2.85, 30.0, 64.0)
	if dist_xz > trigger_dist:
		return

	# Trigger one-shot bus stop crossing!
	_bus_stop_crossing_triggered = true
	_bus_cross_phase = 0
	_bus_cross_phase_t = 0.0
	_bus_cross_peak_rel_y = 0.0
	_bus_cross_step_accum = 0.0
	_bus_cross_step_idx = 0
	entry["state"] = StagState.CROSSING_ACTIVE
	var body: AnimatableBody3D = entry.get("body_proxy", null) as AnimatableBody3D
	if is_instance_valid(body):
		body.collision_layer = 0
	_play_named_clip(entry, "Gallop", 0.12, 1.25, true)
	_play_crossing_sfx(_sfx_rustle, -2.5, 0.96, false)
	_play_crossing_sfx(_sfx_snow_shed, -5.0, 1.02, true)


func _advance_bus_stop_crossing(entry: Dictionary, dt: float) -> void:
	var root: Node3D = entry.get("root", null) as Node3D
	if not is_instance_valid(root) or _bus_cross_pts.size() < 6:
		return

	var p_a: Vector3 = _bus_cross_pts[mini(_bus_cross_phase, 4)]
	var p_b: Vector3 = _bus_cross_pts[mini(_bus_cross_phase + 1, 5)]
	var seg_len: float = maxf(Vector2(p_b.x - p_a.x, p_b.z - p_a.z).length(), 0.1)
	var seg_dir: Vector2 = Vector2(p_b.x - p_a.x, p_b.z - p_a.z) / seg_len
	var target_yaw: float = atan2(-seg_dir.x, -seg_dir.y)
	entry["yaw"] = lerp_angle(float(entry["yaw"]), target_yaw, minf(1.0, dt * 11.0))

	var speed: float = 9.5
	var jump_h: float = 0.0
	var is_jump: bool = false
	match _bus_cross_phase:
		0:
			speed = 11.5
		1:
			speed = 9.2
			jump_h = 1.15
			is_jump = true
		2:
			speed = 9.5
		3:
			speed = 9.0
			jump_h = 1.05
			is_jump = true
		4:
			var frac4: float = clampf(_bus_cross_phase_t / maxf(seg_len / 7.2, 0.5), 0.0, 1.0)
			speed = lerpf(8.5, 5.5, frac4)
			if frac4 > 0.55 and str(entry.get("current_clip", "")) != "Trot":
				_play_named_clip(entry, "Trot", 0.25, 1.25, false)

	var phase_dur: float = seg_len / maxf(speed, 1.0)
	if _bus_cross_phase == 4:
		phase_dur = seg_len / 7.0
	_bus_cross_phase_t += dt
	var u: float = clampf(_bus_cross_phase_t / maxf(phase_dur, 0.05), 0.0, 1.0)

	var pos_xz: Vector2 = Vector2(lerpf(p_a.x, p_b.x, u), lerpf(p_a.z, p_b.z, u))
	var gy: float = _sample_ground_y(pos_xz.x, pos_xz.y)
	var arc_y: float = 4.0 * jump_h * u * (1.0 - u) if is_jump else 0.0
	_bus_cross_peak_rel_y = maxf(_bus_cross_peak_rel_y, arc_y)
	root.position = Vector3(pos_xz.x, gy + arc_y, pos_xz.y)

	var pitch: float = 0.0
	if is_jump:
		pitch = lerpf(deg_to_rad(16.0), deg_to_rad(-14.0), u)
	else:
		var hf: float = _sample_ground_y(pos_xz.x + seg_dir.x * 0.75, pos_xz.y + seg_dir.y * 0.75)
		var hb: float = _sample_ground_y(pos_xz.x - seg_dir.x * 0.75, pos_xz.y - seg_dir.y * 0.75)
		pitch = clampf(atan2(hf - hb, 1.50), -0.18, 0.18)
	entry["pitch"] = lerpf(float(entry["pitch"]), pitch, minf(1.0, dt * 10.0))
	root.rotation = Vector3(float(entry["pitch"]), float(entry["yaw"]), 0.0)

	# Rhythmic hoof SFX on road (phase 2) and snow escape (phase 4)
	if _bus_cross_phase == 2:
		_bus_cross_step_accum += dt
		if _bus_cross_step_accum >= 0.22 and not _sfx_gravel.is_empty():
			_bus_cross_step_accum -= 0.22
			_bus_cross_step_idx = (_bus_cross_step_idx + 1) % _sfx_gravel.size()
			_play_crossing_sfx(_sfx_gravel[_bus_cross_step_idx], -3.0, _rng.randf_range(0.92, 1.08), false)
	elif _bus_cross_phase == 4:
		_bus_cross_step_accum += dt
		if _bus_cross_step_accum >= 0.28 and not _sfx_snow.is_empty():
			_bus_cross_step_accum -= 0.28
			_bus_cross_step_idx = (_bus_cross_step_idx + 1) % _sfx_snow.size()
			_play_crossing_sfx(_sfx_snow[_bus_cross_step_idx], -5.0, _rng.randf_range(0.90, 1.06), false)

	if u < 1.0:
		return

	_bus_cross_phase += 1
	_bus_cross_phase_t = 0.0
	_bus_cross_step_accum = 0.0
	match _bus_cross_phase:
		1:
			_play_named_clip(entry, "Leap", 0.08, 1.08, true)
		2:
			_play_named_clip(entry, "Gallop", 0.10, 1.25, true)
			_play_crossing_sfx(_sfx_land_1, -1.5, 0.92, true)
		3:
			_play_named_clip(entry, "Leap", 0.08, 1.05, true)
		4:
			_play_named_clip(entry, "Gallop", 0.10, 1.15, true)
			_play_crossing_sfx(_sfx_land_2, -2.5, 0.95, true)
		_:
			# Crossing complete — settle naturally in the South pines as a regular herd stag
			_bus_stop_crossing_completed = true
			_bus_cross_phase = 5
			var p5: Vector3 = _bus_cross_pts[5]
			entry["home"] = Vector2(p5.x, p5.z)
			entry["state"] = StagState.IDLE_ALERT
			entry["timer"] = _rng.randf_range(5.0, 9.0)
			entry["pitch"] = 0.0
			root.rotation = Vector3(0.0, float(entry["yaw"]), 0.0)
			var body: AnimatableBody3D = entry.get("body_proxy", null) as AnimatableBody3D
			if is_instance_valid(body):
				body.collision_layer = 1
			_apply_state_clip(entry, false)


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for ch: Node in node.get_children():
		var res: AnimationPlayer = _find_animation_player(ch)
		if res != null:
			return res
	return null


func _pick_roam_target(home_xz: Vector2, radius: float, cur_xz: Vector2) -> Vector2:
	for _try_idx: int in range(18):
		var a: float = _rng.randf() * TAU
		var r: float = _rng.randf_range(5.0, radius)
		var cand: Vector2 = home_xz + Vector2(cos(a) * r, sin(a) * r)
		if cand.distance_to(cur_xz) < 5.5:
			continue
		if _is_valid_forest_point(cand, MIN_ROAD_CLEARANCE, 2.6):
			return cand
	return _find_clear_ground_point(home_xz, 0.0, radius * 0.5, MIN_ROAD_CLEARANCE, 2.5)


func _pick_flee_target(home_xz: Vector2, radius: float, cur_xz: Vector2, away_dir: Vector2) -> Vector2:
	var base_a: float = atan2(away_dir.y, away_dir.x)
	for spread_i: int in range(12):
		var off: float = _rng.randf_range(-0.9, 0.9) * (1.0 + float(spread_i) * 0.15)
		var dist: float = _rng.randf_range(16.0, radius * 1.15)
		var cand: Vector2 = cur_xz + Vector2(cos(base_a + off) * dist, sin(base_a + off) * dist)
		if cand.distance_to(home_xz) > radius * 1.35:
			cand = home_xz + (cand - home_xz).normalized() * radius
		if _is_valid_forest_point(cand, MIN_ROAD_CLEARANCE, 2.6):
			return cand
	return home_xz


func _find_clear_ground_point(center: Vector2, r_min: float, r_max: float, road_min: float, trunk_min: float) -> Vector2:
	if r_min <= 0.05 and _is_valid_forest_point(center, road_min, trunk_min):
		return center
	for ring_i: int in range(1, 16):
		var r: float = lerpf(maxf(1.0, r_min), maxf(2.0, r_max), float(ring_i) / 15.0)
		for k: int in range(12):
			var a: float = TAU * float(k) / 12.0 + float(ring_i) * 0.35
			var cand: Vector2 = center + Vector2(cos(a) * r, sin(a) * r)
			if _is_valid_forest_point(cand, road_min, trunk_min):
				return cand
	return center


func _is_valid_forest_point(pos_xz: Vector2, road_min: float, trunk_min: float) -> bool:
	if _sample_drivable_dist(pos_xz) < road_min:
		return false
	if pos_xz.distance_to(CABIN_POS_XZ) < 14.0:
		return false
	if pos_xz.distance_to(EASTER_EGG_POS_XZ) < 14.0:
		return false
	if _nearest_trunk_dist(pos_xz) < trunk_min:
		return false
	return true


func _sample_ground_y(x: float, z: float) -> float:
	if is_instance_valid(_road) and _road.has_method("sample_terrain_y"):
		return float(_road.call("sample_terrain_y", x, z))
	return 4.40


func _sample_drivable_dist(pos_xz: Vector2) -> float:
	if is_instance_valid(_road) and _road.has_method("get_distance_to_drivable_xz"):
		return float(_road.call("get_distance_to_drivable_xz", pos_xz))
	return 99.0


func _insert_trunk(pos_xz: Vector2) -> void:
	var key: Vector2i = Vector2i(int(floor(pos_xz.x / TRUNK_CELL_SIZE)), int(floor(pos_xz.y / TRUNK_CELL_SIZE)))
	if not _trunk_grid.has(key):
		var bucket: Array[Vector2] = []
		_trunk_grid[key] = bucket
	(_trunk_grid[key] as Array[Vector2]).append(pos_xz)


func _nearest_trunk_dist(pos_xz: Vector2) -> float:
	var cx: int = int(floor(pos_xz.x / TRUNK_CELL_SIZE))
	var cz: int = int(floor(pos_xz.y / TRUNK_CELL_SIZE))
	var best_d2: float = 999999.0
	for dx: int in range(-1, 2):
		for dz: int in range(-1, 2):
			var k: Vector2i = Vector2i(cx + dx, cz + dz)
			if not _trunk_grid.has(k):
				continue
			var pts: Array[Vector2] = _trunk_grid[k] as Array[Vector2]
			for p: Vector2 in pts:
				var d2: float = pos_xz.distance_squared_to(p)
				if d2 < best_d2:
					best_d2 = d2
	return sqrt(best_d2)


func _compute_trunk_repulsion(pos_xz: Vector2, avoid_r: float) -> Vector2:
	var cx: int = int(floor(pos_xz.x / TRUNK_CELL_SIZE))
	var cz: int = int(floor(pos_xz.y / TRUNK_CELL_SIZE))
	var r2: float = avoid_r * avoid_r
	var push: Vector2 = Vector2.ZERO
	for dx: int in range(-1, 2):
		for dz: int in range(-1, 2):
			var k: Vector2i = Vector2i(cx + dx, cz + dz)
			if not _trunk_grid.has(k):
				continue
			var pts: Array[Vector2] = _trunk_grid[k] as Array[Vector2]
			for p: Vector2 in pts:
				var delta_v: Vector2 = pos_xz - p
				var d2: float = delta_v.length_squared()
				if d2 > 0.002 and d2 < r2:
					var d: float = sqrt(d2)
					push += (delta_v / d) * ((avoid_r - d) / avoid_r) * 2.2
	return push
