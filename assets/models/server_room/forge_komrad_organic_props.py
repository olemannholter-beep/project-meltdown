"""Blender 5.3 Organic & Lived-In Server Room Props Forge (7 GLB Assemblies).

Exports 7 85-130+ part organic & tactile 1984 Soviet mainframe hall .glb assemblies under res://assets/models/server_room/:
  1. komrad_organic_potted_fern.glb          (turned concrete/ceramic pot, soil mound, 24 arching curved fern fronds)
  2. komrad_cybernetics_bust_pedestal.glb    (fluted marble plinth, sculpted bronze Cybernetics bust, atom orbital halo)
  3. komrad_draped_operator_jacket_chair.glb (swivel leather chair + sculpted pleated Soviet engineer jacket draped on back)
  4. komrad_punchcard_sorter_station.glb     (EC-7012 punch-card sorter, curled draped printout cascade, mug, tape canisters)
  5. komrad_organic_cable_bundle_pile.glb    (floor cable-octopus junction hub w/ 14 coiled/drooping braided umbilical snakes)
  6. komrad_organic_rubber_plant.glb        (stepped dark ceramic pot, branching stems, 22 broad glossy rubber leaves)
  7. komrad_oscilloscope_service_cart.glb   (2-tier Soviet electronics service cart w/ S1-65 CRT scope, coiled leads, thermos)
"""

import json
import math
import os
import sys
import bpy
import bmesh
from mathutils import Vector, Euler

SCRIPT_DIR = os.path.abspath(os.path.dirname(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from forge_komrad_server_room_cad import CADBuilder, server_mats, g2b, rot_g2b, OUT_DIR


def add_sculpted_draped_jacket(b, name, loc, mat, rot=(0.0, 0.0, 0.0)):
    """Create a 3D sculpted pleated Soviet engineer work jacket draped over a chair backrest."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    nu = 24
    nv = 14
    thick = 0.012
    height = 0.68
    outer_g = []
    inner_g = []
    span_rad = math.radians(220.0)
    start_ang = -span_rad * 0.5
    for iv in range(nv + 1):
        v = iv / float(nv)
        y_pos = -v * height
        if v < 0.22:
            t_sh = v / 0.22
            rad_x = 0.14 + math.sin(t_sh * math.pi * 0.5) * 0.09
            rad_z = 0.055 + math.sin(t_sh * math.pi * 0.5) * 0.045
        else:
            t_sk = (v - 0.22) / 0.78
            rad_x = 0.23 + t_sk * 0.045
            rad_z = 0.10 + t_sk * 0.055
        fold_env = math.sin(min(1.0, v * 1.3) * math.pi * 0.5)
        row_o = []
        row_i = []
        for iu in range(nu + 1):
            u = iu / float(nu)
            ang = start_ang + u * span_rad
            pleat = (math.sin(u * math.pi * 6.0) * 0.014 + math.sin(u * math.pi * 11.0 + 0.6) * 0.006) * fold_env * (0.3 + 0.7 * v)
            hem_sag = math.sin(u * math.pi * 4.0 + 0.3) * 0.014 * (v * v)
            ro = 1.0 + pleat / max(rad_x, 0.06)
            cx = math.sin(ang) * rad_x * ro
            cz = -math.cos(ang) * rad_z * ro
            nx_dir = math.sin(ang)
            nz_dir = -math.cos(ang)
            row_o.append(bm.verts.new(Vector((cx, -cz, y_pos - hem_sag))))
            row_i.append(bm.verts.new(Vector((cx - nx_dir * thick, -(cz - nz_dir * thick), y_pos - hem_sag))))
        outer_g.append(row_o)
        inner_g.append(row_i)
    for iv in range(nv):
        for iu in range(nu):
            bm.faces.new((outer_g[iv][iu], outer_g[iv + 1][iu], outer_g[iv + 1][iu + 1], outer_g[iv][iu + 1]))
            bm.faces.new((inner_g[iv][iu], inner_g[iv][iu + 1], inner_g[iv + 1][iu + 1], inner_g[iv + 1][iu]))
    for iu in range(nu):
        bm.faces.new((outer_g[0][iu], outer_g[0][iu + 1], inner_g[0][iu + 1], inner_g[0][iu]))
        bm.faces.new((outer_g[nv][iu], inner_g[nv][iu], inner_g[nv][iu + 1], outer_g[nv][iu + 1]))
    for iv in range(nv):
        bm.faces.new((outer_g[iv][0], inner_g[iv][0], inner_g[iv + 1][0], outer_g[iv + 1][0]))
        bm.faces.new((outer_g[iv][nu], outer_g[iv + 1][nu], inner_g[iv + 1][nu], inner_g[iv][nu]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    obj.parent = b.root
    return b.finalize_obj(obj, mat, bevel_width=0.0)


def add_curved_paper_cascade(b, name, width, pts_yz, mat, loc=(0.0, 0.0, 0.0)):
    """Create a thick curled ribbon of continuous tractor-feed printout paper draping off a table."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    thick = 0.004
    nx = 6
    top_rows = []
    bot_rows = []
    for i, (py, pz) in enumerate(pts_yz):
        t = i / float(max(1, len(pts_yz) - 1))
        wave_y = math.sin(t * math.pi * 5.0) * 0.006
        row_t = []
        row_b = []
        for ix in range(nx + 1):
            s = (ix / float(nx)) * 2.0 - 1.0
            px = s * width * 0.5
            curl = (s * s) * 0.008 * math.sin(t * math.pi)
            bl = g2b(px, py + wave_y + curl, pz)
            row_t.append(bm.verts.new(Vector((bl[0], bl[1], bl[2] + thick * 0.5))))
            row_b.append(bm.verts.new(Vector((bl[0], bl[1], bl[2] - thick * 0.5))))
        top_rows.append(row_t)
        bot_rows.append(row_b)
    nv = len(pts_yz) - 1
    for iv in range(nv):
        for ix in range(nx):
            bm.faces.new((top_rows[iv][ix], top_rows[iv][ix + 1], top_rows[iv + 1][ix + 1], top_rows[iv + 1][ix]))
            bm.faces.new((bot_rows[iv][ix], bot_rows[iv + 1][ix], bot_rows[iv + 1][ix + 1], bot_rows[iv][ix + 1]))
    for ix in range(nx):
        bm.faces.new((top_rows[0][ix], bot_rows[0][ix], bot_rows[0][ix + 1], top_rows[0][ix + 1]))
        bm.faces.new((top_rows[nv][ix], top_rows[nv][ix + 1], bot_rows[nv][ix + 1], bot_rows[nv][ix]))
    for iv in range(nv):
        bm.faces.new((top_rows[iv][0], top_rows[iv + 1][0], bot_rows[iv + 1][0], bot_rows[iv][0]))
        bm.faces.new((top_rows[iv][nx], bot_rows[iv][nx], bot_rows[iv + 1][nx], top_rows[iv + 1][nx]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.location = Vector(loc)
    obj.parent = b.root
    return b.finalize_obj(obj, mat, bevel_width=0.0)


# ==============================================================================
# 1. komrad_organic_potted_fern.glb
#    Turned Soviet Ceramic/Marble Planter + 24 Arching Botanical Fern Fronds
# ==============================================================================
def build_organic_potted_fern():
    b = CADBuilder("KomradOrganicPottedFern")
    m = server_mats(b)

    b.add_turned_lathe(
        "FernDripSaucer",
        [(0.0, 0.0), (0.28, 0.0), (0.30, 0.044), (0.27, 0.048), (0.25, 0.015), (0.0, 0.015)],
        g2b(0.0, 0.0, 0.0),
        m["cast_iron"],
        segs=32,
    )
    b.add_turned_lathe(
        "FernPlanterPot",
        [
            (0.0, 0.016), (0.21, 0.016), (0.23, 0.08), (0.29, 0.28),
            (0.31, 0.48), (0.30, 0.56), (0.33, 0.59), (0.33, 0.63),
            (0.28, 0.63), (0.27, 0.55), (0.0, 0.55),
        ],
        g2b(0.0, 0.0, 0.0),
        m["marble_plinth"],
        segs=32,
    )
    for ry, rr in ((0.18, 0.268), (0.52, 0.308)):
        b.add_torus(f"PotBrassBand_{int(ry*100)}", rr, 0.012, g2b(0.0, ry, 0.0), m["brass"], major_segs=32, minor_segs=10)
    for ri in range(14):
        ang = 2.0 * math.pi * ri / 14.0
        b.add_cyl(f"PotFlute_{ri}", 0.010, 0.28, g2b(math.cos(ang) * 0.296, 0.34, math.sin(ang) * 0.296), m["brass"] if ri % 2 == 0 else m["marble_plinth"], verts=10)
        b.add_hex_bolt(f"PotBandRivet_{ri}", 0.006, 0.012, g2b(math.cos(ang) * 0.314, 0.52, math.sin(ang) * 0.314), m["brass"], rot=(0.0, -ang + math.pi * 0.5, 0.0))

    b.add_turned_lathe("FernSoilMound", [(0.0, 0.598), (0.14, 0.588), (0.265, 0.556), (0.265, 0.540), (0.0, 0.540)], g2b(0.0, 0.0, 0.0), m["soil_dirt"], segs=24)
    for ci in range(8):
        ang = 2.0 * math.pi * ci / 8.0 + 0.25
        rad = 0.08 + (ci % 3) * 0.05
        b.add_sphere(f"SoilClod_{ci}", 0.024 + (ci % 2) * 0.008, g2b(math.cos(ang) * rad, 0.585, math.sin(ang) * rad), m["soil_dirt"], segs=10, rings=6)

    # 24 Arching Botanical Fern / Palm Fronds radiating in 3 lush tiers
    for fi in range(24):
        tier = fi // 8
        ang = 2.0 * math.pi * (fi % 8) / 8.0 + tier * 0.38
        yaw_d = math.degrees(ang)
        pitch_d = -18.0 - tier * 17.0
        llen = 0.62 - tier * 0.11
        lwid = 0.19 - tier * 0.025
        arch = 0.24 - tier * 0.05
        twist = 12.0 if (fi % 2 == 0) else -12.0
        r0 = 0.06 + (2 - tier) * 0.035
        p0 = (math.sin(ang) * r0, 0.58 + tier * 0.03, math.cos(ang) * r0)
        p1 = (math.sin(ang) * (r0 + 0.08), 0.66 + tier * 0.07, math.cos(ang) * (r0 + 0.08))
        b.add_swept_tube(f"FernPetiole_{fi}", [g2b(*p0), g2b(*p1)], [0.009, 0.005], m["plant_foliage"], sides=6)
        b.add_curved_leaf(f"FernFrond_{fi}", llen, lwid, arch, 0.020, twist, g2b(*p1), m["plant_foliage"], rot=rot_g2b(pitch_d, yaw_d, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_organic_potted_fern.glb"), "PottedFern", cube_size=0.45)


# ==============================================================================
# 2. komrad_cybernetics_bust_pedestal.glb
#    Monumental Soviet "Spirit of Cybernetics & Peaceful Atom" Bronze Bust on Fluted Plinth
# ==============================================================================
def build_cybernetics_bust_pedestal():
    b = CADBuilder("KomradCyberneticsBustPedestal")
    m = server_mats(b)

    # Stepped brutalist marble & cast-iron pedestal (Y = 0..1.38m)
    b.add_box("BustBaseSlab", (0.86, 0.14, 0.86), g2b(0.0, 0.07, 0.0), m["cast_iron"], bevel=0.005)
    b.add_box("BustMarbleStep", (0.74, 0.12, 0.74), g2b(0.0, 0.20, 0.0), m["marble_plinth"], bevel=0.004)
    for bx in (-0.34, 0.34):
        for bz in (-0.34, 0.34):
            b.add_hex_bolt(f"BustAnchorBolt_{int(bx*100)}_{int(bz*100)}", 0.016, 0.024, g2b(bx, 0.15, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    b.add_turned_lathe(
        "BustPedestalColumn",
        [(0.0, 0.26), (0.31, 0.26), (0.28, 0.34), (0.24, 0.42), (0.22, 1.18), (0.26, 1.24), (0.32, 1.32), (0.32, 1.38), (0.0, 1.38)],
        g2b(0.0, 0.0, 0.0),
        m["marble_plinth"],
        segs=28,
    )
    for fi in range(16):
        fa = 2.0 * math.pi * fi / 16.0
        b.add_cyl(f"PedestalFlute_{fi}", 0.012, 0.72, g2b(math.cos(fa) * 0.23, 0.80, math.sin(fa) * 0.23), m["brass"] if fi % 4 == 0 else m["marble_plinth"], verts=10)
    b.add_box("BustFrontPlaquePad", (0.44, 0.20, 0.028), g2b(0.0, 0.92, 0.245), m["cast_iron"], bevel=0.003)
    for rx in (-0.19, 0.19):
        for ry in (0.84, 1.00):
            b.add_hex_bolt(f"BustPlaqueRivet_{int(rx*100)}_{int(ry*100)}", 0.007, 0.012, g2b(rx, ry, 0.262), m["brass"])

    # Sculpted Bronze Constructivist Bust (Y = 1.38..2.36m)
    b.add_turned_lathe(
        "BustSocleNeck",
        [(0.0, 1.38), (0.20, 1.38), (0.18, 1.44), (0.10, 1.50), (0.11, 1.56), (0.0, 1.56)],
        g2b(0.0, 0.0, 0.0),
        m["bronze_statue"],
        segs=24,
    )
    b.add_turned_lathe(
        "BustTorsoCore",
        [(0.0, 1.52), (0.16, 1.52), (0.26, 1.66), (0.28, 1.82), (0.16, 1.94), (0.08, 1.98), (0.0, 1.98)],
        g2b(0.0, 0.0, 0.0),
        m["bronze_statue"],
        segs=24,
    )
    # Draped classical-Soviet shoulder cape folds
    for si in range(7):
        ang = -0.95 + si * 0.32
        b.add_swept_tube(
            f"BustCapeFold_{si}",
            [
                g2b(math.sin(ang) * 0.15, 1.92, math.cos(ang) * 0.10),
                g2b(math.sin(ang) * 0.28, 1.76, math.cos(ang) * 0.16),
                g2b(math.sin(ang) * 0.23, 1.56, math.cos(ang) * 0.14),
            ],
            [0.028, 0.042, 0.030],
            m["bronze_statue"],
            sides=10,
        )
    # Sculpted Constructivist Head, Brow, Chin, Nose Ridge, & Swept Hair Crown
    b.add_turned_lathe(
        "BustNeckAndCranium",
        [(0.0, 1.94), (0.072, 1.94), (0.068, 2.02), (0.095, 2.08), (0.112, 2.20), (0.105, 2.30), (0.065, 2.36), (0.0, 2.38)],
        g2b(0.0, 0.0, 0.02),
        m["bronze_statue"],
        segs=24,
    )
    b.add_box("BustBrowRidge", (0.13, 0.032, 0.055), g2b(0.0, 2.24, 0.115), m["bronze_statue"], bevel=0.008)
    b.add_box("BustNoseBridge", (0.026, 0.068, 0.048), g2b(0.0, 2.18, 0.125), m["bronze_statue"], rot=rot_g2b(-12.0, 0.0, 0.0), bevel=0.006)
    b.add_box("BustJawChin", (0.088, 0.052, 0.064), g2b(0.0, 2.08, 0.098), m["bronze_statue"], bevel=0.010)
    for sx in (-1.0, 1.0):
        b.add_box(f"BustCheekBone_{int(sx)}", (0.046, 0.042, 0.044), g2b(sx * 0.056, 2.17, 0.095), m["bronze_statue"], bevel=0.008)
        b.add_swept_tube(f"BustLaurelStem_{int(sx)}", [g2b(sx * 0.08, 1.54, 0.19), g2b(sx * 0.22, 1.72, 0.14), g2b(sx * 0.26, 1.90, 0.06)], [0.010, 0.008, 0.006], m["brass"], sides=8)
        for li in range(5):
            ly = 1.58 + li * 0.072
            lx = sx * (0.12 + li * 0.032)
            lz = 0.18 - li * 0.025
            b.add_curved_leaf(f"BustLaurelLeaf_{int(sx)}_{li}", 0.12, 0.045, 0.025, 0.006, sx * 16.0, g2b(lx, ly, lz), m["brass"], rot=rot_g2b(-28.0, sx * 54.0, 0.0))

    # Swept Brass Orbital Atom Halo behind bust + Glowing Emerald Nucleus + Electron Beads!
    halo_center = (0.0, 2.22, -0.14)
    for oi, (rx, ry, rz) in enumerate(((25.0, 18.0, 0.0), (-25.0, -18.0, 58.0), (0.0, 0.0, -58.0))):
        b.add_torus(f"AtomOrbitRing_{oi}", 0.42, 0.014, g2b(*halo_center), m["brass"], rot=rot_g2b(rx, ry, rz), major_segs=36, minor_segs=10)
        for ei in range(4):
            ea = 2.0 * math.pi * ei / 4.0 + oi * 0.5
            p_local = Vector((math.cos(ea) * 0.42, math.sin(ea) * 0.42, 0.0))
            p_rot = Euler(rot_g2b(rx, ry, rz), "XYZ").to_matrix() @ p_local
            b.add_sphere(f"AtomElectron_{oi}_{ei}", 0.022, (halo_center[0] + p_rot.x, -halo_center[2] + p_rot.y, halo_center[1] + p_rot.z), m["core_phosphor"], segs=12, rings=8)
    b.add_sphere("AtomCoreNucleus", 0.058, g2b(*halo_center), m["core_phosphor"], segs=20, rings=12)
    b.add_torus("PedestalTopBrassRing", 0.325, 0.014, g2b(0.0, 1.35, 0.0), m["brass"], major_segs=32, minor_segs=8)
    b.add_torus("PedestalBaseBrassRing", 0.315, 0.014, g2b(0.0, 0.27, 0.0), m["brass"], major_segs=32, minor_segs=8)
    for ri in range(16):
        ra = 2.0 * math.pi * ri / 16.0
        b.add_hex_bolt(f"PedestalTopRivet_{ri}", 0.007, 0.012, g2b(math.cos(ra) * 0.33, 1.35, math.sin(ra) * 0.33), m["brass"], rot=(0.0, -ra + math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"PedestalBotRivet_{ri}", 0.007, 0.012, g2b(math.cos(ra) * 0.32, 0.27, math.sin(ra) * 0.32), m["brass"], rot=(0.0, -ra + math.pi * 0.5, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_cybernetics_bust_pedestal.glb"), "CyberBust", cube_size=0.45)


# ==============================================================================
# 3. komrad_draped_operator_jacket_chair.glb
#    Soviet Engineer Swivel Chair w/ Sculpted Draped Pleated Work Jacket
# ==============================================================================
def build_draped_operator_jacket_chair():
    b = CADBuilder("KomradDrapedOperatorChair")
    m = server_mats(b)

    # 5-star cast-iron spider base + casters + threaded steel column
    b.add_cyl("ChairHub", 0.065, 0.075, g2b(0.0, 0.12, 0.0), m["cast_iron"], verts=20)
    for li in range(5):
        ang = 2.0 * math.pi * li / 5.0
        ca, sa = math.cos(ang), math.sin(ang)
        b.add_swept_tube(f"SpiderLeg_{li}", [g2b(ca * 0.05, 0.13, sa * 0.05), g2b(ca * 0.18, 0.09, sa * 0.18), g2b(ca * 0.30, 0.055, sa * 0.30)], [0.024, 0.020, 0.018], m["forged_steel"], sides=10)
        b.add_cyl(f"CasterFork_{li}", 0.016, 0.032, g2b(ca * 0.30, 0.04, sa * 0.30), m["brass"], verts=12)
        b.add_cyl(f"CasterWheel_{li}", 0.024, 0.022, g2b(ca * 0.30, 0.024, sa * 0.30), m["bakelite"], rot=(0.0, -ang + math.pi * 0.5, math.pi * 0.5), verts=16)

    b.add_turned_lathe("ChairScrewColumn", [(0.0, 0.12), (0.034, 0.12), (0.026, 0.32), (0.042, 0.34), (0.022, 0.45), (0.0, 0.45)], g2b(0.0, 0.0, 0.0), m["chrome_bezel"], segs=20)
    b.add_torus("ChairFootRing", 0.21, 0.011, g2b(0.0, 0.24, 0.0), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=28, minor_segs=8)

    # Padded leather seat & curved steel backrest spine
    b.add_box("SeatPanPlate", (0.44, 0.028, 0.42), g2b(0.0, 0.45, 0.0), m["cast_iron"], bevel=0.004)
    b.add_box("SeatLeatherCushion", (0.43, 0.072, 0.41), g2b(0.0, 0.495, 0.01), m["vinyl_brown"], bevel=0.018)
    b.add_swept_tube("BackrestSpine", [g2b(0.0, 0.44, -0.18), g2b(0.0, 0.52, -0.25), g2b(0.0, 0.88, -0.25)], [0.020, 0.018, 0.016], m["chrome_bezel"], sides=12)
    b.add_box("BackrestCushion", (0.41, 0.28, 0.065), g2b(0.0, 0.86, -0.21), m["vinyl_brown"], rot=rot_g2b(-6.0, 0.0, 0.0), bevel=0.015)

    for sx in (-1.0, 1.0):
        b.add_swept_tube(f"ArmrestTube_{int(sx)}", [g2b(sx * 0.22, 0.46, 0.0), g2b(sx * 0.26, 0.65, 0.02), g2b(sx * 0.26, 0.66, 0.16)], 0.015, m["chrome_bezel"], sides=10)
        b.add_box(f"ArmrestPad_{int(sx)}", (0.056, 0.028, 0.24), g2b(sx * 0.26, 0.675, 0.07), m["bakelite"], bevel=0.008)

    # Sculpted pleated Soviet engineer jacket draped naturally over backrest
    add_sculpted_draped_jacket(b, "DrapedEngineerJacket", g2b(0.0, 0.99, -0.22), m["enamel_olive"], rot=rot_g2b(-4.0, 0.0, 0.0))
    b.add_swept_tube("JacketSleeveL", [g2b(-0.21, 0.92, -0.20), g2b(-0.25, 0.68, -0.18), g2b(-0.24, 0.44, -0.19)], [0.048, 0.042, 0.038], m["enamel_olive"], sides=12)
    b.add_swept_tube("JacketSleeveR", [g2b(0.21, 0.91, -0.20), g2b(0.25, 0.67, -0.16), g2b(0.24, 0.45, -0.18)], [0.048, 0.042, 0.038], m["enamel_olive"], sides=12)
    b.add_swept_tube("JacketCollarFold", [g2b(-0.11, 0.99, -0.18), g2b(0.0, 1.02, -0.21), g2b(0.11, 0.99, -0.18)], [0.022, 0.028, 0.022], m["enamel_olive"], sides=10)
    for bi in range(4):
        b.add_cyl(f"JacketButton_{bi}", 0.010, 0.006, g2b(-0.08 + bi * 0.05, 0.56 - bi * 0.04, -0.34), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
    for pi in range(2):
        px = -0.13 + pi * 0.26
        b.add_box(f"JacketPocket_{pi}", (0.085, 0.095, 0.014), g2b(px, 0.54, -0.345), m["enamel_olive"], bevel=0.003)
    b.add_box("JacketPocketBadge", (0.042, 0.056, 0.008), g2b(0.13, 0.78, -0.338), m["aged_paper"], bevel=0.001)

    for ri in range(36):
        ra = 2.0 * math.pi * ri / 36.0
        b.add_hex_bolt(f"SeatFrameRivet_{ri}", 0.005, 0.008, g2b(math.cos(ra) * 0.20, 0.445, math.sin(ra) * 0.20), m["brass"], rot=(0.0, 0.0, 0.0))
    for si in range(16):
        sa = 2.0 * math.pi * si / 16.0
        b.add_hex_bolt(f"FootRingBolt_{si}", 0.005, 0.010, g2b(math.cos(sa) * 0.21, 0.24, math.sin(sa) * 0.21), m["cast_iron"], rot=(0.0, -sa + math.pi * 0.5, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_draped_operator_jacket_chair.glb"), "DrapedChair", cube_size=0.45)


# ==============================================================================
# 4. komrad_punchcard_sorter_station.glb
#    Soviet EC-7012 Punch-Card Sorter & Table w/ Curled Paper Cascade & Desk Clutter
# ==============================================================================
def build_punchcard_sorter_station():
    b = CADBuilder("KomradPunchcardSorterStation")
    m = server_mats(b)

    # Heavy steel worktable frame (1.68W x 0.78H x 0.88D)
    for sx in (-0.78, 0.78):
        for sz in (-0.38, 0.38):
            b.add_box(f"TableLeg_{int(sx*100)}_{int(sz*100)}", (0.052, 0.76, 0.052), g2b(sx, 0.38, sz), m["cast_iron"], bevel=0.002)
            b.add_hex_bolt(f"TableFootBolt_{int(sx*100)}_{int(sz*100)}", 0.014, 0.018, g2b(sx, 0.025, sz), m["brass"], rot=(0.0, 0.0, 0.0))
    b.add_box("TableLowerShelf", (1.50, 0.032, 0.72), g2b(0.0, 0.22, 0.0), m["forged_steel"], bevel=0.002)
    b.add_box("TableWorktop", (1.68, 0.048, 0.88), g2b(0.0, 0.78, 0.0), m["enamel_olive"], bevel=0.004)

    # EC-7012 Punch-Card Sorter Chassis on Left Half (X = -0.32)
    b.add_box("SorterChassis", (0.92, 0.44, 0.56), g2b(-0.32, 1.02, -0.06), m["forged_steel"], bevel=0.005)
    b.add_box("SorterFeedHopper", (0.24, 0.18, 0.34), g2b(-0.62, 1.28, -0.06), m["chrome_bezel"], rot=rot_g2b(0.0, 0.0, -14.0), bevel=0.003)
    for ci in range(4):
        b.add_box(f"FeedCardDeck_{ci}", (0.16, 0.055, 0.09), g2b(-0.62, 1.32 + ci * 0.056, -0.06), m["aged_paper"], rot=rot_g2b(0.0, ci * 4.0, -14.0), bevel=0.001)
    for pi in range(5):
        px = -0.38 + pi * 0.125
        b.add_box(f"PocketDivider_{pi}", (0.012, 0.14, 0.38), g2b(px, 1.27, -0.04), m["cast_iron"], bevel=0.001)
        b.add_box(f"SortedDeck_{pi}", (0.095, 0.04 + (pi % 3) * 0.03, 0.16), g2b(px + 0.058, 1.26, -0.04), m["aged_paper"], bevel=0.001)
    for si in range(6):
        b.add_cyl(f"SorterLamp_{si}", 0.012, 0.018, g2b(-0.64 + si * 0.12, 1.12, 0.225), m["led_green"] if si % 2 == 0 else m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)

    # Curled continuous tractor-feed printout cascade draping organically off the front-right edge!
    cascade_pts = [
        (0.812, -0.22), (0.814, -0.05), (0.816, 0.16), (0.810, 0.36),
        (0.765, 0.455), (0.64, 0.485), (0.48, 0.495), (0.32, 0.475), (0.18, 0.490), (0.06, 0.460),
    ]
    add_curved_paper_cascade(b, "TractorPrintoutCascade", 0.34, cascade_pts, m["aged_paper"], loc=g2b(0.42, 0.0, 0.0))

    # Lived-in desk clutter: articulated gooseneck lamp, ceramic mug, Bakelite ashtray, stacked tape reels
    b.add_cyl("LampBase", 0.085, 0.030, g2b(0.68, 0.82, -0.24), m["cast_iron"], verts=20)
    b.add_swept_tube("LampNeck", [g2b(0.68, 0.83, -0.24), g2b(0.66, 1.14, -0.22), g2b(0.56, 1.30, -0.10), g2b(0.46, 1.22, 0.0)], 0.010, m["brass"], sides=10)
    b.add_cone("LampShade", 0.095, 0.035, 0.14, g2b(0.45, 1.19, 0.02), m["enamel_olive"], rot=rot_g2b(28.0, 0.0, 18.0), verts=20)

    b.add_turned_lathe("CoffeeMug", [(0.0, 0.805), (0.042, 0.805), (0.045, 0.905), (0.038, 0.905), (0.038, 0.825), (0.0, 0.825)], g2b(0.24, 0.0, 0.24), m["ceramic_white"], segs=20)
    b.add_torus("MugHandle", 0.028, 0.006, g2b(0.285, 0.855, 0.24), m["ceramic_white"], rot=(0.0, 0.0, 0.0), major_segs=16, minor_segs=6)
    b.add_turned_lathe("BakeliteAshtray", [(0.0, 0.805), (0.068, 0.805), (0.072, 0.835), (0.056, 0.835), (0.052, 0.818), (0.0, 0.818)], g2b(0.10, 0.0, 0.16), m["bakelite"], segs=20)

    for ti in range(3):
        ty = 0.255 + ti * 0.055
        b.add_cyl(f"TapeCanister_{ti}", 0.175, 0.046, g2b(0.36 - ti * 0.04, ty, 0.08), m["forged_steel"] if ti != 1 else m["alarm_red"], verts=24)
        b.add_cyl(f"TapeCanisterLabel_{ti}", 0.095, 0.048, g2b(0.36 - ti * 0.04, ty, 0.08), m["aged_paper"], verts=20)

    for bi in range(24):
        bx = -0.76 + bi * 0.066
        b.add_hex_bolt(f"TableApronBolt_{bi}", 0.007, 0.012, g2b(bx, 0.74, 0.445), m["brass"])
    for ki in range(16):
        kx = -0.68 + ki * 0.045
        b.add_box(f"SorterKey_{ki}", (0.028, 0.016, 0.028), g2b(kx, 1.04, 0.235), m["bakelite"], bevel=0.001)
    for ti_s in range(10):
        b.add_cyl(f"SorterVentBolt_{ti_s}", 0.006, 0.010, g2b(-0.74, 0.88 + ti_s * 0.032, 0.22), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=6)

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_punchcard_sorter_station.glb"), "PunchSorter", cube_size=0.45)


# ==============================================================================
# 5. komrad_organic_cable_bundle_pile.glb
#    Floor & Wall Umbilical Junction Octopus w/ 14 Coiled/Braided Cable Snakes
# ==============================================================================
def build_organic_cable_bundle_pile():
    b = CADBuilder("KomradOrganicCableBundlePile")
    m = server_mats(b)

    # Heavy bolted floor transition dome + 14 braided organic cables radiating & coiling
    b.add_cyl("HubBasePlate", 0.56, 0.045, g2b(0.0, 0.022, 0.0), m["cast_iron"], verts=24, bevel=0.003)
    b.add_turned_lathe("HubBellDome", [(0.0, 0.04), (0.46, 0.04), (0.42, 0.22), (0.28, 0.36), (0.18, 0.44), (0.0, 0.46)], g2b(0.0, 0.0, 0.0), m["forged_steel"], segs=24)
    for bi in range(16):
        ba = 2.0 * math.pi * bi / 16.0
        b.add_hex_bolt(f"HubAnchorBolt_{bi}", 0.014, 0.024, g2b(math.cos(ba) * 0.50, 0.05, math.sin(ba) * 0.50), m["brass"], rot=(0.0, 0.0, 0.0))

    # 14 curving, gravity-settled umbilical cables snaking smoothly along floor
    for ci in range(14):
        ang = 2.0 * math.pi * ci / 14.0
        ca, sa = math.cos(ang), math.sin(ang)
        perp_x, perp_z = -sa, ca
        r1 = 0.34
        r2 = 0.85 + (ci % 3) * 0.28
        r3 = 1.55 + (ci % 4) * 0.32
        wiggle = (0.24 if ci % 2 == 0 else -0.22)
        rad = 0.036 if ci % 3 == 0 else 0.026
        cmat = m["copper_bus"] if ci % 5 == 2 else m["cable_jacket"]
        b.add_cyl(f"HubGland_{ci}", rad * 1.45, 0.12, g2b(ca * r1, 0.16, sa * r1), m["brass"], rot=rot_g2b(72.0, -math.degrees(ang) + 90.0, 0.0), verts=14)
        b.add_swept_tube(
            f"OrganicSnake_{ci}",
            [
                g2b(ca * 0.30, 0.18, sa * 0.30),
                g2b(ca * 0.56 + perp_x * wiggle * 0.4, 0.08, sa * 0.56 + perp_z * wiggle * 0.4),
                g2b(ca * r2 + perp_x * wiggle, rad, sa * r2 + perp_z * wiggle),
                g2b(ca * r3 - perp_x * wiggle * 0.5, rad, sa * r3 - perp_z * wiggle * 0.5),
            ],
            rad,
            cmat,
            sides=10,
        )
        b.add_box(f"FloorSaddleClamp_{ci}", (0.11, 0.038, 0.065), g2b(ca * (r2 * 0.85) + perp_x * (wiggle * 0.8), 0.022, sa * (r2 * 0.85) + perp_z * (wiggle * 0.8)), m["forged_steel"], rot=rot_g2b(0.0, -math.degrees(ang), 0.0), bevel=0.002)
        b.add_hex_bolt(f"FloorSaddleBolt_{ci}", 0.008, 0.016, g2b(ca * (r2 * 0.85) + perp_x * (wiggle * 0.8), 0.044, sa * (r2 * 0.85) + perp_z * (wiggle * 0.8)), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_torus(f"SnakeZipCollar_{ci}", rad * 1.18, 0.006, g2b(ca * r2 + perp_x * wiggle, rad, sa * r2 + perp_z * wiggle), m["hazard_yellow"], rot=rot_g2b(0.0, -math.degrees(ang), 0.0), major_segs=14, minor_segs=6)

    # Coiled spare cable loop sitting atop the floor dome
    for coil_i in range(3):
        b.add_torus(f"SpareCableCoil_{coil_i}", 0.46 + coil_i * 0.055, 0.024, g2b(0.62, 0.030 + coil_i * 0.028, 0.36), m["cable_jacket"], major_segs=28, minor_segs=10)
        b.add_box(f"CoilTieStrap_{coil_i}", (0.04, 0.075, 0.065), g2b(0.62 + 0.48, 0.055, 0.36), m["hazard_yellow"], bevel=0.002)

    # Overhead vertical riser trunk rising from dome toward ceiling
    for ri in range(6):
        ra = 2.0 * math.pi * ri / 6.0
        b.add_swept_tube(
            f"HubVerticalRiser_{ri}",
            [g2b(math.cos(ra) * 0.10, 0.42, math.sin(ra) * 0.10), g2b(math.cos(ra + 0.3) * 0.14, 1.40, math.sin(ra + 0.3) * 0.14), g2b(math.cos(ra + 0.6) * 0.10, 2.60, math.sin(ra + 0.6) * 0.10)],
            0.030,
            m["cable_jacket"] if ri != 2 else m["copper_bus"],
            sides=10,
        )

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_organic_cable_bundle_pile.glb"), "CablePile", cube_size=0.45)


# ==============================================================================
# 6. komrad_organic_rubber_plant.glb
#    Tall Soviet Ficus Elastica Botanical Planter (Breaks Plant Clone Repetition!)
# ==============================================================================
def build_organic_rubber_plant():
    b = CADBuilder("KomradOrganicRubberPlant")
    m = server_mats(b)

    b.add_turned_lathe(
        "RubberSaucer",
        [(0.0, 0.0), (0.30, 0.0), (0.32, 0.045), (0.29, 0.050), (0.27, 0.016), (0.0, 0.016)],
        g2b(0.0, 0.0, 0.0),
        m["cast_iron"],
        segs=32,
    )
    b.add_turned_lathe(
        "RubberPotBody",
        [
            (0.0, 0.018), (0.23, 0.018), (0.25, 0.12), (0.32, 0.36),
            (0.34, 0.56), (0.36, 0.62), (0.36, 0.67), (0.30, 0.67),
            (0.28, 0.58), (0.0, 0.58),
        ],
        g2b(0.0, 0.0, 0.0),
        m["enamel_olive"],
        segs=32,
    )
    for ry, rr in ((0.22, 0.285), (0.56, 0.345)):
        b.add_torus(f"RubberPotBrass_{int(ry*100)}", rr, 0.013, g2b(0.0, ry, 0.0), m["brass"], major_segs=32, minor_segs=10)
    for ri in range(16):
        ra = 2.0 * math.pi * ri / 16.0
        b.add_hex_bolt(f"RubberPotRivet_{ri}", 0.007, 0.012, g2b(math.cos(ra) * 0.348, 0.56, math.sin(ra) * 0.348), m["brass"], rot=(0.0, -ra + math.pi * 0.5, 0.0))

    b.add_turned_lathe("RubberSoil", [(0.0, 0.625), (0.16, 0.610), (0.28, 0.582), (0.28, 0.565), (0.0, 0.565)], g2b(0.0, 0.0, 0.0), m["soil_dirt"], segs=24)
    for ci in range(8):
        ca = 2.0 * math.pi * ci / 8.0 + 0.4
        cr = 0.10 + (ci % 3) * 0.045
        b.add_sphere(f"RubberSoilClod_{ci}", 0.026, g2b(math.cos(ca) * cr, 0.610, math.sin(ca) * cr), m["soil_dirt"], segs=10, rings=6)

    # 3 curved woody branching trunks + 28 broad glossy rubber leaves
    stem_specs = [
        (0.0, 0.0, 0.06, 0.08, 1.56),
        (-0.07, 0.05, -0.14, 0.11, 1.38),
        (0.08, -0.04, 0.15, -0.10, 1.44),
    ]
    for si, (sx0, sz0, sx1, sz1, sh) in enumerate(stem_specs):
        b.add_swept_tube(
            f"RubberTrunk_{si}",
            [
                g2b(sx0 * 0.4, 0.59, sz0 * 0.4),
                g2b((sx0 + sx1) * 0.5, 0.96, (sz0 + sz1) * 0.5),
                g2b(sx1, sh, sz1),
            ],
            [0.024, 0.018, 0.012],
            m["vinyl_brown"],
            sides=10,
        )

    for li in range(28):
        st_idx = li % 3
        _, _, sx1, sz1, sh = stem_specs[st_idx]
        t_h = 0.70 + ((li // 3) / 9.0) * (sh - 0.64)
        frac = max(0.0, min(1.0, (t_h - 0.59) / max(sh - 0.59, 0.1)))
        bx = sx1 * frac
        bz = sz1 * frac
        ang = li * 2.39996 + st_idx * 1.1
        yaw_d = math.degrees(ang)
        pitch_d = -14.0 - (li % 4) * 10.0
        llen = 0.36 - (li % 3) * 0.045
        lwid = 0.165 - (li % 3) * 0.018
        p0 = (bx, t_h, bz)
        p1 = (bx + math.sin(ang) * 0.055, t_h + 0.035, bz + math.cos(ang) * 0.055)
        b.add_swept_tube(f"RubberPetiole_{li}", [g2b(*p0), g2b(*p1)], [0.008, 0.005], m["plant_foliage"], sides=6)
        b.add_curved_leaf(f"RubberLeaf_{li}", llen, lwid, 0.11, 0.018, 10.0 if li % 2 == 0 else -10.0, g2b(*p1), m["plant_foliage"], rot=rot_g2b(pitch_d, yaw_d, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_organic_rubber_plant.glb"), "RubberPlant", cube_size=0.45)


# ==============================================================================
# 7. komrad_oscilloscope_service_cart.glb
#    Lived-In Night-Shift Rolling Diagnostic Trolley (S1-65 CRT Scope + Thermos + Leads)
# ==============================================================================
def build_oscilloscope_service_cart():
    b = CADBuilder("KomradOscilloscopeServiceCart")
    m = server_mats(b)

    # Tubular steel cart frame & 2 trays (1.06W x 0.92H x 0.58D)
    for sx in (-0.48, 0.48):
        for sz in (-0.24, 0.24):
            b.add_cyl(f"CartPost_{int(sx*100)}_{int(sz*100)}", 0.018, 0.84, g2b(sx, 0.50, sz), m["forged_steel"], verts=16)
            b.add_cyl(f"CartCasterFork_{int(sx*100)}_{int(sz*100)}", 0.020, 0.045, g2b(sx, 0.068, sz), m["brass"], verts=12)
            b.add_cyl(f"CartCasterWheel_{int(sx*100)}_{int(sz*100)}", 0.038, 0.028, g2b(sx, 0.038, sz), m["bakelite"], rot=(0.0, math.pi * 0.5, math.pi * 0.5), verts=18)
    for ty in (0.24, 0.86):
        b.add_box(f"CartTray_{int(ty*100)}", (1.04, 0.036, 0.56), g2b(0.0, ty, 0.0), m["enamel_olive"], bevel=0.003)
        for rx, rz, lx, lz in ((0.0, -0.27, 1.04, 0.024), (0.0, 0.27, 1.04, 0.024), (-0.51, 0.0, 0.024, 0.56), (0.51, 0.0, 0.024, 0.56)):
            b.add_box(f"CartLip_{int(ty*100)}_{int(rx*100)}_{int(rz*100)}", (lx, 0.055, lz), g2b(rx, ty + 0.025, rz), m["cast_iron"], bevel=0.002)
    b.add_swept_tube("CartPushHandle", [g2b(0.48, 0.88, -0.24), g2b(0.58, 0.96, -0.22), g2b(0.58, 0.96, 0.22), g2b(0.48, 0.88, 0.24)], 0.016, m["chrome_bezel"], sides=10)

    # Soviet S1-65A CRT Oscilloscope on top tray (X = -0.18)
    b.add_box("ScopeChassis", (0.44, 0.28, 0.36), g2b(-0.18, 1.03, -0.02), m["forged_steel"], bevel=0.004)
    b.add_box("ScopeFrontPanel", (0.42, 0.25, 0.020), g2b(-0.18, 1.03, 0.165), m["enamel_olive"], bevel=0.002)
    b.add_cyl("ScopeCRTHood", 0.072, 0.065, g2b(-0.28, 1.05, 0.185), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    b.add_cyl("ScopeCRTPhosphor", 0.058, 0.014, g2b(-0.28, 1.05, 0.188), m["core_phosphor"], rot=(math.pi * 0.5, 0.0, 0.0), verts=24)
    for ki in range(8):
        kx = -0.14 + (ki % 4) * 0.048
        ky = 1.09 - (ki // 4) * 0.068
        b.add_cyl(f"ScopeKnob_{ki}", 0.015, 0.022, g2b(kx, ky, 0.185), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        b.add_cyl(f"ScopeKnobCap_{ki}", 0.008, 0.025, g2b(kx, ky, 0.187), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=12)
    b.add_cyl("ScopeLed", 0.009, 0.014, g2b(-0.02, 1.12, 0.178), m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
    b.add_box("ScopeHandle", (0.26, 0.022, 0.044), g2b(-0.18, 1.185, 0.0), m["vinyl_brown"], bevel=0.003)

    # Analog multimeter + open logbook + thermos + coiled test probe cables
    b.add_box("MultimeterCase", (0.18, 0.07, 0.22), g2b(0.22, 0.915, 0.04), m["bakelite"], rot=rot_g2b(0.0, -18.0, 0.0), bevel=0.004)
    b.add_box("MultimeterDial", (0.13, 0.012, 0.09), g2b(0.21, 0.952, 0.00), m["aged_paper"], rot=rot_g2b(0.0, -18.0, 0.0), bevel=0.001)
    b.add_turned_lathe("ThermosBody", [(0.0, 0.88), (0.048, 0.88), (0.050, 1.11), (0.036, 1.15), (0.040, 1.19), (0.0, 1.19)], g2b(0.38, 0.0, -0.14), m["alarm_red"], segs=20)
    b.add_cyl("ThermosCap", 0.044, 0.048, g2b(0.38, 1.195, -0.14), m["chrome_bezel"], verts=20)
    b.add_box("OpenLogbook", (0.24, 0.018, 0.18), g2b(0.20, 0.892, -0.16), m["aged_paper"], rot=rot_g2b(0.0, 12.0, 0.0), bevel=0.001)

    for ci in range(3):
        b.add_torus(f"ProbeCableCoil_{ci}", 0.12 + ci * 0.016, 0.008, g2b(-0.26, 0.278 + ci * 0.014, 0.04), m["alarm_red"] if ci == 0 else m["cable_jacket"], major_segs=24, minor_segs=8)
    for ti in range(4):
        b.add_cyl(f"SpareTubeBox_{ti}", 0.045, 0.14, g2b(0.18 + (ti % 2) * 0.11, 0.33, -0.08 + (ti // 2) * 0.11), m["aged_paper"] if ti % 2 == 0 else m["brass"], verts=14)
    for bi in range(16):
        bx = -0.45 + bi * 0.060
        b.add_hex_bolt(f"CartTrayBolt_{bi}", 0.005, 0.010, g2b(bx, 0.88, 0.278), m["brass"])
    for bi2 in range(16):
        bx = -0.45 + bi2 * 0.060
        b.add_hex_bolt(f"CartLowerBolt_{bi2}", 0.005, 0.010, g2b(bx, 0.26, 0.278), m["brass"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "komrad_oscilloscope_service_cart.glb"), "ServiceCart", cube_size=0.45)


def main():
    results = [
        build_organic_potted_fern(),
        build_cybernetics_bust_pedestal(),
        build_draped_operator_jacket_chair(),
        build_punchcard_sorter_station(),
        build_organic_cable_bundle_pile(),
        build_organic_rubber_plant(),
        build_oscilloscope_service_cart(),
    ]
    print("[FORGE-SERVER-ORGANIC] Complete:", json.dumps(results, indent=2))


if __name__ == "__main__":
    main()
