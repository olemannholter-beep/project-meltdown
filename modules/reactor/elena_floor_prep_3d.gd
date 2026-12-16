class_name ElenaFloorPrep3D
extends Node3D

## Physical 3D floor-rigging & first-person viewmodel controller for RBMK-1000 Schema E ("Elena") Channel 24-41.
## 100% manual floor tool handling across both Opening Prep and Post-Refuel Close-Up:
##   1. T-Bar Wrench: Click WrenchInteractBody (rack, floor, or keyhole) to equip FPS viewmodel;
##      click WrenchRackInteractBody to stow upright; press G/Q to drop flat on floor;
##      click CH 24-41 to slot & twist 0 -> 90 deg (unlock) or 90 -> 0 deg (close-up relock).
##   2. Wheeled Dolly: Click DollyInteractBody (when not carrying plug) to toggle manual pushing along floor;
##      click LMB anywhere or press G/Q to park dolly.
##   3. Shield Plug: Click CH 24-41 (unlocked, wrench removed) to carry 350kg plug in FPS hands,
##      click DollyInteractBody (or press G/Q within 2.4m) to place onto dolly cradle;
##      during CLOSEUP_REINSTALL_PLUG, click DollyPlugInteractBody to lift plug off dolly & click CH 24-41 to seat.

signal wrench_equipped()
signal wrench_slotted()
signal bayonet_detent_clicked(deg: float)
signal plug_unlocked()
signal plug_hoisted_to_dolly()
signal floor_tool_clanked()

const GROUP_3D_INTERACTABLES: StringName = &"sector84_3d_interactables"
const WRENCH_KEYHOLE_BOTTOM_Y: float = -0.015
const WRENCH_HOVER_Y: float = 0.240
const WRENCH_FLOOR_HALF_THICK: float = 0.042
const WRENCH_SHAFT_CENTER_Y: float = 0.70
const WRENCH_AIM_DROP_MAX_DIST_M: float = 4.8
const BAYONET_UNLOCK_DEG: float = 85.0
const BAYONET_MAX_DEG: float = 90.0
const BAYONET_DRAG_PIXELS: float = 140.0
const RAYCAST_MAX_DIST_M: float = 6.5
const CLEAR_RADIUS_M: float = 1.45
const PLUG_DROP_DOLLY_MAX_DIST_M: float = 2.40

const HALL_CLAMP_X_MIN: float = -19.5
const HALL_CLAMP_X_MAX: float = 19.5
const HALL_CLAMP_Z_MIN: float = -102.0 + RBMKRefuelState.HALL_Z_SHIFT
const HALL_CLAMP_Z_MAX: float = -37.0 + RBMKRefuelState.HALL_Z_SHIFT

const VIEWMODEL_WRENCH_POS: Vector3 = Vector3(0.24, -0.14, -0.92)
const VIEWMODEL_WRENCH_ROT_DEG: Vector3 = Vector3(104.0, -18.0, 12.0)
const VIEWMODEL_WRENCH_SCALE: Vector3 = Vector3(0.44, 0.44, 0.44)
const VIEWMODEL_PLUG_POS: Vector3 = Vector3(0.0, -0.26, -0.72)
const DOLLY_PLUG_LOCAL_POS: Vector3 = Vector3(0.050, 0.300, 0.0)
const DOLLY_PLUG_LOCAL_ROT_DEG: Vector3 = Vector3(0.0, 90.0, 0.0)

var _state: RBMKRefuelState = null
var _reactor_hall: Node = null
var _channel_socket: ElenaChannelSocket3D = null
var _dolly_node: Node3D = null
var _wrench_node: Node3D = null
var _elena_root: Node3D = null
var _rack_body: StaticBody3D = null
var _plug_chalk_labels: Array[Label3D] = []

var _wrench_orig_parent: Node3D = null
var _dolly_orig_parent: Node3D = null
var _viewmodel_pivot: Node3D = null
var _viewmodel_cam: Camera3D = null
var _plug_carry_pivot: Node3D = null
var _plug_carry_cam: Camera3D = null
var _plug_carry_visual: Node3D = null
var _dolly_plug_visual: Node3D = null
var _player_rid: RID = RID()

var _wrench_interact_body: StaticBody3D = null
var _wrench_col_shapes: Array[CollisionShape3D] = []
var _dolly_interact_body: StaticBody3D = null
var _dolly_walk_body: StaticBody3D = null
var _dolly_walk_shapes: Array[CollisionShape3D] = []
var _dolly_plug_interact_body: StaticBody3D = null
var _dolly_plug_shape: CollisionShape3D = null

var _wrench_rack_world_xf: Transform3D = Transform3D.IDENTITY
var _dolly_bay_world_xf: Transform3D = Transform3D.IDENTITY
var _wrench_rack_local_xf: Transform3D = Transform3D.IDENTITY
var _dolly_bay_local_xf: Transform3D = Transform3D.IDENTITY
var _dolly_clear_local_xf: Transform3D = Transform3D.IDENTITY

var _wrench_tween: Tween = null
var _dolly_tween: Tween = null
var _wrench_in_rack: bool = true
var _wrench_slotting_busy: bool = false
var _wrench_auto_turning: bool = false
var _wrench_relock_mode: bool = false
var _wrench_dragging: bool = false
var _wrench_drag_moved: bool = false
var _wrench_drag_screen_dir: Vector2 = Vector2(1.0, 0.0)
var _bayonet_deg: float = 0.0
var _highest_detent_step: int = 0
var _relock_detent_step: int = 0

var _dolly_pushing: bool = false

var _hover_overlay_mat: StandardMaterial3D = null
var _owned_materials: Array[Material] = []
var _owned_mesh_insts: Array[MeshInstance3D] = []
var _hovered_target: String = ""
var _elapsed: float = 0.0


func _ready() -> void:
	if not is_in_group(GROUP_3D_INTERACTABLES):
		add_to_group(GROUP_3D_INTERACTABLES)


func _exit_tree() -> void:
	_disconnect_state_signals()
	_kill_tweens()
	_clear_all_hover_highlights()
	_detach_viewmodel_cleanly()
	_detach_plug_carry_cleanly()
	if is_instance_valid(_dolly_plug_visual):
		if _dolly_plug_visual.get_parent() != null:
			_dolly_plug_visual.get_parent().remove_child(_dolly_plug_visual)
		_dolly_plug_visual.queue_free()
	_dolly_plug_visual = null
	if is_instance_valid(_plug_carry_visual):
		if _plug_carry_visual.get_parent() != null:
			_plug_carry_visual.get_parent().remove_child(_plug_carry_visual)
		_plug_carry_visual.queue_free()
	_plug_carry_visual = null
	_plug_chalk_labels.clear()

	for mi: MeshInstance3D in _owned_mesh_insts:
		if is_instance_valid(mi):
			mi.material_override = null
			mi.material_overlay = null
			mi.mesh = null
	_owned_mesh_insts.clear()
	_owned_materials.clear()

	_wrench_dragging = false
	_dolly_pushing = false
	_wrench_slotting_busy = false
	_wrench_auto_turning = false
	_wrench_relock_mode = false
	_wrench_col_shapes.clear()
	_dolly_walk_shapes.clear()
	_wrench_interact_body = null
	_dolly_interact_body = null
	_dolly_walk_body = null
	_dolly_plug_interact_body = null
	_dolly_plug_shape = null
	_rack_body = null
	_hover_overlay_mat = null
	_viewmodel_cam = null
	_plug_carry_cam = null
	_wrench_orig_parent = null
	_dolly_orig_parent = null
	_state = null
	_reactor_hall = null
	_plug_chalk_labels.clear()
	_channel_socket = null
	_dolly_node = null
	_wrench_node = null
	_elena_root = null


func is_dragging() -> bool:
	return _wrench_dragging


func is_pushing_dolly() -> bool:
	return _dolly_pushing


func cancel_drag() -> void:
	if _wrench_dragging:
		_end_wrench_drag()
	if _dolly_pushing:
		_stop_dolly_pushing()


func get_interact_targets() -> Dictionary:
	return {
		"wrench_body": _wrench_interact_body,
		"rack_body": _rack_body,
		"channel_body": _channel_socket.get_interact_body() if is_instance_valid(_channel_socket) else null,
		"dolly_body": _dolly_interact_body,
		"dolly_plug_body": _dolly_plug_interact_body,
	}


func get_dolly_node() -> Node3D:
	return _dolly_node


func get_wrench_node() -> Node3D:
	return _wrench_node


func _get_active_channel_world_pos() -> Vector3:
	if _state != null:
		return _state.get_active_channel_world()
	if is_instance_valid(_channel_socket):
		return _channel_socket.global_position if _channel_socket.is_inside_tree() else RBMKRefuelState.CHANNEL_24_41_WORLD
	return RBMKRefuelState.CHANNEL_24_41_WORLD


func get_dolly_world_position() -> Vector3:
	if is_instance_valid(_dolly_node):
		return _dolly_node.global_position if _dolly_node.is_inside_tree() else _dolly_node.position
	return _get_active_channel_world_pos() + Vector3(1.52, 0.0, -0.78)


func get_active_tool_world_position() -> Vector3:
	if _state != null and (
		_state.wrench_slotted
		or _state.stage == RBMKRefuelState.Stage.CLOSEUP_REINSTALL_PLUG
		or _state.stage == RBMKRefuelState.Stage.CLOSEUP_RELOCK_PLUG
	):
		if is_instance_valid(_channel_socket):
			return _channel_socket.global_position if _channel_socket.is_inside_tree() else _get_active_channel_world_pos()
	if is_instance_valid(_wrench_node) and (_state == null or not _state.wrench_equipped):
		return _wrench_node.global_position if _wrench_node.is_inside_tree() else _wrench_node.position
	var cam: Camera3D = _get_active_camera()
	if cam != null and cam.is_inside_tree():
		return cam.global_position + (-cam.global_transform.basis.z * 0.65)
	return _get_active_channel_world_pos() + Vector3(0.0, 0.25, 0.0)


func setup(
	p_state: RBMKRefuelState,
	p_channel_socket: ElenaChannelSocket3D,
	p_dolly_node: Node3D,
	p_wrench_node: Node3D,
	p_elena_root: Node3D,
	p_wrench_rack_xf: Transform3D = Transform3D.IDENTITY,
	p_dolly_bay_xf: Transform3D = Transform3D.IDENTITY,
	p_rack_body: StaticBody3D = null
) -> void:
	_disconnect_state_signals()
	_kill_tweens()
	_clear_all_hover_highlights()
	_detach_viewmodel_cleanly()
	_detach_plug_carry_cleanly()

	if not is_in_group(GROUP_3D_INTERACTABLES):
		add_to_group(GROUP_3D_INTERACTABLES)

	_state = p_state
	_channel_socket = p_channel_socket
	_dolly_node = p_dolly_node
	_wrench_node = p_wrench_node
	_elena_root = p_elena_root
	_wrench_orig_parent = _wrench_node.get_parent() as Node3D if _wrench_node != null else null
	_dolly_orig_parent = _dolly_node.get_parent() as Node3D if _dolly_node != null else null
	_player_rid = _find_player_rid()

	var hall_node: Node = _elena_root.get_parent() if _elena_root != null else null
	_reactor_hall = hall_node
	if p_rack_body != null:
		_rack_body = p_rack_body
	elif hall_node != null and hall_node.has_method("get_wrench_rack_body"):
		_rack_body = hall_node.call("get_wrench_rack_body") as StaticBody3D
	else:
		_rack_body = null

	_wrench_in_rack = true
	_wrench_slotting_busy = false
	_wrench_auto_turning = false
	_wrench_relock_mode = false
	_wrench_dragging = false
	_wrench_drag_moved = false
	_dolly_pushing = false
	_bayonet_deg = 0.0
	_highest_detent_step = 0
	_relock_detent_step = 0

	_init_hover_overlay_mat()

	if p_wrench_rack_xf != Transform3D.IDENTITY:
		_wrench_rack_world_xf = p_wrench_rack_xf
	elif hall_node != null and hall_node.has_method("get_wrench_rack_world_transform"):
		_wrench_rack_world_xf = hall_node.call("get_wrench_rack_world_transform") as Transform3D
	elif _wrench_node != null:
		_wrench_rack_world_xf = _wrench_node.global_transform if _wrench_node.is_inside_tree() else _wrench_node.transform

	if p_dolly_bay_xf != Transform3D.IDENTITY:
		_dolly_bay_world_xf = p_dolly_bay_xf
	elif hall_node != null and hall_node.has_method("get_dolly_bay_world_transform"):
		_dolly_bay_world_xf = hall_node.call("get_dolly_bay_world_transform") as Transform3D
	elif _dolly_node != null:
		_dolly_bay_world_xf = _dolly_node.global_transform if _dolly_node.is_inside_tree() else _dolly_node.transform

	_wrench_rack_local_xf = _world_to_parent_local(_wrench_orig_parent, _wrench_rack_world_xf)
	_dolly_bay_local_xf = _world_to_parent_local(_dolly_orig_parent, _dolly_bay_world_xf)
	_recompute_dolly_clear_xf()

	_attach_analytical_colliders()
	_rebuild_plug_visuals()
	_connect_state_signals()

	if _state != null and _channel_socket != null:
		if _state.plug_relocked or _state.stage == RBMKRefuelState.Stage.REFUEL_CYCLE_COMPLETE:
			if _dolly_node != null:
				_dolly_node.transform = _dolly_clear_local_xf
			_place_wrench_in_rack(false)
			_channel_socket.set_cap_visible(true)
			_channel_socket.set_cherenkov_extinguished(true)
			_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.LOCKED, false)
			_channel_socket.set_bayonet_rotation_deg(0.0)
			_channel_socket.set_vapor_shimmer_enabled(false)
			_channel_socket.set_seam_steam_enabled(false)
			_set_channel_collider_enabled(true)
		elif _state.plug_reinstalled:
			if _dolly_node != null:
				_dolly_node.transform = _dolly_clear_local_xf
			_place_wrench_in_rack(false)
			_channel_socket.set_cap_visible(true)
			_channel_socket.set_cherenkov_extinguished(true)
			_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.UNLOCKED, false)
			_channel_socket.set_bayonet_rotation_deg(BAYONET_MAX_DEG)
			_channel_socket.set_vapor_shimmer_enabled(false)
			_channel_socket.set_seam_steam_enabled(false)
			_set_channel_collider_enabled(true)
		elif _state.plug_carried or _state.plug_on_dolly or _state.plug_removed:
			if _dolly_node != null and _state.plug_on_dolly:
				_dolly_node.transform = _dolly_clear_local_xf
			elif _dolly_node != null:
				_dolly_node.transform = _dolly_bay_local_xf
			_place_wrench_in_rack(false)
			_channel_socket.set_cap_visible(false)
			if _state.stage == RBMKRefuelState.Stage.CLOSEUP_REINSTALL_PLUG:
				_channel_socket.set_cherenkov_extinguished(true)
				_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.UNLOCKED, false)
				_channel_socket.set_vapor_shimmer_enabled(false)
				_channel_socket.set_seam_steam_enabled(false)
				_set_channel_collider_enabled(true)
			else:
				_channel_socket.set_cherenkov_extinguished(false)
				_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.OPEN, false)
				_channel_socket.set_vapor_shimmer_enabled(true)
				_channel_socket.set_seam_steam_enabled(false)
				_set_channel_collider_enabled(false)
		else:
			if _dolly_node != null:
				_dolly_node.transform = _dolly_bay_local_xf
			_place_wrench_in_rack(false)
			_channel_socket.set_cap_visible(true)
			_channel_socket.set_cherenkov_extinguished(false)
			_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.LOCKED, false)
			_channel_socket.set_bayonet_rotation_deg(_state.bayonet_angle_deg)
			_channel_socket.set_vapor_shimmer_enabled(false)
			_channel_socket.set_seam_steam_enabled(true)
			_set_channel_collider_enabled(true)

	_sync_plug_visuals_visibility()
	_sync_dolly_colliders_to_jolt()
	_sync_wrench_collider_to_jolt()
	_update_floor_clearance()


func qa_reset_to_staging_bay() -> void:
	_kill_tweens()
	_clear_all_hover_highlights()
	_detach_viewmodel_cleanly()
	_detach_plug_carry_cleanly()
	_wrench_slotting_busy = false
	_wrench_auto_turning = false
	_wrench_relock_mode = false
	_wrench_dragging = false
	_dolly_pushing = false
	_bayonet_deg = 0.0
	_highest_detent_step = 0
	_relock_detent_step = 0
	_set_dolly_walk_enabled(true)

	if _state != null:
		_state.reset_state()
		_channel_socket = _resolve_channel_socket(_state.active_channel_id)
		_recompute_dolly_clear_xf()
	if _dolly_node != null:
		_dolly_node.transform = _dolly_bay_local_xf
	_place_wrench_in_rack(false)
	if _channel_socket != null:
		_channel_socket.set_cap_visible(true)
		_channel_socket.set_cherenkov_extinguished(false)
		_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.LOCKED, false)
		_channel_socket.set_bayonet_rotation_deg(0.0)
		_channel_socket.set_vapor_shimmer_enabled(false)
		_channel_socket.set_seam_steam_enabled(true)
		_set_channel_collider_enabled(true)

	_sync_plug_visuals_visibility()
	_sync_dolly_colliders_to_jolt()
	_sync_wrench_collider_to_jolt()
	_update_floor_clearance()


func qa_equip_wrench() -> void:
	_kill_tweens()
	_wrench_slotting_busy = false
	_wrench_auto_turning = false
	_wrench_dragging = false
	_equip_wrench_to_viewmodel()


func qa_slot_wrench_and_unlock() -> void:
	_kill_tweens()
	_detach_viewmodel_cleanly()
	_wrench_slotting_busy = false
	_wrench_auto_turning = false
	_wrench_relock_mode = false
	_wrench_dragging = false
	_dolly_pushing = false
	_wrench_in_rack = false
	_bayonet_deg = BAYONET_MAX_DEG
	_highest_detent_step = 3
	_relock_detent_step = 0
	_set_dolly_walk_enabled(true)

	if _channel_socket != null:
		_channel_socket.set_cap_visible(true)
		_channel_socket.set_cherenkov_extinguished(false)
		_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.LOCKED, false)
		_channel_socket.set_bayonet_rotation_deg(BAYONET_MAX_DEG)
		_channel_socket.set_vapor_shimmer_enabled(false)
		_channel_socket.set_seam_steam_enabled(true)
		_set_channel_collider_enabled(true)

	if _dolly_node != null:
		_dolly_node.transform = _dolly_bay_local_xf

	if _wrench_node != null:
		_ensure_wrench_under_orig_parent()
		_wrench_node.scale = Vector3.ONE
		var slotted_origin: Vector3 = _compute_slotted_origin()
		var slotted_basis: Basis = Basis(Vector3.UP, deg_to_rad(BAYONET_MAX_DEG))
		_wrench_node.transform = Transform3D(slotted_basis, slotted_origin)
		_set_wrench_collider_enabled(true)

	if _state != null:
		_state.set_wrench_in_rack(false)
		_state.set_wrench_equipped(false)
		_state.set_wrench_slotted(true)
		_state.set_bayonet_angle_deg(BAYONET_MAX_DEG)
		_state.set_plug_unlocked(true)
		_state.set_plug_carried(false)
		_state.set_plug_on_dolly(false)
		_state.set_plug_removed(false)

	_sync_plug_visuals_visibility()
	_sync_dolly_colliders_to_jolt()
	_sync_wrench_collider_to_jolt()
	_update_floor_clearance()


func qa_hoist_plug_to_dolly() -> void:
	_kill_tweens()
	_detach_viewmodel_cleanly()
	_detach_plug_carry_cleanly()
	_wrench_slotting_busy = false
	_wrench_auto_turning = false
	_wrench_relock_mode = false
	_wrench_dragging = false
	_dolly_pushing = false
	_bayonet_deg = BAYONET_MAX_DEG
	_highest_detent_step = 3
	_relock_detent_step = 0
	_set_dolly_walk_enabled(true)

	if _dolly_node != null:
		_dolly_node.transform = _dolly_clear_local_xf
	_place_wrench_in_rack(false)

	if _channel_socket != null:
		_channel_socket.set_cap_visible(false)
		_channel_socket.set_cherenkov_extinguished(false)
		_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.OPEN, false)
		_channel_socket.set_vapor_shimmer_enabled(true)
		_channel_socket.set_seam_steam_enabled(false)
		_set_channel_collider_enabled(false)

	if _state != null:
		_state.set_wrench_equipped(false)
		_state.set_wrench_slotted(true)
		_state.set_bayonet_angle_deg(BAYONET_MAX_DEG)
		_state.set_plug_unlocked(true)
		_state.set_wrench_slotted(false)
		_state.set_wrench_in_rack(true)
		_state.set_plug_carried(false)
		_state.set_plug_on_dolly(true)
		_state.set_plug_removed(true)

	_sync_plug_visuals_visibility()
	_sync_dolly_colliders_to_jolt()
	_sync_wrench_collider_to_jolt()
	_update_floor_clearance()
	plug_hoisted_to_dolly.emit()


func qa_complete_floor_closeup() -> void:
	_kill_tweens()
	_clear_all_hover_highlights()
	_detach_viewmodel_cleanly()
	_detach_plug_carry_cleanly()
	_wrench_slotting_busy = false
	_wrench_auto_turning = false
	_wrench_relock_mode = false
	_wrench_dragging = false
	_dolly_pushing = false
	_bayonet_deg = 0.0
	_highest_detent_step = 0
	_relock_detent_step = 3
	_set_dolly_walk_enabled(true)

	if _dolly_node != null:
		_dolly_node.transform = _dolly_clear_local_xf
	_place_wrench_in_rack(false)

	if _channel_socket != null:
		_channel_socket.set_cap_visible(true)
		_channel_socket.set_cherenkov_extinguished(true)
		_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.LOCKED, false)
		_channel_socket.set_bayonet_rotation_deg(0.0)
		_channel_socket.set_vapor_shimmer_enabled(false)
		_channel_socket.set_seam_steam_enabled(false)
		_set_channel_collider_enabled(true)

	if _state != null:
		_state.set_plug_carried(false)
		_state.set_plug_on_dolly(false)
		_state.set_plug_reinstalled(true)
		_state.set_wrench_equipped(false)
		_state.set_wrench_slotted(true)
		_state.set_bayonet_angle_deg(0.0)
		_state.set_plug_relocked(true)
		_state.set_wrench_slotted(false)
		_state.set_wrench_in_rack(true)

	_sync_plug_visuals_visibility()
	_sync_dolly_colliders_to_jolt()
	_sync_wrench_collider_to_jolt()
	_update_floor_clearance()


func qa_set_dolly_world_pos(world_pos: Vector3) -> void:
	_kill_dolly_tween()
	_dolly_pushing = false
	_set_dolly_walk_enabled(true)
	if _dolly_node != null:
		var clamped_pos: Vector3 = _clamp_hall_floor_pos(world_pos, 0.010)
		var cur_basis: Basis = _dolly_node.global_transform.basis if _dolly_node.is_inside_tree() else _dolly_node.transform.basis
		var target_world_xf: Transform3D = Transform3D(cur_basis.orthonormalized(), clamped_pos)
		_dolly_node.transform = _world_to_parent_local(_dolly_orig_parent, target_world_xf)
	_sync_dolly_colliders_to_jolt()
	_update_floor_clearance()


func qa_set_wrench_world_pos(world_pos: Vector3) -> void:
	_kill_wrench_tween()
	_detach_viewmodel_cleanly()
	_wrench_slotting_busy = false
	_wrench_auto_turning = false
	_wrench_dragging = false
	_wrench_in_rack = false
	if _wrench_node != null:
		_ensure_wrench_under_orig_parent()
		_wrench_node.scale = Vector3.ONE
		var flat_basis: Basis = _compute_wrench_flat_basis(Vector3.UP, Vector3.FORWARD)
		var drop_origin: Vector3 = world_pos + Vector3(0.0, WRENCH_FLOOR_HALF_THICK, 0.0) - flat_basis.y * WRENCH_SHAFT_CENTER_Y
		var target_world_xf: Transform3D = Transform3D(flat_basis, drop_origin)
		_wrench_node.transform = _world_to_parent_local(_wrench_orig_parent, target_world_xf)
		_set_wrench_collider_enabled(true)
	if _state != null:
		_state.set_wrench_in_rack(false)
		_state.set_wrench_equipped(false)
		_state.set_wrench_slotted(false)
	_sync_wrench_collider_to_jolt()
	_update_floor_clearance()


func try_drop_held_item() -> bool:
	if _state == null:
		return false
	if _dolly_pushing:
		_stop_dolly_pushing()
		return true
	if _state.wrench_equipped:
		_drop_wrench_to_floor()
		return true
	if _state.plug_carried:
		if _is_near_dolly_for_plug_drop():
			_place_carried_plug_onto_dolly()
		else:
			_state.emit_interlock_fault("ROLL DOLLY CLOSER TO SET PLUG")
		return true
	return false


func try_interact_collider(col: Object, is_press: bool = true) -> bool:
	if _state == null or _channel_socket == null:
		return false

	if is_press and _dolly_pushing:
		_stop_dolly_pushing()
		return true

	if col == null:
		return false

	var channel_body: StaticBody3D = _channel_socket.get_interact_body()

	if is_press:
		if col == _rack_body and _state.wrench_equipped and not _state.wrench_slotted:
			_clear_all_hover_highlights()
			_detach_viewmodel_cleanly()
			_place_wrench_in_rack(true)
			_state.set_wrench_equipped(false)
			_state.set_wrench_in_rack(true)
			_update_floor_clearance()
			floor_tool_clanked.emit()
			return true

		if col == _wrench_interact_body or (col == _rack_body and _wrench_in_rack and not _state.wrench_equipped):
			if not _state.wrench_equipped and not _state.plug_carried:
				_equip_wrench_to_viewmodel()
				return true
			if _state.wrench_slotted and not _state.plug_unlocked and not _state.plug_reinstalled and not _wrench_slotting_busy:
				_begin_wrench_drag(false)
				return true
			if _state.wrench_slotted and _state.stage == RBMKRefuelState.Stage.CLOSEUP_RELOCK_PLUG and not _state.plug_relocked and not _wrench_slotting_busy:
				_begin_wrench_drag(true)
				return true
			return false

		if col == _dolly_plug_interact_body:
			if _state.stage == RBMKRefuelState.Stage.CLOSEUP_REINSTALL_PLUG and _state.plug_on_dolly and not _dolly_pushing and not _state.wrench_equipped:
				_pickup_plug_from_dolly()
				return true
			return false

		if col == _dolly_interact_body:
			if _state.plug_carried:
				_place_carried_plug_onto_dolly()
				return true
			if _state.wrench_equipped:
				_drop_wrench_to_floor()
				return true
			_toggle_dolly_pushing()
			return true

		if col == channel_body:
			return _handle_channel_click()
		if is_instance_valid(_reactor_hall) and _reactor_hall.has_method("get_hero_channel"):
			for ch_id: String in RBMKRefuelState.HERO_CHANNEL_ORDER:
				if ch_id == _state.active_channel_id:
					continue
				var other_sock: Variant = _reactor_hall.call("get_hero_channel", ch_id)
				if other_sock is ElenaChannelSocket3D and (other_sock as ElenaChannelSocket3D).get_interact_body() == col:
					_state.emit_interlock_fault("SELECT CH %s AT RZM BOOTH FIRST" % ch_id)
					return true
	else:
		if _wrench_dragging:
			_end_wrench_drag()
			return true

	return false


func _handle_channel_click() -> bool:
	if _state == null or _channel_socket == null:
		return false

	# Close-up Stage 1: Re-install carried plug back into CH 24-41 at 90 deg
	if _state.stage == RBMKRefuelState.Stage.CLOSEUP_REINSTALL_PLUG:
		if _state.plug_carried:
			_place_carried_plug_into_channel()
			return true
		_state.emit_interlock_fault("LIFT PLUG FROM DOLLY FIRST")
		return true

	# Close-up Stage 2: Slot & twist wrench 90 -> 0 deg to relock plug
	if _state.stage == RBMKRefuelState.Stage.CLOSEUP_RELOCK_PLUG:
		if _state.wrench_equipped and not _state.wrench_slotted and not _wrench_slotting_busy:
			_slot_wrench_and_begin_relock()
			return true
		if _state.wrench_slotted and not _state.plug_relocked and not _wrench_slotting_busy:
			_begin_wrench_drag(true)
			return true
		_state.emit_interlock_fault("EQUIP T-BAR WRENCH FIRST")
		_channel_socket.rattle_cap(0.75)
		return true

	# Close-up Stage 3: Remind operator to remove slotted wrench before stowing
	if _state.stage == RBMKRefuelState.Stage.CLOSEUP_STOW_WRENCH:
		if _state.wrench_slotted:
			_channel_socket.rattle_cap(0.75)
			_state.emit_interlock_fault("REMOVE T-BAR WRENCH FIRST")
			return true
		if _state.plug_relocked and str(_state.channel_status_map.get(_state.active_channel_id, "DEPLETED")) == "REFUELED":
			_channel_socket.rattle_cap(0.75)
			_state.emit_interlock_fault("CH %s ALREADY REFUELED" % _state.active_channel_id)
			return true
		return false

	if str(_state.channel_status_map.get(_state.active_channel_id, "DEPLETED")) == "REFUELED":
		_channel_socket.rattle_cap(0.75)
		_state.emit_interlock_fault("CH %s ALREADY REFUELED" % _state.active_channel_id)
		return true

	# Initial Opening Prep (PLUG_LOCKED): unlock & lift plug
	if not _state.plug_carried and not _state.plug_on_dolly and not _state.plug_removed:
		if _state.wrench_equipped and not _state.wrench_slotted and not _wrench_slotting_busy:
			_slot_wrench_and_begin_unlock()
			return true
		if _state.wrench_slotted and not _state.plug_unlocked and not _wrench_slotting_busy:
			_begin_wrench_drag(false)
			return true
		if _state.wrench_slotted and _state.plug_unlocked:
			_channel_socket.rattle_cap(0.75)
			_state.emit_interlock_fault("REMOVE T-BAR WRENCH FIRST")
			return true
		if _state.plug_unlocked and not _state.wrench_slotted and not _state.wrench_equipped and not _dolly_pushing:
			_pickup_plug_from_channel()
			return true
		_state.emit_interlock_fault("EQUIP T-BAR WRENCH FIRST")
		_channel_socket.rattle_cap(0.75)
		return true

	return false


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _is_qa_smoke_active():
		return

	_elapsed += delta

	if _state != null and _state.wrench_equipped and not _state.wrench_slotted and _wrench_node != null:
		var active_cam: Camera3D = _get_active_camera()
		if active_cam != null and active_cam != _viewmodel_cam:
			_attach_viewmodel_to_camera(active_cam)
		if is_instance_valid(_viewmodel_pivot):
			var bob_y: float = sin(_elapsed * 2.6) * 0.005
			var bob_x: float = cos(_elapsed * 1.3) * 0.003
			_viewmodel_pivot.position = Vector3(bob_x, bob_y, 0.0)

	if _state != null and _state.plug_carried:
		var active_cam_plug: Camera3D = _get_active_camera()
		if active_cam_plug != null and active_cam_plug != _plug_carry_cam:
			_attach_plug_carry_to_camera(active_cam_plug)
		if is_instance_valid(_plug_carry_pivot):
			var p_bob_y: float = sin(_elapsed * 2.2) * 0.004
			_plug_carry_pivot.position = Vector3(0.0, p_bob_y, 0.0)

	if _dolly_pushing and is_instance_valid(_dolly_node):
		_update_dolly_push_pose(delta)

	_sync_dolly_plug_collider_state()
	_update_floor_clearance()
	_update_hover_highlight()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or _is_qa_smoke_active():
		return
	if _state == null or _channel_socket == null:
		return

	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed and not ek.echo and (ek.physical_keycode == KEY_G or ek.physical_keycode == KEY_Q):
			if try_drop_held_item():
				get_viewport().set_input_as_handled()
				return

	if event.is_action_pressed("interact"):
		if _dolly_pushing:
			_stop_dolly_pushing()
			get_viewport().set_input_as_handled()
			return
		var interact_pos: Vector2 = get_viewport().get_visible_rect().size * 0.5
		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			interact_pos = get_viewport().get_mouse_position()
		var interact_hit: Object = _raycast_floor_tools(interact_pos)
		if try_interact_collider(interact_hit, true):
			get_viewport().set_input_as_handled()
			return
		if interact_hit == null and _state.wrench_equipped and not _state.wrench_slotted:
			if try_drop_wrench_at_screen_pos(interact_pos, true):
				get_viewport().set_input_as_handled()
				return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if _dolly_pushing:
					_stop_dolly_pushing()
					get_viewport().set_input_as_handled()
					return
				var ray_screen_pos: Vector2 = mb.position
				if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
					ray_screen_pos = get_viewport().get_visible_rect().size * 0.5
				var hit_body: Object = _raycast_floor_tools(ray_screen_pos)
				if try_interact_collider(hit_body, true):
					get_viewport().set_input_as_handled()
					return
				if (
					hit_body == null
					and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
					and _state.wrench_equipped
					and not _state.wrench_slotted
				):
					if try_drop_wrench_at_screen_pos(ray_screen_pos, true):
						get_viewport().set_input_as_handled()
						return
			else:
				if _wrench_dragging:
					try_interact_collider(_wrench_interact_body, false)
					get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if _wrench_dragging:
			_update_wrench_drag(mm.relative)
			get_viewport().set_input_as_handled()


func _attach_analytical_colliders() -> void:
	_wrench_col_shapes.clear()
	_dolly_walk_shapes.clear()

	if _wrench_node != null:
		var old_wb: Node = _wrench_node.get_node_or_null("WrenchInteractBody")
		if old_wb != null:
			_wrench_node.remove_child(old_wb)
			old_wb.queue_free()

		_wrench_interact_body = StaticBody3D.new()
		_wrench_interact_body.name = "WrenchInteractBody"
		_wrench_interact_body.collision_layer = 1 << 1
		_wrench_interact_body.collision_mask = 0
		_wrench_interact_body.set_meta("elena_floor_prep", self)
		_wrench_node.add_child(_wrench_interact_body)

		var wrench_col: CollisionShape3D = CollisionShape3D.new()
		wrench_col.name = "WrenchProxyBox"
		var wrench_box: BoxShape3D = BoxShape3D.new()
		wrench_box.size = Vector3(0.56, 1.54, 0.24)
		wrench_col.shape = wrench_box
		wrench_col.position = Vector3(0.0, 0.72, 0.0)
		_wrench_interact_body.add_child(wrench_col)
		_wrench_col_shapes.append(wrench_col)

	if _dolly_node != null:
		var old_db: Node = _dolly_node.get_node_or_null("DollyInteractBody")
		if old_db != null:
			_dolly_node.remove_child(old_db)
			old_db.queue_free()
		var old_dw: Node = _dolly_node.get_node_or_null("DollyWalkBody")
		if old_dw != null:
			_dolly_node.remove_child(old_dw)
			old_dw.queue_free()

		_dolly_interact_body = StaticBody3D.new()
		_dolly_interact_body.name = "DollyInteractBody"
		_dolly_interact_body.collision_layer = 1 << 1
		_dolly_interact_body.collision_mask = 0
		_dolly_interact_body.set_meta("elena_floor_prep", self)
		_dolly_node.add_child(_dolly_interact_body)

		# Split Layer-2 hitbox into deck/cradle base (Y=0..0.32) + rear push-handle (X=-0.50..-0.18, Y=0.30..1.02)
		# so DollyPlugInteractBody sitting on the cradle (Y=0.28..0.48) is never shadowed by the dolly box!
		var dolly_base_col: CollisionShape3D = CollisionShape3D.new()
		dolly_base_col.name = "DollyBaseProxyBox"
		var dolly_base_box: BoxShape3D = BoxShape3D.new()
		dolly_base_box.size = Vector3(0.84, 0.32, 0.62)
		dolly_base_col.shape = dolly_base_box
		dolly_base_col.position = Vector3(0.0, 0.16, 0.0)
		_dolly_interact_body.add_child(dolly_base_col)

		var dolly_handle_col: CollisionShape3D = CollisionShape3D.new()
		dolly_handle_col.name = "DollyHandleProxyBox"
		var dolly_handle_box: BoxShape3D = BoxShape3D.new()
		dolly_handle_box.size = Vector3(0.32, 0.72, 0.56)
		dolly_handle_col.shape = dolly_handle_box
		dolly_handle_col.position = Vector3(-0.34, 0.66, 0.0)
		_dolly_interact_body.add_child(dolly_handle_col)

		_dolly_walk_body = StaticBody3D.new()
		_dolly_walk_body.name = "DollyWalkBody"
		_dolly_walk_body.collision_layer = 1 << 0
		_dolly_walk_body.collision_mask = 0
		_dolly_node.add_child(_dolly_walk_body)

		var walk_base_col: CollisionShape3D = CollisionShape3D.new()
		walk_base_col.name = "DollyWalkBaseBox"
		var walk_base_box: BoxShape3D = BoxShape3D.new()
		walk_base_box.size = Vector3(0.62, 0.26, 0.42)
		walk_base_col.shape = walk_base_box
		walk_base_col.position = Vector3(0.0, 0.13, 0.0)
		_dolly_walk_body.add_child(walk_base_col)
		_dolly_walk_shapes.append(walk_base_col)

		var walk_handle_col: CollisionShape3D = CollisionShape3D.new()
		walk_handle_col.name = "DollyWalkHandleBox"
		var walk_handle_box: BoxShape3D = BoxShape3D.new()
		walk_handle_box.size = Vector3(0.20, 0.62, 0.38)
		walk_handle_col.shape = walk_handle_box
		walk_handle_col.position = Vector3(-0.36, 0.57, 0.0)
		_dolly_walk_body.add_child(walk_handle_col)
		_dolly_walk_shapes.append(walk_handle_col)


func _rebuild_plug_visuals() -> void:
	if is_instance_valid(_dolly_plug_visual):
		if _dolly_plug_visual.get_parent() != null:
			_dolly_plug_visual.get_parent().remove_child(_dolly_plug_visual)
		_dolly_plug_visual.queue_free()
	_dolly_plug_visual = null
	_dolly_plug_interact_body = null
	_dolly_plug_shape = null

	if is_instance_valid(_plug_carry_visual):
		if _plug_carry_visual.get_parent() != null:
			_plug_carry_visual.get_parent().remove_child(_plug_carry_visual)
		_plug_carry_visual.queue_free()
	_plug_carry_visual = null
	_plug_chalk_labels.clear()

	_plug_carry_visual = _build_matching_plug_visual("PlugCarryVisual")
	_plug_carry_visual.position = VIEWMODEL_PLUG_POS
	_plug_carry_visual.visible = false
	var cam: Camera3D = _get_active_camera()
	if cam != null:
		_attach_plug_carry_to_camera(cam)
	else:
		add_child(_plug_carry_visual)

	_dolly_plug_visual = _build_matching_plug_visual("DollyPlugVisual")
	_dolly_plug_visual.position = DOLLY_PLUG_LOCAL_POS
	_dolly_plug_visual.rotation_degrees = DOLLY_PLUG_LOCAL_ROT_DEG
	_dolly_plug_visual.visible = false
	if is_instance_valid(_dolly_node):
		_dolly_node.add_child(_dolly_plug_visual)
	else:
		add_child(_dolly_plug_visual)

	_dolly_plug_interact_body = StaticBody3D.new()
	_dolly_plug_interact_body.name = "DollyPlugInteractBody"
	_dolly_plug_interact_body.collision_layer = 0
	_dolly_plug_interact_body.collision_mask = 0
	_dolly_plug_interact_body.set_meta("elena_floor_prep", self)
	_dolly_plug_visual.add_child(_dolly_plug_interact_body)

	_dolly_plug_shape = CollisionShape3D.new()
	_dolly_plug_shape.name = "DollyPlugProxyBox"
	var plug_box: BoxShape3D = BoxShape3D.new()
	plug_box.size = Vector3(0.34, 0.20, 0.34)
	_dolly_plug_shape.shape = plug_box
	_dolly_plug_shape.position = Vector3(0.0, 0.08, 0.0)
	_dolly_plug_shape.disabled = true
	_dolly_plug_interact_body.add_child(_dolly_plug_shape)


func _build_matching_plug_visual(node_name: String) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = node_name

	var cap_mi: MeshInstance3D = MeshInstance3D.new()
	cap_mi.name = "PlugCapMesh"
	var src_mesh: Mesh = _channel_socket.get_cap_mesh_resource() if is_instance_valid(_channel_socket) else null
	if src_mesh != null:
		cap_mi.mesh = src_mesh
	else:
		var fb: BoxMesh = BoxMesh.new()
		fb.size = Vector3(0.246, 0.055, 0.246)
		cap_mi.mesh = fb

	var src_mat: Material = _channel_socket.get_cap_material() if is_instance_valid(_channel_socket) else null
	if src_mat != null:
		var dup_mat: Material = src_mat.duplicate() as Material
		if dup_mat != null:
			cap_mi.material_override = dup_mat
			_owned_materials.append(dup_mat)
	else:
		var fb_mat: StandardMaterial3D = StandardMaterial3D.new()
		fb_mat.albedo_color = Color("#4a5248")
		fb_mat.metallic = 0.72
		fb_mat.roughness = 0.48
		cap_mi.material_override = fb_mat
		_owned_materials.append(fb_mat)
	root.add_child(cap_mi)
	_owned_mesh_insts.append(cap_mi)

	var chalk_tick_mat: StandardMaterial3D = StandardMaterial3D.new()
	chalk_tick_mat.albedo_color = Color("#ff3b22")
	chalk_tick_mat.roughness = 0.92
	chalk_tick_mat.metallic = 0.0
	chalk_tick_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	chalk_tick_mat.emission_enabled = true
	chalk_tick_mat.emission = Color("#ff3b22")
	chalk_tick_mat.emission_energy_multiplier = 0.35
	_owned_materials.append(chalk_tick_mat)

	var tick_idx: int = 0
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var h_mi: MeshInstance3D = MeshInstance3D.new()
			h_mi.name = "ChalkCornerTickH_%d" % tick_idx
			var h_bm: BoxMesh = BoxMesh.new()
			h_bm.size = Vector3(0.065, 0.003, 0.022)
			h_mi.mesh = h_bm
			h_mi.material_override = chalk_tick_mat
			h_mi.position = Vector3(sx * 0.0855, 0.015, sz * 0.107)
			root.add_child(h_mi)
			_owned_mesh_insts.append(h_mi)

			var v_mi: MeshInstance3D = MeshInstance3D.new()
			v_mi.name = "ChalkCornerTickV_%d" % tick_idx
			var v_bm: BoxMesh = BoxMesh.new()
			v_bm.size = Vector3(0.022, 0.003, 0.065)
			v_mi.mesh = v_bm
			v_mi.material_override = chalk_tick_mat
			v_mi.position = Vector3(sx * 0.107, 0.015, sz * 0.0855)
			root.add_child(v_mi)
			_owned_mesh_insts.append(v_mi)
			tick_idx += 1

	var chalk_lbl: Label3D = Label3D.new()
	chalk_lbl.name = "SpentTargetChalkStencil"
	var ch_txt: String = _state.active_channel_id if _state != null else RBMKRefuelState.CHANNEL_ID_HERO
	chalk_lbl.text = "CH %s • SPENT" % ch_txt
	chalk_lbl.font_size = 34
	chalk_lbl.pixel_size = 0.0014
	chalk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chalk_lbl.width = 165.0
	chalk_lbl.shaded = true
	chalk_lbl.modulate = Color("#ff4d22")
	chalk_lbl.outline_size = 8
	chalk_lbl.outline_modulate = Color("#140907")
	chalk_lbl.position = Vector3(0.0, 0.017, 0.0)
	chalk_lbl.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	root.add_child(chalk_lbl)
	_plug_chalk_labels.append(chalk_lbl)

	return root


func _sync_plug_visuals_visibility() -> void:
	if is_instance_valid(_plug_carry_visual):
		_plug_carry_visual.visible = (_state != null and _state.plug_carried)
	if is_instance_valid(_dolly_plug_visual):
		_dolly_plug_visual.visible = (_state != null and _state.plug_on_dolly)
	_sync_dolly_plug_collider_state()


func _sync_dolly_plug_collider_state() -> void:
	var can_pick_from_dolly: bool = (
		_state != null
		and _state.stage == RBMKRefuelState.Stage.CLOSEUP_REINSTALL_PLUG
		and _state.plug_on_dolly
		and not _dolly_pushing
	)
	if is_instance_valid(_dolly_plug_shape):
		_dolly_plug_shape.disabled = not can_pick_from_dolly
	if is_instance_valid(_dolly_plug_interact_body):
		_dolly_plug_interact_body.collision_layer = (1 << 1) if can_pick_from_dolly else 0
		if can_pick_from_dolly:
			_sync_static_body(_dolly_plug_interact_body)


func _connect_state_signals() -> void:
	if _state == null:
		return
	if not _state.stage_changed.is_connected(_on_state_stage_changed):
		_state.stage_changed.connect(_on_state_stage_changed)
	if not _state.active_channel_changed.is_connected(_on_active_channel_changed):
		_state.active_channel_changed.connect(_on_active_channel_changed)
	if not _state.cycle_reset.is_connected(_on_cycle_reset):
		_state.cycle_reset.connect(_on_cycle_reset)


func _disconnect_state_signals() -> void:
	if _state == null:
		return
	if _state.stage_changed.is_connected(_on_state_stage_changed):
		_state.stage_changed.disconnect(_on_state_stage_changed)
	if _state.active_channel_changed.is_connected(_on_active_channel_changed):
		_state.active_channel_changed.disconnect(_on_active_channel_changed)
	if _state.cycle_reset.is_connected(_on_cycle_reset):
		_state.cycle_reset.disconnect(_on_cycle_reset)


func _resolve_channel_socket(channel_id: String) -> ElenaChannelSocket3D:
	if is_instance_valid(_reactor_hall) and _reactor_hall.has_method("get_hero_channel"):
		var found: Variant = _reactor_hall.call("get_hero_channel", channel_id)
		if found is ElenaChannelSocket3D:
			return found as ElenaChannelSocket3D
	if is_instance_valid(_elena_root):
		for child: Node in _elena_root.get_children():
			if child is ElenaChannelSocket3D:
				var sock: ElenaChannelSocket3D = child as ElenaChannelSocket3D
				if sock.channel_id == channel_id:
					return sock
	return _channel_socket


func _recompute_dolly_clear_xf() -> void:
	var open_local: Vector3 = _channel_socket.position if is_instance_valid(_channel_socket) else Vector3(2.25, 0.0, 3.75)
	var elena_world_xf: Transform3D = _elena_root.global_transform if (_elena_root != null and _elena_root.is_inside_tree()) else Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, -54.50 + RBMKRefuelState.HALL_Z_SHIFT))
	var dolly_clear_elena_xf: Transform3D = Transform3D(
		Basis.from_euler(Vector3(0.0, deg_to_rad(-40.0), 0.0)),
		open_local + Vector3(1.52, 0.010, -0.78)
	)
	_dolly_clear_local_xf = _world_to_parent_local(_dolly_orig_parent, elena_world_xf * dolly_clear_elena_xf)


func _update_plug_chalk_labels(channel_id: String) -> void:
	for lbl: Label3D in _plug_chalk_labels:
		if is_instance_valid(lbl):
			lbl.text = "CH %s • SPENT" % channel_id


func _on_active_channel_changed(channel_id: String) -> void:
	var next_sock: ElenaChannelSocket3D = _resolve_channel_socket(channel_id)
	if is_instance_valid(next_sock):
		_channel_socket = next_sock
	_recompute_dolly_clear_xf()
	_update_plug_chalk_labels(channel_id)
	if _state != null and _state.stage == RBMKRefuelState.Stage.PLUG_LOCKED and not _state.plug_unlocked and not _state.plug_carried and not _state.plug_on_dolly and not _state.plug_removed and not _state.wrench_slotted:
		_set_channel_collider_enabled(true)
	_update_floor_clearance()


func _on_cycle_reset(channel_id: String) -> void:
	_kill_tweens()
	_clear_all_hover_highlights()
	_detach_viewmodel_cleanly()
	_detach_plug_carry_cleanly()
	_wrench_slotting_busy = false
	_wrench_auto_turning = false
	_wrench_relock_mode = false
	_wrench_dragging = false
	_dolly_pushing = false
	_bayonet_deg = 0.0
	_highest_detent_step = 0
	_relock_detent_step = 0
	_set_dolly_walk_enabled(true)

	var next_sock: ElenaChannelSocket3D = _resolve_channel_socket(channel_id)
	if is_instance_valid(next_sock):
		_channel_socket = next_sock
	_recompute_dolly_clear_xf()
	_update_plug_chalk_labels(channel_id)
	_place_wrench_in_rack(false)

	if is_instance_valid(_channel_socket):
		_channel_socket.set_cap_visible(true)
		_channel_socket.set_cherenkov_extinguished(false)
		_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.LOCKED, false)
		_channel_socket.set_bayonet_rotation_deg(0.0)
		_channel_socket.set_vapor_shimmer_enabled(false)
		_channel_socket.set_seam_steam_enabled(true)
		_set_channel_collider_enabled(true)

	_sync_plug_visuals_visibility()
	_sync_dolly_colliders_to_jolt()
	_sync_wrench_collider_to_jolt()
	_update_floor_clearance()


func _on_state_stage_changed(new_stage: RBMKRefuelState.Stage) -> void:
	if new_stage == RBMKRefuelState.Stage.CLOSEUP_REINSTALL_PLUG and is_instance_valid(_channel_socket):
		# Center the hidden ShieldCapInteractBody directly over CH 24-41 for plug re-installation
		_channel_socket.set_cherenkov_extinguished(true)
		_channel_socket.set_cap_visible(false)
		_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.UNLOCKED, false)
		_channel_socket.set_vapor_shimmer_enabled(false)
		_channel_socket.set_seam_steam_enabled(false)
		_set_channel_collider_enabled(true)
	_sync_dolly_plug_collider_state()


func _raycast_floor_tools(screen_pos: Vector2) -> Object:
	var cam: Camera3D = _get_active_camera()
	if cam == null:
		return null
	var world: World3D = get_world_3d()
	if world == null:
		return null
	if not _player_rid.is_valid():
		_player_rid = _find_player_rid()
	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * RAYCAST_MAX_DIST_M
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, 1 << 1)
	if _player_rid.is_valid():
		query.exclude = [_player_rid]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	var hit_col: Object = hit.get("collider")
	if _player_rid.is_valid():
		var hit_pos: Vector3 = hit.get("position", ray_to) as Vector3
		var occ_query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, hit_pos, 1 << 0)
		occ_query.exclude = [_player_rid]
		var occ: Dictionary = world.direct_space_state.intersect_ray(occ_query)
		if not occ.is_empty():
			var occ_dist: float = ray_from.distance_to(occ.get("position", hit_pos) as Vector3)
			var hit_dist: float = ray_from.distance_to(hit_pos)
			if occ_dist + 0.04 < hit_dist:
				return null
	return hit_col


func _update_hover_highlight() -> void:
	if _state == null or _channel_socket == null:
		return
	if _dolly_pushing:
		if _hovered_target != "":
			_clear_all_hover_highlights()
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var screen_pos: Vector2 = vp.get_mouse_position()
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		screen_pos = vp.get_visible_rect().size * 0.5
	var hit_body: Object = _raycast_floor_tools(screen_pos)
	var channel_body: StaticBody3D = _channel_socket.get_interact_body()

	var next_target: String = ""
	if hit_body == _rack_body and _state.wrench_equipped and not _state.wrench_slotted:
		next_target = "rack"
	elif (hit_body == _wrench_interact_body or (hit_body == _rack_body and _wrench_in_rack)) and not _state.wrench_equipped and not _state.plug_carried:
		next_target = "wrench"
	elif hit_body == _dolly_plug_interact_body and _state.stage == RBMKRefuelState.Stage.CLOSEUP_REINSTALL_PLUG and _state.plug_on_dolly and not _state.wrench_equipped:
		next_target = "dolly_plug"
	elif hit_body == channel_body and _is_channel_hoverable():
		next_target = "channel"
	elif hit_body == _dolly_interact_body and (not _state.wrench_equipped or _state.plug_carried):
		next_target = "dolly"

	if next_target == _hovered_target:
		return
	_clear_all_hover_highlights()
	_hovered_target = next_target
	match _hovered_target:
		"wrench":
			_set_node_meshes_overlay(_wrench_node, _hover_overlay_mat)
		"channel":
			_channel_socket.set_hover_highlight(true)
		"dolly":
			_set_node_meshes_overlay(_dolly_node, _hover_overlay_mat)
		"dolly_plug":
			_set_node_meshes_overlay(_dolly_plug_visual, _hover_overlay_mat)


func _is_channel_hoverable() -> bool:
	if _state == null:
		return false
	if _state.stage == RBMKRefuelState.Stage.CLOSEUP_REINSTALL_PLUG:
		return _state.plug_carried
	if _state.stage == RBMKRefuelState.Stage.CLOSEUP_RELOCK_PLUG:
		return true
	if _state.stage == RBMKRefuelState.Stage.CLOSEUP_STOW_WRENCH:
		return _state.wrench_slotted
	return not _state.plug_carried and not _state.plug_on_dolly and not _state.plug_removed


func _clear_all_hover_highlights() -> void:
	_hovered_target = ""
	if is_instance_valid(_channel_socket):
		_channel_socket.set_hover_highlight(false)
	if is_instance_valid(_wrench_node):
		_set_node_meshes_overlay(_wrench_node, null)
	if is_instance_valid(_dolly_node):
		_set_node_meshes_overlay(_dolly_node, null)
	if is_instance_valid(_dolly_plug_visual):
		_set_node_meshes_overlay(_dolly_plug_visual, null)


func _set_node_meshes_overlay(root: Node, mat: Material) -> void:
	if root == null:
		return
	if root is MeshInstance3D:
		(root as MeshInstance3D).material_overlay = mat
	for child: Node in root.get_children():
		_set_node_meshes_overlay(child, mat)


func _equip_wrench_to_viewmodel() -> void:
	if _wrench_node == null or _state == null:
		return
	_kill_wrench_tween()
	_wrench_slotting_busy = false
	_wrench_auto_turning = false
	_wrench_dragging = false
	_wrench_in_rack = false
	_clear_all_hover_highlights()
	_set_wrench_collider_enabled(false)

	var cam: Camera3D = _get_active_camera()
	if cam != null:
		_attach_viewmodel_to_camera(cam)

	_state.set_wrench_in_rack(false)
	_state.set_wrench_slotted(false)
	_state.set_wrench_equipped(true)
	_update_floor_clearance()
	wrench_equipped.emit()


func _attach_viewmodel_to_camera(cam: Camera3D) -> void:
	if cam == null or _wrench_node == null:
		return
	if _viewmodel_pivot == null or not is_instance_valid(_viewmodel_pivot):
		_viewmodel_pivot = Node3D.new()
		_viewmodel_pivot.name = "WrenchViewmodelPivot"
	if _viewmodel_pivot.get_parent() != cam:
		if _viewmodel_pivot.get_parent() != null:
			_viewmodel_pivot.get_parent().remove_child(_viewmodel_pivot)
		cam.add_child(_viewmodel_pivot)
	_viewmodel_cam = cam

	if _wrench_node.get_parent() != _viewmodel_pivot:
		if _wrench_node.get_parent() != null:
			_wrench_node.get_parent().remove_child(_wrench_node)
		_viewmodel_pivot.add_child(_wrench_node)

	_wrench_node.position = VIEWMODEL_WRENCH_POS
	_wrench_node.rotation_degrees = VIEWMODEL_WRENCH_ROT_DEG
	_wrench_node.scale = VIEWMODEL_WRENCH_SCALE


func _detach_viewmodel_cleanly() -> void:
	_ensure_wrench_under_orig_parent()
	if is_instance_valid(_viewmodel_pivot):
		if _viewmodel_pivot.get_parent() != null:
			_viewmodel_pivot.get_parent().remove_child(_viewmodel_pivot)
		_viewmodel_pivot.queue_free()
	_viewmodel_pivot = null
	_viewmodel_cam = null


func _attach_plug_carry_to_camera(cam: Camera3D) -> void:
	if cam == null or not is_instance_valid(_plug_carry_visual):
		return
	if _plug_carry_pivot == null or not is_instance_valid(_plug_carry_pivot):
		_plug_carry_pivot = Node3D.new()
		_plug_carry_pivot.name = "PlugCarryViewmodelPivot"
	if _plug_carry_pivot.get_parent() != cam:
		if _plug_carry_pivot.get_parent() != null:
			_plug_carry_pivot.get_parent().remove_child(_plug_carry_pivot)
		cam.add_child(_plug_carry_pivot)
	_plug_carry_cam = cam

	if _plug_carry_visual.get_parent() != _plug_carry_pivot:
		if _plug_carry_visual.get_parent() != null:
			_plug_carry_visual.get_parent().remove_child(_plug_carry_visual)
		_plug_carry_pivot.add_child(_plug_carry_visual)

	_plug_carry_visual.position = VIEWMODEL_PLUG_POS
	_plug_carry_visual.rotation_degrees = Vector3(12.0, 0.0, 0.0)
	_plug_carry_visual.scale = Vector3.ONE


func _detach_plug_carry_cleanly() -> void:
	if is_instance_valid(_plug_carry_visual):
		_plug_carry_visual.visible = false
		if _plug_carry_visual.get_parent() != self:
			if _plug_carry_visual.get_parent() != null:
				_plug_carry_visual.get_parent().remove_child(_plug_carry_visual)
			add_child(_plug_carry_visual)
	if is_instance_valid(_plug_carry_pivot):
		if _plug_carry_pivot.get_parent() != null:
			_plug_carry_pivot.get_parent().remove_child(_plug_carry_pivot)
		_plug_carry_pivot.queue_free()
	_plug_carry_pivot = null
	_plug_carry_cam = null


func _ensure_wrench_under_orig_parent() -> void:
	if not is_instance_valid(_wrench_node):
		return
	_wrench_node.scale = Vector3.ONE
	if is_instance_valid(_wrench_orig_parent) and _wrench_node.get_parent() != _wrench_orig_parent:
		if _wrench_node.get_parent() != null:
			_wrench_node.get_parent().remove_child(_wrench_node)
		_wrench_orig_parent.add_child(_wrench_node)


func _place_wrench_in_rack(animate: bool) -> void:
	if not is_instance_valid(_wrench_node):
		return
	_ensure_wrench_under_orig_parent()
	_wrench_node.scale = Vector3.ONE
	_set_wrench_collider_enabled(true)
	_wrench_in_rack = true
	if _state != null:
		_state.set_wrench_in_rack(true)
	if animate and is_inside_tree():
		_kill_wrench_tween()
		_wrench_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		_wrench_tween.tween_property(_wrench_node, "position", _wrench_rack_local_xf.origin, 0.36)
		_wrench_tween.parallel().tween_property(_wrench_node, "quaternion", _wrench_rack_local_xf.basis.get_rotation_quaternion(), 0.36)
		_wrench_tween.tween_callback(_on_wrench_racked_sync)
	else:
		_wrench_node.transform = _wrench_rack_local_xf
		_sync_wrench_collider_to_jolt()


func _on_wrench_racked_sync() -> void:
	if is_instance_valid(_wrench_node):
		_wrench_node.transform = _wrench_rack_local_xf
		_wrench_node.scale = Vector3.ONE
	_sync_wrench_collider_to_jolt()
	_update_floor_clearance()


func try_drop_wrench_at_screen_pos(screen_pos: Vector2, allow_front_fallback: bool = true) -> bool:
	if _state == null or not _state.wrench_equipped or _state.wrench_slotted or not is_instance_valid(_wrench_node):
		return false
	var cam: Camera3D = _get_active_camera()
	if cam == null or not cam.is_inside_tree():
		if allow_front_fallback:
			_drop_wrench_to_floor()
			return true
		return false

	var cam_fwd: Vector3 = Vector3(-cam.global_transform.basis.z.x, 0.0, -cam.global_transform.basis.z.z)
	if cam_fwd.length_squared() > 1e-5:
		cam_fwd = cam_fwd.normalized()
	else:
		cam_fwd = Vector3.FORWARD

	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * WRENCH_AIM_DROP_MAX_DIST_M
	var hit: Dictionary = _raycast_world_surface(ray_from, ray_to)
	if not hit.is_empty():
		var hit_normal: Vector3 = hit.get("normal", Vector3.UP) as Vector3
		if hit_normal.y >= 0.55:
			var hit_pos: Vector3 = hit.get("position", ray_to) as Vector3
			var flat_delta: Vector2 = Vector2(hit_pos.x - cam.global_position.x, hit_pos.z - cam.global_position.z)
			var final_pos: Vector3 = hit_pos
			var final_normal: Vector3 = hit_normal
			if flat_delta.length() < 0.50:
				var push_dir: Vector3 = Vector3(flat_delta.x, 0.0, flat_delta.y).normalized() if flat_delta.length_squared() > 1e-5 else cam_fwd
				var nudged_xz: Vector3 = cam.global_position + push_dir * 0.55
				var down_hit: Dictionary = _raycast_world_surface(
					Vector3(nudged_xz.x, hit_pos.y + 0.5, nudged_xz.z),
					Vector3(nudged_xz.x, hit_pos.y - 1.2, nudged_xz.z)
				)
				if not down_hit.is_empty():
					var dn: Vector3 = down_hit.get("normal", Vector3.UP) as Vector3
					if dn.y >= 0.55:
						final_pos = down_hit.get("position", hit_pos) as Vector3
						final_normal = dn
			_drop_wrench_at_surface(final_pos, final_normal, cam_fwd)
			return true

	if allow_front_fallback:
		_drop_wrench_to_floor()
		return true
	return false


func _compute_wrench_flat_basis(surface_normal: Vector3, cam_fwd: Vector3) -> Basis:
	var axis_z: Vector3 = surface_normal.normalized()
	if axis_z.length_squared() < 1e-5:
		axis_z = Vector3.UP
	var axis_y: Vector3 = cam_fwd.cross(axis_z)
	if axis_y.length_squared() < 1e-5:
		axis_y = Vector3.RIGHT - axis_z * Vector3.RIGHT.dot(axis_z)
	if axis_y.length_squared() < 1e-5:
		axis_y = Vector3.FORWARD - axis_z * Vector3.FORWARD.dot(axis_z)
	axis_y = axis_y.normalized()
	var axis_x: Vector3 = axis_y.cross(axis_z).normalized()
	return Basis(axis_x, axis_y, axis_z)


func _raycast_world_surface(ray_from: Vector3, ray_to: Vector3) -> Dictionary:
	var world: World3D = get_world_3d()
	if world == null:
		return {}
	if not _player_rid.is_valid():
		_player_rid = _find_player_rid()
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, 1 << 0)
	var excludes: Array[RID] = []
	if _player_rid.is_valid():
		excludes.append(_player_rid)
	if is_instance_valid(_dolly_walk_body) and _dolly_walk_body.is_inside_tree():
		excludes.append(_dolly_walk_body.get_rid())
	query.exclude = excludes
	return world.direct_space_state.intersect_ray(query)


func _resolve_drop_surface_in_front(cam: Camera3D) -> Dictionary:
	var cam_fwd: Vector3 = Vector3(-cam.global_transform.basis.z.x, 0.0, -cam.global_transform.basis.z.z)
	if cam_fwd.length_squared() > 1e-5:
		cam_fwd = cam_fwd.normalized()
	else:
		cam_fwd = Vector3.FORWARD

	var drop_dist: float = 1.15
	var wall_probe: Dictionary = _raycast_world_surface(cam.global_position, cam.global_position + cam_fwd * drop_dist)
	if not wall_probe.is_empty():
		var wall_dist: float = cam.global_position.distance_to(wall_probe.get("position", cam.global_position) as Vector3)
		drop_dist = clampf(wall_dist - 0.28, 0.42, 1.15)

	var target_xz: Vector3 = cam.global_position + cam_fwd * drop_dist
	var down_from: Vector3 = Vector3(target_xz.x, cam.global_position.y, target_xz.z)
	var down_hit: Dictionary = _raycast_world_surface(down_from, down_from + Vector3(0.0, -5.0, 0.0))
	if down_hit.is_empty():
		down_hit = _raycast_world_surface(down_from, down_from + Vector3(0.0, -24.0, 0.0))
	if not down_hit.is_empty():
		return {
			"pos": down_hit.get("position", target_xz) as Vector3,
			"normal": down_hit.get("normal", Vector3.UP) as Vector3,
			"fwd": cam_fwd,
		}
	return {
		"pos": Vector3(target_xz.x, maxf(cam.global_position.y - 1.50, 0.0), target_xz.z),
		"normal": Vector3.UP,
		"fwd": cam_fwd,
	}


func _drop_wrench_to_floor() -> void:
	if not is_instance_valid(_wrench_node) or _state == null:
		return
	var cam: Camera3D = _get_active_camera()
	if cam != null and cam.is_inside_tree():
		var resolved: Dictionary = _resolve_drop_surface_in_front(cam)
		_drop_wrench_at_surface(
			resolved["pos"] as Vector3,
			resolved["normal"] as Vector3,
			resolved["fwd"] as Vector3
		)
	else:
		_drop_wrench_at_surface(
			_get_active_channel_world_pos() + Vector3(-1.6, 0.0, 0.8),
			Vector3.UP,
			Vector3.FORWARD
		)


func _drop_wrench_at_surface(surface_pos: Vector3, surface_normal: Vector3, cam_fwd: Vector3) -> void:
	if not is_instance_valid(_wrench_node) or _state == null:
		return
	_kill_wrench_tween()
	_clear_all_hover_highlights()
	_detach_viewmodel_cleanly()
	_wrench_in_rack = false
	_wrench_node.scale = Vector3.ONE

	var drop_basis: Basis = _compute_wrench_flat_basis(surface_normal, cam_fwd)
	var drop_origin: Vector3 = surface_pos + drop_basis.z * WRENCH_FLOOR_HALF_THICK - drop_basis.y * WRENCH_SHAFT_CENTER_Y
	var drop_world_xf: Transform3D = Transform3D(drop_basis, drop_origin)
	var target_local_xf: Transform3D = _world_to_parent_local(_wrench_orig_parent, drop_world_xf)

	_wrench_node.transform = target_local_xf
	_set_wrench_collider_enabled(true)
	_sync_wrench_collider_to_jolt()

	if is_inside_tree() and not _is_qa_smoke_active():
		var hover_world_xf: Transform3D = Transform3D(drop_basis, drop_origin + drop_basis.z * 0.10)
		var hover_local_xf: Transform3D = _world_to_parent_local(_wrench_orig_parent, hover_world_xf)
		_wrench_node.transform = hover_local_xf
		_sync_wrench_collider_to_jolt()
		_wrench_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_wrench_tween.tween_property(_wrench_node, "position", target_local_xf.origin, 0.12)
		_wrench_tween.tween_callback(_sync_wrench_collider_to_jolt)

	_state.set_wrench_in_rack(false)
	_state.set_wrench_equipped(false)
	_state.set_wrench_slotted(false)
	_update_floor_clearance()
	floor_tool_clanked.emit()


func _set_wrench_collider_enabled(enabled: bool) -> void:
	if is_instance_valid(_wrench_interact_body):
		_wrench_interact_body.collision_layer = (1 << 1) if enabled else 0
	for cs: CollisionShape3D in _wrench_col_shapes:
		if is_instance_valid(cs):
			cs.disabled = not enabled


func _set_channel_collider_enabled(enabled: bool) -> void:
	if not is_instance_valid(_channel_socket):
		return
	var ch_body: StaticBody3D = _channel_socket.get_interact_body()
	if is_instance_valid(ch_body):
		ch_body.collision_layer = (1 << 1) if enabled else 0
		if enabled:
			_sync_static_body(ch_body)


func _set_dolly_walk_enabled(enabled: bool) -> void:
	for ws: CollisionShape3D in _dolly_walk_shapes:
		if is_instance_valid(ws):
			ws.disabled = not enabled


func _toggle_dolly_pushing() -> void:
	if _dolly_pushing:
		_stop_dolly_pushing()
	else:
		_start_dolly_pushing()


func _start_dolly_pushing() -> void:
	if not is_instance_valid(_dolly_node):
		return
	_kill_dolly_tween()
	_clear_all_hover_highlights()
	_dolly_pushing = true
	_set_dolly_walk_enabled(false)
	_sync_dolly_plug_collider_state()


func _stop_dolly_pushing() -> void:
	_dolly_pushing = false
	_set_dolly_walk_enabled(true)
	_sync_dolly_colliders_to_jolt()
	_sync_dolly_plug_collider_state()
	_update_floor_clearance()
	floor_tool_clanked.emit()


func _update_dolly_push_pose(delta: float) -> void:
	var cam: Camera3D = _get_active_camera()
	if cam == null or not cam.is_inside_tree():
		return
	var cam_fwd: Vector3 = Vector3(-cam.global_transform.basis.z.x, 0.0, -cam.global_transform.basis.z.z)
	if cam_fwd.length_squared() < 1e-5:
		cam_fwd = Vector3.FORWARD
	else:
		cam_fwd = cam_fwd.normalized()

	var cam_flat: Vector3 = Vector3(cam.global_position.x, 0.010, cam.global_position.z)
	var target_world_pos: Vector3 = _clamp_hall_floor_pos(cam_flat + cam_fwd * 1.25, 0.010)
	var target_yaw: float = atan2(-cam_fwd.z, cam_fwd.x)
	var target_world_xf: Transform3D = Transform3D(Basis(Vector3.UP, target_yaw), target_world_pos)
	var target_local_xf: Transform3D = _world_to_parent_local(_dolly_orig_parent, target_world_xf)

	var blend: float = clampf(1.0 - exp(-12.0 * delta), 0.0, 1.0)
	_dolly_node.transform = _dolly_node.transform.interpolate_with(target_local_xf, blend)
	_sync_dolly_colliders_to_jolt()


func _pickup_plug_from_channel() -> void:
	if _state == null or _channel_socket == null:
		return
	_clear_all_hover_highlights()
	_channel_socket.set_cap_visible(false)
	_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.OPEN, false)
	_channel_socket.set_vapor_shimmer_enabled(true)
	_channel_socket.set_seam_steam_enabled(false)
	_set_channel_collider_enabled(false)

	var cam: Camera3D = _get_active_camera()
	if cam != null:
		_attach_plug_carry_to_camera(cam)

	_state.set_plug_carried(true)
	_sync_plug_visuals_visibility()
	_update_floor_clearance()
	floor_tool_clanked.emit()


func _pickup_plug_from_dolly() -> void:
	if _state == null:
		return
	_clear_all_hover_highlights()
	var cam: Camera3D = _get_active_camera()
	if cam != null:
		_attach_plug_carry_to_camera(cam)

	_state.set_plug_on_dolly(false)
	_state.set_plug_carried(true)
	_sync_plug_visuals_visibility()
	_update_floor_clearance()
	floor_tool_clanked.emit()


func _place_carried_plug_into_channel() -> void:
	if _state == null or _channel_socket == null:
		return
	_clear_all_hover_highlights()
	_detach_plug_carry_cleanly()

	_bayonet_deg = BAYONET_MAX_DEG
	_relock_detent_step = 0
	_channel_socket.set_cherenkov_extinguished(true)
	_channel_socket.set_cap_visible(true)
	_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.UNLOCKED, false)
	_channel_socket.set_bayonet_rotation_deg(BAYONET_MAX_DEG)
	_channel_socket.set_vapor_shimmer_enabled(false)
	_channel_socket.set_seam_steam_enabled(false)
	_set_channel_collider_enabled(true)

	_state.set_plug_carried(false)
	_state.set_plug_reinstalled(true)
	_sync_plug_visuals_visibility()
	_update_floor_clearance()
	floor_tool_clanked.emit()


func _is_near_dolly_for_plug_drop() -> bool:
	if not is_instance_valid(_dolly_node):
		return false
	var cam: Camera3D = _get_active_camera()
	if cam == null:
		return false
	var dolly_pos: Vector3 = _dolly_node.global_position if _dolly_node.is_inside_tree() else _dolly_node.position
	var cam_pos: Vector3 = cam.global_position
	var dist_xz: float = Vector2(dolly_pos.x - cam_pos.x, dolly_pos.z - cam_pos.z).length()
	return dist_xz <= PLUG_DROP_DOLLY_MAX_DIST_M


func _place_carried_plug_onto_dolly() -> void:
	if _state == null:
		return
	_clear_all_hover_highlights()
	_detach_plug_carry_cleanly()

	if is_instance_valid(_channel_socket) and not _state.rod_submerged:
		_channel_socket.set_cap_visible(false)
		_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.OPEN, false)
		_channel_socket.set_vapor_shimmer_enabled(true)
		_channel_socket.set_seam_steam_enabled(false)
		_set_channel_collider_enabled(false)

	_state.set_plug_carried(false)
	_state.set_plug_on_dolly(true)
	if not _state.rod_submerged:
		_state.set_plug_removed(true)
	_sync_plug_visuals_visibility()
	_update_floor_clearance()
	floor_tool_clanked.emit()
	plug_hoisted_to_dolly.emit()


func _compute_slotted_origin() -> Vector3:
	if _channel_socket == null:
		return Vector3.ZERO
	if _wrench_node != null and _wrench_node.is_inside_tree() and _channel_socket.is_inside_tree():
		var wrench_parent: Node3D = _wrench_node.get_parent() as Node3D
		if wrench_parent != null:
			return wrench_parent.to_local(_channel_socket.to_global(Vector3(0.0, WRENCH_KEYHOLE_BOTTOM_Y, 0.0)))
	return _channel_socket.position + Vector3(0.0, WRENCH_KEYHOLE_BOTTOM_Y, 0.0)


func _slot_wrench_and_begin_unlock() -> void:
	if _wrench_node == null or _state == null or _wrench_slotting_busy:
		return
	_kill_wrench_tween()
	_clear_all_hover_highlights()
	_detach_viewmodel_cleanly()
	_wrench_in_rack = false
	_wrench_relock_mode = false
	_state.set_wrench_in_rack(false)
	_state.set_wrench_equipped(false)
	_set_wrench_collider_enabled(true)

	var slotted_origin: Vector3 = _compute_slotted_origin()
	var hover_origin: Vector3 = slotted_origin + Vector3(0.0, WRENCH_HOVER_Y, 0.0)
	_wrench_node.transform = Transform3D(Basis.IDENTITY, hover_origin)

	_bayonet_deg = 0.0
	_highest_detent_step = 0
	_state.set_bayonet_angle_deg(0.0)
	if _channel_socket != null:
		_channel_socket.set_bayonet_rotation_deg(0.0)

	if is_inside_tree():
		_wrench_slotting_busy = true
		_wrench_auto_turning = true
		_wrench_tween = create_tween()
		_wrench_tween.tween_property(_wrench_node, "position", slotted_origin, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_wrench_tween.tween_callback(_on_wrench_slot_finished)
		_wrench_tween.tween_method(_apply_bayonet_angle, 0.0, BAYONET_MAX_DEG, 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		_wrench_tween.tween_callback(_on_auto_unlock_finished)
	else:
		_wrench_node.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(BAYONET_MAX_DEG)), slotted_origin)
		_on_wrench_slot_finished()
		_apply_bayonet_angle(BAYONET_MAX_DEG)
		_on_auto_unlock_finished()


func _slot_wrench_and_begin_relock() -> void:
	if _wrench_node == null or _state == null or _wrench_slotting_busy:
		return
	_kill_wrench_tween()
	_clear_all_hover_highlights()
	_detach_viewmodel_cleanly()
	_wrench_in_rack = false
	_wrench_relock_mode = true
	_state.set_wrench_in_rack(false)
	_state.set_wrench_equipped(false)
	_set_wrench_collider_enabled(true)

	var slotted_origin: Vector3 = _compute_slotted_origin()
	var hover_origin: Vector3 = slotted_origin + Vector3(0.0, WRENCH_HOVER_Y, 0.0)
	var unlocked_basis: Basis = Basis(Vector3.UP, deg_to_rad(BAYONET_MAX_DEG))
	_wrench_node.transform = Transform3D(unlocked_basis, hover_origin)

	_bayonet_deg = BAYONET_MAX_DEG
	_relock_detent_step = 0
	_state.set_bayonet_angle_deg(BAYONET_MAX_DEG)
	if _channel_socket != null:
		_channel_socket.set_bayonet_rotation_deg(BAYONET_MAX_DEG)

	if is_inside_tree():
		_wrench_slotting_busy = true
		_wrench_auto_turning = true
		_wrench_tween = create_tween()
		_wrench_tween.tween_property(_wrench_node, "position", slotted_origin, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_wrench_tween.tween_callback(_on_wrench_slot_finished)
		_wrench_tween.tween_method(_apply_relock_bayonet_angle, BAYONET_MAX_DEG, 0.0, 0.48).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		_wrench_tween.tween_callback(_on_auto_relock_finished)
	else:
		_wrench_node.transform = Transform3D(Basis.IDENTITY, slotted_origin)
		_on_wrench_slot_finished()
		_apply_relock_bayonet_angle(0.0)
		_on_auto_relock_finished()


func _on_wrench_slot_finished() -> void:
	_wrench_slotting_busy = false
	_sync_wrench_collider_to_jolt()
	if _state != null:
		_state.set_wrench_slotted(true)
	_update_floor_clearance()
	wrench_slotted.emit()


func _on_auto_unlock_finished() -> void:
	_wrench_auto_turning = false
	_bayonet_deg = BAYONET_MAX_DEG
	_apply_bayonet_angle(BAYONET_MAX_DEG)
	_sync_wrench_collider_to_jolt()
	if _state != null:
		_state.set_plug_unlocked(true)
	_update_floor_clearance()
	plug_unlocked.emit()


func _on_auto_relock_finished() -> void:
	_wrench_auto_turning = false
	_wrench_relock_mode = false
	_bayonet_deg = 0.0
	_apply_relock_bayonet_angle(0.0)
	if is_instance_valid(_channel_socket):
		_channel_socket.set_channel_state(ElenaChannelSocket3D.ChannelState.LOCKED, false)
	_sync_wrench_collider_to_jolt()
	if _state != null:
		_state.set_plug_relocked(true)
	_update_floor_clearance()
	floor_tool_clanked.emit()


func _compute_wrench_drag_screen_dir(reverse_turn: bool) -> Vector2:
	var cam: Camera3D = _get_active_camera()
	if cam == null or _wrench_node == null or not _wrench_node.is_inside_tree():
		return Vector2(-1.0, 0.0) if reverse_turn else Vector2(1.0, 0.0)
	var cur_rad: float = deg_to_rad(_bayonet_deg)
	var next_deg: float = maxf(_bayonet_deg - 35.0, 0.0) if reverse_turn else minf(_bayonet_deg + 35.0, BAYONET_MAX_DEG)
	var next_rad: float = deg_to_rad(next_deg)
	var handle_r: float = 0.23
	var p0_world: Vector3 = _wrench_node.to_global(Vector3(cos(cur_rad) * handle_r, 1.384, -sin(cur_rad) * handle_r))
	var p1_world: Vector3 = _wrench_node.to_global(Vector3(cos(next_rad) * handle_r, 1.384, -sin(next_rad) * handle_r))
	if cam.is_position_behind(p0_world) or cam.is_position_behind(p1_world):
		return Vector2(-1.0, 0.0) if reverse_turn else Vector2(1.0, 0.0)
	var chord: Vector2 = cam.unproject_position(p1_world) - cam.unproject_position(p0_world)
	if chord.length_squared() < 4.0:
		return Vector2(-1.0, 0.0) if reverse_turn else Vector2(1.0, 0.0)
	return chord.normalized()


func _begin_wrench_drag(relock_mode: bool = false) -> void:
	_kill_wrench_tween()
	_wrench_auto_turning = false
	_wrench_relock_mode = relock_mode
	_wrench_dragging = true
	_wrench_drag_moved = false
	_wrench_drag_screen_dir = _compute_wrench_drag_screen_dir(relock_mode)


func _update_wrench_drag(relative: Vector2) -> void:
	if relative.length_squared() > 2.0:
		_wrench_drag_moved = true
	var delta_deg: float = (relative.dot(_wrench_drag_screen_dir) / BAYONET_DRAG_PIXELS) * BAYONET_MAX_DEG
	if _wrench_relock_mode:
		_bayonet_deg = clampf(_bayonet_deg - delta_deg, 0.0, BAYONET_MAX_DEG)
		_apply_relock_bayonet_angle(_bayonet_deg)
	else:
		_bayonet_deg = clampf(_bayonet_deg + delta_deg, 0.0, BAYONET_MAX_DEG)
		_apply_bayonet_angle(_bayonet_deg)


func _end_wrench_drag() -> void:
	_wrench_dragging = false
	if _wrench_relock_mode:
		if not _wrench_drag_moved and _bayonet_deg > 5.0:
			if is_inside_tree():
				_kill_wrench_tween()
				_wrench_auto_turning = true
				_wrench_tween = create_tween()
				_wrench_tween.tween_method(_apply_relock_bayonet_angle, _bayonet_deg, 0.0, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				_wrench_tween.tween_callback(_on_auto_relock_finished)
			else:
				_on_auto_relock_finished()
			return
		if _bayonet_deg <= 5.0:
			_on_auto_relock_finished()
		return

	if not _wrench_drag_moved and _bayonet_deg < BAYONET_UNLOCK_DEG:
		if is_inside_tree():
			_kill_wrench_tween()
			_wrench_auto_turning = true
			_wrench_tween = create_tween()
			_wrench_tween.tween_method(_apply_bayonet_angle, _bayonet_deg, BAYONET_MAX_DEG, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_wrench_tween.tween_callback(_on_auto_unlock_finished)
		else:
			_on_auto_unlock_finished()
		return

	if _bayonet_deg >= BAYONET_UNLOCK_DEG:
		_bayonet_deg = BAYONET_MAX_DEG
		_apply_bayonet_angle(BAYONET_MAX_DEG)
		if _wrench_node != null and is_inside_tree():
			_kill_wrench_tween()
			_wrench_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_wrench_tween.tween_property(_wrench_node, "rotation_degrees:y", BAYONET_MAX_DEG, 0.16)
		if _state != null:
			_state.set_plug_unlocked(true)
		plug_unlocked.emit()


func _apply_bayonet_angle(deg: float) -> void:
	_bayonet_deg = clampf(deg, 0.0, BAYONET_MAX_DEG)
	if _wrench_node != null:
		_wrench_node.rotation_degrees = Vector3(0.0, _bayonet_deg, 0.0)
	if _channel_socket != null:
		_channel_socket.set_bayonet_rotation_deg(_bayonet_deg)
	if _state != null:
		_state.set_bayonet_angle_deg(_bayonet_deg)

	if _bayonet_deg >= 30.0 and _highest_detent_step < 1:
		_highest_detent_step = 1
		bayonet_detent_clicked.emit(30.0)
	if _bayonet_deg >= 60.0 and _highest_detent_step < 2:
		_highest_detent_step = 2
		bayonet_detent_clicked.emit(60.0)
	if _bayonet_deg >= 89.0 and _highest_detent_step < 3:
		_highest_detent_step = 3
		bayonet_detent_clicked.emit(90.0)


func _apply_relock_bayonet_angle(deg: float) -> void:
	_bayonet_deg = clampf(deg, 0.0, BAYONET_MAX_DEG)
	if _wrench_node != null:
		_wrench_node.rotation_degrees = Vector3(0.0, _bayonet_deg, 0.0)
	if _channel_socket != null:
		_channel_socket.set_bayonet_rotation_deg(_bayonet_deg)
	if _state != null:
		_state.set_bayonet_angle_deg(_bayonet_deg)

	if _bayonet_deg <= 60.0 and _relock_detent_step < 1:
		_relock_detent_step = 1
		bayonet_detent_clicked.emit(60.0)
	if _bayonet_deg <= 30.0 and _relock_detent_step < 2:
		_relock_detent_step = 2
		bayonet_detent_clicked.emit(30.0)
	if _bayonet_deg <= 1.0 and _relock_detent_step < 3:
		_relock_detent_step = 3
		bayonet_detent_clicked.emit(0.0)


func _update_floor_clearance() -> void:
	if _state == null:
		return
	var ch_pos: Vector3 = _get_active_channel_world_pos()
	var dolly_clear: bool = true
	if is_instance_valid(_dolly_node):
		var d_pos: Vector3 = _dolly_node.global_position if _dolly_node.is_inside_tree() else _dolly_node.position
		var d_dist_xz: float = Vector2(d_pos.x - ch_pos.x, d_pos.z - ch_pos.z).length()
		dolly_clear = d_dist_xz >= CLEAR_RADIUS_M

	var wrench_clear: bool = false
	if not _state.wrench_slotted:
		if _state.wrench_equipped or _wrench_in_rack:
			wrench_clear = true
		elif is_instance_valid(_wrench_node):
			var w_pos: Vector3 = _wrench_node.global_position if _wrench_node.is_inside_tree() else _wrench_node.position
			var w_mid: Vector3 = _wrench_node.to_global(Vector3(0.0, WRENCH_SHAFT_CENTER_Y, 0.0)) if _wrench_node.is_inside_tree() else w_pos
			var w_dist_tip: float = Vector2(w_pos.x - ch_pos.x, w_pos.z - ch_pos.z).length()
			var w_dist_mid: float = Vector2(w_mid.x - ch_pos.x, w_mid.z - ch_pos.z).length()
			wrench_clear = minf(w_dist_tip, w_dist_mid) >= CLEAR_RADIUS_M
		else:
			wrench_clear = true

	_state.set_floor_clearance(dolly_clear, wrench_clear)


func _sync_dolly_colliders_to_jolt() -> void:
	_sync_static_body(_dolly_interact_body)
	_sync_static_body(_dolly_walk_body)
	_sync_static_body(_dolly_plug_interact_body)


func _sync_wrench_collider_to_jolt() -> void:
	_sync_static_body(_wrench_interact_body)


func _sync_static_body(body: StaticBody3D) -> void:
	if not is_instance_valid(body) or not body.is_inside_tree():
		return
	body.force_update_transform()
	PhysicsServer3D.body_set_state(body.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, body.global_transform)


func _clamp_hall_floor_pos(world_pos: Vector3, y_height: float) -> Vector3:
	return Vector3(
		clampf(world_pos.x, HALL_CLAMP_X_MIN, HALL_CLAMP_X_MAX),
		y_height,
		clampf(world_pos.z, HALL_CLAMP_Z_MIN, HALL_CLAMP_Z_MAX)
	)


func _world_to_parent_local(parent_node: Node3D, world_xf: Transform3D) -> Transform3D:
	if parent_node != null and parent_node.is_inside_tree():
		return parent_node.global_transform.affine_inverse() * world_xf
	return world_xf


func _get_active_camera() -> Camera3D:
	var vp: Viewport = get_viewport()
	if vp == null:
		return null
	return vp.get_camera_3d()


func _find_player_rid() -> RID:
	var tree: SceneTree = get_tree()
	if tree == null or tree.current_scene == null:
		return RID()
	var player_node: Node = _find_node_named_recursive(tree.current_scene, "OperatorPlayer")
	if player_node is CollisionObject3D:
		return (player_node as CollisionObject3D).get_rid()
	return RID()


func _find_node_named_recursive(root: Node, target_name: String) -> Node:
	if root == null:
		return null
	if root.name == target_name:
		return root
	for child: Node in root.get_children():
		var found: Node = _find_node_named_recursive(child, target_name)
		if found != null:
			return found
	return null


func _init_hover_overlay_mat() -> void:
	if _hover_overlay_mat != null:
		return
	_hover_overlay_mat = StandardMaterial3D.new()
	_hover_overlay_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_hover_overlay_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hover_overlay_mat.albedo_color = Color(1.0, 0.72, 0.18, 0.20)
	_hover_overlay_mat.emission_enabled = true
	_hover_overlay_mat.emission = Color("#ffb000")
	_hover_overlay_mat.emission_energy_multiplier = 0.85
	_owned_materials.append(_hover_overlay_mat)


func _is_qa_smoke_active() -> bool:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and bool(gs.get("qa_smoke_mode")):
		return true
	return false


func _kill_wrench_tween() -> void:
	if _wrench_tween != null and _wrench_tween.is_valid():
		_wrench_tween.kill()
	_wrench_tween = null


func _kill_dolly_tween() -> void:
	if _dolly_tween != null and _dolly_tween.is_valid():
		_dolly_tween.kill()
	_dolly_tween = null


func _kill_tweens() -> void:
	_kill_wrench_tween()
	_kill_dolly_tween()
