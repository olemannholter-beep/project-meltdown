class_name QAVehicleFuelTest
extends RefCounted

## End-to-End Automated QA Harness for Sector 84 Unified Vehicle Refueling:
##   1. Live camera raycast into open Lada 2106 trunk stowing/retrieving 12.0L Jerrycan (item_state preserved)
##   2. AZS №84 NARA-27 pump refill (in hands + on PumpRefillTray_0 + 0 MW blackout trickle + direct Lada hose fill)
##   3. Lada 39.0L fuel drain -> empty stall -> dry crank -> Jerrycan pour -> restart
##   4. Forklift 40.0L diesel drain -> stall & hydraulic lockout -> Jerrycan pour -> 4th dash gauge -> restart
##   5. Captures 4x 4K PNGs in res://.qa_shots/ for visual inspection.


static func run_test(scene: TurbineHallScene) -> bool:
	print("=== [QA-VEHICLE-FUEL] Starting Unified Fuel & Refueling QA ===")
	var tree: SceneTree = scene.get_tree()
	var player: TurbineHallPlayerController = scene.operator_player
	var inv: PlayerInventoryController3D = scene.get_inventory_controller()
	var ext: ExteriorCompound3D = scene.exterior_compound
	var rh: ReactorHall3D = scene.reactor_hall
	if player == null or inv == null or ext == null or rh == null:
		printerr("[QA-VEHICLE-FUEL] FAIL: Missing core scene references!")
		return false

	var lada: Lada2106Vehicle3D = ext.get_lada_vehicle()
	var gs: SovietGasStation3D = ext.get_gas_station()
	var fl: SovietForklift3D = rh.get_forklift()
	if lada == null or gs == null or fl == null:
		printerr("[QA-VEHICLE-FUEL] FAIL: Missing Lada, SovietGasStation3D, or SovietForklift3D!")
		return false

	if scene.elevator != null:
		scene.elevator.qa_set_floor_immediate(1, 1.0)
	await _step_physics(tree, 12)

	# ------------------------------------------------------------------
	# 1. Verify starting fuel capacities & starter Jerrycans
	# ------------------------------------------------------------------
	if absf(lada.get_fuel_liters() - 22.0) > 0.25 or not is_equal_approx(lada.get_fuel_capacity(), 39.0):
		printerr("[QA-VEHICLE-FUEL] FAIL: Lada starting fuel mismatch (%.2f / %.2f)" % [lada.get_fuel_liters(), lada.get_fuel_capacity()])
		return false
	if absf(fl.get_fuel_liters() - 26.0) > 0.25 or not is_equal_approx(fl.get_fuel_capacity(), 40.0):
		printerr("[QA-VEHICLE-FUEL] FAIL: Forklift starting fuel mismatch (%.2f / %.2f)" % [fl.get_fuel_liters(), fl.get_fuel_capacity()])
		return false

	var trunk_inv: InventoryContainer = lada.get_trunk_inventory()
	var trunk_sl0: InventorySlot = trunk_inv.get_slot(0) if trunk_inv != null else null
	var azs_spare_can: WorldItem3D = _find_nearest_jerrycan(scene, gs.get_jerrycan_spawn_positions()[0], 4.0)
	if trunk_sl0 == null or trunk_sl0.is_empty() or trunk_sl0.item == null or trunk_sl0.item.id != "soviet_jerrycan_20l" or azs_spare_can == null:
		printerr("[QA-VEHICLE-FUEL] FAIL: Missing starter trunk Jerrycan or AZS-84 spare Jerrycan!")
		return false
	var trunk_liters0: float = float(trunk_sl0.item_state.get("fuel_liters", -1.0))
	if absf(trunk_liters0 - 12.0) > 0.05 or absf(azs_spare_can.get_fuel_liters() - 0.0) > 0.05:
		printerr("[QA-VEHICLE-FUEL] FAIL: Jerrycan starter liters mismatch (trunk=%.2f, azs=%.2f)" % [trunk_liters0, azs_spare_can.get_fuel_liters()])
		return false
	if absf(azs_spare_can.mass - 4.2) > 0.1:
		printerr("[QA-VEHICLE-FUEL] FAIL: Dynamic empty Jerrycan mass mismatch (0L=%.2f)" % azs_spare_can.mass)
		return false
	print("[QA-VEHICLE-FUEL] Step 1 OK: Lada=22/39L, Forklift=26/40L, TrunkCan=12.0L, AZSSpare=0L(%.1fkg)" % azs_spare_can.mass)

	# ------------------------------------------------------------------
	# 2. Live Camera Raycast into Open Lada Trunk -> Capture, Retrieve, Stow & Re-Retrieve 12.0L Jerrycan
	# ------------------------------------------------------------------
	var rear_stand_pos: Vector3 = lada.global_transform * Vector3(-0.15, 0.05, 3.25)
	player.global_position = rear_stand_pos
	player.orient_toward(lada.global_transform * Vector3(-0.22, 0.60, 1.50))
	player.activate_as_current_camera()
	await _step_physics(tree, 6)

	if not lada.is_trunk_open():
		lada.toggle_trunk()
	await _step_physics(tree, 36)

	# Capture Screenshot 1: Lada Open Trunk Jerrycan Cradle
	await _capture_camera_shot(
		scene,
		tree,
		lada.global_transform * Vector3(0.18, 1.48, 2.95),
		lada.global_transform * Vector3(-0.22, 0.60, 1.50),
		48.0,
		"res://.qa_shots/fuel_01_lada_trunk_jerrycan_cradle.png"
	)

	var slot0_world: Vector3 = lada.global_transform * Vector3(-0.32, 0.615, 1.50)
	player.activate_as_current_camera()
	player.orient_toward(slot0_world)
	await _step_physics(tree, 4)

	var pick_ok: bool = await inv.qa_interact_raycast_at_world(slot0_world, 0.0)
	if not pick_ok or absf(inv.qa_get_held_jerrycan_liters() - 12.0) > 0.05:
		printerr("[QA-VEHICLE-FUEL] FAIL: Could not retrieve trunk 12.0L Jerrycan via raycast (ok=%s, liters=%.2f)" % [str(pick_ok), inv.qa_get_held_jerrycan_liters()])
		return false

	player.orient_toward(slot0_world)
	await _step_physics(tree, 4)
	var stow_ok: bool = await inv.qa_interact_raycast_at_world(slot0_world, 0.0)
	trunk_sl0 = trunk_inv.get_slot(0) if trunk_inv != null else null
	if not stow_ok or trunk_sl0 == null or trunk_sl0.is_empty() or absf(float(trunk_sl0.item_state.get("fuel_liters", -1.0)) - 12.0) > 0.05 or inv.is_carrying_heavy():
		printerr("[QA-VEHICLE-FUEL] FAIL: Live trunk raycast stow failed (stow_ok=%s, sl0_empty=%s, liters=%s)" % [
			str(stow_ok), str(trunk_sl0 == null or trunk_sl0.is_empty()),
			str(trunk_sl0.item_state.get("fuel_liters", -1.0) if trunk_sl0 != null else -1.0)
		])
		return false

	player.orient_toward(slot0_world)
	await _step_physics(tree, 4)
	var retrieve_ok: bool = await inv.qa_interact_raycast_at_world(slot0_world, 0.0)
	if not retrieve_ok or absf(inv.qa_get_held_jerrycan_liters() - 12.0) > 0.05:
		printerr("[QA-VEHICLE-FUEL] FAIL: Live trunk raycast re-retrieve failed (retrieve_ok=%s, liters=%.2f)" % [str(retrieve_ok), inv.qa_get_held_jerrycan_liters()])
		return false
	if lada.is_trunk_open():
		lada.toggle_trunk()
	await _step_physics(tree, 28)
	print("[QA-VEHICLE-FUEL] Step 2 OK: Live trunk raycast retrieve/stow/retrieve preserved 12.0L Jerrycan!")

	# ------------------------------------------------------------------
	# 3. AZS №84 NARA-27 Pump Refill (Hands, Tray, 0 MW Trickle, Direct Lada Fill)
	# ------------------------------------------------------------------
	var pump0_world: Vector3 = gs.get_pump_world_position(0)
	var tray0_world: Vector3 = gs.get_tray_world_position(0)
	player.global_position = pump0_world + Vector3(0.45, 0.02, 1.85)
	player.orient_toward(pump0_world + Vector3(0.0, 1.0, 0.0))
	player.activate_as_current_camera()
	await _step_physics(tree, 8)

	GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, 30.0)
	var before_hand_l: float = inv.qa_get_held_jerrycan_liters()
	await inv.qa_interact_raycast_at_world(pump0_world + Vector3(0.0, 1.0, 0.0), 1.0)
	var after_hand_l: float = inv.qa_get_held_jerrycan_liters()
	if after_hand_l < before_hand_l + 3.2:
		printerr("[QA-VEHICLE-FUEL] FAIL: Pump in-hands refill too low (%.2f -> %.2f)" % [before_hand_l, after_hand_l])
		return false

	# Place Jerrycan onto PumpRefillTray_0 & top up to 20.0L on tray
	player.orient_toward(tray0_world)
	await _step_physics(tree, 3)
	var tray_place_ok: bool = await inv.qa_interact_raycast_at_world(tray0_world, 0.0)
	if not tray_place_ok or gs.get_tray_jerrycan(0).is_empty() or inv.is_carrying_heavy():
		printerr("[QA-VEHICLE-FUEL] FAIL: Placing Jerrycan on PumpRefillTray_0 failed!")
		return false

	player.orient_toward(pump0_world + Vector3(0.0, 1.0, 0.0))
	await _step_physics(tree, 3)
	await inv.qa_interact_raycast_at_world(pump0_world + Vector3(0.0, 1.0, 0.0), 1.35)
	var tray_entry: Dictionary = gs.get_tray_jerrycan(0)
	var tray_liters: float = float((tray_entry.get("state", {}) as Dictionary).get("fuel_liters", 0.0))
	if tray_liters < 19.9:
		printerr("[QA-VEHICLE-FUEL] FAIL: Tray Jerrycan did not fill to 20.0L (got %.2f)" % tray_liters)
		return false

	# Test 0 MW blackout trickle fallback using spare 0.0L Jerrycan at Pump 1
	var pump1_world: Vector3 = gs.get_pump_world_position(1)
	player.global_position = azs_spare_can.global_position + Vector3(0.0, 0.02, 1.45)
	player.orient_toward(azs_spare_can.global_position)
	await _step_physics(tree, 4)
	var pick_spare_ok: bool = await inv.qa_interact_raycast_at_world(azs_spare_can.global_position, 0.0)
	if not pick_spare_ok or absf(inv.qa_get_held_jerrycan_liters() - 0.0) > 0.05:
		printerr("[QA-VEHICLE-FUEL] FAIL: Could not pick up AZS spare 0.0L Jerrycan!")
		return false

	var saved_fac_mw: float = GameState.facility_mw
	GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, 0.0)
	player.global_position = pump1_world + Vector3(0.0, 0.02, 1.85)
	player.orient_toward(pump1_world + Vector3(0.0, 1.0, 0.0))
	await _step_physics(tree, 4)
	await inv.qa_interact_raycast_at_world(pump1_world + Vector3(0.0, 1.0, 0.0), 1.5)
	var trickle_l: float = inv.qa_get_held_jerrycan_liters()
	GameState.set_rail_mw(Sector84Types.PowerRail.FACILITY, saved_fac_mw)
	if trickle_l < 1.3 or trickle_l > 2.4:
		printerr("[QA-VEHICLE-FUEL] FAIL: 0 MW trickle rate out of expected ~1.8L/1.5s range (got %.2f)" % trickle_l)
		return false

	# Drop spare can so hands are empty, park Lada beside Pump 0, test full-can non-bypass & direct pump-to-Lada hose fill!
	inv.drop_active_item(false, 0.0, pump1_world + Vector3(0.8, 0.5, 1.1), Vector3.FORWARD)
	await _step_physics(tree, 4)
	lada.freeze = false
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0)), pump0_world + Vector3(0.0, -0.16, -2.05))
	lada.set_fuel_liters(15.0)
	lada.set_fuel_cap_open(false, true)
	await _step_physics(tree, 8)

	# First verify carrying a FULL 20.0L Jerrycan does NOT accidentally fill the parked Lada via Pump 0
	player.global_position = tray0_world + Vector3(0.0, 0.02, 1.55)
	player.orient_toward(tray0_world)
	await _step_physics(tree, 3)
	if not await inv.qa_interact_raycast_at_world(tray0_world, 0.0):
		printerr("[QA-VEHICLE-FUEL] FAIL: Could not grab full 20L Jerrycan from tray for non-bypass check!")
		return false
	player.global_position = pump0_world + Vector3(0.45, 0.02, 1.85)
	player.orient_toward(pump0_world + Vector3(0.0, 1.0, 0.0))
	await _step_physics(tree, 3)
	await inv.qa_interact_raycast_at_world(pump0_world + Vector3(0.0, 1.0, 0.0), 0.35)
	if absf(lada.get_fuel_liters() - 15.0) > 0.05:
		printerr("[QA-VEHICLE-FUEL] FAIL: Full-handed Jerrycan hold bypassed into direct Lada fill (lada=%.2f)!" % lada.get_fuel_liters())
		return false
	# Put 20L Jerrycan back on tray so hands are empty for direct hose fill
	player.orient_toward(tray0_world)
	await _step_physics(tree, 3)
	if not await inv.qa_interact_raycast_at_world(tray0_world, 0.0):
		printerr("[QA-VEHICLE-FUEL] FAIL: Could not return 20L Jerrycan to tray!")
		return false

	player.global_position = pump0_world + Vector3(0.45, 0.02, 1.85)
	player.orient_toward(pump0_world + Vector3(0.0, 1.0, 0.0))
	await _step_physics(tree, 4)
	await inv.qa_interact_raycast_at_world(pump0_world + Vector3(0.0, 1.0, 0.0), 1.4)
	if lada.get_fuel_liters() < 19.5 or not lada.is_fuel_cap_open():
		printerr("[QA-VEHICLE-FUEL] FAIL: Direct pump-to-Lada hose fill failed (fuel=%.2f, cap_open=%s)" % [lada.get_fuel_liters(), str(lada.is_fuel_cap_open())])
		return false

	# Verify empty-handed tap on LadaFuelCapTrigger toggles the cap closed & open
	var lada_cap_s3: Vector3 = lada.get_fuel_cap_world_position()
	var lada_side_s3: Vector3 = lada.global_transform.basis.x.normalized()
	player.global_position = Vector3(lada_cap_s3.x, ExteriorCompound3D.GRADE_Y + 0.02, lada_cap_s3.z) + lada_side_s3 * 1.15
	player.orient_toward(lada_cap_s3)
	await _step_physics(tree, 4)
	if not await inv.qa_interact_raycast_at_world(lada_cap_s3, 0.0) or lada.is_fuel_cap_open():
		printerr("[QA-VEHICLE-FUEL] FAIL: Empty-handed tap did not close Lada fuel cap!")
		return false
	if not await inv.qa_interact_raycast_at_world(lada_cap_s3, 0.0) or not lada.is_fuel_cap_open():
		printerr("[QA-VEHICLE-FUEL] FAIL: Empty-handed tap did not re-open Lada fuel cap!")
		return false

	# Capture Screenshot 2: AZS №84 NARA-27 Pump Live Meter & Refill Tray with 20L Jerrycan + Parked Lada
	await _capture_camera_shot(
		scene,
		tree,
		pump0_world + Vector3(2.35, 1.55, 2.25),
		pump0_world + Vector3(0.35, 0.92, -0.35),
		50.0,
		"res://.qa_shots/fuel_02_azs84_pump_refill_meter.png"
	)

	# Pick up the full 20.0L Jerrycan from PumpRefillTray_0
	player.activate_as_current_camera()
	player.global_position = tray0_world + Vector3(0.0, 0.02, 1.55)
	player.orient_toward(tray0_world)
	await _step_physics(tree, 4)
	var take_tray_ok: bool = await inv.qa_interact_raycast_at_world(tray0_world, 0.0)
	if not take_tray_ok or inv.qa_get_held_jerrycan_liters() < 19.9:
		printerr("[QA-VEHICLE-FUEL] FAIL: Failed retrieving 20L Jerrycan from PumpRefillTray_0!")
		return false
	print("[QA-VEHICLE-FUEL] Step 3 OK: AZS-84 hands/tray/0MW-trickle/direct-Lada refill verified!")

	# ------------------------------------------------------------------
	# 4. Lada Drain -> Empty Stall -> Dry Crank -> Jerrycan Pour -> Restart
	# ------------------------------------------------------------------
	lada.set_fuel_cap_open(false, true)
	lada.set_fuel_liters(0.04)
	lada.enter_vehicle(player)
	await _step_physics(tree, 4)
	lada.qa_set_inputs(1.0, 0.0, 0.0, false)
	var lada_stalled: bool = false
	for _i: int in range(180):
		await tree.physics_frame
		if lada.get_fuel_liters() <= 0.001 and not bool(lada.qa_get_state().get("engine_running", false)):
			lada_stalled = true
			break
	if not lada_stalled:
		printerr("[QA-VEHICLE-FUEL] FAIL: Lada did not stall at 0.0L fuel (liters=%.3f, running=%s)" % [lada.get_fuel_liters(), str(lada.qa_get_state().get("engine_running", false))])
		return false
	if not bool(lada.qa_get_state().get("low_fuel_warning", false)):
		printerr("[QA-VEHICLE-FUEL] FAIL: Lada low-fuel warning jewel did not illuminate at 0L!")
		return false

	# Dry crank check
	for _i: int in range(40):
		await tree.physics_frame
	if bool(lada.qa_get_state().get("engine_running", false)):
		printerr("[QA-VEHICLE-FUEL] FAIL: Lada restarted on empty tank!")
		return false

	lada.qa_clear_inputs()
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	await _step_physics(tree, 6)
	if not lada.exit_vehicle():
		printerr("[QA-VEHICLE-FUEL] FAIL: Could not exit stalled Lada!")
		return false

	# Move beside Lada's right-rear fuel flap & hold-pour 20.0L Jerrycan
	var lada_cap_w: Vector3 = lada.get_fuel_cap_world_position()
	var side_out: Vector3 = lada.global_transform.basis.x.normalized()
	player.global_position = Vector3(lada_cap_w.x, ExteriorCompound3D.GRADE_Y + 0.02, lada_cap_w.z) + side_out * 1.15
	player.orient_toward(lada_cap_w)
	player.activate_as_current_camera()
	await _step_physics(tree, 6)

	await inv.qa_interact_raycast_at_world(lada_cap_w, 2.5, true)
	if not lada.is_fuel_cap_open() or lada.get_fuel_liters() < 7.0 or inv.qa_get_held_jerrycan_liters() > 13.5:
		printerr("[QA-VEHICLE-FUEL] FAIL: Jerrycan pour into Lada failed (cap_open=%s, lada_l=%.2f, can_l=%.2f)" % [str(lada.is_fuel_cap_open()), lada.get_fuel_liters(), inv.qa_get_held_jerrycan_liters()])
		return false

	# Capture Screenshot 3: First-person viewmodel Jerrycan tilted pouring into Lada Right-Rear Hinged Fuel Flap & Brass Cap
	for _f: int in range(6):
		await tree.process_frame
	scene.qa_capture_shot("res://.qa_shots/fuel_03_lada_fuel_flap_pour.png")
	inv.qa_clear_pour_pose()

	# Verify Lada restarts cleanly after pouring
	lada.enter_vehicle(player)
	await _step_physics(tree, 4)
	lada.qa_set_inputs(1.0, 0.0, 0.0, false)
	var lada_restarted: bool = false
	for _i: int in range(60):
		await tree.physics_frame
		if bool(lada.qa_get_state().get("engine_running", false)):
			lada_restarted = true
			break
	lada.qa_clear_inputs()
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	await _step_physics(tree, 4)
	lada.exit_vehicle()
	if not lada_restarted:
		printerr("[QA-VEHICLE-FUEL] FAIL: Lada failed to restart after Jerrycan refuel!")
		return false
	print("[QA-VEHICLE-FUEL] Step 4 OK: Lada empty stall, dry crank, Jerrycan pour (%.2fL), & restart verified!" % lada.get_fuel_liters())

	# ------------------------------------------------------------------
	# 5. Forklift Drain -> Stall & Hydraulic Lockout -> Jerrycan Pour -> 4th Gauge -> Restart
	# ------------------------------------------------------------------
	if scene.elevator != null:
		scene.elevator.qa_set_floor_immediate(0, 1.0)
	var fl_side_w: Vector3 = fl.get_fuel_cap_world_position() - fl.global_transform.basis.x.normalized() * 1.45
	player.global_position = Vector3(fl_side_w.x, fl.global_position.y + 0.02, fl_side_w.z)
	player.orient_toward(fl.global_position + Vector3(0.0, 1.0, 0.0))
	player.activate_as_current_camera()
	await _step_physics(tree, 10)

	fl.set_fuel_liters(0.05)
	fl.enter_vehicle(player)
	await _step_physics(tree, 4)
	fl.qa_set_inputs(true, 1.0, 0.0, 0.0, false, 1.0, 0.0)
	var fl_stalled: bool = false
	for _i: int in range(180):
		await tree.physics_frame
		if fl.get_fuel_liters() <= 0.001 and not bool(fl.qa_get_state().get("engine_running", false)):
			fl_stalled = true
			break
	if not fl_stalled:
		printerr("[QA-VEHICLE-FUEL] FAIL: Forklift did not stall at 0.0L diesel!")
		return false
	if not bool(fl.qa_get_fuel_gauge_state().get("low_fuel_lamp", false)):
		printerr("[QA-VEHICLE-FUEL] FAIL: Forklift low-fuel warning lamp did not turn ON at 0L!")
		return false

	# Verify mast hydraulic lockout when out of fuel
	var lift_at_stall: float = float(fl.qa_get_state().get("lift_m", 0.0))
	fl.qa_set_inputs(true, 0.0, 0.0, 0.0, true, 1.0, 0.0)
	await _step_physics(tree, 30)
	var lift_after_lock: float = float(fl.qa_get_state().get("lift_m", 0.0))
	if absf(lift_after_lock - lift_at_stall) > 0.03:
		printerr("[QA-VEHICLE-FUEL] FAIL: Forklift mast hydraulics moved while tank empty (%.3f -> %.3f)" % [lift_at_stall, lift_after_lock])
		return false

	fl.qa_set_inputs(false, 0.0, 0.0, 0.0, true, 0.0, 0.0)
	fl.linear_velocity = Vector3.ZERO
	fl.angular_velocity = Vector3.ZERO
	await _step_physics(tree, 4)
	if not fl.exit_vehicle():
		printerr("[QA-VEHICLE-FUEL] FAIL: Could not exit stalled Forklift!")
		return false

	# Pour remaining fuel from Jerrycan into Forklift left-side filler neck from an elevated oblique stance
	# (also verifies EnterCabInteract no longer occludes ForkliftFuelCapTrigger!)
	var fl_cap_w: Vector3 = fl.get_fuel_cap_world_position()
	var fl_left_out: Vector3 = -fl.global_transform.basis.x.normalized()
	player.global_position = Vector3(fl_cap_w.x, fl.global_position.y + 0.02, fl_cap_w.z) + fl_left_out * 1.35 + fl.global_transform.basis.z.normalized() * 0.25
	player.orient_toward(fl_cap_w)
	player.activate_as_current_camera()
	await _step_physics(tree, 6)

	var can_before_fl: float = inv.qa_get_held_jerrycan_liters()
	await inv.qa_interact_raycast_at_world(fl_cap_w, 2.5)
	if not fl.is_fuel_cap_open() or fl.get_fuel_liters() < 7.0 or inv.qa_get_held_jerrycan_liters() >= can_before_fl - 6.0:
		printerr("[QA-VEHICLE-FUEL] FAIL: Jerrycan pour into Forklift failed (cap_open=%s, fl_l=%.2f, can_l=%.2f)" % [str(fl.is_fuel_cap_open()), fl.get_fuel_liters(), inv.qa_get_held_jerrycan_liters()])
		return false

	# Verify boarding stalled & refueled forklift auto-cranks & restarts without requiring throttle input
	fl.enter_vehicle(player)
	await _step_physics(tree, 4)
	var fl_restarted: bool = false
	for _i: int in range(80):
		await tree.physics_frame
		if bool(fl.qa_get_state().get("engine_running", false)):
			fl_restarted = true
			break
	fl.qa_set_inputs(true, 0.5, 0.0, 0.0, false, 1.0, 0.0)
	await _step_physics(tree, 25)
	var lift_restarted: float = float(fl.qa_get_state().get("lift_m", 0.0))
	fl.qa_set_inputs(false, 0.0, 0.0, 0.0, true, 0.0, 0.0)
	await _step_physics(tree, 8)
	var gstate: Dictionary = fl.qa_get_fuel_gauge_state()
	if not fl_restarted or lift_restarted <= lift_at_stall + 0.05 or bool(gstate.get("low_fuel_lamp", true)):
		printerr("[QA-VEHICLE-FUEL] FAIL: Forklift restart/hydraulics/gauge failed (restarted=%s, lift=%.3f->%.3f, gstate=%s)" % [str(fl_restarted), lift_at_stall, lift_restarted, str(gstate)])
		return false

	# Capture Screenshot 4: Forklift Left-Side Filler Cap + 4th Dash Fuel Gauge
	await _capture_camera_shot(
		scene,
		tree,
		fl.global_transform * Vector3(-1.72, 1.62, 0.84),
		fl.global_transform * Vector3(-0.38, 0.94, 0.16),
		62.0,
		"res://.qa_shots/fuel_04_forklift_cap_and_fuel_gauge.png"
	)

	fl.exit_vehicle()
	print("[QA-VEHICLE-FUEL] Step 5 OK: Forklift stall, lockout, Jerrycan pour (%.2fL), 4th gauge (%.1fdeg), & restart verified!" % [fl.get_fuel_liters(), float(gstate.get("needle_deg", 0.0))])
	print("=== [QA-VEHICLE-FUEL] ALL PASSED ===")
	return true


static func _find_nearest_jerrycan(root: Node, target_pos: Vector3, max_dist: float) -> WorldItem3D:
	var best: WorldItem3D = null
	var best_d: float = max_dist
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is WorldItem3D:
			var wi: WorldItem3D = cur as WorldItem3D
			if wi.item_data != null and wi.item_data.id == "soviet_jerrycan_20l":
				var d: float = wi.global_position.distance_to(target_pos)
				if d < best_d:
					best_d = d
					best = wi
		for ch: Node in cur.get_children():
			stack.append(ch)
	return best


static func _capture_camera_shot(
	scene: TurbineHallScene,
	tree: SceneTree,
	cam_pos: Vector3,
	look_target: Vector3,
	fov_deg: float,
	out_path: String
) -> void:
	var cam: Camera3D = scene.entry_camera
	if cam != null:
		cam.fov = fov_deg
		cam.current = true
		cam.look_at_from_position(cam_pos, look_target, Vector3.UP)
	for _i: int in range(6):
		await tree.process_frame
	scene.qa_capture_shot(out_path)


static func _step_physics(tree: SceneTree, count: int) -> void:
	for _i: int in range(count):
		await tree.physics_frame
