"""
Blender 5.3 headless CAD forge for Sector 84 Exterior Compound — Milestone 2 Hero Assemblies.
Produces >=90-part beveled, UV/tangent-verified, single-sided GLB assemblies:
  - kpp1_gatehouse_shell.glb       (Walkable North Guard Booth, open doorway, canopy, Soviet truss)
  - kpp1_boom_pedestal.glb         (Motorized boom gearbox pedestal & hazard plinth)
  - kpp1_boom_arm.glb              (Hinged 9.1m striped boom arm + counterweight + folding skirt)
  - kpp1_booth_console.glb         (Guard desk with hollow 0.44x0.30m CRT hood, phone, banker lamp)
  - peaceful_atom_stele.glb        (9.5m brutalist twin-pylon stele + giant brass 3-ring atom)
  - soviet_dosimetry_billboard.glb (6.4m steel truss frame + hollow 4.6x2.2m LED display bay)
  - soviet_zil131_shift_truck.glb  (140+ part 1984 Soviet ZIL-131 6x6 shift troop truck)
  - exterior_floodlight_mast.glb   (13.5m tapered steel lattice floodlight mast)
  - exterior_steam_pipe_bridge.glb (18m clear-span insulated steam pipe bridge)

NOTE: CADBuilder.add_box(name, size, loc, ...) takes size in GODOT coordinates:
      size = (size_x, size_y_HEIGHT, size_z_DEPTH).

Run:
  C:/Program Files/Blender Foundation/Blender 5.3/blender.exe --background --python-exit-code 1 --python assets/models/exterior/forge_exterior_courtyard_cad.py
"""

import math
import os
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from forge_exterior_perimeter_cad import CADBuilder, g2b, rot_g2b


OUT_DIR = SCRIPT_DIR


def courtyard_mats(b: CADBuilder) -> dict:
    return {
        "concrete_wall": b.make_mat("concrete_wall", (0.44, 0.46, 0.45, 1.0), metallic=0.04, roughness=0.86),
        "concrete_dark": b.make_mat("concrete_dark", (0.24, 0.26, 0.27, 1.0), metallic=0.05, roughness=0.90),
        "forged_steel": b.make_mat("forged_steel", (0.18, 0.21, 0.22, 1.0), metallic=0.78, roughness=0.40),
        "rusted_iron": b.make_mat("rusted_iron", (0.28, 0.16, 0.12, 1.0), metallic=0.60, roughness=0.66),
        "foil_duct": b.make_mat("foil_duct", (0.56, 0.60, 0.63, 1.0), metallic=0.82, roughness=0.34),
        "enamel_olive": b.make_mat("enamel_olive", (0.15, 0.22, 0.18, 1.0), metallic=0.22, roughness=0.48),
        "truck_olive": b.make_mat("truck_olive", (0.20, 0.26, 0.18, 1.0), metallic=0.18, roughness=0.52),
        "canvas_olive": b.make_mat("canvas_olive", (0.31, 0.34, 0.26, 1.0), metallic=0.02, roughness=0.90),
        "rubber_tire": b.make_mat("rubber_tire", (0.07, 0.07, 0.08, 1.0), metallic=0.02, roughness=0.86),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.85, 0.56, 0.08, 1.0), metallic=0.12, roughness=0.45),
        "alarm_red": b.make_mat("alarm_red", (0.68, 0.12, 0.10, 1.0), metallic=0.16, roughness=0.42),
        "boom_white": b.make_mat("boom_white", (0.85, 0.82, 0.72, 1.0), metallic=0.08, roughness=0.44),
        "brass": b.make_mat("brass", (0.64, 0.47, 0.18, 1.0), metallic=0.88, roughness=0.30),
        "bakelite": b.make_mat("bakelite", (0.07, 0.07, 0.08, 1.0), metallic=0.12, roughness=0.36),
        "plaque_pad": b.make_mat("plaque_pad", (0.10, 0.12, 0.11, 1.0), metallic=0.35, roughness=0.52),
        "glass_window": b.make_mat("glass_window", (0.14, 0.22, 0.24, 0.28), metallic=0.15, roughness=0.08, alpha=0.28),
        "lamp_lens": b.make_mat(
            "lamp_lens", (0.98, 0.72, 0.30, 1.0), metallic=0.05, roughness=0.18,
            emission=(1.0, 0.64, 0.22, 1.0), emission_strength=3.2
        ),
        "beacon_red": b.make_mat(
            "beacon_red", (0.90, 0.12, 0.10, 1.0), metallic=0.10, roughness=0.20,
            emission=(1.0, 0.14, 0.12, 1.0), emission_strength=3.0
        ),
    }


def build_kpp1_gatehouse_shell(out_path: str) -> None:
    """
    Walkable North Guard Booth (X=-3.4..+3.4, Z=-7.9..-4.9), open +Z doorway at X=+1.65..+2.95,
    over-road steel & concrete canopy (Z=-8.2..+8.2, clearance Y=4.70m), South turnstile pier,
    boom catch fork post, and rooftop Soviet propaganda lattice truss.
    """
    b = CADBuilder("KPP1GatehouseShell")
    m = courtyard_mats(b)

    # 1. Raised North & South Curb Islands + Walkable Booth Slab (Floor top Y=0.14m)
    b.add_box("NorthIslandCurb", (7.40, 0.14, 6.40), g2b(0.0, 0.07, -6.50), m["concrete_dark"], bevel=0.015)
    b.add_box("BoothFloorSlab", (6.80, 0.16, 3.00), g2b(0.0, 0.08, -6.40), m["concrete_wall"], bevel=0.012)
    b.add_box("DoorEntryRamp", (1.40, 0.14, 0.80), g2b(2.30, 0.07, -4.60), m["concrete_dark"], rot=rot_g2b(8.0, 0.0, 0.0), bevel=0.01)
    b.add_box("SouthIslandCurb", (6.20, 0.20, 3.10), g2b(0.0, 0.10, 6.55), m["concrete_dark"], bevel=0.015)

    # Hazard yellow curb edge bumper rails
    b.add_box("NorthCurbBumper", (7.44, 0.16, 0.16), g2b(0.0, 0.10, -3.35), m["hazard_yellow"], bevel=0.01)
    b.add_box("SouthCurbBumper", (6.24, 0.16, 0.16), g2b(0.0, 0.12, 4.98), m["hazard_yellow"], bevel=0.01)

    # 2. North Guard Booth Lower Masonry/Concrete Parapets (with doorway gap X=+1.65..+2.95 on +Z wall)
    b.add_box("BoothParapet_W", (0.28, 1.06, 2.72), g2b(-3.25, 0.67, -6.40), m["concrete_wall"], bevel=0.008)
    b.add_box("BoothWall_N_Lower", (6.76, 1.12, 0.28), g2b(0.0, 0.70, -7.78), m["concrete_wall"], bevel=0.008)
    b.add_box("BoothWall_N_Upper", (6.76, 0.54, 0.28), g2b(0.0, 2.95, -7.78), m["concrete_wall"], bevel=0.008)
    b.add_box("BoothParapet_E", (0.28, 1.06, 2.72), g2b(3.25, 0.67, -6.40), m["concrete_wall"], bevel=0.008)
    b.add_box("BoothParapet_S_Left", (4.92, 1.06, 0.28), g2b(-0.88, 0.67, -4.95), m["concrete_wall"], bevel=0.008)
    b.add_box("BoothWall_S_DoorJambR", (0.38, 2.28, 0.28), g2b(3.15, 1.28, -4.95), m["concrete_wall"], bevel=0.008)
    b.add_box("BoothLintel_S", (1.60, 0.78, 0.30), g2b(2.30, 2.82, -4.95), m["concrete_dark"], bevel=0.008)

    # Steel corner columns & window mullions around the booth
    for cx, cz in [(-3.25, -7.78), (-3.25, -4.95), (3.25, -7.78), (3.25, -4.95), (1.60, -4.95), (-0.85, -4.95), (-0.85, -7.78), (1.60, -7.78)]:
        b.add_box(f"BoothCol_{int(cx*10)}_{int(cz*10)}", (0.20, 3.12, 0.20), g2b(cx, 1.70, cz), m["forged_steel"], bevel=0.006)

    # Window sills & steel sash headers
    b.add_box("Sill_S_Left", (4.85, 0.08, 0.34), g2b(-0.88, 1.22, -4.95), m["forged_steel"], bevel=0.004)
    b.add_box("Header_S_Left", (4.85, 0.36, 0.30), g2b(-0.88, 3.04, -4.95), m["forged_steel"], bevel=0.006)
    b.add_box("Sill_W", (0.34, 0.08, 2.66), g2b(-3.25, 1.22, -6.40), m["forged_steel"], bevel=0.004)
    b.add_box("Header_W", (0.30, 0.36, 2.66), g2b(-3.25, 3.04, -6.40), m["forged_steel"], bevel=0.006)
    b.add_box("Sill_E", (0.34, 0.08, 2.66), g2b(3.25, 1.22, -6.40), m["forged_steel"], bevel=0.004)
    b.add_box("Header_E", (0.30, 0.36, 2.66), g2b(3.25, 3.04, -6.40), m["forged_steel"], bevel=0.006)

    # Thin vertical sash mullions & transparent window panes
    for mx in [-2.05, 0.40]:
        b.add_box(f"Mullion_S_{int(mx*10)}", (0.06, 1.66, 0.08), g2b(mx, 2.05, -4.95), m["forged_steel"], bevel=0.003)
    b.add_box("TransomBar_S", (4.76, 0.06, 0.08), g2b(-0.88, 2.52, -4.95), m["forged_steel"], bevel=0.003)
    b.add_box("Glass_S_Left", (4.70, 1.60, 0.02), g2b(-0.88, 2.05, -4.95), m["glass_window"], bevel=0.0)
    b.add_box("Glass_W", (0.02, 1.60, 2.52), g2b(-3.25, 2.05, -6.40), m["glass_window"], bevel=0.0)
    b.add_box("Glass_E", (0.02, 1.60, 2.52), g2b(3.25, 2.05, -6.40), m["glass_window"], bevel=0.0)
    b.add_box("Glass_N", (6.20, 1.40, 0.02), g2b(0.0, 1.98, -7.78), m["glass_window"], bevel=0.0)

    # Doorframe steel trim + outward-propped heavy door leaf swung open outside at X=+2.96
    b.add_box("DoorFrameTop", (1.36, 0.08, 0.32), g2b(2.30, 2.40, -4.95), m["forged_steel"], bevel=0.004)
    b.add_box("OpenBoothDoorLeaf", (0.06, 2.20, 1.02), g2b(2.96, 1.26, -4.42), m["enamel_olive"], rot=rot_g2b(0.0, -10.0, 0.0), bevel=0.004)
    b.add_box("OpenBoothDoorWindow", (0.07, 0.72, 0.52), g2b(2.96, 1.78, -4.42), m["glass_window"], rot=rot_g2b(0.0, -10.0, 0.0), bevel=0.0)

    # Guard booth roof slab & exterior concrete pier columns extending from Booth up to Canopy
    b.add_box("BoothRoofSlab", (7.10, 0.24, 3.30), g2b(0.0, 3.32, -6.40), m["concrete_dark"], bevel=0.012)
    for px in [-2.85, 2.85]:
        b.add_box(f"CanopyPier_N_{int(px*10)}", (0.58, 1.75, 0.58), g2b(px, 4.18, -5.60), m["concrete_dark"], bevel=0.012)

    # 3. South Pedestrian Turnstile Pier & Canopy Support Structure + Boom Catch Fork
    b.add_box("SouthGuardPierWall", (4.20, 4.85, 0.75), g2b(0.0, 2.50, 6.75), m["concrete_wall"], bevel=0.015)
    b.add_box("SouthTurnstileStileL", (0.14, 2.25, 0.14), g2b(0.0, 1.25, 5.15), m["forged_steel"], bevel=0.005)
    b.add_box("SouthTurnstileStileR", (0.14, 2.25, 0.14), g2b(0.0, 1.25, 6.32), m["forged_steel"], bevel=0.005)
    b.add_box("SouthTurnstileDrum", (0.28, 1.25, 0.28), g2b(0.35, 0.75, 5.72), m["rusted_iron"], bevel=0.005)
    for arm_z in [-0.28, 0.0, 0.28]:
        b.add_box(f"TurnstileBar_{int(arm_z*100)}", (0.58, 0.05, 0.05), g2b(0.15, 0.92 + arm_z * 0.4, 5.72 + arm_z), m["brass"], bevel=0.002)

    # Boom Rest Catch Fork Post on South Curb edge (Z = +4.65)
    b.add_box("CatchPostBase", (0.42, 0.08, 0.42), g2b(0.0, 0.22, 4.65), m["forged_steel"], bevel=0.005)
    b.add_cyl("CatchPostColumn", 0.075, 1.05, g2b(0.0, 0.72, 4.65), m["hazard_yellow"], verts=16)
    b.add_box("CatchForkCradle", (0.24, 0.16, 0.26), g2b(0.0, 1.18, 4.65), m["alarm_red"], bevel=0.004)

    # 4. Monumental Over-Road Checkpoint Canopy (Y=4.85..5.60, spanning Z=-8.20..+8.20)
    b.add_box("CanopyMainRoofDeck", (7.10, 0.44, 16.40), g2b(0.0, 5.38, 0.0), m["concrete_dark"], bevel=0.02)
    b.add_box("CanopyFasciaTrim_W", (0.14, 0.58, 16.52), g2b(-3.55, 5.34, 0.0), m["forged_steel"], bevel=0.008)
    b.add_box("CanopyFasciaTrim_E", (0.14, 0.58, 16.52), g2b(3.55, 5.34, 0.0), m["forged_steel"], bevel=0.008)
    b.add_box("CanopyHazardStripe_W", (0.06, 0.14, 16.20), g2b(-3.63, 5.20, 0.0), m["hazard_yellow"], bevel=0.004)
    b.add_box("CanopyHazardStripe_E", (0.06, 0.14, 16.20), g2b(3.63, 5.20, 0.0), m["hazard_yellow"], bevel=0.004)

    # Transverse heavy steel canopy I-beam ribs underneath soffit (Y=4.95)
    for iz in range(7):
        rz = -7.2 + iz * 2.4
        b.add_box(f"CanopySoffitBeam_{iz}", (6.70, 0.34, 0.24), g2b(0.0, 5.02, rz), m["forged_steel"], bevel=0.008)

    # Longitudinal overhead steel girders spanning road under soffit
    b.add_box("CanopyLongBeam_N", (0.28, 0.30, 16.00), g2b(-2.80, 4.96, 0.0), m["forged_steel"], bevel=0.008)
    b.add_box("CanopyLongBeam_S", (0.28, 0.30, 16.00), g2b(2.80, 4.96, 0.0), m["forged_steel"], bevel=0.008)

    # Overhead Traffic Signal Heads hanging from West & East Fascia (Z=0.0)
    for sx, tag in [(-3.65, "W"), (3.65, "E")]:
        b.add_box(f"TrafficSigBox_{tag}", (0.34, 0.92, 0.44), g2b(sx, 4.46, 0.0), m["bakelite"], bevel=0.008)
        b.add_box(f"TrafficSigHoodTop_{tag}", (0.32, 0.08, 0.38), g2b(sx + (0.22 if sx > 0 else -0.22), 4.74, 0.0), m["forged_steel"], bevel=0.003)
        b.add_box(f"TrafficSigHoodMid_{tag}", (0.32, 0.08, 0.38), g2b(sx + (0.22 if sx > 0 else -0.22), 4.30, 0.0), m["forged_steel"], bevel=0.003)

    # 5. Rooftop Soviet Steel Propaganda Lattice Truss & Star Emblem (Y=5.60..7.95)
    b.add_box("RoofTrussLowerChord", (0.28, 0.20, 12.60), g2b(0.0, 5.78, 0.0), m["forged_steel"], bevel=0.006)
    b.add_box("RoofTrussUpperChord", (0.28, 0.20, 12.60), g2b(0.0, 7.28, 0.0), m["forged_steel"], bevel=0.006)
    for ti in range(9):
        tz = -6.0 + ti * 1.5
        b.add_box(f"RoofTrussPost_{ti}", (0.14, 1.50, 0.14), g2b(0.0, 6.53, tz), m["forged_steel"], bevel=0.004)
        if ti < 8:
            b.add_box(f"RoofTrussDiag_{ti}", (0.09, 2.02, 0.09), g2b(0.0, 6.53, tz + 0.75), m["forged_steel"], rot=rot_g2b(44.0 if ti % 2 == 0 else -44.0, 0.0, 0.0), bevel=0.002)

    # Sign backing boards on both faces of rooftop truss (clean non-gloss plaque pads for Label3D)
    b.add_box("RoofSignBoard_E", (0.10, 1.18, 9.60), g2b(0.20, 6.53, 0.0), m["plaque_pad"], bevel=0.006)
    b.add_box("RoofSignBoard_W", (0.10, 1.18, 9.60), g2b(-0.20, 6.53, 0.0), m["plaque_pad"], bevel=0.006)
    b.add_box("RoofSignFrameTop", (0.56, 0.12, 9.72), g2b(0.0, 7.16, 0.0), m["alarm_red"], bevel=0.004)
    b.add_box("RoofSignFrameBot", (0.56, 0.12, 9.72), g2b(0.0, 5.90, 0.0), m["alarm_red"], bevel=0.004)

    # Crowning Soviet Red Star Pylon at Canopy Centerline (Y=7.30..8.65)
    b.add_cyl("StarPylonCol", 0.18, 0.90, g2b(0.0, 7.75, 0.0), m["forged_steel"], verts=16)
    b.add_cyl("StarRingDisc", 0.62, 0.16, g2b(0.0, 8.20, 0.0), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), verts=24)
    b.add_box("StarCoreDiamondA", (0.20, 0.68, 0.68), g2b(0.0, 8.20, 0.0), m["alarm_red"], rot=rot_g2b(45.0, 0.0, 0.0), bevel=0.01)
    b.add_box("StarCoreDiamondB", (0.22, 0.48, 0.48), g2b(0.0, 8.20, 0.0), m["beacon_red"], bevel=0.01)

    # Heavy external conduits, junction boxes, and bolt studs
    b.add_box("BoothJunctionBox", (0.22, 0.72, 0.54), g2b(3.40, 1.65, -5.85), m["enamel_olive"], bevel=0.006)
    b.add_cyl("BoothConduitVert", 0.04, 3.20, g2b(3.40, 2.85, -5.85), m["forged_steel"], verts=10)
    for bi in range(12):
        b.add_hex_bolt(f"CanopyAnchorBolt_{bi}", 0.032, 0.04, g2b(3.48, 5.34, -7.2 + bi * 1.3), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    b.finalize_and_export(out_path, "KPP1Shell", cube_size=1.0)


def build_kpp1_boom_pedestal(out_path: str) -> None:
    """
    Motorized Soviet boom barrier gearbox pedestal mounted at North curb (local origin at base center).
    Shaft hinge axis passes through (0, 1.05, 0).
    """
    b = CADBuilder("KPP1BoomPedestal")
    m = courtyard_mats(b)

    # Heavy concrete & hazard steel plinth
    b.add_box("PlinthConcrete", (0.92, 0.18, 0.92), g2b(0.0, 0.09, 0.0), m["concrete_dark"], bevel=0.012)
    b.add_box("PlinthSteelPlate", (0.76, 0.06, 0.76), g2b(0.0, 0.21, 0.0), m["hazard_yellow"], bevel=0.008)
    for bx in [-0.30, 0.30]:
        for bz in [-0.30, 0.30]:
            b.add_hex_bolt(f"BaseBolt_{int(bx*100)}_{int(bz*100)}", 0.036, 0.05, g2b(bx, 0.26, bz), m["forged_steel"], rot=(0.0, 0.0, 0.0))

    # Main cast-green motorized gearbox cabinet
    b.add_box("CabinetSkirt", (0.64, 0.22, 0.62), g2b(0.0, 0.35, 0.0), m["forged_steel"], bevel=0.01)
    b.add_box("CabinetBody", (0.58, 0.88, 0.56), g2b(0.0, 0.88, 0.0), m["enamel_olive"], bevel=0.014)
    b.add_box("CabinetCrown", (0.64, 0.14, 0.62), g2b(0.0, 1.38, 0.0), m["hazard_yellow"], bevel=0.01)

    # Hinged inspection doors front & back with louvers + latches
    for side_z, tag in [(-0.29, "N"), (0.29, "S")]:
        b.add_box(f"AccessDoor_{tag}", (0.44, 0.66, 0.04), g2b(0.0, 0.84, side_z), m["enamel_olive"], bevel=0.005)
        b.add_box(f"DoorLatch_{tag}", (0.06, 0.14, 0.06), g2b(0.16, 0.84, side_z + (0.02 if side_z > 0 else -0.02)), m["brass"], bevel=0.003)
        for li in range(6):
            b.add_box(f"Louver_{tag}_{li}", (0.30, 0.035, 0.05), g2b(0.0, 0.56 + li * 0.075, side_z + (0.015 if side_z > 0 else -0.015)), m["forged_steel"], bevel=0.002)

    # Cast-iron trunnion bearing yoke supporting boom axle at Y=1.05
    b.add_box("TrunnionHousing", (0.24, 0.24, 0.72), g2b(0.0, 1.05, 0.0), m["rusted_iron"], bevel=0.008)
    b.add_cyl("TrunnionAxle", 0.065, 0.82, g2b(0.0, 1.05, 0.0), m["forged_steel"], rot=rot_g2b(90.0, 0.0, 0.0), verts=20)
    for ay in [-0.36, 0.36]:
        b.add_cyl(f"BearingFlange_{int(ay*100)}", 0.14, 0.06, g2b(0.0, 1.05, ay), m["forged_steel"], rot=rot_g2b(90.0, 0.0, 0.0), verts=18)
        for bi in range(6):
            ang = bi * math.tau / 6.0
            b.add_hex_bolt(f"BearBolt_{int(ay*100)}_{bi}", 0.018, 0.03, g2b(math.cos(ang)*0.10, 1.05 + math.sin(ang)*0.10, ay + (0.03 if ay > 0 else -0.03)), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))

    # Top flashing beacon dome + limit switch box + armored power cable conduit
    b.add_cyl("TopBeaconBase", 0.11, 0.06, g2b(0.0, 1.48, 0.0), m["forged_steel"], verts=16)
    b.add_cyl("TopBeaconDome", 0.085, 0.14, g2b(0.0, 1.56, 0.0), m["beacon_red"], verts=16)
    b.add_box("LimitSwitchPod", (0.14, 0.14, 0.18), g2b(-0.34, 1.05, 0.0), m["alarm_red"], bevel=0.005)
    b.add_cyl("PowerConduit", 0.035, 0.78, g2b(-0.32, 0.52, 0.18), m["rusted_iron"], verts=12)

    # Extra flange rivets & inspection studs
    for ri in range(16):
        b.add_hex_bolt(f"TrimBolt_{ri}", 0.015, 0.025, g2b(-0.26 + (ri % 4) * 0.17, 0.32 + (ri // 4) * 0.34, -0.30), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
    for ri in range(16):
        b.add_hex_bolt(f"TrimBoltB_{ri}", 0.015, 0.025, g2b(-0.26 + (ri % 4) * 0.17, 0.32 + (ri // 4) * 0.34, 0.30), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
    for ri in range(14):
        b.add_hex_bolt(f"SideStud_{ri}", 0.015, 0.025, g2b(0.30 if ri < 7 else -0.30, 0.42 + (ri % 7) * 0.13, 0.0), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0))

    b.finalize_and_export(out_path, "KPP1Pedestal", cube_size=1.0)


def build_kpp1_boom_arm(out_path: str) -> None:
    """
    Hinged 9.15m striped red-and-white barrier arm pivoting around (0,0,0) and extending along +X.
    Includes heavy counterweight tail (-1.45m), trunnion clamp plates, under-boom folding skirt links,
    upper tie rod truss, and crimson warning marker pods.
    """
    b = CADBuilder("KPP1BoomArm")
    m = courtyard_mats(b)

    # Pivot hub & twin steel clamp cheeks
    b.add_cyl("HubSleeve", 0.11, 0.46, g2b(0.0, 0.0, 0.0), m["forged_steel"], rot=rot_g2b(90.0, 0.0, 0.0), verts=20)
    for cz in [-0.14, 0.14]:
        b.add_box(f"ClampPlate_{int(cz*100)}", (1.45, 0.24, 0.05), g2b(0.15, 0.0, cz), m["hazard_yellow"], bevel=0.005)
        for bi in range(6):
            b.add_hex_bolt(f"ClampBolt_{int(cz*100)}_{bi}", 0.022, 0.04, g2b(-0.45 + bi * 0.24, 0.0, cz + (0.03 if cz > 0 else -0.03)), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))

    # Heavy counterweight tail beam (-X) + cast-iron counterweight discs
    b.add_box("CounterweightTail", (1.45, 0.14, 0.16), g2b(-0.72, 0.0, 0.0), m["rusted_iron"], bevel=0.008)
    for wi in range(4):
        b.add_cyl(f"WeightDisc_{wi}", 0.22, 0.12, g2b(-1.05 - wi * 0.13, 0.0, 0.0), m["concrete_dark"], rot=rot_g2b(0.0, 0.0, 90.0), verts=20)

    # Striped alternating Red / Aged White segmented 9.15m barrier boom (+X)
    n_segs = 18
    seg_len = 9.15 / n_segs
    for si in range(n_segs):
        sx = 0.20 + (si + 0.5) * seg_len
        taper = 1.0 - (si / float(n_segs)) * 0.35
        mat_seg = m["alarm_red"] if (si % 2 == 0) else m["boom_white"]
        b.add_box(f"BoomSeg_{si}", (seg_len - 0.006, 0.15 * taper, 0.13 * taper), g2b(sx, 0.0, 0.0), mat_seg, bevel=0.004)

    # Upper tension truss mast & twin diagonal tension rods (X-Y plane!)
    b.add_box("TrussKingPost", (0.08, 0.62, 0.08), g2b(0.55, 0.34, 0.0), m["forged_steel"], bevel=0.004)
    b.add_cyl("TrussRodBack", 0.016, 1.95, g2b(-0.40, 0.32, 0.0), m["forged_steel"], rot=rot_g2b(0.0, 0.0, -72.5), verts=10)
    b.add_cyl("TrussRodFwdA", 0.016, 4.20, g2b(2.55, 0.34, 0.0), m["forged_steel"], rot=rot_g2b(0.0, 0.0, 81.7), verts=10)

    # Lower hanging folding lattice skirt frames (under first 7.5m of boom)
    b.add_box("SkirtBottomRail", (6.80, 0.04, 0.04), g2b(4.10, -0.58, 0.0), m["alarm_red"], bevel=0.003)
    for fi in range(14):
        fx = 0.90 + fi * 0.48
        b.add_box(f"SkirtVertical_{fi}", (0.035, 0.54, 0.035), g2b(fx, -0.30, 0.0), m["boom_white"], bevel=0.002)
        b.add_hex_bolt(f"SkirtPin_{fi}", 0.015, 0.06, g2b(fx, -0.05, 0.0), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
        b.add_hex_bolt(f"SkirtBotPin_{fi}", 0.014, 0.06, g2b(fx, -0.58, 0.0), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))
    for wi in range(4):
        b.add_hex_bolt(f"WeightNut_{wi}", 0.025, 0.06, g2b(-1.05 - wi * 0.13, 0.24, 0.0), m["brass"], rot=(0.0, 0.0, 0.0))

    # Boom warning LED/lamp pods & end rubber bumper
    for lx in [2.60, 5.10, 7.60]:
        b.add_box(f"BoomLampPod_{int(lx*10)}", (0.14, 0.09, 0.16), g2b(lx, 0.12, 0.0), m["bakelite"], bevel=0.004)
        b.add_cyl(f"BoomLampLens_{int(lx*10)}", 0.042, 0.18, g2b(lx, 0.12, 0.0), m["beacon_red"], rot=rot_g2b(90.0, 0.0, 0.0), verts=14)
    b.add_box("BoomTipBumper", (0.14, 0.16, 0.14), g2b(9.38, 0.0, 0.0), m["hazard_yellow"], bevel=0.006)

    b.finalize_and_export(out_path, "KPP1BoomArm", cube_size=1.0)


def build_kpp1_booth_console(out_path: str) -> None:
    """
    KPP-1 guard operator console (local origin at floor center, facing -Z toward operator).
    Features a true open 0.44m x 0.30m sloped CRT monitor aperture, lever quadrant plate,
    Soviet Bakelite rotary telephone, and articulated green-enamel banker's lamp.
    """
    b = CADBuilder("KPP1BoothConsole")
    m = courtyard_mats(b)

    # Heavy steel cabinet legs & lower instrument pedestals
    b.add_box("DeskPedestal_L", (0.64, 0.74, 0.68), g2b(-0.62, 0.37, 0.0), m["enamel_olive"], bevel=0.008)
    b.add_box("DeskPedestal_R", (0.64, 0.74, 0.68), g2b(0.62, 0.37, 0.0), m["enamel_olive"], bevel=0.008)
    b.add_box("DeskKickPlate_L", (0.66, 0.08, 0.70), g2b(-0.62, 0.04, 0.0), m["forged_steel"], bevel=0.004)
    b.add_box("DeskKickPlate_R", (0.66, 0.08, 0.70), g2b(0.62, 0.04, 0.0), m["forged_steel"], bevel=0.004)
    b.add_box("DeskBackModesty", (0.72, 0.66, 0.08), g2b(0.0, 0.42, 0.28), m["forged_steel"], bevel=0.004)

    # Drawer faces & brass pulls
    for sx in [-0.62, 0.62]:
        for dy in [0.24, 0.44, 0.62]:
            b.add_box(f"Drawer_{int(sx*10)}_{int(dy*100)}", (0.54, 0.15, 0.04), g2b(sx, dy, -0.35), m["enamel_olive"], bevel=0.004)
            b.add_box(f"DrawerPull_{int(sx*10)}_{int(dy*100)}", (0.14, 0.025, 0.03), g2b(sx, dy, -0.38), m["brass"], bevel=0.002)

    # Thick laminated worktop
    b.add_box("DeskWorktop", (1.98, 0.06, 0.80), g2b(0.0, 0.77, -0.02), m["forged_steel"], bevel=0.008)
    b.add_box("DeskFrontLip", (2.00, 0.07, 0.04), g2b(0.0, 0.77, -0.42), m["bakelite"], bevel=0.004)

    # Hollow CRT Monitor Hood centered at X=-0.42, Z=0.08 (open front facing -Z!)
    mx, my, mz = -0.42, 1.00, 0.08
    b.add_box("CRTHood_Back", (0.52, 0.42, 0.22), g2b(mx, my + 0.02, mz + 0.14), m["enamel_olive"], bevel=0.008)
    b.add_box("CRTHood_Left", (0.06, 0.42, 0.40), g2b(mx - 0.25, my + 0.02, mz), m["enamel_olive"], bevel=0.005)
    b.add_box("CRTHood_Right", (0.06, 0.42, 0.40), g2b(mx + 0.25, my + 0.02, mz), m["enamel_olive"], bevel=0.005)
    b.add_box("CRTHood_Top", (0.56, 0.06, 0.42), g2b(mx, my + 0.20, mz), m["enamel_olive"], bevel=0.005)
    b.add_box("CRTHood_Bot", (0.56, 0.07, 0.42), g2b(mx, my - 0.17, mz), m["forged_steel"], bevel=0.005)
    b.add_box("CRTBezelTop", (0.50, 0.04, 0.08), g2b(mx, my + 0.16, mz - 0.20), m["bakelite"], bevel=0.004)
    b.add_box("CRTBezelBot", (0.50, 0.05, 0.08), g2b(mx, my - 0.14, mz - 0.20), m["bakelite"], bevel=0.004)
    b.add_box("CRTBezelL", (0.04, 0.30, 0.08), g2b(mx - 0.24, my + 0.01, mz - 0.20), m["bakelite"], bevel=0.004)
    b.add_box("CRTBezelR", (0.04, 0.30, 0.08), g2b(mx + 0.24, my + 0.01, mz - 0.20), m["bakelite"], bevel=0.004)
    for ki in range(4):
        b.add_cyl(f"CRTRotaryKnob_{ki}", 0.018, 0.025, g2b(mx - 0.16 + ki * 0.10, my - 0.145, mz - 0.24), m["brass"], rot=rot_g2b(90.0, 0.0, 0.0), verts=12)

    # Heavy Mechanical Boom Lever Quadrant Stand on right side (X=+0.48, Z=-0.04)
    b.add_box("LeverStandBox", (0.30, 0.22, 0.36), g2b(0.48, 0.90, -0.04), m["forged_steel"], bevel=0.008)
    b.add_box("LeverSlotCheek_L", (0.04, 0.08, 0.28), g2b(0.41, 1.04, -0.04), m["hazard_yellow"], bevel=0.003)
    b.add_box("LeverSlotCheek_R", (0.04, 0.08, 0.28), g2b(0.55, 1.04, -0.04), m["hazard_yellow"], bevel=0.003)
    b.add_box("LeverPlaquePad", (0.28, 0.10, 0.04), g2b(0.48, 0.86, -0.23), m["plaque_pad"], bevel=0.002)

    # Bakelite Rotary Field Telephone on left side (X=-0.80, Z=-0.16)
    b.add_box("PhoneBase", (0.22, 0.11, 0.24), g2b(-0.80, 0.85, -0.16), m["bakelite"], bevel=0.008)
    b.add_cyl("PhoneDial", 0.055, 0.02, g2b(-0.80, 0.90, -0.20), m["brass"], rot=rot_g2b(-28.0, 0.0, 0.0), verts=16)
    b.add_box("PhoneHandsetBar", (0.24, 0.05, 0.05), g2b(-0.80, 0.95, -0.10), m["bakelite"], bevel=0.006)
    b.add_cyl("PhoneEarCup", 0.042, 0.04, g2b(-0.90, 0.93, -0.10), m["bakelite"], verts=14)
    b.add_cyl("PhoneMicCup", 0.042, 0.04, g2b(-0.70, 0.93, -0.10), m["bakelite"], verts=14)

    # Articulated Soviet green-shade desk lamp (X=+0.82, Z=+0.22)
    b.add_cyl("DeskLampBase", 0.09, 0.04, g2b(0.82, 0.82, 0.22), m["brass"], verts=18)
    b.add_cyl("DeskLampArm1", 0.015, 0.34, g2b(0.82, 0.98, 0.20), m["brass"], rot=rot_g2b(12.0, 0.0, 0.0), verts=10)
    b.add_cyl("DeskLampArm2", 0.014, 0.26, g2b(0.76, 1.18, 0.10), m["brass"], rot=rot_g2b(-32.0, 0.0, 18.0), verts=10)
    b.add_box("DeskLampShade", (0.22, 0.10, 0.14), g2b(0.70, 1.24, 0.0), m["enamel_olive"], rot=rot_g2b(-20.0, 0.0, 12.0), bevel=0.006)
    b.add_cyl("DeskLampBulb", 0.036, 0.05, g2b(0.70, 1.21, 0.0), m["lamp_lens"], verts=12)

    # Switch panel buttons & stamped rivets
    for swi in range(6):
        b.add_box(f"DeskToggleBase_{swi}", (0.045, 0.03, 0.045), g2b(-0.02 + swi * 0.06, 0.815, -0.20), m["bakelite"], bevel=0.002)
        b.add_cyl(f"DeskToggleStem_{swi}", 0.008, 0.035, g2b(-0.02 + swi * 0.06, 0.84, -0.20), m["brass"], rot=rot_g2b(-18.0, 0.0, 0.0), verts=8)
    for vi in range(8):
        b.add_box(f"CabinetVentLouver_{vi}", (0.36, 0.025, 0.04), g2b(0.62, 0.12 + vi * 0.06, 0.34), m["forged_steel"], bevel=0.002)
    for bi in range(28):
        b.add_hex_bolt(f"ConsoleBolt_{bi}", 0.012, 0.02, g2b(-0.92 + (bi % 14) * 0.14, 0.785, -0.37 if bi < 14 else 0.34), m["brass"], rot=(0.0, 0.0, 0.0))

    b.finalize_and_export(out_path, "KPP1Console", cube_size=1.0)


def build_peaceful_atom_stele(out_path: str) -> None:
    """
    9.5m tall Monumental Soviet 'Peaceful Atom' Constructivist Stele.
    Stepped brutalist concrete podium, twin sweeping angled concrete pylons,
    central bronze plaque pedestal, and huge 3-orbital gilded brass Atom + crimson Star.
    """
    b = CADBuilder("PeacefulAtomStele")
    m = courtyard_mats(b)

    # Tiered brutalist concrete podium (0.0..1.35m)
    b.add_box("StelePlinthTier1", (6.20, 0.36, 6.20), g2b(0.0, 0.18, 0.0), m["concrete_dark"], bevel=0.02)
    b.add_box("StelePlinthTier2", (4.80, 0.42, 4.80), g2b(0.0, 0.56, 0.0), m["concrete_wall"], bevel=0.02)
    b.add_box("StelePlinthTier3", (3.60, 0.50, 3.60), g2b(0.0, 1.00, 0.0), m["concrete_dark"], bevel=0.02)
    b.add_box("SteleBrassTrimRing", (3.72, 0.08, 3.72), g2b(0.0, 1.24, 0.0), m["brass"], bevel=0.006)

    # 4 corner decorative bronze uplight bollards
    for bx in [-2.65, 2.65]:
        for bz in [-2.65, 2.65]:
            b.add_cyl(f"SteleBollard_{int(bx*10)}_{int(bz*10)}", 0.15, 0.65, g2b(bx, 0.68, bz), m["forged_steel"], verts=16)
            b.add_cyl(f"SteleBollardCap_{int(bx*10)}_{int(bz*10)}", 0.18, 0.06, g2b(bx, 1.02, bz), m["brass"], verts=16)
            b.add_cyl(f"SteleBollardLens_{int(bx*10)}_{int(bz*10)}", 0.11, 0.05, g2b(bx, 0.99, bz), m["lamp_lens"], verts=14)

    # Twin sweeping brutalist concrete pylons rising along +Y to Y=8.55m
    for side, sgn in [("N", -1.0), ("S", 1.0)]:
        b.add_box(f"PylonBase_{side}", (1.15, 2.40, 1.20), g2b(0.0, 2.35, sgn * 1.15), m["concrete_wall"], bevel=0.015)
        b.add_box(f"PylonUpper_{side}", (0.85, 5.20, 0.92), g2b(0.0, 5.75, sgn * 1.38), m["concrete_wall"], rot=rot_g2b(sgn * 4.5, 0.0, 0.0), bevel=0.015)
        b.add_box(f"PylonCap_{side}", (0.96, 0.28, 1.04), g2b(0.0, 8.42, sgn * 1.56), m["concrete_dark"], bevel=0.012)
        for fi in range(6):
            fy = 2.0 + fi * 1.05
            b.add_box(f"PylonRib_{side}_{fi}", (1.28, 0.24, 0.16), g2b(0.0, fy, sgn * (1.10 + fi * 0.07)), m["forged_steel"], bevel=0.006)

    # Structural steel cross-webs spanning Z between North & South pylons + central plaque pedestal
    for wy in [3.20, 4.95, 7.60]:
        b.add_box(f"SteleCrossBeam_{int(wy*10)}", (0.48, 0.34, 2.85), g2b(0.0, wy, 0.0), m["forged_steel"], bevel=0.008)
    b.add_box("StelePlaquePedestal", (1.20, 1.65, 1.85), g2b(-0.45, 2.02, 0.0), m["concrete_dark"], bevel=0.015)
    b.add_box("StelePlaqueFacePad", (0.10, 1.15, 1.65), g2b(-1.08, 2.15, 0.0), m["plaque_pad"], bevel=0.006)
    b.add_box("StelePlaqueFrameT", (0.16, 0.08, 1.72), g2b(-1.08, 2.74, 0.0), m["brass"], bevel=0.004)
    b.add_box("StelePlaqueFrameB", (0.16, 0.08, 1.72), g2b(-1.08, 1.56, 0.0), m["brass"], bevel=0.004)

    # Giant 3-Orbital Gilded Brass Peaceful Atom standing in Y-Z plane (facing -X / +X)
    ay = 6.30
    for oi, ang_deg in enumerate([0.0, 58.0, -58.0]):
        b.add_torus(f"AtomOrbitRing_{oi}", 1.75, 0.068, g2b(0.0, ay, 0.0), m["brass"], rot=rot_g2b(ang_deg, 0.0, 90.0), major_segs=36, minor_segs=10)
        er = 1.75
        ea = math.radians(ang_deg + 35.0)
        b.add_cyl(f"ElectronNode_{oi}", 0.16, 0.20, g2b(0.0, ay + math.sin(ea) * er, math.cos(ea) * er), m["lamp_lens"], rot=rot_g2b(0.0, 0.0, 90.0), verts=14)

    # Central crimson/gold Soviet Nucleus Star at (0, ay, 0)
    b.add_cyl("NucleusDrum", 0.42, 0.28, g2b(0.0, ay, 0.0), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), verts=24)
    b.add_box("NucleusStarA", (0.34, 0.85, 0.85), g2b(0.0, ay, 0.0), m["alarm_red"], rot=rot_g2b(45.0, 0.0, 0.0), bevel=0.015)
    b.add_box("NucleusStarB", (0.36, 0.62, 0.62), g2b(0.0, ay, 0.0), m["beacon_red"], bevel=0.015)

    # Hex anchor bolts along plinth brass ring & corner decorative brass fins
    for side_f, xf, zf in [("NW", -1.45, -1.45), ("NE", 1.45, -1.45), ("SW", -1.45, 1.45), ("SE", 1.45, 1.45)]:
        for ki in range(3):
            b.add_box(f"SteleCornerFin_{side_f}_{ki}", (0.18, 0.34, 0.18), g2b(xf, 0.32 + ki * 0.36, zf), m["brass"], bevel=0.005)
    for hi in range(28):
        side_s = hi // 7
        idx = (hi % 7) - 3
        p = idx * 0.52
        bx, bz = (-1.80, p) if side_s == 0 else ((1.80, p) if side_s == 1 else ((p, -1.80) if side_s == 2 else (p, 1.80)))
        b.add_hex_bolt(f"SteleBolt_{hi}", 0.032, 0.05, g2b(bx, 1.29, bz), m["forged_steel"], rot=(0.0, 0.0, 0.0))

    b.finalize_and_export(out_path, "PeacefulAtomStele", cube_size=1.0)


def build_soviet_dosimetry_billboard(out_path: str) -> None:
    """
    6.4m tall monumental steel truss billboard facing -X with an open 4.6m x 2.2m recessed aperture
    at local Y=4.55m for a live 512x256 TEXTURE_FILTER_NEAREST SubViewport radiation dosimetry scoreboard.
    """
    b = CADBuilder("SovietDosimetryBillboard")
    m = courtyard_mats(b)

    # Two reinforced concrete pier footings + steel base plates
    for sz in [-2.35, 2.35]:
        b.add_box(f"FootConcrete_{int(sz*10)}", (1.45, 0.72, 1.35), g2b(0.0, 0.36, sz), m["concrete_dark"], bevel=0.015)
        b.add_box(f"FootSteelPlate_{int(sz*10)}", (1.05, 0.08, 0.95), g2b(0.0, 0.74, sz), m["forged_steel"], bevel=0.006)
        for bi in range(4):
            bx = -0.36 if bi < 2 else 0.36
            bz = sz - 0.32 if bi % 2 == 0 else sz + 0.32
            b.add_hex_bolt(f"FootBolt_{int(sz*10)}_{bi}", 0.038, 0.06, g2b(bx, 0.80, bz), m["brass"], rot=(0.0, 0.0, 0.0))
        # Twin vertical steel H-columns per leg
        b.add_box(f"LegColF_{int(sz*10)}", (0.24, 5.20, 0.24), g2b(-0.22, 3.35, sz), m["forged_steel"], bevel=0.008)
        b.add_box(f"LegColB_{int(sz*10)}", (0.24, 5.20, 0.24), g2b(0.22, 3.35, sz), m["forged_steel"], bevel=0.008)
        for li in range(5):
            b.add_box(f"LegBrace_{int(sz*10)}_{li}", (0.48, 0.14, 0.14), g2b(0.0, 1.25 + li * 0.95, sz), m["rusted_iron"], bevel=0.004)

    # Cross X-bracing between main portal legs in Y-Z plane
    b.add_box("CrossBraceA", (0.14, 4.90, 0.14), g2b(0.0, 2.05, 0.0), m["forged_steel"], rot=rot_g2b(62.0, 0.0, 0.0), bevel=0.004)
    b.add_box("CrossBraceB", (0.14, 4.90, 0.14), g2b(0.0, 2.05, 0.0), m["forged_steel"], rot=rot_g2b(-62.0, 0.0, 0.0), bevel=0.004)

    # Lower control & power transformer junction cabinet (Y=0.80..2.15)
    b.add_box("ControlBoxBody", (0.64, 1.28, 1.35), g2b(0.0, 1.44, 0.0), m["enamel_olive"], bevel=0.01)
    b.add_box("ControlBoxDoor", (0.04, 1.05, 1.15), g2b(-0.33, 1.44, 0.0), m["forged_steel"], bevel=0.004)
    b.add_cyl("ConduitLeft", 0.045, 2.30, g2b(0.0, 2.55, -0.52), m["rusted_iron"], verts=12)
    b.add_cyl("ConduitRight", 0.045, 2.30, g2b(0.0, 2.55, 0.52), m["rusted_iron"], verts=12)

    # Heavy Outer Display Frame around hollow 4.60m (Z) x 2.20m (Y) open aperture at Y=4.55, front X=-0.26
    b.add_box("ScreenBackPlate", (0.18, 2.72, 5.10), g2b(0.18, 4.55, 0.0), m["concrete_dark"], bevel=0.01)
    b.add_box("FrameHeaderBeam", (0.66, 0.34, 5.26), g2b(-0.04, 5.82, 0.0), m["enamel_olive"], bevel=0.01)
    b.add_box("FrameSillBeam", (0.66, 0.34, 5.26), g2b(-0.04, 3.28, 0.0), m["enamel_olive"], bevel=0.01)
    b.add_box("FramePier_L", (0.62, 2.54, 0.34), g2b(-0.04, 4.55, -2.46), m["enamel_olive"], bevel=0.01)
    b.add_box("FramePier_R", (0.62, 2.54, 0.34), g2b(-0.04, 4.55, 2.46), m["enamel_olive"], bevel=0.01)

    # Crimson/Gold Propaganda Header Crown & Plaque Plate above LED screen (Y=6.05..6.55)
    b.add_box("HeaderSignPad", (0.22, 0.56, 4.90), g2b(-0.18, 6.26, 0.0), m["plaque_pad"], bevel=0.006)
    b.add_box("HeaderCrownTrim", (0.34, 0.10, 5.18), g2b(-0.18, 6.58, 0.0), m["alarm_red"], bevel=0.005)
    b.add_box("HazardSkirtStripe", (0.14, 0.16, 5.16), g2b(-0.34, 3.16, 0.0), m["hazard_yellow"], bevel=0.004)

    # Overhanging snow/rain hood visor + 3 hood floodlights
    b.add_box("RainVisorHood", (0.72, 0.08, 5.30), g2b(-0.62, 5.96, 0.0), m["forged_steel"], rot=rot_g2b(0.0, 0.0, 8.0), bevel=0.005)
    for fi, fz in enumerate([-1.75, 0.0, 1.75]):
        b.add_box(f"HoodLampArm_{fi}", (0.34, 0.08, 0.08), g2b(-0.78, 5.92, fz), m["forged_steel"], bevel=0.003)
        b.add_box(f"HoodLampBody_{fi}", (0.24, 0.14, 0.32), g2b(-0.92, 5.86, fz), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, -32.0), bevel=0.004)

    # Twin Top Caged Crimson Red Strobe Beacons (Y=6.78)
    for sz_b in [-2.35, 2.35]:
        b.add_cyl(f"StrobeStalk_{int(sz_b*10)}", 0.06, 0.34, g2b(0.0, 6.72, sz_b), m["forged_steel"], verts=12)
        b.add_cyl(f"StrobeDome_{int(sz_b*10)}", 0.11, 0.18, g2b(0.0, 6.96, sz_b), m["beacon_red"], verts=16)

    # Rear service ladder with hoop safety rings (X=+0.56, Z=-1.95)
    for rx in [-0.22, 0.22]:
        b.add_cyl(f"LadderRail_{int(rx*100)}", 0.025, 5.20, g2b(0.56, 3.30, -1.95 + rx), m["forged_steel"], verts=10)
    for ri in range(14):
        b.add_cyl(f"LadderRung_{ri}", 0.016, 0.44, g2b(0.56, 0.90 + ri * 0.36, -1.95), m["rusted_iron"], rot=rot_g2b(90.0, 0.0, 0.0), verts=8)
    for hi in range(4):
        b.add_torus(f"LadderCage_{hi}", 0.36, 0.022, g2b(0.84, 2.60 + hi * 0.95, -1.95), m["forged_steel"], major_segs=18, minor_segs=6)

    # Frame rivets & bolts
    for ri in range(16):
        b.add_hex_bolt(f"FrameRivetTop_{ri}", 0.022, 0.04, g2b(-0.38, 5.82, -2.25 + ri * 0.30), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    for ri in range(16):
        b.add_hex_bolt(f"FrameRivetBot_{ri}", 0.022, 0.04, g2b(-0.38, 3.28, -2.25 + ri * 0.30), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    b.finalize_and_export(out_path, "DosimetryBillboard", cube_size=1.0)


def build_soviet_zil131_shift_truck(out_path: str) -> None:
    """
    140+ part 1984 Soviet ZIL-131 6x6 Shift Utility Truck (approx 6.9m long along +X, 2.4m wide, 2.85m tall).
    """
    b = CADBuilder("SovietZIL131Truck")
    m = courtyard_mats(b)

    # 1. Steel Ladder Chassis Rails & Crossmembers (Y=0.72)
    for cz in [-0.44, 0.44]:
        b.add_box(f"ChassisRail_{int(cz*100)}", (6.65, 0.22, 0.14), g2b(0.0, 0.72, cz), m["forged_steel"], bevel=0.006)
    for ci in range(6):
        cx = -2.80 + ci * 1.12
        b.add_box(f"ChassisCross_{ci}", (0.16, 0.16, 0.90), g2b(cx, 0.72, 0.0), m["rusted_iron"], bevel=0.005)

    # Front Heavy Steel Winch Bumper & Tow Hooks (+X = +3.38)
    b.add_box("FrontBumperMain", (0.28, 0.26, 2.38), g2b(3.38, 0.76, 0.0), m["forged_steel"], bevel=0.01)
    b.add_box("FrontWinchDrum", (0.34, 0.22, 0.58), g2b(3.44, 0.76, 0.0), m["rusted_iron"], bevel=0.006)
    for tz in [-0.62, 0.62]:
        b.add_box(f"FrontTowShackle_{int(tz*100)}", (0.16, 0.08, 0.08), g2b(3.54, 0.72, tz), m["brass"], bevel=0.003)

    # Rear Bumper & Mudflaps
    b.add_box("RearBumperBar", (0.22, 0.20, 2.28), g2b(-3.36, 0.70, 0.0), m["forged_steel"], bevel=0.008)
    for mz in [-0.95, 0.95]:
        b.add_box(f"RearMudflap_{int(mz*100)}", (0.04, 0.54, 0.44), g2b(-3.16, 0.48, mz), m["rubber_tire"], bevel=0.003)

    # 2. 6x6 Axles, Heavy Lugged Tires, Steel Rims & Hub Lug Bolt Rings
    axle_xs = [2.15, -1.25, -2.55]
    for ai, ax in enumerate(axle_xs):
        b.add_cyl(f"AxleTube_{ai}", 0.09, 1.98, g2b(ax, 0.54, 0.0), m["rusted_iron"], rot=rot_g2b(90.0, 0.0, 0.0), verts=14)
        b.add_cyl(f"DiffPumpkin_{ai}", 0.22, 0.26, g2b(ax, 0.54, 0.0), m["forged_steel"], rot=rot_g2b(0.0, 0.0, 90.0), verts=14)
        for side_s, wz in [("L", -1.00), ("R", 1.00)]:
            b.add_cyl(f"Tire_{ai}_{side_s}", 0.54, 0.34, g2b(ax, 0.54, wz), m["rubber_tire"], rot=rot_g2b(90.0, 0.0, 0.0), verts=24, bevel=0.025)
            b.add_cyl(f"WheelRim_{ai}_{side_s}", 0.31, 0.36, g2b(ax, 0.54, wz), m["truck_olive"], rot=rot_g2b(90.0, 0.0, 0.0), verts=18)
            b.add_cyl(f"WheelHub_{ai}_{side_s}", 0.14, 0.40, g2b(ax, 0.54, wz), m["forged_steel"], rot=rot_g2b(90.0, 0.0, 0.0), verts=12)
            for li in range(6):
                la = li * math.tau / 6.0
                b.add_hex_bolt(
                    f"WheelLug_{ai}_{side_s}_{li}", 0.018, 0.04,
                    g2b(ax + math.cos(la) * 0.21, 0.54 + math.sin(la) * 0.21, wz + (-0.20 if wz < 0 else 0.20)),
                    m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0)
                )

    # Dual Underslung Fuel Tanks & Exhaust Stack
    for fz in [-0.78, 0.78]:
        b.add_box(f"FuelTank_{int(fz*100)}", (1.05, 0.42, 0.38), g2b(0.35, 0.68, fz), m["forged_steel"], bevel=0.01)
    b.add_cyl("ExhaustMuffler", 0.11, 0.95, g2b(-0.40, 0.55, -0.58), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 90.0), verts=12)
    b.add_cyl("ExhaustTailPipe", 0.042, 0.65, g2b(-1.12, 0.50, -0.82), m["rusted_iron"], rot=rot_g2b(55.0, 0.0, 35.0), verts=10)

    # 3. Classic ZIL-131 Curved Hood, Radiator Grille, Fenders & Headlights (+X front)
    b.add_box("HoodMainBody", (1.42, 0.72, 1.18), g2b(2.42, 1.42, 0.0), m["truck_olive"], bevel=0.045)
    b.add_box("HoodTopCrown", (1.38, 0.14, 0.98), g2b(2.42, 1.78, 0.0), m["truck_olive"], bevel=0.03)
    b.add_box("RadiatorFrame", (0.18, 0.74, 1.24), g2b(3.16, 1.40, 0.0), m["truck_olive"], bevel=0.015)
    for gi in range(9):
        b.add_box(f"GrilleBar_{gi}", (0.06, 0.54, 0.05), g2b(3.26, 1.40, -0.44 + gi * 0.11), m["forged_steel"], bevel=0.003)

    # Side Engine Louvers
    for lz in [-0.61, 0.61]:
        for li in range(5):
            b.add_box(f"HoodLouver_{int(lz*100)}_{li}", (0.04, 0.28, 0.03), g2b(2.05 + li * 0.14, 1.44, lz), m["forged_steel"], bevel=0.002)

    # Flared Front Fenders & Caged Round Headlights + Amber Turn Indicators
    for fz, tag in [(-0.98, "L"), (0.98, "R")]:
        b.add_box(f"FrontFenderTop_{tag}", (1.15, 0.12, 0.44), g2b(2.38, 1.32, fz), m["truck_olive"], bevel=0.015)
        b.add_box(f"FrontFenderSlope_{tag}", (0.58, 0.12, 0.44), g2b(2.96, 1.16, fz), m["truck_olive"], rot=rot_g2b(0.0, 0.0, -32.0), bevel=0.012)
        b.add_box(f"SideStep_{tag}", (0.92, 0.08, 0.28), g2b(1.36, 0.64, fz), m["forged_steel"], bevel=0.006)
        b.add_cyl(f"HeadlightBucket_{tag}", 0.13, 0.18, g2b(3.16, 1.26, fz * 0.90), m["forged_steel"], rot=rot_g2b(0.0, 0.0, 90.0), verts=16)
        b.add_cyl(f"HeadlightLens_{tag}", 0.11, 0.04, g2b(3.25, 1.26, fz * 0.90), m["lamp_lens"], rot=rot_g2b(0.0, 0.0, 90.0), verts=16)
        b.add_cyl(f"TurnIndicator_{tag}", 0.055, 0.06, g2b(3.18, 1.44, fz * 0.92), m["hazard_yellow"], rot=rot_g2b(0.0, 0.0, 90.0), verts=12)

    # 4. ZIL-131 Crew Cab, Split Windshield, Doors, Mirrors & Roof
    b.add_box("CabBodyLower", (1.35, 0.86, 1.76), g2b(1.12, 1.32, 0.0), m["truck_olive"], bevel=0.02)
    b.add_box("CabRoofCap", (1.28, 0.26, 1.66), g2b(1.06, 2.30, 0.0), m["truck_olive"], bevel=0.04)
    b.add_box("CabVisorRim", (0.28, 0.07, 1.68), g2b(1.70, 2.26, 0.0), m["truck_olive"], rot=rot_g2b(0.0, 0.0, -12.0), bevel=0.006)
    b.add_box("CabPost_L", (0.14, 0.62, 0.12), g2b(1.66, 1.98, -0.78), m["truck_olive"], bevel=0.006)
    b.add_box("CabPost_R", (0.14, 0.62, 0.12), g2b(1.66, 1.98, 0.78), m["truck_olive"], bevel=0.006)
    b.add_box("CabPost_Mid", (0.12, 0.62, 0.09), g2b(1.68, 1.98, 0.0), m["forged_steel"], bevel=0.005)
    b.add_box("Windshield_L", (0.04, 0.52, 0.66), g2b(1.66, 1.98, -0.38), m["glass_window"], bevel=0.0)
    b.add_box("Windshield_R", (0.04, 0.52, 0.66), g2b(1.66, 1.98, 0.38), m["glass_window"], bevel=0.0)
    b.add_box("RearCabWindow", (0.04, 0.42, 0.92), g2b(0.42, 1.98, 0.0), m["glass_window"], bevel=0.0)

    # Doors, side glass, mirrors & handles
    for dz, tag in [(-0.89, "L"), (0.89, "R")]:
        b.add_box(f"CabDoorGlass_{tag}", (0.64, 0.48, 0.04), g2b(1.12, 1.96, dz), m["glass_window"], bevel=0.0)
        b.add_box(f"CabDoorHandle_{tag}", (0.14, 0.04, 0.04), g2b(0.84, 1.48, dz + (-0.03 if dz < 0 else 0.03)), m["forged_steel"], bevel=0.002)
        b.add_box(f"MirrorArm_{tag}", (0.03, 0.03, 0.24), g2b(1.52, 1.98, dz + (-0.14 if dz < 0 else 0.14)), m["forged_steel"], bevel=0.002)
        b.add_box(f"MirrorHead_{tag}", (0.04, 0.26, 0.14), g2b(1.52, 1.96, dz + (-0.28 if dz < 0 else 0.28)), m["forged_steel"], bevel=0.004)

    # 5. Rear Cargo Bed, Side Slats & Arched Olive Canvas Troop Canopy
    b.add_box("CargoBedFloor", (3.62, 0.18, 2.32), g2b(-1.48, 1.02, 0.0), m["rusted_iron"], bevel=0.01)
    for bz in [-1.12, 1.12]:
        b.add_box(f"CargoSideBoard_{int(bz*100)}", (3.60, 0.56, 0.08), g2b(-1.48, 1.38, bz), m["truck_olive"], bevel=0.006)
        for ri in range(5):
            b.add_box(f"CargoStanchion_{int(bz*100)}_{ri}", (0.07, 0.62, 0.06), g2b(-3.12 + ri * 0.82, 1.40, bz + (-0.04 if bz < 0 else 0.04)), m["forged_steel"], bevel=0.003)
    b.add_box("CargoTailgate", (0.08, 0.54, 2.24), g2b(-3.26, 1.36, 0.0), m["truck_olive"], bevel=0.006)

    # Arched canvas canopy shell & rib bows (open back slightly draped)
    for ri in range(5):
        rx = -3.14 + ri * 0.84
        b.add_box(f"CanopyBowL_{ri}", (0.05, 0.72, 0.05), g2b(rx, 2.02, -1.06), m["forged_steel"], bevel=0.002)
        b.add_box(f"CanopyBowR_{ri}", (0.05, 0.72, 0.05), g2b(rx, 2.02, 1.06), m["forged_steel"], bevel=0.002)
    b.add_box("CanvasSide_L", (3.56, 0.88, 0.06), g2b(-1.48, 2.08, -1.08), m["canvas_olive"], bevel=0.008)
    b.add_box("CanvasSide_R", (3.56, 0.88, 0.06), g2b(-1.48, 2.08, 1.08), m["canvas_olive"], bevel=0.008)
    b.add_box("CanvasFrontWall", (0.06, 1.08, 2.16), g2b(0.28, 2.18, 0.0), m["canvas_olive"], bevel=0.008)
    b.add_box("CanvasRoofCenter", (3.58, 0.14, 1.56), g2b(-1.48, 2.74, 0.0), m["canvas_olive"], bevel=0.02)
    b.add_box("CanvasRoofSlopeL", (3.56, 0.12, 0.48), g2b(-1.48, 2.60, -0.92), m["canvas_olive"], rot=rot_g2b(28.0, 0.0, 0.0), bevel=0.015)
    b.add_box("CanvasRoofSlopeR", (3.56, 0.12, 0.48), g2b(-1.48, 2.60, 0.92), m["canvas_olive"], rot=rot_g2b(-28.0, 0.0, 0.0), bevel=0.015)

    # Rear tail lamps & yellow hazard license plate
    for tz in [-0.92, 0.92]:
        b.add_cyl(f"TailLight_{int(tz*100)}", 0.06, 0.07, g2b(-3.36, 0.82, tz), m["beacon_red"], rot=rot_g2b(0.0, 0.0, 90.0), verts=12)
    b.add_box("ConvoyHazardPlate", (0.04, 0.22, 0.42), g2b(-3.35, 0.84, 0.0), m["hazard_yellow"], bevel=0.003)

    b.finalize_and_export(out_path, "ZIL131Truck", cube_size=1.0)


def build_exterior_floodlight_mast(out_path: str) -> None:
    """
    13.5m Tapered Steel Lattice Courtyard Floodlight Mast (lamp crossbar facing -Z).
    """
    b = CADBuilder("ExteriorFloodlightMast")
    m = courtyard_mats(b)

    b.add_box("MastPlinth", (1.28, 0.56, 1.28), g2b(0.0, 0.28, 0.0), m["concrete_dark"], bevel=0.015)
    b.add_box("MastBasePlate", (0.98, 0.06, 0.98), g2b(0.0, 0.58, 0.0), m["forged_steel"], bevel=0.005)
    for bx in [-0.38, 0.38]:
        for bz in [-0.38, 0.38]:
            b.add_hex_bolt(f"MastAnchor_{int(bx*10)}_{int(bz*10)}", 0.03, 0.05, g2b(bx, 0.63, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    # 4 tapered corner angle legs (Y=0.60..12.60)
    tiers = 8
    h_start, h_end = 0.60, 12.60
    dt = (h_end - h_start) / tiers
    for ti in range(tiers):
        y0 = h_start + ti * dt
        y1 = y0 + dt
        ym = (y0 + y1) * 0.5
        r0 = 0.38 - (ti / float(tiers)) * 0.16
        r1 = 0.38 - ((ti + 1) / float(tiers)) * 0.16
        rm = (r0 + r1) * 0.5
        for cx in [-1.0, 1.0]:
            for cz in [-1.0, 1.0]:
                b.add_box(f"MastLeg_{ti}_{int(cx)}_{int(cz)}", (0.065, dt + 0.04, 0.065), g2b(cx * rm, ym, cz * rm), m["forged_steel"], bevel=0.003)
        # Horizontal tie struts + diagonal lattice on 4 faces
        b.add_box(f"MastGirtN_{ti}", (rm * 2.0, 0.045, 0.045), g2b(0.0, y1, -rm), m["rusted_iron"], bevel=0.002)
        b.add_box(f"MastGirtS_{ti}", (rm * 2.0, 0.045, 0.045), g2b(0.0, y1, rm), m["rusted_iron"], bevel=0.002)
        b.add_box(f"MastGirtW_{ti}", (0.045, 0.045, rm * 2.0), g2b(-rm, y1, 0.0), m["rusted_iron"], bevel=0.002)
        b.add_box(f"MastGirtE_{ti}", (0.045, 0.045, rm * 2.0), g2b(rm, y1, 0.0), m["rusted_iron"], bevel=0.002)
        d_ang = 24.0 if ti % 2 == 0 else -24.0
        b.add_box(f"MastDiagF_{ti}", (0.035, 1.62, 0.035), g2b(0.0, ym, -rm), m["forged_steel"], rot=rot_g2b(0.0, 0.0, d_ang), bevel=0.002)
        b.add_box(f"MastDiagB_{ti}", (0.035, 1.62, 0.035), g2b(0.0, ym, rm), m["forged_steel"], rot=rot_g2b(0.0, 0.0, -d_ang), bevel=0.002)

    # Maintenance ladder on +Z side + top service balcony platform
    for lx in [-0.14, 0.14]:
        b.add_cyl(f"MastLadderRail_{int(lx*100)}", 0.018, 11.4, g2b(lx, 6.45, 0.44), m["forged_steel"], verts=8)
    for ri in range(14):
        b.add_cyl(f"MastLadderRung_{ri}", 0.012, 0.28, g2b(0.0, 1.2 + ri * 0.80, 0.44), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 90.0), verts=8)

    # Top maintenance balcony & 4-floodlight crossbar (facing -Z)
    b.add_box("TopBalconyDeck", (1.28, 0.08, 1.02), g2b(0.0, 12.64, 0.0), m["concrete_dark"], bevel=0.006)
    b.add_box("CrossbarBeam", (2.60, 0.16, 0.14), g2b(0.0, 13.35, -0.45), m["forged_steel"], bevel=0.005)
    for lx in [-1.05, -0.35, 0.35, 1.05]:
        b.add_box(f"FloodHood_{int(lx*100)}", (0.42, 0.22, 0.56), g2b(lx, 13.35, -0.78), m["rusted_iron"], rot=rot_g2b(-42.0, 0.0, 0.0), bevel=0.005)
        b.add_box(f"FloodLens_{int(lx*100)}", (0.34, 0.04, 0.46), g2b(lx, 13.27, -0.84), m["lamp_lens"], rot=rot_g2b(-42.0, 0.0, 0.0), bevel=0.002)
    b.add_cyl("MastLightningRod", 0.018, 1.20, g2b(0.0, 13.95, 0.0), m["brass"], verts=10)

    b.finalize_and_export(out_path, "FloodlightMast", cube_size=1.0)


def build_exterior_steam_pipe_bridge(out_path: str) -> None:
    """
    18.0m clear-span Overhead Insulated Steam & Condensate Pipe Bridge straddling North Service Road.
    Trestle towers sit at local X = -8.6m and +8.6m, bottom chord clearance Y = +5.95m (truck-safe).
    Carries 3 corrugated-foil insulated pipes with bolted expansion flanges and top inspection walkway.
    """
    b = CADBuilder("ExteriorSteamPipeBridge")
    m = courtyard_mats(b)

    # 1. Twin Steel Trestle Piers at X = -8.6m and +8.6m
    for side, sx in [("W", -8.60), ("E", 8.60)]:
        b.add_box(f"PierPlinth_{side}", (1.55, 0.48, 2.40), g2b(sx, 0.24, 0.0), m["concrete_dark"], bevel=0.015)
        for ix in [-0.45, 0.45]:
            for iz in [-0.82, 0.82]:
                b.add_box(f"PierLeg_{side}_{int(ix*10)}_{int(iz*10)}", (0.16, 6.20, 0.16), g2b(sx + ix, 3.50, iz), m["forged_steel"], bevel=0.005)
        for ty in [1.65, 3.35, 5.05]:
            b.add_box(f"PierTieZ_{side}_{int(ty*10)}", (0.98, 0.14, 1.72), g2b(sx, ty, 0.0), m["rusted_iron"], bevel=0.004)
        # Yellow/black collision stripes on inner pier faces facing road traffic
        b.add_box(f"PierHazardPlate_{side}", (0.06, 1.20, 1.56), g2b(sx + (-0.54 if sx > 0 else 0.54), 1.45, 0.0), m["hazard_yellow"], bevel=0.004)

    # 2. Twin Horizontal Lattice Steel Trusses spanning X = -9.60..+9.60 (Y=6.00..7.70)
    for tz, tag in [(-1.05, "N"), (1.05, "S")]:
        b.add_box(f"TrussChordBot_{tag}", (19.60, 0.18, 0.16), g2b(0.0, 6.02, tz), m["forged_steel"], bevel=0.005)
        b.add_box(f"TrussChordTop_{tag}", (19.60, 0.18, 0.16), g2b(0.0, 7.62, tz), m["forged_steel"], bevel=0.005)
        for bi in range(13):
            bx = -9.00 + bi * 1.50
            b.add_box(f"TrussVert_{tag}_{bi}", (0.10, 1.60, 0.10), g2b(bx, 6.82, tz), m["forged_steel"], bevel=0.003)
            if bi < 12:
                b.add_box(f"TrussDiag_{tag}_{bi}", (0.08, 2.15, 0.08), g2b(bx + 0.75, 6.82, tz), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 44.0 if bi % 2 == 0 else -44.0), bevel=0.002)

    # Transverse saddle frames & grated top maintenance catwalk
    for si in range(7):
        sx = -7.50 + si * 2.50
        b.add_box(f"BridgeSaddleBot_{si}", (0.14, 0.14, 2.24), g2b(sx, 6.08, 0.0), m["forged_steel"], bevel=0.004)
        b.add_box(f"BridgeSaddleTop_{si}", (0.14, 0.10, 2.24), g2b(sx, 7.62, 0.0), m["forged_steel"], bevel=0.004)
    b.add_box("CatwalkGrateDeck", (18.80, 0.06, 0.74), g2b(0.0, 7.68, 0.56), m["forged_steel"], bevel=0.004)
    b.add_box("CatwalkHandrail", (18.80, 0.05, 0.05), g2b(0.0, 8.62, 0.92), m["hazard_yellow"], bevel=0.002)

    # 3. Three Heavy Foil-Lagged Pipes running East-West (X) + Flanges & GOST Color Bands
    pipe_specs = [
        ("MainSteamPipe", 0.36, -0.52, m["foil_duct"], m["alarm_red"]),
        ("CondensatePipe", 0.28, 0.12, m["foil_duct"], m["enamel_olive"]),
        ("OilServicePipe", 0.20, 0.64, m["foil_duct"], m["hazard_yellow"]),
    ]
    for pname, prad, pz, pmat, band_mat in pipe_specs:
        b.add_cyl(f"{pname}_Barrel", prad, 22.80, g2b(0.0, 6.62, pz), pmat, rot=rot_g2b(0.0, 0.0, 90.0), verts=22)
        for fi in range(6):
            fx = -9.50 + fi * 3.80
            b.add_cyl(f"{pname}_Flange_{fi}", prad + 0.075, 0.10, g2b(fx, 6.62, pz), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 90.0), verts=18)
            b.add_cyl(f"{pname}_GOSTBand_{fi}", prad + 0.015, 0.26, g2b(fx + 0.55, 6.62, pz), band_mat, rot=rot_g2b(0.0, 0.0, 90.0), verts=18)

    b.finalize_and_export(out_path, "SteamPipeBridge", cube_size=1.0)


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    build_kpp1_gatehouse_shell(os.path.join(OUT_DIR, "kpp1_gatehouse_shell.glb"))
    build_kpp1_boom_pedestal(os.path.join(OUT_DIR, "kpp1_boom_pedestal.glb"))
    build_kpp1_boom_arm(os.path.join(OUT_DIR, "kpp1_boom_arm.glb"))
    build_kpp1_booth_console(os.path.join(OUT_DIR, "kpp1_booth_console.glb"))
    build_peaceful_atom_stele(os.path.join(OUT_DIR, "peaceful_atom_stele.glb"))
    build_soviet_dosimetry_billboard(os.path.join(OUT_DIR, "soviet_dosimetry_billboard.glb"))
    build_soviet_zil131_shift_truck(os.path.join(OUT_DIR, "soviet_zil131_shift_truck.glb"))
    build_exterior_floodlight_mast(os.path.join(OUT_DIR, "exterior_floodlight_mast.glb"))
    build_exterior_steam_pipe_bridge(os.path.join(OUT_DIR, "exterior_steam_pipe_bridge.glb"))
    print("[FORGE_M2_OK] All 9 Milestone 2 GLB assemblies forged & verified cleanly!")


if __name__ == "__main__":
    main()
