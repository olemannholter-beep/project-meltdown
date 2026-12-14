class_name SovietBlockedTunnel3D
extends Node3D

## Blocked 1978/1984 Soviet Mountain Road Tunnel ("ТОННЕЛЬ №4") on the Western Highway Border.
## Instantiates the 187-part Blender 5.3 portal/rockslide/barricade GLB, mounts crisp parody
## roadblock signage with dedicated night illumination, pulsing amber warning beacons, and
## analytical Jolt BoxShape3D collision proxies (trimesh=0) + zero-leak _exit_tree() cleanup.

const TUNNEL_CENTER: Vector3 = Vector3(-1640.0, 4.40, -112.0)
const PATH_TUNNEL_GLB: String = "res://assets/models/exterior/soviet_blocked_tunnel_portal.glb"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_ROCK_DIFF: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_diff_2k.png"
const PATH_ROCK_NOR: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_nor_gl_2k.png"
const PATH_ROCK_ARM: String = "res://assets/materials/polyhaven/dirty_concrete/dirty_concrete_arm_2k.png"
const PATH_SNOW2_DIFF: String = "res://assets/materials/polyhaven/snow_02/snow_02_diff_2k.png"
const PATH_SNOW2_NOR: String = "res://assets/materials/polyhaven/snow_02/snow_02_nor_gl_2k.png"
const PATH_SNOW2_ARM: String = "res://assets/materials/polyhaven/snow_02/snow_02_arm_2k.png"

var _shared_mats: Dictionary = {}
var _static_body: StaticBody3D = null
var _proxy_count: int = 0
var _facility_lights: Array[Dictionary] = []
var _hazard_beacons: Array[OmniLight3D] = []
var _beacon_bulb_mat: StandardMaterial3D = null
var _owned_mats: Array[Material] = []
var _owned_textures: Array[Texture2D] = []
var _eng_font: Font = null
var _cyr_font: SystemFont = null
var _anim_time: float = 0.0


func setup_and_build(shared_mats: Dictionary) -> void:
	_shared_mats = shared_mats.duplicate()
	_rebuild_tunnel()


func _exit_tree() -> void:
	_facility_lights.clear()
	_hazard_beacons.clear()
	_shared_mats.clear()
	for m: Material in _owned_mats:
		if m is StandardMaterial3D:
			var sm: StandardMaterial3D = m as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
	_owned_mats.clear()
	_owned_textures.clear()
	_beacon_bulb_mat = null
	_static_body = null
	_eng_font = null
	_cyr_font = null


func get_facility_lights() -> Array[Dictionary]:
	return _facility_lights


func get_collision_proxy_count() -> int:
	return _proxy_count


func update_runtime(facility_mw: float, delta: float) -> void:
	_anim_time += delta
	var mw_scale: float = 1.0
	if facility_mw <= 0.5:
		mw_scale = 0.04
	elif facility_mw < 25.0:
		mw_scale = lerpf(0.28, 1.0, facility_mw / 25.0)
	for entry: Dictionary in _facility_lights:
		var lt: Light3D = entry.get("light") as Light3D
		var base_e: float = float(entry.get("base", 1.0))
		if is_instance_valid(lt):
			lt.light_energy = base_e * mw_scale

	var pulse: float = 0.92 if GameState.qa_smoke_mode else (0.30 + 0.70 * (0.5 + 0.5 * sin(_anim_time * 4.8)))
	for bi: int in range(_hazard_beacons.size()):
		var b_lt: OmniLight3D = _hazard_beacons[bi]
		if is_instance_valid(b_lt):
			var phase_p: float = pulse if (bi % 2 == 0 or GameState.qa_smoke_mode) else (1.25 - pulse)
			b_lt.light_energy = 5.4 * clampf(phase_p, 0.15, 1.0)
	if _beacon_bulb_mat != null:
		_beacon_bulb_mat.emission_energy_multiplier = 2.6 * pulse


func _rebuild_tunnel() -> void:
	_facility_lights.clear()
	_hazard_beacons.clear()
	_proxy_count = 0

	var mat_conc: Material = _shared_mats.get("concrete_dark") as Material
	if mat_conc == null:
		mat_conc = _make_std("TunnelConcDark", Color("#2a2c2b"), 0.0, 0.92)
	var mat_precast: Material = _shared_mats.get("precast_concrete") as Material
	if mat_precast == null:
		mat_precast = _make_std("TunnelPrecast", Color("#464947"), 0.0, 0.88)

	_static_body = StaticBody3D.new()
	_static_body.name = "BlockedTunnelStaticBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	# 1. Instantiate 187-Part Blender 5.3 Blocked Tunnel Portal, Rockslide & Barricades
	var slot_map: Dictionary = _build_slot_map(mat_conc, mat_precast)
	if ResourceLoader.exists(PATH_TUNNEL_GLB):
		var ps: PackedScene = load(PATH_TUNNEL_GLB) as PackedScene
		if ps != null:
			var inst: Node3D = ps.instantiate() as Node3D
			if inst != null:
				inst.name = "SovietBlockedTunnelGLB"
				add_child(inst)
				_apply_slot_materials(inst, slot_map)

	# 2. Analytical Jolt BoxShape3D Proxies (trimesh=0)
	# Flanking Portal Piers & Wing-Walls
	for sz_s: float in [-1.0, 1.0]:
		var t_tag: String = "N" if sz_s < 0.0 else "S"
		_add_box_proxy("TunnelPierProxy_%s" % t_tag, Vector3(3.40, 6.80, 3.10), Vector3(5.00, 3.40, sz_s * 7.00))
		_add_box_proxy("TunnelWingProxy_%s" % t_tag, Vector3(6.20, 5.20, 1.40), Vector3(8.75, 2.60, sz_s * 9.55), Vector3(0.0, sz_s * -24.0, 0.0))
	_add_box_proxy("TunnelHeaderProxy", Vector3(3.20, 3.20, 17.20), Vector3(4.85, 8.00, 0.0))
	# Rockslide & Concrete Jersey Barrier Row (cleanly stops vehicle/player without snagging)
	_add_box_proxy("TunnelRockslideProxy", Vector3(6.80, 6.20, 11.40), Vector3(4.60, 3.10, 0.0))
	_add_box_proxy("TunnelBarricadeProxy", Vector3(2.40, 1.45, 10.60), Vector3(11.35, 0.725, 0.0))
	# Parody Billboard Stand Proxy (tilted -18 deg at X=12.6, Z=-4.3)
	_add_box_proxy("ParodyBillboardProxy", Vector3(0.95, 4.10, 4.86), Vector3(12.60, 2.05, -4.30), Vector3(0.0, -18.0, 0.0))

	# 3. Crisp Flush Stenciled & Parody Signage
	# A) Portal Overhead Frieze Plaque (X=6.62, Y=7.65, Z=0.0 facing +X East -> rot_y = 90 deg)
	_add_flush_sign(
		self,
		"TunnelPortalFriezeSign",
		Vector3(6.62, 7.65, 0.0),
		Vector3(0.0, 90.0, 0.0),
		7.05,
		0.88,
		"TUNNEL No. 4  -  1978",
		"ТОННЕЛЬ №4  •  СЕКТОР 84  •  МИНАТОМЭНЕРГО",
		Color("#ffb000"),
		true
	)

	# B) Hero Illuminated Parody Roadblock Billboard (exact alignment with CAD board at X=12.6, Z=-4.3, yaw=-18 deg)
	var bmount: Node3D = Node3D.new()
	bmount.name = "ParodyBillboardMount"
	bmount.position = Vector3(12.60, 0.0, -4.30)
	bmount.rotation_degrees = Vector3(0.0, -18.0, 0.0)
	add_child(bmount)

	_add_flush_sign(
		bmount,
		"ParodyBoardHeader",
		Vector3(0.125, 3.68, 0.0),
		Vector3(0.0, 90.0, 0.0),
		4.54,
		0.30,
		"ROAD CLOSED  -  PLAN FULFILLED",
		"",
		Color("#e6dec3"),
		true
	)
	_add_flush_sign(
		bmount,
		"ParodyBoardManifesto",
		Vector3(0.105, 2.58, 0.0),
		Vector3(0.0, 90.0, 0.0),
		4.46,
		1.96,
		"ТОННЕЛЬ №4 ЗАКРЫТ — ПЛАНОВЫЙ РЕМОНТ",
		"REASON: MOUNTAIN DECIDED TO INSPECT ROAD.\nSTATUS: 100% SCHEDULED GEOLOGICAL EXERCISE.\nDETOUR: RETURN TO SHIFT. DO NOT LEAVE SECTOR 84.\nREOPENING: NEXT FIVE-YEAR PLAN (APPROX. 1991)",
		Color("#ffb000"),
		false
	)

	# C) Center-North Jersey Barrier Stencil (matching BarrierStencilPlate at X=11.38, Y=0.66, Z=-1.35, yaw=-3 deg)
	var jmount: Node3D = Node3D.new()
	jmount.name = "JerseyStencilMount"
	jmount.position = Vector3(11.38, 0.66, -1.35)
	jmount.rotation_degrees = Vector3(0.0, -3.0, 0.0)
	add_child(jmount)
	_add_flush_sign(
		jmount,
		"JerseyBarrierSign",
		Vector3(0.048, 0.0, 0.0),
		Vector3(0.0, 90.0, 0.0),
		1.82,
		0.42,
		"NO EXIT  -  SHIFT ACTIVE",
		"ВЫЕЗДА НЕТ  •  СМЕНА НЕ ОКОНЧЕНА",
		Color("#ffb000"),
		true
	)

	# 4. Dedicated Distance-Faded Night Lighting (Parody Billboard Wash, Portal Arch Spot & Hazard Beacons)
	var board_lt: OmniLight3D = OmniLight3D.new()
	board_lt.name = "ParodyBillboardLampWash"
	board_lt.position = bmount.position + (Basis.from_euler(Vector3(0.0, deg_to_rad(-18.0), 0.0)) * Vector3(1.45, 3.65, 0.0))
	board_lt.light_color = Color("#ffcf86")
	board_lt.light_energy = 7.2
	board_lt.omni_range = 10.5
	board_lt.omni_attenuation = 1.20
	board_lt.shadow_enabled = false
	board_lt.distance_fade_enabled = true
	board_lt.distance_fade_begin = 260.0
	board_lt.distance_fade_length = 55.0
	add_child(board_lt)
	_facility_lights.append({"light": board_lt, "base": 7.2})

	var arch_lt: SpotLight3D = SpotLight3D.new()
	arch_lt.name = "TunnelPortalArchFlood"
	arch_lt.light_color = Color("#ffb668")
	arch_lt.light_energy = 26.0
	arch_lt.spot_range = 34.0
	arch_lt.spot_angle = 66.0
	arch_lt.spot_attenuation = 1.15
	arch_lt.shadow_enabled = false
	arch_lt.distance_fade_enabled = true
	arch_lt.distance_fade_begin = 260.0
	arch_lt.distance_fade_length = 60.0
	add_child(arch_lt)
	arch_lt.look_at_from_position(Vector3(16.5, 8.2, 2.5), Vector3(5.8, 3.2, -0.5), Vector3.UP)
	_facility_lights.append({"light": arch_lt, "base": 26.0})

	var frieze_lt: OmniLight3D = OmniLight3D.new()
	frieze_lt.name = "TunnelPortalFriezeWash"
	frieze_lt.position = Vector3(8.6, 8.3, 0.0)
	frieze_lt.light_color = Color("#ffcf86")
	frieze_lt.light_energy = 7.5
	frieze_lt.omni_range = 13.0
	frieze_lt.omni_attenuation = 1.15
	frieze_lt.shadow_enabled = false
	frieze_lt.distance_fade_enabled = true
	frieze_lt.distance_fade_begin = 260.0
	frieze_lt.distance_fade_length = 55.0
	add_child(frieze_lt)
	_facility_lights.append({"light": frieze_lt, "base": 7.5})

	var bore_lt: OmniLight3D = OmniLight3D.new()
	bore_lt.name = "TunnelInteriorSodiumGlow"
	bore_lt.position = Vector3(4.5, 5.2, 0.0)
	bore_lt.light_color = Color("#ff9838")
	bore_lt.light_energy = 5.5
	bore_lt.omni_range = 14.0
	bore_lt.shadow_enabled = false
	bore_lt.distance_fade_enabled = true
	bore_lt.distance_fade_begin = 220.0
	bore_lt.distance_fade_length = 50.0
	add_child(bore_lt)
	_facility_lights.append({"light": bore_lt, "base": 5.5})

	for bi: int in range(2):
		var bx: float = 12.25 if bi == 0 else 12.35
		var bz: float = -0.45 if bi == 0 else 2.65
		var hb: OmniLight3D = OmniLight3D.new()
		hb.name = "RoadblockHazardBeacon_%d" % bi
		hb.position = Vector3(bx, 1.44, bz)
		hb.light_color = Color("#ff8a14")
		hb.light_energy = 5.4
		hb.omni_range = 9.5
		hb.omni_attenuation = 1.45
		hb.shadow_enabled = false
		hb.distance_fade_enabled = true
		hb.distance_fade_begin = 240.0
		hb.distance_fade_length = 50.0
		add_child(hb)
		_hazard_beacons.append(hb)


func _build_slot_map(mat_conc: Material, mat_precast: Material) -> Dictionary:
	var mat_rock: StandardMaterial3D = _make_textured_std(
		"TunnelGraniteRock", Color("#4e535a"), 0.02, 0.94,
		PATH_ROCK_DIFF, PATH_ROCK_NOR, PATH_ROCK_ARM, Vector3(0.42, 0.42, 0.42)
	)
	var mat_snow: StandardMaterial3D = _make_textured_std(
		"TunnelSnowCap", Color("#a9bfd4"), 0.0, 0.80,
		PATH_SNOW2_DIFF, PATH_SNOW2_NOR, PATH_SNOW2_ARM, Vector3(0.28, 0.28, 0.28)
	)
	_beacon_bulb_mat = _make_emissive("TunnelHazardLens", Color("#ffae32"), Color("#ff7e12"), 2.4)
	return {
		"concrete_dark": mat_conc,
		"precast_concrete": mat_precast,
		"forged_steel": _shared_mats.get("forged_steel", _make_std("TunnelSteel", Color("#2a2f32"), 0.84, 0.44)),
		"rusted_iron": _shared_mats.get("rusted_iron", _make_std("TunnelRust", Color("#563526"), 0.68, 0.72)),
		"cast_iron": _shared_mats.get("cast_iron", _make_std("TunnelCastIron", Color("#1b1d1e"), 0.76, 0.58)),
		"enamel_olive": _shared_mats.get("enamel_olive", _make_std("TunnelOlive", Color("#263d30"), 0.22, 0.54)),
		"hazard_yellow": _shared_mats.get("hazard_yellow", _make_std("TunnelYellow", Color("#d2901a"), 0.14, 0.44)),
		"alarm_red": _shared_mats.get("alarm_red", _make_std("TunnelRed", Color("#a2241c"), 0.24, 0.46)),
		"brass": _shared_mats.get("brass", _make_std("TunnelBrass", Color("#b88e3a"), 0.86, 0.32)),
		"porcelain_white": _shared_mats.get("porcelain_white", _make_std("TunnelWhite", Color("#d2d0c4"), 0.04, 0.46)),
		"plaque_pad": _shared_mats.get("plaque_pad", _make_std("TunnelPlaque", Color("#111613"), 0.16, 0.72)),
		"granite_rock": mat_rock,
		"snow_cap": mat_snow,
		"lamp_lens": _beacon_bulb_mat,
	}


func _apply_slot_materials(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				var mname: String = smat.resource_name.to_lower() if smat != null else mi.name.to_lower()
				for key_var: Variant in slot_map.keys():
					var key: String = str(key_var).to_lower()
					if mname == key or mname.contains(key):
						mi.set_surface_override_material(si, slot_map[key_var] as Material)
						break
	for ch: Node in node.get_children():
		_apply_slot_materials(ch, slot_map)


func _add_box_proxy(p_name: String, size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = pos
	cs.rotation_degrees = rot_deg
	_static_body.add_child(cs)
	_proxy_count += 1


func _add_flush_sign(
	parent: Node3D,
	s_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	pw: float,
	ph: float,
	title_txt: String,
	sub_txt: String,
	col: Color,
	use_kremlin: bool
) -> void:
	var root: Node3D = Node3D.new()
	root.name = s_name
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	var t_lines: PackedStringArray = title_txt.split("\n")
	var max_t_len: int = 1
	for tl: String in t_lines:
		max_t_len = maxi(max_t_len, tl.length())

	var lbl: Label3D = Label3D.new()
	lbl.name = "Title"
	lbl.text = title_txt
	lbl.font = _get_eng_font() if use_kremlin else _get_cyr_font()
	lbl.font_size = 40
	var t_px: float = 25.0 if use_kremlin else 20.0
	var fit_t_w: float = (pw * 0.90) / maxf(float(max_t_len) * t_px, 1.0)
	var fit_t_h: float = (ph * (0.28 if not sub_txt.is_empty() else 0.72)) / maxf(float(t_lines.size()) * 42.0, 1.0)
	lbl.pixel_size = clampf(minf(fit_t_w, fit_t_h), 0.0005, 0.014)
	lbl.modulate = col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#080a09")
	lbl.shaded = true
	lbl.position = Vector3(0.0, ph * 0.31 if not sub_txt.is_empty() else 0.0, 0.0)
	root.add_child(lbl)

	if not sub_txt.is_empty():
		var s_lines: PackedStringArray = sub_txt.split("\n")
		var max_s_len: int = 1
		for sl: String in s_lines:
			max_s_len = maxi(max_s_len, sl.length())
		var sub: Label3D = Label3D.new()
		sub.name = "Sub"
		sub.text = sub_txt
		sub.font = _get_cyr_font()
		sub.font_size = 28
		sub.line_spacing = 8.0
		var fit_s_w: float = (pw * 0.92) / maxf(float(max_s_len) * 16.5, 1.0)
		var fit_s_h: float = (ph * 0.58) / maxf(float(s_lines.size()) * 36.0, 1.0)
		sub.pixel_size = clampf(minf(fit_s_w, fit_s_h), 0.0005, 0.010)
		sub.modulate = Color("#e6dec3")
		sub.outline_size = 2
		sub.outline_modulate = Color("#080a09")
		sub.shaded = true
		sub.position = Vector3(0.0, -ph * 0.12, 0.0)
		root.add_child(sub)


func _get_eng_font() -> Font:
	if _eng_font == null and ResourceLoader.exists(PATH_KREMLIN_FONT):
		_eng_font = load(PATH_KREMLIN_FONT) as Font
	if _eng_font == null:
		return _get_cyr_font()
	return _eng_font


func _get_cyr_font() -> SystemFont:
	if _cyr_font == null:
		_cyr_font = SystemFont.new()
		_cyr_font.font_names = PackedStringArray(["DejaVu Sans Mono", "Consolas", "Liberation Mono", "Arial"])
	return _cyr_font


func _make_std(m_name: String, col: Color, met: float, rgh: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.resource_name = m_name
	mat.albedo_color = col
	mat.metallic = met
	mat.roughness = rgh
	_owned_mats.append(mat)
	return mat


func _make_textured_std(
	m_name: String,
	col: Color,
	met: float,
	rgh: float,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	tri_scale: Vector3
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = _make_std(m_name, col, met, rgh)
	mat.uv1_triplanar = true
	mat.uv1_scale = tri_scale
	if ResourceLoader.exists(p_diff):
		var td: Texture2D = load(p_diff) as Texture2D
		mat.albedo_texture = td
		_owned_textures.append(td)
	if ResourceLoader.exists(p_nor):
		var tn: Texture2D = load(p_nor) as Texture2D
		mat.normal_enabled = true
		mat.normal_scale = 1.10
		mat.normal_texture = tn
		_owned_textures.append(tn)
	if ResourceLoader.exists(p_arm):
		var ta: Texture2D = load(p_arm) as Texture2D
		mat.ao_enabled = true
		mat.ao_texture = ta
		mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		mat.roughness_texture = ta
		mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		_owned_textures.append(ta)
	return mat


func _make_emissive(m_name: String, col: Color, em: Color, en: float) -> StandardMaterial3D:
	var mat: StandardMaterial3D = _make_std(m_name, col, 0.05, 0.22)
	mat.emission_enabled = true
	mat.emission = em
	mat.emission_energy_multiplier = en
	return mat
