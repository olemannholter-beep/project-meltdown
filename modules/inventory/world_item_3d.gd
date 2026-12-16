class_name WorldItem3D
extends RigidBody3D

## Physical 3D world item (RigidBody3D on Layer 6 "WorldItems").
## Uses analytical Jolt collision proxies (trimesh=0), continuous CD,
## spatial procedural impact SFX, and velocity-based fragile porcelain breakage.

const IMPACT_COOLDOWN_SEC: float = 0.16

var item_data: InventoryItemData = null
var quantity: int = 1
var item_state: Dictionary = {}

var _collider: CollisionShape3D = null
var _visual_dict: Dictionary = {}
var _visual_holder: Node3D = null
var _impact_player: AudioStreamPlayer3D = null
var _impact_streams: Dictionary = {}

var _prev_speed_a: float = 0.0
var _prev_speed_b: float = 0.0
var _impact_cooldown: float = 0.0
var _break_locked: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	collision_layer = 1 << 5
	collision_mask = (1 << 0) | (1 << 5)
	continuous_cd = true
	contact_monitor = true
	max_contacts_reported = 4
	can_sleep = true
	set_meta("world_item_3d", true)

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	if item_data != null and _visual_holder == null:
		configure(item_data, quantity, item_state)


func _exit_tree() -> void:
	if body_entered.is_connected(_on_body_entered):
		body_entered.disconnect(_on_body_entered)
	InventoryItemVisuals.cleanup_visual_dict(_visual_dict)
	_visual_dict.clear()
	_visual_holder = null
	if is_instance_valid(_impact_player):
		_impact_player.stop()
		_impact_player.stream = null
	_impact_player = null
	_impact_streams.clear()
	_collider = null
	item_data = null
	item_state.clear()


func configure(p_item: InventoryItemData, p_qty: int = 1, p_state: Dictionary = {}) -> void:
	item_data = p_item
	quantity = maxi(p_qty, 1)
	item_state = p_state.duplicate(true)
	if item_data == null:
		return

	if item_data.id == "soviet_jerrycan_20l":
		if not item_state.has("fuel_liters"):
			item_state["fuel_liters"] = 12.0
		var fuel_l: float = clampf(float(item_state.get("fuel_liters", 0.0)), 0.0, GameState.JERRYCAN_FUEL_CAPACITY_L)
		item_state["fuel_liters"] = fuel_l
		mass = clampf((4.2 + fuel_l * 0.75) * float(quantity), 0.15, 40.0)
	else:
		mass = clampf(item_data.mass_kg * float(quantity), 0.15, 30.0)
	var pm: PhysicsMaterial = PhysicsMaterial.new()
	pm.friction = 0.72
	pm.bounce = 0.14 if item_data.impact_sound_group == &"metal" else 0.08
	physics_material_override = pm

	_build_analytical_collider()
	_rebuild_visuals()
	_setup_impact_audio()


func get_fuel_liters() -> float:
	return clampf(float(item_state.get("fuel_liters", 0.0)), 0.0, GameState.JERRYCAN_FUEL_CAPACITY_L)


func set_fuel_liters(liters: float) -> void:
	var clamped: float = clampf(liters, 0.0, GameState.JERRYCAN_FUEL_CAPACITY_L)
	item_state["fuel_liters"] = clamped
	if item_data != null and item_data.id == "soviet_jerrycan_20l":
		mass = clampf((4.2 + clamped * 0.75) * float(quantity), 0.15, 40.0)
		InventoryItemVisuals.update_jerrycan_visual_fuel(_visual_dict, clamped)


func _build_analytical_collider() -> void:
	if item_data == null:
		return
	if _collider == null:
		_collider = CollisionShape3D.new()
		_collider.name = "WorldItemProxyCollider"
		add_child(_collider)

	if item_data.proxy_shape == InventoryItemData.ProxyShape.CYLINDER:
		var cs: CylinderShape3D = CylinderShape3D.new()
		cs.radius = maxf(item_data.proxy_size.x, 0.03)
		cs.height = maxf(item_data.proxy_size.y, 0.06)
		_collider.shape = cs
	else:
		var bs: BoxShape3D = BoxShape3D.new()
		bs.size = Vector3(
			maxf(item_data.proxy_size.x, 0.04),
			maxf(item_data.proxy_size.y, 0.025),
			maxf(item_data.proxy_size.z, 0.04)
		)
		_collider.shape = bs


func _rebuild_visuals() -> void:
	InventoryItemVisuals.cleanup_visual_dict(_visual_dict)
	_visual_dict.clear()

	if _visual_holder == null:
		_visual_holder = Node3D.new()
		_visual_holder.name = "VisualHolder"
		add_child(_visual_holder)

	_visual_dict = InventoryItemVisuals.build_item_visual(item_data, false)
	var vis_root: Node3D = _visual_dict.get("root") as Node3D
	if vis_root != null:
		vis_root.scale = item_data.world_scale
		_visual_holder.add_child(vis_root)
	if item_data.id == "soviet_jerrycan_20l":
		InventoryItemVisuals.update_jerrycan_visual_fuel(_visual_dict, get_fuel_liters())


func _setup_impact_audio() -> void:
	if Engine.is_editor_hint() or not _is_audio_supported():
		return
	if _impact_player != null:
		return
	_impact_player = AudioStreamPlayer3D.new()
	_impact_player.name = "WorldItemImpactAudio"
	_impact_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_impact_player.unit_size = 1.6
	_impact_player.max_distance = 16.0
	_impact_player.volume_db = -4.0
	add_child(_impact_player)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if _impact_cooldown > 0.0:
		_impact_cooldown = maxf(0.0, _impact_cooldown - delta)
	_prev_speed_b = _prev_speed_a
	_prev_speed_a = linear_velocity.length()


func _on_body_entered(_body: Node) -> void:
	if Engine.is_editor_hint() or item_data == null or _break_locked:
		return
	var impact_speed: float = maxf(_prev_speed_a, _prev_speed_b)
	if impact_speed < 1.15:
		return

	if item_data.is_fragile and impact_speed >= item_data.break_impact_speed_mps and not item_data.break_into_item_id.is_empty():
		_trigger_fragile_break()
		return

	if _impact_cooldown <= 0.0:
		_impact_cooldown = IMPACT_COOLDOWN_SEC
		_play_impact_sfx(item_data.impact_sound_group, impact_speed, false)


func _trigger_fragile_break() -> void:
	if _break_locked or item_data == null:
		return
	var old_id: String = item_data.id
	var next_item: InventoryItemData = InventoryItemRegistry.get_item(item_data.break_into_item_id)
	if next_item == null:
		return
	_break_locked = true
	item_data = next_item
	mass = clampf(item_data.mass_kg * float(quantity), 0.15, 30.0)
	_rebuild_visuals()
	_play_impact_sfx(&"porcelain", 9.0, true)
	SignalBus.world_item_broken.emit(old_id, item_data.id, global_position)


func _play_impact_sfx(group_name: StringName, speed_mps: float, shattered: bool) -> void:
	if _impact_player == null or not _is_audio_supported():
		return
	var key: String = "shatter" if shattered else str(group_name)
	var wav: AudioStreamWAV = _impact_streams.get(key) as AudioStreamWAV
	if wav == null:
		wav = _synth_impact_wav(key)
		_impact_streams[key] = wav
	if wav == null:
		return
	var amp_norm: float = clampf((speed_mps - 1.0) / 8.0, 0.15, 1.0)
	_impact_player.volume_db = lerpf(-14.0, 0.0 if shattered else -2.5, amp_norm)
	_impact_player.pitch_scale = _rng.randf_range(0.92, 1.08)
	_impact_player.stream = wav
	_impact_player.play()


func _synth_impact_wav(kind: String) -> AudioStreamWAV:
	var rate: int = 22050
	var dur: float = 0.24 if kind == "shatter" else 0.14
	var samples: int = int(float(rate) * dur)
	var buf: PackedByteArray = PackedByteArray()
	buf.resize(samples * 2)

	var f0: float = 420.0
	var f1: float = 880.0
	var decay: float = 28.0
	var noise_mix: float = 0.25
	match kind:
		"porcelain":
			f0 = 1480.0
			f1 = 2620.0
			decay = 36.0
			noise_mix = 0.20
		"shatter":
			f0 = 1950.0
			f1 = 3420.0
			decay = 24.0
			noise_mix = 0.65
		"heavy_can":
			f0 = 165.0
			f1 = 310.0
			decay = 22.0
			noise_mix = 0.30
		"plastic":
			f0 = 520.0
			f1 = 760.0
			decay = 42.0
			noise_mix = 0.35
		_:
			f0 = 560.0
			f1 = 1140.0
			decay = 30.0
			noise_mix = 0.22

	var seed_i: int = 198404
	for i: int in range(samples):
		var t: float = float(i) / float(rate)
		var env: float = exp(-t * decay)
		seed_i = int((seed_i * 1664525 + 1013904223) & 0x7FFFFFFF)
		var n: float = (float((seed_i >> 8) & 255) / 127.5) - 1.0
		var tone: float = sin(TAU * f0 * t) * 0.65 + sin(TAU * f1 * t) * 0.35
		var s: float = clampf((tone * (1.0 - noise_mix) + n * noise_mix) * env * 0.72, -1.0, 1.0)
		var iv: int = int(s * 32767.0)
		buf[i * 2] = iv & 0xFF
		buf[i * 2 + 1] = (iv >> 8) & 0xFF

	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = buf
	return wav


static func _is_audio_supported() -> bool:
	if Engine.is_editor_hint():
		return false
	if DisplayServer.get_name() == "headless":
		return false
	if AudioServer.get_driver_name() == "Dummy":
		return false
	return true
