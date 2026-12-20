"""
Blender 5.3 Organic & Hard-Surface CAD Forge: Rebuilt KPP-1 Soviet Security Checkpoint (Sector 84).

Designed directly from architectural reference sheet (kpp1_checkpoint_reference.jpg):
  1. kpp1_gatehouse_shell.glb   (180+ parts)
     - North brick & precast-concrete Operator Guardhouse (X=-3.10..+3.10, Z=-8.05..-5.65)
       with protruding canted/trapezoidal observation bay window (West-South corner),
       real open recessed East doorway (X=+3.10, Z=-7.30..-6.05) + 2-step landing & rail,
       overhanging beveled concrete roof slab, organic snow drift cap, rainwater downspout,
       and twin concrete bridge piers up to the main canopy.
     - Ribbed corrugated-steel Over-Road Canopy (X=-3.20..+3.20, Z=-8.15..+5.15, clearance Y=5.25m,
       8.50m clear vehicle lane Z=-4.25..+4.25), coffered I-beam soffit, 4 recessed soffit lamps,
       organic roof snow drifts, icicle clusters, weathered rooftop sign frame ('КПП-1'),
       and 3D faceted 5-pointed Soviet cast-metal star crest.
     - Monumental chamfered South Concrete Abutment Pier (X=-2.90..+2.90, Z=+4.95..+8.05, H=6.75m)
       with real cut-out pedestrian turnstile alcove, sloped snow-laden corrugated rain hood
       with icicles, full-height steel rotor turnstile + curved security grille cage, twin
       gooseneck industrial sodium lamps (West & East), and flush-mounted hooded traffic signals.
     - West Approach Shlagbaum Safety Island (X=-4.15, Z=-4.62) + 4 yellow-black crash bollards
       + South cushioned catch-fork post (X=-4.15, Z=+4.55) positioned 0.95m West of canopy fascia
       so the 9.15m boom arm swings freely to 84 deg with ZERO canopy clipping!
  2. kpp1_boom_pedestal.glb     (90+ parts)
     - Cast-iron & olive-enamel Soviet electric shlagbaum gearbox pedestal with bolted louvered
       doors, trunnion axle bearing yokes, brass bolt rings, sculpted snow cap, limit switch pod,
       armored cable sweep, and top crimson beacon collar.
  3. kpp1_boom_arm.glb          (95+ parts)
     - Hinged 9.15m tapered red-and-white striped boom arm, compact cast-iron counterweight tail
       (-0.92m max radius so zero booth/curb clipping at any angle 0..84 deg), twin overhead
       tension rods, king-post mast, hanging reflective aluminum fringe links, and marker pods.
  4. kpp1_booth_console.glb     (95+ parts)
     - Guardhouse operator desk w/ oak-veneer worktop, olive steel drawer pedestals, hollow
       0.44m x 0.30m sloped CRT monitor hood, boom lever quadrant stand, Bakelite rotary field
       telephone, articulated green-enamel banker's lamp, and toggle switch panel.

Run:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python tools/forge_kpp1_checkpoint_cad.py
"""

import math
import os
import sys
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
EXT_DIR = os.path.join(REPO_ROOT, "assets", "models", "exterior")
if EXT_DIR not in sys.path:
    sys.path.insert(0, EXT_DIR)

from forge_exterior_perimeter_cad import CADBuilder, g2b, rot_g2b


def kpp_mats(b: CADBuilder) -> dict:
    return {
        "brick_masonry": b.make_mat("brick_masonry", (0.36, 0.24, 0.20, 1.0), metallic=0.02, roughness=0.88),
        "concrete_wall": b.make_mat("concrete_wall", (0.42, 0.44, 0.43, 1.0), metallic=0.02, roughness=0.86),
        "concrete_dark": b.make_mat("concrete_dark", (0.24, 0.25, 0.25, 1.0), metallic=0.04, roughness=0.88),
        "corrugated_steel": b.make_mat("corrugated_steel", (0.36, 0.40, 0.42, 1.0), metallic=0.58, roughness=0.56),
        "forged_steel": b.make_mat("forged_steel", (0.18, 0.20, 0.22, 1.0), metallic=0.74, roughness=0.50),
        "rusted_iron": b.make_mat("rusted_iron", (0.28, 0.16, 0.11, 1.0), metallic=0.60, roughness=0.68),
        "enamel_olive": b.make_mat("enamel_olive", (0.18, 0.27, 0.21, 1.0), metallic=0.18, roughness=0.52),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.76, 0.50, 0.06, 1.0), metallic=0.10, roughness=0.46),
        "alarm_red": b.make_mat("alarm_red", (0.64, 0.11, 0.09, 1.0), metallic=0.14, roughness=0.42),
        "boom_white": b.make_mat("boom_white", (0.80, 0.77, 0.70, 1.0), metallic=0.08, roughness=0.44),
        "snow_cap": b.make_mat("snow_cap", (0.78, 0.84, 0.90, 1.0), metallic=0.0, roughness=0.82),
        "icicle_ice": b.make_mat("icicle_ice", (0.74, 0.86, 0.95, 0.72), metallic=0.05, roughness=0.12, alpha=0.72),
        "bakelite": b.make_mat("bakelite", (0.09, 0.09, 0.10, 1.0), metallic=0.10, roughness=0.34),
        "brass": b.make_mat("brass", (0.68, 0.54, 0.24, 1.0), metallic=0.86, roughness=0.32),
        "wood_desk": b.make_mat("wood_desk", (0.34, 0.22, 0.14, 1.0), metallic=0.02, roughness=0.62),
        "plaque_pad": b.make_mat("plaque_pad", (0.09, 0.11, 0.10, 1.0), metallic=0.25, roughness=0.62),
        "glass_window": b.make_mat("glass_window", (0.52, 0.64, 0.70, 0.24), metallic=0.08, roughness=0.10, alpha=0.24),
        "lamp_lens": b.make_mat(
            "lamp_lens", (1.0, 0.82, 0.52, 1.0), metallic=0.02, roughness=0.14,
            emission=(1.0, 0.72, 0.34, 1.0), emission_strength=3.0
        ),
        "beacon_red": b.make_mat(
            "beacon_red", (0.95, 0.16, 0.12, 1.0), metallic=0.05, roughness=0.22,
            emission=(1.0, 0.16, 0.12, 1.0), emission_strength=3.4
        ),
    }


def _link_bm(b: CADBuilder, name: str, bm: bmesh.types.BMesh, mat, bevel_width: float = 0.0) -> bpy.types.Object:
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.parent = b.root
    return b.finalize_obj(obj, mat, bevel_width=bevel_width, segments=2)


def add_organic_snow_drift(
    b: CADBuilder,
    name: str,
    center_g: tuple,
    size_g: tuple,
    mat,
    nx: int = 10,
    nz: int = 8,
    seed: float = 1.0,
    slope_x: float = 0.0,
    slope_z: float = 0.0,
) -> bpy.types.Object:
    """Create a smooth organic snow pillow drift with soft dome taper and natural wind ripples."""
    cx, cy, cz = center_g
    sx, sy, sz = size_g
    bm = bmesh.new()
    top_grid = []
    bot_grid = []
    for ix in range(nx + 1):
        u = float(ix) / float(nx)
        lx = (u - 0.5) * sx
        ux = 1.0 - (2.0 * u - 1.0) ** 2
        row_t = []
        row_b = []
        for iz in range(nz + 1):
            v = float(iz) / float(nz)
            lz = (v - 0.5) * sz
            vz = 1.0 - (2.0 * v - 1.0) ** 2
            dome = max(0.0, ux * vz) ** 0.65
            ripple = (
                0.14 * math.sin(u * math.tau * 1.5 + seed) * math.cos(v * math.pi + seed * 0.7)
                + 0.08 * math.sin((u + v) * math.tau * 2.2 + seed * 1.9)
            )
            slope_off = lx * slope_x + lz * slope_z
            h = max(0.014, sy * dome * (1.0 + ripple))
            row_t.append(bm.verts.new(g2b(cx + lx, cy + slope_off + h, cz + lz)))
            row_b.append(bm.verts.new(g2b(cx + lx, cy + slope_off - 0.008, cz + lz)))
        top_grid.append(row_t)
        bot_grid.append(row_b)

    for ix in range(nx):
        for iz in range(nz):
            bm.faces.new((top_grid[ix][iz], top_grid[ix + 1][iz], top_grid[ix + 1][iz + 1], top_grid[ix][iz + 1]))
            bm.faces.new((bot_grid[ix][iz], bot_grid[ix][iz + 1], bot_grid[ix + 1][iz + 1], bot_grid[ix + 1][iz]))
    for ix in range(nx):
        bm.faces.new((top_grid[ix][0], top_grid[ix + 1][0], bot_grid[ix + 1][0], bot_grid[ix][0]))
        bm.faces.new((top_grid[ix + 1][nz], top_grid[ix][nz], bot_grid[ix][nz], bot_grid[ix + 1][nz]))
    for iz in range(nz):
        bm.faces.new((top_grid[0][iz + 1], top_grid[0][iz], bot_grid[0][iz], bot_grid[0][iz + 1]))
        bm.faces.new((top_grid[nx][iz], top_grid[nx][iz + 1], bot_grid[nx][iz + 1], bot_grid[nx][iz]))
    return _link_bm(b, name, bm, mat, bevel_width=0.0)


def add_rounded_curb_island(
    b: CADBuilder,
    name: str,
    center_g: tuple,
    length_x: float,
    width_z: float,
    height_y: float,
    mat,
    segs_end: int = 12,
) -> bpy.types.Object:
    """Create a beveled stadium-shaped (rounded ends) concrete safety curb island."""
    cx, cy, cz = center_g
    r = width_z * 0.5
    straight_half = max(0.05, length_x * 0.5 - r)
    pts_2d = []
    # +X semicircle
    for i in range(segs_end + 1):
        ang = -math.pi * 0.5 + math.pi * float(i) / float(segs_end)
        pts_2d.append((straight_half + math.cos(ang) * r, math.sin(ang) * r))
    # -X semicircle
    for i in range(segs_end + 1):
        ang = math.pi * 0.5 + math.pi * float(i) / float(segs_end)
        pts_2d.append((-straight_half + math.cos(ang) * r, math.sin(ang) * r))

    bm = bmesh.new()
    bot_v = [bm.verts.new(g2b(cx + px, cy, cz + pz)) for (px, pz) in pts_2d]
    mid_v = [bm.verts.new(g2b(cx + px, cy + height_y - 0.03, cz + pz)) for (px, pz) in pts_2d]
    top_v = [bm.verts.new(g2b(cx + px * 0.94, cy + height_y, cz + pz * 0.90)) for (px, pz) in pts_2d]
    n = len(pts_2d)
    for i in range(n):
        ni = (i + 1) % n
        bm.faces.new((bot_v[i], bot_v[ni], mid_v[ni], mid_v[i]))
        bm.faces.new((mid_v[i], mid_v[ni], top_v[ni], top_v[i]))
    bm.faces.new(top_v)
    bm.faces.new(list(reversed(bot_v)))
    return _link_bm(b, name, bm, mat, bevel_width=0.0)


def add_faceted_soviet_star(
    b: CADBuilder,
    name: str,
    center_g: tuple,
    outer_r: float,
    inner_r: float,
    half_thick_x: float,
    mat,
) -> bpy.types.Object:
    """Build a crisp faceted 5-pointed 3D Soviet star facing both -X and +X (YZ plane)."""
    cx, cy, cz = center_g
    bm = bmesh.new()
    v_center_pos = bm.verts.new(g2b(cx + half_thick_x * 1.45, cy, cz))
    v_center_neg = bm.verts.new(g2b(cx - half_thick_x * 1.45, cy, cz))
    rim_pos = []
    rim_neg = []
    for i in range(10):
        # Start straight up (+Y) at i=0
        ang = math.pi * 0.5 + math.tau * float(i) / 10.0
        rad = outer_r if (i % 2 == 0) else inner_r
        py = cy + math.sin(ang) * rad
        pz = cz + math.cos(ang) * rad
        rim_pos.append(bm.verts.new(g2b(cx + half_thick_x * 0.45, py, pz)))
        rim_neg.append(bm.verts.new(g2b(cx - half_thick_x * 0.45, py, pz)))
    for i in range(10):
        ni = (i + 1) % 10
        bm.faces.new((v_center_pos, rim_pos[i], rim_pos[ni]))
        bm.faces.new((v_center_neg, rim_neg[ni], rim_neg[i]))
        bm.faces.new((rim_pos[i], rim_neg[i], rim_neg[ni], rim_pos[ni]))
    return _link_bm(b, name, bm, mat, bevel_width=0.0)


def add_icicle_cluster(
    b: CADBuilder,
    prefix: str,
    start_g: tuple,
    end_g: tuple,
    count: int,
    mat,
    seed: float = 0.0,
) -> None:
    """Hang organic varied-length icicles along an eave line."""
    sx, sy, sz = start_g
    ex, ey, ez = end_g
    for i in range(count):
        t = (float(i) + 0.35 + 0.3 * math.sin(i * 2.1 + seed)) / float(count)
        t = max(0.03, min(0.97, t))
        px = sx + (ex - sx) * t
        py = sy + (ey - sy) * t
        pz = sz + (ez - sz) * t
        length = 0.14 + 0.24 * (0.5 + 0.5 * math.sin(i * 3.7 + seed * 1.3))
        rad = 0.011 + 0.008 * (length / 0.38)
        b.add_cone(f"{prefix}_{i}", 0.002, rad, length, g2b(px, py - length * 0.5, pz), mat, verts=7, bevel=0.0)


def add_gooseneck_lamp(
    b: CADBuilder,
    prefix: str,
    wall_x: float,
    y_mount: float,
    z_pos: float,
    out_dir_x: float,
    m: dict,
) -> None:
    """Authentic 1984 Soviet curved gooseneck enamel floodlamp fixture."""
    b.add_cyl(f"{prefix}_Plate", 0.085, 0.035, g2b(wall_x + out_dir_x * 0.015, y_mount, z_pos), m["forged_steel"], rot=rot_g2b(0.0, 0.0, 90.0), verts=14)
    pts = []
    for k in range(9):
        t = float(k) / 8.0
        px = wall_x + out_dir_x * (0.02 + 0.52 * math.sin(t * math.pi * 0.65))
        py = y_mount + 0.24 * math.sin(t * math.pi) - 0.14 * (t * t)
        pts.append(g2b(px, py, z_pos))
    b.add_swept_tube(f"{prefix}_Neck", pts, 0.020, m["forged_steel"], sides=8)
    shade_x = wall_x + out_dir_x * 0.52
    shade_y = y_mount - 0.12
    b.add_cone(f"{prefix}_Shade", 0.24, 0.07, 0.16, g2b(shade_x, shade_y, z_pos), m["enamel_olive"], verts=20, bevel=0.002)
    b.add_cyl(f"{prefix}_Bulb", 0.075, 0.07, g2b(shade_x, shade_y - 0.07, z_pos), m["lamp_lens"], verts=14, bevel=0.0)


# ==============================================================================
# 1. kpp1_gatehouse_shell.glb (Rebuilt Soviet KPP-1 Security Checkpoint)
# ==============================================================================

def build_kpp1_gatehouse_shell(out_path: str) -> None:
    b = CADBuilder("KPP1GatehouseShell")
    m = kpp_mats(b)

    # --- A. Raised North Guardhouse Apron + South Pier Curb + Approach Shlagbaum Island ---
    # Clear vehicle carriageway: Z = -4.25 .. +4.25 (8.50m width!), Y = 0 .. 5.25m (5.25m clearance!)
    b.add_box("NorthBoothFoundation", (7.20, 0.18, 3.20), g2b(0.0, 0.09, -6.65), m["concrete_dark"], bevel=0.015)
    b.add_box("NorthWalkwaySidewalk", (7.40, 0.14, 0.90), g2b(0.0, 0.07, -5.05), m["concrete_dark"], bevel=0.012)
    # East recessed entry steps outside doorway (X=+3.15..+3.95, Z=-7.30..-6.05) — 100% clear of road!
    b.add_box("EastEntryStep1", (0.72, 0.10, 1.36), g2b(3.48, 0.05, -6.68), m["concrete_dark"], bevel=0.008)
    b.add_box("EastEntryStep2", (0.42, 0.16, 1.36), g2b(3.32, 0.08, -6.68), m["concrete_wall"], bevel=0.008)
    b.add_cyl("EastStepRailPost1", 0.022, 0.92, g2b(3.72, 0.50, -6.04), m["forged_steel"], verts=10)
    b.add_cyl("EastStepRailPost2", 0.022, 0.92, g2b(3.22, 0.56, -6.04), m["forged_steel"], verts=10)
    b.add_cyl("EastStepRailTop", 0.022, 0.56, g2b(3.47, 0.96, -6.04), m["forged_steel"], rot=rot_g2b(0.0, 0.0, 96.0), verts=10)

    # South Pier Curb Foundation (Z = +4.45 .. +8.15)
    b.add_box("SouthPierCurb", (6.80, 0.18, 3.70), g2b(0.0, 0.09, 6.30), m["concrete_dark"], bevel=0.015)
    b.add_box("SouthCurbBumperTrim", (6.84, 0.14, 0.12), g2b(0.0, 0.11, 4.46), m["hazard_yellow"], bevel=0.006)

    # West Approach Shlagbaum Safety Island (X = -4.15, Z = -4.62 — 0.95m West of canopy fascia!)
    add_rounded_curb_island(b, "ShlagbaumSafetyIsland", (-4.15, 0.0, -4.62), 3.30, 0.72, 0.18, m["concrete_dark"], segs_end=10)
    # 4 Bolted Yellow-Black Striped Steel Crash Bollards guarding the Shlagbaum Island ends
    for bi, bx in enumerate([-5.42, -5.02, -3.28, -2.88]):
        bz_off = -4.62 + (0.14 if (bi % 2 == 0) else -0.14)
        b.add_cyl(f"BollardFlange_{bi}", 0.12, 0.03, g2b(bx, 0.195, bz_off), m["forged_steel"], verts=14)
        for seg_i in range(4):
            mat_b = m["hazard_yellow"] if (seg_i % 2 == 0) else m["bakelite"]
            b.add_cyl(f"BollardSeg_{bi}_{seg_i}", 0.068, 0.21, g2b(bx, 0.31 + seg_i * 0.21, bz_off), mat_b, verts=16)
        b.add_cone(f"BollardCap_{bi}", 0.070, 0.038, 0.05, g2b(bx, 1.07, bz_off), m["hazard_yellow"], verts=16)

    # South Catch-Fork Post at West Approach line (X = -4.15, Z = +4.55)
    add_rounded_curb_island(b, "CatchPostCurbPad", (-4.15, 0.0, 4.62), 1.40, 0.66, 0.18, m["concrete_dark"], segs_end=8)
    b.add_box("CatchPostBasePlate", (0.38, 0.05, 0.38), g2b(-4.15, 0.205, 4.55), m["forged_steel"], bevel=0.005)
    for si in range(4):
        mat_c = m["alarm_red"] if (si % 2 == 0) else m["boom_white"]
        b.add_cyl(f"CatchPostCol_{si}", 0.068, 0.22, g2b(-4.15, 0.34 + si * 0.22, 4.55), mat_c, verts=16)
    b.add_box("CatchForkCradleBase", (0.24, 0.08, 0.24), g2b(-4.15, 1.12, 4.55), m["forged_steel"], bevel=0.004)
    b.add_box("CatchForkArm_W", (0.05, 0.22, 0.18), g2b(-4.26, 1.24, 4.55), m["alarm_red"], rot=rot_g2b(0.0, 0.0, 14.0), bevel=0.003)
    b.add_box("CatchForkArm_E", (0.05, 0.22, 0.18), g2b(-4.04, 1.24, 4.55), m["alarm_red"], rot=rot_g2b(0.0, 0.0, -14.0), bevel=0.003)

    # --- B. North Operator Guardhouse (Brick Masonry + Angled Bay Window + Concrete Roof) ---
    # Main booth footprint: X = -3.05 .. +3.05, Z = -8.02 .. -5.65, Floor Y=0.18, Roof bottom Y=3.35
    b.add_box("BoothFloorSlab", (6.10, 0.18, 2.38), g2b(0.0, 0.09, -6.84), m["concrete_wall"], bevel=0.01)

    # North back brick wall (solid West/center masonry backing the bulletin board & radio rack + East window!)
    b.add_box("BoothWallN_SolidWest", (4.05, 3.18, 0.32), g2b(-1.02, 1.77, -7.88), m["brick_masonry"], bevel=0.008)
    b.add_box("BoothWallN_EastLower", (2.08, 1.22, 0.32), g2b(2.02, 0.79, -7.88), m["brick_masonry"], bevel=0.008)
    b.add_box("BoothWallN_EastUpper", (2.08, 0.56, 0.32), g2b(2.02, 3.07, -7.88), m["brick_masonry"], bevel=0.008)
    b.add_box("BoothWallN_EastPier", (0.52, 1.44, 0.32), g2b(2.80, 2.10, -7.88), m["brick_masonry"], bevel=0.008)
    b.add_box("BoothGlass_N", (1.56, 1.38, 0.025), g2b(1.76, 2.10, -7.88), m["glass_window"], bevel=0.0)
    b.add_box("BoothMullion_N", (0.07, 1.40, 0.10), g2b(1.76, 2.10, -7.88), m["forged_steel"], bevel=0.003)

    # East brick wall with REAL walkable open doorway (Z = -7.30 .. -6.05, Y = 0.18 .. 2.42)
    b.add_box("BoothWallE_NorthJamb", (0.32, 3.18, 0.72), g2b(2.90, 1.77, -7.66), m["brick_masonry"], bevel=0.008)
    b.add_box("BoothWallE_SouthJamb", (0.32, 3.18, 0.48), g2b(2.90, 1.77, -5.84), m["brick_masonry"], bevel=0.008)
    b.add_box("BoothWallE_Lintel", (0.34, 0.94, 1.32), g2b(2.90, 2.89, -6.68), m["concrete_dark"], bevel=0.008)
    b.add_box("BoothDoorFrameTop", (0.36, 0.08, 1.28), g2b(2.90, 2.40, -6.68), m["forged_steel"], bevel=0.004)
    # Steel security door swung cleanly open against outer East North jamb (zero blocking!)
    b.add_box("BoothOpenDoorLeaf", (0.96, 2.18, 0.06), g2b(3.48, 1.28, -7.42), m["enamel_olive"], rot=rot_g2b(0.0, -18.0, 0.0), bevel=0.004)
    b.add_box("BoothOpenDoorGlass", (0.48, 0.68, 0.07), g2b(3.52, 1.78, -7.40), m["glass_window"], rot=rot_g2b(0.0, -18.0, 0.0), bevel=0.0)

    # South brick wall (East half X = -0.35..+3.05, solid lower brick parapet + observation window)
    b.add_box("BoothWallS_EastLow", (3.40, 1.14, 0.30), g2b(1.35, 0.75, -5.68), m["brick_masonry"], bevel=0.008)
    b.add_box("BoothWallS_EastTop", (3.40, 0.56, 0.30), g2b(1.35, 3.07, -5.68), m["brick_masonry"], bevel=0.008)
    b.add_box("BoothSill_S_East", (3.44, 0.10, 0.38), g2b(1.35, 1.34, -5.66), m["concrete_dark"], bevel=0.006)
    b.add_box("BoothGlass_S_East", (2.82, 1.42, 0.025), g2b(1.22, 2.10, -5.68), m["glass_window"], bevel=0.0)
    b.add_box("BoothMullion_S_East", (0.07, 1.44, 0.10), g2b(1.22, 2.10, -5.68), m["forged_steel"], bevel=0.003)

    # Protruding Canted / Trapezoidal Observation Bay Window on West-South Corner (matching reference!)
    # Lower angled masonry skirt protruding to X=-3.42, Z=-5.22
    b.add_box("BaySkirt_W", (0.30, 1.14, 2.12), g2b(-3.08, 0.75, -6.78), m["brick_masonry"], bevel=0.008)
    b.add_box("BaySkirt_SW_Cant", (2.92, 1.14, 0.30), g2b(-1.66, 0.75, -5.42), m["brick_masonry"], rot=rot_g2b(0.0, -9.0, 0.0), bevel=0.008)
    b.add_box("BaySill_W", (0.38, 0.10, 2.24), g2b(-3.12, 1.34, -6.74), m["concrete_dark"], bevel=0.006)
    b.add_box("BaySill_SW", (3.00, 0.10, 0.38), g2b(-1.66, 1.34, -5.40), m["concrete_dark"], rot=rot_g2b(0.0, -9.0, 0.0), bevel=0.006)
    # Sloped outward-canted steel observation bay mullions & glass panes seated flush from sill (Y=1.35) to roof soffit (Y=3.36)
    for mx, mz, ry, lean_x, lean_z in [
        (-3.20, -7.72, 0.0, 0.0, -7.5),
        (-3.22, -6.58, 0.0, 0.0, -7.5),
        (-3.20, -5.44, -32.0, 5.5, -5.5),
        (-2.12, -5.32, -9.0, 7.5, 0.0),
        (-1.05, -5.49, -9.0, 7.5, 0.0),
        (-0.26, -5.62, 0.0, 6.0, 0.0),
    ]:
        b.add_box(f"BaySlopedPost_{int(abs(mx)*10)}_{int(abs(mz)*10)}", (0.095, 2.04, 0.095), g2b(mx, 2.35, mz), m["forged_steel"], rot=rot_g2b(lean_x, ry, lean_z), bevel=0.004)
    # Horizontal transom rails + glass across the canted bay window (full sill-to-soffit closure, zero gaps!)
    b.add_box("BayGlass_W", (0.025, 2.02, 2.22), g2b(-3.24, 2.35, -6.60), m["glass_window"], rot=rot_g2b(0.0, 0.0, -7.5), bevel=0.0)
    b.add_box("BayTransom_W", (0.075, 0.055, 2.26), g2b(-3.28, 2.62, -6.60), m["forged_steel"], bevel=0.003)
    b.add_box("BayGlass_SW", (2.98, 2.02, 0.025), g2b(-1.72, 2.35, -5.31), m["glass_window"], rot=rot_g2b(7.5, -9.0, 0.0), bevel=0.0)
    b.add_box("BayTransom_SW", (3.02, 0.055, 0.075), g2b(-1.72, 2.62, -5.27), m["forged_steel"], rot=rot_g2b(0.0, -9.0, 0.0), bevel=0.003)

    # Interior corkboard / radio rack mounted flush on solid North brick wall (zero window overlap!)
    b.add_box("InteriorBulletinFrame", (1.52, 0.92, 0.04), g2b(-1.35, 2.04, -7.69), m["forged_steel"], bevel=0.004)
    b.add_box("InteriorBulletinBoard", (1.42, 0.82, 0.045), g2b(-1.35, 2.04, -7.67), m["wood_desk"], bevel=0.003)
    b.add_box("InteriorBulletinPaperA", (0.34, 0.44, 0.012), g2b(-1.68, 2.06, -7.64), m["boom_white"], bevel=0.001)
    b.add_box("InteriorBulletinPaperB", (0.38, 0.30, 0.012), g2b(-1.02, 1.98, -7.64), m["boom_white"], bevel=0.001)
    b.add_box("InteriorRadioRack", (0.68, 1.46, 0.44), g2b(0.55, 0.91, -7.46), m["enamel_olive"], bevel=0.006)
    b.add_box("RadioRackFacePanel", (0.58, 1.24, 0.03), g2b(0.55, 0.94, -7.23), m["forged_steel"], bevel=0.003)
    b.add_box("RadioSpeakerGrille", (0.44, 0.28, 0.02), g2b(0.55, 1.32, -7.21), m["bakelite"], bevel=0.002)
    for rki in range(3):
        b.add_cyl(f"RadioMeterBezel_{rki}", 0.055, 0.025, g2b(0.39 + rki * 0.16, 1.02, -7.21), m["brass"], rot=rot_g2b(90.0, 0.0, 0.0), verts=14)
        b.add_cyl(f"RadioDialKnob_{rki}", 0.024, 0.032, g2b(0.39 + rki * 0.16, 0.80, -7.20), m["bakelite"], rot=rot_g2b(90.0, 0.0, 0.0), verts=12)
    b.add_box("InteriorWallHeater", (0.95, 0.56, 0.14), g2b(1.75, 0.54, -7.62), m["rusted_iron"], bevel=0.004)

    # Thick Overhanging Precast-Concrete Guardhouse Roof Slab + Snow Drift Cap + Corner Rainwater Downspout
    b.add_box("BoothRoofSlab", (7.10, 0.42, 3.20), g2b(-0.15, 3.56, -6.68), m["concrete_wall"], bevel=0.018)
    b.add_box("BoothRoofCopingTrim", (7.22, 0.10, 3.32), g2b(-0.15, 3.79, -6.68), m["forged_steel"], bevel=0.006)
    add_organic_snow_drift(b, "BoothRoofSnowDrift", (-0.15, 3.82, -6.68), (6.90, 0.24, 3.00), m["snow_cap"], nx=10, nz=6, seed=1.4)
    # Exterior vertical galvanized rainwater downspout on NW corner (matching reference!)
    b.add_cyl("BoothDownspoutPipe", 0.055, 3.45, g2b(-3.36, 1.82, -7.75), m["rusted_iron"], verts=14)
    for dy in [0.65, 1.65, 2.65]:
        b.add_torus(f"DownspoutClamp_{int(dy*10)}", 0.068, 0.012, g2b(-3.36, dy, -7.75), m["forged_steel"], major_segs=14, minor_segs=6)
    b.add_box("BoothElectricalBox", (0.20, 0.62, 0.44), g2b(3.16, 1.68, -5.88), m["enamel_olive"], bevel=0.005)
    b.add_cyl("BoothConduitPipe", 0.032, 2.25, g2b(3.16, 2.72, -5.88), m["forged_steel"], verts=10)

    # Twin Precast-Concrete Bridge Columns rising from Booth Roof to Canopy Deck (Y=3.75..5.35)
    for px in [-2.60, 2.60]:
        b.add_box(f"NorthBridgeCol_{int(px*10)}", (0.62, 1.65, 0.68), g2b(px, 4.55, -5.95), m["concrete_dark"], bevel=0.014)
        b.add_box(f"NorthBridgeCap_{int(px*10)}", (0.76, 0.16, 0.82), g2b(px, 5.26, -5.95), m["forged_steel"], bevel=0.006)

    # --- C. Monumental South Concrete Abutment Pier & Caged Steel Turnstile ---
    # Monolithic chamfered concrete pier (X=-2.90..+2.90, Z=+4.95..+8.05, Y=0.18..6.75m)
    # Constructed around a REAL cut-out pedestrian turnstile opening (Z=+5.55..+7.35, Y=0.18..2.65)!
    b.add_box("SouthPierLeg_N", (5.80, 6.58, 0.66), g2b(0.0, 3.47, 5.25), m["concrete_wall"], bevel=0.018)
    b.add_box("SouthPierLeg_S", (5.80, 6.58, 0.72), g2b(0.0, 3.47, 7.69), m["concrete_wall"], bevel=0.018)
    b.add_box("SouthPierUpperMonolith", (5.80, 4.10, 1.84), g2b(0.0, 4.71, 6.45), m["concrete_wall"], bevel=0.018)
    b.add_box("SouthPierCrownCap", (6.04, 0.24, 3.36), g2b(0.0, 6.84, 6.50), m["concrete_dark"], bevel=0.016)
    add_organic_snow_drift(b, "SouthPierSnowCap", (0.0, 6.94, 6.50), (5.75, 0.22, 3.10), m["snow_cap"], nx=8, nz=6, seed=3.1)

    # Architectural vertical form-tie seam ribs & bolted corner armor channels on South Pier
    for sx in [-2.91, 2.91]:
        for sz in [4.95, 8.04]:
            b.add_box(f"PierCornerArmor_{int(sx*10)}_{int(sz*10)}", (0.14, 6.45, 0.14), g2b(sx, 3.45, sz), m["rusted_iron"], bevel=0.004)
        for rz in [5.85, 6.45, 7.05]:
            b.add_box(f"PierFormSeam_{int(sx*10)}_{int(rz*10)}", (0.04, 3.80, 0.04), g2b(sx, 4.78, rz), m["concrete_dark"], bevel=0.002)

    # Flush Perimeter PO-2 Wall Mating Pilasters at North (-8.05) and South (+8.05)
    b.add_box("WallMatePilaster_N", (0.68, 5.55, 0.42), g2b(0.0, 2.78, -8.12), m["concrete_dark"], bevel=0.01)
    b.add_box("WallMatePilaster_S", (0.68, 5.55, 0.42), g2b(0.0, 2.78, 8.12), m["concrete_dark"], bevel=0.01)

    # Sloped Corrugated Metal Rain Hoods + Snow Drift + Icicles over South Turnstile Alcove (West & East!)
    for sx_dir in [-1.0, 1.0]:
        hx = sx_dir * 3.35
        b.add_box(f"TurnstileRainHood_{int(sx_dir)}", (1.08, 0.08, 2.38), g2b(hx, 2.72, 6.45), m["corrugated_steel"], rot=rot_g2b(0.0, 0.0, -sx_dir * 16.0), bevel=0.004)
        for bz in [5.42, 7.48]:
            b.add_box(f"TurnstileHoodBrace_{int(sx_dir)}_{int(bz*10)}", (0.86, 0.07, 0.07), g2b(sx_dir * 3.24, 2.48, bz), m["forged_steel"], rot=rot_g2b(0.0, 0.0, sx_dir * 32.0), bevel=0.002)
        add_organic_snow_drift(b, f"TurnstileHoodSnow_{int(sx_dir)}", (hx, 2.77, 6.45), (0.98, 0.14, 2.26), m["snow_cap"], nx=6, nz=6, seed=5.0 + sx_dir, slope_x=-sx_dir * 0.28)
        add_icicle_cluster(b, f"TurnstileIcicle_{int(sx_dir)}", (sx_dir * 3.84, 2.55, 5.36), (sx_dir * 3.84, 2.55, 7.54), 10, m["icicle_ice"], seed=2.2 + sx_dir)

    # Full-Height Caged Steel Pedestrian Rotor Turnstile inside South Pier Alcove
    b.add_box("TurnstilePortalFrameTop", (5.92, 0.14, 1.88), g2b(0.0, 2.60, 6.45), m["forged_steel"], bevel=0.005)
    b.add_cyl("TurnstileRotorAxle", 0.095, 2.38, g2b(0.0, 1.38, 6.45), m["forged_steel"], verts=16)
    for wing_i in range(3):
        ang = wing_i * math.tau / 3.0 + 0.35
        for bar_i in range(7):
            by = 0.42 + bar_i * 0.28
            bx = math.cos(ang) * 0.42
            bz = 6.45 + math.sin(ang) * 0.42
            b.add_cyl(f"RotorBar_{wing_i}_{bar_i}", 0.018, 0.80, g2b(bx, by, bz), m["forged_steel"], rot=rot_g2b(0.0, math.degrees(-ang), 90.0), verts=8)
    for gi in range(8):
        gz = 5.64 + gi * 0.23
        b.add_cyl(f"TurnstileCageBar_W_{gi}", 0.016, 2.38, g2b(-2.72, 1.38, gz), m["rusted_iron"], verts=8)
        b.add_cyl(f"TurnstileCageBar_E_{gi}", 0.016, 2.38, g2b(2.72, 1.38, gz), m["rusted_iron"], verts=8)

    # Twin Gooseneck Industrial Sodium Lamps high on BOTH West & East faces of South Pier (matching reference!)
    for sx_dir in [-1.0, 1.0]:
        for lz in [5.68, 7.22]:
            add_gooseneck_lamp(b, f"PierLamp_{int(sx_dir)}_{int(lz*10)}", sx_dir * 2.90, 6.08, lz, sx_dir, m)

    # Flush-Mounted Hooded Vertical Soviet 2-Lens Traffic Signal Boxes on South Pier Cheek (West & East!)
    for sx_dir, tag in [(-1.0, "W"), (1.0, "E")]:
        tx = sx_dir * 2.96
        b.add_box(f"TrafficSigBox_{tag}", (0.28, 0.94, 0.42), g2b(tx, 4.18, 5.26), m["bakelite"], bevel=0.008)
        b.add_box(f"TrafficSigBackPlate_{tag}", (0.06, 1.04, 0.50), g2b(sx_dir * 2.89, 4.18, 5.26), m["forged_steel"], bevel=0.004)
        for hy, htag in [(4.52, "Top"), (4.06, "Mid")]:
            b.add_box(f"TrafficSigVisor_{tag}_{htag}", (0.26, 0.045, 0.34), g2b(tx + sx_dir * 0.22, hy, 5.26), m["forged_steel"], rot=rot_g2b(0.0, 0.0, -sx_dir * 12.0), bevel=0.003)

    # --- D. Corrugated-Steel Over-Road Canopy (Clear Height Y=5.25m, Span Z=-8.15..+5.10) ---
    b.add_box("CanopyDeckCore", (6.30, 0.46, 13.30), g2b(0.0, 5.68, -1.52), m["concrete_dark"], bevel=0.018)
    # Deep Ribbed Corrugated-Steel Fascia Skirts on West, East, and North eaves
    b.add_box("CanopyFascia_W", (0.14, 0.72, 13.48), g2b(-3.18, 5.66, -1.52), m["corrugated_steel"], bevel=0.008)
    b.add_box("CanopyFascia_E", (0.14, 0.72, 13.48), g2b(3.18, 5.66, -1.52), m["corrugated_steel"], bevel=0.008)
    b.add_box("CanopyFascia_N", (6.48, 0.72, 0.14), g2b(0.0, 5.66, -8.22), m["corrugated_steel"], bevel=0.008)
    # Raised vertical fascia corrugation ribs along West & East edges (crisp architectural silhouette!)
    for ri in range(22):
        rz = -7.90 + ri * 0.60
        b.add_box(f"FasciaRib_W_{ri}", (0.06, 0.64, 0.08), g2b(-3.26, 5.66, rz), m["forged_steel"], bevel=0.002)
        b.add_box(f"FasciaRib_E_{ri}", (0.06, 0.64, 0.08), g2b(3.26, 5.66, rz), m["forged_steel"], bevel=0.002)
    b.add_box("CanopyCopingCap_W", (0.28, 0.12, 13.56), g2b(-3.18, 6.04, -1.52), m["concrete_wall"], bevel=0.008)
    b.add_box("CanopyCopingCap_E", (0.28, 0.12, 13.56), g2b(3.18, 6.04, -1.52), m["concrete_wall"], bevel=0.008)

    # Organic Canopy Roof Snow Drifts + Eave Icicles
    add_organic_snow_drift(b, "CanopySnowDrift_A", (0.0, 6.02, -4.40), (6.00, 0.24, 5.60), m["snow_cap"], nx=10, nz=8, seed=7.2)
    add_organic_snow_drift(b, "CanopySnowDrift_B", (0.0, 6.02, 1.50), (6.00, 0.22, 5.60), m["snow_cap"], nx=10, nz=8, seed=9.5)
    add_icicle_cluster(b, "CanopyIcicle_W", (-3.26, 5.30, -4.10), (-3.26, 5.30, 4.10), 12, m["icicle_ice"], seed=4.1)
    add_icicle_cluster(b, "CanopyIcicle_E", (3.26, 5.30, -4.10), (3.26, 5.30, 4.10), 12, m["icicle_ice"], seed=6.3)

    # Coffered Underside Steel I-Beam Ribs + 4 Recessed Warm Bulkhead Soffit Lamps (Y=5.26..5.44)
    for iz in range(7):
        rz = -7.20 + iz * 2.00
        b.add_box(f"CanopySoffitRib_{iz}", (6.10, 0.22, 0.18), g2b(0.0, 5.36, rz), m["forged_steel"], bevel=0.006)
    for lx in [-1.55, 1.55]:
        for lz in [-2.10, 2.10]:
            b.add_box(f"SoffitLampBezel_{int(lx*10)}_{int(lz*10)}", (0.58, 0.08, 0.36), g2b(lx, 5.42, lz), m["forged_steel"], bevel=0.004)
            b.add_box(f"SoffitLampDiffuser_{int(lx*10)}_{int(lz*10)}", (0.48, 0.05, 0.26), g2b(lx, 5.38, lz), m["lamp_lens"], bevel=0.002)

    # --- E. Rooftop Weathered-Steel Header Sign Frame ('КПП-1') & 3D Faceted 5-Pointed Soviet Star ---
    # Centered above carriageway (Z = -0.50, Y = 6.06 .. 7.72)
    sign_cz = -0.50
    b.add_box("SignBackPlate_W", (0.14, 1.46, 7.60), g2b(-0.14, 6.96, sign_cz), m["plaque_pad"], bevel=0.008)
    b.add_box("SignBackPlate_E", (0.14, 1.46, 7.60), g2b(0.14, 6.96, sign_cz), m["plaque_pad"], bevel=0.008)
    b.add_box("SignFrameTop", (0.44, 0.14, 7.78), g2b(0.0, 7.72, sign_cz), m["forged_steel"], bevel=0.006)
    b.add_box("SignFrameBot", (0.44, 0.14, 7.78), g2b(0.0, 6.20, sign_cz), m["forged_steel"], bevel=0.006)
    for sz in [-3.82, -1.90, 0.0, 1.90, 3.82]:
        b.add_box(f"SignPost_{int(sz*10)}", (0.16, 1.76, 0.16), g2b(0.0, 6.92, sign_cz + sz), m["forged_steel"], bevel=0.005)
        b.add_box(f"SignBraceW_{int(sz*10)}", (0.85, 0.09, 0.09), g2b(-0.46, 6.52, sign_cz + sz), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 46.0), bevel=0.002)
        b.add_box(f"SignBraceE_{int(sz*10)}", (0.85, 0.09, 0.09), g2b(0.46, 6.52, sign_cz + sz), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, -46.0), bevel=0.002)

    # 3D Faceted 5-Pointed Soviet Cast-Metal Star Crest crowning the Sign (Y = 8.54)
    b.add_box("StarPedestalFoot", (0.28, 0.24, 0.42), g2b(0.0, 7.86, sign_cz), m["forged_steel"], bevel=0.006)
    add_faceted_soviet_star(b, "SovietStarCrest", (0.0, 8.54, sign_cz), outer_r=0.76, inner_r=0.31, half_thick_x=0.14, mat=m["alarm_red"])
    add_faceted_soviet_star(b, "SovietStarCrestTrim", (0.0, 8.54, sign_cz), outer_r=0.42, inner_r=0.17, half_thick_x=0.17, mat=m["brass"])

    b.finalize_and_export(out_path, "KPP1Shell", cube_size=1.0)


# ==============================================================================
# 2. kpp1_boom_pedestal.glb (Electric Shlagbaum Gearbox Pedestal + Snow Cap)
# ==============================================================================

def build_kpp1_boom_pedestal(out_path: str) -> None:
    b = CADBuilder("KPP1BoomPedestal")
    m = kpp_mats(b)

    # Heavy beveled base plinth & bolted anchor flange (local Y=0 sits atop 0.18m safety island)
    b.add_box("PedBasePlate", (0.76, 0.06, 0.68), g2b(0.0, 0.03, 0.0), m["forged_steel"], bevel=0.006)
    for bx in [-0.30, 0.0, 0.30]:
        for bz in [-0.26, 0.26]:
            b.add_hex_bolt(f"PedAnchorBolt_{int(bx*100)}_{int(bz*100)}", 0.026, 0.045, g2b(bx, 0.075, bz), m["rusted_iron"], rot=(0.0, 0.0, 0.0))

    # Heavy cast-iron skirt + olive-enamel main gearbox cabinet + chamfered crown
    b.add_box("PedCastSkirt", (0.62, 0.22, 0.56), g2b(0.0, 0.17, 0.0), m["forged_steel"], bevel=0.010)
    b.add_box("PedCabinetCore", (0.56, 0.94, 0.50), g2b(0.0, 0.74, 0.0), m["enamel_olive"], bevel=0.014)
    b.add_box("PedCrownHood", (0.64, 0.12, 0.58), g2b(0.0, 1.26, 0.0), m["enamel_olive"], bevel=0.010)
    # Sculpted snow cap resting atop pedestal hood (matching reference!)
    add_organic_snow_drift(b, "PedSnowCap", (0.0, 1.31, 0.0), (0.56, 0.09, 0.50), m["snow_cap"], nx=6, nz=6, seed=2.3)

    # Front & Back bolted louvered inspection doors + brass T-handle latches
    for side_z, tag in [(-0.26, "N"), (0.26, "S")]:
        b.add_box(f"AccessDoor_{tag}", (0.42, 0.68, 0.04), g2b(0.0, 0.72, side_z), m["enamel_olive"], bevel=0.005)
        b.add_box(f"DoorLatch_{tag}", (0.055, 0.13, 0.055), g2b(0.15, 0.74, side_z + (0.022 if side_z > 0 else -0.022)), m["brass"], bevel=0.003)
        for li in range(6):
            b.add_box(f"Louver_{tag}_{li}", (0.28, 0.032, 0.048), g2b(0.0, 0.45 + li * 0.072, side_z + (0.014 if side_z > 0 else -0.014)), m["forged_steel"], bevel=0.002)

    # Cast-iron trunnion bearing yoke supporting boom shaft at local Y = 0.97 (world Y = 0.18 + 0.97 = 1.15m!)
    b.add_box("TrunnionHousing", (0.24, 0.24, 0.66), g2b(0.0, 0.97, 0.0), m["rusted_iron"], bevel=0.008)
    b.add_cyl("TrunnionAxle", 0.062, 0.76, g2b(0.0, 0.97, 0.0), m["forged_steel"], rot=rot_g2b(90.0, 0.0, 0.0), verts=24)
    for ay in [-0.32, 0.32]:
        b.add_cyl(f"BearingFlange_{int(ay*100)}", 0.135, 0.055, g2b(0.0, 0.97, ay), m["forged_steel"], rot=rot_g2b(90.0, 0.0, 0.0), verts=20)
        for bi in range(6):
            ang = bi * math.tau / 6.0
            b.add_hex_bolt(f"BearBolt_{int(ay*100)}_{bi}", 0.016, 0.028, g2b(math.cos(ang) * 0.095, 0.97 + math.sin(ang) * 0.095, ay + (0.028 if ay > 0 else -0.028)), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))

    # Top flashing crimson beacon collar + limit switch pod + armored power conduit
    b.add_cyl("TopBeaconBase", 0.095, 0.06, g2b(0.0, 1.38, 0.0), m["forged_steel"], verts=16)
    b.add_torus("TopBeaconCageRing", 0.102, 0.010, g2b(0.0, 1.48, 0.0), m["forged_steel"], major_segs=18, minor_segs=6)
    b.add_box("LimitSwitchPod", (0.14, 0.14, 0.16), g2b(-0.33, 0.97, 0.0), m["alarm_red"], bevel=0.005)
    b.add_cyl("PowerConduit", 0.032, 0.68, g2b(-0.31, 0.44, 0.14), m["rusted_iron"], verts=12)

    # Structural trim rivets & side service studs (>= 85 parts total)
    for ri in range(16):
        b.add_hex_bolt(f"TrimBoltA_{ri}", 0.014, 0.022, g2b(-0.24 + (ri % 4) * 0.16, 0.28 + (ri // 4) * 0.28, -0.265), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
    for ri in range(16):
        b.add_hex_bolt(f"TrimBoltB_{ri}", 0.014, 0.022, g2b(-0.24 + (ri % 4) * 0.16, 0.28 + (ri // 4) * 0.28, 0.265), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
    for ri in range(14):
        b.add_hex_bolt(f"SideStud_{ri}", 0.014, 0.022, g2b(0.285 if ri < 7 else -0.285, 0.34 + (ri % 7) * 0.12, 0.0), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0))

    b.finalize_and_export(out_path, "KPP1Pedestal", cube_size=1.0)


# ==============================================================================
# 3. kpp1_boom_arm.glb (9.15m Striped Soviet Shlagbaum Boom + Counterweight)
# ==============================================================================

def build_kpp1_boom_arm(out_path: str) -> None:
    b = CADBuilder("KPP1BoomArm")
    m = kpp_mats(b)

    # Heavy trunnion hub sleeve & twin bolted clamp cheek plates
    b.add_cyl("HubSleeve", 0.105, 0.44, g2b(0.0, 0.0, 0.0), m["forged_steel"], rot=rot_g2b(90.0, 0.0, 0.0), verts=24)
    for cz in [-0.135, 0.135]:
        b.add_box(f"ClampPlate_{int(cz*100)}", (1.28, 0.22, 0.045), g2b(0.14, 0.0, cz), m["hazard_yellow"], bevel=0.005)
        for bi in range(6):
            b.add_hex_bolt(f"ClampBolt_{int(cz*100)}_{bi}", 0.020, 0.036, g2b(-0.38 + bi * 0.21, 0.0, cz + (0.026 if cz > 0 else -0.026)), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))

    # Compact heavy counterweight tail (-X: -0.92m max radius -> NEVER hits curb or booth at 0..84 deg!)
    b.add_box("CounterweightTail", (0.98, 0.13, 0.15), g2b(-0.48, 0.0, 0.0), m["rusted_iron"], bevel=0.007)
    for wi in range(4):
        wx = -0.58 - wi * 0.105
        b.add_cyl(f"WeightDisc_{wi}", 0.24, 0.088, g2b(wx, 0.0, 0.0), m["rusted_iron"], rot=rot_g2b(0.0, 0.0, 90.0), verts=24)
        b.add_hex_bolt(f"WeightClampNut_{wi}", 0.022, 0.055, g2b(wx, 0.25, 0.0), m["brass"], rot=(0.0, 0.0, 0.0))

    # Tapered 9.15m Red-and-White Striped Steel Barrier Boom (+X, spanning from Z=-4.62 to +4.55!)
    n_segs = 18
    seg_len = 9.05 / float(n_segs)
    for si in range(n_segs):
        sx = 0.18 + (si + 0.5) * seg_len
        taper = 1.0 - (float(si) / float(n_segs)) * 0.34
        mat_seg = m["alarm_red"] if (si % 2 == 0) else m["boom_white"]
        b.add_box(f"BoomSeg_{si}", (seg_len - 0.005, 0.145 * taper, 0.125 * taper), g2b(sx, 0.0, 0.0), mat_seg, bevel=0.004)

    # Overhead king-post mast & twin diagonal tension cables (exact reference silhouette!)
    b.add_cyl("TrussKingPost", 0.032, 0.72, g2b(0.45, 0.38, 0.0), m["forged_steel"], verts=12)
    b.add_swept_tube("TrussCableBack", [g2b(-0.84, 0.08, 0.0), g2b(0.45, 0.72, 0.0)], 0.012, m["forged_steel"], sides=8)
    b.add_swept_tube("TrussCableFwd", [g2b(0.45, 0.72, 0.0), g2b(6.60, 0.08, 0.0)], 0.012, m["forged_steel"], sides=8)

    # Clean hanging articulated reflective aluminum skirt fringe under boom (spanning carriageway)
    b.add_box("SkirtBottomRail", (7.10, 0.032, 0.032), g2b(4.45, -0.56, 0.0), m["alarm_red"], bevel=0.003)
    for fi in range(15):
        fx = 0.96 + fi * 0.49
        b.add_box(f"SkirtStrut_{fi}", (0.028, 0.52, 0.028), g2b(fx, -0.29, 0.0), m["boom_white"], bevel=0.002)
        b.add_hex_bolt(f"SkirtTopPin_{fi}", 0.014, 0.055, g2b(fx, -0.05, 0.0), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
        b.add_hex_bolt(f"SkirtBotPin_{fi}", 0.013, 0.055, g2b(fx, -0.56, 0.0), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))

    # Glowing crimson boom warning lamp pods & rubberized tip bumper
    for lx in [2.35, 4.70, 7.10]:
        b.add_box(f"BoomLampPod_{int(lx*10)}", (0.14, 0.085, 0.15), g2b(lx, 0.115, 0.0), m["bakelite"], bevel=0.004)
        b.add_cyl(f"BoomLampLens_{int(lx*10)}", 0.038, 0.17, g2b(lx, 0.115, 0.0), m["beacon_red"], rot=rot_g2b(90.0, 0.0, 0.0), verts=14)
    b.add_box("BoomTipBumper", (0.14, 0.14, 0.14), g2b(9.26, 0.0, 0.0), m["hazard_yellow"], bevel=0.006)

    b.finalize_and_export(out_path, "KPP1BoomArm", cube_size=1.0)


# ==============================================================================
# 4. kpp1_booth_console.glb (Guardhouse Operator Desk, CRT Hood, Phone & Lamp)
# ==============================================================================

def build_kpp1_booth_console(out_path: str) -> None:
    b = CADBuilder("KPP1BoothConsole")
    m = kpp_mats(b)

    # Heavy olive steel cabinet pedestals & kick plates
    b.add_box("DeskPedestal_L", (0.62, 0.74, 0.66), g2b(-0.62, 0.37, 0.0), m["enamel_olive"], bevel=0.008)
    b.add_box("DeskPedestal_R", (0.62, 0.74, 0.66), g2b(0.62, 0.37, 0.0), m["enamel_olive"], bevel=0.008)
    b.add_box("DeskKickPlate_L", (0.64, 0.08, 0.68), g2b(-0.62, 0.04, 0.0), m["forged_steel"], bevel=0.004)
    b.add_box("DeskKickPlate_R", (0.64, 0.08, 0.68), g2b(0.62, 0.04, 0.0), m["forged_steel"], bevel=0.004)
    b.add_box("DeskBackModesty", (0.72, 0.66, 0.08), g2b(0.0, 0.42, 0.27), m["forged_steel"], bevel=0.004)

    for sx in [-0.62, 0.62]:
        for dy in [0.24, 0.44, 0.62]:
            b.add_box(f"Drawer_{int(sx*10)}_{int(dy*100)}", (0.52, 0.15, 0.04), g2b(sx, dy, -0.34), m["enamel_olive"], bevel=0.004)
            b.add_box(f"DrawerPull_{int(sx*10)}_{int(dy*100)}", (0.14, 0.025, 0.03), g2b(sx, dy, -0.37), m["brass"], bevel=0.002)

    # Worn oak-veneer worktop w/ Bakelite edge lip
    b.add_box("DeskWorktop", (1.96, 0.06, 0.78), g2b(0.0, 0.77, -0.02), m["wood_desk"], bevel=0.008)
    b.add_box("DeskFrontLip", (1.98, 0.068, 0.036), g2b(0.0, 0.77, -0.41), m["bakelite"], bevel=0.004)

    # Hollow CRT Monitor Hood centered at X=-0.42, Y=1.00, Z=0.08 (facing -Z toward operator)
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

    # Boom Control Spaker Lever Quadrant Stand (X=+0.48, Z=-0.04)
    b.add_box("LeverStandBox", (0.30, 0.22, 0.36), g2b(0.48, 0.90, -0.04), m["forged_steel"], bevel=0.008)
    b.add_box("LeverSlotCheek_L", (0.04, 0.08, 0.28), g2b(0.41, 1.04, -0.04), m["hazard_yellow"], bevel=0.003)
    b.add_box("LeverSlotCheek_R", (0.04, 0.08, 0.28), g2b(0.55, 1.04, -0.04), m["hazard_yellow"], bevel=0.003)
    b.add_box("LeverPlaquePad", (0.28, 0.10, 0.04), g2b(0.48, 0.86, -0.23), m["plaque_pad"], bevel=0.002)

    # Bakelite Rotary Field Telephone & Open Logbook Ledger
    b.add_box("PhoneBase", (0.22, 0.11, 0.24), g2b(-0.80, 0.85, -0.16), m["bakelite"], bevel=0.008)
    b.add_cyl("PhoneDial", 0.055, 0.02, g2b(-0.80, 0.90, -0.20), m["brass"], rot=rot_g2b(-28.0, 0.0, 0.0), verts=16)
    b.add_box("PhoneHandsetBar", (0.24, 0.05, 0.05), g2b(-0.80, 0.95, -0.10), m["bakelite"], bevel=0.006)
    b.add_cyl("PhoneEarCup", 0.042, 0.04, g2b(-0.90, 0.93, -0.10), m["bakelite"], verts=14)
    b.add_cyl("PhoneMicCup", 0.042, 0.04, g2b(-0.70, 0.93, -0.10), m["bakelite"], verts=14)
    b.add_box("GuardLogbookCover", (0.34, 0.022, 0.24), g2b(0.05, 0.812, -0.10), m["alarm_red"], rot=rot_g2b(0.0, 8.0, 0.0), bevel=0.003)
    b.add_box("GuardLogbookPages", (0.31, 0.026, 0.21), g2b(0.05, 0.818, -0.10), m["boom_white"], rot=rot_g2b(0.0, 8.0, 0.0), bevel=0.002)

    # Articulated Soviet Banker's Lamp
    b.add_cyl("DeskLampBase", 0.09, 0.04, g2b(0.82, 0.82, 0.20), m["brass"], verts=18)
    b.add_cyl("DeskLampArm1", 0.015, 0.34, g2b(0.82, 0.98, 0.18), m["brass"], rot=rot_g2b(12.0, 0.0, 0.0), verts=10)
    b.add_cyl("DeskLampArm2", 0.014, 0.26, g2b(0.76, 1.18, 0.08), m["brass"], rot=rot_g2b(-32.0, 0.0, 18.0), verts=10)
    b.add_box("DeskLampShade", (0.22, 0.10, 0.14), g2b(0.70, 1.24, -0.02), m["enamel_olive"], rot=rot_g2b(-20.0, 0.0, 12.0), bevel=0.006)
    b.add_cyl("DeskLampBulb", 0.036, 0.05, g2b(0.70, 1.21, -0.02), m["lamp_lens"], verts=12)

    for swi in range(6):
        b.add_box(f"DeskToggleBase_{swi}", (0.045, 0.03, 0.045), g2b(-0.02 + swi * 0.06, 0.815, -0.26), m["bakelite"], bevel=0.002)
        b.add_cyl(f"DeskToggleStem_{swi}", 0.008, 0.035, g2b(-0.02 + swi * 0.06, 0.84, -0.26), m["brass"], rot=rot_g2b(-18.0, 0.0, 0.0), verts=8)
    for vi in range(8):
        b.add_box(f"CabinetVentLouver_{vi}", (0.36, 0.025, 0.04), g2b(0.62, 0.12 + vi * 0.06, 0.33), m["forged_steel"], bevel=0.002)
    for bi in range(28):
        b.add_hex_bolt(f"ConsoleBolt_{bi}", 0.012, 0.02, g2b(-0.91 + (bi % 14) * 0.14, 0.785, -0.36 if bi < 14 else 0.33), m["brass"], rot=(0.0, 0.0, 0.0))

    b.finalize_and_export(out_path, "KPP1Console", cube_size=1.0)


def main() -> None:
    os.makedirs(EXT_DIR, exist_ok=True)
    build_kpp1_gatehouse_shell(os.path.join(EXT_DIR, "kpp1_gatehouse_shell.glb"))
    build_kpp1_boom_pedestal(os.path.join(EXT_DIR, "kpp1_boom_pedestal.glb"))
    build_kpp1_boom_arm(os.path.join(EXT_DIR, "kpp1_boom_arm.glb"))
    build_kpp1_booth_console(os.path.join(EXT_DIR, "kpp1_booth_console.glb"))
    print("[FORGE_KPP1_OK] All 4 rebuilt KPP-1 checkpoint GLBs exported & verified!")


if __name__ == "__main__":
    main()
