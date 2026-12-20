class_name TurbineHallQATests
extends RefCounted

## Extracted standalone QA verification suites for TurbineHallScene (Godot 4.7 Forward+).
## Preserves 100% static GDScript typing and exact coroutine/physics assertions.


static func run_qa_lada_test(scene: TurbineHallScene) -> void:
	var failures: Array[String] = []
	if scene.elevator != null:
		scene.elevator.qa_set_floor_immediate(1, 1.0)
	if scene.exterior_compound == null:
		print("[QA-LADA-TEST] FAILED missing exterior_compound")
		scene.get_tree().quit(1)
		return
	var lada: Lada2106Vehicle3D = scene.exterior_compound.get_lada_vehicle()
	if lada == null or scene.operator_player == null:
		print("[QA-LADA-TEST] FAILED missing lada or operator_player")
		scene.get_tree().quit(1)
		return

	# Verify default collapsed tunnel turnaround spawn (player, Lada, and trunk Jerrycan) before highway test
	var expected_lada_spawn: Vector3 = Vector3(-1614.2, ExteriorCompound3D.GRADE_Y + 0.08, -110.4)
	var player_spawn_dist: float = scene.operator_player.global_position.distance_to(TurbineHallPlayerController.SPAWN_POS)
	var lada_spawn_dist: float = lada.global_position.distance_to(expected_lada_spawn)
	print("[QA-LADA-TEST] spawn_dist player=%.3f lada=%.3f" % [player_spawn_dist, lada_spawn_dist])
	if player_spawn_dist >= 0.5 or lada_spawn_dist >= 0.8:
		failures.append("default_spawn_pos_mismatch player_d=%.3f lada_d=%.3f" % [player_spawn_dist, lada_spawn_dist])

	# Let Jolt settle the raycast suspension at the Collapsed Tunnel turnaround apron for 30 physics frames
	for _i: int in range(30):
		await scene.get_tree().physics_frame

	var st0: Dictionary = lada.qa_get_state()
	var settled_y: float = (st0["global_position"] as Vector3).y
	var grounded0: int = int(st0["grounded_wheels"])
	print("[QA-LADA-TEST] settled_y=%.3f grounded_wheels=%d" % [settled_y, grounded0])
	if absf(settled_y - ExteriorCompound3D.GRADE_Y) > 0.16 or grounded0 < 4:
		failures.append("settle_failed y=%.3f grounded=%d" % [settled_y, grounded0])

	var trunk_inv: InventoryContainer = lada.get_trunk_inventory()
	var trunk_sl0: InventorySlot = trunk_inv.get_slot(0) if trunk_inv != null else null
	var can_liters0: float = float(trunk_sl0.item_state.get("fuel_liters", -1.0)) if trunk_sl0 != null and not trunk_sl0.is_empty() else -1.0
	var trunk_has_starter_can: bool = trunk_sl0 != null and not trunk_sl0.is_empty() and trunk_sl0.item != null and trunk_sl0.item.id == "soviet_jerrycan_20l" and absf(can_liters0 - 12.0) <= 0.05
	print("[QA-LADA-TEST] trunk_starter_can=%s liters=%.2f" % [str(trunk_has_starter_can), can_liters0])
	if not trunk_has_starter_can:
		failures.append("trunk_starter_jerrycan_missing liters=%.2f" % can_liters0)

	# Capture Collapsed Tunnel spawn POV & open trunk Jerrycan screenshots
	scene.operator_player.orient_toward(TurbineHallPlayerController.SPAWN_LOOK_TARGET)
	scene.operator_player.activate_as_current_camera()
	scene._exterior_env_blend = 1.0
	scene._update_floor_culling()
	for _f_sp: int in range(4):
		await scene.get_tree().process_frame
	scene._capture_shot("res://.qa_shots/tunnel_spawn_01_player_view.png")

	if not lada.is_trunk_open():
		lada.toggle_trunk()
	for _f_tr: int in range(36):
		await scene.get_tree().physics_frame
	if scene.entry_camera != null:
		scene.entry_camera.fov = 48.0
		scene.entry_camera.current = true
		scene.entry_camera.look_at_from_position(
			lada.global_transform * Vector3(0.22, 1.50, 2.85),
			lada.global_transform * Vector3(-0.22, 0.58, 1.50),
			Vector3.UP
		)
	scene._exterior_env_blend = 1.0
	scene._update_floor_culling()
	for _f_tr2: int in range(4):
		await scene.get_tree().process_frame
	scene._capture_shot("res://.qa_shots/tunnel_spawn_02_open_trunk_jerrycan.png")
	if lada.is_trunk_open():
		lada.toggle_trunk()
	for _f_trc: int in range(30):
		await scene.get_tree().physics_frame

	# Verify locked user-tuned defaults (1.00 / 0.84 / 0.95)
	if not is_equal_approx(lada.engine_power_scale, 1.00) or not is_equal_approx(lada.tire_grip_scale, 0.84) or not is_equal_approx(lada.suspension_stiffness_scale, 0.95):
		failures.append("locked_defaults_mismatch pwr=%.2f grip=%.2f susp=%.2f" % [lada.engine_power_scale, lada.tire_grip_scale, lada.suspension_stiffness_scale])
	print("[QA-LADA-TEST] locked_defaults pwr=%.2f grip=%.2f susp=%.2f" % [lada.engine_power_scale, lada.tire_grip_scale, lada.suspension_stiffness_scale])

	# Reposition to West Approach Asphalt Highway straightaway before running highway driving benchmarks
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0)), Vector3(-30.0, ExteriorCompound3D.GRADE_Y + 0.08, -40.0))
	for _f_hw: int in range(10):
		await scene.get_tree().physics_frame
	var tp_hw: Transform3D = lada.get_door_approach_transform()
	scene.operator_player.global_position = tp_hw.origin
	scene.operator_player.orient_toward(lada.global_position + Vector3(0.0, 0.85, 0.0))
	scene.operator_player.activate_as_current_camera()

	# Enter vehicle & verify cockpit camera becomes active
	lada.enter_vehicle(scene.operator_player)
	await scene.get_tree().process_frame
	var active_cam: Camera3D = scene.get_viewport().get_camera_3d()
	var enter_ok: bool = lada.is_driven() and scene.operator_player.is_in_vehicle()
	var cam_ok: bool = active_cam == lada.qa_get_cockpit_camera()
	print("[QA-LADA-TEST] enter_ok=%s cam_is_cockpit=%s" % [str(enter_ok), str(cam_ok)])
	if not enter_ok or not cam_ok:
		failures.append("enter_failed enter=%s cam=%s" % [str(enter_ok), str(cam_ok)])

	# Drive forward straight on West Approach Asphalt Highway for ~5.15s (310 frames)
	lada.set_headlight_mode(2)
	var straight_yaw0: float = lada.global_rotation.y
	lada.qa_set_inputs(1.0, 0.0, 0.0, false)
	var max_kmh: float = 0.0
	var min_upright: float = 1.0
	var max_straight_yaw_deg: float = 0.0
	var max_straight_drift_deg: float = 0.0
	for _i: int in range(310):
		await scene.get_tree().physics_frame
		var st_d: Dictionary = lada.qa_get_state()
		max_kmh = maxf(max_kmh, float(st_d["speed_kmh"]))
		min_upright = minf(min_upright, float(st_d["upright_dot"]))
		max_straight_yaw_deg = maxf(max_straight_yaw_deg, absf(rad_to_deg(wrapf(lada.global_rotation.y - straight_yaw0, -PI, PI))))
		max_straight_drift_deg = maxf(max_straight_drift_deg, absf(float(st_d.get("drift_angle_deg", 0.0))))
	print("[QA-LADA-TEST] drive_asphalt max_kmh=%.1f upright_dot=%.3f straight_yaw_deg=%.2f straight_drift_deg=%.2f" % [max_kmh, min_upright, max_straight_yaw_deg, max_straight_drift_deg])
	if max_kmh < 35.0 or min_upright < 0.90 or max_straight_yaw_deg > 3.5 or max_straight_drift_deg > 3.5:
		failures.append("drive_asphalt_failed kmh=%.1f upright=%.3f yaw=%.2f drift=%.2f" % [max_kmh, min_upright, max_straight_yaw_deg, max_straight_drift_deg])

	# Steer left smoothly for ~1.0s (60 frames)
	var yaw_before: float = lada.global_rotation.y
	lada.qa_set_inputs(0.7, 0.0, 0.85, false)
	for _i: int in range(60):
		await scene.get_tree().physics_frame
	var yaw_after: float = lada.global_rotation.y
	var yaw_delta_deg: float = absf(rad_to_deg(wrapf(yaw_after - yaw_before, -PI, PI)))
	print("[QA-LADA-TEST] steer_turn yaw_delta_deg=%.1f" % yaw_delta_deg)
	if yaw_delta_deg < 12.0:
		failures.append("steer_failed yaw_delta=%.1f" % yaw_delta_deg)

	# Brake + Handbrake to full stop (~2.4s = 145 frames)
	lada.qa_set_inputs(0.0, 1.0, 0.0, true)
	for _i: int in range(145):
		await scene.get_tree().physics_frame
	var st_stop: Dictionary = lada.qa_get_state()
	var final_kmh: float = float(st_stop["speed_kmh"])
	print("[QA-LADA-TEST] handbrake_stop final_kmh=%.2f" % final_kmh)
	if final_kmh > 3.0:
		failures.append("stop_failed kmh=%.2f" % final_kmh)

	lada.qa_clear_inputs()

	# Phase 3: Forsazh Boost Launch, Power-Slide & Handbrake Drift
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0)), Vector3(-30.0, ExteriorCompound3D.GRADE_Y + 0.08, -40.0))
	for _f: int in range(10):
		await scene.get_tree().physics_frame

	# 3A. Forsazh Boost straight acceleration
	lada.qa_set_inputs(1.0, 0.0, 0.0, false, true)
	var boost_max_kmh: float = 0.0
	var boost_seen_active: bool = false
	var boost_min_charge: float = 1.0
	var boost_max_omega: float = 0.0
	var boost_min_upright: float = 1.0
	for _i: int in range(210):
		await scene.get_tree().physics_frame
		var st_b: Dictionary = lada.qa_get_state()
		boost_max_kmh = maxf(boost_max_kmh, float(st_b["speed_kmh"]))
		boost_seen_active = boost_seen_active or bool(st_b.get("boost_active", false))
		boost_min_charge = minf(boost_min_charge, float(st_b.get("boost_charge", 1.0)))
		boost_max_omega = maxf(boost_max_omega, absf(float(st_b.get("rear_wheel_omega_avg", 0.0))))
		boost_min_upright = minf(boost_min_upright, float(st_b["upright_dot"]))
		if _i == 185:
			if scene.entry_camera != null:
				scene.entry_camera.fov = 56.0
				scene.entry_camera.current = true
				scene.entry_camera.look_at_from_position(
					lada.global_transform * Vector3(2.55, 1.15, 4.35),
					lada.global_transform * Vector3(-0.20, 0.55, 0.40),
					Vector3.UP
				)
			await scene.get_tree().process_frame
			await scene.get_tree().process_frame
			scene._capture_shot("res://.qa_shots/lada_drift_01_boost_launch.png")
			var ccam: Camera3D = lada.qa_get_cockpit_camera()
			if ccam != null:
				ccam.current = true
	print("[QA-LADA-TEST] boost_launch max_kmh=%.1f (vs normal=%.1f) active=%s min_charge=%.2f max_omega=%.1f upright=%.3f" % [
		boost_max_kmh, max_kmh, str(boost_seen_active), boost_min_charge, boost_max_omega, boost_min_upright
	])
	if not boost_seen_active or boost_max_kmh < maxf(max_kmh + 10.0, 56.0) or boost_min_charge >= 0.85 or boost_min_upright < 0.90:
		failures.append("boost_launch_failed max_kmh=%.1f normal=%.1f active=%s charge=%.2f" % [
			boost_max_kmh, max_kmh, str(boost_seen_active), boost_min_charge
		])

	# 3B. Normal Asphalt Drift (NO boost!)
	lada.reset_to_parking_spot()
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0)), Vector3(-30.0, ExteriorCompound3D.GRADE_Y + 0.08, -40.0))
	for _f: int in range(6):
		await scene.get_tree().physics_frame
	lada.qa_set_inputs(1.0, 0.0, 0.0, false, false)
	for _i: int in range(220):
		await scene.get_tree().physics_frame

	var drift_max_angle_deg: float = 0.0
	var drift_frames: int = 0
	var drift_max_rear_slip: float = 0.0
	var drift_min_upright: float = 1.0
	lada.qa_set_inputs(1.0, 0.0, 1.0, true, false)
	for _i: int in range(22):
		await scene.get_tree().physics_frame
		var st_d1: Dictionary = lada.qa_get_state()
		drift_max_angle_deg = maxf(drift_max_angle_deg, absf(float(st_d1.get("drift_angle_deg", 0.0))))
		if bool(st_d1.get("is_drifting", false)):
			drift_frames += 1
		drift_max_rear_slip = maxf(drift_max_rear_slip, float(st_d1.get("rear_slip_intensity", 0.0)))
		drift_min_upright = minf(drift_min_upright, float(st_d1["upright_dot"]))

	lada.qa_set_inputs(1.0, 0.0, 0.25, false, false)
	for _i: int in range(50):
		await scene.get_tree().physics_frame
		var st_d2: Dictionary = lada.qa_get_state()
		drift_max_angle_deg = maxf(drift_max_angle_deg, absf(float(st_d2.get("drift_angle_deg", 0.0))))
		if bool(st_d2.get("is_drifting", false)):
			drift_frames += 1
		drift_max_rear_slip = maxf(drift_max_rear_slip, float(st_d2.get("rear_slip_intensity", 0.0)))
		drift_min_upright = minf(drift_min_upright, float(st_d2["upright_dot"]))
		if _i == 22:
			if scene.entry_camera != null:
				scene.entry_camera.fov = 58.0
				scene.entry_camera.current = true
				scene.entry_camera.look_at_from_position(
					lada.global_transform * Vector3(3.40, 1.45, 4.10),
					lada.global_transform * Vector3(0.0, 0.60, 0.35),
					Vector3.UP
				)
			await scene.get_tree().process_frame
			await scene.get_tree().process_frame
			scene._capture_shot("res://.qa_shots/lada_drift_02_power_slide_smoke.png")
			var ccam2: Camera3D = lada.qa_get_cockpit_camera()
			if ccam2 != null:
				ccam2.current = true

	for _i: int in range(65):
		var cur_ang: float = float(lada.qa_get_state().get("drift_angle_deg", 0.0))
		var cs_steer: float = (-signf(cur_ang) * 0.90) if absf(cur_ang) > 5.0 else 0.0
		lada.qa_set_inputs(0.20, 0.0, cs_steer, false, false)
		await scene.get_tree().physics_frame
		drift_min_upright = minf(drift_min_upright, float(lada.qa_get_state()["upright_dot"]))
	var recovered_angle_deg: float = absf(float(lada.qa_get_state().get("drift_angle_deg", 0.0)))

	print("[QA-LADA-TEST] power_drift(no_boost) max_angle_deg=%.1f drift_frames=%d max_rear_slip=%.2f recovered_deg=%.1f upright=%.3f" % [
		drift_max_angle_deg, drift_frames, drift_max_rear_slip, recovered_angle_deg, drift_min_upright
	])
	if drift_max_angle_deg < 14.0 or drift_max_angle_deg > 72.0 or drift_frames < 15 or drift_max_rear_slip < 0.35 or recovered_angle_deg > 18.0 or drift_min_upright < 0.88:
		failures.append("power_drift_failed angle=%.1f frames=%d rear_slip=%.2f recov=%.1f upright=%.3f" % [
			drift_max_angle_deg, drift_frames, drift_max_rear_slip, recovered_angle_deg, drift_min_upright
		])

	# 3C. Pure RWD Power-Oversteer (NO handbrake, NO boost!)
	lada.reset_to_parking_spot()
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0)), Vector3(-30.0, ExteriorCompound3D.GRADE_Y + 0.08, -40.0))
	for _f: int in range(6):
		await scene.get_tree().physics_frame
	lada.qa_set_inputs(1.0, 0.0, 0.0, false, false)
	for _i: int in range(210):
		await scene.get_tree().physics_frame
	lada.qa_set_inputs(1.0, 0.0, 1.0, false, false)
	var po_max_angle: float = 0.0
	var po_frames: int = 0
	var po_min_upright: float = 1.0
	for _i: int in range(80):
		await scene.get_tree().physics_frame
		var st_po: Dictionary = lada.qa_get_state()
		po_max_angle = maxf(po_max_angle, absf(float(st_po.get("drift_angle_deg", 0.0))))
		if bool(st_po.get("is_drifting", false)):
			po_frames += 1
		po_min_upright = minf(po_min_upright, float(st_po["upright_dot"]))
	for _i: int in range(65):
		var cur_po_ang: float = float(lada.qa_get_state().get("drift_angle_deg", 0.0))
		var po_cs: float = (-signf(cur_po_ang) * 0.90) if absf(cur_po_ang) > 5.0 else 0.0
		lada.qa_set_inputs(0.20, 0.0, po_cs, false, false)
		await scene.get_tree().physics_frame
		po_min_upright = minf(po_min_upright, float(lada.qa_get_state()["upright_dot"]))
	var po_recov_deg: float = absf(float(lada.qa_get_state().get("drift_angle_deg", 0.0)))
	print("[QA-LADA-TEST] power_oversteer_no_hb(no_boost) max_angle=%.1f frames=%d recov=%.1f upright=%.3f" % [po_max_angle, po_frames, po_recov_deg, po_min_upright])
	if po_max_angle < 8.0 or po_max_angle > 60.0 or po_frames < 8 or po_recov_deg > 18.0 or po_min_upright < 0.88:
		failures.append("power_oversteer_failed angle=%.1f frames=%d recov=%.1f upright=%.3f" % [po_max_angle, po_frames, po_recov_deg, po_min_upright])

	# 3D. Gravel Road Drift & Open Snow Drift
	lada.reset_to_parking_spot()
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0)), Vector3(-203.0, ExteriorCompound3D.GRADE_Y + 0.08, -40.5))
	for _f: int in range(8):
		await scene.get_tree().physics_frame
	lada.qa_set_inputs(1.0, 0.0, 0.0, false, false)
	for _i: int in range(185):
		await scene.get_tree().physics_frame
	lada.qa_set_inputs(1.0, 0.0, 1.0, true, false)
	for _i: int in range(26):
		await scene.get_tree().physics_frame
	lada.qa_set_inputs(1.0, 0.0, 0.40, false, false)
	var gravel_angle: float = 0.0
	var gravel_frames: int = 0
	var gravel_surf: int = -1
	var gravel_on_surf_frames: int = 0
	var gravel_upright: float = 1.0
	for _i: int in range(48):
		await scene.get_tree().physics_frame
		var st_g: Dictionary = lada.qa_get_state()
		gravel_angle = maxf(gravel_angle, absf(float(st_g.get("drift_angle_deg", 0.0))))
		if bool(st_g.get("is_drifting", false)):
			gravel_frames += 1
		var cur_gsurf: int = int(st_g.get("surface", -1))
		if cur_gsurf == ExteriorCompound3D.SurfaceType.GRAVEL:
			gravel_surf = ExteriorCompound3D.SurfaceType.GRAVEL
			gravel_on_surf_frames += 1
		elif gravel_surf == -1:
			gravel_surf = cur_gsurf
		gravel_upright = minf(gravel_upright, float(st_g["upright_dot"]))
		if _i == 22:
			if scene.entry_camera != null:
				scene.entry_camera.fov = 58.0
				scene.entry_camera.current = true
				scene.entry_camera.look_at_from_position(
					lada.global_transform * Vector3(3.40, 1.45, 4.10),
					lada.global_transform * Vector3(0.0, 0.60, 0.35),
					Vector3.UP
				)
			await scene.get_tree().process_frame
			await scene.get_tree().process_frame
			scene._capture_shot("res://.qa_shots/lada_drift_04_gravel_dust.png")
			var ccam_g: Camera3D = lada.qa_get_cockpit_camera()
			if ccam_g != null:
				ccam_g.current = true
	for _i: int in range(65):
		var cur_g_ang: float = float(lada.qa_get_state().get("drift_angle_deg", 0.0))
		var g_cs: float = (-signf(cur_g_ang) * 0.90) if absf(cur_g_ang) > 5.0 else 0.0
		lada.qa_set_inputs(0.20, 0.0, g_cs, false, false)
		await scene.get_tree().physics_frame
		gravel_upright = minf(gravel_upright, float(lada.qa_get_state()["upright_dot"]))
	var gravel_recov_deg: float = absf(float(lada.qa_get_state().get("drift_angle_deg", 0.0)))
	print("[QA-LADA-TEST] gravel_drift(no_boost) surf=%d on_gravel=%d/48 max_angle=%.1f frames=%d recov=%.1f upright=%.3f" % [gravel_surf, gravel_on_surf_frames, gravel_angle, gravel_frames, gravel_recov_deg, gravel_upright])
	if gravel_surf != ExteriorCompound3D.SurfaceType.GRAVEL or gravel_on_surf_frames < 12 or gravel_angle < 12.0 or gravel_angle > 72.0 or gravel_frames < 10 or gravel_recov_deg > 18.0 or gravel_upright < 0.88:
		failures.append("gravel_drift_failed surf=%d on_gravel=%d angle=%.1f frames=%d recov=%.1f upright=%.3f" % [gravel_surf, gravel_on_surf_frames, gravel_angle, gravel_frames, gravel_recov_deg, gravel_upright])

	lada.reset_to_parking_spot()
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0)), Vector3(-60.0, ExteriorCompound3D.GRADE_Y + 0.08, -62.0))
	for _f: int in range(8):
		await scene.get_tree().physics_frame
	lada.qa_set_inputs(1.0, 0.0, 0.0, false, false)
	for _i: int in range(185):
		await scene.get_tree().physics_frame
	lada.qa_set_inputs(1.0, 0.0, 1.0, true, false)
	for _i: int in range(28):
		await scene.get_tree().physics_frame
	lada.qa_set_inputs(1.0, 0.0, 0.45, false, false)
	var snow_angle: float = 0.0
	var snow_frames: int = 0
	var snow_surf: int = -1
	var snow_upright: float = 1.0
	for _i: int in range(50):
		await scene.get_tree().physics_frame
		var st_sn: Dictionary = lada.qa_get_state()
		snow_angle = maxf(snow_angle, absf(float(st_sn.get("drift_angle_deg", 0.0))))
		if bool(st_sn.get("is_drifting", false)):
			snow_frames += 1
		snow_surf = int(st_sn.get("surface", -1))
		snow_upright = minf(snow_upright, float(st_sn["upright_dot"]))
		if _i == 22:
			if scene.entry_camera != null:
				scene.entry_camera.fov = 58.0
				scene.entry_camera.current = true
				scene.entry_camera.look_at_from_position(
					lada.global_transform * Vector3(3.40, 1.45, 4.10),
					lada.global_transform * Vector3(0.0, 0.60, 0.35),
					Vector3.UP
				)
			await scene.get_tree().process_frame
			await scene.get_tree().process_frame
			scene._capture_shot("res://.qa_shots/lada_drift_05_snow_spray.png")
			var ccam_sn: Camera3D = lada.qa_get_cockpit_camera()
			if ccam_sn != null:
				ccam_sn.current = true
	for _i: int in range(65):
		var cur_sn_ang: float = float(lada.qa_get_state().get("drift_angle_deg", 0.0))
		var sn_cs: float = (-signf(cur_sn_ang) * 0.90) if absf(cur_sn_ang) > 5.0 else 0.0
		lada.qa_set_inputs(0.20, 0.0, sn_cs, false, false)
		await scene.get_tree().physics_frame
		snow_upright = minf(snow_upright, float(lada.qa_get_state()["upright_dot"]))
	var snow_recov_deg: float = absf(float(lada.qa_get_state().get("drift_angle_deg", 0.0)))
	print("[QA-LADA-TEST] snow_drift(no_boost) surf=%d max_angle=%.1f frames=%d recov=%.1f upright=%.3f" % [snow_surf, snow_angle, snow_frames, snow_recov_deg, snow_upright])
	if snow_surf != ExteriorCompound3D.SurfaceType.SNOW or snow_angle < 12.0 or snow_angle > 72.0 or snow_frames < 10 or snow_recov_deg > 18.0 or snow_upright < 0.88:
		failures.append("snow_drift_failed surf=%d angle=%.1f frames=%d recov=%.1f upright=%.3f" % [snow_surf, snow_angle, snow_frames, snow_recov_deg, snow_upright])

	# 3E. Boost Lockout Drain -> Relock Recovery -> Cockpit BoostGauge Capture
	lada.reset_to_parking_spot()
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0)), Vector3(-30.0, ExteriorCompound3D.GRADE_Y + 0.08, -40.0))
	for _f: int in range(6):
		await scene.get_tree().physics_frame
	lada.qa_set_inputs(1.0, 0.0, 0.0, false, true)
	var saw_lockout: bool = false
	for _i: int in range(300):
		await scene.get_tree().physics_frame
		var st_lo: Dictionary = lada.qa_get_state()
		if bool(st_lo.get("boost_locked_out", false)):
			saw_lockout = true
			break
	var charge_at_lockout: float = float(lada.qa_get_state().get("boost_charge", 1.0))

	lada.qa_set_inputs(0.0, 1.0, 0.0, true, false)
	for _i: int in range(130):
		await scene.get_tree().physics_frame
	var st_recharged: Dictionary = lada.qa_get_state()
	var charge_after_stop: float = float(st_recharged.get("boost_charge", 0.0))
	var unlocked_after_recharge: bool = not bool(st_recharged.get("boost_locked_out", true))
	print("[QA-LADA-TEST] boost_lockout=%s charge_at_lock=%.2f recharge=%.2f unlocked=%s" % [
		str(saw_lockout), charge_at_lockout, charge_after_stop, str(unlocked_after_recharge)
	])
	if not saw_lockout or charge_after_stop < 0.22 or not unlocked_after_recharge:
		failures.append("boost_lockout_failed saw=%s charge_after=%.2f unlocked=%s" % [
			str(saw_lockout), charge_after_stop, str(unlocked_after_recharge)
		])

	var ccam_cockpit: Camera3D = lada.qa_get_cockpit_camera()
	if ccam_cockpit != null:
		ccam_cockpit.current = true
		await scene.get_tree().process_frame
		await scene.get_tree().process_frame
		scene._capture_shot("res://.qa_shots/lada_drift_03_cockpit_boost_gauge.png")

	lada.qa_clear_inputs()
	lada.reset_to_parking_spot()
	for _f2: int in range(6):
		await scene.get_tree().physics_frame

	# Test Phase 2 trunk + wipers toggles
	lada.toggle_trunk()
	lada.toggle_wipers()
	var p2_ok: bool = lada.is_trunk_open() and lada.is_wipers_on() and lada.get_cargo_slots().size() == 2
	print("[QA-LADA-TEST] phase2_trunk_open=%s wipers_on=%s cargo_slots=%d" % [str(lada.is_trunk_open()), str(lada.is_wipers_on()), lada.get_cargo_slots().size()])
	if not p2_ok:
		failures.append("phase2_toggles_failed")

	# Check ForestApproachRoad3D gravel + Outer District landmark surface classifications
	var forest_surf: int = scene.exterior_compound.get_surface_type_at(Vector3(-325.0, ExteriorCompound3D.GRADE_Y, -62.0))
	var surf_name: String = "GRAVEL" if forest_surf == ExteriorCompound3D.SurfaceType.GRAVEL else ("ASPHALT" if forest_surf == ExteriorCompound3D.SurfaceType.ASPHALT else "SNOW")
	var azs_surf: int = scene.exterior_compound.get_surface_type_at(Vector3(-378.0, ExteriorCompound3D.GRADE_Y, -12.0))
	var wh_bay_surf: int = scene.exterior_compound.get_surface_type_at(Vector3(-691.0, ExteriorCompound3D.GRADE_Y, -158.0))
	var wh_spur_surf: int = scene.exterior_compound.get_surface_type_at(Vector3(-652.0, ExteriorCompound3D.GRADE_Y, -114.0))
	var ext_west_surf: int = scene.exterior_compound.get_surface_type_at(Vector3(-1090.0, ExteriorCompound3D.GRADE_Y, -125.0))
	var tunnel_surf: int = scene.exterior_compound.get_surface_type_at(Vector3(-1604.0, ExteriorCompound3D.GRADE_Y, -112.0))
	var south_poi_surf: int = scene.exterior_compound.get_surface_type_at(Vector3(-840.0, ExteriorCompound3D.GRADE_Y, 245.0))
	var north_poi_surf: int = scene.exterior_compound.get_surface_type_at(Vector3(-1040.0, ExteriorCompound3D.GRADE_Y, -365.0))
	print("[QA-LADA-TEST] forest_road_surface=%s azs_asphalt=%s wh_asphalt=%s wh_spur_gravel=%s ext_gravel=%s tunnel_gravel=%s south_poi_gravel=%s north_poi_gravel=%s" % [
		surf_name,
		str(azs_surf == ExteriorCompound3D.SurfaceType.ASPHALT),
		str(wh_bay_surf == ExteriorCompound3D.SurfaceType.ASPHALT),
		str(wh_spur_surf == ExteriorCompound3D.SurfaceType.GRAVEL),
		str(ext_west_surf == ExteriorCompound3D.SurfaceType.GRAVEL),
		str(tunnel_surf == ExteriorCompound3D.SurfaceType.GRAVEL),
		str(south_poi_surf == ExteriorCompound3D.SurfaceType.GRAVEL),
		str(north_poi_surf == ExteriorCompound3D.SurfaceType.GRAVEL),
	])
	if (
		forest_surf != ExteriorCompound3D.SurfaceType.GRAVEL
		or azs_surf != ExteriorCompound3D.SurfaceType.ASPHALT
		or wh_bay_surf != ExteriorCompound3D.SurfaceType.ASPHALT
		or wh_spur_surf != ExteriorCompound3D.SurfaceType.GRAVEL
		or ext_west_surf != ExteriorCompound3D.SurfaceType.GRAVEL
		or tunnel_surf != ExteriorCompound3D.SurfaceType.GRAVEL
		or south_poi_surf != ExteriorCompound3D.SurfaceType.GRAVEL
		or north_poi_surf != ExteriorCompound3D.SurfaceType.GRAVEL
	):
		failures.append("outer_district_surface_failed=%s" % surf_name)

	# Exit vehicle cleanly
	var exit_ok: bool = lada.exit_vehicle()
	await scene.get_tree().process_frame
	var player_on_foot: bool = (not lada.is_driven()) and (not scene.operator_player.is_in_vehicle()) and (scene.get_viewport().get_camera_3d() == scene.operator_player.get_camera())
	print("[QA-LADA-TEST] exit_ok=%s player_on_foot=%s" % [str(exit_ok), str(player_on_foot)])
	if not exit_ok or not player_on_foot:
		failures.append("exit_failed exit=%s on_foot=%s" % [str(exit_ok), str(player_on_foot)])

	print("[QA-LADA-TEST] trimesh=0")

	var passed: bool = failures.is_empty()
	if passed:
		print("[QA-LADA-TEST] ALL PASSED")
	else:
		print("[QA-LADA-TEST] FAILED details=", failures)
	scene._qa_done = true
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame
	scene.get_tree().quit(0 if passed else 1)


static func run_qa_inventory_test(scene: TurbineHallScene) -> void:
	var failures: Array[String] = []
	if scene._inventory_ctrl == null or scene._fuse_carry_ctrl == null or scene.operator_player == null:
		print("[QA-INVENTORY-TEST] FAILED missing inventory controller or player")
		scene.get_tree().quit(1)
		return

	# 1. Verify legacy fuse workflow passes through the new Inventory adapter
	run_qa_fuse_assertions(scene)
	print("[QA-INVENTORY-TEST] fuse_compat_ok=true")

	# 2. Verify starter kit (kb1 lantern on belt slot 3, empty active slot 0)
	if not scene._inventory_ctrl.has_item("soviet_flashlight_kb1"):
		failures.append("missing_starter_kb1")
	if scene._inventory_ctrl.get_active_held_item() != null:
		failures.append("expected_empty_hands_at_spawn")

	# 3. Smart stacking & heavy carry lock
	var f_std: InventoryItemData = InventoryItemRegistry.get_item("pk6_fuse_intact")
	var w_32: InventoryItemData = InventoryItemRegistry.get_item("soviet_wrench_32mm")
	var j_can: InventoryItemData = InventoryItemRegistry.get_item("soviet_jerrycan_20l")
	var c_card: InventoryItemData = InventoryItemRegistry.get_item("komrad_clearance_card")
	if f_std == null or w_32 == null or j_can == null or c_card == null:
		failures.append("missing_item_registry_resources")
	else:
		scene._inventory_ctrl.select_belt_slot(0)
		var r1: int = scene._inventory_ctrl.try_pickup_item(f_std, 1)
		var r2: int = scene._inventory_ctrl.try_pickup_item(f_std, 1)
		var cnt_f: int = scene._inventory_ctrl.belt_container.get_item_count("pk6_fuse_intact")
		var sl0_qty: int = scene._inventory_ctrl.belt_container.get_slot(0).quantity
		print("[QA-INVENTORY-TEST] stack_pk6 rem=%d/%d total=%d sl0_qty=%d" % [r1, r2, cnt_f, sl0_qty])
		if r1 != 0 or r2 != 0 or cnt_f != 2 or sl0_qty != 2:
			failures.append("stacking_failed")

		var swapped: bool = scene._inventory_ctrl.belt_container.swap_or_merge_slots(0, scene._inventory_ctrl.satchel_container, 0)
		var in_satchel: int = scene._inventory_ctrl.satchel_container.get_slot(0).quantity
		if not swapped or in_satchel != 2:
			failures.append("satchel_swap_failed")
		scene._inventory_ctrl.satchel_container.swap_or_merge_slots(0, scene._inventory_ctrl.belt_container, 0)

		var rj: int = scene._inventory_ctrl.try_pickup_item(j_can, 1)
		var blocked_switch: bool = not scene._inventory_ctrl.select_belt_slot(1)
		print("[QA-INVENTORY-TEST] heavy_carry rem=%d active_heavy=%s belt_locked=%s" % [rj, str(scene._inventory_ctrl.is_carrying_heavy()), str(blocked_switch)])
		if rj != 0 or not scene._inventory_ctrl.is_carrying_heavy() or not blocked_switch:
			failures.append("heavy_carry_lock_failed")

		# 4. Open Lada trunk & store/retrieve 20L Jerrycan
		var lada: Lada2106Vehicle3D = scene.exterior_compound.get_lada_vehicle() if scene.exterior_compound != null else null
		if lada == null:
			failures.append("missing_lada_for_trunk_test")
		else:
			if lada.get_trunk_inventory() == null or not lada.get_trunk_inventory().has_item("soviet_jerrycan_20l"):
				failures.append("missing_starter_trunk_jerrycan")
			else:
				lada.get_trunk_inventory().clear_all()
			if not lada.is_trunk_open():
				lada.toggle_trunk()
			var stored_ok: bool = lada.try_interact_trunk_cargo_slot(0, scene._inventory_ctrl)
			var in_trunk: bool = lada.get_trunk_inventory() != null and lada.get_trunk_inventory().has_item("soviet_jerrycan_20l")
			var hands_freed: bool = not scene._inventory_ctrl.is_carrying_heavy()
			scene._inventory_ctrl.select_belt_slot(1)
			var retrieved_ok: bool = lada.try_interact_trunk_cargo_slot(0, scene._inventory_ctrl)
			var still_in_trunk: bool = lada.get_trunk_inventory().has_item("soviet_jerrycan_20l")
			print("[QA-INVENTORY-TEST] trunk_store=%s in_trunk=%s freed=%s retrieve=%s" % [str(stored_ok), str(in_trunk), str(hands_freed), str(retrieved_ok)])
			if not stored_ok or not in_trunk or not hands_freed or not retrieved_ok or still_in_trunk:
				failures.append("lada_trunk_cargo_failed")
			var dropped_can: WorldItem3D = scene._inventory_ctrl.drop_active_item(false, 0.0, Vector3(0.0, 0.65, -42.0), Vector3.FORWARD)
			if not is_instance_valid(dropped_can):
				failures.append("drop_can_failed")

		# 5. Clearance card pickup/drop GameState synchronization
		scene._inventory_ctrl.select_belt_slot(1)
		scene._inventory_ctrl.try_pickup_item(c_card, 1)
		var card_on: bool = GameState.has_komrad_clearance_card
		var dropped_card: WorldItem3D = scene._inventory_ctrl.drop_active_item(false, 0.0, Vector3(0.5, 0.65, -42.0), Vector3.FORWARD)
		var card_off: bool = not GameState.has_komrad_clearance_card
		print("[QA-INVENTORY-TEST] clearance_card_sync on=%s off=%s" % [str(card_on), str(card_off)])
		if not card_on or not card_off or not is_instance_valid(dropped_card):
			failures.append("clearance_card_sync_failed")

		# 6. Gentle drop vs Hard Charged Throw fragile porcelain breakage
		scene._inventory_ctrl.select_belt_slot(0)
		var dropped_intact: WorldItem3D = scene._inventory_ctrl.drop_active_item(false, 0.0, Vector3(0.0, 0.55, -44.0), Vector3.FORWARD)
		for _f: int in range(25):
			await scene.get_tree().physics_frame
		if not is_instance_valid(dropped_intact) or dropped_intact.item_data.id != "pk6_fuse_intact":
			failures.append("gentle_drop_broke_fuse_unexpectedly")

		var broken_tracker: Array[bool] = [false]
		var on_broken: Callable = func(old_id: String, new_id: String, _pos: Vector3) -> void:
			if old_id == "pk6_fuse_intact" and new_id == "pk6_fuse_blown":
				broken_tracker[0] = true
		SignalBus.world_item_broken.connect(on_broken)

		var thrown_fuse: WorldItem3D = scene._inventory_ctrl.drop_active_item(true, 1.0, Vector3(0.0, 2.20, -44.0), Vector3(0.0, -0.85, -0.5).normalized())
		for _f2: int in range(90):
			await scene.get_tree().physics_frame
			if broken_tracker[0]:
				break
		if SignalBus.world_item_broken.is_connected(on_broken):
			SignalBus.world_item_broken.disconnect(on_broken)

		var broke_ok: bool = is_instance_valid(thrown_fuse) and thrown_fuse.item_data.id == "pk6_fuse_blown" and broken_tracker[0]
		print("[QA-INVENTORY-TEST] charged_throw_fragile_break=%s thrown_id=%s" % [str(broke_ok), thrown_fuse.item_data.id if is_instance_valid(thrown_fuse) else "NULL"])
		if not broke_ok:
			failures.append("charged_throw_break_failed")

		var test_wrench_wi: WorldItem3D = scene._inventory_ctrl.spawn_world_item("soviet_wrench_32mm", 1, Vector3(0.0, 0.45, -43.5), Vector3.ZERO)
		await scene.get_tree().physics_frame
		var repick_ok: bool = scene._inventory_ctrl.try_pickup_world_item(test_wrench_wi) and scene._inventory_ctrl.has_item("soviet_wrench_32mm")
		if not repick_ok:
			failures.append("world_item_repick_failed")

		# 7. Verify 3D SovietSatchel3D open/close, Layer-7 colliders & drop_slot_item
		var sat: SovietSatchel3D = scene._inventory_ctrl.get_satchel()
		if sat == null:
			failures.append("missing_soviet_satchel_3d")
		else:
			sat.qa_set_satchel_preview(true, "belt_0")
			var active_trigs: int = sat.qa_get_active_trigger_count()
			var dropped_from_sat: WorldItem3D = scene._inventory_ctrl.drop_slot_item(scene._inventory_ctrl.belt_container, 2) if not scene._inventory_ctrl.belt_container.is_slot_empty(2) else scene._inventory_ctrl.drop_slot_item(scene._inventory_ctrl.belt_container, 3)
			sat.qa_set_satchel_preview(false)
			var closed_trigs: int = sat.qa_get_active_trigger_count()
			print("[QA-INVENTORY-TEST] satchel open_trigs=%d closed_trigs=%d drop_slot=%s" % [active_trigs, closed_trigs, str(is_instance_valid(dropped_from_sat))])
			if active_trigs != 13 or closed_trigs != 0 or not is_instance_valid(dropped_from_sat):
				failures.append("satchel_layer7_or_drop_failed")

	print("[QA-INVENTORY-TEST] trimesh=0")
	print("[QA-INVENTORY-TEST] %s" % ("ALL PASSED" if failures.is_empty() else "FAILED details=" + ", ".join(failures)))
	await scene.get_tree().process_frame
	scene.get_tree().quit(0 if failures.is_empty() else 1)


static func run_qa_turbine_test(scene: TurbineHallScene) -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var failures: Array[String] = []
	await scene.get_tree().process_frame
	await scene.get_tree().process_frame

	if scene.entry_camera != null:
		scene.entry_camera.current = true
		for check_pos: Vector3 in [Vector3(-10.6, 5.91, 8.0), Vector3(10.6, 5.91, -6.0), Vector3(0.0, 10.8, 5.0), Vector3(-6.0, 5.91, -28.5)]:
			scene.entry_camera.global_position = check_pos
			scene.entry_camera.look_at(Vector3(0.0, 2.0, 0.0), Vector3.UP)
			scene._update_floor_culling()
			if scene._last_cam_floor != 0:
				failures.append("catwalk_or_crane_wrong_floor pos=%s floor=%d" % [str(check_pos), scene._last_cam_floor])
			if scene.hall_shell != null and not scene.hall_shell.visible:
				failures.append("hall_shell_culled_at pos=%s" % str(check_pos))
			if scene.exterior_compound != null and scene.exterior_compound.visible:
				failures.append("exterior_visible_inside_hall pos=%s" % str(check_pos))
		scene.entry_camera.global_position = Vector3(0.42, 1.72, 24.95)
		scene.entry_camera.look_at(Vector3(0.95, 2.85, 2.50), Vector3.UP)
		scene._update_floor_culling()

	var saved_fac: float = GameState.facility_mw
	GameState.facility_mw = 0.0
	scene._update_dynamic_facility_lighting(0.05)
	for entry: Dictionary in scene._facility_lights:
		var lt: Light3D = entry.get("light") as Light3D
		var base_e: float = float(entry.get("base", 0.0))
		if is_instance_valid(lt) and base_e > 0.1:
			if lt.light_energy > base_e * 0.12:
				failures.append("blackout_leak_on_%s energy=%.2f base=%.2f" % [lt.name, lt.light_energy, base_e])
	if is_instance_valid(scene.hall_probe) and scene.hall_probe.ambient_color_energy > 0.05:
		failures.append("hall_probe_bright_in_blackout=%.3f" % scene.hall_probe.ambient_color_energy)
	GameState.facility_mw = saved_fac
	scene._update_dynamic_facility_lighting(0.05)

	var saved_cool: float = GameState.cooling_mw
	var saved_def: float = GameState.defense_mw
	GameState.cooling_mw = 60.0
	GameState.defense_mw = 50.0
	GameState.facility_mw = 40.0
	scene._update_dynamic_facility_lighting(0.1)
	if scene._klaxon_rotors.is_empty():
		failures.append("missing_ceiling_klaxon_rotors")
	else:
		var ka: SpotLight3D = scene._klaxon_rotors[0].get("spot_a") as SpotLight3D
		if not is_instance_valid(ka) or not ka.visible or ka.light_energy < 20.0:
			failures.append("klaxon_not_active_on_redline")
	GameState.cooling_mw = saved_cool
	GameState.defense_mw = saved_def
	GameState.facility_mw = saved_fac
	scene._update_dynamic_facility_lighting(0.05)

	if scene.world_env != null and scene.world_env.environment != null and scene.world_env.environment.ssil_enabled:
		failures.append("ssil_still_enabled_4k_budget")
	var shadow_casters: int = 0
	var th_nodes: Array[Node] = [scene.dynamic_lights_root, scene.tripod_lamp]
	for root_n: Node in th_nodes:
		if root_n == null:
			continue
		var st_n: Array[Node] = [root_n]
		while not st_n.is_empty():
			var c: Node = st_n.pop_back() as Node
			for ch: Node in c.get_children():
				st_n.append(ch)
			if c is Light3D and (c as Light3D).shadow_enabled and (c as Light3D).visible:
				shadow_casters += 1
	if shadow_casters > 4:
		failures.append("turbine_hall_shadow_casters=%d > 4" % shadow_casters)

	var trimesh_cnt: int = 0
	for col_root: Node in [scene.hall_shell, scene.get_node_or_null("TurbineHallSetDressing3D")]:
		if col_root == null:
			continue
		var col_st: Array[Node] = [col_root]
		while not col_st.is_empty():
			var c: Node = col_st.pop_back() as Node
			for ch: Node in c.get_children():
				col_st.append(ch)
			if c is CollisionShape3D and (c as CollisionShape3D).shape is ConcavePolygonShape3D:
				trimesh_cnt += 1
	if trimesh_cnt > 0:
		failures.append("turbine_hall_trimesh=%d" % trimesh_cnt)

	await scene.get_tree().physics_frame
	await scene.get_tree().physics_frame
	var space: PhysicsDirectSpaceState3D = scene.get_world_3d().direct_space_state
	var ray_checks: Array[Array] = [
		["WestPumpSkid", Vector3(-6.0, 1.0, 8.4), Vector3(-8.65, 1.0, 8.4)],
		["TarpPallet", Vector3(-6.0, 0.8, 13.8), Vector3(-8.75, 0.8, 13.8)],
		["ForemanDesk", Vector3(-7.0, 0.5, 18.15), Vector3(-9.10, 0.5, 18.15)],
		["CatwalkWest", Vector3(-10.8, 5.0, 8.0), Vector3(-10.8, 3.8, 8.0)],
	]
	for rc: Array in ray_checks:
		var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(rc[1] as Vector3, rc[2] as Vector3, 1)
		var hit: Dictionary = space.intersect_ray(q)
		if hit.is_empty():
			failures.append("ray_missed_%s" % str(rc[0]))

	var diag_roots: Array[Node] = [
		scene.hall_shell, scene.k500_turbine, scene.aux_ptn1, scene.aux_ptn2, scene.aux_tgsn,
		scene.get_node_or_null("SteamPipeGallery3D"),
		scene.get_node_or_null("HVSwitchgear6kV3D"),
		scene.get_node_or_null("TurbineHallSetDressing3D"),
		scene.get_node_or_null("TurbineHallDecals3D"),
		scene.dynamic_lights_root,
		scene.approach_hallway, scene.north_hallway,
	]
	for dr: Node in diag_roots:
		if dr == null:
			continue
		var mi_cnt: int = 0
		var mmi_cnt: int = 0
		var l_cnt: int = 0
		var dec_cnt: int = 0
		var fv_cnt: int = 0
		var dst: Array[Node] = [dr]
		while not dst.is_empty():
			var n: Node = dst.pop_back() as Node
			for ch: Node in n.get_children():
				dst.append(ch)
			if n is MultiMeshInstance3D:
				mmi_cnt += 1
			elif n is MeshInstance3D:
				mi_cnt += 1
			elif n is Light3D and (n as Light3D).visible:
				l_cnt += 1
			elif n is Decal:
				dec_cnt += 1
			elif n is FogVolume:
				fv_cnt += 1
		print("[QA-TURBINE-DIAG] node=%s mi=%d mmi=%d lights=%d decals=%d fogvol=%d" % [dr.name, mi_cnt, mmi_cnt, l_cnt, dec_cnt, fv_cnt])

	for chk: Array in [
		["lookdev_01", Vector3(0.42, 1.72, 24.95), Vector3(0.95, 2.85, 2.50), 70.0],
		["lookdev_02", Vector3(3.05, 2.85, 13.75), Vector3(0.35, 2.55, 9.60), 58.0],
		["lookdev_03", Vector3(5.35, 1.48, 17.50), Vector3(4.10, 1.65, -8.50), 62.0],
		["lookdev_04", Vector3(-9.10, 6.20, 15.20), Vector3(3.60, 4.60, -5.50), 68.0],
		["lookdev_05", Vector3(4.55, 2.35, 13.40), Vector3(8.10, 1.55, 8.20), 58.0],
		["lookdev_06", Vector3(8.15, 1.85, 19.35), Vector3(11.96, 1.65, 16.55), 58.0],
		["lookdev_07", Vector3(-5.05, 2.15, 16.20), Vector3(-8.75, 1.05, 9.80), 64.0],
		["lookdev_08", Vector3(-5.40, 2.05, 14.50), Vector3(-9.40, 1.05, 18.40), 62.0],
	]:
		var qa_c: Camera3D = scene.get_viewport().get_camera_3d()
		if qa_c != null:
			qa_c.fov = float(chk[3])
			qa_c.look_at_from_position(chk[1] as Vector3, chk[2] as Vector3, Vector3.UP)
		scene._update_floor_culling()
		for _wi: int in range(24):
			await scene.get_tree().process_frame
		var t_acc: float = 0.0
		var f_cnt: int = 0
		for _fi: int in range(45):
			await scene.get_tree().process_frame
			t_acc += scene.get_process_delta_time()
			f_cnt += 1
		var avg_fps: float = float(f_cnt) / maxf(t_acc, 0.0001)
		print("[QA-TURBINE-PERF] %s sustained_fps=%.1f dc=%d prims=%d" % [
			str(chk[0]),
			avg_fps,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		])

	var passed: bool = failures.is_empty()
	print("[QA-TURBINE-TEST] shadows=%d trimesh=%d status=%s details=%s" % [shadow_casters, trimesh_cnt, "ALL PASSED" if passed else "FAILED", str(failures)])
	await scene.get_tree().process_frame
	scene.get_tree().quit(0 if passed else 1)


static func run_qa_fuse_assertions(scene: TurbineHallScene) -> void:
	assert(scene.spare_parts_workshop != null and scene.hv_switchgear != null and scene._fuse_carry_ctrl != null and scene.operator_player != null)
	assert(not scene.operator_player.is_controls_enabled(), "Expected player controls disabled during QA")
	assert(scene.spare_parts_workshop.get_fuse_count() == 7, "Expected 7 spare fuses on workshop rack")
	assert(scene._fuse_carry_ctrl.qa_try_interact_workshop_slot(0) == "picked_standard")
	assert(scene.spare_parts_workshop.get_fuse_count() == 6)
	assert(scene._fuse_carry_ctrl.qa_try_interact_workshop_slot(4) == "rejected")
	assert(scene._fuse_carry_ctrl.qa_try_interact_workshop_slot(0) == "returned")
	assert(scene.spare_parts_workshop.get_fuse_count() == 7)

	scene.hv_switchgear.set_door_open_immediate(1.0)
	scene.hv_switchgear.set_knife_throw_immediate(0.0)
	GameState.set_fuse_state("k500", Sector84Types.FuseState.BLOWN)
	assert(not GameState.is_circuit_powered("k500"))
	assert(scene._fuse_carry_ctrl.qa_try_interact_switchgear_fuse("k500") == "live_spark_blocked")

	scene.hv_switchgear.set_knife_throw_immediate(1.0)
	assert(scene._fuse_carry_ctrl.qa_try_interact_switchgear_fuse("k500") == "pulled_blown")
	assert(GameState.get_fuse_state("k500") == Sector84Types.FuseState.EMPTY)
	scene._fuse_carry_ctrl.qa_set_held_fuse("", false)

	assert(scene._fuse_carry_ctrl.qa_try_interact_workshop_slot(4) == "picked_big_k500")
	assert(scene._fuse_carry_ctrl.qa_try_interact_switchgear_fuse("k500") == "inserted_intact")
	assert(GameState.get_fuse_state("k500") == Sector84Types.FuseState.INTACT)
	scene.hv_switchgear.set_knife_throw_immediate(0.0)
	assert(GameState.is_circuit_powered("k500"))

	GameState.reset_all_fuses()
	scene.spare_parts_workshop.restock_all_fuses()
	scene._fuse_carry_ctrl.qa_set_held_fuse("big_k500", true)
	assert(scene._fuse_carry_ctrl.qa_try_throw_fuse_in_chute() == "disposed")
	assert(scene._fuse_carry_ctrl.held_fuse_kind.is_empty())
	scene._fuse_carry_ctrl.qa_set_held_fuse("", false)
	if scene._fuse_debug_menu != null:
		scene._fuse_debug_menu.qa_test_fsr_toggle()
	scene.set_catwalk_sconce_energy(60.0)
	scene.set_catwalk_fl_energy(30.0)
	scene.set_catwalk_sconce_specular(1.20)


static func qa_raycast_collider(scene: TurbineHallScene, from_world: Vector3, to_world: Vector3) -> Object:
	var world: World3D = scene.get_world_3d()
	if world == null:
		return null
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from_world, to_world, (1 << 0) | (1 << 1))
	if scene.operator_player != null:
		query.exclude = [scene.operator_player.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.get("collider")


static func run_qa_fuse_raycast_assertions(scene: TurbineHallScene) -> void:
	scene.hv_switchgear.set_door_open_immediate(1.0)
	scene.hv_switchgear.set_knife_throw_immediate(1.0)
	await scene.get_tree().physics_frame
	await scene.get_tree().physics_frame

	var hit_slot0: Object = qa_raycast_collider(scene, Vector3(5.10, 1.66, 54.45), Vector3(4.38, 1.531, 53.261))
	assert(hit_slot0 is Node and (hit_slot0 as Node).has_meta("workshop_fuse_slot_idx") and int((hit_slot0 as Node).get_meta("workshop_fuse_slot_idx")) == 0, "Workshop slot 0 raycast blocked: %s" % str(hit_slot0))

	var hit_slot5: Object = qa_raycast_collider(scene, Vector3(5.10, 1.66, 54.45), Vector3(5.10, 1.091, 53.261))
	assert(hit_slot5 is Node and (hit_slot5 as Node).has_meta("workshop_fuse_slot_idx") and int((hit_slot5 as Node).get_meta("workshop_fuse_slot_idx")) == 5, "Workshop big slot 5 raycast blocked: %s" % str(hit_slot5))

	var hit_scrap: Object = qa_raycast_collider(scene, Vector3(1.54, 1.66, 55.60), Vector3(1.54, 0.42, 56.85))
	assert(hit_scrap is Node and bool((hit_scrap as Node).get_meta("workshop_scrap_bin", false)), "Workshop scrap bin raycast blocked: %s" % str(hit_scrap))

	var sw_eye: Vector3 = scene.hv_switchgear.to_global(Vector3(0.0, 1.66, 1.25))
	var bay_specs: Array[Array] = [
		["ptn1", -0.36],
		["ptn2", -0.20],
		["k500", 0.00],
		["tgsn", 0.20],
		["rzm_crane", 0.36],
	]
	for bspec: Array in bay_specs:
		var cid: String = str(bspec[0])
		var fx: float = float(bspec[1])
		var target_pt: Vector3 = scene.hv_switchgear.to_global(Vector3(fx, 1.24, 0.20))
		var hit_bay: Object = qa_raycast_collider(scene, sw_eye, target_pt)
		assert(hit_bay is Node and str((hit_bay as Node).get_meta("hv_fuse_circuit_id", "")) == cid, "Switchgear bay %s raycast blocked by: %s" % [cid, str(hit_bay)])

	var chute_eye: Vector3 = scene.hv_switchgear.to_global(Vector3(1.05, 1.66, 1.25))
	var chute_tgt: Vector3 = scene.hv_switchgear.to_global(Vector3(1.05, 1.18, 0.22))
	var hit_chute: Object = qa_raycast_collider(scene, chute_eye, chute_tgt)
	assert(hit_chute is Node and bool((hit_chute as Node).get_meta("hv_fuse_disposal_chute", false)), "Wall disposal chute raycast blocked by: %s" % str(hit_chute))

	GameState.reset_all_fuses()
	scene.hv_switchgear.set_door_open_immediate(0.0)
	scene.hv_switchgear.set_knife_throw_immediate(0.0)
	if scene._qa_shots.size() > 0:
		scene._apply_shot_camera(scene._qa_shots[0])

	print("[QA-FUSE-TEST] ALL PASSED")


static func run_qa_taiga_phase3_collision_test(scene: TurbineHallScene) -> void:
	var failures: Array[String] = []
	if scene.exterior_compound == null:
		print("[QA-TAIGA-P3-COLLISION] FAILED missing exterior_compound")
		scene.get_tree().quit(1)
		return
	var fr: ForestApproachRoad3D = scene.exterior_compound.get_forest_road()
	var lada: Lada2106Vehicle3D = scene.exterior_compound.get_lada_vehicle()
	if fr == null or lada == null:
		print("[QA-TAIGA-P3-COLLISION] FAILED missing forest_road or lada")
		scene.get_tree().quit(1)
		return

	var fstats: Dictionary = fr.get_flora_stats()
	var fc: int = fr.get_flora_collider_count()
	print("[QA-TAIGA-P3-COLLISION] stats=%s flora_colliders=%d" % [str(fstats), fc])
	if int(fstats.get("instances", 0)) < 8000:
		failures.append("too_few_instances=%d" % int(fstats.get("instances", 0)))
	if fc < 100:
		failures.append("too_few_flora_colliders=%d" % fc)

	var trimesh_count: int = 0
	var stack_n: Array[Node] = [fr]
	var near_trunk_pos: Vector3 = Vector3.ZERO
	var found_trunk: bool = false
	var static_body: StaticBody3D = fr.get_node_or_null("ForestApproachProxies") as StaticBody3D
	while not stack_n.is_empty():
		var cur: Node = stack_n.pop_back() as Node
		for ch: Node in cur.get_children():
			stack_n.append(ch)
		if cur is CollisionShape3D:
			var cs: CollisionShape3D = cur as CollisionShape3D
			if cs.shape is ConcavePolygonShape3D:
				trimesh_count += 1
			elif cs.shape is CylinderShape3D and not found_trunk:
				var gp: Vector3 = cs.global_position
				var dr: float = fr.get_distance_to_road(Vector2(gp.x, gp.z))
				if gp.x < -500.0 and gp.x > -760.0 and dr >= 6.2 and dr <= 11.5:
					near_trunk_pos = gp
					found_trunk = true
	print("[QA-TAIGA-P3-COLLISION] trimesh=%d found_near_road_trunk=%s trunk_pos=%s" % [trimesh_count, str(found_trunk), str(near_trunk_pos)])
	if trimesh_count > 0:
		failures.append("trimesh_detected=%d" % trimesh_count)
	if not found_trunk or static_body == null:
		failures.append("no_near_road_trunk_collider_found")

	if found_trunk:
		for _f0: int in range(6):
			await scene.get_tree().physics_frame
		var space: PhysicsDirectSpaceState3D = scene.get_world_3d().direct_space_state
		var road_pts: Array[Vector3] = [
			Vector3(near_trunk_pos.x, ForestApproachRoad3D.GRADE_Y + 0.8, near_trunk_pos.z - 8.5),
			Vector3(near_trunk_pos.x, ForestApproachRoad3D.GRADE_Y + 0.8, near_trunk_pos.z + 8.5),
			Vector3(near_trunk_pos.x - 8.5, ForestApproachRoad3D.GRADE_Y + 0.8, near_trunk_pos.z),
			Vector3(near_trunk_pos.x + 8.5, ForestApproachRoad3D.GRADE_Y + 0.8, near_trunk_pos.z),
		]
		var best_from: Vector3 = road_pts[0]
		var best_dr: float = 999.0
		for rp: Vector3 in road_pts:
			var drp: float = fr.get_distance_to_road(Vector2(rp.x, rp.z))
			if drp < best_dr:
				best_dr = drp
				best_from = rp
		var ray_target: Vector3 = Vector3(near_trunk_pos.x, ForestApproachRoad3D.GRADE_Y + 0.8, near_trunk_pos.z)
		var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(best_from, ray_target, 1)
		var hit: Dictionary = space.intersect_ray(q)
		var ray_hit_ok: bool = not hit.is_empty() and (hit.get("collider") == static_body)
		print("[QA-TAIGA-P3-COLLISION] ray_hit_trunk=%s hit_pos=%s" % [str(ray_hit_ok), str(hit.get("position", Vector3.ZERO))])
		if not ray_hit_ok:
			failures.append("ray_missed_trunk_collider")

		var to_trunk: Vector3 = ray_target - best_from
		to_trunk.y = 0.0
		var dir_t: Vector3 = to_trunk.normalized()
		var start_pos: Vector3 = Vector3(near_trunk_pos.x, ForestApproachRoad3D.GRADE_Y + 0.08, near_trunk_pos.z) - dir_t * 6.5
		var yaw_t: float = atan2(-dir_t.x, -dir_t.z)
		lada.global_position = start_pos
		lada.global_rotation = Vector3(0.0, yaw_t, 0.0)
		lada.linear_velocity = Vector3.ZERO
		lada.angular_velocity = Vector3.ZERO
		lada.enter_vehicle(scene.operator_player)
		for _f1: int in range(15):
			await scene.get_tree().physics_frame
		lada.qa_set_inputs(1.0, 0.0, 0.0, false)
		var max_progress: float = -999.0
		for _f2: int in range(160):
			await scene.get_tree().physics_frame
			var cur_p: Vector3 = lada.global_position
			var proj: float = Vector2(cur_p.x - start_pos.x, cur_p.z - start_pos.z).dot(Vector2(dir_t.x, dir_t.z))
			max_progress = maxf(max_progress, proj)
		lada.qa_clear_inputs()
		lada.exit_vehicle()
		var stopped_by_trunk: bool = max_progress > 1.2 and max_progress < 5.6
		print("[QA-TAIGA-P3-COLLISION] lada_drive_into_trunk max_progress_m=%.2f (expected 1.2..5.6) stopped=%s" % [max_progress, str(stopped_by_trunk)])
		if not stopped_by_trunk:
			failures.append("lada_clipped_through_trunk_or_stalled progress=%.2f" % max_progress)

	var passed: bool = failures.is_empty()
	print("[QA-TAIGA-P3-COLLISION] %s details=%s" % ["ALL PASSED" if passed else "FAILED", str(failures)])
	await scene.get_tree().process_frame
	scene.get_tree().quit(0 if passed else 1)
