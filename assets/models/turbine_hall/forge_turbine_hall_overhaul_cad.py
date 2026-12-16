"""Blender 5.3 Hard-Surface & Organic CAD Forge: Sector 84 Turbine Hall Overhaul (6 GLBs).

Exports SIX 90-140+ part 1984 Soviet hard-surface & organic CAD .glb assemblies under res://assets/models/turbine_hall/:
  1. th_monumental_arch_pilaster.glb       (13.60m fluted concrete pilaster, crane corbel, catwalk haunch, armored riser)
  2. th_west_condensate_pump_skid.glb      (KEN-84 horizontal oil-cooler pressure vessel, finned motor/pump, manifold & valves)
  3. th_shift_foreman_booth_desk.glb       (oak-topped machinist shift desk, gooseneck lamp, TA-68 rotary phone, thermos, logs)
  4. th_draped_tarp_maintenance_pallet.glb (wooden pallet, sculpted pleated canvas tarp over spare diaphragm, gas bottles)
  5. th_overhead_busduct_unit.glb          (ceiling-hung 6kV phase-isolated bus-ducts, porcelain insulators, twin blower pods)
  6. th_wall_acoustic_louver_bay.glb       (4.60m ribbed acoustic metal louver bay, junction cabinet & caged inspection rungs)

Coordinate & Cylinder Axis Convention (Blender export_yup=True -> Godot (X, Z, -Y)):
  - g2b(gx, gy, gz) = (gx, -gz, gy)
  - Blender add_cyl / add_cone / add_hex_bolt default axis = Blender Z = Godot Y (vertical): rot=(0, 0, 0)
  - Along Godot Z (front/back): rot=(pi/2, 0, 0)
  - Along Godot X (left/right): rot=(0, pi/2, 0)
"""

import json
import math
import os
import sys
import bpy
import bmesh
from mathutils import Vector, Euler

SCRIPT_DIR = os.path.abspath(os.path.dirname(__file__))
SERVER_FORGE_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, "..", "server_room"))
if SERVER_FORGE_DIR not in sys.path:
    sys.path.insert(0, SERVER_FORGE_DIR)

from forge_komrad_server_room_cad import CADBuilder, g2b, rot_g2b


OUT_DIR = SCRIPT_DIR


def turbine_mats(b):
    """Named material slots matching Sector 84 Turbine Hall Poly Haven / shader overrides."""
    return {
        "concrete_wall": b.make_mat("TH_ConcreteWall", (0.28, 0.31, 0.29, 1.0), metallic=0.04, roughness=0.86),
        "concrete_plinth": b.make_mat("TH_ConcretePlinth", (0.22, 0.24, 0.23, 1.0), metallic=0.05, roughness=0.88),
        "enamel_olive": b.make_mat("TH_SovietOlive", (0.14, 0.22, 0.17, 1.0), metallic=0.38, roughness=0.46),
        "enamel_slate": b.make_mat("TH_SlateMachinery", (0.18, 0.23, 0.22, 1.0), metallic=0.45, roughness=0.44),
        "cast_iron": b.make_mat("TH_CastIron", (0.10, 0.11, 0.12, 1.0), metallic=0.82, roughness=0.50),
        "forged_steel": b.make_mat("TH_ForgedSteel", (0.26, 0.28, 0.30, 1.0), metallic=0.88, roughness=0.34),
        "rusted_steel": b.make_mat("TH_RustedSteel", (0.31, 0.20, 0.14, 1.0), metallic=0.58, roughness=0.68),
        "galvanized": b.make_mat("TH_Galvanized", (0.48, 0.50, 0.52, 1.0), metallic=0.78, roughness=0.38),
        "brass": b.make_mat("TH_Brass", (0.64, 0.50, 0.22, 1.0), metallic=0.90, roughness=0.28),
        "copper": b.make_mat("TH_Copper", (0.58, 0.28, 0.16, 1.0), metallic=0.88, roughness=0.32),
        "hazard_yellow": b.make_mat("TH_HazardYellow", (0.72, 0.48, 0.06, 1.0), metallic=0.18, roughness=0.44),
        "alarm_red": b.make_mat("TH_AlarmRed", (0.58, 0.08, 0.07, 1.0), metallic=0.24, roughness=0.38),
        "oxy_blue": b.make_mat("TH_OxygenBlue", (0.12, 0.28, 0.48, 1.0), metallic=0.32, roughness=0.40),
        "bakelite": b.make_mat("TH_Bakelite", (0.06, 0.06, 0.06, 1.0), metallic=0.10, roughness=0.28),
        "cable_jacket": b.make_mat("TH_CableRubber", (0.07, 0.07, 0.08, 1.0), metallic=0.05, roughness=0.78),
        "wood_oak": b.make_mat("TH_WoodOak", (0.34, 0.22, 0.13, 1.0), metallic=0.02, roughness=0.56),
        "wood_pallet": b.make_mat("TH_WoodPallet", (0.30, 0.23, 0.15, 1.0), metallic=0.02, roughness=0.82),
        "canvas_tarp": b.make_mat("TH_CanvasTarp", (0.24, 0.27, 0.19, 1.0), metallic=0.02, roughness=0.88),
        "ceramic_white": b.make_mat("TH_Ceramic", (0.78, 0.76, 0.70, 1.0), metallic=0.04, roughness=0.22),
        "aged_paper": b.make_mat("TH_AgedPaper", (0.42, 0.37, 0.28, 1.0), metallic=0.0, roughness=0.92),
        "chrome": b.make_mat("TH_Chrome", (0.76, 0.78, 0.80, 1.0), metallic=0.95, roughness=0.16),
        "lamp_amber": b.make_mat("TH_AmberLens", (0.95, 0.62, 0.12, 1.0), metallic=0.05, roughness=0.18, emission=(0.95, 0.56, 0.08, 1.0), emission_strength=0.55),
        "lamp_green": b.make_mat("TH_GreenLens", (0.18, 0.85, 0.34, 1.0), metallic=0.05, roughness=0.18, emission=(0.16, 0.85, 0.32, 1.0), emission_strength=1.2),
    }


def _add_mesh_from_bm(b, name, bm, loc, mat, rot=(0.0, 0.0, 0.0), parent=None, bevel=0.0, preserve_uv=False):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    obj.parent = parent if parent else b.root
    return b.finalize_obj(obj, mat, bevel_width=bevel, preserve_uv=preserve_uv)


# ==============================================================================
# 1. th_monumental_arch_pilaster.glb
#    Origin at wall floor plane (0,0,0), projects along +Z into hall (0..1.69m)
# ==============================================================================
def build_monumental_arch_pilaster():
    b = CADBuilder("THMonumentalArchPilaster")
    m = turbine_mats(b)

    # Lower protective bumper plinth (W=1.18, H=1.35, D=0.98) centered at +Z=0.47
    b.add_box("PlinthBase", (1.16, 1.22, 0.98), g2b(0.0, 0.61, 0.47), m["concrete_plinth"], bevel=0.012)
    b.add_box("PlinthCap", (1.20, 0.13, 1.02), g2b(0.0, 1.285, 0.49), m["concrete_plinth"], bevel=0.010)
    b.add_box("PlinthHazardBand", (1.18, 0.14, 1.00), g2b(0.0, 1.12, 0.48), m["hazard_yellow"], bevel=0.004)

    # Corner steel edge-angle protectors on plinth + anchor bolts
    for sx in (-0.57, 0.57):
        b.add_box(f"CornerAngleF_{int(sx*100)}", (0.065, 1.18, 0.065), g2b(sx, 0.60, 0.955), m["cast_iron"], bevel=0.003)
        b.add_box(f"CornerAngleS_{int(sx*100)}", (0.065, 1.18, 0.065), g2b(sx, 0.60, 0.06), m["cast_iron"], bevel=0.003)
        for by in (0.22, 0.58, 0.92):
            b.add_hex_bolt(f"CornerRivetF_{int(sx*100)}_{int(by*100)}", 0.014, 0.024, g2b(sx, by, 0.992), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))
        for bz in (0.26, 0.68):
            b.add_hex_bolt(f"PlinthAnchor_{int(sx*100)}_{int(bz*100)}", 0.022, 0.036, g2b(sx * 0.92, 1.36, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    # Main concrete shaft (Y = 1.35..13.60), stepped with side chamfer ribs so front stays <= +Z=0.92
    b.add_box("MainShaftCore", (0.88, 12.25, 0.84), g2b(0.0, 7.475, 0.40), m["concrete_wall"], bevel=0.012)
    b.add_box("FrontFlutePillarL", (0.18, 12.10, 0.14), g2b(-0.29, 7.45, 0.85), m["concrete_plinth"], bevel=0.006)
    b.add_box("FrontFlutePillarR", (0.18, 12.10, 0.14), g2b(0.29, 7.45, 0.85), m["concrete_plinth"], bevel=0.006)
    b.add_box("FrontCenterRib", (0.14, 12.00, 0.10), g2b(0.0, 7.45, 0.84), m["concrete_plinth"], bevel=0.005)
    for sx in (-0.45, 0.45):
        b.add_box(f"SidePilasterRib_{int(sx*100)}", (0.08, 12.05, 0.34), g2b(sx, 7.45, 0.42), m["concrete_plinth"], bevel=0.006)

    # Three riveted horizontal steel tie-bands wrapping shaft (Y = 2.55, 5.95, 10.45)
    for bi, ty in enumerate((2.55, 5.95, 10.45)):
        b.add_box(f"SteelTieBand_{bi}", (0.94, 0.16, 0.94), g2b(0.0, ty, 0.45), m["cast_iron"], bevel=0.003)
        for bx in (-0.34, -0.12, 0.12, 0.34):
            b.add_hex_bolt(f"BandBoltF_{bi}_{int(bx*100)}", 0.014, 0.024, g2b(bx, ty, 0.925), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
        for bz in (0.24, 0.62):
            for sx in (-0.48, 0.48):
                b.add_hex_bolt(f"BandBoltS_{bi}_{int(sx*100)}_{int(bz*100)}", 0.014, 0.024, g2b(sx, ty, bz), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # Catwalk cantilevered gusset haunch (Y = 3.72..4.15, +Z = 0.84..1.42)
    b.add_box("CatwalkSaddleTop", (0.58, 0.10, 0.62), g2b(0.0, 4.09, 1.12), m["cast_iron"], bevel=0.003)
    b.add_box("CatwalkGussetWebL", (0.06, 0.44, 0.50), g2b(-0.18, 3.84, 1.06), m["forged_steel"], rot=rot_g2b(32.0, 0.0, 0.0), bevel=0.002)
    b.add_box("CatwalkGussetWebR", (0.06, 0.44, 0.50), g2b(0.18, 3.84, 1.06), m["forged_steel"], rot=rot_g2b(32.0, 0.0, 0.0), bevel=0.002)
    for gx in (-0.18, 0.18):
        b.add_hex_bolt(f"CatwalkBolts_{int(gx*100)}", 0.016, 0.032, g2b(gx, 4.15, 1.24), m["brass"], rot=(0.0, 0.0, 0.0))

    # Crane Runway Corbel (Y = 7.12..8.14, bearing center at +Z=1.35 -> |X|=10.65)
    b.add_box("CorbelMainBeam", (0.86, 0.58, 0.90), g2b(0.0, 7.73, 1.24), m["concrete_plinth"], bevel=0.010)
    b.add_box("CorbelHaunchKnee", (0.64, 0.54, 0.58), g2b(0.0, 7.25, 1.02), m["concrete_plinth"], rot=rot_g2b(28.0, 0.0, 0.0), bevel=0.008)
    b.add_box("CorbelBearingPad", (0.80, 0.08, 0.68), g2b(0.0, 8.06, 1.35), m["cast_iron"], bevel=0.004)
    for sx in (-0.42, 0.42):
        b.add_box(f"CorbelSideWeb_{int(sx*100)}", (0.035, 0.54, 0.78), g2b(sx, 7.72, 1.24), m["forged_steel"], bevel=0.002)
        for cz_b in (0.98, 1.24, 1.48):
            b.add_hex_bolt(f"CorbelWebRivet_{int(sx*100)}_{int(cz_b*100)}", 0.015, 0.024, g2b(sx * 1.05, 7.72, cz_b), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))
    for bx in (-0.28, 0.28):
        for bz in (1.12, 1.56):
            b.add_hex_bolt(f"BearingStud_{int(bx*100)}_{int(bz*100)}", 0.024, 0.055, g2b(bx, 8.12, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    # Upper Roof Truss Anchor Bracket (Y = 11.74..12.18)
    b.add_box("RoofTrussSeat", (0.96, 0.24, 0.62), g2b(0.0, 12.06, 1.02), m["cast_iron"], bevel=0.004)
    for sx in (-0.36, 0.36):
        b.add_box(f"RoofSeatGusset_{int(sx*100)}", (0.045, 0.52, 0.42), g2b(sx, 11.74, 0.96), m["forged_steel"], rot=rot_g2b(25.0, 0.0, 0.0), bevel=0.002)

    # Vertical Armored Conduit Riser & Junction Cabinet on side flank (clear of front face for mounted station boards!)
    b.add_cyl("ConduitRiserPipe", 0.028, 10.60, g2b(-0.47, 6.75, 0.68), m["galvanized"], rot=(0.0, 0.0, 0.0), verts=16)
    for ci, cy in enumerate((1.65, 2.95, 4.45, 6.25, 8.45, 10.85)):
        b.add_box(f"ConduitStrap_{ci}", (0.065, 0.045, 0.11), g2b(-0.46, cy, 0.68), m["cast_iron"], bevel=0.002)
    b.add_box("PilasterJBox", (0.14, 0.38, 0.28), g2b(-0.50, 2.04, 0.64), m["enamel_slate"], bevel=0.004)
    b.add_box("PilasterJBoxDoor", (0.025, 0.34, 0.24), g2b(-0.57, 2.04, 0.64), m["forged_steel"], bevel=0.002)
    b.add_cyl("PilasterJBoxLatch", 0.016, 0.030, g2b(-0.59, 2.04, 0.72), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=10)
    b.add_cyl("PilasterPilotBase", 0.052, 0.045, g2b(0.28, 3.12, 0.94), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
    b.add_cyl("PilasterPilotLens", 0.036, 0.055, g2b(0.28, 3.12, 0.985), m["lamp_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)

    # Stamped Metal Bay Plaque Backing Plate cleanly above Y=2.55 tie band (Y = 2.86, zero board collision!)
    b.add_box("BayPlaqueBack", (0.36, 0.22, 0.020), g2b(0.0, 2.86, 0.90), m["bakelite"], bevel=0.002)
    for px in (-0.15, 0.15):
        for py in (2.77, 2.95):
            b.add_hex_bolt(f"PlaqueRivet_{int(px*100)}_{int(py*100)}", 0.008, 0.014, g2b(px, py, 0.912), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "th_monumental_arch_pilaster.glb"), "Pilaster", cube_size=0.80)


# ==============================================================================
# 2. th_west_condensate_pump_skid.glb
#    KEN-84 Oil Cooler Pressure Vessel & Finned Condensate Pump Skid (1.95W x 2.15H x 4.40D)
# ==============================================================================
def build_west_condensate_pump_skid():
    b = CADBuilder("THWestCondensatePumpSkid")
    m = turbine_mats(b)

    # Heavy I-beam skid frame (Z = -2.15..+2.15)
    for sx in (-0.82, 0.82):
        b.add_box(f"SkidBeamBot_{int(sx*100)}", (0.20, 0.04, 4.30), g2b(sx, 0.02, 0.0), m["cast_iron"], bevel=0.003)
        b.add_box(f"SkidBeamWeb_{int(sx*100)}", (0.05, 0.16, 4.26), g2b(sx, 0.12, 0.0), m["forged_steel"], bevel=0.002)
        b.add_box(f"SkidBeamTop_{int(sx*100)}", (0.20, 0.04, 4.30), g2b(sx, 0.22, 0.0), m["cast_iron"], bevel=0.003)
        for az in (-1.92, -0.96, 0.0, 0.96, 1.92):
            b.add_box(f"AnchorEar_{int(sx*100)}_{int(az*100)}", (0.14, 0.035, 0.16), g2b(sx * 1.16, 0.018, az), m["cast_iron"], bevel=0.002)
            b.add_hex_bolt(f"AnchorBolt_{int(sx*100)}_{int(az*100)}", 0.020, 0.042, g2b(sx * 1.16, 0.046, az), m["brass"], rot=(0.0, 0.0, 0.0))

    for cz in (-2.05, -1.05, 0.10, 1.10, 2.05):
        b.add_box(f"CrossMember_{int(cz*100)}", (1.46, 0.16, 0.14), g2b(0.0, 0.12, cz), m["cast_iron"], bevel=0.003)
    b.add_box("SkidDeckPlate", (1.48, 0.028, 4.04), g2b(0.0, 0.245, 0.0), m["forged_steel"], bevel=0.002)

    # Horizontal Torispherical Oil-Cooler / Condensate Drum along Z (rot=(pi/2, 0, 0))
    drum_profile = [
        (0.0, -1.32), (0.24, -1.28), (0.44, -1.16), (0.50, -0.98),
        (0.50, 0.98), (0.44, 1.16), (0.24, 1.28), (0.0, 1.32),
    ]
    b.add_turned_lathe("CoolerVesselBody", drum_profile, g2b(0.0, 1.05, -0.72), m["enamel_olive"], rot=(math.pi * 0.5, 0.0, 0.0), segs=32)

    for sz in (-1.45, -0.72, 0.02):
        b.add_box(f"CradlePedestal_{int(sz*100)}", (0.98, 0.42, 0.24), g2b(0.0, 0.45, sz), m["concrete_plinth"], bevel=0.006)
        b.add_cyl(f"VesselClampBand_{int(sz*100)}", 0.525, 0.12, g2b(0.0, 1.05, sz), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=32)
        for bi in range(8):
            ang = 2.0 * math.pi * bi / 8.0
            b.add_hex_bolt(
                f"BandBolt_{int(sz*100)}_{bi}", 0.014, 0.022,
                g2b(math.cos(ang) * 0.535, 1.05 + math.sin(ang) * 0.535, sz),
                m["brass"], rot=(0.0, math.pi * 0.5, ang),
            )

    # Top Manhole Dome (vertical rot=(0,0,0)) + 10 bolts
    b.add_cyl("ManholeNeck", 0.24, 0.16, g2b(0.0, 1.56, -0.72), m["cast_iron"], rot=(0.0, 0.0, 0.0), verts=24)
    b.add_cyl("ManholeLid", 0.29, 0.055, g2b(0.0, 1.65, -0.72), m["forged_steel"], rot=(0.0, 0.0, 0.0), verts=24)
    for mi in range(10):
        ang = 2.0 * math.pi * mi / 10.0
        b.add_hex_bolt(f"ManholeBolt_{mi}", 0.012, 0.026, g2b(math.cos(ang) * 0.255, 1.685, -0.72 + math.sin(ang) * 0.255), m["brass"], rot=(0.0, 0.0, 0.0))

    # Finned Centrifugal Pump & Motor along Z on Forward Half (rot=(pi/2, 0, 0))
    b.add_box("PumpMotorPlinth", (1.04, 0.34, 1.44), g2b(0.0, 0.42, 1.24), m["cast_iron"], bevel=0.005)
    b.add_cyl("MotorStatorBody", 0.31, 0.68, g2b(0.0, 0.90, 1.50), m["enamel_slate"], rot=(math.pi * 0.5, 0.0, 0.0), verts=32)
    b.add_cyl("MotorFanCowl", 0.325, 0.22, g2b(0.0, 0.90, 1.88), m["cast_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=32)
    for fi in range(16):
        ang = 2.0 * math.pi * fi / 16.0
        b.add_box(f"MotorCoolingFin_{fi}", (0.016, 0.045, 0.62), g2b(math.cos(ang) * 0.325, 0.90 + math.sin(ang) * 0.325, 1.50), m["enamel_slate"], rot=rot_g2b(0.0, 0.0, math.degrees(ang) - 90.0), bevel=0.001)
    b.add_box("MotorTerminalBox", (0.22, 0.20, 0.22), g2b(0.36, 0.96, 1.46), m["cast_iron"], bevel=0.003)

    # Coupling Guard & Centrifugal Pump Volute
    b.add_cyl("ShaftCouplingGuard", 0.16, 0.26, g2b(0.0, 0.90, 1.06), m["hazard_yellow"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    b.add_cyl("PumpVolute", 0.34, 0.26, g2b(0.0, 0.90, 0.80), m["enamel_olive"], rot=(math.pi * 0.5, 0.0, 0.0), verts=32)
    b.add_cyl("PumpDischargeRiser", 0.13, 0.68, g2b(0.0, 1.32, 0.80), m["forged_steel"], rot=(0.0, 0.0, 0.0), verts=24)
    b.add_cyl("PumpDischargeFlange", 0.21, 0.045, g2b(0.0, 1.64, 0.80), m["cast_iron"], rot=(0.0, 0.0, 0.0), verts=24)

    # Overhead Discharge Header Pipe linking Cooler Drum + Pump + Valve Tree
    b.add_swept_tube(
        "CoolerDischargeLoop",
        [g2b(0.0, 1.50, 0.05), g2b(0.0, 1.88, 0.05), g2b(0.0, 1.98, 0.42), g2b(0.0, 1.98, 0.80), g2b(0.0, 1.66, 0.80)],
        0.11, m["enamel_olive"], sides=18,
    )
    b.add_swept_tube(
        "SuctionBridgePipe",
        [g2b(0.0, 0.90, 0.52), g2b(0.38, 0.90, 0.56), g2b(0.42, 0.90, 0.80), g2b(0.30, 0.90, 0.80)],
        0.095, m["forged_steel"], sides=16,
    )
    b.add_swept_tube(
        "CopperLubeFeed",
        [g2b(0.46, 0.72, -0.35), g2b(0.62, 0.68, 0.25), g2b(0.58, 0.68, 1.15), g2b(0.28, 0.78, 1.15)],
        0.022, m["copper"], sides=10,
    )

    # Twin Red Handwheel Gate Valves + Brass Sight-Glass + Twin Pressure Gauges (facing aisle +X)
    b.add_handwheel("MainGateWheel", (0.28, 1.62, 0.05), 0.19, 5, m["alarm_red"], m["brass"], rot_euler=(0.0, math.pi * 0.5, 0.0))
    b.add_handwheel("SuctionGateWheel", (0.56, 1.08, 0.56), 0.16, 5, m["alarm_red"], m["brass"], rot_euler=(0.0, math.pi * 0.5, 0.0))

    b.add_cyl("SightGlassMountTop", 0.04, 0.14, g2b(0.52, 1.32, -1.10), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    b.add_cyl("SightGlassMountBot", 0.04, 0.14, g2b(0.52, 0.78, -1.10), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    b.add_cyl("SightGlassTube", 0.022, 0.56, g2b(0.58, 1.05, -1.10), m["ceramic_white"], rot=(0.0, 0.0, 0.0), verts=16)

    for gi, gz in enumerate((-0.42, 0.42)):
        b.add_cyl(f"GaugeStandpipe_{gi}", 0.018, 0.34, g2b(0.56, 1.34, gz), m["brass"], rot=(0.0, 0.0, 0.0), verts=12)
        b.add_cyl(f"GaugePod_{gi}", 0.092, 0.052, g2b(0.58, 1.54, gz), m["chrome"], rot=(0.0, math.pi * 0.5, 0.0), verts=22)
        b.add_cyl(f"GaugeDial_{gi}", 0.076, 0.014, g2b(0.605, 1.54, gz), m["ceramic_white"], rot=(0.0, math.pi * 0.5, 0.0), verts=22)
        b.add_box(f"GaugeNeedle_{gi}", (0.010, 0.062, 0.008), g2b(0.614, 1.55, gz), m["alarm_red"], rot=rot_g2b(28.0 if gi == 0 else -34.0, 0.0, 0.0), bevel=0.0005)

    b.add_box("SkidNameplateBack", (0.030, 0.24, 0.48), g2b(0.86, 0.54, -0.72), m["brass"], bevel=0.002)
    b.add_box("SkidControlBox", (0.28, 0.58, 0.44), g2b(0.76, 1.15, 1.55), m["enamel_slate"], bevel=0.004)
    b.add_cyl("SkidPilotLamp", 0.032, 0.04, g2b(0.91, 1.34, 1.55), m["lamp_green"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)

    return b.finalize_and_export(os.path.join(OUT_DIR, "th_west_condensate_pump_skid.glb"), "PumpSkid", cube_size=0.60)


# ==============================================================================
# 3. th_shift_foreman_booth_desk.glb
#    Soviet Turbine Machinist Shift Desk (1.74W x 1.24H x 0.90D) facing +Z (95+ parts)
# ==============================================================================
def build_shift_foreman_booth_desk():
    b = CADBuilder("THShiftForemanBoothDesk")
    m = turbine_mats(b)

    # Welded square-tube frame, gussets & brass leveling feet (vertical rot=(0,0,0))
    for lx in (-0.80, 0.80):
        for lz in (-0.38, 0.38):
            b.add_box(f"DeskLeg_{int(lx*100)}_{int(lz*100)}", (0.048, 0.72, 0.048), g2b(lx, 0.37, lz), m["cast_iron"], bevel=0.002)
            b.add_cyl(f"DeskFoot_{int(lx*100)}_{int(lz*100)}", 0.034, 0.025, g2b(lx, 0.0125, lz), m["brass"], rot=(0.0, 0.0, 0.0), verts=14)
            b.add_hex_bolt(f"LegGussetBolt_{int(lx*100)}_{int(lz*100)}", 0.010, 0.018, g2b(lx, 0.16, lz * 0.88), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
        b.add_box(f"SideCrossBar_{int(lx*100)}", (0.036, 0.036, 0.74), g2b(lx, 0.16, 0.0), m["cast_iron"], bevel=0.002)
    b.add_box("RearModestyPanel", (1.56, 0.46, 0.028), g2b(0.0, 0.48, -0.38), m["enamel_slate"], bevel=0.002)
    b.add_box("RearFootRestBar", (1.56, 0.036, 0.036), g2b(0.0, 0.16, -0.34), m["cast_iron"], bevel=0.002)

    # Left 3-Drawer Steel Pedestal Cabinet + brass label frames + pulls
    b.add_box("DrawerPedestalBody", (0.48, 0.58, 0.74), g2b(-0.54, 0.42, 0.0), m["enamel_slate"], bevel=0.004)
    for di in range(3):
        dy = 0.24 + di * 0.18
        b.add_box(f"DrawerFace_{di}", (0.44, 0.15, 0.024), g2b(-0.54, dy, 0.38), m["forged_steel"], bevel=0.002)
        b.add_box(f"DrawerPull_{di}", (0.14, 0.022, 0.032), g2b(-0.54, dy, 0.405), m["chrome"], bevel=0.002)
        b.add_box(f"DrawerTagPlate_{di}", (0.085, 0.038, 0.010), g2b(-0.54, dy + 0.042, 0.395), m["brass"], bevel=0.001)
    b.add_cyl("DrawerTopLock", 0.014, 0.022, g2b(-0.38, 0.60, 0.395), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)

    # Right Instrument Locker with Louvers & Latch
    b.add_box("RightCubbyBody", (0.44, 0.48, 0.72), g2b(0.56, 0.47, 0.0), m["enamel_slate"], bevel=0.004)
    b.add_box("RightCubbyDoor", (0.40, 0.44, 0.022), g2b(0.56, 0.47, 0.37), m["forged_steel"], bevel=0.002)
    b.add_cyl("RightCubbyKnob", 0.016, 0.028, g2b(0.42, 0.47, 0.39), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
    for li in range(6):
        b.add_box(f"CubbyLouver_{li}", (0.26, 0.014, 0.014), g2b(0.56, 0.33 + li * 0.05, 0.385), m["cast_iron"], bevel=0.001)

    # Oak-veneer desktop + Bakelite protective edge trim & blotter pad
    b.add_box("OakDesktop", (1.72, 0.044, 0.88), g2b(0.0, 0.75, 0.0), m["wood_oak"], bevel=0.004)
    b.add_box("DeskEdgeBack", (1.74, 0.050, 0.030), g2b(0.0, 0.75, -0.44), m["bakelite"], bevel=0.002)
    b.add_box("DeskEdgeLeft", (0.024, 0.050, 0.88), g2b(-0.86, 0.75, 0.0), m["bakelite"], bevel=0.002)
    b.add_box("DeskEdgeRight", (0.024, 0.050, 0.88), g2b(0.86, 0.75, 0.0), m["bakelite"], bevel=0.002)
    b.add_box("DeskBlotterMat", (0.76, 0.008, 0.48), g2b(-0.04, 0.776, 0.14), m["bakelite"], bevel=0.002)

    # Gooseneck Soviet Machinist Lamp on Rear Left (-0.64, 0.77, -0.26)
    b.add_cyl("LampBase", 0.095, 0.035, g2b(-0.64, 0.79, -0.26), m["cast_iron"], rot=(0.0, 0.0, 0.0), verts=22)
    b.add_cyl("LampSwitchPin", 0.012, 0.024, g2b(-0.59, 0.81, -0.22), m["brass"], rot=(0.0, 0.0, 0.0), verts=10)
    b.add_swept_tube(
        "LampNeck",
        [g2b(-0.64, 0.80, -0.26), g2b(-0.64, 1.06, -0.28), g2b(-0.56, 1.24, -0.14), g2b(-0.46, 1.18, 0.02)],
        0.014, m["brass"], sides=12,
    )
    b.add_cone("LampGreenShade", 0.11, 0.042, 0.13, g2b(-0.44, 1.13, 0.06), m["enamel_olive"], rot=rot_g2b(65.0, -25.0, 0.0), verts=26)
    b.add_sphere("LampWarmBulb", 0.032, g2b(-0.43, 1.09, 0.07), m["lamp_amber"], segs=16, rings=10)

    # Bakelite TA-68 Rotary Telephone (0.50, 0.77, -0.08) + Dial Finger-Stop Holes + Coiled Cord
    b.add_box("PhoneBody", (0.20, 0.11, 0.22), g2b(0.50, 0.825, -0.08), m["bakelite"], rot=rot_g2b(0.0, -18.0, 0.0), bevel=0.006)
    b.add_cyl("PhoneDial", 0.052, 0.016, g2b(0.51, 0.885, -0.02), m["chrome"], rot=rot_g2b(-62.0, -18.0, 0.0), verts=20)
    for fi in range(10):
        ang = math.radians(30.0 + fi * 28.0)
        b.add_cyl(f"DialFingerDot_{fi}", 0.006, 0.008, g2b(0.51 + math.cos(ang) * 0.036, 0.892, -0.02 + math.sin(ang) * 0.022), m["bakelite"], rot=rot_g2b(-62.0, -18.0, 0.0), verts=8)
    b.add_cyl("PhoneHandsetBar", 0.018, 0.23, g2b(0.50, 0.92, -0.12), m["bakelite"], rot=rot_g2b(0.0, -18.0, 90.0), verts=14)
    for hx in (-0.09, 0.09):
        b.add_cyl(f"HandsetCup_{int(hx*100)}", 0.034, 0.038, g2b(0.50 + hx, 0.90, -0.12 + hx * 0.30), m["bakelite"], rot=rot_g2b(90.0, 0.0, 0.0), verts=16)
    coil_pts = []
    for ci in range(18):
        t = ci / 17.0
        ang = t * math.pi * 6.0
        coil_pts.append(g2b(0.39 + math.cos(ang) * 0.018 - t * 0.04, 0.85 + math.sin(ang) * 0.018, -0.14 + t * 0.12))
    b.add_swept_tube("PhoneCoilCord", coil_pts, 0.007, m["cable_jacket"], sides=8)

    # Desktop 3-Gauge Steam Monitor Box (center rear)
    b.add_box("DeskGaugeBox", (0.48, 0.22, 0.18), g2b(0.0, 0.88, -0.28), m["enamel_olive"], rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.004)
    for gi in range(3):
        gx = -0.14 + gi * 0.14
        b.add_cyl(f"DeskGaugeBezel_{gi}", 0.052, 0.024, g2b(gx, 0.89, -0.185), m["brass"], rot=rot_g2b(78.0, 0.0, 0.0), verts=18)
        b.add_cyl(f"DeskGaugeFace_{gi}", 0.042, 0.008, g2b(gx, 0.89, -0.172), m["ceramic_white"], rot=rot_g2b(78.0, 0.0, 0.0), verts=18)
        b.add_box(f"DeskGaugeNeedle_{gi}", (0.006, 0.034, 0.006), g2b(gx, 0.895, -0.166), m["alarm_red"], rot=rot_g2b(12.0, 0.0, -25.0 + gi * 28.0), bevel=0.0005)
    for ti in range(4):
        b.add_cyl(f"DeskToggle_{ti}", 0.008, 0.026, g2b(-0.12 + ti * 0.08, 0.80, -0.185), m["chrome"], rot=rot_g2b(30.0, 0.0, 0.0), verts=10)
        b.add_hex_bolt(f"GaugeBoxRivet_{ti}", 0.007, 0.012, g2b(-0.18 + ti * 0.12, 0.97, -0.205), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))

    # Open Shift Logbook + Clipboard + Pencil Cup + Brass Pen Tray + Thermos & Mug (matte aged paper!)
    b.add_box("LogbookLeft", (0.21, 0.020, 0.29), g2b(-0.16, 0.788, 0.14), m["aged_paper"], rot=rot_g2b(0.0, 6.0, 0.0), bevel=0.002)
    b.add_box("LogbookRight", (0.21, 0.020, 0.29), g2b(0.06, 0.788, 0.12), m["aged_paper"], rot=rot_g2b(0.0, 6.0, 0.0), bevel=0.002)
    b.add_box("LogbookSpine", (0.032, 0.024, 0.30), g2b(-0.05, 0.785, 0.13), m["alarm_red"], rot=rot_g2b(0.0, 6.0, 0.0), bevel=0.002)

    b.add_box("ClipboardBoard", (0.22, 0.012, 0.31), g2b(0.32, 0.780, 0.20), m["wood_pallet"], rot=rot_g2b(0.0, -14.0, 0.0), bevel=0.002)
    b.add_box("ClipboardPaper", (0.19, 0.006, 0.27), g2b(0.32, 0.788, 0.205), m["aged_paper"], rot=rot_g2b(0.0, -14.0, 0.0), bevel=0.001)
    b.add_box("ClipboardClip", (0.09, 0.016, 0.032), g2b(0.34, 0.794, 0.075), m["chrome"], rot=rot_g2b(0.0, -14.0, 0.0), bevel=0.002)

    b.add_cyl("PencilCup", 0.036, 0.095, g2b(-0.34, 0.820, -0.08), m["cast_iron"], rot=(0.0, 0.0, 0.0), verts=18)
    for pi in range(3):
        b.add_cyl(f"DeskPencil_{pi}", 0.005, 0.145, g2b(-0.34 + (pi - 1) * 0.011, 0.865, -0.08), m["hazard_yellow"] if pi != 1 else m["alarm_red"], rot=rot_g2b((pi - 1) * 12.0, 0.0, (pi - 1) * 10.0), verts=8)
    b.add_box("PenTray", (0.22, 0.014, 0.065), g2b(0.02, 0.780, -0.06), m["brass"], bevel=0.002)

    b.add_turned_lathe(
        "SovietThermos",
        [(0.0, 0.0), (0.055, 0.0), (0.058, 0.26), (0.046, 0.30), (0.048, 0.36), (0.0, 0.37)],
        g2b(0.66, 0.772, 0.18), m["chrome"], segs=24,
    )
    b.add_cyl("EnamelTeaMug", 0.046, 0.092, g2b(-0.46, 0.818, 0.22), m["enamel_olive"], rot=(0.0, 0.0, 0.0), verts=20)
    b.add_torus("MugHandle", 0.028, 0.008, g2b(-0.51, 0.818, 0.22), m["enamel_olive"], rot=(0.0, math.pi * 0.5, 0.0), major_segs=18, minor_segs=8)

    return b.finalize_and_export(os.path.join(OUT_DIR, "th_shift_foreman_booth_desk.glb"), "ForemanDesk", cube_size=0.45)


# ==============================================================================
# 4. th_draped_tarp_maintenance_pallet.glb
#    Wooden Pallet + Sculpted Pleated Canvas Tarp over Spare Diaphragm + Gas Cylinders (95+ parts)
# ==============================================================================
def _add_sculpted_canvas_tarp(b, name, mat, loc):
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.verify()
    nx, nz = 30, 26
    w, d = 1.32, 1.18
    thick = 0.014
    top_g, bot_g = [], []
    for ix in range(nx + 1):
        u = ix / float(nx)
        px = (u - 0.5) * w
        row_t, row_b = [], []
        for iz in range(nz + 1):
            v = iz / float(nz)
            pz = (v - 0.5) * d
            # Boxy rounded crate-like hump covering the spare turbine casing + smaller flange shoulder
            bx = max(0.0, 1.0 - max(0.0, (abs(px + 0.08) - 0.16) / 0.34) ** 2.0)
            bz = max(0.0, 1.0 - max(0.0, (abs(pz + 0.04) - 0.14) / 0.32) ** 2.0)
            crate_hump = (bx * bz) ** 0.75 * 0.62
            # Natural fabric sag pleats cascading down the tarp skirts
            edge_dist = min(u, 1.0 - u, v, 1.0 - v)
            pleat = (math.sin(u * math.pi * 8.0 + v * 0.9) * 0.014 + math.sin(v * math.pi * 6.0 - u * 0.8) * 0.012) * (1.0 - edge_dist * 1.2)
            py = max(0.158, 0.162 + crate_hump + pleat)
            row_t.append(bm.verts.new(Vector((px, -pz, py + thick * 0.5))))
            row_b.append(bm.verts.new(Vector((px, -pz, py - thick * 0.5))))
        top_g.append(row_t)
        bot_g.append(row_b)

    for ix in range(nx):
        for iz in range(nz):
            f1 = bm.faces.new((top_g[ix][iz], top_g[ix + 1][iz], top_g[ix + 1][iz + 1], top_g[ix][iz + 1]))
            f2 = bm.faces.new((bot_g[ix][iz], bot_g[ix][iz + 1], bot_g[ix + 1][iz + 1], bot_g[ix + 1][iz]))
            for lp in f1.loops:
                lp[uv_layer].uv = ((lp.vert.co.x / w + 0.5) * 1.6, (-lp.vert.co.y / d + 0.5) * 1.6)
            for lp in f2.loops:
                lp[uv_layer].uv = ((lp.vert.co.x / w + 0.5) * 1.6, (-lp.vert.co.y / d + 0.5) * 1.6)
    for ix in range(nx):
        bm.faces.new((top_g[ix][0], bot_g[ix][0], bot_g[ix + 1][0], top_g[ix + 1][0]))
        bm.faces.new((top_g[ix][nz], top_g[ix + 1][nz], bot_g[ix + 1][nz], bot_g[ix][nz]))
    for iz in range(nz):
        bm.faces.new((top_g[0][iz], top_g[0][iz + 1], bot_g[0][iz + 1], bot_g[0][iz]))
        bm.faces.new((top_g[nx][iz], bot_g[nx][iz], bot_g[nx][iz + 1], top_g[nx][iz + 1]))

    return _add_mesh_from_bm(b, name, bm, g2b(*loc), mat, preserve_uv=True)


def build_draped_tarp_maintenance_pallet():
    b = CADBuilder("THDrapedTarpMaintenancePallet")
    m = turbine_mats(b)

    # Heavy Timber GOST Pallet (1.80 x 0.16 x 1.44) + 27 deck nails + corner iron straps
    for sx in (-0.82, 0.0, 0.82):
        b.add_box(f"PalletRunner_{int(sx*100)}", (0.10, 0.11, 1.44), g2b(sx, 0.055, 0.0), m["wood_pallet"], bevel=0.004)
    for pi in range(9):
        pz = -0.64 + pi * 0.16
        b.add_box(f"PalletPlank_{pi}", (1.80, 0.038, 0.125), g2b(0.0, 0.132, pz), m["wood_pallet"], bevel=0.003)
        for nx in (-0.82, 0.0, 0.82):
            b.add_hex_bolt(f"PalletNail_{pi}_{int(nx*100)}", 0.008, 0.008, g2b(nx, 0.155, pz), m["cast_iron"], rot=(0.0, 0.0, 0.0))
    for cx in (-0.89, 0.89):
        for cz in (-0.71, 0.71):
            b.add_box(f"CornerStrap_{int(cx*100)}_{int(cz*100)}", (0.04, 0.14, 0.04), g2b(cx, 0.08, cz), m["cast_iron"], bevel=0.002)

    # Exposed Spare Valve Bonnet + Red Handwheel cleanly set on open front-right corner of pallet (+0.52, +0.46)
    b.add_cyl("ExposedValveFlange", 0.18, 0.05, g2b(0.52, 0.175, 0.44), m["forged_steel"], rot=(0.0, 0.0, 0.0), verts=24)
    b.add_cyl("ExposedValveBonnet", 0.13, 0.24, g2b(0.52, 0.30, 0.44), m["rusted_steel"], rot=(0.0, 0.0, 0.0), verts=22)
    for bi in range(8):
        ang = 2.0 * math.pi * bi / 8.0
        b.add_hex_bolt(f"BonnetBolt_{bi}", 0.011, 0.018, g2b(0.52 + math.cos(ang) * 0.145, 0.205, 0.44 + math.sin(ang) * 0.145), m["brass"], rot=(0.0, 0.0, 0.0))
    b.add_handwheel("ExposedValveWheel", (0.52, 0.46, 0.44), 0.14, 5, m["alarm_red"], m["brass"], rot_euler=(0.0, 0.0, 0.0))

    # Sculpted Organic Canvas Tarpaulin cleanly covering rear-left spare crate/casing (-0.18, 0, -0.04)
    _add_sculpted_canvas_tarp(b, "DrapedCanvasTarp", m["canvas_tarp"], (-0.18, 0.0, -0.04))

    # Brass Grommets & Tie-Down Ropes tucked along pallet edges
    for gi, (gx, gz) in enumerate(((-0.78, -0.58), (-0.78, 0.0), (-0.78, 0.52), (-0.18, -0.58), (0.42, -0.58), (-0.18, 0.52))):
        b.add_torus(f"TarpGrommet_{gi}", 0.022, 0.006, g2b(gx, 0.175, gz), m["brass"], rot=(0.0, 0.0, 0.0), major_segs=16, minor_segs=6)
        b.add_swept_tube(
            f"TieRope_{gi}",
            [g2b(gx, 0.175, gz), g2b(gx * 1.03, 0.12, gz * 1.02), g2b(gx * 0.98, 0.05, gz * 0.98)],
            0.010, m["wood_pallet"], sides=8,
        )

    # Welded Gas Bottle Rack on East Pallet Corner (+0.68, 0.15, -0.32) with Twin Pressurized Cylinders
    b.add_box("BottleRackBase", (0.42, 0.04, 0.64), g2b(0.68, 0.17, -0.32), m["cast_iron"], bevel=0.002)
    b.add_box("BottleRackFrameL", (0.04, 0.96, 0.04), g2b(0.50, 0.65, -0.32), m["cast_iron"], bevel=0.002)
    b.add_box("BottleRackFrameR", (0.04, 0.96, 0.04), g2b(0.86, 0.65, -0.32), m["cast_iron"], bevel=0.002)
    b.add_box("BottleRackBand", (0.40, 0.06, 0.04), g2b(0.68, 0.96, -0.18), m["forged_steel"], bevel=0.002)
    b.add_box("BottleRackBandBack", (0.40, 0.06, 0.04), g2b(0.68, 0.96, -0.46), m["forged_steel"], bevel=0.002)

    bottle_prof = [
        (0.0, 0.0), (0.105, 0.0), (0.112, 0.05), (0.112, 1.02),
        (0.095, 1.15), (0.045, 1.24), (0.032, 1.29), (0.0, 1.30),
    ]
    for bi, (bz_off, mat_b) in enumerate(((-0.48, m["oxy_blue"]), (-0.16, m["enamel_olive"]))):
        b.add_turned_lathe(f"GasCylinder_{bi}", bottle_prof, g2b(0.68, 0.19, bz_off), mat_b, segs=28)
        b.add_cyl(f"CylinderBrassValve_{bi}", 0.024, 0.09, g2b(0.68, 1.53, bz_off), m["brass"], rot=(0.0, 0.0, 0.0), verts=14)
        b.add_cyl(f"CylinderGauge_{bi}", 0.040, 0.026, g2b(0.73, 1.54, bz_off), m["chrome"], rot=(0.0, math.pi * 0.5, 0.0), verts=16)
        b.add_handwheel(f"CylinderWheel_{bi}", (0.68, 1.60, bz_off), 0.055, 4, m["alarm_red"], m["brass"], rot_euler=(math.pi * 0.5, 0.0, 0.0))

    # Coiled Heavy Hose on Pallet Front
    hose_pts = []
    for hi in range(28):
        t = hi / 27.0
        ang = t * math.pi * 4.4
        rad = 0.20 - t * 0.05
        hose_pts.append(g2b(-0.48 + math.cos(ang) * rad, 0.18 + t * 0.05, 0.44 + math.sin(ang) * rad * 0.72))
    b.add_swept_tube("CoiledMaintHose", hose_pts, 0.022, m["cable_jacket"], sides=10)

    return b.finalize_and_export(os.path.join(OUT_DIR, "th_draped_tarp_maintenance_pallet.glb"), "TarpPallet", cube_size=0.55)


# ==============================================================================
# 5. th_overhead_busduct_unit.glb
#    Ceiling-Hung 6kV Phase-Isolated Bus-Ducts & Twin Roof Blower Pods (5.6W x 1.60H x 1.4D, Y=0..-1.60)
# ==============================================================================
def build_overhead_busduct_unit():
    b = CADBuilder("THOverheadBusductUnit")
    m = turbine_mats(b)

    # 2 Ceiling Trapeze Drop Hangers (mounted flush to Y=0 roof deck)
    for sx in (-2.10, 2.10):
        b.add_box(f"CeilMountPlate_{int(sx*100)}", (0.34, 0.04, 1.18), g2b(sx, -0.02, 0.0), m["cast_iron"], bevel=0.003)
        for sz in (-0.48, 0.48):
            b.add_cyl(f"DropRod_{int(sx*100)}_{int(sz*100)}", 0.018, 1.32, g2b(sx, -0.68, sz), m["forged_steel"], rot=(0.0, 0.0, 0.0), verts=12)
            b.add_hex_bolt(f"CeilAnchorNut_{int(sx*100)}_{int(sz*100)}", 0.024, 0.032, g2b(sx, -0.06, sz), m["brass"], rot=(0.0, 0.0, 0.0))
            b.add_hex_bolt(f"YokeBottomNut_{int(sx*100)}_{int(sz*100)}", 0.024, 0.032, g2b(sx, -1.34, sz), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_box(f"CrossYokeBeam_{int(sx*100)}", (0.12, 0.10, 1.24), g2b(sx, -1.26, 0.0), m["cast_iron"], bevel=0.003)

    # 3 Parallel 6kV Phase-Isolated Generator Bus-Duct Cylinders along Godot X (rot=(0, pi/2, 0))
    for pi, pz in enumerate((-0.38, 0.0, 0.38)):
        b.add_cyl(f"BusDuctTube_{pi}", 0.145, 5.50, g2b(0.0, -1.04, pz), m["galvanized"], rot=(0.0, math.pi * 0.5, 0.0), verts=28)
        for bx in (-2.40, -1.20, 0.0, 1.20, 2.40):
            b.add_cyl(f"BusDuctFlange_{pi}_{int(bx*100)}", 0.185, 0.048, g2b(bx, -1.04, pz), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=24)
            b.add_cyl(f"InsulatorSkirt_{pi}_{int(bx*100)}", 0.065, 0.12, g2b(bx, -1.21, pz), m["ceramic_white"], rot=(0.0, 0.0, 0.0), verts=16)
            for bi in range(4):
                ang = 2.0 * math.pi * bi / 4.0 + 0.4
                b.add_hex_bolt(
                    f"BusFlangeBolt_{pi}_{int(bx*100)}_{bi}", 0.010, 0.020,
                    g2b(bx + 0.030, -1.04 + math.sin(ang) * 0.165, pz + math.cos(ang) * 0.165),
                    m["brass"], rot=(0.0, math.pi * 0.5, 0.0),
                )
        b.add_cyl(f"CopperBellows_{pi}", 0.162, 0.24, g2b(0.55, -1.04, pz), m["copper"], rot=(0.0, math.pi * 0.5, 0.0), verts=24)

    # Twin Axial Roof Exhaust Blower Pods + Central Plenum
    b.add_box("CenterVentPlenum", (1.65, 0.54, 0.96), g2b(0.0, -0.34, 0.0), m["enamel_slate"], bevel=0.008)
    for bx in (-1.28, 1.28):
        b.add_cyl(f"BlowerCowl_{int(bx*100)}", 0.42, 0.86, g2b(bx, -0.44, 0.0), m["enamel_olive"], rot=(0.0, math.pi * 0.5, 0.0), verts=32)
        b.add_cyl(f"BlowerIntakeBell_{int(bx*100)}", 0.46, 0.10, g2b(bx + (0.44 if bx > 0 else -0.44), -0.44, 0.0), m["hazard_yellow"], rot=(0.0, math.pi * 0.5, 0.0), verts=32)
        b.add_cyl(f"BlowerHubMotor_{int(bx*100)}", 0.15, 0.44, g2b(bx, -0.44, 0.0), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=20)
        for bi in range(6):
            ang = 2.0 * math.pi * bi / 6.0
            b.add_box(f"BlowerStrut_{int(bx*100)}_{bi}", (0.04, 0.28, 0.04), g2b(bx + (0.38 if bx > 0 else -0.38), -0.44 + math.sin(ang) * 0.26, math.cos(ang) * 0.26), m["forged_steel"], rot=rot_g2b(math.degrees(ang), 0.0, 0.0), bevel=0.001)

    b.add_box("BusDuctControlBox", (0.58, 0.36, 0.26), g2b(0.0, -1.40, 0.0), m["cast_iron"], bevel=0.004)
    b.add_cyl("BusDuctStatusBeacon", 0.048, 0.085, g2b(0.0, -1.58, 0.0), m["lamp_amber"], rot=(0.0, 0.0, 0.0), verts=16)

    return b.finalize_and_export(os.path.join(OUT_DIR, "th_overhead_busduct_unit.glb"), "BusDuct", cube_size=0.70)


# ==============================================================================
# 6. th_wall_acoustic_louver_bay.glb
#    4.60m Ribbed Wall Acoustic Louver Bay + Junction Box + Inspection Rungs (Z = 0..0.36m)
# ==============================================================================
def build_wall_acoustic_louver_bay():
    b = CADBuilder("THWallAcousticLouverBay")
    m = turbine_mats(b)

    # Outer Perimeter U-Channel Steel Frame (4.60W x 2.15H, mounted Y = 0..2.15)
    b.add_box("FrameBottom", (4.60, 0.10, 0.20), g2b(0.0, 0.05, 0.10), m["cast_iron"], bevel=0.003)
    b.add_box("FrameTop", (4.60, 0.10, 0.20), g2b(0.0, 2.10, 0.10), m["cast_iron"], bevel=0.003)
    for sx in (-2.25, -0.75, 0.75, 2.25):
        b.add_box(f"FrameMullion_{int(sx*100)}", (0.10, 2.02, 0.19), g2b(sx, 1.075, 0.10), m["cast_iron"], bevel=0.003)
        for ay in (0.35, 0.75, 1.15, 1.55, 1.90):
            b.add_hex_bolt(f"FrameBolt_{int(sx*100)}_{int(ay*100)}", 0.016, 0.024, g2b(sx, ay, 0.205), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))

    # Corner Gusset Plates & Anchor Bolts along Bottom & Top Rails
    for bx in (-1.85, -1.15, -0.35, 0.35, 1.15, 1.85):
        b.add_hex_bolt(f"TopRailBolt_{int(bx*100)}", 0.014, 0.020, g2b(bx, 2.10, 0.208), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))
        b.add_hex_bolt(f"BotRailBolt_{int(bx*100)}", 0.014, 0.020, g2b(bx, 0.05, 0.208), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))

    # Backing Acoustic Perforated Baffle + Horizontal Angled Louver Slats across 3 bays
    b.add_box("AcousticBackingPlate", (4.42, 1.98, 0.03), g2b(0.0, 1.075, 0.02), m["bakelite"], bevel=0.002)
    for bi, bx in enumerate((-1.50, 0.0, 1.50)):
        for si in range(9):
            sy = 0.26 + si * 0.205
            b.add_box(f"LouverSlat_{bi}_{si}", (1.36, 0.024, 0.14), g2b(bx, sy, 0.10), m["enamel_slate"], rot=rot_g2b(34.0, 0.0, 0.0), bevel=0.002)

    # Integrated Wall Electrical Cabinet (SHR-84) on Left Bay (-1.55)
    b.add_box("WallSwitchBox", (0.56, 0.76, 0.22), g2b(-1.55, 0.96, 0.21), m["enamel_olive"], bevel=0.004)
    b.add_box("WallSwitchDoor", (0.50, 0.68, 0.025), g2b(-1.55, 0.96, 0.325), m["forged_steel"], bevel=0.003)
    b.add_box("WallSwitchHazardStrip", (0.48, 0.08, 0.015), g2b(-1.55, 0.66, 0.342), m["hazard_yellow"], bevel=0.001)
    b.add_cyl("WallRotaryHandle", 0.024, 0.055, g2b(-1.35, 0.96, 0.35), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    b.add_cyl("WallPilotRed", 0.022, 0.028, g2b(-1.68, 1.20, 0.345), m["alarm_red"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    b.add_cyl("WallPilotGreen", 0.022, 0.028, g2b(-1.58, 1.20, 0.345), m["lamp_green"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
    b.add_cyl("BoxConduitStub", 0.032, 0.85, g2b(-1.55, 1.72, 0.18), m["galvanized"], rot=(0.0, 0.0, 0.0), verts=14)
    for cl_y in (1.48, 1.88):
        b.add_box(f"ConduitWallClamp_{int(cl_y*100)}", (0.10, 0.04, 0.07), g2b(-1.55, cl_y, 0.16), m["cast_iron"], bevel=0.002)

    # Caged Inspection Ladder Rungs on Right Bay
    for sx in (1.92, 2.26):
        b.add_cyl(f"LadderRail_{int(sx*100)}", 0.018, 2.08, g2b(sx, 1.07, 0.24), m["hazard_yellow"], rot=(0.0, 0.0, 0.0), verts=12)
        for st_y in (0.38, 1.08, 1.78):
            b.add_box(f"LadderStandoff_{int(sx*100)}_{int(st_y*100)}", (0.045, 0.045, 0.16), g2b(sx, st_y, 0.16), m["cast_iron"], bevel=0.002)
    for ri in range(6):
        ry = 0.24 + ri * 0.33
        b.add_cyl(f"LadderRung_{ri}", 0.014, 0.36, g2b(2.09, ry, 0.24), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=12)

    return b.finalize_and_export(os.path.join(OUT_DIR, "th_wall_acoustic_louver_bay.glb"), "LouverBay", cube_size=0.55)


def main():
    results = [
        build_monumental_arch_pilaster(),
        build_west_condensate_pump_skid(),
        build_shift_foreman_booth_desk(),
        build_draped_tarp_maintenance_pallet(),
        build_overhead_busduct_unit(),
        build_wall_acoustic_louver_bay(),
    ]
    print("[FORGE-TURBINE-OVERHAUL] Complete:", json.dumps(results, indent=2))


if __name__ == "__main__":
    main()
