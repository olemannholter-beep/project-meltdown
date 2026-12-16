class_name QARefuelUXTest
extends Node

## End-to-End Option 2 Revolving-Cask First-Person Camera & PhysicsRayQueryParameters3D
## UX Verification Suite for the Sector 84 RBMK-1000 Refueling Loop.
##
## Uses real OperatorPlayer eye-height transforms (Y_eye = 1.66m / 1.70m booth) and queries
## (1 << 0) | (1 << 1) excluding player.get_rid() (identical to TurbineHallPlayerController)
## to verify all 9 Option 2 checks: manual floor prep, booth stair walk, 10-button Layer-2
## raycasts, window-relative steer text & bore cam orientation, Fresh Well load, 0->70 BAR
## equalization interlock, single-press Extract Spent & Revolving-Drum Insert Fresh,
## 70->0 BAR vent/unclamp & Pool drop, and full Floor Close-Up (reinstall, relock 90->0,
## upright A-Frame rack stow).

const EYE_HEIGHT_M: float = 1.66
const BOOTH_EYE_HEIGHT_M: float = 1.70
const RAY_MASK_INTERACT: int = (1 << 0) | (1 << 1)
const FLOOR_RAY_MAX_M: float = 6.5
const BOOTH_RAY_MAX_M: float = 4.5
const WALK_SPEED_MPS: float = 4.2
const WALK_GRAVITY: float = 18.0

const STAGING_WRENCH_STAND_POS: Vector3 = Vector3(-6.95, 0.02, -45.20 + RBMKRefuelState.HALL_Z_SHIFT)
const STAGING_DOLLY_STAND_POS: Vector3 = Vector3(-5.00, 0.02, -45.35 + RBMKRefuelState.HALL_Z_SHIFT)
const CH_24_41_STAND_POS: Vector3 = Vector3(2.25, 0.02, -49.35 + RBMKRefuelState.HALL_Z_SHIFT)
const STAIR_FOOT_POS: Vector3 = Vector3(-11.425, 0.05, -41.20 + RBMKRefuelState.HALL_Z_SHIFT)
const BOOTH_CONSOLE_STAND_POS: Vector3 = Vector3(-11.75, 4.60, -54.50 + RBMKRefuelState.HALL_Z_SHIFT)

const BUTTON_IDS: Array[String] = [
	"forward",
	"backward",
	"left",
	"right",
	"clamp_seal",
	"unclamp_raise",
	"load_fresh",
	"extract_spent",
	"insert_fresh",
	"drop_pool",
]


class _FaultSpy extends RefCounted:
	var count: int = 0
	var last_reason: String = ""

	func on_fault(reason: String) -> void:
		count += 1
		last_reason = reason


static func run_all(
	reactor_hall: ReactorHall3D,
	refuel_loop: RBMKRefuelingLoop3D,
	player: CharacterBody3D
) -> Dictionary:
	var failures: Array[String] = []

	if reactor_hall == null or not is_instance_valid(reactor_hall):
		_record_result(failures, "PRECHECK", false, "ReactorHall3D is null")
		return {"passed": false, "failures": failures}
	if refuel_loop == null or not is_instance_valid(refuel_loop):
		_record_result(failures, "PRECHECK", false, "RBMKRefuelingLoop3D is null")
		return {"passed": false, "failures": failures}

	var world: World3D = reactor_hall.get_world_3d()
	if world == null:
		_record_result(failures, "PRECHECK", false, "World3D unavailable")
		return {"passed": false, "failures": failures}

	var state: RBMKRefuelState = refuel_loop.get_state()
	var floor_prep: ElenaFloorPrep3D = refuel_loop.get_floor_prep()
	var gantry: RZMGantryKinematics3D = refuel_loop.get_gantry()
	var booth_console: RZMBoothConsole3D = refuel_loop.get_booth_console()
	var spent_fuel_rig: RBMKSpentFuelRig3D = refuel_loop.get_spent_fuel_rig()
	var ch_24_41: ElenaChannelSocket3D = reactor_hall.get_hero_channel(RBMKRefuelState.CHANNEL_ID_HERO)
	var dolly_node: Node3D = reactor_hall.get_dolly_node()
	var wrench_node: Node3D = reactor_hall.get_wrench_node()

	if (
		state == null
		or floor_prep == null
		or gantry == null
		or booth_console == null
		or spent_fuel_rig == null
		or ch_24_41 == null
		or dolly_node == null
		or wrench_node == null
	):
		_record_result(failures, "PRECHECK", false, "Missing refuel loop subsystems, tools, or CH 24-41")
		return {"passed": false, "failures": failures}

	# Resolve real OperatorPlayer or construct a disposable matching CharacterBody3D if standalone
	var active_player: CharacterBody3D = player
	var temp_player: CharacterBody3D = null
	if active_player == null or not is_instance_valid(active_player):
		temp_player = _create_fallback_player()
		reactor_hall.add_child(temp_player)
		active_player = temp_player

	var player_cam: Camera3D = _resolve_player_camera(active_player)
	if player_cam == null:
		_cleanup_temp_player(reactor_hall, temp_player)
		_record_result(failures, "PRECHECK", false, "OperatorPlayer Camera3D unavailable")
		return {"passed": false, "failures": failures}

	# Save player & viewport camera state so we leave zero side-effects
	var saved_player_xf: Transform3D = active_player.global_transform
	var saved_player_vel: Vector3 = active_player.velocity
	var saved_player_mask: int = active_player.collision_mask
	var head_pivot: Node3D = active_player.get_node_or_null("HeadPivot") as Node3D
	var saved_head_pos: Vector3 = head_pivot.position if head_pivot != null else Vector3(0.0, EYE_HEIGHT_M, 0.0)
	var saved_head_rot: Vector3 = head_pivot.rotation if head_pivot != null else Vector3.ZERO
	var vp: Viewport = reactor_hall.get_viewport()
	var prev_cam: Camera3D = vp.get_camera_3d() if vp != null else null
	player_cam.current = true

	if active_player.has_method("set_fly_mode"):
		active_player.call("set_fly_mode", false)
	if active_player.has_method("set_crouch_toggled"):
		active_player.call("set_crouch_toggled", false)
	active_player.collision_mask = 1
	if head_pivot != null:
		head_pivot.position = Vector3(0.0, EYE_HEIGHT_M, 0.0)
		head_pivot.rotation = Vector3.ZERO

	# Ensure clean initial shift state before running interactive sequence
	floor_prep.qa_reset_to_staging_bay()
	gantry.set_world_pose_immediate(0.0, RZMGantryKinematics3D.DEFAULT_ORIGIN_Z, 0.0, 0.0)

	var floor_targets: Dictionary = floor_prep.get_interact_targets()
	var wrench_body: CollisionObject3D = floor_targets.get("wrench_body") as CollisionObject3D
	var rack_body: CollisionObject3D = floor_targets.get("rack_body") as CollisionObject3D
	var channel_body: CollisionObject3D = floor_targets.get("channel_body") as CollisionObject3D
	var dolly_body: CollisionObject3D = floor_targets.get("dolly_body") as CollisionObject3D
	var dolly_plug_body: CollisionObject3D = floor_targets.get("dolly_plug_body") as CollisionObject3D
	var dolly_walk_body: CollisionObject3D = _find_sibling_body(dolly_body, "DollyWalkBody")

	_sync_all_floor_bodies(wrench_body, rack_body, channel_body, dolly_body, dolly_walk_body, dolly_plug_body)

	# ------------------------------------------------------------------
	# 1A. T-Bar Wrench Equip, Upright Rack Putdown, Floor Drop & Re-Equip
	# ------------------------------------------------------------------
	var c1a_ok: bool = false
	var c1a_detail: String = ""
	if wrench_body != null and rack_body != null:
		var wrench_target_1: Vector3 = wrench_body.to_global(Vector3(0.0, 0.72, 0.0))
		var hit_equip1: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, STAGING_WRENCH_STAND_POS, wrench_target_1, FLOOR_RAY_MAX_M
		)
		var col_equip1: CollisionObject3D = hit_equip1.get("collider") as CollisionObject3D
		var hit_wrench1_ok: bool = (
			col_equip1 != null
			and (col_equip1.collision_layer & 2) != 0
			and (col_equip1 == wrench_body or col_equip1 == rack_body)
		)
		var equipped1: bool = (
			hit_wrench1_ok
			and floor_prep.try_interact_collider(col_equip1, true)
			and state.wrench_equipped
			and not state.wrench_in_rack
		)

		_sync_static_body_to_jolt(rack_body)
		var rack_target_w: Vector3 = rack_body.to_global(Vector3(0.0, 0.80, 0.05))
		var hit_rack: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, STAGING_WRENCH_STAND_POS, rack_target_w, FLOOR_RAY_MAX_M
		)
		var col_rack: CollisionObject3D = hit_rack.get("collider") as CollisionObject3D
		var put_back_ok: bool = (
			equipped1
			and col_rack != null
			and (col_rack.collision_layer & 2) != 0
			and col_rack == rack_body
			and floor_prep.try_interact_collider(col_rack, true)
			and not state.wrench_equipped
			and state.wrench_in_rack
		)
		_complete_floor_prep_wrench_tween(floor_prep)
		var upright_put_ok: bool = put_back_ok and wrench_node.global_transform.basis.y.dot(Vector3.UP) > 0.95

		var re_equipped_ok: bool = false
		if upright_put_ok:
			floor_prep.qa_equip_wrench()
			re_equipped_ok = state.wrench_equipped and not state.wrench_in_rack

		var dropped_ok: bool = false
		var floor_pick_ok: bool = false
		if re_equipped_ok:
			active_player.global_position = STAGING_WRENCH_STAND_POS
			_aim_player_at(active_player, player_cam, STAGING_WRENCH_STAND_POS + Vector3(0.0, EYE_HEIGHT_M, -2.0))
			dropped_ok = floor_prep.try_drop_held_item() and not state.wrench_equipped and not state.wrench_slotted
			_sync_static_body_to_jolt(wrench_body)
			if dropped_ok:
				var dropped_target: Vector3 = wrench_body.to_global(Vector3(0.0, 0.72, 0.0))
				var hit_floor_w: Dictionary = _raycast_from_standing_eye(
					world, active_player, player_cam, STAGING_WRENCH_STAND_POS + Vector3(0.0, 0.0, 0.45), dropped_target, FLOOR_RAY_MAX_M
				)
				var col_floor_w: CollisionObject3D = hit_floor_w.get("collider") as CollisionObject3D
				if col_floor_w != null and (col_floor_w.collision_layer & 2) != 0 and col_floor_w == wrench_body:
					floor_pick_ok = floor_prep.try_interact_collider(col_floor_w, true) and state.wrench_equipped

		c1a_ok = equipped1 and upright_put_ok and re_equipped_ok and dropped_ok and floor_pick_ok
		c1a_detail = "equip1=%s rack_put=%s upright=%s drop=%s floor_pick=%s" % [
			str(equipped1), str(put_back_ok), str(upright_put_ok), str(dropped_ok), str(floor_pick_ok)
		]
	else:
		c1a_detail = "wrench_body or rack_body missing"
	_record_result(failures, "1A_WRENCH_RACK_EQUIP_AND_PUTDOWN", c1a_ok, c1a_detail)

	# ------------------------------------------------------------------
	# 1A2. T-Bar Wrench Drop & Pickup Anywhere (Elevated Booth + Turbine Hall)
	# ------------------------------------------------------------------
	var c1a2_ok: bool = false
	var c1a2_detail: String = ""
	if wrench_body != null and state.wrench_equipped and vp != null:
		# 1) Elevated West Observation Booth floor (Y = 4.60m, X = -11.75 — outside old Reactor Hall clamp!)
		active_player.global_position = BOOTH_CONSOLE_STAND_POS
		_aim_player_at(active_player, player_cam, Vector3(-11.40, 4.60, -52.80 + RBMKRefuelState.HALL_Z_SHIFT))
		var drop_booth_ok: bool = floor_prep.try_drop_held_item() and not state.wrench_equipped and not state.wrench_slotted
		_complete_floor_prep_wrench_tween(floor_prep)
		_sync_static_body_to_jolt(wrench_body)
		var booth_pos: Vector3 = wrench_node.global_position
		var booth_flat: bool = absf(wrench_node.global_transform.basis.z.dot(Vector3.UP)) > 0.95
		var booth_pose_ok: bool = drop_booth_ok and booth_pos.y >= 4.55 and booth_pos.x < -10.0 and booth_flat
		var pick_booth_ok: bool = false
		if booth_pose_ok:
			var hit_booth_w: Dictionary = _raycast_from_standing_eye(
				world, active_player, player_cam, BOOTH_CONSOLE_STAND_POS, wrench_body.to_global(Vector3(0.0, 0.70, 0.0)), FLOOR_RAY_MAX_M
			)
			var col_booth_w: CollisionObject3D = hit_booth_w.get("collider") as CollisionObject3D
			if col_booth_w == wrench_body:
				pick_booth_ok = floor_prep.try_interact_collider(col_booth_w, true) and state.wrench_equipped

		# 2) Turbine Hall wet floor (Z = +10.0m — outside Reactor Hall altogether!) via screen-ray aim drop
		var drop_th_ok: bool = false
		var th_pose_ok: bool = false
		var pick_th_ok: bool = false
		var th_pos: Vector3 = Vector3.ZERO
		if pick_booth_ok:
			var th_stand: Vector3 = Vector3(4.80, 0.02, 12.00)
			active_player.global_position = th_stand
			_aim_player_at(active_player, player_cam, Vector3(4.80, 0.0, 9.80))
			drop_th_ok = floor_prep.try_drop_wrench_at_screen_pos(vp.get_visible_rect().size * 0.5, false) and not state.wrench_equipped
			_complete_floor_prep_wrench_tween(floor_prep)
			_sync_static_body_to_jolt(wrench_body)
			th_pos = wrench_node.global_position
			var th_flat: bool = absf(wrench_node.global_transform.basis.z.dot(Vector3.UP)) > 0.95
			th_pose_ok = drop_th_ok and th_pos.z > 5.0 and absf(th_pos.y - 0.042) < 0.25 and th_flat
			if th_pose_ok:
				var hit_th_w: Dictionary = _raycast_from_standing_eye(
					world, active_player, player_cam, th_stand, wrench_body.to_global(Vector3(0.0, 0.70, 0.0)), FLOOR_RAY_MAX_M
				)
				var col_th_w: CollisionObject3D = hit_th_w.get("collider") as CollisionObject3D
				if col_th_w == wrench_body:
					pick_th_ok = floor_prep.try_interact_collider(col_th_w, true) and state.wrench_equipped

		c1a2_ok = booth_pose_ok and pick_booth_ok and th_pose_ok and pick_th_ok
		c1a2_detail = "booth=%s(pos=%s,pick=%s) turbine_hall=%s(pos=%s,pick=%s)" % [
			str(booth_pose_ok), str(booth_pos.snapped(Vector3(0.01, 0.01, 0.01))), str(pick_booth_ok),
			str(th_pose_ok), str(th_pos.snapped(Vector3(0.01, 0.01, 0.01))), str(pick_th_ok),
		]
	else:
		c1a2_detail = "wrench_body missing or wrench not equipped"
	_record_result(failures, "1A2_WRENCH_DROP_AND_PICKUP_ANYWHERE", c1a2_ok, c1a2_detail)

	# ------------------------------------------------------------------
	# 1B. Channel Unlock (No Auto-Rack, No Auto-Dolly, Fault While Slotted)
	# ------------------------------------------------------------------
	var c1b_ok: bool = false
	var c1b_detail: String = ""
	if channel_body != null:
		var dolly_bay_pos: Vector3 = dolly_node.global_position
		var ch_target_w: Vector3 = channel_body.to_global(Vector3(0.0, 0.06, 0.0))
		var hit_1b: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, CH_24_41_STAND_POS, ch_target_w, FLOOR_RAY_MAX_M
		)
		var col_1b: CollisionObject3D = hit_1b.get("collider") as CollisionObject3D
		if col_1b != null and (col_1b.collision_layer & 2) != 0 and col_1b == channel_body:
			var slot_started: bool = floor_prep.try_interact_collider(col_1b, true)
			floor_prep.qa_slot_wrench_and_unlock()
			_sync_static_body_to_jolt(wrench_body)
			_sync_static_body_to_jolt(channel_body)

			var no_auto_rack: bool = state.plug_unlocked and state.wrench_slotted and not state.wrench_equipped
			var dolly_stayed: bool = dolly_node.global_position.distance_to(dolly_bay_pos) < 0.05

			var fault_1b: _FaultSpy = _FaultSpy.new()
			var fault_1b_cb: Callable = Callable(fault_1b, "on_fault")
			state.interlock_fault.connect(fault_1b_cb)
			floor_prep.try_interact_collider(channel_body, true)
			if state.interlock_fault.is_connected(fault_1b_cb):
				state.interlock_fault.disconnect(fault_1b_cb)
			var blocked_while_slotted: bool = fault_1b.count > 0 and not state.plug_carried

			c1b_ok = slot_started and no_auto_rack and dolly_stayed and blocked_while_slotted
			c1b_detail = "unlocked=%s wrench_slotted=%s dolly_stayed=%s blocked=%s(%s)" % [
				str(state.plug_unlocked), str(state.wrench_slotted), str(dolly_stayed), str(blocked_while_slotted), fault_1b.last_reason
			]
		else:
			c1b_detail = "expected ShieldCapInteractBody Layer-2, got=%s" % [col_1b.name if col_1b != null else "NONE"]
	else:
		c1b_detail = "ShieldCapInteractBody missing"
	_record_result(failures, "1B_CHANNEL_UNLOCK_NO_AUTO_TELEPORT", c1b_ok, c1b_detail)

	# ------------------------------------------------------------------
	# 1C. Wrench Clear, Dolly Push, Plug Load, & Clearance -> FLOOR_READY
	# ------------------------------------------------------------------
	var c1c_ok: bool = false
	var c1c_detail: String = ""
	if wrench_body != null and rack_body != null and channel_body != null and dolly_body != null:
		var hit_pull: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, CH_24_41_STAND_POS, wrench_body.to_global(Vector3(0.0, 0.72, 0.0)), FLOOR_RAY_MAX_M
		)
		var col_pull: CollisionObject3D = hit_pull.get("collider") as CollisionObject3D
		var pull_ok: bool = (
			col_pull == wrench_body
			and floor_prep.try_interact_collider(col_pull, true)
			and not state.wrench_slotted
			and state.wrench_equipped
		)

		_sync_static_body_to_jolt(rack_body)
		var hit_stow: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, STAGING_WRENCH_STAND_POS, rack_body.to_global(Vector3(0.0, 0.80, 0.05)), FLOOR_RAY_MAX_M
		)
		var col_stow: CollisionObject3D = hit_stow.get("collider") as CollisionObject3D
		var stow_ok: bool = (
			col_stow == rack_body
			and floor_prep.try_interact_collider(col_stow, true)
			and not state.wrench_equipped
			and state.wrench_in_rack
		)
		_complete_floor_prep_wrench_tween(floor_prep)
		_sync_static_body_to_jolt(wrench_body)

		_sync_static_body_to_jolt(dolly_body)
		_sync_static_body_to_jolt(dolly_walk_body)
		var hit_dolly_push: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, STAGING_DOLLY_STAND_POS, dolly_body.to_global(Vector3(0.0, 0.16, 0.0)), FLOOR_RAY_MAX_M
		)
		var col_dolly_push: CollisionObject3D = hit_dolly_push.get("collider") as CollisionObject3D
		var push_start_ok: bool = (
			col_dolly_push == dolly_body
			and floor_prep.try_interact_collider(col_dolly_push, true)
			and floor_prep.is_pushing_dolly()
			and not floor_prep.is_dragging()
		)
		floor_prep._process(0.05)
		var push_stop_ok: bool = floor_prep.try_drop_held_item() and not floor_prep.is_pushing_dolly()

		# Position dolly close to CH 24-41, carry plug, load onto dolly (< 1.45m -> still PLUG_LOCKED)
		floor_prep.qa_set_dolly_world_pos(RBMKRefuelState.CHANNEL_24_41_WORLD + Vector3(0.85, 0.0, -0.35))
		_sync_all_floor_bodies(wrench_body, rack_body, channel_body, dolly_body, dolly_walk_body, dolly_plug_body)

		var hit_pickup: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, CH_24_41_STAND_POS, channel_body.to_global(Vector3(0.0, 0.06, 0.0)), FLOOR_RAY_MAX_M
		)
		var col_pickup: CollisionObject3D = hit_pickup.get("collider") as CollisionObject3D
		var carry_ok: bool = (
			col_pickup == channel_body
			and floor_prep.try_interact_collider(col_pickup, true)
			and state.plug_carried
			and ch_24_41.state == ElenaChannelSocket3D.ChannelState.OPEN
		)

		var hit_load: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, Vector3(2.25, 0.02, -49.10 + RBMKRefuelState.HALL_Z_SHIFT), dolly_body.to_global(Vector3(0.0, 0.16, 0.0)), FLOOR_RAY_MAX_M
		)
		var col_load: CollisionObject3D = hit_load.get("collider") as CollisionObject3D
		var load_ok: bool = (
			col_load == dolly_body
			and floor_prep.try_interact_collider(col_load, true)
			and state.plug_on_dolly
			and not state.plug_carried
			and state.stage == RBMKRefuelState.Stage.PLUG_LOCKED
		)

		# Seal must reject while dolly is within 1.45m
		booth_console.qa_align_to_core()
		var fault_close: _FaultSpy = _FaultSpy.new()
		var fault_close_cb: Callable = Callable(fault_close, "on_fault")
		state.interlock_fault.connect(fault_close_cb)
		booth_console.simulate_button_interaction("clamp_seal", true)
		booth_console.simulate_button_interaction("clamp_seal", false)
		if state.interlock_fault.is_connected(fault_close_cb):
			state.interlock_fault.disconnect(fault_close_cb)
		var close_rejected_ok: bool = not state.dolly_clear_of_channel and fault_close.count > 0 and state.snout_seal < 0.05

		# Roll dolly clear (>= 1.45m) -> Stage.FLOOR_READY
		floor_prep.qa_set_dolly_world_pos(RBMKRefuelState.CHANNEL_24_41_WORLD + Vector3(1.52, 0.0, -0.78))
		_sync_all_floor_bodies(wrench_body, rack_body, channel_body, dolly_body, dolly_walk_body, dolly_plug_body)
		var ready_ok: bool = state.dolly_clear_of_channel and state.wrench_clear_of_channel and state.stage == RBMKRefuelState.Stage.FLOOR_READY

		c1c_ok = pull_ok and stow_ok and push_start_ok and push_stop_ok and carry_ok and load_ok and close_rejected_ok and ready_ok
		c1c_detail = "pull=%s stow=%s push=%s/%s carry=%s load=%s reject=%s floor_ready=%s" % [
			str(pull_ok), str(stow_ok), str(push_start_ok), str(push_stop_ok),
			str(carry_ok), str(load_ok), str(close_rejected_ok), str(ready_ok)
		]
	else:
		c1c_detail = "missing floor bodies"
	_record_result(failures, "1C_MANUAL_WRENCH_CLEAR_DOLLY_AND_INTERLOCK", c1c_ok, c1c_detail)

	# ------------------------------------------------------------------
	# 2. Staircase Walkability (Foot -> Ramp -> Doorway -> Booth Stand)
	# ------------------------------------------------------------------
	var walk_res: Dictionary = _run_staircase_walk_test(active_player)
	_record_result(
		failures,
		"2_STAIRCASE_BOOTH_WALK",
		bool(walk_res.get("passed", false)),
		str(walk_res.get("detail", ""))
	)

	# ------------------------------------------------------------------
	# 3A. Standing Eye-Level (Y = 1.70m) Booth Raycast Against 10 Buttons
	# ------------------------------------------------------------------
	if head_pivot != null:
		head_pivot.position = Vector3(0.0, BOOTH_EYE_HEIGHT_M, 0.0)
	var btn_targets: Dictionary = booth_console.get_button_targets()
	var missing_btns: Array[String] = []
	var shadowed_btns: Array[String] = []
	for bid: String in BUTTON_IDS:
		var btn_body: CollisionObject3D = btn_targets.get(bid) as CollisionObject3D
		if btn_body == null:
			missing_btns.append(bid)
			continue
		_sync_static_body_to_jolt(btn_body)
		var btn_target_world: Vector3 = btn_body.to_global(Vector3(0.0, 0.0, 0.02))
		var hit_b: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, BOOTH_CONSOLE_STAND_POS, btn_target_world, BOOTH_RAY_MAX_M, BOOTH_EYE_HEIGHT_M
		)
		var col_b: CollisionObject3D = hit_b.get("collider") as CollisionObject3D
		if col_b == null or (col_b.collision_layer & 2) == 0 or col_b != btn_body:
			var got_desc: String = "%s(L%d)" % [col_b.name, col_b.collision_layer] if col_b != null else "NONE"
			shadowed_btns.append("%s->%s" % [bid, got_desc])

	if head_pivot != null:
		head_pivot.position = Vector3(0.0, EYE_HEIGHT_M, 0.0)

	var ray10_ok: bool = missing_btns.is_empty() and shadowed_btns.is_empty()
	var ray10_detail: String = "all 10 Layer-2 buttons hit cleanly at Y_eye=1.70m" if ray10_ok else "missing=%s shadowed=%s" % [
		str(missing_btns), str(shadowed_btns)
	]
	_record_result(failures, "3A_BOOTH_10BUTTON_RAYCASTS", ray10_ok, ray10_detail)

	# ------------------------------------------------------------------
	# 3A2. Phase 5: 3 Pointer-Dragged Spaker Levers (<0.25 Reject vs >=0.25 Throw)
	#      + 4-Channel Elena Selector Raycasts + Fresh Stock Readout
	# ------------------------------------------------------------------
	if head_pivot != null:
		head_pivot.position = Vector3(0.0, BOOTH_EYE_HEIGHT_M, 0.0)
	var lever_targets: Dictionary = booth_console.get_lever_targets()
	var missing_levs: Array[String] = []
	var shadowed_levs: Array[String] = []
	for lid: String in ["bridge", "trolley", "snout_seal"]:
		var lbody: CollisionObject3D = lever_targets.get(lid) as CollisionObject3D
		if lbody == null:
			missing_levs.append(lid)
			continue
		_sync_static_body_to_jolt(lbody)
		var l_target_w: Vector3 = lbody.to_global(Vector3(0.0, 0.0, 0.085))
		var hit_l: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, BOOTH_CONSOLE_STAND_POS, l_target_w, BOOTH_RAY_MAX_M, BOOTH_EYE_HEIGHT_M
		)
		var col_l: CollisionObject3D = hit_l.get("collider") as CollisionObject3D
		if col_l == null or (col_l.collision_layer & 2) == 0 or col_l != lbody:
			var got_l: String = "%s(L%d)" % [col_l.name, col_l.collision_layer] if col_l != null else "NONE"
			shadowed_levs.append("%s->%s" % [lid, got_l])

	var ch_targets: Dictionary = booth_console.get_channel_selector_targets()
	var missing_chs: Array[String] = []
	var shadowed_chs: Array[String] = []
	for ch_id: String in RBMKRefuelState.HERO_CHANNEL_ORDER:
		var cbody: CollisionObject3D = ch_targets.get(ch_id) as CollisionObject3D
		if cbody == null:
			missing_chs.append(ch_id)
			continue
		_sync_static_body_to_jolt(cbody)
		var c_target_w: Vector3 = cbody.to_global(Vector3(0.0, 0.0, 0.015))
		var hit_c: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, BOOTH_CONSOLE_STAND_POS, c_target_w, BOOTH_RAY_MAX_M, BOOTH_EYE_HEIGHT_M
		)
		var col_c: CollisionObject3D = hit_c.get("collider") as CollisionObject3D
		if col_c == null or (col_c.collision_layer & 2) == 0 or col_c != cbody:
			var got_c: String = "%s(L%d)" % [col_c.name, col_c.collision_layer] if col_c != null else "NONE"
			shadowed_chs.append("%s->%s" % [ch_id, got_c])
	if head_pivot != null:
		head_pivot.position = Vector3(0.0, EYE_HEIGHT_M, 0.0)

	# Test < 0.25 single-click rejection vs >= 0.25 physical throw on Bridge, Trolley & SnoutSeal levers
	gantry.set_world_pose_immediate(0.0, RZMGantryKinematics3D.DEFAULT_ORIGIN_Z, 0.0, 0.0)
	var b_z0: float = state.crane_world_z
	booth_console.qa_begin_lever_drag("bridge")
	booth_console.qa_update_lever_drag(-12.0)  # 0.133 < 0.25 -> must reject!
	_step_gantry_physics(gantry, spent_fuel_rig, 8, 0.05)
	booth_console.qa_end_lever_drag()
	var bridge_rej_ok: bool = absf(state.crane_world_z - b_z0) < 0.01

	booth_console.qa_begin_lever_drag("bridge")
	booth_console.qa_update_lever_drag(-68.0)  # 0.755 >= 0.25 -> drive North (-Z)
	_step_gantry_physics(gantry, spent_fuel_rig, 18, 0.05)
	booth_console.qa_end_lever_drag()
	_step_gantry_physics(gantry, spent_fuel_rig, 12, 0.05)
	var bridge_throw_ok: bool = state.crane_world_z < b_z0 - 0.12

	var t_x0: float = state.crane_world_x
	booth_console.qa_begin_lever_drag("trolley")
	booth_console.qa_update_lever_drag(-12.0)  # 0.133 < 0.25 -> must reject!
	_step_gantry_physics(gantry, spent_fuel_rig, 8, 0.05)
	booth_console.qa_end_lever_drag()
	var trolley_rej_ok: bool = absf(state.crane_world_x - t_x0) < 0.01

	booth_console.qa_begin_lever_drag("trolley")
	booth_console.qa_update_lever_drag(-68.0)  # 0.755 >= 0.25 -> drive East (+X)
	_step_gantry_physics(gantry, spent_fuel_rig, 18, 0.05)
	booth_console.qa_end_lever_drag()
	_step_gantry_physics(gantry, spent_fuel_rig, 12, 0.05)
	var trolley_throw_ok: bool = state.crane_world_x > t_x0 + 0.12

	# Test SnoutSealLever < 0.25 reject vs >= 0.25 clamp/unclamp (align over core with fresh rod temporarily)
	booth_console.qa_align_to_core()
	state.set_fresh_rod_in_cask(true)
	booth_console.qa_begin_lever_drag("snout_seal")
	booth_console.qa_update_lever_drag(12.0)   # 0.133 < 0.25 -> must reject!
	booth_console.qa_end_lever_drag()
	_step_gantry_physics(gantry, spent_fuel_rig, 10, 0.05)
	var snout_rej_ok: bool = state.snout_seal < 0.05

	var fault_mid: _FaultSpy = _FaultSpy.new()
	var fault_mid_cb: Callable = Callable(fault_mid, "on_fault")
	state.interlock_fault.connect(fault_mid_cb)
	booth_console.qa_begin_lever_drag("snout_seal")
	booth_console.qa_update_lever_drag(30.0)   # 0.333 (< 0.50 midpoint) -> must snap back cleanly with 0 faults!
	booth_console.qa_end_lever_drag()
	if state.interlock_fault.is_connected(fault_mid_cb):
		state.interlock_fault.disconnect(fault_mid_cb)
	_step_gantry_physics(gantry, spent_fuel_rig, 6, 0.05)
	var snout_mid_clean_ok: bool = state.snout_seal < 0.05 and fault_mid.count == 0

	booth_console.qa_begin_lever_drag("snout_seal")
	booth_console.qa_update_lever_drag(74.0)   # 0.82 >= 0.25 -> clamp down!
	booth_console.qa_end_lever_drag()
	_step_gantry_physics(gantry, spent_fuel_rig, 30, 0.05)
	var snout_clamp_ok: bool = state.snout_seal >= 0.95

	booth_console.qa_begin_lever_drag("snout_seal")
	booth_console.qa_update_lever_drag(-12.0)  # 0.133 < 0.25 -> must reject unclamp!
	booth_console.qa_end_lever_drag()
	_step_gantry_physics(gantry, spent_fuel_rig, 10, 0.05)
	var snout_unclamp_rej_ok: bool = state.snout_seal >= 0.95

	booth_console.qa_begin_lever_drag("snout_seal")
	booth_console.qa_update_lever_drag(-74.0)  # 0.82 >= 0.25 -> vent & unclamp!
	booth_console.qa_end_lever_drag()
	_step_gantry_physics(gantry, spent_fuel_rig, 48, 0.05)
	var snout_unclamp_ok: bool = state.snout_seal <= 0.05
	state.set_fresh_rod_in_cask(false)

	# Test 4-Channel Mimic Selector & Stock Lamp Readout (including 0/4 RESTOCK REQUIRED state)
	var sel_22_ok: bool = booth_console.qa_select_channel("22-41") and state.active_channel_id == "22-41"
	var sel_20_ok: bool = booth_console.qa_select_channel("20-37") and state.active_channel_id == "20-37"
	var sel_back_ok: bool = booth_console.qa_select_channel("24-41") and state.active_channel_id == "24-41"
	var prev_stock_cnt: int = state.fresh_well_stock_count
	state.set_fresh_well_stock(0, state.fresh_well_capacity)
	var zero_stock_info: Dictionary = booth_console.get_stock_lamp_states()
	state.set_fresh_well_stock(prev_stock_cnt, state.fresh_well_capacity)
	var stock_info: Dictionary = booth_console.get_stock_lamp_states()
	var stock_ok: bool = (
		int(zero_stock_info.get("count", -1)) == 0
		and bool(zero_stock_info.get("restock_required", false))
		and int(stock_info.get("count", 0)) >= 1
		and not bool(stock_info.get("restock_required", true))
	)

	var c3a2_ok: bool = (
		missing_levs.is_empty() and shadowed_levs.is_empty()
		and missing_chs.is_empty() and shadowed_chs.is_empty()
		and bridge_rej_ok and bridge_throw_ok
		and trolley_rej_ok and trolley_throw_ok
		and snout_rej_ok and snout_mid_clean_ok and snout_clamp_ok and snout_unclamp_rej_ok and snout_unclamp_ok
		and sel_22_ok and sel_20_ok and sel_back_ok and stock_ok
	)
	_record_result(
		failures,
		"3A2_PHASE5_SPAKER_LEVERS_AND_4CH_SELECTOR",
		c3a2_ok,
		"lev_miss=%s lev_shad=%s ch_miss=%s ch_shad=%s br=%s/%s tr=%s/%s sn=%s/%s/%s/%s/%s ch=%s/%s/%s stk=%s" % [
			str(missing_levs), str(shadowed_levs), str(missing_chs), str(shadowed_chs),
			str(bridge_rej_ok), str(bridge_throw_ok), str(trolley_rej_ok), str(trolley_throw_ok),
			str(snout_rej_ok), str(snout_mid_clean_ok), str(snout_clamp_ok), str(snout_unclamp_rej_ok), str(snout_unclamp_ok),
			str(sel_22_ok), str(sel_20_ok), str(sel_back_ok), str(stock_ok),
		]
	)

	# ------------------------------------------------------------------
	# 3B. Window-Relative Drive, Bore Cam Orientation, & Steer Text Check
	# ------------------------------------------------------------------
	gantry.set_world_pose_immediate(0.0, RZMGantryKinematics3D.DEFAULT_ORIGIN_Z, 0.0, 0.0)
	var z_start: float = state.crane_world_z
	booth_console.simulate_button_interaction("left", true)
	_step_gantry_physics(gantry, spent_fuel_rig, 16, 0.05)
	booth_console.simulate_button_interaction("left", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 14, 0.05)
	var z_after_left: float = state.crane_world_z

	booth_console.simulate_button_interaction("right", true)
	_step_gantry_physics(gantry, spent_fuel_rig, 16, 0.05)
	booth_console.simulate_button_interaction("right", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 14, 0.05)
	var z_after_right: float = state.crane_world_z

	var x_start: float = state.crane_world_x
	booth_console.simulate_button_interaction("forward", true)
	_step_gantry_physics(gantry, spent_fuel_rig, 16, 0.05)
	booth_console.simulate_button_interaction("forward", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 14, 0.05)
	var x_after_fwd: float = state.crane_world_x

	booth_console.simulate_button_interaction("backward", true)
	_step_gantry_physics(gantry, spent_fuel_rig, 16, 0.05)
	booth_console.simulate_button_interaction("backward", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 14, 0.05)
	var x_after_bwd: float = state.crane_world_x

	var drive_ok: bool = (
		z_after_left < z_start - 0.10
		and z_after_right > z_after_left + 0.10
		and x_after_fwd > x_start + 0.10
		and x_after_bwd < x_after_fwd - 0.10
	)
	var bore_cam: Camera3D = gantry.get_optical_bore_camera()
	var right_dot: float = bore_cam.global_transform.basis.x.dot(Vector3(0.0, 0.0, 1.0)) if bore_cam != null else -1.0
	var up_dot: float = bore_cam.global_transform.basis.y.dot(Vector3(1.0, 0.0, 0.0)) if bore_cam != null else -1.0
	var orient_ok: bool = bore_cam != null and bore_cam.fov >= 50.0 and right_dot > 0.95 and up_dot > 0.95

	var steer_l: String = RZMBoothConsole3D.format_steer_text(Vector2.ZERO, Vector2(0.0, -2.0), false, "core")
	var steer_r: String = RZMBoothConsole3D.format_steer_text(Vector2.ZERO, Vector2(0.0, 2.0), false, "core")
	var steer_f: String = RZMBoothConsole3D.format_steer_text(Vector2.ZERO, Vector2(2.0, 0.0), false, "core")
	var steer_b: String = RZMBoothConsole3D.format_steer_text(Vector2.ZERO, Vector2(-2.0, 0.0), false, "core")
	var steer_ok: bool = (
		steer_l.contains("◄ LEFT") and not steer_l.contains("► RIGHT")
		and steer_r.contains("► RIGHT") and not steer_r.contains("◄ LEFT")
		and steer_f.contains("▲ FWD") and not steer_f.contains("▼ BACK")
		and steer_b.contains("▼ BACK") and not steer_b.contains("▲ FWD")
	)

	_record_result(
		failures,
		"3B_WINDOW_RELATIVE_STEER_AND_CRT_ORIENTATION",
		drive_ok and orient_ok and steer_ok,
		"dZ=%.2f/%.2f dX=%.2f/%.2f fov=%.1f r=%.2f u=%.2f steer=%s" % [
			z_after_left - z_start, z_after_right - z_after_left,
			x_after_fwd - x_start, x_after_bwd - x_after_fwd,
			bore_cam.fov if bore_cam != null else 0.0, right_dot, up_dot, str(steer_ok)
		]
	)

	# ------------------------------------------------------------------
	# 3C. Option 2: Load Fresh -> Seal -> 70 BAR Eq Interlock -> Swap
	# ------------------------------------------------------------------
	booth_console.qa_align_to_fresh_well()
	booth_console.simulate_button_interaction("load_fresh", true)
	booth_console.simulate_button_interaction("load_fresh", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 75, 0.05)
	var fresh_loaded_ok: bool = state.fresh_rod_in_cask and state.stage == RBMKRefuelState.Stage.FRESH_LOADED

	booth_console.qa_align_to_core()
	booth_console.simulate_button_interaction("clamp_seal", true)
	booth_console.simulate_button_interaction("clamp_seal", false)
	# Step 24 frames (1.20s) so snout_seal >= 0.95 while seal_pressure_bar < 69.0
	_step_gantry_physics(gantry, spent_fuel_rig, 24, 0.05)

	var pre_eq_clamped: bool = state.snout_seal >= 0.95 and state.seal_pressure_bar < 69.0
	var fault_eq: _FaultSpy = _FaultSpy.new()
	var fault_eq_cb: Callable = Callable(fault_eq, "on_fault")
	state.interlock_fault.connect(fault_eq_cb)
	booth_console.simulate_button_interaction("extract_spent", true)
	booth_console.simulate_button_interaction("extract_spent", false)
	if state.interlock_fault.is_connected(fault_eq_cb):
		state.interlock_fault.disconnect(fault_eq_cb)
	var pre_eq_blocked_ok: bool = pre_eq_clamped and fault_eq.count > 0 and not state.rod_in_cask

	# Finish 0 -> 70 BAR equalization
	_step_gantry_physics(gantry, spent_fuel_rig, 42, 0.05)
	var eq_ready_ok: bool = (
		state.pressure_equalized
		and state.seal_pressure_bar >= 69.5
		and state.stage == RBMKRefuelState.Stage.CORE_READY_EXTRACT
	)

	booth_console.simulate_button_interaction("extract_spent", true)
	booth_console.simulate_button_interaction("extract_spent", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 80, 0.05)
	var spent_extracted_ok: bool = (
		state.rod_in_cask
		and state.fresh_rod_in_cask
		and state.stage == RBMKRefuelState.Stage.SPENT_EXTRACTED
	)

	booth_console.simulate_button_interaction("insert_fresh", true)
	booth_console.simulate_button_interaction("insert_fresh", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 100, 0.05)
	var cherenkov_off: bool = bool(ch_24_41.get("_cherenkov_extinguished"))
	var drum_rot_ok: bool = gantry.get_drum_angle_deg() >= 175.0
	var fresh_inserted_ok: bool = (
		state.fresh_rod_inserted
		and not state.fresh_rod_in_cask
		and cherenkov_off
		and drum_rot_ok
		and state.stage == RBMKRefuelState.Stage.FRESH_INSERTED
	)
	var ch24_status_saved: bool = false
	if fresh_inserted_ok:
		booth_console.qa_select_channel("22-41")
		ch24_status_saved = state.get_channel_status("24-41") == "REFUELED" and state.get_channel_status("22-41") == "ACTIVE"
		booth_console.qa_select_channel("24-41")

	_record_result(
		failures,
		"3C_OPTION2_LOAD_FRESH_EQUALIZE_SWAP",
		fresh_loaded_ok and pre_eq_blocked_ok and eq_ready_ok and spent_extracted_ok and fresh_inserted_ok and ch24_status_saved,
		"fresh=%s eq_block=%s(%s) eq=%s(%.1fbar) spent=%s insert=%s(cher_off=%s,drum=%.1f,ch_persist=%s)" % [
			str(fresh_loaded_ok), str(pre_eq_blocked_ok), fault_eq.last_reason,
			str(eq_ready_ok), state.seal_pressure_bar, str(spent_extracted_ok),
			str(fresh_inserted_ok), str(cherenkov_off), gantry.get_drum_angle_deg(), str(ch24_status_saved)
		]
	)

	# ------------------------------------------------------------------
	# 3D. Vent (70 -> 0 BAR), Unclamp & Pool Drop Submersion
	# ------------------------------------------------------------------
	booth_console.simulate_button_interaction("unclamp_raise", true)
	booth_console.simulate_button_interaction("unclamp_raise", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 50, 0.05)
	var vented_ok: bool = (
		state.seal_pressure_bar <= 1.0
		and state.snout_seal <= 0.05
		and state.stage == RBMKRefuelState.Stage.POOL_TRANSIT
	)

	booth_console.qa_align_to_pool()
	booth_console.simulate_button_interaction("drop_pool", true)
	booth_console.simulate_button_interaction("drop_pool", false)
	_step_gantry_physics(gantry, spent_fuel_rig, 115, 0.05)
	var pool_submerged_ok: bool = (
		vented_ok
		and state.rod_submerged
		and state.stage == RBMKRefuelState.Stage.CLOSEUP_REINSTALL_PLUG
	)

	_record_result(
		failures,
		"3D_VENT_UNCLAMP_AND_POOL_SUBMERGE",
		pool_submerged_ok,
		"vented=%s(bar=%.1f seal=%.2f) submerged=%s stage=%s" % [
			str(vented_ok), state.seal_pressure_bar, state.snout_seal,
			str(state.rod_submerged), state.get_stage_label_english()
		]
	)

	# ------------------------------------------------------------------
	# 3E. Spent Fuel Pool 5-Minute (300s) Boil + 60s Slowdown/Fade-Out
	# ------------------------------------------------------------------
	spent_fuel_rig.qa_set_pool_boil_elapsed(10.0)
	var boil_10_ok: bool = (
		spent_fuel_rig.is_pool_boil_active()
		and spent_fuel_rig.is_pool_steam_emitting()
		and spent_fuel_rig.is_pool_bubbles_emitting()
		and spent_fuel_rig.get_pool_boil_intensity() >= 0.99
	)
	spent_fuel_rig.qa_set_pool_boil_elapsed(299.0)
	var boil_299_ok: bool = (
		spent_fuel_rig.is_pool_boil_active()
		and spent_fuel_rig.is_pool_steam_emitting()
		and spent_fuel_rig.is_pool_bubbles_emitting()
		and spent_fuel_rig.get_pool_boil_intensity() >= 0.99
	)
	spent_fuel_rig.qa_set_pool_boil_elapsed(330.0)
	var mid_int: float = spent_fuel_rig.get_pool_boil_intensity()
	var fade_330_ok: bool = (
		spent_fuel_rig.is_pool_boil_active()
		and spent_fuel_rig.is_pool_steam_emitting()
		and spent_fuel_rig.is_pool_bubbles_emitting()
		and mid_int > 0.35
		and mid_int < 0.65
	)
	spent_fuel_rig.qa_set_pool_boil_elapsed(365.0)
	var end_365_ok: bool = (
		not spent_fuel_rig.is_pool_steam_emitting()
		and not spent_fuel_rig.is_pool_bubbles_emitting()
		and spent_fuel_rig.get_pool_boil_intensity() <= 0.001
	)
	spent_fuel_rig.qa_set_pool_boil_elapsed(372.0)
	var drain_372_ok: bool = not spent_fuel_rig.is_pool_boil_active()
	# Restore fresh post-submersion boiling state cleanly
	spent_fuel_rig.qa_set_pool_boil_elapsed(2.0)

	var c3e_ok: bool = boil_10_ok and boil_299_ok and fade_330_ok and end_365_ok and drain_372_ok
	_record_result(
		failures,
		"3E_POOL_5MIN_BOIL_AND_60S_FADEOUT",
		c3e_ok,
		"t10=%s t299=%s t330=%s(int=%.2f) t365=%s t372_done=%s" % [
			str(boil_10_ok), str(boil_299_ok), str(fade_330_ok), mid_int,
			str(end_365_ok), str(drain_372_ok)
		]
	)

	# ------------------------------------------------------------------
	# 4. Full Floor Close-Up (Reinstall Plug, Relock 90->0, Upright Stow)
	# ------------------------------------------------------------------
	var c4_ok: bool = false
	var c4_detail: String = ""
	if dolly_plug_body != null and channel_body != null and wrench_body != null and rack_body != null:
		floor_prep.qa_set_dolly_world_pos(RBMKRefuelState.CHANNEL_24_41_WORLD + Vector3(0.85, 0.0, -0.35))
		_sync_all_floor_bodies(wrench_body, rack_body, channel_body, dolly_body, dolly_walk_body, dolly_plug_body)

		# Stand on the open +X_local cradle side of the dolly so DollyHandleProxyBox (-X_local) is behind the plug
		var dolly_cradle_stand: Vector3 = dolly_node.to_global(Vector3(1.35, 0.0, 0.0))
		dolly_cradle_stand.y = 0.02
		var hit_dp: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, dolly_cradle_stand, dolly_plug_body.to_global(Vector3(0.0, 0.08, 0.0)), FLOOR_RAY_MAX_M
		)
		var col_dp: CollisionObject3D = hit_dp.get("collider") as CollisionObject3D
		var lift_plug_ok: bool = (
			col_dp == dolly_plug_body
			and floor_prep.try_interact_collider(col_dp, true)
			and state.plug_carried
			and not state.plug_on_dolly
		)

		_sync_static_body_to_jolt(channel_body)
		var hit_reinst: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, CH_24_41_STAND_POS, channel_body.to_global(Vector3(0.0, 0.06, 0.0)), FLOOR_RAY_MAX_M
		)
		var col_reinst: CollisionObject3D = hit_reinst.get("collider") as CollisionObject3D
		var reinst_ok: bool = (
			col_reinst == channel_body
			and floor_prep.try_interact_collider(col_reinst, true)
			and state.plug_reinstalled
			and state.stage == RBMKRefuelState.Stage.CLOSEUP_RELOCK_PLUG
		)

		_sync_static_body_to_jolt(wrench_body)
		_sync_static_body_to_jolt(rack_body)
		var hit_eq_cu: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, STAGING_WRENCH_STAND_POS, wrench_body.to_global(Vector3(0.0, 0.72, 0.0)), FLOOR_RAY_MAX_M
		)
		var col_eq_cu: CollisionObject3D = hit_eq_cu.get("collider") as CollisionObject3D
		var eq_cu_ok: bool = (
			(col_eq_cu == wrench_body or col_eq_cu == rack_body)
			and floor_prep.try_interact_collider(col_eq_cu, true)
			and state.wrench_equipped
		)

		_sync_static_body_to_jolt(channel_body)
		var hit_relock: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, CH_24_41_STAND_POS, channel_body.to_global(Vector3(0.0, 0.06, 0.0)), FLOOR_RAY_MAX_M
		)
		var col_relock: CollisionObject3D = hit_relock.get("collider") as CollisionObject3D
		var relock_started: bool = col_relock == channel_body and floor_prep.try_interact_collider(col_relock, true)
		_complete_floor_prep_wrench_tween(floor_prep)
		_sync_static_body_to_jolt(wrench_body)
		var relock_ok: bool = (
			relock_started
			and state.plug_relocked
			and state.wrench_slotted
			and state.stage == RBMKRefuelState.Stage.CLOSEUP_STOW_WRENCH
		)

		var hit_pull_cu: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, CH_24_41_STAND_POS, wrench_body.to_global(Vector3(0.0, 0.72, 0.0)), FLOOR_RAY_MAX_M
		)
		var col_pull_cu: CollisionObject3D = hit_pull_cu.get("collider") as CollisionObject3D
		var pull_cu_ok: bool = (
			col_pull_cu == wrench_body
			and floor_prep.try_interact_collider(col_pull_cu, true)
			and state.wrench_equipped
			and not state.wrench_slotted
		)

		_sync_static_body_to_jolt(rack_body)
		var hit_stow_cu: Dictionary = _raycast_from_standing_eye(
			world, active_player, player_cam, STAGING_WRENCH_STAND_POS, rack_body.to_global(Vector3(0.0, 0.80, 0.05)), FLOOR_RAY_MAX_M
		)
		var col_stow_cu: CollisionObject3D = hit_stow_cu.get("collider") as CollisionObject3D
		var stow_cu_ok: bool = (
			col_stow_cu == rack_body
			and floor_prep.try_interact_collider(col_stow_cu, true)
			and state.wrench_in_rack
			and state.stage == RBMKRefuelState.Stage.REFUEL_CYCLE_COMPLETE
		)
		_complete_floor_prep_wrench_tween(floor_prep)
		var upright_cu_ok: bool = wrench_node.global_transform.basis.y.dot(Vector3.UP) > 0.95

		c4_ok = lift_plug_ok and reinst_ok and eq_cu_ok and relock_ok and pull_cu_ok and stow_cu_ok and upright_cu_ok
		c4_detail = "lift=%s reinst=%s eq=%s relock=%s pull=%s stow=%s upright=%s" % [
			str(lift_plug_ok), str(reinst_ok), str(eq_cu_ok), str(relock_ok),
			str(pull_cu_ok), str(stow_cu_ok), str(upright_cu_ok)
		]
	else:
		c4_detail = "missing close-up bodies (dolly_plug_body=%s)" % str(dolly_plug_body != null)
	_record_result(failures, "4_FULL_FLOOR_CLOSEUP_AND_UPRIGHT_RACK", c4_ok, c4_detail)

	# Restore player, camera, and Jolt sync cleanly
	_sync_all_floor_bodies(wrench_body, rack_body, channel_body, dolly_body, dolly_walk_body, dolly_plug_body)
	if head_pivot != null:
		head_pivot.position = saved_head_pos
		head_pivot.rotation = saved_head_rot
	active_player.global_transform = saved_player_xf
	active_player.velocity = saved_player_vel
	active_player.collision_mask = saved_player_mask
	if prev_cam != null and is_instance_valid(prev_cam):
		prev_cam.current = true
	_cleanup_temp_player(reactor_hall, temp_player)

	return {
		"passed": failures.is_empty(),
		"failures": failures,
	}


static func _record_result(failures: Array[String], tag: String, passed: bool, detail: String) -> void:
	if passed:
		print("[QA-UX-TEST] PASS %s: %s" % [tag, detail])
	else:
		print("[QA-UX-TEST] FAIL %s: %s" % [tag, detail])
		failures.append("%s: %s" % [tag, detail])


static func _complete_floor_prep_wrench_tween(floor_prep: ElenaFloorPrep3D) -> void:
	if floor_prep == null:
		return
	var tw: Tween = floor_prep.get("_wrench_tween") as Tween
	if tw != null and tw.is_valid():
		tw.custom_step(1.2)


static func _raycast_from_standing_eye(
	world: World3D,
	player: CharacterBody3D,
	cam: Camera3D,
	stand_pos: Vector3,
	world_target: Vector3,
	max_dist: float,
	eye_h: float = EYE_HEIGHT_M
) -> Dictionary:
	player.global_position = stand_pos
	player.velocity = Vector3.ZERO
	_aim_player_at(player, cam, world_target, eye_h)

	var ray_from: Vector3 = cam.global_position
	var ray_dir: Vector3 = -cam.global_transform.basis.z
	var ray_to: Vector3 = ray_from + ray_dir * max_dist
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, RAY_MASK_INTERACT)
	query.exclude = [player.get_rid()]
	return world.direct_space_state.intersect_ray(query)


static func _aim_player_at(player: CharacterBody3D, cam: Camera3D, world_target: Vector3, eye_h: float = EYE_HEIGHT_M) -> void:
	var head_pivot: Node3D = player.get_node_or_null("HeadPivot") as Node3D
	if player.has_method("orient_toward") and is_equal_approx(eye_h, EYE_HEIGHT_M):
		player.call("orient_toward", world_target)
		return
	var eye_pos: Vector3 = player.global_position + Vector3(0.0, eye_h, 0.0)
	var to_target: Vector3 = (world_target - eye_pos).normalized()
	player.rotation.y = atan2(-to_target.x, -to_target.z)
	var pitch_rad: float = clampf(asin(clampf(to_target.y, -0.99, 0.99)), deg_to_rad(-85.0), deg_to_rad(85.0))
	if head_pivot != null:
		head_pivot.position = Vector3(0.0, eye_h, 0.0)
		head_pivot.rotation.x = pitch_rad
	elif cam != null:
		cam.look_at_from_position(eye_pos, world_target, Vector3.UP)


static func _run_staircase_walk_test(player: CharacterBody3D) -> Dictionary:
	player.global_position = STAIR_FOOT_POS
	player.velocity = Vector3.ZERO
	player.collision_mask = 1

	var dt: float = 1.0 / maxf(float(Engine.physics_ticks_per_second), 1.0)
	var waypoints: Array[Vector3] = [
		Vector3(-11.425, 4.60, -49.85 + RBMKRefuelState.HALL_Z_SHIFT),   # Top of 29.9 deg WestBoothIndustrialStaircase landing
		Vector3(-11.35, 4.60, -51.60 + RBMKRefuelState.HALL_Z_SHIFT),    # Through 1.15m South doorway (Z = -50.52)
		BOOTH_CONSOLE_STAND_POS,          # Standing station inside WestOperatorObservationBooth
	]
	var wp_idx: int = 0
	var max_y_reached: float = player.global_position.y
	var min_z_reached: float = player.global_position.z
	var stalled_steps: int = 0

	for step_idx: int in range(420):
		if wp_idx >= waypoints.size():
			break
		var target: Vector3 = waypoints[wp_idx]
		var cur_pos: Vector3 = player.global_position
		var horiz_delta: Vector2 = Vector2(target.x - cur_pos.x, target.z - cur_pos.z)
		if horiz_delta.length() <= 0.22:
			wp_idx += 1
			continue

		var dir_2d: Vector2 = horiz_delta.normalized()
		player.velocity.x = dir_2d.x * WALK_SPEED_MPS
		player.velocity.z = dir_2d.y * WALK_SPEED_MPS
		if player.is_on_floor():
			player.velocity.y = -0.5
		else:
			player.velocity.y -= WALK_GRAVITY * dt

		var prev_pos: Vector3 = cur_pos
		player.move_and_slide()
		var next_pos: Vector3 = player.global_position
		max_y_reached = maxf(max_y_reached, next_pos.y)
		min_z_reached = minf(min_z_reached, next_pos.z)

		if step_idx > 4 and prev_pos.distance_to(next_pos) < 0.005:
			stalled_steps += 1
			if stalled_steps >= 25:
				break
		else:
			stalled_steps = 0

	var end_pos: Vector3 = player.global_position
	var reached_booth: bool = (
		wp_idx >= waypoints.size()
		and end_pos.y >= 4.55
		and end_pos.z <= (-53.50 + RBMKRefuelState.HALL_Z_SHIFT)
		and player.is_on_floor()
		and stalled_steps < 25
	)
	var detail: String = "end=%s max_y=%.2f min_z=%.2f wp=%d/%d on_floor=%s stalled=%d" % [
		str(end_pos.snapped(Vector3(0.01, 0.01, 0.01))),
		max_y_reached,
		min_z_reached,
		wp_idx,
		waypoints.size(),
		str(player.is_on_floor()),
		stalled_steps,
	]
	return {"passed": reached_booth, "detail": detail}


static func _step_gantry_physics(
	gantry: RZMGantryKinematics3D,
	spent_fuel_rig: RBMKSpentFuelRig3D,
	steps: int,
	dt: float
) -> void:
	for _i: int in range(steps):
		gantry._physics_process(dt)
		spent_fuel_rig._process(dt)


static func _resolve_player_camera(player: CharacterBody3D) -> Camera3D:
	if player.has_method("get_camera"):
		var cam_res: Variant = player.call("get_camera")
		if cam_res is Camera3D:
			return cam_res as Camera3D
	var found: Node = player.find_child("*Camera*", true, false)
	return found as Camera3D


static func _create_fallback_player() -> CharacterBody3D:
	var body: CharacterBody3D = CharacterBody3D.new()
	body.name = "QA_FallbackOperatorPlayer"
	body.collision_layer = 1
	body.collision_mask = 1
	body.floor_max_angle = deg_to_rad(52.0)
	body.floor_snap_length = 0.25

	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "OperatorCapsuleCollider"
	var cap: CapsuleShape3D = CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.72
	col.shape = cap
	col.position = Vector3(0.0, 0.86, 0.0)
	body.add_child(col)

	var head: Node3D = Node3D.new()
	head.name = "HeadPivot"
	head.position = Vector3(0.0, EYE_HEIGHT_M, 0.0)
	body.add_child(head)

	var cam: Camera3D = Camera3D.new()
	cam.name = "FirstPersonCamera"
	cam.fov = 72.0
	cam.near = 0.08
	cam.far = 180.0
	head.add_child(cam)
	return body


static func _sync_all_floor_bodies(
	wrench_body: CollisionObject3D,
	rack_body: CollisionObject3D,
	channel_body: CollisionObject3D,
	dolly_body: CollisionObject3D,
	dolly_walk_body: CollisionObject3D,
	dolly_plug_body: CollisionObject3D
) -> void:
	_sync_static_body_to_jolt(wrench_body)
	_sync_static_body_to_jolt(rack_body)
	_sync_static_body_to_jolt(channel_body)
	_sync_static_body_to_jolt(dolly_body)
	_sync_static_body_to_jolt(dolly_walk_body)
	_sync_static_body_to_jolt(dolly_plug_body)


static func _sync_static_body_to_jolt(body: CollisionObject3D) -> void:
	if body == null or not is_instance_valid(body) or not body.is_inside_tree():
		return
	body.force_update_transform()
	var rid: RID = body.get_rid()
	if rid.is_valid():
		PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM, body.global_transform)


static func _find_sibling_body(body: CollisionObject3D, sibling_name: String) -> CollisionObject3D:
	if body == null or not is_instance_valid(body):
		return null
	var parent_node: Node = body.get_parent()
	if parent_node == null:
		return null
	return parent_node.get_node_or_null(sibling_name) as CollisionObject3D


static func _cleanup_temp_player(parent_node: Node3D, temp_player: CharacterBody3D) -> void:
	if temp_player != null and is_instance_valid(temp_player):
		if temp_player.get_parent() == parent_node:
			parent_node.remove_child(temp_player)
		temp_player.queue_free()
