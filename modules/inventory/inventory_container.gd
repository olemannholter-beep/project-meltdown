class_name InventoryContainer
extends Node

## Fixed-size slot inventory node supporting two-pass stacking, cross-container
## slot swaps/merges, and single-emission change signals.

signal inventory_changed()
signal item_added(item: InventoryItemData, quantity: int)
signal item_removed(item: InventoryItemData, quantity: int)

@export var capacity: int = 8
@export var allow_heavy: bool = false

var slots: Array[InventorySlot] = []


func _ready() -> void:
	if slots.is_empty():
		initialize_slots(capacity, allow_heavy)


func _exit_tree() -> void:
	clear_all()
	slots.clear()


func initialize_slots(slot_count: int, p_allow_heavy: bool = false) -> void:
	capacity = maxi(slot_count, 0)
	allow_heavy = p_allow_heavy
	slots.clear()
	for _i: int in range(capacity):
		slots.append(InventorySlot.new())


func get_slot(index: int) -> InventorySlot:
	if index < 0 or index >= slots.size():
		return null
	return slots[index]


func is_slot_empty(index: int) -> bool:
	var sl: InventorySlot = get_slot(index)
	return sl == null or sl.is_empty()


func can_accept_item(item: InventoryItemData) -> bool:
	if item == null:
		return false
	if item.is_heavy() and not allow_heavy:
		return false
	return true


func add_item(item: InventoryItemData, quantity: int = 1) -> int:
	if item == null or quantity <= 0 or not can_accept_item(item):
		return quantity

	var remaining: int = quantity
	# Pass 1: fill existing matching stacks first
	for sl: InventorySlot in slots:
		if sl.can_stack(item):
			remaining = sl.add_to_stack(item, remaining)
			if remaining <= 0:
				break

	# Pass 2: place remainder into empty slots
	if remaining > 0:
		for sl: InventorySlot in slots:
			if sl.is_empty():
				remaining = sl.add_to_stack(item, remaining)
				if remaining <= 0:
					break

	var added_total: int = quantity - remaining
	if added_total > 0:
		item_added.emit(item, added_total)
		inventory_changed.emit()
	return remaining


func add_item_prefer_slot(item: InventoryItemData, quantity: int, preferred_idx: int) -> int:
	if item == null or quantity <= 0 or not can_accept_item(item):
		return quantity
	var remaining: int = quantity
	var pref_slot: InventorySlot = get_slot(preferred_idx)
	if pref_slot != null and (pref_slot.is_empty() or pref_slot.can_stack(item)):
		remaining = pref_slot.add_to_stack(item, remaining)
	if remaining > 0:
		# Note: call passes directly so inventory_changed only fires once
		for sl: InventorySlot in slots:
			if sl.can_stack(item):
				remaining = sl.add_to_stack(item, remaining)
				if remaining <= 0:
					break
		if remaining > 0:
			for sl: InventorySlot in slots:
				if sl.is_empty():
					remaining = sl.add_to_stack(item, remaining)
					if remaining <= 0:
						break
	var added_total: int = quantity - remaining
	if added_total > 0:
		item_added.emit(item, added_total)
		inventory_changed.emit()
	return remaining


func add_item_with_state(
	item: InventoryItemData,
	quantity: int = 1,
	p_state: Dictionary = {},
	preferred_idx: int = -1
) -> int:
	if item == null or quantity <= 0 or not can_accept_item(item):
		return quantity
	if p_state.is_empty():
		if preferred_idx >= 0:
			return add_item_prefer_slot(item, quantity, preferred_idx)
		return add_item(item, quantity)

	var remaining: int = quantity
	var pref_slot: InventorySlot = get_slot(preferred_idx)
	if pref_slot != null and pref_slot.is_empty() and remaining > 0:
		var rem_one: int = pref_slot.add_to_stack(item, 1, p_state)
		if rem_one == 0:
			remaining -= 1
	for sl: InventorySlot in slots:
		if remaining <= 0:
			break
		if sl.is_empty():
			var rem_slot: int = sl.add_to_stack(item, 1, p_state)
			if rem_slot == 0:
				remaining -= 1
	var added_total: int = quantity - remaining
	if added_total > 0:
		item_added.emit(item, added_total)
		inventory_changed.emit()
	return remaining


func remove_item(item_id: String, quantity: int = 1) -> int:
	if item_id.is_empty() or quantity <= 0:
		return 0
	var to_remove: int = quantity
	var removed_total: int = 0
	var removed_ref: InventoryItemData = null

	for sl: InventorySlot in slots:
		if not sl.is_empty() and sl.item.id == item_id:
			if removed_ref == null:
				removed_ref = sl.item
			var taken: int = sl.remove_from_stack(to_remove)
			removed_total += taken
			to_remove -= taken
			if to_remove <= 0:
				break

	if removed_total > 0:
		item_removed.emit(removed_ref, removed_total)
		inventory_changed.emit()
	return removed_total


func remove_at(slot_idx: int, quantity: int = 1) -> int:
	var sl: InventorySlot = get_slot(slot_idx)
	if sl == null or sl.is_empty() or quantity <= 0:
		return 0
	var removed_ref: InventoryItemData = sl.item
	var taken: int = sl.remove_from_stack(quantity)
	if taken > 0:
		item_removed.emit(removed_ref, taken)
		inventory_changed.emit()
	return taken


func has_item(item_id: String, quantity: int = 1) -> bool:
	return get_item_count(item_id) >= quantity


func get_item_count(item_id: String) -> int:
	var total: int = 0
	for sl: InventorySlot in slots:
		if not sl.is_empty() and sl.item.id == item_id:
			total += sl.quantity
	return total


func find_first_slot_with_item(item_id: String) -> int:
	for i: int in range(slots.size()):
		var sl: InventorySlot = slots[i]
		if not sl.is_empty() and sl.item.id == item_id:
			return i
	return -1


func find_first_empty_slot() -> int:
	for i: int in range(slots.size()):
		if slots[i].is_empty():
			return i
	return -1


func swap_or_merge_slots(from_idx: int, target_container: InventoryContainer, to_idx: int) -> bool:
	if target_container == null:
		return false
	var src: InventorySlot = get_slot(from_idx)
	var dst: InventorySlot = target_container.get_slot(to_idx)
	if src == null or dst == null or src.is_empty():
		return false
	if src == dst:
		return false
	if not target_container.can_accept_item(src.item):
		return false
	if not dst.is_empty() and not can_accept_item(dst.item):
		return false

	# Merge if same item id and destination has room (stateful items never stack)
	if dst.can_stack(src.item, src.item_state):
		var before: int = src.quantity
		var leftover: int = dst.add_to_stack(src.item, src.quantity)
		if leftover <= 0:
			src.clear()
		else:
			src.quantity = leftover
		if src.quantity != before:
			inventory_changed.emit()
			if target_container != self:
				target_container.inventory_changed.emit()
			return true
		return false

	# Full swap (deep-copy item_state)
	var tmp_item: InventoryItemData = dst.item
	var tmp_qty: int = dst.quantity
	var tmp_state: Dictionary = dst.item_state.duplicate(true)
	dst.item = src.item
	dst.quantity = src.quantity
	dst.item_state = src.item_state.duplicate(true)
	src.item = tmp_item
	src.quantity = tmp_qty
	src.item_state = tmp_state
	if src.quantity <= 0:
		src.clear()
	if dst.quantity <= 0:
		dst.clear()

	inventory_changed.emit()
	if target_container != self:
		target_container.inventory_changed.emit()
	return true


func clear_all() -> void:
	var had_items: bool = false
	for sl: InventorySlot in slots:
		if not sl.is_empty():
			had_items = true
		sl.clear()
	if had_items:
		inventory_changed.emit()
