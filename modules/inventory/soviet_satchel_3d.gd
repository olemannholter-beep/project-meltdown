class_name SovietSatchel3D
extends Node3D

## 100% Diegetic 3D Soviet Technician Field Satchel ("ЗИП-84").
## Mounted under the player's Camera3D and toggled with [I].
## Supports Layer-7 pointer hover inspection, LMB 3D slot drag-and-drop / merge,
## double-click quick-belt transfer, RMB quick-drop, Drop Tray tossing, and
## flush stamped metal count/nameplate labels (zero 2D Control overlays).

const PATH_SATCHEL_GLB: String = "res://assets/models/inventory/soviet_field_satchel_3d.glb"
const PATH_FONT_KREMLIN: String = "res://assets/fonts/kremlin.ttf"
const PATH_FONT_COURIER: String = "res://assets/fonts/CourierPrime-Bold.ttf"

const POSE_CLOSED_POS: Vector3 = Vector3(0.0, -0.58, -0.52)
const POSE_CLOSED_ROT_DEG: Vector3 = Vector3(-38.0, 0.0, 0.0)
const POSE_OPEN_POS: Vector3 = Vector3(0.0, -0.015, -0.49)
const POSE_OPEN_ROT_DEG: Vector3 = Vector3(-6.0, 0.0, 0.0)

const COL_XS: Array[float] = [-0.174, -0.058, 0.058, 0.174]
const BELT_Y: float = 0.115
const SATCHEL_ROW_YS: Array[float] = [0.008, -0.095]
const GP_GRID_ROWS: Array = [
	["belt_0", "belt_1", "belt_2", "belt_3"],
	["satchel_0", "satchel_1", "satchel_2", "satchel_3"],
	["satchel_4", "satchel_5", "satchel_6", "satchel_7"],
	["drop_tray", "drop_tray", "drop_tray", "drop_tray"],
]
const GP_NAV_REPEAT_SEC: float = 0.18

var _inv: PlayerInventoryController3D = null
var _camera: Camera3D = null

var _satchel_mesh_inst: Node3D = null
var _glb_meshes: Array[MeshInstance3D] = []
var _owned_mats: Array[Material] = []
var _penlight: SpotLight3D = null

var _slot_triggers: Array[StaticBody3D] = []
var _slot_centers: Dictionary = {}       # "belt_0".."drop_tray" -> Vector3 local
var _belt_visuals: Array[Dictionary] = [{}, {}, {}, {}]
var _satchel_visuals: Array[Dictionary] = [{}, {}, {}, {}, {}, {}, {}, {}]
var _slot_item_anchors: Dictionary = {}  # key -> Node3D
var _count_tags: Dictionary = {}         # key -> Node3D
var _count_labels: Dictionary = {}       # key -> Label3D

var _hover_rim: Node3D = null
var _active_belt_marker: MeshInstance3D = null
var _nameplate_title: Label3D = null
var _nameplate_desc: Label3D = null
var _drop_tray_lbl: Label3D = null

var _tween_open: Tween = null
var _is_open: bool = false
var _qa_preview: bool = false

var _hovered_key: String = ""
var _drag_active: bool = false
var _drag_src_container: InventoryContainer = null
var _drag_src_idx: int = -1
var _drag_src_key: String = ""
var _drag_ghost_pivot: Node3D = null
var _drag_ghost_dict: Dictionary = {}
var _last_click_ms: int = 0
var _last_click_key: String = ""
var _gp_row: int = 0
var _gp_col: int = 0
var _gp_nav_cooldown: float = 0.0


func _ready() -> void:
	visible = false
	position = POSE_CLOSED_POS
	rotation_degrees = POSE_CLOSED_ROT_DEG


func _exit_tree() -> void:
	if _tween_open != null and _tween_open.is_valid():
		_tween_open.kill()
	_tween_open = null
	_clear_all_slot_visuals()
	_clear_drag_ghost()
	for gm: MeshInstance3D in _glb_meshes:
		if is_instance_valid(gm) and gm.mesh != null:
			for si: int in range(gm.mesh.get_surface_count()):
				gm.set_surface_override_material(si, null)
	_glb_meshes.clear()
	_owned_mats.clear()
	_slot_triggers.clear()
	_slot_centers.clear()
	_slot_item_anchors.clear()
	_count_tags.clear()
	_count_labels.clear()
	_disconnect_inv_signals()
	_inv = null
	_camera = null
	_satchel_mesh_inst = null
	_penlight = null
	_hover_rim = null
	_active_belt_marker = null
	_nameplate_title = null
	_nameplate_desc = null
	_drop_tray_lbl = null


func setup(p_inv: PlayerInventoryController3D, p_cam: Camera3D) -> void:
	_inv = p_inv
	_camera = p_cam
	_build_satchel_assembly()
	if _inv != null:
		if _inv.belt_container != null and not _inv.belt_container.inventory_changed.is_connected(_on_inventory_changed):
			_inv.belt_container.inventory_changed.connect(_on_inventory_changed)
		if _inv.satchel_container != null and not _inv.satchel_container.inventory_changed.is_connected(_on_inventory_changed):
			_inv.satchel_container.inventory_changed.connect(_on_inventory_changed)
	refresh_all_slots()


func _disconnect_inv_signals() -> void:
	if _inv == null:
		return
	if _inv.belt_container != null and _inv.belt_container.inventory_changed.is_connected(_on_inventory_changed):
		_inv.belt_container.inventory_changed.disconnect(_on_inventory_changed)
	if _inv.satchel_container != null and _inv.satchel_container.inventory_changed.is_connected(_on_inventory_changed):
		_inv.satchel_container.inventory_changed.disconnect(_on_inventory_changed)


func _build_satchel_assembly() -> void:
	var kfont: Font = load(PATH_FONT_KREMLIN) as Font if ResourceLoader.exists(PATH_FONT_KREMLIN) else null
	var cfont: Font = load(PATH_FONT_COURIER) as Font if ResourceLoader.exists(PATH_FONT_COURIER) else null

	# 1. Forged 113-part Blender 5.3 Soviet Satchel GLB
	if ResourceLoader.exists(PATH_SATCHEL_GLB):
		var ps: PackedScene = load(PATH_SATCHEL_GLB) as PackedScene
		if ps != null:
			_satchel_mesh_inst = ps.instantiate() as Node3D
			if _satchel_mesh_inst != null:
				_satchel_mesh_inst.name = "SovietFieldSatchelGLB"
				add_child(_satchel_mesh_inst)
				_apply_satchel_materials(_satchel_mesh_inst)

	# 2. Warm Clip-On Operator Penlight SpotLight3D (no shadow pass; chiaroscuro inside pockets)
	_penlight = SpotLight3D.new()
	_penlight.name = "SatchelPenlightSpot"
	_penlight.position = Vector3(-0.22, 0.16, 0.30)
	_penlight.look_at_from_position(Vector3(-0.22, 0.16, 0.30), Vector3(0.02, -0.02, 0.0), Vector3.UP)
	_penlight.light_color = Color("#ffdca8")
	_penlight.light_energy = 0.72
	_penlight.spot_range = 1.65
	_penlight.spot_angle = 68.0
	_penlight.spot_attenuation = 1.1
	_penlight.light_specular = 0.22
	_penlight.shadow_enabled = false
	_penlight.visible = false
	add_child(_penlight)

	# 3. 4 Quick-Belt Loop Labels ("1".."4") & Active Indicator Bar
	for bi: int in range(4):
		var cx: float = COL_XS[bi]
		var key: String = "belt_%d" % bi
		var cpos: Vector3 = Vector3(cx, BELT_Y, 0.015)
		_slot_centers[key] = cpos
		_create_slot_mount(key, cpos, Vector3(0.098, 0.088, 0.042), true)

		var num_lbl: Label3D = Label3D.new()
		num_lbl.name = "BeltNumLabel_%d" % bi
		num_lbl.text = str(bi + 1)
		num_lbl.font = kfont if kfont != null else cfont
		num_lbl.font_size = 18
		num_lbl.pixel_size = 0.00065
		num_lbl.modulate = Color("#141414")
		num_lbl.shaded = true
		num_lbl.no_depth_test = false
		num_lbl.position = Vector3(cx - 0.036, 0.150, 0.013)
		add_child(num_lbl)

	var mat_active_bar: StandardMaterial3D = _make_emissive_mat("SatchelActiveBeltBar", Color("#ffb000"), Color("#ffb000"), 0.75)
	var bar_mesh: BoxMesh = BoxMesh.new()
	bar_mesh.size = Vector3(0.072, 0.005, 0.006)
	_active_belt_marker = MeshInstance3D.new()
	_active_belt_marker.name = "ActiveBeltIndicatorBar"
	_active_belt_marker.mesh = bar_mesh
	_active_belt_marker.material_override = mat_active_bar
	_active_belt_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_active_belt_marker.position = Vector3(COL_XS[0], BELT_Y + 0.048, 0.022)
	add_child(_active_belt_marker)

	# 4. 8 Satchel Compartments (4x2)
	for ri: int in range(2):
		for ci: int in range(4):
			var si: int = ri * 4 + ci
			var key: String = "satchel_%d" % si
			var cpos: Vector3 = Vector3(COL_XS[ci], SATCHEL_ROW_YS[ri], 0.012)
			_slot_centers[key] = cpos
			_create_slot_mount(key, cpos, Vector3(0.098, 0.086, 0.042), false)

	# 5. Drop Tray Trigger & Flush Plate Label ("DROP [Q]")
	var drop_pos: Vector3 = Vector3(0.182, -0.174, 0.014)
	_slot_centers["drop_tray"] = drop_pos
	_create_drop_tray_trigger(drop_pos)

	_drop_tray_lbl = Label3D.new()
	_drop_tray_lbl.name = "DropTrayLabel"
	_drop_tray_lbl.text = "DROP Q"
	_drop_tray_lbl.font = kfont if kfont != null else cfont
	_drop_tray_lbl.font_size = 18
	_drop_tray_lbl.pixel_size = 0.00072
	_drop_tray_lbl.modulate = Color("#ff4a36")
	_drop_tray_lbl.shaded = true
	_drop_tray_lbl.position = Vector3(0.182, -0.174, 0.017)
	add_child(_drop_tray_lbl)

	# 6. Riveted Metal Inspection Nameplate Labels (bounded cleanly on enamel face)
	_nameplate_title = Label3D.new()
	_nameplate_title.name = "SatchelNameplateTitle"
	_nameplate_title.text = "ZIP-84  -  TECHNICIAN SATCHEL"
	_nameplate_title.font = kfont if kfont != null else cfont
	_nameplate_title.font_size = 16
	_nameplate_title.pixel_size = 0.00068
	_nameplate_title.modulate = Color("#ffb000")
	_nameplate_title.shaded = true
	_nameplate_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_nameplate_title.position = Vector3(-0.218, -0.165, 0.018)
	add_child(_nameplate_title)

	_nameplate_desc = Label3D.new()
	_nameplate_desc.name = "SatchelNameplateDesc"
	_nameplate_desc.text = "DRAG TO MOVE/STACK  |  DBL-CLICK BELT  |  RMB DROP"
	_nameplate_desc.font = null
	_nameplate_desc.font_size = 14
	_nameplate_desc.pixel_size = 0.00054
	_nameplate_desc.modulate = Color("#e6dec3")
	_nameplate_desc.shaded = true
	_nameplate_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_nameplate_desc.position = Vector3(-0.218, -0.183, 0.018)
	add_child(_nameplate_desc)

	# 7. Brass Hover Rim Frame + Drag Ghost Pivot
	_build_hover_rim()
	_drag_ghost_pivot = Node3D.new()
	_drag_ghost_pivot.name = "SatchelDragGhostPivot"
	_drag_ghost_pivot.visible = false
	add_child(_drag_ghost_pivot)

	_sync_trigger_colliders(false)


func _build_hover_rim() -> void:
	_hover_rim = Node3D.new()
	_hover_rim.name = "SatchelHoverRim"
	_hover_rim.visible = false
	add_child(_hover_rim)

	var mat_rim: StandardMaterial3D = _make_emissive_mat("SatchelHoverRimMat", Color("#ffb000"), Color("#ffb000"), 0.85)
	var bars: Array[Array] = [
		[Vector3(0.100, 0.004, 0.004), Vector3(0.0, 0.044, 0.0)],
		[Vector3(0.100, 0.004, 0.004), Vector3(0.0, -0.044, 0.0)],
		[Vector3(0.004, 0.088, 0.004), Vector3(-0.048, 0.0, 0.0)],
		[Vector3(0.004, 0.088, 0.004), Vector3(0.048, 0.0, 0.0)],
	]
	for i: int in range(bars.size()):
		var bm: BoxMesh = BoxMesh.new()
		bm.size = bars[i][0] as Vector3
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "RimBar_%d" % i
		mi.mesh = bm
		mi.material_override = mat_rim
		mi.position = bars[i][1] as Vector3
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_hover_rim.add_child(mi)


func _create_slot_mount(key: String, center_pos: Vector3, box_sz: Vector3, is_belt: bool) -> void:
	var idx: int = int(key.split("_")[1])
	var sb: StaticBody3D = StaticBody3D.new()
	sb.name = "SatchelSlotTrigger_%s" % key
	sb.collision_layer = 1 << 6  # Layer 7 "SatchelSlots"
	sb.collision_mask = 0
	sb.position = center_pos
	sb.set_meta("satchel_slot_key", key)
	sb.set_meta("satchel_is_belt", is_belt)
	sb.set_meta("satchel_slot_idx", idx)
	add_child(sb)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = box_sz
	cs.shape = bs
	cs.disabled = true
	sb.add_child(cs)
	_slot_triggers.append(sb)

	var anchor: Node3D = Node3D.new()
	anchor.name = "SlotAnchor_%s" % key
	anchor.position = center_pos + Vector3(0.0, 0.0, 0.012)
	add_child(anchor)
	_slot_item_anchors[key] = anchor

	# Stamped Brass Stack Count Tag tucked bottom-right of compartment
	var tag_root: Node3D = Node3D.new()
	tag_root.name = "CountTag_%s" % key
	tag_root.position = center_pos + Vector3(0.032, -0.026, 0.024)
	tag_root.visible = false
	add_child(tag_root)

	var plate_m: BoxMesh = BoxMesh.new()
	plate_m.size = Vector3(0.026, 0.015, 0.004)
	var plate_mi: MeshInstance3D = MeshInstance3D.new()
	plate_mi.mesh = plate_m
	plate_mi.material_override = _make_std_mat("CountBrass_%s" % key, Color("#3d2d12"), 0.25, 0.68)
	plate_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tag_root.add_child(plate_mi)

	var clbl: Label3D = Label3D.new()
	clbl.text = "x2"
	clbl.font = null
	clbl.font_size = 20
	clbl.pixel_size = 0.00056
	clbl.modulate = Color("#ffd478")
	clbl.outline_size = 4
	clbl.outline_modulate = Color("#141414")
	clbl.shaded = true
	clbl.position = Vector3(0.0, 0.0, 0.003)
	tag_root.add_child(clbl)

	_count_tags[key] = tag_root
	_count_labels[key] = clbl


func _create_drop_tray_trigger(center_pos: Vector3) -> void:
	var sb: StaticBody3D = StaticBody3D.new()
	sb.name = "SatchelDropTrayTrigger"
	sb.collision_layer = 1 << 6
	sb.collision_mask = 0
	sb.position = center_pos
	sb.set_meta("satchel_slot_key", "drop_tray")
	add_child(sb)

	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(0.118, 0.052, 0.036)
	cs.shape = bs
	cs.disabled = true
	sb.add_child(cs)
	_slot_triggers.append(sb)


func _apply_satchel_materials(node: Node) -> void:
	var mat_canvas: StandardMaterial3D = _make_std_mat("SatchelCanvas", Color("#3b402c"), 0.02, 0.86)
	var mat_canvas_dark: StandardMaterial3D = _make_std_mat("SatchelCanvasDark", Color("#262a1d"), 0.02, 0.90)
	var mat_leather: StandardMaterial3D = _make_std_mat("SatchelLeather", Color("#3b2318"), 0.04, 0.54)
	var mat_brass: StandardMaterial3D = _make_std_mat("SatchelBrass", Color("#b88e3a"), 0.72, 0.44)
	var mat_steel: StandardMaterial3D = _make_std_mat("SatchelSteel", Color("#6a7076"), 0.82, 0.36)
	var mat_plaque: StandardMaterial3D = _make_std_mat("SatchelPlaque", Color("#141715"), 0.22, 0.68)
	var mat_lens: StandardMaterial3D = _make_emissive_mat("SatchelPenlightLens", Color("#fff0cc"), Color("#ffdca8"), 1.2)

	var slot_map: Dictionary = {
		"satchel_canvas": mat_canvas,
		"satchel_canvas_dark": mat_canvas_dark,
		"satchel_leather": mat_leather,
		"satchel_brass": mat_brass,
		"satchel_steel": mat_steel,
		"satchel_plaque": mat_plaque,
		"item_lens": mat_lens,
	}
	_apply_slot_rec(node, slot_map)


func _apply_slot_rec(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_glb_meshes.append(mi)
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				var sname: String = sm.resource_name.to_lower() if sm != null else mi.name.to_lower()
				for k: Variant in slot_map.keys():
					if sname == str(k).to_lower() or sname.contains(str(k).to_lower()):
						mi.set_surface_override_material(si, slot_map[k] as Material)
						break
	for ch: Node in node.get_children():
		_apply_slot_rec(ch, slot_map)


func _make_std_mat(n: String, col: Color, metal: float, rough: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = n
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
	_owned_mats.append(m)
	return m


func _make_emissive_mat(n: String, alb: Color, em: Color, en: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = n
	m.albedo_color = alb
	m.emission_enabled = true
	m.emission = em
	m.emission_energy_multiplier = en
	_owned_mats.append(m)
	return m


func _sync_trigger_colliders(enabled_on: bool) -> void:
	for sb: StaticBody3D in _slot_triggers:
		if is_instance_valid(sb) and sb.get_child_count() > 0:
			var cs: CollisionShape3D = sb.get_child(0) as CollisionShape3D
			if cs != null:
				cs.disabled = not enabled_on


func is_open() -> bool:
	return _is_open


func set_open(open_on: bool, immediate: bool = false) -> void:
	_is_open = open_on
	_drag_active = false
	_clear_drag_ghost()
	_sync_trigger_colliders(open_on)
	if _penlight != null:
		_penlight.visible = open_on

	if _tween_open != null and _tween_open.is_valid():
		_tween_open.kill()
	_tween_open = null

	if open_on:
		refresh_all_slots()
		_set_hover_key("")
		visible = true
		if immediate:
			position = POSE_OPEN_POS
			rotation_degrees = POSE_OPEN_ROT_DEG
		else:
			position = POSE_CLOSED_POS
			rotation_degrees = POSE_CLOSED_ROT_DEG
			_tween_open = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_tween_open.tween_property(self, "position", POSE_OPEN_POS, 0.22)
			_tween_open.tween_property(self, "rotation_degrees", POSE_OPEN_ROT_DEG, 0.22)
	else:
		_set_hover_key("")
		if immediate:
			position = POSE_CLOSED_POS
			rotation_degrees = POSE_CLOSED_ROT_DEG
			visible = false
		else:
			_tween_open = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			_tween_open.tween_property(self, "position", POSE_CLOSED_POS, 0.16)
			_tween_open.tween_property(self, "rotation_degrees", POSE_CLOSED_ROT_DEG, 0.16)
			_tween_open.chain().tween_callback(func() -> void:
				if not _is_open:
					visible = false
			)


func qa_set_satchel_preview(open_on: bool, hover_key: String = "") -> void:
	_qa_preview = open_on
	set_open(open_on, true)
	if open_on and not hover_key.is_empty():
		_set_hover_key(hover_key)


func qa_get_active_trigger_count() -> int:
	var cnt: int = 0
	for sb: StaticBody3D in _slot_triggers:
		if is_instance_valid(sb) and sb.get_child_count() > 0:
			var cs: CollisionShape3D = sb.get_child(0) as CollisionShape3D
			if cs != null and not cs.disabled:
				cnt += 1
	return cnt


func _on_inventory_changed() -> void:
	if _is_open or visible:
		refresh_all_slots()


func refresh_all_slots() -> void:
	if _inv == null:
		return
	if _active_belt_marker != null:
		var act_i: int = clampi(_inv.active_belt_slot, 0, 3)
		_active_belt_marker.position = Vector3(COL_XS[act_i], BELT_Y + 0.048, 0.022)

	for bi: int in range(4):
		var sl: InventorySlot = _inv.belt_container.get_slot(bi) if _inv.belt_container != null else null
		_refresh_single_slot("belt_%d" % bi, _belt_visuals, bi, sl)

	for si: int in range(8):
		var sl_s: InventorySlot = _inv.satchel_container.get_slot(si) if _inv.satchel_container != null else null
		_refresh_single_slot("satchel_%d" % si, _satchel_visuals, si, sl_s)


func _refresh_single_slot(key: String, vis_arr: Array[Dictionary], idx: int, sl: InventorySlot) -> void:
	InventoryItemVisuals.cleanup_visual_dict(vis_arr[idx])
	vis_arr[idx] = {}

	var tag_node: Node3D = _count_tags.get(key) as Node3D
	var lbl_node: Label3D = _count_labels.get(key) as Label3D
	var anchor: Node3D = _slot_item_anchors.get(key) as Node3D

	if sl == null or sl.is_empty() or anchor == null:
		if tag_node != null:
			tag_node.visible = false
		return

	var built: Dictionary = InventoryItemVisuals.build_item_visual(sl.item, true)
	var vroot: Node3D = built.get("root") as Node3D
	if vroot != null:
		vroot.scale = sl.item.satchel_scale
		vroot.rotation_degrees = _satchel_item_rot_deg(sl.item.id)
		anchor.add_child(vroot)
	vis_arr[idx] = built

	if tag_node != null and lbl_node != null:
		if sl.quantity > 1:
			lbl_node.text = "x%d" % sl.quantity
			tag_node.visible = true
		else:
			tag_node.visible = false


func _satchel_item_rot_deg(item_id: String) -> Vector3:
	match item_id:
		"komrad_clearance_card":
			return Vector3(78.0, 0.0, -8.0)
		"soviet_wrench_32mm":
			return Vector3(0.0, 90.0, 42.0)
		"soviet_crowbar_lom":
			return Vector3(0.0, 90.0, 42.0)
		"soviet_flashlight_kb1":
			return Vector3(10.0, 152.0, 6.0)
		"soviet_dosimeter_dp5":
			return Vector3(28.0, -20.0, 6.0)
		_:
			return Vector3(10.0, -18.0, 26.0)


func _clear_all_slot_visuals() -> void:
	for i: int in range(_belt_visuals.size()):
		InventoryItemVisuals.cleanup_visual_dict(_belt_visuals[i])
		_belt_visuals[i] = {}
	for i: int in range(_satchel_visuals.size()):
		InventoryItemVisuals.cleanup_visual_dict(_satchel_visuals[i])
		_satchel_visuals[i] = {}


func _clear_drag_ghost() -> void:
	InventoryItemVisuals.cleanup_visual_dict(_drag_ghost_dict)
	_drag_ghost_dict.clear()
	if is_instance_valid(_drag_ghost_pivot):
		_drag_ghost_pivot.visible = false
	_drag_src_container = null
	_drag_src_idx = -1
	_drag_src_key = ""


func _set_hover_key(key: String) -> void:
	_hovered_key = key
	if _hover_rim != null:
		if key.is_empty() or not _slot_centers.has(key):
			_hover_rim.visible = false
		else:
			var cpos: Vector3 = _slot_centers[key] as Vector3
			_hover_rim.position = Vector3(cpos.x, cpos.y, 0.025)
			_hover_rim.scale = Vector3(1.18, 0.58, 1.0) if key == "drop_tray" else Vector3.ONE
			_hover_rim.visible = true

	_update_nameplate_for_key(key)


func _update_nameplate_for_key(key: String) -> void:
	if _nameplate_title == null or _nameplate_desc == null:
		return
	if key == "drop_tray":
		_nameplate_title.text = "DROP TRAY  -  SBROS"
		_nameplate_desc.text = "RELEASE AN ITEM HERE TO DROP INTO WORLD"
		return

	var sl: InventorySlot = _slot_for_key(key)
	if sl != null and not sl.is_empty():
		var item: InventoryItemData = sl.item
		var qty_str: String = " x%d" % sl.quantity if sl.quantity > 1 else ""
		var title_txt: String = "%s%s  -  %s" % [item.display_name.to_upper(), qty_str, item.cyrillic_tag]
		_nameplate_title.text = title_txt.substr(0, 36)
		_nameplate_desc.text = "%.1f KG  |  %s" % [item.mass_kg * float(sl.quantity), item.description.substr(0, 48)]
		return

	_nameplate_title.text = "ZIP-84  -  TECHNICIAN SATCHEL"
	if InputRouter.is_gamepad_mode():
		_nameplate_desc.text = "[A] PICK/PLACE  |  [X] QUICK BELT  |  [Y] DROP  |  [B] CLOSE"
	else:
		_nameplate_desc.text = "DRAG TO MOVE/STACK  |  DBL-CLICK BELT  |  RMB DROP"


func _slot_for_key(key: String) -> InventorySlot:
	if _inv == null or key.is_empty() or key == "drop_tray":
		return null
	if key.begins_with("belt_") and _inv.belt_container != null:
		return _inv.belt_container.get_slot(int(key.split("_")[1]))
	if key.begins_with("satchel_") and _inv.satchel_container != null:
		return _inv.satchel_container.get_slot(int(key.split("_")[1]))
	return null


func _container_and_idx_for_key(key: String) -> Array:
	if _inv == null or key.is_empty() or key == "drop_tray":
		return [null, -1]
	if key.begins_with("belt_"):
		return [_inv.belt_container, int(key.split("_")[1])]
	if key.begins_with("satchel_"):
		return [_inv.satchel_container, int(key.split("_")[1])]
	return [null, -1]


func _raycast_satchel_slot(screen_pos: Vector2) -> String:
	if _camera == null or not _is_open:
		return ""
	var world: World3D = get_world_3d()
	if world == null:
		return ""
	var ray_from: Vector3 = _camera.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + _camera.project_ray_normal(screen_pos) * 1.8
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, 1 << 6)
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return ""
	var col: Object = hit.get("collider")
	if col is Node and (col as Node).has_meta("satchel_slot_key"):
		return str((col as Node).get_meta("satchel_slot_key"))
	return ""


func _update_drag_ghost_pos(screen_pos: Vector2) -> void:
	if not _drag_active or _drag_ghost_pivot == null or _camera == null:
		return
	var plane_origin: Vector3 = global_transform * Vector3(0.0, 0.0, 0.055)
	var plane_normal: Vector3 = global_transform.basis.z.normalized()
	var drag_plane: Plane = Plane(plane_normal, plane_origin)
	var ray_from: Vector3 = _camera.project_ray_origin(screen_pos)
	var ray_dir: Vector3 = _camera.project_ray_normal(screen_pos)
	var hit_pt: Variant = drag_plane.intersects_ray(ray_from, ray_dir)
	if hit_pt is Vector3:
		var local_pt: Vector3 = global_transform.affine_inverse() * (hit_pt as Vector3)
		local_pt.x = clampf(local_pt.x, -0.26, 0.26)
		local_pt.y = clampf(local_pt.y, -0.21, 0.19)
		local_pt.z = 0.055
		_drag_ghost_pivot.position = local_pt


func focus_default_slot(belt_idx: int) -> void:
	_gp_row = 0
	_gp_col = clampi(belt_idx, 0, 3)
	_gp_nav_cooldown = 0.0
	_set_hover_key(_get_gp_focused_key())


func _get_gp_focused_key() -> String:
	var row_arr: Array = GP_GRID_ROWS[clampi(_gp_row, 0, GP_GRID_ROWS.size() - 1)] as Array
	return str(row_arr[clampi(_gp_col, 0, row_arr.size() - 1)])


func _move_gp_focus(d_row: int, d_col: int) -> void:
	_gp_row = clampi(_gp_row + d_row, 0, GP_GRID_ROWS.size() - 1)
	if _gp_row < 3:
		_gp_col = clampi(_gp_col + d_col, 0, 3)
	var fkey: String = _get_gp_focused_key()
	_set_hover_key(fkey)
	_update_gp_ghost_position()


func _update_gp_ghost_position() -> void:
	if not _drag_active or _drag_ghost_pivot == null:
		return
	var fkey: String = _get_gp_focused_key()
	if _slot_centers.has(fkey):
		var cpos: Vector3 = _slot_centers[fkey] as Vector3
		_drag_ghost_pivot.position = Vector3(cpos.x, cpos.y, 0.055)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode or not _is_open or _qa_preview:
		return
	if not InputRouter.is_gamepad_mode():
		return
	_gp_nav_cooldown = maxf(0.0, _gp_nav_cooldown - delta)
	var pads: Array[int] = Input.get_connected_joypads()
	if pads.is_empty():
		return
	var pad_id: int = InputRouter.get_active_joypad_id()
	var lx: float = Input.get_joy_axis(pad_id, JOY_AXIS_LEFT_X)
	var ly: float = Input.get_joy_axis(pad_id, JOY_AXIS_LEFT_Y)
	if absf(lx) < 0.30 and absf(ly) < 0.30:
		_gp_nav_cooldown = 0.0
		return
	if _gp_nav_cooldown <= 0.0:
		if absf(lx) >= absf(ly) and absf(lx) >= 0.55:
			_move_gp_focus(0, 1 if lx > 0.0 else -1)
			_gp_nav_cooldown = GP_NAV_REPEAT_SEC
		elif absf(ly) > absf(lx) and absf(ly) >= 0.55:
			_move_gp_focus(1 if ly > 0.0 else -1, 0)
			_gp_nav_cooldown = GP_NAV_REPEAT_SEC


func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode or not _is_open or _qa_preview:
		return

	if event.is_action_pressed("satchel_up"):
		_move_gp_focus(-1, 0)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("satchel_down"):
		_move_gp_focus(1, 0)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("satchel_left"):
		_move_gp_focus(0, -1)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("satchel_right"):
		_move_gp_focus(0, 1)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("satchel_select"):
		var fkey: String = _get_gp_focused_key()
		if _drag_active:
			_finish_drag_at(fkey)
			InputRouter.rumble(0.16, 0.0, 0.04)
		elif fkey != "drop_tray":
			var pair_s: Array = _container_and_idx_for_key(fkey)
			var c_src: InventoryContainer = pair_s[0] as InventoryContainer
			var i_src: int = int(pair_s[1])
			var sl_src: InventorySlot = c_src.get_slot(i_src) if c_src != null else null
			if sl_src != null and not sl_src.is_empty():
				_drag_active = true
				_clear_drag_ghost()
				_drag_src_container = c_src
				_drag_src_idx = i_src
				_drag_src_key = fkey
				_drag_ghost_dict = InventoryItemVisuals.build_item_visual(sl_src.item, true)
				var gr: Node3D = _drag_ghost_dict.get("root") as Node3D
				if gr != null:
					gr.scale = sl_src.item.satchel_scale * 1.15
					_drag_ghost_pivot.add_child(gr)
				_drag_ghost_pivot.visible = true
				_update_gp_ghost_position()
				InputRouter.rumble(0.14, 0.0, 0.04)
			elif fkey.begins_with("belt_") and _inv != null:
				_inv.select_belt_slot(i_src)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("satchel_quick_move"):
		if not _drag_active and _inv != null:
			var qkey: String = _get_gp_focused_key()
			if qkey.begins_with("satchel_") and _inv.satchel_container != null and _inv.belt_container != null:
				var s_idx: int = int(qkey.split("_")[1])
				var free_b: int = _inv.belt_container.find_first_empty_slot()
				var dst_b: int = free_b if free_b >= 0 else _inv.active_belt_slot
				_inv.satchel_container.swap_or_merge_slots(s_idx, _inv.belt_container, dst_b)
				refresh_all_slots()
				_set_hover_key(qkey)
			elif qkey.begins_with("belt_") and _inv.satchel_container != null and _inv.belt_container != null:
				var b_idx: int = int(qkey.split("_")[1])
				var free_s: int = _inv.satchel_container.find_first_empty_slot()
				if free_s >= 0:
					_inv.belt_container.swap_or_merge_slots(b_idx, _inv.satchel_container, free_s)
					refresh_all_slots()
					_set_hover_key(qkey)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("satchel_drop"):
		if _drag_active and _inv != null:
			var d_c: InventoryContainer = _drag_src_container
			var d_i: int = _drag_src_idx
			_drag_active = false
			_clear_drag_ghost()
			if d_c != null and d_i >= 0:
				_inv.drop_slot_item(d_c, d_i)
				refresh_all_slots()
				_set_hover_key(_get_gp_focused_key())
		else:
			var dkey: String = _get_gp_focused_key()
			if not dkey.is_empty() and dkey != "drop_tray" and _inv != null:
				var pair_d: Array = _container_and_idx_for_key(dkey)
				if pair_d[0] != null:
					_inv.drop_slot_item(pair_d[0] as InventoryContainer, int(pair_d[1]))
					refresh_all_slots()
					_set_hover_key(dkey)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("satchel_cancel"):
		if _drag_active:
			_drag_active = false
			_clear_drag_ghost()
		elif _inv != null:
			_inv.set_satchel_open(false)
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var hk: String = _raycast_satchel_slot(mm.position)
		if hk != _hovered_key:
			_set_hover_key(hk)
		if _drag_active:
			_update_drag_ghost_pos(mm.position)
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		var hit_key: String = _raycast_satchel_slot(mb.position)

		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			if not hit_key.is_empty() and hit_key != "drop_tray":
				var pair_r: Array = _container_and_idx_for_key(hit_key)
				if pair_r[0] != null and _inv != null:
					_inv.drop_slot_item(pair_r[0] as InventoryContainer, int(pair_r[1]))
					refresh_all_slots()
					_set_hover_key(hit_key)
				get_viewport().set_input_as_handled()
				return

		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var now_ms: int = Time.get_ticks_msec()
				var is_dbl: bool = (hit_key == _last_click_key and (now_ms - _last_click_ms) < 340)
				_last_click_ms = now_ms
				_last_click_key = hit_key

				if is_dbl and hit_key.begins_with("satchel_") and _inv != null:
					var s_idx: int = int(hit_key.split("_")[1])
					var free_b: int = _inv.belt_container.find_first_empty_slot() if _inv.belt_container != null else -1
					var dst_b: int = free_b if free_b >= 0 else _inv.active_belt_slot
					if _inv.satchel_container != null and _inv.belt_container != null:
						_inv.satchel_container.swap_or_merge_slots(s_idx, _inv.belt_container, dst_b)
						refresh_all_slots()
					get_viewport().set_input_as_handled()
					return

				if not hit_key.is_empty() and hit_key != "drop_tray":
					var pair_l: Array = _container_and_idx_for_key(hit_key)
					var c_src: InventoryContainer = pair_l[0] as InventoryContainer
					var i_src: int = int(pair_l[1])
					var sl_src: InventorySlot = c_src.get_slot(i_src) if c_src != null else null
					if sl_src != null and not sl_src.is_empty():
						_drag_active = true
						_drag_src_container = c_src
						_drag_src_idx = i_src
						_drag_src_key = hit_key
						_clear_drag_ghost()
						_drag_src_container = c_src
						_drag_src_idx = i_src
						_drag_src_key = hit_key
						_drag_ghost_dict = InventoryItemVisuals.build_item_visual(sl_src.item, true)
						var gr: Node3D = _drag_ghost_dict.get("root") as Node3D
						if gr != null:
							gr.scale = sl_src.item.satchel_scale * 1.15
							_drag_ghost_pivot.add_child(gr)
						_drag_ghost_pivot.visible = true
						_update_drag_ghost_pos(mb.position)
					elif hit_key.begins_with("belt_") and _inv != null:
						_inv.select_belt_slot(i_src)
					get_viewport().set_input_as_handled()
					return
			else:
				if _drag_active:
					_finish_drag_at(hit_key)
					get_viewport().set_input_as_handled()
					return


func _finish_drag_at(target_key: String) -> void:
	var src_c: InventoryContainer = _drag_src_container
	var src_i: int = _drag_src_idx
	var src_k: String = _drag_src_key
	_drag_active = false
	_clear_drag_ghost()

	if src_c == null or src_i < 0:
		return

	if target_key == "drop_tray" and _inv != null:
		_inv.drop_slot_item(src_c, src_i)
		refresh_all_slots()
		_set_hover_key("drop_tray")
		return

	if target_key == src_k:
		if target_key.begins_with("belt_") and _inv != null:
			_inv.select_belt_slot(src_i)
		return

	var pair_dst: Array = _container_and_idx_for_key(target_key)
	var dst_c: InventoryContainer = pair_dst[0] as InventoryContainer
	var dst_i: int = int(pair_dst[1])
	if dst_c != null and dst_i >= 0:
		src_c.swap_or_merge_slots(src_i, dst_c, dst_i)
		refresh_all_slots()
		_set_hover_key(target_key)
