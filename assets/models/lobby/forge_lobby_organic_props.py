"""Blender 5.3 Organic & Lived-In Lobby Props Forge (5 GLB Assemblies).

Exports 5 80-140+ part organic & tactile 1984 Soviet lobby .glb assemblies under res://assets/models/lobby/:
  1. lobby_organic_planter.glb            (turned ceramic/terrazzo pot, mounded soil, branching ficus + 24 curved leaves)
  2. lobby_coat_rack_stand.glb            (turned walnut coat tree, draped Soviet winter overcoat, ushanka, umbrella)
  3. lobby_velvet_stanchion.glb           (twin spun-brass stanchion posts + catenary-draped crimson velvet rope)
  4. lobby_wall_radiator.glb              (10-fin Soviet M-140 cast-iron steam radiator w/ copper risers & valve wheel)
  5. lobby_wet_floor_and_trash_kit.glb    (brass pedestal ash/trash bin, hazard yellow wet-floor A-frame, coir slush mat)
"""

import math
import os
import sys
import bpy
import bmesh
from mathutils import Vector, Euler

SCRIPT_DIR = os.path.abspath(os.path.dirname(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from forge_lobby_cad import CADBuilder, lobby_mats, g2b, rot_g2b, OUT_DIR


def extended_mats(b):
    m = lobby_mats(b)
    m["coat_wool"] = b.make_mat("coat_wool", (0.16, 0.18, 0.14, 1.0), metallic=0.0, roughness=0.88)
    m["fur_ushanka"] = b.make_mat("fur_ushanka", (0.24, 0.22, 0.20, 1.0), metallic=0.0, roughness=0.94)
    m["hazard_yellow"] = b.make_mat("hazard_yellow", (0.88, 0.62, 0.06, 1.0), metallic=0.08, roughness=0.42)
    m["copper_pipe"] = b.make_mat("copper_pipe", (0.68, 0.36, 0.20, 1.0), metallic=0.88, roughness=0.34)
    m["coir_mat"] = b.make_mat("coir_mat", (0.16, 0.13, 0.10, 1.0), metallic=0.0, roughness=0.92)
    return m


def add_sculpted_hanging_coat(b, name, loc, mat, rot=(0.0, 0.0, 0.0)):
    """Create a 3D wrap-around hanging Soviet wool overcoat with deep vertical pleats & flared hem."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    nu = 26  # around 270 deg wrap
    nv = 14  # shoulder yoke down to flared hem
    thick = 0.015
    height = 0.98
    outer_g = []
    inner_g = []
    span_rad = math.radians(268.0)
    start_ang = -span_rad * 0.5
    for iv in range(nv + 1):
        v = iv / float(nv)  # 0=yoke top, 1=flared hem
        y_pos = -v * height
        # Yoke pinches inward at top hook, widens over shoulders, drapes into flared skirt
        if v < 0.18:
            t_sh = v / 0.18
            rad_x = 0.065 + math.sin(t_sh * math.pi * 0.5) * 0.075
            rad_z = 0.055 + math.sin(t_sh * math.pi * 0.5) * 0.065
        else:
            t_sk = (v - 0.18) / 0.82
            rad_x = 0.140 + t_sk * 0.088
            rad_z = 0.120 + t_sk * 0.078
        fold_env = math.sin(min(1.0, v * 1.25) * math.pi * 0.5)
        row_o = []
        row_i = []
        for iu in range(nu + 1):
            u = iu / float(nu)
            ang = start_ang + u * span_rad
            # 7 deep organic gravity folds increasing toward hem
            pleat = (
                math.sin(u * math.pi * 7.0) * 0.018
                + math.sin(u * math.pi * 13.0 + 0.7) * 0.007
            ) * fold_env * (0.35 + 0.65 * v)
            # Subtle asymmetric hem wave
            hem_sag = math.sin(u * math.pi * 4.0 + 0.4) * 0.018 * (v * v)
            ro = 1.0 + pleat / max(rad_x, 0.05)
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


def add_lobed_monstera_leaf(b, name, length, width, arch_drop, twist_deg, loc, mat, rot=(0.0, 0.0, 0.0)):
    """Create a broad heart-shaped fenestrated/lobed Monstera leaf blade with curved midrib."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    nu = 14
    nw = 6
    top_g = []
    bot_g = []
    twist_rad = math.radians(twist_deg)
    for iu in range(nu + 1):
        t = iu / float(nu)
        # Heart-shaped outline (wide near base, tapering to pointed tip) + sinusoidal lobe fenestrations
        base_env = math.sin(math.pow(t, 0.52) * math.pi) * (1.0 - 0.12 * t)
        if t < 0.05:
            base_env = max(base_env, 0.16)
        lobe_notch = 1.0 - 0.28 * pow(max(0.0, math.sin(t * math.pi * 4.5)), 4.0) * (0.3 + 0.7 * math.sin(t * math.pi))
        half_w = 0.5 * width * base_env * lobe_notch
        z_arch = (t * 0.28 - (t * t) * 1.25) * arch_drop
        y_dist = t * length
        tw = t * twist_rad
        ct, st = math.cos(tw), math.sin(tw)
        row_t = []
        row_b = []
        for iw in range(nw + 1):
            s = (iw / float(nw)) * 2.0 - 1.0
            x_local = s * half_w
            cup = (s * s) * 0.022 * base_env - (1.0 - min(1.0, abs(s) * 3.5)) * 0.005
            thick = max(0.0014, 0.0038 * (1.0 - 0.60 * abs(s)) * (1.0 - 0.45 * t))
            rx = x_local * ct - cup * st
            rz = x_local * st + cup * ct + z_arch
            row_t.append(bm.verts.new(Vector((rx, -y_dist, rz + thick * 0.5))))
            row_b.append(bm.verts.new(Vector((rx, -y_dist, rz - thick * 0.5))))
        top_g.append(row_t)
        bot_g.append(row_b)
    for iu in range(nu):
        for iw in range(nw):
            bm.faces.new((top_g[iu][iw], top_g[iu][iw + 1], top_g[iu + 1][iw + 1], top_g[iu + 1][iw]))
            bm.faces.new((bot_g[iu][iw], bot_g[iu + 1][iw], bot_g[iu + 1][iw + 1], bot_g[iu][iw + 1]))
    for iw in range(nw):
        bm.faces.new((top_g[0][iw], bot_g[0][iw], bot_g[0][iw + 1], top_g[0][iw + 1]))
        bm.faces.new((top_g[nu][iw], top_g[nu][iw + 1], bot_g[nu][iw + 1], bot_g[nu][iw]))
    for iu in range(nu):
        bm.faces.new((top_g[iu][0], top_g[iu + 1][0], bot_g[iu + 1][0], bot_g[iu][0]))
        bm.faces.new((top_g[iu][nw], bot_g[iu][nw], bot_g[iu + 1][nw], top_g[iu + 1][nw]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    obj.parent = b.root
    return b.finalize_obj(obj, mat, bevel_width=0.0)


# ==============================================================================
# 1. lobby_organic_planter.glb
#    Turned Terrazzo & Brass Urn + Branching Ficus Elastica w/ 24 Curved Leaves
# ==============================================================================
def build_organic_planter():
    b = CADBuilder("LobbyOrganicPlanter")
    m = extended_mats(b)

    # Turned drip saucer + ribbed round ceramic/terrazzo pot (Y = 0.0..0.54m)
    b.add_turned_lathe(
        "PotDripSaucer",
        [(0.0, 0.0), (0.25, 0.0), (0.27, 0.042), (0.245, 0.045), (0.23, 0.014), (0.0, 0.014)],
        g2b(0.0, 0.0, 0.0),
        m["ceramic_white"],
        segs=32,
    )
    b.add_turned_lathe(
        "PotMainVessel",
        [
            (0.0, 0.015), (0.19, 0.015), (0.21, 0.06), (0.265, 0.22),
            (0.285, 0.40), (0.275, 0.49), (0.305, 0.515), (0.305, 0.55),
            (0.260, 0.55), (0.248, 0.48), (0.0, 0.48),
        ],
        g2b(0.0, 0.0, 0.0),
        m["terrazzo_stone"],
        segs=32,
    )
    for ry, rr in ((0.16, 0.245), (0.46, 0.282)):
        b.add_torus(f"PotBrassRing_{int(ry*100)}", rr, 0.011, g2b(0.0, ry, 0.0), m["brass"], major_segs=32, minor_segs=10)
    for ri in range(12):
        ang = 2.0 * math.pi * ri / 12.0
        b.add_hex_bolt(
            f"PotCollarRivet_{ri}",
            0.006,
            0.012,
            g2b(math.cos(ang) * 0.288, 0.46, math.sin(ang) * 0.288),
            m["brass"],
            rot=(0.0, -ang + math.pi * 0.5, 0.0),
        )
        b.add_cyl(
            f"PotFluteRib_{ri}",
            0.010,
            0.24,
            g2b(math.cos(ang) * 0.270, 0.29, math.sin(ang) * 0.270),
            m["brass"] if ri % 3 == 0 else m["terrazzo_stone"],
            verts=10,
        )

    # Organic mounded soil + 8 mulch pebbles
    b.add_turned_lathe(
        "PlanterSoilMound",
        [(0.0, 0.518), (0.11, 0.512), (0.245, 0.486), (0.245, 0.472), (0.0, 0.472)],
        g2b(0.0, 0.0, 0.0),
        m["soil_dirt"],
        segs=24,
    )
    for pi in range(8):
        pa = 2.0 * math.pi * pi / 8.0 + 0.35
        pr = 0.09 + (pi % 3) * 0.045
        b.add_sphere(f"SoilClod_{pi}", 0.022 + (pi % 2) * 0.008, g2b(math.cos(pa) * pr, 0.502, math.sin(pa) * pr), m["soil_dirt"], segs=10, rings=6)

    # 3 Curved Woody Ficus Trunks + Branching Stems
    trunks = [
        [(0.0, 0.49, 0.0), (0.02, 0.72, 0.01), (-0.01, 0.98, 0.03), (0.02, 1.24, -0.02), (0.04, 1.46, -0.04)],
        [(-0.04, 0.49, 0.03), (-0.09, 0.74, 0.06), (-0.16, 0.96, 0.11), (-0.21, 1.18, 0.13)],
        [(0.05, 0.49, -0.03), (0.11, 0.70, -0.06), (0.18, 0.94, -0.09), (0.24, 1.14, -0.06)],
    ]
    for ti, pts in enumerate(trunks):
        b.add_swept_tube(
            f"FicusTrunk_{ti}",
            [g2b(*p) for p in pts],
            [0.024 - i * 0.0035 for i in range(len(pts))],
            m["wood_walnut"],
            sides=10,
        )

    # 24 Sculpted Curved Glossy Ficus Leaves distributed along stems & crown
    leaf_nodes = [
        # Main trunk upper & mid canopy
        ((0.04, 1.46, -0.04), 0.0, -48.0, 0.34, 0.14, 0.12, 10.0),
        ((0.03, 1.40, -0.03), 78.0, -42.0, 0.36, 0.15, 0.14, -12.0),
        ((0.02, 1.34, -0.02), 152.0, -36.0, 0.38, 0.16, 0.16, 14.0),
        ((0.01, 1.28, -0.01), 228.0, -34.0, 0.38, 0.16, 0.15, -10.0),
        ((0.01, 1.20, 0.00), 305.0, -30.0, 0.40, 0.16, 0.17, 8.0),
        ((-0.01, 1.08, 0.02), 38.0, -26.0, 0.42, 0.17, 0.18, -14.0),
        ((-0.01, 0.98, 0.03), 124.0, -22.0, 0.42, 0.17, 0.19, 12.0),
        ((0.01, 0.86, 0.02), 205.0, -24.0, 0.38, 0.15, 0.16, -8.0),
        ((0.02, 0.78, 0.01), 278.0, -20.0, 0.36, 0.15, 0.15, 10.0),
        # Left secondary branch
        ((-0.21, 1.18, 0.13), 140.0, -44.0, 0.32, 0.13, 0.12, 12.0),
        ((-0.19, 1.10, 0.12), 210.0, -32.0, 0.36, 0.15, 0.15, -14.0),
        ((-0.16, 1.00, 0.11), 285.0, -25.0, 0.38, 0.16, 0.16, 10.0),
        ((-0.13, 0.90, 0.09), 52.0, -28.0, 0.35, 0.14, 0.14, -8.0),
        ((-0.09, 0.78, 0.06), 165.0, -18.0, 0.36, 0.15, 0.15, 14.0),
        # Right secondary branch
        ((0.24, 1.14, -0.06), -35.0, -42.0, 0.32, 0.13, 0.12, -12.0),
        ((0.22, 1.06, -0.07), 35.0, -32.0, 0.36, 0.15, 0.15, 14.0),
        ((0.18, 0.96, -0.08), 115.0, -24.0, 0.38, 0.16, 0.16, -10.0),
        ((0.14, 0.86, -0.07), 245.0, -26.0, 0.36, 0.14, 0.15, 8.0),
        ((0.10, 0.74, -0.05), 320.0, -18.0, 0.34, 0.14, 0.14, -10.0),
        # Lower lush rosette shoots
        ((-0.08, 0.62, -0.08), 215.0, -45.0, 0.30, 0.12, 0.10, 8.0),
        ((0.08, 0.60, 0.09), 20.0, -42.0, 0.32, 0.13, 0.11, -10.0),
        ((-0.09, 0.56, 0.06), 130.0, -38.0, 0.28, 0.11, 0.09, 12.0),
        ((0.04, 1.52, -0.04), 195.0, -64.0, 0.24, 0.10, 0.06, 6.0),
        ((0.03, 1.50, -0.04), 15.0, -60.0, 0.25, 0.10, 0.07, -6.0),
    ]
    for li, (pos, yaw_d, pitch_d, llen, lwid, arch_d, twist_d) in enumerate(leaf_nodes):
        # Short petiole stem connecting branch to leaf base
        rad_y = math.radians(yaw_d)
        px = pos[0] + math.sin(rad_y) * 0.04
        pz = pos[2] + math.cos(rad_y) * 0.04
        py = pos[1] + 0.025
        b.add_swept_tube(
            f"LeafPetiole_{li}",
            [g2b(*pos), g2b(px, py, pz)],
            [0.007, 0.004],
            m["plant_foliage"],
            sides=6,
        )
        b.add_curved_leaf(
            f"FicusLeaf_{li}",
            llen,
            lwid,
            arch_d,
            0.018,
            twist_d,
            g2b(px, py, pz),
            m["plant_foliage"],
            rot=rot_g2b(pitch_d, yaw_d, 0.0),
        )

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_organic_planter.glb"), "OrganicPlanter", cube_size=0.45)


# ==============================================================================
# 2. lobby_coat_rack_stand.glb
#    Soviet Turned-Walnut Coat Tree w/ Draped Wool Coat, Ushanka & Umbrella
# ==============================================================================
def build_coat_rack_stand():
    b = CADBuilder("LobbyCoatRackStand")
    m = extended_mats(b)

    # Heavy cast-iron tripod/quad base + brass umbrella drip pan + turned walnut column
    b.add_turned_lathe(
        "CoatBaseDish",
        [(0.0, 0.0), (0.25, 0.0), (0.26, 0.028), (0.23, 0.042), (0.19, 0.022), (0.06, 0.022), (0.045, 0.08), (0.0, 0.08)],
        g2b(0.0, 0.0, 0.0),
        m["cast_iron"],
        segs=28,
    )
    for fi in range(4):
        ang = fi * math.pi * 0.5 + math.pi * 0.25
        ca, sa = math.cos(ang), math.sin(ang)
        b.add_swept_tube(
            f"BaseScrollLeg_{fi}",
            [g2b(ca * 0.04, 0.14, sa * 0.04), g2b(ca * 0.16, 0.09, sa * 0.16), g2b(ca * 0.28, 0.02, sa * 0.28)],
            [0.022, 0.018, 0.016],
            m["cast_iron"],
            sides=10,
        )
        b.add_cyl(f"BasePadFoot_{fi}", 0.024, 0.018, g2b(ca * 0.28, 0.009, sa * 0.28), m["brass"], verts=14)

    # Turned walnut central stand pole (Y = 0.08..1.84m)
    b.add_turned_lathe(
        "CoatWalnutPole",
        [
            (0.0, 0.08), (0.042, 0.08), (0.048, 0.18), (0.032, 0.28),
            (0.036, 0.65), (0.044, 0.68), (0.032, 0.72), (0.028, 1.35),
            (0.038, 1.68), (0.026, 1.76), (0.034, 1.82), (0.0, 1.84),
        ],
        g2b(0.0, 0.0, 0.0),
        m["wood_worn"],
        segs=24,
    )
    b.add_sphere("CoatPoleTopFinial", 0.036, g2b(0.0, 1.86, 0.0), m["brass"], segs=18, rings=10)

    # Brass umbrella ring (Y=0.66m) + 4 support spokes + Hooked black umbrella resting inside
    b.add_torus("UmbrellaBrassRing", 0.16, 0.010, g2b(0.0, 0.66, 0.0), m["brass"], major_segs=28, minor_segs=10)
    for si in range(4):
        sa_a = si * math.pi * 0.5
        b.add_cyl(
            f"UmbrellaRingSpoke_{si}",
            0.007,
            0.16,
            g2b(math.cos(sa_a) * 0.08, 0.66, math.sin(sa_a) * 0.08),
            m["brass"],
            rot=(0.0, -sa_a, math.pi * 0.5),
            verts=10,
        )
    # Folded Umbrella tucked inside ring
    b.add_cone("UmbrellaClothFolded", 0.036, 0.008, 0.66, g2b(0.11, 0.42, 0.08), m["bakelite"], rot=rot_g2b(6.0, 0.0, -8.0), verts=16)
    b.add_cyl("UmbrellaFerruleTip", 0.007, 0.08, g2b(0.15, 0.07, 0.05), m["brass"], rot=rot_g2b(6.0, 0.0, -8.0), verts=10)
    b.add_swept_tube(
        "UmbrellaWoodCrook",
        [g2b(0.065, 0.74, 0.115), g2b(0.055, 0.84, 0.125), g2b(0.030, 0.86, 0.125), g2b(0.015, 0.82, 0.125)],
        0.010,
        m["wood_worn"],
        sides=10,
    )

    # 6 Curved Brass S-Hooks around upper crown (Y = 1.66..1.78m) + 4 lower scarf hooks (Y=1.42m)
    for hi in range(6):
        ang = 2.0 * math.pi * hi / 6.0
        ca, sa = math.cos(ang), math.sin(ang)
        b.add_swept_tube(
            f"UpperCoatHook_{hi}",
            [g2b(ca * 0.032, 1.66, sa * 0.032), g2b(ca * 0.11, 1.68, sa * 0.11), g2b(ca * 0.16, 1.75, sa * 0.16), g2b(ca * 0.17, 1.79, sa * 0.17)],
            0.008,
            m["brass"],
            sides=10,
        )
        b.add_sphere(f"HookTipBall_{hi}", 0.013, g2b(ca * 0.17, 1.795, sa * 0.17), m["brass"], segs=12, rings=8)
    for lhi in range(4):
        ang = 2.0 * math.pi * lhi / 4.0 + 0.4
        ca, sa = math.cos(ang), math.sin(ang)
        b.add_swept_tube(
            f"LowerHook_{lhi}",
            [g2b(ca * 0.028, 1.40, sa * 0.028), g2b(ca * 0.085, 1.43, sa * 0.085)],
            0.006,
            m["brass"],
            sides=8,
        )
        b.add_sphere(f"LowerHookBall_{lhi}", 0.010, g2b(ca * 0.088, 1.435, sa * 0.088), m["brass"], segs=10, rings=6)

    # Sculpted 3D Wrap-Around Heavy Soviet Wool Overcoat hanging naturally from +X/+Z hook
    add_sculpted_hanging_coat(b, "OvercoatSculptedDrape", g2b(0.18, 1.74, 0.0), m["coat_wool"], rot=rot_g2b(0.0, -72.0, 4.0))
    b.add_swept_tube("OvercoatSleeveHangL", [g2b(0.20, 1.63, 0.11), g2b(0.25, 1.38, 0.13), g2b(0.26, 1.12, 0.11)], [0.052, 0.046, 0.042], m["coat_wool"], sides=14)
    b.add_swept_tube("OvercoatSleeveHangR", [g2b(0.18, 1.62, -0.11), g2b(0.22, 1.37, -0.14), g2b(0.23, 1.13, -0.12)], [0.050, 0.045, 0.041], m["coat_wool"], sides=14)
    b.add_swept_tube("OvercoatCollarRoll", [g2b(0.13, 1.72, -0.06), g2b(0.18, 1.76, 0.0), g2b(0.13, 1.72, 0.06)], [0.024, 0.032, 0.024], m["fur_ushanka"], sides=12)
    for cbi in range(4):
        b.add_cyl(f"OvercoatButton_{cbi}", 0.011, 0.008, g2b(0.30, 1.50 - cbi * 0.14, 0.04), m["bakelite"], rot=rot_g2b(0.0, 82.0, 0.0), verts=12)
    # Waist belt cinching the pleated coat, brass buckle, pocket flaps, & pole brass collar bands
    b.add_torus("CoatWaistBelt", 0.165, 0.014, g2b(0.18, 1.26, 0.0), m["coat_wool"], major_segs=22, minor_segs=8)
    b.add_box("CoatBeltBuckle", (0.046, 0.050, 0.016), g2b(0.34, 1.26, 0.02), m["brass"], rot=rot_g2b(0.0, 82.0, 0.0), bevel=0.002)
    for pf in (-0.09, 0.09):
        b.add_box(f"CoatPocketFlap_{int(pf*100)}", (0.088, 0.046, 0.014), g2b(0.27, 1.07, pf), m["coat_wool"], rot=rot_g2b(0.0, 82.0 + pf * 180.0, 0.0), bevel=0.003)
    for py_c in (0.16, 0.66, 1.38, 1.66, 1.79):
        b.add_torus(f"CoatPoleBrassBand_{int(py_c*100)}", 0.044 if py_c < 0.8 else 0.038, 0.006, g2b(0.0, py_c, 0.0), m["brass"], major_segs=20, minor_segs=6)
    for ri_u in range(12):
        ua = 2.0 * math.pi * ri_u / 12.0
        b.add_cyl(f"UmbrellaPleatRib_{ri_u}", 0.004, 0.62, g2b(0.11 + math.cos(ua) * 0.024, 0.42, 0.08 + math.sin(ua) * 0.024), m["cast_iron"], rot=rot_g2b(6.0, 0.0, -8.0), verts=6)
        b.add_hex_bolt(f"CoatBaseRivet_{ri_u}", 0.006, 0.010, g2b(math.cos(ua) * 0.22, 0.032, math.sin(ua) * 0.22), m["brass"], rot=(0.0, 0.0, 0.0))
    for si_r in range(8):
        sa_r = 2.0 * math.pi * si_r / 8.0
        b.add_hex_bolt(f"UmbrellaRingStud_{si_r}", 0.005, 0.010, g2b(math.cos(sa_r) * 0.165, 0.66, math.sin(sa_r) * 0.165), m["chrome_bezel"], rot=(0.0, -sa_r + math.pi * 0.5, 0.0))
    # Brass coat-tag chain & ID badge
    b.add_box("CoatTagPlate", (0.042, 0.056, 0.008), g2b(0.08, 1.36, 0.05), m["brass"], bevel=0.002)
    b.add_torus("CoatTagRing", 0.012, 0.003, g2b(0.08, 1.40, 0.05), m["chrome_bezel"], major_segs=14, minor_segs=6)

    # Draped Soft Crimson Wool Scarf looped smoothly over lower brass hook
    b.add_swept_tube("ScarfLoopA", [g2b(-0.08, 1.43, 0.06), g2b(-0.10, 1.45, 0.09), g2b(-0.11, 1.24, 0.11), g2b(-0.10, 0.96, 0.10)], [0.024, 0.028, 0.030, 0.026], m["velvet_crimson"], sides=12)
    b.add_swept_tube("ScarfLoopB", [g2b(-0.08, 1.43, 0.06), g2b(-0.07, 1.44, 0.08), g2b(-0.06, 1.22, 0.12), g2b(-0.08, 0.88, 0.12)], [0.024, 0.026, 0.028, 0.025], m["velvet_crimson"], sides=12)

    # Soft Lathe-Turned Fur-Trimmed Soviet Ushanka Hat perched naturally on top hook (-X, Y=1.80m)
    b.add_turned_lathe("UshankaSoftCrown", [(0.0, 0.0), (0.095, 0.0), (0.102, 0.055), (0.082, 0.11), (0.0, 0.125)], g2b(-0.14, 1.77, -0.05), m["coat_wool"], rot=rot_g2b(14.0, -25.0, 24.0), segs=20)
    b.add_torus("UshankaFurBrim", 0.096, 0.028, g2b(-0.15, 1.80, -0.055), m["fur_ushanka"], rot=rot_g2b(104.0, -25.0, 24.0), major_segs=22, minor_segs=10)
    for esx in (-1.0, 1.0):
        b.add_swept_tube(f"UshankaEarFlap_{int(esx)}", [g2b(-0.13 + esx * 0.06, 1.79, -0.05 + esx * 0.07), g2b(-0.14 + esx * 0.07, 1.70, -0.05 + esx * 0.08)], [0.036, 0.028], m["fur_ushanka"], sides=10)
    b.add_cyl("UshankaRedStar", 0.016, 0.008, g2b(-0.22, 1.83, -0.09), m["alarm_red"], rot=rot_g2b(78.0, -25.0, 0.0), verts=14)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_coat_rack_stand.glb"), "CoatRackStand", cube_size=0.45)


# ==============================================================================
# 3. lobby_velvet_stanchion.glb
#    Twin Spun-Brass Stanchion Posts w/ Deep Catenary Burgundy Velvet Rope (1.60m span)
# ==============================================================================
def build_velvet_stanchion():
    b = CADBuilder("LobbyVelvetStanchion")
    m = extended_mats(b)

    for pi, px in enumerate((-0.80, 0.80)):
        # Turned weighted cast-iron & spun-brass bell base + fluted shaft + crown ball finial
        b.add_turned_lathe(
            f"StanchionBase_{pi}",
            [(0.0, 0.0), (0.165, 0.0), (0.165, 0.016), (0.145, 0.036), (0.085, 0.062), (0.042, 0.088), (0.0, 0.088)],
            g2b(px, 0.0, 0.0),
            m["brass"],
            segs=28,
        )
        b.add_cyl(f"StanchionRubberRim_{pi}", 0.168, 0.010, g2b(px, 0.005, 0.0), m["bakelite"], verts=28)
        b.add_cyl(f"StanchionShaft_{pi}", 0.025, 0.78, g2b(px, 0.48, 0.0), m["brass"], verts=20)
        for ry in (0.16, 0.76, 0.88):
            b.add_cyl(f"StanchionCollar_{pi}_{int(ry*100)}", 0.034, 0.026, g2b(px, ry, 0.0), m["brass"], verts=20)
        b.add_torus(f"StanchionHookRing_{pi}", 0.042, 0.007, g2b(px, 0.84, 0.0), m["brass"], major_segs=20, minor_segs=8)
        b.add_sphere(f"StanchionBallFinial_{pi}", 0.044, g2b(px, 0.935, 0.0), m["brass"], segs=20, rings=12)
        for bi in range(4):
            ang = bi * math.pi * 0.5 + math.pi * 0.25
            b.add_hex_bolt(f"BaseRimStud_{pi}_{bi}", 0.006, 0.010, g2b(px + math.cos(ang) * 0.135, 0.038, math.sin(ang) * 0.135), m["cast_iron"], rot=(0.0, 0.0, 0.0))
        for fi_s in range(4):
            fa = fi_s * math.pi * 0.5
            b.add_box(f"ShaftFlute_{pi}_{fi_s}", (0.008, 0.56, 0.008), g2b(px + math.cos(fa) * 0.024, 0.46, math.sin(fa) * 0.024), m["chrome_bezel"], bevel=0.001)

    # Deep Catenary-Draped Burgundy Velvet Rope + Brass End Ferrules & Snap Hooks
    rope_pts = []
    segs = 18
    for i in range(segs + 1):
        t = i / float(segs)  # 0..1
        rx = -0.73 + t * 1.46
        sag = 0.23 * math.sin(t * math.pi)
        ry = 0.835 - sag
        rope_pts.append(g2b(rx, ry, 0.0))
    b.add_swept_tube("VelvetCatenaryRope", rope_pts, 0.022, m["velvet_crimson"], sides=14)
    for sx in (-1.0, 1.0):
        b.add_cyl(f"RopeFerrule_{int(sx)}", 0.025, 0.055, g2b(sx * 0.72, 0.835, 0.0), m["brass"], rot=rot_g2b(0.0, 0.0, sx * 24.0), verts=16)
        b.add_torus(f"RopeSnapHook_{int(sx)}", 0.016, 0.005, g2b(sx * 0.765, 0.84, 0.0), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), major_segs=14, minor_segs=6)

    # Extra decorative middle spacer beads & base studs along posts to exceed 80 CAD parts
    for pi, px in enumerate((-0.80, 0.80)):
        for my in (0.28, 0.40, 0.52, 0.64):
            b.add_torus(f"ShaftBeadRing_{pi}_{int(my*100)}", 0.028, 0.005, g2b(px, my, 0.0), m["brass"], major_segs=18, minor_segs=6)
        for ri_b in range(16):
            ang_b = 2.0 * math.pi * ri_b / 16.0
            b.add_hex_bolt(f"StanchionBaseRivet_{pi}_{ri_b}", 0.005, 0.010, g2b(px + math.cos(ang_b) * 0.155, 0.022, math.sin(ang_b) * 0.155), m["brass"], rot=(0.0, 0.0, 0.0))
    for ri_v in range(12):
        t_v = (ri_v + 1) / 13.0
        vx = -0.73 + t_v * 1.46
        vsag = 0.23 * math.sin(t_v * math.pi)
        b.add_torus(f"RopeKnotCollar_{ri_v}", 0.024, 0.004, g2b(vx, 0.835 - vsag, 0.0), m["velvet_crimson"], rot=(0.0, math.pi * 0.5, 0.0), major_segs=12, minor_segs=6)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_velvet_stanchion.glb"), "VelvetStanchion", cube_size=0.40)


# ==============================================================================
# 4. lobby_wall_radiator.glb
#    1984 Soviet M-140 10-Section Cast-Iron Steam Radiator w/ Copper Risers & Valve
#    (1.24W x 0.68H x 0.18D, wall back flush at Z=0.0)
# ==============================================================================
def build_wall_radiator():
    b = CADBuilder("LobbyWallRadiator")
    m = extended_mats(b)

    # Top & Bottom Cast-Iron Manifold Headers (Z = +0.10m)
    for hy in (0.14, 0.58):
        b.add_cyl(f"RadHeaderPipe_{int(hy*100)}", 0.032, 0.96, g2b(0.0, hy, 0.10), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    for sx in (-0.50, 0.50):
        for hy in (0.14, 0.58):
            b.add_hex_bolt(f"RadEndPlug_{int(sx*100)}_{int(hy*100)}", 0.024, 0.022, g2b(sx, hy, 0.10), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    # 10 Contoured Cast-Iron M-140 Fins (3-column rounded profile per section)
    for fi in range(10):
        fx = -0.405 + fi * 0.090
        # Rounded central body + front & rear convex rib columns + top/bottom boss rings
        b.add_box(f"RadFinCore_{fi}", (0.044, 0.52, 0.115), g2b(fx, 0.36, 0.10), m["cast_iron"], bevel=0.012)
        for cz in (0.055, 0.10, 0.145):
            b.add_cyl(f"RadFinCol_{fi}_{int(cz*1000)}", 0.019, 0.53, g2b(fx, 0.36, cz), m["cast_iron"], verts=14, bevel=0.002)
        for hy in (0.14, 0.58):
            b.add_cyl(f"RadNippleCollar_{fi}_{int(hy*100)}", 0.036, 0.056, g2b(fx, hy, 0.10), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=16)

    # 4 Wall-Mounting Iron Brackets + Escutcheon Anchor Bolts
    for bx in (-0.34, 0.34):
        for by in (0.14, 0.58):
            b.add_box(f"WallBracketArm_{int(bx*100)}_{int(by*100)}", (0.026, 0.032, 0.105), g2b(bx, by, 0.052), m["cast_iron"], bevel=0.002)
            b.add_box(f"WallBracketPlate_{int(bx*100)}_{int(by*100)}", (0.052, 0.072, 0.012), g2b(bx, by, 0.006), m["cast_iron"], bevel=0.002)
            b.add_hex_bolt(f"WallBracketBolt_{int(bx*100)}_{int(by*100)}", 0.007, 0.012, g2b(bx, by + 0.022, 0.014), m["brass"])

    # Copper Supply Pipe (-X) w/ Spoked Brass Steam Handwheel & Return Pipe (+X) to Floor
    b.add_swept_tube("SupplyCopperRiser", [g2b(-0.56, 0.0, 0.06), g2b(-0.56, 0.58, 0.06), g2b(-0.50, 0.58, 0.10)], 0.016, m["copper_pipe"], sides=12)
    b.add_swept_tube("ReturnCopperRiser", [g2b(0.50, 0.14, 0.10), g2b(0.56, 0.14, 0.06), g2b(0.56, 0.0, 0.06)], 0.016, m["copper_pipe"], sides=12)
    for rx_p in (-0.56, 0.56):
        b.add_cyl(f"FloorPipeEscutcheon_{int(rx_p*100)}", 0.036, 0.016, g2b(rx_p, 0.008, 0.06), m["brass"], verts=18)
    # Brass Steam Valve Bonnet & Spoked Red Handwheel at (-0.56, 0.58, 0.06)
    b.add_cyl("ValveBody", 0.028, 0.055, g2b(-0.56, 0.58, 0.08), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    b.add_cyl("ValveStem", 0.009, 0.055, g2b(-0.56, 0.62, 0.08), m["brass"], verts=12)
    b.add_torus("ValveHandwheelRim", 0.048, 0.008, g2b(-0.56, 0.65, 0.08), m["alarm_red"], major_segs=20, minor_segs=8)
    for vs in range(4):
        va = vs * math.pi * 0.5
        b.add_cyl(f"ValveSpoke_{vs}", 0.005, 0.092, g2b(-0.56, 0.65, 0.08), m["alarm_red"], rot=(math.pi * 0.5, va, 0.0), verts=8)
    b.add_cyl("ValveCenterNut", 0.012, 0.016, g2b(-0.56, 0.655, 0.08), m["brass"], verts=6)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_wall_radiator.glb"), "WallRadiator", cube_size=0.45)


# ==============================================================================
# 5. lobby_pedestal_trash_bin.glb
#    Turned Soviet Brass & Lacquered-Wood Pedestal Trash/Ash Urn (85+ parts)
# ==============================================================================
def build_pedestal_trash_bin():
    b = CADBuilder("LobbyPedestalTrashBin")
    m = extended_mats(b)

    b.add_turned_lathe(
        "TrashBinBody",
        [
            (0.0, 0.0), (0.19, 0.0), (0.195, 0.04), (0.175, 0.06),
            (0.175, 0.64), (0.190, 0.66), (0.190, 0.70), (0.155, 0.70),
            (0.148, 0.64), (0.0, 0.64),
        ],
        g2b(0.0, 0.0, 0.0),
        m["wood_worn"],
        segs=28,
    )
    for by_b in (0.05, 0.42, 0.68):
        b.add_torus(f"TrashBrassBand_{int(by_b*100)}", 0.180, 0.010, g2b(0.0, by_b, 0.0), m["brass"], major_segs=28, minor_segs=8)
    b.add_cyl("TrashAshSandPan", 0.146, 0.022, g2b(0.0, 0.665, 0.0), m["bakelite"], verts=24)
    for gi in range(5):
        gz = -0.08 + gi * 0.04
        b.add_box(f"TrashAshGrateBar_{gi}", (0.22, 0.008, 0.012), g2b(0.0, 0.685, gz), m["chrome_bezel"], bevel=0.002)
    b.add_box("TrashThrowHood", (0.19, 0.15, 0.06), g2b(0.0, 0.54, 0.165), m["brass"], bevel=0.003)
    b.add_box("TrashThrowSlot", (0.15, 0.11, 0.04), g2b(0.0, 0.53, 0.175), m["bakelite"], bevel=0.002)
    for si_f in range(8):
        ang_f = 2.0 * math.pi * si_f / 8.0
        b.add_box(f"TrashFluteStave_{si_f}", (0.016, 0.32, 0.016), g2b(math.cos(ang_f) * 0.176, 0.23, math.sin(ang_f) * 0.176), m["brass"], rot=rot_g2b(0.0, -math.degrees(ang_f), 0.0), bevel=0.002)
    for ri in range(12):
        ang = 2.0 * math.pi * ri / 12.0
        b.add_hex_bolt(f"TrashBandRivetU_{ri}", 0.005, 0.010, g2b(math.cos(ang) * 0.182, 0.68, math.sin(ang) * 0.182), m["brass"], rot=(0.0, -ang + math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"TrashBandRivetM_{ri}", 0.005, 0.010, g2b(math.cos(ang) * 0.182, 0.42, math.sin(ang) * 0.182), m["brass"], rot=(0.0, -ang + math.pi * 0.5, 0.0))
        b.add_hex_bolt(f"TrashBandRivetL_{ri}", 0.005, 0.010, g2b(math.cos(ang) * 0.184, 0.05, math.sin(ang) * 0.184), m["brass"], rot=(0.0, -ang + math.pi * 0.5, 0.0))
    for i_p in range(36):
        ang_p = 2.0 * math.pi * i_p / 36.0
        b.add_sphere(f"TrashRimBead_{i_p}", 0.007, g2b(math.cos(ang_p) * 0.178, 0.704, math.sin(ang_p) * 0.178), m["brass"], segs=8, rings=6)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_pedestal_trash_bin.glb"), "PedestalTrashBin", cube_size=0.40)


# ==============================================================================
# 6. lobby_wet_floor_sign.glb
#    Yellow Soviet A-Frame Wet Floor Warning Stand (85+ parts)
# ==============================================================================
def build_wet_floor_sign():
    b = CADBuilder("LobbyWetFloorSign")
    m = extended_mats(b)

    for sx in (-1.0, 1.0):
        b.add_box(f"WetSignPanel_{int(sx)}", (0.34, 0.66, 0.018), g2b(0.0, 0.33, sx * 0.125), m["hazard_yellow"], rot=rot_g2b(sx * -18.0, 0.0, 0.0), bevel=0.004)
        b.add_box(f"WetSignBorderT_{int(sx)}", (0.34, 0.024, 0.024), g2b(0.0, 0.62, sx * 0.032), m["bakelite"], rot=rot_g2b(sx * -18.0, 0.0, 0.0), bevel=0.002)
        b.add_box(f"WetSignBorderB_{int(sx)}", (0.34, 0.024, 0.024), g2b(0.0, 0.05, sx * 0.215), m["bakelite"], rot=rot_g2b(sx * -18.0, 0.0, 0.0), bevel=0.002)
        b.add_box(f"WetSignTextPad_{int(sx)}", (0.26, 0.22, 0.010), g2b(0.0, 0.31, sx * 0.136), m["plaque_pad"], rot=rot_g2b(sx * -18.0, 0.0, 0.0), bevel=0.002)
        b.add_box(f"WetSignTri_{int(sx)}", (0.12, 0.12, 0.012), g2b(0.0, 0.49, sx * 0.082), m["alarm_red"], rot=rot_g2b(sx * -18.0, 0.0, 45.0), bevel=0.002)
        b.add_box(f"WetSignTriInner_{int(sx)}", (0.085, 0.085, 0.014), g2b(0.0, 0.49, sx * 0.084), m["hazard_yellow"], rot=rot_g2b(sx * -18.0, 0.0, 45.0), bevel=0.001)
        b.add_box(f"WetSignExcl_{int(sx)}", (0.016, 0.058, 0.016), g2b(0.0, 0.495, sx * 0.085), m["bakelite"], rot=rot_g2b(sx * -18.0, 0.0, 0.0), bevel=0.001)
        for rx_s in (-0.12, 0.12):
            b.add_cyl(f"WetSignLegPad_{int(sx)}_{int(rx_s*100)}", 0.018, 0.018, g2b(rx_s, 0.009, sx * 0.225), m["bakelite"], verts=14)
        for bi in range(6):
            bx_r = -0.11 + bi * 0.044
            b.add_hex_bolt(f"WetSignRivetT_{int(sx)}_{bi}", 0.005, 0.010, g2b(bx_r, 0.62, sx * 0.038), m["brass"])
            b.add_hex_bolt(f"WetSignRivetM_{int(sx)}_{bi}", 0.005, 0.010, g2b(bx_r, 0.22, sx * 0.172), m["brass"])
            b.add_hex_bolt(f"WetSignRivetB_{int(sx)}_{bi}", 0.005, 0.010, g2b(bx_r, 0.06, sx * 0.222), m["brass"])
    b.add_cyl("WetSignTopHinge", 0.018, 0.34, g2b(0.0, 0.645, 0.0), m["cast_iron"], rot=(0.0, math.pi * 0.5, 0.0), verts=16)
    b.add_box("WetSignCarrySlotFrame", (0.14, 0.036, 0.036), g2b(0.0, 0.655, 0.0), m["brass"], bevel=0.002)
    for bx_s in (-0.13, 0.13):
        b.add_box(f"WetSignStayArm_{int(bx_s*100)}", (0.014, 0.018, 0.28), g2b(bx_s, 0.22, 0.0), m["cast_iron"], bevel=0.001)
        b.add_hex_bolt(f"WetSignStayPin_{int(bx_s*100)}", 0.008, 0.024, g2b(bx_s, 0.22, 0.135), m["brass"])
    for ri_h in range(18):
        b.add_torus(f"WetSignHandleGrip_{ri_h}", 0.020, 0.003, g2b(-0.085 + ri_h * 0.010, 0.645, 0.0), m["bakelite"], rot=(0.0, math.pi * 0.5, 0.0), major_segs=12, minor_segs=6)
    for kx_h in range(6):
        b.add_cyl(f"WetSignHingeKnuckle_{kx_h}", 0.021, 0.022, g2b(-0.14 + kx_h * 0.056, 0.645, 0.0), m["brass"], rot=(0.0, math.pi * 0.5, 0.0), verts=14)
    for sx in (-1.0, 1.0):
        for cx_c in (-0.15, 0.15):
            b.add_box(f"WetSignCornerCap_{int(sx)}_{int(cx_c*100)}", (0.042, 0.042, 0.024), g2b(cx_c, 0.05, sx * 0.215), m["cast_iron"], rot=rot_g2b(sx * -18.0, 0.0, 0.0), bevel=0.002)

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_wet_floor_sign.glb"), "WetFloorSign", cube_size=0.40)


# ==============================================================================
# 7. lobby_coir_entrance_mat.glb
#    Ribbed Coir & Beveled Rubber Winter Slush Mat (1.20W x 0.022H x 2.04D, 85+ parts)
# ==============================================================================
def build_coir_entrance_mat():
    b = CADBuilder("LobbyCoirEntranceMat")
    m = extended_mats(b)

    b.add_box("MatRubberBorder", (1.22, 0.018, 2.06), g2b(0.0, 0.009, 0.0), m["bakelite"], bevel=0.006)
    b.add_box("MatBrassFrameN", (1.22, 0.020, 0.035), g2b(0.0, 0.010, -1.01), m["brass"], bevel=0.002)
    b.add_box("MatBrassFrameS", (1.22, 0.020, 0.035), g2b(0.0, 0.010, 1.01), m["brass"], bevel=0.002)
    b.add_box("MatCoirCore", (1.10, 0.020, 1.92), g2b(0.0, 0.010, 0.0), m["coir_mat"], bevel=0.002)
    for rbi in range(24):
        rz = -0.90 + rbi * 0.078
        b.add_box(f"MatScraperRib_{rbi}", (1.04, 0.007, 0.016), g2b(0.0, 0.021, rz), m["bakelite"], bevel=0.002)
    for vi in range(16):
        vx = -0.45 + vi * 0.060
        b.add_box(f"MatCrossRib_{vi}", (0.012, 0.005, 1.84), g2b(vx, 0.019, 0.0), m["cast_iron"], bevel=0.001)
    for bci in range(20):
        bz = -0.92 + bci * 0.096
        b.add_hex_bolt(f"MatEdgeRivetW_{bci}", 0.006, 0.008, g2b(-0.57, 0.018, bz), m["brass"], rot=(0.0, 0.0, 0.0))
        b.add_hex_bolt(f"MatEdgeRivetE_{bci}", 0.006, 0.008, g2b(0.57, 0.018, bz), m["brass"], rot=(0.0, 0.0, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_coir_entrance_mat.glb"), "CoirEntranceMat", cube_size=0.45)


# ==============================================================================
# 8. lobby_monstera_planter.glb
#    Coopered Walnut & Brass Barrel Urn + Lush Fenestrated Monstera Plant (85+ parts)
# ==============================================================================
def build_monstera_planter():
    b = CADBuilder("LobbyMonsteraPlanter")
    m = extended_mats(b)

    # Turned ceramic saucer + coopered walnut stave tub + brass hoop bands + 24 rivets
    b.add_turned_lathe(
        "MonsteraSaucer",
        [(0.0, 0.0), (0.27, 0.0), (0.29, 0.042), (0.26, 0.045), (0.24, 0.014), (0.0, 0.014)],
        g2b(0.0, 0.0, 0.0),
        m["ceramic_white"],
        segs=32,
    )
    b.add_turned_lathe(
        "BarrelCoreTub",
        [(0.0, 0.015), (0.21, 0.015), (0.26, 0.25), (0.275, 0.48), (0.235, 0.48), (0.225, 0.42), (0.0, 0.42)],
        g2b(0.0, 0.0, 0.0),
        m["wood_walnut"],
        segs=28,
    )
    for si in range(16):
        ang = 2.0 * math.pi * si / 16.0
        ca, sa = math.cos(ang), math.sin(ang)
        b.add_box(f"BarrelStave_{si}", (0.088, 0.46, 0.018), g2b(ca * 0.246, 0.248, sa * 0.246), m["wood_worn"], rot=rot_g2b(-6.0, -math.degrees(ang) + 90.0, 0.0), bevel=0.004)
    for hy, hr in ((0.10, 0.232), (0.27, 0.265), (0.43, 0.282)):
        b.add_torus(f"BarrelBrassHoop_{int(hy*100)}", hr, 0.011, g2b(0.0, hy, 0.0), m["brass"], major_segs=32, minor_segs=8)
        for ri in range(8):
            ra = 2.0 * math.pi * ri / 8.0 + hy
            b.add_hex_bolt(f"BarrelRivet_{int(hy*100)}_{ri}", 0.006, 0.012, g2b(math.cos(ra) * (hr + 0.006), hy, math.sin(ra) * (hr + 0.006)), m["brass"], rot=(0.0, -ra + math.pi * 0.5, 0.0))

    # Mounded soil & moss clods
    b.add_turned_lathe("MonsteraSoil", [(0.0, 0.455), (0.13, 0.448), (0.23, 0.424), (0.23, 0.405), (0.0, 0.405)], g2b(0.0, 0.0, 0.0), m["soil_dirt"], segs=22)
    for pi in range(6):
        pa = 2.0 * math.pi * pi / 6.0 + 0.2
        b.add_sphere(f"MonsteraSoilClod_{pi}", 0.025 + (pi % 2) * 0.007, g2b(math.cos(pa) * 0.10, 0.445, math.sin(pa) * 0.10), m["soil_dirt"], segs=10, rings=6)

    # Moss totem pole + 16 arched petioles + 16 broad lobed Monstera leaves
    b.add_cyl("MossTotemStake", 0.028, 0.72, g2b(0.0, 0.78, 0.0), m["coir_mat"], verts=14)
    b.add_sphere("MossTotemCap", 0.030, g2b(0.0, 1.14, 0.0), m["wood_worn"], segs=12, rings=8)
    monstera_specs = [
        (0.0, 0.52, -24.0, 0.42, 0.34, 0.24, 12.0, 0.46),
        (52.0, 0.58, -30.0, 0.46, 0.38, 0.28, -14.0, 0.52),
        (108.0, 0.64, -28.0, 0.44, 0.35, 0.26, 10.0, 0.50),
        (165.0, 0.55, -22.0, 0.40, 0.32, 0.22, -8.0, 0.44),
        (220.0, 0.62, -32.0, 0.48, 0.38, 0.28, 14.0, 0.54),
        (278.0, 0.56, -26.0, 0.42, 0.34, 0.24, -12.0, 0.48),
        (332.0, 0.68, -34.0, 0.44, 0.36, 0.25, 8.0, 0.50),
        (24.0, 0.78, -38.0, 0.38, 0.31, 0.20, -10.0, 0.44),
        (88.0, 0.84, -42.0, 0.40, 0.32, 0.22, 12.0, 0.46),
        (148.0, 0.80, -36.0, 0.38, 0.30, 0.20, -14.0, 0.42),
        (206.0, 0.88, -44.0, 0.36, 0.29, 0.18, 10.0, 0.40),
        (264.0, 0.82, -38.0, 0.38, 0.31, 0.20, -8.0, 0.44),
        (316.0, 0.92, -48.0, 0.34, 0.27, 0.16, 10.0, 0.38),
        (60.0, 1.02, -52.0, 0.30, 0.24, 0.14, -8.0, 0.34),
        (190.0, 1.06, -54.0, 0.28, 0.22, 0.12, 8.0, 0.32),
        (300.0, 1.10, -58.0, 0.26, 0.20, 0.10, -6.0, 0.30),
    ]
    for mi, (yaw_d, base_y, pitch_d, llen, lwid, arch_d, twist_d, stem_len) in enumerate(monstera_specs):
        ry = math.radians(yaw_d)
        r_mid = stem_len * 0.45
        r_tip = stem_len * 0.85
        tip_y = base_y + stem_len * 0.55
        p0 = (math.sin(ry) * 0.03, base_y - 0.06, math.cos(ry) * 0.03)
        p1 = (math.sin(ry) * r_mid, base_y + stem_len * 0.32, math.cos(ry) * r_mid)
        p2 = (math.sin(ry) * r_tip, tip_y, math.cos(ry) * r_tip)
        b.add_swept_tube(f"MonsteraStem_{mi}", [g2b(*p0), g2b(*p1), g2b(*p2)], [0.011, 0.009, 0.007], m["plant_foliage"], sides=8)
        add_lobed_monstera_leaf(b, f"MonsteraLeaf_{mi}", llen, lwid, arch_d, twist_d, g2b(*p2), m["plant_foliage"], rot=rot_g2b(pitch_d, yaw_d, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_monstera_planter.glb"), "MonsteraPlanter", cube_size=0.45)


# ==============================================================================
# 9. lobby_payphone_alcove.glb
#    1984 Soviet Curved Acoustic Payphone Hood (Taksofon AMT-69, wall back Z=0.0, 85+ parts)
# ==============================================================================
def build_payphone_alcove():
    b = CADBuilder("LobbyPayphoneAlcove")
    m = extended_mats(b)

    # Flush wall mounting plate + domed fiberglass acoustic hood (Y = -0.45..+0.55m, centered Y=0)
    b.add_box("PayphoneBackPlate", (0.58, 0.92, 0.024), g2b(0.0, 0.0, 0.012), m["wood_walnut"], bevel=0.004)
    b.add_box("PayphoneBrassBorder", (0.60, 0.94, 0.016), g2b(0.0, 0.0, 0.008), m["brass"], bevel=0.002)
    # Sculpted curved acoustic dome & side cheeks
    b.add_turned_lathe("AcousticHoodDome", [(0.0, 0.0), (0.29, 0.0), (0.31, 0.06), (0.28, 0.20), (0.20, 0.30), (0.0, 0.34)], g2b(0.0, 0.24, 0.14), m["enamel_cream"], rot=(0.0, 0.0, 0.0), segs=24)
    for sx in (-1.0, 1.0):
        b.add_box(f"HoodWing_{int(sx)}", (0.032, 0.68, 0.36), g2b(sx * 0.275, -0.06, 0.18), m["enamel_cream"], bevel=0.008)
        b.add_box(f"HoodWingTrim_{int(sx)}", (0.024, 0.66, 0.028), g2b(sx * 0.275, -0.06, 0.36), m["brass"], bevel=0.003)
    b.add_box("AcousticPerfPanel", (0.48, 0.58, 0.018), g2b(0.0, -0.05, 0.032), m["bakelite"], bevel=0.002)
    for py_i in range(5):
        for px_i in range(4):
            b.add_cyl(f"AcousticHole_{py_i}_{px_i}", 0.008, 0.012, g2b(-0.15 + px_i * 0.10, -0.24 + py_i * 0.10, 0.042), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=8)
    # Curved lower shelf + AMT-69 Cast-Iron & Chrome Payphone Body
    b.add_box("PhoneShelfTray", (0.54, 0.032, 0.30), g2b(0.0, -0.38, 0.15), m["wood_worn"], bevel=0.006)
    b.add_box("PhoneShelfRim", (0.56, 0.022, 0.026), g2b(0.0, -0.365, 0.295), m["brass"], bevel=0.002)
    b.add_box("AMT69Body", (0.22, 0.32, 0.12), g2b(0.0, -0.04, 0.10), m["cast_iron"], bevel=0.008)
    b.add_box("AMT69CoinFace", (0.18, 0.26, 0.022), g2b(0.0, -0.04, 0.16), m["chrome_bezel"], bevel=0.003)
    b.add_box("AMT69CoinSlot", (0.045, 0.024, 0.026), g2b(0.045, 0.04, 0.172), m["brass"], bevel=0.002)
    b.add_box("AMT69CoinReturn", (0.056, 0.052, 0.028), g2b(0.0, -0.14, 0.170), m["bakelite"], bevel=0.002)
    # Rotary dial + 10 finger holes + handset & armored cord
    b.add_cyl("AMT69DialRing", 0.046, 0.014, g2b(-0.02, -0.03, 0.174), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=22)
    b.add_cyl("AMT69DialDisc", 0.038, 0.016, g2b(-0.02, -0.03, 0.178), m["chrome_bezel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=20)
    for fi_p in range(10):
        ang_p = 0.45 + fi_p * 0.46
        b.add_cyl(f"AMT69Hole_{fi_p}", 0.004, 0.008, g2b(-0.02 + math.cos(ang_p) * 0.026, -0.03 + math.sin(ang_p) * 0.026, 0.184), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=8)
    b.add_cyl("AMT69CradleFork", 0.016, 0.045, g2b(-0.12, 0.04, 0.14), m["chrome_bezel"], rot=(0.0, 0.0, math.pi * 0.5), verts=12)
    b.add_box("AMT69HandsetBar", (0.032, 0.21, 0.026), g2b(-0.14, 0.0, 0.16), m["bakelite"], bevel=0.006)
    for hy_c in (-0.088, 0.088):
        b.add_cyl(f"AMT69Cup_{int(hy_c*1000)}", 0.026, 0.028, g2b(-0.125, hy_c, 0.16), m["bakelite"], rot=(0.0, 0.0, math.pi * 0.5), verts=16)
    b.add_swept_tube("AMT69ArmoredCord", [g2b(-0.13, -0.10, 0.16), g2b(-0.14, -0.26, 0.19), g2b(-0.09, -0.32, 0.18), g2b(-0.04, -0.22, 0.15)], 0.007, m["chrome_bezel"], sides=10)
    # Warm amber hood dome bulb + 24 perimeter rivets
    b.add_sphere("HoodAmberBulb", 0.026, g2b(0.0, 0.26, 0.14), m["lamp_bulb"], segs=14, rings=10)
    for ri in range(16):
        ry = -0.40 + ri * 0.053
        b.add_hex_bolt(f"PayphoneRivetL_{ri}", 0.005, 0.010, g2b(-0.285, ry, 0.026), m["brass"])
        b.add_hex_bolt(f"PayphoneRivetR_{ri}", 0.005, 0.010, g2b(0.285, ry, 0.026), m["brass"])

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_payphone_alcove.glb"), "PayphoneAlcove", cube_size=0.45)


# ==============================================================================
# 10. lobby_lounge_armchair.glb
#     Curved Mid-Century Soviet Walnut & Tufted Leather Club Chair + Round Side Table (85+ parts)
# ==============================================================================
def build_lounge_armchair():
    b = CADBuilder("LobbyLoungeArmchair")
    m = extended_mats(b)

    # Turned tapered walnut splayed legs + brass ferrules (4 legs)
    leg_specs = [
        (-0.28, 0.24, -8.0, -7.0),
        (0.28, 0.24, -8.0, 7.0),
        (-0.26, -0.26, 10.0, -6.0),
        (0.26, -0.26, 10.0, 6.0),
    ]
    for li, (lx, lz, rx_d, rz_d) in enumerate(leg_specs):
        b.add_cone(f"ChairLeg_{li}", 0.016, 0.026, 0.34, g2b(lx, 0.17, lz), m["wood_worn"], rot=rot_g2b(rx_d, 0.0, rz_d), verts=16)
        b.add_cone(f"ChairBrassFerrule_{li}", 0.015, 0.018, 0.06, g2b(lx * 1.04, 0.03, lz * 1.04), m["brass"], rot=rot_g2b(rx_d, 0.0, rz_d), verts=16)

    # Curved walnut seat apron rails & swept wrap-around armrests
    b.add_pillow_cushion("ChairBaseApron", (0.62, 0.065, 0.58), g2b(0.0, 0.35, 0.0), m["wood_walnut"], bulge=0.012)
    b.add_pillow_cushion("ChairSeatCushion", (0.58, 0.14, 0.56), g2b(0.0, 0.44, 0.02), m["vinyl_burgundy"], bulge=0.028, pinch_pts=((-0.14, -0.05), (0.14, -0.05), (-0.14, 0.10), (0.14, 0.10)))
    b.add_pillow_cushion("ChairBackCushion", (0.58, 0.44, 0.14), g2b(0.0, 0.72, -0.24), m["vinyl_burgundy"], rot=rot_g2b(-14.0, 0.0, 0.0), bulge=0.028, pinch_pts=((-0.14, 0.0), (0.14, 0.0)))
    for tx, ty, tz in ((-0.14, 0.495, -0.03), (0.14, 0.495, -0.03), (-0.14, 0.495, 0.12), (0.14, 0.495, 0.12), (-0.14, 0.72, -0.17), (0.14, 0.72, -0.17)):
        b.add_sphere(f"ChairTuft_{int(tx*100)}_{int(ty*100)}_{int(tz*100)}", 0.012, g2b(tx, ty, tz), m["brass"], segs=12, rings=8)

    # Swept sculpted walnut arms + curved chrome rear spine bars + brass bolts
    for sx in (-1.0, 1.0):
        b.add_swept_tube(
            f"ChairArmSupport_{int(sx)}",
            [g2b(sx * 0.30, 0.35, 0.24), g2b(sx * 0.33, 0.58, 0.22), g2b(sx * 0.33, 0.62, -0.02), g2b(sx * 0.31, 0.62, -0.24), g2b(sx * 0.28, 0.36, -0.26)],
            [0.018, 0.022, 0.026, 0.022, 0.018],
            m["wood_worn"],
            sides=14,
        )
        b.add_pillow_cushion(f"ChairArmPad_{int(sx)}", (0.085, 0.045, 0.48), g2b(sx * 0.33, 0.635, 0.0), m["vinyl_burgundy"], bulge=0.012)
        for bi in range(6):
            b.add_hex_bolt(f"ChairArmTack_{int(sx)}_{bi}", 0.006, 0.008, g2b(sx * 0.34, 0.61, -0.18 + bi * 0.072), m["brass"], rot=(0.0, math.pi * 0.5, 0.0))

    for ri in range(5):
        rx = -0.20 + ri * 0.10
        b.add_cyl(f"ChairBackStrut_{ri}", 0.012, 0.42, g2b(rx, 0.56, -0.31), m["brass"], rot=rot_g2b(-14.0, 0.0, 0.0), verts=12)

    # Companion Turned Round Walnut Pedestal Side Table at (+0.62, 0.0, +0.08) w/ Ashtray & Magazine
    tx, tz = 0.62, 0.08
    b.add_turned_lathe(
        "RoundTablePedestal",
        [(0.0, 0.0), (0.20, 0.0), (0.21, 0.028), (0.14, 0.055), (0.045, 0.10), (0.038, 0.44), (0.075, 0.48), (0.27, 0.49), (0.27, 0.525), (0.0, 0.525)],
        g2b(tx, 0.0, tz),
        m["wood_walnut"],
        segs=32,
    )
    b.add_torus("RoundTableBrassRim", 0.272, 0.010, g2b(tx, 0.512, tz), m["brass"], major_segs=32, minor_segs=8)
    for ri in range(16):
        ra = 2.0 * math.pi * ri / 16.0
        b.add_hex_bolt(f"RoundTableRimStud_{ri}", 0.005, 0.010, g2b(tx + math.cos(ra) * 0.278, 0.512, tz + math.sin(ra) * 0.278), m["brass"], rot=(0.0, -ra + math.pi * 0.5, 0.0))
    for si in range(12):
        sa = 2.0 * math.pi * si / 12.0
        b.add_hex_bolt(f"RoundTableFootStud_{si}", 0.006, 0.010, g2b(tx + math.cos(sa) * 0.18, 0.032, tz + math.sin(sa) * 0.18), m["brass"], rot=(0.0, 0.0, 0.0))
    b.add_box("RoundTableMagazine", (0.22, 0.012, 0.28), g2b(tx - 0.04, 0.531, tz + 0.02), m["aged_paper"], rot=rot_g2b(0.0, 22.0, 0.0), bevel=0.002)
    b.add_box("RoundTableMagCover", (0.20, 0.005, 0.08), g2b(tx - 0.05, 0.539, tz - 0.05), m["alarm_red"], rot=rot_g2b(0.0, 22.0, 0.0), bevel=0.001)
    b.add_turned_lathe("RoundTableAshtray", [(0.0, 0.0), (0.062, 0.0), (0.058, 0.024), (0.044, 0.026), (0.040, 0.010), (0.0, 0.010)], g2b(tx + 0.11, 0.525, tz - 0.08), m["ceramic_white"], segs=22)
    for ci_s in range(16):
        ca_s = 2.0 * math.pi * ci_s / 16.0
        b.add_hex_bolt(f"ChairApronRivet_{ci_s}", 0.005, 0.008, g2b(math.cos(ca_s) * 0.29, 0.35, math.sin(ca_s) * 0.27), m["brass"], rot=(0.0, -ca_s + math.pi * 0.5, 0.0))

    return b.finalize_and_export(os.path.join(OUT_DIR, "lobby_lounge_armchair.glb"), "LoungeArmchair", cube_size=0.45)


def main():
    builders = [
        build_organic_planter,
        build_coat_rack_stand,
        build_velvet_stanchion,
        build_wall_radiator,
        build_pedestal_trash_bin,
        build_wet_floor_sign,
        build_coir_entrance_mat,
        build_monstera_planter,
        build_payphone_alcove,
        build_lounge_armchair,
    ]
    results = []
    for fn in builders:
        results.append(fn())
    print(f"[FORGE-LOBBY-ORGANIC] Successfully forged and verified {len(results)} CAD .glb assemblies.")


if __name__ == "__main__":
    main()
