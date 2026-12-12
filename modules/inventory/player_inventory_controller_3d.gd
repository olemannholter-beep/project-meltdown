class_name PlayerInventoryController3D
extends Node3D

## First-person diegetic 3D inventory controller for Sector 84.
## Manages 4 Quick-Belt slots (1-4 / Wheel), 8 Satchel slots, and 1 Heavy Two-Handed
## carry slot, camera-mounted 3D hand viewmodel, E world/trunk/fuse interactions,
## and tap-Q gentle drop vs hold-Q charged Jolt physics throwing.

const BELT_SLOTS: int = 4
const SATCHEL_SLOTS: int = 8
const HEAVY_SLOTS: int = 1
const INTERACT_RANGE_M: float = 4.2
const THROW_HOLD_THRESHOLD_SEC: float = 0.24
const THROW_FULL_CHARGE_SEC: float = 1.15

var belt_container: InventoryContainer = null
var satchel_container: InventoryContainer = null
var heavy_container: InventoryContainer = null

var active_belt_slot: int = 0
var _player: TurbineHallPlayerController = null
var _world_items_root: Node3D = null
var _switchgear: HVSwitchgear6kV3D = null
var _workshop: SparePartsWorkshop3D = null

var _viewmodel_pivot: Node3D = null
var _vm_visual_dict: Dictionary = {}
var _vm_equip_tween: Tween = null
var _vm_equip_offset_y: float = 0.0
var _bob_t: float = 0.0
var _satchel: SovietSatchel3D = null

var _q_held: bool = false
var _q_hold_sec: float = 0.0
var _satchel_open: bool = false
var _vehicle_stowed: bool = false
var _sfx_player: AudioStreamPlayer = null
var _ui_click_wav: AudioStreamWAV = null


func _exit_tree() -> void:
	if _vm_equip_tween != null and _vm_equip_tween.is_valid():
		_vm_equip_tween.kill()
	_vm_equip_tween = null
	InventoryItemVisuals.cleanup_visual_dict(_vm_visual_dict)
	_vm_visual_dict.clear()
	if is_instance_valid(_viewmodel_pivot):
		if _viewmodel_pivot.get_parent() != null:
			_viewmodel_pivot.get_parent().remove_child(_viewmodel_pivot)
		_viewmodel_pivot.queue_free()
	_viewmodel_pivot = null
	if is_instance_valid(_satchel):
		if _satchel.get_parent() != null:
			_satchel.get_parent().remove_child(_satchel)
		_satchel.queue_free()
	_satchel = null
	if is_instance_valid(_sfx_player):
		_sfx_player.stop()
		_sfx_player.stream = null
	_sfx_player = null
	_ui_click_wav = null
	_disconnect_container_signals(belt_container)
	_disconnect_container_signals(satchel_container)
	_disconnect_container_signals(heavy_container)
	belt_container = null
	satchel_container = null
	heavy_container = null
	_player = null
	_world_items_root = null
	_switchgear = null
	_workshop = null


func setup(
	p_player: TurbineHallPlayerController,
	p_world_items_root: Node3D,
	p_switchgear: HVSwitchgear6kV3D,
	p_workshop: SparePartsWorkshop3D
) -> void:
	_player = p_player
	_world_items_root = p_world_items_root
	_switchgear = p_switchgear
	_workshop = p_workshop

	if belt_container == null:
		belt_container = InventoryContainer.new()
		belt_container.name = "BeltInventory"
		add_child(belt_container)
		belt_container.initialize_slots(BELT_SLOTS, false)
		belt_container.inventory_changed.connect(_on_any_inventory_changed)

	if satchel_container == null:
		satchel_container = InventoryContainer.new()
		satchel_container.name = "SatchelInventory"
		add_child(satchel_container)
		satchel_container.initialize_slots(SATCHEL_SLOTS, false)
		satchel_container.inventory_changed.connect(_on_any_inventory_changed)

	if heavy_container == null:
		heavy_container = InventoryContainer.new()
		heavy_container.name = "HeavyCarryInventory"
		add_child(heavy_container)
		heavy_container.initialize_slots(HEAVY_SLOTS, true)
		heavy_container.inventory_changed.connect(_on_any_inventory_changed)

	_build_viewmodel()
	_setup_sfx()

	if _player != null and _player.get_camera() != null:
		_satchel = SovietSatchel3D.new()
		_satchel.name = "SovietSatchel3D"
		_player.get_camera().add_child(_satchel)
		_satchel.setup(self, _player.get_camera())

	# Starter operator flashlight in Quick-Belt slot 3 (key 4) so hands start uncluttered at spawn
	var kb1: InventoryItemData = InventoryItemRegistry.get_item("soviet_flashlight_kb1")
	if kb1 != null:
		belt_container.add_item_prefer_slot(kb1, 1, 3)

	_sync_all_state()


func _disconnect_container_signals(c: InventoryContainer) -> void:
	if c != null and c.inventory_changed.is_connected(_on_any_inventory_changed):
		c.inventory_changed.disconnect(_on_any_inventory_changed)


func _build_viewmodel() -> void:
	if _player == null:
		return
	var cam: Camera3D = _player.get_camera()
	if cam == null:
		return
	if is_instance_valid(_viewmodel_pivot):
		_viewmodel_pivot.queue_free()
	_viewmodel_pivot = Node3D.new()
	_viewmodel_pivot.name = "InventoryHandViewmodelPivot"
	_viewmodel_pivot.visible = false
	cam.add_child(_viewmodel_pivot)


func _setup_sfx() -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	if _sfx_player != null:
		return
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "InventoryActionSFX"
	_sfx_player.volume_db = -8.0
	add_child(_sfx_player)
	_ui_click_wav = _synth_click_wav()


func _synth_click_wav() -> AudioStreamWAV:
	var rate: int = 22050
	var samples: int = int(float(rate) * 0.065)
	var buf: PackedByteArray = PackedByteArray()
	buf.resize(samples * 2)
	for i: int in range(samples):
		var t: float = float(i) / float(rate)
		var env: float = exp(-t * 58.0)
		var s: float = clampf((sin(TAU * 620.0 * t) * 0.65 + sin(TAU * 1340.0 * t) * 0.35) * env * 0.6, -1.0, 1.0)
		var iv: int = int(s * 32767.0)
		buf[i * 2] = iv & 0xFF
		buf[i * 2 + 1] = (iv >> 8) & 0xFF
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = buf
	return wav


func _play_click_sfx(pitch: float = 1.0) -> void:
	if _sfx_player != null and _ui_click_wav != null:
		_sfx_player.pitch_scale = pitch
		_sfx_player.stream = _ui_click_wav
		_sfx_player.play()


func _on_any_inventory_changed() -> void:
	_sync_all_state()


func _sync_all_state() -> void:
	var has_card: bool = has_item("komrad_clearance_card")
	if GameState.has_komrad_clearance_card != has_card:
		GameState.set_has_komrad_clearance_card(has_card)

	var has_light: bool = has_item("soviet_flashlight_kb1")
	if _player != null:
		_player.set_flashlight_allowed(has_light)

	_refresh_viewmodel()
	var active: InventoryItemData = get_active_held_item()
	SignalBus.inventory_active_item_changed.emit(active.id if active != null else "", is_carrying_heavy())


func _refresh_viewmodel() -> void:
	if _viewmodel_pivot == null:
		return
	InventoryItemVisuals.cleanup_visual_dict(_vm_visual_dict)
	_vm_visual_dict.clear()

	var held: InventoryItemData = get_active_held_item()
	if held == null or _vehicle_stowed or _satchel_open:
		_viewmodel_pivot.visible = false
		return

	_vm_visual_dict = InventoryItemVisuals.build_item_visual(held, true)
	var vis_root: Node3D = _vm_visual_dict.get("root") as Node3D
	if vis_root != null:
		vis_root.scale = held.viewmodel_scale
		_viewmodel_pivot.add_child(vis_root)
	_viewmodel_pivot.position = held.viewmodel_pos
	_viewmodel_pivot.rotation_degrees = held.viewmodel_rot_deg
	_viewmodel_pivot.visible = true


func _play_equip_raise_tween() -> void:
	if _viewmodel_pivot == null:
		return
	if _vm_equip_tween != null and _vm_equip_tween.is_valid():
		_vm_equip_tween.kill()
	_vm_equip_offset_y = -0.11
	_vm_equip_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_vm_equip_tween.tween_property(self, "_vm_equip_offset_y", 0.0, 0.14)


func set_vehicle_stowed(stowed: bool) -> void:
	_vehicle_stowed = stowed
	_q_held = false
	_q_hold_sec = 0.0
	if stowed and _satchel_open:
		set_satchel_open(false)
	_refresh_viewmodel()


func set_satchel_open(open_on: bool) -> void:
	if _vehicle_stowed and open_on:
		return
	_satchel_open = open_on
	_q_held = false
	_q_hold_sec = 0.0
	if _satchel != null:
		_satchel.set_open(open_on)
	if _player != null:
		_player.set_satchel_open_mode(open_on)
	_refresh_viewmodel()
	_play_click_sfx(1.06 if open_on else 0.88)
	SignalBus.inventory_satchel_toggled.emit(open_on)


func toggle_satchel() -> void:
	set_satchel_open(not _satchel_open)


func qa_set_satchel_preview(open_on: bool, hover_key: String = "") -> void:
	_satchel_open = open_on
	_refresh_viewmodel()
	if _satchel != null:
		_satchel.qa_set_satchel_preview(open_on, hover_key)


func get_satchel() -> SovietSatchel3D:
	return _satchel


func is_satchel_open() -> bool:
	return _satchel_open


func is_carrying_heavy() -> bool:
	return heavy_container != null and not heavy_container.is_slot_empty(0)


func get_active_held_slot() -> InventorySlot:
	if is_carrying_heavy():
		return heavy_container.get_slot(0)
	if belt_container != null:
		return belt_container.get_slot(active_belt_slot)
	return null


func get_active_held_item() -> InventoryItemData:
	var sl: InventorySlot = get_active_held_slot()
	if sl != null and not sl.is_empty():
		return sl.item
	return null


func has_item(item_id: String, qty: int = 1) -> bool:
	var count: int = 0
	if heavy_container != null:
		count += heavy_container.get_item_count(item_id)
	if belt_container != null:
		count += belt_container.get_item_count(item_id)
	if satchel_container != null:
		count += satchel_container.get_item_count(item_id)
	return count >= qty


func get_total_item_count(item_id: String) -> int:
	var total: int = 0
	if heavy_container != null:
		total += heavy_container.get_item_count(item_id)
	if belt_container != null:
		total += belt_container.get_item_count(item_id)
	if satchel_container != null:
		total += satchel_container.get_item_count(item_id)
	return total


func select_belt_slot(slot_idx: int) -> bool:
	var clamped: int = posmod(slot_idx, BELT_SLOTS)
	if is_carrying_heavy():
		_play_click_sfx(0.72)
		return false
	if clamped == active_belt_slot:
		return true
	active_belt_slot = clamped
	_q_held = false
	_q_hold_sec = 0.0
	_play_equip_raise_tween()
	_sync_all_state()
	_play_click_sfx(1.12)
	return true


func cycle_belt_slot(step: int) -> bool:
	return select_belt_slot(active_belt_slot + step)


func try_pickup_item(item: InventoryItemData, qty: int = 1) -> int:
	if item == null or qty <= 0:
		return qty

	if item.is_heavy():
		if heavy_container == null or not heavy_container.is_slot_empty(0):
			return qty
		var rem_h: int = heavy_container.add_item_prefer_slot(item, 1, 0)
		if rem_h == 0:
			_play_equip_raise_tween()
			_play_click_sfx(0.85)
		return qty - (1 - rem_h)

	var was_empty_hand: bool = (get_active_held_item() == null)
	var remaining: int = qty
	if belt_container != null:
		var prev_slot_empty: bool = belt_container.is_slot_empty(active_belt_slot)
		remaining = belt_container.add_item_prefer_slot(item, remaining, active_belt_slot)
		if was_empty_hand and prev_slot_empty and not belt_container.is_slot_empty(active_belt_slot):
			_play_equip_raise_tween()
		elif was_empty_hand and remaining < qty:
			var first_idx: int = belt_container.find_first_slot_with_item(item.id)
			if first_idx >= 0 and not is_carrying_heavy():
				active_belt_slot = first_idx
				_play_equip_raise_tween()
				_sync_all_state()

	if remaining > 0 and satchel_container != null:
		remaining = satchel_container.add_item(item, remaining)

	if remaining < qty:
		_play_click_sfx(1.18)
	return remaining


func try_pickup_world_item(wi: WorldItem3D) -> bool:
	if not is_instance_valid(wi) or wi.item_data == null:
		return false
	var leftover: int = try_pickup_item(wi.item_data, wi.quantity)
	if leftover >= wi.quantity:
		_play_click_sfx(0.65)
		return false
	if leftover <= 0:
		wi.queue_free()
	else:
		wi.quantity = leftover
	return true


func consume_active_held_one() -> InventoryItemData:
	var sl: InventorySlot = get_active_held_slot()
	if sl == null or sl.is_empty():
		return null
	var item_ref: InventoryItemData = sl.item
	if is_carrying_heavy():
		heavy_container.remove_at(0, 1)
	elif belt_container != null:
		belt_container.remove_at(active_belt_slot, 1)
	return item_ref


func drop_active_item(
	is_throw: bool = false,
	charge_norm: float = 0.0,
	origin_override: Vector3 = Vector3.INF,
	dir_override: Vector3 = Vector3.ZERO
) -> WorldItem3D:
	var item_ref: InventoryItemData = consume_active_held_one()
	if item_ref == null:
		return null

	var spawn_pos: Vector3 = global_position + Vector3(0.0, 1.2, 0.0)
	var aim_dir: Vector3 = Vector3.FORWARD
	var cam: Camera3D = _player.get_camera() if _player != null else null
	if origin_override != Vector3.INF and dir_override.length_squared() > 0.001:
		spawn_pos = origin_override
		aim_dir = dir_override.normalized()
	elif cam != null:
		aim_dir = -cam.global_transform.basis.z.normalized()
		if is_throw:
			spawn_pos = cam.global_position + aim_dir * 0.72 + Vector3.DOWN * 0.08
		else:
			spawn_pos = _compute_gentle_drop_pos(cam.global_position, aim_dir, item_ref)

	var wi: WorldItem3D = spawn_world_item(item_ref.id, 1, spawn_pos, Vector3(0.0, _player.rotation_degrees.y if _player != null else 0.0, 0.0))
	if wi == null:
		return null

	if is_throw:
		var cn: float = clampf(charge_norm, 0.0, 1.0)
		var spd: float = lerpf(2.8, 7.2, cn) if item_ref.is_heavy() else lerpf(4.5, 13.5, cn)
		var lift: float = 1.45 if item_ref.is_heavy() else 1.85
		wi.linear_velocity = aim_dir * spd + Vector3.UP * lift
		wi.angular_velocity = Vector3(aim_dir.z * 6.5, 3.2, -aim_dir.x * 6.5)
		_play_click_sfx(0.82)
	else:
		wi.linear_velocity = Vector3(aim_dir.x * 1.1, 0.35, aim_dir.z * 1.1)
		_play_click_sfx(0.95)
	return wi


func drop_slot_item(container: InventoryContainer, slot_idx: int) -> WorldItem3D:
	if container == null:
		return null
	var sl: InventorySlot = container.get_slot(slot_idx)
	if sl == null or sl.is_empty():
		return null
	var item_ref: InventoryItemData = sl.item
	if container.remove_at(slot_idx, 1) <= 0:
		return null
	var cam: Camera3D = _player.get_camera() if _player != null else null
	var spawn_pos: Vector3 = global_position + Vector3(0.0, 1.2, 0.0)
	var aim_dir: Vector3 = Vector3.FORWARD
	if cam != null:
		aim_dir = -cam.global_transform.basis.z.normalized()
		spawn_pos = _compute_gentle_drop_pos(cam.global_position, aim_dir, item_ref)
	var wi: WorldItem3D = spawn_world_item(item_ref.id, 1, spawn_pos, Vector3(0.0, _player.rotation_degrees.y if _player != null else 0.0, 0.0))
	if wi != null:
		wi.linear_velocity = Vector3(aim_dir.x * 1.1, 0.35, aim_dir.z * 1.1)
		_play_click_sfx(0.92)
	return wi


func _compute_gentle_drop_pos(ray_from: Vector3, ray_dir: Vector3, item_ref: InventoryItemData) -> Vector3:
	var max_dist: float = 1.55
	var fallback: Vector3 = ray_from + ray_dir * 1.15
	var world: World3D = get_world_3d()
	if world == null:
		return fallback
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_from + ray_dir * max_dist, 1 << 0)
	if _player != null:
		query.exclude = [_player.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return fallback
	var hit_pos: Vector3 = hit.get("position", fallback) as Vector3
	var hit_n: Vector3 = hit.get("normal", Vector3.UP) as Vector3
	var pad: float = maxf(item_ref.proxy_size.y * 0.5, 0.14)
	return hit_pos + hit_n * pad


func spawn_world_item(
	item_id: String,
	qty: int,
	world_pos: Vector3,
	world_rot_deg: Vector3 = Vector3.ZERO
) -> WorldItem3D:
	var item_data: InventoryItemData = InventoryItemRegistry.get_item(item_id)
	if item_data == null:
		return null
	var wi: WorldItem3D = WorldItem3D.new()
	wi.name = "WorldItem_%s" % item_id
	var parent_node: Node3D = _world_items_root if is_instance_valid(_world_items_root) else get_parent() as Node3D
	if parent_node == null:
		parent_node = self
	parent_node.add_child(wi)
	wi.global_position = world_pos
	wi.rotation_degrees = world_rot_deg
	wi.configure(item_data, qty)
	return wi


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return

	if _q_held and not _vehicle_stowed and not _satchel_open:
		_q_hold_sec += delta

	if _viewmodel_pivot != null and _viewmodel_pivot.visible:
		var held: InventoryItemData = get_active_held_item()
		if held != null:
			_bob_t += delta
			var speed: float = _player.velocity.length() if _player != null else 0.0
			var bob_amp: float = clampf(speed / 5.0, 0.0, 1.0) * 0.012
			var charge_t: float = 0.0
			if _q_held and _q_hold_sec > 0.10:
				charge_t = clampf((_q_hold_sec - 0.10) / (THROW_FULL_CHARGE_SEC - 0.10), 0.0, 1.0)
			var sway: Vector3 = Vector3(
				sin(_bob_t * 6.5) * bob_amp * 0.6 + charge_t * 0.035,
				absf(cos(_bob_t * 6.5)) * bob_amp + sin(_bob_t * 1.8) * 0.002 + _vm_equip_offset_y + charge_t * 0.055,
				charge_t * 0.11
			)
			_viewmodel_pivot.position = held.viewmodel_pos + sway
			_viewmodel_pivot.rotation_degrees = held.viewmodel_rot_deg + Vector3(charge_t * 18.0, charge_t * -8.0, 0.0)


func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode or _vehicle_stowed:
		return
	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed and not ek.echo and ek.physical_keycode == KEY_I:
			if _satchel_open or (_player != null and _player.is_controls_enabled()):
				toggle_satchel()
				get_viewport().set_input_as_handled()
				return
	if _satchel_open and event.is_action_pressed("toggle_mouse"):
		set_satchel_open(false)
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return
	if _vehicle_stowed or _satchel_open:
		return
	if _player != null and not _player.is_controls_enabled():
		return

	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.physical_keycode == KEY_Q and not ek.echo:
			if ek.pressed:
				if get_active_held_item() != null:
					_q_held = true
					_q_hold_sec = 0.0
					get_viewport().set_input_as_handled()
					return
			else:
				if _q_held:
					var hold_t: float = _q_hold_sec
					_q_held = false
					_q_hold_sec = 0.0
					if hold_t >= THROW_HOLD_THRESHOLD_SEC:
						var cn: float = clampf((hold_t - THROW_HOLD_THRESHOLD_SEC) / (THROW_FULL_CHARGE_SEC - THROW_HOLD_THRESHOLD_SEC), 0.0, 1.0)
						drop_active_item(true, cn)
					else:
						drop_active_item(false, 0.0)
					get_viewport().set_input_as_handled()
					return
		elif ek.pressed and not ek.echo:
			match ek.physical_keycode:
				KEY_1:
					select_belt_slot(0)
					get_viewport().set_input_as_handled()
					return
				KEY_2:
					select_belt_slot(1)
					get_viewport().set_input_as_handled()
					return
				KEY_3:
					select_belt_slot(2)
					get_viewport().set_input_as_handled()
					return
				KEY_4:
					select_belt_slot(3)
					get_viewport().set_input_as_handled()
					return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				cycle_belt_slot(-1)
				get_viewport().set_input_as_handled()
				return
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				cycle_belt_slot(1)
				get_viewport().set_input_as_handled()
				return

	if event.is_action_pressed("interact"):
		var ray_screen_pos: Vector2 = get_viewport().get_visible_rect().size * 0.5
		if Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
			ray_screen_pos = get_viewport().get_mouse_position()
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
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1) | (1 << 5))
	if _player != null:
		query.exclude = [_player.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	var col: Object = hit.get("collider")
	if not (col is Node):
		return false

	if col is WorldItem3D:
		return try_pickup_world_item(col as WorldItem3D)

	var node: Node = col as Node
	if node.has_meta("lada_trunk_slot_idx") and node.has_meta("lada_vehicle"):
		var slot_idx: int = int(node.get_meta("lada_trunk_slot_idx"))
		var lada: Lada2106Vehicle3D = node.get_meta("lada_vehicle") as Lada2106Vehicle3D
		if lada != null:
			return lada.try_interact_trunk_cargo_slot(slot_idx, self)
		return false

	if node.has_meta("workshop_fuse_slot_idx"):
		var widx: int = int(node.get_meta("workshop_fuse_slot_idx"))
		return interact_workshop_slot(widx) != "ignored"
	if node.has_meta("workshop_scrap_bin"):
		return interact_scrap_bin()
	if node.has_meta("hv_fuse_disposal_chute"):
		return interact_disposal_chute() != "no_fuse"
	if node.has_meta("hv_fuse_circuit_id"):
		var cid: String = str(node.get_meta("hv_fuse_circuit_id"))
		return interact_switchgear_fuse(cid) != "ignored"
	return false


# ==============================================================================
# Unified Fuse & Switchgear Interaction Handlers (replaces single-item state)
# ==============================================================================

func get_held_fuse_kind_compat() -> String:
	var item: InventoryItemData = get_active_held_item()
	if item == null or item.category != InventoryItemData.ItemCategory.FUSE:
		return ""
	return "big_k500" if item.id.contains("k500") else "standard"


func is_held_fuse_blown_compat() -> bool:
	var item: InventoryItemData = get_active_held_item()
	if item == null or item.category != InventoryItemData.ItemCategory.FUSE:
		return false
	return item.material_variant == &"blown"


func set_held_fuse_compat(kind: String, blown: bool) -> void:
	# Clear any fuse currently in active/heavy slot before setting exact QA fuse state
	if is_carrying_heavy():
		var h_item: InventoryItemData = heavy_container.get_slot(0).item
		if h_item != null and h_item.category == InventoryItemData.ItemCategory.FUSE:
			heavy_container.remove_at(0, 1)
	if belt_container != null:
		var b_sl: InventorySlot = belt_container.get_slot(active_belt_slot)
		if b_sl != null and not b_sl.is_empty() and b_sl.item.category == InventoryItemData.ItemCategory.FUSE:
			belt_container.remove_at(active_belt_slot, 1)

	if kind.is_empty():
		if get_active_held_item() != null and belt_container != null:
			var empty_i: int = belt_container.find_first_empty_slot()
			if empty_i >= 0:
				active_belt_slot = empty_i
		_sync_all_state()
		return
	var target_id: String = ""
	if kind == "big_k500":
		target_id = "pk6_k500_blown" if blown else "pk6_k500_intact"
	else:
		target_id = "pk6_fuse_blown" if blown else "pk6_fuse_intact"
	var new_item: InventoryItemData = InventoryItemRegistry.get_item(target_id)
	if new_item != null:
		if not new_item.is_heavy() and belt_container != null and not belt_container.is_slot_empty(active_belt_slot):
			var empty_i: int = belt_container.find_first_empty_slot()
			if empty_i >= 0:
				active_belt_slot = empty_i
		try_pickup_item(new_item, 1)


func interact_workshop_slot(slot_idx: int) -> String:
	if _workshop == null:
		return "ignored"
	var held: InventoryItemData = get_active_held_item()
	if held == null or (not is_carrying_heavy() and held.category != InventoryItemData.ItemCategory.FUSE):
		var taken_kind: String = _workshop.take_fuse_from_slot(slot_idx)
		if not taken_kind.is_empty():
			var item_id: String = "pk6_k500_intact" if taken_kind == "big_k500" else "pk6_fuse_intact"
			var item_res: InventoryItemData = InventoryItemRegistry.get_item(item_id)
			if item_res != null:
				if not item_res.is_heavy() and belt_container != null and not belt_container.is_slot_empty(active_belt_slot):
					var free_i: int = belt_container.find_first_empty_slot()
					if free_i >= 0:
						active_belt_slot = free_i
				var rem: int = try_pickup_item(item_res, 1)
				if rem > 0:
					_workshop.return_fuse_to_slot(slot_idx, taken_kind)
					return "rejected"
			if _switchgear != null:
				_switchgear.play_fuse_pull_sfx()
			return "picked_%s" % taken_kind
		return "empty_slot"
	elif held.category == InventoryItemData.ItemCategory.FUSE and held.material_variant != &"blown":
		var f_kind: String = "big_k500" if held.id.contains("k500") else "standard"
		if _workshop.return_fuse_to_slot(slot_idx, f_kind):
			consume_active_held_one()
			if _switchgear != null:
				_switchgear.play_fuse_pull_sfx()
			return "returned"
	return "rejected"


func interact_scrap_bin() -> bool:
	var held: InventoryItemData = get_active_held_item()
	if held == null or held.category != InventoryItemData.ItemCategory.FUSE or _workshop == null:
		return false
	var f_kind: String = "big_k500" if held.id.contains("k500") else "standard"
	consume_active_held_one()
	_workshop.deposit_burnt_fuse(f_kind)
	if _switchgear != null:
		_switchgear.play_fuse_pull_sfx()
	return true


func interact_disposal_chute() -> String:
	var held: InventoryItemData = get_active_held_item()
	if held == null or held.category != InventoryItemData.ItemCategory.FUSE:
		return "no_fuse"
	var was_big: bool = held.id.contains("k500")
	var was_blown: bool = (held.material_variant == &"blown")
	var start_pos: Vector3 = (
		_viewmodel_pivot.global_position
		if is_instance_valid(_viewmodel_pivot)
		else (_switchgear.get_disposal_chute_throat_world_pos() + Vector3(-0.6, 0.25, 0.0) if _switchgear != null else global_position)
	)
	consume_active_held_one()
	if _switchgear != null:
		_switchgear.animate_chute_disposal(was_big, was_blown, start_pos)
	return "disposed"


func interact_switchgear_fuse(circuit_id: String) -> String:
	if _switchgear == null or not _switchgear.is_door_open():
		return "ignored"
	if not _switchgear.is_knife_isolated():
		_switchgear.trigger_live_touch_spark_at_circuit(circuit_id)
		if _player != null:
			_player.apply_mechanical_rumble(0.48, 0.24)
		return "live_spark_blocked"

	var cur_state: Sector84Types.FuseState = GameState.get_fuse_state(circuit_id)
	var needs_big: bool = GameState.is_big_fuse_circuit(circuit_id)
	var required_kind: String = "big_k500" if needs_big else "standard"
	var held: InventoryItemData = get_active_held_item()

	if held == null or (not is_carrying_heavy() and held.category != InventoryItemData.ItemCategory.FUSE):
		if cur_state == Sector84Types.FuseState.INTACT or cur_state == Sector84Types.FuseState.BLOWN:
			var was_blown: bool = (cur_state == Sector84Types.FuseState.BLOWN)
			var pick_id: String = ("pk6_k500_blown" if was_blown else "pk6_k500_intact") if needs_big else ("pk6_fuse_blown" if was_blown else "pk6_fuse_intact")
			var item_res: InventoryItemData = InventoryItemRegistry.get_item(pick_id)
			if item_res == null:
				return "ignored"
			if not item_res.is_heavy() and belt_container != null and not belt_container.is_slot_empty(active_belt_slot):
				var free_i: int = belt_container.find_first_empty_slot()
				if free_i >= 0:
					active_belt_slot = free_i
			if try_pickup_item(item_res, 1) > 0:
				return "ignored"
			GameState.set_fuse_state(circuit_id, Sector84Types.FuseState.EMPTY)
			_switchgear.play_fuse_pull_sfx()
			return "pulled_%s" % ("blown" if was_blown else "intact")
		return "bay_empty"
	else:
		if cur_state != Sector84Types.FuseState.EMPTY:
			_switchgear.play_fuse_reject_sfx()
			return "bay_occupied"
		if held.category != InventoryItemData.ItemCategory.FUSE or held.material_variant == &"blown":
			_switchgear.play_fuse_reject_sfx()
			return "wrong_or_blown"
		var held_kind: String = "big_k500" if held.id.contains("k500") else "standard"
		if held_kind != required_kind:
			_switchgear.play_fuse_reject_sfx()
			return "wrong_or_blown"
		consume_active_held_one()
		_switchgear.animate_fuse_insert(circuit_id)
		GameState.set_fuse_state(circuit_id, Sector84Types.FuseState.INTACT)
		return "inserted_intact"


func get_held_summary() -> String:
	var item: InventoryItemData = get_active_held_item()
	if item == null:
		return "EMPTY"
	var sl: InventorySlot = get_active_held_slot()
	if sl != null and sl.quantity > 1:
		return "%s x%d" % [item.display_name, sl.quantity]
	return item.display_name
