class_name FuseCarryController3D
extends Node3D

## Compatibility adapter bridging legacy fuse/switchgear/workshop calls and
## --qa-fuse-test assertions into the unified PlayerInventoryController3D.

var _player: TurbineHallPlayerController = null
var _switchgear: HVSwitchgear6kV3D = null
var _workshop: SparePartsWorkshop3D = null
var _inventory: PlayerInventoryController3D = null

var held_fuse_kind: String:
	get:
		return _inventory.get_held_fuse_kind_compat() if _inventory != null else ""

var held_fuse_blown: bool:
	get:
		return _inventory.is_held_fuse_blown_compat() if _inventory != null else false


func _exit_tree() -> void:
	_inventory = null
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


func bind_inventory(p_inv: PlayerInventoryController3D) -> void:
	_inventory = p_inv


func qa_try_throw_fuse_in_chute() -> String:
	if _inventory != null:
		return _inventory.interact_disposal_chute()
	return "no_fuse"


func qa_try_interact_workshop_slot(slot_idx: int) -> String:
	if _inventory != null:
		return _inventory.interact_workshop_slot(slot_idx)
	return "ignored"


func qa_try_interact_switchgear_fuse(circuit_id: String) -> String:
	if _inventory != null:
		return _inventory.interact_switchgear_fuse(circuit_id)
	return "ignored"


func qa_set_held_fuse(kind: String, blown: bool) -> void:
	if _inventory != null:
		_inventory.set_held_fuse_compat(kind, blown)


func get_held_fuse_summary() -> String:
	if _inventory == null:
		return "NONE"
	var k: String = _inventory.get_held_fuse_kind_compat()
	if k.is_empty():
		return "NONE"
	return "%s (%s)" % [
		"BIG K-500" if k == "big_k500" else "STD PK-6",
		"BLOWN" if _inventory.is_held_fuse_blown_compat() else "INTACT",
	]
