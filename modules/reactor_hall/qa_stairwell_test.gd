class_name QAStairwellTest
extends Node

## Automated Jolt Physics + Walkability + Layer-2 Card Reader + Lock Interlock Suite
## for Sector84Stairwell3D across all 4 floors (B1 -> F1 -> F2 -> F3).

const EYE_HEIGHT_M: float = 1.66
const RAY_MASK_INTERACT: int = (1 << 0) | (1 << 1)
const RAY_MAX_DIST: float = 4.2
const WALK_SPEED: float = 4.2
const GRAVITY: float = 18.0


static func run_all(
	stairwell: Sector84Stairwell3D,
	elevator: Sector84Elevator3D,
	player: CharacterBody3D,
	tree: SceneTree
) -> Dictionary:
	var failures: Array[String] = []
	if stairwell == null or not is_instance_valid(stairwell):
		_record(failures, "PRECHECK", false, "Sector84Stairwell3D missing")
		return {"passed": false, "failures": failures}
	if player == null or not is_instance_valid(player):
		_record(failures, "PRECHECK", false, "OperatorPlayer missing")
		return {"passed": false, "failures": failures}

	var world: World3D = stairwell.get_world_3d()
	var cam: Camera3D = _find_camera(player)
	if world == null or cam == null:
		_record(failures, "PRECHECK", false, "World3D or player camera missing")
		return {"passed": false, "failures": failures}

	var saved_xf: Transform3D = player.global_transform
	var saved_vel: Vector3 = player.velocity
	var saved_mask: int = player.collision_mask
	var prev_cam: Camera3D = stairwell.get_viewport().get_camera_3d() if stairwell.get_viewport() != null else null
	cam.current = true

	if player.has_method("set_fly_mode"):
		player.call("set_fly_mode", false)
	if player.has_method("set_crouch_toggled"):
		player.call("set_crouch_toggled", false)
	player.collision_mask = 1

	GameState.set_has_komrad_clearance_card(false)
	GameState.set_komrad_server_door_unlocked(false)
	for fi: int in range(4):
		stairwell.set_door_open_immediate(fi, 0.0)
	if elevator != null:
		elevator.qa_set_floor_immediate(0, 0.0)
	await _wait_physics_frames(tree, 3)

	# ------------------------------------------------------------------
	# 1. Open B1 Stairwell Door & Walk from North Corridor into Stairwell
	# ------------------------------------------------------------------
	var zc: float = Sector84Stairwell3D.DOOR_PORTAL_Z_CENTER
	player.global_position = Vector3(1.20, 0.02, zc)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 3)

	var toggled_b1: bool = stairwell.toggle_door(0)
	await _wait_physics_frames(tree, 28)
	await _walk_player_to_xz(player, tree, Vector2(3.46, zc), 80)
	var b1_ok: bool = toggled_b1 and player.global_position.x >= 3.15 and absf(player.global_position.y - 0.0) < 0.14
	_record(
		failures,
		"1_B1_DOOR_OPEN_AND_ENTER_STAIRWELL",
		b1_ok,
		"pos=%s door_frac=%.2f" % [str(player.global_position.snapped(Vector3(0.01, 0.01, 0.01))), stairwell.get_door_open_frac(0)]
	)

	# ------------------------------------------------------------------
	# 2. Walk All 6 Switchback Flights (B1 -> F1 -> F2 -> F3)
	# ------------------------------------------------------------------
	var climb_ok: bool = true
	var climb_notes: Array[String] = []
	for li: int in range(3):
		var target_y: float = float(li + 1) * 5.0
		await _walk_player_to_xz(player, tree, Vector2(3.60, Sector84Stairwell3D.FLIGHT_A_Z_CENTER), 60)
		await _walk_player_to_xz(player, tree, Vector2(8.30, Sector84Stairwell3D.FLIGHT_A_Z_CENTER), 130)
		await _walk_player_to_xz(player, tree, Vector2(8.30, Sector84Stairwell3D.FLIGHT_B_Z_CENTER), 70)
		await _walk_player_to_xz(player, tree, Vector2(3.46, Sector84Stairwell3D.FLIGHT_B_Z_CENTER), 130)
		await _walk_player_to_xz(player, tree, Vector2(3.46, zc), 60)
		var y_ok: bool = absf(player.global_position.y - target_y) < 0.16 and player.global_position.x >= 2.85 and player.global_position.x <= 4.10
		if not y_ok:
			climb_ok = false
		climb_notes.append("F%d(y=%.2f,ok=%s)" % [li + 1, player.global_position.y, str(y_ok)])

	# Verify Flight A/B inner well guardrails & WestWellGuard block sideways falls into the center well
	var stair_guards_ok: bool = true
	player.global_position = Vector3(5.96, 1.28, Sector84Stairwell3D.FLIGHT_A_Z_CENTER)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(5.96, Sector84Stairwell3D.FLIGHT_B_Z_CENTER), 65)
	if player.global_position.z < -35.95:
		stair_guards_ok = false

	player.global_position = Vector3(5.96, 3.78, Sector84Stairwell3D.FLIGHT_B_Z_CENTER)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(5.96, Sector84Stairwell3D.FLIGHT_A_Z_CENTER), 65)
	if player.global_position.z > -36.82:
		stair_guards_ok = false

	player.global_position = Vector3(3.46, 5.02, zc)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(5.20, zc), 65)
	if player.global_position.x > 3.92:
		stair_guards_ok = false

	_record(
		failures,
		"2_WALK_ALL_FLIGHTS_B1_TO_F1_TO_F2_TO_F3",
		climb_ok and stair_guards_ok,
		"%s guards_ok=%s" % [" ".join(climb_notes), str(stair_guards_ok)]
	)

	# ------------------------------------------------------------------
	# 3. F1 Lobby & F2 Control Room A Vestibule Access via Stairwell Doors
	# ------------------------------------------------------------------
	var access_ok: bool = true
	var access_notes: Array[String] = []
	for fi: int in [1, 2]:
		var fy: float = float(fi) * 5.0
		if elevator != null:
			elevator.ensure_floor_loaded(fi)
		await _wait_physics_frames(tree, 3)
		player.global_position = Vector3(3.46, fy + 0.02, zc)
		player.velocity = Vector3.ZERO
		stairwell.set_door_open_immediate(fi, 0.92)
		await _wait_physics_frames(tree, 3)
		await _walk_player_to_xz(player, tree, Vector2(1.20, zc), 85)
		await _walk_player_to_xz(player, tree, Vector2(1.20, -39.00), 85)
		var in_vest: bool = player.global_position.z <= -38.40 and absf(player.global_position.y - fy) < 0.16
		stairwell.set_door_open_immediate(fi, 0.0)
		if not in_vest:
			access_ok = false
		access_notes.append("F%d(z=%.2f,y=%.2f,ok=%s)" % [fi, player.global_position.z, player.global_position.y, str(in_vest)])

	_record(
		failures,
		"3_F1_LOBBY_AND_F2_CONTROL_ROOM_VESTIBULE_ACCESS",
		access_ok,
		" ".join(access_notes)
	)

	# ------------------------------------------------------------------
	# 4. F3 Komrad Server Door Locked & Card Reader Denies Without Card
	# ------------------------------------------------------------------
	if elevator != null:
		elevator.ensure_floor_loaded(3)
	await _wait_physics_frames(tree, 3)
	player.global_position = Vector3(3.46, 15.02, zc)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 3)

	var locked_initial: bool = stairwell.is_door_locked(3)
	var open_refused: bool = not stairwell.toggle_door(3) and stairwell.get_door_open_frac(3) < 0.01
	await _walk_player_to_xz(player, tree, Vector2(1.60, zc), 50)
	var blocked_by_locked: bool = player.global_position.x >= 2.55

	var cr_body: StaticBody3D = stairwell.get_card_reader_body()
	var cr_ray_ok: bool = false
	if cr_body != null:
		var cr_target: Vector3 = cr_body.to_global(Vector3(0.0, 0.0, 0.08))
		var hit: Dictionary = _raycast_from_eye(world, player, cam, Vector3(3.48, 15.02, -37.54), cr_target)
		cr_ray_ok = hit.get("collider") == cr_body
	var denied_ok: bool = not stairwell.interact_card_reader() and stairwell.is_door_locked(3)
	_record(
		failures,
		"4_F3_KOMRAD_DOOR_LOCKED_AND_CARD_READER_DENIED",
		locked_initial and open_refused and blocked_by_locked and cr_ray_ok and denied_ok,
		"locked=%s refused=%s blocked_x=%.2f ray=%s denied=%s" % [str(locked_initial), str(open_refused), player.global_position.x, str(cr_ray_ok), str(denied_ok)]
	)

	# ------------------------------------------------------------------
	# 5. Future Clearance Card Unlock Hook Verified
	# ------------------------------------------------------------------
	GameState.set_has_komrad_clearance_card(true)
	var granted_ok: bool = stairwell.interact_card_reader() and (not stairwell.is_door_locked(3))
	var f3_opened: bool = stairwell.toggle_door(3)
	await _wait_physics_frames(tree, 28)
	await _walk_player_to_xz(player, tree, Vector2(3.46, zc), 50)
	await _walk_player_to_xz(player, tree, Vector2(1.20, zc), 85)
	await _walk_player_to_xz(player, tree, Vector2(1.20, -39.00), 85)
	var f3_vest_ok: bool = player.global_position.z <= -38.40 and absf(player.global_position.y - 15.00) < 0.16
	_record(
		failures,
		"5_F3_FUTURE_CARD_UNLOCK_HOOK_VERIFIED",
		granted_ok and f3_opened and f3_vest_ok,
		"granted=%s opened=%s f3_vest=%s pos=%s" % [str(granted_ok), str(f3_opened), str(f3_vest_ok), str(player.global_position.snapped(Vector3(0.01, 0.01, 0.01)))]
	)

	# ------------------------------------------------------------------
	# 6. Zero Trimesh & Analytical Proxy Count Check
	# ------------------------------------------------------------------
	var trimesh_cnt: int = _count_trimesh_shapes(stairwell)
	var proxy_cnt: int = stairwell.get_collision_proxy_count()
	var bolt_cnt: int = stairwell.get_bolt_instance_count()
	var proxy_ok: bool = trimesh_cnt == 0 and proxy_cnt >= 40 and bolt_cnt >= 20
	_record(
		failures,
		"6_ZERO_TRIMESH_AND_PROXIES",
		proxy_ok,
		"trimesh=%d proxies=%d bolts=%d" % [trimesh_cnt, proxy_cnt, bolt_cnt]
	)

	# Restore clean initial state (door locked, card not yet created)
	GameState.set_has_komrad_clearance_card(false)
	GameState.set_komrad_server_door_unlocked(false)
	for fi: int in range(4):
		stairwell.set_door_open_immediate(fi, 0.0)
	if elevator != null:
		elevator.qa_set_floor_immediate(0, 1.0)
	player.global_transform = saved_xf
	player.velocity = saved_vel
	player.collision_mask = saved_mask
	if prev_cam != null and is_instance_valid(prev_cam):
		prev_cam.current = true

	return {"passed": failures.is_empty(), "failures": failures}


static func _record(failures: Array[String], tag: String, ok: bool, detail: String) -> void:
	if ok:
		print("[QA-STAIRWELL-TEST] PASS %s: %s" % [tag, detail])
	else:
		print("[QA-STAIRWELL-TEST] FAIL %s: %s" % [tag, detail])
		failures.append("%s: %s" % [tag, detail])


static func _find_camera(player: CharacterBody3D) -> Camera3D:
	if player.has_method("get_camera"):
		return player.call("get_camera") as Camera3D
	return player.get_node_or_null("HeadPivot/FirstPersonCamera") as Camera3D


static func _wait_physics_frames(tree: SceneTree, count: int) -> void:
	for _i: int in range(count):
		await tree.physics_frame


static func _walk_player_to_xz(player: CharacterBody3D, tree: SceneTree, target_xz: Vector2, max_frames: int) -> void:
	var dt: float = 1.0 / 60.0
	for _i: int in range(max_frames):
		var delta_xz: Vector2 = target_xz - Vector2(player.global_position.x, player.global_position.z)
		var dist: float = delta_xz.length()
		if dist <= 0.12:
			break
		var dir: Vector2 = delta_xz / dist
		player.velocity.x = dir.x * WALK_SPEED
		player.velocity.z = dir.y * WALK_SPEED
		if not player.is_on_floor():
			player.velocity.y -= GRAVITY * dt
		else:
			player.velocity.y = -0.35
		player.move_and_slide()
		await tree.physics_frame
	player.velocity = Vector3.ZERO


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
