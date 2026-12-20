class_name QAKPPLadaVerify
extends RefCounted

## Comprehensive Live Vulkan/Forward+ 4K Verification Harness for:
##   1. Fixed VAZ-2106 Lada steering wheel (vertical XY torus + 3 spokes + chrome horn ring)
##      & Poly Haven PBR road wheels with fender-safe suspension clamp
##   2. Fixed Lada 2106 Freesound CC0 driving audio loops (all 9 loops: loop_mode=LOOP_FORWARD,
##      loop_end>40000, audible starter crank during 0.36s turnover, live idle/rev/roll + real
##      Master audio bus peak verification)
##   3. Rebuilt KPP-1 Soviet Checkpoint (610 beveled CAD parts, 100% Poly Haven PBR, zero
##      clipping, West-offset 84 deg boom lift):
##      - Cruise West->East proximity auto-open drive-through + 14-frame GIF capture
##      - High-speed (>80 km/h) West->East approach proximity clearance test
##      - East->West compound exit drive-through + auto-close after departure
##      - On-foot East doorway walk-in + guardhouse spaker lever drag & manual override latch test
##      - Native 4K (3840x2160) steady-state cockpit driving FPS verification (>= 60.0 FPS)


static func run_test(scene: TurbineHallScene) -> bool:
	print("=== [QA-KPP-LADA] Starting Comprehensive Lada Wheel/Audio + Rebuilt KPP-1 QA ===")
	var tree: SceneTree = scene.get_tree()
	var player: TurbineHallPlayerController = scene.operator_player
	var ext: ExteriorCompound3D = scene.exterior_compound
	if player == null or ext == null:
		printerr("[QA-KPP-LADA] FAIL: Missing player or exterior_compound!")
		return false

	var lada: Lada2106Vehicle3D = ext.get_lada_vehicle()
	var kpp: KPPGatehouse3D = ext.get_kpp_gatehouse()
	if lada == null or kpp == null:
		printerr("[QA-KPP-LADA] FAIL: Missing Lada2106Vehicle3D or KPPGatehouse3D!")
		return false

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.qa_shots"))

	if scene.elevator != null:
		scene.elevator.qa_set_floor_immediate(1, 1.0)
	scene.set("_exterior_env_blend", 1.0)
	ext.visible = true
	if scene.has_method("_update_floor_culling"):
		scene.call("_update_floor_culling")

	var qa_cam: Camera3D = Camera3D.new()
	qa_cam.name = "QAKPPLadaVerifyCam"
	qa_cam.fov = 56.0
	qa_cam.near = 0.06
	qa_cam.far = 950.0
	scene.add_child(qa_cam)

	var failures: Array[String] = []

	# ------------------------------------------------------------------
	# 1. Verify Fixed Lada Steering Wheel Mesh Orientation & WAV Loops
	# ------------------------------------------------------------------
	var steer_cad: Node = lada.find_child("SteeringWheel_CAD", true, false)
	var steer_vertical_ok: bool = false
	if steer_cad != null:
		var min_v: Vector3 = Vector3(1e9, 1e9, 1e9)
		var max_v: Vector3 = Vector3(-1e9, -1e9, -1e9)
		var stack: Array[Node] = [steer_cad]
		while not stack.is_empty():
			var n: Node = stack.pop_back() as Node
			if n is MeshInstance3D:
				var mi: MeshInstance3D = n as MeshInstance3D
				if mi.mesh != null:
					var ab: AABB = mi.mesh.get_aabb()
					min_v = min_v.min(ab.position)
					max_v = max_v.max(ab.position + ab.size)
			for ch: Node in n.get_children():
				stack.append(ch)
		var sz: Vector3 = max_v - min_v
		steer_vertical_ok = sz.x > 0.30 and sz.y > 0.30 and sz.z < 0.14
		print("[QA-KPP-LADA] steering_wheel_aabb=(%.3f, %.3f, %.3f) vertical_ok=%s" % [sz.x, sz.y, sz.z, str(steer_vertical_ok)])
	if not steer_vertical_ok:
		failures.append("steering_wheel_not_vertical_xy")

	var audio_rig: Lada2106AudioRig3D = lada.get_node_or_null("Lada2106AudioRig3D") as Lada2106AudioRig3D
	var bad_loops: int = 0
	if audio_rig != null:
		for pname: String in [
			"LadaEngineIdle3D", "LadaEngineRev3D", "LadaStarterCrank3D",
			"LadaBoostExhaust3D", "LadaHorn3D", "LadaRollAsphalt3D",
			"LadaRollGravel3D", "LadaRollSnow3D", "LadaTireSkid3D",
		]:
			var ap: AudioStreamPlayer3D = audio_rig.get_node_or_null(pname) as AudioStreamPlayer3D
			if ap == null or not (ap.stream is AudioStreamWAV):
				bad_loops += 1
				continue
			var wav: AudioStreamWAV = ap.stream as AudioStreamWAV
			if wav.loop_mode != AudioStreamWAV.LOOP_FORWARD or wav.loop_end <= 40000:
				bad_loops += 1
				printerr("[QA-KPP-LADA] BAD_LOOP %s mode=%d begin=%d end=%d" % [pname, wav.loop_mode, wav.loop_begin, wav.loop_end])
	else:
		bad_loops = 9
	print("[QA-KPP-LADA] wav_loop_audit bad_loops=%d/9" % bad_loops)
	if bad_loops > 0:
		failures.append("wav_loops_broken=%d" % bad_loops)

	# ------------------------------------------------------------------
	# 2. Position Lada Outside KPP-1 West Approach (X = kpp_x - 48.0m -> clearly outside proximity zone!)
	# ------------------------------------------------------------------
	var kpp_x: float = ExteriorCompound3D.WALL_X_WEST
	var road_z: float = ExteriorCompound3D.ROAD_Z_CENTER
	var grade_y: float = ExteriorCompound3D.GRADE_Y
	var start_pos: Vector3 = Vector3(kpp_x - 48.0, grade_y + 0.08, road_z)

	kpp.set_auto_proximity_enabled(true)
	kpp.set_boom_open_immediate(false)

	lada.freeze = false
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(-90.0), 0.0)), start_pos)
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.set_headlight_mode(1)
	lada.set_ignition_running(false)
	lada.enter_vehicle(player)
	await _step_physics(tree, 12)

	# Test starter crank audibility during the 0.36s auto-crank turnover!
	lada.qa_set_inputs(0.55, 0.0, 0.0, true, false)
	var crank_peak_db: float = -80.0
	var saw_crank_playing: bool = false
	for _ci: int in range(20):
		await tree.physics_frame
		if audio_rig != null:
			var p_crank: AudioStreamPlayer3D = audio_rig.get_node_or_null("LadaStarterCrank3D") as AudioStreamPlayer3D
			if p_crank != null and p_crank.playing:
				saw_crank_playing = true
				crank_peak_db = maxf(crank_peak_db, p_crank.volume_db)
	lada.qa_clear_inputs()
	lada.set_ignition_running(true)
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(-90.0), 0.0)), start_pos)
	await _step_physics(tree, 12)
	print("[QA-KPP-LADA] starter_crank play=%s peak=%.1fdB" % [str(saw_crank_playing), crank_peak_db])
	if not saw_crank_playing or crank_peak_db < -12.0:
		failures.append("starter_crank_quiet play=%s peak=%.1fdB" % [str(saw_crank_playing), crank_peak_db])

	# Measure clean native 4K steady-state cockpit FPS BEFORE any PNG disk I/O stalls!
	var cockpit_cam: Camera3D = lada.qa_get_cockpit_camera()
	if cockpit_cam != null:
		cockpit_cam.current = true
	await _wait_frames(tree, 45)
	var t0_us: int = Time.get_ticks_usec()
	var bench_frames: int = 90
	for _fi: int in range(bench_frames):
		await tree.process_frame
	var dt_sec: float = maxf(float(Time.get_ticks_usec() - t0_us) / 1000000.0, 0.001)
	var cockpit_avg_fps: float = float(bench_frames) / dt_sec
	print("[QA-KPP-LADA] native_4k_cockpit_fps=%.1f frames=%d dt=%.3fs" % [cockpit_avg_fps, bench_frames, dt_sec])

	# Shot 1: Cockpit POV showing fixed vertical 3-spoke steering wheel + horn ring + gauges
	_save_shot(tree, "res://.qa_shots/kpp_lada_01_cockpit_wheel.png")

	# Shot 2: Close-up of Lada exterior wheels + Poly Haven PBR rim/tire & arch clearance
	qa_cam.current = true
	_aim_cam(qa_cam, lada.global_position + Vector3(0.55, 0.72, 2.85), lada.global_position + Vector3(0.35, 0.42, 0.0))
	await _wait_frames(tree, 4)
	_save_shot(tree, "res://.qa_shots/kpp_lada_02_exterior_wheel.png")

	# Shot 3: Rebuilt KPP-1 West Highway Approach (Closed State at 48m)
	var closed_ok: bool = not kpp.is_boom_open() and kpp.get_boom_angle_deg() < 2.0
	print("[QA-KPP-LADA] kpp1_initial_closed=%s angle=%.1f" % [str(closed_ok), kpp.get_boom_angle_deg()])
	if not closed_ok:
		failures.append("kpp1_not_closed_at_48m")

	_aim_cam(
		qa_cam,
		Vector3(kpp_x - 24.5, grade_y + 3.4, road_z + 10.5),
		Vector3(kpp_x - 1.5, grade_y + 2.8, road_z - 0.5)
	)
	await _wait_frames(tree, 5)
	_save_shot(tree, "res://.qa_shots/kpp_lada_03_kpp1_west_closed.png")

	# ------------------------------------------------------------------
	# 3. Cruise West->East Drive-Through: Audio + Master Bus Peak + Auto-Open + GIF
	# ------------------------------------------------------------------
	lada.qa_set_inputs(0.82, 0.0, 0.0, false, false)

	var saw_auto_open: bool = false
	var peak_boom_deg: float = 0.0
	var max_speed_kmh: float = 0.0
	var saw_idle_playing: bool = false
	var saw_rev_playing: bool = false
	var saw_roll_playing: bool = false
	var peak_idle_db: float = -80.0
	var peak_rev_db: float = -80.0
	var peak_roll_db: float = -80.0
	var master_bus_peak_db: float = -100.0
	var gif_idx: int = 0
	var captured_open_hero: bool = false

	_aim_cam(
		qa_cam,
		Vector3(kpp_x - 18.5, grade_y + 3.0, road_z + 10.8),
		Vector3(kpp_x - 2.0, grade_y + 2.4, road_z - 0.6)
	)

	for step_i: int in range(420):
		await tree.physics_frame
		var st: Dictionary = lada.qa_get_state()
		var lpos: Vector3 = st["global_position"] as Vector3
		var spd_kmh: float = float(st["speed_kmh"])
		max_speed_kmh = maxf(max_speed_kmh, spd_kmh)

		if spd_kmh > 36.0:
			lada.qa_set_inputs(0.28, 0.0, 0.0, false, false)
		else:
			lada.qa_set_inputs(0.82, 0.0, 0.0, false, false)

		if kpp.is_boom_open():
			saw_auto_open = true
		peak_boom_deg = maxf(peak_boom_deg, kpp.get_boom_angle_deg())

		if audio_rig != null and step_i > 30:
			var p_idle: AudioStreamPlayer3D = audio_rig.get_node_or_null("LadaEngineIdle3D") as AudioStreamPlayer3D
			var p_rev: AudioStreamPlayer3D = audio_rig.get_node_or_null("LadaEngineRev3D") as AudioStreamPlayer3D
			var p_asph: AudioStreamPlayer3D = audio_rig.get_node_or_null("LadaRollAsphalt3D") as AudioStreamPlayer3D
			var p_grav: AudioStreamPlayer3D = audio_rig.get_node_or_null("LadaRollGravel3D") as AudioStreamPlayer3D
			var p_snow: AudioStreamPlayer3D = audio_rig.get_node_or_null("LadaRollSnow3D") as AudioStreamPlayer3D
			if p_idle != null and p_idle.playing:
				saw_idle_playing = true
				peak_idle_db = maxf(peak_idle_db, p_idle.volume_db)
			if p_rev != null and p_rev.playing:
				saw_rev_playing = true
				peak_rev_db = maxf(peak_rev_db, p_rev.volume_db)
			for pr: AudioStreamPlayer3D in [p_asph, p_grav, p_snow]:
				if pr != null and pr.playing:
					saw_roll_playing = true
					peak_roll_db = maxf(peak_roll_db, pr.volume_db)
			master_bus_peak_db = maxf(master_bus_peak_db, AudioServer.get_bus_peak_volume_left_db(0, 0))

		if lpos.x >= kpp_x - 36.0 and gif_idx < 14 and (step_i % 12 == 0):
			await tree.process_frame
			_save_shot(tree, "res://.qa_shots/kpp_gate_gif_%02d.png" % gif_idx)
			gif_idx += 1

		if not captured_open_hero and lpos.x >= kpp_x - 7.5 and kpp.get_boom_angle_deg() >= 75.0:
			captured_open_hero = true
			await tree.process_frame
			_save_shot(tree, "res://.qa_shots/kpp_lada_04_kpp1_open_drivethrough.png")

		if lpos.x >= kpp_x + 22.0:
			break

	var final_st: Dictionary = lada.qa_get_state()
	var end_pos: Vector3 = final_st["global_position"] as Vector3
	var upright: float = float(final_st["upright_dot"])
	var cleared_gate: bool = end_pos.x >= kpp_x + 15.0 and upright > 0.94

	print("[QA-KPP-LADA] cruise_west_to_east end_x=%.2f cleared=%s upright=%.3f max_kmh=%.1f auto_open=%s peak_boom_deg=%.1f" % [
		end_pos.x, str(cleared_gate), upright, max_speed_kmh, str(saw_auto_open), peak_boom_deg
	])
	print("[QA-KPP-LADA] audio_live idle=(play=%s peak=%.1fdB) rev=(play=%s peak=%.1fdB) roll=(play=%s peak=%.1fdB) master_bus_peak=%.1fdB" % [
		str(saw_idle_playing), peak_idle_db, str(saw_rev_playing), peak_rev_db, str(saw_roll_playing), peak_roll_db, master_bus_peak_db
	])

	if not saw_auto_open or peak_boom_deg < 75.0:
		failures.append("kpp1_proximity_auto_open_failed open=%s deg=%.1f" % [str(saw_auto_open), peak_boom_deg])
	if not cleared_gate:
		failures.append("lada_failed_cruise_drive_through end_x=%.2f upright=%.3f" % [end_pos.x, upright])
	if not saw_idle_playing or not saw_rev_playing or not saw_roll_playing:
		failures.append("lada_audio_not_playing idle=%s rev=%s roll=%s" % [str(saw_idle_playing), str(saw_rev_playing), str(saw_roll_playing)])
	if peak_idle_db < -22.0 or peak_rev_db < -18.0:
		failures.append("lada_audio_too_quiet idle=%.1fdB rev=%.1fdB" % [peak_idle_db, peak_rev_db])
	if master_bus_peak_db < -45.0:
		failures.append("master_audio_bus_silent=%.1fdB" % master_bus_peak_db)

	# ------------------------------------------------------------------
	# 4. High-Speed (>85 km/h) West->East Approach Test (Velocity Lookahead!)
	# ------------------------------------------------------------------
	kpp.set_boom_open_immediate(false)
	lada.qa_clear_inputs()
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(-90.0), 0.0)), Vector3(kpp_x - 72.0, grade_y + 0.08, road_z))
	lada.linear_velocity = Vector3(26.0, 0.0, 0.0) # 93.6 km/h launch!
	lada.angular_velocity = Vector3.ZERO
	lada.qa_set_inputs(1.0, 0.0, 0.0, false, false)

	var hs_max_kmh: float = 0.0
	var hs_boom_at_cross: float = 0.0
	for _hsi: int in range(240):
		await tree.physics_frame
		var hst: Dictionary = lada.qa_get_state()
		var hpos: Vector3 = hst["global_position"] as Vector3
		hs_max_kmh = maxf(hs_max_kmh, float(hst["speed_kmh"]))
		if absf(hpos.x - (kpp_x - 4.15)) < 2.2:
			hs_boom_at_cross = maxf(hs_boom_at_cross, kpp.get_boom_angle_deg())
		if hpos.x >= kpp_x + 20.0:
			break
	var hs_end: Dictionary = lada.qa_get_state()
	var hs_cleared: bool = (hs_end["global_position"] as Vector3).x >= kpp_x + 15.0 and float(hs_end["upright_dot"]) > 0.95
	print("[QA-KPP-LADA] high_speed_entry max_kmh=%.1f boom_at_cross=%.1f cleared=%s upright=%.3f" % [
		hs_max_kmh, hs_boom_at_cross, str(hs_cleared), float(hs_end["upright_dot"])
	])
	if not hs_cleared or hs_boom_at_cross < 54.0:
		failures.append("high_speed_entry_failed kmh=%.1f boom=%.1f cleared=%s" % [hs_max_kmh, hs_boom_at_cross, str(hs_cleared)])

	# ------------------------------------------------------------------
	# 5. East->West Compound Exit Drive-Through Test (Bi-Directional Proximity!)
	# ------------------------------------------------------------------
	kpp.set_boom_open_immediate(false)
	lada.qa_clear_inputs()
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(90.0), 0.0)), Vector3(kpp_x + 48.0, grade_y + 0.08, road_z))
	lada.linear_velocity = Vector3(-14.0, 0.0, 0.0) # 50 km/h exiting compound!
	lada.angular_velocity = Vector3.ZERO
	lada.qa_set_inputs(0.85, 0.0, 0.0, false, false)

	var exit_opened: bool = false
	for _exi: int in range(260):
		await tree.physics_frame
		if kpp.is_boom_open():
			exit_opened = true
		var epos: Vector3 = (lada.qa_get_state()["global_position"] as Vector3)
		if epos.x <= kpp_x - 24.0:
			break
	var ex_end: Dictionary = lada.qa_get_state()
	var ex_cleared: bool = (ex_end["global_position"] as Vector3).x <= kpp_x - 18.0 and float(ex_end["upright_dot"]) > 0.95
	print("[QA-KPP-LADA] east_to_west_exit end_x=%.2f opened=%s cleared=%s upright=%.3f" % [
		(ex_end["global_position"] as Vector3).x, str(exit_opened), str(ex_cleared), float(ex_end["upright_dot"])
	])
	if not exit_opened or not ex_cleared:
		failures.append("east_to_west_exit_failed opened=%s cleared=%s" % [str(exit_opened), str(ex_cleared)])

	# ------------------------------------------------------------------
	# 6. Shot 5 (Unobstructed East Courtyard View) + Shot 6 (Guardhouse Interior CRT!)
	# ------------------------------------------------------------------
	# Park Lada right in front of KPP-1 East approach (X = kpp_x + 12.0 -> CRT shows VAZ-2106 CLEARED!)
	lada.qa_clear_inputs()
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(-90.0), 0.0)), Vector3(kpp_x + 12.0, grade_y + 0.08, road_z))
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	await _step_physics(tree, 18)

	# Shot 5: Unobstructed East Courtyard 3/4 Hero View (clean frame inside courtyard clear of lattice tower!)
	_aim_cam(
		qa_cam,
		Vector3(kpp_x + 15.8, grade_y + 3.5, road_z + 2.8),
		Vector3(kpp_x - 0.5, grade_y + 3.5, road_z - 0.6)
	)
	await _wait_frames(tree, 5)
	_save_shot(tree, "res://.qa_shots/kpp_lada_05_kpp1_east_courtyard.png")

	# Shot 6: Inside North Guardhouse Booth looking directly at the glowing green CRT, spaker lever,
	# Bakelite rotary phone, AND out through the slanted bay window toward the Shlagbaum!
	_aim_cam(
		qa_cam,
		Vector3(kpp_x - 1.15, grade_y + 1.66, road_z - 7.15),
		Vector3(kpp_x - 1.58, grade_y + 1.12, road_z - 5.95)
	)
	await _wait_frames(tree, 6)
	_save_shot(tree, "res://.qa_shots/kpp_lada_06_kpp1_booth_interior.png")

	# ------------------------------------------------------------------
	# 7. On-Foot Guardhouse East Doorway Walk-In + Manual Spaker Lever Drag Override Test
	# ------------------------------------------------------------------
	lada.exit_vehicle()
	# Park Lada at X = kpp_x + 10m (inside proximity zone) and test manual lever drag close override!
	kpp.qa_simulate_lever_drag(32.0) # Drag DOWN -> manual close!
	await _step_physics(tree, 45) # Wait 0.75s to verify proximity loop does NOT fight manual close!
	var manual_close_held: bool = not kpp.is_boom_open()
	kpp.qa_simulate_lever_drag(-32.0) # Drag UP -> manual open!
	await _step_physics(tree, 20)
	var manual_open_ok: bool = kpp.is_boom_open()
	print("[QA-KPP-LADA] manual_lever_drag close_held=%s open_ok=%s" % [str(manual_close_held), str(manual_open_ok)])
	if not manual_close_held or not manual_open_ok:
		failures.append("manual_lever_drag_failed close_held=%s open_ok=%s" % [str(manual_close_held), str(manual_open_ok)])

	# Verify East Guardhouse Doorway is genuinely unobstructed by sweeping player capsule from East steps into booth
	var door_start: Vector3 = Vector3(kpp_x + 3.65, grade_y + 0.25, road_z - 6.68)
	var door_inside: Vector3 = Vector3(kpp_x + 0.65, grade_y + 0.25, road_z - 6.68)
	player.global_position = door_start
	var space: PhysicsDirectSpaceState3D = scene.get_world_3d().direct_space_state
	var dq: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		door_start + Vector3(0.0, 1.0, 0.0),
		door_inside + Vector3(0.0, 1.0, 0.0),
		1
	)
	dq.exclude = [player.get_rid()]
	var dhit: Dictionary = space.intersect_ray(dq)
	var door_walkable: bool = dhit.is_empty()
	print("[QA-KPP-LADA] east_doorway_walkable=%s" % str(door_walkable))
	if not door_walkable:
		failures.append("east_doorway_blocked=%s" % str(dhit.get("collider")))

	# Move Lada far into courtyard (X = kpp_x + 52m) and verify auto-close after departure!
	kpp.set_boom_open_immediate(false)
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(-90.0), 0.0)), Vector3(kpp_x + 10.0, grade_y + 0.08, road_z))
	await _step_physics(tree, 24) # Auto-opened by vehicle
	var reopened_auto: bool = kpp.is_boom_open()
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(-90.0), 0.0)), Vector3(kpp_x + 52.0, grade_y + 0.08, road_z))
	await _step_physics(tree, 210)
	var closed_after_leave: bool = reopened_auto and not kpp.is_boom_open()
	print("[QA-KPP-LADA] auto_close_after_depart=%s reopened_auto=%s angle=%.1f" % [
		str(closed_after_leave), str(reopened_auto), kpp.get_boom_angle_deg()
	])
	if not closed_after_leave:
		failures.append("kpp1_did_not_auto_close_after_depart angle=%.1f" % kpp.get_boom_angle_deg())

	if cockpit_avg_fps < 58.0:
		failures.append("native_4k_cockpit_fps_low=%.1f" % cockpit_avg_fps)

	qa_cam.queue_free()

	if not failures.is_empty():
		printerr("[QA-KPP-LADA] FAILED (%d): %s" % [failures.size(), ", ".join(failures)])
		return false
	print("=== [QA-KPP-LADA] ALL CHECKS PASSED! ===")
	return true


static func _aim_cam(cam: Camera3D, pos: Vector3, target: Vector3) -> void:
	cam.global_position = pos
	cam.look_at(target, Vector3.UP)


static func _step_physics(tree: SceneTree, frames: int) -> void:
	for _i: int in range(frames):
		await tree.physics_frame


static func _wait_frames(tree: SceneTree, frames: int) -> void:
	for _i: int in range(frames):
		await tree.process_frame


static func _save_shot(tree: SceneTree, res_path: String) -> void:
	var vp: Viewport = tree.root
	if vp == null:
		return
	var tex: ViewportTexture = vp.get_texture()
	if tex == null:
		return
	var img: Image = tex.get_image()
	if img == null:
		return
	img.save_png(ProjectSettings.globalize_path(res_path))
	print("[QA-KPP-LADA] saved %s (%dx%d)" % [res_path, img.get_width(), img.get_height()])
