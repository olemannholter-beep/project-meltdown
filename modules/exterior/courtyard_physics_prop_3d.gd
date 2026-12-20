@tool
class_name CourtyardPhysicsProp3D
extends RigidBody3D

## Interactive Jolt 3D RigidBody courtyard prop (oil drum, traffic cone, slatted crate, or barricade sawhorse).
## Always uses analytical CylinderShape3D / BoxShape3D proxies (zero trimesh) and gated impact foley.

enum PropKind {
	PROP_DRUM = 0,
	PROP_CONE = 1,
	PROP_CRATE = 2,
	PROP_SAWHORSE = 3,
}

const GROUP_PHYSICS_PROPS: StringName = &"sector84_physics_props"

const PATH_DRUM_GLB: String = "res://assets/models/exterior/courtyard_prop_oil_drum.glb"
const PATH_CONE_GLB: String = "res://assets/models/exterior/courtyard_prop_traffic_cone.glb"
const PATH_CRATE_GLB: String = "res://assets/models/exterior/courtyard_prop_wood_crate.glb"
const PATH_SAWHORSE_GLB: String = "res://assets/models/exterior/courtyard_prop_sawhorse.glb"

const PATH_SFX_CLACK: String = "res://assets/audio/reactor/rzm_contactor_clack_v01.wav"
const PATH_SFX_LATCH: String = "res://assets/audio/doors/blast_bolt_unlatch_v01.wav"

var _prop_kind: int = PropKind.PROP_DRUM
var _slot_map: Dictionary = {}
var _visual_inst: Node3D = null
var _col_shape: CollisionShape3D = null
var _sfx_player: AudioStreamPlayer3D = null
var _last_impact_msec: int = -1000
var _half_height: float = 0.44


func setup_prop(kind: int, world_base_pos: Vector3, yaw_deg: float, p_slot_map: Dictionary) -> void:
	_prop_kind = kind
	_slot_map = p_slot_map
	_half_height = get_half_height_for_kind(kind)
	position = world_base_pos + Vector3(0.0, _half_height + 0.004, 0.0)
	rotation_degrees = Vector3(0.0, yaw_deg, 0.0)


static func get_half_height_for_kind(kind: int) -> float:
	match kind:
		PropKind.PROP_DRUM:
			return 0.44
		PropKind.PROP_CONE:
			return 0.34
		PropKind.PROP_CRATE:
			return 0.28
		PropKind.PROP_SAWHORSE:
			return 0.44
	return 0.40


func _ready() -> void:
	add_to_group(GROUP_PHYSICS_PROPS)
	collision_layer = 1
	collision_mask = 1
	continuous_cd = false
	contact_monitor = true
	max_contacts_reported = 2
	can_sleep = true
	sleeping = true
	linear_damp = 0.28
	angular_damp = 0.35

	_configure_physics_profile()
	_build_visual_and_collider()
	_build_impact_audio()

	if not Engine.is_editor_hint():
		if not body_entered.is_connected(_on_body_entered):
			body_entered.connect(_on_body_entered)


func _exit_tree() -> void:
	if body_entered.is_connected(_on_body_entered):
		body_entered.disconnect(_on_body_entered)
	if _sfx_player != null:
		_sfx_player.stop()
		_sfx_player.stream = null
	_sfx_player = null
	_visual_inst = null
	_col_shape = null
	_slot_map.clear()


func _configure_physics_profile() -> void:
	var pm: PhysicsMaterial = PhysicsMaterial.new()
	match _prop_kind:
		PropKind.PROP_DRUM:
			mass = 42.0
			pm.friction = 0.65
			pm.bounce = 0.14
		PropKind.PROP_CONE:
			mass = 4.5
			pm.friction = 0.72
			pm.bounce = 0.22
		PropKind.PROP_CRATE:
			mass = 26.0
			pm.friction = 0.76
			pm.bounce = 0.08
		PropKind.PROP_SAWHORSE:
			mass = 18.0
			pm.friction = 0.70
			pm.bounce = 0.12
	physics_material_override = pm


func _build_visual_and_collider() -> void:
	var glb_path: String = PATH_DRUM_GLB
	match _prop_kind:
		PropKind.PROP_DRUM:
			glb_path = PATH_DRUM_GLB
		PropKind.PROP_CONE:
			glb_path = PATH_CONE_GLB
		PropKind.PROP_CRATE:
			glb_path = PATH_CRATE_GLB
		PropKind.PROP_SAWHORSE:
			glb_path = PATH_SAWHORSE_GLB

	if ResourceLoader.exists(glb_path):
		var sc: PackedScene = load(glb_path) as PackedScene
		if sc != null:
			_visual_inst = sc.instantiate() as Node3D
			_visual_inst.name = "PropCADMesh"
			add_child(_visual_inst)
			_apply_slots_recursive(_visual_inst, _slot_map)

	_col_shape = CollisionShape3D.new()
	_col_shape.name = "PropAnalyticalCollider"
	match _prop_kind:
		PropKind.PROP_DRUM:
			var cyl: CylinderShape3D = CylinderShape3D.new()
			cyl.radius = 0.295
			cyl.height = 0.88
			_col_shape.shape = cyl
		PropKind.PROP_CONE:
			var cone_cyl: CylinderShape3D = CylinderShape3D.new()
			cone_cyl.radius = 0.185
			cone_cyl.height = 0.68
			_col_shape.shape = cone_cyl
		PropKind.PROP_CRATE:
			var bx: BoxShape3D = BoxShape3D.new()
			bx.size = Vector3(0.84, 0.56, 0.58)
			_col_shape.shape = bx
		PropKind.PROP_SAWHORSE:
			var sh_bx: BoxShape3D = BoxShape3D.new()
			sh_bx.size = Vector3(1.42, 0.88, 0.56)
			_col_shape.shape = sh_bx
	add_child(_col_shape)


func _build_impact_audio() -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	var sfx_path: String = PATH_SFX_LATCH if _prop_kind in [PropKind.PROP_DRUM, PropKind.PROP_SAWHORSE] else PATH_SFX_CLACK
	if not ResourceLoader.exists(sfx_path):
		return
	_sfx_player = AudioStreamPlayer3D.new()
	_sfx_player.name = "PropImpactAudio"
	_sfx_player.max_distance = 32.0
	_sfx_player.volume_db = -8.0 if _prop_kind == PropKind.PROP_CONE else -4.0
	_sfx_player.stream = load(sfx_path) as AudioStream
	add_child(_sfx_player)


func _on_body_entered(_body: Node) -> void:
	if _sfx_player == null or _sfx_player.stream == null or Engine.is_editor_hint():
		return
	if DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy":
		return
	var speed: float = linear_velocity.length() + angular_velocity.length() * 0.25
	if speed < 1.15:
		return
	var now_msec: int = Time.get_ticks_msec()
	if now_msec - _last_impact_msec < 260:
		return
	_last_impact_msec = now_msec
	_sfx_player.pitch_scale = randf_range(0.88, 1.14)
	_sfx_player.play()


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
