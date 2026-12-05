@tool
class_name TurbineHallDecals3D
extends Node3D

## Godot 4.7 Forward+ Industrial Decal Storytelling Layer for Sector 84's Turbine Hall:
##   - Stenciled Cyrillic floor bay markings ("АГРЕГАТ №4", "ОПАСНАЯ ЗОНА", "ПТН-1")
##   - Chipped yellow/black hazard chevrons along the K-500 concrete platform lip & stair nosings
##   - Dark damp capillary tide line along the bottom 25 cm of concrete curbs, plinths & pillars
##   - Dark glossy oil seepage rings beneath anchor bolts, railing posts, drums & tripod feet
##   - Rust-water gravity streaks on concrete walls beneath pipe collars & wall brackets

var _decal_count: int = 0

var _tex_chevron_albedo: ImageTexture
var _tex_chevron_orm: ImageTexture
var _tex_tide_albedo: ImageTexture
var _tex_tide_orm: ImageTexture
var _tex_oil_ring_albedo: ImageTexture
var _tex_oil_ring_orm: ImageTexture
var _tex_rust_streak_albedo: ImageTexture
var _tex_rust_streak_orm: ImageTexture
var _all_decals: Array[Decal] = []


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()
	_decal_count = 0
	_all_decals.clear()

	_build_shared_decal_textures()
	_spawn_floor_bay_stencils()
	_spawn_hazard_chevron_decals()
	_spawn_damp_tide_line_decals()
	_spawn_oil_seepage_ring_decals()
	_spawn_rust_water_streak_decals()


func _exit_tree() -> void:
	for d: Decal in _all_decals:
		if is_instance_valid(d):
			d.texture_albedo = null
			d.texture_orm = null
			d.texture_normal = null
	_all_decals.clear()
	_tex_chevron_albedo = null
	_tex_chevron_orm = null
	_tex_tide_albedo = null
	_tex_tide_orm = null
	_tex_oil_ring_albedo = null
	_tex_oil_ring_orm = null
	_tex_rust_streak_albedo = null
	_tex_rust_streak_orm = null


func get_decal_count() -> int:
	return _decal_count


func _hash2(x: float, y: float) -> float:
	return fposmod(sin(x * 127.1 + y * 311.7) * 43758.5453, 1.0)


func _gnoise(x: float, y: float) -> float:
	var ix: float = floor(x)
	var iy: float = floor(y)
	var fx: float = x - ix
	var fy: float = y - iy
	var ux: float = fx * fx * fx * (fx * (fx * 6.0 - 15.0) + 10.0)
	var uy: float = fy * fy * fy * (fy * (fy * 6.0 - 15.0) + 10.0)
	var a0: float = _hash2(ix, iy) * TAU
	var b0: float = _hash2(ix + 1.0, iy) * TAU
	var c0: float = _hash2(ix, iy + 1.0) * TAU
	var d0: float = _hash2(ix + 1.0, iy + 1.0) * TAU
	var da: float = cos(a0) * fx + sin(a0) * fy
	var db: float = cos(b0) * (fx - 1.0) + sin(b0) * fy
	var dc: float = cos(c0) * fx + sin(c0) * (fy - 1.0)
	var dd: float = cos(d0) * (fx - 1.0) + sin(d0) * (fy - 1.0)
	return clampf(lerpf(lerpf(da, db, ux), lerpf(dc, dd, ux), uy) * 0.5 + 0.5, 0.0, 1.0)


func _vnoise(x: float, y: float) -> float:
	return _gnoise(x, y)


func _fbm2(x: float, y: float) -> float:
	var sum: float = 0.0
	var amp: float = 0.52
	var px: float = x
	var py: float = y
	for _i: int in range(3):
		sum += amp * _gnoise(px, py)
		var nx: float = (0.80 * px - 0.60 * py) * 2.07 + 7.3
		var ny: float = (0.60 * px + 0.80 * py) * 2.07 - 4.1
		px = nx
		py = ny
		amp *= 0.48
	return sum


func _build_shared_decal_textures() -> void:
	_build_hazard_chevron_textures()
	_build_damp_tide_textures()
	_build_oil_seepage_textures()
	_build_rust_streak_textures()


func _build_hazard_chevron_textures() -> void:
	var w: int = 512
	var h: int = 128
	var alb: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var orm: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var yellow_c: Color = Color("#c8931a")
	var dark_c: Color = Color("#151615")

	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var ux: float = float(x) / float(w - 1)
			var n: float = _fbm2(ux * 16.0, vy * 5.0)
			var chip: float = _gnoise(ux * 48.0 + 3.1, vy * 18.0 - 1.7)
			var diag: float = fposmod(ux * 10.0 + vy * 1.15, 1.0)
			var is_yellow: bool = diag < 0.50
			var col: Color = yellow_c if is_yellow else dark_c
			col = col * lerpf(0.76, 1.08, n)
			var edge_fade: float = smoothstep(0.02, 0.14, vy) * (1.0 - smoothstep(0.86, 0.98, vy))
			var wear_hole: float = smoothstep(0.24, 0.52, n * 0.65 + chip * 0.35)
			var alpha: float = clampf(edge_fade * wear_hole * 0.88, 0.0, 0.90)
			alb.set_pixel(x, y, Color(col.r, col.g, col.b, alpha))
			var rough: float = 0.68 if is_yellow else 0.78
			orm.set_pixel(x, y, Color(0.95, rough, 0.02, alpha))

	alb.generate_mipmaps()
	orm.generate_mipmaps()
	_tex_chevron_albedo = ImageTexture.create_from_image(alb)
	_tex_chevron_orm = ImageTexture.create_from_image(orm)


func _build_damp_tide_textures() -> void:
	var w: int = 512
	var h: int = 256
	var alb: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var orm: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var wet_dark: Color = Color("#0c100f")
	var damp_edge: Color = Color("#1a201d")

	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var ux: float = float(x) / float(w - 1)
			var wave: float = _fbm2(ux * 6.5 + 1.4, 0.7) * 0.36 + _gnoise(ux * 19.0, 2.3) * 0.12
			var tide_line: float = 0.18 + wave
			var mask: float = smoothstep(tide_line, tide_line + 0.28, vy)
			var mottling: float = _fbm2(ux * 12.0, vy * 8.0)
			var col: Color = damp_edge.lerp(wet_dark, clampf(vy * 0.85 + mottling * 0.25, 0.0, 1.0))
			var alpha: float = clampf(mask * lerpf(0.68, 0.94, mottling) * 0.82, 0.0, 0.86)
			alb.set_pixel(x, y, Color(col.r, col.g, col.b, alpha))
			var rough: float = lerpf(0.58, 0.22, clampf(vy, 0.0, 1.0))
			orm.set_pixel(x, y, Color(0.70, rough, 0.0, alpha))

	alb.generate_mipmaps()
	orm.generate_mipmaps()
	_tex_tide_albedo = ImageTexture.create_from_image(alb)
	_tex_tide_orm = ImageTexture.create_from_image(orm)


func _build_oil_seepage_textures() -> void:
	var sz: int = 256
	var alb: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var orm: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var oil_core: Color = Color("#090b0a")
	var oil_rim: Color = Color("#1b1a15")

	for y: int in range(sz):
		var dy: float = (float(y) / float(sz - 1)) * 2.0 - 1.0
		for x: int in range(sz):
			var dx: float = (float(x) / float(sz - 1)) * 2.0 - 1.0
			var r: float = sqrt(dx * dx + dy * dy)
			var ang: float = atan2(dy, dx)
			var lobe: float = _fbm2(cos(ang) * 1.8 + 3.2, sin(ang) * 1.8 - 2.1) * 0.28 + _gnoise(dx * 5.0 + 4.0, dy * 5.0) * 0.14
			var eff_r: float = r - lobe * 0.35
			var alpha: float = (1.0 - smoothstep(0.28, 0.86, eff_r)) * 0.84
			var col: Color = oil_core.lerp(oil_rim, smoothstep(0.20, 0.78, eff_r))
			alb.set_pixel(x, y, Color(col.r, col.g, col.b, alpha))
			var rough: float = lerpf(0.10, 0.44, smoothstep(0.18, 0.82, eff_r))
			orm.set_pixel(x, y, Color(0.72, rough, 0.04, alpha))

	alb.generate_mipmaps()
	orm.generate_mipmaps()
	_tex_oil_ring_albedo = ImageTexture.create_from_image(alb)
	_tex_oil_ring_orm = ImageTexture.create_from_image(orm)


func _build_rust_streak_textures() -> void:
	var w: int = 192
	var h: int = 384
	var alb: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var orm: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var rust_top: Color = Color("#3e1c0f")
	var rust_tail: Color = Color("#20120b")

	for y: int in range(h):
		var vy: float = float(y) / float(h - 1)
		for x: int in range(w):
			var ux: float = float(x) / float(w - 1)
			var cx: float = absf(ux - 0.5) * 2.0
			var rivulet: float = _fbm2(ux * 13.0 + 2.1, vy * 3.0)
			var streak_w: float = lerpf(0.72, 0.24, vy) * lerpf(0.65, 1.15, rivulet)
			var horiz: float = 1.0 - smoothstep(streak_w * 0.35, streak_w, cx)
			var vert: float = smoothstep(0.0, 0.08, vy) * (1.0 - smoothstep(0.42, 0.98, vy + (0.5 - rivulet) * 0.28))
			var alpha: float = clampf(horiz * vert * lerpf(0.42, 0.90, rivulet) * 0.78, 0.0, 0.80)
			var col: Color = rust_top.lerp(rust_tail, clampf(vy * 0.9 + (1.0 - rivulet) * 0.2, 0.0, 1.0))
			alb.set_pixel(x, y, Color(col.r, col.g, col.b, alpha))
			orm.set_pixel(x, y, Color(0.84, lerpf(0.66, 0.86, vy), 0.02, alpha))

	alb.generate_mipmaps()
	orm.generate_mipmaps()
	_tex_rust_streak_albedo = ImageTexture.create_from_image(alb)
	_tex_rust_streak_orm = ImageTexture.create_from_image(orm)


func _get_stencil_glyph(ch: String) -> Array[String]:
	match ch:
		"А":
			return [
				"  ###  ",
				" #   # ",
				"#     #",
				"#     #",
				"#######",
				"#     #",
				"#     #",
				"#     #",
				"#     #",
			]
		"Г":
			return [
				"#######",
				"#      ",
				"#      ",
				"#      ",
				"#      ",
				"#      ",
				"#      ",
				"#      ",
				"#      ",
			]
		"Р":
			return [
				"###### ",
				"#     #",
				"#     #",
				"#     #",
				"###### ",
				"#      ",
				"#      ",
				"#      ",
				"#      ",
			]
		"Е":
			return [
				"#######",
				"#      ",
				"#      ",
				"#      ",
				"#####  ",
				"#      ",
				"#      ",
				"#      ",
				"#######",
			]
		"Т":
			return [
				"#######",
				"   #   ",
				"   #   ",
				"   #   ",
				"   #   ",
				"   #   ",
				"   #   ",
				"   #   ",
				"   #   ",
			]
		"№":
			return [
				"#  # ##",
				"## ## #",
				"## ## #",
				"# ### #",
				"#  # ##",
				"#  #   ",
				"#  # ##",
				"#  #   ",
				"#  #   ",
			]
		"4":
			return [
				"#     #",
				"#     #",
				"#     #",
				"#     #",
				"#######",
				"      #",
				"      #",
				"      #",
				"      #",
			]
		"О":
			return [
				" ##### ",
				"#     #",
				"#     #",
				"#     #",
				"#     #",
				"#     #",
				"#     #",
				"#     #",
				" ##### ",
			]
		"П":
			return [
				"#######",
				"#     #",
				"#     #",
				"#     #",
				"#     #",
				"#     #",
				"#     #",
				"#     #",
				"#     #",
			]
		"С":
			return [
				" ##### ",
				"#     #",
				"#      ",
				"#      ",
				"#      ",
				"#      ",
				"#      ",
				"#     #",
				" ##### ",
			]
		"Н":
			return [
				"#     #",
				"#     #",
				"#     #",
				"#     #",
				"#######",
				"#     #",
				"#     #",
				"#     #",
				"#     #",
			]
		"Я":
			return [
				" ######",
				"#     #",
				"#     #",
				"#     #",
				" ######",
				"   #  #",
				"  #   #",
				" #    #",
				"#     #",
			]
		"З":
			return [
				" ##### ",
				"#     #",
				"      #",
				"      #",
				"  #### ",
				"      #",
				"      #",
				"#     #",
				" ##### ",
			]
		"1":
			return [
				"   ##  ",
				"  ###  ",
				" # ##  ",
				"   ##  ",
				"   ##  ",
				"   ##  ",
				"   ##  ",
				"   ##  ",
				"#######",
			]
		"-":
			return [
				"       ",
				"       ",
				"       ",
				"       ",
				" ##### ",
				"       ",
				"       ",
				"       ",
				"       ",
			]
		_:
			return [
				"       ",
				"       ",
				"       ",
				"       ",
				"       ",
				"       ",
				"       ",
				"       ",
				"       ",
			]


func _build_stencil_text_texture(
	text: String,
	paint_hex: String,
	include_border: bool
) -> ImageTexture:
	var char_count: int = maxi(text.length(), 1)
	var scale_px: int = 5
	var char_w: int = 7 * scale_px
	var char_h: int = 9 * scale_px
	var gap_px: int = 10
	var pad_x: int = 24
	var pad_y: int = 22
	var img_w: int = pad_x * 2 + char_count * char_w + (char_count - 1) * gap_px
	var img_h: int = pad_y * 2 + char_h

	var img: Image = Image.create(img_w, img_h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var paint_c: Color = Color(paint_hex)

	# Optional thin chipped industrial stencil frame top & bottom bars
	if include_border:
		for x: int in range(10, img_w - 10):
			for y: int in range(img_h):
				var is_bar: bool = (y >= 6 and y <= 12) or (y >= img_h - 13 and y <= img_h - 7)
				if not is_bar:
					continue
				var wear: float = _fbm2(float(x) * 0.055 + 2.1, float(y) * 0.08)
				if wear > 0.34:
					var a: float = clampf((wear - 0.30) * 1.45, 0.0, 0.78)
					img.set_pixel(x, y, Color(paint_c.r, paint_c.g, paint_c.b, a))

	for ci: int in range(text.length()):
		var ch: String = text.substr(ci, 1)
		var glyph: Array[String] = _get_stencil_glyph(ch)
		var ox: int = pad_x + ci * (char_w + gap_px)
		for gy: int in range(glyph.size()):
			var row: String = glyph[gy]
			for gx: int in range(row.length()):
				if row.substr(gx, 1) != "#":
					continue
				for sy: int in range(scale_px):
					for sx: int in range(scale_px):
						var px: int = ox + gx * scale_px + sx
						var py: int = pad_y + gy * scale_px + sy
						if px < 0 or px >= img_w or py < 0 or py >= img_h:
							continue
						# Authentic chipped floor-paint stencil wear
						var wear: float = _fbm2(float(px) * 0.065 + 4.3, float(py) * 0.065 - 1.9)
						var grain: float = _vnoise(float(px) * 0.28, float(py) * 0.28)
						var keep: float = wear * 0.72 + grain * 0.28
						if keep > 0.28:
							var col_var: float = lerpf(0.84, 1.08, grain)
							var alpha: float = clampf((keep - 0.24) * 1.65, 0.0, 0.84)
							img.set_pixel(px, py, Color(paint_c.r * col_var, paint_c.g * col_var, paint_c.b * col_var, alpha))

	return ImageTexture.create_from_image(img)


func _spawn_decal(
	parent: Node3D,
	decal_name: String,
	pos: Vector3,
	size: Vector3,
	rot_deg: Vector3,
	albedo_tex: Texture2D,
	orm_tex: Texture2D = null,
	albedo_mix: float = 0.88,
	normal_fade: float = 0.45
) -> Decal:
	var d: Decal = Decal.new()
	d.name = decal_name
	d.position = pos
	d.rotation_degrees = rot_deg
	d.size = size
	d.texture_albedo = albedo_tex
	if orm_tex != null:
		d.texture_orm = orm_tex
	d.albedo_mix = albedo_mix
	d.normal_fade = normal_fade
	d.upper_fade = 0.16
	d.lower_fade = 0.16
	d.distance_fade_enabled = true
	d.distance_fade_begin = 28.0
	d.distance_fade_length = 10.0
	parent.add_child(d)
	_all_decals.append(d)
	_decal_count += 1
	return d


func _spawn_floor_bay_stencils() -> void:
	var root: Node3D = Node3D.new()
	root.name = "FloorBayStencils"
	add_child(root)

	var tex_agregat: ImageTexture = _build_stencil_text_texture("АГРЕГАТ №4", "#d6aa2e", true)
	var tex_danger: ImageTexture = _build_stencil_text_texture("ОПАСНАЯ ЗОНА", "#c88d22", true)
	var tex_ptn1: ImageTexture = _build_stencil_text_texture("ПТН-1", "#d4cab0", true)

	# 1. Hero Entry Apron Floor Stencil right in front of the K-500 platform stairs (prominent in Shot 01!)
	_spawn_decal(root, "Stencil_Agregat4_Entry", Vector3(0.0, 0.04, 19.35), Vector3(3.15, 0.22, 0.88), Vector3.ZERO, tex_agregat, null, 0.86, 0.4)

	# 2. East Wet Aisle Danger Zone Stencil (prominent in Shot 03!)
	_spawn_decal(root, "Stencil_OpasnayaZona_EastAisle", Vector3(4.82, 0.04, 11.40), Vector3(2.90, 0.22, 0.72), Vector3(0.0, 90.0, 0.0), tex_danger, null, 0.82, 0.4)

	# 3. HV Switchgear Danger Zone Floor Stencil (prominent in Shot 05!)
	_spawn_decal(root, "Stencil_OpasnayaZona_HV", Vector3(10.35, 0.04, 16.95), Vector3(2.45, 0.22, 0.62), Vector3(0.0, -90.0, 0.0), tex_danger, null, 0.84, 0.4)

	# 4. PTN-1 Bay Floor Stencil beside mechanic cart & PTN-1 skid (prominent in Shot 06!)
	_spawn_decal(root, "Stencil_PTN1_Bay", Vector3(6.62, 0.04, 10.65), Vector3(1.45, 0.22, 0.56), Vector3(0.0, 18.0, 0.0), tex_ptn1, null, 0.82, 0.4)


func _spawn_hazard_chevron_decals() -> void:
	var root: Node3D = Node3D.new()
	root.name = "HazardChevronDecals"
	add_child(root)

	# Note: In Godot 4 (YXZ Euler), Decal projects along local -Y (depth=size.y), horizontal U=size.x, vertical V(down)=size.z:
	#   +Z face (South): rot=(90, 0, 0) | +X face (East): rot=(90, 90, 0) | -X face (West): rot=(90, -90, 0)

	# Chipped yellow/black hazard chevrons stenciled along the K-500 concrete platform lip (right under dark steel curb drop!)
	_spawn_decal(root, "K500LipChevron_SouthL", Vector3(-2.38, 1.04, 15.00), Vector3(2.75, 0.24, 0.22), Vector3(90.0, 0.0, 0.0), _tex_chevron_albedo, _tex_chevron_orm, 0.90, 0.55)
	_spawn_decal(root, "K500LipChevron_SouthR", Vector3(2.38, 1.04, 15.00), Vector3(2.75, 0.24, 0.22), Vector3(90.0, 0.0, 0.0), _tex_chevron_albedo, _tex_chevron_orm, 0.90, 0.55)

	# East & West K-500 platform vertical lip faces (X = ±3.80, consolidated into 3 clean segments per side for low Forward+ cluster cost!)
	var seg_zs: Array[float] = [8.6, -4.0, -16.6]
	for si: int in range(seg_zs.size()):
		var sz: float = seg_zs[si]
		_spawn_decal(root, "K500LipChevron_E_%d" % si, Vector3(3.80, 1.04, sz), Vector3(12.50, 0.16, 0.22), Vector3(90.0, 90.0, 0.0), _tex_chevron_albedo, _tex_chevron_orm, 0.88, 0.55)
		_spawn_decal(root, "K500LipChevron_W_%d" % si, Vector3(-3.80, 1.04, sz), Vector3(12.50, 0.16, 0.22), Vector3(90.0, -90.0, 0.0), _tex_chevron_albedo, _tex_chevron_orm, 0.88, 0.55)

	# Front K-500 Access Stair Nosing Chevrons (top front edge of all 7 treads!)
	const ISL_H: float = 1.35
	const STEP_Z0: float = 15.0
	const STAIR_BOT_Z: float = 16.86
	for si: int in range(7):
		var frac: float = float(si + 1) / 7.0
		var sy: float = lerpf(0.0, ISL_H - 0.04, frac)
		var sz: float = lerpf(STAIR_BOT_Z - 0.08, STEP_Z0 + 0.02, frac)
		_spawn_decal(root, "StairNosingChevron_%d" % si, Vector3(0.0, sy + 0.03, sz + 0.09), Vector3(1.80, 0.08, 0.09), Vector3.ZERO, _tex_chevron_albedo, _tex_chevron_orm, 0.85, 0.45)

	# PTN-1 & PTN-2 Concrete Plinth Upper Lip Chevrons (prominent in Shot 06!)
	for pz: float in [8.4, -9.4]:
		var ptag: String = "PTN1" if pz > 0.0 else "PTN2"
		_spawn_decal(root, "%s_Chevron_W" % ptag, Vector3(7.9 - 1.48, 0.24, pz), Vector3(6.2, 0.22, 0.18), Vector3(90.0, -90.0, 0.0), _tex_chevron_albedo, _tex_chevron_orm, 0.86, 0.55)
		_spawn_decal(root, "%s_Chevron_S" % ptag, Vector3(7.9, 0.24, pz + 3.18), Vector3(2.90, 0.22, 0.18), Vector3(90.0, 0.0, 0.0), _tex_chevron_albedo, _tex_chevron_orm, 0.86, 0.55)


func _spawn_damp_tide_line_decals() -> void:
	var root: Node3D = Node3D.new()
	root.name = "ConcreteDampTideLines"
	add_child(root)

	# Bottom 28 cm dark wet capillary tide line along K-500 platform South, East, and West vertical bases!
	_spawn_decal(root, "TideLine_K500_South", Vector3(0.0, 0.15, 15.02), Vector3(7.60, 0.18, 0.30), Vector3(90.0, 0.0, 0.0), _tex_tide_albedo, _tex_tide_orm, 0.90, 0.55)
	for sz: float in [5.5, -14.0]:
		_spawn_decal(root, "TideLine_K500_E_%d" % int(sz), Vector3(3.82, 0.15, sz), Vector3(19.6, 0.18, 0.30), Vector3(90.0, 90.0, 0.0), _tex_tide_albedo, _tex_tide_orm, 0.88, 0.55)
		_spawn_decal(root, "TideLine_K500_W_%d" % int(sz), Vector3(-3.82, 0.15, sz), Vector3(19.6, 0.18, 0.30), Vector3(90.0, -90.0, 0.0), _tex_tide_albedo, _tex_tide_orm, 0.88, 0.55)

	# Damp tide lines along East & West concrete pillar plinths (bottom 26 cm)
	for cz: float in [19.0, 12.0, 5.0, -2.0, -9.0]:
		_spawn_decal(root, "TideLine_ColE_%d" % int(cz), Vector3(10.97, 0.14, cz), Vector3(1.24, 0.26, 0.28), Vector3(90.0, -90.0, 0.0), _tex_tide_albedo, _tex_tide_orm, 0.86, 0.55)
		_spawn_decal(root, "TideLine_ColW_%d" % int(cz), Vector3(-10.97, 0.14, cz), Vector3(1.24, 0.26, 0.28), Vector3(90.0, 90.0, 0.0), _tex_tide_albedo, _tex_tide_orm, 0.86, 0.55)


func _spawn_oil_seepage_ring_decals() -> void:
	var root: Node3D = Node3D.new()
	root.name = "OilSeepageRings"
	add_child(root)

	# Floor-level oil seepage rings under stair post anchor bases, drums, cart, HV conduits & pillar corners
	var floor_oil_spots: Array[Array] = [
		["OilRing_StairPostL", Vector3(-0.95, 0.02, 16.86), 0.58],
		["OilRing_StairPostR", Vector3(0.95, 0.02, 16.86), 0.58],
		["OilRing_Drum01", Vector3(10.75, 0.02, 13.65), 1.05],
		["OilRing_Drum02", Vector3(11.12, 0.02, 12.92), 1.15],
		["OilRing_Cart", Vector3(7.15, 0.02, 12.55), 1.10],
		["OilRing_HVConduit", Vector3(11.75, 0.02, 16.95), 0.72],
		["OilRing_PTN1Front", Vector3(6.48, 0.02, 11.42), 0.95],
		["OilRing_PTN1Mid", Vector3(6.35, 0.02, 8.20), 0.88],
		["OilRing_ColE19", Vector3(10.85, 0.02, 19.0), 0.85],
		["OilRing_ColE12", Vector3(10.85, 0.02, 12.0), 0.85],
	]
	for spec: Array in floor_oil_spots:
		var r_sz: float = float(spec[2])
		_spawn_decal(root, str(spec[0]), spec[1] as Vector3, Vector3(r_sz, 0.16, r_sz), Vector3(0.0, float(_decal_count) * 37.0, 0.0), _tex_oil_ring_albedo, _tex_oil_ring_orm, 0.86, 0.4)

	# K-500 Elevated Concrete Deck (Y = 1.35) oil seepage rings under railing stanchions, lectern & tripod lamp!
	var deck_oil_spots: Array[Array] = [
		["OilRing_Tripod", Vector3(2.68, 1.37, 9.45), 0.92],
		["OilRing_Lectern", Vector3(1.55, 1.37, 12.65), 0.78],
		["OilRing_BeaconSE", Vector3(3.45, 1.37, 14.55), 0.62],
		["OilRing_BeaconSW", Vector3(-3.45, 1.37, 14.55), 0.62],
		["OilRing_EastRail_1", Vector3(3.24, 1.37, 10.20), 0.56],
		["OilRing_EastRail_2", Vector3(3.24, 1.37, 6.20), 0.58],
		["OilRing_EastRail_3", Vector3(3.24, 1.37, 1.50), 0.64],
	]
	for spec: Array in deck_oil_spots:
		var r_sz: float = float(spec[2])
		_spawn_decal(root, str(spec[0]), spec[1] as Vector3, Vector3(r_sz, 0.14, r_sz), Vector3(0.0, float(_decal_count) * 43.0, 0.0), _tex_oil_ring_albedo, _tex_oil_ring_orm, 0.84, 0.4)


func _spawn_rust_water_streak_decals() -> void:
	var root: Node3D = Node3D.new()
	root.name = "RustWaterStreaks"
	add_child(root)

	# East concrete wall rust-water runoff streaks below 550mm pipe wall collars & HV drop brackets (X = 11.96, -X normal)
	for rz: float in [20.0, 16.0, 12.0, 8.0, 4.0, 0.0, -4.0, -8.0]:
		_spawn_decal(root, "RustStreak_EastWall_%d" % int(rz), Vector3(11.96, 2.25, rz), Vector3(0.56, 0.28, 1.50), Vector3(90.0, -90.0, 0.0), _tex_rust_streak_albedo, _tex_rust_streak_orm, 0.84, 0.55)

	# K-500 platform East vertical wall rust-water streaks below steel curb bolts (prominent in Shot 03 & Shot 06!)
	for kz: float in [13.2, 9.4, 5.1, 0.6, -4.8, -10.5]:
		_spawn_decal(root, "RustStreak_K500WallE_%d" % int(kz * 10.0), Vector3(3.80, 0.64, kz), Vector3(0.46, 0.24, 0.96), Vector3(90.0, 90.0, 0.0), _tex_rust_streak_albedo, _tex_rust_streak_orm, 0.82, 0.55)

	# K-500 platform South face rust streaks flanking stairs (visible in Shot 01!)
	for kx: float in [-2.65, -1.55, 1.65, 2.85]:
		_spawn_decal(root, "RustStreak_K500WallS_%d" % int(kx * 10.0), Vector3(kx, 0.64, 15.00), Vector3(0.46, 0.24, 0.96), Vector3(90.0, 0.0, 0.0), _tex_rust_streak_albedo, _tex_rust_streak_orm, 0.80, 0.55)
