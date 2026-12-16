class_name QAServerRoomTest
extends Node

## Automated Jolt Physics + Walkability + Balcony Stair Climb + Prop Collision Suite
## for KomradServerRoom3D (Floor 3 K.O.M.R.A.D.-84 Cathedral Server Room).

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

	var saved_xf: Transform3D = player.global_transform
	var saved_vel: Vector3 = player.velocity
	var saved_mask: int = player.collision_mask

	if player.has_method("set_fly_mode"):
		player.call("set_fly_mode", false)
	if player.has_method("set_crouch_toggled"):
		player.call("set_crouch_toggled", false)
	player.collision_mask = 1

	GameState.set_security_clearance_level(3)
	elevator.qa_set_floor_immediate(3, 1.0)
	await _wait_physics_frames(tree, 5)

	var srv: KomradServerRoom3D = elevator.get_loaded_upper_floor_node() as KomradServerRoom3D
	if srv == null or not is_instance_valid(srv):
		_record(failures, "PRECHECK", false, "KomradServerRoom3D failed to load on Floor 3")
		return {"passed": false, "failures": failures}

	var fy: float = KomradServerRoom3D.FLOOR_Y
	var zc: float = KomradServerRoom3D.PORTAL_Z_CENTER

	# ------------------------------------------------------------------
	# 1. Walk from Elevator Vestibule straight West into Huge Cathedral Aisle
	# ------------------------------------------------------------------
	player.global_position = Vector3(1.50, fy + 0.02, zc)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 3)
	await tree.process_frame
	await _wait_physics_frames(tree, 2)

	await _walk_player_to_xz(player, tree, Vector2(-13.50, zc), 420)
	var aisle_east_ok: bool = player.global_position.x <= -13.10 and absf(player.global_position.y - fy) < 0.16

	# Walk cleanly around Core plinth via North inner orbital aisle (between Core r=2.36m and Consoles r=5.8m)
	await _walk_player_to_xz(player, tree, Vector2(-14.60, -43.25), 240)
	await _walk_player_to_xz(player, tree, Vector2(-18.60, -43.25), 240)
	await _walk_player_to_xz(player, tree, Vector2(-20.20, zc), 240)
	await _walk_player_to_xz(player, tree, Vector2(-26.80, zc), 340)
	var west_bust_ok: bool = player.global_position.x <= -26.20 and absf(player.global_position.y - fy) < 0.16

	_record(
		failures,
		"1_HUGE_HALL_WALKABILITY",
		aisle_east_ok and west_bust_ok,
		"east_ok=%s west_ok=%s pos=%s" % [str(aisle_east_ok), str(west_bust_ok), str(player.global_position.snapped(Vector3(0.01, 0.01, 0.01)))]
	)

	# ------------------------------------------------------------------
	# 2. Climb NE Staircase, Walk Full N -> W -> S Balcony Loop, Descend SE Staircase
	# ------------------------------------------------------------------
	player.global_position = Vector3(-9.90, fy + 0.02, -50.25)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 3)
	await _walk_player_to_xz(player, tree, Vector2(-2.55, -50.25), 420)
	var on_balcony_y: float = fy + KomradServerRoom3D.BALCONY_Y_OFFSET
	var stair_up_ok: bool = player.global_position.x >= -3.60 and absf(player.global_position.y - on_balcony_y) < 0.30

	# Walk North balcony (-30.40, -51.85), West balcony (-30.40, -28.15), South balcony (-2.50, -28.15), and descend SE stairs!
	await _walk_player_to_xz(player, tree, Vector2(-2.50, -51.85), 140)
	await _walk_player_to_xz(player, tree, Vector2(-30.40, -51.85), 960)
	var balc_nw_ok: bool = player.global_position.x <= -29.60 and absf(player.global_position.y - on_balcony_y) < 0.30
	await _walk_player_to_xz(player, tree, Vector2(-30.40, -28.15), 820)
	var balc_sw_ok: bool = player.global_position.z >= -29.00 and absf(player.global_position.y - on_balcony_y) < 0.30
	await _walk_player_to_xz(player, tree, Vector2(-2.50, -28.15), 960)
	var balc_se_ok: bool = player.global_position.x >= -3.60 and absf(player.global_position.y - on_balcony_y) < 0.30
	await _walk_player_to_xz(player, tree, Vector2(-2.50, -29.75), 140)
	await _walk_player_to_xz(player, tree, Vector2(-9.90, -29.75), 420)
	var stair_down_ok: bool = player.global_position.x <= -9.20 and absf(player.global_position.y - fy) < 0.25

	# Verify solid Jolt guardrail collision mid-flight on NE (Z=-50.25) & SE (Z=-29.75) stairs
	var srv_guards_ok: bool = true
	for sz_rail: float in [-50.25, -29.75]:
		var mid_sx: float = -6.40
		var mid_sy: float = fy + KomradServerRoom3D.BALCONY_Y_OFFSET * 0.5 + 0.02
		for dz_push: float in [-1.20, 1.20]:
			player.global_position = Vector3(mid_sx, mid_sy, sz_rail)
			player.velocity = Vector3.ZERO
			await _wait_physics_frames(tree, 2)
			await _walk_player_to_xz(player, tree, Vector2(mid_sx, sz_rail + dz_push), 70)
			if absf(player.global_position.z - sz_rail) > 0.48:
				srv_guards_ok = false

	_record(
		failures,
		"2_FULL_BALCONY_LOOP_AND_BOTH_STAIRS",
		stair_up_ok and balc_nw_ok and balc_sw_ok and balc_se_ok and stair_down_ok and srv_guards_ok,
		"ne_up=%s nw=%s sw=%s se=%s se_down=%s guards_ok=%s pos=%s" % [
			str(stair_up_ok), str(balc_nw_ok), str(balc_sw_ok), str(balc_se_ok), str(stair_down_ok), str(srv_guards_ok),
			str(player.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		]
	)

	# ------------------------------------------------------------------
	# 3. Solid Analytical Collision Proxies (Core, Bust, West Pilaster, Cryo Chiller)
	# ------------------------------------------------------------------
	player.global_position = Vector3(-12.20, fy + 0.02, zc)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(KomradServerRoom3D.CORE_CENTER.x, zc), 100)
	var core_dist: float = Vector2(player.global_position.x - KomradServerRoom3D.CORE_CENTER.x, player.global_position.z - zc).length()
	var core_solid_ok: bool = core_dist >= 2.40

	# Bump West Cybernetics Bust Pedestal (-29.35, -40.00)
	player.global_position = Vector3(-27.20, fy + 0.02, zc)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-29.35, zc), 80)
	var bust_dist: float = Vector2(player.global_position.x - (-29.35), player.global_position.z - zc).length()
	var bust_solid_ok: bool = bust_dist >= 0.62

	# Bump PilasterW_1 at (-31.41, -43.80)
	player.global_position = Vector3(-29.90, fy + 0.02, -43.80)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-31.41, -43.80), 80)
	var pilaster_solid_ok: bool = player.global_position.x >= -31.15

	_record(
		failures,
		"3_SOLID_PROPS_AND_CORE_COLLIDERS",
		core_solid_ok and bust_solid_ok and pilaster_solid_ok,
		"core_dist=%.2f bust_dist=%.2f pilaster_x=%.2f" % [core_dist, bust_dist, player.global_position.x]
	)

	# ------------------------------------------------------------------
	# 4. Dynamic GameState.facility_mw Brownout Scaling + Zero Trimesh
	# ------------------------------------------------------------------
	var fac_lights: Array = srv.get_facility_lights()
	var saved_fac: float = GameState.facility_mw
	GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, 0.0)
	await _wait_physics_frames(tree, 6)
	var blackout_ok: bool = true
	for l_item: Variant in fac_lights:
		if l_item is Dictionary:
			var lnode: Light3D = (l_item as Dictionary).get("light") as Light3D
			var base_e: float = float((l_item as Dictionary).get("base", 1.0))
			if is_instance_valid(lnode) and base_e > 0.1 and lnode.light_energy > base_e * 0.10:
				blackout_ok = false
				break
	GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, saved_fac)
	await _wait_physics_frames(tree, 6)

	var trimesh_cnt: int = _count_trimesh_shapes(srv)
	var proxy_cnt: int = srv.get_collision_proxy_count()
	var proxy_ok: bool = trimesh_cnt == 0 and proxy_cnt >= 60
	_record(
		failures,
		"4_ZERO_TRIMESH_PROXIES_AND_BROWNOUT",
		proxy_ok and blackout_ok,
		"trimesh=%d proxies=%d blackout_ok=%s" % [trimesh_cnt, proxy_cnt, str(blackout_ok)]
	)

	# Restore clean initial state
	elevator.qa_set_floor_immediate(0, 1.0)
	player.global_transform = saved_xf
	player.velocity = saved_vel
	player.collision_mask = saved_mask

	return {"passed": failures.is_empty(), "failures": failures}


static func _record(failures: Array[String], tag: String, ok: bool, detail: String) -> void:
	if ok:
		print("[QA-SERVER-ROOM-TEST] PASS %s: %s" % [tag, detail])
	else:
		print("[QA-SERVER-ROOM-TEST] FAIL %s: %s" % [tag, detail])
		failures.append("%s: %s" % [tag, detail])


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


static func _count_trimesh_shapes(root: Node) -> int:
	var c: int = 0
	if root is CollisionShape3D:
		var cs: CollisionShape3D = root as CollisionShape3D
		if cs.shape is ConcavePolygonShape3D:
			c += 1
	for ch: Node in root.get_children():
		c += _count_trimesh_shapes(ch)
	return c
