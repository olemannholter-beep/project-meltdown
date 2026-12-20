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
@onready var hall_probe: ReflectionProbe = get_node_or_null("HallReflectionProbe") as ReflectionProbe
@onready var wet_aisle_probe: ReflectionProbe = get_node_or_null("WetAisleReflectionProbe") as ReflectionProbe

var _facility_lights: Array[Dictionary] = []
var _corridor_flicker_rig: Dictionary = {}
var _beacon_lights: Array[OmniLight3D] = []
var _stanchion_rotors: Array[Node3D] = []
var _beacon_sweep_spots: Array[Dictionary] = []
var _klaxon_rotors: Array[Dictionary] = []
var _catwalk_fl_rigs: Array[Dictionary] = []
var _catwalk_sconce_entries: Array[Dictionary] = []
var _catwalk_sconce_energy_cur: float = 60.0
var _catwalk_fl_energy_cur: float = 30.0
var _catwalk_sconce_spec_cur: float = 1.20
var _flickering_highbay_spot: SpotLight3D = null
var _flickering_highbay_halo: OmniLight3D = null
var _flickering_lamp_bulb: MeshInstance3D = null
var _highbay_globe_mat: StandardMaterial3D = null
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
var _qa_turbine_test: bool = false
var _qa_batch1_shots: bool = false
var _qa_batch3_shots: bool = false
var _qa_batch4_shots: bool = false
var _qa_batch5_shots: bool = false
var _qa_batch6_shots: bool = false
var _qa_server_room_shots: bool = false
var _qa_server_room_test: bool = false
var _qa_control_room_shots: bool = false
var _qa_control_room_test: bool = false
var _qa_reactor_hall_shots: bool = false
var _qa_reactor_hall_test: bool = false
var _qa_rail_train_test: bool = false
var _qa_rail_train_shots: bool = false
var _qa_dispatch_console_shots: bool = false
var _qa_forklift_test: bool = false
var _qa_forklift_shots: bool = false
var _qa_restock_station_test: bool = false
var _qa_phase4_shots: bool = false
var _qa_phase5_shots: bool = false
var _qa_phase6_shots: bool = false
var _qa_full_logistics_refuel: bool = false
var _qa_lobby_shots: bool = false
var _qa_admin_tower_shots: bool = false
var _qa_lobby_test: bool = false
var _qa_stairwell_test: bool = false
var _qa_exterior_m2_shots: bool = false
var _qa_exterior_m3_shots: bool = false
var _qa_forest_road_shots: bool = false
var _qa_lada_test: bool = false
var _qa_kpp_lada_test: bool = false
var _qa_bus_stag_signs_test: bool = false
var _qa_taiga_watchers_corvids_test: bool = false
var _qa_lada_acoustics_test: bool = false
var _qa_lada_shots: bool = false
var _qa_vehicle_fuel_test: bool = false
var _qa_inventory_test: bool = false
var _qa_inventory_shots: bool = false
var _qa_outer_district_shots: bool = false
var _qa_valley_tunnel_shots: bool = false
var _qa_easter_egg_shots: bool = false
var _qa_taiga_cabin_shots: bool = false
var _qa_road_signs_shots: bool = false
var _qa_taiga_stags_shots: bool = false
var _qa_taiga_phase3_shots: bool = false
var _qa_taiga_phase3_collision_test: bool = false
var _qa_taiga_phase4_shots: bool = false
var _qa_taiga_wind_shots: bool = false
var _qa_taiga_immersion_shots: bool = false
var _qa_taiga_polish_shots: bool = false
var _qa_signs_hue_verify: bool = false
var _qa_wind_loops: bool = false
var _qa_immersion_loops: bool = false
var _qa_loop_clips: Array[Dictionary] = []
var _qa_loop_clip_idx: int = 0
var _qa_loop_frame_idx: int = 0
var _qa_loop_warmup: int = 0
var _qa_culling_test: bool = false
var _qa_idle_egg_test: bool = false
var _outdoor_idle_egg: OutdoorIdleEasterEgg = null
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
var _last_sodium_scale: float = -1.0
var _last_alert_redline: int = -1
var _last_elev_floor_for_power: int = -1
var _last_lobby_sky_active: bool = false


func _ready() -> void:
	var allow_dev_tools: bool = OS.is_debug_build() or OS.has_feature("dev_menu")
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	var sys_args: PackedStringArray = OS.get_cmdline_args()
	if allow_dev_tools:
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
		_qa_turbine_test = user_args.has("--qa-turbine-test") or sys_args.has("--qa-turbine-test")
		_qa_batch1_shots = user_args.has("--qa-batch1-shots") or sys_args.has("--qa-batch1-shots")
		_qa_batch3_shots = user_args.has("--qa-batch3-shots") or sys_args.has("--qa-batch3-shots")
		_qa_batch4_shots = user_args.has("--qa-batch4-shots") or sys_args.has("--qa-batch4-shots")
		_qa_batch5_shots = user_args.has("--qa-batch5-shots") or sys_args.has("--qa-batch5-shots")
		_qa_batch6_shots = user_args.has("--qa-batch6-shots") or sys_args.has("--qa-batch6-shots")
		_qa_server_room_shots = user_args.has("--qa-server-room-shots") or sys_args.has("--qa-server-room-shots")
		_qa_server_room_test = user_args.has("--qa-server-room-test") or sys_args.has("--qa-server-room-test")
		_qa_control_room_shots = user_args.has("--qa-control-room-shots") or sys_args.has("--qa-control-room-shots")
		_qa_control_room_test = user_args.has("--qa-control-room-test") or sys_args.has("--qa-control-room-test")
		_qa_reactor_hall_shots = user_args.has("--qa-reactor-hall-shots") or sys_args.has("--qa-reactor-hall-shots")
		_qa_reactor_hall_test = user_args.has("--qa-reactor-hall-test") or sys_args.has("--qa-reactor-hall-test")
		_qa_rail_train_test = user_args.has("--qa-rail-train-test") or sys_args.has("--qa-rail-train-test")
		_qa_rail_train_shots = user_args.has("--qa-rail-train-shots") or sys_args.has("--qa-rail-train-shots")
		_qa_dispatch_console_shots = user_args.has("--qa-dispatch-console-shots") or sys_args.has("--qa-dispatch-console-shots")
		_qa_forklift_test = user_args.has("--qa-forklift-test") or sys_args.has("--qa-forklift-test")
		_qa_forklift_shots = user_args.has("--qa-forklift-shots") or sys_args.has("--qa-forklift-shots")
		_qa_restock_station_test = user_args.has("--qa-restock-station-test") or sys_args.has("--qa-restock-station-test")
		_qa_phase4_shots = user_args.has("--qa-phase4-shots") or sys_args.has("--qa-phase4-shots")
		_qa_phase5_shots = user_args.has("--qa-phase5-shots") or sys_args.has("--qa-phase5-shots")
		_qa_phase6_shots = user_args.has("--qa-phase6-shots") or sys_args.has("--qa-phase6-shots")
		_qa_full_logistics_refuel = user_args.has("--qa-full-logistics-refuel") or sys_args.has("--qa-full-logistics-refuel")
		_qa_lobby_shots = user_args.has("--qa-lobby-shots") or sys_args.has("--qa-lobby-shots")
		_qa_admin_tower_shots = user_args.has("--qa-admin-tower-shots") or sys_args.has("--qa-admin-tower-shots")
		_qa_lobby_test = user_args.has("--qa-lobby-test") or sys_args.has("--qa-lobby-test")
		_qa_stairwell_test = user_args.has("--qa-stairwell-test") or sys_args.has("--qa-stairwell-test")
		_qa_exterior_m2_shots = user_args.has("--qa-exterior-m2-shots") or sys_args.has("--qa-exterior-m2-shots")
		_qa_exterior_m3_shots = user_args.has("--qa-exterior-m3-shots") or sys_args.has("--qa-exterior-m3-shots")
		_qa_forest_road_shots = user_args.has("--qa-forest-road-shots") or sys_args.has("--qa-forest-road-shots")
		_qa_lada_test = user_args.has("--qa-lada-test") or sys_args.has("--qa-lada-test")
		_qa_kpp_lada_test = user_args.has("--qa-kpp-lada") or sys_args.has("--qa-kpp-lada")
		_qa_bus_stag_signs_test = user_args.has("--qa-bus-stag-signs") or sys_args.has("--qa-bus-stag-signs")
		_qa_taiga_watchers_corvids_test = user_args.has("--qa-taiga-watchers-corvids") or sys_args.has("--qa-taiga-watchers-corvids")
		_qa_lada_acoustics_test = user_args.has("--qa-lada-acoustics") or sys_args.has("--qa-lada-acoustics")
		_qa_lada_shots = user_args.has("--qa-lada-shots") or sys_args.has("--qa-lada-shots")
		_qa_vehicle_fuel_test = user_args.has("--qa-vehicle-fuel-test") or sys_args.has("--qa-vehicle-fuel-test")
		_qa_inventory_test = user_args.has("--qa-inventory-test") or sys_args.has("--qa-inventory-test")
		_qa_inventory_shots = user_args.has("--qa-inventory-shots") or sys_args.has("--qa-inventory-shots")
		_qa_outer_district_shots = user_args.has("--qa-outer-district-shots") or sys_args.has("--qa-outer-district-shots")
		_qa_valley_tunnel_shots = user_args.has("--qa-valley-tunnel-shots") or sys_args.has("--qa-valley-tunnel-shots")
		_qa_easter_egg_shots = user_args.has("--qa-easter-egg-shots") or sys_args.has("--qa-easter-egg-shots")
		_qa_taiga_cabin_shots = user_args.has("--qa-taiga-cabin-shots") or sys_args.has("--qa-taiga-cabin-shots")
		_qa_road_signs_shots = user_args.has("--qa-road-signs-shots") or sys_args.has("--qa-road-signs-shots")
		_qa_taiga_stags_shots = user_args.has("--qa-taiga-stags-shots") or sys_args.has("--qa-taiga-stags-shots")
		_qa_taiga_phase3_shots = user_args.has("--qa-taiga-phase3-shots") or sys_args.has("--qa-taiga-phase3-shots")
		_qa_taiga_phase3_collision_test = user_args.has("--qa-taiga-phase3-collision") or sys_args.has("--qa-taiga-phase3-collision")
		_qa_taiga_phase4_shots = user_args.has("--qa-taiga-phase4-shots") or sys_args.has("--qa-taiga-phase4-shots")
		_qa_taiga_wind_shots = user_args.has("--qa-taiga-wind-shots") or sys_args.has("--qa-taiga-wind-shots")
		_qa_taiga_immersion_shots = user_args.has("--qa-taiga-immersion") or sys_args.has("--qa-taiga-immersion")
		_qa_taiga_polish_shots = user_args.has("--qa-taiga-polish") or sys_args.has("--qa-taiga-polish")
		_qa_signs_hue_verify = user_args.has("--qa-signs-hue-verify") or sys_args.has("--qa-signs-hue-verify")
		_qa_wind_loops = user_args.has("--qa-wind-loops") or sys_args.has("--qa-wind-loops")
		_qa_immersion_loops = user_args.has("--qa-immersion-loops") or sys_args.has("--qa-immersion-loops")
		_qa_culling_test = user_args.has("--qa-culling-test") or sys_args.has("--qa-culling-test")
		_qa_idle_egg_test = user_args.has("--qa-idle-egg") or sys_args.has("--qa-idle-egg")
		if _qa_elevator_shots or _qa_workshop_shots or _qa_fuse_shots or _qa_readme_shots or _qa_turbine_lookdev or _qa_batch1_shots or _qa_batch3_shots or _qa_batch4_shots or _qa_batch5_shots or _qa_batch6_shots or _qa_server_room_shots or _qa_control_room_shots or _qa_reactor_hall_shots or _qa_rail_train_shots or _qa_dispatch_console_shots or _qa_forklift_shots or _qa_phase4_shots or _qa_phase5_shots or _qa_phase6_shots or _qa_lobby_shots or _qa_admin_tower_shots or _qa_exterior_m2_shots or _qa_exterior_m3_shots or _qa_forest_road_shots or _qa_lada_shots or _qa_inventory_shots or _qa_outer_district_shots or _qa_valley_tunnel_shots or _qa_easter_egg_shots or _qa_taiga_cabin_shots or _qa_road_signs_shots or _qa_taiga_stags_shots or _qa_taiga_phase3_shots or _qa_taiga_phase4_shots or _qa_taiga_wind_shots or _qa_taiga_immersion_shots or _qa_taiga_polish_shots or _qa_signs_hue_verify:
			_qa_mode = true
		var has_refuel_seq: bool = user_args.has("--qa-refuel-sequence") or sys_args.has("--qa-refuel-sequence")
		var any_standalone_qa_test: bool = _qa_elevator_test or _qa_stairwell_test or _qa_lobby_test or _qa_server_room_test or _qa_control_room_test or _qa_reactor_hall_test or _qa_rail_train_test or _qa_forklift_test or _qa_restock_station_test or _qa_full_logistics_refuel or _qa_turbine_test or _qa_lada_test or _qa_kpp_lada_test or _qa_bus_stag_signs_test or _qa_taiga_watchers_corvids_test or _qa_lada_acoustics_test or _qa_vehicle_fuel_test or _qa_inventory_test or _qa_taiga_phase3_collision_test or _qa_culling_test or _qa_idle_egg_test or _qa_wind_loops or _qa_immersion_loops or has_refuel_seq
		if any_standalone_qa_test:
			_qa_mode = false
		if _qa_mode or any_standalone_qa_test or _trailer_mode:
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

	if allow_dev_tools:
		_fuse_debug_menu = FuseDebugMenu.new()
		_fuse_debug_menu.name = "FuseDebugMenu"
		add_child(_fuse_debug_menu)
		_fuse_debug_menu.setup(operator_player, hv_switchgear, spare_parts_workshop, _fuse_carry_ctrl, self)

	_spawn_starter_world_items()

	if exterior_compound != null:
		if operator_player != null:
			operator_player.set_exterior_compound(exterior_compound)
		var lada: Lada2106Vehicle3D = exterior_compound.get_lada_vehicle()
		if lada != null:
			lada.setup_world_refs(operator_player, exterior_compound, _inventory_ctrl)
	if reactor_hall != null:
		var fl: SovietForklift3D = reactor_hall.get_forklift()
		if fl != null:
			fl.setup_world_refs(operator_player, _inventory_ctrl)

	var lada_egg_ref: Lada2106Vehicle3D = exterior_compound.get_lada_vehicle() if exterior_compound != null else null
	_outdoor_idle_egg = OutdoorIdleEasterEgg.new()
	_outdoor_idle_egg.name = "OutdoorIdleEasterEgg"
	add_child(_outdoor_idle_egg)
	_outdoor_idle_egg.setup(operator_player, Callable(self, "is_position_exterior"), lada_egg_ref)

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
	elif _qa_reactor_hall_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_reactor_hall_test")
	elif _qa_rail_train_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_rail_train_test")
	elif _qa_forklift_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_forklift_test")
	elif _qa_restock_station_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_restock_station_test")
	elif _qa_full_logistics_refuel:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_full_logistics_refuel")
	elif _qa_turbine_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_turbine_test")
	elif _qa_lada_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_lada_test")
	elif _qa_kpp_lada_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_kpp_lada_test")
	elif _qa_bus_stag_signs_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_bus_stag_signs_test")
	elif _qa_taiga_watchers_corvids_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_taiga_watchers_corvids_test")
	elif _qa_lada_acoustics_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_lada_acoustics_test")
	elif _qa_vehicle_fuel_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_vehicle_fuel_test")
	elif _qa_inventory_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_inventory_test")
	elif _qa_taiga_phase3_collision_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_taiga_phase3_collision_test")
	elif _qa_culling_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_culling_test")
	elif _qa_idle_egg_test:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		call_deferred("_run_qa_idle_egg_test")
	elif _trailer_mode:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
			operator_player.visible = false
			operator_player.global_position = Vector3(0.0, -50.0, 0.0)
		if entry_camera != null:
			_entry_cam_attrs = SovietFilmPostPack.create_camera_attributes(false, 0.0)
			entry_camera.attributes = _entry_cam_attrs
			entry_camera.far = 2400.0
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
		elif _qa_reactor_hall_shots:
			_configure_qa_reactor_hall_shots()
		elif _qa_rail_train_shots:
			_configure_qa_rail_train_shots()
		elif _qa_phase4_shots:
			_configure_qa_phase4_shots()
		elif _qa_phase5_shots:
			_configure_qa_phase5_shots()
		elif _qa_phase6_shots:
			_configure_qa_phase6_shots()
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
		elif _qa_dispatch_console_shots:
			_configure_qa_dispatch_console_shots()
		elif _qa_admin_tower_shots:
			_configure_qa_admin_tower_shots()
		elif _qa_forklift_shots:
			_configure_qa_forklift_shots()
		elif _qa_easter_egg_shots:
			_configure_qa_easter_egg_shots()
		elif _qa_taiga_cabin_shots:
			_configure_qa_taiga_cabin_shots()
		elif _qa_road_signs_shots:
			_configure_qa_road_signs_shots()
		elif _qa_taiga_stags_shots:
			_configure_qa_taiga_stags_shots()
		elif _qa_taiga_phase3_shots:
			_configure_qa_taiga_phase3_shots()
		elif _qa_taiga_phase4_shots:
			_configure_qa_taiga_phase4_shots()
		elif _qa_taiga_wind_shots:
			_configure_qa_taiga_wind_shots()
		elif _qa_taiga_immersion_shots:
			_configure_qa_taiga_immersion_shots()
		elif _qa_taiga_polish_shots:
			_configure_qa_taiga_polish_shots()
		elif _qa_signs_hue_verify:
			_configure_qa_signs_hue_verify()
		else:
			_configure_qa_camera_shots()
	elif _qa_wind_loops or _qa_immersion_loops:
		if operator_player != null:
			operator_player.set_controls_enabled(false)
		if entry_camera != null:
			_entry_cam_attrs = SovietFilmPostPack.create_camera_attributes(false, 0.0)
			entry_camera.attributes = _entry_cam_attrs
			entry_camera.current = true
		if _qa_immersion_loops:
			_configure_qa_immersion_loops()
		else:
			_configure_qa_wind_loops()
	else:
		if operator_player != null:
			operator_player.set_controls_enabled(true)
			operator_player.orient_toward(TurbineHallPlayerController.SPAWN_LOOK_TARGET)
			operator_player.activate_as_current_camera()
		elif entry_camera != null:
			entry_camera.current = true
			entry_camera.look_at(Vector3(0.8, 2.45, 3.0), Vector3.UP)

	var init_vp: Viewport = get_viewport()
	var init_cam: Camera3D = init_vp.get_camera_3d() if init_vp != null else null
	if init_cam != null and _is_camera_exterior(init_cam.global_position):
		_exterior_env_blend = 1.0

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

	if (_qa_wind_loops or _qa_immersion_loops) and not _qa_done:
		_step_qa_wind_loops()
		return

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
		if _qa_shot_skip_frames > 10 and delta < 0.25:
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
	_outdoor_idle_egg = null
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
	TurbineHallLightingRig.update_dynamic_facility_lighting(self, delta)


func _compute_failing_ballast_factor(t: float) -> float:
	return TurbineHallLightingRig.compute_failing_ballast_factor(t)


func _register_facility_light(light_node: Light3D, base_energy: float) -> void:
	if light_node == null:
		return
	_facility_lights.append({"light": light_node, "base": base_energy})


func _build_hall_lighting_rig() -> void:
	TurbineHallLightingRig.build_hall_lighting_rig(self)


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
	elif bool(shot.get("use_forklift_cockpit_cam", false)) and reactor_hall != null:
		var fl_cam_v: SovietForklift3D = reactor_hall.get_forklift()
		if fl_cam_v != null and fl_cam_v.get_cockpit_camera() != null:
			fl_cam_v.get_cockpit_camera().current = true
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
	if reactor_hall != null and shot.has("rail_doors_open"):
		if bool(shot["rail_doors_open"]):
			reactor_hall.open_rail_blast_doors(true)
		else:
			reactor_hall.close_rail_blast_doors(true)
	if reactor_hall != null:
		var r_train: ReactorRailTrain3D = reactor_hall.get_rail_train()
		if r_train != null:
			if shot.has("rail_train_lead_z"):
				r_train.qa_set_lead_z_immediate(float(shot["rail_train_lead_z"]))
			elif shot.has("rail_train_docked"):
				r_train.qa_set_docked_immediate(bool(shot["rail_train_docked"]))
			else:
				r_train.qa_set_docked_immediate(false)
			var cut_idx: int = int(shot.get("crate_cutaway_idx", -1))
			var t_crates: Array[FuelPalletBox3D] = r_train.get_crates()
			for ci: int in range(t_crates.size()):
				if is_instance_valid(t_crates[ci]):
					t_crates[ci].qa_set_open_cutaway_pose(ci == cut_idx)
		var fl_shot: SovietForklift3D = reactor_hall.get_forklift()
		if fl_shot != null:
			if shot.has("forklift_pos"):
				fl_shot.global_position = shot["forklift_pos"] as Vector3
				fl_shot.rotation_degrees = Vector3(0.0, float(shot.get("forklift_rot_y", -90.0)), 0.0)
				fl_shot.linear_velocity = Vector3.ZERO
				fl_shot.angular_velocity = Vector3.ZERO
			else:
				fl_shot.reset_to_charging_bay()
			fl_shot.qa_set_visual_pose(
				float(shot.get("forklift_lift_m", 0.0)),
				float(shot.get("forklift_tilt_deg", 0.0)),
				float(shot.get("forklift_steer", 0.0)),
				bool(shot.get("forklift_lights", true)),
				bool(shot.get("forklift_beacon", true))
			)
			if shot.has("forklift_cam_mode") or shot.has("forklift_peek") or shot.has("forklift_pitch_deg") or shot.has("forklift_yaw_deg"):
				fl_shot.qa_set_camera_view(
					int(shot.get("forklift_cam_mode", 0)),
					bool(shot.get("forklift_peek", false)),
					float(shot.get("forklift_peek_side", -1.0)),
					float(shot.get("forklift_yaw_deg", 0.0)),
					float(shot.get("forklift_pitch_deg", -19.5))
				)
		if r_train != null and shot.has("forklift_crate_pos"):
			var c_list: Array[FuelPalletBox3D] = r_train.get_crates()
			if not c_list.is_empty() and is_instance_valid(c_list[0]):
				r_train.qa_unlock_crate_immediate(0)
				c_list[0].freeze = true
				if fl_shot != null and is_instance_valid(fl_shot.get_fork_carriage_body()):
					var cb_xf: Transform3D = fl_shot.get_fork_carriage_body().global_transform
					c_list[0].global_transform = cb_xf * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.0, SovietForklift3D.CARRIAGE_MESH_OFFSET_Y - 0.117, -0.74))
				else:
					c_list[0].global_position = shot["forklift_crate_pos"] as Vector3
	if reactor_hall != null and shot.has("phase4_mode"):
		_apply_phase4_qa_shot_state(str(shot["phase4_mode"]))
	if reactor_hall != null and shot.has("phase5_mode"):
		_apply_phase5_qa_shot_state(str(shot["phase5_mode"]))
	if reactor_hall != null and shot.has("phase6_mode"):
		_apply_phase6_qa_shot_state(str(shot["phase6_mode"]))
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
	if exterior_compound != null:
		if shot.has("wind_gust_override"):
			exterior_compound.qa_set_wind_gust_override(float(shot["wind_gust_override"]))
		else:
			exterior_compound.qa_set_wind_gust_override(-1.0)
		if shot.has("qa_immersion_preview_pos"):
			var imm_rig_q: TaigaImmersionRig3D = exterior_compound.get_taiga_immersion_rig()
			var froad_q: ForestApproachRoad3D = exterior_compound.get_forest_road()
			if is_instance_valid(imm_rig_q):
				var cat_q: TaigaFloraV1Catalog = froad_q.get_flora_catalog() if is_instance_valid(froad_q) else null
				imm_rig_q.qa_trigger_immersion_preview(shot["qa_immersion_preview_pos"] as Vector3, Vector2(-0.93, 0.37).normalized(), cat_q)
		if bool(shot.get("qa_crow_flush", false)):
			var imm_rig_c: TaigaImmersionRig3D = exterior_compound.get_taiga_immersion_rig()
			if is_instance_valid(imm_rig_c):
				imm_rig_c.trigger_crow_flush_near(shot["pos"] as Vector3, exterior_compound)
	if operator_player != null:
		if bool(shot.get("qa_cold_breath", false)):
			var fp_pos: Vector3 = shot["pos"] as Vector3
			var fp_tgt: Vector3 = shot["target"] as Vector3
			operator_player.global_position = fp_pos - Vector3(0.0, 1.65, 0.0)
			var f_dir: Vector3 = (fp_tgt - fp_pos)
			f_dir.y = 0.0
			if f_dir.length_squared() > 0.001:
				operator_player.rotation = Vector3(0.0, atan2(-f_dir.x, -f_dir.z), 0.0)
			operator_player.qa_trigger_cold_breath_puff()
		else:
			operator_player.qa_clear_cold_breath_override()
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


func _is_b1_hall_volume(cam_pos: Vector3) -> bool:
	var in_turbine_b1: bool = cam_pos.z >= -30.85 and cam_pos.z <= 65.0 and cam_pos.x >= -13.5 and cam_pos.x <= 13.5 and cam_pos.y >= -2.5 and cam_pos.y <= 15.2
	var in_reactor_b1: bool = cam_pos.z <= -54.00 and cam_pos.z >= -206.0 and cam_pos.x >= -26.0 and cam_pos.x <= 22.5 and cam_pos.y >= -4.5 and cam_pos.y <= 29.0
	var in_reactor_east_wing_b1: bool = cam_pos.z <= -99.50 and cam_pos.z >= -145.50 and cam_pos.x >= 20.0 and cam_pos.x <= 116.5 and cam_pos.y >= -4.5 and cam_pos.y <= 29.0
	return in_turbine_b1 or in_reactor_b1 or in_reactor_east_wing_b1


func is_position_exterior(pos: Vector3) -> bool:
	return _is_camera_exterior(pos)


func _is_camera_exterior(cam_pos: Vector3) -> bool:
	if _is_b1_hall_volume(cam_pos):
		return false
	if cam_pos.y >= 13.6 and cam_pos.y <= 24.0 and cam_pos.x >= -32.2 and cam_pos.x <= 13.5 and cam_pos.z >= -53.6 and cam_pos.z <= -26.4:
		return false
	if cam_pos.y < 13.6 or (elevator != null and elevator.get_loaded_upper_floor() == 2):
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
	if _qa_done:
		return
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
	elif _is_b1_hall_volume(cam_pos):
		cam_floor = 0
	else:
		var in_stairwell_band: bool = cam_pos.x >= 2.20 and cam_pos.x <= 9.60 and cam_pos.z >= -39.0 and cam_pos.z <= -33.8
		if elevator != null and elevator.get_loaded_upper_floor() == 2 and cam_y >= 8.6 and cam_y <= 16.8 and cam_pos.x < 2.25 and cam_pos.z >= -52.6 and cam_pos.z <= -30.6:
			cam_floor = 2
		elif in_stairwell_band:
			# 0.80m stairwell hysteresis band centered on East mid-landing turnarounds prevents floor load/unload thrash
			var prev_f: int = _last_cam_floor
			if cam_y >= 14.25 or (prev_f == 3 and cam_y >= 13.45):
				cam_floor = 3
			elif cam_y >= 9.25 or (prev_f == 2 and cam_y >= 8.45):
				cam_floor = 2
			elif cam_y >= 4.25 or (prev_f == 1 and cam_y >= 3.45):
				cam_floor = 1
			else:
				cam_floor = 0
		elif cam_y >= 13.6:
			cam_floor = 3
		elif cam_y >= 8.6:
			cam_floor = 2
		elif cam_y >= 3.6:
			cam_floor = 1

	if elevator != null and not elevator.is_player_inside_cab():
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
		var in_lobby_foyer_or_vestibule: bool = (cam_floor == 1) and (cam_pos.x < 2.20)
		if not show_ext and in_lobby_foyer_or_vestibule:
			# Keep exterior visible across Floor 1 Lobby (Foyer + Vestibule) so turning the
			# camera NEVER snaps the glass entrance vista, sky, or far plane in/out!
			show_ext = true
		if exterior_compound.visible != show_ext:
			exterior_compound.visible = show_ext
		if show_ext:
			exterior_compound.set_indoor_vista_mode(not in_exterior and in_lobby_foyer_or_vestibule)
		exterior_compound.set_indoor_building_proxies_enabled(in_exterior or in_lobby_foyer_or_vestibule)

	# Cull interior Lobby/Elevator/Stairwell meshes only when genuinely far outdoors past the entrance plaza
	var show_indoor_core: bool = (not in_exterior) or (cam_pos.x > -96.0 and absf(cam_pos.z + 40.0) < 88.0)
	if is_instance_valid(elevator) and elevator.visible != show_indoor_core:
		elevator.visible = show_indoor_core
	var show_stairwell: bool = show_indoor_core
	if is_instance_valid(stairwell) and stairwell.visible != show_stairwell:
		stairwell.visible = show_stairwell

	_update_exterior_atmosphere(get_process_delta_time(), active_cam, in_exterior, lobby_doors_open, cam_floor, show_ext, cam_fwd_ext)

	var elev_going_b1: bool = elevator != null and elevator.get_state_name() == "MOVING" and elevator.get_target_floor() == 0
	var cam_fwd: Vector3 = -active_cam.global_transform.basis.z
	_apply_b1_zone_visibility(cam_floor, cam_pos, cam_fwd, elev_going_b1)
	if world_env != null and world_env.environment != null and not in_exterior and _exterior_env_blend <= 0.01:
		var tunnel_open_fog: bool = reactor_hall != null and reactor_hall.visible and reactor_hall.get_rail_blast_door_open_frac() > 0.02
		var want_fog_len: float = 42.0 if tunnel_open_fog else 22.0
		if absf(world_env.environment.volumetric_fog_length - want_fog_len) > 0.1:
			world_env.environment.volumetric_fog_length = want_fog_len


func _update_exterior_atmosphere(delta: float, active_cam: Camera3D, in_exterior: bool, lobby_doors_open: bool, cam_floor: int, show_ext: bool = false, _cam_fwd_ext: Vector3 = Vector3.LEFT) -> void:
	var target_blend: float = 0.0
	if in_exterior:
		target_blend = 1.0
	elif cam_floor == 1 and lobby_doors_open and show_ext and active_cam.global_position.x < -10.0:
		# Pure position-based atmosphere ramp near open Lobby West doors (zero yaw-dependent SSR/SSAO/fog popping!)
		target_blend = lerpf(0.25, 0.65, clampf((-10.0 - active_cam.global_position.x) / 4.72, 0.0, 1.0))

	if _qa_mode or _trailer_mode:
		_exterior_env_blend = target_blend
	else:
		_exterior_env_blend = move_toward(_exterior_env_blend, target_blend, maxf(delta, 0.008) * 3.0)

	var b: float = _exterior_env_blend
	var lobby_sky_active: bool = (not in_exterior) and cam_floor == 1 and show_ext
	var sky_state_changed: bool = lobby_sky_active != _last_lobby_sky_active
	if absf(b - _last_applied_env_blend) > 0.0005 or sky_state_changed:
		_last_applied_env_blend = b
		_last_lobby_sky_active = lobby_sky_active
		if world_env != null and world_env.environment != null:
			var env: Environment = world_env.environment
			if b > 0.02 or lobby_sky_active:
				env.background_mode = Environment.BG_SKY
				if env.sky != _exterior_sky:
					env.sky = _exterior_sky
			else:
				env.background_mode = Environment.BG_COLOR
				env.sky = null
			env.ambient_light_color = Color(0.28, 0.34, 0.42, 1.0).lerp(Color("#587ea6"), b)
			env.ambient_light_energy = lerpf(0.045, 0.30, b)
			env.ambient_light_sky_contribution = lerpf(0.0, 0.36, b)
			# Enforce native 4K 60+ FPS Forward+ budget everywhere: never stack SSIL atop SSAO + SSR + VolumetricFog!
			env.ssil_enabled = false
			env.ssr_enabled = b < 0.55
			env.ssao_enabled = b < 0.45
			env.volumetric_fog_length = lerpf(22.0, 210.0, b)
			env.volumetric_fog_density = lerpf(0.0044, 0.0062, b)
			env.volumetric_fog_anisotropy = lerpf(0.48, 0.56, b)
			env.volumetric_fog_albedo = Color(0.22, 0.27, 0.32, 1.0).lerp(Color(0.32, 0.41, 0.54, 1.0), b)
			env.volumetric_fog_emission = Color(0.0, 0.0, 0.0, 1.0).lerp(Color(0.025, 0.038, 0.055, 1.0), b)
			env.volumetric_fog_emission_energy = lerpf(0.0, 0.18, b)
			env.fog_enabled = b > 0.03
			if env.fog_enabled:
				env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
				env.fog_light_color = Color(0.14, 0.22, 0.34, 1.0)
				env.fog_density = lerpf(0.0, 0.00128, b)
				env.fog_height = 32.0
				env.fog_height_density = lerpf(0.0, 0.036, b)
				env.fog_sky_affect = 0.42
				env.fog_aerial_perspective = 0.06
		if _film_fx != null:
			_film_fx.halation_strength = lerpf(0.38, 0.12, b)

		if exterior_moon_sun != null:
			exterior_moon_sun.visible = b > 0.02
			exterior_moon_sun.light_color = Color("#94bce3")
			exterior_moon_sun.light_energy = lerpf(0.0, 1.42, b)
			exterior_moon_sun.shadow_enabled = b > 0.02
			exterior_moon_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			exterior_moon_sun.directional_shadow_blend_splits = true
			exterior_moon_sun.light_angular_distance = 0.0
			exterior_moon_sun.shadow_opacity = 0.48
			exterior_moon_sun.shadow_blur = 3.4

	if world_env != null and world_env.environment != null:
		var env_rt: Environment = world_env.environment
		if env_rt.ssil_enabled:
			env_rt.ssil_enabled = false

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
		var want_far: float = 3400.0 if (b > 0.02 or lobby_sky_active) else 260.0
		if absf(active_cam.far - want_far) > 1.0:
			active_cam.far = want_far
	if is_instance_valid(exterior_compound) and active_cam != null and (exterior_compound.visible or b > 0.001):
		var cam_fwd_ext: Vector3 = (-active_cam.global_transform.basis.z).normalized()
		exterior_compound.update_exterior_runtime(
			active_cam.global_position, b, GameState.facility_mw, GameState.is_redline(), delta,
			cam_fwd_ext, operator_player
		)


func _apply_b1_zone_visibility(cam_floor: int, cam_pos: Vector3, _cam_fwd: Vector3, elev_going_b1: bool) -> void:
	var want_ws: bool = false
	var want_ap: bool = false
	var want_th: bool = false
	var want_nh: bool = false
	var want_rh: bool = false

	var door_ws_open: bool = approach_hallway == null or approach_hallway.get_south_door_open_frac() > 0.005
	var door_ap_open: bool = hall_shell == null or hall_shell.get_bulkhead_open_frac() > 0.005
	var door_n0_open: bool = north_hallway == null or north_hallway.get_airlock_door_open_frac(0) > 0.005
	var door_n1_open: bool = north_hallway == null or north_hallway.get_airlock_door_open_frac(1) > 0.005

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
			# Never gate open adjacent bulkhead doorways on camera yaw or narrow X bands (prevents doorway pop-in!)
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

		# Generous 2-hop corridor sightlines (no fragile narrow yaw cutoffs at 110 deg horizontal FOV!)
		if in_rh and door_n1_open and door_n0_open:
			if absf(cam_pos.x) <= (3.6 + maxf(-53.62 - cam_pos.z, 0.0) * 0.30):
				want_th = true
		if in_th and door_n0_open and door_n1_open:
			if absf(cam_pos.x) <= (3.6 + maxf(cam_pos.z + 30.40, 0.0) * 0.30):
				want_rh = true
		if in_th and door_ap_open and door_ws_open:
			if absf(cam_pos.x) <= (3.6 + maxf(26.0 - cam_pos.z, 0.0) * 0.30):
				want_ws = true
		if in_ws and door_ws_open and door_ap_open:
			if absf(cam_pos.x) <= (3.6 + maxf(cam_pos.z - 50.25, 0.0) * 0.30):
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

	# Keep B1 North Connecting Hallway visible while on Floor 1 stairwell flights if B1 stairwell door is open
	if not _trailer_zone_override_active and cam_floor == 1 and cam_pos.x >= 2.20 and cam_pos.x <= 9.60 and cam_pos.z >= -39.0 and cam_pos.z <= -33.8 and cam_pos.y < 9.25:
		if is_instance_valid(stairwell) and stairwell.get_door_open_frac(0) > 0.005:
			want_nh = true
			if door_n0_open:
				want_th = true
			if door_n1_open:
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

	var want_occ: bool = (cam_floor == 0) or elev_going_b1 or want_nh
	if want_occ != _occluders_visible_state:
		_occluders_visible_state = want_occ
		if is_instance_valid(_facility_occluders_root):
			_facility_occluders_root.visible = want_occ


func _build_facility_occluders() -> void:
	_facility_occluders_root = Node3D.new()
	_facility_occluders_root.name = "FacilityOccluders"
	add_child(_facility_occluders_root)

	# Note: TurbineHallShell builds its own exact split North/South wall occluders, and ReactorHall3D +
	# ReactorHallEastWing3D build their own exact split perimeter occluders (leaving BOTH East L-Wing
	# openings Z=-59.5..-69.5 & Z=-75.5..-97.5 and the North Rail Portal completely unobstructed!).
	# Here we only place complementary hall/corridor occluders that are NOT duplicated by child scenes.

	# 1. Turbine Hall Lower East & West Walls (Y = 0..8.2, leaving clerestory windows above Y = 8.4 unobstructed)
	_add_box_occluder("Occ_TH_Wall_W", Vector3(0.24, 8.2, 55.6), Vector3(-12.12, 4.1, -2.0))
	_add_box_occluder("Occ_TH_Wall_E", Vector3(0.24, 8.2, 55.6), Vector3(12.12, 4.1, -2.0))

	# 2. Turbine Hall Massive Interior Core Masses (conservatively inset >=0.25m inside solid masonry/steel)
	_add_box_occluder("Occ_K500_Plinth", Vector3(7.05, 1.05, 38.2), Vector3(0.0, 0.55, -4.5))
	_add_box_occluder("Occ_K500_CoreCasing", Vector3(2.40, 1.70, 14.5), Vector3(0.0, 2.30, -0.5))

	# 3. Approach Hallway already builds its own exact VestWallOcc_W/E (X=+/-2.96, VEST_HALF_W=2.70)
	#    and CorridorWallOcc_W/E (X=+/-2.36); never add narrow X=+/-2.38 slabs that slice the wider vestibule!

	# 4. North Connecting Hallway Side Walls (East wall split around BOTH B1 Stairwell Door Z=-37.10..-35.66 AND Elevator Portal Z=-40.62..-39.38!)
	_add_box_occluder("Occ_NH_Wall_W", Vector3(0.24, 3.6, 22.4), Vector3(-2.38, 1.90, -42.0))
	_add_box_occluder("Occ_NH_Wall_E_SouthA", Vector3(0.24, 3.6, 4.60), Vector3(2.38, 1.90, -33.24))
	_add_box_occluder("Occ_NH_Wall_E_SouthB", Vector3(0.24, 3.6, 1.88), Vector3(2.38, 1.90, -38.18))
	_add_box_occluder("Occ_NH_Wall_E_StairLintel", Vector3(0.24, 1.18, 1.64), Vector3(2.38, 3.10, -36.38))
	_add_box_occluder("Occ_NH_Wall_E_North", Vector3(0.24, 3.6, 12.2), Vector3(2.38, 1.90, -47.0))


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


func _run_qa_culling_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/turbine_hall/qa_culling_popin_test.gd") as GDScript
	var raw_res: Variant = await qa_script.call("run_all", self, entry_camera, get_tree()) if qa_script != null else {"passed": false, "failures": ["missing_qa_culling_popin_test"]}
	var res: Dictionary = raw_res as Dictionary if raw_res is Dictionary else {"passed": false, "failures": ["invalid_qa_culling_test_result"]}
	var passed: bool = bool(res.get("passed", false))
	var failures: Array = res.get("failures", []) as Array
	if passed:
		print("[QA-CULLING-TEST] ALL PASSED")
	else:
		print("[QA-CULLING-TEST] FAILED count=", failures.size(), " details=", failures)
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


func _run_qa_reactor_hall_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/reactor_hall/qa_reactor_hall_test.gd") as GDScript
	var raw_res: Variant = await qa_script.call("run_all", reactor_hall, self, operator_player, entry_camera, get_tree()) if qa_script != null else {"passed": false, "failures": ["missing_qa_reactor_hall_test"]}
	var res: Dictionary = raw_res as Dictionary if raw_res is Dictionary else {"passed": false, "failures": ["invalid_qa_reactor_hall_test_result"]}
	var passed: bool = bool(res.get("passed", false))
	var failures: Array = res.get("failures", []) as Array
	if passed:
		print("[QA-REACTOR-HALL-TEST] ALL PASSED")
	else:
		print("[QA-REACTOR-HALL-TEST] FAILED count=", failures.size(), " details=", failures)
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func _run_qa_rail_train_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/reactor/qa_rail_train_test.gd") as GDScript
	var raw_res: Variant = await qa_script.call("run_all", reactor_hall, self, get_tree()) if qa_script != null else {"passed": false, "failures": ["missing_qa_rail_train_test"]}
	var res: Dictionary = raw_res as Dictionary if raw_res is Dictionary else {"passed": false, "failures": ["invalid_qa_rail_train_test_result"]}
	var passed: bool = bool(res.get("passed", false))
	var failures: Array = res.get("failures", []) as Array
	if passed:
		print("[QA-RAIL-TRAIN-TEST] ALL PASSED")
	else:
		print("[QA-RAIL-TRAIN-TEST] FAILED count=", failures.size(), " details=", failures)
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func _run_qa_forklift_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/vehicles/qa_forklift_test.gd") as GDScript
	var passed: bool = false
	if qa_script != null:
		passed = bool(await qa_script.call("run_test", self))
	else:
		printerr("[QA-FORKLIFT] FAILED: Missing res://modules/vehicles/qa_forklift_test.gd")
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func _run_qa_restock_station_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/reactor/qa_restock_station_test.gd") as GDScript
	var passed: bool = false
	if qa_script != null:
		passed = bool(await qa_script.call("run_test", self))
	else:
		printerr("[QA-RESTOCK-STATION] FAILED: Missing res://modules/reactor/qa_restock_station_test.gd")
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func _run_qa_full_logistics_refuel() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/reactor/qa_full_logistics_refuel.gd") as GDScript
	var passed: bool = false
	if qa_script != null:
		passed = bool(await qa_script.call("run_test", self))
	else:
		printerr("[QA-FULL-LOGISTICS-REFUEL] FAILED: Missing res://modules/reactor/qa_full_logistics_refuel.gd")
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func _run_qa_kpp_lada_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/exterior/qa_kpp_lada_verify.gd") as GDScript
	var passed: bool = false
	if qa_script != null:
		passed = bool(await qa_script.call("run_test", self))
	else:
		printerr("[QA-KPP-LADA] FAILED: Missing res://modules/exterior/qa_kpp_lada_verify.gd")
	get_tree().quit(0 if passed else 1)


func _run_qa_bus_stag_signs_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/exterior/qa_bus_stag_signs_verify.gd") as GDScript
	var passed: bool = false
	if qa_script != null:
		passed = bool(await qa_script.call("run_test", self))
	else:
		printerr("[QA-BUS-STAG-SIGNS] FAILED: Missing res://modules/exterior/qa_bus_stag_signs_verify.gd")
	get_tree().quit(0 if passed else 1)


func _run_qa_taiga_watchers_corvids_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/exterior/qa_taiga_watchers_corvids_verify.gd") as GDScript
	var passed: bool = false
	if qa_script != null:
		passed = bool(await qa_script.call("run_test", self))
	else:
		printerr("[QA-TAIGA-WC] FAILED: Missing res://modules/exterior/qa_taiga_watchers_corvids_verify.gd")
	get_tree().quit(0 if passed else 1)


func _run_qa_lada_acoustics_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/vehicles/qa_lada_acoustics_test.gd") as GDScript
	var passed: bool = false
	if qa_script != null:
		passed = bool(await qa_script.call("run_test", self))
	else:
		printerr("[QA-LADA-ACOUSTICS] FAILED: Missing res://modules/vehicles/qa_lada_acoustics_test.gd")
	get_tree().quit(0 if passed else 1)


func _run_qa_vehicle_fuel_test() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var qa_script: GDScript = load("res://modules/vehicles/qa_vehicle_fuel_test.gd") as GDScript
	var passed: bool = false
	if qa_script != null:
		passed = bool(await qa_script.call("run_test", self))
	else:
		printerr("[QA-VEHICLE-FUEL] FAILED: Missing res://modules/vehicles/qa_vehicle_fuel_test.gd")
	await get_tree().process_frame
	get_tree().quit(0 if passed else 1)


func qa_capture_shot(res_out_path: String) -> void:
	_capture_shot(res_out_path)


func _run_qa_lada_test() -> void:
	await TurbineHallQATests.run_qa_lada_test(self)


func _spawn_starter_world_items() -> void:
	if _inventory_ctrl == null:
		return
	# Tools & Level-2 Clearance Card atop SovietWorkbench (Y=0.92, X=-0.10, Z=56.78)
	_inventory_ctrl.spawn_world_item("soviet_wrench_32mm", 1, Vector3(-0.56, 0.96, 56.46), Vector3(0.0, 32.0, 0.0))
	_inventory_ctrl.spawn_world_item("soviet_dosimeter_dp5", 1, Vector3(0.42, 0.98, 56.60), Vector3(0.0, -14.0, 0.0))
	_inventory_ctrl.spawn_world_item("komrad_clearance_card", 1, Vector3(0.10, 0.96, 56.55), Vector3(0.0, 12.0, 0.0))
	# Starter 12.0 / 20.0 L AI-76 Fuel Jerrycan is pre-loaded in Lada2106Vehicle3D trunk slot 0
	# Empty 0.0 / 20.0 L spare Jerrycan atop AZS №84's central fuel island
	if exterior_compound != null:
		var gs: SovietGasStation3D = exterior_compound.get_gas_station()
		if gs != null:
			var jpos: Array[Vector3] = gs.get_jerrycan_spawn_positions()
			if not jpos.is_empty():
				_inventory_ctrl.spawn_world_item("soviet_jerrycan_20l", 1, jpos[0] + Vector3(0.0, 0.24, 0.0), Vector3(0.0, 12.0, 0.0), {"fuel_liters": 0.0})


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
	await TurbineHallQATests.run_qa_inventory_test(self)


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
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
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
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_03_wet_aisle_reflections.png",
			"pos": Vector3(5.35, 1.48, 17.50),
			"target": Vector3(4.10, 1.65, -8.50),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_04_upper_catwalk_truss_overview.png",
			"pos": Vector3(-9.10, 6.20, 15.20),
			"target": Vector3(3.60, 4.60, -5.50),
			"fov": 68.0,
			"bh_open": 0.915,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_05_ptn1_pipe_gallery.png",
			"pos": Vector3(4.55, 2.35, 13.40),
			"target": Vector3(8.10, 1.55, 8.20),
			"fov": 58.0,
			"bh_open": 0.915,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_06_switchgear_exit_bay.png",
			"pos": Vector3(8.15, 1.85, 19.35),
			"target": Vector3(11.96, 1.65, 16.55),
			"fov": 58.0,
			"bh_open": 0.915,
			"hv_open": 0.65,
			"hv_sparks": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_07_west_pump_skid_and_tarp.png",
			"pos": Vector3(-5.05, 2.15, 16.20),
			"target": Vector3(-8.75, 1.05, 9.80),
			"fov": 64.0,
			"bh_open": 0.915,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_08_west_foreman_desk_and_catwalk.png",
			"pos": Vector3(-5.40, 2.05, 14.50),
			"target": Vector3(-9.40, 1.05, 18.40),
			"fov": 62.0,
			"bh_open": 0.915,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_09_redline_klaxons.png",
			"pos": Vector3(0.42, 1.72, 24.95),
			"target": Vector3(0.45, 5.20, 4.00),
			"fov": 72.0,
			"bh_open": 0.915,
			"qa_redline": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/turbine_lookdev_10_facility_blackout.png",
			"pos": Vector3(0.42, 1.72, 24.95),
			"target": Vector3(0.95, 2.85, 2.50),
			"fov": 70.0,
			"bh_open": 0.915,
			"facility_mw": 0.0,
			"delay_sec": 0.45,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _run_qa_turbine_test() -> void:
	await TurbineHallQATests.run_qa_turbine_test(self)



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
	TurbineHallQATests.run_qa_fuse_assertions(self)


func _qa_raycast_collider(from_world: Vector3, to_world: Vector3) -> Object:
	return TurbineHallQATests.qa_raycast_collider(self, from_world, to_world)


func _run_qa_fuse_raycast_assertions() -> void:
	await TurbineHallQATests.run_qa_fuse_raycast_assertions(self)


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


func _configure_qa_reactor_hall_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var z_off: float = RBMKRefuelState.HALL_Z_SHIFT
	_qa_shots = [
		{
			"file": "res://.qa_shots/reactor_hall_01_cathedral_entry.png",
			"pos": Vector3(0.0, 2.60, -39.50 + z_off),
			"target": Vector3(0.0, 5.20, -62.00 + z_off),
			"fov": 74.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"elev_floor": 0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/reactor_hall_02_elena_and_rzm.png",
			"pos": Vector3(6.20, 4.80, -40.80 + z_off),
			"target": Vector3(-1.20, 2.80, -56.00 + z_off),
			"fov": 70.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"elev_floor": 0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/reactor_hall_03_booth_exterior_and_crane.png",
			"pos": Vector3(13.50, 3.60, -46.00 + z_off),
			"target": Vector3(-10.50, 7.60, -56.00 + z_off),
			"fov": 74.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/reactor_hall_04_booth_interior_and_lounge.png",
			"pos": Vector3(-8.20, 6.20, -53.50 + z_off),
			"target": Vector3(-13.00, 5.50, -57.00 + z_off),
			"fov": 72.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/reactor_hall_05_pool_and_east_decon.png",
			"pos": Vector3(4.20, 4.20, -44.00 + z_off),
			"target": Vector3(13.50, 1.40, -55.00 + z_off),
			"fov": 70.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/reactor_hall_06_north_tvs_stock_bays.png",
			"pos": Vector3(-4.00, 4.20, -74.00 + z_off),
			"target": Vector3(10.50, 2.80, -94.00 + z_off),
			"fov": 72.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/reactor_hall_07_north_rail_cargo_portal.png",
			"pos": Vector3(2.80, 3.60, -104.00 + z_off),
			"target": Vector3(-8.00, 3.20, -124.50 + z_off),
			"fov": 72.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": false,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/reactor_hall_08_cathedral_roof_truss_crane.png",
			"pos": Vector3(15.50, 14.50, -42.00 + z_off),
			"target": Vector3(-6.00, 12.00, -86.00 + z_off),
			"fov": 76.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/reactor_hall_09_north_rail_tunnel_open.png",
			"pos": Vector3(-9.50, 3.40, -108.00 + z_off),
			"target": Vector3(-11.50, 3.40, -162.00 + z_off),
			"fov": 72.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"elev_floor": 0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/reactor_hall_10_west_forklift_charging_bay.png",
			"pos": Vector3(-12.20, 2.60, -83.50 + z_off),
			"target": Vector3(-19.50, 1.50, -90.50 + z_off),
			"fov": 72.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": false,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/reactor_hall_11_dispatch_console_closeup.png",
			"pos": Vector3(-2.15, 1.78, -117.24 + z_off),
			"target": Vector3(-3.80, 1.24, -118.00 + z_off),
			"fov": 54.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": false,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/reactor_hall_12_cargo_train_docked.png",
			"pos": Vector3(-2.30, 2.65, -83.20 + z_off),
			"target": Vector3(-9.50, 1.75, -101.50 + z_off),
			"fov": 66.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_docked": true,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/reactor_hall_13_fuel_crate_cutaway_closeup.png",
			"pos": Vector3(-7.05, 2.48, -97.55 + z_off),
			"target": Vector3(-9.50, 1.26, -99.80 + z_off),
			"fov": 54.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_docked": true,
			"crate_cutaway_idx": 0,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/reactor_hall_14_tgm4_tunnel_arrival.png",
			"pos": Vector3(-5.90, 2.25, -109.50 + z_off),
			"target": Vector3(-9.50, 1.85, -124.50 + z_off),
			"fov": 62.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_lead_z": -124.50,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/reactor_hall_15_forklift_parked_bay.png",
			"pos": Vector3(-11.80, 1.95, -84.00 + z_off),
			"target": Vector3(-15.70, 1.05, -88.00 + z_off),
			"fov": 62.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": false,
			"rail_train_docked": false,
			"forklift_lift_m": 0.08,
			"forklift_tilt_deg": -2.0,
			"forklift_steer": 0.0,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/reactor_hall_16_forklift_cockpit_pov.png",
			"pos": Vector3(-6.20, 1.80, -99.80 + z_off),
			"target": Vector3(-9.50, 1.05, -99.80 + z_off),
			"fov": 76.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_docked": true,
			"use_forklift_cockpit_cam": true,
			"forklift_pos": Vector3(-6.20, 0.0, -99.80 + z_off),
			"forklift_rot_y": 90.0,
			"forklift_lift_m": 0.89,
			"forklift_tilt_deg": -1.5,
			"forklift_steer": -0.25,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/reactor_hall_17_forklift_unloading_train.png",
			"pos": Vector3(-2.65, 2.35, -94.60 + z_off),
			"target": Vector3(-8.40, 1.28, -99.80 + z_off),
			"fov": 64.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_docked": true,
			"forklift_pos": Vector3(-6.45, 0.0, -99.80 + z_off),
			"forklift_rot_y": 90.0,
			"forklift_lift_m": 1.36,
			"forklift_tilt_deg": -6.0,
			"forklift_steer": 0.18,
			"forklift_lights": true,
			"forklift_beacon": true,
			"forklift_crate_pos": Vector3(-8.23, 1.40, -99.80 + z_off),
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/reactor_hall_18_fresh_station_overview.png",
			"pos": Vector3(3.35, 3.85, -59.60 + z_off),
			"target": Vector3(-2.75, 2.55, -66.60 + z_off),
			"fov": 68.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase4_mode": "overview",
			"elev_floor": 0,
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/reactor_hall_19_crowbar_crate_pry.png",
			"pos": Vector3(0.95, 1.62, -64.45 + z_off),
			"target": Vector3(-1.15, 0.52, -68.45 + z_off),
			"fov": 56.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase4_mode": "crowbar_pry",
			"elev_floor": 0,
			"delay_sec": 0.85,
		},
		{
			"file": "res://.qa_shots/reactor_hall_20_jib_hoist_upending_rod.png",
			"pos": Vector3(1.25, 2.75, -59.20 + z_off),
			"target": Vector3(-3.80, 2.65, -65.40 + z_off),
			"fov": 66.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase4_mode": "jib_upend",
			"elev_floor": 0,
			"delay_sec": 0.55,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_phase4_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var z_off: float = RBMKRefuelState.HALL_Z_SHIFT
	_qa_shots = [
		{
			"file": "res://.qa_shots/reactor_hall_18_fresh_station_overview.png",
			"pos": Vector3(3.35, 3.85, -59.60 + z_off),
			"target": Vector3(-2.75, 2.55, -66.60 + z_off),
			"fov": 68.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase4_mode": "overview",
			"elev_floor": 0,
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/reactor_hall_19_crowbar_crate_pry.png",
			"pos": Vector3(0.95, 1.62, -64.45 + z_off),
			"target": Vector3(-1.15, 0.52, -68.45 + z_off),
			"fov": 56.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase4_mode": "crowbar_pry",
			"elev_floor": 0,
			"delay_sec": 0.85,
		},
		{
			"file": "res://.qa_shots/reactor_hall_20_jib_hoist_upending_rod.png",
			"pos": Vector3(1.25, 2.75, -59.20 + z_off),
			"target": Vector3(-3.80, 2.65, -65.40 + z_off),
			"fov": 66.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase4_mode": "jib_upend",
			"elev_floor": 0,
			"delay_sec": 0.55,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_phase5_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var z_off: float = RBMKRefuelState.HALL_Z_SHIFT
	_qa_shots = [
		{
			"file": "res://.qa_shots/reactor_hall_21_rzm488_redesign_monumental.png",
			"pos": Vector3(10.50, 4.20, -40.20 + z_off),
			"target": Vector3(-0.80, 7.60, -56.50 + z_off),
			"fov": 74.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase5_mode": "monumental",
			"elev_floor": 0,
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/reactor_hall_22_rzm488_snout_and_drum_closeup.png",
			"pos": Vector3(-7.40, 8.90, -45.20 + z_off),
			"target": Vector3(0.75, 8.10, -52.50 + z_off),
			"fov": 66.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase5_mode": "snout_drum",
			"elev_floor": 0,
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/reactor_hall_23_booth_spaker_console_closeup.png",
			"pos": Vector3(-11.78, 6.26, -54.50 + z_off),
			"target": Vector3(-10.85, 5.46, -54.50 + z_off),
			"fov": 72.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase5_mode": "booth_spaker",
			"elev_floor": 0,
			"delay_sec": 0.55,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _apply_phase5_qa_shot_state(mode: String) -> void:
	if reactor_hall == null:
		return
	var loop: RBMKRefuelingLoop3D = reactor_hall.get("_refueling_loop") as RBMKRefuelingLoop3D
	if loop == null:
		return
	var gantry: RZMGantryKinematics3D = loop.get_gantry()
	var booth: RZMBoothConsole3D = loop.get_booth_console()
	var state: RBMKRefuelState = loop.get_state()
	match mode:
		"monumental":
			if gantry != null:
				gantry.set_world_pose_immediate(0.0, -56.50 + RBMKRefuelState.HALL_Z_SHIFT, 0.0, 0.0)
			if booth != null:
				booth.force_crt_refresh()
		"snout_drum":
			if state != null:
				state.set_fresh_rod_in_cask(true)
			if gantry != null:
				gantry.set_world_pose_immediate(1.20, -52.50 + RBMKRefuelState.HALL_Z_SHIFT, 0.68, 0.0)
				var drum: Node3D = gantry.get_cask_drum_assembly()
				if drum != null:
					drum.rotation_degrees.x = 45.0
			if booth != null:
				booth.force_crt_refresh()
		"booth_spaker":
			var floor_prep: ElenaFloorPrep3D = loop.get_floor_prep()
			if floor_prep != null:
				floor_prep.qa_hoist_plug_to_dolly()
			if state != null:
				state.set_fresh_rod_in_cask(true)
			if booth != null:
				booth.qa_clamp_and_equalize()
				booth.qa_clear_fault_banner()
				booth.force_crt_refresh()


func _configure_qa_phase6_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var z_off: float = RBMKRefuelState.HALL_Z_SHIFT
	_qa_shots = [
		{
			"file": "res://.qa_shots/reactor_hall_24_phase6_booth_multichannel_crt.png",
			"pos": Vector3(-11.78, 6.26, -54.50 + z_off),
			"target": Vector3(-10.85, 5.46, -54.50 + z_off),
			"fov": 72.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase6_mode": "booth_multichannel",
			"elev_floor": 0,
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/reactor_hall_25_phase6_ch22_41_open_and_rzm.png",
			"pos": Vector3(4.60, 2.05, -47.20 + z_off),
			"target": Vector3(1.50, 0.70, -51.10 + z_off),
			"fov": 60.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase6_mode": "ch22_41_open",
			"elev_floor": 0,
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/reactor_hall_26_phase6_pool_multirod_glow.png",
			"pos": Vector3(6.60, 2.55, -51.80 + z_off),
			"target": Vector3(9.85, -0.45, -54.90 + z_off),
			"fov": 58.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"phase6_mode": "pool_multirod",
			"elev_floor": 0,
			"delay_sec": 0.75,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _apply_phase6_qa_shot_state(mode: String) -> void:
	if reactor_hall == null:
		return
	var loop: RBMKRefuelingLoop3D = reactor_hall.get_refueling_loop() as RBMKRefuelingLoop3D
	if loop == null:
		return
	var floor_prep: ElenaFloorPrep3D = loop.get_floor_prep()
	var gantry: RZMGantryKinematics3D = loop.get_gantry()
	var booth: RZMBoothConsole3D = loop.get_booth_console()
	var state: RBMKRefuelState = loop.get_state()
	var rig: RBMKSpentFuelRig3D = loop.get_spent_fuel_rig()
	var station: FreshFuelStation3D = reactor_hall.get_fresh_fuel_station()
	if state == null:
		return

	match mode:
		"booth_multichannel":
			state.channel_status_map["24-41"] = "REFUELED"
			if station != null and station.has_available_rod():
				station.consume_fresh_rod()
			state.set_rod_submerged(true)
			if floor_prep != null:
				floor_prep.qa_complete_floor_closeup()
			if booth != null:
				booth.qa_select_channel("22-41")
				booth.qa_clear_fault_banner()
				booth.force_crt_refresh()
		"ch22_41_open":
			if booth != null:
				booth.qa_select_channel("22-41")
			if floor_prep != null:
				floor_prep.qa_hoist_plug_to_dolly()
			if gantry != null:
				gantry.set_world_pose_immediate(1.75, -52.10 + RBMKRefuelState.HALL_Z_SHIFT, 0.35, 0.0)
			if booth != null:
				booth.force_crt_refresh()
		"pool_multirod":
			if booth != null:
				booth.qa_select_channel("22-41")
			state.set_rod_in_cask(true)
			state.set_fresh_rod_inserted(true)
			state.set_rod_submerged(true)
			if rig != null:
				rig.qa_set_pool_boil_elapsed(6.0)
			if floor_prep != null:
				floor_prep.qa_complete_floor_closeup()
			if gantry != null:
				gantry.set_world_pose_immediate(0.0, RZMGantryKinematics3D.DEFAULT_ORIGIN_Z, 0.0, 0.0)
			if booth != null:
				booth.force_crt_refresh()


func _apply_phase4_qa_shot_state(mode: String) -> void:
	if reactor_hall == null:
		return
	var station: FreshFuelStation3D = reactor_hall.get_fresh_fuel_station()
	var r_train: ReactorRailTrain3D = reactor_hall.get_rail_train()
	if station == null or r_train == null:
		return
	var jib: FreshFuelJibHoist3D = station.get_jib_hoist()
	var crates: Array[FuelPalletBox3D] = r_train.get_crates()
	if crates.is_empty() or not is_instance_valid(crates[0]):
		return
	var crate: FuelPalletBox3D = crates[0]
	var cradle_w: Vector3 = station.get_cradle_world_center()

	match mode:
		"overview":
			r_train.qa_unlock_crate_immediate(0)
			crate.freeze = false
			crate.linear_velocity = Vector3.ZERO
			crate.angular_velocity = Vector3.ZERO
			crate.global_transform = Transform3D(Basis.IDENTITY, cradle_w + Vector3(0.0, 0.04, 0.0))
			if jib != null:
				jib.qa_set_pose_immediate(-8.0, 4.10, 1.55)
		"crowbar_pry":
			r_train.qa_unlock_crate_immediate(0)
			crate.freeze = false
			crate.linear_velocity = Vector3.ZERO
			crate.angular_velocity = Vector3.ZERO
			crate.global_transform = Transform3D(Basis.IDENTITY, cradle_w + Vector3(0.0, 0.04, 0.0))
			if crate.box_state == FuelPalletBox3D.BoxState.SEALED_FULL:
				station.qa_pry_crate_with_crowbar(crate)
			station.qa_equip_crowbar()
			if jib != null:
				jib.qa_set_pose_immediate(-12.0, 4.35, 2.25)
		"jib_upend":
			station.qa_rack_crowbar()
			r_train.qa_unlock_crate_immediate(0)
			crate.freeze = false
			crate.linear_velocity = Vector3.ZERO
			crate.angular_velocity = Vector3.ZERO
			crate.global_transform = Transform3D(Basis.IDENTITY, cradle_w + Vector3(0.0, 0.04, 0.0))
			if jib != null:
				var slot_idx: int = station.find_first_open_slot()
				if slot_idx < 0:
					slot_idx = 1
				var slot_w: Vector3 = station.get_slot_world_pos(slot_idx)
				var aim: Dictionary = jib.qa_aim_boom_and_trolley_over_world(slot_w)
				if not jib.has_held_rod():
					var rod_src: FuelPalletBox3D = crate
					if rod_src.box_state == FuelPalletBox3D.BoxState.SEALED_FULL:
						station.qa_pry_crate_with_crowbar(rod_src)
					if rod_src.has_fresh_fuel_rod():
						var pintle_w: Vector3 = rod_src.get_fresh_rod_grapple_world_pos()
						var aim_p: Dictionary = jib.qa_aim_boom_and_trolley_over_world(pintle_w)
						jib.qa_set_pose_immediate(float(aim_p["angle_deg"]), float(aim_p["radius_m"]), 4.66)
						jib.toggle_grapple_clamp()
				jib.qa_set_pose_immediate(float(aim["angle_deg"]), float(aim["radius_m"]), 0.78)
				if is_instance_valid(jib.get_held_rod_body()):
					var rod_rb: RigidBody3D = jib.get_held_rod_body()
					rod_rb.linear_velocity = Vector3.ZERO
					rod_rb.angular_velocity = Vector3.ZERO
					var jpos: Vector3 = jib.get_grapple_jaw_world_pos()
					rod_rb.global_transform = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.FORWARD, deg_to_rad(5.0)), jpos - Vector3(0.0, 1.75, 0.0))


func _configure_qa_rail_train_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var z_off: float = RBMKRefuelState.HALL_Z_SHIFT
	_qa_shots = [
		{
			"file": "res://.qa_shots/reactor_hall_12_cargo_train_docked.png",
			"pos": Vector3(-2.30, 2.65, -83.20 + z_off),
			"target": Vector3(-9.50, 1.75, -101.50 + z_off),
			"fov": 66.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_docked": true,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/reactor_hall_13_fuel_crate_cutaway_closeup.png",
			"pos": Vector3(-7.05, 2.48, -97.55 + z_off),
			"target": Vector3(-9.50, 1.26, -99.80 + z_off),
			"fov": 54.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_docked": true,
			"crate_cutaway_idx": 0,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/reactor_hall_14_tgm4_tunnel_arrival.png",
			"pos": Vector3(-5.90, 2.25, -109.50 + z_off),
			"target": Vector3(-9.50, 1.85, -124.50 + z_off),
			"fov": 62.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_lead_z": -124.50,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/reactor_hall_15_forklift_parked_bay.png",
			"pos": Vector3(-11.80, 1.95, -84.00 + z_off),
			"target": Vector3(-15.70, 1.05, -88.00 + z_off),
			"fov": 62.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": false,
			"rail_train_docked": false,
			"forklift_lift_m": 0.08,
			"forklift_tilt_deg": -2.0,
			"forklift_steer": 0.0,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/reactor_hall_16_forklift_cockpit_pov.png",
			"pos": Vector3(-6.20, 1.80, -99.80 + z_off),
			"target": Vector3(-9.50, 1.05, -99.80 + z_off),
			"fov": 76.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_docked": true,
			"use_forklift_cockpit_cam": true,
			"forklift_pos": Vector3(-6.20, 0.0, -99.80 + z_off),
			"forklift_rot_y": 90.0,
			"forklift_lift_m": 0.89,
			"forklift_tilt_deg": -1.5,
			"forklift_steer": -0.25,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/reactor_hall_17_forklift_unloading_train.png",
			"pos": Vector3(-2.65, 2.35, -94.60 + z_off),
			"target": Vector3(-8.40, 1.28, -99.80 + z_off),
			"fov": 64.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_docked": true,
			"forklift_pos": Vector3(-6.45, 0.0, -99.80 + z_off),
			"forklift_rot_y": 90.0,
			"forklift_lift_m": 1.36,
			"forklift_tilt_deg": -6.0,
			"forklift_steer": 0.18,
			"forklift_lights": true,
			"forklift_beacon": true,
			"forklift_crate_pos": Vector3(-8.23, 1.40, -99.80 + z_off),
			"elev_floor": 0,
			"delay_sec": 0.45,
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
			"file": "res://.qa_shots/valley_02b_roadblock_props_closeup.png",
			"pos": Vector3(-1624.20, 5.85, -108.50),
			"target": Vector3(-1628.20, 5.10, -110.20),
			"fov": 56.0,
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


func _configure_qa_dispatch_console_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var z_off: float = RBMKRefuelState.HALL_Z_SHIFT
	var k_xf: Transform3D = Transform3D(Basis.from_euler(Vector3(0.0, deg_to_rad(65.0), 0.0)), Vector3(-3.80, 0.0, -118.00 + z_off))
	_qa_shots = [
		{
			"file": "res://.qa_shots/dispatch_01_hero_34.png",
			"pos": k_xf * Vector3(-1.35, 1.56, 2.05),
			"target": k_xf * Vector3(-0.06, 0.96, 0.0),
			"fov": 52.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": false,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/dispatch_02_deck_controls_closeup.png",
			"pos": k_xf * Vector3(0.06, 1.66, 0.92),
			"target": k_xf * Vector3(0.04, 1.13, 0.08),
			"fov": 48.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": false,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/dispatch_03_mimic_board_and_phone.png",
			"pos": k_xf * Vector3(-1.48, 1.48, 0.96),
			"target": k_xf * Vector3(-0.22, 1.32, -0.06),
			"fov": 50.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": false,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/dispatch_04_active_docked_state.png",
			"pos": k_xf * Vector3(1.45, 1.62, 2.15),
			"target": k_xf * Vector3(-0.15, 1.15, -0.15),
			"fov": 56.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_docked": true,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_admin_tower_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_qa_shots = [
		{
			"file": "res://.qa_shots/admin_01_hero_frontal.png",
			"pos": Vector3(-37.5, 11.8, -40.0),
			"target": Vector3(-15.5, 14.8, -40.0),
			"fov": 64.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/admin_02_hero_34_courtyard.png",
			"pos": Vector3(-34.0, 7.6, -54.5),
			"target": Vector3(-16.5, 13.0, -40.0),
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/admin_03_portico_canopy_closeup.png",
			"pos": Vector3(-26.8, 7.1, -46.2),
			"target": Vector3(-17.8, 6.8, -39.8),
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lobby_west_open": 1.0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/admin_04_medallion_banners_closeup.png",
			"pos": Vector3(-34.2, 13.5, -42.5),
			"target": Vector3(-15.5, 14.8, -40.0),
			"fov": 42.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/admin_04b_banners_wind_motion.png",
			"pos": Vector3(-34.2, 13.5, -42.5),
			"target": Vector3(-15.5, 14.8, -40.0),
			"fov": 42.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 1.15,
		},
		{
			"file": "res://.qa_shots/admin_05_rooftop_crown_sign.png",
			"pos": Vector3(-30.5, 24.5, -48.5),
			"target": Vector3(-15.4, 27.6, -40.0),
			"fov": 54.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/admin_06_lobby_threshold_exit.png",
			"pos": Vector3(-13.8, 6.66, -40.0),
			"target": Vector3(-26.0, 6.2, -40.0),
			"fov": 70.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lobby_west_open": 1.0,
			"delay_sec": 0.45,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_forklift_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var z_off: float = RBMKRefuelState.HALL_Z_SHIFT
	var fl_pos: Vector3 = Vector3(-5.20, 0.0, -78.00 + z_off)
	_qa_shots = [
		{
			"file": "res://.qa_shots/forklift_01_side_hero.png",
			"pos": fl_pos + Vector3(1.85, 1.48, -3.45),
			"target": fl_pos + Vector3(-0.15, 0.96, 0.05),
			"fov": 52.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"forklift_pos": fl_pos,
			"forklift_rot_y": -90.0,
			"forklift_lift_m": 0.22,
			"forklift_tilt_deg": -3.0,
			"forklift_steer": 0.22,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/forklift_02_rear_counterweight.png",
			"pos": fl_pos + Vector3(-3.05, 1.56, 2.35),
			"target": fl_pos + Vector3(-0.20, 0.94, 0.0),
			"fov": 52.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"forklift_pos": fl_pos,
			"forklift_rot_y": -90.0,
			"forklift_lift_m": 0.22,
			"forklift_tilt_deg": -3.0,
			"forklift_steer": 0.22,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/forklift_03_mast_carriage_closeup.png",
			"pos": fl_pos + Vector3(2.90, 1.18, -1.95),
			"target": fl_pos + Vector3(0.95, 0.88, 0.0),
			"fov": 52.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"forklift_pos": fl_pos,
			"forklift_rot_y": -90.0,
			"forklift_lift_m": 0.55,
			"forklift_tilt_deg": -4.0,
			"forklift_steer": 0.22,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/forklift_04_cockpit_pov.png",
			"pos": fl_pos + Vector3(0.0, 1.90, 0.0),
			"target": fl_pos + Vector3(3.0, 1.15, 0.0),
			"fov": 80.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"use_forklift_cockpit_cam": true,
			"forklift_cam_mode": 0,
			"forklift_peek": false,
			"forklift_pitch_deg": -24.0,
			"forklift_pos": fl_pos,
			"forklift_rot_y": -90.0,
			"forklift_lift_m": 0.08,
			"forklift_tilt_deg": -2.0,
			"forklift_steer": -0.20,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/forklift_05_cockpit_peek.png",
			"pos": fl_pos + Vector3(0.0, 1.90, 0.0),
			"target": fl_pos + Vector3(3.0, 1.15, 0.0),
			"fov": 64.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"use_forklift_cockpit_cam": true,
			"forklift_cam_mode": 0,
			"forklift_peek": true,
			"forklift_peek_side": -1.0,
			"forklift_yaw_deg": 0.0,
			"forklift_pitch_deg": -28.0,
			"forklift_pos": fl_pos,
			"forklift_rot_y": -90.0,
			"forklift_lift_m": 0.08,
			"forklift_tilt_deg": -2.0,
			"forklift_steer": -0.20,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/forklift_06_fork_sight_cam.png",
			"pos": fl_pos + Vector3(0.0, 1.60, 0.0),
			"target": fl_pos + Vector3(3.0, 0.30, 0.0),
			"fov": 70.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"use_forklift_cockpit_cam": true,
			"forklift_cam_mode": 1,
			"forklift_peek": false,
			"forklift_yaw_deg": 0.0,
			"forklift_pitch_deg": -12.6,
			"forklift_pos": fl_pos,
			"forklift_rot_y": -90.0,
			"forklift_lift_m": 0.08,
			"forklift_tilt_deg": -2.0,
			"forklift_steer": 0.0,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/forklift_07_chase_cam.png",
			"pos": fl_pos + Vector3(-3.0, 2.50, 0.0),
			"target": fl_pos + Vector3(1.0, 1.0, 0.0),
			"fov": 68.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"use_forklift_cockpit_cam": true,
			"forklift_cam_mode": 2,
			"forklift_peek": false,
			"forklift_yaw_deg": 0.0,
			"forklift_pitch_deg": -12.6,
			"forklift_pos": fl_pos,
			"forklift_rot_y": -90.0,
			"forklift_lift_m": 0.35,
			"forklift_tilt_deg": -3.0,
			"forklift_steer": 0.18,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/forklift_08_flatcar_align_pov.png",
			"pos": Vector3(-6.05, 1.90, -99.80 + z_off),
			"target": Vector3(-9.50, 1.05, -99.80 + z_off),
			"fov": 80.0,
			"bh_open": 0.915,
			"airlock_0": 1.0,
			"airlock_1": 1.0,
			"rail_doors_open": true,
			"rail_train_docked": true,
			"use_forklift_cockpit_cam": true,
			"forklift_cam_mode": 0,
			"forklift_peek": false,
			"forklift_yaw_deg": 0.0,
			"forklift_pitch_deg": -18.5,
			"forklift_pos": Vector3(-6.05, 0.0, -99.80 + z_off),
			"forklift_rot_y": 90.0,
			"forklift_lift_m": 0.935,
			"forklift_tilt_deg": 0.0,
			"forklift_steer": 0.0,
			"forklift_lights": true,
			"forklift_beacon": true,
			"elev_floor": 0,
			"delay_sec": 0.45,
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


func _configure_qa_taiga_cabin_shots() -> void:
	_qa_shots = [
		{
			"file": "res://.qa_shots/cabin_01_tunnel_glimpse.png",
			"pos": Vector3(-1608.00, 6.20, -110.00),
			"target": Vector3(-1576.00, 6.50, -198.00),
			"fov": 60.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/cabin_02_woods_approach.png",
			"pos": Vector3(-1584.00, 6.00, -160.00),
			"target": Vector3(-1576.00, 6.10, -198.00),
			"fov": 58.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/cabin_03_hero_porch_3q.png",
			"pos": Vector3(-1571.80, 6.10, -190.00),
			"target": Vector3(-1576.00, 6.05, -198.00),
			"fov": 58.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.40,
		},
		{
			"file": "res://.qa_shots/cabin_04_porch_door_macro.png",
			"pos": Vector3(-1575.40, 5.95, -193.60),
			"target": Vector3(-1576.10, 5.88, -196.80),
			"fov": 52.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/cabin_05_rear_chimney_3q.png",
			"pos": Vector3(-1583.40, 6.80, -200.80),
			"target": Vector3(-1576.50, 6.20, -198.00),
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/cabin_06_axe_stump_detail.png",
			"pos": Vector3(-1569.60, 5.85, -193.90),
			"target": Vector3(-1572.40, 5.25, -196.00),
			"fov": 48.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_road_signs_shots() -> void:
	var by_id: Dictionary = {}
	if exterior_compound != null and exterior_compound.get_forest_road() != null:
		var rs: SovietRoadSigns3D = exterior_compound.get_forest_road().get_road_signs()
		if rs != null:
			for t: Dictionary in rs.get_qa_shot_targets():
				by_id[str(t["id"])] = t

	var shot_specs: Array[Array] = [
		["signs_01_kpp_exit_dir_and_speed.png", "Dir_KPPExit_WB", 7.8, -1.8, 0.35],
		["signs_02_azs_junction.png", "Dir_AZSTurnoff_WB", 7.4, 1.5, 0.30],
		["signs_03_warehouse_junction.png", "Dir_WHTurnoff_EB", 7.4, -1.4, 0.30],
		["signs_04_speed_sign_macro.png", "Speed_KPPExit_40", 2.4, 0.55, -0.35],
		["signs_05_highway_sign_macro.png", "Dir_WHSpurExit_NW", 3.4, -0.65, -0.10],
	]
	_qa_shots = []
	for sp: Array in shot_specs:
		var fname: String = str(sp[0])
		var tid: String = str(sp[1])
		var dist: float = float(sp[2])
		var side_off: float = float(sp[3])
		var y_off: float = float(sp[4])
		var entry: Dictionary = by_id.get(tid, {}) as Dictionary
		if entry.is_empty():
			continue
		var fpos: Vector3 = entry["face_pos"] as Vector3
		var fwd: Vector3 = (entry["forward"] as Vector3).normalized()
		var right: Vector3 = fwd.cross(Vector3.UP).normalized()
		_qa_shots.append({
			"file": "res://.qa_shots/" + fname,
			"pos": fpos + fwd * dist + right * side_off + Vector3(0.0, y_off, 0.0),
			"target": fpos + Vector3(0.0, -0.12, 0.0),
			"fov": 52.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.40,
		})
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_taiga_stags_shots() -> void:
	var by_id: Dictionary = {}
	if exterior_compound != null and exterior_compound.get_forest_road() != null:
		var herd: SiberianTaigaStagHerd3D = exterior_compound.get_forest_road().get_stag_herd()
		if herd != null:
			herd.set_qa_camera_calm(true)
			for t: Dictionary in herd.get_qa_shot_targets():
				by_id[str(t["id"])] = t

	var shot_specs: Array[Array] = [
		["stags_01_approach_glade.png", "Stag_MainBendSouth", "cam_clear"],
		["stags_02_south_clearing_graze.png", "Stag_SouthClearingEdge", "cam_clear"],
		["stags_03_cabin_woods_watcher.png", "Stag_CabinWoodsWatcher", "cam_clear"],
		["stags_04_stag_closeup_pbr.png", "Stag_SouthClearingEdge", "cam_close"],
	]
	_qa_shots = []
	for sp: Array in shot_specs:
		var fname: String = str(sp[0])
		var sid: String = str(sp[1])
		var cam_key: String = str(sp[2])
		var entry: Dictionary = by_id.get(sid, {}) as Dictionary
		if entry.is_empty():
			continue
		var stag_pos: Vector3 = entry["pos"] as Vector3
		var cam_pos: Vector3 = entry[cam_key] as Vector3
		_qa_shots.append({
			"file": "res://.qa_shots/" + fname,
			"pos": cam_pos,
			"target": stag_pos + Vector3(0.0, 1.15, 0.0),
			"fov": 52.0 if cam_key == "cam_clear" else 44.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		})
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


func _configure_qa_taiga_wind_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_qa_shots = [
		{
			"file": "res://.qa_shots/taiga_wind_01_highway_t0.png",
			"pos": Vector3(-630.0, 9.2, -16.5),
			"target": Vector3(-565.0, 12.0, -39.5),
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"wind_gust_override": 0.68,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/taiga_wind_01b_highway_t1.png",
			"pos": Vector3(-630.0, 9.2, -16.5),
			"target": Vector3(-565.0, 12.0, -39.5),
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"wind_gust_override": 1.42,
			"delay_sec": 1.40,
		},
		{
			"file": "res://.qa_shots/taiga_wind_02_deep_forest_t0.png",
			"pos": Vector3(-814.0, 8.8, -60.3),
			"target": Vector3(-735.0, 12.2, -38.0),
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"wind_gust_override": 0.68,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/taiga_wind_02b_deep_forest_t1.png",
			"pos": Vector3(-814.0, 8.8, -60.3),
			"target": Vector3(-735.0, 12.2, -38.0),
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"wind_gust_override": 1.42,
			"delay_sec": 1.40,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_signs_hue_verify() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var fr: ForestApproachRoad3D = exterior_compound.get_forest_road() if exterior_compound != null else null
	var by_id: Dictionary = {}
	if fr != null and fr.get_road_signs() != null:
		for t: Dictionary in fr.get_road_signs().get_qa_shot_targets():
			by_id[str(t["id"])] = t
		print("[QA-SIGNS-HUE] total_sign_targets=%d" % by_id.size())

	# Shot 1: Dir_NorthLoopFork_EB at ~16m driving distance (verifies bold readability, dual lamps, zero blocking stakes)
	var s1_pos: Vector3 = Vector3(-1150.0, 6.2, -130.0)
	var s1_tgt: Vector3 = Vector3(-1135.0, 6.9, -124.0)
	if by_id.has("Dir_NorthLoopFork_EB"):
		var e1: Dictionary = by_id["Dir_NorthLoopFork_EB"] as Dictionary
		var fp1: Vector3 = e1["face_pos"] as Vector3
		var fw1: Vector3 = (e1["forward"] as Vector3).normalized()
		var rt1: Vector3 = fw1.cross(Vector3.UP).normalized()
		s1_pos = fp1 + fw1 * 16.0 - rt1 * 1.4 + Vector3(0.0, -0.35, 0.0)
		s1_tgt = fp1 + Vector3(0.0, -0.05, 0.0)

	# Shot 2: Bidirectional Speed Limit pair at main 525m (Speed_BeforeAZS) seen from Eastbound (facing East)
	var s2_pos: Vector3 = Vector3(-480.0, 6.2, -62.0)
	var s2_tgt: Vector3 = Vector3(-455.0, 6.6, -70.0)
	if fr != null:
		var f_sp: Dictionary = fr.sample_main_road_frame(508.0)
		var f_spt: Dictionary = fr.sample_main_road_frame(526.0)
		s2_pos = (f_sp["pos"] as Vector3) + Vector3(0.0, 1.85, 0.0)
		s2_tgt = (f_spt["pos"] as Vector3) + Vector3(0.0, 1.95, 0.0)

	# Shot 3: Eastbound corridor looking straight East past Dir_KPPFinal_EB (orange tree hue MUST be gone!)
	var s3_pos: Vector3 = Vector3(-310.0, 6.3, -55.0)
	var s3_tgt: Vector3 = Vector3(-255.0, 6.6, -42.0)
	if fr != null:
		var f3: Dictionary = fr.sample_main_road_frame(476.0)
		var f3t: Dictionary = fr.sample_main_road_frame(520.0)
		s3_pos = (f3["pos"] as Vector3) + Vector3(0.0, 1.90, 0.0)
		s3_tgt = (f3t["pos"] as Vector3) + Vector3(0.0, 2.25, 0.0)

	# Shot 4: Lada passing past Dir_BusStopPast_EB & Speed_PastAZS_EB_50 (opposite side shows Speed_PastAZS_WB_60!)
	var s4_pos: Vector3 = Vector3(-470.0, 6.2, -74.0)
	var s4_tgt: Vector3 = Vector3(-440.0, 6.4, -76.0)
	var s4_lada_pos: Vector3 = Vector3(-460.0, 4.44, -74.0)
	var s4_lada_yaw: float = -105.0
	if fr != null:
		var f4: Dictionary = fr.sample_main_road_frame(354.0)
		var f4t: Dictionary = fr.sample_main_road_frame(384.0)
		var p4: Vector3 = f4["pos"] as Vector3
		var fwd4: Vector3 = (f4["fwd"] as Vector3).normalized()
		var r4: Vector3 = (f4["right"] as Vector3).normalized()
		s4_lada_pos = p4 + Vector3(0.0, 0.04, 0.0)
		s4_lada_yaw = rad_to_deg(atan2(-fwd4.x, -fwd4.z))
		s4_pos = p4 - fwd4 * 7.8 + r4 * 2.2 + Vector3(0.0, 1.95, 0.0)
		s4_tgt = (f4t["pos"] as Vector3) + Vector3(0.0, 1.85, 0.0)

	_qa_shots = [
		{
			"file": "res://.qa_shots/signs_hue/01_dir_sign_driving_view.png",
			"pos": s1_pos,
			"target": s1_tgt,
			"fov": 52.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/signs_hue/02_speed_pair_bidirectional.png",
			"pos": s2_pos,
			"target": s2_tgt,
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/signs_hue/03_eastbound_clean_trees.png",
			"pos": s3_pos,
			"target": s3_tgt,
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/signs_hue/04_lada_passing_signs.png",
			"pos": s4_pos,
			"target": s4_tgt,
			"fov": 60.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": s4_lada_pos,
			"lada_yaw": s4_lada_yaw,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.50,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_taiga_polish_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var fr: ForestApproachRoad3D = exterior_compound.get_forest_road() if exterior_compound != null else null
	if fr != null:
		print("[QA-TAIGA-POLISH] flora_stats=%s proxies=%d" % [str(fr.get_flora_stats()), exterior_compound.get_collision_proxy_count()])

	# Shot 1: Close-up birch & pine trunks showing snow-collar grounding, understory props & soft moon shadows
	var s1_pos: Vector3 = Vector3(-615.0, 6.1, -18.0)
	var s1_tgt: Vector3 = Vector3(-605.0, 5.2, -24.0)
	if fr != null:
		var hf: Dictionary = fr.get_qa_birch_pine_focus()
		if not hf.is_empty():
			var bp: Vector3 = hf["birch_pos"] as Vector3
			var pp: Vector3 = hf["pine_pos"] as Vector3
			var rp: Vector3 = hf["road_pos"] as Vector3
			var rf: Vector3 = (hf["fwd"] as Vector3).normalized()
			var rr: Vector3 = (hf["right"] as Vector3).normalized()
			s1_pos = rp - rf * 3.8 + rr * 1.2 + Vector3(0.0, 1.55, 0.0)
			s1_tgt = bp.lerp(pp, 0.45) + Vector3(0.0, 0.55, 0.0)

	# Shot 2: Road corridor ~18m west of illuminated Dir_KPPFinal_EB (d ~ 502m) toward crimson horizon
	var s2_pos: Vector3 = Vector3(-310.0, 6.35, -56.0)
	var s2_tgt: Vector3 = Vector3(-240.0, 6.40, -41.0)
	if fr != null:
		var f2: Dictionary = fr.sample_main_road_frame(482.0)
		var f2t: Dictionary = fr.sample_main_road_frame(535.0)
		var p2: Vector3 = f2["pos"] as Vector3
		var r2: Vector3 = (f2["right"] as Vector3).normalized()
		s2_pos = p2 - r2 * 0.8 + Vector3(0.0, 1.95, 0.0)
		s2_tgt = (f2t["pos"] as Vector3) + Vector3(0.0, 2.35, 0.0)

	# Shot 3: Clearing / road bend at steady sodium streetlamp #10 (d=368m) with Lada headlights & spindrift
	var s3_cam_pos: Vector3 = Vector3(-480.0, 6.20, -68.0)
	var s3_cam_tgt: Vector3 = Vector3(-455.0, 5.20, -78.0)
	var s3_lada_pos: Vector3 = Vector3(-472.0, 4.44, -71.0)
	var s3_lada_yaw: float = -108.0
	if fr != null:
		var f3: Dictionary = fr.sample_main_road_frame(354.0)
		var f3l: Dictionary = fr.sample_main_road_frame(368.0)
		var p3: Vector3 = f3["pos"] as Vector3
		var p3l: Vector3 = f3l["pos"] as Vector3
		var fwd3: Vector3 = (f3["fwd"] as Vector3).normalized()
		var r3: Vector3 = (f3["right"] as Vector3).normalized()
		s3_lada_pos = p3 + Vector3(0.0, 0.04, 0.0)
		s3_lada_yaw = rad_to_deg(atan2(-fwd3.x, -fwd3.z))
		s3_cam_pos = p3 - fwd3 * 7.2 + r3 * 3.1 + Vector3(0.0, 1.85, 0.0)
		s3_cam_tgt = p3l + r3 * 1.4 + Vector3(0.0, 1.15, 0.0)

	_qa_shots = [
		{
			"file": "res://.qa_shots/taiga_polish/01_trunks_collar_understory.png",
			"pos": s1_pos,
			"target": s1_tgt,
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/taiga_polish/02_corridor_crimson_sign_mist.png",
			"pos": s2_pos,
			"target": s2_tgt,
			"fov": 64.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"qa_redline": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/taiga_polish/03_clearing_lada_lamp_glint.png",
			"pos": s3_cam_pos,
			"target": s3_cam_tgt,
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": s3_lada_pos,
			"lada_yaw": s3_lada_yaw,
			"lada_lights": 2,
			"lada_ignition": true,
			"lada_park_brake": true,
			"delay_sec": 0.50,
		},
		{
			"file": "res://.qa_shots/taiga_polish/04_aerial_groves_mountain_mist.png",
			"pos": Vector3(-540.00, 92.00, 175.00),
			"target": Vector3(-1120.00, 28.00, -145.00),
			"fov": 74.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.50,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_taiga_immersion_shots() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var dos_pos: Vector3 = Vector3(-695.0, 6.2, -32.0)
	var froad: ForestApproachRoad3D = exterior_compound.get_forest_road() if exterior_compound != null else null
	var imm_rig: TaigaImmersionRig3D = exterior_compound.get_taiga_immersion_rig() if exterior_compound != null else null
	var arig: ExteriorAudioRig3D = exterior_compound.get_audio_rig() if exterior_compound != null else null
	if is_instance_valid(imm_rig):
		var dposts: Array[Vector3] = imm_rig.get_dosimetry_positions()
		if dposts.size() >= 2:
			dos_pos = dposts[1]
		elif not dposts.is_empty():
			dos_pos = dposts[0]
		imm_rig.qa_trigger_immersion_preview(Vector3(-622.0, 4.44, -18.8), Vector2(-0.93, 0.37).normalized(), froad.get_flora_catalog() if is_instance_valid(froad) else null)
		var post_stats: Dictionary = imm_rig.get_stats()
		var surf_gravel: int = exterior_compound.get_surface_type_at(Vector3(-620.0, 4.44, -14.0))
		var surf_snow: int = exterior_compound.get_surface_type_at(Vector3(-620.0, 4.44, -19.5))
		var audio_n: int = arig.get_active_emitter_count() if is_instance_valid(arig) else 0
		var prox_n: int = exterior_compound.get_collision_proxy_count()
		print("[QA-TAIGA-IMMERSION] dosimetry_posts=%d crowns=%d brushes=%d footprints=%d tire_ruts=%d proxies_total=%d audio_emitters=%d surf_center=%d surf_shoulder=%d" % [
			int(post_stats.get("dosimetry_posts", 0)),
			int(post_stats.get("crowns_tracked", 0)),
			int(post_stats.get("brushes_tracked", 0)),
			int(post_stats.get("footprints_stamped", 0)),
			int(post_stats.get("tire_ruts_stamped", 0)),
			prox_n,
			audio_n,
			surf_gravel,
			surf_snow,
		])

		# Deep programmatic verification of fixed bugs:
		# 1. Aging lamp flicker is NOT overwritten by _facility_lights under facility_mw=20.0
		var aging_flicker_ok: bool = false
		if is_instance_valid(froad):
			var lstates: Array[Dictionary] = froad.get_lamp_flicker_states()
			for step_i: int in range(20):
				froad.update_runtime(20.0, false, 0.05, Vector2(-0.93, 0.37).normalized(), 1.35, 0.90)
				exterior_compound.update_power_and_alarm(20.0, false, 0.05)
				for lp_v: Dictionary in lstates:
					if bool(lp_v.get("is_aging", false)) and not bool(lp_v.get("is_fail", false)):
						var sl_v: SpotLight3D = lp_v.get("light") as SpotLight3D
						if is_instance_valid(sl_v) and float(lp_v.get("flicker_sag", 0.0)) > 0.08 and sl_v.light_energy < float(lp_v.get("base", 16.5)) * 0.92:
							aging_flicker_ok = true
			froad.update_runtime(55.0, false, 0.05, Vector2(-0.93, 0.37).normalized(), 1.0, 0.50)
			exterior_compound.update_power_and_alarm(55.0, false, 0.05)

		# 2. Player footstep surface transition (gravel center vs snowbank shoulder) & cold breath hides on vehicle entry
		var fp_gravel_surf: String = ""
		var fp_snow_surf: String = ""
		var breath_hide_vehicle_ok: bool = false
		if operator_player != null:
			var saved_p: Vector3 = operator_player.global_position
			operator_player.global_position = Vector3(-620.0, 4.48, -14.0)
			fp_gravel_surf = operator_player.get_current_footstep_surface()
			operator_player.global_position = Vector3(-620.0, 4.65, -19.5)
			fp_snow_surf = operator_player.get_current_footstep_surface()
			operator_player.qa_trigger_cold_breath_puff()
			var was_vis: bool = operator_player.is_cold_breath_visible()
			operator_player.set_vehicle_mode(true)
			var hidden_in_car: bool = not operator_player.is_cold_breath_visible()
			operator_player.set_vehicle_mode(false)
			operator_player.qa_clear_cold_breath_override()
			operator_player.global_position = saved_p
			breath_hide_vehicle_ok = was_vis and hidden_in_car

		# 3. Lada neutral rev (2850 RPM, throttle 0.85) flushes startled crow flock!
		var crow_rev_ok: bool = false
		var lada_q: Lada2106Vehicle3D = exterior_compound.get_lada_vehicle()
		if is_instance_valid(lada_q):
			lada_q.qa_set_visual_pose(Vector3(-620.0, 4.50, -14.0), -90.0, 0.0, 0.0, 2850.0, 0, 2, true, true)
			lada_q.qa_set_inputs(0.85, 0.0, 0.0, true, false)
			imm_rig.update_lada_snow_interaction(lada_q, exterior_compound, 0.016)
			crow_rev_ok = imm_rig.is_crow_flock_active()
			lada_q.qa_clear_inputs()
			lada_q.qa_set_visual_pose(Vector3(-620.0, 4.50, -14.0), -90.0, 0.0, 0.0, 880.0, 0, 2, true, true)

		var gnarled_n: int = imm_rig.get_gnarled_root_positions().size()
		print("[QA-TAIGA-IMMERSION-VERIFY] aging_flicker_ok=%s fp_gravel=%s fp_snow=%s breath_hide_vehicle_ok=%s crow_rev_ok=%s gnarled_roots=%d" % [
			str(aging_flicker_ok), fp_gravel_surf, fp_snow_surf, str(breath_hide_vehicle_ok), str(crow_rev_ok), gnarled_n
		])

	var cul_samp: Dictionary = froad.sample_main_road_frame(118.0) if is_instance_valid(froad) else {"pos": Vector3(-702.0, 4.4, -30.0), "right": Vector3(0.0, 0.0, 1.0), "fwd": Vector3(1.0, 0.0, 0.0)}
	var cul_p: Vector3 = (cul_samp["pos"] as Vector3) + (cul_samp["right"] as Vector3) * 5.75
	if is_instance_valid(imm_rig) and not imm_rig.get_culvert_positions().is_empty():
		cul_p = imm_rig.get_culvert_positions()[0]
	var cul_to_rd: Vector3 = ((cul_samp["pos"] as Vector3) - cul_p)
	cul_to_rd.y = 0.0
	var cul_n: Vector3 = cul_to_rd.normalized() if cul_to_rd.length_squared() > 0.1 else Vector3(0.0, 0.0, -1.0)
	var cul_cam: Vector3 = cul_p + cul_n * 3.8 - (cul_samp["fwd"] as Vector3) * 1.6 + Vector3(0.0, 1.25, 0.0)
	var cul_lada_p: Vector3 = cul_p + cul_n * 7.2 - (cul_samp["fwd"] as Vector3) * 3.2
	var cul_lada_dir: Vector3 = (cul_p - cul_lada_p)
	var cul_lada_yaw: float = rad_to_deg(atan2(-cul_lada_dir.x, -cul_lada_dir.z))

	var dos_cam: Vector3 = dos_pos + Vector3(2.8, 0.35, 3.2)
	var dos_lada_p: Vector3 = dos_pos + Vector3(5.5, -1.2, 6.0)
	var dos_lada_yaw: float = -78.0
	if is_instance_valid(froad):
		var dsamp: Dictionary = froad.sample_main_road_frame(178.0)
		var road_near_dos: Vector3 = dsamp["pos"] as Vector3
		var to_rd: Vector3 = (road_near_dos - dos_pos)
		to_rd.y = 0.0
		if to_rd.length_squared() > 0.1:
			var n_rd: Vector3 = to_rd.normalized()
			dos_cam = dos_pos + n_rd * 2.45 + Vector3(0.0, 0.22, 0.0)
			dos_lada_p = Vector3(dos_pos.x + n_rd.x * 6.8, ForestApproachRoad3D.GRADE_Y + 0.08, dos_pos.z + n_rd.z * 6.8)
			var l_to_d: Vector3 = dos_pos - dos_lada_p
			dos_lada_yaw = rad_to_deg(atan2(-l_to_d.x, -l_to_d.z))

	# Unobstructed road vista framing articulated hanging pole #4 sodium lamp shade, gooseneck clamp & overhead catenary wires
	var lamp_p: Vector3 = Vector3(-664.0, 10.2, -28.0)
	var lamp_samp: Dictionary = froad.sample_main_road_frame(158.0) if is_instance_valid(froad) else {"pos": Vector3(-664.0, 4.4, -22.0), "right": Vector3(0.0, 0.0, 1.0), "fwd": Vector3(1.0, 0.0, 0.0)}
	if is_instance_valid(froad):
		var lstates_c: Array[Dictionary] = froad.get_lamp_flicker_states()
		if lstates_c.size() >= 2:
			lamp_p = lstates_c[1].get("world_pos", lamp_p) as Vector3
	var lamp_cam: Vector3 = (lamp_samp["pos"] as Vector3) - (lamp_samp["fwd"] as Vector3) * 11.5 + (lamp_samp["right"] as Vector3) * 2.8 + Vector3(0.0, 3.6, 0.0)
	var lamp_tgt: Vector3 = lamp_p + Vector3(0.0, -0.15, 0.0)

	# Gnarled-roots-gripping-boulder close-up + sculpted startled crow burst
	var root_p: Vector3 = Vector3(-615.0, 4.6, -24.0)
	if is_instance_valid(imm_rig) and not imm_rig.get_gnarled_root_positions().is_empty():
		var rps: Array[Vector3] = imm_rig.get_gnarled_root_positions()
		root_p = rps[mini(3, rps.size() - 1)]
	var root_samp: Dictionary = froad.sample_main_road_frame(125.0) if is_instance_valid(froad) else lamp_samp
	var r_to_rd: Vector3 = ((root_samp["pos"] as Vector3) - root_p)
	r_to_rd.y = 0.0
	var r_n: Vector3 = r_to_rd.normalized() if r_to_rd.length_squared() > 0.1 else Vector3(0.0, 0.0, -1.0)
	var root_cam: Vector3 = root_p + r_n * 3.8 + Vector3(0.0, 1.55, 0.0)
	var root_lada_p: Vector3 = Vector3(root_p.x + r_n.x * 7.8, ForestApproachRoad3D.GRADE_Y + 0.08, root_p.z + r_n.z * 7.8)
	var root_lada_dir: Vector3 = root_p - root_lada_p
	var root_lada_yaw: float = rad_to_deg(atan2(-root_lada_dir.x, -root_lada_dir.z))

	_qa_shots = [
		{
			"file": "res://.qa_shots/immersion_01_dosimetry_post_anemometer.png",
			"pos": dos_cam,
			"target": dos_pos + Vector3(0.0, 0.26, 0.0),
			"fov": 46.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"wind_gust_override": 1.32,
			"lada_pos": dos_lada_p,
			"lada_yaw": dos_lada_yaw,
			"lada_lights": 2,
			"delay_sec": 0.65,
		},
		{
			"file": "res://.qa_shots/immersion_02_culvert_icicles_boundary.png",
			"pos": cul_cam,
			"target": cul_p + Vector3(0.0, 0.52, 0.0),
			"fov": 46.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(cul_lada_p.x, ForestApproachRoad3D.GRADE_Y + 0.08, cul_lada_p.z),
			"lada_yaw": cul_lada_yaw,
			"lada_lights": 2,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/immersion_03_tracks_footprints_ruts.png",
			"pos": Vector3(-627.8, 6.15, -18.5),
			"target": Vector3(-618.5, 4.55, -19.2),
			"fov": 52.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-632.0, 4.48, -16.8),
			"lada_yaw": -84.0,
			"lada_lights": 2,
			"qa_immersion_preview_pos": Vector3(-622.0, 4.44, -18.8),
			"delay_sec": 0.55,
		},
		{
			"file": "res://.qa_shots/immersion_04_mist_headlights_shadows.png",
			"pos": Vector3(-436.0, 6.8, -88.0),
			"target": Vector3(-390.0, 5.8, -76.0),
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"wind_gust_override": 1.38,
			"lada_pos": Vector3(-426.0, 4.48, -83.2),
			"lada_yaw": -104.0,
			"lada_lights": 2,
			"delay_sec": 0.70,
		},
		{
			"file": "res://.qa_shots/immersion_05_wires_lamp_boundary.png",
			"pos": lamp_cam,
			"target": lamp_tgt,
			"fov": 52.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"wind_gust_override": 1.42,
			"facility_mw": 24.0,
			"qa_immersion_preview_pos": (lamp_samp["pos"] as Vector3),
			"delay_sec": 0.75,
		},
		{
			"file": "res://.qa_shots/immersion_06_courtyard_tree_free.png",
			"pos": Vector3(-72.0, 12.0, -64.0),
			"target": Vector3(-32.0, 6.5, -38.0),
			"fov": 58.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"delay_sec": 0.35,
		},
		{
			"file": "res://.qa_shots/immersion_07_gnarled_roots_crows.png",
			"pos": root_cam,
			"target": root_p + Vector3(0.0, 0.52, 0.0),
			"fov": 48.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": root_lada_p,
			"lada_yaw": root_lada_yaw,
			"lada_lights": 2,
			"qa_crow_flush": true,
			"delay_sec": 0.45,
		},
		{
			"file": "res://.qa_shots/immersion_08_first_person_cold_breath.png",
			"pos": Vector3(-625.5, 6.12, -18.6),
			"target": Vector3(-612.0, 5.75, -17.5),
			"fov": 68.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-631.0, 4.48, -16.5),
			"lada_yaw": -84.0,
			"lada_lights": 2,
			"qa_cold_breath": true,
			"delay_sec": 0.38,
		},
	]
	if _qa_shots.size() > 0:
		_apply_shot_camera(_qa_shots[0])


func _configure_qa_wind_loops() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_qa_loop_clips = [
		{
			"name": "loop_01_taiga_highway_trees",
			"frames": 48,
			"pos": Vector3(-630.0, 9.2, -16.5),
			"target": Vector3(-565.0, 12.0, -39.5),
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
		},
		{
			"name": "loop_02_taiga_deep_forest",
			"frames": 48,
			"pos": Vector3(-814.0, 8.8, -60.3),
			"target": Vector3(-735.0, 12.2, -38.0),
			"fov": 62.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
		},
		{
			"name": "loop_03_admin_banners",
			"frames": 48,
			"pos": Vector3(-34.2, 13.5, -42.5),
			"target": Vector3(-15.5, 14.8, -40.0),
			"fov": 42.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
		},
		{
			"name": "loop_04_turbine_banners",
			"frames": 48,
			"pos": Vector3(-28.5, 10.6, 0.0),
			"target": Vector3(-13.8, 10.8, 0.0),
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
		},
		{
			"name": "loop_05_courtyard_flags_windsock",
			"frames": 48,
			"pos": Vector3(-48.5, 11.2, -42.0),
			"target": Vector3(-49.0, 13.0, -54.0),
			"fov": 54.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
		},
	]
	for clip_dict: Dictionary in _qa_loop_clips:
		var cname: String = str(clip_dict["name"])
		var abs_dir: String = ProjectSettings.globalize_path("res://.qa_shots/wind_loops/%s" % cname)
		DirAccess.make_dir_recursive_absolute(abs_dir)
	_qa_loop_clip_idx = 0
	_qa_loop_frame_idx = 0
	_qa_loop_warmup = 0
	if _qa_loop_clips.size() > 0:
		_apply_shot_camera(_qa_loop_clips[0])


func _configure_qa_immersion_loops() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var dos_pos: Vector3 = Vector3(-695.0, 6.2, -32.0)
	var dos_cam: Vector3 = dos_pos + Vector3(3.2, 0.45, 3.0)
	var dos_lada_p: Vector3 = dos_pos + Vector3(5.5, -1.2, 6.0)
	var dos_lada_yaw: float = -78.0
	var froad: ForestApproachRoad3D = exterior_compound.get_forest_road() if exterior_compound != null else null
	var imm_rig: TaigaImmersionRig3D = exterior_compound.get_taiga_immersion_rig() if exterior_compound != null else null
	if is_instance_valid(imm_rig):
		var dposts: Array[Vector3] = imm_rig.get_dosimetry_positions()
		if dposts.size() >= 2:
			dos_pos = dposts[1]
		if is_instance_valid(froad):
			var dsamp: Dictionary = froad.sample_main_road_frame(178.0)
			var to_rd: Vector3 = (dsamp["pos"] as Vector3) - dos_pos
			to_rd.y = 0.0
			if to_rd.length_squared() > 0.1:
				var n_rd: Vector3 = to_rd.normalized()
				dos_cam = dos_pos + n_rd * 2.55 + Vector3(0.0, 0.24, 0.0)
				dos_lada_p = Vector3(dos_pos.x + n_rd.x * 6.8, ForestApproachRoad3D.GRADE_Y + 0.08, dos_pos.z + n_rd.z * 6.8)
				var l_to_d: Vector3 = dos_pos - dos_lada_p
				dos_lada_yaw = rad_to_deg(atan2(-l_to_d.x, -l_to_d.z))
	_qa_loop_clips = [
		{
			"name": "loop_immersion_01_dosimetry_anemometer",
			"frames": 44,
			"pos": dos_cam,
			"target": dos_pos + Vector3(0.0, 0.28, 0.0),
			"fov": 46.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": dos_lada_p,
			"lada_yaw": dos_lada_yaw,
			"lada_lights": 2,
		},
		{
			"name": "loop_immersion_02_mist_headlights_wires",
			"frames": 44,
			"pos": Vector3(-436.0, 6.8, -88.0),
			"target": Vector3(-390.0, 6.8, -76.0),
			"fov": 56.0,
			"bh_open": 0.915,
			"elev_floor": 1,
			"elev_doors": 1.0,
			"lada_pos": Vector3(-426.0, 4.48, -83.2),
			"lada_yaw": -104.0,
			"lada_lights": 2,
			"facility_mw": 24.0,
		},
	]
	for clip_dict: Dictionary in _qa_loop_clips:
		var cname: String = str(clip_dict["name"])
		var abs_dir: String = ProjectSettings.globalize_path("res://.qa_shots/wind_loops/%s" % cname)
		DirAccess.make_dir_recursive_absolute(abs_dir)
	_qa_loop_clip_idx = 0
	_qa_loop_frame_idx = 0
	_qa_loop_warmup = 0
	if _qa_loop_clips.size() > 0:
		_apply_shot_camera(_qa_loop_clips[0])


func _step_qa_wind_loops() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if _qa_loop_clip_idx >= _qa_loop_clips.size():
		if exterior_compound != null:
			exterior_compound.qa_set_wind_gust_override(-1.0)
		_qa_done = true
		print("[QA-WIND-LOOPS] ALL DONE clips=%d" % _qa_loop_clips.size())
		call_deferred("_finish_qa_cleanly")
		return
	var clip: Dictionary = _qa_loop_clips[_qa_loop_clip_idx]
	var total_frames: int = int(clip.get("frames", 48))
	var clip_name: String = str(clip["name"])
	if _qa_loop_warmup < 12:
		_qa_loop_warmup += 1
		if exterior_compound != null:
			exterior_compound.qa_set_wind_gust_override(0.75)
		return
	var frac: float = float(_qa_loop_frame_idx) / float(maxi(total_frames - 1, 1))
	if exterior_compound != null:
		exterior_compound.qa_set_wind_gust_override(0.75 + 0.70 * sin(PI * frac))
	var img: Image = get_viewport().get_texture().get_image()
	if img != null:
		var abs_path: String = ProjectSettings.globalize_path("res://.qa_shots/wind_loops/%s/frame_%03d.jpg" % [clip_name, _qa_loop_frame_idx])
		img.save_jpg(abs_path, 0.90)
	_qa_loop_frame_idx += 1
	if _qa_loop_frame_idx >= total_frames:
		print("[QA-WIND-LOOPS] clip=%s frames=%d" % [clip_name, total_frames])
		_qa_loop_clip_idx += 1
		_qa_loop_frame_idx = 0
		_qa_loop_warmup = 0
		if _qa_loop_clip_idx < _qa_loop_clips.size():
			_apply_shot_camera(_qa_loop_clips[_qa_loop_clip_idx])
		else:
			if exterior_compound != null:
				exterior_compound.qa_set_wind_gust_override(-1.0)
			_qa_done = true
			print("[QA-WIND-LOOPS] ALL DONE clips=%d" % _qa_loop_clips.size())
			call_deferred("_finish_qa_cleanly")


func _run_qa_taiga_phase3_collision_test() -> void:
	await TurbineHallQATests.run_qa_taiga_phase3_collision_test(self)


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


func _run_qa_idle_egg_test() -> void:
	var failures: Array[String] = []
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if operator_player == null or _outdoor_idle_egg == null:
		print("[QA-IDLE-EGG] FAIL missing player or easter egg node")
		get_tree().quit(1)
		return

	_outdoor_idle_egg.qa_configure_test(true, 0.45)
	GameState.qa_smoke_mode = false
	operator_player.set_fly_mode(false)
	operator_player.set_vehicle_mode(false)
	operator_player.set_satchel_open_mode(false)
	operator_player.set_controls_enabled(true)
	operator_player.activate_as_current_camera()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# 1. Indoor check: MUST NOT accumulate idle time or trigger indoors
	operator_player.global_position = TurbineHallPlayerController.BOOKMARK_TURBINE_POS
	operator_player.velocity = Vector3.ZERO
	operator_player.orient_toward(TurbineHallPlayerController.BOOKMARK_TURBINE_LOOK)
	for i: int in range(10):
		await get_tree().physics_frame
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	await get_tree().create_timer(0.65).timeout
	var indoor_state: Dictionary = _outdoor_idle_egg.qa_get_state()
	var indoor_idle: float = float(indoor_state.get("idle_sec", -1.0))
	var indoor_playing: bool = bool(indoor_state.get("is_playing", true))
	if indoor_playing or indoor_idle > 0.001:
		failures.append("Indoor triggered or accumulated idle: playing=%s idle=%.3f" % [str(indoor_playing), indoor_idle])
	print("[QA-IDLE-EGG] indoor_check exterior=%s playing=%s idle=%.3f" % [str(is_position_exterior(operator_player.global_position)), str(indoor_playing), indoor_idle])

	# 2. Outside input reset check: mouse motion & key event reset accumulated idle timer
	operator_player.reset_to_doorway()
	for i: int in range(12):
		await get_tree().physics_frame
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_outdoor_idle_egg.qa_configure_test(true, 0.45)
	await get_tree().create_timer(0.25).timeout
	var pre_mouse_state: Dictionary = _outdoor_idle_egg.qa_get_state()
	var pre_mouse_idle: float = float(pre_mouse_state.get("idle_sec", 0.0))
	if pre_mouse_idle <= 0.10:
		failures.append("Outside idle did not accumulate before mouse reset: idle=%.3f on_floor=%s ext=%s" % [
			pre_mouse_idle,
			str(operator_player.is_on_floor()),
			str(is_position_exterior(operator_player.global_position)),
		])

	var mm: InputEventMouseMotion = InputEventMouseMotion.new()
	mm.relative = Vector2(14.0, 0.0)
	_outdoor_idle_egg._input(mm)
	var post_mouse_idle: float = float(_outdoor_idle_egg.qa_get_state().get("idle_sec", 99.0))
	if post_mouse_idle > 0.001:
		failures.append("Mouse motion did not reset idle timer: %.3f" % post_mouse_idle)

	await get_tree().create_timer(0.25).timeout
	var pre_key_idle: float = float(_outdoor_idle_egg.qa_get_state().get("idle_sec", 0.0))
	if pre_key_idle <= 0.10:
		failures.append("Outside idle did not re-accumulate before key reset: %.3f" % pre_key_idle)
	var ek: InputEventKey = InputEventKey.new()
	ek.physical_keycode = KEY_W
	ek.pressed = true
	_outdoor_idle_egg._input(ek)
	var post_key_idle: float = float(_outdoor_idle_egg.qa_get_state().get("idle_sec", 99.0))
	if post_key_idle > 0.001:
		failures.append("Key press did not reset idle timer: %.3f" % post_key_idle)
	print("[QA-IDLE-EGG] reset_check pre_mouse=%.3f post_mouse=%.3f pre_key=%.3f post_key=%.3f" % [pre_mouse_idle, post_mouse_idle, pre_key_idle, post_key_idle])

	# 3. Outside idle trigger & video playback verification
	await get_tree().create_timer(0.65).timeout
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var trig_state: Dictionary = _outdoor_idle_egg.qa_get_state()
	if not bool(trig_state.get("is_playing", false)):
		failures.append("Video did not start after idle threshold: state=%s" % str(trig_state))

	# Wait ~0.8s into playback so Theora decodes crisp frames, then verify inputs DO NOT stop playback
	await get_tree().create_timer(0.8).timeout
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var esc_ev: InputEventKey = InputEventKey.new()
	esc_ev.physical_keycode = KEY_ESCAPE
	esc_ev.pressed = true
	_outdoor_idle_egg._input(esc_ev)
	var w_ev: InputEventKey = InputEventKey.new()
	w_ev.physical_keycode = KEY_W
	w_ev.pressed = true
	_outdoor_idle_egg._input(w_ev)
	var sp_ev: InputEventKey = InputEventKey.new()
	sp_ev.physical_keycode = KEY_SPACE
	sp_ev.pressed = true
	_outdoor_idle_egg._input(sp_ev)
	var mb_ev: InputEventMouseButton = InputEventMouseButton.new()
	mb_ev.button_index = MOUSE_BUTTON_LEFT
	mb_ev.pressed = true
	_outdoor_idle_egg._input(mb_ev)
	var mm_skip_ev: InputEventMouseMotion = InputEventMouseMotion.new()
	mm_skip_ev.relative = Vector2(40.0, -25.0)
	_outdoor_idle_egg._input(mm_skip_ev)
	await get_tree().create_timer(0.2).timeout
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	var play_state: Dictionary = _outdoor_idle_egg.qa_get_state()
	var tex_sz: Vector2i = play_state.get("video_tex_size", Vector2i.ZERO) as Vector2i
	if tex_sz != Vector2i(720, 1280):
		failures.append("Unexpected video texture size: %s (expected 720x1280)" % str(tex_sz))
	if not bool(play_state.get("is_playing", false)) or not bool(play_state.get("video_player_playing", false)):
		failures.append("On-foot video stopped on input or prematurely at 1.0s: %s" % str(play_state))
	print("[QA-IDLE-EGG] on_foot_unskippable_check playing=%s tex_size=%s" % [str(play_state.get("is_playing", false)), str(tex_sz)])

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.qa_shots"))
	var img: Image = get_viewport().get_texture().get_image()
	var shot_path: String = "res://.qa_shots/idle_egg_01_video_playing.png"
	var save_err: Error = img.save_png(shot_path) if img != null else ERR_CANT_CREATE
	print("[QA-IDLE-EGG] captured=%s err=%d tex_size=%s mouse_visible=%s" % [
		shot_path,
		save_err,
		str(tex_sz),
		str(Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE),
	])
	if save_err != OK:
		failures.append("Failed to save QA screenshot: err=%d" % save_err)

	# 4. Wait for on-foot video to finish naturally and verify cleanup / control restore / re-arm lock
	var waited: float = 0.0
	while waited < 5.5 and bool(_outdoor_idle_egg.qa_get_state().get("is_playing", false)):
		await get_tree().create_timer(0.15).timeout
		waited += 0.15
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	var end_state: Dictionary = _outdoor_idle_egg.qa_get_state()
	if bool(end_state.get("is_playing", true)):
		failures.append("On-foot video did not finish within timeout: %s" % str(end_state))
	if not bool(end_state.get("needs_rearm", false)):
		failures.append("Easter egg did not set needs_rearm after on-foot finish: %s" % str(end_state))
	if not operator_player.is_controls_enabled():
		failures.append("Player controls were not restored after on-foot video ended")

	# 5. In-car (Lada 2106) outside check: reset on input, trigger while parked, unskippable until finished
	var lada: Lada2106Vehicle3D = exterior_compound.get_lada_vehicle() if exterior_compound != null else null
	if lada == null:
		failures.append("Missing Lada 2106 vehicle for in-car check")
	else:
		lada.enter_vehicle(operator_player)
		lada.linear_velocity = Vector3.ZERO
		lada.angular_velocity = Vector3.ZERO
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		for i: int in range(12):
			await get_tree().physics_frame
			lada.linear_velocity = Vector3.ZERO
			lada.angular_velocity = Vector3.ZERO
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		_outdoor_idle_egg.qa_configure_test(true, 0.45)

		await get_tree().create_timer(0.25).timeout
		var car_pre_mouse: float = float(_outdoor_idle_egg.qa_get_state().get("idle_sec", 0.0))
		if car_pre_mouse <= 0.10:
			failures.append("In-car idle did not accumulate before mouse reset: idle=%.3f ext=%s driven=%s" % [
				car_pre_mouse,
				str(is_position_exterior(lada.global_position)),
				str(lada.is_driven()),
			])
		var car_mm: InputEventMouseMotion = InputEventMouseMotion.new()
		car_mm.relative = Vector2(12.0, 0.0)
		_outdoor_idle_egg._input(car_mm)
		var car_post_mouse: float = float(_outdoor_idle_egg.qa_get_state().get("idle_sec", 99.0))
		if car_post_mouse > 0.001:
			failures.append("In-car mouse motion did not reset idle timer: %.3f" % car_post_mouse)

		await get_tree().create_timer(0.65).timeout
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		var car_trig_state: Dictionary = _outdoor_idle_egg.qa_get_state()
		if not bool(car_trig_state.get("is_playing", false)):
			failures.append("In-car video did not start after idle threshold: %s" % str(car_trig_state))

		# Wait ~0.6s then fire ESC, W, E — video MUST keep playing until finished
		await get_tree().create_timer(0.6).timeout
		var e_ev: InputEventKey = InputEventKey.new()
		e_ev.physical_keycode = KEY_E
		e_ev.pressed = true
		_outdoor_idle_egg._input(esc_ev)
		_outdoor_idle_egg._input(w_ev)
		_outdoor_idle_egg._input(e_ev)
		await get_tree().create_timer(0.25).timeout
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

		var car_mid_state: Dictionary = _outdoor_idle_egg.qa_get_state()
		if not bool(car_mid_state.get("is_playing", false)) or not bool(car_mid_state.get("video_player_playing", false)):
			failures.append("In-car video stopped on input or prematurely: %s" % str(car_mid_state))
		print("[QA-IDLE-EGG] in_car_check pre_mouse=%.3f post_mouse=%.3f mid_playing=%s" % [
			car_pre_mouse,
			car_post_mouse,
			str(car_mid_state.get("is_playing", false)),
		])

		var car_waited: float = 0.0
		while car_waited < 5.5 and bool(_outdoor_idle_egg.qa_get_state().get("is_playing", false)):
			await get_tree().create_timer(0.15).timeout
			car_waited += 0.15
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

		var car_end_state: Dictionary = _outdoor_idle_egg.qa_get_state()
		if bool(car_end_state.get("is_playing", true)):
			failures.append("In-car video did not finish within timeout: %s" % str(car_end_state))
		if not bool(car_end_state.get("needs_rearm", false)):
			failures.append("Easter egg did not set needs_rearm after in-car finish: %s" % str(car_end_state))

		lada.exit_vehicle_for_warp()
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	GameState.qa_smoke_mode = true
	_outdoor_idle_egg.qa_configure_test(false, OutdoorIdleEasterEgg.IDLE_TRIGGER_SEC)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	if failures.is_empty():
		print("[QA-IDLE-EGG] PASS indoor_idle=0 reset_ok=true on_foot_unskippable=true in_car_ok=true in_car_unskippable=true tex_size=%s finished_ok=true controls_restored=true needs_rearm=true" % str(tex_sz))
		get_tree().quit(0)
	else:
		for f: String in failures:
			print("[QA-IDLE-EGG] FAIL %s" % f)
		get_tree().quit(1)
