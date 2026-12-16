class_name SovietForestEasterEgg3D
extends Node3D

## Deep Siberian Taiga Easter Egg: Secret Frontier Clearing ("РУБЕЖ ТАЙГИ").
## Features:
##   - High-detail Ginger Soviet Female Soldier standing strictly at attention ("СМИРНО!")
##   - High-detail Nova Scotia Duck Tolling Retriever standing alertly beside her left heel
##   - Red-and-green striped Soviet frontier post w/ glowing kerosene lantern & timber duckboard
##   - Tri-tone nocturnal chiaroscuro lighting (warm lantern + portrait key + cold moonlight rim),
##     low taiga mist (gated off in headless mode), analytical Jolt BoxShape3D proxies (trimesh=0),
##     and zero-leak _exit_tree() resource cleanup.

const PATH_SOLDIER_GLB: String = "res://assets/models/exterior/soviet_female_soldier_easter_egg.glb"
const PATH_TOLLER_GLB: String = "res://assets/models/exterior/nova_scotia_toller_easter_egg.glb"
const PATH_MARKER_GLB: String = "res://assets/models/exterior/soviet_forest_outpost_marker.glb"

var _static_body: StaticBody3D = null
var _proxy_count: int = 0
var _soldier_root: Node3D = null
var _toller_root: Node3D = null
var _marker_root: Node3D = null

var _lantern_lt: OmniLight3D = null
var _key_spot: SpotLight3D = null
var _rim_spot: SpotLight3D = null
var _fill_lt: OmniLight3D = null

var _owned_mats: Array[Material] = []
var _bubble_root: Node3D = null
var _bubble_font: SystemFont = null
var _anim_time: float = 0.0


func setup_and_build(_shared_mats: Dictionary = {}) -> void:
	_rebuild_glade()


func _exit_tree() -> void:
	_cleanup_resources()


func _cleanup_resources() -> void:
	_owned_mats.clear()
	_bubble_root = null
	_bubble_font = null
	_soldier_root = null
	_toller_root = null
	_marker_root = null
	_lantern_lt = null
	_key_spot = null
	_rim_spot = null
	_fill_lt = null
	_static_body = null


func get_collision_proxy_count() -> int:
	return _proxy_count


func update_runtime(delta: float = 0.0) -> void:
	_anim_time += delta
	if GameState.qa_smoke_mode:
		if is_instance_valid(_lantern_lt):
			_lantern_lt.light_energy = 3.2
		return

	# Subtle living kerosene flame flicker & gentle idle attention breathing
	var f1: float = 0.90 + 0.10 * sin(_anim_time * 7.3 + sin(_anim_time * 3.1) * 0.6)
	if is_instance_valid(_lantern_lt):
		_lantern_lt.light_energy = 3.2 * f1
	if is_instance_valid(_soldier_root):
		var breath: float = 1.0 + 0.004 * sin(_anim_time * 1.65)
		_soldier_root.scale = Vector3(1.0, breath, 1.0)
	if is_instance_valid(_toller_root):
		var alert_bob: float = 1.0 + 0.007 * sin(_anim_time * 2.45 + 0.8)
		_toller_root.scale = Vector3(1.0, alert_bob, 1.0)
	if is_instance_valid(_bubble_root):
		_bubble_root.position.y = 2.08 + 0.012 * sin(_anim_time * 1.65)


func _rebuild_glade() -> void:
	for ch: Node in get_children():
		ch.queue_free()
	_cleanup_resources()
	_proxy_count = 0

	_static_body = StaticBody3D.new()
	_static_body.name = "ForestEasterEggStaticBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	# 1. Weathered Timber Duckboard & Red/Green Soviet Frontier Post w/ Kerosene Lantern
	_marker_root = _spawn_glb(PATH_MARKER_GLB, "SovietOutpostMarkerGLB", Vector3(0.0, 0.0, 0.0))

	# Compact snow-crushed earth foundation collar beneath duckboard sleepers (seats cleanly into -0.025 terrain)
	var base_pad_mat: StandardMaterial3D = StandardMaterial3D.new()
	base_pad_mat.albedo_color = Color("#1e1a15")
	base_pad_mat.roughness = 0.95
	_owned_mats.append(base_pad_mat)
	var pad_mi: MeshInstance3D = MeshInstance3D.new()
	pad_mi.name = "DuckboardEarthFoundation"
	var pad_box: BoxMesh = BoxMesh.new()
	pad_box.size = Vector3(2.42, 0.05, 1.62)
	pad_mi.mesh = pad_box
	pad_mi.position = Vector3(0.0, -0.020, 0.0)
	pad_mi.material_override = base_pad_mat
	add_child(pad_mi)

	# 2. Ginger Soviet Female Soldier standing strictly at attention atop the duckboard planks (Y=0.060)
	_soldier_root = _spawn_glb(PATH_SOLDIER_GLB, "SovietFemaleSoldierGLB", Vector3(0.04, 0.060, 0.02))

	# 3. Nova Scotia Duck Tolling Retriever standing alertly beside her left heel (+X = Left, Y=0.060)
	_toller_root = _spawn_glb(PATH_TOLLER_GLB, "NovaScotiaTollerGLB", Vector3(0.62, 0.060, 0.14))
	if _toller_root != null:
		_toller_root.rotation_degrees = Vector3(0.0, -6.0, 0.0)

	# 4. Analytical Jolt BoxShape3D Collision Proxies (trimesh=0!)
	_add_box_proxy("DuckboardProxy", Vector3(2.36, 0.09, 1.56), Vector3(0.0, 0.015, 0.0))
	_add_box_proxy("FrontierPostProxy", Vector3(0.32, 2.20, 0.32), Vector3(-0.94, 1.10, 0.22))
	_add_box_proxy("SoldierBodyProxy", Vector3(0.46, 1.72, 0.36), Vector3(0.04, 0.92, 0.02))
	_add_box_proxy("TollerBodyProxy", Vector3(0.36, 0.66, 0.86), Vector3(0.62, 0.39, 0.06))

	# 5. Physical 3D Speech Bubble above the ginger Soviet soldier + Tri-Tone Lighting (volumetric fog handles mist)
	_build_soldier_speech_bubble()
	_build_glade_lighting()


func _build_soldier_speech_bubble() -> void:
	_bubble_root = Node3D.new()
	_bubble_root.name = "SoldierSpeechBubble3D"
	_bubble_root.position = Vector3(0.14, 2.08, 0.06)
	add_child(_bubble_root)

	var border_mat: StandardMaterial3D = StandardMaterial3D.new()
	border_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	border_mat.albedo_color = Color("#161817")
	_owned_mats.append(border_mat)

	var paper_mat: StandardMaterial3D = StandardMaterial3D.new()
	paper_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paper_mat.albedo_color = Color("#dcd4be")
	_owned_mats.append(paper_mat)

	var border_mi: MeshInstance3D = MeshInstance3D.new()
	border_mi.name = "BubbleBorderTablet"
	border_mi.mesh = _build_rounded_bubble_mesh(1.18, 0.35, 0.024, 0.11, -0.14, -0.28, 0.11)
	border_mi.material_override = border_mat
	border_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bubble_root.add_child(border_mi)

	var paper_mi: MeshInstance3D = MeshInstance3D.new()
	paper_mi.name = "BubbleInnerParchment"
	paper_mi.mesh = _build_rounded_bubble_mesh(1.12, 0.30, 0.032, 0.095, -0.14, -0.23, 0.08)
	paper_mi.material_override = paper_mat
	paper_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bubble_root.add_child(paper_mi)

	if _bubble_font == null:
		_bubble_font = SystemFont.new()
		_bubble_font.font_names = PackedStringArray(["Segoe UI", "Arial", "DejaVu Sans", "Liberation Sans"])
		_bubble_font.font_weight = 700

	var lbl: Label3D = Label3D.new()
	lbl.name = "SpeechBubbleLabel3D"
	lbl.position = Vector3(0.0, 0.0, 0.019)
	lbl.text = "æsj, jeg vil mye heller\nvære på BJJ trening"
	lbl.font = _bubble_font
	lbl.font_size = 44
	lbl.pixel_size = 0.0018
	lbl.modulate = Color("#141614")
	lbl.outline_size = 0
	lbl.shaded = false
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.line_spacing = 4.0
	_bubble_root.add_child(lbl)


func _build_rounded_bubble_mesh(
	w: float,
	h: float,
	depth: float,
	r_corner: float,
	tail_x: float,
	tail_tip_y: float,
	tail_half_w: float
) -> ArrayMesh:
	var hw: float = w * 0.5
	var hh: float = h * 0.5
	var r: float = minf(r_corner, minf(hw, hh) * 0.9)
	var iw: float = hw - r
	var ih: float = hh - r

	# Counter-clockwise 2D perimeter starting bottom-left after corner, inserting downward speech pointer along bottom edge!
	var poly: PackedVector2Array = PackedVector2Array()
	var tl_l: float = minf(tail_x - tail_half_w * 0.45, hw * 0.6)
	var tl_r: float = minf(tail_x + tail_half_w * 0.65, hw * 0.75)
	poly.append(Vector2(-iw, -hh))
	poly.append(Vector2(tl_l, -hh))
	poly.append(Vector2(tail_x - 0.04, tail_tip_y))
	poly.append(Vector2(tl_r, -hh))

	# Bottom-right arc -> Top-right -> Top-left -> Bottom-left
	var corners: Array[Array] = [
		[Vector2(iw, -ih), -PI * 0.5, 0.0],
		[Vector2(iw, ih), 0.0, PI * 0.5],
		[Vector2(-iw, ih), PI * 0.5, PI],
		[Vector2(-iw, -ih), PI, PI * 1.5],
	]
	for c_spec: Array in corners:
		var ctr: Vector2 = c_spec[0] as Vector2
		var a0: float = float(c_spec[1])
		var a1: float = float(c_spec[2])
		for si: int in range(6):
			var t_c: float = float(si) / 5.0
			var ang: float = lerpf(a0, a1, t_c)
			poly.append(ctr + Vector2(cos(ang) * r, sin(ang) * r))

	var n_p: int = poly.size()
	var hz: float = depth * 0.5
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Front (+Z) & Back (-Z) triangle fan faces
	var f_ctr: Vector3 = Vector3(0.0, 0.0, hz)
	var b_ctr: Vector3 = Vector3(0.0, 0.0, -hz)
	for i: int in range(n_p):
		var ni: int = (i + 1) % n_p
		var p0: Vector2 = poly[i]
		var p1: Vector2 = poly[ni]
		# Front face (+Z normal -> Godot CW winding: ctr -> p1 -> p0)
		st.set_normal(Vector3(0.0, 0.0, 1.0))
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(f_ctr)
		st.set_uv(Vector2(0.5 + p1.x / maxf(w, 0.01), 0.5 - p1.y / maxf(h, 0.01)))
		st.add_vertex(Vector3(p1.x, p1.y, hz))
		st.set_uv(Vector2(0.5 + p0.x / maxf(w, 0.01), 0.5 - p0.y / maxf(h, 0.01)))
		st.add_vertex(Vector3(p0.x, p0.y, hz))

		# Back face (-Z normal -> Godot CW winding viewed from -Z: ctr -> p0 -> p1)
		st.set_normal(Vector3(0.0, 0.0, -1.0))
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(b_ctr)
		st.set_uv(Vector2(0.5 + p0.x / maxf(w, 0.01), 0.5 - p0.y / maxf(h, 0.01)))
		st.add_vertex(Vector3(p0.x, p0.y, -hz))
		st.set_uv(Vector2(0.5 + p1.x / maxf(w, 0.01), 0.5 - p1.y / maxf(h, 0.01)))
		st.add_vertex(Vector3(p1.x, p1.y, -hz))

		# Side rim quad (Godot CW outward facing)
		var edge: Vector2 = p1 - p0
		var n2: Vector2 = Vector2(edge.y, -edge.x).normalized()
		var sn: Vector3 = Vector3(n2.x, n2.y, 0.0)
		var v_f0: Vector3 = Vector3(p0.x, p0.y, hz)
		var v_f1: Vector3 = Vector3(p1.x, p1.y, hz)
		var v_b0: Vector3 = Vector3(p0.x, p0.y, -hz)
		var v_b1: Vector3 = Vector3(p1.x, p1.y, -hz)
		st.set_normal(sn)
		st.set_uv(Vector2(0.0, 0.0))
		st.add_vertex(v_f0)
		st.set_uv(Vector2(1.0, 1.0))
		st.add_vertex(v_b1)
		st.set_uv(Vector2(0.0, 1.0))
		st.add_vertex(v_b0)
		st.set_uv(Vector2(0.0, 0.0))
		st.add_vertex(v_f0)
		st.set_uv(Vector2(1.0, 0.0))
		st.add_vertex(v_f1)
		st.set_uv(Vector2(1.0, 1.0))
		st.add_vertex(v_b1)

	return st.commit()


func _spawn_glb(glb_path: String, node_name: String, pos: Vector3) -> Node3D:
	if not ResourceLoader.exists(glb_path):
		push_warning("[SovietForestEasterEgg3D] Missing GLB: %s" % glb_path)
		return null
	var ps: PackedScene = load(glb_path) as PackedScene
	if ps == null:
		return null
	var inst: Node3D = ps.instantiate() as Node3D
	if inst == null:
		return null
	inst.name = node_name
	inst.position = pos
	add_child(inst)
	return inst


func _build_glade_lighting() -> void:
	# Warm Amber Kerosene Lantern Point Light inside lantern globe (-0.50, 1.63, 0.28)
	# Shadow-free Omni (avoids 6-face cubemap shadow pass at 4K); directional key SpotLight handles 1-pass crisp shadow!
	_lantern_lt = OmniLight3D.new()
	_lantern_lt.name = "GladeLanternFlameLight"
	_lantern_lt.position = Vector3(-0.50, 1.63, 0.28)
	_lantern_lt.light_color = Color("#ffad4c")
	_lantern_lt.light_energy = 3.2
	_lantern_lt.omni_range = 7.2
	_lantern_lt.omni_attenuation = 1.25
	_lantern_lt.shadow_enabled = false
	_lantern_lt.distance_fade_enabled = true
	_lantern_lt.distance_fade_begin = 110.0
	_lantern_lt.distance_fade_length = 30.0
	add_child(_lantern_lt)

	# Warm Sculptural Key Light from lantern/front-left carving out face, emerald eyes, ginger hair, Toller & crisp 1-pass shadow
	_key_spot = SpotLight3D.new()
	_key_spot.name = "GladeWarmKeySpot"
	_key_spot.light_color = Color("#ffd29c")
	_key_spot.light_energy = 5.4
	_key_spot.spot_range = 6.5
	_key_spot.spot_angle = 36.0
	_key_spot.spot_attenuation = 1.20
	_key_spot.shadow_enabled = true
	_key_spot.shadow_bias = 0.04
	_key_spot.shadow_normal_bias = 1.20
	_key_spot.shadow_blur = 1.35
	_key_spot.distance_fade_enabled = true
	_key_spot.distance_fade_begin = 110.0
	_key_spot.distance_fade_shadow = 75.0
	_key_spot.distance_fade_length = 30.0
	add_child(_key_spot)
	_key_spot.look_at_from_position(Vector3(-0.78, 2.08, 2.35), Vector3(0.24, 1.05, 0.05), Vector3.UP)

	# Soft Ground Fill so boots, Toller's white paws & duckboard read crisply from front/low angle
	_fill_lt = OmniLight3D.new()
	_fill_lt.name = "GladeLowAmberFill"
	_fill_lt.position = Vector3(0.55, 0.72, 1.55)
	_fill_lt.light_color = Color("#ffd59e")
	_fill_lt.light_energy = 1.65
	_fill_lt.omni_range = 4.5
	_fill_lt.shadow_enabled = false
	_fill_lt.distance_fade_enabled = true
	_fill_lt.distance_fade_begin = 110.0
	_fill_lt.distance_fade_length = 30.0
	add_child(_fill_lt)

	# Cold Steel-Blue Moonlight Rim separating copper ginger braid & Toller fur against deep dark pines
	_rim_spot = SpotLight3D.new()
	_rim_spot.name = "GladeColdMoonRimSpot"
	_rim_spot.light_color = Color("#7caae2")
	_rim_spot.light_energy = 9.5
	_rim_spot.spot_range = 7.8
	_rim_spot.spot_angle = 44.0
	_rim_spot.spot_attenuation = 1.15
	_rim_spot.shadow_enabled = false
	_rim_spot.distance_fade_enabled = true
	_rim_spot.distance_fade_begin = 110.0
	_rim_spot.distance_fade_length = 30.0
	add_child(_rim_spot)
	_rim_spot.look_at_from_position(Vector3(1.85, 2.65, -2.40), Vector3(0.18, 1.00, 0.08), Vector3.UP)


func _add_box_proxy(p_name: String, size: Vector3, pos: Vector3) -> void:
	if _static_body == null:
		return
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = pos
	_static_body.add_child(cs)
	_proxy_count += 1
