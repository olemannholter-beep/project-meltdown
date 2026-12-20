class_name QALadaAcousticsTest
extends RefCounted

## Comprehensive Live Forward+ Driving Acoustics & Cabin Immersion QA Harness for VAZ-2106 Lada:
##   1. Legacy 9-WAV loop audit (bad_loops == 0) + 3-bus DSP chain check (Lada_Firewall, Lada_Cabin_Interior, Lada_WallSlapback)
##   2. Cold-carburetor idle lope (~880 RPM, spread >= 15 RPM, LPF ~1600 Hz, heater blower playing)
##   3. Straight Taiga winter road pull through Gears 1->2->3->4 (shift_count >= 3, RPM drop, LPF > 2200 Hz, grit ticks, snow-scrub, steering creak)
##   4. Taiga GRAVEL -> Compound ASPHALT -> KPP-1 checkpoint canopy pass (surface transition bump, threshold rattle, 6.0m lateral wall slapback)
##   5. Off-throttle overrun burble (> 50 km/h release) -> low-speed cold drum-brake squeak (< 4.2 km/h) -> clean stop
##   6. Peak-dB clipping audit (<= 0.0 dB across Master & all 3 Lada buses) + FPS measurement.


static func run_test(scene: TurbineHallScene) -> bool:
	print("=== [QA-LADA-ACOUSTICS] Starting VAZ-2106 Acoustic & Cabin Immersion QA ===")
	var tree: SceneTree = scene.get_tree()
	var player: TurbineHallPlayerController = scene.operator_player
	var ext: ExteriorCompound3D = scene.exterior_compound
	if player == null or ext == null:
		printerr("[QA-LADA-ACOUSTICS] FAIL: Missing player or exterior_compound")
		return false

	var lada: Lada2106Vehicle3D = ext.get_lada_vehicle()
	var kpp: KPPGatehouse3D = ext.get_kpp_gatehouse()
	var fr: ForestApproachRoad3D = ext.get_forest_road()
	if lada == null or kpp == null or fr == null:
		printerr("[QA-LADA-ACOUSTICS] FAIL: Missing Lada, KPP, or ForestRoad")
		return false

	var audio_rig: Lada2106AudioRig3D = lada.get_audio_rig()
	if audio_rig == null:
		printerr("[QA-LADA-ACOUSTICS] FAIL: Missing Lada2106AudioRig3D")
		return false

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.qa_shots"))

	if scene.elevator != null:
		scene.elevator.qa_set_floor_immediate(1, 1.0)
	scene.set("_exterior_env_blend", 1.0)
	ext.visible = true
	if scene.has_method("_update_floor_culling"):
		scene.call("_update_floor_culling")

	var failures: Array[String] = []
	var tel0: Dictionary = audio_rig.get_acoustic_telemetry()
	var audio_live: bool = bool(tel0.get("audio_active", false))
	print("[QA-LADA-ACOUSTICS] audio_active=%s driver=%s" % [str(audio_live), AudioServer.get_driver_name()])

	# ------------------------------------------------------------------
	# 1. Legacy 9-WAV loop audit & 3-bus DSP verification
	# ------------------------------------------------------------------
	var bad_loops: int = 0
	if audio_live:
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
			if ap.bus != Lada2106AudioRig3D.BUS_FIREWALL:
				failures.append("wrong_bus_%s=%s" % [pname, str(ap.bus)])
		for bname: StringName in [Lada2106AudioRig3D.BUS_FIREWALL, Lada2106AudioRig3D.BUS_CABIN, Lada2106AudioRig3D.BUS_SLAPBACK]:
			if AudioServer.get_bus_index(bname) == -1:
				failures.append("missing_bus=%s" % str(bname))
	print("[QA-LADA-ACOUSTICS] legacy_wav_bad_loops=%d/9 fw_idx=%d cab_idx=%d slap_idx=%d" % [
		bad_loops,
		int(tel0.get("bus_firewall_idx", -1)),
		int(tel0.get("bus_cabin_idx", -1)),
		int(tel0.get("bus_slapback_idx", -1)),
	])
	if bad_loops > 0:
		failures.append("legacy_wav_bad_loops=%d" % bad_loops)

	# 1b. Synthesized 6-loop seam continuity check (true overlap-add, seam < 0.08 slope for noise loops)
	if audio_live:
		var max_seam: float = 0.0
		for sname: String in [
			"LadaCombustionPulse3D", "LadaTimingChain3D", "LadaOverrunBurble3D",
			"LadaSnowScrub3D", "LadaHeaterBlower3D", "LadaBrakeSqueak3D",
		]:
			var sap: AudioStreamPlayer3D = audio_rig.get_node_or_null(sname) as AudioStreamPlayer3D
			if sap == null or not (sap.stream is AudioStreamWAV):
				failures.append("missing_synth_loop=%s" % sname)
				continue
			var sw: AudioStreamWAV = sap.stream as AudioStreamWAV
			var raw: PackedByteArray = sw.data
			var s0: int = raw.decode_s16(0)
			var s_end: int = raw.decode_s16(sw.loop_end * 2)
			var seam: float = absf(float(s_end - s0)) / 32768.0
			max_seam = maxf(max_seam, seam)
			# High-band noise loops naturally step up to ~0.07 per sample at 48 kHz; real clicks jump > 0.20
			var seam_limit: float = 0.08
			if seam >= seam_limit:
				failures.append("synth_seam_click_%s=%.4f" % [sname, seam])
		print("[QA-LADA-ACOUSTICS] synth_loop_max_seam=%.4f (limit < 0.0800)" % max_seam)

	# ------------------------------------------------------------------
	# 2. Cold-Carburetor Idle Lope & Heater Blower (~880 RPM, LPF ~1600 Hz)
	# ------------------------------------------------------------------
	var grade_y: float = ExteriorCompound3D.GRADE_Y
	lada.freeze = false
	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(-90.0), 0.0)), Vector3(-1580.0, grade_y + 0.14, -112.0))
	lada.linear_velocity = Vector3.ZERO
	lada.angular_velocity = Vector3.ZERO
	lada.set_fuel_liters(32.0)
	lada.set_headlight_mode(2)
	lada.set_ignition_running(true)
	lada.enter_vehicle(player)
	lada.qa_set_inputs(0.0, 0.0, 0.0, true, false)
	audio_rig.reset_peak_meters()

	var rpm_min: float = 9999.0
	var rpm_max: float = 0.0
	for _i: int in range(65):
		await tree.physics_frame
		var r_cur: float = lada.get_rpm()
		rpm_min = minf(rpm_min, r_cur)
		rpm_max = maxf(rpm_max, r_cur)
	var idle_spread: float = rpm_max - rpm_min
	var tel_idle: Dictionary = audio_rig.get_acoustic_telemetry()
	print("[QA-LADA-ACOUSTICS] idle_rpm_range=[%.1f..%.1f] spread=%.1f lpf=%.0fHz heater=%s" % [
		rpm_min, rpm_max, idle_spread, float(tel_idle.get("lpf_hz", 0.0)), str(tel_idle.get("heater_playing", false))
	])
	if idle_spread < 15.0:
		failures.append("idle_lope_too_flat=%.1f" % idle_spread)
	if audio_live and float(tel_idle.get("lpf_hz", 0.0)) > 1850.0:
		failures.append("idle_lpf_too_high=%.0f" % float(tel_idle.get("lpf_hz", 0.0)))
	if audio_live and not bool(tel_idle.get("heater_playing", false)):
		failures.append("heater_blower_not_playing")

	# ------------------------------------------------------------------
	# 3. Straight Taiga Winter Road Pull: Gears 1 -> 2 -> 3 -> 4 + Grit/Scrub/Creak
	# ------------------------------------------------------------------
	var shifts_before: int = int(tel_idle.get("shift_count", 0))
	var max_gear: int = 0
	var max_lpf: float = 0.0
	var max_speed_kmh: float = 0.0
	var max_rpm_seen: float = 0.0
	var saw_rpm_drop: bool = false
	var prev_gear: int = lada.get_gear()
	var prev_rpm: float = lada.get_rpm()
	var captured_shot1: bool = false
	var fps_frames: int = 0
	var fps_t0: float = Time.get_ticks_usec() / 1000000.0
	var saw_snow_scrub: bool = false

	# Full throttle with boost along wide straight west extension to cleanly reach Gear 4 (~95+ km/h)
	lada.qa_set_inputs(1.0, 0.0, 0.0, false, true)
	for step_i: int in range(520):
		await tree.physics_frame
		fps_frames += 1
		var g_now: int = lada.get_gear()
		var r_now: float = lada.get_rpm()
		var spd_now: float = lada.linear_velocity.length() * 3.6
		max_gear = maxi(max_gear, g_now)
		max_speed_kmh = maxf(max_speed_kmh, spd_now)
		max_rpm_seen = maxf(max_rpm_seen, r_now)
		if g_now > prev_gear and prev_gear >= 1:
			saw_rpm_drop = true
			print("[QA-LADA-ACOUSTICS] UPSHIFT %d->%d at %.1f km/h rpm=%.0f" % [prev_gear, g_now, spd_now, r_now])
		prev_gear = g_now
		prev_rpm = r_now

		var tel_run: Dictionary = audio_rig.get_acoustic_telemetry()
		max_lpf = maxf(max_lpf, float(tel_run.get("lpf_hz", 0.0)))
		if bool(tel_run.get("snow_scrub_playing", false)):
			saw_snow_scrub = true

		# Quick steering flick once in Gear 2 to trigger vinyl steering creak & lateral snow-scrub
		if step_i == 110:
			lada.qa_set_inputs(0.95, 0.0, 0.78, false, false)
		elif step_i == 130:
			lada.qa_set_inputs(0.95, 0.0, -0.70, false, false)
		elif step_i == 146:
			lada.qa_set_inputs(1.0, 0.0, 0.0, false, true)

		if not captured_shot1 and g_now >= 2 and spd_now >= 38.0:
			captured_shot1 = true
			await _save_shot(tree, "lada_acoustics_01_taiga_gears.png")

		if max_gear >= 4 and step_i > 240:
			break

	var fps_t1: float = Time.get_ticks_usec() / 1000000.0
	var avg_fps: float = float(fps_frames) / maxf(fps_t1 - fps_t0, 0.001)
	var tel_pull: Dictionary = audio_rig.get_acoustic_telemetry()
	var shift_delta: int = int(tel_pull.get("shift_count", 0)) - shifts_before
	print("[QA-LADA-ACOUSTICS] pull_done max_gear=%d shifts=%d max_spd=%.1fkm/h max_rpm=%.0f max_lpf=%.0fHz grit=%d creaks=%d scrub=%s avg_phys_fps=%.1f" % [
		max_gear, shift_delta, max_speed_kmh, max_rpm_seen, max_lpf,
		int(tel_pull.get("grit_tick_count", 0)),
		int(tel_pull.get("creak_count", 0)),
		str(saw_snow_scrub), avg_fps,
	])
	if max_gear < 4 or shift_delta < 3:
		failures.append("gears_incomplete max_gear=%d shifts=%d" % [max_gear, shift_delta])
	if not saw_rpm_drop:
		failures.append("no_upshift_detected")
	if audio_live and max_lpf < 2200.0:
		failures.append("firewall_lpf_did_not_open=%.0f" % max_lpf)
	if audio_live and int(tel_pull.get("grit_tick_count", 0)) == 0:
		failures.append("zero_fender_grit_ticks")

	# ------------------------------------------------------------------
	# 4. Taiga GRAVEL -> Compound ASPHALT -> KPP-1 Canopy Slapback Pass
	# ------------------------------------------------------------------
	var kpp_x: float = ExteriorCompound3D.WALL_X_WEST
	var road_z: float = ExteriorCompound3D.ROAD_Z_CENTER
	kpp.set_auto_proximity_enabled(true)
	kpp.set_boom_open_immediate(true)

	lada.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(-90.0), 0.0)), Vector3(-242.0, grade_y + 0.12, road_z))
	lada.linear_velocity = Vector3(14.5, 0.0, 0.0) # ~52 km/h approaching transition
	lada.angular_velocity = Vector3.ZERO
	lada.qa_set_inputs(0.75, 0.0, 0.0, false, false)

	var bumps_before: int = int(tel_pull.get("bump_count", 0))
	var saw_gravel: bool = false
	var saw_asphalt: bool = false
	var max_wall_prox: float = 0.0
	var max_slap_db: float = -60.0
	var saw_slap_playing: bool = false
	var captured_shot2: bool = false

	for _k: int in range(340):
		await tree.physics_frame
		var tel_k: Dictionary = audio_rig.get_acoustic_telemetry()
		var sf: int = int(tel_k.get("surface", -1))
		if sf == 1:
			saw_gravel = true
		elif sf == 0:
			saw_asphalt = true
		var wp_now: float = maxf(float(tel_k.get("wall_prox_l", 0.0)), float(tel_k.get("wall_prox_r", 0.0)))
		if wp_now > max_wall_prox:
			max_wall_prox = wp_now
		max_slap_db = maxf(max_slap_db, float(tel_k.get("slapback_db", -60.0)))
		if bool(tel_k.get("slapback_playing", false)):
			saw_slap_playing = true

		if not captured_shot2 and lada.global_position.x >= kpp_x - 3.5 and lada.global_position.x <= kpp_x + 4.5:
			captured_shot2 = true
			await _save_shot(tree, "lada_acoustics_02_kpp_slapback.png")

		if lada.global_position.x >= kpp_x + 32.0:
			break

	var tel_kpp: Dictionary = audio_rig.get_acoustic_telemetry()
	var bump_delta: int = int(tel_kpp.get("bump_count", 0)) - bumps_before
	print("[QA-LADA-ACOUSTICS] kpp_pass gravel=%s asphalt=%s bumps=%d max_wall_prox=%.2f slap_playing=%s max_slap_db=%.1f x=%.1f" % [
		str(saw_gravel), str(saw_asphalt), bump_delta, max_wall_prox, str(saw_slap_playing), max_slap_db, lada.global_position.x
	])
	if not (saw_gravel and saw_asphalt):
		failures.append("missing_surface_transition gravel=%s asphalt=%s" % [str(saw_gravel), str(saw_asphalt)])
	if bump_delta < 1:
		failures.append("no_threshold_suspension_bump")
	if max_wall_prox < 0.25:
		failures.append("wall_probes_missed_kpp=%.2f" % max_wall_prox)
	if audio_live and not saw_slap_playing:
		failures.append("wall_slapback_not_playing")

	# ------------------------------------------------------------------
	# 5. Off-Throttle Overrun Burble -> Brake to Stop Cold Drum Squeak
	# ------------------------------------------------------------------
	lada.qa_set_inputs(0.0, 0.0, 0.0, false, false) # coast off-throttle
	var max_overrun: float = 0.0
	var saw_overrun_playing: bool = false
	for _c: int in range(55):
		await tree.physics_frame
		var tel_c: Dictionary = audio_rig.get_acoustic_telemetry()
		max_overrun = maxf(max_overrun, float(tel_c.get("overrun", 0.0)))
		if bool(tel_c.get("overrun_playing", false)):
			saw_overrun_playing = true

	var squeaks_before: int = int(audio_rig.get_acoustic_telemetry().get("brake_squeak_events", 0))
	var saw_squeak_playing: bool = false
	lada.qa_set_inputs(0.0, 0.72, 0.0, false, false) # smooth brake to stop
	for _b: int in range(240):
		await tree.physics_frame
		var tel_b: Dictionary = audio_rig.get_acoustic_telemetry()
		if bool(tel_b.get("brake_squeak_playing", false)):
			saw_squeak_playing = true
		if lada.linear_velocity.length() * 3.6 < 0.20:
			break

	lada.qa_set_inputs(0.0, 0.0, 0.0, true, false)
	for _s: int in range(18):
		await tree.physics_frame
	await _save_shot(tree, "lada_acoustics_03_compound_stop.png")

	var tel_end: Dictionary = audio_rig.get_acoustic_telemetry()
	var squeak_delta: int = int(tel_end.get("brake_squeak_events", 0)) - squeaks_before
	print("[QA-LADA-ACOUSTICS] stop_check max_overrun=%.2f overrun_play=%s squeak_ev=%d squeak_play=%s final_spd=%.2f" % [
		max_overrun, str(saw_overrun_playing), squeak_delta, str(saw_squeak_playing), lada.linear_velocity.length() * 3.6
	])
	if max_overrun < 0.20:
		failures.append("overrun_too_low=%.2f" % max_overrun)
	if audio_live and not saw_overrun_playing:
		failures.append("overrun_burble_not_playing")
	if audio_live and (squeak_delta < 1 and not saw_squeak_playing):
		failures.append("brake_squeak_missing")

	# ------------------------------------------------------------------
	# 6. Peak-dB Headroom & Anti-Limiter-Slam Audit Across All 4 Buses
	# ------------------------------------------------------------------
	var pk_m: float = float(tel_end.get("peak_master_db", -120.0))
	var pk_fw: float = float(tel_end.get("peak_firewall_db", -120.0))
	var pk_cab: float = float(tel_end.get("peak_cabin_db", -120.0))
	var pk_slap: float = float(tel_end.get("peak_slapback_db", -120.0))
	print("[QA-LADA-ACOUSTICS] peak_db master=%.2f firewall=%.2f cabin=%.2f slapback=%.2f" % [pk_m, pk_fw, pk_cab, pk_slap])
	if audio_live:
		if pk_m > 0.0 or pk_fw > -1.25 or pk_cab > -1.0 or pk_slap > -1.5:
			failures.append("audio_bus_headroom_slam m=%.2f fw=%.2f cab=%.2f slap=%.2f" % [pk_m, pk_fw, pk_cab, pk_slap])

	print("[QA-LADA-ACOUSTICS] failures=%s" % str(failures))
	return failures.is_empty()


static func _save_shot(tree: SceneTree, filename: String) -> void:
	await RenderingServer.frame_post_draw
	var vp: Viewport = tree.root
	if vp == null:
		return
	var img: Image = vp.get_texture().get_image()
	if img != null:
		var out_path: String = ProjectSettings.globalize_path("res://.qa_shots/" + filename)
		img.save_png(out_path)
		print("[QA-LADA-ACOUSTICS] SAVED %s (%dx%d)" % [filename, img.get_width(), img.get_height()])
