class_name InventoryItemRegistry
extends RefCounted

## Resolves InventoryItemData .tres resources by stable item ID without retaining
## static RefCounted caches across teardown (prevents shutdown leaks).

const ITEM_PATHS: Dictionary = {
	"pk6_fuse_intact": "res://modules/inventory/items/pk6_fuse_intact.tres",
	"pk6_fuse_blown": "res://modules/inventory/items/pk6_fuse_blown.tres",
	"pk6_k500_intact": "res://modules/inventory/items/pk6_k500_intact.tres",
	"pk6_k500_blown": "res://modules/inventory/items/pk6_k500_blown.tres",
	"komrad_clearance_card": "res://modules/inventory/items/komrad_clearance_card.tres",
	"soviet_flashlight_kb1": "res://modules/inventory/items/soviet_flashlight_kb1.tres",
	"soviet_jerrycan_20l": "res://modules/inventory/items/soviet_jerrycan_20l.tres",
	"soviet_wrench_32mm": "res://modules/inventory/items/soviet_wrench_32mm.tres",
	"soviet_dosimeter_dp5": "res://modules/inventory/items/soviet_dosimeter_dp5.tres",
	"soviet_crowbar_lom": "res://modules/inventory/items/soviet_crowbar_lom.tres",
}


static func get_item(item_id: String) -> InventoryItemData:
	if not ITEM_PATHS.has(item_id):
		push_warning("InventoryItemRegistry.get_item: unknown item_id '%s'" % item_id)
		return null
	var p: String = str(ITEM_PATHS[item_id])
	if not ResourceLoader.exists(p):
		push_error("InventoryItemRegistry.get_item: missing .tres at '%s'" % p)
		return null
	return load(p) as InventoryItemData


static func get_all_ids() -> Array[String]:
	var out: Array[String] = []
	for k: Variant in ITEM_PATHS.keys():
		out.append(str(k))
	return out
