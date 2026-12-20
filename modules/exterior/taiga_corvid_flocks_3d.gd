@tool
class_name TaigaCorvidFlocks3D
extends Node3D

## GPU-Instanced Winter Corvid (Rook / Hooded Crow) Flocks for Sector 84 Taiga.
## Uses ONE unified ~312-tri solid .glb mesh + 3 MultiMeshInstance3D batches (3 draw calls total):
##   1. High Wheeling Canopy / Cooling-Tower Flock (20 birds, Y=28..48m, moon/sodium silhouette, Redline agitated)
##   2. One-Time Iconic Setpiece Roost (20 birds at a signature bend; snow puff + crow burst; spent once triggered)
##   3. Re-Armable Roadside Roost Network (6 pine crowns >= 95m apart sharing 1 pooled 16-bird MultiMeshInstance3D;
##      leaving >120m and returning rolls a 30% chance to re-arm, gated by shared 32s cooldown).

const PATH_CORVID_GLB: String = "res://assets/models/exterior/taiga_corvid_unified.glb"
const PATH_CORVID_SHADER: String = "res://modules/exterior/shaders/taiga_corvid_flap.gdshader"

const SKY_FLOCK_COUNT: int = 20
const SETPIECE_FLOCK_COUNT: int = 20
const REARM_FLOCK_COUNT: int = 16
const MAX_REARM_ROOSTS: int = 6

const TRIGGER_DIST_NORMAL_M: float = 38.0
const TRIGGER_DIST_LOUD_M: float = 55.0
const REARM_AWAY_DIST_M: float = 120.0
const REARM_RETURN_DIST_M: float = 115.0
const REARM_CHANCE: float = 0.30
const SHARED_REARM_COOLDOWN_S: float = 32.0
const ROOST_FLIGHT_DURATION_S: float = 7.6

const SKY_CENTER: Vector3 = Vector3(-215.0, 38.0, -48.0)

var _road_ref: ForestApproachRoad3D = null
var _immersion_ref: TaigaImmersionRig3D = null
var _corvid_mesh: Mesh = null
var _corvid_mat: ShaderMaterial = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

# 1. High Wheeling Sky Flock
var _sky_mmi: MultiMeshInstance3D = null
var _sky_mm: MultiMesh = null
var _sky_birds: Array[Dictionary] = []

# 2. One-Time Iconic Setpiece Flock
var _setpiece_mmi: MultiMeshInstance3D = null
var _setpiece_mm: MultiMesh = null
var _setpiece_crown_pos: Vector3 = Vector3.ZERO
var _setpiece_road_fwd: Vector3 = Vector3.RIGHT
var _setpiece_armed: bool = false
var _setpiece_spent: bool = false
var _setpiece_active: bool = false
var _setpiece_timer: float = 0.0
var _setpiece_birds: Array[Dictionary] = []

# 3. Pooled Re-Armable Roadside Roost Network
var _rearm_mmi: MultiMeshInstance3D = null
var _rearm_mm: MultiMesh = null
var _rearm_sites: Array[Dictionary] = []
var _rearm_active: bool = false
var _rearm_timer: float = 0.0
var _rearm_cooldown: float = 0.0
var _rearm_low_swoop: bool = false
var _rearm_birds: Array[Dictionary] = []

var _anim_time: float = 0.0
var _setpiece_flush_count: int = 0
var _rearm_flush_count: int = 0


func setup_and_build(
	road: ForestApproachRoad3D,
	immersion_rig: TaigaImmersionRig3D,
	roadside_crowns: Array[Vector3]
) -> void:
	_cleanup_resources()
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	_road_ref = road
	_immersion_ref = immersion_rig
	_rng.seed = 1984091

	_corvid_mesh = _load_corvid_mesh()
	if _corvid_mesh == null:
		return

	_corvid_mat = ShaderMaterial.new()
	if ResourceLoader.exists(PATH_CORVID_SHADER):
		_corvid_mat.shader = load(PATH_CORVID_SHADER) as Shader

	_build_sky_flock()
	_pick_roost_sites(roadside_crowns)
	_build_setpiece_flock()
	_build_rearm_flock()


func _exit_tree() -> void:
	_cleanup_resources()


func _cleanup_resources() -> void:
	_sky_mmi = null
	_sky_mm = null
	_sky_birds.clear()
	_setpiece_mmi = null
	_setpiece_mm = null
	_setpiece_birds.clear()
	_rearm_mmi = null
	_rearm_mm = null
	_rearm_birds.clear()
	_rearm_sites.clear()
	_corvid_mat = null
	_corvid_mesh = null
	_road_ref = null
	_immersion_ref = null


func update_runtime(
	cam_pos: Vector3,
	env_blend: float,
	is_alert: bool,
	delta: float,
	lada: Lada2106Vehicle3D = null,
	exterior: ExteriorCompound3D = null
) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	var outdoor_on: bool = env_blend >= 0.08
	if _sky_mmi != null:
		_sky_mmi.visible = outdoor_on
	if not outdoor_on:
		return

	_anim_time += delta
	_rearm_cooldown = maxf(0.0, _rearm_cooldown - delta)

	_step_sky_flock(delta, is_alert)

	# Determine trigger origin & loudness (Lada horn or loud engine rev extends flush range)
	var trigger_pos: Vector3 = cam_pos
	var loud_input: bool = false
	if is_instance_valid(lada):
		var snap: Dictionary = lada.get_snow_interaction_snapshot()
		var horn_on: bool = bool(snap.get("horn", false))
		var rpm: float = float(snap.get("rpm", 0.0))
		var thr: float = float(snap.get("throttle", 0.0))
		var boost_on: bool = bool(snap.get("boost", false))
		if bool(lada.is_driven()):
			trigger_pos = snap.get("pos", cam_pos) as Vector3
		loud_input = horn_on or boost_on or (rpm >= 2600.0 and thr >= 0.72)

	var trigger_r: float = TRIGGER_DIST_LOUD_M if loud_input else TRIGGER_DIST_NORMAL_M

	# Check One-Time Setpiece Roost trigger (horizontal XZ distance so tall pine crowns trigger reliably at 38m/55m!)
	if _setpiece_armed and not _setpiece_spent and not _setpiece_active:
		var d_sp_xz: float = Vector2(trigger_pos.x - _setpiece_crown_pos.x, trigger_pos.z - _setpiece_crown_pos.z).length()
		if d_sp_xz <= trigger_r:
			_launch_setpiece_flock(trigger_pos, exterior)

	if _setpiece_active:
		_step_roost_flight(_setpiece_mm, _setpiece_birds, delta, true)

	# Update Re-Armable Roost Network (only when pool isn't currently mid-flight)
	if not _rearm_active:
		var any_armed: bool = false
		for site: Dictionary in _rearm_sites:
			var sp: Vector3 = site["pos"] as Vector3
			var dist_xz: float = Vector2(trigger_pos.x - sp.x, trigger_pos.z - sp.z).length()
			if bool(site["armed"]):
				any_armed = true
				if dist_xz <= trigger_r:
					site["armed"] = false
					site["was_away"] = false
					_rearm_cooldown = SHARED_REARM_COOLDOWN_S
					_launch_rearm_flock(sp, trigger_pos, site["fwd"] as Vector3, exterior)
					break
			else:
				if dist_xz > REARM_AWAY_DIST_M:
					site["was_away"] = true
				elif bool(site["was_away"]) and dist_xz <= REARM_RETURN_DIST_M and _rearm_cooldown <= 0.0:
					site["was_away"] = false
					if not any_armed and _rng.randf() < REARM_CHANCE:
						site["armed"] = true
						any_armed = true
	else:
		_step_roost_flight(_rearm_mm, _rearm_birds, delta, false)


func trigger_crow_flush_near(origin_pos: Vector3, exterior: ExteriorCompound3D = null) -> Vector3:
	# If the iconic setpiece is armed and close, flush it first for maximum drama.
	if _setpiece_armed and not _setpiece_spent and not _setpiece_active:
		if _setpiece_crown_pos.distance_to(origin_pos) <= 65.0:
			_launch_setpiece_flock(origin_pos, exterior)
			return _setpiece_crown_pos

	var launch_pos: Vector3 = origin_pos + Vector3(-16.0, 11.0, -10.0)
	var launch_fwd: Vector3 = Vector3.RIGHT
	var best_d2: float = 1.0e12
	for site: Dictionary in _rearm_sites:
		var p: Vector3 = site["pos"] as Vector3
		var d2: float = p.distance_squared_to(origin_pos)
		if d2 < best_d2 and d2 >= 36.0:
			best_d2 = d2
			launch_pos = p
			launch_fwd = site["fwd"] as Vector3
			if best_d2 <= 65.0 * 65.0:
				site["armed"] = false
				site["was_away"] = false
	_rearm_cooldown = SHARED_REARM_COOLDOWN_S
	_launch_rearm_flock(launch_pos, origin_pos, launch_fwd, exterior)
	return launch_pos


func trigger_panic_flush_near(origin_pos: Vector3, max_dist: float, exterior: ExteriorCompound3D = null) -> bool:
	## Called by the Tier 3 Red-Eyed Horror bang to violently scatter nearby armed roosts into the sky.
	var did_flush: bool = false
	var max_d2: float = max_dist * max_dist
	if _setpiece_armed and not _setpiece_spent and not _setpiece_active:
		if _setpiece_crown_pos.distance_squared_to(origin_pos) <= max_d2:
			_launch_setpiece_flock(origin_pos, exterior)
			did_flush = true
	if not _rearm_active:
		for site: Dictionary in _rearm_sites:
			var p: Vector3 = site["pos"] as Vector3
			if bool(site["armed"]) and p.distance_squared_to(origin_pos) <= max_d2:
				site["armed"] = false
				site["was_away"] = false
				_launch_rearm_flock(p, origin_pos, site["fwd"] as Vector3, exterior)
				did_flush = true
				break
	if not did_flush and not _rearm_active:
		# Always scatter a startled panic wave from the nearest pine crown even if no roost rolled armed
		trigger_crow_flush_near(origin_pos, exterior)
		did_flush = true
	return did_flush


func is_any_roost_active() -> bool:
	return _setpiece_active or _rearm_active


func is_setpiece_spent() -> bool:
	return _setpiece_spent


func qa_reset_setpiece() -> void:
	_setpiece_spent = false
	_setpiece_armed = (_setpiece_crown_pos != Vector3.ZERO)
	_setpiece_active = false
	_setpiece_timer = 0.0
	if _setpiece_mmi != null:
		_setpiece_mmi.visible = false
	_setpiece_flush_count = 0


func qa_get_setpiece_crown_pos() -> Vector3:
	return _setpiece_crown_pos


func qa_force_arm_nearest_roost(world_pos: Vector3) -> Vector3:
	var best_idx: int = -1
	var best_d2: float = 1.0e12
	for i: int in range(_rearm_sites.size()):
		var p: Vector3 = _rearm_sites[i]["pos"] as Vector3
		var d2: float = p.distance_squared_to(world_pos)
		if d2 < best_d2:
			best_d2 = d2
			best_idx = i
	if best_idx < 0:
		return Vector3.ZERO
	_rearm_active = false
	_rearm_cooldown = 0.0
	if _rearm_mmi != null:
		_rearm_mmi.visible = false
	for i: int in range(_rearm_sites.size()):
		_rearm_sites[i]["armed"] = (i == best_idx)
		_rearm_sites[i]["was_away"] = false
	return _rearm_sites[best_idx]["pos"] as Vector3


func qa_trigger_flush_at(
	crown_pos: Vector3,
	scare_origin: Vector3,
	road_fwd: Vector3,
	exterior: ExteriorCompound3D = null,
	low_swoop: bool = false
) -> void:
	_rearm_low_swoop = low_swoop
	_rearm_active = false
	_rearm_cooldown = 0.0
	_launch_rearm_flock(crown_pos, scare_origin, road_fwd, exterior)
	if low_swoop:
		var road_right: Vector3 = road_fwd.cross(Vector3.UP).normalized()
		var base_dir: Vector3 = (road_right * 0.84 + road_fwd * 0.54).normalized()
		for i: int in range(_rearm_birds.size()):
			var b: Dictionary = _rearm_birds[i]
			var dir_xz: Vector3 = base_dir.rotated(Vector3.UP, _rng.randf_range(-0.34, 0.34)).normalized()
			var spd: float = _rng.randf_range(9.5, 13.5)
			b["pos"] = crown_pos + Vector3(
				_rng.randf_range(-2.2, 2.2),
				_rng.randf_range(-0.6, 1.1),
				_rng.randf_range(-2.2, 2.2)
			)
			b["vel"] = Vector3(dir_xz.x * spd, _rng.randf_range(0.5, 1.8), dir_xz.z * spd)
			b["bank_target"] = dir_xz
			b["scale"] = _rng.randf_range(1.25, 1.50)
			b["delay"] = _rng.randf_range(0.0, 0.28)


func qa_get_sky_flock_center() -> Vector3:
	return SKY_CENTER


func get_stats() -> Dictionary:
	var armed_n: int = 0
	for site: Dictionary in _rearm_sites:
		if bool(site["armed"]):
			armed_n += 1
	return {
		"sky_birds": _sky_birds.size(),
		"setpiece_birds": _setpiece_birds.size(),
		"setpiece_armed": _setpiece_armed,
		"setpiece_spent": _setpiece_spent,
		"setpiece_flushes": _setpiece_flush_count,
		"rearm_sites": _rearm_sites.size(),
		"rearm_armed": armed_n,
		"rearm_flushes": _rearm_flush_count,
		"rearm_active": _rearm_active,
	}


func _build_sky_flock() -> void:
	_sky_mm = MultiMesh.new()
	_sky_mm.transform_format = MultiMesh.TRANSFORM_3D
	_sky_mm.use_custom_data = true
	_sky_mm.mesh = _corvid_mesh
	_sky_mm.instance_count = SKY_FLOCK_COUNT

	_sky_mmi = MultiMeshInstance3D.new()
	_sky_mmi.name = "TaigaCorvidSkyFlock"
	_sky_mmi.multimesh = _sky_mm
	_sky_mmi.material_override = _corvid_mat
	_sky_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sky_mmi.custom_aabb = AABB(SKY_CENTER - Vector3(140.0, 40.0, 140.0), Vector3(280.0, 80.0, 280.0))
	add_child(_sky_mmi)

	_sky_birds.clear()
	for i: int in range(SKY_FLOCK_COUNT):
		var angle: float = _rng.randf_range(0.0, TAU)
		var rad: float = _rng.randf_range(34.0, 78.0)
		var alt: float = _rng.randf_range(-10.0, 10.0)
		var speed_rad: float = _rng.randf_range(0.11, 0.19) * (1.0 if i % 2 == 0 else 1.0)
		var phase: float = _rng.randf_range(0.0, TAU)
		var hz: float = _rng.randf_range(4.2, 5.8)
		var shade: float = _rng.randf()
		var scale_v: float = _rng.randf_range(1.15, 1.55)
		_sky_birds.append({
			"angle": angle,
			"rad": rad,
			"alt": alt,
			"alt_wobble": _rng.randf_range(0.0, TAU),
			"speed": speed_rad,
			"phase": phase,
			"hz": hz,
			"shade": shade,
			"scale": scale_v,
			"cycle_t": _rng.randf_range(0.0, 3.5),
			"flap_amp": 1.0,
		})
		_sky_mm.set_instance_custom_data(i, Color(phase, hz, 1.0, shade))
	_step_sky_flock(0.016, false)


func _step_sky_flock(delta: float, is_alert: bool) -> void:
	if _sky_mm == null:
		return
	var speed_mult: float = 1.65 if is_alert else 1.0
	var rad_mult: float = 0.72 if is_alert else 1.0
	for i: int in range(_sky_birds.size()):
		var b: Dictionary = _sky_birds[i]
		var ang: float = float(b["angle"]) + float(b["speed"]) * speed_mult * delta
		b["angle"] = ang
		var rad_cur: float = float(b["rad"]) * rad_mult
		var wob: float = sin(_anim_time * 0.45 + float(b["alt_wobble"])) * 2.2
		var pos: Vector3 = SKY_CENTER + Vector3(cos(ang) * rad_cur, float(b["alt"]) + wob, sin(ang) * rad_cur)
		# Tangent heading for clockwise/CCW orbit (angle increasing -> (-sin, 0, cos))
		var fwd: Vector3 = Vector3(-sin(ang), 0.0, cos(ang)).normalized()
		var bank_roll: float = deg_to_rad(28.0 if is_alert else 16.0)
		var xf_basis: Basis = Basis.looking_at(fwd, Vector3.UP).rotated(fwd, bank_roll)
		var s: float = float(b["scale"])
		_sky_mm.set_instance_transform(i, Transform3D(xf_basis.scaled(Vector3(s, s, s)), pos))

		# Authentic cold-air cadence: ~2.0s flapping -> ~1.5s stiff-wing gliding (continuous flap during Redline)
		var cyc: float = fposmod(float(b["cycle_t"]) + delta, 3.5)
		b["cycle_t"] = cyc
		var target_amp: float = 1.0 if (is_alert or cyc < 2.0) else 0.0
		var cur_amp: float = move_toward(float(b["flap_amp"]), target_amp, delta * 3.8)
		b["flap_amp"] = cur_amp
		_sky_mm.set_instance_custom_data(i, Color(float(b["phase"]), float(b["hz"]) * (1.22 if is_alert else 1.0), cur_amp, float(b["shade"])))


func _pick_roost_sites(roadside_crowns: Array[Vector3]) -> void:
	_rearm_sites.clear()
	_setpiece_crown_pos = Vector3.ZERO
	_setpiece_armed = false
	if _road_ref == null:
		return

	# 1. Pick iconic Setpiece crown near main road bend d = 470m (right before clearing opens toward KPP-1)
	var f_sp: Dictionary = _road_ref.sample_main_road_frame(470.0)
	var sp_ref_pos: Vector3 = f_sp.get("pos", Vector3(-395.0, 4.4, -78.0)) as Vector3
	_setpiece_road_fwd = (f_sp.get("fwd", Vector3.RIGHT) as Vector3).normalized()
	_setpiece_crown_pos = _find_nearest_crown(roadside_crowns, sp_ref_pos, 10.0, 62.0)
	if _setpiece_crown_pos == Vector3.ZERO:
		_setpiece_crown_pos = sp_ref_pos + Vector3(6.0, 12.0, -14.0)
	_setpiece_armed = true

	# 2. Pick up to 6 curated re-armable roost crowns spaced >= 95m apart along the forest approach
	var target_dists: Array[float] = [95.0, 215.0, 325.0, 565.0]
	var candidates: Array[Dictionary] = []
	for d_m: float in target_dists:
		var fr: Dictionary = _road_ref.sample_main_road_frame(d_m)
		var rp: Vector3 = fr.get("pos", Vector3.ZERO) as Vector3
		var rf: Vector3 = (fr.get("fwd", Vector3.RIGHT) as Vector3).normalized()
		var cp: Vector3 = _find_nearest_crown(roadside_crowns, rp, 8.0, 58.0)
		if cp == Vector3.ZERO:
			cp = rp + Vector3(0.0, 11.5, -13.0)
		candidates.append({"pos": cp, "fwd": rf})

	# Also add 2 west-extension / outer taiga crowns if available
	for r_pair: Array in [["west_ext", 180.0], ["west_ext", 420.0]]:
		var fr_w: Dictionary = _road_ref.sample_road_frame(str(r_pair[0]), float(r_pair[1]))
		var rp_w: Vector3 = fr_w.get("pos", Vector3.ZERO) as Vector3
		var rf_w: Vector3 = (fr_w.get("fwd", Vector3.RIGHT) as Vector3).normalized()
		var cp_w: Vector3 = _find_nearest_crown(roadside_crowns, rp_w, 8.0, 58.0)
		if cp_w != Vector3.ZERO:
			candidates.append({"pos": cp_w, "fwd": rf_w})

	for cand: Dictionary in candidates:
		if _rearm_sites.size() >= MAX_REARM_ROOSTS:
			break
		var cp_c: Vector3 = cand["pos"] as Vector3
		if cp_c.distance_to(_setpiece_crown_pos) < 85.0:
			continue
		var too_close: bool = false
		for existing: Dictionary in _rearm_sites:
			if cp_c.distance_to(existing["pos"] as Vector3) < 95.0:
				too_close = true
				break
		if not too_close:
			_rearm_sites.append({
				"pos": cp_c,
				"fwd": cand["fwd"] as Vector3,
				"armed": false,
				"was_away": false,
			})

	# Initially arm 2 roosts so the forest feels alive even past the setpiece bend
	var arm_budget: int = mini(2, _rearm_sites.size())
	for ai: int in range(arm_budget):
		_rearm_sites[(ai * 2) % _rearm_sites.size()]["armed"] = true


func _find_nearest_crown(crowns: Array[Vector3], ref_pos: Vector3, min_d: float, max_d: float) -> Vector3:
	var best: Vector3 = Vector3.ZERO
	var best_d2: float = max_d * max_d
	var min_d2: float = min_d * min_d
	for cp: Vector3 in crowns:
		if cp.y < 10.5 or cp.x > -235.0:
			continue
		var d2: float = Vector2(cp.x - ref_pos.x, cp.z - ref_pos.z).length_squared()
		if d2 >= min_d2 and d2 < best_d2:
			best_d2 = d2
			best = cp
	return best


func _build_setpiece_flock() -> void:
	_setpiece_mm = MultiMesh.new()
	_setpiece_mm.transform_format = MultiMesh.TRANSFORM_3D
	_setpiece_mm.use_custom_data = true
	_setpiece_mm.mesh = _corvid_mesh
	_setpiece_mm.instance_count = SETPIECE_FLOCK_COUNT

	_setpiece_mmi = MultiMeshInstance3D.new()
	_setpiece_mmi.name = "TaigaCorvidSetpieceFlock"
	_setpiece_mmi.multimesh = _setpiece_mm
	_setpiece_mmi.material_override = _corvid_mat
	_setpiece_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_setpiece_mmi.custom_aabb = AABB(Vector3(-1900.0, -20.0, -900.0), Vector3(1800.0, 220.0, 1800.0))
	_setpiece_mmi.visible = false
	add_child(_setpiece_mmi)

	_setpiece_birds.clear()
	for i: int in range(SETPIECE_FLOCK_COUNT):
		_setpiece_birds.append(_make_roost_bird_slot())
		_setpiece_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), Vector3.ZERO))


func _build_rearm_flock() -> void:
	_rearm_mm = MultiMesh.new()
	_rearm_mm.transform_format = MultiMesh.TRANSFORM_3D
	_rearm_mm.use_custom_data = true
	_rearm_mm.mesh = _corvid_mesh
	_rearm_mm.instance_count = REARM_FLOCK_COUNT

	_rearm_mmi = MultiMeshInstance3D.new()
	_rearm_mmi.name = "TaigaCorvidRearmFlock"
	_rearm_mmi.multimesh = _rearm_mm
	_rearm_mmi.material_override = _corvid_mat
	_rearm_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rearm_mmi.custom_aabb = AABB(Vector3(-1900.0, -20.0, -900.0), Vector3(1800.0, 220.0, 1800.0))
	_rearm_mmi.visible = false
	add_child(_rearm_mmi)

	_rearm_birds.clear()
	for i: int in range(REARM_FLOCK_COUNT):
		_rearm_birds.append(_make_roost_bird_slot())
		_rearm_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), Vector3.ZERO))


func _make_roost_bird_slot() -> Dictionary:
	return {
		"pos": Vector3.ZERO,
		"vel": Vector3.ZERO,
		"bank_target": Vector3.RIGHT,
		"delay": 0.0,
		"age": 0.0,
		"phase": _rng.randf_range(0.0, TAU),
		"hz": _rng.randf_range(6.2, 8.6),
		"shade": _rng.randf(),
		"scale": _rng.randf_range(0.95, 1.32),
		"launched": false,
	}


func _launch_setpiece_flock(scare_origin: Vector3, exterior: ExteriorCompound3D) -> void:
	if _setpiece_mm == null or _setpiece_mmi == null:
		return
	_setpiece_spent = true
	_setpiece_armed = false
	_setpiece_active = true
	_setpiece_timer = 0.0
	_setpiece_flush_count += 1
	_setpiece_mmi.visible = true

	# Bank across the road corridor right over the headlights, then climb away over the opposite ridge!
	var road_right: Vector3 = _setpiece_road_fwd.cross(Vector3.UP).normalized()
	var side_sign: float = -1.0 if (_setpiece_crown_pos - scare_origin).dot(road_right) > 0.0 else 1.0
	var across_dir: Vector3 = (road_right * side_sign * 0.82 + _setpiece_road_fwd * 0.56).normalized()
	_populate_roost_launch(_setpiece_birds, _setpiece_mm, _setpiece_crown_pos, across_dir)

	if is_instance_valid(_immersion_ref):
		_immersion_ref.fire_bough_snow_shed_at(_setpiece_crown_pos)
	if is_instance_valid(exterior):
		var arig: ExteriorAudioRig3D = exterior.get_audio_rig()
		if is_instance_valid(arig):
			arig.trigger_crow_flush(_setpiece_crown_pos)


func _launch_rearm_flock(crown_pos: Vector3, scare_origin: Vector3, road_fwd: Vector3, exterior: ExteriorCompound3D) -> void:
	if _rearm_mm == null or _rearm_mmi == null:
		return
	_rearm_active = true
	_rearm_timer = 0.0
	_rearm_flush_count += 1
	_rearm_mmi.visible = true

	var road_right: Vector3 = road_fwd.cross(Vector3.UP).normalized()
	var to_crown: Vector3 = crown_pos - scare_origin
	to_crown.y = 0.0
	var side_sign: float = -1.0 if to_crown.dot(road_right) > 0.0 else 1.0
	var across_dir: Vector3 = (road_right * side_sign * 0.72 + road_fwd * 0.62).normalized()
	if across_dir.length_squared() < 0.01:
		across_dir = Vector3(-0.7, 0.0, -0.7).normalized()
	_populate_roost_launch(_rearm_birds, _rearm_mm, crown_pos, across_dir)

	if is_instance_valid(_immersion_ref):
		_immersion_ref.fire_bough_snow_shed_at(crown_pos)
	if is_instance_valid(exterior):
		var arig: ExteriorAudioRig3D = exterior.get_audio_rig()
		if is_instance_valid(arig):
			arig.trigger_crow_flush(crown_pos)


func _populate_roost_launch(birds: Array[Dictionary], mm: MultiMesh, crown_pos: Vector3, base_dir: Vector3) -> void:
	for i: int in range(birds.size()):
		var b: Dictionary = birds[i]
		var jitter_dir: Vector3 = base_dir.rotated(Vector3.UP, _rng.randf_range(-0.46, 0.46)).normalized()
		var speed: float = _rng.randf_range(10.5, 16.0)
		b["pos"] = crown_pos + Vector3(_rng.randf_range(-2.6, 2.6), _rng.randf_range(-1.4, 2.2), _rng.randf_range(-2.6, 2.6))
		b["vel"] = Vector3(jitter_dir.x * speed, _rng.randf_range(3.2, 6.4), jitter_dir.z * speed)
		b["bank_target"] = base_dir.rotated(Vector3.UP, _rng.randf_range(-0.6, 0.6)).normalized()
		b["delay"] = _rng.randf_range(0.0, 0.42)
		b["age"] = 0.0
		b["launched"] = false
		b["hz"] = _rng.randf_range(6.4, 8.8)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), crown_pos))
		mm.set_instance_custom_data(i, Color(float(b["phase"]), float(b["hz"]), 1.0, float(b["shade"])))


func _step_roost_flight(mm: MultiMesh, birds: Array[Dictionary], delta: float, is_setpiece: bool) -> void:
	if mm == null:
		return
	if is_setpiece:
		_setpiece_timer += delta
		if _setpiece_timer >= ROOST_FLIGHT_DURATION_S:
			_setpiece_active = false
			if _setpiece_mmi != null:
				_setpiece_mmi.visible = false
			return
	else:
		_rearm_timer += delta
		if _rearm_timer >= ROOST_FLIGHT_DURATION_S:
			_rearm_active = false
			if _rearm_mmi != null:
				_rearm_mmi.visible = false
			return

	var flock_t: float = _setpiece_timer if is_setpiece else _rearm_timer
	var fade_out: float = 1.0 - clampf((flock_t - (ROOST_FLIGHT_DURATION_S - 1.4)) / 1.4, 0.0, 1.0)

	for i: int in range(birds.size()):
		var b: Dictionary = birds[i]
		if not bool(b["launched"]):
			var rem: float = float(b["delay"]) - delta
			b["delay"] = rem
			if rem > 0.0:
				continue
			b["launched"] = true
			b["age"] = 0.0

		var age: float = float(b["age"]) + delta
		b["age"] = age
		var pos: Vector3 = b["pos"] as Vector3
		var vel: Vector3 = b["vel"] as Vector3
		var bank_tgt: Vector3 = b["bank_target"] as Vector3

		# Initial explosive vertical burst tapers smoothly into a sweeping bank over the pine ridge
		var tgt_y: float = (0.9 if age < 2.2 else 1.4) if (not is_setpiece and _rearm_low_swoop) else (2.4 if age < 3.0 else 1.5)
		var tgt_vel: Vector3 = Vector3(bank_tgt.x * 13.5, tgt_y, bank_tgt.z * 13.5)
		vel = vel.lerp(tgt_vel, clampf(delta * 0.95, 0.0, 1.0))
		pos += vel * delta
		b["pos"] = pos
		b["vel"] = vel

		var fwd: Vector3 = vel.normalized() if vel.length_squared() > 0.05 else Vector3.FORWARD
		var bank_roll: float = clampf(sin(age * 0.9 + float(b["phase"])) * 0.28, -0.35, 0.35)
		var xf_basis: Basis = Basis.looking_at(fwd, Vector3.UP).rotated(fwd, bank_roll)
		var pop_in: float = clampf(age / 0.15, 0.65, 1.0)
		var s: float = float(b["scale"]) * pop_in * fade_out
		mm.set_instance_transform(i, Transform3D(xf_basis.scaled(Vector3(s, s, s)), pos))

		# Transition from frantic burst flapping -> glide bursts after 2.6s
		var flap_amp: float = 1.0
		if age > 2.6:
			var g_cyc: float = fposmod(age + float(b["phase"]), 2.8)
			flap_amp = 1.0 if g_cyc < 1.8 else 0.12
		mm.set_instance_custom_data(i, Color(float(b["phase"]), float(b["hz"]), flap_amp, float(b["shade"])))


func _load_corvid_mesh() -> Mesh:
	if not ResourceLoader.exists(PATH_CORVID_GLB):
		return null
	var ps: PackedScene = load(PATH_CORVID_GLB) as PackedScene
	if ps == null:
		return null
	var inst: Node = ps.instantiate()
	var found: Mesh = _find_first_mesh(inst)
	inst.free()
	return found


func _find_first_mesh(node: Node) -> Mesh:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			return mi.mesh
	for ch: Node in node.get_children():
		var m: Mesh = _find_first_mesh(ch)
		if m != null:
			return m
	return null
