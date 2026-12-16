class_name QACullingPopinTest
extends Node

## Automated Culling, Occluder Clearance, Pop-In Continuity, FSR 2.2 (77%) & Native 4K FPS Verification Suite
## for Sector 84 (Turbine Hall, Approach Hallway, North Hallway, Workshop, Reactor Hall + East L-Wing,
## Stairwell, Lobby, Control Room A, Server Room & Exterior Compound).


static func run_all(
	turbine_scene: Node3D,
	entry_camera: Camera3D,
	tree: SceneTree
) -> Dictionary:
	var failures: Array[String] = []
	if turbine_scene == null or not is_instance_valid(turbine_scene) or entry_camera == null:
		_record(failures, "PRECHECK", false, "turbine_scene or entry_camera missing")
		return {"passed": false, "failures": failures}

	var hall_shell: Node3D = turbine_scene.get("hall_shell") as Node3D
	var approach_hallway: Node3D = turbine_scene.get("approach_hallway") as Node3D
	var workshop: Node3D = turbine_scene.get("spare_parts_workshop") as Node3D
	var north_hallway: Node3D = turbine_scene.get("north_hallway") as Node3D
	var reactor_hall: Node3D = turbine_scene.get("reactor_hall") as Node3D
	var elevator: Node3D = turbine_scene.get("elevator") as Node3D
	var stairwell: Node3D = turbine_scene.get("stairwell") as Node3D
	var exterior_compound: Node3D = turbine_scene.get("exterior_compound") as Node3D
	var world_env: WorldEnvironment = turbine_scene.get("world_env") as WorldEnvironment

	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	entry_camera.current = true
	var hall_shift_z: float = RBMKRefuelState.HALL_Z_SHIFT

	# ------------------------------------------------------------------
	# 1. Occluder Portal & Vestibule Clearance Audit across ALL Loaded Floors (B1 + F1 + F2 + F3)
	# ------------------------------------------------------------------
	var b1_portal_boxes: Array[Array] = [
		["EastWing_MainOpen", AABB(Vector3(21.05, 0.5, -140.0), Vector3(0.50, 23.0, 35.0))],
		["B1_StairwellDoor", AABB(Vector3(2.26, 0.2, -37.0), Vector3(0.24, 2.0, 1.24))],
		["B1_ElevatorPortal", AABB(Vector3(2.26, 0.2, -40.5), Vector3(0.24, 2.0, 1.0))],
		["B1_NorthHallwayMid", AABB(Vector3(-1.8, 0.4, -38.0), Vector3(3.6, 2.6, 1.2))],
		["RH_RailPortal", AABB(Vector3(-15.0, 0.5, -144.55), Vector3(11.0, 8.5, 0.50))],
		["Approach_Vestibule_W", AABB(Vector3(-2.65, 0.4, 26.5), Vector3(0.40, 2.8, 3.2))],
		["Approach_Vestibule_E", AABB(Vector3(2.25, 0.4, 26.5), Vector3(0.40, 2.8, 3.2))],
		["TH_NorthPortal", AABB(Vector3(-1.0, 0.4, -30.5), Vector3(2.0, 2.2, 0.4))],
		["TH_SouthPortal", AABB(Vector3(-1.0, 0.4, 25.8), Vector3(2.0, 2.2, 0.4))],
		["AH_SouthDoor", AABB(Vector3(-0.6, 0.3, 50.2), Vector3(1.2, 2.0, 0.4))],
	]
	var blocked_portals: Array[String] = []
	var max_occ_count: int = 0

	# Test B1 portals BOTH with Floor 0 AND with Floor 1 Lobby still loaded (descending stairs from Lobby -> B1!)
	for test_floor: int in [0, 1, 2, 3]:
		if elevator != null and elevator.has_method("qa_set_floor_immediate"):
			elevator.call("qa_set_floor_immediate", test_floor, 0.0)
		if test_floor == 0:
			entry_camera.look_at_from_position(Vector3(0.0, 2.0, -72.0), Vector3(40.0, 2.0, -72.0), Vector3.UP)
		elif test_floor == 1:
			entry_camera.look_at_from_position(Vector3(-4.0, 6.66, -40.0), Vector3(-14.0, 6.66, -40.0), Vector3.UP)
		elif test_floor == 2:
			entry_camera.look_at_from_position(Vector3(-4.0, 11.66, -40.0), Vector3(-14.0, 11.66, -40.0), Vector3.UP)
		else:
			entry_camera.look_at_from_position(Vector3(-4.0, 16.66, -40.0), Vector3(-14.0, 16.66, -40.0), Vector3.UP)
		if turbine_scene.has_method("_update_floor_culling"):
			turbine_scene.call("_update_floor_culling")
		await tree.process_frame

		var occ_list: Array[OccluderInstance3D] = []
		_collect_occluders(turbine_scene, occ_list)
		if occ_list.size() > max_occ_count:
			max_occ_count = occ_list.size()

		var check_boxes: Array[Array] = []
		if test_floor == 0 or test_floor == 1:
			for bpb: Array in b1_portal_boxes:
				check_boxes.append(bpb)
		if test_floor == 1:
			check_boxes.append(["F1_LobbyWestDoor", AABB(Vector3(-15.1, 5.3, -41.0), Vector3(0.5, 2.0, 2.0))])
			check_boxes.append(["F1_LobbyEastArch", AABB(Vector3(-1.8, 5.3, -41.3), Vector3(0.4, 2.2, 2.6))])
			check_boxes.append(["F1_LobbyElevatorPortal", AABB(Vector3(2.15, 5.3, -40.5), Vector3(0.5, 2.0, 1.0))])
			check_boxes.append(["F1_LobbyStairwellDoor", AABB(Vector3(0.65, 5.3, -37.65), Vector3(1.1, 2.0, 0.3))])
		elif test_floor == 2:
			check_boxes.append(["F2_CtrlEastArch", AABB(Vector3(-1.8, 10.3, -41.3), Vector3(0.4, 2.2, 2.6))])
			check_boxes.append(["F2_CtrlElevatorPortal", AABB(Vector3(2.15, 10.3, -40.5), Vector3(0.5, 2.0, 1.0))])
			check_boxes.append(["F2_CtrlStairwellDoor", AABB(Vector3(0.65, 10.3, -37.65), Vector3(1.1, 2.0, 0.3))])
		elif test_floor == 3:
			check_boxes.append(["F3_SrvEastArch", AABB(Vector3(-1.8, 15.3, -41.5), Vector3(0.4, 2.4, 3.0))])

		for occ: OccluderInstance3D in occ_list:
			if not is_instance_valid(occ) or occ.occluder == null:
				continue
			if occ.name == "BulkheadDoorLeafOccluder" or occ.name == "SouthDoorLeafOccluder":
				continue
			if occ.occluder is BoxOccluder3D:
				var occ_aabb: AABB = _get_world_box_occluder_aabb(occ, occ.occluder as BoxOccluder3D)
				for pb: Array in check_boxes:
					var pname: String = str(pb[0])
					var paabb: AABB = pb[1] as AABB
					if occ_aabb.intersects(paabb):
						var tag: String = "F%d:%s blocked by %s" % [test_floor, pname, occ.name]
						if not blocked_portals.has(tag):
							blocked_portals.append(tag)

	_record(
		failures,
		"1_OCCLUDER_PORTAL_CLEARANCE",
		blocked_portals.is_empty(),
		"max_occluders=%d blocked=%s" % [max_occ_count, str(blocked_portals)]
	)

	# ------------------------------------------------------------------
	# 2. Comprehensive Interior & Exterior Light, Decal & Model Pop-In Audit
	# ------------------------------------------------------------------
	if elevator != null and elevator.has_method("qa_set_floor_immediate"):
		elevator.call("qa_set_floor_immediate", 1, 0.0)
	await tree.process_frame

	var short_int_lights: Array[String] = []
	for th_root_name: String in [
		"DynamicLights", "TurbineHallShell", "AuxTurbine_PTN1", "AuxTurbine_PTN2", "AuxTurbine_TGSN",
		"HVSwitchgear6kV3D", "TripodWorkLamp3D", "TurbineHallSetDressing3D",
		"ApproachHallway3D", "NorthConnectingHallway3D", "SparePartsWorkshop3D",
		"Sector84Stairwell3D", "Sector84Elevator3D",
	]:
		var th_nd: Node = turbine_scene.get_node_or_null(th_root_name)
		if th_nd != null:
			_audit_lights_min_fade(th_nd, 80.0, 80.0, short_int_lights)
	if reactor_hall != null:
		_audit_lights_min_fade(reactor_hall, 140.0, 140.0, short_int_lights)

	var short_ext_lights: Array[String] = []
	if exterior_compound != null:
		_audit_lights_min_fade(exterior_compound, 100.0, 85.0, short_ext_lights)

	var short_decals: Array[String] = []
	for dec_root: Node in [hall_shell, turbine_scene.get_node_or_null("TurbineHallDecals3D"), approach_hallway, workshop, north_hallway, reactor_hall, stairwell, elevator]:
		if dec_root != null:
			_audit_decals_min_fade(dec_root, 44.0, short_decals)
	if exterior_compound != null:
		_audit_decals_min_fade(exterior_compound, 55.0, short_decals)

	var short_interior_models: Array[String] = []
	for int_nd: Node in [reactor_hall, hall_shell, approach_hallway, workshop, north_hallway, stairwell, elevator]:
		if int_nd != null:
			var min_m: float = 120.0 if int_nd == reactor_hall else 80.0
			_audit_interior_model_pop(int_nd, min_m, short_interior_models)

	var bad_ext_batches: Array[String] = []
	if exterior_compound != null:
		_audit_exterior_multimeshes(exterior_compound, bad_ext_batches)

	_record(
		failures,
		"2_NO_SHORT_LIGHT_DECAL_OR_MODEL_POPIN",
		short_int_lights.is_empty() and short_ext_lights.is_empty() and short_decals.is_empty() and short_interior_models.is_empty() and bad_ext_batches.is_empty(),
		"int_lights=%d ext_lights=%d decals=%d int_models=%d ext_batches=%d" % [
			short_int_lights.size(),
			short_ext_lights.size(),
			short_decals.size(),
			short_interior_models.size(),
			bad_ext_batches.size(),
		]
	)
	if not short_int_lights.is_empty():
		print("[QA-CULLING-DETAIL] short_int_lights=", short_int_lights.slice(0, 8))
	if not short_ext_lights.is_empty():
		print("[QA-CULLING-DETAIL] short_ext_lights=", short_ext_lights.slice(0, 8))
	if not short_decals.is_empty():
		print("[QA-CULLING-DETAIL] short_decals=", short_decals.slice(0, 8))
	if not short_interior_models.is_empty():
		print("[QA-CULLING-DETAIL] short_interior_models=", short_interior_models.slice(0, 8))
	if not bad_ext_batches.is_empty():
		print("[QA-CULLING-DETAIL] bad_ext_batches=", bad_ext_batches.slice(0, 8))

	# ------------------------------------------------------------------
	# 3. Open Doorway 360-Degree Rotation & Strafe Continuity (Zero Room Pop)
	# ------------------------------------------------------------------
	if approach_hallway != null and approach_hallway.has_method("set_south_door_open_immediate"):
		approach_hallway.call("set_south_door_open_immediate", 0.95)
	if hall_shell != null and hall_shell.has_method("set_bulkhead_door_open_immediate"):
		hall_shell.call("set_bulkhead_door_open_immediate", 0.95)
	if north_hallway != null and north_hallway.has_method("set_airlock_door_open_immediate"):
		north_hallway.call("set_airlock_door_open_immediate", 0, 0.95)
		north_hallway.call("set_airlock_door_open_immediate", 1, 0.95)
	if stairwell != null and stairwell.has_method("set_door_open_immediate"):
		stairwell.call("set_door_open_immediate", 0, 0.95)

	var doorway_pop_issues: Array[String] = []
	for tz: float in [-24.0, -14.0, 0.0, 14.0, 24.0]:
		for tx: float in [-4.0, 0.0, 4.0]:
			for yaw_i: int in range(8):
				var yaw: float = float(yaw_i) * (TAU / 8.0)
				var pos: Vector3 = Vector3(tx, 1.66, tz)
				entry_camera.look_at_from_position(pos, pos + Vector3(sin(yaw), 0.0, cos(yaw)) * 5.0, Vector3.UP)
				if turbine_scene.has_method("_update_floor_culling"):
					turbine_scene.call("_update_floor_culling")
				if north_hallway != null and not north_hallway.visible:
					doorway_pop_issues.append("nh_hidden_at_%s_yaw%d" % [str(pos), yaw_i])
					break
				if approach_hallway != null and not approach_hallway.visible:
					doorway_pop_issues.append("ap_hidden_at_%s_yaw%d" % [str(pos), yaw_i])
					break

	# Lower & Floor 1 stairwell heights (up to Y=8.4) with open B1 door must never drop NorthConnectingHallway3D!
	for sy: float in [1.66, 2.80, 3.65, 4.40, 5.20, 6.75, 7.60, 8.40]:
		entry_camera.look_at_from_position(Vector3(3.45, sy, -36.38), Vector3(0.0, 1.5, -36.38), Vector3.UP)
		if turbine_scene.has_method("_update_floor_culling"):
			turbine_scene.call("_update_floor_culling")
		if north_hallway != null and not north_hallway.visible:
			doorway_pop_issues.append("nh_hidden_in_stairwell_y%.2f" % sy)

	_record(
		failures,
		"3_OPEN_DOORWAY_360_NO_POP",
		doorway_pop_issues.is_empty(),
		"issues=%s" % str(doorway_pop_issues.slice(0, 6))
	)

	# ------------------------------------------------------------------
	# 4. Stairwell Floor-Loading Hysteresis (Zero Crouch/Step Thrash!)
	# ------------------------------------------------------------------
	var hysteresis_ok: bool = true
	var hyst_notes: Array[String] = []
	entry_camera.look_at_from_position(Vector3(3.45, 5.50, -36.38), Vector3(6.0, 5.50, -36.38), Vector3.UP)
	turbine_scene.call("_update_floor_culling")
	var f_start1: int = int(elevator.call("get_loaded_upper_floor")) if elevator != null else -1
	entry_camera.look_at_from_position(Vector3(3.45, 3.65, -36.38), Vector3(6.0, 3.65, -36.38), Vector3.UP)
	turbine_scene.call("_update_floor_culling")
	var f_hold1: int = int(elevator.call("get_loaded_upper_floor")) if elevator != null else -1
	if f_start1 != 1 or f_hold1 != 1:
		hysteresis_ok = false
	hyst_notes.append("F1(%d->%d)" % [f_start1, f_hold1])

	entry_camera.look_at_from_position(Vector3(3.45, 10.50, -36.38), Vector3(6.0, 10.50, -36.38), Vector3.UP)
	turbine_scene.call("_update_floor_culling")
	var f_start2: int = int(elevator.call("get_loaded_upper_floor")) if elevator != null else -1
	entry_camera.look_at_from_position(Vector3(3.45, 8.65, -36.38), Vector3(6.0, 8.65, -36.38), Vector3.UP)
	turbine_scene.call("_update_floor_culling")
	var f_hold2: int = int(elevator.call("get_loaded_upper_floor")) if elevator != null else -1
	if f_start2 != 2 or f_hold2 != 2:
		hysteresis_ok = false
	hyst_notes.append("F2(%d->%d)" % [f_start2, f_hold2])

	entry_camera.look_at_from_position(Vector3(3.45, 15.50, -36.38), Vector3(6.0, 15.50, -36.38), Vector3.UP)
	turbine_scene.call("_update_floor_culling")
	var f_start3: int = int(elevator.call("get_loaded_upper_floor")) if elevator != null else -1
	entry_camera.look_at_from_position(Vector3(3.45, 13.65, -36.38), Vector3(6.0, 13.65, -36.38), Vector3.UP)
	turbine_scene.call("_update_floor_culling")
	var f_hold3: int = int(elevator.call("get_loaded_upper_floor")) if elevator != null else -1
	if f_start3 != 3 or f_hold3 != 3:
		hysteresis_ok = false
	hyst_notes.append("F3(%d->%d)" % [f_start3, f_hold3])

	_record(failures, "4_STAIRWELL_HYSTERESIS_NO_THRASH", hysteresis_ok, " ".join(hyst_notes))

	# ------------------------------------------------------------------
	# 5. Lobby <-> Exterior Portal Continuity, Vestibule 360°, Shadows & Outdoor Fog
	# ------------------------------------------------------------------
	if elevator != null and elevator.has_method("qa_set_floor_immediate"):
		elevator.call("qa_set_floor_immediate", 1, 0.0)
	var lobby_node: Node3D = elevator.call("get_loaded_upper_floor_node") as Node3D if elevator != null else null
	if lobby_node != null and lobby_node.has_method("set_west_doors_open_immediate"):
		lobby_node.call("set_west_doors_open_immediate", 0.0)
	await tree.process_frame

	var lobby_issues: Array[String] = []
	# 360-degree look inside BOTH Lobby Foyer (X=-8.0) AND Lobby Vestibule (X=+1.0) must never hide Exterior/Sky/Stairwell
	for lx: float in [-8.0, 1.0]:
		for yaw_i: int in range(8):
			var yaw: float = float(yaw_i) * (TAU / 8.0)
			var lpos: Vector3 = Vector3(lx, 6.66, -40.0)
			entry_camera.look_at_from_position(lpos, lpos + Vector3(sin(yaw), 0.0, cos(yaw)) * 5.0, Vector3.UP)
			turbine_scene.call("_update_floor_culling")
			if exterior_compound != null and not exterior_compound.visible:
				lobby_issues.append("ext_hidden_lobby_x%.0f_yaw%d" % [lx, yaw_i])
			if stairwell != null and not stairwell.visible:
				lobby_issues.append("stairwell_hidden_lobby_x%.0f_yaw%d" % [lx, yaw_i])
			if world_env != null and world_env.environment != null and world_env.environment.background_mode != Environment.BG_SKY:
				lobby_issues.append("sky_snapped_lobby_x%.0f_yaw%d" % [lx, yaw_i])

	# Step across Lobby West door threshold (closed indoor -> open indoor -> exterior) and verify zero model/shadow pop
	var vista_names: Array[String] = [
		"RBMK1000PlantExterior",
		"CoolingTowersAndSwitchyardM3",
		"CourtyardLandmarksM2",
		"PerimeterFortressWall",
		"ForestApproachRoad3D",
		"SiberianMountainRing3D",
		"TaigaForestAndAtomgradHorizon",
	]
	var front_shadow_names: Array[String] = [
		"GroundAndApproachTerrace/LobbyCanopyHeroSpot",
		"CourtyardSodiumFloodlights/SodiumFloodSpot_0",
		"CourtyardSodiumFloodlights/SodiumFloodSpot_1",
	]
	for step_x: float in [-13.8, -14.5, -15.5]:
		if step_x <= -14.4 and lobby_node != null and lobby_node.has_method("set_west_doors_open_immediate"):
			lobby_node.call("set_west_doors_open_immediate", 1.0)
		entry_camera.look_at_from_position(Vector3(step_x, 6.66, -40.0), Vector3(-60.0, 7.0, -40.0), Vector3.UP)
		turbine_scene.call("_update_floor_culling")
		if step_x < -15.0:
			var blend_t: float = 0.0
			while blend_t < 0.55:
				await tree.process_frame
				blend_t += maxf(turbine_scene.get_process_delta_time(), 0.004)
		if world_env != null and world_env.environment != null:
			if world_env.environment.background_mode != Environment.BG_SKY:
				lobby_issues.append("sky_off_at_x%.1f" % step_x)
			if step_x < -15.0 and world_env.environment.volumetric_fog_length < 150.0:
				lobby_issues.append("outdoor_fog_clamped_%.1f" % world_env.environment.volumetric_fog_length)
		if exterior_compound != null:
			for vn: String in vista_names:
				var vnd: Node3D = exterior_compound.get_node_or_null(vn) as Node3D
				if vnd != null and not vnd.visible:
					lobby_issues.append("%s_popped_hidden_at_x%.1f" % [vn, step_x])
			for spath: String in front_shadow_names:
				var slt: Light3D = exterior_compound.get_node_or_null(spath) as Light3D
				if slt != null and not slt.shadow_enabled:
					lobby_issues.append("%s_shadow_off_at_x%.1f" % [slt.name, step_x])

	# Looking back at Lobby from X=-75m outdoors must keep indoor core visible!
	entry_camera.look_at_from_position(Vector3(-75.0, 6.8, -40.0), Vector3(-14.7, 6.8, -40.0), Vector3.UP)
	turbine_scene.call("_update_floor_culling")
	if elevator != null and not elevator.visible:
		lobby_issues.append("indoor_core_culled_at_x-75")

	_record(
		failures,
		"5_LOBBY_EXTERIOR_PORTAL_CONTINUITY_AND_FOG",
		lobby_issues.is_empty(),
		"issues=%s" % str(lobby_issues.slice(0, 6))
	)

	# ------------------------------------------------------------------
	# 6. FSR 2.2 (77%), Locked 4K project.godot Settings & Debug Menu Sync
	# ------------------------------------------------------------------
	var fsr_issues: Array[String] = []
	var vp: Viewport = turbine_scene.get_viewport()
	var is_fp: bool = RenderingServer.get_current_rendering_method() == "forward_plus"
	if vp != null and is_fp and DisplayServer.get_name() != "headless":
		if vp.scaling_3d_mode != Viewport.SCALING_3D_MODE_FSR2:
			fsr_issues.append("scaling_mode=%d!=FSR2" % int(vp.scaling_3d_mode))
		if not is_equal_approx(vp.scaling_3d_scale, 0.77):
			fsr_issues.append("scaling_scale=%.2f!=0.77" % vp.scaling_3d_scale)
		if vp.msaa_3d != Viewport.MSAA_DISABLED:
			fsr_issues.append("msaa_3d=%d!=0" % int(vp.msaa_3d))
		if vp.use_taa:
			fsr_issues.append("use_taa=true")
	var pw: int = int(ProjectSettings.get_setting("display/window/size/viewport_width", 0))
	var ph: int = int(ProjectSettings.get_setting("display/window/size/viewport_height", 0))
	var pm: int = int(ProjectSettings.get_setting("display/window/size/mode", -1))
	if pw != 3840 or ph != 2160 or pm != 3:
		fsr_issues.append("window_locked=%dx%d_mode%d" % [pw, ph, pm])
	var dbg_menu: Node = turbine_scene.get("_fuse_debug_menu") as Node
	if dbg_menu != null and dbg_menu.has_method("get_fsr_preset_index") and is_fp and DisplayServer.get_name() != "headless":
		var pidx: int = int(dbg_menu.call("get_fsr_preset_index"))
		if pidx != 2:
			fsr_issues.append("debug_menu_preset=%d!=2(FSR2_77)" % pidx)

	_record(
		failures,
		"6_FSR2_77_AND_DEBUG_MENU_SYNC",
		fsr_issues.is_empty(),
		"issues=%s" % str(fsr_issues)
	)

	# ------------------------------------------------------------------
	# 7. Visual Transition Screenshots & Sustained Native 4K FPS Benchmark
	# ------------------------------------------------------------------
	if DisplayServer.get_name() != "headless":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.qa_shots"))

	var min_fps: float = 999.0
	var shots: Array[Array] = [
		["cull_01_east_wing_junction", Vector3(-4.5, 4.2, -104.0 + hall_shift_z), Vector3(68.0, 8.5, -104.0 + hall_shift_z), 76.0, 0, false],
		["cull_02_east_wing_reverse_to_elena", Vector3(84.0, 4.4, -104.0 + hall_shift_z), Vector3(-9.5, 4.2, -104.0 + hall_shift_z), 74.0, 0, false],
		["cull_03_turbine_hall_wide_no_fade", Vector3(0.42, 1.85, 24.5), Vector3(0.0, 3.2, -28.0), 72.0, 0, false],
		["cull_04_b1_open_stairwell_door", Vector3(0.20, 1.66, -36.38), Vector3(5.80, 1.75, -36.38), 70.0, 1, false],
		["cull_05_lobby_looking_out_glass", Vector3(-11.4, 6.66, -40.0), Vector3(-48.0, 7.2, -40.0), 72.0, 1, false],
		["cull_06_exterior_courtyard_threshold", Vector3(-16.2, 6.66, -40.0), Vector3(-62.0, 7.6, -40.0), 72.0, 1, true],
		["cull_07_lobby_stairwell_alcove", Vector3(-4.5, 6.66, -40.4), Vector3(1.8, 6.4, -36.5), 72.0, 1, false],
		["cull_08_forest_road_far_end", Vector3(-814.00, 6.20, -60.30), Vector3(-735.00, 6.80, -38.00), 68.0, 1, true],
		["cull_09_approach_vestibule_walls", Vector3(0.0, 1.66, 26.80), Vector3(2.40, 1.70, 29.20), 74.0, 0, false],
	]
	for sh: Array in shots:
		var sname: String = str(sh[0])
		var spos: Vector3 = sh[1] as Vector3
		var stgt: Vector3 = sh[2] as Vector3
		var sfov: float = float(sh[3])
		var sfloor: int = int(sh[4])
		var open_lobby_doors: bool = bool(sh[5])
		if elevator != null and elevator.has_method("qa_set_floor_immediate"):
			elevator.call("qa_set_floor_immediate", sfloor, 0.0)
		if sfloor == 1:
			var ln: Node3D = elevator.call("get_loaded_upper_floor_node") as Node3D if elevator != null else null
			if ln != null and ln.has_method("set_west_doors_open_immediate"):
				ln.call("set_west_doors_open_immediate", 1.0 if open_lobby_doors else 0.0)
		entry_camera.fov = sfov
		entry_camera.look_at_from_position(spos, stgt, Vector3.UP)
		turbine_scene.call("_update_floor_culling")
		for _w: int in range(18):
			await tree.process_frame
		var t_acc: float = 0.0
		var f_cnt: int = 0
		for _f: int in range(40):
			await tree.process_frame
			t_acc += turbine_scene.get_process_delta_time()
			f_cnt += 1
		var avg_fps: float = float(f_cnt) / maxf(t_acc, 0.0001)
		if avg_fps < min_fps:
			min_fps = avg_fps
		var dc: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		var prims: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		print("[QA-CULLING-PERF] %s sustained_fps=%.1f dc=%d prims=%d" % [sname, avg_fps, dc, prims])
		if DisplayServer.get_name() != "headless" and turbine_scene.get_viewport() != null:
			var img: Image = turbine_scene.get_viewport().get_texture().get_image()
			if img != null and not img.is_empty():
				img.save_png(ProjectSettings.globalize_path("res://.qa_shots/%s.png" % sname))

	var perf_ok: bool = (DisplayServer.get_name() == "headless") or (min_fps >= 60.0)
	_record(
		failures,
		"7_SUSTAINED_4K_60FPS_ALL_TRANSITIONS",
		perf_ok,
		"min_fps=%.1f (target>=60.0)" % min_fps
	)

	return {"passed": failures.is_empty(), "failures": failures}


static func _get_world_box_occluder_aabb(occ: OccluderInstance3D, box: BoxOccluder3D) -> AABB:
	var half: Vector3 = box.size * 0.5
	var local_aabb: AABB = AABB(-half, box.size)
	return occ.global_transform * local_aabb


static func _collect_occluders(node: Node, out: Array[OccluderInstance3D]) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is OccluderInstance3D:
		out.append(node as OccluderInstance3D)
	for ch: Node in node.get_children():
		_collect_occluders(ch, out)


static func _audit_lights_min_fade(node: Node, min_shadowless: float, min_shadow: float, out: Array[String]) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is Light3D:
		var lt: Light3D = node as Light3D
		if lt.distance_fade_enabled:
			var req: float = min_shadow if lt.shadow_enabled else min_shadowless
			if lt.distance_fade_begin < req:
				out.append("%s(begin=%.1f<%.1f)" % [lt.name, lt.distance_fade_begin, req])
	for ch: Node in node.get_children():
		_audit_lights_min_fade(ch, min_shadowless, min_shadow, out)


static func _audit_decals_min_fade(node: Node, min_begin_m: float, out: Array[String]) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is Decal:
		var dc: Decal = node as Decal
		if dc.distance_fade_enabled and dc.distance_fade_begin < min_begin_m:
			out.append("%s(decal_begin=%.1f<%.1f)" % [dc.name, dc.distance_fade_begin, min_begin_m])
	for ch: Node in node.get_children():
		_audit_decals_min_fade(ch, min_begin_m, out)


static func _audit_interior_model_pop(node: Node, min_end_m: float, out: Array[String]) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is GeometryInstance3D and not (node is Light3D) and not (node is Decal):
		var gi: GeometryInstance3D = node as GeometryInstance3D
		if gi.visibility_range_end > 0.0:
			if gi.visibility_range_fade_mode == GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED:
				out.append("%s(hard_pop_fade_disabled,end=%.1f)" % [gi.name, gi.visibility_range_end])
			elif gi.visibility_range_end < min_end_m:
				var lname: String = gi.name.to_lower()
				var is_micro_hw: bool = false
				for sub: String in Sector84MeshBatcher.MICRO_HARDWARE_SUBSTRS:
					if lname.contains(sub):
						is_micro_hw = true
						break
				var longest: float = gi.get_aabb().get_longest_axis_size()
				if (not is_micro_hw) or longest > 8.5 or gi.visibility_range_end < 50.0:
					out.append("%s(end=%.1f,len=%.1f)" % [gi.name, gi.visibility_range_end, longest])
	for ch: Node in node.get_children():
		_audit_interior_model_pop(ch, min_end_m, out)


static func _audit_exterior_multimeshes(node: Node, out: Array[String]) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is GeometryInstance3D and not (node is Light3D) and not (node is Decal):
		var gi: GeometryInstance3D = node as GeometryInstance3D
		if gi.visibility_range_end > 0.0:
			if gi.visibility_range_fade_mode == GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED:
				out.append("%s(hard_pop_fade_disabled)" % gi.name)
			if gi is MultiMeshInstance3D:
				var longest: float = gi.get_aabb().get_longest_axis_size()
				if longest > 220.0 and gi.visibility_range_end < 400.0:
					out.append("%s(unchunked_span=%.1f,end=%.1f)" % [gi.name, longest, gi.visibility_range_end])
	for ch: Node in node.get_children():
		_audit_exterior_multimeshes(ch, out)


static func _record(failures: Array[String], label: String, ok: bool, detail: String) -> void:
	if ok:
		print("[QA-CULLING-TEST] PASS %s: %s" % [label, detail])
	else:
		print("[QA-CULLING-TEST] FAIL %s: %s" % [label, detail])
		failures.append("%s (%s)" % [label, detail])
