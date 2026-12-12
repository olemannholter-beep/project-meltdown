"""Blender 5.3 Hard-Surface CAD Forge: RBMK-1000 Plant Exterior Architecture & Propaganda (Milestone 1B).

Generates 5 beveled, WeightedNormal, TriangulateNgons-verified GLBs (95-140+ parts each):
  1. rbmk_brutalist_facade_bay.glb       (4.60W x 16.00H x 1.15D ribbed precast bay, recessed windows, louvers, pipes)
  2. rbmk_exterior_catwalk_duct.glb      (14.0W x 6.50H x 2.80D cantilevered steel catwalk, insulated steam ducts, ladder)
  3. rbmk_rooftop_superstructure.glb     (16.0W x 7.50H x 6.50D penthouse, cyclone fans, Soviet propaganda truss scaffold)
  4. rbmk_soviet_monumental_medallion.glb(4.20W x 4.20H x 0.55D brutalist Peaceful Atom + Red Star brass/concrete relief)
  5. rbmk_ground_service_annex.glb       (6.80W x 4.60H x 3.00D armored entry annex, finned 6kV transformers, bollards)

Coordinate Convention (Blender export_yup=True -> Godot (X, Z, -Y)):
  - g2b(gx, gy, gz) = (gx, -gz, gy)
  - All assemblies face +Z outward in Godot local space, origin Y=0 at bottom/base.
"""

import math
import os
import sys

SCRIPT_DIR = os.path.abspath(os.path.dirname(__file__))
OUT_DIR = SCRIPT_DIR
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from forge_exterior_perimeter_cad import CADBuilder, g2b, rot_g2b


def facade_mats(b):
    return {
        "concrete_wall": b.make_mat("concrete_wall", (0.42, 0.44, 0.43, 1.0), metallic=0.02, roughness=0.84),
        "concrete_dark": b.make_mat("concrete_dark", (0.24, 0.26, 0.26, 1.0), metallic=0.04, roughness=0.88),
        "forged_steel": b.make_mat("forged_steel", (0.14, 0.16, 0.17, 1.0), metallic=0.72, roughness=0.50),
        "rusted_iron": b.make_mat("rusted_iron", (0.26, 0.14, 0.09, 1.0), metallic=0.62, roughness=0.68),
        "foil_duct": b.make_mat("foil_duct", (0.48, 0.51, 0.53, 1.0), metallic=0.78, roughness=0.38),
        "enamel_olive": b.make_mat("enamel_olive", (0.15, 0.22, 0.18, 1.0), metallic=0.18, roughness=0.52),
        "brass": b.make_mat("brass", (0.58, 0.43, 0.16, 1.0), metallic=0.86, roughness=0.32),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.72, 0.48, 0.05, 1.0), metallic=0.08, roughness=0.50),
        "alarm_red": b.make_mat("alarm_red", (0.68, 0.10, 0.09, 1.0), metallic=0.14, roughness=0.38),
        "plaque_pad": b.make_mat("plaque_pad", (0.09, 0.11, 0.10, 1.0), metallic=0.28, roughness=0.55),
        "industrial_window": b.make_mat("industrial_window", (0.35, 0.46, 0.52, 1.0), metallic=0.12, roughness=0.18),
        "porcelain_white": b.make_mat("porcelain_white", (0.74, 0.72, 0.66, 1.0), metallic=0.05, roughness=0.25),
        "lamp_lens": b.make_mat("lamp_lens", (0.98, 0.80, 0.45, 1.0), metallic=0.05, roughness=0.15, emission=(1.0, 0.72, 0.32, 1.0), emission_strength=2.8),
        "neon_red": b.make_mat("neon_red", (0.95, 0.18, 0.14, 1.0), metallic=0.05, roughness=0.20, emission=(1.0, 0.16, 0.12, 1.0), emission_strength=2.6),
    }


# ==============================================================================
# 1. rbmk_brutalist_facade_bay.glb (4.60m W x 16.00m H x 1.15m D, +Z front)
# ==============================================================================
def build_brutalist_facade_bay():
    b = CADBuilder("RBMKBrutalistFacadeBay")
    m = facade_mats(b)

    # Precast concrete wall backing + tapered vertical concrete pilasters + horizontal drip ledges
    b.add_box("BayWallBack", (4.56, 15.96, 0.34), g2b(0.0, 8.00, 0.17), m["concrete_wall"], bevel=0.006)
    for sx in (-2.14, 2.14):
        b.add_box(f"PilasterBase_{int(sx*100)}", (0.56, 1.80, 0.92), g2b(sx, 0.90, 0.46), m["concrete_dark"], bevel=0.008)
        b.add_box(f"PilasterShaft_{int(sx*100)}", (0.44, 15.90, 0.82), g2b(sx, 7.98, 0.41), m["concrete_dark"], bevel=0.008)
        b.add_box(f"PilasterRibCap_{int(sx*100)}", (0.22, 15.40, 0.24), g2b(sx, 8.00, 0.88), m["concrete_wall"], bevel=0.006)

    for ly, lh, ld in ((0.22, 0.44, 0.72), (5.25, 0.42, 0.68), (10.65, 0.42, 0.68), (15.72, 0.56, 0.86)):
        b.add_box(f"SpandrelLedge_{int(ly*100)}", (4.58, lh, ld), g2b(0.0, ly, ld * 0.5), m["concrete_dark"], bevel=0.008)
        b.add_box(f"SpandrelFlashing_{int(ly*100)}", (3.86, 0.055, ld + 0.08), g2b(0.0, ly + lh * 0.52, (ld + 0.08) * 0.5), m["rusted_iron"], bevel=0.002)

    # 2 Deeply Recessed Industrial Multi-Pane Steel-Sash Window Bays (Y = 2.75m, Y = 7.95m)
    for wy in (2.75, 7.95):
        b.add_box(f"WinSill_{int(wy*100)}", (3.20, 0.18, 0.56), g2b(0.0, wy - 1.38, 0.38), m["concrete_dark"], bevel=0.005)
        b.add_box(f"WinHeaderHood_{int(wy*100)}", (3.24, 0.20, 0.62), g2b(0.0, wy + 1.38, 0.40), m["concrete_dark"], bevel=0.005)
        for wx_s in (-1.52, 1.52):
            b.add_box(f"WinJamb_{int(wy*100)}_{int(wx_s*100)}", (0.16, 2.72, 0.48), g2b(wx_s, wy, 0.34), m["forged_steel"], bevel=0.003)
        b.add_box(f"WinGlazePane_{int(wy*100)}", (2.88, 2.54, 0.06), g2b(0.0, wy, 0.36), m["industrial_window"], bevel=0.001)
        for mh in (-0.64, 0.0, 0.64):
            b.add_box(f"WinMuntinH_{int(wy*100)}_{int(mh*100)}", (2.92, 0.055, 0.12), g2b(0.0, wy + mh, 0.40), m["forged_steel"], bevel=0.002)
        for mv in (-0.96, -0.32, 0.32, 0.96):
            b.add_box(f"WinMuntinV_{int(wy*100)}_{int(mv*100)}", (0.055, 2.58, 0.12), g2b(mv, wy, 0.40), m["forged_steel"], bevel=0.002)

    # Upper Tier Stamped Louver Exhaust Bank (Y = 13.15m) w/ 10 angled metal blades + hood
    b.add_box("LouverBoxFrameT", (3.12, 0.14, 0.46), g2b(0.0, 14.32, 0.38), m["forged_steel"], bevel=0.003)
    b.add_box("LouverBoxFrameB", (3.12, 0.14, 0.46), g2b(0.0, 11.98, 0.38), m["forged_steel"], bevel=0.003)
    b.add_box("LouverBackRecess", (2.96, 2.24, 0.08), g2b(0.0, 13.15, 0.28), m["plaque_pad"], bevel=0.002)
    for li in range(10):
        ly_b = 12.16 + li * 0.22
        b.add_box(f"LouverBlade_{li}", (2.92, 0.04, 0.22), g2b(0.0, ly_b, 0.42), m["foil_duct"], rot=rot_g2b(32.0, 0.0, 0.0), bevel=0.001)

    # Vertical Galvanized Rainwater Downspout (X=+1.72) & Insulated Exterior Steam Pipe Riser (X=-1.72)
    b.add_cyl("RainDownspout", 0.095, 15.20, g2b(1.74, 7.80, 0.56), m["foil_duct"], verts=16)
    b.add_cone("RainHopper", 0.22, 0.11, 0.34, g2b(1.74, 15.32, 0.56), m["forged_steel"], verts=16)
    b.add_cyl("SteamRiserPipe", 0.14, 15.40, g2b(-1.74, 7.90, 0.58), m["foil_duct"], verts=18)
    for ci in range(7):
        cy = 1.60 + ci * 2.15
        b.add_cyl(f"DownspoutClamp_{ci}", 0.115, 0.08, g2b(1.74, cy, 0.56), m["rusted_iron"], verts=16)
        b.add_cyl(f"SteamPipeFlange_{ci}", 0.185, 0.09, g2b(-1.74, cy, 0.58), m["rusted_iron"], verts=18)
        b.add_box(f"PipeBracketArmL_{ci}", (0.16, 0.10, 0.36), g2b(-1.74, cy, 0.40), m["forged_steel"], bevel=0.002)
        b.add_box(f"PipeBracketArmR_{ci}", (0.14, 0.09, 0.34), g2b(1.74, cy, 0.40), m["forged_steel"], bevel=0.002)
        for hb_x in (-2.04, 2.04):
            b.add_hex_bolt(f"PilasterTieBolt_{ci}_{int(hb_x*100)}", 0.022, 0.04, g2b(hb_x, cy, 0.84), m["rusted_iron"])

    # Bolted Steel Gusset Plates & Wall Bulkhead Lamp under lower spandrel
    for gx in (-1.45, 0.0, 1.45):
        b.add_box(f"LowerGusset_{int(gx*100)}", (0.28, 0.38, 0.24), g2b(gx, 5.05, 0.48), m["rusted_iron"], bevel=0.003)
    b.add_box("BayLampMount", (0.24, 0.34, 0.14), g2b(0.0, 4.78, 0.40), m["forged_steel"], bevel=0.002)
    b.add_cyl("BayLampGlobe", 0.11, 0.18, g2b(0.0, 4.76, 0.52), m["lamp_lens"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)

    return b.finalize_and_export(os.path.join(OUT_DIR, "rbmk_brutalist_facade_bay.glb"), "RBMKFacadeBay", cube_size=1.4)


# ==============================================================================
# 2. rbmk_exterior_catwalk_duct.glb (14.0m W x 6.5m H x 2.8m D, +Z outward)
# ==============================================================================
def build_exterior_catwalk_duct():
    b = CADBuilder("RBMKExteriorCatwalkDuct")
    m = facade_mats(b)

    # 5 Cantilevered Steel I-Beam Brackets w/ Wall Anchor Plates & Knee Braces
    for bi, bx in enumerate((-6.0, -3.0, 0.0, 3.0, 6.0)):
        b.add_box(f"WallMountPlate_{bi}", (0.38, 1.65, 0.06), g2b(bx, 1.85, 0.03), m["rusted_iron"], bevel=0.002)
        for by_b in (1.20, 1.85, 2.50):
            b.add_hex_bolt(f"AnchorBoltL_{bi}_{int(by_b*10)}", 0.022, 0.04, g2b(bx - 0.12, by_b, 0.07), m["forged_steel"])
            b.add_hex_bolt(f"AnchorBoltR_{bi}_{int(by_b*10)}", 0.022, 0.04, g2b(bx + 0.12, by_b, 0.07), m["forged_steel"])
        b.add_box(f"CantileverArm_{bi}", (0.16, 0.20, 1.95), g2b(bx, 2.30, 0.98), m["forged_steel"], bevel=0.003)
        b.add_box(f"KneeBrace_{bi}", (0.12, 1.55, 0.14), g2b(bx, 1.68, 0.72), m["rusted_iron"], rot=rot_g2b(42.0, 0.0, 0.0), bevel=0.002)
        b.add_box(f"UpperDuctBracket_{bi}", (0.18, 0.24, 1.28), g2b(bx, 4.18, 0.64), m["forged_steel"], bevel=0.003)

    # Perforated Steel Catwalk Deck & Safety Handrails (Y = 2.42m, 13.8m span)
    for di in range(6):
        dx = -5.75 + di * 2.30
        b.add_box(f"DeckGratePanel_{di}", (2.22, 0.08, 1.72), g2b(dx, 2.44, 0.98), m["forged_steel"], bevel=0.002)
    b.add_box("FrontKickPlate", (13.80, 0.16, 0.04), g2b(0.0, 2.56, 1.84), m["hazard_yellow"], bevel=0.002)
    b.add_box("FrontRailTop", (13.80, 0.055, 0.055), g2b(0.0, 3.54, 1.84), m["hazard_yellow"], bevel=0.002)
    b.add_box("FrontRailMid", (13.80, 0.045, 0.045), g2b(0.0, 3.04, 1.84), m["forged_steel"], bevel=0.002)
    for sx in (-6.85, 6.85):
        b.add_box(f"SideRailTop_{int(sx*10)}", (0.055, 0.055, 1.76), g2b(sx, 3.54, 0.96), m["hazard_yellow"], bevel=0.002)
        b.add_box(f"SideRailMid_{int(sx*10)}", (0.045, 0.045, 1.76), g2b(sx, 3.04, 0.96), m["forged_steel"], bevel=0.002)
    for pi in range(9):
        px = -6.80 + pi * 1.70
        b.add_cyl(f"RailPost_{pi}", 0.032, 1.12, g2b(px, 3.00, 1.84), m["forged_steel"], verts=10)

    # Twin Corrugated-Foil Insulated Steam/Ventilation Ducts + Bolted Flange Rings
    b.add_cyl("MainSteamDuct", 0.44, 13.90, g2b(0.0, 4.55, 0.85), m["foil_duct"], rot=(0.0, math.pi * 0.5, 0.0), verts=24)
    b.add_cyl("AuxSteamDuct", 0.28, 13.90, g2b(0.0, 5.58, 0.68), m["foil_duct"], rot=(0.0, math.pi * 0.5, 0.0), verts=20)
    b.add_cyl("DuctDropElbow", 0.30, 2.30, g2b(4.60, 3.55, 0.85), m["enamel_olive"], verts=20)
    b.add_cyl("DuctReliefTee", 0.22, 1.25, g2b(-2.40, 5.25, 0.85), m["alarm_red"], verts=16)
    for fi in range(6):
        fx = -6.25 + fi * 2.50
        b.add_cyl(f"MainDuctFlange_{fi}", 0.52, 0.12, g2b(fx, 4.55, 0.85), m["rusted_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=24)
        b.add_cyl(f"AuxDuctFlange_{fi}", 0.35, 0.10, g2b(fx, 5.58, 0.68), m["rusted_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=20)
        for bi_f in range(4):
            ba = bi_f * math.pi * 0.5
            b.add_hex_bolt(f"FlangeBolt_{fi}_{bi_f}", 0.020, 0.14, g2b(fx, 4.55 + math.sin(ba) * 0.48, 0.85 + math.cos(ba) * 0.48), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0))

    # Caged Access Ladder + 3 Wall Bulkhead Sconces
    for lx in (-5.35, -4.85):
        b.add_cyl(f"CatwalkLadderRail_{int(lx*100)}", 0.025, 5.80, g2b(lx, 2.90, 2.02), m["forged_steel"], verts=10)
    for ri in range(14):
        b.add_cyl(f"CatwalkLadderRung_{ri}", 0.015, 0.50, g2b(-5.10, 0.35 + ri * 0.40, 2.02), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0), verts=8)
    for hi in range(4):
        b.add_torus(f"LadderSafetyHoop_{hi}", 0.38, 0.016, g2b(-5.10, 2.40 + hi * 1.15, 2.28), m["rusted_iron"], major_segs=18, minor_segs=6)
    for lx_s in (-3.80, 0.0, 3.80):
        b.add_box(f"SconceHousing_{int(lx_s*10)}", (0.28, 0.32, 0.18), g2b(lx_s, 3.45, 0.10), m["forged_steel"], bevel=0.002)
        b.add_cyl(f"SconceBulb_{int(lx_s*10)}", 0.11, 0.18, g2b(lx_s, 3.45, 0.24), m["lamp_lens"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)

    return b.finalize_and_export(os.path.join(OUT_DIR, "rbmk_exterior_catwalk_duct.glb"), "RBMKCatwalkDuct", cube_size=1.4)


# ==============================================================================
# 3. rbmk_rooftop_superstructure.glb (16.0W x 7.5H x 6.5D, Penthouse + Truss)
# ==============================================================================
def build_rooftop_superstructure():
    b = CADBuilder("RBMKRooftopSuperstructure")
    m = facade_mats(b)

    # Ribbed Rooftop Ventilation Penthouse + Armored Hatch + Cyclone Fan Drums
    b.add_box("PenthouseBasePlinth", (13.60, 0.48, 5.40), g2b(0.0, 0.24, -0.40), m["concrete_dark"], bevel=0.008)
    b.add_box("PenthouseCore", (12.80, 3.20, 4.60), g2b(0.0, 2.08, -0.40), m["concrete_wall"], bevel=0.006)
    b.add_box("PenthouseRoofCap", (13.40, 0.38, 5.10), g2b(0.0, 3.82, -0.40), m["concrete_dark"], bevel=0.008)
    for px in (-6.0, -3.0, 0.0, 3.0, 6.0):
        b.add_box(f"PentPilasterF_{int(px*10)}", (0.42, 3.40, 0.36), g2b(px, 2.05, 1.98), m["concrete_dark"], bevel=0.005)
    for li in range(8):
        b.add_box(f"PentLouver_{li}", (2.40, 0.05, 0.22), g2b(-4.40, 1.35 + li * 0.24, 1.95), m["foil_duct"], rot=rot_g2b(30.0, 0.0, 0.0), bevel=0.001)
        b.add_box(f"PentLouverR_{li}", (2.40, 0.05, 0.22), g2b(4.40, 1.35 + li * 0.24, 1.95), m["foil_duct"], rot=rot_g2b(30.0, 0.0, 0.0), bevel=0.001)

    # Twin Giant Cylindrical Cyclone Exhaust Cowls & Ducts on Penthouse Roof
    for cx in (-3.60, 3.60):
        b.add_cyl(f"CyclonePedestal_{int(cx*10)}", 1.15, 0.42, g2b(cx, 4.18, -0.90), m["forged_steel"], verts=24)
        b.add_cyl(f"CycloneDrum_{int(cx*10)}", 0.96, 1.95, g2b(cx, 5.32, -0.90), m["enamel_olive"], verts=24)
        b.add_cone(f"CycloneCone_{int(cx*10)}", 1.24, 0.62, 0.56, g2b(cx, 6.52, -0.90), m["rusted_iron"], verts=24)
        b.add_cyl(f"CycloneDuctElbow_{int(cx*10)}", 0.48, 2.20, g2b(cx * 0.62, 4.65, -0.90), m["foil_duct"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)

    # Monumental Open-Lattice Soviet Propaganda Steel Truss Scaffold (14.4m W x 3.6m H at Z=+2.45)
    b.add_box("TrussFootPlateL", (1.20, 0.24, 1.10), g2b(-6.40, 0.12, 2.45), m["concrete_dark"], bevel=0.004)
    b.add_box("TrussFootPlateR", (1.20, 0.24, 1.10), g2b(6.40, 0.12, 2.45), m["concrete_dark"], bevel=0.004)
    b.add_box("TrussBottomChord", (14.60, 0.22, 0.36), g2b(0.0, 4.12, 2.45), m["forged_steel"], bevel=0.003)
    b.add_box("TrussTopChord", (14.60, 0.22, 0.36), g2b(0.0, 7.28, 2.45), m["forged_steel"], bevel=0.003)
    b.add_box("TrussNeonBarTop", (14.40, 0.12, 0.12), g2b(0.0, 7.48, 2.60), m["neon_red"], bevel=0.002)
    b.add_box("TrussNeonBarBot", (14.40, 0.12, 0.12), g2b(0.0, 3.92, 2.60), m["neon_red"], bevel=0.002)

    for ti in range(9):
        tx = -6.80 + ti * 1.70
        b.add_box(f"TrussVertPost_{ti}", (0.14, 3.30, 0.28), g2b(tx, 5.70, 2.45), m["forged_steel"], bevel=0.002)
        if ti in (0, 2, 4, 6, 8):
            b.add_cyl(f"TrussMainLeg_{ti}", 0.11, 4.10, g2b(tx, 2.05, 2.45), m["forged_steel"], verts=12)
            b.add_box(f"TrussBackStrut_{ti}", (0.12, 0.12, 1.45), g2b(tx, 3.95, 1.72), m["rusted_iron"], bevel=0.002)
        if ti < 8:
            mx = tx + 0.85
            b.add_box(f"TrussDiagA_{ti}", (0.09, 3.55, 0.09), g2b(mx, 5.70, 2.45), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 28.0), bevel=0.001)
            b.add_box(f"TrussDiagB_{ti}", (0.09, 3.55, 0.09), g2b(mx, 5.70, 2.45), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, -28.0), bevel=0.001)

    # Front Rooftop Floodlight Visors + Crimson Star Finial atop Truss
    for fx in (-5.0, -1.65, 1.65, 5.0):
        b.add_box(f"SignFloodArm_{int(fx*100)}", (0.12, 0.10, 0.95), g2b(fx, 3.72, 2.95), m["forged_steel"], bevel=0.002)
        b.add_box(f"SignFloodHead_{int(fx*100)}", (0.36, 0.18, 0.24), g2b(fx, 3.72, 3.40), m["rusted_iron"], bevel=0.002)
        b.add_box(f"SignFloodLens_{int(fx*100)}", (0.28, 0.12, 0.05), g2b(fx, 3.78, 3.36), m["lamp_lens"], rot=rot_g2b(-32.0, 0.0, 0.0), bevel=0.001)
    for si in range(5):
        ang = math.radians(90.0 + si * 72.0)
        b.add_box(f"RoofStarRay_{si}", (0.20, 0.72, 0.14), g2b(math.cos(ang) * 0.24, 8.20 + math.sin(ang) * 0.24, 2.45), m["neon_red"], rot=rot_g2b(0.0, 0.0, 90.0 + si * 72.0 - 90.0), bevel=0.002)

    return b.finalize_and_export(os.path.join(OUT_DIR, "rbmk_rooftop_superstructure.glb"), "RBMKRooftop", cube_size=1.4)


# ==============================================================================
# 4. rbmk_soviet_monumental_medallion.glb (4.2W x 4.2H x 0.55D Peaceful Atom)
# ==============================================================================
def build_soviet_monumental_medallion():
    b = CADBuilder("RBMKSovietMonumentalMedallion")
    m = facade_mats(b)

    # Octagonal Concrete Surround Frame + Inner Cast-Iron Plaque Disc
    for oi in range(8):
        ang_deg = oi * 45.0
        rad = math.radians(ang_deg)
        ox = math.cos(rad) * 1.85
        oy = 2.10 + math.sin(rad) * 1.85
        b.add_box(f"OctFrameBeam_{oi}", (1.65, 0.36, 0.42), g2b(ox, oy, 0.21), m["concrete_dark"], rot=rot_g2b(0.0, 0.0, ang_deg + 90.0), bevel=0.006)
        b.add_hex_bolt(f"OctCornerBolt_{oi}", 0.045, 0.08, g2b(math.cos(rad) * 1.92, 2.10 + math.sin(rad) * 1.92, 0.44), m["brass"])
    b.add_cyl("MedallionBackDisc", 1.72, 0.14, g2b(0.0, 2.10, 0.09), m["plaque_pad"], rot=(math.pi * 0.5, 0.0, 0.0), verts=32)
    b.add_torus("MedallionBrassRim", 1.54, 0.065, g2b(0.0, 2.10, 0.22), m["brass"], major_segs=36, minor_segs=10)
    b.add_torus("MedallionInnerRing", 1.18, 0.040, g2b(0.0, 2.10, 0.22), m["forged_steel"], major_segs=36, minor_segs=8)

    # 24 Radial Hammered-Brass Sunburst Rays & Gear-Tooth Wreath Studs + Electron Spheres on Orbits
    for ri in range(24):
        ang_d = ri * 15.0
        rad = math.radians(ang_d)
        if ri % 2 == 0:
            b.add_box(f"SunburstRay_{ri}", (0.11, 1.15, 0.08), g2b(math.cos(rad) * 0.92, 2.10 + math.sin(rad) * 0.92, 0.20), m["brass"], rot=rot_g2b(0.0, 0.0, ang_d - 90.0), bevel=0.002)
        else:
            b.add_box(f"WreathTooth_{ri}", (0.14, 0.22, 0.09), g2b(math.cos(rad) * 1.38, 2.10 + math.sin(rad) * 1.38, 0.21), m["brass"], rot=rot_g2b(0.0, 0.0, ang_d - 90.0), bevel=0.002)
        b.add_hex_bolt(f"RimStud_{ri}", 0.028, 0.05, g2b(math.cos(rad) * 1.54, 2.10 + math.sin(rad) * 1.54, 0.28), m["rusted_iron"])

    # 3 Interlocking Tilted Orbital Brass Rings (Peaceful Atom) + Electron Nodes
    for ang_orb in (0.0, 60.0, -60.0):
        b.add_torus(f"PeaceAtomOrbit_{int(ang_orb)}", 1.10, 0.048, g2b(0.0, 2.10, 0.34), m["brass"], rot=rot_g2b(68.0, 0.0, ang_orb), major_segs=36, minor_segs=10)
        b.add_cyl(f"ElectronNode_{int(ang_orb)}", 0.085, 0.14, g2b(math.cos(math.radians(ang_orb)) * 1.05, 2.10 + math.sin(math.radians(ang_orb)) * 1.05, 0.36), m["neon_red"], verts=14)

    # Central Crimson 5-Pointed Soviet Star + Illuminated Nucleus Boss
    for si in range(5):
        ang_s = 90.0 + si * 72.0
        rad_s = math.radians(ang_s)
        b.add_box(f"CenterStarRay_{si}", (0.22, 0.62, 0.14), g2b(math.cos(rad_s) * 0.22, 2.10 + math.sin(rad_s) * 0.22, 0.38), m["neon_red"], rot=rot_g2b(0.0, 0.0, ang_s - 90.0), bevel=0.003)
    b.add_cyl("CenterStarHub", 0.20, 0.18, g2b(0.0, 2.10, 0.42), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20)

    # Flanking Angled Flagstaff Brackets + Crimson Side Pennants + Finials
    for side_x in (-2.28, 2.28):
        sx = 1.0 if side_x > 0 else -1.0
        b.add_box(f"FlagSocket_{int(sx)}", (0.22, 0.42, 0.22), g2b(side_x, 2.10, 0.14), m["forged_steel"], bevel=0.003)
        b.add_cyl(f"FlagPole_{int(sx)}", 0.036, 2.40, g2b(side_x + sx * 0.42, 2.90, 0.42), m["brass"], rot=rot_g2b(18.0, 0.0, -sx * 24.0), verts=12)
        b.add_cone(f"FlagFinial_{int(sx)}", 0.065, 0.01, 0.22, g2b(side_x + sx * 0.88, 3.96, 0.68), m["brass"], rot=rot_g2b(18.0, 0.0, -sx * 24.0), verts=12)
        b.add_box(f"FlagBanner_{int(sx)}", (0.85, 1.35, 0.05), g2b(side_x + sx * 0.56, 3.10, 0.56), m["alarm_red"], rot=rot_g2b(18.0, 0.0, -sx * 24.0), bevel=0.002)
        for fb_y in (1.96, 2.24):
            b.add_hex_bolt(f"FlagSocketBolt_{int(sx)}_{int(fb_y*100)}", 0.022, 0.04, g2b(side_x, fb_y, 0.26), m["brass"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "rbmk_soviet_monumental_medallion.glb"), "RBMKMedallion", cube_size=1.0)


# ==============================================================================
# 5. rbmk_ground_service_annex.glb (6.8W x 4.6H x 3.0D Entry Bunker & 6kV Skids)
# ==============================================================================
def build_ground_service_annex():
    b = CADBuilder("RBMKGroundServiceAnnex")
    m = facade_mats(b)

    # Stepped Concrete Plinth + Armored Equipment Bunker Body
    b.add_box("AnnexBasePad", (6.90, 0.34, 3.10), g2b(0.0, 0.17, 1.55), m["concrete_dark"], bevel=0.008)
    b.add_box("AnnexMainBody", (6.40, 3.90, 2.65), g2b(0.0, 2.28, 1.325), m["concrete_wall"], bevel=0.008)
    b.add_box("AnnexRoofCap", (6.72, 0.36, 2.95), g2b(0.0, 4.38, 1.45), m["concrete_dark"], bevel=0.008)
    for ax in (-3.15, -0.45, 3.15):
        b.add_box(f"AnnexPilaster_{int(ax*100)}", (0.36, 4.10, 2.78), g2b(ax, 2.28, 1.39), m["concrete_dark"], bevel=0.005)

    # Armored Blast Door Assembly (left bay X = -1.80) + Dogging Wheel + Weather Awning
    b.add_box("BlastDoorFrameL", (0.16, 2.48, 0.28), g2b(-2.48, 1.54, 2.68), m["forged_steel"], bevel=0.003)
    b.add_box("BlastDoorFrameR", (0.16, 2.48, 0.28), g2b(-1.12, 1.54, 2.68), m["forged_steel"], bevel=0.003)
    b.add_box("BlastDoorFrameT", (1.52, 0.18, 0.28), g2b(-1.80, 2.72, 2.68), m["forged_steel"], bevel=0.003)
    b.add_box("BlastDoorLeaf", (1.24, 2.34, 0.12), g2b(-1.80, 1.51, 2.68), m["enamel_olive"], bevel=0.004)
    b.add_torus("BlastDoorWheel", 0.22, 0.025, g2b(-1.80, 1.45, 2.82), m["alarm_red"], major_segs=20, minor_segs=6)
    for spk in range(4):
        b.add_cyl(f"DoorWheelSpoke_{spk}", 0.015, 0.42, g2b(-1.80, 1.45, 2.82), m["alarm_red"], rot=rot_g2b(0.0, 0.0, spk * 45.0), verts=8)
    b.add_box("DoorAwningRoof", (2.20, 0.12, 1.15), g2b(-1.80, 3.06, 3.15), m["rusted_iron"], rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.003)
    for tx in (-2.75, -0.85):
        b.add_cyl(f"AwningTieRod_{int(tx*100)}", 0.020, 1.10, g2b(tx, 3.45, 3.02), m["forged_steel"], rot=rot_g2b(-42.0, 0.0, 0.0), verts=8)
    b.add_box("DoorLampHousing", (0.28, 0.22, 0.18), g2b(-1.80, 2.94, 2.78), m["forged_steel"], bevel=0.002)
    b.add_cyl("DoorLampBulb", 0.09, 0.14, g2b(-1.80, 2.92, 2.88), m["lamp_lens"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)

    # Twin Exterior 6kV Finned Transformer / Junction Cabinets (right bay X = +0.60, +2.05)
    for ti, tx in enumerate((0.65, 2.05)):
        b.add_box(f"XfmrCabinet_{ti}", (1.10, 2.15, 0.95), g2b(tx, 1.40, 2.92), m["enamel_olive"], bevel=0.005)
        b.add_box(f"XfmrDoorSeam_{ti}", (0.94, 1.92, 0.04), g2b(tx, 1.40, 3.40), m["forged_steel"], bevel=0.002)
        b.add_box(f"XfmrPlaque_{ti}", (0.56, 0.22, 0.03), g2b(tx, 1.95, 3.43), m["plaque_pad"], bevel=0.001)
        for fi in range(6):
            fz = 2.62 + fi * 0.12
            b.add_box(f"XfmrCoolFin_{ti}_{fi}", (0.04, 1.65, 0.07), g2b(tx - 0.57, 1.35, fz), m["rusted_iron"], bevel=0.001)
            b.add_box(f"XfmrCoolFinR_{ti}_{fi}", (0.04, 1.65, 0.07), g2b(tx + 0.57, 1.35, fz), m["rusted_iron"], bevel=0.001)
        for bi_p in (-0.30, 0.0, 0.30):
            b.add_cyl(f"XfmrBushing_{ti}_{int(bi_p*100)}", 0.065, 0.48, g2b(tx + bi_p, 2.72, 2.92), m["porcelain_white"], verts=14)
            b.add_cyl(f"XfmrConduit_{ti}_{int(bi_p*100)}", 0.035, 0.72, g2b(tx + bi_p, 3.25, 2.75), m["forged_steel"], rot=rot_g2b(-28.0, 0.0, 0.0), verts=10)

    # Heavy Yellow/Black Protective Steel Guard Bollards + Perimeter Anchor Bolts along Front
    for hi_b in range(8):
        hx = -2.85 + hi_b * 0.82
        b.add_hex_bolt(f"AnnexBaseBolt_{hi_b}", 0.026, 0.05, g2b(hx, 0.36, 2.85), m["rusted_iron"], rot=(0.0, 0.0, 0.0))
        b.add_hex_bolt(f"AnnexRoofBolt_{hi_b}", 0.024, 0.05, g2b(hx, 4.38, 2.96), m["forged_steel"])
    for bi_g, gx in enumerate((-2.95, -0.55, 1.35, 2.95)):
        b.add_cyl(f"GuardBollard_{bi_g}", 0.10, 1.08, g2b(gx, 0.54, 3.72), m["hazard_yellow"], verts=16)
        b.add_cyl(f"GuardBollardBand_{bi_g}", 0.104, 0.22, g2b(gx, 0.62, 3.72), m["forged_steel"], verts=16)
        b.add_cyl(f"GuardBollardCap_{bi_g}", 0.11, 0.12, g2b(gx, 1.06, 3.72), m["forged_steel"], verts=16)

    return b.finalize_and_export(os.path.join(OUT_DIR, "rbmk_ground_service_annex.glb"), "RBMKServiceAnnex", cube_size=1.2)


def main():
    results = [
        build_brutalist_facade_bay(),
        build_exterior_catwalk_duct(),
        build_rooftop_superstructure(),
        build_soviet_monumental_medallion(),
        build_ground_service_annex(),
    ]
    print(f"[FORGE-EXTERIOR-FACADE] Forged and verified {len(results)} CAD .glb assemblies.")


if __name__ == "__main__":
    main()
