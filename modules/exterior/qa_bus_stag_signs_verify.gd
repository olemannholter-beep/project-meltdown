class_name QABusStagSignsVerify
extends RefCounted

## Lightweight off-screen Vulkan/Forward+ verification harness for:
##   1. One-shot bus-stop Siberian stag jump & road crossing (Leap + Gallop, North -> South,
##      peak jump height >= 0.85m, zero shelter snag, strictly does NOT re-trigger on 2nd pass)
##   2. Clear illuminated GOST Power Plant (NPP-4) directional signage from spawn to KPP-1.


static func run_test(scene: TurbineHallScene) -> bool:
	print("=== [QA-BUS-STAG-SIGNS] Starting Bus-Stop Stag Crossing + Power Plant Signage QA ===")
	var tree: SceneTree = scene.get_tree()
	var player: TurbineHallPlayerController = scene.operator_player
	var ext: ExteriorCompound3D = scene.exterior_compound
	if player == null or ext == null:
		printerr("[QA-BUS-STAG-SIGNS] FAIL: Missing player or exterior_compound")
		return false

	var fr: ForestApproachRoad3D = ext.get_forest_road()
	var lada: Lada2106Vehicle3D = ext.get_lada_vehicle()
	if fr == null or lada == null:
		printerr("[QA-BUS-STAG-SIGNS] FAIL: Missing forest_road or lada")
		return false
	var herd: SiberianTaigaStagHerd3D = fr.get_stag_herd()
	var signs: SovietRoadSigns3D = fr.get_road_signs()
	if herd == null or signs == null:
		printerr("[QA-BUS-STAG-SIGNS] FAIL: Missing stag_herd or road_signs")
		return false

	var shots_dir: String = ProjectSettings.globalize_path("res://.qa_shots")
	DirAccess.make_dir_recursive_absolute(shots_dir)

	if scene.elevator != null:
		scene.elevator.qa_set_floor_immediate(1, 1.0)
	scene.set("_exterior_env_blend", 1.0)
	ext.visible = true
	if scene.has_method("_update_floor_culling"):
		scene.call("_update_floor_culling")

	herd.set_qa_camera_calm(false)
	herd.set_tracked_vehicle(lada)
	herd.qa_reset_bus_stop_crossing()

	var qa_cam: Camera3D = Camera3D.new()
	qa_cam.name = "QABusStagSignsCam"
	qa_cam.fov = 56.0
	qa_cam.near = 0.06
	qa_cam.far = 950.0
	scene.add_child(qa_cam)

	var failures: Array[String] = []

	# Position Lada approaching bus stop at d = 270m, facing East toward d = 336.5m
	var f_start: Dictionary = fr.sample_main_road_frame(270.0)
	var start_pos: Vector3 = (f_start["pos"] as Vector3) + Vector3(0.0, 0.14, 0.0)
	var start_fwd: Vector3 = (f_start["fwd"] as Vector3).normalized()
	var start_yaw: float = atan2(-start_fwd.x, -start_fwd.z)

	lada.freeze = false
	lada.global_transform = Transform3D(Basis(Vector3.UP, start_yaw), start_pos)
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.set_headlight_mode(2)
	lada.set_ignition_running(true)
	lada.enter_vehicle(player)
	lada.qa_set_inputs(0.65, 0.0, 0.0, false, false)

	var info0: Dictionary = herd.qa_get_bus_stop_crosser_info()
	var c_pos: Vector3 = info0.get("frame_pos", Vector3.ZERO) as Vector3
	var c_fwd: Vector3 = info0.get("frame_fwd", Vector3.RIGHT) as Vector3
	var c_right: Vector3 = info0.get("frame_right", Vector3(0.0, 0.0, 1.0)) as Vector3
	print("[QA-BUS-STAG-SIGNS] crossing_frame pos=%s fwd=%s right=%s" % [str(c_pos), str(c_fwd), str(c_right)])

	var triggered: bool = false
	var captured_cockpit: bool = false
	var captured_side: bool = false
	var captured_cleared: bool = false
	var max_rel_y: float = 0.0
	var start_lat: float = float(info0.get("lat_from_road", -12.5))
	var end_lat: float = start_lat

	for step_i: int in range(600):
		await tree.process_frame
		var info: Dictionary = herd.qa_get_bus_stop_crosser_info()
		var ph: int = int(info.get("phase", -1))
		var rel_y: float = float(info.get("rel_y", 0.0))
		var peak_y: float = float(info.get("peak_rel_y", 0.0))
		var stag_pos: Vector3 = info.get("pos", Vector3.ZERO) as Vector3
		var lat_now: float = float(info.get("lat_from_road", 0.0))
		max_rel_y = maxf(max_rel_y, maxf(rel_y, peak_y))
		end_lat = lat_now

		if bool(info.get("triggered", false)) and not triggered:
			triggered = true
			print("[QA-BUS-STAG-SIGNS] TRIGGERED at step=%d lada_pos=%s stag_pos=%s" % [step_i, str(lada.global_position), str(stag_pos)])

		# Shot 1: Cockpit view during first leap (Phase 1, near apex) or road gallop (Phase 2)
		if triggered and not captured_cockpit and ((ph == 1 and rel_y >= 0.72) or ph == 2):
			captured_cockpit = true
			print("[QA-BUS-STAG-SIGNS] Shot1 cockpit leap phase=%d rel_y=%.2f clip=%s lada_d=%.1f lat=%.2f" % [ph, rel_y, str(info.get("clip", "")), lada.global_position.distance_to(c_pos), lat_now])
			await _save_shot(tree, "bus_stag_01_cockpit_leap.png")

		# Shot 2: Side/3-4 close-up during Phase 1/2/3 crossing showing Leap/Gallop silhouette & leg pose
		if captured_cockpit and not captured_side and ((ph == 2 and lat_now > -0.5) or (ph == 3 and rel_y >= 0.55)):
			captured_side = true
			var side_cam_pos: Vector3 = c_pos - c_fwd * 9.5 - c_right * 1.8 + Vector3(0.0, 2.05, 0.0)
			qa_cam.fov = 50.0
			qa_cam.current = true
			qa_cam.global_position = side_cam_pos
			qa_cam.look_at(stag_pos + Vector3(0.0, 1.05, 0.0), Vector3.UP)
			print("[QA-BUS-STAG-SIGNS] Shot2 side crossing phase=%d rel_y=%.2f clip=%s lat=%.2f" % [ph, rel_y, str(info.get("clip", "")), lat_now])
			await _wait_frames(tree, 3)
			await _save_shot(tree, "bus_stag_02_road_crossing.png")
			qa_cam.current = false
			if lada.has_method("_activate_cockpit_camera"):
				lada.call("_activate_cockpit_camera")

		if bool(info.get("completed", false)):
			if not captured_cleared:
				captured_cleared = true
				var clr_cam_pos: Vector3 = c_pos - c_fwd * 18.0 + c_right * 1.5 + Vector3(0.0, 2.45, 0.0)
				qa_cam.fov = 56.0
				qa_cam.current = true
				qa_cam.global_position = clr_cam_pos
				qa_cam.look_at(c_pos + c_right * 9.5 + c_fwd * 4.0 + Vector3(0.0, 1.25, 0.0), Vector3.UP)
				print("[QA-BUS-STAG-SIGNS] Shot3 cleared_to_woods end_lat=%.2f max_rel_y=%.2f" % [end_lat, max_rel_y])
				await _wait_frames(tree, 4)
				await _save_shot(tree, "bus_stag_03_cleared_to_woods.png")
			break

	# Fallback Shot 2 if Phase 2/3 was fast
	if triggered and not captured_side:
		var info_fb: Dictionary = herd.qa_get_bus_stop_crosser_info()
		var stag_fb: Vector3 = info_fb.get("pos", c_pos) as Vector3
		qa_cam.fov = 50.0
		qa_cam.current = true
		qa_cam.global_position = c_pos - c_fwd * 11.5 - c_right * 1.2 + Vector3(0.0, 2.25, 0.0)
		qa_cam.look_at(stag_fb + Vector3(0.0, 1.15, 0.0), Vector3.UP)
		await _wait_frames(tree, 3)
		await _save_shot(tree, "bus_stag_02_road_crossing.png")
		captured_side = true

	var info_after_1: Dictionary = herd.qa_get_bus_stop_crosser_info()
	if not triggered:
		failures.append("bus_stop_stag_did_not_trigger")
	if max_rel_y < 0.85:
		failures.append("bus_stop_stag_peak_jump_too_low=%.2f" % max_rel_y)
	if end_lat < 14.0 or start_lat > -8.0:
		failures.append("bus_stop_stag_crossing_span_bad start=%.2f end=%.2f" % [start_lat, end_lat])
	if not bool(info_after_1.get("completed", false)):
		failures.append("bus_stop_stag_did_not_complete phase=%d" % int(info_after_1.get("phase", -1)))

	# 2nd Pass: Verify one-shot behavior — driving past again MUST NOT re-trigger
	var pos_after_pass1: Vector3 = info_after_1.get("pos", Vector3.ZERO) as Vector3
	var phase_after_pass1: int = int(info_after_1.get("phase", -1))
	lada.global_transform = Transform3D(Basis(Vector3.UP, start_yaw), start_pos)
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.qa_set_inputs(0.65, 0.0, 0.0, false, false)
	var retriggered: bool = false
	for _s2: int in range(180):
		await tree.process_frame
		var info2: Dictionary = herd.qa_get_bus_stop_crosser_info()
		if int(info2.get("state", -1)) == SiberianTaigaStagHerd3D.StagState.CROSSING_ACTIVE:
			retriggered = true
			break
		if int(info2.get("phase", -1)) != phase_after_pass1:
			retriggered = true
			break
	if retriggered:
		failures.append("bus_stop_stag_retriggered_on_second_pass")
	print("[QA-BUS-STAG-SIGNS] 2nd_pass_retriggered=%s pos_after_p1=%s max_rel_y=%.2f" % [str(retriggered), str(pos_after_pass1), max_rel_y])

	# Cleanly exit vehicle and capture crisp shots of new Power Plant directional signage
	lada.qa_set_inputs(0.0, 0.0, 1.0, false, false)
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.exit_vehicle_for_warp()
	player.set_controls_enabled(false)

	var by_id: Dictionary = {}
	for t: Dictionary in signs.get_qa_shot_targets():
		by_id[str(t["id"])] = t

	var sign_shots: Array[Array] = [
		["power_signs_01_spawn_exit.png", "Dir_SpawnExit_EB", 5.8, -0.45, 0.08],
		["power_signs_02_fork_guidance.png", "Dir_NorthLoopFork_EB", 5.6, -0.35, 0.08],
		["power_signs_03_bus_stop_ahead.png", "Dir_BusStopPast_EB", 5.8, -0.40, 0.08],
		["power_signs_04_kpp_final.png", "Dir_KPPFinal_EB", 5.6, -0.30, 0.08],
	]
	qa_cam.fov = 52.0
	qa_cam.current = true
	for sp: Array in sign_shots:
		var fname: String = str(sp[0])
		var tid: String = str(sp[1])
		var dist: float = float(sp[2])
		var side_off: float = float(sp[3])
		var y_off: float = float(sp[4])
		var entry: Dictionary = by_id.get(tid, {}) as Dictionary
		if entry.is_empty():
			failures.append("missing_sign_target=%s" % tid)
			continue
		var fpos: Vector3 = entry["face_pos"] as Vector3
		var fwd: Vector3 = (entry["forward"] as Vector3).normalized()
		var right: Vector3 = fwd.cross(Vector3.UP).normalized()
		qa_cam.global_position = fpos + fwd * dist + right * side_off + Vector3(0.0, y_off, 0.0)
		qa_cam.look_at(fpos + Vector3(0.0, -0.08, 0.0), Vector3.UP)
		await _wait_frames(tree, 5)
		await _save_shot(tree, fname)

	print("[QA-BUS-STAG-SIGNS] sign_count=%d stag_count=%d failures=%s" % [signs.get_qa_shot_targets().size(), herd.get_stag_count(), str(failures)])
	qa_cam.queue_free()
	return failures.is_empty()


static func _wait_frames(tree: SceneTree, count: int) -> void:
	for _i: int in range(count):
		await tree.process_frame


static func _save_shot(tree: SceneTree, filename: String) -> void:
	await RenderingServer.frame_post_draw
	var vp: Viewport = tree.root
	if vp == null:
		return
	var img: Image = vp.get_texture().get_image()
	if img != null:
		var out_path: String = ProjectSettings.globalize_path("res://.qa_shots/" + filename)
		img.save_png(out_path)
		print("[QA-BUS-STAG-SIGNS] SAVED %s (%dx%d)" % [filename, img.get_width(), img.get_height()])
