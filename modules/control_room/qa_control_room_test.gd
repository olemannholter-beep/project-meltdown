class_name QAControlRoomTest
extends Node

## Automated Jolt Physics + Walkability + Observation Mezzanine Stair Loop + Analytical Collider Suite
## for ControlRoomA3D (Floor 2 Control Room A / BShU-4).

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
	var prev_cam: Camera3D = elevator.get_viewport().get_camera_3d() if elevator.get_viewport() != null else null
	var prev_cam_str: String = ("%s@%.2f" % [prev_cam.name, prev_cam.global_position.y]) if prev_cam != null else "null"
	if player.has_method("activate_as_current_camera"):
		player.call("activate_as_current_camera")

	if player.has_method("set_fly_mode"):
		player.call("set_fly_mode", false)
	if player.has_method("set_crouch_toggled"):
		player.call("set_crouch_toggled", false)
	player.collision_mask = 1

	GameState.set_security_clearance_level(3)
	elevator.qa_set_floor_immediate(2, 1.0)
	await _wait_physics_frames(tree, 5)

	var ctrl: ControlRoomA3D = elevator.get_loaded_upper_floor_node() as ControlRoomA3D
	if ctrl == null or not is_instance_valid(ctrl):
		_record(failures, "PRECHECK", false, "ControlRoomA3D failed to load on Floor 2")
		return {"passed": false, "failures": failures}

	var fy: float = ControlRoomA3D.FLOOR_Y
	var zc: float = ControlRoomA3D.PORTAL_Z_CENTER

	# ------------------------------------------------------------------
	# 1. Walk from Elevator Vestibule -> Armored Archway -> Reserved Bay 01 -> West Mimic Bay 02
	# ------------------------------------------------------------------
	player.global_position = Vector3(1.50, fy + 0.02, zc)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 3)
	await tree.process_frame
	await _wait_physics_frames(tree, 2)

	# Walk straight along central E-W aisle from Vestibule -> Reserved Bay 01 -> West Mimic Bay 02 (aisle & trench unobstructed!)
	await _walk_player_to_xz(player, tree, Vector2(-15.80, zc), 520)
	var bay01_ok: bool = player.global_position.x <= -15.30 and absf(player.global_position.y - fy) < 0.16

	await _walk_player_to_xz(player, tree, Vector2(-27.20, zc), 420)
	var bay02_ok: bool = player.global_position.x <= -26.70 and absf(player.global_position.y - fy) < 0.16

	# Verify Floor 2 Vestibule -> South Stairwell Alcove access opens & passes cleanly into Sector84Stairwell3D
	var stair_access_ok: bool = false
	var stairwell: Sector84Stairwell3D = elevator.get_parent().get_node_or_null("Sector84Stairwell3D") as Sector84Stairwell3D
	if stairwell != null:
		stairwell.set_door_open_immediate(2, 0.92)
		player.global_position = Vector3(1.20, fy + 0.02, -38.10)
		player.velocity = Vector3.ZERO
		await _wait_physics_frames(tree, 3)
		await _walk_player_to_xz(player, tree, Vector2(1.20, -36.38), 120)
		await _walk_player_to_xz(player, tree, Vector2(3.10, -36.38), 140)
		stair_access_ok = player.global_position.x >= 2.75 and absf(player.global_position.y - fy) < 0.20
		stairwell.set_door_open_immediate(2, 0.0)

	_record(
		failures,
		"1_HUGE_HALL_AND_RESERVED_BAYS_WALKABILITY",
		bay01_ok and bay02_ok and stair_access_ok,
		"bay01_ok=%s bay02_ok=%s stair_access_ok=%s pos=%s" % [
			str(bay01_ok),
			str(bay02_ok),
			str(stair_access_ok),
			str(player.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		]
	)

	# ------------------------------------------------------------------
	# 2. Climb NE Staircase, Walk East & South Observation Mezzanine, Descend SW Staircase
	# ------------------------------------------------------------------
	player.global_position = Vector3(-10.30, fy + 0.02, -49.00)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 3)

	await _walk_player_to_xz(player, tree, Vector2(-3.00, -49.00), 480)
	var on_mezz_y: float = fy + ControlRoomA3D.MEZZ_Y_OFFSET
	var stair_up_ok: bool = player.global_position.x >= -3.80 and absf(player.global_position.y - on_mezz_y) < 0.30

	await _walk_player_to_xz(player, tree, Vector2(-2.90, -32.40), 780)
	var mezz_se_ok: bool = player.global_position.z >= -33.20 and absf(player.global_position.y - on_mezz_y) < 0.30
	var mezz_floor_ok: bool = elevator.get_loaded_upper_floor() == 2

	await _walk_player_to_xz(player, tree, Vector2(-25.40, -32.40), 920)
	var mezz_sw_ok: bool = player.global_position.x <= -24.60 and absf(player.global_position.y - on_mezz_y) < 0.30

	await _walk_player_to_xz(player, tree, Vector2(-25.40, -34.15), 180)
	await _walk_player_to_xz(player, tree, Vector2(-19.20, -34.15), 480)
	var stair_down_ok: bool = player.global_position.x >= -20.00 and absf(player.global_position.y - fy) < 0.25

	# Verify solid Jolt guardrail collision mid-flight on NE (Z=-49.00) & SW (Z=-34.15) stairs
	var cr_guards_ok: bool = true
	for g_chk: Array in [
		[Vector3(-6.80, fy + 1.75, -49.00), -49.00],
		[Vector3(-22.20, fy + 1.50, -34.15), -34.15],
	]:
		var g_start: Vector3 = g_chk[0] as Vector3
		var g_zc: float = float(g_chk[1])
		for dz_push: float in [-1.20, 1.20]:
			player.global_position = g_start
			player.velocity = Vector3.ZERO
			await _wait_physics_frames(tree, 2)
			await _walk_player_to_xz(player, tree, Vector2(g_start.x, g_zc + dz_push), 70)
			if absf(player.global_position.z - g_zc) > 0.48:
				cr_guards_ok = false

	_record(
		failures,
		"2_MEZZANINE_LOOP_AND_BOTH_STAIRS",
		stair_up_ok and mezz_se_ok and mezz_floor_ok and mezz_sw_ok and stair_down_ok and cr_guards_ok,
		"ne_up=%s se=%s f2_kept=%s sw=%s sw_down=%s guards_ok=%s pos=%s" % [
			str(stair_up_ok),
			str(mezz_se_ok),
			str(mezz_floor_ok),
			str(mezz_sw_ok),
			str(stair_down_ok),
			str(cr_guards_ok),
			str(player.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		]
	)

	# ------------------------------------------------------------------
	# 3. Solid Analytical Collision Proxies (ConduitStub_WN, Briefing Table, CCTV Bay, West Pilaster)
	# ------------------------------------------------------------------
	player.global_position = Vector3(-17.40, fy + 0.02, -41.35)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-19.20, -41.35), 80)
	var stub_x: float = player.global_position.x
	var stub_solid_ok: bool = stub_x >= -19.00

	player.global_position = Vector3(-14.60, fy + 0.02, -36.50)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-14.60, -34.25), 80)
	var table_z: float = player.global_position.z
	var table_solid_ok: bool = table_z <= -34.70

	player.global_position = Vector3(-17.00, fy + 0.02, -49.20)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-17.00, -51.35), 80)
	var cctv_z: float = player.global_position.z
	var cctv_solid_ok: bool = cctv_z >= -51.10

	player.global_position = Vector3(-28.40, fy + 0.02, -45.90)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-30.26, -45.90), 80)
	var pilaster_x: float = player.global_position.x
	var pilaster_solid_ok: bool = pilaster_x >= -30.05

	_record(
		failures,
		"3_SOLID_PROPS_AND_ARCH_COLLIDERS",
		stub_solid_ok and table_solid_ok and cctv_solid_ok and pilaster_solid_ok,
		"stub_x=%.2f table_z=%.2f cctv_z=%.2f pilaster_x=%.2f" % [
			stub_x,
			table_z,
			cctv_z,
			pilaster_x,
		]
	)

	# ------------------------------------------------------------------
	# 4. Dynamic GameState.facility_mw Brownout Scaling + Zero Trimesh + 8 CCTV Feeds
	# ------------------------------------------------------------------
	var fac_lights: Array = ctrl.get_facility_lights()
	var saved_fac: float = GameState.facility_mw
	GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, 0.0)
	await tree.process_frame
	await tree.process_frame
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

	var saved_cool: float = GameState.cooling_mw
	var saved_def: float = GameState.defense_mw
	GameState.set_rail_mw(Sector84Types.PowerRail.COOLING, 95.0, true)
	await tree.process_frame
	await tree.process_frame
	var klaxon_ok: bool = false
	var k_spots: Array[SpotLight3D] = ctrl.get_klaxon_spots()
	var v_cam: Camera3D = ctrl.get_viewport().get_camera_3d() if ctrl.get_viewport() != null else null
	var cy_str: String = ("%.2f" % v_cam.global_position.y) if v_cam != null else "null"
	var k_dbg: String = "n=%d mw=%.1f red=%s prev=%s cam=%s@%s proc=%s" % [
		k_spots.size(),
		GameState.get_total_mw(),
		str(GameState.is_redline()),
		prev_cam_str,
		v_cam.name if v_cam != null else "null",
		cy_str,
		str(ctrl.is_processing()),
	]
	for ks: SpotLight3D in k_spots:
		if is_instance_valid(ks):
			k_dbg += " v=%s,e=%.1f" % [str(ks.visible), ks.light_energy]
		if is_instance_valid(ks) and ks.visible and ks.light_energy > 10.0:
			klaxon_ok = true
			break
	GameState.set_rail_mw(Sector84Types.PowerRail.COOLING, saved_cool, false)
	GameState.set_rail_mw(Sector84Types.PowerRail.DEFENSE, saved_def, false)
	GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, saved_fac, false)
	await tree.process_frame
	await tree.process_frame

	var no_phantom_occ: bool = elevator.get_node_or_null("FloorOccluderSlabs_2") == null
	var trimesh_cnt: int = _count_trimesh_shapes(ctrl)
	var proxy_cnt: int = ctrl.get_collision_proxy_count()
	var cctv_cnt: int = ctrl.get_cctv_count()
	var proxy_ok: bool = trimesh_cnt == 0 and proxy_cnt >= 35
	var cctv_ok: bool = cctv_cnt == 8
	_record(
		failures,
		"4_ZERO_TRIMESH_BROWNOUT_AND_CCTV",
		proxy_ok and blackout_ok and cctv_ok and klaxon_ok and no_phantom_occ,
		"trimesh=%d proxies=%d blackout_ok=%s klaxon_ok=%s (%s) no_phantom_occ=%s cctv=%d" % [
			trimesh_cnt,
			proxy_cnt,
			str(blackout_ok),
			str(klaxon_ok),
			k_dbg,
			str(no_phantom_occ),
			cctv_cnt,
		]
	)

	elevator.qa_set_floor_immediate(0, 1.0)
	player.global_transform = saved_xf
	player.velocity = saved_vel
	player.collision_mask = saved_mask
	if prev_cam != null and is_instance_valid(prev_cam):
		prev_cam.current = true

	return {"passed": failures.is_empty(), "failures": failures}


static func _record(failures: Array[String], tag: String, ok: bool, detail: String) -> void:
	if ok:
		print("[QA-CONTROL-ROOM-TEST] PASS %s: %s" % [tag, detail])
	else:
		print("[QA-CONTROL-ROOM-TEST] FAIL %s: %s" % [tag, detail])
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
