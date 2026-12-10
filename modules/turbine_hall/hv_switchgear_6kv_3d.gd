@tool
class_name HVSwitchgear6kV3D
extends Node3D

## Wall-Mounted Soviet 6kV High-Voltage Breaker Cabinet (ШКАФ ВЫСОКОГО НАПРЯЖЕНИЯ — 202 Beveled CAD Parts)
## + Adjacent Steel Maintenance Doorway & Glowing Red Caged "ВЫХОД" Exit Lantern.
##
## Features:
##   - Pointer-dragged hinged chipped-green steel door (0°..-112°, Tween.TRANS_BACK latch snap!)
##   - Riveted yellow hazard triangle + white/black Kremlin/Cyrillic placard ("ВЫСОКОЕ НАПРЯЖЕНИЕ")
##   - Interior 3-phase heavy copper knife-switches (pointer-draggable spaker arc 0°..+68° with Tween snap!)
##   - Twin glazed white porcelain cylindrical HV fuses (ПК-6) with flush stamped markings
##   - Twin recessed analog square ammeters (#e6dec3, TEXTURE_FILTER_NEAREST) driven live by GameState
##   - Braided cloth cables + intermittent GPUParticles3D high-voltage electrical relay arc sparks & audio
##   - 100% analytical Jolt BoxShape3D collision proxies (ZERO trimesh!)

const PATH_SWITCHGEAR_GLB: String = "res://assets/models/turbine_hall/hv_switchgear_6kv.glb"
const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_METAL_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_DARK_STEEL_MAT: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02.tres"
const PATH_RUSTY_METAL_MAT: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet.tres"
const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR_GL: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR_GL: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const PATH_ARC_SFX: Array[String] = [
	"res://assets/audio/turbine_hall/hv_arc_crackle_v01.wav",
	"res://assets/audio/turbine_hall/hv_arc_crackle_v02.wav",
	"res://assets/audio/turbine_hall/hv_arc_crackle_v03.wav",
]
const PATH_KNIFE_SFX: Array[String] = [
	"res://assets/audio/turbine_hall/hv_knife_clank_v01.wav",
	"res://assets/audio/turbine_hall/hv_knife_clank_v02.wav",
]
const PATH_CABINET_LATCH_SFX: Array[String] = [
	"res://assets/audio/doors/cabinet_latch_v01.wav",
	"res://assets/audio/doors/cabinet_latch_v02.wav",
]
const PATH_CABINET_CREAK_SFX: Array[String] = [
	"res://assets/audio/doors/cabinet_hinge_creak_v01.wav",
	"res://assets/audio/doors/cabinet_hinge_creak_v02.wav",
]
const PATH_CABINET_CLOSE_SFX: Array[String] = [
	"res://assets/audio/doors/cabinet_door_close_v01.wav",
	"res://assets/audio/doors/cabinet_door_close_v02.wav",
]
const PATH_CHUTE_SFX: Array[String] = [
	"res://assets/audio/turbine_hall/chute_disposal_v01.wav",
	"res://assets/audio/turbine_hall/chute_disposal_v02.wav",
]
const CHUTE_POS_X: float = 1.05

const DOOR_MAX_OPEN_DEG: float = -112.0
const DOOR_DRAG_PIXELS: float = 210.0
const KNIFE_MAX_OPEN_DEG: float = 68.0
const KNIFE_DRAG_PIXELS: float = 155.0

static var _cached_ammeter_dial_tex: ImageTexture = null

var _mat_chipped_green: Material
var _mat_soviet_olive: Material
var _mat_dark_steel: Material
var _mat_cast_iron: Material
var _mat_bakelite: StandardMaterial3D
var _mat_bakelite_red: StandardMaterial3D
var _mat_copper: StandardMaterial3D
var _mat_brass: StandardMaterial3D
var _mat_porcelain: StandardMaterial3D
var _mat_porcelain_blown: StandardMaterial3D
var _mat_ceramic: StandardMaterial3D
var _mat_cloth_cable: StandardMaterial3D
var _mat_cloth_cable_ochre: StandardMaterial3D
var _mat_hazard_yellow: Material
var _mat_alarm_red: Material
var _mat_placard_white: StandardMaterial3D
var _mat_gauge_glass: StandardMaterial3D
var _mat_exit_lens_red: StandardMaterial3D
var _mat_jewel_yellow: StandardMaterial3D
var _mat_jewel_green: StandardMaterial3D
var _mat_jewel_red: StandardMaterial3D
var _mat_chrome: StandardMaterial3D

var _cyrillic_font: SystemFont
var _kremlin_font: Font

var _door_pivot: Node3D
var _knife_pivot: Node3D
var _door_collider: StaticBody3D
var _knife_collider: StaticBody3D
var _knife_col_shape: CollisionShape3D

const GROUP_3D_INTERACTABLES: StringName = &"sector84_3d_interactables"

var _door_open_frac: float = 0.0
var _door_dragging: bool = false
var _door_drag_screen_dir: Vector2 = Vector2(-1.0, 0.0)
var _door_tween: Tween

var _knife_open_frac: float = 0.0  # 0.0 = ENERGIZED/CLOSED, 1.0 = ISOLATED/OPEN
var _knife_isolated: bool = false
var _knife_dragging: bool = false
var _knife_tween: Tween

var _ammeter_needles: Array[Node3D] = []
var _spark_particles: GPUParticles3D
var _fuse_spark_particles: GPUParticles3D
var _arc_filaments: Array[MeshInstance3D] = []
var _arc_flash_light: OmniLight3D
var _arc_micro_light: OmniLight3D
var _exit_sign_light: OmniLight3D
var _cabinet_interior_light: OmniLight3D
var _arc_burst_timer: float = 0.25
var _arc_flash_decay: float = 0.0
var _force_arc_showcase: bool = false

var _fuse_bays: Dictionary = {}  # circuit_id -> Dictionary
var _fuse_socket_shapes: Array[CollisionShape3D] = []
var _fuse_insert_tweens: Dictionary = {}  # circuit_id -> Tween
var _owned_fuse_mats: Array[StandardMaterial3D] = []

var _audio_anchor: Marker3D
var _sfx_player: AudioStreamPlayer3D
var _sfx_poly: AudioStreamPolyphonic
var _arc_streams: Array[AudioStream] = []
var _knife_streams: Array[AudioStream] = []
var _cabinet_latch_streams: Array[AudioStream] = []
var _cabinet_creak_streams: Array[AudioStream] = []
var _cabinet_close_streams: Array[AudioStream] = []
var _chute_streams: Array[AudioStream] = []
var _chute_flap_pivot: Node3D = null
var _chute_tween: Tween = null
var _chute_sfx_player: AudioStreamPlayer3D = null
var _chute_sfx_poly: AudioStreamPolyphonic = null
var _door_creak_cooldown: float = 0.0

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _elapsed: float = 0.0
var _proxy_count: int = 0
var _bolt_count: int = 0


func _ready() -> void:
	for child: Node in get_children():
		child.queue_free()

	if not is_in_group(GROUP_3D_INTERACTABLES):
		add_to_group(GROUP_3D_INTERACTABLES)

	_rng.randomize()
	_ammeter_needles.clear()
	_arc_filaments.clear()
	_fuse_bays.clear()
	_fuse_socket_shapes.clear()
	_fuse_insert_tweens.clear()
	_owned_fuse_mats.clear()
	_proxy_count = 0
	_bolt_count = 0

	_init_materials()
	_instance_switchgear_glb()
	_build_multimesh_rivets_and_bolts()
	_build_flush_plaques_and_markings()
	_build_five_circuit_fuse_bank()
	_build_square_analog_ammeters()
	_build_arc_sparks_and_lights()
	_build_analytical_jolt_proxies_and_interactables()
	_build_fuse_disposal_chute()
	_build_spatial_sfx_emitter()
	_sync_knife_collider_gate()

	if not Engine.is_editor_hint():
		if not SignalBus.hv_breaker_changed.is_connected(_on_hv_breaker_changed):
			SignalBus.hv_breaker_changed.connect(_on_hv_breaker_changed)
		if not SignalBus.fuse_state_changed.is_connected(_on_fuse_state_changed):
			SignalBus.fuse_state_changed.connect(_on_fuse_state_changed)
		set_knife_throw_immediate(1.0 if GameState.hv_main_breaker_isolated else 0.0)
		set_all_fuses_visual_sync()


func _exit_tree() -> void:
	if not Engine.is_editor_hint():
		if SignalBus.hv_breaker_changed.is_connected(_on_hv_breaker_changed):
			SignalBus.hv_breaker_changed.disconnect(_on_hv_breaker_changed)
		if SignalBus.fuse_state_changed.is_connected(_on_fuse_state_changed):
			SignalBus.fuse_state_changed.disconnect(_on_fuse_state_changed)
	if _door_tween != null and _door_tween.is_valid():
		_door_tween.kill()
	_door_tween = null
	if _knife_tween != null and _knife_tween.is_valid():
		_knife_tween.kill()
	_knife_tween = null
	for tw_id: String in _fuse_insert_tweens.keys():
		var tw: Tween = _fuse_insert_tweens[tw_id] as Tween
		if tw != null and tw.is_valid():
			tw.kill()
	_fuse_insert_tweens.clear()
	if _chute_tween != null and _chute_tween.is_valid():
		_chute_tween.kill()
	_chute_tween = null
	_chute_flap_pivot = null
	if is_instance_valid(_spark_particles):
		_spark_particles.emitting = false
		_spark_particles.process_material = null
	if is_instance_valid(_fuse_spark_particles):
		_fuse_spark_particles.emitting = false
		_fuse_spark_particles.process_material = null
	_fuse_spark_particles = null
	if is_instance_valid(_sfx_player):
		_sfx_player.stop()
		_sfx_player.stream = null
	_sfx_player = null
	_sfx_poly = null
	if is_instance_valid(_chute_sfx_player):
		_chute_sfx_player.stop()
		_chute_sfx_player.stream = null
	_chute_sfx_player = null
	_chute_sfx_poly = null
	_arc_streams.clear()
	_knife_streams.clear()
	_cabinet_latch_streams.clear()
	_cabinet_creak_streams.clear()
	_cabinet_close_streams.clear()
	_chute_streams.clear()
	_fuse_bays.clear()
	_fuse_socket_shapes.clear()
	_owned_fuse_mats.clear()
	_mat_porcelain_blown = null
	_cached_ammeter_dial_tex = null


func is_dragging() -> bool:
	return _door_dragging or _knife_dragging


func cancel_drag() -> void:
	if _door_dragging:
		_end_door_drag()
	if _knife_dragging:
		_end_knife_drag()


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_bolt_instance_count() -> int:
	return _bolt_count


func is_door_open() -> bool:
	return _door_open_frac > 0.35


func is_knife_isolated() -> bool:
	return _knife_isolated


func set_door_open_immediate(open_frac: float) -> void:
	if _door_tween != null and _door_tween.is_valid():
		_door_tween.kill()
	_door_open_frac = clampf(open_frac, 0.0, 1.0)
	if _door_pivot != null:
		_door_pivot.rotation_degrees.y = lerpf(0.0, DOOR_MAX_OPEN_DEG, _door_open_frac)
	_sync_knife_collider_gate()


func set_knife_throw_immediate(open_frac: float) -> void:
	if _knife_tween != null and _knife_tween.is_valid():
		_knife_tween.kill()
	_knife_open_frac = clampf(open_frac, 0.0, 1.0)
	_knife_isolated = _knife_open_frac > 0.5
	if _knife_pivot != null:
		_knife_pivot.rotation_degrees.x = lerpf(0.0, KNIFE_MAX_OPEN_DEG, _knife_open_frac)
	if not Engine.is_editor_hint():
		GameState.set_hv_main_breaker_isolated(_knife_isolated)
		set_all_fuses_visual_sync()


func set_arc_showcase_mode(enabled: bool) -> void:
	_force_arc_showcase = enabled
	if _spark_particles != null:
		_spark_particles.one_shot = not enabled
		if enabled:
			_spark_particles.emitting = true
			_spark_particles.restart()
			_arc_flash_decay = 1.0
		else:
			_spark_particles.emitting = false
	for fil: MeshInstance3D in _arc_filaments:
		fil.visible = enabled


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	_elapsed += delta
	if _door_creak_cooldown > 0.0:
		_door_creak_cooldown = maxf(0.0, _door_creak_cooldown - delta)

	# 1. Drive twin recessed #e6dec3 square analog ammeter needles live from GameState MW load & 5-circuit fuse state
	var load_norm: float = clampf(GameState.get_total_mw() / Sector84Types.MAX_REDLINE_MW, 0.0, 1.0)
	var circuit_ratio: float = float(GameState.get_powered_circuit_count()) / float(maxi(1, Sector84Types.FUSE_CIRCUITS.size()))
	var active_frac: float = 0.0 if _knife_isolated else ((0.28 + load_norm * 0.68) * circuit_ratio)
	for idx: int in range(_ammeter_needles.size()):
		var needle: Node3D = _ammeter_needles[idx]
		var phase_offset: float = float(idx) * 0.045
		var hum_jitter: float = (
			sin(_elapsed * 50.0 * TAU + float(idx) * 1.9) * 0.012
			+ cos(_elapsed * 31.0 + float(idx) * 3.1) * 0.008
		) * (0.0 if _knife_isolated else 1.0)
		var val: float = clampf(active_frac + phase_offset + hum_jitter, 0.02, 0.98)
		# Sweep 90° square Soviet ammeter arc from +44° (0 A, left) clockwise to -44° (600 A, right)
		needle.rotation_degrees.z = lerpf(44.0, -44.0, val)

	# 2. Phase pilot jewels dim when 3-phase knife-switch is isolated
	var energized_mult: float = 0.15 if _knife_isolated else 2.2
	if _mat_jewel_yellow != null:
		_mat_jewel_yellow.emission_energy_multiplier = energized_mult
	if _mat_jewel_green != null:
		_mat_jewel_green.emission_energy_multiplier = energized_mult
	if _mat_jewel_red != null:
		_mat_jewel_red.emission_energy_multiplier = energized_mult * (1.45 if GameState.is_redline() else 1.0)

	# 3. Surgical tight crimson breathing pulse on the caged "ВЫХОД" exit lantern (rich ruby red confined to doorway!)
	if _exit_sign_light != null:
		var pulse: float = 0.92 + 0.08 * sin(_elapsed * 2.8)
		_exit_sign_light.light_energy = 2.6 * pulse

	# 4. Intermittent 6kV electrical relay arc sparks when overloaded, hot, or in QA showcase!
	var overloaded: bool = (
		not _knife_isolated
		and (
			_force_arc_showcase
			or GameState.is_redline()
			or GameState.core_temp >= 480.0
			or _knife_open_frac > 0.06
		)
	)
	if overloaded:
		if _force_arc_showcase:
			_arc_flash_decay = 0.92
			for fi: int in range(_arc_filaments.size()):
				var fil: MeshInstance3D = _arc_filaments[fi]
				fil.visible = true
				fil.rotation_degrees.z = sin(_elapsed * 42.0 + float(fi) * 2.3) * 14.0
		else:
			_arc_burst_timer -= delta
			if _arc_burst_timer <= 0.0:
				_trigger_electrical_arc_burst(false)
				_arc_burst_timer = _rng.randf_range(0.85, 2.60)
	else:
		for fil: MeshInstance3D in _arc_filaments:
			fil.visible = false

	if _arc_flash_decay > 0.0:
		if not _force_arc_showcase:
			_arc_flash_decay = maxf(0.0, _arc_flash_decay - delta * 6.5)
		var hi_flicker: float = 0.62 + 0.38 * absf(sin(_elapsed * 138.0) * cos(_elapsed * 83.0))
		if _arc_flash_light != null:
			_arc_flash_light.light_energy = 0.50 * _arc_flash_decay * hi_flicker
		if _arc_micro_light != null:
			# Synchronized cold-blue electric arc micro-light deep inside the steel cabinet box (restrained so charred fuses stay dark!)
			_arc_micro_light.light_energy = 0.55 * _arc_flash_decay * hi_flicker
		if not _force_arc_showcase:
			var show_fil: bool = _arc_flash_decay > 0.45
			for fil: MeshInstance3D in _arc_filaments:
				fil.visible = show_fil
	else:
		if _arc_flash_light != null:
			_arc_flash_light.light_energy = 0.0
		if _arc_micro_light != null:
			_arc_micro_light.light_energy = 0.0

	if _cabinet_interior_light != null:
		_cabinet_interior_light.light_energy = lerpf(0.0, 0.38, _door_open_frac)


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var ray_screen_pos: Vector2 = mb.position
				if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
					ray_screen_pos = get_viewport().get_visible_rect().size * 0.5
				var hit_body: Object = _raycast_switchgear(ray_screen_pos)
				if hit_body == _knife_collider and is_door_open():
					_begin_knife_drag()
					get_viewport().set_input_as_handled()
				elif hit_body == _door_collider:
					_begin_door_drag()
					get_viewport().set_input_as_handled()
			else:
				if _knife_dragging:
					_end_knife_drag()
					get_viewport().set_input_as_handled()
				elif _door_dragging:
					_end_door_drag()
					get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if _knife_dragging:
			_update_knife_drag(mm.relative)
			get_viewport().set_input_as_handled()
		elif _door_dragging:
			_update_door_drag(mm.relative)
			get_viewport().set_input_as_handled()


func _raycast_switchgear(screen_pos: Vector2) -> Object:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		return null
	var ray_from: Vector3 = cam.project_ray_origin(screen_pos)
	var ray_to: Vector3 = ray_from + cam.project_ray_normal(screen_pos) * 6.5
	# Query Layer 1 (World) + Layer 2 (ReactorControls) so walls & closed steel door occlude clicks!
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(ray_from, ray_to, (1 << 0) | (1 << 1))
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.get("collider")


func _compute_door_open_screen_dir() -> Vector2:
	# Project the 3D chord from closed handle (0°) to open handle (-75°) onto the camera's 2D screen plane!
	# Guarantees natural drag polarity from ANY 360° angle (front, South, North, or standing behind open leaf).
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null or _door_pivot == null:
		return Vector2(-1.0, 0.0)
	var parent_3d: Node3D = _door_pivot.get_parent() as Node3D
	if parent_3d == null:
		return Vector2(-1.0, 0.0)
	var hinge_local: Vector3 = _door_pivot.position
	var handle_r: float = 0.85
	var closed_world: Vector3 = parent_3d.to_global(hinge_local + Vector3(handle_r, 0.0, 0.0))
	var open_rad: float = deg_to_rad(-75.0)
	var open_offset: Vector3 = Vector3(cos(open_rad) * handle_r, 0.0, -sin(open_rad) * handle_r)
	var open_world: Vector3 = parent_3d.to_global(hinge_local + open_offset)
	if cam.is_position_behind(closed_world) or cam.is_position_behind(open_world):
		return Vector2(-1.0, 0.0)
	var screen_chord: Vector2 = cam.unproject_position(open_world) - cam.unproject_position(closed_world)
	if screen_chord.length_squared() < 4.0:
		return Vector2(-1.0, 0.0)
	return screen_chord.normalized()


func _begin_door_drag() -> void:
	if _door_tween != null and _door_tween.is_valid():
		_door_tween.kill()
	_door_dragging = true
	_door_drag_screen_dir = _compute_door_open_screen_dir()
	_play_stream_pool(_cabinet_latch_streams, -2.5, _rng.randf_range(0.95, 1.05))


func _update_door_drag(relative: Vector2) -> void:
	# Incremental relative drag projected along the door's actual on-screen swing chord (works in Visible & Captured!)
	var prev_frac: float = _door_open_frac
	var delta_frac: float = relative.dot(_door_drag_screen_dir) / DOOR_DRAG_PIXELS
	_door_open_frac = clampf(_door_open_frac + delta_frac, 0.0, 1.0)
	var moved: float = absf(_door_open_frac - prev_frac)
	if moved > 0.008 and _door_creak_cooldown <= 0.0:
		var creak_pitch: float = clampf(0.86 + moved * 8.0, 0.86, 1.24)
		_play_stream_pool(_cabinet_creak_streams, -7.5, creak_pitch)
		_door_creak_cooldown = 0.55
	if _door_pivot != null:
		_door_pivot.rotation_degrees.y = lerpf(0.0, DOOR_MAX_OPEN_DEG, _door_open_frac)
	_sync_knife_collider_gate()


func _end_door_drag() -> void:
	_door_dragging = false
	var prev_frac: float = _door_open_frac
	var target_frac: float = 1.0 if _door_open_frac >= 0.38 else 0.0
	var travel: float = absf(target_frac - prev_frac)
	_door_open_frac = target_frac
	var target_deg: float = lerpf(0.0, DOOR_MAX_OPEN_DEG, target_frac)
	_sync_knife_collider_gate()
	if _door_pivot != null:
		_door_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_door_tween.tween_property(_door_pivot, "rotation_degrees:y", target_deg, 0.24)
	if target_frac <= 0.01:
		if _door_tween != null:
			_door_tween.tween_callback(_play_stream_pool.bind(_cabinet_close_streams, -1.5, _rng.randf_range(0.94, 1.06)))
		else:
			_play_stream_pool(_cabinet_close_streams, -1.5, _rng.randf_range(0.94, 1.06))
	elif travel > 0.25:
		_play_stream_pool(_cabinet_latch_streams, -4.5, 0.90)
		_play_stream_pool(_cabinet_creak_streams, -7.5, _rng.randf_range(0.92, 1.04))


func _begin_knife_drag() -> void:
	if _knife_tween != null and _knife_tween.is_valid():
		_knife_tween.kill()
	_knife_dragging = true


func _update_knife_drag(relative: Vector2) -> void:
	# Dragging pointer DOWN throws the 3-phase copper knife-switches downward into ISOLATED/OPEN!
	var delta_frac: float = relative.y / KNIFE_DRAG_PIXELS
	_knife_open_frac = clampf(_knife_open_frac + delta_frac, 0.0, 1.0)
	if _knife_pivot != null:
		_knife_pivot.rotation_degrees.x = lerpf(0.0, KNIFE_MAX_OPEN_DEG, _knife_open_frac)


func _end_knife_drag() -> void:
	_knife_dragging = false
	var target_frac: float = 0.0
	if _knife_isolated:
		target_frac = 0.0 if _knife_open_frac <= 0.30 else 1.0
	else:
		target_frac = 1.0 if _knife_open_frac >= 0.65 else 0.0
	var was_isolated: bool = _knife_isolated
	_knife_open_frac = target_frac
	_knife_isolated = target_frac > 0.5
	var target_deg: float = lerpf(0.0, KNIFE_MAX_OPEN_DEG, target_frac)
	if _knife_pivot != null:
		_knife_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_knife_tween.tween_property(_knife_pivot, "rotation_degrees:x", target_deg, 0.16)
	if not _knife_streams.is_empty():
		var clip: AudioStream = _knife_streams[_rng.randi_range(0, _knife_streams.size() - 1)]
		_play_poly_sfx(clip, -1.0, _rng.randf_range(0.95, 1.06))
	if was_isolated != _knife_isolated:
		_trigger_electrical_arc_burst(false)
	GameState.set_hv_main_breaker_isolated(_knife_isolated)
	set_all_fuses_visual_sync()


func _on_hv_breaker_changed(isolated: bool) -> void:
	set_all_fuses_visual_sync()
	if isolated == _knife_isolated:
		return
	if _knife_tween != null and _knife_tween.is_valid():
		_knife_tween.kill()
	_knife_isolated = isolated
	_knife_open_frac = 1.0 if isolated else 0.0
	var target_deg: float = KNIFE_MAX_OPEN_DEG if isolated else 0.0
	if _knife_pivot != null:
		_knife_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_knife_tween.tween_property(_knife_pivot, "rotation_degrees:x", target_deg, 0.16)
	if not _knife_streams.is_empty():
		_play_stream_pool(_knife_streams, -1.5, _rng.randf_range(0.95, 1.05))
	_trigger_electrical_arc_burst(false)


func _on_fuse_state_changed(circuit_id: String, new_state: Sector84Types.FuseState) -> void:
	_sync_fuse_bay_visual(circuit_id)
	if new_state == Sector84Types.FuseState.BLOWN:
		trigger_live_touch_spark_at_circuit(circuit_id)


func _sync_knife_collider_gate() -> void:
	var door_open: bool = is_door_open()
	if _knife_col_shape != null:
		_knife_col_shape.disabled = not door_open
	for cs: CollisionShape3D in _fuse_socket_shapes:
		if is_instance_valid(cs):
			cs.disabled = not door_open


func _trigger_electrical_arc_burst(silent: bool) -> void:
	if _spark_particles != null:
		_spark_particles.restart()
		_spark_particles.emitting = true
	_arc_flash_decay = 1.0
	if not silent and not _arc_streams.is_empty():
		var clip: AudioStream = _arc_streams[_rng.randi_range(0, _arc_streams.size() - 1)]
		_play_poly_sfx(clip, 0.5, _rng.randf_range(0.92, 1.12))


func _load_sfx_pool(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		if not ResourceLoader.exists(p):
			continue
		var s: AudioStream = load(p) as AudioStream
		if s != null:
			out.append(s)
	return out


func _play_stream_pool(pool: Array[AudioStream], vol_db: float, pitch: float) -> void:
	if pool.is_empty():
		return
	var clip: AudioStream = pool[_rng.randi_range(0, pool.size() - 1)]
	_play_poly_sfx(clip, vol_db, pitch)


func _play_poly_sfx(clip: AudioStream, vol_db: float, pitch: float) -> void:
	if clip == null or _sfx_player == null or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var bus_idx: int = AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL)
	if bus_idx != -1:
		_sfx_player.bus = TurbineHallAudioRig3D.BUS_TURBINE_HALL
	if not _sfx_player.playing:
		_sfx_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _sfx_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(clip, 0.0, vol_db, pitch)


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
	rust_patch: float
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
	mat.set_shader_parameter("soot_strength", 0.62)
	mat.set_shader_parameter("rust_patch_amount", rust_patch)
	mat.set_shader_parameter("uv_scale", 1.15)
	mat.set_shader_parameter("triplanar_sharpness", 8.0)
	mat.set_shader_parameter("diffuse_variation", 0.58)
	mat.set_shader_parameter("chip_amount", chip)
	mat.set_shader_parameter("oil_strength", 0.78)
	mat.set_shader_parameter("oil_height_min", 0.0)
	mat.set_shader_parameter("oil_height_max", 2.8)
	mat.set_shader_parameter("normal_strength", 2.0)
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
	kick_y_max: float = 0.65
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
	mat.set_shader_parameter("soot_period_m", 4.0)
	mat.set_shader_parameter("albedo_tex", diff_tex)
	mat.set_shader_parameter("normal_tex", nor_tex)
	mat.set_shader_parameter("arm_tex", arm_tex)
	return mat


func _init_materials() -> void:
	var enamel_shader: Shader = load(PATH_ENAMEL_SHADER) as Shader
	var weathered_shader: Shader = load(PATH_WEATHERED_METAL_SHADER) as Shader
	var base_dark: StandardMaterial3D = load(PATH_DARK_STEEL_MAT) as StandardMaterial3D
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D
	var green_nor: Texture2D = load(PATH_GREEN_NOR_GL) as Texture2D
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR_GL) as Texture2D
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D

	# Heavily chipped & oil-stained Soviet panel-green 6kV breaker cabinet + maintenance door
	_mat_chipped_green = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#2f4739", 0.42, 0.28, 0.78, 0.66)
	_mat_soviet_olive = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#24352c", 0.46, 0.25, 0.72, 0.64)

	# Pitted, rust-crusted & grease-caked cast iron & structural dark steel (wear_mode = 3)
	_mat_dark_steel = _make_weathered_metal_mat(weathered_shader, 3, "#23282d", "#4d2212", 1.1, 1.65, 0.52, 0.80, 0.82, rusty_diff, rusty_nor, rusty_arm, 0.65)
	_mat_cast_iron = _make_weathered_metal_mat(weathered_shader, 3, "#2e3338", "#5a2815", 1.25, 1.85, 0.56, 0.76, 0.86, rusty_diff, rusty_nor, rusty_arm, 0.65)

	_mat_bakelite = StandardMaterial3D.new()
	_mat_bakelite.albedo_color = Sector84Types.COLOR_BAKELITE_BLACK
	_mat_bakelite.roughness = 0.28
	_mat_bakelite.metallic = 0.06

	_mat_bakelite_red = StandardMaterial3D.new()
	_mat_bakelite_red.albedo_color = Color("#5e130e")
	_mat_bakelite_red.roughness = 0.30
	_mat_bakelite_red.metallic = 0.08

	_mat_copper = base_dark.duplicate() as StandardMaterial3D
	_mat_copper.uv1_triplanar = true
	_mat_copper.uv1_world_triplanar = true
	_mat_copper.uv1_scale = Vector3(1.8, 1.8, 1.8)
	_mat_copper.albedo_texture = null
	_mat_copper.albedo_color = Color("#a6522a")
	_mat_copper.metallic = 0.88
	_mat_copper.roughness = 0.36

	_mat_brass = base_dark.duplicate() as StandardMaterial3D
	_mat_brass.uv1_triplanar = true
	_mat_brass.uv1_world_triplanar = true
	_mat_brass.uv1_scale = Vector3(1.6, 1.6, 1.6)
	_mat_brass.albedo_texture = null
	_mat_brass.albedo_color = Color("#88662a")
	_mat_brass.metallic = 0.80
	_mat_brass.roughness = 0.48
	_mat_brass.roughness_texture = rusty_arm
	_mat_brass.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	_mat_brass.normal_enabled = true
	_mat_brass.normal_texture = rusty_nor
	_mat_brass.normal_scale = 0.95

	# Glazed white porcelain HV fuse barrels + charred blown porcelain
	_mat_porcelain = StandardMaterial3D.new()
	_mat_porcelain.albedo_color = Color("#ede9de")
	_mat_porcelain.roughness = 0.16
	_mat_porcelain.metallic = 0.04
	_mat_porcelain.clearcoat_enabled = true
	_mat_porcelain.clearcoat = 0.85
	_mat_porcelain.clearcoat_roughness = 0.12

	_mat_porcelain_blown = StandardMaterial3D.new()
	_mat_porcelain_blown.albedo_color = Color("#1c1916")
	_mat_porcelain_blown.roughness = 0.92
	_mat_porcelain_blown.metallic = 0.08
	_owned_fuse_mats.append(_mat_porcelain_blown)

	_mat_ceramic = StandardMaterial3D.new()
	_mat_ceramic.albedo_color = Color("#5e2c1b")
	_mat_ceramic.roughness = 0.20
	_mat_ceramic.metallic = 0.06
	_mat_ceramic.clearcoat_enabled = true
	_mat_ceramic.clearcoat = 0.72

	_mat_cloth_cable = StandardMaterial3D.new()
	_mat_cloth_cable.albedo_color = Color("#1d1b19")
	_mat_cloth_cable.roughness = 0.90
	_mat_cloth_cable.metallic = 0.04

	_mat_cloth_cable_ochre = StandardMaterial3D.new()
	_mat_cloth_cable_ochre.albedo_color = Color("#4d3a24")
	_mat_cloth_cable_ochre.roughness = 0.88
	_mat_cloth_cable_ochre.metallic = 0.04

	_mat_hazard_yellow = _make_weathered_metal_mat(weathered_shader, 0, "#9e6e14", "#3c1e15", 1.2, 1.25, 0.56, 0.16, 0.80, green_diff, green_nor, green_arm, 0.65)
	_mat_alarm_red = _make_enamel_shader_mat(enamel_shader, green_diff, green_nor, green_arm, rusty_diff, "#6b1d17", 0.44, 0.24, 0.72, 0.58)

	_mat_placard_white = StandardMaterial3D.new()
	_mat_placard_white.albedo_color = Color("#9a917a")
	_mat_placard_white.roughness = 0.90
	_mat_placard_white.metallic = 0.02
	_mat_placard_white.specular_mode = BaseMaterial3D.SPECULAR_DISABLED

	_mat_gauge_glass = StandardMaterial3D.new()
	_mat_gauge_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_gauge_glass.albedo_color = Color(0.80, 0.88, 0.86, 0.06)
	_mat_gauge_glass.roughness = 0.28
	_mat_gauge_glass.metallic = 0.0
	_mat_gauge_glass.specular_mode = BaseMaterial3D.SPECULAR_DISABLED

	# Glowing crimson ruby-red ВЫХОД exit lens (deep saturated ruby so crisp white Cyrillic reads cleanly!)
	_mat_exit_lens_red = StandardMaterial3D.new()
	_mat_exit_lens_red.albedo_color = Color("#580505")
	_mat_exit_lens_red.roughness = 0.42
	_mat_exit_lens_red.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_mat_exit_lens_red.emission_enabled = true
	_mat_exit_lens_red.emission = Color("#a80808")
	_mat_exit_lens_red.emission_energy_multiplier = 0.78

	_mat_jewel_yellow = _make_jewel_mat(Sector84Types.COLOR_HAZARD_YELLOW, 2.2)
	_mat_jewel_green = _make_jewel_mat(Sector84Types.COLOR_CRT_PHOSPHOR, 2.2)
	_mat_jewel_red = _make_jewel_mat(Sector84Types.COLOR_ALARM_RED, 2.4)

	_mat_chrome = StandardMaterial3D.new()
	_mat_chrome.albedo_color = Color("#cfd6dc")
	_mat_chrome.metallic = 0.96
	_mat_chrome.roughness = 0.16


func _make_jewel_mat(col: Color, energy: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.16
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	return m


func _instance_switchgear_glb() -> void:
	var packed: PackedScene = load(PATH_SWITCHGEAR_GLB) as PackedScene
	if packed == null:
		push_error("[HVSwitchgear6kV3D] Failed to load %s" % PATH_SWITCHGEAR_GLB)
		return
	var inst: Node3D = packed.instantiate() as Node3D
	inst.name = "HVSwitchgearGLB"
	add_child(inst)
	_apply_pbr_overrides_and_find_pivots(inst)


func _apply_pbr_overrides_and_find_pivots(node: Node) -> void:
	if node.name == "DoorHingePivot" and node is Node3D:
		_door_pivot = node as Node3D
	elif node.name == "KnifeSwitchPivot" and node is Node3D:
		_knife_pivot = node as Node3D

	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.name.to_lower().contains("porcelain"):
			mi.visible = false
		if mi.mesh is ArrayMesh and mi.name.begins_with("HV_Static_"):
			_strip_legacy_fuse_region_from_mesh(mi)
		if mi.name.begins_with("Ammeter_Glass_"):
			mi.position.z += 0.014
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				if sm != null:
					var ov: Material = _resolve_pbr_slot(sm.resource_name.to_lower())
					if ov != null:
						mi.set_surface_override_material(si, ov)
	for child: Node in node.get_children():
		_apply_pbr_overrides_and_find_pivots(child)


func _get_transform_relative_to_self(node: Node3D) -> Transform3D:
	var xf: Transform3D = Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != self:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


func _strip_legacy_fuse_region_from_mesh(mi: MeshInstance3D) -> void:
	## Strips legacy 2-fuse cartridges, clips, standoffs & RT-40 relay from batched HV_Static_* GLB meshes
	## using self-relative world coordinates (handles Blender joined mesh origins cleanly!).
	var src_mesh: ArrayMesh = mi.mesh as ArrayMesh
	if src_mesh == null:
		return
	var to_self: Transform3D = _get_transform_relative_to_self(mi)
	var new_mesh: ArrayMesh = ArrayMesh.new()
	var removed_any: bool = false
	for si: int in range(src_mesh.get_surface_count()):
		var arrays: Array = src_mesh.surface_get_arrays(si)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] as PackedInt32Array
		if verts.is_empty() or indices.is_empty():
			continue
		var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var tans: PackedFloat32Array = arrays[Mesh.ARRAY_TANGENT] if arrays[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var has_nrm: bool = norms.size() == verts.size()
		var has_tan: bool = tans.size() == verts.size() * 4
		var has_uv: bool = uvs.size() == verts.size()

		var st: SurfaceTool = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var kept: int = 0
		for ti: int in range(0, indices.size(), 3):
			var i0: int = indices[ti]
			var i1: int = indices[ti + 1]
			var i2: int = indices[ti + 2]
			var c_self: Vector3 = to_self * ((verts[i0] + verts[i1] + verts[i2]) / 3.0)
			if absf(c_self.x) < 0.258 and c_self.y > 1.075 and c_self.y < 1.44 and c_self.z > 0.075:
				removed_any = true
				continue
			for vi: int in [i0, i1, i2]:
				if has_nrm:
					st.set_normal(norms[vi])
				if has_tan:
					st.set_tangent(Plane(tans[vi * 4], tans[vi * 4 + 1], tans[vi * 4 + 2], tans[vi * 4 + 3]))
				if has_uv:
					st.set_uv(uvs[vi])
				st.add_vertex(verts[vi])
			kept += 1
		if kept > 0:
			var smat: Material = src_mesh.surface_get_material(si)
			st.commit(new_mesh)
			if smat != null:
				new_mesh.surface_set_material(new_mesh.get_surface_count() - 1, smat)
	if removed_any:
		mi.mesh = new_mesh


func _resolve_pbr_slot(mat_name: String) -> Material:
	if mat_name.contains("chipped_green"):
		return _mat_chipped_green
	if mat_name.contains("soviet_olive"):
		return _mat_soviet_olive
	if mat_name.contains("dark_steel"):
		return _mat_dark_steel
	if mat_name.contains("cast_iron"):
		return _mat_cast_iron
	if mat_name.contains("bakelite_red"):
		return _mat_bakelite_red
	if mat_name.contains("bakelite"):
		return _mat_bakelite
	if mat_name.contains("copper"):
		return _mat_copper
	if mat_name.contains("brass"):
		return _mat_brass
	if mat_name.contains("porcelain"):
		return _mat_porcelain
	if mat_name.contains("ceramic"):
		return _mat_ceramic
	if mat_name.contains("cloth_cable_ochre"):
		return _mat_cloth_cable_ochre
	if mat_name.contains("cloth_cable"):
		return _mat_cloth_cable
	if mat_name.contains("hazard_yellow"):
		return _mat_hazard_yellow
	if mat_name.contains("alarm_red"):
		return _mat_alarm_red
	if mat_name.contains("placard_white"):
		return _mat_placard_white
	if mat_name.contains("gauge_glass"):
		return _mat_gauge_glass
	if mat_name.contains("exit_lens_red"):
		return _mat_exit_lens_red
	if mat_name.contains("jewel_yellow"):
		return _mat_jewel_yellow
	if mat_name.contains("jewel_green"):
		return _mat_jewel_green
	if mat_name.contains("jewel_red"):
		return _mat_jewel_red
	if mat_name.contains("chrome"):
		return _mat_chrome
	return _mat_dark_steel


func _build_multimesh_rivets_and_bolts() -> void:
	var rot_z90: Basis = Basis(Vector3.RIGHT, PI * 0.5)

	# 1. Static cabinet & maintenance doorway hex bolts (32 batched bolts in one MultiMesh)
	var static_xf: Array[Transform3D] = []
	for ax: float in [-0.42, 0.42]:
		for ay: float in [1.02, 1.32, 1.62, 1.92, 2.20]:
			static_xf.append(Transform3D(rot_z90, Vector3(ax, ay, 0.086)))
	# Maintenance doorway perimeter bolts at X = -3.00
	for mx: float in [-3.57, -2.43]:
		for my: float in [0.22, 0.72, 1.22, 1.72, 2.16]:
			static_xf.append(Transform3D(rot_z90, Vector3(mx, my, 0.142)))
	# Exit sign mounting bolts
	for ex: float in [-3.28, -2.72]:
		for ey: float in [2.37, 2.55]:
			static_xf.append(Transform3D(rot_z90, Vector3(ex, ey, 0.026)))

	_spawn_hex_multimesh(self, "SwitchgearStaticBoltsMM", static_xf, 0.0085, 0.014, _mat_brass)

	# 2. Door-attached placard & hazard triangle rivets (mounted under DoorHingePivot so they swing with the door!)
	if _door_pivot != null:
		var door_xf: Array[Transform3D] = []
		var cx: float = 0.52
		# 4 corner rivets on "ВЫСОКОЕ НАПРЯЖЕНИЕ" placard
		for rx: float in [cx - 0.28, cx + 0.28]:
			for ry: float in [-0.215, -0.065]:
				door_xf.append(Transform3D(rot_z90, Vector3(rx, ry, 0.049)))
		# 3 corner rivets on yellow hazard triangle
		door_xf.append(Transform3D(rot_z90, Vector3(cx, 0.355, 0.049)))
		door_xf.append(Transform3D(rot_z90, Vector3(cx - 0.125, 0.135, 0.049)))
		door_xf.append(Transform3D(rot_z90, Vector3(cx + 0.125, 0.135, 0.049)))
		# 4 corner rivets on top cabinet ID nameplate
		for rx: float in [cx - 0.30, cx + 0.30]:
			for ry: float in [0.49, 0.55]:
				door_xf.append(Transform3D(rot_z90, Vector3(rx, ry, 0.046)))
		_spawn_hex_multimesh(_door_pivot, "DoorPlacardRivetsMM", door_xf, 0.0065, 0.010, _mat_chrome)


func _spawn_hex_multimesh(
	parent: Node3D,
	mm_name: String,
	transforms: Array[Transform3D],
	radius: float,
	height: float,
	mat: Material
) -> void:
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.name = mm_name
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 6
	mm.mesh = cm
	mm.instance_count = transforms.size()
	for i: int in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])
	mmi.multimesh = mm
	mmi.material_override = mat
	parent.add_child(mmi)
	_bolt_count += transforms.size()


func _build_flush_plaques_and_markings() -> void:
	var kremlin: Font = _get_kremlin_font()
	var cyrillic: Font = _get_cyrillic_font()

	# 1. Door exterior flush Kremlin + Cyrillic placards (parented to DoorHingePivot so they swing with the door!)
	if _door_pivot != null:
		var cx: float = 0.52
		# Top metal header plate (two crisp non-overlapping rows, 0.003m proud of Door_TopNameplate front Z=0.044)
		_add_flush_label(_door_pivot, "DoorTitleKremlin", "HIGH VOLTAGE 6KV", kremlin, 34, 0.00095, Sector84Types.COLOR_HAZARD_YELLOW, Vector3(cx, 0.542, 0.047), Vector3.ZERO)
		_add_flush_label(_door_pivot, "DoorTitleCyrillic", "ШКАФ ВЫСОКОГО НАПРЯЖЕНИЯ", cyrillic, 28, 0.00086, Sector84Types.COLOR_TRACTOR_PAPER, Vector3(cx, 0.496, 0.047), Vector3.ZERO)

		# White/Black Enamel Placard ("ВЫСОКОЕ НАПРЯЖЕНИЕ", cleanly below Door_PlacardRedBand with crisp margin!)
		_add_flush_label(_door_pivot, "PlacardLine1", "ВЫСОКОЕ", cyrillic, 54, 0.00105, Sector84Types.COLOR_BAKELITE_BLACK, Vector3(cx, -0.114, 0.0525), Vector3.ZERO)
		_add_flush_label(_door_pivot, "PlacardLine2", "НАПРЯЖЕНИЕ", cyrillic, 48, 0.00102, Color("#b81e19"), Vector3(cx, -0.163, 0.0525), Vector3.ZERO)
		_add_flush_label(_door_pivot, "PlacardLine3", "6000 В  •  ОПАСНО ДЛЯ ЖИЗНИ", cyrillic, 24, 0.00088, Sector84Types.COLOR_BAKELITE_BLACK, Vector3(cx, -0.205, 0.0525), Vector3.ZERO)

		# Interior door stamped warning plate (matte weathered yellow so adjacent 6kV arc never washes out text!)
		var mat_inner_warn: StandardMaterial3D = StandardMaterial3D.new()
		mat_inner_warn.albedo_color = Color("#8a661a")
		mat_inner_warn.roughness = 0.92
		mat_inner_warn.metallic = 0.04
		mat_inner_warn.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		var inner_plate: MeshInstance3D = MeshInstance3D.new()
		inner_plate.name = "DoorInnerWarningPlate"
		var ip_bm: BoxMesh = BoxMesh.new()
		ip_bm.size = Vector3(0.66, 0.22, 0.008)
		inner_plate.mesh = ip_bm
		inner_plate.material_override = mat_inner_warn
		inner_plate.position = Vector3(cx, 0.22, -0.004)
		_door_pivot.add_child(inner_plate)
		_add_flush_label(_door_pivot, "InnerWarnTop", "HIGH VOLTAGE 6KV", kremlin, 34, 0.00095, Sector84Types.COLOR_BAKELITE_BLACK, Vector3(cx, 0.278, -0.011), Vector3(0.0, 180.0, 0.0))
		_add_flush_label(_door_pivot, "InnerWarnMid", "ВЫСОКОЕ НАПРЯЖЕНИЕ", cyrillic, 36, 0.00095, Color("#961410"), Vector3(cx, 0.215, -0.011), Vector3(0.0, 180.0, 0.0))
		_add_flush_label(_door_pivot, "InnerWarnSub", "ОТКЛЮЧИ РУБИЛЬНИК ПЕРЕД РАБОТОЙ", cyrillic, 22, 0.00084, Sector84Types.COLOR_BAKELITE_BLACK, Vector3(cx, 0.158, -0.011), Vector3(0.0, 180.0, 0.0))
		_add_flush_label(_door_pivot, "InnerSchematicText", "СХЕМА ЯКНО-6кВ\nПТН-1 • ПТН-2 • К-500\nТГ-СН • РЗМ-488", cyrillic, 25, 0.00080, Sector84Types.COLOR_BAKELITE_BLACK, Vector3(cx, -0.22, -0.021), Vector3(0.0, 180.0, 0.0))

	# Top cabinet header fascia plaque above interior (dark enameled steel + crisp amber Cyrillic, zero glare!)
	var top_fascia: MeshInstance3D = MeshInstance3D.new()
	top_fascia.name = "CabinetTopFasciaPlate"
	var tf_bm: BoxMesh = BoxMesh.new()
	tf_bm.size = Vector3(0.96, 0.092, 0.014)
	top_fascia.mesh = tf_bm
	top_fascia.material_override = _mat_dark_steel
	top_fascia.position = Vector3(0.0, 2.355, 0.455)
	add_child(top_fascia)
	_add_flush_label(self, "FasciaTitle", "ВЫСОКОЕ НАПРЯЖЕНИЕ  •  6 кВ", cyrillic, 46, 0.00105, Sector84Types.COLOR_HAZARD_YELLOW, Vector3(0.0, 2.355, 0.466), Vector3.ZERO)

	# 2. Main Breaker Plaque above 3-phase knife-switch jaws (unobstructed in both UP & DOWN poses!)
	_add_flush_label(self, "MainBreakerLabel", "ГЛАВНЫЙ РУБИЛЬНИК  6 кВ", cyrillic, 24, 0.00072, Sector84Types.COLOR_TRACTOR_PAPER, Vector3(0.0, 1.965, 0.132), Vector3.ZERO)

	# 3. Interior Phase Busbar Stamped Labels (L1 / L2 / L3) flush on phenolic panel above jaws
	for pi: int in range(3):
		var px: float = -0.26 + float(pi) * 0.26
		var phase_lbl: String = ["Ф-А  L1", "Ф-В  L2", "Ф-С  L3"][pi]
		_add_flush_label(self, "PhaseBusLabel_%d" % pi, phase_lbl, cyrillic, 26, 0.00078, Sector84Types.COLOR_HAZARD_YELLOW, Vector3(px, 1.90, 0.084), Vector3.ZERO)

	# 4. Side Maintenance Door Plate & Glowing Red Caged "ВЫХОД" Exit Lantern Text (at X = -3.00)
	_add_flush_label(self, "MaintDoorPlateText", "СЛУЖЕБНЫЙ ВЫХОД", cyrillic, 34, 0.00110, Sector84Types.COLOR_BAKELITE_BLACK, Vector3(-3.00, 1.66, 0.090), Vector3.ZERO)

	var exit_lbl: Label3D = Label3D.new()
	exit_lbl.name = "ExitSignLabel_VYKHOD"
	exit_lbl.text = "ВЫХОД"
	exit_lbl.font = cyrillic
	exit_lbl.font_size = 90
	exit_lbl.pixel_size = 0.00126
	exit_lbl.modulate = Color("#fff8ec")
	exit_lbl.outline_size = 10
	exit_lbl.outline_modulate = Color("#280202")
	exit_lbl.shaded = false
	exit_lbl.position = Vector3(-3.00, 2.46, 0.151)
	add_child(exit_lbl)


func _add_flush_label(
	parent: Node3D,
	lname: String,
	text_str: String,
	font_res: Font,
	fsize: int,
	px_size: float,
	col: Color,
	pos: Vector3,
	rot_deg: Vector3
) -> Label3D:
	var lbl: Label3D = Label3D.new()
	lbl.name = lname
	lbl.text = text_str
	lbl.font = font_res
	lbl.font_size = fsize
	lbl.pixel_size = px_size
	lbl.modulate = col
	lbl.outline_size = 0
	lbl.shaded = true
	lbl.position = pos
	lbl.rotation_degrees = rot_deg
	parent.add_child(lbl)
	return lbl


func _build_square_analog_ammeters() -> void:
	var dial_tex: ImageTexture = _get_or_create_ammeter_dial_texture()
	var dial_mat: StandardMaterial3D = StandardMaterial3D.new()
	dial_mat.albedo_texture = dial_tex
	dial_mat.albedo_color = Color("#cfc8b2")
	dial_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	dial_mat.roughness = 0.84
	dial_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	dial_mat.emission_enabled = false

	var needle_mat: StandardMaterial3D = StandardMaterial3D.new()
	needle_mat.albedo_color = Color("#181818")
	needle_mat.roughness = 0.35

	for idx: int in range(2):
		var ax: float = -0.25 if idx == 0 else 0.25
		var dial_mi: MeshInstance3D = MeshInstance3D.new()
		dial_mi.name = "AmmeterDialQuad_%d" % idx
		var qm: QuadMesh = QuadMesh.new()
		qm.size = Vector2(0.162, 0.162)
		dial_mi.mesh = qm
		dial_mi.material_override = dial_mat
		dial_mi.position = Vector3(ax, 2.04, 0.135)
		add_child(dial_mi)

		# Needle pivot anchored near lower center of square Soviet panel ammeter
		var pivot: Node3D = Node3D.new()
		pivot.name = "AmmeterNeedlePivot_%d" % idx
		pivot.position = Vector3(ax, 1.988, 0.139)
		add_child(pivot)

		var n_mi: MeshInstance3D = MeshInstance3D.new()
		n_mi.name = "NeedleArm"
		var n_bm: BoxMesh = BoxMesh.new()
		n_bm.size = Vector3(0.0045, 0.105, 0.0025)
		n_mi.mesh = n_bm
		n_mi.material_override = needle_mat
		n_mi.position = Vector3(0.0, 0.048, 0.0)
		pivot.add_child(n_mi)

		var cap_mi: MeshInstance3D = MeshInstance3D.new()
		cap_mi.name = "NeedleCap"
		var c_cm: CylinderMesh = CylinderMesh.new()
		c_cm.top_radius = 0.009
		c_cm.bottom_radius = 0.009
		c_cm.height = 0.006
		cap_mi.mesh = c_cm
		cap_mi.material_override = _mat_bakelite
		cap_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		pivot.add_child(cap_mi)

		_ammeter_needles.append(pivot)


static func _get_or_create_ammeter_dial_texture() -> ImageTexture:
	if _cached_ammeter_dial_tex != null:
		return _cached_ammeter_dial_tex

	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var bg: Color = Sector84Types.COLOR_TRACTOR_PAPER
	var ink: Color = Color("#181a18")
	var red: Color = Color("#c8221d")
	img.fill(bg)

	# Dark square instrument border
	for i: int in range(sz):
		for b: int in range(3):
			img.set_pixel(i, b, ink)
			img.set_pixel(i, sz - 1 - b, ink)
			img.set_pixel(b, i, ink)
			img.set_pixel(sz - 1 - b, i, ink)

	# Draw upper 90° Soviet ammeter arc centered at (64, 102), radius 66
	var cx: float = 64.0
	var cy: float = 104.0
	for deg_step: int in range(-45, 46):
		var a: float = deg_to_rad(float(deg_step))
		var is_red: bool = deg_step >= 20
		var col: Color = red if is_red else ink
		for r_off: int in range(0, 3):
			var r: float = 64.0 + float(r_off)
			var px: int = int(round(cx + sin(a) * r))
			var py: int = int(round(cy - cos(a) * r))
			if px >= 0 and px < sz and py >= 0 and py < sz:
				img.set_pixel(px, py, col)

	# Major & minor tick marks along the scale (0..600 A)
	for ti: int in range(13):
		var frac: float = float(ti) / 12.0
		var a: float = deg_to_rad(lerpf(-45.0, 45.0, frac))
		var major: bool = (ti % 2 == 0)
		var r_in: float = 52.0 if major else 58.0
		var r_out: float = 69.0
		var tcol: Color = red if ti >= 9 else ink
		var steps: int = 20
		for s: int in range(steps):
			var r: float = lerpf(r_in, r_out, float(s) / float(steps - 1))
			var px: int = int(round(cx + sin(a) * r))
			var py: int = int(round(cy - cos(a) * r))
			for ox: int in range(-1 if major else 0, 2 if major else 1):
				if px + ox >= 0 and px + ox < sz and py >= 0 and py < sz:
					img.set_pixel(px + ox, py, tcol)

	# Crisp pixel "A" + "6kV" insignia block in lower dial area
	var glyph_rows: Array[String] = [
		"   ##   ",
		"  #  #  ",
		" #    # ",
		" ###### ",
		" #    # ",
		" #    # ",
	]
	for ry: int in range(glyph_rows.size()):
		var row: String = glyph_rows[ry]
		for rx: int in range(row.length()):
			if row[rx] == "#":
				for sy: int in range(2):
					for sx: int in range(2):
						img.set_pixel(56 + rx * 2 + sx, 72 + ry * 2 + sy, ink)

	_cached_ammeter_dial_tex = ImageTexture.create_from_image(img)
	return _cached_ammeter_dial_tex


func _build_arc_sparks_and_lights() -> void:
	# 1. Intermittent High-Voltage Electrical Relay Arc Sparks GPUParticles3D bursting from 3-phase jaws!
	_spark_particles = GPUParticles3D.new()
	_spark_particles.name = "HVRelayArcSparks"
	_spark_particles.position = Vector3(0.0, 1.79, 0.255)
	_spark_particles.amount = 48
	_spark_particles.lifetime = 0.44
	_spark_particles.one_shot = true
	_spark_particles.explosiveness = 0.68
	_spark_particles.emitting = false
	_spark_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.27, 0.04, 0.025)
	pm.direction = Vector3(0.0, 0.12, 1.0)
	pm.spread = 40.0
	pm.initial_velocity_min = 0.85
	pm.initial_velocity_max = 2.25
	pm.damping_min = 0.8
	pm.damping_max = 1.6
	pm.gravity = Vector3(0.0, -8.5, 0.0)
	pm.particle_flag_align_y = true
	pm.scale_min = 0.70
	pm.scale_max = 1.25
	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.20, 0.62, 1.0])
	grad.colors = PackedColorArray([
		Color(0.84, 0.96, 1.0, 1.0),
		Color(1.0, 0.86, 0.36, 1.0),
		Color(1.0, 0.44, 0.06, 0.90),
		Color(0.5, 0.12, 0.02, 0.0),
	])
	var gtex: GradientTexture1D = GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	_spark_particles.process_material = pm

	var spark_mesh: BoxMesh = BoxMesh.new()
	spark_mesh.size = Vector3(0.0028, 0.036, 0.0028)
	var spark_mat: StandardMaterial3D = StandardMaterial3D.new()
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_mat.vertex_color_use_as_albedo = true
	spark_mat.albedo_color = Color(1.0, 0.92, 0.72, 1.0)
	spark_mat.emission_enabled = true
	spark_mat.emission = Color("#ffb848")
	spark_mat.emission_energy_multiplier = 3.2
	spark_mesh.material = spark_mat
	_spark_particles.draw_pass_1 = spark_mesh
	add_child(_spark_particles)

	# 1B. Dedicated Fuse-Bay Live-Touch Spark Burst GPUParticles3D (repositions onto touched fuse bay!)
	_fuse_spark_particles = GPUParticles3D.new()
	_fuse_spark_particles.name = "HVFuseTouchSparks"
	_fuse_spark_particles.position = Vector3(0.0, 1.24, 0.235)
	_fuse_spark_particles.amount = 38
	_fuse_spark_particles.lifetime = 0.42
	_fuse_spark_particles.one_shot = true
	_fuse_spark_particles.explosiveness = 0.85
	_fuse_spark_particles.emitting = false
	_fuse_spark_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fuse_spark_particles.process_material = pm
	_fuse_spark_particles.draw_pass_1 = spark_mesh
	add_child(_fuse_spark_particles)

	# 1C. Crisp Electric Blue-White Jagged Zigzag Arc Filaments flashing across live 3-phase copper jaws!
	var arc_mat: StandardMaterial3D = StandardMaterial3D.new()
	arc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	arc_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	arc_mat.albedo_color = Color("#dcf6ff")
	arc_mat.emission_enabled = true
	arc_mat.emission = Color("#66d4ff")
	arc_mat.emission_energy_multiplier = 3.8
	var arc_specs: Array[Array] = [
		[Vector3(-0.26, 1.79, 0.252), 0.12, 101],
		[Vector3(0.00, 1.79, 0.258), 0.14, 202],
		[Vector3(0.26, 1.79, 0.252), 0.12, 303],
	]
	for ai: int in range(arc_specs.size()):
		var fm: MeshInstance3D = MeshInstance3D.new()
		fm.name = "HVElectricArcFilament_%d" % ai
		fm.mesh = _build_jagged_arc_mesh(float(arc_specs[ai][1]), int(arc_specs[ai][2]))
		fm.material_override = arc_mat
		fm.position = arc_specs[ai][0] as Vector3
		fm.visible = false
		add_child(fm)
		_arc_filaments.append(fm)

	# 2. Electric Blue-White Arc Flash OmniLight3D outside cabinet + tightly focused Interior Arc Micro-Light!
	_arc_flash_light = OmniLight3D.new()
	_arc_flash_light.name = "HVArcFlashLight"
	_arc_flash_light.position = Vector3(0.0, 1.72, 0.52)
	_arc_flash_light.light_color = Color("#58c6ff")
	_arc_flash_light.light_energy = 0.0
	_arc_flash_light.omni_range = 2.2
	_arc_flash_light.omni_attenuation = 2.25
	_arc_flash_light.light_specular = 1.6
	_arc_flash_light.light_volumetric_fog_energy = 0.25
	_arc_flash_light.shadow_enabled = false
	add_child(_arc_flash_light)

	_arc_micro_light = OmniLight3D.new()
	_arc_micro_light.name = "HVArcInteriorMicroLight"
	_arc_micro_light.position = Vector3(0.0, 1.76, 0.19)
	_arc_micro_light.light_color = Color("#2ab8ff")
	_arc_micro_light.light_energy = 0.0
	_arc_micro_light.omni_range = 0.88
	_arc_micro_light.omni_attenuation = 2.65
	_arc_micro_light.light_specular = 2.6
	_arc_micro_light.light_volumetric_fog_energy = 0.0
	_arc_micro_light.shadow_enabled = false
	add_child(_arc_micro_light)

	# 3. Gentle Maintenance Work-Fill inside open cabinet so copper knife switches, fuses & ammeters read cleanly
	_cabinet_interior_light = OmniLight3D.new()
	_cabinet_interior_light.name = "CabinetOpenInspectFill"
	_cabinet_interior_light.position = Vector3(0.0, 1.56, 0.78)
	_cabinet_interior_light.light_color = Color("#ffdcb0")
	_cabinet_interior_light.light_energy = 0.0
	_cabinet_interior_light.omni_range = 2.2
	_cabinet_interior_light.omni_attenuation = 1.85
	_cabinet_interior_light.light_volumetric_fog_energy = 0.0
	_cabinet_interior_light.shadow_enabled = false
	add_child(_cabinet_interior_light)

	# 4. Tight Surgical Crimson Exit Sign OmniLight3D confined close to the steel maintenance doorway!
	_exit_sign_light = OmniLight3D.new()
	_exit_sign_light.name = "ExitSignCrimsonLight"
	_exit_sign_light.position = Vector3(-3.00, 2.34, 0.42)
	_exit_sign_light.light_color = Sector84Types.COLOR_ALARM_RED
	_exit_sign_light.light_energy = 2.6
	_exit_sign_light.omni_range = 4.6
	_exit_sign_light.omni_attenuation = 2.05
	_exit_sign_light.light_specular = 2.2
	_exit_sign_light.light_volumetric_fog_energy = 1.8
	_exit_sign_light.shadow_enabled = false
	add_child(_exit_sign_light)


func _build_jagged_arc_mesh(span_len: float, seed_val: int) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var arc_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	arc_rng.seed = seed_val
	var segs: int = 8
	var pts: Array[Vector3] = []
	for i: int in range(segs + 1):
		var t: float = float(i) / float(segs)
		var y: float = lerpf(-span_len * 0.5, span_len * 0.5, t)
		var env: float = sin(t * PI)
		var jx: float = arc_rng.randf_range(-0.032, 0.032) * env
		var jz: float = arc_rng.randf_range(0.0, 0.022) * env
		pts.append(Vector3(jx, y, jz))
	var half_w: float = 0.0024
	for i: int in range(segs):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var seg_dir: Vector3 = (b - a).normalized()
		var side_x: Vector3 = seg_dir.cross(Vector3.FORWARD).normalized() * half_w
		if side_x.length_squared() < 0.0000001:
			side_x = Vector3(half_w, 0.0, 0.0)
		var side_z: Vector3 = seg_dir.cross(Vector3.RIGHT).normalized() * half_w
		# Crossed twin ribbons so the jagged bolt reads crisp from any viewing angle
		for side: Vector3 in [side_x, side_z]:
			var v0: Vector3 = a - side
			var v1: Vector3 = a + side
			var v2: Vector3 = b + side
			var v3: Vector3 = b - side
			st.add_vertex(v0)
			st.add_vertex(v1)
			st.add_vertex(v2)
			st.add_vertex(v0)
			st.add_vertex(v2)
			st.add_vertex(v3)
	st.generate_normals()
	return st.commit()


func _build_analytical_jolt_proxies_and_interactables() -> void:
	# 1. World StaticBody3D (Layer 1): HOLLOW 5-wall analytical cabinet carcass so open interior
	#    never occludes raycasts to KnifeSwitchSpakerCollider, while back/sides/top/bottom stay 100% solid!
	var world_body: StaticBody3D = StaticBody3D.new()
	world_body.name = "HVSwitchgearWorldProxies"
	world_body.collision_layer = 1
	world_body.collision_mask = 0
	add_child(world_body)

	_add_box_shape(world_body, "CabinetBackPlateProxy", Vector3(1.06, 1.44, 0.06), Vector3(0.0, 1.61, 0.03))
	_add_box_shape(world_body, "CabinetWallLProxy", Vector3(0.05, 1.44, 0.42), Vector3(-0.505, 1.61, 0.21))
	_add_box_shape(world_body, "CabinetWallRProxy", Vector3(0.05, 1.44, 0.42), Vector3(0.505, 1.61, 0.21))
	_add_box_shape(world_body, "CabinetWallTopProxy", Vector3(1.06, 0.06, 0.44), Vector3(0.0, 2.30, 0.22))
	_add_box_shape(world_body, "CabinetWallBotProxy", Vector3(1.06, 0.06, 0.44), Vector3(0.0, 0.92, 0.22))
	_add_box_shape(world_body, "CabinetLowerConduitProxy", Vector3(0.74, 0.92, 0.22), Vector3(0.0, 0.46, 0.11))
	_add_box_shape(world_body, "MaintDoorFrameProxy", Vector3(1.26, 2.24, 0.16), Vector3(-3.00, 1.12, 0.08))
	_add_box_shape(world_body, "ExitSignCageProxy", Vector3(0.64, 0.26, 0.18), Vector3(-3.00, 2.46, 0.09))

	# 2. Drag-Operable Hinged Steel Door StaticBody3D (Layer 2 = ReactorControls, parented to DoorHingePivot!)
	if _door_pivot != null:
		_door_collider = StaticBody3D.new()
		_door_collider.name = "HingedDoorDragCollider"
		_door_collider.collision_layer = 1 << 1
		_door_collider.collision_mask = 0
		_door_pivot.add_child(_door_collider)
		_add_box_shape(_door_collider, "DoorLeafProxy", Vector3(1.04, 1.38, 0.08), Vector3(0.52, 0.0, 0.03))

	# 3. Drag-Operable 3-Phase Copper Knife-Switch StaticBody3D (Layer 2 = ReactorControls, gated by door open!)
	if _knife_pivot != null:
		_knife_collider = StaticBody3D.new()
		_knife_collider.name = "KnifeSwitchSpakerCollider"
		_knife_collider.collision_layer = 1 << 1
		_knife_collider.collision_mask = 0
		_knife_pivot.add_child(_knife_collider)
		_knife_col_shape = _add_box_shape(_knife_collider, "KnifeSwitchSpakerProxy", Vector3(0.68, 0.34, 0.11), Vector3(0.0, 0.20, 0.045))


func _build_five_circuit_fuse_bank() -> void:
	var bank_root: Node3D = Node3D.new()
	bank_root.name = "FiveCircuitFuseBank"
	add_child(bank_root)

	# Phenolic insulating fuse bank backing plate bridging cleanly across interior
	var panel_mi: MeshInstance3D = MeshInstance3D.new()
	panel_mi.name = "FuseBankPhenolicPanel"
	var pbm: BoxMesh = BoxMesh.new()
	pbm.size = Vector3(0.90, 0.39, 0.024)
	panel_mi.mesh = pbm
	panel_mi.material_override = _mat_bakelite_red
	panel_mi.position = Vector3(0.0, 1.24, 0.132)
	bank_root.add_child(panel_mi)

	var cyrillic: Font = _get_cyrillic_font()
	var specs: Array[Array] = [
		["ptn1", -0.36, false, "ПТН-1"],
		["ptn2", -0.20, false, "ПТН-2"],
		["k500", 0.00, true, "К-500"],
		["tgsn", 0.20, false, "ТГ-СН"],
		["rzm_crane", 0.36, false, "РЗМ-488"],
	]

	for spec: Array in specs:
		var cid: String = str(spec[0])
		var fx: float = float(spec[1])
		var is_big: bool = bool(spec[2])
		var label_txt: String = str(spec[3])

		var bay: Node3D = Node3D.new()
		bay.name = "FuseBay_%s" % cid
		bay.position = Vector3(fx, 1.24, 0.144)
		bank_root.add_child(bay)

		var clip_off_y: float = 0.148 if is_big else 0.112
		var clip_w: float = 0.096 if is_big else 0.062
		var clip_d: float = 0.072 if is_big else 0.056
		var barrel_r: float = 0.044 if is_big else 0.025
		var barrel_h: float = 0.215 if is_big else 0.155
		var cap_h: float = 0.052 if is_big else 0.036
		var fuse_z: float = 0.062 if is_big else 0.052

		# Ceramic standoffs + heavy copper spring clips
		for end_s: float in [-1.0, 1.0]:
			var etag: String = "Bot" if end_s < 0.0 else "Top"
			var st_mi: MeshInstance3D = MeshInstance3D.new()
			st_mi.name = "Standoff_%s" % etag
			var st_cm: CylinderMesh = CylinderMesh.new()
			st_cm.top_radius = 0.022 if is_big else 0.015
			st_cm.bottom_radius = 0.024 if is_big else 0.017
			st_cm.height = 0.042
			st_cm.radial_segments = 12
			st_mi.mesh = st_cm
			st_mi.material_override = _mat_ceramic
			st_mi.position = Vector3(0.0, end_s * clip_off_y, 0.020)
			st_mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			bay.add_child(st_mi)

			var cl_mi: MeshInstance3D = MeshInstance3D.new()
			cl_mi.name = "CopperClip_%s" % etag
			var cl_bm: BoxMesh = BoxMesh.new()
			cl_bm.size = Vector3(clip_w, 0.038 if is_big else 0.030, clip_d)
			cl_mi.mesh = cl_bm
			cl_mi.material_override = _mat_copper
			cl_mi.position = Vector3(0.0, end_s * clip_off_y, fuse_z - 0.008)
			bay.add_child(cl_mi)

		# Cartridge root (animates in/out cleanly, swaps porcelain/blown/hidden)
		var cart: Node3D = Node3D.new()
		cart.name = "CartridgeRoot"
		cart.position = Vector3(0.0, 0.0, fuse_z)
		bay.add_child(cart)

		var barrel_mi: MeshInstance3D = MeshInstance3D.new()
		barrel_mi.name = "PorcelainBarrel"
		var b_cm: CylinderMesh = CylinderMesh.new()
		b_cm.top_radius = barrel_r
		b_cm.bottom_radius = barrel_r
		b_cm.height = barrel_h
		b_cm.radial_segments = 20
		barrel_mi.mesh = b_cm
		barrel_mi.material_override = _mat_porcelain
		cart.add_child(barrel_mi)
		var porcelain_parts: Array[MeshInstance3D] = [barrel_mi]

		if is_big:
			for ry: float in [-0.055, 0.0, 0.055]:
				var rib_mi: MeshInstance3D = MeshInstance3D.new()
				rib_mi.name = "BigRib_%d" % int((ry + 0.1) * 100.0)
				var r_cm: CylinderMesh = CylinderMesh.new()
				r_cm.top_radius = barrel_r + 0.005
				r_cm.bottom_radius = barrel_r + 0.005
				r_cm.height = 0.014
				r_cm.radial_segments = 20
				rib_mi.mesh = r_cm
				rib_mi.material_override = _mat_porcelain
				rib_mi.position = Vector3(0.0, ry, 0.0)
				cart.add_child(rib_mi)
				porcelain_parts.append(rib_mi)
			var band_mi: MeshInstance3D = MeshInstance3D.new()
			band_mi.name = "BigHazardBand"
			var hb_cm: CylinderMesh = CylinderMesh.new()
			hb_cm.top_radius = barrel_r + 0.002
			hb_cm.bottom_radius = barrel_r + 0.002
			hb_cm.height = 0.022
			hb_cm.radial_segments = 20
			band_mi.mesh = hb_cm
			band_mi.material_override = _mat_hazard_yellow
			band_mi.position = Vector3(0.0, -0.088, 0.0)
			cart.add_child(band_mi)

		var red_band: MeshInstance3D = MeshInstance3D.new()
		red_band.name = "RatingBandRed"
		var rb_cm: CylinderMesh = CylinderMesh.new()
		rb_cm.top_radius = barrel_r + 0.0018
		rb_cm.bottom_radius = barrel_r + 0.0018
		rb_cm.height = 0.016 if is_big else 0.012
		rb_cm.radial_segments = 18
		red_band.mesh = rb_cm
		red_band.material_override = _mat_alarm_red
		red_band.position = Vector3(0.0, barrel_h * 0.40, 0.0)
		cart.add_child(red_band)

		for end_s: float in [-1.0, 1.0]:
			var etag: String = "Bot" if end_s < 0.0 else "Top"
			var cap_mi: MeshInstance3D = MeshInstance3D.new()
			cap_mi.name = "BrassCap_%s" % etag
			var cap_cm: CylinderMesh = CylinderMesh.new()
			cap_cm.top_radius = barrel_r + 0.003
			cap_cm.bottom_radius = barrel_r + 0.003
			cap_cm.height = cap_h
			cap_cm.radial_segments = 18
			cap_mi.mesh = cap_cm
			cap_mi.material_override = _mat_brass
			cap_mi.position = Vector3(0.0, end_s * (barrel_h * 0.5 + cap_h * 0.45), 0.0)
			cart.add_child(cap_mi)

		# Pop-out red striker pin (rises when BLOWN!)
		var striker_base_y: float = barrel_h * 0.5 + cap_h * 0.85
		var str_mi: MeshInstance3D = MeshInstance3D.new()
		str_mi.name = "RedStrikerPin"
		var str_cm: CylinderMesh = CylinderMesh.new()
		str_cm.top_radius = 0.011 if is_big else 0.0075
		str_cm.bottom_radius = 0.011 if is_big else 0.0075
		str_cm.height = 0.024
		str_cm.radial_segments = 12
		str_mi.mesh = str_cm
		str_mi.material_override = _mat_alarm_red
		str_mi.position = Vector3(0.0, striker_base_y, 0.0)
		cart.add_child(str_mi)

		var code_txt: String = "К-500\n250 А" if is_big else "ПК-6\n40 А"
		var stamp_z: float = (barrel_r + 0.0065) if is_big else (barrel_r + 0.003)
		_add_flush_label(cart, "CartridgeStamp", code_txt, cyrillic, 24 if is_big else 18, 0.00055, Sector84Types.COLOR_BAKELITE_BLACK, Vector3(0.0, 0.0, stamp_z), Vector3.ZERO)

		# Circuit nameplate & glowing status pilot jewel proud on phenolic panel
		var plate_mi: MeshInstance3D = MeshInstance3D.new()
		plate_mi.name = "BayNameplate"
		var np_bm: BoxMesh = BoxMesh.new()
		np_bm.size = Vector3(0.115 if is_big else 0.095, 0.036, 0.042)
		plate_mi.mesh = np_bm
		plate_mi.material_override = _mat_dark_steel
		plate_mi.position = Vector3(0.0, -0.175, 0.021)
		bay.add_child(plate_mi)
		_add_flush_label(bay, "BayTitle", label_txt, cyrillic, 20, 0.00062, Sector84Types.COLOR_HAZARD_YELLOW if is_big else Sector84Types.COLOR_TRACTOR_PAPER, Vector3(0.0, -0.175, 0.044), Vector3.ZERO)

		var jewel_mat: StandardMaterial3D = _make_jewel_mat(Sector84Types.COLOR_CRT_PHOSPHOR, 2.2)
		_owned_fuse_mats.append(jewel_mat)
		var jewel_mi: MeshInstance3D = MeshInstance3D.new()
		jewel_mi.name = "StatusJewel"
		var j_sm: SphereMesh = SphereMesh.new()
		j_sm.radius = 0.013 if is_big else 0.010
		j_sm.height = j_sm.radius * 2.0
		j_sm.radial_segments = 10
		j_sm.rings = 6
		jewel_mi.mesh = j_sm
		jewel_mi.material_override = jewel_mat
		jewel_mi.position = Vector3(0.0, 0.172, 0.024)
		bay.add_child(jewel_mi)

		# Layer-2 StaticBody3D interact collider
		var sock_body: StaticBody3D = StaticBody3D.new()
		sock_body.name = "FuseSocketBody_%s" % cid
		sock_body.collision_layer = 1 << 1
		sock_body.collision_mask = 0
		sock_body.set_meta("hv_fuse_circuit_id", cid)
		sock_body.set_meta("hv_fuse_is_big", is_big)
		bay.add_child(sock_body)
		var sock_cs: CollisionShape3D = _add_box_shape(
			sock_body,
			"FuseSocketProxy_%s" % cid,
			Vector3(0.145 if is_big else 0.115, 0.34, 0.14),
			Vector3(0.0, 0.0, fuse_z)
		)
		_fuse_socket_shapes.append(sock_cs)

		_fuse_bays[cid] = {
			"bay": bay,
			"cartridge": cart,
			"barrel": barrel_mi,
			"porcelain_parts": porcelain_parts,
			"striker": str_mi,
			"striker_base_y": striker_base_y,
			"jewel_mat": jewel_mat,
			"fuse_x": fx,
			"fuse_z": 0.144 + fuse_z,
			"is_big": is_big,
		}


func _sync_fuse_bay_visual(circuit_id: String) -> void:
	if not _fuse_bays.has(circuit_id):
		return
	var entry: Dictionary = _fuse_bays[circuit_id] as Dictionary
	var cart: Node3D = entry["cartridge"] as Node3D
	var barrel: MeshInstance3D = entry["barrel"] as MeshInstance3D
	var porcelain_parts: Array = entry.get("porcelain_parts", []) as Array
	var striker: MeshInstance3D = entry["striker"] as MeshInstance3D
	var striker_base_y: float = float(entry["striker_base_y"])
	var jewel_mat: StandardMaterial3D = entry["jewel_mat"] as StandardMaterial3D

	var fstate: Sector84Types.FuseState = GameState.get_fuse_state(circuit_id)
	match fstate:
		Sector84Types.FuseState.INTACT:
			cart.visible = true
			barrel.material_override = _mat_porcelain
			for part_v: Variant in porcelain_parts:
				var part_mi: MeshInstance3D = part_v as MeshInstance3D
				if part_mi != null:
					part_mi.material_override = _mat_porcelain
			striker.position.y = striker_base_y
			if _knife_isolated:
				jewel_mat.albedo_color = Color("#b87c14")
				jewel_mat.emission = Color("#b87c14")
				jewel_mat.emission_energy_multiplier = 0.65
			else:
				jewel_mat.albedo_color = Sector84Types.COLOR_CRT_PHOSPHOR
				jewel_mat.emission = Sector84Types.COLOR_CRT_PHOSPHOR
				jewel_mat.emission_energy_multiplier = 2.2
		Sector84Types.FuseState.BLOWN:
			cart.visible = true
			barrel.material_override = _mat_porcelain_blown
			for part_v: Variant in porcelain_parts:
				var part_mi: MeshInstance3D = part_v as MeshInstance3D
				if part_mi != null:
					part_mi.material_override = _mat_porcelain_blown
			striker.position.y = striker_base_y + 0.024
			jewel_mat.albedo_color = Sector84Types.COLOR_ALARM_RED
			jewel_mat.emission = Sector84Types.COLOR_ALARM_RED
			jewel_mat.emission_energy_multiplier = 2.8
		Sector84Types.FuseState.EMPTY:
			cart.visible = false
			jewel_mat.albedo_color = Sector84Types.COLOR_ALARM_RED
			jewel_mat.emission = Sector84Types.COLOR_ALARM_RED
			jewel_mat.emission_energy_multiplier = 2.6


func set_all_fuses_visual_sync() -> void:
	for cid: String in _fuse_bays.keys():
		_sync_fuse_bay_visual(str(cid))


func trigger_live_touch_spark_at_circuit(circuit_id: String) -> void:
	var fx: float = 0.0
	if _fuse_bays.has(circuit_id):
		fx = float((_fuse_bays[circuit_id] as Dictionary).get("fuse_x", 0.0))
	if _fuse_spark_particles != null:
		_fuse_spark_particles.position = Vector3(fx, 1.24, 0.235)
		_fuse_spark_particles.restart()
		_fuse_spark_particles.emitting = true
	if _arc_micro_light != null:
		_arc_micro_light.position = Vector3(fx, 1.40, 0.30)
	_trigger_electrical_arc_burst(false)


func animate_fuse_insert(circuit_id: String) -> void:
	if not _fuse_bays.has(circuit_id):
		return
	var entry: Dictionary = _fuse_bays[circuit_id] as Dictionary
	var cart: Node3D = entry["cartridge"] as Node3D
	var target_z: float = float(entry["fuse_z"]) - 0.144
	if _fuse_insert_tweens.has(circuit_id):
		var old_tw: Tween = _fuse_insert_tweens[circuit_id] as Tween
		if old_tw != null and old_tw.is_valid():
			old_tw.kill()
	cart.visible = true
	cart.position.z = target_z + 0.085
	var tw: Tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(cart, "position:z", target_z, 0.18)
	_fuse_insert_tweens[circuit_id] = tw
	_play_stream_pool(_knife_streams, -2.5, 1.18)


func play_fuse_pull_sfx() -> void:
	_play_stream_pool(_cabinet_latch_streams, -2.5, 1.12)


func play_fuse_reject_sfx() -> void:
	_play_stream_pool(_cabinet_close_streams, -3.5, 0.78)


func _add_box_shape(body: StaticBody3D, sname: String, size: Vector3, pos: Vector3) -> CollisionShape3D:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = sname
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = pos
	body.add_child(cs)
	_proxy_count += 1
	return cs


func _build_spatial_sfx_emitter() -> void:
	if Engine.is_editor_hint():
		return

	_audio_anchor = Marker3D.new()
	_audio_anchor.name = "HVSwitchgearAudioAnchor"
	_audio_anchor.position = Vector3(0.0, 1.68, 0.32)
	add_child(_audio_anchor)

	_arc_streams = _load_sfx_pool(PATH_ARC_SFX)
	_knife_streams = _load_sfx_pool(PATH_KNIFE_SFX)
	_cabinet_latch_streams = _load_sfx_pool(PATH_CABINET_LATCH_SFX)
	_cabinet_creak_streams = _load_sfx_pool(PATH_CABINET_CREAK_SFX)
	_cabinet_close_streams = _load_sfx_pool(PATH_CABINET_CLOSE_SFX)
	_chute_streams = _load_sfx_pool(PATH_CHUTE_SFX)

	_sfx_poly = AudioStreamPolyphonic.new()
	_sfx_poly.polyphony = 8

	TurbineHallAudioRig3D.ensure_hall_reverb_bus()

	_sfx_player = AudioStreamPlayer3D.new()
	_sfx_player.name = "HVSwitchgearPolySFX"
	_sfx_player.stream = _sfx_poly
	_sfx_player.bus = (
		TurbineHallAudioRig3D.BUS_TURBINE_HALL
		if AudioServer.get_bus_index(TurbineHallAudioRig3D.BUS_TURBINE_HALL) != -1
		else &"Master"
	)
	_sfx_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_sfx_player.unit_size = 1.6
	_sfx_player.max_distance = 18.0
	_sfx_player.volume_db = -2.0
	_audio_anchor.add_child(_sfx_player)
	if TurbineHallAudioRig3D.is_audio_playback_supported():
		_sfx_player.play()

	var chute_anchor: Marker3D = Marker3D.new()
	chute_anchor.name = "DisposalChuteAudioAnchor"
	chute_anchor.position = Vector3(CHUTE_POS_X, 1.18, 0.20)
	add_child(chute_anchor)
	_chute_sfx_poly = AudioStreamPolyphonic.new()
	_chute_sfx_poly.polyphony = 4
	_chute_sfx_player = AudioStreamPlayer3D.new()
	_chute_sfx_player.name = "DisposalChutePolySFX"
	_chute_sfx_player.stream = _chute_sfx_poly
	_chute_sfx_player.bus = _sfx_player.bus
	_chute_sfx_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_chute_sfx_player.unit_size = 1.5
	_chute_sfx_player.max_distance = 16.0
	_chute_sfx_player.volume_db = -1.0
	chute_anchor.add_child(_chute_sfx_player)
	if TurbineHallAudioRig3D.is_audio_playback_supported():
		_chute_sfx_player.play()


func _build_fuse_disposal_chute() -> void:
	## Wall-mounted Soviet steel waste fuse chute (СБРОС БРАКА • ПК-6) beside the 6kV switchgear.
	var chute: Node3D = Node3D.new()
	chute.name = "BrokenFuseDisposalChute"
	chute.position = Vector3(CHUTE_POS_X, 0.0, 0.0)
	add_child(chute)

	var make_box: Callable = func(p: Node3D, bname: String, bsize: Vector3, bpos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = bname
		var bm: BoxMesh = BoxMesh.new()
		bm.size = bsize
		mi.mesh = bm
		mi.material_override = mat
		mi.position = bpos
		mi.rotation_degrees = rot_deg
		p.add_child(mi)
		return mi

	var mat_throat_dark: StandardMaterial3D = StandardMaterial3D.new()
	mat_throat_dark.albedo_color = Color("#08090a")
	mat_throat_dark.roughness = 0.96
	mat_throat_dark.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_owned_fuse_mats.append(mat_throat_dark)

	# Heavy floor-grounded chute trunk & bolted steel wall backing flange
	make_box.call(chute, "ChuteTrunkBasePlate", Vector3(0.48, 0.03, 0.28), Vector3(0.0, 0.015, 0.14), _mat_cast_iron)
	make_box.call(chute, "ChuteTrunkShaft", Vector3(0.42, 0.88, 0.22), Vector3(0.0, 0.44, 0.11), _mat_dark_steel)
	make_box.call(chute, "ChuteWallBackingPlate", Vector3(0.60, 0.72, 0.025), Vector3(0.0, 1.20, 0.0125), _mat_cast_iron)

	# Sloped intake hopper collar framing a real recessed dark throat opening
	make_box.call(chute, "HopperSideW", Vector3(0.055, 0.48, 0.28), Vector3(-0.222, 1.18, 0.14), _mat_chipped_green)
	make_box.call(chute, "HopperSideE", Vector3(0.055, 0.48, 0.28), Vector3(0.222, 1.18, 0.14), _mat_chipped_green)
	make_box.call(chute, "HopperTopHood", Vector3(0.50, 0.14, 0.29), Vector3(0.0, 1.38, 0.145), _mat_chipped_green)
	make_box.call(chute, "HopperBottomSill", Vector3(0.50, 0.10, 0.28), Vector3(0.0, 0.98, 0.14), _mat_cast_iron)
	make_box.call(chute, "HopperHazardLip", Vector3(0.46, 0.038, 0.04), Vector3(0.0, 1.03, 0.275), _mat_hazard_yellow)
	make_box.call(chute, "ChuteInteriorThroat", Vector3(0.38, 0.30, 0.18), Vector3(0.0, 1.17, 0.11), mat_throat_dark)

	# Grounded nameplate placard mounted flush onto wall backing above hopper
	make_box.call(chute, "ChuteSignPlate", Vector3(0.54, 0.14, 0.022), Vector3(0.0, 1.49, 0.024), _mat_bakelite)
	var cyrillic: Font = _get_cyrillic_font()
	_add_flush_label(chute, "ChuteSignTitle", "СБРОС БРАКА  •  ПК-6", cyrillic, 24, 0.00072, Sector84Types.COLOR_HAZARD_YELLOW, Vector3(0.0, 1.515, 0.038), Vector3.ZERO)
	_add_flush_label(chute, "ChuteSignSub", "ОТРАБОТАННЫЕ ПРЕДОХРАНИТЕЛИ [E]", cyrillic, 16, 0.00056, Sector84Types.COLOR_TRACTOR_PAPER, Vector3(0.0, 1.462, 0.038), Vector3.ZERO)

	# Top-hinged swinging steel chute flap
	_chute_flap_pivot = Node3D.new()
	_chute_flap_pivot.name = "ChuteFlapPivot"
	_chute_flap_pivot.position = Vector3(0.0, 1.315, 0.275)
	chute.add_child(_chute_flap_pivot)
	make_box.call(_chute_flap_pivot, "ChuteHingeRod", Vector3(0.42, 0.026, 0.026), Vector3(0.0, 0.0, 0.0), _mat_cast_iron)
	make_box.call(_chute_flap_pivot, "ChuteFlapLeaf", Vector3(0.38, 0.28, 0.022), Vector3(0.0, -0.14, 0.006), _mat_chipped_green)
	make_box.call(_chute_flap_pivot, "ChuteFlapStripe", Vector3(0.36, 0.032, 0.026), Vector3(0.0, -0.25, 0.008), _mat_hazard_yellow)
	make_box.call(_chute_flap_pivot, "ChuteFlapHandle", Vector3(0.18, 0.022, 0.036), Vector3(0.0, -0.21, 0.026), _mat_cast_iron)

	# Layer-1 solid body behind Z = 0.22 so player can't walk through trunk while Layer-2 front collider stays unobstructed
	var chute_solid: StaticBody3D = StaticBody3D.new()
	chute_solid.name = "DisposalChuteSolidProxy"
	chute_solid.collision_layer = 1
	chute_solid.collision_mask = 0
	chute.add_child(chute_solid)
	_add_box_shape(chute_solid, "ChuteTrunkShape", Vector3(0.50, 1.56, 0.22), Vector3(0.0, 0.78, 0.11))

	# Layer-2 interact collider proud in front of hopper/flap (Z = 0.24..0.41)
	var chute_interact: StaticBody3D = StaticBody3D.new()
	chute_interact.name = "DisposalChuteInteractBody"
	chute_interact.collision_layer = 1 << 1
	chute_interact.collision_mask = 0
	chute_interact.set_meta("hv_fuse_disposal_chute", true)
	chute.add_child(chute_interact)
	_add_box_shape(chute_interact, "DisposalChuteInteractShape", Vector3(0.56, 0.64, 0.34), Vector3(0.0, 1.18, 0.24))


func get_disposal_chute_throat_world_pos() -> Vector3:
	return to_global(Vector3(CHUTE_POS_X, 1.18, 0.24))


func animate_chute_disposal(is_big: bool, is_blown: bool, start_world_pos: Vector3) -> void:
	var proj: Node3D = Node3D.new()
	proj.name = "ChuteThrownFuseProj"
	add_child(proj)
	proj.position = to_local(start_world_pos)

	var barrel_mat: Material = _mat_porcelain_blown if is_blown else _mat_porcelain
	var r: float = 0.044 if is_big else 0.025
	var h: float = 0.22 if is_big else 0.16
	var p_mi: MeshInstance3D = MeshInstance3D.new()
	var p_cm: CylinderMesh = CylinderMesh.new()
	p_cm.top_radius = r
	p_cm.bottom_radius = r
	p_cm.height = h
	p_cm.radial_segments = 12
	p_mi.mesh = p_cm
	p_mi.material_override = barrel_mat
	proj.add_child(p_mi)

	for end_s: float in [-1.0, 1.0]:
		var c_mi: MeshInstance3D = MeshInstance3D.new()
		var c_cm: CylinderMesh = CylinderMesh.new()
		c_cm.top_radius = r + 0.003
		c_cm.bottom_radius = r + 0.003
		c_cm.height = 0.04
		c_cm.radial_segments = 12
		c_mi.mesh = c_cm
		c_mi.material_override = _mat_brass
		c_mi.position = Vector3(0.0, end_s * (h * 0.5 + 0.015), 0.0)
		proj.add_child(c_mi)

	var target_local: Vector3 = Vector3(CHUTE_POS_X, 1.16, 0.12)
	var p_tw: Tween = create_tween().set_parallel(true)
	p_tw.tween_property(proj, "position", target_local, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	p_tw.tween_property(proj, "rotation_degrees", Vector3(320.0, 190.0, 95.0), 0.20)
	p_tw.chain().tween_callback(proj.queue_free)

	if _chute_tween != null and _chute_tween.is_valid():
		_chute_tween.kill()
	if _chute_flap_pivot != null:
		_chute_tween = create_tween()
		_chute_tween.tween_interval(0.08)
		_chute_tween.tween_property(_chute_flap_pivot, "rotation_degrees:x", 52.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_chute_tween.tween_property(_chute_flap_pivot, "rotation_degrees:x", 0.0, 0.28).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

	_play_chute_disposal_sfx()


func _play_chute_disposal_sfx() -> void:
	if _chute_streams.is_empty() or _chute_sfx_player == null or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	var clip: AudioStream = _chute_streams[_rng.randi_range(0, _chute_streams.size() - 1)]
	if clip == null:
		return
	if not _chute_sfx_player.playing:
		_chute_sfx_player.play()
	var pb: AudioStreamPlaybackPolyphonic = _chute_sfx_player.get_stream_playback() as AudioStreamPlaybackPolyphonic
	if pb != null:
		pb.play_stream(clip, 0.0, -1.0, _rng.randf_range(0.94, 1.06))
