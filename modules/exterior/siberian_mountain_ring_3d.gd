@tool
class_name SiberianMountainRing3D
extends Node3D

## 360-Degree Broad Ural/Siberian Massif & Dual-Layer Parallax Mountain Ring (Phase 4):
##   - Encloses valley basin: X in [-1636, +340], Z in [-820, +600] (corner R = 250m)
##   - Non-periodic domain-warped broad asymmetrical geological massifs (zero sawtooth sine spikes!)
##   - Gentle pine-clad lower foothills rising smoothly into terraced dark tiger_rock granite cliffs
##     and concave snow-filled gullies/couloirs (encoded in vertex COLOR.rg for crisp contrast)
##   - Second taller misty background mountain range (sd = 510..1580m, 230-430m tall) behind the inner
##     ring for genuine overlapping alpine parallax depth separated by atmospheric winter haze
##   - Carves a clean rock-walled bench around ТОННЕЛЬ №4 (-1640, 4.40, -112) without blocking the apron
##   - Analytical Jolt BoxShape3D perimeter boundary colliders (trimesh=0) + zero-leak _exit_tree()

const GRADE_Y: float = 4.40
const VALLEY_CENTER: Vector2 = Vector2(-648.0, -110.0)
const VALLEY_HALF: Vector2 = Vector2(988.0, 710.0)
const VALLEY_CORNER_R: float = 250.0
const TUNNEL_POS: Vector3 = Vector3(-1640.0, GRADE_Y, -112.0)

const PATH_MTN_SHADER: String = "res://modules/exterior/shaders/siberian_mountain_ridge.gdshader"
const PATH_SNOW2_DIFF: String = "res://assets/materials/polyhaven/snow_02/snow_02_diff_2k.png"
const PATH_SNOW2_NOR: String = "res://assets/materials/polyhaven/snow_02/snow_02_nor_gl_2k.png"
const PATH_SNOW2_ARM: String = "res://assets/materials/polyhaven/snow_02/snow_02_arm_2k.png"
const PATH_ROCK_DIFF: String = "res://assets/materials/polyhaven/tiger_rock/tiger_rock_diff_2k.png"
const PATH_ROCK_NOR: String = "res://assets/materials/polyhaven/tiger_rock/tiger_rock_nor_gl_2k.png"
const PATH_ROCK_ARM: String = "res://assets/materials/polyhaven/tiger_rock/tiger_rock_arm_2k.png"
const PATH_NOISE_TEX: String = "res://modules/turbine_hall/materials/wet_floor_puddle_noise_512.png"

var _mat_mountain: ShaderMaterial = null
var _mat_mountain_far: ShaderMaterial = null
var _owned_textures: Array[Texture2D] = []
var _static_body: StaticBody3D = null
var _proxy_count: int = 0


func setup_and_build() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_cleanup_resources()
	_proxy_count = 0

	_init_material()

	_static_body = StaticBody3D.new()
	_static_body.name = "MountainBoundaryProxies"
	_static_body.collision_layer = 1
	_static_body.collision_mask = 0
	add_child(_static_body)

	_build_mountain_ring_mesh()
	_build_far_background_range_mesh()
	_build_boundary_colliders()


func _exit_tree() -> void:
	_cleanup_resources()


func _cleanup_resources() -> void:
	for sm: ShaderMaterial in [_mat_mountain, _mat_mountain_far]:
		if sm != null:
			sm.set_shader_parameter("snow_albedo_tex", null)
			sm.set_shader_parameter("snow_normal_tex", null)
			sm.set_shader_parameter("snow_arm_tex", null)
			sm.set_shader_parameter("rock_albedo_tex", null)
			sm.set_shader_parameter("rock_normal_tex", null)
			sm.set_shader_parameter("rock_arm_tex", null)
			sm.set_shader_parameter("noise_tex", null)
	_mat_mountain = null
	_mat_mountain_far = null
	_owned_textures.clear()
	_static_body = null


func get_collision_proxy_count() -> int:
	return _proxy_count


func set_alert_tint(val: float) -> void:
	var t: float = clampf(val, 0.0, 1.0)
	if _mat_mountain != null:
		_mat_mountain.set_shader_parameter("alert_tint", t)
	if _mat_mountain_far != null:
		_mat_mountain_far.set_shader_parameter("alert_tint", t)


static func signed_valley_dist(x: float, z: float) -> float:
	var px: float = absf(x - VALLEY_CENTER.x) - (VALLEY_HALF.x - VALLEY_CORNER_R)
	var pz: float = absf(z - VALLEY_CENTER.y) - (VALLEY_HALF.y - VALLEY_CORNER_R)
	var out_v: Vector2 = Vector2(maxf(px, 0.0), maxf(pz, 0.0))
	return out_v.length() + minf(maxf(px, pz), 0.0) - VALLEY_CORNER_R


static func _smoothstep_f(e0: float, e1: float, x: float) -> float:
	var t: float = clampf((x - e0) / maxf(e1 - e0, 0.0001), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _mtn_hash2(ix: int, iz: int) -> float:
	var n: int = ix * 374761393 + iz * 668265263
	n = (n ^ (n >> 13)) * 1274126177
	n = n ^ (n >> 16)
	return float(n & 0x7fffffff) / 2147483647.0


static func _mtn_vnoise(x: float, z: float) -> float:
	var ix: int = int(floor(x))
	var iz: int = int(floor(z))
	var fx: float = x - float(ix)
	var fz: float = z - float(iz)
	var ux: float = fx * fx * fx * (fx * (fx * 6.0 - 15.0) + 10.0)
	var uz: float = fz * fz * fz * (fz * (fz * 6.0 - 15.0) + 10.0)
	var a: float = _mtn_hash2(ix, iz)
	var b: float = _mtn_hash2(ix + 1, iz)
	var c: float = _mtn_hash2(ix, iz + 1)
	var d: float = _mtn_hash2(ix + 1, iz + 1)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)


static func _mtn_fbm(x: float, z: float, octaves: int = 4) -> float:
	# Non-periodic rotated multi-octave value noise (zero axis-aligned grid or repeating sine spikes)
	var val: float = 0.0
	var amp: float = 0.52
	var norm: float = 0.0
	var px: float = x
	var pz: float = z
	for _oi: int in range(octaves):
		val += _mtn_vnoise(px, pz) * amp
		norm += amp
		var nx: float = (px * 0.7986355 - pz * 0.6018150) * 2.07 + 19.31
		var nz: float = (px * 0.6018150 + pz * 0.7986355) * 2.07 - 13.73
		px = nx
		pz = nz
		amp *= 0.49
	return val / maxf(norm, 0.0001)


static func _sample_massif_features(x: float, z: float, seed_off: float, scale_mult: float = 1.0) -> Vector3:
	## Returns Vector3(massif_h_norm, concave_gully_mask, terraced_cliff_mask)
	## Non-periodic domain-warped broad asymmetrical Ural/Siberian geological massifs.
	var sc: float = 0.00088 * scale_mult
	var warp_x: float = (_mtn_fbm(x * sc + 11.3 + seed_off, z * sc - 7.9 - seed_off, 3) - 0.5) * 340.0
	var warp_z: float = (_mtn_fbm(x * sc - 23.7 - seed_off, z * sc + 19.1 + seed_off, 3) - 0.5) * 340.0
	var wx: float = x + warp_x
	var wz: float = z + warp_z

	# 1. Broad asymmetrical massif domes & wide glacial passes (wavelength ~620-950m)
	var broad_body: float = _mtn_fbm(wx * 0.00142 * scale_mult + seed_off, wz * 0.00142 * scale_mult - seed_off * 0.7, 4)
	# Soft structural crest spine (gentle broad ridge rather than sharp shark-fin spikes!)
	var spine_n: float = _mtn_fbm(wx * 0.00215 * scale_mult - 4.7 + seed_off, wz * 0.00215 * scale_mult + 9.3, 3)
	var soft_crest: float = pow(clampf(1.0 - absf(spine_n * 2.0 - 1.0), 0.0, 1.0), 1.32)

	# Secondary broad shoulder spurs & buttresses
	var buttress: float = _mtn_fbm(wx * 0.0046 * scale_mult + 27.4, wz * 0.0046 * scale_mult - 31.8, 3)
	var base_raw: float = clampf(broad_body * 0.64 + soft_crest * 0.24 + buttress * 0.12, 0.0, 1.0)
	# Wide passes and broad flattened Ural summit domes
	var massif_h: float = _smoothstep_f(0.16, 0.90, base_raw)
	# Slight plateau/shoulder rounding on highest broad crowns
	massif_h = massif_h * (1.0 - 0.10 * _smoothstep_f(0.76, 1.0, massif_h))

	# 2. Geological terracing: alternating gentler snow ledges & steep exposed dark granite cliff risers
	var strata_warp: float = (_mtn_vnoise(wx * 0.0036 + 5.1, wz * 0.0036 - 8.2) - 0.5) * 0.72
	var strata_u: float = massif_h * 4.6 + strata_warp
	var strata_f: float = strata_u - floor(strata_u)
	var strata_step: float = floor(strata_u) + lerpf(strata_f, _smoothstep_f(0.22, 0.78, strata_f), 0.56)
	var terraced_h: float = clampf(lerpf(massif_h, (strata_step - strata_warp) / 4.6, 0.54), 0.0, 1.06)
	var cliff_band: float = _smoothstep_f(0.14, 0.44, strata_f) * (1.0 - _smoothstep_f(0.60, 0.88, strata_f))
	cliff_band *= _smoothstep_f(0.14, 0.36, terraced_h)

	# 3. Concave snow-filled erosion gullies / alpine couloirs slicing down massif flanks
	var g_warp_x: float = wx + (_mtn_vnoise(wx * 0.0045, wz * 0.0045) - 0.5) * 85.0
	var g_warp_z: float = wz + (_mtn_vnoise(wx * 0.0045 + 14.2, wz * 0.0045 - 6.7) - 0.5) * 85.0
	var g_n: float = _mtn_fbm(g_warp_x * 0.0066 + 41.2 + seed_off, g_warp_z * 0.0066 - 29.4, 3)
	var gully: float = pow(clampf(1.0 - absf(g_n * 2.0 - 1.0) * 2.10, 0.0, 1.0), 1.85)
	var gully_env: float = _smoothstep_f(0.12, 0.54, terraced_h) * (1.0 - _smoothstep_f(0.84, 1.02, terraced_h) * 0.40)
	gully *= gully_env
	terraced_h = maxf(terraced_h - gully * 0.125, 0.0)

	return Vector3(terraced_h, clampf(gully * 1.20, 0.0, 1.0), clampf(cliff_band * 1.18, 0.0, 1.0))


static func _sample_inner_point(x: float, z: float) -> Dictionary:
	var sd: float = signed_valley_dist(x, z)
	# Keep tunnel approach & deep interior bore carved East of X=-1649 while mountain cliff shoulders hug flanks up to X=-1624!
	var dz_tun: float = absf(z - TUNNEL_POS.z)
	var mouth_z_t: float = 1.0 - _smoothstep_f(11.5, 22.0, dz_tun)
	var tunnel_mouth_clear: float = _smoothstep_f(-1664.0, -1655.0, x) * mouth_z_t
	var near_tunnel_shoulders: bool = dz_tun < 148.0 and x < -1624.0

	if sd <= 0.0 and not near_tunnel_shoulders:
		return {
			"y": GRADE_Y - 0.09,
			"gully": 0.0,
			"cliff": 0.0,
		}

	var pos_sd: float = maxf(sd, 0.0)
	var feat: Vector3 = _sample_massif_features(x, z, 0.0, 1.0)
	var massif_h: float = feat.x
	var gully: float = feat.y
	var cliff: float = feat.z

	# Gentle pine-clad lower foothills (0..145m) rising smoothly into broad Ural/Siberian massifs (110..220m),
	# then descending cleanly behind sd > 560m so the taller distant background range rises behind inner saddles!
	var foothill_rise: float = _smoothstep_f(0.0, 145.0, pos_sd)
	var massif_rise: float = _smoothstep_f(48.0, 395.0, pos_sd)
	var back_slope: float = 1.0 - _smoothstep_f(540.0, 815.0, pos_sd) * 0.62

	# Broad West & North massif prominence (without needle spikes!)
	var west_boost: float = 1.0 + 0.24 * (1.0 - _smoothstep_f(-1720.0, -1150.0, x))
	var foothill_h: float = (18.0 + 20.0 * massif_h) * foothill_rise * (1.0 - massif_rise * 0.45)
	var peak_h: float = foothill_h + (56.0 + 168.0 * massif_h) * massif_rise * back_slope * west_boost

	# Broad continuous mountain shoulder behind ТОННЕЛЬ №4 bore (X <= -1645) and flanking foothills (X <= -1624)
	# Blended broadly across 148m Z-span so distant valley vistas show a continuous snow slope, never an abrupt tooth!
	if near_tunnel_shoulders:
		var back_t: float = 1.0 - _smoothstep_f(-1668.0, -1656.0, x)
		var deep_rise_t: float = 1.0 - _smoothstep_f(-1715.0, -1654.0, x)
		var side_z: float = _smoothstep_f(14.0, 26.0, dz_tun)
		var side_x: float = 1.0 - _smoothstep_f(-1646.0, -1626.0, x)
		var side_t: float = side_z * side_x
		var cliff_env: float = 1.0 - _smoothstep_f(58.0, 148.0, dz_tun)
		var mtn_ridge_var: float = 0.88 + 0.24 * _mtn_fbm(x * 0.022 + 3.1, z * 0.022 - 7.4, 3)
		var headwall_rock: float = (13.5 * back_t + 20.0 * deep_rise_t + 10.5 * side_t) * cliff_env * mtn_ridge_var
		if headwall_rock > peak_h:
			peak_h = headwall_rock
		var cut_rock: float = maxf(back_t, side_t) * (1.0 - _smoothstep_f(14.0, 34.0, dz_tun)) * (1.0 - _smoothstep_f(12.0, 42.0, pos_sd))
		cliff = maxf(cliff, clampf(cut_rock * 1.15, 0.0, 1.0))

	var h: float = peak_h * (1.0 - tunnel_mouth_clear)
	var base_y: float = GRADE_Y - 0.65 if tunnel_mouth_clear > 0.05 else GRADE_Y - 0.05
	return {
		"y": base_y + h,
		"gully": gully * (1.0 - tunnel_mouth_clear),
		"cliff": cliff * (1.0 - tunnel_mouth_clear),
	}


static func sample_mountain_y(x: float, z: float) -> float:
	var d: Dictionary = _sample_inner_point(x, z)
	return float(d["y"])


static func _sample_far_range_point(x: float, z: float, sd_far: float) -> Dictionary:
	# Independent taller misty background Ural/Siberian range (sd = 510..1580m, rising 210..425m above GRADE_Y)
	var feat: Vector3 = _sample_massif_features(x, z, 37.6, 0.72)
	var massif_h: float = feat.x
	var gully: float = feat.y
	var cliff: float = feat.z

	var front_rise: float = _smoothstep_f(510.0, 960.0, sd_far)
	var far_fall: float = 1.0 - _smoothstep_f(1240.0, 1600.0, sd_far) * 0.55
	var west_north_lift: float = 1.0 + 0.16 * _smoothstep_f(-950.0, -1950.0, x)
	var h: float = (155.0 + 265.0 * massif_h) * front_rise * far_fall * west_north_lift
	return {
		"y": GRADE_Y - 8.0 + h,
		"gully": gully,
		"cliff": cliff,
	}


func _init_material() -> void:
	_mat_mountain = ShaderMaterial.new()
	if ResourceLoader.exists(PATH_MTN_SHADER):
		_mat_mountain.shader = load(PATH_MTN_SHADER) as Shader

	for pair: Array in [
		[PATH_SNOW2_DIFF, "snow_albedo_tex"],
		[PATH_SNOW2_NOR, "snow_normal_tex"],
		[PATH_SNOW2_ARM, "snow_arm_tex"],
		[PATH_ROCK_DIFF, "rock_albedo_tex"],
		[PATH_ROCK_NOR, "rock_normal_tex"],
		[PATH_ROCK_ARM, "rock_arm_tex"],
		[PATH_NOISE_TEX, "noise_tex"],
	]:
		var p: String = str(pair[0])
		var param: String = str(pair[1])
		if ResourceLoader.exists(p):
			var t: Texture2D = load(p) as Texture2D
			if t != null:
				_mat_mountain.set_shader_parameter(param, t)
				_owned_textures.append(t)

	_mat_mountain.set_shader_parameter("snow_tile_m", 28.0)
	_mat_mountain.set_shader_parameter("rock_tile_m", 18.0)
	_mat_mountain.set_shader_parameter("snow_tint", Color(0.84, 0.90, 0.98, 1.0))
	_mat_mountain.set_shader_parameter("rock_tint", Color(0.30, 0.35, 0.42, 1.0))
	_mat_mountain.set_shader_parameter("foothill_tint", Color(0.095, 0.14, 0.15, 1.0))
	_mat_mountain.set_shader_parameter("far_range_haze", 0.0)
	_mat_mountain.set_shader_parameter("east_glow_strength", 0.34)
	_mat_mountain.set_shader_parameter("alert_tint", 0.0)

	_mat_mountain_far = _mat_mountain.duplicate() as ShaderMaterial
	_mat_mountain_far.set_shader_parameter("far_range_haze", 0.56)
	_mat_mountain_far.set_shader_parameter("far_haze_color", Color(0.135, 0.205, 0.305, 1.0))
	_mat_mountain_far.set_shader_parameter("east_glow_strength", 0.44)
	_mat_mountain_far.set_shader_parameter("alert_tint", 0.0)


func _build_perimeter_samples(n_ew: int, n_ns: int, n_corner: int, include_tunnel_detail: bool) -> Array[Dictionary]:
	var ix: float = VALLEY_HALF.x - VALLEY_CORNER_R
	var iz: float = VALLEY_HALF.y - VALLEY_CORNER_R
	var perimeter_pts: Array[Dictionary] = []

	# 1. East straight edge (z: -iz -> +iz, normal = +X)
	for i: int in range(n_ew):
		var z: float = lerpf(-iz, iz, float(i) / float(n_ew))
		perimeter_pts.append({"base": Vector2(VALLEY_CENTER.x + ix, VALLEY_CENTER.y + z), "n": Vector2(1.0, 0.0)})
	# 2. SE corner arc (angle 0 -> PI/2: +X -> +Z)
	for i: int in range(n_corner):
		var a: float = lerpf(0.0, PI * 0.5, float(i) / float(n_corner))
		perimeter_pts.append({"base": Vector2(VALLEY_CENTER.x + ix, VALLEY_CENTER.y + iz), "n": Vector2(cos(a), sin(a))})
	# 3. South straight edge (x: +ix -> -ix, normal = +Z)
	for i: int in range(n_ns):
		var x: float = lerpf(ix, -ix, float(i) / float(n_ns))
		perimeter_pts.append({"base": Vector2(VALLEY_CENTER.x + x, VALLEY_CENTER.y + iz), "n": Vector2(0.0, 1.0)})
	# 4. SW corner arc (angle PI/2 -> PI: +Z -> -X)
	for i: int in range(n_corner):
		var a: float = lerpf(PI * 0.5, PI, float(i) / float(n_corner))
		perimeter_pts.append({"base": Vector2(VALLEY_CENTER.x - ix, VALLEY_CENTER.y + iz), "n": Vector2(cos(a), sin(a))})
	# 5. West straight edge (z: +iz -> -iz, normal = -X) with fine Z-clustering around ТОННЕЛЬ №4 rock cut
	var west_z_vals: Array[float] = []
	for i: int in range(n_ew):
		var zw_c: float = lerpf(iz, -iz, float(i) / float(n_ew)) + VALLEY_CENTER.y
		if (not include_tunnel_detail) or absf(zw_c - TUNNEL_POS.z) > 40.0:
			west_z_vals.append(zw_c)
	if include_tunnel_detail:
		var tun_z_local: PackedFloat32Array = PackedFloat32Array([
			-72.0, -80.0, -88.0, -94.0, -99.0, -103.0, -107.5, -112.0, -116.5, -121.0, -125.0, -130.0, -136.0, -144.0, -152.0
		])
		for tz: float in tun_z_local:
			west_z_vals.append(tz)
	west_z_vals.sort()
	west_z_vals.reverse()
	for zw: float in west_z_vals:
		perimeter_pts.append({"base": Vector2(VALLEY_CENTER.x - ix, zw), "n": Vector2(-1.0, 0.0)})
	# 6. NW corner arc (angle PI -> 1.5*PI: -X -> -Z)
	for i: int in range(n_corner):
		var a: float = lerpf(PI, PI * 1.5, float(i) / float(n_corner))
		perimeter_pts.append({"base": Vector2(VALLEY_CENTER.x - ix, VALLEY_CENTER.y - iz), "n": Vector2(cos(a), sin(a))})
	# 7. North straight edge (x: -ix -> +ix, normal = -Z)
	for i: int in range(n_ns):
		var x: float = lerpf(-ix, ix, float(i) / float(n_ns))
		perimeter_pts.append({"base": Vector2(VALLEY_CENTER.x + x, VALLEY_CENTER.y - iz), "n": Vector2(0.0, -1.0)})
	# 8. NE corner arc (angle 1.5*PI -> TAU: -Z -> +X)
	for i: int in range(n_corner):
		var a: float = lerpf(PI * 1.5, TAU, float(i) / float(n_corner))
		perimeter_pts.append({"base": Vector2(VALLEY_CENTER.x + ix, VALLEY_CENTER.y - iz), "n": Vector2(cos(a), sin(a))})

	return perimeter_pts


func _build_mountain_ring_mesh() -> void:
	var perimeter_pts: Array[Dictionary] = _build_perimeter_samples(92, 116, 36, true)

	# Dense radial rings capturing clean tunnel rock cut + broad smooth Ural/Siberian massif slopes
	var sd_rings: PackedFloat32Array = PackedFloat32Array([
		-26.0, -14.0, -9.0, -5.0, -1.5, 0.0, 3.0, 7.0, 13.0, 17.5, 22.0, 26.5, 32.0, 46.0, 62.0, 82.0,
		104.0, 128.0, 154.0, 182.0, 212.0, 244.0, 278.0, 314.0, 352.0, 392.0,
		434.0, 478.0, 524.0, 574.0, 628.0, 686.0, 748.0, 815.0
	])

	var n_u: int = perimeter_pts.size()
	var n_r: int = sd_rings.size()
	var rings_v: Array[Array] = []
	var rings_c: Array[Array] = []
	for ri: int in range(n_r):
		var rad_off: float = VALLEY_CORNER_R + sd_rings[ri]
		var row_v: Array[Vector3] = []
		var row_c: Array[Color] = []
		for ui: int in range(n_u):
			var info: Dictionary = perimeter_pts[ui]
			var bp: Vector2 = info["base"] as Vector2
			var bn: Vector2 = info["n"] as Vector2
			var wx: float = bp.x + bn.x * rad_off
			var wz: float = bp.y + bn.y * rad_off
			var sample: Dictionary = _sample_inner_point(wx, wz)
			row_v.append(Vector3(wx, float(sample["y"]), wz))
			row_c.append(Color(float(sample["gully"]), float(sample["cliff"]), 0.0, 1.0))
		rings_v.append(row_v)
		rings_c.append(row_c)

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "SiberianMountainRingMesh"
	mi.mesh = _commit_ring_mesh(rings_v, rings_c, n_r, n_u)
	mi.material_override = _mat_mountain
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _build_far_background_range_mesh() -> void:
	## Second taller misty background mountain range behind the inner ring for overlapping alpine parallax.
	var perimeter_pts: Array[Dictionary] = _build_perimeter_samples(72, 92, 28, false)
	var sd_far_rings: PackedFloat32Array = PackedFloat32Array([
		510.0, 585.0, 665.0, 750.0, 840.0, 935.0, 1035.0, 1140.0, 1250.0, 1365.0, 1480.0, 1600.0
	])

	var n_u: int = perimeter_pts.size()
	var n_r: int = sd_far_rings.size()
	var rings_v: Array[Array] = []
	var rings_c: Array[Array] = []
	for ri: int in range(n_r):
		var sd_f: float = sd_far_rings[ri]
		var rad_off: float = VALLEY_CORNER_R + sd_f
		var row_v: Array[Vector3] = []
		var row_c: Array[Color] = []
		for ui: int in range(n_u):
			var info: Dictionary = perimeter_pts[ui]
			var bp: Vector2 = info["base"] as Vector2
			var bn: Vector2 = info["n"] as Vector2
			var wx: float = bp.x + bn.x * rad_off
			var wz: float = bp.y + bn.y * rad_off
			var sample: Dictionary = _sample_far_range_point(wx, wz, sd_f)
			row_v.append(Vector3(wx, float(sample["y"]), wz))
			row_c.append(Color(float(sample["gully"]), float(sample["cliff"]), 1.0, 1.0))
		rings_v.append(row_v)
		rings_c.append(row_c)

	var mi_far: MeshInstance3D = MeshInstance3D.new()
	mi_far.name = "SiberianFarMountainRangeMesh"
	mi_far.mesh = _commit_ring_mesh(rings_v, rings_c, n_r, n_u)
	mi_far.material_override = _mat_mountain_far
	mi_far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi_far)


static func _commit_ring_mesh(rings_v: Array[Array], rings_c: Array[Array], n_r: int, n_u: int) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ri: int in range(n_r - 1):
		var r0: Array[Vector3] = rings_v[ri] as Array[Vector3]
		var r1: Array[Vector3] = rings_v[ri + 1] as Array[Vector3]
		var c0: Array[Color] = rings_c[ri] as Array[Color]
		var c1: Array[Color] = rings_c[ri + 1] as Array[Color]
		for ui: int in range(n_u):
			var ni: int = (ui + 1) % n_u
			var p00: Vector3 = r0[ui]
			var p10: Vector3 = r0[ni]
			var p11: Vector3 = r1[ni]
			var p01: Vector3 = r1[ui]
			var col00: Color = c0[ui]
			var col10: Color = c0[ni]
			var col11: Color = c1[ni]
			var col01: Color = c1[ui]
			# Upward-facing winding matching ForestApproachRoad3D (+Y up)
			st.set_color(col00); st.set_uv(Vector2(p00.x, p00.z)); st.add_vertex(p00)
			st.set_color(col11); st.set_uv(Vector2(p11.x, p11.z)); st.add_vertex(p11)
			st.set_color(col10); st.set_uv(Vector2(p10.x, p10.z)); st.add_vertex(p10)

			st.set_color(col00); st.set_uv(Vector2(p00.x, p00.z)); st.add_vertex(p00)
			st.set_color(col01); st.set_uv(Vector2(p01.x, p01.z)); st.add_vertex(p01)
			st.set_color(col11); st.set_uv(Vector2(p11.x, p11.z)); st.add_vertex(p11)

	st.generate_normals()
	st.generate_tangents()
	return st.commit()


func _build_boundary_colliders() -> void:
	# Analytical Jolt BoxShape3D boundary walls tucked along the perimeter tree/foothill belt
	# West wall splits cleanly around the Blocked Tunnel opening (Tunnel itself supplies the rockslide blocker!)
	_add_box_proxy("BoundaryWestNorth", Vector3(12.0, 28.0, 710.0), Vector3(-1642.0, GRADE_Y + 12.0, -476.0))
	_add_box_proxy("BoundaryWestSouth", Vector3(12.0, 28.0, 700.0), Vector3(-1642.0, GRADE_Y + 12.0, 250.0))
	_add_box_proxy("BoundaryEast", Vector3(12.0, 28.0, 1460.0), Vector3(346.0, GRADE_Y + 12.0, -110.0))
	_add_box_proxy("BoundaryNorth", Vector3(2020.0, 28.0, 12.0), Vector3(-648.0, GRADE_Y + 12.0, -826.0))
	_add_box_proxy("BoundarySouth", Vector3(2020.0, 28.0, 12.0), Vector3(-648.0, GRADE_Y + 12.0, 606.0))

	# 4 Diagonal corner chamfer colliders matching VALLEY_CORNER_R = 250m
	var cx: float = VALLEY_CENTER.x
	var cz: float = VALLEY_CENTER.y
	var ix: float = VALLEY_HALF.x - VALLEY_CORNER_R
	var iz: float = VALLEY_HALF.y - VALLEY_CORNER_R
	var diag: float = VALLEY_CORNER_R - 6.0
	for c_spec: Array in [
		["CornerNE", cx + ix + diag * 0.707, cz - iz - diag * 0.707, -45.0],
		["CornerSE", cx + ix + diag * 0.707, cz + iz + diag * 0.707, 45.0],
		["CornerSW", cx - ix - diag * 0.707, cz + iz + diag * 0.707, -45.0],
		["CornerNW", cx - ix - diag * 0.707, cz - iz - diag * 0.707, 45.0],
	]:
		_add_box_proxy(str(c_spec[0]), Vector3(360.0, 28.0, 12.0), Vector3(float(c_spec[1]), GRADE_Y + 12.0, float(c_spec[2])), Vector3(0.0, float(c_spec[3]), 0.0))


func _add_box_proxy(p_name: String, size: Vector3, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = p_name
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = pos
	cs.rotation_degrees = rot_deg
	_static_body.add_child(cs)
	_proxy_count += 1
