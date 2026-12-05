@tool
class_name ReactorHallDecals3D
extends Node3D

## Godot 4.7 Forward+ Decal Storytelling Layer for Sector 84's RBMK-1000 Central Reactor Hall:
##   - Stenciled Cyrillic floor markings ("СХЕМА «Е» • БЛОК №4", "ОПАСНО • РАДИАЦИЯ", "БАССЕЙН ВЫДЕРЖКИ")
##   - Chipped yellow/black hazard borders around the Spent Fuel Pool curb & airlock thresholds
##   - Dark damp capillary tide lines along Reactor Hall wall bases & rail tracks
##   - Grease/oil seepage rings beneath ТК-6 cask flatcar, maintenance stanchions, and airlock hinges

var _decal_count: int = 0
var _tex_chevron_alb: ImageTexture
var _tex_chevron_orm: ImageTexture
var _tex_tide_alb: ImageTexture
var _tex_tide_orm: ImageTexture
var _tex_oil_alb: ImageTexture
var _tex_oil_orm: ImageTexture
var _tex_rust_alb: ImageTexture
var _procedural_textures: Array[ImageTexture] = []
var _all_decals: Array[Decal] = []


func _ready() -> void:
	for existing: Node in get_children():
		existing.queue_free()
	_decal_count = 0
	_all_decals.clear()
	_procedural_textures.clear()

	_build_shared_decal_textures()
	_spawn_floor_stencils()
	_spawn_hazard_and_tide_decals()
	_spawn_oil_and_rust_decals()


func _exit_tree() -> void:
	for d: Decal in _all_decals:
		if is_instance_valid(d):
			d.texture_albedo = null
			d.texture_orm = null
			d.texture_normal = null
	_all_decals.clear()
	_procedural_textures.clear()
	_tex_chevron_alb = null
	_tex_chevron_orm = null
	_tex_tide_alb = null
	_tex_tide_orm = null
	_tex_oil_alb = null
	_tex_oil_orm = null
	_tex_rust_alb = null


func get_decal_count() -> int:
	return _decal_count


func _hash2(x: float, y: float) -> float:
	return fposmod(sin(x * 127.1 + y * 311.7) * 43758.5453, 1.0)


func _vnoise(x: float, y: float) -> float:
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


func _fbm2(x: float, y: float) -> float:
	var sum: float = 0.0
	var amp: float = 0.52
	var px: float = x
	var py: float = y
	for _i: int in range(3):
		sum += amp * _vnoise(px, py)
		var nx: float = (0.80 * px - 0.60 * py) * 2.07 + 7.3
		var ny: float = (0.60 * px + 0.80 * py) * 2.07 - 4.1
		px = nx
		py = ny
		amp *= 0.48
	return sum


func _build_shared_decal_textures() -> void:
	# 1. Chipped yellow/black hazard chevrons (512x128 + mipmaps)
	var cw: int = 512
	var ch: int = 128
	var c_alb: Image = Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	var c_orm: Image = Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	var y_col: Color = Color("#c8931a")
	var d_col: Color = Color("#151615")
	for y: int in range(ch):
		var vy: float = float(y) / float(ch - 1)
		for x: int in range(cw):
			var ux: float = float(x) / float(cw - 1)
			var n: float = _fbm2(ux * 15.0, vy * 5.0)
			var is_y: bool = fposmod(ux * 10.0 + vy * 1.15, 1.0) < 0.50
			var col: Color = (y_col if is_y else d_col) * lerpf(0.76, 1.08, n)
			var fade: float = smoothstep(0.02, 0.14, vy) * (1.0 - smoothstep(0.86, 0.98, vy))
			var wear: float = smoothstep(0.22, 0.50, n)
			var a: float = clampf(fade * wear * 0.88, 0.0, 0.90)
			c_alb.set_pixel(x, y, Color(col.r, col.g, col.b, a))
			c_orm.set_pixel(x, y, Color(0.95, 0.70 if is_y else 0.80, 0.02, a))
	c_alb.generate_mipmaps()
	c_orm.generate_mipmaps()
	_tex_chevron_alb = ImageTexture.create_from_image(c_alb)
	_tex_chevron_orm = ImageTexture.create_from_image(c_orm)

	# 2. Dark capillary tide line (512x256 + mipmaps)
	var tw: int = 512
	var th: int = 256
	var t_alb: Image = Image.create(tw, th, false, Image.FORMAT_RGBA8)
	var t_orm: Image = Image.create(tw, th, false, Image.FORMAT_RGBA8)
	for y: int in range(th):
		var vy: float = float(y) / float(th - 1)
		for x: int in range(tw):
			var ux: float = float(x) / float(tw - 1)
			var line: float = 0.20 + _fbm2(ux * 6.0 + 1.1, 0.9) * 0.34
			var mask: float = smoothstep(line, line + 0.28, vy)
			var a: float = clampf(mask * 0.82, 0.0, 0.84)
			var col: Color = Color("#181f1d").lerp(Color("#0c100f"), vy)
			t_alb.set_pixel(x, y, Color(col.r, col.g, col.b, a))
			t_orm.set_pixel(x, y, Color(0.72, lerpf(0.58, 0.22, vy), 0.0, a))
	t_alb.generate_mipmaps()
	t_orm.generate_mipmaps()
	_tex_tide_alb = ImageTexture.create_from_image(t_alb)
	_tex_tide_orm = ImageTexture.create_from_image(t_orm)

	# 3. Oil seepage circle (256x256 + mipmaps)
	var osz: int = 256
	var o_alb: Image = Image.create(osz, osz, false, Image.FORMAT_RGBA8)
	var o_orm: Image = Image.create(osz, osz, false, Image.FORMAT_RGBA8)
	for y: int in range(osz):
		var dy: float = (float(y) / float(osz - 1)) * 2.0 - 1.0
		for x: int in range(osz):
			var dx: float = (float(x) / float(osz - 1)) * 2.0 - 1.0
			var r: float = sqrt(dx * dx + dy * dy)
			var lobe: float = _fbm2(dx * 3.0 + 2.4, dy * 3.0 - 1.8) * 0.26
			var a: float = (1.0 - smoothstep(0.28, 0.86, r - lobe * 0.35)) * 0.84
			var col: Color = Color("#080a09").lerp(Color("#191914"), smoothstep(0.2, 0.8, r))
			o_alb.set_pixel(x, y, Color(col.r, col.g, col.b, a))
			o_orm.set_pixel(x, y, Color(0.74, lerpf(0.10, 0.42, r), 0.04, a))
	o_alb.generate_mipmaps()
	o_orm.generate_mipmaps()
	_tex_oil_alb = ImageTexture.create_from_image(o_alb)
	_tex_oil_orm = ImageTexture.create_from_image(o_orm)

	# 4. Wall rust-water runoff streak (192x384 + mipmaps, muted dark iron-tannin)
	var rw: int = 192
	var rh: int = 384
	var r_alb: Image = Image.create(rw, rh, false, Image.FORMAT_RGBA8)
	for y: int in range(rh):
		var vy: float = float(y) / float(rh - 1)
		for x: int in range(rw):
			var ux: float = float(x) / float(rw - 1)
			var cx: float = absf(ux - 0.5) * 2.0
			var riv: float = _fbm2(ux * 12.0 + 1.5, vy * 2.8)
			var sw: float = lerpf(0.72, 0.24, vy) * lerpf(0.65, 1.15, riv)
			var a: float = clampf((1.0 - smoothstep(sw * 0.35, sw, cx)) * smoothstep(0.0, 0.08, vy) * (1.0 - smoothstep(0.4, 0.98, vy)) * 0.78, 0.0, 0.80)
			var col: Color = Color("#3e1c0f").lerp(Color("#1f110a"), vy)
			r_alb.set_pixel(x, y, Color(col.r, col.g, col.b, a))
	r_alb.generate_mipmaps()
	_tex_rust_alb = ImageTexture.create_from_image(r_alb)


func _build_stencil_tex(text: String, hex_col: String) -> ImageTexture:
	var glyphs: Dictionary = {
		"С": [" ##### ", "#     #", "#      ", "#      ", "#     #", " ##### "],
		"Х": ["#     #", " #   # ", "  ###  ", "  ###  ", " #   # ", "#     #"],
		"Е": ["#######", "#      ", "#####  ", "#      ", "#      ", "#######"],
		"М": ["##   ##", "### ###", "# # # #", "#  #  #", "#     #", "#     #"],
		"А": ["  ###  ", " #   # ", "#     #", "#######", "#     #", "#     #"],
		"Р": ["###### ", "#     #", "#     #", "###### ", "#      ", "#      "],
		"К": ["#    # ", "#  ##  ", "###    ", "#  ##  ", "#    # ", "#     #"],
		"Т": ["#######", "   #   ", "   #   ", "   #   ", "   #   ", "   #   "],
		"О": [" ##### ", "#     #", "#     #", "#     #", "#     #", " ##### "],
		"П": ["#######", "#     #", "#     #", "#     #", "#     #", "#     #"],
		"Н": ["#     #", "#     #", "#######", "#     #", "#     #", "#     #"],
		"З": [" ##### ", "      #", "  #### ", "      #", "#     #", " ##### "],
		"Д": ["  #### ", "  #  # ", " #   # ", "#    # ", "#######", "#     #"],
		"И": ["#     #", "#    ##", "#  #  #", "# #   #", "##    #", "#     #"],
		"Я": [" ######", "#     #", " ######", "  #   #", " #    #", "#     #"],
		"Б": ["#######", "#      ", "###### ", "#     #", "#     #", "###### "],
		"Й": [" # # # ", "#    ##", "#  #  #", "# #   #", "##    #", "#     #"],
		"В": ["###### ", "#     #", "###### ", "#     #", "#     #", "###### "],
		"Ы": ["#     #", "#     #", "####  #", "#   # #", "#   # #", "####  #"],
		"Ж": ["#  #  #", " # # # ", "  ###  ", " # # # ", "#  #  #", "#  #  #"],
		"Ц": ["#     #", "#     #", "#     #", "#     #", "#######", "      #"],
		"У": ["#     #", "#     #", " ##### ", "     # ", "    #  ", " ####  "],
		"Ь": ["#      ", "#      ", "#####  ", "#    # ", "#    # ", "#####  "],
		"№": ["#  # ##", "## ## #", "# ### #", "#  # ##", "#  #   ", "#  #   "],
		"4": ["#     #", "#     #", "#     #", "#######", "      #", "      #"],
		"«": ["       ", "  #  # ", " #  #  ", "#  #   ", " #  #  ", "  #  # "],
		"»": ["       ", " #  #  ", "  #  # ", "   #  #", "  #  # ", " #  #  "],
		".": ["       ", "       ", "       ", "       ", "  ##   ", "  ##   "],
	}
	var sc: int = 5
	var cw: int = 7 * sc
	var ch: int = 6 * sc
	var gap: int = 8
	var pad: int = 18
	var w: int = pad * 2 + maxi(text.length(), 1) * (cw + gap)
	var h: int = pad * 2 + ch
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var pc: Color = Color(hex_col)

	for ci: int in range(text.length()):
		var letter: String = text.substr(ci, 1)
		if not glyphs.has(letter):
			continue
		var rows: Array = glyphs[letter] as Array
		var ox: int = pad + ci * (cw + gap)
		for ry: int in range(rows.size()):
			var rstr: String = str(rows[ry])
			for rx: int in range(rstr.length()):
				if rstr.substr(rx, 1) != "#":
					continue
				for sy: int in range(sc):
					for sx: int in range(sc):
						var px: int = ox + rx * sc + sx
						var py: int = pad + ry * sc + sy
						var wear: float = _fbm2(float(px) * 0.07, float(py) * 0.07)
						if wear > 0.25:
							img.set_pixel(px, py, Color(pc.r, pc.g, pc.b, clampf((wear - 0.20) * 1.5, 0.0, 0.84)))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_procedural_textures.append(tex)
	return tex


func _spawn_decal(
	parent: Node3D,
	d_name: String,
	pos: Vector3,
	sz: Vector3,
	rot_deg: Vector3,
	alb: Texture2D,
	orm: Texture2D = null,
	mix_val: float = 0.86
) -> void:
	var d: Decal = Decal.new()
	d.name = d_name
	d.position = pos
	d.size = sz
	d.rotation_degrees = rot_deg
	d.texture_albedo = alb
	if orm != null:
		d.texture_orm = orm
	d.albedo_mix = mix_val
	d.normal_fade = 0.45
	d.upper_fade = 0.16
	d.lower_fade = 0.16
	d.distance_fade_enabled = true
	d.distance_fade_begin = 28.0
	d.distance_fade_length = 12.0
	parent.add_child(d)
	_all_decals.append(d)
	_decal_count += 1


func _spawn_floor_stencils() -> void:
	var root: Node3D = Node3D.new()
	root.name = "ReactorHallFloorStencils"
	add_child(root)

	var t_elena: ImageTexture = _build_stencil_tex("СХЕМА «Е»", "#d6aa2e")
	var t_rad: ImageTexture = _build_stencil_tex("ОПАСНО РАДИАЦИЯ", "#d49824")
	var t_pool: ImageTexture = _build_stencil_tex("БАССЕЙН ВЫДЕРЖКИ", "#d4cab0")
	var t_reac4: ImageTexture = _build_stencil_tex("РЕАКТОР №4", "#d6aa2e")

	_spawn_decal(root, "Stencil_SchemaE_South", Vector3(0.0, 0.04, -45.2), Vector3(3.10, 0.22, 0.72), Vector3.ZERO, t_elena, null, 0.86)
	_spawn_decal(root, "Stencil_Reaktor4_Entry", Vector3(0.0, 0.04, -38.8), Vector3(3.20, 0.22, 0.74), Vector3.ZERO, t_reac4, null, 0.84)
	_spawn_decal(root, "Stencil_OpasnoRad_Pool", Vector3(7.15, 0.04, -54.5), Vector3(3.40, 0.22, 0.64), Vector3(0.0, 90.0, 0.0), t_rad, null, 0.84)
	_spawn_decal(root, "Stencil_PoolLabel", Vector3(7.75, 0.04, -48.5), Vector3(3.10, 0.22, 0.56), Vector3(0.0, 90.0, 0.0), t_pool, null, 0.80)


func _spawn_hazard_and_tide_decals() -> void:
	var root: Node3D = Node3D.new()
	root.name = "ReactorHazardAndTideDecals"
	add_child(root)

	# Spent Fuel Pool curb outer hazard chevron border (West side X=+8.30, North/South edges)
	_spawn_decal(root, "PoolChevron_W", Vector3(8.22, 0.04, -54.5), Vector3(15.0, 0.20, 0.24), Vector3(0.0, 90.0, 0.0), _tex_chevron_alb, _tex_chevron_orm, 0.88)
	_spawn_decal(root, "PoolChevron_S", Vector3(10.20, 0.04, -46.72), Vector3(3.80, 0.20, 0.24), Vector3.ZERO, _tex_chevron_alb, _tex_chevron_orm, 0.88)
	_spawn_decal(root, "PoolChevron_N", Vector3(10.20, 0.04, -62.28), Vector3(3.80, 0.20, 0.24), Vector3.ZERO, _tex_chevron_alb, _tex_chevron_orm, 0.88)

	# Damp capillary tide lines along East & West concrete walls
	for sz: float in [-42.0, -54.5, -67.0]:
		_spawn_decal(root, "TideWallW_%d" % int(-sz), Vector3(-12.96, 0.14, sz), Vector3(11.8, 0.28, 0.28), Vector3(90.0, 90.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.84)
		_spawn_decal(root, "TideWallE_%d" % int(-sz), Vector3(12.96, 0.14, sz), Vector3(11.8, 0.28, 0.28), Vector3(90.0, -90.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.84)


func _spawn_oil_and_rust_decals() -> void:
	var root: Node3D = Node3D.new()
	root.name = "ReactorOilAndRustDecals"
	add_child(root)

	var spots: Array[Array] = [
		["Oil_AirlockExit", Vector3(0.0, 0.02, -36.2), 1.45],
		["Oil_OpenMaintStanchion", Vector3(2.85, 0.02, -50.1), 0.95],
		["Oil_DeconCart", Vector3(5.80, 0.02, -43.5), 1.15],
		["Oil_TK6_TrackS", Vector3(-9.50, 0.02, -62.2), 1.50],
		["Oil_TK6_TrackN", Vector3(-9.50, 0.02, -66.8), 1.50],
		["Oil_ShieldSouthCurb", Vector3(0.0, 0.02, -46.8), 1.25],
		["Oil_ColW48", Vector3(-12.10, 0.02, -48.66), 0.95],
		["Oil_ColE48", Vector3(12.10, 0.02, -48.66), 0.95],
	]
	for spec: Array in spots:
		var s: float = float(spec[2])
		_spawn_decal(root, str(spec[0]), spec[1] as Vector3, Vector3(s, 0.16, s), Vector3(0.0, float(_decal_count) * 41.0, 0.0), _tex_oil_alb, _tex_oil_orm, 0.82)

	for rz: float in [-41.0, -49.0, -57.0, -65.0]:
		_spawn_decal(root, "RustWallE_%d" % int(-rz), Vector3(12.95, 2.35, rz), Vector3(0.55, 0.26, 1.45), Vector3(90.0, -90.0, 0.0), _tex_rust_alb, null, 0.80)
		_spawn_decal(root, "RustWallW_%d" % int(-rz), Vector3(-12.95, 2.35, rz), Vector3(0.55, 0.26, 1.45), Vector3(90.0, 90.0, 0.0), _tex_rust_alb, null, 0.80)
