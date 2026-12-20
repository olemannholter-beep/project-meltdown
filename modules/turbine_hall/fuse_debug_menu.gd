class_name FuseDebugMenu
extends CanvasLayer

## Developer Testing Menu toggled by F2 (hidden by default so gameplay stays 100% physical 3D).
## Allows instant breaking/fixing of all 5 6kV circuits (K-500 Big Fuse, PTN-1, PTN-2, TG-SN, RZM-488 Crane),
## toggling the 6kV Main Breaker, restocking the workshop fuse rack, and quick-warping between test stations.

const FSR_PRESETS: Array[Array] = [
	["MSAA 4x", 1.0],
	["FSR2 100%", 1.0],
	["FSR2 77%", 0.77],
	["FSR2 67%", 0.67],
	["FSR2 50%", 0.50],
]

var _player: TurbineHallPlayerController = null
var _switchgear: HVSwitchgear6kV3D = null
var _workshop: SparePartsWorkshop3D = null
var _carry: FuseCarryController3D = null
var _scene: TurbineHallScene = null

var _panel: PanelContainer = null
var _breaker_lbl: Label = null
var _held_lbl: Label = null
var _rack_lbl: Label = null
var _fsr_lbl: Label = null
var _fsr_preset_idx: int = 0
var _fsr_preset_btns: Array[Button] = []
var _taa_enabled: bool = false
var _taa_btn: Button = null
var _fps_refresh_acc: float = 0.0
var _sconce_val_lbl: Label = null
var _fl_val_lbl: Label = null
var _spec_val_lbl: Label = null
var _sconce_slider: HSlider = null
var _fl_slider: HSlider = null
var _spec_slider: HSlider = null
var _row_labels: Dictionary = {}  # circuit_id -> Label
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	layer = 100
	visible = false
	_rng.randomize()
	_build_ui()
	if not Engine.is_editor_hint():
		if not SignalBus.hv_breaker_changed.is_connected(_on_power_signal_changed):
			SignalBus.hv_breaker_changed.connect(_on_power_signal_changed)
		if not SignalBus.fuse_state_changed.is_connected(_on_fuse_signal_changed):
			SignalBus.fuse_state_changed.connect(_on_fuse_signal_changed)
	_sync_fsr_from_viewport()
	_refresh_status()


func _exit_tree() -> void:
	if not Engine.is_editor_hint():
		if SignalBus.hv_breaker_changed.is_connected(_on_power_signal_changed):
			SignalBus.hv_breaker_changed.disconnect(_on_power_signal_changed)
		if SignalBus.fuse_state_changed.is_connected(_on_fuse_signal_changed):
			SignalBus.fuse_state_changed.disconnect(_on_fuse_signal_changed)
	_row_labels.clear()
	_fsr_preset_btns.clear()
	_fsr_lbl = null
	_taa_btn = null
	_sconce_val_lbl = null
	_fl_val_lbl = null
	_spec_val_lbl = null
	_sconce_slider = null
	_fl_slider = null
	_spec_slider = null
	_player = null
	_switchgear = null
	_workshop = null
	_carry = null
	_scene = null


func setup(
	p_player: TurbineHallPlayerController,
	p_switchgear: HVSwitchgear6kV3D,
	p_workshop: SparePartsWorkshop3D,
	p_carry: FuseCarryController3D,
	p_scene: TurbineHallScene = null
) -> void:
	_player = p_player
	_switchgear = p_switchgear
	_workshop = p_workshop
	_carry = p_carry
	_scene = p_scene
	_sync_catwalk_sliders_from_scene()
	_refresh_status()


func qa_set_menu_visible(show_menu: bool) -> void:
	visible = show_menu
	_refresh_status()


func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or GameState.qa_smoke_mode:
		return
	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed and not ek.echo:
			if ek.physical_keycode == KEY_F2:
				_toggle_menu()
				get_viewport().set_input_as_handled()
			elif ek.physical_keycode == KEY_ESCAPE and visible:
				_set_menu_open(false)
				get_viewport().set_input_as_handled()


func _toggle_menu() -> void:
	_set_menu_open(not visible)


func _set_menu_open(open_state: bool) -> void:
	visible = open_state
	var lada: Lada2106Vehicle3D = _get_lada()
	var in_lada: bool = lada != null and lada.is_driven()
	var forklift: SovietForklift3D = _get_forklift()
	var in_forklift: bool = forklift != null and forklift.is_driven()
	if open_state:
		_sync_fsr_from_viewport()
		_refresh_status()
		if in_lada:
			lada.set_input_blocked(true)
		elif in_forklift:
			forklift.set_input_blocked(true)
		elif _player != null:
			_player.set_controls_enabled(false)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		if in_lada:
			lada.set_input_blocked(false)
		elif in_forklift:
			forklift.set_input_blocked(false)
		elif _player != null:
			_player.set_controls_enabled(true)
		if not GameState.qa_smoke_mode and DisplayServer.get_name() != "headless":
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.name = "FuseDebugPanel"
	_panel.position = Vector2(36.0, 36.0)
	_panel.custom_minimum_size = Vector2(820.0, 0.0)

	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.055, 0.082, 0.068, 0.94)
	sb.border_color = Color("#ffb000")
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(22)
	_panel.add_theme_stylebox_override("panel", sb)
	add_child(_panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_panel.add_child(vbox)

	var title_lbl: Label = Label.new()
	title_lbl.text = "SECTOR 84 — 6kV FUSE & DISPLAY DEBUG [F2]"
	title_lbl.add_theme_color_override("font_color", Color("#ffb000"))
	title_lbl.add_theme_font_size_override("font_size", 30)
	vbox.add_child(title_lbl)

	_held_lbl = Label.new()
	_held_lbl.add_theme_color_override("font_color", Color("#e6dec3"))
	_held_lbl.add_theme_font_size_override("font_size", 22)
	vbox.add_child(_held_lbl)

	_rack_lbl = Label.new()
	_rack_lbl.add_theme_color_override("font_color", Color("#9cc2a8"))
	_rack_lbl.add_theme_font_size_override("font_size", 22)
	vbox.add_child(_rack_lbl)

	var breaker_row: HBoxContainer = HBoxContainer.new()
	breaker_row.add_theme_constant_override("separation", 10)
	vbox.add_child(breaker_row)

	_breaker_lbl = Label.new()
	_breaker_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_breaker_lbl.add_theme_font_size_override("font_size", 24)
	breaker_row.add_child(_breaker_lbl)

	var btn_breaker: Button = Button.new()
	btn_breaker.text = "TOGGLE MAIN BREAKER"
	_style_btn(btn_breaker, 260.0)
	btn_breaker.pressed.connect(_on_toggle_breaker_pressed)
	breaker_row.add_child(btn_breaker)

	var sep1: HSeparator = HSeparator.new()
	vbox.add_child(sep1)

	var circuit_titles: Array[Array] = [
		["k500", "K-500 MAIN TURBINE [BIG]"],
		["ptn1", "PTN-1 FEEDWATER PUMP"],
		["ptn2", "PTN-2 FEEDWATER PUMP"],
		["tgsn", "TG-SN 6KV AUXILIARY"],
		["rzm_crane", "RZM-488 REFUEL CRANE"],
	]
	for item: Array in circuit_titles:
		var cid: String = str(item[0])
		var cname: String = str(item[1])
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		vbox.add_child(row)

		var name_lbl: Label = Label.new()
		name_lbl.text = cname
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.add_theme_color_override("font_color", Color("#e6dec3"))
		name_lbl.add_theme_font_size_override("font_size", 22)
		row.add_child(name_lbl)

		var st_lbl: Label = Label.new()
		st_lbl.custom_minimum_size = Vector2(130.0, 0.0)
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		st_lbl.add_theme_font_size_override("font_size", 22)
		row.add_child(st_lbl)
		_row_labels[cid] = st_lbl

		var brk_btn: Button = Button.new()
		brk_btn.text = "BREAK"
		_style_btn(brk_btn, 108.0)
		brk_btn.pressed.connect(_on_break_circuit.bind(cid))
		row.add_child(brk_btn)

		var fix_btn: Button = Button.new()
		fix_btn.text = "FIX"
		_style_btn(fix_btn, 92.0)
		fix_btn.pressed.connect(_on_fix_circuit.bind(cid))
		row.add_child(fix_btn)

	var sep2: HSeparator = HSeparator.new()
	vbox.add_child(sep2)

	var util_row: HBoxContainer = HBoxContainer.new()
	util_row.add_theme_constant_override("separation", 10)
	vbox.add_child(util_row)

	var btn_rand: Button = Button.new()
	btn_rand.text = "BREAK RANDOM"
	btn_rand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_rand)
	btn_rand.pressed.connect(_on_break_random)
	util_row.add_child(btn_rand)

	var btn_fix_all: Button = Button.new()
	btn_fix_all.text = "FIX ALL"
	btn_fix_all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_fix_all)
	btn_fix_all.pressed.connect(_on_fix_all)
	util_row.add_child(btn_fix_all)

	var btn_restock: Button = Button.new()
	btn_restock.text = "RESTOCK RACK"
	btn_restock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_restock)
	btn_restock.pressed.connect(_on_restock_rack)
	util_row.add_child(btn_restock)

	var btn_spawn_items: Button = Button.new()
	btn_spawn_items.text = "SPAWN TEST ITEMS"
	btn_spawn_items.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_spawn_items)
	btn_spawn_items.pressed.connect(_on_spawn_test_items)
	util_row.add_child(btn_spawn_items)

	var btn_satchel: Button = Button.new()
	btn_satchel.text = "TOGGLE SATCHEL (I)"
	btn_satchel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_satchel)
	btn_satchel.pressed.connect(_on_toggle_satchel_btn)
	util_row.add_child(btn_satchel)

	var tp_row: HBoxContainer = HBoxContainer.new()
	tp_row.add_theme_constant_override("separation", 10)
	vbox.add_child(tp_row)

	var btn_tp_6kv: Button = Button.new()
	btn_tp_6kv.text = "TP: 6kV BOX"
	btn_tp_6kv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_6kv)
	btn_tp_6kv.pressed.connect(_on_tp_6kv)
	tp_row.add_child(btn_tp_6kv)

	var btn_tp_ws: Button = Button.new()
	btn_tp_ws.text = "TP: WORKSHOP"
	btn_tp_ws.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_ws)
	btn_tp_ws.pressed.connect(_on_tp_workshop)
	tp_row.add_child(btn_tp_ws)

	var btn_tp_rzm: Button = Button.new()
	btn_tp_rzm.text = "TP: RZM BOOTH"
	btn_tp_rzm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_rzm)
	btn_tp_rzm.pressed.connect(_on_tp_rzm_booth)
	tp_row.add_child(btn_tp_rzm)

	var tp_row_2: HBoxContainer = HBoxContainer.new()
	tp_row_2.add_theme_constant_override("separation", 10)
	vbox.add_child(tp_row_2)

	var btn_tp_lobby: Button = Button.new()
	btn_tp_lobby.text = "TP: LOBBY (F1)"
	btn_tp_lobby.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_lobby)
	btn_tp_lobby.pressed.connect(_on_tp_lobby)
	tp_row_2.add_child(btn_tp_lobby)

	var btn_tp_server: Button = Button.new()
	btn_tp_server.text = "TP: SERVER (F3)"
	btn_tp_server.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_server)
	btn_tp_server.pressed.connect(_on_tp_server_room)
	tp_row_2.add_child(btn_tp_server)

	var btn_tp_ext: Button = Button.new()
	btn_tp_ext.text = "TP: EXTERIOR YARD"
	btn_tp_ext.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_ext)
	btn_tp_ext.pressed.connect(_on_tp_exterior)
	tp_row_2.add_child(btn_tp_ext)

	var btn_tp_kpp: Button = Button.new()
	btn_tp_kpp.text = "TP: KPP-1 GATE"
	btn_tp_kpp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_kpp)
	btn_tp_kpp.pressed.connect(_on_tp_kpp_gate)
	tp_row_2.add_child(btn_tp_kpp)

	var tp_row_3: HBoxContainer = HBoxContainer.new()
	tp_row_3.add_theme_constant_override("separation", 10)
	vbox.add_child(tp_row_3)

	var btn_tp_330: Button = Button.new()
	btn_tp_330.text = "TP: 330KV YARD"
	btn_tp_330.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_330)
	btn_tp_330.pressed.connect(_on_tp_330kv_yard)
	tp_row_3.add_child(btn_tp_330)

	var btn_tp_ct: Button = Button.new()
	btn_tp_ct.text = "TP: COOLING TOWERS"
	btn_tp_ct.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_ct)
	btn_tp_ct.pressed.connect(_on_tp_cooling_towers)
	tp_row_3.add_child(btn_tp_ct)

	var tp_row_4: HBoxContainer = HBoxContainer.new()
	tp_row_4.add_theme_constant_override("separation", 10)
	vbox.add_child(tp_row_4)

	var btn_tp_azs: Button = Button.new()
	btn_tp_azs.text = "TP: GAS STATION"
	btn_tp_azs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_azs)
	btn_tp_azs.pressed.connect(_on_tp_gas_station)
	tp_row_4.add_child(btn_tp_azs)

	var btn_tp_wh: Button = Button.new()
	btn_tp_wh.text = "TP: WAREHOUSE"
	btn_tp_wh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_wh)
	btn_tp_wh.pressed.connect(_on_tp_warehouse)
	tp_row_4.add_child(btn_tp_wh)

	var btn_tp_tun: Button = Button.new()
	btn_tp_tun.text = "TP: BLOCKED TUNNEL"
	btn_tp_tun.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_tun)
	btn_tp_tun.pressed.connect(_on_tp_blocked_tunnel)
	tp_row_4.add_child(btn_tp_tun)

	var btn_tp_cab: Button = Button.new()
	btn_tp_cab.text = "TP: TAIGA CABIN"
	btn_tp_cab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_cab)
	btn_tp_cab.pressed.connect(_on_tp_taiga_cabin)
	tp_row_4.add_child(btn_tp_cab)

	var lada_row: HBoxContainer = HBoxContainer.new()
	lada_row.add_theme_constant_override("separation", 10)
	vbox.add_child(lada_row)

	var btn_tp_lada: Button = Button.new()
	btn_tp_lada.text = "TP: LADA"
	btn_tp_lada.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_lada)
	btn_tp_lada.pressed.connect(_on_tp_lada)
	lada_row.add_child(btn_tp_lada)

	var btn_drv_lada: Button = Button.new()
	btn_drv_lada.text = "DRIVE LADA"
	btn_drv_lada.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_drv_lada)
	btn_drv_lada.pressed.connect(_on_drive_lada)
	lada_row.add_child(btn_drv_lada)

	var btn_rst_lada: Button = Button.new()
	btn_rst_lada.text = "RESET LADA"
	btn_rst_lada.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_rst_lada)
	btn_rst_lada.pressed.connect(_on_reset_lada)
	lada_row.add_child(btn_rst_lada)

	var fl_row: HBoxContainer = HBoxContainer.new()
	fl_row.add_theme_constant_override("separation", 10)
	vbox.add_child(fl_row)

	var btn_tp_fl: Button = Button.new()
	btn_tp_fl.text = "TP: FORKLIFT"
	btn_tp_fl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_tp_fl)
	btn_tp_fl.pressed.connect(_on_tp_forklift)
	fl_row.add_child(btn_tp_fl)

	var btn_drv_fl: Button = Button.new()
	btn_drv_fl.text = "DRIVE FORKLIFT"
	btn_drv_fl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_drv_fl)
	btn_drv_fl.pressed.connect(_on_drive_forklift)
	fl_row.add_child(btn_drv_fl)

	var btn_rst_fl: Button = Button.new()
	btn_rst_fl.text = "RESET FORKLIFT"
	btn_rst_fl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_btn(btn_rst_fl)
	btn_rst_fl.pressed.connect(_on_reset_forklift)
	fl_row.add_child(btn_rst_fl)

	var sep3: HSeparator = HSeparator.new()
	vbox.add_child(sep3)

	var fsr_header_row: HBoxContainer = HBoxContainer.new()
	fsr_header_row.add_theme_constant_override("separation", 10)
	vbox.add_child(fsr_header_row)

	_fsr_lbl = Label.new()
	_fsr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fsr_lbl.add_theme_color_override("font_color", Color("#9cc2a8"))
	_fsr_lbl.add_theme_font_size_override("font_size", 22)
	fsr_header_row.add_child(_fsr_lbl)

	_taa_btn = Button.new()
	_taa_btn.text = "TAA: OFF"
	_style_btn(_taa_btn, 165.0)
	_taa_btn.pressed.connect(_on_toggle_taa_pressed)
	fsr_header_row.add_child(_taa_btn)

	var fsr_row: HBoxContainer = HBoxContainer.new()
	fsr_row.add_theme_constant_override("separation", 10)
	vbox.add_child(fsr_row)

	var fsr_btn_titles: Array[String] = ["MSAA 4x", "FSR2 100%", "FSR2 77%", "FSR2 67%", "FSR2 50%"]
	_fsr_preset_btns.clear()
	for fi: int in range(fsr_btn_titles.size()):
		var fbtn: Button = Button.new()
		fbtn.text = fsr_btn_titles[fi]
		fbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_btn(fbtn)
		fbtn.pressed.connect(_apply_fsr_preset.bind(fi))
		fsr_row.add_child(fbtn)
		_fsr_preset_btns.append(fbtn)

	var sep4: HSeparator = HSeparator.new()
	vbox.add_child(sep4)

	var cw_hdr: Label = Label.new()
	cw_hdr.text = "CATWALK LIGHTING (TUNE & LOCK)"
	cw_hdr.add_theme_color_override("font_color", Color("#ffb000"))
	cw_hdr.add_theme_font_size_override("font_size", 22)
	vbox.add_child(cw_hdr)

	var sconce_pair: Array = _add_slider_row(vbox, "CATWALK SCONCES", 0.0, 80.0, 1.0, 60.0, _on_sconce_slider_changed)
	_sconce_slider = sconce_pair[0] as HSlider
	_sconce_val_lbl = sconce_pair[1] as Label

	var fl_pair: Array = _add_slider_row(vbox, "CATWALK FLUORESCENTS", 0.0, 40.0, 0.5, 30.0, _on_fl_slider_changed)
	_fl_slider = fl_pair[0] as HSlider
	_fl_val_lbl = fl_pair[1] as Label

	var spec_pair: Array = _add_slider_row(vbox, "CATWALK SPECULAR", 0.0, 1.50, 0.05, 1.20, _on_spec_slider_changed)
	_spec_slider = spec_pair[0] as HSlider
	_spec_val_lbl = spec_pair[1] as Label


func _add_slider_row(
	parent: VBoxContainer,
	title_txt: String,
	min_v: float,
	max_v: float,
	step_v: float,
	init_v: float,
	cb: Callable
) -> Array:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var lbl: Label = Label.new()
	lbl.text = title_txt
	lbl.custom_minimum_size = Vector2(260.0, 0.0)
	lbl.add_theme_color_override("font_color", Color("#e6dec3"))
	lbl.add_theme_font_size_override("font_size", 20)
	row.add_child(lbl)

	var sld: HSlider = HSlider.new()
	sld.min_value = min_v
	sld.max_value = max_v
	sld.step = step_v
	sld.value = init_v
	sld.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sld.custom_minimum_size = Vector2(260.0, 34.0)
	sld.value_changed.connect(cb)
	row.add_child(sld)

	var val_lbl: Label = Label.new()
	val_lbl.custom_minimum_size = Vector2(78.0, 0.0)
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_lbl.add_theme_color_override("font_color", Color("#ffb000"))
	val_lbl.add_theme_font_size_override("font_size", 20)
	val_lbl.text = "%.2f" % init_v
	row.add_child(val_lbl)
	return [sld, val_lbl]


func _sync_catwalk_sliders_from_scene() -> void:
	if _scene == null:
		return
	var sc_e: float = _scene.get_catwalk_sconce_energy()
	var fl_e: float = _scene.get_catwalk_fl_energy()
	var sp_v: float = _scene.get_catwalk_sconce_specular()
	if _sconce_slider != null:
		_sconce_slider.set_value_no_signal(sc_e)
	if _sconce_val_lbl != null:
		_sconce_val_lbl.text = "%.1f" % sc_e
	if _fl_slider != null:
		_fl_slider.set_value_no_signal(fl_e)
	if _fl_val_lbl != null:
		_fl_val_lbl.text = "%.1f" % fl_e
	if _spec_slider != null:
		_spec_slider.set_value_no_signal(sp_v)
	if _spec_val_lbl != null:
		_spec_val_lbl.text = "%.2f" % sp_v


func _on_sconce_slider_changed(v: float) -> void:
	if _scene != null:
		_scene.set_catwalk_sconce_energy(v)
	if _sconce_val_lbl != null:
		_sconce_val_lbl.text = "%.1f" % v


func _on_fl_slider_changed(v: float) -> void:
	if _scene != null:
		_scene.set_catwalk_fl_energy(v)
	if _fl_val_lbl != null:
		_fl_val_lbl.text = "%.1f" % v


func _on_spec_slider_changed(v: float) -> void:
	if _scene != null:
		_scene.set_catwalk_sconce_specular(v)
	if _spec_val_lbl != null:
		_spec_val_lbl.text = "%.2f" % v


func _style_btn(btn: Button, min_w: float = 0.0) -> void:
	btn.add_theme_font_size_override("font_size", 20)
	btn.custom_minimum_size = Vector2(min_w, 46.0)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not visible:
		return
	_fps_refresh_acc += delta
	if _fps_refresh_acc >= 0.35:
		_fps_refresh_acc = 0.0
		_refresh_fsr_status()


func _sync_fsr_from_viewport() -> void:
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	if vp.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2:
		_taa_enabled = false
		var best_idx: int = 2
		var best_diff: float = 999.0
		for fi: int in range(1, FSR_PRESETS.size()):
			var d: float = absf(vp.scaling_3d_scale - float(FSR_PRESETS[fi][1]))
			if d < best_diff:
				best_diff = d
				best_idx = fi
		_fsr_preset_idx = best_idx
	else:
		_fsr_preset_idx = 0
		_taa_enabled = vp.use_taa


func get_fsr_preset_index() -> int:
	return _fsr_preset_idx


func _on_toggle_taa_pressed() -> void:
	_taa_enabled = not _taa_enabled
	if _fsr_preset_idx >= 1:
		_fsr_preset_idx = 0
	_apply_fsr_preset(_fsr_preset_idx)


func _apply_fsr_preset(idx: int) -> void:
	_fsr_preset_idx = clampi(idx, 0, FSR_PRESETS.size() - 1)
	var vp: Viewport = get_viewport()
	if vp != null:
		var is_fp: bool = RenderingServer.get_current_rendering_method() == "forward_plus"
		if _fsr_preset_idx == 0:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
			vp.scaling_3d_scale = 1.0
			vp.msaa_3d = Viewport.MSAA_4X
			vp.use_taa = _taa_enabled and is_fp
		else:
			vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if is_fp else Viewport.SCALING_3D_MODE_BILINEAR
			vp.scaling_3d_scale = float(FSR_PRESETS[_fsr_preset_idx][1])
			vp.fsr_sharpness = 0.2
			vp.msaa_3d = Viewport.MSAA_DISABLED
			vp.use_taa = false
	_refresh_fsr_status()


func qa_test_fsr_toggle() -> void:
	assert(_panel != null and _panel.custom_minimum_size.x >= 800.0, "Expected enlarged F2 Debug Panel")
	var vp: Viewport = get_viewport()
	_apply_fsr_preset(1)
	if vp != null:
		assert(is_equal_approx(vp.scaling_3d_scale, 1.0))
	_apply_fsr_preset(3)
	if vp != null:
		assert(is_equal_approx(vp.scaling_3d_scale, 0.67))
	_taa_enabled = false
	_apply_fsr_preset(0)
	if vp != null:
		assert(not vp.use_taa)
	_taa_enabled = true
	_apply_fsr_preset(0)
	if vp != null:
		assert(is_equal_approx(vp.scaling_3d_scale, 1.0))
		assert(vp.msaa_3d == Viewport.MSAA_4X)
		if RenderingServer.get_current_rendering_method() == "forward_plus":
			assert(vp.use_taa)


func _refresh_fsr_status() -> void:
	var fps_val: int = int(round(Engine.get_frames_per_second()))
	var preset_name: String = str(FSR_PRESETS[_fsr_preset_idx][0])
	if _fsr_lbl != null:
		if _fsr_preset_idx == 0:
			var taa_tag: String = " + TAA" if _taa_enabled else ""
			_fsr_lbl.text = "DISPLAY: NATIVE 100%% (4x MSAA%s)  |  FPS: %d" % [taa_tag, fps_val]
			_fsr_lbl.add_theme_color_override("font_color", Color("#ffb000") if _taa_enabled else Color("#9cc2a8"))
		else:
			_fsr_lbl.text = "DISPLAY: %s (Sharp 0.2)  |  FPS: %d" % [preset_name, fps_val]
			_fsr_lbl.add_theme_color_override("font_color", Color("#ffb000"))
	if _taa_btn != null:
		_taa_btn.text = "TAA: OFF" if _taa_enabled else "TAA: OFF"
		var tcol: Color = Color("#ffb000") if _taa_enabled else Color("#e6dec3")
		_taa_btn.add_theme_color_override("font_color", tcol)
		_taa_btn.add_theme_color_override("font_hover_color", tcol)
		_taa_btn.add_theme_color_override("font_focus_color", tcol)
	for fi: int in range(_fsr_preset_btns.size()):
		var btn: Button = _fsr_preset_btns[fi]
		if is_instance_valid(btn):
			var active: bool = (fi == _fsr_preset_idx)
			var col: Color = Color("#ffb000") if active else Color("#e6dec3")
			btn.add_theme_color_override("font_color", col)
			btn.add_theme_color_override("font_hover_color", col)
			btn.add_theme_color_override("font_focus_color", col)


func _on_power_signal_changed(_isolated: bool) -> void:
	_refresh_status()


func _on_fuse_signal_changed(_cid: String, _state: Sector84Types.FuseState) -> void:
	_refresh_status()


func _refresh_status() -> void:
	if _held_lbl != null:
		var htxt: String = _carry.get_held_fuse_summary() if _carry != null else "NONE"
		_held_lbl.text = "HELD IN HAND: %s   [E pickup/place | Q drop/throw | 1-4 belt]" % htxt
	if _rack_lbl != null:
		var rcnt: int = _workshop.get_fuse_count() if _workshop != null else 0
		_rack_lbl.text = "WORKSHOP RACK SPARES: %d / 7" % rcnt
	if _breaker_lbl != null:
		var iso: bool = GameState.hv_main_breaker_isolated
		_breaker_lbl.text = "MAIN BREAKER: %s" % ("DOWN (SAFE)" if iso else "UP (6KV LIVE)")
		_breaker_lbl.add_theme_color_override("font_color", Color("#ffb000") if iso else Color("#33ff66"))

	for cid: String in _row_labels.keys():
		var lbl: Label = _row_labels[cid] as Label
		var fs: Sector84Types.FuseState = GameState.get_fuse_state(cid)
		match fs:
			Sector84Types.FuseState.INTACT:
				lbl.text = "INTACT"
				lbl.add_theme_color_override("font_color", Color("#33ff66"))
			Sector84Types.FuseState.BLOWN:
				lbl.text = "BLOWN"
				lbl.add_theme_color_override("font_color", Color("#ff2a2a"))
			Sector84Types.FuseState.EMPTY:
				lbl.text = "EMPTY"
				lbl.add_theme_color_override("font_color", Color("#ffb000"))
	_refresh_fsr_status()


func _on_toggle_breaker_pressed() -> void:
	GameState.set_hv_main_breaker_isolated(not GameState.hv_main_breaker_isolated)


func _on_break_circuit(cid: String) -> void:
	GameState.set_fuse_state(cid, Sector84Types.FuseState.BLOWN)


func _on_fix_circuit(cid: String) -> void:
	GameState.set_fuse_state(cid, Sector84Types.FuseState.INTACT)


func _on_break_random() -> void:
	var intact_list: Array[String] = []
	for cid: String in Sector84Types.FUSE_CIRCUITS:
		if GameState.get_fuse_state(cid) == Sector84Types.FuseState.INTACT:
			intact_list.append(cid)
	if intact_list.is_empty():
		return
	var pick: String = intact_list[_rng.randi_range(0, intact_list.size() - 1)]
	GameState.set_fuse_state(pick, Sector84Types.FuseState.BLOWN)


func _on_fix_all() -> void:
	GameState.reset_all_fuses()
	if GameState.hv_main_breaker_isolated:
		GameState.set_hv_main_breaker_isolated(false)


func _on_restock_rack() -> void:
	if _workshop != null:
		_workshop.restock_all_fuses()
	_refresh_status()


func _warp_player(pos: Vector3, look_target: Vector3) -> void:
	var lada: Lada2106Vehicle3D = _get_lada()
	if lada != null and lada.is_driven():
		lada.exit_vehicle_for_warp()
	var forklift: SovietForklift3D = _get_forklift()
	if forklift != null and forklift.is_driven():
		forklift.exit_vehicle_for_warp()
	if _player != null:
		_player.set_fly_mode(false)
		_player.velocity = Vector3.ZERO
		_player.global_position = pos
		_player.orient_toward(look_target)
	_set_menu_open(false)


func _get_lada() -> Lada2106Vehicle3D:
	if _scene != null and _scene.exterior_compound != null:
		return _scene.exterior_compound.get_lada_vehicle()
	return null


func _get_forklift() -> SovietForklift3D:
	if _scene != null and _scene.reactor_hall != null:
		return _scene.reactor_hall.get_forklift()
	return null


func _on_tp_forklift() -> void:
	var fl: SovietForklift3D = _get_forklift()
	if fl == null:
		return
	if fl.is_driven():
		fl.exit_vehicle_for_warp()
	var tp_pos: Vector3 = fl.global_transform * Vector3(-2.1, 0.04, 0.4)
	_warp_player(tp_pos, fl.global_position + Vector3(0.0, 1.0, 0.0))


func _on_drive_forklift() -> void:
	var fl: SovietForklift3D = _get_forklift()
	if fl == null or _player == null:
		return
	_set_menu_open(false)
	if not fl.is_driven():
		fl.enter_vehicle(_player)


func _on_reset_forklift() -> void:
	var fl: SovietForklift3D = _get_forklift()
	if fl != null:
		fl.reset_to_charging_bay()
	_set_menu_open(false)


func _on_tp_lada() -> void:
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(1)
	var lada: Lada2106Vehicle3D = _get_lada()
	if lada == null:
		_on_tp_exterior()
		return
	if lada.is_driven():
		lada.exit_vehicle_for_warp()
	var xf: Transform3D = lada.get_door_approach_transform()
	_warp_player(xf.origin, lada.global_position + Vector3(0.0, 0.85, 0.0))


func _on_drive_lada() -> void:
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(1)
	var lada: Lada2106Vehicle3D = _get_lada()
	if lada == null or _player == null:
		return
	_set_menu_open(false)
	if not lada.is_driven():
		lada.enter_vehicle(_player)


func _on_reset_lada() -> void:
	var lada: Lada2106Vehicle3D = _get_lada()
	if lada != null:
		lada.reset_to_parking_spot()
	_set_menu_open(false)


func _on_spawn_test_items() -> void:
	if _scene != null and _player != null:
		_scene.debug_spawn_items_in_front(_player)
	_set_menu_open(false)


func _on_toggle_satchel_btn() -> void:
	_set_menu_open(false)
	if _scene != null:
		var inv: PlayerInventoryController3D = _scene.get_inventory_controller()
		if inv != null:
			inv.toggle_satchel()


func _on_tp_6kv() -> void:
	if _switchgear != null:
		_switchgear.set_door_open_immediate(1.0)
	_warp_player(Vector3(10.10, 0.02, 16.95), Vector3(11.96, 1.48, 16.95))


func _on_tp_workshop() -> void:
	_warp_player(Vector3(4.80, 0.02, 55.35), Vector3(5.10, 1.32, 53.20))


func _on_tp_rzm_booth() -> void:
	var z_shift: float = RBMKRefuelState.HALL_Z_SHIFT
	_warp_player(Vector3(-11.75, 4.66, -54.50 + z_shift), Vector3(-10.85, 5.45, -54.50 + z_shift))


func _on_tp_lobby() -> void:
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(1)
	_warp_player(Vector3(-8.50, 5.02, -40.00), Vector3(-14.52, 6.20, -40.00))


func _on_tp_server_room() -> void:
	GameState.set_security_clearance_level(3)
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(3)
	_warp_player(Vector3(-5.80, 15.02, -40.00), Vector3(-16.60, 18.20, -40.00))


func _on_tp_exterior() -> void:
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(1)
	_warp_player(Vector3(-58.00, 4.42, -40.00), Vector3(-10.00, 18.00, -52.00))


func _on_tp_kpp_gate() -> void:
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(1)
	_warp_player(Vector3(-164.00, 4.42, -40.00), Vector3(-175.80, 6.20, -40.00))


func _on_tp_330kv_yard() -> void:
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(1)
	_warp_player(Vector3(-80.00, 4.42, -108.00), Vector3(-116.00, 10.00, -108.00))


func _on_tp_cooling_towers() -> void:
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(1)
	_warp_player(Vector3(36.00, 4.42, -62.00), Vector3(76.00, 34.00, -82.00))


func _on_tp_gas_station() -> void:
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(1)
	_warp_player(Vector3(-390.00, 4.45, -16.00), Vector3(-378.00, 5.80, -10.00))


func _on_tp_warehouse() -> void:
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(1)
	_warp_player(Vector3(-685.00, 4.45, -138.00), Vector3(-685.00, 6.20, -154.00))


func _on_tp_blocked_tunnel() -> void:
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(1)
	_warp_player(Vector3(-1608.00, 4.45, -110.00), Vector3(-1634.00, 6.80, -112.50))


func _on_tp_taiga_cabin() -> void:
	if _scene != null and _scene.elevator != null:
		_scene.elevator.ensure_floor_loaded(1)
	_warp_player(Vector3(-1571.80, 4.45, -190.00), Vector3(-1576.00, 5.95, -198.00))
