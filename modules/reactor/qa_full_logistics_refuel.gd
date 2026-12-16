class_name QAFullLogisticsRefuel
extends RefCounted

## Phase 6 End-to-End Automated Shift Verification (--qa-full-logistics-refuel).
## Proves all Phases 1-6 work together in ONE continuous live Jolt Physics run:
##   1. CH 24-41 full physical RZM refuel cycle (starter rod 1 -> 0, pool rack 0, SignalBus telemetry)
##   2. Switch booth selector to CH 22-41 -> [1. LOAD FRESH] strictly BLOCKED ("FRESH MAGAZINE EMPTY")
##   3. Pull North Rail Dispatch CALL lever -> blast doors open -> TGM4-084 + 2 flatcars arrive
##   4. Board Balkancar DV 1792 forklift -> scoop 420 kg crate from flatcar -> place in FreshFuelStation cradle -> exit
##   5. Equip 3D Crowbar -> pry lid -> Jib Chain-Hoist upend rod -> seat in carousel slot (stock 0 -> 1, crate OPEN_EMPTY)
##   6. Board forklift -> return empty 165 kg crate to flatcar bay -> exit -> pull DISPATCH lever -> train departs & doors close
##   7. Floor prep & pointer-dragged spaker RZM refuel of CH 22-41 -> drop 2nd spent rod into Cooling Pool rack 1 ->
##      reinstall & relock CH 22-41 plug -> assert completed_channels == 2, stock == 0, pool_rods == 2, trimesh == 0!


class _TelemetrySpy extends RefCounted:
	var stock_events: Array[Vector2i] = []
	var channel_events: Array[Dictionary] = []
	var faults: Array[String] = []

	func on_stock(cnt: int, cap: int) -> void:
		stock_events.append(Vector2i(cnt, cap))

	func on_channel(ch_id: String, comp_cnt: int) -> void:
		channel_events.append({"id": ch_id, "count": comp_cnt})

	func on_fault(reason: String) -> void:
		faults.append(reason)


static func run_test(scene: TurbineHallScene) -> bool:
	print("=== [QA-FULL-LOGISTICS-REFUEL] Starting Phase 6 End-to-End Shift Loop QA ===")
	var tree: SceneTree = scene.get_tree()
	var player: TurbineHallPlayerController = scene.operator_player
	var reactor_hall: ReactorHall3D = scene.reactor_hall
	if reactor_hall == null or player == null:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Missing ReactorHall3D or OperatorPlayer!")
		return false

	var loop: RBMKRefuelingLoop3D = reactor_hall.get_refueling_loop() as RBMKRefuelingLoop3D
	var station: FreshFuelStation3D = reactor_hall.get_fresh_fuel_station()
	var r_train: ReactorRailTrain3D = reactor_hall.get_rail_train()
	var forklift: SovietForklift3D = reactor_hall.get_forklift()
	if loop == null or station == null or r_train == null or forklift == null:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Missing loop/station/train/forklift subsystems!")
		return false

	var state: RBMKRefuelState = loop.get_state()
	var floor_prep: ElenaFloorPrep3D = loop.get_floor_prep()
	var gantry: RZMGantryKinematics3D = loop.get_gantry()
	var booth_console: RZMBoothConsole3D = loop.get_booth_console()
	var spent_fuel_rig: RBMKSpentFuelRig3D = loop.get_spent_fuel_rig()
	var jib: FreshFuelJibHoist3D = station.get_jib_hoist()
	var ch_24_41: ElenaChannelSocket3D = reactor_hall.get_hero_channel("24-41")
	var ch_22_41: ElenaChannelSocket3D = reactor_hall.get_hero_channel("22-41")
	if (
		state == null or floor_prep == null or gantry == null or booth_console == null
		or spent_fuel_rig == null or jib == null or ch_24_41 == null or ch_22_41 == null
	):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Missing refueling sub-components or hero channels!")
		return false

	await _step_frames(tree, 10)

	var trimesh_cnt: int = _count_trimesh_shapes(reactor_hall)
	if trimesh_cnt != 0:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Found %d trimesh shapes in ReactorHall3D!" % trimesh_cnt)
		return false

	var spy: _TelemetrySpy = _TelemetrySpy.new()
	var cb_stock: Callable = Callable(spy, "on_stock")
	var cb_ch: Callable = Callable(spy, "on_channel")
	var cb_fault: Callable = Callable(spy, "on_fault")
	SignalBus.fresh_fuel_stock_changed.connect(cb_stock)
	SignalBus.channel_refueled.connect(cb_ch)
	state.interlock_fault.connect(cb_fault)

	var ok: bool = await _execute_shift_sequence(
		tree, scene, player, reactor_hall, station, r_train, forklift, jib,
		state, floor_prep, gantry, booth_console, spent_fuel_rig, ch_24_41, ch_22_41, spy
	)

	if SignalBus.fresh_fuel_stock_changed.is_connected(cb_stock):
		SignalBus.fresh_fuel_stock_changed.disconnect(cb_stock)
	if SignalBus.channel_refueled.is_connected(cb_ch):
		SignalBus.channel_refueled.disconnect(cb_ch)
	if state.interlock_fault.is_connected(cb_fault):
		state.interlock_fault.disconnect(cb_fault)

	if ok:
		print("=== [QA-FULL-LOGISTICS-REFUEL] ALL PASSED ===")
	return ok


static func _execute_shift_sequence(
	tree: SceneTree,
	scene: TurbineHallScene,
	player: TurbineHallPlayerController,
	reactor_hall: ReactorHall3D,
	station: FreshFuelStation3D,
	r_train: ReactorRailTrain3D,
	forklift: SovietForklift3D,
	jib: FreshFuelJibHoist3D,
	state: RBMKRefuelState,
	floor_prep: ElenaFloorPrep3D,
	gantry: RZMGantryKinematics3D,
	booth_console: RZMBoothConsole3D,
	spent_fuel_rig: RBMKSpentFuelRig3D,
	ch_24_41: ElenaChannelSocket3D,
	ch_22_41: ElenaChannelSocket3D,
	spy: _TelemetrySpy
) -> bool:
	# ------------------------------------------------------------------
	# 1. Start 1/4 Starter Rod -> Complete Full Physical Refuel on CH 24-41
	# ------------------------------------------------------------------
	if station.get_available_rod_count() != 1 or state.fresh_well_stock_count != 1 or GameState.fresh_fuel_stock != 1:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Expected starter stock 1/4 (station=%d state=%d gs=%d)" % [
			station.get_available_rod_count(), state.fresh_well_stock_count, GameState.fresh_fuel_stock
		])
		return false

	if not await _run_floor_prep_open(tree, state, floor_prep, ch_24_41):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Floor prep opening failed on CH 24-41!")
		return false

	# Drive RZM-488 with pointer-dragged bridge/trolley spaker levers, then align & load fresh rod (1 -> 0)
	_test_spaker_nudge(gantry, spent_fuel_rig, booth_console)
	booth_console.qa_align_to_fresh_well()
	booth_console.simulate_button_interaction("load_fresh", true)
	booth_console.simulate_button_interaction("load_fresh", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 85, 0.05)
	if not state.fresh_rod_in_cask or station.get_available_rod_count() != 0 or state.fresh_well_stock_count != 0 or GameState.fresh_fuel_stock != 0:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Fresh load 1->0 failed (in_cask=%s st=%d state=%d gs=%d)" % [
			str(state.fresh_rod_in_cask), station.get_available_rod_count(), state.fresh_well_stock_count, GameState.fresh_fuel_stock
		])
		return false
	if not bool(booth_console.get_stock_lamp_states().get("restock_required", false)):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: RESTOCK REQUIRED lamp did not illuminate at 0/4!")
		return false

	# Align over CH 24-41 & pointer-drag SnoutSeal lever down -> equalize -> extract spent -> insert fresh -> vent/unclamp -> pool drop
	booth_console.qa_align_to_core()
	if not _pointer_drag_snout_and_equalize(gantry, spent_fuel_rig, booth_console, state):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 24-41 snout clamp & 70 BAR equalization failed!")
		return false

	booth_console.simulate_button_interaction("extract_spent", true)
	booth_console.simulate_button_interaction("extract_spent", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 85, 0.05)
	if not state.rod_in_cask:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 24-41 spent rod extraction failed!")
		return false

	booth_console.simulate_button_interaction("insert_fresh", true)
	booth_console.simulate_button_interaction("insert_fresh", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 105, 0.05)
	if not state.fresh_rod_inserted or not bool(ch_24_41.get("_cherenkov_extinguished")):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 24-41 fresh insertion failed!")
		return false

	if not _pointer_drag_snout_unclamp(gantry, spent_fuel_rig, booth_console, state):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 24-41 snout vent & unclamp failed!")
		return false

	booth_console.qa_align_to_pool()
	booth_console.simulate_button_interaction("drop_pool", true)
	booth_console.simulate_button_interaction("drop_pool", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 120, 0.05)
	if not state.rod_submerged or spent_fuel_rig.get_submerged_pool_rod_count() != 1:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 24-41 pool drop failed (sub=%s pool_cnt=%d)" % [
			str(state.rod_submerged), spent_fuel_rig.get_submerged_pool_rod_count()
		])
		return false

	if not await _run_floor_closeup(tree, state, floor_prep, ch_24_41):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 24-41 floor close-up failed!")
		return false

	if state.get_channel_status("24-41") != "REFUELED" or GameState.get_refueled_channel_count() != 1:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 24-41 telemetry mismatch!")
		return false
	print("[QA-FULL-LOGISTICS-REFUEL] Step 1 OK: CH 24-41 REFUELED, stock 1->0, Cooling Pool Rack 0 occupied, telemetry emitted!")

	# ------------------------------------------------------------------
	# 2. Switch to CH 22-41 & Assert Empty Magazine Interlock Blocks [LOAD FRESH]
	# ------------------------------------------------------------------
	if not booth_console.qa_select_channel("22-41") or state.active_channel_id != "22-41":
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Failed switching booth selector to CH 22-41!")
		return false
	if state.stage != RBMKRefuelState.Stage.PLUG_LOCKED:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Expected cycle reset to PLUG_LOCKED on CH 22-41, got %s" % state.get_stage_label_english())
		return false

	spy.faults.clear()
	booth_console.simulate_button_interaction("load_fresh", true)
	booth_console.simulate_button_interaction("load_fresh", false)
	var empty_blocked: bool = false
	for f_msg: String in spy.faults:
		if f_msg.contains("FRESH MAGAZINE EMPTY"):
			empty_blocked = true
			break
	if not empty_blocked or state.fresh_rod_in_cask or state.can_load_fresh_rod():
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Empty magazine interlock did not block [LOAD FRESH] with expected fault (faults=%s)!" % str(spy.faults))
		return false
	booth_console.qa_clear_fault_banner()
	print("[QA-FULL-LOGISTICS-REFUEL] Step 2 OK: CH 22-41 selected, [LOAD FRESH] strictly blocked ('%s')!" % spy.faults[-1])

	# ------------------------------------------------------------------
	# 3. Pull North Rail Dispatch CALL Lever -> Blast Doors Open -> Train Arrives
	# ------------------------------------------------------------------
	r_train.qa_set_docked_immediate(false)
	await _step_frames(tree, 6)
	reactor_hall.call("_begin_rail_lever_drag", 400.0)
	reactor_hall.call("_update_rail_lever_drag", 75.0)
	reactor_hall.call("_end_rail_lever_drag")
	var arrived: bool = false
	for _fi: int in range(2400):
		await tree.physics_frame
		if r_train.state == ReactorRailTrain3D.TrainState.DOCKED:
			arrived = true
			break
	await _step_frames(tree, 8)
	var crates: Array[FuelPalletBox3D] = r_train.get_crates()
	if not arrived or not reactor_hall.is_rail_blast_doors_open() or crates.size() != 4:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Rail cargo train arrival failed!")
		return false
	var crate0: FuelPalletBox3D = crates[0]
	var bay_world_pos: Vector3 = crate0.global_position
	print("[QA-FULL-LOGISTICS-REFUEL] Step 3 OK: TGM4-084 + 2 flatcars docked, 4 live crates ready!")

	# ------------------------------------------------------------------
	# 4. Forklift Scoops 420 kg Crate from Flatcar -> Places in Station Cradle -> Exit
	# ------------------------------------------------------------------
	forklift.enter_vehicle(player)
	await _step_frames(tree, 4)
	if not forklift.is_driven():
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Failed boarding SovietForklift3D!")
		return false

	print("[QA-FULL-LOGISTICS-REFUEL] Step 4A: Driving forklift from %s toward flatcar bay %s..." % [str(forklift.global_position), str(bay_world_pos)])
	if not await _drive_to_point(tree, forklift, Vector3(-13.5, 0.0, -103.8), 0.75, 8.0):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Waypoint 4A-1 (-13.5, -103.8) timed out at %s!" % str(forklift.global_position))
		return false
	if not await _drive_to_point(tree, forklift, Vector3(-11.2, 0.0, -101.3), 0.75, 8.0):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Waypoint 4A-2 (-11.2, -101.3) timed out at %s!" % str(forklift.global_position))
		return false
	if not await _drive_to_point(tree, forklift, Vector3(-5.20, 0.0, -100.8), 0.85, 10.0):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Waypoint 4A-3 (-5.20, -100.8) timed out at %s!" % str(forklift.global_position))
		return false
	if not await _drive_to_point(tree, forklift, Vector3(-2.60, 0.0, bay_world_pos.z + 2.20), 0.75, 11.0):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Waypoint 4A-4 (-2.60, %.2f) timed out at %s!" % [bay_world_pos.z + 2.20, str(forklift.global_position)])
		return false
	print("[QA-FULL-LOGISTICS-REFUEL] Step 4B: Staging complete at %s, scooping Crate 0..." % str(forklift.global_position))
	if not await _align_and_scoop_crate(tree, forklift, crate0, 0.935, 1.42):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Forklift failed scooping Crate 0 off flatcar (crate=%s, forklift=%s)!" % [str(crate0.global_position), str(forklift.global_position)])
		return false
	print("[QA-FULL-LOGISTICS-REFUEL] Step 4C: Scooped Crate 0 (y=%.3fm), reversing..." % crate0.global_position.y)
	if not await _reverse_straight(tree, forklift, 3.6, 0.55, 1.42, -6.0):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Reverse off flatcar failed at %s!" % str(forklift.global_position))
		return false

	var cradle_pos: Vector3 = station.get_cradle_world_center()
	print("[QA-FULL-LOGISTICS-REFUEL] Step 4D: Delivering Crate 0 to cradle %s from %s..." % [str(cradle_pos), str(forklift.global_position)])
	if not await _deliver_crate_to_cradle(tree, forklift, crate0, cradle_pos):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Forklift failed placing Crate 0 in Receiving Cradle (crate=%s, forklift=%s)!" % [str(crate0.global_position), str(forklift.global_position)])
		return false
	if not station.is_crate_docked_in_cradle(crate0):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Crate 0 not docked inside Receiving Cradle (%s vs %s)!" % [str(crate0.global_position), str(cradle_pos)])
		return false

	forklift.qa_set_inputs(false, 0.0, 0.0, 0.0, true, 0.0, 0.0)
	forklift.linear_velocity = Vector3.ZERO
	forklift.angular_velocity = Vector3.ZERO
	await _step_frames(tree, 4)
	if not forklift.exit_vehicle():
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Failed exiting forklift after cradle delivery!")
		return false
	print("[QA-FULL-LOGISTICS-REFUEL] Step 4 OK: Forklift hauled 420 kg Crate 0 into Receiving Cradle & exited cleanly!")

	# ------------------------------------------------------------------
	# 5. 3D Crowbar Lid Pry -> Jib Chain-Hoist Upend -> Seat in Carousel (0 -> 1)
	# ------------------------------------------------------------------
	station.qa_equip_crowbar()
	var lid_rb: RigidBody3D = station.qa_pry_crate_with_crowbar(crate0)
	if not is_instance_valid(lid_rb):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Crowbar pry failed!")
		return false
	await _step_frames(tree, 95)
	station.qa_rack_crowbar()
	print("[QA-FULL-LOGISTICS-REFUEL] Step 5A: Lid landed at %s (crate=%s)" % [str(lid_rb.global_position), str(crate0.global_position)])
	if crate0.box_state != FuelPalletBox3D.BoxState.OPEN_FULL:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Crate 0 state not OPEN_FULL after pry!")
		return false

	var pintle_w: Vector3 = crate0.get_fresh_rod_grapple_world_pos()
	var aim_p: Dictionary = jib.qa_aim_boom_and_trolley_over_world(pintle_w)
	if not await _drive_jib_to(tree, jib, float(aim_p["angle_deg"]), float(aim_p["radius_m"]), 4.66, 8.0):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Jib Hoist failed reaching pintle!")
		return false
	if not jib.toggle_grapple_clamp() or not jib.has_held_rod():
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Jib Grapple failed clamping pintle!")
		return false
	var rod_rb: RigidBody3D = jib.get_held_rod_body()

	if not await _drive_jib_to(tree, jib, float(aim_p["angle_deg"]), float(aim_p["radius_m"]), 0.56, 7.0):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Jib Hoist failed winching rod up!")
		return false
	await _step_frames(tree, 75)
	if rod_rb.global_transform.basis.z.dot(Vector3.UP) < 0.90:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Gravity did not upend rod vertically!")
		return false

	var open_slot: int = station.find_first_open_slot()
	var slot_w: Vector3 = station.get_slot_world_pos(open_slot)
	var aim_s: Dictionary = jib.qa_aim_boom_and_trolley_over_world(slot_w)
	if not await _drive_jib_to(tree, jib, float(aim_s["angle_deg"]), float(aim_s["radius_m"]), 0.56, 8.5):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Jib Hoist failed swiveling over Slot %d!" % open_slot)
		return false
	for _wd: int in range(210):
		await tree.physics_frame
		var n_cur: Vector3 = rod_rb.to_global(Vector3(0.0, 0.0, -1.76))
		if Vector2(n_cur.x - slot_w.x, n_cur.z - slot_w.z).length() <= 0.14 and Vector2(rod_rb.linear_velocity.x, rod_rb.linear_velocity.z).length() <= 0.12:
			break
	for _wi: int in range(360):
		if not jib.has_held_rod() and station.get_available_rod_count() >= 1:
			break
		jib.set_boom_command(0.0)
		jib.set_trolley_command(0.0)
		jib.set_winch_command(-1.0)
		await tree.physics_frame
	jib.set_winch_command(0.0)
	await _step_frames(tree, 16)
	jib.qa_reset_parked_pose()

	if (
		station.get_available_rod_count() != 1
		or state.fresh_well_stock_count != 1
		or not state.fresh_well_has_stock
		or GameState.fresh_fuel_stock != 1
		or crate0.box_state != FuelPalletBox3D.BoxState.OPEN_EMPTY
		or bool(booth_console.get_stock_lamp_states().get("restock_required", true))
	):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Magazine restock 0->1 failed (st=%d state=%d gs=%d crate=%d)" % [
			station.get_available_rod_count(), state.fresh_well_stock_count, GameState.fresh_fuel_stock, crate0.box_state
		])
		return false
	print("[QA-FULL-LOGISTICS-REFUEL] Step 5 OK: Crowbar + Jib Chain-Hoist restocked Slot %d (stock 0->1, RESTOCK REQ cleared)!" % open_slot)

	# ------------------------------------------------------------------
	# 6. Forklift Returns Empty Crate (165 kg) to Flatcar -> DISPATCH Train
	# ------------------------------------------------------------------
	forklift.enter_vehicle(player)
	await _step_frames(tree, 4)
	print("[QA-FULL-LOGISTICS-REFUEL] Step 6A: Boarding forklift at %s to re-scoop OPEN_EMPTY Crate 0 at %s..." % [str(forklift.global_position), str(crate0.global_position)])
	var cradle_pocket_lift: float = 0.030
	if not await _align_and_scoop_crate(tree, forklift, crate0, cradle_pocket_lift, 1.38):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Forklift failed re-scooping OPEN_EMPTY crate from cradle (crate=%s, forklift=%s)!" % [str(crate0.global_position), str(forklift.global_position)])
		return false
	print("[QA-FULL-LOGISTICS-REFUEL] Step 6B: Re-scooped OPEN_EMPTY crate (y=%.3fm), returning to flatcar bay %s..." % [crate0.global_position.y, str(bay_world_pos)])
	if not await _deliver_crate_to_flatcar_bay(tree, forklift, crate0, bay_world_pos):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Forklift failed returning empty crate to flatcar bay (crate=%s, forklift=%s)!" % [str(crate0.global_position), str(forklift.global_position)])
		return false
	forklift.qa_set_inputs(false, 0.0, 0.0, 0.0, true, 0.0, 0.0)
	forklift.linear_velocity = Vector3.ZERO
	forklift.angular_velocity = Vector3.ZERO
	await _step_frames(tree, 4)
	if not forklift.exit_vehicle():
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Failed exiting forklift after returning crate!")
		return false

	reactor_hall.call("_begin_rail_lever_drag", 400.0)
	reactor_hall.call("_update_rail_lever_drag", -75.0)
	reactor_hall.call("_end_rail_lever_drag")
	var departed: bool = false
	for _fd: int in range(2400):
		await tree.physics_frame
		if r_train.state == ReactorRailTrain3D.TrainState.ABSENT_IN_TUNNEL:
			departed = true
			break
	if not departed or reactor_hall.is_rail_blast_doors_open() or crate0.box_state != FuelPalletBox3D.BoxState.RETURNED_ON_TRAIN:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Train dispatch failed (dep=%s doors=%s crate=%d)" % [
			str(departed), str(reactor_hall.is_rail_blast_doors_open()), crate0.box_state
		])
		return false
	print("[QA-FULL-LOGISTICS-REFUEL] Step 6 OK: Empty crate returned onto flatcar, train departed into tunnel & blast doors closed!")

	# ------------------------------------------------------------------
	# 7. Floor Prep + Spaker Lever RZM Refuel of CH 22-41 + Pool Rack 1 + Close-Up
	# ------------------------------------------------------------------
	if not await _run_floor_prep_open(tree, state, floor_prep, ch_22_41):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Floor prep opening failed on CH 22-41!")
		return false

	_test_spaker_nudge(gantry, spent_fuel_rig, booth_console)
	booth_console.qa_align_to_fresh_well()
	booth_console.simulate_button_interaction("load_fresh", true)
	booth_console.simulate_button_interaction("load_fresh", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 85, 0.05)
	if not state.fresh_rod_in_cask or station.get_available_rod_count() != 0 or state.fresh_well_stock_count != 0:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 22-41 fresh load 1->0 failed!")
		return false

	booth_console.qa_align_to_core()
	if not _pointer_drag_snout_and_equalize(gantry, spent_fuel_rig, booth_console, state):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 22-41 snout clamp & 70 BAR equalization failed!")
		return false

	booth_console.simulate_button_interaction("extract_spent", true)
	booth_console.simulate_button_interaction("extract_spent", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 85, 0.05)
	if not state.rod_in_cask:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 22-41 spent rod extraction failed!")
		return false

	booth_console.simulate_button_interaction("insert_fresh", true)
	booth_console.simulate_button_interaction("insert_fresh", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 105, 0.05)
	if not state.fresh_rod_inserted or not bool(ch_22_41.get("_cherenkov_extinguished")) or not bool(ch_24_41.get("_cherenkov_extinguished")):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 22-41 fresh insert or persistent Cherenkov extinguish failed!")
		return false

	if not _pointer_drag_snout_unclamp(gantry, spent_fuel_rig, booth_console, state):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 22-41 snout vent & unclamp failed!")
		return false

	booth_console.qa_align_to_pool()
	booth_console.simulate_button_interaction("drop_pool", true)
	booth_console.simulate_button_interaction("drop_pool", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 120, 0.05)
	var pool_pos_0: Vector3 = spent_fuel_rig.get_submerged_pool_rod_world_pos("24-41")
	var pool_pos_1: Vector3 = spent_fuel_rig.get_submerged_pool_rod_world_pos("22-41")
	if not state.rod_submerged or spent_fuel_rig.get_submerged_pool_rod_count() != 2 or pool_pos_0.distance_to(pool_pos_1) < 0.50:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Multi-rod Cooling Pool check failed (cnt=%d p0=%s p1=%s)" % [
			spent_fuel_rig.get_submerged_pool_rod_count(), str(pool_pos_0), str(pool_pos_1)
		])
		return false

	if not await _run_floor_closeup(tree, state, floor_prep, ch_22_41):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: CH 22-41 floor close-up failed!")
		return false

	print("[QA-FULL-LOGISTICS-REFUEL] Step 7 OK: CH 22-41 REFUELED, 2/2 spent rods glowing in distinct pool bays!")

	# ------------------------------------------------------------------
	# 8. Multi-Channel Floor Interlocks & Remaining Channels (24-39, 20-37) + 4/4 Pool Bays
	# ------------------------------------------------------------------
	var ch_24_39: ElenaChannelSocket3D = reactor_hall.get_hero_channel("24-39")
	var ch_20_37: ElenaChannelSocket3D = reactor_hall.get_hero_channel("20-37")
	if ch_24_39 == null or ch_20_37 == null:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Missing hero channels 24-39 or 20-37!")
		return false

	# 8A. Inactive floor channel click guard & already-refueled channel click guard
	spy.faults.clear()
	floor_prep.try_interact_collider(ch_24_39.get_interact_body(), true)
	var inactive_guard_ok: bool = false
	for f_msg: String in spy.faults:
		if f_msg.contains("SELECT CH 24-39 AT RZM BOOTH FIRST"):
			inactive_guard_ok = true
			break
	if not inactive_guard_ok:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Inactive floor channel guard missing (faults=%s)!" % str(spy.faults))
		return false

	if not booth_console.qa_select_channel("24-41") or state.active_channel_id != "24-41":
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Failed switching booth back to completed CH 24-41!")
		return false
	spy.faults.clear()
	floor_prep.qa_equip_wrench()
	floor_prep.try_interact_collider(ch_24_41.get_interact_body(), true)
	var refueled_guard_ok: bool = false
	for f_msg: String in spy.faults:
		if f_msg.contains("CH 24-41 ALREADY REFUELED"):
			refueled_guard_ok = true
			break
	if not refueled_guard_ok or state.plug_unlocked:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Already-refueled floor click was not blocked cleanly (faults=%s)!" % str(spy.faults))
		return false
	# Re-stow wrench cleanly onto rack before starting CH 24-39
	var rack_body_8: Object = floor_prep.get_interact_targets().get("rack_body")
	if rack_body_8 != null:
		floor_prep.try_interact_collider(rack_body_8, true)
		_complete_wrench_tween(floor_prep)
	booth_console.qa_clear_fault_banner()

	# 8B. Stock 2 more rods into empty carousel slots and cycle CH 24-39 and CH 20-37
	for _add_i: int in range(2):
		var slot_next: int = station.find_first_open_slot()
		if slot_next < 0 or not station.insert_fresh_rod_into_slot(slot_next, null):
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Failed loading magazine slot for remaining channels!")
			return false
	if station.get_available_rod_count() != 2 or state.fresh_well_stock_count != 2 or GameState.fresh_fuel_stock != 2:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Expected 2/4 magazine stock before CH 24-39/20-37!")
		return false

	var rem_channels: Array = [
		{"id": "24-39", "sock": ch_24_39},
		{"id": "20-37", "sock": ch_20_37},
	]
	for entry: Dictionary in rem_channels:
		var cid: String = str(entry["id"])
		var csock: ElenaChannelSocket3D = entry["sock"] as ElenaChannelSocket3D
		if not booth_console.qa_select_channel(cid) or state.active_channel_id != cid:
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Booth selector failed for CH %s!" % cid)
			return false
		if state.stage != RBMKRefuelState.Stage.PLUG_LOCKED:
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Expected PLUG_LOCKED after selecting CH %s, got %s!" % [cid, state.get_stage_label_english()])
			return false
		if state.get_active_channel_world().distance_to(csock.global_position) > 0.05:
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Active channel world mismatch for CH %s (%s vs %s)!" % [
				cid, str(state.get_active_channel_world()), str(csock.global_position)
			])
			return false
		if not await _run_floor_prep_open(tree, state, floor_prep, csock):
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Floor prep opening failed on CH %s!" % cid)
			return false
		booth_console.qa_align_to_fresh_well()
		booth_console.simulate_button_interaction("load_fresh", true)
		booth_console.simulate_button_interaction("load_fresh", false)
		_step_gantry_physics(gantry, spent_fuel_rig, 85, 0.05)
		if not state.fresh_rod_in_cask:
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Fresh load failed on CH %s!" % cid)
			return false
		booth_console.qa_align_to_core()
		if not _pointer_drag_snout_and_equalize(gantry, spent_fuel_rig, booth_console, state):
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Snout clamp & 70 BAR equalization failed on CH %s!" % cid)
			return false
		booth_console.simulate_button_interaction("extract_spent", true)
		booth_console.simulate_button_interaction("extract_spent", false)
		_step_gantry_physics(gantry, spent_fuel_rig, 85, 0.05)
		if not state.rod_in_cask:
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Spent rod extraction failed on CH %s!" % cid)
			return false
		booth_console.simulate_button_interaction("insert_fresh", true)
		booth_console.simulate_button_interaction("insert_fresh", false)
		_step_gantry_physics(gantry, spent_fuel_rig, 105, 0.05)
		if not state.fresh_rod_inserted or not bool(csock.get("_cherenkov_extinguished")):
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Fresh insert or Cherenkov extinguish failed on CH %s!" % cid)
			return false
		if not _pointer_drag_snout_unclamp(gantry, spent_fuel_rig, booth_console, state):
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Snout unclamp failed on CH %s!" % cid)
			return false
		booth_console.qa_align_to_pool()
		booth_console.simulate_button_interaction("drop_pool", true)
		booth_console.simulate_button_interaction("drop_pool", false)
		_step_gantry_physics(gantry, spent_fuel_rig, 120, 0.05)
		if not state.rod_submerged:
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Pool submerge failed on CH %s!" % cid)
			return false
		if not await _run_floor_closeup(tree, state, floor_prep, csock):
			printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Floor close-up failed on CH %s!" % cid)
			return false

	# Post-4-channel selector sanity check
	booth_console.qa_select_channel("22-41")

	var pool_positions: Array[Vector3] = []
	for cid: String in RBMKRefuelState.HERO_CHANNEL_ORDER:
		pool_positions.append(spent_fuel_rig.get_submerged_pool_rod_world_pos(cid))
	var pool_distinct_ok: bool = true
	for i: int in range(pool_positions.size()):
		if pool_positions[i] == Vector3.ZERO:
			pool_distinct_ok = false
		for j: int in range(i + 1, pool_positions.size()):
			if pool_positions[i].distance_to(pool_positions[j]) < 0.35:
				pool_distinct_ok = false

	# Final Phase 6 Assertions
	var final_trimesh: int = _count_trimesh_shapes(reactor_hall)
	if (
		state.stage != RBMKRefuelState.Stage.REFUEL_CYCLE_COMPLETE
		or state.get_completed_channel_count() != 4
		or GameState.get_refueled_channel_count() != 4
		or state.get_channel_status("24-41") != "REFUELED"
		or state.get_channel_status("22-41") != "REFUELED"
		or state.get_channel_status("24-39") != "REFUELED"
		or state.get_channel_status("20-37") != "REFUELED"
		or not bool(ch_24_41.get("_cherenkov_extinguished"))
		or not bool(ch_22_41.get("_cherenkov_extinguished"))
		or not bool(ch_24_39.get("_cherenkov_extinguished"))
		or not bool(ch_20_37.get("_cherenkov_extinguished"))
		or station.get_available_rod_count() != 0
		or state.fresh_well_stock_count != 0
		or GameState.fresh_fuel_stock != 0
		or spent_fuel_rig.get_submerged_pool_rod_count() != 4
		or not pool_distinct_ok
		or spy.channel_events.size() < 4
		or final_trimesh != 0
	):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL: Final assertions mismatch (comp=%d gs_comp=%d stock=%d pool=%d distinct=%s ch_ev=%d trimesh=%d)" % [
			state.get_completed_channel_count(), GameState.get_refueled_channel_count(),
			station.get_available_rod_count(), spent_fuel_rig.get_submerged_pool_rod_count(),
			str(pool_distinct_ok), spy.channel_events.size(), final_trimesh
		])
		return false

	print("[QA-FULL-LOGISTICS-REFUEL] Step 8 OK: All 4 hero channels REFUELED, 4/4 spent rods glowing in distinct pool bays, floor guards verified, stock=0, trimesh=0!")
	return true


# ==============================================================================
# FLOOR PREP, SPAKER LEVER & RZM HELPERS
# ==============================================================================
static func _run_floor_prep_open(
	tree: SceneTree,
	state: RBMKRefuelState,
	floor_prep: ElenaFloorPrep3D,
	channel_sock: ElenaChannelSocket3D
) -> bool:
	var targets: Dictionary = floor_prep.get_interact_targets()
	var wrench_body: Object = targets.get("wrench_body")
	var rack_body: Object = targets.get("rack_body")
	var dolly_body: Object = targets.get("dolly_body")
	var ch_body: StaticBody3D = channel_sock.get_interact_body()
	if wrench_body == null or rack_body == null or dolly_body == null or ch_body == null:
		return false

	floor_prep.qa_equip_wrench()
	if not state.wrench_equipped:
		return false
	if not floor_prep.try_interact_collider(ch_body, true):
		return false
	floor_prep.qa_slot_wrench_and_unlock()
	if not state.plug_unlocked or not state.wrench_slotted:
		return false
	if not floor_prep.try_interact_collider(wrench_body, true) or not state.wrench_equipped:
		return false
	if not floor_prep.try_interact_collider(rack_body, true) or not state.wrench_in_rack:
		return false
	_complete_wrench_tween(floor_prep)

	if not floor_prep.try_interact_collider(ch_body, true) or not state.plug_carried:
		return false
	if not floor_prep.try_interact_collider(dolly_body, true) or not state.plug_on_dolly:
		return false
	floor_prep.qa_set_dolly_world_pos(state.get_active_channel_world() + Vector3(1.52, 0.0, -0.78))
	await _step_frames(tree, 2)
	return state.stage == RBMKRefuelState.Stage.FLOOR_READY and state.is_channel_clear_for_crane()


static func _run_floor_closeup(
	tree: SceneTree,
	state: RBMKRefuelState,
	floor_prep: ElenaFloorPrep3D,
	channel_sock: ElenaChannelSocket3D
) -> bool:
	var targets: Dictionary = floor_prep.get_interact_targets()
	var wrench_body: Object = targets.get("wrench_body")
	var rack_body: Object = targets.get("rack_body")
	var dolly_plug_body: Object = targets.get("dolly_plug_body")
	var ch_body: StaticBody3D = channel_sock.get_interact_body()
	if wrench_body == null or rack_body == null or dolly_plug_body == null or ch_body == null:
		return false

	floor_prep.qa_set_dolly_world_pos(state.get_active_channel_world() + Vector3(0.85, 0.0, -0.35))
	await _step_frames(tree, 2)
	if not floor_prep.try_interact_collider(dolly_plug_body, true) or not state.plug_carried:
		return false
	if not floor_prep.try_interact_collider(ch_body, true) or not state.plug_reinstalled:
		return false
	floor_prep.qa_equip_wrench()
	if not floor_prep.try_interact_collider(ch_body, true):
		return false
	_complete_wrench_tween(floor_prep)
	if not state.plug_relocked:
		return false
	if not floor_prep.try_interact_collider(wrench_body, true) or not state.wrench_equipped:
		return false
	if not floor_prep.try_interact_collider(rack_body, true) or not state.wrench_in_rack:
		return false
	_complete_wrench_tween(floor_prep)
	return state.stage == RBMKRefuelState.Stage.REFUEL_CYCLE_COMPLETE


static func _complete_wrench_tween(floor_prep: ElenaFloorPrep3D) -> void:
	var tw: Tween = floor_prep.get("_wrench_tween") as Tween
	if tw != null and tw.is_valid():
		tw.custom_step(1.2)


static func _test_spaker_nudge(
	gantry: RZMGantryKinematics3D,
	spent_fuel_rig: RBMKSpentFuelRig3D,
	booth_console: RZMBoothConsole3D
) -> void:
	booth_console.qa_begin_lever_drag("bridge")
	booth_console.qa_update_lever_drag(-64.0)
	_step_gantry_physics(gantry, spent_fuel_rig, 10, 0.05)
	booth_console.qa_end_lever_drag()
	booth_console.qa_begin_lever_drag("trolley")
	booth_console.qa_update_lever_drag(-64.0)
	_step_gantry_physics(gantry, spent_fuel_rig, 10, 0.05)
	booth_console.qa_end_lever_drag()
	_step_gantry_physics(gantry, spent_fuel_rig, 10, 0.05)


static func _pointer_drag_snout_and_equalize(
	gantry: RZMGantryKinematics3D,
	spent_fuel_rig: RBMKSpentFuelRig3D,
	booth_console: RZMBoothConsole3D,
	state: RBMKRefuelState
) -> bool:
	booth_console.qa_begin_lever_drag("snout_seal")
	booth_console.qa_update_lever_drag(74.0)
	booth_console.qa_end_lever_drag()
	_step_gantry_physics(gantry, spent_fuel_rig, 72, 0.05)
	return state.snout_seal >= 0.95 and state.pressure_equalized and state.seal_pressure_bar >= 69.5


static func _pointer_drag_snout_unclamp(
	gantry: RZMGantryKinematics3D,
	spent_fuel_rig: RBMKSpentFuelRig3D,
	booth_console: RZMBoothConsole3D,
	state: RBMKRefuelState
) -> bool:
	booth_console.qa_begin_lever_drag("snout_seal")
	booth_console.qa_update_lever_drag(-74.0)
	booth_console.qa_end_lever_drag()
	_step_gantry_physics(gantry, spent_fuel_rig, 56, 0.05)
	return state.snout_seal <= 0.05 and state.seal_pressure_bar <= 1.0


static func _step_gantry_physics(
	gantry: RZMGantryKinematics3D,
	spent_fuel_rig: RBMKSpentFuelRig3D,
	steps: int,
	dt: float
) -> void:
	for _i: int in range(steps):
		gantry._physics_process(dt)
		spent_fuel_rig._process(dt)


# ==============================================================================
# FORKLIFT & JIB HOIST NAVIGATION HELPERS
# ==============================================================================
static func _deliver_crate_to_cradle(
	tree: SceneTree,
	forklift: SovietForklift3D,
	crate: FuelPalletBox3D,
	cradle_pos: Vector3
) -> bool:
	if not await _drive_to_point(tree, forklift, Vector3(5.60, 0.0, -102.00), 1.20, 14.0, true):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL(cradle): Waypoint 1 (5.60, -102.00) timed out at %s!" % str(forklift.global_position))
		return false
	if not await _drive_to_point(tree, forklift, Vector3(6.60, 0.0, cradle_pos.z - 3.20), 1.00, 14.0, true):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL(cradle): Waypoint 2 (6.60, %.2f) timed out at %s!" % [cradle_pos.z - 3.20, str(forklift.global_position)])
		return false
	if not await _drive_to_point(tree, forklift, Vector3(5.20, 0.0, cradle_pos.z), 0.55, 12.0, true):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL(cradle): Waypoint 3 (5.20, %.2f) timed out at %s!" % [cradle_pos.z, str(forklift.global_position)])
		return false
	var approach_pt: Vector3 = Vector3(cradle_pos.x + 4.45, 0.0, cradle_pos.z)
	if not await _drive_to_point(tree, forklift, approach_pt, 0.40, 10.0, true):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL(cradle): Approach %s timed out at %s!" % [str(approach_pt), str(forklift.global_position)])
		return false

	await _drive_hydraulics_to(tree, forklift, 0.24, -4.0, 2.2)

	var aim_dir2: Vector2 = Vector2(-1.0, 0.0)
	var perp2: Vector2 = Vector2(0.0, -1.0)
	for _ka: int in range(6):
		var c_cur: Vector3 = crate.global_position
		var lat_err: float = Vector2(c_cur.x - cradle_pos.x, c_cur.z - cradle_pos.z).dot(perp2)
		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var ang_err: float = atan2(fwd2.x * aim_dir2.y - fwd2.y * aim_dir2.x, fwd2.dot(aim_dir2))
		if absf(lat_err) <= 0.14 and absf(ang_err) <= 0.06 and fwd2.dot(aim_dir2) > 0.96:
			break
		var back_steer: float = clampf((ang_err * 2.4) + (lat_err * 0.55), -1.0, 1.0)
		for _bi: int in range(110):
			if forklift.global_position.x >= cradle_pos.x + 6.8:
				break
			forklift.qa_set_inputs(true, 0.0, 0.48, back_steer, false, 0.0, -0.20)
			await tree.physics_frame
		forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
		await _step_frames(tree, 10)
		for _fi: int in range(220):
			var cpos_f: Vector3 = forklift.global_position
			var dx_f: float = cpos_f.x - cradle_pos.x
			if dx_f <= 4.35:
				break
			var carrot: Vector3 = cradle_pos + Vector3(clampf(dx_f - 1.65, 2.0, 5.2), 0.0, 0.0)
			var to_c2: Vector2 = Vector2(carrot.x - cpos_f.x, carrot.z - cpos_f.z).normalized()
			var f3_f: Vector3 = -forklift.global_transform.basis.z
			var f2_f: Vector2 = Vector2(f3_f.x, f3_f.z).normalized()
			var c_ang: float = atan2(f2_f.x * to_c2.y - f2_f.y * to_c2.x, f2_f.dot(to_c2))
			forklift.qa_set_inputs(true, 0.40, 0.0, clampf(-c_ang * 1.9, -1.0, 1.0), false, 0.0, -0.20)
			await tree.physics_frame
		forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
		await _step_frames(tree, 10)

	for _i: int in range(460):
		var cpos: Vector3 = crate.global_position
		var err2: Vector2 = Vector2(cradle_pos.x - cpos.x, cradle_pos.z - cpos.z)
		var along: float = err2.dot(aim_dir2)
		if along <= 0.32:
			forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
			await _step_frames(tree, 10)
			break
		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var des2: Vector2 = err2.normalized()
		var ang_err: float = atan2(fwd2.x * des2.y - fwd2.y * des2.x, fwd2.dot(des2))
		forklift.qa_set_inputs(true, 0.34, 0.0, clampf(-ang_err * 1.4, -0.35, 0.35), false, 0.0, -0.15)
		await tree.physics_frame

	await _drive_hydraulics_to(tree, forklift, 0.24, 0.0, 1.5)
	await _drive_hydraulics_to(tree, forklift, 0.0, 0.0, 2.2)
	await _step_frames(tree, 20)
	await _reverse_straight(tree, forklift, 4.6, 0.48, 0.0, 0.0)
	await _step_frames(tree, 12)
	return true


static func _drive_hydraulics_to(tree: SceneTree, forklift: SovietForklift3D, target_lift: float, target_tilt: float, max_sec: float) -> void:
	var steps: int = int(max_sec * 60.0)
	for _i: int in range(steps):
		var st: Dictionary = forklift.qa_get_state()
		var dl: float = target_lift - float(st.get("lift_m", 0.0))
		var dt_ang: float = target_tilt - float(st.get("tilt_deg", 0.0))
		if absf(dl) < 0.015 and absf(dt_ang) < 0.35:
			break
		forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, clampf(dl * 5.0, -1.0, 1.0), clampf(dt_ang * 0.45, -1.0, 1.0))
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
			for _ws: int in range(30):
				await tree.physics_frame
				if forklift.linear_velocity.length() < 0.25:
					break
			return true

		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var dir2: Vector2 = to_targ / dist
		var ang_err: float = atan2(fwd2.x * dir2.y - fwd2.y * dir2.x, fwd2.dot(dir2))

		if not backing_out:
			if (fwd2.dot(dir2) < -0.25 and dist < 6.0) or (fwd2.dot(dir2) < 0.35 and dist < 1.8):
				backing_out = true
		elif fwd2.dot(dir2) >= 0.75 and dist >= 1.9:
			backing_out = false

		var steer_cmd: float = clampf(-ang_err * 1.65, -1.0, 1.0)
		var thr_cmd: float = 0.0
		var rev_cmd: float = 0.0
		if backing_out:
			rev_cmd = 0.55
			steer_cmd = -steer_cmd
		else:
			var speed_scale: float = clampf(dist * 0.24, 0.28, 0.65)
			if absf(ang_err) > 0.50:
				speed_scale = minf(speed_scale, 0.36)
			thr_cmd = speed_scale

		forklift.qa_set_inputs(true, thr_cmd, rev_cmd, steer_cmd, false, 0.0, -0.35 if hold_cradle else 0.0)
		await tree.physics_frame

	forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
	return false


static func _align_and_scoop_crate(
	tree: SceneTree,
	forklift: SovietForklift3D,
	crate: FuelPalletBox3D,
	pocket_lift_m: float,
	lift_target_m: float
) -> bool:
	var crate_pos: Vector3 = crate.global_position
	var side_x: Vector3 = crate.global_transform.basis.x
	side_x.y = 0.0
	side_x = side_x.normalized()
	if (forklift.global_position - crate_pos).dot(side_x) < 0.0:
		side_x = -side_x

	var stage_dist: float = 4.60
	if not await _drive_to_point(tree, forklift, crate_pos + side_x * stage_dist, 0.55, 11.0):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL(scoop): stage_pt %s timed out at %s!" % [str(crate_pos + side_x * stage_dist), str(forklift.global_position)])
		return false

	await _drive_hydraulics_to(tree, forklift, pocket_lift_m, 0.0, 2.5)

	var aim_dir2: Vector2 = Vector2(-side_x.x, -side_x.z).normalized()
	var perp2: Vector2 = Vector2(-aim_dir2.y, aim_dir2.x)
	for _attempt: int in range(6):
		var cur_pos: Vector3 = forklift.global_position
		var rel: Vector3 = cur_pos - crate.global_position
		var lat_err: float = Vector2(rel.x, rel.z).dot(perp2)
		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var ang_err: float = atan2(fwd2.x * aim_dir2.y - fwd2.y * aim_dir2.x, fwd2.dot(aim_dir2))
		if absf(lat_err) <= 0.08 and absf(ang_err) <= 0.06 and fwd2.dot(aim_dir2) > 0.95:
			break
		for _bi: int in range(120):
			var rel_b: Vector3 = forklift.global_position - crate.global_position
			var d_from_crate: float = Vector2(rel_b.x, rel_b.z).dot(Vector2(side_x.x, side_x.z))
			if d_from_crate >= stage_dist + 2.2:
				break
			var lat_b: float = Vector2(rel_b.x, rel_b.z).dot(perp2)
			var f3_b: Vector3 = -forklift.global_transform.basis.z
			var f2_b: Vector2 = Vector2(f3_b.x, f3_b.z).normalized()
			var ang_b: float = atan2(f2_b.x * aim_dir2.y - f2_b.y * aim_dir2.x, f2_b.dot(aim_dir2))
			forklift.qa_set_inputs(true, 0.0, 0.48, clampf((ang_b * 2.8) + (lat_b * 0.45), -1.0, 1.0), false, 0.0, 0.0)
			await tree.physics_frame
		forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
		await _step_frames(tree, 10)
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

	for _i: int in range(340):
		var cpos: Vector3 = crate.global_position
		var blade: Vector3 = forklift.get_fork_blade_world_center()
		var to_crate: Vector2 = Vector2(cpos.x - blade.x, cpos.z - blade.z)
		if to_crate.dot(aim_dir2) <= 0.06:
			forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
			await _step_frames(tree, 10)
			break
		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var des2: Vector2 = to_crate.normalized()
		var ang_err: float = atan2(fwd2.x * des2.y - fwd2.y * des2.x, fwd2.dot(des2))
		var st: Dictionary = forklift.qa_get_state()
		var l_cmd: float = clampf((pocket_lift_m - float(st.get("lift_m", 0.0))) * 4.0, -1.0, 1.0)
		forklift.qa_set_inputs(true, 0.36, 0.0, clampf(-ang_err * 1.8, -0.8, 0.8), false, l_cmd, 0.0)
		await tree.physics_frame

	forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
	await _step_frames(tree, 6)
	await _drive_hydraulics_to(tree, forklift, minf(lift_target_m, pocket_lift_m + 0.28), 0.0, 1.4)
	await _drive_hydraulics_to(tree, forklift, lift_target_m, -6.0, 2.2)
	await _step_frames(tree, 12)
	if crate.global_position.y < (crate_pos.y + 0.25):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL(scoop): lift delta too small (end_y=%.3f vs start_y=%.3f, forklift=%s)!" % [crate.global_position.y, crate_pos.y, str(forklift.global_position)])
		return false
	return true


static func _deliver_crate_to_flatcar_bay(
	tree: SceneTree,
	forklift: SovietForklift3D,
	crate: FuelPalletBox3D,
	bay_world_pos: Vector3
) -> bool:
	await _reverse_straight(tree, forklift, 3.4, 0.55, 1.38, -6.0)
	if not await _drive_to_point(tree, forklift, Vector3(4.20, 0.0, -96.50), 1.20, 14.0, true):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL(flatcar): Waypoint 1 (4.20, -96.50) timed out at %s!" % str(forklift.global_position))
		return false
	if not await _drive_to_point(tree, forklift, Vector3(-2.00, 0.0, -106.00), 1.00, 12.0, true):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL(flatcar): Waypoint 2 (-2.00, -106.00) timed out at %s!" % str(forklift.global_position))
		return false
	if not await _drive_to_point(tree, forklift, Vector3(-3.80, 0.0, bay_world_pos.z + 3.10), 0.50, 14.0, true):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL(flatcar): Waypoint 3 (-3.80, %.2f) timed out at %s!" % [bay_world_pos.z + 3.10, str(forklift.global_position)])
		return false
	if not await _drive_to_point(tree, forklift, Vector3(bay_world_pos.x + 4.85, 0.0, bay_world_pos.z), 0.40, 11.0, true):
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAIL(flatcar): Approach (%.2f, %.2f) timed out at %s!" % [bay_world_pos.x + 4.85, bay_world_pos.z, str(forklift.global_position)])
		return false

	await _drive_hydraulics_to(tree, forklift, 1.32, -5.0, 2.2)

	var aim_dir2: Vector2 = Vector2(-1.0, 0.0)
	var perp2: Vector2 = Vector2(0.0, -1.0)
	for _ka: int in range(4):
		var c_cur: Vector3 = crate.global_position
		var lat_err: float = Vector2(c_cur.x - bay_world_pos.x, c_cur.z - bay_world_pos.z).dot(perp2)
		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var ang_err: float = atan2(fwd2.x * aim_dir2.y - fwd2.y * aim_dir2.x, fwd2.dot(aim_dir2))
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
		if err2.dot(aim_dir2) <= 0.12:
			forklift.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 0.0, 0.0)
			await _step_frames(tree, 10)
			break
		var fwd3: Vector3 = -forklift.global_transform.basis.z
		var fwd2: Vector2 = Vector2(fwd3.x, fwd3.z).normalized()
		var des2: Vector2 = err2.normalized()
		var ang_err: float = atan2(fwd2.x * des2.y - fwd2.y * des2.x, fwd2.dot(des2))
		forklift.qa_set_inputs(true, 0.36, 0.0, clampf(-ang_err * 1.6, -0.8, 0.8), false, 0.0, -0.20)
		await tree.physics_frame

	await _drive_hydraulics_to(tree, forklift, 0.895, 0.0, 2.5)
	await _step_frames(tree, 14)
	await _reverse_straight(tree, forklift, 2.6, 0.45, 0.895, 0.0)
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
