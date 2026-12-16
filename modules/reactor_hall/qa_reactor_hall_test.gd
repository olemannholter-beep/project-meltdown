class_name QAReactorHallTest
extends Node

## Automated Jolt Physics, Stock-Wing Resupply Contract, Blackout, Shadow Budget & 4K 60 FPS QA Suite
## for the 42m x 70m x 28m Sector 84 Central Reactor Hall (ReactorHall3D).

const WALK_SPEED: float = 4.6
const GRAVITY: float = 18.0


static func run_all(
	reactor_hall: ReactorHall3D,
	turbine_scene: Node3D,
	player: CharacterBody3D,
	entry_camera: Camera3D,
	tree: SceneTree
) -> Dictionary:
	var failures: Array[String] = []
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

	if reactor_hall == null or not is_instance_valid(reactor_hall):
		_record(failures, "PRECHECK", false, "ReactorHall3D missing")
		return {"passed": false, "failures": failures}
	if player == null or not is_instance_valid(player):
		_record(failures, "PRECHECK", false, "OperatorPlayer missing")
		return {"passed": false, "failures": failures}

	var saved_xf: Transform3D = player.global_transform
	var saved_vel: Vector3 = player.velocity
	var saved_mask: int = player.collision_mask
	var prev_cam: Camera3D = turbine_scene.get_viewport().get_camera_3d() if turbine_scene.get_viewport() != null else null
	if player.has_method("activate_as_current_camera"):
		player.call("activate_as_current_camera")
	if player.has_method("set_fly_mode"):
		player.call("set_fly_mode", false)
	if player.has_method("set_crouch_toggled"):
		player.call("set_crouch_toggled", false)
	player.collision_mask = 1

	# Open Reactor Airlock doors so visibility/walk checks remain consistent
	reactor_hall.set_airlock_door_open_immediate(0, 1.0)
	reactor_hall.set_airlock_door_open_immediate(1, 1.0)
	await _wait_physics_frames(tree, 4)

	var hall_shift_z: float = reactor_hall.global_position.z

	# ------------------------------------------------------------------
	# 1. Stock Resupply API Contract + Zero Trimesh + Analytical Jolt Proxies + Walkability
	# ------------------------------------------------------------------
	var bays: Array[Dictionary] = reactor_hall.get_stock_resupply_bays()
	var total_silos: int = 0
	for b: Dictionary in bays:
		total_silos += int(b.get("silo_count", 0))
	var contract_ok: bool = bays.size() == 3 and total_silos == 24

	var trimesh_cnt: int = _count_trimesh_shapes(reactor_hall)
	var proxy_cnt: int = reactor_hall.get_collision_proxy_count()
	var proxy_ok: bool = trimesh_cnt == 0 and proxy_cnt >= 50

	var space: PhysicsDirectSpaceState3D = turbine_scene.get_world_3d().direct_space_state
	var ray_specs: Array[Array] = [
		["WestCathedralWall", Vector3(-18.0, 2.0, -55.0 + hall_shift_z), Vector3(-22.0, 2.0, -55.0 + hall_shift_z)],
		["EastCathedralWall", Vector3(18.0, 2.0, -55.0 + hall_shift_z), Vector3(22.0, 2.0, -55.0 + hall_shift_z)],
		["NorthRailPortal", Vector3(-9.5, 2.5, -121.0 + hall_shift_z), Vector3(-9.5, 2.5, -128.0 + hall_shift_z)],
		["TVS_StockBay_B", Vector3(13.5, 2.0, -58.0 + hall_shift_z), Vector3(18.5, 2.0, -58.0 + hall_shift_z)],
		["TK6_NorthCask", Vector3(-5.0, 2.0, -77.5 + hall_shift_z), Vector3(-10.0, 2.0, -77.5 + hall_shift_z)],
		["NorthRailDispatchConsole", Vector3(-2.0, 0.8, -118.0 + hall_shift_z), Vector3(-5.2, 0.8, -118.0 + hall_shift_z)],
		["ForkliftChargerVZG84", Vector3(-17.5, 0.8, -88.0 + hall_shift_z), Vector3(-20.5, 0.8, -88.0 + hall_shift_z)],
		["TunnelBulkhead", Vector3(-15.5, 4.0, -176.0 + hall_shift_z), Vector3(-16.2, 4.0, -182.5 + hall_shift_z)],
	]
	var missing_rays: Array[String] = []
	for rs: Array in ray_specs:
		var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(rs[1] as Vector3, rs[2] as Vector3, 1)
		if space.intersect_ray(q).is_empty():
			missing_rays.append(str(rs[0]))

	# Walk from Reactor Entry -> West of Elena -> North 14m Forklift Lane (avoiding RZM & OpenMaintStanchion)
	player.global_position = Vector3(-4.0, 0.04, -44.0 + hall_shift_z)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 3)
	await _walk_player_to_xz(player, tree, Vector2(-4.0, -72.0 + hall_shift_z), 520)
	await _walk_player_to_xz(player, tree, Vector2(0.5, -82.0 + hall_shift_z), 280)
	await _walk_player_to_xz(player, tree, Vector2(0.5, -114.0 + hall_shift_z), 560)
	var walk_ok: bool = player.global_position.z <= (-111.5 + hall_shift_z) and absf(player.global_position.y) < 0.18

	# Verify completely flat East unloading apron (Y = 0.0) with zero raised rail ties
	var apron_ok: bool = true
	for az: float in [-80.0, -94.0, -110.0, -120.0]:
		for ax: float in [-6.5, -2.0, 2.5]:
			var aq: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
				Vector3(ax, 1.5, az + hall_shift_z),
				Vector3(ax, -1.0, az + hall_shift_z),
				1
			)
			var ahit: Dictionary = space.intersect_ray(aq)
			if ahit.is_empty() or absf((ahit["position"] as Vector3).y) > 0.04:
				apron_ok = false

	_record(
		failures,
		"1_STOCK_WING_AND_ANALYTICAL_JOLT",
		contract_ok and proxy_ok and missing_rays.is_empty() and walk_ok and apron_ok,
		"bays=%d silos=%d trimesh=%d proxies=%d missing_rays=%s walk_ok=%s apron_ok=%s pos=%s" % [
			bays.size(),
			total_silos,
			trimesh_cnt,
			proxy_cnt,
			str(missing_rays),
			str(walk_ok),
			str(apron_ok),
			str(player.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		]
	)

	# ------------------------------------------------------------------
	# 1B. Motorized Twin Blast Doors, Tunnel Aperture & Dispatch Console
	# ------------------------------------------------------------------
	reactor_hall.close_rail_blast_doors(true)
	await _wait_physics_frames(tree, 2)
	var q_portal: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		Vector3(-9.5, 2.5, -121.0 + hall_shift_z),
		Vector3(-9.5, 2.5, -148.0 + hall_shift_z),
		1
	)
	var hit_closed: Dictionary = space.intersect_ray(q_portal)
	var closed_blocks: bool = (not reactor_hall.is_rail_blast_doors_open()) and (not hit_closed.is_empty()) and absf((hit_closed["position"] as Vector3).z - (-126.2 + hall_shift_z)) < 1.0

	reactor_hall.qa_set_rail_dispatch_lever(true, true)
	await _wait_physics_frames(tree, 2)
	var hit_open: Dictionary = space.intersect_ray(q_portal)
	var open_clears: bool = reactor_hall.is_rail_blast_doors_open() and hit_open.is_empty()

	reactor_hall.set_rail_semaphore_state("ARRIVING")
	var sem_ok: bool = reactor_hall.get_rail_semaphore_state() == "ARRIVING"
	var dock_contract: Dictionary = reactor_hall.get_rail_dock_contract()
	var dock_ok: bool = is_equal_approx(float(dock_contract.get("track_center_x", 0.0)), -9.5) and is_equal_approx(float(dock_contract.get("tunnel_z_end", 0.0)), -181.0) and bool(dock_contract.get("doors_open", false))
	var console_bodies: Dictionary = reactor_hall.qa_get_rail_dispatch_console_bodies()
	var lever_body: StaticBody3D = console_bodies.get("lever") as StaticBody3D
	var toggle_body: StaticBody3D = console_bodies.get("toggle") as StaticBody3D
	var console_ok: bool = lever_body != null and lever_body.is_in_group("3d_interactables") and toggle_body != null and toggle_body.is_in_group("3d_interactables")

	reactor_hall.set_rail_semaphore_state("TUNNEL")
	reactor_hall.close_rail_blast_doors(true)
	await _wait_physics_frames(tree, 2)
	var hit_reclosed: Dictionary = space.intersect_ray(q_portal)
	var reclose_ok: bool = (not reactor_hall.is_rail_blast_doors_open()) and (not hit_reclosed.is_empty())

	_record(
		failures,
		"1B_MOTORIZED_BLAST_PORTAL_AND_CONSOLE",
		closed_blocks and open_clears and sem_ok and dock_ok and console_ok and reclose_ok,
		"closed_blocks=%s open_clears=%s sem_ok=%s dock_ok=%s console_ok=%s reclose_ok=%s" % [
			str(closed_blocks), str(open_clears), str(sem_ok), str(dock_ok), str(console_ok), str(reclose_ok)
		]
	)

	# ------------------------------------------------------------------
	# 1C. Monumental East L-Wing Expansion (Area >= 3,780 m^2, Empty Floor, Roof Rafters, Walkability)
	# ------------------------------------------------------------------
	var ew_bounds: AABB = reactor_hall.get_east_wing_bounds()
	var ew_area: float = ew_bounds.size.x * ew_bounds.size.z
	var ew_area_ok: bool = ew_area >= 3780.0 and ew_bounds.size.x >= 90.0 and ew_bounds.size.z >= 42.0

	player.global_position = Vector3(12.0, 0.04, -104.0 + hall_shift_z)
	player.velocity = Vector3.ZERO
	if turbine_scene.has_method("_update_floor_culling"):
		turbine_scene.call("_update_floor_culling")
	await _wait_physics_frames(tree, 4)

	var ew_wall_rays_ok: bool = true
	for ew_ray: Array in [
		["EastWingFarEastWall", Vector3(110.0, 3.0, -104.0 + hall_shift_z), Vector3(117.0, 3.0, -104.0 + hall_shift_z)],
		["EastWingNorthWall", Vector3(68.0, 3.0, -122.0 + hall_shift_z), Vector3(68.0, 3.0, -128.0 + hall_shift_z)],
		["EastWingSouthWall", Vector3(68.0, 3.0, -86.0 + hall_shift_z), Vector3(68.0, 3.0, -80.0 + hall_shift_z)],
	]:
		var ew_q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ew_ray[1] as Vector3, ew_ray[2] as Vector3, 1)
		if space.intersect_ray(ew_q).is_empty():
			ew_wall_rays_ok = false

	var ew_floor_ok: bool = true
	for fx: float in [35.0, 68.0, 102.0]:
		var fq: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			Vector3(fx, 8.0, -104.0 + hall_shift_z),
			Vector3(fx, -1.0, -104.0 + hall_shift_z),
			1
		)
		var fhit: Dictionary = space.intersect_ray(fq)
		if fhit.is_empty() or absf((fhit["position"] as Vector3).y) > 0.04:
			ew_floor_ok = false

	# Verify Grand L-Junction MainOpen is wide open at walk level (X = 16..28, Z = -104.0, Y = 2.0)
	var junction_q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		Vector3(16.0, 2.0, -104.0 + hall_shift_z),
		Vector3(28.0, 2.0, -104.0 + hall_shift_z),
		1
	)
	var junction_clear: bool = space.intersect_ray(junction_q).is_empty()

	await _walk_player_to_xz(player, tree, Vector2(106.0, -104.0 + hall_shift_z), 1400)
	var ew_walk_ok: bool = player.global_position.x >= 103.5 and absf(player.global_position.y) < 0.18

	# Verify WestBoothIndustrialStaircase mid-flight & upper landing guardrails block fall-throughs
	var booth_guards_ok: bool = true
	player.global_position = Vector3(-11.425, 2.34, -45.50 + hall_shift_z)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-13.10, -45.50 + hall_shift_z), 65)
	if player.global_position.x < -11.95:
		booth_guards_ok = false
	player.global_position = Vector3(-11.425, 2.34, -45.50 + hall_shift_z)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-9.80, -45.50 + hall_shift_z), 65)
	if player.global_position.x > -10.90:
		booth_guards_ok = false
	player.global_position = Vector3(-11.65, 4.64, -50.00 + hall_shift_z)
	player.velocity = Vector3.ZERO
	await _wait_physics_frames(tree, 2)
	await _walk_player_to_xz(player, tree, Vector2(-13.60, -50.00 + hall_shift_z), 65)
	if player.global_position.x < -12.48:
		booth_guards_ok = false

	_record(
		failures,
		"1C_EAST_L_WING_EXPANSION",
		ew_area_ok and ew_wall_rays_ok and ew_floor_ok and junction_clear and ew_walk_ok and booth_guards_ok,
		"area=%.0f wall_rays=%s floor_ok=%s junction_clear=%s walk_ok=%s booth_guards=%s pos=%s" % [
			ew_area,
			str(ew_wall_rays_ok),
			str(ew_floor_ok),
			str(junction_clear),
			str(ew_walk_ok),
			str(booth_guards_ok),
			str(player.global_position.snapped(Vector3(0.01, 0.01, 0.01))),
		]
	)

	# ------------------------------------------------------------------
	# 2. Floor Culling Across Gigantic Wing, Facility Blackout & Shadow Budget
	# ------------------------------------------------------------------
	var cull_ok: bool = true
	if entry_camera != null:
		entry_camera.current = true
		for cpos: Vector3 in [
			Vector3(0.0, 2.2, -55.0 + hall_shift_z),
			Vector3(0.5, 2.2, -114.0 + hall_shift_z),
			Vector3(-12.0, 16.5, -104.0 + hall_shift_z),
			Vector3(-11.0, 3.5, -148.0 + hall_shift_z),
			Vector3(-11.0, 6.2, -54.5 + hall_shift_z),
			Vector3(68.0, 2.2, -104.0 + hall_shift_z),
			Vector3(108.0, 16.0, -104.0 + hall_shift_z),
			Vector3(90.0, 2.2, -120.0 + hall_shift_z),
		]:
			entry_camera.look_at_from_position(cpos, Vector3(0.0, 2.0, -54.5 + hall_shift_z), Vector3.UP)
			if turbine_scene.has_method("_update_floor_culling"):
				turbine_scene.call("_update_floor_culling")
			if not reactor_hall.visible:
				cull_ok = false
				break

	var saved_fac: float = GameState.facility_mw
	GameState.facility_mw = 0.0
	if turbine_scene.has_method("_update_dynamic_facility_lighting"):
		turbine_scene.call("_update_dynamic_facility_lighting", 0.05)
	var blackout_ok: bool = true
	for fl: Dictionary in reactor_hall.get_facility_lights():
		var lt: Light3D = fl.get("light") as Light3D
		if is_instance_valid(lt) and lt.light_energy > 0.25:
			blackout_ok = false
			break
	GameState.facility_mw = saved_fac
	if turbine_scene.has_method("_update_dynamic_facility_lighting"):
		turbine_scene.call("_update_dynamic_facility_lighting", 0.05)

	var shadow_casters: int = _count_shadow_lights(reactor_hall)
	var shadow_ok: bool = shadow_casters <= 2
	_record(
		failures,
		"2_CULLING_BLACKOUT_AND_SHADOW_BUDGET",
		cull_ok and blackout_ok and shadow_ok,
		"cull_ok=%s blackout_ok=%s shadows=%d" % [str(cull_ok), str(blackout_ok), shadow_casters]
	)

	# ------------------------------------------------------------------
	# 3. Sustained Native 4K FPS Benchmark (>= 60.0 FPS across all 8 angles)
	# ------------------------------------------------------------------
	var min_fps: float = 999.0
	var shots: Array[Array] = [
		["rh_01_cathedral_entry", Vector3(0.0, 2.2, -39.5 + hall_shift_z), Vector3(0.0, 5.2, -62.0 + hall_shift_z), 74.0],
		["rh_02_elena_and_rzm", Vector3(6.2, 4.4, -40.8 + hall_shift_z), Vector3(-1.2, 2.8, -56.0 + hall_shift_z), 70.0],
		["rh_03_booth_exterior_and_crane", Vector3(13.5, 3.2, -46.0 + hall_shift_z), Vector3(-10.5, 9.0, -56.0 + hall_shift_z), 74.0],
		["rh_04_booth_north_balcony", Vector3(-9.2, 6.2, -57.0 + hall_shift_z), Vector3(1.0, 2.5, -96.0 + hall_shift_z), 72.0],
		["rh_05_pool_and_east_decon", Vector3(4.2, 3.8, -44.0 + hall_shift_z), Vector3(13.5, 1.2, -55.0 + hall_shift_z), 70.0],
		["rh_06_north_tvs_stock_bays", Vector3(8.5, 3.8, -42.0 + hall_shift_z), Vector3(17.2, 2.8, -58.0 + hall_shift_z), 72.0],
		["rh_07_north_rail_cargo_portal", Vector3(3.0, 3.8, -104.0 + hall_shift_z), Vector3(-8.5, 4.2, -125.0 + hall_shift_z), 72.0],
		["rh_08_cathedral_roof_truss_crane", Vector3(15.5, 13.5, -42.0 + hall_shift_z), Vector3(-6.0, 11.0, -98.0 + hall_shift_z), 76.0],
		["rh_09_north_rail_tunnel_open", Vector3(-9.5, 3.4, -108.0 + hall_shift_z), Vector3(-12.5, 3.8, -162.0 + hall_shift_z), 72.0],
		["rh_10_east_wing_l_junction", Vector3(-4.5, 4.2, -104.0 + hall_shift_z), Vector3(68.0, 8.5, -104.0 + hall_shift_z), 76.0],
		["rh_11_east_wing_cathedral_vista", Vector3(26.0, 3.4, -87.5 + hall_shift_z), Vector3(114.0, 9.5, -115.0 + hall_shift_z), 76.0],
		["rh_12_east_wing_roof_rafters_lights", Vector3(36.0, 6.8, -89.5 + hall_shift_z), Vector3(92.0, 23.6, -111.0 + hall_shift_z), 78.0],
		["rh_13_east_wing_reverse_to_elena", Vector3(84.0, 4.4, -104.0 + hall_shift_z), Vector3(-9.5, 4.2, -104.0 + hall_shift_z), 74.0],
	]
	if DisplayServer.get_name() != "headless":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.qa_shots"))
	var capture_names: Array[String] = [
		"rh_05_pool_and_east_decon",
		"rh_10_east_wing_l_junction",
		"rh_11_east_wing_cathedral_vista",
		"rh_12_east_wing_roof_rafters_lights",
		"rh_13_east_wing_reverse_to_elena",
	]
	for chk: Array in shots:
		if str(chk[0]) == "rh_09_north_rail_tunnel_open":
			reactor_hall.open_rail_blast_doors(true)
			reactor_hall.set_rail_semaphore_state("ARRIVING")
		if entry_camera != null:
			entry_camera.fov = float(chk[3])
			entry_camera.look_at_from_position(chk[1] as Vector3, chk[2] as Vector3, Vector3.UP)
		if turbine_scene.has_method("_update_floor_culling"):
			turbine_scene.call("_update_floor_culling")
		for _wi: int in range(20):
			await tree.process_frame
		var t_acc: float = 0.0
		var f_cnt: int = 0
		for _fi: int in range(45):
			await tree.process_frame
			t_acc += turbine_scene.get_process_delta_time()
			f_cnt += 1
		var shot_name: String = str(chk[0])
		if DisplayServer.get_name() != "headless" and capture_names.has(shot_name) and turbine_scene.get_viewport() != null:
			var img: Image = turbine_scene.get_viewport().get_texture().get_image()
			if img != null:
				img.save_png(ProjectSettings.globalize_path("res://.qa_shots/%s.png" % shot_name))
		var avg_fps: float = float(f_cnt) / maxf(t_acc, 0.0001)
		if avg_fps < min_fps:
			min_fps = avg_fps
		print("[QA-REACTOR-PERF] %s sustained_fps=%.1f dc=%d prims=%d" % [
			shot_name,
			avg_fps,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		])
		if str(chk[0]) == "rh_09_north_rail_tunnel_open":
			reactor_hall.set_rail_semaphore_state("TUNNEL")
			reactor_hall.close_rail_blast_doors(true)

	var perf_ok: bool = DisplayServer.get_name() == "headless" or min_fps >= 60.0
	_record(failures, "3_SUSTAINED_4K_60FPS", perf_ok, "min_fps=%.1f (target>=60.0)" % min_fps)

	player.global_transform = saved_xf
	player.velocity = saved_vel
	player.collision_mask = saved_mask
	if prev_cam != null and is_instance_valid(prev_cam):
		prev_cam.current = true

	return {"passed": failures.is_empty(), "failures": failures}


static func _record(failures: Array[String], tag: String, ok: bool, detail: String) -> void:
	if ok:
		print("[QA-REACTOR-HALL-TEST] PASS %s: %s" % [tag, detail])
	else:
		print("[QA-REACTOR-HALL-TEST] FAIL %s: %s" % [tag, detail])
		failures.append("%s: %s" % [tag, detail])


static func _wait_physics_frames(tree: SceneTree, count: int) -> void:
	for _i: int in range(count):
		await tree.physics_frame


static func _walk_player_to_xz(player: CharacterBody3D, tree: SceneTree, target_xz: Vector2, max_frames: int) -> void:
	var dt: float = 1.0 / 60.0
	for _i: int in range(max_frames):
		var delta_xz: Vector2 = target_xz - Vector2(player.global_position.x, player.global_position.z)
		var dist: float = delta_xz.length()
		if dist <= 0.14:
			break
		var dir: Vector2 = delta_xz / dist
		player.velocity.x = dir.x * WALK_SPEED
		player.velocity.z = dir.y * WALK_SPEED
		if not player.is_on_floor():
			player.velocity.y -= GRAVITY * dt
		else:
			player.velocity.y = -0.35
		player.move_and_slide()
		await tree.physics_frame
	player.velocity = Vector3.ZERO


static func _count_trimesh_shapes(root: Node) -> int:
	var c: int = 0
	if root is CollisionShape3D:
		var cs: CollisionShape3D = root as CollisionShape3D
		if cs.shape is ConcavePolygonShape3D:
			c += 1
	for ch: Node in root.get_children():
		c += _count_trimesh_shapes(ch)
	return c


static func _count_shadow_lights(root: Node) -> int:
	var c: int = 0
	if root is Light3D:
		var lt: Light3D = root as Light3D
		if lt.visible and lt.shadow_enabled:
			c += 1
	for ch: Node in root.get_children():
		c += _count_shadow_lights(ch)
	return c
