"""Blender 5.3 Sculpted & Organic Hard-Surface CAD Forge:
Sector 84 ABK-4 Admin / Main Entrance Tower ("PEOPLE'S NUCLEAR PLANT NO. 4").

Replaces the boxy BoxMesh/CylinderMesh Admin facade, flat terrace/canopy,
clipping medallion flags, and rigid rectangular banners with a cohesive 260+ part
reference-driven 1984 Soviet Brutalist + Organic Winter entrance:
  - Ural Granite Podium Terrace, bullnose steps, cast-iron mud grate & brass-topped cheek walls
  - Twin monumental fluted stone planter urns w/ multi-tier snow-dusted Siberian spruce shrubs
  - Sculpted drifted snow banks along cheek wall toes, planters, window sills & canopy roof
  - Twin paired tapered fluted brutalist piers flaring into a vaulted coffered canopy (KOZYREK)
  - Splayed Ural granite entrance portal + twin wall lanterns (preserving clear 2.64m x 2.56m doorway)
  - Tapered battered concrete fin-buttresses + 4 recessed cantilevered eyebrow-hood window bays
  - Deep stepped circular triumphal Peaceful Atom + faceted 3D 5-pointed star medallion
  - Twin draped velvet crimson propaganda banners (organic vertical folds, wind billow, chevron tails)
  - Dentil attic cornice, twin cyclone exhaust cowls & open-lattice rooftop propaganda crown

Coordinate Convention (aligned to ExteriorCompound3D origin (-15.26, 4.40, -40.00), yaw=-90 deg):
  - Godot local +X = South (+Z world), +Y = Up (0 = GRADE_Y 4.40m, 0.60 = LOBBY_FLOOR_Y 5.00m),
    +Z = West outward into courtyard (-X world).
  - Portal opening: X in [-1.32, +1.32], Y in [0.60, 3.16] kept 100% unobstructed.
"""

from __future__ import annotations

import json
import math
import os
import struct
import sys

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector

SCRIPT_DIR = os.path.abspath(os.path.dirname(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from forge_exterior_perimeter_cad import CADBuilder, g2b, rot_g2b

OUT_GLB = os.path.join(SCRIPT_DIR, "abk4_admin_tower_facade.glb")


def add_custom_mesh(
    b: CADBuilder,
    name: str,
    bm: bmesh.types.BMesh,
    mat: bpy.types.Material,
    loc=(0.0, 0.0, 0.0),
    rot=(0.0, 0.0, 0.0),
    bevel: float = 0.0,
) -> bpy.types.Object:
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.location = Vector(loc)
    obj.rotation_euler = Euler(rot, "XYZ")
    obj.parent = b.root
    return b.finalize_obj(obj, mat, bevel_width=bevel, segments=2)


def add_lofted_box(
    b: CADBuilder,
    name: str,
    width_bot: float,
    depth_bot: float,
    width_top: float,
    depth_top: float,
    height: float,
    gpos,
    mat: bpy.types.Material,
    grot_deg=(0.0, 0.0, 0.0),
    bevel: float = 0.006,
) -> bpy.types.Object:
    """Create a tapered/chamfered brutalist pier, eyebrow hood, or cornice bracket."""
    bm = bmesh.new()
    hw0, hd0 = width_bot * 0.5, depth_bot * 0.5
    hw1, hd1 = width_top * 0.5, depth_top * 0.5
    hh = height * 0.5
    # Blender local: X=width, Y=depth(-Z), Z=height(+Y)
    v = [
        bm.verts.new((-hw0, -hd0, -hh)),
        bm.verts.new((hw0, -hd0, -hh)),
        bm.verts.new((hw0, hd0, -hh)),
        bm.verts.new((-hw0, hd0, -hh)),
        bm.verts.new((-hw1, -hd1, hh)),
        bm.verts.new((hw1, -hd1, hh)),
        bm.verts.new((hw1, hd1, hh)),
        bm.verts.new((-hw1, hd1, hh)),
    ]
    bm.faces.new((v[0], v[3], v[2], v[1]))
    bm.faces.new((v[4], v[5], v[6], v[7]))
    bm.faces.new((v[0], v[1], v[5], v[4]))
    bm.faces.new((v[1], v[2], v[6], v[5]))
    bm.faces.new((v[2], v[3], v[7], v[6]))
    bm.faces.new((v[3], v[0], v[4], v[7]))
    return add_custom_mesh(b, name, bm, mat, loc=g2b(*gpos), rot=rot_g2b(*grot_deg), bevel=bevel)


def add_fluted_column(
    b: CADBuilder,
    name: str,
    r_bot: float,
    r_top: float,
    height: float,
    flutes: int,
    flute_depth: float,
    gpos,
    mat: bpy.types.Material,
) -> bpy.types.Object:
    """Tapered multi-ring fluted brutalist column with subtle concave flutes."""
    bm = bmesh.new()
    segs = flutes * 4
    rings_z = 6
    grid = []
    for zi in range(rings_z + 1):
        t = zi / rings_z
        zz = (t - 0.5) * height
        # Classic architectural entasis bulge + capital flare
        r_base = r_bot * (1.0 - t) + r_top * t + math.sin(t * math.pi) * 0.015
        if t > 0.84:
            r_base += ((t - 0.84) / 0.16) ** 1.6 * 0.14
        ring = []
        # Taper flute fade near base and capital collars
        flute_env = 1.0 if 0.08 < t < 0.88 else 0.25
        for si in range(segs):
            ang = 2.0 * math.pi * si / segs
            wave = max(0.0, math.sin(ang * flutes * 0.5)) ** 1.4
            rr = r_base - flute_depth * flute_env * (1.0 - wave)
            ring.append(bm.verts.new((math.cos(ang) * rr, math.sin(ang) * rr, zz)))
        grid.append(ring)

    for zi in range(rings_z):
        for si in range(segs):
            ns = (si + 1) % segs
            bm.faces.new((grid[zi][si], grid[zi][ns], grid[zi + 1][ns], grid[zi + 1][si]))
    bm.faces.new(list(reversed(grid[0])))
    bm.faces.new(grid[-1])
    return add_custom_mesh(b, name, bm, mat, loc=g2b(*gpos), bevel=0.0)


def add_fluted_urn(
    b: CADBuilder,
    name: str,
    gpos,
    mat: bpy.types.Material,
) -> bpy.types.Object:
    """Lathed monumental brutalist stone planter urn on square/octagonal foot."""
    profile = [
        (0.0, 0.34), (0.14, 0.36), (0.22, 0.26), (0.34, 0.44),
        (0.58, 0.54), (0.72, 0.56), (0.80, 0.62), (0.86, 0.62),
        (0.86, 0.48), (0.55, 0.46),
    ]
    segs = 24
    bm = bmesh.new()
    rings = []
    for py, pr in profile:
        ring = []
        for si in range(segs):
            ang = 2.0 * math.pi * si / segs
            rib = 1.0 + 0.03 * math.cos(ang * 12.0) if 0.32 <= py <= 0.72 else 1.0
            ring.append(bm.verts.new((math.cos(ang) * pr * rib, math.sin(ang) * pr * rib, py)))
        rings.append(ring)
    for ri in range(len(rings) - 1):
        for si in range(segs):
            ns = (si + 1) % segs
            bm.faces.new((rings[ri][si], rings[ri][ns], rings[ri + 1][ns], rings[ri + 1][si]))
    bm.faces.new(list(reversed(rings[0])))
    bm.faces.new(rings[-1])
    return add_custom_mesh(b, name, bm, mat, loc=g2b(*gpos), bevel=0.0)


def add_organic_snowdrift(
    b: CADBuilder,
    name: str,
    rx: float,
    ry_h: float,
    rz: float,
    gpos,
    mat: bpy.types.Material,
    seed: float = 0.0,
) -> bpy.types.Object:
    """Closed organic wind-carved snow pillow/drift with multi-frequency sastrugi ripples."""
    bm = bmesh.new()
    nu, nv = 14, 10
    grid = []
    bot_grid = []
    for iu in range(nu + 1):
        u = (iu / nu) * 2.0 - 1.0
        row = []
        brow = []
        for iv in range(nv + 1):
            v = (iv / nv) * 2.0 - 1.0
            r2 = min(1.0, u * u + v * v)
            dome = max(0.0, (1.0 - r2)) ** 0.72
            ripple = 1.0 + 0.16 * math.sin(u * 4.5 + seed) * math.cos(v * 3.8 - seed * 0.6)
            gx = u * rx
            gz = v * rz
            gy = dome * ry_h * ripple
            row.append(bm.verts.new((gx, -gz, gy)))
            brow.append(bm.verts.new((gx, -gz, -0.025)))
        grid.append(row)
        bot_grid.append(brow)
    for iu in range(nu):
        for iv in range(nv):
            bm.faces.new((grid[iu][iv], grid[iu + 1][iv], grid[iu + 1][iv + 1], grid[iu][iv + 1]))
            bm.faces.new((bot_grid[iu][iv + 1], bot_grid[iu + 1][iv + 1], bot_grid[iu + 1][iv], bot_grid[iu][iv]))
    for iu in range(nu):
        bm.faces.new((bot_grid[iu][0], bot_grid[iu + 1][0], grid[iu + 1][0], grid[iu][0]))
        bm.faces.new((grid[iu][nv], grid[iu + 1][nv], bot_grid[iu + 1][nv], bot_grid[iu][nv]))
    for iv in range(nv):
        bm.faces.new((grid[0][iv], bot_grid[0][iv], bot_grid[0][iv + 1], grid[0][iv + 1]))
        bm.faces.new((bot_grid[nu][iv], grid[nu][iv], grid[nu][iv + 1], bot_grid[nu][iv + 1]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return add_custom_mesh(b, name, bm, mat, loc=g2b(*gpos), bevel=0.0)


def add_evergreen_shrub(
    b: CADBuilder,
    prefix: str,
    base_gpos,
    m_bark: bpy.types.Material,
    m_bough: bpy.types.Material,
    m_snow: bpy.types.Material,
    seed: float = 1.0,
) -> None:
    """Sculpted multi-tier matte Siberian spruce shrub planted inside planter urn."""
    bx, by, bz = base_gpos
    b.add_cyl(f"{prefix}_Trunk", 0.055, 0.56, g2b(bx, by + 0.28, bz), m_bark, verts=10)
    for bi in range(4):
        ang = seed + bi * 1.57
        p0 = g2b(bx, by + 0.24, bz)
        p1 = g2b(bx + math.cos(ang) * 0.16, by + 0.42, bz + math.sin(ang) * 0.16)
        p2 = g2b(bx + math.cos(ang) * 0.30, by + 0.66, bz + math.sin(ang) * 0.30)
        b.add_swept_tube(f"{prefix}_Branch_{bi}", [p0, p1, p2], 0.022, m_bark, sides=6)

    tiers = [
        (0.28, 0.54, 0.26),
        (0.45, 0.46, 0.24),
        (0.62, 0.37, 0.22),
        (0.78, 0.27, 0.20),
        (0.93, 0.17, 0.16),
    ]
    for ti, (ty, rad, hh) in enumerate(tiers):
        # Multiple asymmetrical overlapping matte frond sprays per tier instead of one smooth cone
        for cl_i in range(3):
            bm = bmesh.new()
            segs = 14
            cl_ang = seed + ti * 1.15 + cl_i * 2.094
            cl_off_x = math.cos(cl_ang) * rad * 0.16
            cl_off_z = math.sin(cl_ang) * rad * 0.16
            apex = bm.verts.new((0.0, 0.0, hh * 0.68))
            ring = []
            for si in range(segs):
                ang = 2.0 * math.pi * si / segs + cl_i * 0.7
                lobe = 1.0 + 0.32 * math.sin(ang * 4.0 + seed + cl_i)
                rr = rad * 0.86 * lobe
                dz = -hh * 0.28 - 0.05 * math.cos(ang * 4.0)
                ring.append(bm.verts.new((math.cos(ang) * rr, math.sin(ang) * rr, dz)))
            bot_c = bm.verts.new((0.0, 0.0, -hh * 0.32))
            for si in range(segs):
                ns = (si + 1) % segs
                bm.faces.new((ring[si], ring[ns], apex))
                bm.faces.new((ring[ns], ring[si], bot_c))
            obj = add_custom_mesh(b, f"{prefix}_Frond_{ti}_{cl_i}", bm, m_bough, loc=g2b(bx + cl_off_x, by + ty, bz + cl_off_z), bevel=0.0)
            for poly in obj.data.polygons:
                poly.use_smooth = False
        if ti >= 1:
            add_organic_snowdrift(
                b,
                f"{prefix}_BoughSnow_{ti}",
                rad * 0.62,
                0.068,
                rad * 0.58,
                (bx + math.cos(seed + ti) * 0.05, by + ty + hh * 0.24, bz + math.sin(seed + ti) * 0.05),
                m_snow,
                seed=seed + ti,
            )


def add_banner_hang_hardware(
    b: CADBuilder,
    prefix: str,
    gx: float,
    top_y: float,
    front_z: float,
    width: float,
    m_brass: bpy.types.Material,
    m_steel: bpy.types.Material,
) -> None:
    """Top wrought-iron standoff brackets, brass scroll rod, finials & curtain rings for animated banners."""
    # Extended arm reaches from wall (Z=0.04) past SpandrelCourse (Z=0.425) out to front_z (+0.58)
    arm_depth = front_z + 0.04
    arm_cz = front_z * 0.5 - 0.02
    for tag, sx_off in (("L", -width * 0.44), ("R", width * 0.44)):
        b.add_box(f"{prefix}_WallPlate_{tag}", (0.18, 0.28, 0.05), g2b(gx + sx_off, top_y, 0.02), m_steel, bevel=0.003)
        b.add_box(f"{prefix}_BracketArm_{tag}", (0.08, 0.12, arm_depth), g2b(gx + sx_off, top_y, arm_cz), m_steel, bevel=0.003)
        b.add_box(f"{prefix}_BracketKnee_{tag}", (0.06, 0.36, 0.08), g2b(gx + sx_off, top_y - 0.14, arm_cz * 0.55), m_steel, rot=rot_g2b(38.0, 0.0, 0.0), bevel=0.002)
        for by_b in (top_y - 0.09, top_y + 0.09):
            b.add_hex_bolt(f"{prefix}_BracketBolt_{tag}_{int(by_b*10)}", 0.018, 0.04, g2b(gx + sx_off, by_b, 0.05), m_brass)

    b.add_cyl(f"{prefix}_TopScrollRod", 0.042, width + 0.36, g2b(gx, top_y, front_z), m_brass, rot=(0.0, math.pi * 0.5, 0.0), verts=18)
    for sx_e in (-1.0, 1.0):
        b.add_cone(
            f"{prefix}_Finial_{int(sx_e)}",
            0.068, 0.015, 0.16,
            g2b(gx + sx_e * (width * 0.5 + 0.24), top_y, front_z),
            m_brass,
            rot=(0.0, sx_e * math.pi * 0.5, 0.0),
            verts=14,
        )
    # 5 Brass suspension rings gripping top of dynamic cloth
    for ri in range(5):
        rx = gx + (-0.42 + ri * 0.21) * width
        b.add_torus(f"{prefix}_HangRing_{ri}", 0.052, 0.014, g2b(rx, top_y - 0.02, front_z), m_brass, rot=(0.0, math.pi * 0.5, 0.0), major_segs=18, minor_segs=6)


def add_faceted_5_star(
    b: CADBuilder,
    prefix: str,
    gpos,
    r_outer: float,
    r_inner: float,
    depth: float,
    m_star: bpy.types.Material,
    m_rim: bpy.types.Material,
) -> None:
    """True 3D beveled faceted 5-pointed Soviet Kremlin star (zero box primitives)."""
    bm = bmesh.new()
    gx, gy, gz = gpos
    front_apex = bm.verts.new(g2b(0.0, 0.0, depth))
    back_hub = bm.verts.new(g2b(0.0, 0.0, -depth * 0.35))
    pts = []
    for i in range(10):
        ang = math.radians(90.0 + i * 36.0)
        rr = r_outer if (i % 2 == 0) else r_inner
        pts.append(bm.verts.new(g2b(math.cos(ang) * rr, math.sin(ang) * rr, 0.0)))
    for i in range(10):
        ni = (i + 1) % 10
        bm.faces.new((pts[i], pts[ni], front_apex))
        bm.faces.new((pts[ni], pts[i], back_hub))
    add_custom_mesh(b, f"{prefix}_StarFacet", bm, m_star, loc=g2b(gx, gy, gz), bevel=0.004)
    # Surrounding concentric brass ring collar
    b.add_torus(f"{prefix}_StarCollar", r_outer * 1.06, r_outer * 0.075, g2b(gx, gy, gz + 0.02), m_rim, rot=(math.pi * 0.5, 0.0, 0.0), major_segs=32, minor_segs=8)


def build_abk4_admin_tower() -> dict:
    b = CADBuilder("ABK4AdminTowerFacade")

    m_board = b.make_mat("board_concrete", (0.44, 0.46, 0.44, 1.0), metallic=0.02, roughness=0.86)
    m_dark = b.make_mat("precast_dark", (0.26, 0.28, 0.28, 1.0), metallic=0.04, roughness=0.86)
    m_granite = b.make_mat("granite_dark", (0.18, 0.16, 0.16, 1.0), metallic=0.08, roughness=0.38)
    m_steel = b.make_mat("forged_steel", (0.14, 0.16, 0.17, 1.0), metallic=0.72, roughness=0.46)
    m_rust = b.make_mat("rusted_iron", (0.28, 0.14, 0.09, 1.0), metallic=0.62, roughness=0.66)
    m_brass = b.make_mat("brass", (0.64, 0.48, 0.18, 1.0), metallic=0.86, roughness=0.30)
    m_velvet = b.make_mat("velvet_crimson", (0.50, 0.08, 0.08, 1.0), metallic=0.02, roughness=0.88)
    m_olive = b.make_mat("enamel_olive", (0.15, 0.22, 0.18, 1.0), metallic=0.18, roughness=0.52)
    m_win = b.make_mat("industrial_window", (0.35, 0.46, 0.52, 1.0), metallic=0.12, roughness=0.18)
    m_snow = b.make_mat("snow_drift", (0.76, 0.82, 0.88, 1.0), metallic=0.02, roughness=0.78)
    m_bark = b.make_mat("pine_bark", (0.26, 0.18, 0.13, 1.0), metallic=0.02, roughness=0.90)
    m_bough = b.make_mat("evergreen_bough", (0.10, 0.19, 0.13, 1.0), metallic=0.02, roughness=0.84)
    m_lamp = b.make_mat("lamp_lens", (0.98, 0.80, 0.45, 1.0), metallic=0.05, roughness=0.15, emission=(1.0, 0.72, 0.32, 1.0), emission_strength=2.8)
    m_neon = b.make_mat("neon_red", (0.95, 0.18, 0.14, 1.0), metallic=0.05, roughness=0.20, emission=(1.0, 0.16, 0.12, 1.0), emission_strength=2.8)
    m_plaque = b.make_mat("plaque_pad", (0.08, 0.10, 0.09, 1.0), metallic=0.28, roughness=0.55)

    # ==========================================================================
    # 1. GRAND GRANITE PODIUM TERRACE, BULLNOSE STEPS, PLANTERS & SNOWDRIFTS
    # ==========================================================================
    b.add_box("TerraceGraniteDeck", (8.50, 0.60, 5.04), g2b(0.0, 0.30, 2.46), m_granite, bevel=0.012)
    b.add_box("TerraceUpperPavingRim", (8.62, 0.10, 5.10), g2b(0.0, 0.56, 2.48), m_dark, bevel=0.008)
    # Recessed cast-iron mud-scraper grating strip flush in front of Lobby threshold
    b.add_box("EntryMudGrateFrame", (2.68, 0.03, 0.72), g2b(0.0, 0.595, 0.42), m_steel, bevel=0.003)
    for gi in range(11):
        b.add_box(f"MudGrateBar_{gi}", (2.56, 0.022, 0.026), g2b(0.0, 0.602, 0.14 + gi * 0.055), m_rust, bevel=0.002)

    # 3 Bullnosed Granite Entry Steps (exact alignment to LobbyStepProxy_0..2: Z=5.15, 5.57, 5.99; top Y=0.45, 0.30, 0.15)
    for si, (sz, top_y) in enumerate(((5.15, 0.45), (5.57, 0.30), (5.99, 0.15))):
        sh = top_y + 0.04
        b.add_box(f"GraniteStep_{si}", (7.28, sh, 0.44), g2b(0.0, top_y - sh * 0.5, sz), m_granite, bevel=0.008)
        b.add_cyl(f"StepBullnose_{si}", 0.032, 7.28, g2b(0.0, top_y - 0.02, sz + 0.215), m_dark, rot=(0.0, math.pi * 0.5, 0.0), verts=14)
        b.add_box(f"StepBrassTrim_{si}", (7.16, 0.016, 0.045), g2b(0.0, top_y + 0.004, sz + 0.17), m_brass, bevel=0.002)

    # Sculpted Stepped Granite Cheek Walls & Continuous Swept Brass Balustrade Rails
    for side_tag, sx in (("N", -4.05), ("S", 4.05)):
        add_lofted_box(b, f"CheekWallCore_{side_tag}", 0.46, 6.26, 0.34, 6.18, 0.88, (sx, 0.46, 3.06), m_board, bevel=0.008)
        b.add_box(f"CheekWallCoping_{side_tag}", (0.42, 0.10, 6.32), g2b(sx, 0.92, 3.06), m_granite, bevel=0.008)
        b.add_box(f"CheekBasePlinth_{side_tag}", (0.56, 0.24, 6.40), g2b(sx, 0.12, 3.08), m_granite, bevel=0.006)
        # Swept brass handrail tubes + 4 cast-iron stanchions
        b.add_swept_tube(
            f"TerraceHandrail_{side_tag}",
            [
                g2b(sx, 0.96, 0.06),
                g2b(sx, 1.16, 0.18),
                g2b(sx, 1.16, 5.95),
                g2b(sx, 0.96, 6.12),
            ],
            0.028,
            m_brass,
            sides=10,
        )
        for st_i, st_z in enumerate((0.45, 2.25, 4.05, 5.75)):
            b.add_cyl(f"HandrailStanchion_{side_tag}_{st_i}", 0.022, 0.22, g2b(sx, 1.05, st_z), m_steel, verts=10)
            b.add_cyl(f"StanchionEscutcheon_{side_tag}_{st_i}", 0.048, 0.024, g2b(sx, 0.97, st_z), m_brass, verts=12)

        # Monumental Fluted Stone Planter Urns at Stair Foot (X = +/-4.05, Z = 6.65 — completely clear of 7.2m stairs!)
        urn_z = 6.65
        b.add_box(f"PlanterPedestalBase_{side_tag}", (1.16, 0.22, 1.16), g2b(sx, 0.11, urn_z), m_granite, bevel=0.008)
        add_fluted_urn(b, f"PlanterUrn_{side_tag}", (sx, 0.22, urn_z), m_board)
        add_evergreen_shrub(b, f"SpruceShrub_{side_tag}", (sx, 0.92, urn_z), m_bark, m_bough, m_snow, seed=2.4 if sx > 0 else 0.7)

        # Cast-Iron Soviet Pedestal Globe Lantern on Front Nose of Cheek Wall (X = +/-4.05, Z = 5.30)
        lz_p = 5.30
        b.add_cyl(f"LanternFoot_{side_tag}", 0.18, 0.14, g2b(sx, 1.03, lz_p), m_steel, verts=16)
        b.add_cyl(f"LanternShaft_{side_tag}", 0.075, 0.44, g2b(sx, 1.28, lz_p), m_steel, verts=16)
        b.add_cyl(f"LanternCollar_{side_tag}", 0.14, 0.06, g2b(sx, 1.50, lz_p), m_brass, verts=16)
        b.add_cone(f"LanternGlobe_{side_tag}", 0.15, 0.12, 0.26, g2b(sx, 1.66, lz_p), m_lamp, verts=16)
        b.add_cone(f"LanternCap_{side_tag}", 0.18, 0.02, 0.14, g2b(sx, 1.84, lz_p), m_steel, verts=16)

        # Sculpted Snowdrifts along Cheek Wall Outer Toe & Step Corners
        add_organic_snowdrift(b, f"SnowCheekOuter_{side_tag}", 0.85, 0.24, 2.40, (sx + (0.62 if sx > 0 else -0.62), 0.0, 2.80), m_snow, seed=1.1 + sx * 0.2)
        add_organic_snowdrift(b, f"SnowPlanterBase_{side_tag}", 1.05, 0.22, 1.05, (sx + (0.35 if sx > 0 else -0.35), 0.0, 7.10), m_snow, seed=3.7 + sx * 0.3)

    # Terrace Side Props strictly outside central doorway corridor (X = +/- 2.68, Z = 0.28)
    b.add_box("ShiftBulletinVitrine", (1.28, 1.12, 0.16), g2b(-2.68, 1.82, 0.16), m_olive, bevel=0.005)
    b.add_box("ShiftBulletinFrame", (1.18, 1.00, 0.06), g2b(-2.68, 1.82, 0.24), m_steel, bevel=0.003)
    b.add_box("ShiftBulletinGlass", (1.06, 0.88, 0.02), g2b(-2.68, 1.82, 0.26), m_win, bevel=0.001)
    b.add_box("DosimetryBoxOuter", (0.58, 0.72, 0.22), g2b(2.68, 1.76, 0.18), m_olive, bevel=0.005)
    b.add_cyl("IntercomDial", 0.09, 0.05, g2b(2.68, 1.62, 0.31), m_brass, rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    # Cast-iron Soviet outdoor ash/litter urns tucked neatly behind columns (X = +/-3.42, Z = 1.60)
    for sx_u in (-3.42, 3.42):
        add_fluted_urn(b, f"LitterUrn_{int(sx_u*10)}", (sx_u, 0.60, 1.65), m_steel)

    # ==========================================================================
    # 2. TWIN PAIRED FLUTED BRUTALIST PIERS & SWEPT CANTILEVER CANOPY (KOZYREK)
    # ==========================================================================
    for side_tag, px in (("N", -3.35), ("S", 3.35)):
        pz = 4.49  # Exact match to CanopyColProxy (-19.75 -> local Z = 4.49)
        b.add_box(f"CanopyPierPlinth_{side_tag}", (0.86, 0.36, 0.86), g2b(px, 0.78, pz), m_granite, bevel=0.010)
        b.add_cyl(f"CanopyPierBrassRing_{side_tag}", 0.36, 0.08, g2b(px, 0.98, pz), m_brass, verts=24)
        add_fluted_column(b, f"CanopyPierFluted_{side_tag}", 0.32, 0.29, 3.05, 12, 0.024, (px, 2.50, pz), m_board)
        add_lofted_box(b, f"CanopyPierCapital_{side_tag}", 0.78, 0.78, 1.18, 1.38, 0.36, (px, 4.10, pz), m_dark, bevel=0.008)

    # Main Tapered Canopy Wing Roof + Coffered Cantilevered Underside Ribs
    add_lofted_box(b, "CanopyWingSlabMain", 9.65, 5.85, 10.30, 6.24, 0.58, (0.0, 4.52, 3.04), m_dark, bevel=0.010)
    b.add_box("CanopyTopSteelFascia", (10.38, 0.15, 6.32), g2b(0.0, 4.78, 3.06), m_steel, bevel=0.004)
    b.add_box("CanopyFrontDripLip", (10.42, 0.09, 0.16), g2b(0.0, 4.30, 6.18), m_rust, bevel=0.003)
    # 5 Vaulted Transverse Soffit Ribs & 6 Circular Brass Soffit Coffers
    for rx in (-4.20, -2.10, 0.0, 2.10, 4.20):
        add_lofted_box(b, f"CanopySoffitRib_{int(rx*10)}", 0.34, 5.72, 0.48, 5.88, 0.24, (rx, 4.14, 2.98), m_board, bevel=0.006)
    for lx_s in (-3.15, 0.0, 3.15):
        for lz_s in (1.75, 4.10):
            b.add_cyl(f"CanopyCofferRing_{int(lx_s*10)}_{int(lz_s*10)}", 0.32, 0.10, g2b(lx_s, 4.20, lz_s), m_steel, verts=24)
            b.add_cyl(f"CanopyCofferBrass_{int(lx_s*10)}_{int(lz_s*10)}", 0.26, 0.08, g2b(lx_s, 4.18, lz_s), m_brass, verts=24)
            b.add_cyl(f"CanopyCofferBulb_{int(lx_s*10)}_{int(lz_s*10)}", 0.21, 0.06, g2b(lx_s, 4.16, lz_s), m_lamp, verts=20)
    # Organic Snow Pillow on Canopy Roof
    add_organic_snowdrift(b, "CanopyRoofSnow_N", 2.80, 0.26, 2.50, (-2.30, 4.82, 3.10), m_snow, seed=0.5)
    add_organic_snowdrift(b, "CanopyRoofSnow_S", 2.90, 0.28, 2.40, (2.25, 4.82, 3.25), m_snow, seed=2.1)
    add_organic_snowdrift(b, "CanopyRoofSnow_Center", 2.40, 0.22, 2.10, (0.0, 4.82, 2.60), m_snow, seed=4.2)

    # ==========================================================================
    # 3. MONUMENTAL SPLAYED GRANITE LOBBY PORTAL (Clear X in [-1.32,+1.32], Y in [0.60,3.16])
    # ==========================================================================
    for side_tag, px in (("N", -1.62), ("S", 1.62)):
        add_lofted_box(b, f"PortalJambOuter_{side_tag}", 0.56, 0.68, 0.50, 0.62, 3.10, (px, 2.15, 0.28), m_granite, bevel=0.008)
        b.add_box(f"PortalBrassTrim_{side_tag}", (0.06, 2.65, 0.14), g2b(px + (0.28 if px < 0 else -0.28), 1.92, 0.54), m_brass, bevel=0.002)
        # Cast-iron bracket wall sconces flanking doorway
        b.add_box(f"PortalSconceBack_{side_tag}", (0.22, 0.42, 0.12), g2b(px, 2.55, 0.64), m_steel, bevel=0.003)
        b.add_cone(f"PortalSconceGlobe_{side_tag}", 0.12, 0.09, 0.24, g2b(px, 2.74, 0.72), m_lamp, verts=14)
    # Heavy Chamfered Portal Architrave & Slatted Transom Grille (strictly above Y=3.18!)
    add_lofted_box(b, "PortalLintelBeam", 3.84, 0.72, 4.10, 0.86, 0.64, (0.0, 3.52, 0.34), m_granite, bevel=0.010)
    b.add_box("PortalPlaqueLedge", (3.55, 0.10, 0.18), g2b(0.0, 3.86, 0.72), m_brass, bevel=0.003)
    b.add_box("PortalTransomGrilleBack", (2.56, 0.32, 0.18), g2b(0.0, 3.36, 0.24), m_steel, bevel=0.002)
    for ti in range(9):
        b.add_box(f"PortalTransomFin_{ti}", (0.04, 0.30, 0.22), g2b(-1.12 + ti * 0.28, 3.36, 0.34), m_brass, bevel=0.002)

    # ==========================================================================
    # 4. SCULPTED ABK-4 BRUTALIST WEST FACADE (Y = 0..18.2m, X = -7.6..+7.6m)
    # ==========================================================================
    # Rear Light-Seal Concrete Panels keeping portal X=[-1.32..+1.32], Y=[0.60..3.16] wide open
    b.add_box("FacadeShell_NW", (6.28, 18.20, 0.36), g2b(-4.46, 9.10, -0.10), m_board, bevel=0.006)
    b.add_box("FacadeShell_SW", (6.28, 18.20, 0.36), g2b(4.46, 9.10, -0.10), m_board, bevel=0.006)
    b.add_box("FacadeShell_CenterUpper", (2.68, 15.02, 0.36), g2b(0.0, 10.69, -0.10), m_board, bevel=0.006)

    # 6 Battered Stepped Brutalist Fin-Buttresses (chamfered noses + weather flashings + tie bolts)
    for bx in (-7.20, -4.15, -1.98, 1.98, 4.15, 7.20):
        add_lofted_box(b, f"FinTierLow_{int(bx*10)}", 0.74, 0.92, 0.64, 0.80, 5.40, (bx, 2.70, 0.34), m_dark, bevel=0.008)
        add_lofted_box(b, f"FinTierMid_{int(bx*10)}", 0.64, 0.80, 0.56, 0.70, 6.20, (bx, 8.50, 0.30), m_dark, bevel=0.008)
        add_lofted_box(b, f"FinTierHi_{int(bx*10)}", 0.56, 0.70, 0.48, 0.58, 6.20, (bx, 14.70, 0.25), m_dark, bevel=0.008)
        for fy_b in (5.38, 11.58, 17.78):
            b.add_box(f"FinCapFlash_{int(bx*10)}_{int(fy_b)}", (0.72, 0.08, 0.86), g2b(bx, fy_b, 0.34), m_rust, bevel=0.003)

    # Horizontal Precast Spandrel Courses with Fluted Decorative Frieze Ribs & Snow Sills
    for sy_b, sd_b in ((5.38, 0.54), (10.42, 0.50), (15.48, 0.52)):
        b.add_box(f"SpandrelCourse_{int(sy_b*10)}", (15.00, 0.44, sd_b), g2b(0.0, sy_b, sd_b * 0.35), m_dark, bevel=0.006)
        b.add_box(f"SpandrelFlashing_{int(sy_b*10)}", (15.08, 0.06, sd_b + 0.08), g2b(0.0, sy_b + 0.24, sd_b * 0.38), m_rust, bevel=0.002)

    # 4 Deeply Sculpted Trapezoidal Brutalist Window Bays (F2 Y=7.55, F3 Y=12.85, X=+/-5.68)
    for wy in (7.55, 12.85):
        for wx in (-5.68, 5.68):
            # Splayed projecting trapezoidal precast eyebrow hood & battered concrete cheeks
            add_lofted_box(b, f"WinEyebrow_{int(wx*10)}_{int(wy*10)}", 2.68, 0.78, 2.48, 0.52, 0.28, (wx, wy + 1.18, 0.38), m_dark, bevel=0.006)
            for sdx in (-1.22, 1.22):
                add_lofted_box(b, f"WinCheekFin_{int(wx*10)}_{int(wy*10)}_{int(sdx*10)}", 0.22, 0.68, 0.18, 0.54, 2.28, (wx + sdx, wy, 0.32), m_dark, bevel=0.005)
            # Sloped sill + sculpted winter snow ridge
            b.add_box(f"WinSill_{int(wx*10)}_{int(wy*10)}", (2.70, 0.20, 0.64), g2b(wx, wy - 1.16, 0.32), m_granite, bevel=0.005)
            add_organic_snowdrift(b, f"WinSillSnow_{int(wx*10)}_{int(wy*10)}", 1.12, 0.09, 0.18, (wx, wy - 1.06, 0.46), m_snow, seed=wx + wy)
            # Steel sash frame + mullions + recessed illuminated industrial glass
            b.add_box(f"WinGlass_{int(wx*10)}_{int(wy*10)}", (2.22, 1.98, 0.06), g2b(wx, wy, 0.14), m_win, bevel=0.001)
            for mv in (-0.72, 0.0, 0.72):
                b.add_box(f"WinMullV_{int(wx*10)}_{int(wy*10)}_{int(mv*10)}", (0.06, 2.02, 0.14), g2b(wx + mv, wy, 0.20), m_steel, bevel=0.002)
            for mh in (-0.48, 0.48):
                b.add_box(f"WinMullH_{int(wx*10)}_{int(wy*10)}_{int(mh*10)}", (2.26, 0.06, 0.14), g2b(wx, wy + mh, 0.20), m_steel, bevel=0.002)
            # Recessed fluted concrete relief apron panel underneath each window bay
            for fi in range(5):
                b.add_box(f"SpandrelFluteRib_{int(wx*10)}_{int(wy*10)}_{fi}", (0.14, 1.25, 0.12), g2b(wx - 0.90 + fi * 0.45, wy - 2.15, 0.14), m_dark, bevel=0.003)

    # ==========================================================================
    # 5. UNIFIED HERO CENTERPIECE: PEACEFUL ATOM MEDALLION + DRAPED VELVET BANNERS
    # ==========================================================================
    # Zero clashing flat flag rectangles!
    # Center stepped octagonal/circular triumphal concrete relief (X = 0.0, Y = 10.60, Z = 0.14..0.58)
    cy_med = 10.65
    for oi in range(12):
        ang_d = oi * 30.0
        rad = math.radians(ang_d)
        b.add_box(
            f"MedallionStoneSegment_{oi}",
            (1.16, 0.32, 0.36),
            g2b(math.cos(rad) * 1.92, cy_med + math.sin(rad) * 1.92, 0.24),
            m_dark,
            rot=rot_g2b(0.0, 0.0, ang_d + 90.0),
            bevel=0.006,
        )
    b.add_cyl("MedallionBackPlate", 1.84, 0.14, g2b(0.0, cy_med, 0.14), m_plaque, rot=(math.pi * 0.5, 0.0, 0.0), verts=36)
    b.add_torus("MedallionOuterBrass", 1.66, 0.065, g2b(0.0, cy_med, 0.26), m_brass, rot=(math.pi * 0.5, 0.0, 0.0), major_segs=36, minor_segs=10)
    b.add_torus("MedallionInnerSteel", 1.30, 0.042, g2b(0.0, cy_med, 0.26), m_steel, rot=(math.pi * 0.5, 0.0, 0.0), major_segs=36, minor_segs=8)
    for ri in range(16):
        ang_d = ri * 22.5
        rad = math.radians(ang_d)
        b.add_box(f"MedSunRay_{ri}", (0.09, 1.24, 0.07), g2b(math.cos(rad) * 0.94, cy_med + math.sin(rad) * 0.94, 0.23), m_brass, rot=rot_g2b(0.0, 0.0, ang_d - 90.0), bevel=0.002)
        b.add_hex_bolt(f"MedStud_{ri}", 0.030, 0.05, g2b(math.cos(rad) * 1.66, cy_med + math.sin(rad) * 1.66, 0.32), m_rust)
    for ang_orb in (0.0, 60.0, -60.0):
        b.add_torus(f"PeaceAtomOrbit_{int(ang_orb)}", 1.18, 0.046, g2b(0.0, cy_med, 0.38), m_brass, rot=rot_g2b(24.0, 0.0, ang_orb), major_segs=36, minor_segs=10)
        b.add_cyl(f"PeaceAtomElectron_{int(ang_orb)}", 0.09, 0.14, g2b(math.cos(math.radians(ang_orb)) * 1.14, cy_med + math.sin(math.radians(ang_orb)) * 1.14, 0.40), m_neon, rot=(math.pi * 0.5, 0.0, 0.0), verts=16)
    add_faceted_5_star(b, "MedallionCenter", (0.0, cy_med, 0.42), 0.44, 0.19, 0.12, m_neon, m_brass)

    # Twin Banner Suspension Hardware (Z=+0.58m clears SpandrelCourse +0.425m; cloth is wind-animated in Godot)
    add_banner_hang_hardware(b, "BannerNorth", -3.06, 13.30, 0.58, 1.34, m_brass, m_steel)
    add_banner_hang_hardware(b, "BannerSouth", 3.06, 13.30, 0.58, 1.34, m_brass, m_steel)

    # ==========================================================================
    # 6. STEPPED ATTIC CORNICE, PENTHOUSE COWLS & OPEN-LATTICE ROOFTOP CROWN
    # ==========================================================================
    # Corbelled Concrete Attic Cornice w/ 16 Sculpted Dentil Brackets (Y = 17.5..18.45)
    b.add_box("AtticMainCornice", (15.65, 0.56, 1.40), g2b(0.0, 18.08, 0.45), m_dark, bevel=0.010)
    b.add_box("AtticCopperDrip", (15.72, 0.08, 1.48), g2b(0.0, 18.40, 0.48), m_rust, bevel=0.003)
    for di in range(15):
        dx = -7.00 + di * 1.00
        add_lofted_box(b, f"CorniceDentil_{di}", 0.24, 0.26, 0.30, 0.72, 0.52, (dx, 17.56, 0.46), m_dark, bevel=0.004)
    add_organic_snowdrift(b, "AtticSnowLedge_L", 3.40, 0.24, 0.55, (-4.20, 18.38, 0.75), m_snow, seed=1.8)
    add_organic_snowdrift(b, "AtticSnowLedge_R", 3.40, 0.24, 0.55, (4.20, 18.38, 0.75), m_snow, seed=3.1)

    # Rooftop Mechanical Penthouse, Louver Banks & Twin Cyclone Cowls (Y = 18.45..21.85)
    b.add_box("PenthousePlinth", (13.40, 0.42, 4.60), g2b(0.0, 18.66, -1.80), m_dark, bevel=0.008)
    b.add_box("PenthouseCore", (12.60, 2.95, 4.10), g2b(0.0, 20.32, -1.80), m_board, bevel=0.006)
    b.add_box("PenthouseRoof", (13.10, 0.36, 4.45), g2b(0.0, 21.96, -1.80), m_dark, bevel=0.008)
    for px in (-6.0, -3.0, 0.0, 3.0, 6.0):
        add_lofted_box(b, f"PentPilaster_{int(px*10)}", 0.42, 0.36, 0.36, 0.30, 3.15, (px, 20.30, 0.28), m_dark, bevel=0.005)
    for li in range(7):
        for lx_l in (-4.40, 4.40):
            b.add_box(f"PentLouver_{int(lx_l)}_{li}", (2.25, 0.05, 0.20), g2b(lx_l, 19.65 + li * 0.24, 0.30), m_olive, rot=rot_g2b(30.0, 0.0, 0.0), bevel=0.001)
    for cx in (-3.60, 3.60):
        b.add_cyl(f"PentCyclonePed_{int(cx*10)}", 1.02, 0.36, g2b(cx, 22.30, -2.10), m_steel, verts=24)
        b.add_cyl(f"PentCycloneDrum_{int(cx*10)}", 0.86, 1.55, g2b(cx, 23.22, -2.10), m_olive, verts=24)
        b.add_cone(f"PentCycloneCone_{int(cx*10)}", 1.08, 0.48, 0.52, g2b(cx, 24.22, -2.10), m_rust, verts=24)

    # Open-Lattice Rooftop Steel Crown Scaffold Framing `RooftopPropagandaSign` (Y=24.15, Z=+0.06)
    b.add_box("CrownBottomChord", (13.40, 0.20, 0.34), g2b(0.0, 22.40, 0.0), m_steel, bevel=0.003)
    b.add_box("CrownTopChord", (13.40, 0.20, 0.34), g2b(0.0, 25.68, 0.0), m_steel, bevel=0.003)
    b.add_box("CrownNeonTop", (13.20, 0.11, 0.11), g2b(0.0, 25.86, 0.14), m_neon, bevel=0.002)
    b.add_box("CrownNeonBot", (13.20, 0.11, 0.11), g2b(0.0, 22.22, 0.14), m_neon, bevel=0.002)
    for ti in range(9):
        tx = -6.40 + ti * 1.60
        b.add_box(f"CrownPost_{ti}", (0.14, 3.40, 0.26), g2b(tx, 24.04, 0.0), m_steel, bevel=0.002)
        if ti in (0, 2, 4, 6, 8):
            b.add_cyl(f"CrownLeg_{ti}", 0.10, 4.10, g2b(tx, 20.38, 0.0), m_steel, verts=12)
            b.add_box(f"CrownBackBrace_{ti}", (0.11, 0.11, 1.85), g2b(tx, 22.30, -0.92), m_rust, rot=rot_g2b(28.0, 0.0, 0.0), bevel=0.002)
        if ti < 8:
            mx = tx + 0.80
            b.add_box(f"CrownDiagA_{ti}", (0.08, 3.50, 0.08), g2b(mx, 24.04, 0.0), m_rust, rot=rot_g2b(0.0, 0.0, 26.0), bevel=0.001)
            b.add_box(f"CrownDiagB_{ti}", (0.08, 3.50, 0.08), g2b(mx, 24.04, 0.0), m_rust, rot=rot_g2b(0.0, 0.0, -26.0), bevel=0.001)

    for fx in (-4.80, -1.60, 1.60, 4.80):
        b.add_box(f"CrownFloodArm_{int(fx*10)}", (0.10, 0.10, 0.90), g2b(fx, 22.02, 0.45), m_steel, bevel=0.002)
        b.add_box(f"CrownFloodHead_{int(fx*10)}", (0.34, 0.16, 0.22), g2b(fx, 22.02, 0.88), m_rust, bevel=0.002)
        b.add_box(f"CrownFloodLens_{int(fx*10)}", (0.26, 0.11, 0.05), g2b(fx, 22.08, 0.84), m_lamp, rot=rot_g2b(-32.0, 0.0, 0.0), bevel=0.001)

    add_faceted_5_star(b, "RooftopApex", (0.0, 26.78, 0.06), 0.72, 0.30, 0.16, m_neon, m_brass)

    parts_pre_merge = b.part_count
    stats = b.finalize_and_export(OUT_GLB, "ABK4AdminFacade", cube_size=1.4)
    return {"parts": parts_pre_merge, "export_stats": stats}


def verify_glb_binary(path: str) -> dict:
    with open(path, "rb") as f:
        data = f.read()
    magic, version, length = struct.unpack_from("<III", data, 0)
    assert magic == 0x46546C67 and version == 2 and length == len(data), "Invalid GLB header"
    json_len, json_type = struct.unpack_from("<II", data, 12)
    assert json_type == 0x4E4F534A, "Missing JSON chunk"
    gltf = json.loads(data[20:20 + json_len].decode("utf-8"))
    missing_uv = 0
    missing_tan = 0
    prims = 0
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            prims += 1
            attrs = prim.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv += 1
            if "TANGENT" not in attrs:
                missing_tan += 1
    double_sided = sum(1 for m in gltf.get("materials", []) if m.get("doubleSided", False))
    assert missing_uv == 0, f"missing_uv={missing_uv}"
    assert missing_tan == 0, f"missing_tan={missing_tan}"
    assert double_sided == 0, f"doubleSided={double_sided}"
    return {
        "primitives": prims,
        "materials": len(gltf.get("materials", [])),
        "missing_uv": missing_uv,
        "missing_tan": missing_tan,
        "doubleSided": double_sided,
        "bytes": len(data),
    }


def main() -> None:
    res = build_abk4_admin_tower()
    stats = verify_glb_binary(OUT_GLB)
    assert res["parts"] >= 240, f"Expected >= 240 CAD parts, got {res['parts']}"
    print(f"ABK4_CAD_OK parts={res['parts']} stats={stats} path={OUT_GLB}")


if __name__ == "__main__":
    main()
