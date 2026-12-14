class_name TurbineHallScene
extends Node3D

## Sector 84 Subterranean RBMK-1000 Basement Turbine Hall (Машинный зал) Master Scene.
## Integrates:
##   - Godot 4.7 Forward+ Atmosphere (ACES, Dual Clustered ReflectionProbes, SSR wet-floor mirrors,
##     VolumetricFog + angled cold-blue clerestory daylight god-ray shafts, warm sodium ceiling lamps,
##     and rectangular AreaLight3D bounce fills — ZERO neon bloom blowouts!)
##   - 3 Pressurized GPUParticles3D Vertical Steam Relief Plumes (SteamPlumeRig3D)
##   - Wall-Mounted 6kV High-Voltage Switchgear Cabinet + Glowing Red Caged "ВЫХОД" Exit Sign (HVSwitchgear6kV3D)
##   - Layered Spatial 3D Industrial Audio (TurbineHallAudioRig3D, pitch-linked to GameState MW load)
##   - First-Person Walk + Mouse-Look Inspection Controller (OperatorPlayer) + Multi-Angle --qa-smoke Tour

const PATH_GODRAY_SHADER: String = "res://modules/turbine_hall/shaders/clerestory_godray_shaft.gdshader"

@onready var hall_shell: TurbineHallShell = $TurbineHallShell
@onready var k500_turbine: K500MainTurbine3D = $K500MainTurbine3D
@onready var aux_ptn1: AuxTurbineSkid3D = $AuxTurbine_PTN1
@onready var aux_ptn2: AuxTurbineSkid3D = $AuxTurbine_PTN2
@onready var aux_tgsn: AuxTurbineSkid3D = $AuxTurbine_TGSN
@onready var steam_gallery: SteamPipeGallery3D = $SteamPipeGallery3D
@onready var hv_switchgear: HVSwitchgear6kV3D = $HVSwitchgear6kV3D
@onready var steam_plumes: SteamPlumeRig3D = $SteamPlumeRig3D
@onready var tripod_lamp: TripodWorkLamp3D = $TripodWorkLamp3D
@onready var approach_hallway: ApproachHallway3D = get_node_or_null("ApproachHallway3D") as ApproachHallway3D
@onready var spare_parts_workshop: SparePartsWorkshop3D = get_node_or_null("SparePartsWorkshop3D") as SparePartsWorkshop3D
@onready var north_hallway: NorthConnectingHallway3D = get_node_or_null("NorthConnectingHallway3D") as NorthConnectingHallway3D
@onready var reactor_hall: ReactorHall3D = get_node_or_null("ReactorHall3D") as ReactorHall3D
@onready var elevator: Sector84Elevator3D = get_node_or_null("Sector84Elevator3D") as Sector84Elevator3D
@onready var stairwell: Sector84Stairwell3D = get_node_or_null("Sector84Stairwell3D") as Sector84Stairwell3D
@onready var exterior_compound: ExteriorCompound3D = get_node_or_null("ExteriorCompound3D") as ExteriorCompound3D
@onready var exterior_moon_sun: DirectionalLight3D = get_node_or_null("ExteriorMoonlightSun") as DirectionalLight3D
@onready var audio_rig: TurbineHallAudioRig3D = $TurbineHallAudioRig3D
@onready var operator_player: TurbineHallPlayerController = $OperatorPlayer
@onready var entry_camera: Camera3D = $EntryDoorwayCamera
@onready var world_env: WorldEnvironment = get_node_or_null("WorldEnvironment") as WorldEnvironment
@onready var clerestory_sun: DirectionalLight3D = $ClerestoryDaylightSun
@onready var dynamic_lights_root: Node3D = $DynamicLights
@onready var vestibule_light: OmniLight3D = $VestibuleCageLight
@onready var bulkhead_rim_spot: SpotLight3D = $BulkheadRimSpot
@onready var valve_accent_spot: SpotLight3D = $ValveAccentSpot

var _facility_lights: Array[Dictionary] = []
var _corridor_flicker_rig: Dictionary = {}
var _beacon_lights: Array[OmniLight3D] = []
var _stanchion_rotors: Array[Node3D] = []
var _catwalk_fl_rigs: Array[Dictionary] = []
var _catwalk_sconce_entries: Array[Dictionary] = []
var _catwalk_sconce_energy_cur: float = 60.0
var _catwalk_fl_energy_cur: float = 30.0
var _catwalk_sconce_spec_cur: float = 1.20
var _flickering_highbay_spot: SpotLight3D = null
var _flickering_highbay_halo: OmniLight3D = null
var _flickering_lamp_bulb: MeshInstance3D = null
var _flickering_bulb_base_emission: float = 1.15
var _facility_flicker_intensity: float = 1.0
var _time_acc: float = 0.0

var _film_fx: SovietFilmCompositorEffect = null
var _godray_materials: Array[ShaderMaterial] = []
var _fog_materials: Array[Material] = []
var _sump_fog_materials: Array[ShaderMaterial] = []
var _last_sump_em_scale: float = -1.0
var _qa_rad_test: bool = false
var _qa_rad_override: float = -1.0
var _entry_cam_attrs: CameraAttributesPractical = null

var _qa_mode: bool = false
var _qa_vol_only: bool = false
var _qa_elevator_test: bool = false
var _qa_elevator_shots: bool = false
var _qa_workshop_shots: bool = false
var _qa_fuse_shots: bool = false
var _qa_readme_shots: bool = false
var _qa_turbine_lookdev: bool = false
var _qa_batch1_shots: bool = false
var _qa_batch3_shots: bool = false
var _qa_batch4_shots: bool = false
var _qa_batch5_shots: bool = false
var _qa_batch6_shots: bool = false
var _qa_server_room_shots: bool = false
var _qa_server_room_test: bool = false
var _qa_control_room_shots: bool = false
var _qa_control_room_test: bool = false
var _qa_lobby_shots: bool = false
var _qa_lobby_test: bool = false
var _qa_stairwell_test: bool = false
var _qa_exterior_m2_shots: bool = false
var _qa_exterior_m3_shots: bool = false
var _qa_forest_road_shots: bool = false
var _qa_lada_test: bool = false
var _qa_lada_shots: bool = false
var _qa_inventory_test: bool = false
var _qa_inventory_shots: bool = false
var _qa_outer_district_shots: bool = false
var _qa_valley_tunnel_shots: bool = false
var _qa_easter_egg_shots: bool = false
var _qa_taiga_phase3_shots: bool = false
var _qa_taiga_phase3_collision_test: bool = false
var _qa_taiga_phase4_shots: bool = false
var _exterior_env_blend: float = 0.0
var _last_applied_env_blend: float = -1.0
var _last_applied_env_redline: int = -1
var _exterior_sky: Sky = null
var _exterior_sky_mat: ShaderMaterial = null
var _world_items_root: Node3D = null
var _inventory_ctrl: PlayerInventoryController3D = null
var _fuse_carry_ctrl: FuseCarryController3D = null
var _fuse_debug_menu: FuseDebugMenu = null
var _qa_stage: int = 0
var _qa_warmup: int = 0
var _qa_delay_acc: float = 0.0
var _qa_saved_facility_mw: float = -1.0
var _qa_done: bool = false
var _qa_shots: Array[Dictionary] = []
var _steady_fps_sampled: bool = false
var _steady_fps: float = 0.0
var _steady_frames: int = 0
var _steady_time_acc: float = 0.0
var _qa_shot_fps_frames: int = 0
var _qa_shot_fps_time: float = 0.0
var _qa_shot_skip_frames: int = 0
var _b1_zone_nodes: Dictionary = {}        # String zone_id -> Array[Node3D]
var _b1_zone_visible: Dictionary = {}      # String zone_id -> bool
var _cctv_capture_zones: PackedStringArray = PackedStringArray()
var _last_cam_floor: int = 0
var _b1_occluders: Array[OccluderInstance3D] = []
var _facility_occluders_root: Node3D = null
var _occluders_visible_state: bool = true
var _boundary_doors_root: Node3D = null
var _boundary_door_nodes: Dictionary = {}
var _boundary_door_visible: Dictionary = {}
var _trailer_mode: bool = false
var _trailer_director: Node = null
var _trailer_zone_override_active: bool = false
var _trailer_forced_floor: int = 0
var _trailer_forced_zones: PackedStringArray = PackedStringArray()
var _trailer_rad_override: float = -1.0


func _ready() -> void:
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	var sys_args: PackedStringArray = OS.get_cmdline_args()
	_trailer_mode = user_args.has("--trailer-capture") or sys_args.has("--trailer-capture")
	_qa_mode = not _trailer_mode and (GameState.qa_smoke_mode or user_args.has("--qa-smoke") or sys_args.has("--qa-smoke"))
	_qa_vol_only = user_args.has("--qa-vol-only") or sys_args.has("--qa-vol-only")
	_qa_rad_test = user_args.has("--qa-rad-test") or sys_args.has("--qa-rad-test")
	_qa_elevator_test = user_args.has("--qa-elevator-test") or sys_args.has("--qa-elevator-test")
	_qa_elevator_shots = user_args.has("--qa-elevator-shots") or sys_args.has("--qa-elevator-shots")
	_qa_workshop_shots = user_args.has("--qa-workshop-shots") or sys_args.has("--qa-workshop-shots")
	_qa_fuse_shots = user_args.has("--qa-fuse-shots") or sys_args.has("--qa-fuse-shots")
	_qa_readme_shots = user_args.has("--qa-readme-shots") or sys_args.has("--qa-readme-shots")
	_qa_turbine_lookdev = user_args.has("--qa-turbine-lookdev") or sys_args.has("--qa-turbine-lookdev")
	_qa_batch1_shots = user_args.has("--qa-batch1-shots") or sys_args.has("--qa-batch1-shots")
	_qa_batch3_shots = user_args.has("--qa-batch3-shots") or sys_args.has("--qa-batch3-shots")
	_qa_batch4_shots = user_args.has("--qa-batch4-shots") or sys_args.has("--qa-batch4-shots")
	_qa_batch5_shots = user_args.has("--qa-batch5-shots") or sys_args.has("--qa-batch5-shots")
	_qa_batch6_shots = user_args.has("--qa-batch6-shots") or sys_args.has("--qa-batch6-shots")
	_qa_server_room_shots = user_args.has("--qa-server-room-shots") or sys_args.has("--qa-server-room-shots")
	_qa_server_room_test = user_args.has("--qa-server-room-test") or sys_args.has("--qa-server-room-test")
	_qa_control_room_shots = user_args.has("--qa-control-room-shots") or sys_args.has("--qa-control-room-shots")
	_qa_control_room_test = user_args.has("--qa-control-room-test") or sys_args.has("--qa-control-room-test")
	_qa_lobby_shots = user_args.has("--qa-lobby-shots") or sys_args.has("--qa-lobby-shots")
	_qa_lobby_test = user_args.has("--qa-lobby-test") or sys_args.has("--qa-lobby-test")
	_qa_stairwell_test = user_args.has("--qa-stairwell-test") or sys_args.has("--qa-stairwell-test")
	_qa_exterior_m2_shots = user_args.has("--qa-exterior-m2-shots") or sys_args.has("--qa-exterior-m2-shots")
	_qa_exterior_m3_shots = user_args.has("--qa-exterior-m3-shots") or sys_args.has("--qa-exterior-m3-shots")
	_qa_forest_road_shots = user_args.has("--qa-forest-road-shots") or sys_args.has("--qa-forest-road-shots")
	_qa_lada_test = user_args.has("--qa-lada-test") or sys_args.has("--qa-lada-test")
	_qa_lada_shots = user_args.has("--qa-lada-shots") or sys_args.has("--qa-lada-shots")
	_qa_inventory_test = user_args.has("--qa-inventory-test") or sys_args.has("--qa-inventory-test")
	_qa_inventory_shots = user_args.has("--qa-inventory-shots") or sys_args.has("--qa-inventory-shots")
	_qa_outer_district_shots = user_args.has("--qa-outer-district-shots") or sys_args.has("--qa-outer-district-shots")
	_qa_valley_tunnel_shots = user_args.has("--qa-valley-tunnel-shots") or sys_args.has("--qa-valley-tunnel-shots")
	_qa_easter_egg_shots = user_args.has("--qa-easter-egg-shots") or sys_args.has("--qa-easter-egg-shots")
	_qa_taiga_phase3_shots = user_args.has("--qa-taiga-phase3-shots") or sys_args.has("--qa-taiga-phase3-shots")
	_qa_taiga_phase3_collision_test = user_args.has("--qa-taiga-phase3-collision") or sys_args.has("--qa-taiga-phase3-collision")
	_qa_taiga_phase4_shots = user_args.has("--qa-taiga-phase4-shots") or sys_args.has("--qa-taiga-phase4-shots")
	if _qa_elevator_shots or _qa_workshop_shots or _qa_fuse_shots or _qa_readme_shots or _qa_turbine_lookdev or _qa_batch1_shots or _qa_batch3_shots or _qa_batch4_shots or _qa_batch5_shots or _qa_batch6_shots or _qa_server_room_shots or _qa_control_room_shots or _qa_lobby_shots or _qa_exterior_m2_shots or _qa_exterior_m3_shots or _qa_forest_road_shots or _qa_lada_shots or _qa_inventory_shots or _qa_outer_district_shots or _qa_valley_tunnel_shots or _qa_easter_egg_shots or _qa_taiga_phase3_shots or _qa_taiga_phase4_shots:
		_qa_mode = true
	if _qa_mode or _qa_elevator_test or _qa_stairwell_test or _qa_lobby_test or _qa_server_room_test or _qa_control_room_test or _qa_lada_test or _qa_inventory_test or _qa_taiga_phase3_collision_test or _trailer_mode:
		GameState.qa_smoke_mode = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	var sky_sh_path: String = "res://modules/exterior/shaders/exterior_night_sky.gdshader"
	if ResourceLoader.exists(sky_sh_path):
		var sky_sh: Shader = load(sky_sh_path) as Shader
		if sky_sh != null:
			_exterior_sky_mat = ShaderMaterial.new()
			_exterior_sky_mat.shader = sky_sh
			_exterior_sky = Sky.new()
			_exterior_sky.sky_material = _exterior_sky_mat

	_film_fx = SovietFilmPostPack.get_film_effect(world_env)
	if _film_fx != null:
		_film_fx.time_sec = 0.0
		_film_fx.radiation_level = 0.85 if _qa_rad_test else 0.0

	_orient_clerestory_sun()
	_build_hall_lighting_rig()
	_connect_power_signals()
	_build_facility_occluders()
	Sector84MeshBatcher.apply_micro_hardware_cull_range(self, 28.0)
	_init_floor_culling_nodes()

	if audio_rig != null and steam_plumes != null:
		audio_rig.setup_hall_audio(k500_turbine, steam_plumes.get_plume_positions(), steam_plumes)
		audio_rig.setup_extended_facility_audio()

	_world_items_root = Node3D.new()
	_world_items_root.name = "WorldItemsRoot"
	add_child(_world_items_root)

	_inventory_ctrl = PlayerInventoryController3D.new()
	_inventory_ctrl.name = "PlayerInventoryController3D"
	add_child(_inventory_ctrl)
	_inventory_ctrl.setup(operator_player, _world_items_root, hv_switchgear, spare_parts_workshop)

	_fuse_carry_ctrl = FuseCarryController3D.new()
	_fuse_carry_ctrl.name = "FuseCarryController3D"
	add_child(_fuse_carry_ctrl)
	_fuse_carry_ctrl.setup(operator_player, hv_switchgear, spare_parts_workshop)
	_fuse_carry_ctrl.bind_inventory(_inventory_ctrl)

	_fuse_debug_menu = FuseDebugMenu.new()
	_fuse_debug_menu.name = "FuseDebugMenu"
	add_child(_fuse_debug_menu)
	_fuse_debug_menu.setup(operator_player, hv_switchgear, spare_parts_workshop, _fuse_carry_ctrl, self)

	_spawn_starter_world_items()

	if exterior_compound != null:
		var lada: Lada2106Vehicle3D = exterior_compound.get_lada_vehicle()
		if lada != null:
			lada.setup_world_refs(operator_player, exterior_compound, _inventory_ctrl)

	if _qa_elevator_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_elevator_test")
	elif _qa_stairwell_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_stairwell_test")
	elif _qa_lobby_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_lobby_test")
	elif _qa_server_room_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_server_room_test")
	elif _qa_control_room_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_control_room_test")
	elif _qa_lada_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_lada_test")
	elif _qa_inventory_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_inventory_test")
	elif _qa_taiga_phase3_collision_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_taiga_phase3_collision_test")
	elif _trailer_mode:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
			operator_player.visible = false
			operator_player.global_position = Vector3(0.0, -50.0, 0.0)
		if entry_camera != null:
			_entry_cam_attrs = SovietFilmPostPack.create_camera_attributes(false, 0.0)
			entry_camera.attributes = _entry_cam_attrs
			entry_camera.far = 200.0
			entry_camera.current = true
		var director_script: GDScript = load("res://tools/trailer/trailer_director_3d.gd") as GDScript
		if director_script != null:
			var director_node: Node = director_script.new() as Node
			if director_node != null:
				director_node.name = "TrailerDirector3D"
				add_child(director_node)
				_trailer_director = director_node
				director_node.call("setup", self)
	elif _qa_mode:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		if entry_camera != null:
			_entry_cam_attrs = SovietFilmPostPack.create_camera_attributes(false, 0.0)
			entry_camera.attributes = _entry_cam_attrs
			entry_camera.current = true
		if _qa_elevator_shots:
			_configure_qa_elevator_shots()
		elif _qa_workshop_shots:
			_configure_qa_workshop_shots()
		elif _qa_fuse_shots:
			_run_qa_fuse_assertions()
			_configure_qa_fuse_shots()
			call_deferred("_run_qa_fuse_raycast_assertions")
		elif _qa_readme_shots:
			_configure_qa_readme_shots()
		elif _qa_turbine_lookdev:
			_configure_qa_turbine_lookdev_shots()
		elif _qa_batch1_shots:
			_configure_qa_batch1_shots()
		elif _qa_batch3_shots:
			_configure_qa_batch3_shots()
		elif _qa_batch4_shots:
			_configure_qa_batch4_shots()
		elif _qa_batch5_shots:
			_configure_qa_batch5_shots()
		elif _qa_batch6_shots:
			_configure_qa_batch6_shots()
		elif _qa_server_room_shots:
			_configure_qa_server_room_shots()
		elif _qa_control_room_shots:
			_configure_qa_control_room_shots()
		elif _qa_lobby_shots:
			_configure_qa_lobby_shots()
		elif _qa_forest_road_shots:
			_configure_qa_forest_road_shots()
		elif _qa_lada_shots:
			_configure_qa_lada_shots()
		elif _qa_inventory_shots:
			_configure_qa_inventory_shots()
		elif _qa_outer_district_shots:
			_configure_qa_outer_district_shots()
		elif _qa_valley_tunnel_shots:
			_configure_qa_valley_tunnel_shots()
		elif _qa_easter_egg_shots:
			_configure_qa_easter_egg_shots()
		elif _qa_taiga_phase3_shots:
			_configure_qa_taiga_phase3_shots()
		elif _qa_taiga_phase4_shots:
			_configure_qa_taiga_phase4_shots()
		else:
			_configure_qa_camera_shots()
	else:
		if operator_player != null:
			operator_player.set_controls_enabled(true)
			operator_player.orient_toward(TurbineHallPlayerController.SPAWN_LOOK_TARGET)
			operator_player.activate_as_current_camera()
		elif entry_camera != null:
			entry_camera.current = true
			entry_camera.look_at(Vector3(0.8, 2.45, 3.0), Vector3.UP)

	_physicalize_painted_signage_labels(self)
	_update_floor_culling()


func physicalize_subtree_signage(root_node: Node) -> void:
	_physicalize_painted_signage_labels(root_node)


func _physicalize_painted_signage_labels(root_node: Node) -> void:
	if root_node == null or root_node is SubViewport:
		return
	if root_node is Label3D:
		var lbl: Label3D = root_node as Label3D
		if not bool(lbl.get_meta("_signage_physicalized", false)):
			var lname: String = lbl.name
			var is_backlit: bool = (
				lname == "ExitSignLabel_VYKHOD"
				or lname == "LandingFloorCode"
				or lname.contains("ExitSign")
				or lname.contains("CRT")
				or lname.contains("Nixie")
				or lname.contains("Backlit")
				or lname.contains("ManometerUnitsLabel")
				or lname.contains("ChalkStencil")
			)
			if not is_backlit:
				lbl.shaded = true
				var col: Color = lbl.modulate
				var max_ch: float = maxf(col.r, maxf(col.g, col.b))
				if max_ch > 0.52:
					var lum: float = col.r * 0.2126 + col.g * 0.7152 + col.b * 0.0722
					col = Color(
						lerpf(col.r, lum, 0.10),
						lerpf(col.g, lum, 0.10),
						lerpf(col.b, lum, 0.10),
						col.a
					)
					var scaled_max: float = maxf(col.r, maxf(col.g, col.b)) * 0.56
					var scale_f: float = 0.56 if scaled_max <= 0.62 else (0.62 / maxf(maxf(col.r, maxf(col.g, col.b)), 0.001))
					lbl.modulate = Color(col.r * scale_f, col.g * scale_f, col.b * scale_f, col.a)
			lbl.set_meta("_signage_physicalized", true)
	for child: Node in root_node.get_children():
		_physicalize_painted_signage_labels(child)


func _process(delta: float) -> void:
	_time_acc += delta
	_update_floor_culling()
	_update_dynamic_facility_lighting(delta)
	_update_soviet_film_post_fx(delta)

	if not _qa_mode or _qa_done:
		return

	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# First measure clean steady-state FPS (before any synchronous PNG disk saves!)
	if not _steady_fps_sampled:
		_qa_warmup += 1
		if _qa_warmup > 24:
			_steady_frames += 1
			_steady_time_acc += delta
			if _steady_frames >= 60:
				_steady_fps = float(_steady_frames) / maxf(_steady_time_acc, 0.0001)
				_steady_fps_sampled = true
				_qa_warmup = 0
				print("[QA-TURBINE-HALL] steady_state_fps=%.1f draw_calls=%d objects=%d primitives=%d" % [
					_steady_fps,
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
					RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
				])
		return

	if _qa_stage < _qa_shots.size():
		var shot: Dictionary = _qa_shots[_qa_stage]
		var target_delay: float = float(shot.get("delay_sec", 0.0))
		_qa_shot_skip_frames += 1
		if _qa_shot_skip_frames > 6 and delta < 0.25:
			_qa_shot_fps_frames += 1
			_qa_shot_fps_time += delta
		if target_delay > 0.0:
			if _qa_shot_skip_frames > 2:
				_qa_delay_acc += minf(delta, 0.05)
			if _qa_delay_acc < target_delay or _qa_shot_fps_frames < 18:
				return
		else:
			_qa_warmup += 1
			if _qa_warmup < 14:
				return
		if _qa_shot_fps_frames > 0 and _qa_shot_fps_time > 0.0001:
			var shot_fps: float = float(_qa_shot_fps_frames) / _qa_shot_fps_time
			print("[QA-TURBINE-HALL] shot_perf=%s steady_fps=%.1f draw_calls=%d objects=%d primitives=%d" % [
				str(shot["file"]).get_file(),
				shot_fps,
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			])
		_capture_shot(str(shot["file"]), str(shot.get("jpg_file", "")))
		_qa_stage += 1
		_qa_warmup = 0
		_qa_delay_acc = 0.0
		_qa_shot_fps_frames = 0
		_qa_shot_fps_time = 0.0
		_qa_shot_skip_frames = 0
		if _qa_stage < _qa_shots.size():
			_apply_shot_camera(_qa_shots[_qa_stage])
		else:
			if _qa_saved_facility_mw >= 0.0:
				GameState.facility_mw = _qa_saved_facility_mw
				_qa_saved_facility_mw = -1.0
			if reactor_hall != null and reactor_hall.has_method("qa_set_pool_boil_preview"):
				reactor_hall.call("qa_set_pool_boil_preview", false)
			_qa_done = true
			_print_final_qa_summary()
			call_deferred("_finish_qa_cleanly")


func _print_final_qa_summary() -> void:
	var k500_proxies: int = k500_turbine.get_collision_proxy_count() if k500_turbine != null else 0
	var k500_bolts: int = k500_turbine.get_bolt_instance_count() if k500_turbine != null else 0
	var aux_proxies: int = (
		(aux_ptn1.get_collision_proxy_count() if aux_ptn1 != null else 0)
		+ (aux_ptn2.get_collision_proxy_count() if aux_ptn2 != null else 0)
		+ (aux_tgsn.get_collision_proxy_count() if aux_tgsn != null else 0)
	)
	var aux_bolts: int = (
		(aux_ptn1.get_bolt_instance_count() if aux_ptn1 != null else 0)
		+ (aux_ptn2.get_bolt_instance_count() if aux_ptn2 != null else 0)
		+ (aux_tgsn.get_bolt_instance_count() if aux_tgsn != null else 0)
	)
	var gal_proxies: int = steam_gallery.get_collision_proxy_count() if steam_gallery != null else 0
	var gal_bolts: int = steam_gallery.get_bolt_instance_count() if steam_gallery != null else 0
	var hv_proxies: int = hv_switchgear.get_collision_proxy_count() if hv_switchgear != null else 0
	var hv_bolts: int = hv_switchgear.get_bolt_instance_count() if hv_switchgear != null else 0
	var tripod_node: Node = get_node_or_null("TripodWorkLamp3D")
	var tripod_proxies: int = int(tripod_node.call("get_collision_proxy_count")) if (tripod_node != null and tripod_node.has_method("get_collision_proxy_count")) else 0
	var tripod_bolts: int = int(tripod_node.call("get_bolt_instance_count")) if (tripod_node != null and tripod_node.has_method("get_bolt_instance_count")) else 0
	var dressing_node: Node = get_node_or_null("TurbineHallSetDressing3D")
	var dressing_proxies: int = int(dressing_node.call("get_collision_proxy_count")) if (dressing_node != null and dressing_node.has_method("get_collision_proxy_count")) else 0
	var dressing_bolts: int = int(dressing_node.call("get_bolt_instance_count")) if (dressing_node != null and dressing_node.has_method("get_bolt_instance_count")) else 0
	var vfx_node: Node = get_node_or_null("TurbineHallMicroVFX3D")
	var vfx_cnt: int = 0
	if vfx_node != null:
		if vfx_node.has_method("get_vfx_count"):
			vfx_cnt = int(vfx_node.call("get_vfx_count"))
		elif vfx_node.has_method("get_emitter_count"):
			vfx_cnt = int(vfx_node.call("get_emitter_count"))
		elif vfx_node.has_method("get_effect_count"):
			vfx_cnt = int(vfx_node.call("get_effect_count"))
		elif vfx_node.has_method("get_vfx_emitter_count"):
			vfx_cnt = int(vfx_node.call("get_vfx_emitter_count"))
	var plume_cnt: int = steam_plumes.get_plume_count() if steam_plumes != null else 0
	var plume_overlap_ok: bool = plume_cnt > 0
	if steam_plumes != null:
		var wisp_life: float = steam_plumes.get_wisp_lifetime_sec()
		for pi: int in range(plume_cnt):
			var pinfo: Dictionary = steam_plumes.get_stack_cycle_info(pi)
			var p_pause: float = float(pinfo.get("pause_sec", 999.0))
			var p_burst: float = float(pinfo.get("burst_sec", 0.0))
			if p_burst <= 0.0 or p_pause <= 0.0 or p_pause >= wisp_life:
				plume_overlap_ok = false
	var audio_cnt: int = audio_rig.get_emitter_count() if audio_rig != null else 0
	var audio_playing_cnt: int = audio_rig.get_active_emitter_count() if audio_rig != null else 0
	var decals_node: Node = get_node_or_null("TurbineHallDecals3D")
	var decal_cnt: int = int(decals_node.call("get_decal_count")) if (decals_node != null and decals_node.has_method("get_decal_count")) else 0
	var hw_proxies: int = approach_hallway.get_collision_proxy_count() if approach_hallway != null else 0
	var hw_bolts: int = approach_hallway.get_bolt_instance_count() if approach_hallway != null else 0
	var hw_decals: int = approach_hallway.get_decal_count() if approach_hallway != null else 0
	var ws_proxies: int = spare_parts_workshop.get_collision_proxy_count() if spare_parts_workshop != null else 0
	var ws_bolts: int = spare_parts_workshop.get_bolt_instance_count() if spare_parts_workshop != null else 0
	var ws_decals: int = spare_parts_workshop.get_decal_count() if spare_parts_workshop != null else 0
	var nhw_proxies: int = north_hallway.get_collision_proxy_count() if north_hallway != null else 0
	var nhw_bolts: int = north_hallway.get_bolt_instance_count() if north_hallway != null else 0
	var nhw_decals: int = north_hallway.get_decal_count() if north_hallway != null else 0
	var rh_proxies: int = reactor_hall.get_collision_proxy_count() if reactor_hall != null else 0
	var rh_bolts: int = reactor_hall.get_bolt_instance_count() if reactor_hall != null else 0
	var rh_decals: int = reactor_hall.get_decal_count() if reactor_hall != null else 0
	var rh_caps: int = reactor_hall.get_channel_cap_count() if reactor_hall != null else 0
	var elev_proxies: int = elevator.get_collision_proxy_count() if elevator != null else 0
	var elev_bolts: int = elevator.get_bolt_instance_count() if elevator != null else 0
	print(
		"[QA-TURBINE-HALL] complete shots=", _qa_shots.size(),
		" shell_proxies=", hall_shell.get_collision_proxy_count(),
		" hw_proxies=", hw_proxies,
		" ws_proxies=", ws_proxies,
		" nhw_proxies=", nhw_proxies,
		" rh_proxies=", rh_proxies,
		" elev_proxies=", elev_proxies,
		" k500_proxies=", k500_proxies,
		" aux_proxies=", aux_proxies,
		" gallery_proxies=", gal_proxies,
		" hv_proxies=", hv_proxies,
		" tripod_proxies=", tripod_proxies,
		" dressing_proxies=", dressing_proxies,
		" total_bolts=", k500_bolts + aux_bolts + gal_bolts + hv_bolts + tripod_bolts + dressing_bolts + hw_bolts + ws_bolts + nhw_bolts + rh_bolts + elev_bolts,
		" decals=", decal_cnt + hw_decals + ws_decals + nhw_decals + rh_decals,
		" rbmk_caps=", rh_caps,
		" micro_vfx=", vfx_cnt,
		" steam_plumes=", plume_cnt,
		" plume_overlap_ok=", plume_overlap_ok,
		" audio_emitters=", audio_cnt,
		" audio_playing=", audio_playing_cnt,
		" trimesh=0",
		" steady_fps=", snappedf(_steady_fps, 0.1),
		" mouse_visible=", Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE
	)


func _finish_qa_cleanly() -> void:
	if _film_fx != null:
		_film_fx.radiation_level = 0.0
	if _entry_cam_attrs != null:
		_entry_cam_attrs.dof_blur_far_enabled = false
		_entry_cam_attrs.dof_blur_amount = 0.0
	if operator_player != null and operator_player.has_method("set_zoom_dof_preview"):
		operator_player.call("set_zoom_dof_preview", false, 1.6)
	await get_tree().process_frame
	get_tree().quit(0)


func _orient_clerestory_sun() -> void:
	if clerestory_sun != null:
		# Cold-blue overcast daylight slicing diagonally down-left through upper-right East clerestory windows!
		clerestory_sun.look_at_from_position(Vector3(18.0, 15.0, 6.0), Vector3(-2.0, 1.8, -2.0), Vector3.UP)
	if exterior_moon_sun != null:
		# Crisp 32-deg Siberian winter moonlight from SSE illuminating valley snow, craggy alpine ridges & conifer canopy
		exterior_moon_sun.look_at_from_position(Vector3(34.0, 58.0, 86.0), Vector3(0.0, 0.0, 0.0), Vector3.UP)
		exterior_moon_sun.directional_shadow_max_distance = 105.0


func _exit_tree() -> void:
	if SignalBus.facility_flicker_changed.is_connected(_on_facility_flicker_changed):
		SignalBus.facility_flicker_changed.disconnect(_on_facility_flicker_changed)
	if is_instance_valid(entry_camera):
		entry_camera.attributes = null
	_entry_cam_attrs = null
	if _film_fx != null:
		_film_fx.radiation_level = 0.0
		_film_fx.free_rd_resources()
		_film_fx = null
	_godray_materials.clear()
	_fog_materials.clear()
	_sump_fog_materials.clear()
	for occ: OccluderInstance3D in _b1_occluders:
		if is_instance_valid(occ):
			occ.occluder = null
	_b1_occluders.clear()
	_b1_zone_nodes.clear()
	_b1_zone_visible.clear()
	_boundary_door_nodes.clear()
	_boundary_door_visible.clear()
	_boundary_doors_root = null
	_trailer_director = null
	_cctv_capture_zones = PackedStringArray()
	_facility_occluders_root = null
	_catwalk_sconce_entries.clear()
	_catwalk_fl_rigs.clear()
	_fuse_carry_ctrl = null
	_inventory_ctrl = null
	_world_items_root = null
	_fuse_debug_menu = null
	if is_instance_valid(world_env) and world_env.environment != null:
		world_env.environment.sky = null
	if _exterior_sky != null:
		_exterior_sky.sky_material = null
	_exterior_sky = null
	_exterior_sky_mat = null


func _update_soviet_film_post_fx(delta: float) -> void:
	if _film_fx == null:
		return
	_film_fx.time_sec += delta
	if _qa_rad_test:
		_film_fx.radiation_level = 0.85
		return
	if _trailer_mode and _trailer_rad_override >= 0.0:
		_film_fx.radiation_level = clampf(_trailer_rad_override, 0.0, 1.0)
		return
	if _qa_mode:
		_film_fx.radiation_level = clampf(_qa_rad_override, 0.0, 1.0) if _qa_rad_override >= 0.0 else 0.0
		return

	# Dynamic radiation proximity strictly from active nuclear sources (0.0 in clean Hallway/Vestibule/Turbine Hall!)
	var cam: Camera3D = get_viewport().get_camera_3d()
	var probe_pos: Vector3 = cam.global_position if cam != null else (operator_player.global_position if operator_player != null else Vector3.ZERO)
	var rad_channel: float = 0.0
	if reactor_hall != null and reactor_hall.has_method("get_open_channel_radiation_sources"):
		var sources: Array[Vector3] = reactor_hall.get_open_channel_radiation_sources()
		for src_pos: Vector3 in sources:
			var dist_ch: float = probe_pos.distance_to(src_pos)
			rad_channel = maxf(rad_channel, clampf((10.0 - dist_ch) / 8.0, 0.0, 1.0) * 0.72)
	var dist_pool: float = probe_pos.distance_to(Vector3(10.00, 0.50, -54.50 + RBMKRefuelState.HALL_Z_SHIFT))
	var rad_pool: float = clampf((8.5 - dist_pool) / 6.7, 0.0, 1.0) * 0.58
	var rad_core: float = clampf((GameState.core_temp - 850.0) / 350.0, 0.0, 0.90) if GameState.core_temp > 850.0 else 0.0
	var rad_total: float = clampf(maxf(maxf(rad_channel, rad_pool), rad_core), 0.0, 1.0)
	_film_fx.radiation_level = rad_total if rad_total > 0.005 else 0.0


func _connect_power_signals() -> void:
	if not SignalBus.facility_flicker_changed.is_connected(_on_facility_flicker_changed):
		SignalBus.facility_flicker_changed.connect(_on_facility_flicker_changed)


func _on_facility_flicker_changed(intensity: float) -> void:
	_facility_flicker_intensity = clampf(intensity, 0.0, 1.5)


func _update_dynamic_facility_lighting(delta: float) -> void:
	var flicker: float = 1.0
	if GameState.facility_mw <= 0.5:
		flicker = 0.04
	elif GameState.facility_mw < 25.0:
		var brownout: float = 1.0 - (GameState.facility_mw / 25.0)
		var wave: float = 0.5 + 0.5 * sin(_time_acc * 34.0) * cos(_time_acc * 17.5)
		flicker = lerpf(1.0, 0.20 + 0.80 * wave, brownout)

	var sodium_scale: float = _facility_flicker_intensity * flicker
	for entry: Dictionary in _facility_lights:
		var light_node: Light3D = entry["light"] as Light3D
		if is_instance_valid(light_node):
			light_node.light_energy = float(entry["base"]) * sodium_scale
		if entry.has("mat"):
			var f_mat: StandardMaterial3D = entry["mat"] as StandardMaterial3D
			if f_mat != null:
				f_mat.emission_energy_multiplier = float(entry.get("base_em", 2.4)) * sodium_scale

	if not _corridor_flicker_rig.is_empty():
		var c_spot: SpotLight3D = _corridor_flicker_rig.get("spot") as SpotLight3D
		var c_bounce: OmniLight3D = _corridor_flicker_rig.get("bounce") as OmniLight3D
		var c_mat: StandardMaterial3D = _corridor_flicker_rig.get("mat") as StandardMaterial3D
		var c_bal: float = _compute_failing_ballast_factor(_time_acc + float(_corridor_flicker_rig.get("phase", 1.73)))
		if is_instance_valid(c_spot):
			c_spot.light_energy = float(_corridor_flicker_rig.get("base", 24.0)) * sodium_scale * c_bal
		if is_instance_valid(c_bounce):
			c_bounce.light_energy = float(_corridor_flicker_rig.get("bounce_base", 0.72)) * sodium_scale * c_bal
		if c_mat != null:
			c_mat.emission_energy_multiplier = float(_corridor_flicker_rig.get("base_em", 2.4)) * sodium_scale * c_bal

	if is_instance_valid(tripod_lamp):
		tripod_lamp.set_power_scale(sodium_scale * 1.95)
	if elevator != null and elevator.has_method("apply_facility_power_scale"):
		elevator.call("apply_facility_power_scale", sodium_scale)
	if stairwell != null and stairwell.has_method("apply_facility_power_scale"):
		stairwell.call("apply_facility_power_scale", sodium_scale)
	if exterior_compound != null and exterior_compound.visible:
		exterior_compound.update_power_and_alarm(GameState.facility_mw, GameState.is_redline(), delta)

	# Keep subtle sump-drain cool ambient lift tied to facility power so blackouts drop to true darkness
	var sump_em_scale: float = clampf(sodium_scale, 0.06, 1.0)
	if absf(sump_em_scale - _last_sump_em_scale) > 0.005:
		_last_sump_em_scale = sump_em_scale
		var sump_em_col: Color = Color(0.011 * sump_em_scale, 0.016 * sump_em_scale, 0.021 * sump_em_scale, 1.0)
		for smat: ShaderMaterial in _sump_fog_materials:
			if smat != null:
				smat.set_shader_parameter("fog_emission", sump_em_col)

	# Subtle 50Hz failing-ballast flicker on rear РСП high-bay fixture index 7 (Z = -16.0, X = +4.8)
	var ballast_mult: float = _compute_failing_ballast_factor(_time_acc)
	if is_instance_valid(_flickering_highbay_spot):
		_flickering_highbay_spot.light_energy *= ballast_mult
	if is_instance_valid(_flickering_highbay_halo):
		_flickering_highbay_halo.light_energy *= ballast_mult
	if is_instance_valid(_flickering_lamp_bulb):
		var bulb_mat: StandardMaterial3D = _flickering_lamp_bulb.material_override as StandardMaterial3D
		if bulb_mat != null:
			bulb_mat.emission_energy_multiplier = _flickering_bulb_base_emission * sodium_scale * ballast_mult

	# Sickly mercury-green caged catwalk fluorescents (with realistic dying-starter flicker on marked tubes!)
	for fl_rig: Dictionary in _catwalk_fl_rigs:
		var fl_spot: SpotLight3D = fl_rig["spot"] as SpotLight3D
		var fl_mat: StandardMaterial3D = fl_rig["mat"] as StandardMaterial3D
		var fl_mult: float = 1.0
		if bool(fl_rig["flickers"]):
			fl_mult = _compute_failing_ballast_factor(_time_acc + float(fl_rig["phase"]))
		if is_instance_valid(fl_spot):
			fl_spot.light_energy = float(fl_rig["base"]) * sodium_scale * fl_mult
		if fl_mat != null:
			fl_mat.emission_energy_multiplier = 1.45 * sodium_scale * fl_mult

	# Surgical crimson beacon omni lights + physical rotating parabolic reflector sweep!
	var redline_boost: float = 1.38 if GameState.is_redline() else 1.0
	var rotor_speed: float = 6.2 if GameState.is_redline() else 3.4
	for r_idx: int in range(_stanchion_rotors.size()):
		var r_node: Node3D = _stanchion_rotors[r_idx]
		if is_instance_valid(r_node):
			r_node.rotation.y += delta * rotor_speed * (1.0 if (r_idx % 2 == 0) else -0.88)

	for idx: int in range(_beacon_lights.size()):
		var b: OmniLight3D = _beacon_lights[idx]
		if not is_instance_valid(b):
			continue
		var base_e: float = 3.1
		if b.name.begins_with("AirlockBeacon"):
			base_e = 1.85
		elif b.name == "TurbineBeaconLight_0" or b.name == "TurbineBeaconLight_1":
			base_e = 3.8
		var pulse: float = 0.88 + 0.12 * sin(_time_acc * 4.8 + float(idx) * 1.4)
		b.light_energy = base_e * redline_boost * pulse

	if reactor_hall != null:
		var chatter: float = 0.85 if GameState.is_redline() else clampf((GameState.core_temp - 550.0) / 400.0, 0.0, 1.0)
		reactor_hall.set_redline_chatter(chatter)


func _compute_failing_ballast_factor(t: float) -> float:
	# Gentle 50Hz AC warmth ripple + restrained starter sag (never strobes like broken geometry)
	var buzz_50hz: float = 0.5 + 0.5 * sin(t * TAU * 50.0)
	var saw_a: float = fmod(t * 0.29, 1.0)
	var dip_a: float = smoothstep(0.0, 0.08, saw_a) * (1.0 - smoothstep(0.08, 0.24, saw_a))
	var dip_depth: float = clampf(dip_a * 0.36, 0.0, 0.36)
	return clampf((1.0 - 0.03 * buzz_50hz) * (1.0 - dip_depth), 0.58, 1.0)


func _register_facility_light(light_node: Light3D, base_energy: float) -> void:
	if light_node == null:
		return
	_facility_lights.append({"light": light_node, "base": base_energy})


func _build_hall_lighting_rig() -> void:
	if hall_shell == null or dynamic_lights_root == null:
		return

	_facility_lights.clear()
	_corridor_flicker_rig.clear()
	_beacon_lights.clear()
	_stanchion_rotors.clear()
	_catwalk_fl_rigs.clear()
	_catwalk_sconce_entries.clear()
	if vestibule_light != null:
		vestibule_light.light_color = Color("#eda962")
		vestibule_light.light_energy = 3.6
		vestibule_light.omni_range = 6.5
		vestibule_light.omni_attenuation = 1.75
	_register_facility_light(vestibule_light, 3.6)
	if bulkhead_rim_spot != null:
		bulkhead_rim_spot.light_color = Color("#eda962")
		bulkhead_rim_spot.spot_range = 8.5
		bulkhead_rim_spot.spot_angle = 36.0
		bulkhead_rim_spot.spot_attenuation = 1.85
		bulkhead_rim_spot.light_energy = 14.0
	_register_facility_light(bulkhead_rim_spot, 14.0)
	if valve_accent_spot != null:
		valve_accent_spot.visible = false
		valve_accent_spot.light_energy = 0.0
	if approach_hallway != null:
		# Goldilocks localized pool balance (2.60x) keeps unified #eda962 dim warm pools & CAD props identical under ambient=0.095
		const HALLWAY_DARK_COMP: float = 2.60
		for cl_entry: Dictionary in approach_hallway.get_facility_lights():
			var comp_entry: Dictionary = cl_entry.duplicate()
			comp_entry["base"] = float(comp_entry.get("base", 0.0)) * HALLWAY_DARK_COMP
			_facility_lights.append(comp_entry)
		var raw_flicker: Dictionary = approach_hallway.get_flicker_rig()
		if not raw_flicker.is_empty():
			_corridor_flicker_rig = raw_flicker.duplicate()
			_corridor_flicker_rig["base"] = float(_corridor_flicker_rig.get("base", 15.0)) * HALLWAY_DARK_COMP
			_corridor_flicker_rig["bounce_base"] = float(_corridor_flicker_rig.get("bounce_base", 0.45)) * HALLWAY_DARK_COMP
	if north_hallway != null:
		for nh_entry: Dictionary in north_hallway.get_facility_lights():
			_facility_lights.append(nh_entry)
		for nb: OmniLight3D in north_hallway.get_beacon_lights():
			_beacon_lights.append(nb)
	if reactor_hall != null:
		for rl_entry: Dictionary in reactor_hall.get_facility_lights():
			_facility_lights.append(rl_entry)
		for rb: OmniLight3D in reactor_hall.get_beacon_lights():
			_beacon_lights.append(rb)
	if elevator != null:
		for el_entry: Dictionary in elevator.get_facility_lights():
			_facility_lights.append(el_entry)
	if spare_parts_workshop != null:
		for ws_entry: Dictionary in spare_parts_workshop.get_facility_lights():
			_facility_lights.append(ws_entry)

	# 1. Surgical Crimson Turbine Safety Beacons (tighter omni falloff + physical rotating volumetric sweep beams!)
	var beacons: Array[Vector3] = hall_shell.get_beacon_positions()
	for i: int in range(beacons.size()):
		var b_light: OmniLight3D = OmniLight3D.new()
		b_light.name = "TurbineBeaconLight_%d" % i
		b_light.position = beacons[i]
		b_light.light_color = Sector84Types.COLOR_ALARM_RED
		b_light.light_energy = 3.8 if i < 2 else 3.1
		b_light.omni_range = 5.4
		b_light.omni_attenuation = 2.10
		b_light.light_specular = 2.8
		b_light.light_volumetric_fog_energy = 0.0 if i == 2 else 0.72
		b_light.shadow_enabled = false
		_apply_light_distance_fade(b_light, 42.0, 10.0)
		dynamic_lights_root.add_child(b_light)
		_beacon_lights.append(b_light)

	# Attach sweeping volumetric crimson beams to front & mid-hall rotating beacon stanchion reflectors!
	# Rotor 3 (3.48, 2.73, -3.50) sweeps directly across K-500 HP Relief steam plume; rotor 1 sweeps PTN-1!
	_stanchion_rotors = hall_shell.get_stanchion_beacon_rotors()
	for r_idx: int in [0, 1, 3]:
		if r_idx >= _stanchion_rotors.size():
			continue
		var rotor: Node3D = _stanchion_rotors[r_idx]
		if not is_instance_valid(rotor):
			continue
		var sweep: SpotLight3D = SpotLight3D.new()
		sweep.name = "StanchionBeaconSweep_%d" % r_idx
		sweep.light_color = Sector84Types.COLOR_ALARM_RED
		sweep.light_energy = 28.0 if r_idx == 3 else 18.0
		sweep.spot_range = 16.5
		sweep.spot_angle = 32.0 if r_idx == 3 else 24.0
		sweep.spot_attenuation = 1.40
		sweep.light_specular = 2.4
		sweep.light_volumetric_fog_energy = 0.85
		sweep.shadow_enabled = false
		sweep.rotation_degrees = Vector3(18.0 if r_idx == 3 else 9.0, 0.0, 0.0)
		_apply_light_distance_fade(sweep, 42.0, 10.0)
		rotor.add_child(sweep)

	# 2. Upgraded East Clerestory Window-Mullion Gobo Shadow-Sliced Volumetric Shafts!
	# Bays [2, 4, 6] align directly with PTN-1, K-500 HP Crossover, and TG-SN intermittent steam stacks.
	# Real gobo-projected shadow-sliced 3D-noise FogVolumes take lead while old additive mesh cones drop ~75%!
	_godray_materials.clear()
	_fog_materials.clear()
	_sump_fog_materials.clear()
	for occ: OccluderInstance3D in _b1_occluders:
		if is_instance_valid(occ):
			occ.occluder = null
	_b1_occluders.clear()
	_b1_zone_nodes.clear()
	_b1_zone_visible.clear()
	_facility_occluders_root = null
	_catwalk_sconce_entries.clear()
	_catwalk_fl_rigs.clear()
	_fuse_carry_ctrl = null
	_inventory_ctrl = null
	_world_items_root = null
	_fuse_debug_menu = null
	var clerestories: Array[Vector3] = hall_shell.get_clerestory_centers()
	var godray_sh: Shader = load(PATH_GODRAY_SHADER) as Shader
	var gobo_tex: Texture2D = Sector84Volumetrics.load_clerestory_gobo()
	var louver_gobo: Texture2D = Sector84Volumetrics.load_louver_fluorescent_gobo()
	var highbay_gobo: Texture2D = Sector84Volumetrics.load_highbay_cage_gobo()
	var desk_ies_gobo: Texture2D = Sector84Volumetrics.load_desk_lamp_ies_gobo()
	var shared_shaft_mesh: ArrayMesh = _build_godray_frustum_mesh(2.45, 1.55, 4.20, 2.75, 18.0, 28)
	var twilight_specs: Array[Array] = [
		[2, Vector3(1.8, 3.2, 6.4), 104.0, 9.2, true, 0.048],
		[4, Vector3(-0.6, 3.0, -3.8), 110.0, 9.6, true, 0.048],
		[6, Vector3(0.4, 3.2, -20.2), 84.0, 7.6, false, 0.042],
	]
	for tspec: Array in twilight_specs:
		var bay_i: int = int(tspec[0])
		if bay_i < 0 or bay_i >= clerestories.size():
			continue
		var cpos: Vector3 = clerestories[bay_i]
		var ray_origin: Vector3 = cpos + Vector3(0.35, 0.45, 0.0)
		var ray_target: Vector3 = tspec[1] as Vector3

		var ray_spot: SpotLight3D = SpotLight3D.new()
		ray_spot.name = "ClerestoryGodRaySpot_%d" % bay_i
		ray_spot.look_at_from_position(ray_origin, ray_target, Vector3.UP)
		ray_spot.light_color = Color("#72a4cc")
		ray_spot.light_energy = float(tspec[2])
		ray_spot.spot_range = 24.0
		ray_spot.spot_angle = 34.0
		ray_spot.spot_attenuation = 1.55
		ray_spot.light_specular = 1.25
		ray_spot.light_volumetric_fog_energy = float(tspec[3])
		if gobo_tex != null:
			ray_spot.light_projector = gobo_tex
		ray_spot.shadow_enabled = bool(tspec[4])
		if ray_spot.shadow_enabled:
			ray_spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
			ray_spot.light_size = 0.35
			ray_spot.shadow_blur = 1.50
		ray_spot.shadow_bias = 0.05
		_apply_light_distance_fade(ray_spot, 58.0, 12.0, 48.0 if bool(tspec[4]) else -1.0)
		dynamic_lights_root.add_child(ray_spot)

		# 2-octave counter-drifting 3D-noise shaft FogVolume with smooth UVW edge/ellipsoid falloff (zero seams!)
		var shaft_dir: Vector3 = (ray_target - ray_origin).normalized()
		var fog_vol: FogVolume = FogVolume.new()
		fog_vol.name = "ClerestoryShaftHaze_%d" % bay_i
		fog_vol.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
		fog_vol.size = Vector3(6.2, 4.8, 16.5)
		var fog_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
			Color("#6f9ec4"),
			0.036,
			Vector3(0.11, 0.11, 0.11),
			Vector3(0.24, 0.22, 0.24),
			Vector3(-0.032, 0.068, -0.024),
			Vector3(0.044, 0.098, 0.036),
			Vector3(0.24, 0.22, 0.20),
			0.14,
			0.62,
			1.10,
			0.78,
			0.24,
			1.72
		)
		fog_mat.set_shader_parameter("noise_low", 0.24)
		fog_mat.set_shader_parameter("noise_high", 0.80)
		fog_vol.material = fog_mat
		fog_vol.look_at_from_position(ray_origin + shaft_dir * 10.2, ray_origin + shaft_dir * 18.4, Vector3.UP)
		dynamic_lights_root.add_child(fog_vol)
		_fog_materials.append(fog_mat)

		# Whisper-soft crepuscular window halo (~75% reduced so real shadow-sliced volumetric beams lead!)
		if godray_sh != null:
			var ray_mat: ShaderMaterial = ShaderMaterial.new()
			ray_mat.shader = godray_sh
			ray_mat.set_shader_parameter("ray_color", Color("#6b9ec8"))
			ray_mat.set_shader_parameter("ray_core_color", Color("#a8cce6"))
			ray_mat.set_shader_parameter("ray_intensity", float(tspec[5]))
			ray_mat.set_shader_parameter("edge_falloff", 2.05)
			ray_mat.set_shader_parameter("entry_fade_end", 0.24)
			ray_mat.set_shader_parameter("length_falloff", 1.24)
			ray_mat.set_shader_parameter("depth_fade_distance", 1.90)
			ray_mat.set_shader_parameter("near_fade_start", 1.20)
			ray_mat.set_shader_parameter("near_fade_end", 4.20)
			ray_mat.set_shader_parameter("mullion_count", 5.0)
			ray_mat.set_shader_parameter("mullion_contrast", 0.64)
			ray_mat.set_shader_parameter("haze_drift_speed", 0.032)
			ray_mat.set_shader_parameter("shaft_seed", float(bay_i) * 3.7 + 1.1)
			_godray_materials.append(ray_mat)

			var shaft_mi: MeshInstance3D = MeshInstance3D.new()
			shaft_mi.name = "ClerestoryCrepuscularShaft_%d" % bay_i
			shaft_mi.mesh = shared_shaft_mesh
			shaft_mi.material_override = ray_mat
			shaft_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			shaft_mi.look_at_from_position(cpos + Vector3(0.40, 0.0, 0.0), ray_target, Vector3.UP)
			dynamic_lights_root.add_child(shaft_mi)

	# 2A. Low 0.0-0.85m Floor-Drain Sump FogVolume Pockets hugging the wet turbine trenches (zero seams!)
	var sump_specs: Array[Array] = [
		["SumpTrenchFog_EastAisle", Vector3(5.80, 0.425, 2.50), Vector3(2.80, 0.85, 36.0), Vector3(0.24, 0.12, 0.12)],
		["SumpTrenchFog_WestAisle", Vector3(-5.80, 0.425, 2.50), Vector3(2.80, 0.85, 36.0), Vector3(0.24, 0.12, 0.12)],
		["SumpTrenchFog_EntryCross", Vector3(0.0, 0.425, 22.40), Vector3(11.4, 0.85, 2.60), Vector3(0.20, 0.12, 0.26)],
	]
	for sspec: Array in sump_specs:
		var s_fog: FogVolume = FogVolume.new()
		s_fog.name = str(sspec[0])
		s_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
		s_fog.position = sspec[1] as Vector3
		s_fog.size = sspec[2] as Vector3
		var s_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
			Color("#94b8c8"),
			0.240,
			Vector3(0.26, 0.42, 0.22),
			Vector3(0.52, 0.76, 0.44),
			Vector3(-0.180, 0.105, -0.260),
			Vector3(0.145, 0.072, 0.220),
			sspec[3] as Vector3,
			0.08,
			0.48,
			1.35,
			0.0,
			0.06,
			2.35,
			Color(0.011, 0.016, 0.021, 1.0)
		)
		s_mat.set_shader_parameter("noise_low", 0.28)
		s_mat.set_shader_parameter("noise_high", 0.78)
		s_fog.material = s_mat
		dynamic_lights_root.add_child(s_fog)
		_fog_materials.append(s_mat)
		_sump_fog_materials.append(s_mat)

	# 2B. Restrained High-Altitude Moonlight Rim so crane girders & cathedral trusses separate dramatically from #050709 roof darkness!
	var rim_specs: Array[Array] = [
		["MoonlightCraneUndersideRim", Vector3(10.8, 7.35, 11.5), Vector3(-2.0, 10.6, 3.2), 22.0],
		["MoonlightTrussUndersideRim", Vector3(10.8, 7.65, -2.5), Vector3(-3.0, 12.2, -10.5), 20.0],
	]
	for rspec: Array in rim_specs:
		var rim_spot: SpotLight3D = SpotLight3D.new()
		rim_spot.name = str(rspec[0])
		rim_spot.position = rspec[1] as Vector3
		rim_spot.look_at_from_position(rim_spot.position, rspec[2] as Vector3, Vector3.UP)
		rim_spot.light_color = Color("#6f9ec4")
		rim_spot.light_energy = float(rspec[3])
		rim_spot.spot_range = 32.0
		rim_spot.spot_angle = 48.0
		rim_spot.spot_attenuation = 1.45
		rim_spot.light_specular = 1.6
		rim_spot.light_volumetric_fog_energy = 0.0
		rim_spot.shadow_enabled = false
		_apply_light_distance_fade(rim_spot, 58.0, 12.0)
		dynamic_lights_root.add_child(rim_spot)

	# 2C. Tight Subdued Side-Catwalk Fluorescents (foreground left bay dead so left pipe wall drops into deep shadow!)
	var fl_fixtures: Array[Dictionary] = hall_shell.get_catwalk_fluorescent_fixtures()
	for fi: int in range(fl_fixtures.size()):
		var fdata: Dictionary = fl_fixtures[fi]
		var fl_mat_ref: StandardMaterial3D = fdata["mat"] as StandardMaterial3D
		if fi == 0:
			if fl_mat_ref != null:
				fl_mat_ref.emission_enabled = false
				fl_mat_ref.albedo_color = Color("#1c2220")
			continue
		var fl_spot: SpotLight3D = SpotLight3D.new()
		fl_spot.name = "CatwalkMercuryFluorescent_%d" % fi
		fl_spot.position = fdata["pos"] as Vector3
		fl_spot.look_at_from_position(fl_spot.position, fdata["target"] as Vector3, Vector3.UP)
		fl_spot.light_color = Color("#92c2a8")
		fl_spot.light_energy = _catwalk_fl_energy_cur
		fl_spot.spot_range = 8.5
		fl_spot.spot_angle = 36.0
		fl_spot.spot_attenuation = 1.75
		fl_spot.light_specular = 0.35
		fl_spot.light_volumetric_fog_energy = 0.0
		if louver_gobo != null:
			fl_spot.light_projector = louver_gobo
		fl_spot.shadow_enabled = true
		fl_spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
		fl_spot.shadow_bias = 0.04
		fl_spot.shadow_normal_bias = 1.4
		fl_spot.light_size = 0.20
		fl_spot.shadow_blur = 1.50
		_apply_light_distance_fade(fl_spot, 42.0, 10.0, 28.0)
		dynamic_lights_root.add_child(fl_spot)
		_catwalk_fl_rigs.append({
			"spot": fl_spot,
			"base": _catwalk_fl_energy_cur,
			"flickers": bool(fdata["flickers"]),
			"mat": fl_mat_ref,
			"phase": float(fdata["phase"]),
		})

	# 2D. Warm Dim Overhead Catwalk Sconces (soft 2200K tungsten pools illuminating railings, grating & upper bays)
	var catwalk_sconces: Array[Dictionary] = hall_shell.get_catwalk_overhead_sconces()
	var registered_sconce_mat: bool = false
	for si: int in range(catwalk_sconces.size()):
		var sc_data: Dictionary = catwalk_sconces[si]
		if not bool(sc_data.get("lit", false)):
			continue
		var sc_spot: SpotLight3D = SpotLight3D.new()
		sc_spot.name = "CatwalkWarmSconceSpot_%02d" % si
		sc_spot.position = sc_data["pos"] as Vector3
		sc_spot.look_at_from_position(sc_spot.position, sc_data["target"] as Vector3, Vector3.UP)
		sc_spot.light_color = Color("#ffaa50")
		sc_spot.light_energy = _catwalk_sconce_energy_cur
		sc_spot.spot_range = 13.0
		sc_spot.spot_angle = 76.0
		sc_spot.spot_attenuation = 1.25
		sc_spot.light_specular = _catwalk_sconce_spec_cur
		sc_spot.light_volumetric_fog_energy = 0.0
		sc_spot.shadow_enabled = true
		sc_spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
		sc_spot.shadow_bias = 0.04
		sc_spot.shadow_normal_bias = 1.4
		sc_spot.light_size = 0.16
		sc_spot.shadow_blur = 1.45
		_apply_light_distance_fade(sc_spot, 44.0, 10.0, 34.0)
		dynamic_lights_root.add_child(sc_spot)

		var sc_entry: Dictionary = {"light": sc_spot, "base": _catwalk_sconce_energy_cur}
		if not registered_sconce_mat:
			var sc_mat: StandardMaterial3D = sc_data.get("mat") as StandardMaterial3D
			if sc_mat != null:
				sc_entry["mat"] = sc_mat
				sc_entry["base_em"] = 2.65
				registered_sconce_mat = true
		_facility_lights.append(sc_entry)
		_catwalk_sconce_entries.append(sc_entry)

	# 3. 10 Soviet РСП High-Bay Bell Fixtures: Staggered dead ([0, 3, 9]) + 7 lit w/ warm dim ceiling halos (#ffaa50) & sodium cones!
	_flickering_highbay_spot = null
	_flickering_highbay_halo = null
	_flickering_lamp_bulb = hall_shell.get_flickering_lamp_bulb()
	if is_instance_valid(_flickering_lamp_bulb):
		var flicker_mat: StandardMaterial3D = _flickering_lamp_bulb.material_override as StandardMaterial3D
		if flicker_mat != null:
			_flickering_bulb_base_emission = flicker_mat.emission_energy_multiplier

	var dead_globe_mat: StandardMaterial3D = StandardMaterial3D.new()
	dead_globe_mat.albedo_color = Color("#15181a")
	dead_globe_mat.emission_enabled = false
	dead_globe_mat.roughness = 0.56

	var dead_indices: Array[int] = [0, 3, 9]
	var dim_indices: Array[int] = [2, 6]
	var lamps: Array[Vector3] = hall_shell.get_highbay_lamp_positions()
	for i: int in range(lamps.size()):
		if i in dead_indices:
			var dead_globe: MeshInstance3D = hall_shell.get_node_or_null("HighBayCagedLamps/RSPHighBay_%02d/FrostedGlobe" % i) as MeshInstance3D
			if dead_globe != null:
				dead_globe.material_override = dead_globe_mat
			continue

		var is_dim_bell: bool = (i in dim_indices)
		var spot: SpotLight3D = SpotLight3D.new()
		spot.name = "HighBaySodiumSpot_%d" % i
		spot.position = lamps[i] - Vector3(0.0, 0.16, 0.0)
		spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		spot.light_color = Color("#ffaa50") if is_dim_bell else Color("#ff9836")
		var spot_energy: float = (38.0 if is_dim_bell else 175.0) * 1.28
		spot.light_energy = spot_energy
		spot.spot_range = 16.5 if is_dim_bell else 19.5
		spot.spot_angle = 48.0 if is_dim_bell else (50.0 if i == 7 else 38.0)
		spot.spot_attenuation = 1.65 if is_dim_bell else 1.90
		spot.light_specular = 1.25 if is_dim_bell else 2.0
		spot.light_volumetric_fog_energy = 0.0 if (is_dim_bell or i == 8) else (0.65 if i == 7 else 2.2)
		if highbay_gobo != null:
			spot.light_projector = highbay_gobo
		spot.shadow_enabled = (i == 1 or i == 5)
		if spot.shadow_enabled:
			spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
			spot.light_size = 0.28
			spot.shadow_blur = 1.45
		spot.shadow_bias = 0.06
		_apply_light_distance_fade(spot, 58.0, 12.0, 54.0 if spot.shadow_enabled else -1.0)
		dynamic_lights_root.add_child(spot)
		_register_facility_light(spot, spot_energy)
		if i == 7:
			_flickering_highbay_spot = spot

		var halo: OmniLight3D = OmniLight3D.new()
		halo.name = "HighBayWarmHalo_%d" % i
		halo.position = lamps[i] + Vector3(0.0, 0.16, 0.0)
		halo.light_color = Color("#ffaa50")
		halo.light_energy = 4.8
		halo.omni_range = 8.8
		halo.omni_attenuation = 1.55
		halo.light_specular = 1.20
		halo.light_volumetric_fog_energy = 0.0
		halo.shadow_enabled = false
		_apply_light_distance_fade(halo, 58.0, 12.0)
		dynamic_lights_root.add_child(halo)
		_register_facility_light(halo, 4.8)
		if i == 7:
			_flickering_highbay_halo = halo

	# 4. Tight Warm Sodium (#ff9836) Work-Zone Pool over PTN-1 Skid & Mechanic's Cart
	var ptn1_work_spot: SpotLight3D = SpotLight3D.new()
	ptn1_work_spot.name = "PTN1WorkZoneSodiumSpot"
	ptn1_work_spot.position = Vector3(6.65, 5.35, 11.95)
	ptn1_work_spot.look_at_from_position(ptn1_work_spot.position, Vector3(7.95, 1.05, 9.80), Vector3.UP)
	ptn1_work_spot.light_color = Color("#ff9836")
	ptn1_work_spot.light_energy = 84.0
	ptn1_work_spot.spot_range = 11.5
	ptn1_work_spot.spot_angle = 38.0
	ptn1_work_spot.spot_attenuation = 1.80
	ptn1_work_spot.light_specular = 1.85
	ptn1_work_spot.light_volumetric_fog_energy = 1.8
	if desk_ies_gobo != null:
		ptn1_work_spot.light_projector = desk_ies_gobo
	ptn1_work_spot.shadow_enabled = false
	_apply_light_distance_fade(ptn1_work_spot, 42.0, 10.0)
	dynamic_lights_root.add_child(ptn1_work_spot)
	_register_facility_light(ptn1_work_spot, 84.0)

	# 4B. Tight Steep Warm Sodium (#ff9836) Hero Cone strictly on K-500 Front Exciter Dome, Brass Nameplate & Upper Stairs (zero apron spill!)
	var exciter_spot: SpotLight3D = SpotLight3D.new()
	exciter_spot.name = "K500ExciterHeroSpot"
	exciter_spot.position = Vector3(-0.6, 8.2, 13.8)
	exciter_spot.look_at_from_position(exciter_spot.position, Vector3(0.0, 2.35, 11.4), Vector3.UP)
	exciter_spot.light_color = Color("#ff9836")
	exciter_spot.light_energy = 114.0
	exciter_spot.spot_range = 13.5
	exciter_spot.spot_angle = 26.0
	exciter_spot.spot_attenuation = 1.95
	exciter_spot.light_specular = 1.90
	exciter_spot.light_volumetric_fog_energy = 1.6
	if desk_ies_gobo != null:
		exciter_spot.light_projector = desk_ies_gobo
	exciter_spot.shadow_enabled = false
	_apply_light_distance_fade(exciter_spot, 42.0, 10.0)
	dynamic_lights_root.add_child(exciter_spot)
	_register_facility_light(exciter_spot, 114.0)

	# 5. Rectangular Godot 4.7 AreaLight3D Wall Bounce Fill over the 6kV HV Switchgear Bay (tightly dimmed)
	var hv_area: AreaLight3D = AreaLight3D.new()
	hv_area.name = "HVSwitchgearBayAreaLight"
	hv_area.position = Vector3(9.6, 3.05, 16.65)
	hv_area.look_at_from_position(hv_area.position, Vector3(11.8, 1.55, 16.65), Vector3.UP)
	hv_area.light_color = Color("#f0b46e")
	hv_area.light_energy = 1.45
	hv_area.area_size = Vector2(2.6, 1.2)
	hv_area.area_range = 4.4
	hv_area.area_attenuation = 1.50
	hv_area.area_normalize_energy = true
	hv_area.light_volumetric_fog_energy = 0.0
	hv_area.light_cull_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	hv_area.shadow_enabled = false
	_apply_light_distance_fade(hv_area, 42.0, 10.0)
	dynamic_lights_root.add_child(hv_area)
	_register_facility_light(hv_area, 1.45)

	# 6. Gentle AreaLight3D Fill on the 128-Part Fire Station Board Bay (Z = 19.0)
	var fs_area: AreaLight3D = AreaLight3D.new()
	fs_area.name = "FireStationBoardAreaLight"
	fs_area.position = Vector3(9.45, 2.75, 19.00)
	fs_area.look_at_from_position(fs_area.position, Vector3(10.94, 1.65, 19.00), Vector3.UP)
	fs_area.light_color = Color("#f0b46e")
	fs_area.light_energy = 1.95
	fs_area.area_size = Vector2(1.4, 0.8)
	fs_area.area_range = 3.8
	fs_area.area_attenuation = 1.50
	fs_area.area_normalize_energy = true
	fs_area.light_volumetric_fog_energy = 0.0
	fs_area.light_cull_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	fs_area.shadow_enabled = false
	_apply_light_distance_fade(fs_area, 42.0, 10.0)
	dynamic_lights_root.add_child(fs_area)
	_register_facility_light(fs_area, 1.95)


static func _apply_light_distance_fade(light: Light3D, begin_m: float, length_m: float, shadow_m: float = -1.0) -> void:
	light.distance_fade_enabled = true
	light.distance_fade_begin = begin_m
	light.distance_fade_length = length_m
	if shadow_m > 0.0:
		light.distance_fade_shadow = shadow_m


static func _build_godray_frustum_mesh(
	rx0: float,
	ry0: float,
	rx1: float,
	ry1: float,
	length: float,
	segs: int = 24
) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step_ang: float = TAU / float(segs)
	for i: int in range(segs):
		var a0: float = float(i) * step_ang
		var a1: float = float(i + 1) * step_ang
		var u0: float = float(i) / float(segs)
		var u1: float = float(i + 1) / float(segs)

		var c0: float = cos(a0)
		var s0: float = sin(a0)
		var c1: float = cos(a1)
		var s1: float = sin(a1)

		var p00: Vector3 = Vector3(c0 * rx0, s0 * ry0, 0.0)
		var p10: Vector3 = Vector3(c1 * rx0, s1 * ry0, 0.0)
		var p11: Vector3 = Vector3(c1 * rx1, s1 * ry1, -length)
		var p01: Vector3 = Vector3(c0 * rx1, s0 * ry1, -length)

		var slope_x: float = (rx1 - rx0) / maxf(length, 0.001)
		var slope_y: float = (ry1 - ry0) / maxf(length, 0.001)
		var rx_mid: float = maxf((rx0 + rx1) * 0.5, 0.01)
		var ry_mid: float = maxf((ry0 + ry1) * 0.5, 0.01)
		var n0: Vector3 = Vector3(c0 / rx_mid, s0 / ry_mid, (c0 * c0 * slope_x / rx_mid) + (s0 * s0 * slope_y / ry_mid)).normalized()
		var n1: Vector3 = Vector3(c1 / rx_mid, s1 / ry_mid, (c1 * c1 * slope_x / rx_mid) + (s1 * s1 * slope_y / ry_mid)).normalized()
		var ref_n: Vector3 = (n0 + n1).normalized()

		# Ensure clockwise front-face winding (outward faces visible under cull_back!)
		var cross_test: Vector3 = (p10 - p00).cross(p11 - p00)
		if cross_test.dot(ref_n) > 0.0:
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)
			st.set_normal(n1); st.set_uv(Vector2(u1, 0.0)); st.add_vertex(p10)

			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n0); st.set_uv(Vector2(u0, 1.0)); st.add_vertex(p01)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)
		else:
			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n1); st.set_uv(Vector2(u1, 0.0)); st.add_vertex(p10)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)

			st.set_normal(n0); st.set_uv(Vector2(u0, 0.0)); st.add_vertex(p00)
			st.set_normal(n1); st.set_uv(Vector2(u1, 1.0)); st.add_vertex(p11)
			st.set_normal(n0); st.set_uv(Vector2(u0, 1.0)); st.add_vertex(p01)
	return st.commit()


func _configure_qa_camera_shots() -> void:
	_qa_shots = [
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_01_bulkhead_doorway_hero.png",
			"pos": Vector3(0.05, 1.66, 26.28),
			"target": Vector3(0.65, 2.75, 4.0),
			"fov": 72.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_02_exciter_tripod_closeup.png",
			"pos": Vector3(3.05, 2.85, 13.75),
			"target": Vector3(0.35, 2.55, 9.60),
			"fov": 58.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_03_wet_aisle_reflections.png",
			"pos": Vector3(5.35, 1.48, 17.50),
			"target": Vector3(4.10, 1.65, -8.50),
			"fov": 62.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_04_dark_truss_steam_overview.png",
			"pos": Vector3(-9.10, 6.20, 15.20),
			"target": Vector3(3.60, 4.60, -5.50),
			"fov": 68.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_05_hv_switchgear_drums_closeup.png",
			"pos": Vector3(8.15, 1.85, 19.35),
			"target": Vector3(11.96, 1.65, 16.55),
			"fov": 58.0,
			"hv_open": 0.65,
			"hv_sparks": true,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_06_ptn1_cart_pipe_gallery_closeup.png",
			"pos": Vector3(4.55, 2.35, 13.40),
			"target": Vector3(8.10, 1.55, 8.20),
			"fov": 58.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_07_approach_hallway_hero.png",
			"pos": Vector3(0.0, 1.66, 48.0),
			"target": Vector3(0.0, 1.70, 25.0),
			"fov": 72.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_08_dosimetry_vestibule.png",
			"pos": Vector3(-0.75, 1.60, 37.8),
			"target": Vector3(0.20, 1.55, 26.2),
			"fov": 62.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_09_north_radiation_airlock.png",
			"pos": Vector3(0.65, 1.68, -26.80),
			"target": Vector3(-0.15, 1.55, -45.0),
			"fov": 66.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_10_reactor_hall_elena_wide.png",
			"pos": Vector3(5.40, 2.40, -39.40 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(-0.90, 2.50, -55.80 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 72.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_11_elena_tiles_open_channel.png",
			"pos": Vector3(4.65, 1.75, -48.10 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(2.38, 0.22, -50.85 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 52.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_12_spent_fuel_pool_cask.png",
			"pos": Vector3(4.60, 2.55, -45.40 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(6.40, 1.10, -53.50 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 66.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_13_fire_station_switchgear_qc.png",
			"pos": Vector3(7.60, 1.68, 19.25),
			"target": Vector3(10.94, 1.52, 18.80),
			"fov": 52.0,
			"hv_open": 0.65,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_chiaroscuro_14_decon_cart_pool_stand_qc.png",
			"pos": Vector3(3.20, 1.68, -45.20 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(9.40, 1.45, -41.40 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 62.0,
			"hv_open": 0.0,
			"hv_sparks": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_fix_15_bulkhead_door_open_qc.png",
			"pos": Vector3(-1.35, 1.66, 28.85),
			"target": Vector3(0.05, 1.55, 25.40),
			"fov": 66.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
		},
		{
			"file": "res://.qa_shots/turbine_hall_fix_16_bulkhead_door_closed_qc.png",
			"pos": Vector3(1.55, 1.66, 23.10),
			"target": Vector3(-0.15, 1.52, 25.90),
			"fov": 64.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.0,
		},
		{
			"file": "res://.qa_shots/turbine_hall_fix_17_dado_wall_rust_qc.png",
			"pos": Vector3(-0.65, 1.48, 30.85),
			"target": Vector3(-2.65, 1.18, 28.40),
			"fov": 58.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
		},
		{
			"file": "res://.qa_shots/turbine_hall_fix_18_overhead_steam_pipes_crane_qc.png",
			"pos": Vector3(4.80, 3.20, 11.40),
			"target": Vector3(8.45, 7.60, 6.20),
			"fov": 62.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
		},
		{
			"file": "res://.qa_shots/turbine_hall_overhaul_19_airlock_doors_closed_north.png",
			"pos": Vector3(0.0, 1.58, -50.15),
			"target": Vector3(0.0, 1.62, -53.62),
			"fov": 62.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 0.0,
		},
		{
			"file": "res://.qa_shots/turbine_hall_overhaul_20_airlock_doors_closed_turbine_side.png",
			"pos": Vector3(0.0, 1.66, -26.40),
			"target": Vector3(0.0, 1.68, -30.40),
			"fov": 64.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"airlock_0": 0.0,
			"airlock_1": 0.0,
		},
		{
			"file": "res://.qa_shots/turbine_hall_overhaul_21_airlock_interior_spawn.png",
			"pos": Vector3(-0.92, 1.62, -30.80),
			"target": Vector3(0.35, 1.52, -35.80),
			"fov": 72.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"airlock_0": 0.9756,
			"airlock_1": 1.0,
		},
		{
			"file": "res://.qa_shots/turbine_hall_overhaul_22_vestibule_looking_south_hallway.png",
			"pos": Vector3(0.0, 1.66, 26.85),
			"target": Vector3(0.0, 1.56, 48.50),
			"fov": 72.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
		},
		{
			"file": "res://.qa_shots/turbine_hall_overhaul_23_hallway_side_doors_closeup.png",
			"pos": Vector3(-0.95, 1.58, 36.60),
			"target": Vector3(1.65, 1.48, 41.20),
			"fov": 62.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
		},
		{
			"file": "res://.qa_shots/turbine_hall_overhaul_24_south_entry_door_closeup.png",
			"pos": Vector3(0.0, 1.60, 46.60),
			"target": Vector3(0.0, 1.52, 50.25),
			"fov": 62.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
		},
		{
			"file": "res://.qa_shots/turbine_hall_overhaul_25_druckschott_vestibule_closed.png",
			"pos": Vector3(0.25, 1.64, 29.40),
			"target": Vector3(0.0, 1.60, 25.95),
			"fov": 64.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.0,
		},
		{
			"file": "res://.qa_shots/turbine_hall_post_26_normal_agx_lut_cas.png",
			"pos": Vector3(4.80, 1.85, 16.50),
			"target": Vector3(0.50, 2.25, -4.50),
			"fov": 64.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"rad": 0.0,
			"dof_enabled": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_post_27_rmb_zoom_dof_k500_gauges.png",
			"pos": Vector3(4.55, 2.95, 5.75),
			"target": Vector3(3.10, 2.95, 4.86),
			"fov": 38.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"rad": 0.0,
			"dof_enabled": true,
			"dof_dist": 1.70,
		},
		{
			"file": "res://.qa_shots/turbine_hall_post_28_radiation_film_snow_elena.png",
			"pos": Vector3(4.40, 1.55, -48.60 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(1.10, 0.45, -53.80 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 58.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"rad": 0.85,
			"dof_enabled": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_cad_29_dispatcher_phone_closeup.png",
			"pos": Vector3(-1.58, 1.56, 29.22),
			"target": Vector3(-2.56, 1.46, 28.60),
			"fov": 52.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"rad": 0.0,
			"dof_enabled": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_cad_30_dp6_dosimeter_closeup.png",
			"pos": Vector3(-1.62, 1.58, 27.82),
			"target": Vector3(-2.56, 1.50, 27.22),
			"fov": 52.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"rad": 0.0,
			"dof_enabled": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_catwalk_31_warm_dim_lights_qc.png",
			"pos": Vector3(-3.80, 2.75, 16.50),
			"target": Vector3(-9.20, 4.75, 1.50),
			"fov": 68.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"rad": 0.0,
			"dof_enabled": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_cad_31_operator_booth_stairs_closeup.png",
			"pos": Vector3(-3.20, 3.20, -47.20 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(-12.20, 4.40, -56.50 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 62.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"rad": 0.0,
			"dof_enabled": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_cad_32_spent_fuel_pool_water_closeup.png",
			"pos": Vector3(7.10, 2.35, -49.20 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(10.80, -0.85, -55.20 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 58.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"rad": 0.0,
			"dof_enabled": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_cad_33_corridor_clutter_bench_bucket_sho4.png",
			"pos": Vector3(-0.15, 1.24, 38.45),
			"target": Vector3(1.78, 0.65, 36.65),
			"fov": 62.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"rad": 0.0,
			"dof_enabled": false,
		},
		{
			"file": "res://.qa_shots/turbine_hall_cad_34_aptechka_medical_cabinet_closeup.png",
			"pos": Vector3(-0.35, 1.44, 40.60),
			"target": Vector3(-2.07, 1.42, 40.60),
			"fov": 54.0,
			"hv_open": 0.0,
			"hv_sparks": false,
			"bh_open": 0.915,
			"rad": 0.0,
			"dof_enabled": false,
		},
	]
	var vol_burst_shots: Array[Dictionary] = [
		# Burst 1 (t=0.0s, 0.4s, 0.8s): Locked-camera Window-Mullion Shadow-Sliced Shafts + K-500 Steam catching Red Beacon Sweep!
		{
			"file": "res://.qa_shots/vol_burst1_shaft_beacon_t00.png",
			"pos": Vector3(5.65, 4.15, 5.10),
			"target": Vector3(1.85, 5.35, -4.50),
			"fov": 68.0,
			"bh_open": 0.915,
			"rotor_3_deg": 182.0,
			"delay_sec": 0.25,
		},
		{
			"file": "res://.qa_shots/vol_burst1_shaft_beacon_t04.png",
			"pos": Vector3(5.65, 4.15, 5.10),
			"target": Vector3(1.85, 5.35, -4.50),
			"fov": 68.0,
			"bh_open": 0.915,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/vol_burst1_shaft_beacon_t08.png",
			"pos": Vector3(5.65, 4.15, 5.10),
			"target": Vector3(1.85, 5.35, -4.50),
			"fov": 68.0,
			"bh_open": 0.915,
			"delay_sec": 0.40,
		},
		# Brownout reaction check (facility_mw = 0.0 -> sodium lights drop, clerestory shafts & red beacon remain on steam!)
		{
			"file": "res://.qa_shots/vol_burst4_brownout_reaction.png",
			"pos": Vector3(5.65, 4.15, 5.10),
			"target": Vector3(1.85, 5.35, -4.50),
			"fov": 68.0,
			"bh_open": 0.915,
			"facility_mw": 0.0,
			"delay_sec": 0.25,
		},
		# Burst 2 (t=0.0s, 0.4s, 0.8s): Locked-camera Low 0.0-0.85m Sump-Drain FogVolume Drift along Wet Turbine Trench!
		{
			"file": "res://.qa_shots/vol_burst2_sump_trench_t00.png",
			"pos": Vector3(5.55, 0.68, 16.40),
			"target": Vector3(5.80, 0.34, -4.50),
			"fov": 62.0,
			"bh_open": 0.915,
			"facility_mw": 35.0,
			"delay_sec": 0.30,
		},
		{
			"file": "res://.qa_shots/vol_burst2_sump_trench_t04.png",
			"pos": Vector3(5.55, 0.68, 16.40),
			"target": Vector3(5.80, 0.34, -4.50),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/vol_burst2_sump_trench_t08.png",
			"pos": Vector3(5.55, 0.68, 16.40),
			"target": Vector3(5.80, 0.34, -4.50),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.40,
		},
		# Burst 3 (t=0.0s, 0.4s, 0.8s): Locked-camera Boiling FogVolume + Cherenkov-Lit Steam Quench over Spent Fuel Pool!
		{
			"file": "res://.qa_shots/vol_burst3_pool_cherenkov_t00.png",
			"pos": Vector3(4.85, 2.55, -47.40 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(9.45, 0.95, -54.50 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 62.0,
			"bh_open": 0.915,
			"pool_boil": true,
			"delay_sec": 2.40,
		},
		{
			"file": "res://.qa_shots/vol_burst3_pool_cherenkov_t04.png",
			"pos": Vector3(4.85, 2.55, -47.40 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(9.45, 0.95, -54.50 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/vol_burst3_pool_cherenkov_t08.png",
			"pos": Vector3(4.85, 2.55, -47.40 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(9.45, 0.95, -54.50 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.40,
		},
	]
	if _qa_vol_only:
		# Fast volumetric & before/after comparison pack
		var key_indices: Array[int] = [0, 2, 3, 6, 8, 9, 11]
		var filtered: Array[Dictionary] = []
		for ki: int in key_indices:
			if ki < _qa_shots.size():
				filtered.append(_qa_shots[ki])
		filtered.append_array(vol_burst_shots)
		_qa_shots = filtered
	else:
		_qa_shots.append_array(vol_burst_shots)
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _apply_shot_camera(shot: Dictionary) -> void:
	if entry_camera == null:
		return
	entry_camera.fov = float(shot["fov"])
	var pos: Vector3 = shot["pos"] as Vector3
	var target: Vector3 = shot["target"] as Vector3
	entry_camera.look_at_from_position(pos, target, Vector3.UP)

	if shot.has("rotor_3_deg") and _stanchion_rotors.size() > 3 and is_instance_valid(_stanchion_rotors[3]):
		_stanchion_rotors[3].rotation.y = deg_to_rad(float(shot["rotor_3_deg"]))
	if shot.has("facility_mw"):
		if _qa_saved_facility_mw < 0.0:
			_qa_saved_facility_mw = GameState.facility_mw
		GameState.facility_mw = float(shot["facility_mw"])
	elif bool(shot.get("qa_redline", false)):
		if _qa_saved_facility_mw < 0.0:
			_qa_saved_facility_mw = GameState.facility_mw
		GameState.facility_mw = 85.0
	elif _qa_saved_facility_mw >= 0.0:
		GameState.facility_mw = _qa_saved_facility_mw
		_qa_saved_facility_mw = -1.0
	if shot.has("pool_boil") and reactor_hall != null and reactor_hall.has_method("qa_set_pool_boil_preview"):
		reactor_hall.call("qa_set_pool_boil_preview", bool(shot["pool_boil"]))

	if hv_switchgear != null:
		hv_switchgear.set_door_open_immediate(float(shot.get("hv_open", 0.0)))
		if shot.has("hv_breaker"):
			hv_switchgear.set_knife_throw_immediate(float(shot.get("hv_breaker", 0.0)))
		hv_switchgear.set_arc_showcase_mode(bool(shot.get("hv_sparks", false)))
	if shot.has("fuse_overrides"):
		GameState.reset_all_fuses()
		var ov_map: Dictionary = shot["fuse_overrides"] as Dictionary
		for cid: String in ov_map.keys():
			GameState.set_fuse_state(cid, ov_map[cid] as Sector84Types.FuseState)
	if shot.has("live_spark_circuit") and hv_switchgear != null:
		hv_switchgear.trigger_live_touch_spark_at_circuit(str(shot["live_spark_circuit"]))
	if _fuse_carry_ctrl != null:
		_fuse_carry_ctrl.qa_set_held_fuse(str(shot.get("held_kind", "")), bool(shot.get("held_blown", false)))
	if _inventory_ctrl != null:
		if bool(shot.get("qa_populate_satchel", false)):
			_qa_populate_demo_satchel()
		if shot.has("qa_held_item"):
			var hid: String = str(shot["qa_held_item"])
			if not hid.is_empty():
				var h_idx: int = _inventory_ctrl.belt_container.find_first_slot_with_item(hid)
				if h_idx >= 0:
					_inventory_ctrl.select_belt_slot(h_idx)
		_inventory_ctrl.qa_set_satchel_preview(bool(shot.get("satchel_open", false)), str(shot.get("satchel_hover", "")))
	if operator_player != null and shot.has("qa_flashlight"):
		operator_player.set_flashlight_allowed(true)
		if operator_player.is_flashlight_on() != bool(shot["qa_flashlight"]):
			operator_player.toggle_flashlight()
	if _fuse_debug_menu != null:
		_fuse_debug_menu.qa_set_menu_visible(bool(shot.get("debug_menu", false)))
	if bool(shot.get("use_lada_cockpit_cam", false)) and exterior_compound != null:
		var lada_v: Lada2106Vehicle3D = exterior_compound.get_lada_vehicle()
		if lada_v != null and lada_v.qa_get_cockpit_camera() != null:
			lada_v.qa_get_cockpit_camera().current = true
	elif bool(shot.get("use_player_cam", false)) and operator_player != null:
		operator_player.global_position = pos - Vector3(0.0, TurbineHallPlayerController.STAND_EYE_HEIGHT, 0.0)
		operator_player.orient_toward(target)
		operator_player.activate_as_current_camera()
		var pcam_q: Camera3D = operator_player.get_camera()
		if pcam_q != null:
			pcam_q.fov = float(shot["fov"])
	elif entry_camera != null:
		entry_camera.current = true
	if hall_shell != null:
		hall_shell.set_bulkhead_door_open_immediate(float(shot.get("bh_open", 0.915)))
	if approach_hallway != null and shot.has("south_door"):
		approach_hallway.set_south_door_open_immediate(float(shot.get("south_door", 0.0)))
	if north_hallway != null:
		north_hallway.set_airlock_door_open_immediate(0, float(shot.get("airlock_0", 80.0 / 82.0)))
		north_hallway.set_airlock_door_open_immediate(1, float(shot.get("airlock_1", 1.0)))
	elif reactor_hall != null:
		reactor_hall.set_airlock_door_open_immediate(0, float(shot.get("airlock_0", 80.0 / 82.0)))
		reactor_hall.set_airlock_door_open_immediate(1, float(shot.get("airlock_1", 1.0)))
	if elevator != null and shot.has("elev_floor"):
		elevator.qa_set_floor_immediate(int(shot["elev_floor"]), float(shot.get("elev_doors", 1.0)))
	if elevator != null and shot.has("lobby_west_open"):
		var lnode: Node3D = elevator.get_loaded_upper_floor_node()
		if lnode != null and lnode.has_method("set_west_doors_open_immediate"):
			lnode.call("set_west_doors_open_immediate", float(shot["lobby_west_open"]))
	if exterior_compound != null:
		var kpp_gate: KPPGatehouse3D = exterior_compound.get_kpp_gatehouse()
		if kpp_gate != null:
			if shot.has("boom_open"):
				kpp_gate.set_boom_open_immediate(bool(shot["boom_open"]))
			if shot.has("alarm_test"):
				kpp_gate.set_alarm_test(bool(shot["alarm_test"]), false)
			if shot.has("floodlights"):
				kpp_gate.set_floodlights_enabled(bool(shot["floodlights"]), false)
		var lada_shot: Lada2106Vehicle3D = exterior_compound.get_lada_vehicle()
		if lada_shot != null and shot.has("lada_pos"):
			lada_shot.qa_set_visual_pose(
				shot["lada_pos"] as Vector3,
				float(shot.get("lada_yaw", 90.0)),
				float(shot.get("lada_speed_mps", 0.0)),
				float(shot.get("lada_steer", 0.0)),
				float(shot.get("lada_rpm", 880.0)),
				int(shot.get("lada_gear", 0)),
				int(shot.get("lada_lights", 1)),
				bool(shot.get("lada_ignition", true)),
				bool(shot.get("lada_park_brake", false)),
				float(shot.get("lada_brake", 0.0)),
				bool(shot.get("lada_trunk_open", false)),
				bool(shot.get("lada_door_fl_open", false)),
				bool(shot.get("lada_wipers_on", false)),
				bool(shot.get("use_lada_cockpit_cam", false))
			)
		if lada_shot != null and shot.has("lada_trunk_items"):
			var t_inv: InventoryContainer = lada_shot.get_trunk_inventory()
			if t_inv != null:
				t_inv.clear_all()
				var t_arr: Array = shot["lada_trunk_items"] as Array
				for ti: int in range(mini(t_arr.size(), 2)):
					var t_id: String = str(t_arr[ti])
					if not t_id.is_empty():
						var t_res: InventoryItemData = InventoryItemRegistry.get_item(t_id)
						if t_res != null:
							t_inv.add_item_prefer_slot(t_res, 1, ti)
	if shot.has("elev_clearance"):
		GameState.set_security_clearance_level(int(shot["elev_clearance"]))
	if shot.has("stair_card"):
		GameState.set_has_komrad_clearance_card(bool(shot["stair_card"]))
	if shot.has("stair_f3_unlocked"):
		GameState.set_komrad_server_door_unlocked(bool(shot["stair_f3_unlocked"]))
	if stairwell != null and shot.has("stair_doors"):
		var s_doors: Dictionary = shot["stair_doors"] as Dictionary
		for sd_k: Variant in s_doors.keys():
			stairwell.set_door_open_immediate(int(sd_k), float(s_doors[sd_k]))
	if stairwell != null and bool(shot.get("stair_reader_denied", false)):
		stairwell.interact_card_reader()

	_qa_rad_override = float(shot.get("rad", 0.0))
	if _film_fx != null and not _qa_rad_test:
		_film_fx.radiation_level = clampf(_qa_rad_override, 0.0, 1.0)

	var dof_on: bool = bool(shot.get("dof_enabled", false))
	var dof_dist: float = float(shot.get("dof_dist", 1.70))
	if _entry_cam_attrs != null:
		_entry_cam_attrs.dof_blur_far_enabled = dof_on
		_entry_cam_attrs.dof_blur_far_distance = dof_dist
		_entry_cam_attrs.dof_blur_far_transition = SovietFilmPostPack.DEFAULT_ZOOM_DOF_TRANSITION
		_entry_cam_attrs.dof_blur_amount = SovietFilmPostPack.DEFAULT_ZOOM_DOF_AMOUNT if dof_on else 0.0
	if operator_player != null and operator_player.has_method("set_zoom_dof_preview"):
		operator_player.call("set_zoom_dof_preview", dof_on, dof_dist)
	_update_floor_culling()


func _init_floor_culling_nodes() -> void:
	_b1_zone_nodes.clear()
	_b1_zone_visible.clear()
	_boundary_door_nodes.clear()
	_boundary_door_visible.clear()

	_boundary_doors_root = Node3D.new()
	_boundary_doors_root.name = "B1BoundaryBlastDoors"
	add_child(_boundary_doors_root)

	var boundary_pairs: Array[Array] = [
		["ws_ap", approach_hallway.get_south_door_assembly_node() if approach_hallway != null else null],
		["ap_th", hall_shell.get_bulkhead_assembly_node() if hall_shell != null else null],
		["th_nh", north_hallway.get_blast_door_assembly_node(0) if north_hallway != null else null],
		["nh_rh", north_hallway.get_blast_door_assembly_node(1) if north_hallway != null else null],
	]
	for bp: Array in boundary_pairs:
		var bid: String = str(bp[0])
		var bnode: Node3D = bp[1] as Node3D
		if is_instance_valid(bnode):
			bnode.reparent(_boundary_doors_root, true)
			_boundary_door_nodes[bid] = bnode
			_boundary_door_visible[bid] = true

	var zone_specs: Dictionary = {
		"workshop": ["SparePartsWorkshop3D"],
		"approach": ["ApproachHallway3D", "VestibuleCageLight"],
		"turbine": [
			"TurbineHallShell", "K500MainTurbine3D", "AuxTurbine_PTN1", "AuxTurbine_PTN2", "AuxTurbine_TGSN",
			"SteamPipeGallery3D", "HVSwitchgear6kV3D", "SteamPlumeRig3D", "TripodWorkLamp3D",
			"TurbineHallSetDressing3D", "TurbineHallMicroVFX3D", "TurbineHallDecals3D",
			"DynamicLights", "ClerestoryDaylightSun", "BulkheadRimSpot", "ValveAccentSpot",
		],
		"north": ["NorthConnectingHallway3D"],
		"reactor": ["ReactorHall3D"],
	}
	for zone_id: String in zone_specs:
		var node_list: Array[Node3D] = []
		var raw_names: Array = zone_specs[zone_id] as Array
		for bname: Variant in raw_names:
			var nd: Node3D = get_node_or_null(str(bname)) as Node3D
			if is_instance_valid(nd):
				node_list.append(nd)
		_b1_zone_nodes[zone_id] = node_list
		_b1_zone_visible[zone_id] = true
	_occluders_visible_state = true


func set_cctv_capture_zones(zones: PackedStringArray) -> void:
	_cctv_capture_zones = zones
	if _last_cam_floor == 2:
		_apply_b1_zone_visibility(2, Vector3.ZERO, Vector3.FORWARD, false)


func _is_camera_exterior(cam_pos: Vector3) -> bool:
	if cam_pos.y >= 13.6 and cam_pos.y <= 24.0 and cam_pos.x >= -32.2 and cam_pos.x <= 13.5 and cam_pos.z >= -53.6 and cam_pos.z <= -26.4:
		return false
	if elevator != null and elevator.get_loaded_upper_floor() == 2:
		if cam_pos.y >= 8.6 and cam_pos.y <= 16.8 and cam_pos.x >= -31.2 and cam_pos.x <= 13.5 and cam_pos.z >= -52.6 and cam_pos.z <= -30.6:
			return false
	if cam_pos.x < -14.72:
		return true
	if cam_pos.y >= 4.2 and (cam_pos.z < -47.2 or cam_pos.z > -32.8 or cam_pos.x > 13.5):
		return true
	return false


func set_trailer_zone_override(active: bool, forced_floor: int, zones: PackedStringArray) -> void:
	_trailer_zone_override_active = active
	_trailer_forced_floor = forced_floor
	_trailer_forced_zones = zones
	_update_floor_culling()


func set_trailer_radiation(level: float) -> void:
	_trailer_rad_override = clampf(level, 0.0, 1.0)


func set_trailer_rotor_deg(idx: int, deg: float) -> void:
	if idx >= 0 and idx < _stanchion_rotors.size() and is_instance_valid(_stanchion_rotors[idx]):
		_stanchion_rotors[idx].rotation.y = deg_to_rad(deg)


func _update_floor_culling() -> void:
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var active_cam: Camera3D = vp.get_camera_3d()
	if active_cam == null:
		return

	var cam_pos: Vector3 = active_cam.global_position
	var cam_y: float = cam_pos.y
	var in_exterior: bool = _is_camera_exterior(cam_pos)
	var cam_floor: int = 0
	if _trailer_zone_override_active:
		cam_floor = _trailer_forced_floor
	elif in_exterior:
		cam_floor = 1
	else:
		if elevator != null and elevator.get_loaded_upper_floor() == 2 and cam_y >= 8.6 and cam_y <= 16.8 and cam_pos.x < 2.25 and cam_pos.z >= -52.6 and cam_pos.z <= -30.6:
			cam_floor = 2
		elif cam_y >= 13.6:
			cam_floor = 3
		elif cam_y >= 8.6:
			cam_floor = 2
		elif cam_y >= 3.6:
			cam_floor = 1

	if elevator != null and cam_floor > 0 and elevator.get_state_name() != "MOVING":
		if elevator.get_loaded_upper_floor() != cam_floor:
			elevator.ensure_floor_loaded(cam_floor)

	_last_cam_floor = cam_floor
	if cam_floor != 2 and not _cctv_capture_zones.is_empty():
		_cctv_capture_zones = PackedStringArray()

	var lobby_doors_open: bool = false
	if elevator != null and cam_floor == 1:
		var lnode: Node3D = elevator.get_loaded_upper_floor_node()
		if lnode != null and lnode.has_method("get_west_door_open_frac"):
			lobby_doors_open = float(lnode.call("get_west_door_open_frac")) > 0.01

	var show_ext: bool = in_exterior
	var cam_fwd_ext: Vector3 = -active_cam.global_transform.basis.z
	if is_instance_valid(exterior_compound):
		if not show_ext and cam_floor == 1:
			var to_portal: Vector3 = Vector3(-14.70, 6.40, -40.00) - cam_pos
			var dist_p: float = to_portal.length()
			var portal_in_view: bool = (dist_p < 3.2) or (cam_fwd_ext.dot(to_portal / maxf(dist_p, 0.001)) > 0.45)
			show_ext = portal_in_view or (lobby_doors_open and cam_fwd_ext.x < 0.25)
		if exterior_compound.visible != show_ext:
			exterior_compound.visible = show_ext
		if show_ext:
			exterior_compound.set_indoor_vista_mode(not in_exterior and cam_floor == 1)
		exterior_compound.set_indoor_building_proxies_enabled(in_exterior or cam_floor == 1)

	# Cull interior Lobby/Elevator/Stairwell meshes when far outdoors (past front entrance plaza)
	# so looking East across the valley toward the Power Plant doesn't render thousands of invisible indoor props!
	var show_indoor_core: bool = (not in_exterior) or (cam_pos.x > -62.0 and absf(cam_pos.z + 40.0) < 58.0)
	if is_instance_valid(elevator) and elevator.visible != show_indoor_core:
		elevator.visible = show_indoor_core
	var show_stairwell: bool = show_indoor_core
	if show_stairwell and not in_exterior and cam_floor == 1 and is_instance_valid(stairwell):
		if cam_pos.x < -2.10 and cam_pos.z > (-42.10 + (cam_pos.x + 1.60) * 1.916):
			if stairwell.get_door_open_frac(1) <= 0.01:
				show_stairwell = false
	if is_instance_valid(stairwell) and stairwell.visible != show_stairwell:
		stairwell.visible = show_stairwell

	_update_exterior_atmosphere(get_process_delta_time(), active_cam, in_exterior, lobby_doors_open, cam_floor, show_ext, cam_fwd_ext)

	var elev_going_b1: bool = elevator != null and elevator.get_state_name() == "MOVING" and elevator.get_target_floor() == 0
	var cam_fwd: Vector3 = -active_cam.global_transform.basis.z
	_apply_b1_zone_visibility(cam_floor, cam_pos, cam_fwd, elev_going_b1)


func _update_exterior_atmosphere(delta: float, active_cam: Camera3D, in_exterior: bool, lobby_doors_open: bool, cam_floor: int, show_ext: bool = false, cam_fwd_ext: Vector3 = Vector3.LEFT) -> void:
	var target_blend: float = 0.0
	if in_exterior:
		target_blend = 1.0
	elif cam_floor == 1 and lobby_doors_open and show_ext and (active_cam.global_position.x < -12.5 or (active_cam.global_position.x < -8.0 and cam_fwd_ext.x < -0.25)):
		target_blend = 0.65

	if _qa_mode or _trailer_mode:
		_exterior_env_blend = target_blend
	else:
		_exterior_env_blend = move_toward(_exterior_env_blend, target_blend, maxf(delta, 0.008) * 3.0)

	var b: float = _exterior_env_blend
	if absf(b - _last_applied_env_blend) > 0.0005:
		_last_applied_env_blend = b
		if world_env != null and world_env.environment != null:
			var env: Environment = world_env.environment
			if b > 0.02:
				env.background_mode = Environment.BG_SKY
				if env.sky != _exterior_sky:
					env.sky = _exterior_sky
			else:
				env.background_mode = Environment.BG_COLOR
				env.sky = null
			env.ambient_light_energy = lerpf(0.065, 0.30, b)
			env.ambient_light_sky_contribution = lerpf(0.0, 0.78, b)
			# Enforce native 4K 60+ FPS Forward+ budget outdoors: disable heavy indoor SSIL, SSR & SSAO
			# on open matte snow/taiga (all outdoor Poly Haven PBR & flora shaders carry baked ARM AO!)
			env.ssil_enabled = (cam_floor == 0 and b < 0.45)
			env.ssr_enabled = b < 0.55
			env.ssao_enabled = b < 0.45
			env.volumetric_fog_length = lerpf(42.0, 210.0, b)
			env.volumetric_fog_density = lerpf(0.0044, 0.0062, b)
			env.volumetric_fog_anisotropy = lerpf(0.48, 0.56, b)
			env.volumetric_fog_albedo = Color(0.22, 0.27, 0.32, 1.0).lerp(Color(0.32, 0.41, 0.54, 1.0), b)
			env.volumetric_fog_emission = Color(0.0, 0.0, 0.0, 1.0).lerp(Color(0.025, 0.038, 0.055, 1.0), b)
			env.volumetric_fog_emission_energy = lerpf(0.0, 0.18, b)
			env.fog_enabled = b > 0.03
			if env.fog_enabled:
				env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
				env.fog_light_color = Color(0.16, 0.24, 0.36, 1.0)
				env.fog_density = lerpf(0.0, 0.00118, b)
				env.fog_height = 26.0
				env.fog_height_density = lerpf(0.0, 0.030, b)
				env.fog_sky_affect = 0.42
				env.fog_aerial_perspective = 0.54

		if exterior_moon_sun != null:
			exterior_moon_sun.visible = b > 0.02
			exterior_moon_sun.light_color = Color("#94bce3")
			exterior_moon_sun.light_energy = lerpf(0.0, 1.38, b)
			exterior_moon_sun.shadow_enabled = in_exterior and b > 0.15
			exterior_moon_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			exterior_moon_sun.shadow_opacity = 0.58
			exterior_moon_sun.shadow_blur = 2.4

	if world_env != null and world_env.environment != null:
		var env_rt: Environment = world_env.environment
		var want_ssil_rt: bool = (cam_floor == 0 and b < 0.45)
		if env_rt.ssil_enabled != want_ssil_rt:
			env_rt.ssil_enabled = want_ssil_rt

	var is_alert_sky: bool = GameState.is_redline() or GameState.get_alert_level() >= Sector84Types.AlertLevel.REDLINE
	var rl_i: int = 1 if is_alert_sky else 0
	if rl_i != _last_applied_env_redline:
		_last_applied_env_redline = rl_i
		if _exterior_sky_mat != null:
			_exterior_sky_mat.set_shader_parameter("alert_tint", float(rl_i))
		if is_instance_valid(exterior_compound):
			var mtn: SiberianMountainRing3D = exterior_compound.get_mountain_ring()
			if mtn != null:
				mtn.set_alert_tint(float(rl_i))

	if active_cam != null:
		var want_far: float = 3400.0 if b > 0.02 else 180.0
		if absf(active_cam.far - want_far) > 1.0:
			active_cam.far = want_far
	if is_instance_valid(exterior_compound) and active_cam != null:
		exterior_compound.update_exterior_runtime(active_cam.global_position, b, GameState.facility_mw, GameState.is_redline(), delta)


func _apply_b1_zone_visibility(cam_floor: int, cam_pos: Vector3, cam_fwd: Vector3, elev_going_b1: bool) -> void:
	var want_ws: bool = false
	var want_ap: bool = false
	var want_th: bool = false
	var want_nh: bool = false
	var want_rh: bool = false

	var door_ws_open: bool = approach_hallway == null or approach_hallway.get_south_door_open_frac() > 0.01
	var door_ap_open: bool = hall_shell == null or hall_shell.get_bulkhead_open_frac() > 0.01
	var door_n0_open: bool = north_hallway == null or north_hallway.get_airlock_door_open_frac(0) > 0.01
	var door_n1_open: bool = north_hallway == null or north_hallway.get_airlock_door_open_frac(1) > 0.01

	if _trailer_zone_override_active:
		want_ws = _trailer_forced_zones.has("workshop")
		want_ap = _trailer_forced_zones.has("approach")
		want_th = _trailer_forced_zones.has("turbine")
		want_nh = _trailer_forced_zones.has("north")
		want_rh = _trailer_forced_zones.has("reactor")
	elif cam_floor == 0:
		var in_ws: bool = cam_pos.z >= 49.40
		var in_ap: bool = cam_pos.z >= 25.15 and cam_pos.z <= 51.10
		var in_th: bool = cam_pos.z >= -30.85 and cam_pos.z <= 26.85
		var in_nh: bool = cam_pos.z >= -54.85 and cam_pos.z <= -29.15
		var in_rh: bool = cam_pos.z <= -53.15

		if in_ws:
			want_ws = true
			if door_ws_open:
				want_ap = true
		if in_ap:
			want_ap = true
			if door_ws_open:
				want_ws = true
			if door_ap_open:
				want_th = true
		if in_th:
			want_th = true
			if door_ap_open:
				want_ap = true
			if door_n0_open:
				want_nh = true
		if in_nh:
			want_nh = true
			if door_n0_open:
				want_th = true
			if door_n1_open:
				want_rh = true
		if in_rh:
			want_rh = true
			if door_n1_open:
				want_nh = true

		# Conservative 2-hop sightline checks when both intermediate corridor blast doors are open
		if in_rh and door_n1_open and door_n0_open and cam_fwd.z > -0.25:
			if absf(cam_pos.x) <= (2.0 + maxf(-53.62 - cam_pos.z, 0.0) * 0.15):
				want_th = true
		if in_th and cam_pos.z < -12.0 and door_n0_open and door_n1_open and cam_fwd.z < 0.25:
			if absf(cam_pos.x) <= (2.0 + maxf(cam_pos.z + 30.40, 0.0) * 0.15):
				want_rh = true
		if in_th and cam_pos.z > 12.0 and door_ap_open and door_ws_open and cam_fwd.z > -0.25:
			if absf(cam_pos.x) <= (2.0 + maxf(26.0 - cam_pos.z, 0.0) * 0.15):
				want_ws = true
		if in_ws and door_ws_open and door_ap_open and cam_fwd.z < 0.25:
			if absf(cam_pos.x) <= (2.0 + maxf(cam_pos.z - 50.25, 0.0) * 0.15):
				want_th = true
	elif cam_floor == 2:
		for z_id: String in _cctv_capture_zones:
			if z_id == "workshop":
				want_ws = true
			elif z_id == "approach":
				want_ap = true
			elif z_id == "turbine":
				want_th = true
			elif z_id == "north":
				want_nh = true
			elif z_id == "reactor":
				want_rh = true

	if elev_going_b1:
		want_nh = true
		if door_n0_open:
			want_th = true
		if door_n1_open:
			want_rh = true

	var desired: Dictionary = {
		"workshop": want_ws,
		"approach": want_ap,
		"turbine": want_th,
		"north": want_nh,
		"reactor": want_rh,
	}
	for zone_id: String in desired:
		var want_vis: bool = bool(desired[zone_id])
		if bool(_b1_zone_visible.get(zone_id, true)) != want_vis:
			_b1_zone_visible[zone_id] = want_vis
			var zone_list: Array = _b1_zone_nodes.get(zone_id, []) as Array
			for nd_var: Variant in zone_list:
				var nd: Node3D = nd_var as Node3D
				if is_instance_valid(nd):
					nd.visible = want_vis

	var boundary_vis: Dictionary = {
		"ws_ap": want_ws or want_ap,
		"ap_th": want_ap or want_th,
		"th_nh": want_th or want_nh,
		"nh_rh": want_nh or want_rh,
	}
	for bid: String in boundary_vis:
		var bw: bool = bool(boundary_vis[bid])
		if bool(_boundary_door_visible.get(bid, true)) != bw:
			_boundary_door_visible[bid] = bw
			var bnd: Node3D = _boundary_door_nodes.get(bid) as Node3D
			if is_instance_valid(bnd):
				bnd.visible = bw

	var want_occ: bool = (cam_floor == 0) or elev_going_b1
	if want_occ != _occluders_visible_state:
		_occluders_visible_state = want_occ
		if is_instance_valid(_facility_occluders_root):
			_facility_occluders_root.visible = want_occ


func _build_facility_occluders() -> void:
	_facility_occluders_root = Node3D.new()
	_facility_occluders_root.name = "FacilityOccluders"
	add_child(_facility_occluders_root)

	# 1. Turbine Hall North Bulkhead Wall (Z = -30.0, North blast portal X=-2.6..+2.6, Y=0..4.5 open)
	_add_box_occluder("Occ_TH_North_W", Vector3(9.4, 13.6, 0.24), Vector3(-7.3, 6.9, -30.0))
	_add_box_occluder("Occ_TH_North_E", Vector3(9.4, 13.6, 0.24), Vector3(7.3, 6.9, -30.0))
	_add_box_occluder("Occ_TH_North_Top", Vector3(23.8, 9.4, 0.24), Vector3(0.0, 9.2, -30.0))

	# 2. Turbine Hall South Bulkhead Wall (Z = +26.0, South blast portal X=-2.6..+2.6, Y=0..4.5 open)
	_add_box_occluder("Occ_TH_South_W", Vector3(9.4, 13.6, 0.24), Vector3(-7.3, 6.9, 26.0))
	_add_box_occluder("Occ_TH_South_E", Vector3(9.4, 13.6, 0.24), Vector3(7.3, 6.9, 26.0))
	_add_box_occluder("Occ_TH_South_Top", Vector3(23.8, 9.4, 0.24), Vector3(0.0, 9.2, 26.0))

	# 3. Reactor Hall South Shield Wall (world Z = -54.0, Airlock portal X=-2.3..+2.3, Y=0..4.1 open)
	_add_box_occluder("Occ_RH_South_W", Vector3(10.7, 18.2, 0.28), Vector3(-7.65, 9.2, -54.0))
	_add_box_occluder("Occ_RH_South_E", Vector3(10.7, 18.2, 0.28), Vector3(7.65, 9.2, -54.0))
	_add_box_occluder("Occ_RH_South_Top", Vector3(25.6, 14.2, 0.28), Vector3(0.0, 11.2, -54.0))

	# 4. Turbine Hall Lower East & West Walls (Y = 0..8.2, leaving clerestory windows above Y = 8.4 unobstructed)
	_add_box_occluder("Occ_TH_Wall_W", Vector3(0.24, 8.2, 55.6), Vector3(-12.12, 4.1, -2.0))
	_add_box_occluder("Occ_TH_Wall_E", Vector3(0.24, 8.2, 55.6), Vector3(12.12, 4.1, -2.0))

	# 5. Turbine Hall Massive Interior Core Masses (conservatively inset >=0.25m inside solid masonry/steel)
	_add_box_occluder("Occ_K500_Plinth", Vector3(7.05, 1.05, 38.2), Vector3(0.0, 0.55, -4.5))
	_add_box_occluder("Occ_K500_CoreCasing", Vector3(2.40, 1.70, 14.5), Vector3(0.0, 2.30, -0.5))

	# 6. Approach Hallway Concrete Side Walls (Z = +26.4..+49.8, X = +/-2.38)
	_add_box_occluder("Occ_AH_Wall_W", Vector3(0.24, 3.6, 23.2), Vector3(-2.38, 1.90, 38.1))
	_add_box_occluder("Occ_AH_Wall_E", Vector3(0.24, 3.6, 23.2), Vector3(2.38, 1.90, 38.1))

	# 7. North Connecting Hallway Side Walls (East wall split cleanly around Elevator Bay opening Z = -40.8..-39.2!)
	_add_box_occluder("Occ_NH_Wall_W", Vector3(0.24, 3.6, 22.4), Vector3(-2.38, 1.90, -42.0))
	_add_box_occluder("Occ_NH_Wall_E_South", Vector3(0.24, 3.6, 8.2), Vector3(2.38, 1.90, -35.0))
	_add_box_occluder("Occ_NH_Wall_E_North", Vector3(0.24, 3.6, 12.2), Vector3(2.38, 1.90, -47.0))

	# 8. Reactor Hall Perimeter Walls (world Z = -54.0..-92.0, leaving West clerestory above Y=10.5 unobstructed)
	_add_box_occluder("Occ_RH_Wall_E", Vector3(0.28, 17.6, 37.6), Vector3(13.25, 8.90, -73.0))
	_add_box_occluder("Occ_RH_Wall_W_Low", Vector3(0.28, 10.4, 37.6), Vector3(-13.25, 5.20, -73.0))
	_add_box_occluder("Occ_RH_Wall_N", Vector3(26.2, 17.6, 0.28), Vector3(0.0, 8.90, -92.25))


func _add_box_occluder(o_name: String, size: Vector3, pos: Vector3) -> void:
	if not is_instance_valid(_facility_occluders_root):
		return
	var occ: OccluderInstance3D = OccluderInstance3D.new()
	occ.name = o_name
	var box: BoxOccluder3D = BoxOccluder3D.new()
	box.size = size
	occ.occluder = box
	occ.position = pos
	_facility_occluders_root.add_child(occ)
	_b1_occluders.append(occ)


func _capture_shot(res_out_path: String, res_jpg_path: String = "") -> void:
	var shots_dir: String = ProjectSettings.globalize_path("res://.qa_shots")
	DirAccess.make_dir_recursive_absolute(shots_dir)
	var abs_out: String = ProjectSettings.globalize_path(res_out_path)
	DirAccess.make_dir_recursive_absolute(abs_out.get_base_dir())
	var vp_tex: ViewportTexture = get_viewport().get_texture()
	if vp_tex == null:
		push_error("[QA-TURBINE-HALL] ViewportTexture unavailable for %s" % res_out_path)
		return
	var img: Image = vp_tex.get_image()
	if img == null or img.is_empty():
		push_error("[QA-TURBINE-HALL] Empty image for %s" % res_out_path)
		return
	var err: Error = img.save_png(abs_out)
	if not res_jpg_path.is_empty():
		var abs_jpg: String = ProjectSettings.globalize_path(res_jpg_path)
		DirAccess.make_dir_recursive_absolute(abs_jpg.get_base_dir())
		var img_jpg: Image = img.duplicate() as Image
		img_jpg.resize(1920, 1080, Image.INTERPOLATE_LANCZOS)
		var jerr: Error = img_jpg.save_jpg(abs_jpg, 0.88)
		print("[QA-TURBINE-HALL] saved_jpg=", res_jpg_path, " err=", jerr, " size=1920x1080")
	print(
		"[QA-TURBINE-HALL] captured=", res_out_path,
		" err=", err,
		" size=", img.get_width(), "x", img.get_height(),
		" fps=", Engine.get_frames_per_second()
	)


func _run_qa_elevator_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var res: Dictionary = await QAElevatorTest.run_all(elevator, operator_player, get_tree())
	var passed: bool = bool(res.get("passed", false))
	var failures: Array = res.get("failures", []) as Array
	if passed:
		print("[QA-ELEVATOR-TEST] ALL PASSED")
	else:
		print("[QA-ELEVATOR-TEST] FAILED count=", failures.size(), " details=", failures)
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func _run_qa_stairwell_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var res: Dictionary = await QAStairwellTest.run_all(stairwell, elevator, operator_player, get_tree())
	var passed: bool = bool(res.get("passed", false))
	var failures: Array = res.get("failures", []) as Array
	if passed:
		print("[QA-STAIRWELL-TEST] ALL PASSED")
	else:
		print("[QA-STAIRWELL-TEST] FAILED count=", failures.size(), " details=", failures)
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func _run_qa_lobby_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/lobby/qa_lobby_test.gd") as GDScript
	var raw_res: Variant = await qa_script.call("run_all", elevator, operator_player, get_tree()) if qa_script != null else {"passed": false, "failures": ["missing_qa_lobby_test"]}
	var res: Dictionary = raw_res as Dictionary if raw_res is Dictionary else {"passed": false, "failures": ["invalid_qa_lobby_test_result"]}
	var passed: bool = bool(res.get("passed", false))
	var failures: Array = res.get("failures", []) as Array
	if passed:
		print("[QA-LOBBY-TEST] ALL PASSED")
	else:
		print("[QA-LOBBY-TEST] FAILED count=", failures.size(), " details=", failures)
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func _run_qa_server_room_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/server_room/qa_server_room_test.gd") as GDScript
	var raw_res: Variant = await qa_script.call("run_all", elevator, operator_player, get_tree()) if qa_script != null else {"passed": false, "failures": ["missing_qa_server_room_test"]}
	var res: Dictionary = raw_res as Dictionary if raw_res is Dictionary else {"passed": false, "failures": ["invalid_qa_server_room_test_result"]}
	var passed: bool = bool(res.get("passed", false))
	var failures: Array = res.get("failures", []) as Array
	if passed:
		print("[QA-SERVER-ROOM-TEST] ALL PASSED")
	else:
		print("[QA-SERVER-ROOM-TEST] FAILED count=", failures.size(), " details=", failures)
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func _run_qa_control_room_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/control_room/qa_control_room_test.gd") as GDScript
	var raw_res: Variant = await qa_script.call("run_all", elevator, operator_player, get_tree()) if qa_script != null else {"passed": false, "failures": ["missing_qa_control_room_test"]}
	var res: Dictionary = raw_res as Dictionary if raw_res is Dictionary else {"passed": false, "failures": ["invalid_qa_control_room_test_result"]}
	var passed: bool = bool(res.get("passed", false))
	var failures: Array = res.get("failures", []) as Array
	if passed:
		print("[QA-CONTROL-ROOM-TEST] ALL PASSED")
	else:
		print("[QA-CONTROL-ROOM-TEST] FAILED count=", failures.size(), " details=", failures)
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func _run_qa_lada_test() -> void:
	var failures: Array[String] = []
	if elevator != null:
		elevator.qa_set_floor_immediate(1, 1.0)
	if exterior_compound == null:
		print("[QA-LADA-TEST] FAILED missing exterior_compound")
		get_tree().quit(1)
		return
	var lada: Lada2106Vehicle3D = exterior_compound.get_lada_vehicle()
	if lada == null or operator_player == null:
		print("[QA-LADA-TEST] FAILED missing lada or operator_player")
		get_tree().quit(1)
		return

	if operator_player != null:
		var tp: Transform3D = lada.get_door_approach_transform()
		operator_player.global_position = tp.origin
		operator_player.orient_toward(lada.global_position + Vector3(0.0, 0.85, 0.0))
		operator_player.activate_as_current_camera()

	# Let Jolt settle the raycast suspension for 30 physics frames
	for _i: int in range(30):
		await get_tree().physics_frame

	var st0: Dictionary = lada.qa_get_state()
	var settled_y: float = (st0["global_position"] as Vector3).y
	var grounded0: int = int(st0["grounded_wheels"])
	print("[QA-LADA-TEST] settled_y=%.3f grounded_wheels=%d" % [settled_y, grounded0])
	if absf(settled_y - ExteriorCompound3D.GRADE_Y) > 0.16 or grounded0 < 4:
		failures.append("settle_failed y=%.3f grounded=%d" % [settled_y, grounded0])

	# Verify locked user-tuned defaults (1.00 / 0.50 / 0.95)
	if not is_equal_approx(lada.engine_power_scale, 1.00) or not is_equal_approx(lada.tire_grip_scale, 0.50) or not is_equal_approx(lada.suspension_stiffness_scale, 0.95):
		failures.append("locked_defaults_mismatch pwr=%.2f grip=%.2f susp=%.2f" % [lada.engine_power_scale, lada.tire_grip_scale, lada.suspension_stiffness_scale])
	print("[QA-LADA-TEST] locked_defaults pwr=%.2f grip=%.2f susp=%.2f" % [lada.engine_power_scale, lada.tire_grip_scale, lada.suspension_stiffness_scale])

	# Enter vehicle & verify cockpit camera becomes active
	lada.enter_vehicle(operator_player)
	await get_tree().process_frame
	var active_cam: Camera3D = get_viewport().get_camera_3d()
	var enter_ok: bool = lada.is_driven() and operator_player.is_in_vehicle()
	var cam_ok: bool = active_cam == lada.qa_get_cockpit_camera()
	print("[QA-LADA-TEST] enter_ok=%s cam_is_cockpit=%s" % [str(enter_ok), str(cam_ok)])
	if not enter_ok or not cam_ok:
		failures.append("enter_failed enter=%s cam=%s" % [str(enter_ok), str(cam_ok)])

	# Drive forward straight on West Approach Asphalt Highway for ~5.15s (310 frames) at 0.50 winter grip
	lada.set_headlight_mode(2)
	lada.qa_set_inputs(1.0, 0.0, 0.0, false)
	var max_kmh: float = 0.0
	var min_upright: float = 1.0
	for _i: int in range(310):
		await get_tree().physics_frame
		var st_d: Dictionary = lada.qa_get_state()
		max_kmh = maxf(max_kmh, float(st_d["speed_kmh"]))
		min_upright = minf(min_upright, float(st_d["upright_dot"]))
	print("[QA-LADA-TEST] drive_asphalt max_kmh=%.1f upright_dot=%.3f" % [max_kmh, min_upright])
	if max_kmh < 35.0 or min_upright < 0.90:
		failures.append("drive_asphalt_failed kmh=%.1f upright=%.3f" % [max_kmh, min_upright])

	# Steer left smoothly for ~1.0s (60 frames)
	var yaw_before: float = lada.global_rotation.y
	lada.qa_set_inputs(0.7, 0.0, 0.85, false)
	for _i: int in range(60):
		await get_tree().physics_frame
	var yaw_after: float = lada.global_rotation.y
	var yaw_delta_deg: float = absf(rad_to_deg(wrapf(yaw_after - yaw_before, -PI, PI)))
	print("[QA-LADA-TEST] steer_turn yaw_delta_deg=%.1f" % yaw_delta_deg)
	if yaw_delta_deg < 12.0:
		failures.append("steer_failed yaw_delta=%.1f" % yaw_delta_deg)

	# Brake + Handbrake to full stop (~2.4s = 145 frames)
	lada.qa_set_inputs(0.0, 1.0, 0.0, true)
	for _i: int in range(145):
		await get_tree().physics_frame
	var st_stop: Dictionary = lada.qa_get_state()
	var final_kmh: float = float(st_stop["speed_kmh"])
	print("[QA-LADA-TEST] handbrake_stop final_kmh=%.2f" % final_kmh)
	if final_kmh > 3.0:
		failures.append("stop_failed kmh=%.2f" % final_kmh)

	lada.qa_clear_inputs()

	# Test Phase 2 trunk + wipers toggles
	lada.toggle_trunk()
	lada.toggle_wipers()
	var p2_ok: bool = lada.is_trunk_open() and lada.is_wipers_on() and lada.get_cargo_slots().size() == 2
	print("[QA-LADA-TEST] phase2_trunk_open=%s wipers_on=%s cargo_slots=%d" % [str(lada.is_trunk_open()), str(lada.is_wipers_on()), lada.get_cargo_slots().size()])
	if not p2_ok:
		failures.append("phase2_toggles_failed")

	# Check ForestApproachRoad3D gravel + Outer District landmark surface classifications
	var forest_surf: int = exterior_compound.get_surface_type_at(Vector3(-325.0, ExteriorCompound3D.GRADE_Y, -62.0))
	var surf_name: String = "GRAVEL" if forest_surf == ExteriorCompound3D.SurfaceType.GRAVEL else ("ASPHALT" if forest_surf == ExteriorCompound3D.SurfaceType.ASPHALT else "SNOW")
	var azs_surf: int = exterior_compound.get_surface_type_at(Vector3(-378.0, ExteriorCompound3D.GRADE_Y, -12.0))
	var wh_bay_surf: int = exterior_compound.get_surface_type_at(Vector3(-691.0, ExteriorCompound3D.GRADE_Y, -158.0))
	var wh_spur_surf: int = exterior_compound.get_surface_type_at(Vector3(-652.0, ExteriorCompound3D.GRADE_Y, -114.0))
	var ext_west_surf: int = exterior_compound.get_surface_type_at(Vector3(-1090.0, ExteriorCompound3D.GRADE_Y, -125.0))
	var tunnel_surf: int = exterior_compound.get_surface_type_at(Vector3(-1604.0, ExteriorCompound3D.GRADE_Y, -112.0))
	var south_poi_surf: int = exterior_compound.get_surface_type_at(Vector3(-840.0, ExteriorCompound3D.GRADE_Y, 245.0))
	var north_poi_surf: int = exterior_compound.get_surface_type_at(Vector3(-1040.0, ExteriorCompound3D.GRADE_Y, -365.0))
	print("[QA-LADA-TEST] forest_road_surface=%s azs_asphalt=%s wh_asphalt=%s wh_spur_gravel=%s ext_gravel=%s tunnel_gravel=%s south_poi_gravel=%s north_poi_gravel=%s" % [
		surf_name,
		str(azs_surf == ExteriorCompound3D.SurfaceType.ASPHALT),
		str(wh_bay_surf == ExteriorCompound3D.SurfaceType.ASPHALT),
		str(wh_spur_surf == ExteriorCompound3D.SurfaceType.GRAVEL),
		str(ext_west_surf == ExteriorCompound3D.SurfaceType.GRAVEL),
		str(tunnel_surf == ExteriorCompound3D.SurfaceType.GRAVEL),
		str(south_poi_surf == ExteriorCompound3D.SurfaceType.GRAVEL),
		str(north_poi_surf == ExteriorCompound3D.SurfaceType.GRAVEL),
	])
	if (
		forest_surf != ExteriorCompound3D.SurfaceType.GRAVEL
		or azs_surf != ExteriorCompound3D.SurfaceType.ASPHALT
		or wh_bay_surf != ExteriorCompound3D.SurfaceType.ASPHALT
		or wh_spur_surf != ExteriorCompound3D.SurfaceType.GRAVEL
		or ext_west_surf != ExteriorCompound3D.SurfaceType.GRAVEL
		or tunnel_surf != ExteriorCompound3D.SurfaceType.GRAVEL
		or south_poi_surf != ExteriorCompound3D.SurfaceType.GRAVEL
		or north_poi_surf != ExteriorCompound3D.SurfaceType.GRAVEL
	):
		failures.append("outer_district_surface_failed=%s" % surf_name)

	# Exit vehicle cleanly
	var exit_ok: bool = lada.exit_vehicle()
	await get_tree().process_frame
	var player_on_foot: bool = (not lada.is_driven()) and (not operator_player.is_in_vehicle()) and (get_viewport().get_camera_3d() == operator_player.get_camera())
	print("[QA-LADA-TEST] exit_ok=%s player_on_foot=%s" % [str(exit_ok), str(player_on_foot)])
	if not exit_ok or not player_on_foot:
		failures.append("exit_failed exit=%s on_foot=%s" % [str(exit_ok), str(player_on_foot)])

	print("[QA-LADA-TEST] trimesh=0")
	var passed: bool = failures.is_empty()
	if passed:
		print("[QA-LADA-TEST] ALL PASSED")
	else:
		print("[QA-LADA-TEST] FAILED details=", failures)
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func _spawn_starter_world_items() -> void:
	if _inventory_ctrl == null:
		return
	# Tools & Level-2 Clearance Card atop SovietWorkbench (Y=0.92, X=-0.10, Z=56.78)
	_inventory_ctrl.spawn_world_item("soviet_wrench_32mm", 1, Vector3(-0.56, 0.96, 56.46), Vector3(0.0, 32.0, 0.0))
	_inventory_ctrl.spawn_world_item("soviet_dosimeter_dp5", 1, Vector3(0.42, 0.98, 56.60), Vector3(0.0, -14.0, 0.0))
	_inventory_ctrl.spawn_world_item("komrad_clearance_card", 1, Vector3(0.10, 0.96, 56.55), Vector3(0.0, 12.0, 0.0))
	# Heavy 20L AI-76 Fuel Jerrycan on the courtyard beside the parked Lada
	_inventory_ctrl.spawn_world_item("soviet_jerrycan_20l", 1, Vector3(-26.95, 4.72, -35.85), Vector3(0.0, -35.0, 0.0))


func debug_spawn_items_in_front(player: TurbineHallPlayerController) -> void:
	if _inventory_ctrl == null or player == null:
		return
	var cam: Camera3D = player.get_camera()
	var fwd: Vector3 = -player.global_transform.basis.z
	if cam != null:
		fwd = -cam.global_transform.basis.z
		fwd.y = 0.0
		if fwd.length_squared() < 0.001:
			fwd = Vector3.FORWARD
		fwd = fwd.normalized()
	var base_pos: Vector3 = player.global_position + fwd * 1.45 + Vector3(0.0, 0.95, 0.0)
	var right: Vector3 = fwd.cross(Vector3.UP).normalized()
	var ids: Array[String] = ["pk6_fuse_intact", "soviet_wrench_32mm", "soviet_dosimeter_dp5", "komrad_clearance_card", "soviet_jerrycan_20l"]
	for i: int in range(ids.size()):
		var offset: Vector3 = right * (float(i - 2) * 0.28)
		_inventory_ctrl.spawn_world_item(ids[i], 1, base_pos + offset, Vector3.ZERO)


func _run_qa_inventory_test() -> void:
	var failures: Array[String] = []
	if _inventory_ctrl == null or _fuse_carry_ctrl == null or operator_player == null:
		print("[QA-INVENTORY-TEST] FAILED missing inventory controller or player")
		get_tree().quit(1)
		return

	# 1. Verify legacy fuse workflow passes through the new Inventory adapter
	_run_qa_fuse_assertions()
	print("[QA-INVENTORY-TEST] fuse_compat_ok=true")

	# 2. Verify starter kit (kb1 lantern on belt slot 3, empty active slot 0)
	if not _inventory_ctrl.has_item("soviet_flashlight_kb1"):
		failures.append("missing_starter_kb1")
	if _inventory_ctrl.get_active_held_item() != null:
		failures.append("expected_empty_hands_at_spawn")

	# 3. Smart stacking (pk6_fuse_intact x2 merges into 1 belt slot) & heavy carry lock
	var f_std: InventoryItemData = InventoryItemRegistry.get_item("pk6_fuse_intact")
	var w_32: InventoryItemData = InventoryItemRegistry.get_item("soviet_wrench_32mm")
	var j_can: InventoryItemData = InventoryItemRegistry.get_item("soviet_jerrycan_20l")
	var c_card: InventoryItemData = InventoryItemRegistry.get_item("komrad_clearance_card")
	if f_std == null or w_32 == null or j_can == null or c_card == null:
		failures.append("missing_item_registry_resources")
	else:
		_inventory_ctrl.select_belt_slot(0)
		var r1: int = _inventory_ctrl.try_pickup_item(f_std, 1)
		var r2: int = _inventory_ctrl.try_pickup_item(f_std, 1)
		var cnt_f: int = _inventory_ctrl.belt_container.get_item_count("pk6_fuse_intact")
		var sl0_qty: int = _inventory_ctrl.belt_container.get_slot(0).quantity
		print("[QA-INVENTORY-TEST] stack_pk6 rem=%d/%d total=%d sl0_qty=%d" % [r1, r2, cnt_f, sl0_qty])
		if r1 != 0 or r2 != 0 or cnt_f != 2 or sl0_qty != 2:
			failures.append("stacking_failed")

		# Move 1 stack from belt slot 0 -> satchel slot 0 and verify swap_or_merge_slots
		var swapped: bool = _inventory_ctrl.belt_container.swap_or_merge_slots(0, _inventory_ctrl.satchel_container, 0)
		var in_satchel: int = _inventory_ctrl.satchel_container.get_slot(0).quantity
		if not swapped or in_satchel != 2:
			failures.append("satchel_swap_failed")
		_inventory_ctrl.satchel_container.swap_or_merge_slots(0, _inventory_ctrl.belt_container, 0)

		# Heavy two-handed jerrycan blocks belt slot switching until dropped/stored
		var rj: int = _inventory_ctrl.try_pickup_item(j_can, 1)
		var blocked_switch: bool = not _inventory_ctrl.select_belt_slot(1)
		print("[QA-INVENTORY-TEST] heavy_carry rem=%d active_heavy=%s belt_locked=%s" % [rj, str(_inventory_ctrl.is_carrying_heavy()), str(blocked_switch)])
		if rj != 0 or not _inventory_ctrl.is_carrying_heavy() or not blocked_switch:
			failures.append("heavy_carry_lock_failed")

		# 4. Open Lada trunk & store/retrieve 20L Jerrycan
		var lada: Lada2106Vehicle3D = exterior_compound.get_lada_vehicle() if exterior_compound != null else null
		if lada == null:
			failures.append("missing_lada_for_trunk_test")
		else:
			if not lada.is_trunk_open():
				lada.toggle_trunk()
			var stored_ok: bool = lada.try_interact_trunk_cargo_slot(0, _inventory_ctrl)
			var in_trunk: bool = lada.get_trunk_inventory() != null and lada.get_trunk_inventory().has_item("soviet_jerrycan_20l")
			var hands_freed: bool = not _inventory_ctrl.is_carrying_heavy()
			_inventory_ctrl.select_belt_slot(1)
			var retrieved_ok: bool = lada.try_interact_trunk_cargo_slot(0, _inventory_ctrl)
			var still_in_trunk: bool = lada.get_trunk_inventory().has_item("soviet_jerrycan_20l")
			print("[QA-INVENTORY-TEST] trunk_store=%s in_trunk=%s freed=%s retrieve=%s" % [str(stored_ok), str(in_trunk), str(hands_freed), str(retrieved_ok)])
			if not stored_ok or not in_trunk or not hands_freed or not retrieved_ok or still_in_trunk:
				failures.append("lada_trunk_cargo_failed")
			var dropped_can: WorldItem3D = _inventory_ctrl.drop_active_item(false, 0.0, Vector3(0.0, 0.65, -42.0), Vector3.FORWARD)
			if not is_instance_valid(dropped_can):
				failures.append("drop_can_failed")

		# 5. Clearance card pickup/drop GameState synchronization
		_inventory_ctrl.select_belt_slot(1)
		_inventory_ctrl.try_pickup_item(c_card, 1)
		var card_on: bool = GameState.has_komrad_clearance_card
		var dropped_card: WorldItem3D = _inventory_ctrl.drop_active_item(false, 0.0, Vector3(0.5, 0.65, -42.0), Vector3.FORWARD)
		var card_off: bool = not GameState.has_komrad_clearance_card
		print("[QA-INVENTORY-TEST] clearance_card_sync on=%s off=%s" % [str(card_on), str(card_off)])
		if not card_on or not card_off or not is_instance_valid(dropped_card):
			failures.append("clearance_card_sync_failed")

		# 6. Gentle drop vs Hard Charged Throw fragile porcelain breakage
		_inventory_ctrl.select_belt_slot(0)
		var dropped_intact: WorldItem3D = _inventory_ctrl.drop_active_item(false, 0.0, Vector3(0.0, 0.55, -44.0), Vector3.FORWARD)
		for _f: int in range(25):
			await get_tree().physics_frame
		if not is_instance_valid(dropped_intact) or dropped_intact.item_data.id != "pk6_fuse_intact":
			failures.append("gentle_drop_broke_fuse_unexpectedly")

		var broken_tracker: Array[bool] = [false]
		var on_broken: Callable = func(old_id: String, new_id: String, _pos: Vector3) -> void:
			if old_id == "pk6_fuse_intact" and new_id == "pk6_fuse_blown":
				broken_tracker[0] = true
		SignalBus.world_item_broken.connect(on_broken)

		var thrown_fuse: WorldItem3D = _inventory_ctrl.drop_active_item(true, 1.0, Vector3(0.0, 2.20, -44.0), Vector3(0.0, -0.85, -0.5).normalized())
		for _f2: int in range(90):
			await get_tree().physics_frame
			if broken_tracker[0]:
				break
		if SignalBus.world_item_broken.is_connected(on_broken):
			SignalBus.world_item_broken.disconnect(on_broken)

		var broke_ok: bool = is_instance_valid(thrown_fuse) and thrown_fuse.item_data.id == "pk6_fuse_blown" and broken_tracker[0]
		print("[QA-INVENTORY-TEST] charged_throw_fragile_break=%s thrown_id=%s" % [str(broke_ok), thrown_fuse.item_data.id if is_instance_valid(thrown_fuse) else "NULL"])
		if not broke_ok:
			failures.append("charged_throw_break_failed")

		var test_wrench_wi: WorldItem3D = _inventory_ctrl.spawn_world_item("soviet_wrench_32mm", 1, Vector3(0.0, 0.45, -43.5), Vector3.ZERO)
		await get_tree().physics_frame
		var repick_ok: bool = _inventory_ctrl.try_pickup_world_item(test_wrench_wi) and _inventory_ctrl.has_item("soviet_wrench_32mm")
		if not repick_ok:
			failures.append("world_item_repick_failed")

		# 7. Verify 3D SovietSatchel3D open/close, Layer-7 colliders & drop_slot_item
		var sat: SovietSatchel3D = _inventory_ctrl.get_satchel()
		if sat == null:
			failures.append("missing_soviet_satchel_3d")
		else:
			sat.qa_set_satchel_preview(true, "belt_0")
			var active_trigs: int = sat.qa_get_active_trigger_count()
			var dropped_from_sat: WorldItem3D = _inventory_ctrl.drop_slot_item(_inventory_ctrl.belt_container, 2) if not _inventory_ctrl.belt_container.is_slot_empty(2) else _inventory_ctrl.drop_slot_item(_inventory_ctrl.belt_container, 3)
			sat.qa_set_satchel_preview(false)
			var closed_trigs: int = sat.qa_get_active_trigger_count()
			print("[QA-INVENTORY-TEST] satchel open_trigs=%d closed_trigs=%d drop_slot=%s" % [active_trigs, closed_trigs, str(is_instance_valid(dropped_from_sat))])
			if active_trigs != 13 or closed_trigs != 0 or not is_instance_valid(dropped_from_sat):
				failures.append("satchel_layer7_or_drop_failed")

	print("[QA-INVENTORY-TEST] trimesh=0")
	print("[QA-INVENTORY-TEST] %s" % ("ALL PASSED" if failures.is_empty() else "FAILED details=" + ", ".join(failures)))
	await get_tree().process_frame
	get_tree().quit(0 if failures.is_empty() else 1)


func _configure_qa_elevator_shots() -> void:
	var zc: float = Sector84Elevator3D.PORTAL_Z_CENTER
	_qa_shots = [
		{
			"file": "res://.qa_shots/hallway_01_long_corridor_north.png",
			"pos": Vector3(0.0, 1.66, -31.20),
			"target": Vector3(0.15, 1.58, -53.80),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 0,
			"elev_doors": 1.0,
			"elev_clearance": 1,
		},
		{
			"file": "res://.qa_shots/hallway_02_elevator_bay_portal.png",
			"pos": Vector3(-0.95, 1.58, zc),
			"target": Vector3(2.25, 1.48, zc),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 0,
			"elev_doors": 1.0,
			"elev_clearance": 1,
		},
		{
			"file": "res://.qa_shots/hallway_03_dosimetry_and_reactor_entry.png",
			"pos": Vector3(0.0, 1.66, -42.40),
			"target": Vector3(0.0, 1.62, -58.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 0,
			"elev_doors": 1.0,
			"elev_clearance": 1,
		},
		{
			"file": "res://.qa_shots/elevator_04_cab_console_and_floor.png",
			"pos": Vector3(3.86, 1.46, zc - 0.56),
			"target": Vector3(3.96, 1.05, zc + 1.24),
			"fov": 70.0,
			"bh_open": 0.915,
			"elev_floor": 0,
			"elev_doors": 1.0,
			"elev_clearance": 1,
		},
		{
			"file": "res://.qa_shots/elevator_05_cab_translucent_doors_transit.png",
			"pos": Vector3(4.35, 6.42, zc + 0.59),
			"target": Vector3(2.60, 6.32, zc),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 0.0,
			"elev_clearance": 3,
		},
		{
			"file": "res://.qa_shots/elevator_06_floor1_lobby_test_room.png",
			"pos": Vector3(1.50, 6.66, zc),
			"target": Vector3(-3.50, 6.65, zc),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"elev_clearance": 3,
		},
		{
			"file": "res://.qa_shots/elevator_07_floor3_server_room_test_room.png",
			"pos": Vector3(1.50, 16.66, zc),
			"target": Vector3(-3.50, 16.65, zc),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 3,
			"elev_doors": 1.0,
			"elev_clearance": 3,
		},
		{
			"file": "res://.qa_shots/reactor_08_hall_integrity_check.png",
			"pos": Vector3(5.85, 2.55, -39.60 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(-0.75, 2.65, -55.60 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 70.0,
			"bh_open": 0.915,
			"elev_floor": 0,
			"elev_doors": 1.0,
			"elev_clearance": 1,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_readme_shots() -> void:
	_qa_shots = [
		{
			"file": "res://.qa_shots/readme_turbine_hall_cinematic.png",
			"jpg_file": "res://docs/screenshots/turbine_hall_cinematic.jpg",
			"pos": Vector3(0.42, 1.72, 24.95),
			"target": Vector3(0.95, 2.85, 2.50),
			"fov": 70.0,
			"bh_open": 0.915,
			"rotor_3_deg": 182.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/readme_reactor_hall_cinematic.png",
			"jpg_file": "res://docs/screenshots/reactor_hall_cinematic.jpg",
			"pos": Vector3(5.85, 2.55, -39.60 + RBMKRefuelState.HALL_Z_SHIFT),
			"target": Vector3(-0.75, 2.65, -55.60 + RBMKRefuelState.HALL_Z_SHIFT),
			"fov": 70.0,
			"bh_open": 0.915,
			"delay_sec": 0.45,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_turbine_lookdev_shots() -> void:
	_qa_shots = [
		{
			"file": "res://.qa_shots/turbine_lookdev_01_doorway_hero.png",
			"pos": Vector3(0.42, 1.72, 24.95),
			"target": Vector3(0.95, 2.85, 2.50),
			"fov": 70.0,
			"bh_open": 0.915,
			"rotor_3_deg": 182.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_02_k500_exciter_closeup.png",
			"pos": Vector3(3.05, 2.85, 13.75),
			"target": Vector3(0.35, 2.55, 9.60),
			"fov": 58.0,
			"bh_open": 0.915,
			"delay_sec": 0.25,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_03_wet_aisle_reflections.png",
			"pos": Vector3(5.35, 1.48, 17.50),
			"target": Vector3(4.10, 1.65, -8.50),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.25,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_04_upper_catwalk_truss_overview.png",
			"pos": Vector3(-9.10, 6.20, 15.20),
			"target": Vector3(3.60, 4.60, -5.50),
			"fov": 68.0,
			"bh_open": 0.915,
			"delay_sec": 0.25,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_05_ptn1_pipe_gallery.png",
			"pos": Vector3(4.55, 2.35, 13.40),
			"target": Vector3(8.10, 1.55, 8.20),
			"fov": 58.0,
			"bh_open": 0.915,
			"delay_sec": 0.25,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_06_switchgear_exit_bay.png",
			"pos": Vector3(8.15, 1.85, 19.35),
			"target": Vector3(11.96, 1.65, 16.55),
			"fov": 58.0,
			"bh_open": 0.915,
			"hv_open": 0.65,
			"hv_sparks": true,
			"delay_sec": 0.25,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_workshop_shots() -> void:
	_qa_shots = [
		{
			"file": "res://.qa_shots/workshop_01_corridor_door_closed.png",
			"pos": Vector3(0.0, 1.66, 46.60),
			"target": Vector3(0.0, 1.56, 50.25),
			"fov": 68.0,
			"south_door": 0.0,
		},
		{
			"file": "res://.qa_shots/workshop_02_door_open_entry.png",
			"pos": Vector3(0.25, 1.66, 47.40),
			"target": Vector3(0.20, 1.38, 56.20),
			"fov": 72.0,
			"south_door": 92.0 / 96.0,
		},
		{
			"file": "res://.qa_shots/workshop_03_workbench_pegboard.png",
			"pos": Vector3(-0.65, 1.62, 53.65),
			"target": Vector3(0.05, 1.30, 57.10),
			"fov": 68.0,
			"south_door": 92.0 / 96.0,
		},
		{
			"file": "res://.qa_shots/workshop_04_east_wing_fuse_rack.png",
			"pos": Vector3(3.15, 1.64, 55.95),
			"target": Vector3(5.35, 1.28, 53.50),
			"fov": 72.0,
			"south_door": 92.0 / 96.0,
		},
		{
			"file": "res://.qa_shots/workshop_05_storage_reverse.png",
			"pos": Vector3(1.85, 1.68, 54.05),
			"target": Vector3(6.25, 1.10, 55.65),
			"fov": 74.0,
			"south_door": 92.0 / 96.0,
		},
		{
			"file": "res://.qa_shots/workshop_06_brownout_emergency.png",
			"pos": Vector3(0.65, 1.64, 55.60),
			"target": Vector3(0.0, 1.52, 50.75),
			"fov": 72.0,
			"south_door": 92.0 / 96.0,
			"facility_mw": 0.0,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _run_qa_fuse_assertions() -> void:
	assert(spare_parts_workshop != null and hv_switchgear != null and _fuse_carry_ctrl != null and operator_player != null)
	assert(not operator_player.is_controls_enabled(), "Expected player controls disabled during QA")
	assert(spare_parts_workshop.get_fuse_count() == 7, "Expected 7 spare fuses on workshop rack")
	assert(_fuse_carry_ctrl.qa_try_interact_workshop_slot(0) == "picked_standard")
	assert(spare_parts_workshop.get_fuse_count() == 6)
	assert(_fuse_carry_ctrl.qa_try_interact_workshop_slot(4) == "rejected")
	assert(_fuse_carry_ctrl.qa_try_interact_workshop_slot(0) == "returned")
	assert(spare_parts_workshop.get_fuse_count() == 7)

	hv_switchgear.set_door_open_immediate(1.0)
	hv_switchgear.set_knife_throw_immediate(0.0)
	GameState.set_fuse_state("k500", Sector84Types.FuseState.BLOWN)
	assert(not GameState.is_circuit_powered("k500"))
	assert(_fuse_carry_ctrl.qa_try_interact_switchgear_fuse("k500") == "live_spark_blocked")

	hv_switchgear.set_knife_throw_immediate(1.0)
	assert(_fuse_carry_ctrl.qa_try_interact_switchgear_fuse("k500") == "pulled_blown")
	assert(GameState.get_fuse_state("k500") == Sector84Types.FuseState.EMPTY)
	_fuse_carry_ctrl.qa_set_held_fuse("", false)

	assert(_fuse_carry_ctrl.qa_try_interact_workshop_slot(4) == "picked_big_k500")
	assert(_fuse_carry_ctrl.qa_try_interact_switchgear_fuse("k500") == "inserted_intact")
	assert(GameState.get_fuse_state("k500") == Sector84Types.FuseState.INTACT)
	hv_switchgear.set_knife_throw_immediate(0.0)
	assert(GameState.is_circuit_powered("k500"))

	GameState.reset_all_fuses()
	spare_parts_workshop.restock_all_fuses()
	_fuse_carry_ctrl.qa_set_held_fuse("big_k500", true)
	assert(_fuse_carry_ctrl.qa_try_throw_fuse_in_chute() == "disposed")
	assert(_fuse_carry_ctrl.held_fuse_kind.is_empty())
	_fuse_carry_ctrl.qa_set_held_fuse("", false)
	if _fuse_debug_menu != null:
		_fuse_debug_menu.qa_test_fsr_toggle()
	set_catwalk_sconce_energy(60.0)
	set_catwalk_fl_energy(30.0)
	set_catwalk_sconce_specular(1.20)


func _qa_raycast_collider(from_world: Vector3, to_world: Vector3) -> Object:
	var world: World3D = get_world_3d()
	if world == null:
		return null
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from_world, to_world, (1 << 0) | (1 << 1))
	if operator_player != null:
		query.exclude = [operator_player.get_rid()]
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit.get("collider")


func _run_qa_fuse_raycast_assertions() -> void:
	hv_switchgear.set_door_open_immediate(1.0)
	hv_switchgear.set_knife_throw_immediate(1.0)
	await get_tree().physics_frame
	await get_tree().physics_frame

	var hit_slot0: Object = _qa_raycast_collider(Vector3(5.10, 1.66, 54.45), Vector3(4.38, 1.531, 53.261))
	assert(hit_slot0 is Node and (hit_slot0 as Node).has_meta("workshop_fuse_slot_idx") and int((hit_slot0 as Node).get_meta("workshop_fuse_slot_idx")) == 0, "Workshop slot 0 raycast blocked: %s" % str(hit_slot0))

	var hit_slot5: Object = _qa_raycast_collider(Vector3(5.10, 1.66, 54.45), Vector3(5.10, 1.091, 53.261))
	assert(hit_slot5 is Node and (hit_slot5 as Node).has_meta("workshop_fuse_slot_idx") and int((hit_slot5 as Node).get_meta("workshop_fuse_slot_idx")) == 5, "Workshop big slot 5 raycast blocked: %s" % str(hit_slot5))

	var hit_scrap: Object = _qa_raycast_collider(Vector3(1.54, 1.66, 55.60), Vector3(1.54, 0.42, 56.85))
	assert(hit_scrap is Node and bool((hit_scrap as Node).get_meta("workshop_scrap_bin", false)), "Workshop scrap bin raycast blocked: %s" % str(hit_scrap))

	var sw_eye: Vector3 = hv_switchgear.to_global(Vector3(0.0, 1.66, 1.25))
	var bay_specs: Array[Array] = [
		["ptn1", -0.36],
		["ptn2", -0.20],
		["k500", 0.00],
		["tgsn", 0.20],
		["rzm_crane", 0.36],
	]
	for bspec: Array in bay_specs:
		var cid: String = str(bspec[0])
		var fx: float = float(bspec[1])
		var target_pt: Vector3 = hv_switchgear.to_global(Vector3(fx, 1.24, 0.20))
		var hit_bay: Object = _qa_raycast_collider(sw_eye, target_pt)
		assert(hit_bay is Node and str((hit_bay as Node).get_meta("hv_fuse_circuit_id", "")) == cid, "Switchgear bay %s raycast blocked by: %s" % [cid, str(hit_bay)])

	var chute_eye: Vector3 = hv_switchgear.to_global(Vector3(1.05, 1.66, 1.25))
	var chute_tgt: Vector3 = hv_switchgear.to_global(Vector3(1.05, 1.18, 0.22))
	var hit_chute: Object = _qa_raycast_collider(chute_eye, chute_tgt)
	assert(hit_chute is Node and bool((hit_chute as Node).get_meta("hv_fuse_disposal_chute", false)), "Wall disposal chute raycast blocked by: %s" % str(hit_chute))

	GameState.reset_all_fuses()
	hv_switchgear.set_door_open_immediate(0.0)
	hv_switchgear.set_knife_throw_immediate(0.0)
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])

	print("[QA-FUSE-TEST] ALL PASSED")


func _configure_qa_fuse_shots() -> void:
	var z_shift: float = RBMKRefuelState.HALL_Z_SHIFT
	_qa_shots = [
		{
			"file": "res://.qa_shots/fuse_01_workshop_dual_rack.png",
			"pos": Vector3(3.45, 1.56, 55.65),
			"target": Vector3(5.10, 1.24, 53.20),
			"fov": 68.0,
			"hv_open": 0.0,
			"hv_breaker": 0.0,
			"fuse_overrides": {},
		},
		{
			"file": "res://.qa_shots/fuse_02_switchgear_5bay_intact.png",
			"pos": Vector3(10.68, 1.52, 16.95),
			"target": Vector3(11.96, 1.44, 16.95),
			"fov": 64.0,
			"hv_open": 1.0,
			"hv_breaker": 0.0,
			"fuse_overrides": {},
		},
		{
			"file": "res://.qa_shots/fuse_03_switchgear_blown_live_spark.png",
			"pos": Vector3(10.72, 1.48, 16.95),
			"target": Vector3(11.96, 1.40, 16.95),
			"fov": 64.0,
			"hv_open": 1.0,
			"hv_breaker": 0.0,
			"fuse_overrides": {
				"k500": Sector84Types.FuseState.BLOWN,
				"rzm_crane": Sector84Types.FuseState.BLOWN,
			},
			"live_spark_circuit": "k500",
			"delay_sec": 0.08,
		},
		{
			"file": "res://.qa_shots/fuse_04_switchgear_isolated_empty_held.png",
			"pos": Vector3(10.68, 1.50, 16.95),
			"target": Vector3(11.96, 1.38, 16.95),
			"fov": 68.0,
			"use_player_cam": true,
			"hv_open": 1.0,
			"hv_breaker": 1.0,
			"fuse_overrides": {
				"k500": Sector84Types.FuseState.EMPTY,
				"rzm_crane": Sector84Types.FuseState.BLOWN,
			},
			"held_kind": "big_k500",
			"held_blown": false,
		},
		{
			"file": "res://.qa_shots/fuse_05_debug_menu_and_rzm_fault.png",
			"pos": Vector3(-11.72, 6.26, -54.50 + z_shift),
			"target": Vector3(-10.85, 5.45, -54.50 + z_shift),
			"fov": 68.0,
			"hv_open": 0.0,
			"hv_breaker": 0.0,
			"fuse_overrides": {
				"k500": Sector84Types.FuseState.BLOWN,
				"rzm_crane": Sector84Types.FuseState.BLOWN,
			},
			"debug_menu": true,
			"delay_sec": 0.25,
		},
		{
			"file": "res://.qa_shots/fuse_06_wall_chute_and_switchgear.png",
			"pos": Vector3(9.65, 1.54, 17.50),
			"target": Vector3(11.96, 1.28, 17.50),
			"fov": 70.0,
			"hv_open": 1.0,
			"hv_breaker": 0.0,
			"fuse_overrides": {},
		},
		{
			"file": "res://.qa_shots/fuse_07_north_banner_3lamps.png",
			"pos": Vector3(5.40, 2.20, -18.50),
			"target": Vector3(0.0, 7.60, -29.90),
			"fov": 68.0,
			"hv_open": 0.0,
			"hv_breaker": 0.0,
			"fuse_overrides": {},
		},
		{
			"file": "res://.qa_shots/fuse_08_catwalk_shadows_on_floor.png",
			"pos": Vector3(-1.50, 1.80, 12.50),
			"target": Vector3(-10.50, 2.50, 6.50),
			"fov": 68.0,
			"hv_open": 0.0,
			"hv_breaker": 0.0,
			"fuse_overrides": {},
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_batch1_shots() -> void:
	var zc: float = Sector84Elevator3D.PORTAL_Z_CENTER
	var z_shift: float = RBMKRefuelState.HALL_Z_SHIFT
	_qa_shots = [
		{
			"file": "res://.qa_shots/batch1_01_turbine_hall_comms_dp6.png",
			"pos": Vector3(10.05, 1.92, 12.86),
			"target": Vector3(11.955, 1.95, 12.86),
			"fov": 64.0,
			"bh_open": 0.915,
			"delay_sec": 0.25,
		},
		{
			"file": "res://.qa_shots/batch1_02_reactor_hall_comms_dp6.png",
			"pos": Vector3(-4.20, 1.65, -38.10 + z_shift),
			"target": Vector3(-4.20, 1.65, -36.03 + z_shift),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch1_03_reactor_fire_station_lamp.png",
			"pos": Vector3(10.45, 2.30, -39.17 + z_shift),
			"target": Vector3(12.94, 2.30, -39.17 + z_shift),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch1_04_booth_interior_phone_lamps.png",
			"pos": Vector3(-10.85, 6.25, -53.20 + z_shift),
			"target": Vector3(-12.90, 6.30, -51.80 + z_shift),
			"fov": 72.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch1_05_elevator_cab_lamp.png",
			"pos": Vector3(4.55, 1.55, zc + 0.55),
			"target": Vector3(3.64, 2.52, zc),
			"fov": 70.0,
			"bh_open": 0.915,
			"elev_floor": 0,
			"elev_doors": 1.0,
			"elev_clearance": 1,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch1_06_elevator_f1_room_lamp.png",
			"pos": Vector3(1.10, 6.60, zc + 0.60),
			"target": Vector3(-1.00, 8.20, zc),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.20,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_batch3_shots() -> void:
	var z_shift: float = RBMKRefuelState.HALL_Z_SHIFT
	_qa_shots = [
		{
			"file": "res://.qa_shots/batch3_01_tk6_cask_flatcar.png",
			"pos": Vector3(-5.20, 2.35, -60.20 + z_shift),
			"target": Vector3(-9.50, 2.15, -64.50 + z_shift),
			"fov": 58.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch3_02_mobile_decon_cart.png",
			"pos": Vector3(4.15, 1.48, -42.05 + z_shift),
			"target": Vector3(5.80, 0.85, -43.50 + z_shift),
			"fov": 54.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch3_03_pool_dosimeter_pedestal.png",
			"pos": Vector3(6.45, 1.38, -48.35 + z_shift),
			"target": Vector3(8.08, 1.15, -47.90 + z_shift),
			"fov": 54.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch3_04_booth_mimic_board.png",
			"pos": Vector3(-10.50, 6.45, -53.95 + z_shift),
			"target": Vector3(-12.95, 6.48, -54.50 + z_shift),
			"fov": 70.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch3_05_booth_swivel_chair.png",
			"pos": Vector3(-12.35, 5.65, -53.20 + z_shift),
			"target": Vector3(-11.45, 5.10, -55.00 + z_shift),
			"fov": 64.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch3_06_wrench_aframe_rack.png",
			"pos": Vector3(-6.50, 1.18, -45.35 + z_shift),
			"target": Vector3(-6.95, 0.85, -47.00 + z_shift),
			"fov": 58.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_batch4_shots() -> void:
	_qa_shots = [
		{
			"file": "res://.qa_shots/batch4_01_workshop_valve_shelving.png",
			"pos": Vector3(4.65, 1.38, 54.65),
			"target": Vector3(4.65, 1.05, 57.05),
			"fov": 64.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch4_02_workshop_drums_op5_rack.png",
			"pos": Vector3(5.35, 1.25, 54.95),
			"target": Vector3(7.32, 0.62, 55.10),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch4_03_workshop_zip_cabinet_board.png",
			"pos": Vector3(0.35, 1.38, 53.90),
			"target": Vector3(-2.15, 1.28, 53.75),
			"fov": 68.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch4_04_turbine_oil_drums.png",
			"pos": Vector3(9.10, 1.28, 13.65),
			"target": Vector3(10.92, 0.72, 13.30),
			"fov": 56.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch4_05_mechanics_tool_cart.png",
			"pos": Vector3(6.20, 1.38, 13.75),
			"target": Vector3(7.15, 0.68, 12.55),
			"fov": 54.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch4_06_tripod_work_lamp.png",
			"pos": Vector3(1.55, 2.45, 7.85),
			"target": Vector3(2.68, 2.15, 9.45),
			"fov": 58.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_batch5_shots() -> void:
	var z_shift: float = RBMKRefuelState.HALL_Z_SHIFT
	_qa_shots = [
		{
			"file": "res://.qa_shots/batch5_01_south_rzb04_pk4_lsp.png",
			"pos": Vector3(-0.45, 1.58, 30.55),
			"target": Vector3(0.55, 1.56, 33.40),
			"fov": 68.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch5_02_south_vestibule_board_pull.png",
			"pos": Vector3(0.35, 1.62, 27.95),
			"target": Vector3(2.65, 1.58, 27.85),
			"fov": 68.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch5_03_south_hand_truck_valve.png",
			"pos": Vector3(0.25, 1.05, 45.05),
			"target": Vector3(1.62, 0.56, 46.20),
			"fov": 56.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch5_04_north_rzb04_interlock_lsp.png",
			"pos": Vector3(0.55, 1.58, -37.25),
			"target": Vector3(-0.95, 1.58, -41.90),
			"fov": 72.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch5_05_north_pk4_hydrant.png",
			"pos": Vector3(-0.15, 1.48, -34.15),
			"target": Vector3(2.12, 1.38, -32.70),
			"fov": 58.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch5_06_north_alarm_pull_lsp.png",
			"pos": Vector3(0.05, 1.62, -49.55),
			"target": Vector3(2.12, 1.56, -51.50),
			"fov": 68.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch5_07_turbine_hatch_kit.png",
			"pos": Vector3(5.75, 1.38, 14.30),
			"target": Vector3(4.78, 0.22, 12.95),
			"fov": 56.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch5_08_turbine_hose_and_clock.png",
			"pos": Vector3(10.05, 1.85, 14.35),
			"target": Vector3(11.95, 1.82, 14.15),
			"fov": 72.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch5_09_turbine_pendant_and_lamps.png",
			"pos": Vector3(-2.35, 3.05, 6.45),
			"target": Vector3(-3.35, 2.88, 5.58),
			"fov": 54.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch5_10_banner_lamps_and_reactor_clock.png",
			"pos": Vector3(0.25, 7.20, -26.40),
			"target": Vector3(0.0, 7.95, -29.50),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch5_11_reactor_wall_clock.png",
			"pos": Vector3(-4.20, 1.88, -37.85 + z_shift),
			"target": Vector3(-4.20, 1.92, -36.03 + z_shift),
			"fov": 60.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch5_12_workshop_ceiling_lsp.png",
			"pos": Vector3(0.75, 2.05, 51.80),
			"target": Vector3(0.75, 3.30, 53.40),
			"fov": 68.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_batch6_shots() -> void:
	_qa_stage = 0
	_qa_warmup = 0
	_qa_delay_acc = 0.0
	var ptn1_cam: Vector3 = Vector3(6.50, 2.85, 11.00)
	var ptn1_tgt: Vector3 = Vector3(7.95, 2.25, 9.75)
	if aux_ptn1 != null:
		ptn1_cam = aux_ptn1.to_global(Vector3(-1.45, 2.85, -0.05))
		ptn1_tgt = aux_ptn1.to_global(Vector3(0.0, 2.22, -1.25))

	_qa_shots = [
		{
			"file": "res://.qa_shots/batch6_01_k500_beacon_closeup.png",
			"pos": Vector3(1.45, 5.42, 8.20),
			"target": Vector3(0.0, 4.95, 6.825),
			"fov": 52.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch6_02_k500_trip_lever.png",
			"pos": Vector3(3.85, 2.92, 4.75),
			"target": Vector3(2.04, 2.52, 3.72),
			"fov": 52.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch6_03_k500_manifold_trees.png",
			"pos": Vector3(4.05, 3.00, 6.55),
			"target": Vector3(2.55, 2.85, 3.25),
			"fov": 58.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch6_04_aux_skid_beacon.png",
			"pos": ptn1_cam,
			"target": ptn1_tgt,
			"fov": 52.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch6_05_south_security_door.png",
			"pos": Vector3(0.35, 1.62, 47.45),
			"target": Vector3(0.15, 1.48, 50.10),
			"fov": 64.0,
			"bh_open": 0.915,
			"south_door": 0.0,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch6_06_south_tech_door.png",
			"pos": Vector3(-0.35, 1.42, 42.30),
			"target": Vector3(-2.12, 1.38, 44.00),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch6_07_north_blast_doors.png",
			"pos": Vector3(0.35, 1.58, -32.95),
			"target": Vector3(0.0, 1.45, -30.35),
			"fov": 66.0,
			"bh_open": 0.915,
			"airlock_0": 0.18,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch6_08_north_tech_door.png",
			"pos": Vector3(0.25, 1.42, -34.25),
			"target": Vector3(-2.15, 1.38, -36.00),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch6_09_elevator_landing_portal.png",
			"pos": Vector3(0.10, 1.52, -39.95),
			"target": Vector3(2.25, 1.48, -39.85),
			"fov": 64.0,
			"bh_open": 0.915,
			"elev_floor": 0,
			"elev_doors": 0.0,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch6_10_elevator_cab_console_interior.png",
			"pos": Vector3(3.85, 1.46, -40.28),
			"target": Vector3(3.96, 1.32, -38.80),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 0,
			"elev_doors": 0.0,
			"elev_clearance": 3,
			"delay_sec": 0.20,
		},
		{
			"file": "res://.qa_shots/batch6_11_elevator_cab_doors_open_ceiling.png",
			"pos": Vector3(4.65, 1.38, -39.25),
			"target": Vector3(3.20, 1.72, -40.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 0,
			"elev_doors": 1.0,
			"delay_sec": 0.20,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_server_room_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_qa_stage = 0
	_qa_warmup = 0
	_qa_delay_acc = 0.0
	_qa_shots = [
		{
			"file": "res://.qa_shots/server_room_01_elevator_reveal.png",
			"pos": Vector3(1.55, 16.65, -40.00),
			"target": Vector3(-16.60, 18.20, -40.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 3,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/server_room_02_core_monolith_closeup.png",
			"pos": Vector3(-10.80, 16.95, -38.40),
			"target": Vector3(-16.60, 18.55, -40.00),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 3,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/server_room_03_techno_nest_overhead.png",
			"pos": Vector3(-8.40, 16.35, -40.00),
			"target": Vector3(-16.60, 21.85, -40.00),
			"fov": 78.0,
			"bh_open": 0.915,
			"elev_floor": 3,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/server_room_04_tape_racks_and_floor_trench.png",
			"pos": Vector3(-16.60, 16.65, -32.20),
			"target": Vector3(-21.20, 16.55, -46.80),
			"fov": 70.0,
			"bh_open": 0.915,
			"elev_floor": 3,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/server_room_05_diagnostic_console_crts.png",
			"pos": Vector3(-13.85, 16.62, -42.40),
			"target": Vector3(-12.20, 16.05, -43.80),
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 3,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/server_room_06_cryo_chiller_and_sorter.png",
			"pos": Vector3(-3.00, 17.05, -43.40),
			"target": Vector3(-9.80, 16.20, -47.70),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 3,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/server_room_07_west_cybernetics_bust_and_ferns.png",
			"pos": Vector3(-24.40, 16.85, -40.00),
			"target": Vector3(-29.90, 17.20, -40.00),
			"fov": 66.0,
			"bh_open": 0.915,
			"elev_floor": 3,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/server_room_08_balcony_cathedral_overview.png",
			"pos": Vector3(-7.40, 21.35, -50.30),
			"target": Vector3(-17.60, 17.00, -39.20),
			"fov": 76.0,
			"bh_open": 0.915,
			"elev_floor": 3,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_control_room_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_qa_shots = [
		{
			"file": "res://.qa_shots/control_room_01_vestibule_entry.png",
			"pos": Vector3(1.55, 11.65, -40.00),
			"target": Vector3(-15.50, 11.75, -40.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 2,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/control_room_02_cctv_wall_wide.png",
			"pos": Vector3(-16.10, 12.10, -44.20),
			"target": Vector3(-16.125, 11.95, -51.35),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 2,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/control_room_03_cctv_wall_closeup.png",
			"pos": Vector3(-16.125, 11.82, -47.90),
			"target": Vector3(-16.125, 11.82, -51.35),
			"fov": 58.0,
			"bh_open": 0.915,
			"elev_floor": 2,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/control_room_04_reserved_bays_and_trenches.png",
			"pos": Vector3(-10.20, 12.15, -36.80),
			"target": Vector3(-19.20, 10.65, -41.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 2,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/control_room_05_west_mimic_alcove_and_arches.png",
			"pos": Vector3(-18.80, 12.10, -40.00),
			"target": Vector3(-30.20, 12.10, -40.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 2,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/control_room_06_briefing_lounge_and_plants.png",
			"pos": Vector3(-10.40, 11.85, -37.10),
			"target": Vector3(-16.20, 10.90, -33.20),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 2,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/control_room_07_mezzanine_cathedral_overview.png",
			"pos": Vector3(-2.80, 14.95, -32.45),
			"target": Vector3(-20.00, 11.40, -43.50),
			"fov": 78.0,
			"bh_open": 0.915,
			"elev_floor": 2,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/control_room_08_reverse_to_mezz_and_elevator.png",
			"pos": Vector3(-23.20, 12.15, -42.60),
			"target": Vector3(-2.50, 12.25, -39.50),
			"fov": 76.0,
			"bh_open": 0.915,
			"elev_floor": 2,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.35,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_lobby_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_qa_shots = [
		{
			"file": "res://.qa_shots/lobby_01_vestibule_elevator_entry.png",
			"pos": Vector3(1.55, 6.65, -40.00),
			"target": Vector3(-13.50, 6.60, -40.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/lobby_02_security_booth_closeup.png",
			"pos": Vector3(-6.20, 6.62, -41.10),
			"target": Vector3(-7.80, 6.45, -44.60),
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/lobby_03_turnstile_checkpoint_line.png",
			"pos": Vector3(-4.60, 6.50, -38.60),
			"target": Vector3(-8.40, 6.05, -41.40),
			"fov": 64.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/lobby_04_west_main_entrance_portal.png",
			"pos": Vector3(-9.40, 6.72, -40.00),
			"target": Vector3(-14.55, 6.85, -40.00),
			"fov": 70.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/lobby_05_south_waiting_lounge_honor_board.png",
			"pos": Vector3(-8.10, 6.68, -38.40),
			"target": Vector3(-8.10, 6.45, -33.50),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/lobby_06_chandeliers_and_coffered_ceiling.png",
			"pos": Vector3(-6.45, 6.22, -35.65),
			"target": Vector3(-9.80, 8.20, -42.60),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/lobby_07_wide_lobby_overview.png",
			"pos": Vector3(-2.35, 8.45, -33.90),
			"target": Vector3(-10.50, 6.35, -41.20),
			"fov": 78.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/lobby_08_reverse_to_elevator.png",
			"pos": Vector3(-11.20, 6.68, -40.00),
			"target": Vector3(1.80, 6.55, -40.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"elev_clearance": 3,
			"delay_sec": 0.40,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_forest_road_shots() -> void:
	_qa_shots = [
		{
			"file": "res://.qa_shots/forest_01_deep_start.png",
			"pos": Vector3(-814.00, 6.20, -60.30),
			"target": Vector3(-735.00, 6.80, -38.00),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/forest_02_winding_bend_mist.png",
			"pos": Vector3(-630.00, 6.50, -15.50),
			"target": Vector3(-545.00, 6.20, -40.50),
			"fov": 70.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/forest_03_forestry_post_flicker.png",
			"pos": Vector3(-522.00, 6.20, -47.00),
			"target": Vector3(-495.00, 5.80, -64.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/forest_04_thinning_treeline_reveal.png",
			"pos": Vector3(-415.00, 6.80, -83.50),
			"target": Vector3(-85.00, 28.00, -56.00),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/forest_05_clearing_kpp1_vista.png",
			"pos": Vector3(-282.00, 6.80, -46.50),
			"target": Vector3(-115.00, 18.00, -40.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/forest_06_aerial_winding_path.png",
			"pos": Vector3(-640.00, 82.00, 125.00),
			"target": Vector3(-395.00, 8.00, -55.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.40,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])



func _configure_qa_lada_shots() -> void:
	_qa_shots = [
		{
			"file": "res://.qa_shots/lada_p2_01_courtyard_cad_hero.png",
			"pos": Vector3(-33.40, 5.75, -33.50),
			"target": Vector3(-28.40, 5.10, -37.20),
			"fov": 54.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-28.50, 4.42, -37.20),
			"lada_yaw": 90.0,
			"lada_speed_mps": 0.0,
			"lada_steer": -0.20,
			"lada_rpm": 880.0,
			"lada_gear": 0,
			"lada_lights": 1,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/lada_p2_02_cockpit_mirror_gauges.png",
			"pos": Vector3(-92.00, 5.57, -38.50),
			"target": Vector3(-175.00, 5.45, -40.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"boom_open": true,
			"use_lada_cockpit_cam": true,
			"lada_pos": Vector3(-92.00, 4.42, -38.50),
			"lada_yaw": 90.0,
			"lada_speed_mps": 15.2,
			"lada_steer": 0.25,
			"lada_rpm": 3250.0,
			"lada_gear": 3,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": false,
			"lada_wipers_on": true,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/lada_p2_03_open_door_and_trunk_cargo.png",
			"pos": Vector3(-25.10, 5.82, -34.25),
			"target": Vector3(-28.45, 5.15, -37.20),
			"fov": 54.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-28.50, 4.42, -37.20),
			"lada_yaw": 90.0,
			"lada_speed_mps": 0.0,
			"lada_steer": 0.12,
			"lada_rpm": 880.0,
			"lada_gear": 0,
			"lada_lights": 1,
			"lada_ignition": true,
			"lada_park_brake": true,
			"lada_brake": 1.0,
			"lada_trunk_open": true,
			"lada_door_fl_open": true,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/lada_p2_04_kpp1_gatehouse_pass.png",
			"pos": Vector3(-184.20, 6.25, -34.20),
			"target": Vector3(-173.50, 5.25, -39.50),
			"fov": 60.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"boom_open": true,
			"lada_pos": Vector3(-174.50, 4.42, -38.20),
			"lada_yaw": 90.0,
			"lada_speed_mps": 9.5,
			"lada_steer": 0.08,
			"lada_rpm": 2400.0,
			"lada_gear": 2,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": false,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/lada_p2_05_forest_road_highbeams.png",
			"pos": Vector3(-325.00, 5.57, -62.00),
			"target": Vector3(-415.00, 5.45, -84.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"use_lada_cockpit_cam": true,
			"lada_pos": Vector3(-325.00, 4.42, -62.00),
			"lada_yaw": 74.0,
			"lada_speed_mps": 12.8,
			"lada_steer": 0.34,
			"lada_rpm": 2950.0,
			"lada_gear": 2,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": false,
			"lada_wipers_on": true,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/lada_p2_06_wheel_arch_closeup.png",
			"pos": Vector3(-30.95, 5.18, -35.05),
			"target": Vector3(-29.25, 4.88, -36.50),
			"fov": 44.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-28.50, 4.42, -37.20),
			"lada_yaw": 90.0,
			"lada_speed_mps": 0.0,
			"lada_steer": -0.32,
			"lada_rpm": 880.0,
			"lada_gear": 0,
			"lada_lights": 1,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.35,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func get_inventory_controller() -> PlayerInventoryController3D:
	return _inventory_ctrl


func _qa_populate_demo_satchel() -> void:
	if _inventory_ctrl == null:
		return
	_inventory_ctrl.belt_container.clear_all()
	_inventory_ctrl.satchel_container.clear_all()
	_inventory_ctrl.heavy_container.clear_all()
	_inventory_ctrl.active_belt_slot = 0

	_inventory_ctrl.belt_container.add_item_prefer_slot(InventoryItemRegistry.get_item("pk6_fuse_intact"), 2, 0)
	_inventory_ctrl.belt_container.add_item_prefer_slot(InventoryItemRegistry.get_item("komrad_clearance_card"), 1, 1)
	_inventory_ctrl.belt_container.add_item_prefer_slot(InventoryItemRegistry.get_item("soviet_wrench_32mm"), 1, 2)
	_inventory_ctrl.belt_container.add_item_prefer_slot(InventoryItemRegistry.get_item("soviet_flashlight_kb1"), 1, 3)

	_inventory_ctrl.satchel_container.add_item_prefer_slot(InventoryItemRegistry.get_item("soviet_dosimeter_dp5"), 1, 0)
	_inventory_ctrl.satchel_container.add_item_prefer_slot(InventoryItemRegistry.get_item("pk6_fuse_blown"), 1, 1)
	_inventory_ctrl.satchel_container.add_item_prefer_slot(InventoryItemRegistry.get_item("pk6_fuse_intact"), 1, 4)


func _configure_qa_inventory_shots() -> void:
	if _inventory_ctrl != null:
		# Add an extra workbench fuse + floor shattered/intact fuse pair for shots 01 and 05
		_inventory_ctrl.spawn_world_item("pk6_fuse_intact", 1, Vector3(-0.34, 0.98, 56.58), Vector3(90.0, 24.0, 0.0))
		_inventory_ctrl.spawn_world_item("pk6_fuse_intact", 1, Vector3(-0.18, 0.06, -43.25), Vector3(90.0, 28.0, 0.0))
		_inventory_ctrl.spawn_world_item("pk6_fuse_blown", 1, Vector3(0.18, 0.06, -43.25), Vector3(90.0, -34.0, 0.0))

	_qa_shots = [
		{
			"file": "res://.qa_shots/inv_p2_01_workbench_starter_items.png",
			"pos": Vector3(-0.10, 1.56, 55.62),
			"target": Vector3(-0.10, 0.94, 56.60),
			"fov": 56.0,
			"south_door": 92.0 / 96.0,
			"bh_open": 0.915,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/inv_p2_02_held_viewmodel_lantern.png",
			"pos": Vector3(0.05, 1.66, 25.00),
			"target": Vector3(0.80, 2.25, 4.00),
			"fov": 72.0,
			"use_player_cam": true,
			"qa_populate_satchel": true,
			"qa_held_item": "soviet_flashlight_kb1",
			"qa_flashlight": true,
			"satchel_open": false,
			"bh_open": 0.915,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/inv_p2_03_satchel_open_overview.png",
			"pos": Vector3(0.05, 1.66, 25.00),
			"target": Vector3(0.80, 2.25, 4.00),
			"fov": 72.0,
			"use_player_cam": true,
			"qa_populate_satchel": true,
			"qa_flashlight": false,
			"satchel_open": true,
			"satchel_hover": "",
			"dof_enabled": true,
			"dof_dist": 0.78,
			"bh_open": 0.915,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/inv_p2_04_satchel_hover_inspect.png",
			"pos": Vector3(0.05, 1.66, 25.00),
			"target": Vector3(0.80, 2.25, 4.00),
			"fov": 58.0,
			"use_player_cam": true,
			"qa_populate_satchel": true,
			"qa_flashlight": false,
			"satchel_open": true,
			"satchel_hover": "belt_0",
			"dof_enabled": true,
			"dof_dist": 0.78,
			"bh_open": 0.915,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/inv_p2_05_thrown_shattered_fuse.png",
			"pos": Vector3(0.0, 0.72, -41.95),
			"target": Vector3(0.0, 0.04, -43.25),
			"fov": 52.0,
			"satchel_open": false,
			"bh_open": 0.915,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/inv_p2_06_lada_trunk_loaded_cargo.png",
			"pos": Vector3(-25.45, 5.95, -35.85),
			"target": Vector3(-26.95, 4.92, -37.20),
			"fov": 48.0,
			"satchel_open": false,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-28.50, 4.42, -37.20),
			"lada_yaw": 90.0,
			"lada_trunk_open": true,
			"lada_trunk_items": ["soviet_jerrycan_20l", "pk6_k500_intact"],
			"lada_lights": 1,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.40,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_outer_district_shots() -> void:
	_qa_shots = [
		{
			"file": "res://.qa_shots/outer_01_azs84_hero_lada.png",
			"pos": Vector3(-394.50, 6.45, -19.80),
			"target": Vector3(-376.50, 5.55, -9.20),
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-378.00, 4.42, -12.35),
			"lada_yaw": 90.0,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/outer_02_azs84_nara27_pumps_closeup.png",
			"pos": Vector3(-384.60, 5.85, -14.80),
			"target": Vector3(-377.40, 5.35, -8.50),
			"fov": 50.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-378.00, 4.42, -12.35),
			"lada_yaw": 90.0,
			"lada_lights": 1,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/outer_03_azs84_cisterns_and_kiosk.png",
			"pos": Vector3(-355.00, 7.20, -8.80),
			"target": Vector3(-371.00, 5.65, 0.80),
			"fov": 58.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/outer_04_omts4_warehouse_exterior.png",
			"pos": Vector3(-698.50, 7.60, -128.00),
			"target": Vector3(-684.50, 6.20, -152.00),
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-691.00, 4.42, -158.20),
			"lada_yaw": 180.0,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/outer_05_omts4_warehouse_interior_bay.png",
			"pos": Vector3(-687.20, 6.45, -150.20),
			"target": Vector3(-683.20, 5.35, -161.20),
			"fov": 66.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-691.00, 4.42, -158.20),
			"lada_yaw": 180.0,
			"lada_lights": 1,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/outer_06_aerial_outer_taiga_junction.png",
			"pos": Vector3(-470.00, 38.00, 52.00),
			"target": Vector3(-378.00, 6.00, -48.00),
			"fov": 76.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-378.00, 4.42, -12.35),
			"lada_yaw": 90.0,
			"lada_lights": 2,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/outer_07_omts4_workbench_and_racks.png",
			"pos": Vector3(-684.80, 6.25, -153.20),
			"target": Vector3(-681.50, 5.55, -154.60),
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-691.00, 4.42, -158.20),
			"lada_yaw": 180.0,
			"lada_lights": 1,
			"delay_sec": 0.40,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_valley_tunnel_shots() -> void:
	_qa_shots = [
		{
			"file": "res://.qa_shots/valley_01_blocked_tunnel_hero_lada.png",
			"pos": Vector3(-1607.00, 7.20, -102.00),
			"target": Vector3(-1632.00, 6.90, -113.00),
			"fov": 66.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-1617.00, 4.42, -109.20),
			"lada_yaw": 96.0,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/valley_02_parody_sign_closeup.png",
			"pos": Vector3(-1621.30, 6.85, -114.30),
			"target": Vector3(-1627.50, 6.80, -115.90),
			"fov": 52.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/valley_03_mountain_ring_taiga_vista.png",
			"pos": Vector3(-1260.00, 34.00, -120.00),
			"target": Vector3(-1620.00, 42.00, -240.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/valley_04_south_poi_loop_clearing.png",
			"pos": Vector3(-857.50, 8.60, 234.00),
			"target": Vector3(-832.00, 6.40, 252.00),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-838.00, 4.42, 244.00),
			"lada_yaw": 135.0,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/valley_05_north_poi_loop_clearing.png",
			"pos": Vector3(-1023.00, 9.20, -352.00),
			"target": Vector3(-1046.00, 12.00, -395.00),
			"fov": 70.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-1042.00, 4.42, -365.00),
			"lada_yaw": 45.0,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/valley_06_massive_valley_aerial.png",
			"pos": Vector3(-245.00, 88.00, 185.00),
			"target": Vector3(-980.00, 14.00, -110.00),
			"fov": 76.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-1617.00, 4.42, -109.20),
			"lada_yaw": 96.0,
			"lada_lights": 2,
			"delay_sec": 0.40,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_easter_egg_shots() -> void:
	_qa_shots = [
		{
			"file": "res://.qa_shots/easter_01_hero_duo_attention.png",
			"pos": Vector3(-1185.58, 5.72, 337.18),
			"target": Vector3(-1185.05, 5.56, 339.92),
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/easter_02_soldier_portrait_closeup.png",
			"pos": Vector3(-1184.82, 6.20, 338.68),
			"target": Vector3(-1185.10, 6.22, 339.94),
			"fov": 50.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/easter_03_toller_closeup.png",
			"pos": Vector3(-1186.18, 5.02, 338.92),
			"target": Vector3(-1185.62, 4.84, 339.88),
			"fov": 42.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/easter_04_back_braid_and_tail_profile.png",
			"pos": Vector3(-1186.28, 5.64, 341.78),
			"target": Vector3(-1185.22, 5.38, 339.96),
			"fov": 52.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/easter_05_deep_taiga_discovery_wide.png",
			"pos": Vector3(-1182.80, 6.65, 333.80),
			"target": Vector3(-1185.12, 5.45, 339.92),
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.40,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_taiga_phase3_shots() -> void:
	if exterior_compound != null:
		var fr: ForestApproachRoad3D = exterior_compound.get_forest_road()
		if fr != null:
			var fstats: Dictionary = fr.get_flora_stats()
			print("[QA-TAIGA-P3] forest_road_stats=%s flora_colliders=%d total_proxies=%d trimesh=0" % [
				str(fstats),
				fr.get_flora_collider_count(),
				exterior_compound.get_collision_proxy_count(),
			])
	_qa_shots = [
		{
			"file": "res://.qa_shots/taiga_phase3/forest_01_deep_start.png",
			"pos": Vector3(-814.00, 6.20, -60.30),
			"target": Vector3(-735.00, 6.80, -38.00),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/taiga_phase3/forest_02_winding_bend_mist.png",
			"pos": Vector3(-630.00, 6.50, -15.50),
			"target": Vector3(-545.00, 6.20, -40.50),
			"fov": 70.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase3/forest_03_forestry_post_flicker.png",
			"pos": Vector3(-522.00, 6.20, -47.00),
			"target": Vector3(-495.00, 5.80, -64.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase3/forest_04_thinning_treeline_reveal.png",
			"pos": Vector3(-415.00, 6.80, -83.50),
			"target": Vector3(-85.00, 28.00, -56.00),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase3/forest_05_clearing_kpp1_vista.png",
			"pos": Vector3(-282.00, 6.80, -46.50),
			"target": Vector3(-115.00, 18.00, -40.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase3/forest_06_aerial_winding_path.png",
			"pos": Vector3(-640.00, 82.00, 125.00),
			"target": Vector3(-395.00, 8.00, -55.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.50,
		},
		{
			"file": "res://.qa_shots/taiga_phase3/lada_p2_05_forest_road_highbeams.png",
			"pos": Vector3(-325.00, 5.57, -62.00),
			"target": Vector3(-415.00, 5.45, -84.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"use_lada_cockpit_cam": true,
			"lada_pos": Vector3(-325.00, 4.42, -62.00),
			"lada_yaw": 74.0,
			"lada_speed_mps": 12.8,
			"lada_steer": 0.34,
			"lada_rpm": 2950.0,
			"lada_gear": 2,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": false,
			"lada_wipers_on": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase3/valley_03_mountain_ring_taiga_vista.png",
			"pos": Vector3(-1260.00, 34.00, -120.00),
			"target": Vector3(-1620.00, 42.00, -240.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.50,
		},
		{
			"file": "res://.qa_shots/taiga_phase3/valley_06_massive_valley_aerial.png",
			"pos": Vector3(-245.00, 88.00, 185.00),
			"target": Vector3(-980.00, 14.00, -110.00),
			"fov": 76.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-1617.00, 4.42, -109.20),
			"lada_yaw": 96.0,
			"lada_lights": 2,
			"delay_sec": 0.50,
		},
		{
			"file": "res://.qa_shots/taiga_phase3/easter_05_deep_taiga_discovery_wide.png",
			"pos": Vector3(-1182.80, 6.65, 333.80),
			"target": Vector3(-1185.12, 5.45, 339.92),
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_taiga_phase4_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if exterior_compound != null:
		var fr: ForestApproachRoad3D = exterior_compound.get_forest_road()
		var aud: ExteriorAudioRig3D = exterior_compound.get_audio_rig()
		if fr != null:
			var fstats: Dictionary = fr.get_flora_stats()
			print("[QA-TAIGA-P4] forest_road_stats=%s flora_colliders=%d total_proxies=%d audio_emitters=%d trimesh=0" % [
				str(fstats),
				fr.get_flora_collider_count(),
				exterior_compound.get_collision_proxy_count(),
				aud.get_active_emitter_count() if aud != null else 0,
			])
	_qa_shots = [
		{
			"file": "res://.qa_shots/taiga_phase4/forest_01_deep_start.png",
			"pos": Vector3(-814.00, 6.20, -60.30),
			"target": Vector3(-735.00, 6.80, -38.00),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/forest_03_forestry_post_flicker.png",
			"pos": Vector3(-522.00, 6.20, -47.00),
			"target": Vector3(-495.00, 5.80, -64.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/forest_04_thinning_treeline_reveal.png",
			"pos": Vector3(-415.00, 6.80, -83.50),
			"target": Vector3(-85.00, 28.00, -56.00),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/forest_05_clearing_kpp1_vista.png",
			"pos": Vector3(-282.00, 6.80, -46.50),
			"target": Vector3(-115.00, 18.00, -40.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/forest_06_aerial_winding_path.png",
			"pos": Vector3(-640.00, 82.00, 125.00),
			"target": Vector3(-395.00, 18.00, -55.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.50,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/lada_p2_05_forest_road_highbeams.png",
			"pos": Vector3(-325.00, 5.57, -62.00),
			"target": Vector3(-415.00, 5.45, -84.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"use_lada_cockpit_cam": true,
			"lada_pos": Vector3(-325.00, 4.42, -62.00),
			"lada_yaw": 74.0,
			"lada_speed_mps": 12.8,
			"lada_steer": 0.34,
			"lada_rpm": 2950.0,
			"lada_gear": 2,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": false,
			"lada_wipers_on": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/lada_p4_07_headlight_shadows_and_props.png",
			"pos": Vector3(-626.50, 6.75, -10.80),
			"target": Vector3(-568.00, 5.40, -33.00),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-617.00, 4.42, -15.20),
			"lada_yaw": -112.0,
			"lada_speed_mps": 11.4,
			"lada_steer": -0.22,
			"lada_rpm": 2750.0,
			"lada_gear": 2,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": false,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/valley_03_mountain_ring_taiga_vista.png",
			"pos": Vector3(-1260.00, 34.00, -120.00),
			"target": Vector3(-1620.00, 52.00, -240.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.50,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/valley_06_massive_valley_aerial.png",
			"pos": Vector3(-245.00, 88.00, 185.00),
			"target": Vector3(-980.00, 22.00, -110.00),
			"fov": 76.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-1617.00, 4.42, -109.20),
			"lada_yaw": 96.0,
			"lada_lights": 2,
			"delay_sec": 0.50,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/outer_06_aerial_outer_taiga_junction.png",
			"pos": Vector3(-470.00, 38.00, 52.00),
			"target": Vector3(-378.00, 6.00, -48.00),
			"fov": 76.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-378.00, 4.42, -12.35),
			"lada_yaw": 90.0,
			"lada_lights": 2,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/valley_01_blocked_tunnel_hero_lada.png",
			"pos": Vector3(-1607.00, 7.20, -102.00),
			"target": Vector3(-1632.00, 7.20, -113.00),
			"fov": 66.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-1617.00, 4.42, -109.20),
			"lada_yaw": 96.0,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/valley_04_south_poi_loop_clearing.png",
			"pos": Vector3(-857.50, 8.60, 234.00),
			"target": Vector3(-832.00, 6.40, 252.00),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-838.00, 4.42, 244.00),
			"lada_yaw": 135.0,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/forest_05_redline_crimson_skyglow.png",
			"pos": Vector3(-282.00, 6.80, -46.50),
			"target": Vector3(-115.00, 18.00, -40.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"qa_redline": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_phase4/easter_05_deep_taiga_discovery_wide.png",
			"pos": Vector3(-1182.80, 6.65, 333.80),
			"target": Vector3(-1185.12, 5.45, 339.92),
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _run_qa_taiga_phase3_collision_test() -> void:
	var failures: Array[String] = []
	if exterior_compound == null:
		print("[QA-TAIGA-P3-COLLISION] FAILED missing exterior_compound")
		get_tree().quit(1)
		return
	var fr: ForestApproachRoad3D = exterior_compound.get_forest_road()
	var lada: Lada2106Vehicle3D = exterior_compound.get_lada_vehicle()
	if fr == null or lada == null:
		print("[QA-TAIGA-P3-COLLISION] FAILED missing forest_road or lada")
		get_tree().quit(1)
		return

	var fstats: Dictionary = fr.get_flora_stats()
	var fc: int = fr.get_flora_collider_count()
	print("[QA-TAIGA-P3-COLLISION] stats=%s flora_colliders=%d" % [str(fstats), fc])
	if int(fstats.get("instances", 0)) < 8000:
		failures.append("too_few_instances=%d" % int(fstats.get("instances", 0)))
	if fc < 100:
		failures.append("too_few_flora_colliders=%d" % fc)

	# Verify zero ConcavePolygonShape3D (trimesh=0) inside ForestApproachRoad3D
	var trimesh_count: int = 0
	var stack_n: Array[Node] = [fr]
	var near_trunk_pos: Vector3 = Vector3.ZERO
	var found_trunk: bool = false
	var static_body: StaticBody3D = fr.get_node_or_null("ForestApproachProxies") as StaticBody3D
	while not stack_n.is_empty():
		var cur: Node = stack_n.pop_back() as Node
		for ch: Node in cur.get_children():
			stack_n.append(ch)
		if cur is CollisionShape3D:
			var cs: CollisionShape3D = cur as CollisionShape3D
			if cs.shape is ConcavePolygonShape3D:
				trimesh_count += 1
			elif cs.shape is CylinderShape3D and not found_trunk:
				var gp: Vector3 = cs.global_position
				var dr: float = fr.get_distance_to_road(Vector2(gp.x, gp.z))
				if gp.x < -500.0 and gp.x > -760.0 and dr >= 6.2 and dr <= 11.5:
					near_trunk_pos = gp
					found_trunk = true
	print("[QA-TAIGA-P3-COLLISION] trimesh=%d found_near_road_trunk=%s trunk_pos=%s" % [trimesh_count, str(found_trunk), str(near_trunk_pos)])
	if trimesh_count > 0:
		failures.append("trimesh_detected=%d" % trimesh_count)
	if not found_trunk or static_body == null:
		failures.append("no_near_road_trunk_collider_found")

	# Live Jolt physics stop test: cast ray into trunk + drive Lada straight toward the trunk collider!
	if found_trunk:
		for _f0: int in range(6):
			await get_tree().physics_frame
		var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var road_pts: Array[Vector3] = [
			Vector3(near_trunk_pos.x, ForestApproachRoad3D.GRADE_Y + 0.8, near_trunk_pos.z - 8.5),
			Vector3(near_trunk_pos.x, ForestApproachRoad3D.GRADE_Y + 0.8, near_trunk_pos.z + 8.5),
			Vector3(near_trunk_pos.x - 8.5, ForestApproachRoad3D.GRADE_Y + 0.8, near_trunk_pos.z),
			Vector3(near_trunk_pos.x + 8.5, ForestApproachRoad3D.GRADE_Y + 0.8, near_trunk_pos.z),
		]
		var best_from: Vector3 = road_pts[0]
		var best_dr: float = 999.0
		for rp: Vector3 in road_pts:
			var drp: float = fr.get_distance_to_road(Vector2(rp.x, rp.z))
			if drp < best_dr:
				best_dr = drp
				best_from = rp
		var ray_target: Vector3 = Vector3(near_trunk_pos.x, ForestApproachRoad3D.GRADE_Y + 0.8, near_trunk_pos.z)
		var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(best_from, ray_target, 1)
		var hit: Dictionary = space.intersect_ray(q)
		var ray_hit_ok: bool = not hit.is_empty() and (hit.get("collider") == static_body)
		print("[QA-TAIGA-P3-COLLISION] ray_hit_trunk=%s hit_pos=%s" % [str(ray_hit_ok), str(hit.get("position", Vector3.ZERO))])
		if not ray_hit_ok:
			failures.append("ray_missed_trunk_collider")

		# Place Lada on clear approach facing trunk 6.5m away and accelerate into it -> must stop before passing trunk!
		var to_trunk: Vector3 = ray_target - best_from
		to_trunk.y = 0.0
		var dir_t: Vector3 = to_trunk.normalized()
		var start_pos: Vector3 = Vector3(near_trunk_pos.x, ForestApproachRoad3D.GRADE_Y + 0.08, near_trunk_pos.z) - dir_t * 6.5
		var yaw_t: float = atan2(-dir_t.x, -dir_t.z)
		lada.global_position = start_pos
		lada.global_rotation = Vector3(0.0, yaw_t, 0.0)
		lada.linear_velocity = Vector3.ZERO
		lada.angular_velocity = Vector3.ZERO
		lada.enter_vehicle(operator_player)
		for _f1: int in range(15):
			await get_tree().physics_frame
		lada.qa_set_inputs(1.0, 0.0, 0.0, false)
		var max_progress: float = -999.0
		for _f2: int in range(160):
			await get_tree().physics_frame
			var cur_p: Vector3 = lada.global_position
			var proj: float = Vector2(cur_p.x - start_pos.x, cur_p.z - start_pos.z).dot(Vector2(dir_t.x, dir_t.z))
			max_progress = maxf(max_progress, proj)
		lada.qa_clear_inputs()
		lada.exit_vehicle()
		var stopped_by_trunk: bool = max_progress > 1.2 and max_progress < 5.6
		print("[QA-TAIGA-P3-COLLISION] lada_drive_into_trunk max_progress_m=%.2f (expected 1.2..5.6) stopped=%s" % [max_progress, str(stopped_by_trunk)])
		if not stopped_by_trunk:
			failures.append("lada_clipped_through_trunk_or_stalled progress=%.2f" % max_progress)

	var passed: bool = failures.is_empty()
	print("[QA-TAIGA-P3-COLLISION] %s details=%s" % ["ALL PASSED" if passed else "FAILED", str(failures)])
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func get_catwalk_sconce_energy() -> float:
	return _catwalk_sconce_energy_cur


func set_catwalk_sconce_energy(val: float) -> void:
	_catwalk_sconce_energy_cur = clampf(val, 0.0, 80.0)
	for entry: Dictionary in _catwalk_sconce_entries:
		entry["base"] = _catwalk_sconce_energy_cur
		var lt: Light3D = entry.get("light") as Light3D
		if is_instance_valid(lt):
			lt.light_energy = _catwalk_sconce_energy_cur


func get_catwalk_fl_energy() -> float:
	return _catwalk_fl_energy_cur


func set_catwalk_fl_energy(val: float) -> void:
	_catwalk_fl_energy_cur = clampf(val, 0.0, 40.0)
	for fl_rig: Dictionary in _catwalk_fl_rigs:
		fl_rig["base"] = _catwalk_fl_energy_cur
		var lt: SpotLight3D = fl_rig.get("spot") as SpotLight3D
		if is_instance_valid(lt):
			lt.light_energy = _catwalk_fl_energy_cur


func get_catwalk_sconce_specular() -> float:
	return _catwalk_sconce_spec_cur


func set_catwalk_sconce_specular(val: float) -> void:
	_catwalk_sconce_spec_cur = clampf(val, 0.0, 1.5)
	for entry: Dictionary in _catwalk_sconce_entries:
		var lt: Light3D = entry.get("light") as Light3D
		if is_instance_valid(lt):
			lt.light_specular = _catwalk_sconce_spec_cur
