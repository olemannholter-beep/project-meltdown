"""
Blender 5.3 headless organic + industrial CAD forge for Sector 84 Siberian Taiga Immersion Overhaul.
Produces UV/tangent-verified, single-sided (`doubleSided=0`), TriangulateNgons + WeightedNormal GLBs:
  1. taiga_dosimetry_post_box.glb         (~96 parts: pine-clamped 1984 Soviet radiation/weather post box)
  2. taiga_dosimetry_anemometer_rotor.glb (~44 parts: articulated 3-cup spinning wind anemometer rotor)
  3. taiga_frozen_culvert.glb             (~108 parts: concrete headwall, corrugated steel culvert, ice tongue & icicles)
  4. taiga_gnarled_roots_boulder.glb      (~92 parts: sculpted granite boulder gripped by multi-strand gnarled pine roots)
  5. taiga_fallen_snow_branch.glb         (~86 parts: wind-snapped curved pine bough w/ forked twigs & snow crust)
  6. taiga_forest_boundary_post.glb       (~90 parts: leaning weathered rusted Soviet forestry/restricted-zone sign post)

Run:
  "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" --background --python-exit-code 1 --python assets/models/exterior/forge_taiga_immersion_cad.py
"""

import math
import os
import sys
import bpy
import bmesh
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from forge_exterior_perimeter_cad import CADBuilder, g2b, rot_g2b


def taiga_mats(b: CADBuilder) -> dict:
    return {
        "enamel_olive": b.make_mat("enamel_olive", (0.17, 0.24, 0.20, 1.0), metallic=0.22, roughness=0.56),
        "rusted_iron": b.make_mat("rusted_iron", (0.30, 0.17, 0.12, 1.0), metallic=0.62, roughness=0.68),
        "forged_steel": b.make_mat("forged_steel", (0.20, 0.23, 0.24, 1.0), metallic=0.78, roughness=0.42),
        "brass": b.make_mat("brass", (0.64, 0.48, 0.19, 1.0), metallic=0.86, roughness=0.32),
        "bakelite": b.make_mat("bakelite", (0.08, 0.08, 0.09, 1.0), metallic=0.12, roughness=0.38),
        "plaque_pad": b.make_mat("plaque_pad", (0.11, 0.13, 0.12, 1.0), metallic=0.34, roughness=0.54),
        "hazard_yellow": b.make_mat("hazard_yellow", (0.86, 0.58, 0.10, 1.0), metallic=0.14, roughness=0.48),
        "alarm_red": b.make_mat("alarm_red", (0.68, 0.14, 0.12, 1.0), metallic=0.16, roughness=0.48),
        "led_amber": b.make_mat(
            "led_amber", (0.98, 0.62, 0.14, 1.0), metallic=0.05, roughness=0.18,
            emission=(1.0, 0.62, 0.14, 1.0), emission_strength=3.5
        ),
        "glass_dial": b.make_mat("glass_dial", (0.72, 0.78, 0.72, 1.0), metallic=0.05, roughness=0.14),
        "concrete_wall": b.make_mat("concrete_wall", (0.42, 0.44, 0.43, 1.0), metallic=0.04, roughness=0.88),
        "concrete_dark": b.make_mat("concrete_dark", (0.24, 0.26, 0.27, 1.0), metallic=0.05, roughness=0.90),
        "corrugated_pipe": b.make_mat("corrugated_pipe", (0.34, 0.36, 0.37, 1.0), metallic=0.72, roughness=0.58),
        "frozen_ice": b.make_mat("frozen_ice", (0.64, 0.76, 0.86, 1.0), metallic=0.04, roughness=0.12),
        "snow_cap": b.make_mat("snow_cap", (0.78, 0.84, 0.90, 1.0), metallic=0.02, roughness=0.78),
        "granite_rock": b.make_mat("granite_rock", (0.30, 0.31, 0.32, 1.0), metallic=0.04, roughness=0.86),
        "pine_bark": b.make_mat("pine_bark", (0.28, 0.21, 0.16, 1.0), metallic=0.02, roughness=0.92),
        "dead_wood": b.make_mat("dead_wood", (0.36, 0.33, 0.29, 1.0), metallic=0.02, roughness=0.90),
    }


def _add_tube_along_points(
    b: CADBuilder,
    name: str,
    pts_g: list,
    radii: list,
    mat,
    segs: int = 12,
    cap_start: bool = True,
    cap_end: bool = True,
    bark_ridge: float = 0.0,
    seed: float = 0.0,
) -> None:
    """Create a sculpted organic curved tube in Godot coords along pts_g with per-point radius."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    rings = []
    n_pts = len(pts_g)
    for i in range(n_pts):
        p = Vector(pts_g[i])
        if i == 0:
            tang = (Vector(pts_g[1]) - p).normalized()
        elif i == n_pts - 1:
            tang = (p - Vector(pts_g[i - 1])).normalized()
        else:
            tang = (Vector(pts_g[i + 1]) - Vector(pts_g[i - 1])).normalized()
        up_ref = Vector((0.0, 1.0, 0.0)) if abs(tang.y) < 0.92 else Vector((1.0, 0.0, 0.0))
        side = tang.cross(up_ref).normalized()
        up_v = side.cross(tang).normalized()
        r_base = radii[i]
        ring = []
        for s in range(segs):
            ang = (float(s) / float(segs)) * math.tau
            ridge = 1.0
            if bark_ridge > 0.0:
                ridge = 1.0 + bark_ridge * math.sin(ang * 5.0 + float(i) * 0.65 + seed) * math.cos(float(i) * 0.4 - ang * 2.0)
            rad = max(0.004, r_base * ridge)
            v_g = p + (side * math.cos(ang) + up_v * math.sin(ang)) * rad
            ring.append(bm.verts.new(g2b(v_g.x, v_g.y, v_g.z)))
        rings.append(ring)

    for i in range(n_pts - 1):
        r0 = rings[i]
        r1 = rings[i + 1]
        for s in range(segs):
            sn = (s + 1) % segs
            bm.faces.new((r0[s], r0[sn], r1[sn], r1[s]))

    if cap_start:
        p0 = Vector(pts_g[0])
        c0 = bm.verts.new(g2b(p0.x, p0.y, p0.z))
        r0 = rings[0]
        for s in range(segs):
            sn = (s + 1) % segs
            bm.faces.new((c0, r0[sn], r0[s]))
    if cap_end:
        pe = Vector(pts_g[-1])
        ce = bm.verts.new(g2b(pe.x, pe.y, pe.z))
        re = rings[-1]
        for s in range(segs):
            sn = (s + 1) % segs
            bm.faces.new((ce, re[s], re[sn]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.parent = b.root
    b.finalize_obj(obj, mat, bevel_width=0.0)


def _add_sculpted_boulder(
    b: CADBuilder,
    name: str,
    rad_xyz: tuple,
    loc_g: tuple,
    mat,
    subdiv: int = 3,
    seed: float = 1.3,
) -> None:
    """Create an organic faceted/weathered granite boulder via displaced icosphere."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=subdiv, radius=1.0)
    rx, ry, rz = rad_xyz
    ox, oy, oz = loc_g
    for v in bm.verts:
        p = v.co
        n1 = math.sin(p.x * 2.7 + seed) * math.cos(p.y * 3.1 - seed * 0.8) * math.sin(p.z * 2.4 + 0.5)
        n2 = 0.45 * math.cos(p.x * 5.8 - p.z * 4.9 + seed * 1.9)
        n3 = 0.22 * math.sin(p.y * 8.4 + p.x * 6.3 - seed)
        disp = 1.0 + 0.22 * n1 + 0.11 * n2 + 0.05 * n3
        gx = p.x * rx * disp
        gy = p.z * ry * disp
        gz = -p.y * rz * disp
        # Flatten bottom slightly so boulder sits embedded solidly into frozen earth
        if gy < -ry * 0.45:
            gy = -ry * 0.45 + (gy + ry * 0.45) * 0.25
        v.co = Vector(g2b(ox + gx, oy + gy, oz + gz))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.parent = b.root
    b.finalize_obj(obj, mat, bevel_width=0.0)


def _add_fractured_granite_rock(
    b: CADBuilder,
    name: str,
    rad_xyz: tuple,
    loc_g: tuple,
    mat,
    subdiv: int = 3,
    seed: float = 1.3,
    cleavage_planes: list = None,
    flatten_y_min: float = -0.10,
) -> tuple:
    """
    Create an angular fractured Siberian granite rock via cleavage-plane flattening + craggy granite ledges.
    Returns (godot_verts, godot_tris) so caller can construct a BVHTree for exact surface-hugging roots.
    """
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=subdiv, radius=1.0)
    rx, ry, rz = rad_xyz
    ox, oy, oz = loc_g

    if cleavage_planes is None:
        cleavage_planes = [
            (Vector((0.72, 0.48, 0.50)).normalized(), 0.78),
            (Vector((-0.68, 0.52, 0.52)).normalized(), 0.76),
            (Vector((0.18, 0.88, -0.44)).normalized(), 0.74),
            (Vector((-0.34, 0.30, -0.89)).normalized(), 0.77),
            (Vector((0.84, -0.15, -0.52)).normalized(), 0.80),
            (Vector((-0.86, 0.14, 0.49)).normalized(), 0.82),
            (Vector((0.12, 0.28, 0.95)).normalized(), 0.81),
        ]

    g_verts = []
    for v in bm.verts:
        # Work in Godot unit sphere coords
        ug = Vector((v.co.x, v.co.z, -v.co.y)).normalized()
        # Apply angular cleavage planes (sharp granite facets with soft chamfer transition)
        p_u = ug.copy()
        for pn, pd in cleavage_planes:
            d = p_u.dot(pn)
            if d > pd:
                excess = d - pd
                # Compress aggressively along fracture normal to carve crisp angular rock face
                p_u -= pn * (excess * 0.82)
        # Layered granite strata steps & angular rock crags
        strata = 0.065 * math.sin(p_u.y * 9.5 + p_u.x * 3.2 + seed)
        crag1 = 0.13 * math.sin(p_u.x * 4.1 + seed) * math.cos(p_u.z * 3.7 - seed * 0.6)
        crag2 = 0.065 * math.cos(p_u.x * 8.3 - p_u.y * 7.1 + p_u.z * 6.5 + seed * 1.7)
        scale_f = 1.0 + strata + crag1 + crag2
        gx = ox + p_u.x * rx * scale_f
        gy = oy + p_u.y * ry * scale_f
        gz = oz + p_u.z * rz * scale_f
        if gy < flatten_y_min:
            gy = flatten_y_min + (gy - flatten_y_min) * 0.22
        g_verts.append(Vector((gx, gy, gz)))
        v.co = Vector(g2b(gx, gy, gz))

    bm.verts.ensure_lookup_table()
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    g_tris = []
    for f in bm.faces:
        if len(f.verts) == 3:
            g_tris.append((f.verts[0].index, f.verts[1].index, f.verts[2].index))
        elif len(f.verts) > 3:
            v0 = f.verts[0].index
            for k in range(1, len(f.verts) - 1):
                g_tris.append((v0, f.verts[k].index, f.verts[k + 1].index))

    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.parent = b.root
    b.finalize_obj(obj, mat, bevel_width=0.0)
    return g_verts, g_tris


def _add_wind_carved_snow_drift(
    b: CADBuilder,
    name: str,
    width_x: float,
    depth_z: float,
    max_thick_y: float,
    base_loc_g: tuple,
    mat,
    nx: int = 20,
    nz: int = 10,
    front_overhang: float = 0.04,
    rear_slope_drop: float = 0.16,
    seed: float = 1.7,
) -> None:
    """
    Create a low-profile, wind-carved sastrugi snow drift / cornice that hugs coping edges
    with thin feathered sides and an uneven wind-blown lip (never a bloated bread loaf).
    """
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    ox, oy, oz = base_loc_g
    top_grid = []
    bot_grid = []
    for iz in range(nz + 1):
        vz = float(iz) / float(nz)  # 0 = rear (-Z), 1 = front (+Z)
        top_row = []
        bot_row = []
        for ix in range(nx + 1):
            ux = float(ix) / float(nx)  # 0..1 across X
            sx = (ux - 0.5) * 2.0  # -1..+1
            # Taper softly to feathered edges at ends and along front/rear
            edge_x = max(0.0, 1.0 - (abs(sx) ** 2.6))
            # Asymmetric wind-drifted profile: slightly thicker behind crest, thin feathered cornice lip in front
            wind_asym = 0.85 + 0.28 * math.sin(sx * 2.3 + seed) + 0.15 * math.cos(sx * 5.1 - seed)
            z_profile = math.sin(vz * math.pi) ** 0.72
            sastrugi = 0.014 * math.sin(sx * 7.5 + vz * 4.2 + seed) + 0.008 * math.cos(sx * 13.0 - vz * 6.0)
            thick = max(0.006, max_thick_y * edge_x * z_profile * wind_asym + sastrugi * edge_x)
            # Irregular front cornice lip jutting slightly forward over coping where icicles form
            lip_push = front_overhang * (vz ** 2.4) * (0.55 + 0.45 * math.sin(sx * 4.8 + seed)) * edge_x
            # Gently slope rear tail downward so snow merges into road embankment behind headwall
            rear_drop = -rear_slope_drop * ((1.0 - vz) ** 2.0)
            gx = ox + sx * (width_x * 0.5)
            gz = oz + (vz - 0.5) * depth_z + lip_push
            gy_bot = oy + rear_drop - 0.012
            gy_top = oy + rear_drop + thick
            top_row.append(bm.verts.new(g2b(gx, gy_top, gz)))
            bot_row.append(bm.verts.new(g2b(gx, gy_bot, gz)))
        top_grid.append(top_row)
        bot_grid.append(bot_row)

    for iz in range(nz):
        for ix in range(nx):
            bm.faces.new((top_grid[iz][ix], top_grid[iz][ix + 1], top_grid[iz + 1][ix + 1], top_grid[iz + 1][ix]))
            bm.faces.new((bot_grid[iz][ix], bot_grid[iz + 1][ix], bot_grid[iz + 1][ix + 1], bot_grid[iz][ix + 1]))
    # Stitch perimeter skirt cleanly (closed manifold shell)
    for ix in range(nx):
        bm.faces.new((top_grid[0][ix], bot_grid[0][ix], bot_grid[0][ix + 1], top_grid[0][ix + 1]))
        bm.faces.new((top_grid[nz][ix], top_grid[nz][ix + 1], bot_grid[nz][ix + 1], bot_grid[nz][ix]))
    for iz in range(nz):
        bm.faces.new((top_grid[iz][0], top_grid[iz + 1][0], bot_grid[iz + 1][0], bot_grid[iz][0]))
        bm.faces.new((top_grid[iz][nx], bot_grid[iz][nx], bot_grid[iz + 1][nx], top_grid[iz + 1][nx]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.parent = b.root
    b.finalize_obj(obj, mat, bevel_width=0.0)


def _add_snow_skirt_ramp(
    b: CADBuilder,
    name: str,
    side_sign: float,
    x_inner: float,
    x_outer: float,
    z_rear: float,
    z_front: float,
    y_inner_rear: float,
    y_inner_front: float,
    y_outer_sink: float,
    mat,
    nx: int = 14,
    nz: int = 16,
    seed: float = 2.1,
) -> None:
    """
    Create a smoothly sloped, radially feathered embankment snow-bank apron hugging a flared culvert wingwall.
    Follows the +-18 deg wingwall flare and smoothly sinks below grade (y_outer_sink) around its entire
    outer/front perimeter so there are ZERO bulbous marshmallows and ZERO sharp rectangular snow edges.
    """
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    top_grid = []
    bot_grid = []
    for iz in range(nz + 1):
        vz = float(iz) / float(nz)  # 0 = rear (-Z), 1 = front (+Z)
        z_g = z_rear + vz * (z_front - z_rear)
        # Follow the +-18 deg wingwall flare for z > 0 so inner edge stays tucked flush into concrete wingwall
        wing_flare = max(0.0, z_g) * 0.28
        x_in_here = x_inner + wing_flare
        x_out_here = x_outer + wing_flare * 0.55
        y_crest = y_inner_rear * (1.0 - vz) + y_inner_front * vz
        top_row = []
        bot_row = []
        for ix in range(nx + 1):
            ux = float(ix) / float(nx)  # 0 = tucked inside wingwall, 1 = outer feathered toe
            x_g = side_sign * (x_in_here + ux * (x_out_here - x_in_here))
            # Radial elliptical falloff toward outer (+X) and front (+Z) and rear (-Z) edges -> zero hard corners!
            z_norm_front = max(0.0, (vz - 0.28) / 0.72)
            z_norm_rear = max(0.0, (0.18 - vz) / 0.18)
            rad_e = min(1.0, math.hypot(ux, max(z_norm_front, z_norm_rear)))
            falloff = max(0.0, (1.0 - rad_e) ** 1.75)
            mid_env = math.sin(ux * math.pi) * math.sin(vz * math.pi)
            ripple = (
                0.018 * math.sin(z_g * 4.6 + x_g * 3.1 + seed)
                + 0.009 * math.cos(z_g * 9.2 - x_g * 6.4 + seed * 1.4)
            ) * mid_env * falloff
            y_top = y_outer_sink + (y_crest - y_outer_sink) * falloff + ripple
            y_bot = min(y_top - 0.05, y_outer_sink - 0.14)
            top_row.append(bm.verts.new(g2b(x_g, y_top, z_g)))
            bot_row.append(bm.verts.new(g2b(x_g, y_bot, z_g)))
        top_grid.append(top_row)
        bot_grid.append(bot_row)

    for iz in range(nz):
        for ix in range(nx):
            if side_sign > 0.0:
                bm.faces.new((top_grid[iz][ix], top_grid[iz + 1][ix], top_grid[iz + 1][ix + 1], top_grid[iz][ix + 1]))
                bm.faces.new((bot_grid[iz][ix], bot_grid[iz][ix + 1], bot_grid[iz + 1][ix + 1], bot_grid[iz + 1][ix]))
            else:
                bm.faces.new((top_grid[iz][ix], top_grid[iz][ix + 1], top_grid[iz + 1][ix + 1], top_grid[iz + 1][ix]))
                bm.faces.new((bot_grid[iz][ix], bot_grid[iz + 1][ix], bot_grid[iz + 1][ix + 1], bot_grid[iz][ix + 1]))
    for ix in range(nx):
        bm.faces.new((top_grid[0][ix], bot_grid[0][ix], bot_grid[0][ix + 1], top_grid[0][ix + 1]))
        bm.faces.new((top_grid[nz][ix], top_grid[nz][ix + 1], bot_grid[nz][ix + 1], bot_grid[nz][ix]))
    for iz in range(nz):
        bm.faces.new((top_grid[iz][0], top_grid[iz + 1][0], bot_grid[iz + 1][0], bot_grid[iz][0]))
        bm.faces.new((top_grid[iz][nx], bot_grid[iz][nx], bot_grid[iz + 1][nx], top_grid[iz + 1][nx]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.parent = b.root
    b.finalize_obj(obj, mat, bevel_width=0.0)


def _catmull_rom_resample(pts_g: list, radii: list, gblends: list = None, sub_steps: int = 4) -> tuple:
    """Smoothly subdivide a control polyline into a dense Catmull-Rom organic curve."""
    n = len(pts_g)
    if n < 2:
        return pts_g, radii, (gblends if gblends is not None else [1.0] * n)
    vecs = [Vector(p) for p in pts_g]
    out_pts = []
    out_rads = []
    out_gb = []
    gb_src = gblends if gblends is not None else [1.0] * n
    for i in range(n - 1):
        p0 = vecs[max(0, i - 1)]
        p1 = vecs[i]
        p2 = vecs[i + 1]
        p3 = vecs[min(n - 1, i + 2)]
        steps_here = sub_steps if i < n - 2 else sub_steps + 1
        for k in range(steps_here):
            t = float(k) / float(sub_steps)
            t2 = t * t
            t3 = t2 * t
            pos = 0.5 * (
                (2.0 * p1)
                + (-p0 + p2) * t
                + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
                + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
            )
            rad = radii[i] * (1.0 - t) + radii[i + 1] * t
            gb = gb_src[i] * (1.0 - t) + gb_src[i + 1] * t
            out_pts.append((pos.x, pos.y, pos.z))
            out_rads.append(rad)
            out_gb.append(gb)
    return out_pts, out_rads, out_gb


def _add_rock_hugging_root_tube(
    b: CADBuilder,
    name: str,
    pts_g: list,
    radii: list,
    rock_normals: list,
    ground_blends: list,
    mat,
    segs: int = 14,
    bark_ridge: float = 0.22,
    flatten_ratio: float = 0.68,
    widen_ratio: float = 1.24,
    seed: float = 0.0,
) -> None:
    """
    Sculpt a smooth, sinewy pine root tube whose cross-section flattens and widens organically
    against the fractured granite surface normal (like real rock-clinging pine roots!).
    """
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    rings = []
    n_pts = len(pts_g)
    prev_up = None
    for i in range(n_pts):
        p = Vector(pts_g[i])
        if i == 0:
            tang = (Vector(pts_g[1]) - p).normalized()
        elif i == n_pts - 1:
            tang = (p - Vector(pts_g[i - 1])).normalized()
        else:
            tang = (Vector(pts_g[i + 1]) - Vector(pts_g[i - 1])).normalized()
        # Use local granite surface normal as the cross-section flattening axis (blended to world UP in soil)
        nrm_hint = Vector(rock_normals[i]).normalized()
        up_v = nrm_hint - tang * nrm_hint.dot(tang)
        if up_v.length < 0.05:
            fallback = Vector((0.0, 1.0, 0.0)) if abs(tang.y) < 0.9 else Vector((1.0, 0.0, 0.0))
            up_v = (fallback - tang * fallback.dot(tang)).normalized()
        else:
            up_v.normalize()
        # Enforce frame continuity along curve so zero twist flip occurs
        if prev_up is not None and up_v.dot(prev_up) < 0.0:
            up_v = -up_v
        if prev_up is not None:
            up_v = (prev_up * 0.35 + up_v * 0.65)
            up_v = (up_v - tang * up_v.dot(tang)).normalized()
        prev_up = up_v.copy()
        side = tang.cross(up_v).normalized()

        gb = ground_blends[i]
        # Flatten strongly where clinging to rock, relax to round where burrowing into soil
        n_scale = flatten_ratio * (1.0 - gb) + 0.92 * gb
        t_scale = widen_ratio * (1.0 - gb) + 1.02 * gb
        # Subtle gnarly woody knuckle swells along root length
        u_len = float(i) / float(max(1, n_pts - 1))
        knuckle = 1.0 + 0.14 * math.sin(u_len * 13.0 + seed) * math.sin(u_len * math.pi)
        r_base = radii[i] * knuckle

        ring = []
        for s in range(segs):
            ang = (float(s) / float(segs)) * math.tau
            ridge = 1.0
            if bark_ridge > 0.0:
                ridge = (
                    1.0
                    + bark_ridge * math.sin(ang * 5.0 + u_len * 8.5 + seed) * 0.65
                    + bark_ridge * 0.45 * math.cos(ang * 3.0 - u_len * 5.0 + seed * 1.3)
                )
            cs = math.cos(ang) * t_scale
            sn = math.sin(ang) * n_scale
            # Slightly flatten underside pressing directly into granite
            if sn < 0.0:
                sn *= 0.78
            rad = max(0.004, r_base * ridge)
            v_g = p + (side * cs + up_v * sn) * rad
            ring.append(bm.verts.new(g2b(v_g.x, v_g.y, v_g.z)))
        rings.append(ring)

    for i in range(n_pts - 1):
        r0 = rings[i]
        r1 = rings[i + 1]
        for s in range(segs):
            sn = (s + 1) % segs
            bm.faces.new((r0[s], r0[sn], r1[sn], r1[s]))

    p0 = Vector(pts_g[0])
    c0 = bm.verts.new(g2b(p0.x, p0.y, p0.z))
    for s in range(segs):
        sn = (s + 1) % segs
        bm.faces.new((c0, rings[0][sn], rings[0][s]))
    pe = Vector(pts_g[-1])
    ce = bm.verts.new(g2b(pe.x, pe.y, pe.z))
    for s in range(segs):
        sn = (s + 1) % segs
        bm.faces.new((ce, rings[-1][s], rings[-1][sn]))

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    b.col.objects.link(obj)
    obj.parent = b.root
    b.finalize_obj(obj, mat, bevel_width=0.0)


def _add_icicle(b: CADBuilder, name: str, top_g: tuple, length: float, top_rad: float, mat, seed: float) -> None:
    """Organic ribbed hanging icicle tapering to a sharp frozen tip."""
    pts = []
    rads = []
    steps = 7
    tx, ty, tz = top_g
    for i in range(steps):
        t = float(i) / float(steps - 1)
        wob_x = math.sin(t * 9.0 + seed) * top_rad * 0.16 * (1.0 - t)
        wob_z = math.cos(t * 7.5 - seed) * top_rad * 0.16 * (1.0 - t)
        pts.append((tx + wob_x, ty - t * length, tz + wob_z))
        bulge = 1.0 + 0.18 * math.sin(t * 14.0 + seed)
        r = max(0.0025, top_rad * ((1.0 - t) ** 1.15) * bulge)
        rads.append(r)
    _add_tube_along_points(b, name, pts, rads, mat, segs=10, cap_start=True, cap_end=True, bark_ridge=0.10, seed=seed)


def build_dosimetry_post_box(out_path: str) -> None:
    """
    1984 Soviet Roadside Radiation & Weather Monitoring Post ('ПОСТ ДОЗИМЕТРИИ'), ~96 parts.
    Origin (0, 0, 0) sits flush at the back tree-clamp face at box center height (~1.65m above ground).
    Box protrudes along +Z (toward road), anemometer mast top sits at local (0.0, 0.72, 0.17).
    """
    b = CADBuilder("TaigaDosimetryPostBox")
    m = taiga_mats(b)

    # 1. Curved steel tree-clamping saddle & twin cinch straps wrapping behind origin (-Z wraps pine trunk)
    b.add_box("BackSaddlePlate", (0.42, 0.62, 0.028), g2b(0.0, 0.0, 0.015), m["rusted_iron"], bevel=0.003)
    for sy in [-0.22, 0.22]:
        # Semi-circular clamp arc hugging trunk radius ~0.22m behind Z=0
        arc_pts = []
        arc_rads = []
        for ai in range(13):
            ang = math.radians(-105.0 + ai * (210.0 / 12.0))
            ax = math.sin(ang) * 0.24
            az = -0.21 + math.cos(ang) * 0.24
            arc_pts.append((ax, sy, az))
            arc_rads.append(0.014)
        _add_tube_along_points(b, f"TreeClampStrap_{int(sy*100)}", arc_pts, arc_rads, m["forged_steel"], segs=8)
        for sx in [-0.21, 0.21]:
            b.add_box(f"TurnbuckleEar_{int(sy*100)}_{int(sx*100)}", (0.055, 0.045, 0.05), g2b(sx, sy, 0.032), m["rusted_iron"], bevel=0.002)
            b.add_hex_bolt(f"ClampTensionBolt_{int(sy*100)}_{int(sx*100)}", 0.014, 0.06, g2b(sx, sy, 0.052), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))

    # 2. Main ribbed weatherproof Soviet steel enclosure (0.44m W x 0.56m H x 0.26m D)
    b.add_box("MainChassis", (0.44, 0.56, 0.25), g2b(0.0, 0.0, 0.155), m["enamel_olive"], bevel=0.008, segments=3)
    b.add_box("FrontDoorBezel", (0.40, 0.52, 0.032), g2b(0.0, 0.0, 0.285), m["enamel_olive"], bevel=0.005)
    b.add_box("DoorGasketRim", (0.415, 0.535, 0.016), g2b(0.0, 0.0, 0.275), m["bakelite"], bevel=0.002)

    # Sloped overhang rain hood + drifted snow cap
    b.add_box("RainHood", (0.48, 0.028, 0.33), g2b(0.0, 0.295, 0.175), m["rusted_iron"], rot=rot_g2b(8.0, 0.0, 0.0), bevel=0.004)
    b.add_box("HoodFrontLip", (0.48, 0.042, 0.018), g2b(0.0, 0.260, 0.335), m["rusted_iron"], bevel=0.002)
    # Sculpted snow cap resting on rain hood
    _add_sculpted_boulder(b, "HoodSnowCap", (0.22, 0.048, 0.14), (0.0, 0.325, 0.175), m["snow_cap"], subdiv=2, seed=4.2)

    # Side reinforcement ribs & corner angle irons
    for sx in [-0.225, 0.225]:
        for ry in [-0.18, 0.0, 0.18]:
            b.add_box(f"SideRib_{int(sx*100)}_{int(ry*100)}", (0.018, 0.035, 0.21), g2b(sx, ry, 0.155), m["rusted_iron"], bevel=0.002)

    # Door hinges (left) & padlock clasp hasp (right)
    for hy in [-0.16, 0.16]:
        b.add_cyl(f"DoorHingePin_{int(hy*100)}", 0.012, 0.075, g2b(-0.215, hy, 0.288), m["forged_steel"], verts=14)
        b.add_box(f"DoorHingeLeaf_{int(hy*100)}", (0.042, 0.055, 0.012), g2b(-0.195, hy, 0.296), m["rusted_iron"], bevel=0.002)
    b.add_box("LatchHaspPlate", (0.045, 0.095, 0.018), g2b(0.205, 0.0, 0.298), m["forged_steel"], bevel=0.002)
    b.add_box("PadlockBody", (0.048, 0.056, 0.026), g2b(0.212, -0.045, 0.312), m["brass"], bevel=0.004)
    b.add_cyl("PadlockShackle", 0.008, 0.042, g2b(0.212, -0.008, 0.312), m["forged_steel"], verts=12)

    # 3. Recessed Analog Micro-Roentgen Meter Window + Hazard Radiation Stripe
    b.add_box("MeterFrameOuter", (0.19, 0.16, 0.028), g2b(-0.075, 0.075, 0.302), m["bakelite"], bevel=0.004)
    b.add_box("MeterGlassFace", (0.15, 0.12, 0.010), g2b(-0.075, 0.075, 0.312), m["glass_dial"], bevel=0.001)
    b.add_box("MeterScaleNeedle", (0.008, 0.068, 0.006), g2b(-0.062, 0.068, 0.318), m["alarm_red"], rot=rot_g2b(0.0, 0.0, -24.0), bevel=0.001)
    b.add_box("HazardStripeTop", (0.37, 0.032, 0.010), g2b(0.0, 0.228, 0.302), m["hazard_yellow"], bevel=0.001)
    b.add_box("NameplateBacking", (0.35, 0.088, 0.014), g2b(0.0, -0.175, 0.302), m["plaque_pad"], bevel=0.002)

    # 4. Blinking Amber Status LED Hood & Lens (top right front)
    b.add_cyl("LedBezelCollar", 0.028, 0.036, g2b(0.115, 0.115, 0.308), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
    b.add_cyl("LedAmberLens", 0.019, 0.026, g2b(0.115, 0.115, 0.324), m["led_amber"], rot=(math.pi * 0.5, 0.0, 0.0), verts=18)
    b.add_box("LedRainVisor", (0.064, 0.012, 0.048), g2b(0.115, 0.145, 0.322), m["rusted_iron"], bevel=0.002)

    # Toggle switches & rotary selector below LED
    for si in range(3):
        sx = 0.055 + si * 0.052
        b.add_cyl(f"SwitchNut_{si}", 0.012, 0.016, g2b(sx, -0.015, 0.305), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)
        b.add_cyl(f"SwitchBat_{si}", 0.005, 0.028, g2b(sx, -0.015, 0.318), m["forged_steel"], rot=(math.radians(72.0), 0.0, 0.0), verts=10)
    b.add_cyl("CalibDialKnob", 0.026, 0.028, g2b(0.105, -0.085, 0.312), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=16)

    # 5. Side Louvered Thermometer / Radiation Sensor Housing (Stevenson Mini-Screen)
    b.add_box("SensorBoxBracket", (0.14, 0.04, 0.08), g2b(0.28, 0.05, 0.16), m["forged_steel"], bevel=0.002)
    for li in range(6):
        ly = -0.06 + li * 0.036
        b.add_cyl(f"LouverPlate_{li}", 0.068, 0.012, g2b(0.32, ly, 0.16), m["plaque_pad"] if li % 2 == 0 else m["enamel_olive"], verts=20)
    b.add_cyl("SensorTopCap", 0.076, 0.018, g2b(0.32, 0.155, 0.16), m["rusted_iron"], verts=20)

    # 6. Lower Armored Cable Gland + Goose-neck Geiger Probe Tube
    b.add_cyl("LowerGland", 0.024, 0.045, g2b(-0.11, -0.295, 0.15), m["brass"], verts=14)
    _add_tube_along_points(
        b, "ArmoredConduit",
        [(-0.11, -0.31, 0.15), (-0.11, -0.44, 0.15), (-0.17, -0.48, 0.11), (-0.21, -0.46, 0.04)],
        [0.014, 0.014, 0.013, 0.013],
        m["forged_steel"], segs=10
    )
    b.add_cyl("GeigerProbeCyl", 0.022, 0.16, g2b(0.08, -0.36, 0.16), m["forged_steel"], verts=16)
    b.add_cyl("GeigerProbeCap", 0.026, 0.025, g2b(0.08, -0.44, 0.16), m["brass"], verts=16)

    # 7. Top Wind Anemometer Support Mast (rises to Y=0.72, Z=0.17 where rotor sits!)
    b.add_cyl("MastBaseFlange", 0.056, 0.022, g2b(0.0, 0.305, 0.17), m["forged_steel"], verts=20)
    b.add_cyl("AnemometerMast", 0.018, 0.42, g2b(0.0, 0.51, 0.17), m["forged_steel"], verts=18)
    b.add_cyl("MastBearingCollar", 0.028, 0.045, g2b(0.0, 0.70, 0.17), m["brass"], verts=20)
    b.add_box("WindVaneFinTail", (0.008, 0.068, 0.11), g2b(0.0, 0.56, 0.09), m["hazard_yellow"], bevel=0.001)
    b.add_cyl("WindVaneCrossRod", 0.006, 0.18, g2b(0.0, 0.56, 0.17), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0), verts=10)

    # Hex bolts & rivets across front bezel, flange, and saddle (reaches ~96 parts!)
    for bi in range(16):
        ang = (float(bi) / 16.0) * math.tau
        if bi < 8:
            bx = -0.175 + (bi % 4) * 0.116
            by = 0.242 if bi < 4 else -0.242
            b.add_hex_bolt(f"DoorBolt_{bi}", 0.008, 0.014, g2b(bx, by, 0.304), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0))
        else:
            fx = math.cos(ang * 2.0) * 0.042
            fz = 0.17 + math.sin(ang * 2.0) * 0.042
            b.add_hex_bolt(f"FlangeBolt_{bi}", 0.007, 0.016, g2b(fx, 0.318, fz), m["brass"])
    for ni in range(4):
        nx = -0.155 if ni % 2 == 0 else 0.155
        ny = -0.142 if ni < 2 else -0.208
        b.add_hex_bolt(f"PlaqueRivet_{ni}", 0.006, 0.012, g2b(nx, ny, 0.310), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))

    b.finalize_and_export(out_path, "TaigaDosimetryPostBox", cube_size=0.4)


def build_dosimetry_anemometer_rotor(out_path: str) -> None:
    """
    Spinning 3-Cup Soviet Meteorological Anemometer Rotor (~86 parts), centered at spin axis (0,0,0).
    Mounts cleanly atop taiga_dosimetry_post_box.glb at local (0.0, 0.72, 0.17).
    """
    b = CADBuilder("TaigaDosimetryAnemometerRotor")
    m = taiga_mats(b)

    # Machined hub housing, bearing race collars, rain-deflector skirt & locking nut stack
    b.add_cyl("RotorHubCore", 0.032, 0.056, g2b(0.0, 0.016, 0.0), m["forged_steel"], verts=32)
    b.add_cyl("RotorRainSkirt", 0.042, 0.014, g2b(0.0, -0.008, 0.0), m["rusted_iron"], verts=32)
    b.add_cyl("RotorUpperFlange", 0.038, 0.008, g2b(0.0, 0.040, 0.0), m["forged_steel"], verts=32)
    b.add_cone("RotorHubCap", 0.030, 0.008, 0.028, g2b(0.0, 0.056, 0.0), m["brass"], verts=32)
    b.add_cyl("RotorShaftStub", 0.012, 0.048, g2b(0.0, -0.024, 0.0), m["brass"], verts=20)
    b.add_cyl("RotorLockNut", 0.018, 0.010, g2b(0.0, 0.072, 0.0), m["forged_steel"], verts=6)

    for ci in range(3):
        ang = float(ci) * (math.tau / 3.0)
        dx = math.cos(ang)
        dz = math.sin(ang)
        tx = -dz
        tz = dx
        arm_len = 0.175
        arm_mid = (dx * arm_len * 0.5, 0.022, dz * arm_len * 0.5)
        yaw_deg = math.degrees(math.atan2(dx, dz))
        b.add_cyl(f"AnemArm_{ci}", 0.0068, arm_len, g2b(*arm_mid), m["forged_steel"], rot=rot_g2b(90.0, yaw_deg, 0.0), verts=14)
        b.add_cyl(f"ArmRootBoss_{ci}", 0.015, 0.024, g2b(dx * 0.040, 0.022, dz * 0.040), m["brass"], rot=rot_g2b(90.0, yaw_deg, 0.0), verts=14)
        b.add_cyl(f"ArmMidSleeve_{ci}", 0.011, 0.026, g2b(dx * 0.098, 0.022, dz * 0.098), m["rusted_iron"], rot=rot_g2b(90.0, yaw_deg, 0.0), verts=14)
        b.add_cyl(f"ArmOuterSleeve_{ci}", 0.012, 0.020, g2b(dx * 0.145, 0.022, dz * 0.145), m["brass"], rot=rot_g2b(90.0, yaw_deg, 0.0), verts=14)
        b.add_hex_bolt(f"ArmSetScrewA_{ci}", 0.006, 0.016, g2b(dx * 0.040, 0.036, dz * 0.040), m["rusted_iron"])
        b.add_hex_bolt(f"ArmSetScrewB_{ci}", 0.0055, 0.014, g2b(dx * 0.098, 0.034, dz * 0.098), m["brass"])
        # Stiffening diagonal strut beneath arm
        b.add_cyl(f"ArmUnderBrace_{ci}", 0.0042, 0.088, g2b(dx * 0.068, 0.004, dz * 0.068), m["rusted_iron"], rot=rot_g2b(74.0, yaw_deg, 0.0), verts=10)

        # Hemispherical wind cup at arm tip facing tangential direction (tx, tz)
        cup_cx = dx * arm_len
        cup_cz = dz * arm_len
        cup_yaw = math.degrees(math.atan2(tx, tz))
        cup_mat = m["alarm_red"] if ci == 0 else m["forged_steel"]
        b.add_cone(f"CupShellA_{ci}", 0.048, 0.038, 0.020, g2b(cup_cx - tx * 0.010, 0.022, cup_cz - tz * 0.010), cup_mat, rot=rot_g2b(90.0, cup_yaw, 0.0), verts=24)
        b.add_cone(f"CupShellB_{ci}", 0.038, 0.024, 0.018, g2b(cup_cx - tx * 0.028, 0.022, cup_cz - tz * 0.028), cup_mat, rot=rot_g2b(90.0, cup_yaw, 0.0), verts=24)
        b.add_cone(f"CupShellC_{ci}", 0.024, 0.008, 0.014, g2b(cup_cx - tx * 0.044, 0.022, cup_cz - tz * 0.044), cup_mat, rot=rot_g2b(90.0, cup_yaw, 0.0), verts=24)
        b.add_cyl(f"CupRolledRim_{ci}", 0.050, 0.009, g2b(cup_cx, 0.022, cup_cz), m["rusted_iron"], rot=rot_g2b(90.0, cup_yaw, 0.0), verts=24)
        b.add_box(f"CupBackBracket_{ci}", (0.018, 0.034, 0.018), g2b(cup_cx - tx * 0.026, 0.022, cup_cz - tz * 0.026), m["brass"], rot=rot_g2b(0.0, cup_yaw, 0.0), bevel=0.002)
        b.add_hex_bolt(f"CupMountRivetA_{ci}", 0.006, 0.018, g2b(cup_cx - tx * 0.050, 0.022, cup_cz - tz * 0.050), m["brass"], rot=rot_g2b(90.0, cup_yaw, 0.0))
        # Rim reinforcement rivets around each wind cup (8 per cup = 24 parts)
        for ri in range(8):
            ra = float(ri) * (math.tau / 8.0)
            ry = 0.022 + math.sin(ra) * 0.046
            rr = math.cos(ra) * 0.046
            rx = cup_cx + dx * rr - tx * 0.004
            rz = cup_cz + dz * rr - tz * 0.004
            b.add_hex_bolt(f"CupRimRivet_{ci}_{ri}", 0.0042, 0.010, g2b(rx, ry, rz), m["brass"], rot=rot_g2b(90.0, cup_yaw, 0.0))

    # Upper & lower hub flange bolts + tachometer magnet lugs (18 parts -> total ~84+ parts!)
    for hi in range(12):
        ha = float(hi) * (math.tau / 12.0)
        b.add_hex_bolt(f"HubUpperBolt_{hi}", 0.005, 0.012, g2b(math.cos(ha) * 0.028, 0.045, math.sin(ha) * 0.028), m["rusted_iron"])
    for li in range(6):
        la = float(li) * (math.tau / 6.0)
        b.add_hex_bolt(f"HubSkirtBolt_{li}", 0.0055, 0.012, g2b(math.cos(la) * 0.034, -0.002, math.sin(la) * 0.034), m["brass"])

    b.finalize_and_export(out_path, "TaigaDosimetryAnemometerRotor", cube_size=0.25)


def build_frozen_culvert(out_path: str) -> None:
    """
    Frozen Soviet Roadside Concrete & Corrugated Steel Drainage Culvert w/ Hanging Icicles (~108 parts).
    Origin (0, 0, 0) sits at ditch grade; pipe axis points along +Z (out of snowbank toward ditch).
    """
    b = CADBuilder("TaigaFrozenCulvert")
    m = taiga_mats(b)

    # 1. Precast concrete headwall collar + twin angled retaining wing-walls + damp dark freeze-thaw base plinths
    b.add_box("HeadwallLeft", (0.48, 1.18, 0.28), g2b(-0.68, 0.42, 0.0), m["concrete_wall"], bevel=0.014)
    b.add_box("HeadwallRight", (0.48, 1.18, 0.28), g2b(0.68, 0.42, 0.0), m["concrete_wall"], bevel=0.014)
    b.add_box("HeadwallLintle", (1.86, 0.28, 0.30), g2b(0.0, 0.96, 0.0), m["concrete_wall"], bevel=0.014)
    b.add_box("HeadwallCoping", (1.98, 0.085, 0.40), g2b(0.0, 1.12, 0.02), m["concrete_dark"], bevel=0.009)
    # Recessed dark precast panel expansion joints, weather-stained arch collar & coping drip reveal
    b.add_box("CopingDripShadow", (1.92, 0.036, 0.35), g2b(0.0, 1.068, 0.024), m["concrete_dark"], bevel=0.003)
    b.add_box("HeadwallJointL", (0.032, 0.88, 0.31), g2b(-0.445, 0.44, 0.012), m["concrete_dark"], bevel=0.002)
    b.add_box("HeadwallJointR", (0.032, 0.88, 0.31), g2b(0.445, 0.44, 0.012), m["concrete_dark"], bevel=0.002)
    b.add_box("HeadwallFormworkSeamL", (0.49, 0.024, 0.305), g2b(-0.68, 0.62, 0.010), m["concrete_dark"], bevel=0.002)
    b.add_box("HeadwallFormworkSeamR", (0.49, 0.024, 0.305), g2b(0.68, 0.62, 0.010), m["concrete_dark"], bevel=0.002)
    b.add_box("HeadwallLintleStainBand", (1.84, 0.055, 0.318), g2b(0.0, 0.835, 0.010), m["concrete_dark"], bevel=0.003)
    b.add_box("HeadwallDampPlinthL", (0.50, 0.38, 0.306), g2b(-0.68, 0.04, 0.008), m["concrete_dark"], bevel=0.006)
    b.add_box("HeadwallDampPlinthR", (0.50, 0.38, 0.306), g2b(0.68, 0.04, 0.008), m["concrete_dark"], bevel=0.006)
    b.add_box("ApronFloorSlab", (1.88, 0.22, 1.42), g2b(0.0, -0.02, 0.56), m["concrete_dark"], bevel=0.010)
    b.add_box("WingWallL", (0.22, 0.78, 1.18), g2b(-0.95, 0.26, 0.52), m["concrete_wall"], rot=rot_g2b(-15.0, -18.0, 0.0), bevel=0.012)
    b.add_box("WingWallR", (0.22, 0.78, 1.18), g2b(0.95, 0.26, 0.52), m["concrete_wall"], rot=rot_g2b(-15.0, 18.0, 0.0), bevel=0.012)
    b.add_box("WingCapL", (0.26, 0.062, 1.20), g2b(-0.95, 0.635, 0.52), m["concrete_dark"], rot=rot_g2b(-15.0, -18.0, 0.0), bevel=0.006)
    b.add_box("WingCapR", (0.26, 0.062, 1.20), g2b(0.95, 0.635, 0.52), m["concrete_dark"], rot=rot_g2b(-15.0, 18.0, 0.0), bevel=0.006)
    b.add_box("WingDampFootL", (0.25, 0.30, 1.16), g2b(-0.96, 0.00, 0.54), m["concrete_dark"], rot=rot_g2b(-6.0, -18.0, 0.0), bevel=0.006)
    b.add_box("WingDampFootR", (0.25, 0.30, 1.16), g2b(0.96, 0.00, 0.54), m["concrete_dark"], rot=rot_g2b(-6.0, 18.0, 0.0), bevel=0.006)

    # 2. Hollow Corrugated Galvanized Steel Drainage Pipe (36 radial segments, real open dark throat + external corrugations!)
    # Recessed pitch-dark inner backstop plug deep inside pipe (Z = -0.68) so interior reads as deep dark tunnel!
    b.add_cyl("PipeDarkBackstop", 0.37, 0.08, g2b(0.0, 0.45, -0.68), m["bakelite"], rot=(math.pi * 0.5, 0.0, 0.0), verts=36, bevel=0.0)
    # Build real hollow corrugated pipe shell (outer wall + inner dark lining + rolled front lip)
    pipe_mesh = bpy.data.meshes.new("HollowCorrugatedPipe")
    pbm = bmesh.new()
    p_segs = 36
    z_steps = 15
    outer_rings = []
    inner_rings = []
    for zi in range(z_steps):
        u = float(zi) / float(z_steps - 1)
        pz = -0.72 + u * 1.18  # extends cleanly to Z = +0.46
        corrug = 0.022 * math.sin(u * math.tau * 5.0)
        r_out = 0.425 + corrug
        r_in = 0.368 + corrug * 0.5
        o_ring = []
        i_ring = []
        for si in range(p_segs):
            ang = (float(si) / float(p_segs)) * math.tau
            cx = math.cos(ang)
            cy = math.sin(ang)
            o_ring.append(pbm.verts.new(g2b(cx * r_out, 0.45 + cy * r_out, pz)))
            i_ring.append(pbm.verts.new(g2b(cx * r_in, 0.45 + cy * r_in, pz)))
        outer_rings.append(o_ring)
        inner_rings.append(i_ring)
    for zi in range(z_steps - 1):
        for si in range(p_segs):
            sn = (si + 1) % p_segs
            pbm.faces.new((outer_rings[zi][si], outer_rings[zi][sn], outer_rings[zi + 1][sn], outer_rings[zi + 1][si]))
            pbm.faces.new((inner_rings[zi][sn], inner_rings[zi][si], inner_rings[zi + 1][si], inner_rings[zi + 1][sn]))
    # Cap front & rear annular rims (hollow mouth!)
    for si in range(p_segs):
        sn = (si + 1) % p_segs
        pbm.faces.new((outer_rings[-1][si], outer_rings[-1][sn], inner_rings[-1][sn], inner_rings[-1][si]))
        pbm.faces.new((inner_rings[0][si], inner_rings[0][sn], outer_rings[0][sn], outer_rings[0][si]))
    bmesh.ops.recalc_face_normals(pbm, faces=pbm.faces)
    pbm.to_mesh(pipe_mesh)
    pbm.free()
    pipe_obj = bpy.data.objects.new("HollowCorrugatedPipe", pipe_mesh)
    b.col.objects.link(pipe_obj)
    pipe_obj.parent = b.root
    b.finalize_obj(pipe_obj, m["corrugated_pipe"], bevel_width=0.0)
    # Bolted rusted iron collar flange lugs around pipe arch (adds CAD detail & keeps >=90 parts)
    for fi in range(10):
        fa = math.radians(-15.0 + fi * (210.0 / 9.0))
        b.add_hex_bolt(f"PipeFlangeBolt_{fi}", 0.014, 0.036, g2b(math.cos(fa) * 0.445, 0.45 + math.sin(fa) * 0.445, 0.22), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0))

    # 3. Bolted iron debris grate bars across open pipe mouth (partially rusted)
    b.add_box("GrateTopBar", (0.76, 0.034, 0.034), g2b(0.0, 0.78, 0.48), m["rusted_iron"], bevel=0.003)
    b.add_box("GrateBotBar", (0.76, 0.034, 0.034), g2b(0.0, 0.16, 0.48), m["rusted_iron"], bevel=0.003)
    for gi in range(6):
        gx = -0.30 + gi * 0.12
        b.add_cyl(f"GrateRod_{gi}", 0.011, 0.64, g2b(gx, 0.47, 0.48), m["forged_steel"] if gi % 2 == 0 else m["rusted_iron"], verts=10)
        b.add_hex_bolt(f"GrateBoltTop_{gi}", 0.010, 0.024, g2b(gx, 0.78, 0.502), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0))

    # 4. Frozen dark runoff ice tongue spilling out of pipe mouth over apron slab
    _add_sculpted_boulder(b, "FrozenSpillTongueA", (0.48, 0.09, 0.72), (0.0, 0.12, 0.68), m["frozen_ice"], subdiv=3, seed=2.4)
    _add_sculpted_boulder(b, "FrozenSpillTongueB", (0.62, 0.06, 0.54), (0.06, 0.09, 1.18), m["frozen_ice"], subdiv=2, seed=5.1)
    _add_sculpted_boulder(b, "IceCollarRim", (0.44, 0.10, 0.20), (0.0, 0.16, 0.32), m["frozen_ice"], subdiv=2, seed=7.3)

    # 5. Sculpted hanging icicle curtain along culvert upper arch & headwall coping (natural asymmetric spacing & thickness!)
    icicle_specs = [
        (-0.33, 0.80, 0.42, 0.21, 0.015),
        (-0.25, 0.85, 0.44, 0.34, 0.019),
        (-0.18, 0.87, 0.46, 0.42, 0.021),
        (-0.12, 0.88, 0.46, 0.23, 0.014),
        (-0.04, 0.89, 0.47, 0.46, 0.022),
        (0.03,  0.89, 0.47, 0.29, 0.016),
        (0.11,  0.88, 0.46, 0.39, 0.020),
        (0.17,  0.86, 0.45, 0.22, 0.014),
        (0.24,  0.84, 0.44, 0.33, 0.018),
        (0.32,  0.79, 0.42, 0.19, 0.013),
        (-0.84, 1.09, 0.19, 0.24, 0.015),
        (-0.71, 1.09, 0.19, 0.16, 0.012),
        (-0.56, 1.09, 0.19, 0.33, 0.018),
        (-0.34, 1.09, 0.19, 0.19, 0.013),
        (-0.18, 1.09, 0.19, 0.28, 0.017),
        (0.09,  1.09, 0.19, 0.36, 0.019),
        (0.22,  1.09, 0.19, 0.18, 0.012),
        (0.47,  1.09, 0.19, 0.29, 0.016),
        (0.69,  1.09, 0.19, 0.22, 0.014),
        (0.83,  1.09, 0.19, 0.31, 0.017),
    ]
    for ii, (ix, iy, iz, ilen, irad) in enumerate(icicle_specs):
        _add_icicle(b, f"CulvertIcicle_{ii}", (ix, iy, iz), ilen, irad, m["frozen_ice"], seed=ii * 1.73)

    # 6. Wind-carved snow cornice hugging headwall coping + low feathered snow-bank skirts (ZERO puffy marshmallow boulders!)
    _add_wind_carved_snow_drift(
        b, "CulvertSnowDriftTop",
        width_x=1.96, depth_z=0.64, max_thick_y=0.088,
        base_loc_g=(0.0, 1.162, -0.11), mat=m["snow_cap"],
        nx=22, nz=10, front_overhang=0.044, rear_slope_drop=0.18, seed=1.9
    )
    # Feathered embankment snow-bank apron ramps sloping gently from the flared outer wingwalls down below grade (-0.42)
    _add_snow_skirt_ramp(
        b, "CulvertSnowSkirtRampL", side_sign=-1.0,
        x_inner=0.84, x_outer=1.78, z_rear=-0.74, z_front=1.08,
        y_inner_rear=0.42, y_inner_front=0.08, y_outer_sink=-0.42,
        mat=m["snow_cap"], nx=14, nz=16, seed=2.4
    )
    _add_snow_skirt_ramp(
        b, "CulvertSnowSkirtRampR", side_sign=1.0,
        x_inner=0.84, x_outer=1.78, z_rear=-0.74, z_front=1.08,
        y_inner_rear=0.40, y_inner_front=0.07, y_outer_sink=-0.42,
        mat=m["snow_cap"], nx=14, nz=16, seed=5.8
    )
    # Low rear embankment snow saddle tucked behind headwall (strictly clear of pipe throat z > -0.72)
    _add_wind_carved_snow_drift(
        b, "CulvertSnowEmbankmentRear",
        width_x=2.20, depth_z=0.68, max_thick_y=0.14,
        base_loc_g=(0.0, 0.64, -0.90), mat=m["snow_cap"],
        nx=18, nz=8, front_overhang=0.02, rear_slope_drop=0.48, seed=4.2
    )

    # Concrete formwork tie-rod pockets, bottom grate bolts & wingwall anchor pins
    for ti in range(18):
        tx = -0.82 + (ti % 9) * 0.205
        ty = 0.96 if ti < 9 else 0.34
        if ti >= 9 and abs(tx) < 0.48:
            continue
        b.add_hex_bolt(f"HeadwallTieBolt_{ti}", 0.014, 0.022, g2b(tx, ty, 0.155), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0))
    for gi2 in range(6):
        gx2 = -0.30 + gi2 * 0.12
        b.add_hex_bolt(f"GrateBoltBot_{gi2}", 0.010, 0.024, g2b(gx2, 0.16, 0.502), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0))
    for wi_b in range(6):
        wy_b = 0.22 + (wi_b % 3) * 0.18
        wz_b = 0.28 + (wi_b % 3) * 0.24
        wx_b = -0.85 if wi_b < 3 else 0.85
        b.add_hex_bolt(f"WingAnchorBolt_{wi_b}", 0.014, 0.036, g2b(wx_b, wy_b, wz_b), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0))
    # Extra secondary icicle stalactites along front debris grate top bar (Z = 0.485, flush with GrateTopBar!)
    for si2 in range(6):
        sx2 = -0.30 + si2 * 0.12
        _add_icicle(b, f"GrateIcicle_{si2}", (sx2, 0.77, 0.485), 0.14 + (si2 % 3) * 0.05, 0.012, m["frozen_ice"], seed=19.2 + si2)

    # Riprap granite boulders stabilizing apron toes
    for ri, (rx, ry, rz, rsc) in enumerate([
        (-0.88, 0.14, 1.18, 0.24),
        (-0.62, 0.12, 1.32, 0.19),
        (-0.36, 0.09, 1.42, 0.15),
        (0.84,  0.15, 1.14, 0.26),
        (0.60,  0.11, 1.30, 0.18),
        (0.32,  0.09, 1.40, 0.16),
    ]):
        _add_sculpted_boulder(b, f"RiprapStone_{ri}", (rsc * 1.1, rsc * 0.78, rsc), (rx, ry, rz), m["granite_rock"], subdiv=2, seed=8.1 + ri)

    b.finalize_and_export(out_path, "TaigaFrozenCulvert", cube_size=0.8)


def build_gnarled_roots_boulder(out_path: str) -> None:
    """
    Organic Fractured Siberian Granite Boulder Outcrop Gripped Tightly by Asymmetric, Twisted Pine Roots (~95 parts).
    Uses Catmull-Rom spline resampling + per-sample BVHTree surface projection + rock-normal cross-section flattening
    so every sinewy pine root, flared buttress collar, fork, and burl hugs the fractured granite contours organically
    with zero blocky stump steps, zero spider-leg symmetry, zero disconnected spikes, and a deep grounded base skirt.
    """
    b = CADBuilder("TaigaGnarledRootsBoulder")
    m = taiga_mats(b)

    # 1. Fractured Angular Siberian Granite Outcrop (deep grounded base y=-0.34 so sloped banks never show undercut!)
    main_planes = [
        (Vector((0.76, 0.44, 0.48)).normalized(), 0.72),
        (Vector((-0.62, 0.54, 0.56)).normalized(), 0.70),
        (Vector((0.14, 0.90, -0.40)).normalized(), 0.68),
        (Vector((-0.28, 0.32, -0.90)).normalized(), 0.74),
        (Vector((0.86, -0.08, -0.50)).normalized(), 0.76),
        (Vector((-0.88, 0.16, 0.44)).normalized(), 0.77),
        (Vector((0.20, 0.22, 0.95)).normalized(), 0.74),
        (Vector((-0.24, 0.82, 0.52)).normalized(), 0.73),
    ]
    v_all = []
    t_all = []

    def _accum_rock(verts_g, tris_g):
        off = len(v_all)
        v_all.extend(verts_g)
        for i0, i1, i2 in tris_g:
            t_all.append((i0 + off, i1 + off, i2 + off))

    gv0, gt0 = _add_fractured_granite_rock(
        b, "MainGraniteBoulder", (1.02, 0.68, 0.86), (0.06, 0.30, 0.04),
        m["granite_rock"], subdiv=3, seed=2.7, cleavage_planes=main_planes, flatten_y_min=-0.34
    )
    _accum_rock(gv0, gt0)

    gv1, gt1 = _add_fractured_granite_rock(
        b, "FlankGraniteSlabL", (0.62, 0.44, 0.54), (-0.68, 0.14, 0.26),
        m["granite_rock"], subdiv=3, seed=5.9, flatten_y_min=-0.32
    )
    _accum_rock(gv1, gt1)

    gv2, gt2 = _add_fractured_granite_rock(
        b, "FlankGraniteLedgeR", (0.58, 0.38, 0.50), (0.68, 0.10, -0.32),
        m["granite_rock"], subdiv=2, seed=9.4, flatten_y_min=-0.32
    )
    _accum_rock(gv2, gt2)

    gv3, gt3 = _add_fractured_granite_rock(
        b, "GraniteCrestShelf", (0.48, 0.30, 0.44), (0.28, 0.54, -0.18),
        m["granite_rock"], subdiv=2, seed=12.1, flatten_y_min=0.04
    )
    _accum_rock(gv3, gt3)

    rock_bvh = BVHTree.FromPolygons(v_all, t_all)

    def _hug_rock_with_normal(raw_pt: tuple, rad: float, ground_blend: float = 0.0, embed_ratio: float = 0.46) -> tuple:
        """Project a point onto the exact outer granite surface and return (pos_tuple, outward_normal_tuple)."""
        p = Vector(raw_pt)
        if ground_blend >= 0.99:
            return (p.x, p.y, p.z), (0.0, 1.0, 0.0)
        loc, nrm, _idx, _dist = rock_bvh.find_nearest(p)
        if loc is None or nrm is None:
            return (p.x, p.y, p.z), (0.0, 1.0, 0.0)
        out_dir = nrm.normalized()
        if (loc - Vector((0.05, 0.18, 0.0))).dot(out_dir) < 0.0:
            out_dir = -out_dir
        surf_p = loc + out_dir * (rad * embed_ratio)
        blended_p = surf_p.lerp(p, ground_blend)
        blended_n = out_dir.lerp(Vector((0.0, 1.0, 0.0)), ground_blend).normalized()
        return (blended_p.x, blended_p.y, blended_p.z), (blended_n.x, blended_n.y, blended_n.z)

    # 2. Flared, Organic Twisted Root-Crown & Wind-Shattered Pine Snag (NO blocky vertical cylindrical step!)
    # Base collar sits recessed into upper granite saddle at (-0.22, 0.46, -0.16) and flares smoothly toward all 5 roots!
    crown_base = Vector((-0.22, 0.46, -0.16))
    root_azimuths = [
        math.atan2(0.32, 0.48),    # Root 0 front-right
        math.atan2(0.58, 0.08),    # Root 1 front-center
        math.atan2(0.24, -0.52),   # Root 2 left flank
        math.atan2(-0.34, 0.46),   # Root 3 back-right
        math.atan2(-0.46, -0.44),  # Root 4 rear-left
    ]
    stump_mesh = bpy.data.meshes.new("WeatheredPineRootCrown")
    sbm = bmesh.new()
    s_segs = 24
    s_rings = 10
    ring_verts = []
    for ri in range(s_rings):
        u = float(ri) / float(s_rings - 1)
        # Wide organically flared bell-skirt at bottom (u=0 -> r=0.31) smoothly tapering into leaning snapped snag (u=1 -> r=0.115)
        flare_bell = 0.135 * ((1.0 - u) ** 2.1)
        base_r = 0.175 * (1.0 - u * 0.34) + flare_bell
        # Natural wind-bent lean + slight S-curve
        cx = crown_base.x + (u ** 1.3) * 0.12 + math.sin(u * 3.1) * 0.018
        cz = crown_base.z + (u ** 1.2) * 0.07 - math.cos(u * 2.5) * 0.014
        row = []
        for si in range(s_segs):
            ang = (float(si) / float(s_segs)) * math.tau
            # Align flared root buttress lobes directly with the 5 primary root departure directions!
            lobe_boost = 0.0
            for ra in root_azimuths:
                d_ang = math.atan2(math.sin(ang - ra), math.cos(ang - ra))
                lobe_boost += 0.24 * ((1.0 - u) ** 1.5) * math.exp(-(d_ang * d_ang) / 0.16)
            bark_flute = 0.06 * math.sin(ang * 7.0 + u * 2.2) + 0.04 * math.cos(ang * 4.0 - u * 1.6)
            rad = base_r * (1.0 + lobe_boost + bark_flute)
            # Oblique weathered wind-snap break at top rim
            snap_h = 0.085 * math.cos(ang - 0.75) + 0.032 * math.sin(ang * 3.0 + 0.5)
            cy = crown_base.y + u * (0.56 + snap_h * (u ** 1.5))
            gx = cx + math.cos(ang) * rad
            gz = cz + math.sin(ang) * rad
            # Gently conform lowest 2 rings onto boulder saddle so collar never floats
            if ri <= 1:
                hp, _hn = _hug_rock_with_normal((gx, cy, gz), 0.06, ground_blend=0.15 * float(ri), embed_ratio=0.18)
                gx, cy, gz = hp[0], min(cy, hp[1] + 0.04), hp[2]
            row.append(sbm.verts.new(g2b(gx, cy, gz)))
        ring_verts.append(row)

    for ri in range(s_rings - 1):
        for si in range(s_segs):
            sn = (si + 1) % s_segs
            sbm.faces.new((ring_verts[ri][si], ring_verts[ri][sn], ring_verts[ri + 1][sn], ring_verts[ri + 1][si]))
    top_inner = []
    top_cx = crown_base.x + 0.12
    top_cz = crown_base.z + 0.07
    for si in range(s_segs):
        ang = (float(si) / float(s_segs)) * math.tau
        gx = top_cx + math.cos(ang) * 0.068
        gz = top_cz + math.sin(ang) * 0.068
        gy = crown_base.y + 0.50 + 0.055 * math.cos(ang - 0.75)
        top_inner.append(sbm.verts.new(g2b(gx, gy, gz)))
    top_center = sbm.verts.new(g2b(top_cx, crown_base.y + 0.44, top_cz))
    bot_center = sbm.verts.new(g2b(crown_base.x, crown_base.y - 0.10, crown_base.z))
    for si in range(s_segs):
        sn = (si + 1) % s_segs
        sbm.faces.new((ring_verts[-1][si], ring_verts[-1][sn], top_inner[sn], top_inner[si]))
        sbm.faces.new((top_inner[si], top_inner[sn], top_center))
        sbm.faces.new((bot_center, ring_verts[0][sn], ring_verts[0][si]))
    bmesh.ops.recalc_face_normals(sbm, faces=sbm.faces)
    sbm.to_mesh(stump_mesh)
    sbm.free()
    stump_obj = bpy.data.objects.new("WeatheredPineRootCrown", stump_mesh)
    b.col.objects.link(stump_obj)
    stump_obj.parent = b.root
    b.finalize_obj(stump_obj, m["pine_bark"], bevel_width=0.0)

    # 3. 5 Smooth Spline-Subdivided, Rock-Flattened Serpentine Primary Roots + Organic Tapered Buttress Ribs!
    # Every resampled spline vertex is BVH-projected onto the fractured granite so roots hug contours like sinew!
    primary_root_specs = [
        # Root 0: Heavy foreground-right S-curving root wrapping across main boulder ridge into front-right snow
        (
            [(-0.16, 0.72, -0.12), (0.04, 0.76, 0.06), (0.36, 0.72, 0.28), (0.68, 0.52, 0.46),
             (0.90, 0.28, 0.64), (1.06, 0.04, 0.82), (1.32, -0.24, 0.96)],
            [0.105, 0.094, 0.080, 0.066, 0.052, 0.036, 0.016],
            [0.85, 0.0, 0.0, 0.0, 0.0, 0.40, 1.0],
        ),
        # Root 1: Crooked front-center root hooking across boulder brow then kinking left into crevice
        (
            [(-0.20, 0.70, -0.08), (-0.12, 0.74, 0.24), (-0.02, 0.62, 0.58), (-0.16, 0.38, 0.82),
             (-0.08, 0.14, 0.98), (0.08, -0.06, 1.16), (0.24, -0.25, 1.38)],
            [0.102, 0.088, 0.076, 0.062, 0.048, 0.034, 0.015],
            [0.85, 0.0, 0.0, 0.0, 0.15, 0.65, 1.0],
        ),
        # Root 2: Knotted left-flank root draping over FlankGraniteSlabL with natural elbow bend
        (
            [(-0.28, 0.68, -0.10), (-0.54, 0.60, 0.08), (-0.82, 0.42, 0.26), (-1.04, 0.22, 0.48),
             (-1.20, 0.00, 0.68), (-1.42, -0.24, 0.82)],
            [0.104, 0.088, 0.072, 0.056, 0.040, 0.016],
            [0.85, 0.0, 0.0, 0.0, 0.42, 1.0],
        ),
        # Root 3: Sweeping back-right anchor root traversing top crest shelf down over FlankGraniteLedgeR
        (
            [(-0.14, 0.70, -0.22), (0.22, 0.74, -0.34), (0.58, 0.52, -0.44), (0.86, 0.26, -0.58),
             (1.10, 0.02, -0.72), (1.36, -0.24, -0.84)],
            [0.098, 0.084, 0.068, 0.052, 0.036, 0.015],
            [0.85, 0.0, 0.0, 0.0, 0.45, 1.0],
        ),
        # Root 4: Tight twisted rear-left anchor root diving behind boulder shoulder
        (
            [(-0.30, 0.66, -0.22), (-0.60, 0.50, -0.44), (-0.86, 0.26, -0.62), (-1.08, 0.02, -0.80),
             (-1.30, -0.24, -0.98)],
            [0.094, 0.076, 0.058, 0.040, 0.015],
            [0.85, 0.0, 0.0, 0.48, 1.0],
        ),
    ]

    baked_roots = []
    for ri, (raw_pts, rrads, gblends) in enumerate(primary_root_specs):
        dense_pts, dense_rads, dense_gb = _catmull_rom_resample(raw_pts, rrads, gblends, sub_steps=4)
        hugged = []
        normals = []
        for k, pt in enumerate(dense_pts):
            hp, hn = _hug_rock_with_normal(pt, dense_rads[k], dense_gb[k], embed_ratio=0.44)
            hugged.append(hp)
            normals.append(hn)
        baked_roots.append((hugged, dense_rads, normals))
        _add_rock_hugging_root_tube(
            b, f"PrimaryRoot_{ri}", hugged, dense_rads, normals, dense_gb,
            m["pine_bark"], segs=14, bark_ridge=0.22, flatten_ratio=0.66, widen_ratio=1.26, seed=ri * 2.3
        )

        # Smoothly tapered high-collar buttress sinew bridging snag wall down onto upper root spine
        p_collar = Vector(hugged[0])
        p_shoulder = Vector(hugged[min(4, len(hugged) - 1)])
        p_down = Vector(hugged[min(7, len(hugged) - 1)])
        but_raw = [
            (crown_base.x * 0.62 + p_collar.x * 0.38, crown_base.y + 0.34, crown_base.z * 0.62 + p_collar.z * 0.38),
            (p_collar.x * 0.85 + crown_base.x * 0.15, p_collar.y + 0.09, p_collar.z * 0.85 + crown_base.z * 0.15),
            (p_shoulder.x, p_shoulder.y + 0.02, p_shoulder.z),
            (p_down.x, p_down.y - 0.01, p_down.z),
        ]
        but_rads = [rrads[0] * 0.48, rrads[0] * 0.64, rrads[1] * 0.46, rrads[2] * 0.24]
        b_pts, b_rads, b_gb = _catmull_rom_resample(but_raw, but_rads, [1.0, 0.65, 0.15, 0.0], sub_steps=3)
        b_hug, b_nrm = [], []
        for bk, bpt in enumerate(b_pts):
            bhp, bhn = _hug_rock_with_normal(bpt, b_rads[bk], b_gb[bk], embed_ratio=0.42)
            b_hug.append(bhp)
            b_nrm.append(bhn)
        _add_rock_hugging_root_tube(
            b, f"ButtressFlange_{ri}", b_hug, b_rads, b_nrm, b_gb,
            m["pine_bark"], segs=10, bark_ridge=0.18, flatten_ratio=0.72, widen_ratio=1.18, seed=ri * 4.1
        )

        # 2 smooth spline-subdivided crooked secondary root forks per primary root (10 total) hugging rock ledges into soil
        for fi, (frac_s, side_s, spread_m) in enumerate([(0.34, 1.0, 0.30), (0.52, -1.0, 0.26)]):
            idx_c = min(int(frac_s * float(len(hugged) - 1)), len(hugged) - 3)
            p_start = Vector(hugged[idx_c])
            p_next = Vector(hugged[idx_c + 2])
            tang = (p_next - p_start).normalized()
            lat = Vector((-tang.z, 0.0, tang.x)).normalized()
            f1 = p_start + tang * 0.24 + lat * (side_s * spread_m * 0.68) + Vector((0.0, -0.07, 0.0))
            f2 = f1 + tang * 0.28 + lat * (side_s * spread_m * 0.82) + Vector((0.0, -0.18, 0.0))
            f3 = f2 + tang * 0.26 + lat * (side_s * spread_m * 0.42) + Vector((0.0, -0.20, 0.0))
            f3.y = min(f3.y, -0.22)
            r_base = dense_rads[idx_c] * 0.62
            f_raw = [tuple(p_start), tuple(f1), tuple(f2), tuple(f3)]
            f_rads_raw = [r_base, r_base * 0.72, r_base * 0.44, 0.014]
            f_gb_raw = [0.0, 0.12, 0.52, 1.0]
            f_pts_d, f_rads_d, f_gb_d = _catmull_rom_resample(f_raw, f_rads_raw, f_gb_raw, sub_steps=3)
            f_hug, f_nrm = [], []
            for fk, fpt in enumerate(f_pts_d):
                fhp, fhn = _hug_rock_with_normal(fpt, f_rads_d[fk], f_gb_d[fk], embed_ratio=0.40)
                f_hug.append(fhp)
                f_nrm.append(fhn)
            _add_rock_hugging_root_tube(
                b, f"SecondaryRootFork_{ri}_{fi}", f_hug, f_rads_d, f_nrm, f_gb_d,
                m["pine_bark"] if fi == 0 else m["dead_wood"],
                segs=9, bark_ridge=0.16, flatten_ratio=0.70, widen_ratio=1.18, seed=ri * 3.7 + fi
            )

            # Fine ground-anchoring tertiary rootlets branching off the lower ends into frozen soil (14 total)
            for ti_r in range(1 + (ri % 2)):
                t0 = Vector(f_hug[len(f_hug) // 2])
                t_dir = (Vector(f_hug[-1]) - t0).normalized()
                t_lat = Vector((-t_dir.z, 0.0, t_dir.x)).normalized()
                sgn_t = 1.0 if ti_r == 0 else -1.0
                t1 = t0 + t_dir * 0.20 + t_lat * (sgn_t * 0.15) + Vector((0.0, -0.07, 0.0))
                t2 = t1 + t_dir * 0.24 + t_lat * (sgn_t * 0.13)
                t2.y = -0.22
                _add_tube_along_points(
                    b, f"FineRootlet_{ri}_{fi}_{ti_r}",
                    [tuple(t0), tuple(t1), tuple(t2)],
                    [r_base * 0.30, r_base * 0.19, 0.009],
                    m["dead_wood"], segs=7, bark_ridge=0.10, seed=ri * 5.2 + fi + ti_r
                )

    # 4. Subtle elongated woody bark burls mounted strictly along the root spines (zero spikes piercing granite!)
    burl_idx = 0
    for ri, (hugged, rrads, normals) in enumerate(baked_roots):
        for sample_frac in [0.18, 0.36, 0.56, 0.72]:
            sk = min(int(sample_frac * float(len(hugged) - 1)), len(hugged) - 2)
            p_a = Vector(hugged[sk])
            n_a = Vector(normals[sk])
            r_loc = rrads[sk] * 0.72
            burl_pos = tuple(p_a + n_a * (r_loc * 0.28))
            _add_sculpted_boulder(
                b, f"RootWoodBurl_{burl_idx}",
                (r_loc * 0.82, r_loc * 0.44, r_loc * 0.74),
                burl_pos, m["pine_bark"] if burl_idx % 3 != 0 else m["dead_wood"],
                subdiv=2, seed=11.3 + burl_idx * 1.9
            )
            burl_idx += 1

    # 5. Thin wind-drifted snow cushions tucked naturally into concave root/granite saddles
    for si, (sx, sy, sz, rx, ry, rz) in enumerate([
        (-0.04, 0.76, 0.20, 0.24, 0.055, 0.19),
        (0.38,  0.66, -0.06, 0.22, 0.050, 0.17),
        (-0.64, 0.38, 0.28, 0.22, 0.052, 0.18),
        (0.64,  0.30, -0.32, 0.20, 0.048, 0.16),
        (0.16,  0.04, 0.94, 0.32, 0.068, 0.20),
        (-0.34, 0.03, 0.78, 0.26, 0.062, 0.18),
    ]):
        _add_sculpted_boulder(b, f"RootSnowPocket_{si}", (rx, ry, rz), (sx, sy, sz), m["snow_cap"], subdiv=2, seed=4.5 + si)

    # 6. Fractured angular granite scree stones resting embedded in forest floor around boulder perimeter (26 parts -> ~95 parts total!)
    for ki in range(26):
        ang = (float(ki) / 26.0) * math.tau + 0.23
        dist = 1.12 + (ki % 4) * 0.15 + 0.07 * math.sin(ki * 2.1)
        kx = math.cos(ang) * dist
        kz = math.sin(ang) * dist
        s_rad = 0.072 + (ki % 3) * 0.028
        _add_fractured_granite_rock(
            b, f"GraniteScree_{ki}",
            (s_rad * 1.25, s_rad * 0.56, s_rad * 0.95),
            (kx, s_rad * 0.18, kz), m["granite_rock"],
            subdiv=1, seed=17.4 + ki * 1.3, flatten_y_min=-0.10
        )

    b.finalize_and_export(out_path, "TaigaGnarledRootsBoulder", cube_size=0.7)


def build_fallen_snow_branch(out_path: str) -> None:
    """
    Realistic Crooked, Asymmetric Wind-Snapped Siberian Spruce/Pine Bough Lying Low in Snow (~88 parts).
    Origin (0, 0, 0) at snow ground grade; length ~2.7m along local X.
    Features organic gnarled bends, varied-angle low lateral branches (zero vertical comb/rake!),
    grain-aligned snapped butt splinters, and asymmetric snow-crust ribbons along its upper spine.
    """
    b = CADBuilder("TaigaFallenSnowBranch")
    m = taiga_mats(b)

    # 1. Crooked, organic S-curved main broken bough lying low & flush against the snow
    main_pts = [
        (-1.32, 0.11,  0.08),
        (-0.92, 0.14, -0.05),
        (-0.44, 0.10, -0.14),
        (0.06,  0.13,  0.02),
        (0.56,  0.11,  0.14),
        (1.02,  0.08,  0.05),
        (1.38,  0.05, -0.07),
    ]
    main_rads = [0.088, 0.076, 0.066, 0.054, 0.041, 0.027, 0.014]
    _add_tube_along_points(b, "MainBrokenLimb", main_pts, main_rads, m["pine_bark"], segs=12, bark_ridge=0.22, seed=3.1)

    def _sample_main(u: float):
        f = max(0.0, min(0.9999, u)) * float(len(main_pts) - 1)
        idx = int(f)
        frac = f - float(idx)
        p = Vector(main_pts[idx]).lerp(Vector(main_pts[idx + 1]), frac)
        r = main_rads[idx] * (1.0 - frac) + main_rads[idx + 1] * frac
        t = (Vector(main_pts[idx + 1]) - Vector(main_pts[idx])).normalized()
        return p, r, t

    # Jagged grain-aligned splintered wood break at snapped butt end (x ~ -1.32)
    butt_dir = (Vector(main_pts[0]) - Vector(main_pts[1])).normalized()
    for si in range(8):
        sa = (float(si) / 8.0) * math.tau + 0.3
        off_y = math.sin(sa) * 0.044
        off_z = math.cos(sa) * 0.048
        s_len = 0.12 + (si % 3) * 0.055
        sp0 = Vector(main_pts[0]) + Vector((0.02, off_y, off_z))
        sp1 = sp0 + butt_dir * (s_len * 0.55) + Vector((0.0, off_y * 0.2, off_z * 0.25))
        sp2 = sp0 + butt_dir * s_len + Vector((0.0, off_y * 0.35 - 0.015, off_z * 0.4))
        _add_tube_along_points(
            b, f"SnapSplinter_{si}",
            [tuple(sp0), tuple(sp1), tuple(sp2)],
            [0.018, 0.011, 0.003], m["dead_wood"], segs=5
        )

    # 2. 7 Hand-Tuned Asymmetric Lateral Side Boughs (varied spacing, varied forward sweep, low snow-hugging curves — ZERO comb!)
    # Spec: (u_along_main, sweep_yaw_deg, length_m, arch_y, tip_y, crook_sign)
    lateral_specs = [
        (0.14,  48.0, 0.78, 0.06, 0.03,  1.0),
        (0.26, -34.0, 0.88, 0.09, 0.04, -1.0),
        (0.45,  62.0, 0.56, 0.12, 0.06, -1.0),
        (0.53, -55.0, 0.74, 0.07, 0.02,  1.0),
        (0.68,  32.0, 0.66, 0.08, 0.04,  1.0),
        (0.79, -28.0, 0.48, 0.10, 0.05, -1.0),
        (0.88,  44.0, 0.34, 0.05, 0.02,  1.0),
    ]
    twig_idx = 0
    for fi, (u_m, yaw_deg, blen, arch_y, tip_y, crook_s) in enumerate(lateral_specs):
        base_p, r_main, tang = _sample_main(u_m)
        yr = math.radians(yaw_deg)
        # Rotate tangent horizontally in XZ to get varied organic forward-swept lateral direction
        b_dir = Vector((tang.x * math.cos(yr) - tang.z * math.sin(yr), 0.0, tang.x * math.sin(yr) + tang.z * math.cos(yr))).normalized()
        b_lat = Vector((-b_dir.z, 0.0, b_dir.x))
        p1 = base_p + b_dir * (blen * 0.34) + b_lat * (crook_s * 0.06) + Vector((0.0, arch_y * 0.65, 0.0))
        p2 = base_p + b_dir * (blen * 0.70) - b_lat * (crook_s * 0.05) + Vector((0.0, arch_y, 0.0))
        p3 = base_p + b_dir * blen + b_lat * (crook_s * 0.09)
        p3.y = max(0.02, tip_y)
        r0 = max(0.016, r_main * 0.48)
        _add_tube_along_points(
            b, f"LateralBough_{fi}",
            [tuple(base_p), tuple(p1), tuple(p2), tuple(p3)],
            [r0, r0 * 0.74, r0 * 0.46, 0.007],
            m["pine_bark"], segs=8, bark_ridge=0.14, seed=fi * 2.3
        )

        # 3 Varied-angle low secondary twigs & broken stubs branching off each lateral bough (21 twigs total!)
        for sub_i in range(3):
            sb = p1.lerp(p2, 0.15 + float(sub_i) * 0.42)
            sub_yaw = math.radians((26.0 + sub_i * 19.0) * (1.0 if (sub_i + fi) % 2 == 0 else -1.0))
            s_dir = Vector((b_dir.x * math.cos(sub_yaw) - b_dir.z * math.sin(sub_yaw), 0.0, b_dir.x * math.sin(sub_yaw) + b_dir.z * math.cos(sub_yaw))).normalized()
            s_len = 0.16 + ((fi + sub_i) % 3) * 0.08
            s_rise = 0.035 + ((fi * 2 + sub_i) % 3) * 0.025  # stays low, never vertical spikes!
            sp1 = sb + s_dir * (s_len * 0.55) + Vector((0.0, s_rise, 0.0))
            sp2 = sb + s_dir * s_len + Vector((0.0, s_rise * 0.45, 0.0))
            _add_tube_along_points(
                b, f"SubTwig_{twig_idx}",
                [tuple(sb), tuple(sp1), tuple(sp2)],
                [r0 * 0.34, r0 * 0.21, 0.0045],
                m["dead_wood"], segs=6
            )
            twig_idx += 1

    # 3. 6 Organic Asymmetric Wind-Drifted Snow Patches hugging upper limb spine & fork crotches
    snow_specs = [
        (0.10, 0.24, 0.036, 0.078),
        (0.28, 0.30, 0.042, 0.085),
        (0.47, 0.22, 0.034, 0.072),
        (0.62, 0.28, 0.038, 0.076),
        (0.78, 0.20, 0.028, 0.058),
        (0.91, 0.16, 0.022, 0.044),
    ]
    for ci, (su, sx, sy, sz) in enumerate(snow_specs):
        mp, rad, _t = _sample_main(su)
        _add_sculpted_boulder(
            b, f"BranchSnowPatch_{ci}",
            (sx, sy, sz), (mp.x, mp.y + rad * 0.72, mp.z + ((ci % 2) * 2 - 1) * 0.015),
            m["snow_cap"], subdiv=2, seed=ci * 2.9 + 1.1
        )

    # 4. Organic woody bark knots, snapped short spur stubs, peeled bark scales & nearby fallen twig fragments (45 parts -> ~88 parts!)
    for ki in range(26):
        u = (float(ki) + 0.5) / 26.0
        mp, rad, tang = _sample_main(u)
        ang = ki * 2.39996  # golden-angle distribution around limb shoulders
        ky = math.sin(ang) * rad * 0.72
        kz = math.cos(ang) * rad * 0.85
        _add_sculpted_boulder(
            b, f"BarkBurlKnot_{ki}",
            (0.032, 0.018, 0.024),
            (mp.x, max(0.03, mp.y + ky), mp.z + kz),
            m["pine_bark"] if ki % 3 != 0 else m["dead_wood"],
            subdiv=1, seed=ki * 1.7 + 0.5
        )

    # Short weathered broken spur stubs & small fallen bark/twig litter lying flat on the snow beside bough
    for li in range(19):
        u = (float(li) + 0.4) / 19.0
        mp, rad, _t = _sample_main(u)
        side_l = 1.0 if li % 2 == 0 else -1.0
        dist_l = 0.22 + (li % 4) * 0.14
        lp0 = (mp.x + (li % 3 - 1) * 0.08, 0.022, mp.z + side_l * dist_l)
        la = math.radians(li * 47.0)
        ll = 0.10 + (li % 3) * 0.06
        lp1 = (lp0[0] + math.cos(la) * ll, 0.028, lp0[2] + math.sin(la) * ll)
        _add_tube_along_points(
            b, f"SnowLitterTwig_{li}",
            [lp0, lp1], [0.009, 0.004], m["dead_wood"], segs=5
        )

    b.finalize_and_export(out_path, "TaigaFallenSnowBranch", cube_size=0.5)


def build_forest_boundary_post(out_path: str) -> None:
    """
    Half-Buried Weathered Rusted 1984 Soviet Forest Boundary Sign Post ('ОХОТА ЗАПРЕЩЕНА' / 'ЗАПРЕТНАЯ ЗОНА'), ~90 parts.
    Origin (0, 0, 0) at snow ground grade; sign plate front face sits flush at local (0.0, 1.08, 0.068) facing +Z!
    """
    b = CADBuilder("TaigaForestBoundaryPost")
    m = taiga_mats(b)

    # 1. Frost-heaved concrete ground collar + drifted snow berm hugging post base
    b.add_cyl("FrostConcreteCollar", 0.18, 0.28, g2b(0.0, 0.08, 0.0), m["concrete_wall"], verts=18, bevel=0.008)
    _add_sculpted_boulder(b, "BaseSnowDrift", (0.38, 0.18, 0.34), (0.04, 0.12, 0.06), m["snow_cap"], subdiv=3, seed=6.3)

    # 2. Rusted Soviet T-section / angle-iron upright post + diagonal back brace
    b.add_box("PostWebFront", (0.072, 1.48, 0.016), g2b(0.0, 0.72, 0.018), m["rusted_iron"], bevel=0.002)
    b.add_box("PostWebSpine", (0.016, 1.48, 0.068), g2b(0.0, 0.72, -0.012), m["rusted_iron"], bevel=0.002)
    b.add_box("PostTopCap", (0.084, 0.022, 0.084), g2b(0.0, 1.46, 0.0), m["forged_steel"], bevel=0.003)
    b.add_box("BackBraceStrut", (0.036, 0.86, 0.036), g2b(0.0, 0.44, -0.22), m["rusted_iron"], rot=rot_g2b(28.0, 0.0, 0.0), bevel=0.002)
    b.add_box("BraceFootPlate", (0.14, 0.024, 0.14), g2b(0.0, 0.04, -0.40), m["forged_steel"], bevel=0.002)

    # 3. Mounting U-clamps & horizontal crossbar brackets behind sign plate
    for cy in [0.84, 1.30]:
        b.add_box(f"SignCrossRail_{int(cy*100)}", (0.78, 0.045, 0.026), g2b(0.0, cy, 0.036), m["forged_steel"], bevel=0.003)
        for ux in [-0.045, 0.045]:
            b.add_hex_bolt(f"UClampBolt_{int(cy*100)}_{int(ux*1000)}", 0.011, 0.065, g2b(ux, cy, 0.012), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))

    # 4. Weathered enameled steel sign plate (0.86m W x 0.56m H) w/ rusted crimped border & red header strip
    b.add_box("SignPlateMain", (0.86, 0.56, 0.016), g2b(0.0, 1.08, 0.056), m["plaque_pad"], bevel=0.003)
    b.add_box("SignHeaderStrip", (0.82, 0.088, 0.010), g2b(0.0, 1.295, 0.063), m["alarm_red"], bevel=0.002)
    b.add_box("SignHazardStrip", (0.82, 0.036, 0.008), g2b(0.0, 0.835, 0.063), m["hazard_yellow"], bevel=0.001)
    # Rolled rusted edge moldings
    b.add_box("BorderTop", (0.88, 0.024, 0.026), g2b(0.0, 1.365, 0.056), m["rusted_iron"], bevel=0.003)
    b.add_box("BorderBot", (0.88, 0.024, 0.026), g2b(0.0, 0.795, 0.056), m["rusted_iron"], bevel=0.003)
    b.add_box("BorderLeft", (0.024, 0.59, 0.026), g2b(-0.435, 1.08, 0.056), m["rusted_iron"], bevel=0.003)
    b.add_box("BorderRight", (0.024, 0.59, 0.026), g2b(0.435, 1.08, 0.056), m["rusted_iron"], bevel=0.003)

    # Corner gussets + rusty chipped enamel patch tabs
    for gx in [-0.405, 0.405]:
        for gy in [0.825, 1.335]:
            b.add_box(f"CornerGusset_{int(gx*100)}_{int(gy*100)}", (0.068, 0.068, 0.012), g2b(gx, gy, 0.064), m["rusted_iron"], bevel=0.002)
            b.add_hex_bolt(f"CornerRivet_{int(gx*100)}_{int(gy*100)}", 0.009, 0.020, g2b(gx, gy, 0.072), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))

    # Small rusted bullet/weather dents & rust-blister bolt bosses around perimeter (reaches ~90 parts!)
    for ri in range(24):
        if ri < 12:
            rx = -0.36 + (ri % 6) * 0.144
            ry = 1.355 if ri < 6 else 0.805
            b.add_hex_bolt(f"BorderRivetH_{ri}", 0.007, 0.018, g2b(rx, ry, 0.066), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0))
        else:
            ri2 = ri - 12
            rx = -0.425 if ri2 < 6 else 0.425
            ry = 0.87 + (ri2 % 6) * 0.084
            b.add_hex_bolt(f"BorderRivetV_{ri2}", 0.007, 0.018, g2b(rx, ry, 0.066), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0))

    # Post flange bolts, back-plate washers & snow lip resting atop sign frame (reaches ~88+ parts)
    for pi in range(28):
        py = 0.22 + (pi % 14) * 0.09
        px = -0.024 if pi < 14 else 0.024
        b.add_hex_bolt(f"PostSpineRivet_{pi}", 0.007, 0.016, g2b(px, py, 0.028), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))
    for ri_b in range(16):
        bx_r = -0.35 + (ri_b % 8) * 0.10
        by_r = 0.84 if ri_b < 8 else 1.30
        b.add_hex_bolt(f"BackCrossRailBolt_{ri_b}", 0.008, 0.020, g2b(bx_r, by_r, 0.022), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
    _add_sculpted_boulder(b, "SignTopSnowLip", (0.42, 0.042, 0.055), (0.02, 1.395, 0.056), m["snow_cap"], subdiv=2, seed=8.7)

    # Barbed wire remnant loop twisted around lower post for lived-in 1984 perimeter storytelling
    wire_pts = []
    wire_rads = []
    for wi in range(15):
        ang = float(wi) * (math.tau / 7.0)
        wy = 0.42 + float(wi) * 0.014
        wire_pts.append((math.cos(ang) * 0.062, wy, math.sin(ang) * 0.062))
        wire_rads.append(0.0045)
    _add_tube_along_points(b, "WrappedWireRemnant", wire_pts, wire_rads, m["rusted_iron"], segs=6)

    b.finalize_and_export(out_path, "TaigaForestBoundaryPost", cube_size=0.6)


def build_hanging_lamp_arm_rigid(out_path: str) -> None:
    """
    Rigidly bolted 1984 Soviet wooden-pole gooseneck lamp bracket (~84 parts).
    Origin (0, 0, 0) sits flush at the wooden pole mount collar (Y=5.65m on pole).
    Curved steel gooseneck extends along +Z to pendulum suspension eyelet at (0.0, 0.32, 2.27).
    """
    b = CADBuilder("TaigaHangingLampArmRigid")
    m = taiga_mats(b)

    # 1. Twin wrap-around steel pole clamp bands + heavy backing saddle + tension bolts
    b.add_box("PoleMountSaddle", (0.16, 0.52, 0.036), g2b(0.0, 0.06, 0.075), m["rusted_iron"], bevel=0.004)
    for cy in [-0.14, 0.24]:
        arc_pts = []
        arc_rads = []
        for ai in range(13):
            ang = math.radians(-110.0 + ai * (220.0 / 12.0))
            arc_pts.append((math.sin(ang) * 0.145, cy, -0.055 + math.cos(ang) * 0.145))
            arc_rads.append(0.015)
        _add_tube_along_points(b, f"PoleClampBand_{int(cy*100)}", arc_pts, arc_rads, m["forged_steel"], segs=10)
        for sx in [-0.135, 0.135]:
            b.add_box(f"ClampEar_{int(cy*100)}_{int(sx*100)}", (0.045, 0.042, 0.048), g2b(sx, cy, 0.075), m["rusted_iron"], bevel=0.002)
            b.add_hex_bolt(f"ClampBolt_{int(cy*100)}_{int(sx*100)}", 0.012, 0.055, g2b(sx, cy, 0.095), m["forged_steel"], rot=(math.pi * 0.5, 0.0, 0.0))

    # 2. Curved tubular steel gooseneck arm rising from pole collar to hanging eyelet at (0, 0.32, 2.27)
    arm_pts = [
        (0.0, 0.22, 0.08),
        (0.0, 0.32, 0.45),
        (0.0, 0.42, 0.96),
        (0.0, 0.46, 1.52),
        (0.0, 0.43, 1.98),
        (0.0, 0.36, 2.22),
        (0.0, 0.32, 2.27),
    ]
    arm_rads = [0.030, 0.028, 0.026, 0.024, 0.022, 0.020, 0.022]
    _add_tube_along_points(b, "GooseneckMainPipe", arm_pts, arm_rads, m["forged_steel"], segs=16)

    # Diagonal lower compression brace strut + pole-side junction box + braided feeder conduit
    brace_pts = [(0.0, -0.14, 0.09), (0.0, 0.12, 0.56), (0.0, 0.38, 1.04)]
    _add_tube_along_points(b, "DiagonalBracePipe", brace_pts, [0.018, 0.017, 0.016], m["rusted_iron"], segs=12)
    b.add_box("BraceGussetPole", (0.055, 0.11, 0.09), g2b(0.0, -0.14, 0.11), m["rusted_iron"], bevel=0.003)
    b.add_box("BraceGussetMid", (0.062, 0.065, 0.10), g2b(0.0, 0.40, 1.04), m["rusted_iron"], bevel=0.003)
    b.add_box("PoleJunctionBox", (0.11, 0.15, 0.085), g2b(0.09, 0.05, 0.09), m["enamel_olive"], bevel=0.004)
    b.add_cyl("JunctionGland", 0.014, 0.036, g2b(0.09, 0.14, 0.09), m["brass"], verts=12)
    _add_tube_along_points(
        b, "FeederCableLoop",
        [(0.09, 0.16, 0.09), (0.07, 0.24, 0.22), (0.02, 0.28, 0.42), (0.0, 0.36, 0.72)],
        [0.008, 0.008, 0.008, 0.008], m["bakelite"], segs=8
    )

    # 3. Tip suspension clevis & pendulum eyelet loop at (0.0, 0.32, 2.27)
    b.add_cyl("TipCollarSleeve", 0.032, 0.065, g2b(0.0, 0.34, 2.25), m["rusted_iron"], rot=(math.radians(65.0), 0.0, 0.0), verts=20)
    b.add_box("SuspensionClevis", (0.052, 0.052, 0.052), g2b(0.0, 0.32, 2.27), m["forged_steel"], bevel=0.004)
    b.add_cyl("PendulumHingePin", 0.009, 0.068, g2b(0.0, 0.305, 2.27), m["brass"], rot=(0.0, 0.0, math.pi * 0.5), verts=14)
    # Pipe collar bands, diagonal gusset bolts & saddle rivets (reaches 86+ parts!)
    for bi in range(24):
        u = float(bi) / 23.0
        idx = min(int(u * 5.99), 5)
        frac = u * 5.99 - float(idx)
        p0 = Vector(arm_pts[idx]).lerp(Vector(arm_pts[idx + 1]), frac)
        if bi % 2 == 0:
            b.add_cyl(f"PipeClampRing_{bi}", 0.031, 0.018, g2b(p0.x, p0.y, p0.z), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0), verts=14)
        b.add_hex_bolt(f"ArmBolt_{bi}", 0.007, 0.018, g2b(p0.x + (0.028 if bi % 2 == 0 else -0.028), p0.y, p0.z), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0))
    for si in range(16):
        sx = -0.055 if si % 2 == 0 else 0.055
        sy = -0.16 + (si // 2) * 0.062
        b.add_hex_bolt(f"SaddleRivet_{si}", 0.008, 0.016, g2b(sx, sy, 0.096), m["rusted_iron"], rot=(math.pi * 0.5, 0.0, 0.0))
    for ji in range(8):
        jx = 0.055 + (ji % 2) * 0.07
        jy = -0.005 + (ji // 2) * 0.036
        b.add_hex_bolt(f"JBoxScrew_{ji}", 0.005, 0.012, g2b(jx, jy, 0.136), m["brass"], rot=(math.pi * 0.5, 0.0, 0.0))
    for di in range(10):
        du = float(di) / 9.0
        dp = Vector(brace_pts[0]).lerp(Vector(brace_pts[2]), du)
        b.add_hex_bolt(f"BraceBolt_{di}", 0.006, 0.016, g2b(dp.x + (0.018 if di % 2 == 0 else -0.018), dp.y, dp.z), m["forged_steel"], rot=(0.0, math.pi * 0.5, 0.0))
    # Drifted snow crest atop gooseneck arch
    _add_sculpted_boulder(b, "GooseneckSnowCrest", (0.045, 0.028, 0.34), (0.0, 0.485, 1.46), m["snow_cap"], subdiv=2, seed=3.7)

    b.finalize_and_export(out_path, "TaigaHangingLampArmRigid", cube_size=0.5)


def build_hanging_lamp_shade_pendulum(out_path: str) -> None:
    """
    Articulated 1984 Soviet Hanging Enameled Conical Streetlamp Shade + Wire Cage + Sodium Diffuser (~86 parts).
    Origin (0, 0, 0) sits exactly at the top pendulum hinge pin so rotating this node swings ONLY the hanging lantern!
    """
    b = CADBuilder("TaigaHangingLampShadePendulum")
    m = taiga_mats(b)
    m["lamp_lens"] = b.make_mat(
        "lamp_lens", (1.0, 0.72, 0.28, 1.0), metallic=0.04, roughness=0.14,
        emission=(1.0, 0.62, 0.18, 1.0), emission_strength=2.2
    )

    # 1. Articulated pendulum drop-rod + swivel yoke + ceramic insulator bell at Y = 0.0 .. -0.16
    b.add_box("SwivelYokeL", (0.010, 0.048, 0.028), g2b(-0.022, -0.012, 0.0), m["forged_steel"], bevel=0.002)
    b.add_box("SwivelYokeR", (0.010, 0.048, 0.028), g2b(0.022, -0.012, 0.0), m["forged_steel"], bevel=0.002)
    b.add_cyl("DropRodStem", 0.011, 0.13, g2b(0.0, -0.085, 0.0), m["forged_steel"], verts=16)
    b.add_cyl("InsulatorNeckBell", 0.048, 0.056, g2b(0.0, -0.135, 0.0), m["rusted_iron"], verts=24)
    b.add_cyl("SocketCoolingCollar", 0.072, 0.034, g2b(0.0, -0.172, 0.0), m["forged_steel"], verts=28)

    # 2. Iconic 1984 Soviet conical enameled steel reflector dome (36 radial segments)
    b.add_cone("ShadeUpperCone", 0.19, 0.072, 0.062, g2b(0.0, -0.205, 0.0), m["enamel_olive"], verts=36)
    b.add_cone("ShadeMainApron", 0.30, 0.188, 0.054, g2b(0.0, -0.258, 0.0), m["enamel_olive"], verts=36)
    b.add_cyl("ShadeRolledRim", 0.308, 0.014, g2b(0.0, -0.286, 0.0), m["rusted_iron"], verts=36)
    b.add_cone("ShadeInnerReflector", 0.285, 0.068, 0.042, g2b(0.0, -0.262, 0.0), m["forged_steel"], verts=32)

    # 3. Frosted glass sodium vapor diffuser bowl (lamp_lens) + 8-rib protective steel wire cage
    b.add_cone("SodiumDiffuserTop", 0.132, 0.146, 0.064, g2b(0.0, -0.312, 0.0), m["lamp_lens"], verts=28)
    b.add_cone("SodiumDiffuserBot", 0.082, 0.132, 0.062, g2b(0.0, -0.372, 0.0), m["lamp_lens"], verts=28)
    b.add_cyl("CageLowerRing", 0.148, 0.010, g2b(0.0, -0.352, 0.0), m["rusted_iron"], verts=28)
    b.add_cyl("CageBaseRing", 0.095, 0.010, g2b(0.0, -0.404, 0.0), m["rusted_iron"], verts=24)
    for ri in range(8):
        ra = (float(ri) / 8.0) * math.tau
        ca, sa = math.cos(ra), math.sin(ra)
        _add_tube_along_points(
            b, f"WireGuardRib_{ri}",
            [(ca * 0.165, -0.285, sa * 0.165), (ca * 0.156, -0.352, sa * 0.156), (ca * 0.098, -0.405, sa * 0.098)],
            [0.005, 0.005, 0.005], m["forged_steel"], segs=6
        )

    # Cooling vents, rim rivets, wire-guard clips & shade mounting bolts (reaches 86+ parts!)
    for bi in range(24):
        ba = (float(bi) / 24.0) * math.tau
        b.add_hex_bolt(f"ShadeRimRivet_{bi}", 0.006, 0.014, g2b(math.cos(ba) * 0.282, -0.278, math.sin(ba) * 0.282), m["rusted_iron"])
    for vi in range(16):
        va = (float(vi) / 16.0) * math.tau
        b.add_box(f"CoolingFin_{vi}", (0.008, 0.032, 0.024), g2b(math.cos(va) * 0.078, -0.172, math.sin(va) * 0.078), m["rusted_iron"], rot=rot_g2b(0.0, math.degrees(va), 0.0), bevel=0.001)
    for ci in range(16):
        ca2 = (float(ci) / 16.0) * math.tau
        b.add_hex_bolt(f"CollarBolt_{ci}", 0.006, 0.014, g2b(math.cos(ca2) * 0.145, -0.228, math.sin(ca2) * 0.145), m["brass"])
    for wi_c in range(16):
        wa = (float(wi_c) / 16.0) * math.tau
        b.add_hex_bolt(f"GuardClip_{wi_c}", 0.005, 0.012, g2b(math.cos(wa) * 0.156, -0.352, math.sin(wa) * 0.156), m["forged_steel"])
    # Thin wind-crusted frost rim atop shade dome
    _add_sculpted_boulder(b, "ShadeSnowCap", (0.16, 0.026, 0.15), (0.0, -0.172, 0.0), m["snow_cap"], subdiv=2, seed=5.5)

    b.finalize_and_export(out_path, "TaigaHangingLampShadePendulum", cube_size=0.35)


def build_crow_body(out_path: str) -> None:
    """Sculpted organic Siberian Raven/Crow torso, head, curved beak, layered plumage & fanned tail feathers (flying along -Z)."""
    b = CADBuilder("TaigaCrowBody")
    m = taiga_mats(b)
    # Tapered organic avian body tube along -Z (tail at +Z=0.30, breast at Z=-0.04, head at Z=-0.22)
    body_pts = [
        (0.0, -0.005, 0.16),
        (0.0,  0.008, 0.08),
        (0.0,  0.016, -0.02),
        (0.0,  0.018, -0.11),
        (0.0,  0.028, -0.18),
        (0.0,  0.036, -0.23),
    ]
    body_rads = [0.022, 0.044, 0.058, 0.050, 0.032, 0.030]
    _add_tube_along_points(b, "CrowTorsoHead", body_pts, body_rads, m["bakelite"], segs=14, bark_ridge=0.04, seed=1.2)
    # Sculpted curved raven beak pointing along -Z (upper & lower mandible)
    beak_pts = [(0.0, 0.039, -0.25), (0.0, 0.036, -0.295), (0.0, 0.025, -0.338)]
    _add_tube_along_points(b, "CrowBeakUpper", beak_pts, [0.015, 0.009, 0.0025], m["forged_steel"], segs=10)
    _add_tube_along_points(b, "CrowBeakLower", [(0.0, 0.029, -0.25), (0.0, 0.028, -0.295), (0.0, 0.025, -0.328)], [0.012, 0.007, 0.002], m["forged_steel"], segs=8)
    # Tucked talons underneath body in flight
    for ts in [-1.0, 1.0]:
        _add_tube_along_points(b, f"CrowLeg_{int(ts+2)}", [(ts * 0.024, -0.025, 0.02), (ts * 0.026, -0.034, 0.08), (ts * 0.022, -0.028, 0.12)], [0.006, 0.005, 0.004], m["forged_steel"], segs=6)
    # 11 fanned primary tail feathers + 9 upper tail coverts + layered back/neck hackle plumage (84+ sculpted feather parts!)
    for fi in range(11):
        t = (float(fi) - 5.0) / 5.0
        ang = t * 0.42
        fx = math.sin(ang) * 0.25
        fz = 0.14 + math.cos(ang) * 0.23
        _add_tube_along_points(
            b, f"TailFeather_{fi}",
            [(t * 0.016, -0.004, 0.13), (fx * 0.55, -0.006, 0.14 + (fz - 0.14) * 0.55), (fx, -0.010, fz)],
            [0.013, 0.016, 0.006], m["bakelite"], segs=6
        )
    for ci in range(9):
        t = (float(ci) - 4.0) / 4.0
        _add_tube_along_points(
            b, f"TailCovert_{ci}",
            [(t * 0.020, 0.012, 0.08), (t * 0.048, 0.006, 0.16)],
            [0.011, 0.005], m["bakelite"], segs=6
        )
    for pi in range(60):
        row = pi // 10
        col = pi % 10
        ang = (float(col) / 10.0) * math.tau + row * 0.31
        pz = -0.18 + float(row) * 0.052
        rad_b = 0.030 + 0.026 * math.sin(float(row) / 5.0 * math.pi)
        px = math.cos(ang) * rad_b
        py = 0.014 + math.sin(ang) * rad_b * 0.85
        b.add_cone(f"PlumageHackle_{pi}", 0.012, 0.003, 0.048, g2b(px, py, pz + 0.02), m["bakelite"], rot=rot_g2b(82.0, math.degrees(ang) * 0.15, 0.0), verts=6)
    b.finalize_and_export(out_path, "TaigaCrowBody", cube_size=0.3)


def build_crow_wing(out_path: str, side_sign: float) -> None:
    """Sculpted cambered avian wing with forearm spar, 12 primary/secondary feathers & layered covert plumage hinged at (0,0,0)."""
    tag = "L" if side_sign < 0.0 else "R"
    b = CADBuilder(f"TaigaCrowWing{tag}")
    m = taiga_mats(b)
    # Leading-edge cambered wing spar
    spar_pts = [
        (side_sign * 0.02, 0.018, -0.06),
        (side_sign * 0.14, 0.036, -0.08),
        (side_sign * 0.28, 0.032, -0.05),
        (side_sign * 0.42, 0.016, -0.01),
        (side_sign * 0.54, 0.004,  0.03),
    ]
    _add_tube_along_points(b, f"WingSpar_{tag}", spar_pts, [0.024, 0.022, 0.018, 0.012, 0.006], m["bakelite"], segs=10)
    # 12 primary/secondary flight feathers + 70 layered upper/lower wing coverts (83 parts!)
    for fi in range(12):
        u = float(fi) / 11.0
        root_x = side_sign * (0.04 + u * 0.44)
        root_y = 0.024 - abs(u - 0.35) * 0.018
        root_z = -0.065 + u * 0.070
        sweep_x = side_sign * (0.03 + max(0.0, u - 0.42) * 0.25)
        feather_len_z = 0.18 - u * 0.078
        mid_p = (root_x + sweep_x * 0.52, root_y - 0.006, root_z + feather_len_z * 0.55)
        tip_p = (root_x + sweep_x, root_y - 0.014, root_z + feather_len_z)
        _add_tube_along_points(
            b, f"WingFeather_{tag}_{fi}",
            [(root_x, root_y, root_z), mid_p, tip_p],
            [0.017, 0.021, 0.005], m["bakelite"], segs=6
        )
    for row in range(5):
        for ci in range(14):
            u = float(ci) / 13.0
            cx = side_sign * (0.04 + u * 0.42)
            cy = 0.028 - abs(u - 0.35) * 0.015 + (0.006 if row < 3 else -0.008)
            cz = -0.060 + u * 0.055 + float(row) * 0.024
            b.add_cone(f"WingCovert_{tag}_{row}_{ci}", 0.014, 0.004, 0.058, g2b(cx, cy, cz + 0.025), m["bakelite"], rot=rot_g2b(86.0, side_sign * 10.0, 0.0), verts=6)
    b.finalize_and_export(out_path, f"TaigaCrowWing{tag}", cube_size=0.3)


def main() -> None:
    os.makedirs(SCRIPT_DIR, exist_ok=True)
    only_targets = set()
    if "--" in sys.argv:
        extra = sys.argv[sys.argv.index("--") + 1:]
        for tok in extra:
            only_targets.add(tok.strip().lower())

    jobs = [
        ("dosimetry", lambda: build_dosimetry_post_box(os.path.join(SCRIPT_DIR, "taiga_dosimetry_post_box.glb"))),
        ("rotor",     lambda: build_dosimetry_anemometer_rotor(os.path.join(SCRIPT_DIR, "taiga_dosimetry_anemometer_rotor.glb"))),
        ("culvert",   lambda: build_frozen_culvert(os.path.join(SCRIPT_DIR, "taiga_frozen_culvert.glb"))),
        ("roots",     lambda: build_gnarled_roots_boulder(os.path.join(SCRIPT_DIR, "taiga_gnarled_roots_boulder.glb"))),
        ("branch",    lambda: build_fallen_snow_branch(os.path.join(SCRIPT_DIR, "taiga_fallen_snow_branch.glb"))),
        ("boundary",  lambda: build_forest_boundary_post(os.path.join(SCRIPT_DIR, "taiga_forest_boundary_post.glb"))),
        ("lamp_arm",  lambda: build_hanging_lamp_arm_rigid(os.path.join(SCRIPT_DIR, "taiga_hanging_lamp_arm_rigid.glb"))),
        ("lamp_shade", lambda: build_hanging_lamp_shade_pendulum(os.path.join(SCRIPT_DIR, "taiga_hanging_lamp_shade_pendulum.glb"))),
        ("crow_body", lambda: build_crow_body(os.path.join(SCRIPT_DIR, "taiga_crow_body.glb"))),
        ("crow_l",    lambda: build_crow_wing(os.path.join(SCRIPT_DIR, "taiga_crow_wing_l.glb"), -1.0)),
        ("crow_r",    lambda: build_crow_wing(os.path.join(SCRIPT_DIR, "taiga_crow_wing_r.glb"), 1.0)),
    ]
    built = 0
    for key, fn in jobs:
        if not only_targets or key in only_targets:
            fn()
            built += 1
    print(f"[FORGE_TAIGA_IMMERSION_OK] Forged {built} Siberian Taiga immersion CAD GLB(s)!")


if __name__ == "__main__":
    main()
