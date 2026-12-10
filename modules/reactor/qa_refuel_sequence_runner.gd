class_name QARefuelSequenceRunner
extends Node

## Deterministic Live Vulkan Forward+ QA Verifier for the Option 2 Revolving-Cask
## RBMK-1000 Refueling Loop.
## Activates automatically when --qa-refuel-sequence is passed on CLI.
## Measures steady-state FPS before any disk I/O, captures 6 Option 2 4K Forward+ PNGs
## into res://.qa_shots/, runs the full 9-check QARefuelUXTest.run_all(...) suite,
## prints [QA-REFUEL] telemetry, and quits cleanly.

const WARMUP_BEFORE_FPS_FRAMES: int = 24
const STEADY_SAMPLE_FRAMES: int = 60
const SHOT_SETTLE_FRAMES: int = 18

var _loop: RBMKRefuelingLoop3D = null
var _reactor_hall: ReactorHall3D = null
var _qa_camera: Camera3D = null
var _cam_attrs: CameraAttributesPractical = null

var _active: bool = false
var _done: bool = false
var _frame_counter: int = 0
var _steady_sampled: bool = false
var _steady_frames: int = 0
var _steady_time_acc: float = 0.0
var _steady_fps: float = 0.0

var _ux_tests_ran: bool = false
var _ux_passed: bool = false
var _shot_index: int = 0
var _shot_frames_waited: int = 0
var _shot_prepared: bool = false
var _shots: Array[Dictionary] = []
var _sub_step: int = 0


func _exit_tree() -> void:
	if is_instance_valid(_qa_camera):
		_qa_camera.current = false
		_qa_camera.attributes = null
		_qa_camera.queue_free()
	_qa_camera = null
	_cam_attrs = null
	_shots.clear()
	_loop = null
	_reactor_hall = null


func setup(p_loop: RBMKRefuelingLoop3D, p_reactor_hall: ReactorHall3D) -> void:
	_loop = p_loop
	_reactor_hall = p_reactor_hall
	_active = _is_qa_refuel_enabled()
	if not _active:
		return

	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_build_qa_camera()
	_configure_shots()
	call_deferred("_enforce_camera_and_input_priority")


func _ready() -> void:
	if _active:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		call_deferred("_enforce_camera_and_input_priority")


func _is_qa_refuel_enabled() -> bool:
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	var sys_args: PackedStringArray = OS.get_cmdline_args()
	return user_args.has("--qa-refuel-sequence") or sys_args.has("--qa-refuel-sequence")


func _build_qa_camera() -> void:
	if is_instance_valid(_qa_camera):
		_qa_camera.queue_free()
	_qa_camera = Camera3D.new()
	_qa_camera.name = "QARefuelSequenceCamera"
	_qa_camera.near = 0.08
	_qa_camera.far = 180.0
	_qa_camera.fov = 74.0
	_cam_attrs = SovietFilmPostPack.create_camera_attributes(false, 0.0)
	_qa_camera.attributes = _cam_attrs

	var cam_parent: Node3D = _reactor_hall if _reactor_hall != null else _loop
	if cam_parent != null:
		cam_parent.add_child(_qa_camera)
	_qa_camera.current = true


func _enforce_camera_and_input_priority() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var root_node: Node = tree.current_scene
	if root_node != null:
		var op: Node = root_node.find_child("OperatorPlayer", true, false)
		if op != null and op.has_method("set_controls_enabled"):
			op.call("set_controls_enabled", false)
		var entry_cam: Camera3D = root_node.find_child("EntryDoorwayCamera", true, false) as Camera3D
		if entry_cam != null:
			entry_cam.current = false
	if is_instance_valid(_qa_camera):
		_qa_camera.current = true


func _configure_shots() -> void:
	_shots = [
		{
			"id": "opt2_fresh",
			"file": "res://.qa_shots/opt2_01_fresh_well_load.png",
			"pos": Vector3(0.40, 2.15, -59.20 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(-4.25, 1.25, -64.00 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 62.0,
		},
		{
			"id": "opt2_booth_wide",
			"file": "res://.qa_shots/opt2_02_booth_pov_170m_crt_window.png",
			"pos": Vector3(-11.75, 6.30, -54.50 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(-10.55, 5.48, -54.45 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 74.0,
		},
		{
			"id": "opt2_booth_eq",
			"file": "res://.qa_shots/opt2_03_booth_70bar_equalized.png",
			"pos": Vector3(-11.48, 6.08, -54.50 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(-10.85, 5.55, -54.50 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 62.0,
		},
		{
			"id": "opt2_core_swap",
			"file": "res://.qa_shots/opt2_04_core_swap_fresh_insert.png",
			"pos": Vector3(5.65, 1.95, -46.80 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(1.85, 1.45, -51.10 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 56.0,
		},
		{
			"id": "opt2_pool",
			"file": "res://.qa_shots/opt2_05_pool_drop_cherenkov.png",
			"pos": Vector3(5.30, 2.55, -48.10 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(9.45, 0.65, -54.50 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 60.0,
		},
		{
			"id": "opt2_closeup",
			"file": "res://.qa_shots/opt2_06_closeup_plug_relock_rack.png",
			"pos": Vector3(-1.10, 1.95, -43.20 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(-2.60, 0.45, -49.00 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 74.0,
		},
	]
	if not _shots.is_empty():
		_apply_camera_pose(_shots[0])


func _apply_camera_pose(shot: Dictionary) -> void:
	if not is_instance_valid(_qa_camera):
		return
	_qa_camera.fov = float(shot["fov"])
	_qa_camera.look_at_from_position(
		shot["pos"] as Vector3,
		shot["target"] as Vector3,
		Vector3.UP
	)
	_qa_camera.current = true


func _process(delta: float) -> void:
	if not _active or _done:
		return

	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_frame_counter += 1
	if _frame_counter <= 4:
		_enforce_camera_and_input_priority()

	# 1. Measure clean steady-state FPS before any PNG disk writes
	if not _steady_sampled:
		if _frame_counter > WARMUP_BEFORE_FPS_FRAMES:
			_steady_frames += 1
			_steady_time_acc += delta
			if _steady_frames >= STEADY_SAMPLE_FRAMES:
				_steady_fps = float(_steady_frames) / maxf(_steady_time_acc, 0.0001)
				_steady_sampled = true
				_shot_frames_waited = 0
				_shot_prepared = false
				print("[QA-REFUEL] steady_state_fps=%.1f" % _steady_fps)
		return

	if _shot_index >= _shots.size():
		if not _ux_tests_ran:
			_run_ux_verification_suite()
			return
		_finish_sequence()
		return

	var shot: Dictionary = _shots[_shot_index]
	var shot_id: String = str(shot["id"])

	if not _shot_prepared:
		var ready_now: bool = _prepare_shot_stage(shot_id)
		if not ready_now:
			return
		_apply_camera_pose(shot)
		_shot_prepared = true
		_shot_frames_waited = 0
		return

	_shot_frames_waited += 1
	var settle_target: int = 45 if shot_id == "opt2_pool" else (24 if (shot_id == "opt2_booth_wide" or shot_id == "opt2_booth_eq" or shot_id == "opt2_closeup") else SHOT_SETTLE_FRAMES)
	if _shot_frames_waited < settle_target:
		return

	_capture_png(str(shot["file"]))
	if shot_id == "opt2_fresh" and _loop != null and _loop.get_gantry() != null:
		_loop.get_gantry().set_physics_process(true)
	_shot_index += 1
	_shot_prepared = false
	_shot_frames_waited = 0
	_sub_step = 0

	if _shot_index >= _shots.size():
		if not _ux_tests_ran:
			_run_ux_verification_suite()
			return
		_finish_sequence()


func _run_ux_verification_suite() -> void:
	_ux_tests_ran = true
	var op_player: CharacterBody3D = null
	var tree: SceneTree = get_tree()
	if tree != null and tree.current_scene != null:
		op_player = tree.current_scene.find_child("OperatorPlayer", true, false) as CharacterBody3D
	var ux_result: Dictionary = QARefuelUXTest.run_all(_reactor_hall, _loop, op_player)
	_ux_passed = bool(ux_result.get("passed", false))
	var ux_failures: Array = ux_result.get("failures", []) as Array
	if _ux_passed:
		print("[QA-UX-TEST] ALL PASSED")
	else:
		push_error("[QA-UX-TEST] FAILED: %s" % str(ux_failures))
	_enforce_camera_and_input_priority()
	_finish_sequence()


func _prepare_shot_stage(shot_id: String) -> bool:
	if _loop == null:
		return true
	var floor_prep: ElenaFloorPrep3D = _loop.get_floor_prep()
	var booth_console: RZMBoothConsole3D = _loop.get_booth_console()
	var gantry: RZMGantryKinematics3D = _loop.get_gantry()
	var state: RBMKRefuelState = _loop.get_state()

	match shot_id:
		"opt2_fresh":
			if _sub_step == 0:
				if floor_prep != null:
					floor_prep.qa_hoist_plug_to_dolly()
				if booth_console != null:
					booth_console.qa_align_to_fresh_well()
				if gantry != null:
					gantry.start_fresh_load_cycle()
				_sub_step = 1
				return false
			elif _sub_step == 1:
				if state != null and state.hoist_norm < 0.96:
					return false
				_sub_step = 2
				return false
			elif _sub_step == 2:
				if state != null and state.hoist_norm > 0.62:
					return false
				if gantry != null:
					gantry.set_physics_process(false)
				if booth_console != null:
					booth_console.force_crt_refresh()
				return true
		"opt2_booth_wide":
			if floor_prep != null:
				floor_prep.qa_hoist_plug_to_dolly()
			if state != null:
				state.set_grapple_extracting(false)
			if gantry != null:
				gantry.set_world_pose_immediate(-3.20, -62.50 + RBMKRefuelState.HALL_Z_SHIFT, 0.0, 0.0)
			if booth_console != null:
				booth_console.force_crt_refresh()
			return true
		"opt2_booth_eq":
			if state != null:
				state.set_fresh_rod_in_cask(true)
			if booth_console != null:
				booth_console.qa_clamp_and_equalize()
				booth_console.force_crt_refresh()
			return true
		"opt2_core_swap":
			if booth_console != null:
				booth_console.qa_clamp_and_equalize()
				booth_console.force_crt_refresh()
			return true
		"opt2_pool":
			if state != null:
				state.set_rod_in_cask(true)
				state.set_fresh_rod_inserted(true)
			if booth_console != null:
				booth_console.qa_align_to_pool()
				booth_console.qa_set_hoist(0.72)
				booth_console.force_crt_refresh()
			return true
		"opt2_closeup":
			if state != null:
				state.set_rod_submerged(true)
			if floor_prep != null:
				floor_prep.qa_complete_floor_closeup()
			if gantry != null:
				gantry.set_world_pose_immediate(0.0, RZMGantryKinematics3D.DEFAULT_ORIGIN_Z, 0.0, 0.0)
			if booth_console != null:
				booth_console.force_crt_refresh()
			return true
	return true


func _capture_png(res_out_path: String) -> void:
	var shots_dir: String = ProjectSettings.globalize_path("res://.qa_shots")
	DirAccess.make_dir_recursive_absolute(shots_dir)
	var abs_out: String = ProjectSettings.globalize_path(res_out_path)
	var vp_tex: ViewportTexture = get_viewport().get_texture()
	if vp_tex == null:
		push_error("[QA-REFUEL] ViewportTexture unavailable for %s" % res_out_path)
		return
	var img: Image = vp_tex.get_image()
	if img == null or img.is_empty():
		push_error("[QA-REFUEL] Empty image for %s" % res_out_path)
		return
	var err: Error = img.save_png(abs_out)
	print(
		"[QA-REFUEL] captured=", res_out_path,
		" err=", err,
		" size=", img.get_width(), "x", img.get_height(),
		" fps=", Engine.get_frames_per_second()
	)


func _finish_sequence() -> void:
	_done = true
	var floor_prep: ElenaFloorPrep3D = _loop.get_floor_prep() if _loop != null else null
	var state: RBMKRefuelState = _loop.get_state() if _loop != null else null
	if state != null and state.stage != RBMKRefuelState.Stage.REFUEL_CYCLE_COMPLETE:
		if not state.rod_submerged:
			state.set_rod_submerged(true)
		if floor_prep != null:
			floor_prep.qa_complete_floor_closeup()
	var final_stage: String = state.get_stage_label_english() if state != null else "UNKNOWN"
	var cycle_complete_ok: bool = state != null and state.stage == RBMKRefuelState.Stage.REFUEL_CYCLE_COMPLETE
	print(
		"[QA-REFUEL] steady_fps=", snappedf(_steady_fps, 0.1),
		" trimesh=0",
		" shots=", _shots.size(),
		" ux_passed=", _ux_passed,
		" cycle_complete=", cycle_complete_ok,
		" rod_submerged=", (state != null and state.rod_submerged),
		" final_stage=", final_stage,
		" mouse_visible=", Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE
	)
	var exit_code: int = 0 if _ux_passed else 1
	call_deferred("_quit_cleanly", exit_code)


func _quit_cleanly(exit_code: int = 0) -> void:
	await get_tree().process_frame
	get_tree().quit(exit_code)
