class_name InventoryItemVisuals
extends RefCounted

## Builds reusable 3D visual subtrees for InventoryItemData assets across
## WorldItem3D pickups, First-Person Hand Viewmodels, Lada Trunk cargo slots,
## and the 3D Soviet Satchel compartments.


static func build_item_visual(item_data: InventoryItemData, is_viewmodel: bool = false) -> Dictionary:
	var root: Node3D = Node3D.new()
	var mats: Array[Material] = []
	var glb_meshes: Array[MeshInstance3D] = []
	var extras: Dictionary = {}
	if item_data == null:
		return {"root": root, "materials": mats, "glb_meshes": glb_meshes}

	root.name = "ItemVis_%s" % item_data.id

	if not item_data.world_glb_path.is_empty() and ResourceLoader.exists(item_data.world_glb_path):
		var ps: PackedScene = load(item_data.world_glb_path) as PackedScene
		if ps != null:
			var inst: Node3D = ps.instantiate() as Node3D
			if inst != null:
				inst.name = "CAD_GLB"
				root.add_child(inst)
				_apply_glb_item_materials(inst, item_data, is_viewmodel, mats, glb_meshes)
				if item_data.id == "soviet_jerrycan_20l":
					extras = _attach_jerrycan_sight_tube(root, is_viewmodel, mats)
				var res_glb: Dictionary = {"root": root, "materials": mats, "glb_meshes": glb_meshes}
				for k: Variant in extras.keys():
					res_glb[k] = extras[k]
				return res_glb

	match item_data.id:
		"soviet_flashlight_kb1":
			_build_flashlight_kb1(root, is_viewmodel, mats)
		"komrad_clearance_card":
			_build_clearance_card(root, is_viewmodel, mats)
		"soviet_jerrycan_20l":
			_build_jerrycan_20l(root, is_viewmodel, mats)
			extras = _attach_jerrycan_sight_tube(root, is_viewmodel, mats)
		"soviet_wrench_32mm":
			_build_wrench_32mm(root, is_viewmodel, mats)
		"soviet_dosimeter_dp5":
			_build_dosimeter_dp5(root, is_viewmodel, mats)
		_:
			_build_generic_prop(root, item_data, is_viewmodel, mats)

	var res_fb: Dictionary = {"root": root, "materials": mats, "glb_meshes": glb_meshes}
	for k2: Variant in extras.keys():
		res_fb[k2] = extras[k2]
	return res_fb


static func update_jerrycan_visual_fuel(vis_dict: Dictionary, liters: float) -> void:
	var pivot: Node3D = vis_dict.get("jerrycan_liquid_pivot") as Node3D
	if not is_instance_valid(pivot):
		return
	var frac: float = clampf(liters / 20.0, 0.0, 1.0)
	pivot.visible = liters > 0.02
	pivot.scale = Vector3(1.0, maxf(frac, 0.001), 1.0)


static func cleanup_visual_dict(res: Dictionary) -> void:
	res.erase("jerrycan_liquid_pivot")
	var glb_meshes: Array = res.get("glb_meshes", []) as Array
	for gm_var: Variant in glb_meshes:
		var gm: MeshInstance3D = gm_var as MeshInstance3D
		if is_instance_valid(gm) and gm.mesh != null:
			for si: int in range(gm.mesh.get_surface_count()):
				gm.set_surface_override_material(si, null)
	glb_meshes.clear()
	var mats: Array = res.get("materials", []) as Array
	mats.clear()
	var root: Node3D = res.get("root") as Node3D
	if is_instance_valid(root):
		if root.get_parent() != null:
			root.get_parent().remove_child(root)
		root.queue_free()


static func _apply_glb_item_materials(
	node: Node,
	item_data: InventoryItemData,
	is_viewmodel: bool,
	mats: Array[Material],
	glb_meshes: Array[MeshInstance3D]
) -> void:
	var is_blown: bool = (item_data.material_variant == &"blown")
	var is_big: bool = (item_data.id.contains("k500"))

	var mat_porcelain: StandardMaterial3D = _make_mat("ItemPorcelain", Color("#ede9de"), 0.04, 0.16, 0.85, mats)
	var mat_blown: StandardMaterial3D = _make_mat("ItemPorcelainBlown", Color("#1c1916"), 0.08, 0.92, 0.0, mats)
	var mat_brass: StandardMaterial3D = _make_mat("ItemBrass", Color("#b88e3a"), 0.85, 0.30, 0.0, mats)
	var mat_copper: StandardMaterial3D = _make_mat("ItemCopper", Color("#b86b3a"), 0.92, 0.28, 0.0, mats)
	var mat_red: StandardMaterial3D = _make_mat("ItemBandRed", Color("#8f1f18"), 0.24, 0.48, 0.20, mats)
	var mat_accent: StandardMaterial3D = _make_mat(
		"ItemBandAccent",
		Color("#b88218") if is_big else Color("#141414"),
		0.05,
		0.45,
		0.0,
		mats
	)
	var mat_olive: StandardMaterial3D = _make_mat("ItemOlive", Color("#2a3d31"), 0.26, 0.48, 0.15, mats)
	var mat_bakelite: StandardMaterial3D = _make_mat("ItemBakelite", Color("#141414"), 0.10, 0.36, 0.0, mats)
	var mat_chrome: StandardMaterial3D = _make_mat("ItemChrome", Color("#c2c8cc"), 0.90, 0.20, 0.0, mats)
	var mat_steel: StandardMaterial3D = _make_mat("ItemSteel", Color("#6a7076"), 0.84, 0.38, 0.0, mats)
	var mat_yellow: StandardMaterial3D = _make_mat("ItemYellow", Color("#d89a22"), 0.06, 0.46, 0.0, mats)
	var mat_ochre: StandardMaterial3D = _make_mat("ItemOchre", Color("#a68436"), 0.14, 0.48, 0.0, mats)
	var mat_paper: StandardMaterial3D = _make_mat("ItemPaper", Color("#e6dec3"), 0.02, 0.42, 0.12, mats)
	var mat_rubber: StandardMaterial3D = _make_mat("ItemRubber", Color("#161718"), 0.02, 0.86, 0.0, mats)
	var mat_plaque: StandardMaterial3D = _make_mat("ItemPlaque", Color("#181b1c"), 0.22, 0.65, 0.0, mats)
	var mat_lens: StandardMaterial3D = _make_emissive("ItemLens", Color("#f2ebd4"), Color("#ffdfa8"), 0.24, mats)
	var mat_dial: StandardMaterial3D = _make_emissive("ItemDial", Color("#d8d3bf"), Color("#33ff66"), 0.20, mats)

	var slot_map: Dictionary = {
		"porcelain_body": mat_blown if is_blown else mat_porcelain,
		"brass_ferrule": mat_brass,
		"copper_blade": mat_copper,
		"band_red": mat_red,
		"band_accent": mat_accent,
		"cast_iron": mat_accent,
		"item_olive": mat_olive,
		"item_bakelite": mat_bakelite,
		"item_chrome": mat_chrome,
		"item_brass": mat_brass,
		"item_steel": mat_steel,
		"item_red": mat_red,
		"item_yellow": mat_yellow,
		"item_ochre": mat_ochre,
		"item_paper": mat_paper,
		"item_rubber": mat_rubber,
		"item_lens": mat_lens,
		"item_dial": mat_dial,
		"satchel_plaque": mat_plaque,
		"red_oxide": mat_red,
		"stainless": mat_chrome,
		"bakelite": mat_bakelite,
		"dark_steel": mat_steel,
		"brass": mat_brass,
	}
	_apply_slot_recursive(node, slot_map, is_viewmodel, glb_meshes)


static func _apply_slot_recursive(
	node: Node,
	slot_map: Dictionary,
	is_viewmodel: bool,
	glb_meshes: Array[MeshInstance3D]
) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		glb_meshes.append(mi)
		if is_viewmodel:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				var sname: String = smat.resource_name.to_lower() if smat != null else mi.name.to_lower()
				for key_var: Variant in slot_map.keys():
					var key: String = str(key_var).to_lower()
					if sname == key or sname.contains(key):
						mi.set_surface_override_material(si, slot_map[key_var] as Material)
						break
	for ch: Node in node.get_children():
		_apply_slot_recursive(ch, slot_map, is_viewmodel, glb_meshes)


static func _build_flashlight_kb1(root: Node3D, is_vm: bool, mats: Array[Material]) -> void:
	var m_olive: StandardMaterial3D = _make_mat("KB1Olive", Color("#2a3d31"), 0.25, 0.52, 0.0, mats)
	var m_bakelite: StandardMaterial3D = _make_mat("KB1Bakelite", Color("#141414"), 0.10, 0.38, 0.0, mats)
	var m_chrome: StandardMaterial3D = _make_mat("KB1Chrome", Color("#afb6ba"), 0.88, 0.22, 0.0, mats)
	var m_lens: StandardMaterial3D = _make_emissive("KB1Lens", Color("#f2ebd4"), Color("#ffdfa8"), 0.15, mats)

	_add_box(root, "CaseBody", Vector3(0.088, 0.110, 0.068), Vector3.ZERO, m_olive, Vector3.ZERO, is_vm)
	_add_box(root, "TopCap", Vector3(0.094, 0.022, 0.074), Vector3(0.0, 0.062, 0.0), m_bakelite, Vector3.ZERO, is_vm)
	_add_cyl(root, "ReflectorCowl", 0.036, 0.032, Vector3(0.0, 0.015, -0.045), m_chrome, Vector3(90.0, 0.0, 0.0), is_vm, 18)
	_add_cyl(root, "LensFace", 0.029, 0.008, Vector3(0.0, 0.015, -0.059), m_lens, Vector3(90.0, 0.0, 0.0), is_vm, 16)
	_add_box(root, "CarryStrap", Vector3(0.096, 0.012, 0.016), Vector3(0.0, 0.082, 0.0), m_bakelite, Vector3.ZERO, is_vm)
	_add_box(root, "RedSwitch", Vector3(0.016, 0.014, 0.018), Vector3(0.0, 0.076, -0.020), _make_mat("KB1Sw", Color("#9a241c"), 0.1, 0.45, 0.0, mats), Vector3.ZERO, is_vm)


static func _build_clearance_card(root: Node3D, is_vm: bool, mats: Array[Material]) -> void:
	var m_card: StandardMaterial3D = _make_mat("CardPaper", Color("#e6dec3"), 0.0, 0.56, 0.15, mats)
	var m_red: StandardMaterial3D = _make_mat("CardStripe", Color("#b82622"), 0.05, 0.48, 0.0, mats)
	var m_brass: StandardMaterial3D = _make_mat("CardClip", Color("#b88e3a"), 0.85, 0.30, 0.0, mats)
	var m_photo: StandardMaterial3D = _make_mat("CardPhoto", Color("#2a322e"), 0.05, 0.65, 0.0, mats)

	_add_box(root, "CardBase", Vector3(0.105, 0.006, 0.145), Vector3.ZERO, m_card, Vector3.ZERO, is_vm)
	_add_box(root, "CardStripe", Vector3(0.106, 0.007, 0.024), Vector3(0.0, 0.0, -0.044), m_red, Vector3.ZERO, is_vm)
	_add_box(root, "CardPhotoBox", Vector3(0.036, 0.007, 0.046), Vector3(-0.024, 0.0, 0.012), m_photo, Vector3.ZERO, is_vm)
	_add_cyl(root, "BrassGrommet", 0.010, 0.009, Vector3(0.0, 0.0, -0.064), m_brass, Vector3.ZERO, is_vm, 12)


static func _build_jerrycan_20l(root: Node3D, is_vm: bool, mats: Array[Material]) -> void:
	var m_red: StandardMaterial3D = _make_mat("JerryRed", Color("#8c221b"), 0.28, 0.56, 0.25, mats)
	var m_steel: StandardMaterial3D = _make_mat("JerryCap", Color("#222528"), 0.65, 0.55, 0.0, mats)
	var m_yellow: StandardMaterial3D = _make_mat("JerryStenc", Color("#d89a22"), 0.05, 0.52, 0.0, mats)

	_add_box(root, "CanBody", Vector3(0.165, 0.36, 0.31), Vector3(0.0, 0.0, 0.0), m_red, Vector3.ZERO, is_vm)
	_add_box(root, "CanStampRibA", Vector3(0.175, 0.16, 0.024), Vector3(0.0, -0.02, 0.0), m_red, Vector3(45.0, 0.0, 0.0), is_vm)
	_add_box(root, "CanStampRibB", Vector3(0.175, 0.16, 0.024), Vector3(0.0, -0.02, 0.0), m_red, Vector3(-45.0, 0.0, 0.0), is_vm)
	_add_box(root, "FuelBand", Vector3(0.169, 0.036, 0.22), Vector3(0.0, 0.08, 0.0), m_yellow, Vector3.ZERO, is_vm)
	# Classic triple tubular top handles + angled pour spout
	for hx: float in [-0.046, 0.0, 0.046]:
		_add_box(root, "HandleRail", Vector3(0.018, 0.048, 0.16), Vector3(hx, 0.20, 0.03), m_red, Vector3.ZERO, is_vm)
	_add_cyl(root, "PourNeck", 0.026, 0.068, Vector3(0.0, 0.20, -0.10), m_steel, Vector3(-28.0, 0.0, 0.0), is_vm, 14)


static func _attach_jerrycan_sight_tube(root: Node3D, is_vm: bool, mats: Array[Material]) -> Dictionary:
	var m_plate: StandardMaterial3D = _make_mat("SightPlate", Color("#161a18"), 0.25, 0.72, 0.0, mats)
	var m_brass: StandardMaterial3D = _make_mat("SightBrass", Color("#b88e3a"), 0.86, 0.30, 0.0, mats)
	var m_tick: StandardMaterial3D = _make_mat("SightTick", Color("#e6dec3"), 0.12, 0.45, 0.0, mats)
	var m_glass: StandardMaterial3D = StandardMaterial3D.new()
	m_glass.resource_name = "SightGlass"
	m_glass.albedo_color = Color(0.82, 0.90, 0.88, 0.24)
	m_glass.metallic = 0.06
	m_glass.roughness = 0.08
	m_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_glass.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mats.append(m_glass)

	var m_fuel: StandardMaterial3D = StandardMaterial3D.new()
	m_fuel.resource_name = "SightAmberFuel"
	m_fuel.albedo_color = Color(0.88, 0.56, 0.10, 0.92)
	m_fuel.metallic = 0.02
	m_fuel.roughness = 0.18
	m_fuel.emission_enabled = true
	m_fuel.emission = Color("#d88616")
	m_fuel.emission_energy_multiplier = 0.34
	m_fuel.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mats.append(m_fuel)

	var gauge_root: Node3D = Node3D.new()
	gauge_root.name = "JerrycanSightTubeGauge"
	gauge_root.position = Vector3(-0.088, 0.0, 0.062)
	root.add_child(gauge_root)

	# Flush dark backing plate against -X Jerrycan flank
	_add_box(gauge_root, "SightBackPlate", Vector3(0.008, 0.274, 0.068), Vector3(0.0, 0.0, 0.0), m_plate, Vector3.ZERO, is_vm)
	# Top and bottom brass compression collars & mounting flanges
	for sy: float in [-1.0, 1.0]:
		_add_box(gauge_root, "SightBracket_%d" % int(sy), Vector3(0.018, 0.014, 0.056), Vector3(-0.005, sy * 0.123, 0.0), m_brass, Vector3.ZERO, is_vm)
		_add_cyl(gauge_root, "SightFerrule_%d" % int(sy), 0.011, 0.016, Vector3(-0.009, sy * 0.123, 0.0), m_brass, Vector3.ZERO, is_vm, 14)

	# Clear borosilicate sight tube
	_add_cyl(gauge_root, "SightTubeGlass", 0.0085, 0.232, Vector3(-0.009, 0.0, 0.0), m_glass, Vector3.ZERO, is_vm, 14)

	# 0 / 10 / 20 Л graduation ribs & flush stenciled labels on backing plate
	var ticks: Array[Array] = [[-0.110, "0"], [0.0, "10"], [0.110, "20 Л"]]
	for tk: Array in ticks:
		var ty: float = float(tk[0])
		_add_box(gauge_root, "SightTickRib_%s" % str(tk[1]), Vector3(0.004, 0.004, 0.022), Vector3(-0.005, ty, 0.012), m_tick, Vector3.ZERO, is_vm)
		var lbl: Label3D = Label3D.new()
		lbl.name = "SightTickLbl_%s" % str(tk[1])
		lbl.text = str(tk[1])
		lbl.font_size = 18
		lbl.pixel_size = 0.00075
		lbl.modulate = Color("#e6dec3")
		lbl.shaded = true
		lbl.position = Vector3(-0.0055, ty, 0.026)
		lbl.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		gauge_root.add_child(lbl)

	# Bottom-anchored scaled amber liquid column inside the glass tube
	var liquid_pivot: Node3D = Node3D.new()
	liquid_pivot.name = "SightTubeLiquidPivot"
	liquid_pivot.position = Vector3(-0.009, -0.110, 0.0)
	gauge_root.add_child(liquid_pivot)
	_add_cyl(liquid_pivot, "SightTubeLiquidCol", 0.0062, 0.220, Vector3(0.0, 0.110, 0.0), m_fuel, Vector3.ZERO, is_vm, 12)

	return {"jerrycan_liquid_pivot": liquid_pivot}


static func _build_wrench_32mm(root: Node3D, is_vm: bool, mats: Array[Material]) -> void:
	var m_steel: StandardMaterial3D = _make_mat("WrenchSteel", Color("#6a7076"), 0.85, 0.42, 0.0, mats)
	var m_jaw: StandardMaterial3D = _make_mat("WrenchRed", Color("#8a261c"), 0.25, 0.56, 0.0, mats)
	_add_box(root, "Shaft", Vector3(0.022, 0.014, 0.27), Vector3(0.0, 0.0, 0.02), m_steel, Vector3.ZERO, is_vm)
	_add_box(root, "HeadFixed", Vector3(0.056, 0.020, 0.054), Vector3(0.010, 0.0, -0.125), m_steel, Vector3.ZERO, is_vm)
	_add_box(root, "JawMove", Vector3(0.044, 0.018, 0.024), Vector3(0.016, 0.0, -0.082), m_jaw, Vector3.ZERO, is_vm)
	_add_cyl(root, "AdjustNut", 0.016, 0.022, Vector3(0.008, 0.0, -0.082), m_steel, Vector3.ZERO, is_vm, 12)


static func _build_dosimeter_dp5(root: Node3D, is_vm: bool, mats: Array[Material]) -> void:
	var m_ochre: StandardMaterial3D = _make_mat("DP5Body", Color("#a68436"), 0.12, 0.50, 0.0, mats)
	var m_dark: StandardMaterial3D = _make_mat("DP5Dark", Color("#18191a"), 0.15, 0.46, 0.0, mats)
	var m_dial: StandardMaterial3D = _make_emissive("DP5Dial", Color("#d8d3bf"), Color("#33ff66"), 0.18, mats)
	_add_box(root, "MainBox", Vector3(0.105, 0.068, 0.175), Vector3.ZERO, m_ochre, Vector3.ZERO, is_vm)
	_add_box(root, "DialBezel", Vector3(0.068, 0.012, 0.058), Vector3(0.0, 0.036, -0.032), m_dark, Vector3.ZERO, is_vm)
	_add_box(root, "DialFace", Vector3(0.056, 0.014, 0.044), Vector3(0.0, 0.037, -0.032), m_dial, Vector3.ZERO, is_vm)
	_add_cyl(root, "ProbeCylinder", 0.016, 0.125, Vector3(0.062, 0.0, 0.0), m_dark, Vector3(90.0, 0.0, 0.0), is_vm, 12)


static func _build_generic_prop(root: Node3D, item_data: InventoryItemData, is_vm: bool, mats: Array[Material]) -> void:
	var m_body: StandardMaterial3D = _make_mat("ItemGeneric", item_data.fallback_color, 0.20, 0.56, 0.0, mats)
	_add_box(root, "Body", item_data.proxy_size, Vector3.ZERO, m_body, Vector3.ZERO, is_vm)


static func _add_box(parent: Node3D, n: String, sz: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3, no_shadow: bool) -> MeshInstance3D:
	var bm: BoxMesh = BoxMesh.new()
	bm.size = sz
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = n
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	if no_shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _add_cyl(parent: Node3D, n: String, rad: float, h: float, pos: Vector3, mat: Material, rot_deg: Vector3, no_shadow: bool, segs: int) -> MeshInstance3D:
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = rad
	cm.bottom_radius = rad
	cm.height = h
	cm.radial_segments = segs
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = n
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	if no_shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _make_mat(n: String, col: Color, metal: float, rough: float, cc: float, mats: Array[Material]) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = n
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
	if cc > 0.0:
		m.clearcoat_enabled = true
		m.clearcoat = cc
	mats.append(m)
	return m


static func _make_emissive(n: String, alb: Color, em: Color, en: float, mats: Array[Material]) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = n
	m.albedo_color = alb
	m.emission_enabled = true
	m.emission = em
	m.emission_energy_multiplier = en
	mats.append(m)
	return m
