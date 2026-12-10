class_name QAElevatorTest
extends Node

## Automated Jolt Physics + Layer-2 Raycast + Clearance Interlock UX Verification Suite
## for Sector84Elevator3D.

const EYE_HEIGHT_M: float = 1.66
const RAY_MASK_INTERACT: int = (1 << 0) | (1 << 1)
const RAY_MAX_DIST: float = 4.2
const WALK_SPEED: float = 4.2
const GRAVITY: float = 18.0


static func run_all(
	elevator: Sector84Elevator3D,
	player: CharacterBody3D,
	tree: SceneTree
) -> Dictionary:
	var failures: Array[String] = []
	if elevator == null or not is_instance_valid(elevator):
		_record(failures, "PRECHECK", false, "Sector84Elevator3D missing")
		return {"passed": false, "failures": failures}
	if player == null or not is_instance_valid(player):
		_record(failures, "PRECHECK", false, "OperatorPlayer missing")
		return {"passed": false, "failures": failures}

	var world: World3D = elevator.get_world_3d()
	var cam: Camera3D = _find_camera(player)
	if world == null or cam == null:
		_record(failures, "PRECHECK", false, "World3D or player camera missing")
		return {"passed": false, "failures": failures}

	var saved_xf: Transform3D = player.global_transform
	var saved_vel: Vector3 = player.velocity
	var saved_mask: int = player.collision_mask
	var prev_cam: Camera3D = elevator.get_viewport().get_camera_3d() if elevator.get_viewport() != null else null
	cam.current = true

	if player.has_method("set_fly_mode"):
		player.call("set_fly_mode", false)
	if player.has_method("set_crouch_toggled"):
		player.call("set_crouch_toggled", false)
	player.collision_mask = 1

	GameState.set_security_clearance_level(1)
	elevator.qa_set_floor_immediate(0, 1.0)
	await _wait_physics_frames(tree, 3)

	# ------------------------------------------------------------------
	# 1. Walk from North Connecting Hallway into Elevator Cab on Floor 0
	# ------------------------------------------------------------------
	var zc: float = Sector84Elevator3D.PORTAL_Z_CENTER
	player.global_position = Vector3(0.0, 0.02, zc)
	player.velocity = Vector3.ZERO
	await _walk_player_to_x(player, tree, 3.85, 70)
	var entered_ok: bool = player.global_position.x >= 3.45 and absf(player.global_position.y - 0.0) < 0.12
	_record(
		failures,
		"1_WALK_INTO_CAB_FROM_AIRLOCK",
		entered_ok,
		"pos=%s" % str(player.global_position.snapped(Vector3(0.01, 0.01, 0.01)))
	)

	# ------------------------------------------------------------------
	# 2. Layer-2 Raycasts against all 10 interactive controls + Nameplate row hitboxes
	# ------------------------------------------------------------------
	var targets: Dictionary = elevator.get_control_targets()
	var expected_ids: Array[String] = [
		"floor_0", "floor_1", "floor_2", "floor_3",
		"door_toggle", "clearance_key",
		"call_0", "call_1", "call_2", "call_3",
	]
	var missing: Array[String] = []
	var shadowed: Array[String] = []
	for cid: String in expected_ids:
		var body: CollisionObject3D = targets.get(cid) as CollisionObject3D
		if body == null:
			missing.append(cid)
			continue
		var stand_pos: Vector3 = Vector3(3.85, 0.02, zc + 0.16)
		if cid.begins_with("call_"):
			var f_idx: int = int(cid.trim_prefix("call_"))
			stand_pos = Vector3(1.10, float(f_idx) * 5.0 + 0.02, zc + 0.69)
		var target_pt: Vector3 = body.to_global(Vector3(0.0, 0.0, 0.02))
		var hit: Dictionary = _raycast_from_eye(world, player, cam, stand_pos, target_pt)
		var col: CollisionObject3D = hit.get("collider") as CollisionObject3D
		if col == null or (col.collision_layer & 2) == 0 or col != body:
			shadowed.append("%s->%s" % [cid, col.name if col != null else "NONE"])
		# Also verify clicking the wide right-side engraved nameplate hits the floor control cleanly
		if cid.begins_with("floor_"):
			var plate_pt: Vector3 = body.to_global(Vector3(0.42, 0.0, 0.02))
			var phit: Dictionary = _raycast_from_eye(world, player, cam, stand_pos, plate_pt)
			var pcol: CollisionObject3D = phit.get("collider") as CollisionObject3D
			if pcol != body:
				shadowed.append("%s_plate->%s" % [cid, pcol.name if pcol != null else "NONE"])

	var ray_ok: bool = missing.is_empty() and shadowed.is_empty()
	_record(
		failures,
		"2_ALL_10_LAYER2_BUTTON_RAYCASTS",
		ray_ok,
		"all 10 controls + floor nameplates hit cleanly" if ray_ok else "missing=%s shadowed=%s" % [str(missing), str(shadowed)]
	)

	# ------------------------------------------------------------------
	# 3. Floor 3 Clearance Level 3 Interlock & Key Switch
	# ------------------------------------------------------------------
	player.global_position = Vector3(3.85, 0.02, zc + 0.16)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)

	elevator.press_control("floor_3")
	await _wait_physics_frames(tree, 6)
	var denied_ok: bool = (
		GameState.security_clearance_level == 1
		and elevator.get_current_floor() == 0
		and elevator.get_state_name() == "IDLE_OPEN"
	)

	elevator.press_control("clearance_key")
	await _wait_physics_frames(tree, 4)
	var key_ok: bool = GameState.security_clearance_level == 3
	_record(
		failures,
		"3_FLOOR3_CLEARANCE_INTERLOCK_AND_KEY",
		denied_ok and key_ok,
		"denied=%s key_lvl3=%s" % [str(denied_ok), str(key_ok)]
	)

	# ------------------------------------------------------------------
	# 4. Ride Cab & Walk Out into Simple Test Rooms (0 -> 1 -> 2 -> 3 -> 0)
	# ------------------------------------------------------------------
	var trip_ok: bool = true
	var trip_notes: Array[String] = []
	for dest: int in [1, 2, 3, 0]:
		elevator.press_control("floor_%d" % dest)
		var arrived: bool = await _wait_for_arrival_while_riding(elevator, player, tree, dest, 550)
		var expected_y: float = float(dest) * 5.0
		var y_ok: bool = arrived and absf(player.global_position.y - expected_y) < 0.14
		var exit_ok: bool = false
		var return_ok: bool = false
		if y_ok:
			await _walk_player_to_x(player, tree, -0.80, 95)
			exit_ok = player.global_position.x <= -0.35 and absf(player.global_position.y - expected_y) < 0.14
			await _walk_player_to_x(player, tree, 3.85, 95)
			return_ok = player.global_position.x >= 3.45 and absf(player.global_position.y - expected_y) < 0.14
		if not (y_ok and exit_ok and return_ok):
			trip_ok = false
		trip_notes.append("F%d(arr=%s,y=%.2f,out=%s,in=%s)" % [dest, str(y_ok), player.global_position.y, str(exit_ok), str(return_ok)])

	_record(
		failures,
		"4_RIDE_AND_WALK_ALL_FLOORS_0_1_2_3_0",
		trip_ok,
		" ".join(trip_notes)
	)

	# ------------------------------------------------------------------
	# 5. Closed Landing Door Blocks Shaft Entry & Hall Call Summons Cab
	# ------------------------------------------------------------------
	elevator.qa_set_floor_immediate(1, 1.0)
	player.global_position = Vector3(1.20, 0.02, zc)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 4)

	await _walk_player_to_x(player, tree, 3.60, 45)
	var blocked_ok: bool = player.global_position.x < 2.75

	elevator.press_control("call_0")
	var summoned: bool = await _wait_for_arrival(elevator, tree, 0, 450)
	var summon_ok: bool = summoned and elevator.is_doors_open()
	_record(
		failures,
		"5_CLOSED_DOOR_SHAFT_BLOCK_AND_HALL_CALL",
		blocked_ok and summon_ok,
		"blocked_x=%.2f summoned=%s" % [player.global_position.x, str(summon_ok)]
	)

	# ------------------------------------------------------------------
	# 6. Zero Trimesh & Analytical Proxy Count Check
	# ------------------------------------------------------------------
	var trimesh_cnt: int = _count_trimesh_shapes(elevator)
	var proxy_cnt: int = elevator.get_collision_proxy_count()
	var bolt_cnt: int = elevator.get_bolt_instance_count()
	var proxy_ok: bool = trimesh_cnt == 0 and proxy_cnt >= 20 and bolt_cnt >= 20
	_record(
		failures,
		"6_ZERO_TRIMESH_AND_PROXIES",
		proxy_ok,
		"trimesh=%d proxies=%d bolts=%d" % [trimesh_cnt, proxy_cnt, bolt_cnt]
	)

	# Restore clean initial state
	GameState.set_security_clearance_level(1)
	elevator.qa_set_floor_immediate(0, 1.0)
	player.global_transform = saved_xf
	player.velocity = saved_vel
	player.collision_mask = saved_mask
	if prev_cam != null and is_instance_valid(prev_cam):
		prev_cam.current = true

	return {"passed": failures.is_empty(), "failures": failures}


static func _record(failures: Array[String], tag: String, ok: bool, detail: String) -> void:
	if ok:
		print("[QA-ELEVATOR-TEST] PASS %s: %s" % [tag, detail])
	else:
		print("[QA-ELEVATOR-TEST] FAIL %s: %s" % [tag, detail])
		failures.append("%s: %s" % [tag, detail])


static func _find_camera(player: CharacterBody3D) -> Camera3D:
	if player.has_method("get_camera"):
		return player.call("get_camera") as Camera3D
	return player.get_node_or_null("HeadPivot/FirstPersonCamera") as Camera3D


static func _wait_physics_frames(tree: SceneTree, count: int) -> void:
	for _i: int in range(count):
		await tree.physics_frame


static func _walk_player_to_x(player: CharacterBody3D, tree: SceneTree, target_x: float, max_frames: int) -> void:
	var dt: float = 1.0 / 60.0
	for _i: int in range(max_frames):
		var dx: float = target_x - player.global_position.x
		if absf(dx) <= 0.06:
			break
		var dir_x: float = signf(dx)
		player.velocity.x = dir_x * WALK_SPEED
		player.velocity.z = (Sector84Elevator3D.PORTAL_Z_CENTER - player.global_position.z) * 3.0
		if not player.is_on_floor():
			player.velocity.y -= GRAVITY * dt
		else:
			player.velocity.y = -0.3
		player.move_and_slide()
		await tree.physics_frame
	player.velocity = Vector3.ZERO


static func _wait_for_arrival_while_riding(
	elevator: Sector84Elevator3D,
	player: CharacterBody3D,
	tree: SceneTree,
	target_floor: int,
	max_frames: int
) -> bool:
	var dt: float = 1.0 / 60.0
	for _i: int in range(max_frames):
		player.velocity.x = 0.0
		player.velocity.z = 0.0
		if not player.is_on_floor():
			player.velocity.y -= GRAVITY * dt
		else:
			player.velocity.y = -0.3
		player.move_and_slide()
		await tree.physics_frame
		if elevator.get_current_floor() == target_floor and elevator.is_doors_open():
			return true
	return false


static func _wait_for_arrival(
	elevator: Sector84Elevator3D,
	tree: SceneTree,
	target_floor: int,
	max_frames: int
) -> bool:
	for _i: int in range(max_frames):
		await tree.physics_frame
		if elevator.get_current_floor() == target_floor and elevator.is_doors_open():
			return true
	return false


static func _raycast_from_eye(
	world: World3D,
	player: CharacterBody3D,
	cam: Camera3D,
	stand_pos: Vector3,
	world_target: Vector3
) -> Dictionary:
	player.global_position = stand_pos
	var eye_pos: Vector3 = stand_pos + Vector3(0.0, EYE_HEIGHT_M, 0.0)
	var to_t: Vector3 = (world_target - eye_pos).normalized()
	player.rotation.y = atan2(-to_t.x, -to_t.z)
	var hp: Node3D = player.get_node_or_null("HeadPivot") as Node3D
	if hp != null:
		hp.position = Vector3(0.0, EYE_HEIGHT_M, 0.0)
		hp.rotation.x = asin(clampf(to_t.y, -0.99, 0.99))
	cam.global_position = eye_pos
	cam.look_at(world_target, Vector3.UP)

	var ray_from: Vector3 = cam.global_position
	var ray_to: Vector3 = ray_from + (-cam.global_transform.basis.z) * RAY_MAX_DIST
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, RAY_MASK_INTERACT)
	query.exclude = [player.get_rid()]
	return world.direct_space_state.intersect_ray(query)


static func _count_trimesh_shapes(node: Node) -> int:
	var count: int = 0
	if node is CollisionShape3D:
		var cs: CollisionShape3D = node as CollisionShape3D
		if cs.shape is ConcavePolygonShape3D:
			count += 1
	for child: Node in node.get_children():
		count += _count_trimesh_shapes(child)
	return count
