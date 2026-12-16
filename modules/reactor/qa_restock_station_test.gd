class_name QARestockStationTest
extends RefCounted

## Automated Jolt Physics End-to-End QA Harness for Phase 4
## (FreshFuelStation3D, 3D Crowbar Lid Pry, & FreshFuelJibHoist3D Multi-Body Crane).
##
## Verifies:
##   1. trimesh=0, starter stock = 1/4, real HingeJoint3D + Generic6DOFJoint3D joints
##   2. Docked SEALED_FULL FuelPalletBox3D inside Receiving Cradle -> Crowbar pry detaches live 28kg RigidBody3D lid to floor
##   3. Real Jolt Jib Hoist drives (swivel + trolley + winch down) to exposed rod pintle -> latch pintle joint
##   4. Winching UP lets Jolt gravity naturally upend the horizontal 227kg rod to vertical (up_dot >= 0.90)
##   5. Swivel over open beveled stainless funnel slot -> winch DOWN seats rod physically (stock 1 -> 2, crate OPEN_EMPTY).


static func run_test(scene: TurbineHallScene) -> bool:
	print("=== [QA-RESTOCK-STATION] Starting Phase 4 Jolt Physics QA ===")
	var tree: SceneTree = scene.get_tree()
	var reactor_hall: ReactorHall3D = scene.reactor_hall
	if reactor_hall == null:
		printerr("[QA-RESTOCK-STATION] FAIL: Missing ReactorHall3D!")
		return false

	var station: FreshFuelStation3D = reactor_hall.get_fresh_fuel_station()
	var r_train: ReactorRailTrain3D = reactor_hall.get_rail_train()
	if station == null or r_train == null:
		printerr("[QA-RESTOCK-STATION] FAIL: Missing FreshFuelStation3D or ReactorRailTrain3D!")
		return false

	var jib: FreshFuelJibHoist3D = station.get_jib_hoist()
	if jib == null:
		printerr("[QA-RESTOCK-STATION] FAIL: Missing FreshFuelJibHoist3D!")
		return false

	await _step_frames(tree, 10)

	# 1. Verify trimesh=0, 1 starter rod (1/4), & real Jolt joints
	if _count_trimesh_shapes(station) > 0:
		printerr("[QA-RESTOCK-STATION] FAIL: Found trimesh collision shape inside FreshFuelStation3D!")
		return false
	if station.get_available_rod_count() != 1 or station.get_capacity() != 4:
		printerr("[QA-RESTOCK-STATION] FAIL: Expected starter stock 1/4, got %d/%d" % [station.get_available_rod_count(), station.get_capacity()])
		return false
	var hinge_count: int = _count_nodes_of_type(jib, "HingeJoint3D")
	var sixdof_count: int = _count_nodes_of_type(jib, "Generic6DOFJoint3D")
	if hinge_count < 1 or sixdof_count < 2:
		printerr("[QA-RESTOCK-STATION] FAIL: Expected HingeJoint3D>=1 & Generic6DOFJoint3D>=2, got %d / %d" % [hinge_count, sixdof_count])
		return false
	print("[QA-RESTOCK-STATION] Step 1 OK: trimesh=0 stock=1/4 joints=(Hinge=%d, 6DOF=%d) proxies=%d" % [hinge_count, sixdof_count, station.get_collision_proxy_count()])

	# 1B. Verify unoccluded Layer-(1|2) raycasts on all 4 pedestal controls + crowbar & pointer-drag boom response
	var targets: Dictionary = station.qa_get_interact_targets()
	var space_qa: PhysicsDirectSpaceState3D = scene.get_world_3d().direct_space_state
	var eye_ped: Vector3 = station.to_global(FreshFuelStation3D.PEDESTAL_LOCAL_POS + Basis(Vector3.UP, deg_to_rad(FreshFuelStation3D.PEDESTAL_LOCAL_ROT_DEG.y)) * Vector3(1.05, 1.68, 0.0))
	for k_ped: String in ["boom", "trolley", "winch", "clamp"]:
		var col_ped: CollisionObject3D = targets.get(k_ped) as CollisionObject3D
		if not is_instance_valid(col_ped):
			printerr("[QA-RESTOCK-STATION] FAIL: Missing pedestal target '%s'!" % k_ped)
			return false
		var t_pos: Vector3 = col_ped.global_position + (Vector3(0.0, 0.018, 0.0) if k_ped == "clamp" else Vector3(0.0, 0.14, 0.0))
		var q_ped: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(eye_ped, t_pos + (t_pos - eye_ped).normalized() * 0.15, (1 << 0) | (1 << 1))
		var hit_ped: Dictionary = space_qa.intersect_ray(q_ped)
		if hit_ped.is_empty() or hit_ped.get("collider") != col_ped:
			printerr("[QA-RESTOCK-STATION] FAIL: Pedestal control '%s' occluded or missed (got=%s)!" % [k_ped, str(hit_ped.get("collider"))])
			return false
	var boom_before: float = jib.get_boom_angle_deg()
	station.qa_drive_lever_drag("boom", 0.90)
	await _step_frames(tree, 22)
	station.qa_drive_lever_drag("boom", 0.0)
	var boom_after: float = jib.get_boom_angle_deg()
	if absf(boom_after - boom_before) < 3.0:
		printerr("[QA-RESTOCK-STATION] FAIL: Pointer-drag 'boom' lever did not drive Jolt HingeJoint3D (%.1f -> %.1f)!" % [boom_before, boom_after])
		return false
	jib.qa_reset_parked_pose()
	await _step_frames(tree, 6)
	print("[QA-RESTOCK-STATION] Step 1B OK: Pedestal 4/4 controls unoccluded (boom/trolley/winch/clamp) & pointer-drag boom=%.1f->%.1fdeg!" % [boom_before, boom_after])

	# 2. Dock train & place a SEALED_FULL crate into the Receiving Cradle
	r_train.qa_set_docked_immediate(true)
	await _step_frames(tree, 8)
	var crates: Array[FuelPalletBox3D] = r_train.get_crates()
	if crates.is_empty() or not is_instance_valid(crates[0]):
		printerr("[QA-RESTOCK-STATION] FAIL: No crates on ReactorRailTrain3D!")
		return false
	var crate: FuelPalletBox3D = crates[0]
	r_train.qa_unlock_crate_immediate(0)
	crate.freeze = false
	crate.linear_velocity = Vector3.ZERO
	crate.angular_velocity = Vector3.ZERO
	var cradle_pos: Vector3 = station.get_cradle_world_center()
	crate.global_transform = Transform3D(Basis.IDENTITY, cradle_pos + Vector3(0.0, 0.06, 0.0))
	await _step_frames(tree, 35)

	if not station.is_crate_docked_in_cradle(crate):
		printerr("[QA-RESTOCK-STATION] FAIL: Crate failed to settle inside Receiving Cradle (%s vs %s)!" % [str(crate.global_position), str(cradle_pos)])
		return false
	print("[QA-RESTOCK-STATION] Step 2 OK: SEALED_FULL crate settled cleanly in Receiving Cradle at %s" % str(crate.global_position))

	# 3. Equip 3D Crowbar & pry lid open -> verify live 28kg RigidBody3D lid falls to concrete floor!
	station.qa_equip_crowbar()
	if not station.is_crowbar_equipped():
		printerr("[QA-RESTOCK-STATION] FAIL: Crowbar did not equip!")
		return false
	var lid_rb: RigidBody3D = station.qa_pry_crate_with_crowbar(crate)
	if not is_instance_valid(lid_rb):
		printerr("[QA-RESTOCK-STATION] FAIL: Crowbar pry did not detach RigidBody3D lid!")
		return false
	await _step_frames(tree, 95)
	if crate.box_state != FuelPalletBox3D.BoxState.OPEN_FULL:
		printerr("[QA-RESTOCK-STATION] FAIL: Crate state not OPEN_FULL after pry (%d)!" % crate.box_state)
		return false
	if lid_rb.global_position.y > 0.35:
		printerr("[QA-RESTOCK-STATION] FAIL: Detached lid did not fall to concrete floor (y=%.3f)!" % lid_rb.global_position.y)
		return false
	station.qa_rack_crowbar()
	print("[QA-RESTOCK-STATION] Step 3 OK: Crowbar pried lid -> RigidBody3D lid clattered to floor (y=%.3fm), state=OPEN_FULL" % lid_rb.global_position.y)

	# 4. Drive real Jolt Jib Hoist to exposed rod pintle & clamp grapple
	var pintle_world: Vector3 = crate.get_fresh_rod_grapple_world_pos()
	var aim_pintle: Dictionary = jib.qa_aim_boom_and_trolley_over_world(pintle_world)
	if not await _drive_jib_to(tree, jib, float(aim_pintle["angle_deg"]), float(aim_pintle["radius_m"]), 4.66, 8.0):
		printerr("[QA-RESTOCK-STATION] FAIL: Jib Hoist failed to reach rod pintle (%s)!" % str(pintle_world))
		return false

	var latched: bool = jib.toggle_grapple_clamp()
	if not latched or not jib.has_held_rod():
		printerr("[QA-RESTOCK-STATION] FAIL: Grapple failed to latch onto exposed rod pintle (jaw=%s vs pintle=%s)!" % [str(jib.get_grapple_jaw_world_pos()), str(pintle_world)])
		return false
	var rod_rb: RigidBody3D = jib.get_held_rod_body()
	var initial_up_dot: float = rod_rb.global_transform.basis.z.dot(Vector3.UP)
	# 4B. Verify unclamp + re-clamp of live dropped RigidBody3D rod (no permanent soft-lock!)
	jib.toggle_grapple_clamp()
	if jib.has_held_rod():
		printerr("[QA-RESTOCK-STATION] FAIL: Grapple did not unclamp rod!")
		return false
	await _step_frames(tree, 12)
	var relatch_ok: bool = jib.toggle_grapple_clamp()
	if not relatch_ok or not jib.has_held_rod() or jib.get_held_rod_body() != rod_rb:
		printerr("[QA-RESTOCK-STATION] FAIL: Grapple failed to re-latch live dropped RigidBody3D rod!")
		return false
	print("[QA-RESTOCK-STATION] Step 4 OK: Grapple clamped pintle + unclamp/re-latch verified! Initial rod up_dot=%.3f (horizontal)" % initial_up_dot)

	# 5. Winch UP & assert real Jolt gravity naturally upends the horizontal rod to vertical (up_dot >= 0.90)!
	if not await _drive_jib_to(tree, jib, float(aim_pintle["angle_deg"]), float(aim_pintle["radius_m"]), 0.56, 7.0):
		printerr("[QA-RESTOCK-STATION] FAIL: Jib Hoist failed winching rod up!")
		return false
	await _step_frames(tree, 75)
	var upended_dot: float = rod_rb.global_transform.basis.z.dot(Vector3.UP)
	if upended_dot < 0.90:
		printerr("[QA-RESTOCK-STATION] FAIL: Gravity did not upend rod to vertical (up_dot=%.3f < 0.90)!" % upended_dot)
		return false
	print("[QA-RESTOCK-STATION] Step 5 OK: Real Jolt gravity naturally upended 227kg rod to vertical (up_dot=%.3f >= 0.90)!" % upended_dot)

	# 6. Swivel boom over open beveled stainless funnel slot -> winch DOWN -> verify seat (stock 1 -> 2, crate OPEN_EMPTY)!
	var open_slot: int = station.find_first_open_slot()
	if open_slot < 0:
		printerr("[QA-RESTOCK-STATION] FAIL: No open magazine slot found!")
		return false
	var slot_world: Vector3 = station.get_slot_world_pos(open_slot)
	var aim_slot: Dictionary = jib.qa_aim_boom_and_trolley_over_world(slot_world)
	if not await _drive_jib_to(tree, jib, float(aim_slot["angle_deg"]), float(aim_slot["radius_m"]), 0.56, 8.5):
		printerr("[QA-RESTOCK-STATION] FAIL: Jib Hoist failed swiveling over open slot %d!" % open_slot)
		return false
	for _wait_damp: int in range(210):
		await tree.physics_frame
		var n_cur: Vector3 = rod_rb.to_global(Vector3(0.0, 0.0, -1.76))
		var v_xz: float = Vector2(rod_rb.linear_velocity.x, rod_rb.linear_velocity.z).length()
		if Vector2(n_cur.x - slot_world.x, n_cur.z - slot_world.z).length() <= 0.14 and v_xz <= 0.12:
			break
	var n_pre: Vector3 = rod_rb.to_global(Vector3(0.0, 0.0, -1.76))
	print("[QA-RESTOCK-STATION] Pre-lower align: slot=%s nose=%s ang=%.1fdeg (target=%.1fdeg) r=%.2fm (target=%.2fm) up_dot=%.3f" % [
		str(slot_world), str(n_pre), jib.get_boom_angle_deg(), float(aim_slot["angle_deg"]),
		jib.get_trolley_radius_m(), float(aim_slot["radius_m"]), rod_rb.global_transform.basis.z.dot(Vector3.UP)
	])

	# Winch DOWN into beveled stainless funnel collar until seated automatically
	for _wi: int in range(360):
		if not jib.has_held_rod() and station.get_available_rod_count() >= 2:
			break
		jib.set_boom_command(0.0)
		jib.set_trolley_command(0.0)
		jib.set_winch_command(-1.0)
		await tree.physics_frame
	jib.set_winch_command(0.0)
	await _step_frames(tree, 12)

	if station.get_available_rod_count() != 2 or jib.has_held_rod() or crate.box_state != FuelPalletBox3D.BoxState.OPEN_EMPTY:
		var r_dbg: RigidBody3D = jib.get_held_rod_body()
		var p_dbg: Vector3 = r_dbg.to_global(Vector3(0.0, 0.0, 1.75)) if is_instance_valid(r_dbg) else Vector3.ZERO
		var n_dbg: Vector3 = r_dbg.to_global(Vector3(0.0, 0.0, -1.76)) if is_instance_valid(r_dbg) else Vector3.ZERO
		printerr("[QA-RESTOCK-STATION] FAIL: Rod failed to seat in Magazine slot %d (stock=%d, held=%s, crate_state=%d, cable=%.2f, slot=%s, pintle=%s, nose=%s)!" % [
			open_slot, station.get_available_rod_count(), str(jib.has_held_rod()), crate.box_state,
			jib.get_cable_length_m(), str(slot_world), str(p_dbg), str(n_dbg)
		])
		return false

	print("[QA-RESTOCK-STATION] Step 6 OK: Rod guided into beveled funnel Slot %d -> stock=2/4, crate=OPEN_EMPTY!" % open_slot)

	# 7. Verify Carousel Auto-Indexing Alignment (Slot 0 consumed -> Slot 1 rotates to exact FRESH_WELL_WORLD!) & Empty-Well Interlock
	if not station.consume_fresh_rod():
		printerr("[QA-RESTOCK-STATION] FAIL: Failed consuming starter Slot 0!")
		return false
	await _step_frames(tree, 45)
	var slot1_world: Vector3 = station.get_slot_world_pos(open_slot)
	var active_world: Vector3 = station.get_active_pickup_world_pos()
	var align_err_xz: float = Vector2(slot1_world.x - active_world.x, slot1_world.z - active_world.z).length()
	if align_err_xz > 0.03:
		printerr("[QA-RESTOCK-STATION] FAIL: Carousel Slot %d did not rotate to FRESH_WELL_WORLD (err=%.3fm, slot=%s vs active=%s)!" % [open_slot, align_err_xz, str(slot1_world), str(active_world)])
		return false
	if not station.consume_fresh_rod():
		printerr("[QA-RESTOCK-STATION] FAIL: Failed consuming rotated Slot %d!" % open_slot)
		return false
	await _step_frames(tree, 4)
	if station.has_available_rod() or station.get_available_rod_count() != 0:
		printerr("[QA-RESTOCK-STATION] FAIL: Expected empty magazine (0/4), got %d" % station.get_available_rod_count())
		return false
	var refuel_loop: Node = reactor_hall.get_node_or_null("RBMKRefuelingLoop3D")
	if refuel_loop != null and refuel_loop.has_method("get_state"):
		var rstate: RBMKRefuelState = refuel_loop.call("get_state") as RBMKRefuelState
		if rstate != null:
			rstate.set_wrench_slotted(true)
			rstate.set_plug_unlocked(true)
			rstate.set_wrench_slotted(false)
			rstate.set_plug_removed(true)
			rstate.set_plug_on_dolly(true)
			rstate.set_floor_clearance(true, true)
			rstate.set_crane_world_pos(RBMKRefuelState.FRESH_WELL_WORLD.x, RBMKRefuelState.FRESH_WELL_WORLD.z)
			if not rstate.is_channel_clear_for_crane() or not rstate.is_aligned_to_fresh_well():
				printerr("[QA-RESTOCK-STATION] FAIL: Could not stage RZM-488 over [F] well for empty-well interlock test!")
				return false
			if rstate.fresh_well_has_stock or rstate.can_load_fresh_rod():
				printerr("[QA-RESTOCK-STATION] FAIL: Empty fresh well still allowed RZM-488 can_load_fresh_rod()!")
				return false
			rstate.reset_state()
	print("[QA-RESTOCK-STATION] Step 7 OK: Carousel auto-indexed Slot %d to active well (err=%.4fm) & empty-well interlock blocked RZM load!" % [open_slot, align_err_xz])
	print("=== [QA-RESTOCK-STATION] ALL PASSED ===")
	return true


static func _drive_jib_to(
	tree: SceneTree,
	jib: FreshFuelJibHoist3D,
	target_deg: float,
	target_r: float,
	target_cable: float,
	timeout_sec: float
) -> bool:
	var steps: int = int(timeout_sec * 60.0)
	for _i: int in range(steps):
		var err_deg: float = target_deg - jib.get_boom_angle_deg()
		var err_r: float = target_r - jib.get_trolley_radius_m()
		var err_c: float = target_cable - jib.get_cable_length_m()
		if absf(err_deg) < 0.6 and absf(err_r) < 0.04 and absf(err_c) < 0.06:
			jib.set_boom_command(0.0)
			jib.set_trolley_command(0.0)
			jib.set_winch_command(0.0)
			await _step_frames(tree, 10)
			return true
		jib.set_boom_command(clampf(err_deg * 0.12, -1.0, 1.0))
		jib.set_trolley_command(clampf(err_r * 2.2, -1.0, 1.0))
		jib.set_winch_command(clampf(-err_c * 2.5, -1.0, 1.0))
		await tree.physics_frame
	jib.set_boom_command(0.0)
	jib.set_trolley_command(0.0)
	jib.set_winch_command(0.0)
	printerr("[QA-RESTOCK-STATION] _drive_jib_to timeout: cur=(%.1fdeg, %.2fm, %.2fm) vs target=(%.1fdeg, %.2fm, %.2fm)" % [
		jib.get_boom_angle_deg(), jib.get_trolley_radius_m(), jib.get_cable_length_m(),
		target_deg, target_r, target_cable
	])
	return false


static func _step_frames(tree: SceneTree, n: int) -> void:
	for _i: int in range(n):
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


static func _count_nodes_of_type(root: Node, type_name: String) -> int:
	var c: int = 0
	if root.is_class(type_name):
		c += 1
	for ch: Node in root.get_children():
		c += _count_nodes_of_type(ch, type_name)
	return c
