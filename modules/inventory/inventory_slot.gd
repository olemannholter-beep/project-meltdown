class_name InventorySlot
extends RefCounted

## Runtime slot container holding an InventoryItemData reference and quantity.
## Clears item to null automatically whenever quantity reaches 0.

var item: InventoryItemData = null
var quantity: int = 0
var item_state: Dictionary = {}


func is_empty() -> bool:
	return item == null or quantity <= 0


func clear() -> void:
	item = null
	quantity = 0
	item_state = {}


func can_stack(candidate: InventoryItemData, candidate_state: Dictionary = {}) -> bool:
	if candidate == null or is_empty():
		return false
	if not item_state.is_empty() or not candidate_state.is_empty():
		return false
	if item.id != candidate.id:
		return false
	return quantity < item.max_stack_size


func add_to_stack(candidate: InventoryItemData, amount: int, p_state: Dictionary = {}) -> int:
	if candidate == null or amount <= 0:
		return amount
	var max_cap: int = maxi(candidate.max_stack_size, 1)
	if not p_state.is_empty():
		max_cap = 1
	if is_empty():
		var placed: int = mini(amount, max_cap)
		item = candidate
		quantity = placed
		item_state = p_state.duplicate(true)
		return amount - placed
	if not item_state.is_empty() or not p_state.is_empty() or item.id != candidate.id:
		return amount
	var space: int = maxi(0, max_cap - quantity)
	var added: int = mini(amount, space)
	quantity += added
	return amount - added


func remove_from_stack(amount: int) -> int:
	if is_empty() or amount <= 0:
		return 0
	var removed: int = mini(amount, quantity)
	quantity -= removed
	if quantity <= 0:
		clear()
	return removed
