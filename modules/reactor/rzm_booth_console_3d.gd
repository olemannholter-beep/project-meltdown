class_name RZMBoothConsole3D
extends Node3D

## Physical 3D RZM-488 Phase 5 Tactile Spaker & Elena Mimic Control Desk inside WestOperatorObservationBooth.
##
## Placement & Facing Contract:
##   Booth origin: Vector3(-11.40, 4.60, -54.50).
##   Desk sits at booth local Vector3(0.45, 0.0, 0.0) with rotation_degrees.y = -90.0.
##   Desk front (+Z_local) faces -X (West), so a standing operator at world (-11.75, 4.60, -54.50)
##   (eye Y = 1.70m) looking East (+X) views the low-profile -35 deg CRT (top <= 1.15m),
##   the 0-80 BAR Brass Analog Manometer, the 3 pointer-dragged Bakelite spaker levers
##   (BridgeLever, TrolleyLever, SnoutSealLever), the 4-Channel Elena Mimic Selector,
##   the 4-Lamp Fresh Magazine Stock Readout, and all 10 English 3D push-buttons without
##   blocking the panoramic East booth window onto RZM-488 and Elena.

signal button_pressed_clanked(btn_id: String)
signal button_released_clanked(btn_id: String)
signal lever_detent_clanked(lever_id: String)
signal active_channel_selected(channel_id: String)

const GROUP_3D_INTERACTABLES: StringName = &"sector84_3d_interactables"
const PATH_DESK_GLB: String = "res://assets/models/reactor/rzm_control_desk.glb"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"
const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const MAT_DIR: String = "res://modules/turbine_hall/materials/"

const DESK_BOOTH_LOCAL_POS: Vector3 = Vector3(0.45, 0.0, 0.0)
const DESK_BOOTH_LOCAL_ROT_DEG: Vector3 = Vector3(0.0, -90.0, 0.0)
const RAYCAST_MAX_DIST_M: float = 4.5
const CRT_REFRESH_HZ: float = 20.0
const BUTTON_PRESS_STROKE_M: float = 0.011
const LEVER_DRAG_PIXELS: float = 90.0
const LEVER_REJECT_THRESHOLD: float = 0.25
const LEVER_MAX_TILT_DEG: float = 30.0

const DECK_ORIGIN_GODOT: Vector3 = Vector3(0.0, 0.87, 0.14)
const DECK_ROT_X_DEG: float = -78.0

var _state: RBMKRefuelState = null
var _gantry: RZMGantryKinematics3D = null
var _booth_root: Node3D = null

var _desk_glb_inst: Node3D = null
var _desk_collision_body: StaticBody3D = null
var _deck_anchor: Node3D = null
var _hoist_drum_roller: MeshInstance3D = null

var _mat_olive: Material = null
var _mat_dark_steel: Material = null
var _mat_cast_iron: Material = null
var _mat_stainless: Material = null
var _mat_yellow: Material = null
var _mat_brass: Material = null
var _mat_red: Material = null
var _mat_bakelite: Material = null
var _mat_plaque: Material = null

var _manometer_dial_tex: ImageTexture = null
var _manometer_dial_mat: StandardMaterial3D = null
var _manometer_dial_mesh: MeshInstance3D = null
var _manometer_needle: Node3D = null

var _seal_lamp_mat: StandardMaterial3D = null
var _seal_lamp_mesh: MeshInstance3D = null
var _seal_status_label: Label3D = null
var _fault_flash_timer: float = 0.0
var _last_fault_text: String = ""

var _buttons: Dictionary = {}  # btn_id -> Dictionary
var _button_order: Array[String] = [
	"forward",
	"backward",
	"left",
	"right",
	"clamp_seal",
	"unclamp_raise",
	"load_fresh",
	"extract_spent",
	"insert_fresh",
	"drop_pool",
]
var _held_btn_id: String = ""
var _hovered_btn_id: String = ""

# Pointer-dragged 3D Bakelite spaker levers ("bridge", "trolley", "snout_seal")
var _levers: Dictionary = {}  # lever_id -> Dictionary
var _lever_order: Array[String] = ["bridge", "trolley", "snout_seal"]
var _dragging_lever_id: String = ""
var _hovered_lever_id: String = ""
var _lever_drag_start_frac: float = 0.0
var _lever_drag_travel: float = 0.0
var _lever_drag_active_drive: bool = false
var _snout_lever_latched_down: bool = false

# 4-Channel Elena Mimic Selector ("24-41", "22-41", "24-39", "20-37")
var _channel_selectors: Dictionary = {}  # ch_id -> Dictionary
var _hovered_channel_id: String = ""

# 4-Lamp Fresh Magazine Stock Readout + RESTOCK REQUIRED interlock jewel
var _stock_lamps: Array[Dictionary] = []
var _restock_warn_mat: StandardMaterial3D = null
var _restock_warn_mesh: MeshInstance3D = null

var _pulse_phase: float = 0.0

var _bore_cam_vp: SubViewport = null
var _bore_feed_cam: Camera3D = null
var _bore_cam_env: Environment = null
var _crt_composite_vp: SubViewport = null
var _crt_feed_sprite: Sprite2D = null
var _crt_feed_shader_mat: ShaderMaterial = null
var _crt_reticle_drawer: _CRTReticleDrawer = null
var _crt_screen_quad: MeshInstance3D = null
var _crt_screen_mat: StandardMaterial3D = null
var _crt_bounce_light: OmniLight3D = null
var _crt_refresh_accum: float = 0.0
var _crt_dirty: bool = true

var _english_font: SystemFont = null
var _kremlin_font: Font = null


func _ready() -> void:
	if not is_in_group(GROUP_3D_INTERACTABLES):
		add_to_group(GROUP_3D_INTERACTABLES)


func _exit_tree() -> void:
	_disconnect_state()
	for btn_id: String in _buttons.keys():
		var entry: Dictionary = _buttons[btn_id] as Dictionary
		var tw: Tween = entry.get("tween") as Tween
		if tw != null and tw.is_valid():
			tw.kill()
	_buttons.clear()
	for lid: String in _levers.keys():
		var l_entry: Dictionary = _levers[lid] as Dictionary
		var ltw: Tween = l_entry.get("tween") as Tween
		if ltw != null and ltw.is_valid():
			ltw.kill()
	_levers.clear()
	for ch_id: String in _channel_selectors.keys():
		var c_entry: Dictionary = _channel_selectors[ch_id] as Dictionary
		var ctw: Tween = c_entry.get("tween") as Tween
		if ctw != null and ctw.is_valid():
			ctw.kill()
	_channel_selectors.clear()
	_stock_lamps.clear()
	_restock_warn_mesh = null
	_restock_warn_mat = null

	_held_btn_id = ""
	_hovered_btn_id = ""
	_dragging_lever_id = ""
	_hovered_lever_id = ""
	_hovered_channel_id = ""

	if is_instance_valid(_crt_screen_quad):
		_crt_screen_quad.material_override = null
		_crt_screen_quad.mesh = null
	_crt_screen_quad = null
	if _crt_screen_mat != null:
		_crt_screen_mat.albedo_texture = null
		_crt_screen_mat.emission_texture = null
	_crt_screen_mat = null
	if is_instance_valid(_crt_feed_sprite):
		_crt_feed_sprite.texture = null
		_crt_feed_sprite.material = null
	_crt_feed_sprite = null
	_crt_feed_shader_mat = null
	_crt_reticle_drawer = null
	if is_instance_valid(_bore_feed_cam):
		_bore_feed_cam.current = false
		_bore_feed_cam.environment = null
	_bore_feed_cam = null
	_bore_cam_env = null
	_bore_cam_vp = null
	_crt_composite_vp = null
	_crt_bounce_light = null

	if is_instance_valid(_manometer_dial_mesh):
		_manometer_dial_mesh.material_override = null
		_manometer_dial_mesh.mesh = null
	_manometer_dial_mesh = null
	if _manometer_dial_mat != null:
		_manometer_dial_mat.albedo_texture = null
	_manometer_dial_mat = null
	_manometer_dial_tex = null
	_manometer_needle = null

	if is_instance_valid(_seal_lamp_mesh):
		_seal_lamp_mesh.material_override = null
		_seal_lamp_mesh.mesh = null
	_seal_lamp_mesh = null
	_seal_lamp_mat = null
	_seal_status_label = null

	_mat_olive = null
	_mat_dark_steel = null
	_mat_cast_iron = null
	_mat_stainless = null
	_mat_yellow = null
	_mat_brass = null
	_mat_red = null
	_mat_bakelite = null
	_mat_plaque = null
	_desk_glb_inst = null
	_desk_collision_body = null
	_deck_anchor = null
	_hoist_drum_roller = null
	_state = null
	_gantry = null
	_booth_root = null


func _disconnect_state() -> void:
	if not Engine.is_editor_hint():
		if SignalBus.hv_breaker_changed.is_connected(_on_hv_power_changed_breaker):
			SignalBus.hv_breaker_changed.disconnect(_on_hv_power_changed_breaker)
		if SignalBus.fuse_state_changed.is_connected(_on_hv_power_changed_fuse):
			SignalBus.fuse_state_changed.disconnect(_on_hv_power_changed_fuse)
	if _state == null:
		return
	if _state.interlock_fault.is_connected(_on_interlock_fault):
		_state.interlock_fault.disconnect(_on_interlock_fault)
	if _state.stage_changed.is_connected(_on_state_dirty_stage):
		_state.stage_changed.disconnect(_on_state_dirty_stage)
	if _state.crane_pose_changed.is_connected(_on_state_dirty_pose):
		_state.crane_pose_changed.disconnect(_on_state_dirty_pose)
	if _state.seal_pressure_changed.is_connected(_on_state_dirty_pressure):
		_state.seal_pressure_changed.disconnect(_on_state_dirty_pressure)
	if _state.cask_slots_changed.is_connected(_on_state_dirty_slots):
		_state.cask_slots_changed.disconnect(_on_state_dirty_slots)
	if _state.radiation_pulse_changed.is_connected(_on_state_dirty_rad):
		_state.radiation_pulse_changed.disconnect(_on_state_dirty_rad)
	if _state.active_channel_changed.is_connected(_on_state_dirty_channel):
		_state.active_channel_changed.disconnect(_on_state_dirty_channel)
	if _state.fresh_stock_changed.is_connected(_on_state_dirty_stock):
		_state.fresh_stock_changed.disconnect(_on_state_dirty_stock)
	if _state.cycle_reset.is_connected(_on_state_dirty_channel):
		_state.cycle_reset.disconnect(_on_state_dirty_channel)
	if _state.state_reset.is_connected(_on_state_dirty_stage_empty):
		_state.state_reset.disconnect(_on_state_dirty_stage_empty)


func is_dragging() -> bool:
	return not _held_btn_id.is_empty() or not _dragging_lever_id.is_empty()


func cancel_drag() -> void:
	if not _dragging_lever_id.is_empty():
		var lid: String = _dragging_lever_id
		_dragging_lever_id = ""
		_lever_drag_active_drive = false
		_lever_drag_travel = 0.0
		if lid == "bridge" or lid == "trolley":
			if _gantry != null:
				_gantry.set_drive_commands(0.0, 0.0)
			_snap_lever_visual(lid, 0.0, true)
		else:
			_snap_lever_visual("snout_seal", 1.0 if _snout_lever_latched_down else 0.0, true)
	if not _held_btn_id.is_empty():
		_release_button(_held_btn_id)


func setup(
	p_state: RBMKRefuelState,
	p_gantry: RZMGantryKinematics3D,
	p_booth_root: Node3D,
	p_mats: Dictionary = {}
) -> void:
	_disconnect_state()
	for child: Node in get_children():
		child.queue_free()
	_buttons.clear()
	_levers.clear()
	_channel_selectors.clear()
	_stock_lamps.clear()
	_held_btn_id = ""
	_hovered_btn_id = ""
	_dragging_lever_id = ""
	_hovered_lever_id = ""
	_hovered_channel_id = ""
	_snout_lever_latched_down = false

	if not is_in_group(GROUP_3D_INTERACTABLES):
		add_to_group(GROUP_3D_INTERACTABLES)

	_state = p_state
	_gantry = p_gantry
	_booth_root = p_booth_root

	if _state != null:
		_state.interlock_fault.connect(_on_interlock_fault)
		_state.stage_changed.connect(_on_state_dirty_stage)
		_state.crane_pose_changed.connect(_on_state_dirty_pose)
		_state.seal_pressure_changed.connect(_on_state_dirty_pressure)
		_state.cask_slots_changed.connect(_on_state_dirty_slots)
		_state.radiation_pulse_changed.connect(_on_state_dirty_rad)
		_state.active_channel_changed.connect(_on_state_dirty_channel)
		_state.fresh_stock_changed.connect(_on_state_dirty_stock)
		_state.cycle_reset.connect(_on_state_dirty_channel)
		_state.state_reset.connect(_on_state_dirty_stage_empty)
	if not Engine.is_editor_hint():
		if not SignalBus.hv_breaker_changed.is_connected(_on_hv_power_changed_breaker):
			SignalBus.hv_breaker_changed.connect(_on_hv_power_changed_breaker)
		if not SignalBus.fuse_state_changed.is_connected(_on_hv_power_changed_fuse):
			SignalBus.fuse_state_changed.connect(_on_hv_power_changed_fuse)

	_place_console_in_booth()
	_init_materials(p_mats)
	_instance_desk_glb()
	_build_desk_collision_proxy()
	_build_deck_anchor()
	_build_flush_plaques()
	_build_analog_manometer()
	_build_seal_status_lamp()
	_build_push_buttons()
	_build_spaker_levers()
	_build_fresh_stock_readout()
	_build_elena_channel_selector()
	_build_hoist_drum_roller()
	_build_diegetic_optical_crt()
	_sync_from_state()
	force_crt_refresh()


func _place_console_in_booth() -> void:
	if _booth_root == null:
		position = Vector3(-10.95, 4.60, -54.50 + RBMKRefuelState.HALL_Z_SHIFT)
		rotation_degrees = DESK_BOOTH_LOCAL_ROT_DEG
		return
	var local_xf: Transform3D = Transform3D(
		Basis.from_euler(Vector3(
			deg_to_rad(DESK_BOOTH_LOCAL_ROT_DEG.x),
			deg_to_rad(DESK_BOOTH_LOCAL_ROT_DEG.y),
			deg_to_rad(DESK_BOOTH_LOCAL_ROT_DEG.z)
		)),
		DESK_BOOTH_LOCAL_POS
	)
	if get_parent() == _booth_root:
		transform = local_xf
	else:
		global_transform = _booth_root.global_transform * local_xf


func _init_materials(p_mats: Dictionary) -> void:
	_mat_olive = p_mats.get("olive_steel") as Material
	_mat_dark_steel = p_mats.get("dark_steel") as Material
	_mat_cast_iron = p_mats.get("cast_iron") as Material
	_mat_stainless = p_mats.get("stainless") as Material
	_mat_yellow = p_mats.get("hazard_yellow") as Material
	_mat_brass = p_mats.get("brass") as Material
	_mat_red = p_mats.get("alarm_red") as Material
	_mat_bakelite = p_mats.get("bakelite") as Material
	_mat_plaque = p_mats.get("plaque") as Material

	var enamel_shader: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var weathered_shader: Shader = load(PATH_WEATHERED_SHADER) as Shader
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D
	var green_nor: Texture2D = load(PATH_GREEN_NOR) as Texture2D
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR) as Texture2D
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D

	if _mat_olive == null and enamel_shader != null:
		var m_ol: ShaderMaterial = ShaderMaterial.new()
		m_ol.shader = enamel_shader
		m_ol.set_shader_parameter("enamel_color", Color("#31443a"))
		m_ol.set_shader_parameter("primer_color", Color("#68251a"))
		m_ol.set_shader_parameter("rust_oxide_color", Color("#7c381f"))
		m_ol.set_shader_parameter("steel_color", Color("#9aa2a8"))
		m_ol.set_shader_parameter("oil_color", Color("#080a09"))
		m_ol.set_shader_parameter("base_roughness", 0.44)
		m_ol.set_shader_parameter("base_metallic", 0.28)
		m_ol.set_shader_parameter("uv_scale", 1.15)
		m_ol.set_shader_parameter("chip_amount", 0.62)
		m_ol.set_shader_parameter("rust_patch_amount", 0.48)
		m_ol.set_shader_parameter("albedo_tex", green_diff)
		m_ol.set_shader_parameter("normal_tex", green_nor)
		m_ol.set_shader_parameter("arm_tex", green_arm)
		m_ol.set_shader_parameter("rust_albedo_tex", rusty_diff)
		_mat_olive = m_ol

	if _mat_dark_steel == null and weathered_shader != null:
		_mat_dark_steel = _make_weathered_fallback(weathered_shader, 3, "#23282d", "#4d2212", 1.15, 0.50, 0.82, rusty_diff, rusty_nor, rusty_arm)
	if _mat_cast_iron == null and weathered_shader != null:
		_mat_cast_iron = _make_weathered_fallback(weathered_shader, 3, "#2e3338", "#5a2815", 1.10, 0.55, 0.76, rusty_diff, rusty_nor, rusty_arm)
	if _mat_yellow == null and weathered_shader != null:
		_mat_yellow = _make_weathered_fallback(weathered_shader, 0, "#7d5a1c", "#341b12", 1.0, 0.68, 0.14, green_diff, green_nor, green_arm)
	if _mat_red == null and enamel_shader != null:
		var m_rd: ShaderMaterial = ShaderMaterial.new()
		m_rd.shader = enamel_shader
		m_rd.set_shader_parameter("enamel_color", Color("#6b1d17"))
		m_rd.set_shader_parameter("base_roughness", 0.46)
		m_rd.set_shader_parameter("base_metallic", 0.22)
		m_rd.set_shader_parameter("albedo_tex", green_diff)
		m_rd.set_shader_parameter("normal_tex", green_nor)
		m_rd.set_shader_parameter("arm_tex", green_arm)
		m_rd.set_shader_parameter("rust_albedo_tex", rusty_diff)
		_mat_red = m_rd
	if _mat_stainless == null:
		_mat_stainless = load(MAT_DIR + "industrial_stainless_brushed.tres") as Material
	if _mat_brass == null:
		_mat_brass = load(MAT_DIR + "industrial_brass_aged.tres") as Material
	if _mat_bakelite == null:
		_mat_bakelite = load(MAT_DIR + "industrial_bakelite.tres") as Material
	if _mat_plaque == null:
		_mat_plaque = load(MAT_DIR + "industrial_enamel_plaque.tres") as Material


func _make_weathered_fallback(
	sh: Shader,
	mode: int,
	base_hex: String,
	sec_hex: String,
	uv_s: float,
	rough: float,
	metal: float,
	diff_t: Texture2D,
	nor_t: Texture2D,
	arm_t: Texture2D
) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("wear_mode", mode)
	mat.set_shader_parameter("base_color", Color(base_hex))
	mat.set_shader_parameter("secondary_color", Color(sec_hex))
	mat.set_shader_parameter("uv_scale", uv_s)
	mat.set_shader_parameter("triplanar_sharpness", 8.0)
	mat.set_shader_parameter("normal_strength", 1.45)
	mat.set_shader_parameter("base_roughness", rough)
	mat.set_shader_parameter("base_metallic", metal)
	mat.set_shader_parameter("wear_amount", 0.65)
	mat.set_shader_parameter("albedo_tex", diff_t)
	mat.set_shader_parameter("normal_tex", nor_t)
	mat.set_shader_parameter("arm_tex", arm_t)
	return mat


func _instance_desk_glb() -> void:
	var packed: PackedScene = load(PATH_DESK_GLB) as PackedScene
	if packed == null:
		push_error("[RZMBoothConsole3D] Failed to load %s" % PATH_DESK_GLB)
		return
	_desk_glb_inst = packed.instantiate() as Node3D
	_desk_glb_inst.name = "RZM488_ControlDesk_GLB"
	add_child(_desk_glb_inst)
	_apply_pbr_overrides_recursive(_desk_glb_inst)


func _apply_pbr_overrides_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				if sm != null:
					var ov: Material = _resolve_pbr_slot(sm.resource_name.to_lower())
					if ov != null:
						mi.set_surface_override_material(si, ov)
	for child: Node in node.get_children():
		_apply_pbr_overrides_recursive(child)


func _resolve_pbr_slot(mn: String) -> Material:
	if mn.contains("soviet_olive") or mn.contains("olive"):
		return _mat_olive
	if mn.contains("stainless"):
		return _mat_stainless
	if mn.contains("brass"):
		return _mat_brass if _mat_brass != null else _mat_yellow
	if mn.contains("cast_iron"):
		return _mat_cast_iron
	if mn.contains("rzm_yellow") or mn.contains("yellow"):
		return _mat_yellow
	if mn.contains("alarm_red"):
		return _mat_red
	if mn.contains("bakelite"):
		return _mat_bakelite
	if mn.contains("plaque"):
		return _mat_plaque
	return _mat_dark_steel


func _build_desk_collision_proxy() -> void:
	_desk_collision_body = StaticBody3D.new()
	_desk_collision_body.name = "DeskAnalyticalCollisionBody"
	_desk_collision_body.collision_layer = 1
	_desk_collision_body.collision_mask = 0
	add_child(_desk_collision_body)

	var base_col: CollisionShape3D = CollisionShape3D.new()
	base_col.name = "DeskLowerBox"
	var base_box: BoxShape3D = BoxShape3D.new()
	base_box.size = Vector3(2.76, 0.84, 0.94)
	base_col.shape = base_box
	base_col.position = Vector3(0.0, 0.42, 0.0)
	_desk_collision_body.add_child(base_col)

	var rear_turret_col: CollisionShape3D = CollisionShape3D.new()
	rear_turret_col.name = "DeskRearTurretBox"
	var rear_box: BoxShape3D = BoxShape3D.new()
	rear_box.size = Vector3(2.70, 0.30, 0.16)
	rear_turret_col.shape = rear_box
	rear_turret_col.position = Vector3(0.0, 0.99, -0.30)
	_desk_collision_body.add_child(rear_turret_col)


func _build_deck_anchor() -> void:
	_deck_anchor = Node3D.new()
	_deck_anchor.name = "ControlDeckAnchor"
	_deck_anchor.position = DECK_ORIGIN_GODOT
	_deck_anchor.rotation_degrees = Vector3(DECK_ROT_X_DEG, 0.0, 0.0)
	add_child(_deck_anchor)


func _get_english_font() -> Font:
	if _english_font == null:
		_english_font = SystemFont.new()
		_english_font.font_names = PackedStringArray(["Consolas", "Bahnschrift", "DejaVu Sans Mono", "Arial"])
		_english_font.font_weight = 700
	return _english_font


func _get_kremlin_font() -> Font:
	if _kremlin_font == null:
		_kremlin_font = load(PATH_KREMLIN_FONT) as Font
	return _kremlin_font


func _add_flush_label(
	parent: Node3D,
	lname: String,
	text_str: String,
	font_res: Font,
	fsize: int,
	px_size: float,
	col: Color,
	pos: Vector3,
	rot_deg: Vector3 = Vector3.ZERO
) -> Label3D:
	var lbl: Label3D = Label3D.new()
	lbl.name = lname
	lbl.text = text_str
	lbl.font = font_res
	lbl.font_size = fsize
	lbl.pixel_size = px_size
	lbl.modulate = col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#0c0d0c")
	lbl.shaded = true
	lbl.position = pos
	lbl.rotation_degrees = rot_deg
	parent.add_child(lbl)
	return lbl


func _build_flush_plaques() -> void:
	var eng: Font = _get_english_font()
	var krm: Font = _get_kremlin_font()

	# Left rear wing plaque at Blender (-1.00, 0.16, 1.045) rot -24 -> Godot (-1.00, 1.045, -0.16)
	var hdr_basis: Basis = Basis(Vector3.RIGHT, deg_to_rad(-24.0))
	var hdr_nrm: Vector3 = hdr_basis * Vector3(0.0, 0.0, 1.0)
	var hdr_up: Vector3 = hdr_basis * Vector3(0.0, 1.0, 0.0)
	var hdr_base: Vector3 = Vector3(-1.00, 1.045, -0.16) + hdr_nrm * 0.013
	_add_flush_label(self, "DeskHeaderTitle", "RZM-488 REFUELING CONSOLE", krm if krm != null else eng, 19, 0.00090, Color("#ffb000"), hdr_base + hdr_up * 0.014, Vector3(-24.0, 0.0, 0.0))
	_add_flush_label(self, "DeskHeaderSub", "SECTOR 84  •  UNIT NO. 4", eng, 16, 0.00074, Color("#e6dec3"), hdr_base - hdr_up * 0.022, Vector3(-24.0, 0.0, 0.0))

	# 3 Zone header plaques flush on Desk_Zone1/2/3Plaque inside _deck_anchor
	_add_flush_label(_deck_anchor, "Zone1Title", "CRANE MOVEMENT  (SPAKER + JOG)", eng, 26, 0.00088, Color("#e6dec3"), Vector3(-0.82, 0.215, 0.037))
	_add_flush_label(_deck_anchor, "Zone2Title", "CHANNEL SEAL  (0 - 70 BAR)", eng, 26, 0.00088, Color("#ffb000"), Vector3(0.00, 0.215, 0.037))
	_add_flush_label(_deck_anchor, "Zone3Title", "FUEL HANDLING", eng, 26, 0.00088, Color("#e6dec3"), Vector3(0.76, 0.215, 0.037))

	# Spaker lever label plates
	_add_flush_label(_deck_anchor, "LeverPlaqueBridge", "BRIDGE\nN / S", eng, 14, 0.00062, Color("#e6dec3"), Vector3(-1.11, -0.155, 0.041))
	_add_flush_label(_deck_anchor, "LeverPlaqueTrolley", "TROLLEY\nW / E", eng, 14, 0.00062, Color("#e6dec3"), Vector3(-0.94, -0.155, 0.041))
	_add_flush_label(_deck_anchor, "LeverPlaqueSnout", "SNOUT\nVENT/SEAL", eng, 13, 0.00060, Color("#ffb000"), Vector3(0.195, -0.165, 0.041))


func _build_analog_manometer() -> void:
	# 0-80 BAR Brass Analog Pressure Manometer at (-0.135, +0.110) inside _deck_anchor
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var bg: Color = Sector84Types.COLOR_TRACTOR_PAPER
	var ink: Color = Color("#181a18")
	var green_band: Color = Color("#1c7d36")
	var red_band: Color = Color("#b8221d")
	img.fill(Color(0.0, 0.0, 0.0, 0.0))

	var cx: float = 64.0
	var cy: float = 64.0
	for y: int in range(sz):
		for x: int in range(sz):
			var d: float = Vector2(float(x) - cx, float(y) - cy).length()
			if d <= 58.0:
				img.set_pixel(x, y, bg)
			elif d <= 62.0:
				img.set_pixel(x, y, ink)

	for step_i: int in range(-135, 136):
		var a: float = deg_to_rad(float(step_i))
		var bar_val: float = ((float(step_i) + 135.0) / 270.0) * 80.0
		var col: Color = green_band if (bar_val >= 68.0 and bar_val <= 74.0) else (red_band if bar_val > 74.0 else ink)
		var r_start: int = 44 if (bar_val >= 68.0 and bar_val <= 74.0) else 47
		for r_px: int in range(r_start, 52):
			var px: int = clampi(int(round(cx + sin(a) * float(r_px))), 0, sz - 1)
			var py: int = clampi(int(round(cy - cos(a) * float(r_px))), 0, sz - 1)
			img.set_pixel(px, py, col)

	for ti: int in range(9):
		var frac: float = float(ti) / 8.0
		var a: float = deg_to_rad(lerpf(-135.0, 135.0, frac))
		var tcol: Color = green_band if ti == 7 else (red_band if ti == 8 else ink)
		for s: int in range(14):
			var r: float = lerpf(38.0, 52.0, float(s) / 13.0)
			var px: int = clampi(int(round(cx + sin(a) * r)), 0, sz - 1)
			var py: int = clampi(int(round(cy - cos(a) * r)), 0, sz - 1)
			for ox: int in range(-1, 2):
				img.set_pixel(clampi(px + ox, 0, sz - 1), py, tcol)

	_manometer_dial_tex = ImageTexture.create_from_image(img)
	_manometer_dial_mat = StandardMaterial3D.new()
	_manometer_dial_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	_manometer_dial_mat.albedo_texture = _manometer_dial_tex
	_manometer_dial_mat.albedo_color = Color("#dcd5be")
	_manometer_dial_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_manometer_dial_mat.roughness = 0.84
	_manometer_dial_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED

	_manometer_dial_mesh = MeshInstance3D.new()
	_manometer_dial_mesh.name = "ManometerDialQuad"
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.108, 0.108)
	_manometer_dial_mesh.mesh = qm
	_manometer_dial_mesh.material_override = _manometer_dial_mat
	_manometer_dial_mesh.position = Vector3(-0.135, 0.110, 0.053)
	_deck_anchor.add_child(_manometer_dial_mesh)

	_add_flush_label(_deck_anchor, "ManometerUnitsLabel", "BAR", _get_english_font(), 14, 0.00070, Color("#141414"), Vector3(-0.135, 0.082, 0.0545)).shaded = false

	_manometer_needle = Node3D.new()
	_manometer_needle.name = "ManometerNeedlePivot"
	_manometer_needle.position = Vector3(-0.135, 0.110, 0.056)
	_deck_anchor.add_child(_manometer_needle)

	var needle_mat: StandardMaterial3D = StandardMaterial3D.new()
	needle_mat.albedo_color = Color("#c8221d")
	needle_mat.roughness = 0.35

	var n_mi: MeshInstance3D = MeshInstance3D.new()
	n_mi.name = "NeedleArm"
	var n_bm: BoxMesh = BoxMesh.new()
	n_bm.size = Vector3(0.004, 0.042, 0.0025)
	n_mi.mesh = n_bm
	n_mi.material_override = needle_mat
	n_mi.position = Vector3(0.0, 0.018, 0.0)
	_manometer_needle.add_child(n_mi)

	var cap_mi: MeshInstance3D = MeshInstance3D.new()
	cap_mi.name = "NeedleCenterCap"
	var c_cm: CylinderMesh = CylinderMesh.new()
	c_cm.top_radius = 0.007
	c_cm.bottom_radius = 0.007
	c_cm.height = 0.005
	cap_mi.mesh = c_cm
	cap_mi.material_override = _mat_bakelite
	cap_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_manometer_needle.add_child(cap_mi)


func _build_seal_status_lamp() -> void:
	_seal_lamp_mat = StandardMaterial3D.new()
	_seal_lamp_mat.albedo_color = Color("#ffb000") * 0.55
	_seal_lamp_mat.roughness = 0.16
	_seal_lamp_mat.metallic = 0.08
	_seal_lamp_mat.emission_enabled = true
	_seal_lamp_mat.emission = Color("#ffb000")
	_seal_lamp_mat.emission_energy_multiplier = 0.35

	_seal_lamp_mesh = MeshInstance3D.new()
	_seal_lamp_mesh.name = "EqualizedStatusLampDome"
	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.025
	sm.height = 0.030
	sm.radial_segments = 16
	sm.rings = 8
	_seal_lamp_mesh.mesh = sm
	_seal_lamp_mesh.material_override = _seal_lamp_mat
	_seal_lamp_mesh.position = Vector3(0.025, 0.110, 0.056)
	_seal_lamp_mesh.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	_deck_anchor.add_child(_seal_lamp_mesh)

	_seal_status_label = _add_flush_label(
		_deck_anchor,
		"SealStatusText",
		"0 BAR",
		_get_english_font(),
		18,
		0.00072,
		Color("#e6dec3"),
		Vector3(0.025, 0.052, 0.042)
	)


func _build_push_buttons() -> void:
	var eng: Font = _get_english_font()
	var specs: Array[Dictionary] = [
		{"id": "forward", "pos": Vector3(-0.60, 0.085, 0.055), "size": Vector3(0.082, 0.080, 0.022), "col": Color("#233029"), "em": Color("#33ff66"), "lbl": "▲\nFORWARD", "lbl_col": Color("#e6dec3"), "fsize": 19},
		{"id": "backward", "pos": Vector3(-0.60, -0.125, 0.055), "size": Vector3(0.082, 0.080, 0.022), "col": Color("#233029"), "em": Color("#33ff66"), "lbl": "▼\nBACKWARD", "lbl_col": Color("#e6dec3"), "fsize": 17},
		{"id": "left", "pos": Vector3(-0.71, -0.02, 0.055), "size": Vector3(0.082, 0.080, 0.022), "col": Color("#233029"), "em": Color("#33ff66"), "lbl": "◄\nLEFT", "lbl_col": Color("#e6dec3"), "fsize": 20},
		{"id": "right", "pos": Vector3(-0.49, -0.02, 0.055), "size": Vector3(0.082, 0.080, 0.022), "col": Color("#233029"), "em": Color("#33ff66"), "lbl": "►\nRIGHT", "lbl_col": Color("#e6dec3"), "fsize": 20},
		{"id": "clamp_seal", "pos": Vector3(-0.06, -0.015, 0.058), "size": Vector3(0.184, 0.066, 0.022), "col": Color("#7c1b15"), "em": Color("#ffb000"), "lbl": "▼ CLAMP\n& SEAL", "lbl_col": Color("#fff2cc"), "fsize": 19},
		{"id": "unclamp_raise", "pos": Vector3(-0.06, -0.125, 0.056), "size": Vector3(0.184, 0.066, 0.022), "col": Color("#2b3632"), "em": Color("#33ff66"), "lbl": "▲ UNCLAMP\n& RAISE", "lbl_col": Color("#e6dec3"), "fsize": 19},
		{"id": "load_fresh", "pos": Vector3(0.645, 0.055, 0.056), "size": Vector3(0.154, 0.090, 0.022), "col": Color("#223a2c"), "em": Color("#33ff66"), "lbl": "1. LOAD\nFRESH", "lbl_col": Color("#e6dec3"), "fsize": 20},
		{"id": "extract_spent", "pos": Vector3(0.875, 0.055, 0.056), "size": Vector3(0.154, 0.090, 0.022), "col": Color("#4a3106"), "em": Color("#ffb000"), "lbl": "2. EXTRACT\nSPENT", "lbl_col": Color("#fff2cc"), "fsize": 19},
		{"id": "insert_fresh", "pos": Vector3(0.645, -0.085, 0.056), "size": Vector3(0.154, 0.090, 0.022), "col": Color("#2c4620"), "em": Color("#33ff66"), "lbl": "3. INSERT\nFRESH", "lbl_col": Color("#e6dec3"), "fsize": 19},
		{"id": "drop_pool", "pos": Vector3(0.875, -0.085, 0.056), "size": Vector3(0.154, 0.090, 0.022), "col": Color("#1d3345"), "em": Color("#3b7cff"), "lbl": "4. DROP IN\nPOOL", "lbl_col": Color("#e6dec3"), "fsize": 19},
	]

	for sp: Dictionary in specs:
		var bid: String = str(sp["id"])
		var bpos: Vector3 = sp["pos"] as Vector3
		var bsize: Vector3 = sp["size"] as Vector3
		var base_col: Color = sp["col"] as Color
		var em_col: Color = sp["em"] as Color

		var cap_pivot: Node3D = Node3D.new()
		cap_pivot.name = "BtnPivot_%s" % bid
		cap_pivot.position = bpos
		_deck_anchor.add_child(cap_pivot)

		var cap_mat: StandardMaterial3D = StandardMaterial3D.new()
		cap_mat.albedo_color = base_col
		cap_mat.roughness = 0.72
		cap_mat.metallic = 0.08
		cap_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		cap_mat.emission_enabled = true
		cap_mat.emission = em_col
		cap_mat.emission_energy_multiplier = 0.08

		var cap_mi: MeshInstance3D = MeshInstance3D.new()
		cap_mi.name = "CapMesh"
		var bm: BoxMesh = BoxMesh.new()
		bm.size = bsize
		cap_mi.mesh = bm
		cap_mi.material_override = cap_mat
		cap_pivot.add_child(cap_mi)

		var cap_lbl: Label3D = _add_flush_label(
			cap_pivot,
			"CapLabel",
			str(sp["lbl"]),
			eng,
			int(sp["fsize"]),
			0.00072,
			sp["lbl_col"] as Color,
			Vector3(0.0, 0.0, bsize.z * 0.5 + 0.003)
		)
		cap_lbl.shaded = true
		cap_lbl.outline_size = 5
		cap_lbl.outline_modulate = Color("#050605")

		var body: StaticBody3D = StaticBody3D.new()
		body.name = "BtnInteractBody_%s" % bid
		body.collision_layer = 1 << 1
		body.collision_mask = 0
		body.set_meta("rzm_btn_id", bid)
		cap_pivot.add_child(body)

		var cshape: CollisionShape3D = CollisionShape3D.new()
		cshape.name = "BtnHitBox"
		var box_shape: BoxShape3D = BoxShape3D.new()
		box_shape.size = Vector3(maxf(bsize.x + 0.018, 0.10), maxf(bsize.y + 0.018, 0.08), 0.09)
		cshape.shape = box_shape
		cshape.position = Vector3(0.0, 0.0, 0.02)
		body.add_child(cshape)

		_buttons[bid] = {
			"pivot": cap_pivot,
			"body": body,
			"mat": cap_mat,
			"base_pos": bpos,
			"base_col": base_col,
			"em_col": em_col,
			"tween": null,
			"pressed": false,
		}


func _build_spaker_levers() -> void:
	var lever_specs: Array[Dictionary] = [
		{"id": "bridge", "pos": Vector3(-1.11, 0.005, 0.042), "knob_col": Color("#141414"), "band_col": Color("#ffb000"), "init_frac": 0.0},
		{"id": "trolley", "pos": Vector3(-0.94, 0.005, 0.042), "knob_col": Color("#141414"), "band_col": Color("#33ff66"), "init_frac": 0.0},
		{"id": "snout_seal", "pos": Vector3(0.195, -0.005, 0.042), "knob_col": Color("#141414"), "band_col": Color("#ff2a2a"), "init_frac": 0.0},
	]
	for sp: Dictionary in lever_specs:
		var lid: String = str(sp["id"])
		var lpos: Vector3 = sp["pos"] as Vector3

		var boot_mi: MeshInstance3D = MeshInstance3D.new()
		boot_mi.name = "LeverBoot_%s" % lid
		var boot_cm: CylinderMesh = CylinderMesh.new()
		boot_cm.top_radius = 0.016
		boot_cm.bottom_radius = 0.024
		boot_cm.height = 0.022
		boot_cm.radial_segments = 14
		boot_mi.mesh = boot_cm
		boot_mi.material_override = _mat_bakelite
		boot_mi.position = lpos + Vector3(0.0, 0.0, 0.008)
		boot_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		_deck_anchor.add_child(boot_mi)

		var pivot: Node3D = Node3D.new()
		pivot.name = "LeverPivot_%s" % lid
		pivot.position = lpos
		_deck_anchor.add_child(pivot)

		var shaft_mi: MeshInstance3D = MeshInstance3D.new()
		shaft_mi.name = "LeverShaft"
		var shaft_cm: CylinderMesh = CylinderMesh.new()
		shaft_cm.top_radius = 0.0085
		shaft_cm.bottom_radius = 0.0095
		shaft_cm.height = 0.115
		shaft_cm.radial_segments = 14
		shaft_mi.mesh = shaft_cm
		shaft_mi.material_override = _mat_stainless
		shaft_mi.position = Vector3(0.0, 0.0, 0.058)
		shaft_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		pivot.add_child(shaft_mi)

		var band_mat: StandardMaterial3D = StandardMaterial3D.new()
		band_mat.albedo_color = sp["band_col"] as Color
		band_mat.roughness = 0.36
		band_mat.emission_enabled = true
		band_mat.emission = sp["band_col"] as Color
		band_mat.emission_energy_multiplier = 0.25

		var band_mi: MeshInstance3D = MeshInstance3D.new()
		band_mi.name = "LeverColorCollar"
		var band_cm: CylinderMesh = CylinderMesh.new()
		band_cm.top_radius = 0.016
		band_cm.bottom_radius = 0.014
		band_cm.height = 0.016
		band_cm.radial_segments = 16
		band_mi.mesh = band_cm
		band_mi.material_override = band_mat
		band_mi.position = Vector3(0.0, 0.0, 0.106)
		band_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		pivot.add_child(band_mi)

		var knob_mat: StandardMaterial3D = StandardMaterial3D.new()
		knob_mat.albedo_color = sp["knob_col"] as Color
		knob_mat.roughness = 0.28
		knob_mat.metallic = 0.08
		knob_mat.emission_enabled = true
		knob_mat.emission = sp["band_col"] as Color
		knob_mat.emission_energy_multiplier = 0.05

		var knob_mi: MeshInstance3D = MeshInstance3D.new()
		knob_mi.name = "LeverBakeliteKnob"
		var knob_bm: BoxMesh = BoxMesh.new()
		knob_bm.size = Vector3(0.058, 0.028, 0.032)
		knob_mi.mesh = knob_bm
		knob_mi.material_override = knob_mat
		knob_mi.position = Vector3(0.0, 0.0, 0.126)
		pivot.add_child(knob_mi)

		var lbody: StaticBody3D = StaticBody3D.new()
		lbody.name = "LeverInteractBody_%s" % lid
		lbody.collision_layer = 1 << 1
		lbody.collision_mask = 0
		lbody.set_meta("rzm_lever_id", lid)
		pivot.add_child(lbody)

		var cshape: CollisionShape3D = CollisionShape3D.new()
		cshape.name = "LeverHitBox"
		var box: BoxShape3D = BoxShape3D.new()
		box.size = Vector3(0.105, 0.16, 0.16)
		cshape.shape = box
		cshape.position = Vector3(0.0, 0.0, 0.085)
		lbody.add_child(cshape)

		_levers[lid] = {
			"pivot": pivot,
			"body": lbody,
			"knob_mat": knob_mat,
			"band_mat": band_mat,
			"band_col": sp["band_col"] as Color,
			"frac": float(sp["init_frac"]),
			"tween": null,
		}
		_apply_lever_pose(lid, float(sp["init_frac"]))


func _build_fresh_stock_readout() -> void:
	var eng: Font = _get_english_font()
	var stk_basis: Basis = Basis(Vector3.RIGHT, deg_to_rad(-26.0))
	var stk_origin: Vector3 = Vector3(-0.49, 1.045, -0.16)
	var stk_root: Node3D = Node3D.new()
	stk_root.name = "FreshMagStockReadout"
	stk_root.position = stk_origin
	stk_root.basis = stk_basis
	add_child(stk_root)

	_add_flush_label(stk_root, "FreshStockHeader", "FRESH MAG STOCK", eng, 16, 0.00068, Color("#e6dec3"), Vector3(0.0, 0.048, 0.013))

	_stock_lamps.clear()
	for si: int in range(4):
		var lx_o: float = -0.12 + float(si) * 0.062
		var lmat: StandardMaterial3D = StandardMaterial3D.new()
		lmat.albedo_color = Color("#33ff66")
		lmat.roughness = 0.18
		lmat.emission_enabled = true
		lmat.emission = Color("#33ff66")
		lmat.emission_energy_multiplier = 0.3

		var lmi: MeshInstance3D = MeshInstance3D.new()
		lmi.name = "StockLampDome_%d" % si
		var sm: SphereMesh = SphereMesh.new()
		sm.radius = 0.013
		sm.height = 0.016
		sm.radial_segments = 14
		sm.rings = 8
		lmi.mesh = sm
		lmi.material_override = lmat
		lmi.position = Vector3(lx_o, 0.0, 0.018)
		lmi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		stk_root.add_child(lmi)

		_add_flush_label(stk_root, "StockLampNum_%d" % si, str(si + 1), eng, 12, 0.00062, Color("#e6dec3"), Vector3(lx_o, -0.028, 0.014))
		_stock_lamps.append({"mesh": lmi, "mat": lmat})

	_restock_warn_mat = StandardMaterial3D.new()
	_restock_warn_mat.albedo_color = Color("#3d1212")
	_restock_warn_mat.roughness = 0.18
	_restock_warn_mat.emission_enabled = true
	_restock_warn_mat.emission = Color("#ff2a2a")
	_restock_warn_mat.emission_energy_multiplier = 0.15

	_restock_warn_mesh = MeshInstance3D.new()
	_restock_warn_mesh.name = "RestockRequiredLampDome"
	var wm: SphereMesh = SphereMesh.new()
	wm.radius = 0.015
	wm.height = 0.018
	wm.radial_segments = 14
	wm.rings = 8
	_restock_warn_mesh.mesh = wm
	_restock_warn_mesh.material_override = _restock_warn_mat
	_restock_warn_mesh.position = Vector3(0.145, 0.0, 0.019)
	_restock_warn_mesh.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	stk_root.add_child(_restock_warn_mesh)

	_add_flush_label(stk_root, "RestockWarnLabel", "RESTOCK\nREQ.", eng, 11, 0.00055, Color("#ff6b4a"), Vector3(0.145, -0.032, 0.014))


func _build_elena_channel_selector() -> void:
	var eng: Font = _get_english_font()
	var eln_basis: Basis = Basis(Vector3.RIGHT, deg_to_rad(-26.0))
	var eln_root: Node3D = Node3D.new()
	eln_root.name = "ElenaChannelMimicSelector"
	eln_root.position = Vector3(0.58, 1.045, -0.16)
	eln_root.basis = eln_basis
	add_child(eln_root)

	_add_flush_label(eln_root, "ElenaSelectHeader", "ELENA CHANNEL SELECT", eng, 16, 0.00068, Color("#ffb000"), Vector3(0.0, 0.054, 0.013))

	_channel_selectors.clear()
	for ci: int in range(RBMKRefuelState.HERO_CHANNEL_ORDER.size()):
		var ch_id: String = RBMKRefuelState.HERO_CHANNEL_ORDER[ci]
		var cx_o: float = -0.195 + float(ci) * 0.130
		var b_pos: Vector3 = Vector3(cx_o, -0.008, 0.018)

		var piv: Node3D = Node3D.new()
		piv.name = "ChannelBtnPivot_%s" % ch_id.replace("-", "_")
		piv.position = b_pos
		eln_root.add_child(piv)

		var bmat: StandardMaterial3D = StandardMaterial3D.new()
		bmat.albedo_color = Color("#24332c")
		bmat.roughness = 0.68
		bmat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		bmat.emission_enabled = true
		bmat.emission = Color("#33ff66")
		bmat.emission_energy_multiplier = 0.15

		var bmi: MeshInstance3D = MeshInstance3D.new()
		bmi.name = "ChannelBtnCap"
		var bbm: BoxMesh = BoxMesh.new()
		bbm.size = Vector3(0.092, 0.042, 0.016)
		bmi.mesh = bbm
		bmi.material_override = bmat
		piv.add_child(bmi)

		var ch_lbl: Label3D = _add_flush_label(piv, "ChannelBtnLbl", ch_id, eng, 16, 0.00066, Color("#e6dec3"), Vector3(0.0, 0.0, 0.010))
		ch_lbl.outline_size = 4
		ch_lbl.outline_modulate = Color("#080a09")

		var cbody: StaticBody3D = StaticBody3D.new()
		cbody.name = "ChannelSelectBody_%s" % ch_id.replace("-", "_")
		cbody.collision_layer = 1 << 1
		cbody.collision_mask = 0
		cbody.set_meta("rzm_channel_id", ch_id)
		piv.add_child(cbody)

		var cshape: CollisionShape3D = CollisionShape3D.new()
		cshape.name = "ChannelHitBox"
		var cbox: BoxShape3D = BoxShape3D.new()
		cbox.size = Vector3(0.11, 0.075, 0.08)
		cshape.shape = cbox
		cshape.position = Vector3(0.0, 0.0, 0.02)
		cbody.add_child(cshape)

		var jmat: StandardMaterial3D = StandardMaterial3D.new()
		jmat.albedo_color = Color("#ff8a1e")
		jmat.roughness = 0.16
		jmat.emission_enabled = true
		jmat.emission = Color("#ff8a1e")
		jmat.emission_energy_multiplier = 0.6

		var jmi: MeshInstance3D = MeshInstance3D.new()
		jmi.name = "ChannelStatusJewel_%s" % ch_id.replace("-", "_")
		var jsm: SphereMesh = SphereMesh.new()
		jsm.radius = 0.010
		jsm.height = 0.012
		jsm.radial_segments = 12
		jsm.rings = 6
		jmi.mesh = jsm
		jmi.material_override = jmat
		jmi.position = Vector3(cx_o, -0.048, 0.017)
		jmi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		eln_root.add_child(jmi)

		_channel_selectors[ch_id] = {
			"pivot": piv,
			"body": cbody,
			"btn_mat": bmat,
			"jewel_mat": jmat,
			"label": ch_lbl,
			"base_pos": b_pos,
			"tween": null,
		}


func _build_hoist_drum_roller() -> void:
	# Right outer wing Hoist Drum window at Blender (1.08, 0.22, 1.02) -> Godot (1.08, 1.02, -0.22)
	_hoist_drum_roller = MeshInstance3D.new()
	_hoist_drum_roller.name = "HoistCableDrumIndicator"
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.064
	cm.bottom_radius = 0.064
	cm.height = 0.19
	cm.radial_segments = 20
	_hoist_drum_roller.mesh = cm
	_hoist_drum_roller.material_override = _mat_yellow
	_hoist_drum_roller.position = Vector3(1.08, 1.02, -0.22)
	_hoist_drum_roller.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	add_child(_hoist_drum_roller)


func _build_diegetic_optical_crt() -> void:
	_bore_cam_vp = SubViewport.new()
	_bore_cam_vp.name = "RZMOpticalBoreViewport"
	_bore_cam_vp.size = Vector2i(512, 384)
	_bore_cam_vp.transparent_bg = false
	_bore_cam_vp.disable_3d = false
	_bore_cam_vp.own_world_3d = false
	_bore_cam_vp.msaa_3d = Viewport.MSAA_DISABLED
	_bore_cam_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	_bore_cam_vp.positional_shadow_atlas_size = 0
	_bore_cam_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_bore_cam_vp)

	_bore_cam_env = Environment.new()
	_bore_cam_env.background_mode = Environment.BG_COLOR
	_bore_cam_env.background_color = Color("#030b05")
	_bore_cam_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_bore_cam_env.ambient_light_color = Color("#8fb89c")
	_bore_cam_env.ambient_light_energy = 0.22
	_bore_cam_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_bore_cam_env.glow_enabled = false
	_bore_cam_env.ssao_enabled = false
	_bore_cam_env.ssr_enabled = false
	_bore_cam_env.sdfgi_enabled = false
	_bore_cam_env.volumetric_fog_enabled = false

	_bore_feed_cam = Camera3D.new()
	_bore_feed_cam.name = "RZMOpticalBoreFeedCam"
	_bore_feed_cam.fov = 56.0
	_bore_feed_cam.near = 0.25
	_bore_feed_cam.far = 20.0
	_bore_feed_cam.cull_mask = 1
	_bore_feed_cam.environment = _bore_cam_env
	_bore_feed_cam.current = true
	_bore_cam_vp.add_child(_bore_feed_cam)

	_crt_composite_vp = SubViewport.new()
	_crt_composite_vp.name = "RZMCRTCompositeViewport"
	_crt_composite_vp.size = Vector2i(640, 480)
	_crt_composite_vp.transparent_bg = false
	_crt_composite_vp.disable_3d = true
	_crt_composite_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_crt_composite_vp)

	var sh: Shader = Shader.new()
	sh.code = """
shader_type canvas_item;
void fragment() {
	vec3 src = texture(TEXTURE, UV).rgb;
	float lum = dot(src, vec3(0.299, 0.587, 0.114));
	lum = smoothstep(0.03, 0.62, lum);
	lum = pow(clamp(lum * 1.15 + 0.02, 0.0, 1.0), 0.90);
	float cherenkov = smoothstep(0.04, 0.22, src.b - src.r * 0.85);
	float scan = (mod(floor(UV.y * 480.0), 2.0) < 0.5) ? 0.84 : 1.0;
	vec2 vig_uv = UV * 2.0 - 1.0;
	float vig = clamp(1.0 - dot(vig_uv, vig_uv) * 0.20, 0.42, 1.0);
	vec3 dark_bezel = vec3(0.0235, 0.102, 0.047);
	vec3 phosphor = vec3(0.20, 1.00, 0.40);
	vec3 col = mix(dark_bezel, phosphor, lum);
	col = mix(col, vec3(0.42, 1.0, 0.96), cherenkov * 0.88);
	col = col * scan * vig;
	COLOR = vec4(col, 1.0);
}
"""
	_crt_feed_shader_mat = ShaderMaterial.new()
	_crt_feed_shader_mat.shader = sh

	_crt_feed_sprite = Sprite2D.new()
	_crt_feed_sprite.name = "BoreFeedSprite"
	_crt_feed_sprite.centered = false
	_crt_feed_sprite.texture = _bore_cam_vp.get_texture()
	_crt_feed_sprite.scale = Vector2(640.0 / 512.0, 480.0 / 384.0)
	_crt_feed_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_crt_feed_sprite.material = _crt_feed_shader_mat
	_crt_composite_vp.add_child(_crt_feed_sprite)

	_crt_reticle_drawer = _CRTReticleDrawer.new()
	_crt_reticle_drawer.name = "CRTReticleTelemetry"
	_crt_reticle_drawer.setup(_state, _get_english_font(), _bore_feed_cam)
	_crt_composite_vp.add_child(_crt_reticle_drawer)

	var crt_nrm: Vector3 = Basis(Vector3.RIGHT, deg_to_rad(-35.0)) * Vector3(0.0, 0.0, 1.0)
	_crt_screen_mat = StandardMaterial3D.new()
	_crt_screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_crt_screen_mat.albedo_texture = _crt_composite_vp.get_texture()
	_crt_screen_mat.albedo_color = Color.WHITE
	_crt_screen_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_crt_screen_mat.emission_enabled = true
	_crt_screen_mat.emission_texture = _crt_composite_vp.get_texture()
	_crt_screen_mat.emission = Color.WHITE
	_crt_screen_mat.emission_energy_multiplier = 1.18

	_crt_screen_quad = MeshInstance3D.new()
	_crt_screen_quad.name = "DeskCRTScreenQuad"
	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.42, 0.30)
	_crt_screen_quad.mesh = qm
	_crt_screen_quad.material_override = _crt_screen_mat
	_crt_screen_quad.position = Vector3(0.0, 1.01, -0.16) + crt_nrm * 0.002
	_crt_screen_quad.rotation_degrees = Vector3(-35.0, 0.0, 0.0)
	_crt_screen_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_crt_screen_quad)

	_crt_bounce_light = OmniLight3D.new()
	_crt_bounce_light.name = "CRTPhosphorBounceLight"
	_crt_bounce_light.position = _crt_screen_quad.position + crt_nrm * 0.16
	_crt_bounce_light.light_color = Sector84Types.COLOR_CRT_PHOSPHOR
	_crt_bounce_light.light_energy = 0.22
	_crt_bounce_light.omni_range = 1.4
	_crt_bounce_light.omni_attenuation = 2.0
	_crt_bounce_light.shadow_enabled = false
	_crt_bounce_light.light_volumetric_fog_energy = 0.0
	add_child(_crt_bounce_light)


func _is_rzm_powered() -> bool:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("is_circuit_powered"):
		return bool(gs.call("is_circuit_powered", "rzm_crane"))
	return true


func _on_hv_power_changed_breaker(_isolated: bool) -> void:
	if not _is_rzm_powered() and _gantry != null:
		_gantry.set_drive_commands(0.0, 0.0)
	_crt_dirty = true


func _on_hv_power_changed_fuse(cid: String, _fstate: Sector84Types.FuseState) -> void:
	if cid == "rzm_crane":
		if not _is_rzm_powered() and _gantry != null:
			_gantry.set_drive_commands(0.0, 0.0)
		_crt_dirty = true


func _process(delta: float) -> void:
	_pulse_phase += delta
	if _fault_flash_timer > 0.0:
		_fault_flash_timer = maxf(0.0, _fault_flash_timer - delta)
		_crt_dirty = true

	var powered: bool = _is_rzm_powered()
	if not powered and _gantry != null:
		_gantry.set_drive_commands(0.0, 0.0)
	if is_instance_valid(_crt_bounce_light):
		if powered:
			_crt_bounce_light.light_color = Sector84Types.COLOR_CRT_PHOSPHOR
			_crt_bounce_light.light_energy = 0.22
		else:
			_crt_bounce_light.light_color = Sector84Types.COLOR_ALARM_RED
			_crt_bounce_light.light_energy = 0.14

	if not Engine.is_editor_hint() and not _is_qa_smoke_active():
		_update_hover_highlight()

	if _is_crt_relevant():
		_update_button_and_lamp_visuals()

	_crt_refresh_accum += delta
	if _crt_refresh_accum >= (1.0 / CRT_REFRESH_HZ) or _crt_dirty:
		_crt_refresh_accum = 0.0
		if _is_crt_relevant():
			force_crt_refresh()


func _update_hover_highlight() -> void:
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var screen_pos: Vector2 = vp.get_mouse_position()
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		screen_pos = vp.get_visible_rect().size * 0.5
	var hit: Dictionary = _raycast_control_hit(screen_pos)
	var kind: String = str(hit.get("kind", ""))
	var cid: String = str(hit.get("id", ""))
	var next_btn: String = cid if kind == "button" else ""
	var next_lev: String = cid if kind == "lever" else ""
	var next_ch: String = cid if kind == "channel" else ""
	if next_btn != _hovered_btn_id or next_lev != _hovered_lever_id or next_ch != _hovered_channel_id:
		_hovered_btn_id = next_btn
		_hovered_lever_id = next_lev
		_hovered_channel_id = next_ch
		_update_button_and_lamp_visuals()


func _is_crt_relevant() -> bool:
	var vp: Viewport = get_viewport()
	if vp == null:
		return false
	var cam: Camera3D = vp.get_camera_3d()
	if cam == null:
		return false
	return cam.global_position.distance_squared_to(global_position) <= 49.0 or _crt_dirty


func force_crt_refresh() -> void:
	_crt_dirty = false
	if _gantry != null and is_instance_valid(_bore_feed_cam):
		var src_cam: Camera3D = _gantry.get_optical_bore_camera()
		if src_cam != null:
			_bore_feed_cam.global_transform = src_cam.global_transform
			_bore_feed_cam.fov = src_cam.fov
	if is_instance_valid(_bore_cam_vp):
		_bore_cam_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	if is_instance_valid(_crt_reticle_drawer):
		_crt_reticle_drawer.set_power_ok(_is_rzm_powered())
		_crt_reticle_drawer.set_fault_state(_fault_flash_timer > 0.0, _last_fault_text)
		_crt_reticle_drawer.set_pulse_phase(_pulse_phase)
		_crt_reticle_drawer.queue_redraw()
	if is_instance_valid(_crt_composite_vp):
		_crt_composite_vp.render_target_update_mode = SubViewport.UPDATE_ONCE


func _is_qa_smoke_active() -> bool:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and bool(gs.get("qa_smoke_mode")):
		return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or _is_qa_smoke_active():
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var screen_pos: Vector2 = mb.position
				if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
					screen_pos = get_viewport().get_visible_rect().size * 0.5
				var hit: Dictionary = _raycast_control_hit(screen_pos)
				var kind: String = str(hit.get("kind", ""))
				var cid: String = str(hit.get("id", ""))
				if kind == "lever" and not cid.is_empty():
					_begin_lever_drag(cid)
					get_viewport().set_input_as_handled()
				elif kind == "channel" and not cid.is_empty():
					_select_channel_button(cid)
					get_viewport().set_input_as_handled()
				elif kind == "button" and not cid.is_empty():
					_press_button(cid)
					get_viewport().set_input_as_handled()
			else:
				if not _dragging_lever_id.is_empty():
					_end_lever_drag()
					get_viewport().set_input_as_handled()
				elif not _held_btn_id.is_empty():
					_release_button(_held_btn_id)
					get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		if not _dragging_lever_id.is_empty():
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			_update_lever_drag(mm.relative.y)
			get_viewport().set_input_as_handled()


func _raycast_control_hit(screen_pos: Vector2) -> Dictionary:
	var vp: Viewport = get_viewport()
	if vp == null:
		return {}
	var cam: Camera3D = vp.get_camera_3d()
	if cam == null:
		return {}
	var world: World3D = get_world_3d()
	if world == null:
		return {}
	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * RAYCAST_MAX_DIST_M
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	var tree: SceneTree = get_tree()
	if tree != null and tree.current_scene != null:
		var op_node: CollisionObject3D = tree.current_scene.find_child("OperatorPlayer", true, false) as CollisionObject3D
		if op_node != null:
			query.exclude = [op_node.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return {}
	var col_obj: Object = hit.get("collider")
	if col_obj == null:
		return {}
	if col_obj.has_meta("rzm_lever_id"):
		var lid: String = str(col_obj.get_meta("rzm_lever_id"))
		if _levers.has(lid) and col_obj == (_levers[lid] as Dictionary).get("body"):
			return {"kind": "lever", "id": lid}
	if col_obj.has_meta("rzm_channel_id"):
		var ch_id: String = str(col_obj.get_meta("rzm_channel_id"))
		if _channel_selectors.has(ch_id) and col_obj == (_channel_selectors[ch_id] as Dictionary).get("body"):
			return {"kind": "channel", "id": ch_id}
	if col_obj.has_meta("rzm_btn_id"):
		var bid: String = str(col_obj.get_meta("rzm_btn_id"))
		if _buttons.has(bid) and col_obj == (_buttons[bid] as Dictionary).get("body"):
			return {"kind": "button", "id": bid}
	return {}


func _raycast_button_id(screen_pos: Vector2) -> String:
	var hit: Dictionary = _raycast_control_hit(screen_pos)
	if str(hit.get("kind", "")) == "button":
		return str(hit.get("id", ""))
	return ""


# ==============================================================================
# POINTER-DRAGGED 3D BAKELITE SPAKER LEVERS (Bridge, Trolley, SnoutSeal)
# ==============================================================================
func _begin_lever_drag(lever_id: String) -> void:
	if not _levers.has(lever_id):
		return
	if not _held_btn_id.is_empty():
		_release_button(_held_btn_id)
	var entry: Dictionary = _levers[lever_id] as Dictionary
	var tw: Tween = entry.get("tween") as Tween
	if tw != null and tw.is_valid():
		tw.kill()
	_dragging_lever_id = lever_id
	_lever_drag_start_frac = float(entry.get("frac", 0.0))
	_lever_drag_travel = 0.0
	_lever_drag_active_drive = false
	lever_detent_clanked.emit(lever_id)


func _update_lever_drag(rel_y: float) -> void:
	if _dragging_lever_id.is_empty() or not _levers.has(_dragging_lever_id):
		return
	var lid: String = _dragging_lever_id
	var entry: Dictionary = _levers[lid] as Dictionary
	var prev_frac: float = float(entry.get("frac", 0.0))
	var next_frac: float = prev_frac
	if lid == "snout_seal":
		# Drag DOWN (+rel_y) to clamp & seal (0.0 -> 1.0); drag UP (-rel_y) to vent & unclamp (1.0 -> 0.0)
		next_frac = clampf(prev_frac + (rel_y / LEVER_DRAG_PIXELS), 0.0, 1.0)
	else:
		# Spring-centered push/pull (-1.0 .. +1.0): mouse UP (-rel_y) pushes forward (+1.0), mouse DOWN pulls back (-1.0)
		next_frac = clampf(prev_frac - (rel_y / LEVER_DRAG_PIXELS), -1.0, 1.0)

	_lever_drag_travel += absf(next_frac - prev_frac)
	entry["frac"] = next_frac
	_apply_lever_pose(lid, next_frac)

	if lid == "bridge" or lid == "trolley":
		var moved: float = absf(next_frac - _lever_drag_start_frac)
		if moved >= LEVER_REJECT_THRESHOLD or _lever_drag_travel >= LEVER_REJECT_THRESHOLD:
			if not _lever_drag_active_drive:
				_lever_drag_active_drive = true
				lever_detent_clanked.emit(lid)
			if not _is_rzm_powered():
				if _gantry != null:
					_gantry.set_drive_commands(0.0, 0.0)
				_trigger_console_fault("NO 6KV POWER — CHECK RZM-488 FUSE")
				return
			if _gantry != null:
				if lid == "bridge":
					# Push forward (+frac) -> North (-Z_world); Pull back (-frac) -> South (+Z_world)
					_gantry.set_drive_commands(-next_frac, 0.0)
				else:
					# Push forward (+frac) -> East (+X_world); Pull back (-frac) -> West (-X_world)
					_gantry.set_drive_commands(0.0, next_frac)


func _end_lever_drag() -> void:
	if _dragging_lever_id.is_empty():
		return
	var lid: String = _dragging_lever_id
	_dragging_lever_id = ""
	var entry: Dictionary = _levers.get(lid, {}) as Dictionary
	var cur_frac: float = float(entry.get("frac", 0.0))
	var moved_frac: float = maxf(absf(cur_frac - _lever_drag_start_frac), _lever_drag_travel)
	var was_driving: bool = _lever_drag_active_drive
	_lever_drag_active_drive = false
	_lever_drag_travel = 0.0

	if lid == "bridge" or lid == "trolley":
		if _gantry != null:
			_gantry.set_drive_commands(0.0, 0.0)
		if was_driving:
			lever_detent_clanked.emit(lid)
		_snap_lever_visual(lid, 0.0, true)
		_update_button_and_lamp_visuals()
		_crt_dirty = true
		return

	# SnoutSealLever: reject single-click / sub-threshold nudge (< 0.25)
	if moved_frac < LEVER_REJECT_THRESHOLD:
		_snap_lever_visual("snout_seal", 1.0 if _snout_lever_latched_down else 0.0, true)
		return

	var started_down: bool = _lever_drag_start_frac >= 0.50
	if not started_down and cur_frac < 0.50:
		# Released before reaching midpoint detent when pulling down -> snap back cleanly without false fault
		_snap_lever_visual("snout_seal", 0.0, true)
		return
	if started_down and cur_frac >= 0.50:
		# Released before reaching midpoint detent when pushing up -> snap back cleanly without false fault
		_snap_lever_visual("snout_seal", 1.0, true)
		return

	if not _is_rzm_powered():
		_trigger_console_fault("NO 6KV POWER — CHECK RZM-488 FUSE")
		_snap_lever_visual("snout_seal", 1.0 if _snout_lever_latched_down else 0.0, true)
		return

	if cur_frac >= 0.50:
		if _state == null or _state.can_clamp_snout():
			_snout_lever_latched_down = true
			if _gantry != null:
				_gantry.set_snout_command(1.0)
			lever_detent_clanked.emit("snout_seal")
			_snap_lever_visual("snout_seal", 1.0, true)
		else:
			_trigger_console_fault(_diagnose_seal_fault())
			_snap_lever_visual("snout_seal", 1.0 if _snout_lever_latched_down else 0.0, true)
	else:
		if _state == null or _state.can_unclamp_snout():
			_snout_lever_latched_down = false
			if _gantry != null:
				_gantry.request_unclamp_and_raise()
			lever_detent_clanked.emit("snout_seal")
			_snap_lever_visual("snout_seal", 0.0, true)
		else:
			_trigger_console_fault(_diagnose_unclamp_fault())
			_snap_lever_visual("snout_seal", 1.0 if _snout_lever_latched_down else 0.0, true)
	_update_button_and_lamp_visuals()
	_crt_dirty = true


func _apply_lever_pose(lid: String, frac: float) -> void:
	if not _levers.has(lid):
		return
	var entry: Dictionary = _levers[lid] as Dictionary
	var piv: Node3D = entry.get("pivot") as Node3D
	if not is_instance_valid(piv):
		return
	if lid == "snout_seal":
		# 0.0 (up/vent) = -28 deg, 1.0 (down/seal) = +28 deg
		piv.rotation_degrees.x = lerpf(-28.0, 28.0, clampf(frac, 0.0, 1.0))
	else:
		# +1.0 (push fwd) = -30 deg, 0.0 = 0 deg, -1.0 (pull back) = +30 deg
		piv.rotation_degrees.x = -clampf(frac, -1.0, 1.0) * LEVER_MAX_TILT_DEG


func _snap_lever_visual(lid: String, target_frac: float, animate: bool) -> void:
	if not _levers.has(lid):
		return
	var entry: Dictionary = _levers[lid] as Dictionary
	var piv: Node3D = entry.get("pivot") as Node3D
	var old_tw: Tween = entry.get("tween") as Tween
	if old_tw != null and old_tw.is_valid():
		old_tw.kill()
	entry["frac"] = target_frac
	if not is_instance_valid(piv):
		return
	var target_deg: float = lerpf(-28.0, 28.0, clampf(target_frac, 0.0, 1.0)) if lid == "snout_seal" else (-clampf(target_frac, -1.0, 1.0) * LEVER_MAX_TILT_DEG)
	if animate and is_inside_tree():
		var tw: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(piv, "rotation_degrees:x", target_deg, 0.18)
		entry["tween"] = tw
	else:
		piv.rotation_degrees.x = target_deg


func _select_channel_button(channel_id: String) -> bool:
	if not _channel_selectors.has(channel_id):
		return false
	var entry: Dictionary = _channel_selectors[channel_id] as Dictionary
	var piv: Node3D = entry.get("pivot") as Node3D
	var base_pos: Vector3 = entry.get("base_pos") as Vector3
	var old_tw: Tween = entry.get("tween") as Tween
	if old_tw != null and old_tw.is_valid():
		old_tw.kill()
	if is_instance_valid(piv) and is_inside_tree():
		var tw: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(piv, "position", base_pos - Vector3(0.0, 0.0, 0.007), 0.06)
		tw.tween_property(piv, "position", base_pos, 0.11)
		entry["tween"] = tw
	button_pressed_clanked.emit("ch_" + channel_id)
	if _state != null:
		_state.set_active_channel(channel_id)
	active_channel_selected.emit(channel_id)
	_update_button_and_lamp_visuals()
	_crt_dirty = true
	return true


func get_button_targets() -> Dictionary:
	var out: Dictionary = {}
	for bid: String in _button_order:
		if _buttons.has(bid):
			out[bid] = (_buttons[bid] as Dictionary).get("body")
	return out


func get_lever_targets() -> Dictionary:
	var out: Dictionary = {}
	for lid: String in _lever_order:
		if _levers.has(lid):
			out[lid] = (_levers[lid] as Dictionary).get("body")
	return out


func get_channel_selector_targets() -> Dictionary:
	var out: Dictionary = {}
	for ch_id: String in RBMKRefuelState.HERO_CHANNEL_ORDER:
		if _channel_selectors.has(ch_id):
			out[ch_id] = (_channel_selectors[ch_id] as Dictionary).get("body")
	return out


func get_stock_lamp_states() -> Dictionary:
	var cnt: int = _state.fresh_well_stock_count if _state != null else 1
	return {
		"count": cnt,
		"restock_required": cnt <= 0,
	}


func qa_begin_lever_drag(lever_id: String) -> void:
	_begin_lever_drag(lever_id)


func qa_update_lever_drag(rel_y_px: float) -> void:
	_update_lever_drag(rel_y_px)


func qa_end_lever_drag() -> void:
	_end_lever_drag()


func qa_select_channel(channel_id: String) -> bool:
	return _select_channel_button(channel_id)


func qa_clear_fault_banner() -> void:
	_fault_flash_timer = 0.0
	_last_fault_text = ""
	_update_button_and_lamp_visuals()
	force_crt_refresh()


func simulate_button_interaction(btn_id: String, pressed: bool) -> bool:
	if not _buttons.has(btn_id):
		return false
	if pressed:
		_press_button(btn_id)
	else:
		_release_button(btn_id)
	return true


func _press_button(btn_id: String) -> void:
	if not _buttons.has(btn_id):
		return
	if not _held_btn_id.is_empty() and _held_btn_id != btn_id:
		_release_button(_held_btn_id)
	_held_btn_id = btn_id
	var entry: Dictionary = _buttons[btn_id] as Dictionary
	entry["pressed"] = true
	_animate_button_depth(btn_id, true)
	button_pressed_clanked.emit(btn_id)
	lever_detent_clanked.emit(btn_id)

	if not _is_rzm_powered():
		if _gantry != null:
			_gantry.set_drive_commands(0.0, 0.0)
		_last_fault_text = "NO 6KV POWER — CHECK RZM-488 FUSE"
		_fault_flash_timer = 2.6
		_update_button_and_lamp_visuals()
		_crt_dirty = true
		return

	match btn_id:
		"forward":
			if _gantry != null:
				_gantry.set_drive_commands(0.0, 1.0)
		"backward":
			if _gantry != null:
				_gantry.set_drive_commands(0.0, -1.0)
		"left":
			if _gantry != null:
				_gantry.set_drive_commands(-1.0, 0.0)
		"right":
			if _gantry != null:
				_gantry.set_drive_commands(1.0, 0.0)
		"clamp_seal":
			_handle_clamp_seal_press()
		"unclamp_raise":
			_handle_unclamp_raise_press()
		"load_fresh":
			_handle_load_fresh_press()
		"extract_spent":
			_handle_extract_spent_press()
		"insert_fresh":
			_handle_insert_fresh_press()
		"drop_pool":
			_handle_drop_pool_press()

	_update_button_and_lamp_visuals()
	_crt_dirty = true


func _release_button(btn_id: String) -> void:
	if not _buttons.has(btn_id):
		if _held_btn_id == btn_id:
			_held_btn_id = ""
		return
	var entry: Dictionary = _buttons[btn_id] as Dictionary
	var was_pressed: bool = bool(entry.get("pressed"))
	entry["pressed"] = false
	_animate_button_depth(btn_id, false)
	if was_pressed:
		button_released_clanked.emit(btn_id)
	if _held_btn_id == btn_id:
		_held_btn_id = ""

	if btn_id in ["forward", "backward", "left", "right"]:
		if _gantry != null:
			_gantry.set_drive_commands(0.0, 0.0)

	_update_button_and_lamp_visuals()
	_crt_dirty = true


func _handle_clamp_seal_press() -> void:
	if _state == null or _state.can_clamp_snout():
		_snout_lever_latched_down = true
		_snap_lever_visual("snout_seal", 1.0, true)
		if _gantry != null:
			_gantry.set_snout_command(1.0)
	else:
		_trigger_console_fault(_diagnose_seal_fault())


func _handle_unclamp_raise_press() -> void:
	if _state == null or _state.can_unclamp_snout():
		_snout_lever_latched_down = false
		_snap_lever_visual("snout_seal", 0.0, true)
		if _gantry != null:
			_gantry.request_unclamp_and_raise()
	else:
		_trigger_console_fault(_diagnose_unclamp_fault())


func _handle_load_fresh_press() -> void:
	if _state == null or _state.can_load_fresh_rod():
		if _gantry != null:
			_gantry.start_fresh_load_cycle()
	else:
		_trigger_console_fault(_diagnose_load_fresh_fault())


func _handle_extract_spent_press() -> void:
	if _state == null or _state.can_extract_spent_rod():
		if _gantry != null:
			_gantry.start_spent_extract_cycle()
	else:
		_trigger_console_fault(_diagnose_extract_spent_fault())


func _handle_insert_fresh_press() -> void:
	if _state == null or _state.can_insert_fresh_rod():
		if _gantry != null:
			_gantry.start_fresh_insert_cycle()
	else:
		_trigger_console_fault(_diagnose_insert_fresh_fault())


func _handle_drop_pool_press() -> void:
	if _state == null or _state.can_drop_in_pool():
		if _gantry != null:
			_gantry.start_pool_drop_cycle()
	else:
		_trigger_console_fault(_diagnose_drop_pool_fault())


func _diagnose_seal_fault() -> String:
	if _state == null:
		return "FAULT: INTERLOCK ACTIVE"
	if not _state.is_channel_clear_for_crane():
		return "FAULT: CLEAR CH %s FLOOR FIRST" % _state.active_channel_id
	if not _state.fresh_rod_in_cask:
		return "FAULT: LOAD FRESH ROD AT [F] WELL FIRST"
	if not _state.is_aligned_to_core():
		return "FAULT: ALIGN OVER [C] CH %s FIRST" % _state.active_channel_id
	if _state.snout_seal >= 0.95:
		return "FAULT: ALREADY SEALED ON CH %s" % _state.active_channel_id
	return "FAULT: INTERLOCK ACTIVE"


func _diagnose_unclamp_fault() -> String:
	if _state == null:
		return "FAULT: INTERLOCK ACTIVE"
	if _state.snout_seal < 0.95:
		return "FAULT: SNOUT ALREADY RAISED"
	if _state.hoist_norm > 0.05 or _state.grapple_extracting or _state.drum_indexing:
		return "FAULT: OPERATION IN PROGRESS"
	if _state.rod_in_cask and not _state.fresh_rod_inserted:
		return "FAULT: PRESS [3. INSERT FRESH] BEFORE UNCLAMPING"
	return "FAULT: CANNOT UNCLAMP NOW"


func _diagnose_load_fresh_fault() -> String:
	if _state == null:
		return "FAULT: INTERLOCK ACTIVE"
	if _state.fresh_rod_in_cask or _state.fresh_rod_inserted:
		return "FAULT: SLOT B FRESH ROD ALREADY LOADED"
	if not _state.fresh_well_has_stock or _state.fresh_well_stock_count <= 0:
		return "FRESH MAGAZINE EMPTY - CALL RAIL RESTOCK"
	if not _state.is_channel_clear_for_crane():
		return "FAULT: CLEAR CH %s FLOOR FIRST" % _state.active_channel_id
	if not _state.is_aligned_to_fresh_well():
		return "FAULT: ALIGN OVER [F] FRESH WELL FIRST"
	return "FAULT: UNSEAL SNOUT FIRST"


func _diagnose_extract_spent_fault() -> String:
	if _state == null:
		return "FAULT: INTERLOCK ACTIVE"
	if _state.snout_seal < 0.95:
		return "FAULT: CLAMP & SEAL ON [C] FIRST"
	if not _state.pressure_equalized:
		return "FAULT: EQUALIZE TO 70 BAR FIRST"
	if _state.rod_in_cask:
		return "FAULT: SPENT ROD ALREADY IN SLOT A"
	return "FAULT: CANNOT EXTRACT NOW"


func _diagnose_insert_fresh_fault() -> String:
	if _state == null:
		return "FAULT: INTERLOCK ACTIVE"
	if _state.snout_seal < 0.95:
		return "FAULT: CLAMP & SEAL ON [C] FIRST"
	if not _state.pressure_equalized:
		return "FAULT: EQUALIZE TO 70 BAR FIRST"
	if not _state.rod_in_cask:
		return "FAULT: PRESS [2. EXTRACT SPENT] FIRST"
	if _state.fresh_rod_inserted:
		return "FAULT: FRESH ROD ALREADY INSERTED"
	return "FAULT: CANNOT INSERT FRESH NOW"


func _diagnose_drop_pool_fault() -> String:
	if _state == null:
		return "FAULT: INTERLOCK ACTIVE"
	if not _state.rod_in_cask:
		return "FAULT: NO SPENT ROD IN SLOT A"
	if not _state.fresh_rod_inserted:
		return "FAULT: INSERT FRESH ROD AT [C] FIRST"
	if _state.snout_seal > 0.05:
		return "FAULT: UNCLAMP SNOUT FIRST"
	if not _state.is_aligned_to_pool():
		return "FAULT: ALIGN OVER [P] POOL FIRST"
	return "FAULT: CANNOT DROP IN POOL NOW"


func _trigger_console_fault(msg: String) -> void:
	_last_fault_text = msg
	_fault_flash_timer = 1.6
	if _state != null:
		_state.emit_interlock_fault(msg)
	_update_button_and_lamp_visuals()
	_crt_dirty = true


func _animate_button_depth(btn_id: String, pressed: bool) -> void:
	if not _buttons.has(btn_id):
		return
	var entry: Dictionary = _buttons[btn_id] as Dictionary
	var pivot: Node3D = entry.get("pivot") as Node3D
	if pivot == null:
		return
	var old_tw: Tween = entry.get("tween") as Tween
	if old_tw != null and old_tw.is_valid():
		old_tw.kill()
	var base_pos: Vector3 = entry.get("base_pos") as Vector3
	var target_pos: Vector3 = base_pos - Vector3(0.0, 0.0, BUTTON_PRESS_STROKE_M if pressed else 0.0)
	var tw: Tween = create_tween().set_trans(Tween.TRANS_BACK if not pressed else Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(pivot, "position", target_pos, 0.08 if pressed else 0.12)
	entry["tween"] = tw


func _on_interlock_fault(reason: String) -> void:
	_last_fault_text = reason if not reason.is_empty() else "FAULT: INTERLOCK"
	_fault_flash_timer = 1.6
	_update_button_and_lamp_visuals()
	_crt_dirty = true


func _on_state_dirty_stage(_new_stage: RBMKRefuelState.Stage) -> void:
	_sync_from_state()
	_crt_dirty = true


func _on_state_dirty_pose(_wx: float, _wz: float, _seal: float, _hoist: float) -> void:
	_sync_from_state()
	_crt_dirty = true


func _on_state_dirty_pressure(_bar: float, _eq: bool) -> void:
	_sync_from_state()
	_crt_dirty = true


func _on_state_dirty_slots(_spent: bool, _fresh: bool) -> void:
	_sync_from_state()
	_crt_dirty = true


func _on_state_dirty_rad(_level: float, _pos: Vector3) -> void:
	_crt_dirty = true


func _on_state_dirty_channel(_ch_id: String) -> void:
	_sync_from_state()
	_crt_dirty = true


func _on_state_dirty_stock(_cnt: int, _cap: int) -> void:
	_sync_from_state()
	_crt_dirty = true


func _on_state_dirty_stage_empty() -> void:
	_sync_from_state()
	_crt_dirty = true


func _sync_from_state() -> void:
	if _state != null:
		if is_instance_valid(_hoist_drum_roller):
			_hoist_drum_roller.rotation_degrees.x = _state.hoist_norm * 360.0
		if is_instance_valid(_manometer_needle):
			var bar_frac: float = clampf(_state.seal_pressure_bar / 80.0, 0.0, 1.0)
			_manometer_needle.rotation_degrees.z = lerpf(135.0, -135.0, bar_frac)
		var seal_down: bool = _state.snout_seal >= 0.50
		if seal_down != _snout_lever_latched_down and _dragging_lever_id != "snout_seal":
			_snout_lever_latched_down = seal_down
			_snap_lever_visual("snout_seal", 1.0 if seal_down else 0.0, false)
	_update_button_and_lamp_visuals()


func _is_button_ready(bid: String) -> bool:
	if _state == null:
		return false
	match bid:
		"load_fresh":
			return _state.can_load_fresh_rod()
		"clamp_seal":
			return _state.can_clamp_snout() and _state.snout_seal < 0.95
		"extract_spent":
			return _state.can_extract_spent_rod()
		"insert_fresh":
			return _state.can_insert_fresh_rod()
		"unclamp_raise":
			return _state.can_unclamp_snout() and _state.fresh_rod_inserted
		"drop_pool":
			return _state.can_drop_in_pool()
	return false


func _update_button_and_lamp_visuals() -> void:
	var pulse: float = 0.5 + 0.5 * sin(_pulse_phase * 5.4)
	for bid: String in _button_order:
		if not _buttons.has(bid):
			continue
		var entry: Dictionary = _buttons[bid] as Dictionary
		var mat: StandardMaterial3D = entry.get("mat") as StandardMaterial3D
		if mat == null:
			continue
		var is_pressed: bool = bool(entry.get("pressed"))
		var is_hovered: bool = (_hovered_btn_id == bid)
		var em_energy: float = 0.06
		mat.emission = entry.get("em_col") as Color
		if is_pressed:
			em_energy = 0.65
		elif _is_button_ready(bid):
			mat.emission = Color("#3b7cff") if bid == "drop_pool" else (Color("#ffb000") if bid == "clamp_seal" or bid == "extract_spent" else Color("#33ff66"))
			em_energy = lerpf(0.20, 0.44, pulse)
		elif is_hovered:
			em_energy = 0.26
		mat.emission_energy_multiplier = em_energy

	for lid: String in _lever_order:
		if not _levers.has(lid):
			continue
		var l_entry: Dictionary = _levers[lid] as Dictionary
		var kmat: StandardMaterial3D = l_entry.get("knob_mat") as StandardMaterial3D
		var bmat: StandardMaterial3D = l_entry.get("band_mat") as StandardMaterial3D
		var is_drag_l: bool = (_dragging_lever_id == lid)
		var is_hov_l: bool = (_hovered_lever_id == lid)
		if kmat != null:
			kmat.emission_energy_multiplier = 0.35 if is_drag_l else (0.18 if is_hov_l else 0.04)
		if bmat != null:
			bmat.emission_energy_multiplier = 1.4 if is_drag_l else (0.85 if is_hov_l else 0.30)

	# 4-Lamp Fresh Magazine Stock Readout + RESTOCK REQUIRED jewel
	var stock_cnt: int = _state.fresh_well_stock_count if _state != null else 1
	for si: int in range(_stock_lamps.size()):
		var smat: StandardMaterial3D = (_stock_lamps[si] as Dictionary).get("mat") as StandardMaterial3D
		if smat == null:
			continue
		if si < stock_cnt:
			smat.albedo_color = Color("#33ff66")
			smat.emission = Color("#33ff66")
			smat.emission_energy_multiplier = 1.85
		else:
			smat.albedo_color = Color("#2e2614")
			smat.emission = Color("#ffb000")
			smat.emission_energy_multiplier = 0.08

	if _restock_warn_mat != null:
		if stock_cnt <= 0:
			_restock_warn_mat.albedo_color = Color("#ff2a2a")
			_restock_warn_mat.emission = Color("#ff2a2a")
			_restock_warn_mat.emission_energy_multiplier = lerpf(1.4, 3.6, pulse)
		else:
			_restock_warn_mat.albedo_color = Color("#2e1212")
			_restock_warn_mat.emission = Color("#ff2a2a")
			_restock_warn_mat.emission_energy_multiplier = 0.06

	# 4-Channel Elena Mimic Selector
	var active_ch: String = _state.active_channel_id if _state != null else RBMKRefuelState.CHANNEL_ID_HERO
	for ch_id: String in RBMKRefuelState.HERO_CHANNEL_ORDER:
		if not _channel_selectors.has(ch_id):
			continue
		var c_entry: Dictionary = _channel_selectors[ch_id] as Dictionary
		var cb_mat: StandardMaterial3D = c_entry.get("btn_mat") as StandardMaterial3D
		var cj_mat: StandardMaterial3D = c_entry.get("jewel_mat") as StandardMaterial3D
		var ch_lbl: Label3D = c_entry.get("label") as Label3D
		var is_sel: bool = (ch_id == active_ch)
		var is_hov_c: bool = (_hovered_channel_id == ch_id)
		var ch_status: String = _state.get_channel_status(ch_id) if _state != null else ("ACTIVE" if is_sel else "DEPLETED")
		if cb_mat != null:
			cb_mat.albedo_color = Color("#1c2b22") if is_sel else Color("#233029")
			cb_mat.emission = Color("#ffb000") if is_sel else Color("#33ff66")
			cb_mat.emission_energy_multiplier = 0.24 if is_sel else (0.28 if is_hov_c else 0.06)
		if is_instance_valid(ch_lbl):
			ch_lbl.modulate = Color("#ffb000") if is_sel else Color("#e6dec3")
		if cj_mat != null:
			if ch_status == "REFUELED":
				cj_mat.albedo_color = Color("#33ff66")
				cj_mat.emission = Color("#33ff66")
				cj_mat.emission_energy_multiplier = 2.2
			elif ch_status == "ACTIVE":
				cj_mat.albedo_color = Color("#ffb000")
				cj_mat.emission = Color("#ffb000")
				cj_mat.emission_energy_multiplier = lerpf(1.1, 2.5, pulse)
			else:
				cj_mat.albedo_color = Color("#b8401a")
				cj_mat.emission = Color("#ff4a22")
				cj_mat.emission_energy_multiplier = 0.75

	if _seal_lamp_mat != null:
		if _fault_flash_timer > 0.0:
			_seal_lamp_mat.emission = Color("#ff2a2a")
			_seal_lamp_mat.albedo_color = Color("#ff2a2a")
			_seal_lamp_mat.emission_energy_multiplier = 3.2
			if is_instance_valid(_seal_status_label):
				_seal_status_label.text = "FAULT"
				_seal_status_label.modulate = Color("#ff2a2a")
		elif _state != null and _state.pressure_equalized:
			_seal_lamp_mat.emission = Color("#33ff66")
			_seal_lamp_mat.albedo_color = Color("#33ff66")
			_seal_lamp_mat.emission_energy_multiplier = 2.6
			if is_instance_valid(_seal_status_label):
				_seal_status_label.text = "70 BAR EQ"
				_seal_status_label.modulate = Color("#33ff66")
		elif _state != null and _state.snout_seal >= 0.95:
			_seal_lamp_mat.emission = Color("#ffb000")
			_seal_lamp_mat.albedo_color = Color("#ffb000")
			_seal_lamp_mat.emission_energy_multiplier = lerpf(1.2, 2.5, pulse)
			if is_instance_valid(_seal_status_label):
				_seal_status_label.text = "%.0f BAR" % _state.seal_pressure_bar
				_seal_status_label.modulate = Color("#ffb000")
		else:
			_seal_lamp_mat.emission = Color("#ffb000")
			_seal_lamp_mat.albedo_color = Color("#3d2f14")
			_seal_lamp_mat.emission_energy_multiplier = 0.22
			if is_instance_valid(_seal_status_label):
				_seal_status_label.text = "0 BAR"
				_seal_status_label.modulate = Color("#e6dec3")


# ==============================================================================
# BOOTH-RELATIVE STEERING TEXT HELPER (SHARED BY CRT & QARefuelUXTest)
# ==============================================================================
static func format_steer_text(crane_xz: Vector2, target_xz: Vector2, aligned: bool, active_kind: String) -> String:
	if aligned:
		match active_kind:
			"fresh":
				return "ALIGNED [F] — PRESS [1. LOAD FRESH]"
			"pool":
				return "ALIGNED [P] — PRESS [4. DROP IN POOL]"
			_:
				return "ALIGNED [C] — READY"
	var dx_fwd: float = target_xz.x - crane_xz.x
	var dz_right: float = target_xz.y - crane_xz.y
	var parts: PackedStringArray = PackedStringArray()
	if absf(dz_right) > 0.08:
		parts.append("%s %.1fm" % ["◄ LEFT" if dz_right < 0.0 else "► RIGHT", absf(dz_right)])
	if absf(dx_fwd) > 0.08:
		parts.append("%s %.1fm" % ["▲ FWD" if dx_fwd > 0.0 else "▼ BACK", absf(dx_fwd)])
	if parts.is_empty():
		return "ALIGNED — FINE ADJUST"
	return "STEER: %s" % "  ".join(parts)


# ==============================================================================
# DETERMINISTIC QA HELPERS FOR AUTONOMOUS VERIFICATION
# ==============================================================================
func qa_align_to_fresh_well() -> void:
	_held_btn_id = ""
	if _gantry != null:
		_gantry.set_drive_commands(0.0, 0.0)
		_gantry.set_world_pose_immediate(
			RBMKRefuelState.FRESH_WELL_WORLD.x,
			RBMKRefuelState.FRESH_WELL_WORLD.z,
			0.0,
			0.0
		)
	elif _state != null:
		_state.set_snout_seal(0.0)
		_state.set_seal_pressure_bar(0.0)
		_state.set_hoist_norm(0.0)
		_state.set_crane_world_pos(RBMKRefuelState.FRESH_WELL_WORLD.x, RBMKRefuelState.FRESH_WELL_WORLD.z)
	_sync_from_state()
	force_crt_refresh()


func qa_align_to_core() -> void:
	_held_btn_id = ""
	for bid: String in _button_order:
		if _buttons.has(bid):
			(_buttons[bid] as Dictionary)["pressed"] = false
	var cw: Vector3 = _state.get_active_core_world() if _state != null else RBMKRefuelState.CHANNEL_24_41_WORLD
	if _gantry != null:
		_gantry.set_drive_commands(0.0, 0.0)
		_gantry.set_world_pose_immediate(cw.x, cw.z, 0.0, 0.0)
	elif _state != null:
		_state.set_crane_world_pos(cw.x, cw.z)
		_state.set_snout_seal(0.0)
		_state.set_seal_pressure_bar(0.0)
		_state.set_hoist_norm(0.0)
	_sync_from_state()
	force_crt_refresh()


func qa_clamp_and_equalize() -> void:
	_held_btn_id = ""
	var cw: Vector3 = _state.get_active_core_world() if _state != null else RBMKRefuelState.CHANNEL_24_41_WORLD
	if _state != null:
		_state.set_seal_pressure_bar(RBMKRefuelState.TARGET_EQUALIZED_BAR)
	if _gantry != null:
		_gantry.set_drive_commands(0.0, 0.0)
		_gantry.set_world_pose_immediate(cw.x, cw.z, 1.0, 0.0)
	elif _state != null:
		_state.set_crane_world_pos(cw.x, cw.z)
		_state.set_snout_seal(1.0)
	if _state != null:
		_state.set_seal_pressure_bar(RBMKRefuelState.TARGET_EQUALIZED_BAR)
	_sync_from_state()
	force_crt_refresh()


func qa_clamp_snout() -> void:
	qa_clamp_and_equalize()


func qa_align_to_pool() -> void:
	_held_btn_id = ""
	if _gantry != null:
		_gantry.set_drive_commands(0.0, 0.0)
		_gantry.set_world_pose_immediate(
			RBMKRefuelState.POOL_DROP_WORLD.x,
			RBMKRefuelState.POOL_DROP_WORLD.z,
			0.0,
			0.0
		)
	elif _state != null:
		_state.set_snout_seal(0.0)
		_state.set_seal_pressure_bar(0.0)
		_state.set_hoist_norm(0.0)
		_state.set_crane_world_pos(RBMKRefuelState.POOL_DROP_WORLD.x, RBMKRefuelState.POOL_DROP_WORLD.z)
	_sync_from_state()
	force_crt_refresh()


func qa_set_hoist(norm: float) -> void:
	var clamped: float = clampf(norm, 0.0, 1.0)
	_held_btn_id = ""
	if _gantry != null and _state != null:
		_gantry.set_world_pose_immediate(_state.crane_world_x, _state.crane_world_z, _state.snout_seal, clamped)
	elif _state != null:
		_state.set_hoist_norm(clamped)
	_sync_from_state()
	force_crt_refresh()


# ==============================================================================
# INTERNAL 2D RETICLE, 3D TARGET TRACKER & 3-SITE RADAR INSIDE 640x480 CRT
# ==============================================================================
class _CRTReticleDrawer extends Node2D:
	var _state_ref: RBMKRefuelState = null
	var _font: Font = null
	var _cam_ref: Camera3D = null
	var _fault_active: bool = false
	var _fault_msg: String = ""
	var _pulse_t: float = 0.0
	var _power_ok: bool = true

	func setup(p_state: RBMKRefuelState, p_font: Font, p_cam: Camera3D = null) -> void:
		_state_ref = p_state
		_font = p_font
		_cam_ref = p_cam

	func set_power_ok(ok: bool) -> void:
		_power_ok = ok

	func set_fault_state(active: bool, msg: String) -> void:
		_fault_active = active
		_fault_msg = msg

	func set_pulse_phase(t: float) -> void:
		_pulse_t = t

	func _get_stage_english() -> String:
		if _state_ref == null:
			return "STANDBY"
		return _state_ref.get_stage_label_english()

	func _draw() -> void:
		var w: float = 640.0
		var h: float = 480.0
		var green: Color = Color("#33ff66")
		var dim_green: Color = Color("#187836")
		var amber: Color = Color("#ffb000")
		var cyan: Color = Color("#6bf7ff")
		var red: Color = Color("#ff4a22")

		draw_rect(Rect2(0.0, 0.0, w, 58.0), Color(0.02, 0.08, 0.04, 0.88), true)
		draw_rect(Rect2(0.0, h - 66.0, w, 66.0), Color(0.02, 0.08, 0.04, 0.90), true)
		draw_rect(Rect2(6.0, 6.0, w - 12.0, h - 12.0), dim_green, false, 2.0)

		var cx: float = w * 0.5
		var cy: float = h * 0.5

		var ch_id: String = _state_ref.active_channel_id if _state_ref != null else RBMKRefuelState.CHANNEL_ID_HERO
		var active_kind: String = _state_ref.get_active_target_kind() if _state_ref != null else "core"
		var target_world: Vector3 = _state_ref.get_active_target_world() if _state_ref != null else RBMKRefuelState.CHANNEL_24_41_WORLD
		var aligned_target: bool = false
		if _state_ref != null:
			match active_kind:
				"fresh":
					aligned_target = _state_ref.is_aligned_to_fresh_well()
				"pool":
					aligned_target = _state_ref.is_aligned_to_pool()
				_:
					aligned_target = _state_ref.is_aligned_to_core()
		var ret_col: Color = green if aligned_target else amber

		draw_line(Vector2(cx - 68.0, cy), Vector2(cx - 18.0, cy), ret_col, 2.2)
		draw_line(Vector2(cx + 18.0, cy), Vector2(cx + 68.0, cy), ret_col, 2.2)
		draw_line(Vector2(cx, cy - 56.0), Vector2(cx, cy - 18.0), ret_col, 2.2)
		draw_line(Vector2(cx, cy + 18.0), Vector2(cx, cy + 56.0), ret_col, 2.2)
		draw_arc(Vector2(cx, cy), 22.0, 0.0, TAU, 32, ret_col, 2.0)
		draw_rect(Rect2(cx - 34.0, cy - 34.0, 68.0, 68.0), Color(ret_col.r, ret_col.g, ret_col.b, 0.65), false, 1.5)

		var target_tag: String = "[F] FRESH WELL" if active_kind == "fresh" else ("[P] POOL DROP" if active_kind == "pool" else "[C] CH %s" % ch_id)
		var pulse_alpha: float = lerpf(0.65, 1.0, 0.5 + 0.5 * sin(_pulse_t * 6.0))
		var track_col: Color = Color(green.r, green.g, green.b, pulse_alpha) if aligned_target else (Color(cyan.r, cyan.g, cyan.b, pulse_alpha) if active_kind == "pool" else Color(amber.r, amber.g, amber.b, pulse_alpha))

		if _cam_ref != null and _cam_ref.is_inside_tree() and not _cam_ref.is_position_behind(target_world):
			var proj: Vector2 = _cam_ref.unproject_position(target_world) * Vector2(w / 512.0, h / 384.0)
			var in_view: bool = proj.x >= 28.0 and proj.x <= 504.0 and proj.y >= 64.0 and proj.y <= h - 72.0
			if in_view:
				draw_rect(Rect2(proj.x - 22.0, proj.y - 22.0, 44.0, 44.0), track_col, false, 2.2)
				draw_line(Vector2(proj.x - 6.0, proj.y), Vector2(proj.x + 6.0, proj.y), track_col, 1.8)
				draw_line(Vector2(proj.x, proj.y - 6.0), Vector2(proj.x, proj.y + 6.0), track_col, 1.8)
				if _font != null:
					draw_string(_font, Vector2(proj.x - 44.0, proj.y - 26.0), target_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, track_col)
			else:
				var clamped_p: Vector2 = Vector2(clampf(proj.x, 30.0, w - 30.0), clampf(proj.y, 70.0, h - 78.0))
				if clamped_p.x > w - 130.0 and clamped_p.y < 185.0:
					clamped_p.y = 188.0
				var dir: Vector2 = (proj - Vector2(cx, cy)).normalized()
				var perp: Vector2 = Vector2(-dir.y, dir.x)
				draw_colored_polygon(PackedVector2Array([
					clamped_p + dir * 10.0,
					clamped_p - dir * 8.0 + perp * 8.0,
					clamped_p - dir * 8.0 - perp * 8.0,
				]), track_col)
				if _font != null:
					var lbl_pos: Vector2 = clamped_p - dir * 18.0 + Vector2(-42.0, 4.0)
					lbl_pos.x = clampf(lbl_pos.x, 14.0, w - 120.0)
					lbl_pos.y = clampf(lbl_pos.y, 78.0, h - 74.0)
					draw_string(_font, lbl_pos, target_tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, track_col)

		var r_rect: Rect2 = Rect2(w - 120.0, 66.0, 108.0, 108.0)
		draw_rect(r_rect, Color(0.015, 0.06, 0.03, 0.88), true)
		draw_rect(r_rect, dim_green, false, 1.5)
		var elena_c: Vector2 = _world_to_radar(Vector2(0.0, -54.50 + RBMKRefuelState.HALL_Z_SHIFT), r_rect)
		var elena_r: float = 7.25 / 22.0 * r_rect.size.y
		draw_arc(elena_c, elena_r, 0.0, TAU, 28, Color(dim_green.r, dim_green.g, dim_green.b, 0.9), 1.4)
		var pool_tl: Vector2 = _world_to_radar(Vector2(11.90, -62.00 + RBMKRefuelState.HALL_Z_SHIFT), r_rect)
		var pool_br: Vector2 = _world_to_radar(Vector2(8.50, -47.00 + RBMKRefuelState.HALL_Z_SHIFT), r_rect)
		draw_rect(Rect2(pool_tl, pool_br - pool_tl), Color(cyan.r, cyan.g, cyan.b, 0.55), false, 1.4)

		var core_w: Vector3 = _state_ref.get_active_core_world() if _state_ref != null else RBMKRefuelState.CHANNEL_24_41_WORLD
		var pos_f: Vector2 = _world_to_radar(Vector2(RBMKRefuelState.FRESH_WELL_WORLD.x, RBMKRefuelState.FRESH_WELL_WORLD.z), r_rect)
		var pos_c: Vector2 = _world_to_radar(Vector2(core_w.x, core_w.z), r_rect)
		var pos_p: Vector2 = _world_to_radar(Vector2(RBMKRefuelState.POOL_DROP_WORLD.x, RBMKRefuelState.POOL_DROP_WORLD.z), r_rect)
		draw_circle(pos_f, 4.6 if active_kind == "fresh" else 2.6, track_col if active_kind == "fresh" else dim_green)
		draw_circle(pos_c, 4.6 if active_kind == "core" else 2.6, track_col if active_kind == "core" else dim_green)
		draw_circle(pos_p, 4.6 if active_kind == "pool" else 2.6, track_col if active_kind == "pool" else Color(cyan.r, cyan.g, cyan.b, 0.6))

		var pos_x: float = _state_ref.crane_world_x if _state_ref != null else 0.0
		var pos_z: float = _state_ref.crane_world_z if _state_ref != null else (-56.50 + RBMKRefuelState.HALL_Z_SHIFT)
		var cr_r_pos: Vector2 = _world_to_radar(Vector2(pos_x, pos_z), r_rect)
		draw_line(cr_r_pos - Vector2(6.0, 0.0), cr_r_pos + Vector2(6.0, 0.0), green, 1.8)
		draw_line(cr_r_pos - Vector2(0.0, 6.0), cr_r_pos + Vector2(0.0, 6.0), green, 1.8)

		if _font == null:
			return

		draw_string(_font, Vector2(r_rect.position.x + 36.0, r_rect.position.y + 12.0), "FWD", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, dim_green)
		draw_string(_font, pos_f + Vector2(4.0, -3.0), "F", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, track_col if active_kind == "fresh" else dim_green)
		draw_string(_font, pos_c + Vector2(4.0, -3.0), "C", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, track_col if active_kind == "core" else dim_green)
		draw_string(_font, pos_p + Vector2(-11.0, -3.0), "P", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, track_col if active_kind == "pool" else cyan)

		var stock_cnt: int = _state_ref.fresh_well_stock_count if _state_ref != null else 1
		var stock_cap: int = _state_ref.fresh_well_capacity if _state_ref != null else 4
		var target_title: String = "TARGET: [F] FRESH WELL" if active_kind == "fresh" else ("TARGET: [P] POOL DROP" if active_kind == "pool" else ("TARGET: [C] CH %s" % ch_id))
		var align_str: String = "ALIGNED: YES" if aligned_target else "ALIGNED: NO"
		draw_string(_font, Vector2(14.0, 24.0), target_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, green)
		draw_string(_font, Vector2(14.0, 24.0), align_str, HORIZONTAL_ALIGNMENT_RIGHT, w - 28.0, 18, ret_col)

		var steer_str: String = RZMBoothConsole3D.format_steer_text(
			Vector2(pos_x, pos_z),
			Vector2(target_world.x, target_world.z),
			aligned_target,
			active_kind
		)
		draw_string(_font, Vector2(14.0, 48.0), steer_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ret_col)
		var mag_txt: String = "MAG:%d/%d  X:%+.1f Z:%+.1f" % [stock_cnt, stock_cap, pos_x, pos_z]
		draw_string(_font, Vector2(14.0, 48.0), mag_txt, HORIZONTAL_ALIGNMENT_RIGHT, w - 28.0, 14, red if stock_cnt <= 0 else green)

		var slot_a_str: String = "SLOT A [SPENT]: LOADED" if (_state_ref != null and _state_ref.rod_in_cask) else "SLOT A [SPENT]: EMPTY"
		var slot_b_str: String = "SLOT B [FRESH]: LOADED" if (_state_ref != null and _state_ref.fresh_rod_in_cask) else ("SLOT B [FRESH]: IN CORE" if (_state_ref != null and _state_ref.fresh_rod_inserted) else "SLOT B [FRESH]: EMPTY")
		var seal_str: String = "SEAL: %.0f BAR" % _state_ref.seal_pressure_bar if (_state_ref != null and _state_ref.snout_seal >= 0.95) else "SEAL: OPEN"
		draw_string(_font, Vector2(14.0, h - 38.0), slot_a_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, amber if (_state_ref != null and _state_ref.rod_in_cask) else green)
		draw_string(_font, Vector2(228.0, h - 38.0), slot_b_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, green)
		draw_string(_font, Vector2(14.0, h - 38.0), seal_str, HORIZONTAL_ALIGNMENT_RIGHT, w - 28.0, 14, green if (_state_ref != null and _state_ref.pressure_equalized) else amber)

		var stage_txt: String = _get_stage_english()
		draw_string(_font, Vector2(14.0, h - 14.0), "CH:%s | STEP: %s" % [ch_id, stage_txt], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, green)

		if not _power_ok:
			draw_rect(Rect2(14.0, 175.0, w - 28.0, 96.0), Color(0.32, 0.03, 0.03, 0.94), true)
			draw_rect(Rect2(14.0, 175.0, w - 28.0, 96.0), Color("#ff2a2a"), false, 2.5)
			draw_string(_font, Vector2(24.0, 214.0), "NO 6KV POWER  —  CRANE OFFLINE", HORIZONTAL_ALIGNMENT_CENTER, w - 48.0, 22, Color("#ff6b4a"))
			draw_string(_font, Vector2(24.0, 248.0), "CHECK RZM-488 FUSE / MAIN BREAKER", HORIZONTAL_ALIGNMENT_CENTER, w - 48.0, 16, Color("#fff2cc"))
		elif _fault_active:
			var ftxt: String = _fault_msg if not _fault_msg.is_empty() else "FAULT: INTERLOCK ACTIVE"
			draw_rect(Rect2(14.0, 66.0, 490.0, 30.0), Color(0.65, 0.08, 0.06, 0.94), true)
			draw_string(_font, Vector2(22.0, 86.0), ftxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#fff2cc"))

	func _world_to_radar(world_xz: Vector2, rect: Rect2) -> Vector2:
		var nx: float = clampf((world_xz.y - (-68.0 + RBMKRefuelState.HALL_Z_SHIFT)) / 28.0, 0.04, 0.96)
		var ny: float = clampf(1.0 - (world_xz.x - (-9.0)) / 22.0, 0.04, 0.96)
		return Vector2(rect.position.x + nx * rect.size.x, rect.position.y + ny * rect.size.y)
