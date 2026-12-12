class_name InventorySlot
extends RefCounted

## Runtime slot container holding an InventoryItemData reference and quantity.
## Clears item to null automatically whenever quantity reaches 0.

var item: InventoryItemData = null
var quantity: int = 0


func is_empty() -> bool:
	return item == null or quantity <= 0


func clear() -> void:
	item = null
	quantity = 0


func can_stack(candidate: InventoryItemData) -> bool:
	if candidate == null or is_empty():
		return false
	if item.id != candidate.id:
		return false
	return quantity < item.max_stack_size


func add_to_stack(candidate: InventoryItemData, amount: int) -> int:
	if candidate == null or amount <= 0:
		return amount
	var max_cap: int = maxi(candidate.max_stack_size, 1)
	if is_empty():
		var placed: int = mini(amount, max_cap)
		item = candidate
		quantity = placed
		return amount - placed
	if item.id != candidate.id:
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
