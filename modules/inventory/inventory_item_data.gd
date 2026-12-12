@tool
class_name InventoryItemData
extends Resource

## Typed Resource definition for every physical pickup, tool, fuse, fuel can,
## or document item in Sector 84.

enum CarryClass {
	SMALL,
	HEAVY_TWO_HANDED,
}

enum ItemCategory {
	FUSE,
	KEY_ITEM,
	TOOL,
	FUEL,
	CONSUMABLE,
	DOCUMENT,
}

enum ProxyShape {
	BOX,
	CYLINDER,
}

@export var id: String = ""
@export var display_name: String = ""
@export var cyrillic_tag: String = ""
@export_multiline var description: String = ""
@export var category: ItemCategory = ItemCategory.TOOL
@export var carry_class: CarryClass = CarryClass.SMALL
@export var max_stack_size: int = 1
@export var mass_kg: float = 0.6
@export var is_fragile: bool = false
@export var break_impact_speed_mps: float = 5.8
@export var break_into_item_id: String = ""
@export var world_glb_path: String = ""
@export var world_scale: Vector3 = Vector3.ONE
@export var viewmodel_pos: Vector3 = Vector3(0.24, -0.22, -0.50)
@export var viewmodel_rot_deg: Vector3 = Vector3(14.0, -18.0, 10.0)
@export var viewmodel_scale: Vector3 = Vector3(0.85, 0.85, 0.85)
@export var satchel_scale: Vector3 = Vector3(0.45, 0.45, 0.45)
@export var proxy_shape: ProxyShape = ProxyShape.BOX
@export var proxy_size: Vector3 = Vector3(0.16, 0.12, 0.24)
@export var impact_sound_group: StringName = &"metal"
@export var material_variant: StringName = &""
@export var fallback_color: Color = Color("#6b7868")


func is_heavy() -> bool:
	return carry_class == CarryClass.HEAVY_TWO_HANDED
