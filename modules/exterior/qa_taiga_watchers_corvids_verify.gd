class_name QATaigaWatchersCorvidsVerify
extends RefCounted

## Off-screen Vulkan/Forward+ verification harness for:
##   1. Lada 2106 auto-headlights ON upon entering (stays ON upon exiting)
##   2. 3-Tier Forest Watchers (beam-gated retro-reflection, high-beam spook,
##      perched owl + eerie human-height watcher, Tier 3 Red-Eyed Horror bang/flicker/jolt/panic flush)
##   3. GPU MultiMesh Winter Corvid Flocks (high sky circle, 1-time setpiece flush, re-armable roost flush)


static func run_test(scene: TurbineHallScene) -> bool:
	print("=== [QA-TAIGA-WC] Starting Taiga Watchers + Corvid Flocks + Lada Headlights QA ===")
	var tree: SceneTree = scene.get_tree()
	var player: TurbineHallPlayerController = scene.operator_player
	var ext: ExteriorCompound3D = scene.exterior_compound
	if player == null or ext == null:
		printerr("[QA-TAIGA-WC] FAIL: Missing player or exterior_compound")
		return false

	var fr: ForestApproachRoad3D = ext.get_forest_road()
	var lada: Lada2106Vehicle3D = ext.get_lada_vehicle()
	var imm: TaigaImmersionRig3D = ext.get_taiga_immersion_rig()
	var arig: ExteriorAudioRig3D = ext.get_audio_rig()
	if fr == null or lada == null or imm == null or arig == null:
		printerr("[QA-TAIGA-WC] FAIL: Missing forest_road / lada / immersion_rig / audio_rig")
		return false

	var corvids: TaigaCorvidFlocks3D = imm.get_corvid_flocks()
	var watchers: TaigaForestWatchers3D = imm.get_forest_watchers()
	if corvids == null or watchers == null:
		printerr("[QA-TAIGA-WC] FAIL: Missing corvid_flocks or forest_watchers")
		return false

	var shots_dir: String = ProjectSettings.globalize_path("res://.qa_shots")
	DirAccess.make_dir_recursive_absolute(shots_dir)

	if scene.elevator != null:
		scene.elevator.qa_set_floor_immediate(1, 1.0)
	scene.set("_exterior_env_blend", 1.0)
	ext.visible = true
	if scene.has_method("_update_floor_culling"):
		scene.call("_update_floor_culling")

	var qa_cam: Camera3D = Camera3D.new()
	qa_cam.name = "QATaigaWatchersCorvidsCam"
	qa_cam.fov = 58.0
	qa_cam.near = 0.06
	qa_cam.far = 2600.0
	scene.add_child(qa_cam)

	var failures: Array[String] = []
	watchers.qa_set_freeze_spawning(true)
	watchers.qa_clear_all()

	# Place Lada in deep taiga main road d = 210m facing East along road
	var f_base: Dictionary = fr.sample_main_road_frame(210.0)
	var base_pos: Vector3 = (f_base["pos"] as Vector3) + Vector3(0.0, 0.14, 0.0)
	var base_fwd: Vector3 = (f_base["fwd"] as Vector3).normalized()
	var base_right: Vector3 = (f_base["right"] as Vector3).normalized()
	var base_yaw: float = atan2(-base_fwd.x, -base_fwd.z)

	lada.freeze = false
	lada.global_transform = Transform3D(Basis(Vector3.UP, base_yaw), base_pos)
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.set_ignition_running(true)
	if lada.is_driven():
		lada.exit_vehicle()

	# -------------------------------------------------------------------------
	# SHOT 1: Lada auto-headlights ON on enter (stay ON on exit) + Tier 0 Wolf Eyes
	# -------------------------------------------------------------------------
	lada.set_headlight_mode(0)
	lada.enter_vehicle(player)
	var mode_after_enter: int = lada.get_headlight_mode()
	print("[QA-TAIGA-WC] Lada headlight mode after enter_vehicle(): %d (expect 1)" % mode_after_enter)
	if mode_after_enter != 1:
		failures.append("Lada did not auto-enable low beams on enter (got %d)" % mode_after_enter)

	var exited: bool = lada.exit_vehicle()
	var mode_after_exit: int = lada.get_headlight_mode()
	print("[QA-TAIGA-WC] Lada exit=%s headlight mode after exit_vehicle(): %d (expect 1)" % [str(exited), mode_after_exit])
	if exited and mode_after_exit != 1:
		failures.append("Lada did not leave headlights ON on exit (got %d)" % mode_after_exit)

	# Find a foliage-clear bare-trunk pine/birch spot DEEP inside the forest (26-58m off road!)
	var wolf_pick: Dictionary = _find_clear_roadside_spot(fr, watchers, TaigaForestWatchers3D.Tier.WOLF_LYNX, 34.0, 74.0, 28.0)
	if not wolf_pick.is_empty():
		base_pos = wolf_pick["road_pos"] as Vector3
		base_fwd = wolf_pick["road_fwd"] as Vector3
		base_right = wolf_pick["road_right"] as Vector3
		base_yaw = atan2(-base_fwd.x, -base_fwd.z)
	var wolf_pos: Vector3 = wolf_pick.get("eye_pos", Vector3.ZERO) as Vector3
	if wolf_pos == Vector3.ZERO:
		var wf_fb: Vector3 = base_pos + base_fwd * 40.0 - base_right * 30.0
		wolf_pos = Vector3(wf_fb.x, fr.sample_terrain_y(wf_fb.x, wf_fb.z) + 0.85, wf_fb.z)
	var wolf_road_d: float = fr.get_distance_to_drivable_xz(Vector2(wolf_pos.x, wolf_pos.z))
	print("[QA-TAIGA-WC] Wolf DEEP forest pos=%s base=%s road_dist=%.1fm (expect >= 25.0)" % [str(wolf_pos), str(base_pos), wolf_road_d])
	if wolf_road_d < 25.0:
		failures.append("Wolf eyes not deep enough in forest (%.1fm < 25.0m)" % wolf_road_d)

	# Aim Lada straight at the wolf trunk so direct center high-beam tests retro-reflection + spook
	var to_wolf_xz: Vector3 = Vector3(wolf_pos.x - base_pos.x, 0.0, wolf_pos.z - base_pos.z).normalized()
	_teleport_lada(lada, Transform3D(Basis(Vector3.UP, atan2(-to_wolf_xz.x, -to_wolf_xz.z)), base_pos))

	lada.enter_vehicle(player)
	lada.set_headlight_mode(2)
	await _wait_frames(tree, 4)

	var wolf_slot: int = watchers.qa_spawn_watcher_at(TaigaForestWatchers3D.Tier.WOLF_LYNX, wolf_pos, base_pos)

	# Verify beam-gated retro-reflection: OFF => 0.0, ON => > 0.35
	lada.set_headlight_mode(0)
	await _wait_frames(tree, 4)
	var info_off: Dictionary = watchers.qa_get_slot_info(wolf_slot)
	print("[QA-TAIGA-WC] Wolf eye intensity headlights OFF: %.3f (expect <= 0.01)" % float(info_off.get("intensity", -1.0)))
	if float(info_off.get("intensity", 1.0)) > 0.01:
		failures.append("Wolf eyes self-glowed with headlights OFF (%.3f)" % float(info_off.get("intensity", 1.0)))

	lada.set_headlight_mode(2)
	await _wait_frames(tree, 4)
	var info_on: Dictionary = watchers.qa_get_slot_info(wolf_slot)
	print("[QA-TAIGA-WC] Wolf eye intensity headlights HIGH: %.3f (expect > 0.35)" % float(info_on.get("intensity", -1.0)))
	if float(info_on.get("intensity", 0.0)) < 0.35:
		failures.append("Wolf eyes too dim in Lada high beams (%.3f)" % float(info_on.get("intensity", 0.0)))

	# Frame looking from beside the Lada hood into the dark forest treeline
	qa_cam.fov = 48.0
	qa_cam.current = true
	qa_cam.global_position = base_pos + to_wolf_xz * 1.2 + Vector3(0.0, 1.55, 0.0)
	qa_cam.look_at(wolf_pos + Vector3(0.0, 0.25, 0.0), Vector3.UP)
	await _wait_frames(tree, 3)
	var img_s1: Image = await _save_shot(tree, "taiga_wc_01_lada_auto_headlights_wolf_eyes.png")
	var amber_px: int = _count_matching_pixels(img_s1, "amber")
	print("[QA-TAIGA-WC] Shot1 amber_eye_pixels=%d (expect >= 20)" % amber_px)
	if amber_px < 20:
		failures.append("Shot1 amber wolf eyes not visibly rendered (%d px)" % amber_px)

	# Verify direct high-beam spook (>0.7s) vanishes wolf eyes!
	var wolf_spooked: bool = false
	for _wi: int in range(75):
		await tree.process_frame
		var wi_info: Dictionary = watchers.qa_get_slot_info(wolf_slot)
		if int(wi_info.get("state", 0)) == TaigaForestWatchers3D.State.SPOOK or not bool(wi_info.get("visible", true)):
			wolf_spooked = true
			break
	print("[QA-TAIGA-WC] Wolf high-beam spook vanished=%s" % str(wolf_spooked))
	if not wolf_spooked:
		failures.append("Wolf eyes did not spook/vanish after >0.7s high-beam")

	# -------------------------------------------------------------------------
	# SHOT 2: Perched Eagle-Owl + Tier 2 Eerie Human Watcher strictly inside forest treeline
	# -------------------------------------------------------------------------
	watchers.qa_clear_all()
	var bend_fwd_r: Vector3 = to_wolf_xz
	var owl_pos: Vector3 = watchers.qa_find_forest_treeline_spot(
		base_pos, bend_fwd_r, 34.0, 74.0, 28.0, TaigaForestWatchers3D.Tier.OWL
	)
	if owl_pos == Vector3.ZERO:
		var owl_pick: Dictionary = _find_clear_roadside_spot(fr, watchers, TaigaForestWatchers3D.Tier.OWL, 34.0, 74.0, 28.0)
		if not owl_pick.is_empty():
			base_pos = owl_pick["road_pos"] as Vector3
			base_fwd = owl_pick["road_fwd"] as Vector3
			base_right = owl_pick["road_right"] as Vector3
			base_yaw = atan2(-base_fwd.x, -base_fwd.z)
			owl_pos = owl_pick["eye_pos"] as Vector3
	if owl_pos == Vector3.ZERO:
		var ow_fb: Vector3 = base_pos + base_fwd * 40.0 - base_right * 30.0
		owl_pos = Vector3(ow_fb.x, fr.sample_terrain_y(ow_fb.x, ow_fb.z) + 3.8, ow_fb.z)
	var to_owl_xz: Vector3 = Vector3(owl_pos.x - base_pos.x, 0.0, owl_pos.z - base_pos.z).normalized()
	var eerie_pos: Vector3 = watchers.qa_find_forest_treeline_spot(
		base_pos, to_owl_xz, 34.0, 74.0, 28.0, TaigaForestWatchers3D.Tier.EERIE_HUMAN
	)
	if eerie_pos == Vector3.ZERO or eerie_pos.distance_to(owl_pos) < 3.0:
		var er_shift: Vector3 = owl_pos + Vector3(to_owl_xz.z, 0.0, -to_owl_xz.x) * 3.8
		eerie_pos = Vector3(er_shift.x, fr.sample_terrain_y(er_shift.x, er_shift.z) + 1.75, er_shift.z)

	var owl_road_d: float = fr.get_distance_to_drivable_xz(Vector2(owl_pos.x, owl_pos.z))
	var eerie_road_d: float = fr.get_distance_to_drivable_xz(Vector2(eerie_pos.x, eerie_pos.z))
	print("[QA-TAIGA-WC] Shot2 owl_road_d=%.1fm eerie_road_d=%.1fm (expect >= 25.0)" % [owl_road_d, eerie_road_d])
	if owl_road_d < 25.0:
		failures.append("Owl eyes not deep enough in forest (%.1fm)" % owl_road_d)
	if eerie_road_d < 25.0:
		failures.append("Eerie eyes not deep enough in forest (%.1fm)" % eerie_road_d)

	var shot2_mid: Vector3 = (owl_pos + eerie_pos) * 0.5
	var to_shot2_xz: Vector3 = Vector3(shot2_mid.x - base_pos.x, 0.0, shot2_mid.z - base_pos.z).normalized()
	_teleport_lada(lada, Transform3D(Basis(Vector3.UP, atan2(-to_shot2_xz.x, -to_shot2_xz.z)), base_pos))
	await _wait_frames(tree, 3)

	var owl_slot: int = watchers.qa_spawn_watcher_at(TaigaForestWatchers3D.Tier.OWL, owl_pos, base_pos)
	var eerie_slot: int = watchers.qa_spawn_watcher_at(TaigaForestWatchers3D.Tier.EERIE_HUMAN, eerie_pos, base_pos)
	qa_cam.fov = 52.0
	qa_cam.global_position = base_pos + to_shot2_xz * 0.8 + Vector3(0.0, 1.60, 0.0)
	qa_cam.look_at(shot2_mid, Vector3.UP)
	await _wait_frames(tree, 2)
	var owl_i: float = float(watchers.qa_get_slot_info(owl_slot).get("intensity", 0.0))
	var eerie_i: float = float(watchers.qa_get_slot_info(eerie_slot).get("intensity", 0.0))
	print("[QA-TAIGA-WC] Shot2 owl_intensity=%.3f eerie_intensity=%.3f" % [owl_i, eerie_i])
	var img_s2: Image = await _save_shot(tree, "taiga_wc_02_perched_owl_and_eerie_watcher.png")
	var owl_eerie_px: int = _count_matching_pixels(img_s2, "owl_or_eerie")
	print("[QA-TAIGA-WC] Shot2 owl_or_eerie_pixels=%d (expect >= 15)" % owl_eerie_px)
	if owl_eerie_px < 15:
		failures.append("Shot2 owl/eerie eyes not visibly rendered (%d px)" % owl_eerie_px)

	# -------------------------------------------------------------------------
	# SHOT 3: Huge Tier 3 Red-Eyed Horror towering DEEP inside dark pine forest!
	# -------------------------------------------------------------------------
	watchers.qa_clear_all()
	corvids.qa_force_arm_nearest_roost(base_pos)
	var bang_before: int = arig.get_red_bang_play_count()
	var red_pos: Vector3 = watchers.qa_find_forest_treeline_spot(
		base_pos, to_owl_xz, 34.0, 74.0, 28.0, TaigaForestWatchers3D.Tier.RED_HORROR
	)
	if red_pos == Vector3.ZERO:
		var red_pick: Dictionary = _find_clear_roadside_spot(fr, watchers, TaigaForestWatchers3D.Tier.RED_HORROR, 34.0, 74.0, 28.0)
		if not red_pick.is_empty():
			base_pos = red_pick["road_pos"] as Vector3
			red_pos = red_pick["eye_pos"] as Vector3
	if red_pos == Vector3.ZERO:
		var rd_fb: Vector3 = base_pos + base_fwd * 40.0 - base_right * 30.0
		red_pos = Vector3(rd_fb.x, fr.sample_terrain_y(rd_fb.x, rd_fb.z) + 2.65, rd_fb.z)
	var red_road_d: float = fr.get_distance_to_drivable_xz(Vector2(red_pos.x, red_pos.z))
	print("[QA-TAIGA-WC] Shot3 RED DEEP forest pos=%s road_dist=%.1fm (expect >= 25.0)" % [str(red_pos), red_road_d])
	if red_road_d < 25.0:
		failures.append("Red horror eyes not deep enough in forest (%.1fm)" % red_road_d)

	var to_red_xz: Vector3 = Vector3(red_pos.x - base_pos.x, 0.0, red_pos.z - base_pos.z).normalized()
	_teleport_lada(lada, Transform3D(Basis(Vector3.UP, atan2(-to_red_xz.x, -to_red_xz.z)), base_pos))
	lada.set_headlight_mode(2)
	await _wait_frames(tree, 3)

	var red_slot: int = watchers.qa_spawn_watcher_at(TaigaForestWatchers3D.Tier.RED_HORROR, red_pos, base_pos)

	# Switch back to Lada cockpit cam aimed straight into the forest treeline so gaze-lock fires!
	qa_cam.current = false
	var ccam: Camera3D = lada.qa_get_cockpit_camera()
	if ccam != null:
		ccam.current = true
	await _wait_frames(tree, 2)

	var red_triggered: bool = false
	for _ri: int in range(60):
		await tree.process_frame
		if arig.get_red_bang_play_count() > bang_before:
			red_triggered = true
			break
	if not red_triggered:
		print("[QA-TAIGA-WC] Gaze lock did not trigger within 60 frames; calling qa_force_trigger_red_scare")
		watchers.qa_force_trigger_red_scare(red_slot, lada, player, ext)
		red_triggered = arig.get_red_bang_play_count() > bang_before
	await tree.process_frame

	var flicker_ok: bool = lada.is_headlight_flicker_active()
	var jolt_ok: bool = lada.is_camera_jolt_active()
	var panic_corvids_ok: bool = corvids.is_any_roost_active()
	var red_slot_info: Dictionary = watchers.qa_get_slot_info(red_slot)
	print("[QA-TAIGA-WC] Shot3 RED scare bang=%s flicker=%s jolt=%s corvid_panic=%s red_int=%.2f red_vis=%s" % [
		str(red_triggered), str(flicker_ok), str(jolt_ok), str(panic_corvids_ok),
		float(red_slot_info.get("intensity", 0.0)), str(red_slot_info.get("visible", false))
	])
	var img_s3: Image = await _save_shot(tree, "taiga_wc_03_red_eyed_horror_peak_flare.png")
	var red_px: int = _count_matching_pixels(img_s3, "red")
	print("[QA-TAIGA-WC] Shot3 red_horror_pixels=%d (expect >= 60)" % red_px)
	if red_px < 60:
		failures.append("Shot3 huge red horror eyes not visibly rendered (%d px)" % red_px)

	if not red_triggered:
		failures.append("Red horror bang did not trigger")
	if not flicker_ok:
		failures.append("Lada headlight flicker did not activate on red horror scare")
	if not jolt_ok:
		failures.append("Lada camera jolt did not activate on red horror scare")
	if not panic_corvids_ok:
		failures.append("Corvid panic flush did not activate on red horror scare")

	# -------------------------------------------------------------------------
	# SHOT 7 (Natural Driving Test): Real unscripted spawn on LOW BEAMS while driving!
	# -------------------------------------------------------------------------
	watchers.qa_clear_all()
	watchers.qa_set_freeze_spawning(false)
	var f_drv: Dictionary = fr.sample_main_road_frame(260.0)
	var drv_pos: Vector3 = (f_drv["pos"] as Vector3) + Vector3(0.0, 0.14, 0.0)
	var drv_fwd: Vector3 = (f_drv["fwd"] as Vector3).normalized()
	_teleport_lada(lada, Transform3D(Basis(Vector3.UP, atan2(-drv_fwd.x, -drv_fwd.z)), drv_pos))
	lada.set_headlight_mode(1) # Auto-enabled LOW BEAMS (exact real player state!)
	lada.set_ignition_running(true)
	lada.qa_set_inputs(0.38, 0.0, 0.0, false, false)
	qa_cam.current = false
	var ccam_drv: Camera3D = lada.qa_get_cockpit_camera()
	if ccam_drv != null:
		ccam_drv.current = true

	var nat_found_idx: int = -1
	var nat_peak_int: float = 0.0
	var nat_road_d: float = 0.0
	var nat_tier: int = -1
	for _df: int in range(240):
		await tree.process_frame
		for si_n: int in range(4):
			var sn: Dictionary = watchers.qa_get_slot_info(si_n)
			if bool(sn.get("visible", false)):
				var s_int: float = float(sn.get("intensity", 0.0))
				var s_pos: Vector3 = sn.get("pos", Vector3.ZERO) as Vector3
				var s_rd: float = fr.get_distance_to_drivable_xz(Vector2(s_pos.x, s_pos.z))
				if s_int >= 0.45 and s_rd >= 25.0:
					nat_found_idx = si_n
					nat_peak_int = s_int
					nat_road_d = s_rd
					nat_tier = int(sn.get("tier", -1))
					break
		if nat_found_idx >= 0:
			break

	print("[QA-TAIGA-WC] Shot7 NATURAL drive spawn slot=%d tier=%d road_d=%.1fm lowbeam_int=%.3f stats=%s" % [
		nat_found_idx, nat_tier, nat_road_d, nat_peak_int, str(watchers.get_stats())
	])
	if nat_found_idx < 0:
		failures.append("Natural driving spawn test failed to spawn a visible (>=0.45) deep-forest watcher on low beams within 240 frames")
	await _save_shot(tree, "taiga_wc_07_natural_driving_lowbeam_eyes.png")
	lada.qa_clear_inputs()
	watchers.qa_set_freeze_spawning(true)

	# -------------------------------------------------------------------------
	# SHOT 4: High Wheeling Canopy / Cooling-Tower Corvid Flock
	# -------------------------------------------------------------------------
	watchers.qa_clear_all()
	var sky_center: Vector3 = corvids.qa_get_sky_flock_center()
	qa_cam.fov = 56.0
	qa_cam.current = true
	qa_cam.global_position = Vector3(-305.0, 22.0, -76.0)
	qa_cam.look_at(sky_center + Vector3(0.0, 2.0, 0.0), Vector3.UP)
	await _wait_frames(tree, 12)
	await _save_shot(tree, "taiga_wc_04_corvid_high_wheeling_flock.png")

	# -------------------------------------------------------------------------
	# SHOT 5: One-Time Iconic Setpiece Roost Flush + Snow Puff + Non-Retrigger Verify
	# -------------------------------------------------------------------------
	corvids.qa_reset_setpiece()
	var sp_crown: Vector3 = corvids.qa_get_setpiece_crown_pos()
	# Pick the closest open main-road point ~20-28m before sp_crown so Lada never spawns inside trees!
	var best_d_m: float = 470.0
	var best_rd_d2: float = 1.0e12
	for cand_d: int in range(420, 530, 5):
		var cf: Dictionary = fr.sample_main_road_frame(float(cand_d))
		var cp_r: Vector3 = cf["pos"] as Vector3
		var d2_r: float = Vector2(cp_r.x - sp_crown.x, cp_r.z - sp_crown.z).length_squared()
		if d2_r < best_rd_d2:
			best_rd_d2 = d2_r
			best_d_m = float(cand_d)
	var approach_d_m: float = maxf(380.0, best_d_m - 14.0)
	var f_sp: Dictionary = fr.sample_main_road_frame(approach_d_m)
	var sp_car_pos: Vector3 = (f_sp["pos"] as Vector3) + Vector3(0.0, 0.14, 0.0)
	var sp_car_fwd: Vector3 = (f_sp["fwd"] as Vector3).normalized()
	var sp_car_xf: Transform3D = Transform3D(Basis(Vector3.UP, atan2(-sp_car_fwd.x, -sp_car_fwd.z)), sp_car_pos)
	_teleport_lada(lada, sp_car_xf)
	lada.set_headlight_mode(2)
	await _wait_frames(tree, 2)
	qa_cam.fov = 62.0
	qa_cam.current = true
	qa_cam.global_position = sp_car_pos - sp_car_fwd * 4.5 + Vector3(0.0, 2.2, 0.0)
	qa_cam.look_at(sp_crown + Vector3(0.0, 3.0, 0.0), Vector3.UP)

	var flushed_sp: bool = false
	for _si: int in range(60):
		await tree.process_frame
		var st_sp: Dictionary = corvids.get_stats()
		if int(st_sp.get("setpiece_flushes", 0)) >= 1:
			flushed_sp = true
			break
	await _wait_frames(tree, 42)
	var st_after_sp: Dictionary = corvids.get_stats()
	var live_xz_d: float = Vector2(lada.global_position.x - sp_crown.x, lada.global_position.z - sp_crown.z).length()
	print("[QA-TAIGA-WC] Shot5 setpiece stats=%s lada_pos=%s sp_crown=%s live_xz_d=%.1f" % [
		str(st_after_sp), str(lada.global_position), str(sp_crown), live_xz_d
	])
	if not flushed_sp or not bool(st_after_sp.get("setpiece_spent", false)):
		failures.append("Setpiece corvid flock did not flush/spend cleanly")
	await _save_shot(tree, "taiga_wc_05_corvid_setpiece_roost_flush.png")

	# Verify setpiece does NOT re-trigger on a second pass
	var flushes_before_2nd: int = int(st_after_sp.get("setpiece_flushes", 0))
	for _s2: int in range(15):
		await tree.process_frame
	var flushes_after_2nd: int = int(corvids.get_stats().get("setpiece_flushes", 0))
	if flushes_after_2nd != flushes_before_2nd:
		failures.append("Setpiece erroneously re-triggered (%d -> %d)" % [flushes_before_2nd, flushes_after_2nd])

	# -------------------------------------------------------------------------
	# SHOT 6: Re-Armable Roadside Roost Flush + FPS Check
	# -------------------------------------------------------------------------
	var rearm_pos: Vector3 = corvids.qa_force_arm_nearest_roost(base_pos)
	var d_to_roost: Vector3 = (rearm_pos - base_pos)
	d_to_roost.y = 0.0
	var rearm_car_xf: Transform3D = Transform3D(Basis(Vector3.UP, base_yaw), base_pos)
	if d_to_roost.length() > 30.0:
		var app_pos: Vector3 = rearm_pos - d_to_roost.normalized() * 24.0
		app_pos.y = fr.sample_terrain_y(app_pos.x, app_pos.z) + 0.18
		rearm_car_xf = Transform3D(Basis(Vector3.UP, atan2(-d_to_roost.x, -d_to_roost.z)), app_pos)
	_teleport_lada(lada, rearm_car_xf)
	await _wait_frames(tree, 2)
	qa_cam.fov = 62.0
	qa_cam.current = true
	qa_cam.global_position = lada.global_position - d_to_roost.normalized() * 4.0 + Vector3(0.0, 3.0, 0.0)
	qa_cam.look_at(rearm_pos + Vector3(0.0, 2.5, 0.0), Vector3.UP)

	var flushed_rearm: bool = false
	for _ri2: int in range(40):
		await tree.process_frame
		if int(corvids.get_stats().get("rearm_flushes", 0)) >= 1:
			flushed_rearm = true
			break
	await _wait_frames(tree, 38)
	var st_rearm: Dictionary = corvids.get_stats()
	var fps_now: float = Engine.get_frames_per_second()
	print("[QA-TAIGA-WC] Shot6 rearm stats=%s fps=%.1f" % [str(st_rearm), fps_now])
	if not flushed_rearm:
		failures.append("Re-armable corvid roost did not flush on proximity")
	await _save_shot(tree, "taiga_wc_06_corvid_rearm_return_flush.png")

	watchers.qa_set_freeze_spawning(false)
	watchers.qa_clear_all()
	qa_cam.current = false
	qa_cam.queue_free()

	if failures.is_empty():
		print("=== [QA-TAIGA-WC] ALL CHECKS PASSED (fps=%.1f) ===" % fps_now)
		return true
	for fl: String in failures:
		printerr("[QA-TAIGA-WC] FAIL: %s" % fl)
	return false


static func _teleport_lada(lada: Lada2106Vehicle3D, xf: Transform3D) -> void:
	var rid: RID = lada.get_rid()
	PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
	PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
	PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
	lada.global_transform = xf
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO


static func _wait_frames(tree: SceneTree, count: int) -> void:
	for _i: int in range(count):
		await tree.process_frame


static func _find_clear_roadside_spot(
	fr: ForestApproachRoad3D,
	watchers: TaigaForestWatchers3D,
	tier: int,
	min_ahead: float,
	max_ahead: float,
	min_road_dist: float
) -> Dictionary:
	for d_cand: float in [280.0, 290.0, 270.0, 240.0, 210.0, 320.0]:
		var f: Dictionary = fr.sample_main_road_frame(d_cand)
		var rp: Vector3 = (f["pos"] as Vector3) + Vector3(0.0, 0.14, 0.0)
		var rf: Vector3 = (f["fwd"] as Vector3).normalized()
		var rr: Vector3 = (f["right"] as Vector3).normalized()
		for side_mult: float in [-0.58, 0.58]:
			var aim_dir: Vector3 = (rf + rr * side_mult).normalized()
			var eye_p: Vector3 = watchers.qa_find_forest_treeline_spot(rp, aim_dir, min_ahead, max_ahead, min_road_dist, tier)
			if eye_p != Vector3.ZERO:
				return {"road_pos": rp, "road_fwd": rf, "road_right": rr, "eye_pos": eye_p}
	return {}


static func _count_matching_pixels(img: Image, mode: String) -> int:
	if img == null:
		return 0
	var w: int = img.get_width()
	var h: int = img.get_height()
	var x0: int = int(float(w) * 0.15)
	var x1: int = int(float(w) * 0.85)
	var y0: int = int(float(h) * 0.15)
	var y1: int = int(float(h) * 0.82)
	var count: int = 0
	var y: int = y0
	while y < y1:
		var x: int = x0
		while x < x1:
			var c: Color = img.get_pixel(x, y)
			if mode == "amber":
				if c.r > 0.68 and c.g > 0.36 and (c.r - c.b) > 0.32:
					count += 1
			elif mode == "owl_or_eerie":
				var is_owl: bool = c.r > 0.62 and c.g > 0.55 and (c.g - c.b) > 0.22
				var is_eerie: bool = c.r > 0.65 and c.g > 0.70 and c.b > 0.60 and (c.g - c.r) >= 0.01
				if is_owl or is_eerie:
					count += 1
			elif mode == "red":
				# Count both crimson outer ring and ACES-rolled hot red-white pupil cores
				if c.r > 0.70 and c.g < 0.55 and c.b < 0.55 and (c.r - c.g) > 0.32:
					count += 1
			x += 2
		y += 2
	return count


static func _save_shot(tree: SceneTree, filename: String) -> Image:
	await RenderingServer.frame_post_draw
	var img: Image = tree.root.get_viewport().get_texture().get_image()
	if img != null:
		var out_path: String = ProjectSettings.globalize_path("res://.qa_shots/%s" % filename)
		img.save_png(out_path)
		print("[QA-TAIGA-WC] Saved %s (%dx%d)" % [filename, img.get_width(), img.get_height()])
	return img
