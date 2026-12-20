@tool
class_name TaigaForestWatchers3D
extends Node3D

## Rare, Beam-Reactive Tapetum Lucidum Forest Watchers for Sector 84 Taiga.
## Strict scarcity pool: exactly 4 pre-allocated eye-pair rigs (ZERO runtime node spawning).
## Keeps 1-3 pairs active at a time with 6-16s natural quiet gaps between appearances.
##
## 3-Tier Rarity Pyramid:
##   - Tier 0 (Wolf / Lynx, ~65%): understory Y=+0.55m, amber #FFB830, fast vertical blinks, spooks <15m or high-beam >0.7s
##   - Tier 1 (Perched Eagle-Owl, ~25%): pine bough Y=+3.2..5.5m, golden-green #E5D848, subtle curious head tilt
##   - Tier 2 (Ultra-Rare Eerie Watcher, ~8.5%, deep taiga / cabin): Y=+1.72m pale #DCE8D0, silent, slides behind cover on graze
##   - Tier 3 (Super Ultra-Rare Red-Eyed Horror, ~1.5%, max 1/shift, deep taiga): Y=+2.40m oversized crimson #FF1A1A,
##       waits until player gaze centers on it (<12.5 deg for 0.35s) -> loud jumpscare BANG + 120ms flare + snap black +
##       Lada headlight flicker / flashlight flicker + camera jolt + panic-flushes nearby corvid roost!

enum Tier {
	WOLF_LYNX = 0,
	OWL = 1,
	EERIE_HUMAN = 2,
	RED_HORROR = 3,
}

enum State {
	IDLE = 0,
	FADE_IN = 1,
	HOLD = 2,
	FADE_OUT = 3,
	SPOOK = 4,
	RED_FLARE = 5,
}

const PATH_EYE_SHADER: String = "res://modules/exterior/shaders/taiga_watcher_eyes.gdshader"
const POOL_SIZE: int = 4
const MAX_ACTIVE: int = 3
const EYE_QUAD_SIZE: float = 0.095

const MIN_SPAWN_GAP_S: float = 2.5
const MAX_SPAWN_GAP_S: float = 6.5
const RED_HORROR_MIN_TAIGA_TIME_S: float = 12.0

var _road_ref: ForestApproachRoad3D = null
var _immersion_ref: TaigaImmersionRig3D = null
var _corvids_ref: TaigaCorvidFlocks3D = null
var _trunk_records: Array[Dictionary] = []
var _deep_trunk_records: Array[Dictionary] = []
var _crown_positions: Array[Vector3] = []
var _brush_records: Array[Dictionary] = []
var _lamp_positions_xz: Array[Vector2] = []

var _eye_shader: Shader = null
var _shared_quad: QuadMesh = null
var _pool: Array[Dictionary] = []

var _spawn_cooldown: float = 4.5
var _taiga_time_s: float = 0.0
var _red_horror_spent: bool = false
var _red_scare_count: int = 0
var _qa_freeze_spawning: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup_and_build(
	road: ForestApproachRoad3D,
	immersion_rig: TaigaImmersionRig3D,
	corvid_flocks: TaigaCorvidFlocks3D,
	roadside_trunks: Array[Dictionary],
	roadside_crowns: Array[Vector3],
	roadside_brushes: Array[Dictionary] = []
) -> void:
	_cleanup_resources()
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	_road_ref = road
	_immersion_ref = immersion_rig
	_corvids_ref = corvid_flocks
	_trunk_records = roadside_trunks.duplicate()
	_deep_trunk_records = road.get_deep_forest_trunk_records().duplicate() if road != null else []
	_crown_positions = roadside_crowns.duplicate()
	_brush_records = roadside_brushes.duplicate()
	_rng.seed = 1984077
	_spawn_cooldown = 1.5
	_taiga_time_s = 0.0
	_red_horror_spent = false
	_red_scare_count = 0

	_lamp_positions_xz.clear()
	if _road_ref != null:
		for fl: Dictionary in _road_ref.get_facility_lights():
			var lp: Vector3 = fl.get("world_pos", Vector3.ZERO) as Vector3
			if lp != Vector3.ZERO:
				_lamp_positions_xz.append(Vector2(lp.x, lp.z))

	if ResourceLoader.exists(PATH_EYE_SHADER):
		_eye_shader = load(PATH_EYE_SHADER) as Shader

	_shared_quad = QuadMesh.new()
	_shared_quad.size = Vector2(EYE_QUAD_SIZE, EYE_QUAD_SIZE)

	_pool.clear()
	for i: int in range(POOL_SIZE):
		var pivot: Node3D = Node3D.new()
		pivot.name = "ForestWatcherPair_%d" % i
		pivot.visible = false
		add_child(pivot)

		var mat_l: ShaderMaterial = ShaderMaterial.new()
		var mat_r: ShaderMaterial = ShaderMaterial.new()
		if _eye_shader != null:
			mat_l.shader = _eye_shader
			mat_r.shader = _eye_shader

		var eye_l: MeshInstance3D = MeshInstance3D.new()
		eye_l.name = "EyeL"
		eye_l.mesh = _shared_quad
		eye_l.material_override = mat_l
		eye_l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pivot.add_child(eye_l)

		var eye_r: MeshInstance3D = MeshInstance3D.new()
		eye_r.name = "EyeR"
		eye_r.mesh = _shared_quad
		eye_r.material_override = mat_r
		eye_r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pivot.add_child(eye_r)

		_pool.append({
			"pivot": pivot,
			"eye_l": eye_l,
			"eye_r": eye_r,
			"mat_l": mat_l,
			"mat_r": mat_r,
			"state": State.IDLE,
			"tier": Tier.WOLF_LYNX,
			"base_pos": Vector3.ZERO,
			"slip_dir": Vector3.RIGHT,
			"slip_offset": 0.0,
			"state_t": 0.0,
			"hold_dur": 5.0,
			"lifecycle_alpha": 0.0,
			"last_rendered_intensity": 0.0,
			"highbeam_hold_t": 0.0,
			"graze_hold_t": 0.0,
			"gaze_hold_t": 0.0,
			"blink_timer_1": 1.8,
			"blink_timer_2": 4.2,
			"blink_active_t": -1.0,
			"tilt_rad": 0.0,
			"eye_scale": 1.0,
		})


func _exit_tree() -> void:
	_cleanup_resources()


func _cleanup_resources() -> void:
	_pool.clear()
	_shared_quad = null
	_eye_shader = null
	_trunk_records.clear()
	_deep_trunk_records.clear()
	_crown_positions.clear()
	_brush_records.clear()
	_lamp_positions_xz.clear()
	_road_ref = null
	_immersion_ref = null
	_corvids_ref = null


func update_runtime(
	cam_pos: Vector3,
	cam_fwd: Vector3,
	env_blend: float,
	delta: float,
	lada: Lada2106Vehicle3D = null,
	player: TurbineHallPlayerController = null,
	exterior: ExteriorCompound3D = null
) -> void:
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	var in_taiga: bool = env_blend >= 0.25 and cam_pos.x < -235.0
	if not in_taiga:
		_hide_all_quietly()
		return

	_taiga_time_s += delta

	# Collect active light beams (Lada headlights + on-foot handheld flashlight)
	var lada_beam: Dictionary = {}
	var lada_driven: bool = false
	var move_fwd: Vector3 = cam_fwd
	if is_instance_valid(lada):
		lada_driven = lada.is_driven()
		lada_beam = lada.get_headlight_beam_info()
		if lada_driven and lada.linear_velocity.length_squared() > 4.0:
			var vel_xz: Vector3 = Vector3(lada.linear_velocity.x, 0.0, lada.linear_velocity.z)
			if vel_xz.length_squared() > 0.2:
				move_fwd = vel_xz.normalized()
		elif lada_driven:
			move_fwd = (-lada.global_transform.basis.z)
			move_fwd.y = 0.0
			if move_fwd.length_squared() > 0.01:
				move_fwd = move_fwd.normalized()

	var flash_beam: Dictionary = {}
	if not lada_driven and is_instance_valid(player):
		flash_beam = player.get_flashlight_beam_info()

	var active_count: int = 0
	for slot: Dictionary in _pool:
		if int(slot["state"]) != State.IDLE:
			active_count += 1
			_step_watcher_slot(slot, cam_pos, cam_fwd, move_fwd, lada_beam, flash_beam, delta, lada, player, exterior)

	if not _qa_freeze_spawning:
		_spawn_cooldown -= delta
		if _spawn_cooldown <= 0.0 and active_count < MAX_ACTIVE:
			if _try_spawn_natural_watcher(cam_pos, move_fwd):
				_spawn_cooldown = _rng.randf_range(MIN_SPAWN_GAP_S, MAX_SPAWN_GAP_S)
			else:
				_spawn_cooldown = 0.6


func qa_set_freeze_spawning(frozen: bool) -> void:
	_qa_freeze_spawning = frozen


func qa_clear_all() -> void:
	_hide_all_quietly()


func qa_spawn_watcher_at(tier: int, world_pos: Vector3, look_target: Vector3) -> int:
	## Deterministic QA helper to place a specific Tier watcher at world_pos facing look_target.
	var idx: int = -1
	for i: int in range(_pool.size()):
		if int(_pool[i]["state"]) == State.IDLE:
			idx = i
			break
	if idx < 0:
		idx = 0
	var slot: Dictionary = _pool[idx]
	_activate_slot(slot, tier, world_pos, look_target)
	# Immediately bring into steady visible HOLD state for clean inspection
	slot["state"] = State.HOLD
	slot["state_t"] = 0.5
	slot["lifecycle_alpha"] = 1.0
	slot["hold_dur"] = 25.0
	return idx


func qa_force_trigger_red_scare(
	slot_idx: int,
	lada: Lada2106Vehicle3D,
	player: TurbineHallPlayerController,
	exterior: ExteriorCompound3D
) -> bool:
	if slot_idx < 0 or slot_idx >= _pool.size():
		return false
	var slot: Dictionary = _pool[slot_idx]
	_trigger_red_horror_scare(slot, lada, player, exterior)
	return true


func qa_find_forest_treeline_spot(
	road_pos: Vector3,
	beam_dir: Vector3,
	min_ahead: float,
	max_ahead: float,
	min_road_dist: float,
	tier: int
) -> Vector3:
	## Finds a real forest tree trunk strictly off the drivable road inside the beam sweep for QA verification.
	if _road_ref == null:
		return Vector3.ZERO
	var b_xz: Vector3 = Vector3(beam_dir.x, 0.0, beam_dir.z)
	if b_xz.length_squared() < 0.01:
		b_xz = Vector3(1.0, 0.0, 0.0)
	b_xz = b_xz.normalized()

	var view_from: Vector3 = road_pos + Vector3(0.0, 1.55, 0.0)
	var eff_min_road: float = maxf(min_road_dist, 27.0)
	var search_list: Array[Dictionary] = _deep_trunk_records if not _deep_trunk_records.is_empty() else _trunk_records
	var best_pos: Vector3 = Vector3.ZERO
	var best_score: float = -1.0e9
	for tr: Dictionary in search_list:
		var species_id: String = str(tr.get("species", ""))
		# Reject dense low-skirt spruces whose opaque foliage cones hide watcher eyes down to the snow
		if _is_low_skirt_spruce(species_id):
			continue
		var tp: Vector3 = tr.get("pos", Vector3.ZERO) as Vector3
		if tp.x > -235.0:
			continue
		var tp_xz: Vector2 = Vector2(tp.x, tp.z)
		var road_d: float = _road_ref.get_distance_to_drivable_xz(tp_xz)
		if road_d < eff_min_road:
			continue
		if _is_in_lit_clearing(tp_xz):
			continue
		var to_t: Vector3 = Vector3(tp.x - road_pos.x, 0.0, tp.z - road_pos.z)
		var d_ahead: float = to_t.length()
		if d_ahead < min_ahead or d_ahead > max_ahead:
			continue
		var align: float = b_xz.dot(to_t / d_ahead)
		if align < cos(deg_to_rad(32.0)):
			continue
		var cand_eye: Vector3 = _offset_eye_from_trunk(tp, road_pos, tier)
		if cand_eye == Vector3.ZERO or not _has_foliage_clear_los(view_from, cand_eye, tp):
			continue
		# Prefer bare-trunk Scots pines / winter birches / snags deep behind the front treeline
		var sp_bonus: float = 14.0 if (
			species_id == TaigaFloraV1Catalog.SPECIES_PINE_WINDSCOURED_15M
			or species_id == TaigaFloraV1Catalog.SPECIES_BIRCH_WINTER_13M
			or species_id == TaigaFloraV1Catalog.SPECIES_DEAD_SNAG_11M
		) else 0.0
		var score: float = sp_bonus + align * 100.0 - absf(road_d - (eff_min_road + 6.5)) * 1.4 - d_ahead * 0.18
		if score > best_score:
			best_score = score
			best_pos = cand_eye
	return best_pos


func qa_get_slot_info(slot_idx: int) -> Dictionary:
	if slot_idx < 0 or slot_idx >= _pool.size():
		return {}
	var s: Dictionary = _pool[slot_idx]
	var piv: Node3D = s["pivot"] as Node3D
	return {
		"state": int(s["state"]),
		"tier": int(s["tier"]),
		"visible": is_instance_valid(piv) and piv.visible,
		"pos": piv.global_position if is_instance_valid(piv) else Vector3.ZERO,
		"intensity": float(s["last_rendered_intensity"]),
		"lifecycle_alpha": float(s["lifecycle_alpha"]),
	}


func get_stats() -> Dictionary:
	var active_n: int = 0
	for s: Dictionary in _pool:
		if int(s["state"]) != State.IDLE:
			active_n += 1
	return {
		"pool_size": _pool.size(),
		"active": active_n,
		"red_horror_spent": _red_horror_spent,
		"red_scare_count": _red_scare_count,
		"taiga_time_s": _taiga_time_s,
	}


func _hide_all_quietly() -> void:
	for s: Dictionary in _pool:
		s["state"] = State.IDLE
		s["lifecycle_alpha"] = 0.0
		s["last_rendered_intensity"] = 0.0
		var piv: Node3D = s["pivot"] as Node3D
		if is_instance_valid(piv):
			piv.visible = false


func _try_spawn_natural_watcher(cam_pos: Vector3, fwd_dir: Vector3) -> bool:
	if _road_ref == null:
		return false
	var free_slot: Dictionary = {}
	for s: Dictionary in _pool:
		if int(s["state"]) == State.IDLE:
			free_slot = s
			break
	if free_slot.is_empty():
		return false

	var fwd_xz: Vector3 = Vector3(fwd_dir.x, 0.0, fwd_dir.z)
	if fwd_xz.length_squared() < 0.01:
		fwd_xz = Vector3(1.0, 0.0, 0.0)
	fwd_xz = fwd_xz.normalized()

	var tier: int = _roll_tier(cam_pos)
	var min_cos: float = cos(deg_to_rad(62.0))
	var max_cos: float = cos(deg_to_rad(14.0))

	# 1. Direct forward-arc scan over _deep_trunk_records (randomized start index for variety)
	var search_list: Array[Dictionary] = _deep_trunk_records if not _deep_trunk_records.is_empty() else _trunk_records
	var n_tr: int = search_list.size()
	if n_tr > 0:
		var start_i: int = _rng.randi_range(0, n_tr - 1)
		var checked_pass: int = 0
		for offset_i: int in range(n_tr):
			var tr: Dictionary = search_list[(start_i + offset_i) % n_tr]
			var sp_id: String = str(tr.get("species", ""))
			if _is_low_skirt_spruce(sp_id):
				continue
			var tp: Vector3 = tr.get("pos", Vector3.ZERO) as Vector3
			if tp.x > -230.0:
				continue
			var to_t: Vector3 = Vector3(tp.x - cam_pos.x, 0.0, tp.z - cam_pos.z)
			var ahead_d: float = to_t.length()
			if ahead_d < 34.0 or ahead_d > 86.0:
				continue
			var align_cos: float = fwd_xz.dot(to_t / ahead_d)
			if align_cos < min_cos or align_cos > max_cos:
				continue
			var tp_xz: Vector2 = Vector2(tp.x, tp.z)
			var rd: float = _road_ref.get_distance_to_drivable_xz(tp_xz)
			if rd < 26.0 or rd > 58.0:
				continue
			if _is_in_lit_clearing(tp_xz):
				continue
			if _is_too_close_to_active_watcher(tp, 18.0):
				continue
			checked_pass += 1
			var eye_pos: Vector3 = _offset_eye_from_trunk(tp, cam_pos, tier)
			if eye_pos != Vector3.ZERO:
				if tier == Tier.RED_HORROR:
					_red_horror_spent = true
				_activate_slot(free_slot, tier, eye_pos, cam_pos)
				return true
			if checked_pass >= 28:
				break

	# 2. Fallback: clear deep-forest offset spot inside the driving forward arc (so stretches never go dry!)
	for _fb: int in range(10):
		var ahead_m: float = _rng.randf_range(38.0, 72.0)
		var ang_deg: float = _rng.randf_range(24.0, 52.0) * (-1.0 if _rng.randf() < 0.5 else 1.0)
		var ray_dir: Vector3 = fwd_xz.rotated(Vector3.UP, deg_to_rad(ang_deg))
		var cand_xz: Vector2 = Vector2(cam_pos.x + ray_dir.x * ahead_m, cam_pos.z + ray_dir.z * ahead_m)
		if cand_xz.x > -230.0:
			continue
		var rd_fb: float = _road_ref.get_distance_to_drivable_xz(cand_xz)
		if rd_fb < 28.0 or rd_fb > 52.0:
			continue
		if _is_in_lit_clearing(cand_xz):
			continue
		var ty_fb: float = _road_ref.sample_terrain_y(cand_xz.x, cand_xz.y)
		var fb_pos: Vector3 = Vector3(cand_xz.x, ty_fb + _tier_eye_height(tier), cand_xz.y)
		if _is_too_close_to_active_watcher(fb_pos, 18.0):
			continue
		if _has_clear_los(cam_pos, fb_pos):
			if tier == Tier.RED_HORROR:
				_red_horror_spent = true
			_activate_slot(free_slot, tier, fb_pos, cam_pos)
			return true
	return false


func _is_too_close_to_active_watcher(pos: Vector3, min_dist: float) -> bool:
	var min_d2: float = min_dist * min_dist
	for s: Dictionary in _pool:
		if int(s["state"]) != State.IDLE:
			var bp: Vector3 = s["base_pos"] as Vector3
			if Vector2(bp.x - pos.x, bp.z - pos.z).length_squared() < min_d2:
				return true
	return false


func _anchor_to_forest_treeline(cand_xz: Vector2, cam_pos: Vector3, tier: int) -> Vector3:
	## Anchors watcher eyes strictly beside a foliage-clear bare-trunk pine/birch/snag DEEP inside the forest (18-38m off road).
	var search_list: Array[Dictionary] = _deep_trunk_records if not _deep_trunk_records.is_empty() else _trunk_records
	var best_tp: Vector3 = Vector3.ZERO
	var best_d2: float = 22.0 * 22.0
	for tr: Dictionary in search_list:
		var species_id: String = str(tr.get("species", ""))
		if _is_low_skirt_spruce(species_id):
			continue
		var tp: Vector3 = tr.get("pos", Vector3.ZERO) as Vector3
		var tp_xz: Vector2 = Vector2(tp.x, tp.z)
		if _road_ref != null and _road_ref.get_distance_to_drivable_xz(tp_xz) < 27.0:
			continue
		if _is_in_lit_clearing(tp_xz):
			continue
		var d2: float = tp_xz.distance_squared_to(cand_xz)
		if d2 < best_d2:
			var cand_eye: Vector3 = _offset_eye_from_trunk(tp, cam_pos, tier)
			if cand_eye != Vector3.ZERO and _has_foliage_clear_los(cam_pos, cand_eye, tp):
				best_d2 = d2
				best_tp = cand_eye
	if best_tp != Vector3.ZERO:
		return best_tp

	# Deep non-roadside forest fallback: enforce strict >= 27.0m drivable road clearance + foliage-clear LOS
	if _road_ref != null and _road_ref.get_distance_to_drivable_xz(cand_xz) < 27.0:
		return Vector3.ZERO
	var ty: float = _road_ref.sample_terrain_y(cand_xz.x, cand_xz.y) if _road_ref != null else ForestApproachRoad3D.GRADE_Y
	var fb_pos: Vector3 = Vector3(cand_xz.x, ty + _tier_eye_height(tier), cand_xz.y)
	if not _has_foliage_clear_los(cam_pos, fb_pos):
		return Vector3.ZERO
	return fb_pos


func _offset_eye_from_trunk(trunk_pos: Vector3, viewer_pos: Vector3, tier: int) -> Vector3:
	var to_v: Vector3 = Vector3(viewer_pos.x - trunk_pos.x, 0.0, viewer_pos.z - trunk_pos.z)
	if to_v.length_squared() < 0.01:
		to_v = Vector3.RIGHT
	else:
		to_v = to_v.normalized()
	var side_v: Vector3 = to_v.cross(Vector3.UP).normalized()
	var first_side: float = -1.0 if _rng.randf() < 0.5 else 1.0
	var view_from: Vector3 = Vector3(viewer_pos.x, viewer_pos.y + 1.55 if viewer_pos.y < 5.2 else viewer_pos.y, viewer_pos.z)
	var fwd_off: float = _rng.randf_range(0.35, 0.65)
	var lat_off: float = _rng.randf_range(0.75, 1.15)
	for side_sign: float in [first_side, -first_side]:
		var off_p: Vector3 = trunk_pos + to_v * fwd_off + side_v * side_sign * lat_off
		# Keep strictly DEEP off drivable road (>= 25.0m) behind multiple rows of dark pines/birches
		if _road_ref != null and _road_ref.get_distance_to_drivable_xz(Vector2(off_p.x, off_p.z)) < 25.0:
			continue
		var ty: float = _road_ref.sample_terrain_y(off_p.x, off_p.z) if _road_ref != null else trunk_pos.y
		var cand: Vector3 = Vector3(off_p.x, ty + _tier_eye_height(tier), off_p.z)
		if _has_foliage_clear_los(view_from, cand, trunk_pos):
			return cand
	return Vector3.ZERO


static func _is_low_skirt_spruce(species_id: String) -> bool:
	return (
		species_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M
		or species_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_MEDIUM_12M
	)


func _has_foliage_clear_los(from_pos: Vector3, to_pos: Vector3, ignore_trunk_pos: Vector3 = Vector3.ZERO) -> bool:
	if not _has_clear_los(from_pos, to_pos):
		return false
	var a: Vector2 = Vector2(from_pos.x, from_pos.z)
	var b: Vector2 = Vector2(to_pos.x, to_pos.z)
	var ab: Vector2 = b - a
	var ab_len2: float = ab.length_squared()
	if ab_len2 < 0.001:
		return true
	var ignore_xz: Vector2 = Vector2(ignore_trunk_pos.x, ignore_trunk_pos.z)
	var has_ignore: bool = ignore_trunk_pos != Vector3.ZERO

	# Reject rays passing through dense low-skirt spruce cones or other tree trunks (front row + deep forest!)
	for tr_list: Array in [_trunk_records, _deep_trunk_records]:
		for tr_v: Variant in tr_list:
			var tr: Dictionary = tr_v as Dictionary
			var tp: Vector3 = tr.get("pos", Vector3.ZERO) as Vector3
			var tp_xz: Vector2 = Vector2(tp.x, tp.z)
			var sp_id: String = str(tr.get("species", ""))
			var is_spruce: bool = _is_low_skirt_spruce(sp_id)
			if has_ignore and not is_spruce and tp_xz.distance_squared_to(ignore_xz) < 0.04:
				continue
			var block_r: float = 0.55
			if sp_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_OLDGROWTH_18M:
				block_r = 2.1
			elif sp_id == TaigaFloraV1Catalog.SPECIES_SPRUCE_MEDIUM_12M:
				block_r = 1.5
			var t: float = clampf((tp_xz - a).dot(ab) / ab_len2, 0.0, 1.0)
			var closest: Vector2 = a + ab * t
			if closest.distance_squared_to(tp_xz) < block_r * block_r:
				return false

	# Reject rays blocked by low saplings or brush clusters below eye height
	for br: Dictionary in _brush_records:
		var bp: Vector3 = br.get("pos", Vector3.ZERO) as Vector3
		if to_pos.y - bp.y >= float(br.get("height", 3.6)) + 0.5:
			continue
		var bp_xz: Vector2 = Vector2(bp.x, bp.z)
		var br_r: float = float(br.get("rad", 1.65)) * 0.72
		var t_b: float = clampf((bp_xz - a).dot(ab) / ab_len2, 0.0, 1.0)
		var closest_b: Vector2 = a + ab * t_b
		if closest_b.distance_squared_to(bp_xz) < br_r * br_r:
			return false

	return true


func _has_clear_los(from_pos: Vector3, to_pos: Vector3) -> bool:
	var world: World3D = get_world_3d()
	if world == null:
		return true
	var d: float = from_pos.distance_to(to_pos)
	if d <= 1.2:
		return true
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from_pos, to_pos, 1)
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return true
	var hit_p: Vector3 = hit.get("position", to_pos) as Vector3
	return hit_p.distance_to(to_pos) <= 0.85


func _tier_eye_height(tier: int) -> float:
	match tier:
		Tier.OWL:
			return _rng.randf_range(3.2, 5.0)
		Tier.EERIE_HUMAN:
			return 1.75
		Tier.RED_HORROR:
			return 2.65
		_:
			return 0.85


func _roll_tier(cam_pos: Vector3) -> int:
	var deep_woods: bool = cam_pos.x < -420.0
	var near_cabin: bool = cam_pos.distance_to(ForestApproachRoad3D.TAIGA_CABIN_CENTER) < 95.0
	var roll: float = _rng.randf()
	if (
		not _red_horror_spent
		and _taiga_time_s >= RED_HORROR_MIN_TAIGA_TIME_S
		and deep_woods
		and roll < 0.035
	):
		return Tier.RED_HORROR
	if (deep_woods or near_cabin) and roll < 0.12:
		return Tier.EERIE_HUMAN
	if roll < 0.36:
		return Tier.OWL
	return Tier.WOLF_LYNX


func _is_in_lit_clearing(xz: Vector2) -> bool:
	for lp: Vector2 in _lamp_positions_xz:
		if xz.distance_squared_to(lp) < 16.0 * 16.0:
			return true
	var p3: Vector3 = Vector3(xz.x, ForestApproachRoad3D.GRADE_Y, xz.y)
	if (
		p3.distance_to(ForestApproachRoad3D.AZS_CENTER) < 28.0
		or p3.distance_to(ForestApproachRoad3D.WH_CENTER) < 32.0
		or p3.distance_to(ForestApproachRoad3D.TURNAROUND_CENTER) < 26.0
		or p3.distance_to(ForestApproachRoad3D.SOUTH_POI_CENTER) < 26.0
		or p3.distance_to(ForestApproachRoad3D.NORTH_POI_CENTER) < 26.0
	):
		return true
	return false


func _activate_slot(slot: Dictionary, tier: int, pos: Vector3, look_target: Vector3) -> void:
	var piv: Node3D = slot["pivot"] as Node3D
	var eye_l: MeshInstance3D = slot["eye_l"] as MeshInstance3D
	var eye_r: MeshInstance3D = slot["eye_r"] as MeshInstance3D
	var mat_l: ShaderMaterial = slot["mat_l"] as ShaderMaterial
	var mat_r: ShaderMaterial = slot["mat_r"] as ShaderMaterial

	var spacing: float = 0.080
	var core_col: Color = Color("#ffb830")
	var halo_col: Color = Color("#b86b10")
	var eye_sc: float = 1.0
	var tilt_rad: float = 0.0
	var hold_s: float = _rng.randf_range(6.5, 12.0)

	match tier:
		Tier.WOLF_LYNX:
			spacing = _rng.randf_range(0.28, 0.34)
			core_col = Color("#ffc42e")
			halo_col = Color("#c4720c")
			eye_sc = 2.15
		Tier.OWL:
			spacing = 0.24
			core_col = Color("#f0e448")
			halo_col = Color("#8e981c")
			eye_sc = 2.00
			tilt_rad = deg_to_rad(_rng.randf_range(5.0, 10.0) * (-1.0 if _rng.randf() < 0.5 else 1.0))
		Tier.EERIE_HUMAN:
			spacing = 0.24
			core_col = Color("#e0ecd4")
			halo_col = Color("#748876")
			eye_sc = 1.95
			hold_s = _rng.randf_range(4.5, 9.0)
		Tier.RED_HORROR:
			spacing = 0.82
			core_col = Color("#ff1616")
			halo_col = Color("#b00000")
			eye_sc = 6.50
			hold_s = 18.0

	var half_sp: float = spacing * 0.5
	eye_l.position = Vector3(-half_sp, 0.0, 0.0)
	eye_r.position = Vector3(half_sp, 0.0, 0.0)

	for m: ShaderMaterial in [mat_l, mat_r]:
		m.set_shader_parameter("core_color", core_col)
		m.set_shader_parameter("halo_color", halo_col)
		m.set_shader_parameter("intensity", 0.0)
		m.set_shader_parameter("flare_boost", 1.0)
		m.set_shader_parameter("blink_scale_y", 1.0)
		m.set_shader_parameter("eye_scale", eye_sc)

	var to_cam: Vector3 = (look_target - pos)
	to_cam.y = 0.0
	var right_slip: Vector3 = Vector3.RIGHT
	if to_cam.length_squared() > 0.01:
		right_slip = to_cam.normalized().cross(Vector3.UP).normalized()
	if _rng.randf() < 0.5:
		right_slip = -right_slip

	slot["state"] = State.FADE_IN
	slot["tier"] = tier
	slot["base_pos"] = pos
	slot["slip_dir"] = right_slip
	slot["slip_offset"] = 0.0
	slot["state_t"] = 0.0
	slot["hold_dur"] = hold_s
	slot["lifecycle_alpha"] = 0.0
	slot["last_rendered_intensity"] = 0.0
	slot["highbeam_hold_t"] = 0.0
	slot["graze_hold_t"] = 0.0
	slot["gaze_hold_t"] = 0.0
	slot["blink_timer_1"] = _rng.randf_range(1.1, 2.6)
	slot["blink_timer_2"] = _rng.randf_range(3.5, 5.8)
	slot["blink_active_t"] = -1.0
	slot["tilt_rad"] = tilt_rad
	slot["eye_scale"] = eye_sc

	piv.global_position = pos
	piv.visible = true
	_orient_pair_toward_cam(piv, look_target, tilt_rad)


func _step_watcher_slot(
	slot: Dictionary,
	cam_pos: Vector3,
	cam_fwd: Vector3,
	move_fwd: Vector3,
	lada_beam: Dictionary,
	flash_beam: Dictionary,
	delta: float,
	lada: Lada2106Vehicle3D,
	player: TurbineHallPlayerController,
	exterior: ExteriorCompound3D
) -> void:
	var piv: Node3D = slot["pivot"] as Node3D
	var mat_l: ShaderMaterial = slot["mat_l"] as ShaderMaterial
	var mat_r: ShaderMaterial = slot["mat_r"] as ShaderMaterial
	var tier: int = int(slot["tier"])
	var state: int = int(slot["state"])
	var base_pos: Vector3 = slot["base_pos"] as Vector3
	var state_t: float = float(slot["state_t"]) + delta
	slot["state_t"] = state_t

	# Compute beam-gated retro-reflection + snow-scatter spill from Lada headlights / flashlight
	var lada_illum: float = _eval_beam_retro(base_pos, cam_pos, lada_beam)
	var flash_illum: float = _eval_beam_retro(base_pos, cam_pos, flash_beam)
	var illum: float = clampf(maxf(lada_illum, flash_illum), 0.0, 1.45)

	var dist_cam: float = cam_pos.distance_to(base_pos)
	var to_eye: Vector3 = (base_pos - cam_pos).normalized()
	var gaze_cos: float = cam_fwd.normalized().dot(to_eye)

	# Handle high-beam direct center check
	var highbeam_hit: bool = false
	if bool(lada_beam.get("active", false)) and int(lada_beam.get("mode", 0)) == 2:
		var hb_dir: Vector3 = lada_beam["dir"] as Vector3
		var hb_origin: Vector3 = lada_beam["origin"] as Vector3
		if hb_dir.dot((base_pos - hb_origin).normalized()) >= cos(deg_to_rad(14.0)):
			highbeam_hit = true

	var flare_boost: float = 1.0
	var life_alpha: float = float(slot["lifecycle_alpha"])

	match state:
		State.FADE_IN:
			life_alpha = clampf(state_t / 0.55, 0.0, 1.0)
			if state_t >= 0.55:
				slot["state"] = State.HOLD
				slot["state_t"] = 0.0
		State.HOLD:
			life_alpha = 1.0
			var passed_behind: bool = (base_pos - cam_pos).dot(move_fwd) < -8.0
			if state_t >= float(slot["hold_dur"]) or passed_behind:
				slot["state"] = State.FADE_OUT
				slot["state_t"] = 0.0
		State.FADE_OUT:
			life_alpha = 1.0 - clampf(state_t / 0.40, 0.0, 1.0)
			if state_t >= 0.40:
				slot["state"] = State.IDLE
				piv.visible = false
				return
		State.SPOOK:
			var spook_dur: float = 0.28 if tier == Tier.EERIE_HUMAN else 0.35
			var slip_max: float = 0.45 if tier == Tier.EERIE_HUMAN else 0.30
			var sp_frac: float = clampf(state_t / spook_dur, 0.0, 1.0)
			life_alpha = 1.0 - sp_frac
			slot["slip_offset"] = lerpf(0.0, slip_max, sp_frac)
			if state_t >= spook_dur:
				slot["state"] = State.IDLE
				piv.visible = false
				return
		State.RED_FLARE:
			# 220ms blazing crimson flare so players register the horror before snap pitch black
			flare_boost = 3.40
			life_alpha = 1.0
			if state_t >= 0.22:
				slot["state"] = State.IDLE
				slot["lifecycle_alpha"] = 0.0
				slot["last_rendered_intensity"] = 0.0
				piv.visible = false
				return

	# Tier-specific behavioral reactions
	if state == State.FADE_IN or state == State.HOLD:
		if tier == Tier.WOLF_LYNX or tier == Tier.OWL:
			if highbeam_hit:
				slot["highbeam_hold_t"] = float(slot["highbeam_hold_t"]) + delta
			else:
				slot["highbeam_hold_t"] = maxf(0.0, float(slot["highbeam_hold_t"]) - delta * 2.0)
			if dist_cam < 15.0 or float(slot["highbeam_hold_t"]) > 0.70:
				slot["state"] = State.SPOOK
				slot["state_t"] = 0.0
				slot["blink_active_t"] = 0.0
				if tier == Tier.WOLF_LYNX and is_instance_valid(_immersion_ref):
					_immersion_ref.play_quiet_brush_rustle_at(base_pos)
		elif tier == Tier.EERIE_HUMAN:
			if illum > 0.12:
				slot["graze_hold_t"] = float(slot["graze_hold_t"]) + delta
			if dist_cam < 22.0 or float(slot["graze_hold_t"]) >= 0.30:
				slot["state"] = State.SPOOK
				slot["state_t"] = 0.0
		elif tier == Tier.RED_HORROR:
			# Does NOT flee headlights! Waits for player's gaze to center on it.
			var gaze_locked: bool = gaze_cos >= cos(deg_to_rad(16.0)) and (illum > 0.05 or dist_cam < 42.0)
			if gaze_locked:
				slot["gaze_hold_t"] = float(slot["gaze_hold_t"]) + delta
				if float(slot["gaze_hold_t"]) >= 0.35:
					_trigger_red_horror_scare(slot, lada, player, exterior)
					flare_boost = 3.40
			else:
				slot["gaze_hold_t"] = maxf(0.0, float(slot["gaze_hold_t"]) - delta * 1.5)

	# Asymmetric crisp vertical eyelid blinks (Tier 0 & Tier 1 only; eerie & red stare unblinking!)
	var blink_l: float = 1.0
	var blink_r: float = 1.0
	if tier == Tier.WOLF_LYNX or tier == Tier.OWL:
		var bt: float = float(slot["blink_active_t"])
		if bt >= 0.0:
			bt += delta
			slot["blink_active_t"] = bt
			blink_l = _eval_blink_curve(bt)
			blink_r = _eval_blink_curve(bt - 0.018)
			if bt > 0.14:
				slot["blink_active_t"] = -1.0
		elif state == State.HOLD:
			var t1: float = float(slot["blink_timer_1"]) - delta
			var t2: float = float(slot["blink_timer_2"]) - delta
			slot["blink_timer_1"] = t1
			slot["blink_timer_2"] = t2
			if t1 <= 0.0 and t1 > -1.0:
				slot["blink_active_t"] = 0.0
				slot["blink_timer_1"] = -9.0
			elif t2 <= 0.0 and t2 > -1.0:
				slot["blink_active_t"] = 0.0
				slot["blink_timer_2"] = -9.0

	# Tier 3 red eyes faintly self-glow even in deep darkness so the player notices them at range
	var effective_illum: float = illum
	if tier == Tier.RED_HORROR:
		effective_illum = maxf(illum, 1.05) if int(slot["state"]) != State.RED_FLARE else 1.45

	var final_intensity: float = life_alpha * effective_illum
	slot["lifecycle_alpha"] = life_alpha
	slot["last_rendered_intensity"] = final_intensity

	piv.global_position = base_pos + (slot["slip_dir"] as Vector3) * float(slot["slip_offset"])
	_orient_pair_toward_cam(piv, cam_pos, float(slot["tilt_rad"]))

	mat_l.set_shader_parameter("intensity", final_intensity)
	mat_r.set_shader_parameter("intensity", final_intensity)
	mat_l.set_shader_parameter("flare_boost", flare_boost)
	mat_r.set_shader_parameter("flare_boost", flare_boost)
	mat_l.set_shader_parameter("blink_scale_y", blink_l)
	mat_r.set_shader_parameter("blink_scale_y", blink_r)


func _trigger_red_horror_scare(
	slot: Dictionary,
	lada: Lada2106Vehicle3D,
	player: TurbineHallPlayerController,
	exterior: ExteriorCompound3D
) -> void:
	slot["state"] = State.RED_FLARE
	slot["state_t"] = 0.0
	_red_horror_spent = true
	_red_scare_count += 1
	var eye_pos: Vector3 = slot["base_pos"] as Vector3

	# 1. Classic horror-movie jumpscare BANG + brief post-scare ambient silence duck
	if is_instance_valid(exterior):
		var arig: ExteriorAudioRig3D = exterior.get_audio_rig()
		if is_instance_valid(arig):
			arig.trigger_watcher_red_bang()

	# 2. Electrical headlight flicker + camera jolt (Lada if driven, else on-foot flashlight)
	if is_instance_valid(lada) and lada.is_driven():
		lada.trigger_headlight_flicker(0.55)
		lada.trigger_camera_jolt(1.0, 0.42)
	elif is_instance_valid(player):
		player.trigger_camera_jolt(1.0, 0.42)
		player.trigger_flashlight_flicker(0.50)

	# 3. Panic-flush nearby armed corvid roost into the night sky
	if is_instance_valid(_corvids_ref):
		_corvids_ref.trigger_panic_flush_near(eye_pos, 115.0, exterior)


func _eval_beam_retro(eye_pos: Vector3, cam_pos: Vector3, beam: Dictionary) -> float:
	if beam.is_empty() or not bool(beam.get("active", false)):
		return 0.0
	var origin: Vector3 = beam["origin"] as Vector3
	var dir: Vector3 = (beam["dir"] as Vector3).normalized()
	var mode: int = int(beam.get("mode", 1))
	var max_range: float = 150.0 if mode == 2 else 115.0
	var half_ang: float = float(beam["half_angle_rad"])
	var flicker_mult: float = float(beam.get("flicker_mult", 1.0))

	var to_eye: Vector3 = eye_pos - origin
	var dist: float = to_eye.length()
	if dist <= 0.1 or dist > max_range:
		return 0.0
	var light_dir: Vector3 = to_eye / dist
	var cone_cos: float = dir.dot(light_dir)
	var edge_cos: float = cos(half_ang * 1.28)
	var inner_cos: float = cos(half_ang * 0.48)
	var cone_f: float = clampf((cone_cos - edge_cos) / maxf(0.001, inner_cos - edge_cos), 0.0, 1.0)

	# Wide forward-hemisphere snow-scatter spill so eyes deep in the woods glint clearly on low beams too
	var sc_edge: float = cos(deg_to_rad(78.0))
	var sc_inner: float = cos(deg_to_rad(36.0))
	var scatter_f: float = clampf((cone_cos - sc_edge) / maxf(0.001, sc_inner - sc_edge), 0.0, 1.0)
	scatter_f = scatter_f * scatter_f * (3.0 - 2.0 * scatter_f) * 0.78

	var total_cone: float = maxf(cone_f, scatter_f)
	if total_cone <= 0.01:
		return 0.0

	var dist_f: float = clampf(1.0 - (dist / max_range), 0.0, 1.0)
	dist_f = pow(dist_f, 0.30)
	# Coaxial retro-reflection alignment (real tapetum lucidum glints brightest near viewer axis)
	var cam_to_eye: Vector3 = (eye_pos - cam_pos).normalized()
	var retro_f: float = clampf((cam_to_eye.dot(light_dir) - 0.72) / 0.28, 0.45, 1.0)
	var mode_boost: float = 1.45 if mode == 2 else 1.15
	return total_cone * dist_f * retro_f * mode_boost * flicker_mult


static func _eval_blink_curve(t: float) -> float:
	if t <= 0.0 or t >= 0.11:
		return 1.0
	# Asymmetric fast close (0.04s), slightly softer open (0.07s) down to 0.05
	if t < 0.04:
		return lerpf(1.0, 0.05, t / 0.04)
	return lerpf(0.05, 1.0, (t - 0.04) / 0.07)


static func _orient_pair_toward_cam(piv: Node3D, cam_pos: Vector3, tilt_rad: float) -> void:
	var to_cam: Vector3 = cam_pos - piv.global_position
	to_cam.y = 0.0
	if to_cam.length_squared() < 0.001:
		return
	var b: Basis = Basis.looking_at(-to_cam.normalized(), Vector3.UP)
	if absf(tilt_rad) > 0.001:
		b = b.rotated(b.z, tilt_rad)
	piv.global_transform = Transform3D(b, piv.global_position)
