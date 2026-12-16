@tool
class_name KPPGatehouse3D
extends Node3D

## Walkable KPP-1 Soviet Checkpoint Gatehouse, interactive boom barrier (pointer-drag + E spaker),
## live low-res KGB Gate Monitor CRT, overhead RED/GREEN traffic signals, and Lobby Terrace
## Outdoor Yard Floodlight Breaker + Crimson ALARM TEST Station.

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

const PATH_SFX_LATCH: String = "res://assets/audio/doors/blast_bolt_unlatch_v01.wav"
const PATH_SFX_CLACK: String = "res://assets/audio/reactor/rzm_contactor_clack_v01.wav"
const PATH_SFX_WINCH: String = "res://assets/audio/reactor/rzm_winch_groan_loop.wav"

const GROUP_3D_INTERACTABLES: StringName = &"sector84_3d_interactables"

# Offset from KPP-1 origin (-175.80, 4.40, -40.00) to Lobby Terrace South Cheek Wall (-18.75, 5.00, -36.24)
const BREAKER_LOCAL_POS: Vector3 = Vector3(157.05, 0.60, 3.76)

var _boom_open: bool = false
var _boom_angle_deg: float = 0.0
var _floodlights_enabled: bool = true
var _alarm_test_active: bool = false

var _dragging_target: String = ""
var _drag_start_y: float = 0.0
var _drag_start_open: bool = false

var _static_body: StaticBody3D = null
var _boom_collider_body: AnimatableBody3D = null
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
			sm.emission_texture = null
	_owned_materials.clear()
	_owned_textures.clear()
	_cad_instances.clear()

	_mat_sig_red_w = null
	_mat_sig_grn_w = null
	_mat_sig_red_e = null
	_mat_sig_grn_e = null
	_mat_ped_beacon = null
	_mat_breaker_led_ok = null
	_mat_breaker_led_alm = null
	_boom_collider_body = null
	_boom_arm_swing = null
	_lever_pivot = null
	_breaker_blade_pivot = null
	_alarm_btn_cap = null
	_lever_col_body = null
	_breaker_col_body = null
	_alarm_col_body = null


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

	_crt_tick_acc += delta
	if _crt_tick_acc >= 0.65:
		_crt_tick_acc = 0.0
		_crt_blink = not _crt_blink
		_refresh_crt_readout()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var hit_tag: String = _raycast_interactable()
				if not hit_tag.is_empty():
					if hit_tag == "alarm":
						_toggle_alarm_test()
						get_viewport().set_input_as_handled()
					elif hit_tag == "lever" or hit_tag == "breaker":
						_dragging_target = hit_tag
						_drag_start_y = _pointer_screen_pos().y
						_drag_start_open = _boom_open if hit_tag == "lever" else _floodlights_enabled
						get_viewport().set_input_as_handled()
			else:
				if not _dragging_target.is_empty():
					var dy: float = _pointer_screen_pos().y - _drag_start_y
					if absf(dy) < 12.0:
						if _dragging_target == "lever":
							_set_boom_open(not _boom_open, true)
						elif _dragging_target == "breaker":
							set_floodlights_enabled(not _floodlights_enabled, true)
					_dragging_target = ""
					get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		if not _dragging_target.is_empty():
			var dy_m: float = _pointer_screen_pos().y - _drag_start_y
			if _dragging_target == "lever":
				if dy_m < -24.0 and not _boom_open:
					_set_boom_open(true, true)
					_drag_start_y = _pointer_screen_pos().y
				elif dy_m > 24.0 and _boom_open:
					_set_boom_open(false, true)
					_drag_start_y = _pointer_screen_pos().y
			elif _dragging_target == "breaker":
				if dy_m < -24.0 and not _floodlights_enabled:
					set_floodlights_enabled(true, true)
					_drag_start_y = _pointer_screen_pos().y
				elif dy_m > 24.0 and _floodlights_enabled:
					set_floodlights_enabled(false, true)
					_drag_start_y = _pointer_screen_pos().y
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"interact"):
		var hit_e: String = _raycast_interactable()
		if hit_e == "lever":
			_set_boom_open(not _boom_open, true)
			get_viewport().set_input_as_handled()
		elif hit_e == "breaker":
			set_floodlights_enabled(not _floodlights_enabled, true)
			get_viewport().set_input_as_handled()
		elif hit_e == "alarm":
			_toggle_alarm_test()
			get_viewport().set_input_as_handled()


func is_dragging() -> bool:
	return not _dragging_target.is_empty()


func cancel_drag() -> void:
	_dragging_target = ""


func is_boom_open() -> bool:
	return _boom_open


func set_boom_open_immediate(open_state: bool) -> void:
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
		_booth_lamp.light_energy = 2.6 * mw_ratio if facility_mw > 0.5 else 0.20
	if _canopy_lamp != null:
		var canopy_on: float = 1.0 if _floodlights_enabled else 0.18
		_canopy_lamp.light_energy = 13.5 * mw_ratio * canopy_on
	if _breaker_lamp != null:
		_breaker_lamp.light_energy = 2.4 * mw_ratio
	if _mat_breaker_led_alm != null:
		var alm_on: bool = _alarm_test_active or _is_redline
		_mat_breaker_led_alm.emission_energy_multiplier = 4.2 if alm_on else 0.25


func apply_exterior_materials(slot_map: Dictionary) -> void:
	for inst: Node3D in _cad_instances:
		if is_instance_valid(inst):
			_apply_slots_recursive(inst, slot_map)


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
						break
	for ch: Node in node.get_children():
		_apply_slots_recursive(ch, slot_map)


func _toggle_alarm_test() -> void:
	set_alarm_test(not _alarm_test_active, true)


func _rebuild() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()

	_kill_tweens()
	_owned_materials.clear()
	_owned_textures.clear()
	_cad_instances.clear()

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

	# Walkable & architectural analytical Jolt proxies (zero trimesh!)
	_add_proxy("NorthIslandProxy", Vector3(7.40, 0.28, 6.40), Vector3(0.0, 0.02, -6.50))
	_add_proxy("DoorRampProxy", Vector3(1.50, 0.14, 0.90), Vector3(2.30, 0.04, -4.60))
	_add_proxy("SouthIslandProxy", Vector3(6.20, 0.30, 3.10), Vector3(0.0, 0.05, 6.55))
	_add_proxy("SouthPierProxy", Vector3(4.20, 4.90, 1.00), Vector3(0.0, 2.50, 6.75))
	_add_proxy("CatchPostProxy", Vector3(0.46, 1.40, 0.46), Vector3(0.0, 0.70, 4.65))
	_add_proxy("BoothWallWProxy", Vector3(0.32, 3.20, 3.00), Vector3(-3.25, 1.70, -6.40))
	_add_proxy("BoothWallNProxy", Vector3(6.80, 3.20, 0.32), Vector3(0.0, 1.70, -7.78))
	_add_proxy("BoothWallEProxy", Vector3(0.32, 3.20, 3.00), Vector3(3.25, 1.70, -6.40))
	_add_proxy("BoothWallSLeftProxy", Vector3(4.92, 3.20, 0.32), Vector3(-0.88, 1.70, -4.95))
	_add_proxy("BoothDoorJambRProxy", Vector3(0.44, 3.20, 0.32), Vector3(3.15, 1.70, -4.95))
	_add_proxy("BoothRoofProxy", Vector3(7.10, 0.30, 3.30), Vector3(0.0, 3.32, -6.40))
	_add_proxy("CanopyDeckProxy", Vector3(7.10, 0.50, 16.40), Vector3(0.0, 5.38, 0.0))

	_booth_lamp = OmniLight3D.new()
	_booth_lamp.name = "BoothInteriorLamp"
	_booth_lamp.position = Vector3(0.0, 2.85, -6.40)
	_booth_lamp.light_color = Color("#ffcf87")
	_booth_lamp.light_energy = 2.6
	_booth_lamp.omni_range = 7.2
	_booth_lamp.shadow_enabled = false
	add_child(_booth_lamp)

	_canopy_lamp = OmniLight3D.new()
	_canopy_lamp.name = "CanopyGateLamp"
	_canopy_lamp.position = Vector3(0.0, 4.62, 0.0)
	_canopy_lamp.light_color = Color("#ff9e3b")
	_canopy_lamp.light_energy = 13.5
	_canopy_lamp.omni_range = 18.0
	_canopy_lamp.shadow_enabled = false
	add_child(_canopy_lamp)


func _build_boom_assembly() -> void:
	if ResourceLoader.exists(PATH_BOOM_PED_GLB):
		var psc: PackedScene = load(PATH_BOOM_PED_GLB) as PackedScene
		if psc != null:
			var pinst: Node3D = psc.instantiate() as Node3D
			pinst.name = "BoomPedestalMesh"
			pinst.position = Vector3(0.0, 0.0, -4.65)
			pinst.rotation_degrees = Vector3(0.0, -90.0, 0.0)
			add_child(pinst)
			_cad_instances.append(pinst)
	_add_proxy("BoomPedestalProxy", Vector3(0.92, 1.65, 0.92), Vector3(0.0, 0.82, -4.65))

	# Flashing red beacon atop boom pedestal
	_mat_ped_beacon = _make_emissive_std("KPPPedestalBeaconMat", Color("#ff2a2a"), Color("#ff2a2a"), 1.6)
	var bmesh: SphereMesh = SphereMesh.new()
	bmesh.radius = 0.088
	bmesh.height = 0.16
	var bmi: MeshInstance3D = MeshInstance3D.new()
	bmi.name = "PedestalBeaconOrb"
	bmi.mesh = bmesh
	bmi.material_override = _mat_ped_beacon
	bmi.position = Vector3(0.0, 1.56, -4.65)
	add_child(bmi)

	# Hinged Boom Pivot anchored at (0, 1.05, -4.65), rotated Y=-90 deg so +X arm spans South across Z=-4.65..+4.65
	var pivot: Node3D = Node3D.new()
	pivot.name = "BoomArmPivot"
	pivot.position = Vector3(0.0, 1.05, -4.65)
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

	# Moving analytical blocker collider (leaves carriageway open when lifted 82 deg!)
	_boom_collider_body = AnimatableBody3D.new()
	_boom_collider_body.name = "BoomArmCollider"
	_boom_collider_body.collision_layer = 1
	_boom_collider_body.collision_mask = 0
	_boom_collider_body.sync_to_physics = false
	_boom_arm_swing.add_child(_boom_collider_body)
	var cs: CollisionShape3D = CollisionShape3D.new()
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(9.10, 0.72, 0.34)
	cs.shape = bs
	cs.position = Vector3(4.65, -0.22, 0.0)
	_boom_collider_body.add_child(cs)


func _build_console_and_crt() -> void:
	var desk_root: Node3D = Node3D.new()
	desk_root.name = "BoothOperatorConsole"
	desk_root.position = Vector3(-2.05, 0.16, -6.55)
	desk_root.rotation_degrees = Vector3(0.0, -105.0, 0.0)
	add_child(desk_root)

	if ResourceLoader.exists(PATH_CONSOLE_GLB):
		var csc: PackedScene = load(PATH_CONSOLE_GLB) as PackedScene
		if csc != null:
			var cinst: Node3D = csc.instantiate() as Node3D
			cinst.name = "BoothConsoleMesh"
			desk_root.add_child(cinst)
			_cad_instances.append(cinst)

	_add_proxy("BoothConsoleProxy", Vector3(0.90, 1.05, 2.02), Vector3(-2.05, 0.68, -6.55))

	# Live 512x320 TEXTURE_FILTER_NEAREST SubViewport KGB Gate Monitor mounted inside hood (-0.42, 1.01, -0.105)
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

	var mat_steel: StandardMaterial3D = _make_std("KPPLeverSteel", Color("#8a9094"), 0.85, 0.34)
	var mat_bakelite: StandardMaterial3D = _make_std("KPPLeverKnob", Color("#b8221c"), 0.15, 0.32)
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
	knob_mi.material_override = mat_bakelite
	knob_mi.position = Vector3(0.0, 0.30, 0.0)
	_lever_pivot.add_child(knob_mi)

	# Layer 2 Interactable Collider for Boom Lever (pointer-drag up/down or press E)
	_lever_col_body = StaticBody3D.new()
	_lever_col_body.name = "BoomLeverInteractBody"
	_lever_col_body.collision_layer = (1 << 0) | (1 << 1)
	_lever_col_body.collision_mask = 0
	_lever_col_body.set_meta("prompt_text", "HOLD LMB & DRAG / PRESS E : KPP-1 BOOM GATE")
	_lever_col_body.position = Vector3(0.48, 1.15, -0.04)
	desk_root.add_child(_lever_col_body)
	var lcs: CollisionShape3D = CollisionShape3D.new()
	var lbs: BoxShape3D = BoxShape3D.new()
	lbs.size = Vector3(0.32, 0.44, 0.32)
	lcs.shape = lbs
	_lever_col_body.add_child(lcs)

	# Engraved Console Plaque on Quadrant Stand
	_add_mounted_plaque(
		desk_root, "LeverQuadrantPlaque",
		Vector3(0.48, 0.86, -0.255), Vector3(0.0, 180.0, 0.0),
		0.26, 0.09,
		"BOOM BARRIER [DRAG]", "ШЛАГБАУМ КПП-1", Color("#ffb000"), false
	)


func _build_traffic_signals_and_signage() -> void:
	# Overhead West & East Red/Green Traffic Signal Lamps inside TrafficSigBox_W (-3.65) and _E (+3.65)
	_mat_sig_red_w = _make_emissive_std("KPPSigRedW", Color("#ff2a2a"), Color("#ff2a2a"), 3.2)
	_mat_sig_grn_w = _make_emissive_std("KPPSigGrnW", Color("#193822"), Color("#33ff66"), 0.15)
	_mat_sig_red_e = _make_emissive_std("KPPSigRedE", Color("#ff2a2a"), Color("#ff2a2a"), 3.2)
	_mat_sig_grn_e = _make_emissive_std("KPPSigGrnE", Color("#193822"), Color("#33ff66"), 0.15)

	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = 0.14
	disc.bottom_radius = 0.14
	disc.height = 0.05
	disc.radial_segments = 16

	for pair: Array in [
		["W", -3.84, 90.0, _mat_sig_red_w, _mat_sig_grn_w],
		["E", 3.84, -90.0, _mat_sig_red_e, _mat_sig_grn_e],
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
		l_red.position = Vector3(px, 4.66, 0.0)
		l_red.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		add_child(l_red)

		var l_grn: MeshInstance3D = MeshInstance3D.new()
		l_grn.name = "TrafficGrnLens_%s" % ptag
		l_grn.mesh = disc
		l_grn.material_override = m_grn
		l_grn.position = Vector3(px, 4.24, 0.0)
		l_grn.rotation_degrees = Vector3(0.0, 0.0, 90.0)
		add_child(l_grn)

		var sp: SpotLight3D = SpotLight3D.new()
		sp.name = "TrafficSignalSpot_%s" % ptag
		sp.position = Vector3(px + (0.16 if px > 0 else -0.16), 4.45, 0.0)
		sp.rotation_degrees = Vector3(-12.0, ry, 0.0)
		sp.light_color = Color("#ff2a2a")
		sp.light_energy = 4.5
		sp.spot_range = 24.0
		sp.spot_angle = 48.0
		sp.shadow_enabled = false
		add_child(sp)
		if ptag == "W":
			_sig_spot_w = sp
		else:
			_sig_spot_e = sp

	# Mounted Kremlin & Cyrillic Roof Truss Signage on East (yard) and West (highway approach) faces
	_add_mounted_plaque(
		self, "KPP_RoofSign_East",
		Vector3(0.28, 6.53, 0.0), Vector3(0.0, 90.0, 0.0),
		9.20, 1.04,
		"KPP-1  •  SECTOR 84 CHECKPOINT",
		"КПП-1  •  ЗАПРЕТНАЯ ЗОНА  •  ПРОЕЗД ПО ПРОПУСКАМ",
		Color("#ffb000"), true
	)
	_add_mounted_plaque(
		self, "KPP_RoofSign_West",
		Vector3(-0.28, 6.53, 0.0), Vector3(0.0, -90.0, 0.0),
		9.20, 1.04,
		"MINATOM-84  •  PLANT NO. 4",
		"СТОП  •  КПП-1  •  АЭС №4 ИМЕНИ ЛЕНИНА",
		Color("#ffb000"), true
	)


func _build_lobby_yard_breaker_box() -> void:
	# Mounted flush onto South Lobby Terrace cheek wall facing North across terrace steps
	var bx_root: Node3D = Node3D.new()
	bx_root.name = "YardFloodlightBreakerStation"
	bx_root.position = BREAKER_LOCAL_POS
	bx_root.rotation_degrees = Vector3(0.0, 180.0, 0.0)
	add_child(bx_root)

	var mat_green: StandardMaterial3D = _make_std("BreakerBoxGreen", Color("#2b4236"), 0.25, 0.48)
	var mat_steel: StandardMaterial3D = _make_std("BreakerSteelTrim", Color("#2b3133"), 0.78, 0.38)
	var mat_hazard: StandardMaterial3D = _make_std("BreakerHazard", Color("#ffb000"), 0.15, 0.44)
	var mat_red: StandardMaterial3D = _make_std("BreakerAlarmCap", Color("#ff2a2a"), 0.15, 0.34)

	# Bolted steel mounting pedestal + heavy waterproof enclosure (flush at Z=0, facing -Z locally -> +Z? wait: rot 180 makes local +Z face North -Z in world!)
	_add_box_mesh(bx_root, "BreakerStandCol", Vector3(0.18, 1.08, 0.14), Vector3(0.0, 0.54, 0.0), mat_steel)
	_add_box_mesh(bx_root, "BreakerBaseFlange", Vector3(0.42, 0.06, 0.38), Vector3(0.0, 0.03, 0.0), mat_steel)
	_add_box_mesh(bx_root, "BreakerCabinet", Vector3(0.68, 0.84, 0.28), Vector3(0.0, 1.32, 0.04), mat_green)
	_add_box_mesh(bx_root, "BreakerRainHood", Vector3(0.74, 0.05, 0.38), Vector3(0.0, 1.75, 0.08), mat_steel)
	_add_box_mesh(bx_root, "BreakerHazardTrim", Vector3(0.64, 0.07, 0.04), Vector3(0.0, 0.94, 0.19), mat_hazard)

	# Knife switch quadrant & pivoted steel + bakelite throw handle on left half (X=-0.16, Y=1.34, Z=+0.20)
	_add_box_mesh(bx_root, "KnifeSlotPlate", Vector3(0.16, 0.28, 0.05), Vector3(-0.16, 1.34, 0.19), mat_steel)
	_breaker_blade_pivot = Node3D.new()
	_breaker_blade_pivot.name = "FloodlightKnifeSwitchPivot"
	_breaker_blade_pivot.position = Vector3(-0.16, 1.34, 0.22)
	bx_root.add_child(_breaker_blade_pivot)
	_add_box_mesh(_breaker_blade_pivot, "KnifeArm", Vector3(0.032, 0.22, 0.032), Vector3(0.0, 0.08, 0.08), mat_steel)
	_add_box_mesh(_breaker_blade_pivot, "KnifeBakeliteGrip", Vector3(0.10, 0.055, 0.055), Vector3(0.0, 0.18, 0.11), _make_std("BreakerGripMat", Color("#141414"), 0.12, 0.36))

	# Crimson ALARM TEST mushroom button on right half (X=+0.17, Y=1.34, Z=+0.20)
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

	# Jewel LEDs above switches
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

	# Engraved plaque across top bezel
	_add_mounted_plaque(
		bx_root, "BreakerHeaderPlaque",
		Vector3(0.0, 1.66, 0.195), Vector3.ZERO,
		0.62, 0.13,
		"YARD FLOODS [DRAG] / ALARM TEST [E]",
		"ЩИТ ОСВЕЩЕНИЯ ПЛОЩАДКИ • СИГНАЛ ТРЕВОГИ",
		Color("#ffb000"), true
	)

	# Layer 1 base proxy + Layer 2 interactable hitboxes for Floodlight Knife Switch & Alarm Test Button
	_add_proxy("YardBreakerBoxProxy", Vector3(0.70, 1.76, 0.36), BREAKER_LOCAL_POS + Vector3(0.0, 0.88, -0.04))

	_breaker_col_body = StaticBody3D.new()
	_breaker_col_body.name = "YardFloodBreakerBody"
	_breaker_col_body.collision_layer = (1 << 0) | (1 << 1)
	_breaker_col_body.collision_mask = 0
	_breaker_col_body.set_meta("prompt_text", "HOLD LMB & DRAG / PRESS E : YARD FLOODLIGHTS BREAKER")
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
	_breaker_lamp.omni_range = 3.2
	_breaker_lamp.shadow_enabled = false
	bx_root.add_child(_breaker_lamp)


func _build_spatial_audio() -> void:
	var can_audio: bool = not Engine.is_editor_hint() and DisplayServer.get_name() != "headless" and AudioServer.get_driver_name() != "Dummy"
	_sfx_latch = AudioStreamPlayer3D.new()
	_sfx_latch.name = "KPPLatchAudio"
	_sfx_latch.position = Vector3(0.0, 1.15, -4.65)
	_sfx_latch.max_distance = 45.0
	if can_audio and ResourceLoader.exists(PATH_SFX_LATCH):
		_sfx_latch.stream = load(PATH_SFX_LATCH) as AudioStream
	add_child(_sfx_latch)

	_sfx_winch = AudioStreamPlayer3D.new()
	_sfx_winch.name = "KPPWinchAudio"
	_sfx_winch.position = Vector3(0.0, 1.15, -4.65)
	_sfx_winch.max_distance = 55.0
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
	var target_deg: float = 82.0 if _boom_open else 0.0
	var target_lever_x: float = 34.0 if _boom_open else -34.0

	if _boom_tween != null and _boom_tween.is_valid():
		_boom_tween.kill()
	if _lever_tween != null and _lever_tween.is_valid():
		_lever_tween.kill()

	if animate and is_inside_tree() and not Engine.is_editor_hint():
		_boom_tween = create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUAD)
		_boom_tween.tween_property(self, "_boom_angle_deg_prop", target_deg, 1.35)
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
		_crt_drawer.call("update_state", _boom_open, _floodlights_enabled, _alarm_test_active or _is_redline, _facility_mw, _crt_blink)
		if is_instance_valid(_crt_viewport) and is_visible_in_tree():
			_crt_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


class _KPPCRTDrawer extends Control:
	var _font: Font = null
	var _boom_open: bool = false
	var _floods_on: bool = true
	var _alarm: bool = false
	var _mw: float = 40.0
	var _blink: bool = false

	func _init(p_font: Font) -> void:
		_font = p_font
		size = Vector2(512.0, 320.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func update_state(boom_open: bool, floods_on: bool, alarm: bool, mw: float, blink: bool) -> void:
		_boom_open = boom_open
		_floods_on = floods_on
		_alarm = alarm
		_mw = mw
		_blink = blink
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
		draw_string(_font, Vector2(18.0, 102.0), "BOOM GATE : %s" % gate_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, col_grn if _boom_open else col_amb)
		draw_string(_font, Vector2(18.0, 142.0), "YARD GRID : %s (%.0f MW)" % [flood_txt, _mw], HORIZONTAL_ALIGNMENT_LEFT, -1, 25, col_grn if _floods_on else col_amb)
		draw_string(_font, Vector2(18.0, 182.0), "KLAXON    : %s" % alm_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 25, col_red if _alarm else col_grn)
		draw_string(_font, Vector2(18.0, 222.0), "SHIFT BUS : ZIL-131 PARKED", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, col_grn)
		draw_line(Vector2(18.0, 248.0), Vector2(sz.x - 18.0, 248.0), Color("#1d6e35"), 2.0)
		var cur: String = "_" if _blink else " "
		draw_string(_font, Vector2(18.0, 288.0), "[DRAG / E] RAISE OR LOWER BOOM%s" % cur, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, col_amb)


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
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		return vp.get_visible_rect().size * 0.5
	return vp.get_mouse_position()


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

	var mat_pad: Material = load(PATH_PLAQUE_MAT) as Material if ResourceLoader.exists(PATH_PLAQUE_MAT) else _make_std("KPPPlaquePad", Color("#141916"), 0.35, 0.55)
	_add_box_mesh(pr, "PlaquePad", Vector3(w, h, 0.03), Vector3.ZERO, mat_pad)

	var l_prefix: String = "Backlit" if backlit else "Plate"
	var l1: Label3D = Label3D.new()
	l1.name = "%s_CYR" % l_prefix
	l1.text = cyr_text
	if ResourceLoader.exists(PATH_FONT_CYR):
		l1.font = load(PATH_FONT_CYR) as Font
	l1.font_size = int(clampf(h * 46.0, 20.0, 48.0))
	l1.pixel_size = clampf(h * 0.0068, 0.0014, 0.0085)
	l1.modulate = ink
	l1.outline_size = 4
	l1.outline_modulate = Color("#080a09")
	l1.position = Vector3(0.0, h * 0.14, 0.022)
	pr.add_child(l1)

	var l2: Label3D = Label3D.new()
	l2.name = "%s_EN" % l_prefix
	l2.text = en_text
	if ResourceLoader.exists(PATH_FONT_KREMLIN):
		l2.font = load(PATH_FONT_KREMLIN) as Font
	l2.font_size = int(clampf(h * 34.0, 16.0, 36.0))
	l2.pixel_size = clampf(h * 0.0052, 0.0011, 0.0065)
	l2.modulate = Color("#e6dec3")
	l2.outline_size = 3
	l2.outline_modulate = Color("#080a09")
	l2.position = Vector3(0.0, -h * 0.22, 0.022)
	pr.add_child(l2)


func _make_std(m_name: String, col: Color, metal: float, rough: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = m_name
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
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
