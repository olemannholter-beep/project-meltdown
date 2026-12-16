class_name ReactorRailTrain3D
extends Node3D

## Coupled 1984 Soviet Cargo Train Consist (TGM4-084 Shunter + 2 TVS Rail Flatcars + 4 FuelPalletBox3D Crates).
## Operates along ReactorHall3D's North Rail Spur (X = -9.50m, curving -X inside Z = -152..-181m tunnel).
## Features:
##   - AnimatableBody3D consist (sync_to_physics = true) with analytical Jolt BoxShape3D proxies (trimesh = 0).
##   - Retractable East (+X) side chocks locking crates during transit & retracting when DOCKED so Phase 3's
##     forklift slides tines directly into the crates' open 0.26m x 0.14m fork pockets.
##   - Poly Haven API CC0 PBR + weathered Soviet enamel/metal shaders.
##   - Freesound CC0 48 kHz mono spatial audio (diesel idle/throttle, horn, rail-joint clacks, air-brake hiss)
##     strictly gated against headless/Dummy drivers and cleaned up in _exit_tree().

enum TrainState {
	ABSENT_IN_TUNNEL,
	DOORS_OPENING,
	ARRIVING,
	DOCKED,
	DEPARTING,
	DOORS_CLOSING,
}

signal train_state_changed(new_state: TrainState)
signal train_docked(train: ReactorRailTrain3D)
signal train_departed_to_tunnel(train: ReactorRailTrain3D)

const PATH_TGM4_GLB: String = "res://assets/models/reactor_hall/soviet_tgm4_shunter_locomotive.glb"
const PATH_FLATCAR_GLB: String = "res://assets/models/reactor_hall/soviet_rail_flatcar_tvs.glb"

const PATH_GREEN_DIFF: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_diff_2k.png"
const PATH_GREEN_NOR: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_nor_gl_2k.png"
const PATH_GREEN_ARM: String = "res://assets/materials/polyhaven/green_metal_rust/green_metal_rust_arm_2k.png"
const PATH_RUSTY_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_diff_2k.png"
const PATH_RUSTY_NOR: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_nor_gl_2k.png"
const PATH_RUSTY_ARM: String = "res://assets/materials/polyhaven/rusty_metal_sheet/rusty_metal_sheet_arm_2k.png"
const PATH_PLATE_DIFF: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_diff_2k.png"
const PATH_PLATE_NOR: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_nor_gl_2k.png"
const PATH_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate/metal_plate_arm_2k.png"
const PATH_OAK_DIFF: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_diff_2k.png"
const PATH_OAK_NOR: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_nor_gl_2k.png"
const PATH_OAK_ARM: String = "res://assets/materials/polyhaven/weathered_brown_planks/weathered_brown_planks_arm_2k.png"
const PATH_ENAMEL_SHADER: String = "res://modules/turbine_hall/shaders/soviet_machinery_enamel.gdshader"
const PATH_WEATHERED_SHADER: String = "res://modules/turbine_hall/shaders/weathered_industrial_metal.gdshader"
const PATH_KREMLIN_FONT: String = "res://assets/fonts/kremlin.ttf"

const PATH_DIESEL_IDLE: String = "res://assets/audio/reactor/tgm4_diesel_idle_loop.wav"
const PATH_DIESEL_THROTTLE: String = "res://assets/audio/reactor/tgm4_diesel_throttle_loop.wav"
const PATHS_HORN: Array[String] = [
	"res://assets/audio/reactor/tgm4_loco_horn_v1.wav",
	"res://assets/audio/reactor/tgm4_loco_horn_v2.wav",
]
const PATHS_CLACK: Array[String] = [
	"res://assets/audio/reactor/rail_joint_clack_v1.wav",
	"res://assets/audio/reactor/rail_joint_clack_v2.wav",
	"res://assets/audio/reactor/rail_joint_clack_v3.wav",
]
const PATHS_AIR_BRAKE: Array[String] = [
	"res://assets/audio/reactor/train_air_brake_hiss_v1.wav",
	"res://assets/audio/reactor/train_air_brake_hiss_v2.wav",
]

const RAIL_TRACK_CX: float = -9.50
const TUNNEL_Z_START: float = -126.00
const TUNNEL_Z_CURVE_START: float = -152.00
const TUNNEL_Z_END: float = -181.00

const OFFSET_TGM4: float = 0.0
const OFFSET_FLATCAR_1: float = -11.45
const OFFSET_FLATCAR_2: float = -21.97

const DOCKED_LEAD_Z: float = -90.50
const TUNNEL_PARK_LEAD_Z: float = -153.20
const TRAIN_MAX_SPEED_MPS: float = 6.8
const FLATCAR_DECK_Y: float = 0.880
const BAY_LOCAL_ZS: Array[float] = [2.15, -2.15]

var state: TrainState = TrainState.ABSENT_IN_TUNNEL
var _reactor_hall: ReactorHall3D = null
var _lead_z: float = TUNNEL_PARK_LEAD_Z
var _current_speed_mps: float = 0.0
var _clack_dist_acc: float = 0.0
var _chocks_locked: bool = true
var _chock_tween: Tween = null
var _brake_hiss_played_for_stop: bool = false
var _pending_unlock_frames: int = 0
var _proxy_count: int = 0

var _tgm4_body: AnimatableBody3D = null
var _flatcars: Array[AnimatableBody3D] = []
var _chock_nodes: Array[Dictionary] = []
var _crate_bay_locks: Dictionary = {}  # crate_instance_id -> {"flatcar_idx": int, "bay_z": float}
var _crates: Array[FuelPalletBox3D] = []
var _crates_root: Node3D = null
var _mats: Dictionary = {}

var _headlight_spots: Array[SpotLight3D] = []
var _exhaust_particles: GPUParticles3D = null
var _exhaust_proc_mat: ParticleProcessMaterial = null
var _exhaust_quad: QuadMesh = null
var _exhaust_mat: StandardMaterial3D = null
var _exhaust_tex: GradientTexture2D = null

var _diesel_idle_player: AudioStreamPlayer3D = null
var _diesel_throttle_player: AudioStreamPlayer3D = null
var _horn_player: AudioStreamPlayer3D = null
var _clack_player: AudioStreamPlayer3D = null
var _brake_player: AudioStreamPlayer3D = null
var _horn_streams: Array[AudioStream] = []
var _clack_streams: Array[AudioStream] = []
var _brake_streams: Array[AudioStream] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(p_reactor_hall: ReactorHall3D, p_crates_parent: Node3D = null) -> void:
	_reactor_hall = p_reactor_hall
	_crates_root = p_crates_parent if p_crates_parent != null else self


func _ready() -> void:
	_rng.randomize()
	_init_pbr_materials()
	_build_consist_vehicles()
	_setup_audio()
	_spawn_initial_cargo_crates()
	qa_set_docked_immediate(false)


func _exit_tree() -> void:
	if _chock_tween != null and _chock_tween.is_valid():
		_chock_tween.kill()
	_chock_tween = null

	for asp: AudioStreamPlayer3D in [_diesel_idle_player, _diesel_throttle_player, _horn_player, _clack_player, _brake_player]:
		if is_instance_valid(asp):
			asp.stop()
			asp.stream = null
	_diesel_idle_player = null
	_diesel_throttle_player = null
	_horn_player = null
	_clack_player = null
	_brake_player = null
	_horn_streams.clear()
	_clack_streams.clear()
	_brake_streams.clear()

	if is_instance_valid(_exhaust_particles):
		_exhaust_particles.emitting = false
		_exhaust_particles.process_material = null
		_exhaust_particles.draw_pass_1 = null
	_exhaust_particles = null
	_exhaust_proc_mat = null
	if _exhaust_quad != null:
		_exhaust_quad.material = null
	_exhaust_quad = null
	if _exhaust_mat != null:
		_exhaust_mat.albedo_texture = null
	_exhaust_mat = null
	_exhaust_tex = null

	for c: FuelPalletBox3D in _crates:
		if is_instance_valid(c):
			c.cleanup_detached_bodies()
	_crates.clear()
	_crate_bay_locks.clear()
	_flatcars.clear()
	_chock_nodes.clear()
	_headlight_spots.clear()
	for k: Variant in _mats.keys():
		var mv: Variant = _mats[k]
		if mv is StandardMaterial3D:
			var sm: StandardMaterial3D = mv as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
		elif mv is ShaderMaterial:
			var sh: ShaderMaterial = mv as ShaderMaterial
			sh.set_shader_parameter("albedo_tex", null)
			sh.set_shader_parameter("normal_tex", null)
			sh.set_shader_parameter("arm_tex", null)
			sh.set_shader_parameter("rust_albedo_tex", null)
	_mats.clear()
	_tgm4_body = null
	_reactor_hall = null
	_crates_root = null


func _init_pbr_materials() -> void:
	for k: Variant in _mats.keys():
		var mv: Variant = _mats[k]
		if mv is StandardMaterial3D:
			var sm: StandardMaterial3D = mv as StandardMaterial3D
			sm.albedo_texture = null
			sm.normal_texture = null
			sm.ao_texture = null
			sm.roughness_texture = null
		elif mv is ShaderMaterial:
			var sh: ShaderMaterial = mv as ShaderMaterial
			sh.set_shader_parameter("albedo_tex", null)
			sh.set_shader_parameter("normal_tex", null)
			sh.set_shader_parameter("arm_tex", null)
			sh.set_shader_parameter("rust_albedo_tex", null)
	_mats.clear()
	var sh_enamel: Shader = load(PATH_ENAMEL_SHADER) as Shader if ResourceLoader.exists(PATH_ENAMEL_SHADER) else null
	var sh_weath: Shader = load(PATH_WEATHERED_SHADER) as Shader if ResourceLoader.exists(PATH_WEATHERED_SHADER) else null
	var green_diff: Texture2D = load(PATH_GREEN_DIFF) as Texture2D if ResourceLoader.exists(PATH_GREEN_DIFF) else null
	var green_nor: Texture2D = load(PATH_GREEN_NOR) as Texture2D if ResourceLoader.exists(PATH_GREEN_NOR) else null
	var green_arm: Texture2D = load(PATH_GREEN_ARM) as Texture2D if ResourceLoader.exists(PATH_GREEN_ARM) else null
	var rusty_diff: Texture2D = load(PATH_RUSTY_DIFF) as Texture2D if ResourceLoader.exists(PATH_RUSTY_DIFF) else null
	var rusty_nor: Texture2D = load(PATH_RUSTY_NOR) as Texture2D if ResourceLoader.exists(PATH_RUSTY_NOR) else null
	var rusty_arm: Texture2D = load(PATH_RUSTY_ARM) as Texture2D if ResourceLoader.exists(PATH_RUSTY_ARM) else null
	var plate_diff: Texture2D = load(PATH_PLATE_DIFF) as Texture2D if ResourceLoader.exists(PATH_PLATE_DIFF) else null
	var plate_nor: Texture2D = load(PATH_PLATE_NOR) as Texture2D if ResourceLoader.exists(PATH_PLATE_NOR) else null
	var plate_arm: Texture2D = load(PATH_PLATE_ARM) as Texture2D if ResourceLoader.exists(PATH_PLATE_ARM) else null

	if sh_enamel != null and green_diff != null:
		var olive: ShaderMaterial = ShaderMaterial.new()
		olive.shader = sh_enamel
		olive.set_shader_parameter("enamel_color", Color("#2f463a"))
		olive.set_shader_parameter("base_roughness", 0.42)
		olive.set_shader_parameter("base_metallic", 0.24)
		olive.set_shader_parameter("rust_patch_amount", 0.52)
		olive.set_shader_parameter("chip_amount", 0.58)
		olive.set_shader_parameter("oil_strength", 0.66)
		olive.set_shader_parameter("uv_scale", 0.75)
		olive.set_shader_parameter("albedo_tex", green_diff)
		olive.set_shader_parameter("normal_tex", green_nor)
		olive.set_shader_parameter("arm_tex", green_arm)
		olive.set_shader_parameter("rust_albedo_tex", rusty_diff)
		_mats["olive"] = olive

		var red: ShaderMaterial = ShaderMaterial.new()
		red.shader = sh_enamel
		red.set_shader_parameter("enamel_color", Color("#762018"))
		red.set_shader_parameter("base_roughness", 0.46)
		red.set_shader_parameter("base_metallic", 0.20)
		red.set_shader_parameter("rust_patch_amount", 0.60)
		red.set_shader_parameter("chip_amount", 0.68)
		red.set_shader_parameter("oil_strength", 0.68)
		red.set_shader_parameter("uv_scale", 0.85)
		red.set_shader_parameter("albedo_tex", green_diff)
		red.set_shader_parameter("normal_tex", green_nor)
		red.set_shader_parameter("arm_tex", green_arm)
		red.set_shader_parameter("rust_albedo_tex", rusty_diff)
		_mats["red"] = red

	if sh_weath != null and rusty_diff != null:
		var dark_st: ShaderMaterial = ShaderMaterial.new()
		dark_st.shader = sh_weath
		dark_st.set_shader_parameter("wear_mode", 3)
		dark_st.set_shader_parameter("base_color", Color("#262b30"))
		dark_st.set_shader_parameter("secondary_color", Color("#522412"))
		dark_st.set_shader_parameter("uv_scale", 0.90)
		dark_st.set_shader_parameter("normal_strength", 1.45)
		dark_st.set_shader_parameter("base_roughness", 0.48)
		dark_st.set_shader_parameter("base_metallic", 0.80)
		dark_st.set_shader_parameter("wear_amount", 0.74)
		dark_st.set_shader_parameter("albedo_tex", rusty_diff)
		dark_st.set_shader_parameter("normal_tex", rusty_nor)
		dark_st.set_shader_parameter("arm_tex", rusty_arm)
		_mats["dark"] = dark_st

		var iron_st: ShaderMaterial = ShaderMaterial.new()
		iron_st.shader = sh_weath
		iron_st.set_shader_parameter("wear_mode", 3)
		iron_st.set_shader_parameter("base_color", Color("#42474d"))
		iron_st.set_shader_parameter("secondary_color", Color("#642b14"))
		iron_st.set_shader_parameter("uv_scale", 1.15)
		iron_st.set_shader_parameter("normal_strength", 1.55)
		iron_st.set_shader_parameter("base_roughness", 0.50)
		iron_st.set_shader_parameter("base_metallic", 0.74)
		iron_st.set_shader_parameter("wear_amount", 0.76)
		iron_st.set_shader_parameter("kickplate_y_max", -1.0)
		iron_st.set_shader_parameter("albedo_tex", rusty_diff)
		iron_st.set_shader_parameter("normal_tex", rusty_nor)
		iron_st.set_shader_parameter("arm_tex", rusty_arm)
		_mats["iron"] = iron_st

		var yel: ShaderMaterial = ShaderMaterial.new()
		yel.shader = sh_weath
		yel.set_shader_parameter("wear_mode", 0)
		yel.set_shader_parameter("base_color", Color("#e09814"))
		yel.set_shader_parameter("secondary_color", Color("#341b12"))
		yel.set_shader_parameter("uv_scale", 0.85)
		yel.set_shader_parameter("normal_strength", 0.95)
		yel.set_shader_parameter("base_roughness", 0.46)
		yel.set_shader_parameter("base_metallic", 0.14)
		yel.set_shader_parameter("wear_amount", 0.28)
		yel.set_shader_parameter("kickplate_y_max", -1.0)
		yel.set_shader_parameter("albedo_tex", plate_diff if plate_diff != null else rusty_diff)
		yel.set_shader_parameter("normal_tex", plate_nor if plate_nor != null else rusty_nor)
		yel.set_shader_parameter("arm_tex", plate_arm if plate_arm != null else rusty_arm)
		_mats["yellow"] = yel

	# Flatcar Weathered Oak Deck (Poly Haven weathered_brown_planks 2K CC0 PBR)
	var oak_mat: StandardMaterial3D = StandardMaterial3D.new()
	oak_mat.albedo_color = Color("#8f7359")
	if ResourceLoader.exists(PATH_OAK_DIFF):
		oak_mat.albedo_texture = load(PATH_OAK_DIFF) as Texture2D
	if ResourceLoader.exists(PATH_OAK_NOR):
		oak_mat.normal_enabled = true
		oak_mat.normal_texture = load(PATH_OAK_NOR) as Texture2D
		oak_mat.normal_scale = 1.05
	if ResourceLoader.exists(PATH_OAK_ARM):
		var oak_arm: Texture2D = load(PATH_OAK_ARM) as Texture2D
		if oak_arm != null:
			oak_mat.ao_enabled = true
			oak_mat.ao_texture = oak_arm
			oak_mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			oak_mat.roughness_texture = oak_arm
			oak_mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	oak_mat.roughness = 0.88
	oak_mat.metallic = 0.02
	oak_mat.uv1_scale = Vector3(0.40, 0.40, 0.40)
	_mats["oak"] = oak_mat

	var stainless_mat: StandardMaterial3D = StandardMaterial3D.new()
	stainless_mat.albedo_color = Color("#858f96")
	if plate_diff != null:
		stainless_mat.albedo_texture = plate_diff
	if plate_nor != null:
		stainless_mat.normal_enabled = true
		stainless_mat.normal_texture = plate_nor
		stainless_mat.normal_scale = 0.55
	if plate_arm != null:
		stainless_mat.roughness_texture = plate_arm
		stainless_mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	stainless_mat.metallic = 0.88
	stainless_mat.roughness = 0.28
	_mats["stainless"] = stainless_mat

	var brass_mat: StandardMaterial3D = StandardMaterial3D.new()
	brass_mat.albedo_color = Color("#9b7934")
	brass_mat.metallic = 0.88
	brass_mat.roughness = 0.32
	_mats["brass"] = brass_mat

	var rubber_mat: StandardMaterial3D = StandardMaterial3D.new()
	rubber_mat.albedo_color = Color("#121314")
	rubber_mat.roughness = 0.86
	_mats["rubber"] = rubber_mat

	var glass_mat: StandardMaterial3D = StandardMaterial3D.new()
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.albedo_color = Color(0.14, 0.22, 0.19, 0.28)
	glass_mat.roughness = 0.12
	glass_mat.metallic = 0.10
	_mats["glass"] = glass_mat

	var bulb_mat: StandardMaterial3D = StandardMaterial3D.new()
	bulb_mat.albedo_color = Color("#ffcf80")
	bulb_mat.roughness = 0.18
	bulb_mat.emission_enabled = true
	bulb_mat.emission = Color("#ffb84c")
	bulb_mat.emission_energy_multiplier = 3.2
	_mats["bulb"] = bulb_mat

	var plaque_mat: StandardMaterial3D = StandardMaterial3D.new()
	plaque_mat.albedo_color = Color("#141716")
	plaque_mat.metallic = 0.56
	plaque_mat.roughness = 0.52
	_mats["plaque"] = plaque_mat


func _apply_pbr_overrides_recursive(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var sm: Material = mi.mesh.surface_get_material(si)
				if sm != null:
					var mn: String = sm.resource_name.to_lower()
					mi.set_surface_override_material(si, _resolve_train_mat(mn))
	for ch: Node in node.get_children():
		_apply_pbr_overrides_recursive(ch)


func _resolve_train_mat(mn: String) -> Material:
	if mn.contains("olive"):
		return _mats.get("olive") as Material
	if mn.contains("red"):
		return _mats.get("red") as Material
	if mn.contains("yellow"):
		return _mats.get("yellow") as Material
	if mn.contains("oak"):
		return _mats.get("oak") as Material
	if mn.contains("cast_iron") or mn.contains("iron"):
		return _mats.get("iron") as Material
	if mn.contains("stainless"):
		return _mats.get("stainless") as Material
	if mn.contains("brass"):
		return _mats.get("brass") as Material
	if mn.contains("rubber"):
		return _mats.get("rubber") as Material
	if mn.contains("glass"):
		return _mats.get("glass") as Material
	if mn.contains("bulb"):
		return _mats.get("bulb") as Material
	if mn.contains("plaque"):
		return _mats.get("plaque") as Material
	return _mats.get("dark") as Material


func _build_consist_vehicles() -> void:
	_proxy_count = 0
	_flatcars.clear()
	_chock_nodes.clear()
	_headlight_spots.clear()

	# 1. TGM4-084 Soviet Diesel Shunter Locomotive (AnimatableBody3D, sync_to_physics = true)
	_tgm4_body = AnimatableBody3D.new()
	_tgm4_body.name = "TGM4_Shunter"
	_tgm4_body.sync_to_physics = true
	_tgm4_body.collision_layer = 1
	_tgm4_body.collision_mask = 1
	add_child(_tgm4_body)

	if ResourceLoader.exists(PATH_TGM4_GLB):
		var ps_loco: PackedScene = load(PATH_TGM4_GLB) as PackedScene
		if ps_loco != null:
			var loco_vis: Node3D = ps_loco.instantiate() as Node3D
			loco_vis.name = "TGM4_CAD"
			_tgm4_body.add_child(loco_vis)
			_apply_pbr_overrides_recursive(loco_vis)

	# Analytical Jolt proxies for TGM4-084 (trimesh = 0)
	_add_anim_box_proxy(_tgm4_body, "LocoFrameProxy", Vector3(2.86, 0.90, 11.60), Vector3(0.0, 0.75, 0.0))
	_add_anim_box_proxy(_tgm4_body, "LocoHoodProxy", Vector3(1.94, 1.92, 5.90), Vector3(0.0, 2.12, 1.90))
	_add_anim_box_proxy(_tgm4_body, "LocoCabProxy", Vector3(2.74, 2.66, 2.75), Vector3(0.0, 2.50, -2.38))
	_add_anim_box_proxy(_tgm4_body, "LocoRearHoodProxy", Vector3(1.94, 1.60, 1.60), Vector3(0.0, 1.96, -4.49))

	# Stamped Kremlin plaques ("ТГМ4-084") mounted flush on hood, cab & nose backing plates
	var kfont: Font = load(PATH_KREMLIN_FONT) as Font if ResourceLoader.exists(PATH_KREMLIN_FONT) else null
	for sx: float in [-1.0, 1.0]:
		_add_flush_label(_tgm4_body, "LocoHoodSign_%s" % ("E" if sx > 0.0 else "W"), Vector3(sx * 1.016, 1.98, 2.75), Vector3(0.0, 90.0 * sx, 0.0), "ТГМ4-084", Color("#e6dec3"), kfont, 0.0022)
		_add_flush_label(_tgm4_body, "LocoCabSign_%s" % ("E" if sx > 0.0 else "W"), Vector3(sx * 1.374, 2.02, -2.02), Vector3(0.0, 90.0 * sx, 0.0), "ТГМ4-084", Color("#ffb000"), kfont, 0.0024)
	_add_flush_label(_tgm4_body, "LocoNoseSign", Vector3(0.0, 2.62, 4.918), Vector3.ZERO, "ТГМ4-084", Color("#e6dec3"), kfont, 0.0018)

	# Twin warm tungsten SpotLight3D headlamps on front nose (+Z) angled onto steel rails ahead
	for lx: float in [-0.90, 0.90]:
		var hl: SpotLight3D = SpotLight3D.new()
		hl.name = "TGM4Headlamp_%s" % ("E" if lx > 0.0 else "W")
		var hl_pos: Vector3 = Vector3(lx, 1.32, 5.82)
		var hl_aim: Vector3 = Vector3(lx * 0.80, 0.05, 19.50)
		hl.position = hl_pos
		hl.basis = Basis.looking_at((hl_aim - hl_pos).normalized(), Vector3.UP)
		hl.light_color = Color("#ffcf86")
		hl.light_energy = 24.0
		hl.spot_range = 28.0
		hl.spot_angle = 48.0
		hl.spot_attenuation = 1.10
		hl.shadow_enabled = false
		hl.light_volumetric_fog_energy = 1.65
		hl.distance_fade_enabled = false
		_tgm4_body.add_child(hl)
		_headlight_spots.append(hl)

	_build_exhaust_particles()

	# 2. Two Coupled TVS Rail Flatcars (AnimatableBody3D, sync_to_physics = true)
	var ps_flat: PackedScene = load(PATH_FLATCAR_GLB) as PackedScene if ResourceLoader.exists(PATH_FLATCAR_GLB) else null
	for fi: int in range(2):
		var fc: AnimatableBody3D = AnimatableBody3D.new()
		fc.name = "Flatcar_%d" % (fi + 1)
		fc.sync_to_physics = true
		fc.collision_layer = 1
		fc.collision_mask = 1
		var fc_phys: PhysicsMaterial = PhysicsMaterial.new()
		fc_phys.friction = 0.82
		fc_phys.bounce = 0.02
		fc.physics_material_override = fc_phys
		add_child(fc)
		_flatcars.append(fc)

		if ps_flat != null:
			var fc_vis: Node3D = ps_flat.instantiate() as Node3D
			fc_vis.name = "Flatcar_%d_CAD" % (fi + 1)
			fc.add_child(fc_vis)
			_apply_pbr_overrides_recursive(fc_vis)

		# Analytical flat deck & backstop proxies (top of deck flush at Y = 0.880m!)
		_add_anim_box_proxy(fc, "FlatcarDeckProxy", Vector3(2.68, 0.88, 9.60), Vector3(0.0, 0.44, 0.0))
		for bi: int in range(BAY_LOCAL_ZS.size()):
			var bz: float = BAY_LOCAL_ZS[bi]
			_add_anim_box_proxy(fc, "CradleWestStopProxy_%d" % bi, Vector3(0.08, 0.14, 3.84), Vector3(-0.64, 0.95, bz))
			for sz: float in [-1.0, 1.0]:
				_add_anim_box_proxy(fc, "CradleEndGuideProxy_%d_%d" % [bi, int(sz)], Vector3(1.22, 0.08, 0.08), Vector3(-0.02, 0.92, bz + sz * 1.98))

			# Retractable East (+X) side chock bar locking crates during rail transit
			var chock_root: Node3D = Node3D.new()
			chock_root.name = "RetractableEastChock_%d_%d" % [fi + 1, bi]
			chock_root.position = Vector3(0.62, 0.925, bz)
			fc.add_child(chock_root)

			var chock_mi: MeshInstance3D = MeshInstance3D.new()
			chock_mi.name = "ChockBarMesh"
			var cbm: BoxMesh = BoxMesh.new()
			cbm.size = Vector3(0.075, 0.085, 1.75)
			chock_mi.mesh = cbm
			chock_mi.material_override = _mats.get("yellow") as Material
			chock_root.add_child(chock_mi)

			var chock_cs: CollisionShape3D = CollisionShape3D.new()
			chock_cs.name = "ChockBarProxy"
			var cbs: BoxShape3D = BoxShape3D.new()
			cbs.size = Vector3(0.08, 0.095, 1.75)
			chock_cs.shape = cbs
			chock_cs.position = Vector3(0.62, 0.925, bz)
			fc.add_child(chock_cs)
			_proxy_count += 1

			_chock_nodes.append({
				"visual": chock_root,
				"collider": chock_cs,
				"bay_z": bz,
			})

		for sx: float in [-1.0, 1.0]:
			_add_flush_label(fc, "FlatcarPlaque_%d_%s" % [fi + 1, "E" if sx > 0.0 else "W"], Vector3(sx * 1.335, 0.72, 0.0), Vector3(0.0, 90.0 * sx, 0.0), "ПЛ-84-%02d" % (fi + 1), Color("#e6dec3"), kfont, 0.0018)


func _build_exhaust_particles() -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	grad.colors = PackedColorArray([
		Color(0.32, 0.34, 0.36, 0.28),
		Color(0.28, 0.30, 0.32, 0.14),
		Color(0.24, 0.26, 0.28, 0.0),
	])
	_exhaust_tex = GradientTexture2D.new()
	_exhaust_tex.width = 64
	_exhaust_tex.height = 64
	_exhaust_tex.fill = GradientTexture2D.FILL_RADIAL
	_exhaust_tex.fill_from = Vector2(0.5, 0.5)
	_exhaust_tex.fill_to = Vector2(0.5, 0.0)
	_exhaust_tex.gradient = grad

	_exhaust_mat = StandardMaterial3D.new()
	_exhaust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_exhaust_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_exhaust_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	_exhaust_mat.albedo_color = Color(0.55, 0.58, 0.60, 0.45)
	_exhaust_mat.albedo_texture = _exhaust_tex
	_exhaust_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES

	_exhaust_quad = QuadMesh.new()
	_exhaust_quad.size = Vector2(0.55, 0.55)
	_exhaust_quad.material = _exhaust_mat

	_exhaust_proc_mat = ParticleProcessMaterial.new()
	_exhaust_proc_mat.direction = Vector3(0.0, 1.0, -0.20)
	_exhaust_proc_mat.spread = 16.0
	_exhaust_proc_mat.initial_velocity_min = 1.2
	_exhaust_proc_mat.initial_velocity_max = 2.2
	_exhaust_proc_mat.gravity = Vector3(0.0, 0.35, 0.0)
	_exhaust_proc_mat.scale_min = 0.70
	_exhaust_proc_mat.scale_max = 2.10

	_exhaust_particles = GPUParticles3D.new()
	_exhaust_particles.name = "TGM4DieselExhaust"
	_exhaust_particles.position = Vector3(0.0, 3.98, -0.78)
	_exhaust_particles.amount = 20
	_exhaust_particles.lifetime = 1.9
	_exhaust_particles.process_material = _exhaust_proc_mat
	_exhaust_particles.draw_pass_1 = _exhaust_quad
	_exhaust_particles.emitting = false
	_tgm4_body.add_child(_exhaust_particles)


func _add_anim_box_proxy(body: AnimatableBody3D, p_name: String, sz: Vector3, pos: Vector3) -> CollisionShape3D:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = pos
	body.add_child(cs)
	_proxy_count += 1
	return cs


func _add_flush_label(parent: Node3D, l_name: String, pos: Vector3, rot_deg: Vector3, text_str: String, col: Color, font_res: Font, p_sz: float) -> void:
	var lbl: Label3D = Label3D.new()
	lbl.name = l_name
	lbl.text = text_str
	if font_res != null:
		lbl.font = font_res
	lbl.font_size = 56
	lbl.pixel_size = p_sz
	lbl.shaded = true
	lbl.modulate = col
	lbl.outline_size = 2
	lbl.outline_modulate = Color("#0c0d0c")
	lbl.position = pos
	lbl.rotation_degrees = rot_deg
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(lbl)


func _setup_audio() -> void:
	var bus_name: StringName = &"ReactorHallReverb" if AudioServer.get_bus_index(&"ReactorHallReverb") != -1 else &"Master"
	if _tgm4_body == null:
		return

	_diesel_idle_player = _make_spatial_player("TGM4DieselIdle3D", Vector3(0.0, 2.0, 1.5), -9.0, 4.0, 32.0, bus_name)
	if ResourceLoader.exists(PATH_DIESEL_IDLE):
		var st_idle: AudioStream = load(PATH_DIESEL_IDLE) as AudioStream
		if st_idle is AudioStreamWAV:
			(st_idle as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		_diesel_idle_player.stream = st_idle

	_diesel_throttle_player = _make_spatial_player("TGM4DieselThrottle3D", Vector3(0.0, 2.0, 1.5), -60.0, 4.5, 36.0, bus_name)
	if ResourceLoader.exists(PATH_DIESEL_THROTTLE):
		var st_thr: AudioStream = load(PATH_DIESEL_THROTTLE) as AudioStream
		if st_thr is AudioStreamWAV:
			(st_thr as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
		_diesel_throttle_player.stream = st_thr

	_horn_player = _make_spatial_player("TGM4Horn3D", Vector3(0.0, 3.95, -1.2), -2.0, 6.0, 56.0, bus_name)
	_clack_player = _make_spatial_player("RailJointClack3D", Vector3(0.0, 0.35, -8.0), -6.5, 4.0, 34.0, bus_name)
	_brake_player = _make_spatial_player("AirBrakeHiss3D", Vector3(0.0, 0.75, -5.0), -5.0, 3.8, 30.0, bus_name)

	_horn_streams = _load_stream_list(PATHS_HORN)
	_clack_streams = _load_stream_list(PATHS_CLACK)
	_brake_streams = _load_stream_list(PATHS_AIR_BRAKE)


func _make_spatial_player(p_name: String, pos: Vector3, vol_db: float, u_sz: float, m_dist: float, bus_name: StringName) -> AudioStreamPlayer3D:
	var p: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	p.name = p_name
	p.position = pos
	p.volume_db = vol_db
	p.unit_size = u_sz
	p.max_distance = m_dist
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_SQUARE_DISTANCE
	p.bus = bus_name
	_tgm4_body.add_child(p)
	return p


func _load_stream_list(paths: Array[String]) -> Array[AudioStream]:
	var out: Array[AudioStream] = []
	for p: String in paths:
		if ResourceLoader.exists(p):
			var st: AudioStream = load(p) as AudioStream
			if st != null:
				out.append(st)
	return out


func _play_one_shot(player: AudioStreamPlayer3D, streams: Array[AudioStream], vol_db: float = -4.0) -> void:
	if Engine.is_editor_hint() or not TurbineHallAudioRig3D.is_audio_playback_supported():
		return
	if streams.is_empty() or not is_instance_valid(player) or not player.is_inside_tree():
		return
	player.stream = streams[_rng.randi_range(0, streams.size() - 1)]
	player.volume_db = vol_db
	player.pitch_scale = _rng.randf_range(0.95, 1.05)
	player.play()


func _spawn_initial_cargo_crates() -> void:
	for c: FuelPalletBox3D in _crates:
		if is_instance_valid(c):
			c.cleanup_detached_bodies()
			c.queue_free()
	_crates.clear()
	_crate_bay_locks.clear()

	var crate_idx: int = 0
	for fi: int in range(_flatcars.size()):
		var fc: AnimatableBody3D = _flatcars[fi]
		for bi: int in range(BAY_LOCAL_ZS.size()):
			crate_idx += 1
			var crate: FuelPalletBox3D = FuelPalletBox3D.new()
			crate.name = "FuelPalletBox_%d" % crate_idx
			crate.crate_serial_id = "ТВС-2М №084-%d" % crate_idx
			var spawn_parent: Node3D = _crates_root if is_instance_valid(_crates_root) else self
			spawn_parent.add_child(crate)
			_crates.append(crate)
			_lock_crate_to_bay(crate, fi, BAY_LOCAL_ZS[bi])


func _lock_crate_to_bay(crate: FuelPalletBox3D, flatcar_idx: int, bay_z: float) -> void:
	if not is_instance_valid(crate):
		return
	crate.freeze = true
	crate.linear_velocity = Vector3.ZERO
	crate.angular_velocity = Vector3.ZERO
	_crate_bay_locks[crate.get_instance_id()] = {
		"flatcar_idx": flatcar_idx,
		"bay_z": bay_z,
	}


func _unlock_all_crates_for_docked_unloading() -> void:
	_crate_bay_locks.clear()
	for crate: FuelPalletBox3D in _crates:
		if is_instance_valid(crate):
			crate.freeze = false
			crate.sleeping = false


func _detect_and_lock_returned_empty_crates() -> int:
	var returned_count: int = 0
	for fi: int in range(_flatcars.size()):
		var fc: AnimatableBody3D = _flatcars[fi]
		if not is_instance_valid(fc):
			continue
		var fc_inv: Transform3D = fc.global_transform.affine_inverse()
		for bz: float in BAY_LOCAL_ZS:
			var bay_occupied: bool = false
			for crate: FuelPalletBox3D in _crates:
				if not is_instance_valid(crate):
					continue
				var cid: int = crate.get_instance_id()
				if _crate_bay_locks.has(cid):
					continue
				var local_pos: Vector3 = fc_inv * crate.global_position
				if absf(local_pos.x) <= 0.78 and absf(local_pos.z - bz) <= 1.25 and absf(local_pos.y - FLATCAR_DECK_Y) <= 0.55:
					if crate.box_state == FuelPalletBox3D.BoxState.OPEN_EMPTY or crate.box_state == FuelPalletBox3D.BoxState.RETURNED_ON_TRAIN:
						crate.set_returned_on_train(true)
						returned_count += 1
					_lock_crate_to_bay(crate, fi, bz)
					bay_occupied = true
					break
			if bay_occupied:
				continue
	return returned_count


func _track_center_x(z_local: float) -> float:
	if z_local >= TUNNEL_Z_CURVE_START:
		return RAIL_TRACK_CX
	var span: float = maxf(TUNNEL_Z_CURVE_START - TUNNEL_Z_END, 1.0)
	var t: float = clampf((TUNNEL_Z_CURVE_START - z_local) / span, 0.0, 1.0)
	return RAIL_TRACK_CX - 6.50 * t * t


func _track_yaw_rad(z_local: float) -> float:
	if z_local >= TUNNEL_Z_CURVE_START:
		return 0.0
	var span: float = maxf(TUNNEL_Z_CURVE_START - TUNNEL_Z_END, 1.0)
	var t: float = clampf((TUNNEL_Z_CURVE_START - z_local) / span, 0.0, 1.0)
	return atan2(13.0 * t / span, 1.0)


func _track_transform_at(z_local: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, _track_yaw_rad(z_local)), Vector3(_track_center_x(z_local), 0.0, z_local))


func _apply_consist_transforms() -> void:
	if is_instance_valid(_tgm4_body):
		_tgm4_body.transform = _track_transform_at(_lead_z + OFFSET_TGM4)
	if _flatcars.size() >= 2:
		_flatcars[0].transform = _track_transform_at(_lead_z + OFFSET_FLATCAR_1)
		_flatcars[1].transform = _track_transform_at(_lead_z + OFFSET_FLATCAR_2)

	# Keep locked crates flush on their flatcar bay decks in world coordinates
	for crate: FuelPalletBox3D in _crates:
		if not is_instance_valid(crate):
			continue
		var cid: int = crate.get_instance_id()
		if _crate_bay_locks.has(cid):
			var lock_info: Dictionary = _crate_bay_locks[cid] as Dictionary
			var fi: int = int(lock_info.get("flatcar_idx", 0))
			var bz: float = float(lock_info.get("bay_z", 0.0))
			if fi >= 0 and fi < _flatcars.size() and is_instance_valid(_flatcars[fi]):
				crate.global_transform = _flatcars[fi].global_transform * Transform3D(Basis.IDENTITY, Vector3(0.0, FLATCAR_DECK_Y + 0.002, bz))


func _set_chocks_locked(locked: bool, immediate: bool = false) -> void:
	_chocks_locked = locked
	if _chock_tween != null and _chock_tween.is_valid():
		_chock_tween.kill()
	_chock_tween = null

	var target_y: float = 0.925 if locked else 0.835
	for entry: Dictionary in _chock_nodes:
		var cs: CollisionShape3D = entry.get("collider") as CollisionShape3D
		if is_instance_valid(cs):
			cs.disabled = not locked
			cs.position.y = target_y
		var vis: Node3D = entry.get("visual") as Node3D
		if is_instance_valid(vis):
			if immediate or not is_inside_tree():
				vis.position.y = target_y
	if not immediate and is_inside_tree() and not _chock_nodes.is_empty():
		_chock_tween = create_tween().set_parallel(true).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		for entry: Dictionary in _chock_nodes:
			var vis: Node3D = entry.get("visual") as Node3D
			if is_instance_valid(vis):
				_chock_tween.tween_property(vis, "position:y", target_y, 0.34)


func _set_state_internal(new_state: TrainState) -> void:
	if state == new_state:
		return
	state = new_state
	train_state_changed.emit(new_state)


func _replenish_returned_crates_in_tunnel() -> void:
	for fi: int in range(_flatcars.size()):
		for bi: int in range(BAY_LOCAL_ZS.size()):
			var idx: int = fi * 2 + bi
			if idx >= _crates.size():
				continue
			var old_c: FuelPalletBox3D = _crates[idx]
			var needs_fresh: bool = (not is_instance_valid(old_c)) or old_c.box_state == FuelPalletBox3D.BoxState.RETURNED_ON_TRAIN
			if needs_fresh:
				if is_instance_valid(old_c):
					_crate_bay_locks.erase(old_c.get_instance_id())
					old_c.cleanup_detached_bodies()
					old_c.queue_free()
				var fresh: FuelPalletBox3D = FuelPalletBox3D.new()
				fresh.name = "FuelPalletBox_%d" % (idx + 1)
				fresh.crate_serial_id = "ТВС-2М №084-%d" % (idx + 1)
				var spawn_parent: Node3D = _crates_root if is_instance_valid(_crates_root) else self
				spawn_parent.add_child(fresh)
				_crates[idx] = fresh
				_lock_crate_to_bay(fresh, fi, BAY_LOCAL_ZS[bi])
	_apply_consist_transforms()


func call_train() -> void:
	if state == TrainState.DOCKED or state == TrainState.ARRIVING or state == TrainState.DOORS_OPENING:
		return
	if state == TrainState.ABSENT_IN_TUNNEL:
		_replenish_returned_crates_in_tunnel()
	_brake_hiss_played_for_stop = false
	_set_chocks_locked(true, false)
	_set_state_internal(TrainState.DOORS_OPENING)
	if is_instance_valid(_reactor_hall):
		_reactor_hall.open_rail_blast_doors(false)
		_reactor_hall.set_rail_semaphore_state("ARRIVING")
	_play_one_shot(_horn_player, _horn_streams, -2.5)


func dispatch_train() -> void:
	if state != TrainState.DOCKED:
		return
	var ret_cnt: int = _detect_and_lock_returned_empty_crates()
	_set_chocks_locked(true, false)
	_set_state_internal(TrainState.DEPARTING)
	if is_instance_valid(_reactor_hall):
		_reactor_hall.open_rail_blast_doors(false)
		_reactor_hall.set_rail_semaphore_state("RETURN CRATES" if ret_cnt > 0 else "ARRIVING")
	_play_one_shot(_horn_player, _horn_streams, -2.0)
	_play_one_shot(_brake_player, _brake_streams, -5.5)


func _teleport_consist_without_physics_impulse() -> void:
	if is_instance_valid(_tgm4_body):
		_tgm4_body.sync_to_physics = false
	for fc: AnimatableBody3D in _flatcars:
		if is_instance_valid(fc):
			fc.sync_to_physics = false
	_apply_consist_transforms()
	if is_instance_valid(_tgm4_body):
		_tgm4_body.force_update_transform()
		_tgm4_body.sync_to_physics = true
	for fc: AnimatableBody3D in _flatcars:
		if is_instance_valid(fc):
			fc.force_update_transform()
			fc.sync_to_physics = true
	for crate: FuelPalletBox3D in _crates:
		if is_instance_valid(crate):
			crate.force_update_transform()


func qa_set_docked_immediate(docked: bool) -> void:
	_current_speed_mps = 0.0
	_clack_dist_acc = 0.0
	_brake_hiss_played_for_stop = false
	_pending_unlock_frames = 0
	for fi: int in range(_flatcars.size()):
		for bi: int in range(BAY_LOCAL_ZS.size()):
			var idx: int = fi * 2 + bi
			if idx < _crates.size() and is_instance_valid(_crates[idx]):
				_lock_crate_to_bay(_crates[idx], fi, BAY_LOCAL_ZS[bi])
	if docked:
		_lead_z = DOCKED_LEAD_Z
		_set_chocks_locked(false, true)
		_teleport_consist_without_physics_impulse()
		_pending_unlock_frames = 3
		_set_state_internal(TrainState.DOCKED)
		if is_instance_valid(_reactor_hall):
			_reactor_hall.open_rail_blast_doors(true)
			_reactor_hall.set_rail_semaphore_state("DOCKED")
	else:
		_lead_z = TUNNEL_PARK_LEAD_Z
		_set_chocks_locked(true, true)
		_teleport_consist_without_physics_impulse()
		_set_state_internal(TrainState.ABSENT_IN_TUNNEL)
		if is_instance_valid(_reactor_hall):
			_reactor_hall.close_rail_blast_doors(true)
			_reactor_hall.set_rail_semaphore_state("TUNNEL")
	_sync_lighting_and_audio(0.1)


func qa_set_lead_z_immediate(lead_z_val: float) -> void:
	_current_speed_mps = 0.0
	_pending_unlock_frames = 0
	_lead_z = lead_z_val
	_set_chocks_locked(true, true)
	for fi: int in range(_flatcars.size()):
		for bi: int in range(BAY_LOCAL_ZS.size()):
			var idx: int = fi * 2 + bi
			if idx < _crates.size() and is_instance_valid(_crates[idx]):
				_lock_crate_to_bay(_crates[idx], fi, BAY_LOCAL_ZS[bi])
	_teleport_consist_without_physics_impulse()
	_set_state_internal(TrainState.ARRIVING)
	visible = true
	if is_instance_valid(_reactor_hall):
		_reactor_hall.open_rail_blast_doors(true)
		_reactor_hall.set_rail_semaphore_state("ARRIVING")
	_sync_lighting_and_audio(0.1)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or delta <= 0.0:
		return

	if _pending_unlock_frames > 0:
		_pending_unlock_frames -= 1
		_apply_consist_transforms()
		if _pending_unlock_frames <= 0 and state == TrainState.DOCKED:
			_unlock_all_crates_for_docked_unloading()

	match state:
		TrainState.DOORS_OPENING:
			var doors_ready: bool = is_instance_valid(_reactor_hall) and _reactor_hall.get_rail_blast_door_open_frac() >= 0.90
			if doors_ready:
				_set_state_internal(TrainState.ARRIVING)
		TrainState.ARRIVING:
			var rem: float = DOCKED_LEAD_Z - _lead_z
			if rem <= 0.03:
				_lead_z = DOCKED_LEAD_Z
				_current_speed_mps = 0.0
				_apply_consist_transforms()
				_set_chocks_locked(false, false)
				_unlock_all_crates_for_docked_unloading()
				_set_state_internal(TrainState.DOCKED)
				if is_instance_valid(_reactor_hall):
					_reactor_hall.set_rail_semaphore_state("DOCKED")
				train_docked.emit(self)
			else:
				var target_spd: float = clampf(rem * 0.85, 0.55, TRAIN_MAX_SPEED_MPS)
				_current_speed_mps = move_toward(_current_speed_mps, target_spd, delta * 2.2)
				var step_z: float = minf(rem, _current_speed_mps * delta)
				_lead_z += step_z
				_clack_dist_acc += step_z
				if _clack_dist_acc >= 3.2:
					_clack_dist_acc = 0.0
					_play_one_shot(_clack_player, _clack_streams, -7.0)
				if rem < 4.5 and not _brake_hiss_played_for_stop:
					_brake_hiss_played_for_stop = true
					_play_one_shot(_brake_player, _brake_streams, -4.5)
				_apply_consist_transforms()
		TrainState.DEPARTING:
			var rem_back: float = _lead_z - TUNNEL_PARK_LEAD_Z
			if rem_back <= 0.03:
				_lead_z = TUNNEL_PARK_LEAD_Z
				_current_speed_mps = 0.0
				_apply_consist_transforms()
				_set_state_internal(TrainState.DOORS_CLOSING)
				if is_instance_valid(_reactor_hall):
					_reactor_hall.close_rail_blast_doors(false)
			else:
				var target_spd: float = clampf(rem_back * 0.90, 0.70, TRAIN_MAX_SPEED_MPS)
				_current_speed_mps = move_toward(_current_speed_mps, target_spd, delta * 2.0)
				var step_z: float = minf(rem_back, _current_speed_mps * delta)
				_lead_z -= step_z
				_clack_dist_acc += step_z
				if _clack_dist_acc >= 3.2:
					_clack_dist_acc = 0.0
					_play_one_shot(_clack_player, _clack_streams, -7.0)
				_apply_consist_transforms()
		TrainState.DOORS_CLOSING:
			var doors_shut: bool = is_instance_valid(_reactor_hall) and _reactor_hall.get_rail_blast_door_open_frac() <= 0.02
			if doors_shut:
				_set_state_internal(TrainState.ABSENT_IN_TUNNEL)
				if is_instance_valid(_reactor_hall):
					_reactor_hall.set_rail_semaphore_state("TUNNEL")
				train_departed_to_tunnel.emit(self)

	_sync_lighting_and_audio(delta)


func _sync_lighting_and_audio(delta: float) -> void:
	var visible_outside_or_open: bool = state != TrainState.ABSENT_IN_TUNNEL
	var moving: bool = state == TrainState.ARRIVING or state == TrainState.DEPARTING

	for hl: SpotLight3D in _headlight_spots:
		if is_instance_valid(hl):
			hl.visible = visible_outside_or_open
			hl.light_energy = 16.0 if moving else (11.0 if state == TrainState.DOCKED else 4.0)

	if is_instance_valid(_exhaust_particles):
		_exhaust_particles.emitting = visible_outside_or_open and DisplayServer.get_name() != "headless"

	var audio_ok: bool = TurbineHallAudioRig3D.is_audio_playback_supported()
	if not audio_ok:
		return

	if is_instance_valid(_diesel_idle_player) and _diesel_idle_player.stream != null:
		if visible_outside_or_open:
			if not _diesel_idle_player.playing:
				_diesel_idle_player.play()
			var target_idle_db: float = -7.5 if state == TrainState.DOCKED else -11.0
			_diesel_idle_player.volume_db = move_toward(_diesel_idle_player.volume_db, target_idle_db, delta * 24.0)
		else:
			_diesel_idle_player.volume_db = move_toward(_diesel_idle_player.volume_db, -60.0, delta * 36.0)
			if _diesel_idle_player.volume_db <= -59.0 and _diesel_idle_player.playing:
				_diesel_idle_player.stop()

	if is_instance_valid(_diesel_throttle_player) and _diesel_throttle_player.stream != null:
		if moving:
			if not _diesel_throttle_player.playing:
				_diesel_throttle_player.play()
			var spd_norm: float = clampf(_current_speed_mps / TRAIN_MAX_SPEED_MPS, 0.0, 1.0)
			_diesel_throttle_player.volume_db = move_toward(_diesel_throttle_player.volume_db, lerpf(-22.0, -7.5, spd_norm), delta * 24.0)
			_diesel_throttle_player.pitch_scale = lerpf(0.88, 1.12, spd_norm)
		else:
			_diesel_throttle_player.volume_db = move_toward(_diesel_throttle_player.volume_db, -60.0, delta * 40.0)
			if _diesel_throttle_player.volume_db <= -59.0 and _diesel_throttle_player.playing:
				_diesel_throttle_player.stop()


func get_crates() -> Array[FuelPalletBox3D]:
	return _crates


func get_flatcars() -> Array[AnimatableBody3D]:
	return _flatcars


func get_tgm4_shunter() -> AnimatableBody3D:
	return _tgm4_body


func get_lead_z() -> float:
	return _lead_z


func get_collision_proxy_count() -> int:
	var c: int = _proxy_count
	for crate: FuelPalletBox3D in _crates:
		if is_instance_valid(crate):
			c += crate.get_collision_proxy_count()
	return c


func are_chocks_locked() -> bool:
	return _chocks_locked


func qa_get_docked_bay_world_positions() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for fc: AnimatableBody3D in _flatcars:
		if is_instance_valid(fc):
			for bz: float in BAY_LOCAL_ZS:
				out.append(fc.global_transform * Vector3(0.0, FLATCAR_DECK_Y, bz))
	return out


func qa_unlock_crate_immediate(idx: int) -> void:
	if idx >= 0 and idx < _crates.size() and is_instance_valid(_crates[idx]):
		_crate_bay_locks.erase(_crates[idx].get_instance_id())
