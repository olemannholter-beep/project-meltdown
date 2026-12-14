class_name QALobbyTest
extends Node

## Automated Jolt Physics + Layer-2 Raycast + Pointer-Drag West Door + Prop Collision Walkthrough Suite
## for LobbyFloor13D (Floor 1 Retro-Soviet Security Lobby).

const EYE_HEIGHT_M: float = 1.66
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

	var cam: Camera3D = _find_camera(player)
	if cam == null:
		_record(failures, "PRECHECK", false, "Player camera missing")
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

	elevator.qa_set_floor_immediate(1, 1.0)
	await _wait_physics_frames(tree, 4)

	var lobby: LobbyFloor13D = elevator.get_loaded_upper_floor_node() as LobbyFloor13D
	if lobby == null or not is_instance_valid(lobby):
		_record(failures, "PRECHECK", false, "LobbyFloor13D failed to load on Floor 1")
		return {"passed": false, "failures": failures}

	var fy: float = LobbyFloor13D.FLOOR_Y
	var zc: float = LobbyFloor13D.PORTAL_Z_CENTER

	# ------------------------------------------------------------------
	# 1. Interactive West Door Group, Layer-2 Raycast, Pointer-Drag & Toggle
	# ------------------------------------------------------------------
	var in_group_ok: bool = lobby.is_in_group(&"sector84_3d_interactables")
	lobby.set_west_doors_open_immediate(0.0)
	player.global_position = Vector3(-13.10, fy + 0.02, zc - 0.45)
	player.velocity = Vector3.ZERO
	if player.has_method("orient_toward"):
		player.call("orient_toward", Vector3(-14.70, fy + 1.20, zc - 0.45))
	await _wait_physics_frames(tree, 3)

	var vp: Viewport = lobby.get_viewport()
	var center_px: Vector2 = vp.get_visible_rect().size * 0.5 if vp != null else Vector2(960.0, 540.0)
	var ray_obj: Object = lobby.call("_raycast_west_door", center_px, LobbyFloor13D.WEST_DOOR_INTERACT_RANGE_M)
	var ray_ok: bool = bool(lobby.call("_is_west_door_target", ray_obj))
	var layer2_ok: bool = false
	if ray_obj is CollisionObject3D:
		layer2_ok = ((ray_obj as CollisionObject3D).collision_layer & (1 << 1)) != 0

	lobby.call("_begin_west_door_drag")
	var drag_started_ok: bool = lobby.is_dragging()
	var drag_dir: Vector2 = lobby.call("_compute_west_door_screen_dir") as Vector2
	lobby.call("_update_west_door_drag", drag_dir * 160.0)
	var dragged_frac: float = lobby.get_west_door_open_frac()
	lobby.call("_end_west_door_drag")
	await _wait_physics_frames(tree, 24)
	var drag_settled_ok: bool = (not lobby.is_dragging()) and lobby.get_west_door_open_frac() > 0.50

	# Also verify live _unhandled_input mouse-button + motion + interact event dispatch
	lobby.set_west_doors_open_immediate(0.0)
	await _wait_physics_frames(tree, 2)
	var saved_qa_smoke: bool = GameState.qa_smoke_mode
	var saved_mouse_mode: Input.MouseMode = Input.get_mouse_mode()
	GameState.qa_smoke_mode = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	var mb_down: InputEventMouseButton = InputEventMouseButton.new()
	mb_down.button_index = MOUSE_BUTTON_LEFT
	mb_down.pressed = true
	mb_down.position = center_px
	lobby.call("_unhandled_input", mb_down)
	var ui_drag_start_ok: bool = lobby.is_dragging()
	var mm_drag: InputEventMouseMotion = InputEventMouseMotion.new()
	mm_drag.relative = drag_dir * 140.0
	lobby.call("_unhandled_input", mm_drag)
	var ui_drag_frac: float = lobby.get_west_door_open_frac()
	var mb_up: InputEventMouseButton = InputEventMouseButton.new()
	mb_up.button_index = MOUSE_BUTTON_LEFT
	mb_up.pressed = false
	mb_up.position = center_px
	lobby.call("_unhandled_input", mb_up)
	GameState.qa_smoke_mode = saved_qa_smoke
	Input.set_mouse_mode(saved_mouse_mode)
	await _wait_physics_frames(tree, 18)
	var ui_drag_ok: bool = ui_drag_start_ok and ui_drag_frac > 0.55 and (not lobby.is_dragging())

	lobby.toggle_west_doors()
	await _wait_physics_frames(tree, 56)
	var closed_ok: bool = lobby.get_west_door_open_frac() < 0.04

	lobby.toggle_west_doors()
	await _wait_physics_frames(tree, 56)
	var opened_ok: bool = lobby.get_west_door_open_frac() > 0.85

	# Verify safety interlock prevents closing when player stands in doorway
	player.global_position = Vector3(-14.70, fy + 0.02, zc)
	await _wait_physics_frames(tree, 2)
	lobby.toggle_west_doors()
	await _wait_physics_frames(tree, 12)
	var interlock_ok: bool = lobby.get_west_door_open_frac() > 0.85

	var door_ok: bool = in_group_ok and ray_ok and layer2_ok and drag_started_ok and dragged_frac > 0.65 and drag_settled_ok and ui_drag_ok and closed_ok and opened_ok and interlock_ok
	_record(
		failures,
		"1_WEST_DOOR_POINTER_DRAG_AND_TOGGLE",
		door_ok,
		"grp=%s ray=%s l2=%s drag=%.2f settled=%s ui=%s close=%s open=%s block=%s" % [
			str(in_group_ok), str(ray_ok), str(layer2_ok), dragged_frac,
			str(drag_settled_ok), str(ui_drag_ok), str(closed_ok), str(opened_ok), str(interlock_ok),
		]
	)

	# ------------------------------------------------------------------
	# 2. Walk Through Open West Doors onto Exterior Terrace & Closed-Door Block
	# ------------------------------------------------------------------
	lobby.set_west_doors_open_immediate(LobbyFloor13D.WEST_DOOR_DEFAULT_DEG / LobbyFloor13D.WEST_DOOR_MAX_DEG)
	player.global_position = Vector3(-12.50, fy + 0.02, zc)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 3)

	await _walk_player_to_xz(player, tree, Vector2(-17.80, zc), 120)
	var walked_out_ok: bool = player.global_position.x <= -17.30 and absf(player.global_position.y - fy) < 0.16

	await _walk_player_to_xz(player, tree, Vector2(-12.50, zc), 120)
	var walked_in_ok: bool = player.global_position.x >= -12.90 and absf(player.global_position.y - fy) < 0.16

	lobby.set_west_doors_open_immediate(0.0)
	await _wait_physics_frames(tree, 3)
	await _walk_player_to_xz(player, tree, Vector2(-16.00, zc), 70)
	var closed_block_ok: bool = player.global_position.x >= -14.55

	_record(
		failures,
		"2_WEST_DOOR_WALKTHROUGH_AND_CLOSED_BLOCK",
		walked_out_ok and walked_in_ok and closed_block_ok,
		"out=%s in=%s blocked_x=%.2f" % [str(walked_out_ok), str(walked_in_ok), player.global_position.x]
	)

	# ------------------------------------------------------------------
	# 3. Collision Clearance & Solid Proxies Around New Lobby Props
	# ------------------------------------------------------------------
	# 3a. Walk past & bump LobbyColumnProxy_1 (-5.20, -36.80, r=0.34)
	player.global_position = Vector3(-6.80, fy + 0.02, -36.80)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-5.20, -36.80), 55)
	var col_dist: float = Vector2(player.global_position.x - (-5.20), player.global_position.z - (-36.80)).length()
	var col_solid_ok: bool = col_dist >= 0.62 and col_dist <= 0.85

	# Walk cleanly around column through aisle to (-4.10, -35.70)
	await _walk_player_to_xz(player, tree, Vector2(-5.20, -35.65), 50)
	await _walk_player_to_xz(player, tree, Vector2(-4.10, -35.65), 45)
	var col_aisle_ok: bool = player.global_position.x >= -4.40 and absf(player.global_position.z - (-35.65)) < 0.35

	# 3b. Bump WaitingLoungeArmchair (-5.15, -34.35) & walk aisle in front of it
	await _walk_player_to_xz(player, tree, Vector2(-5.15, -35.40), 45)
	await _walk_player_to_xz(player, tree, Vector2(-5.15, -34.35), 45)
	var chair_dist: float = Vector2(player.global_position.x - (-5.15), player.global_position.z - (-34.35)).length()
	var chair_solid_ok: bool = chair_dist >= 0.55 and player.global_position.z <= -34.80

	# 3c. Bump OrganicMonstera_LoungeSE (-3.75, -34.25, r=0.34)
	await _walk_player_to_xz(player, tree, Vector2(-3.75, -35.30), 55)
	await _walk_player_to_xz(player, tree, Vector2(-3.75, -34.25), 45)
	var plant_dist: float = Vector2(player.global_position.x - (-3.75), player.global_position.z - (-34.25)).length()
	var plant_solid_ok: bool = plant_dist >= 0.60 and player.global_position.z <= -34.75

	# 3d. Walk North Wall Payphone Alcove aisle (-10.85, -45.80) between Security Booth & InfoStand_NW
	player.global_position = Vector3(-9.95, fy + 0.02, -43.90)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-10.85, -45.75), 75)
	var pay_aisle_ok: bool = Vector2(player.global_position.x - (-10.85), player.global_position.z - (-45.75)).length() <= 0.35

	# 3e. Walk past OrganicMonstera_WestN (-13.65, -42.05) toward West entrance
	player.global_position = Vector3(-12.20, fy + 0.02, -42.05)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-13.65, -42.05), 50)
	var wmon_dist: float = Vector2(player.global_position.x - (-13.65), player.global_position.z - (-42.05)).length()
	var wmon_solid_ok: bool = wmon_dist >= 0.60

	var clearance_ok: bool = col_solid_ok and col_aisle_ok and chair_solid_ok and plant_solid_ok and pay_aisle_ok and wmon_solid_ok
	_record(
		failures,
		"3_PROP_COLLISION_AND_AISLE_CLEARANCE",
		clearance_ok,
		"col=%.2f aisle=%s chair=%.2f plant=%.2f pay=%s wmon=%.2f" % [
			col_dist, str(col_aisle_ok), chair_dist, plant_dist, str(pay_aisle_ok), wmon_dist
		]
	)

	# ------------------------------------------------------------------
	# 4. Zero Trimesh & Analytical Proxy Count Check
	# ------------------------------------------------------------------
	var trimesh_cnt: int = _count_trimesh_shapes(lobby)
	var proxy_cnt: int = lobby.get_collision_proxy_count()
	var proxy_ok: bool = trimesh_cnt == 0 and proxy_cnt >= 30
	_record(
		failures,
		"4_ZERO_TRIMESH_AND_PROXIES",
		proxy_ok,
		"trimesh=%d proxies=%d" % [trimesh_cnt, proxy_cnt]
	)

	# Restore clean initial state
	lobby.set_west_doors_open_immediate(0.0)
	elevator.qa_set_floor_immediate(0, 1.0)
	player.global_transform = saved_xf
	player.velocity = saved_vel
	player.collision_mask = saved_mask
	if prev_cam != null and is_instance_valid(prev_cam):
		prev_cam.current = true

	return {"passed": failures.is_empty(), "failures": failures}


static func _record(failures: Array[String], tag: String, ok: bool, detail: String) -> void:
	if ok:
		print("[QA-LOBBY-TEST] PASS %s: %s" % [tag, detail])
	else:
		print("[QA-LOBBY-TEST] FAIL %s: %s" % [tag, detail])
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


static func _count_trimesh_shapes(root: Node) -> int:
	var c: int = 0
	if root is CollisionShape3D:
		var cs: CollisionShape3D = root as CollisionShape3D
		if cs.shape is ConcavePolygonShape3D:
			c += 1
	for ch: Node in root.get_children():
		c += _count_trimesh_shapes(ch)
	return c
