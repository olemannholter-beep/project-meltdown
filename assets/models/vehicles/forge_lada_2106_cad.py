"""
Blender 5.3 Hard-Surface CAD Forge: 1984 VAZ-2106 "Zhiguli" Lada Sedan (Remade Sculpted Sheet-Metal).
Generates 6 beveled, WeightedNormal, TriangulateNgons-verified GLBs with smooth double-curved
Soviet sedan sheet-metal, seamless A/B/C pillars, quad chrome headlamp bowls, wrap-around
bumpers, articulated doors/trunk, and slotted silver steel wheels w/ domed chrome hubcaps:
  1. lada_2106_body_shell.glb
  2. lada_2106_door_fl.glb
  3. lada_2106_door_fr.glb
  4. lada_2106_trunk_lid.glb
  5. lada_2106_wheel.glb
  6. lada_2106_steering_wheel.glb

Run:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python assets/models/vehicles/forge_lada_2106_cad.py
"""

import json
import math
import os
import struct
import sys
import bpy
import bmesh
from mathutils import Vector, Euler, Matrix

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
EXT_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, "..", "exterior"))
if EXT_DIR not in sys.path:
    sys.path.insert(0, EXT_DIR)

from forge_exterior_perimeter_cad import CADBuilder, g2b, rot_g2b


# ==============================================================================
# Unified VAZ-2106 Parametric Envelope (Godot coords: X=right, Y=up, Z=back)
# ==============================================================================

def _smoothstep(t: float) -> float:
    t = max(0.0, min(1.0, t))
    return t * t * (3.0 - 2.0 * t)


def _lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def belt_y(gz: float) -> float:
    """Shoulder beltline height along car length (m)."""
    if gz <= -2.04:
        return 0.766
    if gz < -1.212:
        t = _smoothstep((gz + 2.04) / (-1.212 + 2.04))
        return _lerp(0.766, 0.814, t)
    if gz < -0.74:
        t = _smoothstep((gz + 1.212) / (-0.74 + 1.212))
        return _lerp(0.814, 0.842, t)
    if gz <= 1.06:
        return 0.842
    if gz < 2.04:
        t = _smoothstep((gz - 1.06) / (2.04 - 1.06))
        return _lerp(0.842, 0.794, t)
    return 0.794


def plan_taper(gz: float) -> float:
    """Gentle front/rear longitudinal plan-view width taper."""
    if gz < -0.74:
        t = _smoothstep((-0.74 - gz) / (-0.74 + 2.04))
        return _lerp(1.000, 0.954, t)
    if gz > 1.06:
        t = _smoothstep((gz - 1.06) / (2.04 - 1.06))
        return _lerp(1.000, 0.960, t)
    return 1.000


def side_x(ty: float, gz: float) -> float:
    """Outer sheet-metal half-width at normalized side height ty in [0..1] and Z."""
    prof = [
        (0.00, 0.712),  # Lower sill tuck
        (0.14, 0.764),  # Lower flank swell
        (0.38, 0.796),  # Mid belly
        (0.62, 0.808),  # Upper flank
        (0.77, 0.810),  # Crisp VAZ-2106 Zhiguli swage crease
        (0.89, 0.785),  # Upper tumblehome
        (1.00, 0.752),  # Shoulder crease at belt_y
    ]
    ty = max(0.0, min(1.0, ty))
    xb = prof[-1][1]
    for i in range(len(prof) - 1):
        t0, x0 = prof[i]
        t1, x1 = prof[i + 1]
        if ty <= t1:
            u = (ty - t0) / max(t1 - t0, 1e-6)
            xb = _lerp(x0, x1, u)
            break
    return xb * plan_taper(gz)


def roof_half_width(gz: float) -> float:
    """Roof cant-rail half-width with subtle mid-cabin barrel curve."""
    t = 1.0 - min(1.0, abs(gz - 0.22) / 0.72) ** 2
    return _lerp(0.616, 0.628, t)


def roof_edge_y(gz: float) -> float:
    if gz < -0.45:
        return 1.385
    if gz > 0.92:
        return 1.380
    u = (gz + 0.45) / (0.92 + 0.45)
    return _lerp(1.385, 1.380, u) + 0.006 * math.sin(u * math.pi)


def roof_surface(gx: float, gz: float) -> float:
    """Double-curved Lada roof crown."""
    hw = max(0.1, roof_half_width(gz))
    nx = min(1.0, abs(gx) / hw)
    lat_crown = (1.0 - nx * nx) * 0.044
    u = max(0.0, min(1.0, (gz + 0.48) / (0.94 + 0.48)))
    lon_crown = math.sin(u * math.pi) * 0.016
    return roof_edge_y(gz) + lat_crown + lon_crown


def hood_surface(gx: float, gz: float) -> float:
    """Gently crowned VAZ-2106 hood height flush with fender crown."""
    by = belt_y(gz) + 0.012
    hw = 0.665 * plan_taper(gz)
    nx = min(1.0, abs(gx) / max(hw, 0.1))
    arch = (1.0 - nx * nx) * 0.026
    # Iconic subtle flat-topped VAZ-2106 center hood power-flute
    flute_u = max(0.0, min(1.0, (0.24 - abs(gx)) / 0.055))
    flute = _smoothstep(flute_u) * 0.011
    # Soft drop right at leading nose lip
    nose_drop = 0.0
    if gz < -1.90:
        nose_drop = _smoothstep((-1.90 - gz) / 0.12) * 0.024
    return by + arch + flute - nose_drop


def trunk_surface(gx: float, gz: float) -> float:
    """Gently crowned VAZ-2106 trunk deck height flush with rear fender shoulder."""
    by = belt_y(gz) + 0.012
    hw = 0.672 * plan_taper(gz)
    nx = min(1.0, abs(gx) / max(hw, 0.1))
    arch = (1.0 - nx * nx) * 0.020
    rear_drop = 0.0
    if gz > 1.90:
        rear_drop = _smoothstep((gz - 1.90) / 0.12) * 0.014
    return by + arch - rear_drop


# ==============================================================================
# Materials & Geometry Helpers
# ==============================================================================

def lada_mats(b: CADBuilder) -> dict:
    return {
        "lada_paint": b.make_mat("lada_paint", (0.72, 0.61, 0.40, 1.0), metallic=0.08, roughness=0.36),
        "lada_paint_hood": b.make_mat("lada_paint_hood", (0.70, 0.58, 0.38, 1.0), metallic=0.08, roughness=0.38),
        "lada_rust_sill": b.make_mat("lada_rust_sill", (0.32, 0.24, 0.19, 1.0), metallic=0.42, roughness=0.78),
        "lada_underbody": b.make_mat("lada_underbody", (0.11, 0.12, 0.13, 1.0), metallic=0.55, roughness=0.74),
        "lada_chrome": b.make_mat("lada_chrome", (0.78, 0.81, 0.84, 1.0), metallic=0.92, roughness=0.18),
        "lada_wheel_silver": b.make_mat("lada_wheel_silver", (0.62, 0.64, 0.67, 1.0), metallic=0.58, roughness=0.38),
        "lada_grille_matte": b.make_mat("lada_grille_matte", (0.08, 0.09, 0.10, 1.0), metallic=0.08, roughness=0.64),
        "lada_bakelite": b.make_mat("lada_bakelite", (0.08, 0.08, 0.09, 1.0), metallic=0.10, roughness=0.34),
        "lada_walnut": b.make_mat("lada_walnut", (0.28, 0.16, 0.10, 1.0), metallic=0.04, roughness=0.38),
        "lada_vinyl": b.make_mat("lada_vinyl", (0.23, 0.16, 0.13, 1.0), metallic=0.02, roughness=0.74),
        "lada_headliner": b.make_mat("lada_headliner", (0.54, 0.51, 0.45, 1.0), metallic=0.0, roughness=0.88),
        "lada_rubber": b.make_mat("lada_rubber", (0.08, 0.08, 0.09, 1.0), metallic=0.02, roughness=0.86),
        "lada_glass": b.make_mat("lada_glass", (0.68, 0.78, 0.82, 0.14), metallic=0.05, roughness=0.06, alpha=0.14),
        "lada_badge_red": b.make_mat(
            "lada_badge_red", (0.65, 0.09, 0.09, 1.0), metallic=0.18, roughness=0.30,
            emission=(0.35, 0.04, 0.04, 1.0), emission_strength=0.35
        ),
        "lada_amber": b.make_mat("lada_amber", (0.76, 0.44, 0.08, 1.0), metallic=0.12, roughness=0.22),
        "lada_tail_reflector": b.make_mat("lada_tail_reflector", (0.54, 0.07, 0.07, 1.0), metallic=0.15, roughness=0.18),
        "lada_headlight_lens": b.make_mat(
            "lada_headlight_lens", (0.86, 0.85, 0.80, 1.0), metallic=0.10, roughness=0.10,
            emission=(1.0, 0.94, 0.80, 1.0), emission_strength=0.15
        ),
        "lada_taillight_lens": b.make_mat(
            "lada_taillight_lens", (0.55, 0.08, 0.08, 1.0), metallic=0.08, roughness=0.22,
            emission=(1.0, 0.14, 0.10, 1.0), emission_strength=0.20
        ),
        "lada_brakelight_lens": b.make_mat(
            "lada_brakelight_lens", (0.62, 0.09, 0.09, 1.0), metallic=0.08, roughness=0.20,
            emission=(1.0, 0.16, 0.12, 1.0), emission_strength=0.20
        ),
        "lada_reverselight_lens": b.make_mat(
            "lada_reverselight_lens", (0.80, 0.79, 0.76, 1.0), metallic=0.06, roughness=0.18,
            emission=(1.0, 0.92, 0.80, 1.0), emission_strength=0.08
        ),
        "lada_plaque": b.make_mat("lada_plaque", (0.10, 0.11, 0.11, 1.0), metallic=0.30, roughness=0.52),
    }


def _link_bm_obj(b: CADBuilder, name: str, bm: bmesh.types.BMesh, mat, bevel_width: float = 0.0, sharp_deg: float = 42.0):
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

    # Box-projected UVs computed cleanly BEFORE WeightedNormal modifier
    uv_layer = bm.loops.layers.uv.verify()
    for f in bm.faces:
        f.smooth = True
        n = f.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for loop in f.loops:
            co = loop.vert.co
            if ax >= ay and ax >= az:
                loop[uv_layer].uv = (co.y, co.z)
            elif ay >= ax and ay >= az:
                loop[uv_layer].uv = (co.x, co.z)
            else:
                loop[uv_layer].uv = (co.x, co.y)

    if sharp_deg < 179.0:
        thresh = math.radians(sharp_deg)
        for e in bm.edges:
            if len(e.link_faces) == 2:
                ang = e.calc_face_angle(0.0)
                e.smooth = (ang <= thresh)
            else:
                e.smooth = False

    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.parent = b.root
    return b.finalize_obj(obj, mat, bevel_width=bevel_width, segments=2)


def add_solid_loft_sheet(b: CADBuilder, name: str, pts_grid: list, thickness: float, mat, offset_dir_g=(0.0, -1.0, 0.0), sharp_deg: float = 40.0):
    """Build a closed double-curved sheet-metal panel from an M x N grid of Godot points."""
    rows = len(pts_grid)
    cols = len(pts_grid[0])
    bm = bmesh.new()
    top_v = []
    bot_v = []

    off = Vector(g2b(*offset_dir_g)).normalized() * thickness

    for r in range(rows):
        tr = []
        br = []
        for c in range(cols):
            p_b = Vector(g2b(*pts_grid[r][c]))
            # Estimate local normal from neighbors when possible for even shell thickness
            r0, r1 = max(0, r - 1), min(rows - 1, r + 1)
            c0, c1 = max(0, c - 1), min(cols - 1, c + 1)
            du = Vector(g2b(*pts_grid[r1][c])) - Vector(g2b(*pts_grid[r0][c]))
            dv = Vector(g2b(*pts_grid[r][c1])) - Vector(g2b(*pts_grid[r][c0]))
            n_est = du.cross(dv)
            if n_est.length > 1e-6:
                n_est.normalize()
                if n_est.dot(off) < 0.0:
                    n_est = -n_est
                delta = n_est * thickness
            else:
                delta = off
            tr.append(bm.verts.new(p_b))
            br.append(bm.verts.new(p_b + delta))
        top_v.append(tr)
        bot_v.append(br)

    for r in range(rows - 1):
        for c in range(cols - 1):
            bm.faces.new((top_v[r][c], top_v[r + 1][c], top_v[r + 1][c + 1], top_v[r][c + 1]))
            bm.faces.new((bot_v[r][c], bot_v[r][c + 1], bot_v[r + 1][c + 1], bot_v[r + 1][c]))

    # Stitch outer rim closed
    for c in range(cols - 1):
        bm.faces.new((top_v[0][c], top_v[0][c + 1], bot_v[0][c + 1], bot_v[0][c]))
        bm.faces.new((top_v[-1][c + 1], top_v[-1][c], bot_v[-1][c], bot_v[-1][c + 1]))
    for r in range(rows - 1):
        bm.faces.new((top_v[r + 1][0], top_v[r][0], bot_v[r][0], bot_v[r + 1][0]))
        bm.faces.new((top_v[r][-1], top_v[r + 1][-1], bot_v[r + 1][-1], bot_v[r][-1]))

    return _link_bm_obj(b, name, bm, mat, bevel_width=0.0, sharp_deg=sharp_deg)


def add_lofted_prism(b: CADBuilder, name: str, ring_a_g: list, ring_b_g: list, mat, sharp_deg: float = 42.0):
    """Connect two quad/polygon rings cleanly (zero gaps at A/B/C pillars and curved trim)."""
    bm = bmesh.new()
    va = [bm.verts.new(g2b(*p)) for p in ring_a_g]
    vb = [bm.verts.new(g2b(*p)) for p in ring_b_g]
    n = len(va)
    for i in range(n):
        ni = (i + 1) % n
        bm.faces.new((va[i], va[ni], vb[ni], vb[i]))
    bm.faces.new(list(reversed(va)))
    bm.faces.new(vb)
    return _link_bm_obj(b, name, bm, mat, bevel_width=0.0, sharp_deg=sharp_deg)


def add_swept_profile(b: CADBuilder, name: str, rings_g: list, closed_ring: bool, mat, sharp_deg: float = 42.0):
    """Sweep a closed cross-section along multiple path stations in Godot coords."""
    bm = bmesh.new()
    v_rings = [[bm.verts.new(g2b(*p)) for p in ring] for ring in rings_g]
    n_st = len(v_rings)
    n_pt = len(v_rings[0])
    for s in range(n_st - 1):
        for i in range(n_pt):
            ni = (i + 1) % n_pt
            bm.faces.new((v_rings[s][i], v_rings[s][ni], v_rings[s + 1][ni], v_rings[s + 1][i]))
    if closed_ring:
        for i in range(n_pt):
            ni = (i + 1) % n_pt
            bm.faces.new((v_rings[-1][i], v_rings[-1][ni], v_rings[0][ni], v_rings[0][i]))
    else:
        bm.faces.new(list(reversed(v_rings[0])))
        bm.faces.new(v_rings[-1])
    return _link_bm_obj(b, name, bm, mat, bevel_width=0.0, sharp_deg=sharp_deg)


def add_lathe_x(b: CADBuilder, name: str, profile_rx: list, loc_g: tuple, mat, segs: int = 36):
    """Revolve a 2D [(radius, x_off), ...] profile around Godot X at loc_g."""
    bm = bmesh.new()
    n_prof = len(profile_rx)
    rings = []
    for si in range(segs):
        th = math.tau * si / float(segs)
        ct, st = math.cos(th), math.sin(th)
        rings.append([bm.verts.new(g2b(xoff, rad * st, rad * ct)) for (rad, xoff) in profile_rx])
    for si in range(segs):
        ns = (si + 1) % segs
        for pi in range(n_prof):
            npi = (pi + 1) % n_prof
            bm.faces.new((rings[si][pi], rings[ns][pi], rings[ns][npi], rings[si][npi]))
    obj = _link_bm_obj(b, name, bm, mat, bevel_width=0.0, sharp_deg=44.0)
    obj.location = Vector(g2b(*loc_g))
    return obj


def add_lathe_z(b: CADBuilder, name: str, profile_rz: list, loc_g: tuple, mat, segs: int = 24):
    """Revolve a 2D [(radius, z_off), ...] profile around Godot Z at loc_g (for headlamp bowls/lenses)."""
    bm = bmesh.new()
    n_prof = len(profile_rz)
    rings = []
    for si in range(segs):
        th = math.tau * si / float(segs)
        ct, st = math.cos(th), math.sin(th)
        rings.append([bm.verts.new(g2b(rad * ct, rad * st, zoff)) for (rad, zoff) in profile_rz])
    for si in range(segs):
        ns = (si + 1) % segs
        for pi in range(n_prof):
            npi = (pi + 1) % n_prof
            bm.faces.new((rings[si][pi], rings[ns][pi], rings[ns][npi], rings[si][npi]))
    obj = _link_bm_obj(b, name, bm, mat, bevel_width=0.0, sharp_deg=44.0)
    obj.location = Vector(g2b(*loc_g))
    return obj


def add_sculpted_fender_with_arch(
    b: CADBuilder,
    name: str,
    z_start: float,
    z_end: float,
    z_axle: float,
    inner_shoulder_x: float,
    sx: float,
    mat,
    r_arch: float = 0.365,
    y_axle: float = 0.305,
    thick: float = 0.022,
    shutline_zs: tuple = (),
) -> None:
    """
    Build a compound-curved VAZ-2106 fender or rear quarter panel:
    - Exact wheel-arch circular cutout (20 radial slices across the arch span)
    - Smooth barrel side profile w/ horizontal Zhiguli swage crease
    - Rounded upper fender shoulder curving smoothly inward to inner_shoulder_x (flush w/ hood/trunk!)
    """
    z_a0 = z_axle - r_arch
    z_a1 = z_axle + r_arch

    z_list = []
    # Pre-arch stations
    n_pre = 5
    for i in range(n_pre):
        u = float(i) / float(n_pre)
        z_list.append(_lerp(z_start, z_a0, u))
    # Arch stations via cosine angle so bottom lip forms smooth arc
    n_arch = 18
    for i in range(n_arch + 1):
        ang = math.pi * (1.0 - float(i) / float(n_arch))
        z_list.append(z_axle + math.cos(ang) * r_arch)
    # Post-arch stations
    n_post = 5
    for i in range(1, n_post + 1):
        u = float(i) / float(n_post)
        z_list.append(_lerp(z_a1, z_end, u))

    # Optional crisp vertical door shutline grooves in rear quarter panel
    for sz in shutline_zs:
        z_list.extend([sz - 0.005, sz, sz + 0.005])
    z_list = sorted(z_list)
    clean_z = []
    for zv in z_list:
        if not clean_z or abs(zv - clean_z[-1]) > 1e-4:
            clean_z.append(zv)

    # Vertical cross-section stations: 6 lower side barrel + 4 upper shoulder roll-over rings = 10 rows
    n_side = 7
    n_crown = 4
    grid = [[] for _ in range(n_side + n_crown)]

    for gz in clean_z:
        dz = gz - z_axle
        if abs(dz) < r_arch - 1e-4:
            y_bot = max(0.255, y_axle + math.sqrt(max(0.0, r_arch * r_arch - dz * dz)))
        else:
            y_bot = 0.255

        by = belt_y(gz)
        y_top = by
        taper = plan_taper(gz)
        shoulder_in = inner_shoulder_x * taper
        outer_top_x = side_x(1.0, gz)

        # Recessed vertical rear-door shutline indent
        indent = 0.0
        for sz in shutline_zs:
            if abs(gz - sz) < 0.003:
                indent = 0.006

        # Side barrel points (y_bot -> belt_y)
        for si in range(n_side):
            frac = float(si) / float(n_side - 1)
            gy = _lerp(y_bot, y_top, frac)
            ty = (gy - 0.255) / max(by - 0.255, 0.1)
            gx = sx * (side_x(ty, gz) - indent)
            grid[si].append((gx, gy, gz))

        # Rounded top fender crown shoulder curving smoothly from outer_top_x -> shoulder_in
        for ci in range(1, n_crown + 1):
            cf = float(ci) / float(n_crown)
            ang = cf * math.pi * 0.5
            # Smooth quarter-ellipse shoulder roll-in
            gx_abs = _lerp(outer_top_x - indent, shoulder_in, cf ** 0.88)
            gy = by + math.sin(ang) * 0.012
            grid[n_side - 1 + ci].append((sx * gx_abs, gy, gz))

    add_solid_loft_sheet(b, name, grid, thick, mat, offset_dir_g=(-sx * 0.9, -0.45, 0.0), sharp_deg=44.0)


def add_body_wheel_arch_flare(b: CADBuilder, name: str, z_axle: float, sx: float, mat, r_in: float = 0.365, r_out: float = 0.402, y_axle: float = 0.305) -> None:
    """Body-colored stamped sheet-metal wheel-arch eyebrow flare tapering smoothly to the sill."""
    segs = 24
    rings = []
    for i in range(segs + 1):
        ang = math.pi * (1.0 - float(i) / float(segs))
        sa, ca = math.sin(ang), math.cos(ang)
        gz_in = z_axle + ca * r_in
        gy_in = max(0.255, y_axle + sa * r_in)
        gz_out = z_axle + ca * r_out
        gy_out = max(0.255, y_axle + sa * r_out)
        ty_in = (gy_in - 0.255) / max(belt_y(gz_in) - 0.255, 0.1)
        ty_out = (gy_out - 0.255) / max(belt_y(gz_out) - 0.255, 0.1)
        x_base_in = sx * side_x(ty_in, gz_in)
        x_base_out = sx * side_x(ty_out, gz_out)
        # Taper smoothly to flush 2mm at sill endpoints so ends blend cleanly
        flare_w = 0.002 + 0.026 * (sa ** 0.72)
        rings.append([
            (x_base_in - sx * 0.014, gy_in, gz_in),
            (x_base_in + sx * flare_w, gy_in, gz_in),
            (x_base_in + sx * (flare_w * 0.72), (gy_in + gy_out) * 0.5, (gz_in + gz_out) * 0.5),
            (x_base_out - sx * 0.004, gy_out, gz_out),
        ])
    add_swept_profile(b, name, rings, False, mat, sharp_deg=44.0)


def add_wrap_corner_panel(b: CADBuilder, name: str, z_side: float, z_nose: float, sx: float, is_front: bool, mat, thick: float = 0.020) -> None:
    """Smooth 8-step curved corner wrap connecting fender flank to front/rear fascia (no brick corners)."""
    n_arc = 8
    n_y = 6
    grid = [[] for _ in range(n_y)]
    sgn_z = -1.0 if is_front else 1.0
    dz_span = abs(z_nose - z_side)

    for ai in range(n_arc):
        th = (math.pi * 0.5) * float(ai) / float(n_arc - 1)
        gz = z_side + sgn_z * math.sin(th) * dz_span
        for yi in range(n_y):
            frac = float(yi) / float(n_y - 1)
            by = belt_y(gz)
            gy = _lerp(0.32, by, frac)
            ty = (gy - 0.255) / max(by - 0.255, 0.1)
            fx_outer = side_x(ty, gz)
            fx_inner = 0.665 * plan_taper(gz)
            gx = sx * _lerp(fx_outer, fx_inner, 1.0 - math.cos(th))
            grid[yi].append((gx, gy, gz))

    add_solid_loft_sheet(b, name, grid, thick, mat, offset_dir_g=(-sx * 0.6, 0.0, -sgn_z * 0.8), sharp_deg=44.0)


def add_curved_bumper_assembly(b: CADBuilder, prefix: str, z_base: float, is_front: bool, m: dict) -> None:
    """Swept VAZ-2106 wrap-around C-section chrome bumper + molded rubber end-caps + overriders."""
    sgn = -1.0 if is_front else 1.0
    pts_path = []
    # Left wrap -> front/rear face -> right wrap
    for i in range(13):
        u = float(i) / 12.0
        if u < 0.20:
            t = u / 0.20
            ang = t * math.pi * 0.5
            gx = -0.785 + 0.045 * (1.0 - math.cos(ang))
            gz = (z_base - sgn * 0.22) + sgn * math.sin(ang) * 0.22
        elif u > 0.80:
            t = (u - 0.80) / 0.20
            ang = t * math.pi * 0.5
            gx = 0.740 + 0.045 * math.sin(ang)
            gz = z_base + sgn * 0.045 * math.cos(ang) - sgn * 0.22 * math.sin(ang) - sgn * 0.045
        else:
            t = (u - 0.20) / 0.60
            gx = _lerp(-0.740, 0.740, t)
            gz = z_base + sgn * math.sin(t * math.pi) * 0.045
        pts_path.append((gx, 0.390, gz))

    # Build chrome C-channel rings & black rubber strip along path
    chrome_rings = []
    rubber_rings = []
    for idx, (gx, gy, gz) in enumerate(pts_path):
        p_prev = Vector(pts_path[max(0, idx - 1)])
        p_next = Vector(pts_path[min(len(pts_path) - 1, idx + 1)])
        tan = (p_next - p_prev).normalized()
        up = Vector((0.0, 1.0, 0.0))
        out = Vector((0.0, 0.0, sgn))
        # Local outward radial in XZ
        nx = -tan.z * sgn
        nz = tan.x * sgn
        n_vec = Vector((nx, 0.0, nz))
        if n_vec.length > 1e-4:
            n_vec.normalize()
        else:
            n_vec = out
        if n_vec.dot(Vector((gx * 0.35, 0.0, sgn))) < 0.0:
            n_vec = -n_vec

        def pt(r_out: float, dy: float) -> tuple:
            return (gx + n_vec.x * r_out, gy + dy, gz + n_vec.z * r_out)

        chrome_rings.append([
            pt(0.0, 0.048),
            pt(0.042, 0.052),
            pt(0.056, 0.022),
            pt(0.056, -0.022),
            pt(0.042, -0.052),
            pt(0.0, -0.048),
        ])
        rubber_rings.append([
            pt(0.050, 0.014),
            pt(0.066, 0.013),
            pt(0.066, -0.013),
            pt(0.050, -0.014),
        ])

    # Split rubber corner end-caps on outer 2 steps vs chrome core
    add_swept_profile(b, f"{prefix}_ChromeCore", chrome_rings[2:-2], False, m["lada_chrome"], sharp_deg=38.0)
    add_swept_profile(b, f"{prefix}_RubberCapL", chrome_rings[0:3], False, m["lada_rubber"], sharp_deg=38.0)
    add_swept_profile(b, f"{prefix}_RubberCapR", chrome_rings[-3:], False, m["lada_rubber"], sharp_deg=38.0)
    add_swept_profile(b, f"{prefix}_RubberInsert", rubber_rings[2:-2], False, m["lada_rubber"], sharp_deg=38.0)

    # Twin chrome/rubber overriders & mounting brackets
    for sx in [-1.0, 1.0]:
        sn = "L" if sx < 0.0 else "R"
        ox = sx * 0.44
        oz = z_base + sgn * 0.068
        b.add_box(f"{prefix}_OverriderBase_{sn}", (0.048, 0.140, 0.045), g2b(ox, 0.405, oz), m["lada_chrome"], bevel=0.004)
        b.add_box(f"{prefix}_OverriderPad_{sn}", (0.042, 0.132, 0.032), g2b(ox, 0.405, oz + sgn * 0.026), m["lada_rubber"], bevel=0.004)
        b.add_box(f"{prefix}_Bracket_{sn}", (0.044, 0.036, 0.14), g2b(ox, 0.370, z_base - sgn * 0.05), m["lada_underbody"], bevel=0.003)


def export_lada_glb(b: CADBuilder, out_path: str, prefix: str, min_parts: int = 10) -> dict:
    """Clean TriangulateNgons + WeightedNormal GLB export preserving sculpted custom normals."""
    bpy.context.view_layer.update()
    for obj in list(bpy.data.objects):
        if obj.type != "MESH" or not obj.data.polygons:
            continue
        tri = obj.modifiers.new(name="TriangulateNgons", type="TRIANGULATE")
        tri.min_vertices = 5
        tri.keep_custom_normals = True

        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        for mod in list(obj.modifiers):
            bpy.ops.object.modifier_apply(modifier=mod.name)

        # Ensure UV layer exists if object came from add_box/add_cyl rather than _link_bm_obj
        if not obj.data.uv_layers:
            bm = bmesh.new()
            bm.from_mesh(obj.data)
            uv_layer = bm.loops.layers.uv.verify()
            for face in bm.faces:
                n = face.normal
                ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
                for loop in face.loops:
                    co = loop.vert.co
                    if ax >= ay and ax >= az:
                        loop[uv_layer].uv = (co.y, co.z)
                    elif ay >= ax and ay >= az:
                        loop[uv_layer].uv = (co.x, co.z)
                    else:
                        loop[uv_layer].uv = (co.x, co.y)
            bm.to_mesh(obj.data)
            bm.free()
            obj.data.update()

    bpy.context.view_layer.update()
    by_mat = {}
    for obj in b._collect_all_meshes(b.root):
        mname = obj.data.materials[0].name if len(obj.data.materials) > 0 and obj.data.materials[0] else "default"
        by_mat.setdefault(mname, []).append(obj)
    for mname, mobjs in by_mat.items():
        b._join_objects(mobjs, f"{prefix}_{mname}", b.root)

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=out_path,
        export_format="GLB",
        export_yup=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_tangents=True,
        export_materials="EXPORT",
    )
    with open(out_path, "rb") as f:
        magic, _ver, _length = struct.unpack("<III", f.read(12))
        assert magic == 0x46546C67, f"Invalid glTF magic in {out_path}"
        clen, _ctype = struct.unpack("<II", f.read(8))
        g = json.loads(f.read(clen))
    meshes = g.get("meshes", [])
    mats = g.get("materials", [])
    missing_uv = sum(1 for mm in meshes for pr in mm.get("primitives", []) if "TEXCOORD_0" not in pr.get("attributes", {}))
    missing_tan = sum(1 for mm in meshes for pr in mm.get("primitives", []) if "TANGENT" not in pr.get("attributes", {}))
    ds_count = sum(1 for mm in mats if mm.get("doubleSided", False))
    assert missing_uv == 0, f"missing_uv={missing_uv} in {out_path}"
    assert missing_tan == 0, f"missing_tan={missing_tan} in {out_path}"
    assert ds_count == 0, f"doubleSided={ds_count} in {out_path}"
    assert b.part_count >= min_parts, f"part_count={b.part_count} < {min_parts} in {out_path}"
    print(f"[VERIFY-LADA-GLB] {os.path.basename(out_path)}: parts={b.part_count} meshes={len(meshes)} missing_uv=0 missing_tan=0 doubleSided=0")
    return {"file": os.path.basename(out_path), "parts": b.part_count, "meshes": len(meshes)}


# ==============================================================================
# 1. Body Shell GLB
# ==============================================================================

def build_lada_body_shell(out_path: str) -> int:
    b = CADBuilder("Lada2106BodyShell")
    m = lada_mats(b)

    # 1. Chassis Floor Pan, Frame Rails & Rocker Sills (kept strictly between wheel arches Z=-0.83..+0.83)
    b.add_box("UnderbodyFloorMain", (1.34, 0.06, 1.64), g2b(0.0, 0.285, 0.0), m["lada_underbody"], bevel=0.004)
    b.add_box("FrontSubframePan", (0.94, 0.06, 1.02), g2b(0.0, 0.295, -1.48), m["lada_underbody"], bevel=0.004)
    for sx in [-1.0, 1.0]:
        sn = "L" if sx < 0.0 else "R"
        b.add_box(f"FrameRail_{sn}", (0.08, 0.08, 3.84), g2b(sx * 0.44, 0.275, 0.0), m["lada_underbody"], bevel=0.004)
        b.add_box(f"RockerSill_{sn}", (0.08, 0.085, 1.64), g2b(sx * 0.720, 0.295, 0.0), m["lada_rust_sill"], bevel=0.012)
        b.add_box(f"DoorSillStepPlate_{sn}", (0.07, 0.025, 0.96), g2b(sx * 0.72, 0.34, -0.06), m["lada_chrome"], bevel=0.002)
        b.add_box(f"JackPointFront_{sn}", (0.06, 0.06, 0.11), g2b(sx * 0.68, 0.24, -0.78), m["lada_underbody"], bevel=0.003)
        b.add_box(f"JackPointRear_{sn}", (0.06, 0.06, 0.11), g2b(sx * 0.68, 0.24, 0.80), m["lada_underbody"], bevel=0.003)

    # 2. Compound-Curved Front Fenders, Corner Wraps & Body-Colored Wheel-Arch Flares
    for sx in [-1.0, 1.0]:
        sn = "L" if sx < 0.0 else "R"
        # Front fender runs Z=-1.96..-0.565, shoulder tucked cleanly to |x|=0.665 (flush w/ hood!)
        add_sculpted_fender_with_arch(
            b, f"FrontFender_{sn}",
            z_start=-1.96, z_end=-0.565, z_axle=-1.212,
            inner_shoulder_x=0.665, sx=sx, mat=m["lada_paint"],
            r_arch=0.365, y_axle=0.305, thick=0.022,
        )
        add_wrap_corner_panel(b, f"FrontCornerWrap_{sn}", -1.96, -2.035, sx, True, m["lada_paint"], thick=0.020)
        add_body_wheel_arch_flare(b, f"FrontArchFlare_{sn}", -1.212, sx, m["lada_paint"])

        # Rear door skin + rear quarter panel lofted seamlessly Z=+0.435..+1.96 w/ recessed 4-door shutlines
        add_sculpted_fender_with_arch(
            b, f"RearQuarter_{sn}",
            z_start=0.435, z_end=1.96, z_axle=1.212,
            inner_shoulder_x=0.672, sx=sx, mat=m["lada_paint"],
            r_arch=0.365, y_axle=0.305, thick=0.022,
            shutline_zs=(0.445, 1.035),
        )
        add_wrap_corner_panel(b, f"RearCornerWrap_{sn}", 1.96, 2.035, sx, False, m["lada_paint"], thick=0.020)
        add_body_wheel_arch_flare(b, f"RearArchFlare_{sn}", 1.212, sx, m["lada_paint"])

        # Inner wheel-well tubs recessed well clear of steered tires & suspension travel (outer face |x|=0.56)
        b.add_box(f"FrontWellInner_{sn}", (0.20, 0.28, 0.62), g2b(sx * 0.46, 0.54, -1.212), m["lada_underbody"], bevel=0.015)
        b.add_box(f"RearWellInner_{sn}", (0.20, 0.28, 0.62), g2b(sx * 0.46, 0.54, 1.212), m["lada_underbody"], bevel=0.015)

        # Continuous chrome + rubber rub-strip molding along exact Zhiguli swage crease (side_x at ty~0.76)
        for tag, z0, z1 in [("Fwd", -1.94, -0.58), ("RearDoor", 0.45, 1.02), ("RearQtr", 1.05, 1.94)]:
            n_seg = 6
            ch_rings = []
            rb_rings = []
            for si in range(n_seg):
                gz = _lerp(z0, z1, float(si) / float(n_seg - 1))
                by = belt_y(gz)
                gy = _lerp(0.255, by, 0.76)
                gx = sx * (side_x(0.76, gz) + 0.004)
                ch_rings.append([(gx, gy + 0.013, gz), (gx + sx * 0.012, gy + 0.010, gz), (gx + sx * 0.012, gy - 0.010, gz), (gx, gy - 0.013, gz)])
                rb_rings.append([(gx + sx * 0.008, gy + 0.005, gz), (gx + sx * 0.016, gy + 0.004, gz), (gx + sx * 0.016, gy - 0.004, gz), (gx + sx * 0.008, gy - 0.005, gz)])
            add_swept_profile(b, f"SideChromeTrim_{tag}_{sn}", ch_rings, False, m["lada_chrome"], sharp_deg=35.0)
            add_swept_profile(b, f"SideRubberInsert_{tag}_{sn}", rb_rings, False, m["lada_rubber"], sharp_deg=35.0)

        # Rear door push-button handle, amber front repeater & rear mudflap
        hx_rear = sx * (side_x(0.84, 0.80) + 0.008)
        b.add_box(f"RearDoorHandleBase_{sn}", (0.024, 0.028, 0.145), g2b(hx_rear, 0.750, 0.82), m["lada_chrome"], bevel=0.004)
        b.add_box(f"RearDoorHandlePull_{sn}", (0.020, 0.018, 0.095), g2b(hx_rear + sx * 0.012, 0.750, 0.80), m["lada_chrome"], bevel=0.003)
        mx_side = sx * (side_x(0.62, -0.78) + 0.006)
        b.add_box(f"SideMarkerLamp_{sn}", (0.018, 0.028, 0.064), g2b(mx_side, 0.62, -0.78), m["lada_amber"], bevel=0.003)
        b.add_box(f"RearMudflap_{sn}", (0.21, 0.21, 0.020), g2b(sx * 0.68, 0.21, 1.59), m["lada_rubber"], rot=rot_g2b(-10.0, 0.0, 0.0), bevel=0.003)

    # Flush fuel filler cap on right rear quarter
    fx_cap = side_x(0.70, 1.56) + 0.004
    b.add_box("FuelFillerFlap", (0.018, 0.125, 0.140), g2b(fx_cap, 0.69, 1.56), m["lada_paint"], rot=rot_g2b(0.0, 0.0, 6.0), bevel=0.004)

    # 3. Sculpted Clamshell Hood & Cowl Panel (Flush with Fender Shoulders!)
    b.add_box("EngineBayFloor", (1.14, 0.14, 1.10), g2b(0.0, 0.41, -1.36), m["lada_underbody"], bevel=0.005)
    b.add_box("FirewallBulkhead", (1.38, 0.48, 0.08), g2b(0.0, 0.56, -0.80), m["lada_underbody"], bevel=0.005)

    hood_nx, hood_nz = 13, 11
    hood_grid = []
    for iz in range(hood_nz):
        gz = _lerp(-2.02, -0.86, float(iz) / float(hood_nz - 1))
        hw = 0.660 * plan_taper(gz)
        row = []
        for ix in range(hood_nx):
            gx = _lerp(-hw, hw, float(ix) / float(hood_nx - 1))
            row.append((gx, hood_surface(gx, gz), gz))
        hood_grid.append(row)
    add_solid_loft_sheet(b, "SculptedHoodPanel", hood_grid, 0.022, m["lada_paint_hood"], offset_dir_g=(0.0, -1.0, 0.0), sharp_deg=42.0)

    # Cowl grille panel between hood & windshield base (Z=-0.86..-0.76)
    cowl_grid = []
    for iz in range(4):
        gz = _lerp(-0.86, -0.75, float(iz) / 3.0)
        hw = 0.675 * plan_taper(gz)
        row = []
        for ix in range(11):
            gx = _lerp(-hw, hw, float(ix) / 10.0)
            ny = hood_surface(gx, -0.86) + _lerp(0.0, 0.010, float(iz) / 3.0)
            row.append((gx, ny, gz))
        cowl_grid.append(row)
    add_solid_loft_sheet(b, "SculptedCowlPanel", cowl_grid, 0.020, m["lada_paint"], offset_dir_g=(0.0, -1.0, 0.0), sharp_deg=42.0)
    for vx in [-0.28, -0.14, 0.0, 0.14, 0.28]:
        b.add_box(f"CowlLouver_{int(vx*100)}", (0.095, 0.010, 0.065), g2b(vx, 0.858, -0.81), m["lada_grille_matte"], bevel=0.002)

    # 4. Front Fascia: Lower Valance, Matte Slatted Grille, Chrome Spectacles & Concave Headlamp Bowls
    val_grid = []
    for iy in range(4):
        gy = _lerp(0.32, 0.535, float(iy) / 3.0)
        row = []
        for ix in range(11):
            gx = _lerp(-0.66, 0.66, float(ix) / 10.0)
            nx = abs(gx) / 0.66
            gz = -2.036 + nx * nx * 0.032 + (0.018 if iy == 0 else 0.0)
            row.append((gx, gy, gz))
        val_grid.append(row)
    add_solid_loft_sheet(b, "FrontLowerValance", val_grid, 0.022, m["lada_paint"], offset_dir_g=(0.0, 0.0, 1.0), sharp_deg=42.0)

    # Full-width recessed matte grille cavity (set behind headlamp bowls) + center-section slats + chrome perimeter ring
    b.add_box("GrilleRecessBack", (1.36, 0.215, 0.040), g2b(0.0, 0.645, -1.968), m["lada_grille_matte"], bevel=0.004)
    for gi in range(6):
        b.add_box(f"GrilleCenterSlat_{gi}", (0.50, 0.008, 0.026), g2b(0.0, 0.562 + gi * 0.033, -2.026), m["lada_grille_matte"], bevel=0.001)
    for vi in [-0.22, -0.11, 0.11, 0.22]:
        b.add_box(f"GrilleVerticalVane_{int(vi*100)}", (0.010, 0.195, 0.020), g2b(vi, 0.645, -2.024), m["lada_chrome"], bevel=0.001)
    b.add_box("GrilleChromeTop", (1.36, 0.018, 0.028), g2b(0.0, 0.752, -2.032), m["lada_chrome"], bevel=0.003)
    b.add_box("GrilleChromeBot", (1.36, 0.018, 0.028), g2b(0.0, 0.538, -2.032), m["lada_chrome"], bevel=0.003)
    for sx in [-1.0, 1.0]:
        b.add_box(f"GrilleChromeSide_{int(sx)}", (0.018, 0.228, 0.028), g2b(sx * 0.672, 0.645, -2.025), m["lada_chrome"], bevel=0.003)

    # Center Lada "Ladya" Emblem Plinth
    b.add_box("LadaEmblemFrame", (0.076, 0.102, 0.026), g2b(0.0, 0.645, -2.042), m["lada_chrome"], bevel=0.004)
    b.add_box("LadaEmblemRed", (0.056, 0.080, 0.028), g2b(0.0, 0.645, -2.046), m["lada_badge_red"], bevel=0.002)
    b.add_box("LadaEmblemShip", (0.030, 0.022, 0.010), g2b(0.0, 0.645, -2.058), m["lada_chrome"], bevel=0.001)

    # Twin Chrome Headlamp Spectacle Pods & 4 Concave Parabolic Reflectors + Domed Lenses (zero crossing slats!)
    for sx in [-1.0, 1.0]:
        sn = "L" if sx < 0.0 else "R"
        cx = sx * 0.465
        b.add_box(f"SpectacleBezelTop_{sn}", (0.42, 0.014, 0.026), g2b(cx, 0.735, -2.036), m["lada_chrome"], bevel=0.003)
        b.add_box(f"SpectacleBezelBot_{sn}", (0.42, 0.014, 0.026), g2b(cx, 0.555, -2.036), m["lada_chrome"], bevel=0.003)
        b.add_box(f"SpectacleBezelOuter_{sn}", (0.014, 0.194, 0.026), g2b(cx + sx * 0.205, 0.645, -2.036), m["lada_chrome"], bevel=0.003)
        b.add_box(f"SpectacleBezelInner_{sn}", (0.014, 0.194, 0.026), g2b(cx - sx * 0.205, 0.645, -2.036), m["lada_chrome"], bevel=0.003)

    for hx in [-0.57, -0.36, 0.36, 0.57]:
        # Concave chrome parabolic reflector dish curving back into grille cavity + proud chrome ring
        bowl_prof = [
            (0.086, -0.028),
            (0.086, -0.036),
            (0.075, -0.036),
            (0.072, -0.008),
            (0.044, 0.022),
            (0.001, 0.032),
            (0.001, 0.038),
            (0.048, 0.028),
            (0.078, 0.002),
        ]
        add_lathe_z(b, f"HeadlampBowl_{int(hx*100)}", bowl_prof, (hx, 0.645, -2.012), m["lada_chrome"], segs=28)
        # Central chrome bulb shield
        b.add_cyl(f"HeadlampBulbCap_{int(hx*100)}", 0.018, 0.016, g2b(hx, 0.645, -2.008), m["lada_chrome"], rot=rot_g2b(90.0, 0.0, 0.0), verts=14)
        # Slightly convex glass headlamp lens disk
        lens_prof = [
            (0.074, -0.008),
            (0.046, -0.016),
            (0.001, -0.020),
            (0.001, -0.012),
            (0.046, -0.008),
            (0.074, -0.002),
        ]
        add_lathe_z(b, f"HeadlampLens_{int(hx*100)}", lens_prof, (hx, 0.645, -2.024), m["lada_headlight_lens"], segs=24)

    # Under-grille VAZ-2106 clear/amber turn signal pods
    for sx in [-1.0, 1.0]:
        sn = "L" if sx < 0.0 else "R"
        b.add_box(f"FrontSignalChrome_{sn}", (0.175, 0.044, 0.022), g2b(sx * 0.54, 0.478, -2.036), m["lada_chrome"], bevel=0.003)
        b.add_box(f"FrontSignalAmber_{sn}", (0.105, 0.030, 0.018), g2b(sx * 0.57, 0.478, -2.044), m["lada_amber"], bevel=0.002)
        b.add_box(f"FrontSignalPark_{sn}", (0.055, 0.030, 0.018), g2b(sx * 0.485, 0.478, -2.044), m["lada_reverselight_lens"], bevel=0.002)

    add_curved_bumper_assembly(b, "FrontBumper", -2.115, True, m)
    b.add_box("FrontPlateFrame", (0.46, 0.115, 0.018), g2b(0.0, 0.285, -2.135), m["lada_plaque"], bevel=0.003)

    # 5. Hollow Cargo Trunk Tub & Sculpted Rear Fascia + Multi-Chamber 2106 Taillights
    b.add_box("TrunkFloorMain", (1.24, 0.055, 0.90), g2b(0.0, 0.42, 1.54), m["lada_underbody"], bevel=0.005)
    b.add_box("TrunkSpareWheelHump", (0.56, 0.13, 0.56), g2b(-0.24, 0.48, 1.56), m["lada_rubber"], bevel=0.020)
    b.add_box("TrunkFrontBulkhead", (1.26, 0.42, 0.055), g2b(0.0, 0.62, 1.06), m["lada_underbody"], bevel=0.004)
    for sx in [-1.0, 1.0]:
        sn = "L" if sx < 0.0 else "R"
        b.add_box(f"TrunkInnerWall_{sn}", (0.045, 0.36, 0.90), g2b(sx * 0.58, 0.60, 1.54), m["lada_underbody"], bevel=0.004)
        b.add_box(f"TrunkGutterChannel_{sn}", (0.045, 0.035, 0.90), g2b(sx * 0.655, 0.805, 1.54), m["lada_paint"], bevel=0.003)
    b.add_box("TrunkCargoTieStrapA", (0.40, 0.018, 0.038), g2b(0.26, 0.455, 1.48), m["lada_amber"], bevel=0.002)
    b.add_box("TrunkCargoTieStrapB", (0.40, 0.018, 0.038), g2b(0.26, 0.455, 1.78), m["lada_amber"], bevel=0.002)

    rear_grid = []
    for iy in range(5):
        gy = _lerp(0.32, 0.775, float(iy) / 4.0)
        row = []
        for ix in range(11):
            gx = _lerp(-0.665, 0.665, float(ix) / 10.0)
            nx = abs(gx) / 0.665
            gz = 2.035 - nx * nx * 0.028 - (0.015 if iy == 0 else 0.0)
            row.append((gx, gy, gz))
        rear_grid.append(row)
    add_solid_loft_sheet(b, "RearFasciaApron", rear_grid, 0.022, m["lada_paint"], offset_dir_g=(0.0, 0.0, -1.0), sharp_deg=42.0)

    # Wide multi-chamber VAZ-2106 rear light clusters w/ chrome bezels & mullions
    for sx in [-1.0, 1.0]:
        sn = "L" if sx < 0.0 else "R"
        tx = sx * 0.505
        b.add_box(f"TailHousingBezel_{sn}", (0.35, 0.132, 0.038), g2b(tx, 0.640, 2.028), m["lada_chrome"], bevel=0.005)
        b.add_box(f"TailAmberTurn_{sn}", (0.095, 0.096, 0.026), g2b(tx + sx * 0.112, 0.640, 2.042), m["lada_amber"], bevel=0.003)
        b.add_box(f"TailRubyBrake_{sn}", (0.115, 0.056, 0.026), g2b(tx, 0.660, 2.042), m["lada_brakelight_lens"], bevel=0.002)
        b.add_box(f"TailRubyLower_{sn}", (0.115, 0.036, 0.026), g2b(tx, 0.610, 2.042), m["lada_taillight_lens"], bevel=0.002)
        b.add_box(f"TailReverseWhite_{sn}", (0.088, 0.056, 0.026), g2b(tx - sx * 0.112, 0.660, 2.042), m["lada_reverselight_lens"], bevel=0.002)
        b.add_box(f"TailLowerReflector_{sn}", (0.088, 0.036, 0.026), g2b(tx - sx * 0.112, 0.610, 2.042), m["lada_tail_reflector"], bevel=0.002)
        b.add_box(f"TailChromeMullion_{sn}", (0.010, 0.110, 0.028), g2b(tx + sx * 0.058, 0.640, 2.046), m["lada_chrome"], bevel=0.001)
        b.add_box(f"TailChromeMullionIn_{sn}", (0.010, 0.110, 0.028), g2b(tx - sx * 0.062, 0.640, 2.046), m["lada_chrome"], bevel=0.001)

    add_curved_bumper_assembly(b, "RearBumper", 2.115, False, m)
    b.add_box("RearPlateFrame", (0.46, 0.115, 0.018), g2b(0.0, 0.59, 2.042), m["lada_plaque"], bevel=0.003)
    b.add_box("RearPlateLampHood", (0.14, 0.024, 0.032), g2b(0.0, 0.668, 2.048), m["lada_chrome"], bevel=0.003)

    b.add_cyl("ExhaustMuffler", 0.080, 0.46, g2b(-0.46, 0.265, 1.56), m["lada_rust_sill"], rot=rot_g2b(90.0, 0.0, 0.0), verts=16)
    b.add_cyl("ExhaustTailpipe", 0.023, 0.54, g2b(-0.48, 0.255, 1.94), m["lada_chrome"], rot=rot_g2b(90.0, 0.0, 0.0), verts=16)

    # 6. Double-Curved Roof, Headliner & Seamless Vertex-Locked A/B/C Pillars (ZERO GAPS!)
    roof_nx, roof_nz = 11, 11
    roof_grid = []
    head_grid = []
    for iz in range(roof_nz):
        u_z = float(iz) / float(roof_nz - 1)
        r_row = []
        h_row = []
        for ix in range(roof_nx):
            vx_n = float(ix) / float(roof_nx - 1) * 2.0 - 1.0  # -1..+1
            bow_z = (1.0 - vx_n * vx_n)
            # Front/rear roof header bows slightly outward in center like real 2106
            gz = _lerp(-0.45 - 0.035 * bow_z, 0.92 + 0.025 * bow_z, u_z)
            hw = roof_half_width(gz)
            gx = vx_n * hw
            gy = roof_surface(gx, gz)
            r_row.append((gx, gy, gz))
            h_row.append((gx * 0.94, gy - 0.030, gz * 0.95))
        roof_grid.append(r_row)
        head_grid.append(h_row)
    add_solid_loft_sheet(b, "SculptedRoofPanel", roof_grid, 0.022, m["lada_paint"], offset_dir_g=(0.0, -1.0, 0.0), sharp_deg=44.0)
    add_solid_loft_sheet(b, "RoofInnerHeadliner", head_grid, 0.012, m["lada_headliner"], offset_dir_g=(0.0, 1.0, 0.0), sharp_deg=44.0)

    for sx in [-1.0, 1.0]:
        sn = "L" if sx < 0.0 else "R"
        # A-pillar directly lofts cowl (Y=0.835, Z=-0.81..-0.74) -> roof front cant corner (Y=1.392, Z=-0.46..-0.39)
        bx_a = sx * side_x(1.0, -0.77)
        rx_a = sx * roof_half_width(-0.45)
        add_lofted_prism(
            b, f"APillar_{sn}",
            [(bx_a, 0.830, -0.79), (bx_a - sx * 0.052, 0.830, -0.79), (bx_a - sx * 0.052, 0.830, -0.72), (bx_a, 0.830, -0.72)],
            [(rx_a, 1.395, -0.45), (rx_a - sx * 0.050, 1.395, -0.45), (rx_a - sx * 0.050, 1.395, -0.38), (rx_a, 1.395, -0.38)],
            m["lada_paint"], sharp_deg=42.0,
        )
        # B-pillar directly lofts beltline (Z=+0.41..+0.47) -> roof cant rail
        bx_b = sx * side_x(1.0, 0.44)
        rx_b = sx * roof_half_width(0.44)
        add_lofted_prism(
            b, f"BPillar_{sn}",
            [(bx_b - sx * 0.006, 0.825, 0.405), (bx_b - sx * 0.056, 0.825, 0.405), (bx_b - sx * 0.056, 0.825, 0.475), (bx_b - sx * 0.006, 0.825, 0.475)],
            [(rx_b, 1.392, 0.405), (rx_b - sx * 0.050, 1.392, 0.405), (rx_b - sx * 0.050, 1.392, 0.475), (rx_b, 1.392, 0.475)],
            m["lada_paint"], sharp_deg=42.0,
        )
        # Wide trapezoidal VAZ-2106 C-pillar bridging rear deck (Z=+1.01..+1.31) -> roof rear corner (Z=+0.74..+0.93)
        bx_c0 = sx * side_x(1.0, 1.02)
        bx_c1 = sx * side_x(1.0, 1.31)
        rx_c = sx * roof_half_width(0.90)
        add_lofted_prism(
            b, f"CPillar_{sn}",
            [(bx_c0, 0.825, 1.01), (bx_c0 - sx * 0.065, 0.825, 1.01), (bx_c1 - sx * 0.065, 0.825, 1.31), (bx_c1, 0.825, 1.31)],
            [(rx_c, 1.390, 0.74), (rx_c - sx * 0.060, 1.390, 0.74), (rx_c - sx * 0.060, 1.390, 0.93), (rx_c, 1.390, 0.93)],
            m["lada_paint"], sharp_deg=42.0,
        )

        # C-pillar chrome air extractor vent housing positioned along C-pillar slant
        cx_mid = _lerp(sx * side_x(1.0, 1.15), rx_c, 0.50)
        b.add_box(f"CPillarVentTrim_{sn}", (0.022, 0.140, 0.088), g2b(cx_mid + sx * 0.006, 1.11, 0.99), m["lada_chrome"], rot=rot_g2b(-29.0, 0.0, sx * 12.0), bevel=0.003)

        # Swept chrome rain drip rail tracing roof side & down A-pillar
        drip_pts = [
            (bx_a + sx * 0.004, 0.86, -0.77),
            (_lerp(bx_a, rx_a, 0.5) + sx * 0.004, 1.13, -0.61),
            (rx_a + sx * 0.005, 1.385, -0.45),
            (sx * (roof_half_width(0.0) + 0.005), 1.390, 0.0),
            (rx_b + sx * 0.005, 1.390, 0.44),
            (rx_c + sx * 0.005, 1.382, 0.92),
        ]
        drip_rings = []
        for px, py, pz in drip_pts:
            drip_rings.append([(px - sx * 0.010, py + 0.009, pz), (px + sx * 0.012, py + 0.007, pz), (px + sx * 0.012, py - 0.007, pz), (px - sx * 0.010, py - 0.009, pz)])
        add_swept_profile(b, f"RoofDripRail_{sn}", drip_rings, False, m["lada_chrome"], sharp_deg=35.0)

        # Rear door window frame (Z = +0.45..+1.02) matching exact tumblehome of B & C pillars!
        rear_sash = []
        for ty_w in [0.0, 1.0]:
            gy_w = _lerp(0.842, 1.365, ty_w)
            gx_b = sx * _lerp(side_x(1.0, 0.45) - 0.018, roof_half_width(0.45) - 0.016, ty_w)
            gx_c = sx * _lerp(side_x(1.0, 1.00) - 0.018, roof_half_width(0.82) - 0.016, ty_w)
            gz_c = _lerp(1.00, 0.80, ty_w)
            rear_sash.append((gx_b, gy_w, 0.45, gx_c, gz_c))
        # Top & rear chrome bars for rear door glass
        gx_b0, gy_0, gz_b0, gx_c0, gz_c0 = rear_sash[0]
        gx_b1, gy_1, gz_b1, gx_c1, gz_c1 = rear_sash[1]
        add_lofted_prism(
            b, f"RearDoorSashTop_{sn}",
            [(gx_b1, gy_1, gz_b1), (gx_b1 - sx * 0.022, gy_1, gz_b1), (gx_b1 - sx * 0.022, gy_1 - 0.026, gz_b1), (gx_b1, gy_1 - 0.026, gz_b1)],
            [(gx_c1, gy_1, gz_c1), (gx_c1 - sx * 0.022, gy_1, gz_c1), (gx_c1 - sx * 0.022, gy_1 - 0.026, gz_c1), (gx_c1, gy_1 - 0.026, gz_c1)],
            m["lada_chrome"], sharp_deg=40.0,
        )
        add_lofted_prism(
            b, f"RearDoorSashDiv_{sn}",
            [(gx_c0 - sx * 0.010, gy_0, 0.85), (gx_c0 - sx * 0.028, gy_0, 0.85), (gx_c0 - sx * 0.028, gy_0, 0.87), (gx_c0 - sx * 0.010, gy_0, 0.87)],
            [(gx_c1 - sx * 0.010, gy_1, 0.78), (gx_c1 - sx * 0.028, gy_1, 0.78), (gx_c1 - sx * 0.028, gy_1, 0.80), (gx_c1 - sx * 0.010, gy_1, 0.80)],
            m["lada_chrome"], sharp_deg=40.0,
        )
        # Rear door curved glass
        rglass_grid = []
        for ty_w in [0.0, 0.5, 1.0]:
            gy_w = _lerp(0.84, 1.355, ty_w)
            gx_fwd = sx * _lerp(side_x(1.0, 0.46) - 0.020, roof_half_width(0.46) - 0.018, ty_w)
            gz_aft = _lerp(1.01, 0.79, ty_w)
            gx_aft = sx * _lerp(side_x(1.0, gz_aft) - 0.020, roof_half_width(gz_aft) - 0.018, ty_w)
            rglass_grid.append([(gx_fwd, gy_w, 0.46), ((gx_fwd + gx_aft) * 0.5, gy_w, (0.46 + gz_aft) * 0.5), (gx_aft, gy_w, gz_aft)])
        add_solid_loft_sheet(b, f"RearDoorGlass_{sn}", rglass_grid, 0.008, m["lada_glass"], offset_dir_g=(-sx, 0.0, 0.0))

    # 7. Bowed Windshield & Rear Backlite + Continuous Rubber Gaskets
    def add_bowed_window(wname: str, bot_y: float, bot_z_edge: float, bot_z_ctr: float, bot_w: float,
                         top_y: float, top_z_edge: float, top_z_ctr: float, top_w: float, is_front_win: bool) -> None:
        nx, ny = 9, 5
        grid = []
        for iy in range(ny):
            vy = float(iy) / float(ny - 1)
            row = []
            for ix in range(nx):
                vx = float(ix) / float(nx - 1) * 2.0 - 1.0
                bow = 1.0 - vx * vx
                gx = vx * _lerp(bot_w, top_w, vy)
                gy = _lerp(bot_y, top_y + bow * 0.026, vy)
                gz_bot = _lerp(bot_z_edge, bot_z_ctr, bow)
                gz_top = _lerp(top_z_edge, top_z_ctr, bow)
                gz = _lerp(gz_bot, gz_top, vy)
                row.append((gx, gy, gz))
            grid.append(row)
        sgn_z = -1.0 if is_front_win else 1.0
        add_solid_loft_sheet(b, wname, grid, 0.008, m["lada_glass"], offset_dir_g=(0.0, -0.4, -sgn_z * 0.9))

        # Bottom rubber seal lip across full width
        seal_rings = []
        for ix in range(nx):
            vx = float(ix) / float(nx - 1) * 2.0 - 1.0
            bow = 1.0 - vx * vx
            gx = vx * (bot_w + 0.015)
            gz = _lerp(bot_z_edge, bot_z_ctr, bow)
            gy = bot_y + 0.008
            seal_rings.append([(gx, gy + 0.015, gz - sgn_z * 0.012), (gx, gy + 0.015, gz + sgn_z * 0.016), (gx, gy - 0.014, gz + sgn_z * 0.016), (gx, gy - 0.014, gz - sgn_z * 0.012)])
        add_swept_profile(b, f"{wname}_BotSeal", seal_rings, False, m["lada_rubber"], sharp_deg=35.0)

    add_bowed_window("WindshieldGlass", 0.848, -0.755, -0.790, 0.675, 1.385, -0.435, -0.470, 0.585, True)
    add_bowed_window("RearWindowGlass", 0.842, 1.250, 1.280, 0.665, 1.380, 0.895, 0.925, 0.580, False)

    # 8. Full 2106 Cabin Interior (Preserved Ergonomics for Driver Cockpit FOV)
    for sx in [-0.35, 0.35]:
        sn = "Driver" if sx < 0.0 else "Pass"
        b.add_box(f"SeatBase_{sn}", (0.46, 0.11, 0.48), g2b(sx, 0.42, 0.06), m["lada_vinyl"], rot=rot_g2b(4.0, 0.0, 0.0), bevel=0.014)
        b.add_box(f"SeatBack_{sn}", (0.44, 0.50, 0.11), g2b(sx, 0.69, 0.29), m["lada_vinyl"], rot=rot_g2b(-14.0, 0.0, 0.0), bevel=0.014)
        b.add_box(f"SeatHeadrest_{sn}", (0.22, 0.14, 0.08), g2b(sx, 1.01, 0.35), m["lada_vinyl"], rot=rot_g2b(-10.0, 0.0, 0.0), bevel=0.012)
        b.add_box(f"SunVisor_{sn}", (0.39, 0.020, 0.12), g2b(sx, 1.355, -0.40), m["lada_headliner"], rot=rot_g2b(-12.0, 0.0, 0.0), bevel=0.004)

    b.add_box("RearBenchSeat", (1.24, 0.14, 0.46), g2b(0.0, 0.44, 0.80), m["lada_vinyl"], bevel=0.016)
    b.add_box("RearBenchBack", (1.24, 0.50, 0.12), g2b(0.0, 0.72, 1.00), m["lada_vinyl"], rot=rot_g2b(-16.0, 0.0, 0.0), bevel=0.016)
    b.add_box("TransTunnel", (0.24, 0.16, 1.56), g2b(0.0, 0.39, -0.05), m["lada_bakelite"], bevel=0.012)
    b.add_box("ConsoleGearBezel", (0.19, 0.026, 0.30), g2b(0.0, 0.475, -0.32), m["lada_plaque"], bevel=0.004)

    for px, pn in [(-0.48, "Clutch"), (-0.36, "Brake"), (-0.24, "Gas")]:
        b.add_box(f"PedalArm_{pn}", (0.018, 0.16, 0.018), g2b(px, 0.48, -0.68), m["lada_underbody"], rot=rot_g2b(28.0, 0.0, 0.0), bevel=0.002)
        b.add_box(f"PedalPad_{pn}", (0.055 if pn != "Gas" else 0.042, 0.07 if pn != "Gas" else 0.12, 0.016), g2b(px, 0.41, -0.64), m["lada_rubber"], rot=rot_g2b(28.0, 0.0, 0.0), bevel=0.002)

    b.add_box("DashMainCowl", (1.34, 0.19, 0.30), g2b(0.0, 0.77, -0.66), m["lada_bakelite"], bevel=0.014)
    b.add_box("DashWalnutStrip", (1.26, 0.12, 0.025), g2b(0.0, 0.77, -0.51), m["lada_walnut"], bevel=0.004)
    b.add_box("DashBinnacleHood", (0.64, 0.032, 0.12), g2b(-0.26, 0.888, -0.54), m["lada_bakelite"], bevel=0.008)
    b.add_box("DashBinnacleFace", (0.62, 0.140, 0.024), g2b(-0.26, 0.816, -0.505), m["lada_bakelite"], rot=rot_g2b(-14.0, 0.0, 0.0), bevel=0.004)
    b.add_box("DashGloveboxDoor", (0.42, 0.105, 0.022), g2b(0.35, 0.75, -0.495), m["lada_walnut"], bevel=0.004)
    b.add_box("DashGloveboxLatch", (0.045, 0.018, 0.018), g2b(0.18, 0.77, -0.482), m["lada_chrome"], bevel=0.002)
    b.add_box("CenterRadioBezel", (0.20, 0.08, 0.035), g2b(0.0, 0.66, -0.53), m["lada_bakelite"], bevel=0.004)
    b.add_box("CenterRadioScale", (0.12, 0.028, 0.012), g2b(0.0, 0.67, -0.512), m["lada_chrome"], bevel=0.002)
    for kx in [-0.075, 0.075]:
        b.add_cyl(f"RadioKnob_{int(kx*100)}", 0.012, 0.018, g2b(kx, 0.66, -0.510), m["lada_chrome"], rot=rot_g2b(90.0, 0.0, 0.0), verts=12)

    b.add_box("InteriorMirrorStalk", (0.016, 0.065, 0.020), g2b(0.0, 1.32, -0.50), m["lada_bakelite"], bevel=0.002)
    b.add_box("InteriorMirrorCase", (0.19, 0.062, 0.022), g2b(0.0, 1.275, -0.486), m["lada_bakelite"], bevel=0.004)
    b.add_box("SteeringColShroud", (0.085, 0.085, 0.22), g2b(-0.35, 0.80, -0.44), m["lada_bakelite"], rot=rot_g2b(-24.0, 0.0, 0.0), bevel=0.006)

    res = export_lada_glb(b, out_path, "Lada2106BodyShell", min_parts=90)
    print(f"[FORGE_LADA] body_shell parts={b.part_count} verify={res}")
    return b.part_count


# ==============================================================================
# 2 & 3. Articulated Front Doors (FL / FR) Matching Curved Barrel Cross-Section
# ==============================================================================

def build_lada_door(out_path: str, is_left: bool) -> int:
    side_tag = "FL" if is_left else "FR"
    sx = -1.0 if is_left else 1.0
    b = CADBuilder(f"Lada2106Door_{side_tag}")
    m = lada_mats(b)

    # Door pivot in Godot is (sx * 0.785, 0.58, -0.555)
    piv_x = sx * 0.785
    piv_y = 0.580
    piv_z = -0.555

    # Curved outer door skin spanning Z_world = -0.550 .. +0.428, Y_world = 0.285 .. 0.842
    n_y, n_z = 8, 7
    door_grid = []
    for iy in range(n_y):
        fy = float(iy) / float(n_y - 1)
        gy_w = _lerp(0.285, 0.842, fy)
        ty = (gy_w - 0.255) / (0.842 - 0.255)
        row = []
        for iz in range(n_z):
            gz_w = _lerp(-0.550, 0.428, float(iz) / float(n_z - 1))
            gx_w = sx * side_x(ty, gz_w)
            row.append((gx_w - piv_x, gy_w - piv_y, gz_w - piv_z))
        door_grid.append(row)
    add_solid_loft_sheet(b, "DoorOuterSkin", door_grid, 0.020, m["lada_paint"], offset_dir_g=(-sx, 0.0, 0.0), sharp_deg=44.0)

    # Matching chrome/rubber side molding along swage crease (ty=0.76)
    gx_rub = sx * side_x(0.76, -0.06) - piv_x
    gy_rub = _lerp(0.255, 0.842, 0.76) - piv_y
    b.add_box("DoorChromeBelt", (0.016, 0.024, 0.945), g2b(gx_rub + sx * 0.008, gy_rub, 0.49), m["lada_chrome"], bevel=0.002)
    b.add_box("DoorRubberBelt", (0.012, 0.010, 0.940), g2b(gx_rub + sx * 0.014, gy_rub, 0.49), m["lada_rubber"], bevel=0.001)

    # Flush chrome handle & key cylinder
    gx_h = sx * side_x(0.84, 0.28) - piv_x
    b.add_box("DoorOuterHandleBase", (0.024, 0.028, 0.145), g2b(gx_h + sx * 0.008, 0.170, 0.82), m["lada_chrome"], bevel=0.003)
    b.add_box("DoorOuterHandlePull", (0.020, 0.018, 0.095), g2b(gx_h + sx * 0.020, 0.170, 0.82), m["lada_chrome"], bevel=0.002)
    b.add_cyl("DoorKeyCylinder", 0.010, 0.016, g2b(gx_h + sx * 0.010, 0.170, 0.91), m["lada_chrome"], rot=rot_g2b(0.0, 0.0, 90.0), verts=12)

    # Sleek tapered chrome side mirror mounted near front upper corner of door
    gx_m = sx * side_x(0.95, -0.44) - piv_x
    b.add_box("MirrorStalk", (0.075, 0.020, 0.026), g2b(gx_m + sx * 0.042, 0.275, 0.115), m["lada_chrome"], rot=rot_g2b(0.0, 0.0, sx * 12.0), bevel=0.003)
    b.add_box("MirrorHousing", (0.128, 0.078, 0.032), g2b(gx_m + sx * 0.105, 0.305, 0.115), m["lada_chrome"], rot=rot_g2b(0.0, sx * -12.0, 0.0), bevel=0.008)
    b.add_box("MirrorGlassPad", (0.110, 0.062, 0.008), g2b(gx_m + sx * 0.105, 0.305, 0.132), m["lada_underbody"], rot=rot_g2b(0.0, sx * -12.0, 0.0), bevel=0.001)

    # Tumblehome-matched window sash nesting cleanly into A/B pillars + triangular quarter vent + glass
    def sx_tumble(gy_w: float, gz_w: float) -> float:
        t = (gy_w - 0.842) / (1.375 - 0.842)
        return sx * _lerp(side_x(1.0, gz_w) - 0.012, roof_half_width(gz_w) - 0.012, t) - piv_x

    # Lofted front slant bar, rear vertical bar, top bar & quarter-vent divider
    b_bot_x = sx_tumble(0.842, -0.54)
    b_top_x = sx_tumble(1.368, -0.40)
    r_bot_x = sx_tumble(0.842, 0.41)
    r_top_x = sx_tumble(1.368, 0.41)

    add_lofted_prism(
        b, "DoorFrameFront",
        [(b_bot_x, 0.842 - piv_y, 0.02), (b_bot_x - sx * 0.024, 0.842 - piv_y, 0.02), (b_bot_x - sx * 0.024, 0.842 - piv_y, 0.05), (b_bot_x, 0.842 - piv_y, 0.05)],
        [(b_top_x, 1.368 - piv_y, 0.16), (b_top_x - sx * 0.024, 1.368 - piv_y, 0.16), (b_top_x - sx * 0.024, 1.368 - piv_y, 0.19), (b_top_x, 1.368 - piv_y, 0.19)],
        m["lada_chrome"], sharp_deg=40.0,
    )
    add_lofted_prism(
        b, "DoorFrameRear",
        [(r_bot_x, 0.842 - piv_y, 0.945), (r_bot_x - sx * 0.024, 0.842 - piv_y, 0.945), (r_bot_x - sx * 0.024, 0.842 - piv_y, 0.975), (r_bot_x, 0.842 - piv_y, 0.975)],
        [(r_top_x, 1.368 - piv_y, 0.945), (r_top_x - sx * 0.024, 1.368 - piv_y, 0.945), (r_top_x - sx * 0.024, 1.368 - piv_y, 0.975), (r_top_x, 1.368 - piv_y, 0.975)],
        m["lada_chrome"], sharp_deg=40.0,
    )
    add_lofted_prism(
        b, "DoorFrameTop",
        [(b_top_x, 1.368 - piv_y, 0.16), (b_top_x - sx * 0.024, 1.368 - piv_y, 0.16), (b_top_x - sx * 0.024, 1.344 - piv_y, 0.16), (b_top_x, 1.344 - piv_y, 0.16)],
        [(r_top_x, 1.368 - piv_y, 0.975), (r_top_x - sx * 0.024, 1.368 - piv_y, 0.975), (r_top_x - sx * 0.024, 1.344 - piv_y, 0.975), (r_top_x, 1.344 - piv_y, 0.975)],
        m["lada_chrome"], sharp_deg=40.0,
    )
    d_bot_x = sx_tumble(0.842, -0.30)
    d_top_x = sx_tumble(1.368, -0.30)
    add_lofted_prism(
        b, "DoorVentDivider",
        [(d_bot_x, 0.842 - piv_y, 0.245), (d_bot_x - sx * 0.020, 0.842 - piv_y, 0.245), (d_bot_x - sx * 0.020, 0.842 - piv_y, 0.265), (d_bot_x, 0.842 - piv_y, 0.265)],
        [(d_top_x, 1.368 - piv_y, 0.245), (d_top_x - sx * 0.020, 1.368 - piv_y, 0.245), (d_top_x - sx * 0.020, 1.368 - piv_y, 0.265), (d_top_x, 1.368 - piv_y, 0.265)],
        m["lada_chrome"], sharp_deg=40.0,
    )

    # Tumblehome-curved door glass
    g_grid = []
    for ty_w in [0.0, 0.5, 1.0]:
        gy_w = _lerp(0.845, 1.352, ty_w)
        z_f = _lerp(0.04, 0.18, ty_w)
        x_f = sx_tumble(gy_w, z_f + piv_z) - sx * 0.008
        x_r = sx_tumble(gy_w, 0.95 + piv_z) - sx * 0.008
        g_grid.append([(x_f, gy_w - piv_y, z_f), ((x_f + x_r) * 0.5, gy_w - piv_y, (z_f + 0.95) * 0.5), (x_r, gy_w - piv_y, 0.95)])
    add_solid_loft_sheet(b, "DoorWindowGlass", g_grid, 0.008, m["lada_glass"], offset_dir_g=(-sx, 0.0, 0.0))

    # Inner vinyl door card, padded armrest, window crank & inner latch
    gx_in = sx * side_x(0.55, 0.0) - piv_x - sx * 0.036
    b.add_box("InnerDoorCard", (0.022, 0.43, 0.91), g2b(gx_in, -0.01, 0.49), m["lada_vinyl"], bevel=0.004)
    b.add_box("InnerArmrest", (0.060, 0.042, 0.34), g2b(gx_in - sx * 0.032, -0.02, 0.56), m["lada_bakelite"], bevel=0.006)
    b.add_cyl("WindowCrankBoss", 0.015, 0.022, g2b(gx_in - sx * 0.018, 0.04, 0.36), m["lada_chrome"], rot=rot_g2b(0.0, 0.0, 90.0), verts=12)
    b.add_box("WindowCrankArm", (0.012, 0.020, 0.092), g2b(gx_in - sx * 0.030, 0.01, 0.32), m["lada_chrome"], rot=rot_g2b(35.0, 0.0, 0.0), bevel=0.002)
    b.add_cyl("WindowCrankKnob", 0.011, 0.024, g2b(gx_in - sx * 0.044, -0.02, 0.28), m["lada_bakelite"], rot=rot_g2b(0.0, 0.0, 90.0), verts=10)
    b.add_box("InnerPullLatch", (0.018, 0.024, 0.11), g2b(gx_in - sx * 0.016, 0.12, 0.78), m["lada_chrome"], bevel=0.002)
    b.add_box("InnerLockPin", (0.010, 0.034, 0.010), g2b(gx_in + sx * 0.004, 0.24, 0.90), m["lada_bakelite"], bevel=0.001)
    for hi in [-0.14, 0.12]:
        b.add_box(f"DoorHinge_{int(hi*100)}", (0.032, 0.040, 0.044), g2b(-sx * 0.015, hi, 0.02), m["lada_underbody"], bevel=0.002)

    res = export_lada_glb(b, out_path, f"Lada2106Door_{side_tag}", min_parts=14)
    print(f"[FORGE_LADA] door_{side_tag} parts={b.part_count} verify={res}")
    return b.part_count


# ==============================================================================
# 4. Sculpted Rear Trunk Lid (Flush Crowned Deck + Body-Colored Inner Frame)
# ==============================================================================

def build_lada_trunk_lid(out_path: str) -> int:
    b = CADBuilder("Lada2106TrunkLid")
    m = lada_mats(b)

    # TrunkLidPivot in Godot is (0, 0.840, 1.07)
    piv_y = 0.840
    piv_z = 1.070

    nx, nz = 11, 9
    deck_grid = []
    for iz in range(nz):
        gz_w = _lerp(1.075, 2.015, float(iz) / float(nz - 1))
        hw = 0.665 * plan_taper(gz_w)
        row = []
        for ix in range(nx):
            gx = _lerp(-hw, hw, float(ix) / float(nx - 1))
            gy_w = trunk_surface(gx, gz_w)
            row.append((gx, gy_w - piv_y, gz_w - piv_z))
        deck_grid.append(row)
    add_solid_loft_sheet(b, "TrunkOuterDeck", deck_grid, 0.020, m["lada_paint"], offset_dir_g=(0.0, -1.0, 0.0), sharp_deg=42.0)

    # Gently curved vertical rear trunk lip (gz_w=2.015, curving down to belt_y - 0.10)
    lip_grid = []
    for iy in range(4):
        fy = float(iy) / 3.0
        row = []
        for ix in range(nx):
            hw = 0.662 * plan_taper(2.015)
            gx = _lerp(-hw, hw, float(ix) / float(nx - 1))
            y_top = trunk_surface(gx, 2.015) - piv_y
            y_bot = y_top - 0.095
            gy = _lerp(y_top, y_bot, fy)
            gz = (2.015 - piv_z) + math.sin(fy * math.pi * 0.5) * 0.012
            row.append((gx, gy, gz))
        lip_grid.append(row)
    add_solid_loft_sheet(b, "TrunkRearLip", lip_grid, 0.018, m["lada_paint"], offset_dir_g=(0.0, 0.0, -1.0), sharp_deg=42.0)

    # Chrome decklip trim, lock button & Жигули 1600 badge bar
    b.add_box("TrunkChromeTrim1600", (1.24, 0.020, 0.022), g2b(0.0, -0.045, 0.960), m["lada_chrome"], bevel=0.002)
    b.add_cyl("TrunkLockButton", 0.016, 0.026, g2b(0.0, -0.075, 0.958), m["lada_chrome"], rot=rot_g2b(90.0, 0.0, 0.0), verts=16)
    b.add_box("TrunkBadgeBar", (0.14, 0.022, 0.014), g2b(0.45, -0.075, 0.958), m["lada_chrome"], bevel=0.002)

    # Subtle body-colored underside X-brace stamping & gooseneck hinges (no dark jail-bars!)
    for sx in [-1.0, 1.0]:
        b.add_box(f"TrunkInnerSideRib_{int(sx)}", (0.040, 0.012, 0.80), g2b(sx * 0.56, -0.036, 0.46), m["lada_paint"], rot=rot_g2b(-2.2, 0.0, 0.0), bevel=0.002)
        b.add_box(f"TrunkInnerCrossBrace_{int(sx)}", (0.036, 0.010, 0.72), g2b(sx * 0.24, -0.026, 0.46), m["lada_paint"], rot=rot_g2b(-2.2, sx * 24.0, 0.0), bevel=0.002)
        b.add_box(f"TrunkHingeArm_{int(sx)}", (0.028, 0.032, 0.22), g2b(sx * 0.52, -0.042, 0.11), m["lada_underbody"], bevel=0.003)

    res = export_lada_glb(b, out_path, "Lada2106TrunkLid", min_parts=10)
    print(f"[FORGE_LADA] trunk_lid parts={b.part_count} verify={res}")
    return b.part_count


# ==============================================================================
# 5. Authentic 13" VAZ-2106 Slotted Silver Steel Wheel & Domed Chrome Hubcap
# ==============================================================================

def build_lada_wheel(out_path: str) -> int:
    b = CADBuilder("Lada2106Wheel")
    m = lada_mats(b)

    # 36-segment lathed winter tire (R=0.305, rounded sidewall)
    tire_prof = [
        (0.184, -0.078),
        (0.242, -0.092),
        (0.288, -0.085),
        (0.304, -0.064),
        (0.305, 0.000),
        (0.304, 0.064),
        (0.288, 0.085),
        (0.242, 0.092),
        (0.184, 0.078),
        (0.184, 0.045),
        (0.184, -0.045),
    ]
    add_lathe_x(b, "RadialTireCarcass", tire_prof, (0.0, 0.0, 0.0), m["lada_rubber"], segs=36)

    # 18 subtle winter tread lugs
    for ti in range(18):
        ang = math.tau * ti / 18.0
        gy = math.sin(ang) * 0.304
        gz = math.cos(ang) * 0.304
        b.add_box(f"TreadLug_{ti}", (0.128, 0.022, 0.006), g2b(0.0, gy, gz), m["lada_rubber"], rot=rot_g2b(math.degrees(-ang), 0.0, 0.0), bevel=0.002)

    # Deep-dish silver-grey stamped steel rim (lada_wheel_silver, NOT yellow-ochre!)
    rim_prof = [
        (0.188, -0.072),
        (0.192, 0.068),
        (0.180, 0.072),
        (0.166, 0.036),
        (0.120, 0.042),
        (0.048, 0.042),
        (0.048, -0.042),
        (0.166, -0.042),
    ]
    add_lathe_x(b, "SteelRimDish", rim_prof, (0.0, 0.0, 0.0), m["lada_wheel_silver"], segs=32)

    # 10 recessed stamped steel rim ventilation slots (dark backing contrast)
    for si in range(10):
        ang = math.tau * si / 10.0
        sy = math.sin(ang) * 0.145
        sz = math.cos(ang) * 0.145
        b.add_box(f"RimVentSlot_{si}", (0.012, 0.022, 0.032), g2b(0.036, sy, sz), m["lada_underbody"], rot=rot_g2b(math.degrees(-ang), 0.0, 0.0), bevel=0.002)

    # Smooth domed chrome center hubcap cleanly covering hub center (no clipping lugs!)
    hubcap_prof = [
        (0.114, 0.041),
        (0.112, 0.060),
        (0.090, 0.078),
        (0.048, 0.087),
        (0.002, 0.090),
        (0.002, 0.066),
        (0.104, 0.041),
    ]
    add_lathe_x(b, "ChromeHubcap", hubcap_prof, (0.0, 0.0, 0.0), m["lada_chrome"], segs=28)

    b.add_cyl("TireValveStem", 0.005, 0.024, g2b(0.064, 0.162, 0.0), m["lada_bakelite"], rot=rot_g2b(0.0, 0.0, 90.0), verts=8)

    res = export_lada_glb(b, out_path, "Lada2106Wheel", min_parts=24)
    print(f"[FORGE_LADA] wheel parts={b.part_count} verify={res}")
    return b.part_count


# ==============================================================================
# 6. 3-Spoke Bakelite Steering Wheel
# ==============================================================================

def build_lada_steering_wheel(out_path: str) -> int:
    b = CADBuilder("Lada2106SteeringWheel")
    m = lada_mats(b)

    # Vertical XY-plane torus rim (rot_g2b(90, 0, 0) aligns torus plane perpendicular to Z steering shaft!)
    b.add_torus("SteeringGripRim", 0.164, 0.0155, g2b(0.0, 0.0, 0.0), m["lada_bakelite"], rot=rot_g2b(90.0, 0.0, 0.0), major_segs=48, minor_segs=14)
    # Molded inner finger-grip ridges around the Bakelite rim (authentic 1984 VAZ-2106 tactile contour)
    for gi in range(16):
        ang = math.tau * gi / 16.0
        gx = math.cos(ang) * 0.151
        gy = math.sin(ang) * 0.151
        b.add_box(f"RimGripNotch_{gi}", (0.010, 0.018, 0.022), g2b(gx, gy, -0.004), m["lada_bakelite"], rot=rot_g2b(0.0, 0.0, math.degrees(ang)), bevel=0.002)

    # Classic VAZ-2106 chrome inner horn ring & 3 standoff posts
    b.add_torus("ChromeHornRing", 0.106, 0.0048, g2b(0.0, 0.0, 0.018), m["lada_chrome"], rot=rot_g2b(90.0, 0.0, 0.0), major_segs=36, minor_segs=10)

    # Center steering hub boss, chrome collar, cushioned Bakelite horn pad & red Zhiguli emblem
    b.add_cyl("SteeringCenterHub", 0.048, 0.056, g2b(0.0, 0.0, 0.008), m["lada_bakelite"], rot=rot_g2b(90.0, 0.0, 0.0), verts=28)
    b.add_cyl("SteeringHubChromeRing", 0.050, 0.010, g2b(0.0, 0.0, 0.032), m["lada_chrome"], rot=rot_g2b(90.0, 0.0, 0.0), verts=28)
    b.add_box("SteeringHornPad", (0.078, 0.048, 0.022), g2b(0.0, 0.0, 0.040), m["lada_bakelite"], bevel=0.005)
    b.add_box("SteeringBadgeFrame", (0.026, 0.030, 0.008), g2b(0.0, 0.0, 0.050), m["lada_chrome"], bevel=0.002)
    b.add_box("SteeringBadgeRedCore", (0.018, 0.022, 0.006), g2b(0.0, 0.0, 0.053), m["lada_badge_red"], bevel=0.001)

    # 3 recessed-slot brushed chrome VAZ-2106 spokes bridging hub (r=0.044) cleanly into outer rim (r=0.160)
    b.add_box("SteeringSpokeL", (0.122, 0.026, 0.012), g2b(-0.098, -0.012, 0.004), m["lada_chrome"], rot=rot_g2b(0.0, 0.0, 7.0), bevel=0.003)
    b.add_box("SteeringSpokeLSlot", (0.046, 0.010, 0.014), g2b(-0.104, -0.013, 0.004), m["lada_bakelite"], rot=rot_g2b(0.0, 0.0, 7.0), bevel=0.001)
    b.add_box("SteeringSpokeR", (0.122, 0.026, 0.012), g2b(0.098, -0.012, 0.004), m["lada_chrome"], rot=rot_g2b(0.0, 0.0, -7.0), bevel=0.003)
    b.add_box("SteeringSpokeRSlot", (0.046, 0.010, 0.014), g2b(0.104, -0.013, 0.004), m["lada_bakelite"], rot=rot_g2b(0.0, 0.0, -7.0), bevel=0.001)
    b.add_box("SteeringSpokeB", (0.028, 0.122, 0.012), g2b(0.0, -0.098, 0.004), m["lada_chrome"], bevel=0.003)
    b.add_box("SteeringSpokeBSlot", (0.011, 0.048, 0.014), g2b(0.0, -0.104, 0.004), m["lada_bakelite"], bevel=0.001)

    for bi in range(4):
        ang = math.tau * bi / 4.0 + math.pi * 0.25
        b.add_hex_bolt(f"HubScrew_{bi}", 0.0045, 0.008, g2b(math.cos(ang) * 0.030, math.sin(ang) * 0.030, 0.042), m["lada_chrome"], rot=rot_g2b(90.0, 0.0, 0.0))

    res = export_lada_glb(b, out_path, "Lada2106SteeringWheel", min_parts=24)
    print(f"[FORGE_LADA] steering_wheel parts={b.part_count} verify={res}")
    return b.part_count


def main() -> None:
    os.makedirs(SCRIPT_DIR, exist_ok=True)
    total = 0
    total += build_lada_body_shell(os.path.join(SCRIPT_DIR, "lada_2106_body_shell.glb"))
    total += build_lada_door(os.path.join(SCRIPT_DIR, "lada_2106_door_fl.glb"), True)
    total += build_lada_door(os.path.join(SCRIPT_DIR, "lada_2106_door_fr.glb"), False)
    total += build_lada_trunk_lid(os.path.join(SCRIPT_DIR, "lada_2106_trunk_lid.glb"))
    total += build_lada_wheel(os.path.join(SCRIPT_DIR, "lada_2106_wheel.glb"))
    total += build_lada_steering_wheel(os.path.join(SCRIPT_DIR, "lada_2106_steering_wheel.glb"))
    print(f"[FORGE_LADA_ALL_OK] total_parts={total} across 6 articulated VAZ-2106 GLBs")


if __name__ == "__main__":
    main()
