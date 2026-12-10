@tool
class_name K500MainTurbine3D
extends Node3D

## Hero K-500-65/3000 RBMK-1000 Main Steam Turbogenerator Assembly (100% 3D Physical Hardware).
## Combines the 230+ part beveled Blender CAD GLB (rbmk_k500_turbogenerator.glb) with:
##   - Poly Haven 2K CC0 triplanar PBR material overrides (Soviet Olive #5c784c, Olive-Teal #293d36, cast iron, corrugated foil)
##   - MultiMeshInstance3D M48 horizontal split-flange hex-bolt rows + bedplate anchor bolts
##   - Twin vertical manifold trees with 6 Nearest-Filtered (#e6dec3) 3D cylindrical gauges & jittering needles
##   - Pointer-dragged local Emergency Trip Lever (spaker) with Tween.TRANS_BACK detent settle
##   - Riveted Kremlin + Cyrillic brushed-aluminum nameplates on offset 45-deg lectern stand (ZERO floating Label3D!)
##   - Top-mounted Caged Crimson Warning Beacon (#ff2a2a) with Fresnel rings, wire-guard cage & pulsing OmniLight3D
##   - 50Hz operational micro-vibration on BearingCap_0..3 + high-speed coaxial shaft & coupling rotation
##   - 100% analytical Jolt BoxShape3D / CylinderShape3D collision proxies (ZERO trimesh!)

const PATH_TURBINE_GLB: String = "res://assets/models/turbine_hall/rbmk_k500_turbogenerator.glb"
const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_METAL_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR_GL: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_BLUE_NOR_GL: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_nor_gl_2k.png"
const PATH_BLUE_ARM: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_arm_2k.png"
const PATH_BLUE_ROUGH: String = "res://assets/materials/polyhaven/blue_metal_plate/blue_metal_plate_rough_2k.png"
const PATH_FOIL_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_FOIL_NOR_GL: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_FOIL_ROUGH: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_rough_2k.png"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const STATOR_CENTER_Z: float = 6.825
const BEACON_MOUNT_POS: Vector3 = Vector3(0.0, 3.22, STATOR_CENTER_Z)
const TRIP_LEVER_POS: Vector3 = Vector3(2.04, 0.0, 3.72)
const PERIMETER_RAIL_X: float = 3.24

const LEVER_MIN_DEG: float = -34.0
const LEVER_MAX_DEG: float = 42.0
const LEVER_DRAG_PIXELS: float = 160.0

var _mat_soviet_olive: ShaderMaterial
var _mat_soviet_dark_olive: ShaderMaterial
var _mat_louver_recess: StandardMaterial3D
var _mat_cast_iron: Material
var _mat_dark_steel: Material
var _mat_polished_steel: StandardMaterial3D
var _mat_thermal_foil: Material
var _mat_copper_bus: StandardMaterial3D
var _mat_brass: StandardMaterial3D
var _mat_ceramic: StandardMaterial3D
var _mat_alarm_red: Material
var _mat_hazard_yellow: Material
var _mat_aluminum_plaque: StandardMaterial3D
var _mat_lectern_etched_steel: StandardMaterial3D
var _mat_bakelite: StandardMaterial3D
var _mat_tach_boss_face: StandardMaterial3D
var _mat_fresnel_glass: StandardMaterial3D
var _mat_beacon_core: StandardMaterial3D
var _mat_gauge_glass: StandardMaterial3D

var _cyrillic_font: SystemFont
var _kremlin_font: Font

var _rotor_node: Node3D
var _bearing_caps: Array[Node3D] = []
var _bearing_cap_base_pos: Array[Vector3] = []
var _beacon_rotor: Node3D
var _beacon_light: OmniLight3D
var _gauge_needles: Array[Dictionary] = []

var _trip_pivot: Node3D
var _trip_collider: StaticBody3D
var _trip_dragging: bool = false
var _trip_drag_start_y: float = 0.0
var _trip_throw_at_start: float = 0.0
var _trip_throw: float = 0.0
var _trip_engaged: bool = false
var _trip_tween: Tween

var _rpm_factor: float = 1.0
var _elapsed_time: float = 0.0
var _proxy_count: int = 0
var _bolt_count: int = 0
var _owned_dial_mats: Array[StandardMaterial3D] = []
var _owned_dial_textures: Array[ImageTexture] = []


func _exit_tree() -> void:
	if _trip_tween != null and _trip_tween.is_valid():
		_trip_tween.kill()
	_trip_tween = null
	for dm: StandardMaterial3D in _owned_dial_mats:
		if dm != null:
			dm.albedo_texture = null
			dm.emission_texture = null
	_owned_dial_mats.clear()
	_owned_dial_textures.clear()


func _ready() -> void:
	for child: Node in get_children():
		child.queue_free()

	if not is_in_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES):
		add_to_group(HVSwitchgear6kV3D.GROUP_3D_INTERACTABLES)

	_bearing_caps.clear()
	_bearing_cap_base_pos.clear()
	_gauge_needles.clear()
	_owned_dial_mats.clear()
	_owned_dial_textures.clear()
	_proxy_count = 0
	_bolt_count = 0

	_init_materials()
	_instance_cad_glb()
	_build_multimesh_flange_bolts()
	_build_riveted_nameplates()
	_build_caged_crimson_beacon()
	_build_twin_manifold_gauge_trees()
	_build_emergency_trip_lever()
	_build_analytical_jolt_proxies()


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_bolt_instance_count() -> int:
	return _bolt_count


func is_trip_engaged() -> bool:
	return _trip_engaged


func is_dragging() -> bool:
	return _trip_dragging


func cancel_drag() -> void:
	if _trip_dragging:
		_end_trip_drag()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	_elapsed_time += delta

	# Smooth rotor spin-down if local emergency trip lever (spaker) is pulled OR K-500 6kV fuse/breaker is out
	var circuit_ok: bool = GameState.is_circuit_powered("k500")
	var target_rpm: float = 0.0 if (not circuit_ok) else (0.06 if _trip_engaged else 1.0)
	_rpm_factor = lerpf(_rpm_factor, target_rpm, clampf(delta * 1.4, 0.0, 1.0))

	# 1. High-speed coaxial shaft & 12-bolt flanged coupling rotation
	if _rotor_node != null:
		_rotor_node.rotation.z += delta * 26.0 * _rpm_factor

	# 2. Authentic 50Hz operational micro-vibration on BearingCap_0..3
	var vib_amp: float = 0.0022 * _rpm_factor
	for i: int in range(_bearing_caps.size()):
		var cap: Node3D = _bearing_caps[i]
		var base_p: Vector3 = _bearing_cap_base_pos[i]
		var phase: float = _elapsed_time * 50.0 * TAU + float(i) * 1.37
		var dy: float = sin(phase) * vib_amp
		var dx: float = cos(phase * 0.5 + float(i)) * vib_amp * 0.55
		cap.position = base_p + Vector3(dx, dy, 0.0)
		cap.rotation.z = sin(phase * 1.0) * 0.004 * _rpm_factor

	# 3. Rotating Fresnel beacon reflector + pulsing crimson OmniLight3D reflecting off wet floor puddles
	if _beacon_rotor != null:
		var beacon_speed: float = 9.5 if (not circuit_ok) else (7.5 if (_trip_engaged or GameState.is_redline()) else 4.2)
		_beacon_rotor.rotation.y += delta * beacon_speed
	if _beacon_light != null:
		var alarm_fast: bool = (not circuit_ok) or _trip_engaged
		var pulse: float = 0.5 + 0.5 * sin(_elapsed_time * (11.5 if not circuit_ok else (9.5 if _trip_engaged else 5.2)))
		_beacon_light.light_energy = lerpf(3.4 if not circuit_ok else 2.8, 5.8 if not circuit_ok else 4.6, pulse)
		if _mat_beacon_core != null:
			_mat_beacon_core.emission_energy_multiplier = lerpf(4.8, 9.6 if alarm_fast else 8.2, pulse)

	# 4. Live GameState-driven 3D gauge needles with high-frequency mechanical steam flutter
	var temp_norm: float = clampf(
		(GameState.core_temp - Sector84Types.AMBIENT_TEMP_C) / (Sector84Types.MELTDOWN_TEMP_C - Sector84Types.AMBIENT_TEMP_C),
		0.0,
		1.0
	)
	var cool_norm: float = clampf(GameState.cooling_mw / Sector84Types.MAX_RAIL_MW, 0.0, 1.0)

	for g_idx: int in range(_gauge_needles.size()):
		var entry: Dictionary = _gauge_needles[g_idx]
		var pivot: Node3D = entry["pivot"] as Node3D
		var kind: String = str(entry["kind"])
		var base_frac: float = float(entry["base_frac"])
		var dynamic_frac: float = base_frac
		if kind == "hp_steam":
			dynamic_frac = clampf(0.42 + temp_norm * 0.48, 0.08, 0.95) * _rpm_factor
		elif kind == "lp_vacuum":
			dynamic_frac = clampf(0.32 + cool_norm * 0.52, 0.10, 0.92)
		elif kind == "oil_press":
			dynamic_frac = clampf(0.62 * _rpm_factor + 0.14, 0.10, 0.88)
		elif kind == "h2_press":
			dynamic_frac = clampf(0.58 + temp_norm * 0.18, 0.20, 0.90)
		elif kind == "stator_temp":
			dynamic_frac = clampf(0.35 + temp_norm * 0.45, 0.15, 0.94)
		elif kind == "cond_temp":
			dynamic_frac = clampf(0.45 - cool_norm * 0.22 + temp_norm * 0.30, 0.12, 0.92)

		var jitter: float = (
			sin(_elapsed_time * 37.0 + float(g_idx) * 2.1) * 0.014
			+ cos(_elapsed_time * 73.0 + float(g_idx) * 3.7) * 0.008
		) * maxf(_rpm_factor, 0.25)
		var final_frac: float = clampf(dynamic_frac + jitter, 0.03, 0.97)
		# Sweep from +125 deg (left/min) clockwise to -125 deg (right/max) around local +Z face normal
		pivot.rotation_degrees.z = lerpf(125.0, -125.0, final_frac)


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode or _trip_collider == null:
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var ray_pos: Vector2 = mb.position
				if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
					ray_pos = get_viewport().get_visible_rect().size * 0.5
				if _raycast_hits_trip_lever(ray_pos):
					_begin_trip_drag()
					get_viewport().set_input_as_handled()
			elif not mb.pressed and _trip_dragging:
				_end_trip_drag()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _trip_dragging:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_trip_drag(mm.relative.y)
		get_viewport().set_input_as_handled()


func _raycast_hits_trip_lever(screen_pos: Vector2) -> bool:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or _trip_collider == null:
		return false
	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * 8.0
	# Query BOTH Layer 1 (World) & Layer 2 (ReactorControls) so solid casings properly occlude clicks!
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.get("collider") == _trip_collider


func _begin_trip_drag() -> void:
	if _trip_tween != null and _trip_tween.is_valid():
		_trip_tween.kill()
	_trip_dragging = true


func _update_trip_drag(rel_y: float) -> void:
	# Pulling mouse DOWN pulls the emergency trip lever forward/down into TRIP position (Visible & Captured!)
	var delta_norm: float = rel_y / LEVER_DRAG_PIXELS
	_trip_throw = clampf(_trip_throw + delta_norm, 0.0, 1.0)
	_apply_trip_lever_angle(_trip_throw)


func _end_trip_drag() -> void:
	_trip_dragging = false
	# Symmetric mechanical detent hysteresis: >= 0.72 to engage trip, <= 0.28 to reset once tripped
	var target_throw: float = 0.0
	if _trip_engaged:
		target_throw = 0.0 if _trip_throw <= 0.28 else 1.0
	else:
		target_throw = 1.0 if _trip_throw >= 0.72 else 0.0
	_trip_throw = target_throw
	_trip_engaged = target_throw > 0.5
	var target_deg: float = lerpf(LEVER_MIN_DEG, LEVER_MAX_DEG, target_throw)
	if _trip_pivot == null:
		return
	_trip_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_trip_tween.tween_property(_trip_pivot, "rotation_degrees:z", -target_deg, 0.18)


func _apply_trip_lever_angle(norm: float) -> void:
	if _trip_pivot != null:
		_trip_pivot.rotation_degrees.z = -lerpf(LEVER_MIN_DEG, LEVER_MAX_DEG, norm)


func _get_cyrillic_font() -> Font:
	if _cyrillic_font == null:
		_cyrillic_font = SystemFont.new()
		_cyrillic_font.font_names = PackedStringArray(["Bahnschrift", "Arial", "Segoe UI", "DejaVu Sans"])
		_cyrillic_font.font_weight = 700
	return _cyrillic_font


func _get_kremlin_font() -> Font:
	if _kremlin_font == null:
		_kremlin_font = load(PATH_KREMLIN_FONT) as Font
	return _kremlin_font


func _make_enamel_shader_mat(
	shader: Shader,
	diff_tex: Texture2D,
	nor_tex: Texture2D,
	arm_tex: Texture2D,
	rust_diff_tex: Texture2D,
	enamel_hex: String,
	rough: float,
	metal: float,
	chip: float,
	rust_patch: float,
	oil_min: float,
	oil_max: float,
	oil_str: float = 0.88,
	soot_str: float = 0.65
) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("enamel_color", Color(enamel_hex))
	mat.set_shader_parameter("primer_color", Color("#68251a"))
	mat.set_shader_parameter("rust_oxide_color", Color("#7c381f"))
	mat.set_shader_parameter("steel_color", Color("#9aa2a8"))
	mat.set_shader_parameter("oil_color", Color("#080a09"))
	mat.set_shader_parameter("base_roughness", rough)
	mat.set_shader_parameter("base_metallic", metal)
	mat.set_shader_parameter("rust_roughness", 0.90)
	mat.set_shader_parameter("oil_roughness", 0.08)
	mat.set_shader_parameter("soot_strength", soot_str)
	mat.set_shader_parameter("rust_patch_amount", rust_patch)
	mat.set_shader_parameter("uv_scale", 1.05)
	mat.set_shader_parameter("triplanar_sharpness", 8.0)
	mat.set_shader_parameter("diffuse_variation", 0.58)
	mat.set_shader_parameter("chip_amount", chip)
	mat.set_shader_parameter("oil_strength", oil_str)
	mat.set_shader_parameter("oil_height_min", oil_min)
	mat.set_shader_parameter("oil_height_max", oil_max)
	mat.set_shader_parameter("normal_strength", 2.15)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	mat.set_shader_parameter("rust_albedo_tex", rust_diff_tex)
	return mat


func _make_weathered_metal_mat(
	shader: Shader,
	mode: int,
	base_hex: String,
	sec_hex: String,
	uv_s: float,
	nrm_str: float,
	rough: float,
	metal: float,
	wear: float,
	diff_tex: Texture2D,
	nor_tex: Texture2D,
	arm_tex: Texture2D,
	kick_y_max: float = 1.62,
	soot_per: float = 4.0
) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("wear_mode", mode)
	mat.set_shader_parameter("base_color", Color(base_hex))
	mat.set_shader_parameter("secondary_color", Color(sec_hex))
	mat.set_shader_parameter("uv_scale", uv_s)
	mat.set_shader_parameter("triplanar_sharpness", 8.0)
	mat.set_shader_parameter("normal_strength", nrm_str)
	mat.set_shader_parameter("base_roughness", rough)
	mat.set_shader_parameter("base_metallic", metal)
	mat.set_shader_parameter("wear_amount", wear)
	mat.set_shader_parameter("kickplate_y_max", kick_y_max)
	mat.set_shader_parameter("soot_period_m", soot_per)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	return mat


func _make_triplanar_pbr_mat(
	tint_hex: String,
	uv_scale: float,
	metallic_val: float,
	roughness_val: float,
	nor_tex: Texture2D,
	normal_str: float,
	diff_tex: Texture2D = null,
	rough_tex: Texture2D = null,
	rough_chan: BaseMaterial3D.TextureChannel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN,
	ao_tex: Texture2D = null
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_triplanar_sharpness = 8.0
	mat.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	mat.albedo_color = Color(tint_hex)
	mat.albedo_texture = diff_tex
	mat.metallic = metallic_val
	mat.roughness = roughness_val
	if rough_tex != null:
		mat.roughness_texture = rough_tex
		mat.roughness_texture_channel = rough_chan
	if ao_tex != null:
		mat.ao_enabled = true
		mat.ao_texture = ao_tex
		mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	if nor_tex != null:
		mat.normal_enabled = true
		mat.normal_texture = nor_tex
		mat.normal_scale = normal_str
	return mat


func _init_materials() -> void:
	var enamel_shader: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var weathered_shader: Shader = load(PATH_WEATHERED_METAL_SHADER) as Shader
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D
	var green_nor: Texture2D = load(PATH_GREEN_NOR_GL) as Texture2D
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR_GL) as Texture2D
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D
	var blue_nor: Texture2D = load(PATH_BLUE_NOR_GL) as Texture2D
	var blue_arm: Texture2D = load(PATH_BLUE_ARM) as Texture2D
	var blue_rough: Texture2D = load(PATH_BLUE_ROUGH) as Texture2D
	var foil_diff: Texture2D = load(PATH_FOIL_DIFF) as Texture2D
	var foil_nor: Texture2D = load(PATH_FOIL_NOR_GL) as Texture2D
	var foil_rough: Texture2D = load(PATH_FOIL_ROUGH) as Texture2D

	# 1. Heavy Weathered Soviet Machinery Olive-Green (#374a34, peeling paint, real 2K rust & vertical oil leaks)
	_mat_soviet_olive = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#374a34", 0.38, 0.25, 0.76, 0.72, 1.40, 4.55, 0.92, 0.65)
	# 2. Contrasting Darker Olive-Teal (#16241f, weathered stiffening arches, ribs, caps & rounded H2 coolers)
	_mat_soviet_dark_olive = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#16241f", 0.48, 0.22, 0.70, 0.66, 1.40, 4.45, 0.88, 0.65)

	_mat_louver_recess = _make_triplanar_pbr_mat("#101214", 1.1, 0.65, 0.58, rusty_nor, 0.85)

	# 3-4. Pitted, Rust-Crusted & Grease-Caked Cast Iron & Forged Dark Steel (wear_mode = 3)
	_mat_cast_iron = _make_weathered_metal_mat(weathered_shader, 3, "#2e3338", "#5a2815", 1.05, 1.85, 0.56, 0.76, 0.86, rusty_diff, rusty_nor, rusty_arm, 1.85, 4.0)
	_mat_dark_steel = _make_weathered_metal_mat(weathered_shader, 3, "#23282d", "#4d2212", 0.95, 1.65, 0.52, 0.80, 0.82, rusty_diff, rusty_nor, rusty_arm, 1.85, 4.0)

	# 5. Bright Machined Rotor Steel (#b8c2c7, metallic=0.96, roughness=0.16)
	_mat_polished_steel = _make_triplanar_pbr_mat("#b8c2c7", 1.25, 0.96, 0.16, blue_nor, 0.32, null, blue_rough, BaseMaterial3D.TEXTURE_CHANNEL_RED)

	# 6. Heat-Discolored & Soot-Stained Corrugated Metallic Aluminum Thermal Lagging
	_mat_thermal_foil = _make_weathered_metal_mat(weathered_shader, 2, "#cfd6da", "#161718", 0.90, 1.45, 0.36, 0.84, 0.78, foil_diff, foil_nor, foil_rough, 1.62, 4.0)

	# 7-9. Oxidized Copper (#b85d32), Heavily Aged/Grimy Brass (#88662a), Weathered Matte Aluminum (#86887f)
	_mat_copper_bus = _make_triplanar_pbr_mat("#b85d32", 1.15, 0.92, 0.28, blue_nor, 0.70, null, blue_arm, BaseMaterial3D.TEXTURE_CHANNEL_GREEN, blue_arm)
	_mat_brass = _make_triplanar_pbr_mat("#88662a", 1.25, 0.78, 0.50, rusty_nor, 1.05, null, rusty_arm, BaseMaterial3D.TEXTURE_CHANNEL_GREEN, rusty_arm)
	_mat_aluminum_plaque = _make_triplanar_pbr_mat("#86887f", 1.40, 0.36, 0.58, blue_nor, 0.65, null, blue_arm, BaseMaterial3D.TEXTURE_CHANNEL_GREEN, blue_arm)
	# Dark etched/anodized steel face for the 45-deg Fore Lectern nameplate (eliminates grazing specular washout!)
	_mat_lectern_etched_steel = _make_triplanar_pbr_mat("#1a201e", 1.60, 0.26, 0.80, blue_nor, 0.42, null, blue_arm, BaseMaterial3D.TEXTURE_CHANNEL_GREEN, blue_arm)
	_mat_lectern_etched_steel.metallic_specular = 0.14

	# 10. Glazed Brown Porcelain Ceramic Standoffs (roughness=0.14)
	_mat_ceramic = _make_triplanar_pbr_mat("#5c311e", 1.50, 0.04, 0.14, blue_nor, 0.16)
	_mat_ceramic.metallic_specular = 0.65

	# 11-12. Weathered Oxide-Red (#6b1d17) & Hand-Worn Chipped Hazard Ochre (#9e6e14)
	_mat_alarm_red = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#6b1d17", 0.42, 0.24, 0.74, 0.64, 1.40, 4.55, 0.80, 0.62)
	_mat_hazard_yellow = _make_weathered_metal_mat(weathered_shader, 0, "#9e6e14", "#3c1e15", 0.85, 1.25, 0.86, 0.08, 0.15, green_diff, green_nor, green_arm, 1.62, 4.0)

	_mat_bakelite = _make_triplanar_pbr_mat("#141414", 1.4, 0.06, 0.26, blue_nor, 0.20)
	# Matte dark pitted cast-iron/steel tachometer boss face (prevents crimson beacon grazing-angle glare)
	_mat_tach_boss_face = _make_triplanar_pbr_mat("#1c2022", 1.2, 0.32, 0.88, rusty_nor, 1.15, null, rusty_arm, BaseMaterial3D.TEXTURE_CHANNEL_GREEN, rusty_arm)
	_mat_tach_boss_face.metallic_specular = 0.08

	_mat_fresnel_glass = StandardMaterial3D.new()
	_mat_fresnel_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_fresnel_glass.albedo_color = Color(1.0, 0.14, 0.14, 0.54)
	_mat_fresnel_glass.roughness = 0.12
	_mat_fresnel_glass.metallic = 0.08
	_mat_fresnel_glass.emission_enabled = true
	_mat_fresnel_glass.emission = Sector84Types.COLOR_ALARM_RED
	_mat_fresnel_glass.emission_energy_multiplier = 2.4

	_mat_beacon_core = StandardMaterial3D.new()
	_mat_beacon_core.albedo_color = Color("#ff5555")
	_mat_beacon_core.roughness = 0.15
	_mat_beacon_core.emission_enabled = true
	_mat_beacon_core.emission = Sector84Types.COLOR_ALARM_RED
	_mat_beacon_core.emission_energy_multiplier = 6.8

	_mat_gauge_glass = StandardMaterial3D.new()
	_mat_gauge_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_gauge_glass.albedo_color = Color(0.92, 0.96, 0.94, 0.08)
	_mat_gauge_glass.roughness = 0.06
	_mat_gauge_glass.metallic = 0.08


func _instance_cad_glb() -> void:
	var packed: PackedScene = load(PATH_TURBINE_GLB) as PackedScene
	if packed == null:
		push_error("[K500MainTurbine3D] Failed to load %s" % PATH_TURBINE_GLB)
		return

	var inst: Node3D = packed.instantiate() as Node3D
	inst.name = "K500TurbogeneratorGLB"
	add_child(inst)
	_apply_pbr_overrides_and_bind_kinematics(inst)


func _apply_pbr_overrides_and_bind_kinematics(node: Node) -> void:
	if node is Node3D:
		var n3: Node3D = node as Node3D
		if n3.name == "K500_RotatingRotor":
			_rotor_node = n3
		elif n3.name.begins_with("BearingCap_") and not n3.name.contains("Bolt") and not n3.name.contains("TempBoss"):
			_bearing_caps.append(n3)
			_bearing_cap_base_pos.append(n3.position)

	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var node_name: String = mi.name
			var sc: int = mi.mesh.get_surface_count()
			for si: int in range(sc):
				var surf_mat: Material = mi.mesh.surface_get_material(si)
				var surf_name: String = surf_mat.resource_name.to_lower() if surf_mat != null else ""
				var override_mat: Material = _resolve_k500_node_material(node_name, surf_name)
				if override_mat != null:
					mi.set_surface_override_material(si, override_mat)

	for child: Node in node.get_children():
		_apply_pbr_overrides_and_bind_kinematics(child)


func _resolve_k500_node_material(node_name: String, surf_mat_name: String) -> Material:
	if node_name.contains("LouverRecess") or node_name.contains("CoolerGrilleBack"):
		return _mat_louver_recess
	if node_name.contains("LouverBlade") or node_name.contains("H2CoolerFin"):
		return _mat_dark_steel
	if (
		node_name.contains("ValveStem")
		or node_name.contains("OilPipe")
		or node_name.contains("Rivet")
		or node_name.contains("SightGlass")
		or node_name.contains("HatchClampBar")
		or node_name.contains("LecternBrassTrim")
		or node_name.contains("EastPlaqueFrame")
		or node_name.contains("Exciter_NoseBolt")
		or node_name.contains("Exciter_TachBezel")
		or node_name.contains("Exciter_TachBolt")
		or node_name.contains("Exciter_TachCenterCap")
		or node_name.contains("Exciter_PortholeBezel")
		or node_name.contains("H2CoolerBolt")
		or node_name.contains("H2CoolerBleed")
		or node_name.contains("ConduitFlange")
	):
		return _mat_brass
	if node_name.contains("Fore_NameplateAlumPlate") or node_name.contains("NameplateAlumPlate"):
		return _mat_lectern_etched_steel
	if (
		node_name.contains("StiffenerRib")
		or node_name.contains("StiffeningArch")
		or node_name.contains("Exciter_StiffBand")
		or node_name.contains("Exciter_NoseRib")
		or node_name.contains("Exciter_NoseCollarFlange")
		or node_name.contains("Exciter_LouverTrim")
		or node_name.contains("Exciter_TopConduitDome")
		or node_name.contains("BearingCapArch")
		or node_name.contains("H2CoolerDrum")
		or node_name.contains("H2CoolerDome")
		or node_name.contains("LowerExhaustSkirt")
		or node_name.contains("ThrustDome")
		or node_name.contains("HP_ForgedBand")
	):
		return _mat_soviet_dark_olive
	if (
		node_name.contains("Exciter_BarrelCowl")
		or node_name.contains("Exciter_NoseDome")
		or node_name.contains("Generator_StatorBarrel")
		or node_name.contains("UpperArchedHood")
		or node_name.contains("HP_ForgedBarrel")
		or node_name.contains("HatchLid")
		or node_name.contains("BarringMotor")
	):
		return _mat_soviet_olive
	if (
		node_name.contains("SplitFlangeLower")
		or node_name.contains("CrownSpine")
		or node_name.contains("BearingPedestal")
		or node_name.contains("EndShield")
		or node_name.contains("LowerCradle")
		or node_name.contains("LowerExhaustCradle")
		or node_name.contains("ThrustPedestal")
		or node_name.contains("SkirtGusset")
		or node_name.contains("BaseGusset")
		or node_name.contains("Trunnion")
		or node_name.contains("ValveChest")
		or node_name.contains("ShaftGland")
		or node_name.contains("SaddleCradle")
		or node_name.contains("Bedplate")
		or node_name.contains("LecternTray")
	):
		return _mat_cast_iron
	if surf_mat_name != "":
		return _resolve_pbr_slot(surf_mat_name)
	return null


func _resolve_pbr_slot(mat_name: String) -> Material:
	if mat_name.contains("louver_recess"):
		return _mat_louver_recess
	if mat_name.contains("soviet_dark_olive"):
		return _mat_soviet_dark_olive
	if mat_name.contains("soviet_olive"):
		return _mat_soviet_olive
	if mat_name.contains("cast_iron"):
		return _mat_cast_iron
	if mat_name.contains("dark_steel"):
		return _mat_dark_steel
	if mat_name.contains("polished_steel"):
		return _mat_polished_steel
	if mat_name.contains("thermal_foil"):
		return _mat_thermal_foil
	if mat_name.contains("copper_bus"):
		return _mat_copper_bus
	if mat_name.contains("brass"):
		return _mat_brass
	if mat_name.contains("ceramic"):
		return _mat_ceramic
	if mat_name.contains("alarm_red"):
		return _mat_alarm_red
	if mat_name.contains("hazard_yellow"):
		return _mat_hazard_yellow
	if mat_name.contains("aluminum_plaque"):
		return _mat_lectern_etched_steel
	if mat_name.contains("bakelite"):
		return _mat_tach_boss_face
	return _mat_dark_steel


func _build_multimesh_flange_bolts() -> void:
	var bolts_root: Node3D = Node3D.new()
	bolts_root.name = "M48HexBoltFasteners"
	add_child(bolts_root)

	var flange_bolt_xf: Array[Transform3D] = []
	var washer_xf: Array[Transform3D] = []
	var anchor_bolt_xf: Array[Transform3D] = []

	# 1. LP-1 (ЦНД-1) Horizontal Split-Flange M48 Hex-Bolt Rows (top at Y = 1.66, ledge X = ±1.98 -> clears arches at ±1.89!)
	for side_s: float in [-1.0, 1.0]:
		var bx: float = side_s * 1.98
		for i: int in range(18):
			var bz: float = lerpf(-1.28, 2.98, float(i) / 17.0)
			flange_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(bx, 1.715, bz)))
			washer_xf.append(Transform3D(Basis.IDENTITY, Vector3(bx, 1.670, bz)))

	# 2. LP-2 (ЦНД-2) Horizontal Split-Flange M48 Hex-Bolt Rows (top at Y = 1.66, ledge X = ±1.98 -> clears arches at ±1.89!)
	for side_s: float in [-1.0, 1.0]:
		var bx: float = side_s * 1.98
		for i: int in range(18):
			var bz: float = lerpf(-11.78, -7.52, float(i) / 17.0)
			flange_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(bx, 1.715, bz)))
			washer_xf.append(Transform3D(Basis.IDENTITY, Vector3(bx, 1.670, bz)))

	# 3. HP Cylinder (ЦВД) Extra-Dense M56 Split-Flange Bolt Rows (skip horizontal steam valve crossover necks!)
	for side_s: float in [-1.0, 1.0]:
		var bx: float = side_s * 1.44
		for i: int in range(18):
			var bz: float = lerpf(-6.02, -2.78, float(i) / 17.0)
			if absf(bz + 3.60) < 0.30 or absf(bz + 5.20) < 0.30:
				continue
			flange_bolt_xf.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.12, 1.18, 1.12)), Vector3(bx, 1.745, bz)))
			washer_xf.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.12, 1.0, 1.12)), Vector3(bx, 1.690, bz)))

	# 4. Generator Stator Mid-Flange Bolts (only on exposed flange bays outside H2 cooler boxes!)
	for side_s: float in [-1.0, 1.0]:
		var bx: float = side_s * 1.57
		for i: int in range(18):
			var bz: float = lerpf(4.80, 8.85, float(i) / 17.0)
			if (bz >= 5.20 and bz <= 6.40) or (bz >= 7.25 and bz <= 8.45):
				continue
			flange_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(bx, 1.315, bz)))
			washer_xf.append(Transform3D(Basis.IDENTITY, Vector3(bx, 1.270, bz)))

	# 5. Continuous Bedplate Outer Anchor Studs grounded flush on widened outer flange at X = ±1.94 (clears LP skirts ±1.86!)
	for side_s: float in [-1.0, 1.0]:
		var ax: float = side_s * 1.94
		for i: int in range(36):
			var az: float = lerpf(-12.95, 11.75, float(i) / 35.0)
			# Skip HP steam inlet valve floor collars, busbar floor collars, and East trip pedestal footprint
			if absf(az + 3.60) < 0.42 or absf(az + 5.20) < 0.42:
				continue
			if absf(az - STATOR_CENTER_Z) < 0.42:
				continue
			if side_s > 0.0 and absf(az - TRIP_LEVER_POS.z) < 0.32:
				continue
			anchor_bolt_xf.append(Transform3D(Basis.IDENTITY, Vector3(ax, 0.115, az)))

	_spawn_mm_cyls(bolts_root, "SplitFlangeM48HexBoltsMM", 0.044, 0.11, flange_bolt_xf, _mat_polished_steel, 6)
	_spawn_mm_cyls(bolts_root, "SplitFlangeWashersMM", 0.062, 0.022, washer_xf, _mat_cast_iron, 12)
	_spawn_mm_cyls(bolts_root, "BedplateAnchorStudsMM", 0.036, 0.085, anchor_bolt_xf, _mat_brass, 6)
	_bolt_count = flange_bolt_xf.size() + anchor_bolt_xf.size()


func _build_riveted_nameplates() -> void:
	var plates_root: Node3D = Node3D.new()
	plates_root.name = "RivetedAluminumNameplates"
	add_child(plates_root)

	var kremlin: Font = _get_kremlin_font()
	var cyrillic: Font = _get_cyrillic_font()

	# 1. Offset 45-deg Angled Lectern Aluminum Nameplate (flush 4mm proud of Fore_NameplateAlumPlate at local Z = +0.038!)
	var lectern_mount: Node3D = Node3D.new()
	lectern_mount.name = "ForeLecternLabelMount"
	lectern_mount.position = Vector3(1.55, 0.0, 12.65)
	lectern_mount.rotation_degrees = Vector3(0.0, -24.0, 0.0)
	lectern_mount.scale = Vector3.ONE
	plates_root.add_child(lectern_mount)

	var lectern_face: Node3D = Node3D.new()
	lectern_face.name = "ForeLecternFaceMount"
	lectern_face.position = Vector3(0.0, 0.94, 0.0)
	lectern_face.rotation_degrees = Vector3(-45.0, 0.0, 0.0)
	lectern_face.scale = Vector3.ONE
	lectern_mount.add_child(lectern_face)

	var fore_cyr: Label3D = Label3D.new()
	fore_cyr.name = "ForePlaqueCyrillicTitle"
	fore_cyr.text = "ТУРБОАГРЕГАТ К-500-65/3000 • ТВВ-500"
	fore_cyr.font = cyrillic
	fore_cyr.font_size = 44
	fore_cyr.pixel_size = 0.00096
	fore_cyr.modulate = Color("#efe2c2")
	fore_cyr.outline_size = 3
	fore_cyr.outline_modulate = Color("#0a0c0b")
	fore_cyr.double_sided = false
	fore_cyr.shaded = true
	fore_cyr.render_priority = 1
	fore_cyr.scale = Vector3.ONE
	fore_cyr.rotation_degrees = Vector3.ZERO
	fore_cyr.position = Vector3(0.0, 0.044, 0.042)
	lectern_face.add_child(fore_cyr)

	var fore_sub: Label3D = Label3D.new()
	fore_sub.name = "ForePlaqueSpecLine"
	fore_sub.text = "ВОЗБУДИТЕЛЬ СТВ-500 • 500 МВт • 3000 ОБ/МИН • СССР 1984"
	fore_sub.font = cyrillic
	fore_sub.font_size = 27
	fore_sub.pixel_size = 0.00085
	fore_sub.modulate = Color("#d2be8e")
	fore_sub.outline_size = 2
	fore_sub.outline_modulate = Color("#0a0c0b")
	fore_sub.double_sided = false
	fore_sub.shaded = true
	fore_sub.render_priority = 1
	fore_sub.scale = Vector3.ONE
	fore_sub.rotation_degrees = Vector3.ZERO
	fore_sub.position = Vector3(0.0, -0.052, 0.042)
	lectern_face.add_child(fore_sub)

	# 2. East-Flank Generator Stator Inspection Nameplate (flush 4mm proud of 0.88m Generator_EastPlaquePlate!)
	var east_top: Label3D = Label3D.new()
	east_top.name = "EastPlaqueKremlinHeader"
	east_top.text = "K-500-65/3000  -  UNIT 1"
	east_top.font = kremlin
	east_top.font_size = 42
	east_top.pixel_size = 0.00105
	east_top.modulate = Color("#efe2c2")
	east_top.outline_size = 3
	east_top.outline_modulate = Color("#0a0c0b")
	east_top.double_sided = false
	east_top.shaded = true
	east_top.position = Vector3(1.509, 1.80, STATOR_CENTER_Z)
	east_top.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	plates_root.add_child(east_top)

	var east_cyr: Label3D = Label3D.new()
	east_cyr.name = "EastPlaqueCyrillicTitle"
	east_cyr.text = "ТУРБОАГРЕГАТ К-500-65/3000 — № 1"
	east_cyr.font = cyrillic
	east_cyr.font_size = 36
	east_cyr.pixel_size = 0.00102
	east_cyr.modulate = Color("#d2be8e")
	east_cyr.outline_size = 2
	east_cyr.outline_modulate = Color("#0a0c0b")
	east_cyr.double_sided = false
	east_cyr.shaded = true
	east_cyr.position = Vector3(1.509, 1.66, STATOR_CENTER_Z)
	east_cyr.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	plates_root.add_child(east_cyr)


func _build_caged_crimson_beacon() -> void:
	var beacon: Node3D = Node3D.new()
	beacon.name = "CagedCrimsonWarningBeacon"
	beacon.position = BEACON_MOUNT_POS
	add_child(beacon)

	# Bolted cast-iron mounting base flange + Bakelite collar drum
	_add_cyl(beacon, "BeaconMountFlange", 0.24, 0.08, Vector3(0.0, 0.04, 0.0), _mat_cast_iron, Vector3.ZERO, 18)
	_add_cyl(beacon, "BeaconBakeliteCollar", 0.19, 0.16, Vector3(0.0, 0.16, 0.0), _mat_bakelite, Vector3.ZERO, 20)

	# 6 Anchor bolts around flange base
	for i: int in range(6):
		var a: float = TAU * float(i) / 6.0
		_add_cyl(beacon, "BeaconBaseBolt_%d" % i, 0.018, 0.045, Vector3(cos(a) * 0.21, 0.08, sin(a) * 0.21), _mat_brass, Vector3.ZERO, 6)

	# Internal Rotating Reflector Core + Bulb (spins inside Fresnel glass dome!)
	_beacon_rotor = Node3D.new()
	_beacon_rotor.name = "BeaconReflectorRotor"
	_beacon_rotor.position = Vector3(0.0, 0.38, 0.0)
	beacon.add_child(_beacon_rotor)

	_add_cyl(_beacon_rotor, "BeaconBulbCore", 0.072, 0.22, Vector3.ZERO, _mat_beacon_core, Vector3.ZERO, 16)
	# Physical curved parabolic reflector backing scoop + twin cheek fins focusing the rotating crimson beam
	_add_box(_beacon_rotor, "BeaconReflectorBack", Vector3(0.145, 0.21, 0.022), Vector3(0.0, 0.0, 0.068), _mat_polished_steel)
	_add_box(_beacon_rotor, "BeaconReflectorWingL", Vector3(0.020, 0.21, 0.085), Vector3(-0.078, 0.0, 0.036), _mat_polished_steel, Vector3(0.0, 26.0, 0.0))
	_add_box(_beacon_rotor, "BeaconReflectorWingR", Vector3(0.020, 0.21, 0.085), Vector3(0.078, 0.0, 0.036), _mat_polished_steel, Vector3(0.0, -26.0, 0.0))

	var beacon_spot: SpotLight3D = SpotLight3D.new()
	beacon_spot.name = "K500CrimsonBeaconSweepSpot"
	beacon_spot.light_color = Sector84Types.COLOR_ALARM_RED
	beacon_spot.light_energy = 24.0
	beacon_spot.spot_range = 19.0
	beacon_spot.spot_angle = 26.0
	beacon_spot.spot_attenuation = 1.35
	beacon_spot.light_specular = 2.6
	beacon_spot.light_volumetric_fog_energy = 0.55
	beacon_spot.shadow_enabled = false
	beacon_spot.rotation_degrees = Vector3(8.0, 0.0, 0.0)
	_beacon_rotor.add_child(beacon_spot)

	# Translucent Crimson Fresnel Glass Dome + 5 Moulded Glass Fresnel Rings
	_add_cyl(beacon, "BeaconFresnelDome", 0.155, 0.34, Vector3(0.0, 0.40, 0.0), _mat_fresnel_glass, Vector3.ZERO, 22)
	var dome_cap: MeshInstance3D = MeshInstance3D.new()
	dome_cap.name = "BeaconFresnelCrown"
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.155
	sm.height = 0.20
	sm.radial_segments = 20
	sm.rings = 10
	dome_cap.mesh = sm
	dome_cap.material_override = _mat_fresnel_glass
	dome_cap.position = Vector3(0.0, 0.56, 0.0)
	beacon.add_child(dome_cap)

	for ri: int in range(5):
		var ry: float = 0.27 + float(ri) * 0.068
		var torus_mi: MeshInstance3D = MeshInstance3D.new()
		torus_mi.name = "BeaconFresnelRing_%d" % ri
		var tm: TorusMesh = TorusMesh.new()
		tm.inner_radius = 0.148
		tm.outer_radius = 0.168
		tm.rings = 20
		tm.ring_segments = 8
		torus_mi.mesh = tm
		torus_mi.material_override = _mat_fresnel_glass
		torus_mi.position = Vector3(0.0, ry, 0.0)
		beacon.add_child(torus_mi)

	# Heavy Welded Steel Wire-Guard Cage (8 vertical ribs + 2 horizontal rings + bolted top cap)
	for wi: int in range(8):
		var ang: float = TAU * float(wi) / 8.0
		_add_cyl(
			beacon,
			"BeaconCageBar_%d" % wi,
			0.011,
			0.48,
			Vector3(cos(ang) * 0.205, 0.44, sin(ang) * 0.205),
			_mat_dark_steel,
			Vector3.ZERO,
			8
		)
	for hi: int in range(2):
		var hy: float = 0.36 + float(hi) * 0.20
		var hoop_mi: MeshInstance3D = MeshInstance3D.new()
		hoop_mi.name = "BeaconCageHoop_%d" % hi
		var htm: TorusMesh = TorusMesh.new()
		htm.inner_radius = 0.194
		htm.outer_radius = 0.218
		htm.rings = 20
		htm.ring_segments = 8
		hoop_mi.mesh = htm
		hoop_mi.material_override = _mat_dark_steel
		hoop_mi.position = Vector3(0.0, hy, 0.0)
		beacon.add_child(hoop_mi)

	_add_cyl(beacon, "BeaconCageTopCap", 0.215, 0.035, Vector3(0.0, 0.69, 0.0), _mat_cast_iron, Vector3.ZERO, 16)
	_add_cyl(beacon, "BeaconCageCapNut", 0.045, 0.045, Vector3(0.0, 0.725, 0.0), _mat_brass, Vector3.ZERO, 6)

	# Surgical Tight Crimson OmniLight3D confined close to beacon housing (zero hall-wide red wash!)
	_beacon_light = OmniLight3D.new()
	_beacon_light.name = "K500CrimsonBeaconLight"
	_beacon_light.position = Vector3(0.0, 0.48, 0.0)
	_beacon_light.light_color = Sector84Types.COLOR_ALARM_RED
	_beacon_light.light_energy = 3.2
	_beacon_light.omni_range = 5.4
	_beacon_light.omni_attenuation = 2.15
	_beacon_light.light_specular = 2.4
	_beacon_light.light_volumetric_fog_energy = 0.85
	_beacon_light.shadow_enabled = false
	beacon.add_child(_beacon_light)


func _build_twin_manifold_gauge_trees() -> void:
	var trees_root: Node3D = Node3D.new()
	trees_root.name = "TwinVerticalManifoldTrees"
	add_child(trees_root)

	# Tree #1 (Fore-East Generator / Oil Tree clamped to East Railing at X=+3.10, Z=+4.86 -> floor chase into flat Stator Cradle X=+1.56!)
	var tree1_specs: Array[Dictionary] = [
		{"title": "H2 PRESS", "unit": "МПа", "kind": "h2_press", "base": 0.62, "red_start": 0.78},
		{"title": "OIL BAR", "unit": "МПа", "kind": "oil_press", "base": 0.74, "red_start": 0.85},
		{"title": "STATOR C", "unit": "°C", "kind": "stator_temp", "base": 0.48, "red_start": 0.72},
	]
	_build_single_manifold_tree(
		trees_root,
		"ManifoldTree_GeneratorOil",
		Vector3(3.10, 0.0, 4.86),
		1.56,
		0.0,
		"МАН. ГЕНЕРАТОРА №1",
		tree1_specs
	)

	# Tree #2 (Mid-East Steam / Vacuum Tree clamped to East Railing at X=+3.10, Z=+1.18 -> floor chase into tapered LP-1 Skirt!)
	# Z=+1.18 sits cleanly between LP1_SkirtGusset_E_2 (Z=0.89) and LP1_HatchCollar_E_1 (Z=1.47)!
	var tree2_specs: Array[Dictionary] = [
		{"title": "HP STEAM", "unit": "МПа", "kind": "hp_steam", "base": 0.56, "red_start": 0.74},
		{"title": "LP VACUUM", "unit": "кПа", "kind": "lp_vacuum", "base": 0.66, "red_start": 0.80},
		{"title": "CONDENS C", "unit": "°C", "kind": "cond_temp", "base": 0.44, "red_start": 0.75},
	]
	_build_single_manifold_tree(
		trees_root,
		"ManifoldTree_SteamVacuum",
		Vector3(3.10, 0.0, 1.18),
		1.86,
		0.10,
		"МАН. ПАРА ЦВД / ЦНД",
		tree2_specs
	)


func _build_single_manifold_tree(
	parent: Node3D,
	tree_name: String,
	tree_pos: Vector3,
	casing_base_x: float,
	casing_taper_per_m: float,
	plaque_title: String,
	gauge_specs: Array[Dictionary]
) -> void:
	var tree: Node3D = Node3D.new()
	tree.name = tree_name
	tree.position = tree_pos
	parent.add_child(tree)

	# Grounded cast-iron anchor flange base + 4 brass bolts (tucked flush beside East Safety Railing!)
	_add_cyl(tree, "BaseFlange", 0.14, 0.055, Vector3(0.0, 0.0275, 0.0), _mat_cast_iron, Vector3.ZERO, 16)
	for bi: int in range(4):
		var a: float = PI * 0.25 + TAU * float(bi) / 4.0
		_add_cyl(tree, "BaseBolt_%d" % bi, 0.015, 0.04, Vector3(cos(a) * 0.105, 0.06, sin(a) * 0.105), _mat_brass, Vector3.ZERO, 6)

	# Vertical steel manifold header riser + end cap (rises to Y=2.22 so gauge panel sits cleanly above Y=1.06 rail!)
	_add_cyl(tree, "VerticalHeaderPipe", 0.038, 2.16, Vector3(0.0, 1.10, 0.0), _mat_dark_steel, Vector3.ZERO, 14)
	_add_cyl(tree, "HeaderTopCap", 0.054, 0.05, Vector3(0.0, 2.20, 0.0), _mat_cast_iron, Vector3.ZERO, 14)

	# Compact bolted U-bolt structural clamps tying tree directly into East Safety Railing (X = PERIMETER_RAIL_X, zero aisle obstruction!)
	var rail_dx: float = PERIMETER_RAIL_X - tree_pos.x
	for brace_y: float in [0.56, 1.06]:
		_add_cyl(
			tree,
			"RailTieBrace_%d" % int(brace_y * 100.0),
			0.020,
			rail_dx,
			Vector3(rail_dx * 0.5, brace_y, 0.0),
			_mat_dark_steel,
			Vector3(0.0, 0.0, 90.0),
			10
		)
		_add_box(tree, "RailClamp_%d" % int(brace_y * 100.0), Vector3(0.075, 0.07, 0.09), Vector3(rail_dx, brace_y, 0.0), _mat_cast_iron)

	# Flush Walk-Over Armored Floor Pipe-Chase across the walkway (stops flush at Bedplate outer flange X = +2.00!)
	# Keeps the entire East operator walkway 100% passable with zero waist-high pipes blocking foot traffic!
	var chase_start_x: float = tree_pos.x - 0.05
	var chase_end_x: float = 2.00
	var chase_span: float = chase_start_x - chase_end_x
	var chase_center_local_x: float = (chase_start_x + chase_end_x) * 0.5 - tree_pos.x
	_add_box(
		tree,
		"FloorImpulseChaseCover",
		Vector3(chase_span, 0.030, 0.22),
		Vector3(chase_center_local_x, 0.015, 0.0),
		_mat_cast_iron
	)
	_add_box(
		tree,
		"FloorImpulseChaseStripeN",
		Vector3(chase_span, 0.032, 0.026),
		Vector3(chase_center_local_x, 0.016, -0.105),
		_mat_hazard_yellow
	)
	_add_box(
		tree,
		"FloorImpulseChaseStripeS",
		Vector3(chase_span, 0.032, 0.026),
		Vector3(chase_center_local_x, 0.016, 0.105),
		_mat_hazard_yellow
	)

	for pi: int in range(3):
		var z_off: float = float(pi - 1) * 0.055
		var union_y: float = 0.44 + float(pi) * 0.28
		# Exact casing wall X at union_y (accounts for tapered LP-1 exhaust skirt so unions sit 100% flush!)
		var wall_x: float = casing_base_x - casing_taper_per_m * maxf(0.0, union_y - 0.24)
		var wall_local_x: float = wall_x - tree_pos.x
		var riser_local_x: float = maxf(wall_local_x + 0.065, 1.93 - tree_pos.x)

		# 1. Vertical brass drop tube bundled tightly beside tree header + red isolation valve right on tree
		_add_cyl(tree, "TreeDropTube_%d" % pi, 0.012, 1.18, Vector3(-0.048, 0.61, z_off), _mat_brass, Vector3.ZERO, 8)
		var valve_y: float = 0.72 + float(pi) * 0.16
		_add_cyl(tree, "IsoValveBody_%d" % pi, 0.026, 0.05, Vector3(-0.065, valve_y, z_off), _mat_brass, Vector3.ZERO, 10)
		_add_cyl(tree, "IsoValveWheel_%d" % pi, 0.042, 0.016, Vector3(-0.065, valve_y, z_off + 0.052), _mat_alarm_red, Vector3(90.0, 0.0, 0.0), 12)

		# 2. Horizontal brass tube running through floor chase to bedplate flange
		var run_len: float = absf(riser_local_x + 0.048)
		_add_cyl(
			tree,
			"DeckImpulseTube_%d" % pi,
			0.012,
			run_len,
			Vector3((riser_local_x - 0.048) * 0.5, 0.024, z_off),
			_mat_brass,
			Vector3(0.0, 0.0, 90.0),
			8
		)

		# 3. Vertical brass riser climbing cleanly from bedplate flange + horizontal stub into cast-iron wall union flange
		_add_cyl(tree, "CasingRiserTube_%d" % pi, 0.012, union_y, Vector3(riser_local_x, union_y * 0.5 + 0.012, z_off), _mat_brass, Vector3.ZERO, 8)
		var stub_len: float = maxf(0.06, riser_local_x - wall_local_x)
		_add_cyl(
			tree,
			"CasingUnionStub_%d" % pi,
			0.012,
			stub_len,
			Vector3((riser_local_x + wall_local_x) * 0.5, union_y, z_off),
			_mat_brass,
			Vector3(0.0, 0.0, 90.0),
			8
		)
		_add_cyl(
			tree,
			"ImpulseWallUnion_%d" % pi,
			0.036,
			0.036,
			Vector3(wall_local_x + 0.012, union_y, z_off),
			_mat_cast_iron,
			Vector3(0.0, 0.0, 90.0),
			10
		)

	# Heavy Steel Gauge Backing Panel at Eye Level (Y = 1.19..2.17 -> cleanly clears Y=1.06 rail, angled toward South-East operator approach!)
	var panel_pivot: Node3D = Node3D.new()
	panel_pivot.name = "GaugeBackingFrame"
	panel_pivot.position = Vector3(0.02, 1.68, 0.0)
	panel_pivot.rotation_degrees = Vector3(0.0, 22.0, 0.0)  # +Z local faces South-South-East toward approaching operator & cameras!
	tree.add_child(panel_pivot)

	_add_box(panel_pivot, "BackingSteelPlate", Vector3(0.46, 0.98, 0.055), Vector3(0.0, 0.0, 0.0), _mat_soviet_dark_olive)
	_add_box(panel_pivot, "BackingBorderTop", Vector3(0.48, 0.035, 0.07), Vector3(0.0, 0.49, 0.0), _mat_hazard_yellow)
	_add_box(panel_pivot, "BackingBorderBot", Vector3(0.48, 0.035, 0.07), Vector3(0.0, -0.49, 0.0), _mat_hazard_yellow)

	# Riveted Aluminum Tree ID Tag Plate flush on top of backing panel (ZERO floating text!)
	_add_box(panel_pivot, "TreePlaquePlate", Vector3(0.40, 0.11, 0.014), Vector3(0.0, 0.40, 0.034), _mat_aluminum_plaque)
	var tag_lbl: Label3D = Label3D.new()
	tag_lbl.name = "TreePlaqueLabel"
	tag_lbl.text = plaque_title
	tag_lbl.font = _get_cyrillic_font()
	tag_lbl.font_size = 24
	tag_lbl.pixel_size = 0.00105
	tag_lbl.modulate = Sector84Types.COLOR_BAKELITE_BLACK
	tag_lbl.outline_size = 0
	tag_lbl.position = Vector3(0.0, 0.40, 0.045)
	panel_pivot.add_child(tag_lbl)

	# Mount 3 Cylindrical 3D Soviet Analog Gauges vertically down the steel backing panel
	for gi: int in range(gauge_specs.size()):
		var spec: Dictionary = gauge_specs[gi]
		var gy: float = 0.21 - float(gi) * 0.295
		_build_cylindrical_gauge(
			panel_pivot,
			"Gauge_%d" % gi,
			Vector3(0.0, gy, 0.030),
			str(spec["title"]),
			str(spec["unit"]),
			str(spec["kind"]),
			float(spec["base"]),
			float(spec["red_start"])
		)


func _build_cylindrical_gauge(
	parent: Node3D,
	gauge_name: String,
	local_pos: Vector3,
	title: String,
	unit_text: String,
	kind: String,
	base_frac: float,
	red_start: float
) -> void:
	var g: Node3D = Node3D.new()
	g.name = gauge_name
	g.position = local_pos
	parent.add_child(g)

	# Heavy Bakelite black cylindrical drum (front cap ends cleanly at Z = 0.052 -> dial sits proud in front!)
	_add_cyl(g, "DrumBody", 0.114, 0.052, Vector3(0.0, 0.0, 0.026), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 24)
	var bezel: MeshInstance3D = MeshInstance3D.new()
	bezel.name = "BrassBezelRing"
	var btm: TorusMesh = TorusMesh.new()
	btm.inner_radius = 0.098
	btm.outer_radius = 0.120
	btm.rings = 24
	btm.ring_segments = 8
	bezel.mesh = btm
	bezel.material_override = _mat_brass
	bezel.position = Vector3(0.0, 0.0, 0.064)
	bezel.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	g.add_child(bezel)

	# Nearest-Filtered Aged Paper (#e6dec3) Micro-Pixel Dial Face cleanly in front of drum at Z = 0.056!
	var dial_tex: ImageTexture = _generate_nearest_gauge_dial_texture(red_start)
	_owned_dial_textures.append(dial_tex)
	var dial_mat: StandardMaterial3D = StandardMaterial3D.new()
	dial_mat.albedo_texture = dial_tex
	dial_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	dial_mat.roughness = 0.72
	dial_mat.metallic = 0.02
	dial_mat.emission_enabled = true
	dial_mat.emission_texture = dial_tex
	dial_mat.emission = Color("#dcd2b4")
	dial_mat.emission_energy_multiplier = 0.22
	_owned_dial_mats.append(dial_mat)

	var dial_mi: MeshInstance3D = MeshInstance3D.new()
	dial_mi.name = "NearestDialFace"
	var dm: PlaneMesh = PlaneMesh.new()
	dm.size = Vector2(0.198, 0.198)
	dial_mi.mesh = dm
	dial_mi.material_override = dial_mat
	dial_mi.position = Vector3(0.0, 0.0, 0.056)
	dial_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	g.add_child(dial_mi)

	# Flush dial scale label printed directly onto the dial face (Z = 0.059)
	var unit_lbl: Label3D = Label3D.new()
	unit_lbl.name = "DialUnitMark"
	unit_lbl.text = "%s\n%s" % [title, unit_text]
	unit_lbl.font = _get_cyrillic_font()
	unit_lbl.font_size = 20
	unit_lbl.pixel_size = 0.00072
	unit_lbl.modulate = Color("#141414")
	unit_lbl.outline_size = 0
	unit_lbl.position = Vector3(0.0, -0.044, 0.059)
	g.add_child(unit_lbl)

	# Physical 3D Jittering Needle cleanly proud in front of dial face (Z = 0.065)
	var needle_pivot: Node3D = Node3D.new()
	needle_pivot.name = "NeedlePivot"
	needle_pivot.position = Vector3(0.0, 0.0, 0.065)
	g.add_child(needle_pivot)

	_add_box(needle_pivot, "NeedleBlade", Vector3(0.011, 0.088, 0.005), Vector3(0.0, 0.032, 0.0), _mat_bakelite)
	_add_box(needle_pivot, "NeedleTail", Vector3(0.016, 0.026, 0.005), Vector3(0.0, -0.016, 0.0), _mat_alarm_red)
	_add_cyl(needle_pivot, "NeedleHubPin", 0.014, 0.010, Vector3(0.0, 0.0, 0.003), _mat_brass, Vector3(90.0, 0.0, 0.0), 10)

	# Ultra-clear Protective Glass Cover Disc (Z = 0.074)
	_add_cyl(g, "GaugeGlassCover", 0.100, 0.003, Vector3(0.0, 0.0, 0.074), _mat_gauge_glass, Vector3(90.0, 0.0, 0.0), 20)

	_gauge_needles.append({
		"pivot": needle_pivot,
		"kind": kind,
		"base_frac": base_frac,
	})


func _generate_nearest_gauge_dial_texture(red_start_frac: float) -> ImageTexture:
	var size: int = 128
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var paper: Color = Sector84Types.COLOR_TRACTOR_PAPER
	var paper_edge: Color = Color("#cfc5a4")
	var ink: Color = Sector84Types.COLOR_BAKELITE_BLACK
	var red_arc: Color = Sector84Types.COLOR_ALARM_RED
	var green_arc: Color = Color("#2d5e42")
	var cx: float = float(size) * 0.5
	var cy: float = float(size) * 0.5
	var outer_r: float = float(size) * 0.47

	for y: int in range(size):
		for x: int in range(size):
			var dx: float = float(x) + 0.5 - cx
			var dy: float = float(y) + 0.5 - cy
			var dist: float = sqrt(dx * dx + dy * dy)
			if dist > outer_r:
				img.set_pixel(x, y, ink)
				continue

			var col: Color = paper_edge if dist > outer_r * 0.88 else paper

			# Outer engraved bezel ring
			if dist > outer_r * 0.92:
				col = ink
			else:
				# Angle measured clockwise from straight UP (-Y in image coords), mapped to -125..+125 deg
				var ang_deg: float = rad_to_deg(atan2(dx, -dy))
				if ang_deg >= -125.0 and ang_deg <= 125.0:
					var frac: float = (ang_deg + 125.0) / 250.0
					# Colored nominal/danger arc band
					if dist >= outer_r * 0.66 and dist <= outer_r * 0.77:
						if frac >= red_start_frac:
							col = red_arc
						elif frac >= 0.25 and frac <= 0.68:
							col = green_arc

					# Crisp micro-pixel graduation ticks (11 major + 40 minor)
					var major_step: float = 250.0 / 10.0
					var minor_step: float = 250.0 / 40.0
					var rem_maj: float = absf(fmod(ang_deg + 125.0 + major_step * 0.5, major_step) - major_step * 0.5)
					var rem_min: float = absf(fmod(ang_deg + 125.0 + minor_step * 0.5, minor_step) - minor_step * 0.5)
					if rem_maj < 2.0 and dist >= outer_r * 0.60 and dist <= outer_r * 0.90:
						col = ink
					elif rem_min < 1.1 and dist >= outer_r * 0.74 and dist <= outer_r * 0.90:
						col = ink

			if dist < 4.5:
				col = ink
			img.set_pixel(x, y, col)

	return ImageTexture.create_from_image(img)


func _build_emergency_trip_lever() -> void:
	var rig: Node3D = Node3D.new()
	rig.name = "LocalEmergencyTripLeverRig"
	rig.position = TRIP_LEVER_POS
	rig.rotation_degrees = Vector3(0.0, 12.0, 0.0)  # Faces East-South-East directly into the open 0.93m operator aisle!
	add_child(rig)

	# Grounded cast-iron floor pedestal base + low armored trip conduit tying into Bearing Pedestal #1 (clear of 3-phase busbars!)
	_add_box(rig, "TripBasePlate", Vector3(0.38, 0.05, 0.38), Vector3(0.0, 0.025, 0.0), _mat_cast_iron)
	_add_box(rig, "TripPedestalColumn", Vector3(0.24, 0.94, 0.26), Vector3(0.0, 0.50, 0.0), _mat_soviet_dark_olive)
	_add_cyl(rig, "TripConduitToBearing", 0.024, 1.18, Vector3(-0.62, 0.28, -0.18), _mat_dark_steel, Vector3(0.0, 0.0, 90.0), 10)
	_add_cyl(rig, "TripConduitFlange", 0.055, 0.04, Vector3(-1.20, 0.28, -0.18), _mat_cast_iron, Vector3(0.0, 0.0, 90.0), 12)

	# Slotted Bakelite Quadrant Housing + Hazard Yellow Side Cheeks
	_add_box(rig, "TripHousingBody", Vector3(0.32, 0.36, 0.34), Vector3(0.0, 1.14, 0.0), _mat_bakelite)
	_add_box(rig, "TripHazardCheekN", Vector3(0.34, 0.38, 0.03), Vector3(0.0, 1.14, -0.175), _mat_hazard_yellow)
	_add_box(rig, "TripHazardCheekS", Vector3(0.34, 0.38, 0.03), Vector3(0.0, 1.14, 0.175), _mat_hazard_yellow)
	# Recessed crimson mechanical travel slot plate on top
	_add_box(rig, "TripSlotBezel", Vector3(0.28, 0.03, 0.14), Vector3(0.0, 1.33, 0.0), _mat_alarm_red)

	# Riveted Stamped Aluminum Warning Plaque flush on East (+X) pedestal face (ZERO floating text!)
	_add_box(rig, "TripPlaquePlate", Vector3(0.016, 0.20, 0.30), Vector3(0.168, 1.14, 0.0), _mat_aluminum_plaque)
	var trip_top: Label3D = Label3D.new()
	trip_top.name = "TripPlaqueKremlin"
	trip_top.text = "TRIP LEVER"
	trip_top.font = _get_kremlin_font()
	trip_top.font_size = 24
	trip_top.pixel_size = 0.00105
	trip_top.modulate = Color("#c81d18")
	trip_top.outline_size = 0
	trip_top.position = Vector3(0.180, 1.185, 0.0)
	trip_top.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	rig.add_child(trip_top)

	var trip_cyr: Label3D = Label3D.new()
	trip_cyr.name = "TripPlaqueCyrillic"
	trip_cyr.text = "АВАРИЙНЫЙ СТОП"
	trip_cyr.font = _get_cyrillic_font()
	trip_cyr.font_size = 22
	trip_cyr.pixel_size = 0.00098
	trip_cyr.modulate = Sector84Types.COLOR_BAKELITE_BLACK
	trip_cyr.outline_size = 0
	trip_cyr.position = Vector3(0.180, 1.105, 0.0)
	trip_cyr.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	rig.add_child(trip_cyr)

	# Pivoted Pointer-Dragged Spaker Lever Arm + Knurled Crimson Bakelite T-Grip Handle
	_trip_pivot = Node3D.new()
	_trip_pivot.name = "TripSpakerPivot"
	_trip_pivot.position = Vector3(0.0, 1.24, 0.0)
	rig.add_child(_trip_pivot)

	_add_cyl(_trip_pivot, "LeverPivotAxle", 0.032, 0.38, Vector3.ZERO, _mat_cast_iron, Vector3(90.0, 0.0, 0.0), 12)
	_add_cyl(_trip_pivot, "LeverShaftArm", 0.022, 0.42, Vector3(0.0, 0.21, 0.0), _mat_polished_steel, Vector3.ZERO, 12)
	_add_cyl(_trip_pivot, "LeverGripCollar", 0.036, 0.05, Vector3(0.0, 0.41, 0.0), _mat_brass, Vector3.ZERO, 12)
	_add_cyl(_trip_pivot, "LeverCrimsonTGrip", 0.034, 0.22, Vector3(0.0, 0.44, 0.0), _mat_alarm_red, Vector3(90.0, 0.0, 0.0), 16)
	_add_cyl(_trip_pivot, "LeverGripEndL", 0.038, 0.025, Vector3(0.0, 0.44, -0.115), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 14)
	_add_cyl(_trip_pivot, "LeverGripEndR", 0.038, 0.025, Vector3(0.0, 0.44, 0.115), _mat_bakelite, Vector3(90.0, 0.0, 0.0), 14)

	_apply_trip_lever_angle(_trip_throw)

	# Analytical Jolt BoxShape3D on Layer 2 (ReactorControls) for pointer-dragged raycast!
	_trip_collider = StaticBody3D.new()
	_trip_collider.name = "TripLeverInteractBody"
	_trip_collider.collision_layer = 1 << 1  # Layer 2 = ReactorControls
	_trip_collider.collision_mask = 0
	_trip_pivot.add_child(_trip_collider)

	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = "TripLeverBoxProxy"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(0.28, 0.56, 0.32)
	cs.shape = shape
	cs.position = Vector3(0.0, 0.26, 0.0)
	_trip_collider.add_child(cs)
	_proxy_count += 1


func _build_analytical_jolt_proxies() -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "K500CollisionProxies"
	body.collision_layer = 1  # Layer 1 = World
	body.collision_mask = 0
	add_child(body)

	# Continuous steel bedplate & side-offset 45-deg lectern stand
	_add_jolt_box(body, "BedplateProxy", Vector3(4.02, 0.26, 25.40), Vector3(0.0, 0.13, -0.45))
	_add_jolt_box(body, "ForeLecternProxy", Vector3(1.18, 1.12, 0.56), Vector3(1.55, 0.56, 12.65))

	# Cylindrical СТВ-500 Exciter housing & flared cast-iron saddle
	_add_jolt_cyl(body, "ExciterBarrelCylProxy", 0.94, 2.15, Vector3(0.0, 1.55, 10.88), Vector3(90.0, 0.0, 0.0))
	_add_jolt_box(body, "ExciterSaddleProxy", Vector3(2.45, 1.05, 1.45), Vector3(0.0, 0.525, 10.62))

	# Generator Stator cylinder + crown beacon envelope
	_add_jolt_cyl(body, "GeneratorStatorCylProxy", 1.44, 4.55, Vector3(0.0, 1.55, STATOR_CENTER_Z), Vector3(90.0, 0.0, 0.0))
	_add_jolt_box(body, "GeneratorLowerCradleProxy", Vector3(3.45, 1.45, 4.45), Vector3(0.0, 0.725, STATOR_CENTER_Z))
	_add_jolt_cyl(body, "CrimsonBeaconProxy", 0.25, 0.85, BEACON_MOUNT_POS + Vector3(0.0, 0.38, 0.0), Vector3.ZERO)

	# LP-1 (ЦНД-1) & LP-2 (ЦНД-2) Arched Barrel Casings
	for lp_cfg: Array in [["LP1", 0.85], ["LP2", -9.65]]:
		var tag: String = str(lp_cfg[0])
		var zc: float = float(lp_cfg[1])
		_add_jolt_box(body, "%sLowerProxy" % tag, Vector3(4.16, 1.68, 4.60), Vector3(0.0, 0.84, zc))
		_add_jolt_cyl(body, "%sArchCylProxy" % tag, 1.72, 4.50, Vector3(0.0, 1.66, zc), Vector3(90.0, 0.0, 0.0))

	# HP Cylinder (ЦВД) + side steam stop valve chests + overhead crossover ducts envelope
	_add_jolt_cyl(body, "HPCylinderProxy", 1.16, 3.60, Vector3(0.0, 1.55, -4.40), Vector3(90.0, 0.0, 0.0))
	_add_jolt_box(body, "HPValvesBoxProxy", Vector3(4.25, 2.55, 2.40), Vector3(0.0, 1.28, -4.40))
	_add_jolt_box(body, "OverheadCrossoversProxy", Vector3(3.10, 0.90, 11.20), Vector3(0.0, 3.85, -4.40))

	# 4 Bearing pedestals & Aft turning gear
	for bi: int in range(4):
		var bz: float = [9.42, 3.90, -2.02, -6.78][bi]
		_add_jolt_box(body, "BearingPedProxy_%d" % bi, Vector3(1.65, 2.02, 0.85), Vector3(0.0, 1.01, bz))
	_add_jolt_box(body, "AftTurningGearProxy", Vector3(2.40, 2.15, 1.35), Vector3(0.30, 1.08, -12.45))

	# Manifold gauge trees (clamped to East railing -> keeps 0.85m+ clear operator walkway!) & trip lever pedestal
	_add_jolt_box(body, "ManifoldTree1Proxy", Vector3(0.32, 2.25, 0.46), Vector3(3.10, 1.125, 4.86))
	_add_jolt_box(body, "ManifoldTree2Proxy", Vector3(0.32, 2.25, 0.46), Vector3(3.10, 1.125, 1.18))
	_add_jolt_box(body, "TripPedestalProxy", Vector3(0.40, 1.38, 0.40), TRIP_LEVER_POS + Vector3(0.0, 0.69, 0.0))

	# Perimeter tubular safety railings (East, West, Aft, Fore-W, Fore-E at X = ±3.24)
	_add_jolt_box(body, "SafetyRailProxy_E", Vector3(0.14, 1.12, 27.20), Vector3(PERIMETER_RAIL_X, 0.56, -0.10))
	_add_jolt_box(body, "SafetyRailProxy_W", Vector3(0.14, 1.12, 27.20), Vector3(-PERIMETER_RAIL_X, 0.56, -0.10))
	_add_jolt_box(body, "SafetyRailProxy_Aft", Vector3(PERIMETER_RAIL_X * 2.0 + 0.04, 1.12, 0.14), Vector3(0.0, 0.56, -13.65))
	_add_jolt_box(body, "SafetyRailProxy_ForeW", Vector3(2.08, 1.12, 0.14), Vector3(-2.21, 0.56, 13.45))
	_add_jolt_box(body, "SafetyRailProxy_ForeE", Vector3(2.08, 1.12, 0.14), Vector3(2.21, 0.56, 13.45))


func _add_jolt_box(body: StaticBody3D, proxy_name: String, size: Vector3, pos: Vector3) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = proxy_name
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	cs.shape = shape
	cs.position = pos
	body.add_child(cs)
	_proxy_count += 1


func _add_jolt_cyl(body: StaticBody3D, proxy_name: String, radius: float, height: float, pos: Vector3, rot_deg: Vector3) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = proxy_name
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	cs.shape = shape
	cs.position = pos
	cs.rotation_degrees = rot_deg
	body.add_child(cs)
	_proxy_count += 1


func _add_box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_cyl(
	parent: Node3D,
	node_name: String,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	radial_segments: int = 16
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = radial_segments
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _spawn_mm_cyls(
	parent: Node3D,
	mm_name: String,
	radius: float,
	height: float,
	transforms: Array[Transform3D],
	mat: Material,
	radial_segments: int = 6
) -> MultiMeshInstance3D:
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = radial_segments
	mm.mesh = cm
	mm.instance_count = transforms.size()
	for i: int in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	parent.add_child(mmi)
	return mmi
