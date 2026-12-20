class_name TurbineHallLightingRig
extends RefCounted

## Extracted lighting & dynamic facility-MW rig for TurbineHallScene (Godot 4.7 Forward+).
## Preserves 100% static GDScript typing and zero-leak cleanup invariants.

const PATH_GODRAY_SHADER: String = "res://shared/shaders/clerestory_godray_shaft.gdshader"


static func compute_failing_ballast_factor(t: float) -> float:
	# Gentle 50Hz AC warmth ripple + restrained starter sag (never strobes like broken geometry)
	var buzz_50hz: float = 0.5 + 0.5 * sin(t * TAU * 50.0)
	var saw_a: float = fmod(t * 0.29, 1.0)
	var dip_a: float = smoothstep(0.0, 0.08, saw_a) * (1.0 - smoothstep(0.08, 0.24, saw_a))
	var dip_depth: float = clampf(dip_a * 0.36, 0.0, 0.36)
	return clampf((1.0 - 0.03 * buzz_50hz) * (1.0 - dip_depth), 0.58, 1.0)


static func update_dynamic_facility_lighting(scene: TurbineHallScene, delta: float) -> void:
	var flicker: float = 1.0
	if GameState.facility_mw <= 0.5:
		flicker = 0.0
	elif GameState.facility_mw < 25.0:
		var brownout: float = 1.0 - (GameState.facility_mw / 25.0)
		var wave: float = 0.5 + 0.5 * sin(scene._time_acc * 34.0) * cos(scene._time_acc * 17.5)
		flicker = lerpf(1.0, 0.20 + 0.80 * wave, brownout)

	var sodium_scale: float = scene._facility_flicker_intensity * flicker
	var cur_elev_floor: int = scene.elevator.get_loaded_upper_floor() if scene.elevator != null else -1
	var scale_dirty: bool = absf(sodium_scale - scene._last_sodium_scale) > 0.0005 or cur_elev_floor != scene._last_elev_floor_for_power
	var th_vis: bool = bool(scene._b1_zone_visible.get("turbine", true))
	var ap_vis: bool = bool(scene._b1_zone_visible.get("approach", true))
	var rh_vis: bool = bool(scene._b1_zone_visible.get("reactor", true))
	var nh_vis: bool = bool(scene._b1_zone_visible.get("north", true))

	if scale_dirty:
		scene._last_sodium_scale = sodium_scale
		scene._last_elev_floor_for_power = cur_elev_floor
		for entry: Dictionary in scene._facility_lights:
			var light_node: Light3D = entry["light"] as Light3D
			if is_instance_valid(light_node):
				light_node.light_energy = float(entry["base"]) * sodium_scale
			if entry.has("mat"):
				var f_mat: StandardMaterial3D = entry["mat"] as StandardMaterial3D
				if f_mat != null:
					f_mat.emission_energy_multiplier = float(entry.get("base_em", 2.4)) * sodium_scale
		if is_instance_valid(scene.tripod_lamp):
			scene.tripod_lamp.set_power_scale(sodium_scale * 1.95)
		if scene.elevator != null and scene.elevator.has_method("apply_facility_power_scale"):
			scene.elevator.call("apply_facility_power_scale", sodium_scale)
		if scene.stairwell != null and scene.stairwell.has_method("apply_facility_power_scale"):
			scene.stairwell.call("apply_facility_power_scale", sodium_scale)
		if scene._highbay_globe_mat != null:
			scene._highbay_globe_mat.emission_energy_multiplier = scene._flickering_bulb_base_emission * sodium_scale
		if is_instance_valid(scene.hall_probe):
			scene.hall_probe.ambient_color_energy = lerpf(0.020, 0.40, clampf(sodium_scale, 0.0, 1.0))
		if is_instance_valid(scene.wet_aisle_probe):
			scene.wet_aisle_probe.ambient_color_energy = lerpf(0.018, 0.28, clampf(sodium_scale, 0.0, 1.0))
		if scene.reactor_hall != null and is_instance_valid(scene.reactor_hall):
			var ew_probe: ReflectionProbe = scene.reactor_hall.get_east_wing_reflection_probe()
			if is_instance_valid(ew_probe):
				ew_probe.ambient_color_energy = lerpf(0.018, 0.30, clampf(sodium_scale, 0.0, 1.0))
			var ew_bulb_mat: StandardMaterial3D = scene.reactor_hall.get_east_wing_pendant_bulb_material()
			if ew_bulb_mat != null:
				ew_bulb_mat.emission_energy_multiplier = 3.2 * sodium_scale

	if (ap_vis or scale_dirty) and not scene._corridor_flicker_rig.is_empty():
		var c_spot: SpotLight3D = scene._corridor_flicker_rig.get("spot") as SpotLight3D
		var c_bounce: OmniLight3D = scene._corridor_flicker_rig.get("bounce") as OmniLight3D
		var c_mat: StandardMaterial3D = scene._corridor_flicker_rig.get("mat") as StandardMaterial3D
		var c_bal: float = compute_failing_ballast_factor(scene._time_acc + float(scene._corridor_flicker_rig.get("phase", 1.73)))
		if is_instance_valid(c_spot):
			c_spot.light_energy = float(scene._corridor_flicker_rig.get("base", 24.0)) * sodium_scale * c_bal
		if is_instance_valid(c_bounce):
			c_bounce.light_energy = float(scene._corridor_flicker_rig.get("bounce_base", 0.72)) * sodium_scale * c_bal
		if c_mat != null:
			c_mat.emission_energy_multiplier = float(scene._corridor_flicker_rig.get("base_em", 2.4)) * sodium_scale * c_bal

	if scene.exterior_compound != null and scene.exterior_compound.visible:
		scene.exterior_compound.update_power_and_alarm(GameState.facility_mw, GameState.is_redline(), delta)

	# Keep sump-trench fog strictly unlit/non-emissive so zero glowing blue smudge appears on the aisle floor
	var sump_em_scale: float = clampf(sodium_scale, 0.0, 1.0)
	if absf(sump_em_scale - scene._last_sump_em_scale) > 0.005:
		scene._last_sump_em_scale = sump_em_scale
		for smat: ShaderMaterial in scene._sump_fog_materials:
			if smat != null:
				smat.set_shader_parameter("fog_emission", Color(0.0, 0.0, 0.0, 1.0))

	# Subtle 50Hz failing-ballast flicker on rear РСП high-bay fixture index 7 + catwalk fluorescents
	if th_vis or scale_dirty:
		var ballast_mult: float = compute_failing_ballast_factor(scene._time_acc)
		if is_instance_valid(scene._flickering_highbay_spot):
			scene._flickering_highbay_spot.light_energy = 96.0 * sodium_scale * ballast_mult
		if is_instance_valid(scene._flickering_highbay_halo):
			scene._flickering_highbay_halo.light_energy = 4.6 * sodium_scale * ballast_mult
		if is_instance_valid(scene._flickering_lamp_bulb):
			var bulb_mat: StandardMaterial3D = scene._flickering_lamp_bulb.material_override as StandardMaterial3D
			if bulb_mat != null:
				bulb_mat.emission_energy_multiplier = scene._flickering_bulb_base_emission * sodium_scale * ballast_mult

		# Sickly mercury-green caged catwalk fluorescents (with realistic dying-starter flicker on marked tubes!)
		for fl_rig: Dictionary in scene._catwalk_fl_rigs:
			var fl_spot: SpotLight3D = fl_rig["spot"] as SpotLight3D
			var fl_mat: StandardMaterial3D = fl_rig["mat"] as StandardMaterial3D
			var fl_mult: float = 1.0
			if bool(fl_rig["flickers"]):
				fl_mult = compute_failing_ballast_factor(scene._time_acc + float(fl_rig["phase"]))
			elif not scale_dirty:
				continue
			if is_instance_valid(fl_spot):
				fl_spot.light_energy = float(fl_rig["base"]) * sodium_scale * fl_mult
			if fl_mat != null:
				fl_mat.emission_energy_multiplier = 1.45 * sodium_scale * fl_mult

	# Surgical crimson beacon omni lights + physical rotating parabolic reflector sweep + Ceiling Emergency Klaxons!
	var is_alert_redline: bool = GameState.is_redline() or GameState.get_alert_level() >= Sector84Types.AlertLevel.REDLINE
	var alert_i: int = 1 if is_alert_redline else 0
	var alert_dirty: bool = alert_i != scene._last_alert_redline
	if alert_dirty:
		scene._last_alert_redline = alert_i
	var redline_boost: float = 2.85 if is_alert_redline else 1.0
	var sweep_boost: float = 2.60 if is_alert_redline else 1.0
	var rotor_speed: float = 6.2 if is_alert_redline else 3.2
	if th_vis:
		for r_idx: int in range(scene._stanchion_rotors.size()):
			var r_node: Node3D = scene._stanchion_rotors[r_idx]
			if is_instance_valid(r_node):
				r_node.rotation.y += delta * rotor_speed * (1.0 if (r_idx % 2 == 0) else -0.88)

	if th_vis or alert_dirty:
		for sw_entry: Dictionary in scene._beacon_sweep_spots:
			var sw_spot: SpotLight3D = sw_entry.get("spot") as SpotLight3D
			if is_instance_valid(sw_spot):
				sw_spot.light_energy = float(sw_entry.get("base", 6.5)) * sweep_boost

		for k_idx: int in range(scene._klaxon_rotors.size()):
			var k_entry: Dictionary = scene._klaxon_rotors[k_idx]
			var k_pivot: Node3D = k_entry.get("pivot") as Node3D
			var k_a: SpotLight3D = k_entry.get("spot_a") as SpotLight3D
			var k_b: SpotLight3D = k_entry.get("spot_b") as SpotLight3D
			var k_omni: OmniLight3D = k_entry.get("omni") as OmniLight3D
			var k_mat: StandardMaterial3D = k_entry.get("mat") as StandardMaterial3D
			if is_alert_redline and is_instance_valid(k_pivot):
				k_pivot.rotation.y += delta * 7.8 * (1.0 if k_idx % 2 == 0 else -1.0)
			if not alert_dirty:
				continue
			var klaxon_e: float = 125.0 if is_alert_redline else 0.0
			if is_instance_valid(k_a):
				k_a.light_energy = klaxon_e
				k_a.visible = is_alert_redline
			if is_instance_valid(k_b):
				k_b.light_energy = klaxon_e
				k_b.visible = is_alert_redline
			if is_instance_valid(k_omni):
				k_omni.light_energy = 14.0 if is_alert_redline else 0.0
				k_omni.visible = is_alert_redline
			if k_mat != null:
				k_mat.emission_energy_multiplier = 4.2 if is_alert_redline else 0.15

	if th_vis or rh_vis or nh_vis or alert_dirty:
		for idx: int in range(scene._beacon_lights.size()):
			var b: OmniLight3D = scene._beacon_lights[idx]
			if not is_instance_valid(b) or not b.is_visible_in_tree():
				continue
			var base_e: float = 1.65
			if b.name.begins_with("AirlockBeacon"):
				base_e = 1.85
			elif b.name == "TurbineBeaconLight_0" or b.name == "TurbineBeaconLight_1":
				base_e = 1.95
			var pulse: float = 0.88 + 0.12 * sin(scene._time_acc * 4.8 + float(idx) * 1.4)
			b.light_energy = base_e * redline_boost * pulse

	if scene.reactor_hall != null and rh_vis:
		var chatter: float = 0.85 if GameState.is_redline() else clampf((GameState.core_temp - 550.0) / 400.0, 0.0, 1.0)
		scene.reactor_hall.set_redline_chatter(chatter)


static func build_hall_lighting_rig(scene: TurbineHallScene) -> void:
	if scene.hall_shell == null or scene.dynamic_lights_root == null:
		return

	scene._facility_lights.clear()
	scene._corridor_flicker_rig.clear()
	scene._beacon_lights.clear()
	scene._stanchion_rotors.clear()
	scene._beacon_sweep_spots.clear()
	scene._klaxon_rotors.clear()
	scene._catwalk_fl_rigs.clear()
	scene._catwalk_sconce_entries.clear()
	scene._highbay_globe_mat = scene.hall_shell.get_highbay_globe_material() if scene.hall_shell.has_method("get_highbay_globe_material") else null
	if scene.hall_shell.has_method("get_facility_lights"):
		for sh_entry: Dictionary in scene.hall_shell.get_facility_lights():
			var sh_node: Light3D = sh_entry.get("node") as Light3D
			if sh_node != null:
				scene._register_facility_light(sh_node, float(sh_entry.get("base", 7.5)))
	if scene.vestibule_light != null:
		scene.vestibule_light.light_color = Color("#eda962")
		scene.vestibule_light.light_energy = 3.6
		scene.vestibule_light.omni_range = 6.5
		scene.vestibule_light.omni_attenuation = 1.75
	scene._register_facility_light(scene.vestibule_light, 3.6)
	if scene.bulkhead_rim_spot != null:
		scene.bulkhead_rim_spot.light_color = Color("#eda962")
		scene.bulkhead_rim_spot.spot_range = 9.5
		scene.bulkhead_rim_spot.spot_angle = 44.0
		scene.bulkhead_rim_spot.spot_attenuation = 1.75
		scene.bulkhead_rim_spot.light_energy = 18.0
	scene._register_facility_light(scene.bulkhead_rim_spot, 18.0)
	if scene.valve_accent_spot != null:
		scene.valve_accent_spot.visible = false
		scene.valve_accent_spot.light_energy = 0.0
	if scene.approach_hallway != null:
		const HALLWAY_DARK_COMP: float = 2.60
		for cl_entry: Dictionary in scene.approach_hallway.get_facility_lights():
			var comp_entry: Dictionary = cl_entry.duplicate()
			comp_entry["base"] = float(comp_entry.get("base", 0.0)) * HALLWAY_DARK_COMP
			scene._facility_lights.append(comp_entry)
		var raw_flicker: Dictionary = scene.approach_hallway.get_flicker_rig()
		if not raw_flicker.is_empty():
			scene._corridor_flicker_rig = raw_flicker.duplicate()
			scene._corridor_flicker_rig["base"] = float(scene._corridor_flicker_rig.get("base", 15.0)) * HALLWAY_DARK_COMP
			scene._corridor_flicker_rig["bounce_base"] = float(scene._corridor_flicker_rig.get("bounce_base", 0.45)) * HALLWAY_DARK_COMP
	if scene.north_hallway != null:
		for nh_entry: Dictionary in scene.north_hallway.get_facility_lights():
			scene._facility_lights.append(nh_entry)
		for nb: OmniLight3D in scene.north_hallway.get_beacon_lights():
			scene._beacon_lights.append(nb)
	if scene.reactor_hall != null:
		for rl_entry: Dictionary in scene.reactor_hall.get_facility_lights():
			scene._facility_lights.append(rl_entry)
		for rb: OmniLight3D in scene.reactor_hall.get_beacon_lights():
			scene._beacon_lights.append(rb)
	if scene.elevator != null:
		for el_entry: Dictionary in scene.elevator.get_facility_lights():
			scene._facility_lights.append(el_entry)
	if scene.spare_parts_workshop != null:
		for ws_entry: Dictionary in scene.spare_parts_workshop.get_facility_lights():
			scene._facility_lights.append(ws_entry)

	# 1. Surgical Crimson Turbine Safety Beacons
	var beacons: Array[Vector3] = scene.hall_shell.get_beacon_positions()
	for i: int in range(beacons.size()):
		var b_light: OmniLight3D = OmniLight3D.new()
		b_light.name = "TurbineBeaconLight_%d" % i
		b_light.position = beacons[i]
		b_light.light_color = Sector84Types.COLOR_ALARM_RED
		b_light.light_energy = 1.95 if i < 2 else 1.65
		b_light.omni_range = 3.8
		b_light.omni_attenuation = 2.35
		b_light.light_specular = 2.2
		b_light.light_volumetric_fog_energy = 0.0 if i == 2 else 0.38
		b_light.shadow_enabled = false
		_apply_light_distance_fade(b_light, 42.0, 10.0)
		scene.dynamic_lights_root.add_child(b_light)
		scene._beacon_lights.append(b_light)

	scene._stanchion_rotors = scene.hall_shell.get_stanchion_beacon_rotors()
	for r_idx: int in [0, 1, 3]:
		if r_idx >= scene._stanchion_rotors.size():
			continue
		var rotor: Node3D = scene._stanchion_rotors[r_idx]
		if not is_instance_valid(rotor):
			continue
		var sweep: SpotLight3D = SpotLight3D.new()
		sweep.name = "StanchionBeaconSweep_%d" % r_idx
		sweep.light_color = Sector84Types.COLOR_ALARM_RED
		var base_sw: float = 8.5 if r_idx == 3 else 5.5
		sweep.light_energy = base_sw
		sweep.spot_range = 12.0
		sweep.spot_angle = 24.0 if r_idx == 3 else 20.0
		sweep.spot_attenuation = 1.65
		sweep.light_specular = 2.0
		sweep.light_volumetric_fog_energy = 0.45
		sweep.shadow_enabled = false
		sweep.rotation_degrees = Vector3(18.0 if r_idx == 3 else 9.0, 0.0, 0.0)
		_apply_light_distance_fade(sweep, 42.0, 10.0)
		rotor.add_child(sweep)
		scene._beacon_sweep_spots.append({"spot": sweep, "base": base_sw})

	# 1B. Twin Ceiling Emergency Redline Klaxon Rotors
	var klaxon_mount_zs: Array[float] = [10.5, -6.5]
	for k_i: int in range(klaxon_mount_zs.size()):
		var kz: float = klaxon_mount_zs[k_i]
		var k_mount: Node3D = Node3D.new()
		k_mount.name = "CeilingEmergencyKlaxon_%d" % k_i
		k_mount.position = Vector3(0.0, 11.68, kz)
		scene.dynamic_lights_root.add_child(k_mount)
		var k_lens_mat: StandardMaterial3D = StandardMaterial3D.new()
		k_lens_mat.albedo_color = Color("#4a0909")
		k_lens_mat.roughness = 0.20
		k_lens_mat.emission_enabled = true
		k_lens_mat.emission = Sector84Types.COLOR_ALARM_RED
		k_lens_mat.emission_energy_multiplier = 0.15
		var k_dome: MeshInstance3D = MeshInstance3D.new()
		var k_cm: CylinderMesh = CylinderMesh.new()
		k_cm.top_radius = 0.14
		k_cm.bottom_radius = 0.17
		k_cm.height = 0.28
		k_cm.radial_segments = 16
		k_dome.mesh = k_cm
		k_dome.material_override = k_lens_mat
		k_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		k_mount.add_child(k_dome)
		var k_omni: OmniLight3D = OmniLight3D.new()
		k_omni.name = "KlaxonCoreOmni"
		k_omni.position = Vector3(0.0, -0.18, 0.0)
		k_omni.light_color = Sector84Types.COLOR_ALARM_RED
		k_omni.light_energy = 0.0
		k_omni.visible = false
		k_omni.omni_range = 11.5
		k_omni.omni_attenuation = 1.40
		k_omni.light_volumetric_fog_energy = 0.30
		k_omni.shadow_enabled = false
		_apply_light_distance_fade(k_omni, 42.0, 10.0)
		k_mount.add_child(k_omni)
		var k_pivot: Node3D = Node3D.new()
		k_pivot.name = "KlaxonRotorPivot"
		k_pivot.position = Vector3(0.0, -0.06, 0.0)
		k_pivot.rotation_degrees = Vector3(0.0, 38.0 if k_i == 0 else -125.0, 0.0)
		k_mount.add_child(k_pivot)
		var k_spots: Array[SpotLight3D] = []
		for side_deg: float in [0.0, 180.0]:
			var ks: SpotLight3D = SpotLight3D.new()
			ks.name = "KlaxonSweepBeam_%d" % int(side_deg)
			ks.light_color = Sector84Types.COLOR_ALARM_RED
			ks.light_energy = 0.0
			ks.visible = false
			ks.spot_range = 26.0
			ks.spot_angle = 44.0
			ks.spot_attenuation = 1.30
			ks.light_volumetric_fog_energy = 0.85
			ks.shadow_enabled = false
			ks.rotation_degrees = Vector3(-24.0, side_deg, 0.0)
			_apply_light_distance_fade(ks, 42.0, 10.0)
			k_pivot.add_child(ks)
			k_spots.append(ks)
		scene._klaxon_rotors.append({
			"pivot": k_pivot,
			"spot_a": k_spots[0],
			"spot_b": k_spots[1],
			"omni": k_omni,
			"mat": k_lens_mat,
		})

	# 2. East Clerestory Window-Mullion Gobo Volumetric Shafts
	scene._godray_materials.clear()
	scene._fog_materials.clear()
	scene._sump_fog_materials.clear()
	for occ: OccluderInstance3D in scene._b1_occluders:
		if is_instance_valid(occ):
			occ.occluder = null
	scene._b1_occluders.clear()
	scene._b1_zone_nodes.clear()
	scene._b1_zone_visible.clear()
	scene._facility_occluders_root = null
	scene._catwalk_sconce_entries.clear()
	scene._catwalk_fl_rigs.clear()
	scene._fuse_carry_ctrl = null
	scene._inventory_ctrl = null
	scene._world_items_root = null
	scene._fuse_debug_menu = null
	var clerestories: Array[Vector3] = scene.hall_shell.get_clerestory_centers()
	var godray_sh: Shader = load(PATH_GODRAY_SHADER) as Shader
	var gobo_tex: Texture2D = Sector84Volumetrics.load_clerestory_gobo()
	var louver_gobo: Texture2D = Sector84Volumetrics.load_louver_fluorescent_gobo()
	var highbay_gobo: Texture2D = Sector84Volumetrics.load_highbay_cage_gobo()
	var desk_ies_gobo: Texture2D = Sector84Volumetrics.load_desk_lamp_ies_gobo()
	var shared_shaft_mesh: ArrayMesh = _build_godray_frustum_mesh(2.45, 1.55, 4.20, 2.75, 18.0, 28)
	var twilight_specs: Array[Array] = [
		[2, Vector3(1.8, 3.2, 6.4), 104.0, 9.2, true, 0.048, false],
		[4, Vector3(-0.6, 3.0, -3.8), 110.0, 9.6, false, 0.048, false],
		[6, Vector3(0.4, 3.2, -20.2), 84.0, 7.6, false, 0.042, false],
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
		ray_spot.spot_range = 19.5
		ray_spot.spot_angle = 34.0
		ray_spot.spot_attenuation = 1.55
		ray_spot.light_specular = 1.25
		ray_spot.light_volumetric_fog_energy = float(tspec[3])
		if gobo_tex != null:
			ray_spot.light_projector = gobo_tex
		ray_spot.shadow_enabled = bool(tspec[4])
		if ray_spot.shadow_enabled:
			ray_spot.shadow_caster_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
			ray_spot.light_size = 0.0
			ray_spot.shadow_blur = 0.0
		ray_spot.shadow_bias = 0.05
		_apply_light_distance_fade(ray_spot, 58.0, 12.0, 48.0 if bool(tspec[4]) else -1.0)
		scene.dynamic_lights_root.add_child(ray_spot)

		var shaft_dir: Vector3 = (ray_target - ray_origin).normalized()
		if bool(tspec[6]):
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
			scene.dynamic_lights_root.add_child(fog_vol)
			scene._fog_materials.append(fog_mat)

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
			scene._godray_materials.append(ray_mat)

			var shaft_mi: MeshInstance3D = MeshInstance3D.new()
			shaft_mi.name = "ClerestoryCrepuscularShaft_%d" % bay_i
			shaft_mi.mesh = shared_shaft_mesh
			shaft_mi.material_override = ray_mat
			shaft_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			shaft_mi.look_at_from_position(cpos + Vector3(0.40, 0.0, 0.0), ray_target, Vector3.UP)
			scene.dynamic_lights_root.add_child(shaft_mi)

	# 2A. Floor-Drain Sump Vapor
	var sump_specs: Array[Array] = [
		["SumpTrenchFog_EastAisle", Vector3(5.80, 0.275, 4.50), Vector3(1.65, 0.55, 28.0), Vector3(0.32, 0.16, 0.12)],
		["SumpTrenchFog_EntryCross", Vector3(0.0, 0.275, 22.40), Vector3(11.4, 0.55, 1.65), Vector3(0.20, 0.16, 0.32)],
	]
	for sspec: Array in sump_specs:
		var s_fog: FogVolume = FogVolume.new()
		s_fog.name = str(sspec[0])
		s_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
		s_fog.position = sspec[1] as Vector3
		s_fog.size = sspec[2] as Vector3
		var s_mat: ShaderMaterial = Sector84Volumetrics.create_fog_shader_material(
			Color("#5a666e"),
			0.016,
			Vector3(0.26, 0.42, 0.22),
			Vector3(0.52, 0.76, 0.44),
			Vector3(-0.180, 0.105, -0.260),
			Vector3(0.145, 0.072, 0.220),
			sspec[3] as Vector3,
			0.12,
			0.45,
			1.45,
			0.0,
			0.02,
			1.35,
			Color(0.0, 0.0, 0.0, 1.0)
		)
		s_mat.set_shader_parameter("noise_low", 0.34)
		s_mat.set_shader_parameter("noise_high", 0.82)
		s_fog.material = s_mat
		scene.dynamic_lights_root.add_child(s_fog)
		scene._fog_materials.append(s_mat)
		scene._sump_fog_materials.append(s_mat)

	# 2B. Cool Steel-Blue Architectural Rim & Vault Fills
	var rim_specs: Array[Array] = [
		["MoonlightCraneUndersideRim", Vector3(11.0, 8.60, 17.5), Vector3(-4.0, 12.6, 5.5), 72.0, 32.0, 44.0, false],
		["MoonlightTrussUndersideRim", Vector3(11.0, 8.60, 2.0), Vector3(-4.0, 12.6, -11.5), 68.0, 32.0, 44.0, false],
		["CathedralTrussVaultSpot_S", Vector3(-10.5, 7.60, 20.5), Vector3(1.5, 13.0, 4.0), 96.0, 30.0, 44.0, true],
		["CathedralTrussVaultSpot_N", Vector3(-10.5, 7.60, -2.0), Vector3(1.5, 13.0, -18.0), 92.0, 30.0, 44.0, true],
		["WestAisleCoolFill_S", Vector3(-4.8, 3.85, 16.5), Vector3(-9.4, 1.15, 11.2), 62.0, 13.5, 48.0, true],
		["WestAisleCoolFill_N", Vector3(-4.8, 3.85, -4.5), Vector3(-9.4, 1.15, -9.0), 56.0, 13.5, 48.0, true],
		["EastGalleryCoolFill_M", Vector3(5.4, 4.20, 6.5), Vector3(9.4, 1.65, -2.0), 52.0, 13.5, 46.0, true],
	]
	for rspec: Array in rim_specs:
		var rim_spot: SpotLight3D = SpotLight3D.new()
		rim_spot.name = str(rspec[0])
		rim_spot.position = rspec[1] as Vector3
		rim_spot.look_at_from_position(rim_spot.position, rspec[2] as Vector3, Vector3.UP)
		rim_spot.light_color = Color("#6f9ec4")
		var rim_e: float = float(rspec[3])
		rim_spot.light_energy = rim_e
		rim_spot.spot_range = float(rspec[4])
		rim_spot.spot_angle = float(rspec[5])
		rim_spot.spot_attenuation = 1.15
		rim_spot.light_specular = 0.15 if bool(rspec[6]) else 0.45
		rim_spot.light_volumetric_fog_energy = 0.0
		rim_spot.shadow_enabled = false
		_apply_light_distance_fade(rim_spot, 52.0, 10.0)
		scene.dynamic_lights_root.add_child(rim_spot)
		if bool(rspec[6]):
			scene._register_facility_light(rim_spot, rim_e)

	# 2C. Tight Subdued Side-Catwalk Fluorescents
	var fl_fixtures: Array[Dictionary] = scene.hall_shell.get_catwalk_fluorescent_fixtures()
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
		fl_spot.light_energy = scene._catwalk_fl_energy_cur
		fl_spot.spot_range = 8.5
		fl_spot.spot_angle = 36.0
		fl_spot.spot_attenuation = 1.75
		fl_spot.light_specular = 0.35
		fl_spot.light_volumetric_fog_energy = 0.0
		if louver_gobo != null:
			fl_spot.light_projector = louver_gobo
		fl_spot.shadow_enabled = false
		_apply_light_distance_fade(fl_spot, 42.0, 10.0)
		scene.dynamic_lights_root.add_child(fl_spot)
		scene._catwalk_fl_rigs.append({
			"spot": fl_spot,
			"base": scene._catwalk_fl_energy_cur,
			"flickers": bool(fdata["flickers"]),
			"mat": fl_mat_ref,
			"phase": float(fdata["phase"]),
		})

	# 2D. Warm Dim Overhead Catwalk Sconces
	var catwalk_sconces: Array[Dictionary] = scene.hall_shell.get_catwalk_overhead_sconces()
	var registered_sconce_mat: bool = false
	for si: int in range(catwalk_sconces.size()):
		var sc_data: Dictionary = catwalk_sconces[si]
		if not bool(sc_data.get("lit", false)) or (si < 12 and (si % 3 != 0)):
			continue
		var sc_spot: SpotLight3D = SpotLight3D.new()
		sc_spot.name = "CatwalkWarmSconceSpot_%02d" % si
		sc_spot.position = sc_data["pos"] as Vector3
		sc_spot.look_at_from_position(sc_spot.position, sc_data["target"] as Vector3, Vector3.UP)
		sc_spot.light_color = Color("#ffaa50")
		sc_spot.light_energy = scene._catwalk_sconce_energy_cur * 1.15
		sc_spot.spot_range = 5.4
		sc_spot.spot_angle = 56.0
		sc_spot.spot_attenuation = 1.40
		sc_spot.light_specular = scene._catwalk_sconce_spec_cur
		sc_spot.light_volumetric_fog_energy = 0.0
		sc_spot.shadow_enabled = false
		_apply_light_distance_fade(sc_spot, 16.0, 5.0)
		scene.dynamic_lights_root.add_child(sc_spot)

		var sc_entry: Dictionary = {"light": sc_spot, "base": scene._catwalk_sconce_energy_cur}
		if not registered_sconce_mat:
			var sc_mat: StandardMaterial3D = sc_data.get("mat") as StandardMaterial3D
			if sc_mat != null:
				sc_entry["mat"] = sc_mat
				sc_entry["base_em"] = 2.65
				registered_sconce_mat = true
		scene._facility_lights.append(sc_entry)
		scene._catwalk_sconce_entries.append(sc_entry)

	# 3. 10 Soviet РСП High-Bay Bell Fixtures
	scene._flickering_highbay_spot = null
	scene._flickering_highbay_halo = null
	scene._flickering_lamp_bulb = scene.hall_shell.get_flickering_lamp_bulb()
	if is_instance_valid(scene._flickering_lamp_bulb):
		var flicker_mat: StandardMaterial3D = scene._flickering_lamp_bulb.material_override as StandardMaterial3D
		if flicker_mat != null:
			scene._flickering_bulb_base_emission = flicker_mat.emission_energy_multiplier

	var dead_globe_mat: StandardMaterial3D = StandardMaterial3D.new()
	dead_globe_mat.albedo_color = Color("#15181a")
	dead_globe_mat.emission_enabled = false
	dead_globe_mat.roughness = 0.56

	var dead_indices: Array[int] = [0, 3, 9]
	var dim_indices: Array[int] = [2, 6]
	var lamps: Array[Vector3] = scene.hall_shell.get_highbay_lamp_positions()
	for i: int in range(lamps.size()):
		if i in dead_indices:
			var dead_globe: MeshInstance3D = scene.hall_shell.get_node_or_null("HighBayCagedLamps/RSPHighBay_%02d/FrostedGlobe" % i) as MeshInstance3D
			if dead_globe != null:
				dead_globe.material_override = dead_globe_mat
			continue

		var is_dim_bell: bool = (i in dim_indices)
		var spot: SpotLight3D = SpotLight3D.new()
		spot.name = "HighBaySodiumSpot_%d" % i
		spot.position = lamps[i] - Vector3(0.0, 0.16, 0.0)
		spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		spot.light_color = Color("#ffaa50") if is_dim_bell else Color("#ff9836")
		var spot_energy: float = (36.0 if is_dim_bell else 96.0)
		spot.light_energy = spot_energy
		spot.spot_range = 11.2 if is_dim_bell else 11.4
		spot.spot_angle = 36.0 if is_dim_bell else 40.0
		spot.spot_attenuation = 1.60 if is_dim_bell else 1.70
		spot.light_specular = 1.10 if is_dim_bell else 1.35
		spot.light_volumetric_fog_energy = 0.90 if (i == 1 or i == 4) else 0.0
		if highbay_gobo != null and not is_dim_bell:
			spot.light_projector = highbay_gobo
		spot.shadow_enabled = false
		_apply_light_distance_fade(spot, 48.0, 10.0)
		scene.dynamic_lights_root.add_child(spot)
		scene._register_facility_light(spot, spot_energy)
		if i == 7:
			scene._flickering_highbay_spot = spot

		if i == 1 or i == 7:
			var halo: OmniLight3D = OmniLight3D.new()
			halo.name = "HighBayWarmHalo_%d" % i
			halo.position = lamps[i] + Vector3(0.0, 0.16, 0.0)
			halo.light_color = Color("#ffaa50")
			halo.light_energy = 4.6
			halo.omni_range = 6.2
			halo.omni_attenuation = 1.55
			halo.light_specular = 1.20
			halo.light_volumetric_fog_energy = 0.0
			halo.shadow_enabled = false
			_apply_light_distance_fade(halo, 34.0, 8.0)
			scene.dynamic_lights_root.add_child(halo)
			scene._register_facility_light(halo, 4.6)
			if i == 7:
				scene._flickering_highbay_halo = halo

	# 4. Warm Sodium Work-Zone Pool over PTN-1 Skid & Mechanic's Cart
	var ptn1_work_spot: SpotLight3D = SpotLight3D.new()
	ptn1_work_spot.name = "PTN1WorkZoneSodiumSpot"
	ptn1_work_spot.position = Vector3(6.65, 5.35, 11.95)
	ptn1_work_spot.look_at_from_position(ptn1_work_spot.position, Vector3(8.15, 1.30, 8.65), Vector3.UP)
	ptn1_work_spot.light_color = Color("#ff9836")
	ptn1_work_spot.light_energy = 84.0
	ptn1_work_spot.spot_range = 11.5
	ptn1_work_spot.spot_angle = 44.0
	ptn1_work_spot.spot_attenuation = 1.65
	ptn1_work_spot.light_specular = 1.75
	ptn1_work_spot.light_volumetric_fog_energy = 0.70
	ptn1_work_spot.shadow_enabled = false
	_apply_light_distance_fade(ptn1_work_spot, 42.0, 10.0)
	scene.dynamic_lights_root.add_child(ptn1_work_spot)
	scene._register_facility_light(ptn1_work_spot, 84.0)

	# 4B. Tight Steep Warm Sodium Hero Cone on K-500 Front Exciter Dome
	var exciter_spot: SpotLight3D = SpotLight3D.new()
	exciter_spot.name = "K500ExciterHeroSpot"
	exciter_spot.position = Vector3(-0.6, 8.2, 13.8)
	exciter_spot.look_at_from_position(exciter_spot.position, Vector3(0.0, 2.30, 11.8), Vector3.UP)
	exciter_spot.light_color = Color("#ff9836")
	exciter_spot.light_energy = 86.0
	exciter_spot.spot_range = 13.5
	exciter_spot.spot_angle = 34.0
	exciter_spot.spot_attenuation = 1.75
	exciter_spot.light_specular = 1.55
	exciter_spot.light_volumetric_fog_energy = 0.85
	if desk_ies_gobo != null:
		exciter_spot.light_projector = desk_ies_gobo
	exciter_spot.shadow_enabled = false
	_apply_light_distance_fade(exciter_spot, 42.0, 10.0)
	scene.dynamic_lights_root.add_child(exciter_spot)
	scene._register_facility_light(exciter_spot, 86.0)

	# 5. Tight SpotLight3D Wall Bounce Fill over the 6kV HV Switchgear Bay
	var hv_spot: SpotLight3D = SpotLight3D.new()
	hv_spot.name = "HVSwitchgearBayBounceSpot"
	hv_spot.position = Vector3(8.8, 3.25, 16.65)
	hv_spot.look_at_from_position(hv_spot.position, Vector3(11.8, 1.55, 16.65), Vector3.UP)
	hv_spot.light_color = Color("#f0b46e")
	hv_spot.light_energy = 7.2
	hv_spot.spot_range = 6.8
	hv_spot.spot_angle = 54.0
	hv_spot.spot_attenuation = 1.45
	hv_spot.light_volumetric_fog_energy = 0.0
	hv_spot.light_cull_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	hv_spot.shadow_enabled = false
	_apply_light_distance_fade(hv_spot, 36.0, 10.0)
	scene.dynamic_lights_root.add_child(hv_spot)
	scene._register_facility_light(hv_spot, 7.2)

	# 6. Gentle SpotLight3D Fill on the 128-Part Fire Station Board Bay
	var fs_spot: SpotLight3D = SpotLight3D.new()
	fs_spot.name = "FireStationBoardBounceSpot"
	fs_spot.position = Vector3(8.95, 2.85, 19.00)
	fs_spot.look_at_from_position(fs_spot.position, Vector3(10.94, 1.65, 19.00), Vector3.UP)
	fs_spot.light_color = Color("#f0b46e")
	fs_spot.light_energy = 8.4
	fs_spot.spot_range = 5.8
	fs_spot.spot_angle = 48.0
	fs_spot.spot_attenuation = 1.45
	fs_spot.light_volumetric_fog_energy = 0.0
	fs_spot.light_cull_mask = Sector84Volumetrics.NON_PARTICLE_SHADOW_CASTER_MASK
	fs_spot.shadow_enabled = false
	_apply_light_distance_fade(fs_spot, 36.0, 10.0)
	scene.dynamic_lights_root.add_child(fs_spot)
	scene._register_facility_light(fs_spot, 8.4)

	# 6B. Warm Tungsten Entry Apron Hero Pool
	var entry_apron_spot: SpotLight3D = SpotLight3D.new()
	entry_apron_spot.name = "EntryApronHeroSpot"
	entry_apron_spot.position = Vector3(0.0, 7.80, 22.00)
	entry_apron_spot.look_at_from_position(entry_apron_spot.position, Vector3(0.0, 0.50, 17.60), Vector3.UP)
	entry_apron_spot.light_color = Color("#ff9e3b")
	entry_apron_spot.light_energy = 48.0
	entry_apron_spot.spot_range = 14.0
	entry_apron_spot.spot_angle = 46.0
	entry_apron_spot.spot_attenuation = 1.55
	entry_apron_spot.light_specular = 1.45
	entry_apron_spot.light_volumetric_fog_energy = 0.0
	entry_apron_spot.shadow_enabled = false
	_apply_light_distance_fade(entry_apron_spot, 38.0, 10.0)
	scene.dynamic_lights_root.add_child(entry_apron_spot)
	scene._register_facility_light(entry_apron_spot, 48.0)

	# 7. West Aisle Work Pools
	var west_desk_spot: SpotLight3D = SpotLight3D.new()
	west_desk_spot.name = "WestForemanDeskLampSpot"
	west_desk_spot.position = Vector3(-8.78, 1.42, 18.02)
	west_desk_spot.look_at_from_position(west_desk_spot.position, Vector3(-9.30, 0.72, 18.55), Vector3.UP)
	west_desk_spot.light_color = Color("#ff9e3b")
	west_desk_spot.light_energy = 5.4
	west_desk_spot.spot_range = 7.4
	west_desk_spot.spot_angle = 76.0
	west_desk_spot.spot_attenuation = 1.55
	west_desk_spot.light_volumetric_fog_energy = 0.0
	west_desk_spot.shadow_enabled = false
	_apply_light_distance_fade(west_desk_spot, 36.0, 10.0)
	scene.dynamic_lights_root.add_child(west_desk_spot)
	scene._register_facility_light(west_desk_spot, 5.4)

	var west_pump_spot: SpotLight3D = SpotLight3D.new()
	west_pump_spot.name = "WestPumpSkid1WorkSpot"
	west_pump_spot.position = Vector3(-6.20, 5.20, 11.20)
	west_pump_spot.look_at_from_position(west_pump_spot.position, Vector3(-8.65, 1.15, 8.40), Vector3.UP)
	west_pump_spot.light_color = Color("#ff9836")
	west_pump_spot.light_energy = 112.0
	west_pump_spot.spot_range = 12.0
	west_pump_spot.spot_angle = 44.0
	west_pump_spot.spot_attenuation = 1.45
	west_pump_spot.light_specular = 1.55
	west_pump_spot.light_volumetric_fog_energy = 0.85
	if desk_ies_gobo != null:
		west_pump_spot.light_projector = desk_ies_gobo
	west_pump_spot.shadow_enabled = false
	_apply_light_distance_fade(west_pump_spot, 42.0, 10.0)
	scene.dynamic_lights_root.add_child(west_pump_spot)
	scene._register_facility_light(west_pump_spot, 112.0)

	var west_tarp_spot: SpotLight3D = SpotLight3D.new()
	west_tarp_spot.name = "WestTarpPalletAccentSpot"
	west_tarp_spot.position = Vector3(-5.80, 5.10, 16.00)
	west_tarp_spot.look_at_from_position(west_tarp_spot.position, Vector3(-9.00, 0.90, 16.00), Vector3.UP)
	west_tarp_spot.light_color = Color("#ff9e3b")
	west_tarp_spot.light_energy = 50.0
	west_tarp_spot.spot_range = 11.5
	west_tarp_spot.spot_angle = 38.0
	west_tarp_spot.spot_attenuation = 1.65
	west_tarp_spot.light_volumetric_fog_energy = 0.0
	west_tarp_spot.shadow_enabled = false
	_apply_light_distance_fade(west_tarp_spot, 42.0, 10.0)
	scene.dynamic_lights_root.add_child(west_tarp_spot)
	scene._register_facility_light(west_tarp_spot, 50.0)


static func _apply_light_distance_fade(light: Light3D, _begin_m: float, _length_m: float, _shadow_m: float = -1.0) -> void:
	light.distance_fade_enabled = false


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
