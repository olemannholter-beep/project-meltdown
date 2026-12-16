class_name RBMKRefuelState
extends RefCounted

## Shared FSM & physical invariant state for the RBMK-1000 Schema E ("Elena")
## Option 2 Single-Clamp Revolving-Cask Refueling Loop:
##   Floor Prep -> [F] Fresh Fuel Well -> [C] CH 24-41 (0->70 BAR, Extract Spent,
##   Index & Insert Fresh, Vent & Unclamp) -> [P] Spent Fuel Pool -> Floor Close-Up.

enum Stage {
	PLUG_LOCKED,
	FLOOR_READY,              # CH 24-41 plug on dolly & floor clear; drive to [F] Fresh Well
	FRESH_LOADED,             # Slot B loaded with fresh U-235 rod; drive to [C] CH 24-41
	CORE_SEALED_EQUALIZING,   # Clamped on CH 24-41; sweeping 0 -> 70 BAR
	CORE_READY_EXTRACT,       # 70 BAR equalized; ready for [2. EXTRACT SPENT]
	SPENT_EXTRACTED,          # Slot A has spent rod, Slot B has fresh; ready for [3. INSERT FRESH]
	FRESH_INSERTED,           # Fresh rod seated in CH 24-41; press [▲ UNCLAMP & RAISE]
	POOL_TRANSIT,             # Unclamped with spent rod in Slot A; drive to [P] Pool & press [4. DROP IN POOL]
	CLOSEUP_REINSTALL_PLUG,   # Spent rod submerged; walk down, roll dolly & reinstall 350kg plug into CH 24-41
	CLOSEUP_RELOCK_PLUG,      # Plug seated at 90 deg; slot T-Bar wrench & twist 90 -> 0 deg to lock
	CLOSEUP_STOW_WRENCH,      # Plug locked at 0 deg; return T-Bar wrench upright into Staging Bay rack
	REFUEL_CYCLE_COMPLETE,    # Full RBMK-1000 refueling shift complete
}

const HALL_Z_SHIFT: float = -18.0
const CHANNEL_ID_HERO: String = "24-41"
const FRESH_WELL_WORLD: Vector3 = Vector3(-4.25, 0.0, -64.00 + HALL_Z_SHIFT)
const CHANNEL_24_41_WORLD: Vector3 = Vector3(2.25, 0.0, -50.75 + HALL_Z_SHIFT)
const CHANNEL_22_41_WORLD: Vector3 = Vector3(1.75, 0.0, -50.75 + HALL_Z_SHIFT)
const CHANNEL_24_39_WORLD: Vector3 = Vector3(2.25, 0.0, -51.25 + HALL_Z_SHIFT)
const CHANNEL_20_37_WORLD: Vector3 = Vector3(1.25, 0.0, -51.75 + HALL_Z_SHIFT)
const POOL_DROP_WORLD: Vector3 = Vector3(9.55, 0.0, -54.50 + HALL_Z_SHIFT)

const HERO_CHANNEL_ORDER: Array[String] = ["24-41", "22-41", "24-39", "20-37"]
const HERO_CHANNEL_WORLDS: Dictionary = {
	"24-41": CHANNEL_24_41_WORLD,
	"22-41": CHANNEL_22_41_WORLD,
	"24-39": CHANNEL_24_39_WORLD,
	"20-37": CHANNEL_20_37_WORLD,
}

const FRESH_ALIGN_TOLERANCE_M: float = 0.24
const CORE_ALIGN_TOLERANCE_M: float = 0.16
const POOL_ALIGN_TOLERANCE_M: float = 0.28
const TARGET_EQUALIZED_BAR: float = 70.0
const EQUALIZED_MIN_BAR: float = 69.5

signal stage_changed(new_stage: Stage)
signal wrench_equipped_changed(equipped: bool)
signal wrench_slotted_changed(slotted: bool)
signal bayonet_angle_changed(deg: float)
signal plug_unlocked_changed(unlocked: bool)
signal plug_carried_changed(carried: bool)
signal plug_on_dolly_changed(on_dolly: bool)
signal floor_clearance_changed(dolly_clear: bool, wrench_clear: bool)
signal plug_removed_changed(removed: bool)
signal crane_pose_changed(world_x: float, world_z: float, snout_seal: float, hoist_norm: float)
signal seal_pressure_changed(bar: float, equalized: bool)
signal cask_slots_changed(spent_loaded: bool, fresh_loaded: bool)
signal interlock_fault(reason: String)
signal radiation_pulse_changed(level: float, world_pos: Vector3)
signal rod_in_cask_changed(in_cask: bool)
signal rod_submerged_completed(channel_id: String)
signal active_channel_changed(channel_id: String)
signal fresh_stock_changed(available_count: int, capacity: int)
signal cycle_reset(channel_id: String)
signal state_reset()

var active_channel_id: String = CHANNEL_ID_HERO
var stage: Stage = Stage.PLUG_LOCKED
var wrench_equipped: bool = false
var wrench_slotted: bool = false
var wrench_in_rack: bool = true
var bayonet_angle_deg: float = 0.0
var plug_unlocked: bool = false
var plug_carried: bool = false
var plug_on_dolly: bool = false
var dolly_clear_of_channel: bool = true
var wrench_clear_of_channel: bool = true
var plug_removed: bool = false
var plug_reinstalled: bool = false
var plug_relocked: bool = false

var crane_world_x: float = 0.0
var crane_world_z: float = -56.50 + HALL_Z_SHIFT
var snout_seal: float = 0.0
var hoist_norm: float = 0.0  # 0.0 = raised inside cask, 1.0 = lowered
var seal_pressure_bar: float = 0.0
var pressure_equalized: bool = false
var grapple_extracting: bool = false
var drum_indexing: bool = false

var fresh_well_has_stock: bool = true
var fresh_well_stock_count: int = 1
var fresh_well_capacity: int = 4
var channel_status_map: Dictionary = {
	"24-41": "DEPLETED",
	"22-41": "DEPLETED",
	"24-39": "DEPLETED",
	"20-37": "DEPLETED",
}
var fresh_rod_in_cask: bool = false
var fresh_rod_inserted: bool = false
var rod_in_cask: bool = false  # Slot A: Spent rod inside shielded RZM cask
var rod_submerged: bool = false
var radiation_pulse_level: float = 0.0
var radiation_pulse_pos: Vector3 = CHANNEL_24_41_WORLD


func reset_state() -> void:
	active_channel_id = CHANNEL_ID_HERO
	wrench_equipped = false
	wrench_slotted = false
	wrench_in_rack = true
	bayonet_angle_deg = 0.0
	plug_unlocked = false
	plug_carried = false
	plug_on_dolly = false
	dolly_clear_of_channel = true
	wrench_clear_of_channel = true
	plug_removed = false
	plug_reinstalled = false
	plug_relocked = false

	crane_world_x = 0.0
	crane_world_z = -56.50 + HALL_Z_SHIFT
	snout_seal = 0.0
	hoist_norm = 0.0
	seal_pressure_bar = 0.0
	pressure_equalized = false
	grapple_extracting = false
	drum_indexing = false

	fresh_well_has_stock = true
	fresh_well_stock_count = 1
	fresh_well_capacity = 4
	channel_status_map = {
		"24-41": "DEPLETED",
		"22-41": "DEPLETED",
		"24-39": "DEPLETED",
		"20-37": "DEPLETED",
	}
	fresh_rod_in_cask = false
	fresh_rod_inserted = false
	rod_in_cask = false
	rod_submerged = false
	radiation_pulse_level = 0.0
	radiation_pulse_pos = CHANNEL_24_41_WORLD

	_set_stage_internal(Stage.PLUG_LOCKED)
	wrench_equipped_changed.emit(wrench_equipped)
	wrench_slotted_changed.emit(wrench_slotted)
	bayonet_angle_changed.emit(bayonet_angle_deg)
	plug_unlocked_changed.emit(plug_unlocked)
	plug_carried_changed.emit(plug_carried)
	plug_on_dolly_changed.emit(plug_on_dolly)
	floor_clearance_changed.emit(dolly_clear_of_channel, wrench_clear_of_channel)
	plug_removed_changed.emit(plug_removed)
	seal_pressure_changed.emit(seal_pressure_bar, pressure_equalized)
	cask_slots_changed.emit(rod_in_cask, fresh_rod_in_cask)
	rod_in_cask_changed.emit(rod_in_cask)
	crane_pose_changed.emit(crane_world_x, crane_world_z, snout_seal, hoist_norm)
	radiation_pulse_changed.emit(radiation_pulse_level, radiation_pulse_pos)
	active_channel_changed.emit(active_channel_id)
	fresh_stock_changed.emit(fresh_well_stock_count, fresh_well_capacity)
	state_reset.emit()


func begin_next_channel_cycle() -> void:
	wrench_equipped = false
	wrench_slotted = false
	wrench_in_rack = true
	bayonet_angle_deg = 0.0
	plug_unlocked = false
	plug_carried = false
	plug_on_dolly = false
	dolly_clear_of_channel = true
	wrench_clear_of_channel = true
	plug_removed = false
	plug_reinstalled = false
	plug_relocked = false

	snout_seal = 0.0
	hoist_norm = 0.0
	seal_pressure_bar = 0.0
	pressure_equalized = false
	grapple_extracting = false
	drum_indexing = false

	fresh_rod_in_cask = false
	fresh_rod_inserted = false
	rod_in_cask = false
	rod_submerged = false
	radiation_pulse_level = 0.0
	radiation_pulse_pos = get_active_core_world()

	_set_stage_internal(Stage.PLUG_LOCKED)
	wrench_equipped_changed.emit(wrench_equipped)
	wrench_slotted_changed.emit(wrench_slotted)
	bayonet_angle_changed.emit(bayonet_angle_deg)
	plug_unlocked_changed.emit(plug_unlocked)
	plug_carried_changed.emit(plug_carried)
	plug_on_dolly_changed.emit(plug_on_dolly)
	floor_clearance_changed.emit(dolly_clear_of_channel, wrench_clear_of_channel)
	plug_removed_changed.emit(plug_removed)
	seal_pressure_changed.emit(seal_pressure_bar, pressure_equalized)
	cask_slots_changed.emit(rod_in_cask, fresh_rod_in_cask)
	rod_in_cask_changed.emit(rod_in_cask)
	crane_pose_changed.emit(crane_world_x, crane_world_z, snout_seal, hoist_norm)
	radiation_pulse_changed.emit(radiation_pulse_level, radiation_pulse_pos)
	cycle_reset.emit(active_channel_id)


func get_fresh_delta() -> Vector2:
	return Vector2(crane_world_x - FRESH_WELL_WORLD.x, crane_world_z - FRESH_WELL_WORLD.z)


func get_fresh_distance_m() -> float:
	return get_fresh_delta().length()


func get_active_core_world() -> Vector3:
	if HERO_CHANNEL_WORLDS.has(active_channel_id):
		return HERO_CHANNEL_WORLDS[active_channel_id] as Vector3
	return CHANNEL_24_41_WORLD


func get_active_channel_world() -> Vector3:
	return get_active_core_world()


func get_channel_world(channel_id: String) -> Vector3:
	if HERO_CHANNEL_WORLDS.has(channel_id):
		return HERO_CHANNEL_WORLDS[channel_id] as Vector3
	return CHANNEL_24_41_WORLD


func set_active_channel(channel_id: String) -> bool:
	if not HERO_CHANNEL_WORLDS.has(channel_id):
		return false
	if active_channel_id == channel_id:
		return true
	var current_done: bool = (
		stage == Stage.REFUEL_CYCLE_COMPLETE
		or (str(channel_status_map.get(active_channel_id, "DEPLETED")) == "REFUELED" and plug_reinstalled and plug_relocked and not wrench_slotted)
	)
	var should_reset_cycle: bool = (
		current_done
		and str(channel_status_map.get(channel_id, "DEPLETED")) != "REFUELED"
	)
	active_channel_id = channel_id
	active_channel_changed.emit(active_channel_id)
	if should_reset_cycle:
		begin_next_channel_cycle()
	else:
		crane_pose_changed.emit(crane_world_x, crane_world_z, snout_seal, hoist_norm)
	return true


func get_completed_channel_count() -> int:
	var cnt: int = 0
	for ch_id: String in HERO_CHANNEL_ORDER:
		if str(channel_status_map.get(ch_id, "DEPLETED")) == "REFUELED":
			cnt += 1
	return cnt


func get_channel_status(channel_id: String) -> String:
	if str(channel_status_map.get(channel_id, "")) == "REFUELED":
		return "REFUELED"
	if channel_id == active_channel_id:
		return "ACTIVE"
	return str(channel_status_map.get(channel_id, "DEPLETED"))


func get_core_delta() -> Vector2:
	var cw: Vector3 = get_active_core_world()
	return Vector2(crane_world_x - cw.x, crane_world_z - cw.z)


func get_core_distance_m() -> float:
	return get_core_delta().length()


func get_pool_delta() -> Vector2:
	return Vector2(crane_world_x - POOL_DROP_WORLD.x, crane_world_z - POOL_DROP_WORLD.z)


func get_pool_distance_m() -> float:
	return get_pool_delta().length()


func is_aligned_to_fresh_well() -> bool:
	return get_fresh_distance_m() <= FRESH_ALIGN_TOLERANCE_M


func is_aligned_to_core() -> bool:
	return get_core_distance_m() <= CORE_ALIGN_TOLERANCE_M


func is_aligned_to_pool() -> bool:
	return get_pool_distance_m() <= POOL_ALIGN_TOLERANCE_M


func is_channel_clear_for_crane() -> bool:
	return (
		plug_removed
		and plug_on_dolly
		and not plug_carried
		and not plug_reinstalled
		and dolly_clear_of_channel
		and wrench_clear_of_channel
	)


func can_load_fresh_rod() -> bool:
	return (
		is_channel_clear_for_crane()
		and fresh_well_has_stock
		and is_aligned_to_fresh_well()
		and snout_seal <= 0.05
		and not fresh_rod_in_cask
		and not fresh_rod_inserted
		and not rod_in_cask
		and not rod_submerged
		and not grapple_extracting
		and not drum_indexing
	)


func can_clamp_snout() -> bool:
	return (
		is_channel_clear_for_crane()
		and fresh_rod_in_cask
		and is_aligned_to_core()
		and not fresh_rod_inserted
		and not rod_submerged
		and not grapple_extracting
		and not drum_indexing
	)


func can_unclamp_snout() -> bool:
	return (
		snout_seal >= 0.95
		and hoist_norm <= 0.05
		and not drum_indexing
		and not grapple_extracting
		and (fresh_rod_inserted or (not rod_in_cask and not fresh_rod_inserted))
	)


func can_extract_spent_rod() -> bool:
	return (
		snout_seal >= 0.95
		and pressure_equalized
		and is_aligned_to_core()
		and fresh_rod_in_cask
		and not rod_in_cask
		and not fresh_rod_inserted
		and not grapple_extracting
		and not drum_indexing
	)


func can_insert_fresh_rod() -> bool:
	return (
		snout_seal >= 0.95
		and pressure_equalized
		and is_aligned_to_core()
		and rod_in_cask
		and fresh_rod_in_cask
		and not fresh_rod_inserted
		and not grapple_extracting
		and not drum_indexing
	)


func can_drop_in_pool() -> bool:
	return (
		rod_in_cask
		and fresh_rod_inserted
		and is_aligned_to_pool()
		and snout_seal <= 0.05
		and not rod_submerged
		and not grapple_extracting
		and not drum_indexing
	)


func can_move_crane() -> bool:
	if snout_seal > 0.05:
		return false
	if grapple_extracting or drum_indexing:
		return false
	if hoist_norm > 0.08:
		return false
	return true


func can_lower_hoist_to_core() -> bool:
	return can_extract_spent_rod() or can_insert_fresh_rod()


func can_lower_hoist_to_pool() -> bool:
	return can_drop_in_pool()


func get_active_target_kind() -> String:
	match stage:
		Stage.FLOOR_READY:
			return "fresh"
		Stage.POOL_TRANSIT:
			return "pool"
		Stage.CLOSEUP_REINSTALL_PLUG, Stage.CLOSEUP_RELOCK_PLUG, Stage.CLOSEUP_STOW_WRENCH, Stage.REFUEL_CYCLE_COMPLETE:
			return "core"
		_:
			return "core"


func get_active_target_world() -> Vector3:
	match get_active_target_kind():
		"fresh":
			return FRESH_WELL_WORLD
		"pool":
			return POOL_DROP_WORLD
		_:
			return get_active_core_world()


func set_wrench_equipped(equipped: bool) -> void:
	if wrench_equipped == equipped:
		return
	wrench_equipped = equipped
	wrench_equipped_changed.emit(wrench_equipped)
	_recompute_stage()


func set_wrench_slotted(slotted: bool) -> void:
	if wrench_slotted == slotted:
		return
	wrench_slotted = slotted
	wrench_slotted_changed.emit(wrench_slotted)
	_recompute_stage()


func set_wrench_in_rack(in_rack: bool) -> void:
	if wrench_in_rack == in_rack:
		return
	wrench_in_rack = in_rack
	_recompute_stage()


func set_bayonet_angle_deg(deg: float) -> void:
	var clamped: float = clampf(deg, 0.0, 90.0)
	if not is_equal_approx(bayonet_angle_deg, clamped):
		bayonet_angle_deg = clamped
		bayonet_angle_changed.emit(bayonet_angle_deg)
	if not rod_submerged and wrench_slotted and clamped >= 85.0 and not plug_unlocked:
		set_plug_unlocked(true)
	if plug_reinstalled and wrench_slotted and clamped <= 5.0 and not plug_relocked:
		set_plug_relocked(true)


func set_plug_unlocked(unlocked: bool) -> void:
	if unlocked and not wrench_slotted:
		emit_interlock_fault("EQUIP T-BAR WRENCH FIRST")
		return
	if plug_unlocked == unlocked:
		return
	plug_unlocked = unlocked
	plug_unlocked_changed.emit(plug_unlocked)
	_recompute_stage()


func set_plug_carried(carried: bool) -> void:
	if carried and not plug_unlocked and not rod_submerged:
		emit_interlock_fault("UNLOCK CH %s PLUG FIRST" % active_channel_id)
		return
	if plug_carried != carried:
		plug_carried = carried
		plug_carried_changed.emit(plug_carried)
	_recompute_stage()


func set_plug_on_dolly(on_dolly: bool) -> void:
	if plug_on_dolly != on_dolly:
		plug_on_dolly = on_dolly
		plug_on_dolly_changed.emit(plug_on_dolly)
	_recompute_stage()


func set_floor_clearance(dolly_clear: bool, wrench_clear: bool) -> void:
	if dolly_clear_of_channel != dolly_clear or wrench_clear_of_channel != wrench_clear:
		dolly_clear_of_channel = dolly_clear
		wrench_clear_of_channel = wrench_clear
		floor_clearance_changed.emit(dolly_clear_of_channel, wrench_clear_of_channel)
	_recompute_stage()


func set_plug_removed(removed: bool) -> void:
	if removed and not plug_unlocked:
		emit_interlock_fault("UNLOCK CH %s PLUG FIRST" % active_channel_id)
		return
	if plug_removed != removed:
		plug_removed = removed
		plug_removed_changed.emit(plug_removed)
	_recompute_stage()


func set_plug_reinstalled(reinstalled: bool) -> void:
	if plug_reinstalled != reinstalled:
		plug_reinstalled = reinstalled
	_recompute_stage()


func set_plug_relocked(relocked: bool) -> void:
	if plug_relocked != relocked:
		plug_relocked = relocked
		if relocked:
			plug_unlocked = false
			plug_unlocked_changed.emit(false)
			plug_removed = false
			plug_removed_changed.emit(false)
	_recompute_stage()


func set_crane_world_pos(world_x: float, world_z: float) -> void:
	var changed: bool = not is_equal_approx(crane_world_x, world_x) or not is_equal_approx(crane_world_z, world_z)
	crane_world_x = world_x
	crane_world_z = world_z
	if changed:
		crane_pose_changed.emit(crane_world_x, crane_world_z, snout_seal, hoist_norm)
	_recompute_stage()


func set_snout_seal(seal: float) -> bool:
	var clamped: float = clampf(seal, 0.0, 1.0)
	if clamped > 0.05 and snout_seal <= 0.05 and not can_clamp_snout():
		if not is_channel_clear_for_crane():
			emit_interlock_fault("FAULT: CLEAR CH %s FLOOR FIRST" % active_channel_id)
		elif not fresh_rod_in_cask:
			emit_interlock_fault("FAULT: LOAD FRESH ROD AT [F] WELL FIRST")
		elif not is_aligned_to_core():
			emit_interlock_fault("FAULT: ALIGN OVER [C] CH %s FIRST" % active_channel_id)
		else:
			emit_interlock_fault("FAULT: INTERLOCK BLOCKED")
		return false
	if clamped < 0.95 and snout_seal >= 0.95 and not can_unclamp_snout():
		if hoist_norm > 0.05:
			emit_interlock_fault("FAULT: RAISE HOIST FIRST")
		elif rod_in_cask and not fresh_rod_inserted:
			emit_interlock_fault("FAULT: PRESS [3. INSERT FRESH] BEFORE UNCLAMPING")
		else:
			emit_interlock_fault("FAULT: OPERATION IN PROGRESS")
		return false
	if not is_equal_approx(snout_seal, clamped):
		snout_seal = clamped
		crane_pose_changed.emit(crane_world_x, crane_world_z, snout_seal, hoist_norm)
	_recompute_stage()
	return true


func set_seal_pressure_bar(bar: float) -> void:
	var clamped: float = clampf(bar, 0.0, 80.0)
	var eq_now: bool = clamped >= EQUALIZED_MIN_BAR
	if not is_equal_approx(seal_pressure_bar, clamped) or pressure_equalized != eq_now:
		seal_pressure_bar = clamped
		pressure_equalized = eq_now
		seal_pressure_changed.emit(seal_pressure_bar, pressure_equalized)
	_recompute_stage()


func set_hoist_norm(norm: float) -> void:
	var clamped: float = clampf(norm, 0.0, 1.0)
	if not is_equal_approx(hoist_norm, clamped):
		hoist_norm = clamped
		crane_pose_changed.emit(crane_world_x, crane_world_z, snout_seal, hoist_norm)
	_recompute_stage()


func set_grapple_extracting(active: bool) -> void:
	if grapple_extracting != active:
		grapple_extracting = active
		crane_pose_changed.emit(crane_world_x, crane_world_z, snout_seal, hoist_norm)
	_recompute_stage()


func set_drum_indexing(active: bool) -> void:
	if drum_indexing != active:
		drum_indexing = active
		crane_pose_changed.emit(crane_world_x, crane_world_z, snout_seal, hoist_norm)
	_recompute_stage()


func set_fresh_well_has_stock(has_stock: bool) -> void:
	if fresh_well_has_stock != has_stock:
		fresh_well_has_stock = has_stock
		if not has_stock and fresh_well_stock_count > 0:
			fresh_well_stock_count = 0
		elif has_stock and fresh_well_stock_count <= 0:
			fresh_well_stock_count = 1
		fresh_stock_changed.emit(fresh_well_stock_count, fresh_well_capacity)
		cask_slots_changed.emit(rod_in_cask, fresh_rod_in_cask)


func set_fresh_well_stock(available_count: int, capacity: int) -> void:
	var clamped_cap: int = maxi(capacity, 1)
	var clamped_cnt: int = clampi(available_count, 0, clamped_cap)
	var has_now: bool = clamped_cnt > 0
	var changed: bool = (
		fresh_well_stock_count != clamped_cnt
		or fresh_well_capacity != clamped_cap
		or fresh_well_has_stock != has_now
	)
	fresh_well_stock_count = clamped_cnt
	fresh_well_capacity = clamped_cap
	fresh_well_has_stock = has_now
	if changed:
		fresh_stock_changed.emit(fresh_well_stock_count, fresh_well_capacity)
		cask_slots_changed.emit(rod_in_cask, fresh_rod_in_cask)


func set_fresh_rod_in_cask(in_cask: bool) -> void:
	if fresh_rod_in_cask != in_cask:
		fresh_rod_in_cask = in_cask
		cask_slots_changed.emit(rod_in_cask, fresh_rod_in_cask)
		crane_pose_changed.emit(crane_world_x, crane_world_z, snout_seal, hoist_norm)
	_recompute_stage()


func set_fresh_rod_inserted(inserted: bool) -> void:
	if fresh_rod_inserted != inserted:
		fresh_rod_inserted = inserted
		if inserted:
			channel_status_map[active_channel_id] = "REFUELED"
			if fresh_rod_in_cask:
				fresh_rod_in_cask = false
				cask_slots_changed.emit(rod_in_cask, fresh_rod_in_cask)
		crane_pose_changed.emit(crane_world_x, crane_world_z, snout_seal, hoist_norm)
	_recompute_stage()


func set_rod_in_cask(in_cask: bool) -> void:
	if rod_in_cask != in_cask:
		rod_in_cask = in_cask
		rod_in_cask_changed.emit(rod_in_cask)
		cask_slots_changed.emit(rod_in_cask, fresh_rod_in_cask)
	_recompute_stage()


func set_rod_submerged(submerged: bool) -> void:
	if rod_submerged != submerged:
		rod_submerged = submerged
		if rod_submerged:
			channel_status_map[active_channel_id] = "REFUELED"
			rod_in_cask = false
			rod_in_cask_changed.emit(false)
			cask_slots_changed.emit(rod_in_cask, fresh_rod_in_cask)
			_recompute_stage()
			rod_submerged_completed.emit(active_channel_id)
			return
	_recompute_stage()


func set_radiation_pulse(level: float, world_pos: Vector3) -> void:
	var clamped: float = clampf(level, 0.0, 1.5)
	if not is_equal_approx(radiation_pulse_level, clamped) or radiation_pulse_pos.distance_to(world_pos) > 0.005:
		radiation_pulse_level = clamped
		radiation_pulse_pos = world_pos
		radiation_pulse_changed.emit(radiation_pulse_level, radiation_pulse_pos)


func emit_interlock_fault(reason: String) -> void:
	interlock_fault.emit(reason)


func set_stage(new_stage: Stage) -> void:
	_set_stage_internal(new_stage)


func _recompute_stage() -> void:
	if rod_submerged:
		if not plug_reinstalled:
			_set_stage_internal(Stage.CLOSEUP_REINSTALL_PLUG)
		elif not plug_relocked:
			_set_stage_internal(Stage.CLOSEUP_RELOCK_PLUG)
		elif not wrench_in_rack or wrench_slotted or wrench_equipped:
			_set_stage_internal(Stage.CLOSEUP_STOW_WRENCH)
		else:
			_set_stage_internal(Stage.REFUEL_CYCLE_COMPLETE)
		return

	if not is_channel_clear_for_crane():
		_set_stage_internal(Stage.PLUG_LOCKED)
		return

	if rod_in_cask and fresh_rod_inserted and snout_seal <= 0.05:
		_set_stage_internal(Stage.POOL_TRANSIT)
		return

	if snout_seal >= 0.95:
		if fresh_rod_inserted:
			_set_stage_internal(Stage.FRESH_INSERTED)
		elif rod_in_cask:
			_set_stage_internal(Stage.SPENT_EXTRACTED)
		elif pressure_equalized:
			_set_stage_internal(Stage.CORE_READY_EXTRACT)
		else:
			_set_stage_internal(Stage.CORE_SEALED_EQUALIZING)
		return

	if fresh_rod_in_cask:
		_set_stage_internal(Stage.FRESH_LOADED)
		return

	_set_stage_internal(Stage.FLOOR_READY)


func _set_stage_internal(new_stage: Stage) -> void:
	if stage == new_stage:
		return
	stage = new_stage
	stage_changed.emit(stage)


func get_stage_label_english() -> String:
	var ch: String = active_channel_id
	match stage:
		Stage.PLUG_LOCKED:
			if plug_carried:
				return "PLACE PLUG ON DOLLY"
			if plug_on_dolly and not dolly_clear_of_channel:
				return "ROLL DOLLY CLEAR OF CH %s" % ch
			if plug_unlocked and (wrench_slotted or not wrench_clear_of_channel):
				return "MOVE T-BAR WRENCH CLEAR"
			if plug_unlocked:
				return "ROLL DOLLY & LIFT CH %s PLUG" % ch
			if wrench_slotted:
				return "TURN WRENCH 90 DEG TO UNLOCK"
			if wrench_equipped:
				return "SLOT WRENCH INTO CH %s" % ch
			return "TAKE T-BAR WRENCH FROM RACK"
		Stage.FLOOR_READY:
			if grapple_extracting:
				return "LOADING FRESH U-235 INTO SLOT B..."
			if is_aligned_to_fresh_well():
				return "PRESS [1. LOAD FRESH]"
			return "DRIVE TO [F] FRESH WELL & LOAD FRESH"
		Stage.FRESH_LOADED:
			if is_aligned_to_core():
				return "PRESS [▼ CLAMP & SEAL] ON CH %s" % ch
			return "DRIVE TO [C] CH %s & CLAMP" % ch
		Stage.CORE_SEALED_EQUALIZING:
			return "EQUALIZING PRESSURE (0 -> 70 BAR)..."
		Stage.CORE_READY_EXTRACT:
			if grapple_extracting:
				return "EXTRACTING SPENT ROD INTO SLOT A..."
			return "PRESS [2. EXTRACT SPENT]"
		Stage.SPENT_EXTRACTED:
			if drum_indexing or grapple_extracting:
				return "INDEXING DRUM & INSERTING FRESH ROD..."
			return "PRESS [3. INSERT FRESH]"
		Stage.FRESH_INSERTED:
			if seal_pressure_bar > 1.0:
				return "VENTING CASK PRESSURE..."
			return "PRESS [▲ UNCLAMP & RAISE]"
		Stage.POOL_TRANSIT:
			if grapple_extracting:
				return "LOWERING SPENT ROD INTO POOL..."
			if is_aligned_to_pool():
				return "PRESS [4. DROP IN POOL]"
			return "DRIVE TO [P] POOL & DROP SPENT"
		Stage.CLOSEUP_REINSTALL_PLUG:
			if plug_carried:
				return "PLACE PLUG INTO CH %s SOCKET" % ch
			return "RE-INSTALL CH %s SHIELD PLUG" % ch
		Stage.CLOSEUP_RELOCK_PLUG:
			if wrench_slotted:
				return "TWIST WRENCH 90 -> 0 DEG TO LOCK"
			if wrench_equipped:
				return "SLOT WRENCH IN CH %s (90 -> 0)" % ch
			return "TAKE WRENCH TO LOCK CH %s" % ch
		Stage.CLOSEUP_STOW_WRENCH:
			if wrench_slotted:
				return "PULL WRENCH FROM CH %s" % ch
			return "RETURN T-BAR WRENCH UPRIGHT TO RACK"
		Stage.REFUEL_CYCLE_COMPLETE:
			return "REFUELING COMPLETE"
	return "STANDBY"


func get_stage_label_cyrillic() -> String:
	var ch: String = active_channel_id
	match stage:
		Stage.PLUG_LOCKED:
			return "ПОДГОТОВКА ТК %s" % ch
		Stage.FLOOR_READY:
			return "ЗАГРУЗКА СВЕЖЕЙ ТВС [F]"
		Stage.FRESH_LOADED:
			return "НАВЕДЕНИЕ РЗМ НА ТК %s" % ch
		Stage.CORE_SEALED_EQUALIZING:
			return "НАДДУВ КАМЕРЫ 0 -> 70 БАР"
		Stage.CORE_READY_EXTRACT:
			return "ИЗВЛЕЧЕНИЕ ОЯТ ИЗ ТК %s" % ch
		Stage.SPENT_EXTRACTED:
			return "ЗАГРУЗКА СВЕЖЕЙ ТВС В ТК %s" % ch
		Stage.FRESH_INSERTED:
			return "СБРОС ДАВЛЕНИЯ И РАССТЫКОВКА"
		Stage.POOL_TRANSIT:
			return "ПЕРЕГОН В БАССЕЙН ВЫДЕРЖКИ [P]"
		Stage.CLOSEUP_REINSTALL_PLUG:
			return "УСТАНОВКА ПРОБКИ ТК %s" % ch
		Stage.CLOSEUP_RELOCK_PLUG:
			return "ЗАПИРАНИЕ ПРОБКИ (90 -> 0)"
		Stage.CLOSEUP_STOW_WRENCH:
			return "ВОЗВРАТ КЛЮЧА В СТОЙКУ"
		Stage.REFUEL_CYCLE_COMPLETE:
			return "ПЕРЕГРУЗКА ЗАВЕРШЕНА"
	return "ДЕЖУРНЫЙ РЕЖИМ"
