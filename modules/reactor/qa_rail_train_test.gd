class_name QARailTrainTest
extends Node

## Automated Jolt Physics & Gameplay Contract QA Suite (--qa-rail-train-test)
## for Phase 2 Soviet Cargo Train (TGM4-084 + 2 Flatcars + 4 FuelPalletBox3D Crates).


static func run_all(
	reactor_hall: ReactorHall3D,
	turbine_scene: Node3D,
	tree: SceneTree
) -> Dictionary:
	var failures: Array[String] = []
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

	if reactor_hall == null or not is_instance_valid(reactor_hall):
		_record(failures, "PRECHECK", false, "ReactorHall3D missing")
		return {"passed": false, "failures": failures}

	var train: ReactorRailTrain3D = reactor_hall.get_rail_train()
	if train == null or not is_instance_valid(train):
		_record(failures, "PRECHECK", false, "ReactorRailTrain3D missing")
		return {"passed": false, "failures": failures}

	train.qa_set_docked_immediate(false)
	await _wait_physics_frames(tree, 4)

	# 1. Zero Trimesh & Initial Tunnel State
	var trimesh_cnt: int = _count_trimesh_shapes(train)
	for c_init: FuelPalletBox3D in train.get_crates():
		if is_instance_valid(c_init):
			trimesh_cnt += _count_trimesh_shapes(c_init)
	var init_ok: bool = (
		trimesh_cnt == 0
		and train.state == ReactorRailTrain3D.TrainState.ABSENT_IN_TUNNEL
		and train.get_crates().size() == 4
		and not reactor_hall.is_rail_blast_doors_open()
		and train.get_collision_proxy_count() >= 50
	)
	_record(
		failures,
		"1_INITIAL_TUNNEL_AND_ANALYTICAL_JOLT",
		init_ok,
		"trimesh=%d state=%d crates=%d proxies=%d doors_open=%s" % [
			trimesh_cnt,
			int(train.state),
			train.get_crates().size(),
			train.get_collision_proxy_count(),
			str(reactor_hall.is_rail_blast_doors_open()),
		]
	)

	# 1B. Verify unoccluded world-space raycasts hit every console control cleanly (zero Layer-1 occlusion)
	var space_pre: PhysicsDirectSpaceState3D = turbine_scene.get_world_3d().direct_space_state
	var bodies: Dictionary = reactor_hall.qa_get_rail_dispatch_console_bodies()
	var eye_front: Vector3 = Vector3(-3.80, 0.0, -118.0 + RBMKRefuelState.HALL_Z_SHIFT) + Basis.from_euler(Vector3(0.0, deg_to_rad(65.0), 0.0)) * Vector3(0.0, 1.62, 1.05)
	var eye_phone: Vector3 = Vector3(-3.80, 0.0, -118.0 + RBMKRefuelState.HALL_Z_SHIFT) + Basis.from_euler(Vector3(0.0, deg_to_rad(65.0), 0.0)) * Vector3(-1.75, 1.45, 0.35)
	var controls_ray_ok: bool = true
	var control_hits_detail: Array[String] = []
	for key: String in ["lever", "toggle", "horn", "lamp_knob", "phone"]:
		var col_body: StaticBody3D = bodies.get(key) as StaticBody3D
		if not is_instance_valid(col_body):
			controls_ray_ok = false
			control_hits_detail.append("%s=null" % key)
			continue
		var cs_node: CollisionShape3D = col_body.get_child(0) as CollisionShape3D
		var target_pt: Vector3 = cs_node.global_position if is_instance_valid(cs_node) else col_body.global_position
		var ray_from: Vector3 = eye_phone if key == "phone" else eye_front
		var q_c: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_from + (target_pt - ray_from).normalized() * 4.5, (1 << 0) | (1 << 1))
		var hit_c: Dictionary = space_pre.intersect_ray(q_c)
		var hit_col: Object = hit_c.get("collider")
		var hit_name: String = str(hit_col.get("name")) if hit_col != null else "none"
		var ok_k: bool = hit_col == col_body
		if not ok_k:
			controls_ray_ok = false
		control_hits_detail.append("%s->%s" % [key, hit_name])
	# Functional check for toggle, horn, and rotary lamp switch
	reactor_hall.call("_handle_rail_console_click", "horn")
	reactor_hall.call("_handle_rail_console_click", "lamp_knob")
	var lamp_mode_after: int = int(reactor_hall.get("_rail_lamp_mode"))
	reactor_hall.call("_handle_rail_console_click", "lamp_knob")
	reactor_hall.call("_handle_rail_console_click", "lamp_knob")
	reactor_hall.call("_handle_rail_console_click", "toggle")
	await _wait_physics_frames(tree, 4)
	var toggle_opened: bool = bool(reactor_hall.get("_rail_doors_target_open"))
	reactor_hall.close_rail_blast_doors(true)
	var controls_ok: bool = controls_ray_ok and lamp_mode_after == 2 and toggle_opened
	_record(
		failures,
		"1B_CONSOLE_RAYCAST_AND_CONTROLS",
		controls_ok,
		"rays=[%s] lamp2=%d toggle_opened=%s" % [", ".join(control_hits_detail), lamp_mode_after, str(toggle_opened)]
	)

	# 2. Console Single-Click Reject + Full Spaker Pointer-Drag CALL -> Blast Doors Open -> TGM4-084 + 2 Flatcars Arrive & Dock
	reactor_hall.call("_begin_rail_lever_drag", 400.0)
	reactor_hall.call("_update_rail_lever_drag", 10.0)
	reactor_hall.call("_end_rail_lever_drag")
	var click_rejected_ok: bool = train.state == ReactorRailTrain3D.TrainState.ABSENT_IN_TUNNEL and not reactor_hall.is_rail_blast_doors_open()

	reactor_hall.call("_begin_rail_lever_drag", 400.0)
	reactor_hall.call("_update_rail_lever_drag", 75.0)
	reactor_hall.call("_end_rail_lever_drag")
	var arrived: bool = false
	for _f: int in range(2400):
		await tree.physics_frame
		if train.state == ReactorRailTrain3D.TrainState.DOCKED:
			arrived = true
			break

	await _wait_physics_frames(tree, 8)
	var crates: Array[FuelPalletBox3D] = train.get_crates()
	var crates_live_ok: bool = crates.size() == 4
	for cr: FuelPalletBox3D in crates:
		if not is_instance_valid(cr) or cr.freeze or not is_equal_approx(cr.mass, FuelPalletBox3D.MASS_LOADED_KG):
			crates_live_ok = false
			break

	# Verify East unloading apron clear of bollard/obstacle interference alongside all 4 docked crate bays
	var apron_clear_ok: bool = true
	var space_dock: PhysicsDirectSpaceState3D = turbine_scene.get_world_3d().direct_space_state
	var bay_world_ps: Array[Vector3] = train.qa_get_docked_bay_world_positions()
	for bp: Vector3 in bay_world_ps:
		var q_ap: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			Vector3(-4.5, 0.65, bp.z),
			Vector3(-8.00, 0.65, bp.z),
			1
		)
		if not space_dock.intersect_ray(q_ap).is_empty():
			apron_clear_ok = false

	var arrive_ok: bool = (
		click_rejected_ok
		and arrived
		and reactor_hall.is_rail_blast_doors_open()
		and reactor_hall.get_rail_semaphore_state() == "DOCKED"
		and not train.are_chocks_locked()
		and absf(train.get_lead_z() - ReactorRailTrain3D.DOCKED_LEAD_Z) < 0.15
		and crates_live_ok
		and apron_clear_ok
	)
	_record(
		failures,
		"2_CALL_ARRIVE_AND_DOCK",
		arrive_ok,
		"click_rej=%s arrived=%s doors=%s sem=%s chocks_locked=%s lead_z=%.2f live_crates=%s apron_clear=%s" % [
			str(click_rejected_ok),
			str(arrived),
			str(reactor_hall.is_rail_blast_doors_open()),
			reactor_hall.get_rail_semaphore_state(),
			str(train.are_chocks_locked()),
			train.get_lead_z(),
			str(crates_live_ok),
			str(apron_clear_ok),
		]
	)

	# 3. Compound Analytical Fork-Tunnel Cavities + Crowbar Lid RigidBody3D + OPEN_EMPTY
	var crate0: FuelPalletBox3D = crates[0] if crates.size() > 0 else null
	var fork_tunnels_ok: bool = false
	var crowbar_ok: bool = false
	var extract_ok: bool = false
	if crate0 != null and is_instance_valid(crate0):
		var space: PhysicsDirectSpaceState3D = turbine_scene.get_world_3d().direct_space_state
		var xf: Transform3D = crate0.global_transform
		var rid_ex: Array[RID] = []
		var pocket_hits: int = 0
		for pz: float in FuelPalletBox3D.FORK_POCKET_Z_OFFSETS:
			var p_from: Vector3 = xf * Vector3(0.75, FuelPalletBox3D.FORK_POCKET_CENTER_Y, pz)
			var p_to: Vector3 = xf * Vector3(-0.75, FuelPalletBox3D.FORK_POCKET_CENTER_Y, pz)
			var q_p: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(p_from, p_to, 1, rid_ex)
			var h_p: Dictionary = space.intersect_ray(q_p)
			if not h_p.is_empty() and h_p.get("collider") == crate0:
				pocket_hits += 1

		var runner_hits: int = 0
		for rz: float in [-1.34, 0.0, 1.34]:
			var r_from: Vector3 = xf * Vector3(0.75, FuelPalletBox3D.FORK_POCKET_CENTER_Y, rz)
			var r_to: Vector3 = xf * Vector3(-0.75, FuelPalletBox3D.FORK_POCKET_CENTER_Y, rz)
			var q_r: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(r_from, r_to, 1, rid_ex)
			var h_r: Dictionary = space.intersect_ray(q_r)
			if not h_r.is_empty() and h_r.get("collider") == crate0:
				runner_hits += 1

		var deck_from: Vector3 = xf * Vector3(0.75, 0.185, 0.65)
		var deck_to: Vector3 = xf * Vector3(-0.75, 0.185, 0.65)
		var h_deck: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(deck_from, deck_to, 1, rid_ex))
		var deck_hit_ok: bool = (not h_deck.is_empty()) and h_deck.get("collider") == crate0

		fork_tunnels_ok = (pocket_hits == 0 and runner_hits == 3 and deck_hit_ok)

		# Crowbar lid pry -> live RigidBody3D + mass conservation (420 - 28 = 392 kg)
		var lid_rb: RigidBody3D = crate0.pry_lid_with_crowbar()
		var lid_y0: float = lid_rb.global_position.y if lid_rb != null else 0.0
		await _wait_physics_frames(tree, 18)
		var lid_y1: float = lid_rb.global_position.y if (lid_rb != null and is_instance_valid(lid_rb)) else lid_y0
		crowbar_ok = (
			lid_rb != null
			and lid_rb.get_child_count() >= 2
			and crate0.box_state == FuelPalletBox3D.BoxState.OPEN_FULL
			and is_equal_approx(crate0.mass, FuelPalletBox3D.MASS_LOADED_KG - FuelPalletBox3D.MASS_LID_KG)
			and not is_equal_approx(lid_y0, lid_y1)
		)

		# Extract fresh U-235 rod -> OPEN_EMPTY + 165 kg empty weight
		var rod_node: Node3D = crate0.extract_fresh_fuel_rod(true)
		extract_ok = (
			rod_node != null
			and rod_node is RigidBody3D
			and crate0.box_state == FuelPalletBox3D.BoxState.OPEN_EMPTY
			and is_equal_approx(crate0.mass, FuelPalletBox3D.MASS_EMPTY_KG)
			and not crate0.has_fresh_fuel_rod()
		)
		crate0.cleanup_detached_bodies()

	_record(
		failures,
		"3_FORK_TUNNELS_CROWBAR_AND_EXTRACTION",
		fork_tunnels_ok and crowbar_ok and extract_ok,
		"fork_tunnels_ok=%s crowbar_ok=%s extract_ok=%s" % [str(fork_tunnels_ok), str(crowbar_ok), str(extract_ok)]
	)

	# 4. Empty Box Return Detection -> DISPATCH -> Tunnel Park & Doors Re-Closed
	if crate0 != null and is_instance_valid(crate0):
		var bay_poses: Array[Vector3] = train.qa_get_docked_bay_world_positions()
		if bay_poses.size() > 0:
			crate0.global_position = bay_poses[0] + Vector3(0.0, 0.02, 0.0)
			crate0.rotation = Vector3.ZERO
			crate0.linear_velocity = Vector3.ZERO
			crate0.angular_velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 4)

	reactor_hall.call("_begin_rail_lever_drag", 400.0)
	reactor_hall.call("_update_rail_lever_drag", -75.0)
	reactor_hall.call("_end_rail_lever_drag")
	var departed: bool = false
	for _f2: int in range(2400):
		await tree.physics_frame
		if train.state == ReactorRailTrain3D.TrainState.ABSENT_IN_TUNNEL:
			departed = true
			break

	var returned_ok: bool = (
		departed
		and crate0 != null
		and crate0.box_state == FuelPalletBox3D.BoxState.RETURNED_ON_TRAIN
		and train.are_chocks_locked()
		and not reactor_hall.is_rail_blast_doors_open()
		and reactor_hall.get_rail_semaphore_state() == "TUNNEL"
	)
	_record(
		failures,
		"4_EMPTY_RETURN_AND_TUNNEL_DISPATCH",
		returned_ok,
		"departed=%s box_state=%d chocks=%s doors_open=%s sem=%s" % [
			str(departed),
			int(crate0.box_state) if crate0 != null else -1,
			str(train.are_chocks_locked()),
			str(reactor_hall.is_rail_blast_doors_open()),
			reactor_hall.get_rail_semaphore_state(),
		]
	)

	train.qa_set_docked_immediate(false)
	return {"passed": failures.is_empty(), "failures": failures}


static func _record(failures: Array[String], tag: String, ok: bool, detail: String) -> void:
	if ok:
		print("[QA-RAIL-TRAIN-TEST] PASS %s: %s" % [tag, detail])
	else:
		print("[QA-RAIL-TRAIN-TEST] FAIL %s: %s" % [tag, detail])
		failures.append("%s: %s" % [tag, detail])


static func _wait_physics_frames(tree: SceneTree, count: int) -> void:
	for _i: int in range(count):
		await tree.physics_frame


static func _count_trimesh_shapes(root: Node) -> int:
	var c: int = 0
	if root is CollisionShape3D:
		var cs: CollisionShape3D = root as CollisionShape3D
		if cs.shape is ConcavePolygonShape3D:
			c += 1
	for ch: Node in root.get_children():
		c += _count_trimesh_shapes(ch)
	return c
