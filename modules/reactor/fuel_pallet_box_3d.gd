class_name FuelPalletBox3D
extends RigidBody3D

## Real-Physics Jolt RigidBody3D Single-Rod RBMK-1000 Fuel Pallet Crate (3.80m x 1.12m x 0.72m).
## Features:
##   - Compound analytical BoxShape3D colliders forming TWO real open physical fork-tunnel cavities
##     underneath (Z = +/-0.65m, 0.26m W x 0.14m H, X = -0.56..+0.56m clear!) so Phase 3's forklift
##     tines physically slide in and lift by Jolt contact/friction (trimesh = 0).
##   - Real mass: 420.0 kg loaded -> 165.0 kg empty once the 18-rod fresh U-235 assembly is hoisted out.
##   - Crowbar lid pry API detaching BoxNailedLid into a live Jolt RigidBody3D (28.0 kg).
##   - Fresh fuel rod extraction API for Phase 4's Jib Hoist.
##   - Poly Haven CC0 PBR (wood_planks_dirt 2K, metal_plate 2K, rusty_metal_sheet 2K) + Sector 84 shaders.
##   - Spatialized 48 kHz mono Freesound CC0 crate thud / pry SFX (strictly gated vs headless/Dummy).

enum BoxState {
	SEALED_FULL,
	OPEN_FULL,
	OPEN_EMPTY,
	RETURNED_ON_TRAIN,
}

signal box_state_changed(box: FuelPalletBox3D, new_state: BoxState)
signal lid_pried(box: FuelPalletBox3D, lid_body: RigidBody3D)
signal fuel_rod_extracted(box: FuelPalletBox3D)

const PATH_CRATE_GLB: String = "res://assets/models/reactor_hall/rbmk_fuel_pallet_box.glb"
const PATH_WOOD_DIFF: String = "res://assets/materials/polyhaven/wood_planks_dirt/wood_planks_dirt_diff_2k.png"
const PATH_WOOD_NOR: String = "res://assets/materials/polyhaven/wood_planks_dirt/wood_planks_dirt_nor_gl_2k.png"
const PATH_WOOD_ARM: String = "res://assets/materials/polyhaven/wood_planks_dirt/wood_planks_dirt_arm_2k.png"
const PATH_PLATE_DIFF: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_diff_2k.png"
const PATH_PLATE_NOR: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_nor_gl_2k.png"
const PATH_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_WEATHERED_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const PATHS_THUD_SFX: Array[String] = [
	"res://assets/audio/reactor/wood_crate_thud_v1.wav",
	"res://assets/audio/reactor/wood_crate_thud_v2.wav",
	"res://assets/audio/reactor/wood_crate_thud_v3.wav",
]
const PATHS_PRY_SFX: Array[String] = [
	"res://assets/audio/reactor/wood_crate_lid_pry_v1.wav",
	"res://assets/audio/reactor/wood_crate_lid_pry_v2.wav",
]
const PATHS_SCRAPE_SFX: Array[String] = [
	"res://assets/audio/reactor/wood_crate_scrape_v1.wav",
	"res://assets/audio/reactor/wood_crate_scrape_v2.wav",
]

const MASS_LOADED_KG: float = 420.0
const MASS_EMPTY_KG: float = 165.0
const MASS_LID_KG: float = 28.0
const MASS_FUEL_ROD_KG: float = 227.0

const FORK_POCKET_Z_OFFSETS: Array[float] = [-0.65, 0.65]
const FORK_POCKET_CENTER_Y: float = 0.095
const FORK_POCKET_WIDTH_Z: float = 0.26
const FORK_POCKET_HEIGHT_Y: float = 0.14

@export var crate_serial_id: String = "ТВС-2М №084-1"
@export var start_open_cutaway: bool = false

var box_state: BoxState = BoxState.SEALED_FULL

var _visual_root: Node3D = null
var _base_pallet_node: Node3D = null
var _lid_node: Node3D = null
var _fuel_rod_node: Node3D = null
var _lid_collider: CollisionShape3D = null
var _detached_bodies: Array[RigidBody3D] = []

var _sfx_player: AudioStreamPlayer3D = null
var _thud_streams: Array[AudioStream] = []
var _pry_streams: Array[AudioStream] = []
var _scrape_streams: Array[AudioStream] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _last_impact_ms: int = 0
var _proxy_count: int = 0
var _mats_cache: Dictionary = {}


func _ready() -> void:
	_rng.randomize()
	mass = MASS_LOADED_KG
	continuous_cd = true
	can_sleep = true
	contact_monitor = true
	max_contacts_reported = 4
	collision_layer = (1 << 0) | (1 << 1)
	collision_mask = 1

	var phys_mat: PhysicsMaterial = PhysicsMaterial.new()
	phys_mat.friction = 0.78
	phys_mat.bounce = 0.04
	physics_material_override = phys_mat

	if not is_in_group("3d_interactables"):
		add_to_group("3d_interactables")
	if not is_in_group("fuel_pallet_boxes"):
		add_to_group("fuel_pallet_boxes")

	_init_pbr_materials()
	_build_visual_assembly()
	_build_analytical_compound_colliders()
	_setup_audio()

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	if start_open_cutaway:
		qa_set_open_cutaway_pose(true)


func _exit_tree() -> void:
	if body_entered.is_connected(_on_body_entered):
		body_entered.disconnect(_on_body_entered)
	if is_instance_valid(_sfx_player):
		_sfx_player.stop()
		_sfx_player.stream = null
	_sfx_player = null
	_thud_streams.clear()
	_pry_streams.clear()
	_scrape_streams.clear()
	_detached_bodies.clear()
	for k: Variant in _mats_cache.keys():
		var mat_v: Variant = _mats_cache[k]
		if mat_v is StandardMaterial3D:
			var sm: StandardMaterial3D = mat_v as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
		elif mat_v is ShaderMaterial:
			var sh: ShaderMaterial = mat_v as ShaderMaterial
			sh.set_shader_parameter("albedo_tex", null)
			sh.set_shader_parameter("normal_tex", null)
			sh.set_shader_parameter("arm_tex", null)
	_mats_cache.clear()
	_visual_root = null
	_base_pallet_node = null
	_lid_node = null
	_fuel_rod_node = null
	_lid_collider = null


func _init_pbr_materials() -> void:
	for k: Variant in _mats_cache.keys():
		var mat_v: Variant = _mats_cache[k]
		if mat_v is StandardMaterial3D:
			var sm: StandardMaterial3D = mat_v as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
		elif mat_v is ShaderMaterial:
			var sh: ShaderMaterial = mat_v as ShaderMaterial
			sh.set_shader_parameter("albedo_tex", null)
			sh.set_shader_parameter("normal_tex", null)
			sh.set_shader_parameter("arm_tex", null)
	_mats_cache.clear()

	# 1. Weathered Crate Timber (Poly Haven wood_planks_dirt 2K CC0 PBR)
	var wood_mat: StandardMaterial3D = StandardMaterial3D.new()
	wood_mat.albedo_color = Color("#ccb084")
	if ResourceLoader.exists(PATH_WOOD_DIFF):
		wood_mat.albedo_texture = load(PATH_WOOD_DIFF) as Texture2D
	if ResourceLoader.exists(PATH_WOOD_NOR):
		wood_mat.normal_enabled = true
		wood_mat.normal_texture = load(PATH_WOOD_NOR) as Texture2D
		wood_mat.normal_scale = 0.88
	if ResourceLoader.exists(PATH_WOOD_ARM):
		var arm_w: Texture2D = load(PATH_WOOD_ARM) as Texture2D
		if arm_w != null:
			wood_mat.ao_enabled = true
			wood_mat.ao_texture = arm_w
			wood_mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			wood_mat.roughness_texture = arm_w
			wood_mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	wood_mat.roughness = 0.86
	wood_mat.metallic = 0.02
	wood_mat.uv1_scale = Vector3(0.45, 0.45, 0.45)
	_mats_cache["crate"] = wood_mat

	# 2. Fresh Brushed U-235 Zirconium Cladding (Poly Haven metal_plate 2K nor_gl + arm ORM, bright brushed alloy)
	var zirc_mat: StandardMaterial3D = StandardMaterial3D.new()
	zirc_mat.albedo_color = Color("#cad7e2")
	if ResourceLoader.exists(PATH_PLATE_NOR):
		zirc_mat.normal_enabled = true
		zirc_mat.normal_texture = load(PATH_PLATE_NOR) as Texture2D
		zirc_mat.normal_scale = 0.42
	if ResourceLoader.exists(PATH_PLATE_ARM):
		var arm_p: Texture2D = load(PATH_PLATE_ARM) as Texture2D
		if arm_p != null:
			zirc_mat.ao_enabled = true
			zirc_mat.ao_texture = arm_p
			zirc_mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			zirc_mat.roughness_texture = arm_p
			zirc_mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	zirc_mat.metallic = 0.78
	zirc_mat.roughness = 0.24
	zirc_mat.uv1_scale = Vector3(1.8, 1.8, 1.8)
	_mats_cache["zirconium"] = zirc_mat

	# 3. Stainless Hardware
	var stainless_mat: StandardMaterial3D = zirc_mat.duplicate() as StandardMaterial3D
	stainless_mat.albedo_color = Color("#dde5eb")
	stainless_mat.metallic = 0.84
	stainless_mat.roughness = 0.22
	_mats_cache["stainless"] = stainless_mat

	# 4. Weathered Dark Steel Corner Straps & Hazard Yellow Fork Tags
	var sh_weath: Shader = load(PATH_WEATHERED_SHADER) as Shader if ResourceLoader.exists(PATH_WEATHERED_SHADER) else null
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D if ResourceLoader.exists(PATH_RUSTY_DIFF) else null
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR) as Texture2D if ResourceLoader.exists(PATH_RUSTY_NOR) else null
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D if ResourceLoader.exists(PATH_RUSTY_ARM) else null
	if sh_weath != null and rusty_diff != null:
		var dark_mat: ShaderMaterial = ShaderMaterial.new()
		dark_mat.shader = sh_weath
		dark_mat.set_shader_parameter("wear_mode", 3)
		dark_mat.set_shader_parameter("base_color", Color("#282e33"))
		dark_mat.set_shader_parameter("secondary_color", Color("#522514"))
		dark_mat.set_shader_parameter("uv_scale", 1.15)
		dark_mat.set_shader_parameter("normal_strength", 1.25)
		dark_mat.set_shader_parameter("base_roughness", 0.48)
		dark_mat.set_shader_parameter("base_metallic", 0.78)
		dark_mat.set_shader_parameter("wear_amount", 0.68)
		dark_mat.set_shader_parameter("albedo_tex", rusty_diff)
		dark_mat.set_shader_parameter("normal_tex", rusty_nor)
		dark_mat.set_shader_parameter("arm_tex", rusty_arm)
		_mats_cache["dark_steel"] = dark_mat

		var yel_mat: ShaderMaterial = ShaderMaterial.new()
		yel_mat.shader = sh_weath
		yel_mat.set_shader_parameter("wear_mode", 0)
		yel_mat.set_shader_parameter("base_color", Color("#e09814"))
		yel_mat.set_shader_parameter("secondary_color", Color("#341b12"))
		yel_mat.set_shader_parameter("uv_scale", 0.95)
		yel_mat.set_shader_parameter("normal_strength", 0.90)
		yel_mat.set_shader_parameter("base_roughness", 0.48)
		yel_mat.set_shader_parameter("base_metallic", 0.14)
		yel_mat.set_shader_parameter("wear_amount", 0.28)
		yel_mat.set_shader_parameter("kickplate_y_max", -1.0)
		yel_mat.set_shader_parameter("albedo_tex", load(PATH_PLATE_DIFF) as Texture2D)
		yel_mat.set_shader_parameter("normal_tex", load(PATH_PLATE_NOR) as Texture2D)
		yel_mat.set_shader_parameter("arm_tex", load(PATH_PLATE_ARM) as Texture2D)
		_mats_cache["yellow"] = yel_mat
	else:
		var fb_d: StandardMaterial3D = StandardMaterial3D.new()
		fb_d.albedo_color = Color("#282e33")
		fb_d.metallic = 0.80
		fb_d.roughness = 0.48
		_mats_cache["dark_steel"] = fb_d
		var fb_y: StandardMaterial3D = StandardMaterial3D.new()
		fb_y.albedo_color = Color("#ffb000")
		fb_y.roughness = 0.52
		_mats_cache["yellow"] = fb_y

	var brass_mat: StandardMaterial3D = StandardMaterial3D.new()
	brass_mat.albedo_color = Color("#9b7934")
	brass_mat.metallic = 0.86
	brass_mat.roughness = 0.34
	_mats_cache["brass"] = brass_mat

	var rubber_mat: StandardMaterial3D = StandardMaterial3D.new()
	rubber_mat.albedo_color = Color("#161718")
	rubber_mat.roughness = 0.86
	_mats_cache["rubber"] = rubber_mat

	var plaque_mat: StandardMaterial3D = StandardMaterial3D.new()
	plaque_mat.albedo_color = Color("#141716")
	plaque_mat.metallic = 0.52
	plaque_mat.roughness = 0.54
	_mats_cache["plaque"] = plaque_mat


func _build_visual_assembly() -> void:
	if not ResourceLoader.exists(PATH_CRATE_GLB):
		return
	var ps: PackedScene = load(PATH_CRATE_GLB) as PackedScene
	if ps == null:
		return
	_visual_root = ps.instantiate() as Node3D
	_visual_root.name = "CrateCADVisuals"
	add_child(_visual_root)
	_apply_pbr_overrides_recursive(_visual_root)

	_base_pallet_node = _visual_root.find_child("BoxBasePallet", true, false) as Node3D
	_lid_node = _visual_root.find_child("BoxNailedLid", true, false) as Node3D
	_fuel_rod_node = _visual_root.find_child("BoxFreshFuelRod", true, false) as Node3D

	var kremlin_font: Font = load(PATH_KREMLIN_FONT) as Font if ResourceLoader.exists(PATH_KREMLIN_FONT) else null
	for sx: float in [-1.0, 1.0]:
		var lbl: Label3D = Label3D.new()
		lbl.name = "CrateSideStencil_%s" % ("E" if sx > 0.0 else "W")
		lbl.text = "ГОС-РБМК-1000\n%s" % crate_serial_id
		if kremlin_font != null:
			lbl.font = kremlin_font
		lbl.font_size = 42
		lbl.pixel_size = 0.0014
		lbl.shaded = true
		lbl.modulate = Color("#ffb000")
		lbl.outline_size = 2
		lbl.outline_modulate = Color("#0c0d0c")
		lbl.position = Vector3(sx * 0.564, 0.44, 0.0)
		lbl.rotation_degrees = Vector3(0.0, 90.0 if sx > 0.0 else -90.0, 0.0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if _base_pallet_node != null:
			_base_pallet_node.add_child(lbl)
		else:
			_visual_root.add_child(lbl)

	if _lid_node != null:
		var lid_lbl: Label3D = Label3D.new()
		lid_lbl.name = "CrateLidStencil"
		lid_lbl.text = "СВЕЖАЯ ТВС-2М - 420 КГ"
		if kremlin_font != null:
			lid_lbl.font = kremlin_font
		lid_lbl.font_size = 44
		lid_lbl.pixel_size = 0.0015
		lid_lbl.shaded = true
		lid_lbl.modulate = Color("#ffb000")
		lid_lbl.outline_size = 2
		lid_lbl.outline_modulate = Color("#0c0d0c")
		lid_lbl.position = Vector3(0.0, 0.024, 0.0)
		lid_lbl.rotation_degrees = Vector3(-90.0, 90.0, 0.0)
		lid_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lid_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_lid_node.add_child(lid_lbl)


func _apply_pbr_overrides_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				if sm != null:
					var mn: String = sm.resource_name.to_lower()
					mi.set_surface_override_material(si, _resolve_crate_mat(mn))
	for ch: Node in node.get_children():
		_apply_pbr_overrides_recursive(ch)


func _resolve_crate_mat(mn: String) -> Material:
	if mn.contains("crate") or mn.contains("timber"):
		return _mats_cache.get("crate") as Material
	if mn.contains("zirconium"):
		return _mats_cache.get("zirconium") as Material
	if mn.contains("stainless"):
		return _mats_cache.get("stainless") as Material
	if mn.contains("yellow"):
		return _mats_cache.get("yellow") as Material
	if mn.contains("brass"):
		return _mats_cache.get("brass") as Material
	if mn.contains("rubber"):
		return _mats_cache.get("rubber") as Material
	if mn.contains("plaque"):
		return _mats_cache.get("plaque") as Material
	return _mats_cache.get("dark_steel") as Material


func _build_analytical_compound_colliders() -> void:
	_proxy_count = 0
	# 1. Three thin bottom skid rails (Y = 0.00..0.025)
	for rx: float in [-0.46, 0.0, 0.46]:
		_add_box_shape("SkidBottomRail_%d" % int(rx * 100.0), Vector3(0.14, 0.025, 3.80), Vector3(rx, 0.0125, 0.0))

	# 2. Three solid runner blocks leaving TWO open 0.26m x 0.14m forklift tunnels at Z = -0.65 and Z = +0.65!
	_add_box_shape("RunnerBlock_South", Vector3(1.06, 0.14, 1.12), Vector3(0.0, 0.095, -1.34))
	_add_box_shape("RunnerBlock_Center", Vector3(1.06, 0.14, 1.04), Vector3(0.0, 0.095, 0.0))
	_add_box_shape("RunnerBlock_North", Vector3(1.06, 0.14, 1.12), Vector3(0.0, 0.095, 1.34))

	# 3. Crate floor deck directly above fork tunnels (Y = 0.165..0.205)
	_add_box_shape("CrateFloorDeck", Vector3(1.12, 0.04, 3.80), Vector3(0.0, 0.185, 0.0))

	# 4. Hollow crate perimeter walls (Y = 0.205..0.670)
	_add_box_shape("CrateWall_West", Vector3(0.06, 0.465, 3.80), Vector3(-0.535, 0.438, 0.0))
	_add_box_shape("CrateWall_East", Vector3(0.06, 0.465, 3.80), Vector3(0.535, 0.438, 0.0))
	_add_box_shape("CrateWall_South", Vector3(1.02, 0.465, 0.06), Vector3(0.0, 0.438, -1.87))
	_add_box_shape("CrateWall_North", Vector3(1.02, 0.465, 0.06), Vector3(0.0, 0.438, 1.87))

	# 5. Removable nailed lid collider (disabled when pried off!)
	_lid_collider = _add_box_shape("CrateLidCollider", Vector3(1.14, 0.05, 3.82), Vector3(0.0, 0.695, 0.0))


func _add_box_shape(c_name: String, sz: Vector3, pos: Vector3) -> CollisionShape3D:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = c_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = pos
	add_child(cs)
	_proxy_count += 1
	return cs


func _setup_audio() -> void:
	_thud_streams.clear()
	for p: String in PATHS_THUD_SFX:
		if ResourceLoader.exists(p):
			var st: AudioStream = load(p) as AudioStream
			if st != null:
				_thud_streams.append(st)
	_pry_streams.clear()
	for p: String in PATHS_PRY_SFX:
		if ResourceLoader.exists(p):
			var st: AudioStream = load(p) as AudioStream
			if st != null:
				_pry_streams.append(st)
	_scrape_streams.clear()
	for p: String in PATHS_SCRAPE_SFX:
		if ResourceLoader.exists(p):
			var st: AudioStream = load(p) as AudioStream
			if st != null:
				_scrape_streams.append(st)

	_sfx_player = AudioStreamPlayer3D.new()
	_sfx_player.name = "CrateFoley3D"
	_sfx_player.position = Vector3(0.0, 0.35, 0.0)
	_sfx_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	_sfx_player.unit_size = 2.0
	_sfx_player.max_distance = 22.0
	_sfx_player.bus = &"ReactorHallReverb" if AudioServer.get_bus_index(&"ReactorHallReverb") != -1 else &"Master"
	add_child(_sfx_player)


func _play_sfx(streams: Array[AudioStream], vol_db: float = -4.0) -> void:
	if Engine.is_editor_hint() or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if streams.is_empty() or not is_instance_valid(_sfx_player) or not _sfx_player.is_inside_tree():
		return
	var clip: AudioStream = streams[_rng.randi_range(0, streams.size() - 1)]
	_sfx_player.stream = clip
	_sfx_player.volume_db = vol_db
	_sfx_player.pitch_scale = _rng.randf_range(0.92, 1.06)
	_sfx_player.play()


func _on_body_entered(_other: Node) -> void:
	var now_ms: int = Time.get_ticks_msec()
	if now_ms - _last_impact_ms < 260:
		return
	if linear_velocity.length() < 0.35 and angular_velocity.length() < 0.35:
		return
	_last_impact_ms = now_ms
	_play_sfx(_thud_streams, -6.0)


func play_scrape_sfx() -> void:
	_play_sfx(_scrape_streams, -8.0)


func pry_lid_with_crowbar(impulse_dir: Vector3 = Vector3(0.75, 0.85, 0.15)) -> RigidBody3D:
	if box_state != BoxState.SEALED_FULL:
		return null

	_set_box_state(BoxState.OPEN_FULL)
	mass = MASS_LOADED_KG - MASS_LID_KG
	if is_instance_valid(_lid_collider):
		_lid_collider.disabled = true

	var lid_rb: RigidBody3D = RigidBody3D.new()
	lid_rb.name = "%s_DetachedLid" % name
	lid_rb.mass = MASS_LID_KG
	lid_rb.continuous_cd = true
	lid_rb.collision_layer = (1 << 0)
	lid_rb.collision_mask = 1

	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = "DetachedLidProxy"
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = Vector3(1.14, 0.05, 3.82)
	cs.shape = bs
	lid_rb.add_child(cs)

	var spawn_parent: Node = get_parent() if get_parent() != null else self
	var lid_xf: Transform3D = _lid_node.global_transform if is_instance_valid(_lid_node) else (global_transform * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.695, 0.0)))
	spawn_parent.add_child(lid_rb)
	lid_rb.global_transform = lid_xf

	if is_instance_valid(_lid_node):
		var old_parent: Node = _lid_node.get_parent()
		if old_parent != null:
			old_parent.remove_child(_lid_node)
		lid_rb.add_child(_lid_node)
		_lid_node.transform = Transform3D.IDENTITY
		_lid_node = null

	var dir_use: Vector3 = impulse_dir if impulse_dir.length_squared() > 0.001 else Vector3(1.35, 0.95, 0.10)
	var imp: Vector3 = (global_transform.basis * dir_use).normalized() * 105.0
	lid_rb.apply_central_impulse(imp)
	lid_rb.apply_torque_impulse(Vector3(4.0, 2.5, -14.0))
	_detached_bodies.append(lid_rb)

	_play_sfx(_pry_streams, -3.5)
	lid_pried.emit(self, lid_rb)
	return lid_rb


func qa_set_open_cutaway_pose(propped_open: bool = true) -> void:
	if not is_instance_valid(_lid_node):
		return
	if propped_open:
		if is_instance_valid(_lid_collider):
			_lid_collider.disabled = true
		_lid_node.position = Vector3(-0.28, 0.85, 0.0)
		_lid_node.rotation_degrees = Vector3(0.0, 0.0, 26.0)
		_set_box_state(BoxState.OPEN_FULL)
	else:
		if is_instance_valid(_lid_collider):
			_lid_collider.disabled = false
		_lid_node.position = Vector3(0.0, 0.695, 0.0)
		_lid_node.rotation_degrees = Vector3.ZERO
		_set_box_state(BoxState.SEALED_FULL)


func extract_fresh_fuel_rod(spawn_rigid_body: bool = false) -> Node3D:
	if box_state == BoxState.OPEN_EMPTY or box_state == BoxState.RETURNED_ON_TRAIN:
		return null
	if box_state == BoxState.SEALED_FULL:
		pry_lid_with_crowbar()

	var rod_out: Node3D = null
	if is_instance_valid(_fuel_rod_node):
		var rod_xf: Transform3D = _fuel_rod_node.global_transform
		var old_parent: Node = _fuel_rod_node.get_parent()
		if old_parent != null:
			old_parent.remove_child(_fuel_rod_node)
		if spawn_rigid_body:
			var rod_rb: RigidBody3D = RigidBody3D.new()
			rod_rb.name = "%s_FreshRodBody" % name
			rod_rb.mass = MASS_FUEL_ROD_KG
			rod_rb.continuous_cd = true
			rod_rb.collision_layer = (1 << 0) | (1 << 1)
			rod_rb.collision_mask = 1 | (1 << 5)
			var r_cs: CollisionShape3D = CollisionShape3D.new()
			var r_cyl: CylinderShape3D = CylinderShape3D.new()
			r_cyl.radius = 0.042
			r_cyl.height = 3.52
			r_cs.shape = r_cyl
			r_cs.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			rod_rb.add_child(r_cs)
			var spawn_parent: Node = get_parent() if get_parent() != null else self
			spawn_parent.add_child(rod_rb)
			rod_rb.add_to_group("live_fresh_fuel_rods")
			rod_rb.global_transform = rod_xf
			rod_rb.add_child(_fuel_rod_node)
			_fuel_rod_node.transform = Transform3D.IDENTITY
			_detached_bodies.append(rod_rb)
			rod_out = rod_rb
		else:
			rod_out = _fuel_rod_node
		_fuel_rod_node = null

	mass = MASS_EMPTY_KG
	_set_box_state(BoxState.OPEN_EMPTY)
	fuel_rod_extracted.emit(self)
	return rod_out


func set_returned_on_train(returned: bool) -> void:
	if returned and box_state == BoxState.OPEN_EMPTY:
		_set_box_state(BoxState.RETURNED_ON_TRAIN)
	elif not returned and box_state == BoxState.RETURNED_ON_TRAIN:
		_set_box_state(BoxState.OPEN_EMPTY)


func _set_box_state(new_state: BoxState) -> void:
	if box_state == new_state:
		return
	box_state = new_state
	box_state_changed.emit(self, new_state)


func has_fresh_fuel_rod() -> bool:
	return box_state == BoxState.SEALED_FULL or box_state == BoxState.OPEN_FULL


func is_lid_sealed() -> bool:
	return box_state == BoxState.SEALED_FULL


func get_fork_pocket_world_poses() -> Array[Transform3D]:
	var poses: Array[Transform3D] = []
	for z_off: float in FORK_POCKET_Z_OFFSETS:
		poses.append(global_transform * Transform3D(Basis.IDENTITY, Vector3(0.0, FORK_POCKET_CENTER_Y, z_off)))
	return poses


func get_fresh_rod_grapple_world_pos() -> Vector3:
	if is_instance_valid(_fuel_rod_node):
		return _fuel_rod_node.global_transform * Vector3(0.0, 0.0, 1.75)
	return global_transform * Vector3(0.0, 0.44, 1.75)


func get_collision_proxy_count() -> int:
	return _proxy_count


func get_detached_bodies() -> Array[RigidBody3D]:
	return _detached_bodies


func cleanup_detached_bodies() -> void:
	for rb: RigidBody3D in _detached_bodies:
		if is_instance_valid(rb):
			var p: Node = rb.get_parent()
			if p != null:
				p.remove_child(rb)
			rb.queue_free()
	_detached_bodies.clear()
