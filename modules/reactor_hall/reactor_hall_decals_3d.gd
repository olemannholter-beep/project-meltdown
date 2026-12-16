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
var _tex_tire_alb: ImageTexture
var _tex_tire_orm: ImageTexture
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
	_tex_tire_alb = null
	_tex_tire_orm = null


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

	# 5. Worn dual forklift rubber tire tracks (256x512 + mipmaps)
	var trw: int = 256
	var trh: int = 512
	var tr_alb: Image = Image.create(trw, trh, false, Image.FORMAT_RGBA8)
	var tr_orm: Image = Image.create(trw, trh, false, Image.FORMAT_RGBA8)
	for y: int in range(trh):
		var vy: float = float(y) / float(trh - 1)
		var env_v: float = smoothstep(0.02, 0.14, vy) * (1.0 - smoothstep(0.86, 0.98, vy))
		for x: int in range(trw):
			var ux: float = float(x) / float(trw - 1)
			# Dual parallel wheel ruts around ux = 0.24 and 0.76
			var d_l: float = absf(ux - 0.24)
			var d_r: float = absf(ux - 0.76)
			var rut_l: float = 1.0 - smoothstep(0.05, 0.14, d_l)
			var rut_r: float = 1.0 - smoothstep(0.05, 0.14, d_r)
			var rut: float = maxf(rut_l, rut_r)
			var lug: float = 0.65 + 0.35 * sin(vy * 96.0 + ux * 12.0)
			var grime_n: float = _fbm2(ux * 10.0 + 3.2, vy * 18.0 - 1.4)
			var a: float = clampf(rut * env_v * lug * lerpf(0.42, 0.95, grime_n) * 0.66, 0.0, 0.68)
			var tcol: Color = Color("#0c0e0d").lerp(Color("#1e1a15"), grime_n * 0.5)
			tr_alb.set_pixel(x, y, Color(tcol.r, tcol.g, tcol.b, a))
			tr_orm.set_pixel(x, y, Color(0.76, lerpf(0.76, 0.56, rut), 0.02, a))
	tr_alb.generate_mipmaps()
	tr_orm.generate_mipmaps()
	_tex_tire_alb = ImageTexture.create_from_image(tr_alb)
	_tex_tire_orm = ImageTexture.create_from_image(tr_orm)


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
		"8": [" ##### ", "#     #", " ##### ", "#     #", "#     #", " ##### "],
		"0": [" ##### ", "#    ##", "#   # #", "#  #  #", "##    #", " ##### "],
		"Г": ["#######", "#      ", "#      ", "#      ", "#      ", "#      "],
		"Л": ["  #####", " #    #", "#     #", "#     #", "#     #", "#     #"],
		"Ч": ["#     #", "#     #", " ######", "      #", "      #", "      #"],
		"Ш": ["#  #  #", "#  #  #", "#  #  #", "#  #  #", "#  #  #", "#######"],
		"Щ": ["#  #  #", "#  #  #", "#  #  #", "#  #  #", "#######", "      #"],
		"Ф": ["  ###  ", " # # # ", "#  #  #", " # # # ", "  ###  ", "   #   "],
		"-": ["       ", "       ", " ##### ", "       ", "       ", "       "],
		" ": ["       ", "       ", "       ", "       ", "       ", "       "],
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
	d.distance_fade_begin = 72.0 if pos.z < -70.0 else 58.0
	d.distance_fade_length = 18.0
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
	var t_stock: ImageTexture = _build_stencil_tex("СЕКТОР ЗАПАСА ТВС", "#d6aa2e")
	var t_rail: ImageTexture = _build_stencil_tex("ЖД ПУТЬ - ВЪЕЗД", "#d49824")
	var t_lane: ImageTexture = _build_stencil_tex("ПРОЕЗД ПОГРУЗЧИКА", "#d6aa2e")
	var t_park: ImageTexture = _build_stencil_tex("СТОЯНКА ПОГРУЗЧИКА - ВЗГ-84", "#d49824")
	var t_tunnel: ImageTexture = _build_stencil_tex("ТОННЕЛЬ - ЖД ВЪЕЗД", "#d49824")

	_spawn_decal(root, "Stencil_SchemaE_South", Vector3(0.0, 0.04, -45.2), Vector3(3.10, 0.22, 0.72), Vector3.ZERO, t_elena, null, 0.86)
	_spawn_decal(root, "Stencil_Reaktor4_Entry", Vector3(0.0, 0.04, -38.8), Vector3(3.20, 0.22, 0.74), Vector3.ZERO, t_reac4, null, 0.84)
	_spawn_decal(root, "Stencil_OpasnoRad_Pool", Vector3(7.15, 0.04, -54.5), Vector3(3.40, 0.22, 0.64), Vector3(0.0, 90.0, 0.0), t_rad, null, 0.84)
	_spawn_decal(root, "Stencil_PoolLabel", Vector3(7.75, 0.04, -48.5), Vector3(3.10, 0.22, 0.56), Vector3(0.0, 90.0, 0.0), t_pool, null, 0.80)
	_spawn_decal(root, "Stencil_StockWing", Vector3(13.20, 0.04, -71.50), Vector3(4.20, 0.22, 0.76), Vector3.ZERO, t_stock, null, 0.86)
	_spawn_decal(root, "Stencil_RailSpur", Vector3(-6.20, 0.04, -84.0), Vector3(3.60, 0.22, 0.68), Vector3(0.0, 90.0, 0.0), t_rail, null, 0.84)
	_spawn_decal(root, "Stencil_ForkliftLane", Vector3(0.50, 0.04, -94.0), Vector3(4.60, 0.22, 0.72), Vector3(0.0, 90.0, 0.0), t_lane, null, 0.84)
	_spawn_decal(root, "Stencil_ForkliftPark", Vector3(-15.70, 0.04, -84.2), Vector3(3.80, 0.22, 0.54), Vector3.ZERO, t_park, null, 0.86)
	_spawn_decal(root, "Stencil_TunnelMouth", Vector3(-9.50, 0.04, -124.8), Vector3(4.40, 0.22, 0.72), Vector3.ZERO, t_tunnel, null, 0.86)
	var t_bay_a: ImageTexture = _build_stencil_tex("СЕКЦИЯ А", "#d6aa2e")
	var t_bay_b: ImageTexture = _build_stencil_tex("СЕКЦИЯ Б", "#d6aa2e")
	var t_bay_c: ImageTexture = _build_stencil_tex("СЕКЦИЯ В", "#d6aa2e")
	_spawn_decal(root, "Stencil_StockBayA", Vector3(14.50, 0.04, -48.0), Vector3(2.40, 0.22, 0.56), Vector3(0.0, 90.0, 0.0), t_bay_a, null, 0.84)
	_spawn_decal(root, "Stencil_StockBayB", Vector3(14.50, 0.04, -58.0), Vector3(2.40, 0.22, 0.56), Vector3(0.0, 90.0, 0.0), t_bay_b, null, 0.84)
	_spawn_decal(root, "Stencil_StockBayC", Vector3(14.50, 0.04, -68.0), Vector3(2.40, 0.22, 0.56), Vector3(0.0, 90.0, 0.0), t_bay_c, null, 0.84)
	var t_east_hall: ImageTexture = _build_stencil_tex("ВОСТОЧНЫЙ ЗАЛ", "#d6aa2e")
	_spawn_decal(root, "Stencil_EastWingThreshold", Vector3(23.80, 0.04, -104.00), Vector3(4.80, 0.22, 0.82), Vector3(0.0, -90.0, 0.0), t_east_hall, null, 0.86)


func _spawn_hazard_and_tide_decals() -> void:
	var root: Node3D = Node3D.new()
	root.name = "ReactorHazardAndTideDecals"
	add_child(root)

	# Spent Fuel Pool curb outer hazard chevron border (West side X=+8.22, East side X=+12.18, North/South edges)
	_spawn_decal(root, "PoolChevron_W", Vector3(8.22, 0.04, -54.5), Vector3(15.0, 0.20, 0.24), Vector3(0.0, 90.0, 0.0), _tex_chevron_alb, _tex_chevron_orm, 0.88)
	_spawn_decal(root, "PoolChevron_E", Vector3(12.18, 0.04, -54.5), Vector3(15.0, 0.20, 0.24), Vector3(0.0, 90.0, 0.0), _tex_chevron_alb, _tex_chevron_orm, 0.88)
	_spawn_decal(root, "PoolChevron_S", Vector3(10.20, 0.04, -46.72), Vector3(3.80, 0.20, 0.24), Vector3.ZERO, _tex_chevron_alb, _tex_chevron_orm, 0.88)
	_spawn_decal(root, "PoolChevron_N", Vector3(10.20, 0.04, -62.28), Vector3(3.80, 0.20, 0.24), Vector3.ZERO, _tex_chevron_alb, _tex_chevron_orm, 0.88)

	# Sealed South-East Fuel-Stock Bay (X=+17.2, Z=-48/-58/-68), 14m Forklift Lane & Rail Cargo Portal chevrons
	var stock_zs: Array[float] = [-48.0, -58.0, -68.0]
	for s_idx: int in range(stock_zs.size()):
		var bz: float = stock_zs[s_idx]
		_spawn_decal(root, "StockBayChevron_%d" % s_idx, Vector3(15.60, 0.04, bz), Vector3(5.60, 0.20, 0.24), Vector3(0.0, 90.0, 0.0), _tex_chevron_alb, _tex_chevron_orm, 0.86)
	var lane_img: Image = Image.create(512, 16, false, Image.FORMAT_RGBA8)
	for lx: int in range(512):
		for ly: int in range(16):
			var edge: bool = ly < 2 or ly >= 14
			var dash_on: bool = ((lx / 16) % 2) == 0
			var c_lane: Color = Color(0.84, 0.65, 0.14, 0.90) if (edge or dash_on) else Color(0.10, 0.10, 0.10, 0.65)
			lane_img.set_pixel(lx, ly, c_lane)
	var t_lane_border: ImageTexture = ImageTexture.create_from_image(lane_img)
	_procedural_textures.append(t_lane_border)
	_spawn_decal(root, "ForkliftLaneBorder_E", Vector3(4.50, 0.04, -99.0), Vector3(48.0, 0.20, 0.20), Vector3(0.0, 90.0, 0.0), t_lane_border, null, 0.84)
	_spawn_decal(root, "ForkliftLaneBorder_W", Vector3(-7.45, 0.04, -99.0), Vector3(48.0, 0.20, 0.20), Vector3(0.0, 90.0, 0.0), t_lane_border, null, 0.84)
	_spawn_decal(root, "ForkliftParkBayChevron_N", Vector3(-15.70, 0.04, -90.2), Vector3(3.80, 0.20, 0.22), Vector3.ZERO, _tex_chevron_alb, _tex_chevron_orm, 0.86)
	_spawn_decal(root, "ForkliftParkBayChevron_S", Vector3(-15.70, 0.04, -85.8), Vector3(3.80, 0.20, 0.22), Vector3.ZERO, _tex_chevron_alb, _tex_chevron_orm, 0.86)
	_spawn_decal(root, "RailPortalChevron_S", Vector3(-9.50, 0.04, -123.5), Vector3(11.60, 0.20, 0.28), Vector3.ZERO, _tex_chevron_alb, _tex_chevron_orm, 0.88)
	var kiosk_b: Basis = Basis(Vector3.UP, deg_to_rad(65.0))
	var kiosk_p: Vector3 = Vector3(-3.80, 0.04, -118.00)
	_spawn_decal(root, "DispatchKioskHazard_F", kiosk_p + kiosk_b * Vector3(0.0, 0.0, 1.05), Vector3(2.40, 0.20, 0.24), Vector3(0.0, 65.0, 0.0), _tex_chevron_alb, _tex_chevron_orm, 0.88)

	# Worn forklift rubber tire tracks along the 14m North Wing driving lane & bays
	for tz: float in [-79.0, -91.0, -103.0, -115.0]:
		_spawn_decal(root, "ForkliftTireLaneE_%d" % int(-tz), Vector3(1.10, 0.02, tz), Vector3(1.65, 0.14, 11.8), Vector3.ZERO, _tex_tire_alb, _tex_tire_orm, 0.86)
		_spawn_decal(root, "ForkliftTireLaneW_%d" % int(-tz), Vector3(-3.60, 0.02, tz), Vector3(1.65, 0.14, 11.8), Vector3(0.0, 4.0, 0.0), _tex_tire_alb, _tex_tire_orm, 0.82)
	_spawn_decal(root, "ForkliftTireTurnCharge", Vector3(-13.80, 0.02, -88.0), Vector3(1.50, 0.14, 8.20), Vector3(0.0, 82.0, 0.0), _tex_tire_alb, _tex_tire_orm, 0.86)
	_spawn_decal(root, "ForkliftTireTurnStockA", Vector3(13.80, 0.02, -48.0), Vector3(1.45, 0.14, 5.40), Vector3(0.0, -80.0, 0.0), _tex_tire_alb, _tex_tire_orm, 0.80)
	_spawn_decal(root, "ForkliftTireTurnStockB", Vector3(13.80, 0.02, -58.0), Vector3(1.45, 0.14, 5.40), Vector3(0.0, -78.0, 0.0), _tex_tire_alb, _tex_tire_orm, 0.82)

	# Damp capillary tide lines along West wall (X=-20.96), sealed South-East wall, North-East Corner Piers, and North Wall Dado
	for sz: float in [-42.0, -54.5, -67.0, -79.5, -92.0, -104.5, -118.0]:
		_spawn_decal(root, "TideWallW_%d" % int(-sz), Vector3(-20.96, 0.14, sz), Vector3(11.8, 0.28, 0.28), Vector3(90.0, 90.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.84)
	for sz_es: float in [-42.0, -54.5, -67.0, -79.5]:
		_spawn_decal(root, "TideWallE_S_%d" % int(-sz_es), Vector3(20.96, 0.14, sz_es), Vector3(11.8, 0.28, 0.28), Vector3(90.0, -90.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.84)
	_spawn_decal(root, "TideWallE_SouthCornerPier", Vector3(20.96, 0.14, -84.0), Vector3(3.8, 0.28, 0.28), Vector3(90.0, -90.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.84)
	_spawn_decal(root, "TideWallE_NorthCornerPier", Vector3(20.96, 0.14, -124.0), Vector3(3.8, 0.28, 0.28), Vector3(90.0, -90.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.84)
	_spawn_decal(root, "TideWallN_W", Vector3(-18.25, 0.14, -125.66), Vector3(5.2, 0.28, 0.28), Vector3(90.0, 0.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.84)
	_spawn_decal(root, "TideWallN_E1", Vector3(2.50, 0.14, -125.66), Vector3(11.2, 0.28, 0.28), Vector3(90.0, 0.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.84)
	_spawn_decal(root, "TideWallN_E2", Vector3(14.50, 0.14, -125.66), Vector3(11.2, 0.28, 0.28), Vector3(90.0, 0.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.84)

	# East L-Wing L-Junction Threshold Chevrons + Clean Perimeter Capillary Tide Lines (floor stays 100% empty!)
	_spawn_decal(root, "EastWingJunctionChevron_MainOpen", Vector3(21.00, 0.04, -104.00), Vector3(35.20, 0.20, 0.28), Vector3(0.0, 90.0, 0.0), _tex_chevron_alb, _tex_chevron_orm, 0.86)
	for ew_x: float in [28.0, 41.5, 55.0, 68.5, 82.0, 95.5, 108.5]:
		_spawn_decal(root, "TideEastWingS_%d" % int(ew_x), Vector3(ew_x, 0.14, -82.04), Vector3(13.0, 0.28, 0.28), Vector3(90.0, 0.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.82)
		_spawn_decal(root, "TideEastWingN_%d" % int(ew_x), Vector3(ew_x, 0.14, -125.96), Vector3(13.0, 0.28, 0.28), Vector3(90.0, 180.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.82)
	for ew_z: float in [-89.5, -104.0, -118.5]:
		_spawn_decal(root, "TideEastWingFE_%d" % int(-ew_z), Vector3(114.96, 0.14, ew_z), Vector3(14.0, 0.28, 0.28), Vector3(90.0, -90.0, 0.0), _tex_tide_alb, _tex_tide_orm, 0.82)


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
		["Oil_ColW48", Vector3(-20.10, 0.02, -48.66), 0.95],
		["Oil_ColE48", Vector3(20.10, 0.02, -48.66), 0.95],
		["Oil_NorthRailCask", Vector3(-9.50, 0.02, -77.50), 1.65],
		["Oil_NorthRailDock_88", Vector3(-9.50, 0.02, -88.00), 1.45],
		["Oil_NorthRailDock_102", Vector3(-9.50, 0.02, -102.00), 1.55],
		["Oil_NorthRailDock_116", Vector3(-9.50, 0.02, -116.00), 1.40],
		["Oil_NorthPortalThreshold", Vector3(-9.50, 0.02, -124.40), 1.75],
		["Oil_DispatchKiosk", Vector3(-3.80, 0.02, -118.00), 1.65],
		["Oil_StockBayA", Vector3(15.80, 0.02, -48.00), 1.25],
		["Oil_StockBayB", Vector3(15.80, 0.02, -58.00), 1.30],
		["Oil_StockBayC", Vector3(15.80, 0.02, -68.00), 1.25],
		["Oil_EastTarpPallet", Vector3(17.50, 0.02, -43.20), 1.45],
		["Oil_EastDrums", Vector3(18.40, 0.02, -53.00), 1.35],
		["Oil_ForkliftPark", Vector3(-15.70, 0.02, -88.00), 1.40],
		["Oil_ChargingBayDrums", Vector3(-19.50, 0.02, -91.60), 1.35],
		["Oil_ChargingBayBench", Vector3(-18.60, 0.02, -94.40), 1.20],
	]
	for spec: Array in spots:
		var s: float = float(spec[2])
		_spawn_decal(root, str(spec[0]), spec[1] as Vector3, Vector3(s, 0.16, s), Vector3(0.0, float(_decal_count) * 41.0, 0.0), _tex_oil_alb, _tex_oil_orm, 0.82)

	for rz: float in [-41.0, -49.0, -57.0, -65.0, -75.0, -85.0, -95.0, -108.0, -118.0]:
		if (rz >= -85.5 or rz <= -122.5):
			_spawn_decal(root, "RustWallE_%d" % int(-rz), Vector3(20.95, 2.35, rz), Vector3(0.55, 0.26, 1.45), Vector3(90.0, -90.0, 0.0), _tex_rust_alb, null, 0.80)
		_spawn_decal(root, "RustWallW_%d" % int(-rz), Vector3(-20.95, 2.35, rz), Vector3(0.55, 0.26, 1.45), Vector3(90.0, 90.0, 0.0), _tex_rust_alb, null, 0.80)
