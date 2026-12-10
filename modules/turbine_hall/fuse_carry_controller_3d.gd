class_name FuseCarryController3D
extends Node3D

## First-person 3D fuse pickup, held viewmodel, and 6kV switchgear socket interaction controller.
## Handles:
##   - Picking up Standard ПК-6 & BIG ПК-6-К500 spare fuses from SparePartsWorkshop3D rack slots
##   - Returning unused intact fuses to empty workshop slots or tossing blown fuses into BurntFuseScrapBin
##   - Pulling/slotting fuses inside HVSwitchgear6kV3D (enforces Main Breaker DOWN LOTO interlock + live-touch sparks!)

const INTERACT_RANGE_M: float = 4.2
const VIEWMODEL_POS: Vector3 = Vector3(0.24, -0.22, -0.50)
const VIEWMODEL_ROT_DEG: Vector3 = Vector3(16.0, -20.0, 12.0)

var _player: TurbineHallPlayerController = null
var _switchgear: HVSwitchgear6kV3D = null
var _workshop: SparePartsWorkshop3D = null

var held_fuse_kind: String = ""  # "", "standard", or "big_k500"
var held_fuse_blown: bool = false

var _viewmodel_pivot: Node3D = null
var _vm_std: Node3D = null
var _vm_big: Node3D = null
var _vm_std_barrels: Array[MeshInstance3D] = []
var _vm_big_barrels: Array[MeshInstance3D] = []

var _mat_porcelain: StandardMaterial3D = null
var _mat_porcelain_blown: StandardMaterial3D = null
var _mat_brass: StandardMaterial3D = null
var _mat_copper: StandardMaterial3D = null
var _mat_red: StandardMaterial3D = null
var _mat_yellow: StandardMaterial3D = null
var _mat_bakelite: StandardMaterial3D = null
var _owned_mats: Array[StandardMaterial3D] = []
var _bob_t: float = 0.0


func _exit_tree() -> void:
	if is_instance_valid(_viewmodel_pivot):
		if _viewmodel_pivot.get_parent() != null:
			_viewmodel_pivot.get_parent().remove_child(_viewmodel_pivot)
		_viewmodel_pivot.queue_free()
	_viewmodel_pivot = null
	_vm_std = null
	_vm_big = null
	_vm_std_barrels.clear()
	_vm_big_barrels.clear()
	_owned_mats.clear()
	_mat_porcelain = null
	_mat_porcelain_blown = null
	_mat_brass = null
	_mat_copper = null
	_mat_red = null
	_mat_yellow = null
	_mat_bakelite = null
	_player = null
	_switchgear = null
	_workshop = null


func setup(
	p_player: TurbineHallPlayerController,
	p_switchgear: HVSwitchgear6kV3D,
	p_workshop: SparePartsWorkshop3D
) -> void:
	_player = p_player
	_switchgear = p_switchgear
	_workshop = p_workshop
	_init_materials()
	_build_viewmodel()
	_sync_viewmodel()


func _init_materials() -> void:
	if _mat_porcelain != null:
		return
	_mat_porcelain = StandardMaterial3D.new()
	_mat_porcelain.albedo_color = Color("#ede9de")
	_mat_porcelain.roughness = 0.16
	_mat_porcelain.metallic = 0.04
	_mat_porcelain.clearcoat_enabled = true
	_mat_porcelain.clearcoat = 0.85
	_owned_mats.append(_mat_porcelain)

	_mat_porcelain_blown = StandardMaterial3D.new()
	_mat_porcelain_blown.albedo_color = Color("#1c1916")
	_mat_porcelain_blown.roughness = 0.92
	_mat_porcelain_blown.metallic = 0.08
	_owned_mats.append(_mat_porcelain_blown)

	_mat_brass = StandardMaterial3D.new()
	_mat_brass.albedo_color = Color("#9b7834")
	_mat_brass.metallic = 0.82
	_mat_brass.roughness = 0.36
	_owned_mats.append(_mat_brass)

	_mat_copper = StandardMaterial3D.new()
	_mat_copper.albedo_color = Color("#b86b3a")
	_mat_copper.metallic = 0.92
	_mat_copper.roughness = 0.28
	_owned_mats.append(_mat_copper)

	_mat_red = StandardMaterial3D.new()
	_mat_red.albedo_color = Color("#8f1f18")
	_mat_red.roughness = 0.42
	_owned_mats.append(_mat_red)

	_mat_yellow = StandardMaterial3D.new()
	_mat_yellow.albedo_color = Color("#b88218")
	_mat_yellow.roughness = 0.45
	_owned_mats.append(_mat_yellow)

	_mat_bakelite = StandardMaterial3D.new()
	_mat_bakelite.albedo_color = Color("#141414")
	_mat_bakelite.roughness = 0.48
	_owned_mats.append(_mat_bakelite)


func _build_viewmodel() -> void:
	if _player == null:
		return
	var cam: Camera3D = _player.get_camera()
	if cam == null:
		return
	if is_instance_valid(_viewmodel_pivot):
		_viewmodel_pivot.queue_free()

	_viewmodel_pivot = Node3D.new()
	_viewmodel_pivot.name = "HeldFuseViewmodelPivot"
	_viewmodel_pivot.position = VIEWMODEL_POS
	_viewmodel_pivot.rotation_degrees = VIEWMODEL_ROT_DEG
	cam.add_child(_viewmodel_pivot)

	_vm_std = _build_fuse_vm_variant("StandardFuseVM", false, _vm_std_barrels)
	_vm_big = _build_fuse_vm_variant("BigK500FuseVM", true, _vm_big_barrels)
	_viewmodel_pivot.add_child(_vm_std)
	_viewmodel_pivot.add_child(_vm_big)


func _build_fuse_vm_variant(node_name: String, is_big: bool, out_barrels: Array[MeshInstance3D]) -> Node3D:
	out_barrels.clear()
	var root: Node3D = Node3D.new()
	root.name = node_name
	var r: float = 0.044 if is_big else 0.026
	var barrel_len: float = 0.24 if is_big else 0.20
	var cap_h: float = 0.048 if is_big else 0.036

	var b_mi: MeshInstance3D = _make_cyl(r, barrel_len, Vector3.ZERO, _mat_porcelain)
	root.add_child(b_mi)
	out_barrels.append(b_mi)

	for sy: float in [-0.06, 0.0, 0.06]:
		var rib_mi: MeshInstance3D = _make_cyl(r + 0.004, 0.014, Vector3(0.0, sy, 0.0), _mat_porcelain)
		root.add_child(rib_mi)
		out_barrels.append(rib_mi)

	root.add_child(_make_cyl(r + 0.0018, 0.018, Vector3(0.0, barrel_len * 0.38, 0.0), _mat_red))
	root.add_child(_make_cyl(r + 0.0018, 0.014, Vector3(0.0, -barrel_len * 0.38, 0.0), _mat_yellow if is_big else _mat_bakelite))

	for end_s: float in [-1.0, 1.0]:
		root.add_child(_make_cyl(r + 0.003, cap_h, Vector3(0.0, end_s * (barrel_len * 0.5 + cap_h * 0.42), 0.0), _mat_brass))
		root.add_child(_make_box(Vector3(0.032 if is_big else 0.022, 0.036, 0.008), Vector3(0.0, end_s * (barrel_len * 0.5 + cap_h + 0.012), 0.0), _mat_copper))
	return root


func _make_cyl(radius: float, height: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 16
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _make_box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _sync_viewmodel() -> void:
	if _viewmodel_pivot == null:
		return
	var has_fuse: bool = not held_fuse_kind.is_empty()
	_viewmodel_pivot.visible = has_fuse
	if not has_fuse:
		return
	var is_big: bool = (held_fuse_kind == "big_k500")
	if _vm_std != null:
		_vm_std.visible = not is_big
	if _vm_big != null:
		_vm_big.visible = is_big
	var mat_b: Material = _mat_porcelain_blown if held_fuse_blown else _mat_porcelain
	var target_list: Array[MeshInstance3D] = _vm_big_barrels if is_big else _vm_std_barrels
	for mi: MeshInstance3D in target_list:
		if is_instance_valid(mi):
			mi.material_override = mat_b


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _viewmodel_pivot == null or not _viewmodel_pivot.visible:
		return
	_bob_t += delta
	var speed: float = _player.velocity.length() if _player != null else 0.0
	var bob_amp: float = clampf(speed / 5.0, 0.0, 1.0) * 0.012
	_viewmodel_pivot.position = VIEWMODEL_POS + Vector3(
		sin(_bob_t * 6.5) * bob_amp * 0.6,
		absf(cos(_bob_t * 6.5)) * bob_amp + sin(_bob_t * 1.8) * 0.002,
		0.0
	)


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return
	if _player != null and not _player.is_controls_enabled():
		return

	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed and not ek.echo and ek.physical_keycode == KEY_G and not held_fuse_kind.is_empty():
			held_fuse_kind = ""
			held_fuse_blown = false
			_sync_viewmodel()
			if _switchgear != null:
				_switchgear.play_fuse_pull_sfx()
			get_viewport().set_input_as_handled()
			return

	var trigger_ray: bool = false
	var ray_screen_pos: Vector2 = get_viewport().get_visible_rect().size * 0.5
	if event.is_action_pressed("interact"):
		trigger_ray = true
		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			ray_screen_pos = get_viewport().get_mouse_position()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			trigger_ray = true
			if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
				ray_screen_pos = mb.position

	if trigger_ray:
		if _try_interact_at_screen_pos(ray_screen_pos):
			get_viewport().set_input_as_handled()


func _try_interact_at_screen_pos(screen_pos: Vector2) -> bool:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return false
	var world: World3D = get_world_3d()
	if world == null:
		return false
	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * INTERACT_RANGE_M
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	if _player != null:
		query.exclude = [_player.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	var col: Object = hit.get("collider")
	if not (col is Node):
		return false
	var node: Node = col as Node

	if node.has_meta("workshop_fuse_slot_idx"):
		var sidx: int = int(node.get_meta("workshop_fuse_slot_idx"))
		return qa_try_interact_workshop_slot(sidx) != "ignored"
	if node.has_meta("workshop_scrap_bin"):
		if not held_fuse_kind.is_empty() and _workshop != null:
			if held_fuse_blown:
				_workshop.deposit_burnt_fuse(held_fuse_kind)
			else:
				_workshop.deposit_burnt_fuse(held_fuse_kind)
			held_fuse_kind = ""
			held_fuse_blown = false
			_sync_viewmodel()
			if _switchgear != null:
				_switchgear.play_fuse_pull_sfx()
			return true
		return false
	if node.has_meta("hv_fuse_disposal_chute"):
		return qa_try_throw_fuse_in_chute() != "no_fuse"
	if node.has_meta("hv_fuse_circuit_id"):
		var cid: String = str(node.get_meta("hv_fuse_circuit_id"))
		return qa_try_interact_switchgear_fuse(cid) != "ignored"
	return false


func qa_try_throw_fuse_in_chute() -> String:
	if held_fuse_kind.is_empty():
		return "no_fuse"
	var was_big: bool = (held_fuse_kind == "big_k500")
	var was_blown: bool = held_fuse_blown
	var start_pos: Vector3 = (
		_viewmodel_pivot.global_position
		if is_instance_valid(_viewmodel_pivot)
		else (_switchgear.get_disposal_chute_throat_world_pos() + Vector3(-0.6, 0.25, 0.0) if _switchgear != null else global_position)
	)
	held_fuse_kind = ""
	held_fuse_blown = false
	_sync_viewmodel()
	if _switchgear != null:
		_switchgear.animate_chute_disposal(was_big, was_blown, start_pos)
	return "disposed"


func qa_try_interact_workshop_slot(slot_idx: int) -> String:
	if _workshop == null:
		return "ignored"
	if held_fuse_kind.is_empty():
		var taken_kind: String = _workshop.take_fuse_from_slot(slot_idx)
		if not taken_kind.is_empty():
			held_fuse_kind = taken_kind
			held_fuse_blown = false
			_sync_viewmodel()
			if _switchgear != null:
				_switchgear.play_fuse_pull_sfx()
			return "picked_%s" % taken_kind
		return "empty_slot"
	elif not held_fuse_blown:
		if _workshop.return_fuse_to_slot(slot_idx, held_fuse_kind):
			held_fuse_kind = ""
			held_fuse_blown = false
			_sync_viewmodel()
			if _switchgear != null:
				_switchgear.play_fuse_pull_sfx()
			return "returned"
	return "rejected"


func qa_try_interact_switchgear_fuse(circuit_id: String) -> String:
	if _switchgear == null or not _switchgear.is_door_open():
		return "ignored"

	# Strict LOTO Safety Interlock: Main Breaker MUST be pulled DOWN before touching any fuse bay!
	if not _switchgear.is_knife_isolated():
		_switchgear.trigger_live_touch_spark_at_circuit(circuit_id)
		if _player != null:
			_player.apply_mechanical_rumble(0.48, 0.24)
		return "live_spark_blocked"

	var cur_state: Sector84Types.FuseState = GameState.get_fuse_state(circuit_id)
	var needs_big: bool = GameState.is_big_fuse_circuit(circuit_id)
	var required_kind: String = "big_k500" if needs_big else "standard"

	if held_fuse_kind.is_empty():
		if cur_state == Sector84Types.FuseState.INTACT or cur_state == Sector84Types.FuseState.BLOWN:
			held_fuse_kind = required_kind
			held_fuse_blown = (cur_state == Sector84Types.FuseState.BLOWN)
			GameState.set_fuse_state(circuit_id, Sector84Types.FuseState.EMPTY)
			_sync_viewmodel()
			_switchgear.play_fuse_pull_sfx()
			return "pulled_%s" % ("blown" if held_fuse_blown else "intact")
		return "bay_empty"
	else:
		if cur_state != Sector84Types.FuseState.EMPTY:
			_switchgear.play_fuse_reject_sfx()
			return "bay_occupied"
		if held_fuse_blown or held_fuse_kind != required_kind:
			_switchgear.play_fuse_reject_sfx()
			return "wrong_or_blown"
		held_fuse_kind = ""
		held_fuse_blown = false
		_sync_viewmodel()
		_switchgear.animate_fuse_insert(circuit_id)
		GameState.set_fuse_state(circuit_id, Sector84Types.FuseState.INTACT)
		return "inserted_intact"


func qa_set_held_fuse(kind: String, blown: bool) -> void:
	held_fuse_kind = kind
	held_fuse_blown = blown
	_sync_viewmodel()


func get_held_fuse_summary() -> String:
	if held_fuse_kind.is_empty():
		return "NONE"
	return "%s (%s)" % [
		"BIG K-500" if held_fuse_kind == "big_k500" else "STD PK-6",
		"BLOWN" if held_fuse_blown else "INTACT",
	]
