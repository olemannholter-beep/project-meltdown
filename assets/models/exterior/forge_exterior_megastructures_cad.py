"""
Blender 5.3 headless CAD forge for Sector 84 Exterior Compound — Milestone 3 Megastructures.
Produces >=90-part beveled, UV/tangent-verified, single-sided GLB assemblies:
  - rbmk_cooling_tower_90m.glb      (90m hyperbolic concrete shell, 32 diagonal V-struts, basin, red/white bands)
  - hv_stepup_transformer_330kv.glb (330kV step-up transformer w/ finned radiators, conservator drum, 3x HV bushings)
  - hv_portal_gantry_330kv.glb      (18m steel lattice 330kV A-frame gantry w/ lightning spires & suspension insulators)
  - hv_breaker_isolator_330kv.glb   (330kV VVB-330 air-blast circuit breaker trio w/ compressed air receivers)

NOTE: CADBuilder.add_box(name, size, loc, ...) takes size in GODOT coordinates:
      size = (size_x, size_y_HEIGHT, size_z_DEPTH).

Run:
  C:/Program Files/Blender Foundation/Blender 5.3/blender.exe --background --python-exit-code 1 --python assets/models/exterior/forge_exterior_megastructures_cad.py
"""

import math
import os
import sys
import bpy
import bmesh
from mathutils import Vector

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from forge_exterior_perimeter_cad import CADBuilder, g2b, rot_g2b


OUT_DIR = SCRIPT_DIR


def megastructure_mats(b: CADBuilder) -> dict:
    return {
        "concrete_wall": b.make_mat("concrete_wall", (0.44, 0.46, 0.45, 1.0), metallic=0.04, roughness=0.86),
        "concrete_dark": b.make_mat("concrete_dark", (0.24, 0.26, 0.27, 1.0), metallic=0.05, roughness=0.90),
        "forged_steel": b.make_mat("forged_steel", (0.20, 0.23, 0.25, 1.0), metallic=0.80, roughness=0.38),
        "rusted_iron": b.make_mat("rusted_iron", (0.28, 0.16, 0.12, 1.0), metallic=0.60, roughness=0.66),
        "foil_duct": b.make_mat("foil_duct", (0.58, 0.62, 0.65, 1.0), metallic=0.82, roughness=0.34),
        "enamel_olive": b.make_mat("enamel_olive", (0.16, 0.23, 0.19, 1.0), metallic=0.26, roughness=0.46),
        "porcelain_white": b.make_mat("porcelain_white", (0.78, 0.76, 0.70, 1.0), metallic=0.05, roughness=0.22),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.85, 0.56, 0.08, 1.0), metallic=0.12, roughness=0.45),
        "alarm_red": b.make_mat("alarm_red", (0.68, 0.12, 0.10, 1.0), metallic=0.14, roughness=0.44),
        "boom_white": b.make_mat("boom_white", (0.82, 0.80, 0.72, 1.0), metallic=0.08, roughness=0.46),
        "brass": b.make_mat("brass", (0.64, 0.47, 0.18, 1.0), metallic=0.88, roughness=0.30),
        "plaque_pad": b.make_mat("plaque_pad", (0.10, 0.12, 0.11, 1.0), metallic=0.35, roughness=0.52),
        "basin_water": b.make_mat("basin_water", (0.05, 0.12, 0.15, 1.0), metallic=0.30, roughness=0.14),
        "beacon_red": b.make_mat(
            "beacon_red", (0.90, 0.12, 0.10, 1.0), metallic=0.10, roughness=0.20,
            emission=(1.0, 0.14, 0.12, 1.0), emission_strength=3.2
        ),
    }


def _tower_radius(y: float) -> float:
    # Mathematical hyperboloid: Y=8.5 -> R=27.5m, throat Y=70.0 -> R=16.2m, top Y=90.0 -> R=18.0m
    dy = y - 70.0
    b_scale = 44.83
    return 16.2 * math.sqrt(1.0 + (dy / b_scale) ** 2)


def _add_annular_shell_band(
    b: CADBuilder,
    name: str,
    y_bot: float,
    y_top: float,
    r_outer_fn,
    thick_bot: float,
    thick_top: float,
    mat,
    radial_segs: int = 36,
    v_steps: int = 3,
) -> None:
    """Watertight double-walled cylindrical/hyperbolic ring course with beveled lip seams."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()

    outer_rings = []
    inner_rings = []
    for vi in range(v_steps + 1):
        t = float(vi) / float(v_steps)
        yy = y_bot + (y_top - y_bot) * t
        ro = r_outer_fn(yy)
        th = thick_bot + (thick_top - thick_bot) * t
        ri = max(0.5, ro - th)
        o_ring = []
        i_ring = []
        for si in range(radial_segs):
            ang = math.tau * float(si) / float(radial_segs)
            ca, sa = math.cos(ang), math.sin(ang)
            o_ring.append(bm.verts.new(Vector(g2b(ca * ro, yy, sa * ro))))
            i_ring.append(bm.verts.new(Vector(g2b(ca * ri, yy, sa * ri))))
        outer_rings.append(o_ring)
        inner_rings.append(i_ring)

    # Outer & Inner skin faces
    for vi in range(v_steps):
        for si in range(radial_segs):
            nsi = (si + 1) % radial_segs
            bm.faces.new((outer_rings[vi][si], outer_rings[vi][nsi], outer_rings[vi + 1][nsi], outer_rings[vi + 1][si]))
            bm.faces.new((inner_rings[vi][nsi], inner_rings[vi][si], inner_rings[vi + 1][si], inner_rings[vi + 1][nsi]))

    # Bottom & Top annular caps for watertight manifold
    for si in range(radial_segs):
        nsi = (si + 1) % radial_segs
        bm.faces.new((inner_rings[0][si], outer_rings[0][si], outer_rings[0][nsi], inner_rings[0][nsi]))
        bm.faces.new((outer_rings[-1][si], inner_rings[-1][si], inner_rings[-1][nsi], outer_rings[-1][nsi]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.parent = b.root
    b.finalize_obj(obj, mat, bevel_width=0.0, segments=1)


def build_rbmk_cooling_tower_90m(out_path: str) -> None:
    """
    90m RBMK-1000 Hyperbolic Concrete Cooling Tower:
      - Cold-water catchment basin + rim wall + reflective water disc
      - 32 V-strut pier pairs (64 diagonal concrete columns, Y=1.8..8.8m)
      - 5 hyperbolic shell courses including Soviet red/white aviation warning bands
      - External circulating-water intake pipe risers, catwalk rings, ladder, and 4 red beacons
    """
    b = CADBuilder("RBMKCooingTower90m")
    m = megastructure_mats(b)

    # 1. Cold-water catchment basin floor, dark basin water & perimeter concrete curb rim
    b.add_cyl("BasinConcreteFloor", 28.80, 0.80, g2b(0.0, 0.40, 0.0), m["concrete_dark"], verts=36, bevel=0.02)
    b.add_cyl("BasinWaterSurface", 27.60, 0.16, g2b(0.0, 1.15, 0.0), m["basin_water"], verts=36, bevel=0.0)
    _add_annular_shell_band(b, "BasinRimWall", 0.0, 2.15, lambda _y: 28.80, 0.95, 0.95, m["concrete_wall"], radial_segs=36, v_steps=1)

    # 2. 32 Diagonal Concrete V-Strut Pier Pairs bridging basin rim (R=28.0, Y=1.8) to shell base (R=27.5, Y=8.8)
    n_pairs = 32
    for pi in range(n_pairs):
        a_mid = (pi + 0.5) * math.tau / n_pairs
        a_l = a_mid - (math.tau / n_pairs) * 0.44
        a_r = a_mid + (math.tau / n_pairs) * 0.44
        for side_tag, a_bot in [("L", a_l), ("R", a_r)]:
            p_bot = Vector((math.cos(a_bot) * 28.00, 1.85, math.sin(a_bot) * 28.00))
            p_top = Vector((math.cos(a_mid) * 27.35, 8.95, math.sin(a_mid) * 27.35))
            mid = (p_bot + p_top) * 0.5
            vec = (p_top - p_bot)
            length = vec.length
            dir_v = vec.normalized()
            up_q = Vector((0.0, 1.0, 0.0)).rotation_difference(dir_v)
            eul = up_q.to_euler("XYZ")
            b.add_box(
                f"VStrut_{pi}_{side_tag}",
                (0.58, length + 0.35, 0.58),
                g2b(mid.x, mid.y, mid.z),
                m["concrete_dark"],
                rot=rot_g2b(math.degrees(eul.x), math.degrees(eul.y), math.degrees(eul.z)),
                bevel=0.015,
            )

    # 3. Hyperbolic Concrete Shell in Weathered + Red/White Aviation Band Courses (Y=8.5..90.0m)
    _add_annular_shell_band(b, "ShellLowerLintel", 8.40, 11.40, _tower_radius, 0.78, 0.68, m["concrete_dark"], radial_segs=36, v_steps=2)
    _add_annular_shell_band(b, "ShellMainShaftA", 11.35, 42.00, _tower_radius, 0.66, 0.50, m["concrete_wall"], radial_segs=36, v_steps=6)
    _add_annular_shell_band(b, "ShellMainShaftB", 41.95, 72.00, _tower_radius, 0.50, 0.40, m["concrete_wall"], radial_segs=36, v_steps=6)
    _add_annular_shell_band(b, "ShellWarnBandRedA", 71.95, 78.00, _tower_radius, 0.40, 0.38, m["alarm_red"], radial_segs=36, v_steps=2)
    _add_annular_shell_band(b, "ShellWarnBandWhite", 77.95, 84.00, _tower_radius, 0.38, 0.36, m["boom_white"], radial_segs=36, v_steps=2)
    _add_annular_shell_band(b, "ShellWarnBandRedB", 83.95, 89.20, _tower_radius, 0.36, 0.40, m["alarm_red"], radial_segs=36, v_steps=2)
    _add_annular_shell_band(b, "ShellCrownCornice", 89.10, 90.20, lambda y: _tower_radius(y) + 0.42, 0.76, 0.76, m["concrete_dark"], radial_segs=36, v_steps=1)

    # 4. External Circulating-Water Intake Pipe Risers (4 West risers facing plant, X = -28..-29.5)
    for ii, ang_deg in enumerate([164.0, 174.0, 186.0, 196.0]):
        ang = math.radians(ang_deg)
        rx = math.cos(ang) * 29.20
        rz = math.sin(ang) * 29.20
        b.add_cyl(f"IntakeRiser_{ii}", 0.56, 7.60, g2b(rx, 3.80, rz), m["foil_duct"], verts=18, bevel=0.01)
        b.add_cyl(f"IntakeFlangeTop_{ii}", 0.70, 0.14, g2b(rx, 6.20, rz), m["rusted_iron"], verts=18)
        b.add_cyl(f"IntakeFlangeBot_{ii}", 0.70, 0.14, g2b(rx, 2.20, rz), m["rusted_iron"], verts=18)
        b.add_cyl(f"IntakeElbow_{ii}", 0.52, 2.60, g2b(rx + 1.15, 7.20, rz), m["foil_duct"], rot=rot_g2b(0.0, 0.0, 90.0), verts=16)

    # 5. Mid-height & Crown Exterior Catwalk Rings + Climbing Ladder + 4 Top Aviation Beacons
    _add_annular_shell_band(b, "CrownCatwalkRing", 88.20, 88.65, lambda y: _tower_radius(y) + 0.85, 0.80, 0.80, m["forged_steel"], radial_segs=36, v_steps=1)
    _add_annular_shell_band(b, "MidCatwalkRing", 48.00, 48.40, lambda y: _tower_radius(y) + 0.68, 0.65, 0.65, m["forged_steel"], radial_segs=36, v_steps=1)
    for bi in range(4):
        bang = bi * math.pi * 0.5
        br = _tower_radius(90.0) + 0.25
        bx, bz = math.cos(bang) * br, math.sin(bang) * br
        b.add_cyl(f"BeaconStalk_{bi}", 0.09, 1.40, g2b(bx, 90.80, bz), m["forged_steel"], verts=10)
        b.add_cyl(f"BeaconOrb_{bi}", 0.26, 0.38, g2b(bx, 91.65, bz), m["beacon_red"], verts=14)
        b.add_cyl(f"LightningRod_{bi}", 0.035, 3.20, g2b(bx * 0.99, 91.80, bz * 0.99), m["brass"], verts=8)

    # West entrance access stair ramp + bolted plaque pedestal on West basin apron (X=-30.0, Z=0.0)
    b.add_box("WestPlaqueStand", (0.42, 2.20, 2.80), g2b(-29.85, 1.10, 0.0), m["concrete_dark"], bevel=0.015)
    b.add_box("WestPlaquePad", (0.14, 1.25, 2.40), g2b(-30.12, 1.40, 0.0), m["plaque_pad"], bevel=0.006)
    b.add_box("WestPlaqueFrame", (0.12, 1.38, 2.54), g2b(-30.08, 1.40, 0.0), m["brass"], bevel=0.005)

    b.finalize_and_export(out_path, "CoolingTower90m", cube_size=1.0)


def build_hv_stepup_transformer_330kv(out_path: str) -> None:
    """
    330 kV Three-Phase Step-Up Power Transformer (ТДЦ-400000/330):
      - Oil-catchment concrete sump plinth & heavy steel rails
      - Ribbed olive-steel main tank, twin 12-fin radiator cooling banks + fans
      - Overhead cylindrical oil conservator drum on A-frame brackets + Buchholz breather
      - 3 tall 330 kV porcelain shedded bushings (-X toward switchyard) + 3 20 kV LV bushings (+X)
    """
    b = CADBuilder("HVStepUpTransformer330kV")
    m = megastructure_mats(b)

    # 1. Oil-catchment plinth & heavy rail beams
    b.add_box("OilSumpPlinth", (5.40, 0.42, 7.20), g2b(0.0, 0.21, 0.0), m["concrete_dark"], bevel=0.02)
    for rx in [-1.15, 1.15]:
        b.add_box(f"SkidRail_{int(rx*100)}", (0.24, 0.22, 6.20), g2b(rx, 0.50, 0.0), m["rusted_iron"], bevel=0.006)

    # 2. Main steel transformer tank + 12 structural stiffener ribs + bolted top lid
    b.add_box("MainTankBody", (2.85, 3.45, 5.40), g2b(0.0, 2.34, 0.0), m["enamel_olive"], bevel=0.025)
    b.add_box("MainTankCrownLid", (3.08, 0.18, 5.64), g2b(0.0, 4.14, 0.0), m["forged_steel"], bevel=0.01)
    for ri in range(7):
        rz = -2.25 + ri * 0.75
        b.add_box(f"TankRibW_{ri}", (0.14, 3.25, 0.14), g2b(-1.46, 2.34, rz), m["forged_steel"], bevel=0.005)
        b.add_box(f"TankRibE_{ri}", (0.14, 3.25, 0.14), g2b(1.46, 2.34, rz), m["forged_steel"], bevel=0.005)
    for bi in range(16):
        b.add_hex_bolt(f"LidBoltW_{bi}", 0.032, 0.06, g2b(-1.46, 4.26, -2.55 + bi * 0.34), m["brass"], rot=(0.0, 0.0, 0.0))

    # 3. Dual Finned Oil-Cooling Radiator Banks (North & South ends, Z = ±3.25) + 4 Cooling Fan Shrouds
    for side, sz in [("N", -3.15), ("S", 3.15)]:
        b.add_box(f"RadHeaderTop_{side}", (2.20, 0.18, 0.64), g2b(0.0, 3.72, sz), m["forged_steel"], bevel=0.006)
        b.add_box(f"RadHeaderBot_{side}", (2.20, 0.18, 0.64), g2b(0.0, 1.05, sz), m["forged_steel"], bevel=0.006)
        for fi in range(9):
            fx = -0.96 + fi * 0.24
            b.add_box(f"RadFin_{side}_{fi}", (0.045, 2.55, 0.68), g2b(fx, 2.38, sz), m["enamel_olive"], bevel=0.003)
        for fxi in [-0.55, 0.55]:
            b.add_cyl(f"CoolingFanShroud_{side}_{int(fxi*100)}", 0.36, 0.22, g2b(fxi, 2.35, sz + (-0.42 if sz < 0 else 0.42)), m["forged_steel"], rot=rot_g2b(90.0, 0.0, 0.0), verts=16)

    # 4. Overhead Cylindrical Oil Conservator Drum (Y=5.45m, spanning Z along tank shoulder) + A-Frame Brackets
    for bz in [-1.60, 1.60]:
        b.add_box(f"ConsBracket_{int(bz*10)}", (0.16, 1.25, 0.16), g2b(0.65, 4.78, bz), m["forged_steel"], bevel=0.005)
    b.add_cyl("OilConservatorDrum", 0.56, 3.90, g2b(0.65, 5.45, 0.0), m["enamel_olive"], rot=rot_g2b(90.0, 0.0, 0.0), verts=24, bevel=0.02)
    b.add_cyl("ConservatorPipe", 0.09, 1.35, g2b(0.32, 4.75, 0.0), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 26.0), verts=12)
    b.add_cyl("SilicaBreather", 0.11, 0.48, g2b(1.15, 4.85, -2.05), m["porcelain_white"], verts=14)

    # 5. Three Towering Cantilevered 330kV White Porcelain Bushings (-X side facing Switchyard)
    for pi, pz in enumerate([-1.95, 0.0, 1.95]):
        bx, by = -0.85, 4.25
        # Turret pedestal + canted 3.35m core + 7 shed insulator skirts + brass corona toroid
        b.add_cyl(f"HVTurret_{pi}", 0.34, 0.72, g2b(bx, by + 0.18, pz), m["enamel_olive"], verts=18)
        tilt = 14.0
        b.add_cyl(f"HVBushingCore_{pi}", 0.16, 3.25, g2b(bx - 0.38, by + 1.85, pz), m["porcelain_white"], rot=rot_g2b(0.0, 0.0, tilt), verts=18)
        for si in range(7):
            frac = (si + 0.5) / 7.0
            sx = bx - 0.38 - (frac - 0.5) * 3.10 * math.sin(math.radians(tilt))
            sy = by + 1.85 + (frac - 0.5) * 3.10 * math.cos(math.radians(tilt))
            sr = 0.34 - frac * 0.08
            b.add_cyl(f"HVShed_{pi}_{si}", sr, 0.09, g2b(sx, sy, pz), m["porcelain_white"], rot=rot_g2b(0.0, 0.0, tilt), verts=18)
        b.add_cyl(f"HVCoronaTip_{pi}", 0.11, 0.36, g2b(bx - 0.80, by + 3.55, pz), m["brass"], rot=rot_g2b(0.0, 0.0, tilt), verts=16)

    # Three 20kV LV Bushings on +X plant shoulder + Marshalling Control Kiosk
    for pi, pz in enumerate([-1.35, 0.0, 1.35]):
        b.add_cyl(f"LVBushing_{pi}", 0.12, 1.45, g2b(1.05, 4.85, pz), m["porcelain_white"], verts=14)
        b.add_cyl(f"LVClamp_{pi}", 0.06, 0.25, g2b(1.05, 5.65, pz), m["brass"], verts=12)
    b.add_box("ControlKiosk", (0.58, 1.55, 1.15), g2b(1.68, 1.45, 0.0), m["forged_steel"], bevel=0.008)
    b.add_box("DangerPlate330", (0.06, 0.44, 0.68), g2b(-1.52, 2.55, 0.0), m["hazard_yellow"], bevel=0.004)

    b.finalize_and_export(out_path, "HVTransformer330kV", cube_size=1.0)


def build_hv_portal_gantry_330kv(out_path: str) -> None:
    """
    18.0m Wide x 16.5m Tall Steel Lattice 330kV Switchyard Portal Gantry (ОРП-330 кВ):
      - Twin tapered lattice A-frame towers at Z=-8.8 and Z=+8.8
      - Horizontal 3D box-lattice crossbeam at Y=14.4..15.8m
      - Twin lightning arrestor spires rising to Y=20.2m
      - 3 hanging ribbed porcelain suspension insulator strings w/ brass corona rings
    """
    b = CADBuilder("HVPortalGantry330kV")
    m = megastructure_mats(b)

    # 1. Twin Tapered A-Frame Lattice Towers (Z = -8.8 and +8.8)
    for side, tz in [("N", -8.80), ("S", 8.80)]:
        b.add_box(f"TowerFooting_{side}", (2.60, 0.56, 1.80), g2b(0.0, 0.28, tz), m["concrete_dark"], bevel=0.015)
        for bi in range(4):
            b.add_hex_bolt(f"FootBolt_{side}_{bi}", 0.04, 0.08, g2b(-0.85 if bi < 2 else 0.85, 0.60, tz + (-0.50 if bi % 2 == 0 else 0.50)), m["brass"], rot=(0.0, 0.0, 0.0))

        # 4 inclined corner legs rising from Y=0.55 to Y=15.6m
        tiers = 6
        y0_t, y1_t = 0.55, 15.60
        dt = (y1_t - y0_t) / tiers
        for ti in range(tiers):
            ya = y0_t + ti * dt
            yb = ya + dt
            ym = (ya + yb) * 0.5
            rx = 0.92 - (ti / float(tiers)) * 0.44
            rz = 0.52 - (ti / float(tiers)) * 0.16
            for sx in [-1.0, 1.0]:
                for sz in [-1.0, 1.0]:
                    b.add_box(f"TowerLeg_{side}_{ti}_{int(sx)}_{int(sz)}", (0.12, dt + 0.06, 0.12), g2b(sx * rx, ym, tz + sz * rz), m["forged_steel"], rot=rot_g2b(0.0, 0.0, sx * 2.2), bevel=0.004)
            # Horizontal girts & X-diagonals
            b.add_box(f"GirtX_{side}_{ti}", (rx * 2.0, 0.08, 0.08), g2b(0.0, yb, tz - rz), m["forged_steel"], bevel=0.003)
            b.add_box(f"GirtXB_{side}_{ti}", (rx * 2.0, 0.08, 0.08), g2b(0.0, yb, tz + rz), m["forged_steel"], bevel=0.003)
            b.add_box(f"DiagFront_{side}_{ti}", (0.06, 2.75, 0.06), g2b(0.0, ym, tz - rz), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 26.0 if ti % 2 == 0 else -26.0), bevel=0.002)
            b.add_box(f"DiagBack_{side}_{ti}", (0.06, 2.75, 0.06), g2b(0.0, ym, tz + rz), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, -26.0 if ti % 2 == 0 else 26.0), bevel=0.002)

        # Twin 4.6m Lightning Arrestor Spires atop each A-frame tower (Y=15.6..20.2m)
        b.add_cone(f"LightningSpire_{side}", 0.22, 0.03, 4.60, g2b(0.0, 17.90, tz), m["forged_steel"], verts=8, bevel=0.002)
        b.add_cyl(f"LightningTip_{side}", 0.025, 0.65, g2b(0.0, 20.35, tz), m["brass"], verts=8)

    # 2. Horizontal Cross-Beam Truss spanning Z = -9.4..+9.4 at Y = 14.1..15.5m
    for bx in [-0.48, 0.48]:
        b.add_box(f"BeamBotChord_{int(bx*100)}", (0.14, 0.14, 19.20), g2b(bx, 14.10, 0.0), m["forged_steel"], bevel=0.004)
        b.add_box(f"BeamTopChord_{int(bx*100)}", (0.14, 0.14, 19.20), g2b(bx, 15.50, 0.0), m["forged_steel"], bevel=0.004)
        for bi in range(11):
            bz = -8.00 + bi * 1.60
            b.add_box(f"BeamPost_{int(bx*100)}_{bi}", (0.09, 1.40, 0.09), g2b(bx, 14.80, bz), m["forged_steel"], bevel=0.003)
            if bi < 10:
                b.add_box(f"BeamDiag_{int(bx*100)}_{bi}", (0.07, 2.12, 0.07), g2b(bx, 14.80, bz + 0.80), m["rusted_iron"], rot=rot_g2b(45.0 if bi % 2 == 0 else -45.0, 0.0, 0.0), bevel=0.002)

    # 3. Three Hanging Ribbed Porcelain Suspension Insulator Strings (Z = -5.6, 0.0, +5.6)
    for pi, pz in enumerate([-5.60, 0.0, 5.60]):
        b.add_box(f"InsulClamp_{pi}", (0.28, 0.22, 0.28), g2b(0.0, 13.95, pz), m["forged_steel"], bevel=0.004)
        b.add_cyl(f"InsulStem_{pi}", 0.08, 2.25, g2b(0.0, 12.75, pz), m["porcelain_white"], verts=14)
        for di in range(8):
            b.add_cyl(f"InsulDisc_{pi}_{di}", 0.22, 0.07, g2b(0.0, 13.55 - di * 0.24, pz), m["porcelain_white"], verts=16)
        b.add_torus(f"CoronaRing_{pi}", 0.34, 0.032, g2b(0.0, 11.65, pz), m["brass"], major_segs=20, minor_segs=6)
        b.add_box(f"PhaseTag_{pi}", (0.08, 0.34, 0.34), g2b(-0.56, 14.80, pz), m["hazard_yellow"], bevel=0.003)

    b.finalize_and_export(out_path, "HVPortalGantry330kV", cube_size=1.0)


def build_hv_breaker_isolator_330kv(out_path: str) -> None:
    """
    330 kV Air-Blast Circuit Breaker Trio (ВВБ-330):
      - Concrete equipment pad + 3 galvanized steel tripod pedestals (Z = -2.4, 0.0, +2.4)
      - Twin horizontal compressed-air blast tanks
      - 3 tall ribbed porcelain insulator columns topped w/ T-chamber air-blast interrupter heads & brass terminals
    """
    b = CADBuilder("HVBreakerIsolator330kV")
    m = megastructure_mats(b)

    b.add_box("BreakerPadConcrete", (2.60, 0.32, 6.80), g2b(0.0, 0.16, 0.0), m["concrete_dark"], bevel=0.015)

    # Twin horizontal compressed air receiver tanks along Z
    for tx in [-0.52, 0.52]:
        b.add_cyl(f"AirTank_{int(tx*100)}", 0.34, 5.60, g2b(tx, 0.85, 0.0), m["enamel_olive"], rot=rot_g2b(90.0, 0.0, 0.0), verts=20, bevel=0.015)
        for sz in [-2.20, 0.0, 2.20]:
            b.add_box(f"TankSaddle_{int(tx*100)}_{int(sz*10)}", (0.64, 0.42, 0.16), g2b(tx, 0.52, sz), m["forged_steel"], bevel=0.004)

    # Three Phase Vertical Porcelain Support Columns + Twin Horizontal Interrupter Heads
    for pi, pz in enumerate([-2.30, 0.0, 2.30]):
        b.add_box(f"PhaseBase_{pi}", (1.10, 0.14, 1.10), g2b(0.0, 1.25, pz), m["forged_steel"], bevel=0.006)
        for lx in [-0.36, 0.36]:
            for lz in [-0.36, 0.36]:
                b.add_box(f"SupportLeg_{pi}_{int(lx*10)}_{int(lz*10)}", (0.10, 0.96, 0.10), g2b(lx, 0.78, pz + lz), m["forged_steel"], bevel=0.003)
        b.add_cyl(f"SupportColumnCore_{pi}", 0.16, 3.40, g2b(0.0, 3.00, pz), m["porcelain_white"], verts=16)
        for ri in range(10):
            b.add_cyl(f"SupportColShed_{pi}_{ri}", 0.28, 0.07, g2b(0.0, 1.65 + ri * 0.31, pz), m["porcelain_white"], verts=16)
        # Central T-head valve manifold + twin horizontal interrupter chambers (X axis)
        b.add_box(f"InterrupterHub_{pi}", (0.58, 0.52, 0.52), g2b(0.0, 4.92, pz), m["forged_steel"], bevel=0.01)
        b.add_cyl(f"InterrupterChamberL_{pi}", 0.22, 1.45, g2b(-1.02, 4.92, pz), m["porcelain_white"], rot=rot_g2b(0.0, 0.0, 90.0), verts=16)
        b.add_cyl(f"InterrupterChamberR_{pi}", 0.22, 1.45, g2b(1.02, 4.92, pz), m["porcelain_white"], rot=rot_g2b(0.0, 0.0, 90.0), verts=16)
        for side_x in [-1.82, 1.82]:
            b.add_cyl(f"HVTerminalCap_{pi}_{int(side_x*10)}", 0.16, 0.28, g2b(side_x, 4.92, pz), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), verts=14)
        b.add_torus(f"HeadCoronaL_{pi}", 0.34, 0.028, g2b(-1.72, 4.92, pz), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), major_segs=18, minor_segs=6)
        b.add_torus(f"HeadCoronaR_{pi}", 0.34, 0.028, g2b(1.72, 4.92, pz), m["brass"], rot=rot_g2b(0.0, 0.0, 90.0), major_segs=18, minor_segs=6)

    # Central control cabinet + blast piping & hex bolts
    b.add_box("BreakerControlCab", (0.52, 1.25, 0.85), g2b(1.02, 0.96, 0.0), m["enamel_olive"], bevel=0.008)
    b.add_box("BreakerWarnPlate", (0.06, 0.32, 0.54), g2b(1.30, 1.15, 0.0), m["hazard_yellow"], bevel=0.003)
    for bi in range(12):
        b.add_hex_bolt(f"PadBolt_{bi}", 0.026, 0.04, g2b(-0.92 if bi < 6 else 0.92, 0.35, -2.8 + (bi % 6) * 1.1), m["brass"], rot=(0.0, 0.0, 0.0))

    b.finalize_and_export(out_path, "HVBreaker330kV", cube_size=1.0)


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    build_rbmk_cooling_tower_90m(os.path.join(OUT_DIR, "rbmk_cooling_tower_90m.glb"))
    build_hv_stepup_transformer_330kv(os.path.join(OUT_DIR, "hv_stepup_transformer_330kv.glb"))
    build_hv_portal_gantry_330kv(os.path.join(OUT_DIR, "hv_portal_gantry_330kv.glb"))
    build_hv_breaker_isolator_330kv(os.path.join(OUT_DIR, "hv_breaker_isolator_330kv.glb"))
    print("[FORGE_M3_OK] All 4 Milestone 3 Megastructure GLBs forged & verified cleanly!")


if __name__ == "__main__":
    main()
