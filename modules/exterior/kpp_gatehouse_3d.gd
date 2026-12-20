@tool
class_name KPPGatehouse3D
extends Node3D

## Rebuilt Walkable KPP-1 Soviet Security Checkpoint (Sector 84).
## Modeled from kpp1_checkpoint_reference.jpg (598 beveled CAD parts across 4 GLBs,
## 100% Poly Haven CC0 PBR materials, zero clipping, 8.50m x 5.25m clear vehicle portal).
## Features:
##   - Automatic Lada 2106 proximity sensor opening & closing (smooth Tween + SFX + signals)
##   - West-offset Shlagbaum boom barrier (X=-4.15m) swinging cleanly to 84 deg in open sky
##   - Walkable brick & concrete North Guardhouse w/ slanted observation bay, CRT & spaker lever
##   - Monumental South concrete abutment pier w/ caged rotor turnstile, twin gooseneck lamps
##     and flush hooded Red/Green traffic signals
##   - Lobby Terrace Outdoor Yard Floodlight Breaker + Crimson ALARM TEST Station

signal boom_state_changed(is_open: bool)
signal floodlights_toggled(enabled: bool)
signal alarm_test_changed(active: bool)

const PATH_KPP_SHELL_GLB: String = "res://assets/models/exterior/kpp1_gatehouse_shell.glb"
const PATH_BOOM_PED_GLB: String = "res://assets/models/exterior/kpp1_boom_pedestal.glb"
const PATH_BOOM_ARM_GLB: String = "res://assets/models/exterior/kpp1_boom_arm.glb"
const PATH_CONSOLE_GLB: String = "res://assets/models/exterior/kpp1_booth_console.glb"

const PATH_PLAQUE_MAT: String = "res://assets/materials/polyhaven/soviet_plaque_pad.tres"
const PATH_FONT_KREMLIN: String = "res://assets/fonts/kremlin.ttf"
const PATH_FONT_VT323: String = "res://assets/fonts/VT323-Regular.ttf"
const PATH_FONT_CYR: String = "res://assets/fonts/CourierPrime-Bold.ttf"

# 100% Poly Haven CC0 PBR textures (OpenGL nor_gl + arm ORM)
const PATH_BRICK_DIFF: String = "res://assets/materials/polyhaven/factory_brick/factory_brick_diff_2k.png"
const PATH_BRICK_NOR: String = "res://assets/materials/polyhaven/factory_brick/factory_brick_nor_gl_2k.png"
const PATH_BRICK_ARM: String = "res://assets/materials/polyhaven/factory_brick/factory_brick_arm_2k.png"

const PATH_CONC_WALL_DIFF: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_diff_2k.png"
const PATH_CONC_WALL_NOR: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_nor_gl_2k.png"
const PATH_CONC_WALL_ARM: String = "res://assets/materials/polyhaven/precast_concrete_wall/precast_concrete_wall_arm_2k.png"

const PATH_CONC_DARK_DIFF: String = "res://assets/materials/polyhaven/concrete_floor_worn_001/concrete_floor_worn_001_diff_2k.png"
const PATH_CONC_DARK_NOR: String = "res://assets/materials/polyhaven/concrete_floor_worn_001/concrete_floor_worn_001_nor_gl_2k.png"
const PATH_CONC_DARK_ARM: String = "res://assets/materials/polyhaven/concrete_floor_worn_001/concrete_floor_worn_001_arm_2k.png"

const PATH_CORR_DIFF: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_diff_2k.png"
const PATH_CORR_NOR: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_nor_gl_2k.png"
const PATH_CORR_ARM: String = "res://assets/materials/polyhaven/corrugated_iron_02/corrugated_iron_02_arm_2k.png"

const PATH_METAL2_DIFF: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_diff_2k.png"
const PATH_METAL2_NOR: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_METAL2_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"

const PATH_GREEN_RUST_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_RUST_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_RUST_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"

const PATH_RUST_PAINT_DIFF: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_diff_2k.png"
const PATH_RUST_PAINT_NOR: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_nor_gl_2k.png"
const PATH_RUST_PAINT_ARM: String = "res://assets/materials/polyhaven/rusty_painted_metal/rusty_painted_metal_arm_2k.png"

const PATH_PAINTED_CONC_DIFF: String = "res://assets/materials/polyhaven/painted_concrete_02/painted_concrete_02_diff_2k.png"
const PATH_PAINTED_CONC_NOR: String = "res://assets/materials/polyhaven/painted_concrete_02/painted_concrete_02_nor_gl_2k.png"
const PATH_PAINTED_CONC_ARM: String = "res://assets/materials/polyhaven/painted_concrete_02/painted_concrete_02_arm_2k.png"

const PATH_RUST4_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_04/rusty_metal_04_diff_1k.png"
const PATH_RUST4_NOR: String = "res://assets/materials/polyhaven/rusty_metal_04/rusty_metal_04_nor_gl_1k.png"
const PATH_RUST4_ARM: String = "res://assets/materials/polyhaven/rusty_metal_04/rusty_metal_04_arm_1k.png"

const PATH_SNOW_DIFF: String = "res://assets/materials/polyhaven/snow_02/snow_02_diff_2k.png"
const PATH_SNOW_NOR: String = "res://assets/materials/polyhaven/snow_02/snow_02_nor_gl_2k.png"
const PATH_SNOW_ARM: String = "res://assets/materials/polyhaven/snow_02/snow_02_arm_2k.png"

const PATH_LEATHER2_DIFF: String = "res://assets/materials/polyhaven/fabric_leather_02/fabric_leather_02_diff_1k.png"
const PATH_LEATHER2_NOR: String = "res://assets/materials/polyhaven/fabric_leather_02/fabric_leather_02_nor_gl_1k.png"
const PATH_LEATHER2_ARM: String = "res://assets/materials/polyhaven/fabric_leather_02/fabric_leather_02_arm_1k.png"

const PATH_OAK_DIFF: String = "res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_diff_2k.png"
const PATH_OAK_NOR: String = "res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_nor_gl_2k.png"
const PATH_OAK_ARM: String = "res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_arm_2k.png"

const PATH_SFX_LATCH: String = "res://assets/audio/doors/blast_bolt_unlatch_v01.wav"
const PATH_SFX_CLACK: String = "res://assets/audio/reactor/rzm_contactor_clack_v01.wav"
const PATH_SFX_WINCH: String = "res://assets/audio/reactor/rzm_winch_groan_loop.wav"

const GROUP_3D_INTERACTABLES: StringName = &"sector84_3d_interactables"

# West-offset Shlagbaum barrier position (0.95m West of canopy fascia so 84 deg lift NEVER clips roof!)
const BOOM_X_LOCAL: float = -4.15
const BOOM_PED_Y_LOCAL: float = 0.18
const BOOM_PIVOT_Y_LOCAL: float = 1.15
const BOOM_Z_LOCAL: float = -4.62
const BOOM_OPEN_DEG: float = 84.0

# Automatic Lada 2106 proximity gate envelope (KPP-1 local coordinates, generous for 120+ km/h both ways!)
const PROX_OPEN_X_MIN: float = -38.0
const PROX_OPEN_X_MAX: float = 32.0
const PROX_OPEN_Z_ABS: float = 10.5
const PROX_CLOSE_X_MIN: float = -44.0
const PROX_CLOSE_X_MAX: float = 38.0
const PROX_CLOSE_Z_ABS: float = 15.0
const PROX_CLOSE_HOLD_SEC: float = 2.2
const PROX_LOOKAHEAD_SEC: float = 0.45

# Offset from KPP-1 origin (-175.80, 4.40, -40.00) to Lobby Terrace South Cheek Wall (-18.75, 5.00, -36.24)
const BREAKER_LOCAL_POS: Vector3 = Vector3(157.05, 0.60, 3.76)

var _boom_open: bool = false
var _boom_angle_deg: float = 0.0
var _floodlights_enabled: bool = true
var _alarm_test_active: bool = false

var _auto_proximity_enabled: bool = true
var _vehicle_in_proximity: bool = false
var _auto_opened_by_vehicle: bool = false
var _manual_hold_open: bool = false
var _manual_override_latch: bool = false
var _prox_check_acc: float = 0.0
var _prox_clear_timer: float = 0.0

var _dragging_target: String = ""
var _drag_accum_y: float = 0.0

var _static_body: StaticBody3D = null
var _boom_collider_body: AnimatableBody3D = null
var _boom_col_shape: CollisionShape3D = null
var _boom_arm_swing: Node3D = null
var _lever_pivot: Node3D = null
var _breaker_blade_pivot: Node3D = null
var _alarm_btn_cap: MeshInstance3D = null

var _lever_col_body: StaticBody3D = null
var _breaker_col_body: StaticBody3D = null
var _alarm_col_body: StaticBody3D = null

var _crt_viewport: SubViewport = null
var _crt_drawer: Control = null
var _crt_screen_mat: StandardMaterial3D = null

var _mat_sig_red_w: StandardMaterial3D = null
var _mat_sig_grn_w: StandardMaterial3D = null
var _mat_sig_red_e: StandardMaterial3D = null
var _mat_sig_grn_e: StandardMaterial3D = null
var _mat_ped_beacon: StandardMaterial3D = null
var _mat_breaker_led_ok: StandardMaterial3D = null
var _mat_breaker_led_alm: StandardMaterial3D = null

var _sig_spot_w: SpotLight3D = null
var _sig_spot_e: SpotLight3D = null
var _booth_lamp: OmniLight3D = null
var _canopy_lamp: OmniLight3D = null
var _pier_lamp_w: OmniLight3D = null
var _pier_lamp_e: OmniLight3D = null
var _breaker_lamp: OmniLight3D = null

var _sfx_latch: AudioStreamPlayer3D = null
var _sfx_winch: AudioStreamPlayer3D = null
var _sfx_breaker: AudioStreamPlayer3D = null

var _boom_tween: Tween = null
var _lever_tween: Tween = null
var _breaker_tween: Tween = null
var _alarm_tween: Tween = null

var _facility_mw: float = 40.0
var _is_redline: bool = false
var _crt_tick_acc: float = 0.0
var _crt_blink: bool = false

var _pbr_slot_map: Dictionary = {}
var _owned_materials: Array[Material] = []
var _owned_textures: Array[Texture2D] = []
var _cad_instances: Array[Node3D] = []


func _ready() -> void:
	if not Engine.is_editor_hint():
		add_to_group(GROUP_3D_INTERACTABLES)
	_rebuild()


func _exit_tree() -> void:
	_kill_tweens()
	for asp: AudioStreamPlayer3D in [_sfx_latch, _sfx_winch, _sfx_breaker]:
		if asp != null:
			asp.stop()
			asp.stream = null
	_sfx_latch = null
	_sfx_winch = null
	_sfx_breaker = null

	if _crt_screen_mat != null:
		_crt_screen_mat.albedo_texture = null
		_crt_screen_mat.emission_texture = null
	_crt_screen_mat = null
	_crt_viewport = null
	_crt_drawer = null

	for mat_ref: Material in _owned_materials:
		if mat_ref is StandardMaterial3D:
			var sm: StandardMaterial3D = mat_ref as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
			sm.emission_texture = null
	_owned_materials.clear()
	_owned_textures.clear()
	_pbr_slot_map.clear()
	_cad_instances.clear()

	_mat_sig_red_w = null
	_mat_sig_grn_w = null
	_mat_sig_red_e = null
	_mat_sig_grn_e = null
	_mat_ped_beacon = null
	_mat_breaker_led_ok = null
	_mat_breaker_led_alm = null
	_boom_collider_body = null
	_boom_col_shape = null
	_boom_arm_swing = null
	_lever_pivot = null
	_breaker_blade_pivot = null
	_alarm_btn_cap = null
	_lever_col_body = null
	_breaker_col_body = null
	_alarm_col_body = null
	_booth_lamp = null
	_canopy_lamp = null
	_pier_lamp_w = null
	_pier_lamp_e = null
	_breaker_lamp = null


func _kill_tweens() -> void:
	for tw: Tween in [_boom_tween, _lever_tween, _breaker_tween, _alarm_tween]:
		if tw != null and tw.is_valid():
			tw.kill()
	_boom_tween = null
	_lever_tween = null
	_breaker_tween = null
	_alarm_tween = null


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not is_visible_in_tree():
		return

	if _mat_ped_beacon != null:
		var pulse: float = 1.4 if not _boom_open else (2.4 + 1.8 * sin(Time.get_ticks_msec() * 0.008))
		if _alarm_test_active or _is_redline:
			pulse = 2.8 + 2.4 * sin(Time.get_ticks_msec() * 0.015)
		_mat_ped_beacon.emission_energy_multiplier = maxf(0.4, pulse)

	if _auto_proximity_enabled:
		_prox_check_acc += delta
		if _prox_check_acc >= 0.05:
			var step_dt: float = _prox_check_acc
			_prox_check_acc = 0.0
			_poll_lada_proximity(step_dt)

	_crt_tick_acc += delta
	if _crt_tick_acc >= 0.65:
		_crt_tick_acc = 0.0
		_crt_blink = not _crt_blink
		_refresh_crt_readout()


func _poll_lada_proximity(step_dt: float) -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var ladas: Array[Node] = tree.get_nodes_in_group("lada_vehicle_3d")
	var in_open_zone: bool = false
	var in_stay_zone: bool = false

	for node: Node in ladas:
		if not (node is Node3D):
			continue
		var n3: Node3D = node as Node3D
		if not is_instance_valid(n3) or not n3.is_inside_tree():
			continue
		var lp: Vector3 = to_local(n3.global_position)
		var lp_pred: Vector3 = lp
		if n3 is RigidBody3D:
			var rb: RigidBody3D = n3 as RigidBody3D
			lp_pred = to_local(n3.global_position + rb.linear_velocity * PROX_LOOKAHEAD_SEC)
		var cur_open: bool = lp.x >= PROX_OPEN_X_MIN and lp.x <= PROX_OPEN_X_MAX and absf(lp.z) <= PROX_OPEN_Z_ABS
		var pred_open: bool = lp_pred.x >= PROX_OPEN_X_MIN and lp_pred.x <= PROX_OPEN_X_MAX and absf(lp_pred.z) <= PROX_OPEN_Z_ABS
		if cur_open or pred_open:
			in_open_zone = true
			in_stay_zone = true
			break
		if lp.x >= PROX_CLOSE_X_MIN and lp.x <= PROX_CLOSE_X_MAX and absf(lp.z) <= PROX_CLOSE_Z_ABS:
			in_stay_zone = true

	var prev_prox: bool = _vehicle_in_proximity
	_vehicle_in_proximity = in_open_zone or in_stay_zone

	if not in_stay_zone:
		_manual_override_latch = false

	if in_open_zone:
		_prox_clear_timer = 0.0
		if not _boom_open and not _manual_override_latch:
			_auto_opened_by_vehicle = true
			_set_boom_open(true, true)
	elif not in_stay_zone:
		if _auto_opened_by_vehicle and _boom_open and not _manual_hold_open:
			_prox_clear_timer += step_dt
			if _prox_clear_timer >= PROX_CLOSE_HOLD_SEC:
				_prox_clear_timer = 0.0
				_auto_opened_by_vehicle = false
				_set_boom_open(false, true)
	else:
		_prox_clear_timer = 0.0

	if prev_prox != _vehicle_in_proximity:
		_refresh_crt_readout()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event.is_action_pressed("primary_action"):
		var hit_tag: String = _raycast_interactable()
		if not hit_tag.is_empty():
			if hit_tag == "alarm":
				_toggle_alarm_test()
				get_viewport().set_input_as_handled()
			elif hit_tag == "lever" or hit_tag == "breaker":
				_dragging_target = hit_tag
				_drag_accum_y = 0.0
				get_viewport().set_input_as_handled()
	elif event.is_action_released("primary_action"):
		if not _dragging_target.is_empty():
			_dragging_target = ""
			_drag_accum_y = 0.0
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		if not _dragging_target.is_empty():
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			_update_gate_drag(mm.relative.y)
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"interact"):
		var hit_e: String = _raycast_interactable()
		if hit_e == "alarm":
			_toggle_alarm_test()
			get_viewport().set_input_as_handled()


func _update_gate_drag(rel_y: float) -> void:
	_drag_accum_y += rel_y
	if _dragging_target == "lever":
		if _drag_accum_y < -18.0 and not _boom_open:
			_set_boom_manual(true)
			_drag_accum_y = 0.0
		elif _drag_accum_y > 18.0 and _boom_open:
			_set_boom_manual(false)
			_drag_accum_y = 0.0
	elif _dragging_target == "breaker":
		if _drag_accum_y < -18.0 and not _floodlights_enabled:
			set_floodlights_enabled(true, true)
			_drag_accum_y = 0.0
		elif _drag_accum_y > 18.0 and _floodlights_enabled:
			set_floodlights_enabled(false, true)
			_drag_accum_y = 0.0


func apply_gamepad_drag_delta(delta_px: Vector2) -> void:
	if not _dragging_target.is_empty():
		_update_gate_drag(delta_px.y)


func _set_boom_manual(open_state: bool) -> void:
	_manual_hold_open = open_state
	_manual_override_latch = _vehicle_in_proximity
	_auto_opened_by_vehicle = false
	_prox_clear_timer = 0.0
	_set_boom_open(open_state, true)


func is_dragging() -> bool:
	return not _dragging_target.is_empty()


func cancel_drag() -> void:
	_dragging_target = ""
	_drag_accum_y = 0.0


func qa_simulate_lever_drag(dy_pixels: float) -> void:
	if dy_pixels < -18.0 and not _boom_open:
		_set_boom_manual(true)
	elif dy_pixels > 18.0 and _boom_open:
		_set_boom_manual(false)


func is_boom_open() -> bool:
	return _boom_open


func get_boom_angle_deg() -> float:
	return _boom_angle_deg


func is_vehicle_in_proximity() -> bool:
	return _vehicle_in_proximity


func set_auto_proximity_enabled(enabled: bool) -> void:
	_auto_proximity_enabled = enabled


func set_boom_open_immediate(open_state: bool) -> void:
	_manual_hold_open = open_state
	_manual_override_latch = false
	_auto_opened_by_vehicle = false
	_prox_clear_timer = 0.0
	_set_boom_open(open_state, false)


func are_floodlights_enabled() -> bool:
	return _floodlights_enabled


func set_floodlights_enabled(enabled: bool, play_audio: bool = false) -> void:
	if _floodlights_enabled == enabled:
		return
	_floodlights_enabled = enabled
	_apply_breaker_visuals(play_audio)
	_refresh_crt_readout()
	floodlights_toggled.emit(_floodlights_enabled)


func is_alarm_test_active() -> bool:
	return _alarm_test_active


func set_alarm_test(active: bool, play_audio: bool = false) -> void:
	if _alarm_test_active == active:
		return
	_alarm_test_active = active
	_apply_alarm_btn_visuals(play_audio)
	_refresh_crt_readout()
	alarm_test_changed.emit(_alarm_test_active)


func update_facility_status(facility_mw: float, is_redline: bool) -> void:
	_facility_mw = facility_mw
	_is_redline = is_redline
	var mw_ratio: float = clampf(facility_mw / 45.0, 0.0, 1.15)
	if _booth_lamp != null:
		_booth_lamp.light_energy = 3.2 * mw_ratio if facility_mw > 0.5 else 0.25
	var canopy_on: float = 1.0 if _floodlights_enabled else 0.20
	if _canopy_lamp != null:
		_canopy_lamp.light_energy = 14.5 * mw_ratio * canopy_on
	if _pier_lamp_w != null:
		_pier_lamp_w.light_energy = 5.4 * mw_ratio * canopy_on
	if _pier_lamp_e != null:
		_pier_lamp_e.light_energy = 5.4 * mw_ratio * canopy_on
	if _breaker_lamp != null:
		_breaker_lamp.light_energy = 2.4 * mw_ratio
	if _mat_breaker_led_alm != null:
		var alm_on: bool = _alarm_test_active or _is_redline
		_mat_breaker_led_alm.emission_energy_multiplier = 4.2 if alm_on else 0.25


func apply_exterior_materials(slot_map: Dictionary) -> void:
	# Merge caller-supplied shared exterior materials ONLY for concrete_wall / concrete_dark / plaque_pad,
	# preserving KPP-1's full 18-slot Poly Haven CC0 PBR palette (brick, corrugated steel, snow, wood, glass)!
	var merged: Dictionary = _pbr_slot_map.duplicate()
	for keep_key: String in ["concrete_wall", "concrete_dark", "plaque_pad"]:
		if slot_map.has(keep_key) and slot_map[keep_key] is Material:
			merged[keep_key] = slot_map[keep_key]
	for inst: Node3D in _cad_instances:
		if is_instance_valid(inst):
			_apply_slots_recursive(inst, merged)


func _apply_slots_recursive(node: Node, slot_map: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var smat: Material = mi.mesh.surface_get_material(si)
				var sname: String = smat.resource_name.to_lower() if smat != null else mi.name.to_lower()
				for k_var: Variant in slot_map.keys():
					var ks: String = str(k_var).to_lower()
					if sname == ks or sname.contains(ks):
						mi.set_surface_override_material(si, slot_map[k_var] as Material)
						if ks == "glass_window" or ks == "icicle_ice":
							mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						break
	for ch: Node in node.get_children():
		_apply_slots_recursive(ch, slot_map)


func _toggle_alarm_test() -> void:
	set_alarm_test(not _alarm_test_active, true)


func _build_pbr_slot_map() -> void:
	_pbr_slot_map.clear()
	var mat_brick: StandardMaterial3D = _make_pbr_std(
		"KPP_BrickMasonry", PATH_BRICK_DIFF, PATH_BRICK_NOR, PATH_BRICK_ARM,
		Color("#82695e"), Vector3(0.45, 0.45, 0.45), 0.90, 0.02
	)
	var mat_conc_wall: StandardMaterial3D = _make_pbr_std(
		"KPP_ConcreteWall", PATH_CONC_WALL_DIFF, PATH_CONC_WALL_NOR, PATH_CONC_WALL_ARM,
		Color("#929692"), Vector3(0.32, 0.32, 0.32), 0.88, 0.02
	)
	var mat_conc_dark: StandardMaterial3D = _make_pbr_std(
		"KPP_ConcreteDark", PATH_CONC_DARK_DIFF, PATH_CONC_DARK_NOR, PATH_CONC_DARK_ARM,
		Color("#5a5e5e"), Vector3(0.38, 0.38, 0.38), 0.88, 0.04
	)
	var mat_corr: StandardMaterial3D = _make_pbr_std(
		"KPP_CorrugatedSteel", PATH_CORR_DIFF, PATH_CORR_NOR, PATH_CORR_ARM,
		Color("#7b8488"), Vector3(0.55, 0.55, 0.55), 0.58, 0.60
	)
	var mat_steel: StandardMaterial3D = _make_pbr_std(
		"KPP_ForgedSteel", PATH_METAL2_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM,
		Color("#444c50"), Vector3(0.75, 0.75, 0.75), 0.48, 0.78
	)
	var mat_rust: StandardMaterial3D = _make_pbr_std(
		"KPP_RustedIron", PATH_RUST4_DIFF, PATH_RUST4_NOR, PATH_RUST4_ARM,
		Color("#744c3c"), Vector3(0.90, 0.90, 0.90), 0.68, 0.62
	)
	var mat_olive: StandardMaterial3D = _make_pbr_std(
		"KPP_EnamelOlive", PATH_GREEN_RUST_DIFF, PATH_GREEN_RUST_NOR, PATH_GREEN_RUST_ARM,
		Color("#465f4b"), Vector3(0.85, 0.85, 0.85), 0.52, 0.22
	)
	var mat_yellow: StandardMaterial3D = _make_pbr_std(
		"KPP_HazardYellow", PATH_RUST_PAINT_DIFF, PATH_RUST_PAINT_NOR, PATH_RUST_PAINT_ARM,
		Color("#df9a18"), Vector3(0.95, 0.95, 0.95), 0.46, 0.14
	)
	var mat_red: StandardMaterial3D = _make_pbr_std(
		"KPP_AlarmRed", PATH_RUST_PAINT_DIFF, PATH_RUST_PAINT_NOR, PATH_RUST_PAINT_ARM,
		Color("#cf2c22"), Vector3(0.95, 0.95, 0.95), 0.40, 0.14
	)
	var mat_white: StandardMaterial3D = _make_pbr_std(
		"KPP_BoomWhite", PATH_PAINTED_CONC_DIFF, PATH_PAINTED_CONC_NOR, PATH_PAINTED_CONC_ARM,
		Color("#ede6d6"), Vector3(0.95, 0.95, 0.95), 0.42, 0.08
	)
	var mat_snow: StandardMaterial3D = _make_pbr_std(
		"KPP_SnowCap", PATH_SNOW_DIFF, PATH_SNOW_NOR, PATH_SNOW_ARM,
		Color("#c4d2e0"), Vector3(0.55, 0.55, 0.55), 0.84, 0.0
	)
	var mat_bakelite: StandardMaterial3D = _make_pbr_std(
		"KPP_Bakelite", PATH_LEATHER2_DIFF, PATH_LEATHER2_NOR, PATH_LEATHER2_ARM,
		Color("#1c1e20"), Vector3(1.40, 1.40, 1.40), 0.34, 0.12
	)
	var mat_brass: StandardMaterial3D = _make_pbr_std(
		"KPP_Brass", PATH_METAL2_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM,
		Color("#b28b42"), Vector3(1.20, 1.20, 1.20), 0.32, 0.86
	)
	var mat_wood: StandardMaterial3D = _make_pbr_std(
		"KPP_WoodDesk", PATH_OAK_DIFF, PATH_OAK_NOR, PATH_OAK_ARM,
		Color("#7a553c"), Vector3(0.85, 0.85, 0.85), 0.60, 0.02
	)
	var mat_plaque: Material = load(PATH_PLAQUE_MAT) as Material if ResourceLoader.exists(PATH_PLAQUE_MAT) else _make_pbr_std(
		"KPP_PlaquePad", PATH_METAL2_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM,
		Color("#161b19"), Vector3(0.85, 0.85, 0.85), 0.72, 0.25
	)

	var mat_glass: StandardMaterial3D = StandardMaterial3D.new()
	mat_glass.resource_name = "KPP_GlassWindow"
	mat_glass.albedo_color = Color(0.62, 0.74, 0.80, 0.22)
	mat_glass.metallic = 0.10
	mat_glass.roughness = 0.08
	mat_glass.clearcoat_enabled = true
	mat_glass.clearcoat = 0.75
	mat_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_glass.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat_glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	_owned_materials.append(mat_glass)

	var mat_icicle: StandardMaterial3D = StandardMaterial3D.new()
	mat_icicle.resource_name = "KPP_IcicleIce"
	mat_icicle.albedo_color = Color(0.78, 0.88, 0.96, 0.68)
	mat_icicle.metallic = 0.04
	mat_icicle.roughness = 0.12
	mat_icicle.clearcoat_enabled = true
	mat_icicle.clearcoat = 0.85
	mat_icicle.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if ResourceLoader.exists(PATH_SNOW_NOR):
		var sn_n: Texture2D = load(PATH_SNOW_NOR) as Texture2D
		mat_icicle.normal_enabled = true
		mat_icicle.normal_scale = 0.35
		mat_icicle.normal_texture = sn_n
		_owned_textures.append(sn_n)
	_owned_materials.append(mat_icicle)

	var mat_lamp: StandardMaterial3D = _make_emissive_std("KPP_LampLens", Color("#ffe0a4"), Color("#ffad48"), 2.4)
	var mat_beacon: StandardMaterial3D = _make_emissive_std("KPP_BoomBeacon", Color("#ff2a2a"), Color("#ff2a2a"), 2.8)

	_pbr_slot_map = {
		"brick_masonry": mat_brick,
		"concrete_wall": mat_conc_wall,
		"concrete_dark": mat_conc_dark,
		"corrugated_steel": mat_corr,
		"forged_steel": mat_steel,
		"rusted_iron": mat_rust,
		"enamel_olive": mat_olive,
		"hazard_yellow": mat_yellow,
		"alarm_red": mat_red,
		"boom_white": mat_white,
		"snow_cap": mat_snow,
		"icicle_ice": mat_icicle,
		"bakelite": mat_bakelite,
		"brass": mat_brass,
		"wood_desk": mat_wood,
		"plaque_pad": mat_plaque,
		"glass_window": mat_glass,
		"lamp_lens": mat_lamp,
		"beacon_red": mat_beacon,
	}


func _rebuild() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()

	_kill_tweens()
	_owned_materials.clear()
	_owned_textures.clear()
	_cad_instances.clear()
	_build_pbr_slot_map()

	_static_body = StaticBody3D.new()
	_static_body.name = "KPP1CollisionBody"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	_build_shell_and_booth()
	_build_boom_assembly()
	_build_console_and_crt()
	_build_traffic_signals_and_signage()
	_build_lobby_yard_breaker_box()
	_build_spatial_audio()

	for inst: Node3D in _cad_instances:
		if is_instance_valid(inst):
			_apply_slots_recursive(inst, _pbr_slot_map)

	_set_boom_open(_boom_open, false)
	_apply_breaker_visuals(false)
	_apply_alarm_btn_visuals(false)
	_refresh_crt_readout()


func _build_shell_and_booth() -> void:
	if ResourceLoader.exists(PATH_KPP_SHELL_GLB):
		var sc: PackedScene = load(PATH_KPP_SHELL_GLB) as PackedScene
		if sc != null:
			var inst: Node3D = sc.instantiate() as Node3D
			inst.name = "KPP1ShellMesh"
			add_child(inst)
			_cad_instances.append(inst)

	# Walkable & architectural analytical Jolt proxies (trimesh=0; 100% clear 8.50m x 5.25m roadway Z=-4.25..+4.25!)
	_add_proxy("NorthBoothFloorProxy", Vector3(7.20, 0.24, 3.20), Vector3(0.0, 0.06, -6.65))
	_add_proxy("NorthSidewalkProxy", Vector3(7.40, 0.18, 0.90), Vector3(0.0, 0.05, -5.05))
	_add_proxy("EastEntryStepsProxy", Vector3(0.85, 0.16, 1.40), Vector3(3.45, 0.08, -6.68))
	_add_proxy("BoothWallNProxy", Vector3(6.10, 3.20, 0.34), Vector3(0.0, 1.78, -7.88))
	_add_proxy("BoothWallWProxy", Vector3(0.34, 3.20, 2.50), Vector3(-3.16, 1.78, -6.65))
	_add_proxy("BoothWallSProxy", Vector3(6.30, 3.20, 0.34), Vector3(-0.05, 1.78, -5.56))
	_add_proxy("BoothWallENorthJambProxy", Vector3(0.34, 3.20, 0.76), Vector3(2.90, 1.78, -7.66))
	_add_proxy("BoothWallESouthJambProxy", Vector3(0.34, 3.20, 0.52), Vector3(2.90, 1.78, -5.84))
	_add_proxy("BoothRoofProxy", Vector3(7.10, 0.44, 3.20), Vector3(-0.15, 3.56, -6.68))

	_add_proxy("SouthCurbProxy", Vector3(6.80, 0.22, 3.70), Vector3(0.0, 0.07, 6.30))
	_add_proxy("SouthPierMonolithProxy", Vector3(5.80, 6.70, 3.10), Vector3(0.0, 3.52, 6.50))
	_add_proxy("CanopyDeckProxy", Vector3(6.40, 0.60, 13.40), Vector3(0.0, 5.65, -1.52))

	# West-approach Shlagbaum safety island & South catch post proxies (outside Z=-4.25..+4.25 carriageway!)
	_add_proxy("ShlagbaumIslandProxy", Vector3(3.10, 1.15, 0.68), Vector3(BOOM_X_LOCAL, 0.575, BOOM_Z_LOCAL))
	_add_proxy("CatchPostProxy", Vector3(0.62, 1.35, 0.58), Vector3(BOOM_X_LOCAL, 0.675, 4.62))

	# Warm Tungsten Guardhouse Interior Glow (shines warmly out through slanted bay windows!)
	_booth_lamp = OmniLight3D.new()
	_booth_lamp.name = "BoothInteriorLamp"
	_booth_lamp.position = Vector3(-0.95, 2.88, -6.58)
	_booth_lamp.light_color = Color("#ffd088")
	_booth_lamp.light_energy = 3.6
	_booth_lamp.light_volumetric_fog_energy = 0.0
	_booth_lamp.omni_range = 8.4
	_booth_lamp.shadow_enabled = false
	_booth_lamp.distance_fade_enabled = true
	_booth_lamp.distance_fade_begin = 110.0
	_booth_lamp.distance_fade_length = 25.0
	add_child(_booth_lamp)

	# Warm Amber Over-Road Canopy Soffit Work Pool
	_canopy_lamp = OmniLight3D.new()
	_canopy_lamp.name = "CanopyGateLamp"
	_canopy_lamp.position = Vector3(0.0, 4.95, 0.0)
	_canopy_lamp.light_color = Color("#ff9e3b")
	_canopy_lamp.light_energy = 14.5
	_canopy_lamp.light_volumetric_fog_energy = 1.15
	_canopy_lamp.omni_range = 20.0
	_canopy_lamp.shadow_enabled = false
	_canopy_lamp.distance_fade_enabled = true
	_canopy_lamp.distance_fade_begin = 140.0
	_canopy_lamp.distance_fade_length = 35.0
	add_child(_canopy_lamp)

	# Twin Gooseneck Pier Floodlamp Pools (West & East faces of South concrete abutment pier)
	_pier_lamp_w = OmniLight3D.new()
	_pier_lamp_w.name = "SouthPierGooseneckLight_W"
	_pier_lamp_w.position = Vector3(-3.55, 5.72, 6.45)
	_pier_lamp_w.light_color = Color("#ffaa4c")
	_pier_lamp_w.light_energy = 5.4
	_pier_lamp_w.light_volumetric_fog_energy = 0.0
	_pier_lamp_w.omni_range = 12.0
	_pier_lamp_w.shadow_enabled = false
	_pier_lamp_w.distance_fade_enabled = true
	_pier_lamp_w.distance_fade_begin = 120.0
	_pier_lamp_w.distance_fade_length = 30.0
	add_child(_pier_lamp_w)

	_pier_lamp_e = OmniLight3D.new()
	_pier_lamp_e.name = "SouthPierGooseneckLight_E"
	_pier_lamp_e.position = Vector3(3.55, 5.72, 6.45)
	_pier_lamp_e.light_color = Color("#ffaa4c")
	_pier_lamp_e.light_energy = 5.4
	_pier_lamp_e.light_volumetric_fog_energy = 0.0
	_pier_lamp_e.omni_range = 12.0
	_pier_lamp_e.shadow_enabled = false
	_pier_lamp_e.distance_fade_enabled = true
	_pier_lamp_e.distance_fade_begin = 120.0
	_pier_lamp_e.distance_fade_length = 30.0
	add_child(_pier_lamp_e)


func _build_boom_assembly() -> void:
	if ResourceLoader.exists(PATH_BOOM_PED_GLB):
		var psc: PackedScene = load(PATH_BOOM_PED_GLB) as PackedScene
		if psc != null:
			var pinst: Node3D = psc.instantiate() as Node3D
			pinst.name = "BoomPedestalMesh"
			pinst.position = Vector3(BOOM_X_LOCAL, BOOM_PED_Y_LOCAL, BOOM_Z_LOCAL)
			pinst.rotation_degrees = Vector3(0.0, -90.0, 0.0)
			add_child(pinst)
			_cad_instances.append(pinst)

	# Flashing red beacon atop boom pedestal
	_mat_ped_beacon = _make_emissive_std("KPPPedestalBeaconMat", Color("#ff2a2a"), Color("#ff2a2a"), 1.8)
	var bmesh: SphereMesh = SphereMesh.new()
	bmesh.radius = 0.082
	bmesh.height = 0.15
	var bmi: MeshInstance3D = MeshInstance3D.new()
	bmi.name = "PedestalBeaconOrb"
	bmi.mesh = bmesh
	bmi.material_override = _mat_ped_beacon
	bmi.position = Vector3(BOOM_X_LOCAL, BOOM_PED_Y_LOCAL + 1.48, BOOM_Z_LOCAL)
	add_child(bmi)

	# Hinged Boom Pivot anchored at (-4.15, 1.15, -4.62), rotated Y=-90 deg so +X arm spans South across Z=-4.62..+4.55
	var pivot: Node3D = Node3D.new()
	pivot.name = "BoomArmPivot"
	pivot.position = Vector3(BOOM_X_LOCAL, BOOM_PIVOT_Y_LOCAL, BOOM_Z_LOCAL)
	pivot.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	add_child(pivot)

	_boom_arm_swing = Node3D.new()
	_boom_arm_swing.name = "BoomArmSwing"
	pivot.add_child(_boom_arm_swing)

	if ResourceLoader.exists(PATH_BOOM_ARM_GLB):
		var asc: PackedScene = load(PATH_BOOM_ARM_GLB) as PackedScene
		if asc != null:
			var ainst: Node3D = asc.instantiate() as Node3D
			ainst.name = "BoomArmMesh"
			_boom_arm_swing.add_child(ainst)
			_cad_instances.append(ainst)

	# Moving analytical blocker collider (auto-disabled above 54 deg lift so Lada glides through cleanly!)
	_boom_collider_body = AnimatableBody3D.new()
	_boom_collider_body.name = "BoomArmCollider"
	_boom_collider_body.collision_layer = 1
	_boom_collider_body.collision_mask = 0
	_boom_collider_body.sync_to_physics = false
	_boom_arm_swing.add_child(_boom_collider_body)
	_boom_col_shape = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(9.05, 0.68, 0.30)
	_boom_col_shape.shape = bs
	_boom_col_shape.position = Vector3(4.60, -0.22, 0.0)
	_boom_collider_body.add_child(_boom_col_shape)


func _build_console_and_crt() -> void:
	# Tucked neatly along the South-West slanted observation bay window (-9 deg), facing NORTH-EAST (-Z)
	# so the operator walks in from the East door straight up to the glowing green CRT & spaker lever
	# while looking straight out the bay window at approaching vehicles & the Shlagbaum boom!
	var desk_root: Node3D = Node3D.new()
	desk_root.name = "BoothOperatorConsole"
	desk_root.position = Vector3(-1.52, 0.18, -5.98)
	desk_root.rotation_degrees = Vector3(0.0, -9.0, 0.0)
	add_child(desk_root)

	if ResourceLoader.exists(PATH_CONSOLE_GLB):
		var csc: PackedScene = load(PATH_CONSOLE_GLB) as PackedScene
		if csc != null:
			var cinst: Node3D = csc.instantiate() as Node3D
			cinst.name = "BoothConsoleMesh"
			desk_root.add_child(cinst)
			_cad_instances.append(cinst)

	# Rotation-matched analytical Jolt collider inside desk_root (zero AABB mismatch!)
	var desk_col: StaticBody3D = StaticBody3D.new()
	desk_col.name = "BoothConsoleProxyBody"
	desk_col.collision_layer = 1
	desk_col.collision_mask = 0
	desk_root.add_child(desk_col)
	var desk_cs: CollisionShape3D = CollisionShape3D.new()
	var desk_bs: BoxShape3D = BoxShape3D.new()
	desk_bs.size = Vector3(1.96, 1.02, 0.80)
	desk_cs.shape = desk_bs
	desk_cs.position = Vector3(0.0, 0.51, 0.0)
	desk_col.add_child(desk_cs)

	# Guardhouse interior instruction header mounted flush onto the North corkboard
	_add_mounted_plaque(
		self, "BoothBulletinHeader",
		Vector3(-1.35, 2.34, -7.63), Vector3.ZERO,
		1.28, 0.18,
		"POST NO. 1 - SECURITY PROTOCOL",
		"ПОСТ №1 - КПП-1 СЕКТОР 84",
		Color("#ffb000"), false
	)

	# Live 512x320 TEXTURE_FILTER_NEAREST SubViewport KGB Gate Monitor mounted inside hood (-0.42, 1.01, -0.108)
	_crt_viewport = SubViewport.new()
	_crt_viewport.name = "KPPGateCRTViewport"
	_crt_viewport.size = Vector2i(512, 320)
	_crt_viewport.disable_3d = true
	_crt_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	_crt_viewport.transparent_bg = false
	desk_root.add_child(_crt_viewport)

	var vfont: Font = load(PATH_FONT_VT323) as Font if ResourceLoader.exists(PATH_FONT_VT323) else ThemeDB.fallback_font
	_crt_drawer = _KPPCRTDrawer.new(vfont)
	_crt_drawer.name = "KPPGateCRTDrawer"
	_crt_viewport.add_child(_crt_drawer)

	_crt_screen_mat = StandardMaterial3D.new()
	_crt_screen_mat.resource_name = "KPPGateCRTScreenMat"
	_crt_screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_crt_screen_mat.albedo_color = Color.WHITE
	_crt_screen_mat.albedo_texture = _crt_viewport.get_texture()
	_crt_screen_mat.emission_enabled = true
	_crt_screen_mat.emission = Color.WHITE
	_crt_screen_mat.emission_texture = _crt_viewport.get_texture()
	_crt_screen_mat.emission_energy_multiplier = 1.15
	_crt_screen_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_owned_materials.append(_crt_screen_mat)

	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(0.42, 0.27)
	var crt_mi: MeshInstance3D = MeshInstance3D.new()
	crt_mi.name = "CRTPhosphorQuad"
	crt_mi.mesh = qm
	crt_mi.material_override = _crt_screen_mat
	crt_mi.position = Vector3(-0.42, 1.01, -0.108)
	crt_mi.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	desk_root.add_child(crt_mi)

	# Interactive Boom Control Spaker Lever inside Quadrant Stand at desk local (+0.48, 1.00, -0.04)
	_lever_pivot = Node3D.new()
	_lever_pivot.name = "BoomSpakerLeverPivot"
	_lever_pivot.position = Vector3(0.48, 1.00, -0.04)
	desk_root.add_child(_lever_pivot)

	var mat_steel: Material = _pbr_slot_map["forged_steel"] as Material
	var mat_red_knob: Material = _pbr_slot_map["alarm_red"] as Material
	var stem: CylinderMesh = CylinderMesh.new()
	stem.top_radius = 0.016
	stem.bottom_radius = 0.020
	stem.height = 0.30
	stem.radial_segments = 14
	var stem_mi: MeshInstance3D = MeshInstance3D.new()
	stem_mi.mesh = stem
	stem_mi.material_override = mat_steel
	stem_mi.position = Vector3(0.0, 0.15, 0.0)
	_lever_pivot.add_child(stem_mi)

	var knob: SphereMesh = SphereMesh.new()
	knob.radius = 0.038
	knob.height = 0.072
	var knob_mi: MeshInstance3D = MeshInstance3D.new()
	knob_mi.mesh = knob
	knob_mi.material_override = mat_red_knob
	knob_mi.position = Vector3(0.0, 0.30, 0.0)
	_lever_pivot.add_child(knob_mi)

	# Layer 2 Interactable Collider for Boom Lever (mandatory pointer-drag up/down per AGENTS.md)
	_lever_col_body = StaticBody3D.new()
	_lever_col_body.name = "BoomLeverInteractBody"
	_lever_col_body.collision_layer = (1 << 0) | (1 << 1)
	_lever_col_body.collision_mask = 0
	_lever_col_body.set_meta("prompt_text", "HOLD LMB & DRAG UP/DOWN : KPP-1 BOOM GATE")
	_lever_col_body.position = Vector3(0.48, 1.15, -0.04)
	desk_root.add_child(_lever_col_body)
	var lcs: CollisionShape3D = CollisionShape3D.new()
	var lbs: BoxShape3D = BoxShape3D.new()
	lbs.size = Vector3(0.32, 0.44, 0.32)
	lcs.shape = lbs
	_lever_col_body.add_child(lcs)

	_add_mounted_plaque(
		desk_root, "LeverQuadrantPlaque",
		Vector3(0.48, 0.86, -0.255), Vector3(0.0, 180.0, 0.0),
		0.26, 0.09,
		"BOOM BARRIER [DRAG]", "ШЛАГБАУМ КПП-1", Color("#ffb000"), false
	)


func _build_traffic_signals_and_signage() -> void:
	# Flush Hooded Red/Green Traffic Signal Lamps mounted directly on South Concrete Pier Cheek (Z=+5.26)
	_mat_sig_red_w = _make_emissive_std("KPPSigRedW", Color("#ff2a2a"), Color("#ff2a2a"), 3.2)
	_mat_sig_grn_w = _make_emissive_std("KPPSigGrnW", Color("#193822"), Color("#33ff66"), 0.15)
	_mat_sig_red_e = _make_emissive_std("KPPSigRedE", Color("#ff2a2a"), Color("#ff2a2a"), 3.2)
	_mat_sig_grn_e = _make_emissive_std("KPPSigGrnE", Color("#193822"), Color("#33ff66"), 0.15)

	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = 0.135
	disc.bottom_radius = 0.135
	disc.height = 0.045
	disc.radial_segments = 18

	for pair: Array in [
		["W", -3.10, 90.0, _mat_sig_red_w, _mat_sig_grn_w],
		["E", 3.10, -90.0, _mat_sig_red_e, _mat_sig_grn_e],
	]:
		var ptag: String = str(pair[0])
		var px: float = float(pair[1])
		var ry: float = float(pair[2])
		var m_red: StandardMaterial3D = pair[3] as StandardMaterial3D
		var m_grn: StandardMaterial3D = pair[4] as StandardMaterial3D

		var l_red: MeshInstance3D = MeshInstance3D.new()
		l_red.name = "TrafficRedLens_%s" % ptag
		l_red.mesh = disc
		l_red.material_override = m_red
		l_red.position = Vector3(px, 4.38, 5.26)
		l_red.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		add_child(l_red)

		var l_grn: MeshInstance3D = MeshInstance3D.new()
		l_grn.name = "TrafficGrnLens_%s" % ptag
		l_grn.mesh = disc
		l_grn.material_override = m_grn
		l_grn.position = Vector3(px, 3.96, 5.26)
		l_grn.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		add_child(l_grn)

		var sp: SpotLight3D = SpotLight3D.new()
		sp.name = "TrafficSignalSpot_%s" % ptag
		sp.position = Vector3(px + (0.18 if px > 0.0 else -0.18), 4.18, 5.26)
		sp.rotation_degrees = Vector3(-14.0, ry, 0.0)
		sp.light_color = Color("#ff2a2a")
		sp.light_energy = 4.2
		sp.light_volumetric_fog_energy = 0.0
		sp.spot_range = 24.0
		sp.spot_angle = 48.0
		sp.shadow_enabled = false
		sp.distance_fade_enabled = true
		sp.distance_fade_begin = 110.0
		sp.distance_fade_length = 30.0
		add_child(sp)
		if ptag == "W":
			_sig_spot_w = sp
		else:
			_sig_spot_e = sp

	# Mounted Rooftop Header Text flush directly on CAD SignBackPlate_W/E (X=+-0.218, zero proud floating pad!)
	_add_flush_roof_sign_text(
		"KPP_RoofSign_East",
		Vector3(0.218, 6.96, -0.50), Vector3(0.0, 90.0, 0.0),
		"КПП-1 - ПРОЕЗД ПО ПРОПУСКАМ",
		"KPP-1 - SECTOR 84 CHECKPOINT"
	)
	_add_flush_roof_sign_text(
		"KPP_RoofSign_West",
		Vector3(-0.218, 6.96, -0.50), Vector3(0.0, -90.0, 0.0),
		"КПП-1 - ПРОЕЗД ПО ПРОПУСКАМ",
		"MINATOM-84 - PLANT NO. 4"
	)

	# High-Contrast Stamped Enamel Clearance Plates matching reference ('ГАБАРИТ 5,2 М' / 'ШИРИНА 8,5 М')
	for side_x: Array in [[-3.33, -90.0, "W"], [3.33, 90.0, "E"]]:
		var fx: float = float(side_x[0])
		var fyaw: float = float(side_x[1])
		var ftag: String = str(side_x[2])
		_add_clearance_plate(
			"KPP_ClearancePlate_H_%s" % ftag,
			Vector3(fx, 5.66, -2.25), Vector3(0.0, fyaw, 0.0),
			2.15, 0.44, "ГАБАРИТ 5,2 м"
		)
		_add_clearance_plate(
			"KPP_ClearancePlate_W_%s" % ftag,
			Vector3(fx, 5.66, 1.65), Vector3(0.0, fyaw, 0.0),
			2.15, 0.44, "ШИРИНА 8,5 м"
		)


func _build_lobby_yard_breaker_box() -> void:
	# Mounted flush onto South Lobby Terrace cheek wall facing North across terrace steps
	var bx_root: Node3D = Node3D.new()
	bx_root.name = "YardFloodlightBreakerStation"
	bx_root.position = BREAKER_LOCAL_POS
	bx_root.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	add_child(bx_root)

	var mat_green: Material = _pbr_slot_map["enamel_olive"] as Material
	var mat_steel: Material = _pbr_slot_map["forged_steel"] as Material
	var mat_hazard: Material = _pbr_slot_map["hazard_yellow"] as Material
	var mat_red: Material = _pbr_slot_map["alarm_red"] as Material
	var mat_grip: Material = _pbr_slot_map["bakelite"] as Material

	_add_box_mesh(bx_root, "BreakerStandCol", Vector3(0.18, 1.08, 0.14), Vector3(0.0, 0.54, 0.0), mat_steel)
	_add_box_mesh(bx_root, "BreakerBaseFlange", Vector3(0.42, 0.06, 0.38), Vector3(0.0, 0.03, 0.0), mat_steel)
	_add_box_mesh(bx_root, "BreakerCabinet", Vector3(0.68, 0.84, 0.28), Vector3(0.0, 1.32, 0.04), mat_green)
	_add_box_mesh(bx_root, "BreakerRainHood", Vector3(0.74, 0.05, 0.38), Vector3(0.0, 1.75, 0.08), mat_steel)
	_add_box_mesh(bx_root, "BreakerHazardTrim", Vector3(0.64, 0.07, 0.04), Vector3(0.0, 0.94, 0.19), mat_hazard)

	_add_box_mesh(bx_root, "KnifeSlotPlate", Vector3(0.16, 0.28, 0.05), Vector3(-0.16, 1.34, 0.19), mat_steel)
	_breaker_blade_pivot = Node3D.new()
	_breaker_blade_pivot.name = "FloodlightKnifeSwitchPivot"
	_breaker_blade_pivot.position = Vector3(-0.16, 1.34, 0.22)
	bx_root.add_child(_breaker_blade_pivot)
	_add_box_mesh(_breaker_blade_pivot, "KnifeArm", Vector3(0.032, 0.22, 0.032), Vector3(0.0, 0.08, 0.08), mat_steel)
	_add_box_mesh(_breaker_blade_pivot, "KnifeBakeliteGrip", Vector3(0.10, 0.055, 0.055), Vector3(0.0, 0.18, 0.11), mat_grip)

	_add_box_mesh(bx_root, "AlarmGuardCollar", Vector3(0.16, 0.16, 0.05), Vector3(0.17, 1.34, 0.19), mat_hazard)
	var btn_mesh: CylinderMesh = CylinderMesh.new()
	btn_mesh.top_radius = 0.052
	btn_mesh.bottom_radius = 0.058
	btn_mesh.height = 0.07
	btn_mesh.radial_segments = 16
	_alarm_btn_cap = MeshInstance3D.new()
	_alarm_btn_cap.name = "AlarmTestButtonCap"
	_alarm_btn_cap.mesh = btn_mesh
	_alarm_btn_cap.material_override = mat_red
	_alarm_btn_cap.position = Vector3(0.17, 1.34, 0.23)
	_alarm_btn_cap.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	bx_root.add_child(_alarm_btn_cap)

	_mat_breaker_led_ok = _make_emissive_std("BreakerLedOK", Color("#33ff66"), Color("#33ff66"), 3.2)
	_mat_breaker_led_alm = _make_emissive_std("BreakerLedALM", Color("#ff2a2a"), Color("#ff2a2a"), 0.25)
	var led_m: SphereMesh = SphereMesh.new()
	led_m.radius = 0.022
	led_m.height = 0.044
	var led_ok: MeshInstance3D = MeshInstance3D.new()
	led_ok.mesh = led_m
	led_ok.material_override = _mat_breaker_led_ok
	led_ok.position = Vector3(-0.16, 1.54, 0.19)
	bx_root.add_child(led_ok)
	var led_alm: MeshInstance3D = MeshInstance3D.new()
	led_alm.mesh = led_m
	led_alm.material_override = _mat_breaker_led_alm
	led_alm.position = Vector3(0.17, 1.54, 0.19)
	bx_root.add_child(led_alm)

	_add_mounted_plaque(
		bx_root, "BreakerHeaderPlaque",
		Vector3(0.0, 1.66, 0.195), Vector3.ZERO,
		0.62, 0.13,
		"YARD FLOODS [DRAG] - ALARM TEST [E]",
		"ЩИТ ОСВЕЩЕНИЯ ПЛОЩАДКИ - ТРЕВОГА",
		Color("#ffb000"), true
	)

	_add_proxy("YardBreakerBoxProxy", Vector3(0.70, 1.76, 0.36), BREAKER_LOCAL_POS + Vector3(0.0, 0.88, -0.04))

	_breaker_col_body = StaticBody3D.new()
	_breaker_col_body.name = "YardFloodBreakerBody"
	_breaker_col_body.collision_layer = (1 << 0) | (1 << 1)
	_breaker_col_body.collision_mask = 0
	_breaker_col_body.set_meta("prompt_text", "HOLD LMB & DRAG UP/DOWN : YARD FLOODLIGHTS BREAKER")
	_breaker_col_body.position = Vector3(-0.16, 1.36, 0.24)
	bx_root.add_child(_breaker_col_body)
	var bcs: CollisionShape3D = CollisionShape3D.new()
	var bbs: BoxShape3D = BoxShape3D.new()
	bbs.size = Vector3(0.28, 0.42, 0.28)
	bcs.shape = bbs
	_breaker_col_body.add_child(bcs)

	_alarm_col_body = StaticBody3D.new()
	_alarm_col_body.name = "YardAlarmTestBody"
	_alarm_col_body.collision_layer = (1 << 0) | (1 << 1)
	_alarm_col_body.collision_mask = 0
	_alarm_col_body.set_meta("prompt_text", "PRESS E / CLICK : PERIMETER KLAXON TEST")
	_alarm_col_body.position = Vector3(0.17, 1.36, 0.24)
	bx_root.add_child(_alarm_col_body)
	var acs: CollisionShape3D = CollisionShape3D.new()
	var abs_shape: BoxShape3D = BoxShape3D.new()
	abs_shape.size = Vector3(0.24, 0.32, 0.24)
	acs.shape = abs_shape
	_alarm_col_body.add_child(acs)

	_breaker_lamp = OmniLight3D.new()
	_breaker_lamp.name = "BreakerBoxWorkLamp"
	_breaker_lamp.position = Vector3(0.0, 1.62, 0.42)
	_breaker_lamp.light_color = Color("#ff9e3b")
	_breaker_lamp.light_energy = 2.4
	_breaker_lamp.light_volumetric_fog_energy = 0.0
	_breaker_lamp.omni_range = 3.2
	_breaker_lamp.shadow_enabled = false
	_breaker_lamp.distance_fade_enabled = true
	_breaker_lamp.distance_fade_begin = 110.0
	_breaker_lamp.distance_fade_length = 25.0
	bx_root.add_child(_breaker_lamp)


func _build_spatial_audio() -> void:
	var can_audio: bool = not Engine.is_editor_hint() and DisplayServer.get_name() != "headless" and AudioServer.get_driver_name() != "Dummy"
	_sfx_latch = AudioStreamPlayer3D.new()
	_sfx_latch.name = "KPPLatchAudio"
	_sfx_latch.position = Vector3(BOOM_X_LOCAL, 1.20, BOOM_Z_LOCAL)
	_sfx_latch.max_distance = 52.0
	if can_audio and ResourceLoader.exists(PATH_SFX_LATCH):
		_sfx_latch.stream = load(PATH_SFX_LATCH) as AudioStream
	add_child(_sfx_latch)

	_sfx_winch = AudioStreamPlayer3D.new()
	_sfx_winch.name = "KPPWinchAudio"
	_sfx_winch.position = Vector3(BOOM_X_LOCAL, 1.20, BOOM_Z_LOCAL)
	_sfx_winch.max_distance = 60.0
	_sfx_winch.volume_db = -4.0
	if can_audio and ResourceLoader.exists(PATH_SFX_WINCH):
		_sfx_winch.stream = load(PATH_SFX_WINCH) as AudioStream
	add_child(_sfx_winch)

	_sfx_breaker = AudioStreamPlayer3D.new()
	_sfx_breaker.name = "BreakerClackAudio"
	_sfx_breaker.position = BREAKER_LOCAL_POS + Vector3(0.0, 1.35, -0.25)
	_sfx_breaker.max_distance = 28.0
	if can_audio and ResourceLoader.exists(PATH_SFX_CLACK):
		_sfx_breaker.stream = load(PATH_SFX_CLACK) as AudioStream
	add_child(_sfx_breaker)


func _set_boom_open(open_state: bool, animate: bool) -> void:
	_boom_open = open_state
	var target_deg: float = BOOM_OPEN_DEG if _boom_open else 0.0
	var target_lever_x: float = 34.0 if _boom_open else -34.0

	if _boom_tween != null and _boom_tween.is_valid():
		_boom_tween.kill()
	if _lever_tween != null and _lever_tween.is_valid():
		_lever_tween.kill()

	if animate and is_inside_tree() and not Engine.is_editor_hint():
		_boom_tween = create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUAD)
		_boom_tween.tween_property(self, "_boom_angle_deg_prop", target_deg, 0.85)
		_boom_tween.tween_callback(_stop_winch_audio)
		_lever_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		if _lever_pivot != null:
			_lever_tween.tween_property(_lever_pivot, "rotation_degrees:x", target_lever_x, 0.28)
		_play_boom_sfx()
	else:
		_set_boom_angle(target_deg)
		if _lever_pivot != null:
			_lever_pivot.rotation_degrees.x = target_lever_x

	_update_traffic_signal_colors()
	_refresh_crt_readout()
	boom_state_changed.emit(_boom_open)


var _boom_angle_deg_prop: float:
	get:
		return _boom_angle_deg
	set(value):
		_set_boom_angle(value)


func _set_boom_angle(deg: float) -> void:
	_boom_angle_deg = deg
	if _boom_arm_swing != null:
		_boom_arm_swing.rotation_degrees.z = deg
	if _boom_col_shape != null:
		_boom_col_shape.disabled = (deg >= 54.0)


func _stop_winch_audio() -> void:
	if is_instance_valid(_sfx_winch) and _sfx_winch.playing:
		_sfx_winch.stop()


func _apply_breaker_visuals(play_audio: bool) -> void:
	var target_x: float = 35.0 if _floodlights_enabled else -42.0
	if _breaker_tween != null and _breaker_tween.is_valid():
		_breaker_tween.kill()
	if _breaker_blade_pivot != null:
		if play_audio and is_inside_tree() and not Engine.is_editor_hint():
			_breaker_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
			_breaker_tween.tween_property(_breaker_blade_pivot, "rotation_degrees:x", target_x, 0.22)
		else:
			_breaker_blade_pivot.rotation_degrees.x = target_x
	if _mat_breaker_led_ok != null:
		_mat_breaker_led_ok.emission = Color("#33ff66") if _floodlights_enabled else Color("#ffb000")
		_mat_breaker_led_ok.emission_energy_multiplier = 3.2 if _floodlights_enabled else 0.75
	if play_audio and _sfx_breaker != null and _sfx_breaker.stream != null and not Engine.is_editor_hint():
		_sfx_breaker.play()


func _apply_alarm_btn_visuals(play_audio: bool) -> void:
	var target_z: float = 0.205 if _alarm_test_active else 0.23
	if _alarm_tween != null and _alarm_tween.is_valid():
		_alarm_tween.kill()
	if _alarm_btn_cap != null:
		if play_audio and is_inside_tree() and not Engine.is_editor_hint():
			_alarm_tween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
			_alarm_tween.tween_property(_alarm_btn_cap, "position:z", target_z, 0.16)
		else:
			_alarm_btn_cap.position.z = target_z
	if _mat_breaker_led_alm != null:
		_mat_breaker_led_alm.emission_energy_multiplier = 4.5 if (_alarm_test_active or _is_redline) else 0.25
	if play_audio and _sfx_breaker != null and _sfx_breaker.stream != null and not Engine.is_editor_hint():
		_sfx_breaker.play()


func _update_traffic_signal_colors() -> void:
	var red_e: float = 0.12 if _boom_open else 3.4
	var grn_e: float = 3.4 if _boom_open else 0.12
	var sig_col: Color = Color("#33ff66") if _boom_open else Color("#ff2a2a")
	for m_r: StandardMaterial3D in [_mat_sig_red_w, _mat_sig_red_e]:
		if m_r != null:
			m_r.albedo_color = Color("#ff2a2a") if not _boom_open else Color("#300909")
			m_r.emission_energy_multiplier = red_e
	for m_g: StandardMaterial3D in [_mat_sig_grn_w, _mat_sig_grn_e]:
		if m_g != null:
			m_g.albedo_color = Color("#33ff66") if _boom_open else Color("#122e19")
			m_g.emission_energy_multiplier = grn_e
	for sp: SpotLight3D in [_sig_spot_w, _sig_spot_e]:
		if sp != null:
			sp.light_color = sig_col


func _refresh_crt_readout() -> void:
	if _crt_drawer != null and _crt_drawer.has_method("update_state"):
		_crt_drawer.call("update_state", _boom_open, _floodlights_enabled, _alarm_test_active or _is_redline, _facility_mw, _crt_blink, _vehicle_in_proximity)
		if is_instance_valid(_crt_viewport) and is_visible_in_tree():
			_crt_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


class _KPPCRTDrawer extends Control:
	var _font: Font = null
	var _boom_open: bool = false
	var _floods_on: bool = true
	var _alarm: bool = false
	var _mw: float = 40.0
	var _blink: bool = false
	var _veh_prox: bool = false

	func _init(p_font: Font) -> void:
		_font = p_font
		size = Vector2(512.0, 320.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func update_state(boom_open: bool, floods_on: bool, alarm: bool, mw: float, blink: bool, veh_prox: bool = false) -> void:
		_boom_open = boom_open
		_floods_on = floods_on
		_alarm = alarm
		_mw = mw
		_blink = blink
		_veh_prox = veh_prox
		queue_redraw()

	func _draw() -> void:
		var sz: Vector2 = size
		draw_rect(Rect2(Vector2.ZERO, sz), Color("#051409"))
		draw_rect(Rect2(Vector2(6.0, 6.0), sz - Vector2(12.0, 12.0)), Color("#1d6e35"), false, 2.0)
		for sy: int in range(8, int(sz.y) - 8, 5):
			draw_line(Vector2(8.0, float(sy)), Vector2(sz.x - 8.0, float(sy)), Color(0.0, 0.0, 0.0, 0.22), 1.0)
		if _font == null:
			return
		var col_grn: Color = Color("#33ff66")
		var col_amb: Color = Color("#ffb000")
		var col_red: Color = Color("#ff2a2a")
		draw_string(_font, Vector2(18.0, 42.0), "KGB KPP-1 CHECKPOINT // SECTOR 84", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, col_grn)
		draw_line(Vector2(18.0, 56.0), Vector2(sz.x - 18.0, 56.0), col_grn, 2.0)

		var gate_txt: String = "OPEN [CLEAR]" if _boom_open else "LOCKED [DOWN]"
		var flood_txt: String = "ON" if _floods_on else "BLACKOUT"
		var alm_txt: String = "ACTIVE [!]" if _alarm else "STANDBY"
		var sens_txt: String = "VAZ-2106 [84-04 MHT] CLEARED" if _veh_prox else "INDUCTION LOOP: IDLE"
		draw_string(_font, Vector2(18.0, 100.0), "BOOM GATE : %s" % gate_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, col_grn if _boom_open else col_amb)
		draw_string(_font, Vector2(18.0, 138.0), "YARD GRID : %s (%.0f MW)" % [flood_txt, _mw], HORIZONTAL_ALIGNMENT_LEFT, -1, 25, col_grn if _floods_on else col_amb)
		draw_string(_font, Vector2(18.0, 176.0), "KLAXON    : %s" % alm_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 25, col_red if _alarm else col_grn)
		draw_string(_font, Vector2(18.0, 214.0), "SENSOR    : %s" % sens_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, col_grn if _veh_prox else col_amb)
		draw_line(Vector2(18.0, 244.0), Vector2(sz.x - 18.0, 244.0), Color("#1d6e35"), 2.0)
		var cur: String = "_" if _blink else " "
		draw_string(_font, Vector2(18.0, 286.0), "[AUTO-LOOP / LMB DRAG] BOOM GATE%s" % cur, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col_amb)


func _play_boom_sfx() -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	if _sfx_latch != null and _sfx_latch.stream != null:
		_sfx_latch.play()
	if _sfx_winch != null and _sfx_winch.stream != null:
		_sfx_winch.play()


func _raycast_interactable() -> String:
	var vp: Viewport = get_viewport()
	if vp == null:
		return ""
	var cam: Camera3D = vp.get_camera_3d()
	if cam == null:
		return ""
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space == null:
		return ""
	var pt: Vector2 = _pointer_screen_pos()
	var origin: Vector3 = cam.project_ray_origin(pt)
	var dir: Vector3 = cam.project_ray_normal(pt)
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, origin + dir * 4.2, 1 << 1)
	query.collide_with_bodies = true
	var hit: Dictionary = space.intersect_ray(query)
	if hit.is_empty():
		return ""
	var collider: Object = hit.get("collider", null)
	if collider == _lever_col_body:
		return "lever"
	if collider == _breaker_col_body:
		return "breaker"
	if collider == _alarm_col_body:
		return "alarm"
	return ""


func _pointer_screen_pos() -> Vector2:
	var vp: Viewport = get_viewport()
	if vp == null:
		return Vector2.ZERO
	return InputRouter.get_aim_screen_pos(vp)


func _add_proxy(p_name: String, size_v: Vector3, pos: Vector3) -> void:
	if _static_body == null:
		return
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size_v
	cs.shape = bs
	cs.position = pos
	_static_body.add_child(cs)


func _add_box_mesh(parent: Node3D, m_name: String, size_v: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size_v
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = m_name
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_flush_roof_sign_text(
	p_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	cyr_text: String,
	en_text: String
) -> void:
	var pr: Node3D = Node3D.new()
	pr.name = p_name
	pr.position = pos
	pr.rotation_degrees = rot_deg
	add_child(pr)

	var l1: Label3D = Label3D.new()
	l1.name = "BacklitRoofSign_CYR"
	l1.text = cyr_text
	if ResourceLoader.exists(PATH_FONT_CYR):
		l1.font = load(PATH_FONT_CYR) as Font
	l1.font_size = 54
	l1.pixel_size = 0.0086
	l1.modulate = Color("#f0bc4a")
	l1.outline_size = 5
	l1.outline_modulate = Color("#080a09")
	l1.position = Vector3(0.0, 0.22, 0.010)
	pr.add_child(l1)

	var l2: Label3D = Label3D.new()
	l2.name = "BacklitRoofSign_EN"
	l2.text = en_text
	if ResourceLoader.exists(PATH_FONT_KREMLIN):
		l2.font = load(PATH_FONT_KREMLIN) as Font
	l2.font_size = 38
	l2.pixel_size = 0.0064
	l2.modulate = Color("#e6dec3")
	l2.outline_size = 4
	l2.outline_modulate = Color("#080a09")
	l2.position = Vector3(0.0, -0.32, 0.010)
	pr.add_child(l2)


func _add_clearance_plate(
	p_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	w: float,
	h: float,
	cyr_text: String
) -> void:
	var pr: Node3D = Node3D.new()
	pr.name = p_name
	pr.position = pos
	pr.rotation_degrees = rot_deg
	add_child(pr)

	var mat_border: Material = _pbr_slot_map.get("forged_steel", null) as Material
	var mat_face: StandardMaterial3D = _make_pbr_std(
		"KPP_ClearanceEnamel", PATH_PAINTED_CONC_DIFF, PATH_PAINTED_CONC_NOR, PATH_PAINTED_CONC_ARM,
		Color("#ddd5c2"), Vector3(1.1, 1.1, 1.1), 0.48, 0.06
	)
	mat_face.emission_enabled = true
	mat_face.emission = Color("#b8b09c")
	mat_face.emission_energy_multiplier = 0.28
	_add_box_mesh(pr, "ClearanceFrame", Vector3(w + 0.08, h + 0.08, 0.024), Vector3(0.0, 0.0, -0.004), mat_border)
	_add_box_mesh(pr, "ClearanceFace", Vector3(w, h, 0.026), Vector3.ZERO, mat_face)

	var lbl: Label3D = Label3D.new()
	lbl.name = "BacklitClearanceText"
	lbl.text = cyr_text
	if ResourceLoader.exists(PATH_FONT_CYR):
		lbl.font = load(PATH_FONT_CYR) as Font
	lbl.font_size = 46
	lbl.pixel_size = 0.0054
	lbl.modulate = Color("#141816")
	lbl.outline_size = 1
	lbl.outline_modulate = Color("#d8d0be")
	lbl.position = Vector3(0.0, 0.0, 0.018)
	pr.add_child(lbl)


func _add_mounted_plaque(
	parent: Node3D,
	p_name: String,
	pos: Vector3,
	rot_deg: Vector3,
	w: float,
	h: float,
	en_text: String,
	cyr_text: String,
	ink: Color,
	backlit: bool
) -> void:
	var pr: Node3D = Node3D.new()
	pr.name = p_name
	pr.position = pos
	pr.rotation_degrees = rot_deg
	parent.add_child(pr)

	var mat_pad: Material = _pbr_slot_map.get("plaque_pad", null) as Material
	if mat_pad == null:
		mat_pad = load(PATH_PLAQUE_MAT) as Material if ResourceLoader.exists(PATH_PLAQUE_MAT) else _make_pbr_std(
			"KPPPlaquePad", PATH_METAL2_DIFF, PATH_METAL2_NOR, PATH_METAL2_ARM,
			Color("#161b19"), Vector3(1.0, 1.0, 1.0), 0.72, 0.25
		)
	_add_box_mesh(pr, "PlaquePad", Vector3(w, h, 0.03), Vector3.ZERO, mat_pad)

	var l_prefix: String = "Backlit" if backlit else "Plate"
	var l1: Label3D = Label3D.new()
	l1.name = "%s_CYR" % l_prefix
	l1.text = cyr_text
	if ResourceLoader.exists(PATH_FONT_CYR):
		l1.font = load(PATH_FONT_CYR) as Font
	l1.font_size = int(clampf(h * 44.0, 18.0, 48.0))
	l1.pixel_size = clampf(h * 0.0066, 0.0014, 0.0082)
	l1.modulate = ink
	l1.outline_size = 4
	l1.outline_modulate = Color("#080a09")
	l1.position = Vector3(0.0, h * 0.16, 0.022)
	pr.add_child(l1)

	var l2: Label3D = Label3D.new()
	l2.name = "%s_EN" % l_prefix
	l2.text = en_text
	if ResourceLoader.exists(PATH_FONT_KREMLIN):
		l2.font = load(PATH_FONT_KREMLIN) as Font
	l2.font_size = int(clampf(h * 32.0, 14.0, 34.0))
	l2.pixel_size = clampf(h * 0.0048, 0.0010, 0.0062)
	l2.modulate = Color("#e6dec3")
	l2.outline_size = 3
	l2.outline_modulate = Color("#080a09")
	l2.position = Vector3(0.0, -h * 0.24, 0.022)
	pr.add_child(l2)


func _make_pbr_std(
	m_name: String,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	tint: Color,
	tri_scale: Vector3,
	rough: float,
	metal: float
) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = tint
	m.roughness = rough
	m.metallic = metal
	m.uv1_triplanar = true
	m.uv1_scale = tri_scale
	if ResourceLoader.exists(p_diff):
		var td: Texture2D = load(p_diff) as Texture2D
		m.albedo_texture = td
		_owned_textures.append(td)
	if ResourceLoader.exists(p_nor):
		var tn: Texture2D = load(p_nor) as Texture2D
		m.normal_enabled = true
		m.normal_scale = 0.80
		m.normal_texture = tn
		_owned_textures.append(tn)
	if ResourceLoader.exists(p_arm):
		var ta: Texture2D = load(p_arm) as Texture2D
		m.ao_enabled = true
		m.ao_texture = ta
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.roughness_texture = ta
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		_owned_textures.append(ta)
	_owned_materials.append(m)
	return m


func _make_emissive_std(m_name: String, alb: Color, em: Color, energy: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = alb
	m.emission_enabled = true
	m.emission = em
	m.emission_energy_multiplier = energy
	_owned_materials.append(m)
	return m
