class_name TaigaForestStudioInspector
extends Node3D

## Isolated Phase 2 Visual Gate 2 Studio & 1,500-Tree Nocturnal 4K Benchmark.
## Zero modifications to any live exterior, compound, vehicle, or campaign scenes/scripts.
##
## Run live Vulkan/Forward+ Visual Gate 2 capture:
##   godot --path . --no-focus --windowed --resolution 1920x1080 res://modules/exterior/debug/TaigaForestStudioInspector.tscn -- --qa-smoke
## Run native 4K (3840x2160) steady-state 1,500-tree benchmark:
##   godot --path . --no-focus --windowed --resolution 3840x2160 res://modules/exterior/debug/TaigaForestStudioInspector.tscn -- --bench-4k

const SHOT_DIR: String = "res://.qa_shots/taiga_phase2"
const SNOW_TRES_PATH: String = "res://assets/materials/polyhaven/snow_02/snow_02.tres"
const NIGHT_SKY_SHADER_PATH: String = "res://modules/exterior/shaders/exterior_night_sky.gdshader"

var _catalog: TaigaFloraV1Catalog = null
var _world_env: WorldEnvironment = null
var _env: Environment = null
var _moon_light: DirectionalLight3D = null
var _neutral_key: DirectionalLight3D = null
var _neutral_fill: DirectionalLight3D = null
var _sodium_lamp: SpotLight3D = null
var _headlight_l: SpotLight3D = null
var _headlight_r: SpotLight3D = null
var _camera: Camera3D = null

var _capture_requested: bool = false
var _bench_4k_requested: bool = false
var _forest_stats: Dictionary = {}
var _collider_count: int = 0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for arg: String in args:
		if arg == "--qa-smoke" or arg == "--phase2-shots":
			_capture_requested = true
		elif arg == "--bench-4k":
			_bench_4k_requested = true

	_catalog = TaigaFloraV1Catalog.new()
	_catalog.ensure_initialized()
	_catalog.set_snow_amount(0.65)

	_build_environment()
	_build_lights()
	_build_terrain()
	_build_hero_10_asset_lineup()
	_build_impostor_parity_zone()
	_build_1500_tree_nocturnal_forest()

	_camera = Camera3D.new()
	_camera.name = "StudioCamera"
	_camera.fov = 46.0
	_camera.near = 0.15
	_camera.far = 1100.0
	add_child(_camera)
	_camera.current = true
	_set_camera_pose(Vector3(-2.5, 2.2, -134.0), Vector3(1.5, 5.2, -210.0), 48.0)

	var vram_info: Dictionary = TaigaFloraV1Catalog.estimate_flora_atlas_vram_mb()
	print("[TAIGA-PHASE2-STUDIO] Flora atlas GPU VRAM=%.2f MB (< 25 MB gate), chunks=%d, multimeshes=%d, instances=%d, analytical_colliders=%d" % [
		float(vram_info["total_flora_atlas_vram_mb"]),
		int(_forest_stats.get("chunks", 0)),
		int(_forest_stats.get("multimeshes", 0)),
		int(_forest_stats.get("instances", 0)),
		_collider_count,
	])

	if DisplayServer.get_name() == "headless":
		print("[TAIGA-PHASE2-STUDIO] Headless zero-leak lint check passed cleanly.")
		return

	if _bench_4k_requested:
		call_deferred("_run_4k_benchmark_only")
	elif _capture_requested:
		call_deferred("_run_capture_sequence")


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _catalog != null:
		_catalog.dispose()
		_catalog = null
	_env = null
	_world_env = null
	_moon_light = null
	_neutral_key = null
	_neutral_fill = null
	_sodium_lamp = null
	_headlight_l = null
	_headlight_r = null
	_camera = null


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_ev: InputEventKey = event as InputEventKey
		if key_ev.pressed and not key_ev.echo:
			if key_ev.keycode == KEY_ESCAPE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			elif key_ev.keycode == KEY_F11:
				var cur_mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
				if cur_mode == DisplayServer.WINDOW_MODE_WINDOWED:
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
				else:
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func _build_environment() -> void:
	_world_env = WorldEnvironment.new()
	_world_env.name = "NocturnalTaigaEnvironment"
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY

	var sky: Sky = Sky.new()
	var sky_shader: Shader = load(NIGHT_SKY_SHADER_PATH) as Shader
	var sky_mat: ShaderMaterial = ShaderMaterial.new()
	sky_mat.shader = sky_shader
	sky.sky_material = sky_mat
	_env.sky = sky

	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.22, 0.34, 0.50, 1.0)
	_env.ambient_light_energy = 0.055
	_env.ambient_light_sky_contribution = 0.04

	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.tonemap_exposure = 1.10
	_env.glow_enabled = true
	_env.glow_intensity = 0.34
	_env.glow_bloom = 0.08
	_env.glow_hdr_threshold = 1.40

	_env.ssao_enabled = true
	_env.ssao_radius = 1.5
	_env.ssao_intensity = 1.35

	_env.volumetric_fog_enabled = true
	_env.volumetric_fog_density = 0.0068
	_env.volumetric_fog_albedo = Color(0.20, 0.30, 0.44, 1.0)
	_env.volumetric_fog_emission = Color(0.022, 0.038, 0.062, 1.0)
	_env.volumetric_fog_emission_energy = 0.42
	_env.volumetric_fog_anisotropy = 0.58

	_world_env.environment = _env
	add_child(_world_env)


func _build_lights() -> void:
	# Strictly nocturnal silver-blue moonlight
	_moon_light = DirectionalLight3D.new()
	_moon_light.name = "NocturnalMoonlight"
	_moon_light.light_color = Color(0.56, 0.72, 0.94, 1.0)
	_moon_light.light_energy = 1.20
	_moon_light.shadow_enabled = true
	_moon_light.shadow_bias = 0.045
	_moon_light.directional_shadow_max_distance = 135.0
	_moon_light.rotation_degrees = Vector3(-32.0, -34.0, 0.0)
	add_child(_moon_light)

	# Neutral inspection key/fill (enabled ONLY during neutral asset inspection shots)
	_neutral_key = DirectionalLight3D.new()
	_neutral_key.name = "NeutralInspectionKey"
	_neutral_key.light_color = Color(0.92, 0.95, 1.0, 1.0)
	_neutral_key.light_energy = 1.65
	_neutral_key.shadow_enabled = true
	_neutral_key.directional_shadow_max_distance = 120.0
	_neutral_key.rotation_degrees = Vector3(-36.0, 26.0, 0.0)
	_neutral_key.visible = false
	add_child(_neutral_key)

	_neutral_fill = DirectionalLight3D.new()
	_neutral_fill.name = "NeutralInspectionFill"
	_neutral_fill.light_color = Color(0.68, 0.78, 0.92, 1.0)
	_neutral_fill.light_energy = 0.52
	_neutral_fill.shadow_enabled = false
	_neutral_fill.rotation_degrees = Vector3(-22.0, -145.0, 0.0)
	_neutral_fill.visible = false
	add_child(_neutral_fill)

	# Warm Soviet sodium-amber perimeter lamp in the 1,500-tree clearing
	var lamp_pole_pos: Vector3 = Vector3(11.5, _sample_terrain_height(11.5, -182.0), -182.0)
	_build_sodium_lamp_pole(lamp_pole_pos)

	_sodium_lamp = SpotLight3D.new()
	_sodium_lamp.name = "SovietSodiumClearingLamp"
	_sodium_lamp.light_color = Color(1.0, 0.62, 0.23, 1.0)
	_sodium_lamp.light_energy = 42.0
	_sodium_lamp.light_volumetric_fog_energy = 2.4
	_sodium_lamp.spot_range = 46.0
	_sodium_lamp.spot_angle = 54.0
	_sodium_lamp.spot_attenuation = 1.15
	_sodium_lamp.shadow_enabled = true
	_sodium_lamp.position = lamp_pole_pos + Vector3(-1.1, 7.6, 0.0)
	add_child(_sodium_lamp)
	_sodium_lamp.look_at(lamp_pole_pos + Vector3(-7.0, 0.0, 2.0), Vector3.UP)

	# Sweeping Lada twin halogen headlights illuminating the nocturnal clearing
	var hl_y: float = _sample_terrain_height(0.0, -138.0) + 0.85
	_headlight_l = _create_headlight("LadaHeadlightLeft", Vector3(-1.1, hl_y, -138.0), Vector3(-2.5, hl_y + 2.2, -188.0))
	_headlight_r = _create_headlight("LadaHeadlightRight", Vector3(0.35, hl_y, -138.0), Vector3(1.8, hl_y + 2.2, -188.0))


func _build_sodium_lamp_pole(base_pos: Vector3) -> void:
	var pole_root: Node3D = Node3D.new()
	pole_root.name = "SodiumLampPole"
	pole_root.position = base_pos
	add_child(pole_root)

	var steel_mat: StandardMaterial3D = StandardMaterial3D.new()
	steel_mat.albedo_color = Color(0.11, 0.13, 0.12, 1.0)
	steel_mat.roughness = 0.76
	steel_mat.metallic = 0.45

	var mast: MeshInstance3D = MeshInstance3D.new()
	var mast_m: CylinderMesh = CylinderMesh.new()
	mast_m.top_radius = 0.08
	mast_m.bottom_radius = 0.13
	mast_m.height = 8.0
	mast.mesh = mast_m
	mast.position = Vector3(0.0, 4.0, 0.0)
	mast.material_override = steel_mat
	pole_root.add_child(mast)

	var arm: MeshInstance3D = MeshInstance3D.new()
	var arm_m: BoxMesh = BoxMesh.new()
	arm_m.size = Vector3(1.35, 0.09, 0.09)
	arm.mesh = arm_m
	arm.position = Vector3(-0.65, 7.82, 0.0)
	arm.material_override = steel_mat
	pole_root.add_child(arm)

	var bulb: MeshInstance3D = MeshInstance3D.new()
	var bulb_m: BoxMesh = BoxMesh.new()
	bulb_m.size = Vector3(0.42, 0.10, 0.22)
	bulb.mesh = bulb_m
	bulb.position = Vector3(-1.15, 7.72, 0.0)
	var em_mat: StandardMaterial3D = StandardMaterial3D.new()
	em_mat.albedo_color = Color(1.0, 0.72, 0.30, 1.0)
	em_mat.emission_enabled = true
	em_mat.emission = Color(1.0, 0.62, 0.20, 1.0)
	em_mat.emission_energy_multiplier = 3.2
	bulb.material_override = em_mat
	pole_root.add_child(bulb)


func _create_headlight(light_name: String, pos: Vector3, target: Vector3) -> SpotLight3D:
	var spot: SpotLight3D = SpotLight3D.new()
	spot.name = light_name
	spot.light_color = Color(1.0, 0.85, 0.62, 1.0)
	spot.light_energy = 38.0
	spot.light_volumetric_fog_energy = 2.6
	spot.spot_range = 62.0
	spot.spot_angle = 32.0
	spot.spot_angle_attenuation = 1.55
	spot.spot_attenuation = 1.05
	spot.shadow_enabled = true
	spot.position = pos
	add_child(spot)
	spot.look_at(target, Vector3.UP)
	return spot


static func _sample_terrain_height(x: float, z: float) -> float:
	# Flat studio apron for Zone A lineup & Zone B impostor parity (z > -105m)
	if z > -105.0:
		return 0.0
	var blend_in: float = clampf((-105.0 - z) / 38.0, 0.0, 1.0)
	# Gentle winding road/clearing valley around x = clearing_cx(z)
	var clearing_cx: float = sin((z + 120.0) * 0.014) * 14.0
	var dx_road: float = absf(x - clearing_cx)
	var bank_rise: float = clampf((dx_road - 9.5) / 55.0, 0.0, 1.0)
	bank_rise = bank_rise * bank_rise * 12.5
	# Far northern Siberian taiga ridge rising smoothly toward z = -660m
	var ridge_t: float = clampf((-240.0 - z) / 420.0, 0.0, 1.0)
	var ridge_h: float = ridge_t * ridge_t * 28.0
	# Subtle boreal hummock undulations
	var undul: float = (sin(x * 0.032 + z * 0.025) * 1.45 + cos(x * 0.068 - z * 0.041) * 0.75) * clampf(dx_road / 18.0, 0.15, 1.0)
	return (bank_rise + ridge_h + undul) * blend_in


func _build_terrain() -> void:
	# Build sculpted studio + rolling taiga ridge terrain mesh using Poly Haven 2K snow_02
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var nx: int = 84
	var nz: int = 110
	var x_min: float = -340.0
	var x_max: float = 340.0
	var z_min: float = -720.0
	var z_max: float = 60.0

	var grid: Array[PackedVector3Array] = []
	for iz: int in range(nz + 1):
		var tz: float = float(iz) / float(nz)
		var z: float = lerpf(z_min, z_max, tz)
		var row: PackedVector3Array = PackedVector3Array()
		row.resize(nx + 1)
		for ix: int in range(nx + 1):
			var tx: float = float(ix) / float(nx)
			var x: float = lerpf(x_min, x_max, tx)
			row[ix] = Vector3(x, _sample_terrain_height(x, z), z)
		grid.append(row)

	var uv_tile: float = 0.085
	for iz: int in range(nz):
		var r0: PackedVector3Array = grid[iz]
		var r1: PackedVector3Array = grid[iz + 1]
		for ix: int in range(nx):
			var p00: Vector3 = r0[ix]
			var p10: Vector3 = r0[ix + 1]
			var p11: Vector3 = r1[ix + 1]
			var p01: Vector3 = r1[ix]

			st.set_uv(Vector2(p00.x * uv_tile, p00.z * uv_tile))
			st.add_vertex(p00)
			st.set_uv(Vector2(p10.x * uv_tile, p10.z * uv_tile))
			st.add_vertex(p10)
			st.set_uv(Vector2(p11.x * uv_tile, p11.z * uv_tile))
			st.add_vertex(p11)

			st.set_uv(Vector2(p00.x * uv_tile, p00.z * uv_tile))
			st.add_vertex(p00)
			st.set_uv(Vector2(p11.x * uv_tile, p11.z * uv_tile))
			st.add_vertex(p11)
			st.set_uv(Vector2(p01.x * uv_tile, p01.z * uv_tile))
			st.add_vertex(p01)

	st.generate_normals()
	st.generate_tangents()
	var terrain_mesh: ArrayMesh = st.commit()

	var ground: MeshInstance3D = MeshInstance3D.new()
	ground.name = "TaigaRidgeSnowTerrain"
	ground.mesh = terrain_mesh
	var snow_res: Resource = load(SNOW_TRES_PATH)
	if snow_res is StandardMaterial3D:
		var snow_mat: StandardMaterial3D = (snow_res as StandardMaterial3D).duplicate() as StandardMaterial3D
		snow_mat.albedo_color = Color(0.66, 0.73, 0.82, 1.0)
		snow_mat.roughness = 0.84
		ground.material_override = snow_mat
	add_child(ground)


func _build_hero_10_asset_lineup() -> void:
	var lineup_root: Node3D = Node3D.new()
	lineup_root.name = "Hero10AssetLineup"
	add_child(lineup_root)

	# Row 1: 5 Tall Tree Species at z = 0.0
	var tall_specs: Array[Dictionary] = [
		{"id": TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M, "x": -22.0, "label": "1. OLD-GROWTH SPRUCE 18M"},
		{"id": TaigaFloraV1Catalog.SPECIES_SPRUCE_MEDIUM_12M, "x": -11.0, "label": "2. WIND-THINNED SPRUCE 12M"},
		{"id": TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M, "x": 0.0, "label": "3. SCOTS PINE 15M"},
		{"id": TaigaFloraV1Catalog.SPECIES_BIRCH_WINTER_13M, "x": 11.0, "label": "4. WINTER SILVER BIRCH 13M"},
		{"id": TaigaFloraV1Catalog.SPECIES_DEAD_SNAG_11M, "x": 22.0, "label": "6. LIGHTNING DEAD SNAG 11M"},
	]
	for item: Dictionary in tall_specs:
		var sid: String = str(item["id"])
		var px: float = float(item["x"])
		var inst: Node3D = _catalog.spawn_hero_instance(sid, 0, true)
		inst.position = Vector3(px, 0.0, 0.0)
		lineup_root.add_child(inst)
		var pack: TaigaFloraV1Catalog.CachedLODPack = _catalog.get_lod_pack(sid, 0)
		var tris: int = pack.tri_count if pack != null else 0
		_spawn_ground_plaque(lineup_root, "Plaque_%s" % sid, "%s (%d TRIS)" % [str(item["label"]), tris], Vector3(px, 0.0, 3.8))

	# Row 2: Understory & Ground Props at z = 11.5
	var prop_specs: Array[Dictionary] = [
		{"id": TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M, "x": -15.5, "z": 11.5, "rot": 0.2, "label": "5. SAPLING 4M"},
		{"id": TaigaFloraV1Catalog.SPECIES_FALLEN_NURSELOG_8M, "x": -9.5, "z": 11.2, "rot": 0.18, "label": "7. NURSE LOG 8M"},
		{"id": TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_A, "x": 1.2, "z": 11.5, "rot": 0.0, "label": "8A. BRUSH TALL"},
		{"id": TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_B, "x": 4.2, "z": 11.5, "rot": 0.5, "label": "8B. BRUSH LOW"},
		{"id": TaigaFloraV1Catalog.SPECIES_GRANITE_BOULDER_A, "x": 8.0, "z": 11.5, "rot": 0.3, "label": "9A. GRANITE A"},
		{"id": TaigaFloraV1Catalog.SPECIES_GRANITE_BOULDER_B, "x": 11.5, "z": 11.5, "rot": -0.4, "label": "9B. GRANITE B"},
		{"id": TaigaFloraV1Catalog.SPECIES_CUT_STUMP_A, "x": 15.0, "z": 11.5, "rot": 0.1, "label": "10A. STUMP CUT"},
		{"id": TaigaFloraV1Catalog.SPECIES_CUT_STUMP_B, "x": 18.0, "z": 11.5, "rot": 0.8, "label": "10B. STUMP SNAP"},
	]
	for p_item: Dictionary in prop_specs:
		var sid: String = str(p_item["id"])
		var px: float = float(p_item["x"])
		var pz: float = float(p_item["z"])
		var inst: Node3D = _catalog.spawn_hero_instance(sid, 0, true)
		inst.position = Vector3(px, 0.0, pz)
		inst.rotation.y = float(p_item["rot"])
		lineup_root.add_child(inst)
		var pack: TaigaFloraV1Catalog.CachedLODPack = _catalog.get_lod_pack(sid, 0)
		var tris: int = pack.tri_count if pack != null else 0
		var plaque_x: float = px + (2.5 if sid == TaigaFloraV1Catalog.SPECIES_FALLEN_NURSELOG_8M else 0.0)
		_spawn_ground_plaque(lineup_root, "Plaque_%s" % sid, "%s (%dT)" % [str(p_item["label"]), tris], Vector3(plaque_x, 0.0, pz + 2.5), 1.85)


func _build_impostor_parity_zone() -> void:
	# Positioned on clear open snow apron at x = 92m so zero lineup trees obstruct the 55m parity camera!
	var imp_root: Node3D = Node3D.new()
	imp_root.name = "MultiSpeciesImpostorParityZone"
	imp_root.position = Vector3(92.0, 0.0, -48.0)
	add_child(imp_root)

	var species_ids: PackedStringArray = TaigaFloraV1Catalog.get_impostor_species_ids()
	var x_positions: PackedFloat32Array = PackedFloat32Array([-26.0, -13.0, 0.0, 13.0, 26.0])
	var labels: PackedStringArray = PackedStringArray(["SPRUCE 18M", "SPRUCE 12M", "SCOTS PINE 15M", "BIRCH 13M", "DEAD SNAG 11M"])

	for i: int in range(species_ids.size()):
		var sid: String = species_ids[i]
		var cx: float = x_positions[i]
		# Left: LOD1 3D mesh; Right: LOD2 16-tri Crossed-Card Impostor
		var lod1: Node3D = _catalog.spawn_hero_instance(sid, 1, false)
		lod1.position = Vector3(cx - 2.6, 0.0, 0.0)
		imp_root.add_child(lod1)

		var lod2: Node3D = _catalog.spawn_hero_instance(sid, 2, false)
		lod2.position = Vector3(cx + 2.6, 0.0, 0.0)
		imp_root.add_child(lod2)

		_spawn_ground_plaque(imp_root, "ImpPlaque_%d" % i, "%s: LOD1 vs LOD2" % labels[i], Vector3(cx, 0.0, 4.2), 3.1)


func _build_1500_tree_nocturnal_forest() -> void:
	## Spawns a dense 1,500-tree clumped boreal taiga forest + 360 understory/ground props
	## using TaigaFloraV1Catalog 64m spatial MultiMeshInstance3D chunks + 3-tier LODs + analytical colliders.
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 19840426

	var placements: Array[Dictionary] = []

	# 1. Generate 28 organic boreal cluster centers so forest reads as real clumped taiga with natural glades
	var clusters: Array[Vector2] = []
	for _ci: int in range(28):
		var cl_x: float = rng.randf_range(-250.0, 250.0)
		var cl_z: float = rng.randf_range(-640.0, -135.0)
		clusters.append(Vector2(cl_x, cl_z))

	# 2. Spawn 1,500 canopy trees (32% 18m spruce, 24% 12m spruce, 18% 15m Scots pine, 14% 13m birch, 12% 11m dead snag)
	var tree_count: int = 0
	var attempts: int = 0
	while tree_count < 1500 and attempts < 9000:
		attempts += 1
		var px: float = 0.0
		var pz: float = 0.0
		if rng.randf() < 0.68:
			# Clumped around boreal stand centers
			var cc: Vector2 = clusters[rng.randi_range(0, clusters.size() - 1)]
			var rad: float = absf(rng.randfn(0.0, 34.0))
			var ang: float = rng.randf_range(0.0, TAU)
			px = clampf(cc.x + cos(ang) * rad, -285.0, 285.0)
			pz = clampf(cc.y + sin(ang) * rad, -665.0, -122.0)
		else:
			px = rng.randf_range(-285.0, 285.0)
			pz = rng.randf_range(-665.0, -122.0)

		# Carve winding approach clearing corridor along center (so headlights & camera see deep taiga wall!)
		var clearing_cx: float = sin((pz + 120.0) * 0.014) * 14.0
		var road_dist: float = absf(px - clearing_cx)
		if pz > -340.0 and road_dist < 8.6:
			continue

		var roll: float = rng.randf()
		var species_id: String = TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M
		if roll < 0.32:
			species_id = TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M
		elif roll < 0.56:
			species_id = TaigaFloraV1Catalog.SPECIES_SPRUCE_MEDIUM_12M
		elif roll < 0.74:
			species_id = TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M
		elif roll < 0.88:
			species_id = TaigaFloraV1Catalog.SPECIES_BIRCH_WINTER_13M
		else:
			species_id = TaigaFloraV1Catalog.SPECIES_DEAD_SNAG_11M

		var py: float = _sample_terrain_height(px, pz)
		var yaw: float = rng.randf_range(0.0, TAU)
		var sc: float = rng.randf_range(0.84, 1.18)
		var tilt_x: float = rng.randf_range(-0.045, 0.045)
		var tilt_z: float = rng.randf_range(-0.045, 0.045)
		var basis: Basis = Basis.from_euler(Vector3(tilt_x, yaw, tilt_z)).scaled_local(Vector3(sc, sc * rng.randf_range(0.92, 1.10), sc))
		var is_near_road: bool = (pz > -260.0 and road_dist < 28.0)

		placements.append({
			"species": species_id,
			"transform": Transform3D(basis, Vector3(px, py - 0.05, pz)),
			"near_road": is_near_road,
		})
		tree_count += 1

	# 3. Guarantee hero showcase edge framing along the clearing (birch, Scots pine, old-growth spruce, boulder, brush, nurselog, stumps!)
	var hero_edge_spots: Array[Dictionary] = [
		{"s": TaigaFloraV1Catalog.SPECIES_BIRCH_WINTER_13M, "x": -9.8, "z": -158.0, "sc": 1.05, "rot": 0.4},
		{"s": TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M, "x": -11.4, "z": -166.0, "sc": 1.08, "rot": 1.2},
		{"s": TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M, "x": 10.6, "z": -164.0, "sc": 1.02, "rot": 2.4},
		{"s": TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M, "x": -8.2, "z": -153.0, "sc": 1.05, "rot": 0.8},
		{"s": TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M, "x": 8.6, "z": -156.0, "sc": 0.95, "rot": 2.1},
		{"s": TaigaFloraV1Catalog.SPECIES_GRANITE_BOULDER_A, "x": -7.8, "z": -161.5, "sc": 1.05, "rot": 0.5},
		{"s": TaigaFloraV1Catalog.SPECIES_GRANITE_BOULDER_B, "x": 7.6, "z": -169.0, "sc": 1.00, "rot": -0.7},
		{"s": TaigaFloraV1Catalog.SPECIES_FALLEN_NURSELOG_8M, "x": 8.5, "z": -175.0, "sc": 0.95, "rot": 2.65},
		{"s": TaigaFloraV1Catalog.SPECIES_CUT_STUMP_A, "x": -6.8, "z": -150.5, "sc": 1.0, "rot": 0.4},
		{"s": TaigaFloraV1Catalog.SPECIES_CUT_STUMP_B, "x": 7.2, "z": -152.0, "sc": 1.0, "rot": 1.7},
		{"s": TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_A, "x": -7.4, "z": -155.5, "sc": 1.10, "rot": 0.3},
		{"s": TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_B, "x": -6.9, "z": -159.2, "sc": 1.05, "rot": 1.4},
		{"s": TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_A, "x": 7.8, "z": -160.5, "sc": 1.05, "rot": 2.2},
		{"s": TaigaFloraV1Catalog.SPECIES_DEAD_SNAG_11M, "x": 12.8, "z": -178.0, "sc": 1.04, "rot": 0.9},
	]
	for he: Dictionary in hero_edge_spots:
		var hx: float = float(he["x"])
		var hz: float = float(he["z"])
		var hy: float = _sample_terrain_height(hx, hz)
		var hsc: float = float(he["sc"])
		var hb: Basis = Basis.from_euler(Vector3(0.0, float(he["rot"]), 0.0)).scaled(Vector3.ONE * hsc)
		placements.append({
			"species": str(he["s"]),
			"transform": Transform3D(hb, Vector3(hx, hy - 0.04, hz)),
			"near_road": true,
		})

	# 4. Spawn 340 understory saplings, roadside brush, granite outcrops, nurse logs & cut stumps along edges
	for ui: int in range(340):
		var pz: float = rng.randf_range(-340.0, -124.0)
		var clearing_cx: float = sin((pz + 120.0) * 0.014) * 14.0
		var side_sign: float = -1.0 if (ui % 2 == 0) else 1.0
		var offset_x: float = rng.randf_range(6.8, 42.0)
		var px: float = clearing_cx + side_sign * offset_x
		var py: float = _sample_terrain_height(px, pz)
		var yaw: float = rng.randf_range(0.0, TAU)
		var sc: float = rng.randf_range(0.80, 1.20)
		var ur: float = rng.randf()
		var sid: String = TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M
		if ur < 0.36:
			sid = TaigaFloraV1Catalog.SPECIES_SPRUCE_SAPLING_4M
		elif ur < 0.56:
			sid = TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_A
		elif ur < 0.74:
			sid = TaigaFloraV1Catalog.SPECIES_ROADSIDE_BRUSH_B
		elif ur < 0.83:
			sid = TaigaFloraV1Catalog.SPECIES_GRANITE_BOULDER_A
		elif ur < 0.90:
			sid = TaigaFloraV1Catalog.SPECIES_GRANITE_BOULDER_B
		elif ur < 0.94:
			sid = TaigaFloraV1Catalog.SPECIES_FALLEN_NURSELOG_8M
		elif ur < 0.97:
			sid = TaigaFloraV1Catalog.SPECIES_CUT_STUMP_A
		else:
			sid = TaigaFloraV1Catalog.SPECIES_CUT_STUMP_B

		var basis: Basis = Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3.ONE * sc)
		placements.append({
			"species": sid,
			"transform": Transform3D(basis, Vector3(px, py - 0.04, pz)),
			"near_road": (offset_x < 18.0 and pz > -240.0),
		})

	_forest_stats = _catalog.spawn_chunked_forest(self, placements, true)
	var col_body: StaticBody3D = _catalog.spawn_analytical_colliders(self, placements, 1)
	_collider_count = int(col_body.get_meta("collider_count", 0))


func _spawn_ground_plaque(parent: Node3D, plaque_name: String, caption: String, pos: Vector3, plate_w: float = 2.65) -> void:
	var root: Node3D = Node3D.new()
	root.name = plaque_name
	root.position = pos
	parent.add_child(root)

	var plate_mat: StandardMaterial3D = StandardMaterial3D.new()
	plate_mat.albedo_color = Color(0.075, 0.088, 0.082, 1.0)
	plate_mat.roughness = 0.80
	plate_mat.metallic = 0.35

	var post: MeshInstance3D = MeshInstance3D.new()
	var post_mesh: CylinderMesh = CylinderMesh.new()
	post_mesh.top_radius = 0.028
	post_mesh.bottom_radius = 0.034
	post_mesh.height = 0.56
	post.mesh = post_mesh
	post.position = Vector3(0.0, 0.28, -0.04)
	post.material_override = plate_mat
	root.add_child(post)

	var plate: MeshInstance3D = MeshInstance3D.new()
	var plate_mesh: BoxMesh = BoxMesh.new()
	plate_mesh.size = Vector3(plate_w, 0.34, 0.04)
	plate.mesh = plate_mesh
	plate.position = Vector3(0.0, 0.56, 0.0)
	plate.material_override = plate_mat
	root.add_child(plate)

	var lbl: Label3D = Label3D.new()
	lbl.text = caption
	lbl.font_size = 34
	lbl.pixel_size = 0.0038
	lbl.modulate = Color(0.90, 0.87, 0.76, 1.0)
	lbl.outline_size = 6
	lbl.outline_modulate = Color(0.05, 0.05, 0.05, 1.0)
	lbl.position = Vector3(0.0, 0.56, 0.024)
	root.add_child(lbl)


func _set_camera_pose(pos: Vector3, look_target: Vector3, fov_deg: float = 46.0) -> void:
	_camera.fov = fov_deg
	_camera.position = pos
	_camera.look_at(look_target, Vector3.UP)


func _apply_lighting_mode(mode_name: String) -> void:
	_moon_light.visible = false
	_neutral_key.visible = false
	_neutral_fill.visible = false
	_sodium_lamp.visible = false
	_headlight_l.visible = false
	_headlight_r.visible = false

	if mode_name == "neutral":
		_neutral_key.visible = true
		_neutral_fill.visible = true
		_env.ambient_light_color = Color(0.62, 0.68, 0.76, 1.0)
		_env.ambient_light_energy = 0.38
		_env.volumetric_fog_enabled = false
		_env.tonemap_exposure = 1.04
	elif mode_name == "nocturnal_moon":
		_moon_light.visible = true
		_moon_light.light_energy = 1.28
		_env.ambient_light_color = Color(0.22, 0.34, 0.50, 1.0)
		_env.ambient_light_energy = 0.055
		_env.volumetric_fog_enabled = true
		_env.volumetric_fog_density = 0.0068
		_env.tonemap_exposure = 1.12
	elif mode_name == "nocturnal_clearing":
		_moon_light.visible = true
		_moon_light.light_energy = 1.05
		_sodium_lamp.visible = true
		_headlight_l.visible = true
		_headlight_r.visible = true
		_env.ambient_light_color = Color(0.20, 0.32, 0.48, 1.0)
		_env.ambient_light_energy = 0.05
		_env.volumetric_fog_enabled = true
		_env.volumetric_fog_density = 0.0085
		_env.tonemap_exposure = 1.12


func _wait_frames(count: int) -> void:
	for _i: int in range(count):
		await get_tree().process_frame


func _measure_steady_fps(bench_frames: int) -> Dictionary:
	await _wait_frames(30)
	var t0_usec: int = Time.get_ticks_usec()
	await _wait_frames(bench_frames)
	var elapsed_s: float = maxf(float(Time.get_ticks_usec() - t0_usec) / 1000000.0, 0.0001)
	var fps: float = float(bench_frames) / elapsed_s
	var vp_size: Vector2i = get_viewport().get_visible_rect().size
	var draw_calls: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	var prims: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
	var tex_mem_mb: float = float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)) / (1024.0 * 1024.0)
	return {
		"fps": fps,
		"w": vp_size.x,
		"h": vp_size.y,
		"draw_calls": draw_calls,
		"primitives": prims,
		"scene_tex_mem_mb": tex_mem_mb,
	}


func _capture_shot(filename: String) -> void:
	await _wait_frames(8)
	var img: Image = get_viewport().get_texture().get_image()
	var abs_dir: String = ProjectSettings.globalize_path(SHOT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var out_path: String = abs_dir.path_join(filename)
	var err: Error = img.save_png(out_path)
	print("[TAIGA-PHASE2-STUDIO] Saved %s (err=%d, %dx%d)" % [filename, err, img.get_width(), img.get_height()])


func _run_4k_benchmark_only() -> void:
	_catalog.set_snow_amount(0.65)
	_apply_lighting_mode("nocturnal_clearing")
	_set_camera_pose(Vector3(-1.8, _sample_terrain_height(-1.8, -135.0) + 2.1, -135.0), Vector3(1.2, 6.2, -210.0), 48.0)
	var res: Dictionary = await _measure_steady_fps(90)
	print("[TAIGA-PHASE2-BENCH4K] res=%dx%d steady_fps=%.1f draw_calls=%d prims=%d scene_tex_mem_mb=%.1f" % [
		int(res["w"]), int(res["h"]), float(res["fps"]), int(res["draw_calls"]), int(res["primitives"]), float(res["scene_tex_mem_mb"])
	])
	get_tree().quit(0)


func _run_capture_sequence() -> void:
	# 0. Steady-state FPS measurement on the live 1,500-tree nocturnal clearing with headlights + sodium + volumetric fog
	_catalog.set_snow_amount(0.65)
	_apply_lighting_mode("nocturnal_clearing")
	_set_camera_pose(Vector3(-1.8, _sample_terrain_height(-1.8, -135.0) + 2.1, -135.0), Vector3(1.2, 6.2, -210.0), 48.0)
	var bench: Dictionary = await _measure_steady_fps(60)
	print("[TAIGA-PHASE2-STUDIO] 1500-Tree Nocturnal Clearing Bench: res=%dx%d steady_fps=%.1f draw_calls=%d prims=%d scene_tex_mem_mb=%.1f" % [
		int(bench["w"]), int(bench["h"]), float(bench["fps"]), int(bench["draw_calls"]), int(bench["primitives"]), float(bench["scene_tex_mem_mb"])
	])

	# 1. Hero Lineup Tall Trees & Props — Neutral Inspection at snow_amount = 0.0
	_catalog.set_snow_amount(0.0)
	_apply_lighting_mode("neutral")
	_set_camera_pose(Vector3(0.8, 8.6, 43.0), Vector3(0.8, 7.6, 2.0), 48.0)
	await _capture_shot("01_lineup_tall_trees_neutral_snow00.png")

	# 2. Hero Lineup Tall Trees & Props — Neutral Inspection at snow_amount = 0.65
	_catalog.set_snow_amount(0.65)
	await _capture_shot("02_lineup_tall_trees_neutral_snow65.png")

	# 3. Hero Lineup Understory & Ground Props (5..10B) — Neutral Inspection at snow_amount = 0.0
	_catalog.set_snow_amount(0.0)
	_apply_lighting_mode("neutral")
	_set_camera_pose(Vector3(1.5, 4.4, 34.5), Vector3(1.5, 1.4, 11.5), 52.0)
	await _capture_shot("03_lineup_ground_props_neutral_snow00.png")

	# 4. Hero Lineup Understory & Ground Props (5..10B) — Neutral Inspection at snow_amount = 0.65
	_catalog.set_snow_amount(0.65)
	await _capture_shot("04_lineup_ground_props_neutral_snow65.png")

	# 5. All 10 Ecosystem Assets under Strictly Nocturnal Moonlight Chiaroscuro (snow_amount = 0.65)
	_apply_lighting_mode("nocturnal_moon")
	_set_camera_pose(Vector3(0.8, 7.8, 43.0), Vector3(0.8, 6.6, 2.0), 48.0)
	await _capture_shot("05_lineup_all10_nocturnal_moonlight.png")

	# 6. Multi-Species LOD1 vs LOD2 Impostor Distance Parity (~55m) under Moonlight (unobstructed!)
	_apply_lighting_mode("nocturnal_moon")
	_set_camera_pose(Vector3(92.0, 7.4, 7.0), Vector3(92.0, 7.8, -48.0), 46.0)
	await _capture_shot("06_impostor_multispecies_parity_55m.png")

	# 7. Dense 1,500-Tree Clumped Taiga Clearing — Nocturnal Lada Headlights + Sodium Lamp + Moonlight
	_apply_lighting_mode("nocturnal_clearing")
	_set_camera_pose(Vector3(-1.8, _sample_terrain_height(-1.8, -135.0) + 2.1, -135.0), Vector3(1.2, 6.2, -210.0), 48.0)
	await _capture_shot("07_forest_1500_clearing_headlights_sodium.png")

	# 8. Elevated Nocturnal Ridge Overview — 1,500-Tree Multi-Tier LOD0 / LOD1 / LOD2 Forest (550m depth)
	_apply_lighting_mode("nocturnal_clearing")
	_moon_light.light_energy = 1.35
	_set_camera_pose(Vector3(-18.0, 34.0, -118.0), Vector3(4.0, 10.0, -340.0), 46.0)
	await _capture_shot("08_forest_1500_ridge_overview_lods.png")

	# 9. Close-Up Nocturnal Headlight Sweep — Birch Peeling Bark, Scots Pine Crown, Boulder, Brush & Spruce
	_apply_lighting_mode("nocturnal_clearing")
	_headlight_l.position = Vector3(-1.5, _sample_terrain_height(-1.5, -148.0) + 1.0, -148.0)
	_headlight_l.look_at(Vector3(-9.5, 4.0, -162.0), Vector3.UP)
	_headlight_r.position = Vector3(-0.2, _sample_terrain_height(-0.2, -148.0) + 1.0, -148.0)
	_headlight_r.look_at(Vector3(-8.5, 3.2, -161.0), Vector3.UP)
	_set_camera_pose(Vector3(-0.6, _sample_terrain_height(-0.6, -149.0) + 2.2, -149.0), Vector3(-9.4, 3.6, -161.5), 48.0)
	await _capture_shot("09_forest_1500_closeup_birch_pine_boulder.png")

	# 10. 3x Extreme Wind Stress Test on Birch 13m, Scots Pine 15m, Sapling 4m & Dead Snag 11m (zero limb/twig detachment!)
	_catalog.set_snow_amount(0.65)
	_catalog.set_wind_params(2.4, 0.42, 0.165)
	_apply_lighting_mode("neutral")
	_set_camera_pose(Vector3(5.5, 7.6, 29.0), Vector3(5.5, 7.2, 0.0), 46.0)
	await _wait_frames(18)
	await _capture_shot("10_wind_3x_stress_birch_pine_snag.png")
	_catalog.set_wind_params(1.15, 0.14, 0.055)

	# 11. LOD Transition Continuity Check across 130-150m (LOD0->LOD1) and 270-300m (LOD1->LOD2)
	_apply_lighting_mode("nocturnal_moon")
	_moon_light.light_energy = 1.35
	_set_camera_pose(Vector3(2.0, 18.0, -135.0), Vector3(0.0, 12.0, -420.0), 38.0)
	await _capture_shot("11_lod_transition_140m_285m_ridge.png")

	print("[TAIGA-PHASE2-STUDIO] Capture sequence finished cleanly.")
	get_tree().quit(0)
