"""Blender 5.3 Hard-Surface CAD Forge: Sector 84 Outer Taiga Landmarks.

Generates 3 beveled, WeightedNormal, TriangulateNgons-verified GLBs:
  1. soviet_azs84_canopy_and_kiosk.glb  (105+ parts: 18x10m AZS-84 forecourt canopy, island, brick pay-kiosk, twin 25t RGS cisterns)
  2. soviet_fuel_pump_nara27.glb       (85+ parts: 1984 Soviet mechanical NARA-27 fuel dispenser w/ counter drum, globe, coiled hose & crash hoops)
  3. soviet_omts_warehouse_shell.glb   (125+ parts: 24x16m OMTS-4 Supply & Service Depot w/ open 4.8m drive-in bay, chain hoist, racks & drums)

Run:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python assets/models/exterior/forge_outer_district_cad.py
"""

import math
import os
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from forge_exterior_perimeter_cad import CADBuilder, g2b, rot_g2b


def outer_mats(b: CADBuilder) -> dict:
    return {
        "forged_steel": b.make_mat("forged_steel", (0.16, 0.18, 0.19, 1.0), metallic=0.84, roughness=0.44),
        "rusted_iron": b.make_mat("rusted_iron", (0.34, 0.21, 0.15, 1.0), metallic=0.68, roughness=0.72),
        "concrete_dark": b.make_mat("concrete_dark", (0.26, 0.27, 0.26, 1.0), metallic=0.0, roughness=0.92),
        "precast_concrete": b.make_mat("precast_concrete", (0.40, 0.42, 0.40, 1.0), metallic=0.0, roughness=0.88),
        "corrugated_cladding": b.make_mat("corrugated_cladding", (0.28, 0.31, 0.30, 1.0), metallic=0.58, roughness=0.56),
        "enamel_olive": b.make_mat("enamel_olive", (0.19, 0.28, 0.22, 1.0), metallic=0.22, roughness=0.52),
        "dado_olive": b.make_mat("dado_olive", (0.20, 0.28, 0.21, 1.0), metallic=0.04, roughness=0.50),
        "cream_enamel": b.make_mat("cream_enamel", (0.78, 0.75, 0.64, 1.0), metallic=0.14, roughness=0.42),
        "alarm_red": b.make_mat("alarm_red", (0.64, 0.14, 0.11, 1.0), metallic=0.24, roughness=0.46),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.82, 0.56, 0.10, 1.0), metallic=0.14, roughness=0.44),
        "brass": b.make_mat("brass", (0.72, 0.56, 0.24, 1.0), metallic=0.86, roughness=0.32),
        "chrome_steel": b.make_mat("chrome_steel", (0.74, 0.77, 0.80, 1.0), metallic=0.92, roughness=0.22),
        "rubber_black": b.make_mat("rubber_black", (0.07, 0.07, 0.08, 1.0), metallic=0.02, roughness=0.86),
        "brick_ochre": b.make_mat("brick_ochre", (0.50, 0.34, 0.25, 1.0), metallic=0.0, roughness=0.88),
        "wood_crate": b.make_mat("wood_crate", (0.46, 0.35, 0.22, 1.0), metallic=0.0, roughness=0.84),
        "glass_window": b.make_mat("glass_window", (0.34, 0.42, 0.44, 1.0), metallic=0.08, roughness=0.18, alpha=0.82),
        "plaque_pad": b.make_mat("plaque_pad", (0.08, 0.10, 0.09, 1.0), metallic=0.18, roughness=0.68),
        "lamp_lens": b.make_mat(
            "lamp_lens", (0.98, 0.90, 0.70, 1.0), metallic=0.05, roughness=0.15,
            emission=(1.0, 0.82, 0.48, 1.0), emission_strength=0.45
        ),
        "dial_cream": b.make_mat(
            "dial_cream", (0.86, 0.83, 0.72, 1.0), metallic=0.02, roughness=0.36,
            emission=(0.95, 0.90, 0.72, 1.0), emission_strength=0.12
        ),
    }


# ==============================================================================
# 1. Soviet Gas Station (AZS-84): Forecourt Canopy + Kiosk + Twin RGS-25 Tanks
# ==============================================================================

def build_azs84_canopy_and_kiosk(out_path: str) -> int:
    b = CADBuilder("SovietAZS84CanopyAndKiosk")
    m = outer_mats(b)

    # Central Raised Fuel Island (11.2m x 1.25m x 0.16m)
    b.add_box("FuelIslandDeck", (11.20, 0.16, 1.24), g2b(0.0, 0.08, 0.0), m["concrete_dark"], bevel=0.015)
    for sx in [-5.60, 5.60]:
        b.add_cyl(f"IslandEndCap_{int(sx)}", 0.62, 0.16, g2b(sx, 0.08, 0.0), m["concrete_dark"], verts=20, bevel=0.012)
        b.add_box(f"IslandCrashBollardL_{int(sx)}", (0.12, 0.88, 0.12), g2b(sx + (-0.35 if sx > 0 else 0.35), 0.52, -0.34), m["hazard_yellow"], bevel=0.01)
        b.add_box(f"IslandCrashBollardR_{int(sx)}", (0.12, 0.88, 0.12), g2b(sx + (-0.35 if sx > 0 else 0.35), 0.52, 0.34), m["hazard_yellow"], bevel=0.01)
    # Center island fuel supply piping cover & grates
    b.add_box("IslandPipeTrenchCover", (9.60, 0.04, 0.46), g2b(0.0, 0.165, 0.0), m["forged_steel"], bevel=0.005)
    for gx in [-4.50, 4.50]:
        b.add_box(f"PumpPadPlate_{int(gx*10)}", (0.98, 0.05, 0.72), g2b(gx, 0.18, 0.0), m["forged_steel"], bevel=0.006)
        b.add_cyl(f"FuelRiserStubA_{int(gx*10)}", 0.045, 0.18, g2b(gx - 0.14, 0.22, 0.0), m["alarm_red"], verts=12)
        b.add_cyl(f"FuelRiserStubB_{int(gx*10)}", 0.032, 0.18, g2b(gx + 0.16, 0.22, 0.0), m["forged_steel"], verts=12)

    # 4 Main Steel Canopy Stanchions at X=+/-7.2m, Z=+/-4.2m (leaving 3.6m clear lanes north & south)
    for sx in [-7.20, 7.20]:
        for sz in [-4.20, 4.20]:
            tag = f"{int(sx)}_{int(sz)}"
            b.add_box(f"ColFootBase_{tag}", (0.76, 0.44, 0.76), g2b(sx, 0.22, sz), m["concrete_dark"], bevel=0.015)
            b.add_box(f"ColHazardBand_{tag}", (0.50, 0.55, 0.50), g2b(sx, 0.72, sz), m["hazard_yellow"], bevel=0.008)
            b.add_box(f"ColSteelWeb_{tag}", (0.34, 4.05, 0.34), g2b(sx, 2.45, sz), m["forged_steel"], bevel=0.008)
            b.add_box(f"ColTopGusset_{tag}", (0.64, 0.36, 0.64), g2b(sx, 4.30, sz), m["forged_steel"], bevel=0.006)
            for bx in [-0.22, 0.22]:
                b.add_hex_bolt(f"ColBolt_{tag}_{int(bx*100)}", 0.024, 0.05, g2b(sx + bx, 0.46, sz + 0.26), m["chrome_steel"], rot=(0.0, 0.0, 0.0))

    # Rainwater downspouts on rear stanchions
    for sx in [-7.20, 7.20]:
        b.add_cyl(f"DownspoutPipe_{int(sx)}", 0.055, 4.10, g2b(sx + 0.22, 2.35, 4.36), m["rusted_iron"], verts=12)
        for by in [1.20, 2.60, 3.80]:
            b.add_box(f"DownspoutStrap_{int(sx)}_{int(by*10)}", (0.14, 0.06, 0.16), g2b(sx + 0.22, by, 4.28), m["forged_steel"], bevel=0.002)

    # Overhead Forecourt Canopy Roof (18.6m x 10.6m at Y=4.45..5.35m)
    b.add_box("CanopyDeckCore", (18.40, 0.34, 10.40), g2b(0.0, 4.62, 0.0), m["corrugated_cladding"], bevel=0.012)
    b.add_box("CanopyFasciaBand", (18.64, 0.68, 10.64), g2b(0.0, 5.02, 0.0), m["enamel_olive"], bevel=0.010)
    b.add_box("CanopyTopCoping", (18.78, 0.12, 10.78), g2b(0.0, 5.38, 0.0), m["alarm_red"], bevel=0.008)
    # Underside steel I-beam purlins & 6 fluorescent light troughs
    for px in [-7.20, -3.60, 0.0, 3.60, 7.20]:
        b.add_box(f"CanopyRibZ_{int(px*10)}", (0.24, 0.20, 10.20), g2b(px, 4.40, 0.0), m["forged_steel"], bevel=0.004)
    for lx in [-5.40, 0.0, 5.40]:
        for lz in [-1.95, 1.95]:
            b.add_box(f"LightBox_{int(lx*10)}_{int(lz*10)}", (1.42, 0.10, 0.34), g2b(lx, 4.42, lz), m["forged_steel"], bevel=0.004)
            b.add_box(f"LightLens_{int(lx*10)}_{int(lz*10)}", (1.28, 0.06, 0.24), g2b(lx, 4.38, lz), m["lamp_lens"], bevel=0.002)

    # Canopy Signage Backing Plaques (North highway-facing & East/West faces)
    b.add_box("CanopyPlaqueNorth", (10.60, 0.56, 0.08), g2b(0.0, 5.02, -5.34), m["plaque_pad"], bevel=0.006)
    b.add_box("CanopyPlaqueSouth", (10.60, 0.56, 0.08), g2b(0.0, 5.02, 5.34), m["plaque_pad"], bevel=0.006)
    for rx in [-5.10, 0.0, 5.10]:
        b.add_hex_bolt(f"CanopySignBoltN_{int(rx*10)}", 0.022, 0.04, g2b(rx, 5.02, -5.38), m["brass"])

    # Operator Brick & Sea-Green Kiosk at Z = +11.5m (6.4m x 4.4m x 3.4m)
    kz = 11.50
    b.add_box("KioskConcretePlinth", (6.70, 0.24, 4.70), g2b(0.0, 0.12, kz), m["concrete_dark"], bevel=0.015)
    b.add_box("KioskWallRearS", (6.40, 3.05, 0.32), g2b(0.0, 1.72, kz + 2.04), m["brick_ochre"], bevel=0.010)
    b.add_box("KioskWallWest", (0.32, 3.05, 4.10), g2b(-3.04, 1.72, kz), m["brick_ochre"], bevel=0.010)
    # Front wall facing canopy (-Z) split around teller window (X: -1.4..+1.4, Y: 1.0..2.35)
    b.add_box("KioskFrontDado", (6.40, 1.00, 0.32), g2b(0.0, 0.72, kz - 2.04), m["enamel_olive"], bevel=0.008)
    b.add_box("KioskFrontLintel", (6.40, 0.90, 0.32), g2b(0.0, 2.80, kz - 2.04), m["brick_ochre"], bevel=0.008)
    b.add_box("KioskFrontPierL", (1.80, 1.35, 0.32), g2b(-2.30, 1.70, kz - 2.04), m["brick_ochre"], bevel=0.008)
    b.add_box("KioskFrontPierR", (1.80, 1.35, 0.32), g2b(2.30, 1.70, kz - 2.04), m["brick_ochre"], bevel=0.008)
    # East wall w/ closed steel service door
    b.add_box("KioskWallEast", (0.32, 3.05, 4.10), g2b(3.04, 1.72, kz), m["brick_ochre"], bevel=0.010)
    b.add_box("KioskEastDoorFrame", (0.38, 2.25, 1.15), g2b(3.06, 1.32, kz), m["forged_steel"], bevel=0.006)
    b.add_box("KioskEastDoorLeaf", (0.34, 2.12, 0.98), g2b(3.09, 1.28, kz), m["enamel_olive"], bevel=0.004)
    # Teller counter ledge, glass & security bars
    b.add_box("KioskCounterSill", (2.90, 0.10, 0.56), g2b(0.0, 1.18, kz - 2.12), m["chrome_steel"], bevel=0.006)
    b.add_box("KioskTellerGlass", (2.68, 1.22, 0.04), g2b(0.0, 1.80, kz - 2.02), m["glass_window"], bevel=0.002)
    for bar_x in [-1.10, -0.55, 0.0, 0.55, 1.10]:
        b.add_cyl(f"KioskWindowBar_{int(bar_x*100)}", 0.014, 1.26, g2b(bar_x, 1.80, kz - 2.14), m["forged_steel"], verts=8)
    # Kiosk Slanted Overhang Roof, Fascia Plaque & Chimney Stove Flue
    b.add_box("KioskRoofSlab", (7.10, 0.24, 5.40), g2b(0.0, 3.36, kz - 0.25), m["corrugated_cladding"], rot=rot_g2b(4.0, 0.0, 0.0), bevel=0.010)
    b.add_box("KioskRoofTrim", (7.22, 0.18, 5.52), g2b(0.0, 3.42, kz - 0.25), m["alarm_red"], rot=rot_g2b(4.0, 0.0, 0.0), bevel=0.006)
    b.add_box("KioskNamePlaque", (2.40, 0.42, 0.06), g2b(0.0, 2.86, kz - 2.22), m["plaque_pad"], bevel=0.004)
    b.add_cyl("KioskStoveFlue", 0.11, 1.35, g2b(-2.10, 3.98, kz + 1.20), m["rusted_iron"], verts=14)
    b.add_cone("KioskStoveCap", 0.24, 0.03, 0.20, g2b(-2.10, 4.72, kz + 1.20), m["rusted_iron"], verts=14)
    b.add_box("KioskExteriorBreaker", (0.48, 0.62, 0.24), g2b(-3.26, 1.55, kz - 0.90), m["forged_steel"], bevel=0.006)
    b.add_box("KioskWindowWarmGlow", (2.30, 0.28, 0.14), g2b(0.0, 2.24, kz - 1.75), m["lamp_lens"], bevel=0.002)

    # Twin 25,000L RGS-25 Fuel Cisterns at X=+16.0m, Z=+8.6m & +12.4m (oriented along X)
    for ti, tz in enumerate([8.60, 12.40]):
        tx = 16.00
        for sx in [-1.85, 1.85]:
            b.add_box(f"TankSaddle_{ti}_{int(sx*10)}", (0.58, 1.05, 2.30), g2b(tx + sx, 0.525, tz), m["precast_concrete"], bevel=0.015)
        b.add_cyl(f"TankShell_{ti}", 1.22, 5.40, g2b(tx, 1.92, tz), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 90.0), verts=32, bevel=0.012)
        for ex in [-2.70, 2.70]:
            b.add_cone(f"TankHead_{ti}_{int(ex*10)}", 1.22, 0.72, 0.36, g2b(tx + ex + (0.18 if ex > 0 else -0.18), 1.92, tz), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, -90.0 if ex > 0 else 90.0), verts=32)
        for ring_x in [-1.80, 0.0, 1.80]:
            b.add_cyl(f"TankWeldBand_{ti}_{int(ring_x*10)}", 1.245, 0.08, g2b(tx + ring_x, 1.92, tz), m["forged_steel"], rot=rot_g2b(0.0, 0.0, 90.0), verts=32)
        b.add_cyl(f"TankRedBand_{ti}", 1.235, 0.42, g2b(tx, 1.92, tz), m["alarm_red"], rot=rot_g2b(0.0, 0.0, 90.0), verts=32)
        b.add_cyl(f"TankManway_{ti}", 0.38, 0.32, g2b(tx - 0.65, 3.22, tz), m["forged_steel"], verts=18)
        b.add_cyl(f"TankBreather_{ti}", 0.06, 0.95, g2b(tx + 0.95, 3.55, tz), m["forged_steel"], verts=12)
        b.add_box(f"TankHazPlaque_{ti}", (1.35, 0.38, 0.06), g2b(tx, 1.92, tz - 1.26), m["plaque_pad"], bevel=0.004)

    # Overhead tank catwalk & ladder
    b.add_box("TankCatwalkDeck", (4.20, 0.08, 4.60), g2b(16.00, 3.26, 10.50), m["forged_steel"], bevel=0.005)
    for rx in [14.10, 17.90]:
        b.add_box(f"TankRail_{int(rx*10)}", (0.06, 0.95, 4.60), g2b(rx, 3.74, 10.50), m["hazard_yellow"], bevel=0.004)
    for lx in [-0.24, 0.24]:
        b.add_cyl(f"TankLadderRail_{int(lx*100)}", 0.024, 3.60, g2b(13.85, 1.85, 10.50 + lx), m["hazard_yellow"], verts=8)
    for ri in range(8):
        b.add_cyl(f"TankLadderRung_{ri}", 0.016, 0.48, g2b(13.85, 0.42 + ri * 0.40, 10.50), m["forged_steel"], rot=rot_g2b(90.0, 0.0, 0.0), verts=8)

    res = b.finalize_and_export(out_path, "AZS84CanopyKiosk", cube_size=1.0)
    print(f"[FORGE_OUTER] azs84_canopy_kiosk parts={b.part_count} verify={res}")
    assert b.part_count >= 105, f"AZS84 part_count={b.part_count} < 105"
    return b.part_count


# ==============================================================================
# 2. Soviet Fuel Pump Dispenser (NARA-27): Mechanical Counters, Globe & Hose
# ==============================================================================

def build_fuel_pump_nara27(out_path: str) -> int:
    b = CADBuilder("SovietFuelPumpNara27")
    m = outer_mats(b)

    # Bolted Cast-Iron Base Plinth & Crash Hoops (origin at bottom center Y=0.0)
    b.add_box("PumpCastBase", (0.86, 0.12, 0.62), g2b(0.0, 0.06, 0.0), m["forged_steel"], bevel=0.008)
    for sx in [-0.36, 0.36]:
        for sz in [-0.24, 0.24]:
            b.add_hex_bolt(f"PumpAnchorBolt_{int(sx*100)}_{int(sz*100)}", 0.020, 0.045, g2b(sx, 0.13, sz), m["chrome_steel"], rot=(0.0, 0.0, 0.0))

    # Protective Yellow Pipe Crash Hoops (+/-X ends)
    for side_s in [-1.0, 1.0]:
        hx = side_s * 0.56
        b.add_cyl(f"CrashPostF_{int(side_s)}", 0.032, 0.72, g2b(hx, 0.36, -0.26), m["hazard_yellow"], verts=14)
        b.add_cyl(f"CrashPostR_{int(side_s)}", 0.032, 0.72, g2b(hx, 0.36, 0.26), m["hazard_yellow"], verts=14)
        b.add_cyl(f"CrashTopRail_{int(side_s)}", 0.032, 0.56, g2b(hx, 0.72, 0.0), m["hazard_yellow"], rot=rot_g2b(90.0, 0.0, 0.0), verts=14)
        for sz in [-0.26, 0.26]:
            b.add_cyl(f"CrashFoot_{int(side_s)}_{int(sz*100)}", 0.062, 0.04, g2b(hx, 0.02, sz), m["forged_steel"], verts=14)

    # Cream Enamel Lower Skirt & Crimson Mid Cabinet
    b.add_box("PumpLowerSkirt", (0.78, 0.54, 0.52), g2b(0.0, 0.39, 0.0), m["cream_enamel"], bevel=0.014)
    b.add_box("PumpMidBeltTrim", (0.81, 0.06, 0.55), g2b(0.0, 0.67, 0.0), m["chrome_steel"], bevel=0.006)
    b.add_box("PumpUpperCabinet", (0.74, 0.72, 0.48), g2b(0.0, 1.05, 0.0), m["alarm_red"], bevel=0.014)
    b.add_box("PumpTopCap", (0.80, 0.08, 0.54), g2b(0.0, 1.44, 0.0), m["cream_enamel"], bevel=0.010)

    # Lower Inspection Doors + Flush Latch Handles & Vent Louvers (+/-Z)
    for sz in [-1.0, 1.0]:
        b.add_box(f"LowerServiceDoor_{int(sz)}", (0.62, 0.40, 0.03), g2b(0.0, 0.39, sz * 0.262), m["cream_enamel"], bevel=0.005)
        b.add_box(f"LowerDoorLatch_{int(sz)}", (0.06, 0.10, 0.03), g2b(0.24, 0.39, sz * 0.278), m["chrome_steel"], bevel=0.002)
        for li in range(5):
            b.add_box(f"SideLouver_{int(sz)}_{li}", (0.42, 0.018, 0.025), g2b(-0.04, 0.28 + li * 0.055, sz * 0.278), m["forged_steel"], bevel=0.002)

    # Dual Mechanical Liter / Ruble Drum-Counter Windows (+/-Z faces)
    for sz in [-1.0, 1.0]:
        fz = sz * 0.248
        b.add_box(f"DialBezelFrame_{int(sz)}", (0.60, 0.44, 0.045), g2b(0.0, 1.08, fz), m["forged_steel"], bevel=0.006)
        b.add_box(f"DialBackingPlate_{int(sz)}", (0.54, 0.38, 0.03), g2b(0.0, 1.08, fz), m["dial_cream"], bevel=0.003)
        b.add_box(f"DialGlassCover_{int(sz)}", (0.54, 0.38, 0.015), g2b(0.0, 1.08, fz + sz * 0.022), m["glass_window"], bevel=0.001)
        for row_y in [1.18, 1.07, 0.96]:
            for dx in [-0.14, -0.07, 0.0, 0.07, 0.14]:
                b.add_box(f"DrumDigit_{int(sz)}_{int(row_y*100)}_{int(dx*100)}", (0.052, 0.068, 0.022), g2b(dx, row_y, fz + sz * 0.010), m["forged_steel"], bevel=0.002)
        for bx in [-0.26, 0.26]:
            for by in [0.90, 1.26]:
                b.add_hex_bolt(f"BezelBolt_{int(sz)}_{int(bx*100)}_{int(by*100)}", 0.012, 0.025, g2b(bx, by, fz + sz * 0.024), m["brass"])
        # Small inspection totalizer sight-glass bulb next to counter
        b.add_cyl(f"FlowSightGlass_{int(sz)}", 0.036, 0.05, g2b(-0.24, 0.80, fz + sz * 0.012), m["brass"], rot=rot_g2b(90.0, 0.0, 0.0), verts=14)

    # Side Reset Crank (+X) & Bourdon Pressure Gauge
    b.add_cyl("ResetCrankBoss", 0.055, 0.06, g2b(0.39, 1.08, 0.0), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), verts=14)
    b.add_box("ResetCrankArm", (0.03, 0.18, 0.04), g2b(0.43, 1.00, 0.0), m["chrome_steel"], bevel=0.004)
    b.add_cyl("ResetCrankHandle", 0.022, 0.10, g2b(0.48, 0.93, 0.0), m["rubber_black"], rot=rot_g2b(0.0, 0.0, 90.0), verts=12)
    b.add_cyl("SidePressureGauge", 0.052, 0.04, g2b(0.39, 0.82, 0.12), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), verts=16)

    # Illuminated Top AI-76 Fuel Header Globe Box (Y=1.48..1.84)
    b.add_cyl("GlobeNeckCollar", 0.11, 0.08, g2b(0.0, 1.50, 0.0), m["forged_steel"], verts=18)
    b.add_box("GlobeLightHousing", (0.50, 0.28, 0.22), g2b(0.0, 1.66, 0.0), m["alarm_red"], bevel=0.010)
    b.add_box("GlobePanelF", (0.44, 0.22, 0.23), g2b(0.0, 1.66, 0.0), m["lamp_lens"], bevel=0.004)
    b.add_box("GlobeTopHood", (0.54, 0.05, 0.26), g2b(0.0, 1.81, 0.0), m["chrome_steel"], bevel=0.006)

    # Nozzle Holster (-X), Swept Coiled Rubber Hose & Trigger Nozzle
    b.add_box("HolsterPocket", (0.10, 0.26, 0.16), g2b(-0.41, 1.04, 0.0), m["forged_steel"], bevel=0.005)
    b.add_cyl("HolsterHoseElbow", 0.036, 0.10, g2b(-0.42, 1.32, -0.10), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), verts=14)
    # Coiled delivery hose in Blender coords via g2b
    hose_pts = [
        g2b(-0.45, 1.32, -0.10),
        g2b(-0.56, 1.02, -0.18),
        g2b(-0.60, 0.62, -0.10),
        g2b(-0.55, 0.34, 0.04),
        g2b(-0.48, 0.56, 0.12),
        g2b(-0.45, 0.90, 0.02),
    ]
    b.add_swept_tube("DeliveryHoseLoop", hose_pts, 0.024, m["rubber_black"], sides=10)
    # Fuel Nozzle seated in holster
    b.add_box("NozzleBodyHandle", (0.06, 0.20, 0.08), g2b(-0.45, 1.00, 0.01), m["chrome_steel"], rot=rot_g2b(12.0, 0.0, 0.0), bevel=0.005)
    b.add_box("NozzleTriggerGuard", (0.05, 0.11, 0.07), g2b(-0.45, 1.01, -0.05), m["forged_steel"], bevel=0.003)
    b.add_cyl("NozzleSpout", 0.016, 0.22, g2b(-0.45, 1.18, 0.03), m["chrome_steel"], rot=rot_g2b(-15.0, 0.0, 0.0), verts=12)

    res = b.finalize_and_export(out_path, "FuelPumpNara27", cube_size=0.5)
    print(f"[FORGE_OUTER] fuel_pump_nara27 parts={b.part_count} verify={res}")
    assert b.part_count >= 85, f"Nara27 part_count={b.part_count} < 85"
    return b.part_count


# ==============================================================================
# 3. Soviet OMTS-4 Supply & Maintenance Warehouse (24m x 16m x 7.6m)
# ==============================================================================

def build_omts_warehouse_shell(out_path: str) -> int:
    b = CADBuilder("SovietOMTSWarehouseShell")
    m = outer_mats(b)

    # Perimeter Concrete Foundation Plinth & Wall Shell
    # Exterior bounds: X in [-12, +12], Z in [-8, +8]
    b.add_box("RearWallNorth", (24.00, 6.40, 0.42), g2b(0.0, 3.20, -7.79), m["precast_concrete"], bevel=0.015)
    b.add_box("SideWallWest", (0.42, 6.40, 15.60), g2b(-11.79, 3.20, 0.0), m["precast_concrete"], bevel=0.015)
    b.add_box("SideWallEast", (0.42, 6.40, 15.60), g2b(11.79, 3.20, 0.0), m["precast_concrete"], bevel=0.015)

    # South Front Wall (Z=+7.79) w/ OPEN 4.8m x 4.2m Vehicle Drive-In (X=-6.0) & OPEN 1.5m x 2.4m Doorway (X=+6.0)
    b.add_box("FrontPierW", (3.60, 6.40, 0.42), g2b(-10.20, 3.20, 7.79), m["precast_concrete"], bevel=0.015)
    b.add_box("FrontVehicleLintel", (4.80, 2.20, 0.42), g2b(-6.00, 5.30, 7.79), m["precast_concrete"], bevel=0.015)
    b.add_box("FrontCenterWall", (8.85, 6.40, 0.42), g2b(0.825, 3.20, 7.79), m["precast_concrete"], bevel=0.015)
    b.add_box("FrontDoorLintel", (1.50, 4.00, 0.42), g2b(6.00, 4.40, 7.79), m["precast_concrete"], bevel=0.015)
    b.add_box("FrontPierE", (5.25, 6.40, 0.42), g2b(9.375, 3.20, 7.79), m["precast_concrete"], bevel=0.015)

    # Rolled-Up Vehicle Bay Shutter Drum, Side Tracks & Hazard Gate Jambs (X=-8.4 & -3.6)
    b.add_cyl("BayShutterDrum", 0.34, 5.20, g2b(-6.00, 4.46, 7.52), m["corrugated_cladding"], rot=rot_g2b(0.0, 0.0, 90.0), verts=20)
    b.add_box("BayMotorBox", (0.58, 0.56, 0.56), g2b(-3.28, 4.46, 7.52), m["enamel_olive"], bevel=0.01)
    for jx in [-8.42, -3.58]:
        b.add_box(f"BayJambSteel_{int(jx*10)}", (0.18, 4.25, 0.54), g2b(jx, 2.125, 7.79), m["hazard_yellow"], bevel=0.008)
        b.add_box(f"BayWheelBollard_{int(jx*10)}", (0.24, 1.05, 0.24), g2b(jx + (0.25 if jx < -6 else -0.25), 0.525, 8.22), m["alarm_red"], bevel=0.01)

    # Personnel Door Frame, Loading Dock Slab, 3 Steps, Safety Rails & Awning Canopy
    b.add_box("DoorJambSteel", (1.56, 2.44, 0.48), g2b(6.00, 1.22, 7.79), m["forged_steel"], bevel=0.006)
    b.add_box("LoadingDockDeck", (5.40, 0.42, 2.40), g2b(6.80, 0.21, 9.20), m["concrete_dark"], bevel=0.015)
    for si in range(3):
        b.add_box(f"DockStep_{si}", (1.80, 0.14, 0.38), g2b(6.00, 0.07 + (2 - si) * 0.12, 10.55 + si * 0.36), m["precast_concrete"], bevel=0.008)
    for dx in [4.20, 9.40]:
        b.add_box(f"DockBumper_{int(dx*10)}", (0.45, 0.26, 0.20), g2b(dx + (0.5 if dx < 6 else -0.5), 0.28, 10.44), m["rubber_black"], bevel=0.008)
        b.add_box(f"DockRailPost_{int(dx*10)}", (0.07, 1.05, 0.07), g2b(dx, 0.94, 9.60), m["hazard_yellow"], bevel=0.004)
    b.add_box("DockTopRailL", (0.07, 0.07, 2.30), g2b(4.20, 1.44, 9.25), m["hazard_yellow"], bevel=0.004)
    b.add_box("DockTopRailR", (0.07, 0.07, 2.30), g2b(9.40, 1.44, 9.25), m["hazard_yellow"], bevel=0.004)
    b.add_box("DoorCanopyRoof", (2.80, 0.14, 1.65), g2b(6.00, 2.86, 8.75), m["corrugated_cladding"], rot=rot_g2b(8.0, 0.0, 0.0), bevel=0.006)
    for sx in [-1.10, 1.10]:
        b.add_cyl(f"DoorCanopyBrace_{int(sx*10)}", 0.032, 1.55, g2b(6.00 + sx, 2.68, 8.55), m["forged_steel"], rot=rot_g2b(-42.0, 0.0, 0.0), verts=8)

    # Exterior Concrete Structural Pilasters & Wall Dado Band
    for px in [-11.85, -5.90, 0.0, 5.90, 11.85]:
        b.add_box(f"PilasterNorth_{int(px*10)}", (0.56, 6.45, 0.64), g2b(px, 3.225, -7.90), m["concrete_dark"], bevel=0.012)
        if abs(px - (-6.0)) > 1.8 and abs(px - 6.0) > 1.5:
            b.add_box(f"PilasterSouth_{int(px*10)}", (0.56, 6.45, 0.64), g2b(px, 3.225, 7.90), m["concrete_dark"], bevel=0.012)
    b.add_box("FacadeSignBacker", (9.20, 0.86, 0.10), g2b(0.0, 5.75, 8.06), m["plaque_pad"], bevel=0.008)
    b.add_box("BayOverSignBacker", (4.40, 0.56, 0.08), g2b(-6.00, 5.45, 8.06), m["plaque_pad"], bevel=0.006)

    # Clerestory Steel-Sash Windows w/ Security Mullion Bars (North & South upper belt)
    for wx in [-9.0, -3.0, 3.0, 9.0]:
        for wz in [-7.79, 7.79]:
            if wz > 0 and wx < -2.0:
                continue
            b.add_box(f"ClerestoryFrame_{int(wx)}_{int(wz)}", (3.40, 1.15, 0.48), g2b(wx, 5.15, wz), m["forged_steel"], bevel=0.006)
            b.add_box(f"ClerestoryGlass_{int(wx)}_{int(wz)}", (3.24, 1.00, 0.50), g2b(wx, 5.15, wz), m["glass_window"], bevel=0.002)
            for mx in [-0.95, 0.0, 0.95]:
                b.add_box(f"ClerestoryMullion_{int(wx)}_{int(wz)}_{int(mx*10)}", (0.06, 1.02, 0.52), g2b(wx + mx, 5.15, wz), m["forged_steel"], bevel=0.002)

    # Exterior Brick Masonry Skirt (Y = 0..1.55m) + Coping Ledge + Interior Peeling Olive Dado (Y = 0..1.62m)
    brick_ext_segs = [
        ("NorthBrick", (24.14, 1.54, 0.12), (0.0, 0.77, -7.98), (24.22, 0.10, 0.16), (0.0, 1.57, -7.98)),
        ("WestBrick", (0.12, 1.54, 15.80), (-11.98, 0.77, 0.0), (0.16, 0.10, 15.88), (-11.98, 1.57, 0.0)),
        ("EastBrick", (0.12, 1.54, 15.80), (11.98, 0.77, 0.0), (0.16, 0.10, 15.88), (11.98, 1.57, 0.0)),
        ("SouthBrickW", (3.45, 1.54, 0.12), (-10.22, 0.77, 7.98), (3.50, 0.10, 0.16), (-10.22, 1.57, 7.98)),
        ("SouthBrickMid", (7.45, 1.54, 0.12), (0.25, 0.77, 7.98), (7.50, 0.10, 0.16), (0.25, 1.57, 7.98)),
        ("SouthBrickE", (2.40, 1.54, 0.12), (10.75, 0.77, 7.98), (2.45, 0.10, 0.16), (10.75, 1.57, 7.98)),
    ]
    for bname, bsz, bloc, lsz, lloc in brick_ext_segs:
        b.add_box(f"{bname}Plinth", bsz, g2b(*bloc), m["brick_ochre"], bevel=0.012)
        b.add_box(f"{bname}Ledge", lsz, g2b(*lloc), m["concrete_dark"], bevel=0.008)

    dado_int_segs = [
        ("NorthDado", (23.16, 1.62, 0.08), (0.0, 0.81, -7.56), (23.18, 0.08, 0.10), (0.0, 1.64, -7.56)),
        ("WestDado", (0.08, 1.62, 15.16), (-11.56, 0.81, 0.0), (0.10, 0.08, 15.18), (-11.56, 1.64, 0.0)),
        ("EastDado", (0.08, 1.62, 15.16), (11.56, 0.81, 0.0), (0.10, 0.08, 15.18), (11.56, 1.64, 0.0)),
        ("SouthDadoW", (3.12, 1.62, 0.08), (-10.04, 0.81, 7.56), (3.14, 0.08, 0.10), (-10.04, 1.64, 7.56)),
        ("SouthDadoMid", (8.75, 1.62, 0.08), (0.825, 0.81, 7.56), (8.78, 0.08, 0.10), (0.825, 1.64, 7.56)),
        ("SouthDadoE", (4.75, 1.62, 0.08), (9.18, 0.81, 7.56), (4.78, 0.08, 0.10), (9.18, 1.64, 7.56)),
    ]
    for dname, dsz, dloc, trsz, trloc in dado_int_segs:
        b.add_box(f"{dname}Panel", dsz, g2b(*dloc), m["dado_olive"], bevel=0.006)
        b.add_box(f"{dname}Rail", trsz, g2b(*trloc), m["forged_steel"], bevel=0.004)

    # Exterior Rain Gutters, 4 Corner Downspouts, 380V Breaker Box & Gooseneck Floodlight Hoods
    for ez in [-8.32, 8.32]:
        b.add_box(f"RoofGutter_{'N' if ez < 0 else 'S'}", (24.90, 0.14, 0.16), g2b(0.0, 6.28, ez), m["forged_steel"], bevel=0.005)
    for dx in [-11.88, 11.88]:
        for dz in [-7.95, 7.95]:
            b.add_cyl(f"WHDownspout_{int(dx)}_{int(dz)}", 0.06, 6.25, g2b(dx, 3.125, dz), m["rusted_iron"], verts=10)
    # 380V Exterior Utility Cabinet + Conduits (X = +2.4, Y = 1.9, Z = +8.08)
    b.add_box("BreakerCabBody", (0.72, 0.96, 0.34), g2b(2.40, 2.05, 8.08), m["enamel_olive"], bevel=0.008)
    b.add_box("BreakerCabDoor", (0.64, 0.86, 0.06), g2b(2.40, 2.05, 8.26), m["hazard_yellow"], bevel=0.005)
    b.add_cyl("BreakerConduitA", 0.032, 3.80, g2b(2.22, 4.40, 8.04), m["forged_steel"], verts=8)
    b.add_cyl("BreakerConduitB", 0.032, 3.80, g2b(2.58, 4.40, 8.04), m["forged_steel"], verts=8)
    # Gooseneck Floodlight Hoods over South Yard & Loading Dock
    for lx, ly, lz in [(0.0, 6.38, 9.20), (-6.0, 6.20, 8.65), (6.0, 2.74, 8.75)]:
        b.add_box(f"ExtFloodArm_{int(lx*10)}", (0.10, 0.10, 1.35), g2b(lx, ly + 0.08, lz - 0.58), m["rusted_iron"], bevel=0.004)
        b.add_box(f"ExtFloodHood_{int(lx*10)}", (0.48, 0.16, 0.42), g2b(lx, ly, lz), m["enamel_olive"], rot=rot_g2b(22.0, 0.0, 0.0), bevel=0.006)
        b.add_box(f"ExtFloodLens_{int(lx*10)}", (0.38, 0.06, 0.30), g2b(lx, ly - 0.06, lz + 0.02), m["lamp_lens"], rot=rot_g2b(22.0, 0.0, 0.0), bevel=0.002)

    # Loading Dock Staging Cargo on Concrete Deck (Y=0.42 at X=+8.1, Z=+9.2)
    b.add_box("DockCrateBase", (1.20, 0.78, 0.96), g2b(8.15, 0.81, 9.15), m["wood_crate"], rot=rot_g2b(0.0, -8.0, 0.0), bevel=0.010)
    b.add_box("DockCrateTop", (0.86, 0.62, 0.74), g2b(8.10, 1.51, 9.10), m["wood_crate"], rot=rot_g2b(0.0, 14.0, 0.0), bevel=0.010)
    b.add_cyl("DockDrumBody", 0.29, 0.90, g2b(7.20, 0.87, 9.45), m["alarm_red"], verts=18, bevel=0.008)

    # Pitched Corrugated Steel Roof, Airtight East/West Roof Gables & 5 Interior Steel Trusses
    b.add_box("RoofSlopeNorth", (24.80, 0.22, 8.80), g2b(0.0, 7.02, -4.10), m["corrugated_cladding"], rot=rot_g2b(-9.5, 0.0, 0.0), bevel=0.010)
    b.add_box("RoofSlopeSouth", (24.80, 0.22, 8.80), g2b(0.0, 7.02, 4.10), m["corrugated_cladding"], rot=rot_g2b(9.5, 0.0, 0.0), bevel=0.010)
    b.add_box("RoofRidgeCap", (24.90, 0.18, 0.65), g2b(0.0, 7.78, 0.0), m["alarm_red"], bevel=0.006)
    for gx in [-11.79, 11.79]:
        gtag = "W" if gx < 0 else "E"
        b.add_box(f"RoofGableLow_{gtag}", (0.36, 0.68, 15.60), g2b(gx, 6.62, 0.0), m["corrugated_cladding"], bevel=0.008)
        b.add_box(f"RoofGableMid_{gtag}", (0.36, 0.58, 9.80), g2b(gx, 7.12, 0.0), m["corrugated_cladding"], bevel=0.008)
        b.add_box(f"RoofGablePeak_{gtag}", (0.36, 0.44, 4.40), g2b(gx, 7.52, 0.0), m["corrugated_cladding"], bevel=0.008)
    for tx in [-9.6, -4.8, 0.0, 4.8, 9.6]:
        b.add_box(f"RoofTrussTie_{int(tx*10)}", (0.22, 0.24, 15.20), g2b(tx, 6.20, 0.0), m["forged_steel"], bevel=0.005)
        b.add_box(f"RoofTrussKing_{int(tx*10)}", (0.20, 1.35, 0.22), g2b(tx, 6.95, 0.0), m["forged_steel"], bevel=0.004)
    # Interior hanging industrial luminaire housings + pendant drop rods
    for lx in [-6.0, 3.0, 8.2]:
        for lz in [-3.4, 3.4]:
            b.add_cyl(f"IntBayDrop_{int(lx*10)}_{int(lz*10)}", 0.025, 0.65, g2b(lx, 6.22, lz), m["forged_steel"], verts=8)
            b.add_box(f"IntBayLamp_{int(lx*10)}_{int(lz*10)}", (1.40, 0.14, 0.36), g2b(lx, 5.88, lz), m["enamel_olive"], bevel=0.004)
            b.add_box(f"IntBayLens_{int(lx*10)}_{int(lz*10)}", (1.28, 0.08, 0.26), g2b(lx, 5.81, lz), m["lamp_lens"], bevel=0.002)

    # Interior West Service Bay: Overhead Yellow Chain Hoist + Flush Pit Wheel Guides (drive-in clear X=-7.1..-4.9!)
    b.add_box("HoistTrackBeam", (10.20, 0.34, 0.26), g2b(-6.00, 5.35, -0.80), m["hazard_yellow"], bevel=0.008)
    for hx in [-10.80, -1.20]:
        b.add_box(f"HoistColumn_{int(hx*10)}", (0.28, 5.45, 0.28), g2b(hx, 2.725, -0.80), m["forged_steel"], bevel=0.006)
    b.add_box("HoistTrolleyCar", (0.64, 0.36, 0.44), g2b(-6.00, 5.05, -0.80), m["alarm_red"], bevel=0.008)
    b.add_cyl("HoistChainDrop", 0.025, 2.05, g2b(-6.00, 3.95, -0.80), m["chrome_steel"], verts=10)
    b.add_box("HoistHookBlock", (0.22, 0.28, 0.18), g2b(-6.00, 2.90, -0.80), m["hazard_yellow"], bevel=0.006)
    for gx in [-7.35, -4.65]:
        b.add_box(f"ServicePitCurb_{int(gx*100)}", (0.16, 0.06, 6.20), g2b(gx, 0.03, -0.60), m["hazard_yellow"], bevel=0.004)
    b.add_box("ServicePitGrate", (1.20, 0.02, 4.40), g2b(-6.00, 0.01, -0.60), m["forged_steel"], bevel=0.002)

    # Wheeled Red Service Tool Trolley near Lada Bay (-3.25, Z=-2.40) + Hand-Pump Barrel (-1.65, Z=-5.80)
    b.add_box("ToolTrolleyCab", (0.62, 0.78, 0.96), g2b(-3.25, 0.49, -2.40), m["alarm_red"], bevel=0.008)
    b.add_box("ToolTrolleyTopMat", (0.58, 0.04, 0.92), g2b(-3.25, 0.89, -2.40), m["rubber_black"], bevel=0.004)
    for cx_t in [-3.48, -3.02]:
        for cz_t in [-2.80, -2.00]:
            b.add_cyl(f"ToolTrolleyWheel_{int(cx_t*100)}_{int(cz_t*100)}", 0.065, 0.06, g2b(cx_t, 0.065, cz_t), m["rubber_black"], rot=rot_g2b(0.0, 0.0, 90.0), verts=10)
    b.add_cyl("MidBayOilDrum", 0.29, 0.90, g2b(-1.65, 0.45, -5.80), m["enamel_olive"], verts=18, bevel=0.008)
    b.add_cyl("BarrelHandPumpStem", 0.025, 0.75, g2b(-1.65, 1.25, -5.80), m["chrome_steel"], verts=10)

    # Interior East Half: 3 Heavy Bolted Pallet Racks + Wooden Crates + Spare Lada Tires + Metal Tins
    rack_specs = [(2.60, -4.60), (7.60, -4.60), (7.60, -0.40)]
    for r_idx, (rx, rz) in enumerate(rack_specs):
        for px in [-1.85, 0.0, 1.85]:
            for pz in [-0.55, 0.55]:
                b.add_box(f"RackPost_{r_idx}_{int(px*10)}_{int(pz*10)}", (0.09, 3.40, 0.09), g2b(rx + px, 1.70, rz + pz), m["enamel_olive"], bevel=0.004)
        for sy in [0.95, 2.15, 3.25]:
            b.add_box(f"RackShelf_{r_idx}_{int(sy*10)}", (3.85, 0.08, 1.22), g2b(rx, sy, rz), m["forged_steel"], bevel=0.004)
        b.add_box(f"RackCrateA_{r_idx}", (1.15, 0.78, 0.92), g2b(rx - 0.95, 1.38, rz), m["wood_crate"], bevel=0.010)
        b.add_box(f"RackCrateB_{r_idx}", (1.05, 0.72, 0.88), g2b(rx + 0.92, 2.55, rz), m["wood_crate"], bevel=0.010)
        b.add_box(f"RackOliveTin_{r_idx}", (0.64, 0.48, 0.56), g2b(rx - 0.92, 2.43, rz), m["enamel_olive"], bevel=0.006)
        b.add_torus(f"RackSpareTireA_{r_idx}", 0.25, 0.095, g2b(rx + 0.85, 1.09, rz), m["rubber_black"], major_segs=18, minor_segs=8)
        b.add_torus(f"RackSpareTireB_{r_idx}", 0.25, 0.095, g2b(rx + 0.85, 1.27, rz), m["rubber_black"], major_segs=18, minor_segs=8)

    # Mechanic Workbench at (X=+3.20, Z=+3.80) facing -X WEST toward the Lada Service Bay!
    b.add_box("WorkBenchTop", (0.92, 0.10, 2.60), g2b(3.20, 0.92, 3.80), m["wood_crate"], bevel=0.008)
    for bx in [2.82, 3.58]:
        for bz in [2.65, 4.95]:
            b.add_box(f"BenchLeg_{int(bx*100)}_{int(bz*100)}", (0.09, 0.88, 0.09), g2b(bx, 0.44, bz), m["forged_steel"], bevel=0.004)
    b.add_box("BenchViseBody", (0.34, 0.24, 0.28), g2b(2.86, 1.08, 2.86), m["forged_steel"], bevel=0.006)
    b.add_box("BenchToolBoard", (0.06, 1.15, 2.40), g2b(3.65, 1.54, 3.80), m["enamel_olive"], bevel=0.005)

    # 200L Soviet Steel Fuel/Oil Drum Clusters
    drum_coords = [
        (-10.40, -5.80, "alarm_red"), (-9.65, -5.80, "alarm_red"), (-10.02, -5.05, "enamel_olive"),
        (10.30, 5.20, "alarm_red"), (10.30, 4.35, "enamel_olive"), (9.45, 4.80, "rusted_iron"),
    ]
    for di, (dx, dz, dmat) in enumerate(drum_coords):
        b.add_cyl(f"DrumBody_{di}", 0.29, 0.90, g2b(dx, 0.45, dz), m[dmat], verts=20, bevel=0.008)
        b.add_cyl(f"DrumRimTop_{di}", 0.30, 0.04, g2b(dx, 0.89, dz), m["forged_steel"], verts=20)
        b.add_cyl(f"DrumRimMid_{di}", 0.30, 0.04, g2b(dx, 0.45, dz), m["forged_steel"], verts=20)

    res = b.finalize_and_export(out_path, "OMTSWarehouse", cube_size=1.0)
    print(f"[FORGE_OUTER] omts_warehouse parts={b.part_count} verify={res}")
    assert b.part_count >= 125, f"OMTS part_count={b.part_count} < 125"
    return b.part_count


def main() -> None:
    p1 = build_azs84_canopy_and_kiosk(os.path.join(SCRIPT_DIR, "soviet_azs84_canopy_and_kiosk.glb"))
    p2 = build_fuel_pump_nara27(os.path.join(SCRIPT_DIR, "soviet_fuel_pump_nara27.glb"))
    p3 = build_omts_warehouse_shell(os.path.join(SCRIPT_DIR, "soviet_omts_warehouse_shell.glb"))
    total = p1 + p2 + p3
    print(f"[FORGE_OUTER_ALL_OK] total_parts={total} across 3 Outer District CAD GLBs")


if __name__ == "__main__":
    main()
