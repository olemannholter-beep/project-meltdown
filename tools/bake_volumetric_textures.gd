extends SceneTree

## Deterministic native Godot 4.7 baker for Sector 84 Volumetric & Steam Upgrade textures:
##   1. res://shared/volumetrics/fog_noise_3d_64.res           (64^3 seamless tileable ImageTexture3D, R8)
##   2. res://shared/volumetrics/soviet_clerestory_mullion_gobo_128.png (128x128 soft dusty Soviet multi-pane gobo)
##   3. res://shared/volumetrics/steam_billow_erosion_256.png  (256x256 seamless tileable RGBA8 billow/erosion map)

const OUT_DIR: String = "res://shared/volumetrics"
const PATH_FOG_NOISE_3D_PNG: String = "res://shared/volumetrics/fog_noise_3d_64.png"
const PATH_GOBO_128: String = "res://shared/volumetrics/soviet_clerestory_mullion_gobo_128.png"
const PATH_STEAM_256: String = "res://shared/volumetrics/steam_billow_erosion_256.png"
const PATH_LOUVER_GOBO_256: String = "res://shared/volumetrics/soviet_louver_fluorescent_gobo_256.png"
const PATH_HIGHBAY_GOBO_256: String = "res://shared/volumetrics/soviet_highbay_cage_gobo_256.png"
const PATH_DESK_IES_GOBO_256: String = "res://shared/volumetrics/soviet_desk_lamp_ies_256.png"


func _initialize() -> void:
	var abs_dir: String = ProjectSettings.globalize_path(OUT_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)

	print("[BAKE-VOL] 1/6 Baking 64^3 seamless 3D volumetric fog noise...")
	_bake_fog_noise_3d_64()

	print("[BAKE-VOL] 2/6 Baking 128x128 dusty Soviet clerestory window-mullion gobo...")
	_bake_clerestory_gobo_128()

	print("[BAKE-VOL] 3/6 Baking 256x256 seamless RGBA8 steam billow/erosion texture...")
	_bake_steam_billow_256()

	print("[BAKE-VOL] 4/6 Baking 256x256 Soviet louver fluorescent gobo...")
	_bake_louver_fluorescent_gobo_256()

	print("[BAKE-VOL] 5/6 Baking 256x256 Soviet RSP high-bay cage gobo...")
	_bake_highbay_cage_gobo_256()

	print("[BAKE-VOL] 6/6 Baking 256x256 Soviet desk lamp IES gobo...")
	_bake_desk_lamp_ies_gobo_256()

	print("[BAKE-VOL] All 6 textures baked successfully.")
	quit(0)


static func _hash_float(idx: int, seed_v: int) -> float:
	var n: int = (idx * 374761393 + seed_v * 668265263) & 0x7FFFFFFF
	n = ((n ^ (n >> 13)) * 1274126177) & 0x7FFFFFFF
	n = n ^ (n >> 16)
	return float(n & 0x00FFFFFF) / 16777215.0


static func _fade(t: float) -> float:
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)


static func _build_periodic_value_grid_3d(period: int, seed_v: int) -> PackedFloat32Array:
	var total: int = period * period * period
	var grid: PackedFloat32Array = PackedFloat32Array()
	grid.resize(total)
	for i: int in range(total):
		grid[i] = _hash_float(i + 17, seed_v)
	return grid


static func _sample_periodic_3d(
	grid: PackedFloat32Array,
	period: int,
	x_norm: float,
	y_norm: float,
	z_norm: float
) -> float:
	var px: float = x_norm * float(period)
	var py: float = y_norm * float(period)
	var pz: float = z_norm * float(period)
	var ix0: int = int(floor(px)) % period
	var iy0: int = int(floor(py)) % period
	var iz0: int = int(floor(pz)) % period
	if ix0 < 0:
		ix0 += period
	if iy0 < 0:
		iy0 += period
	if iz0 < 0:
		iz0 += period
	var ix1: int = (ix0 + 1) % period
	var iy1: int = (iy0 + 1) % period
	var iz1: int = (iz0 + 1) % period
	var fx: float = _fade(px - floor(px))
	var fy: float = _fade(py - floor(py))
	var fz: float = _fade(pz - floor(pz))

	var p2: int = period * period
	var c000: float = grid[iz0 * p2 + iy0 * period + ix0]
	var c100: float = grid[iz0 * p2 + iy0 * period + ix1]
	var c010: float = grid[iz0 * p2 + iy1 * period + ix0]
	var c110: float = grid[iz0 * p2 + iy1 * period + ix1]
	var c001: float = grid[iz1 * p2 + iy0 * period + ix0]
	var c101: float = grid[iz1 * p2 + iy0 * period + ix1]
	var c011: float = grid[iz1 * p2 + iy1 * period + ix0]
	var c111: float = grid[iz1 * p2 + iy1 * period + ix1]

	var x00: float = lerpf(c000, c100, fx)
	var x10: float = lerpf(c010, c110, fx)
	var x01: float = lerpf(c001, c101, fx)
	var x11: float = lerpf(c011, c111, fx)
	var y0: float = lerpf(x00, x10, fy)
	var y1: float = lerpf(x01, x11, fy)
	return lerpf(y0, y1, fz)


static func _build_worley_points_3d(period: int, seed_v: int) -> PackedVector3Array:
	var total: int = period * period * period
	var pts: PackedVector3Array = PackedVector3Array()
	pts.resize(total)
	for iz: int in range(period):
		for iy: int in range(period):
			for ix: int in range(period):
				var idx: int = iz * period * period + iy * period + ix
				var jx: float = 0.15 + 0.70 * _hash_float(idx * 3 + 1, seed_v)
				var jy: float = 0.15 + 0.70 * _hash_float(idx * 3 + 2, seed_v)
				var jz: float = 0.15 + 0.70 * _hash_float(idx * 3 + 3, seed_v)
				pts[idx] = Vector3(float(ix) + jx, float(iy) + jy, float(iz) + jz)
	return pts


static func _sample_periodic_worley_3d(
	pts: PackedVector3Array,
	period: int,
	x_norm: float,
	y_norm: float,
	z_norm: float
) -> float:
	var px: float = x_norm * float(period)
	var py: float = y_norm * float(period)
	var pz: float = z_norm * float(period)
	var cx: int = int(floor(px))
	var cy: int = int(floor(py))
	var cz: int = int(floor(pz))
	var min_d2: float = 9.0
	var p2: int = period * period
	var pf: float = float(period)
	for dz: int in range(-1, 2):
		var nz: int = cz + dz
		var wz: int = posmod(nz, period)
		var off_z: float = float(nz - wz)
		for dy: int in range(-1, 2):
			var ny: int = cy + dy
			var wy: int = posmod(ny, period)
			var off_y: float = float(ny - wy)
			for dx: int in range(-1, 2):
				var nx: int = cx + dx
				var wx: int = posmod(nx, period)
				var off_x: float = float(nx - wx)
				var p: Vector3 = pts[wz * p2 + wy * period + wx]
				var vx: float = (p.x + off_x) - px
				var vy: float = (p.y + off_y) - py
				var vz: float = (p.z + off_z) - pz
				var d2: float = vx * vx + vy * vy + vz * vz
				if d2 < min_d2:
					min_d2 = d2
	var _unused: float = pf
	var d: float = sqrt(min_d2)
	return clampf(1.0 - d * 0.92, 0.0, 1.0)


func _bake_fog_noise_3d_64() -> void:
	const N: int = 64
	var g4: PackedFloat32Array = _build_periodic_value_grid_3d(4, 1984)
	var g8: PackedFloat32Array = _build_periodic_value_grid_3d(8, 2084)
	var g16: PackedFloat32Array = _build_periodic_value_grid_3d(16, 3184)
	var w4: PackedVector3Array = _build_worley_points_3d(4, 4284)

	var inv_n: float = 1.0 / float(N)
	var min_v: float = 10.0
	var max_v: float = -10.0
	var raw_vals: PackedFloat32Array = PackedFloat32Array()
	raw_vals.resize(N * N * N)

	var ptr: int = 0
	for iz: int in range(N):
		var zn: float = float(iz) * inv_n
		for iy: int in range(N):
			var yn: float = float(iy) * inv_n
			for ix: int in range(N):
				var xn: float = float(ix) * inv_n
				var f4: float = _sample_periodic_3d(g4, 4, xn, yn, zn)
				var f8: float = _sample_periodic_3d(g8, 8, xn, yn, zn)
				var f16: float = _sample_periodic_3d(g16, 16, xn, yn, zn)
				var billow: float = _sample_periodic_worley_3d(w4, 4, xn, yn, zn)
				# Perlin-Worley atmospheric billow blend: soft billowing puffs with fine curled wisps
				var v: float = f4 * 0.44 + f8 * 0.24 + f16 * 0.10 + billow * 0.22
				raw_vals[ptr] = v
				if v < min_v:
					min_v = v
				if v > max_v:
					max_v = v
				ptr += 1

	var span: float = maxf(max_v - min_v, 0.0001)
	# Pack all 64 slices into an 8x8 tile atlas (512x512 L8 PNG) imported via Godot 3d_texture importer (64x64x64)!
	const TILES: int = 8
	const ATLAS_W: int = N * TILES
	var atlas_bytes: PackedByteArray = PackedByteArray()
	atlas_bytes.resize(ATLAS_W * ATLAS_W)
	ptr = 0
	for iz: int in range(N):
		var tx: int = (iz % TILES) * N
		var ty: int = (iz / TILES) * N
		for iy: int in range(N):
			var dst_row: int = (ty + iy) * ATLAS_W + tx
			for ix: int in range(N):
				var norm_v: float = clampf((raw_vals[ptr] - min_v) / span, 0.0, 1.0)
				norm_v = smoothstep(0.04, 0.96, norm_v)
				atlas_bytes[dst_row + ix] = int(round(norm_v * 255.0))
				ptr += 1

	var atlas_img: Image = Image.create_from_data(ATLAS_W, ATLAS_W, false, Image.FORMAT_L8, atlas_bytes)
	var err: Error = atlas_img.save_png(ProjectSettings.globalize_path(PATH_FOG_NOISE_3D_PNG))
	print("[BAKE-VOL] saved ", PATH_FOG_NOISE_3D_PNG, " (8x8 slices = 64^3) err=", err, " range=", snappedf(min_v, 0.001), "..", snappedf(max_v, 0.001))


static func _build_periodic_grid_2d(period: int, seed_v: int) -> PackedFloat32Array:
	var total: int = period * period
	var grid: PackedFloat32Array = PackedFloat32Array()
	grid.resize(total)
	for i: int in range(total):
		grid[i] = _hash_float(i + 29, seed_v)
	return grid


static func _sample_periodic_2d(grid: PackedFloat32Array, period: int, x_norm: float, y_norm: float) -> float:
	var px: float = x_norm * float(period)
	var py: float = y_norm * float(period)
	var ix0: int = posmod(int(floor(px)), period)
	var iy0: int = posmod(int(floor(py)), period)
	var ix1: int = (ix0 + 1) % period
	var iy1: int = (iy0 + 1) % period
	var fx: float = _fade(px - floor(px))
	var fy: float = _fade(py - floor(py))
	var c00: float = grid[iy0 * period + ix0]
	var c10: float = grid[iy0 * period + ix1]
	var c01: float = grid[iy1 * period + ix0]
	var c11: float = grid[iy1 * period + ix1]
	return lerpf(lerpf(c00, c10, fx), lerpf(c01, c11, fx), fy)


static func _build_worley_points_2d(period: int, seed_v: int) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	pts.resize(period * period)
	for iy: int in range(period):
		for ix: int in range(period):
			var idx: int = iy * period + ix
			var jx: float = 0.14 + 0.72 * _hash_float(idx * 2 + 1, seed_v)
			var jy: float = 0.14 + 0.72 * _hash_float(idx * 2 + 2, seed_v)
			pts[idx] = Vector2(float(ix) + jx, float(iy) + jy)
	return pts


static func _sample_periodic_worley_2d(pts: PackedVector2Array, period: int, x_norm: float, y_norm: float) -> float:
	var px: float = x_norm * float(period)
	var py: float = y_norm * float(period)
	var cx: int = int(floor(px))
	var cy: int = int(floor(py))
	var min_d2: float = 9.0
	for dy: int in range(-1, 2):
		var ny: int = cy + dy
		var wy: int = posmod(ny, period)
		var off_y: float = float(ny - wy)
		for dx: int in range(-1, 2):
			var nx: int = cx + dx
			var wx: int = posmod(nx, period)
			var off_x: float = float(nx - wx)
			var p: Vector2 = pts[wy * period + wx]
			var vx: float = (p.x + off_x) - px
			var vy: float = (p.y + off_y) - py
			var d2: float = vx * vx + vy * vy
			if d2 < min_d2:
				min_d2 = d2
	return clampf(1.0 - sqrt(min_d2) * 0.95, 0.0, 1.0)


func _bake_clerestory_gobo_128() -> void:
	const S: int = 128
	var buf: PackedFloat32Array = PackedFloat32Array()
	buf.resize(S * S)

	var dust_lo: PackedFloat32Array = _build_periodic_grid_2d(6, 5184)
	var dust_hi: PackedFloat32Array = _build_periodic_grid_2d(14, 6284)

	# Bold 3 vertical panes x 2 horizontal tiers of Soviet industrial steel clerestory mullions
	# Sized so dark steel muntin/transom bars survive Godot 4.7 projector mipmaps & 96^3 froxel filtering!
	for iy: int in range(S):
		var v: float = (float(iy) + 0.5) / float(S)
		var dy: float = (v - 0.5) * 2.0
		for ix: int in range(S):
			var u: float = (float(ix) + 0.5) / float(S)
			var dx: float = (u - 0.5) * 2.0

			# Outer circular aperture mask (zero hard square clipping on SpotLight3D cone!)
			var r: float = sqrt(dx * dx + dy * dy)
			var outer_mask: float = 1.0 - smoothstep(0.74, 0.96, r)

			# Rectangular clerestory window frame opening inside the spotlight disc
			var rect_x: float = 1.0 - smoothstep(0.80, 0.92, absf(dx))
			var rect_y: float = 1.0 - smoothstep(0.66, 0.82, absf(dy))
			var frame_mask: float = outer_mask * rect_x * rect_y

			# Bold industrial steel mullions (3 panes across [-0.84..+0.84], 2 tiers vertically [-0.72..+0.72])
			var pane_u: float = (dx + 0.84) / 1.68 * 3.0
			var pane_v: float = (dy + 0.72) / 1.44 * 2.0
			var frac_u: float = absf(pane_u - round(pane_u))
			var frac_v: float = absf(pane_v - round(pane_v))

			# Strong dark structural steel mullions (deep 0.0 center -> soft dusty edge)
			var bar_v: float = smoothstep(0.115, 0.195, frac_u)
			var bar_h: float = smoothstep(0.105, 0.185, frac_v)
			# Subtle wire-glass dust & grime variation per pane
			var pane_id: int = int(floor(clampf(pane_u, 0.0, 2.99))) + int(floor(clampf(pane_v, 0.0, 1.99))) * 5
			var pane_trans: float = 0.80 + 0.20 * _hash_float(pane_id + 11, 7384)
			var dust_n: float = _sample_periodic_2d(dust_lo, 6, u, v) * 0.65 + _sample_periodic_2d(dust_hi, 14, u, v) * 0.35
			var grime_mod: float = lerpf(0.76, 1.05, dust_n)

			# Deep dark mullions (0.015 minimum) so real shadow-sliced shafts read clearly in volumetric fog!
			var mullion_pass: float = lerpf(0.015, 1.0, bar_v * bar_h)
			var val: float = clampf(frame_mask * mullion_pass * pane_trans * grime_mod, 0.0, 1.0)
			buf[iy * S + ix] = val

	# Single gentle 1-px separable soft blur (keeps dusty atmospheric edges without erasing mullion slices!)
	buf = _blur_separable_2d(buf, S, 1)

	# Enforce strict 0.0 at extreme border pixels so texture clamp never leaks light outside spotlight cone
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(S * S * 3)
	for iy: int in range(S):
		var v: float = (float(iy) + 0.5) / float(S)
		var dy: float = (v - 0.5) * 2.0
		for ix: int in range(S):
			var u: float = (float(ix) + 0.5) / float(S)
			var dx: float = (u - 0.5) * 2.0
			var edge_clamp: float = 1.0 - smoothstep(0.88, 0.98, sqrt(dx * dx + dy * dy))
			var lum: float = clampf(buf[iy * S + ix] * edge_clamp, 0.0, 1.0)
			var b: int = int(round(lum * 255.0))
			var p: int = (iy * S + ix) * 3
			bytes[p] = b
			bytes[p + 1] = b
			bytes[p + 2] = b

	var img: Image = Image.create_from_data(S, S, false, Image.FORMAT_RGB8, bytes)
	var err: Error = img.save_png(ProjectSettings.globalize_path(PATH_GOBO_128))
	print("[BAKE-VOL] saved ", PATH_GOBO_128, " err=", err)


static func _blur_separable_2d(src: PackedFloat32Array, size: int, radius: int) -> PackedFloat32Array:
	var tmp: PackedFloat32Array = PackedFloat32Array()
	tmp.resize(size * size)
	var dst: PackedFloat32Array = PackedFloat32Array()
	dst.resize(size * size)
	var inv_w: float = 1.0 / float(radius * 2 + 1)

	for iy: int in range(size):
		var row_off: int = iy * size
		for ix: int in range(size):
			var acc: float = 0.0
			for k: int in range(-radius, radius + 1):
				var sx: int = clampi(ix + k, 0, size - 1)
				acc += src[row_off + sx]
			tmp[row_off + ix] = acc * inv_w

	for iy: int in range(size):
		for ix: int in range(size):
			var acc: float = 0.0
			for k: int in range(-radius, radius + 1):
				var sy: int = clampi(iy + k, 0, size - 1)
				acc += tmp[sy * size + ix]
			dst[iy * size + ix] = acc * inv_w

	return dst


func _bake_steam_billow_256() -> void:
	const S: int = 256
	var inv_s: float = 1.0 / float(S)

	# R: Coarse smooth billow body (periods 3, 6 + Worley 4)
	var r3: PackedFloat32Array = _build_periodic_grid_2d(3, 8101)
	var r6: PackedFloat32Array = _build_periodic_grid_2d(6, 8102)
	var rw4: PackedVector2Array = _build_worley_points_2d(4, 8103)

	# G: Fine curling wisp filaments (periods 6, 12, 24)
	var g6: PackedFloat32Array = _build_periodic_grid_2d(6, 8201)
	var g12: PackedFloat32Array = _build_periodic_grid_2d(12, 8202)
	var g24: PackedFloat32Array = _build_periodic_grid_2d(24, 8203)

	# B: Uncorrelated domain-warped erosion field (periods 4, 8, 16 + Worley 6)
	var b4: PackedFloat32Array = _build_periodic_grid_2d(4, 8301)
	var b8: PackedFloat32Array = _build_periodic_grid_2d(8, 8302)
	var b16: PackedFloat32Array = _build_periodic_grid_2d(16, 8303)
	var bw6: PackedVector2Array = _build_worley_points_2d(6, 8304)

	# A: Soft puff thickness modulation (periods 2, 4, 8)
	var a2: PackedFloat32Array = _build_periodic_grid_2d(2, 8401)
	var a4: PackedFloat32Array = _build_periodic_grid_2d(4, 8402)
	var a8: PackedFloat32Array = _build_periodic_grid_2d(8, 8403)

	var rr: PackedFloat32Array = PackedFloat32Array()
	var gg: PackedFloat32Array = PackedFloat32Array()
	var bb: PackedFloat32Array = PackedFloat32Array()
	var aa: PackedFloat32Array = PackedFloat32Array()
	rr.resize(S * S)
	gg.resize(S * S)
	bb.resize(S * S)
	aa.resize(S * S)

	var r_min: float = 10.0; var r_max: float = -10.0
	var g_min: float = 10.0; var g_max: float = -10.0
	var b_min: float = 10.0; var b_max: float = -10.0
	var a_min: float = 10.0; var a_max: float = -10.0

	var ptr: int = 0
	for iy: int in range(S):
		var v: float = float(iy) * inv_s
		for ix: int in range(S):
			var u: float = float(ix) * inv_s

			# Subtle periodic domain warp for organic curling billows (100% tileable!)
			var wx: float = (_sample_periodic_2d(g6, 6, u + 0.17, v + 0.41) - 0.5) * 0.14
			var wy: float = (_sample_periodic_2d(b4, 4, u + 0.63, v + 0.29) - 0.5) * 0.14
			var wu: float = fposmod(u + wx, 1.0)
			var wv: float = fposmod(v + wy, 1.0)

			var vr: float = (
				_sample_periodic_2d(r3, 3, wu, wv) * 0.45
				+ _sample_periodic_2d(r6, 6, wu, wv) * 0.25
				+ _sample_periodic_worley_2d(rw4, 4, wu, wv) * 0.30
			)
			var vg: float = (
				_sample_periodic_2d(g6, 6, wu, wv) * 0.48
				+ _sample_periodic_2d(g12, 12, wu, wv) * 0.34
				+ _sample_periodic_2d(g24, 24, u, v) * 0.18
			)
			var vb: float = (
				_sample_periodic_2d(b4, 4, fposmod(u - wy * 0.8, 1.0), fposmod(v + wx * 0.8, 1.0)) * 0.38
				+ _sample_periodic_2d(b8, 8, wu, wv) * 0.26
				+ _sample_periodic_2d(b16, 16, u, v) * 0.14
				+ _sample_periodic_worley_2d(bw6, 6, wu, wv) * 0.22
			)
			var va: float = (
				_sample_periodic_2d(a2, 2, u, v) * 0.50
				+ _sample_periodic_2d(a4, 4, wu, wv) * 0.32
				+ _sample_periodic_2d(a8, 8, wu, wv) * 0.18
			)

			rr[ptr] = vr; gg[ptr] = vg; bb[ptr] = vb; aa[ptr] = va
			if vr < r_min: r_min = vr
			if vr > r_max: r_max = vr
			if vg < g_min: g_min = vg
			if vg > g_max: g_max = vg
			if vb < b_min: b_min = vb
			if vb > b_max: b_max = vb
			if va < a_min: a_min = va
			if va > a_max: a_max = va
			ptr += 1

	var r_span: float = maxf(r_max - r_min, 0.0001)
	var g_span: float = maxf(g_max - g_min, 0.0001)
	var b_span: float = maxf(b_max - b_min, 0.0001)
	var a_span: float = maxf(a_max - a_min, 0.0001)

	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(S * S * 4)
	for i: int in range(S * S):
		var o: int = i * 4
		bytes[o] = int(round(clampf((rr[i] - r_min) / r_span, 0.0, 1.0) * 255.0))
		bytes[o + 1] = int(round(clampf((gg[i] - g_min) / g_span, 0.0, 1.0) * 255.0))
		bytes[o + 2] = int(round(clampf((bb[i] - b_min) / b_span, 0.0, 1.0) * 255.0))
		bytes[o + 3] = int(round(clampf((aa[i] - a_min) / a_span, 0.0, 1.0) * 255.0))

	var img: Image = Image.create_from_data(S, S, false, Image.FORMAT_RGBA8, bytes)
	var err: Error = img.save_png(ProjectSettings.globalize_path(PATH_STEAM_256))
	print("[BAKE-VOL] saved ", PATH_STEAM_256, " err=", err)


static func _save_gobo_rgb8(buf: PackedFloat32Array, size: int, edge_start: float, edge_end: float, out_path: String) -> void:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(size * size * 3)
	for iy: int in range(size):
		var v: float = (float(iy) + 0.5) / float(size)
		var dy: float = (v - 0.5) * 2.0
		for ix: int in range(size):
			var u: float = (float(ix) + 0.5) / float(size)
			var dx: float = (u - 0.5) * 2.0
			var edge_clamp: float = 1.0 - smoothstep(edge_start, edge_end, sqrt(dx * dx + dy * dy))
			var lum: float = clampf(buf[iy * size + ix] * edge_clamp, 0.0, 1.0)
			var b: int = int(round(lum * 255.0))
			var p: int = (iy * size + ix) * 3
			bytes[p] = b
			bytes[p + 1] = b
			bytes[p + 2] = b
	var img: Image = Image.create_from_data(size, size, false, Image.FORMAT_RGB8, bytes)
	var err: Error = img.save_png(ProjectSettings.globalize_path(out_path))
	print("[BAKE-VOL] saved ", out_path, " err=", err)


func _bake_louver_fluorescent_gobo_256() -> void:
	const S: int = 256
	var buf: PackedFloat32Array = PackedFloat32Array()
	buf.resize(S * S)

	var dust_lo: PackedFloat32Array = _build_periodic_grid_2d(6, 9101)
	var dust_hi: PackedFloat32Array = _build_periodic_grid_2d(16, 9102)

	for iy: int in range(S):
		var v: float = (float(iy) + 0.5) / float(S)
		var dy: float = (v - 0.5) * 2.0
		for ix: int in range(S):
			var u: float = (float(ix) + 0.5) / float(S)
			var dx: float = (u - 0.5) * 2.0

			var r: float = sqrt(dx * dx + dy * dy)
			var outer_mask: float = 1.0 - smoothstep(0.86, 0.98, r)

			# Broad dual-tube reflector aperture preserving side-wall illumination
			var rect_x: float = 1.0 - smoothstep(0.68, 0.96, absf(dx))
			var rect_y: float = 1.0 - smoothstep(0.76, 0.98, absf(dy))
			var dual_tube: float = 0.88 + 0.12 * cos(clampf(dx * 4.4, -PI, PI))

			# 4 subtle transverse wire-cage rib dips (~0.76 transmission)
			var rib_phase: float = absf(dy - round(dy / 0.36) * 0.36)
			var rib_mask: float = lerpf(0.76, 1.0, smoothstep(0.014, 0.060, rib_phase))

			var dust_n: float = _sample_periodic_2d(dust_lo, 6, u, v) * 0.60 + _sample_periodic_2d(dust_hi, 16, u, v) * 0.40
			var grime: float = lerpf(0.88, 1.0, dust_n)

			buf[iy * S + ix] = clampf(outer_mask * rect_x * rect_y * dual_tube * rib_mask * grime, 0.0, 1.0)

	buf = _blur_separable_2d(buf, S, 2)
	_save_gobo_rgb8(buf, S, 0.86, 0.96, PATH_LOUVER_GOBO_256)


func _bake_highbay_cage_gobo_256() -> void:
	const S: int = 256
	var buf: PackedFloat32Array = PackedFloat32Array()
	buf.resize(S * S)

	var dust_lo: PackedFloat32Array = _build_periodic_grid_2d(6, 9201)
	var dust_hi: PackedFloat32Array = _build_periodic_grid_2d(14, 9202)

	for iy: int in range(S):
		var v: float = (float(iy) + 0.5) / float(S)
		var dy: float = (v - 0.5) * 2.0
		for ix: int in range(S):
			var u: float = (float(ix) + 0.5) / float(S)
			var dx: float = (u - 0.5) * 2.0

			var r: float = sqrt(dx * dx + dy * dy)
			var bell_falloff: float = 1.0 - smoothstep(0.86, 0.98, r)
			var core_hot: float = 0.92 + 0.08 * exp(-r * r * 3.5)

			# Subtle 6-spoke wire-guard + concentric guard ring (~0.86 transmission dips)
			var ang: float = atan2(dy, dx)
			var spoke_phase: float = absf(sin(ang * 3.0))
			var spoke_mask: float = lerpf(0.86, 1.0, smoothstep(0.03, 0.14, spoke_phase))
			spoke_mask = lerpf(1.0, spoke_mask, smoothstep(0.16, 0.32, r))
			var ring_dist: float = absf(r - 0.56)
			var ring_mask: float = lerpf(0.86, 1.0, smoothstep(0.015, 0.065, ring_dist))

			var dust_n: float = _sample_periodic_2d(dust_lo, 6, u, v) * 0.62 + _sample_periodic_2d(dust_hi, 14, u, v) * 0.38
			var grime: float = lerpf(0.92, 1.0, dust_n)

			buf[iy * S + ix] = clampf(bell_falloff * core_hot * spoke_mask * ring_mask * grime, 0.0, 1.0)

	buf = _blur_separable_2d(buf, S, 2)
	_save_gobo_rgb8(buf, S, 0.90, 0.98, PATH_HIGHBAY_GOBO_256)


func _bake_desk_lamp_ies_gobo_256() -> void:
	const S: int = 256
	var buf: PackedFloat32Array = PackedFloat32Array()
	buf.resize(S * S)

	var dust_lo: PackedFloat32Array = _build_periodic_grid_2d(5, 9301)
	var dust_hi: PackedFloat32Array = _build_periodic_grid_2d(12, 9302)

	for iy: int in range(S):
		var v: float = (float(iy) + 0.5) / float(S)
		var dy: float = (v - 0.5) * 2.0
		for ix: int in range(S):
			var u: float = (float(ix) + 0.5) / float(S)
			var dx: float = (u - 0.5) * 2.0

			var r: float = sqrt(dx * dx + dy * dy)
			var ies_falloff: float = 1.0 - smoothstep(0.62, 0.97, r)
			var hot_core: float = 0.90 + 0.10 * exp(-r * r * 4.0)

			var dust_n: float = _sample_periodic_2d(dust_lo, 5, u, v) * 0.65 + _sample_periodic_2d(dust_hi, 12, u, v) * 0.35
			var grime: float = lerpf(0.93, 1.0, dust_n)

			buf[iy * S + ix] = clampf(ies_falloff * hot_core * grime, 0.0, 1.0)

	buf = _blur_separable_2d(buf, S, 2)
	_save_gobo_rgb8(buf, S, 0.90, 0.98, PATH_DESK_IES_GOBO_256)
