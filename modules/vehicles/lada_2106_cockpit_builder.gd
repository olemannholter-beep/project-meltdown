@tool
class_name Lada2106CockpitBuilder
extends RefCounted

## Phase 2 140+ Part Blender 5.3 CAD Builder for the 1984 VAZ-2106 "Zhiguli" Lada Sedan.
## Instantiates 6 articulated BasisU GLB assemblies:
##   - lada_2106_body_shell.glb (195 parts w/ real wheel-arch cutouts & hollow cargo trunk bay)
##   - lada_2106_door_fl.glb / lada_2106_door_fr.glb (hinged front doors w/ quarter-vent & door cards)
##   - lada_2106_trunk_lid.glb (hinged rear trunk deck w/ 1600 trim & torsion arms)
##   - lada_2106_wheel.glb x4 (32-seg lathe tire, tread lugs, stamped steel rim, hubcap, 4 lugs)
##   - lada_2106_steering_wheel.glb (3-spoke Bakelite rim + horn pad)
## Plus 100% physical 3D gauges (TEXTURE_FILTER_NEAREST), live throttled SubViewport mirror,
## dual windshield wipers, twin halogen headlights, and Layer-2 door/trunk/dash interactables.

const PATH_GLB_BODY: String = "res://assets/models/vehicles/lada_2106_body_shell.glb"
const PATH_GLB_DOOR_FL: String = "res://assets/models/vehicles/lada_2106_door_fl.glb"
const PATH_GLB_DOOR_FR: String = "res://assets/models/vehicles/lada_2106_door_fr.glb"
const PATH_GLB_TRUNK: String = "res://assets/models/vehicles/lada_2106_trunk_lid.glb"
const PATH_GLB_WHEEL: String = "res://assets/models/vehicles/lada_2106_wheel.glb"
const PATH_GLB_STEER: String = "res://assets/models/vehicles/lada_2106_steering_wheel.glb"

const PATH_RUST_DIFF: String = "res://assets/materials/polyhaven/rusty_metal_04/rusty_metal_04_diff_1k.png"
const PATH_RUST_NOR: String = "res://assets/materials/polyhaven/rusty_metal_04/rusty_metal_04_nor_gl_1k.png"
const PATH_RUST_ARM: String = "res://assets/materials/polyhaven/rusty_metal_04/rusty_metal_04_arm_1k.png"

const PATH_PLATE_NOR: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_nor_gl_2k.png"
const PATH_PLATE_ARM: String = "res://assets/materials/polyhaven/metal_plate_02/metal_plate_02_arm_2k.png"

const PATH_MAT_BAKELITE: String = "res://shared/materials/industrial_bakelite.tres"
const PATH_MAT_CHROME: String = "res://shared/materials/industrial_stainless_brushed.tres"
const PATH_MAT_RUBBER: String = "res://shared/materials/industrial_rubber_gasket.tres"
const PATH_MAT_BRASS: String = "res://shared/materials/industrial_brass_aged.tres"
const PATH_MAT_PLAQUE: String = "res://shared/materials/industrial_enamel_plaque.tres"
const PATH_FONT_VT323: String = "res://assets/fonts/VT323-Regular.ttf"
const PATH_FONT_COURIER: String = "res://assets/fonts/CourierPrime-Bold.ttf"
const PATH_FONT_KREMLIN: String = "res://assets/fonts/kremlin.ttf"


static func build_lada_visuals(owner_vehicle: Node3D) -> Dictionary:
	var materials: Array[Material] = []
	var textures: Array[Texture2D] = []
	var glb_meshes: Array[MeshInstance3D] = []
	var interactables: Dictionary = {}

	# --- Materials (Smooth Soviet Automotive Enamel + Poly Haven Rust + Sector 84) ---
	var enamel_nor: ImageTexture = _make_enamel_micro_normal(textures)
	var mat_paint: StandardMaterial3D = _make_enamel_mat("Lada2106Paint_IvoryOchre", Color("#b89b66"), 0.08, 0.36, 0.52, 0.24, enamel_nor)
	var mat_paint_hood: StandardMaterial3D = _make_enamel_mat("Lada2106Paint_HoodSatin", Color("#b29560"), 0.08, 0.38, 0.48, 0.26, enamel_nor)
	var mat_rust_sill: StandardMaterial3D = _make_pbr_mat(
		"Lada2106RockerRust", Color("#564132"), 0.42, 0.78, Vector3(0.85, 0.85, 0.85),
		PATH_RUST_DIFF, PATH_RUST_NOR, PATH_RUST_ARM, 0.70
	)
	var mat_underbody: StandardMaterial3D = _make_pbr_mat(
		"Lada2106UnderbodySteel", Color("#1c1e20"), 0.55, 0.74, Vector3(0.7, 0.7, 0.7),
		"", PATH_PLATE_NOR, PATH_PLATE_ARM, 0.45
	)
	var mat_wheel_silver: StandardMaterial3D = _make_pbr_mat(
		"Lada2106WheelSilver", Color("#9ea4aa"), 0.62, 0.36, Vector3(1.5, 1.5, 1.5),
		"", PATH_PLATE_NOR, PATH_PLATE_ARM, 0.35
	)
	var mat_grille_matte: StandardMaterial3D = _make_pbr_mat(
		"Lada2106GrilleMatte", Color("#141618"), 0.12, 0.62, Vector3(1.8, 1.8, 1.8),
		"", PATH_PLATE_NOR, PATH_PLATE_ARM, 0.30
	)
	var mat_tail_reflector: StandardMaterial3D = _make_std("Lada2106TailReflector", Color("#8a1212"), 0.15, 0.18)
	var mat_walnut: StandardMaterial3D = _make_pbr_mat(
		"Lada2106WalnutTrim", Color("#6a422a"), 0.04, 0.40, Vector3(1.6, 1.6, 1.6),
		"res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_diff_2k.png",
		"res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_nor_gl_2k.png",
		"res://assets/materials/polyhaven/oak_veneer_01/oak_veneer_01_arm_2k.png", 0.50
	)
	var mat_vinyl_seat: StandardMaterial3D = _make_pbr_mat(
		"Lada2106BrownVinyl", Color("#4e352a"), 0.02, 0.72, Vector3(2.0, 2.0, 2.0),
		"res://assets/materials/polyhaven/fabric_leather_02/fabric_leather_02_diff_1k.png",
		"res://assets/materials/polyhaven/fabric_leather_02/fabric_leather_02_nor_gl_1k.png",
		"res://assets/materials/polyhaven/fabric_leather_02/fabric_leather_02_arm_1k.png", 0.55
	)
	var mat_headliner: StandardMaterial3D = _make_pbr_mat(
		"Lada2106Headliner", Color("#9a9282"), 0.0, 0.88, Vector3(2.2, 2.2, 2.2),
		"res://assets/materials/polyhaven/poly_wool_herringbone/poly_wool_herringbone_diff_1k.png",
		"res://assets/materials/polyhaven/poly_wool_herringbone/poly_wool_herringbone_nor_gl_1k.png",
		"res://assets/materials/polyhaven/poly_wool_herringbone/poly_wool_herringbone_arm_1k.png", 0.45
	)
	var mat_needle: StandardMaterial3D = _make_emissive_std("Lada2106NeedleRed", Color("#ff3a28"), Color("#ff3a28"), 1.35)
	var mat_lada_badge: StandardMaterial3D = _make_emissive_std("Lada2106GrilleBadge", Color("#9a1818"), Color("#4d0a0a"), 0.45)
	var mat_glass: StandardMaterial3D = StandardMaterial3D.new()
	mat_glass.resource_name = "Lada2106WindshieldGlass"
	mat_glass.albedo_color = Color(0.68, 0.78, 0.82, 0.14)
	mat_glass.metallic = 0.05
	mat_glass.roughness = 0.06
	mat_glass.clearcoat_enabled = true
	mat_glass.clearcoat = 0.65
	mat_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_glass.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat_glass.cull_mode = BaseMaterial3D.CULL_DISABLED

	var mat_amber_turn: StandardMaterial3D = _make_std("Lada2106AmberSignal", Color("#c27214"), 0.12, 0.22)
	var mat_headlight_lens: StandardMaterial3D = _make_emissive_std("Lada2106HeadlightLens", Color(0.86, 0.88, 0.85, 0.48), Color("#fff0c9"), 0.06)
	mat_headlight_lens.metallic = 0.10
	mat_headlight_lens.roughness = 0.10
	mat_headlight_lens.clearcoat_enabled = true
	mat_headlight_lens.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_headlight_lens.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var mat_taillight_lens: StandardMaterial3D = _make_emissive_std("Lada2106TaillightLens", Color("#821414"), Color("#ff2218"), 0.18)
	var mat_brakelight_lens: StandardMaterial3D = _make_emissive_std("Lada2106BrakelightLens", Color("#941616"), Color("#ff2a1e"), 0.18)
	var mat_reverselight_lens: StandardMaterial3D = _make_emissive_std("Lada2106ReverselightLens", Color("#cac8c0"), Color("#ffeacc"), 0.06)

	var mat_jewel_ign: StandardMaterial3D = _make_emissive_std("Lada2106JewelIgn", Color("#6a1212"), Color("#ff2a22"), 0.05)
	var mat_jewel_brake: StandardMaterial3D = _make_emissive_std("Lada2106JewelBrake", Color("#732c0a"), Color("#ff6a18"), 0.05)
	var mat_jewel_high: StandardMaterial3D = _make_emissive_std("Lada2106JewelHighBeam", Color("#123666"), Color("#3fa2ff"), 0.0)
	var mat_jewel_low_fuel: StandardMaterial3D = _make_emissive_std("Lada2106JewelLowFuel", Color("#7a1a0e"), Color("#ff3a18"), 0.04)
	var mat_jewel_boost: StandardMaterial3D = _make_emissive_std("Lada2106JewelBoost", Color("#6b3b0a"), Color("#ff9e18"), 0.04)

	var mat_bakelite: Material = _load_mat(PATH_MAT_BAKELITE, Color("#141414"))
	var mat_chrome: Material = _load_mat(PATH_MAT_CHROME, Color("#c2c8cc"))
	var mat_rubber: Material = _load_mat(PATH_MAT_RUBBER, Color("#141516"))
	var mat_brass: Material = _load_mat(PATH_MAT_BRASS, Color("#a88642"))
	var mat_plaque: Material = _load_mat(PATH_MAT_PLAQUE, Color("#181b1c"))

	for m: Material in [
		mat_paint, mat_paint_hood, mat_rust_sill, mat_underbody,
		mat_wheel_silver, mat_grille_matte, mat_tail_reflector, mat_walnut,
		mat_vinyl_seat, mat_headliner, mat_needle, mat_lada_badge, mat_glass,
		mat_amber_turn, mat_headlight_lens, mat_taillight_lens,
		mat_brakelight_lens, mat_reverselight_lens, mat_jewel_ign, mat_jewel_brake, mat_jewel_high, mat_jewel_low_fuel, mat_jewel_boost,
	]:
		materials.append(m)

	var slot_map: Dictionary = {
		"lada_paint": mat_paint,
		"lada_paint_hood": mat_paint_hood,
		"lada_rust_sill": mat_rust_sill,
		"lada_underbody": mat_underbody,
		"lada_chrome": mat_chrome,
		"lada_wheel_silver": mat_wheel_silver,
		"lada_grille_matte": mat_grille_matte,
		"lada_tail_reflector": mat_tail_reflector,
		"lada_bakelite": mat_bakelite,
		"lada_walnut": mat_walnut,
		"lada_vinyl": mat_vinyl_seat,
		"lada_headliner": mat_headliner,
		"lada_rubber": mat_rubber,
		"lada_glass": mat_glass,
		"lada_badge_red": mat_lada_badge,
		"lada_amber": mat_amber_turn,
		"lada_headlight_lens": mat_headlight_lens,
		"lada_taillight_lens": mat_taillight_lens,
		"lada_brakelight_lens": mat_brakelight_lens,
		"lada_reverselight_lens": mat_reverselight_lens,
		"lada_plaque": mat_plaque,
	}

	var vfont: Font = load(PATH_FONT_VT323) as Font if ResourceLoader.exists(PATH_FONT_VT323) else null
	var cfont: Font = load(PATH_FONT_COURIER) as Font if ResourceLoader.exists(PATH_FONT_COURIER) else null
	var kfont: Font = load(PATH_FONT_KREMLIN) as Font if ResourceLoader.exists(PATH_FONT_KREMLIN) else null

	var visual_root: Node3D = Node3D.new()
	visual_root.name = "Lada2106VisualRoot"
	owner_vehicle.add_child(visual_root)

	# --- 1. Blender 5.3 Body Shell CAD (195 parts) ---
	var body_inst: Node3D = _instantiate_glb(visual_root, "Lada2106BodyShellCAD", PATH_GLB_BODY, slot_map, glb_meshes)
	if body_inst == null:
		body_inst = Node3D.new()
		body_inst.name = "Lada2106BodyShellFallback"
		visual_root.add_child(body_inst)

	# Flushed Soviet License Plates + Glovebox Plaque
	_add_license_plate(visual_root, "FrontPlate", Vector3(0.0, 0.285, -2.147), Vector3(0.0, 180.0, 0.0), "84-04 МНТ", mat_plaque, kfont)
	_add_license_plate(visual_root, "RearPlate", Vector3(0.0, 0.59, 2.054), Vector3.ZERO, "84-04 МНТ", mat_plaque, kfont)
	_add_plaque_small(visual_root, "GloveboxPlaque", Vector3(0.35, 0.75, -0.482), Vector3.ZERO, 0.24, 0.048, "VAZ-2106 - SECTOR 84", mat_plaque, kfont)

	# --- 2. Articulated Front Left & Front Right Doors ---
	var door_fl_pivot: Node3D = Node3D.new()
	door_fl_pivot.name = "DoorPivot_FL"
	door_fl_pivot.position = Vector3(-0.785, 0.58, -0.555)
	visual_root.add_child(door_fl_pivot)
	_instantiate_glb(door_fl_pivot, "DoorFL_CAD", PATH_GLB_DOOR_FL, slot_map, glb_meshes)

	var door_fr_pivot: Node3D = Node3D.new()
	door_fr_pivot.name = "DoorPivot_FR"
	door_fr_pivot.position = Vector3(0.785, 0.58, -0.555)
	visual_root.add_child(door_fr_pivot)
	_instantiate_glb(door_fr_pivot, "DoorFR_CAD", PATH_GLB_DOOR_FR, slot_map, glb_meshes)

	# --- 3. Articulated Rear Cargo Trunk Lid & 2 Cargo Slots (Left Jerrycan Cradle + Right Bay) ---
	var trunk_pivot: Node3D = Node3D.new()
	trunk_pivot.name = "TrunkLidPivot"
	trunk_pivot.position = Vector3(0.0, 0.840, 1.07)
	visual_root.add_child(trunk_pivot)
	_instantiate_glb(trunk_pivot, "TrunkLid_CAD", PATH_GLB_TRUNK, slot_map, glb_meshes)

	var cargo_slot_0: Marker3D = Marker3D.new()
	cargo_slot_0.name = "TrunkCargoSlot_0"
	cargo_slot_0.position = Vector3(-0.32, 0.455, 1.50)
	visual_root.add_child(cargo_slot_0)

	# Physical Left Trunk Jerrycan Cradle & Buckled Canvas Strap ("КАНИСТРА 20Л")
	var cradle_root: Node3D = Node3D.new()
	cradle_root.name = "TrunkJerrycanCradle"
	cradle_root.position = Vector3(-0.32, 0.452, 1.50)
	visual_root.add_child(cradle_root)
	_add_box(cradle_root, "CradleTrayBase", Vector3(0.34, 0.014, 0.24), Vector3(0.0, 0.004, 0.0), mat_underbody)
	_add_box(cradle_root, "CradleRailFront", Vector3(0.35, 0.082, 0.016), Vector3(0.0, 0.044, -0.122), mat_underbody)
	_add_box(cradle_root, "CradleRailRear", Vector3(0.35, 0.082, 0.016), Vector3(0.0, 0.044, 0.122), mat_underbody)
	_add_box(cradle_root, "CradleRailLeft", Vector3(0.016, 0.082, 0.24), Vector3(-0.172, 0.044, 0.0), mat_underbody)
	_add_box(cradle_root, "CradleRailRight", Vector3(0.016, 0.082, 0.24), Vector3(0.172, 0.044, 0.0), mat_underbody)
	_add_plaque_small(cradle_root, "CradlePlaque", Vector3(0.0, 0.056, 0.132), Vector3(-18.0, 0.0, 0.0), 0.20, 0.038, "КАНИСТРА 20Л", mat_plaque, kfont)

	var strap_pivot: Node3D = Node3D.new()
	strap_pivot.name = "TrunkCradleStrapPivot"
	strap_pivot.position = Vector3(0.0, 0.068, -0.118)
	strap_pivot.rotation_degrees = Vector3(-68.0, 0.0, 0.0) # Unfastened rest pose
	cradle_root.add_child(strap_pivot)
	_add_box(strap_pivot, "CradleStrapBand", Vector3(0.042, 0.010, 0.26), Vector3(0.0, 0.285, 0.125), mat_vinyl_seat)
	_add_box(strap_pivot, "CradleStrapDownL", Vector3(0.042, 0.295, 0.012), Vector3(0.0, 0.145, 0.002), mat_vinyl_seat)
	_add_box(strap_pivot, "CradleStrapDownR", Vector3(0.042, 0.295, 0.012), Vector3(0.0, 0.145, 0.245), mat_vinyl_seat)
	_add_box(strap_pivot, "CradleStrapBuckle", Vector3(0.054, 0.032, 0.018), Vector3(0.0, 0.175, 0.248), mat_brass)

	var cargo_slot_1: Marker3D = Marker3D.new()
	cargo_slot_1.name = "TrunkCargoSlot_1"
	cargo_slot_1.position = Vector3(0.32, 0.455, 1.58)
	visual_root.add_child(cargo_slot_1)
	_add_box(visual_root, "RightCargoMat", Vector3(0.38, 0.010, 0.42), Vector3(0.32, 0.450, 1.58), mat_rubber)

	# --- 3B. Physical Hinged Right-Rear Fuel Flap + Recess + Brass Screw Cap ---
	var fuel_bay_root: Node3D = Node3D.new()
	fuel_bay_root.name = "FuelFillerBay"
	fuel_bay_root.position = Vector3(0.794, 0.750, 1.495)
	visual_root.add_child(fuel_bay_root)
	_add_box(fuel_bay_root, "FuelPocketBezel", Vector3(0.016, 0.120, 0.134), Vector3(-0.002, 0.0, 0.0), mat_rubber)
	_add_box(fuel_bay_root, "FuelPocketWell", Vector3(0.012, 0.096, 0.108), Vector3(0.001, 0.0, 0.0), mat_grille_matte)
	_add_cyl(fuel_bay_root, "FuelFillerNeck", 0.026, 0.024, Vector3(0.005, 0.0, 0.0), mat_chrome, Vector3(0.0, 0.0, 90.0), 14)

	var fuel_cap_pivot: Node3D = Node3D.new()
	fuel_cap_pivot.name = "FuelCapPivot"
	fuel_cap_pivot.position = Vector3(0.012, 0.0, 0.0)
	fuel_bay_root.add_child(fuel_cap_pivot)
	_add_cyl(fuel_cap_pivot, "FuelBrassCap", 0.028, 0.016, Vector3(0.002, 0.0, 0.0), mat_brass, Vector3(0.0, 0.0, 90.0), 16)
	_add_box(fuel_cap_pivot, "FuelCapGripBar", Vector3(0.010, 0.014, 0.052), Vector3(0.008, 0.0, 0.0), mat_brass)
	_add_box(fuel_bay_root, "FuelCapTether", Vector3(0.005, 0.048, 0.008), Vector3(0.008, -0.028, 0.032), mat_rubber, Vector3(14.0, 0.0, 0.0))

	var fuel_flap_pivot: Node3D = Node3D.new()
	fuel_flap_pivot.name = "FuelFlapPivot"
	fuel_flap_pivot.position = Vector3(0.012, 0.0, -0.066)
	fuel_bay_root.add_child(fuel_flap_pivot)
	_add_box(fuel_flap_pivot, "FuelFlapDoor", Vector3(0.008, 0.112, 0.128), Vector3(0.002, 0.0, 0.066), mat_paint)
	_add_box(fuel_flap_pivot, "FuelFlapFingerLip", Vector3(0.008, 0.034, 0.012), Vector3(0.006, 0.0, 0.125), mat_chrome)

	# --- 4. Dual Articulated Windshield Wipers (Aligned to Bowed Windshield Plane) ---
	var wiper_plane: Node3D = Node3D.new()
	wiper_plane.name = "WindshieldWiperPlane"
	wiper_plane.position = Vector3(0.0, 0.855, -0.785)
	wiper_plane.rotation_degrees = Vector3(30.0, 0.0, 0.0)
	visual_root.add_child(wiper_plane)

	var wiper_pivots: Array[Node3D] = []
	for w_idx: int in range(2):
		var wx: float = -0.34 if w_idx == 0 else 0.14
		var wp: Node3D = Node3D.new()
		wp.name = "WiperPivot_%s" % ("L" if w_idx == 0 else "R")
		wp.position = Vector3(wx, 0.015, 0.018)
		wp.rotation_degrees = Vector3(0.0, 0.0, -76.0)
		wiper_plane.add_child(wp)
		_add_cyl(wp, "WiperHub", 0.012, 0.018, Vector3.ZERO, mat_chrome, Vector3(90.0, 0.0, 0.0), 10)
		_add_box(wp, "WiperArm", Vector3(0.012, 0.34, 0.008), Vector3(0.0, 0.17, 0.006), mat_bakelite)
		_add_box(wp, "WiperBlade", Vector3(0.014, 0.32, 0.014), Vector3(0.010, 0.24, 0.002), mat_rubber, Vector3(0.0, 0.0, -6.0))
		wiper_pivots.append(wp)

	# --- 5. 4 Articulated CAD Wheels ---
	var wheel_pivots: Array[Node3D] = []
	var wheel_spins: Array[Node3D] = []
	var wheel_offsets: Array[Vector3] = [
		Vector3(-0.68, 0.305, -1.212),
		Vector3(0.68, 0.305, -1.212),
		Vector3(-0.68, 0.305, 1.212),
		Vector3(0.68, 0.305, 1.212),
	]
	var wheel_names: Array[String] = ["FL", "FR", "RL", "RR"]
	for wi: int in range(4):
		var wpiv: Node3D = Node3D.new()
		wpiv.name = "WheelPivot_%s" % wheel_names[wi]
		wpiv.position = wheel_offsets[wi]
		visual_root.add_child(wpiv)
		wheel_pivots.append(wpiv)

		var wspin: Node3D = Node3D.new()
		wspin.name = "WheelSpin_%s" % wheel_names[wi]
		wpiv.add_child(wspin)
		wheel_spins.append(wspin)

		# Flip left-side wheel 180° around Y so hubcap faces outward (-X)!
		var w_holder: Node3D = Node3D.new()
		w_holder.name = "WheelOrient_%s" % wheel_names[wi]
		if wi == 0 or wi == 2:
			w_holder.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		wspin.add_child(w_holder)
		var w_inst: Node3D = _instantiate_glb(w_holder, "WheelCAD_%s" % wheel_names[wi], PATH_GLB_WHEEL, slot_map, glb_meshes)
		if w_inst == null:
			_add_cyl(w_holder, "WheelFallback_%s" % wheel_names[wi], 0.305, 0.175, Vector3.ZERO, mat_rubber, Vector3(0.0, 0.0, 90.0), 20)

	# --- 6. 100% Physical 3D Cockpit Controls & 2106 Gauges ---
	var cockpit_root: Node3D = Node3D.new()
	cockpit_root.name = "CockpitControlsRoot"
	visual_root.add_child(cockpit_root)

	var gear_lbl: Label3D = Label3D.new()
	gear_lbl.name = "GearIndicatorPlateLabel"
	gear_lbl.text = "PARK"
	gear_lbl.font = vfont if vfont != null else cfont
	gear_lbl.font_size = 24
	gear_lbl.pixel_size = 0.0022
	gear_lbl.modulate = Color("#33ff66")
	gear_lbl.position = Vector3(0.0, 0.491, -0.22)
	gear_lbl.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	cockpit_root.add_child(gear_lbl)

	var shifter_pivot: Node3D = Node3D.new()
	shifter_pivot.name = "FloorShifterPivot"
	shifter_pivot.position = Vector3(0.0, 0.47, -0.35)
	cockpit_root.add_child(shifter_pivot)
	_add_cyl(shifter_pivot, "ShifterBoot", 0.045, 0.06, Vector3(0.0, 0.02, 0.0), mat_rubber, Vector3.ZERO, 12)
	_add_cyl(shifter_pivot, "ShifterShaft", 0.009, 0.24, Vector3(0.0, 0.14, 0.0), mat_chrome, Vector3.ZERO, 10)
	_add_cyl(shifter_pivot, "ShifterKnob", 0.024, 0.042, Vector3(0.0, 0.26, 0.0), mat_bakelite, Vector3.ZERO, 12)

	var handbrake_pivot: Node3D = Node3D.new()
	handbrake_pivot.name = "HandbrakePivot"
	handbrake_pivot.position = Vector3(0.0, 0.47, 0.04)
	handbrake_pivot.rotation_degrees = Vector3(28.0, 0.0, 0.0)
	cockpit_root.add_child(handbrake_pivot)
	_add_box(handbrake_pivot, "HandbrakeShaft", Vector3(0.018, 0.022, 0.24), Vector3(0.0, 0.02, -0.11), mat_chrome)
	_add_cyl(handbrake_pivot, "HandbrakeGrip", 0.016, 0.11, Vector3(0.0, 0.02, -0.20), mat_bakelite, Vector3(90.0, 0.0, 0.0), 10)

	# 2106 Analog Gauge Cluster (Speedo, Tach, Fuel, Coolant Temp + 3 Indicator Jewels)
	var cluster_root: Node3D = Node3D.new()
	cluster_root.name = "InstrumentCluster2106"
	cluster_root.position = Vector3(-0.35, 0.818, -0.492)
	cluster_root.rotation_degrees = Vector3(14.0, 0.0, 0.0)
	cockpit_root.add_child(cluster_root)

	var dial_tex_speedo: ImageTexture = _build_dial_texture(0, 160, 8, false, textures)
	var dial_tex_tach: ImageTexture = _build_dial_texture(0, 7, 7, true, textures)
	var dial_tex_small: ImageTexture = _build_dial_texture(0, 100, 4, false, textures)
	var dial_tex_boost: ImageTexture = _build_dial_texture(0, 100, 5, false, textures, true)

	var dash_backlight_mats: Array[StandardMaterial3D] = []
	var speedo_res: Dictionary = _add_3d_gauge(cluster_root, "SpeedometerGauge", Vector3(-0.115, 0.005, 0.0), 0.052, dial_tex_speedo, mat_chrome, mat_needle, materials)
	var tach_res: Dictionary = _add_3d_gauge(cluster_root, "TachometerGauge", Vector3(0.115, 0.005, 0.0), 0.052, dial_tex_tach, mat_chrome, mat_needle, materials)
	var fuel_res: Dictionary = _add_3d_gauge(cluster_root, "FuelGauge", Vector3(0.225, 0.012, 0.0), 0.024, dial_tex_small, mat_chrome, mat_needle, materials)
	var temp_res: Dictionary = _add_3d_gauge(cluster_root, "CoolantTempGauge", Vector3(0.285, 0.012, 0.0), 0.024, dial_tex_small, mat_chrome, mat_needle, materials)
	var boost_res: Dictionary = _add_3d_gauge(cluster_root, "BoostGauge", Vector3(0.345, 0.012, 0.0), 0.024, dial_tex_boost, mat_chrome, mat_needle, materials)
	dash_backlight_mats.append(speedo_res["dial_mat"] as StandardMaterial3D)
	dash_backlight_mats.append(tach_res["dial_mat"] as StandardMaterial3D)
	dash_backlight_mats.append(fuel_res["dial_mat"] as StandardMaterial3D)
	dash_backlight_mats.append(temp_res["dial_mat"] as StandardMaterial3D)
	dash_backlight_mats.append(boost_res["dial_mat"] as StandardMaterial3D)

	_add_box(cluster_root, "JewelBezelIgn", Vector3(0.018, 0.012, 0.006), Vector3(-0.030, 0.036, 0.002), mat_bakelite)
	_add_box(cluster_root, "JewelLampIgn", Vector3(0.013, 0.008, 0.007), Vector3(-0.030, 0.036, 0.003), mat_jewel_ign)
	_add_box(cluster_root, "JewelBezelBrake", Vector3(0.018, 0.012, 0.006), Vector3(0.0, 0.036, 0.002), mat_bakelite)
	_add_box(cluster_root, "JewelLampBrake", Vector3(0.013, 0.008, 0.007), Vector3(0.0, 0.036, 0.003), mat_jewel_brake)
	_add_box(cluster_root, "JewelBezelHigh", Vector3(0.018, 0.012, 0.006), Vector3(0.030, 0.036, 0.002), mat_bakelite)
	_add_box(cluster_root, "JewelLampHigh", Vector3(0.013, 0.008, 0.007), Vector3(0.030, 0.036, 0.003), mat_jewel_high)
	_add_box(cluster_root, "JewelBezelBoost", Vector3(0.016, 0.011, 0.006), Vector3(0.345, 0.044, 0.002), mat_bakelite)
	_add_box(cluster_root, "JewelLampBoost", Vector3(0.011, 0.007, 0.007), Vector3(0.345, 0.044, 0.003), mat_jewel_boost)
	_add_box(cluster_root, "JewelBezelLowFuel", Vector3(0.016, 0.011, 0.006), Vector3(0.225, 0.044, 0.002), mat_bakelite)
	_add_box(cluster_root, "JewelLampLowFuel", Vector3(0.011, 0.007, 0.007), Vector3(0.225, 0.044, 0.003), mat_jewel_low_fuel)

	# CAD Steering Wheel (2-node tilt + pure local Z spin rig) + Wiper Stalk + Ignition Key + Headlight Rocker
	var steering_tilt: Node3D = Node3D.new()
	steering_tilt.name = "SteeringColumnTilt"
	steering_tilt.position = Vector3(-0.35, 0.835, -0.34)
	steering_tilt.rotation_degrees = Vector3(-26.0, 0.0, 0.0)
	cockpit_root.add_child(steering_tilt)

	var steering_wheel: Node3D = Node3D.new()
	steering_wheel.name = "SteeringWheelPivot"
	steering_tilt.add_child(steering_wheel)
	_instantiate_glb(steering_wheel, "SteeringWheel_CAD", PATH_GLB_STEER, slot_map, glb_meshes)

	var wiper_stalk_pivot: Node3D = Node3D.new()
	wiper_stalk_pivot.name = "WiperStalkPivot"
	wiper_stalk_pivot.position = Vector3(-0.39, 0.81, -0.43)
	cockpit_root.add_child(wiper_stalk_pivot)
	_add_box(wiper_stalk_pivot, "WiperStalkArm", Vector3(0.11, 0.010, 0.012), Vector3(-0.055, 0.0, 0.0), mat_bakelite)
	_add_cyl(wiper_stalk_pivot, "WiperStalkTip", 0.009, 0.024, Vector3(-0.11, 0.0, 0.0), mat_bakelite, Vector3(0.0, 0.0, 90.0), 8)

	var ign_pivot: Node3D = Node3D.new()
	ign_pivot.name = "IgnitionKeyPivot"
	ign_pivot.position = Vector3(-0.22, 0.72, -0.495)
	cockpit_root.add_child(ign_pivot)
	_add_cyl(ign_pivot, "IgnitionCylinder", 0.016, 0.022, Vector3.ZERO, mat_chrome, Vector3(90.0, 0.0, 0.0), 12)
	_add_box(ign_pivot, "IgnitionKeyBlade", Vector3(0.006, 0.024, 0.026), Vector3(0.0, 0.0, 0.018), mat_brass)

	var hl_sw_pivot: Node3D = Node3D.new()
	hl_sw_pivot.name = "HeadlightSwitchPivot"
	hl_sw_pivot.position = Vector3(-0.06, 0.745, -0.495)
	cockpit_root.add_child(hl_sw_pivot)
	_add_box(hl_sw_pivot, "HeadlightSwitchBase", Vector3(0.026, 0.034, 0.014), Vector3.ZERO, mat_plaque)
	_add_box(hl_sw_pivot, "HeadlightSwitchRocker", Vector3(0.018, 0.024, 0.018), Vector3(0.0, 0.0, 0.012), mat_chrome)

	# --- 7. Live Throttled Rear-View Mirror (SubViewport 256x96, gated in headless/editor) ---
	var mirror_vp: SubViewport = null
	var mirror_cam: Camera3D = null
	var mirror_cam_mount: Node3D = Node3D.new()
	mirror_cam_mount.name = "RearMirrorCameraMount"
	mirror_cam_mount.position = Vector3(0.0, 1.22, 0.78)
	mirror_cam_mount.rotation_degrees = Vector3(-4.0, 180.0, 0.0)
	cockpit_root.add_child(mirror_cam_mount)

	var mirror_mat: StandardMaterial3D = _make_std("Lada2106RearMirrorMat", Color("#566066"), 0.85, 0.14)
	materials.append(mirror_mat)

	if not Engine.is_editor_hint() and DisplayServer.get_name() != "headless":
		mirror_vp = SubViewport.new()
		mirror_vp.name = "RearViewMirrorViewport"
		mirror_vp.size = Vector2i(256, 96)
		var proj_msaa: int = int(ProjectSettings.get_setting("rendering/anti_aliasing/quality/msaa_3d", Viewport.MSAA_4X))
		mirror_vp.msaa_3d = clampi(proj_msaa, Viewport.MSAA_DISABLED, Viewport.MSAA_8X) as Viewport.MSAA
		mirror_vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		mirror_vp.use_taa = false
		mirror_vp.use_hdr_2d = false
		mirror_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		cockpit_root.add_child(mirror_vp)

		var mirror_env: Environment = Environment.new()
		mirror_env.background_mode = Environment.BG_COLOR
		mirror_env.background_color = Color("#0c1420")
		mirror_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		mirror_env.ambient_light_color = Color("#5a7496")
		mirror_env.ambient_light_energy = 0.24
		mirror_env.tonemap_mode = Environment.TONE_MAPPER_ACES
		mirror_env.glow_enabled = false
		mirror_env.ssao_enabled = false
		mirror_env.ssil_enabled = false
		mirror_env.ssr_enabled = false
		mirror_env.sdfgi_enabled = false
		mirror_env.volumetric_fog_enabled = false
		mirror_env.fog_enabled = true
		mirror_env.fog_light_color = Color("#1b2838")
		mirror_env.fog_density = 0.008

		mirror_cam = Camera3D.new()
		mirror_cam.name = "RearMirrorCamera3D"
		mirror_cam.fov = 52.0
		mirror_cam.near = 0.25
		mirror_cam.far = 160.0
		mirror_cam.environment = mirror_env
		mirror_vp.add_child(mirror_cam)

		mirror_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mirror_mat.albedo_color = Color.WHITE
		mirror_mat.albedo_texture = mirror_vp.get_texture()
		mirror_mat.emission_enabled = true
		mirror_mat.emission = Color.WHITE
		mirror_mat.emission_texture = mirror_vp.get_texture()
		mirror_mat.emission_energy_multiplier = 0.72
		mirror_mat.uv1_scale = Vector3(-1.0, 1.0, 1.0)
		mirror_mat.uv1_offset = Vector3(1.0, 0.0, 0.0)
		mirror_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR

	var mirror_quad_mesh: QuadMesh = QuadMesh.new()
	mirror_quad_mesh.size = Vector2(0.172, 0.044)
	var mirror_quad: MeshInstance3D = MeshInstance3D.new()
	mirror_quad.name = "InteriorRearViewMirrorQuad"
	mirror_quad.mesh = mirror_quad_mesh
	mirror_quad.material_override = mirror_mat
	mirror_quad.position = Vector3(0.0, 1.275, -0.472)
	mirror_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cockpit_root.add_child(mirror_quad)

	# --- 8. Twin Halogen SpotLight3D Headlights (Real-Time Trunk Shadow Casters) + Rear Tail Glow + Exhaust ---
	var headlight_spots: Array[SpotLight3D] = []
	for lx: float in [-0.55, 0.55]:
		var sp: SpotLight3D = SpotLight3D.new()
		sp.name = "LadaHeadlightSpot_%s" % ("L" if lx < 0.0 else "R")
		sp.position = Vector3(lx, 0.69, -2.26)
		sp.rotation_degrees = Vector3(-4.0, 0.0, 0.0)
		sp.light_color = Color("#fff0c4")
		sp.light_energy = 0.0
		sp.light_volumetric_fog_energy = 2.40
		sp.spot_range = 56.0
		sp.spot_angle = 44.0
		sp.spot_attenuation = 1.20
		sp.shadow_enabled = false
		sp.shadow_bias = 0.09
		sp.shadow_normal_bias = 1.45
		sp.shadow_blur = 1.55
		sp.shadow_opacity = 0.92
		sp.distance_fade_enabled = true
		sp.distance_fade_begin = 150.0
		sp.distance_fade_shadow = 85.0
		sp.distance_fade_length = 35.0
		sp.visible = false
		visual_root.add_child(sp)
		headlight_spots.append(sp)

	var tail_omni: OmniLight3D = OmniLight3D.new()
	tail_omni.name = "LadaRearTailGlow"
	tail_omni.position = Vector3(0.0, 0.56, 2.25)
	tail_omni.light_color = Color("#ff2a1e")
	tail_omni.light_energy = 0.0
	tail_omni.omni_range = 1.45
	tail_omni.omni_attenuation = 1.75
	tail_omni.shadow_enabled = false
	tail_omni.visible = false
	visual_root.add_child(tail_omni)

	var exhaust_pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	exhaust_pm.direction = Vector3(0.0, 0.35, 1.0)
	exhaust_pm.spread = 22.0
	exhaust_pm.initial_velocity_min = 0.9
	exhaust_pm.initial_velocity_max = 1.8
	exhaust_pm.gravity = Vector3(0.0, 0.55, 0.0)
	exhaust_pm.damping_min = 1.4
	exhaust_pm.damping_max = 2.2
	exhaust_pm.scale_min = 0.08
	exhaust_pm.scale_max = 0.28
	exhaust_pm.color = Color(0.76, 0.80, 0.85, 0.22)
	materials.append(exhaust_pm)

	var puff_mesh: SphereMesh = SphereMesh.new()
	puff_mesh.radius = 0.14
	puff_mesh.height = 0.28
	puff_mesh.radial_segments = 8
	puff_mesh.rings = 4
	var puff_mat: StandardMaterial3D = StandardMaterial3D.new()
	puff_mat.albedo_color = Color(0.80, 0.84, 0.88, 0.18)
	puff_mat.roughness = 0.95
	puff_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puff_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	puff_mesh.material = puff_mat
	materials.append(puff_mat)

	var exhaust_pts: GPUParticles3D = GPUParticles3D.new()
	exhaust_pts.name = "LadaExhaustPuff"
	exhaust_pts.position = Vector3(-0.48, 0.25, 2.22)
	exhaust_pts.amount = 14
	exhaust_pts.lifetime = 0.95
	exhaust_pts.emitting = false
	exhaust_pts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	exhaust_pts.process_material = exhaust_pm
	exhaust_pts.draw_pass_1 = puff_mesh
	visual_root.add_child(exhaust_pts)

	# --- 8B. Forsazh Boost Exhaust Flame & Tailpipe Glow + Dual Rear Tire Drift/Slip Smoke/Snow ---
	var soft_puff_tex: ImageTexture = _make_soft_puff_texture(textures)

	var flame_pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
	flame_pm.direction = Vector3(0.0, 0.04, 1.0)
	flame_pm.spread = 8.0
	flame_pm.initial_velocity_min = 2.8
	flame_pm.initial_velocity_max = 4.6
	flame_pm.gravity = Vector3(0.0, 0.35, 0.0)
	flame_pm.damping_min = 4.0
	flame_pm.damping_max = 6.5
	flame_pm.scale_min = 0.16
	flame_pm.scale_max = 0.34
	flame_pm.color = Color(1.0, 0.56, 0.16, 0.92)
	materials.append(flame_pm)

	var flame_mat: StandardMaterial3D = StandardMaterial3D.new()
	flame_mat.resource_name = "LadaBoostFlameMat"
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_mat.albedo_color = Color(1.0, 0.62, 0.22, 0.92)
	flame_mat.albedo_texture = soft_puff_tex
	flame_mat.emission_enabled = true
	flame_mat.emission = Color("#ff6a18")
	flame_mat.emission_energy_multiplier = 2.8
	flame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flame_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	flame_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	flame_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	flame_mat.billboard_keep_scale = true
	flame_mat.vertex_color_use_as_albedo = true
	materials.append(flame_mat)

	var flame_quad: QuadMesh = QuadMesh.new()
	flame_quad.size = Vector2(0.28, 0.28)
	flame_quad.material = flame_mat

	var boost_flame_pts: GPUParticles3D = GPUParticles3D.new()
	boost_flame_pts.name = "LadaBoostFlame"
	boost_flame_pts.position = Vector3(-0.48, 0.25, 2.24)
	boost_flame_pts.amount = 24
	boost_flame_pts.lifetime = 0.11
	boost_flame_pts.local_coords = true
	boost_flame_pts.emitting = false
	boost_flame_pts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	boost_flame_pts.process_material = flame_pm
	boost_flame_pts.draw_pass_1 = flame_quad
	visual_root.add_child(boost_flame_pts)

	var boost_tail_light: OmniLight3D = OmniLight3D.new()
	boost_tail_light.name = "LadaBoostTailLight"
	boost_tail_light.position = Vector3(-0.48, 0.30, 2.35)
	boost_tail_light.light_color = Color("#ff7a1e")
	boost_tail_light.light_energy = 0.0
	boost_tail_light.omni_range = 2.8
	boost_tail_light.omni_attenuation = 1.65
	boost_tail_light.shadow_enabled = false
	boost_tail_light.visible = false
	visual_root.add_child(boost_tail_light)

	var slip_fade_grad: Gradient = Gradient.new()
	slip_fade_grad.offsets = PackedFloat32Array([0.0, 0.04, 0.45, 1.0])
	slip_fade_grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.0),
		Color(1.0, 1.0, 1.0, 0.94),
		Color(1.0, 1.0, 1.0, 0.72),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	var slip_fade_tex: GradientTexture1D = GradientTexture1D.new()
	slip_fade_tex.gradient = slip_fade_grad
	textures.append(slip_fade_tex)

	var slip_scale_curve: Curve = Curve.new()
	slip_scale_curve.add_point(Vector2(0.0, 0.42))
	slip_scale_curve.add_point(Vector2(0.28, 1.25))
	slip_scale_curve.add_point(Vector2(0.68, 1.95))
	slip_scale_curve.add_point(Vector2(1.0, 2.45))
	var slip_scale_tex: CurveTexture = CurveTexture.new()
	slip_scale_tex.curve = slip_scale_curve
	textures.append(slip_scale_tex)

	var tire_slip_particles: Array[GPUParticles3D] = []
	var tire_slip_mats: Array[StandardMaterial3D] = []
	for s_idx: int in range(2):
		var sx: float = -0.68 if s_idx == 0 else 0.68
		var slip_pm: ParticleProcessMaterial = ParticleProcessMaterial.new()
		slip_pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		slip_pm.emission_box_extents = Vector3(0.08, 0.03, 0.12)
		slip_pm.direction = Vector3(0.0, 0.48, 1.0)
		slip_pm.spread = 20.0
		slip_pm.initial_velocity_min = 1.2
		slip_pm.initial_velocity_max = 2.6
		slip_pm.gravity = Vector3(0.0, 1.05, 0.0)
		slip_pm.damping_min = 1.8
		slip_pm.damping_max = 2.8
		slip_pm.angle_min = -180.0
		slip_pm.angle_max = 180.0
		slip_pm.angular_velocity_min = -45.0
		slip_pm.angular_velocity_max = 45.0
		slip_pm.scale_min = 0.90
		slip_pm.scale_max = 1.30
		slip_pm.scale_curve = slip_scale_tex
		slip_pm.color = Color.WHITE
		slip_pm.color_ramp = slip_fade_tex
		materials.append(slip_pm)

		var slip_mat: StandardMaterial3D = StandardMaterial3D.new()
		slip_mat.resource_name = "LadaTireSlipMat_%s" % ("RL" if s_idx == 0 else "RR")
		slip_mat.albedo_color = Color(0.86, 0.88, 0.92, 0.88)
		slip_mat.albedo_texture = soft_puff_tex
		slip_mat.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
		slip_mat.disable_receive_shadows = true
		slip_mat.emission_enabled = true
		slip_mat.emission = Color(0.36, 0.38, 0.42)
		slip_mat.emission_energy_multiplier = 0.42
		slip_mat.roughness = 0.96
		slip_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		slip_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		slip_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		slip_mat.billboard_keep_scale = true
		slip_mat.vertex_color_use_as_albedo = true
		materials.append(slip_mat)
		tire_slip_mats.append(slip_mat)

		var slip_quad: QuadMesh = QuadMesh.new()
		slip_quad.size = Vector2(0.62, 0.62)
		slip_quad.material = slip_mat

		var slip_pts: GPUParticles3D = GPUParticles3D.new()
		slip_pts.name = "TireSlipParticles_%s" % ("RL" if s_idx == 0 else "RR")
		slip_pts.position = Vector3(sx, 0.34, 1.30)
		slip_pts.amount = 160
		slip_pts.lifetime = 1.05
		slip_pts.local_coords = false
		slip_pts.emitting = false
		slip_pts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		slip_pts.process_material = slip_pm
		slip_pts.draw_pass_1 = slip_quad
		visual_root.add_child(slip_pts)
		tire_slip_particles.append(slip_pts)

	# --- 9. Layer-2 Interactables (Doors, Cargo Trunk, Dash Switches) ---
	var b_door_fl: StaticBody3D = _add_layer2_trigger(door_fl_pivot, "DoorEnter_FL", Vector3(-0.04, 0.18, 0.49), Vector3(0.24, 0.88, 0.98))
	interactables[b_door_fl.get_rid()] = "door_enter"

	var b_door_fr: StaticBody3D = _add_layer2_trigger(door_fr_pivot, "DoorPassToggle_FR", Vector3(0.04, 0.18, 0.49), Vector3(0.24, 0.88, 0.98))
	interactables[b_door_fr.get_rid()] = "door_pass_toggle"

	var b_trunk: StaticBody3D = _add_layer2_trigger(trunk_pivot, "TrunkLidTrigger", Vector3(0.0, 0.0, 0.47), Vector3(1.32, 0.26, 0.94))
	interactables[b_trunk.get_rid()] = "trunk_toggle"

	var trunk_cargo_triggers: Array[StaticBody3D] = []
	for ci: int in range(2):
		var slot_m: Marker3D = cargo_slot_0 if ci == 0 else cargo_slot_1
		var b_cargo: StaticBody3D = _add_layer2_trigger(visual_root, "TrunkCargoTrigger_%d" % ci, slot_m.position + Vector3(0.0, 0.16, 0.0), Vector3(0.42, 0.36, 0.44))
		b_cargo.set_meta("lada_trunk_slot_idx", ci)
		b_cargo.set_meta("lada_vehicle", owner_vehicle)
		var cs_cargo: CollisionShape3D = b_cargo.get_child(0) as CollisionShape3D
		if cs_cargo != null:
			cs_cargo.disabled = true
		trunk_cargo_triggers.append(b_cargo)

	var b_fuel_cap: StaticBody3D = _add_layer2_trigger(visual_root, "LadaFuelCapTrigger", Vector3(0.835, 0.750, 1.495), Vector3(0.24, 0.24, 0.26))
	b_fuel_cap.set_meta("lada_fuel_cap", true)
	b_fuel_cap.set_meta("lada_vehicle", owner_vehicle)
	interactables[b_fuel_cap.get_rid()] = "lada_fuel_cap"

	var b_ign: StaticBody3D = _add_layer2_trigger(owner_vehicle, "DashIgnitionTrigger", Vector3(-0.22, 0.72, -0.49), Vector3(0.08, 0.08, 0.08))
	interactables[b_ign.get_rid()] = "dash_ignition"
	var b_hl: StaticBody3D = _add_layer2_trigger(owner_vehicle, "DashHeadlightTrigger", Vector3(-0.06, 0.745, -0.49), Vector3(0.08, 0.08, 0.08))
	interactables[b_hl.get_rid()] = "dash_headlights"
	var b_hb: StaticBody3D = _add_layer2_trigger(owner_vehicle, "DashHandbrakeTrigger", Vector3(0.0, 0.50, -0.06), Vector3(0.10, 0.12, 0.28))
	interactables[b_hb.get_rid()] = "dash_handbrake"
	var b_horn: StaticBody3D = _add_layer2_trigger(owner_vehicle, "DashHornTrigger", Vector3(-0.35, 0.86, -0.32), Vector3(0.11, 0.08, 0.07))
	interactables[b_horn.get_rid()] = "dash_horn"
	var b_wip: StaticBody3D = _add_layer2_trigger(owner_vehicle, "DashWipersTrigger", Vector3(-0.48, 0.81, -0.43), Vector3(0.10, 0.07, 0.07))
	interactables[b_wip.get_rid()] = "dash_wipers"

	return {
		"visual_root": visual_root,
		"door_fl_pivot": door_fl_pivot,
		"door_fr_pivot": door_fr_pivot,
		"trunk_pivot": trunk_pivot,
		"trunk_cradle_strap_pivot": strap_pivot,
		"fuel_flap_pivot": fuel_flap_pivot,
		"fuel_cap_pivot": fuel_cap_pivot,
		"fuel_cap_trigger": b_fuel_cap,
		"cargo_slots": [cargo_slot_0, cargo_slot_1],
		"trunk_cargo_triggers": trunk_cargo_triggers,
		"wiper_pivots": wiper_pivots,
		"wiper_stalk_pivot": wiper_stalk_pivot,
		"mirror_viewport": mirror_vp,
		"mirror_camera": mirror_cam,
		"mirror_cam_mount": mirror_cam_mount,
		"mirror_mat": mirror_mat,
		"glb_meshes": glb_meshes,
		"materials": materials,
		"textures": textures,
		"wheel_pivots": wheel_pivots,
		"wheel_spins": wheel_spins,
		"steering_wheel": steering_wheel,
		"speedo_needle": speedo_res["needle"],
		"tach_needle": tach_res["needle"],
		"fuel_needle": fuel_res["needle"],
		"temp_needle": temp_res["needle"],
		"boost_needle": boost_res["needle"],
		"shifter_pivot": shifter_pivot,
		"handbrake_pivot": handbrake_pivot,
		"ignition_key_pivot": ign_pivot,
		"headlight_switch_pivot": hl_sw_pivot,
		"gear_label": gear_lbl,
		"dash_backlight_mats": dash_backlight_mats,
		"jewel_ign_mat": mat_jewel_ign,
		"jewel_brake_mat": mat_jewel_brake,
		"jewel_highbeam_mat": mat_jewel_high,
		"jewel_low_fuel_mat": mat_jewel_low_fuel,
		"jewel_boost_mat": mat_jewel_boost,
		"headlight_lens_mat": mat_headlight_lens,
		"taillight_lens_mat": mat_taillight_lens,
		"brakelight_lens_mat": mat_brakelight_lens,
		"reverselight_lens_mat": mat_reverselight_lens,
		"headlight_spots": headlight_spots,
		"taillight_omni": tail_omni,
		"exhaust_particles": exhaust_pts,
		"boost_flame_particles": boost_flame_pts,
		"boost_tail_light": boost_tail_light,
		"tire_slip_particles": tire_slip_particles,
		"tire_slip_mats": tire_slip_mats,
		"interactables": interactables,
	}


static func _instantiate_glb(
	parent: Node3D,
	inst_name: String,
	glb_path: String,
	slot_map: Dictionary,
	glb_meshes: Array[MeshInstance3D]
) -> Node3D:
	if not ResourceLoader.exists(glb_path):
		return null
	var ps: PackedScene = load(glb_path) as PackedScene
	if ps == null:
		return null
	var inst: Node3D = ps.instantiate() as Node3D
	if inst == null:
		return null
	inst.name = inst_name
	parent.add_child(inst)
	_apply_slot_materials(inst, slot_map, glb_meshes)
	return inst


static func _apply_slot_materials(node: Node, slot_map: Dictionary, glb_meshes: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		glb_meshes.append(mi)
		if mi.mesh != null:
			var sc: int = mi.mesh.get_surface_count()
			for si: int in range(sc):
				var sm: Material = mi.mesh.surface_get_material(si)
				var mname: String = sm.resource_name if sm != null else ""
				if mname.is_empty():
					for key: Variant in slot_map.keys():
						if mi.name.contains(str(key)):
							mname = str(key)
							break
				if slot_map.has(mname):
					mi.set_surface_override_material(si, slot_map[mname] as Material)
				if mname == "lada_glass" or mname.ends_with("_lens"):
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ch: Node in node.get_children():
		_apply_slot_materials(ch, slot_map, glb_meshes)


static func _add_3d_gauge(
	parent: Node3D,
	gname: String,
	pos: Vector3,
	radius: float,
	dial_tex: ImageTexture,
	bezel_mat: Material,
	needle_mat: Material,
	materials: Array[Material]
) -> Dictionary:
	var g_root: Node3D = Node3D.new()
	g_root.name = gname
	g_root.position = pos
	parent.add_child(g_root)

	var bezel: MeshInstance3D = _add_cyl(g_root, "%s_Bezel" % gname, radius * 1.08, 0.012, Vector3(0.0, 0.0, 0.002), bezel_mat, Vector3(90.0, 0.0, 0.0), 20)
	bezel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var dial_mat: StandardMaterial3D = StandardMaterial3D.new()
	dial_mat.resource_name = "%s_DialMat" % gname
	dial_mat.albedo_color = Color.WHITE
	dial_mat.albedo_texture = dial_tex
	dial_mat.emission_enabled = true
	dial_mat.emission = Color("#b8f5c2")
	dial_mat.emission_texture = dial_tex
	dial_mat.emission_energy_multiplier = 0.0
	dial_mat.roughness = 0.45
	dial_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	dial_mat.alpha_scissor_threshold = 0.45
	dial_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	materials.append(dial_mat)

	var qm: QuadMesh = QuadMesh.new()
	qm.size = Vector2(radius * 1.92, radius * 1.92)
	var dial_mi: MeshInstance3D = MeshInstance3D.new()
	dial_mi.name = "%s_DialFace" % gname
	dial_mi.mesh = qm
	dial_mi.material_override = dial_mat
	dial_mi.position = Vector3(0.0, 0.0, 0.009)
	dial_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g_root.add_child(dial_mi)

	var needle_pivot: Node3D = Node3D.new()
	needle_pivot.name = "%s_NeedlePivot" % gname
	needle_pivot.position = Vector3(0.0, 0.0, 0.014)
	g_root.add_child(needle_pivot)

	var nlen: float = radius * 0.78
	var needle_mi: MeshInstance3D = _add_box(needle_pivot, "%s_Needle" % gname, Vector3(radius * 0.075, nlen, 0.003), Vector3(0.0, nlen * 0.35, 0.0), needle_mat)
	needle_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add_cyl(needle_pivot, "%s_Cap" % gname, radius * 0.12, 0.006, Vector3.ZERO, bezel_mat, Vector3(90.0, 0.0, 0.0), 10)

	return {"needle": needle_pivot, "dial_mat": dial_mat}


static func _build_dial_texture(
	_min_v: int,
	_max_v: int,
	major_ticks: int,
	with_redline: bool,
	textures: Array[Texture2D],
	low_redline: bool = false
) -> ImageTexture:
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))

	var c: Vector2 = Vector2(63.5, 63.5)
	var col_face: Color = Color("#131f18")
	var col_ring: Color = Color("#d8d0b5")
	var col_tick: Color = Color("#e6dec3")
	var col_red: Color = Color("#ff3224")
	var col_green: Color = Color("#33ff66")

	for y: int in range(sz):
		for x: int in range(sz):
			var d: float = Vector2(float(x), float(y)).distance_to(c)
			if d <= 60.0:
				var pcol: Color = col_face
				if d >= 56.5:
					pcol = col_ring
				elif d >= 53.0 and (with_redline or low_redline):
					var ang: float = atan2(float(y) - c.y, float(x) - c.x)
					if with_redline and ang > -0.35 and ang < 0.72:
						pcol = col_red
					elif low_redline and ang > 2.35 and ang < 3.05:
						pcol = col_red
				elif d <= 5.5:
					pcol = Color("#282c2a")
				img.set_pixel(x, y, pcol)

	var start_deg: float = 135.0
	var sweep_deg: float = 270.0
	var sub_steps: int = major_ticks * 2
	for ti: int in range(sub_steps + 1):
		var frac: float = float(ti) / float(sub_steps)
		var ang_rad: float = deg_to_rad(start_deg + sweep_deg * frac)
		var is_major: bool = (ti % 2) == 0
		var r_in: float = 41.0 if is_major else 46.0
		var r_out: float = 54.0
		var is_red_tick: bool = (with_redline and frac >= 0.78) or (low_redline and frac <= 0.24)
		var tcol: Color = col_red if is_red_tick else (col_green if is_major else col_tick)
		var steps_r: int = 16
		for ri: int in range(steps_r):
			var rr: float = lerpf(r_in, r_out, float(ri) / float(steps_r - 1))
			var px: int = clampi(int(round(c.x + cos(ang_rad) * rr)), 0, sz - 1)
			var py: int = clampi(int(round(c.y + sin(ang_rad) * rr)), 0, sz - 1)
			img.set_pixel(px, py, tcol)
			if is_major and px + 1 < sz:
				img.set_pixel(px + 1, py, tcol)

	var tex: ImageTexture = ImageTexture.create_from_image(img)
	textures.append(tex)
	return tex


static func _add_license_plate(
	parent: Node3D,
	pname: String,
	pos: Vector3,
	rot_deg: Vector3,
	txt: String,
	plate_mat: Material,
	font: Font
) -> void:
	var root: Node3D = Node3D.new()
	root.name = pname
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	_add_box(root, "%s_Frame" % pname, Vector3(0.46, 0.115, 0.016), Vector3.ZERO, plate_mat)
	var lbl: Label3D = Label3D.new()
	lbl.name = "%s_Label" % pname
	lbl.text = txt
	if font != null:
		lbl.font = font
	lbl.font_size = 30
	lbl.pixel_size = 0.0024
	lbl.modulate = Color("#d8d3be")
	lbl.shaded = true
	lbl.position = Vector3(0.0, 0.0, 0.011)
	root.add_child(lbl)


static func _add_plaque_small(
	parent: Node3D,
	pname: String,
	pos: Vector3,
	rot_deg: Vector3,
	w: float,
	h: float,
	txt: String,
	plate_mat: Material,
	font: Font
) -> void:
	var root: Node3D = Node3D.new()
	root.name = pname
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)

	_add_box(root, "%s_Pad" % pname, Vector3(w, h, 0.008), Vector3.ZERO, plate_mat)
	var lbl: Label3D = Label3D.new()
	lbl.name = "%s_Text" % pname
	lbl.text = txt
	if font != null:
		lbl.font = font
	lbl.font_size = 20
	lbl.pixel_size = 0.0014
	lbl.modulate = Color("#e0ba68")
	lbl.shaded = true
	lbl.position = Vector3(0.0, 0.0, 0.006)
	root.add_child(lbl)


static func _add_layer2_trigger(
	parent: Node3D,
	tname: String,
	pos: Vector3,
	size: Vector3
) -> StaticBody3D:
	var sb: StaticBody3D = StaticBody3D.new()
	sb.name = tname
	sb.collision_layer = 2
	sb.collision_mask = 0
	sb.position = pos
	parent.add_child(sb)

	var cs: CollisionShape3D = CollisionShape3D.new()
	cs.name = "%s_Box" % tname
	var bs: BoxShape3D = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	sb.add_child(cs)
	return sb


static func _add_box(
	parent: Node3D,
	mname: String,
	size: Vector3,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var bm: BoxMesh = BoxMesh.new()
	bm.size = size
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = mname
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func _add_cyl(
	parent: Node3D,
	mname: String,
	radius: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot_deg: Vector3 = Vector3.ZERO,
	segs: int = 16
) -> MeshInstance3D:
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = segs
	cm.rings = 1
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = mname
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func _make_soft_puff_texture(textures: Array[Texture2D]) -> ImageTexture:
	var sz: int = 96
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half: float = float(sz - 1) * 0.5
	var inv_r: float = 1.0 / (half - 2.0)

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 8421061
	var g1_n: int = 6
	var g2_n: int = 12
	var g1: PackedFloat32Array = PackedFloat32Array()
	g1.resize(g1_n * g1_n)
	for i: int in range(g1.size()):
		g1[i] = rng.randf()
	var g2: PackedFloat32Array = PackedFloat32Array()
	g2.resize(g2_n * g2_n)
	for i: int in range(g2.size()):
		g2[i] = rng.randf()

	var sample_grid: Callable = func(grid: PackedFloat32Array, gn: int, u: float, v: float) -> float:
		var gx: float = u * float(gn)
		var gy: float = v * float(gn)
		var x0: int = posmod(int(floor(gx)), gn)
		var y0: int = posmod(int(floor(gy)), gn)
		var x1: int = (x0 + 1) % gn
		var y1: int = (y0 + 1) % gn
		var fx: float = gx - floor(gx)
		var fy: float = gy - floor(gy)
		var sx: float = fx * fx * (3.0 - 2.0 * fx)
		var sy: float = fy * fy * (3.0 - 2.0 * fy)
		var n00: float = grid[y0 * gn + x0]
		var n10: float = grid[y0 * gn + x1]
		var n01: float = grid[y1 * gn + x0]
		var n11: float = grid[y1 * gn + x1]
		return lerpf(lerpf(n00, n10, sx), lerpf(n01, n11, sx), sy)

	for py: int in range(sz):
		for px: int in range(sz):
			var nx: float = (float(px) - half) * inv_r
			var ny: float = (float(py) - half) * inv_r
			var d_edge: float = sqrt(nx * nx + ny * ny)
			if d_edge >= 1.0:
				img.set_pixel(px, py, Color(1.0, 1.0, 1.0, 0.0))
				continue
			var u: float = float(px) / float(sz)
			var v: float = float(py) / float(sz)
			var n1: float = float(sample_grid.call(g1, g1_n, u, v))
			var n2: float = float(sample_grid.call(g2, g2_n, u, v))
			var fbm: float = n1 * 0.65 + n2 * 0.35
			var warp_d: float = clampf(d_edge + (fbm - 0.5) * 0.24, 0.0, 1.0)
			var core: float = exp(-warp_d * warp_d * 3.4)
			var edge_fade: float = 1.0 - smoothstep(0.55, 1.0, d_edge)
			var alpha: float = clampf(core * edge_fade * (0.76 + 0.36 * fbm), 0.0, 1.0)
			img.set_pixel(px, py, Color(1.0, 1.0, 1.0, alpha))
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	textures.append(tex)
	return tex


static func _make_enamel_micro_normal(textures: Array[Texture2D]) -> ImageTexture:
	var sz: int = 128
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGB8)
	var seed_val: int = 842106
	for py: int in range(sz):
		for px: int in range(sz):
			seed_val = int((seed_val * 1664525 + 1013904223) & 0x7FFFFFFF)
			var rx: float = float((seed_val >> 8) & 255) / 255.0 - 0.5
			seed_val = int((seed_val * 1664525 + 1013904223) & 0x7FFFFFFF)
			var ry: float = float((seed_val >> 8) & 255) / 255.0 - 0.5
			var nx: float = clampf(0.5 + rx * 0.08, 0.0, 1.0)
			var ny: float = clampf(0.5 + ry * 0.08, 0.0, 1.0)
			img.set_pixel(px, py, Color(nx, ny, 0.99))
	img.generate_mipmaps()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	textures.append(tex)
	return tex


static func _make_enamel_mat(
	mname: String,
	tint: Color,
	metal: float,
	rough: float,
	cc: float,
	cc_rough: float,
	nor_tex: Texture2D
) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = mname
	m.albedo_color = tint
	m.metallic = metal
	m.roughness = rough
	m.clearcoat_enabled = true
	m.clearcoat = cc
	m.clearcoat_roughness = cc_rough
	if nor_tex != null:
		m.normal_enabled = true
		m.normal_scale = 0.07
		m.normal_texture = nor_tex
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(2.2, 2.2, 2.2)
	return m


static func _make_pbr_mat(
	mname: String,
	tint: Color,
	metal: float,
	rough: float,
	tri_scale: Vector3,
	p_diff: String,
	p_nor: String,
	p_arm: String,
	nor_scale: float
) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = mname
	m.albedo_color = tint
	m.metallic = metal
	m.roughness = rough
	m.uv1_triplanar = true
	m.uv1_scale = tri_scale
	if not p_diff.is_empty() and ResourceLoader.exists(p_diff):
		m.albedo_texture = load(p_diff) as Texture2D
	if not p_nor.is_empty() and ResourceLoader.exists(p_nor):
		m.normal_enabled = true
		m.normal_scale = nor_scale
		m.normal_texture = load(p_nor) as Texture2D
	if not p_arm.is_empty() and ResourceLoader.exists(p_arm):
		m.ao_enabled = true
		m.ao_texture = load(p_arm) as Texture2D
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.roughness_texture = load(p_arm) as Texture2D
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	return m


static func _load_mat(path: String, fallback: Color) -> Material:
	if ResourceLoader.exists(path):
		var m: Material = load(path) as Material
		if m != null:
			return m
	return _make_std(path.get_file(), fallback, 0.25, 0.65)


static func _make_std(mname: String, col: Color, metal: float, rough: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = mname
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
	return m


static func _make_emissive_std(mname: String, alb: Color, em: Color, energy: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.resource_name = mname
	m.albedo_color = alb
	m.emission_enabled = true
	m.emission = em
	m.emission_energy_multiplier = energy
	return m
