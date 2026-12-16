class_name QAForkliftTest
extends RefCounted

## Automated Jolt Physics End-to-End QA Harness for Phase 3 (SovietForklift3D).
## Tests:
##   1. Zero trimesh collisions & analytical tine clearance vs FuelPalletBox3D pockets
##   2. Entering forklift via TurbineHallPlayerController handoff
##   3. Real physics navigation, alignment & tine insertion into docked flatcar crate (NO fake attach!)
##   4. Lifting 420 kg crate via Generic6DOFJoint3D motors off flatcar onto East apron
##   5. Deliberate reckless high-mast forward-tilt sharp-turn braking spill onto concrete floor
##   6. Recovering/re-scooping dropped floor crate -> delivering to Fresh Fuel Well zone
##   7. Returning OPEN_EMPTY crate (165 kg) onto flatcar bay & dispatching train -> clean exit.


static func run_test(scene: TurbineHallScene) -> bool:
	print("=== [QA-FORKLIFT] Starting Phase 3 Balkancar DV 1792 Jolt Physics QA ===")
	var tree: SceneTree = scene.get_tree()
	var player: TurbineHallPlayerController = scene.operator_player
	var reactor_hall: ReactorHall3D = scene.reactor_hall
	if reactor_hall == null or player == null:
		printerr("[QA-FORKLIFT] FAIL: Missing ReactorHall3D or OperatorPlayer!")
		return false

	var forklift: SovietForklift3D = reactor_hall.get_forklift()
	var r_train: ReactorRailTrain3D = reactor_hall.get_rail_train()
	if forklift == null or r_train == null:
		printerr("[QA-FORKLIFT] FAIL: Missing SovietForklift3D or ReactorRailTrain3D!")
		return false

	await _step_frames(tree, 12)

	# 1. Verify analytical proxies (zero trimesh) & tine clearance vs FuelPalletBox3D pockets
	if _count_trimesh_shapes(forklift) > 0:
		printerr("[QA-FORKLIFT] FAIL: Found trimesh collision shape inside SovietForklift3D!")
		return false
	if forklift.get_proxy_count() < 10:
		printerr("[QA-FORKLIFT] FAIL: Expected >= 10 analytical Jolt proxies, got %d" % forklift.get_proxy_count())
		return false
	if FuelPalletBox3D.FORK_POCKET_WIDTH_Z <= 0.132 or FuelPalletBox3D.FORK_POCKET_HEIGHT_Y <= 0.044:
		printerr("[QA-FORKLIFT] FAIL: Fork tine dimensions exceed FuelPalletBox3D pocket clearance!")
		return false
	print("[QA-FORKLIFT] Step 1 OK: trimesh=0 proxies=%d pocket_clearance=OK" % forklift.get_proxy_count())

	# 2. Dock train immediately & board forklift
	r_train.qa_set_docked_immediate(true)
	await _step_frames(tree, 10)
	var crates: Array[FuelPalletBox3D] = r_train.get_crates()
	if crates.is_empty() or not is_instance_valid(crates[0]):
		printerr("[QA-FORKLIFT] FAIL: Docked train has no crates!")
		return false
	var target_crate: FuelPalletBox3D = crates[0]
	var crate_orig_parent: Node = target_crate.get_parent()
	var bay_world_pos: Vector3 = target_crate.global_position

	forklift.enter_vehicle(player)
	await _step_frames(tree, 4)
	if not forklift.is_driven() or not player.is_in_vehicle():
		printerr("[QA-FORKLIFT] FAIL: enter_vehicle handoff failed!")
		return false
	var fstate0: Dictionary = forklift.qa_get_state()
	if int(fstate0.get("grounded_wheels", 0)) < 4:
		printerr("[QA-FORKLIFT] FAIL: Forklift not grounded on 4 wheels at start (%s)!" % str(fstate0))
		return false
	print("[QA-FORKLIFT] Step 2 OK: Boarded forklift, 4/4 wheels grounded at %s, crate0=%s" % [str(forklift.global_position), str(bay_world_pos)])

	# 2B. Verify seated cockpit raycasts hit LeverLift/LeverTilt/Handbrake/Horn (NOT occluded by EnterCabInteract!) & pointer-drag lifts/tilts mast
	for expected_tag: String in ["lever_lift", "lever_tilt", "handbrake", "horn"]:
		var tgt_w: Vector3 = forklift.qa_get_cockpit_control_world_pos(expected_tag)
		var got_tag: String = forklift.qa_raycast_cockpit_tag(tgt_w)
		if got_tag != expected_tag:
			printerr("[QA-FORKLIFT] FAIL: Cockpit raycast for '%s' returned '%s'!" % [expected_tag, got_tag])
			return false
	var saved_qa_flag: bool = GameState.qa_smoke_mode
	GameState.qa_smoke_mode = false
	forklift.qa_set_inputs(false)
	forklift.qa_set_mast_targets(0.0, 0.0, true)
	for _crank: int in range(60):
		await tree.physics_frame
		if bool(forklift.qa_get_state().get("engine_running", false)):
			break
	forklift.qa_drive_cockpit_drag_input("lever_lift", -90.0)
	await _step_frames(tree, 20)
	var lift_after_drag: float = float(forklift.qa_get_state().get("lift_m", 0.0))
	forklift.qa_drive_cockpit_drag_input("lever_tilt", -85.0)
	await _step_frames(tree, 20)
	var tilt_after_drag: float = float(forklift.qa_get_state().get("tilt_deg", 0.0))
	forklift.qa_drive_cockpit_drag_input("", 0.0)
	GameState.qa_smoke_mode = saved_qa_flag
	if lift_after_drag < 0.08 or tilt_after_drag > -1.0:
		printerr("[QA-FORKLIFT] FAIL: Cockpit pointer-drag levers failed to move mast (lift=%.3f, tilt=%.2f)!" % [lift_after_drag, tilt_after_drag])
		return false
	forklift.qa_set_mast_targets(0.0, 0.0, true)
	await _step_frames(tree, 4)
	print("[QA-FORKLIFT] Step 2B OK: Cockpit raycasts (4/4 unoccluded) & pointer-drag levers verified (lift=%.3fm, tilt=%.2fdeg)!" % [lift_after_drag, tilt_after_drag])

	# 3. Drive from West Charging Bay (-15.7, -106.0) via gentle S-curve through clear rail crossing (-101.0, between TGM4 nose -103.1 & TK6 -97.8)
	if not await _drive_to_point(tree, forklift, Vector3(-13.5, 0.0, -103.8), 0.75, 8.0):
		printerr("[QA-FORKLIFT] FAIL: Could not reach West staging waypoint!")
		return false
	if not await _drive_to_point(tree, forklift, Vector3(-11.2, 0.0, -101.3), 0.75, 8.0):
		printerr("[QA-FORKLIFT] FAIL: Could not align with rail crossing!")
		return false
	if not await _drive_to_point(tree, forklift, Vector3(-5.20, 0.0, -100.8), 0.85, 10.0):
		printerr("[QA-FORKLIFT] FAIL: Could not cross flush rails to East apron!")
		return false
	if not await _drive_to_point(tree, forklift, Vector3(-2.60, 0.0, bay_world_pos.z + 2.20), 0.75, 11.0):
		printerr("[QA-FORKLIFT] FAIL: Could not reach East apron staging position!")
		return false

	# Align facing West (-X) squarely into Crate 0's East fork tunnels at flatcar height (0.935m = clean center of 0.905..1.045 tunnel)
	if not await _align_and_scoop_crate(tree, forklift, target_crate, 0.935, 1.42):
		printerr("[QA-FORKLIFT] FAIL: Could not align/insert tines & lift Crate 0 off flatcar!")
		return false

	var lifted_y: float = target_crate.global_position.y
	if lifted_y < bay_world_pos.y + 0.42:
		printerr("[QA-FORKLIFT] FAIL: Crate 0 lift delta too small (y=%.3f vs bay=%.3f)" % [lifted_y, bay_world_pos.y])
		return false
	if target_crate.get_parent() != crate_orig_parent:
		printerr("[QA-FORKLIFT] FAIL: Crate 0 parent changed (fake attachment detected)!")
		return false
	print("[QA-FORKLIFT] Step 3 OK: Lifted 420 kg Crate 0 via pure Jolt contact to y=%.3fm (bay=%.3fm)" % [lifted_y, bay_world_pos.y])

	# Reverse cleanly onto East concrete apron carrying the real physics crate (keep lift=1.42, tilt=-6.0!)
	if not await _reverse_straight(tree, forklift, 3.6, 0.55, 1.42, -6.0):
		printerr("[QA-FORKLIFT] FAIL: Failed reversing off flatcar!")
		return false
	var carry_dist: float = target_crate.global_position.distance_to(forklift.get_fork_blade_world_center())
	if target_crate.global_position.y < 1.25 or carry_dist > 0.65:
		printerr("[QA-FORKLIFT] FAIL: Crate slipped unexpectedly during controlled reverse (y=%.3f, dist=%.3f)" % [target_crate.global_position.y, carry_dist])
		return false
	print("[QA-FORKLIFT] Step 4 OK: Transported Crate 0 safely onto East apron (y=%.3fm, dist=%.3fm)" % [target_crate.global_position.y, carry_dist])

	# 4. Deliberate Reckless Driving Spill Test (steer into open East apron, elevated mast + forward tilt + sprint + sharp turn + slam brake)
	await _drive_to_point(tree, forklift, Vector3(-2.6, 0.0, -111.5), 1.0, 8.0, true)
	await _drive_hydraulics_to(tree, forklift, 0.95, 10.0, 2.4)
	for _i: int in range(90):
		forklift.qa_set_inputs(true, 1.0, 0.0, 0.0, false, 0.0, 0.25)
		await tree.physics_frame
	for _i: int in range(70):
		forklift.qa_set_inputs(true, 0.0, 0.0, 1.0, true, 0.0, 0.25)
		await tree.physics_frame
	for _i: int in range(45):
		forklift.qa_set_inputs(true, 0.0, 0.70, 0.0, false, 0.0, 0.25)
		await tree.physics_frame
	forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
	for _i: int in range(100):
		await tree.physics_frame

	var crate_center: Vector3 = target_crate.global_transform * Vector3(0.0, 0.36, 0.0)
	var upright_dot: float = target_crate.global_transform.basis.y.dot(Vector3.UP)
	var spill_dist: float = target_crate.global_position.distance_to(forklift.get_fork_blade_world_center())
	if crate_center.y > 0.75 or spill_dist < 0.70:
		printerr("[QA-FORKLIFT] FAIL: Reckless maneuver did not naturally spill crate onto floor (y=%.3f center_y=%.3f up=%.2f dist=%.3f)" % [target_crate.global_position.y, crate_center.y, upright_dot, spill_dist])
		return false
	print("[QA-FORKLIFT] Step 5 OK: Reckless spill verified! (y=%.3fm center_y=%.3fm up=%.2f dist=%.3fm)" % [target_crate.global_position.y, crate_center.y, upright_dot, spill_dist])

	# 5. Re-scoop spilled crate from concrete floor & deliver to Fresh Fuel Well zone
	await _reverse_straight(tree, forklift, 2.8, 0.55, 0.0, 0.0)
	if not await _align_and_scoop_crate(tree, forklift, target_crate, 0.00, 0.44):
		printerr("[QA-FORKLIFT] FAIL: Could not recover & re-scoop spilled floor crate!")
		return false
	print("[QA-FORKLIFT] Step 6 OK: Re-scooped dropped floor crate cleanly (y=%.3fm)" % target_crate.global_position.y)

	# Transport toward Fresh Fuel Well (local (-4.25, 0.0, -64.00) -> world (-4.25, 0.0, -82.00))
	var fresh_well_world: Vector3 = RBMKRefuelState.FRESH_WELL_WORLD
	if not await _drive_to_point(tree, forklift, Vector3(1.85, 0.0, fresh_well_world.z - 4.6), 2.0, 14.0, true):
		printerr("[QA-FORKLIFT] FAIL: Could not transport recovered crate to Fresh Fuel Well zone!")
		return false
	await _drive_hydraulics_to(tree, forklift, 0.00, 2.0, 1.8)
	await _reverse_straight(tree, forklift, 2.4, 0.50, 0.0, 0.0)
	var well_dist: float = Vector2(target_crate.global_position.x - fresh_well_world.x, target_crate.global_position.z - fresh_well_world.z).length()
	if well_dist > 8.5 or target_crate.global_position.y > 0.25:
		printerr("[QA-FORKLIFT] FAIL: Crate not set down cleanly near Fresh Fuel Well (well_dist=%.2f, y=%.2f)" % [well_dist, target_crate.global_position.y])
		return false
	print("[QA-FORKLIFT] Step 7 OK: Delivered crate near Fresh Fuel Well (dist_xz=%.2fm)" % well_dist)

	# 6. Pry lid clear of fork-tunnel lane, extract fuel rod (OPEN_EMPTY 165 kg) & return empty crate onto Flatcar 1 Bay 0
	target_crate.pry_lid_with_crowbar(Vector3(0.0, 0.90, 1.0))
	var extracted_rod: Node3D = target_crate.extract_fresh_fuel_rod(false)
	if is_instance_valid(extracted_rod):
		extracted_rod.free()
	if not await _align_and_scoop_crate(tree, forklift, target_crate, 0.00, 1.38):
		printerr("[QA-FORKLIFT] FAIL: Could not re-scoop empty crate for train return!")
		return false
	if not await _deliver_crate_to_flatcar_bay(tree, forklift, target_crate, bay_world_pos):
		printerr("[QA-FORKLIFT] FAIL: Could not place empty crate back onto flatcar bay!")
		return false

	r_train.dispatch_train()
	await _step_frames(tree, 12)
	if target_crate.box_state != FuelPalletBox3D.BoxState.RETURNED_ON_TRAIN:
		printerr("[QA-FORKLIFT] FAIL: Empty crate was not detected as RETURNED_ON_TRAIN (state=%d, pos=%s vs bay=%s)!" % [target_crate.box_state, str(target_crate.global_position), str(bay_world_pos)])
		return false
	print("[QA-FORKLIFT] Step 8 OK: Empty crate returned onto flatcar bay & locked RETURNED_ON_TRAIN!")

	# 7. Stop & exit forklift cleanly back to first-person player
	forklift.qa_set_inputs(false, 0.0, 0.0, 0.0, true, 0.0, 0.0)
	forklift.linear_velocity = Vector3.ZERO
	forklift.angular_velocity = Vector3.ZERO
	await _step_frames(tree, 4)
	if not forklift.exit_vehicle():
		printerr("[QA-FORKLIFT] FAIL: exit_vehicle() returned false!")
		return false
	if forklift.is_driven() or player.is_in_vehicle() or not player.is_controls_enabled():
		printerr("[QA-FORKLIFT] FAIL: Player state invalid after exit_vehicle()!")
		return false

	# 9. Verify on-foot cab_enter raycast is active again after exit & F2 debug menu actions work cleanly
	await _step_frames(tree, 4)
	var space_exit: PhysicsDirectSpaceState3D = scene.get_world_3d().direct_space_state
	var cab_center: Vector3 = forklift.qa_get_cockpit_control_world_pos("cab_enter")
	var q_cab: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(cab_center + Vector3(0.0, 0.2, -2.0), cab_center, 1 << 1)
	var h_cab: Dictionary = space_exit.intersect_ray(q_cab)
	if h_cab.is_empty():
		printerr("[QA-FORKLIFT] FAIL: EnterCabInteract proxy still disabled after exit_vehicle()!")
		return false
	print("[QA-FORKLIFT] Step 9 OK: On-foot cab_enter proxy re-enabled cleanly after exit!")
	print("=== [QA-FORKLIFT] ALL PASSED ===")
	return true


static func _step_frames(tree: SceneTree, n: int) -> void:
	for _i: int in range(n):
		await tree.physics_frame


static func _count_trimesh_shapes(root: Node) -> int:
	var hits: int = 0
	if root is CollisionShape3D:
		var cs: CollisionShape3D = root as CollisionShape3D
		if cs.shape is ConcavePolygonShape3D:
			hits += 1
	for ch: Node in root.get_children():
		hits += _count_trimesh_shapes(ch)
	return hits


static func _drive_hydraulics_to(tree: SceneTree, forklift: SovietForklift3D, target_lift: float, target_tilt: float, max_sec: float) -> void:
	var steps: int = int(max_sec * 60.0)
	for _i: int in range(steps):
		var st: Dictionary = forklift.qa_get_state()
		var cur_l: float = float(st.get("lift_m", 0.0))
		var cur_t: float = float(st.get("tilt_deg", 0.0))
		var dl: float = target_lift - cur_l
		var dt_ang: float = target_tilt - cur_t
		if absf(dl) < 0.015 and absf(dt_ang) < 0.35:
			break
		var l_cmd: float = clampf(dl * 5.0, -1.0, 1.0)
		var t_cmd: float = clampf(dt_ang * 0.45, -1.0, 1.0)
		forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, l_cmd, t_cmd)
		await tree.physics_frame
	forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)


static func _reverse_straight(tree: SceneTree, forklift: SovietForklift3D, dist_m: float, rev_pwr: float, lift_targ: float, tilt_targ: float) -> bool:
	var start_pos: Vector3 = forklift.global_position
	for _i: int in range(460):
		var cur_d: float = Vector2(forklift.global_position.x - start_pos.x, forklift.global_position.z - start_pos.z).length()
		var st: Dictionary = forklift.qa_get_state()
		var l_cmd: float = clampf((lift_targ - float(st.get("lift_m", 0.0))) * 4.0, -1.0, 1.0)
		var t_err: float = tilt_targ - float(st.get("tilt_deg", 0.0))
		var t_cmd: float = 0.0 if absf(t_err) < 4.5 else clampf(t_err * 0.4, -1.0, 1.0)
		if cur_d >= dist_m:
			forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
			await _step_frames(tree, 12)
			return true
		forklift.qa_set_inputs(true, 0.0, rev_pwr, 0.0, false, l_cmd, t_cmd)
		await tree.physics_frame
	forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
	printerr("[QA-FORKLIFT] _reverse_straight timeout dist=%.2f cur=%s" % [dist_m, str(forklift.global_position)])
	return false


static func _drive_to_point(
	tree: SceneTree,
	forklift: SovietForklift3D,
	target_pos: Vector3,
	tol_m: float,
	timeout_sec: float,
	hold_cradle: bool = false
) -> bool:
	var steps: int = int(timeout_sec * 60.0)
	var backing_out: bool = false
	for _i: int in range(steps):
		var pos: Vector3 = forklift.global_position
		var to_targ: Vector2 = Vector2(target_pos.x - pos.x, target_pos.z - pos.z)
		var dist: float = to_targ.length()
		if dist <= tol_m:
			forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
			for _wait_stop: int in range(30):
				await tree.physics_frame
				if forklift.linear_velocity.length() < 0.25:
					break
			return true

		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var dir2: Vector2 = to_targ / dist
		# Signed angle from fwd2 to dir2 in XZ plane (+Y up: cross = x1*z2 - z1*x2; if >0 turn right (-1), <0 turn left (+1))
		var cross_y: float = fwd2.x * dir2.y - fwd2.y * dir2.x
		var dot_f: float = fwd2.dot(dir2)
		var ang_err: float = atan2(cross_y, dot_f)

		if not backing_out:
			if (dot_f < -0.25 and dist < 6.0) or (dot_f < 0.35 and dist < 1.8):
				backing_out = true
		elif dot_f >= 0.75 and dist >= 1.9:
			backing_out = false

		var steer_cmd: float = clampf(-ang_err * 1.65, -1.0, 1.0)
		var thr_cmd: float = 0.0
		var rev_cmd: float = 0.0
		if backing_out:
			# Three-point reverse turn with hysteresis until target is cleanly ahead outside turning circle
			rev_cmd = 0.55
			steer_cmd = -steer_cmd
		else:
			var speed_scale: float = clampf(dist * 0.24, 0.28, 0.65)
			if absf(ang_err) > 0.50:
				speed_scale = minf(speed_scale, 0.36)
			thr_cmd = speed_scale

		var t_cmd: float = -0.35 if hold_cradle else 0.0
		forklift.qa_set_inputs(true, thr_cmd, rev_cmd, steer_cmd, false, 0.0, t_cmd)
		await tree.physics_frame

	forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
	printerr("[QA-FORKLIFT] _drive_to_point timeout target=%s cur=%s fwd=%s" % [str(target_pos), str(forklift.global_position), str(-forklift.global_transform.basis.z)])
	return false


static func _align_and_scoop_crate(
	tree: SceneTree,
	forklift: SovietForklift3D,
	crate: FuelPalletBox3D,
	pocket_lift_m: float,
	lift_target_m: float
) -> bool:
	# Determine closest East/West side normal of crate (fork tunnels run along crate local X)
	var crate_pos: Vector3 = crate.global_position
	var side_x: Vector3 = crate.global_transform.basis.x
	side_x.y = 0.0
	side_x = side_x.normalized()
	if (forklift.global_position - crate_pos).dot(side_x) < 0.0:
		side_x = -side_x

	# Stage 4.6m perpendicular away from crate center so 2.4m tines never clip flatcar deck while turning
	var stage_dist: float = 4.60
	var stage_pt: Vector3 = crate_pos + side_x * stage_dist
	if not await _drive_to_point(tree, forklift, stage_pt, 0.55, 11.0):
		return false

	# Set mast height & level tilt for clean pocket entry
	await _drive_hydraulics_to(tree, forklift, pocket_lift_m, 0.0, 2.5)

	# K-turn align cleanly perpendicular (-side_x) and laterally centered before sliding tines in
	var aim_dir2: Vector2 = Vector2(-side_x.x, -side_x.z).normalized()
	var perp2: Vector2 = Vector2(-aim_dir2.y, aim_dir2.x)
	for _attempt: int in range(6):
		var cur_pos: Vector3 = forklift.global_position
		var rel: Vector3 = cur_pos - crate.global_position
		var lat_err: float = Vector2(rel.x, rel.z).dot(perp2)
		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var cross_y: float = fwd2.x * aim_dir2.y - fwd2.y * aim_dir2.x
		var ang_err: float = atan2(cross_y, fwd2.dot(aim_dir2))
		if absf(lat_err) <= 0.08 and absf(ang_err) <= 0.06 and fwd2.dot(aim_dir2) > 0.95:
			break
		# Closed-loop K-turn backup along centerline to cancel yaw & lateral offset
		for _bi: int in range(120):
			var cpos_b: Vector3 = forklift.global_position
			var rel_b: Vector3 = cpos_b - crate.global_position
			var d_from_crate: float = Vector2(rel_b.x, rel_b.z).dot(Vector2(side_x.x, side_x.z))
			if d_from_crate >= stage_dist + 2.2:
				break
			var lat_b: float = Vector2(rel_b.x, rel_b.z).dot(perp2)
			var f3_b: Vector3 = -forklift.global_transform.basis.z
			var f2_b: Vector2 = Vector2(f3_b.x, f3_b.z).normalized()
			var ang_b: float = atan2(f2_b.x * aim_dir2.y - f2_b.y * aim_dir2.x, f2_b.dot(aim_dir2))
			var back_steer: float = clampf((ang_b * 2.8) + (lat_b * 0.45), -1.0, 1.0)
			forklift.qa_set_inputs(true, 0.0, 0.48, back_steer, false, 0.0, 0.0)
			await tree.physics_frame
		forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
		await _step_frames(tree, 10)
		# Forward centerline pursuit back to stage_dist - 0.40 (aligns nose along aim_dir2 instead of turning late at target)
		for _fi: int in range(240):
			var cpos_f: Vector3 = forklift.global_position
			var rel_f: Vector3 = cpos_f - crate.global_position
			var d_from_crate_f: float = Vector2(rel_f.x, rel_f.z).dot(Vector2(side_x.x, side_x.z))
			if d_from_crate_f <= 4.25:
				break
			var carrot: Vector3 = crate.global_position + side_x * clampf(d_from_crate_f - 1.65, 2.2, 5.5)
			var to_c2: Vector2 = Vector2(carrot.x - cpos_f.x, carrot.z - cpos_f.z).normalized()
			var f3_f: Vector3 = -forklift.global_transform.basis.z
			var f2_f: Vector2 = Vector2(f3_f.x, f3_f.z).normalized()
			var c_ang: float = atan2(f2_f.x * to_c2.y - f2_f.y * to_c2.x, f2_f.dot(to_c2))
			forklift.qa_set_inputs(true, 0.42, 0.0, clampf(-c_ang * 1.9, -1.0, 1.0), false, 0.0, 0.0)
			await tree.physics_frame
		forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
		await _step_frames(tree, 12)

	# Drive tines smoothly into the physical open fork tunnels until fork blade center reaches crate center
	for _i: int in range(340):
		var cpos: Vector3 = crate.global_position
		var blade: Vector3 = forklift.get_fork_blade_world_center()
		var to_crate: Vector2 = Vector2(cpos.x - blade.x, cpos.z - blade.z)
		var along: float = to_crate.dot(aim_dir2)
		if along <= 0.06:
			forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
			await _step_frames(tree, 10)
			break

		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var desired2: Vector2 = to_crate.normalized()
		var cross_y: float = fwd2.x * desired2.y - fwd2.y * desired2.x
		var ang_err: float = atan2(cross_y, fwd2.dot(desired2))
		var steer_cmd: float = clampf(-ang_err * 1.8, -0.8, 0.8)
		var st: Dictionary = forklift.qa_get_state()
		var l_cmd: float = clampf((pocket_lift_m - float(st.get("lift_m", 0.0))) * 4.0, -1.0, 1.0)
		forklift.qa_set_inputs(true, 0.36, 0.0, steer_cmd, false, l_cmd, 0.0)
		await tree.physics_frame

	forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
	await _step_frames(tree, 6)

	# Lift straight clear of deck/floor first at level tilt so tines stay at full insertion depth, then cradle tilt back (-6 deg)
	await _drive_hydraulics_to(tree, forklift, minf(lift_target_m, pocket_lift_m + 0.28), 0.0, 1.4)
	await _drive_hydraulics_to(tree, forklift, lift_target_m, -6.0, 2.2)
	await _step_frames(tree, 12)
	return crate.global_position.y >= (crate_pos.y + 0.25)


static func _deliver_crate_to_flatcar_bay(
	tree: SceneTree,
	forklift: SovietForklift3D,
	crate: FuelPalletBox3D,
	bay_world_pos: Vector3
) -> bool:
	# Back clear into open East corridor before turning Northbound past Receiving Cradle & TK6 casks
	await _reverse_straight(tree, forklift, 3.4, 0.55, 1.38, -6.0)
	if not await _drive_to_point(tree, forklift, Vector3(4.20, 0.0, -96.50), 1.20, 14.0, true):
		return false
	if not await _drive_to_point(tree, forklift, Vector3(-2.00, 0.0, -106.00), 1.00, 12.0, true):
		return false
	if not await _drive_to_point(tree, forklift, Vector3(-3.80, 0.0, bay_world_pos.z + 3.10), 0.50, 14.0, true):
		return false
	var approach_pt: Vector3 = Vector3(bay_world_pos.x + 4.85, 0.0, bay_world_pos.z)
	if not await _drive_to_point(tree, forklift, approach_pt, 0.40, 11.0, true):
		return false

	# Ensure mast is lifted high enough to clear the 0.88m flatcar deck
	await _drive_hydraulics_to(tree, forklift, 1.32, -5.0, 2.2)

	# K-turn align strictly perpendicular (-X) to bay_world_pos.z before advancing onto flatcar
	var aim_dir2: Vector2 = Vector2(-1.0, 0.0)
	var perp2: Vector2 = Vector2(0.0, -1.0)
	for _ka: int in range(4):
		var c_cur: Vector3 = crate.global_position
		var lat_err: float = Vector2(c_cur.x - bay_world_pos.x, c_cur.z - bay_world_pos.z).dot(perp2)
		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var cross_y: float = fwd2.x * aim_dir2.y - fwd2.y * aim_dir2.x
		var ang_err: float = atan2(cross_y, fwd2.dot(aim_dir2))
		if absf(lat_err) <= 0.12 and absf(ang_err) <= 0.06 and fwd2.dot(aim_dir2) > 0.95:
			break
		var back_steer: float = clampf((ang_err * 2.2) + (lat_err * 0.45), -1.0, 1.0)
		for _bi: int in range(85):
			if forklift.global_position.x >= bay_world_pos.x + 6.6:
				break
			forklift.qa_set_inputs(true, 0.0, 0.48, back_steer, false, 0.0, -0.25)
			await tree.physics_frame
		forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
		await _step_frames(tree, 10)
		if not await _drive_to_point(tree, forklift, Vector3(bay_world_pos.x + 4.45, 0.0, bay_world_pos.z), 0.30, 8.0, true):
			return false

	for _i: int in range(460):
		var cpos: Vector3 = crate.global_position
		var err2: Vector2 = Vector2(bay_world_pos.x - cpos.x, bay_world_pos.z - cpos.z)
		var along: float = err2.dot(aim_dir2)
		if along <= 0.12:
			forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
			await _step_frames(tree, 10)
			break
		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var des2: Vector2 = err2.normalized()
		var cross_y: float = fwd2.x * des2.y - fwd2.y * des2.x
		var ang_err: float = atan2(cross_y, fwd2.dot(des2))
		forklift.qa_set_inputs(true, 0.36, 0.0, clampf(-ang_err * 1.6, -0.8, 0.8), false, 0.0, -0.20)
		await tree.physics_frame

	# Lower crate onto 0.88m deck; at lift=0.895m tine bottom (0.932m) clears SkidBottomRail (0.905m) & below pocket roof (1.045m)
	await _drive_hydraulics_to(tree, forklift, 0.895, 0.0, 2.5)
	await _step_frames(tree, 14)
	await _reverse_straight(tree, forklift, 2.6, 0.45, 0.895, 0.0)
	return true
